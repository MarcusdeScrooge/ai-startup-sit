-- Run the exact production saveWallet and the exact engine guard's fault cases against an in-memory datastore.
-- This is supplemental: the engine guard additionally runs the bundled real Server script via tools/nyd/test.sh.
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local task=require("@lune/task")
local src=fs.readFile("src_r55/Server.lua")
local a=assert(src:find("-- R64: keep all persisted fields from the same revision.",1,true))
local b=assert(src:find("\nlocal Economy={}",a,true))
local spec=fs.readFile("tools/play/test.luau")
local c=assert(spec:find('  guard("walletsnapshot64",function()',1,true))
local finish="\n  end)\n"
local d=assert(spec:find(finish,c,true))+#finish
local prelude=fs.readFile("tools/play/prelude.luau")
local e=assert(prelude:find("local store,updateHooks={},{}",1,true))
local f=assert(prelude:find("\nlocal DS=",e,true))
local code=prelude:sub(e,f-1).."\n"..[[
local game={JobId="wallet-snapshot-test"}
local profile,dirty={},{}
local Atelier={}
local wallets=dataStore("NYD_Wallet_1")
local saveWallet
]]..src:sub(a,b-1).."\n"..[[
local H={profile=profile,dirty=dirty,saveWallet=saveWallet}
local function guard(_,run) run() end
local report=print
]]..spec:sub(c,d-1)
luau.load(code,{environment={task=task}})()
