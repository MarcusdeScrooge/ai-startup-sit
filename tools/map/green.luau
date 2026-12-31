-- R160: the lawns and trees of module Green for the map and the previews: lune run tools/map/green.luau /tmp/green.json
local fs,luau,serde,rb,process=require("@lune/fs"),require("@lune/luau"),require("@lune/serde"),require("@lune/roblox"),require("@lune/process")
local G=luau.load(fs.readFile("src_r55/Green.lua"),{environment={CFrame=rb.CFrame,Vector3=rb.Vector3,Enum=rb.Enum,math=math,ipairs=ipairs,pairs=pairs,table=table},injectGlobals=true})()
local o={lawns={},belt={}} for i,q in ipairs(G.LAWNS) do o.lawns[i]={q=q,k=G.kind(i,q),t=G.trees(i,q)} end for i,q in ipairs(G.BELT) do o.belt[i]={q=q,k=1,t=G.trees(i+1000,q,true)} end
fs.writeFile(process.args[1],serde.encode("json",o)) local n=0 for _,l in ipairs({o.lawns,o.belt}) do for _,q in ipairs(l) do n+=#q.t end end print(#o.lawns,"lawns",#o.belt,"pieces of the belt",n,"trees")
