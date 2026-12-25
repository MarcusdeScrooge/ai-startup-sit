-- R64: optional, server-local cash-only collector auction. No escrow, no lottery, no Robux.
-- One known source car edition; only the current leader can be charged, in a single wallet-key transaction.
local A={ID="r64_velaro_notte",RESERVE=290000,STEP=5000,CAP=1000000,OPEN=30,DURATION=120,COOLDOWN=600,EXTEND=8,MAX_EXTENSIONS=2}
local function whole(n) return type(n)=="number" and n==n and n>=A.RESERVE and n<=A.CAP and n%1==0 and (n-A.RESERVE)%A.STEP==0 end
local function receipt(data,id)
    local life=type(data)=="table" and data.life
    local receipts=type(life)=="table" and life.auctionReceipts
    return type(receipts)=="table" and receipts[id] or nil
end
local function hasSaved(data,id)
    if type(data)~="table" or type(data.owned)~="table" then return false end
    for _,v in ipairs(data.owned) do if v==id then return true end end
    return false
end
local function matches(r,token,amount) return type(r)=="table" and r.lot==token and r.amount==amount end
local function committed(data,token,amount) return hasSaved(data,A.ID) and matches(receipt(data,A.ID),token,amount) and type(data.cash)=="number" end
local function lockOf(data,job)
    return type(data)=="table" and type(data.lock)=="table" and data.lock.id==job
end
local function cloneData(v,stack,depth)
    if type(v)~="table" then return v end
    if depth>40 or stack[v] then error("invalid cyclic wallet data") end
    stack[v]=true
    local t={} for k,x in pairs(v) do t[k]=cloneData(x,stack,depth+1) end
    stack[v]=nil
    return t
end
function A.newLot(token,now,delay,duration)
    local opens=now+(delay or A.OPEN)
    return {token=token,phase="waiting",opens=opens,ends=opens+(duration or A.DURATION),seq=0,n=0,extensions=0}
end
function A.nextPrice(lot) return lot and lot.price and lot.price+A.STEP or A.RESERVE end
function A.openLot(lot,now)
    if lot.phase=="waiting" and now>=lot.opens then lot.phase="open" return true end
    return false
end
-- All numbers/phase/token/sequence are server-owned. A stale button cannot advance to a more expensive bid.
function A.accept(lot,now,uid,name,token,seq,amount)
    if not lot or lot.phase~="open" or now<lot.opens or now>=lot.ends then return false,"closed" end
    if token~=lot.token or seq~=lot.seq or not whole(amount) or amount~=A.nextPrice(lot) then return false,"stale" end
    if lot.leader==uid then return false,"leader" end
    lot.leader,lot.name,lot.price=uid,name,amount
    lot.n+=1 lot.seq+=1
    if lot.ends-now<A.EXTEND and lot.extensions<A.MAX_EXTENSIONS then lot.ends+=A.EXTEND lot.extensions+=1 end
    return true,"bid"
end
function A.beginClose(lot,now)
    if lot.phase~="open" or now<lot.ends then return false end
    lot.phase="settling" lot.seq+=1
    return true
end
function A.finish(lot,phase,reason,now)
    if lot.phase~="settling" then return false end
    lot.phase,lot.reason,lot.nextAt=phase,reason,now+A.COOLDOWN
    lot.seq+=1
    return true
end

-- Durable acquisition. Uses existing per-profile save lock: this is not a second store, no bid escrow, no global lock.
-- Debits from ordinary purchases are briefly rejected for this one finalist; positive earnings continue and stay dirty.
-- Snapshot money + ownership + bounded receipt in one immutable UpdateAsync replacement. Retry the *same* token.
-- If a failed request's outcome cannot be verified, stop saving the possibly stale wallet rather than overwrite it.
function A.commitWallet(c,p,token,amount)
    local pr=c.profile[p]
    if not pr or type(token)~="string" or #token<1 or #token>96 or not whole(amount) then return "invalid" end
    if pr.owned[A.ID] and matches(receipt(pr,A.ID),token,amount) then return "ok",false end
    local function valid()
        return c.profile[p]==pr and c.active(p) and not pr.readOnly and not pr.auctionTxn and c.wallets~=nil
            and c.ready() and not pr.owned[A.ID] and type(pr.cash)=="number" and pr.cash>=amount
    end
    if not valid() then return "ineligible" end
    -- An ordinary write already queued may finish; never hold a new lock while waiting for it.
    for _=1,20 do if not pr.saving then break end c.sleep(.1) if not valid() then return "ineligible" end end
    if pr.saving or not valid() then return "busy" end
    pr.auctionTxn=true pr.saving=true
    local originalCash=pr.cash
    local stamp={lot=token,amount=amount,t=c.now()}
    local key="u"..p.UserId
    local snapOK,snapshot=pcall(function()
        local own={}
        for id,yes in pairs(pr.owned) do if yes then own[#own+1]=id end end
        own[#own+1]=A.ID table.sort(own)
        local life=cloneData(type(pr.life)=="table" and pr.life or {},{},0)
        life.auctionReceipts=type(life.auctionReceipts)=="table" and life.auctionReceipts or {}
        life.auctionReceipts[A.ID]=cloneData(stamp,{},0)
        return {cash=originalCash-amount,owned=own,daily=pr.daily,gear=cloneData(pr.gear or {},{},0),ammo=cloneData(pr.ammo or {},{},0),life=life,lock={id=c.jobId,t=c.now()}}
    end)
    if not snapOK then pr.auctionTxn=nil pr.saving=false return "save" end
    local result,authoritative,lockLost
    local transactionOK=pcall(function()
    for attempt=1,3 do
        local decision,observed
        local ok,record=pcall(function()
            return c.wallets:UpdateAsync(key,function(old)
                -- Roblox can invoke this callback again. It never mutates the live profile and never yields.
                decision,observed=nil,nil
                if committed(old,token,amount) then
                    observed=old
                    if not lockOf(old,c.jobId) then decision="already_lost" return nil end
                    decision="already" return old
                end
                if not lockOf(old,c.jobId) then decision="lost" return nil end
                -- A different receipt or ownership in the authoritative record is not a new sale.
                if hasSaved(old,A.ID) or receipt(old,A.ID)~=nil then decision="conflict" return nil end
                decision="write" return snapshot
            end)
        end)
        if ok then
            if committed(record,token,amount) or committed(observed,token,amount) then
                authoritative=committed(record,token,amount) and record or observed
                result="ok" lockLost=decision=="already_lost" or not lockOf(authoritative,c.jobId) break
            elseif decision=="lost" or decision=="conflict" then result="ineligible" lockLost=true break end
        end
        -- A network error may still mean the write completed; never change the token or charge again.
        if attempt<3 then c.sleep(.25*attempt) end
    end
    if not result then
        -- Official DataStore advice: uncached authoritative read on an ambiguous write failure.
        local ok,record=pcall(c.readLatest,key)
        if ok and committed(record,token,amount) then result="ok" authoritative=record lockLost=not lockOf(record,c.jobId)
        elseif ok and lockOf(record,c.jobId) and not hasSaved(record,A.ID) and receipt(record,A.ID)==nil then result="save"
        else result="unknown" lockLost=true end
    end
    if result=="ok" then
        -- Positive earnings may have arrived after the snapshot. Do not lose them by replacing the live profile.
        -- No regular debit was allowed during the transaction; any unexpected mismatch becomes read-only.
        if pr.cash<originalCash then pr.cash=authoritative.cash lockLost=true
        else pr.cash-=amount end
        pr.owned[A.ID]=true
        pr.life=type(pr.life)=="table" and pr.life or {}
        pr.life.auctionReceipts=type(pr.life.auctionReceipts)=="table" and pr.life.auctionReceipts or {}
        pr.life.auctionReceipts[A.ID]=stamp
        pr.rev=(pr.rev or 0)+1 c.dirty[p]=true
    end
    end)
    -- An unexpected local failure after a request could mean the backend committed. Never release a writable stale wallet.
    if not transactionOK then result="unknown" lockLost=true end
    if lockLost then pr.readOnly=true pcall(c.temporary,p) end
    -- PlayerRemoving/autosave have been waiting on the same existing lock; now they see the final live result.
    pr.auctionTxn=nil pr.saving=false
    if result=="ok" and p.Parent then pcall(c.publish,p) end
    return result,result=="ok"
end

local messages={closed="ТОРГИ ЗАКРЫТЫ",stale="ЦЕНА ИЗМЕНИЛАСЬ — ПРОВЕРЬТЕ НОВУЮ СТАВКУ",leader="ВЫ И ТАК ЛИДИРУЕТЕ",bid="ВАША СТАВКА ПРИНЯТА",away="ПОДОЙДИТЕ К ЛОТУ",readOnly="ВРЕМЕННЫЙ КОШЕЛЁК — СТАВКИ НЕДОСТУПНЫ",owned="ЭТА СЕРИЯ УЖЕ У ВАС",cash="НЕДОСТАТОЧНО ИГРОВЫХ ДЕНЕГ",cap="ДОСТИГНУТ ВЕРХНИЙ ПРЕДЕЛ СТАВКИ",unpaid="ЛИДЕР НЕ СМОГ ОПЛАТИТЬ — ЛОТ НЕ ПРОДАН",loading="МОДЕЛЬ ЕЩЁ ЗАГРУЖАЕТСЯ",wait="ПОДОЖДИТЕ СЕКУНДУ",wanted="СНАЧАЛА ОТОРВИТЕСЬ ОТ ПОЛИЦИИ",sold="ЛОТ ПРОДАН",left="ЛИДЕР ПОКИНУЛ СЕРВЕР — ЛОТ НЕ ПРОДАН",save="СОХРАНЕНИЕ НЕ ПОДТВЕРЖДЕНО — ЛОТ НЕ ПРОДАН",unknown="РЕЗУЛЬТАТ СОХРАНЕНИЯ НЕИЗВЕСТЕН — ПРОВЕРЬТЕ ПОСЛЕ ВХОДА",unsold="ЛОТ НЕ ПРОДАН",busy="КОШЕЛЁК ЕЩЁ СОХРАНЯЕТСЯ"}
A.messages=messages
function A.server(c)
    local edition for _,m in ipairs(c.Motors) do if m.id==A.ID and m.auctionOnly then edition=m break end end
    assert(edition and edition.sourceCabin,"auction requires a verified source edition")
    local net=Instance.new("RemoteEvent") net.Name="AuctionNet" net.Parent=c.store
    local E={net=net,clock=function() return workspace:GetServerTimeNow() end}
    local viewers=setmetatable({},{__mode="k"}) local last=setmetatable({},{__mode="k"})
    local Http=game:GetService("HttpService")
    local function ready() return c.Motors.sourceReady(edition) end
    local function near(p)
        local board=E.board
        local root,h=c.rootOf(p)
        return board and board.Parent and p.Parent and root and h and h.Health>0 and p:GetAttribute("OnFoot")==true
            and not (p:GetAttribute("GuestVisit") or p:GetAttribute("InApartment") or p:GetAttribute("InParking") or p:GetAttribute("Studio") or p:GetAttribute("InStore"))
            and (root.Position-board.Position).Magnitude<=15
    end
    local function canPay(p,amount)
        local pr=c.profile[p]
        if not p.Parent or not pr or pr.readOnly or p:GetAttribute("WalletTemporary") then return false,"readOnly" end
        if pr.owned[A.ID] then return false,"owned" end
        if not ready() then return false,"loading" end
        if type(pr.cash)~="number" or pr.cash<amount then return false,"cash" end
        return true
    end
    function E.snapshot(p)
        local l=E.lot
        local amount=A.nextPrice(l)
        local can,why=canPay(p,amount)
        if amount>A.CAP then can,why=false,"cap" end
        if not near(p) then can,why=false,"away" elseif c.stars(p)>0 then can,why=false,"wanted" end
        local phase=l and l.phase or "loading"
        local mine=l and l.leader==p.UserId or false
        if mine then can,why=false,"leader" end
        return {id=A.ID,title="SERAFINA VELARO SPIDER NOTTE",phase=phase,token=l and l.token or "",seq=l and l.seq or 0,price=l and l.price or 0,next=amount,opens=l and l.opens or 0,ends=l and l.ends or 0,nextAt=l and l.nextAt or 0,n=l and l.n or 0,leader=l and l.name or "",mine=mine,canBid=phase=="open" and amount<=A.CAP and can or false,why=why,reason=l and l.reason or nil}
    end
    local function send(p,op,reason)
        if p.Parent then net:FireClient(p,op,E.snapshot(p),reason) end
    end
    local function broadcast()
        for p in pairs(viewers) do if near(p) then send(p,"state") else viewers[p]=nil if p.Parent then net:FireClient(p,"close") end end end
    end
    function E.open(p)
        if not near(p) or not c.profile[p] then return false end
        viewers[p]=true send(p,"open") return true
    end
    function E.attach(board,prompt)
        assert(not E.board or E.board==board,"auction already attached")
        E.board=board E.prompt=prompt
        board:SetAttribute("AuctionLot",true)
        prompt.Triggered:Connect(function(p) E.open(p) end)
    end
    function E.bid(p,token,seq,amount)
        local t=E.clock()
        if last[p] and t-last[p]<.7 then return false,"wait" end last[p]=t
        local function reject(reason) if viewers[p] then send(p,"state",reason) end return false,reason end
        if not viewers[p] or not near(p) then return reject("away") end
        if c.stars(p)>0 then return reject("wanted") end
        if type(token)~="string" or #token>96 or type(seq)~="number" or seq%1~=0 or not whole(amount) or amount~=A.nextPrice(E.lot) then return reject("stale") end
        local ok,reason=canPay(p,amount) if not ok then return reject(reason) end
        local name=p.DisplayName or p.Name or "Участник"
        local n,cut=pcall(utf8.offset,name,25) if n and cut then name=name:sub(1,cut-1) end
        ok,reason=A.accept(E.lot,t,p.UserId,name,token,seq,amount)
        if not ok then return reject(reason) end
        broadcast() send(p,"state","bid") return true,"bid"
    end
    net.OnServerEvent:Connect(function(p,op,token,seq,amount)
        if op=="close" then viewers[p]=nil return end
        if op=="bid" then E.bid(p,token,seq,amount) end
    end)
    function E.leave(p)
        viewers[p]=nil last[p]=nil
        local l=E.lot
        if l and l.phase=="open" and l.leader==p.UserId then
            l.phase="settling" A.finish(l,"unsold","left",E.clock()) broadcast()
        end
    end
    function E.step()
        local t=E.clock()
        if not E.board or not E.board.Parent then return end
        for p in pairs(viewers) do if not near(p) then viewers[p]=nil if p.Parent then net:FireClient(p,"close") end end end
        local l=E.lot
        if not l or l.nextAt and t>=l.nextAt then
            if ready() then E.lot=A.newLot(Http:GenerateGUID(false),t) broadcast() end return
        end
        if l.phase=="waiting" and ready() and A.openLot(l,t) then broadcast() end
        if l.phase=="waiting" and not ready() then return end
        if l.phase=="open" and not ready() then l.phase="settling" A.finish(l,"unsold","loading",t) broadcast() return end
        if not A.beginClose(l,t) then return end
        broadcast()
        local winner
        for _,p in ipairs(c.players()) do if p.UserId==l.leader and p.Parent then winner=p break end end
        if not winner then A.finish(l,"unsold",l.leader and "left" or "unsold",E.clock()) broadcast() return end
        local ok,why=canPay(winner,l.price)
        if not ok then A.finish(l,"unsold",why=="cash" and "unpaid" or "unsold",E.clock()) broadcast() return end
        -- Phase 'settling' was sealed before yielding. There is deliberately no fallback winner.
        local good,res=pcall(c.settle,winner,l.token,l.price)
        if not good then res="unknown" end
        if res=="ok" then A.finish(l,"sold","sold",E.clock()) if winner.Parent then c.note(winner,"АУКЦИОН: VELARO SPIDER NOTTE В ВАШЕМ ПАРКИНГЕ") end
        elseif res=="unknown" then A.finish(l,"pending","unknown",E.clock()) if winner.Parent then c.note(winner,messages.unknown) end
        else A.finish(l,"unsold",res=="busy" and "busy" or "save",E.clock()) end
        broadcast()
    end
    game:GetService("Players").PlayerRemoving:Connect(function(p) E.leave(p) end)
    task.spawn(function() while true do task.wait(.5) E.step() end end)
    return E
end

-- Explicit optional board modal; no continuously drawn model or on-screen activity when it is closed.
function A.client(c)
    local G,street,player,net,input=c.G,c.street,c.player,c.net,c.input
    local K={open=false} local state,confirm,msg
    local gui=Instance.new("ScreenGui") gui.Name="NYDAuction" gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=68 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui")
    local ink,panel,line,paper,dim,amber,mint=0x0C1017,0x151C25,0x293547,0xF5F7FA,0xA6B4C0,0xE2B367,0x89E0AE
    local function rgb(h) return Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256) end
    local function box(parent,name,color,class)
        local p=Instance.new(class or "Frame") p.Name=name p.BorderSizePixel=0 p.BackgroundColor3=rgb(color) p.Parent=parent return p
    end
    local function text(parent,name,size,col,font,align)
        local t=box(parent,name,ink,"TextLabel") t.BackgroundTransparency=1 t.Text="" t.TextColor3=rgb(col or paper) t.TextSize=size t.Font=font or Enum.Font.GothamMedium t.TextXAlignment=align or Enum.TextXAlignment.Left t.TextWrapped=true return t
    end
    local function button(parent,name,col,fg)
        local b=box(parent,name,col,"TextButton") b.TextColor3=rgb(fg) b.TextSize=16 b.Font=Enum.Font.GothamBold b.Selectable=false
        local r=Instance.new("UICorner") r.CornerRadius=UDim.new(0,10) r.Parent=b return b
    end
    local outside=button(gui,"Dismiss",0x05080C,paper) outside.Size=UDim2.fromScale(1,1) outside.BackgroundTransparency=.24 outside.Text="" outside.AutoButtonColor=false
    local card=box(outside,"AuctionCard",ink) card.AnchorPoint=Vector2.new(.5,.5) card.Position=UDim2.fromScale(.5,.5) card.Active=true
    local round=Instance.new("UICorner") round.CornerRadius=UDim.new(0,18) round.Parent=card
    local border=Instance.new("UIStroke") border.Color=rgb(line) border.Thickness=1.5 border.Parent=card
    local title=text(card,"Title",17,amber,Enum.Font.GothamBold) title.Text="КОЛЛЕКЦИОННЫЙ АУКЦИОН"
    local close=button(card,"Close",line,paper) close.Text="×" close.TextSize=28
    local name=text(card,"Edition",20,paper,Enum.Font.GothamBold) name.Text="SERAFINA VELARO SPIDER NOTTE"
    for _,q in ipairs({title,name}) do q.TextScaled=true q.TextWrapped=false local lim=Instance.new("UITextSizeConstraint") lim.MinTextSize=12 lim.MaxTextSize=q==title and 17 or 20 lim.Parent=q end
    local desc=text(card,"Scope",12,dim) desc.Text="ОДИН ЛОТ ТЕКУЩЕГО СЕРВЕРА  •  ТОЛЬКО ИГРОВЫЕ $"
    local prices=box(card,"Prices",panel) local pround=Instance.new("UICorner") pround.CornerRadius=UDim.new(0,10) pround.Parent=prices
    local priceHead=text(prices,"PriceHead",12,dim) local price=text(prices,"Price",26,amber,Enum.Font.GothamBold)
    local timer=text(prices,"Timer",23,paper,Enum.Font.GothamBold,Enum.TextXAlignment.Right) local timerHead=text(prices,"TimerHead",12,dim,nil,Enum.TextXAlignment.Right)
    local info=text(card,"Leader",14,paper) local wallet=text(card,"Wallet",14,mint)
    local status=text(card,"Status",12,dim) local bid=button(card,"Bid",amber,ink)
    local function rect(o,x,y,w,h) o.Position=UDim2.fromOffset(x,y) o.Size=UDim2.fromOffset(w,h) end
    local function cash(n) return "$"..tostring(math.floor(tonumber(n) or 0)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
    local function timeleft(n) n=math.max(0,math.ceil(n)) return string.format("%d:%02d",math.floor(n/60),n%60) end
    function K.layout()
        local cam=workspace.CurrentCamera local vp=cam and cam.ViewportSize or Vector2.new(844,390)
        local w=math.min(520,math.max(280,vp.X-16)) local h=math.min(358,math.max(300,vp.Y-16))
        card.Size=UDim2.fromOffset(w,h)
        local compact=h<332
        rect(title,16,compact and 6 or 10,w-76,32) rect(close,w-58,compact and 4 or 8,44,44)
        rect(name,16,compact and 43 or 49,w-32,28) rect(desc,16,compact and 70 or 77,w-32,23)
        rect(prices,16,compact and 95 or 105,w-32,compact and 58 or 70)
        rect(priceHead,12,4,w-182,18) rect(price,12,compact and 20 or 24,w-182,compact and 30 or 33)
        rect(timerHead,w-162,4,114,18) rect(timer,w-162,compact and 20 or 24,114,compact and 30 or 33)
        rect(info,16,compact and 158 or 180,w-32,24) rect(wallet,16,compact and 183 or 205,w-32,23)
        local top=compact and 207 or 231
        rect(status,16,top,w-32,math.max(34,h-62-top)) rect(bid,16,h-56,w-32,48)
    end
    local function draw()
        if not state then return end
        local now=workspace:GetServerTimeNow()
        local phase=state.phase
        priceHead.Text=(phase=="sold" or phase=="pending") and "ИТОГОВАЯ ЦЕНА" or state.price>0 and "ТЕКУЩАЯ СТАВКА" or "СТАРТОВАЯ ЦЕНА"
        price.Text=cash(state.price>0 and state.price or A.RESERVE)
        if phase=="open" then timerHead.Text="ДО ЗАКРЫТИЯ" timer.Text=timeleft(state.ends-now)
        elseif phase=="waiting" then timerHead.Text="ДО НАЧАЛА" timer.Text=timeleft(state.opens-now)
        elseif phase=="settling" then timerHead.Text="ОФОРМЛЕНИЕ" timer.Text="…"
        elseif state.nextAt and state.nextAt>now then timerHead.Text="НОВЫЙ ЛОТ" timer.Text=timeleft(state.nextAt-now)
        else timerHead.Text="СЕЙЧАС" timer.Text="—" end
        if phase=="sold" then info.Text=state.mine and "ВЫ ПОБЕДИЛИ" or "ПОБЕДИТЕЛЬ: "..state.leader
        elseif phase=="pending" then info.Text="ОФОРМЛЕНИЕ НЕ ПОДТВЕРЖДЕНО"
        elseif phase=="open" or phase=="settling" then info.Text=state.mine and "ВЫ ЛИДИРУЕТЕ  •  "..cash(state.price) or state.leader~="" and "ЛИДЕР: "..state.leader or "ЕЩЁ НЕТ СТАВОК"
        else info.Text="СТАВКИ В ЭТОМ РАУНДЕ: "..state.n end
        wallet.Text="ВАШ БАЛАНС: "..cash(player:GetAttribute("Cash"))
        local reason=msg or state.reason or (not state.canBid and state.why)
        local explain=confirm and ("ПОДТВЕРДИТЕ "..cash(state.next)..". СПИСАНИЕ ТОЛЬКО ПРИ ПОБЕДЕ.") or "Списывается только при победе. Если лидер вышел или не может оплатить — лот не продан."
        status.Text=reason and messages[reason] or explain
        if confirm then status.Text=explain end
        local active=state.canBid and phase=="open" and now<state.ends and state.next<=A.CAP
        bid.Active=active bid.AutoButtonColor=active bid.BackgroundColor3=rgb(active and amber or line) bid.TextColor3=rgb(active and ink or dim)
        bid.Text=active and ((confirm and "ПОДТВЕРДИТЬ  " or "СТАВКА  ")..cash(state.next)) or (phase=="sold" and (state.mine and "МАШИНА В ПАРКИНГЕ" or "ЛОТ ПРОДАН") or phase=="pending" and "ОЖИДАЕТ ПРОВЕРКИ" or phase=="settling" and "ОФОРМЛЕНИЕ…" or phase=="open" and state.mine and "ВЫ ЛИДИРУЕТЕ" or "СТАВКИ НЕДОСТУПНЫ")
    end
    function K.close()
        if not K.open then return end K.open=false gui.Enabled=false confirm=nil state=nil msg=nil
        if G.auctionOpen then G.auctionOpen=nil c.freeze(false) end
        net:FireServer("close")
    end
    function K.isOpen() return K.open end
    function K.nodes() return {card=card,bid=bid,close=close,info=info,wallet=wallet,status=status,price=price,priceHead=priceHead,timer=timer,timerHead=timerHead} end
    close.Activated:Connect(K.close) outside.Activated:Connect(K.close)
    local function bidTap()
        if not K.open or not state or not state.canBid or workspace:GetServerTimeNow()>=state.ends then return end
        if not confirm then confirm={token=state.token,seq=state.seq,price=state.next} msg=nil draw() return end
        local req=confirm confirm=nil
        if req.token~=state.token or req.seq~=state.seq or req.price~=state.next then msg="stale" draw() return end
        net:FireServer("bid",req.token,req.seq,req.price) msg="wait" draw()
    end
    bid.Activated:Connect(bidTap) K.bidTap=bidTap
    net.OnClientEvent:Connect(function(op,new,reason)
        if op=="close" then K.close() return end
        if type(new)~="table" or new.id~=A.ID then return end
        if op=="open" and not K.open then
            if not street.on or street.menu or G.photoOn or G.purchase then net:FireServer("close") return end
            K.open=true G.auctionOpen=true gui.Enabled=true c.freeze(true) K.layout()
        end
        if not K.open then return end
        if confirm and (new.token~=confirm.token or new.seq~=confirm.seq or new.next~=confirm.price) then confirm=nil end
        state=new msg=reason draw()
    end)
    input.InputBegan:Connect(function(io,used) if K.open and not used and io.KeyCode==Enum.KeyCode.Escape then K.close() end end)
    player:GetAttributeChangedSignal("Cash"):Connect(function() if K.open then draw() end end)
    player:GetAttributeChangedSignal("OnFoot"):Connect(function() if K.open and not player:GetAttribute("OnFoot") then K.close() end end)
    task.spawn(function() while gui.Parent do task.wait(1) if K.open then K.layout() draw() end end end)
    return K
end
return A
