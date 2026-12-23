-- Isolated server entrypoint. Economy, drivers and car loading are owned by Server.
local store=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
-- Navigation surfaces for server Humanoids. The decorative city is client-side.
for i=-1,1 do for j=0,3 do
    local floor=Instance.new("Part")
    floor.Name="PatrolGround" floor.Anchored=true floor.Transparency=1 floor.CanTouch=false
    floor.Size=Vector3.new(1960,1,1522.5)
    floor.Position=Vector3.new(-9400+i*1960,-.55,-808.75+j*1522.5)
    floor.Parent=workspace
end end
local R=require(store.Region)
R.quay(function(kind,x,z,w,d)
    local deck=kind=="Deck"
    local hit=Instance.new("Part")
    hit.Name=deck and "PatrolGround" or "PatrolCover"
    hit.Transparency=1 hit.Anchored=true hit.CanTouch=false
    hit.Size=Vector3.new(w,deck and 1 or 4,d)
    hit.Position=Vector3.new(x,deck and -.49 or 1.94,z)
    hit.Parent=workspace
end)
-- R49: one wall per building of the drawn city, for people on foot, bullets, the shooter camera and police sight lines.
-- R.walls comes from the built city itself (tools/blocks.py), so every house is solid, not only the avenue lots.
-- Walk-in shops keep their shell, and rooms inside a tower (R.hollows: flats, stores) stay open.
local function cover(cf,w,h,d)
    local p=Instance.new("Part")
    p.Name="PatrolCover" p.Size=Vector3.new(w,h,d)
    p.Transparency=1 p.Anchored=true p.CanTouch=false p.CastShadow=false
    p.CFrame=cf*CFrame.new(0,h/2,0)
    p.Parent=workspace
end
local walls=0
for _,b in ipairs(R.walls) do
    local x,z,w,d,y0,y1=R.origin+b[1],b[2],b[3],b[4],b[5],b[6]
    local pieces={{y0,y1}}
    for _,o in ipairs(R.hollows) do
        if x-w/2<o[4] and x+w/2>o[1] and z-d/2<o[6] and z+d/2>o[3] then
            local cut={}
            for _,p in ipairs(pieces) do
                if p[2]<=o[2] or p[1]>=o[5] then cut[#cut+1]=p
                else
                    if o[2]-p[1]>2 then cut[#cut+1]={p[1],o[2]} end
                    if p[2]-o[5]>2 then cut[#cut+1]={o[5],p[2]} end
                end
            end
            pieces=cut
        end
    end
    for _,p in ipairs(pieces) do
        -- parts are limited to 2048 studs, towers are not that tall
        cover(CFrame.new(x,p[1],z),w,p[2]-p[1],d) walls+=1
    end
end
local NY=require(store.Midtown)
for i,lot in ipairs(NY.patrolLots) do
    if R.byLot[i] and i~=R.bank.lot then
        local x,z,angle,w,d,h=table.unpack(lot)
        local f=CFrame.new(R.origin+x,0,z)*CFrame.Angles(0,angle*math.pi/2,0)
        cover(f*CFrame.new(0,0,35+(d-35)/2),w,h,d-35)
        for _,side in ipairs({1,-1}) do cover(f*CFrame.new(side*(w+48)/4,0,17.5),(w-48)/2,20,35) end
    end
end
print("[NYD] building walls",walls)

task.spawn(function() require(store:WaitForChild("Peds")).prepare() end)
task.spawn(function() require(script.Parent:WaitForChild("Cops")).start(store) end)
require(script.Parent:WaitForChild("Teller")).start(store)
