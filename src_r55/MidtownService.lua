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
-- R80: the rooms behind shop doors. A house that has one is built round it: above, behind, left and right. (The three bank branches
-- of R74 stood inside solid blocks: nobody could walk in, and officers stopped at the door.)
local rooms={}
local function room(f,x0,x1,z0,z1,top)
    local a,b=(f*CFrame.new(x0,0,z0)).Position,(f*CFrame.new(x1,0,z1)).Position
    rooms[#rooms+1]={math.min(a.X,b.X),math.min(a.Z,b.Z),math.max(a.X,b.X),math.max(a.Z,b.Z),top}
end
for _,s in ipairs(R.stores) do room(s.frame,-23.4,23.4,-14,34.4,12.4) end
local function carve(x0,y0,z0,x1,y1,z1,out,from)
    if x1-x0<.4 or y1-y0<.4 or z1-z0<.4 then return end
    for i=from or 1,#rooms do local r=rooms[i]
        if x0<r[3]-.1 and x1>r[1]+.1 and z0<r[4]-.1 and z1>r[2]+.1 and y0<r[5]-.1 then
            local top=math.min(y1,r[5])
            if y1>r[5] then carve(x0,r[5],z0,x1,y1,z1,out,i+1) end
            carve(x0,y0,z0,r[1],top,z1,out,i+1) carve(r[3],y0,z0,x1,top,z1,out,i+1)
            carve(math.max(x0,r[1]),y0,z0,math.min(x1,r[3]),top,r[2],out,i+1) carve(math.max(x0,r[1]),y0,r[4],math.min(x1,r[3]),top,z1,out,i+1)
            return
        end
    end
    out[#out+1]={x0,y0,z0,x1,y1,z1}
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
        local out={} carve(x-w/2,p[1],z-d/2,x+w/2,p[2],z+d/2,out)
        for _,q in ipairs(out) do cover(CFrame.new((q[1]+q[4])/2,q[2],(q[3]+q[6])/2),q[4]-q[1],q[5]-q[2],q[6]-q[3]) walls+=1 end
    end
end
local NY=require(store.Midtown)
for i,lot in ipairs(NY.patrolLots) do
    if R.byLot[i] and i~=R.bank.lot and not R.byLot[i].boutique then -- a boutique (R87) is a room above the street: its house is solid
        local x,z,angle,w,d,h=table.unpack(lot)
        local f=CFrame.new(R.origin+x,0,z)*CFrame.Angles(0,angle*math.pi/2,0)
        cover(f*CFrame.new(0,0,35+(d-35)/2),w,h,d-35)
        for _,side in ipairs({1,-1}) do cover(f*CFrame.new(side*(w+48)/4,0,17.5),(w-48)/2,20,35) end
    end
end
print("[NYD] building walls",walls)

task.spawn(function() require(store:WaitForChild("Cast")).prepare(require(store:WaitForChild("Boutique"))) end) -- R144: Vince and the others in their suits
task.spawn(function() require(store:WaitForChild("Peds")).prepare() end)
task.spawn(function() require(script.Parent:WaitForChild("Cops")).start(store) end)
require(script.Parent:WaitForChild("Teller")).start(store)
