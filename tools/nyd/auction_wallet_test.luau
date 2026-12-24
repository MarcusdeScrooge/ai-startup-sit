local fs=require("@lune/fs")
local luau=require("@lune/luau")
local A=luau.load(fs.readFile("src_r55/Auction.lua"))()
local function dup(x) if type(x)~="table" then return x end local o={} for k,v in pairs(x) do o[k]=dup(v) end return o end
local function mock(mode)
    local p={UserId=7,Parent=true}
    local pr={cash=400000,owned={kanzo=true},life={boutique={owned={relic_knit=true},equipped={shirt="relic_knit"}},legacy={mark="KEEP"}},gear={slot="keep"},ammo={pistol={clip=8,stock=20}},rev=3}
    local backing={cash=400000,owned={"kanzo"},life=dup(pr.life),gear=dup(pr.gear),ammo=dup(pr.ammo),lock={id="job",t=1}}
    local calls,writes,temp,publishes=0,0,false,0
    local wallets={}
    function wallets:UpdateAsync(_,fn)
        calls+=1
        if mode=="before_failure" or mode=="unknown_before" then error("before") end
        if mode=="lost" then backing.lock.id="other" end
        if mode=="conflict" then backing.owned[#backing.owned+1]=A.ID backing.life.auctionReceipts={[A.ID]={lot="different",amount=A.RESERVE}} end
        if mode=="earned" and calls==1 then pr.cash+=5000 pr.rev+=1 end
        local next_=fn(dup(backing))
        if next_ then backing=dup(next_) writes+=1 end
        if (mode=="after_first" and calls==1) or mode=="unknown_committed" or mode=="read_after" then error("after") end
        return next_ and dup(backing) or nil
    end
    local c={profile={[p]=pr},active=function(q) return q.Parent end,wallets=wallets,ready=function() return true end,sleep=function() end,now=function() return 100 end,jobId="job",dirty={},temporary=function() temp=true end,publish=function() publishes+=1 end,readLatest=function()
        if mode=="unknown_before" or mode=="unknown_committed" then error("cannot read") end
        return dup(backing)
    end}
    return p,pr,c,function() return backing,calls,writes,temp,publishes end
end
local function own(t,id) for _,v in ipairs(t.owned) do if v==id then return true end end return false end
local function scenario(mode,expected,stored,live,readonly)
    local p,pr,c,result=mock(mode)
    local out=A.commitWallet(c,p,"token",A.RESERVE)
    local data,calls,writes,temp,pub=result()
    assert(out==expected,mode.." result "..out)
    assert(data.cash==stored,mode.." stored cash "..data.cash)
    assert(pr.cash==live,mode.." live cash "..pr.cash)
    assert((pr.readOnly==true)==readonly and temp==readonly,mode.." readonly")
    assert((pr.owned[A.ID]==true)==(expected=="ok"),mode.." live ownership")
    if expected=="ok" then
        assert(own(data,A.ID) and data.life.auctionReceipts[A.ID].lot=="token" and data.life.auctionReceipts[A.ID].amount==A.RESERVE)
        assert(data.life.boutique.owned.relic_knit and data.life.legacy.mark=="KEEP" and data.gear.slot=="keep" and data.ammo.pistol.clip==8)
        local pre=pr.cash assert(A.commitWallet(c,p,"token",A.RESERVE)=="ok" and pr.cash==pre)
        local _,again,count=result() assert(again==calls and count==writes,"idempotency did another write")
    elseif stored==110000 then assert(own(data,A.ID),"durable debit without ownership") end
    assert(not pr.auctionTxn and not pr.saving,mode.." stuck transaction lock")
    print(mode,expected,"stored",stored,"live",live,"writes",writes,"temporary",temp)
end
scenario("normal","ok",110000,110000,false)
scenario("earned","ok",110000,115000,false)
scenario("before_failure","save",400000,400000,false)
scenario("after_first","ok",110000,110000,false)
scenario("read_after","ok",110000,110000,false)
scenario("unknown_before","unknown",400000,400000,true)
scenario("unknown_committed","unknown",110000,400000,true)
scenario("lost","ineligible",400000,400000,true)
scenario("conflict","ineligible",400000,400000,true)
do local p,pr,c,result=mock("normal") pr.life.cyclic=pr.life assert(A.commitWallet(c,p,"token",A.RESERVE)=="save" and not pr.saving and not pr.auctionTxn and pr.cash==400000) end
local l=A.newLot("lot",0,10,20)
assert(not A.openLot(l,9) and A.openLot(l,10))
assert(not A.accept(l,11,1,"one","wrong",0,A.RESERVE))
assert(A.accept(l,11,1,"one","lot",0,A.RESERVE))
assert(not A.accept(l,12,1,"one","lot",1,A.RESERVE+A.STEP))
assert(not A.accept(l,12,2,"two","lot",0,A.RESERVE+A.STEP))
assert(A.accept(l,25,2,"two","lot",1,A.RESERVE+A.STEP) and l.ends==38)
assert(A.accept(l,33,1,"one","lot",2,A.RESERVE+2*A.STEP) and l.ends==46)
assert(A.accept(l,41,2,"two","lot",3,A.RESERVE+3*A.STEP) and l.ends==46)
assert(A.beginClose(l,46) and not A.accept(l,47,1,"one","lot",l.seq,A.nextPrice(l)))
assert(A.finish(l,"sold","sold",47) and not A.finish(l,"sold","sold",48))
print("auction independent pure state + wallet mocks PASS")
