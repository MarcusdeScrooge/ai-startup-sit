local PART={start=true,lots92=true}

local REAL=game
local T0=os.clock()
local errors,order={},{}
local phase="boot"
local function note(msg)
msg=tostring(msg):sub(1,420)
local key=msg:gsub("%d+%.%d+","#")
if not errors[key]then errors[key]={n=0,phase=phase}order[#order+1]=key if#order<=40 then print("!! ["..phase.."] "..msg)end end
errors[key].n+=1
end
REAL:GetService("ScriptContext").Error:Connect(function(m,tr)note(m.." || "..tostring(tr):sub(1,220))end)
REAL:GetService("LogService").MessageOut:Connect(function(m,t)if t==Enum.MessageType.MessageWarning then note("WARN "..m)end end)
local function signal()
local s={list={}}
function s:Connect(f)local c={f=f}table.insert(s.list,c)function c:Disconnect()local i=table.find(s.list,c)if i then table.remove(s.list,i)end end c.Connected=true return c end
function s:Once(f)local c c=s:Connect(function(...)c:Disconnect()f(...)end)return c end
function s:Wait()task.wait()end
function s:Fire(...)for _,c in ipairs(table.clone(s.list))do local ok,e=xpcall(c.f,function(e)return debug.traceback(tostring(e),2)end,...)if not ok then note("SIGNAL "..e)end end end
return s
end
local function proxy(real,over)
return setmetatable({},{__index=function(_,k)
local o=over[k]if o~=nil then return o end
local v=real[k]
if type(v)=="function"then return function(_,...)return v(real,...)end end
return v
end,__newindex=function(_,k,v)if over[k]~=nil then over[k]=v else real[k]=v end end})
end
local store,updateHooks={},{}
local function dataStore(name)
store[name]=store[name]or{}
local d=store[name]
return{GetAsync=function(_,k)return d[k]end,SetAsync=function(_,k,v)d[k]=v end,RemoveAsync=function(_,k)d[k]=nil end,
IncrementAsync=function(_,k,n)d[k]=(d[k]or 0)+(n or 1)return d[k]end,
UpdateAsync=function(_,k,f)
local hook=updateHooks[name..":"..k]
if hook then return hook(d,k,f)end
local v=f(d[k])if v~=nil then d[k]=v end return v
end}
end
local DS={GetDataStore=function(_,n)return dataStore(n)end,GetOrderedDataStore=function(_,n)return dataStore(n)end,GetGlobalDataStore=function()return dataStore("g")end}
local ServerGame=proxy(REAL,{GetService=function(_,n)if n=="DataStoreService"then return DS end return REAL:GetService(n)end,BindToClose=function()end})
local H={}
local BIND,BRIDGED={},{}
local function BRIDGE(name)local b=BRIDGED[name]if not b then b={Event=signal(),Invoke=function(_,...)local t0=os.clock()while not BIND[name]and os.clock()-t0<20 do task.wait(.05)end return BIND[name](...)end}BRIDGED[name]=b end return b end
local function HOOK(t)for k,v in pairs(t)do H[k]=v end end
do local MS=REAL:GetService("MaterialService")for _,n in ipairs({"NYDCarPaint","NYDChrome","NYDRim","NYDRubber","NYDTrim","NYDForged","NYDTwill"})do if not MS:FindFirstChild(n)then local q=Instance.new("MaterialVariant")q.Name=n q.Parent=MS end end end
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
phase="player"
local Players=REAL:GetService("Players")
local bag=Instance.new("Folder")bag.Name="FakePlayer"
local pg=Instance.new("Folder")pg.Name="PlayerGui"pg.Parent=bag
local ps=Instance.new("Folder")ps.Name="PlayerScripts"ps.Parent=bag
local bp=Instance.new("Folder")bp.Name="Backpack"bp.Parent=bag
bag.Parent=workspace
local over={UserId=1234567,Name="Autoplay",DisplayName="Autoplay",CharacterAdded=signal(),CharacterRemoving=signal(),CharacterAppearanceLoaded=signal(),
CameraMode=Enum.CameraMode.Classic,CameraMaxZoomDistance=26,CameraMinZoomDistance=6,Character=false,Parent=Players}
over.WaitForChild=function(_,n,t)return bag:FindFirstChild(n)or(t and bag:WaitForChild(n,math.min(t,.2)))end
over.IsA=function(_,c)return c=="Player"or c=="Instance"end
over.LoadCharacter=function()end over.Kick=function()end over.GetRankInGroup=function()return 0 end
local me=proxy(bag,over)
do
local ok,m=pcall(function()return Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)end)
if ok and m then m.Name="Autoplay"m.Parent=workspace over.Character=m m:PivotTo(CFrame.new(-10040,6,1140))
else print("no character",m)over.Character=nil end
end
local FORWARD,INVOKE
local remotes={}
local function remote(name)
if not remotes[name]then
remotes[name]={Name=name,OnClientEvent=signal(),sent={},FireServer=function(self,op,...)FORWARD(name,op,...)self.sent[tostring(op)]=(self.sent[tostring(op)]or 0)+1 if op=="err"then note("CLIENT ERR "..tostring((...)))end end,
InvokeServer=function(self,op,...)self.sent[tostring(op)]=(self.sent[tostring(op)]or 0)+1 return INVOKE(name,op,...)end,IsA=function(_,c)return c=="RemoteEvent"or c=="RemoteFunction"or c=="Instance"end}
end
return remotes[name]
end
local handlers,invokes,prompts={},{},{}
local guestTestPlayers,guestTestOutbox={},{}
local function allTestPlayers()local t={me}for _,p in ipairs(guestTestPlayers)do if p.Parent then t[#t+1]=p end end return t end
local function SRV(r)return{Connect=function(_,f)handlers[r.Name]=handlers[r.Name]or{}table.insert(handlers[r.Name],f)return{Disconnect=function()end}end}end
local function FIRE(r,p,...)if p==me then local a=table.pack(...)local m=remote(r.Name)m.got=m.got or{}m.got[tostring(a[1])]=(m.got[tostring(a[1])]or 0)+1 m.last=a task.defer(function()m.OnClientEvent:Fire(table.unpack(a,1,a.n))end)
elseif guestTestOutbox[p]then local a=table.pack(...)a.remote=r.Name guestTestOutbox[p][#guestTestOutbox[p]+1]=a end end
local function FIREALL(r,...)FIRE(r,me,...)end
local function TRIG(prompt)return{Connect=function(_,f)prompts[prompt]=f return{Disconnect=function()end}end}end
local function call(name,...)
local a=table.pack(...)
for _,f in ipairs(handlers[name]or{})do task.spawn(function()local ok,e=xpcall(f,function(e)return debug.traceback(tostring(e),2)end,me,table.unpack(a,1,a.n))if not ok then note("SERVER "..name.." "..e)end end)end
end
FORWARD=function(name,...)call(name,...)end
INVOKE=function(name,...)local f=invokes[name]if f then return f(me,...)end end
local typeof_=typeof
local function typeof(x)if x==me or guestTestOutbox[x]then return "Instance"end return typeof_(x)end
over.GetPropertyChangedSignal=function()return signal()end
local PlayersServer=proxy(Players,{GetPlayers=allTestPlayers,GetPlayerFromCharacter=function(_,c)if c and c==over.Character then return me end for _,p in ipairs(guestTestPlayers)do if c and c==p.Character then return p end end end,
PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayerByUserId=function(_,id)for _,p in ipairs(guestTestPlayers)do if p.UserId==id and p.Parent then return p end end return me end})
ServerGame=proxy(REAL,{GetService=function(_,n)if n=="DataStoreService"then return DS elseif n=="Players"then return PlayersServer end return REAL:GetService(n)end,BindToClose=function()end})
local MODS={}
do local E=REAL:GetService("EncodingService") local function b85(s,size) local abc="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$%&()*+-;<=>?@^_`{|}~" local rev=buffer.create(256) for i=1,85 do buffer.writeu8(rev,abc:byte(i),i-1) end local r,src=buffer.readu8,buffer.fromstring(s) local n=#s//5 local out=buffer.create(n*4) for i=0,n-1 do local k=i*5 buffer.writeu32(out,i*4,bit32.byteswap((((r(rev,r(src,k))*85+r(rev,r(src,k+1)))*85+r(rev,r(src,k+2)))*85+r(rev,r(src,k+3)))*85+r(rev,r(src,k+4)))) end local cut=buffer.create(size) buffer.copy(cut,0,out,0,size) return cut end
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpjhG_0PJr83N+0-OTg5O+bD|S{vZfKRY0LtK%p7UKq7#EfmnxCSPd}(n`nq+gd+=Fw$uoh8-_xSX}HJukLbu)OSfBOcXxR+_GfB3S5XuN)l~ojjRTAW!vnTjtTCNA|Hb;+cwbn>*k`O-obR<I=2B`c&0E*G4%V6U*3v6m8-fF^r!J5nh-sQKBQzbGNdXWK4M)ca>aV{ry<=zc6?4(d{21O=>iPFM-5AmmRh08f-<m7ul9V%@`C2x_$i{{J{&lT=-&U!sHL9w`Hm1|g<jjWSO6x_NMI=9!$f;l}+Y=OQS3X?C8@PWh@9QP*)j9vY^)Ie}?Yyt$q)f5B`Z4Un_DR>g4>NX|2NW+;D57_qFr$3mY_P`rVvV_Q&SWr|oe|L!??1fjx<@pbJR@G;HjaP~-#n^|8HeILG;-dE<XBn7ksM1_RpaI388@!vIiFSC<GK^hO<v<hG3!it#_t1tOcM4^?MG1`y%A1!+1N=;5*0;eKa!2Fi9Sxq`$#2OxOMFlekBz7^f50#l&$+VBOX=QNy08tI5<^4(nK!{LAuyw9q!RWABdNQ!jW%1{5+a>>1dpPOmI$0#byM>OH6R2Doyk{xCFnGHm>`qFdOk+W0u+%QA{%yg}vkhq4r}JUybLyrq1_WdtE&1uJmq;?XCN&U6&Dn&CieL=ZZD8`02jXW=yLs`4XVMzO7Gdwy$f=8QYlFx?W6cd@q)o^jTL#ow2QHt|Xc7tdHMLdMo(8?YK;yRFg^!xeVkckDL0&iLb)zo^hhvVhvF?QM@hR5KSGfPKz9El<sN_S%|d4R65#+7;Tl8jTwDffmCFkmC<GyeXbVX(MFb}*RqK$9yh{;-}I<PEwp7E$@JhOdY@t!Kh2osB1vu8=RrNa-oB+(+piX8r^o(RRB9hv&s8YB)k5>eE2eLo>Ql~DCthNn+Pu&gilC<On<|RjJnr+`d%omJKYCHc$vRPv9H_rX_0jq^FO<#e((^i745@F<I)tYRzpv|593nhGU)bqBjPz8Tk#OR`=@~N+=fI2UwYlI+-uH4{y5>zrli4`KvDxg4*;_^QFB*(SYebZ9-&gXYm~|uH^*(CcgR=khk@J*v85j03BQZfCPs2%wy&Lf^H~dDepZJpQ&2WR^Ab;X9Qc_g4b({wiew&fY637_69%d$H#Ybb<Ioya76MmVxO#3<tMOKp(`{yI^xYvltba-%lrbGwFi|FtG`4J;78jp_6pYZs25h}j(b#OF(54jMF9{vb&p(cI@Wh0gMaiiviI+GWM#vTS)$bm?*k7wkvutXc_*X}+r>?2;+H15<>cT}NqB%DT>aPfA1`$%Y9r<47aXU*8=-kYt|6~$_sv(}i!`pUFgZY5)I7H#$1q2<=h!@cjks;zkEOLf+GYpXTIu*STv6+>PXud-lEJC&Rw@TS)yVOT?hgsp}YO%2FJgeN_thtYjC-uhZwt0v)0?X_3e&sO6rafR_Vv)Pk$<;pFT>;8o!Zz(>BauEb&9ait97hCV!t+W2Bt)^JjdfSbu6x)klYoYgA6yKfg=ygyh$xQ4^<-i=+UYBpk(a3dKh{Y69agXf0$BU@E-oufZv3lLBFTSts#I#;}UozCRK`8|gN|epH-g!-H!Pe3`TbnJe7RHy>JCcc1%f(m`B2PH%=5m-+e?QN=f{$J2m|*giG5E5uul8CngBB$gDy6P!JqPZMt)&@-5NZb{4=%_xW4Ab=giBkP(1PL&jCu>WPzteu3%CB=Z%?Ye`u@h2rX-zT=M9FzGIqgeETy_`%wk~K%9GZ*A*%|wY7UGBgTaVs-4(NQ3$u@tEtv~*F^Aq*4D4TOJ8Ol-HDMN3b7}UZ8I!cK!m`!gOKTc(vJJ<zZ|h^%TZvs&MdTveqQpT7x!NmRj9=e5uf-MPxA`&5`ny4?g%?VgL>R#Z3?&srC`}raT1+IAE*POiEk(ejnMzC@(}+odsetK&s?}y)y(*p=Jkj`Kd>(7G#HOvYZi}t1Ro_}Sc2hU{?rJw%Bk#mAE5+Aq!5LReXX?gUWCEDA6JLu-bX%N+UGC+wFP-%9p4D2fvBr`tDJ&=?nBq}X+<uH%3Ii9etbqv`w2&Z(n(g%f1Q#0b*LhldH>4%XG-GY&U;Wy$6suV1u5cD=apfgnNbkk@^S)@-81Gy+2D_N18)vOI)i`T=?_=3kY%@~UfmDmIz8JlB#&+Ke`+CuNRebH+PyR})*4XNwWY%$Boz~7;#ZSBQWmb8dXtBlC56`llk2Rbt7f~*NP;%kI0Sq1>q2!`uLTQ5%2Bm3)5(%XcPAE~IsiZ8el?fS?Mkuu?b&SvuFlkD3j8LF}4+_KTbzh|Se3`AaqO#Bpxk68k@BM4$S}mj<qGbF${P_O1R9wQjh>t$vU;Co7UYl*T`DRV2%Tk+C8sdXrMa&q6!H?z2ifi?r@@K2otn<|t(-u>!ai%jICpq9y!we-Hrk`Pl35ObTm=L^pfCihV#xkDPZcOLv!uIk&00d(|i4l&|wa@FJ2ODyrVTT?Zc=1EYhX-CvuS1D~7e179*x`h_t=AP>Y)^_^n`y0iDsk!1kk~komvJ5RCsYj(@KE|8f)^Ax@B)Vt5T(h27d%Wp@KBneghT0uX+rSAffpCNsG&6FP?~fo<xtw8WJBqK7a>p{OFeV7M%^>k@iiAi+?Iu0IKtmz&H=s6y7*iOK4qr_4Dj%{nCRWejhza6eaM+mK=U8;|NQcpKLLIiSxL$TR7GqEC~`wEA~gi$zztrZNVzTaR+SB|%Gly6s%gblr;i~H7mnlQO`iI6Sqb&k<XN?Fu4({4!t}gS@5|DA1DlnQb?JItmPUw^B!(Zu*2|EEVQa5DEymVbbcM^A%1}e+46Nv-_y517^oF0UmeQKPvJ7ZgIK4D)(2H*;a@kJ4kuSR;8aGZMO_E1pi6)60w<pm!6XgrX3{K=ozM4XoYC~`tsxToPio9~x^}<k!6J=wibZ2}q?AlDR{a3Xa6!KtL>qjvHVXoz%8mcvWU79l-7)OI?uAOgR!L4P2LZ9bluPM!W*Il)}cm__;*QYk@pR9wF-r>3~^SVbH#Sff79wLHDzQaLTQf*r{rw4C<cRF68b-WPo9r$&y<Ho0+_9U4J2XS%hCb&+k70ZCkcvkw@(wVJfA&Y05W?Ji2uf4CYYOPSEGnSeDuG8AHVhL436+E#;;%bGSR-z2lMQSxdv|5ajhdQFHMj7JlpiuXnxa_QW9HrASz+=SZ=A=S|$k@0{#0fiQ_~7?-zj4oPp-gTbOrQUObdrz6rwegpa1kz~hf?dJ$IWca#?NC`<fkGnPW-A0!#hnRMAW8FMe8sbAm<H$9<h_4s*Bi>0ZLhAn%FbopLD*{`Cj~(A?%b-Z8RRd(?b<ohg=IOaqOaa$tX}_+-x#r_OXGzhy7#hA~JZVuQ<tAZK)L@@{t2S+J||YxnM9{9Qls}<agS-j{}s6n4|Y?Wc^z84-4Wl2s||cq;n|NoXdzZ5+SO}TQMW~Xc-5{+&a1p6n-VZk8kD(g$s%3TGk0eA0whJW<4tx#qNb1JoA{{)JgEE5ug08PLRUhjW83WgIDdHHm{yD^L&irrIA8`3W~`=3}qDd&;cE+#xR>YvT|!L&eaDpek7cU3=sf66%R9wivWP}vD6U$kymTvYT6l#sTzH8aO7(@6_d$uWU$fuNCFh+V1Lj1Fd4EN#Sn+;p$hrALwO4Hv6#dx6yXFJG?-3OpqQ0%Ed}P3=T+G(oD09!%JvzY=TlX%MP{J^A4taAs_UTGJx(;w)M+Bk9D#J)W`dy<LD?u~+9>njU?@K)l*dQ^Jm}(eP@hST;`Di5Yg+S44y@P;V|M60A-k;ufeAi~Cs`>h6f<NIN@`uOMH^pMi!>6=&QlZRe4}#9xIO1P9lfDJqL>B62DVUWh_bb8j4(@MbVA}H6VAbOYRrx$E$)>xsyg9w;DaOub3!>UEAivwk2nXJND&0|5XjI#4^{}_1rO#67=Yk{33P%sWTx!~30p?<`v$m%XY8_0!1skd&R1T^M;sFnGbm}WfeQ>Y>ct7t82iW^fj-UDB-OzO7fe$I7o`|VGN>?}Q2OA6(&WLY^9%qf6openLgd~*3US6S?4*7o%(};o7<C-bZ^lf_y2c4Esf}kq$AIq(F{2cb6=S5ZV8Nn;Ea-C`NudD4Pbf?rP@S3p2vISLTnA<)BA0k>l|_VaAD(BbD2gHg4C$cHGe1%&@LU9dkm<vrDM%=$^?fY(2l573$clwGf+qO<u%P&V3g2-YMV|UhdrJJs04bk1sSIk)jRPR$WZO)5)vy@bYGLeNOV<~%SJEt-&$rJ!CEr(a&iUZ?ed63!EfpsLN6(xd?v;EV?%^{8ClN5D^MzmtRwn#|8g-k{LqMa(UP4kN8c_EbyJtcSJNO<`<0#%kvyxg%){vtSu9k7D*g9(k#5G7H(d1+mAG5B*`RqX>y^|!;%hBkiNc7*xK~w-D6Jx^&8Nk{wDgmS=!>AabUaUMCr^IT@diYf5+D@Gq0&Exph!|8gOR~|%agE92+zW9Djz;cB&f_}V=1m|j0tx|b9V5=JIs<inNjFxrQD%CAdvsh(Xgsv$1z<Fp>3$Z4wri_>o$dIIJ{5bbG0cR2yuO9m$Zv{kuGb{%oL#A{BgXXCE95{>|C1A~>Ai1nCyqjo_9q!r6K*g5=<CuHW7m40xP?4_f-#F-*zRKJ^MD!KvGaAEuUM^rsr}1h%Y=_2rMYqu9U9D~+RJ5Q42J1OgKcmIqnP5$-MmlhqNZ-WGaOvl#bQ`E;a+g&fetLzKyziRJ-{-hT%=IS;Hq_m2k0h4eNb{?gA>f|o3V{Ad#lE{TD>nzYrXmIdSQF*d)2Dzy;xsaV<yxMr5`4EQNfGvz7G^F{nXZ6sm`@(G#np}^VIigqKdjZXY}Ek0y+YYUZ}K?4ChfU5zUMM00AHXBViaQ9vDkSa}jO!9h6255(#diL8jzbNFrkpGXnwu0ssI600;myN<Q(Bv7nuP<FM`HPZj-A{^G_cHHLE8%=~r*;?A5N%r}NST4%RTb~9KKI3=e@Sb?+oWkC%7<A`Cp6;Rg|tn<N0zv5e$7#xsq_M}_{4XG{bmhOuJx5hTvttfp+Zrd<_c-ICe>n=!{N`x&=@<NqEx;(0{)aG>i4-V2Z!tt`lkik>gX$@zfMEXvvNi9O~WwSouO9KFy!s=4qB$);8Lu>GghV9sqpg2mX<;@aTYOn@#G(i?um%*;-u9tU*8iS~u7S1TDGnl|@7^Cj@R}%!@8g7B)d*-oeCgc*PQeB9>64ZJIO;t{sR*5gx`SS!xn21wTSukO(FWu_kIbifYeu5RsX#}n_&&;S^Vi$N8!^Hqs1&R*bxcFfOSUMR#S%)i76s)Pwsow^I5>=<WG*>8AW*B>zk-NmOhN*_vdovi9wh0y=t!J*8bBaTXcVUW8#v9^!dDNL@Sa8p%cZFiD6Se^jEh0J~2gLYn^oOLh*BRCu8(@mC(OrN$KJE!IKlsjn?W1q=?xyI@BlMP_kFftz5mfEVSWng%dfcYBSp#IPgvR&;o*8$P)&$~)*~}p@YZDc+p$+La&>5-h@cMe~I$LKnj!7nECTIEV&j<&Xv(pBR1k^+|D4(>T)RJ&#Oxr0Rn}rAaNo#vj>=v6PqHCX~zBO?!j*rsQg7tSp_x{H{fd^*#QiQPv#M(!WSE+)Cd94sxt7BMJiPje!_f&FJ2T^~~Oj;}JWt`s(3eQa^W`vW{vA5&Px4l0|G8&BqPjuIpmdSL+{F7;{D~eZ{!p9ak3y|g!LQK_U9ggR>>;Ng#2AN)XItH4UnZl?PvGWM@$S{St{Z`i!p~0UAO)jJ%3s!-MB1`J_ZaseK=(rQJ_J8Q!8H$M|oEuDvhM-8@{c|jbY!!zjRbmWQiBG5yb|4#wB<2&_1m8^NS{@Uq$S!?fa)g1lFYPfH0gDS{aZ)4^CmLwZTtmb5xAcS-biETTMvTg_3%6q&pTxWs=`mDxyrzg3qT%lsgZk_MQRDX&67cdiXl;e-w2j#{h2{Y!H0iQ1b67@ftD1;*Y1>aWr!YB(n9~t0=W>5?<0=6&gM;&s&`K@Z%ub3$&jxV7R$Ws49Exn<mg~!yrI<YElXN09>~v9WQHUuQQD9=G@Kx@=$j%!BJaLcGU|QF#4~la#Cw6W3q$mcOMxoFpcr%OK<hpD26~d8GDVl@Q-8e#L1K5-0e)xK^NZ;<zJvdBx=B1cH@xdbHP8uJ+YY|hAH-^_;n#&kWzzW%fkNDQUM_ZI1*;HHE6#L*AAT)lpsU5Q0HT#G21C_C^gVyjgCBkf|Ej3maMcZXGu<qJXR^=O~6$s+&M0N@x(-#2<DrA8G`P<EsbHPC5==n%SP(V)V-KV4)!zO}cIlN+yCOIC{?|5!E|9Y6vd|B@@b64o-JA$g|6mN_J*Cvx<Nur}8hk=2>^Acth2SCkb;O!zt)p*vI=aS~O*Y+7?e@;3Yi~mVwX~gLVxYsP(Gk^L|h~SKk<t2r6xY9#}8tryNJ_<gU2r04ranYaOjZQ0fh+g}mnG2*TxSfjshhJ#=mVnXuR#$2Dp{e<ahu{k1Mh5pW*=~UW;7B`;%On7EY|TAw1TwT1lWq*;nmuE@6d?~4UhCrH_h8U;W&_K}XwKe`pd31@!^J9idPt$EFDg&|%p)Ck17Q@Lz&SL1GlBX!86mo`k^ug!4X=>9xp9bdjO>c?m{rXvjbn}B54L1F?IFk`PDrX<{}feVj`Zug%_U$36c3osCyHucUq}u|k_j>sGmdanfF(^0WW4Ns>X37vo%UwytrVz}&Y|S-d=l8PN8B_b4L}o=AY1pn<86+%6xcqha#7z=7^>FJR>ZAwdxsab9Tb;1g@--EJ;{YilkU3IklJdnz$b7R27qI&yD|+*#O!z1Q0j97UKj69y`Tl^+<~gF9Wtpb$ajK5eEm)NII}GrItdjA|5<WdJY^PLJhNI0Ul}bmm->%JR|86b3@X&>11)~!ca+m|xw};z)bgxzXVEV1BhXM5KMHgMn+W21uj}<z6_N0((UcdWX-UXL7?0>^VKd9HB7(PIpw8SRNQ#+LttdKFpY~tfLAoVGft;kvApOnOsekWKkAB%;U>$X+9n0{7kSWqn_Dv10IeLR-=DFossTz&d@+;JA0!hyWa)>u%v4)WoMN0FmGva^<{q@P92he|2SO%a_C8Xj`=XtBa-3}8rpC?v&B($Ya_FN24deGK6XJdDwC0{OQh7<SUGC<x(14k~^WjQq*2cd3lhkf@rE~-Wf2?ZDkw;L_3mQ~?-9;vh!w<Tzs&2Gu3xq83qRp^33#VEh_z#w$8VVtxxJ*q-60uKogVlcyBLKnaaPKed=xp<qv)(h!I@rvsrNbix-Ssa%#U*ZeEQi?f?*DW9#-wPeKRGrz&vPthYFK9M3l(5;bLv}Q$1frS>l>rR_r?JWU1^;P9Dy)FqBBDf!x0iLPOHyq^k}i`#RPOr0Er8fx0AeX2({$L$VQ?FPJ|)4$bD?yEj-#CP1(H;AHzzk7WQ*qU3iJj&`caZ`DU%H^o^m_~5ERa2@IRp;VHDhL4*=uYM>YqMnvgiKWa4*F9HB{>FLH8tx&R>tivT`7@5s(I9nMWnO{{j=dFQ(~<ZiXti|k>-_Gs16<_yq7iZ<2P%`~QK%?5v4bVjEDY!uZyAx;!Xw-85)Mw-$|4zeyhptDqPOFSR+VjJkWXjo;>``h40Vzb6QK(LeJ)*Yucb5Rrs<Ki3J+(Lj?dmO#1Q?-ztw6bit)1A+-Ti<?P*3YM4i^$=-0dq*hu1FSbQxnmS_?~f*^7DsvqJ<?IqOU`s_j4-Rgd#{v+R3Kv>BdwrI-0P$f!t{bt1|=ECCxkfg|Jm(uHbgi<rlkf`n8)gz`Ao>6Ip-l_c8tT@SRK0VLJ>koMQgy$stYvsrYThN#;45ICv`i$U^(${po}zO6F*KHbLnywB0zc@~Wu6{tGd+G8hqjqA>m?x1X%_^HWqO15S`#A8lmU1hB)dn8iZ{==w{}if|P>a^YF&){TBOBiOL8;{X>%pr}GQpPVa3g;CZ(B%p-9g<b)3p7zuzf&&VUV%3twv&@x>=BIi{jLt^Kh8?7OZT4d^fBJ9`O2siVPoEXyY~&$_E~W<DK>7OFPJIPhqMFbUZ?PpmTMvafM1?ut8eU)lJz|h04B5KPg{0>}vKzf&BtO2vqpT)C(=1{~xCozqH3tD)E>cwEI_*nb7z&(>C+Kt!s=?K@yz%1&Y`lBepPVGXv|l(7e^Qg-B>;byl-L-kiZvPa$N^VLz4qp=^C4KPP1h*C>6e$2Mtkba8<h){nOM+F2gNW0=r?9ifR`S8v4XG}ARNxxDluqYMcCT1@+;MoXJz$qQgbpvXWbYFDU}S`5GwERf(zG7+iwZg(d#j^dfU3<!PYKB6Y=>1w)T)Y<&nb;zeI%YoD5N#37~oVs5{pqs56H`j0INELg9j{qxXMxXy~GKI-i*0q~S<}hJO>Sha;@e6Hj&}=?38F5aK?8sBpFF45s!t1zX?Z(GIPb8#|ri@U(r3wUjX7Ap;$Uu@oSw>cj-rRsobJ#u~6g@g8Aj7RVKsGQ7Kp<H4W|?Pxz#2(QXfM{SQdZ=0Oa$^6-w{BA+i|Av6dN`)HKXZGmlAm%NIN;;v&0HyuwD8%ysS?3uG#CspmK8b6eX!;|CdbeB!pia5#4O6Tn2#<!PvQomem?|*P`b%Odpc&z~m@ME3Tke#-<iTB3SVAI%BIgy}rMf5S`3lb-RodL4TAPf;N+}IsO!o>znS}}We-y{B03NCw%y-%miu1Nh2V!cosInBvxQ@6{KjIWh?lz?yZDwM-HJ{oycvToS`+59QC=isJQW@;jRec8P!k!wWAp+;yMZ*#yq)lsU<a2ija#-a+aOj-2WR?)2222iz1NfYtG{^M}NbIUa*y4Ry5f9C8z(Ru#k5V9m7|IJ9yaJ{~o36+Pg=blD?*V`@zZA8U9sr20H*Wd}Znt~MB+1J?$VhXcy+3yBTJxRPRwM2zE7rB@t;m7Gv)$Q1r{kAT)d)reaJWPJe1YEbT+jv<GQ-VhPJdh$vJo@gD^A8N$@a(u%ESsMJv&NCjaPuai6<5P_K0hK8Jy3vb8Kx`BF>`$3~}&)lE=XWj|1Uq8Z-VZy*7K)`Gx|?;%lOc!Dk?e8OW3jKN6m8agLqhyq^+4QqXhV7%sRRk1o&2*kn89(D$|2-#K|~8+Zd=EJwHD>PnFtibL1@lP~qG==UV}P$p0a)*?qtoZ}6x8ViuyS0jpcH4hrz$f-ue0eNxp^kpM~F4}AxP;laJ2LX9xVH-@NQb-T6qr!)}@jdNGkGmS7sJV;hqJU87uhe2cfutdc$PprbaiF>jBS?>o`@s7d3QY_JIojwj38{?%L|+5tlBB0w76Go(8N(aS${D;!R(&%Bdg3>v%G81BL$*-mxnfa({oeODWnBkigsA7v;p&P>lVxZxv;u<v3GR3c5vF*wY%<K6WQtH`2#V;_Xexm3rzG3$8n@_nzKz+9H-yR}d6`(Dg+~Myl1e<Z@s=e+YJeLXKmk3ehQgg$3}NQ#^8lZG5TMp|49wmdf%201`8KhaG&rTz`3B0(Fe$*y({!Aq=ga;lN9FhfJ@viWj5Yy(x7g%@h|d4IB|DZ6)hZE)TJ{N>tv4joB#+i47%tvSjnhoy6-Tx8X58H+JT*%>=0TEi(OJk=J^D2yI#z}*KSHif*4njAh9+yvNEz+SG9=1HTPYyFR{&yo{?NT<;ouC0c(9r<Rbbo&7FMUm5xmq|_=d>Nc0oln!7op8GtTAF_@Cn+kYNvh&&p!G18zIeMJ~#E3qNRdwh7OqE+*tqF@QS4ebimTIPq{M0F@g<vycje_mlFW!>r@KZ*$Kmo~?MbYqg-LFYixY7Q}v>B#wTC0(ND}0=%7pmU1}ZFl-(X*DY&aLyTRqiB5CcOtAQA^gAmP_gqrp%>aGzb>=kVX91d<UFvzNfI`&YYyX-Vz-keMlr;LiaoySG9Uhyz@XOzi4#!c@*#3yyr}-Go*(u5!mV1{vd6K2v%I61}fh_V6cIvJLwVqec$zxJz!_YgqG*HSQnot9G!bu%SW>BCm?(M2=P%zfW>v*&bsMLUr!GF5O=zViJ$s!xTQ-0BYIUr`<sCeX3Vo}@CO3Q^Y7#-%?*O|zUU1rB^?VA{JrAl1H!fbUl5Fy4F*6RrE^UwzN%S#y!K{)4i8N$B-v5B4SDQnH65}CRz6IXz~8OK067YurpWU%m6?_ay+rH|!jV2N@%Sqe9A)#l7vsrNiY5;AC_1h}Z3MQ3jDFOI*8yiLv^;sfZ3C~c{_*i0^isbNMATOG4$UeiwcJ6Dz-fKsVP1;l4FXOx8b^Ees{%RIEBFovCCb}Hi6C4iQSp3ajO%eo(7F@Hp9<?(^;teZ!n5uPt=;Bze7^>S&7q(wiz5{IA!XUADd7_vz~7)#*((JVs|pGi4euO8Pp#q}+0?2FfS@87@>NP|<6!N&a(w@Cj>t<1H?f-6ALO}ijWLw#o1Zx9X@8kF7&Gu@pED8rN0@RD@uDwN*!BnI}3LLVc#Gv?mBYE<@hw?9m<MOkG>1sHq{kOa`R0I8|zuj?H%<^)#{$9AeDNyR=x<c>tUzLs%8U5QKE*v?YM7L?5LKgHwvj%ayf&4~KirwOyqNh>F;HE``E7tqL9UzW%@xxZF6&~j^0JX5z@Z(`YAmu<vlNcTF}^!>EG2l0eS7hiY27rK@FNUp+W_rg``4z}7Eio;uq|2bqBG&_C=omyOZeL$HRZ|bERe3@q4os|aN^uzrI<rc|y4_}sv_tt9+LY1)t&$(w9z>amC;I-!7dLY&;q;D1X*D2?AdVcy$GOeX`EE;($hTn`w^!kbTX|6pWMn3Ui#M>_at}mGJ@=^rhEDqZ)#+UgcAqAuVaPEg>rXEO2#C!r+rY1C`$VlcSYJ-Blr-dPU?M;<%F=jT>SBjVh$Y%0i%f<Rzz<x-kqm3WEo7U}vvPvT?8M0F`w_q>#0GAtA^UE}bL-YK8@g@nj8<R6u-Ld`jLHotm0OlMUJDwAc%Ox2z-+?H`m%sWmAibHNpX_ye<D_!O7Ot4%Bf%DYdp2dXR?icXB<40@_oDoQ2;c3W$9+W%v*&)?3#<2{DzSwgmZT7kHn-F>lRS)~3U?%@U<D;r{ovKxTzwmkQk*e3=r>3UUtY^8WWEH*7^Jfc2`lhImZmeJM*uw)2&AV{J{jMBEcZc?6!Jid5j5$f-W8@ySA`D%cN6ObdngUCx*e(>$${ivP$W9Itp|fbQiH6+!wwJ)S2xRaG&PCA0=BP*nt(-X3(4|wn|PUz(fEjxYow#Qk$_nDVLGqD7LYS&mGLy@YP?A~jgm~`3-CxOBgWr|tk~iVzkwqnk$1_Eq8e#mglBU(q?{1=FoI~E9|^d#vgYe8PiQnzY8To?x^SIIpS)r6Vwpd1W?QrXPj}U!N`+pGyfKTKgrD^YBZ30MMlAL9_#0giN4dAaLh%XRK||p+Xe!%^#+6Op2YqK{o<A)Ff&=B|)hRpMfKJUX;cwk{I`eR^GXv*an7{o@4Yrjh$1~IhtvRsBC|O|$Ik=yd#z%0*@%rmWY<MCk*cTpGL2*WQ3At-MnZSI;V{rl&gL0&j(KNwy#`hF+hq7lp$-vM}1<*x;ymLn6a#ya2C_7X7OcHR@%J?k+1;ao0JII?|J(&SULkiYM=srke=lr1d)gTwhVXWUw!F^rf&s8Es#yM;5LpqrELY2HfMGzY3(Fm148C%$o+nMWj0(EHk)nTgc^&{06s78Wdd}poeLJI=LQg2hj8it++in^G>fy9$$X}Ei|T&EXc=DsI-<l#r2V?ZvI`ZbPln1FuaK?TQlGleaZnpVf0^BA^tu;x8ZsS(CowRh4R;nTx1e|*r|{U&VbSwc>cB@XtNATsH?V0k_%5vWNodZh?#<C=gXC={MIazxFmIvI|WEe|vnam`*=CKHNj7?TB(#R~9<J>e}0H-yFZ+nIszvug6S8oiUO%=d_Ul4=}IcjtR;5R7JCrS(&VC}ibd1!<IL@15|`S|eI@^>zAoDRGtsR19OZ223sOq+qS?beG{|PqJ_eHo$6w3@9W*FSn($d?Qokti&3NAqWZ4ySwhe)J>utxJ=aewkmw=Z~%Nqh+J7Y0cBdeiz2yUR=U93QZEG75QS^y3Lf3R*hn|@V&Mub$m~0wZwcBg`c&<E<|AwU%FdV1ZuiL^f)*r4rb~E|T7z4t2(KFEFP_YpcT647ge7zqWau-!3Bl-AMUM~N9(g4Xq3*#nXe44?W@DGrZ%AU+@5t+{!wY0Jx$We!pl>|SSKqLT_Y0hiM760{!8M!6YoNq{{ZnYm7YpDip8#e%h-rfSj0&3jMYrkCZ$%?s-s>4|n6`_d9SFRtu*&@A2~*akmFZ~yNnadNhzT_Rx3K<NkcsEQ6S5ZPC&joPWu^U<VVW-eTW{1}BPLh5v(wj4=nT)4QJTZ-Kz~o0H-(dbxiGuty8$I%Lz-V&3=*NWB!A=wF-8o^M`cgQec)jDPI2^9N%#h{;nVRstnt`a-ttNkekyqv;dU`4bY~t}t!kir;mT8edw`vkiyEDSZTGfj?#Ut(jf({$%*YD>_(F2aH8>>c8Q08BI?Ktax)%W&(958dA^VJ|%YPsh!H{D+zs-+5t)jua7*wxu!y;Iqvh^>*I0lW+Ma&%P>M&Vjkdu~UKqc{4)oa96nycbU5(zF^(OTNjh1Vr0f((rN_7nY%T@Ul-k^_*ZB~M&zZD;2pl5UtQdL!6%%Ti<3ceOq}rujTk86FOi`b-HKZq+P7nLFW`WDnAPKFnk5W5Lo;kisH)ez)L~zyY5$7`Cx$nSw9$X83%D@7IAa12RF2bsI*f>RA>`D9$^v2?0a9R~zZCiy6*bSF%5DR6OQ0#fC{h>uXfg-JGjX)S8Rs0P?DA2pza7+XxNTeVvXJ{sHLQ^Ll;~j>JZ#VdeoaAWdh`{EW9aZaqV{w|@}Wy<(90OllKt3#;T-p%Qe`Rtu5BQ~|*|l`MQSkKy~|ahd97DS6_lhKiOT+uf4J?7IJfF?Shyk=yug#wl>i+UK|oR2(Ht`bFjyCi4WtYJ1LHp?aPOUzHT05+g6qQkjh2f^^A}U@$T$kGR#?oPeS@gyv1t-@EvvP>w=?(gUZU4y4n)q5W|WSjqkS0hgxf2NaCFnJp=iJ+<Cm<OFl<6_1V=O78wmS4|VTZW1w_YwulCZu>{ynb|EPgqTnn4#xD~jJO>3s~O1&^zl1=Tea5L6L9h&+rQ}D5w7;Q-hkz9R(;z#()%*l!xdxF8R{up+y^HWuv#mU$#BtRWvxYbFGD0lDpAXDGpHR)&|t2uqm|{FT}^%kEZlG$Dtd5Y{+Vb^%yf^}`LZs1O<C;d{Xw6wFowjgGswdoxjE0RZDV8=)?<^25hHk0fb!kDcq~$Q2>X@5x_xUG-sC>&x0k6{s5J1#;Wfs9MfwK<F&^bWUU<oe<3uJJXhpFOn83p*n}d=#tE}YHT5sUz#YZ#gy#F;%1(hd1UX1Q>3$LVARRHZKP+l>XvVdZ$)@m=<CXoBZH?Zd`UvF{+gNx0Tiat=j!!mYEWu44A!)$6Z?9{t{L*8Y5TdyoGMAJEU6r`Q9$W}Agp_Kp=mZrNCAT!1t9pxqp;djoCn%olxY9RU(LWfVVit26oc#~yYN$gx4EmV^L!oI|mL6I(FTLQ~*V<SX3=eAeGNtlPq+Db|N6M{V)zcqCP%22h80sr`|HrNp;SE3%uOQ_-UXn^A1*s=`EaP%6K+Kz=k_>Sv}ftEFD54m<nU0(Qep;5Di5cf^yc49_*G)!K2ku4)6c5PFDHQJfL^|vRv1I!kSdp9hb5i}G`fCVaMq!u6$nu)8_X`G4GJWHCfsoQ>pNkN(FUXWfT4A4iBlp9_gEnW52Ap(C|lq&Kzjm$Ov@ORb9kAP_<tPB6|z(Mb)oSx6PV_0XkOim+`yGwVJl;e+P&fF?@eoWvE!Q^wC=Ix;A49kxP{j@^b$gX+dg8%JfGi?Q+y1TC7iFUvR{rTBgTJ#uhnl3=e4nZcHl*)}b#`~v^#eunh<*aC|$xvCk02}i0X2&7^8NYG=r9`ufKS?>;iR@`Dv4nck5H&Ot%2TMWU<^M+OWGjU@W(A6)3&6Y;*o)us(oYFNQ*d^ZrtEPNQDXUHi9LJ^dLeEUeDksiQ%VR4P>dQY&fM@k{(5Y%<gI3%=keSZ+c>Ynw_$yjGTzSDm7x7iw>Vs9;AU@{zFoYaA9x*Mh!VcKu(Huyh0hfLJEnIjvEdq+b$@pd5M0oTla{0Y@S;Yg7rsfqNKB0s@O2la%-oC!k%8g5?Tn{@it|l-`pXRrtY8BlXancJOsb&$!{D&PV&db`<^k>HGu=dDM2XT*&4{20BD(9ppJVZpkXNaotaXqs1LaesPH_<3_);;Lio{I3}b>{fm8sz&K2$gLs)FpASC=9+9Ildw+^AY;2WBvINPbK?LAotqA0LpnLiL$-+8pNLfU}rbFPcr0)$DMhOs4Ac@5TyB!(K^QZtS391ybpcZeVBZq(#oH?Pc(PgU2`-j__O3OngJY<FS**>Rmm@c(_=tD+W9J0uh=W0`)XS+eL@s<cgTxv#-DE*{Euw|FW5c@`lwzA_}v{iNJ@312v+HZBEGS%1Y%A(1aAB*1Cp%@FL1?G!CDsp?$M-r2X0q)U8<2Ry-UPY<~tc5WoGISFFL)23VG2-%5A*b!yfb-6MdH94<_XleqX$xs7;og=ym{P_zPFW=FI9?vEV=3vd(PfzCj{VduDE=uV)S99HP-f~L~d7I=1+PTt&aFLmEmZZ*y`j@RuBwPz}oG2fwXJ>lyMEs^>kY5i>t<5G25GKU?>nWrb!##CncX8<cnb#{o_n9Y+8_*ssOUai#2#?-NOzAhVJ@F%<9lNofjwvScvxjwc%VCOtG{TQs9^at|!Lc?fm*aF!g%C3EdV}CNy6vO2An|ld+m}UO8~r|;4|-*>q|us^U2)$gmAtbyPJb}mXp382!1&IADt=$MUIN7>9@#Z~q`jwIDmnVP*G6~1xyiE^PhYfX^rm}9zDN$kZ=g(VKTJgdx}FptNdRxQI{bf>2v7p+zcOur$HK*5-~S)#z3yRS*vFIYULiGREmHcaXnep#Qy;9TqXB&s-#*|y>GR9oq{t{GWYZRks;UQ|2m#;$+5yx7pl9mNwU79%e<xMMgT8;=Yt$NDmO3gqu7Vw%NKu-aJhg@XHl8(cD>{x$EkLA6U>94=y7CrprInXkvMD|8x9{96lpkYts^AoT-^m$a?oICK1F2!O4OCAEvyg==gm1Pwol%Xz8vSkO&g{Iixc9Cn`8J21SUz}y8qSf=(=L0t*`4eR3|AO@4hQQpF*U7`+{^uu%-7GZbuFw&-hhF@LBp}}1$3S2SCvdp1G$;wE}G60&kMG&tE$rnz4wE%>b1aN%+en=`4Q^IA^}fw0D%+NTNIDKARr)-1sy~n5QyvZ>%t3bWm13ecpi{XZguVb``G)0l5qxu!EnvKs+BeItWw_I>phz@QO;v{+Bj6(v`f*)DoT3l8TGd;no&PWA@F0IRqQ^#muDBwBE?RyRWB&ZfO%DE5LRgu)Vxdvt1!xSS&Av?I;Jug!xWimjI2v#WwIK253m54$lAlh^Njit0w+pf0ELKz22NPPia6Md&497$v#U~zvx@Ax)v~}Dwkk)C7UO~dO@~ot+}pu5lV>J?jrr&e7?(;y<%y}^$JEphAI~O7dq4W)No@PI?=Z!znmJRN)&+6SgPI=4aU8*In!6%%#&I0S&FMB#0NOtR1&CVjES?rFVQQRkdp!4P&Wk5BjvOH-wL(q=P%mmG?k&d=!cjqfBRfS>(j;j#HV6zMbgAbH*%pqFCuvFD^W~8Jp6@naRw&Cx$oHN%P2Fkbhu7Ll$=@*A@f~m9yp(#Y8lqgWd}XB-4TyZFN)623NZFLSs-YozA0-GzAgA$ABTR?!8JxF64FvON%ZYF)gLNRa*Lh!AlIDgBjV`qc4&*o+@=|k|!T;DAXMY}~J!l%3r58_XRasmX$lgASn_Ws3$r_8R4mZ#rxkR$)1&|?<L0o7~cMrE$HM<rFt5^j@bq`i0)w)U9^gao8YXwtmt>AhuT*)*!DSu4%qO5f%VkKc+7p@emPO99rDZ7+oe<x0prYXZJg{$h9!tt&2L%LNWk;INjC!hN(fo-*XSUg=kePoII<Wk3#!sIARh9uIO5{8_z=UsB{HlpU2B$Ao~2JKU^xs2Kk^BCsRVi>b3N_MNs+sR)Q#bS42G0rTdx><*2$7&LU?t~Y$)9G}y?mK?t?G6R2-m38Qn2j>m#^wdoj9C|T8*cpAE43G+obu6?RPUx{H;=7~ij9p8%Hz0maBy(Q{ay7xI8R3JaehQ+{UT<Ux&Gp`7H|2(0b$)5j@V3oZ*8ePP|jRvF_PcZM6zR-bVt))hRnUhF9l)N)=VW_roiph-NDRRGUgE*qIpEfiTHbp7=PPdz8&iJLd`>0Tx`6(rZc1)k8kC;d@YVGiNdLGNSH#K=eNu4;*|O}o0pFELi|SvVmKjOD~a+_`e<d{@Ocu6gQv&o4(}HW3uiEaLk0+p0wf%8A_HAaP@x13q!GPijLVN>D$Id(@pa8J1zUx-`iKMyT8KW&-m>`8o2&ZRc3xIi(YKu3m=M)3x8B0+rreLBzusnU+pulh=6S(&+qSJD+@@(lrfHht?ySFRMm<AvV=ipoo#d}^#P6fMM|<&|a%Gswd*)(hXkjrD!_=DGp~r<L#4vTV@lK7rA!~HcDgR%?DTdxxqdUH};=lZzcGSeyiQ-B%&B<1!{JN9PmHgH*i&897u25ta!E@t)u4>AZ2V<5{qS-%`#VCBTVD$QnR%qV%gvgXBn^b9nuuZFF9;xofsmm`J-LIOt^xxsh6VlNS=_XG%<?+4DA>Dhj^-hsh6`X1r;^{#6KOZT7-c!~|5<U7#lT(S>*=9_s6|ri3`Jg0fQ-fl84i1h9Rq-)9Mp>5x#SssFcDWv#wc`t;^skDws>&CpS$}nJ&OF9AYy9>fnU}mp0ALum*CJ}f8z7?e;B;AQ1VHo#M1L<hcR`Az?JPYoxTHx8=JwnHNup%(w?ZXu<_>8)bZf3qE<;ewxx@oehU?^4rOFE!Z14dK6c|9<MDZM4fWU-_2Rh3{p~`c!Gr0YVtxS!|q{m%X2&-09k~VPFNKBQ0)WTKDj;)F<6J!9r#r<tbxw-A_){Y`yFu?^_)*hU;_*3e0kS9|2L^`<=r8r-f3BD#(EhVn;oabcf)}pwdITj7VRqzGNLe0IUj9HS}MkHjr{RlF+EEs4YLI{wF2(nqbGt^*pJJDVSkEj9@8G!Hs3($KI0R<9liHAp+J)+I|@KFhpp=XqAqLziT%$iWd^Fywp_pJ)U)+@;3t74K{tS)u9R1F;&B;-m@(jgm(#4P_qKAp}uj^ppVMY4x{euRlZUrOnZzCvIocT#tn^U67!PYXvxKEFHY<xGl_IH^Pg7C2!7xkpiq#4K8u{?oQc-L7H$yhlLr_x3vG5}Y@VA8deCd8&^k#H_=*!9{5ke#*0MN!%o-Gf=oWpIO}{Qq14yJ=6deG=CY5NPxy?<3fEzrhZ5gC6ya81LDXZ=CJY31&&^*)HKYb6xNgg3bQZ}Bq9?EMIxb4Gz)*!WJ}Ws4h59RC`m&!hKzy+5d;VZ0AL^t007h&t0YTz0>wX^DH1z62juSe$^COTiYQWo85M&#3c^4kpovmA5H(fb4{S}gOdW06;vToQ6{jebWA{_lId;gaVZ2}^3g0(4zC_{9r#Op$nWRm#od9Er2%P`po<@}`MvR{$XypZIgo2;b#cw&+UW2driHEwz^SN3)G8V7-(5`H(`T-Wx0Bp-EaE&(7!AyLnD9*!QVFPR>vn=yTuqC?b1=YQl5mp_zTf$`8s?Zu!Hk-tj2Mfvy+UsBgXu&->SOO5q!K#sAQVD=-7!GEP6H21-ACA%5QE)2g=Q_%GsfJl!4?FJqRx~=09`l@zoEUP0kSs_}N$?_nF@(R1K*@n2-PfSJ*Zp+2D6O_wRu6QaQ?8%nlA`i#(_I_rE_hmGlnJ3c;imHoT4rbnF<oK}Rh;DTx`8xdh7-zz%RqoFdz#(LXfb-S579xtb_tItw|e<MR&|xbs2xGNhfc}6j2ON)Q|U_<G}wMvWZj{J+^h=`7DQwpM9kwMr|F+rxPXUn7~t-dzvDk_Dx=^k2vlxsq~H!VRQHWSefz;DfT{#ER1~uoG}IJvP^+Q)%#%3<%^yr7pd2z7K<Ww6+5fr_;Nu)S@RaKC9%g!t$7+r7;_y^OpZ>eYW;6`Yt?F-7{xGQMP>il-NJp$zGm57bE2E)ef_2n7nPOibSMJ7IQ+#eZ_ht2mSq{+DMw>Wfao#XO%@Qw<N9_r6YeC6u%)Ov;;!{t5mQsjk^p4nXK-`(#^Tt8rSJAkm7sd`XTqGioD-Ak>15ci7Q|Ic2{pIu-WMj7|-9ltDAd<N{_~7`^-wf3o|1t94A?y&W^_P>@6uPO6UPuu&UGuXjj<7}Kc<xCDLj_yabWDp(fml+dd<py`@Z)_+tCXMMIE~?DR5`$&8gXeeMcQIuDC|2r3otP73Zh~`a^;YnTi3(^$5;R8_Ct2+X*)<0F>2=V@6w{FwkK;I1%W(|x8p;F35}d1?+ejacPH65-n$34aN%LBp~vCGSbxm=6CNZ~WF8C$L!A-c&QBp8LlX^Y%-B=WUY_iVuC%^OwHrVkE$5vPmjYv;rl`I15tL9|D6wf#(9$BNvwQ65*;ooE1BzlnR$HNx-O$pwH|16ka#62+D6AJ^Wuylo+FwDg<P+?4x*aO{(#@wnG?DX^L1CmSp?d>Ba0$652aIgn8k^R^%!_p-kS-tauY)+%>dd6ffy6l^-4v#G8C}f4B$o$PZpIsZoS4ibsrr7};MQ+%OV+Mp|935cVbmAR^Mv}X(6RZakIb99D;mA1|0U;^+*zHjemlV>nFyNC4YFkSxQP10KIKyN703E4dUR=$*@*)3ghO}sOH4^aZpTnDFs^cWY8MV~OW$p^vg><0#W%ot-a{glaM4PH0}_11dh31IJXU#yt)&<V#rkxLh8_8$hw{>aaD3N3XCCWh&kx#1onkyS_Fc&>k^mEV8Ae^6oA5t*C@!NwjXS+7fiul@y`n&ZDqcWdU_@|iswtKN-4jI5ET#0s%{9IOJaw-{B<e^HM7|8&t}yr)01smsM$?X)>#W)7KLo4CiY}8{N<+4&dg21|7zh~{wfcXVUGpGvy$tWL8hTRTs{!|60_Gs(Ns?3(#Jw_v4gXA`4;)(ZRVk{b?$!XJbsT4*-3jhY^yb3_CP%;ggEI_jD1^p=Ch1Ol)^pt$6ze9M!npwBA92A6U+>8=t%4j)uBM>5^Iw~0%PDYbZVr<%@XApn_^8%f#*6XQ=!FkH#R=Gbc4M!}uGCJEGvzWzb6)gGGDplaC!zfqz}S+KhAVlMi7LsD$OwcHi^SGf@+67Pxga&jK9%?WMl2=uK85v{x{jr<58~YK?Fv}$s`8kMAdy-(X8%o#gBZ5fhaV)%Wtqqr%PHxZ9PH*~FAl+jEod(F#uAzt?NE5C)<VgHVi`Wjswi%Sz!HK=a`r9-j25GTKk|h2CUEnS$$rC^c&Ar-&IATVT@jT&OnKM2OWUWMLyse30SNsCGK@cdWiyZrpQd)$u^;uXT@%HwKBnJOLy(^!>Rs><3|8OCZ>0j6*$T5)>q7`-7aD~iODugW^|^mbU~@*@AcY3B5Dn;>8ZApvY;p>^{#^J#RHjK)2-YozPQ<nb&(qBzN+G~dRxLb%n)aLga+At$GqP~H2$zb%Qo2WZ0eYOAuD84`hZB|6%m;|&wq=9Gf)B-n4q)DJmxS8~nN=O1_(H*&>(9TmNPy%fEq1xxy4#c6SegoSz-@p<YT>FE>Rn$-bgy3)vOQTM#h&Lq>FXimjhsiWXVnIzRGrO>uqj4>j6`l7sNxfcN=t0#k<fQMRFX4T5fclK3CHd~&Ifs>{sg$1{0_SjQ{?tB#+uqBZs>>Y+dYY}RsP*AD^`MFRAEePQ18-7IY8_m|D$WA9ef2=lvdu=vHRqLF^1Ru=NcO|EQ6D@1j-+z`V}eh=Ezp|fa_^la(9M_33rz27_is>m;3@>^u32N1~NXb9I&a>9`{c!-FhP&#BX0=_09EfGf*aTwd3^$k6scTpS`e25-8d60x+T7>m3DV_vB00pO$=9isVZV8><7A70f=)i7WCS5b_E2nt$aqloMRB*i)t}^GT9e;Mno_${2Re>V}$cx(AHr+u5AWe3xP>(9INm;sIfg!dcX!Uw;nhh%b>qgolGPPkss#yCh|y%rTSyUe=VqN5R92PyYz-p*JlrWfOW_TQWr?Lqp;U{kR>S%Hsxf#_VxvF&(E-YYIZw=6~He1d$@oqf02pqvt$@L1(JN?1>Hw%U)p<uUNj9+?&c)Y>;H+p$CA=PL;((=RBV8gSB$DObyQR;`)IWPb^<oDd4^-v%#}|yB0VMqxD0+u1R*^Mt@YQk6*U}KAd_a+S$Xv5chyUwd*}8N7}t%fsbNhV&e;?NtXdwO_PE^%EL<gHDGe1^_W$?{8q_}I>yoVqebTq<!w;HhLr7IC}1M69a6;8mT?nmKB&-T*T&K8#%X94IzBw`9e~4S|5nx6C_rplp6A5E*qKr)4~|>dAP%Nn!s?KDfJ|6<@s+S$7FuulafC&+FBXUF+wHWiaiu+{&IH-W6j=cypNcYxHv|^0J$$GAa=W>TpMMu?|5P&*h9g-(nSO->N}Z?|ME^^M*KRW;w#6R_B}E%EPXDr0SJU#eaaz@W6+{4E{buK^tV;P2Rx?NSOeugn0AU3QQ_k%3UW7G0J0n=<s6c~UNwNrFqb`p&3p1TN6<P8XHjgw2{f36<gpc9_`>1frb*G_qqfNj*-g@3h%|W(O*OlxWz_tmR-LJH$=i*m`t0T~Td9J1CUc*ZXCU{{IIk>eOmVXT&yR;t~7CJe!J&p|0A-?0mDma?Rz7C=(QWaQE<Dk>m9w2I{fF&b9^pV746Y-yA!na{niIti|ZAL)=nW_8tqq#O^G>-%+qQb2P0}C`@P~8>taUwJMM=_%{1Iu$H+%gzeey4_MfgFxiC@D*dLwOM@zFj;4C_HJwFI#kmf6hvuB;rv1jdK2B=2XjBYkFHN;kI4jj8Yaz(W-m0+1A6E)v#H+^tq~fRJ;{l^-QN=^#HQkDX;WqCJsZ}O(4UTA!Ep!v#1!)yX{uTR!LH;f)<K1dfNxY&OUpwEwl>dpPr8|F7TalMH%O)akC>>GoX4rGhsSJ>6ZqG29#ig8Ox)UgU^8;Yix4wmg-l{&otzMtR**9`7Ui+rJN%v2y2JNNlF#mK!oIUI;Si(tMN8HHfYT885UIol~LaVU;BpWQLuQuP}BBYW!F;Fq8F2GkX_GVJ=(W*-5;rai~1HSK}O4&3(j<`c#1KJPeDP37<GpS%N<6GyhmORv8b```p0^ePjGV}?sI&AowH3d8T4!&&^|<%7V?67pKy%0XLV9YLnvUvryvGy{G+Uo4j4$%F^!w53%TY)fs<_bk5{&$!m!Uli8@9fxC0i*j46kp0a1R38z}PwyjyOS8*T7A<GX%$gWl?F4;OZ@tjmkQgh=B9zV^ThhC8M1yerQh`+y!uO<KY4xZ1<tMMxDZTn9JH*btYm&y06|N<yAZ3G`4ZJB8GR)oBEFv)}23s)b%Y3#gUG(_v7-`DUPKZr-d*IN$_e?*plm+1sN!15le~@(1(tBkt~OEtuo}&4e;~0tTk3gGjJ$d9evvU+2SBZOe>Fe5<^gOKQ+l1HJuOWG0f2_938}sjb#Kq)`HifhE9GhMeDMtP{i<TW?-T>h}q$3mvk{bMtZw2$=9eMF8iVqbqvP6in)9e+szG6w?=LhG-0-PRJ*4!f?^;up!DDTJ9}^ZkYc8Npct~AokOLkFh3#y7>3PPHUkRLrMXVmNPnP3m9hg8yWimM0{{x@AfWTXeh=Cjw@4$&YZb50+Y4>*Z<Y^`u_rANQH!}HuQHP%gMbUA%g~U=llUhKe<f~)=NZG-WW)BHkU$xfOxF*{>%j;gSO(<A3Yx2RqzT4Lbt^K?J;De^wfoE4}1&<($@I@t$)P?UUyxp-kkyww3(V%ZM5IX)Z#<CEkKIgfs=f>9%X07AV091VmBuf{v?f1iG_>I>zJTZ4575!Dgrhe1w|&C)f3Y;JM<{~383lbJ^S0)H%Z);BS?+n2Rci)fRo?&exZZUagjg;Pi}6fm3#RFaf;hqe^Cr4oTfHS!F(~98$mL9%WEIX^b{72j<E)k9#9SU0nuEz!YmQ<ZshFn7y01<JS=`-HXr&?N6c(GXci*n60OAEl0;ABNZ{5Q$V#Ut^5r;$)5tZITuQekVkz!GxIE<q$iULY%eI(V={`+qw#?TZRI9K-_ah}qfRB|Cz7=TUs}Z%`ljDouN|gs;`VAy}N@ymMfhZTfunHB}O2+spU_CP~K5zv7pvhy>)}~AX)=~6n$fUK*PW{d<8LB#rlCW?jSJG{SE$zKHSqO`L$CLVaL`#xZBhuWZ<}45c5t2cI5b9Af|HCK6MNC*<ASZZ{l<Nkwl>pjIu7HtUmArs24iB{Ot(}B2T9R?Ct-=&SS^1b!lq8*-ZOfB(4`>t!&wC8Wkx2LA(Lzfe<5;(9{PL}$fnr%NH0YO8g`n20zJ!0DLAy024KAwi+`T|4A2#MkKxjv3s&q|DMo~b6OpL|*Ds~(g8H(f=GT`a3vsXA3d3!YuNripvF4Y(Z#5sv31i(@%&bWr4-M$OnQDhA3HB!Y|jWoAuE@9*GHl6==X-GF{C%MS#=+Y!kOYU&~qC<IrPbX*GF+=3g#SZj0cIy!Y1p=jwEZai<ZejGP3JI*Y!nzQC+!U6kbh=szN{g$u%aPqVhZ0iyf8op5+ZwVbLg{@Hso-Oq8d_xl2TG(0oC!fZ(1vD6_uL#61L;s9v^d+|L49d0)Dp!FHArR=acp=$35vLrBV&=wyYDLSk6na(5hm#K%q_{vCY`{bse4h+s2=>+ZUfzmlRxSSi9<u)Lo&9Tw~OS#i@vq|v!ZWa1r<;)3JN&!gR2>7Qo#y|>oFCBt6Pd|%I5?}r8?PbhvOQL+W|-Y&BDQeOmsj`$ma?O^uSJve)6<hN>{k`I=xmg75vx+3n5|oA5?v88gMX80XeY?{7BY9W>OuZYptvLv{?zWn2angqJDvq^QVw>z_2q&iVaNF`R7Bun`wJrX^_NX@l2R~J;(_8T?lX6J`os%ouZu#8(McZ8sVh*RJ?}65?o<tjuE*gIG%~-+WZ~cevsA0>@uBo1B?L$I3fjAuwX9v=1$Yk(;t)evWWF|3+|dj+*g|OW=1QHpjoeqi~?bYbmD$gg9_G&FG}w$hB*=kNC`l}uux2m1snTnx9>V|#8gs9$m#GUVq8Svqpi5Jy0)QsY6({FJ$_&Tr=ERAvE7fEGs7?Lg?8t)_mZ8|GPO|JaPS|M7HA(jV_vbG)T3)x=<_Ub;$)j>)x3f18cBuz(h<SI@0H8ne@#%TWd)5#_+W-`r@&eLL}MOYl33+SRL(xU*_fd8hIO!M0*gRn_i7VU;5J*I;-TPa?O=@xngB~ira91+j;B>JV^#Mw{YB!7M{GjPs_(J%xvPNKxa&e@_LMM}(!X#|G2_hl9K5u_y)k{4(=^DxwUy=A$*GwC^?T{uG;|+>5a=_q>5X?(1VV6Az6e^xGOqGq!2oPJH1%{WeZMHI5Hn93HT{>GXt2;Bq4?s~o{)aovd;~JD5>E>(0{_lHpvXD%j1z42v_0k&XUDJ3?VfVd<*^<Yw~`YOGkq7C3_<m{H?D~lTIqATuDU&OY3IW7JAxBWM-q$Xdg@%O>O{^dIXB3SLFOdxy*??<pVVOs?6uXVA1W~FKUlQQNq}^w5?#H0LBwFEcSHJG19oa-)eMGZll1-dxJ*@Ltf-c=R@yJeIKwDZ|LdCWG+Io_f=Yi_}aM}+~W~UI#DzIo`3^=^5+slgLztovq4riY|gjqDFe*=ft~N%5^u}##eG@SjC+$r5SqFUS^XN@1_<KnH_%#yEcG@}$#GTu=Mpg)k{Y~t>oJ5OEeZrnqjMJJy3$w@Dsvw1defu(iMN<*iXt67ItWds#V6}K56~~u>vT>Tz0k-okd?bwQMAD}){Oxk;VBJ_Ci*)s`Uev^z;0vd^e>3)XyU1`0D^EsD5DrlitN%!n$@3!BZycy*%FzE5`vvxK2RI;IIc9QRa26)m3@!=NRLHwOA)}#IjE{T`IHnkhCh(trYT&_cqIU#>Ki>u1W=<$z`!I-pr_c?!9{>o<)l|@k8}7Y>%q%45{#zsdI^ZH0wwt4oCvOAr5#_M=llw&cYt5Kg9|<-l3Qjs&%xpK2;+c=TtF?#w~3sq@gsK=&Y^`P^_&o~QB*67O`X9pCDYJTNd@zC@bW|!q)3Bx8@4z|4_gB9cqb~yARNSCv*V9b_L5IH@VP3`HlPqDkxV}ieuA75zI#?=Img;RTS9$$DnK$ekB~hU3_^oH^<BsIH6&sNE#ixO{k6qxrW!>iXe>r@vSrTaOFpzc1cDXCQvpkpizGu;3Ya+$lW9vB8Q5sI${}fzY93c==bF(w6@_Y6OKDpyC72V}GJ1G%idinAK|#xagv?B5XT=RxMyugl`lX>#2vwi6oLo%I|4&$eIKD2jWX>4rZNi`zesme^zB`P>xqTR7{#kQ90}S3ahV39o<c<lZWg&>spm6~RtAoJ8(3t~#dIgq(fZx$!iQo*n&8EEAGuJj2R@P}^u)C<MMH5Y8OQ9~r51)dKg-rGlnzS}n`!~f30fA2!ujVSwsRb3(zwdL4cjNY~o(@rAh&|;v1AIyb<ZVNvtkW49c+?EIT3Q_zSkGTKj!_IBlQMGfF(HMCS#&qqqDIqW50LZMrSHaNbB$fB9f#TL0k#ED#yXX%P;|0h5Q(1^wH>5#*3}=|2Kfpu++7YLuLK-DzF0uye0C73M?kR%T8Ny2-p3(OE}rtO*=^v5r!Oua-Haz4C_!aec#3f%pJy8GlGI<oM)1(8tjPy1o{&w4*3885W2YbB=7?r@S>u?@qPdK$MQ*vQ6P3M8B8)_^T(@U=e-Kd`%cgBOV6|MX(?7?J$o?=}S-Gu1kKYLhJTd@09%G7SvJ<I(85FG!DKGu*O&GCzi)%x^R+aa%A}Ra_Rd`UM`*vBMi<`dypPI^@QG|h3P1))aR^Myd6kd8d{lx722tmC8s(|||g%qV+uVEu3J+H4JB2tQjG><uu`21TfFn_f4k@V$SHA`!DzDVtlTsi+}%~!aZU5u}GBrQn6B>LYvrY*{v-p7|6PumRB{)4Z#R)U;B=C;OQIUA<*_yU8I4)h|j40LHc;gcY?r*jmU5!?Z#*M(9!(lmEPevo02DhzQmB00{ZpDAZYtVgUC@T75#B(p-v4&-g8yq50UGQ?mSvVzy3{k7C`^A@gCKT&vkFz1FmGd@;Ab8S$9a9bf+lg6z!TEPsl<)7905$38@UN`jdz{n6g91^gv*(PRjCr<^NIAVo>gLG4&v__4Zphe~@BGi5;L*!bch}6HE&h&fr2wN|{`ZxorTKm|3ibae6s_$%>NgbxyfNdM;#U8iZ<9!a^jwENFkl$;WgYiz1YHxvL$320Mq|QiTlXwqeLz3)$I|4P|LNCs)C~#MR!5`2!eU>pdXD^h1z<p7c2bACyMBRw6d45xo3bhq9#tVpj%c+6f6K!<nAx~xuwIOvL+>_(1NsK1VbDa(mA>pVj>UR>uGHO>WK<$I^=o1*5xpWF{n^AbrYma3wYBKD6^g8{rr3$mksDZm9w0<TK=-STHnCRz2HY&<0as;%lng&YFVa+}cZ*KZOKbg9zg?js1rrV0K+5)Z!?61->qa=9fVAtQ!a7=z8A~c}B0JCP{oJBpuABl=K9p>SQo#G$(35T+wmT2<Mw+Yl4k(zdz)XD<^krq>cJtYjU?>s8&zVsT%*tb_Z&X$%CJ|XM5fY;#As@1}u^|fFyLum>Y|9}UBz&lql->{9tqvuC>TAG-`x)BNIgm8EQ0O;nOv?&c_+=eZ*2>&Jarv-B17hS$fiYmn!u~HGVP;0`F3>?0dmVZu4kagy}1(YhO8@@yUl8we|P#cPs5SU|FyZ$3)eEpoogtI{`Y{_dK<hXIMVpw3&ss5TMG|3xm$nXI02@c{-w=roI4%9s~;<5uxwMd{!POm2g)a%E9%Xta?F9Q-79R?+tJe|ZoksLPr*1TkV7(U#nyTS@Som!Z=$IjZ}@m&_JN?xQw*YROClT^pU<WOoUA?j(ilc>%ZMqj|JKv1z!SBM$Zb?}!&_eO$vdNR-;(Nj4>HHri@s-Qr~0W_q7qn_#sv{b(^-(YDYE8oZQ3jzdGrNHZVNo6v)`T)4mKl+7iRT;kW(*fT{_3Ra3G%K|#X$9hzkCd{}4W9OG8tgqeTi--u^v4mIv&0}+gwFBDw<w|2SH}&-uEO_33cwv0yl8^HWf&KTa%rnq#Y<0sJhy#jqBSE<7XT#j-{KT!g&1C{07S7)5cMQC^dpjz%LX&0mWP+g1tgkOwkD!}BGpg!`nFj~s)fhncB55b6R~@gl(B3|TKnT#)v5rh1r-yn7!d`C*OrYytUmelak&GCmly(ULVOlFXpmM!rYfeaVM++6=%ieJHi6Cycw#7{IGL2ZbG9IBCv)nsSDy_}m-!(wvbu2<H4O^Mv%N%Y4Glwm+m^z+U^(!HmZC}awHGN8RR1)hefy*IBYLz}yidGbj6jfZf-JGVdXixyCA&xA;r;qV(%My;AU?2&Gtyp4^nEL-j8mz|113+Zv+h`GO$y<z(jX=-xJ)odA4hBb&$u~Gl}k$M8b#7Dv@S|m!W*OB{sO&U8*cs_rj0mDsAIY=((0Axld?BM!)5-f0noJw06T)nunv)(X-|A^VFBuZM2CwHj)P`U7@YhJ_e9N|pjvS699zorq3of9TD?R#`vf*x6uxAIu0RMDy<TD5x+=bS=8_1{LjC0U8{ZPKY!O;j1wlK0i-S%xxDeM~w4ZrQNl+Mt9+D=IFbJXD$E-NCjF?RqJEG%9(w5BiS19abqpun)ltqhm;yTh&S%~t2uvtKMX;m#I))tEmt!3gYNC$){9f?<t)54R2PQP~ZOP31{dvOdI@*8ygnIuQtH%GG)rIN)*x5V9pi1GZgO<1GjHw8vmrD$!K*6rVkA-M+T5xvB^EFg2%3LWl7bc`OcuP7pGq#OecvN^2Dx++OT7|<1J`V%mV@hz?w4Ub@z{L@nQJ3zOW*=8U$!2)|}PdO1r3TH;Bf=0GF6ScfP!VJz;xlow_sKs{}sC#zM2(yb-<nA=C4VNMiO(R1H(sZ7N{BP?mwMOX1xcq<Kf9&Q^RwA;=Kq@jPfC_u|&^7m3mc9$Sf@mGovj=^8#jZ%&1gO3^O_c{U9eT-mkP=lNVmN*d3lB?r^tX!-o1Z3-WBX@b)jCe%@Pal}%rh^g*D1j0@*Fnh60VjDQs<&d$qNZTtG_Jm6_<!-Tv`T>D418+tL1j2myB1RV3UWH&~;w^k=`m5h?9mOjl+zCggBOD66UgwX^1A6lKXuvh%T*>g4QTE$%rh5U8R`W(aRU3nQ#I5h^D$SD+*FA5r2&~99pdVim}HC4G)}|W?iZqReu7WK^twEvgjdiOE18z9cTGMYS`rO-7}=4%a`W*lfVg@HOQiqdb*qU6_m%~+>mPG1)(QS6<=d*{j5Ck;Y(@)6|fB@qxSFL1F6AMx8#rFJ5^z6IH^C(5PP*E<Sy4HNKGl3X0|PD`ho%pQ;-%6^yrGT{o`Cp4VU_6E8?&>L(ke>E5z`nWnWi2UeZ`m(wz<VN}w4Vc67;`8C6A8F2v9cybXk|KbdV-A$SNydcKGc0vfz)6ly<}7Q}k(upuJ2%*0DlMycax{FBj*T;m{)FqBm{@0uDpM;`66QFvtm^Gef!Nf0tJLNrIX5tdQ-Lra8NBX))H<{|+Vy5bea5UC`2Osv0T=MA^B0km7%GLHbKRXfqFj}<D@k~l}uPU+p3SH2l@vdGR;)vXX4{R#RH3{ANK5Zw30K&o4QV*_q%l1L50(FTAxXMNU6bPL5>CWl@P1h&D<@}eVa!5vv+>!QPoVv{R%&%yTwsC1a{Z6q6EN`3;m^3bRq^u?nt4_wr!2A4ri^tEEGj|n<W{uu|)$w)Ky_di*DfH13s1uYRe>A3(PwJ+91RJ?ye^8UNgH6hsS^b$fV3dFDJ7J3DmO~axwv@N8Imq%DW4TdCn#Z{BYjStM;SjA#38s8z-`^Zr(m3xb1K(giT{*HScZ#n?sSd(sZ>CMq+*&tP3N8csN_i8#fO|W4v#Dy*~zzZh;<O&H!lqocur@rOP?lO?36Vaf3;ccFT2+W288WDLlOTf|)>nMt%LyDqE5gnMBYEgB&+Z7QrRaO6Nv9JbEiCv<*;Kw)cExDGb(Wx0(tEjS8v6*y5L~>V_5Giu9*{_y>;HD^wLZawEH3K{YNCO}CbCRIOmbK^lBz;`ZtK5aEsAk#X*Otq!uX99_2+MKM_<2*gMPYg3lWorSLuu=ob^Ylm(P{Y9*b?gW*E+_wu;rgDGwSK_3}wn5X#ELRr-iE-2I8xdkYEOMSj!jBgPiRMZ{SOI3P1)Uw7_;W`qO>UQAU4mi$rKFoir&5G%3w9oKZ)#hFwYww`W_;n?yd2);N|YD$aXn!NyN{Giv89B00|1@qcJ#Dt}dy61IX1atd7C?LoCdMZpK8rODucC%;-oA*o7#^v!b*#MiH1>?c1_>J^3jzdHMoONgd)FWm&LIB~pUznY?C!_Hw8OSCmYLVRkq%v}P-sngEQnWc`b2FpCdbX6_v^vq49&8D*zE3^4(nbNo3-0r8l^<~Ld+V&di&oLuWShJax!CWL7-n0zMs#GnrD%bH?W-!*)5?XKC*t7dDpHXRe)2b&oXp++Xe#^2s9>U{tu7o~0mm>+ub}9-lc)L`-lBAn4%Yhly{M3)1Uda-(AY%yWr0Ma?c@c%$R;nc$%WIRS=^{osoK4+FSQD$Uh+D*ZYQ6dNOP!XlY!!yKC-h)Z-12K*UG8H&)HT5$t<M@^hUEupP~UlKWSGnm*?qk?yNub^x3_y-95b%l&s}m#_k^W2$#FxGnGHjvh5S&TO3UDi&=f}v;xEUL(x%S+*Mhdv&_4I6**9ZLyG7;p`=*B<`n%f|Uj9ck`6#VMRF#y5_+bu!u^;L`oA4uY{th`k)QYS#>{!y{loZhyb=oXLcaJripceJ{kl^OCc~KNatF&={Vq=5EiC(TdMK6*(r&D~<I$`OQ!&PWJ&5$e+G9u(HRcS(QR$2ndi&<J`X>!U<5<%j8zgfeuu=7?ECM50aCXIv5X@x-s8Kl?%xL^S_wat9j?VS**lMz3xCE-t1D$-Lm6p=m!+fSAsQAB8oAUVD}H6Ij`2)~97vdVEhLDuP%X%=H#Tw!!@1_)%0Q4y#**E(In%NPy#fRTgmk8*0Mt#q?k)|Mi#7#Uw3CmFHixl!IyGgKWFH~={nKmi|OurIuDz{Lw1UMS#03zP?#4EF*DN50S-DilH=z2L%a;PAqQpR$+HzyO6J5sD?65Mp>j*`Q;`6e?GMpG`>ID=LuriN;SPRiKg_PclRTnI_2uR$yq#VOWmjCM@kxL^`0{oLz#QiZp>A67+aV5(xUL4RR`)`Su!3iI2>Q^KRZWtz|9CHcw~S)0*RSw&m{LPU~{cS8H3Bd0eJ>nx;F=^SCa%`gYgL8E<*xE_XGJvrNO;rgd9~H+?nU@bxr|I}YP4bKAw5!xwAa?QoW}tkYS>UA=Xhm%Zz7_BfBzUe>sbKLy2@mXyez-ZFPHZ`0hxe{<H^({7frwt25H@sSykw@daQ8zGlWXZqp{`wkHjzbLFzPUxW!+_+~0ynr1#FV*=O7`Eu^#R90UIc1>=L4gYy#y(|lYNJf0-PIOVD+DO2AR?1V`rK;=Em(*ELW>kOz`z1`8iEB6yoH<od0<&a__u<$iVayd6vF-jKgFu%`<o?L8bu}kaa-qk84V0ij?!tI-nh=<4cpAUjD^;JkK#3FAWE!RG1t4@<*w%xLxPc<_=u^r!okvH95<%v*)02AqI{|2)h*h&RFPGUR>W96Bw3FWT_FQKGIVg4-l;si=DKki8Cd1)`4mJg%RYV#(>7c^Yf_&#eH;F`$yk<e)-yEStR{8Jp>COAwdP2k<oMBmqKIT>oEu-(!?K*zlJzMX#Fo+jh_pP+Q^kflc1yEZvyNFgehOLr|0#Mm>^Ey!^SEp5{8p{GwlY>}#9(T6naZ=nFh4ut#~jZ+Qm2u}Uo6MZYt5W|6pzwoc)$W`!vqNE@NucesQNxylE%?VYsWg*+;h!oGFm$urzcgq2_&h;tlq5VX*$hV59{Gwp9SAyRY1-zJr=x7c3Ti+40#A#;TI%vP~Kxhojz=1xKfQLHX4O;26FQ38Ri@oqWL(Ts=m47nby_?7JjOo);6x~f2hX92gnGHOn-=p)6Lm$hBpsEv0)-agZ(>1jOcKYj}q2Ys}NO+5^8;3mSEj*)nSWOeUM5g?SA?u<H-p<G%Eh9@ki1#dNTfqql#VQjFWFhHYsAW+#OLAhS6w5N1RQV)((5MFjENY_zu6OTCESBQ#X5YFgQ-{#h=0P&If&Kw@G1mVK*lv07_wFZYa}yI(kfV^qBwOIDm<Nj{U|1Oy|HI)^G`5e(^{tQZcN{*Uj6NGj?T|QrDMjjFnEz^U@h2qMaC5&gQ0W+}w1TM$O9oWturrwPV@49ra!;!^ld;INt$vR|8)%s8ikYfE=n*X`N2hT=eWRUDsqeE?u`|<u_s2gi9~t3!5C1*95|`d6FU}DvF;XiXv61Q}+F*n@l;IyK2ws=H2EdOT5^mWna}%F&sfg&PRpbsb%V)-Ta$xx_|$nY|M@R%#U&>vF4k0bMYv>ah`S$Kjo{G6w{txijt?~7TFS?q9lCKiY>k^@t;3|9`u<URM}X@AW&679_v#&n`bSfku;jLMPWM~5dOS{f!`xcsUnu?GBHXc=A+6}Zu($V<RT2CnqY4+`O-*TtwIuV&Q`q3l|<!kSX&rb)>)&bEmE-w1OlB~mNh=JvwC-_V)jh5?v`bpWz@@=Qw>C5K|%@H?Q-Uz%P_z?P0N_KD1n1}IgGNP-~_RJ%UArHaXisfY?5IpLk*}fOr)dRY^9^4ie#N{R*AgGM#=3#a)Mzct7LKJ8|Mi>P1EWK<6<jk`y@InB7a&GIdd@?j&9R5Cg0p)j599^$q*=RvO{F#9WGL$gz2GwAC<$J!CS|DADWdZM3R@yenK|PaWU8Q)T&|E?(vi&JRqf?=?PDKN_bhG*^5NQE#LM$*%_ac&vLReOze4;K1<1-XI1sJxHFpegq886`FZK{6Z6F9E9LbkmCg0PQL<;pSPkKu4vhbtZbDDoo~Wu3BzvD=mXj!9)(PcLocJv{Si=#a6^1#imD*Lh07U!VWo%`T`Zf$lP`2bP$V)5;RGDYU0sl>l(sxSVDSi6%|HMa!hNH6$jEB+JPk!Ry&=@~u92y(kMyA^~w4W|o&b$ewBjjUaL;(bhU{2xaDYVG+6q{$Ee+g&=LunZp^xYUi<D#KS-~$aM<O_5r)8Kf3UbL%mLkU@LbR9-(7aMe!tHEtH$nZfqa^41}0UutVAp##ZG&DFa*~P?=*)E)m5b_o;KDZmsI4RP^Db`d$RX5{|>Vg!$?IF@$p@KSR+YLqtw2GIAWRfeiu-vRRS-IdL1Q)7|1p=eLvc)j2_)5|Cdet_|Sr1O-RJ!F$v)n~#{WPl@dCeU@u`Kt*${^veC1V*QT6XRqVbY=<Q79B^wJIR~v}PS`Fy<Nk1uQBU&04R<uqXl<v=~_)RHMsbqguja%N14{d>*kvK)+f)Yg3<j-_38o_0@1RWt_9?Y_pi-N{P$Xde!-QzV=!fuOxZIo_K~WKCuj-PE7FM(?rB%<gw{&Dx(e<I`tr}YHkim>Y#|7uX-Js2iVP7KhyV(p%vQ%agLm@<9FLC=EzMu@)1S;?-R<4or>=IZ%-)aK6mvW|7=J`?23>Dc@Eea{lvtI@gIKG<-dM%iZB1mV$HYI^D*oAUW<K(#WAwau&OQF&2@f{%K#c7A0t3CvI0Ijc!6oz2F`gIR<-D~r*)QHs9vUVM(N<ZkPQ+b7mp81V31&f7CMItXqaKkRSlO@-~!P;zy$<8#86GZz`a|>z=a7rh>&p(CD^cl4t_%pHGDK48zCb?G#en9>mLCDxnx`;;)1D88vDlyOMOSJ>gIuUV}>c?3MY+!0-2=eX62b3Ns=WV)!I}N5G+X<dxmxU%E-y7pm5h$HknGLO2t5z_bJ|Cv7pF6VaY#jhDpUts`-CKpvneuiMG|a3J3YQPk07HenM_nv1!)wDI+7C3x%alC*LcE_y5_9;Xg%Lj~e13=f&N#OX_5ip2G{41_v0};0L-v4^@>xl|pq%E)p1|<rpfe4YPqaHVZ^(p+Sa;^;Yk=bY2J!s@}p9SXSMwq1Vp3N({|nit?sSrL+N6+)KV4WSKDareIZHnnr454K0&3rxXM$(6j;i&9o@HS6_YFkR!_(mtUV}rQTh+a&d?%fU7GODrh%vK8hQ2F@E!vRq|Lt*v<BrDa8rGGnL<TmX^=*dEH++`T0KU846uOR2PYygYV54a}&`$d#N##jB&6xiNVsF2?v97Wn7vj<(4s+hTY^Qi1s2S92`bpsu5dh<;IvDhGpzp=c^n&nQHn>c+}0pSH@_}6YOx#cnM0q%dQbR*Vt>OHancXs5JH}zGMUd6chl1FaRV#NG6hqgmS^C$~#m<OOlCC<)hdriBmME5OM|?0|NsfFc1U?0NVjq0BV(~L+iu*@>Q~Hq+WTD9Ay>%ycpajc={1cGlKmYyhQ@zCyw>)ago~he=F0x<hMgE&@AYBG&KT+E?Oc0oFc`Wkl1YE=7Soc#K-qvGn@@z8^s^Ko%D<l^(Rfbm?_03f`yR5y#lUKXg6L`AcyRDVz0t3wO7B!&VvEZPOS8rix({6WnxpU>4dWsR%L;d^1$Z}kQ;4J2Ji4cd*-P4;|<kMk*IuZ_$YGwk@x-KL{9ROxCZR>X76M=*yhk`m`M1x6>}J8INd}Zb_vKYQt019Z6}k$^GtlrxHbcyli)F=jBA9*T09V<re8iGc*IDEBiR;4A21B6^#a7u)tNclwWHs}|D-T1*gW`?ptZgWrk3aD$eXcuoHToFMdzSZIVRcnM0CPU+hF%iLZDP$k@QSR%SUZ9ucs`116m#i236ceF%%ELqm<%Vr7bgo9|fjV*H@fbLST@D3hTmXk<Jq2B{}9F+v4C5MIXMCJ4%n+m=Cje7OeV92YH2?U=x*pjnHKoBv65KcaIYtiZ^-$%ZCW=UuFPWvCdSA5jjHSHX*R49Ntwu4rj4Z$i7I+l}G+@&_pjm=1PNNb16%<DJIcH1af^f<2k@#>}Q%kknRB25dbPF>U|2|XhMr5y0Sc+5Ng!nIS}>L5ehYV`df0MqJoKgE~Y1%_q=HRAjtlltQe4HqRJfW+9!u_CYyO$ZDw&itG4lPbb=&aC{RZj1j0|77sBC5aV(giH#wJtFujM$u}nB{Wx<mfHFWup7)o7YQfZ2c9zx!#Z0`W3U|bAskPo3SNQmK0gMlgsEo~1)n%S@TU>fNf_!K-DwTT$`T!Wrk37#sIS@A5dIrLp92BaGm@A)c{pBRjwK*}8@r1x695IQqtz|I@qtF_6-6|)8%60w>b$WSAw5Z9V>B6Z#fpiLwKH2Q!n*d5Ff83K*o6RA4ofWFE2)Rf5!#Yg`25N;?ep>^>l;R^py)muhF1os1xv6c7`wGc%sfwJlyE}6bM><R!D{i9i2gDc;Neyh)qjFBNnzAr1WbnG=5LnbJ64Pm3qvz@nM>N(6Me{%8knt<!4Xri@Osfj(&L|~{+D04nUyy~etq~cIzr#L)<Tg)-y(U40K81Ro`ATj}omMT{)0gZ*X`k-G$W{GKj!OjhpFxB@(4N{dn$_y$vrOy6I4=S>dm*k`u7<$CgfW*c%pYXa-fObf*y(25{Zs3z-+MGp3T7S$tOev?pEAvf~R`=^2-Rtu2_^`(^R_yWw`yv$Xc3D?SfJtG;-k~V4whx$K9u9bhhb9spjZ{FZH{Q%U6TvVEb?qGIQJL;d0_7eMw`s%-y8xd_8ET1%E+j8FY5Ots=pq}1IKjZx)WSoSN*p41j}^_Zt;7)NBO;T_O*eQ95Si3-e0>P~$kVA-QbKT;wZC(Ve3iR=YFydd>HlfdsJa$){Hb3xH;3Ah1mAYR!POrvyi_F<Px_u&VG8!=5!*KqGqs8~`#K8O=+ick*9a{?)~K~VpL*t;h5+YZ)|$t{aJKxDUZf&2^EBJOTNo1%TY17k$gvGz-{k@ZfW6_vrgYT~i5mnu4pfKu?qMm4M#TDNddRsW^2_U*hE=jmByiGFpGL@o6hH+tG#fXNz<gH$a0UiUKhdt_V=ctP@(I{Ys5DUyMH(q5gqixQa732GCovz+N6{SuO??YOS}OS>OvBV?a{SS|0Rs2`w4s43$pRMQf2lNU6W|$q83o-C8?_YtN>?hfGJ6C{(BDXbo7-Nb6Z+amJ);q}kdJ<&xP1zW*!xir4+0+=jLmk;rLj|cF-ufBm;(|y<ch@>Dc!&+jfWD`e?=7ScYi{gm>=h<a}esyOJ8pG=j{ymZ+ise`#d_iJrJ}OuW!m(>`ohjx#m+kJIBw}fLXjUb|qKIRDBBv8ke>jnz#b4h3@{4{g5C$klAxUgE6#8ZY~+)=P7?hLg6YzfcM<M&uV;0Ha^;%y>=bO$x44sb&~g%A%-Z<wiOg5@dVvd2Q6V5dHa;Gf<R%?hRyLZXeEr{e|SdO7F`cM(G8@kcS4`95%t`^wjlb@@ES?s2KtPrB}W?%nxD`vkhlQxwc&v=3wSmI37RC%F-(p@zczh7>iqD^jLWP0+yvZW*t49iztzd)ZG122NZ|r9Vdo9iv7Bs6Bgr!=!}w*jEA#mbPFnPeZPenY+%vIY?i$?bFvZWCJZau$G!PHF9SwTB&B8rX0|p3Z*oo>Yc`PLZs8o0-07Rf1$T-iCbsB+(+6U#Amatm2$PEI}2DFDjlW+o}qHQS6LL3-Yr<q_T59;PzFnXyH?vS;+yiiiYpk;BJHxwp5H$%U#V>W2a3ZdZ&qbP({pgH>h*E+SNK_G9%ODO$!TOi^BC9!xPH|SS$=!Dr0t(FwR<mv@--=|6RP@{~;)kag;pMrQXw0JnnG5<0xaXG`oCJ$C;*m3C<YL@0}#8ny?a;3ye$wTY2-=s*i#s_FHlBU|{WK*;PF|ld1mOn1es=(IceWjF!+ZCUV!CCc#LQos+v-kxgS*KU>RjYJ#gMobgx6CWK3W$sPby|OkVwTi**VZ!0{U5L~oxOHZEc}0{@d)gOhfG~7?VO?{iT*~b62k3V{gMQvk8look7iCuom2O9O4xTL@^n0ep_d(g4-@UoBRNq@wSWkbCH+k-f1S-8zPCKyQ8GyA(vm|M5O-4Hlca{Pf`sMW!~@G(4&89}Y4Z6a`fd_}rOaJNPf<$4#P0YE8F_!1`PEgwVZxV_aheun*R&LPf(}UT#>tI}S{gxPwj@ZTFk(&lf!!RQxLY`)jYiZsMi?__G3^N}v^4}D130B5P(dfCoM70gxm}?v`ykB)ELTtUO$eYywl=QhTh7`q)FVS#h{G`11j3C4-pZ{X7e)R9Oegu0CVM<V-&?G(eK3+j;m1(7Uawh^3u9Vcj6#5RuUkKmN`gobxF~?_4ANAwUM%*`?uJll)?klkuS}XCCl6XX+V_B5u`wf|aiRcA+WUsnh-<G9aAmqEt9xZk6r6B8cp)ijRHR8%oq4hF0i|2;4R2<~g{b`5LET+ovvr1vg(e|D2y*DMdHmzAIoj7uG1gSIVZ>P;(0LYH{qBQ3-0o%kxde05-|CQ^nEoJQX5GCZQ?+u*h1^uAx7cNuP5cxIys05SzNbL8GQ%}))AK!D%^)j;nC872hrphYYPNX(af5#j5qe9oZ^FOGb6mhe5&y^%E)d1dw%cnp6ihGVL=O#!Tf~VC<wTZyX?S|4IYTvx<ze1vGZ;V)-{BJ`{1LTcQUAXy28$BXq?%Y|`nxm{xFpOl;WT(N-W-+@yo&I4s%&ICO8K?@g~CgRg+qn`?sR^T#Q6!dU6yE(3@ZtpF}*D3GP*)nwJVR1uq~TV!EGo5X%KcnCcg#UaS=6ju+t;Px)fY}$JVn+A=4bTsH~;uuPh<>b>Bt&b_AP)j%aY`cdEs+i5e#aYaVXhh2UjX%Z&5j$314EYM_7Z=uF{<6P=pym;cDiKq~JUtz+5I%*U@7aOX5J+a7Ge^h9Wqqb*rIMeaVQ{m)`~SZ4^3s@fEhh0uK|i23o|AgP249RQ_2Y}g2(%A#Bj%nHpNH7Q?>U#x)G`j`;d@CtuXPI%zoD3a_+@G@G6qmX~Fa4J5C8zxi-L#}xmIblLUzfnD%6KKC2{M-FUOMyWs4$;8Af}dN=0%~jI<a&1ja3R{otIDg+f&GEL#86*VX^*w(1Ww?-iTATg2pkm%*Z$yTjj%pBBNc+hpV4mna$jN}l9Mf^O4jA<0S8qyv*bDIT@!5S`ep3)i-Zug3$d7_Kh**PnzsvB6K~6bZIs}07J?VdS#M%CV{39N?B;Q{reXKiqX5wqW__ckgC>~9?S=kOk(dg35eQW_ZX~S(|4N9q)*Lx&ifF8~vM&}P9>iec=?%h>7W)>!rxcK-Uio&Ff}UX<!iEm^w{tNct_o$k+1lZ}Q)FRP$5vgv(@_YziEABYgi2nMsFrt~!3%BGLI?H@iRr*@<GJp&t6&omU=_ujG6CLJ70@WZn`qkj_u3``8yUojn$oB?o&(ybXF<$O4}q~j7*Fcl0V;Ny*AX$YF1EySwU|Wjb>JW_*D^kg(#HK$<1=I#Ju)oQtW7qan*j|;N93URHRn0z7DVs+HB&kglBe=I@r5)wpeD}P)Y!?+F#w@U%Pu4WOS63Kb4nLEIp+JXUA4NRTu3=Um!HT0ufJmYjBPCoE;?G%C8-;RW7L={fmJu)V#c0>Sn@Mo+4+!qKj3BfZ&Wi$#Wns>tqE5%p;BRSTr902880TvC;(u9TbY(3K!NZ;EnJ;(fp&ql&iaTp5GUfgYjQwHuET*Fmcg7!s0ahYo6&Hsv2=(H`C^b7OmRo_Q!aG~v@q(hsz#?V_jFrc=+$Whn!=3yq5Yak;I*Q`#a|WbOPgYEiaZkfqbKa@Gn%%JsZvY~K-$(*N6>8szi82z_P4r|rsnY4j7u#2C>OLr_Ql4xzHLo`wXa(cA~qj5SDrxSyrS(__WzZ5&TsCoBXm#kCHN^To{p}ZkBMCBYF}q2qRRn}q{Cr_<ZIV2#x~+;f7Tf6K-#1VHLqHCQevpze1&>6GkZDq1bRuLC!`jWrfV?hgXxlZa(m1aF`A&!J!tA`1gGMGDu;!_BG|5*p9yxp^Ddd>I<pVtA#-9XK!D8NwL0emQk^`(c;~bPx#X&5qJn%gcl?>4`TTRo;}6M!<j!MLit-5(hlvcTfc_ley1+J2XEr6i`Ezj}W%P=(MFLrRI_o;zHlDa&&xCm3#yhG)clVt1*K4m_mpwn(b)`H0MQ-$UJ9mN@B<}GxB2%Cx9`j8t^{$mB@xJ8S*^zVCKp)_PQq76@4yw_r;A%bC4U_vRT_cSNxh;p#5@5@Uj0t$PS!S7a)f0Q~2XuX~B5>NihH{hcsx{ZAs0kUTTB|~s#v3!j&ecJYw?Q`?WSwszyacH7-^&O_C^NUC7jv=?CWltouj_`zmkS#CUO__JKWkP9+p3!aKP1}d%EPp&y(q*q+GsMN>r~xfuJq)A!6o%&DqiQJC|@itP-h)OX1sy)!6(mhtR?tNztVL+rbzjNdCw<j%y$DGRA-57%0WHCh63erN=rU&d|(acRJe(5$Iu~Z(YV$a)h%p><ERZxMU{fYio(KWpS0S5IEakBd9iT=gs;<%UvE$@0*pRTGS3Z})4BgtJWT{2E9j2OGF}6u#RW9PHo-UGziu9^Y0BPaT1ASkdSrLYOzKLgXQ|L_&pU0PgkzNS$QwJo7c3^ED<@f=Jn2pCLPzG#(YYP<a1kwE*F98Gm_Skh!vc+ci=&=oQ61x`mt*Fn_ynPNB%bv_tGvYW3m{fQYXE2rp1nK|=W83nLt`xH4uYg-*%n0k=U};&>&I&uLRIENXf?H5FRr8aWbC8A?_-y31QyWr;Iqi-8<daIpukR#%SFchT&Z|78=l~soaEdPvt|7hM~CG(BOEExO%FVn-0$8n7OJqv7_uOmKeQ9&Z3vI?;bEdlC`r#U_MgY1RRL8{{EIuCmqnH}Hh94+8K`WlS#47ivh7P-nqMxK1q;31qq1?%aoLEHK9A#+93!0;DztqNmI^^K5xXeA@L0q3?4WU%$iBYJ*9&dSj6|ta>R-l>V0_;H3uimD^s^>pT}gFqE$j>u+E7BiV-t^&ebV-N;W)1~Zw_YL%Y4g=m(_J#Qo2Gf(d-v|Dr-F7pHCZ;Q#F9dA5)lid!{}pZJH?<myhz<3=1`cqbRVL<}FpNnYK8y=i7<)2C%&w=G~h-Mfg{P4)Uuu-yJx%dd&gum##a2R=^s40LOzfRTbeAD>=(d)hV%|@ikRJmVqF5<0gul=zc><=3|j}rF;tF&AY|x?hzztfGD#vhhkk-!9O@$B5n~(7`wu0e=PxZ5|_onoT;i&Y&HqPY5XB>d@slxef%={6fRVr3kqQS^~S%SalUCJ%l|1G(VEg$p%M@Q$MNmskYb#PkwJXc<xSYXoTcbokrqPp)DyABYpaDl&(T>UQTYGrRX6LeB95mIOTs``as4aYQx{#ewPpb<Ng2+%a&rMn(Gs&WX;dB_Xk*oI4RPa@NA$eA+UIUH>iwLNd1a(&NTlx7{T6=1^D#JHgkFh}J@FV!f*BWYUq9rTJ|1Ch{`98IG?Mw@Z;nxpDSXra^oZ&}t5i~ZRMHDu#za?<{B@#^fky%O;kWssgwaPr1|!7nj=FEG>*$c3YSs~DkziAc_(Bo5<3$#j>tN%0%Fm=^5rH1ewQDHGnmCpjk_rb6%rweRvG^o*oaNy|Rf#Sc0m=dR_bH48&r}{1EM$#~t<giggq15pmkV!2YFjJ-TNZ{3SJX54xYNE6^st$XE^1fHnK|BTHk5qHFecKrkBwzfTpQqkHVkHKQNmsCt8c&;GsBU}I><~!H#!SG1j1qyF|y6ANMx6}0uRvSGQ|8n{W;<k+SWlJr$S2(Gi<(TPs>-)+o6y<@96l<m`3hk(8R+!t5d&>W~584(j7PDu+k|$@K=6E$l1Ag`<W)g>^&GMQwcKJ<|#R8hHjvDylVW&7ta*yJ}_#HgQNa<rk;?gg5qYw;p!Zi`>>j5U0W3}e$IrBAY~K?tb;N+V*5mo<YAQynL}n8`QZDALoE6^zI3^vUIg3e-Bv&JKAN?ZJS3iV;ge2RVVXydiUQdPifN=a<Ipq+JS&nP1f`;z?Np@Kyd|_Ba{vY}ZdjfyLiC8m*5$mW7H8IgSXuE{cxdV0zeNSt7EMX(?G8*z$J30ELIkxy8`T;#UCusCZROgIX&H7vgHH5)8SzYcJGFeD*Thvq-JEis)@U;Yc><`!4_4VmQ}z`xK89x|8~iQM(F3v}f|nuhRggm7&~}t`!81q^57bK(JAZuPaH2P$I1QJHB|@_5)cZbaKHe`Wl1TYureSr7FuI6_?Mtl#;n!dAn2s1QZJ*g6%$r~UGllg`G*c1u{j^`Xtoe(P{GrKGfvQ5%0?fLHBMx0vYbJQi!eQVYS2Sr-qpCFE-T6OC?(t(r%m3rydA>mz(BA~HN#5R0;Baw~=|<Q5t}nhbVYFv>(Rk;QgsCG$=1<&q?nhrzT`u>Mc{^E9R9+C2^rzU@4}g*wJ^T7Ptp;n*VBQ0}%x;GF<5J|BY3kfuF!(g@TJ0AIoJ&RXfOm_i9}_H2t8EfEQrn!lIl9rcT8;~KEKu(Z7X$jG;v>*GHk~`Lb0)EeeWnr`2-~Kuskg)&anDGX768UF8dHr?X%hQd6<YUCZ@vIlFMjr8wocbmeg)Tqno5pRYL;(Vl;>3*K;(JI_tin=u{s<2HdClN;JfybHmf@EJ!3k!E?JR61UTt~vO}AN|6CJedUnP7kZSgd!ZTHiS${s90`W~1cX%)M-i5r2>eKf1^JUYPYoRJP?6k2&t(OOZ+&0`SRe74skJ12_Ut)%N;<Ln@A<B`@ys5=jqqQ7A<s_-iI?Xh^nqAhHkZ6?M^b%;J+RX1|*h(Z&A51cOux8e)gOuabZK<m0ch<#(MD6fMVQ9QS9R$e&JQsaG4QfCcr4@pw8x~Cbf6{*S0qD<A6+%l%d60pE-UG51z_EITY{To(Za;MggW{2CLURVMi8vj@KWZop@9i{QtzCqV|B+xiL%N6_7cfC*=9zst2)Ge0mrBOK_!JE{;*yFr8$EWtu&r!Hv~g`B8_C17A#E{QXvp=+?lI2et__}~e;9XGQjY3nwmQv&yi5@E%Q6hfTCda*K!^YpZv>fqh+_Dad&>Evc=!*FYQ~xw4i%UhXS_Tt+-d0>%zu`hEf*!Ng|RWXyzEY6<cx>U7-8;89HW~e&wD<x=&yO!?jEVr$}-me#Hc_qr$ulXGZ{A5J8TSP=U!2kr3{kYWc|Mm$F=0DJCMF0Mo<`c7bPihnuxnuq7Vf{RcK&oaFrMd!Gs@c%(CCYAGY?>lhfu$2U#<=>J@hmJLdN0Sok^v-`Sljl_b(`%3Z-XLIF_-0;3t7SmRgDR}qPW1Ogw>PLU~#;{R(bZlKOuzm^tQ9<N1_pTK$^hKC{+`M*n(uEO)*k9@E@YiAd`s%7?hr)mfR7pMJxie^JxlmL~VW0?<_O|$2IaS9LqG8hrXf>4cwI`I2SSS?pmOL~MupV&*lxCGw*G)d_5D!r+Z4?u4-;M!G3oW=x);xFQhOUE?VCMF%P!_?~YDBrU+&y0mHu<6U<uC5{cAF~&9f;=kE9&qaF@|WzR*-lFhU22`I;gw)Kb9Mf8*eQ^<GhRWT6M_CyhB14Fs$B?4aTaISYkF(L0thYP-EnW=8{p<@x}x;Y78n2L%Wt`WT=IY3ZQwI8*S&{%ZBrwM5&vSz9ztHf#PT8rs0bsvf~Y3zq<zvc1oK`4N(a#C=qWj`5R!T#`8|vYTNzUhH%hOMPv-AkvHxd*%B)(50<c!KOqDC>@uQZ%GRfhoD@{9&>CL@qW2<fqXG2hcfZ+A`;O?VTk1-*PU7!Pd>kD_C)#x=tbFfwI6;Gns1GVl~Ey)D@W6m~S-9z|JxK*;6f9lv9Ci}YS*b0RXAM{XUM79y4#vr0bLv=>P2LH%agwwtvQ8f8ZLrMZ(F<ou6>{~sK1cMMjc@220BVp73jlBoE5C;oX7n~9=Co>O2im#)0lS0~wk5~B_ahS<$LI^Zim;mtv{2KcJ^X{9+$iOsp+;Z|Q4iO^VZDrAw$tX`&NM(|po-JS5p7PQ&gW@S7)x>!;HN~!@<)@@NJFL)RzK`cqJ*v}L#lh|)Bqv%x<n}QqKR<6y^CMV5X9HU<jpi9W{=1UOnduTg1>IZ^0_vxqf8#Kl+#p_?`cNIggK(Zq9NJnu#M7z;6WEF5u{4>PT`X?6$ZZ*lz?Y*Brx#c`{c!y3(ZV|!pa#;flIwKeqOy)3p)!x~u5nMOP+}2PgNqCE>jGe^l?3qoNf_<5ykdZES437#TroEO<OEo(71fQVbJdHb!90qWJYd9e8lpiS1~-2`>Te+!XBPy<(PmtfoEE)VJeVXotkH}mmu8(h&@|-(=nqLZ$%`fZr`S`H)<EN#Z-3i%xM^oGAj;H9#K=NGlHglY=aFNYoapnf#Jk#P141|IS^^sqgXkInK5ay)r!5sR(6O8*5iciMf4klme0c~8BnDZ6g=h0-BT4vN7mAT|n<OL=mgOFT&okIZsVBPHMgetMN&L_)NHO6cVZ})K!%XPyUl6&W`y_)<s$<pttkLQ^=}l$oQN9X$rB!4WQQDX-Cc;cx@x-b4Hga74e=p(0&Xqb;^P`8rgfjK{vMQJNQ4SA3$ijXM=&*PYP}Vt{z$-U1U(sO0vRVnW6Ky9wwK+Y_Cd$z_N643}Agskv-r<lLLnc=h3Pj2xxLjgw+IdH-|MeI%sGv@FW+Vx2V+0cMYA|du5ayOxIa*N(G7P{Fu?u8>@MuJrQ07@s06@lqn6hGmQ5cD)C5qn|Q7^`Ip~0T<1muorAk#(1u#++%xw7{d#`05()?=mdqpJkab+BNO2W3f#u4AB&;xAl~!T<XwqgJvSC<_(^HJ?LxNe?ww%rZ!Hyp(Yo*1xdylYtSt4ocC&0y(hWo8;Rc7H=d~^+oj9tP1$sKpGX{_ENB}JqS#Ymy3ngDaYm`eKGABj?TaLItgs+8DyMfgTP`<tAk6|Ype=2RT@bY!X2>Ef<}{K@>IJGQ?II$q(9i$m}6bWfd+h~LQRNg+?v~)b*=#e`wYe+wIH-y-fb3?bf~!~)dK~4(NrZdOV_ti2j@+-DB9?VU6w)&K<`<3Sc}fdm5Tkxx?t&Ie}ZHd`N*6JORik$`@eN`1lNC9_6x$kP@_wK!a%>K-U^`eFxqruRCWhl`nc9RLlAsQga=-pkc$3+rJyiBcaFj8$p`z=3+wK%m7+JFUJ;B2G4(Pr)kqDpI4`}^m`l<0oCve#nm@bhBC+S-0G{lGK1`UxAI#`i5y8;1Jr?)y3Nax9IIro#YxW2pHyt1mMv`W3Dwh$W0IC?`plriC_ICsbaId?O$2W9k3@*4)cMkFF=jMNILF9~xgAj{AL|2YMxE{JkIj@MYJ4C?-QL(*0)BhqnviU_U@Gq4ER6cSKjnErwq|4`uuG^8A1jGwqyZIxde0a?{7fa~KP_5h5CdU<D{j#Kw9ZPFZlO17a|Hp5j_!}bJy-rwr5BgjllvS})R>`h*3p@_*BRcjR`iusHn}WDVNcs|X7FNg8BCNq*z@DM3wa*7;IL*>*Cmo^yxMFChvF{lFyKKRc*&PkUb9D>|<`>?&05WDg2H{-hvWAxrFn#2@w_M;R|Diu&_a@#^*=M{icVgMEat<|!(CY9c0|%9$2Kd*CYRK75mmiYCHTiD60KzU$y_1_dZvX}cPz2&KZ%ugV1S3U){c7sX@q$1ostmpj(&!>eko&7;e=DKf_5&v9Z^VX7Cnkbr2-94PV`g~Lt(i>FQGqr2cBed(Xg~V6t6KXL8(4RaMqbKa{l<G3gYK)AKMaEwhVY3Elw>H;Q+$Jzy||`r7Q1;C8;`RKBbm$+8Hf%25ZBs3ix20V=>~V%Ahg$mG(<8!%Z*TG7wK8sZZVf=@?`FCt5U>Yv69rh@~<c|{)J9@vV2MKH!mCxS%s#%JUyHTF6Wc9@4EScm+jeT&s}bD`a5<@9l$XlV8{t(aBIhy20d*RCX_Dx(P5Bv(>Nh6Ev)G*5Lu5{#4gjNl1PG;w@Kn&$b%YNAVTS2;-W43(L`5x5>Lxlm$&5bu7@@!C%kS6aDlDQbIr+lV!sCc6Ee9#Bb0696oYI7d~v?$d119km4r7dE6$dNZx{$o(YayYEDz+P`Dx?W5w8hpn4MC4Ym5O}NnjKhc=k@8w?9apHE8=CzZ)K0W6X&Y7$&FsmMN(Fh5JX|lJ6$RWa!qe6U~`HA@MHw61}iki-|95m*Ui>l2LC_i;2HTwE}-F0iSXTj)=Z1*+}uM`@SR*li<U**hI5*Ez{-~9JGJS1sol5XvxOrg1;o=TiDbY1*4paqJZ3R^m|m(RT0-mweCd8*1<A}Sjh2^l+~Zwr|Kc}5jeGi@i=M_goNkK&aiu-fKgdI>0soo4_6v7-Ch|qK)*QAHWHXqiqZziKDlTR(kf39ZM1j}D9>&Q2v~q0<Le$53JX-82iXB6gNY{^0^)M>JFxAhIDGySkh<rMCO1@B^ERE<WhsJTWj$OfAJaOyte^Ap-Yk@mpD88+gQct&My|%>I{P!>!DzN^Itl`cm2?_exCj#6wSNCVcCqn+gM{9{m$|MYW^|TkszN`+4Xsf=13~s@rCr0pI16dAD?b1<5JRS0%b|YDm-$~9G60C(6rOapBj!vS*gSefH_U$SfHcnr#3&*V(LZxh`H83oYn8cQ<3QDhVqe2x<rSI}jF+st%xK7T5()`wwMTn5XpqYQ9;<D^9eBJ<hEZ?oHnbEt$b{Q~EaC(edxRJ|*$6B~N(enxXm-I8;^w8gF;@r}WHc%0VyA|?H|_L7$;2RLgWbHMxVqBQ)!hbkr6-cOBgQ#nOH}!f?y<3)x=^-t)kluwSrV+ewj3vrGNmJ-+bEOZT4xXvo1@~-47nEB7AsGD;FXv2figa{!xh0GYT+W4eeLA^*DWaA{ro3zyaY>e0(OKQgCVTZ^hgCeev$<8wUS07iSynP(b>SvHuYS#(SIHuxgJ6##9Gdx13d(7S}2HSz4*4?lL79HGfokLr&=wJraqOT9qLO#oOA!GI($#JJ{u}ROg}b(0|xqnN-7)Q2U1BF&lrZ}?}tD0jb5w>;x9UJp=#eXM5IP=o<ix-;8pH6HuLe<`qWB9d4@Be;ueKJzbWBIp@(pA;1x1=p<aQc+mjza)2<T0j@k04u#SyY;zqhWpz&y>358%-5m}MOjbRH%#lH2IhojJwTlW^RX^r>md2Ay3MV|)mANeB&!B4y_RZ6@nKG-Up?b`!Z9=vbkC>$@SkXm_#$k$RjG=aNlK(_wZpv5r7ldb>zBHYwE%ud&!-nvb~;pMN0#88|U0UhL41tP+E!QxO{|7Wewfh?2<WG}?$hFKh${fNW^FjGbWXCCn76Q*MOx<kcw($RAV{ih9g4*@%S_d0Nf3sH!K<YvBp0=?no?XcKbffzZPpV}tC;aRB_54qR?QC)u{*>1rMg$G>x!%OYfdz&~5*%uY7SrV9=Ee^VKZs$I|DsNBhLV5>4g<Z-<`{>`-D?f@dX%IOYzfH)kY~83QBPtM-Dt5rcY*TV1)gSJ6jc{I!ZB%0YS4J=`nv<i%g!jHa>>`iu?uW0kN`uCH3l4+4PPNo*hz3Ie9KmpcSaNQOz9Q);2xN%h<+;3%lEmW09Gc$_;1{UgvNbaQD-=Kk&4suc-)*5?A_lTo`L=mo-==yHvLbwzZvkY9IKe4~l+-bKrqfYrO=1CZxgRk4B&O_mAA!2q;3d!8DouB>FKf!T<Jl0?g`_dbX@8|xXUtb#ORvj@peO7pO3hLi7-_GaZ+#>h_Mh-ZOt8Kf76aj&3FJ*uux0j8{^H(>G!hH%)@_ouo{mlhxboQ{R(D_$2q>u4jax8TXKM%RfD9l|WUcoJ=kB5GSOxZoxBMsmS!MPY)oKbz6mVptV=zSg=xLS)2ZTS^lr@SvDv8)wEl|Y0aY(%+J`dMhgoNbu5+cztn`j2W8joJ}0b$U(0nLAl0`+#uF!=8nAIShiR9vX&4H|i+IVhKsrBv_sI`D=ZWPLp_nJd5J9&No*DFq1{_|x|;V);zAR+XJ9?y6|-ABx$c)yKWy2~6_Zl;5LBM=)^x2qImw+xA|gk{2}g>-h~)mCeG|l+KtCX8ujS4&j`=kP@*)w02qhlL~N~aiFz8QNm;E#<tCO)PqI^(pYF#2mG3@Y+yS({;GJ_!G=P9#cGfVOx~K(0#|r}BVb7qUk+2<#oQ{fqZAE>N}eL1>?~7Nt|BcKr?NBtpz#S1&KAwS1DC}hkoUoD`7taUR@e}`k&A)F11Qv<0`oSIwzwHKq98Myfomhc#q8pVP=uY+T>IFm?k2D<A%j9j;R^!M@(PXHmXk0EQUbtoH?SFZh19(@G%JqPdrv*-hlg5R^}1-dC5q?bMfZ*z6-FaEHjL2ew|EQdRZ=b>eD6T&7~PnL&QZ4tsr{dpU2Dk%9G)3!i3j5+^qye=93g+3@J!T$L9ab)l|kQ*DcTb-Zo>YhK-1a@hFQQ#-;wC678F23;6zZjU%Vy_zXfJwkhvgoPB=uV(%jvh)AwqUdl}t8)wXd$8A5<2hbTw{DY!xNy1QWWOy9?_k66L|3OawG9-B{Z>+G|<g)9ALp+%r33+`tnZdhnduo#oaJ2d1T9j0s88D*uHs@iJ?OXWG*=aYqiut_DEG8sHEsCJUoqI~*d&zA(c6*t=NADYgS2y23)D_WWsMX$vt$aj?X?TH5Ff#QMSv2Kr~3nL|__tt9WQ#b8C4WG~T{|vS9CGMlBP6EPgvDaNRv6D5uLx&#~1mrr`T7+)st2<wy5aZXC=QD_Dtbc;fOjKLn9Lv$4*~91>l;7WJFfK&GnV|797}!wrzqjxLtbx?Z!%q#M6TT1V+x*Ne`R#Azmd)yFNrAR9{-lN166gv8T7rMS?w*cWXw@WCr{$X(Lgy4kr$gguiy~k1B6evouBB*Bw?#y?K2P@bDPk^Mi>4`Q=~(0{$pn7A9Tk{0yJ|)2uIy+nUCk09YT@**acCBr_?VflH^FL>C@xF8?<TPB)3#943_Ke${8rZcNxt*xSU}Lg!&yuMAObNrkWIhijVXt(6ZG=?K?O^wi32^lLI{4}&^im1%1du8tbhZ3%Fg_lq=K&rk25H^k1L7O0K{lHMQ+#>AY%eZs9g{zD++K#wke$DH-0M)L2iqN4*L@cUdE1dz%tV~mqQ(T`X>yl<p){WbLx=@5*P-|%4ZP%e2n+=u9pvyj`f;N=k-^4^elZ2^c1&Jp7hJ?o`r7p(b+wzdgWh|1qw3t72ZXqs2~^nBnnzsS@|o$p}u5n<$f?5=YgP>QT~X(1kc97+(1o%cGN~{F^B+>m=z}q#wn;ulR!}~yzouA8$m5%Gek99M08pEYt8N(nFiuSbMcy*D36$_x;il=sk$mWeE)Mq`z1L`4oAvc<3+TE0L*jxDRjy8(tFNIe&@Q~ov`>(iY6q&^SRbsWZk+b<~m1z9Ld~k)6rCb@1qs@_87vRlibKYBp=3XV|iW+eugd^;Mi=IL%6askDtMfP8I1)IT%Eb`$gGMj)@cMypXLvw6s-~ZzoMy6*UD<ezaYKgUPdd?j>&en@@;h0ZUU-*+cOnQR)hB|H)NI$RET@W}NqlH34e@()mse%>>1C!utM+X%pO04gqny)`KdX?-}?Ob9WS2t&S$<l-BrwD_<z7;XD*6HNu6h_?Lse0*0Z=3PV9vrW1FQGA}>^)(tpl7#*xJoiIXgleRD-htla#I^=ze5GgriibSDU2B&}~9zaAagu|excDOvE*zz|>@!0?osuEm&gD_-|YY;g+C{{z5Zj$mvs9GX`X5bS7p!md^L2TnkLRWaC9XqI!-^z88zNvwY;+kjSq~mK;WD<#M%7jK@^fK|K^`*Pr)U~gY@*+X`^^oPLj$w<U>WJ?619Tbcd<J?2F1`4SU*VR>--sV|VB`W3*-8$6cKQL>d(CHi2peo6bg0c_@EvrM{;|1?1+k+~Q<5{0kC66OX&Dx*i_4h5)qId9*_)51JBoO<PQa3cw<}-Ow2>N3Q^>@k7<q;%cN#-8zva4v&N30LoDJeyWJRjBK07nu(dR22AK+>@?5lB5o+^v)Wr~e$V~nvV4yLjibIHE2QB<)+h%k7asJTQk`K=pwD3&==<>#V=#b40J>NL@*Nz-)K&~V$F7@5pN-aMJ?cu9H2TgOG1_2t1BS2_Ldw+?#&8nQ@($gCsB+4J+&_0z^>3WGu(f8PEo#!|+>wvEZr8dGPn2iUEQyBUYU=T$O^QJ_bJ`bc1S?}j}<NgxM9MJy~z!vadRMy1iTL4vsy43HLJU#ahWR7Nh-dLpaEn*isY#{uLEnZ#p_gm;WuQ`s(%^bM(=`H-PA3L&{GcS87-*o5MQxh2dd3h1Q(YzeQrYfJVhQ-f@cAY7ce?%D-PRUk}i)|Z*g)iom*x4HJ9t8S-Xz?it)i6OL&_J}y&@_{!u-z)Y6Nf?7jfHo`QC4>Tz?1@kwnV3Z{a%N?Gt;ND-C)S(PJaxacY<=4thNGjzNc{kwuL}Y-^##JC=oQZsnCQKfU~(s<_0G<>-9|YCc}2E}AvTkrz+^n1;xJ`K%iUztgr|EG0C=2~9+wh<ZKNmqX-buL_tARr7n>U9a@Bf{{MQ~rT|754&y7pI`d@%gYIN2jA%$=#r5?)?938Xr=D`yeTc+$WC8?uI6CKxL8=fjl=ZzMP?lgD_3pgMJ(@%B-=G(PoXgbwGpGd7<P9#_v9EKSjHp^i!W2MPPjXK66fRyp^i{@wRB7h%Zcm#@JoRiB)f$@s|a7?yvI!xc>{-as?w3X|x#MI3(w|NqR(y^-_JkES4-uL`?wUIfLyDAkVtK}pmGv2`Hz?CQ_s)fcYhw+151r3E?!_t>;ASiu>l>FhstQEzj<<*rlEq4JIRgH2&MO}$^(3m08cRgf?;sU}V)|UYtB4mRzGFv)U@eYXfPKa$JZ>W2O>x|;5y{j+^xl+Y1FL3r|x_aljfHFze&B|k3^83!ptn9}pF)CPRiM;NfHIJLVP3zZ;uVYnq=>GtyyG}<aUS8@|)cuH00_QEze5TB4WLL#@<yvJHGy30-+3JWy=jH~|q}^mt`&j-yo2IvD>i%mtD(Vkfno_7_5*cfhB||&h$G-(Z;iyTTz4j{r>J7lHcLb`~{y#cH$8z-NT!4d7eXvDC2yx4Wl9>TkRBkL4mlj|%$~W(=f7y-C)=*LfD2SDrSPRO3!OTTG&m@ys709AQ20QLzpoL)sw1agWb!?;z_g<PUy*{qZdyA!yO$5|l&r#urT#Ny+DF?%u34IVrEZjO44#zczz~T@zNMlC>I;I9}kiT6FEcMJlXaQrIcfk>k5DEypFBwb~JX@i2Y5}PrP=Kl{W3qXI0#FXM`j=R?Ag`#j05IR$?VO*?%+ZHw<RR+7W|B~ic>yQ~*M(&SX?wzT{inr0DHSX(76w5NPR*$Rq2@NnifnXKneP@aR(Gu&a7>8V2Wld2R6a7Sq#*o9huy*-qyh8OD5DR1v(V%Esb*X2V`SG{;2vo)GiKsH!IM(fS#Lm&@wn*aZ&>wkJI+N2$?-OQYj-wH30IM&o6k((x$us4v+Zy-mdS6#>{*8{v0~+WV#j}Z(WT0&)=ZZl*BAwlU2{<AIhKx?t(etosg@Cp7MP3IBGO#)7?{YplXNL~Qlk2jWn;NY(E(ws_@FKi_m+=ZM2K%=Xl=fAmoTOF%1Q=*ognP<*o4);bW&%zZ6M)s(wrRVdSBk71u?XWXd9gv;Xmt(Yr@a7!wbON59qNi8$09=B-;V0O}4){o#1pXObLA(9IZvkp;fCJO1L12z-l)RW~rkdcx>`uR4FUi(P04w4+d%B9%Iaz)0Yo=fWFm3k{GrMUGF!V{O4RAT!?e}fTt&vq6#C8s=|bN`%L;&o(EJ}m66R6K1^w1>4m7wNmZkYhzYt0gceW?8+URY`8~faDoWJ}WD*ouJ9fMLCWq{O8KGnbu<S>AWXo&uVurb&U0YF-jqZ=Jn|{lD3}rC_#MhP9*nVBVA#{>Dk*a0TX?0rJ=#InpN1~kc%E0dQL*nM$_oZI`gyu6i0!o5w7=4m9S(rL4JH(6^PITzWY-j}?Nx(cfo%R2ciD@T1C-Tw9)*FEU9QHkaFc!Uf8RCWoSw>=3RQJ+_kJ*HY;><A#FilULY<XR7wDX6gQ~mVBoOUKloIMxBiro$v87$x>9Fp%U`a&~C*_*CKCt=A-Z2Wi3G@0WPXktWp5BG)!(UzVY)QIMu7b(PPfO3ECX;}W;kJbUIIptxt>dey?)5GcD+V%_6{H>%7L~%W3HiTg>rbZ9=moNJ@bT;u%gIPzzL{=I7PSove@V5ep>*=Yb2>u|K5aXbN1Dag_Czg`=ah2ABOb9lY+3w~|0F|s*Nsx`Rsz@?ji*SsVz$1fuI5LCfLZi;|;)_f<G#?k^74$cY&#o?8oE~*F#`_WVbl@WRI0|%!1-w9(K(y+u<>oplI)9@^C5CYUu>5~|hMuwC$-rK<+~7$wMYKQYRZ3;TUoBv41HVB%v$tk<C$#X7Chl4jhj&+bsl{bGOfoP2rv5)8lxY7b;jh#KWD0%Xm{$FomW)G^k^cq5kf!!r6!LaPe9VeV*w<fnCJ20ipL@GIL0v+H%;3P{-SzsZVu2JWIqk0j)rk4xJG9sj3WoMI+-|G0zHvCBg?q|Ux2Ze5S`-tJ6QAHb>XwnD=(hR5EEyx|bL9V==VAP0n%O6^H0gkay|k51_A1l>{6R25SZ+zLp$K3T6k}2~D3mG+a-|2)!sWb^b%7tmoQT(jX<!|ImAD|*pr<nemTrP=_}V4D2oLoH8Ai=;N#IYlejw_Gk?2&aO}(PE^*Bg(QX6Kpc5>z;LubI*pBe_Tp*4cQ&dpI#>*sUzE+Nc|$dvxV1#~mNHuUJd8{cdg39K)OhJ6MQXaMr)O5G>?P$82S<>`h_8CSin)-J-Y_<SVRyz<222JTbDeg;Z8_#>&9rQjepBWF0{H_8d&$g`}qi3YU84Y9g#y&Cuf{%)WRe8&mwKS1TPBN9k<J-(`{iL^nH=n!mqRZd<Lz_J!%=cYB~C*1d_i9yB}WRs>OmfDDy(+@kcs$cDU08Lng-NyyWwfBt;B`q=ywuB`O-GmG54ARr;kVg0^49R|7(b22FmzpJqL<u1P7#O>TYGxaoa|xuv2>?)~_eUT2k4^qIW%}S7?T+#pKpmXt!jw9HJVk3Qj9*a;3kdp;0R<jUoFrdE^cE)X$3r;>e4WZM>f>9gv+RS8f>@A}R{o1Y`l1#npjy*Z9Niqna=^ILX5vs+y7FzGMTt>n4o$2pH$&s24>0BS`Z0;#BD=S5CL6BRJBmmF+A<g23e^_pDKZ>s&!C>g2H5FHXWvf5_L2@`@m3CSQ1`mM=z%P4>OM9|@Ah~S$Us7<1J{b%N+=K3;-0mPy|d(HD|Di&9scVx4Z|Q4{`x$7A8u%Ki6?nqw_{RdZy0Bo1&qeKDp8iG?1{`2Bba?7J4-tGeSj<i7+v2Pvg9KaT-Ob^5z{Fr7yBROobKJ*kwiIShz)<X`4(T2t1wEI#k5d>bn$9ukst5|IB{(>lk@ZP430p?r-*nIX4^qf>-w1Dcnh)I6T7O+eUc)7%pn5Y1Ga*L>|CDi*al17kH|FIErpsw<bXbj_2h9ziU4r1{18O#C-n9-L>q+ETkG{cW$2g~r^e+&_<0!T<|{^8vkgeHeM?CBjRe@I60?+TaDLb50qQ*O+Ur?ZAfF0j(8_gFn92@v76q)*A=-exh*ILmo}^6){4NGY6%TWu;!GM4K#apisS>U#kNN%kk`~~^=udI4(2S=b6bXr9<EV}npEGVRMsZmcFp(?JuhU<*u;KqLNkh$ciwr@33<ecsAB1|q4nz!>BJ;9|oVkcmMlehJr^2MuNi{vOq+_J@sN=*)eJ^Hed7rYoRRyH&G3vpqL9wQ+I7gPsC!g%m^$D|CoXf~iH_)al;}oYoN<(=>UaCOZub$aketKNgXZGffTrY_mU}4ACB+B|~HjgzX8fz0t+g_bk#=g`DlT8YD4&qYB&<Gq{63sqp-=+`MO#)lF(<uSqwIr0}%lmkB$F&_?ft|b3Bk)laGDoqzdO~vZyfoO=bb()gtr_2hlp{G!kk|&X*DUxDZGWJ-mE9M(p0b~m=OM*68we`MFtq_5Y8*Y(l<UvuY-Xz}5h{J^jOBZ^&yK4?u`jw+C`kPnu$8f&M8{}eqY=qxuPnApK}}lZbQtWoxt0?T#8Cr9{1w;w-#(Nlla`Du9ytG)cA#wRL_#=o#Y5!f@pD<zLC<G7F}A`79VZ%2`bIcn$IC}aZA9Jkis>ADN`0{`u^cp6zbrKRbX(5LmQvVix;L7M(Z#87BsC_t`kCh0`-UM6cVL7YYd0E!o3nwMUegOFjgP9bU)*z8m?hMZr@N$s8GAG%y&j80%~=UFpvGl#N!Z4)@FfBIFF0WK<cSKe!1g3vj@DD!^K52=&yJlZ@Vq(bvxQgC<fQd7P6zLK2X7SUN$#j#EFPi@ny1E)JYaC(m^ez{FmN+<^;*_0XWM|22#&(%U2aFk2uEA$iG3&Ici4F_{Y1qtI)z5C_g+CNNg213A|hG97cItm!LQ}1Xy3@U5C3#PmOtMlLeh!a&pfWRLG-NweD!5HZ!uPTSiy1s_vJGY|H_n`yGc;ZvIKh9FReZ&h-s2B%Cijg5f=#AI&J56j0W(*Xj(d9>6I9wrt@}2ya`ga4EqI}!MwQcy@@bM^7eEvR-~yY{jK`Bau)n-M3>>^)483q(}KrAha8I?zhX;POYOHHwNi&dSuXR>iRZZ(I>?Z!$!lKPd5BM{oylk4oPIDQ=k3=rYma+vg^5kbZHSicll)Q<dwD4~Krd7B*+DHKA+gte)R79mDs?&SS{lD;oZR92Jke?)*!h^v#-lp)aRH?h;{m2YhekS&U+3mZ2Cs2s^zyWcD!TeaW?|kQH3R{}f^I9gu@d{}B<|iNE6fj>kRQwogVh7wvF`1935Wy6-kB%}v$UgBK5BN;76gY6MnwMxb!UrkJp$5vJ~ojwZQkO<#T(bC#$N^JY+>~gM#YZ%DatlB@y`cCh?#p<ZCT0?PiDUom9RQ}fw6Q9tq<VucxV(F+IHMRY?e7JfOQB>J8rham1I~nJEQt-7{Pms0tkXy7mw7Wnm7_x#%M+?>jXiWAcqG}8fP;C!)2@jn-=u<suIjItB2~`nX9+dO+9JukHK^cxrNA9gg4MJzzO}LtPrHM%l)1V#j_ZhVwpmPrrZ<x?B%VP^z?l-pHE`hbku$zQoeb+BWsbmbsyFs=XnEV-k`PmDU%JMfdJ;tMC9+}KTx#l$~QqFA%GQY4N4TLZO)DcSJZ}j?)XWi(W@atk2<%SAtpM7E>Z^*J2+ViOeApfV3k<kGkrfr9|LGCh**#3!<k|)1VMz5?gO!TG))#^1xtm&1K%{bIJmHrtQrS-1)|jbu+S=}HFHKWJ@A=-TJ|o9<yOJ_tSdM-<rI6zeL<+eg2RY*qF84Q46$;dAJDn9*AthxsW?q1W;`Cm8?DM&X^4m5$tzSp^S#nl6`ySq{S5rGe5Scn*9{LUJS0kPRKi_9sl&5NV1n+DM1j%cr+m<s+>RM*Hi5d6zs(NSd=}RWr4$X*52rv)C0qR4Z3Ms^dKB?n;fjS|JAb>r#_X@JkO#B|tUt&lbXBt=ND00U)Eg#@obHmGIYi+-Im;3HQ-)qLkIUWvrzvlO&isStZNzLHC1g3R0<5de)IYX?$bg?Eb*M>-h8W9zRi#<JY#ceQL}{XXeKR*CSN=j~U_?FxhyGJ7^#@*)^rU*m5ffS0`XpZ4jll%Nc+}5zkh-`57Ly=S^|v5ve_NKi)cRMNcz`F-28Adxf+q2DfJgyWkLs}GOss`$>ZZ(qZBfHe9FAuU#8iHTH?2b602|N&k>3Z<tsVS$pWUpXju*~*5ueCnFFld#_<c1kIB5UcJi*9yO+0a_qo(*Kxid>a;n#1ncmIbX{ic{PB?->E0A-;0PGOCP1Fzz|fUa<KFQaI7+d)Lwbe=cr+f4wi+jm#>eQ+9%P%yo;kAVeCf$GvTY+LjX7_ce+cDehqRML3N4M#O#J4aY9tS6SpeO0itGQi1CO38nDLzYn@p=e3!{>W^4+IKNT?a1|(pzsgcf)N9-nv5S`i*T5+d*&MR+^Cqxpw1vjr<Ag=4~jB}3IO7{Kmcz)&({F$msbx2K98Hm;gg{BI@<E}KN;`Ch49eb2+-fM+%)5eR*K(F+@KqNpwKO9a0yM&CPTY=nl*AW0oS5jb{IurFP5+8tRL$k$zyS9l=`_bfY`?ibexx9nk#3YI`BHw_Bn!_X%d5NO^SNF11$;6PLH=#?J<kt)`l!J+-Sv3MdM)e(_tk*nzVkyOgG-+j^ANeUZ^+==W${aK(-__gx&465PjqFJp;gZt~akM9Gg;dQ&w6Cr6<PYF^IUU{7<&?(inX2<5w^<CLPDrJp`^)BUkbMJNvKwZKX+g%?Fr6MXj&>%-~u|xoJ}5wT4_b&P#)}w7}T|NhX0J47c>S=&IeqDgH>wn-CJ$j(d&ePM6d-C;cu0YF-qAQF6;WCg(!80PO4BW4|G}vlEQKOQU0`waex*81^e{Q4{{sXv0^UAzGN#l;C69AzSDeT;|Sl$wRL+I2ZZa>vDY*VuOFI(h-1?1S`f;kRgOquPX}OhCad+c0s<ptQC9t!vB65b_|JXDi~IRNjj9;q_O`Z7FhrWn`7Ykiu7*o2V8FX9^KSQ9NZGh4M&bcVay|@xkLiwxM1)GAT&8fdYDF_H6XF#66c(COe92@2?UMPh<8f_1MrlC=!0mmJ%X_ih5R1euj8wY(ly7zY0A(;C>Q+k@q^BnJ2(iCAbgLiTOIU-j#f7vYpkV!zjhu8rqoP(nFwL)v0VdHyre}9TB2u`9sziN7oHQ_spE1qxbDf7A&Q_|tRbWn_PY$yzZPrtz<8}E5+lgad~-}Ss6p@WDmPrF%nkkG@P`eiS>8AByLQnn_X>T_fG)|veNA46uQc);bU?a@K2hkmsC2&dMO%Wzy&cMSaA8R1CLw*Yg!)%WT7`H<A#zvy7hWuc!+2s_u$DCm_M{G^TBFOCI|FtDk_<-c`iSSS$WP^!`Kh{R_kELEwEMS$X|k}$`L`YpD@OwhYOLYEt5o2{q?8HZMu!z4&4Y{p?|*3Ie2i>RX5Eldp!#^l3aWidO|Eye>h&X8UxY|`WvG-g$g!G99(9R}YpKz>q2v5GWm|RNh?Zeeco@)HE>Hm2M^Y~k+X$o*EEtlVd-<TI2;4J=_p$0N6)^IG-M10(6#To$N0Q*+uA%+68pDwlRu?OIG|B^UEZzz!zGj#`e@2QyPGPFwuP?^TT%<>^W(*A5s`ja)#Hz7(tEZwzl%WN*Mo$Ea-}%~RmG5MQ-<qJL#>m8$_h_g$4#_0=t{Y5Epgkd{o)NSKC|ZZEtTJ?~9%F)~AOvj$s&H*bOQ70}bHMBH)a&pXM^1Y4l9ZRCBtR$tNU@=DMEfylxwh@Uw*T$FhoDeP7ieXjNNCu%b-`Cnl1M3K5*c!{-{p{PPvLcVbzTeOW&}(GU<4CmZ}m{b5HDOU7$OC15fKTK!LiXE<q%-F#3gDlVZ+8Q6>P|uPe|+YVR@H_T^=BD!RU0Lr)N)knZz*JP0IsbOMcfU-OBOuQ(s1G^lwwUFq7Fxv?EcD#NXd{nb;nZ=b?yz;AQ&06eCZ@N`*6PwQ}enb>(@9sA0)BZ{1e))bzYodr9&9U)gwS41mX+&iSodub95pZQXotIR_}%mfTnS&FzMN&Pym|CHBDGW$E%5Z(P;fO;o^Lms5=WxqGp5oXeO1iO(9}x1Q(qRx1b}dXO<CsIdW_D=XIJ=gm96cVqrDU-C`W<WkC#cS<tl3;CP8nzFf1h#2s(Gv3&YaprQFZU_iEWLzd>+>Xm(VB1nL)UCuWwMO$H`R}rFGH+7MvaMPE%8ZO3DPzCAQD6RCwZ1-@B3n-wj1T!^l-o7rm3I7JtIlHijLUf_!UwDa%(ZC7A(G;s@&kWx9FK0>y-mcuRk+aVwzrNwT0~yOvPe$RCOf32^P-h5U1FBDS;{_4v;xJL+au|dqzk4O{d8_WOPq^L<<ZzH=-@VSQ3AS<oB=3IY!k?{!dZ{|@!GX$4PRKH-sp;jx~M#x%Ipzsdg<lp=!>?c<=g4an$0@RWqj?oV6ngo1rkVs;)F=Z0U!l@a5fqbkQ6LL3dk%JkKG|@cKYh5tUYYz!=klODEd6jt@dLvsG-9LEDUiu2KRorTDRx6?ziWjLt9K-;r~7gT_tjs$XB9JW)7(@c+*+M(zM?z5zCV0>N9md6*c4_KhZNIpZHxZ{Jj~_pfN89uHTMzmBb8&f&@D-{Ojg)vsf0BFVexanjXnn4H@2pUnZ_=a**-n`qquLja-m?2#Gm{Va{c=&AEEi^R2JZ8PKiOPk+UE4a;fGHui%FE{gA8CaA8tKIa;5uJv;pzkHWDYi#7g{X5^S8@3}Cx!XJ?>8~Vq@yc&kZFMXNBW7?=gArBR6t0^+CFu=mt>CQh-6>0F=9z=|NM*@T%e80fO6`=k(ps?Wg0`3lVj;PDRheJz3Q>U*;nV{f`Tgom^_;e@?LR36Wq?#!?p5u(jXvfM-<(}`I-bP!v-NoW{@tyfq4jafLvk!7Wb$x`DLh1DfQaV0ShMs(QK)l;T-5Q*-Xie?f*=TjrP3~O(0n;cBF1uc!jA;<(0GP`q{cA-R_11~`-u^hj`IBDeIlcW9}1Q^j^cSDp-d+!<=4&56AF0pJmmCX=tw_3Y(72+K|&5AErSJ+(I=7@3qg_bAkpDHb3PF$h3u{zc&H)o>>Q)JB<<#QcAd6R4;;hrlP*ZmQ&I%6928L?_(3Y=^zIKxf_q;qk%UV`NmXr&NFEsj29n7KKldHk&K(~ijzD3G;VFLysut>$70Qy&0#U&ZF|HAXvh$Ym?5eZsZ5daXjncl_HQr#p7ppO2VshM5#Dw?(L)j=D**0dGXCJe9A!@UpvKN*^TgLZi#qztvRzIfp>Z#Hj%W>VzToq-ey<Gl}_pqF=x@sp^e{L9mT#t+EbD8@n{xC%`AZ99EyJ`P^&V0q+ZFOR8^yFKl*J|&i+|<@`zSgfBcl2^NoLcSmY!jOK*_kAq&D+(R8{_KW0}x!+$+;x4bo24Vzu9Ow-DCO*!;ee9+G%U$roJy*KIvC$EkC=zkbcu{u{md{X}z19p2by`^^1x|RdiKZWl}y@GgMw~?iK2x$>fZw{=OZ3JH5_};vmtEW-Euu+dA3x^WOQ~1us80QS0(_nYBf8noY*H+q|=w%zJcISMPAXfc0){#@eqgwar?gZ)Kb$lf-4VN#y4GxajUGJUnBy<}#e-f75a7N7etD72P2y3=rY4a1uYE@eN1oOtV#RG$=Bbe7)wqp_blx>;6rP6$?;K8)2?g?zrmqUG8zmunZLPKq@8zcjPf)f~iWz>%xq}@1yOK{A4n_q}(q=B1dV7UfQK=k49dq+5~@E&@I=u#ZUZ3q6>#S-2~a3tMj5=B+aw#5hMz|#~5o;=J^*EE-x33D^IH}pk1=dKPN#r=)2^QD=xH~z9RdGe(&}?<ym|gDBRFMJcp&I+kMA=a3Bfn8Ec$Mxy<!-VT-|mBv6=N3j0;Q-B=xPcUUw=A^99>JjZdWTuV+<jT{$l!%R%L5JSh4N$Z%a<NvL-W-wok<$tSnz8r?l`Dr^nwEE+2yD83-<qd@XeGksG+u70eoGs1oTCu+qN$K??BZgg?WQ&O$iF=Eg#k-8fq!$zU0$WaG$^7{aZZWlGAJOOJI(Df8jxx|ljxH)q9NFcy>KkMF(2kA$$uy|SHs4xko5$OB6ECu(qilsM<ON>~DucQ0u?1I~No((vs>{hw7aMjY{my#W$-FEhQDMjZ<iB-1>!6F=K2f$;V#&3|3?pXn_0Suu`AyY;#H?M#U*-=?r|WKFr_aISIkwhD$u$~DQVDpj@5=EC`2;^7FGc7>p<6=>Oi#`C=IfMuk?5jdDGRM53NVsXDm6XyHk~8V-lG<#B4ayRx%pM~)7GyObJ)^ZH~+h0xv+5LbIH+&2OxH6VU92uOh{AesV^<$>hVU<7UQ^xCFUtRiJ%iVwcGj5T{IOR8EMZF#XH}<@ye}WF+D3>eq6=;Xy2G07pEuVjN(+`k>7)}A^<dmkf4X{*Q~(`Q}eRam|?;ONN_*{6Mc)|2NXEi0D{Ye4i#7kxP+Jy%)sUaz>Jlx0)Z7BOQ*wPdaeMT9kt_ORM*y`n>8CfN?m4`%u!z2@*d%wKmY{K-y9Sfk&DYS*9}6Fg0t}yoRR$^Wsw`aQ_2lWy%@dJ2!`?$IGz0Z7Al#QD9(NX?#u()pg>^c026z^P<j48A9abJCpSe5f5w(}-BYZstyXKNT%{S~r=aiyJI2}ndzUZF$y(w9j<HW>n?jUYowULHYK?x*Ydkp4;g6M(eCvTZ$flJpD>iIptsCkin1yyO>0>W#d9me?Tjuv_%aKYMS)@`(LPQeiBu?L{%W)hro6>T;J=IqE%C^k8^-FBSQ)@I@b2Xh4=92_VfrV}oULKO~lUJG@OsO+J`?Evl7ltN6I;c+Px^5Lgq0l5*p->~K6MjCPvX8u9G1aRp>a><Xp)!*fqDZWi%&{B|hdngsHQePsvgfbAshYgmY*63E9J*7!d2R*!i1=<}#y99j>1|T-;ZjVc=7@v=gNE!{SuCuMCS^x@-NFWHw$;vxmF>M%RO$q=latd1V2*(PiNY|n$Snm-7-C?-$wy9be@HG0VYOnh{8tjgFmL(FB|+g%ok%SVTk$$~X>@O8D6Q?WjB=ycp$O1Ml186NhaE2HxPj7$U;-G^gY6ffeTf~E>8aCE-wO7rpu7@h0>Nvi_6D7N96cT%M-T)zO0JZYJ?AJ>rOzeFO&)HOuj~-qASgYeW8y{uX`N2)LAj%@dX?n3M?9l6+ppWRnMgV>+UJ>FNRI7q!@qWX8=rqItmL71qZNo0UX{s4NycFI7M8*t&XJAm1O(MM!2}InsPV%GF?a~#2n~?PpjeTRK;mw(I-%6EdbY>uI64XUQ5)qbD4z0B$7jOG?WYaeFHln9^&xGO5|a`cnx0zXk|#%PiPHH(6z_D}Cy;5IM8Eck$(tiyM_gi+6`nAeJbJUf>=X-dTJyT-{&-R-mz|F3g}6ldNy<*~3>DfZjtY4Kpc%>nT03QXDW5sAf?+4p48zf+#Ko)C?XB|c)ZUJ6k_;9B1((wb?hH*YAL`s4JL8KxdgsQ3*~lZMykw#Ur~KrpG4=Th7qiiL$=ibI+#JpawR?nx-3wUuwf5!HISOgxYj39|X<SBTCY_tm8tQD%#D!+X3`<dSp<Qk3rgU-nsnuDtP^Mkl1y<P$sF~=xxA>x`_N7yrq!+Ggd23hu$yqv%lmeH}c#)jF$Zn=E-BX)&Y}qASnCLv&Cm+=a>d2N$$*pKPvpP)Qy9?!=0CiAEEK=U=x0+HRaI;!ltXGO~flz0?THniE%b8fa-N~vRkFCzU{lE8;IGpXf?JS2kjiljPf|PA1EO|weZs>fB@6`Vrecf5SrEZCnQc1^C7%5YlMUEUN-sL!XlY4J=``GIW-6t)bu{r0J-PtWyJGHF2_&FY9(|5zoYtH!tXK+Zf)*B@||4;1lPL^NFZ5)0|1IQ=_LV8|Q_71tN^lf#TqSD7Wln`3cGvAa-3>S6&9ImyyfLg|G@W-pD_-bx4DO|Kj4#fZq5(6|7ffJjEc~maf`(MXfx6#8|KUcg55*Q=O@y+(JEJ^xKyKJ$SM~7LPts~clGg9Y!#&(nMER+I95zZzfaN^>KXiy}OXXSFvKJuBf+er5O^3s3Xeg5vuxMp4NwDm#?96XRh2v!o(*{INpu2!qn-^Z&JSN~@FAz^N-gN}Wp6_UQ|37S-{6BGBQYBHg+Fto`3jP9ILTf*0dLNw!PrJRGkQBW7{e1q<cAp(koFLzNT+Z*%i7dH1+$@F{>RF@8&Qpvq6`_OTdT!sgQ`tBWhNGe|HY{wD2AySC#Xn7kYavY$817jjU2c`tofekR{02pR~Ok5z-5*sVfsMC=p%zH6ArBBq7)@iQWbH~?+$_(_$)Y^$eSVu>+Uuay8X2^(XI_O|!g5iS~EE5OJV_=TjDk>SC4ajVNLT{n6asVVL%;uaS6Fqx>^Ri48sS<LfXw{99+vwQGTru}nX{FrdUcs~*HT6tNJIdXczEVZnxT3kP9rPa~O-fMN#ZFC|CGYDCyFqVtpP5R@Y|&z>GS%h2QF2eG4#sma8`H8)d!+Jl!@&)WR*VcUYzKuX$FS+aDs+oPD5H_;r`c(}7w38Pmc6y@jS?kVcF9IuRr1tO9J0EP-yT1eP4Pui%&|+Wm1u_2MCx=rHC6VvLQ;7p$52j~R}ji41=P`G<|7)Ve}Q1O_ccowl+pBn<K7_F$iWZE6FpKgfCYdcRs!gry~Qemk=b>*38(flVKK7nHV_DwHbA0?4Ss;KK@X`!p9tD%*|y+C4U`Bhh#^HFfLj9-8R19cavCFGppSPF?N*7#4yDqJ(SsC9DQULRG22GQ6c&|GMWmuKa&@#y8z80x?h;5EK{|GT;6|Cg=@@cxV-%UB$WtC34GM*H>=MPV(-Dd0NC$I?_69vAa-Sn0kctoqRT63H)fZ>*9zmDII+4s3k(dV4*o@9z_p=gV!U!Z1>$2vJ<c&1d1*^Obg4<tB>rY&NZm@1w^BcV>p(AUEiMq-1r_v)j>e@V4*r$`rDz@t{7ybHMo`*mp$qT0^KNgixC^7MLsaUIWpF<?dR7yk@Dt3c>U_3X8iUdGf*8oblZ%#;tL`AkApnPIiYc>If2cq3Yd274BM^Lr6G<!rOqd`FAdi--V^Fg~!<*3G9>!Hb-&uDDBs{(;m4lUpSql6r6n8Ae+QqU?YjNGL3l>#OmM#^~!J-kS5xr-Tbs6ZF_S%;(C?-I2jkSqj=qAY!>QBseaFzNA+7)lU1eilz=G34&hbj_Nko!IDyF7lfy%&t}F*($qNVM+zFos!bx?EJc!FLujP*=4cZ(xURq^5TB=6W=<x;pB8-GF{zr^<_##^0@z1`|6{VYu8e5dgD_0UKh&?5=SQae)EhWHn^N~acaT!J|<NhTb&pT3zEP#cmT7N=DMj|{!5Sy9;DxFQCt@VMQgHm9^@ILF!zW%v|x|u5vko&CR#O>Nn4q6<*Z3>GTT5#9u360*6Q|=$yFxb;g*^9R$|y!|JY<*KPsn_SyQb>nK#Rk;ZEnO8l5$I>vSRk>(DUbLTxzRCzN;UTkcy-1oO+`N^SLgu@F$;IJM;D;R?rh+CZj|yC45FZz}?_ov36tIxeFDAb<dqKmZsT5J*JwkW3<y_2CCJ1543|5Tv9CC6b9~j>0g~AfpTd10yg4Fu(u+5t2M0&ab-oxSL2a;RAHa9U4-WF0@EDuWAtjq=tLW4XqLTkj6~~>$r@PP@s}x>_ADXjIs><$fSZoPf1#wF6UTTAxRp`g%@8`;xkHnj<RuY1n-gJC%$<nQRAZ;7gvcU$(b%48OLG{q8_$@V37%|Nax{%tUWImrqC6V`aqv_<1e5@U6d#FuIn!8^+4^t6s$C9!3Ae2)u@ns$T;<5n6V%h#tY)a54gT81k?@jZvh_2l?pa!e>9@bUc;h84U{t=l13<G#8Xp4`ETe@abP4xib;u+EQFFR?8qBSful(qR@7unN9`6D%2u#nRxupeaY&5iNN&Rc4rhw~(htLlP=o3>;r)OtN?rhTIyu1@(xBwKeJ4&krb12v-fK6Q-4Xs*#lev^3wYeDt>Py_WJV*;T;M*6zRlsBl83zkLnL`!B}U`~<v{H<MN1Y!x$sX~@<2knwn0$e@--Z9y;}A`qOtAb*2$I#YZx21FtlXV1s+Nxs-wj<UA&a&eiUR;MvBn$LmgcS5ouWuk%R)s_Q#kFe;g@1*vE?BI`eAha<JeCxaI4_yZMHKg<vDe@&9$480SCRs$`dV)5DBl4`?9wAv6n{?%W6+$9cu?s``V24CEH|7=XAR##nUm9aezj_-?Wi$f6Mwh?rVm=Pd}d`6?--u>ipH?cphS0mVGxx1#03_{c-6=9fV2aF@ZHlT5@0y1J>vw30`OQ;NNW;vLmy{;;5oB}YO}aUOZrB!aXe!4wdGQ)s14VYKY$#glig@nE*tC)>;Ok#3=-`vaB@mzaV1xnv96A7PRpmw%RXy$iM++-&bgaf)_5)qS=wO{8NmZCi7ieW(~FW>{mQ#%b~%#fFLWpkNR;q!x@0m}xsGGQbL6_Bcj)k@E7zO*7D}on1o~Wsu%K?&u?g*WHTp61PJ08Xq2U!*HNI_t(;$$^A?!ZT~ygYvFo-phO4IffA6v9WWz6*u?SoI1q0UGYVn0%^u~iJreHuP%U*Ryn#hKQS|%xwuGlL;Z%d4rBCW!V93E3OhV~!bCo_bRx^~xSYV>qx<_!H8fA1PZ>))9<kwskeS>NL@8~HlCi8zhPZ$DH&67o%DbX)>S0)8{b5U@Hhc#}=&)@8QxR{KtclfD6YeD><MnwZKfhhiWa8KWLMND^c*X-|RIi~FD7vKZ6LcL3f`zcJt8+4LJRU^dTc-`ViR+o;9M=PEg7?i}u&30*I9XReCh+Gbi6!YC284Vk(nr);w&jy%WD0Usbu+&70LF{}mR5(&KYeQ|bwV?Ra?KqrLY?g;9vqb7w3M-<V7jPi}yMm4^wH&Ut%`$a=1=8^Of1}Wb2jepRE0-%0t{iFgv^Sd<6`{c-j?i9m8H)4<7LLM{_|&OUhTJTtGUTvAS%zE_(S=fb%!iqBhOFqu?_n{d0K&b^K`t_gr`O3ECVh=BQ_m;;XtNDWA|q4Dn(3-<_`cg!wvOvC#+^x81Nj5}@eqoWjV_eC+xqYD5J%B>qs)AGK(aSR72AHs<iGAASXewJ9yF?>`*6h)BlJhY-uRFsziS%KZVM|yv%Yzd0_J@G6}{U|iHZ#15*AxUAutvcfSkkQ;{G@F4+?dJ2J32w@4twR#)oqZeBCv*!3wJRNK~8B2+e9<gPmn#H1C7TJ(8=gtakOw?o&gJ5z%Rd?yDX~QFC)Cqkvl~>IAZO&{SKlsPBa)+H110t$n7E^<s&fC?$+MBx<I+&+t5=@o1#!&NOVu&el{^uvlaoyZ511<}*h|&NwZpq?&LxIS2#4&QpDi1G}2dJ=zyp=Fd#uF6HMdD%m!-36iQ22rL(yhto(mVa*VQrneJ^n&BdNlQ9jH52f98VpiR9_yH*4cERJOJE{pYKL8aB%zA$Ier1^NJDfpk+Z|~obs^x?J~bMv9yB>G>Me4-Zsy(3q5Z-}7t6%eW$(GtMO<qKc_A@wyp1t_A>C*Q*+{!2&>sfCyf;MT&qN(bi*(ey3LVPpe9Gn@fSZBcy@TTwmX4P#we1$>Yzj)_E8CQ5$=we+hzvlJ`^>93Mr#So2;l@<M$u2X7Lq1kkY>Z#JDyk?;4*FPBC413{q<}x_>NrUp47fFSK*uu)8O2Gw@JuzjhGkjJrH!v%+!92oCSf+Ox{*uKYKthoGCuLN}RacWMkOQPHCoTo@wV*Hl65YLl7q!`TH!e;4o@ntAVl@YvOU6nC7c{eWaJFHOAb%m5=C0<Q#4s#*-^7_nSV<Xe^T~&z*RV;;356iD_`=m10NGPsGD=43#<`O`sUy84rclI&U6#6=Ces<lYZq$LOy~+*bV*K;sM81g7P$Xt21quBI^fvbl#Z7pMqA*R~m{V{Pl^FW2^2;s8YcJ><YzXo8EbfC7NDHd-sU(e?ST?{u#VeLRDCxT?k6+hhr^<T~mesKt9qNX3r;Owe*e2QWAOjf4oRFf*SUrr0T2cTa9L+Gf}Z$_!$t`+KQ)Xc&1S)-Lzq%3W-}7%&p{$^~1EQeleyLf%h!<Mr#nPtVJzY2V6|=dRGxIk{ax1uw7;Cj-1F1)@)QQP{sRmw<7G`UoIT52m2$05DXMRs78<Exr9K6YqgHvHO-IXJ{Gn8-WlF79B|O<v~YtA+SFe#}+4KMk>$ZDKl{6X=I!%L)(9vTCLvhb0__JYK)~J{zEx&&Iduwr3AvV!#YzXk36Ba8HG0PB**ah`Dnu**8-&fsj`6itUHy>lnBZ1h4zcNQn&lU0fy;(Av#+bxZWZ^7`n~CK4CMTc6iiXG*S>t!z=VR&=?t;zZhH$p^Z_C2;L8)+RpJrpgsg(bM~kSg{^h25uCYOBFaq0<qsyI)Y3`*rTG0#EU4V?h%dAjc~_kS<XSa{;Ob!b@p!-n{3F?^W(Q~K&KFzVALXHssJ$a|k;hy_Ij0vCAq_?gL}cMR(R~pqWW6d;9LG@;>q+TdG!_&%V4b);c4+<aD`f^1NCSGg69q+qv$EG%2M}0R8yI5NU4Wr$2X_z>u>mvIQ=;cRKTMgo?4Zh3@z^sW#<U)|4r5bs1sPR9U-S?UAW9Ip=2ZYJd=BY6-A4Bdxn57#Hm&}0jRZ?dqaZb^0Cyx|hUF1Ws0P`?Yd`*+uX#FpCeOS60)CF`8*EaVzz_-X?oO8x{HKcvgG$Xx{s|euu$PLl7nzyJAAw=fL&hh0hhpw~-``cHf<;qs`k9T7)5~*c&cTj#7IBH53H&rPIuB^iySuW*tnt&+grNw<J^ww47eiC+KhK2P@0(XhRNs$femaL!N_Gp<9M5QH7bm|eO@Oaa-!Ea<eY!VnJy%;(`&C8PQQ6jso*&dx#2Jz|#W{wfJ81|qs{TjZm##c>LD*K=A0oXanNe3y4FYT5YP4^ks%2RZq#U12(w~%d1_rb3wDe%d$3Dp@9jb)4!YEnynn@EHESOR_NOZy-CL018!x+a7;ZFHt43R!(8msC3;X>eGV$+O3(Z3nGa*6L*JXuZyW>q3t%N!^oJIt!OD|^WX7RTxYs_kM0<Er!1SqfSL6@YCR02&0ylSHASG=)RQj+=r>$O%>Ex(R!|crV{>9qIjK7_BBZaY!p%Z)MW$gL{{3OO&jZ3v%h?jq}$Ttt*NUBo?AW`XWOb>#Fn_*sT8ooBqH;F0|X|u!G1DT={*fFV{KA&_DeBs^Aw!521LrRgC)5R3w16CVwg900(7}Z=O*eqN5Na4L7J49fjRXX8|(17@yTB2j+1wxq`s;@$&=l1KIxEZWasS0>nhzPdPr@b1eP?>)yQsOGje5-OKj2i4RLnSL(Tqnhj7x89HN6l?})$+`w5%D}R<W-SIIa7sYZLhUFz;muRT{JP1NkF?OJUXF<fajGD<nfX2agg%WXlSh+xssY3FTG`sblSR{5cb`PxGfUDpJw4xgfv8qu<t&xomjx%p`Zx7SaQMHF??j{j=ga^2Ki{|+;<|WgQyU|d?Jk2qM=EaW9JWyC;8R-AZ4I?54k=VdDY)HTDd+y%Z3Vp<yDa~D<pd@GW=sFn<+x|%<ZkCIuLYPLVDHHxt>IfwMRj1dJc4)vQkDsiobxOl=_`Qq|G(>Jl!oNY}fpa{w1yJ+c4B$vG2?qa90@_1gdjQg(kwbw^Y<RR%Exy<(#Tb#yWuo&&UXZUj-P~r!{fJFzqr&RQV;S~S`P8M@s6<Ts3`HJKtNr9@UG9^$FxEARvo_X*JS{d97eQ7pkI%Y&4o}y29ItU0eJovjdp4${w5UU_(flZh^rqJ+2#Mc`rrX?aBZWi5ds@j0Jqx#z?$q4A|Ix24Yi#Q}p{(aSJN%{%Psa!moc>^G8E6wkV^6vik7Kp&%D>=THu2tNX74m*z4yxV{`LH_<8OBi$IC>AvX&9NWn|_&sF@Q18oKxsF7@U`+iFW_QL;d{;EsHj;5e`JT=Y`MuqLC6h}QImy@M1#(U~oV`UI7dR<zW1`0*u1xujkCc=CJ@^%vpBbD_DEwBVyAQcvixq`+ugs&l(?xykopJwt7yOo2NKM=ZvkPBeGX8i(DaLdqJc=2_e+Q`;%uEBTq_M}4H5LkFVEXcVGzaeENN3p&g?=*+Z(>5FAY(Lw;hr|1WE_l=6d)xRefc>p$tkJY%STt266^zO+Td$vV(wD*>=;z>X(F^1$fgLPz=AJNqvgq)x68YlaZ4ZW9|X_4wt+t40HqHctF5WuLWb!z$PtOr`ItL_$n3voFOXm=06sHL>qQ@>4Ie;{;HS43cPyK+;WR%bq?DVa#iZm;5Lw~z`dxJVkkP>yV^6MmCu6BNA8?(!5UR>{nNa(C=3%#D;VWDYj5*}!wmK$}*KNxD}|F@xP`4k9Pr#l6s*<q%1ZVN(fkT<}IWwprL7FKsw)_5p6jKxV^M{T{?bJ1{)E>O#IzyBreA{d^eJ_JqoJ+_6JdNXEi13c^BHLITVcl9oBPK%$g!<xDduw#G{2vAGZ4EQYs*w0!omNyK&PvBg#>n4BwEV3->RTk`=fA-PGjV&7?Vx>Gm^TV)rF!8+LE6iZ8r027VCq;CuUJDA)G7qaC3AbmlZtlPyaI6E-$Xh*-`{%!}<?!UgJ7Mhl4*A7u#j<x-%W|&Ddl^0w}G!XVuK-1Zlbfu7!!XU$}k%h+Qu|Lx5vT#URyy`?QppEUo3XW`8xGRT2T>ucZtwKT}c}EEVD~n3zT1fm>AOT7Q38tzR`fER__8Lh|q#l*PK;B3yrv=F!J?a`pVD6$qAUK(7-_(<2rQ#n?!W%3nuR&*!lw@~9AnaafZzve{pwjTLPNo!l1c53c4~8l&z1%TIm?D`TddNrzuBK=UD{caGuej__e~<&MwIlOeog%llneT8bRZ-3_b@Pc|2K*O0ZuW-z3YaoH)CwqPQAPz?VUr+OLZv_MzzZch(uSJZ1PaGhp0--msJzdIT1=5RUz`&c6ZVcrr9rZW$PF`=M=Rlf4|nge<=%0;0S}j#31ZsHI;SyV^43Ei52LIuHv^b#{fSy|<zRkF_rFG0-TmA@SRqwPM`Th<mZrLAdO=S~ton05`%93IizjEr(xpXEMjIoE@9A1AUk=6Nj;^i9e=3}eT0g;^&`@K7wVZuCU!y@z##SQ@_e(wBo9`;G5jzN$uo#(=wO#DKD&gU&iw(%Y*<jT&658VON_H1c0h_=R5q9)(6&^%QgNrDZl5ntSrvy1YQ6amCk{E$TF)k#{zPHt%aPFIqJ~4`muCoNbAb8<Sx22=?N*mhCXaeD$F(A>Rk$+DC4^^XY(;v`+k>2y$i&TJc3ZzmB8C6OJ&1<8k0?{F4I3rcL1h)yy=YNZa`Q_~^db_0>{Ma(LvLDfRN3B$W@eHsMr5w&~Uji)_h%vi?%>XI`r%d=U=Cd&IldZ2I1D1nMt@?Qp?C-n1L`i4#;Wvei@aQ)YItqzv2|#TBXYtoKy?tu~=t;{K{mgU;;oSGM5mPAomkhg^@X>kY#M^;nE>7I%hN^qX;W}aEQE${MeSlKsjOLE!fStG{TDAYws2g}If);jW7JW>>{3PO{pV&!Pic(N^6#qKt2(d*u7Cu2((5c{k9sC1jZr>X8aksY!LBRr+laz@_1@161i5bK~*NSyeN=Jr>wu(Wph0A>swRZ!%B$wI~>b_5EzqPe#K8IK(`@O<VF9IOR#+>#f%0DTPpXpGca-1LacpjKD*A+e3p0-SIxG<sVx%1aKV87_5!yj;8KZ(q@QBdk|0iX}fg#_YsQc>A-q%nWC&3!YZ<@k4n5WeMp)5&vQNk5q7qw*Q+=NldN4_s4qG6|H0DT0MqwYbRKcy7>uqo2}8o$jKkm$SGp5joJ##L7p!Lh~0h@wSy|2yT8(?aG<zE1x-@lE4)iyE9lLUgx&ddD$k={q8oI5$VvrA!ow+3~v#kF*h@nv#@@x(L|k&vXXghy`P;A#%&BsNM87^>9zN9!u)H#qM6*0_)#@HJm+qoOe0<6!46W8stc^{=~buo#R>7?1l$J=h*zZGcC`DtX_GYbMkGtHt3&yrxgdy*_v`-jwuRL?)J~Oj7yHpFL+smh`JdBC!AO@!X$kqp(<VLjAtpG1G+_iNF0|T(p(j9t$Krmhv6I{C*RY4LFu|2mfFIW+8y?Ize6-8zVC-~)DT+*<bOL~FmdRt!6l$rrc(HEg_S%gKcw4OOYo|YyiAi_OoASHk@5yb9a=KKhO0HFtKuAaU!%k(wxYeBBsD%7g9ugWaWfL!r@gg@HOu>Ma@cEswg$+UuKk1iPgQp&4zNSBZ%W7Id{yhC#kz3QboC%qU<y!$Tnl;a;aCHoZvPYw7J&+iUN|~eMH<y-PY84j(%e5qZgRPc)rdj4^nZnt?EY@`*DE4|6(jF5g^K;DyT|hsv4|+p=Zo^Q|Any!s@SbVHhEgqo!QtF2GVQgUMT+=}9%~?W#&-%Y2=4dl6ysIHCQl+&%fV&UoQHM0vV}x?e^H)wS5Pz$*IKV9A0MDSO8UB)M9)UG`D8gNH*{?oUH@M|68T%YH}Hq;-fLSj32jjHLcr8x)$ed3powzxYd+O;=o<S=p0{a+r>IAiT5A+bz^@2a)%Dx!dudxfVo9N!aLA;8J1=jzF0y#LeaT>p8IvE&yI;kQOcmlHM+r=ojLblQUv}@u$DN1uZ`n;2abD?F{*uQ6OLBVcwJgO``$(Pv(L(=^h`7EKG}cXImWC4IBK3A{y^lrM21T+xeHH*GMTTf70ry=yt7^+|4PVLSVMV8x&?TIznwQ8Adr&DKd_6oeoL+<H+uNC*XXj6UeYsn(QK@VA*V=m!DiMenIlaW|5riep$e|)z#=J}D;y^Ltf~aAsJO4b3A>}R_8cQ;JXDHFhxI#=p0~7E;<4ognY(``VDKx6O%A_2@E^7=R`+s4QnwlZQ#}%U3%P}ohLcnJJMJWPUTN!5gA@;jsDR%gcYpW+DRv+vHnYr2ttXL;VlFGwj-+C<QO3B;+=?MgkJB<^S7~60n$U8v`Q;-cA1wbEmZyyoH-$(Cn^u1KJMJI*p)xpTNQ@D{*eTWqv?EPP5LUAyIgoL!hKnbOEm1Lfe)0_A4{6+{bM(y`hNox#KXrRP`B9AFH|D&{rB9p#5`u})|)wrIE(yxRPlnEd*1^JuFLESTpnMfl~GG`v1SLhfE`wAHwf;GZ9ay_}?IIE-2>gYx&`!)bAYmY#ML?+M5wVuM=jAiQy?Qk9^=t=Jo3i(6fnG_fAAW&}Bs$tC?I<6ByQi5G=(^#Ot<#Nc8#=|a0dNBCNu{mrK$pS9H*irm__+MKp3CRqj*j|HxsXkDKE_LM3SU4LC-B6aWf{x;IpL?>3G|o*UZ2?1Ti8GOWN*+~uWnQetdZOS`0bku08U;9kO3@Zpo-d#j^)hA;6X#bX?P4r0nmU!4bF~sm*%a{s?S+JAnErT@`Tmn<foingO(x*+6N7uef@x+^O_A{l;F>S}$U%cKZg>^Y$>Vq1rGcTwj*eEP;GU3TdzF+$Fv{GH{un2kC@iLw`2gV4vF$yX9`L8;k{n&ujda@0o8&E%qZ!dhguY<8^HG_YKw>fmAb@2XhQs5n@Eo*IO~A8?cfd&1TMH2Bs)JlIuZ`&G01qA+9s-3nr+jyA3;$LLY>SR}S~kq0%3uJftt1!nCD&gfY}ZH|QR+v!uo)uIH5WcThn^n_?-k(<Ss+RC7cS$2Is+Op;CEp^)+P~%ZQ1t!b3h04S3|ZVs994FtNAdJ4#ks{WkC`N_J$LnC8-7RjC_azvW6Qev^<h~S_3-nA|LZo&_7)k;!;7G6MT)M2q&IteLGCSZtM$|eGnJxJ`tHUfaJ<a23GxNj~>q;GJ_RrFFE_dyGKotPtVxRgr?<D?j*dK-;aV;q|f2H9Xe1a1WHJi?^qkCdunAuj;~nrx#n`!Vcd7PT=J7CLOz*T?y42}Eb0|>%CBWwdyK^(9Y26k$>xgCD-ybV6DEkweJM}&Nn^!mrF(B<)3CPUc;VV);aEFV-~$<yj<b-?OEJq^D3=Hetx!=Gl#jCBxAxu!t;&vxXb}`z#!cFP_q-7Yz5+vZ%V0~ILU$2Qs%-hZtN|s6HSJ53u%jdnlK`1M?J!RggfgOkcKJi7PMlzQN3Wz*9kSxcxFqXH>pV`b$zUouVco4?*v_Q~x7-!rWUBJf-OOP7!ZJPuL*;GzTcqfuV^dNx>GvzuQ%Qen9jNGKJU`92I<7?@VtV|9(6xVCU}O}zoFWA}k)&&g6<8exvcEFw>!j(9<78`c63zr6{04kA=IkRt%k@a>_*X$z^&fjkbu5Rls8^W_W4AHDLFpJr#pfs9pL)S!q$@}P_8sv32=hOe6+HDDAip?AO2fNmCfnvgjJ9MOL|h8LbQ0+<88M&Hv!3Eua5kf?pX>hA^#9q#eBmVEnd=5FxrV`PcZ<a^tH!;AicqYI3zVfp!w22?aqBQa<U~_i(91}fJxOE^v9OMa<n4opBQqcg(@ps%_#QY?4V<j77NACRHiU|dMK$M>aqvdHCk!+A?&)t=bI%ZK{`OoqGV!xh%^sk3JofnMFw4q1Mq*VJArm>(O%AOop`-OtG9ep+#8XtY|2ZXKsFyCefH0Kxzm!47Ha$?3^@=IeCfsyY(L9xv^)ewJdoM(c2adJufHDP!n9Ta10zJNNv>!N~8kT5v1^tVmUZK-LNbFAp;OSz0qnODIIAYr++CZoowo+&c{CP@gfs&YO|5Rl#han7UI++F4)3QCiHb6r^mU7U}wC2e4iKZA>x4OUM>1>`qI$g9Nq}uxIe$eJinq~1X9bG;`YO_kiDRrrOCSry#F-QL#s|v{;%J9;eQ|jkFgH4)uyCCNUo~x4jc<gs&Equ*XY9)~UT!&Z9_bO}UQaB5plDh1w=b15ovvT#<^dQc+<~vrs5s|AQp5(zQel^2U5%s>Cccjz8Aj8(buUHGN0z*5<c_!Bry49%~wd38m54^Y!AsM+5F+ogH?oGk=;u?*J(|;%RaX~<W<q+g@r(hcPD)e-w3&QrU!5F#e`dr!|H1q|+Bmjq}Ij?VE@pu{HD_!cIv`pjyHwjf&y8!={M2mlYOD2y|*xmhi!niy|glWFxPvcTL)g)6xQ0t7aatHjoRnsjkh9-gnFnMy|qM)SQKF=_f-#FlEG(&yZTuvoc<xwVSR3DYJAkY_|?eYRUNIWD&C<)*y@XD|u;4~nw(_1F=MC^SM+Mdw2nG2=Zced{x6Ji$Xyc$z6Ds5@UAYS$!jg7;`<LpDbZ)=>QcY_|RPlGR?!U_#>!gzlKTvJqmTQb<PKa7$rEf>*$(mH6ZEZjei>Q3_d#h5=*D^^TL8T|LKB1qB{1hPeHHM>+E86euqL0lH02Nd3LZBd2mIc26wAj|7oM>Mn0&%J<G9$z;ESAf-YKU43O-DgZWOuC1W#RS83mJ{5dbk!W77IbuB)^ir2^qn7iRmqZvcRlV}>k7hzJl8uah7>8j+tsS*;I5F4^sU>5B56#w^OHfplOI7WV&(ySj5{C|CA<b_@|5XBUG_P42l5Dx*fF?9#$Agt>BLq-q-+zy3awgD2M4jeC&Je1yj&<*ucbXlS=W+C(hbWLg~Qdj_A#}6#TPP|IjW4wPp=fL&T@&wmt_|DrB>OsTaY2Eu~WWkL_M4|MsWBt|C5S*ZNsvdSI-?Q@`Mio83QKyOVKkND5V2*mr(rwM5th`NAo?gI!tV2@oHBY4&bo_u+JRmLfGP#kwA>VL`@scSMUr#{s9`gpz|wNJzjT(rgOOdjVGKca3r_o0(yaFK}j80szHdhp$h*!kRapL2quZ~-OXWV?ZK<HM`$-FB@J^vJpXEdcp+zac=cJf;b5e!^m31!QY*dKRg%1MOnCJADabEe3a-TG(XE#Y_0(PgxdF*g@Z8_<F(W4ryr-}O5wqXGrr<zp$jgG`;7-yjL&IyP?9LW>R#>mXjd3V^(9IhS`7xwl`lOz;Ie2<zurE#r89;If6A&<Xmw<+N(io4}rgQc1*yMfHX5J({Yuxz<9DIE1Y@`vN7V-vP93(I)Y?8AHkKM3+kWj`(<P;V-^S@EO#iu*Ofu~wx%u{EW2_i3|ZgqH&##)w53cZ>|@4(G1zi!BXwcCIMN=V8hqP)+5PCK$;u8sbddVF2SvnWTI!dEJR9Ms~(R#?139jJ?uwmGb7d?#q{d)!<wflv2tUJPCm$Omxd8V_;8a%nfnW7E`8Viwor>2*3<r}f)i_~h%@PDt#2(Kyc2`xyR)i!?6AE2ry%G?ot_@k5IpubS32=deTwZ|3E?Y=qsw<t=?@K8dGEv*GREW_ps}0+vXZ5jKG~B%YQ>CfaPtw+&Cb;&Z$ZkGbt@%4K-CUP)an>D5dX%#c&9Wdu`YpL}6fH3OWfbsQjg@5|hZi@DE5He2|7y>y{uOt_Lcv7G7tyd#~FK_~i%OKysYNPz;7(2bL)wzz~i42#r*i)0mlJ*!k#I<?y{YP%Dipt#M*8W~-w^#MOM=293jE=l@TyNnC-`Io)JF5+!QryLy0OiYn2r#L#JaKL?w_sy6hsA+b|h%>jnb<Z3XAjrvht+I|GN=c0R!GtQ%uC6&9g#KZ-+4kLV%1fYiuZ=*_wwQVlw`#0UsEq0U{1E|MXZL<UxdWSZSFP}|5n8v9FbQAXsx6bl5M6Gmk7^GVY%4!l%TEsB3lSxQZ3%}nDhtTGVYOEwK99b})So~v;3s$PwqSTlbWU@o<+_Qx#Z5U96!xkzNlRC2eHu0&=59Pv+f~HR7e9|~_A<Yf-d}vX+9HcrkQ|C~?za!zQhn>6<EfoZoEi>I9F2TSFJ7`UwlsH1`^I}q7utihUu$WxuO+&5%AQ2fL>O3w7Jhy(2VtMy01Bo{i7r&*VJ(I!dD1p`!*qt%)M%v^ONirKvq-lbxQr_W8gSE0R4ksAofcQ4GUFbRre<v5>l2=og@;zgy*Ai;u)-q5-*+i_(_2_Cs3*mZqQbGdT)TzqR^)O3siEbukaWkp(MZ1oz&#UDwgWaNwV@WKHR2<7N2c0mG!~aBAF{hrH6Lnc49z4Kw*R6wox8RoyBM&ri5CAg8;sJk@|<^f&G#Cv0%v2^76G5y6cg^~kPLd0YUbw@mt|y^Dsb{(Jray;HR#0fd{y&`sx;K@#nMDJZT+<o3pbc8C|NBp=&36>1n)AQ{gc4ORBjhCG1!O&4HJ@^E6$6Zi9Jet9vuqr)39;9)Oy(;s)j_uG`iZUQp!5ZyP9K;EW3M!%z!pGvNB!2pSF|OovJm@v6Ly8Vi1r(FX(;ceA}ZL(kdW;HWn|bz@mD=a)EagdRM;yjlJp>`O!^$+Q%r#UR<@`keGX%Lm^P<og|2vxa6&oP`hlRVp4e^_1{8#MGd%<SENnF&(p)jMXqo@weuWY8s2i!%dy3l)*D@(Jm`y^lkDP*e{COo(De!^2S|lE(h?cX=T=}CA?p9|fl%f1%kyUv34C$A@|4`<PJ>P_W7yJ&SgAK#ny#?|V7aJyQJ|owkI`@d*EkVmSKR>Dx@oPzpp{?gk%pHXN-p&zH!-3g0esJu&xH)Jgp?6^Jy1jbsBjlE1Q;1K!H&Ju+uKg65O;=@QFY*ev|VbA)sRpSn-s*%(**y2WwL3MjR2K3P-zfNd;JxY)jSk>Ey;agV@7jeROF}TERS*mms`}HoSy(J>j~biIEbmcMTRGI?=z$|Q69tOq%xcEIjL)JmPOFX*+K(#k(tgT+4FD??KTf&i(=rR9$^&GPRl%c&{xAviGH-e)gZWjpe(prhDSLPwDQ~7uw@K4<T@5tL!X!(Gw1Sc`#Q8*^7m#(yrr&#*j!H@zk{?@ohz*)TrQEx<xXJ{d2a))L`Hft_L*Vm3c}O1G)-Iow0kqxyu7qQWs{hig;(Tp9EJtH`hQJT{eQbFJFZ$?Ais!QOJIu9G(j=U`nH;eP&k;_m?`!4^)2oO@8Rb!R?T!knVFwZk6Gknh;ymO34V(hO~{>0)K-pxf4>GBsDU<??gMll1U}ZY$!(>yAD&6QDi@-)dJJ^FH0EZRsDo<qlpSHQU3+v6xY;kqCfnE{KL<A&&Y3~_tOrV=p+5|b)itzmu>s*@3QhF6sCasvq1<W>?QM-B3TQ|!7IdMhkMO>HGf?JCL3X$(bSw{n!hoEtd;=TIBw<tB-y7itXh9ReRD6iKrkcS4vCLL>dU%kTY>cIR<0LWcF{HS`f{xtp1nSyka+3$nTo**H(Lg<1P~2-FTP9u|d4<gfom0e{6ZsxD9_ydR(7hlmNq*Exzu@qC&dl5i*FLG%;(u=up)B@AgEeC9nebJMFinxFWoFr<eY>_u^OlHA3u_02Kz${o_&gUtcl^SCvb#yG{N~kH?ZZ12lU<60uqUg=r$^gu->f-n8@hwnF_aPsqQmG<m~@X8C(da5oEhgoxJ9s!VQZOXpd53GZo0~pQbNJYj>IYTof>8=#ayzjIf}&qq1P|-(5TR5Klua%bsNcE3!(UXn`sAIo+kEimF}WDW2~$JCo`LcmR~c!#?Eb?w@NQE%{w4f9u4x!&=OQ`wep~YA6&3<9E1O|9;9JN@bUQNF+PUZiKru-;~1V!NrT<wStIF6fZxV0`R73A_mH0>U}=rgS&_)JTpbfV+6Af)sY>;IdU<A6j_Bain%@$FcKus6vDHxonFgSfS#Kqz;M=`89G1W<RS`)egb0Yr=6~9E7%;NM)FMt0VR<R_y+v&2?Ag&H#W9%UBJe>9{4;k}^pWY`P8a=_U$@;#_#$|_2onxf`SJ+K)mDt_-hia03OO|9O|avhUXe%^+cUPG-1p)%1)T2x>?(2`s_t@$R8`!gO*73-iT+2Z2vc4*Qa>OeU3+yg>7he!jgESvJ2Y=(E>CpKLeVD}<0;f(ywo<Przn$E7Ps`6B%&Oox&7{O$EP2&kUewol;8ttM!2;-5J_;`Jq;W4L_zn8WBKaj1NUfN1|{9X)fFwb;Co<^nkSV>N_u!nz>?ze|JY>kCzESq4_opnMhnHhnV;gRuYzdnfF!WNa}#9xPD`eVHQ0qkU+`)kpb7*8MM)BV|7O3uI^Y+6WWm)~+3t1;MsVIi?OY%7;A|zaw|y&neo=|OFtcK&OHyZA_e>_%B;Yz;OtPQSR#Y@f>3#_Exr)-3X*zo$?gNj%q3CztAGrzTJmqLF0v(p`EbPNmIUP6UL+K!Q53WP>@F3ePSCx5E#go5tI*Ndg070W1AQ1n~A*RkQ5F&)n&LHI^vq}p;eu68as2THH9fymDLXAkH$k$9lfrRSN6yGDC!s9c~LDlLYKv?ju;{2J+Y8?wmYi(Q{lRe1fVT~vVjt|;(8<$hCQMn>2=C8_K85St75-Dx#D)w+-7PVLWbGk4!vHJ_Pz(Vx}n*F#e{Ls{t$^^IIXQj$ss7`w30U_koQ4v8Vqq6)agAopW@COLqwn(-a&7fkRQ_zm-rTE4(<yyDj9TVM+`h1tp7YBdQQINW6W9EEy{1OZgK~SMig}Xs$gu({7$ZrlHFvx2uSBlVDP-j1C_cFL@2srZF2|{hpFD3ZRxQlWZUK2N_Q=dI-A4{X>s*!wD)u{@@4aqtT5r65)R-`7yb&;rw&MZuT)eYN+QJ-pjrm@axrNt0Lug768VlkT;d+g3;W}4+Sa?kWn^r$?c8BE;5R3|}E2B=-RI9A&DV%@Q2AYW{jCECD-+XDYPp-vLLjz-h~^~kJ`9EjQRKmcY>S>;%(-kQ33bRCLpBu^5E&)l~XFt_`uGUs>)zy^yJ!#l$K^l4f_@IBHi%+_>ZQ0DC0mVMSl<Wm{^f-(vqHf>=6KA~cP<BMK0?_J;8;3A_NbI^W(Io0+dV(RjqxxQFOnwvORe#I?p<^@YTU0@!p38bJ`XdruBCgj@`K66(Bp{U`oNI@ePOp!klqnPjpSrIc5%2M3dDFv@NS~raIF|$EH%9vzmVo=p;l(!;LgO#rbhlT#nJf8^TjR*TGmDq}~^XvJbl!P?lSR+x!N@qzhqY#xab-)lO>;A(VGrJdWoQDzWHeW7lo`@4C<*#R<Bl(zS_Yd&MG4Y30vyQr_|AqF<4pk>%nBm|$#I^9tnA9;a{<kRP|Aap^-$q|C9Bg>p=B}0F+%CAtti&DX<$_xyqHNtpUGxHUHRKClh>szTPSk*vp>Dd_Rva#Xv|-gd61dX1WCs#^vldk?h{cy1!$>G|!m^E8xKLCgsO|k!%G?DFX1V%S6b|dv7|fMTt`cpxW@8?kn74JzQ4{yq13cn|IakS({qClb(`?JjRh-pdXD<(+De&9J7&@v>WgV8QT;u4Fgl^{CSz~l9fi*NOh8|Y(G*2RT*{Br9A+#<(Un}oVU68YPsd^-4Wj=dXcn75Y*1}34(6-T&qvAn6HgYOOR?i3BNnv><0dSCIBKA&5P2p2`OLeN5=G``>DH-Enjkn35Ai?5Yj)!f?3-HE6nVPLgy2UNkLrpr5E2`OS#_-_!xWO>Oh~|N<E=3Lll5%BQvmk4D9y3^{(vWI)Sw`udebWhG&Dc9<hQk)C<^pP2-_G8iW0hz2ztuE{)!Of5&P&w9Zi7FOyLwP3jGU6n$&5U!3A(E(S<%w=1~EfX#86?f9<+e(6ePmj1dRap-*89i^{@XFjUCqJ8s2cwszSi|sBTg+e^X;QQCM`8`UN4Q5}lBMY<ea-X@y&yW1UsxYa!+c{O&LLV^QO#|D^Nhw9|Ff_t|V@-&6a~rQgVq<?8J%r^kUj)5Y|TyGgZ$sLhDlGQT6kWU7P7=f;06LOn4ELW_>LMiPJUw+swx{m%o4m7@|SoJo5*38OTjWTnqa(lXf_nu(dic+xrH>iBagM)pbrzdnfkJ|Htdp6~zM5Ow*i+Y)Y!#@ZTcaf2)GVLbig)Eukf606;h>xPAW-EBqd4lfuHG_Lvhrh^s}X=(r}bx)wbJsLZo!TFgBLL)7;^j{V9_`3<D5SN#A^S%ZKwJqZoaS66!>7usI`}DQo5K-3Wzij_GGF-m=JjdW9^($Y7k**4h2!7C+uEu4N1Y3Qm;@q+SIjYN9kxg@8+hS-o7r_mM*>%kHG>M~8PLHHcwJHOWOIF_W>cO&`=S2sz68)i3m>t}ugOx1O0$mH_2_1;e-c&<iH87gWdn|2jDz$C`q9jnpVP7H&9&qQM;v(e(in{A-t<6@w1m|rt*1tpRHPULCLaZho3W#%?EO5hL++D0M?$af_j=l*c!Ew$>0+Hf2mE*@-pfG7X#|EB*C{beK7HzL;Om&lI=ou&a8J3mnHwwuEHOz$g@W81fu=wgN+dibv8Oce!QU#F}R1kKMODLE;nS_h1imMu`9y(|M^mWOAQ;zAt<_Jm)DwlFk4&C%P+vDw`I}}Si3n=V^1(uU;t7+^A(c`<II|;6M3dArn;N9LIW<6Z7^9<i@D|Y`FFQ_4E*{$zpv()BK8yP5<CU~X#^Ssc=3_jmeHdjI(5wJePy`=aSuFRcn$g66I%&uTx|E$bmn{|5_8Ff_j6Z|DzeHx245OPh6uO;hkXab>PJJw^XBlSkRmXrO}0j#D0D$X<3^lukpI_1g=;nLJ2q5TxWb*Qx5dPk7n2#)SOA5t#tbS(PQO4=<7EdZ}6ha<td$S}kjWhT1m@y!uK%F_*u>LpvlQa2OT>0=xtZY|H3hk?0jueh)d^&bHU9-*YqM!MQ7ol;l@8fHI-(o4&2GhYuet<kMMC}(g@Ga`jby<--o_HI|wXsB}}aK`**ZAqq50b)>b3P?W-Zwbbt=%J0P_h$cRCCN~e7FkG}9NsI)^TSz3%a$i8yg%m~XZ|A1_yl4K(1PD>Fnd+`=T8a_<G$LF>Z|XWkN&5v8(mSPv{P9tg1oiy-r7=exs*<RGjNb4uWhfuYPMwqh0^2Ks}+*qaVe(~8<$+?g7)>nAQnGpI5zgL6^7BPPBrJb*v`@OR&))b>N5aOWpTpcj|YssjjFFcY-ROWk|rpzx;8LUk{)3+Cv27?`)v=)nKS=VcyPe=(W;btXt&Se^4Er`jrI1HC?GE!Ao>u%1~vLrfR=(haQ@lgIO=so_p*pN0CPn_iO8!Spmgds$2@Ixki(liJ+jMC{{WORNK@h`dJLVTNHD%hf0CZKK4dTbNPuS9+4A!Sp6CFHb;`rSDU`_0hIJ{otIzzB_*nG2t1=;-G8SlRXj!tN-EcF46vDI0UVGZw=6+NZ?@7N&w(5$cPBV8yI-<A6E<9XL6t2>eVtK{vY27oF?v}_fMePnK3GeWO3!@YYb+n->qO4RWC<9mF25a^vxMHL}Bk4brwnqsXg)0bqZ-2Tsh6X9d^XYTsZcT8Z4_;I}&7D!zJ7dl&>DFd;@}g%8u_GrRFLUy)#pQ(^bo2h-KknJ426PP8ChbY4Po6veGC+A?Enbm2D5o24Nklm|%>YU|lHfDywlwIo%>e~20ff#;h21W;?6S^U2k*qV@l&{4+Sf2OIl?3bfQi<5Dpd&NBS2y>20;RUxzjh}CZj^eb~2nk{`4aY!0bX=7I$9{^><xcMA?<GFJw6o`}wS?$z(QnWQhH=d#$Zk2#?`S_VCo2wV25%ydCNz0~b-4BEwMx-aL*|y<_x3UduOM{7oB$hrNIR4@s%l1wm2C>Uef>Rdi6~0R(P$d(EvISk95erpnW1Op>(5at=Qb{W2t2G|NR|Kn9I1vh0ZZZv&u0mu&^ZA$&AVWv7ge7I{lE5dX}3aaRj`(~;|vso8Vpdd=OAnvb94bNFb{0_VpW{G1o%b4ie~4K*VH=IipK78wp!kS<uIH6tj6KpjxhAzK8=655t<!uT|R^VcMR;Y@qCBT4i!igF!18VVm_`e{(xnP-E_0<AZmg;iy-aM<|YC!)xsdP0Zkg=mmn42F7-%F*70w<wh-6#+Gv&rQ<;R45oiBhbf%0AXSo^0$MK17;9OlAe%~qU1wT$A$2a84I5<m8k%o%_HtkAV3KD1;s7$XvB$|+68?Jdf>;~z{m|f8XS(qlO{Ea;c(RGtwb3s4&eisIqg_<QQ}0Y04bDKSM-<MQe0CMbwt(wCGvw)oGqYMlt8b>rpPx2U(#^J;x$qM0E`!RP!Jz0Y<&_?p|;uQ!G)PWt-LrRVf)g@xr^2;gxI+;t{Q!-hSwB;7w{!!DHK9S@j-<*oHFk?a%ak077%+D;8Tn8c9Z)3fsD@*kt$*cm?!-UiOF|y^^&UU19@Z-h%pI=MYSGB^=a8-6YBgX2Ad_@8-|RVMa0Dn9uljZrNpH_t39RpjHJT47&udss;Gb=G&zVMgGu;+P5jnu$vEK_JVJ>)*?wvzhmTb?FcRyEtacC<DGuGSK?jlhNvVL92769o&N3SVUCp@K4PRA1`>uUWzvG}lcMWy$-l}sg?2Zw&GI%?rj~oY{cz=q6cF!BGZH72o*=Iz6wqV6_bfvUHo>|~=#xhL8TV>jyf0`Sojn5}GtudPrwLT>59ip;XRfuN-2jrZI<PT(Doct+&J-Dbst-7diMJZ+AJV4o9NteoUv(N5Gj{<Aby}MzGU1m?kI;G1q1Q+3w6o49B;r&yYf{sp?Px%Sy^FRieqlK{%(kD@2e6%OJ#wW!1M${n7Y<w7ud2^uCxJ$hdqnMg4fJfdBulf9n*HCF974BqgO%OE_Tt5dV(UNkzN~|BjW*QHlaR?Ecf$^Bc_%YtXDj<LY*$1unqzDt1Q8wsor(bt;$gcfa0w8N~9NEPCh5V*870x(Xg%Bd~TS4~XUih<j`gDAycwVH+h_drAbG@(Q@PPzy^B_lpdiNzCu5-G$pRFCs_&SN;z$uo0GUrfsqli+=sdyC>93<*}djaiU*l23Q9%~tBZgU&r{<M`5t~QPk+7V*!j&pwOku}_Ob`|~XWilkANXoq`o|19^dDcaQqGA%rMpLpoFXKzkug`J1&V+}oxP1GG##TcizS8X3K0NSfD#`x2*`kuI*q7<B)|(zJOdt|xym{fe8;HXC{D?$(-07@7Op+8|cLYjpUA7@+=Hmr{sFh~+He=-us>Gxm=<@WApc(5E1B{#<v*hg_mOmq--{Ilar$$kYu|2c|eekjg+mS))Mi11N>(>?fx*~<Bt*d0%2VE~dCYQ*mP*hG8NY!VQ0C#uaSMP9@77Xx-nci+{S#Xb-Fc6})Mw^YL!aW(plR2?66#{De9>LoPTor)@Q2$GM3Pc{RHd~4)y!x(2L;Rp_NB~hb(Hvjl#Kr6ls|2JO!JR~)F5)7th*G&{Yx<NOUU_L)lt&`wK7ZU8KqFV~tH=kow*O2&IsE;W&7oo!;|M>!do1F7ppPxf3j40DB(jhW0Q_c^iSY?7mDsSWPr%`Xsra$~MEGUlK;oahb4bE*W=h}S*<{Ws^H?6vSnToJO@u{7hIWnzS);m)^^!K5>P1E-*3k^>OSBJg*my1Q;(sxQSWN8RVdL`$!VZIuY6+>Vzc2RA%YukGZ9K$bW`E=)|M#C2q^g@XaQ+6Dw+po+%Bij+#PceNzy*MSD?KX!!{#b3e8~9Y=)12t>@{(>x8lYh6P=I0?@!n>)*+}UG#Nc+GN&@uEOZcN=TLwg1jq<sfZNr@C;Kg@Q*%|GpgL5KwV1pX4UkS>G$JOiQE6wLFs3~uw+g%`G`0%y(()HdwBT8<w~jDd0cbvoR;dcEEdy-(0w9X%y73?Q$KR})^hoq^#nzt>R#HKsHMjD?Y9#WBMG_nRK7@qGr4Jw-ZJ(SZNH?6W;7_Y%#aN3~#}MxyO?(dZO_T`Z@Ihx-+i@xWrNUByLzC?jb~M1WyHpoA)G3)@F421dhBVd&dTxP}C->W`7yWi_*Mm?ejvZ3;0PQx;yaBcVeSIt%w)f1$T)Z~L@(%MGQ%=?L$0s+hK2R#0<HU%c-NxkC75SDh1-^Wh|F>t*x14|W{l^If3xtfg&N|KK_HxCJv#wJAJ`&Cf{Y5-N0LJ8>n>Q++HsjcUi>sVWC=LyZCR(cy>CBUWHupg)jE?tIxYzi>IOPg0GKQ~#6+<9U1Le3W^Q?K9zNl>E(Du&sTVW=$`5aY8DqQEC8V4wldd7t?6>6)BQ6TC}T4m65z0r*LrI*#?_EmpAZl4b|5SHIGwbi|j4(PK{IUwuyCXEeLo<>wGoiWvojAJ`fyX`sp9N7%(AG}S2T(MQWU1Olcz({;SR@to@Ieo)V_OOA~UluOW^8N}F8dKwFT}(>H&)^BMb$js%6gj$=Xw4R_PwOwv=!aU-s6ALZO;d;|z67rpkUeesl;zRoL(WGYmIQ!!yHRd%XoX%e1Q>0Bb54ZzNRZI(BcZX-=-@g;TBPX+QO5>Oj(y%wVBBIKfc=l!8L~LOJmqN52j{zy&3pC&K(u%_<{i^i>8W!U@({p(b(jfGpL)33KVJW(Z7~WdwBH3v2qW;2+`9W4YFzn)(V<uz$yMX@rDJ6j6Yrt&P~$|hH<$FtJK|f|0X75Nz@hM|9t6MjE|JhI6H|axA7X<w1~WK}Z(F}b`l#|B_I-t5)?GmRZ^4B!i=chcJn_>Y1SfOR&l)MRcD$+e=<>%u8Ig+(N6@$vUe#^ToC0!`Bsr!L$E=3F$>h2Uy*_*poJ_!qB^_2UXfwQ#E+Au!9tJA7<q+U*x#rU^zsqe@x%u%XSt5}9{;nJ(YBGvA_T_Zyszg>~rgSW{^ngd(rAmXh1?qh1lFI<SaV(3eMP1QI?)F<gzOSF*dXFfoX2@$2bTniQdonQnQAyPg%t0O$>%L3CI^I@^y@%PXT*3Lo!fO6+HeN1tPyc~N!mOi!msJnd#a>l4Tg~8PieM-Fjl0BR1*2pxU}~ayCr9+5KDw~}%?PR5Qjx!kG|{c*NielD#st!on`Q65{{a--;@!6JR?r8f2=B8QqnD+ung%4DXB35>*gQR~@*)}8ZHel<C;;=<f^_77<>OGhm)vO~-LAsAJPdt4mW$k$y?-sm{Rg5#S4pEx1K3+P5ZM9{6rTGoCc7!9Uz=f%7d8D(CYulxXxlm+&H<;c=h#WU+4p%mVdO9(q^-(~&r^7BOFL2K0U8JXj7nGHPze+Qp?83)DCAYGmYS6fx)LSdfsn0My##o4=PvxIM9}KQR1_7laGAv-YbdNfT^?5$H-f0s)<n}3Cf16Ng$LLOL`T_uL!48{O59B3_mA*WdJtDOY|c=+b!~JAF4Uk=;ckRh=x{afRu4a;U4s<sQdxtbhH7wBvkytO9^C|_Dom`O!2d`CzTCX(7tmrZQ*(G1W2u7<-InPuo51YV7didwG+A}yq*eGzsGd2X;a&h0hoFLA?KQ;wg`C0eMz=xYv@RJ-yVkq3YMk|I@bUU>C>+e%yRwxaCi3~Z&UwKT6%ZAt-OnEV<|RbI4arT?X|aW)2$!^8Z+@4}*7O9Kz-$rq*IFam*#NKsT1B{LHt<Nb0!rK||7duL{x1dCo=hIF{#}z7A06?=dv_B#B4-uvDN`9D{L4zf?7j%>p&8|PUHIofvU;Zw{QUeUGL0?r(9y<$x5?2dpbX>d){-N>bl-V)>u0YUjxA}(k%(g93GH<ieKfU9fwmi(+_49<tDAF#{0l;d%v)*y5mEpbn-cMluxV75wVWkDI1K{!!Lx*)WV>OkUT`2(=5R@1o?fIM%n5P2VgS#ipez>NbzfohO&Lxnh=HRVu2$1nQHLR4L(2s5!p1gsT$l;Iw@F?adZX~XSE;#LIVRm)DTGVX+*NKkd;dVeGnhi47_w*w8jh78IaSIps<y-#S8b{Qo#hGgj~Jl+jtCIpD2~<>&<3i_iSlL|i`K1l@Cd;(h_)$=Gq}RKbY|NAv4utQ4i3lDMYUuu3wN+ku|+3|S(e5<sO(*r_ht)y1kf|M1E)Cg|M<ATdt`(5n!sp?3fx8`Vg_mB2^MpzBG;;^s?D`2gTQwbs!?(Fl85^xFwAY<{m9}dB0Q~1ez5>tsF!R_a~$Q22M8^pns^j&x-(q$;p!fAC5f#?+mhh1#`LE4@abIXZzV!f@5sfoJBoBE)J*ElnQ*S(a|fK|BlD6fErYG4^$`Yfl#4ql=XQE^HphW9QKz2)Y~K1#<NQSAr)Q;;pJ4Xbb^0jXU{kkK=Ue=n=Wf&NtSC(|mHgv1NwMcO98FC66AuFeroC?~7b*D~c(g|Sr`r;kF~UjO6%1O>Zd?MRmhwu<wz8<Aql_UN#3DvenxCc9T$ZZniT|y4^d{cGF__mlQ?h3WiVmD(bTW=nn;B;ps)I@XvdrkvDpeqec3wE_dl~Rsy8Lfj(?)aiUFa!}I~NpXzw(9BYS;we)7eXYwq?jhtcv&IpYCI|KcY`c7ow@Y>1C;SY;_M9pwF*>3^jjUcie%ZaR4Iyg8`;ij7~Ugh7oXPxTfi;5w=M&N{1J-2iDdtO~^?ySwvw}d1jvB5yJvxM0nO5tFQGICx43Ie+~8aGd?c~jR6WRkh`xXa;mMee)-<775BpD??_nE)^RTRK24|}vfMN{Iw>H>cq~yv#nS>1bIfheHE!>f1MJVFRX!Wy5eut$2|(Yyobm^XS1g*9)=GsLv+v@-TyVtHj!a!JNV-=b`+Vp1z<^+nuZi^O)((`(Mgx9rClsrh<$F~si5MRI$--AzYw?P;<d^c5ad{^FMC#TUT+TF#pIAKmj*pQ1(uQjb8)YehHQ+ZUT`wyaPDP^SM&lE}z-Rp;9}(Bmg%N^k+^@so{q?gg&OM4Z&{6-b*!3?jZ)oW@Z5HJ0{~Ui!dA<!0<>nkse~uP$VPVh&q^cUhupHtq%y<&3*y~l^Cv*;KKch#a7N<UwTwWKVT)zQwAG?eq^ZOCv$QWJzJ|TcI;{^NE?Oi>AHbH_W$EClI5V4yO>5c6G+UYK3;l6tvR8VCxG1%0*=sTK%L}o4eP8MQo*+8Kx*Qsv%OF?D|G2ZMlIJD3e@LN+X#RPA}(?iVBRCk_u2vxpAwtwU+Kpm}WF0amioMNqrVL|#HmxR@BRk{?^aeJ$C3C71(iy?Lx2}f8ZB{&O+o$IhIv>M$CXN_EXhYbwV2xIK;o=4CUTTRaa)Y|-`2A}5KLW1*v>m2V?nLDKN&VO2fWnPykMT$Sq8x)V>o@5mnySu9Rk4Hk91C>xvDAIvLe55yfSISc{lYB`q`=;M!DgEjkGl7{loHfdPC5waFG6wACmqIKCT^I8bes^nBOcZ*dVBl`O>sHYu3J{pTo#)?Z;IK=vePjF?tB*_%Qq>QwC7dCZ52DhaQW)R{55Xu*s8oS6H)X2TH7pg6_P#_Yz|a#@i;-K91oiXe+;M+n9qVhf$c^gAS_G|Clq1*KlvVK<tX97@KC~DoqW1Zurpz!hAPA%rW!OHDZv~=t!=)GIaOv^$1n1yfw0;&{x9H>OwT2oq!@qm6!o&QNILav1Mt`VWr4dv`mZOnYvFn+v$($=r1Tvw?tEK4%8yj<C@4=w4h6|CrDFBwZl?QeqvB@<V<{{^?)~+~&V^DOgB{*OXTA#wW<UeKox<F=3AfBd3dbdNR@-k6|0?qHTUGarltkbTq&$$G!wNUUSq`?;p8;4=M0sTbGugkg0vOy?cR!9^71*H_lK^2U8c-Um-D46s>{q3P4S_|R|^<2;kv@JYJCs4IrxCa=&(60!6Oj}CvdZ9VzC;F5!zRLfm1Y7jJQs)~oAZSb(7J9e2m`A|Fi;@9F4*KOe;!t0ueLh|^{mFeUN6}tRea69l9>RKdOLx}4Oh~#Xy~{4Jaz64}oGGLNwVYVBhbQ}gED_1)Ppb8Fd&<ZaYrUHi4F(JCNV&2Cg(PU&^_FpyQ_O;bW>^$HVDYA>8a!+7u}5K!(n&nn180ReJZ`>$uRFc7{=LxLlG@>LV!7<24PNsTyc-96*zUNwyPXBOcPtVu+wua!!v@!rwc3njOR4ZM7Ket?z9<vj7i;(>XO=PqA&G~goo+ZRw75`StvcXTPYiPMZ@3cd0&Chj-g;Fi3|`S)G^x{B?rUGyXIo_uYR&B)EoDt^)Cvc$WRQdPqU#FQnE{Xz4w#B%RWk^?e5`hGXkNWqh3?(r-RR6zv*p}mKU!C@iQ!X2SHI>uSLFr^t-LX|UKKq$0IeQZU0tSj5@sRm)y4Q#zX-;c=%EJ)MQb7GLVG}M)v75!9}(D&@OuU4D){X-s|Gzm%ghOWZ6QR1po?GwOu2|S!RZ&fMGtoqt=vljo&d&Ec7;xFXjEpbPtfA0Yr0R4k^qdPc1)Z}9c&c@tLNegi$+|du+BV|CN*dg2>PkDmO7cTMLe4Kk}moNx(tMqNI(!p#GRqL<ViF~T?S6VF&ocEJx6XPsuLzr)do6DzmPx2r1?8c+W$iuT*vg7CnBL<v7@TdBlU*RRrjZXob?T1sR1G$`+RQD2-?p-pxb7HhQ1OeeKwuKLzKCV4k6HsiZ(I6;zo1Bm+Gi{W2f%a4l<=%T)e-f#17!T&ef8c{dLApRcRa36s7n!1cdi$VRBjmgTPkxKFXtfMH3ZA=BqB>fb;=xojSR7E^ZrD>}Ljffn$J!&k&pG;bTo0e}8DB6|r-~+nsf9(X5bu>g>2K_6b3B6abN81^2eZE9G2kng%RoH#p5Ao=#Gm0YymD5d7os8x@2`XM5eneBY)*8In&Eef&}4ujTL^fjb9$9CWm@dLqF4ITF4zdZz5fzA^##{H^!?UI!fE4IbyTuAxeRmJ4rRoxqGRgPoLsCV&}Y&R3ttCiVi=SL##4AVcxY*m3XJ?w+`JVf{W(nEvVh6U0>0|AV>1BC|Y{F}U*g!e1&9*AMVk{oFaEVGh=>EJJJM>bK#!nt}&>zU~;-kb8{tE#bd@BPk<k0g)5cpsOl4I#`sOPl_T$3`a}a>evJ>w>N1NrU~;Y_PbZ@U7jqmVpf9(7GX8Hu9Ih|tWCP;N|UGr%6nm1f_Qrrnu4GhSw;}Rc$T`y%2-?mOKXBH$wmI}-m`J`DZU5nf>|qKq&X$PE-?~!9+cJxEuk?3ttW#u9Glb}+KX4Fn<*iUqrIlhk-yN4N>6Q=J1Gu+N3iV8KBVejq6ptRKI5G~YAjV-!H&$iun5ZY7jdX{`ZOV~0N`r<*FmQmuwY*Mw7blIgTY3>6d6oONeEr>)pJj`;+2mZxY)VV=Gg))UQth3g%4wAZkmOn;Q_pCDKIi27DN5B1ByG#RH8=AbhTW87tJq>+bwz2YEcoUV4P=)+^Z)W3~!kAE?zf#SveM-BW;sksE_%E1CL6JRLpM&!wp{=Sy?0}y$~x+OUuBJRjjah<Hg`8IP|TaZz^(jT3Y@uC=NN-CZ@-yJUL)BP=>Ht_j&QO-7I2ZM9^kr&b##d<cOU({nZUTe0x>gBcS~`f0P*{HW(=5hK`40hgT&=VO~&}Ik{g=e^Ma}tdA!pBsn|dr#~Nnxq*AzsoY=8&@>mw4^1r@<3USY>zA=@Ju`RsR=X@;1W3XGHE=K{FusF>ZE&8<-$zy>Oyh1w?Eh?bbr<rDP1{jtady)_@3hlPK@N#^aene)gJ-jjCvM08l*_aPSjRNpNlZOt<dOkHO#!7xX$Eob)h}oEbb?B>y<<_c7be72fJooy!IxZ7dl4$eK3*vl8U95NdbAZ2x0Skr8Ui5$*yebFPL2*zva6Tsr|@mGZmT1)MO>$k+udeL4+}UrL5Ind0|AVS#Bnf!2)R`d*)RrjgE*Il)l2ulAIkutSe8oK^V`z@nFVx1VLTayPAh*#ap6_EY#}=M=AIj!6^42Y-S7D0TQ^zfl`*e0PZ~fmZmV|U!1tUU#@)Wo&MM>N9(<V$S)YrS9fdY{?)zeGNV={sPavG6dRn&UV~}AwI*L7Zz_<`r98Og6OM(?4ko+q#++>$uB=*IOhU}_^yQ)`2M=M=}n+h!ojsWfg`zgzUowFvd4knm#L$r(c7xG(VkRENXc67AqN3@UB>d9RKCTaXe`v4-WjBc0wuic$A+5H=A$k~288llin5yjtZ;*~4T`!<S-9qyi@V|I^L7od)Z!0&#f1eC}kZs@oe`1%|pB84!4Zlx{+wHmvF9E){@4rU9v)03$F0ATnu+FnLf8Le2a4qE*C!*RoKOX&n?D>z+g!Lb6bMEuy{fptTUcPfw(Lks-{7lnh^h3g?dMjC9$WE>D#*WnEUvb4L%0v_wZEP)3on?n5jkuGSFW#}<&PM?p+IzSGcW@>w$l0@m-4@l|Iu4FXdUb6`tBp<=PB-ZoP0{t6@NA<~kesUkMNU#kyG}*`A<=PM34d%oZm!MZprdVOD2s3@W6jSyM$el6!CE>x#5@XEei3{b3T0oA*Kd~$xEabT$(9yaHl3zJF<EMrxPC*)j>yR>CYv+%`Tw^~I#Q(pI(p3GSunVE2h~+hd=Uf<TfP9SF6uHE>w^r`0(EQw8fzjZ*dtt`lvF!&!Y}1YOg`EieGZ$ULY2;@<?3%k!5t-kIe5Xv8cQYlMRznyGVeZH{_~eIdM~LyypW$%TnDX!eG=*}GTHZN<<2f-lp?K<tDiQvKj65!|0uL!s>RhK!d*y+2<;=EC64Pt=gU}BhHfC``2ipWD(1FqvEjA$OP@D+Qny``Y4Fq}@^4mz-rWP~Xm#E--1Uo3R0c}5m7!0Y8z%&ZdF+A+~eUl{H=goSiOZ_Oo?MxJ71Mj_lK~SKsnT8nlZoR5Hiy*>lMe&I6o45!^6)D(7KX~FKLIEB@Cq>-(!_=M+JW-0k&<c>FfF(6-E$Q`BvhHOwGbb@2zm0`wZ7X6Fcj*^W1J;?mZ5b8`EXAay#Zqapq<Do5pvHG)aF-{n-dIR6R+P9ia^>ngzRcU|*ZRnPZ6Cs4iJy2A!9IlEO=&W12`p&PTE;^34{0qV|3`%M_CR0gxqbR8?g>J&jyux}m1Fk&yR}F>@d!*2K(w{=N7kU<C|-J+ta;Q7f&zVe)qJS{bb|iGacFy^ME-X}9kiAgyzAd|7>%j1nelXjgHkMOaz3;3E+l@o;T>poBv1Y>E@m}%@|y#IFP#HxbE2h8a0H3S{-Lg$0ZT0OYIyU92wLF}3idz)dcwkjEzy>g1137C?s>;@v-DPbIauT#oFqp7Sw|wg*}7P9i2+1)I798$p?<}o^e;amVNHjp98e2go;nleK3rX{u_@#+;lVKJVoc82D{tWZ&K8FcNsy9yar8=T7e>+n3EZeYe+z6FVCsC4b<yQ2xVfy;=bD0QUJ|4d^i2zF-l77&L}EpV(->)y9D|5##fhcHk4QC)-o%|7OTZNNRC!&V!f&<E0y%RR%%a+E7{+r<p-k@y5_zA_pUPm@j|LAUi>J1>&<)pqPGkfKTK5DSTQ{L0S}2d#Q!nH6YMIrN1_T&_wi!tcvsn$p0^fuw+avhyo^-1&cf`d6tz4@Md<xm|9efx$fF#lON}^*lC(B@3K|q^IBA5`Mhy4c6J?sM-zb3G%c`Pcr@88?nH-3cRPl7cCirz!YF|K?cJB1<G@aG+%5=hEq0T}5OmPle{<u{A3rMDP32j@{CDqMnbjC`HS$Etxjf6G?vs2q`LJFRRYNSnFNB>}=()AP;8FRJ=XEzO||>Vh5#+ERtyHJ-LTY~`KvvpcStKGUW=FmuDXohDmLz;S7pODmYDiqE?4ByKOR6QEZ%TGv%mvUwcTsip@6+HETaz=rH9Pl#LiOx-4n0NxKnCTwKov{x(Jz8;z#SfS%<aS#e@+DBTh<o2%=)#>=L0Np-1A_Ll$v|qEsEZbDw{)u97!5r63IC&!LbXBg^MGVkEf^KKL+f94+MsSY7V0*0}JBt=Do$_eW7o4v#$pg?Zc%?&ra_Wi6qDf_}f1YMWWHsO#f}wphv*odmv?}kHomMxQ?t&Wv{W7wZvxCf(B>)r_yIbJoIXk13TVf+rSKjlrpT)g*^Ba6it~D$EN;@lW-q(>uwKjYeJKKYFhjKRl+K;7wB0mrS2DMHH^Rz*$2C{lQ3hDWiA0Y-mAcva90Ec%C<El%(=<PlHX^BkOC=`edW?bR#nNR$t*S0)m88nQaq&b{6z)6se!55?=>pVZvn*%f6lcz%$w*Z1_dBAv3I#RpO1G-p@Db7p>{4ZCyvK!Q?<REPn?E3LbaN7a5deKhA$6@?#D=n{?+xa}J2V<NiPW@vGLbI3p5th<{rm6!pV}5lZ^{b)n=LL$_*QxZ<y2ONf@-ha&+^no8Bfb2NR1Knne5pj}r>o>`pi`@r?KAm<p+n+r^yO<s{n()p(80a)Dj1Jarq}98^H;rfvbv&aOT|WoM2iDR#=vn22v;1u-{Wf|9ik9h7t{noYW8=u2<10yua!)VQR-=ui$89g^z_1X&mmI8TwEUhU^@oA`Ab20F=Gbbwf!>%HGr*GuqPD@u+-vSz>aX6!TCe%3eeh8mci9VtDRX%_acy2rujl!jKOPAEtgV<5o+ce>Cvk)B}?Oi_I~GP<Y9>*(@bZQ{0?3PoWVR*4x1j%3^wVszgc4gB+Y>76EeWs(WtA0f3T7(jjqviG(DrB7*5MAF6P;s9sy_(&EjEGHT+1+-6Vzzli6moc5nmT(P3{=VXpJl{mU(&km;hv#}Z<s48F80?!Y;qZzja;O}_+?c3}NP7(~=Mwy^b3|INli+&8BGO!{Tgz?=dN%J_eb@hBCb21{j+ZP|cIsMb;_bOJA2AU+gml!uPGD5`e_U+pl6^@1(}mcvr_h##(vz$B8qitRjSzecVDVOk#CRjL8Bv&D(85!R6Y=bYAW=c{-_4x<SGhhNb__#hq%8iDZeLL2PN;ny2OG`DP62%jf4{S@~`VsM7QoZf7YU{E3iaU|tN+)@{GkpP-W`5nE>Jct{}UblHIGjAYk;6TG3XqUI0|GMTov+PxaCFW%TBk$396zz0Q*5`#1B-r+RUQV||s$9k!Is%4KX5a8IYoH61YV7)X8$P(=3t=xl{z9Q#Ir2sh+n_nD=sgq+S|S#;6t>VCF*^ODf*98fOTN%#|5EzG9=0-HgoX$O7b8U`d$7;cVTu?c_J}(`LFlpCswrOI8k)lTYsJTRVK5@bH*z64>W29^r4p4Felz{pe_*^qvyprKWg|fvyU-K+XQ0(w%GeO^cTz^Xq3YcCu3eNgi_a#Xm<1n`Kzcg>pM5M)m@3+5UD8Co20|2qy@$HuTZAU@cCXd5+<`gYaqz4^WiZM-OjFl#Bzb`NvO&p1<=pKh_ZA4PL?G}y_dPU)I!W`=umJ>y5%#aKO$X4-U;|%_IMYFfqpQ?DX)c@J4hPPPTnKEE0Hna?KB=%dIkv_!=5QV|QV!bg`@g=CqvQC);3eW}5ZlaD-5T}c<#8hLTzfZNKQz*nlSr0subfcaW1xsj0!CASy4r%nhFZQ4{UuE{knUF@&|ppmf#HOBgisO{5=s+xl5Qj%ji%{$Q_I>1XPNAqk3|p=)P6MYJ04vp=gvflR17#54tO6QFTpHJ`O8Vq4_6%;6XOemelmIiWnZmTq2B+|0}!W(kZ*=9my1gp`V5rT1qgo$5h!PlP}aSm89b~^qxCCat>Ky@z-Iqz6NONorMzc+a4SNhz}|rJlYSyyE@7tljITHpTgeWHT~<N=Q-)K_n!}s|f*)4;<^h#&fdlT@t^RJIbv%NUsT8Jc@<%l{=ypn0sojQEf0#aHbk<A&9Y}SE9GmR1JZq@TpGAJ`-*URAiB>^KU#4O_GQ(zNHjRs?C{`o5J!zl)>gh9BXFseiII%`n8TTjAp0Rp5PpyIHOPA7U$VFPX$7*?1=R&@MwKpaQ2+_K~3S01O_!1qyMJJ6T2^<%VWWqM4s#BPD&zV6e#OWqR@paMm;(=Mi05bj!{>r`i9jKsTb-B1W2r!EDxy@J9CuXUn>8lCUMEgk6u=EAN-j@q(MFVB8&7)?}c*79x0vT6<v}b`%5e>f_Y<r@Rs;mxY-pFWwKXE#bfx{lf8VV6FfCXrwn0&2ozri5CLP8~5J7iUH8HClkiHG>?{<7Ie+ULo;`fv+HuY`c;wg5CIR}T$IjIy?d<S9v8hrtsl)*J;PB!$o_EBFN?aVrW&q*EDuTwm7IwD!o$iX5d<0X5OB#Q%dd2o<r5tLOX_LSRr^&UE#e>B1?(@0n9GE%(U9f`(rW&rKK)&~&w+2D}!i$39Mx+4m>bAzE*vXylJhD;-n;#5IyiQ?A0e1L{j*UG19)P5xg$6C{wvrd2c{YT1?}z1H@S``SZVTR<e(^5GMNgOh2$F8J9Z`E8S38E6gTZR+I5K-0*Sj~PfXK;Sahs~!Vz#4>~pev;Ue%8)e%_s91qul<s5H;?ZiKNmiNcaatEivR;data)Oez+_kx>+%oKp%>u3o~dB2Z1&FK5--XX9osde^_ZLKq(_atyg|WX-A9=BMDBG00cP?cH3MjE@O<uyhhi#E^8PR^6!|iGW>IwoN!D7Vh*W=BV@WQiL953{b7QbI@C_Xbcl|%L}32bT{Y+>Pu^V|s9_dr+BE3f%@(?3VOyE0?FP|A-T&cot|%R6x4wtFHoqTicBm4AbS>*xSz6x1(qu6NlzcKzAgL13;EU?<0=w*cGS3Uu{$8->s2x%K&mE2+uMm=~nX?>-T}wk|8XG{5KCoXupC5~Drhg&`wD0Syft=ot(p9tY=kDLta)@=7cd<kU{Y9llH_ePpX-B}L3?|Y82nxl#1KA4_qU<%Qp3!{x)@LIF%deg2jK&4}?$K+#dKZ~!OR3$3fQ#+}2zvaz(TQLDfn}v)KsRqPxTADN{`9WOc_-NG4mqIIoQc{uozk;Y<|EmUwKZCQZz_w-Q;F1oi!g^P!tX?Cm!I4%1ewd>iKJ1^`^$JrebaHoD(!(H?N$rM9)VZg8%_Oel#QRi55Zl7!uoo6e^8VfxW(cqW!0C#N%QxT-a)5{G9B3{$+tdEXnVm*_AliE>fEkQ7z!%bM|(yNvrU*9P}XDhBkJXjGu5cycSxgvIZ<#<#ZuOF3*@`eWCk)iIY0~edu&+1t3oA^Az~B=3I}|FXJ7*}vnOcV!;Gr04aAIEU=mU4O*DR-3!O-23y1N;lM#wI)`PyYA&jUkG>>FD#<S9wt7Mp?x}~E1NLwmbUuj89*XkBNKBptfL`~?8r0VJEuMx(eeagl9$%s1g`xk}%8H+Z;gr@2-U&wf1;o1@GKuHd&Z$rTqkE?aE;H_oz5MplZiEFq*2OO5zEc|)c9g>^)$n<vWASVo~4hvX3j*jOLy;BvUf%b86Z<hXCLT8Y;i4B?EkFyv54B|glzk9?1Fy_Ws1Z2@0cbS2djV8Z{ZmnzbpHM~M0^uI#ZaUjykTD~|FZRo9eAkM{l&crtF%>E>nJMK14ONerd6$h)vfnv8U9URaK&`_Q9CHIZT>nP)Y{#%H)55sDn@(~Sw_DPr^x9R$dt;Vs+zvR#+CT(6UIf}N1>e)=a4azu^CSofU@qJuMP$4*Qf!{n(>Pdgr^s#3c8gDF%Nrvq$ObcrYaZETC_MQdhA@wqpEVXMKUb@H$#97J;n?-8u{8dHj^bDt3jg@C$opOn&XZ{TJ<4Jx)$=*FdI>jh#&uR{v$6gDO!C*U<}0E_$8k+0=~&j{Skm%MPC6hjzkK{9Z9j>S$WPi7X0L0ukbL&K&Ke-Im-H3S_(sNTR*tpR1lxdM<*b&p^Bz;<^4R(^yGeZ-tiT`E4{!kxS_YMQcIe_^n8wBa3O8xewG)iOTa@O=3t9g#Hy&OjZc;uXzSPP(!dvryx4(SRCe>AAEDvTrh`B~xr?vUr0W<@OdO(}*$_g5^x@}|L?H9kl>fn48`LgX9+?Yx6SQ3=Ov2P3l3r3ySA>XkdK>c01Y4gQxYQ6Zq&D{jO3McF;|7Xq;f^r4G>)%KfS##l{7JNVqeq1wf`xDUySKIiI<ZU*yxZrQ~7v1fxk=->tXHomVdSF)4Q}o4(5}8JW@&+j54CLX$Xat^i|KD613+CQiKCzWq;ri4Us;t4q%85}art|=PGGeU12(Bp>XuVHO%y(vs$@^jS3|^Fsd}Va6CI`TZhVuZd_>UuG-&Ds`#kr>=?=F+vXDHKuo^hp7Wa1xY*<$mTWWTykjg13vs4USy<x2>Q^;8S`nQvKFuxU`Eab8Wjr@O~I)&RPI5q7VeEGq_s$c#uVP#oipe;}xN!zYw{He(93U6+bqRt;Ce?|o9y^!LtX=N;x)K5#m{M)V8E4PM!3+#&BSEq(03Wo=b`xh?tMFjvUq3sbcLVk7sH<BZ$?APZpYGO`0{P1GQH{sHV(X<|Pk2_MW%lSf&W0o@SyYDimpkF@jhjsklo1*>&$ER3!#w&w1M=P~i<c8PH|awfo|(8IV37_f3I;=k?5rOw-r*jK%I<Kn$B5WP?iKw8<@27yd+m#9V98|z16BfqQ6n2{>nZ119@(k;aDANX>2A<`Tg5exEC7hrvbu<F>qg)`y;+>P*AK%iCBJrPS_YA^1JR-~f2boiJU)IFsaa!d|H&_mw61Po{MG+Y7k-ONH-NnLGDHYWuC5Xxs7X=KQO-Ph7%J_5fMfJpY%vzE|g)2l0wagrqMlA)4=JgkNAJrpDS@`Dej8|dv~!0Zh(QhnA^6*L4bEnf2JAQ)T`7`aSwP#cI!(h)H$2$z!*i_V)w9z3?i|9<yRFOsnBx#uP0AYN)Q@e%TBDCPX(UxN03y*3-0LA_H=tS9|+r1O5>^2>-zwBrxct?3L_bZ(obHdX~uaCm4|l-@wE`7eY8--y(yG~q7Av)N`UKWls_u^XNu!ca;ndo&>-L1vOTrxrLv$`Z7wR3Fn3_8>x$Bz)NdGULgN3nro}pqLUszRQ+2w+gR;YPWn^fY2)nUSmP3mcn@wz;izm#<0MP=k2)!UMNfdQ&en1E=C%P8Iy)lpoE34(uRA^5M>pPSt)>*b%58XfOm5}N6xI(FfyCeD){~U$3;N{MQdrqy7TdNm<CtP`Og02zv9ECFc=zjgSlV7*q2ABgGo_SZ$+@wlaZR{4^4!M=4PaS95M7r?JW~Xuj{17?qJ!fYR7?9bN?(>7Hg+iAkto~rVp-*$f%)OtpSoMqH}45<MNz924eu2KBZg;YYXI9R(r3xLTNKTmIR~`Rm>BBvtj6_c{Qiq^OHIEfzH#hq}|yN)qID`u=+g1tA0@t%{sL2K@Q*;Yl}@0;#sNdODZb}@i5xGS7_514rgFrf@_w|SVXmUBe!V=m8#Jzg}sSXEoyJg_X)#Y$jPA%O^!<ROvg@@%Q!xdtkFsWWB3aKyl)VVACLn_#$oeB>FR@su{4gW@=n7Wi5naoxKf^ddcX-@j7A}JlHY^X<sbee@}{&QlFvAAMjyG9M@id&4um`g%4H%KG7xeQd{IWu(@hRmM50qS3M@OsvaHSM>zYz=;lYd%s>ojRd&V9jCumU#ry$ej@Nwku>+9(0>SEFhTx)xef9XQgB}DGXQC_NYKQe*4FWfQcLvp(`-AQ(fh0}ejfIVGAEa@mjfyh`r_(gK)o6+Cj&kr14I7LiQTl0>B$of!?q=_y*KP<>B6kO-?wob{q>X4qIZxxzUiF-n&8t>3N&I!yvbbd#96fZJfrUz0U58aW;NXvx`e8qyr23}p?BHiiGO4M`-dTi}w3i=)b$_`e_ap}R^x^YwTz!)mzkDsOL+QU#*!u{DWDXJDrH1iDlcYIU~pT*XOzzM|O%e%xDh}3ubwKfeK*ZC2ofn)szjvANe7jppt5VAX6Zw&FxNXCiye`|(o5kD3fNCDcJsb6b#xhu>K0Quj!?oz8o(nJOhENYIFxhB;I0YU&?zg+R;0eDsQIC@=-n@D{HTR4REi&yD>{380@i)eE#aHcvJ&DdJRQl(a|Qh0i2G*As6@r84K_$y+?6CLUYRuIvzjOJT8eI?wgG0m}h)XI?#L_2^8^#VC8eg!r~mG|mzUb|$0rmJlQmm;V0Xf{d6$HjG)&TBUcfwn8|1pVCpLLeW4Zj_W0nZ!KX9jW;}#VsO(q|3B;+6}m=5q1Uhixw&-64(iOol3#a8UT~Xw{Sg0ril#*>c6}u^r0>f=>r&Lb#KT};-2276_w2ktzbPQWQ^3qEdLm(pRNltEWR55;1j3QFg_lLI2(u;1PL7^p~PwLRSCKdyp@(BJID7oY%YZu?XVuEnCbLrHa+;GN=%#Z-FU~P;AR@c%F&ky$k+%9Z(A=W7ShCvw}nR1G1@#1rQFI3n3jFExgQY<AxBuYMCn2hV#?&|EqKJ~G%oBG9-|vcS2W``#DRWE?Qj@-BQ%J%*TDv*W|(OvpTTGZrF$>CWkM$@3@gg*iKrI*7EX~E15$0EnV~Fy#0Tym09n%*z0!YUTx?xnmB<D=Wk4t*KRYMBn0iBrJX`KnGY^cB*W_}}NXHTqj_^6_A8Bb6CLY757SR#C(#Q(f2e5vG0vamYwfS(Zoh^5Q@`*XC;cgIV`iS4=#dI%=$6kf(@b#q+INDV7T$-&22e~qoxYIoWxNtI^Ev?-yg0`4EgQ+}e`>}b1_PpWQl4-onzqxxLEoWmU#BRx=3UIfoIeg^&$Ca18jWLO}f9bzdj1cL0`C-;~tUL>L7*^U`sLMVzv~VWJtKCGnnxMLl@)v3_5qps=Y%IlL|Ci&He7I!B(I@83JVLk@f~(M<A{gx{?6b1|W7$ZS-8Wo5UWM+q%N6+OA>M<BAS>h+l>Go}Y`lte03q#z)B&+c94X@n;X)gkQm}AC<otqDAdQF>G$%YCD;%*1T&$DBA{i#4WsLzr^G>cF>w0puHOo5qD3BISpVeGsnA42Br<FjjDVs}DtZyid+*Eq<$<;g{%TPml#BwD@8wqv6wnNI~+STP4z@|_9WK1zbk*uu*NsN;SK|X8JU`MnsQzdcg5OiOQN4q0VkHwF~JDGB@#USN5RMlIzltYz<R)zdRIq&xzA{Y70hOfmwFB+569VUhym1Ig993wUcQg-v|iGSW;XINCof<TP8)cVhEYJq4w1_>L*71TolOEhGdOQi5}xXl8p@#l~TP@TCr$}KhHE$R?sdoK0kD{L6Dx^>@7x<zOJ%-Cxqr1P+HrN?Cxk@=QcwhORRVeaui-KX(C%-b{*eEDDnHRj2^U3)H1Df^5|EiT43+QfRBH^LTGgg7Iu>;oXrOM^rn3z7;lG%gbYu5!fC1*r#=UlQk_59XX=#0oK(zP?Gj7TvnQ7_FvQXzR(MMg#`@(PUJhUzczVsA<6CFKDM^X8r?2yqP$h1bEo+-Um+Eg(ZAf<)XCA><5Az$sia{z1?0-NlRE_OdUpk3*9<*(g~JaadiT%t7P-zfwuuet~GNpLnihm>6o~u7&@;bnKivFkC7eQkltXAE7e3JB$%GcI1+iYymA3p1ZuA-WLX<+y#}TYdm=`Mz`kttR?gfIHAAYAsE(PLz4rAJif713XpVSMI7BJmT2_q%=+1|`tf@lNt+$TUl=#^RTDaU8lb*`2Vql8eNv-XZOnAw86smQXHTVdRn|KtBUI=7tISMtoA)fE#&xihXT*C-dk_kk(=Z3aU{NyGH^>^1E)o#`87L-o00dSbrb&1w0a-#kqM8A@@4`Yi`Rh$0@N6g9!5`A)v`ZWV0qds~5iuGO}`7P3CM~~5+bj{bxmh?2fiS`TT=^%76dQ(HRt@cUM6p-|FV~`UHW7PB+;Jn*|U*s6h6<r`FAn2B-s1h}u-_i?!!<2ymP7N!d1E`7F(nRi}_>zjEFN1qukW?d5sC-1v$zT}(yz9$QRhT3@Aed>mNha~?dl>2)NgXYW&@2!>#-lM6{+Xl<9+6mo9vJs`$`p<!<Wh?oM`5fHJCmW6^NWw8HU{8sMX*}yFccmIP|rUU)1BC1{r1*9Hc__BtA~)v6EWa25d2-ca75zA-{k{vMrnRT$yHf75FJle$;K<#WaaTALQ0+Jn1liZ!gkl4Z@=T&9jtxy;v1a;1SSwVIR6X4OUNh3BgQi^)g_+whDFXU;Q`~%{$-E=Wn?+W12=m~GUZGHCB~j=B`s?b2ABmX4k112QFMZtI*?-K(ji@6hYAye$l`Aq;ZWT`i+uk35cO<~$2w*h|9q~X21}=s;eHFS1K|h(V7bAjB>P&Lh5q8KT?LqmIh*k-c__38U_qJ|)5@HVkrtfwb5;7RR20Ypp?OVEFHowy?1g%vaY!<@NrNH)EzFepnFx+ITM$PQVH@%J=V}ji5dA1ZbE1mE->@?QfI7JIzE2Eu#78A_02dR*oST%}DdD{<Vi-5<$ak;P-K$MPe5l)iC$R*@uZ8ak2oo$0C0;Ke1zZ$C`a|1`7?`YQ;=z-DXRV48u27qIp<5|+1conD19%9TW4BZDc@Za)H{e?mcu829U16byKq-S_<qX#~Sz}{|yup#i0Wlt&IR+H`<L~p5Z-Y{U!6)Wd!)<UrK?$*tmv*oq2e!)f{zD?ZF4QE1wO%eiT)Jkl!hbQbJu@aqc9ifU1s+XAeSP(g$_h!tvZ)m}p!qq<U#vMb6oz!jN1}I`Eza-o9S$xF5g6hCnEk!PTB}&hSQ>RAL_aK)UC_Iz9q9<RBZrQx1A!0OeH78AvT6Hw)fv2-7ME0SFyh(lpQ$(&?GY!6!*S&=N<fsuhm&LjgtNYB2bY~uGUUt}1fa<AWNdOZ27*_~!u!a~jO9G~h_2PfBx99j;)F==r71{m2f@$$XYFVaE2LWwo;u|<W+cqLWq`(NQ~j*kpzT1IDu$4`(oMnj4K&{Mm?0|yrjqzMP_9JowY%j5em??RWIAv1YgeEX^ap4h<q<=%miW1=fNZ?%U<JNQ(PSo5eVc?|-+q@>)XZN+S&3-cs_kjs?cW+L6tZclv+!lcsn%rZ>HBSKTIas@Fks0^NF}g6#Atf1j}J6os|O%!9gb4j?)Rl{isTT(V|L*MeigxX$_^TwsK5B%5SsVZn1gxQi&<f*o@h6B+ttHX7i5$F;S?!&@hTeyr5=Qr${Or8BOtmaj9QJg99Xm}j6*|~#D<6Iq=<4_3{#w0a#Lp*u$N=M-~IHYxpzr0;1ow4HRaA4S^^b}q`hJYaNC9Vt8_98K3=oX9mpw0Wa6XXk_yNfd(Sg)0d^n7<HWUl=!@Wxya}gVlS{-Fc&9+k`>2L2p;`c@W*ufV1g5C=E5cO}aab4NP~rEo3XWBGl@TL^thK_?AlEM*2xZ@vs>8|6jO9de@E*U;FAZX~eHOf_`<|u=KEXn9<5?&&l30j;N1BvJ@kjDAAn1%JDkpE6d(X&h8k{C!IrVnrk;&_D>KG`Dhia$OH*-T{Z$ByRqd-E+dBZGL6ON+6;c1>tqfV-e_k}N|=azb5+=M18{aZ{T%zM6{UNcg`3Gd1rB1x)GU^%SbH_mV&nKG~;wC`}w>zasjKDdt)s+^p)@}QXh>dTAb5@w>CUKe-_TF`PthH=Ez;)2d#i=IlV^@x2R<)QU1F6h)RFw9wmYT4<>FkT>0K#>tnN1dUXiCQI__)wz=Tt-_AyRXD_<%jROcGTdxt49j131H@)63PNsd_FH;nd6(IEw}>JAMMi>YF?nLf0BBAG_%O}>v@87uVT0dfOPOID7;g8>8{)fPML0iqYsqYD<KC@^EYZr3=?Z17uWt0L6l0avZXGt+Ep$dz#i{t;S8$6pGecic`pH}m3XaXp)|Yndq`;I*9@D<ypR+F7gKv3$u41sJRhhZNUL`C1FBYxIP*PdlJunu<pRefqE>~)tMa&gq_cbgw7i)y!I*Te^TDJ}ry^%ZjeYY!0!4Xi@o4hp%=o}$TcHNMLJ_<YD(P}lfCGmf-mTNcw}2zAk-59`1XKGP!tM=<BcETOh{6B$ceb=FaDWr5D1b;f9)lgkr3^Q{c_vfl2q<OhL)Q_3v&#5Kl3=GnN|m;s91=rh2>D~wa!UB@x`}dqQUEfoQ)gwCe>j?vaOTGnB+5hYNWq;7kCo~jITfSTL*dSHVNE(4yHMI2{IH}@#89d>m?BHXy6J(0U{JEhqr#-pI1X$<Jak{}BTMw*4Ho_J(x5ReUhP$^m6TTA00m@(N2$c+5KT1mVw7*!8o0qlzydiys=Z$crPzq_f)w3-%7lf_&c>Ks(hv^Gq2JJWuOjEXA0`lU?)w0OAIeukwm;v|xls<rf4merOBBwJ)r`qg;JcLsA1cPcd2o2#3G5gvc_RbY#y|L_a)3c|N(HJi{Gljm1B)x>!O4a(&@lWh3|FKDfS<fGa<CbiV2GgchCa%1qZnav`0D3f+0%&o4urDvZ=rt$4mEF$ZUciJiIpn^T&a8W$vZvC?~h0^@Mab_7!?owY@t2I-G|xUTyZR{$#}BO(^z|ihMod%JsqE>Q_wk7A`XwbfxXAx4O!!UZv<_9BO@#GX+OsLuEWeYYBn@AJpgS5g=w&>S3Rz(HjO(TYfzuj^vyQ*Jg0(^Z|C--<S36(>r*zZSB!C%EgKL(qyr)pGxm$wKSLSe!ok5*O}^oh3l*$mn-tdhiv1>!fc8(fFpYs6L)3E!;d(6fKo0iUNeF<?f6uanCBJ2Io_ywk-oYywbXfXvY&qBhjzbonKyXTa;E%^CBJa7^rDKa#J_IMbAo`BKZPZwUsD?RwpeSMB;ripTj)8`Z`?M~BD`<|JW)Z#&8T#Q{P$W$DIJYKc$KZvS5VRC|%&WENV@~1Qj0d+Bj+z2*bcfU>Cygam2y)$7VoGlj0y`O@tjz)hW?_M4@mHvY4dl>pMbCOP69dLFX2PTPB<7&AniTRkPzG9v{6!CtH3Tcl7^bpAJ2vavsZ9U(?5#H#w0e*N3{_1Ut<yGvYX>e!OERXYHvNnw`)znByV6-Tq(0wisdo!T>%d^~wY43of{rm*b|+j6rsi{yKnxZWhyxT=UiDadh7(`Du5-}hgRTJH0}{jkn%R<1x5~(60q5Ja(419nx;tMl;i>W-P~FT6U<U6k?yj$2$u;l^I#0;(z)w@(i)CXG=Yv^?BtaC1?lZbGHSo1Z&nXq3$a)%o3n6&h$L&*r@Wl?4P8iRd*LJv<4AwdveV;{cF&C^}ZB)OKl16xRq#vV)8>m8@L%Z=DQXmA)hl~mM-BGgMOSp~&A)8GtJfIgDmH&`ndE1$SU<;%_1UyOeWeIbUyt9-5<cKO4I5kn-K`h#TdtBe=eWE3{t!qWYNM`gPZDSC|EDQO;h(|SEZ$8n~wRdh4zy4GZ@`v4(P<1?ZFae@Qu6&e6fEXjdIX~9~5F-im{-h`z?zuZBVH~rNsl@`B=xbvG=L>lGgLfAKO`b1hM!5j0w8QP|v62Q0Ly=m`O2I%=AK&vKfBs{~!p$R_E=eMtDegSf!Fv`Mq_sLw%A|O~xBL<xf~3GI2sPy!&UGs?+4M7-%mAFG|G)xbgm`@bb-Y?j37Q>d7|>h~p_TqgkzmTBioNN=e!C^ffe^*IdApdaSBSq?@y}nPgu$InvjUpqT6v^YA2&cERvXDteX<+N9iQkxXpGcX_!$5J04B^r01zki>i}eUU`=gq-LUS0Pr~r<J{%qL`2b*vv(`^%^esL%mVFS-1XQdCO-~d;Cu9%W1XcJ1>S`D^QvFqw&{ni<GR;>au&kxV?(#pGa{7uzPI6D1tl2_I=qAFeo?(N{jRs-Yh%gfF%ed3|v34IZ;npsb3CzD|74Tl19(>;yd1`to#$?#c!6=qp=b~P%7OjR$60VTqlg+h|EtF66wn8O<f05}x1q8yQd=YK6R;9*)7FGBSWFb+ky$Py+DK_Nn>r*Jv*;b(1j}9SanJkBJAJ&!=Z*9bl-^y~XIr*UY;FZ&L6f@By;?`2R<!YK!B<}2~Z|A&h*4{8w6?zOqp<)Tu)!#yR3=@yHK7JuIFt7Y9J?+t6Y9k#=NbUkoEh5IK15RiQoOoa)!tVxCEgYEYpwLWYN)MUfFX#yt|24z-F-ls*3@oR&mD*g8ft|5}%wsrEK{ZEQPO{)vX15B~&K81o$o`3mGU%Xjq6ws0k+!GogoKP6m_(L_k0kI0bLf=R>`2JmevURI5-ObFie3+SlcXU~=jn0iR9`%P%s@j?>&v{Rbo`lf!q84`^i$nx8@G)Z3t`wQQFX4#{BraC%wJy#Q6g(?NCn7677_vPr(xHg0+$zrJq6cVpBS&qBVXAynLf6y<PHW-Mx%n|Bid0Zri$1c_Xd3e9hiPK(|#~O7*baM)1C#hmKFF}SZ-MU<}xA={4PC>WRg$^wbS^|V6%qf$;4XXW-lom1O~%j_fWQ;pn<>S!cV|@WG>7k0y4DD`0`06v%jMp0J1pswO^>ws!qD*O6dM03o5};wAgsH@u=Q7*Z|r4y-LhIs&Y?;W2*OLsEs7K?DtmH(mU5cg`c{T4XTDB3g_?(2ZsJ4*tUUs2OPK>Gsh>=P79Bbqzsy+r1{NdLHhIQFW`0A$PpD@Npy|kk^%Bs)s8w)l+)6VxR@qpF#cXZAfhlds=B}Sl!~PxN)fdJ*DMP#kE4<|&U(nwZVX>p#XO0=A;+KFrgr3~-}ZjU)dOc|kgJVvQ?J|Hi?~X~kVxb04%jD(A?FXT^H|UM&i9!!e04ekN)I&C**8QLH&?bX7K4kdbg9us;ij2FRk!SRumU5in*cf83MnX_$erKIo+Fegb*6OtW_f6#@Up{1oJ>yDVdKNEVdDhs*)I^Ii!JBmqUbv>F)&(JL^CZfoP99V;p~E|dwKrX%ThVJg>;8!sMMB^@dQX9wXKoD>SxU$YRjJr?wJQoX@-|NjGF_V=XKLU0sO+kBSZEGC6-K)C=85oaGHQLh*c<YuhIPy>r!4@gREe>@=IVZfCz#(G)&aJ1Pfve2|lhtfii&UdW*GhF*Kwo>soch#p>MWuB0iHVr`nk*NH)C7hXfO>FsegPExtW#01qA$pAQ}C#64B<Bvb~%xQL{VIse@nO7-fZJ!ied|WEA)NJ)Lg)&QtZ(o*hKXC$CkOrGL5~99jw@xUrL9qPDsf};HSB*>#DcWAssbX_TsKlJoY8{w`w;hrahE3^RU_cugDl=9fbbw)X!>v$@&BXR&C`1S&^WoMdD_#G@xKd~vNu4xD4NeR{v6CVV7_mVBoFMaXd0IN^xu2HmOk^m$*o)gFUNM~e&)T;M|BC;{wtu20Zkg{9NP-U5mGC!c*QZKU>017p%5(4?hY+9JB_E_0hQR??<J^-&PDi#Gy&mI(LA&QApYJ@8%<^W&nEqdJ@UzJHHT>zBL-sjG+M9rRq+iO><dtN-aGui3`LN5bm;^O(-`k8x9^nc@a}QVg*+*=tj1U}X)qj!^t-heeSUNm*%UKz30p>}O1sTSyRs@RryXFKJmC2zZ$iMzEjz)!lH}<W}A?bnJ=C&z+uv1P+{`@7hxZ8gT#&`~qnHE~9$Rj{7fbu>RorwSxNhP&N80>T)2VI3?^KJtcXITpeBuxQJXp9p=0WkqW0VH&wJ#44pDE)f*1e*#@h{k{rZ99(cK?E2hBq|X2z}17gj3CAiKmZ{z00pJm1Akah!*>9ogc>pI5QNUxvAV#ef(1wlPKy?$;pp`1j95~nQrziLlGUyzuSQbA0D=isXH#{ys&n0L8->h?@;2M2+G+RsyVdvNQa<)dKYZWqL{ahV?;R8ZBq$;(6_tvEP`(Rq)#uH+I{FiA=t}L@K9|nk#q=ce-9}%rEoGkXOH?O0pCA74*7}*xF?RaR%Yhnhf@Z%+ik;G1UzJCVpS0AtdL2nBeXuua`<z{BB8L<&sC?z!w5>qgw{B6cs!33*n*={7^1JP;d!iF>t4D5>$h5lm=iml6N<Ld-VN4|YNE~xrVekM%wr@e1DLlZzgb)7fs+450SQ$h5%oKj>mSUoaK2f$sqKE>tUW>1;UMam5cl7^iOuL#ft*-Iq?!6V;y0SF}j3jV^^Pz%+0)+va8KPhSfFL-jc0Z}@<zA#qW}VFKuD_h_Xmt+@Km`u+gRlPKaXq@stvG+Jnt~q1b$dBWy}hQ&E*sebl9Ox3@1C!mHxT@;^K;tT>hF<hwLEz6-f=ev%$<I{rBc4^mL^)DI|w5{@C<sm=JrneG(U>PeK|>w{rP-O)YALc<=7{lzLM66L$ymAnx5PCz8rde=jGh2;dp3|zc%v^iX;cE*zL=Xn=i4=Tn~JG)4cxs*#3NaMai)gbGM3~ZN8jUcv*!iqO&l~CFf~|^5j@1&g!cF@00#Xl<d0HCRDsWK%NjK#U=NwCa55KyuIg$i70w0L=bCVa=QsQO3%|$eW2$MnMf4!h%Eot>&TZ~*NOHJQs~$siXTqJQzXLZHj%z=qngS?k6*S$X4=I3rDJ0hYRv2xUQ4=^7wzKp<8<@nDMfDwa@e&+deF~-)spvSi%pW5nJcDBRFOfzW4p849FZ0+E(!z;K!G9w6(pMk0R;?5K_71rO>1=e)$<uvHi`ram=^ESE;I3#Jhx4)l5$QtT`84WYNX2cX|5RH8Of!UAZ?O#3{z3@4zT>JnoDW&bUL#mLFY#iBc(iZkI2k@j>(vSM7C-L0YCvQ*F^v}Zg}UVFfwjjuJNL^11YiJwvWU@srpcS>^YK&`npcGtJyTtM>)(|*1HwQZoNFC0s$2XY%pwxH{?k<`18^q2!=cxyRxO%e*KtaTmpie=B`)gvQw0ghw~#_-Zej%H$NXx?sT>lf9|gJ+XY9AKttzwUX8BzC*^G1+Dk|Cx}V(C-E&#fd1TE^dMk`Nf0Ng>T{v7D16W)hSkB&c(_YS{XYs7j8+&oB*H10QpZ^=To#*-%cM%eoKjnxuNl5BzIsd)zXZl*Lnzd+`v-#__^-_B$SAWwM&lmgZ^P2UQV^>>I+tFIBf6gwV*0f%1^M*C6Y1!r~Q{>og&!L*4Z8b&O(@br4ZKbxRr&asodtFcb^J<#0#oqwtxO~;_%y#w3LL&7}s<GZO0tk4t{%+ON#}{|6h(+_-Vv(Io-_4#i3$evVV!|`Qi_GdKxh>mTwzt3V6#u^Jtq~}N<=MG6>N8O`%KNo%rW?&J7pX}VU(F82bn!}^Tr-R`;aS^Z3QO0;8#xwOwzxcnb_9-PtmK#3DWd@ZfCPg;02me!2*d$tKpGAy+xP=;45$-8t-e<B^qE<-Vx#3m(K`vU-oq*Iz#H*+mcilC0HmqI5hWCy16Xum1wHthO`P7=&e{PZPwc@RDO~FcpiL#L%&e6D`GnmKropvygDQs0o^lGT7WQel@N7(v<zYW#wXGue?cmX<W7#t}n@0yUC!DYiGqws%kvc;;HtJ+)B0ZApEE#EhIKmWZp%flb3YbfI;%>8E4g+myMS4Qh&!9*~8xTJ^gSN1G<Rdk)g+uX{7uDam<4~^o42x4;dXoYzY4&j`Lb~64Gx!X7vX2Y1c0ikZ^q@TIv<ZU*1{Rsbc!f{N^Ld5t_98nONbvy^0Ar0K&%(?~M~xhKZ>b!B{ZD4+??-f_akH$9$b&Zqc0c6PA(xnc{ggRPc7=kkhaKDF3^0pv*Ywxs>g@P>L6W2KJJXOwX^kw}nutBS#AZp{O#+-4o4*^m_PCj4Lx>S1Q?78@*y$$k*uiuzba<FT&BC#i0?rc4CoU*+#w&CvJ+P9#-kx`a&*1c`A>|zJ)E<=iiZ-Yl1OJU0P(_3A@<^A^j?2KB&@e$_^Dm4L76*}b=t$}vTtGhMuJ#lpElPZ}Akl`Zz7(Mb-Qt|2ySSaCA2&|1L+9&dTlK@ZahVlINNV|<3Tw719xcHMV3Y=MucLals5|Eh<PtLUYh}2RMyS{hvc8jX1>abL^61BK9bsu}bmWbIOy9ASZiHn^37($5o>|Si>^32^TaF68ys9`8kQsj<1hq>K#2Wj#v$+d|Kn@T6d0duCp)J%Pm>d)hHhUOq9}R&}Bel_Yq_y+Y$jsl<Uv;YoPZGAM#zML0CSJS%q%fdpsnS`(Q64_y)9OA=B@DK4pwEV8c1uLguf#{`HJ=Tb;Eop=!aBk|^K-hGg%G%Rh*%^8;J;5O?IHIrxsoIuC4%xny7IP!Nz~3}%Qdw?XP@U<*CeQBf{<}@5!xoJ=dI`4x1)zGkotI&?qSHDyo^{yYAM^B&oWo@C-gQ27zFiy3!r(Vk+7WI_yB`bgNa%L-}So;gX8F>xw`=BWbzKtdX;(`8Xcx5RXt+0qlN`&g}qq<d+BgLFS;E+gTg7>BeeRrPuAE#<7RkDPwFo81NlvO3W^TQ?}7Y<e;8D8jF>zD%B1I%g7?XxxitbIvO7w%dDQw2(@R7v%a^n)!r2}|G%gR(^hP>-hZ{w5{q@qRNOTn8$i<?a<8Ot>FuGWT4jv)^#y_e5CObS|&vrIgPVClV?)pk7pYG>m^8B$o3t!&F9qatch=CK4gDr6Tx!KW+Fo$%IDz<X|iK9%bBIAxmaC@u#ZG8iD8GD3q0+5dY48C3r9TfJ+;<YX~iSv5vES_rWGTF@gghX4t0^#}?3U5O44PT(Z?MrEP!#=O%SE+B>>bV(}W7Jn*<CFVi1TqK>96b^lb}<T-96D7l`aPQ{MFw6wvszibKUh8w0wuO04t!PLtcb+6Hq(Q@->SIp>UXnd4_x$4ZtkGQA6+K8dQ6`l{;n?wBhSBnYI53FflynD(h`*Z+1)^^newr%dpV2;%udt8h_%!&Ce%RTMzbn}Plx_y{RO4U&=0@`(a2JjZm1$q#=&71;i74Mc6uR33>v|9#9StakE%}ZGk+W|Wj-PV8etwK!aPG-s&58F^FmdGh7r8##RTRZ+5`7nvl=QLpPJdAWv8980(d3K-jF1o{3X|>O<*A%q1+1YMv6b9U#PDZeU+^f3oq5_V%BAfBfwyk-HsRVr27E~o=!3pr@wKv=Ep=YQQu@2Cdjo!-aWC>pIzc)?Tvlz{4N@wYu~)H>IsPG@amU<1C(OQhf95TyVkt`VRf>Uj5u~G=!uC!c?X-W{jdZhQ$jGxVx0IIQb~c99~5MIcw}!F4Y){5%<P8oxK~Y?;Q1smkbnNHiKsw@m@%z2uOQdxKzGdBv%M<0I-AHqOnWl<NnjbfM)|34NNt_iZJxYXV@~K()+7bSS|~K3HzQfo;f3ul&dl}2-48UaokO4a8Pf`=O>YBlx*d<pTShkm&GXne+d1<wmaAOcI=98+Tbs?Nj<<fKYp7BcxnRjy71G3mc{#L+8h}1Nkg?%9EG}jFG*8xM>tPlpdzV)BtNSgVCTuHrtPd=hrOg<w*{kM=u{VRsAcAupl#}pjO&7c+^(x+*8_3>>^2-na>>f)OOo#1@`#q^^D;ukP+|3uMn}TBEZYzWjQ<OeEg7V1|K(A-c>9s)Xf6(0tV@PN->>xvVmK`Y)eMhJ;sbo}>WnZM<wTGLfoW7P=$m&!q|6?itl-ZzM_n7>b_ArVHGrYj^!xMn_W$7ABfsHA&x&rizR_*wKUdjNn<I9yXl*L$QT{Oq1Z_jAq-$%ax$j4E}g*{I;K{BiJZ{Lx>!JUmvSBsSLA+#fw{vZ9@jU<Kbb3OC%E}QSkj3YJkt;uP$LCC+V8d)y_Jo*kYbLIz;`ab5FK}RQ1u1rSG4`2li$E>6>ch=tmq+_l~w0@9HAA#!D`STVgXO2~$s5RL(=hv+iU`Z?Bz!a<F*}l;!ZK>b_@GktSW+{ey|Cnzfdxfu$O_FXkvOJIyBx0tB$NTId`Gm0IRG+fmTdOcx>L4a%Tjoz7%Ww&JL;IYbiJC|#>M=SI-Qv-%F#Kt6HRBc_%Fax%eaz?$+4si{gAorOMih)E+nGjh!6=9IfxICO{J_kTJSW6e8OA?eN#9-glTL=GXu@+1lRa{HSS{+@Er!qp1zhBn4}2P&7mXezT6_kWz7W@|l62FC-1d=}s-gG2d!6R_hAPI0&q)l`7Lt8y^B~xT-A0W@$PeR{GT)jH=cpI#0-H9lk<3#Gjtv}nx09?aXRtR66hZF_jMJ<0K@TdYIskX;k+fo6@5TOL`^lDaQ|<=zYn5m}1FfGo$y}W#vEzWD-e(^a4vHtYbvJn%dcN^Z>RY=q9L!3&n``pw+@d&PoigEdAc9QhHt)v4Pro-6HWsmFufWjA=}w_Kx<9mPx$-)W`A&0zGkLl$3e5)XRB0GS$wNMH82Qo7Enn2T9=`lLMmgS}&$aws_u~D&#B-zrbl++~n7jS|JJ;S{LUe+cfDm8ZCS=7-yn-9_N$-?G!ruJKB_;Z4(huW-191E|%2@)#oLU7V{~%{vTc<EXT;0zJk+Q){I$H~-yQ-ucSRQl(!v9!c(oeNM?_6)ummyg1uN1%nP~*WgM!depNxaHnNg=LOPL`rvo>?h3N9<cg__m|m@*8^q`q7Ho%*VRh%-#>*hjTHnzw4Q%Q$)nOuLs`tY?$j5!(U7%25ed|nLtP4?+Fz1?^x{3d9zAU*V-R%UJ&VMA@Bz8@*{_f8G9xj7Cyl~$e79*YbETIr@eb4QM^H)!s!16$M8Bj0TyFV&)K%z4L~3u-}}3iiYmm4<39EkP=W<}#=_prb0o7TKr1(F>lBU|xgY2X|H!)VfUU~~tiFj|Qdqc`U@ohi<~O{bSY_37l(pPik8lb|KWGrzWwfTQVqLqlQE`>VG*kq>CZx~4=HW3RbrS6X-wCy=jP%T;)m|Yd);@A{>AE|I*b1`KhR6csn3(XdI^zAIeEkBAEE=ph>#a%T5ysswnAz7f+#`$gYEruqxzT@1u%}Kb!o^01o{3UOB1Oh3>plB><@Ka)dn<#L9k|l;^s=sw%ezlsKRsl9*8E!!m1CzR+7fLfW$~f(ngu@T`Z{{}dQOP1ACrHtr|<t>|A|e5J*&;DkPoB1@A!4tE9UE4w?|D%xK+Q&dIx7-siuB?*=+U^1Z}2EJ}`g_Ojw{hGl+YNhA<F?!A!Wn<$Nm+5CWjS3Hc_6j(F7)iUgiZtltj63phU1^BKux*$!xN5rI>h#eaD9x*{{c2_Z8iNIUTGY!d^OuGt>rtNz3#M|rre8aZP)ICfi!1L*kbhFDATIE>%|c#VQS+~yg)C<;{)kemXT=h_nlglTylI$oY!etb<A@$l3nMiG`*lF%|?6_#dHfd?7~195dHUCRD#xtg}}n1hEEj2R5B8oHEG2CO2T_R$cN=jrcYr9RV)rA7|VKX=H*FF`@;VUyUo9J*%Ak34obT_VUdaf=%L44UtSi6gGFPzJ}h_No)wp+OTLTY25kh`IeuM}Z6{4$+k?FR0=0eBA7@Xg100&o+thAKWBs+rqrufx=Qw1(%l|>q$}t@K==VuE=wX4^!U<enkY`Msw)RHCS)}M0&s-#>--P2=$Ol9%t?Yn9P>u6wn1eiCJ7>rL8VtWlOi6kKAVCl>%(<D#fGkf%HH&Uezh_kiIEi7Hyc=(cZA|6l;`kBxJ=!+?)JDw(I`t&RVOKj(yyua)(uI-z*^`uI?wC&j}lMYdWu^MFX=o)Cf;nNMM#Q8QJ$*8AX9bBBP)W;tAz-lK4C|mA_2p*eWVnT@n4mBYbmfZWI%wlu>yNBZbBmvZkIqmm~qGYbJpfv?M7<^wZL)Yc0CF1#|<men~D_Vu&G?G_7^7xmwBNTR0eg^p}K!_BK1w|C_hhVqEbX4E(>ecPCXQ|JP9cVy&J>0D-ZcBEMwD45%%M8QGbZiQkngK|f)y${wQQn&Ofg%nPY3WgIc;py)QN3Ka)bIoavfK*m5vLP(G=o+|PuX;ik})0DD1EUmk9Z4Y87YG|4YInH1fornZ+n@LNl%B|wq{+INevD(=?*pNCP#wxrP#>QQ{AD0IV=@D1!VAmkl6Ml_@$e#C2xCTJdo3c@?LvQReHmkDbyNt71{Da?eicXoD8t<SsHU&Tc9==%-VM<32S|vi#Ka3j$K0rI{@PfA;TIjq3I7&FyT!1`lx2hyzc~QS^r|nV(Nb~iRYn3XwOaT25tX>miom}$*?1F7E*NBq2kl{~~Y*{~gv+)faa<A#}a&{zliX*zR)gK>89{1?sY`bJ@MI2BWSuw%Ve^}|5dM0~D%o}JFlrtWfC4eAph>Xi%KwYryq~!U&*cs>MR@uG(l;wF(#-A#SfXHVgakxpjO)SMWcZKK9v$rXZWMq-F&iIyUzv@0@5u9%1)E~v_?zMclwz}^YY-RKp!gWLhv+f3yCD6>A*KWH#SPQln1g0M!=UoBZ*(lzj$=*DyXao}V_3EHY`h$}BM8U-#L+DdiS}W7>tOnVAmS&R*=bs2!4}`<wn0ZC+%5iui=VTILDz1=Kqh0aZpG%9*IkQoc>H8#lE?xHh{o}V-iV&ntt?zrVVi|ykQ4oE<yZ16#AY%nQ+Ye2nX(J{VhqDdiwanuo(iX~{^bTT*CxD{Sdig@CwU*YnWDx?aq&^4i=|C-(JL6VGvnpDtKe$!sJj9}jm;<?}Xq125gO|Z4^mXm)lnQnlgn7RtCxv9r@pH(3b(z9DihLtR<O<OSWIr0?#b4fJE`mcRW&<`rn?P$i=b9M=$MJ;nvb93#N_nI>HP1gnx9KF1?9Al8C7tA^7u$2(C*VCn|Fgtv`(jLytV<-?_k;ck@+Q9!+}{yG?5*QNFmiQ;UVskTdsPT2kA)EUwlCcy=u}_Bt-h};u5Y5dFAtQ@fG)*bXA;tGy<%YzBs77yiPOX*k0}rqD145FD~ABJF>F{b{X9QC^fr8jvFOe5N~a&E-vm08**W9Rp+l?3m9~&k>F`^Eupp|~)||sYxRx6pm`gG=k#&Cky`Ol8gOi*~v_kxyNndPrZMK=0*sG;81%t|K1gw!HXh%r^9y9i_RA;`aF6-qCO~Y~>##D19TDh{RD$vT9FqZ%{kP{}3fxvSUa6y_81N?R3J!m_z%Gl*!)#vfLL%q(y*s(TY)k$F-L)!lMw&zigV7m3}QF)Om;EeBX8hCIWY1Ra9O>|2x*}u0jRi`e#K@$&|O%m>T84Og>s|^Fm((iGJExH0D_NrQb6P3ouR9Zk-==VkWK#a=LkjTOQx@3F3I&&6`exr?B<ZM}_vxHZhKv8h^>s6=lAc^4=@%aM}cN-6%Y;xZrk0B#&g$u}>q?H_SbsygB8_^K%A3U=~1wxr_AMsJEs|pX{3k_w8XxX&*#af=0nn(9K@#4Rwdb)<Hc$0pCST2T+;N>?{9??<VUN2j_iBdn2GaiRYM^AN{Sh>;JYc0yN;!zf*ZY?{?+bzTu555I5vkQ!>VF0EUh=xBG=$PpkNX|DUKkWdueQ<#mDC@sKdx*eT71I+@&X~KMY9U*f5=G{;CJ?xdlHNu41urA}VU?65d{Fo%$`KE~@N=u?mgIA=(LG~KlDeC}Wb!*QR|yTnn_s;av8Q&y^I1>?DgCGuE}uFuc?gXhk(p0cV6v^>9Bp#))+9aYXuPCW=rJ?(F)nWCY?UgKE9(JqswQ%~dNLvxn~8cu#{rzX16YQW&tOP_$+j<p1GYf%rsEixQd;IPI3Oo>h6IqRR|w-c-VVg(BI@bBTV-A6@Ds&;i7>RddDNOI*7I^)!#WhVFMfkmTn1wi9~yb8gWAsh{u)-@r4>!1H1NXU@_$|Vrq~bPHA)FVjBUr-u+NP!ay45bU_A>Hde;OShzu-XwlH+0F_ZeokSu;T&4YHGkxj#ng4aJc&X5x-Lar`PiM3lGS=+-2;FTRXTAYtzCv~H6(8p5aA2=e_jp+_02|N^*r?n`j?A)Q8l$nAy&Z`r|eBO3bn-y_NN6MBV%EMnm5m>e8;;k0E9xGfR=Tdg{n?3ub`+Bp6pGr=fe3FZU^=Cu@aKWY0<h%>V<B@BI<_vhwRDtRAG*fUb3NJO)j%W1TZMajuF%IEQdWsw0nUuheN@B^;C#%~%OrsR9|0}@%hz4HlIY#)+4+q0Bm}DTuZ{T%qKw>kw)fB68?H1IZn2oL;N}G)}TO%Rc4awG(G=CvhmEgM0y*_H(vpZ>#L;u<WeB&X!qb~9eN%3o%<PwR0A!`Cu@rXdMWj1$(=L;ui5mk~_qKRQK;~RJ?W5FpHH-du?UnQ;JNQL!SL>%ZR873KhgjfX(fm8x<R&ba2E;_g4t&?14koYAz*G*j?65z7nn@zDuV+)8GVrkc{!Wq(nrs<CK6Wm~mav!Q*Bj4Et$_2r|hwdtc3)t_XyVoGIm&4RT?%MzE?gKk={=aEjit^pU(ZqJ&_4<5waZYqI^j%+~_7Jk3a#JvN6^&vXxNur`4X<xHx(h!GdbDCLOWotUfTcJYpJgYEa7nN81naQJW%1zxpk@lOZMFp4b8uiBmR-Zr9|7?(-xRQ&WK#4m*~$-JgKc;AO6PK2X%c*DA+q2zwzajaw;hx;I}&oc+Vk+4hy`c-(lP?ETHaiR?62}bk|ykQb107^2O1bZCuaeE)dVEeP&Nd^YT}n@5Q1-;XUy?B8dG#^VCO=!IP#e%&Q+vxkTn_c-$Fzc8f#-8*T%nO1WBh~T(H|U52U^k<<{@KS)giS4*2%Vi9hF@vj-f-&Mq;R*Mjr05Vtn&T%=aV*#Z>E!!_$m2}Jr)dzm1&1=QtV9P7$Nobre;ehdpu(69DnW$m)VIFGmdaQj{+#;JqnqJ6c9Lq0ZR`WSH<!$@7x$#q^o1wB~B1+^jGd91B*O0Y3Lm>PsGo-&8e)+2h@BEb=v#J?y^e>nYT+qvU&e@5L_?rX$rh@(KL{&f~t(mokt6KO4k;y~Nez^MvB_t`!=w)&OEOG9+M+eD6q`6yUNz<?o?0Z?XREl|SHlv|iAbIkR{`bdWRmQ>A{$qA`<_+%qH$HW}5S|m8lX;hhdC~k*8(45!OksQh708tdM7X*tkmztNWgG3`zf<DVtRRZ3{3OO<jVc`uKcdX(^=YI^)$gEgzdo)$Au>)Sb+GgzVt&hAPiZW;LLV5nn%|;T6&DpN#@eh;^JsQ#SSh;N8X#C05;W3R0MVMUaR*zN0m$-vzNuGK@ZfFX^`MFJ7a>FOv)h;V>C*Fbo(iQ7;E6Gad(5t$s#xwP!^3^IymTw6#GP2S+8_H;Sh{?Va_^PlRl3!N6d+7$47NpZfR3-XCOW#0}d0+A6zUkZg<YXP{9vagitOB+hxzQbytn6{Idz=}ZN4og0Fi-bbv8ZRSE?Y=vU7Bi;>MdVIJxC>RnEP=6iNuQf54pH|b2K?BW5&ABZ`iOh8=#3gdfLzwk+8X51;?iq{7O=SEz>02phcL8IeDb@eUv7;o;0MaV8bIfLlvkuka8gv9(Ord$oLFqF4-<(EF+6mJG9)p&G321R@ehNEAJzqIB8Zopbn7c8nP+lo?vxt@+@UP*35n!U~+Um8F!FSeiAfd<pE1*&4liX;uY%OKUD8?yLh<M0RJgi;Rj->rN#zg5Ek92q=WFjTC^#V<n(I-lfQb0f5kx+fb~<*|Jx*hP5pW@u%^%az+##d`56wKzoL&q<ZveRSu4K8naq7M(?^nR!4m4G;51m_Yjd|{7VT#ot-U|+eMK#lj#{VQ4sX8N<%|yb)e;^gag?UXsyW~Bokj9*={Tc+@KVKPnefDu6-9vYK4HsD4uR;>vXVhb@qBlKw-JIZY$@=P2~Ud$;TAS<_=%m^|9^22L7Oixc;V3IyS?1*DFh}u!p=noL%DQ;wX#d>i+KY<EqJ2j!?t@lifvy`o^#QjT}%<^V$tj{vjgM5v~`AD6mY=EP&!f`3@^reySO4S@IU5oXLz3<yT@qyuq8r0-3BgUoo|iqWdFm!*($tkTdgZ|-OnAN=)$uF70Z~@?rLyF26tQ|zl>X!h(Q!_d&<H5!faO!|KW9bGCXgKRn*g2enkz1xYt^Y>I-4JkCdm)+9ffu$~Hj_&|`femM?fKmAQeo%XNI!EMo?J3B3x|Vf*2}Ur8gxa^e6x1aS~^TkyJGqu+cj@F1>-gIj~?!<~m`iY`6ryP>Y%7dt7jj=VoxRRWHMXc6N8>Ax0BoTGuVz}Nn>?~Ldn#X#psw;iiBOFCbs=;ZlQj3?6GdGNUpw!H$!W&!7#|8hEYzs#89VZl17Bde1YQ|=_&{{y1O76P=Hlhq9cD85uuaEyWD2-I?vYjpCJ<8+^kLMkpY`J#;*u0J>2lOe8(0u@5)YA8qm$Z7>~9&)dtx3x9PPn=j>f{9g{H&;*El`<uGNH+iP|5s-V+OpCaMUbfG&Q1r5;)=!Cc}BRzlO=MxU;2QHS8v5mt6HkuG_oqn0s^>N0&;tR*O<4Jc=(RvmUrf|7O=?EynysXqd>Y<fBXh)H>6A9f&^s7OTo*vpGg~Gb8$PSOvq!5{$+kp=46k|O^Ux2<rB?qNNJtmdt;A<Zj!=eW&5>*JmovEJYai7D~!sk!6y)ND}w97IgvMc5PFs2+AF-|x}tN#C6(9UcfF(Ar7l{Dbg_yaQa~+H21TXUk3sirZmeyC1I^=pA$w*5@hMUmG^VWdua|G-O^HfNIvd|KdRcWDU&)xHVafxH%{LJ+1|qYjUoT|F!&zh+?N<u-uZs>mSo;3>d_6RCX0Qu_Qv@Wz{RLmepOWXS*Ej$aq~`3d;h1jTFKoi)*u@kBeA*eSz%7BvRG@2ES<F=DK>3LvaY_c69I@JrB3g%!u+&eqWBLR^ugXqK<+gZi8Tl(bh9EL5OATX(%FSt%t^`9I%wN_oscb_Lb1lN8gcDUQp{yI0)-ZVcx3<fCnauVjd(9t(z~-lT6&Q0I0a2iGs+>$gq3XYkK{F}<JKkFxDku6xuInG@P%v`?>wyuc?Y>V{0wt@X9{QZaFj8Vw$ybBqh5AFM19qtiS(6CnE&_fQSd5S9mGj>)*(TvnVONy3evhYeq>(qWG}|HUZpJKKaWv7q-(Sct$*)yh<2}_(^m}<${s#S&Izpw0-~}}qBb_7iimL!GPc;katcZOZ;@a?#5$b=b32F}yYyTR<S85A6ZTl-$(eZnm5(ozt-GPqE5IQ2`ai?H6tnC6>zXU7@sW~WVG{cLMB!ga&faX=88Fwf@&`k~$*ZC6E-Ce=0K>86((asNEI~!*IhBn~xxa@B^L?U|IZ<do@Dt&Yj>-F9;9L&gaq&2?yXYyU{n#R7ib5?1RHo}fppU2Ce_Q2}Vx1;7(5qmR!n9st({TB1etD7zSLaJ=0W~ZZ@t;qFnbu4{nN{7ASbVbzHk@7M@(Lh191o;OT-~!-qR*y8GgjPR7`{e9|_5q1@)coBUPK-))fGpC>j^;x?mXTY!o?bz=&ot9g?~e9PDSpp73_d+-isVFq6-9m8<$(^kAe#9eY$20PC=Jz=e3Xb$r|48uO-a#z%<_&-yh5uA9TkkazcS&0$N&dx9uG%Qp^?oTjXX^^ojK4e+asZo)i+idlsI7XCo%8y*72Ex13KQ2Jauvth{c!JN?D;szTwIF&xPBow%To_y|FCZ#*@3{aC714R~?6kQc-ip0T9W$*blc8pCV6ejf(p*)MW!tm*8dwE-tTO{k;xp31b`J6W-+lI?E8$pRU32f#!1Ra60o}7@CyA9cy5W>H2dS3dX#63@in|1gkHFC!_U#jIgki3N<n<+G@6ZNr3wmq)s(N<m|c*#;soafXT_}Y|^T3ii#wDe|yZ8eq~PD0ySgX4G=U9?K&(+a#%iv1#ZJ2eBVA=g$jKzcVp_wHKkr9G#eN9(3i<(fB8AAuXh3J68*JGrTBS|a}d$Q2ot_x9(voH6mcVfGYItr9?&EXPXPf+EdzU($J|6imU&T0I={*g0xBwO?-5GC@K-*fS~hSMY=_8zC12>RCg>rZjtT?aluMr{B8|3l|M|NW#oB9j^<QDImq0#9jn47V0?t!#4!G}#yEL0AN?QBOiVPuet)lq~76V;c-G&85qaj3sg*KUzLI!<3At!D9J&QMXq~jwm*6k==i%EJ1Ye#l8F=yXF`!k-=y}jJfB)rH5MtUrt(FTA#t8WRk2v}1xbL95gb(|^LgXnTsLgXR|a`2BgtLGuW+@q?IS}N06eH`Lp1H~BzDul^#a6<?bj3zQHmf`HK%ULwT)a1>mJ={4rQn`-HJnK-0H9&*d(Vb~}Dv*iAftmjgiB7LQNiU&)q6)o#Xe7`gm@70R_{?C*AmqTPU(zs1g9Ilnkn^m$)6VrP&J)<<bqQ&N9(2c1aPKhm%Eyq3fr@0+(<C2$+sU9UaEmV{d2d%S`+ub>1eUF;Wz%0UgkY->gUVdl?{TJe#7Wo!Y+~R%i<?3h$3bi`Z<FD7$Jw^2EF`k`ThiNk=I&gfV#;~YJf?uWePOi&#pL9g9x%v9TfpW#<DT9`VK)ph@zRf|+r(?9ST|2;_8+dKj$M>9E|qjv*1&+qjpmxYtvi!Lyd*24-NF>v9O6AFIr^R{PHq;;<Wn6yU$UK99m*JJq0v<tC-i~MNdba1^<8Nx(tM2}N?3)0O3>GlQ}isMMsRA>>_8<ACQ!ym)?oyVkM(GN9_?-lU=FxJQe+8{&8?a~s-H$jHjx=z@yT*Pyh82>5vi~lG`vkRg~sPs`dslLUP@o+nB6_T1>emG3*FK_@qk3(P1;n<=&yo#8I8Ru5WfVpj!HaS840bLvON>UxA91TP~3`-JH}){bt18IdNJX0aD<Kuu>Hv1`iT!x17<Rmi{%&P^e-+Tr}X-;c?eqLZA`9uVLnS>U^NnWDX3Z>P-M)~z>ZjPoRr)mN3oD>TGC8gVR;anLU9J4S=m{=Q0NNC!ub{1Ae!0l;}He88szr~h`LN!D+G?H0>`~VFt43RV9Cz~W*Sd~QD-h(1d-qB@RYF=R8hD~jjf4fx$c1WnqoZ+R&}Ap@~ulUQ4UcDrbIY2I+EglQUT;Hi}VN?{pgzsPqUwfv`9jr$3nj1?qnjp!cffNA1!PsloaRob`)oYUvWyQb9m!L`1oz5U*GOYB>Qo=qMeI(uKTa0jO2XUySO%@S^?U$43r-g9!22zyB(}F4T>Y_Tic2V8_mJt$vEa^A^~JRO&BG6jd~SIl~K7>-I1WF@_O7bV=Q$4=M?9~6HKk&mCP0)YB#_VxQ*;qtFpc~%v&85vNunVNERumJdxQb+fR+Iuu|}5ee}YeT=N#Yl4Pky?e`Zd>1Am}0`ciEk{_pdO8XboP>OT$-G!ffgkh6a4=wz`PN0q+N`a9^h~_ia#I~s)^mZwTG}kv;F5q>xau<vBf@_iJwxI7s2*RCVL7?Uauf3C-3T#U38MjCT=*s9?pr(F#;D8JjYI55+g%>k<sO0nq-^vgqVLK&<D-n}FX3aus_)IkfgxZeuI0AMAwgDQ#lp#U@k2oEv3T4;*9_fwfI@TTP5W?*+iG6S<<1vi})mR3cQ8lC*r5E~OF-=6Q%+j+=GNqJK(w8f(p{ryi{U7~@66*mZ0u%zB>9|Jwaa=Rk={vD(j%(c6Xnt9xO}D&EAV23zAdGi+a^@ROhU5DhSGJt%dL};R=+oEDeQ$8%lx_tRZ<z@u=~E^i+YaS*4l#94;#N<0y7n8h^xc+Iot{)Me_yI*+cRCss>0kg-)XLDvYAxO?Q`#5+|Q<MagrVRd+poSnp1Mm?Yl4Kp1zsA5BKUZccYo+jLW<!DQcMmnR1CRAkE9^WY&&WPS;`|`aY8SSliLKrlZKv65`Tv;aDYD2<EY_Imhu;DGFIDlsNzVR_%1yYA#h?i|e0$vgIzK$=TCq{ch3QxXmu<@wH~#iaWW=`j~w=Sd&Sv(x&eL!>9%%rYo$479$HrWGP^sY-iUq-T97YzUuTQS)chS(?{=Zipn4_*O=SeZlxSmSJcch)hw>y{1gXVL<dYx`cCJU`9?PxJb*EeXY2i{gD4lU%Xi8eT`mab(}J3>+8TGh=Q%CMR)TWFQAWn4AMyr5DL`O!rHbaLyF6{|y0aSh{+A`#HVRZqk~F`+;@%}@mi#MuNa@u~$IoB?e0hDXeCrM3ynBt?ww`7++4^}cPl}Fw%`e%TI_4Cc!_l;ty}7AzeqUv~XoUrW30bsR8pOgN6G%t1(fmISbxqYd>$dM#sURT~BW%4+x2?S!6T%^j9r00E7=sG(pO4PZ?!4TywHMFJ2nH`Ble+y_L>4navA|1+Q5#WgP+XJ*CEB16g^YYCG|<5VCo))H_HN`Ugbx^mZm;ephU)Fa3HAUpT}+;k|EV*(2MmOXffGcSKqBF!o!dECqjvu21OOX20wEEc?>+2>%!&S(zTTWpd~=Czk=Km~eIS7pfCnQ$a3W83LT~oog>+lxPM)B7>t+QR0LRzp>;&1XoGj#4r|DEvVF)0pH>W-tEF>45)*`ZmL@*Fn2M!{a5*-$YMRCB8K&BH335rV);9+GmcI(*te~T7<yG(eoph&J=dyOs2T1-q#NT?1XFt4ISm&k@>CL*ka*Fxl&70berO5y6CEM5hrgk+*fn-$A)Awj|dspV8*Lc-1_BvT2=vQS_b63Rpb2`ix}=+eRj-&&L`hZ*q!DfSJSW6L-#-Y61ALXypx5+gb!5u>Ht@-lU_rPD>!Iyy$us9_jQeR1m~E7l$%3HI^vp#X)%jIg+bxG<NkLmENx-+ouF<xO29fvYlFi?xo{(XmWKU2%j%!a!#v*sCBRHB*b579mQPm{=#)7^nW!q&3TRm)_{QzgzcFyVd1GXZ9Yqcg@zr-&6|g+f6FdD<dYW-Tv+_SEjk4&Te;xQL~(6>sWFWR9L;cZQ`b;2oqhnpX+wZUoETtUZfDfO=rn|uBB=!n*!<TzKZ?u-*Z*$|Hl=_H|<*eE$^zkqiep~jq9w!mGl}7ZLY4Nv+-;;WN^Unr|Yj>)jOG;<9v@_ecxw)uY2bE=d`NW?4EUBYcKz1IO+PGW4-G5Jwib62OWT;A^GP)5;oqjkiqk*KvibrBJ=T3A|t9jvo-H(>uY_*ww$l8oqLz){PAnzd+WaUAFuPq?aIv^b938o2D?!m6fWUl>`fWwiGP345y($rk1a>cEybSo#)g2-1_&hag{M?)Txcp(hYZh!>a)QCjU<J^7P2ta!T?5Dgd~YcjH;~4h;kxP6bVC4s0?WmrGkNi6lLMQaKpGawx-nZkvtg^02n?V4iW*J3<`w;s0EmUi4qEBc~CYq^i9#SWIOI-^Q>S1;Ye0`>(>|&aht1tdu7XcLJ$mhy=QR^!$?4ofcOgR))p8M-j<1ojEpcwkvh>WAP*eRjaAj(E0Z}lFs6tsYmH16inbh~MG|pr#e_hG#fHU!!^6XKj9VsVF)?|rRamfCu;xKqe_9qmW}zsSCaqEPSS++w<wO&P(yW+9Q63fwhJ3J)4-XMa$VW#m;4y-Eun~&~Yay(KNFqKKg+zpeA_;-mDNj8cSynW-;#9ZYHPwoS9rF>*5g`#vd8w`EOtJOkn`s;It~0*m>9y45mis7{wxo@>yL~rymi$aHjac@ZzSm~!VFK)z^C7?1Tzt-R^)W|6a7fxTFrlG7={GPqpbw{N|Ht~)-Pv`Q)k8)yH#9&T3m?x$Mg{s!<~!`#*v`GN)!{dE->=URlptkPpNpze-Oo7O=X}*Ud#lRp_z?nO;+%3|;o?Gv<W1*Yrfc(au4DVo-M^gwo(XOzW$<ihXyA}hX*8>c+1TCd{$poGSN`{Q>sqfwfak-S?^XZreVP60=~y*{KuFZljVHtBbAbUj%6aaNcf0$MpCP{LJ}YyGiAl(a`;#ip21e!S(806enz#9W?}+~Jo%2;}+PNTYG%hwYD&<b{#@(qZTbC?1*?Xq#zFA$>bxF79g4E5P3j$QB8EssqPTf;+^Syp2x^i@IjMyvehe4I8cq`}quATFIcJ7q7`TmBM-Sd|mj0&Vt?&mZsqrdw<_qrYT^@F7Ul{P$}>T@B029HKLoaZpH-+RA|-Mz8(>3)Phgp8afsJfsbVO(fvICwUb#>MB8Vc~-F;eb3EYn|w3qj`<9#}wbHYv)b<X8nvzY4_p7hkMn!<Uk1=42}i1EJLG21!Ndup%cmprf=rHvvz9krn7ba>F#x%%Y0RS{_VcGcg?;}Rn`5s(?nNA{@~$}fJx>Xxn?6dPv)aR@{WWnZ3wXWcrqTN@~^{veCLjj{oHSpW~}7YY>j6GKmt>702~?+NJH|ONYA1;4?pV!z+JRz5IVFWF)ZX6Fi-mWt8d&6!^6a5In__Ru?Md*>NwPEa?25>r1vI<TeS&`wb};M1ik39(a3#p+osc2?h^5nl=+JUru^(8TcU<R8F~_TTw2|vj2WEn^))dYWwxT>Fb?R*Ebr-eWy48TSRjcdMp}Y7f=tp;ef)`94PV<%785Q}$~xwZP9NMponqUp&NGAVx*70i%F;Mvcea9Ic5u13R1f#RLUrg(Ot@m;!@@pI;}sp&0EGOG$-YbPLJu#a$?aWNnR=ZF9nug5J;)32Wd%D-T6FkSrG7(!ne$iW0%Uw@b4iow*w9|9diK|}V!*6__3F>9(km^C1_QH`^H==Vu+^Lw12%s%<{YjK9M{&;D~W0S0HXwBeeIASH)<yri%#IMrq-`hmu2@rHDOIjKKOdx^bW%?pt{=FxK1rlKapj??uvx=F-@5Un7X^*5xD)qr&1NOW=7#v3^|G`9|)Im78T&iwSKL$I=%g&;);T)0vx2{4C_)Hf`jczdbJ_kzE(J}HN0ORtP+M{E1-21Xi-v76tN2BgE`VcV^^_U_Dr-e%l?bfAA%^cuDh?6LjcrW!h=_-X3<!KLkS>_g~(2*hbadnq2$q(Joe971Uz<h!-=j52k{rWZKZ*ms7@Tlwz7|RVug6zUHY(wNI6(_(IWHp0K9aCR0rS*O!9RXp!2%iM6b#>CC$xbwIzmHU<+FCE$6tauJ-~Th*?)DL34dCxc%)eY^B_a+E!I^TOP`~lb^op1v83bWw_Yp1u-En{QLk!z?J0|K6Usqwwb{|5fOiZH4PCv!_{B`1H5P}7@pJ#Nmk#-L*;?!XWd=D@I$7YOzX#c&qbc#!@j`%4lE$3P)wt_z<$nx#SOV#mo&LQ##{!SWa;oE;3fa0aB3tkG73qS{!V=I-u?_$D0}t)k~+bFBsba}9B~8x9SvJj=9ok_*?1^Xpii2oPT)}N26F06JSsQZ{QIzegnGbD-W3rYj2~ZvO&Do?6%cdjrQKK&;Q$0;+MA>Nb3HlYoctBH(G8}%%G<E=3Pr@yaqwY5pnKo)@L=_wx&%}bUN_ag9<{oz;0JcmAOLNtT&!3u`A)$yqJcAG@XnZ6B1zdP7n0Woj1DG3?hs;;I}}$Yu4@_`>sUgsSG^d~!U`70XyZkXP^`v;a-fuOpAj+ATC!S)<iW@myI3#oSrR;DfqY5g6V;MeJK?RWx$jpuE|ZgBQ4(#&_}yIH@wD;G(QF&#XW-!rDy~tnU8M7oDD#&!Sm*o`sbmQDlU973{@%yx{%H23y|`+2usR0G0C2_{iE`=}a|cN)s+VG^L>B<*s_0LL1<C<S%lMvCoJV{jIyhmeUWnltbe}5RHH1aCWc5?JcPY+dtWth57>dJJe=9&r<DOW;w5EjNq!K2yk5J~2klr=NRAmE!JHcV{us@MW?Tq@D{{qMZrPW(qU<{nBip=>rK@5VUcC)U&YWGsts8l<JM;~$}T`Bp$8&P+vQ2=9`SXEBY6$3`$8ZCOfNl`Q|TJ$V-Z6*xeBS<AG<g)&5((Hh%F~wNUt^h<6Gj*EUvmjsrWYQq({Cla(!I3S6@w41ucy_cQ3MF~FLF|i;QV?c}vO981aKQ5v%WdCoQ$x7TzEF@H1O<23FA<oA`^6e7vWsWNWiGS8r~A2M=EDafj)2`+#<&w+Dpw-T<)~aWt$&WraC}5E_gI#IzeofrkL#44W2kT<0-X4EOD>3aZxGIrqEMXuOND3UX}|Hre<&|bFa__RV%N)f%K{pj_6=K`A2QzDAH@pM&hmH=^}C9(@M`U_yLJW2**PYKl{)ifdSFG2y^+IJpJ}0&FX1NAJA0J6w|a#R61YenUl{(7Wgeg7M@=l%L42pg3!1INxFBVE%k|@Us7=)_i6^T~&z0wIFYDD(#kFxq)dO>EjFq>kt!G_**9U@gSB|+-PV0Pg1n2nIq~k{swdii?5*nID*7tp=S4!CCS&XAJ5raE5IkT$aVun9z{S9hzthwI<7pTl<O<zTt^j6PmO79NHqY(pgpEoeiEFc`p6?k_OeKV?tT<Tu?BExU*6wbO<HT*9TN3dZ;l2m4lUvUv*K->zhuqxQPogR@Z)mU+wCM+QRBT&t8wkT~@+HGAZ5EURDB&k;aLh~;$4)m|s_D{&)B&Doi4kNii`0sgJ@D7%=Ki7@i+~Y87ZGMk(Cr;c{C-Z>Y(`r+bmySPq(zEn-18_-hJZE2Sd2=D}v<?YvF=_rteD!?$wK>*+DKqHq|40k6g8Jc>(L>udU`<GSVHmT4>Ky{=cSxa-wuX1scpwIeJ>4i(7}nL*L#)6ACLyMi060%ADW(D25f3U!RlfOPqx^OkW!*?C+k|1U6ro)M)Vva01)wzZnGXDFrvi`Gh(gGCR1m*WvGB_1+-}LKFpQ9HG1&pxdq=fDk4BP&6o?{%ed_RJuyd#330~ld<JaU5Qzrq~UV4p(<Y?s5<22il6?<DWNDnte1&h1d7nzyIn4@w44<PixO<+F&To%)09p!W^Mh^N<18^%3*pOsRbl9`dZ{@_4(p6ZdYlvQzeOY?)lzN$2BV9>T-ZASOV6iF(Af2cY(s@8WNXx<Y#EsBJMf$JeMrSVTGS`mxsEXp{<*1hLHm0=LK2D5Wh*3s}L*ldwn#Y2}_T3k*N{dMxBZ`?2Wj+%B<htKGD;3-9va{Gs<$5-87+NCdzvfzfq+I)1m#wGbrbV2c&Ng!hqZtP7$W$3GI@o}cjj%85U$A9L3$+#Dfr}h|Qh7&{MFCKfQ>>w#_`R#rHqIV>GUw<g9T4ZX91RBckQA+3x(VhfvN*0o4ZR+(-fVUzX@xQ-3&NDdnhYQntLX!5K^npr)=eEt_IqPtS}lY8B!Mqhz`om`ajY8Y!_8{R8+ql`i!Uur%mftC(iS}=UC<QfB`9IgSJVekPz7@2s!(YpJ(j#peF5^{qJ>z&mR?POL?u_Z<K+KA;)Cr@ZjzI!?3K=Xc1b$UcJsaoLFg_B4~OU!4+{5K=FrR#cbzl||1eAVkpO^)+$Cga$3iNZeA7FBb8S<wL@rx#TZdE*YnT_i!u?fnvke3IB|-xmM0*eUtu2FhxE9nC<Ua8_5NU?gl>wcYVzi0!Uij^AJ&d2)CPS2%xgynPhtT>)I5`oyYCsqKrVo}3Aco#+3-*cTe+rHKoCbthdvIU@=<tBh@%;Ujk8lZ$?f|&G1#Zc#mz&6EB#_n23V<)xlYB{y)%n8lmq~D-JUDQUH+LWPT}08W7Pj|^#8sp`tBm>FhXImi?|uAp1fcAXj)c<?O)PbdaPT7Y)iEb1UEzb9Ui43CkL($ylrAUfMg<7fd&wh<-C3@7%7Hd-x2;Ci*HPBuxV6-I7pXim6$Up7+Gi!XB#T;8KqzedU|;-~hsZ1BSOW;@);tI|EN96p9>pL(vRi<f`=Yn!42jlYl%Zfsyu<b6cC!j@y6N@Sqb+kaJ&2UIT7w<TX<3n7;J{BCY6;SB<9$WM#adR?EqmiEml&peL|z=ryQu4NMcCvL)KzBlS@12tO{uX}`vXJV#J|6KsRuKhc^`5(i%r5L8chwio9Y2y?$SJW1~wgTYjgfP-7Q9`otm0ZKW9<%Y(9sq9rhG}^X`cdT<IRok^q+c=7QoP^f6mEyuo6_H@KalL>Q7h^Q#`V52BX-co5RXNpYP<j(%3(2WE9IyYKJJW(jZ1B|UH0YpME=7L~*0BfHQ-=z#(hB>3tt4c5nB_q+?=QTzv~xc%jUGKgFJ(UC7hGkM)t20U_a!3o8WK@TV*yPx*J$Ucf*y_|#9d@7XBAis)-#6-J6RxabH9P@w&B(u&?oP)RR5%RBz{Xl_h^|F^E4wIJ)MAV}^LtbMqHDWFKk|zFe&Ao)Uh8A;B$Hd~}2K2(~3uM7}UE<j;JP;6;H&$P+$OYp5HK}R<$oDkjHnqv~a_4r}M%XuK^;6kvI`xY`z|;Q3Q_G;<O^A#xw7xvYi3^##9!F?(D4be;$>d8wRRYBa7t0?0o8{WbNBB3*$LrWe*~F=OnK9xp$9Lzp!EFezWIr&!bq{*vT}a#O%;|xa%|Nf*%30e9d5+FqE2iJtMXf(T(xj`RO|gN|jneyweX5HF7quiqWTgAv3;ChkC6NT35ZQ(_=s7@+<`W|Yc<0Xe$NtKAP+O<_HFQ6pKZ3Tz<}?ctW-PehZZUZ@bFh2RpZE;yXt9WIx;|@e^cE;Q^{4|%AI_r<RC0BsNrLPRxV8k9Z8anVi`s54b9MtSU4NV<aGSDL5w1O>#D-&5qjTNVDpn?9Upfj`bZJ_ZjsfYprdalls!{^!+yljuB(Jazc4Ij-kCekUmRwb1_8*(4C&Ql+tMYTMnx|z(wZGLA)G(?S&e2MM(G_Gv;P)N^sl+rVSs#M*qCx-HC!+hGf}&$`n|lkD5{ZVz{t}nuQGPyMCe1J6KoZ7UyWU7#hydJ_Vn*|>oHzbDuH2Peo~xBQo=bCN*gKxprzn@E=ZqXpw7HUEUUn?YW1838HJ^Q#Qcj~LQTc+Lij~0Zx7zgpq@<L|84?^XkiiP=f3o<W$D_QUVT74tN{gD=zj2-_9Qb1vYjm2BkLkgeKuy#W;vK{=iPbJh+%YJ-BlP7E)4(m*NBHGp%CikT)}MTRaCYT$!QTsYh&A18TzD<X7I5t()9-feb<)wvU9M0TF74sF)~Ut~blgu4Vg*il;ZO@@b$1FykwzdGMP^ylyMkGe*dGn=mIAGLMlr&i3hk!aqk3iUqTvZLY!sxiP=Qh%T9(BmtSwsq&qR#Zi5<d!fUV4}4$_vxu-pkk@t#5y#ddqdzB|Xs5EV0}pw9vFB=q6SBc@f$NgaDfx`adp&QDy)xl)y4D+Z`uWk)&~&!G>5?2*M`_j~Vzmnuq+h{Jg8__X1q;D<m>p~Grl{a1G1j)Wg574}yG65b=i2E8oE&Z^G)sANI3lUa_VCJx@X^B4?%3vKB5kbGlZc|Y!K#Ih+1-~<{E!TrI29E)Q0F~ayqVfU+S_8s5dTemT3mkDe)uDNMjS%~!VlXkV@)jQTxiUEvZJSpud88A(=Z5qflTm=jnvJW!|rDTDUceif{OG&yU9N6%0ZJP1{NAftQ=B}RYRaPWid(+LUClFU{cG5+mkJvy;wr|l~$4p>2WrEo-MsL%y(y*X2ZrmHwqmSvPztA;%Tp=7C9Se&z&Vf@yNluMTSbamP0vhItc`|`>JQXQG2|l_&tCJWjy*-X@mQl**n9Xno@eK`qW5A8c6-u&fPNMH=<9=m*>PoB(U>rAT<|+TWGPjCUO3n#4I><GJ0RpK61ot(ze1K1-$seQU3`#o{T8R;#N%WuO)vJ|mS`0IyKmvG^AV=>%KyattnL?Em<wlTro_<_mc;V9gx&!^{U|7P@98ZK!ZP%Lw1?&9Vz^K)wr7Rv?;7VG$#{yUqK=yl^-$P^w?WVs1+fGkZAgUx#l>^WjzKC>~3tQ@k&l@0u_{B`ty|~!9zO@mw!fKxjNA3ZNr);<qx}m-rmvycK8yWyS#+8CoBb^$Cf(r4~;jL=p=_N_JwdhmU*!hVLsD($!-JUiZt1&I0mF?yxDZke9QVDSS_mX7=TQ}lKP?uJ(XI+QO<0wZ!#l^>t0-fBE`E2GF%*JO^7`wV>Q%^zudN#kXd(yK}w4n{rSfou8q)nc9vTwAR@1spMGpjk0`jhaL7DLc8+cec8IioXsjH|V?QC50l`~n1LGeD&f{YHQj9BdmIGlB2q*xPkIE=0tR(%Zh+B)`{Vre81Skg!K$Xwtu}aSA29!5~!V5G~S!6eK**03H>@2)ierwN}DpsChdmr=`a9%iDf(!_n-BT*M&?94R&$<00J>^FeYwv3fJNyavQv`jg5#vM!X+X0KsT42|~Uh=nS!#i~Cg?G^4@XBxwKe5LBx>cHI+mVU@-c&Z6RoS~`F*yV8kQrS*j%<=Rh$;SubDi3K0lnG=RJ7rN>5=-~(pL}Dzg<#W_C-rLHDM>AF!oIzEI(F!CM6=z){f5}8hxVeq_H<X=a7HP5j2HU9$}>;k0Y0%G&>&SL8daGAmE7SFG^)Ng--N=F(@sanI%?8?meH7TT3l<q6MwMH;D1dQHB9}t$KfjPdX&w5+Q&{P2&Lt8^q#nyEa%+xWwrJ7S1zG}a+h0BF3WJO+MI`43=u@wL|mvLyUxlztRZ$;YIHatzk6P2J3APCqS#DYk}}EY^H~Vp8vmd`67?LkT}BX$A=&`Ajv@Tj#LnuT5=M9O!P}H)AHmW<3}ZJ~u%81ICDqX({>bw&W*9<(rOjFp*6Z^Zi4@GoDBuxjyyIf{px_+X0<;7h{uI(A994#C4$8H`4BkLI!BCK}y&V%TsD11}prjzqoKI5yrr?QZPqb22BWg&<|0YGu@*Ty_QK1loyy7%5NPVqhptS^c2o{dS+Ddg!VtXDo{?V-}OcFIEyS)3^``5`lf^pcM`p6BopdZ)|u0&LiV$0a%ry2ysr_#jgc<|hk2mFI3Z82Q3m^7zWU#W1L*_}F$D@@iqph0t6&rpOE)F=pV(zBzkN~4B;e6HQa@139*^L{*M3otlS@S>-Jl}DaCoi05ff<8dPE8Hl&y%2n{>SX7mu2>28M6_kN=$|OEBRIE9%-UE9Hq-~xq#dFJ{GAjWOet=ND46fXq?`(Oc5qk050>!)vla))0$ld$TUG38vGYz#!6pvrSACrg4Tesx3N}2Oucx}{_NQtAJpB<iyay`{mn2nfC<OEt?2yHeGkt`_NeWe>eG3jIM?i41_~G)=5G#AZVM4K;6N2m*&Z8*YS|v~o_#<EedD(VYkOhh%1K5oLOcNZMG=$d}<y;OUD8otFI<?Whwd5@igII0HDe6p?@^PvUzc4^DhI*Th>WiX6+bA?d17Lg++7-R1EuG!bc|9}l5%ovFrM<#lc>n~^$CsOQmlZ)*`DaRa%kHU$UKV~z#{1SDFk~tMk1IyzUaVM1YC@Fb-R!v_rC!n)4}-3+cjeOlZwWP#@biXQZtN$kUFHt24y7RKj_%9|BtJoMLvQ@|8Gut?&i&Rw4i<fvnP@sdoddk)mWGaQ)jGKQ8Ij$o7a^tMQ2}#jc*y9Qfv1Y5%+Md5cw@IjO-)td_frp>c52;fX~GOpkP|O_n{3$U{z`xoH}WYjuOD&KHCwU&{xAReIz9@gnootUk&f%V_T7P3kx91K4h-3xj{=3Ig;k6JblgNq7VB%xUYaEb<Rix(0zl?4aBLazQ-GR{ip)_J0<BaG1UePw?uv$_R0vF9`*A7tM)2+7Ia$9ssr~_D^{|T;AZ3OClaU~`Y3DjQcV??bEWe4zolg20)zqg4QxPu3`Lf;Hf0Pvf0TiH?(8sz<K~V++Jz>maWo@jwF{(Iwgz%p)k0Is3+72|RRzp__2S<f1r#Ikjgrk`~A-H6Kb(b$<FIK3P-IX3BY)83uf%x$Zei`vkH1q&M2};i;)3~wa1ftLerV#k=j2LdRq!JtaA9SHg`qymcb(}cZrmiDHSI5?1BD;jZuxd{eYL@9u(ONPSR+t6C!!m6;5~qB};tmK-t8$vi{SUMjK^Uuo>_w=#p@O2OXv{p2sb)B?d)Y(c2|%V0RT8L~0tkIoLP{)UGlJ#Dz>*8+0N8_;k|B3Gd>9)D0FA_9;A?ADm&d!2y79Lg4=7*h?Fx#>^+OaST4xD5(0Rj~o|z+!PD#wel)cX)h*Mj_Yrt@@vKsxgC9T-VdXY_rz!?iEKyjrxeRJ3#*rX1wxmu2rG;yTNqO@bwo|>;rx9HdiKxx{0@$)r*i_!_rm=f2a+d(jdCPqZ0Y<mCnh|mX%yc4%S#)DujD-VMblJLV__1Pq1S$!JIZ_%Ex7X75edR7Z_B+arOrGJTni_(tcwp_Z|nx{$L_zoYcw6D+2z)4Fz#u(}Ym)amEED4kd-67n`1Fo^wyp}`*JFznodPQL-KO07g<Xiz|*VUi4U}@~F0=6~@0Vp<E|K}Qtm}lE&Sx=;TYJ_chxU*y0)Z4suoogiz(1LCOA+U&5O)UiG2d4aK$sr`N1K1LRC(EQ8Qe59G%cvm8gS=8!?gi*21FU&vl1BSr*egt?wZ+UIgY=D93aLe$4q*ac8!hd#g!ZfWUX>7M3;tf5hJgndi(ysmV)bx;w!&M*Y(BIGuhkdy3O^gC&77mfp!kY)N!!7ZFN{#uISEIZ9@e=g_!sxj<(Y8AM9fNG#UIVoxrsT%`=g5T$9;7aKx14Xtw{qIMtNGDa;is@071uCC=8d%YVJ0=yi<1QqbfoO4}_*qiLfd(_6xnjM?f#CQW@Z+8f1!31GY@*+a|VsAw_id%4)G1=-c*4ZwwmUJe-{cjf(R4)ZCHiOzcYIv<1X9#Ce-5N)aB592LEL3ZOLtjD+S?mR8aVRKv&T5(ho;J#fw2_vl@JdQqx-34@E(PQskgd<)8kgQr8EHRNdb&zNi2o^nreWPAv2<O8jN{lLGsX#*4+i01ki0TA(Cmoqq(#nUCUr|t-JLYrj%zj8M)u;I*?gcAqNr?jvabM*PX-mYFGi~^mwcAhj^-&);_m}J05@+f1NNMSfE8}Twd?m#Xb5X6HP2*o_rVE;sTC1CbSYzaak22-k_zk|N3!iEn>e=AZ}Smy*WjL5hwd}wSCgIm4dBjbmNrKklIVFyOmK;{2;@gbM&c8mahcv%Oyfhk5XSndV_vOoCFEyfGl*htF8+N}dvklW<zG^_nC!}<@SU+aOS4o50@Bb<?U-@HZ%d|wiG>8(3>JBd>}q?vCERA56)v9)$X+>AcfQ-VGt)U5EWITInCpvUmnu_1X;R{JA5D9VWumj43YevhgLnd*m|c{oW316O;Z33$=4Q<0O=d(}q22e6~#=P{uAS{a~?pb5!c%z7}s(41tc{#I`Z*9kSSI~ySDhv38KQ+j1t^hFC0(c+re8QWvhXIg3t&*FIm5HfX+u8v#mN#Qyw)WZ?=!p^C3Ld28e%*lyC`X8J^asnM+mk+QEa|fy63YQ1O@$xxkk#HfgDJ~|fSJ9f=33UoC4CcrWS3u#kD2xGf%cg)#=_;4eyVha^{!UstR1bU&mnn`sgbvnEU_sGOcRJ)7<^nzG`G<+H^29s79?Eq&?PO=|jj<n?WtVhKJG$BZ=U<v6P8MZ*S&(ImZq|w)J7$5c=kZ#>*e_T)1w{$Wgy3!uIpkcVO<1r*Wz09ud%rO7>y*NW93Jgwb3PZkW@<)$Q3Gsm1A9Bqi?R<uLv8ft<g-Q>MDA-4oHTK`VWeb_xfK~PH%doaI@EPka5#|DgE;)xAk`4&1PDYo=ZHOvxL@!UXC9RyIG;0zuf9XZGnQEQY}5sO=k4%w>RxMofi0jklEGc&a5GVr;S*!)6133>N<&`99}Jgb$Qr>0<y2OHNPnI16nwLli~H!0Z%9GeJ~sC5z|o#r>r56mXQMP?N*_bQ7^@yr$^0QUThEvRU=cTS_@X05#V1yonRTfqY6UIk5tbCTNlKH1#?*-)wql3<Qsbyh=K>UWLhVO*R1Y7}p{BxkfaTj<=`7|LJ1ja0a<m@{D1jrydYEhF+c<GlVcM`4)I@5A^-K#D*RLBMRk^9ET-3VjWaGKC+cth3M$OsYs5{%~XXDd@PNaUfI21Dh-(x-GB|D(>Xrj`F8tjOQm7v*82w9@0E93R~paxLZq~CnHpYs8lm}EfKkeHIL+YmdoHghL_;3UwZ0bHOze+zCKM*js1hhz5Qx!yW_1XXGzAP3;@so`9IaWp#1Rl-ALy;9^oFH_4`e+a{Nd|5(r@11h2#Hfk)vg$B===@?EyGd~LX;3_FQ^_Ii2f1RH04JS2zl5-w0N|Kh21|{eESBA5oGcy-kq@!f*Jz}u%~IoaYYXk={<)o5!WiX@`Yv7FPVr^<*=J#1DfGQTX8jV!(e!OS`J%XC^pKi8OUcB@Fftz7kJOW7M>9xBxx!uK-46gY8yw{ay3UrK<cRxiLA8c&%9xqs(QL&y0)-j@VM6?rKtBeF-@JuJr|C=`sZD6?#=i>9WQ=Tv0clmCjB>TgoE4nNExD#7o0~on6b^>B`GiEa(Sb@Fs5CZD9>*{+Y=AM9ne0*G0NKceIdMfl##fsj2J?6w#V?up8mQ2ZaLCUm{_H}K=D~X8>#c)(GovGO({Dn;$w3GJZ8dKY)}Q^lX{kuobJz4D?WxK4K{2wBFByTH$d!+Rtr-(pwxxfhm*Cn*s)t$k`6-BCN?qIX`jH#FTI-#bS*6Td5bdT6ncXFYs~m5t4rRdSn;nJ$MEHADEm6L9o3J{q^`N*WZ<@Nuu1ZC*@@j%!z)Vac03PT;-?hcs`fkU3tU86cvg{K;Nim?uXO$<RAK*hTQt_>z!E93@((up)hkR?V9wOH5Lkm?p$>Plv-#$u!FyHgPg|>~}D6knl)5*fgry9Vfs_@CTC=LHFX&*9466v!xo4otmn7bOdMhj%J#}LfL<CLiCa`Wh_cWLcVy9;6(B)8@lxpbvp3s~CU_%;|YZ-JxTxRyeFiFaDYeYbtI82u#}6cDojx^1D<&SdRX^pU9_c5I7oFgV=rEdy%2sy6egOBetb-Lsq8`CY~Lt_Z!%cV6s!6>V^@Du?Civ10e+L-m=_YSE+iLApZicKk+=vX{q2BhV%tx^X$P15m`0<vg`;Uy$bR-Oh~ePO6IIfmU77<YCh@k_MgqlBNDh{;VxIP;|qm85UhL;BYf)msF{XPjjK0tg>0;LO4%9noyp78Nzku<J9V0BF%%y#9gK+pFPXEWE0@8s*wC>FCpoG+sN5J2nbKY3W1<Jes11cy|?4>ySHk`j7CploKh~f!O#5h+IW~6<EIKkX?xTW>qK_M_Q7FaFvj|jln;lFtag_Wzb-(hf+|qX$WsRWgI`4jIGk!vtCENG6@M)#=h^ESSniv*)_Q{l1*C}G%KM89@yrPA#wg&ZAE-<(;kqR_0y)Q#zqTP*gn(FlF<nm>4Itd7SLa+pi_QKMC)t-hYOFXW4Q6a*?gdyK?JiCM^pFLDH5Fs}G>Ql=jowx6cbttcJEhjj+LYsrlP_K$`py4Tb93=*bMziWKlcCCvr2g3HwaCZpWwT|1LNagI5?Copyf!qF2qy#SnC3{N8^t1Uw*CZ1NuSNO7z7l9)#26yM6iAK)1o#dspnBe5#7}slAKrJsbR2mbwRg;S9|mNSf~zj}i+HcjdP!4=N~14IO~)i#t%#qN553nz*AVk0DYSMfz@L+wJB;5wg`unR)#nk^8<|VB+yR`fZo(%x^)>q6`FL;ZbOt3u|jd^@TEUkA<g7jEI)?ZezeB)b<(OjoA##zi0!{2k*rUFoVMvg+nr~{T7S~-=8LoRx~RMD}2_r+#MB;2;dZ>KRr%9%;gC>HZA64N|k52@3<1fAUggHo9ZVrO4}VQ-C@R)loUEz_W;uf-R-|F%>4><gL2i8vc21dNoEqh)|W%CqM_R^hfe9WM9T5&nsl4vJ}hQ~iwKNyJ{B9v;%H>l=5K!LgBMKTTTG6cPCtNAopuPJat0NrF-v~t8&q^Y3jeHPeGe*2MkZjR<qu5qEF*xtw5bGD!)YYAlt!+NL{fw;Ds0yfgG!$0k^Rqp8{$IN5I-|5`I4zjP)f9GQz7!m&1>rm(tpuD(789V>6-_gWky0;YoR8K4<n|B;(ldLs@BL*uR#n@yL$WqoHynpjAdR#{Bf1cRZy(iB||Q(;VTpQ0+CC(ihDTHcZ2k1l-X2R@qTP9y9<k(4r?aW@un3fqT=L0J$N1wGi3myMX4nJo2q#m)Iy<BPkay(w^<hOnxIUXzyR^Vl~x8#X-Bn%K3Tkc<xB|!g0PYynm$i^lM-;68Q9g2mztvaQ(Y~qhRM9taREMt{ABH|`Q-ALS^EPXO?iY}^#%nT7DE$BL1ETC3s(1;IcBsVpf3thLE>eL=Zc^{Y<+=TmOD1Cd}thaL<Bv>^#qtn@FMeZ19eol0EUh8Cm1+`qX`Uc(E=LJRohxw|D5iIf6zSj-gX=jZG;sV+2<bbn@1KiowB<Vr58b_9IZWN_Myn-MTlXcz}+RG{E^-ztK3OMi5Dos%=V=woAHclT?-jpFBR8sXVcNYkprciWv}Cr1DHeu2+`3;26%eF`Ec9|^#Y|!(M|P>cb$90Ah4(78gQ}D<nI(dx4kqDRNd>5s;s>oO>48@W`0z{&1@)yOQjy;Xv4<*OPgpZ>ycWzEV9=Jf-O1@53wmO>zNiAs*#yIXDEPsnsm%UGFoFKFq{kGq&w5wXK-J8V<M3salj|5qQ0*eDxfRNj%!2MN{bfiMk+jbZ>E%%SSMi=KVre*q8}K(R3(CvQ_w$Yk0Cl?utDBIZY#aT9IuwGi*<WpdMmT_c&86$ZbCCDhN%gEO^nteny|xmkEVq`MZAq0RB9jQq+-&=E&|_(!Hp*#iA4I_Ob8>B$W@rILtJ{D@IbBb#Wr(wNY)BVy`}HI)3Urm>l-7&q3?ap0@-=w<yI;OF)OMne6K5ha6E*Pfn%W9fjZ5d#e<wW08T9coD~6n9uR|C#x-(;0JJni0u~RXvW2-35cmF0U<^|hrx<x+y}&3q{|ff^r7w2srcOsD&riA3;lLH|Bgb&BM#gY|+RBl^kzFj$Hm0*j19VDoPjI&PeaCFrHEnXIGT;~YC^w>F5zCe8e^5)8_S^zRnn8esgB*=Nt2I5@gc;;H1bos++@e*>5n3NPgpSLAVS0sgvbG~Vd?S87a|2`N0M>pbLEDntVMOiW`~DmU>KQk-EFo_Btrnu?yPxQR4fI4*qa9W#U(YqKP-$>a5sA-7x`4*9Vu>ZGQCQ0XzjB!<?=eDHZ#SKDS(ioRl{8SsQi_}QCw+f`+rK=6?!tUbNYjmH+1Qk?)Pnn1OQ2GjRprf0VBh<<0KX;L>BW*hLn|Bl#yjNv#fc>yXvFYkL9%r-xtU3!F0l-fB-u@ag~J772giC)H^R4ya^$mq34VaAtVFZam6A46AhP+&PL`#5#dfG1Z?Ae?AB{sh2cnXZ+63dO!6FfmaTa3(ds8qJ3aigKf9ql4y6AIRE~2=K1rq~NA1PLb;j(tTmFAox(?wqTBh8}S3{Q3BtIil-%HUcD3aChgT{URIx`8u!6EVk4Y-V5c?C!wM#Gm!QE{)Vx6|R@s>BMb}mlQ04D~M<A_dBb>IsUpvW--<&vaE_clB{!zkgL?9Ds9_EJhC|EaC3rAy7KXhia$DH11(HZmH<R?iGc$qvV*ov`Gu%BEcgb8iPyv;^B;ulwmDK(A9cN+o}<FESc!UUtdvvE>??6;+A+rqE<4=aI*?z={bP~4h+0I=>s5f)lB`Q`sjaeoFo^nO69ZbyB}Y)J4ip(>ZM^RLccOR?7=@|?p~5RqkB7Q0p~np65MSbk@CI|6rorJm7)wwBL&x)#;!C0pP0_c!FNLlXSH}mIfza%kisi+>#g?3x@B8T6W-l}hU(h_Fo*O(u71G>bo~O^}m?Cd$kz*-K0k~D~Y$g_}DhDGOuqN!$W?vAZjJiO{t3A6Ttk6;~B=5n&mMcEU6|`O|CzhM$i`Kncbie@eHGpiR%aI3BDHR06g~KYde5@K)dJhC_Le8c&HWv6Z>JDC)=>;Pj%qA6*k^9aGD#7G#MWLI;Bks8o?GZsNdATYCMWSt3-7&l1AkM@ixrvV08~@oZ{P52}K57$Kqovku3bPM)9KD37WN0@JwOr}}e;6B2r0+-k#mP!~Q;M9Sp_^+jehIP9y^tlADIt5Zl#5IAkb`!DMP}FLb9{QeaCj^dDlU8;75!a`W8EJwuse^+)M_wq8PqPxzCu$Yzm*J_!ssUahSN52*4034+Cq&1Ge-m|AYs_QmCo&G)`{5^YoF_+fkx<$6LWW2W8JQr8W`CJqJ##qd63ZRlG;Vx|IQlMDaF#?9&(=`1@N>q8QIF8Z^0Cu!+`A%{R~+B-zBs@P}4>`Vp+>~ju)eD!9QQ%cpjSB_EiF_D=oylb-SilOij=@_R+F3z=S?iwC10bAF^Bu+^giIN`#DP-TdJ+4zy-3H|+QoWITylxb4a`U0WUoez5C#r|7a}w;Au_eGfSR46gUI0#ud`mA&z|^Kg}Y7o)jC+w!Y5ZXvZs+b`oGq&ujpT@ZG|RqkeQ^wqVVtF~aO9;QU|KC22DFQ8uKhG}8HLZ8E2DGs2yu^{?{Y!B)<$NF*}E~U8DoSUU^GlM%)C}Pl|+6~_`A`^CsYV?js^9#ms_B;T0ZaGorU1%Iz_(zdw`!9(A+!PgG3x&rDcV+s$Ow>=g;d|uH&Wlp#RVQ_kD3PzUKLRNYzK~T4Y1toVevJ0a8HpGO+KAYpw#)M(bl3qFUHo+Et)X>=D9z+~WmIgb%1HUY30F{9b0QKzt@EN5j3zNIDzohqw>j|4mvLrBc1_}*MC#)8D`-hI0<&V1w!?Z{LK1Tc7RUle@%M;DwI3%NeBUZVh<mj0s4rv`n4&sJ6|n@m^!zjG!)WxTYTtT`C5Qc>iZx0m+2{5_Wief{EEDcohPx?asn70!#8r(Z5}It4gqSx{yT8yUwT=Ue#RCc42+UhN4~O4uwvO8Io(wrwYaq!ZM>8?53p5ThwYyiRlstpZTfmE;eIzojo^fbd=13lVy!r5gghNpRO}XOu2yFJ)x-D946XR2sB{%+s#h!7{@>&2bq$L;tpoe)00K!@WDB2;-0H6+l934g#0O)h|zk&a8Zj>h&T-N|cO4O77TXyd>?dWLQt4z&sJKX`~b#<r#-1{029bH$od&*I$h$@~=&hy8S8avl<_#ano?<0*DDSqTqrJSw@_wC$C1BVv{S{=e_!$m?6Qz&H+Td9XL+3M;Oxt?Gdo8kFE7o%xjR+d6U&$p+_`GNu9*}4mPFUc0Kmjc^eVAuh&X!v=M<uo!HHfHOiQX-EQ+QH{UHt7COSFnxsW4CcaEoYKOofDc<tw7M#hv}E5{2qBB=K3o?2*^Ch1}FW7E3$U#56*l+M9pm(+mTN2$#(CxN1SwrM0aO0yIQR1H#EiB(9`%v57x}WdNml6Rv!%gbaZIfW#g`JGp36=e^~$_WOWdL9;D9>oN!Hu2(&m6$G<LV|D>1=v7&2N@h#)$hz}$hZS3ldq}XNOr4h5k9NE=Wrfp1c3^lU_J7ADG!G*$6<;+myqqtb?z^x%2`wk!i3(I_suX^lZ0)zk}{)!ly(sXn6p1L;!$?~V!zWT(zm#|dv^fyNUH4anN&fMaI<NVY(<r9o_04h(=4Ji<la{v?o0BrvM|NsBDo1km3;SU@?#-JxpTf1{pQc_NNC#C=ZM8K)X0NVi50N0gzVK)2v=DTwz_p`sp2vRG(hPS~!9+B>Kv7D8zVY@bG_0Rl_<{)5<uKvy?yOdv4_ubZ92n)^2eEa7vOc6LYMPzS?ts!s4r4RORFAi&ppt0lU#@LG7wlQ{pJAv4cG6U(7y@iIiaRjXD(i7dC9n}L<Me}(V=6U@bCRKe^cc({Q_nPh3aa>S9T+Y#8-Us{U>%Xtg?_Dtg;ylE`3@|ILTq|{1J%2S_x!b#-zi-N}^-j$0{JptUkOUHaI-8dT(!(+z&BKH;=EUZ~t`C-VKB4FNb<e5qBOR8I=)xE<&E^?&rsnL{P55)oVoIfkOX!kyG7KF{xi!^OdZ(o+1BL(1_jL%%@>EJ3Y$M7nmz`WoXX&!uwLyj8vsM$b%W6WWS!I=BsV0GHs}7LmDytJ}ld{#cRmk=JV(oOxn9Xp>q-*9syWR(Z=+<~ZQifTI1n8LPs_$HPufx_U5f&X2A|fFgBU1_mLVJY|K19=YFyRuu{-BdZM>^usLt=)p5-gtP#?Ec)KXz-LDvw4X59^qnE_DJ3mn3DYihJq550?E;-<(nwjgg2A%w!^Kqq&~>)TQT?T{~SjJeq`UJTJpLwf6~**H~sB%hQB91{kMZTl2EW#pNvQEfOd^I_D@<y|@&&t@rF{T3t4NV;Ym(jlDH>Cl(&7PRe*bqKz)9+YY(txcJvFXUH_2O!L~k-h6sc2oyr!)aMQeWkvlaWu4a!8#-_O!4^v%k;fuR;B?$4T&>}x&if;-#npa^8Mxunu|oZpbJ)rL7g8ExEotVLI30txu;9;__#zsXN%bYx_yJC}w}gOYOf-M&bNQXAWKHJ9a738zfBt1{KJnzM?<`?3*rb<VkFO`!o!EJDU(}T{iD%1Q$nF2nJ*l!Uu1cHD+j!knitD>hUP>ACrp>_e)A2Ty(%xY#9)zru9s(a98y_Fk2ler*ZE-^gCclEW_uJj%y^ZSarzN?_Bq&Tmpp0Px3x%i$-WZW&7F3Q(hvwi8-{^oN2gYRX#a-Xu1W3u{gwI(`=q;;h!v3tXnyLvUz+p!tiUALPcZ|`fo#$(Fnylk-olRu)SA^ND6Sy0pSxE|M4a1TUC=v*UqY{~9LI@@70SlPYaRP}T(?`f858lC?z)o@ESc>!Vtk+NH*O5O;-OJ~V`TH5^DrzHXZTNi167JAqwu1&qh7NVo9b%>xc)K@?);OO&aU6jNpQS8Dd0v<(Na)C2;TN_muBe-th#GQNK1x8DR&K;<^VBV-r!qJkx;&S{AJRnwD^ES8vv>m+>cf^=#!55ypnZL(=tU=`{Hy~-QqrTPG>1$$p?14BJ+OL^Lp4P)J5EPuj*Lf;-T-zkS8=Z=LNlC%8aR@c^L%LUW=iA8Qkv=ojZNvqQ_e7=Gt!NMK3@EwYab|J0d_ne$Ttj}F}A*sPni7Q%+^;2e{f!%4I;4gGt3^Y)j1$f{%>dG$(W^9<x!A{;lT5+eX=SM>qy}iqKXjdfdJP?&L>-RBPML!M}Kwfy-QDspB^S!xL1K)WYH68_wi>p$j($KG%f>6y+v|<MMYqtxPs-aA{5{e3^5JIUIH#rtiiTHi2`daY(_*)gAUDrK+>q(CZgCMJnaF6R^e&AA_HkoQ6r-fBrSLg#`E7ma<H6<(2XU>hp}B|cEDZgH;=^t;bB3$*i}7|vxS!txdbAqSDJXLF9hW2Pm=Nx%Zj53yAkWCItJ+{eEVpD7ag%3@<(e>#0trI2Cg3xCCPVm;BnO<AQTo*HQyTz;&TyS$^+TmK%@S~0<#s1xNTvPO`;$N7JeR)AU|=O5{k#Sr_C=y%TLskzjJj1XeQInCr=0?Xc*M|ABC_-XR8VaUOTf05~F@Xu18~oEtJb>S(IZ+O0=zSr(F@7voPLsoGx(xKMe>)d?E!!c7dOveoQI_#c+;)4tU57e)3i^nyebJ`(D;gMhTd?s3!<*z7tf|W_$!pG>prq5UUhowU&tdYF6MXkZ6XwWE5K#c|nas;Ko^mmH7ApW)$lSuTH6hY>8R2q?kx<_iW|H2}#!uKUzo$Ev!Q6fTbCQHDdp@$x<tt7N!pLxJ~Vn-oU-&Nc-j}xR8Q_UavCTTsRr+!g{!DfW!%)Fz%d~*+QSCG%Xi1G>=^*;tY*o$i32q_ib_Uo7!rvv~}>PYXae9XymNIL~UP3wT0JI4cycxuia6vQ?GjdgZ^}0;9}5W{|TTC6a|AWVqUD^I9uF(w^%hm=$Jd}#>7^%ySmG@)OQr@6frN)cQAV&m&Co`x+vnDV$nb%r<1S#Kv1W#pvVv3|BxvXpR&PP=pC1m3Wssnb@xLow$U{GC{vpA@NPNSSkdg-%`RppJBRIKl4~U(8y&?9e4F#YhdymPr5}+&*`0I~*SDQbZ@$b)>noipAdUr{;AV4d%b`DXqxBJ02+O0_c<AM}>FivJasT|U`3;tgqPaEYq3p8;PEvK~=Bojr4(dh)SvarY!Q_S7AuZ}tw7_ID3aok^e69};93c^s`meHKkij-1U-tt(=}*4zyZcM`DzkLkL#J`JVq60=SO)L{X`oWuRm`iZLNJz)m0}$=r%*cMT$^UaU5?r<*7O-IRCqgrMkRGdl3-7lk&U8dUrS`|t+;Jx^*0r!xd>1g^lel3Y)+o5ro6)F3&^y-eQl<1{yaP^8U}CWk&L4|e;fHVr0pX>7uR_d&iB}F4m*n8sC~sJ07(I5ZZ_je*;+Yt|2H%xr*g4~1~3>QFEn^*C+vhtSg&s-!skM@eX!atF^7(bvZIF5vN{09c17d>c&QmH<Y((SP^zk0_X;DWe88_Fg4QR=pY3u7-nAb2$e`MVW?<Ef{E+I!hzAUG>=;SvN&=is67Ipb-<bRb5+=Nq8F1vfwIgk_((p0287IBimFOJVvfZ)olK;ZXmDLhC0PsV#IkQjwyOZacmov1=M2bJ5+XZ<5<SPmmE7bDdj<`sI_zw|o+;Aefy$~m2067C;yE*ozvSbBv&jx^P>sY%b=H)hQhd^`s#|r(2nRlQnrk8y}B7vXX@-dEM{;oN5wuowm3;bIwO5s27^cOTJkxuv#9?!0-FG&vg|AFE$t%_5h@}q2-_t+*@7{22CX@SjUw_5ODz&a@_CI|9bP5_`3lZCLI2xg7H_&2c@`~1b&n6tqDrcMYch|A@$qqMO~Bwk;2o`3!QDmK(0@@2S@im70D!hz-?Fk#7g$b59t8@eiOf$(*QU?K`)s4_e;HIjg&nvfK}iIkL2FG|Q#pI}60c1!6o9U45S`UrFZBAW3KtoTD}T?u@$ZR?Jkekoy6h)KpLQi4{QGW;iRVypG60@*1@;MO>tp%Fi}iefK?Mj`_kmw>v`s+c0)70^JHHls#~%%~omZsIb^&t4bGrD<{;2xk^ltd#ce(WLkC4r8N9-MPaE5CZ+apFWY|-Ig2EX1w!YFDU6Vfinil>4Np5BY(-!;0O+gNFDKuh|Lh6Ldo_?asSRL_VSP*ij3edTY=4heUWQ<l(WvNTk<dtR&M%8rGd<Wh-l@QYl6&<6O=)$63!y+f!f;t^7vMb($@fXk)LDm#Wy#i<fft7skAAl>&)7)f#H(vd{>H(O@T8|<JSe(0M0YzCuwU3Y3Im-dKLcYCzOVe7gz{+=c31_w{|ZC)+C-4dDNYYfuF9--JnZ1hIPqrqZUO6MBzC@szjIWpduq({nerd0!67Jn@M^lZfLn)wQ;;7w*}_=FSBQ0;cAnjwCWKuOFoh7iw+}#oX?WC8Qk3OLNnS6SuFsufp;JKXh-~T;Y_v<tS9%!ohoJS6nJ7{RNf~tK}K>7ukrokJwSp(DMbs$ZIi9%t5VXxI_*eq3~pP{Ye|1f_oj$~Kl3i=YA*_^+h#_PsT2&^V3pI_dW;ji?5=)Ww<}ZOSw)#Sdj#M^CF4cQK^ei#Wkd+rd(3yY8mRpW_B}b`vV1EuiTZ45w|?*3(^z|f>EvxznBqvEAapa%W4i8y{WF+}yO-4_ONQCJB9Yb=KMDWS4gd2MN%~2QoB?-T`;(`|bLwLQ`<Hi|)hP+V991a9iL+)}T?;@IsF9%M{0I}6v$+j?eIXY)`yL0;$k0=^*YryBY}ApZFX3e#&1cJmi875*V&dA9y|XOH!{z18O$<UxbKxdWp%}sUOBZ?#=U6(vc=LY;)EqKpvU2nZ$O&}Z^F^Snmj7gjfmc}{T^g8LT~QV~K#tg<c@k_#yd%;DyjX|^LnZuiz^N}vWe28X1AU?q3Y3(`XBtAAzuDpgke}M=54f$?=7h)1YG}ca%|#fu4*JVBe>Al{!!>|3dCHWXCB&+2=RP?_6O^<ge4(EmD`DG#3#l8TJN>>+7BqNRU*s-tc46osYMOsKYEW-GixR@CLIH=pCe|?UfMfdqtRh)`@3NY!T^`y$^->h#S5j*|454$c<`ly>XGTj$bF)fme)rD<USo`ykXJxt8?^Ng69}sqW{#IB3R~{b7=FuJ>cvG2ozQqScp1@yrXs?8BON|58|9XJNK$uO4d+omXkwl@b1o7gIzcZRsoMHsnkNIqDbn2V;QH)3Du$G^9q7@TLhR~?l~s_9abJWiXI^O>*-%wQTth>)SttD$2QtXD;4;1UVOSyyRtMj%9f5Eg9a-*8?kE|WzRaU)16JJ327|&M^h!Kj`s1)sKu&KN0W3_N0+&UXuwjAILbqX!>0Wb2DK9NDR^1hy{5d$f5$zjewsp`~WjcQ}0i4!Ew<cyA7x4@M76dGA0OqflFCdZIfE28>fB?UY#Muw{XPG!&dsW~LbElFA9yK!mcx89@&Ln!Jo2!Wg0dN5#f&iNUi~t`J2epv~o!VF`_El?K>&^K3-<!21v*`Hrew~$83pKrj%JJm%=d5vh{hBHMN?+IOnM`3(IDimDVl3Y}HFh6!t+8i&n)m)lMQd!*fBeqLp5HIE2-zZENTuHi2NirZ3$oD_1YfK0mu7r_>RR!9OI0XLDhk=^!M)XWt{3MUUMO~am#0PORa<}t%RpNMnoOQJ;BC*dS>NSZ-uGb~ZsWV=yguN`$Z;&2<k#I?pyQYZSypKi9$JVbRwIgx<J`4tAP&XkBt@1+b_TaWLzXpA*#dSsj}+RYk!7^CN<_paYtTS+5+u>(5$FUknv6~WZW=PpCR@-{8I0WlxcI&*8qo>j$3_D`xXS4xBZVUDd`J`+rc(u{9bxpY@3W%yd8BoH9|x8OpxnEF!#*6>hogWa?#)H+`i!7-mzP$1f6>#ZWZWEP`u6rPgK7Fco0=m0uhQ5al$Aw2R<*3OUXvxuV%I>&{NDwie~#SmSA;INCw3xrqThwcw>lZ{p?iZk4~)_C@rkTYba^7n3yCG!!7T*atnR}$>220G|3Wb$9TbV(1jt}YK`~4$Tqea(5g9`MiwpyX%FwR>Okk+56A2fGn?Pj=3+~j#@&Ix0^f7e`9|Y=bTO+pCHPM9#je9irhHg`cR+_PWw-vkVdZ(?LPW;;Etkvy(&stNfo!W~l@1C{O`}C!y)agIYS<}kJc)GRz|JSdz)ih_-atDOktb;ncuqMl915ywyB9lo25`jp`vOKXq5Mi}|>EHa?0u$LyAyU3H@K@A5H6u3PZinG1xBH#Xyb5*u4ET|i;qiA7pk+AhUoGC-jT9=7@C*k?V3EBqI&%AI8m)f?WVOn=ucWmVq03zko4<2x{F}RIT)Mr1A6P$h8%uk)ciFbj=d~;Ne*h=XNb939jx$W4@xk;&9~5dSk}5MCCD{|yQ5)!Igh<G)iM^WQu}9^TQbX2SR<7?oHf%pkeZi+OVdOtmf>V}qlstRZfQ13Zw15?se@c?JZ^^)m+>s-Sv#irH%N4hnIJLU31OG(zZ9$=|rpeJwu%Qnt5)`eHO}%;C%<bSd0GvZGP%9EY9jQBF+ixBrh$S8jHeAHmk{xO?fGa5O^5p4FPZ4>THom$}T3YBIq?UDLJ`{+Z4(B%@8)LoqT?>{WG^9Z96>V4v78udK9B7%|q;0oMV8s3%p0i)DUwIwm6p9wJ|4M~w<QGQ;4;p0I;oFprb8>AsjC7_t3&jg{r6tR_s8_~5q@$)slJfbM?S)(}c7Ohx!^Z9B^Fj1oPtt^WpUWz#bSIi4KT8%Ow1f4VOk|sU!wd{Qo+h4B!cNNbAIoQ{qJKP{TZ&2z)CUVH+qd<58UpNs>=m@~k@ZaOv0JF@UsAW|yjU=Y=LjDReyNW1G0U_IT1&6j5Wz9GNY-{jwZ5C)I}?prNFB}=xT{GibnDN?)RfiN7}k?@4__ZFX`2vD2mV6q&n((8mKxOHf%i>-pbXBbd&XnemWi(S>0_FP{^J<Ni@K>r_zl{v>Q`rc&#{F|VeDEZ^*_H0Yoi7L_?Z+aTX6VvXcF^d>WNW|S$RsOR0fK@^@P{-6R$sbQ2v}jK#)%*g9oLcsQUF_Pzr#oY9X67Ev6V?4`>T|0at?~%)oMor#HhclD;{5Mqgp6ccUvMw+yfFZo_gKp|rsz2J2;%01%PVIkOr>pu12i(#5s~MJ7O)1<vCLe(cdL^RMcMI%_(sfvd_u8zI$5P_K>iTi4e9QdHKtD+*3LiPGk%;P2cnGjXf5LlE+=G7zF`qlKMf;~3@S4kp4cV=)>aFW5`D{Oxwk+3N@c6P+>}%Uh0}RCu%l?Sl&GuwvGz67nCz+6+S5n1!mD$neS<ICxQ#+D3u6Bif7lf!1OMJo!T5G?5RmQA9AE4umNaYB#qpLTh_RYPs&_1mYx}wktAm^Upp}q7rJ3Upf@c9=}rZ!whpRbl$~ci+~!bqNoB8f18MkJ|ytFnFf~}u>c&1OJfj4f3(8Pa#^<JXjls<V`LUN9lFm2V_Edi=z!5*vPDRsL+UOAHOALqDhsfHQGmj87EC&(t(C1q4oxGt{0$%+<Nih_mQpge9Ecw=Lo-GVVwxFTHv-I5WHJG&IZ~#fjEFp7Z{)z6qz3C=6RpqO{wb<?<Fn$9!3UfZdN#H<SkNj3qxO!LbThew<H&&nA;^jUAkcH>bA#&R9uw{^|Ia|05~$}FH6qz^uHi{GSYA~J&J+>7k$n_mGo|Q*9`+mJ*2;m?#DgSO!qTknFYQ!>$Ht-rbW4CqWqiB8<@T+|p{(x)tdOa=N=tW(*iO^zub2e~(y5sX-UNx%Ac$IkQ2zF6D>U1qAjSFw_=J}W0^e~<sr1T@_UYqnLr(vCn%5b^N&6p5-8Fej%w@rx-R!R^E=;x`jziB<s)FWRaF|_UV-|(-7L+q4jN%xJ#2v3uslcx@HP9_SH+5LxT=(g9t~N@H*Pu};TX;}Rv#T9PiX-fWW_g^H;Wy#{xNF*xv<w7J3V$A7=Etpdy#+}iRfgo<HqM?fAI!y)kc*-&NHLm7Frb)52V0z}MWNsFvD928l_e2&P(?^b$$~;P1j;)anJh@C>$NdL)<XEsq6ec2BEU5IAh?OK)@>zF-nCb@ji=yb2!Fo<Tiv9WcRoVQt+8Y>Cvi!!aIinkpjnS0lV~$(BAL&GR*Cuie`8Jf_bNOmb`XFdwQ{$nL5h$w1q=B63o!0XU#a1WG)ZEZ(254JTC;Rv`3CE#0448VYo-ZnGD$|S5Y2`~8<?P1z$AhE1YW?5(u7HMJzR{SO63H!$NZe@RQq3jDpYNc6QF@<s1Q^b_PJVPMEsMF_FAbWJms+YIe31N$jXmCtK}3R^@(|xu|w5c8E0kVS6*05@n?up3eP58wM=ejU$jjswk}A+h*+ekW#Ud{{5$WZ!@OVA+srS2rO7T}!bT^@v1|NVdFh+2FB;gdsvEMUD99Pjur2*0b5dsH#Eq^};<PBV84>_@3qU=s-tlOnnKhZQq22*Ywon;6UxO~d08lR3*)rFb%Iwc$Pox@-2yuD`f%$8Z@SoG6j)$|QPwxHY|L$mQ@(P=CC=2j&ZpwMAw;sWIb-R+qfTIS>WE^>onI+hAHAZ)aWw8yAUVZj%99Kh^{(`GoRMxS91K5menY;iKCx$M|Vaxql#64Bi><O+tiwfu+lu1vtLkjQ6*P%~}7Arb$6}gN_`0*IipWws!j{B<oQ0fQ`42&Fm9M=Spjpn*yqNIC-VFZRPF8*gWG0Ry!=lCs2X1>hu49E!;wsXSTdW`RM3W&3}ban>JOd;LKTIuQ>yq$v2hX*Z01Oa0tdq}hrs5`cTw;HVB$W%}_Ec*;jcapn4M;*bSUgJ*c%RLT_u>O|wDQs|EG93CHCzLUV;%Kp_A9CPz!^teKobg+uXga{yltA_lO@b$ojXJ_@KY>_VSqyTh)MFO`qCF2TcEwXa2h*yPWR%)1eR>}}hy0D!6E@&+!er+9!Vn#QLc7(7LMD{v-;bp^Nbzi)fevWp>_!j&4etoo)v0HsqISQ0vqQ;f<p?D2x+}n_^QynXC18nuf*h!%ym3QC&?M}fALaVwSl*IIr4!@^4WbxI(h4@5eO%WSC8b2hC8&<`S{%zyD}ODP+baI8fL!H?7DZpKxds>p^`|jBXh(Ko`=3RWQ%|gkfKn-0i5$zxv{V{sv|#8fXkk4Lz0(a?QHi6cyjnVS{tB1=P2#;e=&ZQNoHO{GLm`2CrCnI;si-7Z2Ir$&v~L{3Zl)NcSK6ps*=1=uN;<cv$;*}#opb&)H9+EqbA20YYwZq$UT@C#*8k0uf8oo(OPDbiC%6M+QT)Y3z8nqXvR&qYuWVU7@uq50-6GZ$q^7!Z-nhLYY$vn?$S7#s>QCwAbO0byi07&hybb<lpbht}XsroV)~skvp{*vCOP!R&Zy5Z<h^!#ZyMLMpTo}^^GIm?m3S%^;^(LfJ_I>4p8%hrwz;XRnuSxP5vqLW>(*?(=F@TPCTVooI|7d{Kl=xaU_T1|LAU_(E@(1V?@`hLq&m~UAP!Y6LlSp}AxOv^X@?_*cpP5IWqQE1VKbh@h$ZQ*z`G+(p26*0uUyhVoL8=l$G%7)O#299dFp%fYjeh-wPA8WR3W7v?@EIdmGY*RPZ|Os5NjYv;^LGmx=u(VU;Fn7=KrC?NMD&}{HcU1_E0;s?(^*+VHRnO5G*|)m1~figU4ZzESY52FJ({~L1>L6kcoVz^-JCfiA^64{ZwfQsy77Hs?ix2vM`HonxC;i1e>K@;jY{oY4KM4)>mxBOQ!;f*x4pzo!`ZAeqj28u|59-Cj0?6O-jOqID<^meUYexBGk_63Wj15i4O1v*fcB1*5fy@HeVR0f2h(a{q2W+Ylrf95*pBexsgB2U-|Tj}kO*@J9l|8<0s_bpUtcPYQ-JLwC{mb`bMbHyr~g{f8ISQqEQ{5DhWyCtH33wo0NP*_3?yJr3c~>~ObinOZO4jZ;fF<cbG_i9$|RFaGD&7*|9uF8MFZggqX4J?1Lc>J7IE5&+@7|(Q01dVI3KB4$S;DG36hRE>GDLOH^{Vm?s`}(DH3M+iaba`8oBiTNDPd&EM`y`lXq^_e^LyoopK$r;)k^hE&JU%D1>oe9<fmwWt2PvKXeH{5O-p*wtFjQGNIimsTgNZHT`Td06-#e5TO79CJ3+-0U8LPFtjj%BnuM;n2Ev!2pTLXXfQ!x>_8y~_`n013xNnBL?HkRBv5dGga#lmV1sjrpCyps00RhAAdoP@0}(7R5-v!ffkudc!2u8~pnwD)7dSuy1Fs+eg+&Bn1KxyC=rJ!h`POTfg08=6d*S)_os^_F8e1pz`v?66E{xU1Vmp;Df4tW5^@~c6OXZxPS8QLg@<`MZ=kC51BOcSbLi<ytzAOEaQuvZ%W<{)bJMtD8`H;;wlIsypKUH@;ZrhK<G;t~Kspx1?e0MWVn+J=lD>LVvss3Tid`QQYD9(~-JiIVJjA*Q^3Uix3=nkG(F=Y`9nvS8=vC0}1H0%`hP#KC9RT35T#UOF1SE{3A5Rri@NW;fN*n|CggZxk?5eWr(4Ik5wiHoQ^_nSnNHDa8uI~1wQk7O%<B5#F+SV&c&dyaR)F<Mp@SNJD6JniI~{117iyxk4y?PRo8DmO{F`O>o;#BZ&|XI=D+h2ehIaih7X$DNVx?uRt*8=R1yd8X6pI;DE2o{e3Oj1*&Tq;F+P+T?{aj(o62H@K=eY*d7VTzF+y5##VwO~jPApFw15<LZfzl*V1yCwih)9>~*t6Yi~tWO&Pih!utY3>W<oLlgXPkS)sc^kw8DGMG9gyN*&}LN24Sn+JyzQ$ml)dOZI*(bzK-+1OoS#z9DS80}TdFs|Z<srW>cHBzyfq)jWHACyMC^DcPWtVVDkl}5aFK?}8nSSG>MU%}#Z+={4@jdN4U3~v9BS|)u=#S95Ar(yU7g$IeVs5JHY!z<_jGr|a9n7Mo?34)e8ZVu!D%u)tjgSeQg96$;HtS~SZ0P{mR=*Qg(2{^lFxi+M6?nrtNNb_9=FPAWsK{oDyPWD)dqw%lcks@AAouna;aKYUv(5?u2ycQFtBt>l!I=1C-a`nY^EzujPY&4e;0f`Z)g-9oa1!m8t;Kz0!mQKFZ*n4?|0^Mt%3-6^V)<D!7j&3sMIjmQ*Z<Xy{Hj1|ay5;Qy5mAzKGlIhK*C6?E0r{9AKa5qd!{AM$U*%h4QpIaO=Uf2?r{tznoLL%c#wm=+Jh+d>N<F72l`J~J;m<?G_&S&EnYbWf0iwn;+Ax~3^zpn2ib&c4>|^vKfLDT-(=%_I6Zs(ind81&nO><K{74l3IKUwt{e&JRJg0pnVF*C{gZ7T}u8b|zDO!Cm3b*3Y5cfgy`1EZ`ZcO<K9u1{&z-(ker*?RJvxRgc6#P+cF?zv<$V=)tHXeOA7a`K-hEX%&D3MCKa@?U4kL*{oKqB6FnCWp`q3sfKdC2ABV+bI{yy->cYW8RYxr5=cpFBAcwFqg^s$Dd+NqiPp-kyA&L1nxJ-UYnjH<r;b=6`}@#=?n3avf_O=&wcvES(EUa6PRZSEi@`$u=8n_Q5_03^^q`YzzaQz0bu@&4`B!saX(GFXKKI*kui=h8{R&wjR+EFIo?9-HG+T?4n>1%8|=`7fdop9a5?)zrBd#avpSuWFYlh;{wD3I1_``6Fk$%KPWIM1FCl)3~4B8680D#IwF(}_9aslH(&&ecbR2|KX;W+(I8<Agm%y;fI&ie$AbNR=rC~T6^huw>|+2*#i)e{EYIT4*)m10P5BeH;fTD1wFNCJ0wpCQ2s`Y$@Try*^KfhQw_`^1XP6Tu`GtGxt4sWU-vWb3M^#dab+L5g)geNcxcS~#)IpEv-9#7_fzD|oZPT5sW0DM4`+2_=QQrR1e0uiX$T0sLF-G1c4T=mHIrI@2N;R*~%e6Cu`#^Sq!i9<tZ{GB5w?vu&Rw05!8si;_z7tbT*DRI{r@6=CJ-Fbyt%d$@(Gq%b5)=kfKKlHXQTkM4Y_OS)hdEcwNU3hxpTHtUc1U<UDpYjRf!eY0r--m_?T~>}yGnqZ5$k46P#Lz|xM_X7a$#419(Wr_PuzTD`RQRm3n{sr8swn!7S_YuB5FYc;ETbj>@Iz^)MgE`Ay?z25;&r{NtVlHsT&v!2hjn4=Dp1tS^UP7N@6h9D&_x)?W*I1!Jaw|dWPSaq&PqVP!<9bz|yp!0QlxlAV7UFnJdvGP7o5N1_!n2OUNjU0<R97f;CyL;?xr1g8aPGU`RN9&VSKaT+FisL^yamhh1kt!s;Cxk{;m!w-5;lIrR<OsrL@)N)#AM9kdQl6|1lb_;sinbN|c&I_b%zL}UZ7=XWFzgA4n!FrJgeTc`zX0m`AB#TuqPfM1W&EV;ORs9Y*b9@6^*x{pXe5<-yhM@?`>%6n_FFv<|CX-zJHt9+DLa3+K!xxuyKEc0y2fHvK(a_FxLX!rozrGWMjyM)$<Welwjdu*T$^F)m`n6TSU9twIcIF#p4(+M!(2}t+ahbNh~{=j$PM__5b51NZeVhcrt1(1kca3dlyL}Q2O_Z`-d*gtp5{6`PhfBXsSf3}a4|5HfS35??!@@X#nh@oGIf=o%oc;3NlAMmLgz_-f&9nlN3;)S#d#0$yKt1uSmJ%kf_Eoh>Lgm_hyad75}=xt^Of-{g-$&dZE#WTOTfY1Au^m2WJ;4t&eGZixY;zB|piWxWvDz`V7W@xs-Lmb1>)~PI<J$JdR7aiSt*uUs{Lxkn^6s=u7llyp;w(r0%(7tXe*<>>xdMMf=1n`Q0Y#MRPq!}A<c<V!ejCUs%_V!d~H*Bp@<twdgnXj{cYEUR^Z@zT{xdtKCw_llyhNWx6Rwd9D5P)=Mi_4sG^`b{N102!CrOooQ7z+oNlWRS&!5n02X4DBDU!))1-<9c4y*Ba!UCE2s{AQ(-P59jpQvP|H;si={!=DjzWA{^s@}(^QLvv>hj;h|zT*w?#7Q0`(aq9?P4f(%#=UXt$EfMB7m;MH&wt`V3nlCtmEwmLy^wg!^btrn#<M@%V*EH<f^>WT<#zybBpTE#^-T6EX^;2KtN0b4g6FmD9o|T+peViqp2mZ|VyR_C1f@%4a<ST+TIQYfH0o@&M$_mcKR8y^;#O|WWpPapQYOsp#Z?_%1dZxG}r{IJVdYIu&giO};fkecqr$R`(cs>K8-aJ;Pd|*Zo0XwlpR@A+e^n^ngvEC9q!a_i*$9t@Z1z;<I9elG!MJ~3n7uq9Q<Xf=N$O)31q=eqlG+$eOC)p%tk(}AZP^JTM&)I@0*0M+>h(Z2YxOD(K>ft~s)dDc&Gs9O?ympyj+;j%?#p1g7Cxi&k7HJca01L@$w>M>#1r-~0ABVG!B_g@yj}lX1;f`f{p2O~gO7<w(S<W9+Bh<eq=lAg}mR?GVeLu1g%m~BrYH6f;(PR>vgq%;X3@y}AYe`NyLB4+G8q;EU-Z(Sa{oqtCMEueqJvFwodJ-af-~p0A&lr8(^gZ;Q--DXXKNJ?h@@wWS(Hfe<2jM}E_VZ<?5TVtrvLt{TlOCe<+W8ET#A(fn0oJzP6Mu)Mk{v=%<|pR(6~zklej3Mi>9GD?2Im9A0&k69hSGyt%sOHlv@GjIq^JdqcJ(?o!}}RqQ#6;_$sJ#Q{zV8?zBcIW>eAkjiwcf2vz6mqhtSN`2FsTrUde#S*=SC>DxUlXDP38A&$<icnIA(SDbuu$C7mg?2wvCMvx6p<Q$hpgqObL0)$2sOtSgNnl}T%l-Uz32dAsnbshcPxaHj-KPL9L>T!b(>drKG8YBV_6cYg@45J9j@(;feu28C@-u$n0s)K5lHSuOE=*(PC@8FkWbVIuTo<~U+lw{fM-d=!}#h3;Q+G=_qL(Q7PL<!vA<hrObS700Y};78_Sbfv*yy;Bcx{TM_neg$tc3umkk|6F(l+AYV?mW6!ejke8t=JaY#Um|dhk=(Ng)}{@=>y<~fHRauq4f3jb|Mp{xN512D`j>x~b3U7^*=HFqA7_NhtrJ1Vb)0e)0a6p)G=uQH7OM_qJYyBH`ya=4+5^@I8N4Eaj8$Pl{bC98w(ht{w(zMDnKzd0(7i?m{mCQ%Ex(gFxV)uGMpv3I`{q^_ufL~27E5(NBW&$RwdP2sTkVzuN6V)Z9RuRkqZQ{WWj=~;tgdd==#eehVnM62T`oh!`*LqYZ4bfXspUl&H<Q^}p6N7H*?2}u1Rbt=L5@webn7ragmVx6ww{y^H^K@%__L&<!WxD3r)wWoIv;0vI8Qz&H;SGTkk4Uv`s(!an%b21h!~)!Cu|9kUv)asA$HIsYpNqG8oDA+k)^0h#-&y&F86nI%T~01+j*BJuar{l-noH?dM*)IPbiES7nk!~-4(jLH8g|1^4AXlCSB6b=$J*-bnlXc+Pz`4F6H^j4&-?8$JQ6j7%Im+o8Y>ZNvuMgIWVjiHa^AW^UB_Yx={|FP*Bc|ik&~m(Y1A$gPI~_1FgOLTpiaC$h{ZUkOt%yT!`C}RC<Nk&l-9~NR#u@-DXQGpjEo!US3+6qpNk~ZJ>LNfQEsBHC2I>A881pCC}8yq7ybzS34)p*`P}x_?0>S3iz-i<bS4ZY#xQk<?8U15d$zE@@OS_aIuIw!-$=Kh0TiV{D<ny35!JJqgW4^q|K)05(Kzy%}U4zh>pyy#wO^}rAHimMC`Mi#G_KDhF;N==M+8_(g51TX1h+UA%q1rAz2<~C0oD_&Nh$J0?Oo-vM@+M`az^(M9?}CGu1;Qkt=zpuSoZ5_+bL7gFVff2rb$Juzvk4=CLux7pKxlJ9-^D_mKl6kygcP(Kk#-vr}4p4xPJBMPaKstCbdeG<T6TUUP5{FE~pP%nCfz%>_}p#4W#KbIG7{F*W$u3X>qx^{L-MbmkEsS6$IipSDv<;p0Sa3ZkF1mWOaHrPU@3+&oo0fow%adG?8N#YtK%=o}StTEGt*9zGc#Lb#5Iz8R#ASF<zMdV4~?>WzfNoD&FuupvHP_|0pPl_I$j0)h&~i@mQD!>&|vfqR(lX+Vz+rw2kq;QYoQiY;;k^sz0eh`y!E<*lW4H!2ftA7Mo`dNMHPVhQrTO@eZqjg(@7bJabfYc=44CCBxUN97|@X#Ncx(+yrZi^P0dRr0LBlV`q-Q5<?+ZKif1NZqH}>wuA-VaH+EG46b?GI}PcacLRo+~Y7};0o?|DNs{u!Y@?%tL!IpjQaWyWxs<{d^tqZ?HO-&iNL;C<a8c)esL;~OJ5+h?T0^tve=z%qfSE0;-f1o7v-b~2=-@Re|3$}gx&X_{g~Lw0wiFBYk>!2&DALY6w-Rasp&X7Y&Hpg>M92Hs$E7)^Sa;1p_J}0(ss9GgQNt}kvIDr|J+`#n6J_kI?Co3-KJ&*7N}_UN8aexEYP6}oCQ@K(Yq~3v+M;udS6WrAU9?NP#!y#2!R)0?41Lh+xlC9e^zq)GhYo1bVX^n1tJ%e-gZX7Sa6GDjEclWMqWGaUK7AjRe-!{VFSwpJ3k@&2fS}B#Pg$r@Y3jjSic#sGwSrLs3%HR;eM@j=x#P+Yrg>?`^1r3_{Lt`8en8<P)hY?I24CEMB?@PBh^A1@gichcP3JYr$Y&PA(p%FYHAL^xpgLw)}Y@KE{S}%(alr=>oWvJibSx2;wR+cp9sb(Fh$JZg<4$wP&N7`Oz`%Zoq;QPuTVq765S^EzHbzuuM&DuPrw>yW;Jjr^%Uc?er%sVRa$BF+{JX@!;f96nkO2LY^u-+ZOBE?1&KbJ9AL5|HLM{iXW(jg<_T8qtim8FZShcnxrGBEW=?-e?c<=$5bnc=mR2b5fiH^){0DQ48HFagts3L7yw!`3cb=5V&nEkk!~C3JQ_Wn$#Ag%kPTf90sKJovOjXTT7Q+5S-k}KVg<1-!s37csS3cyHyg;BTt|1$iNLk<{cZwir0AZbGj)6zMus5$A)^H<xBWRdG7K$hk!1RoPt^<wT0ylq=WYU-j@%0G?a%6!kBZHoh&D!XISbcW9^}x`^IE*enquuK3exoWP-J9@Mj1RQOIABz7$=eHMF?(|-%J3Y&1PkEtafpqi&!F4igVnaBN$qzHXpBI$F1gVIcMD@3O|^d(_9>;3MU`+ggwF}QHbC-T9rB`aa;`Qq&;=!}DyxbH>H8Sne*L@8T4+*4>5&s97}IJ5ptgb?I(a0euxvsqcU-aOc%-<4JKm(dAM!x$y5}xYuoy;KFvUMAoV&IDA{e$2iMfS_F^J`O-OcSK%aAAa3vB78U9^`VObcrZd3-y8Xx99ghuysSGxPV|GLd(=OO!~3bR1`*3QBL~!uz6wRA6fou8+Lj9G)V*>llVx7tLrweWZY?c(%^a&J9qyn8P(i*9C6Fvw9WqxYVW2j{_+_^AR4CaqT}Ox>&bKUTBT9$X#`Bipr|qr#oCzLastXQPXFN2GPK?p>YCMLRVil=OSry?m(Jh)3R!!Q!zYYQ^xsSJw(~#Jh5w!fY5M6^|i3v;?PP%!~QC$DTHoSQXq_lKiU%oy?>P#b^$^iq{$S@;YwVwke&)H3J(_eFk{ha0ugSdC+5;x4r(nvqlg_do8*FsYzLn{{mzRN<a<>wSi-kuKHn?acAMfMGP0{wq5yAd3g3asyjR~M-Z_@4rM6?n`dTj=GB>hTOtj3x%)xSTc!>6qdHvC8;8oS^l1PDP1=RH^=)w?LeBpsbd0XqOQd^Sd1F7l5TE+X<rl}?u6Erw4K%nZdJM~l>Q8l~EzWvVH%P;r<2VH~X>O#t2wp^w2Ekai1m(^!L--CQxgL&G20OhgjjIzsAWLassGYBRs$`d2JO8|GVT3P^G09OFw=%nP+ccF{+rRgg&3fg{R&|PXpa4Z^Xhav036{Lw$DE;_qW+h`N6;+W)o?1KFka#JSGtrQ;sZlZo)xw?_3K25hVLrH=ki(DCAn~E4lsn@@lvi|o3PMv+gv5+1Xo!+VafT(YMrT|@DQOr}BN*Zl3Ax#6HNs6^QlgSPj75kG#{{`T7TquLki?9=i0Cj}XY?8}JPRqJCPP%v6vLR((Y~TY#wAgF_v)ji)PlniFXs^n@eCg&TC9_zWSx_ch7T6skKDLB-xDNjut<)Wr(aeEBVOU2#Ff~7p;n5g#PNm@ClVtMiq1}w#BU;leRVYo*4RBaB_m>r^bmsv8H%|-RVpz=Ch3sRC0@VWBO#e6XVe+vup($FnnutZaZ_%iN~f<7?nKxQDLKY2)c92o28Br!7l~H&Tl6AMxZ`Q&WRKKHX<{rX*XzLv+ayE$jv(PDuMo{i3bq!5-l#GhD{t~30)*s1l*W=?avB3-pm3CoB!Om5jFNOb3ubs@sLjR;Mi|`P*j_?=X^WSCM2Z~qGu81I7i$y1L_Hm<t};T#a}va}fL7qthc+q~f|_0WVQob4qxJ|^m2bu}NU|`u3<Nzw*?&tpHbv~Gn@;3p?#I0*T}RRsW}bf<a=Ge54+@p_=3b+S@i_SCxt`{_WlKjM7<wG;uGqD|Stlv1Ol--OTMO%B2{af;@9id$1>tRT$y?3nL|yDY!7^o`Uy)Rg-|A=c>rem_=-*`H_2>0WluT%#-viqSfP2``(pvyH8z$=Tp^~TmAgl`_lzVWwYwSX@1NP4MKH@-Y8i>uZ?BdWTrDnJH;P$(zQzalW-*~$Hi)AtuD^%I(gQ6M6lKKz?Z^Wt#j9E+h?IhwjA~G(l;CZoNn8p(CQ>FkYKVlK0v}VJ2A9r)ve&~<}Q@!dx(-mavTN%mAq<=ci3*I=DZ?`3yIQ!nyqFsLj-uULsaeXBlHwc_vYEUX!d}ZZk+kCcLX+fX>Hm61@7!m85w$pZ@VhaCS#7_cR5i+xer}nQ$1lOc#PxiKmTPI(KvD>vZ4l89rMyI3WCSZBwrct!*#H{9)()cs{xK}0N-a@kWT(6FkjyS8@pr7ZRWQ^K%3CN)L|7S$!@)e9a+`9IxjGkYhZ4}hIlprZ>&4A>^E@Z-zzYe<TnP-}1BpJtI5@Ypfca9QhpLs8C(j3Y>W(Y?MGmCnstTpf9h2&U6CycJ9D6|kK6L36=05kw`blZ7btyg68dJWFA$mi9H%>BPR%ur&7Wwe5G;&e;MgJ}#1zr*unqaq!l5SCkcX?hkrf;kQswg3qEjNxW4je1k^$}^^?8)7V5o2(sDs-$J&Cgn>i5O;=m$(v1$X}@gR6b=g_Liq%8OWcI33tNN<(zS|jgpn!HSRMqSjB7hiAN!yo(EJ6zYEN?ex`i2Pk?1*nvOtlfECA?7Qx{hzcn=>LoJCS_?BTD~DDU|`2SqjPy%6o^n~4jA70=)~M}CZT4ohvb#B^qB-GC=n|3u2y5&)I$&IKb}FEKNo>D#g_VHyL@6`up@eY22D2MFm|?+QjKFN?{Lp*c&2zqzx=qP>Pw_G_EKlOl$v1_U|4ThO-QhCR|)_HDw4lqEHt7t!Z<2efjB8gF{|?{Em|MG*KpYlu#u^9m>qA=WmmoA?8cN<cx#rs}`wJr+9D;+KFl=?4Eb>F7f9Lc<yi^|uCiKYBhM4A&KbrS?j-&i9%p$XHthV^3Yhd@zSFS_r{L*lqy-bbIjP-ShF@F*$VG;Lrl7Gr3HDw}S2zFZC3tG7rnr2|Y`WRQ>|NoHS!zRWsC3^6Yb5)qPe>J9krg9b$B*!35Ba=L1axeX-7J==s`6Cg317hl-1m^-(Un2`hy(;P%o<{A%y87+?N{L_Bq_1Ol68*_`~4LNTvy(VT1eC^p|t_HCUGWz}R{{3W$RdNjGWcT8}Tc~@<*1VG>jXz&Qn@oH*GB{Is97)Uabg9Q~PnChuJA&X&E;(RU+i>I1W6%)>0R?Cv*l#lq0TjJM)B+3XD%PFHksduliidW<vAG~2-*qgEjSQZA2DQQ+Pj-{DW4SzaJxEz2Pbix!0NOob+PE2ONT@7>Dl+@;lNJYG?Ev@iG-b7HQtY-j&LOF5iJ#QTTHzS2iFg{e~qX1jZd0^~4gEiF|v>*6nv+7p0qx$z5ybOmK+kwLfg36GBB0Kp}yupxMe;a$ynAQ#rkypOiG3Y~au_yRS%<Qb0i?>hlj<?o?)#7R|;7KN|?vg|mj^O~EIk0KE)fb*>;=<0m2lSdyq)<8yUOmzNs&}PSej5e_B1QeB8lZmweB#vjh1sxwWx)*7VFg@PP+bfqamxda?IM?Z)ri|-01BkK2#N!|6wik5Fj1~%24}Skzi2_j)p|9s$J0jKBoeC}_Omn09!D+K3^R{39mMRlG7I?W2;dt8ShqY5Y`8R=NcF>w8^8gjrxViDSBxu82xVBqs-|ZPL(+l*2*pjSBg0&r0ME^xf2?!d0(71pOkjFMB$3Rx-L@P~A!!pH0R5wt>md#YJ7Go~SMDlL71naRoM>uw1;4&hY!?#hGwb>H=Fo?~vHgV+aA3ARunSo@0Zl8x`BvN#PydKhx!eOsd>*o#N@!6<8QP$p0FriN)_gXr^8mGVE&N75mcYf3Uo6r7x<9ZEjlCklsTL0d&=4Dn5|VyW!u$dXg5YrZ<Lo%DIQX<Dfk=moe_MSyrQ|6-;gc?--#Z-F+2%cVjeV<s=~!={=@GSFreY6V_9dz8jS!z73U;;Y#XJyV|GK2v++WeqmzIm;lwI5t<qlb_(P1sc4y#b2$&Uoq?mG5nm5N1oJWJkWP)3Pyzb11^1u>S`#CXv{(^ZMk{S4EY)@mZ{KD7;TWdkPOP^mqgSFKUG=%%CcY^RcIp_`)mM4*{y92lIS)_@FT<EF-aRg3X^mcgE|O8WHm6T-9mXSxzn@-XMb91G?*;-h@x)Y3~hjx60@IhcOlOi@(~maj6Q7OvyTG_}*t>`|}~a<>bi;S>h2ux@;^dUsu;xMh9gRk2rGW?$sr-losq!l+X9GO&+BkGV#D04ViHeAfjL8kiJHTZCyn5xF`vz7??0Po<ku;xYdL@t{&ln`9^e7iC0407d{p03v)*Op5}kGieq>SlZ;Fd9-NcEDhPKCFTlI3L@hmiVcNjXY+F1pXhrbuX5QIoG4i~!ig|Eo4E`hWA=0MrNXlU3bPC+^K@|qxkQM0k6hOG3-OS*nAOrl6g<<Ii(;d&Nc^DSkWfRa785B-Q#eCaXn0|uSu;=wg%=;@yo(`0GEts^q70)@$l!~@wU8AggS#0cyro6N8hd()xr;4Rg=RPsL6bMA&gx<k3~|SF6<ZBTn5Zr}&Pp0Ap?ic*s#^sHJxYO{$6#lWCPX+jcH)=(>b7Jbhl$FcXrY+t^NKPSLlH+`Y{j$vQI_x{PmMDFjVpN&=~`$wVqQg@pf``|lvIhSf$yxbvBon7k&J*i!x)sTYSRI1A1amNRPh69Rp#lBdgWE+zkjYNX$^bb(#SPeCc+Y*S;!;C$~&=1#D4#27^8xP6~EIP4|p2yx~TWoAiov?BP013NX~I~2K2!wBESGG=io6T;vURgIKnmj4Zj~2NF53_4P8SLgQ7&RvXTo49<;IB&lH75m}0{_!#&rwb5FuL%v@T=N^OrYS*cUANv>Cf-zHj@$Jyg-+gz}~CCnVb&4@|Rvm=i+DPx8%fUaCPbe&DGSt4oEkHBiSOUe<?Wc;kgXZ|s|X)jRgg)nb!nTF<f7ftGI>Se}@UDr)Hu9#SZ)oDH-dbq$Jkd;+f|E=M1WWRJ#>i8(>_JbhzB>+BHe=65F^$Oo9cn)9Y1J<J-zRCk+v&$lo6dr1dI0lUMuiZ5#`J3dv?rdx5sNON-RYo}*GUHz{j-09!8;$%iVgLm+SXlnj|Gz}dApplCAt}|ZgqWE5xcoqQf+urM9T_~RQ#6dOb%5(H&+~STFEd9K1yv%?=0^7);n6hjNBUbZL{oh9z^$|DY+ltOE72e%+jmzWj^nP)O<JXxM+IlKU6eZ~(*$kyzL&!$;#d&1??p@^k>z|`*VkF6J3?4tThfHpk&05YVIUx1fgY64^o5Bv8bpZMh@c9mHXRb<VtmviKQ7<wdDy6O!z`noVhIk|8#w2R*WwDsy=WSfyu?ke{$oEn&WF||Cj&=9Ra){qCLVZMA2jug<d(cdF^Sm95iWqUI-qem05&eeI;K8Kx+^RbYPM8uje~jb>6mmqEmouqo>cq44ipGbIInv2eX?h$9<5Iff+37<w5DB4RY2GY<4&yj=M>Hj!7=P+rn!s1_{&>a@<I6Ow0n7R0vdch-wY1G`+ZE9PLc%l0v(Jb|G;Zvs&Q1r<~3I~uT>c8T`Fu>_8LnwD!mE&`?UeXk9QM9=_ZraJ_Hghz!nc>(c*>_3m6eEIWTOTAW2IWt7Qy8(+na`+5Ym58nTaGg*UZb`R_@;NQJb75@Qd&u_7gfO)84|g`mJ0^WLrX$gOB{bv#y%Mo0ID6F?vY0-*uzGm_vKdt6T-0;#@nPisaX5r_!f!8~gw2VU5<LfwLd=V}y>{t3Kd>r|RuE#fd5*>COn#=JFBcfNW+CI_SJad|d3Syq7co5Tn<6AI{gUI}zsvAV)(5NUy;>~WQ>=IED^ONmf>gwY;w-m2A_k(A&`GW<}gdoO8@m%Rx28t98*qQ-pv#~@&StlPG-BPW7e!-LE6Y2SRCZVrKg6-G~eU`Q#0_T<LLc_jvcK+ar_&m-5lBA}BKTrdCz5<w^+cN?+U28=C`FzGNU4))PYZp9r9`Z`UhhlWJ<<`Uf!MyU$`0?q?A05bqJ0IGmU!@2IAkM7tJ-(OybePcgeynI|*lZM#HbLQ332gHG%X5;>U?b&cO${8sin*#S5UNu>dACNTVlONsRx`#alf+oOHDWa$YOpE$<;cqrw&!;mcH~)R}Z(gwf-E235Z-1M7f(_xg(~^Pd-HMrvpz;`iS;U|TvQlBanm^xv(cd9->Zy<=uo!W*xy~5><V<L?Qlf>6^KTm<L2axCU*<gQv^u%DX+=uh&!KpBRt68iP-W+%;ID7>9LW!5q{Tl+QcGC#I;h=MUXCWIBwc~<sG&NW)<FmXVJOTYgAgGEQhV~yWXd$oFf%11lBT3k80P$;5LmEVBY(@JMX(e1YD0}&P3mM8!ID%QhJ_Ot+#Jxxzzlo^N=ABupi9L<G*Ay2{*R<pvt~IcaL5sNpe{&2-v^Dd7{nDQo?FhPUgNQ|8MZCPX73>9A_B$O9(ZqRcL(h|N>j?A99nEskWrT)D`h}%k_KicD9#U3egAO`aAcSf06-C-9?c4BXu0!N?mV(JqBBWhQ=M$SH5}yeJ+WiSs@Mv<CuA~qi8Pl^P|RKi-!!Cy5cZ3|c=cA4xsFm;tse>`NmjNE3M%ue;w5>6pC>JjB!?R-&I7wLz&|Jz_u&mBD4!Ig&U5hEq+vcLSDN3*TC7T?M<jqOd!0l6<wcmtlFeNa<>hGNE=uXqbi>FcWy#V<4gA}ZNT{Njw?9z^9j7Jv)cR3=bN}y?(l(*bT8>=L>n&Edq9@w@jPM`JgSQD$YY&i}|5U!C0~QyHn;#w$nRPm@hJZ9S_ivP`ois=(NrZMg_S<=fFeXxE_46KHR2$gv>ml6;V~|<K|9=d>mlTF$u-98&F2R0;SorW+<G>B*%#={H!%4=tnB=|%Z>M%E;ySUsZj0yHZ_QL&6SKqwAwE;m<b7O06kU})=<(C%9TEoKkVP00_!^8@`vfAqq8V&-oI_Z9?<q8EGjK3-N~4X$3&2}iin6180YK`1l#w{N5d@d4@DGHv6TDIAC6r=d5z(k#tfCTOnEV=D`);ue-?9XC&8@r&q!P;L=u!Ldtiw7Fz8(($byTsUueN<N(w#@vP2#JF(=h`f(WL;uy=0+AQRUU_D(yM$21Ap7GnFGsoi`;x2D=WI@7&Mr07QQ)1!P&`t3M>943}MNpn%xm=@-0Mh9bSs$_d^nz_M4B$yYCCyhr|+1(C<MWhm7L&OURMXKcZ}!YQ{1;=SP&Cx04jSU|BQXpcwTK+32oB4CSkRFmy2Z#QaktQF=`n4-unQy~oa+xSYf+j2O+PE2H?pX4v4Qca>#q)%O{<G+PV`t6Z&LGM>-<H1`dH!=?BIMCi`Ky0nlXIf3l8E`M}y&VQ9$%_KPhH8ZIl=Mt_USx=n08X<2I~TMSiQ9m00ff}Rd`Br8u|c3W3H$_Bu?J!O<BS|59}Fw@Ql!MzgHR<?fK@gfK%;To0`MY(bZfo`g~SQ(0blOmhk;W09&p#FV3zY6*<iS5M&YS3QSc9`a8g%(DCDxP*`v<8?(?>SjR4?7PX9q4bxu(e%pkYk<w;Dg{o%o{qp0IjDB*R}^C|h^La3d7nS8>Bf2HpSua43_4nDa~AS`L(znOu&+jNLjL^uTn`r~p25Ve9v`WDK8?}<2A?FsmY?@`SPSZZ1SV7n`mEA*guVP0qhMzu+#p{<h{dT=rF6{l)WI^Zmi@=osUA_T5(z9{TPppFs6%7wc~OUVmVW${MUHEAr!g3~Vq+*SXIV9rmUMbRIuJG_#ZvwXaTmw){_i-RYVuaihg_seriuS)>L_w?}O<Vm8lXv{WeFg35MuP-R(zeXp-Cr}T@X^OhOnJi$k?ROA3*jGb$6;bes5>7G4S99qO@?*jKjzgXx(L(Kh`_o3aE4W!C{J6O`-sPbVOb<kbT@ZeGKC1ss48KTd)vM03`BObL3<Eq80;=W6DLmk8i1UCOV?03s6AC00hD}tX|F}{gTW}u(e_ImYd6ldBxqE??#!;*KGg(rEFr{R}MYB;TgBgZLJ{+t9a{_t-7=FFIJ^3}UAJzoCCfu?Zuh<(HE7&GLXlN)Hp<}bReEFMAjGL<B6PpX>vZ8C_u8nJ*3G(OyZHz9HX__W?=+e_Ls8LZE6?5-mZ`JX2Tyosvcttq{3oRpIJfusvgoXqtL<`e&+4wSza7XM&o0MiOk5{6~Z5FP<XPOv{7)ZL<vnU#yrbml*;-LjKzPX+zUJ(N=$FPV7Bsvv_Q7{<Hgt36}3ogM(JbP;@Ebn^05xFQlqk-F^czm-p9`XM-xwd(dYdg|Fq&I3P*F1d4$ht7l!bBVpw07q|A}KTJj1lh0e&k3kHHD6+K+&E}HDZt-wHbG`H)lsgyrNJRww1GmiHQbn9Y8>I0|cT2&{xu~KS1Dy>)?V5ajkaS7%K2wAL5|_@-7`&y2CfXz~LG&NSuHSD3DY-FHETCgXg>2J1CYr<CRS3LXmmz`2;%0;qy)2qrAs?7Bzt#$blB+lL>LA$Q3C7NHhnYwGUSK?1(FTP1?UQf7Mrhp7-g!4<Sfc0OEM6|K>R(REQ99K(-Dr)Ocxr1R5S390TC#FQu+IYU|p{`!JzV{POB)@tk$Sga;08{I8Nqm`1IhRLXj#V*+G>2NOCcom1MEfUlMlA_9a;F<ijYB|`)QAPc;M;@H?fr^nqpd+)usyqD9#c*iGG#{o~jK(FI`Ed^U&LLa2nIpVMKAxwCn80u$SCH{XKdqT3hYuhOnpX^HWfJK90W(NjQ^6w6&18uMru(l7?fpst|7yx;|-hdlw0|f>ebhS29aBv_XYo4EJwmG6ff?q2gV(JPxz`?&eT#fNd&_Dx)&-7~76H=)Igogzn91;FAYri+wr*Jx@(rO(+gnY5g6hn0~K(G)Y0l(9-C3ZdxBpiG1e*id*t}`>UCa*dh8{F1(oy+BCx@jBV%+0ww<D>c6>tCaCIX=tLJTDm=;msFw5_*~FXq}ahi&L%36e0NUoAYs;(BUV?>fUs%QdZ@x&(43UcVxB2lv7b{_OiWOp7VF~p2n9ckfJ|MSh(zI<Cd@|F@d<ec;&Fs9^X#cdsFsj)b?Mr_M^>BV;Xgh(FLld!!tt24@Z}Ebd|c~+9r|MKxb=oE;rA>(6EH|!uMMv3VhWmPtN%4m2YMWDa|!{#>Gv%9d^%>F?YuNDr<*gf?2nj_Mt{UqCAvMBj(XEw0PrU;Yf{Y<ATP-<@U|Q$9<8RFpo>0o;t7J+@)H|_#Q_p<9_YpQ=D|8)lBaTP)U}_rAN!Ac7${~^HD8J*2lXMf9Ba}v5S2qO6;r7KAeI$OrKVPT82UIUIZO(!k`PpoaW)>wP)_dDQeJ#ZH>cBoVep<GVviw-E5fRy&06@GB^@tM%J>UI7?fK%n$v3CMa%gN1Pb+I6BQ<#`!~+Ww_@)TB|jRu#5>!*s2A@aEyw7%|;fNRN@;awbxtb!p*dLdp+Z1&PElVXRf!wZN0e4`JD;9+rlqCK~0jR!Xs7TmP<uZ4D1MTl?It$VORQXQdcGOp`=PE<#s}!)InRRYm7ZdqwPi}y-pl!j<7x|Zg=Lt+jJ(_nffDyJ9<xN!VUx#tb13oQ(@5E-mXD6{w1HiA%><gcypD;cW->>a+N?$n7FAkGOKlbJZ}yiPS0&L^D#-AW{U$aPDSmD^PI(b`)N?S7DE?~6tXODvp((f`h{gi3$IsEE?+>BM%OM5=dvuGYYih#NnTA%(}eUUB<JjBnvf=Dp*ZSYPHAvcD6bszp$6f>bQT^kw&wv8w2#6Z$B8s?X##hKyJb&u32z7w+`<DIE!_+}9#3;!8jh==gRaa2x?Fo$>&uZcCskL19H?;(ha<U-HX2T8<w<WpKWm0;OYz;*(Y1To)b&04OwK5!rtu&BpE5Fk@5y)YV%I!toT1-4n6qoJReLYn7`ny<*+i6)vO*RW3&=m-YVlm7{|-y2g&h0iU~|k>_Iqh(rBCZ~H0p={wM(1C^B-%knZvBs9qG9#4V~d{_cU@^!U{86zoPiz<D-8R5(<f`0^mWh;q%n%GPKPb8GBYo>RO!*NBPa6e}#b*O2s|)^7HB3YFjbqWCi=bTYVgzxhy}rr}_QoUOLUiZuB~Rudx@mZ{HW#)<Dk`XY>2C`mv47#g-?;p8ibc-P5Ry4|h#AY|}Nr*j1|SXn!^8jYT3F&^%x&5YU=*KyDmAs?7nx=J?=nXpA)IzBxwivCHO{jc&OJq%l?+qx+D#W!T6#*kJwWJ=mN9$Zj-JXmO$j21o2nUg+7@h|CCGi*Vq%;JY>imTYZCOt7`<dTnFjkF#cVv|JoHPKsQ)H|=$P^y~I)6<BQ?mJJMx$h56}S^jJ}HO#cxTn}b5ed5hHx3#&zVDx}&$SRK%G8T<?!H2S`l{L-?ADsOvE=Rp#tK3*Eq%B!Q9Lj}8V`?jZGikn=Trd^*CzM15R$hfob<(f?k$Z;1f$NswsCa*turWvn=|l1zc2^toi!Q1w+!2VxIFQth!NC4*mher5jrvso1PuP487%OPIYH-~m#fVzKhr&ME4#K0ZSSp?VtVVfaQa#0u#;HcOKflOi)*je8DeTHb&Z~_&bXmM*jy!qRy?oH_U+4ywXQYaw>4iob;UV5(0Lt9Y&E{PI#`>jty)w1U~R>*LU6vCQmbjUSl@at8cO2qi{!UN!(7~-4#fh4QOrW0Z|#kN%eo>uZb|09ZTW-~2uvQDBw>(v2Zn<3JUPdVZwde;tc($9|4twt3W_wLAf#q%-rSN9_~wsuJ0Fs26UKgOV`z4x+9Yv&qMVvEoN6<pd95Sju6X8Qh#<ZB$BUiW7mZP#$1@uMiM=rnsv4tzANK>nLm&P;4?|{ej0zd<uY!?CW?!~sPmg5UlZAw%;$1DPvuwx9ctGp=k4FT4L|!c5shA|))!&2d$X`ZHevI^dun7chuQHE`gH?M&Kqu}GP*A`^s;Uf)7j^*<e|fcyMrU=1|5}ZHGgk(?I-%yKYwdGn87jiSU{KrB)EM-z$ia5ASHB&(=I>6w_TG_mWvbakiAE`Lol#>ATAJ-pJ<2J}W=p?uQW3F9w=K?z6iJdKTWNIj0OtIHNfw_Ro`ZwK(<}<-qCkrRxBEqT70oML<)*5F8jVI%xm0CjOd4*|cos>+Ng58&zl+!aJ#+0n+ZB_vr#Yb+-`x+4XJJ6gde<d2yvcDk(P3W>Fg8F3Z<svd8V!Q*0K$M|wAnoK%Dnj=?~#!)FPPyGe<1T3z;Jg&`|;4pNhIA*pqxNWPM~8ykrMu7OU(YwX0zEy-mdm;G<hPh0XVHoa+O4FE;g>3mru)Gk}fvxl5c!RlS#WS&$>Kqnx=_@)kS)(lH8?vl;kW9WKDbmO?9G_1ihM-v^8#NChU@+1g&Y3Ca<QK&!~j8D~-t}fCAG{04O4oPDLWAJWZph=N{BUOI3@IWTfCMNkdc_MHm<m01yBG000001(e_*h}Z2pZ@b(?GUaUocwyN9DL!~Ad|T!ywU%u&E!;bZ=}Z)JdHiD?i?Fq;rNv9y|E)o?JOsSeegXjlqHHOq-1gEwRP*=k6+vVR4%Qgs1N@5Dr$4n2<eP^!Jv%<|3xaUc2C`BBw1Yd+-r2o*vq7(<v!O2D%K14Vgu6ybF|s<7T`vl`1`345rI>b;dP{YBnv@@XX)SQvP#4r=;R6Di69v{&NtfDSe2YbS6^r2%h7v(xk+x_2=IAjYlOOs_sDk9Ak}{a>)(mgNKEi6n8jn-}_hB2A;j}#4F-|64Bm*I@Y{YX7yEu&|>q~Yh0{J8=2zW}H9*|Gl!|CUMC2}n(?R41riBP7X4<fhGp_u@I${$}i$#dlCj~BHsG2Zq=PofP`K4jBDsK;JjxP>*5!tbM2jgb5HBB3miUtDMc#TOf=?8#?TNa{7YL&Rt4#TnQdfMat5_6WLh%>z(KS%j5HWXd9%%P7(8ma4=I|9zvrRuVqe(`m;&7FC#cEpcOTBMF&Rl+tunJnWcjSFTVNSR~F6BC%15)`<SE#CmH<VIh|MqJGc)_w0lrMe~?gd_uExL{Xu;`qdWIJOVp4<7StH->GR%h}^B_8$>p&!+gCxGX6nWd6z2uU%;o~ubGnA;$2b1&!er)7JxM~QLpcN-)sVKN!s;~B3N^;(lk&EhtLN=FgDMkwc>SLCj$;XU8yh$8|rrU_L3uMMJ?Mtis`7d=ehPC4++U<q$6)hVQ)|QM7HmV3VSXJFUV_0(An&#?`w@5ItWV!woKU7>zT0EdRJD42P(zL@ZOyPWZ7p+h52(N3%dHAfTtDvGjGuvf<Gkb2a6@w&rwjxu<zB`!G1wBNPw`n<%ojr|1*amVYE?(uPR!E-4Y3cE6_rapjxHwhm=Q|kGHCc<x?h)|Cp_lT#+|cN){ZZJd$Gg@1WXZaDU#iuDQ+p^>puP0VN|SCMdftRn7mwlep&A13<p-)`$z~e|!qt9<#KCLK!;QaCHpKwjGUHbcqNN!qWg&#EZYIIPCD`Dc{KUUXd_1Ghhr1fI9jTK2pK$*Wj9btpc3UZU`YlsnFo_Z@YH4M2)CnNqQ!HHZ-i5(&*WmvfuE;ggeP8EnXe#^6-%RnI>h6NyY|%BuqpBDN<uQg@&3k=qD>?e3+l#pB>+MzOPz8Y`1D5=h!hqc#jS@xTggczmQ^Z%Q^85>;Ukjx}EH}S1@t{%3C3K5Zix@t@IPlC4z(ql@`fYm<_D@g|Sq<J7N|BwQsv+JNP!rcs$_X;=*74Af`a^0-wohWgM4Bs{YKRQ^ol}@s`g4Uu4caa>9_8nVw%A-z8fQS>77J7OfEA(y4ofT!urz^bBIJQKH`M)ceYeROj_KShSriOrb#>n_9M}p^R477Nk#$>J!=rAS@Jcw#dB~Enb<HWlz9MOT}t&>iUF8o8}eH2L-cxrd#!m?#v$|P34wDZbUS3{618oA`1L)7q^z>#uzbtA5D5|gHh(WplAr^B3<hVI%*U|R0WpcjtQJ06THSA*^eTi@iDSt8-Ei!T6qOP(#Y5GC@Vi|&>413IwRF~Ja(WxsT^`0xYU$8h+6j(*U#znxi?e&i4eo4vn$4OShBQ1Fvw>S&PZ-L9NV=pF+1+jEbm&vBt$GgbwRykZsUj@FU0^0=o=N|ONS^88ex4Q>M|7kR^NRc#ZZH;SRo{9<X%uKi_CKV4XjqqwydJ=unR7lSi}RtfhGn;z+=3@XfgweyMCBt6MJ<{TFMf!Kr$w?B0xHGu6hRoxpnYg+8@e?)>d)@zInayW3=7Mq00p`Re`_CB|5xh!qHsl9eodWwodn++3Wa+j-(snr?uKTz1uPO(%2zeMyWa9STFi1as@kLX<uo%(d?p@E`Np*$0NunkqN9g_K=)}S<_#l33MbWm;n|JJ(s1)YnC1ppQTYJFg2BV<EPH^<zOjnV+w$AVMim&gBr}>?Y!C5^Wly$;Bj73?M-AipKN$9ll9usr)>V6#IM4RS`hw3)k#b0mijPy`ooedf~U4T+99Npm?7KPcq9s}bM8DTQu1fR6HX~u5=m(ES5`337t6lE1%RWi3Iw-8k|V;vkH}#7kLpo6>p<Blwyw-`ST*}JVm%rxM#E*?(-YEPUvQEOybYw0gVM;@ji9@_4K)?bXXy-b#!LFalhzBcisc#9feqM^pzLPD%_>e*$+e_3uyoM$91YW{GQ2BtwQ5*!ib11cIaqxq9)eQs-<3iZO2{!!+E!$<b9ISpPZC7u(j51ve0daQv^Q+Mu@TV)wjJ}Qv7hU!7$IU=JOj?}Uny*u_@ICT2u7{y{I&!@Eq^4@Y`~}ql|z1|C+@I6Lj6)3!2W7F7q!~uGL=5x<W>`!2<_XZybsdgkKN@y-<#&tv{Ul*xyFVC6d&kKS6Poz8M#MPM@WuZVtfBjd-v&Ro$yAzW<DvQSWcr3Rd82FM|28}l(l>#jCfJJNoZK193na20nlT0D-XreWRCgx%o5eKZ35)zLmA?|h0JmYa>YI7n`vqph+KbpTHaL00Y1BUwWsUN7SwFtD4%HC8|7{q<zm;AR}nw(>o@{M)Nk9twjxD7P)<e5?OmF)rONhdug`n0cVhIN$4RAV1AA7}gCrGxF1}+sYVQT5T3P_EH4g2N3Mk}3kaa@00q4thXvOA?4VO8>m*G0#j+m@V+oTIB(>Ld@fmn6p2rNG(Y#TP0{<nkQiI)1#O8BU!UN#PJv?c_k1L@@LGoaIhC`shJBN#9>`xdn%BI*y@jQ><&iU^LC{y$g{MsAk4&RP$4bLiJqduODfhh`YYv2iQ)n4z=`W^9BtIAdH#%!h4EdJ}v}SG6X6!Eis7mYLs=H9}ZDLYSp>rZ&xPduKtSImG!HGk>~*oeIKBz=;#MK4(kACiw3Yrdd!+I<VJ%TyRb69UR2jgNY37B&>U&i%610K?=_W&efXev(?GG#Jw}gH6+hVrHrkH{EdaH6(D2t48pVX&Vj%O8tI0oGg!0T%ojQaq7|gI3s2D3n9=W<urmMW#vgaQYatQ?e;!Vk#!9MH$e#IcgCxdQ!P1+$(5lKR7>e~dRc&})lbzGZ-}@(lXj26eO~LJLMyN}uLnJ}sO;g<*Kq*IF`UQ&W-pDQHNvbU@O@#mnlk;V7DCej}3zO`Wa|NTR<oW#6Zd{~t01*p4sdmE%C~E^uYdx0;8mEg?L_<S+s3Ik#&HEFE@DiILbHC6MJ}=mVV?}MvVt!GAH`aY?g@$sB07p(!?d-!nF3w6mS<&Fo?^_e~fRvVFH|<?e8c?Sm6vJ<Xxy2@{dGODlZ~>&@8TjL)9Z^S(%YdlQ8;&KILt~~}JG#B=Ip54*HPI+KYD{7OSsu}3I=sbvwds5WNVjA|+JJ^6(yVO$e2!97IEo!2Tq!rkQqJfO1}-hQn{F7Am9OoPya*fivNnX7cZv0jKbNQ#o?&{!rU{jp=-vaPi0v0BVd^SSiu3Md#$ILl@U1FMm$Z?HHf40Pyvrc0EKDwt5GTVygeQ1DxiQK0geME;<kwsH4nixg%Ggjd=)0pElKct6P<JF^KxW^f_>tP|8NMr#{zj0Q(&9acP-d@_VGL=_0M65+tDSX<)DI6ov*<)`8faa&e?$SIK?tW4mScl8K7EZRP1l>|O>H(Moq4(v4sxmc?nu3<<0jTNBB<2m_>VsqUnMMh?)wzo&GH0vj}UGdVVznfKHqTv$WaU!$)P*`IVrCjvfy7(7-Z&WDNi!|RD&!r=&w(W4NFEGzH3INcr=ax$M_SZ2}0q|a)@KhX*-1s*Rs}pQnm&6yNL)BL~O}yy`^?7w&%PYTV-oojUNws%&?JaU@Ow_GdJi=99omQ4rPf+4fRQyGu6~N!UVMb#D6N%o_;0dknPDc!uq+L9b2$?R^s3sWxHjISfvQRmL_>*=Tzr3H9Zii<6%0^fLj%2fRUD?7vbg<E+<31Xv$vAbSAbFIcQsk)Dk|0DtL2`+gSAC4vD+POmu+n^sf&}<cm)}Yl+45;3_rHQ+{Z@5`u`NmqXGG62CI<dOw*r)a(Gz0rNw#`@QIH-hE`qE=~a}FfwXUX8!8Ts)A=F4Abw5Mcs!4+>4!_?5__vw)kBj+2J{hIU`?N`>)2iImyBFUu|)d2v>_qH{{mOKYYP%S``=|qZh~u=)El8v{*?FXnI`!@qLd-7eoj;bF~T-GCwkO!kv%;a$Xhy+<TcqTech<>8X-?Ax8=hRS+A9aj9C4INFR-D`Sb%xlfm|Axk={bMtL?fCE@he(eH=?iz^!zCGW1CFJxn`ZmOE7lLMx#54A5z_6Opy>JzqYjXI0P7K`l{h1(z^wA0EPAZnVsvV}cF1FtSE^SpzS5n_9V*?PGkVRfcda;hB=216?uRF#szI<5hu!#K)$WQCf{I<S_wf^?clA<DC#nyFog4}N(oIXrPFbe6z<7sn7x8Z=$W&b6<ZCi6GgHti5V|asxN7!d_N_BN1<ZS>(T}=qtN<diOfglw#%ZV**PZbN)sF`_7Oc9<@Z-JsN@Bm;mW$nK=1;u5|ly7($(MeTHsn&Ih!?^-41TaVWg1nU_n+q-~a~vR<d-zDZjpZL>5Y5~GRS(;-^_tU*$k4F-P$8pH!d5SK?(K!4lWXy=hzuz`1hX~r70#)cbJP5`&@1csPSmOVxnrLy1!1n(^L)2IvA0EHP9;wvvK{byi0BbCTM4cl4-j6M1{oDZ;g8*kRWwSOxuGMDgHYWqBJD$G=vYg15P~4FPomKYQz9uNM67FzT0%eTyOw`u)aJ!=hRxL%Nk9d3xOF9FkcG?|+zSylH~l!cIX94LRzTfxjw(zr3AEaAJpT2p`h<EqqGEQZyNjFAoFf0njVCgrmZnWD^u6RQ^AVkHOqQq7bUOU;5JzT^7RICaAy&hntfk8)jOUVJ+Pjm0hdWZSP1D~SFZ0ZT-=N#c>ls*3_7CxC|H3?4FAQC+Vg6G;ryK_vT(N?kLWVt?p)dWkv@{=raO${0JHZ6v+ujQT-A~j8zG$pYns`;L?RpEPk|r(Pl|6}N(dfCdrY!V2x?)o#P0^Dk*Rqgix_{F3Uw4~}uP}}`Y6q(zmtRwRe_f#=?bZo4?(+re^Y6H_?!1M&>7awgw?(3J8Y6k0)xo<cL`oa$GDz(WJpc^MJ@2x7K0z2e8{V@!qY>vzc|znA>eezIFrhJLMaMS<o7j$+O%m)Jm8}Chx7esYCT$BMx|%90RC*oSE(t^iO_LG7^Q8B$Lz@LrMFPnX*^K0j)QUa>J$bMu?=}U#yRWnXqLio9nXK2vmHh=nXay<+(>c|H&Nb+t=B(eADd#?d%Ic_UrNQ+ux%Q_))rds|*f`^a5np3AbTtv^$dl`Iw*s|)lQIg7eGJTUnWPW&RWUacy#f0C_GN+Is+o^pbiWAfVA!}gBVwd&{F%of9*W0_)MerIjj~sHj2ycl0jmmxhu*nWYYXG>$WLe8%dXCYMvcsXk#PzMgk_)mR<VnDkb04=CaD`^?Jn#)hT(ze>t{@A-2L?66!d4eOHAH~6jx_$+m9O)I(#N8445vK&GZIr|6_0%(y!)At~|O^BhM051=LXseFj=%j%;>1h}6GG`<t|Cq4!kf^^F{KG5W8XH5HJ}1UN9#l592-s$DiL5tG2L8X7J{UhuaDvU!OSD|IRk04lz}P=TvjYBy4HdnmRKP(`2EnuwYrC=Iek=+u8Jo+px=omQE25I|H*F`uiJ?)TayCz8*A>;OR3<pMXkR#9ZLO`e^70mp#iehkiBzIWlc$e<1qB$BDlM?1p-{~W}i@WD<dwD*67Ynxtn|Ef6r6mt9>vUjU>?uOx@t7Hc^kQb<3<hF{n&05TpG%t@r3B+M9J-efjLJlq>Zu%fP(eAjcQR5S)Z_@XgM82CW4dRV8g*=Nf6+6Y~g^EOWd0UdVd0XJoF>C>luI~7lXXz-fP~jmggsnVA^sD-0B-w0}{p{>`Ad5(X01L!30As8zoKMrdOOq$X=OiDzq~e>N0z^<`NMq0_iBTFyy&i)p;HQDlXrvFd>9ES?Edy$=e6Ik*#}k^zNVAfqhDumod2W_>$y`RPC@ETHT42WNDlxoYEO;kY05<~69pgbAXrSb?=C(jpagnZkmU)q-P~1)6aD1n#;qlPb-5aRMAYQ18HkUDn*eHxp%t+W#*S3sTXNXxbAu=~3i+3RLozeEvNE@+vT`gXEvXT*so<}`|7m%q^I1ATwRJMFUT-5qiIo@Dqz<ji?SWyid`;RSaE1I!3xsRUV9Nm#ohXc4g*r%~@Q^PPiIc>m+pVc$^>dH9%#93B$AC_-Hgx~4?Y`5K~R74G;ip~?Vb+L|g8!)Nb@bvP02p_?v2zM(6q#{!*T<_JqZ>7&o5G;%k0$E<h<JS|n@$o+y8KRkhi4DIhN?<$4QG+wYZL>kW*Ykp!Jm&Q-5J>x`U2<~=Jp?YznJsi27(~ZGKj+6_!M$&_uj0{oi6_QxH{UYT(HqPG`8NPkR2Vtp<f>dnH1eT@w|9P8t3DZzAR0fw!b?|e5Yqc9RSJiFu(}1|vKxAxfC7~4e$b1I9Snb=+S$Zh02XBm1Lw=ZcJIV&xcp+%03i|91)$a4dj?#K)&gr#v8GBF-Gsw_Rfq8@1Wd8!SM|dN{s>3`;}MV?_VoQT)DP@wH?QW>=@Zh+CB^@8zJkbqWuNY(5rk$Ha<vs(pdTd{s^MTtxh_;LKy6sw;dK`uM9M6u)97Zj&NT24Dy8Z(>b-6d#NPt1**8pi2thAyIhv>wKQmyfeD#TSj)~^iT#e2nHem%Qc(EKHLUA5Y>MpSuPIjVnT(3L=&_T@uxJXY?9BKKpnHK^jf|sJkN;2(ggaZJ9X^i9J&HC`(D?>D3J$H0k@ha>{HiVWb3cm0kt;jMLd>pM4D0~~{?(r=|sA^|rjN`)te201^k!*B<X3=s3W9~F*cr}gR$-n4HGaz^wZ9c~ZJP62$I&Eps(y7qTk@=q<gR#}Cg_<e)MR#5?&p!K(G7(27^nVa5L`hC>@CEauGF~Hxz&;+>F(mCz=MS43jea1RrbrOTd)CVQADLd2Ia7%!Ri@m0uLnT*!nJJ8Jy(3Fx7gG%&thT1wY2Ws1K6=(KbBs=9mofi5g@V(^w{h*R<Yt0=kd1f>s?!Iov`F?LZi+~dKSWuF-}Z@0{XT9C@u+-LOf!zzZUg^MLPBojz#8zC3}Ns4OO41$RO*`bxK4!gsLR9z2gNi=FKe9rl{^Naq)cIHN#f|?AVnECx+LKi{7>lEh6r$cOBagJ+Tnlazo607}S2na`K-@qcV@x2;P9rqaZ1KD;+;*jnF`Hu;20!D%P+JGV)6TLQ5Nd5B@Cg!`znvQAZQo^}_d7dX^Wewr9IxVD$?eMS|cNK&6BQn=y7sPOEKVmbszVLxI>r+#D&h{I#;;2|M94fE+G*c8hk-kSM#s&BM0LD!o>Z3HqcT8Wk(|qdkz2XVgufawgpSHX=oqt6j$zdf+(in(882j9IjV_&KeDLz^q^k+r>+Tl`VxJ($xkf6Xj9LW{6rs0FBw;RO}IAhGPoe)K4?J4`lAbNV~_Zixc-81%#5g8gU38%_IvsoS_@BrI1J`xY}8x>Umg)8&S+Lw$+Ty=ZGr{~4%e2V3ciHxpzl<mf_!{lPE(;i?#Tp|LOs+D=Qd_^-jScN}FnEjG>A!V);tCu^Bs5X*Din-u(-5|KTk7IA#~^SPb$3ypga$PWhlxuu9IgJTy=tynU?)n&-7sg`yu<Yq40xL9bl2Q!)(@GRb^23`^>k<u5VtW8r`?<eUJO}nHc*jA<J<1m8lj4viSq@)?ATy?YCU=BRSg2VYqlsg$=R_&dbfcRW$-99EDT&l6P%}I`rT?O~p^df-<G6($X;v+a+5x?;S>Or<--fh_=$({d)fob8Z;&x$S!GQ;;mT}|YtriE3h6<F`Za$eA{M<Bi2ycM@VbuoP(*xpvIF`JcSnD!PN8rN=+*%N5>Q5Pikg*6RdYP&F{(WFJ3a)z=d(Wt;nS&a0Q7RnV^*~vcbt|&z8Ct|!h!4R3&TF-+2KCzd!a;9bHR2^oX^T;C8*l^3J=M_@e;?P1<jJCT;KN=$_XnY^wnjxx2QU9%R`n<kn9~9p3UfrHdi8M2x&*ca$2w5dnv1fneruYaiHNqPqiP-C+9QuL8Fj-`6G{vfi<2k7T|hhB+PavK>QG3tNQfo$Vo=iXeyElS8|9<KZM^>IQ636L-M~9ND=jVX`tT)(i^$h14J=q=y^)gsvM<op_-JjJF=z&mUyI8*6_5UPScPde-fDh9H5^bMxdrJN)U4Y+_H^|U0Ft>C#*{_RE@taHM^?%(PMI*W_<rIl<dZ4Hgt`-3)mGF(H@{H45Y`51=hhymdUi@}BsT*JFVairP_!F&P!hG)S*nR|GGnTxqb`!!k}(l(|A!5TIZHa779;+zh8#K2IJ=9_(wH^2Gr|025$d(tWP~76w&0+Yf-nn2E>_rNC``fAbp@hgr6=AnaiQepJacA*ycqKBWgTv8qI@XpIz@D-gSM_X+GYS>M~L+(Dk*3odA0vSSme_9w*!maus;3`qo7ZUbH!M$_~T|AIHUI>Qihjo-sjR|Y^))Zwd-Br9OdBxc7Te)vf$>`urjS#1xeM1BMH71BOG^qk9O*>AEl_ChY%IDQ;u5mMNhmJVi0_)y>w8BZN(n|q~X`jC80H)hfvXm681+pCS!;BSZ@srGJd5?_NVLfnP=FcUl_^~Rosl7UoGLfPE>Big`z<Ib%Rl+m#Xd2+_FBmmp>%CoK^{{la3S}9S8#xZ_+EDlMpc|kiN1!;Vs;}lsLXGci0M31`T3`pw&DwG<Wmja#`tbm<o6^G#2Zua*rJ0+@FbaJ<Ij(Aa+B;U|aaWwwE~Xn##=H9RJ$8X9h!~EYgV^n2=;Nxk|0*DdKqoIv8^5W&ce2%0c6Z%~_AaSW2$+ty_Ok0H*KZ-OnDpu@IvRcH<~rl)`o~s4hAD!G(RCs7)_+Nad+`u`FN_IrMX4otB?+TQ8m&4orDdt~?`2AhV>D^kp^z6&YHtTvb*L@KCsM&dzZM=rsH;OuuckP)Ib2`7{FND~bggcemIfRF25EM~1Eryy6D-xEBHO`H;uN9hx1)>6v!tjKmr;#|v+6KMEb)sGI9C^N*UaQfhC>*P7%#?WkT<tdPkKK#S<kqGtSD(bO`#xhq>$b$}BhKR%Pxc^3RwG6*PwEuZJ~@*q%bPGUCCsy<*~X%Z-awTGsdL0X^9R6qbMgBYrV-qH&Xncv0X-!9h_uYA0!(Y2*!f&9-Qi~W2GWJm+7asNFvUQ0fQphDSRRR7G&L6Kt1*D2yBIZV+{aGt<_wxF7OR?wRO3zrR;I|NDC0O<AkzN9yK`q84aleEM^Kh3|ATRgVugn*IiDWH6)38^)}k;jL&ITp)(LM(;Mhea0o4T0C(zyK}Mi$T4Q@a7;By#<-asSTprbg31PCATXMU2>&-#?<*fPZh!mv{b<D510640cx_6mcZ0YVOf=<`m<r;V99g2qIA~(JOHfrWx(dck*Ix4(nL7|-5#8DnLq_?VIM-&X|u3J@TsEMpV-BFBab8^Oa6j73*>^!#Cv3#u^4S1MC34EgJ-{DYKDBVJvWqOnHMw{rEj+@kXH`k*dEVKqH`+Blur<JbNI0Z0>({HBI?+O3h=&aoK~bX%ztEtPT(H4{&l3TZ6CW>`GBS++}3}Yw1f>I0rNcs#6wJpYy(@YEH1AzYSKtr>6fJ133NA@SHD{%_<S_<)=+ca3zyTC);kP^)tyT-H|~w8ci?9%<NObBG_lpV<C7l|6urpZ4G$u*S1>tpgqtFR!7kF8cGN;`BR6PLr)>Q+x75<0s1q9b@^pb8hJ`~f*7YBm2;=`LKx5@vO(K6fx|5vmEh{YGHqDz$k3Afe;2Otm8*M{~KKVRnle=5c<sGHNJw!>v9Es3SmL&&<+xDi>gaMsI%Qh|ml-8|&t9YF(l~E3uBm%5TXMUYmjC&>K&RunMY3NMNfKM7m&np7aZp%~_M8lor@DEu%EQfPVB{2~gf-MJGOr1=Gh=eccj2fdiT;qE+JR`gW32{{yfp<559Tc!cT#92^y(r3frRK8n1xEeI4QW-%0)L?W;0Lb=w{{{r4-;JkqLP#+v<nphMofeJYE5+@=su3xr#1aiof6Fc{!wgw!W`x#0yg*b1~@pvx`R;lw&rd2^n3f}!6O8gY6(5>A0_!I2e*JCVXl+c|NRaI3sfCFtg9|E{3xhn`{eA;O7=udp{9xK*f&wnbnE;l%Xo3*?ijo-YmXfMZT27KkqP{dV&Q~?x#@(cu_~}rJNu22MfOQ^6#U2>51A;T*9gLM95{t{+)EG^_$ORx-omw1IEe9u)C;oc+v-La5syfi)ReYLt0UPOmSk<w=k7wo9Q$2<hqN>pCSw}e!hGTR+!MH<9O@4^>$6_uI4aqa2}lHLva+w}LTk@ZxF^Ui4b>%-IzbA#?VzjaN{HvjP?o+#^4_yc7F56b=2!s6bu~+mj1^31e2AQWD=W1l_ZEuqXC_aXSs1l{6pu~?QGQ0Zpv&&e<`T#~HF!bc^>$^$_a8R{2cWhqP`_j+9%!74Bh(6rg9pfV=M4@-d~Cjw0^QD73VvgDA-SaDfoj&kYgt@J?7+djS7z>*0i<%jSWrhA3el^Yy-V@Vd~#1xSTR>MnN5F2k;zRM2g`#y927`&^e#(9Pk~)_xUXSLQ#7(07covD+PihTfP1yg_rVv9g07Pu=|w~1D28_A@kkW6A};|#iYH1wO9bHvqJ+xO%Rhed@Wf?dAW7*&KzKVP8;U>>uR?9y+_?lPWT}!e^EQT&c*|LWAO{<|Uym+uRsEM*pXY+Wqez^M^ymX^57SsAu~AF@2h3MYjV~=7XwHyN?lR#pnI^9ejS48D&5(G;TuxsD`m0)_QxPx@vCSF9(5J#Sq*%~jk63A&oMF*+2joi?D|OAheERWsk@RC5(v{Qu!)Zf$7L*~+GDd&;F%jF8B+4IC>))blg=hWQyf?@&wLy^E0rXQ{NCSa}v{9D`pFCA?hCapfDP24i7jc4SHeMd^q$+!^2p!`|TB^p9&dLxj<2D&C{xO7TO%!HPNeHNS2Nlq!CdV{8A?0Fcp<x&CSN9o_$}JVeb~{w%6Q-hPbyA}}+`DW-z``8q4(E5-Z9)`4e4m9xC;+ygfh2lrQRT=f=7P-8C#a@vUrOH5&V`g#o^*Y@`lOF6dgo1{bVsc0q?|nVb7uXPm8!j(wrH6Vj9=b7zlb115THir9SE{3L{(w`e*mI)9qv#id36KCd0rqfUUdRa6`L*Nr7kExl7ST?s?RWZ6OHhw&ETv?gx-;v!Yvj7r6;n%o4E(8I+(0IjXoZ9VNKq|kC{YK_&@ow@h8rsl8Cc5ti2Pnfn*pPW0d5vS$+rR&>xFFeQ9(brxDH4tW*kiqu+<lg4&&v3S9~EA$c!2(~&A(DMKQB6;5y@voX_xjL<C*mwkh|vI3Mwvi+yp%0qK_Cds^S+U8JelMr$SFal(y!`ounQZD<$OtrD@klLo{4(Q5`&Cr^c6En`?eicS-VWubz9saaG*-syQ5;tEW&R>U-ex6dBhCa*L(Ho}Q5zbRM?BE?vN_5Ai4U0HZLR5r_UlmaW1UL<HxXG{AhrIP=FU{qlV1dB%BNMtU=gReh1VgO6eMt^1z}W=QVeo?8*dOXCQxw(5xvm`DsVW@whE6~+^s&nrm81N(6SHhxwyA4gTYHISmv2?B(Tm;Elbvr8OTv#yCH?C7Z1k_EbIU5g>yVG*>fFk8QS!zzsK=3W;DN*?SBFyB251Y*6HW!=b7j4vl=nfCVA#WXpY(-(J={Y;EO4o)le0kweF-a|>kmDnb9zMCDLRcHX!0y&5JJUqE(b>yqot*HG9;I>9RM#Os+TfACTXHF@(N~Vo65Mx^$!YmmVpVPs2xTmi+zBT@L$ChHWBC<R7L?I(T^gCpM#;~J;3m8n$JHCv;;&G>q_`nuqR{4mL}5I0{U72Lfuyev%?_g{keUpb>%qeu&w)|u37NIqgv)5jkP?6OGD-qe#mW_LQZl1-Icdn#~{{1Nejx6kKB}2%(*Xel!Z_jjcs!x4CU4g)OO`hyB)U>2Jj<o4T~85B%nIlTh8OF>JW;~PAi3WkY})}8zB1C4##>NU0sA1SPEOJ_iMr{XD>;Hw2l{n4gsdrlWT>K0ZP$rb0&uPqy^*E9fuD&iu`uqSaG;OSN``>?JwfM9It*#E-~`3lKNrxc7@4ZlRt40auu}_GJma8hDXZ|zyRELXyg|D1RGcJ*cj}|Xs>ckJ@&{iWD|{o?3gyd4(tiy0^Q_x3+^1}=@L-sOu^>U+CKC%F!aBbg($y5KM$-R`jmoi9)TYH@Jah3Rt{&qIsA2<fyA*1iJ7#DVyY;JZDKIn!A@Ot_+*j98DTapFWtG@{Si|uCiUJ)W{hayG^n71AC<!i7-UF_WwCWGGhzs}(c_)gv<#X+f^c6e*+xJ?U?MsZd>;#(gj72xBCeI$5)Z&W*7WU-$xm&qhz&0~pet723hQaJez^u_s2Ux;Eer~e88DwHbZ_l9$bG?ul4bk2w=0l}G48cmG=T^dUMT?j(@^MhcZs9b4F(z=WrhYmjw**<4XEW~M@wLFR)Q4hkodRLwbysJsz2Bh3}DgOcjgpY%Pj<I?MpbGr^z2%s>)%JF=J3gl9TJzJ{c#v3WExibpBIMB2a&p^el@{bc4<A>a@bbZ5ZJc2S+57A~>-`8gKE!0HbRD4YB6u%CM?wSu@4l4jIrxi6%^t>bX4_#GAt7$3#CP+d+Trs6ayUDR;@bGXX`Fa$O*4Cx`qRyt<<{AO(gOA7ZELJ9=$gSgOM;z6RQ;xM-<5+lGTi_jpN0QlVqSoGsjw34D!(by{ma*$V=1c=cF%DB~DFZz#>egHQn8onNyQVns~h@HSF&eiBX-e=?B@1E=Q-n(nXFjgYS6bsV<+Ek8rr_2E^vpITp<M&n7v^6T{+rj;7F=Q0;c*>98XXGyo*owy+Y=wvQRwiKyZ@fC<~Ol!^hQ7T5>0vWlU_je%{8%W$C_{hQn!uB)@K}LSFUP%BrON7A0L$<zSxdOJZQ<T3$2ra_nEmIgF*bPSDP3;~ISlGA;UtIeTpir!u^8oZj^NyEol4t%Od9Q4SXPa*1MA_mqWkQc(yE+dp*=ISekG+7+X^V~hsjNmx2`-o(hypSD;pUdG!n$NG0%aBW(m<$o6wdnkfm1dY<6`s(0?&oDD}99lC7IL`IAK}+T$a)G0-paUTq3^!nR4z(jrqW!U+X!Saw#!x4J}uvv0+K7Q*Q`@*U6aogI&T?l=CeAW95E=d|1}k8;m9hDRtu{Y}PkU<oCQtk@;oR?Lfm^NH@E#dTtMACpX+KiiA&6XLkb_lRJX*uJ4N|OoQf_yc`#1%@Q3QCYN>E6!%gRGQ}L2Dm>ROH;k}N2Qo^PHW#45phd`bcbd-~J7AZ6S*UT+p!C$8s0alH{Be(Km*`p%R6y41!Wp5TyBQ}VYJl2R^%B~pT<?xq7*a0lP!VvrUbo0V8Tjr3yK=FHOsiHcP`)zW1SuzU5&*#WRFu`d8JB--ymV1)VLjHP(u+vr*z55(y)V4;#ARIwD-h9(<Q<=vE!)X?ppG&4LKXlfPKQlOL^r=#<9ihONS;cDvKGoG&!HAdz#R#xR(&Fs4aUCLrY8*=zUMBiUc!Gq)U71Tb&k$7cf|J0J@N4@(He|}nqdg_<gnGX(StPrzw@k&u1T2}L0(aJ;@IF%p0YS0AV&TaTH96D_l@Fi&<NH?n^a`9;p7VG=o}Lwo$CIg>DW2B$Z_%_vX}-0zxa?jSghkihoT^oHw#VZ=^BE`^2J5};n$J0eR_z2M)9{9ijc?MeSd;)>?f<CAirb)0EvQQNeNVT4r2DURZ9A@fs;bV-@d+de_E&QJH2(5&XE{_P4Z}Eu)599?v2#=!GuHr6Js5<O$v$?i_0~m1_^g&(SVG|qjZcjV`(A}>6y~V4o9dwL`K2qh#-izh7n=~aohzo3D^n5BZ|2Z(4w;`NJl>$OodLwNn<EAEmXSpNVriO>SFqh%98tTD^lgYCT;M7lrdt=i-4&Gy!MI-sJSNW1TT!w8PL}eq~h((Nc1MM2jNz7n*S2RDk`<JO^{0J*hsU{?^vl2;Z38?HCr#N=!&nQCkD_$a4ruNDijaU`-NAkGN`&GyxXf~s>I>zliA<msgTCto6yK_+Y@_sh!F|Vlj~gAd@Bd>K^>>tN9XW=%XGm;m&g4gK2oSt3;+p6WO6XER$VNx7k&+2kteU1wuPgY7{%m3V8pAsC}XR%XXOKVT<!%NOcxflg`Qn(>B!bWk0mGa&^sWCCc@g@aD@H)htuitVBC=+o+)XTy3qzJIdTcatQDyuPd@?4c(0t+RB8l{^=z~fo4m&Q`6=>>auIx{#YcK7#Gyn@IWQVsY2?<zgOa{jLM9R24yKoAkE!m`W6*V-ikL@J5Wz`}M9DzOV+O>^mrK{&_dveJgqUo$&4U2oguYWg1sW$q&8HZdS>OFxwi60Of{+uk35%JW#J)#ftU}^+{f1V2@SC!724+<m+@<7jD2Kz4t}(=Knk~I<EVT`K7C;nnBkd`$%kg)_>v0i)T`gNN_Dbuf1wolxS-xL}R|)``SmMc|e0~X7XW?ve-9f%(i46990lyrjfd_)PmG(M~#iKKQT{H^eA3v;KHJg}EpUb?6mkmUgjPKS0j<a~9R1I}p13ix={u{Zq?eoNtkl9C>44y8HA(IqNl(ZT8`d>W*)}T^ho3ZvWTf}_Gkk==STx>2K@WSR-tx>_BDKU_gbRkbc?v8K4g&u>?NaNZX$qJ;%=bC`fod##jw8v+ollU#W8GtJ9bI2g*G9v9Wqsnf9lALjpC|heef5|RI?pOji!~p+Dxah=Rk3amxAQu3&m??a}4C}H$cx<FSp?JUM+|7oaM?s2bi#7>R5sOS3=Xvp3+rD1t$OxVR7ZK`X31?vTAeMk7-bKMvy^i&;`R1-e3BF1UFh$RbY^s{XY>3?pMdhXJUhjle-#4RW5zzEt%9_Z~+Zy%ExIWjlo9&rJ)Z0{7KAY7T(amPGoP)R&^_hawOR}TbiImHpjBu&-s{TkEwEh}krZ*r*X};dJ*r34#%Gh4R80}T@otHN)+=8BaU`ZDX1v;IY=`FY@fbnba^2XpT3r6U<Iae<+*tuk$xp%HCUg_id`@bawnPY`GymC3@PXYXelHQ8?^Mqu;RuH}y?mjHA!BR*#uuZw7`wr0rHnf^c!7FhUDcY%{Z>q+`sfQ;J$nZKHGOhO#nklF^9#5)8x_CZycIHeR&C0n;-G)<lf|Pu80)VHmZa7+L$bbKLrTXkMt#kuKL!~PhUPb7hiWo8o_Qi@GUf=4?CDaK%E)h)!D1)&`4-p08vl?9m_X5X7bZ%4-ZC*gz?z=$)9v}rRKH#y@*~1O#TsMZ_shLs53Suq1Whu+@Wszb>VV8kxd6MwRlOvdjmw3nk2AKY|USXJXVGaG=e?o5K*vLgX$FQ67%TDiSN9xNbl3FZYf840L*<{wtsSwPsu^xy(Zq!uNXl+{IsRV%!wG0m*RU5E+U%SEq73*q5jL$W$()W)gKmU#%P=(U2I-WqeyI3(;UtOgLPsh_r-kPAW8!7hNP;vHK_^t6*CNA|8q-C703QG-!RK@^L6V)RZ8R*8MISEC`EYofCXpjdw?E!)@uJ}2|wU!ff#+h8u8kT`55w5Pl91`sI%=mAyg&m#cUx^vFrh~=z0o;z{XOeU_+Q^~UgYy~@OF;5*f(+$~(AAft9oFDpS(#hRsnQ}gTIv@gVbh>Uv`LtXR)WA8H8_TA1dVY(hjF;4e9&aq@q!rN&1<doQ-`I28O6Yd&DkS9$ld>$5~_W!E9PzH@3s{tRodcJx}NX*y%7+fr}$PMUgke)Ku7sC2^N0BN4lr%`RP0?9Y;SPTz8*)I-5-YU=G9?1NY;QVIB|EmJKY&zJsb17>MezeRqu4y*v0|luX1BpDa0rRm-5JoC?3HNbb-8n`Hgboya%c_dunMh$$^Og$yM*=c}+>^rNM@w%`r=g(pZDa9X6;pFzX+_&IDH%EA$teqVJPqJYVf{<Rpk)QXsL!)O+ws3hb!TvW<q@SqF-hW*6v1p?JIVjK&NQGJzaeNloKR$`#F06*v}Z8nVCxp>{Bj^n{K4+m0^Sd~g+3MhlJKHfWK#oa<!z%#1Vq2wajjRMiC{{UQWv>^Zy%Gs2_g_f<i;MSt><5(4s=vQ9ZWMVxVEDcTHAZzRgNi30O;wBn~asD+_rdX{$?uI{$Tj^p`2IWmwVxX`Ch`<9{O{1|AbNoQdNakW1Cm6{y(HMTp<VbRI9wUz=Xu4-uVz8Uks~s4*+t9o6_^<pbz<e_0z#XDh#4;HC1KchzD439g^6@=s4q*jjpz+3x(&yY5MF1mmzb45Wko;p41i7=^U!Hd693?j0DEooR967q@R>sQ)r7SdTW5b@RMNq<_`vq=RJiEVMx(pN<Bxuca@;Tb(!Eg)T0&M2&e~f1&hQ{wL)7Y{zex)m(dWeU~8u~y2IC%1sraNVA(zC{1#U*UU=EEw$K>m6dWcDJ41+jnV+DpIQ)#(bbpWf-Aug?@So!bo|gsb-%Kc%wSzr(5fgKt$900*YN*{y&={d<<LDL9eCEV=MqX8Pp>G9)R;fD{zD(O%|a>8~G`Ufn<$bUp#M`5<y1jc6gl_V)RF`xxXS5cvZ{V-F}m`k#+@G`ag0S@Gkl_@Q54*A5@cMmG6rUom&#fOC?$MW?l*?EL6XYoph8OLE1UykTuazX0Qy+!=n%%>iU(#My}c;e>DSx0_YW_ab~!gMLy_6}5oHL@feF3@kPCIEzBQK9XqNnU$Ck(KqkadkOaDJr8Oxuadqi4!4TGft+zBoHh^9Zmk|}r)k#Lkc=k%J#N8`*VgbbRxImCD+?7seoHcPT!nVqsxR3jWljJDR|amw?huW3=ZjUh0D>hu_S$pUZE4fl2~9k1oYo`ISm66+?(~_QyQbMeDtGMaW_S^bn+~Fg4{~v&vl=Y+jb!2&@n?zBSJeh95xw|g=U=qlC$<}b+PK@|AJVlOeO#AJsEMsL?<xrqQtaK7%Om{Fq7bD$H)%u5583?1Zg4C|Li5)7Ap)5S1FzVXX1O_b)a<Z*!F@Ln5O%tR-NKxMM)<Fyr86H*oB0H|?CPrVhEx%mHHH{dKt)H_R!6Dni06X@(ItXJ3XbW?1V|~8^!@djG4uK^D&dgSjg^89z`)i5DZoUD=3IT+@RLc6JRh&s7D6XeYQz_G#1df1>~1Vi7AhpP&@=+9PMf{=t^mx~Fj%GSHc0ai+{(T<7|%$nU^2e6G5kb~<u4ZMPUf1!@fj`zXN+`Fsyx39L+bn!I{O4&{9)-xbA2SKCYtLut*El-Ln@Ft=ehm}7L@l8zBMY3$-aUpu`~YW;yA*`zFYO`HCdDye^O^@pR5+2q)lv1NYCG>fX=yb<c>F??9Qz(%@Ll=s99-2*k&+3uVJK`d54o_q6W5>Z<SfJkxL39fm7f&bLAdWHP~(W5!)bu(nIE?1z{kocQgg!PMThQ?<3#yJ&oFHl@|l^=XY??7X;(MvayEKauW6nyhE;_BBww|TXW)kH%OdewTNgi8?-o|+@OEXylvCSgP_o?fmUQv#p#9-*(gs+K}3fJ5B;SAL~?F0lFu$VU}+tl90X=uNU*ii#$w68$WC|x3YyB{KEKAHyCo^&ZqWqP@C#=giTi!w0$@Cv9l{w?vZv_^wj|JL(cFnL**N^)%htho{$F;;9D3vj>utZ01YNuF*7#;eu+=Ov;)fZBOpK@jtJYHxjVfZR;@;Avz|kVDB>Qx?(OB(-&R=MoHxt_txuVM52W1onK+k);IFAmD-J$nshElkStNen#(YDV6p^cN9q2(Q$%h#-SWv(ycwJ&2Q*!^5aqsov4QRt74#fE_QzGi67onfJ|`jU2_W)F2TMuL?wuUgD0iXG1<fkU$ohwTd7?$4L%5t}7FAfOT!k+|i==h;lb8nQ^GpL2yRD)m*Dg7~Vw{Gud%fY6;ypjeV4>JRQ-8FrPo6T(;##VaeLZf)E@d40MPYICGPw-Vd(xEh-SluhcU8JUxxA_EZMpIvhY4wi`vx<@JU$RG6j+oCJSR1O`h^wb0i+{GG_v_0qfG__>*Ab`_oDqTLV9jM1<6%^tIVqDf~rO0_f6RQrB@yT_a`m`9Wn`{gV6a(tt3!#?+BoYGZ=sYJXuuxJCvp!EVQ+D5f6GJn7MC|TgkN&#dl$4Y-<?jBzlf3Sf{uDQ*hZ21PmI9&zAFlq$*yxDpp_hlpp`gM-;(<e}28IJ_1McJnvg@P3a9EBw4n{>q#sLJKiwlbi&P4?Ur_<n~f@8tJ;V3d3B$!~i&<cva>`(!5Y}cXE$xzj#hY61YMG82W%cUKlIJsQS0R)l&y4FB#qfpl}G*pFJ1&tFCfdE4zA_Eh}0S=1^4+q^EwCKbm)Ra1503m}0PkX=sK{XAYk52|ZzGv?`V@1Hpz_{*1=j&sie!)Dx+-7#)hv4XNF39p2KQm>mXMll)0oI^+RDh=thi{-GA;D3_DQ?6&NQnf|Cj{z5B%&A909-Um)aBx`4um+8N&t*%NuiWXOQ&NY(UE8xB$#^)3M63&fZ@QjuvgFJK9<YRY?X(}NPoLy<6>*4|Fd_de2c5>xz2izp)&tnKkR3?&RV&ZYA!3+T#R^&iMqY7+t_#}6i|ODt}g#=FSa&AY`o4!RsOEd%zM>0*I_QRuV;zd%+TL^y)IYgcht{ar_NORZRY){-r+yCl04>eh4<*EP<7o#G2cIIUA@{hsFv(qEyEv&CK^TtMa2YaG6cFkv<HvFU1~57EoAbUj%g?fle#=ns8LOV3RxkLVN0{OS}tZjBVpSE-xEjzNi!k}iok{h)RY8>nkHrwDlxgXPUYm}1QRXDRCc-9&fBVwr~rdw0fUGI6CBz9i>=?Qo6Iv?ohi-cKbGr?zmqX`zyE{tP#Ib2P#N~6Drj;8!nA<o0TO4LF{ZgGNloe$b(cIuG`i4NQfV`VRDRY$h0F&OL_tmFP0~+i^jgVl2BfXp{iyv6NCuZuDyi<2RPtMu3`pCM0Ft2qlG)e|&Fz#@pmc&^z{A7>$wi?`wHDe0GcodwKwF?ZCoRf1$rghIa%DEDG3^ATu>@2p^D*s#*=i4%sI3<Il?xe&Lp|-~p(XW6iUQjTg!dwQqGwrZBXi8uW%>+1C8eks$ZRkPh%`-#rlvVbQ70;4gag5VERoh$L^dRRFvyOm|Dsea3R%?0q?wpFJboO0N)JLI7$7nz-PqJT9x9_>E#^YST?*B)v{H?jU)@C)3)(8BN8F%BlT>RgcyeX*iFuw_B_6JjmQ?ewfk4264@z-nG>gdq5=y+E&*wHNV3R2ViyShC`FuVODQRXSl}d>blM$fya`E}-hPG>Ai4Y^HOS)t@fN)YsVUz-zLyI<4CJQMlEh+^>DlwDPil$v)x!>&P^ZB?amZ*dx;)U%blOhq3Qz9a5qZl`vP^eu9@vz|0l+rK(VY5V3<gh|2sSxHw1tUe^g@GW!St3g$bkVXGFy9sjS}HOQAYf?{1|Tl_kjRA_7(^BhB_<q_$b%75L6MTW+(oNwAq5rBf><dQ*6Tz{Mn%Svgme_JrhsrhpOg<B8VVXtML}b=4?08%qu_+WZv$Qkym$=_KhQBFa(j4OgBZlBt-1e+rxz>}dCz?lD|UH1(GxlDtsNd7hK!)+(_iHe`!uhnYXnCV5toxW8XCP8SAqAb3<2Ts`LGY}2Y#@l`Suxk53xC#XW^3<kDS|}88VO8dtJ5`zKjF0j{ecg;pBRAB6dWFvZ5!d2E?WB<0Bd8@hVpE?q{2kIZTnm;XDf*`5=a#^p9OlX1knT5GPw-3(t;#_~URm9{kZne7#o<4UGtmh`UU+z;IyIeb0G7tgrJfUOgcoqE4q%(aG@OZF_voySa*s%ZKW|tW#O@TQgNrlXF+OxBu9$KQ&oC{%QKIul6?ktM?)1-X8n#;Nf?4MqU>|2YL=nQOqg8GcBk>#eNL?O3qL9!@}P0%`CX`e`d1(ZuPxo-@&|Vs6nx8)S%Gaf~BQp*)CVedhW=K;W~YE$JS=2-2Lg!&pvk{J6_;W2O*^(bHTu@bqT4K6sDtXN4^@JEluh|3W9-JNe~^2q%IeYOgf2HlcQo1Oi4+?v=Np`O%n-Nfv|E#z)Ef+hm{gc=t8bJVA@7W)Jj%HPPQeA+6HO>jD$W?h-z)b(^5`6D;SC7)B=+XMRKyqptSZ8eS}ml92`hgN)<v<PV~S<fiKiVSP?MN%E&mtH3GuTkXapSWp#8U01_N5Bsvlub+PD3s7uE}f(5fOI+qIyO0*<o3UEv?X;~R0s*z-<_K<=JS>3nC>e<>~uZg?PFTAoX|And8aUrVJT&fb;Vk}Kv8Y25Y!a&q`81bq_ml?S15|s%?#ca$2Xn;h;KucP+QHmrfwTS?swTlFfc$z|4AQ1>k3pJCIl<qVF6h?%Cf|5xaOeR_$pcEkj1PDrFiKrCNqLKk2AW6Xhl=KM!wGb$i!b$5WktiuCX(uHjYo$f0kbv&b#>7I3SQoF&eW+iVOEVjRRV!WU^U<Wd$S-=hHnJh%7k)mUPcO9}cFe<u1kDddA2y#QBC?)a$)h8aD^oTQQf|Nk3REei;Ww!zq*P~tGN6kPkdBk)xgZFss9snh=`!LFY9Rr!kboLA3B`p?sgB0dfg24OFnHtzNT5N3(vShe!q9;s!h0c_UCrTcZ)wuro`+2ilb=$md!>#wqF^$c)b;R@Fc%cYVRc0<9l2B!T_U0k9s})j7v71t&HA4`-u5nP9%J0>{mhQt>U_Go@A2@J-!W9i@APbE$#`FRn-f`cvqjxa)|jo&e9!%;%E{XIR_eQ=<GErxw_+ai<>qp`^M87}cQ#|3`TgqsmhCzoGp5OSsk$5Wo@x6fdj4)dTX)uThMVlV$*H{h=bFjd8MAC;&--3`$Lq+;_!@gb%W$1FcPg&#o~GkD?zcj{^h@?*Ox@f4#R`2{<}q#0ZDhBtY+Dssum4aPAGwhqnc`;qrsp!gZN_}ruOe^WAG02}QiZwun=JiNm%UZ}u(O|2AD8#|+u8paI=g&iW~biTciNu4sEeMT?DO9hSCOwXnR0dK=S^nG^gNmGRqqdX_31L!ZvAKXe0faSF8=3rvwo_wWL4eo=61}^)zsE!tlHmt*y-1OjHz!}v!eH1>LIRA-F(FL?OW~a-LIF*f8WQ<G5P#n?~t*t>cmck+QZw!a2OoWt!Jn1yRy^PeZJP!W4^k`w)Z-brS3mAYjtI8=G@%xs=C<M-t3mYS=pVx5B--ZV&XBz7{h+X{BW6e-}|w1-*iOug^zjvc**dZE%mCe+mo&8dpykZ@xdSYvF+(#e~#ga`OyJt5bsT3+%9jgKC|XAKl{zZZN*r3fAVVTb_SQvsB|?e#f%030zd*Yf*2qgkVix^i8#)ZI4gb>qsvgqPNSm;B^DAxN(f{yql^Lu5Eua(84MZ_01$p}@4Qgs>(;w*3dgV1v<zYeFuIjIX$S{+e4bk}<aSe^*ug=?;3@#8z*wsQudZ(kb2t=|doLx_0UCU9s5l7ED#xlkg4Y|okWLaE{1<6;K$zDUE-2~B>`B=cGbL*JzyOO$KiV<t*}h4cc$ial7XV|xM#Mbznvdlx>I;m9FRS#&xk3cGh8=Z2M?ih<4_oG_)ggf`yJjj5!#Xsr@)UyB7aMv`_r|*ekNa<H7Zx1C!L*(St+Wtz^-sC|d)fiRH#zrZO!mXQGo@@oviT6gU=zw-x%N4a6=mN@scMq}Vg9}+`Q3hw$vc*p$xo5B6<^0t$e?RygYn0{`v|4ZN*e*kyErO-pm?>2`Xd%towCTCFDpcj0H9iy(`kxDS?juKwAtA+{F&*ROu}p-lo_dUm1ulu@q#~gk5{1g!5W9MAbx%cMgJ`Om7(+&@4{48;%iJALEQ@gzbcU_^@^BUyS_ZDFa!6l3Rd^uCaQ;AT$t$N`U$s_{&VuYPp(ProEYPugQfZW8J5vz)hXIa%KnOkE)++zw&HFzmp{aTQM4ehX0&!J_3&GpSGC@MHsBJhxPkpwEb?%4tgKOk?fC~JR={@bj$ym2zdAn4%gQZ(9~36|_X$+lQewYA;tnuV5CfQ05v`uDA`W@}YNpVvDo*!leqT5O{ZvQ4>Ml?!FI6yHMSjmPz&k+~as-|c^*egj=*iWbUKVPf*G=wUFU2J=rD_OQNHduQPr!Er2N8-Jr_li40lJ-M46u`<sQ6(h;xIcS$=2LHn*}uy16)oV%LXx-pQP!^mdzBJ{n3b@84hCnz9>te&J&=!f@u*f1cq`s?}#MuQIkaZr~gX6#qNVm`0gGxcEgjoL^LW1EPZR;a1ek12Hy&kG%Z1{NI+zhLVVIh#}6jDCILGgaHiRvui)&Wanms&4cqb7M&rOder|PLvZ@0p>$!oL+W@Abf@lP6(n-WGseJl8L;Jk|4BeZY^#IH!jvzv4v#RKnlK?<H|CD(tYJZQS7J||L8U!wCmR<V=tIcr01LRIm5*g*9Sv&|&gS_|3z2yj_l|h26FfH9CGjHZX2~e(JD?a~Ydv@1!^jgW^v*;N>+<$8Ou=BSwB@jSj@#Ti)VHyE8z8$sd|2VWQJe8+Wfl9Q7^D6Csq~;rvWo$$F3|HFkUkv=`^iRDl=^*ojG0~!#pu>)LBnpTBVB~$AFQBWN?rs@o>CzvAF?<`BDB8c0w0ajuAks};r9aKeti0vQzfi}5O43;^9h5`zx1Ou<B5x#n9d`ES>UyRB+{Zps3Ds=M(65cu8?P}s{dhn^?tIaQf*<w}W{HvQ4mNzc*JWPZ>lHXegA90G40uHbq?UVGNw8VylWZ(zzLH4D$cRhIzW55#ipL=eeiMoWE$J0K`F&d@g?*xqCTIg-$EaFxv`xR0K~sMdLe{iXI^XT;U1r=8A8>@(iA4C>+(k2pfprNrOc@%ix8zP!1E8Z441Wl=vk8n#E=lH&k0A|<AGIi<qHfir3NpUS8J524>Z$_+C~}!F=c7MOVNOmElrxu(K^X@}Fd1PW^wqS!dLSs+N(4!OP!-nC-3?NQJbDS>;^vj(65ACOe+(po#K^)m@ZWgAuJ$X6-Y+nhKJFBw`$%@+1B&3)fmsg+KE8pwPYuS*Ei_YNSZD}Dru$B})0_X@JSMKiv<}Ycop{#b7p-S2y=SC$_XYYo_sN#7l*)QgX6r6d{fCUx6)j*U&IpI|nNHdu4Q{-2l{}#|Mcv|AhG%MFm3+CY^A;HtdN7gZ98+kjq0^DD@Na3%Z59;{in_U%eMa6a9f4g9NAY~_HYPS#A2z@DP#q^QVnTXJvY>x_r3qv~MVrsH?-N@JL`OHVZ{fq1+<6bZ8EJX+^Vx?Jb`zC9Yx<x(N*Cz@wC_EZUHDnT^+8qip2JG1x|67t--!sS8Vl?g7P~j8n2{g!z7C2#QEIP(PmOQYVJf+iVJ`a&oh(4*V%EH&Q+wbNSYL?`viJY@0~2(Cky+$`LUH{?EyroqzYV}~LVG0jWkOHMJxRJ}J6h=-F0Kns7y>>onYDl!70LkK0d^@w)>VFWC%qf79QR%BOtizo!iPj-LlN_r@4EsHh%3^TvVt>BO~PPloy^s8W3<ySv8~)XcCY{*+}rX-2_!EfD5ZMCVc^0mZk1x1u2j~AIFg179>lB;YMlWvQ~Hk$YfbH?n6gM1T1r$_!@b@O7TyY=v`^-ZzL~oDL0KrWObUWW&a57e^-gBQmQfUg_Ye(tqvPSb6ml?2bUZZ_z=HIYQVlG~;3ZxKDX`}Hk|0>S5A*F<^S+Di`VBQsd#nXEdIsEMR$v6qzXV@OY-%8C;0s{F^}KpJjVq_3{8e~B{T2lLmGroUlIq8u61G^zHZ9_Vtb#IT#i~-z=Pou`8dQ&rwI$_$4BLP7objFxY0@zdgX!K6T;qY}=*KRh8r4tvStqw~PpG|LvG7U1VJl4$Y|~V&>L98lqyXIvn2gl$z~vv$ffp(oQP~3$r-%d7>N`i|ECk)C3`J-FUN_#$?0Y2aTHB`+U4H?5>d3$Z*eiugc95WlpA$tjiQvq0toES+WKLdNPa3M6Gd5W8?%J{>>X?xbzj%GH7}{mmxxc(gc_5TwFCHg}%d>zh$@rE5;zLtdG@nZjVdTvbr_|CyV})p<Ppn>}X3|+^tI=!e73!lN?%k?sA|O$Gn{RT(Ny3#z%3>-&@a`UEnXsSj@oB3|u=40L8>(R}yMEKSUrT~0fVj%v2~2<%Si(t<Q)$vmRsq_WjulLV^=U<h2_&9eIXVyk?if`=4srw1jFY|%z+F5DOYC8qihbh*T~KCO&ADi+20KkuB1+K!tWfKh)*M>HY5+frz^j!SYn8PyL7rpG{je-Db{*6Jvf#VO7hh$-$1V`_;k=erabcO&+RM%sxyXN&H}EOQ3oOqYWZh3wBJYZgh6_9GZ7~N#;QwK_m8h<yJaVw!F^!X9g#%8M{1<HF{G8Suh-;#kf5MJ+IPfM_YouWzud#$L@>jur^yuOO6?pWOI7|%@%3B@&tjAMSN1(3S+!(0+iTO5(P6Ih-{|nWjN1iR;4JA7OC@~CF%XZP_^sx@-W=oomQR(KW4X%0uiD-Ud0o*q8&EQ@DO1VEMM#PN37uF{Jd|5h@0hFy;a9}z|{}oXMHb8PFx&g{IpD@IBbDd0L?nE>1*Q$&L9i|zs9?#VHwX6B#C=;@pw)xW-3V2$});f~MC9j7swb8!toYVPYoou1#bf->RfWNS&+0Y2}pS`Hf0jb?4+@(=Dj&A$06#$iCB0Lw^-w`}|n~Z%fH%)3|j8SgtCKK9)EmKvTg8$(g3H0!-s@>L4LYTF)({$0E@Pt_?dNV-Hwwyu4d%>SD^nCypLfuac9~?En%TotdLeI*a8>=CYv;tQj7o&)g19w^!nPNg=hkS)9hEd8OXt5z!ziR<_ktZ_^X(G7KJ(-UXf^|Vom}vyw#h+q0kr2Ga&D!<*Df2FjEli@ROrj@T_DjP28wrR%==Z5u?+@7=q!rv@%i}20LYvW$dO)c?HO7$T+Dl2#H5Xat)+n7iWcl;0#jg?NETnLJYn+1ZjL!0~XxE-JF`b)5-<DPx>W<%D0%%1@s0sg;sG1eLpOU}lnCqtHO0{^@npFF)d2vpygQ=edYaZ}6BNdrh7N1js%e(0e%)fkc>r{z;-n=56O~O~AMf$%Ll^oP~fm^DwrNKm6=X>*rwJd`zN@zR}7;eH6g((Zyns^O~wN8tpLap+Fxk&6}baGeQ#(m!-;k|S#1}SOAKI2kTb*8p`x&83h8%l`Di2V^@oT!r1rE0=3cy_#HOIE)ESl<zvxDPYzTvc&I+|3J?W|L7R52H#jZK@^e7m|4gfuzF4nk$}_(S!8V32@gNKh2%4bV3kZ>IZcnii>t0k-|rN!a7;28y^%!foNG&r8gm^Dux$oN{vHJp5@VuNd3}Um17x3I=z0jI7Pi)M2^AIZ=Ml?k}4dv+MH1lCGeqYZednpq9l-xwjR|&DOtt{Kq779o67*YG?tj5<D*54IdThAF5|vfWmKyEYqv(`c@UwRLIsKCE!y~o(>m2qz2Sq3_-z{t+*T1VA985Dg^$-2m|w?4G%>lse2L9H_3<mA1CTQekqiCotrN~Cr}7T<6lV<EC|w9H(e~>}3QJ@bGI0OuM;GRG?BIP+iiAbRw?%N=OtmUFJur(Sur0~5`)REat;>hx<VaLbf7;$QQNfrNiUo3zPt%Bck{|<BZC_a8vLL2`1QA&BDd_O+Rz*(W(@V+jPSU(%^;?0KL;s>KzWpB)Sl;`#;Rt&LHW>6&V^ULFwSfZtZE&Yfu~I4K0Y1c@X0n$^ECR+psYE7IDLIK4B}Vs4e0yni6-fM@*Ilx2m*tjrm`LCX#qbsq8LR+^T<O2yTD3sDW&s#E*`Xxu?3T8NE=1G?Wf>oIhT)K_bg2vC0r9ZO;~qSnN&qtwKr=zD$*FOdsR9ye9@1g1V=s+dJma^A@-PdkSjk7w=6^l#P%_ANc*l{GE@}wsD=W{Y-0sF1JHxkAL!!{(aA5X(R2?;7x02ifJ(<r98sZ6sMiqb0iQ_CFUCyYIClaXG+)i5nCn}zb&v{Yxr2JeS&|2^^N`-V}PvL0ho{XMci-^+=Rw&A`7At4YT!;ZS6t5~0%S9x-4N1u*gEh>9l7se4f==rWk^^Pd*=3jhd=7oD^gO^jt;Qf+bWA5wXF*$IYnd8>@o0cGAuV2Q$He3u+nt4m%y@$)Osgni-n(?b&`X%<PQ4`Q%Yj3OsH4So$FVaxzDl(^!JW0(o*XcS)^@nMTkTx6L3ro5W(x+4vmJv&L^ScCI>6mIdXXpcDwRO{FxiiA$|{~l_`!10N$*_ZRVbyU<_Ul}g`q7PR&$2ZnSX02IZ9n?15KM}OEK1rh)vgL;iJ^|s)cBm;Y4PTp5mg7?Nf~^NO0DMpuUa@ES-uqIR@-hX%htU%tw_o9?`IPpxucoW;k2<y`M_WdUF4YM<TK^z4-qqRaGJsc9c`p#+*+MQ~3euyuTTe2~^|ul=<|UIgSQ8+BC4B7zV7~ZLC;Yz2kF2T)rX&$Cni&vKd5U2J&jc2IFV<g`Dk61%$S!oMoqo*z<`IbpI5n-%N}q@bE_BUmqHhFwxz!mSY-WRB?U(q2(SnVO{<S&T?iz+ABx%!03x_dklKli?$4crxi~OJyamwRuEI+FIy}Lrs&}H<_+DVV<W8BR;dtBu`WuIlVG(86GNWGQNA@TTI6YJJt9U&+LPNH)JdI`i<h;3CN5n`iX|6YtRe`*L2pCh{mL7^UHO0HcnDeAPsqs5#!3A!5%r%2j+T4OpIn;j3uOMkS2{4#SC>W35EwvnlISjEbqj=zWQY?lrBepXL&;?Gsi+PtN~M$)QR?3-`i<#0(4!CNes57MM<s=sJMTn8KoLpN_x0HU4TGvG2d`k5%uO)G6%z!uAX~D#EAXtlmD!LKxbVTN)yu+(oBd#FJZ}`6vdVpTqpaxQ{bsCVK9ka+;t#U%JX;w$j9+a~hrW0Z`XC2EDbM}o@qM~=pqy5~V({b0^_?1dLd{3frBdkIb-8wxfH-vmp9rM`8qTDX5ZOvz(sAfb;bdl)8Uy{jywL(Hy^z4=ii8xYG&a~!mXZ(9gTf8Fr%jz=@e~60G)OZWtR6u82rbRRfPVDKLK}OVZF~oYGm40YneF?`IzAO*4yPtdh?DOd`+g%ZhK}sF`sWLP=Rz)MmM!p0$52k~nuIVLlryJ5b1qH1@WB2Z;L-LtBCd&GadXS2ae7)M>^3LsETDaT3X1$wvH>k2c7|k<pfO8n@!=6e4RX?X8MWx)H%+sug#d}Ga@$Xq?*Q9@Q5ofBpzRtL6+enxBWC?8NikcP$<u&Tjc(X1j(EZj2~KQb7z0%6-a~)yZv=b>JrOlz841RPG7a2ttITpqvbQ=dnXjpTY8pNnFcYtsd1FRV>@VxzicrKsSwIYfnqAvrogjfnKO7Y1_{oB>*i6>t_L%ILqaVSC?Qr-kkUsqphG3;V&?}6H8V2@K0tDo+MdX=MjzLK>B!q71cu^%LlanhDOU-}6dUz(L7cs&!8z1^UgG20YIreh0OlRyB^PX_LixP=KI`39h=ns@#)(m@iEx?pc>|*x4<=W1WsBM9ds$lN@R5szI3(jD{6JM}z0T1N*koU{SLPaz;1@aYw+JKG28Oys&PwW195=w}P5?cf%pl@6C)Vji^PX(3K8E|d!=ri>SdS>C^Rl@DFE`4i<0~Fz097Uhmy#W0K!ecBriE#+Zt@neOv?F`D*oTEToVJuj+OG0PV%U#?u;!o-ipmL2i1jpd#g)bSX_K4Wk!Pf@bi_rf;>0QDP^q}~TXvB+wO(s7M_6Zdw!t>)l1B*l<xgpFQGK-fky(Kkm83g1T(ne|YGlv)?T%tAKKo!z0zoelq8zOF;A)2T#m4ab&`8PC;>1D5+l0izM~f&%!Vp_aL&5$cl-nW4onGK8m(;gZyj6mjM?g(5o=Cypj#44xz-%z*17K50&?Ry+=3}q=RAviU{`1NY%BjJ@RaL<DRvAX4E^30HIQF{wzfa_7O|jg{w>-A%k)l+~ie)hAx}7)gEP?dOcsBdR4czy5UlNG@6p?l#$%YF+(gQ4>`Z8}259>}k6)gk^`&n4%LlAj)m12@T2*p|+S-e$^7|ux^A93<lIb8+SoPRc^S!Iy$9BQ^(Wp%*}i~ds%ITyM@Oj%}aZtvJOxRZ91Sz&@G7~En~5a+_?q*c5f)RzMhEvAr=O%K^)#0!5NE~99)dPngTTia!w=3@oBQ_hL4haY}sl`g0)ezvX$k6YY5!h|{;L%dxxl}2QXQ~`iHGoSH&>6C~*I3))4r^^EO9f<YoR7ugpV+`IOvCv}P9%jp=JNU()OhMV7%F95?P&7S3m#rDiM!oT~#ro!iwF4zgNh1;p5GA+>V=W=W#_jt619m_F@PcB{&k6IYclG)zNqfVH&MM!hnq%>!W`zxLH^3wTj#eE4)YFh#?x&CzRXEZR^nggnf=iN%9SG&*1g<=xemp{}72Gqpo+OYXI#$_#U~DoPH(_o?!{#E`>4b_9+QK3eyQ{2(F-J3zGDNnbEiCqCMgwJ!E>N=Z9AI0A16tFOSs2qKz{FQ>Ilgc<kUDUsTbeku6*Tnf<iFv0N<oe?MiSuo|77=U@f*$u@iL`N#7kV=m4;`M-e1uphUoR2>42UgDXzb>Oen2JlEP?oG}F<K5)*Puf%XP>NZu$hz%t7dQ@$(`ywne4x(`E?@JO$q8FhUFGbd(S4%C!_W3jCX7_0mE31rb2ztn+Pnxf`^q|BFNDf35EJPP~xHJma@we^R7A(;P)ntC7|(vMuM0H6*Ks1{)&jT}&H<3k?I^zD0MpiI;^J^^fEY_`<PV3ENE=Ub(Ns?v8OHEEC`hu@~x<pY6FAxEfPN0*}v4J=gl_NvdowQnmy5*(*Ozc)7nKyd2^mv!;i43sAWGRR=a`>zruq*T2Z0G4A{TU{#sZgmAWyQPNXY>euzDlZu>Uc(9LlvIX%8nhuRMpO}kIP3KjGt#`UbuHmjWPrlsq6$|O%wKXMsuEK$#J#Drwynx#cv88xX{nV7gnJ=urfp{fP;?=?Qo|3SJtPgUVC{a<`OOJ0^dFFMsTKfjoI$F{Jq3~z5|X|my(=u<)nSJr|NF$pP{tiaeO*=ikiiVgGCq6iwDR}z^(h#RNiIPa>Pi&52h-|!V7v#*xDqa!tj$gk3Hh97oHKAh2SrYOiXU>CB-v2A#Q)^RBuUxDan~NR%K4Tg*oDy-$j>jwYj_cKZDXZ*;0q<yIX^V{^s#`W2_d!Y==va$qE&J7E6GCOsV6sQ{+O7qJ;xpi{k=+P&evHNef!RdW`zUMz^`S=mubqpBd}E?{lYl{l^gj7<e57pRZPaCl8}`W_1O69{?^lVRB@bUg1bQ}A%?RHzmtsS`hr2KOyLLwteWXa_>Rm~&NqwSviQc2PqE8Z2n3zp>8S>;J*bZ>Da`AfE>YH-A(^xK9&iHa<noRzYQ2wFUH5bo<;KY*ehoM@LsaAdlpSA3Q7K@pC5E<ng<ht-OhDlP*cX8?g!W9Q(Llj4lk(g-SDS6&0V*k>LVB6H+5hF6Z8Ln?c5%<5VQFog5(1ZxF$(D!s~yOJ|1jZG4^jpI`($Dvyb3HDHb9^SEX2tUMG~p|fu{QaVHYkZ*aBM$1y?GU6j2gHu3J@lKG7!$c|{K(E!^qxOlK`&7rQ5`;Gr$XM1wpdqEOxrDLSB?ToeU*l#HBdlj4g3?Tj_V-=Ty`Xq`SAQsWzMRDe=27iNJk^;K?4*ChhejScpyOfv}ONXnk9c+>RnSr-{(%@1|F%g{oGof&kJRr4X}1$s^|cvgAja47T0Tno6DGhX6Kj0L~MW6sR^$x>+vf&S94s}{;=IG5Iz2)-WtZ=p#uQQyaLU$X>E{1Q)dEK{1;;c`ZOtVTBI7v;ljgh+y>x(o1|rk@Z$wO$$go&%i$Ec<+`xo)s5h<7WFXPuBFu_H?0;nmIq48gy>M0MD=aA$1HD4vEP4=CscK>*TTP~{P65@jC&d<XnsmC=U@VLrgdzI?5TOIrbblu)LgH$q2i$DmM8?OO^Es)%ig8W;Fbf-+b=k=v<}_a8|7_bAZH9-0*q{R{*odH`l_1D;{UdOZ_ZuBM|xddjugI+<$9PS=O8db8+ph6YKAj|1%vNCfQ}{#np~a59Rmxt&t1Ug3a97+50r{9EM$%EmF77UzieeJIzg=!Eiz3VD4vpo(zW0>nCZix?~+fUIV~u6RIhJB1kHEtSWK**uA7P=b!>ey!Jt?9W3tqr%SH0|C8172Elufk;FNgq?Mud^+mb=qQ^g2DGvvMtHT)OTdIYNM{J27fVzE{O0O9tU?qLnykDI5}gSlwR@GNG9q01t;D_Jj3xb^%OwGG<@hD&^C0vy@G-OMlGbL4$5wopop~PJw>D&FdQu7l_Tx(5%Z>95pg*)<VD3>SJAIm3LIn>6gwuqd2Un&nBV!aEqc%Kk(M(O>hH5y0uog3G5SjDpPc;+j5YF_dGXQUHc9H7M5V1rtEJ;|9{Sc0{73fPn-97>_Sg4V!Zwi56S@plq_2-3rtqM_U%jyNCykR#0bkHQ2OGglO$JGf+)pUN)2IGRb99bBMT&gZ2ZQQz|3BCe6MGF=<vgIX5Xi9ngc&`<%!PHaH8`EtIAtk8Awa}X&^KCfjw-lW@ICh!#-_NOnKOQTdvN70sl6`L8L!Oo9)ByL;_Fpl&j3R#!mJe~4#;3*3<!z`Cy%@qB6)A-{bsg0O>C{c`lR49sYEX*NG5Ewng(*T}4WHKr5Xop|BKnon=f3&rIlr+x@n(_^RV(s5al=8u`x`+SdJWA`DX0dOqA7_Q8mb9hj8-Lr_+QPG-(J)|M4VOvSoVEra{{FmzA{snypsnHSa|3FRb>R^9*n;C^QJPYPFY-*7;!o<C9IfLg@Ago1Pc`nNZl$?fCpS2q?zJwuaqdwlnD|ive5=YuiEKzT=fiHHHM3t;0WFy6~+wCr?f{J5REsza9N`Kj*Q=WWj}Hk>2g#hfN-LGIzPzMyUt=~&oKz_K`00(NZ7AIsYMIjnCbKRgf}Wci(9W2t-yTKprFtnTg`<oHQH=6Zy!rckEo`%XW3G*N699l2q*~{yTT!&nm&x;qce(fWPe&Vq$Wk}^WVUw!{F#x#mkh5q<KX_^v*e9AiNgDynS6oW)6x*8EBmjX|e#sljrw_)BB_ZPVw{l`UyAVhyoB}8g3z>tlMEnkG7qC50#s<l3MqBI}Dt|f^>nH!93zi4sJ$Hn8c@!5<>k9%p%Ub7>~&T9Cc6V?3ys1rwQ!&s>0xlu{@i&ooQaG5<c#&QtnK~n5Ak2O&z!tSeN3sn%SW7Odd~v`Q{xsjGo&O)@A&OOD?cgJ6!U%eidnle#YKPFdn;U!RWyk!CtF^f};l;9*PFH;bQ=twuMNb!pqL!!HkbLjxUILiBR?Z#87a`Iv^}hlSQEb!{-c3g*0bcVOM-bTY4PsOG9T;87q-lXOFmw`%hYAXOF7ERyoA~gW|Ppb=KRyl-}^Y3(sw<iZH!#htXg_NJjiDZC|PXnWOtDVVVJU4h`m9<?Ta+x87i=b~k11;wSja?TtG64l2H%V!$Q7DFIP$OCZnB@ZkCl@gKQQ`plxnEszOb|81{`(*Nc3nibBEiRbXhL<f|*;nV$pSXj49cPgtv0E)l^kKYw<3=f=!CD)?_?!>1g5#v*|?&5)(SP*OSDI&U?RWnWWd_er!OX53wl?KT7GW7vDwpE<cZvv)wGR(rx$8iWWj9v{^Y1=jzo1ZJPW`+}(W=d&d9QKHc5P0OQrZ+!51x|2Rw8<4#e9xWl5IO%kyFx}DX^ZrkRtb5u%ctjDk~x$5|2j^yp(SHoPrX^t`~*U9<%}>+Qfrry3^o^iE8`x<XYzCG$6fP(b{g<;NBGI3@BjB}une8U+W64kdr{)r*3qrvslaqaZ*<UD1<3lEfqQZWDkiP-8>!<N_;P2`a>{38ctikDvis{)FPaMniusO+ASV?I77OvFH`cd4+o+mj#GQ(_bLPTf05j<kSTC>R=KyF{k$Q~u`i%d4Fa~oY<3hEfiTiDqP~OI%7D)9;UOb1y0g>g^&h&S`Yh}A;s^v1ZN?P-nfGn+m11L}`z*W>4?nKwHEk-4a4H4W$4P5@%E%+&EG1MMJ4mK`yY<YWcq^kVbf{B=V`qlJsn306J1yD6FE5x#VG9Mh+XHFcLUDOn|R0fNE8YcPiJYT*j7N20^wppAJ0Ukx~w2dL7D=To3^A<)@&X%NSS_S05p!*H!tQOSJ@hkH<A|ypT{i4LngS;SOaLmYuIp-fJXHiN=llzd<l_(TH7S^ZE5dK(lpfg<h5XI~R2q??Cx#})yI`3Lfhoxgz&Oxyz@F^D*)xlS)aZxMw6D8vHM__^9MIwk=KGMq^AyqKUAygM|I@!7E!-<70wG5D_DWcmv^>|f!yjsu4zf|=zrt0e?W`y2-*?<Qy6%Y*J#YbpXju@4Av5($W&Ihf}0^2H8hXtLp<>BYx4X3+bl$24J$jL-fe#qJjV_{?DIQ=N!yI%#u*1{fPP*{zmH#$kiyn(7r#^NGd#kjre(Y>JX9~iK*s+Wny?%z5QMY^E0>?CFbh2IIhL@Nk+W|7Ynsy>BUn!O!OP7DsnO@}?yZ=g4gGP)e&NWvV9>Vfn(fV0TU{aLPb*50R76u@tWocO$rev^h&9y=s^@s!Au1rN=g74&|AWYHx8y~@eFT6~llyA-L^^%^Zp5UXsgC+65hK1E*U4BwFK@(K(Ti=`-&AHuXFb%fYMvx8Ca3!O0iV=<^0`~JW2>UaC#_G656sqHBcKVnRx!Xqzmmlxq()BC0yN##Hay;u;uWZbEyo~31N0Hx@RmBbhc|0+maw6Jpx(j(L}TMJuk&$|5LF{G3A@BwYvfKa(y@ix5PzSU1vp(PUT)_a-D4?O;;x2)MQJ9WrjoR=$>_4XzS_rRfFgwsyWU$_BFZdlny4@@n?s8&{#Fc^6SZGH=DGdt{h?Gc4Yx!}8s1~#nCHEzQ^`N7T>pPw1SxVHFMUd3MGC^c2*73j$kGc;%IOUG*Iu6g6x%}bw)wlCEj2Q8sOB{gfevD0o})*zcqvMOUZ?N>C>!`C^^k3VQ#g#1EgQUC#J?so(k`x#boPR|s?L8275hYL06nteo50PVV0#cG$!%cPR-8tj~B7}P2nMtN<zXZK^pPyOk@(OFo3xV~<o$`kB$4wZWitc?kWKcSmJN$8bQ=p?bI!U3HV6<7<RsNB>$ERBYV*qaPK;fq-QjAe}C-S4*)lxM8gJ??$F6p*J(f(!mWAM!3VWkNZ`+KO<>)9@yBo^@m|f6Hb92_ULkh+^0VszC=9^*g>BEa=S+5=A<G4bJiIr%`y+t8ZZz8WjB=vZ6&yfbo{TM}xgDF{=Pj=oUm>Re&0OOh56~58kblG80=obBqNrmGz69M#ak>{cQ}`{M_+XZN!@1$+p_0P>(|*ayO2DAW_M4aASI`imjIzRiOm^{Z|_>+qW&HR|?E`_%qabM$?&!<yh0+i{Ge0W>1mP*Pxrylg>fhYP!p!($sYbEV!U_HFdP&zMM%n+0hkY`=X{cO)3I!BGsF+!={^^4+Lsoa_ni7I5HmH(NqwYlZc3n=Gt!?Jjw~KXHAZWRLGgMsl0?WM|*k{DhQ=hya6+6bdnZ%POS7$qRDhy=UVEB*B{=F?#N-T2vlVlTC{ulW?>t=@j_p?v%E1O$(u}!7&eP-tF;u4=&fY!aPf#f==OuUg%-vY@)>pz2iZU}&@}(&I{ZQ>igbgb+_9;1!AG3)u&_(<n%QCO3-5?ClsDN+S41N?_Nte^m?uXhn}>r+qh@=MPq$%qOJ|}#9{d>?ElgwXhm}E%{p+}M6Ro?(<)TaSBwgYB(OHx7jfYC)(IVW5SXQtup0j4&rV?Q0(nF&)H(@e`wual#&?xQz*Q!)MuK{!hduD{v`;r~=J;Y*xlLJ@ZVOp2^300LeUO)G?GE!Z>l|pZ9kcIeXKJR(<3<3#tLtqj1d1H?-pj(5~M3KvC;qE&g1%!uwPZ+S<cWQvQFQ({-YH5=gG?yM(#+C<7_W5z=n8FG^6}&j@Rhg=Lcp?pEa>SWWMr$o%M|kLwbDUb7{jaH?;%wcDLLtwH6rXo(sGz|}&P9nM(Qea)S#@V*ZvE~k@BByLWlCIfnKY_db$-|NFpTXU2B3UucU18LQL{z_+RY;i4;|OvsOV`4x`CU(jB)pI{CzwqMQ2g*xJm8?Xe2?7?ha)_WUjMT_M8S=yyEkbDNUY-c%XGb^hz#M8og&Wj>JtS^F)n@6xkA_f&uR5{)gW!#x?avO{0#ZDRibYoX%~ST(AeF$$itS)1=dDZC`Q_L9aptST9eZ$Oh{dGe!Klj5H<q{xa^|fu0Xv6`BLMb^!$<O2Ub?F$SLBo{fR1aa++EDDH(r(%rG|CmIa7?qwQII^M~;wro5Mmg~BgcIbRp>S{cH2mj%o1tp=IGB_7aGJ^ByFod+8uU8YEZ|tW90)Kb#xEtR7I>|dS@&0#g=wiGr58Z0UWuY&l0%zz7P@SQrQLf}t)82j#Ak9RcTTmT;ksqiWsdv<&Bb=y47l}sNYpK$T<SDle4dPzAc3|>K3dF=B&7}HtYV@=KV2LjmV;X~0@Pe@Ki{c<`qE#OhE_e<Q`oOte-{3Hbe=yZ#JeOm3@3wvRSm8RVM=WiPRWO?=rig+@X0DE&qQRAW$i!SYKJ*EUgR046&L1uGdUQxi%hK(P=vJuu&*9>E1667dF6jjn>w$C-ma@UdfO^U7dmCgd2@@seol>mI*IJF6`J`UMFX)_Btx~iEh!m6*jo4eVTg;96u#-;7NWgL!J7P?%^Qvn0xk~aE`rd^3OPjhz<uY5n4XC09Xi|$k$uoYNK^7{hHHV@^&(H`_Bt6Wp25&b4YyYr6ECq}NWP?_+0H@6grMV)9C7?PSIWXJ3ExOO$UB5H}-=JjEyu-YCG_sj3V?C05tef&*v$C(mY<<3^>h%>E)pUyCXYR!o#Pn|FPZiGJY!Tk>(cOm%PpGClPr)}{<ZF=YXWX?xj^9ewTg5g_T$cpClnHKpzlxi8SOmbR*>d-77epSg61cixszxJXxIz^<ML3=1L@sFKMdJ&Nw^_&r5Tmn5ew8Y~mRvqW@|P%J>7O;i47wTjug20k*%rR>tD<e=aM>_pwn*p{A6F)%2m-&uO4Y8wteE!x{`H6;qXvVztvxSQNCkfy9+{4p<k;@JdzXF;*2JmNzXMGloyFtaW!t%VD{-y*4wZVnE#$rnz|<TWR|(5Sy!AVGcm^&-h|!jiyGY%PZ9PTTn+05zsi-k3<hW5-n76#Kk)bfbuNOZ32Gog9bFib<CD|q%8MuyK-Ap*I{<j3N6?3%x<F}X2lM@syOuOU0KK-s^j!p7?C;}wn?ewc6Q1zehlx@hhw%b=++uSOl?^qh;g2m5myPt8scv2k_pv4QKR0&is9L~uDgwGfLj=zJgyzwo(x+>!6br~Bpzvik#-!mRR(SUIgo46)tN-(agEasp8%jfcJ30qdHI^LWE?~>iY9!+X6JAJ`2@Yi-JByU;58gXx0ck_XBCkJ>?JKl&vr!QoSU}3`(l`kzn>U-!cq3H`C6{Qop5`0@@kf7JvY~y%w*wo9&;DbPG9-E>*58Z!9L5KH)#n<waDhjkTk`hTDTs&Y*0t5O*R3CFB&}yTe@)jy1Bei0xBDVJMml$m)t=A6|m&PFhxTT;=7prrB|17G?Bhl?w0asOumwn*1UlS<zY#HIjA`-+-G?&S2(yy3LpBg0D5K!&2SHgTuk<5jK{p<?#y7ByU{xMt90m{S<Zo*UY7$r{Oj^99Ww&0FDpaYHh%XbpyQz@PN8?1ZxEMaCz*di^FIc);JoIFNnWh8`Vu%^Y?=~GXf#A!fsyR=&9mzn50kA4ZmS`7PPCgP;BC+Iv=Cwyr!`N%o0MH90$5<@WXqzOp&I{*<>lmNGfb{GQ;xa`5P5iVu8*eE#S3&=>*D1i$k^aarTZ7U@POCs#KGGpfTEm?QdHQBg^=XzoHkQL|{<f<xPuy`{Xx`)8hn1m&gj8~z$&#Z{x7@_cy*d*i`N7)D*$ErM()Q=0TebR$}L3o6mI4K2_AY@rt@2xj|tjvInW-;lf6UP3!4LO_=WX&G{yhbj~Zs0#(-96*Spo&EJ{#=x;R0Q3F&Npa}x|2g{zWHHZVI)%6u4uM5?_PB8J@(c8f6~5q%DFDm0=tcjc!W9}=u~gQ_L&I)+Yu1pulNKe5TS$BY@y%-aZUjGY3@`NDoz^{<}lp>9*uYbg}GVhPFc7r@Y=K1k11i(=J4?Vo#_$Z2x$}-0is&#S+$QmG(wZ9US1avE<8Li&s`33BsZbRE~0Ne)=fNF;N<C%hLMg~JIH|e5Po4+qViJRT>ea_x$IAIRXfHA@1RA~^_^=u#e%Q<DFIHIj5h04F<QwtOR?x+4gV`nuaq%Tdpz=%G<Hp3tzkTgyLVH1CsYiah^M{3NCfK%f{~u#Foer<Y-ALIJsDyzyQBnxOP7Nn(dcV!tEyn!v~>^wwjC=N`3)^N`G&wjP{8^(1N{)kkZ1zKux6JE)Sx@{>i-gw$H~{NEHA}69BrwoOI_;qS|0GPdoDWjq`f4sFIwQs9>TaINF|kd<_$7kc~pSh#oWp;yKKo?oFV{e3<V<R%c__oHEa&TeU``(eJfc0^)WyaZrbQxWJO;Y01={$kAgk)zyK24q(iVkNTfSQ0a%~r&P0(-VH<f2Uce=q<?&=`A8_+USI^K`^+JWj8#I4+{q|BaaN{j_s{vm|+=glaK`s|eq3%laOpr-E7S|iUq?zR)ZD{8P@hbr4(Ye+VLok@Apab+KPZ!cfc5p`GA@IO409!|kyy?(t&lN&$<m1F>VnST9;_H|l9fmHYkH;mcQ*lk0Q^|AUd2N>UJBb5#)m|pB*0&6jY`GC<8YNuQAgODF+9gfvUf@Awy&$&fm%n%TrWjV%ZiCVnS)ZGoE!j$S8PS%tQoYuJMb!a?Ol}&!c>yXwGi@49#7Nt}#mh`59G2GA1Dq7`7#hRZHc}UPaP9kCIdXLGgAHzHzRF^6y&sza;lUzG?#}?fb4vEt!sLt-`h0J5#y*FiUSg{2Ph*37=t#oATJ&hbK}LFfh5|)H2P8{^m{NO`Wg}yg(%lKuDNrQo!gx6;$`XR*XRv#wg<zLpSUuC*P<GAEA`S^Qc$w68W(TBT6G}Zm5LEQh)8$z6sf5aWB4^!c6TgBw2JqI_Q9&%;s)+jmic)5g>PULTVMJ-vz-IkQa;16jn!3Fva7{Rj<dtE@g&S+I_SmNHdA7l$F=Ie3)KL~ahLw2R^mKUuIAyTcN|EQe)$X=0?1|k<Qp706K@M3PGy}|eKs~38nGk4Qxr?d{5aT6KmDvjVF{e*hFV+DKn;<&YkYNX>Npby>ef99a(rJw#0&55g(Db?D-yKA#KoS&MkpZi_Ss|yYW&rWT4Er+N=Bps|G+rF!8!kYKWz`$rd$y<rN-PNtjd5)cWa3T8ThUB88JCIX%B?q%DI&{?4u#%S7uEE*-r6_HRht%fI;c2~lz;!|?t#`Qx^Z~*r=U-3<Lwe6(1eYb0-*y6_4xtvh8(>+kB~?;szpDy*(TMLy}%1KimU)B=WnAAejiv1@0GJ#81sJ%H<K_d*Y}%NqTuMM2yF#4Gg@#222QQ&GW%Jc9Y4GYZRibw-au$FFe9!L`s)**F!|ccaY<Ifa^{Uy3SKYYasC1njDkzJf%!4sMKDh-B#C2w1gY0rG=b6njNgsOZtj>-Q}i(gVkHb7Mp)FbqrXVL4lD97{Q%0$f6-jlOfzZ%k59z~7N{Am8xfC2XWUtvL$Ieav%iF4RYuzBz=phJJee@2=VnH)@$FPY!?M^i`CMAS2vlvfH~{wRJ>0ZH+3JL5Y<{T$-FVQgBXh%G@W>f7N2}+FO-owv1KljKSyHtSu5VaV#(5)BP9*6Fa(CX4G}_KJqb27*&pl<~oQt@)PrvAm&7F4@=2wd^pj6Z?>*<ipw<C#soQ(|n=KG$}8m$S{5?C>Q=#WTd_qGSqqvTT3k^G+!kB#J0jgALBo;^ZEL6zqG>V4)giqZzLLEfA1H^1k!Nc*HpjW#&EC|U<s;#&fw46P{bM-0CrztLH;dLWHcKs!+O53VOaxB(-n<+azGA>V^Nch+y7>j|LW=lBz4MIC@U>WmC|T|K8oHXz_#+_JMiV;LWTRB9$&N4o#Rd)@B#$)`61oaAo!yUsBb6KS$3#eld~Ykg$$fk8j>Ku7HJ*{elNe_ZM>hZny~2^9z>DCv2I8Qpp2wSlj3LXzMsnA<N{UK9n4D5y;nuUiNNqq2tcB?0wB{?lNf`Et8lh8>@f)Mv2b9-}xo4wWi^+4uKNx8UTXz|){N{Z7mJljRW`a!MLIUw>1j!kfOLpQN9kk{390gW7*F^gvL2vuAJu(Y94Chj(*lv`9~k8m+IW{dl8WCxwI|DUpo3S!tXR$W(oJUK>$Pc48Ty#gj8oGPfV8YzRT_qga;xmO=95#_?~z<p#QF{?;~rJY%?il3gGJL_svmE>VahsBDbLfKRs89fTAEd@P6QzE7JUz}pRIyaKiIc0Z6CWCd=xN(1JAST7<>7)zNpd|4D<^q<4Epf2>!KiSN1S_OgYW9udHT1t(2B`Kps?pK0JW3LgGk6B+JGAtg6_g6lDlKf|B?}4lwFqXIPrK&7p$_0F5Bol^f5vu{zfXqWT`<T02{v~FENAV`MfVyOm|73FlG~2fmHbK9h`#kM7wAE0GPs(s3P`0^5!2trr8wZ}r=N6iqmqG1xUvn3jc4}a%uTo3^wxoeQRLs5^18suJs2F43Q&^6o5IWL)(yTAU#!zyvX4DYklbMQwPjsIA7c#Xsg@g$Ia0Z7hC+Q{|UBhR~p;kyeVgf)%b3uhrqX)3YI8Ix9kvpk`>?#J(w=yl3qLDhS07Cf^Img0g*c<c;>+Q{~uqk`8!xzX3oC0Ph4s!&xN2@R*+R<1>ZlX(8amo%=SW;ZV2FG%mah)LQj#IV&O(?)ODzAym8H2*7sltLE&9N?_Tm|<pRpNt+aX5=Jeg@5Qj6};Egsif?jcG$~_XMhXv$BFDceuIJnfFh2YGb^}ZZf+yLF9MmE=M#iMc>beoB$rU4sv!$pt@qE)oxdB^EoGz$yz^BbwznupwZE~PTtCj`eyTfc|w>}Zdy3fW4`novZypqGOZ-i7>P($1twLhZGtfs0dmgt!9VQc80I_RHcG7EX>t$R{InV^8W=eawW84qFW%X0Yhz>xOs+Nrhn@yn#s>rrSo&W|r{BokN_eARLr`k<N;)F5F;3|J6Xw2+4lpz)^~NHqD;&AW+*Pu4(NyjTbWk%|<jAI`JP}N12Y<<WDzx(;@}{;qtI(0qZCbXC{f`aGkTK}E<%kPC&h$3xOX+??88>xZ;|2sc1f+YGQY9}yRC|cCk(XE(UIpO+2;->3`<xJjfGYXQi-%YfH1}(;gM1Ys!PhLPTqNIDjEDwp8%_q}Dwa&cFDQfB1a4D|)6|A@>a0*bIN`|_eNBkrCt&U7LQ#Tct_WdJ8{E^xw{Z;VdsxUvf2M5x>Qpwf9Iqj#V3wUaxXBX}!Uc1KUEkYt9x40r8QCmu*d_D6@0Y&}n9@}#OUjk=oFsqeTaIfSW*O^FR3j)oIgD)x<4m9Xdhi1CEk@@0Ng46xQvyyc#yF!j$r<K64c;TfBzDunN@Ki=uosnW(h?XPTbct*8J2Hd<*8w^20W|4B0RW_zWNSq)d%>u^8)2xw+RP9TOoq4+IjC%$ujsTlYuN8@;-#nYJOIXmp$GhVDjED%Fr1~bIkk-GuScW)fuW=1zqn%YZ(L~Vx&lF(u>{8mBf%az$!~l?*mk#6!{Ch*8m#YY#1AGNkKt!FbMTT=q)7vz`;3tS42c2v!kjid;x+1djWg_(&qlc#KbqEGH2v^HN4?;v)im6X4_zOnHB2j5F{+CEN82NAdS&uVa`yGC~G959HO!D1z9sf(@r5M4#UDYvFjIq?PH_4MiPpXgrFsa(klo`0>v=@gTlg@i^L8JZu_`{K+e=j)W9fhi>&t<aDe9>q0E6-sLY1T+TWIj8<eRJCp4E4!-9>n3qmAJpMcOJTd#kbqq5LUURF2?VJz<M;tdCea44`3F2W9_BFvS2<ziBtkcCVSonIa{&O3md3zUm}bynEcLy<J7;SAz85h`Kiqsq-gS+Evk38mUDLc)0sC0rwlX6M@1M6URQA40E^m38AT;cAaClu?`#)?#{*R%&i$KIK-hS#_Iua5nbCJWCWX992jdtql@r6{dW3kKY!$SjdHvJd7sj3OL!;CFU7fgx#TH8pvt@Yyb*CfNNxckN~1l1r!0)Bn*}%RCqmfKIoI?nZ6#|(T6!8ZvO;3_D<38<}&iIh_^}}ELdhTGTNgd0s%8Q95${LLSRH_;q1u%hX}(h1cy=&LF+@06C79*L)fVtB;OH~*?q2bMv?drq+;%4BEeEAXF`YyZIFm#g3L%vnpBQW6k~ggm=IyKc+HD6NeHp9CS>G<u<~-sLY<>$co}X5-y?log!oHPZB1jrZyeOk&~if=<P?4r;^xyV<`^ctc&HvkXfh<dLJ?fnp@?X>*N3C5E}^t0OgRc^K^Z>8sW64@7z}E#{6)NUMH)Bl*)%8*8vSj;%)$+FBPh~DAamjPE=LiRIWPW=h1tp_%tgn=l^1c5i2kgYAtD;4dDKgLQ+Wyswu4)Y<V(<RE;Kl$sGt4t?q*Zvm_|&n^-NKjt}R-_Go5GTu`qLpRw`zdXeB6|>O#TkCzK26+!E^9uUTUxL6NeRp+iFRd9Xlo(H<I1f>0So+JtwXX$eP<QaX+DlO1e@3PtRWj7SLg8u=T6lTHX(>~PvepE=*maR-Ol7Mv#X5E}1D7#o^;0#kV}`a^@GgLIJyxEw{^U{xaIs#b*0(~3S4FI_&;3j_a8rpUdCNFXtdqx;m@T7lriNRL0vh)}i#uSO`s!yaUGjBpdkL}cYARZxtlbz`#D8jPXRu-LWFmwW<g%R~@yF(I^TRzr+uHVV_Q<{g%TVIs7^(Gg)0cu&GzygdjL`VCS!5gU)MxIpr`&^$#Fe#>_PqH=}uJO{m8OatWM-GmAM!<pD@6PigI#mMz$-SmWE7x-Ny8uJmumxw|Q4}4J3Kyvost+{f;M8yo52@MIspvgCL$5>5-XoH-6zW;nX5{VFI;%**BV2H35WS@WPPuNL^f+<09$|$wv?Y7wt3qe`<5<X`-#6r|F$6Z8I|M6o%Xlo>_caRD@G2x>S4>t6^DVwmD5q-`~C0wyIcM`L|eZ;}JFvxP`vi%>;0wIruJ%0Et#3RNbLs~mT{2<bgZE@l>aFVDDm47sS=#gP8=1>_9#e><YglA74gnEp!9vr@`zEA;CTs{mTm3}#_SQZlrk`vM~XFs`1@=q`tbWHHV0Kg-UW3GXasU8vy<H}6J6zDWT=uAZ%|5`abq>>Ul&<L6qA!MeI?xT%KVWzi)g&#x5IJRLGzr(7)A=i^xsToIM*7E<-i@{px21Z0ikATJtnl=%{?DwTH5<f^8&3v>ZmJrN}C(vS0S13b7@MfXk26i<E7!!9~yqZ1qti<hiK20wSmzir2CoGjP!ubLYpcKevIjyV8454z#Bb`yiI_g7_GQ41!jxabVx+{xuP$FSf@R~46$>0$C0mlT@l*EJxRB%WTiN)8J+fY745yD$|LyaLS`pKIT@1`(SrNk57_8RC<g<Uxkn~K7S1Rq~gchE--S?Ch#=>vlyACYp?WVj=^T{z0HxL6VTVFEMtC}ngX2?IMC-r_Dyn3Txb#f005hQk<7;Fhu?^1rU|Qza6EAHJFBY?&bJW+VTlV;$mQJejijdsW{6gTl}dLpg$`0*fK2l#8z}Ujk#62{1??h~ilssftKC6hn>@$_j<EfD{Z3!m}s~K|}x{1SEh0AtD3>2nEcy;9=X(J&WVXD#EkiN#LnSq<~7()$|m36UEsm?aGl<I+HU>Z}wB9$sN^K&;G1RH&>DKRI2O&j(jI@%LC*m@r6PMtrZ6SAB?*R3p5Y7s_;%-n>opFLT}UWX$fc8p=W0Lfmt$JAXxk8ES`ZD-E4w7uS9nLjmjL>yE@Fjz&|~+>94&uuLz|4;Q|Wc*uq<hedw<$WXG<})5i=QvR><R>uUqMY%q-{`a9Dxgoo80n+eP#E54nC_S%P~d;Z{v)_sNiOyW9dYewBz$3GaywwxU^rYne3IQfx@B*%5+6NF9|HzknXJp*RY0_jEi91k+egPqt=@Tv3P6#`fQ2Q<)XpOX>n(lvLbC4{=3;Un62!l5MFlbaXD=Pt|iT=$+<bV3L8k(Z_0CafyBlJ{~l^nmb{SY;pJ4TPCqrSd5Kt5s=LP!aoT<1gUnv1R5$#NOqlU~VGBZV5VedO7rZdUWA)kGH5m&9BcosKL;kJ2?Y4H?Hy)M6PG^2$od|Q3Y!b_bk!a(JhuK@+IRdV)_TFiNmt0oI7Ty56TDO{0f=z9QX{@tehRkKmbUXXeY3M9-rlXv)L8nH4n788u6|?lrncRC+}}PhJ$ys`vBb3f(&kjOgj<zQ7?rt4nRaF3iybpwiMMmh(u2DwrS7Hx0lQVo-4#zOZ(N-)){>8quK!Ms|K-DMCKewszZCCD}F_;!-0P#*ssDoPy6N8JDCfRx<4QKAA_Am0a^%Hu*^zg&)@HC4VO)c7=N<P;8^*ZTILG5qV_akbujX#R-+w?TJ24%6@nN9&JKy=lTL<g;M^{|dGchkx;vF`3!u7pIWh_M>%s2Van$5=0@5-fL;crun5_WUwI9;^8bxIom}*o{nig33Pn(~`2&IW1DV^YKimY{|Wx{$A=~i)#1lEAQU^nvaI5+NEDOT}yLHB`u34NoPg#_iGb2tn&W$N?_`g6^EG5+!H-kQ7lXdeMo<M}2<d<>VI0A4vY<xfuyJd6RTf8$nZI%keN=|ToLpbl+)%OBG};7)Hggqfk+Y>Sy_?$2Fz#=Xg?bf=(ZSqTh3;M@xBe8|EHTwij$!)a0vf$iT^1(5gBPM;fpBtOL1-EknD5*XC?Th<>2UifX0;fh&8h8tOP0h=fI8Te#z^SNYrj44E3^YVXSG8JVIUSYurrMVwul+(C`tr)QU(S%S5tYHa$h_(#FploUeDvxApWK_alZ{c}wu-B2B7&N<+8Ao_fRTL<2FVmVZYE2b@0AckdO$|X?$rRZCPH#)?eAaR=D;C+BM~XabwTu#LOaE#8CA7KRq{+3z=nwJY@_wjfNujP#NggD};OyLCI&+SZoX#~9CgrxckT>$%_kqzEaMsmDH1Yu}w@D=0Q3JfwduLkp?f1_$PXW15Xrb^Y<$ReIB<JndGJ3!ZYJKw~@iz`74i1~kCx6cfu*`wl@)k$i>0E&NrrNTUA>1t4_#YLf74%3!n5_&-&KSGU@O7BJ%rJw8w|tL1TA=&HhK+hS6Iqm82cGF9GTEr5oDPo!5TM_i0iUp*?)?Ob7O=&#JKtYLDNLLbf(<)2oQ{t&ZjnucE!*1mLZL0+nz01rMAu~bsL>&G<#kVar-cpp0HYU#cwP++(yLWpSHU<rb7F{Na&)QgStuV=?H=^7Er&@a)`7mX_{{t1MScXk|I}6FYBxfd`I=C1#WE70oBC!YfhaAmuDw30a#bhpI?FI|;-6Yflky&?{S!ZQ9w<mQf6&$UM43g;0YJ-bwX7>>Vvu-2$U!G>mVg>N4S<Xq&>_MgMWma_N`rjg@<xSj*sIHUFVLZ^%ITtdXP%<V-ja;yqJFL5BNFTmreqCT*Zb(omEmSsZAmXlHqlH1&$=Vxn9;xif8C$kj+eR^kJ@L^_c?O7aA7|d*u>0{-K>QQ;ZZ?(G3E&~mc0nUu8PiAErTo>Cwb5K85l*bkJmfe3lDYvf1RagywFJCIXK|~Bh(}?qa*tz<^`?gpA=Z97hr0vrIHIG6Pfz4Kyj!2nI?KHlaAV=(^T!4ShIokj0u6(lp0mdmGFf0${zIog?fz>T6d`z7eU+^$hS#~-<!kMMrgR$M50Um$li+dA(TI}Z2s|N!g2)dq%0qkJe1P3r${BI(`>>$PlHIcz)9i8Qf~pem>5^jhhsfOhqFuLBCG{7g+H7ljAh8X+z}n2<$g!OTP*UG<g;KsK@#4{o~hJ!&%jjW(U?ObDvBY#6d^yK|9S+pyerBxCwKn9jfNcza<x*k!vJ763+H1VOPVlbr8$5-OsNdo=G?2DplKgR(q(|Xn(cx&Fk^o{O3x->qCUrIXZvOS%P+K*m(;LB?h7;kfVp{Kc|(-})<$&EZ2sIUtLsKY>&(>v70{^u29@NIOuZL6oVw<R{P4A3Ino1aJ6j}D0K)vU{$MLaSHVxL;EMfg=i%#t=#u8kt8Q%RA9=(_mRWJ~cEAqpG7qOiI69M|55<^WE>xQ=O4*sDv|bA!alG!09nH^WAT$IC6UOaE(XuC-kDKP@rI$3XKSG}Y)}y%+CDAu*LSo2Gi9X)an=65s0hk9grX96FzS}-7bS;)cEF_vQVsh~L%<SaFQ@!?s5QtTyspjHA5ImV$X^5nj!0_*20@BBSO+aGq`Ojb}vzvIl0F`uPMb55kwUU37O*COyyQghMbk`VpA)PGml5g1c8B1BvdiaZqO2Uff0UF7tAV5HOH*3MV^i<YuLd*cAso?3fTqYef1rej=M~h&nBso$5j-6IAqWm3}HW7~tK>5ik#+-)!`1i1C4m!CDHdY!rQw_sA4wSG%_jX~nW>u4{8@<;x)6(;uDqcrQ==7XsU3uV$K+tECF+<H;bPuKGq+n+$?iXvG%MxK`w8v%eeXPVb$l`4EgovRFEL!5!^{*e|T+_{eL5q8YO^4m6Q(ppkH<Cta(*29zB_T1fh#-tdmwD54kT?DS>*M-zftQvMxe2%H#TXqtmT@GP&Lk{~R&;6!%ly`mwDuUooiC$Q!6h6^t1>-GtJ!2ULHFF5VZBrdX&8W)U86)>7tR&{Qsad(pjiG1Yc)uU5&tenB^jI;oY`H`zT{<`O4J6?%+t`mE9g(wwl6}*+B&rjzDZ=znudM`^JLyL`2G5S1Wtm9$?Mcz2;`)TLgEMC##Nu9Brjz7E#{rx^D)4yhusO4GVUbo@P1!s?*AXcl-tYj0Lp?_+NgPZC;pe+=rjz_Nz6OQ&>Yp;!!vfzW_h$dt3XJLAD|3i^Q0Vhx@kTbLKuqfL)>N8VP82`2|yQinF#Rs=^x+E?}r!L4Bm4|ebtjnJc0!lrb6?ol5-{#$x%4{J6;cVWF9sKIicw4^ppJG5o7XyJ1IJo@tmM-)&>}DLV{~g@je&jtE+q@)O8tan{f9JZ$k(moW>)_;{MgMHiqVYio!8rIs4-3d6`gQ=4eBhk^?U#<OK2O2VJjFKSGTcwyO6{o`qE9XkQ;fZHhk?ynVC2{|LF%zh_$~o^0}(GJ^k~0p+BaVo0LCO^P2GY$EQlp;$I|mPK`GtB<FoMD6sbrCXleJ7mnnyBE;z<)Ttw%g25;`|wx=8}Xs7Yn*2(O9vnruY3G1oA~`s26Tx>GUn-4$$JM<8<jFD|3gnEct^n$95S5`D0J#<6U_g<-xuBV;s+-1wm$OE>i{0o<`&HJzR*@&l+s6P?(=uRUM}!=z+(S5g>{SdFw1_FQ#mg9VQB8S2cXN&?-hSO_$fA!^b5(K??;-YT5h(GN)6P@NujhQ8lcwZ__Ax1qkJjc9r=Ca9h6#$#0*YCT(m-hPaxX$U;I7)Q}LIw^!BP3<?p_H=pKpHkhzZb5&z~@if>Uq#T+Q^Pi`Eor}}Gl@}KD-`G-)c@aF|Z50}<fWyB4;8oMVN|CJS5a;vrWd9PMk=Wt7n>~^r)9`!-cFPN^?2^1Xb&!qXsg~4;@pz*Uv)AJ<HY=t2ElF9Xvu7v#meqhaO+V1ed-El4g(hnS?Z?1ZTz$Ypgp=r)rJP9gE^M3*N@u=tc60Me%`Q2j^|2Z3R>A&H4Te-9D2pU}AO=5>F#WKG(X7~Lsx@{-hOtmn2?p5F5JajW=ur!eSDJMDXiU=i1Zu*B2sxd2625A5CN&T{B07mWir2xSCfoGfRL_zE}!%^82kknHWMrl$qkv6$LqtpN2pK#Tj;}q!oxAN$ECqN;n$j4TI_5LPL+Iy=s{F?A<nj$(n7;_UEfmJ;H(2Rn=kxF<Z#K(^L7v)uT?*{NSKHi6a0p=@%i(2>hM*hgwf?)%PX^&%}2|)S<5nIeO_ft!au|gSS-76Wwbptyo`}+*=z_RRFMa-D0Fmet^qT{r#+b$7C1Xu;k;d~q-M9rVN8UBC#**9Q#<Owzzr`76969qE|$tAA0;0#Rz@T&H38)Bc?U_(PhD+a)WJ%Di9@z_-d2(h;m83}1qV-}NOT_82uh0;{Nz|-*z0a;m8|HF}y0JQ=3bOzU@J|&~1{cN(n5VHSE%^_L%Lw~q-i~M0(0;*vrGfL*^vahk|MrRGi6ZWy0egw?Tt3^f|)~iB$4ow5TtWqtNXw%r8(><5GDCT{?&`#(;086YS46+y~RlzPY^l2>g4^9(7_9T-DR7l%<1s7|hU`7}0$kR)s^PWR^$RHVe*wcXZ(6!4FX=_wXO>X^rtU0@ALYR}t2cu^6(w$cJ(l>$n$utFOYZ5HUDGAK$CE%4klN@Cg>=5!O`!t{8#$Q^SEWq%doZ)n*5~fo<b!brS!o?klp8_w|{k4^yWDL#vnee6q0DmoP^YWLbZ^fwH8x-P~F0(@cVqRfGl9ix)-@Z6`AW8qg+_8ncseo5obWKa;aBgZ455b3t#9d*GA;hV4<rXlrtm`epQrBMUW!ks0`o9R3xN0l92UJ_=iM#PvD?pj)O+z9*aqV@+_WfyFwJuNMavEArM7-xO$y-821zg2HE0q&mrhhqbo=3c!&cl>4V7wv$u*#(zXq8wMtz&PKe|{%KhBWIomprM;awSg2P?eYl2|JmxbQCBb#z~f*%q{*t;7NZ!JHePa0PE!KZrbRa7Zh@MB!G8<sUvdnG^c6o2D(E0$gfsR$*E-EWK<23VS40toGw@~bs|<iU?cDmeU5sio2e>C7BfH(*C$cY-&|RsNH&a6Hs$B{I-pm#u=6vLuo3?9G2-hkGX+`$mI1}z#5EVejF&Udn<|48u_2JGK`wiEjn+oNZt=YRe)i{2I#E{p8FgXP=v1pybj+FJ0UrZW%jSJmVqR{jSD*I~TbDza$1L6k{F&Exx&-xPF9p#iJCvH?EZ)f|nJoMeh*x*C*5@<RYq$X5F?o%O0RJD)IgR6zU!*EvUU_vu3DW<7YtVqevdBDQ;!(uSh4S>-5F2r;v%xEG%f5ihXV-)M4w}7*1q*d}M178%&5D|NOMX2v@xZ_VVtyp-XBT{6j3k@V;W}510%lCFn>K?#rJnnRBE<oNGQH1AI5^N;LZpnHyU#P$*dPYN^8pDDgXM6x+{LL7zL^!xoSNe-pAYaM^O0ybO*n%+1DF^0#d_xZ>lRzgz|_*nS$wJ44Le<HsB=DWNuuMyFofV-tw)3)cOI`tWVve;9yUkkwv9Wr<QLN)OHYs{>^V!Jj?3V|9<z?Vbs*L@PB+Sv>?fzQRl+*Q?wD~bCFLNfR2ZN?o-n8P#Os<Vl}mDm6Xd`Y8u3y-=)N<yT5q`Ie1VAH+mU7NFUxrU$hFawFSVLG<!X%3XX?^=vvXRBPR!*H$K4)_nsYkb*_VCJJVa4aW6;<&DQ2t#n+Y;~D-$Bwh^}dp=@dogP|?TNdJ4ywyi!`lu;{IP&VNjizAlmt8mZkRW5wCfp4qr-u`p+v%U>Z}aEX;v2l_su&D*6Cnpk@I+!9M7wSkY(A?CF07neAW#SM;`cjj93>0^MowXr^{IkL-o?cp^mSj2V<T0B<o3-4H5??xO3SIKi?8NQ7{C?1cP@q{SlpQt;8p)5x9QoW3Si$>N$5It>W%%9#5^9!AG+ys{GN^*CtJ8$J#gXmmyrZo`R*?7@Q5XcHknS9W?I&Q!hpUo**qdO}~SF1ClzO(4G#fE6GS<5za;x<awA_ve^7%22Fh;)3?KHB<cMInFI7=68^M_zl~WRXMy4(Fpv(cVXwN{kwM9tb$a;q=9t(X~0uopf;(u1o99nGfz7Cv(@Qx$nL(#l5gG%1tbmoBy*AJz=42duI=ke!&!}Gm|5ugJsK7a>@l_Rw1|RX-GmaoEA7dTu6T;-=bxBC3!Fi$}?U0CZaGH;blFhnK#{24|b?syePSgh45^T%ku;D)#7^;8Pe7qS>|Gz38W}j7{-(sN=TgDP7-_qJQa&kE;t_SllbYP#GyAgYdts-sQ)?B6ix{u^FqAz3Zphw2oKY|%rlUVimr)}c+JB-Ce|ng;G_>3d!=#_PZ!dTIBHLiL|WWu-}B}&T@<{RcP|*}!jKw-c-#I=ml`9-+P*0T()#&C)X{`bNpcbmX;WgRx79|pKf7WjJ9fkD?3*`_u;v!m1j^!t8+G!KGpleS6G7OW>tK*9STI2X#88>07T?mzR~gs+Gj<Rn_|QaDG`saqO7eM=M!>`#tDM8i8bO!fvHKD4wYnK;dn=0yrBjy}yJqx~o^G}dp|u7XO*F^R3$+}3H7fV9)^n}1dqf}&2!MpELQoP0AYatZv#3HZlm-~&gr&Aq7k*~FErH5CW+2n4#FjHbU`rSb`FH=>YXc-+`VxQ#<cEtw6^_JQ6)GS~-DnA0W%~lb7oo5#T&}hQcZ{EATlhp**R^$6QVBF9gaOo$03yVA0pu|Q`YHJ{HsFYi+we5Q3^QWRf50E*ctQ}btT+q7Gx8tCd8(QcQ%BMA-j$nnN*S3=Nksb;Bg`-(PYgI>10MtM0uLBaFtwrt9-<}4fc_>?6?Ys345PC%)RBhQrBXy>UNd6A*aUATBp6IcaF`p#AFOe!D$Pw|k^qgUCE4gCH?NG{yc<Opdjv@&GSDW0cT+}j<we#`_BxIG3!#fm+q^JSZd2vBCbSL6*TN%$^a}h!4V$nb)n!w=`coyL%>z=PL{rL^!A#l}&>Pj>US#gU$0YbW$sjSj=P@t0k<SV3`Qzi`xpl9-t}AlPqjF!+b#WzuUV|Sa60;)HYCjp`Loh)>Hd@on4zmDS>iK|93D?zlqC%c_v=d!7gstPyHA{Y%4trO!`>$U{xNqeF3L11mf;r!Y$IBeoy=}ns#g(K9|JW^Z<R+^-Tz!2UMc$zEuNxrpHVDsoEEgZfR_};0v#tb5d^jXvm}nmbd`Ki}p-G@ZnMFk<VKSyxXoW`jfTCq@rYxWqsD(u}E2c$jnsq4%R0tp-Q3xzRV3mC`7E}`DJ|0G(;Mor)BNH(@7Z4B&hhs_7bhXNb+MrY{lm?|@ML-ve_37wFg$G16Ca2P^7DS^FI$HvbIylV1)Nvp==yW=r=|C4c6Y~nQQU{}TKAvWwL_{!P5+C?vJeiP;g|W&fL-}}=^7(i?A(?1yEG#}16&{_Nk8V7=3CSo>7|5lPLR@AejeI^9idlMHmo$KdMMcF#aH%|)K8mT!bwNxwR59vNtFjcBq}PFk>i}kALDE}oTo#02LPDZY3=A3JPYY&JCKS>n<2;s$=MxzNmZDswm8kMy0m=e%b|~6`nDoJ!5C9VrOwwQgDN>1nR!}k*mw7qW25H@(-CHSPJBC|%_I>#xe92y+Nayy+b^l^~_x|6xCu6^dluC>aI_Dz0Zgxwlyk6&x%Mh~jQW_Q<pd8SMMwoz9wq~GW1q1bM5m-=~32`Ds3RqMMb3z2fPRf9WnH-XR5(z>nMlu%>{`2tOuw@}A42WJv_#nrX&Ox{HL4XGd41jnbK@p$h%RPXQpcuJCE5f#Hvs=^>c{36d6EL=Jhd6cuJa5ci4<?!ng9eF+2N07C1sUqv(gCfE0IP)R=#Uz-sTh&Z$#&lUd%HhIB*T4@nIG=5eEHhN$PHh&+xCA8yWzv{b{`*n@Sn^04xxO`y%=N9eK&lS{OBx0-h=RW7&l5No3|J4|0?S~xO9%&Zqrt2Ow>o}^RlfwgI%q+i_$?1nKUh?dKIZ;;V{5(`@d~AQmIJ8TbNS@v86O5jq@jyP(--z`M3LDw!=e1Ym#REj_m&VHI&}`*jtU;t!0z(d4Id3$L%QH-M?EFVaw+|6?n3v$N$29ZM*5mjr=+)gq{~&B?dSrQRnTicRp+zne}ro#;8v^30X|f^G__fF@BEY|8wjN<9iMIxpsLAnT}V#*XvL>Hl4bmlBSvEMl~(^Kx2yW8zrL$hPgjH$?Gm%zq5_6*X88OI6lfzzyb;F9Fco+e3ZS6+nv6)uyT$4Wqfp9dt>M6JQ*Kv&E0RVvj^L&-XkTk_o^=P>iJ6d7BbA_Yr4D4J~sPpR5OdORnmxrsUy0v0V2U6_^1S(lS$aeMruiF3Y7Vwo2kGw(p}mnG%_dqXwF6^#9^ri!ljc8ieI-A=Mg%MZZ~PLcH16vMrw$h#eb2ZgxuEUFYlzmfi1K2=wN$qN68n;B!uxb3DfI~hKGJ=n6!g)bZCfpF3Oj0-vmzF1k>;qG$!7jZ4)<Ql{s@W`0PAs$b~Lr!-tRW@l|d}_k|7nx49=QV}u*}{P;ntfuET}dM_*wKDQlrnMud3QpYCNkjuP??7nTLH{6B@h=+&$?UhhQpLF*##7f@>CoK>>7mr4aNj$6s(_Le~Z7FWc!6C^1uRT1b2ZW3ag`f!}g(hS%sN4QcLof{81KYZ4CF=8udqI_mgJVQt>PEeq-BX${Z~Gyl?6M#z7(^GBZVO$rqyf5A7Ti%?6zWixpC-{HeH=0A=8wQ#%n6i<O>U{4a9J68+&X%L?ER{Iu%%q8k{Bct(3CJC5#12zgGkK1oeUh#<Zvd=<a{i!2pFBsbXT>Ew6Q9Ez-*v7EgKqEeO%PE903d(hEz#V<lhz+V`8X=vZ$!Ype`BJWm+gxGjxFynUE#2Xk1OON}^>nD3TzNpg>Wzv;<QdR4A0CBU0etu6sr!I^rBOF<XHGL7@~ElL+x?yK1^7ZoQzYViYrcu4|I(*Tr`AUu4E^-)&NzNIS68VeH?c(%6A2);g^NEydz9$i~31aitNKJK;O=j;Dk==BeJS;NPVBRVSEDgb3&Cn6qQsnQrj<HV8gdu!r%riDHu^O_L*mVq!W`-gtiH;xaHxqAH77b0JZhXlg)IqX|Vb+JG1pm3dSe4tv{`0@TFZO%Dghyc|M{CQ*@3%w)NEfnpd?!;mmC4Kfx?9Sc}b)ufVjA>ErdvRjHNyGko>*u<4Iz1J&wb7iSW1JE$d&W;0ShlJHpyAUR-Dx$4fR}uyT!GR$^d$aSms)NE%)J4LyGPI*Z!{LB%$yEA{LQoM+rco9#O`zQtn-etb?9!X^cGdDe^E%cmpW}0sJK6AGW9*L2-P=Le%+WVO7^O#r5w`Ya*bEszKb5lOX8hZa3}y1$HKw5}?YJLghvi*}e<@$wXWcD+t8}|xZjA3ebY}Vc-m&bD+|S`hetv&1;gfB*^HGne?0rw5Q}_7#p?iceLjGR)U^|Z7u{Zu>&v9fMef${uM-WPP5H4%DZL5uH#lKjdzqk)wLjDMSJsK;c{EqTHbZ`fyJKpv8j@i5T)?Gp&%$|L8FGJaKsqHpdDEVz#xZJY6$1D={s0W*((NvbwiiRsILxvCkpu3mczx}*j|8vl52Dup`VRTNyb&a|%7K?Fw{IVnb|CYT`I!pI{h7iK-f9ba0$CfRj<Ytx{Q@`Df`yBI^4t=G^$IQ*otPUG5bs?Sc<l)ipAK^cA?7WYkFJvUD-A&()cYPOLUtJmQi@eRJgO|+}``RkNK&YCTvB-Cpe(SisW!SG({oEv9fHUzr&IA`SP~31nu7BIywPSCM?Z~_v<5kJcK)>#KeSLeCO(2@}LS$~fjk{4$qG|Bp#&F>TTi%CIcKh?!(D;|W-McK^`g?u8oN;yVpOqiC^yatDar^hPl`<}Ta{tAKz7KNqyAIamU`BLgid5#slmf7z3G?xLD>uGn>{3Ier?Y00I2u<&0FNs+Cp2r$3MGO@^BA_u?X$0@9mLPRk9onijj*+DBM^3QJhUC$$nPG{=Llg(zd@`hfDJ}zGVfak(##Kt3<z?OgP8mWN8;;;&V7|Pc7K$yAIF~UVr*pHuQR`@inJJCw(kh$?$_>G;Q+)Wl1-%1Xg;d6JLly0OEjY6b6}QD;*uSDbcr&2DJQQEMs!HtPDo;m-x3GRy@sAJ21bIz!{ax|2c1|N7`-rya+wNk0n>PZK(Hu6TE>N9cCP9`$0h@k;c3XgWI8Sdo6Sgk2l)|B-oA;$o3yVxxECL6e|T^o`-|TV4Gj~8Xn!)se~1rJIzYV?#4sC3F;rnG$eI?rSQ;b{u@Q@iN}G#CD^@0xX^;R22SlngnG6eM>X;;wsAA~F17<<sL139s^FHv1khz$Ifru@os!+R7V2~z;YYKuQc7Pw$$3#)gTXut)%033>&hMez?nW{B9&!=6Az;l9+#aLsPz~uKFZDdcns(vi)jKIwb}Tg+OAHlC0}*rqjWB7i3nuYWl_^ba7nWW)q9&^(NlvS(Sl%b%>NB|psvy@0DlEn(SPgwUQneHpnGOPY9h2OskiSsacyfPUbuR8nT41Wfpah{)ai&5h*lJZWOnEBpeT-c{tYP~O*~Saigx-*;y(f>mY}VvISr90fPq14>qL{?CVsWE0b)^50S$RN^FqG?Ayf`%&dck<rDNre(ARG|OB~6g4x=<QU^ZP|P*X(j*o4jImq7J%bD4wcmeJF}@A^WlTK<laSKo;du=V>35i;D}19me*yaku}-`ks6aVRQ)>oDGBRxz_LMjk_`P#@if_G6{#I6-`5jkO&<De1ya(pbwFG(1vyWmF`=c<L-tyk$FiZB#;|X5s0be;2;3j_Q%}ex)ifCGr3BU!_giW>lZSa>Cq=+|4J8*McP=uQE4SA@@n<Af*<_0;m2qXQ0}}uQO^?vcUw-LDTIQ(lZRU92mC+?A7CDec?Uy-S`lp+&T~qW3o{`}CZws+3l!z?Qj~_FfH9$w&74Ru;ox9_$9njnXx>X}l-5+*TmqyZs8qH}Mw<Zu0002<KmZ&b6A2^&c|0IzQM}j(RDwzpN{yt%C@~roqB06(tU&~U0s}B0f`KFn05%yiV)l)teFv^P;4QT^=kL)4z8~WTlm1T_Tr(yZ>b4pZ_5%}`*%(4zK|4OU?z}*U+;mpmp-1tpJ%iQ96t*?=z1nN^HP&8;;(Oo1r~Zj^jIVo!|74)uMP`<@rN>Fq)XTb1+W~%bL8bMH)YOj8EN@k6MUZxUUD8-L6@+Uu`+Twxlevn&%~>Nav06*R`Hea=C@%&MeP!uubL*~b`--JRr#8%0psO+I8iP^6Ow|f45z$4o1xbXfq7}~095mYsizsoGbfQ+lvr3(ib+<w>?na`~ff5?&L@}Tdoefvcb32xJxc|eANrAXLaFIo@X=b^-o-u!>(I+Q#Q)Fpe3n3qnMDn4NH_P7voN(#+Tx6exagmD*Pw{d`sA{|nhkZph!lNN@2-OS$xI7tH)t1eMS1Ez3WCrY=hZ)K}a{m3vWn&-Vg?|G6&YHjlam{qwSBVv9VurmLk)+<@K0NS-%&F&wgGn>P2<{_ed~d}nk24Iy|7b-w*n10tig7ETXQ&!`B>;`)7Ix_|(wxn(l1Gx*GnjFy+(^EI_n&qEY5vp$d?QVto$Vs1p8H**i=WQ|h~8Zj#Hdy&nAHm-Oe>YHThARCMwMX?$@kvJKv4bUd54G*gQ*f7u-AG@otpi@lBRR#B{G^6xjBB~(CS-m4Tjt_D^c@(>&rXZvJhw<VO^uBuWzLLi*=<Pf;C-vK=XNTb6)DPTZhZGLD^(}3-vJ$wlZ)}2yH*}{n{yhR9$yf;Zpf0M}SiAdgT&#56#&&&F{agggIvZr>b{gB3X!KSpWG*y+s_86*6Gb9S`JAwTTeYC369u8$^fX-aOJrEwQr4OT^c;Rz#oCmgg5bvamHv7_XFh&*h+iov3%E+eXOso+_=4*h^s9eC;{!G(xxR0RRaOnw5gDtriwi^&oyvth_jBg8@(ObH(>oA1Y_wq!Fe9Ya^wgyeu4PsGHZ;3H>z!+j<pV=*S)v<yOpRy|<eEGr$W8(wX^!{5a{fqkNJEvLvK?mr|XhFTL@mrK~sc$mVUe4aDQ4BmJ246vZkvArk;2R!jgwa6#<yV1tZbqoO~=98Fw%P1}&>{5tl&pyflMU4U-fSameydvw`ZONa&In7C0bq%dn#iTpn`LKSCGBN+}UpmUGqH9cAY9>Z>*`Nq{aMMR?EI;M90VN&8qb$9#=@l_raW<sh5g&(+aLI_!_rkQ8VETTFiZ|Dyy1Z6Z+1qH`+kKP+X9!Ns@2C?I1mKhS^=*&<!Z1lFvi=sKSamiry(gD~I-M!8Q)&c$|Ty3LjZp#MAi#Nfs#;=a8?7O_v>Fkn^Mrn5OYtZJ#gB0a2lQz6cs4&M{X-Y#n)Y!B6Cq8(7&fNMl=Jr_Moj(NW@Lwttw0wN5J_bw`?+}qjM71$iMUe^>D!RVhZ4*b*Ud*5la&dKVu%-~u14F7WJC^d>S#*8?s4R8B0N#86>OFP=4W$Bo>(v6t9F>DyT>aiV5PHdh<d7{T=*58uKbTH;+V`b<Cv}i9GvD+0Z&DH1d1cs`uvQ6%A0$U^9!^g7lBE2bSzO?Z)=**-Q0~{IIlxu>Ei>)1kL7Kj`Bjx>KphY&x&#RN{$52Bi-c5k@5lg0=<n>4`e8HeVF?NfN`*;%pi!Im!lG|Jv|v?<MU)0$%coH|jnuUN-gh<qHKOxE-)x17WlzjD$%c&GpA$*5`>ncEasv8VOh#okIgR4v5_AR5h}*S_W+~{w9im%~Zvq%sFV^7-4p3}@f;?+<dOjD@rhxR%FZ-0_>1QJ9MkYz(iylZ+^G~o%LCbdBYm%;jU-a?J@v=z+hZ#R`FJ8i2je_1!RkfvtOmr#Y_&gVR+4ME%noe}z%8TxsdtOyAHmsS1ZXHP*heV2^`#PZ6C?ixw&_7mOS`oP|CzWg*5shGreAuQ@rP6_^p~WFBrhJ<Il0~c8Js=3Y16|1TT0K(1y1xacF5MHgH|NrobcnJnO|(ML#g<6;+w8n0C)=cVdMONE;WAt?klb7}eCU6nbH2s^((jQ$M_zjk5YjmKPZ`fAgO+%L&~TrBGE>zcMCWc6Kdgp6cAaH@ts&kT_4Y7I_el?a)9kMdT<<*<u8F%gH(tfulTiMiS1S|EkM!m$Ii6ZlBCl!5!=1jq+C-Yq_0_pU?xijSDF3C2VSW1L5y3;H4@KcD&l0e`0yJ<J&|$0Sy#@ROaQJ~dAQrO!ny@{oAcvBjrIEm?F4O{L68!JwhZ5Q$*g#o<@+z#=e_vgVxG)AWCyCvqba#x0#hPm9NfrfmOxSR8v8<G&;zHGM*KR^fWb5$P)6o<VuHacWIf=AP`C=>$x7p9~zlHjJrAa|s_PlkVxEI|Lmd%ZAv7iL%tYoPa7(*ig;|z0~(9DMeBSLF|Cyv{kN!5=#c{X8jk&^P7zYeb%kqYc5IVwA(7^1t_tmUITdTQr}%()hOJqqZillSv-!$8Fc0bT&6A#?K*Pg!(Cl8$rYZQry#>8L0im6Wm1E-Ff51u@+9=i973M~V1q^4#|Q&JL9)WF?!VH|8BGx>46tO{ENAN~mdCbJnQ9K~WF_<v{}ee4>p>)`)p5Gajm<3;ici=AHSFP^skwL)2RMsDfW>iz~gl4!wS<PG;~%+>3HYaQT^2qMBCXi9i@)?Q2N04N9Gj-10A8Jw1fh4GG$i$JeGh-t<L=kvUft8_5w9|F-MuB#U}o5W5<jrys`&@SAGAow{a)6)THnpd-S$8R-{xUiY0{laC`ByuSRVDuRbb>+S7-oA)&$)MXDm6u7)~Q(Ak_2=#?>!m;s`iyAG2E7nuu-B?65RSCHiaTVwNB)0)Jmf%B7eY>-^ZM-5;l2uIwE=JL1Z{pa9FRlGf*x73POC0q!wFf7Lc5ZabK11_j^J7iS@DvLydqT_-V((k4|2@I?2@ZXc>{qnBlwdyXF9{>r(+$1-i{(0rznQ5`QQAy2+5!lGLR$E%aVziyO-QreAXx^$7tf(|dpR`a{Wq<S5UvnQVRVo|9lPx~0E4jS0mh$R2lXhV_1l3b=s_J4AkerUYB;z=Oh{P^Pif5BgMMY;xou=#L&E&|Gs59{gWO5$oOvjfF!eZ-doRjkILaijp{}J8*H4ore*>xyb-ilS=k-xB8E-OD@<H52@H(ZFtpo~#eml6&LPRZ7dgT{XJC9O6VZi$@DnC=Wtq`dPJs<vrAcz(u3aVi&NAAywkJxb4NY>$jJo3Ct%F|A~Vs1xIU6c;Z78JD#{jAv7o_j73Ek+Scn+RF__Dd!tql?P3#g?YFR<J}+Z?-^tnJ0r0fMSkLS(KV>J3VU##ao7$%f-tZqpIV}Y(<5ko*gI3q-<YsV6hx+GMk)xW2>MM$~2i5ShzHey!)Cs8^SV`xG~}$0e~HUkStp5!_+wchSO>RIO?UDF#u#=s9JL?7XljMlTM@JTW<rhf7rCcG!~Dau`tacG06Ox(K*C4hRlhTZ72eqruy)bQ4-LyCWci%0w&Xip|6jTKWYdCDRGQ!+Mt0OO>e5|QMJleH3~6$@+6#M=&Mf+T`F24xiuZ$a!PC~>%4KzH@J(#AlRe+_LS|xr1)cuj<^N{LI#tETkPb1IzBEQyvcm%u(IW*<oET#GILUlp!ST0ydVQ7h+??wawE=(V6qoMEhU@^Tc)Sg*hMA3AVT4`$s9U^w8ef`j70cXyja42HeL5S(W_d<E^bxGQkyBA)7*=&0*w5QLn-OzYL59T#VO3Tg-`#W%30i8_>386Q<giTg8lj7JqGlN?vI3IMgY+W=$VA@o~+&_M%z#c9oThYpW*)bPw{Q@Jef5Ohj`zDgo?;RT1#8`@@fIhuT<;!*7v;8<`w7Q-Gy58hW-IW<5rs$7Ld2a;O3mAFag*STGJ+#FgE8bie;S{*4#UNA>ot99j?7)h(EQ^2l&+DJ^M;;XGAD>+}EXQP9B$4@kz36Dt){+)j+sLCj__dxt&BXAo?%AwLb4~0iO0@2R&9CGA`@_)}}p?dU(gPUms+|Pxe!{c#njB+&|^ra&#Qf_Qn5aSoxHEf5aOoQ4%}Ec~W{s_BMWQUa*af*%1M|l4c^3NqXkW<-xC3+p>RPx#;S0oDUUHzO@xx_)Q9($Fcx!Sz|m574<NTo6WOo(`2jiOZ=!G#Z|L(7Mw!@tqA4lTN%o7>5JlCwT^c{Da!e!@p-10u%YCnqndZiXK1Z14Ph>nf|YIgze#J7{ZKkmSOX`AHUi;HNbh$0Ou*82m8cV3;{%W|zsMfg0%|z2EKf7!X9uvAf};kV`me$sko9^nhKcFEw~tR4TAT|w2Fv*ZJo?7134ZhnFdHY^eOcBKznsFDn(|K3YklF+zu+XiIClS*Jl5QKK=PUCD29}Nr>S-PQ*cD07!3xK>imBn{M2{8R^rlnBC{J>%*xh6PjYJ{Akhv!-^UE}G#`*knKy3$!~5=s-RT15bs+;>a!PSadyp1c!(C(7MP%t8+c5?!0@=B9HBV)Ob`If<fO-qa=&5_Yn7*P|_GV+^yG6*NvE2ER8RX1JPO#X_q2YI^B!MdXvA|b-AeavYM5|+~);LbSbSgkPxP{LFLVeK30s)AM;(JQr@&#+(NSk9to7sp+1dHZvx(LQ|Vs?ZV=7_mkhV4FNQggmcE0xk{PX;A@ibX#+#w!nh?>Q3Yb-XI9Mxn}0CaEaeL9!~}fR+mSvJfaKe8R1qU@3nG*n~NF4wAG`1g-^0E2*H2UujrK`qVHAhY2D+feg|ty&r2O2bq6j5WBbzJ<Z}jRA>q3Bv=q|YOcjvi%Y(EwR1o@!kxkBXWXoG$tLBO0y;53U49QKr9u%e5DT+0+RDvF*4{}*!SKkvVb|gc8onB}Mgm>8G54{EZlO_4k}&HO(=LF@_>b^<aA&z>JARUI(4XAivg9!t7s)>F00agb<6}Q0_T=uWvM~iRd`*c^GeTV0EumJ^WkQnsuBq*b+t}+WARv><>i`2&+Rs0&3iIYHP)qWK4Ymm7<Jw8KTgU<^F^|G3M*WF3Sg#j$hkKqoQ&dLRCt_S4wXC%){N)K7=MLKQTeH@IVY;)sn`Q_!T@e;`d5c>90T$B2Kvme|HN&~-u-p(vcmaVYJ<Qd%y=O8W?O?~xGnFx9P_CzW6EDNPh}!X;4)~vbSYVpoJ$b5iQ7SI8X2(P<t$)<g94MF4tjkSEWs(8>gEJ3gi+MVTrQmDL8gYPI;+s)(SCGVNkWses@R01?nlIImI6Ve0CS?Hx{dlP?&V1AbrGKbYfw9s<SuxC<JRWT}#iQutU7B8|AdyK-71o(r{jA7(h2mtj^8PQSP9OLi^h}BNWP(;`|7S2tQ#H+t7m!+K!RsZ@i`T+75P6tq>mfH5Z={@$N@6P9vyld{f`{Eh(j9<AA!sIT7D(^gC&<JXTyH^D#k*x**YRQvu+O?(jwvxDM4Vx4)UZ0?Vy1+rQ6QpkpRw;)S;Ksz4YT9E;y@-dObE}0A{zP8s;5Bg$`en2&SwUKa(x??GtmcBs_@F$;RwkA;y0h%!1AW-L#Im7Of<3%I`ufNtU8%3^@L6F(!Uhq%;lr#K?@zeTaL>4Aq^nL82;F0rA)hS)rW~9VXrA3DTZk8p@sQ=Lv#p<o<Mx1o{292Bz>IKaOviOPcj#ygG5W-!;t+Pu4LO)H*CBVWQRM44HeS^XdO^jJ)BPW0D_`8F`f-5D9>6A2nhO+B+}DwsI1y*gTsk){>@cps>5=|-F-ANY4gaAthMaRb~^|R5THFx1|<e6W_%+0V_QGAX2)1ga4K@X)3;=iC56w@fMSJl2G6K4CIjmdg$$!Cc@<$Z-s!Q`KuOL}2T4+Uj@6Jr$sL6Nj@cuFFiA0c#RbC7cJ)$hmDqeNuBaV$M63<y%@JReUXt#mFZEn5&(D>@S$njVL81dr@Oz>WSo?`5PtkGw3uttz{i`-r{WTb??w}H-;l;c>dXHRDItH@qu(atQe8f_!fl}+NlcXIDe<I6`5UURKN^^7qxsTvG!R!@l7sqd*uI~zVH^q!bJY$XtiNuB~T=J`seo}_lOkhLffFE%!0vOpVYFXsNX{7Hm@O~vJ;CiLl;{%7`w}ag>FU86S<9$+Uu4N|+bUtOf@-Qn1>L(HHl~)lvc0zs+iX17mR(7GG1FvrF4ZvZYRBjMaz_nHm5Tfs5;BZT2rPdKVQg=HMCKV8Q)7ODqeZcyweotj>7DOD+YLy{r7V{>`{bbD=D_rS1YWs%g!45z0BhZooeXjQFGGkMFZ+QibrzhLo09M*91}GtO#EVpRj?bRcAzQ%iDl)R;XqN1fc=87VoCP&##+FeM6{{K0)(XN3fnj;v-|oQi9AJ_{mF|+JRUVplH&_LLnrzsEmv25rN_SOU1d;+SW*50WkW95W*AL$?EguOE7ywmA7N;{m<>K5VXPP0`l`d@1+=j?9QLox&{+YwINkNjZCxffQ*4*!R5GfAuJiRCDv(DGxJlUAPEjn4S!q)8LztId}?5YfqT;yHV(^~5XCijIL)5if8Cij<MaZ;PbMwMhduHE0%O_nwMDm4hZ!VgC5HjVyYVyb2onkn+<4I>=kU(~KThY^;DbH$~r&U@9OAC-kNp$1ortW`D~2ge<_mD%NT*r6V6AhtkLigisdEl&1n9tg?XS+&{qF@q`zTGjS9dhRJ9W2}Q8SVL%`Zqm1mLI-S3!a@j&_F=DUuT)+amnNABS{CF5q(mnHkX(%c6>yvW!tqMvt)@6Pdtk}Vprniq#7iL%@xLxQ7J|$pRogxf@_zx#!BOq+p|*IbETIt1xn9vacRnWA<k|vV(!-o->Dewgxrx(y1vm(Ug#R~y!zCIv05}v3p6!1FHy?t3=}<4lfD8EQyHSjAVJ;1@U2EVGv8<Xyu*rrg97iLW3Bl+G>U={bPJ}4boMT@(tR52q&E%ZLZrvp>>O733L6(FZLs3PFfFf6xqT&<5X6F%460P6R%3Q%?O!RvEre2py7^3`KH^@eWsiBxIZ2R!1e;V@hN-U9o)694Q2o4-NkkYGwrxrY=5^`!cw#T5@mYiVBjA<hD&MJRq1u*uoQRm4Gf85`J%>Z(t{+x@>_L9zN1<FVzF>9e}IZEY48wi3L22xw#8cE<VQ-vHL=nWFERm5*M66^u_5K!BAQh^HM_gD2xJ2gcG5jfDDih}H?nl8H%v5{TAa4#Z4SuG?vKTP$Sg~q#;rz7#qOqp#mY2T~3$t!;9>QQ?JgA$c(50RLi?Zfnnc46+1mWz5$3zE-ToN(9K8eumFuP_4!QGnntNEM_daJyMktc^=%B#RtDhnwYtuxOs6^Tm(+HqQ`wOcX&7TJ5YS<a+3WNy$IHWdQYD#DnmOwV*9ZXqRL>K<}zc_jhN|&(2Bg7VQty1xAXYp+Kdb@W7~(J$ESg{TB+qt9&+ByS?AfN!KexAlQf`46JM_Q@KgM&+9e=ZHX#p6DY`z@v=_S<d;;C?Hr35A-N!5d;4?d8~a5L%?qXVGY6|IL7FI9M^-?s1Y3vD<qyAA?M>*0CG&~C_tJ-$l|`q)+h!xkFpBNvgk9U?(@`#3dKIgLlD`>}W5k_*p(h`AvYSM2V67l^sNFE&`HqZLSQ}D`z1<!R)n|FP=E`rF^P7}d$bqJ`>G^FVR)Xf;Edi|TH}~Qc<!P`mH;>_FdPb@D{8l)aWH&7ETa57B`30%$oHKaWPmBPeKo7SROX5~Fk73B9ZM;$zdJkRBPwgee;k7ExSx;eDtf0W!W`=yo_3Yua+1<}PHEI`|N4#VU0bG~1#=45tow%P6jnT*hR)l?v6RQ9f6In83nT>kx0Bqf+3$vmD0@iZ`<*F6X&iax}wBOkyNh#C2>B6>QQ0lwv6j6#26}i_!)}#T;2*Hlk426l~ul@dhiOu@j>;=ebm~d91509wE0E#D~$NST;mFAnYEyG%NlywJw3<WCG)Ss~EUlk>v5&+$&E?Yh+093X5APxZ@Mm)1$`0&VQKXFC-G*tNJt~q3VAaSAAB1ULO(PoGg>JL>2#7A&KeKx~>qoE<3-C7-a&!<EZ(M|~vgVt`{6`H+NnD=j5W+2*Qsn^mY0oCBQ3kDs>9At)z9vGzXEJ4T<hZqX&EY=h?!4(ifk!vhzek6%!7d}t~cMtgw>5S~|mjdv<M}ac5;wWnVZLVSsx~Sc<CrSDgvLXi}+%J<As#s`S*FHbssve)^X3Pjd2E*Lp9Ak%gh?P=y2CDPrShMv<Zc@{rw=A=ixP*0=3+|9HE<c(0D>Mtrz8=WTs0iOcz+tP$Jdp)!ESxgC;7J^zVvzCuqO5)c{ea2gUo7&$7n6<jP7DHGblWUPk5DfU;zPwyLOtDzD9TUt4tF%`@9|>icPk2ifJ-I)_?{)4ZNlGQD07=DkMd6<jnX**n+TJI#;3$5<-<XYt40=S&SBF)ctn1f&6V`x#bJh3R~3k&#bpg78w-rCMPH?MxbbEozYuiS;XdJ2-TB@YUuD5#JNS~~jw9G@*TbeQNowU1wN*e5D3w72(o_#1@~U{EoROpw(p(7Dc}qxKa77UfwsjH*7Q2P%IB$FiqK*Hwi9H~bO51ptkdlh)<YcTl#a(b%$1bXNnW3WVP3fEMIZtYj!XYs2T`Y{14*)PMd;eLprT#KP0$h0Em7H3lSTTV0B|4i+2*O4Ey}^I08%t{(o|@Pt!iT=v89;96@K@_P?&)tD<283t`lQ8_)kNd?)PZJEdZ;Kendlc|&EvL(za5t`py!TQ49-#qy1C)Q)}ijr8a=wa{I-1v&)K=*0Y(WFsAr9GX-lPfpve;(U`HAKHWNP=2Por#J(fUc2#_I}87shVzPsZRSG#HS(tIHO64}T^L&C^m!O;U7)ik+-Ym{Q7_2LuNrXG64OKQSZoe5(RnG|4|pmp~KLHPJ_2dn`6EQw51evVOYjR)Z8{7W;nZ4KZJL$whZK#93rU0fEF+#3=nQ3H|2?Lx^$_>qyteEUwbFq>{!ma=(&+TWX|0;NpD{D}}UYUdFQ?0a04;i5XrOmUl$W0sMTR&Xwos4<}k6*i0RC{9}9=Z5BoQvjWK(h`E2lqr<~U`hgn)h#Rl#Wl|~;EUG=O%H=3TOnK(31ip7y~T~Lk4ir_koo1w5)O2eDTUv{4>`5%a;5j|pyHIv(a;8z9tu(kPtDODbSW5Ar*JJXg&}@>gfcXS<ycG6tR$h**WPQM$=cRfekyN?z;jZIb@(hxFrp6S1DIZ#j+RjBPrFEkHHC=BhiZ~Y{SXoj1(UJeEiCC8Y@UV;?j)H(-e12o(RzYroEL(Y0S9qO84RHMjx~SC3Bm6e#Yj8k!tU(3TZvo0Y>7B{iMkd}SIrVF%{@_<G!do@6S9n2gZA7v%YAzlyGzd<mpeP~{SK0w-q^(T{EW39;AI2h7#c-}^<WSKKQNF%ZQ%F!f$70OAS`tGqsndmK%(2Q8?9wu80|9epyHn9X|D`SCz`zEc*{#MWdInx5s_(UCf~4qU8aMrI1s;v#~`fu%@*_;)f1b4jU<!{h!I+!ap(OJI2Kh)P<4TGisss(U{GwX@Ze~eb=mQ%<XS>ds{6v>vY&B#Inv`Pr_4y-pRSvpYh<0yYkKSO8)!5}Owg#D_=C&Y4$)mVfu6xDr~7sSv5b16L8Ygc3P5UQO*^i|Gqk(Oe$hT^5!o<fbUKH2sK~adw)LONdD|S_<9w;KE+MZ@QyARhJpPC-q{%D>$bz9%GyT&VAc{eg@XT8E9o57$t{<Tlge#wvTumoh|9|Wv)}a6$nn&{`8AbO%#hxio32uPSylrPE$C3RJAGih&dPBnS9M}}B7j6ThZZ~`lHuTotMG(Lf5U@Nx;i?XQ*csP8$p+W<$23b4WP;P5j$;*ex(>sg-rd%N?@%G2RL6IKU=GVlV6$0!=j#`d<$0FJ2NtxA@!k4#J($rTu0Wp}c8)~Z-t6v<_Cj}ANwNjMph<Nq<~EjJmj<c(;97?Z&e(~zgN3s`xbqq@%#b%sk4<8+TKyTA&1it_20#qC#Q{u{7|^2XdcrgG%Rjc7C2Qj|Cvdy$bT!}yIvwX=$beWM`b9?qYHLJcelN`*A?`;j#OWFG4Fe0NOpNpUE!%XLQ-yh4+4M0flyUSLyz4`^;oxZc--f)x&lNZZ6({A}7R$nq;h+nj@OZEl?%DT|O>Sm`Wlab7X^kBSU%{HEjnEAAU2-{$B*>(@zO^Hp2fIkrufQHVz(&S7yKiWu9$@cP)j*Lro2@Z#eGGa-(*A#OH87mOH}8FMuQ0{cBi?}sl>s<Rck2W|eG8K$PbJ^2uV)J!6+$iZ{FWA;xC<>%B|$w0x17}SL;`<<>rDGV_8_)*P`gv}fPJIG{c5-tWwF~Ymv##dmO(a}{Q(6FXhhq|hKc}O%CYSgA9&d3_i17F2sW_uA^f6nNm{Ft+!Z28divTXjlthi0=;7Z`wCq9yD0DAD**$4<`iX~_M%E@9P&C-R8$9SCUxz!L?$B%E;EfA@)(bXP*y}sQIaGs3WN;wF9A|V&#JK(VMWM1GvxpDC1)o)N=+3*T&Pki%cnD|AnOgJjzo<#OWbYSbk5>)CgfzpBsfJs5g}CvtgMMN)AV6g!&#)YI|OH|tCDSdT33&PTb`2r(yc2q?>UtwL|_DDuY!qP3)62$B<QI}g%P?1*q<~e>X404x#Ezh`aLqKz8cS=>8p`WFYYYn`t#LJE~FewEhlJmq^>8|e4Tc%6JvA?eM2EeuHU^Exjl^{W~kDXL$@o+BiM*xDH`5>=s*-PA+jnxX0&5nelFC1;kQ;4E7X7VehGsb7vQa`5H_QbqL8@BQ?k=WY_*_S&I!FK>RO0pSKDCT705hOzH`lF#`ssoX5-HUhTx?lT>TKeZ?G<1mm3-UD$RL)^o(8AXc%2n8lsq`%pQF!6u!$i6j4{WPY)|a)!Oj1Ioh*QC2^W29u}}0cqNqpqc+4<gu1uvNzfGmoWUYc7vTtXCA}>$5a2rR`mk@Z-U~*=ne>A9F9kmP&`~C&qw|9NO8qn*(4BnoZxQXM)X*IyBL0x~TZP6LJr6Lb;(|Y8weX`sK3`S!XpPeW#L~m5(<=b##{jS>0YCKos*Z^*NUz(U*qv6b*a-}kvCX7Ns!wLypH=E^j^U!i%|?tAJqX1Lj(k2=m^;v^HD$Ne^oy2cIO(p5@?#e4-#MO{FJL=AqU8aqr(X6`4{6hn-C~SKGbWmHS}WXZxbti}&ta?KcThcnMA0DtcBe9hQf;-te^EU_|D%4z1ce}D@>Aj1#x_Iq7FsG!U+=m8?DYW0rJcUh;*aB)@St=;yxbYz3XcMxDzQ=Lj);gI&nMzaeF;G*Uuo&1&%mezvcld1x_TS46#0-ST<DzTjE10-p7ED;$wehhh{7^o-?}C@D>&VxKu;d<@LN132*6F6VVf_hr6Nm|6W|8xrPrLu@>~X!P2321$-?<yQ-_rGxr)H!-Y8x`6o%jkfo`pWG_!o)raT9<yK)2%<kba3@3v_gc!c=0mqFCMnPT*yLJ1*Ygw+i#Y%(Ks>B<C#-a1e@3(&ncyGyvtDA5FRUb2cvl``Or5a+C8q?Th6m9#>+O6psAD%X{xn6iy2??&zgnSVR$g#03&K}U*JeM7OV<!VI&xTxyW-a?7$nJLaee3aD!=+Xy1pih(6w+4@Yf<1^NXJ^N-XgHLI`~^*_%bi8R0*2XJV30>q7B)U4UX&LhjrEFBpq66`=^4fhSoZHr?5J4CB9@We*iR!E5Z9X#Nal#H@#1*Y3nwWt!6~IndwaHYFHLjT*r&<+8YYyHDI*Xv0^KH}|1+>X_$^Y`P9EUgM|N&B(cTHJoV4J$jWZ#{A{p*6Lfl7k+71B#CSHQ(iutA;RY;Z*4yL}j1IQ({lyN~Grhfal4+(pkz*X!_Izld}|6ptj{GLsD+j;?;e@33+()8`LMWgaC=bgUEb|E5tqNe2jgv>WY%IaD8!AMgce$BTiROfdY9sHUPe_cnpr%vq?uc7U1zk^LhFe`ZrhO_=5!`wYo2om`(ihf{*;0v>tnu&-`BKNeCaONXyx_k06o%t24wP>rh)14`VMG9%ngdpdGA0qjp&n7zNLTr%ICw#Lf%E??F<}9MX5>;;uuGr?mmPtf!c^S~4kgCF_2@6Fe>`~KxddF8ORMF{g3AK;qUlH)LLPY(t*ZGk}#)bJNpq0VUW^4&hJ0^6YK^|(n2M8{aV`A2St8p1)Fk+yh>`FzeN7ZhFKSeBfr-1NKt&X|@&b`DCAC-7-h*pBdeo^-_Vi?Rf!av!biL3T1;|WT1h5vTg(hkNd$g24j9v?WrlJn@vEuu_C@-6o`#)lBi$$@M@t2jdEkq%?!abc^pNq?7-Ff*~>h`=%uBt~j}%V~%Q1#sNHl3q_ep8$9tV5%VRvMW^`QorT{O7@20vKEEvDNJ^@G_fJHcF+@E#7o5b!AK5bC>WQV9(WCsTyXnr{VlZ5wV9nXpmtFXpN}oP0it@j&?KEYMK+1mYtGkZv)XDe8_9H9l9Bi{DfhH87UL=0pP1rRLpy%iJCGiumYk_SNI=+E8xc-yqC+B~?<nAZ&_p4~h3t`43Q+K^2KtG1<IDFp;L?;lpnxRSia*D(#7UXtT_8HEPJ{O9{G)Nc*KdW=7?~;;>bVL~V}e+S&)2#T?d6=)#D1!^`k(nABj!bTKoDy5y)&p*ZD%WG@AfU5A39tm%aHsRkL~POIy6>B7ceRdgIF%qFj6xQdG3a5E)+LUSZ4u|M?J(byh^a5RaK=xtNI31OZAvh_Bo=VsY4Qi$86LnxRQ_29Y+;h03(U%J_USh45xsWXs!Z|ECp+CDj%Yk48R)cR*QwwYfUXw!;yw(CTv)HE=h*KW;Am1Wi~MfrUKMI2DAUd_eI-;{Hdr*Iz;2>>Xg|OA|W3(C10yhr1&%Z3ham}D_5~AHP5pA8Yhot*vn9#+SBfGske#`yKT_`7m!@YrLXfOb}JkO5sHn3v=gKkIn=p@vz7!=D?4Q8M<K79StjfRxxqoJAY8-E#Q8nQf%ncZ7lnGiyQkqDjn`NVZ$1b9XHbu`BLxqx1Cu<Yz)O~a8gPvJnt`$n1|RuNQdrAuO%?d9Ax<|WAr8s5U2W>Ct@@L?j(+VRdl2S8p9b;qJ!zpCyyR7zik`YGR2fxT6vLr43ZyHP<VudVYE<7a)@EWKS$1FFpb#!~?i^L_W!GfqVt|?wD$JZ+v8-Qk{IZh{DO9tS3@@o7QM{ysHRTUI&n#G43kGqucME!QRj}|Wg4jJ^=nXtrX6zQ?Cn|aie}n%6>km@_Lg&zSlTIx92x~kJKz*<irt6f}z)!qrG0TkmTzhtkTYd~1H5z$nYVP1l0X**n{K}vUX|FOHMs%;#*9T;QWe8$pI3@VO<u~&T;L})y1@+0{F@NP90rA3QhR?EpKMh5r4F7Bp*eO8iSjV_js;k_OyeY~c;k}JM^>ix`ofw88<;V|J+IEJ==*t$mL|#d0{Va5yw|(3w<BV#0vPka9=$Hjzp<os-`dHscLmt1(q8)2F;>efujLWit4h`wG`~<9}HmaDwsBMGLzw81X3-;fa{jRo@cMaOf$-8Q-a0Ga3AD&H$_KG-_=81iZ@K5c_=P)%Uu({iHgy!Naj|5!a=`k}8NwstvLAA9`rN1I?DQrtlT3*D=vd%L!6_3^jtuLM4CeO0epzC0i9=Zho+>knmb1VUy#SYfRE{7spJQW_4&hqWx7|z%vl#QCaAvFR1;KJqmil^3EQ^`{+WF|7tIXpfBq;}Seu88$^0$&=14qAggT3(KVQl7-3w|2>(i*|yHQMDhRH6mPmdX6ql@14$kC!0r->K5^Q^@j5;%Vm+X<BUN^`b2;F;zF$YX?mg+QJ@fLYX`k{P9)16zD!@eF~!v6=57qhLr8HPrfwOPBCt#W4H2{fw51YCUP*VVb<q{CY^6kr_OwNt@9IJi7kih=Mv<A5_a$0jM`D5|l0XWkL_&dKI-Z{5ffzMP;o#_0o$HWqF8e^V&Nm_5=!fDU++AxX02TfBJg^;a?K5^=Y08nbvfJ#}^!{!ZqSDOx@snKGh`pokFG!^aDh6(cMMF+rv171M#=_l$WjJtmI~O=#Bx!?>Rydqg&{G<^bVr~WLEAGlq5>y?!5CJFlp|i~`;-ux!8ax<!6m?C&38(he)R={u8i=Dr)Fnj#cL5UO>x|Uc7e~=x3-!vyI|o+q%}UtZ*VX)e?E*V<-!xH>QJq(G^B?ieAh;%%{+m>)!xzE)vn{~i%9jZHG7`+|BflL>I|n~Xg^8gJ+L4pbR`%E3(yE*GGJo$I5<f?s8`VK*9J-1A3msBhd|%F>C~c8A%;F|s{2c_yC)~kTX>VtS9E~islNEWKm)Uim!79K8RWJoIeM_}p~O?Jvqu75ch9f?xC(DjX<(+w-#+XGBxxuD6XZU#H*M?5(fYNn7%>}B6|=1o`JP)Sa5qO>J5a1GYe~+XwX~GzNt}tvFs?(chaQWRHK0~wtF-W`H15<$za?lph>}vZn$}!aRA2AS0Yj!m`a_o1-&h~;Y?+WKs(4ox>dObOfO%;{c#&&_^ZCW2+{NN_BW87c>4eX~2vWVk=#@<nMqflJ$XK&S(YaCxqUG@2uBfAF;!ZOb?`Rdd=!<?O>GZ-{0KWnCyD$E%>jz21rM?qgyToNmFYS3lke0CIRrNj5<T0`!XDl4br|sC(b$}=4ZM5Rc)W#k#TnWU%d>BiCfC)P-!FQegYD8M74YlP0S;K6HPI5&xocLv|Z=-UCROtc<^n#WHD`B;Oa1Cpt(j`fsoPW5`=7{<sH`3=SFtXS$U`+_~2}p~v%VNF}E(n#VMe)}tEbC^LH{SW9kOfK>VCsQ`zH;iriT68$x*9G$svf~685!i~$M6EK``tsjx^8*XGDr{D4q-4p9c>>ck!%xQEX8>6>^L6B1{;f#E19!|{xWvq$@K<rH5J}z5=b4wwLgZeQgBW*)ip$ka$5OjD%OT%L<nKcnPrbt=t{EBdiIGJ(H9t5nU1w;&crT9O)dyKIE}}wUbr3f^*tW5o+>HlDmX7Put{e>wX)#Y@RYwhd*Bn%s)E+(hqwW0c|tZp!uXzPt<})Vnq38X;LQ@~j)Z65W01#2__r?2uF;0{?$JLCif8~CO(iU0HDYQh_0NJ=H4s(zT!-lVDPF;_K~GB}YJoSTOsQxcI~{f^*;Am-tqPj1NTAmdJv<JDE~7}Ov8KwkyQ0Ac<UR?)Q(;>}Z&=9M5@s*$iqV7|X%`)fL8|hXV`Ti$wJcUFq?(w!%dFi8lMS^|vtF0z6sWY*+u2Rrm<O2I<Vg4J1Vkd0UV7}o?GDN`ag5OrxJg0<;B0u!fy)NBAYR3MFAl&-KnC<vvh)h8;rN116)TX?<Zg!*Tj@G756^4Y|524xfGIrjuDr5FyCv(cPWA}U?kNt&b1vrRmo^*eE#C)Si~HAV9^6`2F3dy>4sW>D?iF7tYyonnY>SfEp(=ietBbQ&1_wEVnqN!mJ)c2atBhV#f3O4xoFGGgQV;;(aK>==$!*M^`LFryU2;4?vrI~NS#W<6U(cqMjTIYIj=!J<t4%B5p$0SlX?P}Rfb_(eTIi>Uz*LPYH&)rU=~(lsxPgYr%f%=)toLIZR|b?4F=>E+Mh(F|9$2m!>33`x6=2$C&ZP2w3th4nfc^uPLc+ji5ZC*AB~_L$E;xlHUDERM^x|~sa*lEGkBFr6t4mBgPMrP=vOePVZ&nd~GZj|wGFI80WMw68Jlg#Quo@39UO1w~+DoqXEAmLo(N?qzTBPdr!%j15Snm>%TxyM*2&phUlLD$(^}9PsObbYq>W~A8ic=65`kGjZLnPMRS{Oje{KVvlPAJ4}2ZR4yTuQdlA1hkd{qSFc;T}*3cTGu%2=4BtVpo*q>y`y3@XV1y6G^4#glfGj#CHoZi{Ref&ZS70R<9F_z*9R3Dt8S5ir~sA#*1qSy|fat4&nMb0}^5`>bI_V_~J)cb`S}}c_>P&az_JSZYKpqG0X{0Q>UrFVRUlVV@13cFysvGZ08ZzibIYi;y90-)8{IkY`r@N5W^y8w1ZTW9#kxHk~?Za@w}!$58W|)={z6eqw)ly1?=k161>y>U;|5!M|1k0T8g!!Bn+e_Gd@TA%0GOso8f?uaAd2)Oq>pt%I`NX!V;}R)H;W*@(c|clNY*gFx4JTFe9^7o=+S_0Ih2XTm^iB-Tt?V{Td9m)VxCm2(73Tt$;?iHkDFt`Nj`!Rb2+(rIwxtdo36iLxo%-QR}~cGlg*R?6l%{-wtg@HbSmvZgY~vxZgr%p|V%}u)>kue;>Rr`#c(&$YF<rF0hGV>|?6M=PikLQVKG4@17WasIa53VdG%>`AZE#hQyp2CN0IMjvjt=+3bc==m{craMl1%zB&om<r+GX$ymLia*LIwa1^K4>GiqzI_l>l5#rfu4}#s!RZxhF`fik>^z0l~wVyZX0=^wf@zdP}Fw_^1+XO{hy9|m5DpJB65Ud$YHO}bw*%h>vqE%z|O%$Pth_Z)n5&Tpc96@(Ld7E1?*l;#!+%!GUuPgG8D|_btV}WK#2t%NuKlC@Nf;(E|3i%SSciNPHQb&J(!Nij_7?QEvzA(0noD@?QFNdtl8b<R*6z@-;y<s4{zrqA7bshb)zX^Xy6vhL}@Xxy<P7UdX?*Kp$CYxjs_`qDA;)*b6Nj{0nAHPh{@N1W7l*T8XzDYth_#Wyf3Nh$1Lko<KZ2?x+ce)6rUyon>*~0>XsVOvFHOX(w_&TiBd(Q%AY)kan&cDf^I`VW5Gshs%F3j7x0PAO=#yG(GbmY04#vf0_-{c7<X_4`Dx>AH`Lua21@+b<6Vwt>EE0asXN}1|$5&Ao__Bg|*0rjPRj(vz-5MHr-z?G*fj^QoVH_J{Nsf3w3dA-(Se@`x;UUe(A9qBXwqCJ8S7;I-Td=YKi=+(%iXy0^tC7P3{IjO4dQO*DpH^(9_)e$_$J~R=e=Cd9<9>m@;MK~Z<smz9w+qn@;c@y4Le<s;3pXP3bbRpJCpT|#$eqRTrIdQhd)UL$4A~??9hv7Vp%uJtYir}$ii|6{T{_fC(^YpC%mX$20MePH2T)Hcl<wii?L2gA+Reo5J<|PG0Ahfs2>q%R<^raj;2GYdURMPld+Qa7y%}rkzmE;PH1kiQ<Z^}KA|8L!vQUmOx<4|&hfpBj>W&IX_qs@DffI6H@PkL+D9Nz`$Xel)tb!-wvEOr>7(_8uJgIEJaWLH@DF_6ZK@3r&yuQpI)DKIR@vFK~aAYtk{81~Fl`j>x0kBCM2JprF**Wuby&z^aQAU=;-Gnm?Q8+4T+Uk6kPQMjDzcvObnP?oPo#c%&;0j9tVhOp+jpL?!qUfgbyHX+Md|Dkn;55qv>uB^vl3*t{2@u-O>?@d5wqT;>WOU`s9<3X?4!Db_rnk+dTU(tlk_G9^w<4S>kQq{2Do978`ol0y1`a>bFQ9fe}%#%tBdN92+u7%S42oIV(YC~rl5|z_%g`8DMJ>Cr=W5be?VGacQNyjS?v{d)SZ)a!lmVp$HK(KqweLY+)yM$<>cO_Dxx$bB|a<38fQqK-jynJR2E)0LGhtm$ZrphEfKt0=;!#3V{h`B^7i0*dC`Hbr%w`vN4t}xd3{qs2Q746-*-{%tr4?Jzc0<hr5Q>)&P@stB6bb5MB%h^9@9pYG+W|=DqT5k^<u^&A%z3Xm;=l!9EJ~)#Fm1Ybutm2>*DuzfVxa$_0)(<97w9S6b81CiB)XQiv`wzgf3KS$lxvFi$;{wLM^1%1twEbKj##aERWm<&gT9#CZ0R~4<Bx1ejaN*C}wm(V;0P?nwl_eN~*(8Szxt%J{<RL5xVFs2jk~l9(k}mb5VGV9c@E@dJ_j)y7vFl?MnF!=292kPE>WS2~=joF|yjO5mz_M?_h(-@F>=|DDI^t<HV1&{^dklJ@{UQ`Gm<xMOy$QBwujkA~_@D{U&r(7)2Eor*7W<!=igY=psl9VovKZBrsD$r7uM&J1DR;tAyu{-^05c#|3)(W`1G7)gj+82w!8HToBXcPm@s=BS{?S8mHDaJE7bja-5B8lF0W-(7v<MQ3yrQSVzf(nPzsg7f{Y9-OA`i_K>q9|BYU%+(9YX8l;%l}Vi!p7B<nbq#jy-uK$w$y9j<%=Qq(sOahP5FF!4c+c*)V!kdgTZKX%CmY;yZ~PRc4kuIWwvLUce!Pn|e$%&!v>Eoqv`7q<u&IXn5(3=r#Cw0_O?BKIh}X2a@<pgK3iDFD(Fj<}t_rk5B;`H73@YCuhr=z?2D2MuCig=?cEurIO#4iU*EUA~7;)#t0y&X{QdBjP=3)Bq~X^0z>XE;IvuNy(4MWW&XAzBML4nVjGs9Hk6nanfneXxF(TG77`EfpHx1JrwKcRPhV89L?k`ehegF65|P&0QPs_FDL+Jql=7lQGypIz`Lj6TE!Pk1a_EB+k;Wp+-hDM8UyqRRRZ>nnkVyE(8J2x4aE8{_$AFHraQDRpD1i_(;{x`R@t3K%pdW=3;I=8h1XGy*hB2~Nv9^$fj(AgbmZEn|Q^#i^WfvqTUA}M9OvZlTqk(!rnKA*R-5^RSAjC5k<pa+h56(a|!L2n=Si=G{+7ZW4f8_G@tWBfJznkl$p)aDoC1sNZ<2$~c>ov8H(qp4RXCb;Eu|5g;ZRVewVq9&K+yqB?LeP<e0-pq-J89e5u(rWM3A6J=i8WLv?vh~=M3aCQ&{~+qCLUO;o{6*kR6dKKSuV;j?b(vtW8h-5{7iMe#YVFcSn|-^Cgl9&hJc^@2|L<cb~R0M)bMQkI<$d$|L8!RUW_}W#~3tR14%Ll?!_m|-B*VLs=yo^Ve)1tc)_H3vmH7rjC&Qih}}S|STCZu=cQ88zh|uh&IVT*P)YB^0VgV!pKXT2^SfYD6U_UOMmuTH&og7R@opKN%j>k^1K$%Nm1*Wl^^)KWpT|fp*5${<cs~-8J`@zu{LVvWQV~|~waDwSa&vW*fZy)s+2Pf*zN=?J8g6NsCm3o_5+I$LT7f+q>wKKRXA(V_AJOx`R&J~$TpBA4|KDqMaK#sPAoVjGgnG5B$e{O4$$SaaiFS5GY(Kvp>I+%J89PHa5fX1$;C{6+pF(ta8dS04rojuE`4^8<uSdwaDq6_z=1N<%ReVT>a=elxys}!tzWJjs9BK|^MHUu_X<Z=sDVUalSth5PQpid!zf%eq&INFSDW$CK7;_|a=W{X-%wooihq$k2L$*Oaxfsa;c*xpA0~1O_YY^l%ORLS!q5jL_1qb7aC|B!c0Ik!`JOe<VRLvQnGgB_Lu^T_tsg2_Sbipf{z>;CJ6WBl{x(B6uR<I}rGDBFa9No-_eFX+E&A=4QxeNUS*pA<A)dJ{P)B-HGw|d_>>H;`Te?VZ;F1^c(MaKJmVW*s9OyvJP4T9S0q^M9Y51#SnwrsvTw1{gBHO79Y6M=+qqNup<1e&UsY}bRJ+%Cfc7&PanCoA7ii5nG1d9&7df>WeB{1t>VT~wDb>WamI#cROgRp6$+5!P#5HBm!P)7c%^4;DgOXYvJUHi7exdq^hte1!ZnYRc1USd=Dk^Fw-o)esOtd5T6@NYs;Wo|m=Vd1WUfLr#8ObqO4(hoU)8Xli$H`<IFCHgfTv-LeAWbP!_qq~wRHZup#>l2O{~fD>)=JHG<)JFLuAPDG5x%u0cH6l^MG%n&?9h8n!dO8O8En1fdeA!RCGyUbjk`45$##<eVReR=e-Jjf42e;HR-<HMK7M}BFSDfA-{g{MIa91-zsz_s7a2NJCUT0wimdU!2G;$W52rJk=UT#1pi4h<rAF*&hqYodOnQ}%gVO91FG(uT!juPGibwE|ldLm4p|w6$$SF3PR=y*`r`rJFT|cys8Vh}6T#4fw=hhL(VG=d96BXI>}t?p(49^_xOoCiQU&v1Xcv+R!=d;^rOIUiS6p032Y6{X~YMr^fR@%R1R5I9w>X-T%|(bu@iMw;0{?T;P2R#g2E@2o!j1l(4erABAZG%b%nPiiqEj)25P0zR%6@nHN=-s}@ku<6LV|H<1mBkI(S_w4$esx?N49;bTeY>RTgm3bG7Q7<&jM%79&ZVWlb>NHUGLRvaUp5aFm?K1&dirU0l99|YzHRkB7TJ`cO$%DxR$5((PF%W}dF<r3UDRd1}6Z$@!tzSS+YgGZL}2AnXuhF~LJt2{R%xRa_+14g(mP9aILylN0a;NKXQ$IDe%g0~|G2nJ<`*rD4rsCLOLJ+ze_42N5ZlYg)>(gu5kFocb#3YM2QOS<q%FKXtbmtp`!nS=#E<fJp|UZBHA|7LI*C!pRw3)(e}-E~LUiGT54EpuN>VW(6u(uC_X#=d`XeGCJd?o1V`Foha>x#4P$FQ|h2NHF7uX+j^=Aejybmq8k0T{nDC2df!|Pb(}A>9cuddK``jd}3voQ5jP<$zWClNH;2TeD?J&1x<jXE}eIK!xH;iJH~e|xuZn=N|gsK4;e#draO$J0qv-}@#%|Ozidhd>_kYCiARi`Z@B?^YNX}<bR>MV6@Aka$;bIZ0K^LZ*?zXCG6+OM0X=?gu0-*9=UkL&Fp2a2BEEm3wf41~Tj-42&j5N5b*#}`-?S=F8@b&NH~7-#Id0bi?;L1;ra|bec1w1tiH#E%!?H8K_wNit6OYkfEO=bhmD8@-1INyfI_@AsWyxC~@bAnI)M-ytR09=~wBCJ{v7`ALN1%DgIy%<V6_KBu06Ho5kw2~7$_8cTF<94hZvpn`f&eZRxfq&O=m-N`eU-s&EQTKNzc1iUzS5G{pA)esi+>Og6x5(9_t$PutvW;xm=xv#aDgO>GYk~+g|N`xwO5#sBJRD0SrZ-#+m}TG)Tkx3nkM0Z0LOp%a7$TU)#`#yg0*l@igFRm>C```Mr>^Qb>>O4e3H7UVXT0$#BOCGBZ6eo;^CvxRQNlW(*@qZ(V%&0wry13&BXP*JxrX$L}tRHFxLwDhQ_!OnaYL!UIat&uN1MZ);Iq(Egdyk3QE&fCw#0XSh+06zAwi7BH1rFYfB=|PG{|qUqV(xK<pmA*u#%sZZo{d^c-7>ctNh$-IwfU$WTv#fyP#=P{Mg3)vg1O(p60MG9yVU`0?l09U|We!fu<80Ttdp{I*eH08`Ww(?aJTKdk62JnG?fMqSJwoLAb+@8rdYezjfq!xF`oMB_ZB6V6pOc&3Z)VShif|0eR!SOFG`c3i}Z7*x+Bk>YEXm~e%`I@NH(&&X8d^`0ai(xA+IiZymjk`zXB-fK`Bhmca8K?0{fOVzH`iV{Y*|6lV78eM?W&fr%pzeC)*kj>SF43x0^Sn>_wMRY5jO;d|~r|QlOvK2cu^fa@ZPx`y$Gt<yGqR{e941}effq5^qA0E};cP_a4|KL4KE4q>jpd-GL5|62DzgP<Ol0gip#Y;y~CQU*7nl()-Q`aoF4H1fnnZsqp9@soOUV(@E>Cq%xF6nqCg0by+@dHk6#;K>o8j67?QglAZ=f`9N`Mw5d$Red|VN*(TB2XI4Iunx|ae-qs$9qd{A_zJ!D(?<WiPtP%D2lhF$HW%x{MIBF0&h0e5cD)YrJsn5Q;th)#Ce5Tj3elR`DNIAv@IRuWRJ*2D0BPO-h0Ui0uzSC1tct!F$;wdLkN98P12=e)vc0eAXCLpG6k#Y8IgMm<XagP<Pk78m$hvI%4+uK;<M);r0t~^F+nB>608xi0Sc1MY<M#mbFl2`OWKnWc~+pOKnP)BTGt6?P)}T{ORQ35PwU~GaYso<N1u@_HP)hpm?Q^|{qKkj{0q1t$7i5mmkZ2Vz?dSm*-Hh?@zN$xKoCi1h>~BIC{!M34dG;lOlToVW`O<nUu4e2AHem}TLvqGye`?DQbHuSza`0K)@8r!*~G(%<IrE7aR%ix)_I#A``hG&ab`n8o8li-39Pi$RIgoS*SeoN2GVaXYzbXZmQbxFaRZkyeP9S(g#tUnIuOM+=3xTnkJ=#tW^Qc_bU~u1!{mXtJO~3MKnn(*7+;E5*mN-8toBFmB2qUi4L+Dm=C(gzOTpDBhOG2$bbFJl#J?9b|6-uCtx3ee$dwqoUVtc%_Zv(Dtrd;m5eo^SizF6Wc1>#OQK;rMbA0`0Wx)|?6xW!mXiuc@bQy&EB$W}N!`5}XE9i|D*zE17Jk2509P3Z#!S*R^7W#u7N8*~AdDB3aIgekL)8|~y?tsFW#fEo;NQ~a{i_D<>_Ge{(J<uE3VZd>fJC)$vns^Sh;0|DkA;Y>BIsbf<#OX(Zf=5Xm2`pgaYVIpWUz56Ggfp6SEi^>Xz%umM%M>z-Iz!Z37+6+i^g~+k9K<J*JVVS4^oBP7K-~U#iu703TrIkKgz<M7;f+7I>ny}Iw5+2+2*^G=Iqs2d9?Ex5-C)toYH~0PUGsDcuG-NnwYmY$_@k}Zn5i*N9eDQf5uJWaAwCLD!Me)x)z0Be@;+*|Jlvl*CI37KdDC0RHDUjWwHK%JjOBx|KiNB5si|<-oQtsZ$BKun;2<V~`^Ox>^W8wabN|sNZU%ZVOpe<?F)Gxre|~<Q-)BDndM}ALk$p8jlqcR_O?yxh)>9Wdkj(6RtgWxz_(c!bs`a@a$QAWrORa$4F8%sU0I|(VSHl!iLnAT6&H7c-u!li~D^<x`?u>5cVN!P%$>K;@lw|=2fl!ZS^_QarOA0HWt`1RGq$1s9I%b*|!cIwJu_zq()GUK1&jH~s<-neExi%pn=-OFoUWu>#AoGg1&6^;^+02qaG5W@_n+2gi$VY#P48D6g-Qlb8fqmxe-0zj5eMEez560{CjJ9Hsg>w_6!lQnl0bz(&U?Aro{5k1-Shk$oGdP5o^^pN|cB9(+MFgGaa?tJf>PR{*5Zgs(&u^~;XiUF_3^K&cnk+E)bbJ~%5&yFUggK&td%noK@Mq77Dxz<r0tyOTbY_?p(x1<^4K|!Knm%s`tJ?r#D%BYDxiGBM7UC;O{?wCO(JL27#+i#36iX5g4Ufg-7%(FEq{tyOrnwaC61NC1tcG!bu(DeY+$&Xu1%V5GGu<i#BLEKWmwt!^RprWnz#Bo1-h@tX30czTX-R02the;fy5da5g`TSPYKGO!s=8ct7~S8GZGi?4q@k+H06K7R>WaJuUZzgJ8>}Q^`w!_*;Io`Z4!}~J6cO#~W(HrozQDWm@BZ=<{UJBOkm9&acSWr@sZ!n?8(=Z1OP&_@RS+Y&-+iSZN-{4c(Y^j$c{vM5pY`FOJPQkA8=Y%uM^AasU^|Po>)Kf(>BE~qe!J5yrSj<=dj04AUr9@vVJPE;7c}VZUUgZ6+aSjWwM=n>ptXsZuIiA*+k_tYV@%A`Aomhy4u{5UjDS9wZ0`^yse-(q_?)FbLaP@G0Z`(QL}92Difj~%GVNwlY=i7}(zVYrz{es|))f@_7CZh<8>@3oWC%g3gQ(R3ER4=--wDj`RN{3Z3(s8xSo9oobjxJHT_ynP{1>2|5=88>1N)F{6HO0uDx_R1#CazzAJ*n9Cs@GI=0ztqA%8LM*9@t$2Bxu1dj$Bc{Qx+0>kC(Up{oS4tnM(byAJD{1Beea<qkB0XP7cp;qROWs`rCB(jnMgTQt;8E${L_VeYI6#Ew`j%(K^jg?wwK+!0#Btb|1S!^Dngj0`PQ%>KF3Bo{nojuHwY2bp6&nTnE4H1-k(VQyHK1n@j5YRY0K8zL(cD;f=1PrdMOmorpN8sK_&A*i6SxjH*CpOx|e*&?3D?F1$X_WzhE^1W9k^eEc39w+3~|DlIAc4)x>k0%!#Mt)Cfc^Ap^3V)LQEsNfJ)H5$Ku_$rTNSQs4hRenT*~Rh+wNq6`Y%t$c1n~~$SV)b}EeL+$wEr#VprdGGu1Ep{ACrH3U{G8(?k7J)J39CC;H&$wTi#C}zdrsPfBptOTeW^x7Xs@ijz+mP(NMFQ?L;Wbj2N&!E6>J0eB;@ov&Kp42!W@x%rAR0@tm;j2bd~dRmzHp65jW;NY8LivaN1P2$W$c!C3bJZ~S6+%jrP5qBr>5akifET=T^t4)<(7`5z6`UWlxC<DLL&*{Q-G*tM9#aI|)q)pt-v57$Z`F=mJAtOF+_5Fs&w=vKra3y)6e#{C$)Z1zSqNk+RB?#N|CBF3Fd6QWxM3UT4wshOA^{ev)BsMLz3@iTEYw>n=NCwgh{uj^C7)XE-wB<74G3@YOO7D$Nv^e;l5S41bBp)yb|aw|?v^!-PwpMp$^$1kbq_3C@ES+*{vc95twsA>b7NVcC=kH-NP6}d1|GlKhjfGE&ijlMFJ>mvf;7iT5KuhNO5&6;-67%<fZ>ywruRMvt3!9GiCTo9>-yhMx~T|w<EAj)t{WAC7<E?4Fy7*5*&o5r=Hd0_VKK!h7lSQ9jO@g-SzCBR=yk51f&CDFP<>8+k6^Tg2u(@~P_LX0+3xh7~61-*<SI2QMLGlQd0#8e+QsJ`&wbu-*UKRx#T6Yi&$5rqyyq3Q{hEQzXBWG^)gn3y|hqjiM{bB`ARt<d^9g64V9+8Q>IX4A0r$n*+oIfuYfNB1m;zAzN@l>1R53i?-Hh8U$EG_}8zt{zhIvy0H*yVnV6;>wQZ!!(*^Cj#nBYQL_LrQo&WC2_N)7$`$3?VRG@rDUxAC|f{#PXYpO^=oj6X-0Hcg9{n@v4$f;L`R^CQ?==3FMq3eG?{94GuCSyC9Qg!CM(Bcx1}KyhnKedfap^Y6lGJ?NyX%H%DldWCNI{G?nE6`(!MUus(t*IwKW*KG_H|9g;aZ#CrtX$1i^&d*g-)IGD~8fBWwVY&?Nx+N6v52H8772*L4-k$SkmD_&OFU@zs+B@qey%I$v)Hh;TDKb4mS{Rc#s~a~-Oz0GjI_%z%u%e;zx8ES+B9gxOQRs#GVn_yW@B_$MT=7$=FHrBM+-v)|hq@btFa4jzi_8e#A0F8b?Wwtp#s=iOZOz9}tcD35(=HoGw~r+N&b*H*A`dG)`mj(Ca$TBc7=k(6qJzJ1EBIZ#LHL>pKql;1sXGW@L&3cvWPXa0JL&XJVPKz|aZ4vx(ZZ`*+~5ML~a5)oUeV6jGOcj{di(2W|x@n>`NmaD8L!Ef5L0wbpFmF)jG=FF5zybm(|c<4OQ7c1upI$pB5=AO(i(Y@5o`%qR-zzSyCyo5PTfo|aAIE(EX;>!);o!m-_55zB8-0Q#f=I@U{b@WjfbbTy2@l<_r-C<MAQEtJuxsmG*r>NHTX8bh6paQ)TA-kH9v+5up$oA2D3@tPgO$zOoN~M{LFdq=C$zaH@Tw!kFg3Mf7^l@I*9C!Zyh-Wh+_TtYB*YFI;4cyk8M55Cqo=~D@B$+jmd<3RSDp2M`nf%6E&-X`eVry}(h%bgl$l89;LIB8JnUeI574yc=gMCGZ3^#JL!d0{a>R`j6dFOrGfH7Pt1@6?67XBBdw0jFZsL+FqyBKf9H2h<BILs3`G?k%^lK72~wL0{@8mx>bZkKqp(!^`!b}qb(Cq!X%pnShUaZD3ZI~6~5#`LuzoWyhrw7~Y5ng2_*=+t*O97~G1kReKXT{Sf*m}UB6L;#@i5Xbrq>Iz;L18nxV8L_fmD+O~iaG;x_G(e%PMbChczQZgpk;DWb5uU?eqE^GdRsSxL)Xf4YQ+A(FlHH1IXqv2{TY34{Oz-$e$JZ1Kf@z@)qE|%xbk`1HyhnQRphyWVjhX$4XX-z6<okSBq$^BQe4X*)!RM9p3AYFC9wH7z1*!7O+Q{iIG<ZJaBtR;P9GJgxtE#+ppM5{}Pr)~~yJwv|!=-?at6>*~hAuB?4(8RtaZWZ1H7UQ1t>?E&S#c=xPurDx6ZM7eZYp+<fZYCTYfrqoIe)0{c=0`VwBepodIWFNri6<ie`oOf;ES6?d>6>ZmO5OCpGF~kGUpn`c`+v;JkZqtqQAQ5#J-O?1pH3M!f{ve6zU6_j5!2z^LAkvOpFDItat6zq8~5}rkYbc9_UAtMXIS~B^n&=BjDT!?WQ5_m#Wr%DyJ$#@G6)!Ie#1(ArJe0y_1IX;nBOO5xCqRSB)SR=erSQ9$Ca@Lzo;BWdD}Uqj{llsp58^^vm}rEPZ$^_Qsp<dic+~^X#J8HP|B2e_Q~-oXuE9fCS0kP+tFu%y#ugED&?rs{i7EMPhnF`iN_GLM%hNLAI;fRKTX-<(l=u?WX|U$Rua%e!I;?Q4qx!+6KI@yC(*a`#iPy*p~Vnzg-@6Qaen*3$h4<n2LF812CzqtJ8)CXA=`B>ec_CG^#*$z4|vBM09*q7|0iB4kIZjve!Fnl5u*jhy`GnuQ;H9ym4alc{p{-S4GITLN~?p$}#6XF@l{#s_#^p)6d8t9FS#{{Po#5R;zp!Gk|Zsw<~=($$SU(TpAt#>n#GwzsqV$A!VI!F`v4O6F=cs0FVOM48Ff=#k&;oUfDGlaz*T$0lhc{ofwa}fiLH{RUj7dp(Jsz%pZm-Y$R~K9taF7pJ#E(wf`6s82#HC3Xg{N<D+_H8qtIkI+D|PFQAnW?m0(Tm^KNJl#R@S(;Sb5^d*+0;yF3KFrPj`;)7xpufNx3*NC3*JcaXDtnJgS_J+V%-(5eibGb!^K^&(MWgI1)+X=xIu}9rqzA@mCt&8iwXz&C94F|)yF~g*18~3MU_y?pW1yLcJ<53x$53m)B!UFFqj`$v}WdO@D*!=>RXC4SSF55l)wBt}^GB!5vFDS-j(<gwhg50RVavNd@sVSpBaXy7NYo2Lzdw--xFEd?d=S)GbMQM5fDS-x42{|bILqHcy3vHm&P7M8W&IiFQAakzzcPGf+eOhgXHJ9?gTWSrWx|;Onp>EAXcpYjgy+M>x!l^c}`3Gc`tut;Uw9g}!sctuIP^rHY_=3LGO`eh#S=<Lp?3E_E!C(DJXX5Y_5$iAuV8i9N59~5m*HB#dCj*PA&bZ4jmsGJOaPd-2)F2?<B3?#1DY6^NP+@X)iDh@g*=dkh1Gd}K2N%4USK0r-)S#I|OBWrr8iWU&uo+n+-tIm<sB1`Pr!wT0qgcYt#&aRp?hV3dH@Y^C8ePT+28LfXy5@5BMx>MX-*bA&=C$Ja-E-vNJ1B2E+;8LNVj0T2kt8(k@O0(-P%Fer(uSQ#VT$hl-wIZI(KHmUL!o?8D+HqJCybW}^ssF!-)X!m&-Mo>?fz%DdXDLHU(a5|3@IB;fv<WgzYDaUwoN};iYwf1kxOc$Wx_V59w`q49BW$5fCH)2!;u)EnS%GREM@9wx#L#Z1bMp)8aVBG5P@1c`3%qEvpK3hO;%zWXt<tCLI6XBa<Ek!N+wFpu2PbO-Ao9+=C8G_J8kmz8ve={Hj03S`q62ihH*n0aa^3Q^su)viS1Zpc+4qj{5B~JRO6JPNr2nU$VGW@nsgsYuE;Fd+#F5dgK+E|Ja~OM8w%~{21O|z)#EXIsnjUy;r~d&DKW<>MNzJtaSnKuEy??MjS^6#(~&~wNGo0@_Na^isR8YHkz_|?4M)|(SJS+Z<QbCBT;Ua)$R61UJ-H8M!|?~FTqcZC7sF0QsvKkolB;_Tl3Fo&xeM!C{2bqxxC${wUDHTDK!kImoG6%`sB=rDB_gX?xZU51$}J9s{|00Tv0bnDY+`{1<U{U{1LP|9xgNJ0cz3(@uJ6kADHSQ{wr=L`ejM~up$a0B6w(rokU<$<inH&Co3RjB@EIV3kq!eMD6C;|eP1dPm!b+g&OI2sK2)7owNqR{2?s;SMx_4r5RPh&)oTS4%sq@{?G$=cu3)h7^>gM;0xp_ov@DPA3v@&FH5rE{*BQnmF<m1L&5DCO?3HDm_fRne*RMnzuW@5ZFJES`l0{L=1K?bp%0CNhFuwOY^<0v#K#E&>oU9|NpuKmXJ##>`*K*_GAW-*ziVAH5i7NR7l!-m>4cN8@t@=1FHo97y0uVTOEhZH*2x*Q<rpfFF$z<pCea+mU6cjnRKR-)EN%yZ=<4+t@twAAinLxqXl?_Ed53O@H5jZ0}Ff4+WpuGXx>rN-b<nhLB^%rc&H*KC2&v{&$qNHn>9W#$M&^M3Uy^Se5sj?XdJWfg^zArL~c~Lj;q2L4zSP)9IxeC%PJQbYu9@>%DLArhi03)N_Ur{+-F18#4A#ZD)H3E6mW=Hn-k4PPK>tPX_mREZaQ;V|CBY=gD{2P(`S@LH;OIT!KX|BfF=G%yZ0g+c}D=~6y_JoKkP$61Xz#P2-y{81GmICheAWHL#r*MLxh(9fyZPV++Ig0a5pch@pgwb5EPnK{T8m1c*J6@(YRq`1W`>(>%MHp)B0!_^u@fzVUAcJ2RV6z1zBgWK<h$`1Qt8i#*HCNXm9%`<JkhK|9!ARHKrm?;=v@li=^0tu+wo~MP@4ZysKzR8IEQsG-;NDzsz47sP3zl5^Khew)edV9DDmSg)XQD&s5Zg?@Hl+=GDEJST<IUkxGhRTa==HfzE|U^5<^JREF+6b_ZXGGdarK>q{}cBmS6n|bC9mv-P~wK->`0bmIDC151;61l2vi<gAgH#f>BlsER0q^5LW?j;etI+{b4IiOTI__&97vW$y8BZ9x%mH*L;?E|ULu_;YmqMACB0|mKk@Zddj|m}xWC)#Ac>2e2ZN}`*sTRny)NeoIY5VvW~h^)Y1M=Biv6PWzjg$(IrZ1vHjBLM^qdZY&-iYr=zo4no@=%I+U9#e6H0G~CNCe0#Wg#7RLZ2L@+>k>GQUftJ6{dNr1Tjeq!~bJt~@b)Hg(Q7DSjkw0U7nt5a~{B9P49bNKV5akFag0jjzF-Zv+rrOmeswyb2=j^%Ii`xDY;oVl1{l&L_VNI2@Zf-TCCQ9;5^$L_Yv3M)d2W1mS+w?BNAUHi3028pkP&gheXVAq?bgIE6(B)l_fL5Kf;X9})NmCFUHL{6F{?9B2apD&0scm38)jigU|f8$KRxWE*vqQ%Dku?9Op7^8{dv0VwI>vc?Tbq=^JkdNIc{-4jX7-Rfg^#Rt#O8;uAv2c-NVhf+P9gK#?ttzfujh%NkfZJv2<=>a_}rPtL{<rh(`isR1!wVUQs)y$lZ`6K!ZuCPb8dJU2>DjQ0P&jWLKZ)X~-5nP?i2g(qjmt_`^pczVVTCIOS*Xc<4A3NV&xGh~5AsXgFB=vX&V52HWhTY*Y(*-Mynm5?mc-97hdfRSWp!QoOv@1?U4u;{KTEQ~Qri~-_Sghl!+LdIgvu70XY~?m+0)iOzdL9!~Ah{f2j`??1h>K?Pv}*%a&Tug~Mo_(4UVw}1-#L#~k$w=%O6x6+94)87zq22EEY+cn!>1221@ifOHT8rtg2%LM$SF3*00yYNEL;tVFu4A2H1z?hl!zKXKxvyc!!Qi9s~wP=uyxD|HsR}Et#P;`{@+Yh-#(i6B1TN9by_+WGm78pwKqz3clXYe-jX&IPy#v6oCD;e0iywr0o~!~Xh>9O8X8ar4Gw4}3}k^~9dGaS+<?XM5tcIuXN%%fi>;l`{YHX3_onY^cRZ#RgxQa*#J}!KMSLScnRn|g!e+4+yqNbSHmD7U)fC0%&Eaeh`~$s~t1wl(&(;vm^w9KlBBaeb^7FhkuXpQ@a8SVZjPP?viopalIc9IJEE%=|4>}2Sd`Aa=w93K3vBSkd|LSK8*Nm3zkL+(t>cMyonr|>cl4zzXDJg)pKp0FsBtgT>!7j=Nfr|n9C5nfZnF8e}cFfp%R!4S__0^^0-DM`7oKD%Iv?8$uYcLovU~n)n7yg2o0%}FH%uW$ck=H1{0@q#%C|d+>_h`~+G1ts%MeI2gm}q&#7B}Mya|!DGdsU<=Tybb^BJ&yCG7N2`T+;?|5$QEpSbD~6MN@H+dp=_;PSY}<sq|8Gcl+sCr<om|r^A}ZIVj_yO7muPI<k=_i?`5JxQ19LSb8UMTPzO-0h0quTb%T5VQ1lQiJjExrl8<%4ZoXk6W@?~(1F}{Gz=;eIf|BfGOF`9aEBcz6_x>1lcB?eN~-8Y5P*UTCg2Jf07!sZ*+L3qciCEN6=d)Dc#HHD2=|BtLIm?8A?^>Ub=eJx<|471I}#ckl>f&<d47(6U>HKtvdzYQgo=#sfH2{ZF@?$l6qm;tz|XQJgEJiIIhM?SW@&6_&<Y6|3uh$0JPam2Gw~S4GzJsD>q{xA++!s4zwBcjbVzKGje0HFhSBDlhmfW4OhZAY2|Dy;VHsZWca-{j-VR|)_u#+Q-d%CD%R*7)S_OIUkz*jcoU4(IHo(ftD!t}&Na^$HD>m$=-Y}5S8RhnCbbp6NbnrcnE;_G}$_c$6^mY#Y{cou6*l@KQvLR=8&-Ws24(`SO|A;n>V}Y&BV`BqCg-csL9>S3_icPtN{%8jMVbur+`b8le##sw{W5i(&MjC9veKwcgBGGnj5eAP9i6ZNWq2#>BGWXcMhlLSlVKfuFY${p}#Rm)&8x2)`{FjhESgh)FG>D_Qpuj*8%Cv?I8Xioa&LmV=z=m&#^B~Y0dP9cua3+(<xW)in4h=3Bp!$*Nf>Xh(B+PD7)(OQSrB9qRs6CNP9_8p%2uZ0FV!|=)N=luhHyB}*Y!gm~-Ds6a>I9-v2_fHnFv@zFFe)%6#!yPvhM-s-7(Sk|ogs6Wxkgu(k4-)Z-)#3;DfRV?v15yHHb-OR_g=$RojQxOqq}qU=i>Ak<zs%%u|@0fAOgYx59o1)P|~nf$djk{>nEKZj4LOM60%com(5j5C(Si&&N3Q4mco@`iI2s%EIU!~g>+#@A?Xz!k;C3hq?EvZlp`qag2gl;vK>;ruLN~lSE=O-FS``jxq@P&OMN!iw{cGRhpqdFgqlEIGmYzrf<VY1Y?WP<!-&IpIlle4MA<43|FW9!8y}`xF?K_$Qw@ReN0r}ZYU1y35eYkAkHllYVm*gtb51LEF0#O?2urXBn%XgEbHUHhM|LG77<(*J{NU$6SVp9xvYB8DgNZmDz9?slAk7!hEN^%+>Zh-<o+5u7Ih=Pld+%SeJ$7T`*$oe(uBe3#XVJ>UKUjRlfp%*uqdph(adn0l5*O691PLOv08$1;+(RThGPAc}VJCjRi9le=z1pn%-&~+;4!E^Etwng~9bc$`i2XdemhSglJ}Vy%KkeqbFj_9DMH{kCJ_PU=CfFdJ=w2A@et1JJv)N{O^OEZD^F~y?n;h`w;;4+V!whQ27MI2umolFu;(03wClL^l*I#=Q*16n~8#;||jrd%*>E@F@+Z}ZJ6k^kAu`)b=?yV;?bd&B$Iz4);)!pN(z3mh_<R~Epf<kdA7jFB5MRs*UBZZhSQi)3@5*lTlExNByD2=io^k*lM2-vzGgmCHI4(<^^aDj9Zhyx0cIDj1dMUNlrTDjq)vSp&W<by5F-Z>?dIhoxc&O{W#hRqos?`1M-#aJh=eL7fMea_A_&i1;yTbwOt^KR|1IcCL2z1y3#=_CUK`Jo=}pYdFJgWjsw350X>7!e`4C*9{OMyF9SF=~P(hGv+k-@{^*g0vf?KzKLyNu6xh%WGQBdA;@Yr|CS2q%=y3q$ivc2x9{WU6zQbWSHqaP5^T-02m%9lZiwkc{B{OEDrv}fk_m~k0j(kIUZCo83YX_$QV!n00v+%KtKQmZNwXqm!~G_=p+%Ox7X^BfoBtd)j}Y1G~VRC+866~XyCLR5vA-JEOA?o5UmZVLgwO|p2s(z1&fj)>yJL15W)>O;bVPjX6H(Rpy=fh3Y}My(EFMz<AI{CPnIAEiAz#&bCSGMHyDIkam^zEm;RbaqF)vq-1Dm$(eqoL5qz<@oQI1$!S)B>r?mroQss8?FXOV)3Ei6&jzg6^4i`3NwibvTT!><r&f%3K_!u=P)IN(Wy^=~QYfCO`B9$zncpoZP!ek9#@QA(<%x>hI8>|Sqn96-?-i`Y@Loka3DA`J4yz09?FG4G!E+_;v2RVlzcp+TI*@DQ|QfO8JfeauI3tOINbTaQemTDQutTx6YaTP_WVYU7K3X5TDry>DPX{aw}?X<+A+apPUA_RD=ITupWF>3(9>M%jjuBmwXCecd8%GJYl7myB5B;!y-NU9w`3eM~2fA<Rq0hhOnZKe5Cqzqf{1<_gU;T07YxyxwVYpxw^xhlvYzuyz#oDi)xSlYmg=fm8tb8X;5An*N@WlSA_5aAG)U8GeoZ-IfA_+fO=YL6=?k5RA?ryo^)rTt`vh^o+h)u#Q(v*C(#b^UO;`-OcL6>QJAfQB-TX_}0xGt}48<nWs5sM|VU+Dc9{-We-9Qyc8dJDil|^Cm&Rx5WZ>i2H1v=!%_orG`=`lryM@{M7Z8T+jt`nWsbFwY`nlKzb(XE0-oJ4%G~V+=Xub3`X%f&pn?9l~Pr#dId5Q?OF3C%cr4+I;IXt=YN9p3$S*@E-WIR94=6mP#pp7UJ!cSE-`>!ZdU+~%$A;6v<;ZHF8~P69wxa9MiKFC72mM_Q^c&j9<n?ng6MH3fbv0xH93qbQPf46pP(2}*1Oxho;E{rth~!CLA|0|D~V3adIlUFeQD(GK@J3lZzqc-t#mfNf?}w5S?CBdb3gcZfiC&^CO-3N4*ZUU0YL_>KhtG3S(Il`>=;)5M+sOS**6mIA>!?k27Rt4MRjM?MiCSem);B6m)l8q5-fz5ApQ78`|SV7(Q<MCj;B?r9gZrV7vgM#nyI!{HEW~RmIn$y#2Iof;2b&nH=%$p<0f-xA<rm?4}2;A(gcx$x|_BX#56HSInx>wky4`y2WnCFZxIu1f4itaKUAW{%JD^sk6fBIFRHL=nU0QWMf`eTwS9AgQ$0$ZHCq0FdIrI^6Py!t0V^Vg3Lv*sn_e0V`OAHSgt;A?VzG_W5!|Hs=D{}QhI5q0-ToS>F&S>Tv}=M!aF*H(wh*ZSG4I$Oli<*s88WE8^>SrCgl~WPUNoKr_fc$l5*+IKyvnFqqr_+gN>XBy_`(vgQ)3H^kH+8<pa!dfAxWaFCHgeI0WvaA^-KVwe;;zX)u=a1Naa0rVL*;BPMBP*pVN>0FL*PE6{Q8Xrzh$IT&)le>!qghq7V-;HGo;PS|AVTgbwe}{L=}rZhi7#=6JZmwrm=6i~rPrS7Ar8>AiXD1(UPafi8H82?a!50PWkszL#p6U6^OOR(XcxSF58foV?aJQ_Y;pH`N>&zroH=ps%E>w6rN1L}kluZELL02%9kROmI@Q{C{WWcgmyl9qV~~-%fDQduxOEjJ~nL&>IHwXO8%4Nd$}u%I^r12J$_w>w>%r<`Nh^Uo_wf13y`q-QnPLrLMLz-Oy?gC@b)RfB5*T{M5)ru?XCq;Iwuv0dkX_6~|YFv*OZir$Ur@uD+?{4nI8=%f!s1oS(Sv!FC4_@Q5=EFp2gR8C+^Y47M-mm~I%{WbX#Y+|-Vd{D7DmK5!GI2-duvZth19Z9Gl$lNa}zR+TQ1m)#-=DHpM9M?&s(M!Xx&+JY>mFmaOQX}AvPZie{~z)|f2>G*|5p+Fj)rcW^@SWa+}xq}e{sp3%w>7s~X`FM4$akrKX7YQb~t1Ik@O+|7}A#quf6`!z%oM$DgHi{&3O4+KHp27G$c!}aUwm*2T?o<zo_LYnf&OKvoo2bG725bnHAE%mwH~g$uFQZtA08aP?{Xs{cCC3Z>&-a3z1y<sDZj;-%Gj`U8med%uE485CRJkxLEuc``p|ku`-xthOypF6bQJj|S0+z5^c(_*D$ZBPTJ@y^zxL6$~>&_k)kD^w-p&J>PGPZ*=l!)<~b{d*x5|)C}5Ozq<sa>V%pm@z9T9wS*eHLVLkqb7o)n#AuGSdh({kSmUB*|{!)bG|38!gB0sQ4ckMDsKNPo7dse|{`5|GFc}*O5#%fAhmgVThWYt&BdFydrG=2%9JW25Jf0*TBD&YaHMs0bM96A$4~4u*UriG-<bl)*oo*;OyHNUNCTYd~W5}-vV>X)8d=(cE)w&ExIaBzok?pMrctqtAb>86e=52mgCit-NCSeG1@~JOkxvn@z*N3tLRM0H8y+)`E4bN*#Ch$5`_PO<;a0JE+tv6SEt@i7>kIz&{~PK5a1uZG2k;`z%*Y6+D&RHuwtsk1Plm5YeI!)@*WsrebY;5ypKO%leR6zcM|T0g8Zuh0yx|Q3fH>z4K~Nn$flsY>;Y>7ZCZd-Pt}1WQ(zwDvzV8B0HDSiqcJ_GeHBu0UXt2z)Qa(NvA33_Rfxuo&Q*;TMtb5KF7$#=q~Ta5i!g=TE&R+^Y$vrhFq}2`aAn3NuslIrB^zJsMX>rw{xS%~P5Efz4%U)<&o4np3=lXG>2L9*uJFpG()+_g2yx8-;oECz`qQ|MQX&nP8Pm!K{0O#snY5}S7>Wdgb5B1nH&F5NINK2Vi6lhPL3-Twk&(=fkFYg8;8n;%kJa0rcpq+Une%7pz^O~fDw-;OD_rqVtihas2Pt|hs|_HD%$b0B1h^RDWWXC!F>(T@<VyA9Uh5)UY9S+7dfSRpMm$UOzRlxB07N7opLE~gFN@>OjE^TeZx(dN<s|nBgsw_-J1ExIVFXwUafevW#-GK`By@xZHr$C+1XQ{cJ%vNGGX@LF)$~_x0(i6pSP0pX-8IQvx#i2U1c3(6sxY*!;WWWfdS@^=n1~uW>h#e=A}znbZ%Z&T<TdOMX7h}_?Lw^>x^L8JOMu#guxw94<NYMO&{GW!|6ddCP~v1S_NVXAKyfbtNH&nDF!WAb9UZqK%d%(w#2!L1mB%l-YrAiFL^xnVXt|4?My(7Zl4=}*uoyNqG(j74qnpn+qJ^U1|D^Osz-It_m!%?}L>8@JEcWQEpjZ`U7Gj6fszwQb+GwgJAitmx<d?yZnfQ<C*E0VA5qPs!ZI@BRL3*;z7$=TW4yk>UtzANnVAq5XZAV$iPk6dD*zs#rKu5t@4#x~BZA}sBDZB*Bxpi_;a8|RF84ER<k?g5w#P%yw11kkChEWN<lrb;iFWkuaKrQ61T;MPf6!@~v?hU_UiW*AihR(G&I2KyVqgWgr>laUaujzn`3nm3Bi+ntqrsFHXaFdHf(wLm~G8Iz%59Pd@Hnf@uV+2Y2ZzOjs=Qa`bGMNe;s<dnH7A<NSK)>pH$HH34v^D%M*U;ki+M>!(d|<V`Aa_q<M3`E#7JcC8iGyB#wuT{*MtyvC88@+4e4hV=3Ng@c;YBYHPnALR2XGVc_)i46%8O7N2JY6+Sok{j?8EZWD`&2(I2yKqdK&ahqR#{p>+K5F`(p}@tv9==Z!KW-Lu%ohoKRxJg{Oa$=-sU6^jnZ(XzkE{in=mIo3A_qg9Rw_d;@l0=dR>f0xndnMb33L$A`y00ft4{j)wT3)w?O^O&VrH5H@P*hS`0Vhm2)Z5HqJ&+vY@KW6$;w8Td&y>pFVDmv&t;Dll@-F3iW!ugCuq1#V@ovRPHugk9p4q?{pMD*hd}0BMPFov+R>5lmaj+2@sN0|i5Cr>#j-F;OiUfV`6|p7oE!xzVuOBNd;*n$JpLC47*X_tq^WSIr(6T}kR{BWvh2$<Riy3}3qa)>09C2AIh1)gHyMUob^abEp!`6Iv&DgIcj^v>78`e%}&?m?a#V$IkdqMXmS-WSIks<75K=-vAE<0EY)UQh(=wMvBkJ{6URORm(29i08^)^!z_Y5dYcB=z!RO-wS1IGe|39^s-y0)Lz_0xI*6(9lgfWU`;IAlh`hi-C_TCA?Nv<v>FsUC&^&b_=j{S)b^WKf3>?~P*1zWqVbAo2tbv<8CTAV*N#A}0n_;;82Dv4uqAJ+(4}2Sge2tlEX0X}EuObcAy0J6u26X?ZO4Qiwm^L1o>_00zT^oW$xTjiG0^~99GoFJSM}-79sz<;Hg6w!9gogX*acs#0qNzq8rM`y#uLEA^V;O3!wm0^FlmoXL7{{1mQ2{>?Q;z<<>xSW=K#evUOHC_cr{~09f;v@nelOV%EgugaMjr&#JOCcvpw5^^mXL@#gGO|Q+q(*s~iX6!{6bjl_<{gnorJ~eMhxU<e+Dok4BzRHtSHt0suCal+0ceK~X0nlgYuVpe+oEa?T#{%Z6<_WZ)Wj^tp9<lnH|hN9O8#Jd24c%)QDd!pr0u$_@jOJSA(%Tivooc`}f0LwU$AQc()B4`ta<BXCn!Pww17b-!&H;o#~x{dm*}aZCfthDYK$_?WU=Z-buo%`FfgJ|O_;^XPqetni{Hui3>hJ!yJ;y1RMs)TEp+<4uE{GF6DGKN~zye~H&Ikt31PAhO(u_|-UPLQ0DQ#SaGlu%}1@TmvX06AJMd^olBUrdbt;HRj5o;kREW%ZxNCD$OeOyyb$Qp=D!AoD)-}66tr!-wwHx7aLQO-}yW&Mmexe?UkVLZ~j3M&?d_s-ojKNE=>Ly*_a-1Fk9Mc7LOD)+8YoQO)a8^6=?kwbut7*Ux%E9cMG^GeID<ak7SOrv%$O!91)*bS4XSnH01o6xk=u3;2L@s(1*;nbU2cA6Q*oW%%r`WDxNy_9ef&Np%U##wpyhf8Y)ALv}FqmB`ako6Q__}m`UA=$B3cu%sq5QTEGzF!riuz$w${-6n;k&K`(%K1J8&`{ozYy8E~DU&8QuU^G+Ku7U?`B+Bwusc8Kk3qJ_uh(VH7)RsV<EVKe#i{ot;9)74YlIWClw@c~pfd2o=esm>1UuPvhX!P`f746|fQUhU9l57JlX@!$Tbzpw4WG~_CiInw|NT^T!ud${OF3D^M35gwOj7JA+JrZz?aJT$7ru)KMamZ#u)Y{Go4oV-nM+6mZ@+XPEfip3~d7JTVA7s@Y3vFxi2;cc}Hcn;O8Xmz%(<Y5Aw<Wy`Y986z4H2ZkyRw~-@hi<<ICFpljPhb>Xw@eXrbSA_>YMvsU9E`0oB0tF{&z@DKLd|Qx&L*tSM<^S$n%DK!!wR%0s9-^A%n#zM%8$^{R3hJI3n(nw+g3v6b*4lM&t>DW)pR~e-Z8Y$Yh&C1_Ni1h&^q+R+d@X!O@ssvB3NaG%PKgp`QHuDI~(eWLcaVI4+aA7i>-Rmcj@^UZC{Opaeu0uxTtOLB{7jOQb#wV9G^m5Yz<|Cl^N_2d<;AK7)rFhO`YNw7(VS9y=AsvxJ{lfUS2>DF!F2hq?bhG0j?5?tz&;d?izh^$>#AZ`;eW<a6NF)Ko)k_3O~m#wcZE8eI_H*EdERq)BUkz%CeUC*Ko%x^5wZdM4!ulOb8uMr9Nl}3_+K6E;S`J0+D?ost0AooNfitTP9y}MQ86-dVJAv9i+yuVB56V$iPgp<GQ6u_ZS;;G>bus<D_uWN#UaZoT2*`iOuAvjP7MK-<Qk74@0c=*d!FX?nYvz^N_pn!}ZmNRI7sodG#%>jaO#*{;p(?w~Al+U7es57mZEGSRqSZpFflp;yQ(i>BL(I4wgDo7*;*iV|%t8kUX?2j@jm~-s<HHulBW;z#33apO7_}rpr>3F{F^rJ$Ms1E`bhmx=T{(l8f~4B|L4rwZ%Q+nW6@WPHwE;3*r`nGc5}yN?uf0;I2)KUL*H?op80a5gm+k3STlp#*kt^fF<p}#;Ni?fyEVAF6{gyOGMDO979v18Bx_d8B~>_!%YWa&?NZL@f%+QjUrDbXE0V_h!S+6C;@%A28B}Ep*wE>A~a=aDlTa;K|+;Lfs!B`-IKxI@Bk3$85Ti4BR8vm3>4jvF^4_8b0xJwNg+YGu`DfX^g|17E_ZuH#Frt=w@^14LG_uiR1C{TJvA0?$o6I^lp>K-d1n);4O-OBCD}vewHr|FjB|o9LEKM~qzN|<zJ!|LlMj&O`}oHfkbvVsl_L1?=!;qh2iphHz^P&`UNUx6u^3uE3UdX9h4ScaXE`V@M8XgkGbi9Z8&?oMcqK{_nP6wovX`GBsupa&RK>%A*bO?suoUdJ!(aMdNb?EeZd6~C`jqVdqeM{?Ei)1kRBzal;d?}9lL%H6)}E3r?9+Q-FsBbt@z2LZ=V%^toaR!88A&H?b{F6~w*dwV$B`x;Euo+tfrQU3N&Uq8A5_!_oQFQeXcHljSCI!{U7}+&dN&RM;`M%2aEN4Q@g2rU=ZTbI%%^n3y~sWBbQvqEoj^YMDkByZ0s;vSw~Q;!W2=vl)bB@q+L8JAIJpVUwolof5e|`;G{Dek+w^j&7Sg+HAsD6JrEUGL&l0Pfw-JSO+dWDLVH?@w#=R`4*SyRY3>4+%hcNM6s$9>-N#a*En04dWZJ;zkKa(il83yii+Z&SnYZKc0^;F}iXwgn$o;sYJy<;h>FJgMY@-I`=h5J6yG<ER4SYq&y8f?p{I0a?%*ul}hRn;Zzdz})+6bYbq>~g=4_(un>WlC~l^Lnxb!jl0=26Y85LS|08WPm-PECI$<z?i$Zni|y`kHsxK9rrmD*1=h7dfS+I)c0|xqW4`RI@_I>-9C94h;*Nhkr{#r)K9c7!LA|2Dre?5`88+&PeBh82ks}-jedkvC}l06GgfVo9)deB<hIScEs<~cPqr!^?gZF*Nwsf4QXEb^Q~L14ySQ}a+-SkFIuEr&`=&MQ5|WM{;pjR%W*yH4a!vg}E>5$SObIRiuKgBAo!TQTN}U%ZP<y>i`~Wa=se~cjA^kBBh9q#jy*Wf^AOwekwD+NhM)o<gTFYQ^lXSCuIqCe=Lm5OWn^IWCI3m09$nLo|$cJ2YGkIC(V5e~a|4hmdGWO2&KQ`dG^eFeEg!T!I5SRV01S~M^dZfh<sz|-bcL;{*GGMh)9GwN+WsMU%JOd~=U?A=o(^-g#q)fUy3$#N<6;y(Qnm*JY*@*LJ5NL4@nqTUI=5F^#KC5`%QBdcWoV%{ytnFt(uVq2{%8}YE`&go8>wRjzc9WFz6qRDuR9#FW!wfO<xnEYPL8_8ide2z6{9p{33lgGfZj5ZDcxVG8ZaKiFq!Btrw3#6a0pA7c>9{<`t(Aj1n8ZBu>{DcI3RO}pi1N2$HxF2%xpH_1`FU>@N<=IlIuwU~By$47&N1yuof|G#3u@*CK?Df#5U=gm?39aUbhYTst{f*vd0dQ$`>JY|uRb$cE>q`#9x!6+7DJU5q@m2qH1Fq6%*I}ZJl&gQ^NC?;5E{cCHO=1W+PK*{rQrbbW;plVQ*^h3BGs2}LN&AEXrs(o*uqoc=m%89_HprE^Nw!xj38>eWmR$Sn_;qTs7PO+y5TsWlf{X5u?$_yqogn+Ye@)-0!f<>0gA4#@AFb%3T?cC*9z6^L4<Wxq;N6KK7UF@mQnq*ljQ2p-eRNb4Vx-mq3IbP#vf}d&290&j&l}&QW|o3t#v>3DnMDe69YVB8=|Xi)ohVSg(l90<eUSP=K}VSKro}XJJBWK5z_45^~Aq5m43)(YkfNr?z()Xp}E&i{uJovl#9(2?+EfCgXM18?`^uYmvPD*v>8z<4MKP1Ddy|KuBm7UVIJ{!RoO+EkbX82&$u}x0Lm7s%4ViOf(GwrCk>6Ep}G`xg3N3j@2Th&vXaaRPShg)tDa<9w*$0qQ!|Z1^Hsn_^3{g3%Z!vjwSja)FyKl24+MUab&N!_6llwOi!n)V#&0976b@4f*&f51e;@1*RtlpCFg=H2nZ!%i&naT)|5*MJNktcSXzlWX#Q$HldKH3Bs57N%6+8zUoLR(l!t+wfum)-90*Fp9Go(>v^R#*=wso`BsUdc-<}T34jgg7FG0_xblyf9A%!>B=YEfy?G%}(wUHGF<h<#74Y$7q^6XybqlrYK}bHQvCzXN7y>}eEjWV%S5GuBha^%cn;4P_*zTcZM<gPZSTGlEe&|CNa-%M(2)7968~gh+SsP}Ca6Iv!N1?hv3wKidoJN1RB9@l8;&QItwg{}fJ(_K;2e0Qk*%F2kPfqmfBi@tg}bHU<X~jqNFtH7lkvY=)l;D)~yxz}E%#9bz5Od&&L}2g0|h1g(r2xJCKgsJ$Gii#RSPv0CMLGmI4@1`CuJ%##eq|My>r@=Q!ZEKGm><+PQ8u!gAvnllJ-X?}HQq}KxSNBjJOtXe>-Sb={S?*U{O5a)1u?U1dZOSF2M*_22b%`!4f0$iM>g4F0mw8x}bgY<ka!J0#5&Ry)ib%tf>KW?s41C>Lxo3k*-X#Q5V$ebSUXS);=P^j9TDKICyQ0oh7mL|HiXL<lL&79*Aw%8;&+ToCtMs?sk;ij_mSDIZJrZd3@WxIRsHzv3M0T9UUYr~8=S$`ZiXng9&&NB@n0F@kMTo){68@n3f#OL^1@2R?mc==Tj_JIKYz*4{nckB(kjo}PHwT=%3FK1=zW^sM$Fv?{xS+<}|ogpS7`?W&&sxv`tFQPZD#O{1ifpmDE0kv#OAdio}B_$YqDV6OZp&^KP{H)D}jPIt&$0WgzgSA7`K|10!e_c|4ZyZmDVcxVlddVjW$Y~pB5LDQs6hfC#t!jRV0$!^Ai5B$<aC!l>H&hZ=18_O&wLJ}2M-|2TNsH<KNJwdRR_?14QMKC%k-h_up@Lb(3PWOvV8S+Y(K*5jY&?<?#6sgb%dRdq&Ok!B7ZiDtoyFRJ0yRv<;y2!{xw@1__RKy*MD?Ke&S<IFzBerU0=JZgx-Ud5VzO9MWgH93^?ou_Ts`)0yZeG9U=HW%HsFfjxLux*8FlgV_GH7i_OSZvshB+rSs5p7ZG`Pf3$_5+?gMb@d8PpY_+o0+Z&;8B0G(#L4jH&<x{J^gkxN(_q$($iObuc5YzSDqV#zsAX?UKcA|w>n@wUo7oWcK0(b$7fsX-@yKGGK<LuJGqlsnu5^t|4<&<pmIotqDt;?vT><>8PQWD3>0E{QQ;%{Kfgz)LV*2|r_$gB-3I@lW3#6uya9+>`~T?&kgm#AowpF9zP8KH%MN!T%vF<@MqqI!#>FUI$=BsrF8`^#437kyg<VuSEQ6^x>YFdLED9c!+ged-t81Cm|hj(j<Oz*zs+I*kJ<lsFq)968532`~i%lT+R2C$IycTNH#kCJ2fdiBb^@cb#2BdFC-(&iWI<{2z(c3>Br*ivM*diF7Jm``_*9qDc=-|gKjVq^E~+->NeT6wYAILTRx$<W4*0E07x<-a4jikfu~TpcFj=eQo}Go?6P3b8;l`-cZ@njy7UZi?fK0&gcm4$5Z+OY5^5S!BnasbH3Wy8@lWO09*CCw=HD`g#|%%cS;~7ev&Jj)KuH_2i5llNroNRh6S9pZ5{xzAonJ9~TKnj&OpxF29>&I9aS>t%37L}u*Qg<SijiT8V>G8Sj(RxY*<bMM_)64KjncNtcz-)`e36_gj?Fl9cJzpgwa<;*i1rhe9!JjN8j7e$I(ild<Kz{AI6>@@IF0lmga#)stahvv@fYTEEfd{zy&$T&)FUu576NafSm3L{WG^`O002q6X$r_KU}U`*0hZg!--Y|)uwwzZ(p^byabm>&Rp}JCbTfh<1x}FL`PWHR*h{<k0axxkrmA`)dY2h4CniK%H+@y1*3dcMKUhAd2cMD3aUkr%Rxoun3@gSB@*@pfg0qy$8s6=WD;nxZv|bYEje1cgfbqT3Zm=Ay<?WHHUbrI)3KpAy=%`lp`PoL$X3NvL-A$0M;g2EHok7Zx5ih;tsw}tZW0b?SH_9%Z29i;9zPL}bZ-HRI2CKqG)ulGc2W7m?3QUQ%(J}b{JO$NFypgP8#ZgBanm<P8LyJgj{;L!FFKT7%En=-v$|d!-kS0uK+}0+8kwBG87Vjy8Tw_`uVv`K1fseGk#gRBi=U`NR5^T36jF%V&j(MtJ3wA@I4iRL{*UE#`Rl5g>1DTPrJrvW6Nue1M7T;mK)wPMR;ML14%M53*`FcTGp2<4Y04g<86Cjya*JlH$9X7=MgQ@;hf#OEQ?96HM9~dbo(<o@H4lRM|*>rZ*m-<t2`v|(Rr#i;A)@t8Ww4xg&vj<wnEO<{DS{(QKF~S02vC!7m-R>TTvS2#lViW&=A`lMW4qHgwcCrNa5;9?}^#LL^z3(0#w~fJ&!#aO9>p7q^eO8UpGUFQ;=c^6%LUbrM#yR-?g9*i<@6R{Vi^ztUuRAoWwu?$LGm9Qzsp|`gS!O%SiV%sBO!hf<h_<J}oTCk8R5Y0BogSw8!C*w>Ir!O!%Kw0sz3^Obf+=B6hsnQr)@G|Y)QR3+UDpf-g*~{C=|(}}4qFo*&45vma8%dsFb)B2Y%hdlw+o$2m1{2Z_j9TL29j2hpv4mq;F#wh);{Sv_G`gFDk8FtD9!RZ?o24`WZc5<?0w81sH<?nJEze^s{)kXQrA)B0-M#|%XWn^<#uQZmNBZoY=j~Oo&#<{rPSLmC!R&eU8PRo4rI2`sVWSu+1>+MqxxX$3Ks#S`Nj<kAW?XllGBnZJB@nrkwhJyNRZqlQ53Zi$smPLeGYms-N293CzLfto`l&rpC#hs9S$!Dn#SEAQK8}D0V8Ao;Vg{;vHI23&CMR2shCbE6eqR{68#YZEXPKX3flHCA_RR<RqU^1`h`Y~WQXhKRe#9CbG&Nr40Jj|eP2#PL0mFhffjP4Bn14r20UjA&0$#UnSwq{XSIJTV<vQ&&MI#)=eql8^_>v*jZK+i+d0U=NO_8GyiOR<(MTY@9U*=xfXgL(A7E5E7QWFo43M&z0^oQnK66Iz948}PX1kS~ca2<u4w0$bL|HNjV;Tvv(TsPYdT)pJCt>g|?JYX1T{W7;pbhrcju{Ywx%VydVY7f~kYAL~7+e^RC}x6ZN#eaSJH(lwJ+z{?5Hr&2JC~w#N=(B*nq@{AZSgJ=6#i2dLn|8fsT~a~^?CGadYS#gIDA0Eh{Q~@J!B=&_an@%N`qN}3P~PVLa2Z^IMl!1MUZCe2T{0f9CY{l+z=s{=F%cj^>q13igI+5jz&u^<^#mS$H}4Bo;}hV$`v{A?ez!X45L*l<?ktibxlZtH<iX;sDpV|yQkI|J1GUr52oXLhr=sra)&O@)1eGDda}9nmTUME;U?m<cR+X$!i!2|@#xB~A^B#xDZ|n+Wz*o4$&FSPQ<3O4$`}<XRVNw0m9}dE8Vmz+CNC8O(SkE+ckW9ifeea<)=zZ`Ube#A03>kOP*Tle?F?xM-Xl_9l2337(J5wLO9(r9C5RK;{W49VND1d%8*;`S1Hw85Lm0U*0A>}e9~_QUtSVo`n=YbuuqAOI!WVYW<0xzVUn3At4&RibP0M;h(2X06;Do}uC<g-V1W#B3@QKZVMguq<G8c}iDEZ=x7#1R5*qv{3EV0Ha;Qe+`6yXE@Tr60_@*gx23VJ$l<mI)7pp|-xS6)q>g~H+)I{q2J`o?-^l0npSC+VT)jCtI3vz<@yVJw?+2$&#)u0IaZrXlXDZ--H5g)~F5JdjR5MV)yIy;Dd;xq41f&SnA=B)M#<v}%`-T5jWj?PnNh6z&=rV>_?}`0I;s`o&n8F9%(+J2^d-FmbAJ9v*{JPP^mGgxNR?W;2zViyoW{7k-MWCFx~lLot+e;CCFuzh*82=FAUZ{T{NUFD`aRqbDVKz&^5SMCH(!NTi-|p^E^hYa_5!_5NA{Bt3k<)IhmSomaIQx*@XKL5ESh&7^DU^fbYY;gt!5bv|Gqhqgb_t~Q*}6AuVF&Y-G>J&ym3xGR!JU~g1|u6Hwi543Cz#H;g=U&Z*Ei~`G`H!mi0@*cqSzuvXu;AedH=t`so7lA5_w{E5{h&lyIBO|7*>&dV);=x3uRv0M5Go8}qn)}q-{v_z~u!;m)HGR=wPFRyXL-pK*Z&Dp$T@-EgAIzVm-SUxfS@W!3Y9>OQFU<JbnM-^Pmtt9l5~d2lU7UNDxD6{5!aWa8hw~u4t{v497rA7kZcg-`8qA&tXKIW_3w|ByAY<`0FA<N`@fZ)b=H!&2O;RU-))zW>Piu~~e1Y%6Q`&Zz0AE3PF3ZOYjT4;1j>saz6oe84ptT!81W--rJXu@t>FX2~6&s$ISho8dvQ-vG*JiIeH(Hw4h<GcE+nbw;eYN%o%<u_tBOjZLQyw&Cx9x?6ntz}8gkbAq2ajE6J?GLJo&Q7d5O8;jP={@{tA9AxK;IEMN{_fbHDGDom@+7uYoj-bqyo~gjdr`aF-UGe1s}5swL<U#zPUBkX7;frGb{u_#C4b%Q3=LIo2e{WAo(ECKN<<p(j|LxR%PMI+D__*kJ|tpjvp-q)?fyB1Y3$&0%?J_g^ENk98M0&7U1O%M+DKmtM-X~ID<B9;I|WeS(f?2ILcgf=DOl?2z9QDdWX`8%9ge{J~D)Q>1~@*4aa_|vwncccJK{&rz&Kiz5D2Rpv3U5`yCA*!iz*T+u7NokPUsgAk7Fwpy9G8<np?Cd97gx$1*l%A?pKRs-PNQlajA?{^cDq)*hS|4Ub5O?8*JEvEv?>d`Kv6ujILUG%w6`__}_l1g8&IvF9ANq9OADz!aMHcZBDEpT(f_WCBqbR`(;kDw_)yj#hfD=7*<KKa;&W#tVnC3wuVlmD=c;DR=q8tAj)Lp8NF>Z$KE1k^~5;jpfnj247IK6iR`LyRW3Y{VYKI!UodP5a+w>ioVZN&c}j{JC?loL5Gc1+UAz8|MGSFUg4Sy5TT*vPL$7nEo-QP9pW=)dqm&M52=@|v){Y2JBxpv47A$7Y=ADBUmh%AB>bm+XC-L$WFVkd3A08&LlYjZHQYzR(Y$6mj|$88(!{?70}~%lsNIB_SCqR@temkSv?0?GRm@nnL&712tUG#e3E0&mG#<I)M7p@MY}t|B3k{j^!?Kjs^WCuw?bj42^NKaGahCHySm6;s`Tv&$lxsp!($z#7+;fU#m*zS)EG0;&OnB#9vemZ}GUc|1S5+9>g=fe)43s;faB8&8#I3Jri4r-WS@H?ydGBUAX1S($cc`L&Wjsf3$B2!QM+XVWuvj0NnkqJhAn6xAZfQ(YKlF#WRD{@gi+`^Zumm@>{dEun+ziJ2sHzuIyBIk!e;&<-FIvK7O+{C399bU503dUHgw3iy1y~QQ%$ka=6`Bb2EbB|ZBKtHb^x_K)Fi|++!NS3d2eQEd>jTUJURjP$k9_S;WAK0@rNTxtZhx@hHip8Ye@Au+fZSP%BGlp??DcXL%h7s>p~V-9vm{b*i#Yg4TzLX~<a9$aVEA*H7r6R0V}Y8_lCP$D^Z2gi1Wy;6RXMV3Wp!wp#*+UAkYxu@X3o-U3NzZ4tf$_g#m+h(%1m)@+#+f<OK$3Jt+SMbp3y~g(sEV#LjlDy*^y)p9^VcWFKcVGMLi9H)T6J~ip{<AT#b;Gya4o>A7)$^IjFA?k*!;;!9Bea4Ca5I_K~>B{uasuAZmk{$RCfoWS*ihDSaX*;}IM|nWaM>iZ`@zD69phO!~qab0STBb5Yhat(jPb7fOUOAnxM}sa>>pEggEB6T;+olx%szlw!faZ9_~jD&7cCAUk3K&zZ1N(;o{1($!7mT(aG3e>p{`%%i92sm7BI$+iZnrvoE&pc3H*%D%%enM@9BZQXhXQ}co-1Zu0k+ox}oLp>QEG(C`kQ*>(US(V>V81sxsw`s!X{$Xb`SX=f7xCJ!6;YZFeD1_@!H0O-*lssPkY(fAU0T2dKv)-uQ0Rx!{C%}CF%f{E}mP~dg!JjZmk_A>T8ms6Ln#He{(}vTL=SG~hZOY>sB1s<+sHeM|8E|3~1KEt=9rkqj{gOz>GG6+o!clCV+lRo;)Vo7XQM@PRN0P)f@QH4f>-p@0avZ|^fI)|~>a?dwa=Py&?KLkay&U+)FD`|4$l1E^+__>i4F#im^C+|9iIw(qpU#9gS7>cq2DdE~TRU<IezUhOo7}$IYVNGUtz}Te1s5M;5(o5JtTYNKh8uzq8tU7iZim4BVKTpY@sn#r;aC^cL6PsDg(18XCT>}0Ds^xU8{36L%OG;^nS$xFFYpJ5ZjJ3>>L}6}VVMg1B#*6kAAx$W4RGHAnhgAGq^$%^J@eBy2LXR@sqF{COt>V6wJ5q%0LGan7XXwNA;*p+J=>XM6bxz6`x*Y#rqCf-aCP>GFp}i@kVdRmUqnPA!5Q*?xcAZ~($rUL0}C?J`co{VM&j(vjARX0M-0UULNYZgLOQimI;+80POazX=WC5f6ekjjsFoOMiL}aoF=j^i>*9jXGjSC?A-I*}M+kTStk-wlq7?Pm7bS}*uB$P=<cLz3289QPp0z-&!)6{kXTI)dp*}ov0}MjNBk9JdFq>LD(lH1KrBn243j-fYBZCqpe;NZFlaGAG6O=M8?Emo@f6TMZ%1OS7!jTW*2wicRtJyFP8L9xpWPkchuUn5Br6I!sVpHW(FF#GXWIze+Q#K?Wpp*d&={vIHr^rLGn!JWW<FhSy=`q}?-wa9P_W~?z#c@sJ=MTo@!>O3Y=}<VMOv93xU|q)}nYQAxrB(v@4;DEg3KVt5&ufGZ%jY2vZpgz{uOIS@HRvrp)Zybpu888NcsR{~3fS%o4ZgJ4e^LGXKKxFhc@ahe@YCyVvu3p$qM2g3&xWU<YEQC!NGd8KoZm{Y5}9^w8icHmfPkv%^F92ST8G=;22S7uk2dwJ+F5g;t|)RtY=R*&;AD|QK_y&^#0e&s^tVO>kqU;@aFM&q>A_+-2DLGpk?<ZT`R|^=`aT{Iqq$l8@ZC>+%!;7gCr-#yp?;1WB{LZt>3%7`Oby}jb`=_O#iSinInGmc`c<xyo!Od7m-C&G-HK5>0KCFe-COb#uQvhHIrMd`WARRwk{k`eVwfO~Y(bV&O8Q7k2tVXKi8BHg#i>Tg>?RR(!SiZVndqMjfM;GrH9_iGVYkipp?M6RX^gWJ{B?U-Q1H@|Mmt)o6-g&}Hq;=KNTrbPALRfZidRhy49x~)3ci0p8iCuL{|JrUfQh@u`0eW&0M{)5sck0gO>qYq$}{$vJ)3_+-PYsjT3K|0ASoxx?WkewJN*WUK`K)p>rv3fLdD8+Q-+fd5UiON*Xvh4Wwi=lx6!{N_vqh|%B`m943Yj?)2(Pig?tPSy*P|EO;?NUhQh}d?~x3a3!<?N*W!2}2nnbl+xcm_j#_XsSFY!oJs8;Ql#_c<09!sxm}W#V87~GGQ%S=qqR`jS@VJ2}lV<2j@d0$?DQo}c0-6*8{<_6KaJRX<-i-saCh@gZvw@^jbx<@6drbSN_J8;o`c^C3ki^xZN+Oj!O6@kl*mOR#ZCM-tW#gHn_eWgP>+NwT2~>VsvddK-w0CJCrfn+JMFMLgKmU9lZk?GltUpBLp|Y%GP|Z&H=mh;y!=@(uk~NV_@+BkBE7D803;&tGF7ENnk<ON|N7X`6{3GFQ-h*e2VdQgybIP!gJ?_3(W5!d*lji_}`$|K9vK^C0IZ>}}P$Ez8ymM0n%~D`Bx#rPy&-oZPI(lA09!mH4s|=JYf)9W%*vpg_SijcswyA%Dy7Q+`K-3gffbO)S)7*a4xZ%c=D_LVys8W(nqTc4ZKae?3_$*h-WB7L7XB|$>i75*5PmcqPqSrr!%`0tpSV9eCPz$C3%cArt1Z+Wu>`wl0aCa*z=yMp?PucG<@%^Zop{bb~J}4@aFs#UGsCi|`EwID@e}?bZ@*U4dOM5e&9;wm$5kPgpl1c^wOWN&wVHIG~!RbSn{RRV?sdwQ?WC#~!2?I)czMg1wjk$c>42QBxHq}@77pYO)w8Zu!K0j5FIF)jqu<R1|Slw0a0RhXp;nu0m;6oNCtBc++s?Thd5}4#_O}USQItLsunro?y$Z;U7aYCj}9QAT;I)J^Y%L3pGj=S@KgB(Y!yAo(eiXbHcQAJ?m6yh-#)R5VHDkj~YYs0zhIxP-ZunaoFkj9WOCS)*J*yn2OE#^DmH?<zZeSE3l>b@RY^h)2Kf;V7POct|1+Z6vq{yPfOR9Y{x7A$iilZ1GdKZe^0y%P0D@D~vE<PvQeVCa7cs3|35xhL@rF2~io9i73W)@|CrxIx`F2zHan^p`<1A&9t|b*U~K2dpd-a`jAN`v*5gR{o!yUBqpzu2QNR&qR$D`g`mz8q5Soc0F8!3DDdg$q1wViLmelb{!VhGwCn126Wk&<((a}0WQ+s0)cIgvl3KJ9uU2UzMN8aVI3EPSe(K;4vaXSJM|k}*Hsoi=VVAxLQuJJHQfeoC2><gnelx(S#udWthTfmZ~SQpHN|)1HE10!;jVja6pC|l5db2c<t765CZ31LMqbJwfE~crr;Vcd&T>hxN&Zhq)mDo8a4NZ(bG!}oV~(91M?nB%<N@X-I-H9|28o;2G71ZVWoj9yW@)6ubN<MzT+7D?qoqO_LKT!Bn0RP|L?Y1RT*P%ETAB(hX~)MXwedo*!54hOjqPF>Bs-envD4}ryr}DUBM-7pfeI!!&B2VyJcy8F4+?cp7I_MYS4M6M@PHJs%Tn^Op{poroRRmdUO^jloL*a<4voB~;Tdp{$eX`JNDlQI08b3j92oOK@??4Bj9`=baxo`m*piMBTGZ}NcM_Cv^p~lc58g26gOYG9h+mdEP(SygCuX>G{=kH3o{c$nP$(&=P{CwiNBtnoItcn9LGe>WRM6<Gc||esh!X^bSX;6d0S#z3N4JPm4gLV%`RTVe{0j(_rf7nSRTMAAP@$}^QF=(A!a6Jo8FA_Obu9C4kqD~fJSGC0(Dwr<RPbo<*Sv_irY3{xO~5iKXA_eCFPqh&RKELUgrimw{|Bzr<(TQk%2CXMzz7|pDm1J!=a<z40&hXg-K`jMk1bAVjsQuekNDM|JS4XV5tdrDV=sl}CKy_hA-=<SQ%cKKMcc;NTl=r{f_URxQj;{1@*Si1UbsEDs(|?NbIey@y@DIuE5E22H3Rlyv`+(7h-N9xVLBS+Pw~3%0qLSyv#H4ClU#tip+Vr=RW{DyH6q42lCqU8n~+)iWc%*%!fv0f(a}MO#)s973S#KC7uawgN;(W>ay<cYUuDT$rWPa7<gNaeUtRougf^R%!c!gYq&rqSI3n7*R>S~Ps;9faLv$kd=DwMW33N|=S9Di^W1LY1iMS^JK^E5(kaT8_*Y*fOfWu<AL8f5II0)H6r7vl;wn?3_PF%~8$gwb8b<hF)J8@IpKNefS0@A+RqBxe6Ce%~Gjmr0?2&O$vOR+()ll_uDA4GM5;B?w_I}p&ZUM?$o95M!zWf=8f-*w+g?d{l$9c$T;+0?CNvdg!zjo(iB&1%=>lRAZ|_3~mc{xHBim*%^2xE(q-q^X>+zbhC?v?Z}Yw-z%-f^Ss=@}x6Mxm!6|-=pNWWe|lDkWoSmK|5Z8%&V0qDnoAM=qlY}HKlA=!ZH|y%s|!s{QzCfjw-f>3n}6@gBA=1hB>mieWT@DlMKxT9kftp$e5JF>m}SK+`}~$)}vY_64QLoCLf%i=#}4{xrYNz@85Z;xhHp4DlGMax*PLI$kRg}c0|S$^+94Fh3KDvA~1M-!$r-)u6E?F&_q}I)lWAl$?u(qrX4=l^Lq}YPt;Lmp#%(6OBDU*RWs%k+;=Xd5@WDw<0CEUA$ctn8AYA)JD6zAMIwBvgrq7STQu%HQrpr@g_r<>c>;ZGYZn$&=2?>~$@3;A=t8trh#ST?gF+bYHOb~@<*p0X+x#j;$I6}HjNn236yX85gDSg{fDZfUY#aDIo^3V{!)&fT>rAD#{7ksSE%)5Lk%N`Eb;}HE5?$p}{?+8Je7P>gqzT_WkxeP@?~N3ML20$%cYQZ)azk$ATBIp2Wq<$-Rh}yLafR3S@|vaQqtrL6=VNfv+DkvM102SI5o6PCZJ7F~TY*wbNzA{cmhcTn$bo>wT(BtBZsJ0I>HQA5w7-sBPZ$sOAwz{>Go5gpoM5Abc<L?WhMeZl?!BvEk3rX|#0t;Siub?bX{w&iBj{O#vCz$|T=S}IuH3D7AiknETo<FEJ}r?E2s&f~8(<p}xCS>D)%z$tQ@PU`dPm}FK3iI<<0_9>%P}@X?u<okgy2N1Ij9mnvjkFp-^r)V*;h!Vu#$wHGHH0URX#Ay2%>LUKp}WEl_)1;mlW7%yU!UQbbzsUco1o64yI#csg-mEttP#p{PMDrB(a+L0qto<-B0&$LUmW>R&XHkC$MPgg=a~ZIW5EEHPPHs^x98i0Gls81T4`4ier5_Iv}eiIYA@@AOs+U06B;}3jZbdU4P$>Zqr=tqdJbfNf(K=wbqDWMy8~sq|9xXNJ3V#vR43DR$K(K1Cs-51N=;U-+!%l^o90KIW0;|zC7&ZsR1#wI=1+a(U4e$xTuc1c|x##uyj6b10-RX1)qv%gb3c{b*>W?oQd^xD8+#SiRa?NBH86}EHIpNxirtEq5=bAc&wu%13EAQvJ?@QD~xpNo~7F{0kR|#s>ZQ!ch1BEYeBYR@$w?WY~uTL7qf5siBJIKz$jF5U7m&63`>r?M)M6KhQ3G-kpnI@Csb;&P%y!W=Ya+nPsi@#^(~Du%Jq3^m+b;@X>&{Zj$7QWC1!OCB@**?MZ&YBL4aT$JUkT=1&lrjc<}I4fKV`Ty<9tS+trmsYS6*x9y}~_`I_h+mTEF0n)ql3>ww^u7hYgP+q4>Kt>SFMYu@l~(PDm$DonbzR4tCReaM7LRYWrrvmu+WTQYWSrBL0vJawub)d#bPilXssR`D{taKKny)4`TWR9$Rq{8+TTGyTkUxR4#NLj=|00%FPzh8^rW7zPFgM$(r!<#2L!m2amq>918Mv(aRt@@7Ib{&&HGO>hx#Xn39r4I~;&;E+H>B&7_B56s$xFd3Bx2#*nwUNemzMaPJ1FrWxab}$^wtZ~){s$<dMMDD{$8O?n})<@D1X`GCOPKJdx6(1cRiQ{=XbU5Itz%Y!+NCq^xkQgB%dB{Lsp5Wlgz(E1?RVooC&`=3DfOK>u?0pgh5-!Zq@<4?K#xvsi@WIkjZp3UB-mQEGM8rab(6E3&Y~BJsD$vMS{D4p?(ow(&&THL6U-Z*<S3kY{MZAUTzU=u{;_}aPM_lW$|9WxhAD^b*uK#LXbKdl4_mzs7c**L`OPlfU@V(Q0VLmQ<-rD8A*q_gxaqSxBVyEizyE=CM(*D(nn%L`5`FS;Fy5se`|2k%K^R=fg)?ey;n&`-RxcV3GGUEGUBL3xFUb?n3r>;~_KV-y1S7cUP+nmR`Ygh7nu53rcg`ViUm-_wB>X@C3$$fgs`mgMXjqHhccj%{%$e4`2mV0x3ay!6L!3GK>APGg+<kfc)mL_twRd018-y<R79H+taG{8`40u1XgWU^w}eJ#4~E$t2hCJv~0Y;;JVp`n9>q7e-s@zG0ka{B4dBVp;o1qlv_IwBHXifNRGNCpk4Zo&?p3$FMc3mh5-IGFGN!h=c!lnEq(D#`)`38?QV70T}V#V`vHQbJPtT5MrKJq<h-3Dc6IGl2(N3r(|O<xE=36?h~f14JGHIwl0LG=b}UaoP%c&U83<!3xV&d#ExI(N=9&uSJGuLI?vBpA-rIDDp$uGPAMcKmO`Qm2~qhRS34FBc@XI)%9uFh0!!zD(^2^>6v^JPR0rNa~ngZM!TqrQLaX%s6-<*o)?x3lTt*PWU$FdB%v~fQ>Y1oAdtLD)(3)AC?TXIw6AIv^%@2s<u0VCXf%}X)Je7(<*-Uf3IVM)L#&a%WG7BpC@1{TMiMBZEM|ZF%D1E!^ie_*ra;Wlr&fAZ_FbcYZwQJu(p5TnnoUL%v0u6Dn6B6GrhTGje1Gezxu!<n#U_LG+{tJBa~#uM8M)Up%wkJ#&-p(@c6E&i^Y~Mi-X|Y*c8EfNuxO-2TSw2yc<$+_uvmOE$vGn_H6mSqqWika-`>55>JB6j9#kk3Bo7LBFae@aButPXfigkzfPw@G4i0c2u^@v1AP|UB;ei8*1c-nL5h4f^4;)NDU;=~y2oE68g9;D}6&_HK09lYg4i1oz07dcunm`6XC=Mvt1sFh>fFL14gvbC1qyUPFAb|uh0YM&2fItum1qcrGS82EMZ+B!?v#6=|Dsx$!toUu0E8O~=`;5k&+hx0+Ip4Z&vr?qRoO&I-YtVsgBR?SYL3dW)?OEb=x2M0x+<fRKi0qstC&|06@jUItOy!FnJUq5s@_XjN`X=Z=Pp-<lBgfU>%NXyFc}Ma2P`cX9Fb4*bl5SA^XpNlMy&+0x=Xb8@gmketO4Jwm7IS%)*PY%iZ@krO8c-|jrcg(e==CB#*YxlB{WPl=<4HJ{OnX6~<5C%z#mKDSuoBQ<u7Q}bW4st$;bq4{w!KqrODR`15!urL6Mxn?_WA3~#-@bMqv2wLq*Nw%Nw30V2d+&{rEL4HT4k!X$5hL{9k-I*oCr}O)az6jHq<b5T#VrUkUV^--Q|g}Uk+eoP|I%fv*S%F6O^p$B+t`C0T2lyI8RHj<2ho^YxYx#OM`rN2f(E{w1n5r{UzzE>Bch}daP^CNnDG@UwP~G)FDZv5^QcMkxq1SYw_}7vZcn6K8g?4AFUQ2YO!5b&Vya?ijz#orRh{1=@|9pRuNCNmUqAJD*5)f_pd3D9!9hzEWwQpR7<z9p-*{>I+WDJ*7c2TYb6nu-hKQ}pLRCulQT{F%Fl|m@+>qMT-Yqu$KyTkZFNl5Cw`d-9h+}3i_vf%4I8bxn-&j(!?|#1HcTZt$wy14yGaYj$;gzJLxckdyQE*}{*rp6f;Q>heyrD+p9>S6Y=^d@+2NcH7e<LB;(Tn*m!H{i+#$ZoXW4l0a_}^rCL<cD*>w$4BwK3X9*#$bMZ`llBT+bSe8_l&Fqt`^FF#LnrORA)kE2$%H1$!KuRL6w8lutQ0QNC5M;>MWu7a?Q$A#(lnL{IS%}T|k$e)*){_mW#swp))A@;5UMBbkFJumfz=V0DK^ki-_Z_jph<{H1kRLLWhteN&`hkU=0*feSH4%^dKoTXaFDIGEM{v^6we*lm!HJA54^qRZaay+z4H};pji+YhJ>6tR!T;r$=2U~yhyp7e6TO0E>y7E!o_Ao7epi)hGoD^{$zzWAAgvCB6KKMfcg`}%;H!Cjm!qtzi>&kC&yICk16Wy^^Zl%tykG`0=llcc`FBumTBRvaWa>T3E7Skr*x3?sneSA2(*L+0UVP3D8ueV|MjHj|UB6ilSefD33n0O&`+DY^ir6|9|WoTFT^m}Cmvr#>&dfmp<Ox;)3L}x6Qon-1_LOk{2{5sX-7>sGC_v}7zOSp0|bn9K`O7D8DlP*j*8_e<L2BY`bK<*911;jQtt5)u>DYex%nA<*e?$osl(n)Wp>pGqmvhMP>dlcz}`!)PD(q8K??)POzf1X_$8+-A)xprjZ8Wj<fMjX&qhv<NxX}W!UD)@xnPhs92#T)vea?Bhsz1CdT(_Y+N?bHT2R>ETbUP0pX>vh)DkU4efqPouwOtsjv!I!pusWvo+${n>qZ9t|$bB|-;L=ZuP>sMcwdby!=y`AXs^4imSs#oz?9t<V~Mr8FYm1DWU{JILHNXzb;J+wV`UY0%1#9&|7%{<Gbewmu3Vfh}0<m&6lG`N_607(E60Ybq53S>fI!Z0-NgF*E!L`0IBD!vhpil|sQO(-c?!DQ^i+;m0=RXI?+;z~(QYit}(Z{mRvP`cecOUFD#%ELMH3A>2XWJDfJNMW({;69ciad&YTE&w>-Y4AK0mb}E7eIZq^@bd1(9#td~g;wOyH^mXUzi4q*lEP3ow9gAt$SF$M{RS7SvtlhmEUbV?w14~alOi4IF`7W>_eX(TV!P1P{F_|G<k_@!1Pu^FO4Oe_PHGF?)se6D)_QddQekno{L%WvHCKn%a})NrWX4HT{`pzqMIIl0-MP=*<~&o?Y2KOP-b(48P@6TGQC%@znw6ft-!htC<5K8ga%N|Qi^DG4F>8Ac%{~uISABM9Xen_pjt8FvfWs^!y>cx7#%n?}8p`Z^ANH<a(raJ;>{vMD@=|wbvQHC$TsuywBPfwv@9bU8o0B^~4<)ek^OZB{zT{FbKp+a&mR=#r{~D{)&87L~gD!>!2_*5>US1l{hlsVG5D$2)ePYD(#MWMTxHj?Bdd+VG<Jzp=24_PQ<z#Ya`Q6vb`s&>I7Ur1Gl8d_8t%1Sb9_nq_4Sj?XOGc>3$E&T^v4nFhK!IZc3daH!I2L%ovB1XDp_J^?T+}mWS4%u6F$%aXXVN9J5_}CVG-SmkZ9stGG@s@K^9*}U_#{l3_&-O#6xHRtY;E186J&<q!X!42<BFZ+^fm3|-GU;hmAR&3c1JuvzKdj?YPZOSttmZhoE}rQS?^OV%%3IkHI{UdRarV7E~X*(Bf%nXFnP@>J~K-*L_+0t^;EzVNh3<5K}T}p1{b_YVR+kM!kuWwZ*27BT}!XuBN7W010qC#Kp;ej;DEwJgg^lj2!wzM2uvtUfFwX5kmQyFt1%%~s7xA-{Z=Om;ei2=Nu%T`zs_O9y;1^sTP7N_I=*_@cAL@Act;4m5gl1OT8&f1zHheM(fv8<P09GFRXvZSxY#7GS{4zE43P?#YUkv!W6kS~G0#Ojt7gsj&YDe4)iFC{hTn}UhmeEhs(V6}2wHYDGcXtsXMIg?c(LXy-QUpJVsoD%gLyEDjR%vM;!imqVYE39rr6-FpsTO@wwiT&k7E9Uysf<B<O-A$m$3da<c4=?%zoU75>HptsMB_rT3R1}=3cuuq?c*^OH^`<5+DdrAcz4I_IA(hEOu@aHJnfCyEK^F#?jT&5&fZ4>y0YX4uS)-C2wQZ<6X5%6C-?92-lgRTevb~F)xuz!z!uZO3by1n{VNuz}&*fo1DERK1ehl&xc1h;nnyGWHBaVX+o08gnK0lsU$g{^P#unkNs#O*!j92_j>LVWynkMbl49gmSDO{q;OU>=WwKUHX@$-;)SiQp-I%FV$ubk8mOdHYPGd10006Ypa9cA02mmPO~e6tG$0ZLHI@(5;fa<D5Tvs(DISWjN;xBmK?Y_3KmY*%Kmewzv$1xFeTO}kK$N@FV=)2F*OOz{u(F;9M`=x1M%^OK7YFKqWx|ts2E2J7cQwvQB+yO%LJ>LFvM!J4FHKzQ2F}?)-D=vmN_3&WifSdHPrk%RMFi+cY-A-Kenu-`EV4~5_9`ER9lv(wZ!!KtA^#}nYIF+epG&GH5&dX!S`9Vf(0>+<&=Q8h)l5v3Y`!M|-HfWzBh_`<7vja?A1#Prv%gfCHV6?V9Xq-$=y>Ajfuw)JQg&N@_UTpL_Q7}K7$Q+Kgc|iuMt)~S0j*zDfz5Qj%#g7i2`f0(XV5b-*8)io=c~(Q`tfFbk3{j@m-*1~a1S(eGX1**KtLkkJ4elwhSD#!TISYr5e#C;>f8MECTR(AmTUn);s%S8F%;oQ_s)ez!@4u_a#n435VE;5QEQ}n2B(M*Y(Pd4)izOL$qD6uEVTsadRE&j3MdAz|H8;_PSJn8hIKxiD306$;wj_nP)%0bEo&AhvZ{<tmoecmV-6!8`cdjI?5r3K<)Uta3%=LG)(c1*(wwJNk<FZQb)(<LAI%bsxCnzS_G`cf#gRQ)2CTmzd5h9|%ay)_x5kVdrC6ms>k}{c`>hJcPO>+hVMc*;Me0<lR~2_hngO0U56bcL(5JAiixp>G*5{I|O=dcD-iUJ{3e1xd+t;#bGF2$%wQlrZb7E^WrWav9dp{G>rT^XQo3<aLj!5PYOGN;&A%F*;Y2-BlqIdCU%^I0i2Ue7$mfCYBD`^N#8X?+~3CohSF7@j%YqIA~R3>QN=D{)96ybC6a#`h-2wB|yM=rV)X3Jo&68DK!!ypmpz=a}$pX63#3fK$+WCfBL)zSQQ7oe+yc7psUpmOH100KQ;L6D=z-(dJDl!O!$n2_J7nWLnp$Isx1<NG9L#n<Wc^X&2gNn#M^g`up$(PEh++$Enh9q}zvp5Kbo>7$;33@Rhau#mVF%KE1}wX=QbR|;=(xTcfyll3<=`%t>E?vHX1-x~h`_zUr!=hBO<k~mVFVQep9qgpo^ftVlw0)O4ygFtj5z55-A)-3Kt`1)uu!AEz|lc)W4snCav+%)f^rV<ob7L_QY$b~HK>m0SiQm*M?9~HJuPd9JtJE@UIAc^i2@T=;CnWplC-lh4c<Y^i)j&XKZSW)%tIicJ;3tJ#$R&F{|*TCyV*T0#CuG-s|0H@Tkwp3w4z=S)a63b?kRePG!I{{ylrEC()|8nkB=zSc&unvHo(1aIhgeSF5x#I|hLR{W-wzvYM;w13=dTLF)dMZOR4L=Ri!<j=Wu22&m16fW?Nbm}1*t92mp9cTp2D1Uo&U&S!QxW~10{JZ`^Fl7?q^jlZ<zbuW{_!V|*^*5;cAcp<gtZ9ig)C-}EWf$W)N#lMu^oisjHaNb&#SVarMZ&W{V8pjohZ3P2?+gec$KW9I3$9dJsqG198=&maJZBA0Me-|VFGksZ7}k!TlL42Q7x=nayT$8VVzxFUAp;8*^b1(L#@p#wEfhBsd7gi#!ZL-i<q&0ZIC#Ykile7cGuvAq^(Nsogsx_2*T|U^2)|mWd#{<98!8@f$OsRi_ADixZGfYGLlho)UcHPxp2HYMNtHLW%g|$z<pjiaScFppb&b(D3b|PVSct^)-bejZ^U-!KNwNw!rtd+<Khedq6aFLWlqFG)|@Wt?;DJc;15Ti{dfpp#(?QU$z}i94#MqT!l4XPkT6x6GYKS;ym4#99lCUoVKiehkW()vdj^*SdC@_-8tdpXG?`dPwet)~4;rwbq`_nJI}ZNJa}~?6%pFD}qXwkEP#P9vfRmk`>G&9U&xo}knH%He9cJ3)Q_KiFvY1`ES-1gR*tr7N;ONJ7j{k<#B}oFLvp!{Qoqg($oR7+4&e-r*+w?6n;ytR7ilEdrA`tT^QczhYXX&O@OZde=N|2vGoO0lvHZ&updXV9E3k@RYww}wCLWD#YYcvoHMa8ystrkV}YxKe`>VVwjr4cd5m5CJpsi-cXkqAzT#zqFw<Lym<ng4>?L0_N{$>+-4z>X+Ii!p4C4Jet(vut&QS<epm2cSKPv;ap5@o&XG(SN|^=h%q70jg5RkhSRo2xo%noJ)NINWa%Do+cv;Zc|~g=YlOc^V-|hGnh;LT<&q`l4`L9-OYkb4GZyF1kpXu6r)RC9qa>~q7G~XxN5G`5nz701MZX%Ne%{UzD;zoW|2%27Agd|dkps|^K6A?oGPDm5!lTn5SC>yXb^5g|E`js+-{PNg2v}iuQJs8Ght3;TMa-;`t=oR#XibF?0L0ikWU}@CkQ6i8YL7q^}_4TUz?jtl|Op9@s5sj_5x2Ri!T1|eyh>g&;!*d9K?wo8<=y@VyF=WN=CKeI46q(a`PrjN;lhaqPtAF)ylq#rV6qu)GKMG0TjWAqQ?-`h>69E#_?-Ah~Bl?$WhxZJ={CiC+Ht~9M_P)p<>BLI74~LXi-_1!;!72gPe^i(w~Q?-jVdOSZ>XOoK*btkRpNe=oC?8Ec0+^Y$W}2$CzdQBeKPEas&N^z!PpsYAdhhE#>I3E2TUsIEl;JGmQtqf+0ip?J6;Pk}P2t4Tma@$N4)*jo5}K41c`o*_g8PZgZ0rf(sjRjOXp~(q_tRj)9~M%gQ9aKTn(BaKqQG)s?eMk~hiAHsN9{RR?^kAAV10DWN%l43wn#8*q`LqiZA>nAsOh>I1+2%u2MxSbnM<tkWF&n&#<y4^%ueggC*}@ujV|d`w+3@`I>G#$`oAy`iqnG>shr^;koM58$lzeh0A&?A|0SQqZYNHHg-X0DAn)j2Huy0vmF30)W(HNCBL}g_WIpCd9mk{!m{dANCe2B-$ED+Qwsvd@}T20s&QoOXvKf%pyI~cwHZ?QUzsb<u(gpgXa`%oc)UI#2e71t<-h^;S#=OnDlkBKZ$sOwg=9O>I>GcSoHXVOJ&muW7fIdQFqjH|Fz3gtY1j;vnv-uSaPETQOxI?XZvX+!ymUL==wzH`IKJG5#VU~#lg5}@eRQJ0knhLi#m|j(Y7+{ouTzvVxj=P>uEh~q9T(F(bDqt2ugVQ)|W$Vfxg{ACXvXy7nl-vt+ss~?Sey_;&Wwi)Qie6Jrfp<xGq-u0L8IMxx)8Wc*o<F``xw2ztWs+|E>1LoH6ofRgUVgW;;jM442jL5lQBa9cyj(#cRp(Yc}ANjv!2~AVCvrjMXuMc5v1w6~A?fn<(~0yIz@<A%!JQElm{A`gwi&!1*#(c>wj1%z2fL?oVq*GkS6pU^;K{a)cY?_!PPV+CO^G>ABJp8TdP=*f^o9O^gO<6-i(P(jSYg@a4aaYPoqKuMryHUk8zRAuI{Q8`oU0)17>wYmuekTSQ7E4K?)Xj!b9{3I0osxqJkYQ}FJ<J$o>fgk9d^)C}h(Lj9i$=4HgeH0#56osP0E7*(Slo)Z@aNtsv7Q%W6@-FR1n{8GW{D~4h;8~|Q*cv4Ma{k#=q$vD+dQL^{Z$_lW9eKQ!g|3c8JuSfMK9+06}>XHD`G%YM-<j@tKxHIg%=dnNIa4F-ZDK~z4x%;qgkI1vT)*lzJ@&+t0T$oy2P_x{qbi0**g$Z`Cc*gIf@URC09#qQ$&`?$ZKT*1&BA?OEuwceM>ir`hm`Gh<jfA2@)}lgHjM%^fjpdgEwZnP027!m8WDPd7y++|)OjF)tuGS5^6K%=x+D2F}2X#s?mi~r&s2s2sh!i|#dN=!erbFZe&gxTZRsUhS2lU+e#X;`}M;d`jv2M3iIV@{+uaHQrg=(liWc!r?(vuMaP-d7jpaS)fh8tU=v`S`$#ry{$hqzOSnG6W<hcood6P4l7rbE#~akxp8VPRHaIRHH6xnqJ7Uvy1vbnZ@ufipWg`;OoHAW%dL9SUdcfrdPmg{H+vLadej&-z#k2pYPyY&a(gv8__riAneQ(~*@?2h1`@#}4H!RvXR+`5uHLa=Q!%Sv-z9h3rsqq2&y8mqsx9{gUJNNf+i*x85<8QYl2gUvGhWY>fD{w%=fsI#q5J;(}r}D}T1sB-5vt_q4hv7l(P8MpWmIZk*8wyq?Ev?+40x8x#%hQowyvE%C|5Z?jR7cipEk4eA7-{AHE#Hd5P_?NJXwb5y=Hk-2V;&2flPWbKUDg;oQ)I}QXg#vJZY<Y0;4|L_5%xJcfJiRZD!E<~7jbbFY=SB2jJjm2+-9fF`jvh(r3wuVB9W;HhS`?beH8S^wSu?1IK(>9^N8Hia}x;e6&e7Gn=*k<+sadUY?3TUrV{H0|Fz4<T|j_x>dBd_JIwdF2moRqh?)JW3@9xmVe>}1$znEGbZzZ_D3dO0){<Mc<wv;@q4I)YEvb`i#OhZQi*qjVCFI8EtKIc<jz6wN-F5yhvQE-?};rB(rKR7!c-zk2?WIvCs){s>dsO~#XDRs<(*8Hqr&c->N)WS#g%Y*z7YG=dZ1`~9qX!T4(yCe3kyan->vGk4_u!5(NKbZhD~Dp&ys7n3gI0#Pv^)Y3C5^FnjwgRqb9{)!qsHZa`4!r#ARo(EI{M303R-t^=(nNi0*>c~G|iGIsF^h1Gk4O&squ;{1=;?MSqd0#jocfvG%a^?6gFnOP08Xut1n1{hy=epCj&NVb$xfa<(o~0`uCL4_HYIOPfSX+FZ?sQrd;5yPEy&PZ$nVtd-aJ{D=>kcNcnsh*B=BTsm#8}&K%cXc{#Nq#A4{IU84Kmy8f$ylMfeVKM^LikdASb+juWh}bTD_W-ggRkVZW;vhsGy^R@9tW5X8zf_KU)&LMPZ@T(t#R({UfIYsl4Dg@4QIw9lc|2*o4Mw7XPx@qY#6PM1+h=xnzs#o?$JS?kqVP-nKH@L|b+n!$ukWoDHMwUgPVO3dOqX9Uvv(_EOH!X`{MwSH7NvGqP_xKHn3Dnk^F&xTav3L&VOw5ZS6^SMbF_s+W|~t{h{yxXf~n<3eWzFuq`_t`%6pHBEq%aDIy^-^hOBml!x?Nd-!=U2<CtToN-PA2hf+cv#wbl<y9og!tmzVu!QdojDY@hiP^fin|kQp5SMtk4V+hpe9LBO!IsuXaG7hQaVXTiE6s>sKz2ESiK>$NEMoVEbOT+Tf}9sgV33t1Qnn*8&pSW0Fq*JH_h*{(Z2eq-Ej^D@BkrQ*wTjK?kuI=))=OD-p3i5oQiNE`|4@Xn9!kqv$>a&R?BZ@z|480Nk1f2AnT#rjZK8yaIXtF?%F##PGQ3PO3n2mlN}n)aL%{3bCm(o($CXC!2|^YLBskngAUbdXf$|$<+hP-IGn#x12!7ML5<}3waG{Hz1?QcE@uRRwLT{ZcqFkY1r3X0tagb<9y?z@Z4rNn{OM8WXmU%Mgf(4DMrT5-)uJ;rJSIRJb^r|qfE8eGkWf+N>(^sfXnf7VfYK8t$I{yOqF_SOopMQQJ%6E8M!|l)1nBBo1u#o9P<1u)_H4SX=(&G%Cs0ZfvP%uOXN*zo76>v)Il(@48_wi@N;W;+%^;4R=g$bEtb>P6DWpr8gQ%~otkQJqZtgc`0#KoSa06-$of-%MI5Hm4#~GFT?>9CU9+Cgu<IQg07#lz`UVE|{n5JVH#8mFK660=Q4qp*O$YF)EN8?OIjcV(E{X`W&3|Fgb*!ZSEq`}qcoz-TQVhX2|LW^aTAx5G1|AQ{#`)yGMmHHe*%>Wa1%N~-2*EoEz=2AdX4wM(1%K2>Cv{JdfORH~k=3K#^>;%eJC&s5=y@nz477L<ltdO8dPMd)jMDGxfwpz}74+xOb^Ga%)4g`}}1eItqmUxeWxa5GXPvt2cFVLMcF6rH0cY`;D4aMzZQsj}afdJjLxH^@G0pd|ln_iIF-H<+XDCqHtDSWWPMqJkNm7cu+=3PnFZnKJ;O?N#&jHgBvy#PTjoL%zzMEdE@kJ-yIGTZ?BC?ZEU?6q)DnxA8kzQ16O`&@+{y!+?1UN^{Us3{4H`9#C7G($u-lI{!4sSYhnz_}zP<8kb6JR2*qgdQBglxDydZ{Gf+KGQR6W-p_J<(Q^g!I?i4H}nrb4fPN%irp{Me}C2H=VFkL^Ai-P%~-FQi>%S3$bDw*L@>e3b^%HpCgEV1_;JU@4I*F~HWlsMM}<slVo8dr-mM@*!6C(*Ljy+t0g4?x*uV35uu?+POY4?H3R*84`UbHc)d#Kd5Ut6mQYrfY3@WAZ><jB>#9(e<zgesS;dc4M8LbRihyJt6{rO44<>jsRP>jpwZUvMUC}2f*IM9<Vm|mu!SUTbXHy1hSa!#Yx+MiPCC#|?M1I2$~UVvYZ_M!#{QWJL6@VN|E>`Y^VD|<v<TUj9#VsH5a)${R#ardf~U;_Kxd!SD1TV+9fv{`o~N`nkD9c%eVOE6+G%;NP#v_Ei<+rUw6T46=p7d85TGe|1P^r|&A-Qxo!>0>KtZTQBySXZ~XMs0Au544L;YAiB6oK}D9+0b<{mXvKVSeMjSG<^EaLtwcWO%sQYXTO3vOlU=*SlbFiQJ>uf9PNsIq0}qyvmB0P5wi*wUujAgs0m}V>It64oBS(y)*>3%OVO1wn{m8Fl4<4weL}0ByIq;_ccI)#4SMVcMPzMtlXlU>)tg;WTQZDAODP?+r5P>1a7?z3&bG-t?N1O%m0gh4_v(1Oku}?qg5dIen2@mN2a&Vlmt3e=yI9>GCl)mRiw2OT!%Z+w7u_!;W(Acoqce|a(UR>f#q&C%IsRSve!HtEmv0<^*TSd`3khcs15n9H!hCv2SXuJ=v>FR#VrO!P_H6I}VX0(SvkEwkE#&`)C(wi(q;W;j1v#x^P#$o;PWfMDDeCFc-k(DYo<Q-Ocaej3GQBTaenD{}kdm!d?1)?~#CfKH78GukK_l)Y(jxXc9qg3)#hBq4tFf1Qh~_=x)LHlA#qR>RmdYn5WRzeaOyik4iOSu`Vt|IlcUM0<Q>2!@5F0Li+vMrF4YAHcKe}7F@1o%q`EQ<f<u>rx71=7&q>ibOU`+)}<|*{{^mK+p%7C#X0Mcia;>;n!iPxnqXE=F7G+6{wVGhjn0Oza*qv8yP`AX=BwpvJ=+!%NbixqJxCYYYbMG0xtdt4tOv_+$cHa%cogr_@sEGW_-N9bE{eoEpz68JyB#W@yj5)Q|#?5DCza)vLb9-!9p%2vGdrZ+v->68a(zFTQW@ycOr>GEyi<>X*{%Yo+`HDvFHFh$1Xsa-lc^^sfHSGf&mh_Kaod^oU;gsmKMkwKByKK-a3#%X#r@Ltw6QsBzl+i2#nyQ_RO3@$Nf>V8+VlFbwWAOZ3f_CiXiX8*T=?XN#+o-}|;bQl7_3ops~Cn6lwNi_O7z=Q;&4;#;^N8mO?8o(9e1@dIEqAcKv`2LS)8eSrc_d|l36V)+0Hy~42Bm03})aE=F_7wrpCOjI>=|oJ&I<G#qk8Lc&$NNs~J^RTdq3lkZEz;k@XNhT&7xbtx^d9cM4lUAP@TAx1#xfK$9LFvi$&IIZs!MiYb=0L_iyjxDxHJMrV&Mj3sY!1d?&#rPs#QknBkyQwS{K6Fnzy2K-!~^mD`Q;*pbf9JAW85k5YbY(gPayhn+j<~iDB)%xFsPr^@;;SftnEW5<naj-W=$LxkA@Ry3<oR+FD|Q!{mq>H8uFP{3KHClclXtz>%Bqr=yhFLpPu7BTRBMl@myj1D`>$B78vZhnGO9(pSXurkmwJ#nk8osF5v))qF6q1|?^+PhR$SJVJgzV<yEz`Ph9e42b8t{J9obDCguJb9-#|mu2Ukh!Pf{W4=I<1Ts9znpAVmuV87zScf?=0wN%%q{mQ~;L*=?H-|MFTu|zEYa*^*X8fWxci9)s{6H_NG^LKo;#1-9xs7u-OGZQ2P~le&+E$XA%^Iu*uv~;S7Q##2%J+0uROW-hSBrmjHQLHO=4=`OA_K4l-zv~@I>jYZ0Qy9-pdqW-$rjOeM7R90XHBhwhHO2%oJTtWzVmSKAxkc*h@<Y+@y+Pz)SLq#(2ii_&6^V1O6et%3i$NR5Lt;=Y~ppTT?N-O(xzkJj)&EV&5Fh6(u@g5K6y=~i6!BAzKNTBhp1LZ0q27PUPKLDB)gIc)>h-!+P1V$OBxB(ZbP1-#z=g13@d@vYsa{!rXQFnl$*c~jb_|L6qaD8sndmC7hja@nANiIC1B?sw=66@0~BNGUjK-(9ifr@PKO(Lw}+7QBF(~uip+LEq+hXfrE&{N&%_il@NTE+)m&b1J*lMsk?fG(1Qw0J;f+X7nm*~lGuTQbG~OALG?2CRs^AX&HuO=o<W$pEc3HsQQhyfJ{>AY|YrM+)+n+kXbjYS$bx#|x(Oewjj=pi2brIaG5NzjILLe5+8-dR<Q|M}}q2l;HMU-TNhH&``0Rvy$ypKn%13^fNaU3g#Wl^2g;4<OgxPd;v^-cL61<7G4^`f3+TWlPKwddJY{w6BWNE}un77YbqTmm?v{yzt2eFe6{VuZL=ZStt~1n8h@H^TXie{!O{muBXbV*%A&hyfOR==zbcGE>M41r9KYA9%^8z?I)wKAH3}r*8*<93iBmoWgT@FnqTE&wP1+h=X!`0eZw1i1riJ#L)j}kNz6X$OhH#geE86KJEZFZ94}hMymqz(4oXo|Jp3;;lnF1CVnDj8MJ<TO84Owac5$(eXX_2l8IFT(z?`3$;`X-4fu_M#^ii`C&{gg<L}<sLM5J6naQ~UQNuiR{ELYT?;D$=q2jETZAvA1Sn}4uCemVIHMYp^&0jlHI8ZdB3bP(`AI{qndNK?+jl3iy;S5CJ*)J*J4~KK^LL_DvDdY$Now2SXQ)}vTW3?i%Nb^Xs(q5fFS1V?sN_JrcT_e#9VO%Of)%diPrQ3N5gb`DtScP5-Trm^l2CAJHx9N9fW_ak1{&G8jw=r2-M**DhZ0l+;ffu0wJnU^8m&)-&i^qrx>(mo_d;J`eE1P9`J*IC}!o!U!&R+gg6j)}82ngB`cLc$F<xFa?%}i&6)BQRRM$Z~y%yP-N6K(Bb)VDk~eOoY6iL{e82yRg57!0N4Z^9AikdMjf&{DQGiC=@&aA@wU;`p=FB>%vgH$>42IJ~3_H2J$y<~d-_6fR@5sqSRg*r-^b4Bq>^C+eI*rY7T6tvLnnW4`0Kkj<yD_xB5A3wAZ{Sr{CJBEoL9tf&|OJEr=5=`-xk(WHTL52C|JMm*Q1D4**aNlgeGMyJ#x$-oFMBjFQU@2M=Mn3wL`i|_p={R1%a7=nT*Ah$OgiYYQ?2YJ(KPLtnPaWvhqU#}K38?G&}o<eHDb*PhQqE=4v1bIr@K-6{$nQBenJ=}rk?q{n|;hu7>bBB>$rZwzt<(18qQxBSUFj<0V=NT_COr^Sym=<#0b6!~}#c_M)Fva7yqsX?8DHGi8tD++A@~upzAaoK;I~YmQSMjb2%q(`m5cHon0}}tdW+OC$3OHecp`hD2iP!ZfTL+GE-{H=wOk&jr(HaDMp$yV9p|VTjtU#5XsLg<+@qcc=tP;&Krh~g97_x9%KKp6tm~=*wgi!!P2=pJUptF&BDQC~j0jn9QM{M3i-P2|-N&12a_%~1~=|+2g8x)T8f?n>QmC%mItaeDBt+2zr8%~{)S(nYu(@=XuPG7{9#j=)`9L5CjQAHmQgYEJ80Ox0R*5fF?d0?Z*%5s>sqBdJvYP#XZPF&S7ME!h#0(y`Q{uvK>L|;{j(N2&cVe11pG}8a%^xtnOu~$=G%H2Nf^ksuue9gHG*1S=b>;>vpi3?VaOE_WxmTC(5=wmWseuID+jpU1hrNHIql79?&=l&5L8LU1n^f9t`Dv!(qj~eb3n4kZ-GeJ7m%`ME^?kJ=1mgr&RQ2rkG@Lu^zB3A;$#gsmPyEVvVkC=0uM3aAN4+(S=&w7iMGZOG?_t{90xT9Xpp^e>rM;a5r*KY5$2Vom*eA_x#oV1z-+-Ea7M6r~nH`IWjfcCB&CW9P;3z52OLuE8UL%a1CR1w12`+e!b)p-6TNlAL)@0Ieu<HgKGb9m-GZLBkl*Bh<D`7+0us}tBx@I?f60(a<}5@PBR`q87^=3K70p7pOX=&sWPq+ldNsZgt$S%SB9wq!eeyQ&TvaD7CL5PC<+n?9{=i40s{07z*NrPxsbr&gdQO-+++{Mxn^lV(be+p9IMq*vh0|J?l<%j=2j2?+CL3&(A^cg99rvwT96(Hy987Q51DP0GFrT{c)@8+I+;5@w;c8pf<P{GQYjG`CE{-s}i4_w9`9Tyjdm?pA9Mj01}EY*Y)!Kdk=y)lik+M0?jvZcA58F`nH~C$fK)xjD~-*_I{3N>Pl+`hdm31Un9atGl2Al0XiXXNJ3WAKlA2HrJfMQlqf>TDcosyrlj0Z+GQMlaQ7hu_8HrSMwI;pG*ZvEU7S5o%^nd>_8aBDR^SLCe>#QCYq{5pD7;WA&so^q+3)4e!u}RfTF55`Ky|82+bIqDZkqDKHL9C>~*6<nEe-Iu4plYy81x0(vNzzEo@|Z-SOl)%MFjbZiIo4y-q;DzZO+HM{Ac@KS)DN$BN$`m|>1PN`U&k*#rk&4<n+mhoa@MB~B5TdF$`*H$gV%a9u9K;%Vs>vaTf`_sHUpYUlt#DV<0Im)uMtPEYx-M=PWBBFZ?8)9&*M)nI|wa=s!fP3UPq^c4~PsYByF%JlbuV{&Sm&ya7qgc(hF9Xi;fEm7%L!*_!h3Ua)yqiNBBXlF<G@TJl3etVUX(Oxf@xr_r|G$CF6>M^G^gtfyOoeDGzgU?$kr;pmOKx<B6X+>M1&Yvu?9)<#g=QHu7g5P9O^>A^cv2Ay->Zcv}oL7EbNNJ1|$5v#?6a#CsYRj~w82HijlSrcw3NSO*z-UTx<tfq5==tkBPWsfz1fuCE*pu^9emiiZ0gv}fF-<FVX<;5o3E2IQjR@^*%#$C$e|Cdovz_UAe$N^sF$q%7cKjw=#s<*;<N%xaJZPQr;$b`5L2~ai*#`%`1~8!j7V~_~_luRk^?<FEuoe7?5{L#?FqaPBAIRHez#5$B)N#r3T;HBLuiP49Tzm}m^WckW0?3Wy6isxo^D@W#E22ORK?ePmEa#N1$k#M&yD-0YmLR_YA;Yqyq73*{pp*=;_d{L;$6VtH<YVH3T)676wIZ5-T%J^m!{Ok7aQC8d<B}#9CWXLnwmX}S0Md-9&lbwRG~LGcF{E|^!0yU2)(5gmLot}q3|4javH}Yv!$-xzr?aR|FR<I*`+~yKJ27Y3&17o%uY42P=uiu?HWFG;;?H2JjJf4e2?&%c9~3O(GH`Y(aM6ApX6`H|A$7$^qzL6EE5eBNa8ce8B{A=d$O+SsU+BgN#LW0tlMu;|gnoPOW=;j`Cf);1y?rj%b(_w*d0bv*N#^DWk17IKia6ql4O}qS=mxxg9eo)|0F@97V2||IJ7m{V#<LH=fFeCV{ZV#0LSJ*+60U@;oVTB+J5syZ-YOaIfqdg>fl2U0!P!aGj*K<#N1r(nPIZxeO-aQl%5#VtRp?k`OI?xih1^M;T>GS(IF5C&<l-+99z<|%=;NQo47kG7=nASsF{lzDa7kH2<#Xu84dJ`pctSx1v=eT|j!#?D&`1ynV(WO?-)-E}Z7Hz6OQNn(aq~F{Z`dqDRE)V?2KB3?ac$$x2(cVP_HHkn8JWn5i3Q)(_b5`L@IFfGLiKv69<I+wXAF5Jp~BAOi?ku_Bnb&Tm=i1rw&A;%Yy^X=D64r5rHl`2w}?1kb#R5hEzLLeV4Zv$5IQhI=AJHV)d&yB?{rX_lXQB%4rB4)Oj=b60bEvnBc$rdSq<gQ${?hJK;yzv5tzd+W%Vv)gLhGlrf{boC{8gt%by9siHlo`a}puIsyT$jYhJcPW|&fUl92N?GaVYQwe2jL^}OCZNZb*obBU@QwyN74H_57IABdP;fh|sa(eu)glku+<ZNb1-<1OS?*^S1C07g@cltH*DJ|!7T5Ql}9#OW<z$!1NRzSMK^ag*NE7l7oh10)CflM3c8yBbAJ@d~wXeK;p?u16hrF*u-Am}XSS2mxuJv1~hpwrRlb1}<0zb5Ab>7+5u>f+EJlfv5{E%tv4{mq;zc>W*nmFGJb!jxfo;^npe-Btu0llfd3sN45^$pEiyw>ReIY&!k_3mMgqWz-;aspfGU`26qnpw29BhvRF0|!`(NOVz@{Z*ze|ygG)#v_G%qfurDSeMKW9yEEvaei}6f?4l!<7l$1fakr$|I7^*6|{Fy*BbDLp|%c+_SR-h3^)@N9{6j%oUhTKB3$W4N==A#K@kFb}0)6~l%00h+W&t(A7iXrS>hWio##b*gArdgo5(?>WQr`m4Y)3Q2NFd=UB2tHj3Pc;mdM@WRqWKt2R2do5*=lI5chx#v4-Z)$8z@D(mI(COg9x*)E0$K0)fDj7bLGLQ^<V*Mk$%cKBXOoWW4X$hD<QN46Z*?*81A5AQ=IoD{8)@p^RgxrnN<{Ks?ti<UEkH7sBf&G-8b0!mB6!C@{e3WSo9f4&bQ;y#@XPH^v|wS<%Eu$Uvp$PCAegzcAPd?FkX(eP!QE26q3;JvhzRn!0$9Z9b*93S*Frr)g2Uw_@6+kXDGJ{oh*emxfk)yAotzb*CTe0iC{IETl=^hjqaNoV4=w!|G8IOnYtO1lh9cp(=f{WKUCh#{*|hEg;wtPG-WA(?4c<tVr`Z9}Wb;z;_~+mF`!B0ILlvzs)SPs-NG1AD&J`RH4qEA(z9gSfN7Hq(DX(^sWCZ>YxgyT+1E5%CI(0xI%_^8i+yC?vr1G?;w&?KwQMzZd_zb|lC>^@3K)X?b#KeNb^D=_FZ*ozQS`swSL)vx=G-64RRPEMy=fRJ@XZE_**14v56&_oO$%_2d>mX~fDodp#!EZfWquJj){kxJUNVwzXsT1o$f6V#`WVeXww>ryR|L-^deKJ~OTNd^zFE)G;-0j%I+X(YK0X1aZ$!<{tXN$ZLWZ3<De<%mGTg{D8#(G(8a!=SSlH8M(8R;Gpf|v9z_DtMgjIF*Dmew=w&x3kwj|ya~9IF^~fLEnC1vLW&91*Q`S04?`$>5Srgf@5-!<S@;oiadOko&EDDlFBIlr7f|;y4S-P&N1TQM)eWCZ0y~J_V`98tkiMj$C0d#4A+YNk(oyyEtm{3<RJaMD5uUgpzq|Vgb<oqUXoHKIXnp&Im<Ydblh=PK7JiaKs4w#c=dmXCo%u_nk5aW#KJqyegk^g><J9CyKiG>HlQ%6(EY(F31Tg{LoR{_dyf~DA65NREDk5-?{!YUxO7;(E;Zh52kI=wptb<W0Z!Q&KcmEX2EtU(oL!}b|zwy${oXwElLABIM!)}#<q!S38RI)-w8F%!KTekUP1vNBT<(L1Kl8xp;&QdWXHsqCxqB=v;AC){IN6J6r|D;;ipIe{<Bf+C_y`qf9N*lhglsUB{y-SeQ`!jrD+UIl2{@ZOScE^)^Ii#zEuJlz5g^)om<bInawOGriz+E0)|%dcDzJSZX6ZHTLe|dvF5?xhP<4N4QQsAZXix>j54od`5nLV8Q)5A_jo34cD~AgREB^2D*ziwQ(+U$!UjReAR%sT_&TT_%Un96YBn?O!M(G0XsK+(+y*7X1G(TxM%-VHk+#xGIvPn5A~=DD>DQzwQ|j;6{q2JYw>9|6o2LW4xSVZV$6Nib^<xiXXRbv9yJVNKyTvrD;hU*EfX`y?S~l4V(Ac!G$;0vs+fa2{_Afabl7xr_b1}uT*DO<De=er9WC@9-uIL1k+Y*dK$@|%36c@|uh2s8bj+GW*@Tt~lJ=_MMjzBSPM-}aR6DEAZ(8)A7EhghH@B!~d1R5@;j2J<qd5vwd)pzB@Tr%1f3E2`n{lvJej~FpmBhcN=EsIk6F&b_$z&~|iCW!ICCe|Fitw`C3;OqxT`7keIR`XQJK7gW&sutH*t4&DnZYt1tq0!aAjx3(TX%NE9s+(<ZySUEsk(5C1;X4l9%fIM1vR4*ml@coZ2B(G+_@}Jb(t6bl;r~G^yAeKkyzU0`-c4|MGk?m?;l@5kEeluP9HkJ=$)zrFg1A5dID|TAINkS4(<D+i{K%N20`sQCL2Z)4AFM=U<MLPH=HC*C&+v-^1^lF8+HW7K-m*URWI}b-uz?FSL-%ew!xaXmp1=zbI?yJwzVh0AbQ?Gn%OUOwT5NgLR%cZU-7|-Y8SE_(9_i|e4wLHT8wYQIS(BJ}fN=?8)DO2(iM6$9z9Ml)M_f`$Yog`XXdJ2M*;J5J^ds7B7AMIXiz^~mS<e~I6ui5B4E7&u(|Rt{++tY0WL3Rx^pkBx0bz)@mcLhQYi%GVoLE)B526(?zN(t2PC|~W^v0!-KEb}nK%RSSo|ugxq}+6m9#qm6h3Nxi;y-{h{s8jLSj^XK-VabB71VZ_rpIuB98j_ZroQN2KXBeiHBS-;%>48g3#uxyj?K~TQ|)a2`&BOtK=_K8A^kAPvp3LJVqupPez%3W1Qj~m&i8I#&(qCqaSYsQT(T?j`!@#w<F;RYUC=t29|d0_0I1g$&NfWgTY38%Na5>nzLmWifAbBXr_8wJm6Avmwt_w*Vheo3e6X2RZ}^NT_aGX{*@f`Fr(((EegcMFbwlO>mI<2ZL(1vNT>+^GHsVyfVJWncX)Tk5qjC}8InKOoFqgVH>D!((+(Kni*v3`|vzfNfzlk<}#GCge4Z3PP=aoVry}V}QlG%*OMLlY+W8<KD8mqNWpN=AfJc0t0p`h~V@ffjOI7mn)@itYQHJcD79z+}KZ!-+D3Z8mHm0ZTn1j$p6rhJ2b^Yvd|F<;a>f3^lSp|C&e&}9#cRjZ2;fh-?dMu@KYZb&!4jKGA)8OA%k>q#?wu4vl(BbB{l>~KTirxNU!MjJ2#zOpF{4SCM+Au~Qt0L>*eHkaCPdr}jG3NxV1+}SuIh^lmU)7GAIXHk<}I~u2M%Vk=WkYTXZ+pNh|!s=gbm-{wLg%R?t!b=u04j5&eL2{(=fb%IIB^?;h-A6c=WVw7u0N|N{H%QjgG>QssO@JhJeY)uBG)VEo6-(A0kg<+vz}6A&juP;v6kmIw20mixhm!W4ak#*lD{#`pV>0cEek~&^S*2P6v=ISEKM65U{xOJItLkyMequJ{zki;_7mu(L2!8+Y2`PlVSPh7MXvAB5mD_BSE(e7yY}BK8u7n3TN)@9KKGDEW)7v*iLF20-p>!0|Xib;~>w!DwGtOW=!vUDimP1w`2hf>A;LK4;fu^vRA9izm852P&WC{Gq&>!j26-B+?^QxMBF9SX(D%5&mmNjA5gr!FhY+PKiU*}K_Cr)8W$VOXb6CJsj+@#L3I-2dJt*uMzO`yFGxRej_o5^s4*;_){iUX2$P(iEv35O)nGI|!3#}C&%_yP^M<p<Isj@E$y&;V)Z4-1BD-#|~S%6aq^48k+*QMgWp;kif-`W2$p?ThwX?B!?MC1x7dh#eRRwGDkpq9YtNu0~NL<Sag5H47FD!bqrq9;?Aba+FWz5P=Mkr=&+?`TOhe8lZhHG4Z~4Bc%waMV$E^jSUCwa=e;K$*vB@^~g^NLoT>%cOxw46dn9UtG{=NtzT4UZ=h_4{a}K4pd=`t@uB761MV1Xw%>o)Nb24nK|~GRTN@)U8<PyDK4)&W4k&>HqVmHUdv`VSt%a$!cFyJ|%(|Vmyh=5cnnQ&&#iL>G?h4%&5a1@1_yczCTCoicc1Vf1<!$CAa#eiE$6HT1`rKT<BYf9g8`;~4OKl{{J1|i^&Gh@$?n%9npP{kQV0dC$9b{?OG4;Mb8&G^dFImw<GkjJ+I~S}%_GWBzquLvh*hYqa?H3&e9a$Ih6W^}6pGR>B^M!ZG%PqMV+Jt#8g6z?{ka@B826fW<62KMi7v3t&Q%T-IIGLbdE)^|9uNy22HZ>Pg4|sY~aCehi5v$zb5U@6@1Kr@9Vn}3vC9*|wkvg<iE2gcaT7#V~ud&S8!3bl84~L(bQeLcWDEU(G@F!&T+%C{SPN_7>mT+2WNKEc<+qjyv9U^_bP(<k<HH0;=b|_M7C!3i)s*W`k?XZNLz<ft|X+4wcU2MZ43)KHPHyR}*e_D_322JgB9#w4+*_Z}B?x&m_A!pHgJJ!K-Og2*_;pw)Op7Dc{Wk^853d!thb}P?H_R#^~EtbaW{mG>WuCqINFJD1e&xr>AcbTvun-#Kz_gZ~Vz^EC>f&qE9lKZ5UbeG9dW<&{CPLafj=NV#I2FQ5<Kk_IqU#}TDd|-<*ayTJ8W14I;ZrFlOXK)H|C4jgztD-ypT9*Yit7vbt=qM=M9TUM!#0Jvy)(HbI%`+G72RUu2=gr-i!Et>5Zodg0EqjbSj$HOl1@Jh6yR@NRv^$cF22#Wlp76@`V}*rhF`2HeTOTPTp}O0Dep_1NjA+ol3m~x&*_qVjJaqU-rYTZ~U~U~+<$d!m^<9Fo#G6VZeV2#^30H?WN%>3hvMX|s)eFokKA4>0t4N3=@#a3tI3*Aia(SD$J^wS_6pqqT&uiIHJDTBPi@V!r9}eoELdA!4rpN8~>jNAwXo$v2;6A@N>YDt^f1dv74jb6UI^>VMLUv&e2xto(AsM)=I6%X}T%ZLH)FQG(9pptWRvQHFA9zUy^9cBa`BNrLL+VS00G;MHDnsN^za%s?hq<uRj2{Wy28OjQ!fT$(q08G4t~dZi_Lg$@2aA@;xwi62Q|Y^QMxn63cp>&^R$h7($YY_*^XeT2ltU8WRAd)gE(ToStnV9C1Z;QTEb_DDu`30K3P}<TBXKvg-&VTA#u4L$-&}fdG1<oUI4s*J1O+*yKUb=SpfF>+VtteUe@}$(gl#3mAnMQFg(EKy?x7XI;;LIqRAM5Gx1N({wV9|p7qZ+n83nD@o^fZghT+fsP+)<)RdJ|-c6?cEx@q5>(+?bC#lkQ(l?l=?%rZ7BIFi92-pp$WiSH@XE)l`AR$OYQu3-9OZ&4~OmZi{!j2wN2>0o6S5Y|GKg$*0jTbbDTL5QV7+d+`9da0sK1-k$Wg5y$0;n@9zbZ<cCJEoeC1-<(&6;vHA8C9c;YwqX=e2JtnnzwDS4sD&F?}n|Q^cHJRLm<^gt46-G%U3Zc4t2Bew&ljL<)j|T6aGwxv*%*T)e*jhP42`Tlr^82s|2#Av88;rR2El!x0kxOirlYv&I_X%&xiM-Bhn5N4=pX`A`@F9Vnpvw6u6GuY5`42C{6#ZfWar0s2Go|-G2{#c_#v}kzmK3vVD|w<^93c7L&ZhMbGV09c^O~bNAzFVmD$?^#I1Jt|%~Pb+K9>(lx>ITxp5I`Z-AGc~Ir!t%md65zaU=Ky#)B(FtRaV5+v}4o4TkgMZEaH7JV51=9l{$77F=4k$QrMPoX*Qtz_^m%&4870WTDx1Uas28Xxf?u}=f*F|JwIg;&<G-|?w@E&tUd`mznnRz1TgvrOgA3XxG3QJg00Gc?pj*$|+GZF)VeVv0Gxcny_p%Nq+l7a8$pfGzD5<K@@24}{9eX6D|q!4et8sW|^Wq)x-qKG>4SEQV;B5rdBHcVDz-Om_$j)xa<O$wjI9QEu>(JM}syg26u!H@N>JQ+&Ul2C&Ad|J+*(SnyWm6!Ek26llCK7|g*rr6t`Wc`&;2pa0+kL=x3Ua+60848pt${$4#!EeO^+4=94m<HkR&0*yu$y)jb)G#^*Ffi6TuCKNXh^W80LGwk3bq2DcfyaX6wUila7O}K<90PNmz!9cyhAKviV^F_LD-}~K>UD||T+3TTV6N}$6qW7FkQ#<WiSv+m@zj=n62HbHxGo}-4neC|ny1B9iv?zi?Iqp+iZ{+fyPx^iR@C5I`(f?2)>|s2hQGs5TDGNc6VOB)xdbNAzN(+)iITpOSG2#<sYgrqH<;kFDXdNsR)>7Kw3YJQPgF~xfsyg$?Oj4e%{2`)MU~!)y!XJ(%u9h{2bh5rG1_9fOmRoKz%D$rpEBvkn<Fb4*2yfjUTAauS77)Qoe(&GBL$CfDGDph`!4eFnBJS4flQ+cBIGRkB<X!xcS-XBaak(nsuD@D0hV<=3`jV}0D2JuaeEfiCe!mX2hu$y@XUxyac8ZS#;GK2s~1byBa>A<5ZbNUk@=R*Ug6ruXfHG|P|lww0c{Fa!*^e|`l-)xNlv^m#dvC}p+YNo8(rVS!xp1N=$$iXP!gmyg{#i!gG)i5c3w?%bPRvgvbSCt-grlH(T+O^v<|h4OfI3g<Dw-`qIPyN3SQA%8LBJAd6$*UtgZx!dwi8qBK061BsNZqkMgZp=k+Yg7x-za_8lW`p^eIf5r+USw*xH%`dATZ!@{zPr8ng{X9_F)W!Rom=+@^c1y2h3DH6V)(yMDWm53$||A0%kE0kLM^TC7w0R>?kPCkeaj*c+w=G+`}O#Br*P_dnkU|R=nd>cVnPO9Hq`tps@`4k|JX8{bQ1X4)bZI*1SY+nb9>$nyNrT$W;COT@Olq$@I982EUJX-DJ5>%nt?^E%cCBbsR1L##vLkL<19;wbo$%Ohz4R*uwp>j(mrikJJ=aosuDE=fU+;qT9k{nAj;WRxBjj5UZwBTfzmsZ$_qfe;Ty%T(18v6UB%e-Pqlhg>4=*pz;(#xvIEhZkeDf5G>9mLi-9nJB&iSI6bMJPH~?1yO7x6K9LIeMVUz25=-@|MO0mE8ngekOtyr0vLdWs()?%7lMIr)@`}0M3j$6#m_gh?giV2OwUb`U+ceI!BB_;aFadO9|t`yhrd~Q`|hK!&(!-5~@6uWN%N`y_9)}2H+ZiE^3|bQ4m1q?x3upRer5dUW69%iPP>{uxqJsD+&G27O*MzoJMA9ArRuvo2B{=A7ao)NouN(7SjUDW%2<nVRNc1j`r$t>qiawdny*VKHEWL$s^y-KilP$!JCdlHkD%nn;O*lY>dloq3=utgyVY=W#BYIN4KFvY^COaSz`<{?G|nH=)F=Q7oB5q^<~*_1iz)t5vAzn)WhA-U@bn?Daf(1><JQ;@X<A-kp@!1x*5K#T?|-!{sX`P7C)S<E?DH$+vD*+AEgcqCP0})%$#ojSGbQv8H`qav=RU^qhmm#iZLm*$*$tqljZXq?>tn2pKj}h@Z-@1tu`OJc{g8ai!mHdKr!8fDgw$Ba1ugv{0W$H>C~5oaB2@o{wJmY=LoMEj$<&St=n($b0M?C0W}iD+6~h`Z8zAcOX(rvXJoTW^Zya^fNQu{%n>tA4%IMotzDu?Fh>Fu8txX0Oui&^$W}JuIzws*NNzxnDu!o(%W!D}aKg<VZ6F160Kch_X(U}8g$B(0>X(mk|1eH_$YuMMiV)=N5#5xvtf=AjLb(!>8cV$l-xsH6_;{aPIejYm;%@WTP8W~iEBkc_lG!d<%VUokPyKKCOp)<$+JG-bvsj5N7pszF&OqNa<a<0!jxl#M0D|BPA+AH*38wp5-(7NV`dCW%$|+LFlO65-zP?Le`_o!8Ub8Z(r_hRSbE9EUa#r0R#71QXDY$xkk+^Ky=S#+39p^7W(LtfDk1(a~_>Fo_MpSW|YJYDDZ94?pB*Pwu9q+?Oi+3LVy&mgZa7R7R^6X8p;~<^~;IApqW)bE4J}xr)Ds13;88fAoVW<=oTI;I;tg}``f<drp^s6f=s<aKrW3R|#ZBZ6e+TdUAKh%N%`jT0Z&em@z-Wo0R!-iq#)@VMg6-FadAhmO;%w$n1ha~nZJ-@pALDz0)+&GQbC+VjXXH@#RrfzzFEU6I%&^9Lh0enH1*A9Q-h?X!g;nPjDa-VDyLX`ri$c*y+`m9(%_l5CujBuG{FLfFk3KC~_|2!j8S-Ef#qY!rnH8@a<$7bLl)=ow2;S2;!Aid!rJ`hx1#00d!$&gnH6z!7<nh*H?dk<sI1oJAUHKlbDH7^Rqy)$2#9r_g#v37)~f{LL7wp;1pHtGxZYx0HuhfGAhGjd}8Uvx2OH!Tk@s$XhuvjM~aC)jdeH@nsMo|q3<TUmZT@P~uGU5fT|eJ6jn9jGS8;AaAPQNicy^m_Y$9RF>AfJ9f=&z{<VM~j{hKN%v)q}u-BiC5xO^>Ki&efV459pz*b6f1RYNSyQ=h7>4v-NazlZ<bJyl!^BVJ6XiW5KRJQIrCb_B*=C8IG4CCp3b<ot;ERPO(kz!>_jAd0lB&c;V3D>OksC1*@U5wHu<Qh*5qhNPQUEQMD<(_y6LYHXGeCq(Ke_(s&L7cZv(*Z!FP2Q+a>8G%IrR0HKYTGleDI9loouLbB-qHQ1o`N_;D;Mfg;Gkn3ama1zUSOw=hhJmav>7J*6Wnt0~=y&@EO$={{mOCEd(~TvZD@KC5zWmkom1ChjHsi94(Q?klv@Sz5k_cywV}0F4U7bcaR^#M^@$kM&3Nf1`r?=++-9`ya0jC3a@ozsZ8oTn*)%SgzGfoTw)AR}mH?64lHl2DP`XD*xmIL{+guus4o$kQ3I@2B*JuV)%Y76w5A7>YLr9gOM^sJPs<6%{>ONNJ%l6vIMnP?+34P-6*`rijMom8XI@4u@)Cjil9YD9wrz8$`kBkf4chu>f+laN696|t-&OMY@SBe-L)qeAmAtX$Ft1s!oXL5xetNyEwode|G2pKaEoz5<&0Pw$DJYLuL-nxWX|-UaHA`_!&+{((l7Mcx!Hr;bk^|9-6+DA%q?p<1R3h=6Gcp1osJdv0&@9*ziWh#_%uQ><X|})jHkLZ2@$Xpi79Xrw!Ukq?v7kQMGJxGcp*S6h5)E25rN^T$oj>T1C23qm#xd&sLv2L#)ICD*$YBpIK-%_Vy9V{V{L~9L=nWJeb9E&cW~J6qlraVUP6J#(o8^Rk|fr;ughw#deI6WZDf(a1#s`eN6EIx8fBzfDtaGOqOAlyc%2vDS1ohCcyd^K1Ex^8LF|G`_uhHyPF2GVHp42TZc&KwXkJ8qp|*}poT{xX{{K*8K%8q8Gfp#4Dl;s6^sL@?R<_G-8t!_TVw20T-<ULG35L3$Z}1D}6}1Q}nJ<w~qSZoCne*E5T|0Z+i@U+cDaiAEYcq3BYh>&IDvmU<1M4)aZpV{(HWjfiR<V^rGO1u5<W{%5R)I%a&@@L+!ZOW=PYmknTmki2rKQCyBX|Lph}7%A5#N4HL9AK)=|nGB!w5-D;&tvJrOo?4coy=rIIi8-G1mXT`D~19ftr*rmFK+4pn~){0CN|S-l{t(EK8~oo<IrAOXtivt2XVK*nOLAq?PxZ%Y1HW1_l&V%xN>%d@Ipd`n--mGXMpI@{(=pEieHfX{c!POn}2(0#H|5@M2riSDWnVle5M|#s0TMcVd)RK%&@oX|kr-4Muq*%r4c;0HW+4MQyKhT~4hu?J)<;CjrHX&2L7q^jsod>h~JNy2B-P{vSv5Z%1ec|Efjs5>umn7wEC83Mxz$Vdk7rl9d?HnAY<du*^%C8Ksxckqit2OF-3%GyhXIDCa6x?XZdU`tc%5HoeAI0MulY1dn%(4Db;m8nxpU_n?vQAxx7Q0wgvbizD^6hRTT+!<Fp+Fw=*t<UgnGaWEyAbyHfCS+LCyZAS5%J7R*vvxNUObt@oCN|P90FziIuQD;*#{c!!m9_U7uH{J>xLMQWt4|+LX+J-6@oDPv#v|hq@s80p-rO<X;I5r>JfV@=4q?WFImlXc|$2yofaUElzQ0n%~>HaUyl0~xucw<*pFyPRD;2+YO(4kfJ;|IXxFHtr{X|4Q)fXtSm23-POSc+30Dpd52ik$x>bO}x+OK+VD9R%d5;R`_5xPu#y;V)^+QkrA`m*8%BMae01btvwr86nBr#H)zjgaVzlbSHlMrT_mnTx9s<R5uHX;5I{F;KrW@dIU)>&)<(p^d}GjEYu^NfI5nWtV7cn2G1|Wob^D}LMWiGNA60I3`<lfP<8XdLzf)v5;M#<Ps2<?S9>f_DJ0WftjGX7mA8`uYGzfV0P$Q5x0DR4W@Ww#2Y_v<I>n((j^u)-)wB$`IP9w=q9no{1j6FS=Ta+L>$9~~L#hl><~d)OWr`jXyROh6ar%dj_m8*8_U#BA9qbs@7nR>tK2F6Op`9#wg5|TN`X#vN%1Yd|xDcb-oJXuOmjmX!M%hYje=BoJ-?GTj4N8r<5`}8gKue$gGWG6mM@>S277;hAbFyX1Q$v03m-S*FX=fs1+tgUDjI%3N4<=;MyeW5>#-l2_D4s3>{MMIg?d(TxD?`e_i~o^FIC?)LVT-at2m!zS?e)2-|Io~ti<Ee!iAt#~e3a-R5x(n5Zpsxc8ZlD!d0?Pu5fwBz17Zb*RYrKh?-ymPQnYt9D=>U2%`btagP(5>hp}UibQh)4jf*;4^v}ba8qpeaq$T7{IlTBHObWR2HQ^fvKFNe;E4AYzI(PE>vn|d6@c%G`dkFQa>s$l5*$F3ooM?3;fic%EBJqr+FQWM*sW0qp4w%IB=L@drx{HyKuDxzn+K2}Fv>G=3vKQst2~2nQUA*MT=Zy`>_FGCHQs`zBH`2BZ^umsVpAd_+tRV<+f2|Edn07C~`;7u;vh}rq4hwK>9QV3Oe+7VYx||ul%n&9aEr8>e9f<ZDUx>|SDJ4WF<qrBGfAI06#r@!v!{<F()i<{c$B6yQXKxc{ISsIJEixt`%6DVY-h+hR#%mjZ>4K!CECRu^Ah+V};V2M;`9TXqc>Z~i?S`^HvmG2-QkoEeTH}Ml#w0#IXG8=VVg%*9S^T3XKDx*dfL3**biG5{%S$DUg3$VmwtG&Xx>s+&?CDgQ4M8EQDfA{}5th#cL|`z%!CXwx{0)4}VNyVX<kDtBGQ>c@soxCjf23ebeSj<oM#HOy$TB2C2Ra-IL9r-toDZe?|EIYedUb*P{~iU&6D&@y4Heu?BxU&a8+#2A0hRI@4<|3Epqgwn_mh^_DppUSYl~d68~D>%){?er<m@5_P_?6zmQV0^F5%p1!^q}kIma%@yB8N!%D*;2sHpqbWRdSgu$4AOZ-CvX7Qn0$Pbfrak#@)E8e^Q8C9F-J-j^6nq<=6X)Ms^^`9TXew<d61h$h*r>M1O+mWYY(5QWynRjOp`(1kr-IR!EEjW183Ok|ZP`Ht04K!bBhgOUe80TJ9OM-kmfO0lFZ;m1TMYYCR%8EcI=D&|UG>o~&(VKE|$8M-ueym^FF&fLGv1>kbd7HurCP?6^ah<}r;O;hSD<L6n-xnLz{>BWIt!$Qt%=oBAkR$V{4Ty$ciR%wta^g@|v;l6OxOEw^A{rg=?c{(obd_&RlU8!5AQY5sXAfvJQ01U?hV8RGQ4>UQOgY|PiHyu3{ALA(K?ya-gHhP0oPhc0y2^to%&UGOmXvf$v)gapW!$}RO$`e>4#6FXSjN5D4-pB0{BY4%=31Yg+NfAnls7cqxFJPt#xj9dj^6_0yo@nl2syvYLy^QeL)lc?tOhFNW$mQS?7ax%}y<Uy7xB&1ueD;Q&+7P?64%?_=%2GnjBBN=}c~g2h`Y13%xDyuk%J21xd82eLc(35a-ztWXOF{1iD*q_KyR6T1!hB(l-Q6vkMD5HjbL?6~!SgW?qjSKuw7La7vl2B>0e7K4^ohgQJw#yO7@xh=tUjS>`Z7IG*tk3tpK`8<m<d!TNgE#qp}24iW4zq76&nav&Mi#eHFkw-+;lduO|hku{m9UErobqfiPm{Et2;})gFK7|%fqun4?6X-4r3&+uh{3t$uf9Jr5QmA`~o$k2S^yBZ5mE-e2Ld82+T~4#yiQ71!~Oc6JA#-!l4yaXfUCjT!!r;oMaHKfs*q&C96#YYKKW$X4SawESQY_zOk|l@w&c`a0TvVAJk+rA0AH#T($wukgjV{01fXX3imF`5WJO|X%P81!=m6e@-0WQGqN>&`lbQnZ^RS-CCWaV!>Nl9c~UYC=k=6PZ5+4d9ATvX(ha2LZQ++Xc;+(3hBE~sn`TVh47qsZ5ZQO3pX=;2m)niHXf1FFU35uf6`ED}Y-ZVk9utEW?TEDL*J#^N3s;$n!-Y1>tWPE^WYm^m<%@u)pDTemAeYVIv7{0h1o8E7rZb=cJrUrMAF<w<1xfxV_Vf*H3M$q@aGC&=0wJqU6sb7havj2)>mW;3rK<3jMWFm+O5TC12Z_SQUhWYAi`Ocq8F}{N!}m2`W;$2)m0yP}R_G*spBS*+y}+`l$H&dm)9$j;4*z&-Fwilz$Uw4&Qkhmj24EVj^JAet8J1z1Sg`oOGZh>D6DVckY8*EvKf2=scfv9ztMvgw3{zT>z>B4e4lP|B>-LNL?$@q*p-lxHX-w~M<iC6{6w0qsi$9~WQ)I?QlGz6mn|8rPFnD4_7m~2ke;L_FHuI~)SmuX7_-qxYLjl*XGr%RpjI^I~k08*N(#XK0mji%-Ceghz2SI}&U&XPJ1&7_*Aa>c&Oovi!VTKuk39=HCPi?P(2(esZgj^;yu%J_7e-yw*ha4ESH>ovW>L~YT(yvSWg8l<&Wa}Gv9AfpAy(538IwB-rQCW2<oL}SlsV|oj_xXzsLsNMUQTR)9T;NL1^3(#kHg1djE)j5``vd(y`-7zt>eXiK1()B)lRipSR9}5VnPwLc1Qck+-8^yQwk&io-|VOXIOmc;%%znkt&JY?5PJO;gZW|ux!Ui~J2QRq!4U&VTEq{M=|-z{=w29^RYW*2AEZrChY|+v8bwQd`{S0fh-3Azzc%E<RDla43<e(%KoT`)LG7CRml(7PZEcAU=jmwy=iiW=$iYP`{pR6`?OovjYQW9l8_9Q#V)NQ7!{G0P@R0s!;VUUzn{r&BkKt}#9!h4Ui25c{7>}d(>(Pk>M^dwzD{q+GflVG>^fh|sKn$VGn`1a4@Q-6{M<Ijgd+Z87+%`9mL=GMz>v;;&e*L&mTGq$&$s~I+BE;--$@eiSk;=p&+zU-?iXcbx)q~i<Ro)%*Qmoy{4m{rNCuIhwkQO-8f{36E4Aepbs@)tVGw_OPbIia?B0dhiF!z(lqhKI&n5F>0i9>)VsQ>?Geu3PwA|g^dwuST{{a~BOR&aPBE&_D|I072}(np?QvrAG-5=~}F>gS%6`*MEFDC%FPfSv+sh+L?xue-#Xts@Zl<_tpdqAY9AQ&qh=e8r!syK<UZBwg=P2IZtisgQ5qJc5WM8X5_R#Pf=p321^d;h|q@>FcsZ+WvO>H`8ygtpC~BlrxoEYfH~mmdc<7FwyPa9Qi$0nK^sAv;FbaGP0UrtQn$mA$02l(#ot2*$_9#fnziPhzHt;un!ut3g7Tpr=&;42h;wkMWzV5l)UTWT=GGe*YF~+Njw*|sigkZiY<GwZEn`x{mKwqw|*f_>-v>UB67>Xvio&Y74aezFkGJH+?}+or{*?oP0a`+?YeuJ@jI1x`NOfxg?L(C1_+PDLr{oP=F^mv<rOK{ewG>OzNg_dRb^SAT>3P7bwD8vkVZzd!SQTxR2J*oZ0AW>D(d3dfH)>V6P^i>V__QD&Lkgc>un>I?F(v{pUM+XeRb-bEZO&F1X^=B6E&IkO4<c*fi5adq@E@(IVMqHdv=@=L_~er^Dq5KHg$_D;i*#7?p|1EumEa$b7wpKRCK&pl_mC4R+}$>Zi>w$X0Ds=Bh~g*fHYXQ23{~@HFYj7R636)^y^wKFK-z|TI%gjx9yl&87kx+9b)xd;6?Nz*0Q8P#K(maar{g;$DT=g3R9rUwVIIA{g&w@PUi-X){h1jnys>;t4duH{ip0IhdmC5hE;+3_RXR0<G1U##b)ZkK~_c;6e{Sf&6Hg-TR{%lhELB{+_)&`U0_B5=7a;N0a6Eu5W=Z>9IObBuA{+F833nOdD*!vOp~{<O-tp$9UKW$nV?+5-@OBA<R@cq0t6Nep^KV)8GQ{LEgkYd)XrVEhWAPJ_6~#P{i*_&CXD3fwEB>Ux=cB;P%&AUkie#Clw+~1HV+_lL_nwx2o&%^c+XN@TtpO)g#%$A%0h}Pu$ds~;e-+dI)|AcK%uiTa1|d`GnxkDF@_N-OoV|LCBX_(K#B|W9v)aIB1?nAz-t->4i*?7@Pq)3>UeK~!~39^9V$<S1f*0(MusJVC4z$%7FiKFuYy5wI1*}kK!!&j2_%5<R9oOS6)B7d2D;Qp#OsVup=6fj;o&L9_~2+{8X{0J7Lg7F;cFU518G=&uL1Hf(clRYSz5ijX=@ZXG|@xA!K2t`!+Vg|fWe+!0p<EhU`gxCM2>Q9q8yo4-=#vcVL6UDhbU+`D(@*Oiv`s~p?Zz;9@Ov&Q4(Mv1&{#v6gFt-Km`s@q2=)`8pOnn)It*z4N!$+<5hql4o4~FL?&1)4i5zmk3|L2z>$!KM=}S@0o=fJEN_DY6$1x06BZVT2ycBAUWJvZus8}}8YGZW>{^+&t}<P~Pse_m)HT&5>f5>;+2@wZpNp<4$JlE|lH|89XW8nUZg0!h6p}8p=Gt;u|2Ede6PqbfcD+%ZF?8XLnxyHgW2s!D{6~s1O`q?!xwd_O#k(*NM%!`;HG^kE)txUEp|*3bmYNMOwG^n4Wxi7sX`9?3h=KA(#STAG__$1|Ud-XhHsCz%43q&rhz9UM0`IPlmn|yJs5OUM%_08@U9j7YT>Ey3s*`1;RyF4mJ^QJ+i@Y%~9%blR)wjgX<O#*O<<`~7I%^Eo>+rc;Al{!Gg_7vhHM-x3UG6^=&NeD9ESAdiEFs6zv1LfHDy~D>l)G|0HMhI=!pT~?qx`cC#tL27^E06=bEQk<ObK0v%haUYPwiA4k|a5GF4Cr*Qc};L2Z|)Pef#BZU1n{+xQ*#1ujUryyotd9B(&P$-#>Y4=80p+-yxACrPqIw*hGp<zP0mCR(HM<H{@rnV?ndQf&vFj%^um$+;MKBx^DQcW%6orL-pO?=(qp9SM@jSwyhZC;##p}-p^$l=mP~x+InYmcGsRzOUJMlHLY@q@ThJ~TqsTCjV{O<;l$%RRaCgu#Z7f{z3qzX66O9%RaNu{BXUg9ZDQuh#SBVdm(uaFXk0XgL>>4b9!hW{BSD3}Os10I&~7tL(^{KF+=Rj?6s9<J{*E`|Vljr117-Dq!+=ulD`Fl&85!)#F;2q-1_CY2gJ4sSs)R;;<yCw3-%=r4iuyvV6zw=C^d2~ilN+K^OjQ+>N3lD~t@h;W2KOo8qo8+g7UXP{>)PVs55z2>gwO@aB!uE=&^k}9=jt~dL_<J8NHW?S)p?QeGns`cS)H4jPO`BV(N}G4lCI*bb&Nz*(kr8ONylRVC5$*gQ4|yu4n(8NW#UnI@H7)UQ+X@;17^W&9xxu{_ha}#VX>%~58SV#5@?|S*arz24iGG$^BgQJ7Q6@qT1c4)#1_Cm24i4gFcpjhsHxETGv-xX_O`O2BDze)&|_7S%%90rl5k3?9JmtF<yL93+S}ZkdmcvyB~6uFX6u#|)pblAvSRd^YUZ`BWrOi-t_X4*KjH|rSG%vfUz*M_!({qqMvsTp2UWSbE2>bqT#z&Sa;B@AF2aa{;@nm4XXcJTU!jEc?OyG@T4U=SVuCT9k^l!9#iYrm>sZI){4CaS|0=w<;DLw%62+IYuUufj0Z-v+%gxVT#zjZg2O@e^-8Xj)_ghvqGMNqw3-5tBOeQ=fWhv?+O<L!+%n?aTCKA(L$DeH(_cLeNB!ttBr4q?ZSad1#r#rUREo=Q>>D}0pn0Q{03z7x(O!v*ztv}0!H$a7DS+Xe_U70TW>+^1+GA?r&tvmFGS!dn(D1b%j+{zXZFp)eM91xkn<u=c3PTTim|5rafYHrt>vm=v<_3BDr$W7aMQvbazmA#%xDEx^nIl|^{-{nBAT~kWA3#yLh>+TvQmU_AMqq-<>vrR<BzMHilY!pEeA~5IBBPh0<44L;-gWg7`u3V!-e$;IWv)1pfy4tJ|J}a{3)$V$d3y%jfK4LhKYR4AD83Y5JdUGNe=z49%;)`jCfRl-8E5Ui3F)TBzYm{`RP7-O6x2^Buo-Iv}>=2}`*ls>2F_B`NM+16YPnBYz#8@g%F_;*ZsSUlD`Jpgsv0w|B)~M9BNlvT+Jpi*X02~^ViR8g>G!_dZb<}-?AxW0Y4`stxDI64G5o8%@2tq&#00s~M00;nquRDZg3tvZ{=HM41_l;sX)gp_gF{u{1kgZs{u$&0yDNCPeD%mE=ssh|P)7S|3O}sf6D&*;da6O(WBrsXTP(!s*1VL8qSq;-(3#$R{3zrEUjo4jmn>Jw684i#UG>dgrEew||wSIV3C$BavRm47)i)G1HHBGmdRAM9g^<zc#d?ks;#<5qmg?J7*alHMTtue$;+wYJ;e_*7=MAQzu3dE5MSZMj6NKlQa(<LH_RIz_(FJB^5{}fA@>T6X<q0houE>}sU#bs&cSPED-Z`N`_2?EEem@3q~alR10%aW!-2zymT$Z<H=RmXCR!Bz)w+@UZo4NX7U2UzE>l+5BHTcnUBvjfs3yDt{*V90*QbQz7{8n%)#F^H6RLdJXicjAzV1|kc>vuM;%zt~7v&@{ZSI$3N~OgimK=`_X8G4NRdJp7ywpzOlku&RHL|7S&XByU`^VfFizg+==Ug#x%QN%h*|_>;G4)vNh7X|l@F+71d&9vOUxW>z`f%&N-yw-A>1<n4_=kZwKFuU)<PO#2Y+P!c-tmk-SNYx7%}lI!|MDbu!n(j~4oasIAe0&3<xeSqONg2%c+sS33eqRL=>f)bJT#Ktb$&dhUwgy&^ZCHXd-50fd?7)PUJQ_MR|_2oU7#Fnb)7~-J&x6c-H8qdz;PDm6AB3^yv{JWK8DV-sKrvo|Kr@UL75FllUY0_~Wh=pzI1|85(rbtZ%RuPnq2PFZO>H~)Aw~_eomN`S9b=CU)`ElBv(%L?LsnY?<W%FXTH(&7{ruhI075XGX58TG>N8KoDOlD*;-y3&<9Ga5oBezTmm<&Sv2hHH$Kto1Yt5%reC!&zVx79Y=>pz(^DZa)zWyM!$bWo4tHQ7)!d(YYpP2a{Oxc1{&PQKdnF&S^&J^kG!F(6B0rB}TR#<v1G0Bee5pcW%COFvDYzAA&Azm}opnY#gsu=h2Jv-%SiT$Bi$3ABALUctM6rWLLH;aES(_ySvS!moL1E{mc#VJ4wcZj9Oow^?~(5Dp`7<%2#H0B+sqjnJ+Cra&kvcrlz}^g4P({I>wav!fNRhO!$Yiu@=^x9&YGx3tC!g$TYLDn-QjNUbpbMqTisEDhn#3(FyVI7uQVO;RMi&*PJ3WcxKJ;1Cm&piccb!=edKoO!ngt9pZQe4l%54&9tUbSZHdmlHxdt7^edBan#(pVJ_(kaIo3Pb@v?2$_1n`wZmqsC(znBsUw$e$Cj@*)BgUQ#~%l`RF#S2%cwH3QdcpLcgfyvWv(Kq=KKijU{I|6e;NI-lR|)xcta4qIERtN_7wZzG7-1i8Y3)RR<T+wkVuZ@uG&gj?Y!zDATCW@W(Zm=L-2^RtL!HyRiv9byGrD)eeQ@2G`F9-?A|Jn&X3xPvAfOF!N`DHezOpN!%CgvfdG8_fG@h$Df4PSRsgC?BGwy80=0<R^Sa%66u~vzN?s!?k4erkhtk&l3X!@n#j$K90JO=Ki`&<$w#)VF!5Ch%t*NMr`&UcXnaf&j(YwVq*x4c6mjx*QkK(I7nvHZP9C7k05@?usX$OX0p}Kd)|jwMYevl)P^0iejzSviLs^of`b{G6zr#5T|IqAxDR_aE<Q+?D$F=JEn1<5O2Be{sTi7FLCNRf#3SPpoI?KB@w%4w!0m7|fUas4*^d^a0h<(1J!w7D>mvP|~Fm{U;wi3eWrsO7;D=WL36mt>lqdB%7Q*$S8`uL2_*NFl4yS_JMe-au~@}zF)9njz7TVl;gcoq^^NSsqjxd65Sg^4zk4>$+VbNotIUup0}lGEtv-RU?u!f4EfZZR8bzF3cKI{;_&1@rN37qLaz8Y90srmeh{SdEa`okmijqNgwzfwY`rlcdwnF-EI&-RDuKK1aRauBpVKuDLO@(liSGjGo1)*P{4foJtsMyAutAj-By4<`zeh`h7WQ7kcO<Rc`6tut9jFWu@)i^X7AOTYK$r(2LBmT6ulH+>6S}YUZdpXlhBwdRMsozD}@Xo5y;ApX1N7U#6z7J`?55?}^eV$`9>RN{yW{r<CuuQPl>$%y_L0;}aivyt`5an}r;wKzl`JtJXFXcE~^HSbZ~#;2H;R0#fG*5lKAG8UZVHxrG#_<s?FcomJk7O!^030ov5{t!#)hLu0L-3)WMy(Ts&dD4}CZ9AN0BT?qjz7r^q_P(q6&cMeS0*ibU7MHVAO4NRTh<2)TR$ho6Ekife|plb!apKSRWJ_NOAk$918O}>!hUqYh@6|+cXa3EB;Z&(yGf4Di=M+f;Cxq~s?&f8iKw$p{4j(%_`y}_>}h}5Y!H3x=3;Y)10hsZ%B+<1w|T($8kayUZ^x1#zWDX)y@k0S}c>Qc||ldw>y^r=?D8e#eQx`fwsL{E)Ocp}B3sx>Lp9;L5H+EO3{$rBhW;IOFkep9JcKjmM1l*RuVXY)2R4EIuUy<o*4*BHvS9mgNIY2t!xV`z!umr+UIx(pKIK^vH-ur-RkWo_;J!)6y6D+4j2i@S`&R(x-y27%&^>M@dl*l;NGROfw^4A};^A7~dSN!sf|_D?u<P%}3YXTBIpM~G(A6~Xc=RYajm*bskR9kFBTog#ujKlL%dq7yH#wkr<wssd~R@{HB6eB=wLYnNg@v?bi_7-_V)B>Uv6XXA8nnS&ZH0Yj^Drb(8OCX7+(p-!S&3RLgYpDTBA^*7-x;J=p)nbJ6Q|Kz1QI_@JqNuK>8k6i(*c(xnWWnCS_2nUH%_DMSaH*LY!ATx?sX>=6K!}c2ZJE`-`r$!HuOmOrF0bZip3I#1cCGTS+Kk|fBTzHPiq(z_*9N-EiWL&1sh;+cm<c1H3CL>SQrV|qYtvqA-KF--JRAv*g@#Dt&wvg4kE=f5pcP6m2f#Ji3=SPF>+zZU2J*(%THA)sz38=xznn?q-+sKC8eM9V~g!mVJku0p@S^n`2fxQ)kRws0>yv`jbZsY(|$xCZ^X*@Q=wDn-t@2wUp4ES@|e`){OQ7h8u@@ZggR=I0ynDSZnET~AP&<1@Uqs#d+o0?(M^s1l3lfMt`)p`7F!NZUDtq5&$x{=GIsH%mkq_!2fJ5ApglCrjgm36z$iF+&Yl-{r@k#UiYZL7)bz#f|=(1Rrhu&5M%E;}wAPL5lefCLL(#U2OagP-iuO2sk@jZsasF8}VV;}l+2*o6ofeMnQbYrNPcXd7plkV8N<<6p*vf!(N-M^!&tQ6ULI+>P~w7l3y6d`{u_7@la{aMXIZk+Jo25H@`sD{l=2l9AM<eFJhHdDnIxr@qvnj0QG_9O!dK=ed`P^P~+s9y_1{D?-=`UM0ShIkHAx@<j|RCrx=f9U|XPqON0A0&)|Nok34gOm|^<^(o`{vFr4cCEGa-qxnvrG!f+IcS_~SI4JU1E+=-Xo+1pKp~^U5eBB^u1FQbcp(jLY6oKM&m-evy>`0p3edBn72)AvcawFY0>3BzYaXZjr<bklezc~pEE+02K!{SvVrLBHijl|ms;aC#rZ9v!*Nfaa^>1rqP7?{iVA15A49(II%Cbk;i@^N4&*~+2+{&)Z+9CbrTVR1HY0mf97;#74Lvav5k!*6#dIsrf$vdpC^2!B-&J29~1`*Z&gEx^^zQJe3OA`npJY%J~=*9?uK=94!CIi)!20a<z1O5|o)A(jb96e`X*XrDFFn5Zabm^=w9@<$bIol(k1rUO09$n)3qdz^P#CiPG_>}rk392NmLm~h?ZrasV?4E5TMHwf_OjLm`>hL9>Yme=|>Yp5F{Fip)&_-gP4o5jCaN0!A?ymvI%`fLz*fEbw2blQ5yF5tCd;YRfIE)~<N^!&7_pMx%paU92_gB%#jY`C7&%Gn#Q2kiyzq?#^$trz2#j{#MB>bh!Ns{>xV(D$@oiXK$~V;ux+7^e(|to}7G3>0JN>1ZTgjrzG89>P{E$T=*V@0;Gz4bJJ*8S{cfxztOBbTy9!Ng~6DB2m@&(I*ybj29^tq~Ru}``?Q}EmC%-6)r%3ZAhra?SoK`Ig!s-3VHkY6$#OvD^H$#=?J=2GkI$njp<}(WKqFajgRFwW1UXz&0}^8|Atwc&~8w9?2y5zM=cHceSy|LED&r&h8P8qOwEHr3bgM(OVLLa%2pfE3n2~zz>bSGx{SO^*T7JinaphnxxwFt{YV9apJa|SF%9TU8GZkSHW}({{aR}!J}Ko|8#w9o9m|QsBEadgQ75t1i!13=wlS=+={<yT$1&6+EV8<pf$C6;S+3vCRjwii8<<N76)hS1Wb`%=ReYpUMuBlzc0<WHr+b7Rg5%p-8H5HhrSLYY4F9*M#fHfZ=3t|dm5BNuZqrVufLe7GPs1SBXdUe@?B*i8o<1?)z@-t9N}cv)U59GbM10r^M&hOT()KpvB#juqf;U{%<g8H(N*vw8E?P6i7FU&b)RCb2gT#qz%2;s5s0n9gGc(-Ye>Mtg9h`1;P`Q3$Y2*Y}<H|wYb$_7QJw?)t8W;%@>0^)kL!3k%kN517v&MjRk#eDF{bBIKceOr8eFM%$a@`liX7uDUu47a?E;O#6A_+^SW5Fs{vH%0G*ei6oY;_m?6XfcPN|bSGlJo9hm)n6;m~@6ZG|~k*u6-B4*+b9&@PGv6;KF9JKH8p4!_~u#3t?_ERxXL-Cn4)9=x>k#lsaY7yLR}I%6WTlE|}G1bE`pLGOh%oM?_;Q=&56Uf(!p0N&{KUg(;qsCtOVd7k%cdedn<aXxsq`x6}UJkOlKbf!@Z<lf6Xp3JpMk=>8{k!2_8!L*x8ix9G9y#1{Q_RDmRj)2^+A`Cq!br~$_r*liD|S}ag@1;Rp(@Rf*Osw)-<yAYC5{!SoLj~X-^uY#2vj8v+)dY}?>XYU|e_&1nKmmdUJnoC2)=yR<(#EEb3G!-Sm3XBN8V3+gbOtmtlLc<(Wl-;%pQH0(&0b-CvIM(DyrhQ6U`Ns~nL=|9&FUzmMFt~lDw|yY6ydL=-8MZ$zwZX7wEan%~YsA|pc0sCc__8#VeP0N)ZfWd(oH=qK&}ACD$Rgq?ib%&^PWdzRt}I!?c}{mFL`%LQW;tfiB`**np}8k=Z!_&qft`9p1#uP`8wlA68U}_&2sXOy7h-M=?8kb9O?5-rr*$LLj@15i;oY;0fK%ApHQInsXa`4(wUe_!kinb9MAjEorWx%$C6pLB_{cGy^lSbMoj;Y}I-);GYff8jo@zs&ipY1PPnyN*`?yH$VE<gEPIoca#48z8;+nISSXM)UgzrT3)}`lOEpUbF|Isx%u_Edu<YxQ+O8pe}bCU}d&E-21w|X<03kqu->(SP0{wGj02(}l;yd1g_PQB~H0b5o5U%k-8)zXT~=N*f5*Ac#1PBTW>$5|krXW^F&LQJVSlX_Nwo0d?eK&OuptO0^x6T5$H@{AX7mY3CIUd!p-`agvk59A3<saGaV7oRy=ZaCFhrmIJ$_--z?F3Z?$yDphc7!$5DzXwo98dZ=kdZS@@*_@c36-}%0`py$wTN`DVv{t%PkgyDHg&MJi(lKwH$s$%5q{~lgB;sqsSM3?Krg~q}b58Iq7Y+;;ly3=BsNFA#B}%LA)Y_!P#x2_y<Yj8(m3iiD7>0Q0`!2KJY1v-@ho1fuJ}4~OYA)D|!ixEvQ%8IJs#mh61-xKZ4+ktORI&A7aQO`)R|HB$_<cM}l0m(#aP1QFI6}$No`FFzFj@3m@jrag0vEEYVVg?Ym=T3p6oLS`!aNQ4FEi?toY#QZcE_3bm*oLgU@Vf-v=)In)f>wl^I7!)HQxMkUcjMlAm2*S9J-*|5~L-YQ5B@|Zvfx$r(NeW4<}vR6x=Z{;6H6Uxq%02X)_e)WW5nxVukSZ=>CvJ%k#S)`??C0KhKzN?~{iumN7`7&ACysd<E^V?40TrxniSKY@?@QV}oH^D|nB3`Wt-HYh(M`w$U@-Kzmry-CFySa!1GwV+5acQeyu0rBeH%=HggYg@SFTL-2zm+APXHy~tvxr@nIX{gvo<dpZ=>H)&*^QOt(m<`1K97*;?!&k^`xxMV06(ujaLny6asS;lXEpg}OeAJlqEK1c~rf1+6U?tQ`An`2luqc4)PNLedfNr@ri`(H99O3;oLSVXU$OPKV*To%>d4s(Zg+A!!`9D;U#l%Q8Alp(k<(rTmtu*1L-&I_B|8W%=PFbhDV9N!n}(6jze?AeAeVDD<E#i}5<*|>EklI9(K1?MWD)oyW$ul<g7b&0__-!AFoI;>UzY&^YPgR~#*fpXG3N$YRSV#e}$1zrs$ay|Q93+;dzjB<?*0;opq2$9Q6M$h0cINfgg)meiPMU?^mB^ZY2@h}7G=1l9fPM8}vg<4L8_%|%!d1cVdjK*DHr&-0rSnzueM_@}(+j@*6RgE&2t;Q?wSuw2ucws#`-4zC;1+7)8ldo-FSQ;H~-dP9aIj^_{ig9IH>W>r*7KX+gwbsAxviszc;7mY5>K5o6`aWgag|D#{i$>)67WE#<o%x>G;6xC=hOPX-03eT=ZXkHLgy5gQXgCdGEDZS`mA9aX1uC^kiQz~Rk#O$1qyk%Hm#lP$VIu5TF&x6H_e1wwNBMBkbm4XlD~o;WO5E(-YcM849vVGJ9<h8GGe6UlfB*Mz;LoXp@R72|^Qhalrg8$9LeJtuv}`t%WD=<VW|g61!d&yjpn?-AqNgD^RTYlXZ}rRqr_#iTMRPAGJN%9_rZNrGLy1*h7o#p8Xf#{R6W}h|S?c)-)m^-$(-1X+<p6{vE<6-0=77CD<kY5uH~zKf@iKhO8IDw5y89^`B?RqOfLAm$@K1P;aKN`aC@>UarA^R@J;jm6zNs9-h16?WI%3Xmsnd!kN^W|4%k~O`{CxJ>zCM=>cdky9P;3x2*`CGd$>!`BoiOqfPO#<~q!GX%#Td8XQBCP@vE#3Sr*d=voF?`gz!CojF$^ndV9MKqd;vcF9=ObsFkHDaV>Dv+Y;jM-a*!@^aBWmG5ETZbRxr&IAAMfstuRJK_^?XZa*8?i5Ek1L5fS!rLY*LJcL;5?u{{Dn%A97~9d;pxnpohHR@Dcu`&;n%<$ml3l1W5@c&bJh{&OeC`Le`R0_|;i5b1FOqaNPi0F;U_X10~QRpvhH5u=F#3yUy7H6(J+8Bn7T_D%<nbe1tx{StR6VW4@)eOiebh|DdetvWZhq)Gw$3-^Y-XynCO?TWI`r&oWbl6`(Xp@GL65#an>0>+{H@vL@>E6`qn;J%&{+IS`Mc@(wJb|Ap+xP&$A94i9CnB*5XV7&;k;y<c2%1`<<OPH=t3G^(PHs8TUjE4Mpw73lx$!Tl=D)|TZy+%#LZhd@+sL{yZMhft#{)nQx8+S~GsPkKu+aM?b#i)U9vQ8}s%c#<{Vfn=K4p2(!cGDoy;W#M?b{gR>$hwPzHc982ctQncivUv0@o3Nc%sT&<)NzOTXbW6Ip8GFy5IFgcU@PJBAIw%Un}-{wHi|8mR-C&+KnSi20)`cXD5XsOf|rUR&{;4W*b3r+(?GRmI6&%+9#u>}OJC;b5jR(*uXq6&>1RXe0f1$T_jE{NyS6-8*3q4K4G5eT&DC9Liq>RpIJfz9H0Ce&MfIB5*Ntz*)WaXx)zaaB*#Mq3aRmIU$;8SsyfzKWUv7~$-aNPYtc7?)SPK*ghVzJs*iw%Zz|`~*vhsO-%@GY3+8_OGnNYCBRZqM*PcNr_Fd%kCpsC5$w)m0k#{C1oR`!FDip~&@KExp2%n)vBka7JS#n?Lf*c=bxeclpHVnixaO;a~p>YpBe&Z~vN(CfyzHV@#Zy5L}%618Tt{c-MD6LQSq_Q0bnT}~}nJ!9FQtF9IY#Ok>B-k%q)cZkDw`o!)~csDT>NA<b}!&a+3&VPUK+iDf_sXo*)YY!_;fJ=uos+rwohtiNhG~s50NSop;W_@x)Q1&q8;@fS_8SO5W#p=>TK<ppFo``eN2y(<TzgqmNfUas+#!u<pwpI)@VmVd!leJzfIb3x5rTG#DQEdA4iMdN;a;P~R?Z(K2k4Wh}L;3|Mi!iSjgXz<EB3M<gG%5g_)OE!6r+x~`x}gUmq2@WU65vQpRyF<J_Q<V{9F71Ihn9iZ!Z|$sw`M`t1-2*a;%dkm5~N%Z-K<u|Din`|^<fpmH++9kaqHNbXHMYyM2Y&LU28F6kb1M1m#T1of}9>P(J<=F;SbQ0I+9gZ_H_`?LF5VOC6xpJl{RXWFzqvKoXmb^kaQK-n8FEUiu__}ZMOai?X10>x=thdw8>>M$^coox;_#CGInx1b}~n9gJ3n?mnrps|F}JjihF)H@yMm(Yc|%72e?<jayy9&%Vf9~V<*zy3vbePhWxfVsHiF|<7^$vn`@j*Y4*l1Isn7_n3qFn6C+eO_R<1j-h?l+q(tIY)-Q50YN+TGt>D5<$H7e5@IT`NSz@uP8Ayx?;%UhDIRDNDp*e~t+E>*TfB0<c1a1{!N{sg%37UWcpk^T>c+;k(*krXf{QC-}b^(7&Z9s$?R7>hOeWeyx-SlRoxbTYv55meP-v$k5=0+X``AA#6Fhc3XBad+A3*M@z31;Y-=3;hCU2$HIcKdjo0m!3b<=_q9_;wDPeMEqRLK-=u1oOq>kndIQ3P#i<#%bg*g|sKUXak=*8<5^AJR5y*NCV}3&s{&<fjy)dRr#P-Bwm{sM1I3MLZEWczQm9n%DALVM;v{?6$=t54I7XLUiJr!pEsUugZdkH6ECB8zQEipU&mip3?9@NWx<<5D2T5l%H`FZA%yxiWX-XXU^XB+UPN0YHw~#~5x{4YCi%uW@U_1&sgye~JWbj9p+dC;4t-67>g*wGLBT<aD#gf;6E}XNF#wB&f#j_tzviluDbt*(n-)F7XVyLiW;KSo??R5K{(lr{fGL;??1HG#87bC>M!#M|^qQr@&#lieY}MrL2O;w@Zyysz<P9K)6BBU9w}PAg-jVr^fQ1@jnTpNcqUE0l_bA4?!X-vbrm|Q&FM8bPzrlx&*eMUgqE;?%##P^dZw79y`0fH?oJzW}M|^bW#R_7{k0FbFabuuEW|CPR$J<vY{B}L?qGu1sgnX_;P7?ql_kw<WH^*jP=NLb^b{Ix`r6tLYEby9-eWU-i5ngmGWuKPYW`5)}SA@s0rOippcx*N_MVgBABj3vLY-_2hs%rRQEdK9WaAUcm`J{p?A~4M-SSJMBvIO_fJ)Blnn3{Kb^dnW_ATsX_0^()lk4Z}(hpAfdlEYeyhZ~HmY863mg}m)5i<HyVKD6waoI9IOQgUc=c=BtyjL9V$^mMcHGL+vcD~yq|2K$U}W9$jks%BP^bcE$x5Wf*ybi4=Wk#b0E5s>)@tcli*EePBm!jzj5X*x~zT_*ALQ?0Zk3)}2@ZQ!O<#AbW)b!I0B0@PoTwzfs0Uu<;kM+!W4`!HlKo>Fw5>PEd%?Y!JJdtziB7-eH>;T<Tf=x}DS>q)O+C>};ou4;w1FLvQ$*I|%y6j7V{exqEAI-4uSD5Ov<3kOMbML8r8##xWWD1c^sh6$^aWgPcD*kg36>Ip2Zd_yCqAFO#o=>hRy)+^{dr%;Tqvh}s-MetdyMQ_bEb2pc?C3%7X+J%anWdmIWp}@r`Ru{m<rVfA-tf56k#9(eg3(aDWKDyHp68Y<NQxeLRgyJrPVzNSFmC^nV$$31!n^A3c>k$~4HpW||e!U;;p|a~{4>C8YUIv|;ivqRprO;6Hci4IKlsb8*<Tif1I^2`Ud^uDAEWN;cOjsAAgXr~mod+SKKVid-k8CRy)K?uiy)fNkq`^9WqE$bPhdns{Tx9cykPJEo2&5bW>8UNW03|%<2om4^x-h<NO3soY%ZWvTt5@!OCvhxiJA#(5;GMJnLB^9Oi+|&6q2DU@%DnElbX()#6p)mV9JJR+28o(o(g?q{Ghy>Evi5P;rk&qG6qC5TK^#^%+AnVVQ~1N^RJC`zBy;5pD%noE_W`r%A_TJ=EZ|r6p;BY9bgEo=zSS4fUi9g<=*$*wS?h_MP?F>2pt|gd=}S&YI0Y{c88C=v(0A3(_8YL{n&vIKn#^WS#EPi!V|%qu_~(W^)>Qt1v#vd+47A=Uc{TCL!UaPh#s*VCR9Pi44c=c)S5?u(&@ah=x#PINVw3${cf|P!w~#n|;gB|wBrXh2o2LLr+lJI4zxrxuu`dRoT#NUVt($C(C38mKgY&cAGS>{$5f_}@kb1rV!)JLm)i`3rfSwyb`_sY36pU$zZ85JZT~R);jFJX(OhKdo>3xA+nZDLSx=aQV`+(N1pQ?a?z&h=Qs}0eFXN3iQ7kna?u}Cse>i{*`B?~0^*MDN_eOe*s#Jsyt<+UC60a8;-=Ntixz;41kb0XS}K107!0f)Mj<*wsJDur8*IwVJX4&?D7g`&_=U<|*sW}EGy@$iNa2Osv>rsQV~1(-FVLeEuxn5nqUw-aa*x0{pN#Vv(1N?<e$@exk^O5tS0N;)U8vxm*@U?yC?FgJ^}m-PNDB(`5fCZfkK9?B?h?`;i&Fjc`2EzT)WLTXHsXj@YMhGjW{4prROe}u%ZSd=gf2ox6MR#RED?84cBh*UP`{a`pVYTCgtk!Rw%CeR26JqB#rsLnwIoNZ8)9U%!sL3h^a=W%3lzba81p(<{L&vamvR%0p$6^e3GYr5}$rfI8km2EWTiwN{|)#5k1h6%*54(kGaSLn^`#rdUqZUBpy;R{Gxx|jj(;Y=i!_4%}V+AL=yZ)G`}s2f@A-|$BY<&W7Q{8JNvn|AtaS*6J*x@+0ZI;fcvMDOZ|@n-C0!7U3%l5uJ_Wp;^tqAdMbtHt1r<=_$00qIt%tHVRHCMsJ>F4iw<mK>xf<S%6-%t0b1X*N%Xi$bg;if|YaAI5o&sIn*@mzrniY{Z;Scw5s(2}Wh&<{PE;18f*4?iOur5mJF)7bM0<rRy~&=|L2^&8|lojxm9RN){<V#S7lqrAmh*s&tc5b#S54CS_R~4~U(uVSG_xeh_elY3v)jg43JE#ss#A?%KC+t?`lBQz8LbJ@H6e;g+>0My`;js;JU5B+1?`hO;tIf}N+X2!f*_02tw$Zi{zB!<lVw+r5RCJ{O$Kuhd0sVlnMPhX8c#Zc*YK5tv)eB21{sg>a-8UFh+g7V?~*Rs#O;IY1RwRd|OsimzH8&#j?v0fu5xR!=CD-q=S+)K5`b=Q7Ms6*ZHqDEe7Z<#0s-tR(vD!tIfPAPDe(=^=p8kFcVw05rSw{s3wE`?YJ8LQo-jmSz1xGF#29zqiwCR7j7^wO4!l6V9D#&^mRA6=~E?k71)x<Y9Wyr75n-sg~CQ<juuv*3rrX{%XF}2HT&VT0Ku0gq?zrsfkF`hbW-zlnUnYn4G~rer1fksXVDb9$&Auaz79O>WB&|{q6{?U#qmi<Rn-DQ4FsQwOjPvmC}a6;z7yDsHZqfVlan)=RqXm(Ook+8JWzqa?p-QMCu}*B;oGnFRnt`jq_?^XS)$Y{NVJn%Wc%UI3HrNhFyeLG<25Atc@yYbz(TdkXojoCCQgd%y-eeXdmZ@EjZ$-EQJpFe_|^gG3}&A0Ul-!=0=SP*a8`&f@n31g9I<9{jRDIOD<|AGUzK?%zN$Pq$FTfVorv1#EV&5vO}=^<fg+oOSAtjS=K!ulYj*ZzJ^AVvqFxDow40Z=TT86oc^bdjsqI+@46^>PU_;wkCU4HydX+i>XG)VNy$#?C;in8gtb0xYQco8A?i`6H1yTNoebj4Qy_&)P6IjY^(RW!^QQ<;eTc4sYS@PJ0J3a)-pfpL<7dKjQf7!NSk9w5E$E88MQb#z=7LVb>gyzGCMki3?;fys<=&f&eNt}NnwTO~*Zr?@wAYNOD)#QG*x+0Nw*-AeMo*;XmSMjpnaUbA+E+&QfZA}KR#o{Dr<-&z`6uz1O;~waLg^+N_(?Aun-u*TMipA4e35<)fv04TmsnY+mR?I>`-!b(41A`!CFpwj#lW4A57M2DD(ox(P_uYTE$(yXcq<Ox=MXrGNo;=KuHg*`ik<akP8yRTX@4$RX&~ArbWF)@S^t~nloli#VB5|)J@1uO>KyuRuqWs7%<;f`MVs*?XT0}V%^7S+;7^V9UgFVlDrLReG7{!~qj3ffM34=v3_;mZoJO_LQ?Er$d8L;10M?ZKz;`f+CnI+76o6HG`>jNXpaX3@f#H(k##f@fZ#0R7+-ZpWM^!rzR_pnEEGQzw;u3A<XT8q(Q~A9@4l$_LmOgQ_`>-4V>fJe<ty%liWHdu;%Qy-TNBx1i(?l_7wu~@qb}TFu*bLn*!ATJaxl>~ll%3RM&_<h}*<qq>gGvF|N1wSI9^G@@NxV_C855)k1Ew_;(4l#<xead(wV{E#nr)bXCa4HQMxD&rMkP0LksF8PhTEZm<NJs+Xw*{V>x#oB(+^-Nn8U^Vzr)xqES#i#BOk3q(t0r*A|dm8m&;gbD>N<a|6zX8k?9y`jyn+YEfzPsqn_l^WXcc<WzZ_<@uLU{6{2L5%VT!^SfXrDVpzv@i4)}?nvzz|@sr>j($gi)ic`z5S$JpTSSZ}sZGX*e^7iIJ(;7Eb6N(qlqbMSFqCq*B?Pnr=O0K!A*r6VAOXcOBO()W=_advH!M+zz1=^L_QQ*IKFOZ*T?ICq^{ZhJ=iY$C2E34Kfalw9K8M249RDa=*EM}B#`d@tS_J*#o1ObG@Fh!CzAipvLyC3BUB4{~dz+RNoL~vGN6r{vZpQp<yoEuoj!}-k|zgd93^g{!%nEr^CD1;;wy$PIWvhW8l&AQSWiy}MD-`99w5r#x2(x{-Gn=2uJl7+`{WOcccXPWovMZVmK@ak_@YXH7Hxfa5bgDx$c9DjxRLKtDozsd&L%83YGQk6j6PwXiN%C=he@_N7c%FgzZa)N=%KWUC3@N5{;JLyL8O!%2YyCT@;_)M2CKjdp?arktyPF772`AG{&&EiL~H*_~Kt+KTwEbrNV3;(Si`Ym`f*MCuE5qC)n$o^^pcVc=+5yp(ZLmyi2H&fHdbn!0qR<saY6H<tY9%wJ6gI&A}y4BgI@oO99_*9-)Je<*tj-fDYEq;n~l5}G1f#;(sZVg8NjKSd(S}KBaJa{Y`)AT5MXy6=QKiM8JrF%&s(>vH8#J;4A;5M3K6qrcfb=}f=BoaZuHUoLIteMRRFDl+|vJk>N+7^Ys`sQH{F2!}yc`kMSN#rEt&d?z9c>eSm{7RfTN0=s({`9o0`Lv9lnj1DUQ)UPZIRg*q>fGs-LO6JuGKr@UTrcmU8FoeC7}kToatSXwcD%6MWI)$A5Mn`pulO5lR68V%gAce&G60AM)bj??5a**>ZkI=C17l2I+9HV$1xZ`Q5ey@NAP^kK^dF%K8>a#Y){{vENq6Bi90%f(*PNY+VWp?ool}rH_ANd@o&7W^@PU^g4RNY&gi9KHXGBpADJw=-skGUJ5v7Xfyx6Jh!4)+Bm;S{^a#%&rh4tyy6qJh<Y&p9vseEdfMVWYJ6e#)`5i0_U7w3yCq6L9XbqLU)SGm^TT6me8%K;5E1@*ZbSQ4;fF3^p}%LG|aKu*oz2uSz}F0q(oayZ#*?%aw%p^-FubrSD&{l%11F>Kn7QY<-ejT7-bak6&Vhk5w^yD6QZe~*_ILR#$$WM`?;T}EH1!~u=@Jm0tuua<9Vv&V@$VzAIKMEWTk9@B-!`fD4n|0;_%)CQaotnOXOt4y^S1t=5OV}7_wPpv+%4_Yg5?-R?CaArW0-Li&ZPn%owrPhS0MytOch7hiu-O`1io_F&jSQ>GC9+`muX=$U!qL9?AOY*(R{0<wk_ig&%GCDL*%87feLIyVi#c=&>0zMEBHQ5z;5+bR^&|?*BR$Pfwk&%!kgt||{j27_G#NkZ7qRAuKV-Wh5o9OEs$RFa+)t5f2fX8*@ImJSonPF9F8Z7`Q&bxFL!9Y{z$Q!9M$9^csGgzDY0D$1mJu+02sY_>gBrVOA%6WIMs^fvgz0rza5P!eEg8C`Ll_?4#ah>%@k+}9RTyG>^hT+WJ%!pjO>{xkG9zpphWt?E(#vM=j;}BekI}`@yool+~%~mWE;|d3$HH+b%;~TjXaVP!;HSB6mZ7!Tc&O-yH4`J~9HHj2`;t_!2#?26%6eYbVxu?c-(!1{HKv~y2Q!g?Myqz`S<GMFS>sCW)?0$YpP-X-cx(-I*YaBR7Csp%U8T#C1KnWH{GS~p-k3ASP6?#&IGR|iDuL!aW6Os*9Xb_Sll*K(OAaleBN19!p`hdy03QSAEf{nl>X6Gec29vJeIG>~LRo?ESCR{-0!?>$wnh};ZqAJ;NZAghrPuWT08%qm)IDhb+fFbTcG{6YkUzG$#v|{D86dt|^92f4Kfy{LkYfx9*vDHpc^%);-(-a>}n;iP(K@)#=IwApLbBEdaS_@_hHdIxQ3rR{rK35PHpV?fEWH*mWlO-`FBMkZ!2=_PwL2aUFrW`ks25@H*Wub)Ep0`Fxm|IP8T?*G0vMPc}j3wNBIR9m=(@-30Gu+I=IWG&K2_ycY2*nz(wxHe=1Hx6>%*q3heXCUc$n8XQOK49NH!rwvP+C1|j-EuEoV6Omy6`Fqxmw)=O(2g1R`r)>fqB~ctMZG@&iPx|$A}*AdYG<WZc{?`I-?J3`CSwm&!b8k>Q`GOZ$1Q>wM{;ZLO_=DOaL=oImrl4AFc@}=#7|5nh4nDre<!C?JRxCNs64BmvO86#c@?|pZ>vgKG`4#8K!gq@*(+)UqDsplX6@?UYL3@ES+9x-YYe!ZO5V@%${k1=b-@|6hi5v_bVn5xLu!{vC7{4RutHwMzF|7#feuA5|l3Sq!6M^d*<@>(i7oI<^|5$V-pE%c9zH4st=vG>cclIA&mD17$e-zBaO!i$y=sGvgKlE3d-<>^pDd-gaggdl@_FNcGYyEh^EMtmY@LGO~}N+!sbc;h^eT*orycJ{%zM}DJ^8<0Y<{nAp>v$IM@Jf-5qK`BA{$}Mf&zQRz@vxy4tGmQOIanPi`sWtedk@^K9H#-aTw-l%RX{nVGZe?0u96`<?ApJE{vuox02`f9JH`XXS{=WGFO$*~z%!v<Tqyq_RCSNnY?S+BdmUD{eN`^|7>DP*F^ux5^$hLs>J@jU=mTmExeI>YT%@Ie2VH@mQrq5<)^1C*i!}yv`l?Cv@#3GtV6Y(a|B=XV$SfcGxbn^gw+w2HYvEe6-|#En4iYgzj*mWK@Kz3!f6!F3>4My9hCH2Ci;SA_42)OSq(wy{N%RJ|$x7c{G@!bzb6_UZCPnk{%e*ofCD|`(L7p!=&pQcKjkg)Jz4DrBKboN9!MRfcSShW=w%4Ata14=&M03hJ4s!wBQV(8w(z|JH0p%IzYbNf7IRqHU?>XiM5gPfso%r5`pHc?14%%)3JkIeySr}#MO3WYVVR<h-QF7Dvq-CNyH3*meTVA>^0OwUCXRvTJi1Rx^Q>k=Z07kvFf!sk&+I+=s#bSK5XdjYBRG5NFl$%Vq)Q~XY1ZL33$*4@BqofCE0kYDZoBCnlK3{Cj5%eR*{DiBC2fAc&gVQ@?tiJHU?VV_3PX?pp3TWZrZI!<jISl0g%M2F0!7Lb3I4fVafR-44RS-nOYbrbFs)sc~Aj5ZS6T~31qOd;Fz0vUXkmPg9TkRh(Y4xH{FQSp`AM7Oo}aKI%>7ap{9@r>@W!RYp!bztXaJt$x<?bL$Vv~62&s*5P1AlXNl<a=jaF!2hHjf!8!Y_BNzp&_Rl(ZuPDyq?1piRiN(+-;juXBRc;!c!PVCt8p<yKaejzZ0XZU6Df@*Qd`81)0So+$4bSV8Le#-MIADlKX~$shRq^cMquMAkKuyj&6l^psIR)qcoEW|SaIa5Fh;CI)JI`NH;z?&yzVfddV6rAZ(Xy>K1t}!owhd{}9zS_F<YTa~GrLKx{d1(j8C*x-qBCji!CO<jeR)qZTG9UZN(#hk7Mdct0_E_cgJ`ZUgY$ha11vH#@r)A}*8~Ji(zI*dA@ehVvIUPvplm=7rX^VQWHIl`s*bocrjo(}4eyt0XMDyg`}UUFMb2?Vdjx?tY%{vII*kC?TYN?)s=}e+M$>SV@I9W&!BKyrNw)|Ar%)Ov#cCaL4smZU=(sET+A(qGV&y6=`ONjB=zANQMcZ!XMHyu-xNfplO&p9{fxltoME;;Y@vvPwqt^{xZB|7<)DUl<+C&v1gZNA0DtH21+lBvG#gA}QcIn(mqQH<aca?=43v?IyG?5x`15wQ?3b^Y7CmeBESjty{Bm^f2a4NVTyyfz#I--B;oMm8+TV_Cjg#->0&@xJfFtL^t?eG)a@h%;xHJ5d@HD@#jYKUn8P8J%rSdtLx_{3{IParIVXCkzceqGmPIQut^mV>Ag^eXqHo<rCaylpmtD;8+&`Q@s)X$(W3R>BA|fBiN?XFaSwT|4Nn+>lxRy)8HXCaNgsMlkFn%{?oWP8jtEicBK(1`Q*3kP)t|>@=T%Q#ZX!rI@Qyn?!_T;V0Ue2}12hL2U#&?4YY#1?Y~Aq(NX!1Z!uQ-6OEv)$vyZFR{^vuc|LV#4<K%DzU~?tGhsM-UHs@X|QF{>LWgjYEB>?rvX0|yD~gvwTl0LDrU%l)6yH5d5)rG>M$(Nbko8B$Loyp*>%2YNn72{-Ot6?ko?<dJBowR7qp67!?~lNW$+^TTXNn1$tPG1ZQBU`obI4W<TzpC@gz4$F6feO4cL8SOm{}*UWlx=Jsqcv0&0v9^2xvXlYwH})9=9|dZbi4U+OOg{#y(dxWsEobDLj74A?^C18=89I$XwEguU0ho)4|Cw;=jf;x#H@29pbH>7ZvYV(++vC|z)xKXutU(qQd?xp0-Rkg~{-b$^q*6?1G{ZedqpgvDd{GEE0KOG!3bSdi;}<t|Dnsh|!7r-Oz6l69NF`nx;aM92-CoqNsxggQZtB88lw1?r5j!q(Tk<B$`%y-6xa#N)A}1T@Ev7P=5sP;flwuK?`tGHX*tj$JN3!2Kq86N;yOM|wMi8v>RYp`Je3u->GrVmP1HF#&h|p|nlwF*kYd!+YCeyCU%x_Ch+~1fmrXm4HxoOks)1dwhYLC~1oYC1LielcGpH?DU|vXdHXhSm9G*tWO|S6{rZyQ@s!Y_A1I!MGZL?QS->*KCw4e-cCW}vTQLc;*4iL!*m6lJP41zTu77%_M<J!a7U)4$Ajbw+pd<V^Cyz0!HMJzU{7SSOVTXD$omB+p~2F9T^7qN@4(`)dybStP&I~#*?!V6Zyv*Kz<g*43+naO%D^>q`yQgO-xJ3|pXc=SgG!4+3LkixiR3)Pc}WI~KA6GG#Mt7VY{TFKs{k`d74cI%oW_bUsoE;87Oe5>g>=EH6cH-_5aO<uP7M+%!gX_4EM7^wL9u2#)P@%3=9Ut5lH^|v?AV^Up@ak#>(eNxW2Pl+Dt5`7-XhU3c^00CrA^B_6*11aDl1%8$4i6=o%6UDMAq-J76y?vqdI!He$-XDLrS*(J4H^~p|(l{(}~Q!!zFX}--CrO&c__$9LK-OAcSo6(Fd01wKy!nki{1DUqwtTnx+^e)(T~9K|IKbH!_4vB&!ZaKdg>$W+S!b<V2O5+wO*-@y5*IOcqmuBwy(X6=9NKh@J<<jOdhh4)bbQU>GqA^2;G+jmNeDH3IGTu8EL<o}b-JSiy6n2^mZ%>(}zUj~nxNSXexVWzG0`Jf=g)e++|di(*&SKAEimE-8f$%&pvUjMmTrMOkOeVfU)y`o{;A?fe0^%<|F3Z)|jwy6CR^z_7dB>bl<dDhdXZ(t@!Gv!chbnSHnviz!wv&neGLEUH`sb#bE{)A&{_mJ_-emM^rLJYLbPtY!_WSpnUROe_$sMA}KU@ybU`*={Nh0Zg&RGHmKkVYuY%4tS~=Ts}*x%GeV8KZHag{K9^UeJ#V{k04ni^S<9wG{u?yeN~6fe^j8JnL5G3pobk52~0bXgb6=+5nqDP1_xI{*Q(h21{uagb^J`@AAp(8DI_foqnu~sgaKNA@6b8mEox`S05~kp-$BoZPbnwlO#&Nz%WB8aMlhPFKiZ<0E)JY>lD<~Uuy=6G(N_d6WggoyiR)WGm;}TIwkbkG{*QG5orf}A_spZwO3|I%PlQYX&&RXJYz^&;gsKhe+lh_59wwVC4g!4-3zwp<_VS!|yIdTsB`EZg&1R-xg9trvi-pX$UX$Fe>kW3`H82FNf{&aZ>E^#(R<~<Q<hjeA?r~j8ZgFas9K9btr9{M)oHg74@8uFwsKE+nH`&N}WKYQpjYuvhDhUWbAWAqfpZ0{SLnPvH^(S?2GS>ww5CoDm#{_Dlg|1AZ>$|v|%ZVOdtkmzoR^FY-VKJo~;!Z-N`D$iZMu;6rn>~}AvtCOU!Ie%^N>j*u$3_vO2x06&&PC){a9pj8G)o-bTSR^Fh(V3IH6LOEaVFLHwqVAQeG3W3j?q5CxFnqdpfC2@!x{6zi2cU}CUjO(*p1J{?iQpw4#tvVTGcQfIi1!H%uJW$r@FZR$o8Ae-K_(55fwF3@>eG;yUIQ&fq7CKZ0mnzbS5BVz&|7O_pA*omzRljPU#Y~vs6dCW#{dX*str>??H@zp~hDkcPt+R?CDaa^vs=mFy3%&QyBKk3O~^-i70U??F!n!#Ae+rD{gzvr+~~thz*T>I|o(g{5okgU*V7%v1UE@Hcl)@L4M_MF#KS!TTHdhdKpTvqhby=Q~wkI!r5Q&PjX!IYbG&3tvsq+nnqZ$)WI}Y%8HWQa)nv%+;=zlmT?Mej$XS**(s1@Ly-Bn)b!TH#ndIe8BVdmGH*8^jI};qnAWQh8XmqTs7+jWr)qCUxO=!eIqReB#7Vf_Gd+t%3Fyaq1>^J!2DW6b;P~b?sp?`R2AONZjnYylL!%xHFM@{vtT&d<YxOGll~Y(KY<gMIp`@-+g>WcOwZ$xV0aVk@rW#5865aY{TsT%6`3Hx3Am;qkH6QLno<|*M8&H9ZpF*2!9&Z2-FxpiFDJ5lI;gX7QhGYp3N_p*uB4~o02-0=y7}1sxxin>&w{}DkB((4%g2nzZHcG$T2{DR{P()ADs8uo_l{W}~4&TzGm8+Ac9#qQT&!L|?3#*&FR2qZPI+tcPAQ^j#3VOL~+ll2Zzd^0>^sRI4&>cwY4$edOWz<U0BLrNU;n;yBq@ePyhWNVJ2Xp)eIISU>>K(N#7Qo54nS%1zAW^fyHTOwyVlVkLNlgp?s|=0^;iaNG*y660nB?C`RRiHgvMa6iUseug)4&Wp@LNF;k(xC?!s#yHUq$v=P)Z~Bt4-4dpn0J}1zD%|V^GLL7e~}f{i4f8jircqd8Hz)L1^VuKZCTmNtn8CgdIuPjt_Oy=;8x3Ae$IQQ1<<UF|R#ESSm024WxN)(tTTdw@FV>wM4nH*fGXdk8=BH1>R<*UA>XTlvf<l<hscp{5)9kGNJZ%#hnRS*KKk_k!^Gba7R$nQHU9hZ$qt?)PKfxw;w0RgGFZ}H<U=Oft_|7BJz=YY1y=Y9+vl>`d!|3l<W6*`>fEu?)KbDXM5H#Y-a!M_(VbH7Z<t2{N>Qz+loaoi6L@*D{WakI{==0<u+nDCw){s2;AVU%gF*GjLG(YzLVM8Bx(080y~vW_MiV0iXgz6q~cUfI#Kl3QBtgCO2)1yl?kIyRa)VcW0agFP#t}W5RQxx;nF^UOgHd4_&^b?g_Tc7==cq&FRP+tW0h5x$tA{Tql3O>4L{nq=YLGo{N0;uQ*SGXicYHCarS50o)bDoTVj$15s{x{gctu}7=;#Ifr*7KcS39Z;xx!L4y4ymdZ0-R>dTDKj@YC#-rcedLLVeG(8kDU!8qMS0YCVypZ~Q-t%Qf(1hAY$A5Jv{pQ2g-bWhP#i!Cr}2phQl0MUb;WhL=7Du`r`L8Q?LEf<nAZz4!NFJaEMnQ7|CCl=s{TCBG}b-7$913e!<l?Ao=s2h6Tyx%?>o84}mB5sDN>7`r_{{?C0YGch*#@Ac*4lNYpU!zEB5*`hArMDY=S!gUD+?FLESZkF@5;YxNAXr1&Ahy<j%BlxlfR=n#Mzw>590z~z(9U89om}Fyxjth<T=S08-6O6T!FBa#_n$kB`yFkTGQ5{8K;vr08+zS`n$l8SU$`m?$9Z?ZCY3|(Phs$&RKBjBjbME&YEYfJzdBvzhR04FklM15Na!mbAA*{^v$*eME9DmFaV-hYo&NYqH4IO;)3ZSja?`M>Mo;HqWv?4uv9YH)SCy;^<dCylaUYWXR_NIDq1rCvg`2GL9$>R$3ho^IRe%qqlD{D&2}E?rJIFew<co&`438QBPdsPr$ACVl+gaqE=P+59B|j&d`B)e%4xq6gBX9zhUvC}u3$_{famSDUlLR|8O#HYLB-7x-Ozf9g+bnkOYZXNHOHTu=Y?h<FszP}bNK%4OzPCmaRzKy7heR`-@@12st_3j`+s+PgO*ubW+`mPBz~ADI=zqXSb4baEKY2m$>@p?WDU7FmlbqR_2?=-cW-355je_(7^-)wa&K~$4ZgC-Ehf!iZl6k(y@o@g->P!@bjsHUS-@css4KmiaD{X{$zJW@xfI=}y{MoWUGR&(-_B+7IA-U^x+cRfcdIU~VTG$P!sJwSaFBW*n>-D{f!NCS#GliS|W3B`%Ks4VLTnPhPldy;k`_a_+i+}{O0nf=PAcK?HcFcv!C!IU~cpp3{0{WK-8#FLU<2Jy+zyQFBR;mF%wEA_ZkG)|dSaS^|m*z*j&iqF2lv30rvU{_?H@7U#4ig4iQDCJ3r~#J&lR+L-D2-uu85@*Qgw(@Fb%TN*Rk%rF!y<uR*L5|u9G%{@+?<|U&L<})HZM4@i|1pv;GB<k1B#<vp;ONZy5ow-H*j1=JW3xHrL_HnQYaJ}(e!HiPeK_1wa3j+qKG(0|5dz(ZxI_3F5i>qfKcXS*Bn!KA8K8twy}nvRlf25a8YS6Fvw<L8eoDqnY6`hiPVzATM!qBZU*;6SI9fvVqr#)&ougk5OQL~u=N`J$xkpm{BN)rAjJwo=}ItZhPjcq&e@ne-VUW`=*WT%j$$sRE;2kgU0im;!oSpLNTU4z`S>#>-E=nXEzy+m$MtDug7BZP0AYj*LlHr$u6jW;NClf&ns}1hoBkGcwq-HfIFH^-ov@iJ3{h@0dc_tJexmBCo#-M5)LP^aL-~)9)<PRcH8$vBrb9^A<;WN@`9Fq=NsC#Nvp&d!R5eHfJvB+gG)*=}zzkxs?w^;!oNoR9b+s#|)owvpdL*HrxSWPZkmd@ry#e`<0|=1U7jyyvJV>NujrfmG`V_=A+1JD={nhv1+6KXdg_8j@kQfrXIR7S(L7~vtw(`R)V^7%L24X<2QE~k_RnZRRj+3!W6r~60I6`E0s+06}t89h%#uoiVPt2?IUh2?^)oT2*u1X<BGn`GdW=l#+DW(1BKv$(gft;jH@3B>AJvkfbAS%6}{dj_sshXfOO^u38e{Ou*H!<QDe?Bl{16>eAjL0yL35Ho{S)pFA$H$NKXMMJ3Eg=Bl@Kx6hHO5%2O?=w(8yh?0?YdZC39x71FwwvS+XM)p25=QTj{rV^I}IJ+nXwsv=<gM}fd!4rZU+->XN9;dOZ1QGd`$sHU<?Jacqkj43Qdo<+agQjfh`*;A80N(Vc~1r1k>YlGq?1I(Xc+_A@OiNa(|A4c2-t2FdwK>a-us41-mW}If@IugIShDFR)&Peif1CNJFUNYB}9qF5<UtvABtLk!Uc&FTk486xh#6r@qQ9LSn6?^Wiq-FUmJpTaSak)N6Gj%b^`wUYFzctX42nfhLhkV7yXk3i6+zLXi?I5*8rup}lzBjcgjHkH2(lA;*`#1Ji)uQQME-2uXxQa?J569hwo74r^FSr_gg7<Q^mRQhnT+(VR8Hh(U+4T4Mw8yb_uYyXSP`e9qQJ_Zb0>ZK8*flohPlPJKd%Vb8L0EUAPX!{!=yu3t%QH0|{mQB7GQ-Avfrjjvt@vfe;uwk<vKYp^;B2m4}N25p*PjGxx7IzFi@-t(TzYP7XR&-B+FB~MPI*Qq^e1F>b;P}m;iV1n#K>(U!!ylX(s`xDZ{brkjNMxP!rZSS-ee|li`cN>U$tMow<=4+qi9Ze_1%*8|)HwCu`*kIIbm0FL|`&W;c2Gj5XA|x%_zpWPOO^>7|B~Mn-M1!$VhN~T7XbT=p^FAm{3c!JzY#mxG?q@p@N7DN9$84R0l#W9at})`iQH@jNX?o2)<z15l8%`HBO(y2o-lcESj-p^sp6ZEhDv}pVq$;Vqs-9w1RaLMrhQ+wi@ny0uM&v>8{&`cvLXFc}p0NVuB`y92SrY%RhqE4@1A=igJ0PUF`*=9{uhN<;(4SRRRWXR}=?eqi0OrOUCmS)1Ss_Xk4En<6b#QQyEKFq=iFat}9i)6DrLZkGLQ*!6r0TM13q@I1REI2#JvuiL-xxK<W@8=gar=G~Z;ujtY>9EG)YEio^r`yg>I!-4RsbJ&IGB~*^Er;BuBde?s1Wvah?LZ&PRH;HE=ijV7xQ>lKiu>5$CXwm=W7mC)r4aATx2<snFFvHRDjJGp)U%Gb}6w-Wh0xlv0332UefLkq$cHG@-3G5@xKTdaqq*!gX10^=Bpf(4Q&6Kfuo;0GEF^2BC;<LrX@y3C@D?j^yrk2ydi2RxB>Er8XiEEw|u9xq{P<{4<Mk#G+ijEBcKD4biuaZZBzRho$1bq;jNK^)uu_s)r0nULL3qCAR-Zo{6ypuVIq+Tn+=j&s_v^|h6*Iur9-w&y&HF7r>O(O)#K6{yl!A$Nx=!Ms_6YtS)MV*@Kh+8s}1DG@het<U^dPsDM0e2HiRX?+zv!0I{tbF(GSs#uglTik}M>ZW|K*8?bQEfzVJyu(qF<Q5@8Ynp_^;(kTV6cr4cqez(C9EUp*MlW*i7G%+za`*QkW}$u&wq50fweBtRgV$O8g#K#=4lXdi?j$Wls>gvi6icu<Oq7?`ofC<H_S00J2dCI|qw$vuNPPvP_hTE}l+DY|{OtyiR;bJAG=k#5y0qTr{%@Kl!zUoH;xlme1*VOLKvE{k|@Qy4}u+sT`qS~QLTP{MUSziT1~=2;}dnabA7!OH&P@5eKUa-<XxDcwwu%Usu~L!PYB!p=Rl#Mr`hF{gib_3buf#gKL_wj3H=ZgkiojN?KeeR1bh{t;RS+-5#UVZm?d-`+OVbD;ZV0K3?!9TSP6nynTX%rx{~7S=_*@nPxFDZB{dr?5m&<{u677l%PX+7`LYjt_Uut0J{WC@j(jwW-qhYmqt~byA&duiFPfq^5fHrO*$m#5QzPSaQCO=d>lVIc-B+A|2H;OjCMcKq5)1E$&&489ON85h(Wi7;AnzK8K-amwX>@u_EENc8{=6AtiDUxp#dCTetaQdWiHQtzt*j!8&Tj3W)z$uq35pE3SYPos5n?X6F1_Bb}tCR3Ncxr@Om5?PF%}oOkn1t9UWwiCBSFqEgqyn4aE#YS2Nyy*&~tm4#2ER^|E7hJAyc_CK9?rxy@<BeWx~As*vdmZ=*#61pHo&5$dn(bt7C^j9O+vux4niS5jpE5Oq5o%!!MMrN$k<M`>5$*2x~FD7SH!-_iT1=M$CN)2#AYW%|l)9|<*-0-zgrg$}fTgfszaY93I01nJ57Zv!F^SgS@2i_vVv3vdEEMSc!5!pIN28axJnjNFRc*G#Gj)8(oJ^-R}a+AhQBw+P^u8>L{>W)Vc``sG1MKJ^<k@ORSUjUKy&#q<$@+SmJ5|H}TWhy#%!<q_2tqSi|>vl-GpGP)fGEIg&l+4GTd}Gr%DldpKrV(}~iBx`!pnHbvIU^Vb3$mjKA|bJaFQq8l*WL5PlE9#@NCIqKNG|uQO}~V@znt|-L}bd7vjJ0%6M>wLp|$?Fd*})iX*0fK7Vtr`8|)Nti*8qNI#?Lsu}pOjgn%^kVa7jGyqEg4RU3s#s1DH^mhCWgH{=2iGxUi28)iXm6gSozUQ4&>twIvrZ{<WX@jBV~UxPdlCjry8?yTHFoJ;p1l?eY)1FJ~|)XhKu&~f5|uH)C)r=sTj1$20H2AJ%wQ`|<9<v5oJKc{ce3*u8uOyH<0-Hg~QJf2~taCgw#GB>Ah^eQ5H+U69T+`0yH(i*p{6&V=4hTa6yl^3`wKl1xf1#K&Ane4uKV%p*dV;v8W85UN74y7QD5`adcYz>P-B}LWK6awnWX*FV$alPA`3pP6Q6m(pS1AN4=Ln$rrQvX0=tAe5s{Svj8HTa$o(8Y0d?wEw*A*H<RDSJly-MrauMj(z%)KDT#jaFFN97+sV8UI9*coYI`y88rCb}mnFuJE9sS9EAVp_o22fl(<8u@Lk@#?qhYA^j{Fdu6zy9L6>RN8Cy|sjxoNItag<w2#vU7|NQC%tlDtIf=Ipq`mUvE;Scanoi!}mf6q-3=}gO*vE5YP&9HeY+0IFAz72u&^XO19`@N~vV-T`+o2wdQ;-wPoxps*MO!7Xe`m9$SN{#80Fm2VjJF~}OwRol!X@WU1Y{-W=Cw|oRmy)6i?X$);S-$WbGjT+{u-v-nON}eA|U~}Wjx8bi~7Cj*jc^kVX@P5o~)NbUX=s#VPTg<IpB6w`Mt=q(f2l9-%U_zBU-~%!Tx)qW8aA(KkD?X_JSpAGU44zNT4bcOk!uF;kC@~BsLZ26yg8_#)Hm&2{!5YIi6HFQ_vsK#98u<bNunElCFw%jV3_#`AwAb9+cm=OlPTM_&A-_*s_h<`2eiavJocBd`stKdhDmR-WgnjiV7uHbgmh@Np1t&afyD`nO9-(Z`IG;#Ix(%Xxk?c&0OcO<c|&Z?z(7-LvO#@#A?nG1}!Vk^7_MGD$nnJ{pOyejXhF1I(g()#-R6S(?4}uA%V-%<3-oN0l?%_8c(gQA`^M5Vt3w3Cn$cFpw+>5kCB}!TTd(H8wT&+_*^_2GVzSZ*}aoISis6IeGrXub<0cSYfC9U=_D8h!UzxOvSJH90kj&VS*UadNsagM%Wjwf=d~UMUY{E3ew`^(WB?P`h;=iPB|Jx#ILKdb<jM^%^CNb3z6j6gN^ZC^W~u~_twLv02rLSCDD{yp4C`WM8f0*C@Zhn&pmfGIG-EB4XlbE|$0PXPa8VYJ%7OE}4ip}nR<!bUSwzVoJ7jKnRCk9Re$rBRI{-k+j3MaAkTW6H%}O=@SK`<p;UiB)MBLeOR~no6(BTpgKqei1^3O^~R-hF>T?VZYT0>t=Xo-%L-CGl9Y@US!->?1XR-_Gs70MQ2#rAwXk-E@o`br&|7y)aAu0jeaH161`%K5s|WIK#&1rd$gzG<*<J99zm)j%U5xCjF&)_^%0m9P>i2m|Sdn!+^aR{ilB`ZNF*@+89BkZe+xpq?xhYMt9gk>>_@-B-CY!DF~+FtL#$Ei7KdG-8;T=t=UcO3tVT9UKwFg2C&rdd%NR)0+<KK#M(L;f>g0k*H>fQ^aJEP4^wtP{hoM!9l?RVS7P_mA#QLVs^|BF7?xx7gVlnpX%;Umq)A(5TOBzi+Ib6oY`J6`mg4t4-!qjWiPrJ8Yu$u=go3poupk|xt)o5khl&<OklhZDhv(V!Pd7Xc>z~hw#6@d=&%~D&YHY(6)7J_UY_j<(WKRnQEGh1Ml*)5Gd+1ZVfk$mg&!TAXCTDoZlLaBJ_r>N+99+kvZ+SwjZv*ThwC)gY)BXUU=e;o4brw{#-&xMyVWt*iBC!wlI&GX+@ih>E<&`Y37G&ppM9dU-AYKlLn{(8ZD2kwN4m1ICm}bpfxh4_O>V3i$T3;o7a9rQJn)Nx0u&kNCt0CK2EzKCqW)+LOd*@YtTID$+B4WBi6IHY!9AEo_NL7}Oj-d>ScL<D72^ocBjK=Sj~p@&F=M$~<!S+enG2`)$Vo=1ucj!S7?UqRCCGC7pZ@F(pg4><^xl3M1$ne(2Gudl3!q8ywFF|@{N7`y_xC#%%$GA&$gf4GA%KqUlh0sKSlk)>$k22d2=NHmK08}Qnd25sq6*IIhJp=Ut=jo6pa8zsX(#VM*6}o#CG)sm;%co~(As$9-Vzu)(Ji8K_>Fhsp9GHHG{4cYU`;+BlK=9DV8-Pw{?E#(UBm>Gje28JA!s9s6YwNI#8#1n&g&y}Q=iiCk&S}rZewppg&4n~pQsRvR)AT;%>oq`r-V#NHCGaBno`C7nXV}MB`akv;@co)hWPRYROMLarX`jQc#$tg(s)FDyT2zJ6zd^-n(X$EcBrK3Mo-#O1-DG?z^=$t4yH@Oy5p5O6`rX@V9QO%c8vO(R+;*>WEWl!<&oB1k4lpa!tN+Q3U@>+&!)8F_QaY3BInaR%5!moX3WCG4X%(Qru&L%Y6y#HBcJE}gh6=1DWEt|=acxd_+0{Pj_OdI)-WuNok2V)^?B!qm^?@Uywk|7`|;W}-7lMH9xiTNP_e!>Bd)aQ22NgVA*#PWV@WPPSNU)^A4zdHqKZUs=2hsHQ=LQL61OEvhWsymypsN1YGqtv|0w8LfPz-}Q4B!D3$a664-(tteY}Swhbcx>{usB!KP7TBMrqbJf9<-ao}qS}gV62bc2a~L@OP)qf{t^?7}yr_`+jq`gWY29>zK-*c&7yfh-~ktOPCJMtoiBQVzi}jGqC9t%Iu@(gQV$>a?Lz~E0rPAU{WeS%prZl^pqocM`c7-Zr5&Moi`g(uvbRHRIPA_-=~v`Lz={XKyL-8x2Q2n$vMi73_T6CY!N`ZfZyvqt`tfsWQoW=aj*T28oL1ms53Y%FB-iE1r2kis<h#q8}H129+?c~0c&`I1G_IxwaP*ZLj`kn_urrc{?XsDsFI^kB8q#JL=}%AjF<21Y8_C*X>p9JQHc|9%3%fjmO`8Gf(x=kLgnYeI7)V>uuvjG1Ng<Yo^y`Z7TA4;O|!1atq21tv^|?l4i~OyQYazNHm#Z-2s(RKmV&Bed?J7a$;`L=N~Zd0IN@PVY<1)`@~-htTteG=Z}^5r59Gc&hMlQ`OEZ||etoi%CY!lSb=J4Tmsd@BI`SYJbNp+qI&@}|c4PA=_mz%7Ts)qtgv_G93Gd3?l5I_c3DDXLT?@EGs^o~TAHzL`*Z`o49#W2GKwk9k4?d&)Y&bk|%{<vthAa9<gW(KNy6(4pPrRpqb&;S#s|TH_<OTrQyY#Z;xK!5IsS;>WW&g<KCa_w_-Z5??6RDh6LZ&MM##sZt-TEf2apaDh9k$Rcb8v;UGf6nOqDoYEr1Uvg>cXG#9|bI(Qx5mU%K0HlUJG{13Qex3IJ$cN;CvJ+vy3&lhj)n1V9Xf{MG~oQO`!69VPTffKr_hW+jKx5!SFAIAt5P@Vx*nHw0#(aVY_dNFq{BkeJqEO$&xp3&V%yja!QsgTwD?e&yPb40ptA90lGmVYwTlCA<VcRsXj?|(`qRq&Af1eS#KQD24nL(m^uSgfjpfUvqFT?a&0(2X-@$jOE;=seR@Z}ORF5pSF{+3^^<u^-IW#Nwh7M8y=4HiR`~<@_fp@9#eqvA-1B=_&2;Gi2=nbACm8gR5{TYP=uIhF1QzoB8M+DH1fP0ziy-me%eXnQ`0Tx5ZryGzlF6o_j0!8Zt#T3^mUp7Y94Yf1Fmrj&!*mJZ@W+&Yz73IqdU}=4tFM@ad1D5mk|^15v@dybI_{6^eMK>$@WPNKVojNrL@9MN{Tj89CF4gaLd_VbD<OJkpJH#sB09k|l<RvVni4Xgp_32^vGT<^yv7DCwC|c{;2AluI6F4e-q4#yuF0#cCN+2*{}%-`KrM83dL>%uG%RtyY7A(;ExvBqq!q`k4LF)V@NbL*gam=l<_OFk_#Ne?QM_BypDv{(wi^gVP7=G7{~$+tO|Jh!gR9s2VKBap_A~99izbj1P^PmCFHyC_?q5gmuPlyw5IIhKh$B?@uo{=w5WqR2q<VexkLl^PKF%C)vXyfo%~hW+{S|_EZrUax_#FL<Lt>Cy<s0EzUpe&-nxvvyQb3srw##9Q6pT0r^Qfm@bdP%5k5dCyr_p{vyQJZSiEe24_(CP6R7?}*|Jya~ZuK`cjYdj$pG!OsUnRLxgkr7o@Voojpo_jljBk1gG|R_+J!2?wg3p?hbY@w9LW5>otQ((Zj|J~DG~NuehpO)V*^w%P>>#P};U932?uBXRA>r1f?|8ABJ~SvZ9OE#_FTxAu<)83m0CR&C@PoC644gyP{(mal<0R^&oWXxL`XzDq#^x*ce#k*!lwa-ysO^??Lm_I7KbT@8FTdeJ78PU!b;=U3B^Q%M-XI}q!E*C*b+eHgRLB=jbFyX4YBkKxGc&c@f{b&zGJXer=@ww-jUchmrBt<7^)YlV>htkZg+!T`xtXC-DFm8DXS&weu{ltPm@wICC(IP&`p}mnu90eX<Dd^om8KJA+|{eRL@SHJO?t2rP*>fW97Y7PaGk2TVD6?|QlX@Lo(k8;%Fv(B)kaw}nRMrX2`XqcZ4+?QQyI6+%4BAWHv>S|-Dk5MM;mxDWKZx#ZtV3k(FF1w3&K`g5=71#BNNQR#5|r<Q%sQ_rp4?CdJL7<{%ET$8B{;AC`DGb>oa-pFA3qlC(wl~t3WR)6=xd5jvI`WeD*{2AUcdiV1iYkysm6VtpJ)QeG1H4=zCjQclyiTp!sAY@RY&x3CCm<K8J8Sf23mNcxos9608LnO{hOGu=uG2Du?@E4DEIiuqH2IBISY31U8=i+fJ6WD@;<0W<9_{@(B?3tI3%7B%*PzfRHZ?lk5kyyh7xUCy(lssFXpmh?gS_Dr@!g5<E`l1zF()W{8td`7TJYcFv-&RD3&e+4t+{WD#aW+C<Ro+F-z_`H;U%XkXosm}Hv<$jnfdLyWy7TN|oZp5mWn(P(uHnVd%wYVPqT0NfQsgLD@}WxBb~jqJtWNYaThZ)mye&u_SOb87*0RxFQ8D$&3>d+q)vUYgB7XQ};PCegyvuQT!;r?$oxQ|;20Sgdch&V<->YHgNOO80Q<z!1^nRkvZr!CH5zg~}2Gn45J{8{DI()@LS~Q#qw|m8rORhdfH5oXiPV9R*`Z73h_poNt|VZDDYDFecqT#l~jLN7*K81_J5Ury~e@`_mT^o`NWTs$|XPOl9t4u>ytEoAh#BuHe=6z;FE|>K`&r1Z?I_WJbLdN+^J|dJ|UEJob@>&81QqfG8hgvY0RhebM?9e@>9}cy8U!CcCr~aa4S&r(BHNYzGQZ={+H<#iMP^Wr1$Y2ofCPEy%?pJHiWvb2pHwg06S4o*`s!dxSH=O4;e-*1QNpbAxJa<@oDp!_5X}RNs1es&)=TKm}P23CQe|3KYvVAzLuu!T4sDTdyiGuzLe6OueZ_9r@oJ=fx*bZ7JJG-u_wJ!_LJ(LJ&m%d8p%W`ehZ)A33GZj>+4kLNYxc;wPE}Wa?yGsGJi$KAP0%=7VpJ6enE6Al0u}sp%N#R9P|fWp;15!ze~}gcfl|T0YG7V@M))ikDu?DZp&(0PMuWMmy#m@N)^OAy{k-TaR?h%y66|3y$lm$RJl5MZ?3B_9;^a-lfOth8N~_Kz_O|qy<6b|Fd-kI^Y~7omkTvhKohe+)mbYO~n8+40F?+;NWeJEGBWLj9TEb^r0H5jIEJ_%Xjlm<a1maJX}4HKgpRB)wokPRbLif(vXPl{-g9s+~3wjq=Hr}fhDT-n#tF01qDG~Gc7vI8eUM*I>mxX4s|YWZst>x<N=fnFjrj>51by9R$5eDixShb>?vFk*Ub_a<{S!Gd3|cVD>sc#X+c@c7a)fcgLiXchaolK?($i@hi1*iMUru6Nla4w3xNzsF4oY$mQ2s!x=pJqaIwKDYpq3Rgz>3CsW&MrMi{J5AJ-O9|Kc0|bOk_DhSN8<&~JZ%mv0<+$39qmjOMe#V2bT;ASke_^4)t|@9O=+Iw>-do-&MY?X<vAU#v|FJs*Pjnr3X$Tm^on<vFZnax<xg5Qe-=KCg<|iqX^BLA-lOlTbuv0nB#}28$|QRz#xrAL6X)#zf-waMcGtN$O;1cfHKxFB>ImC@IvD74x^EDHCTsiuC0!O?5LCS7vJ{U}j~VC{}~ACs6|Ib%WBqiDJ`AmJudbhx57=@L-el)^+CO<@Yw8Zz%BUHRg#;N~o5V%d#S=pDRFqmWV^Q99;!k70PBGVO_GG&LjYPYod@ew)P&QjMVstYkWxS;Xw91Ni6W+z3bBV%hXNLnGPYNrXEnyAh3T9T%KpE_<8`ZSW<{vvrgsKnv{NG)_tvq5di5FmB&FS1dIZw>Nrl*Fgv2VNgAc}L=aB1pOxtaRvk97m!2)0GL3=IZS(vaFINT@cV!xEzdD(E!gTFV?ow~hM2e{tn1j#J3t4gARw~l~N>{Bm0{%%uW5mvL#Ieofy?2f~-doCoWXIE&)hb5y3C)*s<l~t51g}vT)PaJw<qNyhkBx>Rq90;Pgwj<4F@S*UixArO?fV1)WB<`hsffL?;WGd(X#URU2NhE|H#%%t8tcdf0WbUw;qA-OR5CIeaiKTzb#6L570_d#LQ}7S3-{NoDOM26i5>z=&`<|Gp!;*#pk_Ewt#Jt5d(ULvqXv^`I<0#79oC}==X?00PK%@Mjkbp?L0Z{kIDKokzY^acMT@)6J%EpA;Q`A`+Ss%q79xqVF&rPcJR^Dm1cYx))`)zBO@1IvaR#X)L?qh5laT%p;&`Q};3_`mt3^6lRM$sGg?j#*oC)dVXG5!gW}M7J=9|XFd4iJ@QfA8(kzSHqxrp#&EZc|ai5+Tpgg`D<gS7Jw|EgNstX?jVWF}lLbSlEwJY;&Ad#WJsfPB9!N`E2{;_`=&o+O;%Iwba~)BC{vl2LnDLxZ{fnz%2pXarqVH%wkI!^pu}wa0*F5Zb?s_A%I6oy&f1^GW%%Ul6tnisnNh`2RmXcG@A*Y=?@gVymqt{s`p9&kT2E03DwW?mNuWG<lANuNl|fkcvvhg<4~<jJA0w4?&8(PdM1c#kcS_fT1dlqCvT2e+x1LoRa9_Ko(5zC;_vBdqbhJeSW`uPRA#3V7C&r7DM?c((GDCqK$tpo#D{Sga^tt8EKPS43`Fp!NRkA0&OBys|nY>f`Vh4wtLc?C?+mP6=<SZ&!F}k*i5I<;{yGIsMiQEh9RfZ?MS-%auJ<e&Gimn)s!P{Xx+cx^UDHkC;PLGwtDrAT-wSOKq0?=YG()Jb9$hb0_miOD6oxEB($9RY9^sekkCZAxoBbRX_7R#j`3;f63~P(JlwiBxxQ0BsU(QuTK3~yY+&R^`aG6A)h4ivj!K0t+bbY=`+D&V)`nNllH~4$(zm;V#c!E2Ff}k5a)c$J2A4e&T?ii?)C>U}m^M?)gZnXwZ$gH7xd*CJ=n!FkOOUQaT^@aYiE{@l7d=MKA_<?wbpU~qkw{2i`_K0Wjjo0;@Z65~D4%Lv<2!^&Rpv@Zv6itG)UjotCYlKm4oX+R3+LDWa_(5~7e33kx?UM8UT_R}1cx%~2@Wpne^@B{WU)wX_=<WrID-|Iz9E{GO%4GN=xw0<C$?V=T2Ff5Xo+oJQNrJ8PTwO(vwL(qndKUyGWHZdrYECtvdy_H>ml=;YM=C$CXR;S>gx|BI5>~@1{>1#QESQ7dbOC5?DTX?oIi3*Ao9cyi73TejUsZil;KCvNzea{jiNlQ{fw}FM$L}y+nO+8gKpO<UE9$WQo`>x4UC}+0iCP5l2qU4XmYRlIAr*L);@!2%2_&KATF#gEho`Zt^jo9?Epyg8!s5AG*$(wH}mVyTd&)eRu7ahRO(Q2X=dB}qWTZS(SumXkYGk~Tb7ED?NaLox-kKz+sCl4>~*qyxh2h1n+#-K_)AU5uA%D6kbcHGgsD}j6~NrfNY75CF^lHyfy~4$d{WzcOry$<*6E^Hmund_lKkq#nP@<9a@tmgU|VB234zL|>^LJ0%mOLbq2QKHOMlEvdRS<v<}K-%fRisD@LSFYY=X53uN7iW2<w2gd<WL!5+^lh?+yz<GGeuAc2Kmp0MY=iG?!!10pG(Z=gGz-0d%829-1;{dQ~A#)clwnxy^X;bFC}V$+${l6PtJOy_fYkq5Do0)bHZVmf;2VS7INwWA)PRFYeyc(-qpd*DhhySGTP-X>(K{`C5=R-=#b;TTw3onZ+}e48x)^#DuBYk*Ji2pO|K@HX@hW{gJNTdgXZj56zy=7f432#3yVF|G8&aCc`*aOm+ome=Jpx9$^ml^UrXUkXe>~`|re<mIsn&(QHLx2CGR>SHP)j5?d-mnu{Iyi&m`yq)<?iN!Glg4e!%rh7}d1K9nzRVUY>lX5-7=TS#e4<y8yrA0-G;)l~$iLWP+3Rg&yUk-7m_Hv%XfbQW73w6kLeZq8PSUB#RDzkBNZAQ|4qr(^~xWZ6j(PWqLQ+3k8T(1a3)>nSDg>OjI1%YhW(nMx8>Qo><E-A!FE27ByNQETq#JahQ&;u=6mw`7WLm=p|UYD?AJk*SiC!>kEe<r|WR4-ep&N*|dztq>P>i0N7lqOVyoG1d}vNnQrmgUV0y+ws}C3|KR_3g*SHpcHJ9I(r`wR7=uU<u|~1s#?|ry6M`8-53C!)?~IJ=Wm6Wn<{={vIeVFx|=@?^{QPi(M|6t$I+M7d)vv_lUZu7njIGVfUlWtN;rN@C_)^XFtiDwa6`sH*hhdA#L-=XI1$Ugq?-eAf>o!hU=pt!z9CNZrj(aq*0qPM1pp}0O8Flz$5!4GSrKf(qpX8GKXO(NY%uyctt;4dB)VERd1xlMEAO>SZ8`8P`l5^h=^~+*XXtr%(T@e5c)z6~rH^sESB1^)$j=oB;KvYKj(!4t_(Z5IC-NMDqFM-w47G;;%^+YYve7s8USxWvu5&?%F*0C|0mr_&{MoH+ldplN=skKav;KL(y(<a{b9C9+lL#Zr5djpL3K=rdH!Hz{&Bv%D*cQ>JQt>ln5@++MGPpnwVW@Zj#%q@t1>Fd7-6HzppPQ`hQ@#jR0n#=usWHu1d#O_lfrAL|k3s{j$YuJW5p~a`mm1J-PdfQR0|Qq142)5TI?Fgr?o^bilMF#<S=B@T@ej(hq9m1<AVZ+dWWRwJ)OyoVG+~gt9z6E;zE)iUxZ_8VwV&aOAV%hbz|&%`wuV6i|G#T|>b)p@S5ZwaCoB5gAncC5flw6k8`s19f!9aUuJs5J9EuB=X5f*b6k$zBulWO5KEwWi5{#ps%Df?DzS?7ix!X4F%(Ol<e<aY>65o-nCq;ozk>@=q$JgeR(I-c?xE1o3JV41OO1ioSKd4+VUb%kayo7b@NdGY1tN%3CO+?VQda_tMJ7vTy4HCj=#6QrEzrY>>b6_Gk!AEkgZaLF9K^*0wwn@`m>Wk2Ud{hJFE9ufF?{azNE;i!_X5-R<A(9}+%Herl0%cKMf7hzYa7E0Z5o=AmYHtlX3LQMEjKtl)(D0fxzjM2jD?Pk-LLUF-!a(Nb`eBX^2n%rOsmL|OEt3Ugr1yaR*5wSgAB(d!5_z}K4{-!9MPSJQ6^GcIHLHY4SbGlS4~r-%qB;8JC=r%4>6jlvwS~n$T!eIb5i%8|0gLFHnuJUhYRF$;r^$sif(=PwFuEF1{449vmDyCPu4VFN5fPWn+f&xmQo+l=Eh%hX4*w`7Jl{5*Z{YKafSN<QXIod@Z^@c2S$og1;uzLOrZ}>ttvT<BU(?H}K;9S)ia7<S_6o>73p{qtUg*nH`OmH-9_>1}uV7gK?v31SEC2ZG4(~IQUGcZ!f}(TG^-o{Eg&-p~$5_xFmg^xR=Y#rB0`!jl4?E+25$(fBn`x8L0Wly<8(*>np(l{O*{{`%6a|a#;G1>V@?F99`A`aF{0`;gAb1q&-$?7C20>2vabTgLW$F@S$&rxJ4KTbX?AMd|7l(xe0%D*IaOP##<kPajj^<A~gpQy>;cmItk-+{7{jA~MJUEyLQyBos{0=JA6UzyAqTK*so?3vWL#Di8mHf}aaW<~1Q;*r`7gNffz>8Ke%scsHBtfAciko6Asq(QyVBvD`#h}UJkHgRNaN&@BcMtsiJ&>wwnt<f{ItgkFn$1F~iFZnJsiVtjBF?YVfks*-hG+E)2-0Vhx}8XL$^N=Ppu!_Cw6c*d0Y#(^h>PV2&dS+^?lVF3N^Oe1gI2)RODk-82-Os{d2s&yeffcxJ+#-ex5tTA#;a-k7fY_7<yu1x-|!jL29ZRiHVb(5kRg_Q|8x9{{*rsTBQdivulZ8Z2lh15R4T}ez=MGD{L63w5V?{Z)w@%;3lS4qvsUZ@Mf&q{!%EzJ;sie7^_S}48yD|Fp?SpbTSBA6X^l*Ja0hD;&o4H7*9myxwP3W%OLWmQ+QxGMoVFy|C(4ufPaGwIf4Fli@>yK6V$&!_lxS)tkb!oe=QS_TmNl|p+ir;5TQ!4a2NeU!-C{an5|#rdkQNVFwmcipxBw%XTi3LL+N>Kfd?;1$MMQ^$81zGsf!U7*t6yNfc!n9$3WT2^rDllv!$`uFp<GGVPva1ookdG42}o7JrdU>gNp=QzVmd!c)JA>Ge(>}M<frhD7)Weycx?vvN^xn0pqieX7${?Ev_RNJ+D5Jj%Q_`v5RlNVym>(>cG2od3H25+m8MPMYKWJl8PZywz4gvnt@2m9Cl}mpeh1{%>ibP!h^W~|lYnVrSz{f`o{7cA8jV8l?7Y2kI{Fvk%q3o&A{9zmiv)Q(nNpTSNzW6`&`6&ae_eMs<g2f4n4ETjN8Os&V(a^2L#hi&zmm&J{^V)5CL(JbJPU$Az*@t1wfReYIE3L}yl~|!twl@i$7!2GU?}3cshSHj0v65Oz-1Ix;uKC!34<g^o_vEu!%NZRW6~$_IzE7*9FZ)w6AxgsNlJP6El451Fu4kUSfoMWS`1<Y^pDl2*TdQwKS(1W0EuJ{T6R64bNIg<-<n4L`?<o?lgXaEI-2=nS<)NJ;_x-e-9ldyJ?smibe5}3s|qCrGQeY_o8xxT!@kP(=y*F%g)5!53(|b+f~cfjo|wngG&>ke3l|$U10`DJ1uV$_{++h2ZRrgu#e1ADSKR_FMZqy4KkEk8=ha|jnfzC=d-<&S)@wAPWNK3=(o)r6!NEwJC{d<J1v<xu;`^O|jADW(47#NRdzh4=h3?~h|Ha-r9}a!nV0K%{GQ@FV<4(p3eO{QMa=W|Ap_7H~q5W(dx7Sj2c>j|g2eIm>8oHO#<W}@v!(9Tl2blj&D)242@I*8zT_6E)LXPIKl}b=#MB43$%%mo@*gY9je!(F>M*LCIoduA@c6eQd#N$r1Kep<{(Np%o@`TwbS$MX^S6wqvMeueh&i9#NrtYA>N{HXay5NVwDUM}8h#t_$GCmN?WQ-+6!IY;SUQuY11{jp7U!<gwsn9khJIVm(N<jvg{nX^qfhpxwE!Ye?fzA28jB$ut2NxBN{T7Je-Emf5WSY44R7&y;W*&MFy#6~|2)2%P)VHRFWSK=huP~|i^T2Nr&336{pCIb^!@{66|4t(iHPByM@Kk0Nl7<gH()1+Km<cJ|`FXL6X)^b-qs?pa6p7Jek(lWZIfo!a{!C9{Vv)vJc9w-EV}zHXBoZ$K^2abaFG>D`Lkm34wEU!zxGXy}SQ^y<AJcJP(w9s)ZZ2wB7L&x?_+5>$pV5eAjUY%7KBOq+GZpWPchb5HGxvf%vn1H39!D)L?Lm~bC>^z`_+O%-c4&f`?5DxR1L4_nUWmD4jd9EIDR*QJ16f@OXc2|sd@c8ItRG8yZt|`2LKi??$#_z|$iOwIhsJt{wyoKR-&ANQdmBHepjw5;GS7dX5+v(kAID&j1-nJU=pXf%7<N{V_0bH1%e*$d(B!3B5_WUYY_q|r7XATgLObu%x#eNDNQUM@aRY3H7A>d3EmcZR?D>=vobiJBdBaYt(%3+98{B%}HV^`+**aTAi4Jw=f&9JXu9+;hiQ^WJK0S2nhSV~W_~(>)#aON-Af|T!5`vLZ5`PXb%*r&_>GRG{15z}p!OeE9L|IM4sxQiA*PYm&X}n__Z4<s88QLx>YNO_~n<m|P#TLY4*1MuoA^ro6oCxYIRD&B(D^SsaiF9;PE24V{+NJ572~aW}vx0i#r7QO{mC2|!3D6r{ZrodAt0()*aq&!Vgtzo<B0|6Sp#)o`&tEOlDf5ir7RvdJ!sWohj=j_1fSc$)Al6A=6ImKfC?q;d+ifJIF^;cFYB#UxVc;v+r^dEuLX~tj;2dGib^(F})E>f#uwGgZw<;+TpEdw?(yFlYt7)Od67i6tI3%PxDE-@=gH75Esi3?)BmuOiEEr)t+CKz5pg*C~20$?_r^$gV4iply7A4f!LdaGni@07$g!s%y7c0*=2DnU50MJhGGcy$`GvI32UW>;q$Z8{k$$@|W^DiKckl(c^Of=GsOg(x)r&xLl$iY*e?HGmC<Ciq-WZ;ZSZ@q8(=nw4`l#Z--h5mY>RdLOj&NN{7;KBxK4JL$hdVk$5B-2pe7I@(!-2Fh@oCbu%o&zI)k_HRrlx8$N*wotm>q5R6VK6r`L4eQ9um}wiY~%f7m;xm9`x834b?=E6xIX4gm7;GC#?q4RvyBu4{%WAXja&en5_bk?zM#J=X`9w~7v%eE6i&4~!X}O~ra6qgW46=5(4T2OyJDt7!IEV!n3xnxm#+R@Z04Uom#A5rpbeGURGQS_(DdXldeoy8JqpV?jM%lkwhOA)PGiZYr3?2UZNfX2C@686<-;AjKbRb*)u&vgKzHIPPrM$bbzhCY##dS3?I{H_goQa^r7Xw)bFc(%S}flwo^av;sC%t57SLV=iH5EhrKMrEQ;(jk=)TebV~uwOA|cK7!sjWq*O>qMTnkZsR|b*i0lyL~lJxa1K7rOo#5&{}JXi!rfsPg@W;(kOzuvM`hxS90*+WAH=dnmyj<|~<MFw3AGJAw!_ta1;g`ON$RxMNmMKxlh{602NHoL8kz?sfzKrtc2N+deI2tF%hkOL9jfpshyRFkxYSn;4b=)$~-S&XURkkU9_-(Z|NqV^m4kW6F10|-^12P<VyjZy7l3L`BiqM%)0&khjA%i&|f$C~1<tc((VeDe3>4+Ge;z#uC;CngmsbKsd5tZ2#_MREa1CA!n}8Kt#EsJ8G3rEi*f6Lt{N{dy{+8&nxZ5!i7ORbJ#&HU}IJ{z12cFe6(1C7fXq^;Dt_I%-{HJdO7>SE!Sp_GG{pcVvaLJ;qZ7mo(&9lw$5=*59KqfQJUo<oKmD;DUZ0K`%3VuL;!~M2!~A(0a^iqL*bsBobP*oePUq+tM?Y9ufY9JcO7o$qB=eLpHfotr-C?y#bq7kj1MIOOiZR-@C*@-08clh;WM<$X<gC?WM+DBPUrE2!K9hQJD?2+-7KgmKhPyWlmrtC%k&S-p^6UK#_>TbC+#S8qb@u`g~omqu6jrH%)$G2G2Fq(Ga^D#%s7<a0KfKOp`3}T!m)2LKx6zqjK46@*KIU4-n6*FIJ}1H}(<Q*;P*q?js?LV75!|+w-mt6FwcOE~?bxz()q&fF>bsUhIP=UV^S8Ti?AG*wJ6L=B>*~vJlnTIqQLn&iTD7<nqPqXcl+!W8<9a0ek@4MnT$R|LtPG4)UE7^1$<bG&$y&5<r0aQ(@!SwuVsVDwEia4q4w)1_Hg;-v`*I6<~`$czG%t5d$M3c(X-<?ko@2U8SD4><>%32wt{x?IbB0Bzf!WkdY8z??Vbg)-)q5@Y32dRf}>}=-G;Zwyzv)<GM4Is?lm1=lkw;)wE};Ba!Gbmom#LJE(hA;L_g`8p5*GajlN4)6GD`M-#;@wIr?HHA2qkmSoUllW`ARyf8xi<m}1Aybfh>`mcpMn8_>GA{P598Jh?PHg{WtwI)vnMuU@daB$&p6C=v-RC@FI@rI3Y4#b#hP>Cx*F3=3B0iS3f>J(=+6*`45MPHr~Ot_}Cxy}>@J{d%CP?JHt-`5X_WjUWFAGQH}DzOAPvvI4w8X2nQk7z)Z5e?E8ct<fNMcGmsVRF3h^0q|`U4SrAPj&5{N|l(?S$HAsvVvn;j3l$n0M`+zBQsr)&dX#H>$ZcU3N>Q95z9}DjdsRz5stbE87CEwohdllw+9lWlf8cd=%FYfA_#{me_V5MxN{zqW6kX<z)BC$L?1RF-!-@%^$jfM(p>5FG~v=HQ7m!I=7?CcNZ>MpI_Ib4wDYCN&MNo$f$a3sG5Z=rT(TAq)@ZT52Q=n(7|beKBA|GyHGp50o`StrrF5?U(108?MR=4JxPOK8_C25TQc3!h`nF|3^lU(xAiQ@TV>nYVvBLOS0baMd<1vqFvdSd>A(~A~;u3BNC&NGLgNWoM4!v4A8zbyoVXqZU=mYnbdyE<>nT%NOq|aTI1!1u`vO_5;r`FwiKcY6u{<ojt)Ct#*IjEq`-<uqH+b-iL0TTdM9)|U6baWr0bLs#%6h&5eSFz@}%($=0lP9u}L)%mDosO>0D*Z}X8E)(&GjJ#iadjEVwNpp-@pe_B$07m@^(U`gpsmQ|(`h}dr>pTY9R(MpiLOfg5R5bY<eKUu-2=EDJXuv*eu9;7Vs%bk#T#5tO3FvGLB|K*8OfAIv9Vod$a%nGs^?Fb{A1`GRE)ZxbWnUgLev5x;1fXRP4RMU>^oc@{Ok3d37hT#3(yW}FCNYXRPJ2B@2BqG3GJ*jv*#1&eN`LbKE{vJ>UiZL&0+GC5;f9UycSidt#H_f<P5I`ZCe7q_1e2BN7bG;PAd!B0=yA$^ts(j^M%~Bm)<C$7Kb>e4`bgDDIpevsPGPgjCQTIJg7ij{478<m{K)Q=QIb$uCk8`Ds+mnTiL@cd6F$L(gER=bPa0M`t(l#X}w^|pq#+!m$#jh#Gt9Jyfd*0GATifxn3X6=bqE%6YA|jAu#5IwxZ}pZy1yn+1n2yR{f&l&M5g(1#TFn=7H*LMHQ-%729ij^97o^{uA-&65eg75M)hyWO1B4xWLc_ofm~GoEicr-TpMtW|6HHDi{3ss_YhcEV!VFJP7h~A&_Iwky}D)+)}JpnBUa>+ys_JZuX7-&W6ya3znVia!?C>U%+^~CS=&gw*#63`nXfcU8iyURwnZDB7<o8BEA$EK=37UAF$1fJFL7ssRlyUSm#T12!FWD@2OX&_yy~_h0eagB{_Icd4OtigH1RZ9`TFf<B4lNlSe=n{4C?QWR(e8Z};PE1_f!-Gl+)iKY3)8<$F*4aB3s)X66F={}Tcm5jjCqxBEe{bv14Aw&<01VMrM<7=+hZ3DMRAn66MzkaH;!Gs)w`#9|t%A5l<+hZJL{x=}QboE7NVq4}T?E6)%3I_Y8}#sd|SVc0~&59s(c+)_Btc=>>Zb38YAYI6-{<v{k}VWf8%leClN$a|TF@p)VZmv>6~aX8)Ryb)3cMs<gz*TcO|pGn5WnmW|oxf^9E2?*cf_1rn{g^F+5^%`!(#Al4ZLX!#;kPn}auP-pRFuFctP^jwj)=VT2BKFoJ;!qXoqf-G*44AtqzhtXbxMT#t<UQs~7xT{EiT^idIYACAL}Eq$z2`ECt(Q+Fp&<e3J|np}zRhG3guA#rp%<^TQ-PsF{|{6K1Ib9**YOqjgM>IzEsP80u{M4*^<}mMMn|f^W*5+|waBD9iRJpWeYU;F6NYLWPnq+(;eurfZOrV%HN6|4?Z3z4_D&|7CjzDGrv-~Ca2P=s6BC5~h@>2lZMy90v4Ni^5WGKH4)XuJ4_l_zW07^0^wK!d(dc46;D%be$bF5z-R`0Lrbyi|wkLi`L!rQH(KxV1jI=%hk_cMnd|(*=nZjyELk$))1+Pb6liV9LGH=8UqaEV~ylM&>AD8h-NP~rt5Ge;RHti1>O~0IwSw}gPz>~K;jIxF$B`B*XWHgX~FX;<?-Tt}qZQtkGoXDYD;l&M&SS%2a2+<ct-XxAKrD`8AI5boCa2FyzUa`>RtLjg?2q94+dh4RvG<L;H9>85P%Tn7{y7evmP3G$Ru1!B|P53-|e)y*#;fNzBd%?#(OG4gDsJ<(G!w!0%HL=!xwX6J{fKyV5nS6siBKFEEC*&SbeK-g5vRSkgl&t$)c+j}{BZW+v3$FjlzoI!vM+$NjD(I4F4Bh7y(-=_j21*nc6ckqK=AmU<8&}Q=aJn&|8elSY%RxvbqXfY^ri3(54B=1xSAr!x3VZhEL)<GcbmsN)e+Wy0s|lVxDLYpt9$rT($*@DO0=7<j-9jJ^01l&`5@uMzmY65-ZI975&DWH~&uF=`6;2N4mmK<J{oS!(X*wf-BP8LH*ir)|x12|~^;X2>|83ppBI$jP--QTCQrjmmbRY+;LSR99MWArY_(Ivkur>O7=7JiHQrgVi=(XmSa(y#oqoJH5?!nq8puzToRzlW!VkeItn76T<Q+pB&GPr3gCpc+jMw>C5qBADjGuOi`rz|x#cZLHdOa5?x1Z!(jCyVJM=F=mFdIl>HF?Ak)uD^#D4>92WmenFenExSkyp0PBlKHuF14JAY*x<CtR$_lJD_g;a_HjJSdtg$!Otm_Cr#T-<GE$d0Dv|#X{6+7Sz<Q}5#MDij-KAAefV_8-M@>$byfnGY-67g5Esdh*qDCIHyCye-e~RFo{lDk+K?oi8AyvNR)7I+Zn4oyagZLZ&O__7<(rD2(Q0?iE(L*~I;3mf+A*6T|umIkmv(<dDs?x)j!x4z(J%BnC%>98VPAhfy_vg{H`4rdmi{zV|DF)I_bfV41gk|CO1=%08v5$ycR)7R4PY2%PQ2tdrIG+KjX94ljNAPMt+BlaT9m<;x|3aJw8wag9vV|<={Jj*vu?Jyv&<^rg4Y!r*;P*oE+nA&i;WgTr=wGd(U1*}kP~VU};#&1hYgIZ&a;Vdv+ugSK$r2p=QEf=Jzqc4MgIcpiY@6gVGw^>+i_~Y70MJWq>j7p!3?<N=`mbiS0|MjcF^Nb}nVF0n<s0oTN4>a)X|rO$8Nylu{+?z5y;#k0b&^bNK5ABUEhhVzZ<5Lu4%JvhkLv1Qm~)b3(f}sP8`t328c}S2Y3+lnl(KlUMdDMvwfoH`%l^N_@T!2>x%+;70R`R0ydjPUiQ(&;yDH}W)CdYNWJeJVzw(%Hb7m<zgNi7id4ITwm2Fx-`XrPGyn0MF58Is^>lc5IKmR(e*=RQcmfbvX8GLR;r>Fm?I+a8EvW<CdKye7}1sc^>Bwy=Nno=WBQV}Axji}sO5yi@%l+C<o`CNcx_1Mp7d|H&Y-3J*KM&z9h5Z9ks`cONW%BPw-4#;{L`y8>gTwJWyUjHXADauZt{b>#nb%gbWzKReY4I#t|pO0Ty%ay|8a!@qeqIGRslSwPpZ9v>$FtSFcD7M-&XL=ZO+hQhL$hc+e{^Pjay_R0lL_}UidNl<SE5WswM`*mOa&;!ljb_^46SQgl(dq7I3%F};zRGQjzQXO~wR081C(HJCN)P8$cIJqOP<lflI6M7ou#`w9DL*k)yhLaM;W}5rM%f>yF(1xdU(RJ09{-s1cK>71Al`XC-nH3=8|`(3^LK~cG}wP=56;^JwWFH`FPt8zz|pUfXo|gv{(HKuZOq*6*=a~uqUb`HYJk+{!s)P>quc)KwI&m$18n0K#or{fb-9_r?k-3;%%c-fEHE({b4w_XGbDt+cZI8^G#pxVP6k5P5bQAz-T`<*qk2LJ0!#8Rom8A*cFhA<eHa{+$#>z3K7h)oE@CQUjj8(h*^B50Sp5VsRgIxq@WQ09>0qJP3EQcb)5UmgJZ^RV7&X#oooV@@AxVZQCgUyXuosk1X`=^bvyTL{W@Aud!%}+yQJ}70ro<65^0KukR=hMUGi%)F6ID&V=d4H;!G{<2&+Oppa&~E@u(5G*(S>p&L+41i%^yioWATTI)s5c|k;QhtTG`4AUYa9tH8*jH{JBYLl2Tx8ngts@24GNa)@vH6ygr^&i9JK?EL+5O!3mRAq^bL)ESqSIAExQM=Bca<?A5NXxwXeosIMAwg-pI(f^sthu?wn|Db6a#nFbMre%pQhwB0Vp>cQTAX$9koVa}BV;~fPsw~9OsBwv@;XxrG0zd(@t<D4AljkP%V&c3?u9`6<9y8uMInme^^h~R_XsG6Y)@t{|BP$$=EWC5hPU?{r`!MG1Fy*Abla3z)x;7tz<;4ysFs=XrbT0y^(G4nk|6}F9(>eY9g{~$z-rs0v-Sn37Kp#uc3>=#A(=llIfzZstJkkei*>}?kJcoKUU{OnT>^QDm|`iFrrF3fEBnVqx&=IH!(p~^rx=T_L5`Wpv1xon`M*loHyA_mJyC*YF{&^-YDjT9yXDv^&x6dy<4Vcq@Jz(aVZc&Cng1;{}tKga3P5Zd|)WWP$Nr}$p}=sxbQ?KDLmESb?!;x-}mJ?jIkzBB<>X2Z`?@SkLxLn`nh?D%a|wA~bxl{W5Z?L~iv;vcvjN1SHt`$}4&21JtUk-KVB@h_&rEUYiOyTciWg;Z_<HWv`014=Nrn9H^PgMi)I>ADk}@PdYf%JKwb#V?SpM<?f8M>oFT_S31y8^N{LzS`~Nzvy7-%*as59HxJl#<1ge=W9~&l1EmcK6qRe=^tec=E7F9x5l^vV2PX~%<baTz_{ubIzJ)=mS{9@V%2=w_Ld`?>wu6nLX^8=EXCsx;7A0TF69yx<SH3x(vFy)on-<~fU&fLgj4`Lr!cEFZ32WQTbo{m<Gy`FCD^mG$gFb}Gw{1qkjlY65)B6g4Po>bG6<sq|Ew|GB4-9(Nt&GOM@Cigl^dPLTsd6BiNVp_NjpGu1YIn(4h{St=#Zu&fO@0_!H^p3kogd(y02rHl)jaN0|!Tg*uW;>WwNaBv!MW3t`PB3qezE+&g4-U?z{*$vBn}HqsHn)<Ld%j`ZRfUjZ22v5IvAhMEAw2eZf!}KpBho4k}SI3dtG&TnA+d>Q-QToxI|WqY#D+VP?q#hhjYvTD13|wLd>>jE&LPo@#FRO=vSuzaPpvk2!@hoeEAbhL5zg+2h9%Z3O-tFt%5X_0~Kr?AP#&H$$zfUC3jy^hmuACY#U+LG`2nF&-kxFlB%ccbH<#4Y|KMkF=@kYV@`tFm6pwck9PjtcsH+GQs;ppq)r|L+x@HF4NL7<gd!Uq;y=SkhK1MT#YJAz6f+Qx}_MJmD-`u>*)_BTjH%NdQl_lc7i0#UQcbb5|dzkYh~4U5T<B>1g8RUFt!2KTfHBdUuFE8USFq6t4Q&y&X(6y!@p8kcMUQ*_$g7`Unf;s){aP)*c_#exv;3|{=wuDRzFU;EbHGE`alxFg@J&E87cbTI+OfpzSyt_-$6wpp-@UCX>`}xVnKGo=W8QH01K2c+509n_*nG1vuEJ$3D#`QDEwNCafOld{sXYtgDKVhkN4XEaEOVcM70I{NIsCedN1&P^65gciN<Gkt$+7;Vy9zAKT=JhKa3u<Tvx!MJegfeOoY$-RZ(iir~U5%WN`#qPSra{&`yfe1^~_y1eT+Ao)P*mgRR8#5GcPHVz*`+HXg|SqZKdig-BCW22<3`UY08GW~~Z~?9DAx@=KD42rsvBHG|x*hnfL$1JDD|11yU3G4yB~(l%e8y6HXYsCV>)qegHl1*M8}3@|`=DAiLvY-lrFYLoq)vV=m>pL`3Ybo9-~vT0=c9Hj33Vn20Lesu9U@5k{So%~>Xd<i||9a85wY8ec+Kf4>^h_5L0oV}S&_@ZQ<kpH36D52bjP)<6#r!Rdf89JO5974KN#wTO!rW6%4gycJ<|K4*Wl^rAhbCeGE$&U;fJ}F^A;b3FKS$Mz}hm>SI{_3Tx(Z^X#GR{RA7@V#;Iy4^OtR@b=NmGxr-JztBDF#@ry8y!GlOa^1Q7N8n7!Lys5DN}AHg+wl45v((a7mb8p;{{lOs$s;g$N@c9&9k62O~A2MQqq+DwUyht-F!hvr`jF%#wfZ1;K&`)J@P7g9Z#T+LZ3X=xYAlb}FgI=y`IY8l(5~56tuD{r)G1{8b01```C^&bO6!ghekyeh-H7o6^(IkRyzljt_l9?=kA}L-1b(=l{P)ox6TjqY>&j-A*PGm|+quypJ<R$j<yCcjS6|h9soVW9@(U;PiIryhHuJPtF--KZUVn`}3c2`#Ej?N74bARPH;SkmLS~9NS^^=+G&QKVzi*UTlt2dV8As<ArbX+<pxCv5ZkZoep7q=nXq&+#kAxzfIjg!s&2Ajy)&chRo8XvwTrflFTKgd&htG@I|ICKXzo6?+`*dBaA!gr2k%Q3HiaduVG~AkbUKR3Ekn0vYjDq$<!gw*BCl~n>KAXAAR%NMfb-IdmBnA=eCrOOBTMI^1XiXrO&HVQhmY~qrbM?!^J>+L(#*9kUx(TzJBgK_365H6^SG!=<|2_CiF)ijbxM`;d{<+wyY!>ORZb0kF*hW1k{ms(st5z;zrttbm91Hs?~XIff1MJMMR0hxYB8ywP4g&Lrl)KDl*~$eV*eeE7SGzf-XKCCa&MxHXEy1J{%MryURvKJ|7T>Y86QXi>f2mhqBZte?o3anj3w2YYpL&2zyOx?I{%sWBz`+$^=aEb|8xafj}13B%jn_OEsFWPF;1iyB670C7Et|*AsN!+^0`fPb{m}zA|N^)wY!#-AmjyyQwzX=e;h~HhG*g#%ifHF>4}Itg1+*s(?Z&lF5`hMv@rDu2^eDYoju*Aij`+QMVt(@=jtK6>c;JtVSFb3!M!G3oPg`L9=WP9LvXJ`QQyN4roDy4~GdTfB+H_((xeCSS;5^M3do@!2lV|RY8Rf8A}5#ARQWw>r!Fkx_De3NGF2x%n5?&yvOI_p_Ib`k_^d)!e_U`3r}NdCOq`8!Q#P2!UEc49t9a8>1;R{tFmY&CWKf#nh#5df`m=S>U=J*Lu6C&kqOakI29yRNT*<70YXGk;Q`|TijSLe#-rKL_<(dkmX8k~AS0ZO28d<zfvI4zI+o>vnTBXSHXN7E$0IWV!^wPza>K#@9+nWyheo86;aq@JfHWH+8Vv{_j%$|{?N~higT{N$Gnf(Q3d{#*61hkO>mUS7K@qhM6A=Z46tROL5i991E03KEIne!@{Q>apvc#~8apDeKT@eQ(yIcah0`7DB#bs`cWjw~vcLHJD_*(XS6W$TX?)JYlg0A6IGYe^ySRZ#98|*K$HyD5Wey0NDl+V3k%h${NR{na^*l#0j_ZR7`D92t1BYcz$MK@C2@oIOT(Rbo2Ck7f$JjS@wnZ)Y}F>OX<=(=>O@gbrAwUXJU)XUUqLZ@m6=F%dQ9s9jFox{*RqR*FFaQ3x<NCOXeZ?Z0-&-Q-*e!{mef3lA;%H4{V?bIEDSU~nqBrwk?pT7;~qTcessrlqP@?<yc$pqe{O&RvjcPfe?@Vr@@#O{}`%E0Vq0C)Rtd`P9YgdO2;eEy&aXJVsuz)pq^SJKZ!0TVE58<V&2ZEZ*+7{ZC}71|B0AB6wc3t?9u_OpfL`}V(v(B)Dp*Q<T#Z#mWt6;TC|MPwoB5JeG($@W_qecwT@jT9BBCgU&N2_<yR?6qW?mED>_mk6gd({Oe*nhi;#u~=iwScSFN2u^~A1{@nS_aRvgHA4jp5GLSD_zx;5Dkdf%NOVv<IiJTOK?BKu)g;E$UsIT;cja>Ld$yC@ZES7Y4B1nhB&veB&pqTyc}m;HCXCYEQ+J2aP1NhJ(0PP(Zo@Oas~06Ig2NpZ<BW7fViQtCt2m^H%1}7Ea<~iz7`4LjQsrnFUfHD85Fu(MQI*jq;q;uGu7;=-7*j|@=t@bR3JIPJiBW4$JZVhsBqmLkYI@0Fb9^-#bhU*_9M`I05z&lH({*fDNr}pcU1fapiK<iE;HCko(<OB|)h189EC<7ZQ#bnKWpEpcXXiGW4Gm13w1lm}Io*1u2OT9<k0q)i58Q^RZbaM!!vcnljSZHWI(oN}iIeRRkN!P7Lf0UDJKaJMe-CGGd{3RdU*4zZDClHwY7%GZ++-wbC3);W$0TY;DjjKSMVY920p-d^$+>K%S}oFMdeB8<(fIDFR+XeyNS0;XkFR~DU6An8bfn5JyHzk0iDWm{Qnj+3t&}LGiLz|7RMS1z=}achb*|_YS1XR{bULnCPMV~u0xL!0eLq=zC!6i2W>qg1>5?d%h-r~JvVl~hm^85s5%pqU+HkRz4kZ$=#I(_PtR+pARkBw5XiO|sXc^_MEaowz+LhW6bDOYA5~pr-)zCF@iD4x6ls}}9cfqikB#OO6ZKR{PPEtpF$G%MOo4Tw?m)+VjtaaSSg0QxlO$PIXP3LO~8PbnDC-s&vQu<G!PdJ;dhZ$w`ZvPkOeBYGDW{=$yk>f)s;mpZ&u4m{G#YBAhpeY{gCjlRvuYUqEr1<#pL4XpFekQ+|mGU3A+iZ2&EG1z$PIa8!)X=6`>Ia5%A{z{eK^dczE}Ks8lFC8}0D*(APT`{ur)xQ91_=%rq5}{BZk%t*2tP^??1MDA^fy^X=d$}f>M=Uwj_vZJ<LC8ab3VAyI_Qb>NeOGA*X*(#Quy3~u>EcNoIlUy#}bx=n!P`?gRVX|1slCe(2(gY?>@ytK@?#_6jfl5;4l$g5M`K{wdu?p?ivOzG4ddR3iQ@MAWp<M7+3U7!B{Dc>C}EwWZ+CNOf+`|Dota80#?u|QPDi%P{Ln@Pbgi5WTJ3^wF*t?cnq@FUu<Prbh1X*S;VO=3c*O0a}iuf=DXM7vud-bBCGLWfB}M0)H%K?I@LNXKZG!9JY^*DbQvuI9VDU$kp!3o2oUiXXuwWB;Eh39VDhnKG+^$Z4Pf->T1LaBp6&6>X|n$j>wynU0`MS%)_6{>YO#_css;_1`$Dk=)X&9sDMW1pr!hLB({W7BtSOFzH4F_CvTJD<30z@eg2luIkpWx{JQqU?&uF0u8YpO>5D~Ex3>P5Ors_o^(MVh$nsq8sAB*z&P$U+KRVy7n5=CNhcyL5~R+5n5d;9PASkh*P^F{p+I<vR7kG_>oL3-3EZSS|=D@g-oNZ$ms-MK|bX>3i-jum8S;=t0S$4Q%M#ZA7P!1=LdZCQ&?#%_-pBSt87-92jc7^#)9jvA82Tc_GIBF)ACV|QQAZXS&z0>Y>@AIpR`(IyB;K-<u6M`pqS0%#l|vmYHA(QYzS6hbf_7Kmm+Fd3o+xnL-WFd+-7KnX-P9Vo$u&L-p0EJHRQ5|AbGhi1fb`Pf(zBuKab)9Jv7U@VJ8M|*q#!B`lO3O)k0^3EeDb!`H?h(O~w*4U@XwxU#zxOc7HR;$FKsFJ9QOEvu)+-^Iu>S}Pf4aSCGqz;#?YSKBhpR)-F%XOVw3!_;Vi#QUOhc1zGUw+Ai`!nPv%&+7MU23I8e1t_q@`^-pRLP-)D?L^vRboS^cXma8<&<%D_tl}yvHLgg&MO8D6)a3h$RKfn0)k_l!J=FYGA;%Tma|{&^Iom@@~`k#lZz_CB3ZTCA|hUbU=2jA7R{U55LVSL!fhKW#TbseZ)Y(UMeH6D6}@&V&hA<ohwa{*=tT9@=JSScGLhMFq3gYo`xP4H|3jy^^SE<X*m6{jwxi}dX_^xIzbv#Xm3OdWcXyVHwO0Rm_G2isuZlL1J1m?d3cFIFm5W+0wimFABUOo_@)hE0Y1TL&J#{^l=b~M(G?82&k|}pW+3r~^E8>eK!xu7j+8G!T1xQc;0F+c%EQkjJgj7)=C~-QEntP=r%>`E%m#JOA;N&JsYLBEVWbMV`N0v_?Kb{hDzxnUqeD0F+chBwpZdF$bqjoU3jtl+A!eJ?pDCsC_4Fswc8oOO|+bWG!YKB_1>ROIP!gQ`pN7`&2i<WmoJ{l0Kz5RVmR&i>)@Lg~r*WyTstQD$s+dH{U+DV(VmLlH5?IlyPk-0t|7bXb~YGaL|2Gh{!_GV9?gYo@q*q+=8sXG)|#$7$45c=Tj*)(i2iMXBps#dK?t!s!HVl^u#=v*R+?H;9mpo`v81+j`x7tL8qov3~BeTq%3KSu$9T2nK+%BOV&B9R=$RWQ2P4M1G(-lTn3LzuUWmXK{UO~R<P#qC`YjlYUoSg{soOW&+bQfm>arbd@`YqcGuWSy#AR9-dL=|qo|R(%*?R2QJnk~p5756@QYPHo#cL)p+Lg%*rWzP6K@Wkq)%9h|)F+Re5w(r)qh&5bgouMO3okDrvYnP1BN_@L{sw$189Kiz+}hGfs|^9o@Lp^Pok2TZ{eEGx`<klgO?WWVmd*u5Y8`?r6Na66stRG_UMK75EYoJj-G(M^i&A<<q}^WWGk3x!5~8rv8~<f$Ds&&u|A+PjBs-K|xk*hg2&{b+?++yBd-l#hc($7Zt4LZV<%WfryWS}exZI-St6No|(O>b|!oRXCOR!m+r7U!k{~S*g^*pBijUYSjg6PpP?qqLw!Jl)FZ)TZfN*G4bOVvRtTi7}>EB0RR91lRy9%9wrnC#PMh}nnhU}=?COt$WseYMdVm59#Rn%#WK<uWeAW65I`V6002O94|DlJwdEh4LVY!lS`@Kx!Skx9DX^2B2?{vhVlZBn0hAbDJ~^G|$HvnGs)RhC$vluW5Wi}mWXSH2Zr$7N{DRi>z228y+z_&w*|!<ReENp=m2Df?oO=4|(WAPGs=()c<FMyj1#IifZ{yEB=3J@e^rfrk&Ma5|3=a=p2nH3!qk~FU`hVT<k!Zv)kl1rNu?2(#!S@Z&&@IXekr}>BnDlnsDrUN*8;)t<4nf#*{}?54f@)Bq1Xsll7I>A+Rk)OqpKJ?4cS@F|zP*Aes$U<F58I4YmVzU6&5O6`zeGQbZ-h0cb#@Aw(*)k~cjyM@OW@hz_aQ89G7#x<6rzx4hTpgMZ6k`$=m;UPwqqJuZC3mnjcef4ow_7*z397h7PxWp!Q6=X4;Av_v3<SU9>;b2+^o03A~3=(22ZxM{3f%d_l&W`mYB)0F)VPucY4igL6K&7A|@!td_0}pk?>^5Vwpc3jsyF?eAA4lZk@8yukXxMT->6#&W!k@JOF*O{Mb7)WR&%Q<MCJ^rY9_2kzTOq{zEh^25k9K!c<#-MJ2tz^V#A&l}$oiLG0FC-W!?9ho3d<>)k58w{5h2@b`Jau9O#DltX+0Xo9ap_Ff^fV$Tp+PFw}#Jx$V0d69xCb(9r*a1*s*J)9<D0lzlLGNxex*?{WM-2_u2K1Kz2A?Re1!yRl(xVtv42(Ql3WEr?c;{VDNywy#d@L(LF(05`5PD&2K?_ox=41^*<hcu4VG}4aNuNzYIE6Jl%Fk6D6sqLtuV>O~;M-0c(%z$2lF2V+M`smlei_#VUtL;;+I1M&6f3N5H@dVjXtxI%8L#)ls$4)6Gl|&6U#@Ve;GbLs0mew3RU|@w6?+jPN6t><R68S@iWLxXsR8t{8w`Fb$bD)u+y&(L-!`oA7TZNb1AqR02c*A3JNsCYG<UJgF$3%czWQmH}t-NGTKWnCC6*<C6e9E@m^aYRxu1F_c4@qWZSZ93CF#jt9$CfLs%m0ESLqy3jMkvOd(lh;f(7C}L5g&MTZ@%T<3?-#HVDQ1JI#n2UwqVP6F&=;$dZ^hh9RB)srM$F2GHseXpyV>9SSOz(Bu45vxpmSAq;&TCxl&-7*78+I`V{`TJ>?7+h>nxlUp!*8G(<%sTR3tbcRvz{R0ZshB{=4{s~p8loPaMNyNiw*Z#=6Y_Ct;P-92T)<7Wddlr}}hNY|1HnP8V1qw2%ltT&*_mF}{2IaY}(ucV4g2kRdxDAD;F`G~e?JoNu$BttY#B`+|52Dm%?%Eb~ri6tVay@}zsn-D1%DmOb6PFQP54C1Uf{SzEs5Wmc=2#Z9E>zuCP0t^b{GqA(^oj|?8-4iMmpaax~9=u~0CO2O4IoM9)S~|4T?eAp_x4k<BA&7d^qM&IE9hkz|%7vn)Bf2(H3t5x%;aXT`V=7UJ`ZUQ9#td6XRE{79=eqn$7YlA=<hub3I{1EiC1YWARxcUfbYfS!$otaA{m`jxT>|s8v!T7iTGKNGLy2A7A6X)^#CJV?5RQ@)`<a*EubS!@lOJ{UTr3|a0H`;UUTptl^kS`C@4D6V@zP!D;JXA1o)ooKH3!GF^JB&``l1=!bc?u*c+NAX;GvK>wBf1{nbX>|d)N1TU*?!Oo!af|m{~P0Con^EWSdAkmjDHrF*9uFH<>bK#?jIdbYzT~XE;GF7jIe5QG@-Mq*MqnE!88+dx5FXJBy=8@A0&R7AR5-C;Ig1LJ~`H3@{bEK+qIxXOe?xx;7ZedLcUseITt=Bj0}w`T&O_`1}K-iKbK6lwrj(8^IIXYP?jQ6*$o`OKsf8dH&)moQ1FjQOa2Cx^cCt*Rfkxb~I+D-{9-CUOQ7c$~aRGTr2G;ru*swa=r_S4`ZRJqQqvu+rJlm;-+UTW(PppX>OmGh-IB^{uLazDpm(knMANCFt8QIp%QKIQbA6m8gOohZnn0`MB<7(qgkdLUk1lp4%V+FM!~jX?p}Pgx?sUS4IrAGtphxFiNIqYwva!c&nQ?h-&{q>BGobu1a_EKyI@xA#7T{sSpmS1qIx5d%l7Z4Q?8POq=r7*6*vd2-(^h<!wm6g!GTGnmDrdt7{L581b~tnvjHlyu=}Wn=7d$|ZXnscOP+|gY(*a6e)2JKO2Qp)5+Y$uWv?7R8?z7jbGjbj`N1>2A2&z-HC-~a4hnf&<sv#lQ8!jO9WFSIVI)99zQO~K%b@kQWIQXOk`2vFJHt41HBa81q`5-3#$@XHJ#wKQM<w<daPnXTO_p0{TpDDJABl!K!YHzfc^Twl$8P@r1UFo?KG8~|OsRK1mtn!5KIJkDrH58F;@IQV4q$RW6~XFv4ly$uc9sOWHX?O+9r9Lz)n=f@8I_R(sPBR*S1x0P*3770B3|@=D%TqMbhjA|AKtmK;>KKZOwaP%5y7x*;Y>+Zc2+MutMc=gh5vi~UsA+B3$OHRvstNKI8cbKrv%3=C(zLAX4hNpMvyd&#h1YW!%;Qp0+ww?`y+O%AaKEBhc&7s4a%@*mj*95kq=p>FHTCT(9AG{v0L$^@UWNQ2=*hRQcwfbVx?h+9cN1}Ej;+YV?zIJH`S0Ed(*`w0QE%G%?!)Zb1iQ}Ij28mJ?jYAFkIuAW{C<}BC_FXlz6!EX*J*%XS3f;)Yqc*d868_EUyT?;1FQY0uBX7MA2BjH4=Lz=b0MRL0cPjARkARoW;B5CYwq%R&Z!3=Ai|OCUO+Wbm)Aowl;TJ+NE;a0N8RFGHbMiyBH9jb4Vb_PEZ<WrzB?Vr`!i=7RRqAjcDrk=F)ZOSa`N+p~-76?%XkMAYin-#jipnG(c~yH=ZiwsvwJT;aA?^0ra=C2+0S3{D~iC<kLpY8dSJT0b)=C7rT;8VP3#y12Ih|YCD()&Z~53Y3dD<*>)-k*VypQtO;80E8<)!nJDr=ngOFeIyjD<?tiy6-1}Wj`g}hkqe*|a^emT_QRNm+95Z|D7JMT}zMfl}Qlm@3b&~^R-0o^Z6>q-CUHy%sROHg_>VPC19$mZWSmkIF3cO4|yA-}O)=bO8m&&SCe8O1ci?a!FE6`OCX6oU}jH0?sH`xtfUJCiar!)U~hV2Brf~v4nu6iCfn_AOiYd5MOg3!!+H?57LJm>2-r{HmX`D{&t!W6RLCE(jb&$f@-sE?!f>ki=2_<LZ*Y=T^*El(I%Gz4avncrl6N|<rM4fwKU2*1>@5&-WJ%vjYSYf@HLZ;;urAk^82t&|NKkZx+xwM1yBlh$XbDH4A{L6S>6J0WTtYE&w~4$?%yXFx5zh04_Do|a*#@QRw@h7Enm6VDezrAtX*E7-upxiDrSI`J=dOHlu>b)EG?Au2+>TplUVur7cF{Bl03-bY<;roGKJZ=A+qod}hgJTP1~WEz2B-#cf<8H5C*8L~(5o0({dZMe}e_`Cu!rcM(ou=&3Lmp>2Y9K5nC*a|AT4P`~Bciw@sPVeBXleICuHS~u}^b9>2;h_k1@+S87<q#Iv74e8kp~YY2*W7*_vqpMqp~@dmWPV*!Fb1*twYiBbe&cE%HMfmNIZEK_baJf`-IztKp^j+6LQ(%k`ejPCKtfCd%%#$Ydf$^sPU)-3JlDZhIS>iy4z1>JCY{Wa=WKOTau9d89GF39iz2Tp5ot0@x;!6ub7T+}Oy+PZd{94Qx=GahU1durPOPrq0em-(7soSv^tyCA5%t-r-dV{9^*f*c=>l-tcJF7tT#SmG8Pkb0bw|;BSvp5Y@S%!cDWoTDbk{u$bRJrk(mpjq_#*^(!L%L)Z<E6a49BFPwQO1FF_T+PsIaeFa15gIe+zz-LdKAsPKvb|h4pQ9kPUzhAhB$-%AY<cJX7b{8cqP=D$D*erx`P9csk&}VvyC_qnz48{&TvBiAU9QV|hu0Sdc@B-r4#-+2nIhBcc>~?TWrXgpnUXpdv#!kcL1N`|nVK)*bz|fK@9-8dpnI@wbO-RoObx`gE)NEDbguUZe;J-|A`7ZmWuSsno`Dkx(G9>S1};9M;4LwF$3L?eN|d5!x~ZGCbUm8B8%}YAj8tzKn0_=f@>t-*U?;Tz3l)Z-&PY2wxRPA+Ni5PLml@A+;9?SOG!94Wo0$vEXB!kyhA8Iqe)QFB;UGZ5&3a9&F+A`rdQGF;g)=>#QaL_m<))BAx8FxZC9VNB3;2wm)odP}z>?NvQG_!nwR_IEqrbKB2MZsdekigi$qIGdQRAoemKndu)zcF&SY$g~PM|7Bt);<MoTGhL!nvsQX&RLCp`7#%9<G;W)&!4ST)3e(gap$T_NSHwM691RrPD7q4Sxmkfy&a9k0wGBet>*4y+q--1&BHX(DSh9!Ove&j39J|q~hKyKEly$j6bZdMKR{QK{WyWQ22KO_CGVbov!+ZwKwjjhjJ8;)JA#98z4U5)>3v<r#h^{H0eg;_?<%-NpJGpbp%XV|u1@?TV|8()668>T0(BR?=7Tjp&GRf+0Q(L(YOF{(iAH3s1{VN=(nUt!tq)@A+c2<tw<+ZTI2NGV&KlS~4z7Dy~t4qa?o<uh#Msk1KiynIO8SmKjkMJLz07|4Ht@BQV$dcjCL8UTAu^k6^8KDzmUWd>a5aTH}HKghS-zx7yjT9Cx9OU$UZ(>6^MS9%J5+&M8hm&-sv;Z>J2CEHcXc{%fO3C^(XeuE+#^R*}SzqaeCTmZstWylA;B;_ZyF8}Ke`TFFX#ySkbkjUDU+zDThDVndukzsaR;9gqkE2Y&oPE+?Gg9^7ykwUh&pW44<7ebN-T0*?ehI59elDF(t{>9RqYFU00mCnHysN^uq!-Z@UjmEZOg>KrT2phH~1Eewlq`j31kC38OqL2`}xj$!zM@3ZQMQe}^rSe_UJlZ2aiI_AaSd-2SLXUd*hYi33XwWUv<~f#JgCQU%cq)-`-;j)@RO|e&?NIJqQIW;)tpUjxep1YyfVI>;%Od8B%gu;XH8Hmqzuy8T`@SJjUd|w_m~`IOA0;Yl4c>=VohloHm87UG8ITbLb1oVQkTQ)M@+LS&aHK+MK-ncPR`Ru>kt_A`tPF6lCkKJ-aU;tT#DxVa6a@k&lMh4Zcc_NU@jbYFau(`p3m_dr|6-Pbj@tp4#}VpkvKHv_sZqi|IaNVMFvt;ec+v%~JsZ)ZIZ&2voNE3yCh2c6Ho#R{s3p+&1OSD$g^>dQ%DDWD6AqI%-#etF*@m<kQ*?r(*I9Hz(E_c;l_AaFHDOg5d$LMf+PfEq6u|bOwa8?gnAxnbA7#U1HRSJihKnaE+|ICmA){&S+<)gqaz(7u8mXsM=P(NaJ#O_2wwHKNt=R}4&qms=I+v8i>3g3TX}g+Vj|VJvqHTgxtU(}W>8rf-FZd^-HjqO3V@)1_$FLv?>Z?OV9j)fY?pw4I>N`ir26}8q)k0{VOAax{z9+Z&#6vkwIpk9wk6*tP)xS8s225B+_eckRrbSs(@>H;ZcY(N6j{c<P1^LVDn#(o%mX0wrS%F$UzWsqg$2jcmtunyZNcsGz#eh;^7)&G5oV4-f$^?d%RcwB>8&jPvhUXbgAow8CDP8cj3hdpqMHFmcZ2M-R24ESt)Xd-VIOv4{@vfe9DshNDJNygLg~KEzjb&<WJ_i8Uk%7x~U~HN*E2g?*_&`#sOU4^#7;fl5rrI{`DbdsAr0<=Ix%;%*y#1Pllj?YgE#xF#Y^HZYh0a;@tY8Z}7G-P}t<1BBTxd%S5}|Qw+Y}C%LyGWbjqsBds^4MXFmHo<b9iRT98;xS(oUvD{V>81R*Zc{>g54WssDa>kavVIe$C-CBJ1{%=(<tTfXjdn!b(4w%9!+KQh+f1l4;C@5P_V$@)tT$Tz>vN&i5wL2!kDfTE+0E&KeFM1ikCWDBhs;eI{E?%2DN!bm=SO#wBp9CgdEa?P-S!z<Rer`jhp_9L?*!X?kW;h9^+FA0FO>pEjnvKRV)jTiXpL06vIl5L-_rMY(AH=x=bv_2b>a<Z=~Y+hX#o+SCowd)Xd!BCM9Q-jQCzSUp8Np<*L8B<cI#mH;GC*)4>`vT#m5LG_xqOa%N$a9%q$ln27|w^m}+v4x!sT(U<+w-X{h((?)Fj#MrZVA%u!6#3H^hVuQ+DJcZa5`0n60fvC_&3Ma*BBI=3sh(o$v32BV(d-9H6R(ec(n$<y+t(r0p|*1C7f9xi%8ld|4)z5ETcq=@j8t)g*0z=tp2#K4J;^y}B4K-{;r9JK%TC^BvT(m-aSIhAs47w{?<B}n4I65q*dPvy_60l*OJ6qg1c!l&{QW@YVNd$2NyQ@LjSz~xRi5xp$24{CnnUWrTb;7Cl$6Iv|E3;s-HlhA=h>MIde0U~n=~|m@~&v*uSLg%k1lGOq_JPjyIxU<&nr;tQkR+O^Im^Qa^}{UAihiq3ja2@c>B)14j13h_R6Dz;s;<PHt}bgN3ZTM*zt}GgYHg~Ac`I_3gq@E0IoDBiOjTRXo;R14f+zuoC+*e<-{Cip5&kiou-`rUW<hdu6C<Mjs5zj5gkbbP_(HSDn7V_lNJLlK`EjH7773NEZkKt&=Ox?APp4=Ge<D+s^kXfMn6H-5d{J;*Rbo&!cYvk0Lofe<@3^jntBJ!a;1;r|7wbA35eE}tHv26yq+i7(taqS?-ee#))4teY<QZY{}f_{R#TqQS780O#4+W5(14u<CW|$hAbBMYYe_CnAM_&>a7$^>{YI&>J;|CNZk%=>HbQTv)eBO`y0!A@2jA}{VFYpVuP=1}nGxQC^y&f(Zr?8tG#Q-Xu3Me#IwOIx^x<9GGcVt{2Lg5IBAW0dVS$Y#jjpNAGhxDDTH2+4Hi9|!F?K=Z)n*z&oJ=hUZ{c7aI|=Mqs4jhfX#wvkzdRm+h-!AsK~z3P;qRbf5q!`?*tBZ}-xg?+^d#<J^z-$m8s?5`#hTs$2rA%Fled~(Z(;mfz6gZi+2dbjBkDn9mD~CsMW5j4i`wGZKe(&A#e9Eg!ZphMtyD!ZfY&I{N33^bltyWC<8^iljGXJayB_xhAU_iUvPs}Ia@Yv-4ObKuHoc~s&dh-bjD{1#5h-2(2k_~68$%L0Nls0^Y_3jg334$5wJ2om{@L&ud$Grv47fdk(ESSCtZ43aMy*KH&?Uxf(NT5)2^2tU70ZmC%aA!H=n_OZ#ER={&*uT`J#BB=4QI76lRJEhV*5TvH@%}Vzi(PH4DfZBiy@X~%mS^PZeAbX(9yHs_(zj}fPZw8Sf8OFkS&W-+p+i^510a4=FdiI$N}lzAdof#603#?VXO^lT{}F4lmU60qcU`f;|Zsw-v5;wDUsHz(plQNDXnWH$a~t{rbeXuO9ai%8`G#Qd03<;-kmTShl;KA=D;9X#0A#-l^J6&@aV&+Q~1#-g>;}AwdR!xfW3om!9VDR+fMLD51!Uc<d#KEFTn*|jGOgcbOMPLp0*QBw>er|pYPc&Ca?gIsgpb9_ws9}Xkj|;Ir*6T$0W0Ho6+||zZde|Ypte=1`xQrXNl_x-XJ$;XxZ~><^_$FaK>hy@W|y{O!I73;(KO-n{TV|CEf8GAduSlD++Hdr$;UcTsdyWE=6yGBgZw?FqdB0n}BNP@uk0py1=>lI}`b%7>Ix;JRw*^B`FfJq?Ef|P8u3h0#yJziSS72;&3ud9gJ~O#PAaOiZ9|4O@PuO**xfG{b%kcC&L{;yF*($TU&Aok#@!O&{B~yA)&?gI1LOAdj5;l#y*C9_Tpt6IVK~hoRc$_=ie9c`I%JY9p|7G!(m*n2HwtbBeu)?w%G60T<<NGCTwIRt695oY&~?*D3qfk)*#D{Sl#|$)CUmk`?y%X0<pzVL}?xGmz0*~`IPRV%CF$tC2gCXE;R-v{y%b(RpNX6mX?_K^qvNfKf$E#cxrxiOsT(O&~h=0em|tYNid0|Cmgaht)v*}7x}a4xm|7fe9A2da39kqih*H*DWi`+ya2PqL^%#sKQve~7kw(goo{?P1I%9$ERLSG5M^S440*3fLyfT^Ma5qZfJ5@XnWYR8Cg_S;DjTlLGhZH32b!OEwl_B8VD=+BvrOwX#B4LVsW>`w1c)85f3G&FWUpmux2j_opjo3+)(E#|;xw9voKigaobtJ3ydA=fK;be|kvO68RqK^+Lo&;B+Twl{=a?g^jKa1DU6t7eHdtnQ<7O;wXtCrO8VIbwhcH@!7MPPJdkD*vg(`$@C|H|~HXop0{X$L^+yU2S(*^+RQ8fQHhjsJSW)Gt5$`??WqF@%Mfe=2?)kZ5jY^(pOVu|B*xVf6!k!P&B4<X5RzhqHl&}DV^9V~0{Jx&&>&P~VI_mVKwDKa4wl8)(yitp;j8wx9+MPOwp7*a+894a)kV+3lpV+34V94c%~S>sb4R#HAjyT638dg!#FAe{pl;F_}4O&yBvtwXtBJ#biSW5D{`o8I!JH$E5h(NozsXgTD3rO%sU0{7Y)Gnz2Awr{k8&|y&5f34zip!h}nvT1BS5&GFJ!dvKBu`5~K-^j*>mCGcEZk3{*L+AEI%Pf;{y}O~Msq}TRJ4Sb3A6?bT;u;+eI993S-V`XMW1p7R^NKl%_UXpag<`kPw}#rzMAE(q{CPMJ7g#sLrd^a~Ak~ubpF|!|G_#^J+;SB-3ivtcAgnlT!EzMCz;sQCSqV<u_!&@N(AcRDqY+_#E?fqW5w3)xc7@a(A!>KhD$-Wv!Rx&>wCq2&dg-4`bN>-VpMCQP?t*A!id%WmO9oWCli<FbffkhN3~V-7jIr;Npe6dOVF?C_u&&(|u|9LtQ7>?|@~LPceAEgECCU7(>W=paBp@)&n4-NZ&hs?JXQ%US?}ETOjBNDq#F=4BJU}7hA@`Srjq<1KJeU{a1IZDdb@hk9&na~%@yJPCwC*q-;X;vqj`9yHKSs3Ag{!C1ODSS<vo9T8jPCSJ?11Y*?5Uf}&GW$~m6yjO{)pK@iU#{|$mC-TNBs*p>(IWq(Gaj>i6=>PNZMKYP?lXQU9m%@=1qF_>NO{-g@Z{d(IG9*^T@D+^UK(iDF~Eqm%}32+LhJ=RN2a$_@7=RNwp^G;AP@0;YfIIrxSs2Zur~ryup?WaoAR3-2^$XOMI8NK2*`Rj+u%}#3?ar#2E$(1U(D!t7Uk?d+7SqEiI)@1)MyYZK<ygjmN&ZX4r0pN5O}v0&z$qVGIkZr$-9%g3B!%WN($euvDY88r}*!<~Ox$p?o1nrh4-FPO<|S5&_q$PnP_v1*_n^z-b2s)|PP%f`Bk=R*y{X_4qz}g|BBa=~-I5ljqbS5&5gW5I6Ph<SK6Z1E(Rah47}ICLN3SFJYzg^2#ApQSw}50JD#UWO0J&V@DT0-ntrvYL^TD8+M?hIDgfMJq?X;H)u4;mu8r7cm1Q<qg@?0IJ#qy>oHqmefUG6v41Wg*^+=4nA>#+4&RhW5M&J^jL-RSIG6L6U5Mfj4pW^jnn!nIM|wqnZ7HP?of+Xtmy6_Itr(D-)3CZNYc&8<1a8wBc?OqU{T@WPQ!_Cb<5fizUKbQngMj45*^D!Q=Eo*9|BHD(`b|mT`G88>fUWI(NB|*EGrmBOI!x+Jhjy@r`k;!{C+|gz4b4#tD$*3(5<Htme59;?-Ffm0AAk4U`I*?;i@5RsV&3d?oV}R;a?E-=$bw~XQGr6h3&pn*!J8^zx=<VwJjyrRU!G&nH{0_hpBQvZqZU@@jj1uy?L>D5MYK(Db3L;tZ(<QTHRragf-KTDJ^BEePi)N+b65&yelwAJwuA*9yeUrQsXt)*RQvuzhYzg!?mC5V>R&y+0Z)x6aO#6lUA+c5aU_g=4S=FQuMBxHOB`q|<^w@u{|i>wHqEs1Ji7<g!wx~i0@Ocs3BIf=T}}?_Nb?`8NVg)!nlo^qzo@i0)}0U36)7wDtXGtsBsJ`7C2$^*TR7n%TD)f28#Zi(T{6nz6*FiVYz;@jC&4EyK$Yh$eXlThD=!WBRDd!(>*%vABl(pnLi=ujyIslH+dfF>wgMTnomP`_d4uI}u&SRo356HlQ>zs0`qA#p2x$07Ycw8uR)$jC<b`G?WJOKvhS(F4#;IZp?YUvucb{ktDJ+aS6&AhbKVgbkIB}i?u}hQ1>6BdtumwV6$kwRyPW~L*ISUcR4pZl~5qu!0k&{+$B=O{Gy9+rbf2w1kMY_BVbnXJM%@HE4^-cjnif7^bsV56RfvoOatB$%M{}il_*;)?~(t9K-H;{A-R$9wA%Ku$Mc`BdqQss$?h(j;>_-wCTQ`v)YDevCJy|_g$;M%#~Zhb@}V@l+ls^KYRflEl$8zHOjJn0BR8cl;HOj{Ixkhp?IM^p<3U$`{`!WPL;E$v~lPd3`?V=++I8u32P1V*6JWf`AM8@GMAxUW5J8~B<q=tt8onw$D4I;gD#|N6(EQ>I5+gzuc=twsKy+;7D=H6PGu2wf@(8O`X4)~lxN&skK|vad^$CJzEmznM@=LV*_?U?r-y%`{4T7Fgf6S@4Ex=uy(yf@qg^WLcb@Po&Tvud^%dAnL~?+7zzz2G|@x0u0Hu-wF9#>E@*o1fiqR7Z6|(d1ZyqXR;evI7N)de8tb&!mwymhp5Z#nJEZ+9K23W>ba<J9}S|OD?Vr^qMc+qM_CiP?iLq`39aj2jWhxHSK^Cx9=`hi!_H0WJX1cpQh#h@y<AGOQ8(Sk3=qn^ImHp}f~9}VwpIZ3xdTF@xE*LYsOaBCIfIpuep=X)_heUZ;sHforP5COdQZs#WPMG+AU$?!Rx&-_I>YelUTt+Cgx8GwK4ux%L>c7JwWrsu`59p6XW+$UH_x-K<~Bv(vWB_J(fB7`3g|4<l48NEJXx?sWInzC+rW`TR&IoZFB??Yw|@#D0LZ0u^;b%9`#!ag8S`lwv+I?L<6{+Roylbnj3jDZq|4l#^9`Rry6&BsN9|*e$9s5Kt*z)`|DD-&>ad-``5X5M*;b+o7RDA^Ziy1HjoBnfH71cTwa(E?-VgS^z_Dnpw(^E7nBSLWTh#-vd%<j`a!J_@`U!`@1h3|vh1lB3lLjSg9v0G$_MYX^N&$kWD$PObHQPu_yKmH?lWCUGbYL8~4w(K}$BWQbp?nb<Frj_3tONd4y614bh%nY>YPGY1LoMPNN}~)@#KZBQ;?(qR*WPm$LKa7^k<arYeV$$?YcH7UK*|z%b{Or`a!=#Q#n3cIY}U67OgKCfV&&&ArXSo%tVRzxyn6Cm2SB4=TBvq+ZP*(pt2&3?LWysOT{};#kDtW40xvWPPQydSxU?-L$9np;>ET-&-U&6x>W(o!?lR4V^<5UBu4kaX?4ik@i;wM;ZgL)U@w;UaJAET3WQ;#q2YuaC8>r&B7LI^6`!}p+Hr=&r4kad$7M-W%+J4;H+l2s-cy?)mpnTn_H(USCNY+2tgNnPp!3|2ifwSB`hX9R%-vTnnW~l-u?+Y!QEL@`fkQ4PO4*%$a{L9oafKIFgM-_yd;)A;~dAu~da##_5Fi;I8v_SxbP|P=wgku8YwKv{@-briTwrqYtdg+_1?2UvVHtLDH8IoNgdU4@Spcd^pAb*cOT(<i62wa69zfw<&lx>ap6lLG>FzkRDGy)G-36ccHpto%b#$)g0|AT-=`&xcn-t~ZTCUsB_TM~UwbUp=Jq3z4IiNJ-Yc({%~kS9mQhQ!P;XPs1lS@){g|BbDkv<jS%LedF>8?m(uARl>a!OsFIEl8oF%FG&Dd!5hiOboCb718+$Ts5whpN{D!UNt}FnwL}_ys&)5`PMkZYT3|}cUtM;GqzP@a-(}!Y&Di&QCb(f!Sd0sva1P?X?A;W-o~A6*svV!7@fasYSEZ0%W2J~vLQu~G7TGr>t0_6=?FP1bJMP+G?UXf3NL;Rc$~>w-<jMZRMo(6bEl!7WLo(kD)2T#x(*gBYWTfToV-1DxFws*Z?aXvI9xN|0Zk8VeQx6R0@^x!6<ksNgMP4tl@vh`qy~d?)$de)jPOO(?y^QcuU&M!DydZza-;L^a2#-$W>{U$YnR9)`m4$X;Ix&iRaeY4!!6V9sWKbj*6Q5VAYV<ec#9jz@_$eaJq!mjQr~Hh9v*Gfe4_(Dg^571=JW<$tG9;F8d;9JUW+@WpdZwVlOrLYbwiQF?w~rIJD^xu970a%24U<)bi6U7?&$HLJj~9n2;-`F;xGFs=zf&@`pd$H9%7)5BSV&a9w1&*^?GQXW`K{(n}b&LH~s(6Y7U|{t&&u@_3|LDc_Mr(Ha@*NZsWnWc%u*Y9A29){q7}RAXk-TeHkJ&hXRm_F%-H_Me+4b%xr+h&MqXro|a-nN~QW+*2<fUrwM(KDW>HD$OLh+9Qi|&uzRPbrszxApm-u`bIpjm#_Ym1Q3W%z_%6pEA8Yg-x9WRpl1r>YS+;s-Qbw;I!{!YM{Smy#Por;ts=$@l8~qfIe*6Wph6wfsBtT$U2)qUInpCEdMsC@B(+3KJCpokp=3TtJv8lSol6GllxC<|2Md2zQ26yq*Xt57HuQyhT#CKJsxhOCM7l9O=eH=75jG|yB@nUomGm+)Hz*c_kD*&-^&B5#uyb`ToQM}-AjviWIn0A=P^(uG_VhT4-W!2vR9;`P4eroXwopzHg+m@NI+U9>?Rf~yZ)gC%gR4W(B_7#I2a8mLk*e)|xzlFPO?_nkM>CRXyEG;DOBPVnG)_O=nCP8c6&4olEA}K+&B!zx6syr$#Hke@wI&xrj0#R6k5*d?vxfPj5_(F~2Dk^>qc@$5%tgGFdCM-`fwJB*j)U(dzUOE4n`0)4@_3|wTz-coDS~4p+`imsjN{*6I8tarGD=WU;&bq$v=}|RY6)T&3P}rv$i3APGv1su)dNpfA)QrDByChgSdVYzLqG+8T?LI-ORx?@jKmf*K0E-I7R*9063{%@Im27e`u@$4f`N_qS7z0~=H*AzS+WH2rdM7{rb9Hs_hlZK44tWZ~UZ%NC$=+6x*v((ixj&)dgv*QUPcVjD8C$Z0vEQn1l$&ttTK3cf-HoJGO>O*67dt=?DBw>##fsY;C2&bNsoR@OS}L>ch#?;OwM0AUDCh8915tjerWs~j9{Ez?cSH}!wT##9#x8^(P9R$2an`RD(Jfc?I4v7WG;Q$el&9*~+0%Y4MJ{FS`#{8!ZWqAVxd)%sWugXd<qSz}7V&)3X1WpNx~RC|A!Z4zeh?&U56P~6To{U`zQo`gw(B^C8L^`rX31o^-2(R(Y?73XVoU~Y4Iu3oeTY&A5aVHC_kHzIvRtlJ%KxlCyigUy&=;+`I5b+84w<7A)*NWwSTpN0M+1(I#Yg*sh&oNce{Q@dfpZJOI_laR&^WsbuYym9>({2F^1ap}AmY*&a8uyUY?1wj+(KJA`B_}HLIw&{%7{Xc)#cUiJ{(F9Jm4qGmxP3e=Qp0RSOBC0iWA`|i}?&<%fK2yPBq?^_HBKKD|CP^;h@YWeemm+VP!<*NttCg_3ECe%2EMkovCvryqDJe2f5WiT0;V2ZU)^Eto_BXMQjW#rd7wx?c4B0uUZCThSb}SafQGv-VqxZL^F|)8Ln2rGr?mQ^hj6(qenSZZQp8nEDuh9gg#gg=TZ-}PjFzkIB5-jpi&n{lnRiI-ZuFSM3N^GEf4PuvLxbomu)!xQU_RfXy{hTrJzBYyqtw#bK77$+thMkHWG&Kzci!&=PS~W$rTA!E11QL_gc0|ACc-PtI@Umhbf52+Xh<G7xpdDch4Z7gn=ggm6+OokknM}8DLq?XD?8~x|%{YP|Cc;$`D%MJE?pOgBV+nk~ILU5qheF=-%#?AR4`xNKApo2)nWLG)4HRvYyock)GxkPcgs%+4|D{M6W@|;Lh*ObG(^@zQ^Pg%R;tP4yyY3Ly(HN6&53H(5!#mVjc?<5a-ee^hT5ogPvwm_C7Q`0PESbbV)@9`jNp&rb}d&ar@FDJkVi6hZsWRQKZ)xL@Y6XTZKVTa$p$A$yyBppGtn}V1BFP4e%^!Y?>>iq$RPQCDMIu?8nh1Ip1e^Hov}nEN_spi!TZKK$sA^fXVTir$DP3k%TS0qEjB&O}=1VjXWB!tbkYiZa42bVf5pQ!%PqGjm0=*J*9{X;!wHi&v`f|3K(hJZ(}Y#trd1}|CG<zd>8yQ;x;12g`D1c5=z5<GR=<(_2(-W^!G8Xa;^op)oDtq4of|1Tkt#{Drg87o2Tg7YO~*Qu<92-=VFt%7J&Wgg}w+C=Gqw_82Bj7z9elX=i5@<K*@RmpHL<If>+#b9NP_>+3|s=t#vroIn3hUAmQ<r$rN{mQU*4gKXA1TPTZ+^kBp?VCh-^2f_llF)E8w4$q*&1h57g<3Uj{}L$K!41SCV7*z0}%F?}6GRH<qmD-uMI-BI&{qaB7mpHIcA{6$`jIY=dF^Es1~Kw;m}m2Y?Yx)e>gjdzgtV0o+{7N)2nNsMm~pBdEK!<-DoqVU$`|IxaXm(XO;ad)>`k@#zUqtPuC8gCy0)H3ff=ucWH6xDbi2*MqIs6ldvYiQJN!6L%F!{E9?{HwTa$%*{oH{REWl3*<}Cph|>6efh1UMs}e#yH6^dE4hXWJHLls>FDS^&Q*h;Vw~B(6Zm|Sj2Kz%#h#^;%?h=;=5iJ{d#p*hh<elic|XUf1p0!04Khn;<~-Q)2wpc&Vg-XP)1;9F&J0RD*LukD|<$0KW!|*o;@!GcFH+5)bO}HdGX6K3vtvl@n&lp)Eb*8U;-Q7;X0|KSynJF4|o#%Z=-50!)R6_#r=+OPX!~chZ-o-Rj`DSY3hko5^>=mq6@HFsrIOff4F@<c%oXpNn)xngQQXgETz1!opkA+j=K}i76bWi1vz+g?GZ(jcD72zfXh*MjB|eN6=V1~Q{I$-SQ|ycVSE|Z)0U%y*ohpH*g$x21(RHgMvp22N>OU}l#3vjT#dp6<Tfzlb4#q;78|)}OXOyB(25Wx@qsu&;iDH&9PRUkd&l1yoS3vc5;YG5`5F5+)Wr8?mjDK^T!r{i21|$;LlN43nU!-w|0b8TbElF{NU@E+FTu%P({AEklwBxb;FAVm`E3Ovm$wupIm;o4b+*FM!ZK<0>~c2}2xfOwGx!Z1X+$p%gYSl?z$u@_rDs92mAfl}5noiIz*od#5b#<{ixU}I{K4vO&Ssa;PzP_>i%?W!mdH352@vkdJMttl2G&MS61>KnWtEuKlY6Cv8kRw#F*h5BKax7WMe9EC1Lv+x-T2hxl7R|cj0SYL9tNC7FQ-)UCCU6nrlCssH!iHvCzsH}5lqc{{6VphGNdV%lMtadRWp(kYlIZ$y5gd$xf0<yjb*}ub}Bn3t{bYoNG4;mo&c~;8jQOWh%8r960AZelQu$!PM+-?Vezg?B4d}J;gXM`$oe>lHD%cyc^umra^S{yTVRD5YA1N&ret8o(`xfe)O#8VKs6}`&#}%B7o4b4%~gqRPAj*W#6+AtUm#Eq>d*ivZ%6Wh4iOcc+V|0j(mi@F(mKR(j~f~ylI5|np#B?NwGW;mj}4%W=q`Yt9f;t*w1b(t?S^-9xm#FgE_2zH6ou2}mlI35oCBkpe3(|#^J#hFA*{fjS;o#Tby?wf<b@qtJI?jfAILP?<pSRbCTLn!uy$Uo3OU1d6wGNrjFAr9PnNTp`@-H&%fdK5IHrH%c3K6c8JKP{=VX~__gAgAo+VMqJG4tQGwPdYIx+J$DEp-(rW`dxZN*QpHo7T&1v1<@-sz|kW(S=sXt)OAP**n^`S{SYG}W?)1NVcVZP96dfq6_WGGtEV8J4xFl#MN-7{`gsK{jXVDqVbqEq;`n(j{6H+~2ij%ZV7-swL|LtNonGO~xFPaFG~N(uOKoPE_4hd3O(Z@Pj|ciFs4@8IoEn-x+btG%D$e6wCn1gcT&DZ+c3hq)2ya_`VAS^UB$Ho2(98xA@bMelz~nNG?A=X0uSsx0LdsKILJHh@H_U_c5^}M_Bz7qzp9svrP4U>Xg$Kg-pHUolk}Ib$Y&_EMTGUNg}{N#aU;xtH5g__2#!o`;Bjy+yW*;T9OwUyqU^QJTpi8?l5RU=6H135I$VIDAN&`YkLuVDm3q5QXYEqa0z+|m9D7|iXVHda}gpAL0{GOxU(5nJ5UK>qd53h?*#rNzT?N-6(-ef4M{d*TWW?05zR2o+a2UlGyRTjKZ<28a);|VomfVpNr1Rhc7>uQ*vbfB=x`5cVN`#%o&86p7VV@YSjrHAathcZ#m%+0>suA(0A8%mdb3yqze@7&hzq14m=S@<vGgdNC_;<%FFU@ZSUqo8thctNp}2^z^6Jjp*A{vtlGY+iG=zjdatT0r5dwDM?X4?7h8h)(h!}diiSEb!v+C`r+TALJrck{_)a6N>mEpMV=|}qBda?uv;vUa#%klk?apS#ORcuBz?SvR;lL|{UE}zs(O$clshZ6_Y*-Ar}qwfXQH*2e&qZC1ObeD`|3dD}+d^=Ecs!Dgl1?q8^ju^}7=c(WymJe1fkr#3iRMr94`j*i*0Pf3t1wG-qY3W4PD`5vS6)OY%Rsq#Zz8A|H%r8n>l<aKyTv&>`dluL2&wnp*r)8R(!^?Da&x~KB=Tgpu{J4Hjof_4NZqg3Oy%9rh1%Hjmlzs)^IS+!r)afaD$ghSpMsWXSkYv$=K#70iBp=M*bH(`rpjD7~*pAdnwO(|DQwCpk(4SSv_pg;OUSN;`aAtLtxoaGZ*DgKfU*zLWI1?a+t039sVyC^*>r*h3T9QfC``Qxy@SRZj6bNh#U-TTQ-0z%OR1tv6-IM<ZtcKNa@4U&hXB$)yim;7`Dn2UTRt7PC|0ql5e-R~3+JO1G(1g!llv)av<zO@nM|cX=13Dq7?nl6Dc<8laeW<%SxsAv|m9Mt^_1;|X6dm#8Qd@QTbsQW*=|bCQu*yDamsczH&1!N)%uC3SjD|Q@2}j61vLNm0sxSshv7BwyTA$?SJ!|3ed*m`XtN)0X%Rx43H&j5;eas(aMLKL)-?_jcg=v?%pxJBDbq#_CRk$?EI|=I7$?*y<NSNYw*Rv*_V}pr?SWSMe6D7(A-&V3q>6&m#s$l>~Fd$e&_nnlok{~M83|nvomqV~Qcg2CbY94Qk>}nX|a6<Lvz?$b!s@K}gXu&A-tGlW}Ki6{nTVz7wEid5A2`{A_o{ol10J091&b*L(&Ix(6?b$qqz@yLGv=g`q^S{l`wC+u~`-8}cdZl0T#3aH7NQ79ydZh|ip1SuDdt$|fGtkQ;7G*nJ(4lZvgNC*pZVD{!3ignQDPV67yWmeU8az~cf^=uhkzP<li9eOSAsOwJt}+}UHgj^Sq5P4XhE|A-NHOE9CHeJ3>1)+UhG|<mkzXQzmwFyGYKwA)vc0PL;78W~(d6W}2+%NxW^?-6CVb#kKxM4A@WaUOrA9Bbe=o@Ilg%3sGug=b%YkrqH9*S$cSzc+@&CP~lTPE5`bPhplknShzeLnB=tM$04roBgyk|u4_8?5EsdGV+{pb22&Y)r-c6L#!d9eWz^S1|@<B=!{%4Lc4hMbHSA$731q*jqZItC#w%SZIjoxT!R@9kjM0u6xhmNlZVCZuj1Ec60U!E4u(Id<Pv8l2QtWvZ)JLyNiJKhzlo@U55bPNe_~t)4W8hYamXBT&DvIjECp^TLw_!Qn3$3DkZ9w^!0NwhS;MKEw(-To)nV^es>R=(mtXnTl-H0{2UWXl#q)KC>@VO&LZv^LkGebVm|ASn`hobYyzSyK9%`K}r0%M3K`X?}#jzRzr~|`}_RPkgEtLCilc(Z4ml&(^AEv;SJ$z_WJkRHn;7_mJ23By2!WPtKUfI_N>{)B>$$Y`laP9_E8rcX;f6u#ZG@;O<ZN@ps`K}47)2BT1&Fre2sKW*N#$fjqo8hl6o{SnBn>PWW*z4Xc+@n1!B>A0(>H57PN5Y?||MjQZ!6&qC%nMxVONrkGy@p{`Ry5pY)059KdxTh>z_R>AzN*88=5cwmN5~RbVd{MwTo6+dISZZ-h^Xz;zzB)d#ppqubBCqOkZ*Z5P$`tDQou{&xV&3ny29ikU6f2ADVrdx&~#BR%Sa%C8yn#Yi*~06}5LsZSj?XM^Hi>BDM?1M!k8Y|v^fytauv(_3R2#57T{GRx5mPC&YjFb~sUQD@|2?qoA@UtzyOPU|>Jt^{qyx3RxM-m<o0m0k!WH=6o|N7~k+tdDPtn_9WoegHm9u6}U(QTRlS)p>+pZ^Pk4vrsxn&ySVR&cKVzAX9G^H#{J^9}m}J=|Dgui{y>{5D@!qDi28^Ig!*)j5x)d(_lRWftGg|Vo=MD)9;A+Z+E8A22`SOuudS-?)<uRa2{<%5_53F<W>N0N1Q5_hT#l?(;m9laJ`208t=eU<zY0nyM@9Vyz6C%+LqkXc-;hY69{uL)Ud8oM__o@agFl(sz#4jqE71YDPmaCQuyK;V7W(|_*Pd((K_PLsOAB9z`N8fC;-Zko2;#fu#43PE~UX6z^A3^kR>Kx3i1lf)UM@R7l*M~@on|?VMn=TZ2)l{_HkN54hV3vr`<q1fG!kQ#jJJ_r`ji6&FZBqoC^I$nW(;<sIX}+K8MmB?G(m;l*+o7mf~On8zC5I5ocDz;_Uc@B@M}73muKt0~?3Or$j)_Y&7RzZ_`3?GZis9)LxRjd}_WL?GN0kA0Ua~91AQBs{s?$V)c4WnNcsbRoFDo;S2za9c29V8(SWp*e}@(mzuxM0?dXZZaBQTxu)XwT&InEquR%g3DPCOfzHhQEXIimd$dwdd`^Oj<h7TN9Z%M=7x~q-ON=;*f-(JEA<nr2NaJS}ovxwE4~QgXMq(E@<t04Qu!j+(HCN4(vxFdxC@G9Y%#)6_(eIE5;UjA73`^j{=>R5H531^ip~JhaapGTCmSoIF*xi83_K$qhTi#E<#!#i}U=3t7mS&bK!zxqST8vFRnR=x2`dds{Z{%b}b=^rp;Bh*xW?&REG*C!Lh$Jr8@HUA#WhY?T1a}%O1xn$ho|GgbeHLEfTK>wavPCsBk*fZ7#8999XZ&n+lUUZkC2e-VDF$n|UtD+O)|kA}+sZG+gnrF3B45SYggvpYPDsXEO&C_|qc&dcV#u1`gsdCnX^(Ib1>DV2WBv<C{W0kfS`7xLKQPLAw<Ts1sRAVQjZ6KQfyfz6X4r<W{MG7+pckZlP&9&EHMjROhxpOd_@$O~6_~7ZaaXKYVABUV=l4NAr_&t%WcUYOtiQ2iXkrBSCwG^21bpsD(<hco=>Z`Vmig~(q@LOzrf2?%YIg~>(@lZ0MwulMwpt=$A<?Ibe!VAsif0EMd7it|yCGmlv>(yeyU{bcqWNsOr1+QnFMEP4Vv@<nl|stO{RvR2s${M2h#F1P>J5lr&skA-Z9S2-e{uMRS{uInS<8YYuo^~YsqQg>vymgPqml!URHG<&tEZODbXP++v_bTrh^J=0=(~MXNC9|SGO1zP#RHn9<4n9II`qZfg#d>%L8uaq5ZRIGP4^i)nq3>K)F#EA6LBNYJTteuE_%E(jV$1rF2m6Ohs&?Chlzsn%BsSC0DgGLKuwDuKLD<nTMz3n4#pV-bM&cmxQ&&ggJQrcXn5`E5$_wbQ{gL3#`2OCgn|j&m{GEA{7T>k<5*)VP}?y$zUcx$XPijcJ=apjqmYYztYD(0E=J0N9~n$Xkn`OoiaNauQf|t12g&#T8<QZ@O~_|blJ3*0K`#|hNp@B|Q}wN1u;~*GsSaSsIE%T3%Q!6(Zs10SFEhe)^vg~Ykh}?0tlX?bFr7^OK^63ZPOT<}f4onL6!t3U=+lIYcl4M)T`mC@i-vz6R~n(akWplPcSScY#pi)*ycWDPtBA6goRdN(i(&fcR_7L7BeKRd?G&u#24<+HsJV!q)QFEVG&Sne|9WxIP!Iqk3WtQ1$Mpi}qENRX+)E3TDH`6CMF*FE8Dtfec$t7teP_K)bBX#bPUr-Gh7Uk8#H0`o)0}hiJ#;kX^m|aP)4#@;0QGq^149Rh4F*BGIDBWGPfm@B9lwbSBTDS48pIwGplSu9+Kg`7HU=Az&4vYP+&%`vezY+|%=msX$-gqEGdE+PgkaPvc=2!A%Vw!IQRHZ0TR!w9==;G-CogcF_CYx~KtasZGmZLav`2Sdm>uZY=O!s_fq8JZ4U$+ElPo!nv?U(EMI1q?y>n|F;9Y6sHE=bxQOq#$UCHlnOQp4Vld&PH0g>!%;s4tCPpug_6v=TRzP7P99~PCG65kJPO1crRf;_gu9WJ2H0wO_W$MfgykyOM}W2N<`@8>YAHU?^#y%;^CYo>zc8IeK-;rjhcO(Fd+#06&uz}i#4G}B6P>={Zwd~&nP*5Gm8Dh~kO(M@kt0>}r(am}1W9=Q2UI=$@sCAvF~Dbn8dtjZkmLyA&1K_;9l$l@_+QIO@uN4~A8)xte%`?&e^r-U>y9<JWkEgV_;X*B=IeJ66yBzhwAlx#rOnRu*z?ZX=6t7|5Tc>-BX?<N9EoS>gmjSk0=;*_*OaeM@VO@;&EfAxkv@L=t4pIV7AyOKug4$c_9Y5J@=kgW&%EC@=;sf!ukiisEaoNHQhIZv`Cwl{8gu!}A=DQ6f1a){<??)?X^LT0rOB9yUg3xngX6xdj9qNI#%QWr*VWrQCoEC4xa1LOqW8%-WX_oEwszy%@I;wLtU5Coe$1``}=(}5-h&G&_J977y|6CiLnwzrQoJ$Sz4(ryDTA+ZBHVCQx_2}}o20X&$dkrfz%>R-i)EZ}WD`jIS*t2T)hAMJgbW=zr^j>$p<^Z+n^#+*C7C=118v@x?-m#QR-$FHz*nN721@nH>RI7;&be%lDncCWdmu%<u(6Z>kM9l{<`eads$e31@r4i&@{5sjKU^%4jYn*1r}zn3@XaqbMWsI%voVc$sat2N|TD;RibPE8tMz=)esS=41F0p;E%Pi#isEy$VeVT+-(Xq#gsjy09ke6R)29O}>rM)u?%-p1b#Mb2uk>;=p*z$g5wZprpdUhx;T$HuX9Ti7bM%97DPJU}aStL=C>7aNe@U?}VVLW$aN-dQRbTibN1)a5&^FDM=?>=Iq<XWi&wT|F{C^GnY@KsKpBM(jR@7uiU$>HCf^N9QfUOwS|Wv5JN+s7fy9$|b8!@J7O<dJ2UR;p~<yu-#3PcbyHF0td3ScsS<q#b<$(Ty*Bae8|;%h1ygFZW)O%`6y$B*fw{Hg)c8pFR|N~aHizeR0A*!Y^;sP+vK#&ZU+hG)%%f@s>KjHgD5^Vve`<CSkE*AA$c#JWV$oTM4dn$v5Pj9%NTFXF<2V`1S(l<Al@xRbJ-{g4cu9cTjLk9`dNv4HN09h`m+EI9LW1~Bks6UL=t9Yb!d6=KUIyjk@F&5o^6zX67Es^95i>HO2|xhnEwE|tu5Vw5H7;})1%ZbzG7h>?4i<x87i{|r7aMU*g6V=sU@nCrg#Z#^cq36#27|yisOb3lm50pEPTare$(><5){c2!<g{s53k`ojXI&u9QbU3Rz$9w8%KpG=9^PYcCzqSQF_TD+0f^v*sP{R9iOrE=*&jiT!4P5Rsr2#6JwHX;FO(g81VFBAjd5T9|s-ZYX49OE;=1!60uf_9myw!1xwMSI2Q@wh7`8_Wl}Cgnulal0<!X(uXdZ~12)!qgT0#(f*_L$S9r=Gx^YOl4O+$aE-FVM84dnN1ep+LAX)?DSMQFZ{pdH2t^^?sL=w8ZruuNAgQ1X>0EPr>6^8OJ(R?e=Lu?2{1Yl!#wu+^6)b$X;D6|W4L!_VujOa4W6f166rmO0ZWLbp)16d9*c6*I!Yg!9Sqi%K|?SxOQTaid{l||`#OjrgECAs5@KLJo29^@OgN_H>Q3JQ`Pvg8#txCp@yE&?0U_6Zk7dEAn!VPevoh{bQxvCTAeqERY4(k6F?3~D26`+|F8ZH|n7{Oj=sjn8uP5nNNVZ@@HK&XG-hj`v`Vd6xIZ<rq{%E0OqPB#V6reuM7UC7eFt{s%_MWX)1VD?%U`=xUBp%s??T3HADG(S`5_Ta&z|%7|R{$fn9`H7&FIy*=j$6U71rk3m>yT^I44<f`O%W%eGOvZOJAWEPzW%(t}iHm)*N&{*lROtsuB4$Z9GCB1ZQ=QDuh4`#&^j8|ig5sWP3X$FDQI3UKNbkMe?Og<(B74sR@X%57+7;)_v@gCw_x9}T4=v<4EW3t;@B<9Ot%zJ;}PZjYvGV{gxDLN38q+a3}p+j%(=28a#OM?au6$v^a`_WExQ2Ye}<{-jvMI9%;0BALeqlwyK*+kyMpKG3ap!~XXcZ05G!Uz~P4M+6FpV7mPs-2U|FJ@_q=kYB605a%3S_T$!ff5WG3;ps-rtz^FwOGQt(NNPP76^>JE!KiyK$bJ$c4h(-V_93yxHVIUkM1<VWBWB8*j-;>-TF{_$u#2||0TLk)50?^*`|x^I{tI0dq%x=?3T2}enodCpN(CQfRE4;gXr@z=I1O|RJi+B-|Jr7SQ3}%N+>W^rIXw%lXk}^OcAWBR@4x;LUBKE$C}V|1eK2bpGL5ZGoy1np3H<~pgjjK=(%&ZHpZfk{>Ic5j0nIMgLcBK5oT77cMAoK#IjC8XTp+Crpm?s7j<9|;058dRiDEMNSmF?V0u++Db_v!fPPDu88?t*O4htE!+>0Z=<v-bZOe5Is{s(3e{H?v#3Kp_cI1GA5l{j!geTa0EjYJuNy)e{lA7dFzn&Prl;({hGprSHcE5r;HhqP+ao=GE^QoDF;Y$_ZC$sb}a9cYXja;J)>dxB|ZVrC~wC1Rz{hnU%D;dh^m&*@kqIfeydj?LAKOhvg@mP8#eQy{7wY1_mAZ-DZ<z_9_FonG`5u$LPTI%%r95UayAfBxDe_N7tE*=mt(nycFK&vjKWO^Dp<KG0usC8@6_}xAey;L(Zl`P?bA!YLNW{_A+Jb+`Z^-cCx2viapMm#DV9pGJqxCV2y*79is8M%bqSDJ}F%YzN0c8Vc17ZT(fk2DWjH?CHeufTY+bzM+Qj+L!{`;ec+D~N;q)WEw(B#76qvxcfFJeYGeR0ImoWghYJZ7CxKSp(%LeZpI`d({e&VjIYV<aV`uX-SMXWgg?H*aOyHeFtfX>4;VL+kyQF{bg0cJi-S!XhKfrb@_ZX2OVb8;G=p%r3iwJLuJ?L$3&O=7Lxr2;d$5%-^I**6+kiJw+A0UdGobw9fLshjf|UZxs|V3bG1kHypeh+Vwjb!<L&?{6MuVDbAUj9*sZ-!WqSVX4-*I+A)w^fh|*y)7%p2J;-zM|yxLpG+t8<z4;8idBMu*cM>qqx`s93<2#@**&srMG(GEE>V-q|_^S$c$s+}a9VX37K;*0#D!fyFnuz#|L2Dfd=5@D%6`-M4ng&j2n(iTL)K_QogioXD<0EOKoxQ2LGQ!6S{SJ22S*Ty2A#28-`Pd!`3b}=Oi<dCU38*iSoCH_=z!W?=>EH@TFzSQQvm<Kaee&|dexUvy2{{eS$)K7*5QI$Z`a-gpNdGZ9pvlEY(xw?u$sEGq(I)+sgbcq8?A!!4B`ioC1&f5XPg$FI#x6dP2xJjnzZ$+1GM{H~10rtX_7q6B@LMbV!mXjF9P-Jx;bq37@i%0I=FG&1=oe0#3O&rj71g`}$Kc5hItgWq(8bct$Ys5hW0{xT-1KMjx$ew5V)X9PWx7q_dp25hOMFmxjz&#K~;5$4Z-qSB6pmC7|bXcz*P(0^oBH}7`UOHgxZIMTgy{WQrERB1C6bH-jQ;nsTPidWkYmiQCiT~<X4>4%0gvqzB&SY;}IgMRSR*5Q!0d8;o`~O|6x(P6b%T<7p7{v`J(h%5OPWIO|eR0?dhsixo@;6ter!{YZfKRD(sZUPF-Z3M}LdHw2uYp4sTBKFG(5aq9ww8O)eu50neZeH5rN-Knq2$3Ix@U^>N662dskZ~o_W?9yWO39Z3PYKdAj4!|ZDrHM*p%vLWGpE=6_XAOmYSdMcy81&?lt8M2nCg5+Xq%&AQxO>7(&GF)})e3sZWDSe_P%+fUl+vyJWC*z0?)V!Gq+Yo~n`leEp_tkL@Bvtz8f`JP0bRQc4!7e6rDBZ@5A3)$t?=@~8zvwYNKH>E`(}hYZ5#y=)mE5>)3tFo_%ZWb51H)FD$cM0&WJp`l2QO57S%*vQis3h{$x3*vJ9E6GvPvxnjqN9Ug+N59l&6Wo7lwo(`~2^F%crtr*Dp&WirQDw_S`lsdy05qM&I57cP(@d6;eAk-1q}#9VHb{U4^5vf0d8=~F{;c`DkqXkp1Bpn9^F=59D}9<r9Apr8%}Y}$XgMgbhZPA!^{~<ckOXJHn?PLK8Uw<J%N+q$F}S8k%Wl#Ed(idH=PnwFR+>11l0;2Ew3Artsx|$7b*25xn3y!l_Z56f&eKg+x$KFv_X#QpXe!ksT||BPfh$?ZTYZRUF2t2NvUDy1@R$d1sRUDM0|kD85OPN$gBoK~qR69Vf4Rvh6XaGpStt?9@Xt6~02eLrq0p(b?#+IuQx*cC6>egMJ@i1ort($^?*_-|5su2hkK&Xknj2Va3+)@F$M*DXePAx{sIoYBN1^9MFDBpYbNT(}(~I2=y(~uEY&Xd;azuhSM_CuNZ5exrEGjNPwd>#bW%=xEL>iCJify>JF=m6bs}hm-LmKZDCyEjU`w(1-(4&+29n*Od)@d6lL=nK4hT*3&Ndk*WF{T$Tf<jtDZfDX|VBJr#pztcVU|Ov3%Puthb1ufpoHGg4jKr)l8n|Fu4URRPk)ty3ngdT(2>axrz`@LwRE4QjGQG`FCmh7ZnDC5#z}m9IxL)yO9lztY>eddt8%B6=24bor*RYetmy_NKzC3OE?JelX!p7|s-JkaqSe^9Sy1dxqt5i7U!tZN}3g}d9H9txauKFsyiHOK~wMm1S4G=@XGwcX<JksTa__luy;T$pIPt;D6U?*&d`W4>3gtFJ{{=e{-D&~QVJIJR)v1!kgVCC}<*NMqP##AG2pu}-iRGOp|MSc}9WT3d7<D6*w7`oRG-q-=79c*$9di&S?v1@xIf?%yj%eh0`<+?_i3Ri>l1b}^OPx-7$lRe@Z-umG{cEJEW50E6^Pt=(i6uvlG6apJQ4sSFytR0ZF%BwaVHEKaDyfA-B{BW9M$fgPtKf9ZY$MX>JL>WC<7=er$Au7Vnijp}>)ZLm6H!QyHYn9?aL~}*7PJuIP*YyGXKj4yz3iNb|tE1r7XlqWyhMt(x6Si1jiU81qj1C1oVyG)ghd8<R9GVFR2%fVnQ6Voo1lNxheCYA|$FKHnv7KlW6j47nUF2&|xN<+n7t6_+Uzf@fRM~#Z#WN~=1<@?K&k^%XuJKWe6u72z_=#~m8M_;`Hk!#Rjv+y&-lgk>IpFCCE5JISt<)s`%CAk)NiMv^T)E$seQ{uGID-<utbbltk_l)&rV$mL#`Rd7qo5#nX{jPi09hIsDpE!lVb?%hHOB$+nP+IU^s2B4oRGN*j;*;%*{-v&9xo^p8LgoxC1yMmRaR0cVs@^^Gn0cGTF|@M518no2IkoP$LD|D+W${K7+_I?&x2EVBMoV~RONE!0mq4*D0vhXfg^+X8)L{W#9Dq*kUQZ%IcCUjuAO02$_|X87dG&t3_W)?J}&@l$uGgl09k>rz}b_W_7dO0u+yx72r+GBO6<@0DW&4mc!jcT9E3Dce=y}s19`5b60+vm<)G<C@VHkOBrev$sX<YaT2TzNej^ZaT?Y^LG&2g~F4OHm{I=q!He>J7W(17#bg>`NGXz8fb-&B+@|F8q9VzT>reQB0%3+9sg*GqE&BTH2N>Qq5?it}9*q;JH|HZ`{-hB>rwDK;VI)y1!awLpDf75Z2zOX&V*NlZY0jL;{ET*kFQtq602`zhK3opxw8bsogCk;X&i6;)KP*GxnXl6`L?MaD6kpoi?_`qc4r=)2p)u;&axNUR)c;wEZq0)bNwp8E*gOIUPEeo$Y4zsd(STyt%0YYrv)hzf7@9?EZJ~B@}EbRXv<;(k6)>LpcArd)pf`|KhAUVf^X3cIy%12d}MM(9{;*k|$$39XHwdIKKG7AdnZeo)BMg>B;m4GM45e9?@@r&ui3{0eDoz|(On^(mgW((hxl!1>K#5U=Gwn8V}b0?aJ0jIXw&DUBPgS1{<%Kf45D`^-41t*&)R(Q4g&4$MTy1pCinG^FN6}U|Jkj@Ur6&wh!wo1TwJ}UkdR6b1+6qx7ksQeDk^=1$;Q({C`Q&T`Y1uC)#f(N-w>J1OYv7u#z&R3|8?-%i&N6)rSzdkesPLt#tGDhDbC+046L%>4Cj?^)qkVYK%A~QUa*bMkaH=wmjWEKEdu&{_x)8)3YOE_#RrUixvn(rK?6W~;Gnhtadx~1I7)*ZKZ#DE=qb)<<{U1lKF6WHc#>l6^Wz&x()H5L0c=C@+gw*6d1r;{S<$fS40Dx>iftGpcQ-4?V}IuuetdT}y}xOsi}+%^|iq(*x>>Yhx3o54Oje%LnOy-#p6&RuNGZJJsT{W?@8DSHs)Q2%NGe@(9IapbNJ42c@wxX9a|1)q?jk9dfZ4|l(^&zLB+P{^Rqj1@8T8y8Ae-b+GQt&h3o#F7-RHHf0iHHPhYH5V$@+U17OWeUrHE*#EGz*^cLKJkRSQ?E4|#4=6?f#rZytE#gOoLcN2#U5SMfV*LmO);f%(y6|I4>EUOlABG~GboSA>$pvC2^01wYrkp~6<!BtlxPtobcDGt2<zoxDe<Qaur*(!`fJ5oY^l>p7ygQ5z&qaqqDsl+pE`H5(s0FF=BOt%c2*>^w&z8{GB|D5=SBERO4HbRH<Kb&hr(ZKBHY9P5-D@c3i8`|<H;L-I%Ka!R^U#B{4K+5ZWzKuSpOsP`J@y?(6uUg(k5Y<KR&l+4f438OKcb9MIXC0gY&KlUfZ_|^R_6`b{83r*4mxw&mN4o;HS5e$Uts28QA)A&M+RJPOS|{Lg9a(L`2iin{CyeyimIj;_-(*FWdI2N*>bIm@7(znmbP3n=Zl!eG8QuHIxcbdgG9RHqGDV%>ji)F}W~T_Sk*_pL2A4VvJIl2-Inpj*P1-*cu`TqIthgV!W*CED6}lmu#RihGR-{ufUeJhfp@CE5^*iaCm*;n#HLrtV|f~J|D()P79ztdw|h0k$lB72rKJ#CX?8G;>?3xH5Jhj>;Zr4ULL<q586neqRD3(?1WjyHUSY=A2isRCaggDFg7RTJHm|DNN<U9O=dTh-^f=zxDCA|KBcP`BK=0IYKwSDEl>A#rEqhFv%v6QYtC#k4A4qUs)>1h;&8|>_QXxn%o<Z1Lxk>x(0|W<ct(c7OO$UyAkh2R^ORX~9^=OhfoD`M!`(ZjiS9K&Q|GmMXA^V^$z&DkC!F!Zi3Coo?t4vL(plSkeIt|dsj(s;x5+1QdhaT}wK2u~7o(so<5sM71XJ_Dg{sa+%%c(n(<@V<RkzP!6$MF^JXPtcTo7QL_$30D#3!U{$!`jzv{6Tkx-k@uJMK6v3tZ^y5^A&&T?zdyoM0^IXE3*zWX9EAj`P?et;tXFcoLP?0|EPzDE5t`0dKyPgdN8t71>O$DJ9O+El8p#z*l>y(<J3bN4e}h?d?&W{M8V=&Da0Hzs`wNO04lfb&E5@ckE5^*$))t0z_~WVTm~vi>Jz7RNxI7I3M#7k81$+97mJSjSyw^kd#LYB5BNLxbEX`d)S!Y49C24Y8pbU-YljHg)R?$VV$Yp84IQ@5rOw+Kn{?*E`U3>Tm<a1d%?_lQ9$u3<|WSd8djoxjmW$cn2$>cju~NfGundziYTUIBdZT<ZQm?Pa@-ZH9zR>e?!f0VnZc_5;AfCSK{7@<sU!}$T39t2;LcF+ps|n5{}B0dM6i3<;HtdYioy_kcd8<xBatrC)tH^AcJbcL(g9FIVvdT-^h<=63|KHD*6JG&x>5@68Le_G@%7C`0>4fPAKfbU>5FsPx8xetSvxxXn@}LdmIgsH`@mFnB}OtKb=H@|rc#Gt7%&2&ay80P+9TB{HO#q(HmBmK#yCe`5yJ~OJpS5bItekNnAq+U)Lk9M>T1H$fEW}=agftPR05E$rmFbxDPsXfSiqXi{Nxv#o+AD41{h%dEahXcSh6bf{EOK1*Yj9Kx)hB_-q;+`OoMdT#~Y5pm&idIl2>9g88lIi;kNJs6yinZ8WW?u25V}#_@?RrF*Om98`Z+qt2E%!(TXj9GGtS5i%?9>91}5qh*mAj7BOH1JPTa9A{UOcib+1!3%-SfoMQjl$Jhm`ovh@Kw6f8Jk(^IKj?}eFhz8pJ7z7lF!$yQ%-8bGYDQ9;weC4EY31$>Lh3u^F)S)dn$e0cZwh^yxMWyHP6U!7L<{rH;rzP_TKftnGEt2K<&Au&6{K!$*Jt%CQh|ge%;7sm*&Y?)!7L}Y0#sm}b3v11OBQlkE$1Ig($P`F7!a=nXa6z<Vf8Jy&csRa2M|N5}vCdPc<rBOO-f#)#%4=i~Kph;FuW7Y5w|9gX63q@JqSpqSP2I8ZBN>DO;881DQlNQQ`~kur8&RG1s8DjxZTugKoR$+c1Vb$wG8|(pi#2pHuydecWPnHdu_Hql>nQWgnF*~@g&qcGnm=KL0~hdq$Jq*9(j4bQP!N|~a4?z(q6HAl+8F*rBB}NG>Pm&?9_iew+lB=V@A;w1+14O+rZEMCK^o~fe&v`1Rp`oo=Xw|-`tLxv1uU!B_s8XSZSXg)oad|^1wUuSPk#d>Q>8EI<g{~-PcsKLZIVFmTCY{5OX<~i9XQxw&~Dn>6A?av7sDJ7y7KTYJ<1)p3D9eNg1Raokusq<LmoK-fH`JvLA|&Um9)$p&*MldQbl)e%r39BXubt~m}k2+sNV}e;Drs?z!X?*v$r|-{e%}FKaomLfaA`|)PI+f0<<QK%U7BTd>aD;S@4IXde@S^jDDMS_K8fOVBLNjchu32N;Gnp&yJ&_N)W}rKj|S^W`qcN87uFkwuq5(EfTX)oJZz{qI9^TH!4*;pZXcH!9+#R=p>N%iPa<N7WX!jX?`&Am|XCk33$y4Y6#;6nukN^{c>QzqR;!V-3ntC7|_B6!gX|k3Dm$wJ*(yjI#%&9WKkG+g_TwsWi9WX{Zcu7E<WIfbc=vFmSJg$9hJ<94zLf5AZDtwv30=z2)>vbZV1qF;-Th&3n=`$+GI9RF8z0WhG?NLnND_M1qm3%809YvDaK;?!`a58Y40*;^Al=`J1c<o{uv<rMi)C%a%A&NhAhUg;N&d#xa4j*FFx83QZ~pTIqNM$Uv2^Q3`|c0CT81f4RnO-*yiUKk`Wz#({%%-jXrb{_SgzxI>pWx2NcL<I9VKs*zCE0d*_y!i_e5j$`7%i2=o<hjMPo)*$95^G^`1=?b0ZJJhV@?GqQaX-g&Y=MXFIf$m>8BV4aA2f5ypG@SH@cgjH3@9BC`02!&7y!wYB+7`FvRw%JoAR$>i|_}?dUpY|V1+i~>m$b=HTAh9w}jD`LT>kKaAstT*2?>jI+2dZcAXlHi6AK#f8g2mStYv|era4qG3Zf-l`83u=iDd=U$fWbr92)j2BRM(twV(-M`;$uHM50`;EzUTJbnYj1}D@WntJK|O1c2Jfcgw?PNUj&nMS~F1~84!j<ipi#sULgYmXW}Pd4D<x9q%j7oe&diOgdm7!;=VuelT7b6wPc>e$9g@<z=N9AvYZ?u1PX~~ui=++N2G}GLj$~(>5>a!9v0?M20Gtm^6HjK<AN(db&!cf!EQEi&zoHv-RuN{d@y`E_w=(Hi;#B1FraiT_`D`H$AV1^&9s}z8zeP&+wDPJ<|`LwDpbCUxDUPq{j7}|0^cl)j9uKbE0|d&Nh)GsWi|BiRd+0xGG%CzoA>&`QA@lew<!VFE_WQywe=Es^gXvrX?T%YFt3s}LK0r&_Q%;~e?1?w*7A<;@!uZKg*(#-tt?%DymO(-p3U>~DMouAvZF9=i1A)QN43H02v!S33FHutJ#+k)1pG4P-dlJG)R<~6JYjQopzXSHoz?Xd^U3o#`;^yIwJ)4=RFa<~cU9ejyX9yrWsa8HB0)3uP5%6nu5T^r6d{PO1qJr0ko~W)RVHWY`AX~J>pT`-7i0^(MvkX9sEDXkJ`#AU2W7Nt&}+5t1iM-h3IB9d$1$M}0X={GUe{+wE6ZnsP3=hV=x;S#Cgtdqw#g(wX&_c4&S;{_(6ialonCwh1E=lW>(&^@5S~}2qd*W1l$zF?PSM}q3XnqY+YJuU7R{K1idK2Yi+M++p<WwWbV16F<iI6e3Nl<Ew@LmP2N2!v)vxBhU<d(s?MrV_xy^-gh!T*{$VY2JAuC5tM1EUd%aMSNSK8QPQZ{oFVV+i&)c_HIu@dKe9oyh^aTo6UIOmIuN_S@?kVLM-5ad1?eN%20upzxZFY0#>voLY3S4ph87)4|+rJOj~Z@i>q_Y`dsNT%RrWPt4fV252K`gZvxlsCh3)k&|(=M*a%n69d1?!W#BRoeDbYUWu0BAzl4KAp3Nc<&~Bb0jYoUoGJcel`McG=bvIxlZGfVm0P76XNk?OH=}$#ScPIR4R81aW;Pf6nLgkOcbgnzY68z04u}VaN|XM7Q!mG@NZ@{UHwHQL0_)S+%wEu(GV0JMm+k2BmvnfaRdKkcEGEs4u$fpVx;`nyNAGC66HNll#^ovf5KpAjP)&OwjkiF1`Y*WZj(X^B=pK1Jvu62w6TXxE4K+g1TxT@L4GE^QV|~r`JLlYiETE(4|J&w@I=S%fJEQ#%Gf`%__aoC@d6U0*SyZl=bW&{)rcz47J`~~b#}ka){xQj&-H5reN|n*vIaQsNdwFdFOBpvO~8U&AD!v=(Rp?O<tY^x9D*ol0U3vY%J1<Qmu1R6J7xj9ydo}LzSbLvIXm>HEf{R$<HO77^Ie=_=C7+C4CC9$aN=7D1nY&x-KvdA&9q&wNvG3wV?@D=Nv_e}P>IO5<HM;6U--pZIXui!`R|brNVYb!F_PcnsVyz41#$S>L&YdwL)F*bag8)$g*!wxxK2^flR?v8Mya=5XrhR_B3RrxseHkbAiKR-8XO!#OOzV4r8t5S$ZfcXx8C=z1{kK@D2rUZNeFf$d`-Vu+3y}T8wU@FfH@E4wEt+J&7%QNE%3%weoL7Z5Hh{&BN^ts_!iZOx8#}!<m)kUwe!f?dl5Z20UT!U+;y^p57I#LCo0NI0A_e=|8!(8@gq3Rcip%y<=w9&^`45m3PhC&JRoGgEEZ}Rm&KYN*?d(A3YG#j@G~NC5bTvM;xmhxIae#YI**T;0em>RnjF~IDb&fOovcu|0`mFrQ%B4%2g_f2h<b#&L>&io8y=y=1cGMh=DTm<oDLiKiI^e7(HiShIASpQB1BpLqg+g>nWe@8AQtQx(lf5;dxl&>yu$g>xkMqCRq1ji-9dI%j^OL8Ogl_yFZAguq;$r7#r!}gC-<)WN=`4QGQEHwFUhVYebIY+d(`E={0a!*mVvQHaqioyKA0e~v!6f4E(KwQXjf+pp9F!oj?>Z)=iJhQI6KKxr?W5!56XpLE~?<lhbsghA#~U@oPs#N1Zzir5m!$OHOr=@Osw~_&gvJ<hir2}L%IdON0HtkG+dsGMpXVo=9r(GJ$6Pr*1Jct(y$4{X!*FVp}x&GkY^lrC#u=u(>EeExx8<_mrY1+df8=cKWcH;c`RJ=ndBcoO<H?PRQ{3J+{PLb%PG<9n`rhX$s_x;p!NmbSoAjflfH502G}{M6WE5tZ0mpap!{j@gzSr`m^^M#&Aw8oAqI)8E4hC{EIZs5Pb_^$dMOZejWSH?B|mN*^bdlexLMyOEE(J`=?QOG1SD3f2Cyl$(10pFs1Ns|wyket`>SqOk7KS=8{5MV`9VZS*FarIE8Om`?sbIGjV8nxEzx~#VDWSe$<4d6-Vul#vnGN^mbIA3ien_Fk;fykS_P@GVBXAG8m;cJFuFXgFhG{FHuHd97uHMEg@kIXm%Dn?$$@iV5%%o5X?iVXL!>jYbWz!g<94aC&X=+|cS1w!B0A%Z6sX9A$)T&!%d%fEmn8+16+w@`)k4j)wz3QpJO|x^m}&cR^0We_&z1ZGIu;SJvduXnk{sTA`J=94zsuBx$KWXS8U@+QaC#X8QO7BR1VCSm4{}5PtiG4RsazN8NjdO1#u=hG-IJe(BEvtjBJ-N0NMM#ZTBe0V-1m2)JE3wZQ5_ih*6OC9*GdM*W2uniD2G9wsj1a8wnhh;93CBZ-%xrRu<I%Nu7%mwrYh)-CXVo9Y55b`!KH4&g=u5~C6Nr<a+6}8fc3__;oF*5LLS{FqUuzY2fNv6Q%000pIP7CDhw1-zCkLh5^zI?9hqMVnAUVcPIRUqv`|WVRZ0pX1K~Q3(g%VY{&j;W0gOHWqLX)8Ukz8!x~HdY&S7a|E9?7Rd;t8xj0|PXq5MMHuki!idrq}od`sWBD?wT?uuKM@Xksags#;<UZ&d9Ir^hNiSO}f`mMBPzZsb9K33hZqgR|>?4xdQi_M^kPA2wRGOhp9L)hY|9&FB|>L0u+-oEeR-jgSW$iZaVWUn&m1di)>Oh*;~6aT=XT@tENkE;(4!wM>vE7Bqv>X^1Xk=|WJBD4<{i1h;VZGButv&PP8NL9GI!leOOO9G27)&_YRXH(91=u^wM_ao3lKw22mNZWHR9le(WBM=X#4kA8C4n0)h$p;05^r6p}g#2G6-wNt^U!V)rFn3#>gMago?=%PV`oyrx&!a}Yls=#793hNpkuBRZTyySLYO1P`;<73`eR3y&_U|CX=M4jqojPL_uC5+`+elZVLbRBX8KhnDD3a8kljs`NArLa6g?V;2)&wh<@c{@L~(+J`Wy+E~l+Rqq2w5ZD{>=5zIr(pfwlG3TPbXpKioZ5H~z_I9_Ny=SM{8r}_&&wAPA}4dMe;FOX;L2U(uTtu5LXj5ep`@Mie_{Y-TFwjI(0jTvWbl!>{*b`_EHUr-JyH!2z=1?MfuTD-Sa5p!3|u~AN_Y4Tfm5@YZCLl2xuUm(Fx7NRe%-fAO~q$pTqWZjT>NWVfq9Kiag%eqdWEm_50ejSXkomxwTO(anh0-3vBG3&h#VIu)~UKky*=cpkVlZ7h;a}h95bUzC1%LXw*Kk_<NJh6RRiipCR?7!0^Tq6MPO{)w#v6aboqmeU_@INuFZYJHw3FL=Zq3kqJm*=pK&#rk|3XZk9tq4#`<gaiSi|I4+;<ni0e;a7<w!I<uAhM5FOeHqVox>l^`7tUkA|ckm8zyB|Ra(TN!z8&{Px8pt0bp)sB|`jVD<r-jjFvkU?AI)&Zjd#uCmo{#fIx4Z?7(<P-TSgx~`Lb^n9KN5Tke3vzh_n@%mbPN<^ZdTS{?o=)B~EV?4CR*edhAYYi;jmOgTup{9GgIz~=;?B9M!M`zmT@PCeJO#!9{Gf5;{}t;|z8vyL;3yp2CyeM^XJF&^n@);z|AvN^U9gErrTJYtTDvOKjm!hH!%8T><r<PnFm<6wPhDk@@6?J3Btt$^WS!&@HE#$gtaZ<b8p9DZ#BvDnZEvpObOA|y3~yAdj=I4}w-He^3jTz+v}EDd_D+wd7>N5YdG=SL)w*KYl;B?5S0t^obH+}PxK$WOM}NR4&jAQT*49a*Zn)+awSZ8a!a>!|m4L($!OK8;)EWXyx`x9l=Aj_DCK3$3TNui&3G>0_r}F)j_Q!LBpKO<qcT905MS0b_fVTvIqYdH7pOC+I^B2TuQN0<t{#T|>CjJ<3S}zCfZTFQzU0}Zz>OnT+{&6@E?X>ESLa|K?<~I+l>#mO3j$ovtFTHu@9%@i4$0u7AbzLCnJ#W3ng~>?lDyKbRRpLIJ;cG1WsGtE}Z~-=`*t)M6kwS%UL|hjlxxjdVDDK~>yS+(7MfW(KU1#ygh6V)FFn~VYojXS27%-iZ@O>baKW%l&HYxEfs4dcRLCnRbSNtUU%?I^&1k<BYc(gfPie8;}5}^-eZBq0z%x(@iy1r~)v4nekN}tjQWNAtbbj$xI`KBqI<cN%|N!EX}!z3@FBrC}@--WT7Imr%9$WV`FARjv#YtBQ#7UUdu^76KXGVv_&v)d&5aBSXH;r>|t0F93l?q>am+FA9EU%$iVJth83v|g2(s;MFAbpB(8$;1m>Iu86;0HCHie3bCR<@P^7d8rU;ja=!+#vSF0)wX>BrF&>a&)|*+<|_wu(plebynMkHP5wkQR7O0abW<CUrsd;!TO<IEG16w+)%H?zt@y{b<OG&K=6RU{u*HJ^hrn%Nf;b3D>y2w-=2|D8Q*DB5`GN}KhXp1g>nuDA978P1cCFpl63}EHC;CD`7nq=gnQN8{;Yd(^c~{80AvHzuh;hTfoku7#_qqdGs5wiYF!4|Z($8B@kqJb_LE*5f^LXwit2Z!+fzL6r(JC!iqoMiAyPSX-(?dCN7-naR<ca|osv>5@B(lG>L*|a{1q6V2gCdO+!in4Z)Vb&0r-4~1M~IE8R$Q5`8en`IW_MV+Q2t_51L$n`gDalmZA$_f`2DMpG|vTPH2kbKFY6+!CwDZw*a(Rl<#|#~PaYN{&3c+9)h7|TF3;0EqI#%rMSh#XzFv>zGA9u%HTIc`%mm>b638de8$F=@D4i8|>?#qrv<wE;Idig|GuHDw(Mr43TU4A1Ser^~>x|&zFh@U>57zqn%Dyn4w}C%D3NJ&rKwvdr&KfXNXmhNtSbXEPy56@c<GWc39gy4dk=IC+Dc(k5v-+<LHs-JO6z>G`Uadz<B(h&^b0Q&iMkid$S@QMczb7c{4vsD{GSBIw^XE?*8A%n))sz1_B-uSB^c%<e`(_~Fo~&zFo*qr{NaAFvnH=~^?4Q2kC+-LRNMf@Uet)3rFTEZFr8JN%X>a~U%Dp(knDh{R<|{!FhDj#>SV2HXIAt&EO7!!MVqG}~hc3hx67(2DdXo_eI*l9DOAL)^Q)2gyas63ds4LEc#NMP9*-hHVdctgt#ctp(vZH{ogg&JSlTd4PF}G*&1~T*{93O6u3V6bF9t#4*Tb34l#g0B}GCtu4gZmzMr7e+$CX)+BVBvceeQ{?Nhj88I1S>GtAgsa~sAR^4Yic0;<}}?!mAeDY#UOq9IYfvx4{@3-OaEadg!1uXe@M|_jVr&ZrvTg^*M$W9J|I4DX+F(PVc!$~^N`b4HUrOvjLgy^3sF5GgZPvY8MlW24D!NAHX`%@RP?ON7gG5i4^|`Cao6%C+}FRclNuL5ty<4MTNRR>n5(QS44jrx0TZH%fVvT1(A^ds{{Y^LoNv`N_=K0yQbY#<9WnDCA!y{9>o>c6H4gGE+^B7|rUi>@r-~!cBKsR|t!3MPj^>wDBVOT10R%Bkc}Aa0Eh&JB7trfnc|fhCc&R7j*7(+OcdgN+>H-l5-Z~(f>FZjL66CpvmzI%6=JNx9d^BgYF~R0_8+-G<9LXd*0jqnc9MFzrk{pZ)`G17Gyx)O)kdJI29O%WQm`YgjiMz|VdJGt!uWYDRxSDgS>3r(sr>WK9FuGA&Fyg6?Yg#1Xrqf7EQQgQ{9Yn0P|3g-J!_{A#F*&-ba(1(t7pIV42;hWtK264Vw?z!+gQ~a?doL?qgRzw@1KLeo5mnR+_Vt=$I;Q|z+W?>zOxa(*5p<@_^?tX-;<CA;p9GIcaCcb3LFgb@ny5dFNkrpHwJPKE3D=CB2Wg<h_IseWp^aaXEri9W7+b&lUO!{1&-bD)!Uq_vcAjjihL{}Rjg}Qwx}QLi(ygi#<1Q5faL~EL_T{ozWr=by(Q^Of;5DL;yWZdEoC3IBq0M}@e&O1gV4ZK&2peRmy02{C7|nfD=LJ7I&H>LDYftCv-mZ(?J4(esSHX=1glMQfe}#vp#!02-`%(B2rdDcgAD;XLuyzp9^(o|wBm322OQy-P%u?+WkOcZtVB9_YmF#tal<F2LBnm^-JYD$MpOJ-bD`WBiagRhwU+oC`rc$M)9KYmRAA2~1Ns|_YL`fg>E{0~Vo1Rga`w&Sh8+O4iAcDRg00=CSL-44#3931<j3N>ZtE%$O#6cDXk}w3y3Gp_}Zd6k(yYhuSnnpP@#=-(^P#9_0(T{_FxP_zG*m4;)7SX?)i)}>v*jnIU_bb?+-qPQalNr)znImNyGcu%M3+K3YeuCK1F0r|p!5!bnpeI9pq6FjJ;Nw|GxyD5j(&+=phNsrgSm@;NsQKX+>9<qHE!t(+f?GqO=s-?SJ;v#!l*0-E+4n{OGi?V}3sws<3FN*Wo!P`|H-FK5h+e=pBqDWoQ}Sc2*g7@}fsg%gksPxKp$<YANmDWyO2(o0j^|c$Fq{lIv%|qpvKM(u<*k2mDizsCRa3ZNe1b$CyAHE#Gv0Fy6&H8o!VNC*^s&6O8)Zev2>R+6foO3T_JoXo1w$e03#7M9PPP~<!HOJSgslSyI++Z+S0983kE-HU5_ctwGEfdbKiyPkw<bxp@%IO0;URVLt|w3Uj!XwypL=#uPd)YF%W;t@t`2STN{D)4oFt?*5!}zN{etvgPWq503kzoOH)OpS%^KPn=8^SNLsI?^gAOyvC?j#>CyOtytl=D+9+|LjQDA@*Z@)h@NmQ01rKOtN^sqqEO{Z`d$Qm|bQ`ReOLgIUdgERo6IODullQ*2}V4l~b6V+%wFD!&B4A&d)%$6x=A6rL_*@U3ne2!0cpH+mIP-tHLn=+HV{i~Y#@{}}6sE~G7i~O}rRH-OvjdqiwhIVqTRm2>Qu>)PLrNttiW;B*Wb!)B80QVM%?=7o2DFAmF=>(iPDRIC!|7Tpd1yFJ3Ql?F}R8Ep`dGD;`T##^u%ATo1Pz8dWl9qD%LtIl8V}W*W)W!+5Lz&uEiF$k<;3Qlyd_yt%>7ts47x;=+nCLu{8uG4~9kRqeXo&_mbrdk-<@UC)>Z^uJJ^mj<2zI>Dj1$2OECLAob9HJdqnsJktA8NNFS2xd<)LcD*R>~CFY|kuB;)_!2}S~E86@`K*qX<$u3IboY~0QJ%L`+0m7g(#2HfZSaHf8v7Yuz%O8X9wJhecW0mpN~rVA{Zt&uTz1k8v%&eK{goq@%AsmR&r$dx`kMxb8R2lwt)K_RJ^m}6C68QGGWRgT0@q?v{euG%Q-7A2Hohc0lW8DJz>m4W^!p-3qZl;TbLo9}zaQ$B71dQ{e<@||gGddckcurRjlXNpVtV$>l~Rl@lZaKEETQ6W%k2GRR<>khidtxGhiYy^*c6fk?1Zi?K`<cFgU!!<w-25C{0ELpH^e_oGeHlCO$N;kx>*&B?*66IE68AWu~Uf_&>m*NTj+P`_D0%7{cy+B}wCiNr}RaTylr;D=bJ?##GXCwr!l^sjDa8!QQRRN0`yYTS<Gh1=z&BE$Y94y;11>o(bx02)FU&X0DOTZWZk{U`JV6h_CndW5}`q*f(Q-XC=&JZk^x_7v{n+5ce-cFsoJd+PQXksIZ83_7WiLM)f{e=&=3Bdou3`gOWA;169F_qdsJgiXSq5u>WuK8h|c`|V8yi_kGR*+@1z){SJZrCc6$G}#w2jgE@mzZUS7{&<$J)U}Ybp!stRwKY=AwXKB@Hye*Ee@W8-jwyu0zw*}OHXSGIY$>Pf7L>=3U5VK`Me^sI!>j%$o!SrUv+KBy_O}quk}<@BXW<pFXCZ8!i^Sh#nrMZNf)0+ULjWiXe#6$U^I#DhM{a=d+cGsws!xfc>N>Qg21Xfprry+e)=m?VRz=-s2fMDfII{h;9g$_0-+PJQS?pnn9H$W-X>n>1i0)P&5i;HQxlZjN9<&l&=Ay@B2>|4D}O}JoyUk272k(tz5~+hTVCtz+W1+JRtYvO;u6X`n|%HrL}RB!MjSDk>3tRrC$KUSz@mMqN}lSYD`MGN1&x#0H5pB$2hj3HEWcAt)|EYE6y#E|RraeloCA=e!!d+rT9pWMn=!l?%*l3Yh(3-}J6~2Jrmx5-V~I#H)>C6}>y4+@U8GsmdH+i^sVaoP<!A1wtTwEikZoQ?dmCv1`0&se+C>d}vek=VdzN$&`zZ@v%$8;ey}AnQB2d-~*JK$u{H|neyy6iB8wjp;DZF}<&oQ>W+l!BiAmHJZXWb&Y_K-@Kg%q`82yP=vp8ni2)8>)^vV~IpX{8)$Bm=`f8qytkkOHu8@GeK+@LFxvd|+g!|1T+gN}`djT0)zU|0Rtd5X#ZcO3CGNPhIMjla%_Ak&P)ikIyhr^L)VQogf+q;1lip2>qszFr_tAOa@3p(os9P5u?<qJY6&3$nxkx8+Sypb}z|xr>uK~Bbt*|h0<^2NpV-~obTT<2#Poo=E=EpE+MEM+8@N655l0+={S|Z3HWo8uUhWtwJ9DS87k$pt*pmd_4P^PM#mTP9q^c`;gDzoO0xK9M%K2_H!AFTQt3|T3#ExUMjb*Un4Ir4*0c<~SmQh-B|^(p3*fOHS8Y}um#y(oM03*Vh!?F@p)4;;by>s4ywW7UFnDi40zq^gvv{?#v?OB3g3#H~x31ry*HT}gExF~nYmtn*?bU)ylJR$1aewd1>c~wk#YLnqr=TK5#m{ULZ>p<v*od#bujVe~D>?!>)1v`7(|WwuI8_COZZE-9e(_Gi5J-XG!eg2;wRMb0vnkWlltj-p{xHV;x3HR!=k4{)ZVA+GA&GOUiNU&&c2KSx#0AH0o>O0z-EVgopyG?diY%4(zTX+L(OV3jdN3*3D^CvhaSWUneH^Yy($JYCA6Z2-m4!9lc!^Mzxq4dFkyTq-qpRV@<pcr{G0I~>zJ~F&_A67C&CwswPTq14C!~2U-Ldl4s&fCO!UEhZws%o#ZtKFjf@@lM1)P*vtH;pK&bao@>WRGiRm-PZxKFH0`J#*Lh4x6@07<Wl1X>^iIRJzd^gpl#Y~^qHdiS?SM;uBYH4su(7@{#fKt?&D`e@KWt>yw{js#5*!kTqYYl#-JExfgNs!5ca`@W9Cds3!N7<Mm^zrYskH~;Vf!k&Gg7Kvf83=Sq=Sn6yoUJ&LBcM@!uq<>NnRH21kzuW2grtPztGUIr-G!i3@05lG0p6cCh)nEB4`vURr$H_#Py|4HP$nn);7%0IPheZWH_OOy$<sR4dYuPQ4>j@K?m2>9t0whb(X^w$N8At<-TGQ3`_1R){@m;Z*L#08N2h6hcx|Tc*j-M(eGi;87Y+oErSMwSZMz^VDR=f_$KNEB9jN5>siIC2OsZqpa@0xV^`Z4l;+nQgQgF>a=5xi|C>rIXm+T3yL3{{t6aSz(XO8WQ+pG8dTe-HP^TC0r$p6VixC{DH8dj5r3HWwaIS`If*Xl~im2`o%re!<CI%9r+MB8o6yp(#mYrXYUz=^7jEnqqKZ_mH6C%Q57wb7Gu&Ivp~PIE**>6~FaRb^!QgwkGKry<zlXX!m=rpSHr3<lb*uFZ-#&etdLqjNbREim%R<;;8&bP)l1y)Do#9P}Gt1$Fhj@{8$^bWU_^2UE953#p@K2ozrnRe`yY-yM@gRhgfm*ei364UHd*7HHS_g3Q=r<nS*5kHPhqsz7UeccAhIlV28^H#=z>Ib|#Bk*>25Z%{(|>+I!iX1c-ey^<wwCqcJGQbBe<z<SjYTV!w40UFll?o5)cguf9vyByZQcSq3VcWOFV7A{>10BHGD#N<GRo1W}%XB0{YxE+2o4-(Tg%<n)l=5sfu31DJ&tCUES#qb6y6ZG;Pf8WiDQT6+a~qE;OzleG5yyd?^igB<#^d$=+Vp%;Z0Qh$YZEbn+=`<@91Z-tRNrG@eSRF#;|<2MUgb!8HhYrXlqR%7LU;-M>hzVy0G2z4-fz*Z!`ep587Dn#pTU}7Be-Yx)U9A`lgOAc}hTv>c(?Gy6~e83_-;lx8PmNE**aLV>k%_+YC!p@g{x&&q=r!hiO8WN&w;boV3tur}^X=!#m5enwTa~si*9~nn@UX8VII-Y35(?sGPWuw{*;73!3%u8ljUlBc$Um69aO>F(?D9EKwnptYm(fx3}j2uZ6d&S-bWC$@?783+UPZB^FAc7ybp*sCG&fu8j!9&(hPc#rt2{*I#5mZrkA5%~oC0ft$0cx3c09ljH@JLFt`w}Wt39BJD+Aeyl|ES#?{ovXm9PTz=M!^kISy8t8zlU*d{<@*H>mRSmv<6+S@k;;|{4TFhFPP`|;L*nwGCM+gI6<@kvsa0W-)g>%AQh1a8=elMXqWfI6M5*9BG|@<Dh2k@6XTeZTf-dGUC9i&QgkjVf-!1%s@{0wi;z{i{Mi4BG=&{+5-83oYhcCRYX6s4!aDsO{YaCfgowbVP8<97O-;y^C|Sl5FXDn5fb$23HMU`u21Nb{P*ff>6=Z#TWg!EMAAuf^j?JPM4D9>N%~v)@APCn3)xf@H5@rq5<EzeE<01gaO%f&05+=3aNIn5taO1Dn`u_vXbT!eG7T?ltt%H`$(l5G1hH=PsD8e=m>t^pzQns{q(vJm2lVnhGiP@grKnPbG{Q+BK{ix@-d-JPmMeYpZ#r>u0M4m9T<FtT=bfs3vm<ANOeM)9=u_#+)w1!jd44pwOITM{~bIm>(&&q8$9IX{^l=-yoxY!640IrlR6b?F|&KUrWtx)v81}-4Dfpa|*6_8QCUA(LD$nJKZO71bBb)|iJy2x0sOx+2RO=DX4O9@8A$gdAuEWTTq#dwXoDfV<p1fXZ!z8*Cl8QBlwR?2#Z0;$U}H{YH9h^8zba5UMYLv)U>U4NjfW}Fv&0K%T&#}mp7%?ewKPJlwoH8^n|u!p|!3?k>^2e8%~d11zsd)p$8te^`idVtFgprq!c9|Ls0W}klz7D+L5G{T9YwA{-fm0|z@Qa!Z{m79BC_>877fiV_G!@_YZ3kmU5f1wck2&n*R(DBI`OlC;nsFm)y6&Vu_8JpN(>Xx3AIOfRMLHv3wDPNXeB9Uus&&Kc{m*j^XZu-^zV};xKS`Jg!<R)nWjI?~T)g5WaoC6wwY4$urM}4R%s=w~D0_G7D-3Yuw;g^QDNS*$}lp})%qsYohQ!2`@eI$Tcy+@tt2~p6XW1D3SJt5I_@OHmBSuefahjHlt7cSuGR2EIKkjKXhT}gr_xNuM>#F71Ym|19M_j6k?y6!=gF#D3OO`$VRxvQmggYvyCNe(-#yf|N=qnsjc-{GD#ph-C(^J)46U*6X~+>v9Te5#`oF6jTyDE#Pm`qo9Wji;DiW3g-6z){ITOc2Sga*>PXSh<6JsIzySVS0}ht$`Mb`0&V)tCQWX70sgD3cUkUQBq$1Q2@zAZ*Zko!&Ng{`A|#iQGLX1EgqPGo}nekHFf|AT`vRgI<^(L`2mW;@VOnTNMWWd+yh3qVmkG0<8>n=0tv^Yz&n3{9qo{d&g!I3Aqd!TIb^qVVoy>AvN1i-8Jpxhh#z&P5wUu$cfn0_LLFhNe(VJ7XfkWWq)R05woaVNDTTpBkD-ZEeBlQH=L~h-`DUV)Sx@yt=h@ywn;_blD_>YX5S<<AroN_Wq$e-8x*t8fpuH?5UT?r5@nVAcQ(bE_H5bF`95DFE@-O)FI-SgE3G}d>fR_kJw(w*Hy=Lhw|8y`Dw_tndBLm_S;9)^s9$N5}VG{Rgozj%dvw?q7OT9RJ7B5HlSr4O^v20TA?L<&S7z@cz%EOVo;*$e@r-G;bXtK(Hg&@O7ZR{tv^NYKSnRL@;S&cEpPO|a}zRH|*95x|`&S%6!-tCiwqkXAkZv$+lRn21mdHH1OVD45ni{)2)hqO;gMuoEXPu{O%hd0~Bj0fbG&s!!cHKH;gR*i--+a<^jKPU+)Za=ccf8tJ#gB&zlA5aKx3E^mj%b0hnT@185!rtnMT7F&fiZ=~KM5Y5o=K}hxTp&!)kcip<Uzy+vFSx?j6yOEuEO=AS=Y-9)DO?3&W804*3Vp5gLwsA0>Pd?QkU3mEi<t^&g>03QODlV4<o6Ew0S}Tg;ERXCizf&I0`URk0bK$u3EJ97-b9pC$A<(E(8#J=A0ZI<XaUTB|JVQm8bCsX_!ny`MYrdIhZ(L56*~qPDta^mM!KZ;LA6JV;Q|a+wTW-Kq-$!Ah-+$aXuzsLePKb2;DqXfof;5SAU9sXAjJo&kzv3A)Zm~nR&<cb5;RbOLIy1^*x;}!I0&HzN`VJ7ILwhWlUzEmsjC#~KDB&lbE)nyS}x3`QiqfZi$oXxcrX)(kV+ddrBqH}%q5^-N={r*N+=~Kmy{DeIU$jtVEq@YQzaymZV@jn?k~&8VOWO{3D_K7&X@jPt5^3<r80-~`|tcaf&+CmHa0vy<^=)Ki17H>5YZ6I4jDHjNA;Nyc2_Q}`kc24k!Xdf{LoXV_P$+B+~;o4HiovFgKF?ybwearvuMKna@zRx{R8DkrKKpU0mx>2m%d6P&0Y-68EMuU9X>xk|2b!ty$+4s)w-RYm+yL*N|!Xg`=f1XJfyS?Xd#-WW1ZgiHCdK<mWi;Jrx+<l0=aFaKHE;Jp;jZ(ewnQPnXTT|>AzTIk+QukwG}?B-%whneB0Kmgx<L_pC7NNF|EeVXh$3rA|fG;>1tHB1Ad)iCpe?z=@o<sTQ-Od=w^?FC<p&2qfJp4pGCgX=0XqubT7Z>TMi`ZvoGT+-KqD_*fcwhJl;nMt1Aw+hBPY=1Ye5fB?ccTVY$vxOWnfJnNBbe;zF(y>_ItEGYq72W?p70XGh3(Al>2bbQ;D^<r6*?8`~#;-FRzdfZ9ZaH>VUZEYwwbPwDPu)5Dlt&DEB^Dk<3YUrijitPQi?yAn;B({N+bce%kS$qC(l?}RexHmSHps&@w=^NfFi5i^l!58B}OKrIG~3SKLMOx|7|L}mdI&g;m$%6~q;e@+h|WE~)Fe6^s@gW0-05#);aEm+Xnb1Q!A&*wvDYb@bqUDPX=pUAD+>jOO48exfA)X{z2j^nsknKmL(Hw|F$rLma?l^R+56<}&BCJv24o(>~UbyVGbyKmLqAnpR)9k&2f)jBHJQc{gW<B$^F?lpyY<YHSBxS+whPS--=fZX>Zr*b-_QYhVcq>><h8fTqVgI9VpofJ9>j)$fHItciF|4Mo$8#;XMx77NdZ!Ih1-=h5=rEJ(~vQvFN)#pNKX@GRFw*U=7b?D@#7=Q&5NGe!JI~9xrEe1RJuP*%)k|7nt?sU)b3G9;-72^L}Yv13^n4L;O9z&|g95zFnNb1c`5+W8dLNKLU$9}eFuxqp$l;3F2%Ky`f=Erb<*<5hPa5T<1<699d4mH0&09tqTONEcMZA?L9vwUVSvQX;`J?SN(Db%<7hEQ<M3%we!SlBJ}!m@+sq9Ps+Btm^PPMu&k4;Z^s$fjBSz;^6eXC|%wwv7XRHlwXS8_Ey|N=~Mej_!^tJr-xW;LMD}Bc2yH)_WTgI3k?(@11Z?73ahq&Od)^-K~x8$O8{9dc*~{5tGH%h!^tzDs}0KnmJCS%R&ScFbjIIVZ#blb=$4}+met}?bx*pre?2W+K7nTg0U}cHD)b_`C*qEGq!`@uM0&p(fG1jtjMsK@nK5D685K*F#C@W>5LFkjziJm%%5+g1$CZ56ix?1N+~-ON)U~bHf37hp<wB=I(WTfE#=erRX+V(?!9;AdKkE*6Ciqls-ZPw)+arCvz@cdHCy@}vl&)L^RJd%Y>%<$)x<1=KKc(a*&#bIj6`MEj1OPkyLwOP-iE519izw2Ce!*HpHY3flyd%jj`Kl^{fXldx_gxn*DGUg#Hg`ZMwTI;Gn#zO{|D#K(#85hgcY*J&WW8L>Sx(45v8OX8V-$F<J;;sR(`ILxwms?NGV@?E^C?g@jo}6f1A6q+()D7Vz{-@b!dT4ze6fhLy{#4Re#fU-i0mnVblGJ6tl(dofW(eFZ7O#nyIM{pX)^`l`PK#B1~4v2;Y^Ti4FtmkK5V5=+`3w`abT*tD3wY9e#{N+W5sT$%Ms(2@?odR*EWsde>)Q#Qgn`_mh9wyDJwu$)i2#Wyw632Tn~=xpQaI!pq$qkxodY^QG1z_mVgYEf$MqGaF#Ws>KpXWJ+9=ez|UYZaa1!PxEvrnfIIWbO|LfAn2tMh*As4<9JR;@Tq6o<n1jc6&BxPwi)+KmefcSO-+({3HmK{m^ur}%DJy|x;W$4nRVtUr6|ir>eNaJf6mV|-BG}Fp7u-?lTIv)Q=w;eq}EkT>08kAA3O4#%u4tE8o%@Te5YhF>(KxA`NWY=W?3Gm{?XknDIz-`D<7TzI{z=?uX?KZxKw><r1D60Uk?SPLBC8oImm2iirdH(S5+w+SZw%Q_dcInrM`CjU_MOc=(-k~q4-j1F`f{SC?&l=X4+kusLs4i88aToqnjDs44WcXw%<8-G4681Pmk`EaS}s<H-5p~m22{Wv^z+F9b!Q2klq(9RKSS=ovL<>iJKvJZyGmaH-mAnDOOxp)bM6LfBvP)XYs%}uUo25awxP6U|bju>=!%TcNo$2k&;I*21dVJ>^7OXA`@Dy@E{#Bh{rNz?ElQVC+^+DloM}eemJ&~5{X*$@xcKCQh_jq+Tv!0HlTy7R5^Qd0*VBqFaR7H5Xj@<a4;AQhH)Ip9}$^z0NDeiFvirh+F)F~i*E4UYN28DxhiOUI8j-(se#n^6VcvsYvYZ4><>N<^P1$p)uVWLL9LP;v8C*&!e5fYG(HF1<*|yzjbS7vt!gj18PSh%7OWRFUM8qZHB^f|qAe+_;(EZEky5ZUI`SM<uN2;p7mgnf28e!F)&Rpw-jU=05rvRW-j=e0BYmT_6kKN_Dr^BvV#xf(8IDW@CTV)2V~H<nFG#Z6Vn7oQ<M;b$Ymn^kJ(~w1Ko3)~gRbLSi>B!~!2*ecz@4rRMR3m-2(nuhV9;~vWGYY4rIbTI5Q}*fIWQ?Mekp0$W(*BsoM<nh`OkXkfZ(SSSgI_6Ssvvwc!0#Wh9I3c$!$tJfXZ=_Q$o0S1oYr=0MAb-vbCKw1He$%DHZZRw}WQy?#00-GK7u>)6Tlq20G*JG(ke3mQ<`Nc3WK1c#Z~DvPBm^AZ*7Zaw7fegGKbfplpj+iN!`-k?!))(c`zt#%2cnrvLmP+FFMLqa(KK=A-PHwcFkrcKtJ;7Hh$SE|x&^JN6`cmq+js94x^Z-rU2#oBtqF6o}&8B{e(!%G0jrXuQ(0d_AlgK*&#IJ|Ge6d^SyQw4LdwG4N(#t}&q7I8mH7|MZWtK!-}#hIIv$d}P=Y1X0!vS28VJO6^5K+lzJEt7kiDmM0{L2pKYsQp<SCQEGrjGi)_b1uMAZ@6?*Zn%hPrRj~gXxL3@q!vn|}7hHRw$B>#c?20`xBzrM9J_Badxmbfu1&+I?)?$6{;q7pQI(=;b%;<r|;T?HCpwe>9OwFI`j=s4bN+)-G`kG5Hd7IB2@%Ea2n9lT+n08Hy(TMCiZ=pU5+?kDs)ETb8TJmr2G2<xgRQ>CfJw>&=qW`LD(GxRb<#XGZDRYwj`_MR#iv}%~v!tpFrOZIm#uT|K1Cxd!HZ2g*F4%ta3Vdk4iDs2X&5h$bMi+vioyNak>K22iH&uk^B&Y~d&!#);#zb(+iZ^w(q`Slb?tC!X-qv!SSnu-U|G%#Zg7V8fuz13En*%Qmofj>GJ4V$d6G`o-t!z=^Gqg3GSXwE4$6A4<&^fr6H^Bn#pw<TC154^Qi7iLG5kUB8y2N8RW4hlxTe<Cnp3se?nV9h|8E34`2MKHgx)L7*H2%hisdbehZ69;&W#K9^%&0Ch)KSs~Anm4MU8c+6j^b6D`9^i@Jc=365JmAEeAMuM&OTqOZAt3Q;t+Ii?<|UFo9xH$*Mo5iEN=}j;-JM|sHIrCiMDwJ@$DJ}_H@TVl}hzNVoSqI-b^?93Rs4Na1|2RWkX?o(_j%oA;}Yqh&rxGJ+Z;^I%D>OLmaj>$liXDYd};jMF&tn*f4IC#(%+b27D|42mj>~#gA2QeMXP(vEY!V%1RhBf-b(C(y9``>v4wlM|BP=df}m}_;En&>IxfIxZ_di^}Sa0itX%(dx76lG{QBB&M(CXSOpyt-MZkK<bBFmSSLTc-K;DcJTQ^$G&{}74joXXaf}<=N{kskYF;GE`zO}yx2jmaC=ES0LdcJn<^Zi6=ug<)-{hNbLPcwQRx!4w3$VXKFQdZ)uK>DCMgD|WUs174*8PBG&zUlgP?Pe-Ja#UA4y;?Si~pTbR>I(Z1%lxN2qwV}DT&H5)Yci}vn8=@iArGEb3)tcm8}0z^X1VZ%FL9mGTr7(V&C#;NXkukcE{V!eNDPM4mwXSCIG-hQ?x`%5-Wg(7JGa(OywogMzk4Bwt;#Gbsl-dT9!oX_`&<Fy_X6HeMdRE8p&0ifERhXV1<DZ)aDk|+=%9kS1`K7X!vh4H}Y7D3U_=>6=$oF$pWU}Doi@HiYj<Et&~$FYJk)&TC4^-(H->#9EI8FVYVc9Yj2(-tc;;+1SjgMSs{Z3TOZjY`Rm>JeKP8YEvf!(lN8m+GdRshuiC6Ai)zz@Ihg4IVtqd(<!%HLg~RBs_VefEG8C))tiy2phQr%O-@x(}Y`(EvcynD9)PU<FLhyIiZRi<w0c|FQG<#>Swkxf@+IC_VpV_w;GC|Zi1$Gwqq*MfzcMxo#))b3)K>p|x0)@eKmpnj$%KfIB*f49^FI2*aped~SH2=x4NxG@Z^5`GVdJnU!Z{DA=CSIn3aL1Cge?9_}%qh3|z9H4Tkr@&ehD+f`ro09C`H<z{rv^{qM{5cgnQ&9i5Wb1c&kbZL`$elVwE6zzV?qp0vWG@wiuvFfw>yC<ljsOHAKd&fnz4ruVpr(_-UqQ)$UL>i3>S3Jx>P8;A#Ora)Pl_RpQ!Cd+AknD49Rwr%KlD@um@i9BWi<!=N@<VBYNgPQ<e}a^(@yFHW&P`xkVtFI+AX3Qx-FUDAB=7Wmc_Kpsss>xZV%@r%re}J}^;NlffE&7)PcVwnTjg?8KJ@b*488kmyl#3OTeJvBs<@KJbde7b>z85+|-XDBai=@&QXlk%IlxDNsKMspR3Q^I74gLL-0OfmKXbnB^m;ON^k3IhXz5)!Rd--E)4wd)tL=*zK<k954LrX4wc`COj&ug)~n;t(?rfZ8T-)d&iR#i3w4s*ifd47c9>3tdX$?WLFsOM1f&aFo%^0kM`oTVa5@@;voXM=Cu7ybx+?8a=QA+``kRmdc-JsCv(}8A-c)3q~PeF;RhIaDmjBWPyy{LOiFjHUcWfGablpp^vX~=G&a&EJ7u+@#JWI;I~y7es;)1dnX034EHBMTtZ`;jFcY31KT@v>>c>3y6ru4Caf%R{oG=$S@D!o)@9Rqr$Grf}e*kV(zlS9<WY4}s$|nI%77H<*p+mQPOO6aMPs+_Hl&Pm^XErOzS_eC9tP;%@(raCEsasrcOG;B)o;=bw>4rJju+#fPF|@60>fPnQk0<Xdg2gjd2`wijrOwo^x!zKDK6BvxboL*ffOHE=U`|)A?ck0Y6}jeo<1xxl%cp!J;y4@h4kFB#rSJ6{VOe#IR#5l-r~lCp(6pehufp!4v`w=Y>DqSdnH%;wxJXwVbkp7+8s+KZ@cgeIIrndPv(}?c@@Wjoba1o+pwf&N(hh!UlEensh32n%f$8nV3(U>(3*R$<VR6hsvq%;6FoT3E565_+b&iD*50aG^nz+!O(C|Xf>g0u{agqC@3&9JuFEshd%~3=bBP35sNrCTIToe^{i_*s39~LK7K~W)`B+HGXk_8=%qkpDkgvfr%PJ_pPxtf!#?9@1X?c`Ivz5{bQY#N)0dL{65b-WOM2eU;Mpb7^Q;Qq7eaHAU4B*G#W5><s@OnuFW!m3ZPp}Ww}u(=#e$mlNWcpC*c5JNV)Ecf(|PQXc2RdX_~XduQo2zagM6UC5_lRVq)ZzvtoClr7htD^7Vj{rXzVr1j|%ka&oodY!v%Ksp1+C{rVWS-Rt=Z1ljD_y@{?g__G@j%3q8`<)G#{r##Ne`Zb9<rYX9Sj3QLh<4L>!0_+$n18B9KDMp;SHcUH#w!t{9YxCUB34?_qRxxleQ!|{<^%V?tipMq)K@ySVNN9A?Udn$bSJgfY#J*WH+SJSTZdJX=T(>f{oj%VDjLCmwYP_&nNbRQU{Dt9asnWEC49>uQoxhum(ec4&7hay~$!xVF`qG?&4xK!2xVf*lBfn@f#s-vaW3Ae?E7A7@~XZz8r9Hd`Z#1ns)zlcSl!~<o^FR8b`F_HAk%f{>+p<n6I!pxCH+b8e(C6gw%EH<{d%B1h~o@x!>P4z?`uRp#-Sv_Oz;!g{f3k>Z{<5J!x~g@Rlz@@rEE4C0D!jY5uIQQtk)gUcp%ljr^8MJX=nL&;Rf?YgNa4_Moswpu!r|b%I<H4b%j#D`;z`#v=2}K&o*0(UMux3oUP-)^5zKrK?YywXbx)m<B%5sCiJ@e59$aR@`#{n{g>11r0UgD?ks29m<LQR<k|R=%+<en=TEm68N$<pZi{s)EJ&^j}7D*cO5qtDvji&>979;xO@xgm*mvx^9_(PE|*&f@+f|z>zku4W1skN#YwujI{n#7)76jE<e3SE4yh{d$aC;)!x%1Zy2x{&))T}8%ma*qa6istk5wV1$Ubi}m>qF$1RPqa)&ZykMapkb>26rW89mREiBiW2>VOiL|2nArOPLLbB5_CjroX&%eq%Wzf^8p}&2nja(_)BnD~yXZ_SxMt+CO2PNuBmVEDJsLF+@1xnLGvz2AqP|fz!GImIvE_GKyEJ4`mXhPR_YZWWW}O3YL|nmMIAmJTA+c*{)tet~S3WJd>nD=~vvyR%%;Fqj>e$NRm2{o-y;tE!IBxqE6K(_9y?|coci8^F(ulUuV#G^-s~aBF6ahBQpv_7Ywt=vFU7zqC`wGvTBZ?HNQsuwU^YoLGgkXt@#tVNe3Zn#E}8(0hCPBK}}388HSw3iH=#gADgcA1&v4wUo)|IA{q+HcI2>q(%n9yfQd=kT78b%<Py}9j=wycm9*E)>S;pZm1O_X$ado<>tQT(`E^&MHne&*Y#55O>W~v_5H@Xf`JGC7M725=b8)w7))*nGK|WmucxB30$!iMaL*?453eTQ8OD62q=Km&>4+LfpkzG*v0l$E|SKZRz;LCE94(R3~GM<Wa^;_usDP($V_dd9Zbfmb4AA+j&ginj(NTOwU21tcV%p)BiCkma>Rq_g|QiPl3N9)Ww1d&EK-mcE|gAZs&khFD20UV@!>C64UZgCl6>A3Z#zW$7B4uadB(|E}l<lyzLKh4MY>qqeX5key-4iySyy9H-&$NBK`$0&Pl_;T93de8v6gvPL=0%j5iC~<`(5sI*U5!g5!b)ZY9iGwg-zwwxuRc;A1oI68z<yUy;^?ecmVPR<p3;8b=P0XlfP^y{bW2<xlw=klbvvzn}uXr8hN_Gr;{d`&1pK=8mbptXYm=Z}bUM(-3-x*A3!<^JYg^TvOXSw-WL(T6D>@b7UqC21|m4jNTDhHY;BPJgjOKa)W{Lf1tTZ0j)B;;9Xsj@O}IHg9!tFOq=%^0sx^1@*`H&9HPiI(#-0999tS+V9v!i*B$QC%whChLH+7a2u#bM-^@<df`E71&O5mAIFF+v3wne`b-5>x3$L-Yq;wjfZ$+D9vWE_8yi4O;H>fsb!EZp~|=F$m9U{WoWYg74##n#E-2sq9j;k0(cxoH2O{jgchRu>qrwS%keTprjC%Vd7J_F0`9=mJU9*X`5a6+Kq}86bndXA6J_>LiT(gQ&V;#c77bfkT@FP%UG$o^eac@i(Kf*jfCX)a0D6UI9cUAB7Kh)>9gy3RyVBG3jO%xWF9EEc8r$ebl85Bi4>hJVU8@V7B0t^1a`IK9@8TUKElM^hYz8o&0LLu|(StQ5a5lJO>}<K<IC(eDG|#-uZBm!nDa<dCK!_ulU;bq??G2l3t+V;oD#84q57g8>iJHY^$v}!c&`k!kU!qOvl7%z^cmo`mie21^TEW$Rj_u1>0vs-zpm`?Q)+fQ|3&i2S;GDODWFk6nj^weBk&#gynffy12HV;GIGs{W8t|T~q1g65i=SVSUvS+vIPu~^4ua>0KzVHUo}$OhzHeID^If6jnly2ke-y3Wjk=*?(zdOU8edzU&Z@gdtD|26LF`;e_jksL5T!&{CeCw96vob~HW>G(33Y*ix5*uh_r^i`MVaQ}aB@mhd9}R}vkY!+n5^h1E{ya^|LVu3N(lqxiC&T6AzW4+&}R8*09?NLuqL#4rzOaO(k@Ko+#NN{f3VCP;oi~R?E4VcX8f`Gstks62_i-dbn?~NE}mPuxXq&yETa9wVVadz46VCXw}2tXQ1+-9(e>NFa$%_#WMs3SWUDE<_tRe_!wZfhkb#fkWd$E87^Ryc8}-9Y2%q(chf@JB2?u4C&=>w99)X<5Wy<z3f{*$|QU&Z72vRZ=9@hz2+_%Q9!ZWADIj|2g!<m6`k$G|#7bpiIk;5^8;~JKTOxSg#Xkop?31RUd*Y^My5IJ)<MU*RK9`?CO+38U};X*%}&5{Ktp?D#<_z#AT0T^Pd%DXN4Icyq~w(pwhS$fYccCdyk65lDZSj7%I$ukcdU}vBo<6b@H8sbgrdU6!LY*A-v2E)#L{jh@J>2<m0V$m6JjUYvhIDSUF<QzBLU7OWuyTzEYV65*VKn&1vEbtH!89B+W?m)!0@=Op_NT@M6I=n*)YyGA*9yw9RaeAyKWdwj*ha|%38SWH#Kd80tEimYbi9+S+Q0IFT$*6o;0uZjTe<uwnvcN5Y83kMeTOu1>&FKHuD0g&}QpqWpbE5P6j`3syMW@N7%`1|wP0J(6rJ~T<n4NgicXrza82%6^&b}KC6JIFqQ}p&he}yA_3e=RuQp#j#W}^T<LZ%s|0bSlVj@4^ZtNsO+jV)K-6Umq=&Ovm}!?FyG&Hg*QbI`_Avj8ycY#OiOcgVTZYs|T&M}ueaD#?QEA{Lrw3eaF=8Vd#?kSYWT-!!TxX~YM+h?|8aQLGXXhfeNh-}0^`nc?G4>PIohn1f~e2AG(--CoiC`$S^C6~hC1xHca+rt}@of_Ep-Y2?e}$^Iga5XxZypsNv-5e!29mx5Iu7~<;u{E&+!GLDWTi1W;d6NtK<I|ROTh1-HW%rb`ILc@jn#;awSI?vm_+x25Z`=^t&lx9u2`ago%R;U_2i@iWh1YIjxTa2q04c6W4@%iPcvjoP3Ks%i~Froj#X(|0TFp9=y-u_}i6qJvXG4{0jofPlI_gpnksSACS8)q#|1%BCjdh)xpo^(z6B4L=W38t-~?c;!Lzg$R7*cN?t6ue)Ksw>|8B%zx(s&|$G7ZC-2GesO2VX&wp1r@0SUK_ZgyDzqk_y!29N`DszBi$QjkuK_nSi6>>9n}2ryo_cU_8sZB(iAKDW{okBc){>pKQIfMDy&V5{D^E}2qac>fQGA%qHr>+>3$NaNn;w^4|xh;O^=q72A^9tJgglFAAypyv6GaOWt)Fn`Dus*ASG7JfEwA_J8UV0T74c{W84)os509-eCJikV9m)J724$;m6^(Xsz5klJmpqYNd-a5^{IF*X9;XZO*eyr$qL}nD`<Q3X^Ltdeb0UR#02Pfh^OU9e{J=OKf-MLkAI@|xUrUPsiR;81mfZ)p@#fyBATjKh*x|thC(`kmwkL=lZdx3qA_lx-duf!m2Af^D2rpljw?B^1gxHp8TCV%@)|hnQZ+ez!RYpE<@uXfC8g)16|6QMpOY2kNs7sXBS{=-@@_;KE9Mq%$|UxaAruUJ&}@c`H6)7C&=hgol^(9?oBIngWy71BlkCofUAF>u^}1Sou9<>S3$MbbMfqTSTgYq5INn~H$&Y~T;`JAG-qyEvfr<vw;=`Px;sp1bDGE?t9?U%4^}S8O!V1pj!M(<eu8M)7U*f07c}g5X>+Tn%V{k+L5j$qRRB!zq4;_(kD{3jWm!nxpP+~x3E(jTuw!DSD744nJjKg~O=bfJS$kbVQsKWRdGUU**cLL7`PsZ4Hs^;O&v-SPi_W1z^0t{M9Dh{_Wt@NXw3MnkoH5wI0B_}I~aJ;Fwy&2M@2IXD4mK{SluCW8k`KrtZHssprDu{y0Dpqy^GC(7!T!=;w_NObK2WjUzw>os32|^v&`-|oWiD83`zIBJ!c1)*d_WF#))CInSCo|b|O$gX|)$$U52(wq4{+kwPTKC4WZA#qDz9I*wR8!Rk$}ItE)<Q2A+8uUtXCs%In~D1@=~(=`O9~Z>B9|M(Alt)V!7&S0E_6|FWAR@Z^|$jvukdX-b8p-mxnRwmxC9cT*vtK?CYK6Y<53k6(@p5YkLo6LwLH5)$JZnRUx;^Y1`r_B)6VB+pVH5sku`YNW{2Z^$#Cy`U+L8H-C@$a)<={tyjT@i1}6Q<1`nZRpj|&*MTX`?)l>6YEp2)KqbHHyh%51#`>Jl2G?0ystUXgWp3opB713KzQQS?bPG!#AT}kCN0o-8ZC8({ftWZy43J!}rNw*IGPlfcBR{2)Xw{Bi%?Ur@fiId6WOPB!#a_%ocaNdHdI5x~p1I8}1)Q@XDS(Xd8OlUO2y!0|%zeuZ*2l;b!M_;D>uVKt`z!qVC#N59_)@KA2Ng4SuY4!uA$qu!1n(E$EDb9(e-vv^`97KKCTV*ia(_GJAGGk0wV4&TXH28<=>XGM%?{{I6`!CjDAgVT~KC8(-oa&a>bJz=QE*k-JrmIQ^CLNS*8Qh2#+}{YRq18fq-)ZYY2t~WU*BZtWm3b*v90iDkl`krm$Yq61;&9CXi7u>Se;r>75L-H@%yu&&Qv41nGzC#>y^`kO5WbSND>V1_+$3r~&nl*sB{i-hN~RL<#J{pUKT1@QSsYSef@*W#J%qQeRq3h~J#r=AIT-2OO18lm6c;(D3p1c(KM1dOZ>GVhyXE#kTaZVf&1G?J9IUb*jXAePv<Fis(m0|n7{0fhQGf)@Dr8JO5Y2|IL5Nz5x`lVCjeU3=Q?l+M9kTD5Jo`lUnt>jIvB)&TW9mkh{~H(Sy%o4mH=z6F1As2)vjNa|#aIpg`h&A6sQ7Pp{hsqs@Bz_(kcZJ4?qWN){3X|#cbQ};Zh57jOObBRC%6Yl0h*t|+H6S+0E27Ywfm>>K1L&1Bq~a@Z?zI<vSq<uc&n&1U0=RWBxIumNlB7Rc8;r#fclSxf)4Dm#$k0NR94JtMP9}K(g)2?hjLwut6?pPSqwkJgWxI{O%Y(*zB@S`=4lxSFU$Ib&N5mCu{f*h25(uP`Sk-sMo#rZ4`z{4INxA_=nL1-R2cQR@<EC#;U~?Np;p|(n(vXs$?xwu_4&LEHdy`lat`2gbsDs)%lJFyZP^a;k8PO~5;q)d<$sPn3P61MJAwb2!?*tP-y4VQ+Etvgcjmqmh5e<b)?yERpzb+B^XahDAqRLNhRfLIR6@3}H_ch7|Kx9v#f1x5gQ6>$%L0&3b}Dwt0K;fUkCJSNvIVi7b|1b+w1Vlm7=D+s0Csi$x_h(=f=;n9?$|_MYG*s~ap#vpg5%;H^MkZu*;3!yMP9?q)?3xMXkXzdk<Wy$@k#AdW|pRVp~b`Hn8w-W!j45~?F2@dn?Y>mQ=OK2KB@+*r-iW2{E(j&7IuE8z3V~f@_Wp*ElLyj>~fhcfNIrZ6!&1^OfTH+VFk!|KeEn+n)ro<8xrC`y4YIg+h8qj^U7A=+)`aUoafqRDaYXx>W(Sgpw&2ym3DOCM+%^%9`v*+Q&Sa+iWDLMYQWewG(gduM9newGYuW<Q-M)lu<i-?FcM!>A{c{v^n%<mC|&4w+}6+mhLBGuybD?P=_&mO?eowiC;n@}e1Md_7jxIn1uJOt$w$OaXe-z5@hA6fV`BGD@8>k?m}|jF&<h!qkdn&uwc=IV!*lJTmwegdhx}#r5l}y))S%g>zg4ze;u_Tl2ql6vQw0*`6oZuZ`Fxqk?dmq!U!14Xhz-0<komULf70F{t-Ll}w1g3&M;aVWo@o^a(3cH?_ZuxCqEDTz(^)E*yKy}5O^G5A@=~K9Cn#XhAmF58C^gobaz|+BqT$~muNLf=@+&YMn5Ql)Y9fX2PEJE)&sTT^#5p4Yf@oc#Omj|)n#hzSnWPl2ic%3@4HKnM;)2TxWkGNGkWI8%hwC3kf@UhOdkkF_A<AKza8{Yf9wJsSTEXjWV|-CfKKQw%jV~NLQ-CAx@srDWH-iyQOCP8y;1p3`TQpU$%8oZqF`9?uHf-{?02WQw@Cz9{O_B5NA5=Gq%MO5g={<Bu=UDb9c5Mwh4<?i(GrLtOWVOvGyn}lj`~Ej3m0>k!qQd$={Mx+C*Aacy=`6vp=lMLN)yXZCtaR*L9o}|P4E;rd8Lc8g$+?K=ITc{-uD!Z*=Cz}KEMlGC$Rb4Jft|sa@7#Jw^VIx;?n%8d)s32^48m-#C=)BR?Z={Yr-!5urB)&v-@wTa$7hMKz8&WGghmL;NC9Os$_r-~HbRw&wRe?~5Jh92Y%QTknHZJj$eDr9pD#R5zTdnluzsy5J)o9IjO^r%9SF#mW?471q(u{K%FMP0!_Krru3i@!PKia`1WyL6JJKw93+(7lUxdokgW(4h*z@13u*pS2Uj{iM%Ed+DkFv&~V}6*Dq(0yKIm_?bMbjf!Gd@WE&OwPF*to7!r<M3|3qhx}#7qT9k)GW}s`79xNN}>xLfSPT2LKh$651YrRUW86hauM%DbRMcd*m(toT>tDd~u;5klDkt`~xE5v|SS9_I=&)9Szt}Gn|%!rV?>VbjO__$JMBL7E&*8stB_`-7wB&BHWd;Qxd@<C%VGP!I2&gXSju}`zh{D2A8&Uud=+CejhB@{8G2YJ=MkMfPfmX+?(tn!i59`cUy@Y(CF(OD5Wwjy`7MaI*gp|<PU3B3nLhxC0~m3WwBS)4zA!6Cy1+UwZ2yPudT+EbE@(yBxs_-%#8tsTR8`mqe1FgQY$*ayO1&1NC@eV7T!McmcmNc?!S@iiFty}j0vc#nh<FJ4Mm0}3jlVu5f^SN$1!)cr)XPhV9N=+HI50_7~1qpk&Bm=75U<6)|yi+h!(50O$Z1?M5%JtP)A*K6ntd%6W<Cwfihf|Z$a1CF?cEHjD`Eu$aOAnCPH=oaOEM2R}}m6aWpGt>%goCGhUu8FU9X4PrhzGpiS5SCdG}=R@9=i3#oI&r^{IE+w}5CC7%_3=+09vp#@P3zm(r!@ZNqI#jvk*-p|q__K|C|b}g%HRevBAIKygA`BfM4bBnC)-A;v<uOmV;me}B%O%v=ytUDPDoUNUh_x7@0hgY)ro8+984_7-B)yD}gkP3EzdpY?&JRM)4oR_p?3F0AFtDB&ssC_W~#h;%?{lgvv_QZGS_pt$|Uw5o;&>4g#h_L<Nq_birel>q&w+DrGxlRy5bk%@c*X$M04k^~EPl=1fw>AO%jtKEGwFxE^ADHYIw$Ut3w1)Hve_1#ECZPbsxMqti2^A)pQ~;DjL9wU&5?fTuwS(!6NEX|Ka^3qm41k)@>@^0;J}$xmH+hy4p?Y7jbbLMO-Khin%Byvz^kGVotZbK-FSR7TYz_*-d`?_sG`FJW^)z(YLF=#umHs5ob?TS%jeE{X%k|+GX&@k)I-6nq5OIl~S{IQ>NO!||+dNOTH1KWUwp#^<L=armzWMAYF@QFqoclb=Vu%oN2K>B|w~r9EEasHApKtt;^7X0^w_@D0{<15uaetv$gekOlX&yhmP?^!vN%*5I>7=>YC`F$*+*B!==bF<DK<=x$5^By3Ws?`0RlS(6x!~&xCcX-q1R<5;Eu)NgGPhnn#IGqA^BDF}ql%ZZ48rYrOQlWj2?mYPvE1w1O&E5`dzeg}%EK+^IGyG~wbhyrrel<0o_kxp&}2V0OLHmQ+mYcllt7s7KFQaMOt<mg19&vFjbLj9u^>3kYAqqg#R1~<4-+Gl_{$h=VlM%j8;Hkx@avlQlu1Ubj@;F4jVNewhx)g6?^aTx871VTHsjkdn1K8hG$e%48gl==VpOFy5vE(`KHkMkAmorD>_bcG!kon1R6!o*5m3mwo~HWV(g{80e6(u<_4rpdE$go5LG`Og%K!my+?V~G-cqUeFZef`iXeLoa`~OKL<kHBFTh}n*YmqI+0}elDrA})_gHav@6+i|ch4Kfrw=T&yWeNSJeDKi>o=K%6e>gR3LtLHIKa6zmVJ;a^h(pFj*C5m#hjWYCslDf`HWUgiy|ovU7t_A2Eg5ZdwQmzK|5Rmcj9w^6ZA^pxd1&UNtfZ7CK|O9MY@N@=G$EBR{<P1zy}%X;Xw=T`jry`f!}~^3&vn`D3EfdSWyaI=3n^=fGBjVw|`>k(-myhi`&)z+Vd-hqt9{)MW&vqq<rQr1cto#-$B5ow$~TrWms;WHOE%#(jvY9Ob}oYC(+0T;>1kHFgT|&Vy*B;Ml|)p$qN0EWY8V#Uy!w^IWY#X4h~15Ym~1XH7rk`tLF(WFN;IP28<aR!6tX6S7{Cck!te>NeO6#SEjfh;b(dq-cv%zF^DFc;#ogxXp7Lf6ez+PEE-8Dd35G%zfj?cjXN)eqlzetcO=~-YH=T`h8}pL2sC|o*p4afnf#DjlMk6RjD%XM5k*wHSW>ACA=Ep0__^i0{)lX|hRhlTB9Mm@_Jn)^gj>n{A3t@32Zjbq>uLxKIyJrXc<ot?<t`t1y<|GUt!!n=Dql;gkyh)!B0FX%2Wj3JVU<;nrruP~IIs%(20;~j7h9GaRJ&DN`_D$(A`l1^9@B%~qXfc}DAn|MjV&9)u3T3En+p81=j<)jI_e5hK6t}s$?tOHgwXM!ufXwkn%YV`7Sr*!6*-i*7FI~u?6LwBXc8LwTvc!QB_9OaNAdJA1E+}&*m>hsCLTphpmz?30|3nR^jhUO-M1SYos<<BaF8Sxzs}&^RlZ*kh}SgONE3R_!PHG%GLsU1R*;))1mvHiky0M&KNS$l68zA$Nu#rKaFM}D=utz#frUQM+?=`x$)C-u#=#906;0&1_TlBXmv)v$U_VV*wvXsgpy5kVCtubb*g;}^-sp(8QY7%c6iCg=4{iT$QCRhhc|5)A&nNT5#ZZJqj{|EV6f$__MmPmX6w>xesORp_Glc4}@0A0JS6%HP2X1E>1sHTyhp26XP->7Q!e47$E3}>X6&{lxMYn+E{47SnJ?bE4>QXAj_e59a=@q7hRIE{r*(^*lO&9O{1q$G}^99EPgl5hpu@kml01i~5Z*3*n-8PPT3_U1Na^@`oae){;Q7<w;I^As*b;9}}aGU=Re}R{a0mc;!|8?<)kAV>fRJ8}5L9p@VQR#^{SnDD+IQOlB9uzh>&I+_d<@+H8o1f*EJG!fPo|u8;pLNSkN!YQR#6pwtVa~0PJ4(!=GO{Kp=Uqv?zda55H}!X9FMhvqdpx>mgdDp!gPH_GnWdeQ2J0BNR<srdwxvIkQ=!V_NRP}XqDe9ckL1Wq7|fUuDXsyETzGtxwfDc>LsaYWCXFQ*`5T?|g<N?MeHu!j-lQR8@Hvfb%Ow)d4l}3($RR(jvrV_kU703j*TS36z%@y<04V0(C6sLtklyLGp0$uj@R+<;b|rrcXgEQ8E249LgfRn644KIc6HUhqF!OOe7hx}MhJFEZ-UyHy_$Hu`kaBpA?oat<zS0^jq53eh{E;3s<BFM!qvSY2QsX}w$k5WH^)3jjPXYeIX@BSnfII638q2?RghL+O;oT^HG)Hd8kK_jBAR+Aefm%`Sin{v%>^~=~?(`QG4EAs^De7w&5<Ek@b#w^0!d}VW4xXzjO86KjyLtSp4h|Xi+)3x;4AH6DMwV;Zyo=RDUs_ym4>W$vc4vcoVz+K?i-qo{d4gm=E+X&!^(+Pd3Q_^cqi<fr$()vYb(@hlyR1=m4<KR)u&tIXjxquvegvSDNjN_%F*;15Oro8GD9vq}sA_fOEb$8~#hfjp_B@7G{A*o|-_y1i4VM^bnTg%8!GQiq#P5T}zgn0TxW>-_cvCogA0GJVV8=6ob%^~c{a!2)=aJJaoj5sIb?dP8MaCBu2hg0HCNG*I%2Zk@ZvH@8>j*`=;ToMpK`iN}4Ui@4(V#X(z;}(KdDav^B=^8as|Z`P<_u0hO3-BMP|E(cM}QVCkpDjAwD@>2JU(lBAepR*oKuP3P?<s6ql^!)N?5<-(ic?GiGq%$6H(rjp_)jsA15!Wz>6w7POXFW@Gk>n2$?Y;Us6sXu2-Ef$kmg`s+Qs4^p0uE_g*WUKo|TO_qH7eT?FG)fk!5*Vn(B_fl4I?^|qI%_x3k<!m<RZEQF>aN8zlY3$nKD5q)6>^{Q7rSHQ`eg<>wi)-q^-^f^`HL@h6$@;9b(J$3XMiUogNz#?9my7I(+={_s|<#P~GT`;*>+Zy0j;ivjU@%uj<HOi#MIhkH;pRQ>_owQL{4eM?R662EK(V2#sgizICiY$LYrn@Y}13GxdES|eT-=bIZ>iq1Ph23k;Ve;+J@C7{+Q>`|=Lu)hRYYxJhM~YNkU@<MzPkJBM=$09KcXBhGIdI}-goRm0{zZ5vQUW2NVonaiD3cj8))6l+tUxF0A73<hzbSZA+X$zi0JYe_2v_^n)hmR~zJNem3K>Xro|XbwvwfrwfJvgDr9P&Q-bvJoa>#a0=qdV6ystC?d*k-6{xF^3K&#|n?9>5AJn4rGgN)X2@NFRh%o}1l@RhclyL8o~Nsf~A)ETQhFzD8x%zh{rT)y<T>u-Szx4r&bqI~kW05M7eq)t$S+ue@Q4*pjS{i*>A=0vY?-wcg$&<5^1HANU)I-p|46>5wayt>d|`o4_izT@ek&brt~Qmg7cB$%oL+E;DP(mOs!5h)CoQNXeGO8xs!iwK)t`7nXa2=SLU04#zEy4<=I<Okxs0vGpUDggHEu}3!9My?0k>1F5=zX$-<jfKZvzCp}idQ&r$&trRRkXu<yA<c{8SS9Fi2FzNKt!x;cHEm3$6;CwYpyf2yIJwu{N>5;#xO!v3%hO)y>9GV7T-ra?sf+SY6Vv<lgR2?lP;uvEjYxif8S-_>b{#SZ&IDKX{K+L`vwd=J)VmRf<*tW|mM%S<Lm>B9A5&V$grSP8D{TALv-~`4i<F=};mUjkvMFu`BmQEws7j|9%2?aOsP2r`UH!Cm(yxvFJTRslGD!#jMTK<$d_t2~aHPaF79ZEH-0WZ!v)f=9Jz1DU2pX?4He~?qpkqN`DR<q^d|;YX_%Zgf*@|TfJNg`xL?S6#50(}5x2<@?p{h&9k0hGNLmR5&%&;a@PF8Nu9|hSf0@F`aPkv<{>X(R~kc6J$`NB!{Lm|c)W0X*yAlsu1FmG1>$Jok5ZTb9OMga5<NS!v+c5q}W{4=uUetD+lDp{Y|U(KLin=abrI?R+EPe*H&sLEGbVLMl1t;@1!zxAAKl@EZ2UTOTq#f*Z*|AT6`6|OaQAO2?S>I$#>7@QbVQM`hbqt0Fhzk|jumYk>P7A?-Fh?}~C$oV^{YKVb#RiG|kW+Qbd`YpB8%Q!LXG5LU)L~z{6iggC5cHSrgET`?m#-ULZYj=ZBYJTo1m<h1?ut)dIR+o4&ydR608o-G)!%7nm{J+VK+vNl?jo;314wM#)wCk~c`RSktn7>GRIG<Hd-S4^LeYaDxva+%0AvgFpqY9)T!KEte?$&c_L@o2!r8#1%TE4!Nk+3#jwsLW{4`qORO`|s$=7D1}yxuDBOVK%}OW8OxDZiWt(VT>Wus~x)B8tKQFAxN6Q6oHYFOME04F07uTy=<YH5Y$2COD~|N^84@i-AD8?gbmMhGT)P>+Q*_6O!M{Ps<{*zxcQ(06w%roZZh3Nim=mzpXMbamyoCE8wBF<z=MkRIn6dYbxYE%B^N!hacynF@PWRo>osW{v8Cc3AYK$$34+Ut@4=!2&NUXmRz8C4;pI(#ImeH$pOSJ1yy!cCAO9sXB|t@ti-3mv4Y?s61)5+4zm7PL~VYCd}Pg426|h>8b|9)ZJ88?W%F_Yc%Mu-2b4({e!mvTc!PK~K%lGFW17(8#7vShs;}Ma{(xbrrqxN>RLHhRyw%9s_2eUk>NpPRC(bqvBe;vNKV2jc3Q$+FM0y>ETH%S}6uwcm3GRQHE$_WMLyLWLBd`h&FEnfTmd{zl5U-6P$Y?WB8&*AImhJuy|9-vU%~Ip>b6fl41fE{MVxJG<C*^du(gGZZV9hyopzd+)h3NR_jYKpRJdv`&*D^@9@`u$DHVs@5I0)*4#n`WQh465+I;9~n6?zHh4OTF~%%J)Wc4hgjp%5_xy?8NrP_Yl_`TjTf1z{Yd`k->K;Dk)jzK{v}HhPgJ5FPfjX8PAk>0{}QoZ3f-DxQKI8^e$;8c5Y*-llj`Nvu+AkA&KfL711%_<hZ%Es23^sKjr$<m?jB73(!N_=%*saD}OaIKVV(K~k7zTcQT;!l)uu4KAt11RJ9Nhz_REMzGNsq`o5zEYoJR-!`+}xnf6kWe%V&XxVt(H-N`g2<v5q7^B6M!a|AwB<6N>!$h<wx&1r%U-JyUdPT52mB0Yaru}%>Re8dn5sal0zjZB#@LhMN{<DiIKYD4Plk{!c!zX$rAoRr?Kekax$D|=8tC8sl;LA&7?7>k1$I8}NFeo+<Ht^SiNddIQ`?Zi7S_=Ai+Wa{7WTlomrLY{G_kz9<Opk!;hFpBLfE~{*(cJ9Vy}5obWX}RI%KR0V%??Ljp$M7)Kvg=%*Xs4&1!l;?y+)6(YnetHS4x-X-+p2Yr?}em^12OfqPYzpOxhA4`{j{KE$ihtmR;^z#2Gm{>mOoy<iO<rLS^mN8oQc;0MQAu3n_GhI)c?<Pk||!JYW1_E-$k=CNq)Ex>Hk2%7xNf_aWkb#x4YSGC1+*LUCJd&LFL|Boo;_qB%VY#+((2tfrXp!unR|iIN`F|EMD)B*%W>%WXmoD<kpLeEJ<q{_oo$m#Yby9ddTE^{xbG9PlT8)v8+i@RkGSm<QD*o?tx^wPYML01jEA=E;x+rhJBl43co}-oYB-B-y!s{cVu#{=jV5TXfvxma+4VD$!C5L?z_e1CTiSLKr^&M#_ve5=ZLBa?V*lOt7v`(ls6Us(daR*Vr<<8@w?+ZfR>iY3fW(VQS9s?fiT!1?ZHMcC@jSh^cc!$Vz&6B(GIX)sp+obbhytM+F7!Ban-x+kCFX(Rz|2QL<Ovw*7Y~?`L&j@xyFV|GAtMSE8RSTU7MeQ`GgBH=h}?bcB5-jo$AQEa;+rE!|8BXL7*TE{={(ha-+X0?M0)wt17v5PyKRp9_Z_@L>ubS|>ecLe>;w&C*OWZVdg%``FPYt;73sesH=AMLT{<hx89Njv9=1m?B)qAZoycBA-4}Qi|NJv9MTfSDil_!VL_P@X|p>2gsb<*IJ05Hd<wwKN}{OPrZj(u<ysTGxWV)HP?zwzd|)Zpi5y?O~G~O1-yn1m9Lr}$k^aaWGUVMjiP$^!)c;UnNcz?sQ!lpE-Z9{rVb{sWS=Y~LxFtgFFYqql<UpPF!6)ihI*@-#P?48I(EtM!Q%I$Mh22Kcf8`4$u}PHdM5i7^6#s_YfA2WKQ7F3D2Yr-6#26fkE>=Xg_rsJ#f%XSb2&n3A5S-sDmWo42%>n7=S25^sj(=<8~HH;pD$tdh{)PO_{})@IJsfZ*4O>UAu*DwvkPCz&|~S0ED;xyOiRBgyUlmbd2hM=b+1p=mD(k|{IGe3oTN$U@9Zcj<!c|Kxb~()8QX>_t?3I;Y3p0mFPR^bKY7|Vr=4x0kj56$Bc{1Xcv`hG^P%9ZqSvVAqabYH|1`?aYUjZi?=ewz)v4N_BS_g5+BQDFtH$KOR%4VFGP?5qA3;o_J}~A5)4?HnQ@sIE9_+}f{s2+KcHn0Pnt)hqLt?zpdS#$d*i<=)m6Kt;>2WI5xz95pU3f7$>iO^Pe5izHBqR4wIG?;0=E;Fdu@ZHtDUmOEyPgz0A$n{_lOy6}7*znPB^XvbCqv2>%*5jUUobaZ4jgk1MNbs*QjQ@7jmk6#f)d0k0Z|@~s7HE5NV1i|5wl#|L-?8k6>3*~a-XI`(>baL1}@Ow78QdG54zjvU)oW`C!xE`Upnd&S!(%<>Gz^2T3GWXw&F`g8x}CJdcw^zh7!XTZQ&|$T0cz#cg%>!gE7<f7yPB+=pgz<FH|DQWaTvWf`9BJy+22Cj`v3edU9hHAoZKgz1xsl%rtsXTo(Zfhz87*!rVLElw1RMc6EFU>b=ohi(0e+8DsE_fw^d}A>2`gZcZS$q^u)3w!n}wz`{Nz&`GoaR66HFi}B7F?NgSrPQi4X^#NI;Xi@4oa{AV54renn6(*H$OL`3Pg7?mx;bsk0k<;5RsoC`LfwyKUmWC&^C$e>>6_4;it$srmCMoZpycS5yyS*LiIi;bhWTyqIBh!$C(D!L$hD04Ws%gx%xT?i0CE?|zg}<;OcLGCp%x=^Qwc<p!Y%GqLp+P^Ow&WH=JE+G`Ypt$ok(q>pZCC^=s!Z!MCq+(A_pO)!8oBH=gi0rt0b0Y8hi<Wfmw0sQQJ>zwBf#4|6KXqNUq7Vmc_PtnXyMg7HJ&RR;}flAkpnF91(SC%(XVB(=$>*eh4xULJ7P$KE>UA>i1(k|aHah_uGmLJw=9L+RIG`vo|Vn<GQ12D5^E3hv-Is9cZHG8lG`M$3HV!l<&`mWc2rbwpDXQUH~=ErF<5F4W@&XscG3V^;H=0JFmyEQ-V*0f01*7m1pz*uFEDPi4p698VAkx1LrI=InMGd+IHWr(4!<QnyAA@T{7gOiVP8K_Jk*+)!UL*WF`6s>xoID>Z+hdPp|Ihu)`Esz>1@3Taf%aT5w_lHVfK_bQB}9ry38a#n|42SGH%#D9B`kLXy6j0%I;rtGkGKvM1Qpvh+S}a%Gp;S7;?7ykdd?B$w1oLTrJ`J$lq)pLZhxEP9aHGX4Xvn&37rB@5#&LNhwUyXXe#^doUjZ4I3G_WMbHV?eez&agKW`?D1A;@LHD1CA6-+xu?mn#aj@A$)5=!aAi`%y1?TibMo?hH5S^g-#}Mu^TovFtZ1yd87yCSx=0+cd%-sV*y13_x8C<OLIOvobhfi^Q?1n@rv_EkM}r@9C=Kk;FAG@$%aWSguTWG3%s2O0jd$ygO6~*<90-)&-1DC&R~){%L%LX<AVA*H0$K+QUp#x5ipUNl7A@)U4Inzid=T9UNq-pz%kB=RDSXrnvkRKXr;Oj~C7?PELlM=_PEs2VIFv%dyNX|+V=c4SoP(jU`#v~XA0Ha4UV(y>Q~(iKJ^NtuvTVOg6@3~QG5k28XuNu*&lX`RMK36_BL29l+_(ljeCbUPA{bl*$G-i5IO0^BJfXt`eiz|H(L<zqcPk=%bayX1skDu1RmSOlmN`1yb2Tn>KBOuEdJ7ar$uSQ|QDR}v);htLWs7Bh>eqNoi9KhE#AzfVF<WoG?u$X}eE#Bl4AdbFLmCA_;}p)Hl|-8AAv+#v++6%@(Tf%Ehm3P+`4Bhn?kmob^Q2bH>^(h!|8n+1LH}!7uPN?$2N5$A6iv)$fxe&1(HZX*w$m175Vj};LmsQ59%_>oq*RV_sok4aq9ur$qVRV7DIZOa7oP3tAk`iXRdOai#SG!nFMHI1Aa1x=-`6j0rX)W1Gr^1`MqAU-q!Lf}ptz%e@I#B;y5?m#X=7oWV<IqM0H_qBOks`HAt2<>3g*h9mYyMjb2ncd!C2*W(Dsv~8Gs_3CZlg>AO^IHr3IM^)@ZH?-p}&f1yi=ZU6b&Vg1%k2wXX;Q$8Bvho0T;Z3gafp6F>1=<%R%sZvd0Sy**E|7#9!g1w=VK6Ho^XQ|{ZaI2JvD0+$_b`#*I2IVE0a90X|;Jv}QaT`~oTgmg}p3}>Gxc+lPw1@L-;+HXvbrL6up4Y<7IPOF?0#)0PekH$vr$R4lWRoAP2i9}#OE+Du)c?!)Qea(^EUk7)Q#d}bbi{#5wvxE5>Vj>q<TRF>{OOWdj`mN<MkBIdcpA~{3V;?TAOPlsss*<Z8EyWetr?+A;>*Wuv=jg9{SV*C8S}&)JcOg$;5gjZ#?}NWxbpAC1VRsgt;1;>>1>}!T(0T_ipSI?Q#|uIs8m)_UV}D^Xkut>5ZiV8IW|Wq}m;5~3`OH4rBk4PYg^R3^ihApW1$;c^(Dn^k8(@ALj<Lv5iIj=f@`YF_fro&Hq^BpIzVS}>?=if9MvqO1hY+aoORLa4FUS=P5(mpYQ<_7eg%YpN;{1-lpi2?Zkj6De<YT;&ZxVt5d8+cq;|npQwk8z0Wv2IP?BZz$j$fGjq`G!o{F}CQw4B?Bbu^@FjcJo=pTDXs%4M-e7E(p@yt3(oo{`3jmJy@0sTeJisfdT^c27*f)YQ!o$9Vyl2=A9yh0m`yEhybm2LPNWyy3B;ssBRepu_eGtmrsvhK2vUv2Gb++gNw^3?L}jYrgA47T7+wObwmhmcn6x6$Dr9y&mG5H7YMU%f*Q5Vr(p@dgE!eovz^~IGwI6+EG`jvf!p&=wFrsv8mY$gean`6K{7mwYTZFnJOR`%<bS?9B$dC3!C;dFWxKV?zvd9gqV3DWRCh+H%2e{7}xd%h#Rl|?$!BdfpteY$oevfy_cef8dlp#u69eB2EBW)R`<(Gn{JL00x@rdT0ib;P5b4%ld`Mr-Lot*kvgHSmgvCk)PJIE#Hz)Swe&0cMOVwDq}_ZD!?LgVzu;<j-@6^3-{Fpfk3=acr-G}+eCkeX)9Xvd)OSv6TBQM9N&wl8XtDWZL>_@f8)jPTIIOZ0Wsvu~@}gUD+^|uuL51vfCRkFh5Zy4iF@-y^195jB^q4m|9Z4~9?_^!4Er+1FYX(9a8t}$8cGA)|HH|*YTn{BCzf5n9Ox=e!5HHf8@@7&${FHWNTr04s`bQ--{}9~)fR&z}mkoWN1pvFTCKIO%n=CT#OY6s2<7}a~7j$7YSh|>FF4n}TdZ%;R51~<A9fAJ|C5z~T<AJ8>1)DE^BeL`!awnpFC0ln*;)B3*X(A4poG#p)Bx2-#pY0MYX(MtJ`P#7<{X;s66N*^CkW*4(^l%N3ux1k=xsOt91n<RIRP#9@6$(g5`}{Jerg4P2&Hi1ZS#54Hi<7J|12|k>PuZhNo+O0{I05G~dLrI^C>ua2?c;kQT+srh$1y9lQaa1<D^;NpD8I^Stfmk!y<N6Upo}@k{3fC2LNNmjUf&PxO}1yU{Y-rsKB34X2hQ}uJreS`6*;P7vwoi^2F^3^pFkOs|1PQK%gZ~{m|P7cP=%U+^lAd;=3riygSJO8;8{*|=AyhiEQmI?w&)=SS6&l|)bGg|&ZlYyaa((fqd=({q>J{ZghJY2$uVz+o2*NKw3nL-2vZPjR>Cba7*E6rqK1C!j;PD5k5X^|;u0M<j7We=Ye@pQac$|M?67Ir0<dw!WptUmfUBWM&S!l8(H4Vv^`ay0g&&V?^+B7C&{V|U<YC7fa<HjQUO33pmI)DE-xSB77$AAdri?woiQcatQX?8HSYvM@3sn@1Jqgi}a3`k;3uO->kpr<_W+gm-qZz`mS+a)?uHJ_QT*KR8U-F7e>4DksG>lO{ZLgEihlHUgZS|3+@YBTpK{tk2%#Nk|L+o<_($2_%C!7Rj@-Ttt{1Y}2J(7)?H`nPeHLgf{8$}3M{yMk86}c6(%)A`h=r=^mWQW2Gj#dlYGx)^0G28V7a=HOp#3qRw!PPQ4wmoR9MaL)qaxX{JzgP4F<bbF9TGfhjK>uN05*<wDQIv^jV-W#CFaRXzT6og1LaKFzP(}0(EHSZCqBA6;#4X5VP~GByI1tVGc<MZ?bJhL1B@ILmxY)_`M8}>uO!(<j>OCnvcE28NIUBGpo}@S_+xzMwr8`5!C&!LPrOWRD$%6udM}9pH_1HU>1VP;lQr~rfs5kohy{TofhJ6$x)p-I*QJWF*vO(r$ZrA8)3rr!&0D(-%`5>Pp4DQXFw4x-K%O00J5KX_-Nz8svRhHbMc|{6wFyA&bxQGu92&kT^n2-dNpX4w1PnuA|bef&L({#kv46si9sBo2sU2Qy>**pV_{@Q6g^>o&TTPWyV7(aEQJH4+w4j}iBnDQ}~KkNn$`8dkIY>yamS!-WWJW6fOLaU^-DGe?Bp@T(L9FjJrWtesyokEp$;5lz5Y&FHGMYTQ`t7w`vrrxGV3gkQuV7Ovm!|H)!NYR>G3#*tlzwUE5WeBbIoMG7f+IRXnJ3C~ZgClbvfU#H<1N;1uTqCRTS4!3x4y&!L6`=@3UCKaQFrJYK;%?7K=y3vII5G>XA+)K|t`-b$cTH$$WzWsY+(v7J!6sAAXtK+rvl|=T@iH%ei#fXzKxKGkxP?oO3Z_={z-wd48Dg=i9i%Am)|c;$oq}xEtVBf9S4%23*GORFf(6zht(ES_Sc)|e=00rD05x;JTb4UQf2wVTRKPEc%&U6Yu~>}<NA#6%13IJ28A}cj5#mlz*}g$E3gH`;rIM3*zm{60Y>EEy+=Gx8;@4H4Hv8Ut3av&VwCD9)Ko-izF(^H!_YW*v=A_X3noKwRC)e5KJFPYpT7p`!vuCN$)k#fJ-kS+5SA&DulpVV4AVC9;7jbM}M(=FA0aCM`d=55R7Y=`_I6$rWkGFUjfNp}8LT3v+!)FV|C$%H2cS(0;XQ`lBExS8>=%et|rfGG$M5{tma&%|HU_4Dr=hECqa>feh2yo)8Vw-GWbPpd@<d4IlUoNMDK&kb%`+0QyAiKtGtI7)1rJrM|Z2^G{0@{P~l1J1W#qmuG7RT=6aMC_r)KXsJw&+Gvfm=;z0Z}>>4rgmToR*<>2%T$us{+BQ^_z&98zlbWVHJPWC05(QxY%Drvc&-1GCoZyA8*J~hn;2M(F|ZK?PDaB!1lNn0qqhPE1^7$DeSF|;ehfsC->#n*hB4xJ+R8a0p*?(S83&UlvxWlQer8nWGZq4X8^_U3eip0F|{tzo*ToO*sTOhdr<3++o8?W9=JCgsm2!Tt*xhO>hdJRXwLxzuGT$nk9Y~~(jlAE4Mp@rz6veydvm>b2n~b)UMu#bx1qw6JfLC;g_RR}-Q_r2%<%$6ahV3oXsbiuIvEv3hRFK1vZ$m~#C@y>>fk}5(3TRG!K_@a5FHY0Or@*ms}{jJ=6bO7>EfL086ncnsuv!LA)fR$uYxzpb)bzguqJc$lUz|cY93DX6POE~Oz*H~r|h9sPonzaig;SGl5Qq)4K8^QBB6_~pvc}JGO!zVLrE!r)kE|WE+RC4=QrD5jPvM*Vg>^NKF?!XknY(5@7LNuu1?sVh}*bu)Y?Ls7Rp`4+YjFHO)IXK-4D`@>BA(1H8d@lDQO(;J|sYU7N>?sKgx%^k*ra0pP^X)kQyR-X>i8Me2}M$&}i(@Cb^TQv>UP1a}s!(8ZgOIk7K&7mmX8kijLS*e%s?!MhJ`fY`77JZBSj7-Hig3k>An^(VBdJt{i}>rDKYVQ%OHhah(l8`|~1Kjgcu)2!0h)3`&4k3+Gg-f(XNjAzQc}2_kq%3r#}W6-e2k7+;~SvSns%*n68gdk0Arxc2qi0bcEoGt90s8UY)HjSh_0Vy3dW2ojH%1-aQvi4XJd2`nry7;R21GJLtZ<@DC7*A~g=Wk#lfqF053t|cf#z6iG)93&0LfX*`i`5I5A@_11tx=O~8gqf7$R+yfNGUn+bk+Y8?4B}*-(;1-82pUj|@<{GCtqRreUt<dLJ|LN~6eqFT%%oqtIpT&f5B`DW#L}OWudyebd31bzE1JEIm4Z0-bqTp#hHzJ*TlK*1SI>JTH^zoJS&RlXm)60tISrH^ljS5gOcJAlA`W&)Z~FC#`;uc)Q(08oRHrqY5+BpXWLy9ZHp~qy4&jkz4H+=QuAj6uFIaCE_R9HjeSSv{dDBLT>?+7t(C}1+jAsul{(3h$W`~^*8&ZPYXDqj7JF*|4b8=Kt-rwc;l{|pn>2V|z(=yl4;-h<&@$p`AxsQy%JK^WXxuFW-dEw$6Y3!n(8h;`fNgPA~(*X<J<^7%R#Vs&foTbp^t-5Kz=0{fe<*7w2vN2J}v(*m2uWo@mvHs93B03ifc-oVC@Xs~nX~+v%dI@-PDZGRi5Wv#;{D+`vLDhEm2f^0{CO_-|YJ_goA{?`!u;LHQ8(E71YV8q9zwrG=p`DKg3?`1+I3#`<AKz{-;9G>tMFT>@1$HajhP4E!!=%AQJ(b+_e$ch#$g*KA8M$iI-0a!PKF7FOQQ3W71__;T4BaFfXGrb<Wk#MYh1t+`K;0*;mp$nqk}gmXn#FY`%EPd1TH?1$s<&-{*Y_7XD?f%nz~)lzJ_Q?2X=zE{()iIdcSR}$ZpD8G!`KFZvqnh{oaFrr=VNC$X0a45%<3$%X<7?N1r>oFf$iPTS#odXBX(9L0!OG;ia+rEc{ts1@{FeCKP||KX{9O$ERe~y3R}%_1lMdFC%MktmdUvx=o0!iIZ!76(uqE#NUUpv$S88nWtbBKJ9WKh3ALMnDpXq7^D4E&g4*vj(66+3i%3o>V0E|kwvQI77ZfRUUZT+6C*_L&Q1Ysrx5>|jd$?U)N0IneRwMrdduF*nQU%e#%xVTH0*`oWdeL3Mz5PSc6?EYGHc`GyZjVb^-n4j3#W_+f8Yb|eAutVS5xW1>Z$nYJ6t78LJ<9zScVRT)&rsC~K=m0uwHyORl^<3#2LksUDH1R(hk|kfU)?2vq}dvmCJgOM%1u*4AX85zqGGCZTvuq3)i16@tmda7b2k4K4PB9VlsfFMQooM6QKd>44g&7~if1R^4ruwzHcKNiqriK*hN#z>NO?>b6QEUC&7ms{X5MG9ze<NtNkE@AMis~+%U-~1zY2R+F!S&+fEk{1PBpZlxxujXo#ejy%@h&yE8PqiTbQq~LoR(U0zpXFD%yaI&{i4=!^d1w?o{f5mxw3GTw&GCTq%V>OfZC+6!n(f#7Ih#A`g5eJmx{O%xR|x<d;d>;?k?bv-znAe>{x8yrf^E#UD&FScK)B6yG|7q)JyXsJ`1TO96Xu)x(>LP|Q?dA3}jpW?r<%EFPDt<P&5!Wlq*J2AX8OpQ(A7<6)UE#}53uK*uT~_JGL4%54-sxnheft`ULn-N$+rZ8Vln$XY0UlEp?jy=K@<Is4R80dINxUr;LdXAFmc=7$dV=K$?>HH<cJg(Mw?ShcD@K)P?49SX$#qywzuNs88P@iSWDGc1a+cIH9p3z)$p`zEuY(G)QC2IUTn?W(2RmH5)8Cu+?5z^ZI|_QVdhx$j6Sm8cu2l2Z`^1mBOYLrc-Ooy1(Ln`YGM-%oo)90`d$I~HQFVDbpEvlkL-&*Y`OW94W&*QKBtU#ll|_a@U8>ot(MbvXE}Rv$*`#!L&`zbuC(U1lfVLAVl^b0QL=paB2&B&`?8k-5mv$v!Ftp`XAN?3Y(%6Ztm6%~Ht_{l><~xXv@t8<GUPiM0uFaEhrJou{G@<sEjm|2!2VSC%Q9<6`MwnI;vNvIvo{U+1?J(~Cx>rHgN!N1hWEoAvT<2YlNs`cf4a1{Ic;^pn|Ge#PbdGF3;@2DZ_f$P9XFagLuS_#CR@@{hPIzW|>|aNM7Jc20*T*ItSKONiB0W8Ga!&;Y9wf%jNBB}~(`4PA*G88R2SxKc!JKW01)P?a?9s#QVdgTLLYt#stAVs3x={)&PEO-t}t9_uLpEnaJAAQ|G~#gYyf24xBHG+5fFG@e8~NJ=HR55AVJ!ZI3DNwXIF&5Lo~VAiz39BZiEW>&IOE3NQlT1C}7>U>(WLx;ihB8d=`+<IbL=$ogg{S=HT%@eo{??*Evemydj)^d2H#-*q&68hM8yOPq>$Lze=mM&Xld4WUoroJrmCGgLLEREfJmMw0zR~wI=+yo345tZ6CHRjts4^>-fRpLc|8~H*;ol56$)!EeR856h<!%v}o{n{dJ7w5ECW5+HBW^tS^v|zgrVD`XCJ7v|XqA1k$x_)#dJVsp+XE>=j_F!HSj3W{H$X=P70R@38{99^_7>*Wfy%+&;zjP!t=-6aRKCV~OB{#n<@8=am!9E~ZL35Gl(8FB*MZ0N_W>qM)POH?fXq-!{)cLL)6ew_~iBK$Te3qxedK0&NeGh76zESJdr}`_FlJX6UuvI5<{aOd1pFMD@F)!Vrb}HkWHu)qy(f@NxnFPv(tG2Z(465ai_Yb;pC6^#-E^(K5VpMDjmp?98s94>*u{of98rw!CVMWV7rIZ}Xe2Qp>G>RC>DycUau>CG%n`|^}wF=Z(Ze-4|p5FL_8!FK%tVT?>ixxwL$ovP#z*9!$vO3hm53)Z_1|f0cGTX3fHu8C|^5oGmcyH<sL>(L}ib?Y5^c2yf*v36m-K6%Z!K&<?n_Ag$DKOi#Q)RF@;}UausSCd^=$PzRbRBDfzY>AZ4GX-VYUEpj&(ePM@diB7g4J(W!3qLz#AY5dRT*^X$xwIPSB(Ph@5p)N$yzCVA>L5kt^A+=_~mXw2VpU-`u4U83m!<`=@%thd0xc7s_|+$HpNsGqsb?rvB;8PvU3TO39z>^P#tUmy*Zep)7W11BzhC-=)>dnUl>Y%$Z3Q(LD(fVSaFI=1A7T9h5otl0od+$_yr*%b>fo~NE50kONuB)L~;g}1FK&2r3A2%32?2b)+77@2VfUe>+t;_97K9BJ{+%9RMX%lOW>~M&sn~*$$Nu!FJXVU)oh!k1Qi?>=(WQN3oLc-GLJ`-7zFo{P86GKiABSH4Zm8W8sz}zNkg*TEb=y53?fbu>f>Mp)oLo3tAC=@h!6J?GC;6&{j5X`!q;bNN`@J5?Il@a-SRzl*Yvt5#NpTXDgkvdEj5G_v|F7jaYM$E5#X7fX477;6VQ=<%HW%^6mi4?8C!Vq+AV>C3aid?R-NZU{Be-|W<khp#i5?@pJV-_61OZ(AMdk_o!|k=orYw}`z56}^zqu7Pgxg=eZdHiTsZ5EQQd;>;M_6cIVIAb5&zrAO>cyE<YONj!O6()9%?w6L=-w4z0o4PQKkc^Saa+6iC*dnmsC}N4Mk%n)|)KmZp&0>8@%b3MpEW|$y&%ssDtHC58>56b7k>HIZtGQsk(Z}L|R;$>^hL=1>s+m)E9~Pj<}M(>t{(yVp~^<f+;-#w`w6Q3yfD<NN4XwfaKTJX8YO1N|(?{dJ>nq*;aIipg!v7*SZI1t;Q-|UcB@6j1TuQeCw%Cg4$cV7rrTvJFvrrZx$teut+H<_bfx=cQjBfL(U}WJv_5FjY6<Vg4m2vNf4$_sbQOR&kzaxB0yW&Z)gEk1tcasASz433dbRwVoIn!TOz6940%GUg&(6H3+B0)x(KcFkHrCn*Gy;5XUkJ9gD%yX>_7m<0*Sz%E*a80q9j)o2uQ$|f>D^@;yp?MEzz5dXns>KvQWy(?3hk;3JVIV$KJeo^ls0ROvhuJb|&2GiRI!)&T=E|7T=*Y)CFdS1wID6auqVv*>y;rBCIz%>bIFHHpJ3r`J!Kf_ZIV%gIW#%ob#rcZAFHq?w4a&Xhafs?tR8A)X6B7>pztjDpw{FbEjOZY)$1V6siYV94dr6h`(}OqqIsxS`}XYB&;EB)J3dKH7e|is=rL+TY=3cLa1=~cbQnt4;mcNqx^=hu6Rk*I6xepz1c)=8@OKZ7JVL1JTnUvCxsSV!l0B>;%WW8Q2Gt*)G<N^h!|W{Vd*<8mRbTqM;iXqRB7L>6GvjIxqQ8apgh(Vyz6Ke4I6}`neJto_!6KDW4i!Mr<bvVjSM4AuZ@%}_1VkLO<2Tpn)Lp<+V*$sbJY4!Z&9+X)`B2Bw;dW3xh*Fw|36o@-MIZFEPKf1>#CqWRJ8J~1ksn%T3+^Sr>a%MSE-dK^qoFlL7%-sl_$dLlf}dpB6U0`=f&M~;VKv=_A$$OZ<Sc<i-90ZA`SXMW*MmEJXjeBGW)~MCzMven^#ngLo7&n5%KuQR@&kErL;Q-(=4|QK&S@HrfG6Wd%V)@(vPQ;YeIuUbXP;YJ2Icct>a{Tb2Ehhzre3f;MFbR3hLy&dI=G#ik9cmLVSqN^LANoUwt8pM9FX2O!+Yk3x~=uU`mJJRx(5uSIQ)wP2nKL8VJqtA$6AI(_$B3NuisX%5h&;!mZ+AihWLE+eCdL@}K-O@iJ}Jhr%)DdmK$w@Kh5@l?WM(OO<-g8Fw7%N^Zy$TJ~W`jbj1d!nwA4|BoG)CA9?BHZ!|qJOWT<vHCwI-ox~rA-B(1_e8+I*{t-*l4FurkY<QUi?K%ya#SahKbt<t{JR5~SMCv3f$Q_viYctzVxErkBd2cwu6Wrf@A|ElWc4T@jgy2G-3jW5Ph~#&oS+wWq*|dy6-0&SYkM+6v~&No&c*?yxF8#nMJ!I|dgL>cns`H8hy@q{&9FtY&H)OyLVqtOfR&3SocPNNyd30T5adm#fOa(6jl6L_m2CKTQ~`NrW^H~hcG3Pgz{q(~ez#jTI#|Tbpb_wis+$D>?FLMD0XmPw7&9=9)B(T%1_J|wIPiCeKGCls-+(`LLdjcUDW#QHZut$*E~QK<r4;$4j5LOU4+DBB9EAaZ0eS(EgGAFOGaudv2O<jy4njHy5JwSFM2<o|gd9IZV%wik;-oj3+a+^>0E0@9{0(;V-=_N(`knV8s`HP{-KL(lp(YF8o#rD-9{G?D9TZbga+0M#`iiT#l+gRvcHM6R?0zd0Fja>)?Y7SfMs|t1h$Pcy=4op}vP^OTsY38BgtvugRt5WEV^DX*ge1ns7Dl)TEDp$_?W?$(zCIT}M(uyc?0lcbxU6kCT6wkh()O=8oNTZA)Aud?=eE;tOetW{>I_2EMNN0s=&I_zG3I}~xDh&i@8_=k`#u!2h*r3^2NiaFR~7m3GzlmI3I4nKaF6_tobU0mI8%gi785bIG&0i~5v75#G!`cShq(^V$`G*&l*%K(P5$-!d0RV;hK5a%R1Kk7t-;uE3=k7*>sw09HlLiPX_I+w!!)yTut~RxOr*-l<S;24q{Ku{NIKYrq_b&IGtdmYbIS8o7txf8v=9<V7??<8C8Y!s5=8+5eR(+{p||7n=@xYa68x8mEccOA2#7M8z4^15)J#s8P|=Hlp;X1BsIa;;eANhniY+MDaHaU&HV=8TjwcNxT&J${-$2xFtETL+1OgwzNqefU>*ubux7oU#k)0AFJc6I)*YjTnB~e5$^zS}<Y;UVJG88HnisiklR4T11W>~Cj#&OW~W0C6NWCXwx3!LS4xsBdWUB7;YZr7p1Uf+}5bvT*4c0B4#;>2O|{f{)BC7wV^za(C$4*?fmflqxyav^!y04zk-1&mL+420C<lqISng9z~avWIkvfvF5c8P;R-hY0oc#fk`hxdS4)@);b^>U*E6Uz27r3R0M9N{mKbG@oXlDZ)&-5R-;|G<ne|(@0$$h+PN^^Aw#@Hu0n<Zf*}v7cQ*BO)!q~ODR>|4Nrce=rg%$wrqqO3P>}d)Ak|->0pFBTWA3ni;?A+kQZa?7g7&n`wUHtV!9)Y^dPMG{-hgA_0gmTasW|xbxpl3mHD6STp;-Wft*N{Y7R#WmH{wYC@_-``R*Qkx#Y#>%58b4PG`$5<lctyhZQh3r$gbnW+=+}k_7dm3%zaaPOc^o*GoPu2S-`R3=}w>%i2Vdl|7g1=GuPsg0NfE|8CZim+MV8Hg3o*J3svtE>Ev$!UG7|%w;}mGqA042d!#mib`QRE*^$ao=e9{4$s1Pq74^Mgy~3(Cohy&SJ3m}q^{^QM=;yZ7n%B4%PT88c3NRI_WD#vR$(!&ok#mg=-#Tvr$oewh1th!e;S;I_HZNIJ=m<dC9L`!0iYPV2S6?8bnUXtC;BXjQcSI@%xBp%h+j&<)PR_@u=usGXt?<gqo7BajSIKo&fI#N`$<f=a~XTNHvB|y|CN|{QI&G*QlFGp7g_R%H?b&RRuR!$^e#k)O&v|#I_c2%zsQZ#`$_E?jC^pOhbYoWJ(7ZxdA*wD^IIZK2LYmP0%k&QM6>?ZFUya(Ed8)46_%8_$cCyLdwqW=yH8=zmqUwF_5~Rh4-Xs;i3Ns?%z$t{5k<rS6CjE<C=dnp6>=L9$c@`dKqX6?L7huxxXg$$1Y}rbWf+ta4*M*{JQ|Hs8(9#Mz-DhNQ3DUiN0o#$`1sy@A9*$}Myf~Dq>s;}t0R<AW;8*X&ioWR^SYN}#p!x?J4b>24q26ct8#n%x1HR}3t{7z30f<ZPd`>5T<l-Nl?b5!yutcy-5m0!FTs|soxuG$%)r6m$Y{FvqNnvM9NWK~OO~G1H>f+;p@!_5K8G-((vWJpV*5zh=Vo;gmiJXo>;@_Ny5X+$9L3_4^@#j(@AY_k^Q$YQt)$GPJfph?dt-frIWxnp7Fan7l~ROl13Hd7Sn(~cQiXIhG?aHNwmt1ws9K!lpsqTIqe``TN3X^M?D`(58aNFZpssMmwZ(7B1%U3w78ydn`c9*3szI`4Kt8mt{`ndNS)XhCoFS?cU8cL!dDV>lb-!fTBzw1R5S!LFy@?5{gRzbksV9(is3bM+bhbeO(@+2$6cUSM5{XD6NI?$s`c$Hd*U3)=lqelcLpTJXh%^Qn0}cofz-Ryf0K`_&%)zt68{iEY*(#J?9}qs5Zj$REBE}iqzZF2YPi(e<#~aun*liw}uDer&<O$*|x(X!pn?CEr)H(~gsV%5b`XJD+cyA6JqTr}PI>{vCrh_TmdihG}2zI}{1ry*~P{<DO&fiIN^EeVHap<=5w8<<=M8D>hKcaxItAC%^kRsBhroYd<yT(FvEL!hEebhxmwf<1{95FS)vnelIVGIOiHUTAbQ~^P$#RSeDv!x$8vfW}7$~1E;lTi)7ImTj)`{pDK?=Duy_aKkWp^*sATnUgXW}|}Tx>4G5Zf1~|4~}S#KF~YL(B~#V1o67gBDRB0ZF!{`7F*0zr_539DmZPp9^M(bUgXCApMPC7S80GsudE<jt*TAUM_LK(aUi+ge-Xs(?T49(Y(?PuWDS_nUy9(%o0wrF1e&C=kRUA*7MFW(cN3*uk9f>JkBt_QgOKa$aq|5S>HO&Ugqi5iLrOKet4@^+I3JIOs;~So5(z#>0n2sq@qv<-D3HUORLtza`VQ*&J}N3*+NHW_Y;xIKsa1kXrnZ%50w#d)0L(R|v36;}N2x$*%=*YP{$p>Co~skVFpo@EAG&_u#Q+SMcPMHd>OS&BJ2~-}vdEy_-U94uD^>mWwD5=ZS6bV|(qh431q)m9Brt6icAuMD!uskN{TDEJped`DHjYfzhUYbA=kqgBt=e=2$x4*+$w~>MBRsqIQvCZyR51d_HcqS5oUlnJV$Mg-go}V6-%9N+<2!KCk20GKlsOsbgNoGHEQZ3700de72bJzdkQVmpsiP@jWK!`mk4QmUM&q*altcIdAHuXte5jq#`_l<S1-moUtn}+OVdTLxy4S@s`j+{C`1OTfo}ruUJVRg3C1eIgI9VD)$olddJy9X|Njme<d(-M_v5;)$Nc(~3G3jHMty`Y;<Z)>|c|~5ndYK?Xx{-O7;WCf6Jf)h@o5js2XM1<iKv+yF_4g#ml@z9~LBGP!n<;4)Mcym+i`L%Ii^Cs90KP}$`W`XEk{1a=KA+Z{&A`R>37!>-z#aU@ZQMlB;JM3uHAX`Z2YYnll6J<WJHX5veGIbScP+mgEq`X0sa{6F1Wk~^tI&lg?q}*c3g0JjnzhPJrFcy(u&S2`4ZIC}2$T|mXDDFM%OQ-p>&<93rJBIoOi-rE#S9iZ2ke!ua12&6Lo{JE5!{G&=S!?}1qa~EQ#XVXiX4PnM!WjZ92oN#Kz~E`-~s724{*TIwp5008k?;oBV|^do{e4FnZ*nA0NU8MIIC7)6JTM4mnN7Ckco#7;A4=a@6_<n;_w*s6*;TNET#@vo2@Xm_O-jhV4E2h9>e>X#V~=B-=AXN%q)ZG?U*M60AO9_?(V|EWXHkHaaZO}Yl@GcVy)-rEcqi8RiM16AnkpQ{+3gy3aVI^fy_uf$h{@paP=z*gUife*aO#IaBy~>fNp8h8!cFvHe$Yb)I05I3*gZ5&AFVkLGlTp$VgMGyxn3%y5`{5fLhf#Bn*a-Uws~axK5D-Oslgw0You8gPMJm9<zSzn>M*ysCZ-jQ-R|#s_~0YwLCQfHjE3Lg-x<5m}?g41YS76p4L90y34A!HB18>X7x;W@$bR~&7x1_dJZypzIzdqIGi5Ha$1}?Klj%&+S+>v&BLMHa}IW;I!@E@*YkhdU`j5q*vg#8uJ1sMnqF@J0#LIsn^bS;0SIM&DlYAmgXJAPJP8NuJFgNKiV`r=oWT4~0U^;-Fd#aMoQ$3K9R(xN572}jrQ^v_Re$2$PrA}iZEgE1G<`4Y;(Tr~L-SpG&xj=*&4`Y7{piC$CfGwX_+8SCnM{J$c-nv3@LIGwBQ}vRn1$%Z$cW-3M{wVPsD1m&1YpERP;Xvexe&K(SEau$kv4Ma7?b3ccVJPvee9-ed#lpVRNH7WLMa9^DaH%o62^Vs=*c|~lFUs^#Z&`Qj#tXA+Cio%@=3+P!?;lzQPw*#NoGX7NvZ{>(b@$J`9ze5>p>5&GSpr4<rEeQ0rCoz2wNVG`<Zv5T!`i7rIM(vKzA#{fT5LhHj0-HnCEhW4&<42KiCeN-Goso#o$0Lu*m~Ue^!)*?m40f!vhI9#7_XG#n?`S^wd*jn!{;ei2ZO9f<Ho!Yanf>|23s>Z&n6FL1o!7=FU18x1z>dA~{>w7E188?_!-h1=hw~Ds1YSbS>);f*wygNk5`G$n{XKor09XECUIMMZ`i7ojGMa?OL7?O3Bi}uQ3R$L)f@z@XoLF5$#|{Fu>Q#4^-<IeH3X<H0<mADl{Gr-|v`hh-*hs(01OsL$rr$$@-!aj!Q$$XUSlwHG1L(3=$mAj)x321jB<2?olXdd6HeoMWe$p8uVTd_g@mwZ`Jg28^XtY)MKpylgUlZsGVh+Ch2&oN6~<kRNHq9pkIoyCCv8X5s<~geph7URe4L(Q}JS8bZz!A7L?3o66$BD|7!wNw=^8M$Nz)RD>c;{B9Mp(FZ392xrQZTNc$h1ib67~_a7t-^19Z87q1(5PU)Cl7vG)H@*cBGdc=2VEfz$kEY{%qw~jmYTM}Ak?NF36>hfzyHL|Vxp{#$>^<cL(t_KfKGpd2Y#&bM92viTBGF6hCb~)p<S)-{yyx6`%dHJ*LgEFEdTFojfMtZ~*2o*I~+z@)>#HRxexH=oIyecR4n!oj5+O3eOfFT{JKgot%%aIKdvyo=qSdcdt^)qrO!M>AubKp>JnG69VFOkXX)21d7V%{)uuq1Gn^oODnsMh(Xuwe2ySKi6_r$AkKL8so4fdJy8*Poa|g!MxaWyNFH*q8r|xNdK9n&YgcTecy1DMqOVGMM7ko~A7f?~rC8%OGZO26><BO|j(i`$s?nSlxydUd4$H>bRy0o%Yi<%yZp|deP?&!R6Tv8o+HYzh)zAHvLf4f-)U(v8jlyr#}D`;&aN+&F`ZLj|{wYXj%l?9D`bz;*JEiOEp7_|AhA2YwZ{lZ6n`ta?RjC--I8TzL&$|w+bqxL6uW2t1qMs0Y!@@9iE>QNtk#;;D|cn+sMn3qg{LF%rJoI4PD4Tj(BVto%o)JRGVjRilu`4VGR{_?A+GdrvP?Z<UIOQbygG~Cc8Wg5dkYmBxin8o-_(jY{3IB{LGhYF{F1uQN_NaE)=@}k!0A*u42{63Oh1b^>so7cVb1f*RK+fd|AeKP}F=!j&fB{67!=d&GFQgB$@k*%tTsofghTI@m0gc58>sV5q^2dmvIeTc-C1ys#Qh!i}u3bi~njO7#}R5pX3j~N7XtDGyY*Bj1==@l_N7_6%{Yg2<;h#Qnjd$*tdzVH~?-=fO0LyW$3O*n8FyT)twa(w?>G(@GTLrnLCm5QF;ZTcv4s%N5L>1>9y8kx=ZZ?pWz{6fpk9IyRpo8#5fi7xI(RRe?Vx55$)VU(1$tS*S9f3t?+tV<^lhnyuiMgWW&2mv1Jc&*e=cD2)L0tl&eWrZUmQv?4<<NmK4h=4D7DVR{B6LU5uuQCqc}o#%X{xiVL4~EkQB;I;V+^@W;qmodD>#Aj4v;Ub!9HLQN1^H86s)f*IR)*4<GeC*S2>KaPfQYuh+YetyzybO8g@w~os)Y~Ot#p#}eVF|Qlik^rODB|+<HdLuaYWST3j4+Mar$)Na1*(#D@Lwm2z|Jw~4iz>*zzL)PAIo3~6_(F~v9R7w<><@#Xf)`Ht0Qg?^6;UreyZO0DyZ}kQ9c)~5JBS%R^rp_cfK<25z+XgIlPgu-7j<Sz4o{3;YFTK4upF6ZF2-nsEIcA+8g{R9eG<A1NxP!m22B3@_o4}Wvd2Nd!IFwRw8(}p`?8qYlQ~keW)&pcF}K5W#VofElS0d)_s608+@ulFDrRa7#P)sh#&_b4&*!B@9aj<o5MTH640t^b$x;JSIQMqHQ{9|Ay`(EYR6L6p=lgCk|0Kr27KctBt`$bj4nwrm051UFax+;V&>oc~1}`DN;I4z}U*<L$jCkQO+3lO16Kv$xw6WYDyR>NUA3ZYFnDu8t(H}vfZh#E|Ab_UKvkIW-f^``pU@SBbV*`xzfrS;#{g5^tD;6n<Vfs{v7l@|VyJU=4`au9^B2LQ;QlFIm@e{1ytz8~nBH>KS%SpiJLkczip%}egJnJ*L)#}UYMlyN2ewG3P!tCIAJD9cqA}urgi%0t{A1zc=u(LgO(7#R*N`d%uk5Wn`)n#JV19@Bqs5u*&D%QB(LyRd|v}{x|KpedC6lu1(t|Z{)$(;x_Mrapv^F1Yw7V8z5dTpvI<xY;1%Y+0im4=rf5+G7Dr8G<H{k{k%&jBOwNd~$&r!BbU!QG={ZHvSs0tmUfKW`JnFbOpF1^{kJ6NwkFbfUDB1)0*dba!gm&vw88hbsMsRzz>p*(5XOxE*PQA!^>*HR&V6ICds^{mnC)VwFgTjdMFjK?SiUerYsYJNzsGj63CoH9UHo8LUADQr@nOo><Uh@IfAGB}yca0xoPg3-{+;I~tt8a2|^Cu_7yZwfI<-AM_G#E~TR>B)NWNfR-OQ5aWn_mboOZG*RT_Ka_W_#P?Jn9^vb*xBe<giSy6R=-&{1s{1BQFnc5b#(;b;G$;nfDycBDd~`GjktqXSqjt-W9xs{9gdF1hKNT_DB7q+1L%)@()U{rs)e{X82*XtzoyyCd7G090)FA109LdFMsy4~gF*<V@4E0-osm9aiD?W)*wmEqV6IH%Xk{OTGof+`j-O5B24P?-3<n+w2Vcb>QPHEG>q1X%hV{jxO$Z`=LqVqNt*QT!|nWSh!3fsP}X+ezqp7()PeCb=o%=4r|HZYmKde$=Ut>S|AaA;fS-Xp$tAX~i;QZoLv5XCpcI-gF-g@x(v5-a>KvJPd!<Qj=?lp&pfxk;>v_J!vn<r7W<uaLkJs%x7t`<m1R*Bg~r2}xt-PtNDErL32L9D%o0%`T!)wT)RV*g*S9Sq1n{(5wmVq&Sj+!JC}ib<a05tm+b9y6xcNVe0R>hZCN-D1!>+ct2l_P&m#eM+imnI!uX$>bMzN^sk}f2`Eoqcl=8Mv1Je)Xe~iVm?BaqW?=som$PzVE1pNt<s_-QlAj4m{(mu7>Cp#G3fL>#R6+nn5053ViJ=`gk{Cl7!1|%JPyn!ia>un<-CAJei3{%Rer<tcO%t-T@I`tUq~J#o73rO)^1vTi{#`}G_@9RvmGrlen?e>BXtnk4q4|Q+I|eiua0Q}iEjcL9`z<>g1Dip-o~ao@27vssm8FFXkvMkZ9$Q;eqRmT5PVFw)(JhF*kvzA3svHANt8Wnb!7a8EjZ8_BGIrM=5|!ag56BeHpq(5JI9LZ$7-<Z4QGZ#W8P=jLZ?`Q!pAl;wXlt&OmBWbC95C6GjDt0fwnBOGtmH0}DdT#^v*YdPIfnSnhxFA)Pw!DR^94@P74?f39_OTeIuSymBHCOq2mu+|eeF)mwV<?vUwtF2cCZM_stzZt`+&+7%!|Ib&_pBC4paMPjq(2s7rTiov!SGR-g?@_{Anq|K`Iv%kI4QEnC%MS08%ncisB#W=?H}hR+#!CrF2`$2*wSXy8!9&&b!QJZG&Y`?Ov(pXvOYkUec3jQ|deeO5;p_`VlF8`Qs4*Zbw0LFmM3Lb}53O`0Jc*{;1l~7nfw$a!@L>g({&Q0c|yT6;Wg5e*B@9a-LmaE2`5COCicEh$){-86YPNi@0^IY2FFu_$A%&KO4L7zPDZ~L!@NjT5Pt$UXUHb+i-$mcUyP+<k&qVXDgBV{=b=*<@-cMI|z{^LAk)34%7p|0QoHKL;_PgJZh8{C&8F9MkaLDI*C_7!tsr`{21M${l3Z01Nb8-ZF*fRS34=W<Do^k3mw)QooU6I*!}<7f_`Whs(r_`$vS*Wk+5p-UTX$M9ffV^E|muDI`!;13{nbP_o~N>3f62bOatSkTmxkY4uP}$9P9~nFts)}=}OY~I+|dG)ITJx87X8f85dDTovf12FY=x1gwBp4wOdfk!Y8BGj}wk_ZESXrZfiE&K6Z`z1q7e{_Xtj+m)_dxr3uDduYU%sUmwYZZmxid!fE+`KU%|l&9e<#Cye?uG!Ac&-n^dKtLqdQahUiqH4x=<^A5!u46ixYh)5uBa~wV3bohZv$xws`p(~RLNBsVD2$4r^&sAg)E}>GI0ArV5NYo%W;U#el*Y_A51~$YzAL^7JWgD%TgXsqOV|qxT6%H8+NUD#zIJ2X+#{bfaDftO5#o$aVxL6tE^rt@zZ^A)uusu?HKW3$ZLBP7V2T9~T?mrk5p;Iu(76I+xTE5!sEmNh$ECpd-d$xaukF~C=hoMzNCs{buz+u^&mum-G#w4E6u#4>LEpC<1hUS`lXg6&HH9lsG)NI@D5B1@uG56|=SjlWoEbW0*W}L#XmxfL^vF9VRnE#Kz4uV`5*lH=EW_K}^q@`B2W7D$2szXEiklnugjL0?QKt8$etyyL(0=TOyz7%h<4YB5vx$gd4;5&&gpMM=}!hazwn{e|ie0j*se`o;GEJ2L@pU8m#ND=G7*6=VOTi^ya>fn<z4k4fgL$#fOPei?G48XQ<53+Fa4q12$7fK&G-i(G^T^Nmh4v!YicDlIJbRCH(=ZQG-h>9kn9Cv}70PLvpPi+!UA++$;+T1Vw7BE*7vQpds@4>uCR*ansU@mNM;aep0qkzfNXIIDmv>~}?coWpGA-qH|yFJ)A<`RzwDQMN43CWJb$gxsp+*dxM&`ThO#5RJ#)9n4xY<}8RH<+K8jOURcQwDfr&yL0(BCXjWs*8i?A1p#fpEnpN7YwiOM#dmlm4@k-*is{O=8m?YRYmY3bPsid*(F{`*E0igg^GR%Boc|OkSi^s$Wy`Fcbb)O#JYv<bP%^~DRROHv;WXMr$)H!^YViwPo4D3j4Kze#C%N;FHJo3$-#ou7NV~UCk_bu#uhMxN6JZ0_tz`@lxEM3?SWbRM_ZpB6IctBUox}BVTmX&y>gtr^=oCjS_2{((w7kQwLGBNhhrdP`34r4_->4gFI)tG`wsqKdDk>O%w@(EjhT(R#Af-2*Sx$zPt>{ezQGr!Vp9wjdB{2~8zm-AuE>I>^_ezq6vF}Un?p9U>@1Do87p}1sS~L80;!!!Eyq`e!U+u2X1=aUL(xoW3s0FW0If$Zt>E|UO7w|r{qTA({E~d0d`>jmQ!Y5|8I7>I!zy_cWL*sUzi>rnX&VPXGaqQoz&T;R`;6WW1wgyo#{(JwAVydgw;No?(;6qmAD%m+&3!?2rNoFwCYvI6U^eol&(nXNVSQoj8yMFr3B8#hRyWiF0iC&eM+Eq?#6;`^C`NML=K-0?84W>qN9)h;BV}Fmqv0G5$*=GPPo8LWOM`Lk1Fa`h5fwktehB{#=Y$RC|1;R86bB-2z}VW|AJ4Goz=mjw-wNbLZ!CL<cr9O00}NH?iXa(dWvW7v@4WDBK8DE!Ap(o09yY+r&V1H$|50ufMh-T6je7=F1U@w9Pc}FejnOg0K`+~R87rm_W-@`Ae>%8N(zW=<z)W~E9=4Xqj4bB8gqV*A4Utp1D^+Ss%w)Wwo>FCA`*)P73C=@^h3E+FpEbF=;$cmmWsstGB}Aq>=2Mu?L-Vy5>!f7!%el7e>@Vk<dD4VJ?Q3n0zz>nI_2NURFrkJ1)+gW6uYJE_5m~?0DK2?3k1t#!$efv(RQuA3DvALA&SohAG{^5&B<4FTj3NjtSQOPIM_bX3^=St<@ewDvxjxl1;LRykt%s#1YZ1|3Xb}7ux=ty3R(D%0X1x`#Ouw5KlWND@RuGn0)7?fgGUA67t?1nsO@h6_IkN+$EbNham`D=6{hVMK&fH)9!I&BXN%~>rH>>T`+=%ZHs1pS=$ARcMJc}Wd9Hi;KbuGpC|8m#Eu7+j3hFFATSCK{f@ygjspY4ajTqix_V@q1R!DWu#izNr==}xD3z`t3%KA6@fTxfYGC8Urh=`4^La-*Y{QH&{1jOrAq)p1$_F8ps-bs`O&;NQwBOQB1x@!QUWj78vSNed=k?;e;J_yyr-+rKi04uRw~d)lYLsP$dOQ98o##qW6*4({*hJVU}nJk9?A592qJzvOj8M?ckY<xuz&HQQ$Qr_9?EhR;!@g<KfG#$_qTu0cEd1l>FP;x5nFG~;WWd3M_8k}~^Bqt|{9U$P{2*;Qc+J(R-5R+#taq^VZL9|Z{n1*G{d+xWwWtnnd6>(q442KW>7kl?s$I|XYkvzquAZ7>WFtZmU&$S~J;F!H=o8hwTZ4n4fTJxV+3-`kBow%_$q^hCz-<W|*mlfK&HJh&f>Z65Za+UYuN@}?EK5k%wYqFsk?uj$oM`L33i#}excR6_JLvag*7jHI{mmX93Nf0@CtW67~-L>KzI$I#O{BIImOeeQ-Zmu-3k>4j#r#-gKaI~0e7CE+@N-hsid^kQDF&i!DPfO(sOy_{VJO#IY6+P0PAlkMICY>8LfmjdUvag;{Gy>p_t>?)6s_xQ#$vU+*V$U)KwI>J45<9o_?ue~1GgQlTi!p*joL-%6H;iy!)ZA&$gMbiOtgFByOS)b=TeOGa*9&1I7yQ^a-e0$#4*_d>z1$2pLK2haM%ObS*tnn<TW;CRrh5Jp7I`<J-Q|QLxk{@dr+BBgvO<?t+>q`cb4h1l$aVxf|Z_^AxRGE`M{fP6?^3g_!Nybl`b|~~yTMQ2<hIr|<-4v=5&PC-58iXz8&SV<Es+>TtKu85++^2CVr3HBn0`}wjBCgUoMsz?<TJl*!DIjVw)?k(8Jmu8NU?P<bqh9QL!Q(0lIAdSry@AQT`R+eu@R&b=Zls2z-i5eC?dKG-M2{SP<<(~izk~u16`~302^6hm;pQCWt-ZUcv>I+%j=r_1IBPtd9-ecY@md*4YsWavv4MC!uRxr_O%M1DSWoXRzyh|y2WLUKz00o-+Ma!-U<RcwD4U4irCY_4ft)-8&1=l~%p{`@b@FZRX!Zh2G~|^ah2P%P&exH{9W`7u;?<RwL8QK=VX@O$1R0R=oD@bLrx`2b;e_B?*-5fn9dpgTXPs?ldo=<818L`PxY0eh*8Al{7*oYKz|VYh3#z5Nd_P>^Uh9!Keo-_m&!45E)wWhbHVHtYOM|d)N~;YNX*Slr3!P|pg+`Yk3eV!N#3Xmw0rJYNgh?BiJ40z-6NI`-C!j@Fm0&UAVO>m&g9jPK!*&K&Yt&?W7<H6VMx_7&OqTjXyM^c4Zcl35Tvpl!1EuPjp!a$w@Cf*vt-CDK!4pS=Vt~QLCXqI>K`43F|9q9&Xt@P`?#776W~kud*1M!0JWmH6_GIkhH(}BUVz*U<OMaqUV^`nv10{G0uV&_Dk+u0}ag^@2|2fRNlV;L8u)-lIYZiZ}2lf57)g)nc+ysT*R}(_lUOXJIJtFo^h9Vh=v=`AdhTNf+V+!HOsSg-j66xlXFRi314HOJ54`L~YVroiE14IKPfVW^!1WzRu^90+_ADhed233KWy%zmhp&|?0(J3iqjtI>)1_{;}Yk3cLe`fVoK|OTEa0}(e`@MfKfvw4iB;gSW8}g7uA8U~>At|$+6e-XNA3vlu8l=`fD^E9%BNZgLD2@tr#AZ^0e)jEZxw!{Zweh(>;@<UdBU`ugY8(P!U;B4y8Yk}0rZEtc$ruz<3J-4o2?L^Duop~-KD!@UNpLAt=3p%yio?dW?A5hX?^M373?l0*c5FAPh(O=i5y(50qB(R`712VE7O?S^d4*?vG9ty*@~N#F+`zYaDHJ&e<!)f=Q-|)Q7Y_?bMm>n((W9;^1-FJQy>U&F_511cEl1^}^7}SnYE)c{G{R6|%ZTZoG9aX#Ks{V&V!Me!^HC1G$;+uFm6L}>tCn5WrY3<nC2dsy02?JvjTN1aMEeP9!Bio!m7x`bNVf=TwtW$eX_b5gU6`bb8JHJShBCOAtYbomU5v%uOQM?~Drc>c1RW0(Dx^iWQaMJ_@yLZ7umQ%x9w(1M)*9_CbDY@yUk)19fvDPNc8$4kXP1roTb;FGm*qTNM_6=PXLpv1=o&i5$?{Rir2q4Bn}&e7L}MkOvdv#^45;;r9_cYTN=yOiuDn<?FTGwY*@k+?QL(P()lEhhh=mpPA;Zz<>l5r6%|3x=f|p~ZF8QSzYEo%(uKd?cc%T>inlTY0u9L1ZnWZZ|hE!wtZH9@*uU^WW!CzmWJb+;HpmM!Ck;p^2-fYv<O*v;OV<3iI*@p>zD9D9+S<xm`z&TkNJM+?F?PHK<0dHO+5wu_r*6ktU=JnX!TPT)E(23}?_n^=bC<K_|O&)pG1x0y>w!FQkv9EQFMLcxr%7g6WsPRTZ7H-_HHQdTFs7deyD-v}xVfatF5#NrEroMOFz6poikuG!pCnaUyE)<fcT}Y#mDpOHV|9<-i#&U}k&FS1Vy$_wBg1}aO;qkO{kd?Unph<DtGSg=#+H8=J9O`k8QYe)xV>E%HSRsB~gV_OW`#ZIA8n@AFpxip93uer20Zf?Y4ax1yr(=^RhEk5#q|xnd+_pIo&&|^i>Kvq0hu#ZHyF9hmph_R9ZYZh1q<6{@{EJYi*|}pR%cRM=mM6X^?w%lylt2t(u@A_x7x|oBmu%Ger9kzNh-4AkPr-Ph6}BV`AtSdB@UDuV#jI}Y4LSz^9iTJuiErsIs;^bJ!lITlO_-v^6{eu4naeb!F?acx9d<(DDF9Rki<hz}S_mH8*2iT1=Le8qPNeo-qF>5xoR|LmrIQpLudMPTkr8eP=%Nknmb*=P>d^E7oV4+&O*Mm~f)mJL(^RCV951Rd9{TPCH54yc7hzLKY9G-S`drRU0y1Mvo!+K^D+d{rOC}M5Cs6W@MYAn8l`ZH5b`jeE)o`V+#X=8;^bn<XKCy8p`pYc0$2BZ)apycip@5QUnh047+2`Pw5>EjE`J&5#17s9<buiq27gl-?L!!t^ZUC!%6s{jH>(mr($A^4ahCvUJrzVX1BcNUyHZqp=6JL@o743(!)ST_Ss~-r8fi;-_@o{+@|99DGz}9M7ch@VTO(wN##7%UHH3TW91-&xOZ${!a7H4H-tPkb4@xl!I-P8ti-VltLxJrXVv_fM4czq$0z%|wgMB!AW_zcr_4k>zl+saL-DMWB)rD*n8NGM&$b2X$#AD~&M3-=7wWQKX2A^>h8mGGd0fPprLAB5kXg_jCrXnh`+iQM0BG0TJIwc0dvlWGGX&On=D>$J^c9-$~s-;|}aSviopgH3vna`f3oK-Pz}`p0H{0+7bvQrBsHbi-Kc;!Q%PEbtJd8Q)BFWHd?rqa)NT@=~5SLCbKO8al@QsZA7szJP?I4dBHujKiEdyw;@veqyI>=luB6W!RKsYbFXR<%D9?S|Eg)4r>5AwXIF&oFlO(i1cHd;zpwgDEiiXD+6BhFUggrqpdZyb+XPOj=dJzY*AHOj-uKL44~P&0DRG)*fYH<5Up=@7nN})XG`h#x)cXYQJssTS@}6mA4+3=sWL*N-kse6&P60PLOZ&?#v7Q`6v5j&qU6UEST<<eoamNmBPu_aH&R2o%9s=86epJ^J*&H5N)W}YHfD~q^!^J6YFpB$X|?R)elMY%zmOThF!x_Sq5%A4tD*;EaZ^%@90v)dvY91^hA*kH>IP-9ntDTpLIirSHxO!6ZZejP&c95`{_?%i>fW07epY()-w>lse#TMynQrnyP0-PP+qF4~1JH_xldk$|>~ovt0=jU9tm9$@$z1CrOz^tM#jS;Wa4kuAA3C88elj3jyS$)>#T8oAN?G8yX7gd^fwC)a$26Q^;;$0{vk&F+H`VP_ZfKyQokRp-js@^B>|ExznXm+G7m!TGWMJ=l3_YB>+XAi?^cC7?91`xH`O2$_K~OcxVzPV$N0Toe7s7JTq9SN-M}82D)^N(vwE5RkDKzzx)3N}T7A$Vn^JOsR(i_<&Loj#5^=v#}6A$c?{wO~oW~E37fevn{4}H4$`)ukjO(oe}3~{^KieHLaav!c-;cYF$Xp*<?cZN^Zbf>H<>qbRv0Jv&xB=#T8^>M$06Hf}ySD^I4sY!M$Jv$ND7+ZU|$n8A?SEow4b23|aVML!n;ol=v^<X`@q>N_k9pGaVwB;kfmVO+|*2l>A4`s@H@uJHO&7ZYc4>ToyB^>yxO#$uH%9s*w7uHP5%A^E`y|<l9OH@*f(3$jqJ9BA=XG=nYy0Ns0;0pQniO|8JEnNcn^6q}3xjuc7Xhra;A0UE_!s>j+E<cK(?3{ZGQhP5?%aE0{<pp>Z0p=iJ#(RF8U`s>kfRNKyhFn5uSrHit=7(!;5r4Jc4YGlu%u;2SXGT&_`ru!AVHm>8fQ>%MKh=bDv<?{pi;9xajNJ0=(0D@6)CS>{U%DM!XWxGsxb=l5=ZI+}xCLh#BiW@PUd2<7Y49vKkmJW8mdKibExEl2$!3f;4cicIUFNW|(;F%AcS0C1TjVZAm6vOR5L&B}NL?t5-FVTyECflI4f@tk4W#!?lhEK}9z^?`N_;V1&{5=VAqKS{xe!46RhRF-JwJ{%NW91!?u#Xum;Bo1DsDaP@0R02miM066s_Sw2jvvLR|x84n+@t<(U?0iS@AMm$IB)tSNEthMHlm$zK}iukW@v*zw|h4=EHJfiBw>YaNjQ7f$(!c_X(g5;u4WDboRUd^S;SW!x51(v-rCeuACGkAZQ?mr}a51K8IvQ8syHkr|VW44;3SLe&@0SmySkfh=RA!T&6|I3?SBbr5z|GrvJBGR-7~CUc~Xfcetx-5u1lpV;2N#p!oM+v%uyLzj~@;SSL5imKw6vk!5<rFA8169{Z7GU6T;GIa_-@=Yt%pP&t|cAJMzQmOvS`1jQb|BaR5$((^m6Btd#Wd&Z^xTcTNeajL!y+j6?pIkcr=4c-}tEARgjBAB?}H%47Rz<oZf&FFSLe~pL%?f45|5%jqbi)fWXDIa01Ue0B4sm^o7Q@TlbGdO#lqwtn9I<nvQd7eO>9}l@mJznRw64<6qi9-F>P@jD&+jzN}sEv>9-J9^XJpN4IM)bWj3!-otnnr@(s|nBM#b@aHBBZdvXABmWQ4&<>_o7lP^KkGY>{-<@iB9Jb4I-K*sAG9<A``JeAXLi$a6f#|j{vEadCuwK$Z$8QLeWPK6pa63Wo*nd0W*lD#L~>3LOa7$k&_2SD-TeZQwp~atKJ+3>P`7X&zyMh<bseLh#v_y!V0k<Jva}dLZ_*JwqxhZys&il#XFYOd_t4F$L`LgCI$J-ZZ_33#kl4a+&&>rZyleF>Bj*~s##z6m^h!J`E0R*^%Ui-4TuivpzuOR6LMZ4)jD*d&aJZcj#12kCAFHmahLSGZ6>u&%Bq<UJ^J={LHlZEUGR9oIdsIx0UDtQ8#NG<k`4fw1r!w07XSbjEFiy@h?vm>zW@LLNhAMmhY&(OgLr#yDWy#AxXDC|WfuT|QUI%!0jmL-0SlMzBN>StA4U6EDzD}mX);QO?{g+wh$*Y8THBvK$gRpWbWNogHT1MU<67X|d|rSW8rSq{=47=z=aB72ZC)sKp)#oLx)Ab4t*l<weRJ=RUkUmhZFSa&2D0WT^?LES*XzLsc^`i}x23v_5rS|o8Bk_hv>#7ETRRCTA<fzQdLd04TnY*Rk;|6<()pRDqj$^RQ{f|4gaRQew{97=sI7M9$?bd8zSm@T$F!|H#v{_X*v3~^GDjIqnU*hHEDzn-Qk>>9K@d{r<tI9IQfuT+=Z@twT)ww0pZ#`Er>Ys{E{2()K$IZYMKOExrn#uhhkkrxb$md_lR(|`T-e4(gbfRmDu@!K;o|i6Pw5y!?knZ=TC%hhw^MVQlpP@{K}Y%|DH$*Ow3)nKqrV8cMt7ACeYH2fC)<_TCcQ5txyV5-10mdQP2$OzjtP5~<i3}sV~5U8A|NX&1oOX-VVV{&vSM^>>00Kf;}H-OUNUo%<p^Yb%JW1CG$<Oa!J(nta{S?;^!lLMQZ23-2!q%V)RAj%ni{8rtg4ef&&$gk6WZO}r+>6qpoX4KudzDICn#bmO6{fzPWp5ea<Sjt)S}WdU*m&NYv?`8gPwM~l=w^Gdq_YQ$I(HML>ooH*sx*41|`A+gbA^DK!D%@!ASzllgC05j!M%s7#t4>l;r{8!-LfovI54zU>=1LV1iLiNq`KH2?LTrKwHd%Q5cvE7)4TnK?ew<1A57h-!9v?H6IRXV<UnzcQ#cjl?5+1C*IiEu=8wVYv*$zBj1^D!R`iwlg$9fH5i@|6^y6?fe)orr{vD3KA-bxe{lLU)!gX*G(Jj|AX7a(rDw>RkDq_mggh1!@>pss%~i78J7PhT=BuUm=PL^0WxW=*G=uz&X8du-R^-_j@sM#FWj3j4x=T>LrR~nQ{nohav1IAk{p<81s3!<|{J!58S!0{-lvhTInYSXBB#3LR#jJEGt3F48*GU$a3&etA=ju6^3|)VK2gJfOJxhR1$NHGr0-Z5_zNw{_Ox5=fnWX60M3dhlXR$m}iXa5@@vc>ma+jf9G*32yj%`bA0nHt!dFF$rJ;<oI%$2Ko(qlD`l@FSe6V<-^q*B{VN+Rbn(8h?v32Byho+!4p-?zQptod+rvokuqd+u$w<HntC(@B-V;S6b=G)prrJ&-NQVzzG{kj#_DgaSxA84)8WQn$@~;nJQt$KBp4WBvJ_bB>=bVK=+Cb)ak3S1oz^nDw@NbE^vHg**1T88Zl3DuD|i96P1Sx0a3xg+EJMrsuMKbJyuFz0<p?XV;EtMQXX6Q*Z7;?{D@)_F8dXJ=J$Um>&_+`GTui+Ah^fFMFwtB{NeuJ!MU1x~2FHJzaPGSfuV<8DwyoK2Eq!b7|%2;D93?Oi5GhmTjEqyR%<R)R5I78Mqu072bfD_r^eOcR4iM$1(5Q-p7<GyO^wd4Py0K7f^4VHQJ1zr0Pbs^E#3&FQCqTT$QOe=<n_B^glP-lgEEq$z-cNihJoCJ$Fzan0-KVQJGxYq{%OcqzPw#h!*7`89~A6d=SF~QxU;X%H*$U9oMFHG#3k%J5O7e)%3|<x8E}O*yV#^$C)e^G#D7qQ$kHpE8_rP#K`k3l@YR9piohH3QTAS1SnBau_DD|fW*TEm3bn>5s?uU@;quJ1A&IhJQvD@XTlP}P%MNb!{PZT=+MxBTGNMPfdd5xKsYv}1_sXb8>a_7PHh-Tk|o**-^RDAW$)zrd!ytYe1=n2!X?YzYRmNhJJ+?shOMQJ4!ZkhJFDwI<!g5`jl0ig>ttKFSv7jR+f1gwnfv`KU#{0n=lt02t`s%M*>tZ~+nmeKPf=^i+<R^5WW-B3^y{V?hvbF9PDF}Q84+e>+U;~$9Uexq;R8T~4x0a?aI28Wka#jY50tIhS<05VwSG=S!ahAl1!FB}SqmX#PRgkjyf#gj>i#BcSf!b5JC|k)KE{vVyys+iD{a)w+3m>4=Bt}^Rx(=*V<LjXC0ZTqxvY#<c3fJwWs+RPEJ>0^De7DPY*}b`H?{NzWp-*CdlT7EH#w8H;+nc<*&jpwH@UXWb(NAb@=~$&XY82f9mnqvClns%5l4tpwpu=@Ju6AAvhVjOK?#a9>M2sn>O3J~r+GMc+5@NIrg;RDwWy?4D>^Fzy#OO&02B_5j>OS;G#XJwsnhzjp~zB*5yi;DrGP+)Xeg9HA%u_tjvzoHG$n0F04@Kwqy$Yb@*~9r^M8+%T891nPh!Bd0d>J)0&@?nLg4W=Satd2dcm*A{^|TfPJ^x(ivqIFU2!pR8`j#90ga78<Cr?(wm%)-F#W+nj)YYDAxOw^lxjg+DNj|9BXYzMZa}iR(bK1k3!+WGZx2`2A$@6oX6Qw+@fLPh;s#>H$=OPmB26Zi9ZsZ%{quWy>vdM;hkd_0<(0^HI~EXO+z-Rrt;KSJXFqt{3Bi=V@&@?-5Exyp;Jz;ieNK-eo)63^l?OZ7kz@#(6Hvy?+=L%n<a>Dca=U@Dt2HI+$;k6Xa0SU|(14tnq!}<wV;j;9ObmP-2HRL*(KtaXiw&43<ufya2M2gFU0Xio8%@{rKz?gjl(v*$go${P*)Fyb=9$7BbR}XdV&E{;7$=U49aoo9(+S+rs{VKrqMD_;>Ha@b<v#4TbWkR}&S)wXuS$(SN_hh$L+cn`-Px@q{#!cj-;?~lR!u1yx7r+|lgsa+3oEu}n2@}N{&r_&wJGT4$e@%@ujvXH8ePksj;3JK(%aDD#N*>EY*NJQhkS5#FgWjvG+M_lgGI1@p#)zj7VB~b3VadtOySgm3=MQ}hB|&Zz0*A)PDUAZmBA+h3G~1;mmJwF3@at*S}shn8Fri!{f5lDi#Nc$p6j75tXNrev)3DoU_CQ%tX1&&Bg!FOP5ExqghYxdISa?ZBr_%9UA+ST=mGePz;ew(v%t0Y`yoC&`J=(@kMkyAb;pU^?%s-nkxuRuRZNXZ1Y(9RQ}qUZ^<?RaZ$ZInWKt61GIYBKL>X8fziPKsp<5C4wigkWV9kVj(SNN1fL8rx*~352<-SsF@ov+&TsQiIBn(R(W3MD>0Zkr%!g4&`MqE+u<NKz=pcFV;mTQ`EEG-{X!~m5K#uf(c0>U|{W8Gn?K?BU1ZSsa{`n-w=SY&uA$dm{eux2{QT4+$wt}-r^_uk@-bIccRoqa3j?@C*B-TIB2NUr=B_Yx2Qktyo;Pis&MY86`^+s&TjU)}*|G1bm)TY6Z?Z?k>c>+HTb@<+#=d~tfb2DAk|g7Y|-a}Yb-)p&`oRFqI|n2o;L{^LcbKzu#)yDe4(4p%&JWshPLRbSX8GxGYw7g6uxgg!nQO|MMU&xh{)l)2YP1p?&_PptIX<?am~!g3$$9ubbz?qNXPlc!`LAyN9!SBHWC;V^%QL4QNNKv;;2BAs-RtR-Vn9jPehPJbwQ!eKsqc<uSkgwPVf)e0>%Zw$sBn&gWESaNBEIE(-p5dZFeDBBzAFkCpD5vfiwf5qK~VcA)Rh4K6A^nb|>%UMk*UgdwpXPdl-%NMY#9dmqCE*87cAYR)3$WfP&XmiG5`HYvabLp6uw5;)UFn5#l<=IqYPifms7k>+n{+{f&vBBZZ92Gyjj;Sz-d^;+YVo4$nlcpcGb|gqjI;H@^HLMaZO>A^l9yD>u!wWa1YpB1>Of@Bc7=aM-K<eXApn~L!J9pcJMjNCSwwLgc9x)7$T;#ZCyqP}-%({5$U=^L>J^RV++A%8ynld|;KqFZAqgH_v8vmabXguGQXuMyMPjHVR@Y?Gs)toPEtv<6&@6jgRB_zK;;+2dWq5gb3vOEDkb2y5jyZqyW`|~K&y5IF)VH~jlo-OE9)A_J>2?{M{B8<qE7d{2f4;HUpb3>r7H;aHfT4M{`2!OZNy)4|O!l?r-XNVN4>s<o93OKqCLd{VhI0}`Y3X*d2BRC{G`9m*oAKo5}c71kOV=XdiS%k+|h&tM<Wt#q$rW3{qqx{EOk$~vx_$dGES{lP+fJiOMPgOl2-=atbit<OxU}U{gerx&$Ek^dTdDFE9PJH$b+`M~ef>>SiObM$c3&$)ewNaY2mq3TEuZn&~EJ~RrXnuZk4MK&@h7OIRoa(t0AwTG=6+Z~j-%@aiPt++8;9cq?YDe%|_+p-2WylSZ`Pk|PP2_ep(B!B^JM6P`eZEC_084%%gR+5+tb+;QQe<{wXNIx;bVQM#Gm&H{Sj;I?<H+h@InNw-M=H+5)>y2Lc#rVk3e+tQKKl2BLJ55Xz<KOT<+>&L%?+e-j}RPPy`p~ti{CKNg}^`~UXWX(Mum{mA)%fNNALNuh;1lZZui#-yt|9oHq0}-;g@g7pV-~76UgrRxxf&3zAJ2>kuaFC{NgKDeudeWnG^ipoZ_CC>K=$70BA&z8XI43LCJo)szFgn8U}<GN|G1j0BIjhYFj@<|7dm8h1SGV*4U&y9+v7Rjb!8UG`${zhb8A;5b;X{IdLWEdm@tP-}50@0T;YCrdr=6BE#eW$v>b@LNGtKJ<+6<_}nsXI%ht_$q7}-aUEGNo2e+fc=OZo3|Zk??nvV;C|vi*SWX~J+VAoOb0Mh{Am4`kfCf5R2=|j(At*q8K|vamd`8l3D#<u^@&}}__qh26wGHr|e{F^@0B1d^;)q7nF*H^K4C<Yo==Ds8D^rpAISc*zytGWwAk>fSK0ahMqc$blQfSZte!>?AeDt|FvawaJzNnW5t<isbps%yxTDXCQL}6Im0h4LZ|C((ZyUf#%=qUtW4tlkNnrMQ3M+cxm{2NCd#1C~9xcuT75K7{(bi&>MrqKxSj(<_U$(595BeH`FJuWLXjalK!Ki##mBw#oYVMR;aBfx15{$#0=|8NCR8nJvKOkqisZy!|GW!Qf^bc+Mq0#6k1GI@f5p5N165R56%8SW>1BHW?ucEQFLRdQ7xyl=_^X@-G}T@n(UJ6vkwQc!mvi=ed*Ck+;Pe%GdmXG|#-87n=)Nlx(>mL}E<=Fx|p8FK6#jG(RYc?-}Xa2G=RAd$oMt8Kjz&col2YKlN?dO{07wFxwZR(R;qoCIYvJ_pfML_bz{)CLdBAW#}8ukZ`@PdWO#g^StX>|u`YaBZJVyD!P-#X(px5XtHg;2yfbAfzgyK@&`-?lAD&^k{*i`D%Hm=|>x`+f}zwPj$XcB=1i!97Rw0S1z7==K!!i6acNxP20eo)!<j63On{m@FKzl@mlh<Tn)b3UZ6MCg!#ek6mTmt!mvsosI5zKH}}^DIbuMiy{LQi%$u|AzThFHFvsBg=o+CP6E6b{x6^`87OfoVPFf0VtT0v*9EUUk;coa$^|_xdd;cXa7R2R%-v+IpU@DY{Dlb?-;DQL3lCilv1(xJZ^*Jd0J9hllXWUwygug8eboM1cAXDhjiPn%trhsaN9Bnq<t}gfFqr%`u;t;MtHDp`^F3e!o+EZF}O>F<=>W*(fTY#uW`^Y%qp?njTxf`XtRDk0*Ty@E19ySVC#?RCk0X`cg1_))~7i2)eU1k9mvpt8AP*m_u<>H2=CRa4Pkfo1a;Zat7M=wyyh~f6*9CU`wqm}YX5v)J=sH{Ng5c@0ztI<ABpCycfz_z@hhQmkdq?yOhge@Cxq{OwnwfADLJo>$(5Mh|yiyk5Jk4&$8&CbLEyL8#Hz>QZkIC%T+;TmSBs3`mlySE+w1h8-GNBZ~|!Uf@)!DP{2L41_6K^G*IyakZ48Nb)tWfpGyow!LJmRx=PD_Q>oHO2lFLLS-%&P?XV6h`dQYY~Wvdz3;3TTuCHAh*m$K(O|l|N2(UjQ3wj`9GivrR!7YJ5~56;@B?Qb$`*zM%V9BF@{m?YG}RnCpc(VgRWn0m<K0dG2~Frud-f5@Bx=p^6ZjP@*xJ+u>07+V?l%jnU_5P+l*{ZxM8VM7owNqk;Dkg*Ggk=e@><Y6_%i<!7&7T6!wemLWXAgjrj$)a}#?Q%|6y#M!Q!`67ginhF-|#EYFI#5tl~Gw2!Tb#LIDDqnw%YDO&z!kvWPzlw_pN#ZRa68j%9b98zNGvV=roN_`M3@n5ie(WC>_W!`8+H$lEZF?H9GKPm5XYyzh)Xzy^`*h0uVZH{?0q0g?ce!oEiJt;F~DlBypnS6;u(aiE_G<b<3mTSf_l?;DWKVWz(mnj#JEeO&WRbN9HW0two@SVoCBEGT}uO6?m#*3H>x~6HX<7HsGKu@H09+0_<ndC6E4^|i#b$vk7BlA0;KYk1s6pq0G@l7EE1&ai)o8E5o21#(V-{tuS+2G*M2mgWdsj+7uJvRrX{3SmK|H%GvT2lqi#E3ge+1J*X;ybYg^;-%uA`87)O*U-#ba>ecUpOORO=#uY5E)W{@@KiR&{$DB*yQUYzR+^w&X0EL((T?1Iv)?)02~@Qh|aH`0FT6C`47b2D07oBT#*5>$uSCi&X@<l)Lswrg)2*WxXrfMu^<hlAnnKD%T=;Fn71Bqx$q*|@n+)+QQ-B#`HFfY=!uh!(XASxix8qykVV%=EDT~a!W%s<W+nQV(O!wP7;SoFH2n<|ijlqkgb5K^=+*^wr6vNYfH<tJ-d%v~gRtTPh@UgF$ooWUBz>JXq*7NJMP_iH<kv&%GthY7NdvoegbblXA1Uy#XFqPnAUAk+%5_J@qPI;|Zo$2KEi8Qdrl@422I{Y?#3o`}rojTc>pW(9KdE%Xi#%YsHoQaBb)G8|e!hFG&1e7ax$pEmp}Pe6DGn35qhee=c|z2^3vZVS5Fg2LSA0xU-mG2zD3gRhZTia{qRM7EikYA?m<z^Hw$#zpE*r$28FTijcIgakWRYELXNjupp0t8Yylwy)ewX_)+U+#}3)t&fi8tUK2iGZCOHuQ7lqEA6k95;*&q8nt&QtLO6jhGBis6dv`8K=h9TN^*+Wx|CP~kFli7sdAKJ5UH8|5mvI5)3lR5KjdKUOh5QZ@QVuvmoCWEqDO*P>|ZBhe;FPJ{ieFS#XtRTvHiFVcaKRiAOb!F8Mcm-|N)8&`z435a&<6&fD$q;sk1dskJ|`3}#8$=Lo5;wi?UeGn>cS=(zxU)i;ID|pF<qS@;Uu~7%l!86V7xjf-FYrj)IhaP2>tOtA8ncMH;{1NavR?>k!Jl_Jw-64gRH41<MU&cW-h5y3bXeInHeN+H3B%qE5II(xnwU&Latr;wP_zO(W<_Q$~3~$L<0HtVW6;1TARLo$3cwDKQA(a&q^!6q2$q-*h26FYmBfyYO^mfv&=eXYz!(Dq4cc(-q&8Acy!!RM$jM2`XGzlAD%ysNJiKoIeKMBmz3!OEJlOt>xk*M)Q4=G7#_C||9XSxWcffZjFOJ~y4V?Gyu@YGFwP8X(RTCw{h76-8Ro~cLZc4d|++QA$GQIKqjJPV>{F1pMK@eJAQ9>YKf`sYBMWgciWzB6~gtxq{_)*m<WVVGG_d#Jke*ZTVA+|qrG!Ir1XSp9~NbRe8(JZVJ0b+c(HJiVCWNFA275guVn2a9hsPot#sX`U70Jr(1sWLAz_yuv6BH)}sa4NlRGk|W>xc_jXsVTle__BKmzRn!!0YjH$Hf2VH-@*}=gkanJa>wzXq66L7P@*sIb!f)pl%qIlCw8@wTDr>GhUAfveyHahKd@`20!}9m#CKrJGLHcF=JI-Te`^><*8DfS+yP8}%Pf`7DHI<@W+i)?KU`WGGSOfpnFaiB_-fZ!ph&S8CVc8%w7@3_0s3m%QpFa_D?y<V91i-Sx;flZ?+X1vL`2ao=n(tJM7xA^T)%NLft{hFBnpZ3GaGQY5i~eESI}y2W5E`*9N-YaQ@pe0eUBmH$jD$4)B4~bd<=rXh+#g7lizDd|Y-B@Sq#T^<syNkx<~z#`ifo^=Ny-pHwbWnR0#0ibIn}>_*J7~Y$EF-pkfIaY8JI$z`XEND%U-1L!}2$49Utk~J}80ljd3KcHRuMlicvhy=DtN{doD{^(job8<4i*v^oMO{O3%xsrVT|%L``D5fbCWh(paS|G@1Bu=rR8J$#J@a<eOzAFf%O@Yua$i$J&in#0gE!v9PL~b!bqihkaOq0aV?_p`CUHD&4`W)IK;NdRW;=P>)hs3JsB77?HpLOlqHt)`}P+t<$r;Zi=?EU(W;lu08*JCeUT?dx3oaxMJ#a2x+4n`a0nDrevI)cA6OvtqF+O6rg-~IqZGqjz2zFXHDc(PXv<@=U{QHx3u=kEao4+ZzqQkbq|^WBOnu9=(TXgD!z1+B2y^bKSGVJbk9nWg^Sxgo-&0o&L+3Nc}Zw3g1U_gm5?R~y<sA)w|4$Cd()yMq(kOzffGvb{HR|qQ!}sd9>|P(Zp!UT3dWvs)a3IMmEm;i{KK+&x6CThbhph=)$&_eUJ9>{0vG?)`<!KGC|^IYp7}&9Tmpk{f=@MT+X6_}OYq>iDPxVLXJcx>#JWY}u5h~>!D))Y=1<6sfO_2UnU9TphTr>&(VYHMhg6+%pJj*ZMpYn?sM=ywu{jUXsItt2DfOy)-A8gdemux(QdnZ#ovlWOa0`h|rCV?8?nzO)R6CvjN{(BfE+=9tf-g1lgA5n4f5i$kzhtAdQ_!!V?oJg!smG;b@GS^<`7)uk6aYZ6MQi`^iJTsA;WO!)jFu^%-AgZHK#J~?xP`TND77Cb=UWDSd@5su6=7AJD-Z6I>0P9b6sa&1h*2g8RZpdYWPb~l234l=_x~T@mDnk)E?P88>5#M(oCXOz2^zwd`gdX%u0MUq;{Bay9s0pSDX%Hp#0(RjW(AcLBm;$OSQDUVu;;71NIK&6mz~vIuBh$^w3_S~v18fU?XR60h;~VU?Hu<&M2s51nLdP_z((|Gc~~NwQ8<}rC1QJ1bZS>OXFA;lWxPt>=I=mqD~cA%i6@_mQpC9W(0F-p7Ty_ES$^=*i&AC+*Z4!>e{&oR%HB3<F)6LPue^K2L^GPc{B7G{c+wDuoZcD5U-U5J0wu2*FVBWp1>fK*9%-dP2~c<E0Vb-iv6?m3-eUHdJ6I~F?6)BsocZ&}!aWziBd4#Tap=s3^I<=2>Mg%N><RoJb5ria6?bTlFd-yXGKn65k6Avsd1pCpI>|AHulP6v|2QYjYXQP{xHki;r|DPx=xyFqr#VWq!B3MYn&bcpG^HTPH#Mk?rpU@6+)ITXh+CmJ)!IxNqC0?M#Pj~Ov2y+?>ywKUEkrNPPOam#Wn9dr+Wzwo{bU*dWO10_Eo;zmpByi1<8Jt@nP_e8aGb4p3GiJSh*CD6xMjtaLY`_08@YnNxX|k&=$2wR^HlTfUt?V%2;aLk>TPE$avrGQoa6}JF=cx8w~aJT8pTtR#8ps7PR|v&3HXwtQCNC{JQ`>zTV^&CTmoTLJruzw0#$6M_?%X>9S+Z6BhAw$7;IDkO`4CAa2`^&5WUC>Y1Ub8B`t%KH9aee;3)fhWl57>8o_`aSol{V2_hFGP2ak{;r7u}<e15MH446{qnY4LgXCh=@(YAH>1zc%;B5Xl@>i;E6mGnYW!9LrGj}CVc7giv15m8%t{~)kiVJ<@5juN^6)VZL&Bl`)|Ce{%4UnIaEeF1|G;fId65Sci_maABbs6r1ORh_7OD8L>2p7vte`M?vClG(%xmUbo1{%g7?voT7!(HaWON35vSwegVzcM?(SVThM#>IDNupE3Zr18;8_o<0zlcGl2mS;%PN`MXO83>zyr^zNw<hWk#9ncWC@y95<O@RNWre<YvykJ)=hJqW&)=AQWwzh~yzzRv+Zf!_i!6p)|RW9Ll_R|kY<<Jb^On^tD>x08C{E)CLFMsW*mo)|JF*EZ8M&(*u7jul?BAuezvple>mw#>Ea$Y2a^t8irPXJDH>$(Fq^<(j}IvVUQjVFOK0k6~i2BGd+nodZDaMr-+TU5_QBtrtsLWjC|221n$0G+UYz_3jK)q%dk006Pz1yw3SdT!)N&Uvo{zW60^HQft)MVZwu!VRM^d4H7vz0=VEcw7}>lnElwqHTNEyxw+s)6bCZ>0Ya31DG-rMIVxc@(w?-5NJ!Vi-}99rUdh*OvFOXL5R4<5Mdu#;2NSJh|h&yVh+_2v)<12TLLwZx|8UyTI2b20!`d%J}h3mbt8)gh6NSRd=|*{C@E>>XOtv^0;-KuO-dA-yBGwH_98?EshPDMxr7u^0^uiYDFmGFz|lNi33v#BvtFuVi%FSBB|7dA<pj`=8ji@Hbe+mGch0FzMtse}%Xr&6g;T2tuS#8z@_>_?nsMrq9zU&@rZiQBq1%Fi@Zh?Dtq^<Sp8Uds#P#d#z+-)Cxf?!_sU4!AK?Nf}YoAL2d{?PQ?<j7l@qGGqAcOJE3E3EcS}sM~j}F{a*ysf73GuAa!NPHhr6$z7Gh<OnyJIy?J<q>LT=mOra@U-QI&J}?-<l`f$c-=4$v-rke1NjNW=h9RZ1cJ?*JWpMSGV$Hj-R@5<G>tdiy!)f8V}-ErV1`Z{I&FQ%-i-?B+)`y?FA`!r{nu-+w|Xk)V1aEtI}$)*WrxE?Q!%P)+26@csDz|3XteEwlGJ$(qO|v{s!JZQ?pjo(NY?00{#ao6Yp#r{@iGNcmhO?fn0%T4Ph7BgT+l@a0pj>2ue()h&(wiK#>}_sELU5rUq6@)wC<)Ho~kF>Ai~ltr&Zc{zhQvpi2l8jQ*FL`t@*v(HYD^W4b#o**rqWUJdpGf|@t8Mp20H@k>*g;ccU*xKJf>OyJ6MOR#KeKsN<-9Q??M?B0wxJ<690M2TnRl?S<^;(@?m5k;&J^h`1i?V8XV%<n2*ViO8jwB}hfpoJ8Ge#LBkFe&rMyacznNu$DDam<pFqh7R&3e%7txuU|`a-1hB+>)K`p~8jz6j5Q{=IkA4ti=0Y6%Ix6j|acEZ0j0DJO|Q7tlN*~rNo(PuVaa}Z&gX3PdIqVVj=?z%o0{$$i`jfhoFW)U@2``;P|X!bN|eW0PCE5LIh$OWZIClzd+z2J~GeUf>Zf@L#ZDPsV+7E9V4R@&J54Z86*Y4W6*NRz6BY!g(B;GJhWlNrik0oDC@4s$Q2pEsFza$R6Agp>Vl0@cX~~>%gg>l-W&KcytJLM`JG1cw~?=+ApZA=geclLR8@-*JTLzI-Ass3g2eEf(CKyC%r;xZoN?sYQNXF?is6!@8XbuKr15M&^Ff6rI84*!7>Ia>x;d!;VyoU=c5(}k8`BfX3ESv*=WZ{fnc^chD}P+1^WpU!ybV&<(6>fHoYdE&GNsBMTSVfPJ-7ZDEu)@i(pAHES`k67SGHfiaiV-3CS^b(Z+l}3?e91Wp^DJRAfL5l1q9VTFRFtV+=Y-!!h>FXi-bu^Xd#{DH<J2(X1rN^JrKm$c<N8e0+MG?1_0XX!$g(3khHL#c@Y6}fvwawKycFk%NvDtQG{w+Pu7Q8!W~N+aFCg7=ky3|K$`kjbzRj)Y&ezi{_9Ma+7)((Xf0huDvIc+D$<qUKw<*Km4lZ-uCoDeKwbm#Y3=A}UXF*WBUPELgw5NMdW^gTiK|oTUS%s@)zx5MjukaKQl_B?>K2)o5XasT+Bcq2Mh@bhV|Qcv(+yOcn#N8UQOl%7Y>;y0JOy?h*G%uz)W<4<e>vkTtR}dIQiv`9nHx$KT|-|s_A!*@Cd8<LKy`*43eQj}<$x$&USXr~MGW)P8O(uWYe@me07R@3>Y0gT@p{c~&2rgprCsIBM7(momUd&v{>}svfgLq-VrI&DzhUXU7@Q#psx^Gi;==PvW+@6d)rMM~z*uXa%}NPbDO6&g&weq!hGaYn35%6ix1pcX)5#lBO6l{Xz1=%;%+#k>PCAgC$X2bl6-5iU_rf2^?Lt~2oYY3V7B?3|TY@6DFo_=t6I3L3ZBHX9KslAZnL}$X8O(FS?Gy;wa416d@ZOQRZRoNO*wreeHxpb?Ky|!zv5DXd?RO|)WJ8WosLBZoGIT(I#RAH|uVW5)bS8ouv}Y#5Rz0ID6G3ETBHk9fCbB-hY^g5;9h0g7nu>v+52N6?O#hd?hq%)C<QO_o8|u<P>sshUTpCz|6Y?9`H)~+?Cre7KHaZyeXzivd2)~q0TU(g_;jKK4=004O2=3g4q$Tzq+nwNdBK-9JeTymBDa}wc^oLf!uC|A0(e*$EIEU0ah&L-bsv7+;Y@^`AHvE)`3uN&PkCB(EA}9=t&HG#)B)i+)8>I|60Hn6lJ<!<Zbwm7@8nZ+$!PMgXjwe2t1yfNqt8rDTFoQvU-rC&I1g>D+2+Rgu_#lfH$(WMB?nM>7LV)?+cUP%?!4QuiARh27A+_I(s$=H-H52(Nzo*Tx1_A8jUD9<BfYP1GYMjY-LWViv3`>Rn=I(2F*1f3T=#%-bGmUfovJmo*D8~nLLIKKRYa`R?r>rTr$vIRkJm}Gl6-y<x1*qEd6%zUfuPdSnysIo1hBknPIHSP8B`Pt&jtsuqQ))K=r;yMLz+qw5GQ~7b7<Ii?{bJD^mAahEtJABJTMfBrYN@JRXgxjTuZ|qbb*|BEO<!w9C%I(~Kmi2=?xJEFu5`F=uNQ;u0<dyK+lZQ1jaTo;e}%qX<L~;@b@Hy+z(rvf&lI*ksjsCwWRsWC(1z5P;ZlYe%^bg62H!ajn#Tm&$srH1QZRA}l~?kZibO3C*z}@~s1fPUR=MfzZa4v|v{=}whVrjJ|BEr^AM#vA<-Jo6q{>112M=#1g|z{YW#%-?-nKEEANRsc%jT(O2xV9oC{QV47>7<cTi@DPykc&R;_Y@{WH=Zot;S`!C#W?37tVvE_+uhFfc1Un(iT~(;qUfnHPgZlWwqYzP+~Q25_#|?#Jcl6c4>40da9PF+*~wNO=nN>(a@G$XTtcW4!ml<n2}tz8gA;Mm!6s9=(_h_XXmGqiZtnRWT9VROD}E<tVj2FG_+kc5a@7Vnw^;}TBL@eRghxR6!e3x6Nhdj;a03KCc4s^f!;a+B-%z>e|hWzKkm;#Fnhy?2eGtLSZ8DoVdr2OIYWa^W>oA*&x5a;rsPRmCm<IF_Q27t5OtO1mn0RsgXm&!Hhn~(=dS`B$-e5!na+hYvr&n44@ShryabOKB6(|Tl;{e=w@hCCkxRR8c?Po~$(o*MrM+)a9mJ~|4-lBDJR9&{{B>qo*8ONZtcsK_vfjm;GLfAL?iN5_)o5v<f;>5YXYj9{q5Y9+oE?;moT7)>`t#UEL06J6^qpi8I&zG_e27;E5eVeAlt4}ffZ&-LQff#j4<OFYtnknyLH3ybnAxXxWrL)6et37N?fmW)r0xRv%{b<njOpD)(E{VXM$)g18O-^q0N>b7WOj?TiaJ<olSD`5*g0+np4oCPOMM{%yK7X>xEK{FXxXlj)YQ1QU!JrFQOyvMB)y_@U86YLgR&{kGf|UZTyLlR`Yc`Ca;kP@M`|Xe4SOwPvMM0Ax@2Rl2KJQ=SjpyFyzQ?rMpmb>l8PgF1TP;j`)8wWX6z~EryF|SZX-phiR=xU>z%VNzn9S-CtT#_hev8rzWe|YOKj<b&Y2W2X3gm5?kKCtuPLjbZlIKwa^i0maK60Rd_dSndaW0=t1_}1QcrKPWC*~8XWI;hH(X#FyBd9_Xzxp3wm}Ok>yl(NN%leuZnkblUZxV5vh-d(KQvlqzT$a^d*7XBCE6N=>N`J6`zPqDlmr5;8-i6>L&H?s@NwsIl^<2T&9mY3)AIZVt=@4H2P&qGOOzja*9(6pfBz=%Xhx@)oAYYt>{YZXy4#FEog2|r;Js;S0Ga1%zORh3CddLRej5s^ZHi`x!>&w9mi*eD7ff#Zj-#GAsb?uFcw<g|Snj(?m&)_I=%$(edKLB_IIGL6)jaFr<)!PW+PWw4^rV9~OSgpT!iUy#5+)^?HH=D?fc!@*w2H|+_3w$r%qHu~NjT8c<=mcInB^iKFWWo6=LZ}j->`%l+j9@0ts(8&x?<6O4O3}38kp<7I|RfeymA>_2-&}WWm6*R_<YK3c}x5l%taW*>C?RB9Zx|H>jhf-wFI)vYaoDWMh5M&%WSAHv_!LhsrHU}X=pLYG1m8j*B&v53JQ_uzI$Zpg{DJL4eJbJs6=16fvBAndey7)<Q2V9v{l~#KbKuVK%>P*0@VZ6^H|>s(5i|I;<^cyUvlk$X9WN*x$TBlEF5^71j$b^eDRNJ&7Z5e+=#$Dcpavzx#f?0wrSUFAdufGcweyV?X4F(E80DDyS<*W&ekzv(I4*z2(MG!%A%UgGHuvX2CzszQ@1;W(SPS=@vbDFr^z_BjQeh*RfYm7DlaJT#VpK~)aGkGn`s~#voT<Fb~e>|nlPP55|j~4Fz?n%#TWK11Wdhxa>|1`<bXMLbXpEH8-k**onzoV@hqp6N|!5yGxt@Cy^m?~-RO*QyX2R|oL`w=#^5~-#(@EX_q^(89cbgmo6EB;5|1l{JfhdBJD1<7Y__vBP=aKEFN7%hEvONznjT`#r<?3oC$lOA!WI!(WOicxRwM~(pEC1ajfU%nLxux>i}NKavs#dK5<>hH;c|C{7K(V0eh|X!NqlNJ*BJ$1Cek6}!ip!1LmoAx(yhppA{_>Cd6?c5cA$Ojw8cLmJ}6Jo&CiL3N5JQ&fjKk5*@6^{7BCQ8zh;V6<Bukgk`pF%%+*`_JR64cVulO_tGL6&oio#TW4n^#mxsoWcqJtvLXL>U+iQ+RcSr6c*mHu<re$6NvWSAM^P+O|)-(2Go#%z;D+q8ZF7m?tMgPQqZTJ<sA9!Nj2o%f`#)!JB=xj8oGE>@9?&{djBk0kfFFvo*7X@vg=sI761SS$x%@BcXQFC&!VbhI2;A~vsP{~A?&;1aQl5h8Hn?6nkn^U){zl33FYXXB_EGK!o;Mv0c4=driPu4__st^_{n)|3xPj(}%Um~Qvx4bGyV6pm1j%K_mAg;v3SlK&)2~S2L-rx!<({sj%xNkuVtm#(Nx+4wpKkt;$^b6T@j8mWn0(@r%&6Ge~24^Hi(?V8U;8&)7Dl7(CIID*}10||};h+7*Av3c<!mQvS**><tMf7k?{3lb@_`<8YgpD5LxrKNc>>Bs@tvmz1ft;Yi)|a6nQmbZ!(W_#e!q&Y%*aD3M4jhmKSni~>fnRj%I+^}f3(5@0!Xy1C<}c$zH<~+!bie_(&LHZ0x_^;WTtipU+&IeE@ryITjf1Ni0~r)a>ssd9-+0VA(ke;=eSqDNWwnkw>9z$F5cvXjFM%gze9i25CL4eYBlPV;Bu#^j{D9HGJ+9JV+EHxYbD+7_vXk8wYsU}3c84_ixY|M-A6ibl1~P!N5OX;TV1&haU)sX=id*EDD}JAj2GA$M?2YARK|ZyB5l|;qCSw+sV<?vrhHX&OSK6*FUYVjhm@U)c1gzHkQ8Dwi=1MCtgT)z2@v|~TwYmX=9rVE8_IOmc7YN#%VedQZ?LJqhwBit*lNw9dEYerj(XPwtLy$CT$`Ht1JtVMS&@`1zJFCa2i%Zt%CKGOIKc)*zGVo6AzXc$K$mPEx3+>h0PCr<1q$;#noZO)b93rLmAFHYQ#*-#j<Hvie*4LBjc=1&tgboy{ulsd;4sozV>`MjG>|<QVzSE_O1C-$~r?GVoM^NnzAi=_A>qQ=EtD8ng_3`|gsbSIsgLn$31yTYG{WO>+5Roze$UL+J_xCj@L<ybV;iW8tza!G$*zMcugy_0eQ|hl|kKCTjQlryqmGvVIgG#@{5FH8jP_tKV)k7buupkB)8SVsgN#kb_(Mp7kC|p|&CKrgJwRm_~)OEfiD_`6oq5)DWC2YN`^cgI}A>3|k?pM_~)VvBGojc<igG0qsPT7AiF+*^*MDNPEt`>h_YBWFlbqA6f0q~;HCVyg_WFs(cC5YH5J>JRw&su_Dq1#EN=)dy4ipVZFPm4XeJboV4kZ$!Ew29|BZ4{ch4X>j!D6>=oV%l|qc8;MMM54NhfywII*S$T<(q>{RljF<6k}_2DCIYwWb`^MhAgSsj)C9^i=Mz;o@DP;yCymx+ju;ahocZ`Wvyt}EniJX1r}@FCL2U1K$utijim~L7=p7d5wHS_w`JzyIq$$m(s{2Lh$bols+0Rzz8lavKUfyBCf~52~M^O0CC4j}<4K$@n5TF1a>PRKF&#87<F958*S5^l#8rQx`?H=Q=+;@z52P{t=v)ux1X)Rzq+S0Dqj|QOK`X&aq!FDI07YJ8@%wO<ZGYC`4S75(C5P~Dg$@+9o7(XuQOtV`=#5j-3QfO$s>tVX|p6Sg;4x3Vv`k!-^PjtKD&$`G!H|)Jez~Q3P=$3K~YNsAbd=Ur0+&~Bsad0OumDmvKX<`&n_92S_0#8P+ic)RTjY2D*x}y!Mdw<S)xGj-xBn%n4t<$5!a{_TKR{xE-FH$)jFYn)z{A3@HUF0({;1lqZU45gBI|mdI=?qPJK|8Pg`w5Iu>o10!ycq}SZR_M-3wIqbB*8uMOYj-7o!f+ybp;n{B)TVIw}~`umBz4z5f`VpVlyP1-myqe`11rG`X|y5P!_f4?DK2IbK7X+$)Huw1wSIlrpOGfb6}}9Hm3oAg5oZkSGTIp85W8PD@llxJ)53OL1%WAyf^NLbKVlGzC<8jG|J+{z#Z;V3S%M8i>9=E-ip~-uGRkeOva)Xrw#1ML{o*X4RzLu^6BCRYBX{}f~s2)csQ&;7H>xb`*4;Lgo2<aRkD`e{s`5{zYvkaw%))KG^ppC&|mHz`s<B1Jj<~T@j2JlFM%awNCS71eQt}Na57r6)7vKX=!rA|Gg#P0`6N1aTn3?F0Ia!ITKZ1=<C4KldV_{<ZWYWHFMf24zTen-24l$Yf2U?^MupWHl;~!}#hto7u4v?(RqO%QLu6af>{!kLTvpbR3yBrE7#FS7g5qC7R5v{NaUthrAxQDL0yq|M3B4l~9CHR=8fwWqK7B?@p<-{(wvh_*ICG`Iz{xw3L2k=+bt|>WV8Hx0#PE5w5|7XdO_P8&qczJl<B!8|sIkk74s|yzIR9bjE(R)##5RiGXIQ~h7Vg8)s}`mk?7T-Ad$~BoZHmXRLJ#&`NSl(JBUWV}#jMR6n-P>!^HePz=%7*^inDbN7HdrZeM658kZlI4kaoqZ^6BjNELqjts-cFT_1KoA;_-3SKw6Z`&+VlR8O4Vuur_6Xe0M*3?7@ht?Rt}&_;@B9lD2ZIWbxMqvvTm4+mvD6Fq-5=zlpLLvy~h^E-3--CvC*#O3pdtaOX9x8k00f2xiT2it6=1J+2SWuJrg`o$<v*v)WB{6sW8?2R@NZ@Vu`B(y58Zw^(jn^Zp<Q;J()#Yp97e&{mp47j@kDLRKEAImnPVR^#o-=*N#qAoc`nC?+dip)4})sAMofG2$oGm??S5a0fyGMGN*^c4KL`CS@`;oB?2U$uq~h7{7CLubYMY$K(f~j^vO5AV;r<jCjc4N|!TcN+-hOijXK`!?7N7<`JW4Z`w#Tc=|*0RzHR8^c2@9MDhm%p>{^Et*)mbnP*#Oh<<cY@wiswKK$a+JykBqMeA-G+b6?~PikQ~?i$T@8%dftyHx3|5qm~Y^=7nYe6@5wQRJF1`V+a}Mjha=BK(gsq_8Q__=MgDhAbtUOmGXsRb$aBz1SM7GJu}?g6P{H{Yx_ELLaeDg_yEkUYn@Fd4mH{D)AoTJOHNkL(m?Z=Jk!CJJ9Hf0nX!UFSERlKaR^tt_j587$LTKU@>g`-Usr0MKwJZwca9EeD9N5j<CHVFn;hv-m~huA|Xeh`Z`h7a~m|x*@mlEe~G4rm5+{O<5c)^D?2ZQYxASXEDG@I9=Y_n@&pX@Bj!O67&_E;hEe6|_oj{(wA1pP#W!UVE2WrL2xu(nvagW~Cyqp@>9{0nDzJOo)T7M+6>3MX;edgYCxn!rR<q$`2sBG}G$$RqzEW|+Z}8hB<yMLF7!7Sf>?>VgH=YXl63;eqmZfe;tH5jDCM-J;hA17Pu`I=FBxysa1hdb56pTPfhl{W7jQC&)BFTybe`G(%AR^UJ5JN0QgbpFa*uW&1=4_%jih!kiq(Wr6H0+uys2BoIFAw}qYxZ4Rdx3N5lMkB9RLL;Gf;H8&)J=mCAy7)X?Xem~j<D$T=2jk7RZB!ueSb!P>lqWE4`KK4!Ufb-(Z3|UkjlUxcn%hXrmTF}<{YN5oEQAy&kCetF$k={q17v7pb2GVU-H`y2{OG3B2`E9iBUEVNVOlI*D_=lbamBw%YYBFH)<rcs3F!_TKnQxsgRrHPLX7SF)ohUj4OVkd|oyr04k|1qUpae2m+O$C&SC)f|+7uVc=huS<qBzotwgkU6aL(M0G|d%iMs4hT=50J%-X1bwHjSR>LZilW~q30D^bqU?wyUat;eGxf?vBMp06PN_YJd8N{R1@sYet4z<4pV^8+}W|}PAxe<A~(VvZ*Ec32vwBuz01*v<FtZvP^JPbBmqhi-8rb*~tl?#flu@0my<vU^?9_-zyIG)|cme;pQ{|43chmZAP?b(}Hf2*7t!WRt4m{>a*nRZta;8;@3QeGO%^JS!`Dp&4+kJ9yiwfv50%d0?z5ddI-QC>$dYbyz<*grdO2^^rtMEF4EiX{{$c61F}Y!d$|fNIpT$@+N!YS2>yich#ap~rY9qDpI*ZneO_+Km;R-v;z$V*kT{_v+-JSoPOAn`uJ83Q!;@?@6wW0Dyo)gf-EkCvu4Q(h^g@Q>{<PnTP)_T=pY^LqeMUUC<jbFF<QPtdN8DT7&^Tm!&Yrdi8R=zeF!<ON0*rc4mAjFn12X0P_biB$54S@pKl%Nz_PbW<<eJI(#%v5?A-}CX&D<4+U6JU~T|&0C51Kz!M+^Ec+*a+j;LNeYHeh>p0r)?|(&yWCMYC?IabWO3<Q8#bo)4|8LVI4=*5TkHt3qlO)U7A`uVTa96ZljK8YDX^w?8lv^zJ_jmu=?M{np&d)whrjDR4dJA<3C}abCUZqm`RA*%DH)_l=o_3!7)_PO*f<P%?=Nslw<@k?sMve1Ixd>GqX}0Bd7NKx13?bE3rDxN=-L}nZV%e3=`7A>s>6bH)`VUI7rZ~-!^?j10Duob{3sSKXwK5qms2~MueAQbol;7Ul!re*zBr|qUsf$hh&pP!h;=^DdoF<|q&z$`+=s+Nx1Oq|_0*z!RdN$fXn3`mo2!sZCk_AFpmLvq@f7{A0rp;4i3_fRX2Ltztr*i&5dC%6s1_(T&04GZ)Pw#4LD2iq^6jFm2++qmdw%th2ynY0Cc~u*C==S&Ot=GQwHL$Zy+`8@U(peXD65R0UbstPrIg;EY%^D=0Futc}v0C@*-s8vCa+V`7URsZdF)@b6Sd21a*EPhlpoRfHsLZ968jR?-qq9d?h%1c56yq_)Do;$-{`KY&s0%($f03f5-`3qL?YTSW7RU2Dj61Ak8|MlDV=w?PV1PIxl}O~#c$9>xn)hj$X}VDXN2_!9mdeE$7mq2kc`Jxe=zAD5+OcVW^vu@`KjSowaiDq_n|9R=_TLzUA!@0sG$%+HtxAD#0yOkmL+#HHJ|fzDr;{hw3RCKp0xZ+mdc+2YWT#z6tm4Eh+GH{zVv%&Q9fuinwuLx_T=D@#nsUV6jlTXPtq(fy8LHhhlZJJ)p!|52r|<Cu9a>&2TMj+eui(j(Y$rOCaE`*O0Zyd}{Xj>-+%pVr#Z6e`S3wbnN)tOUI`ZJALV|HePspPJNuldTw|uLQCefC}SW3So@w9EJ{X#d=lY;u^$n+@GOI9|Y##6qz-cu*QRdwtSrBnrJ$nXuiOJ&`eAu2|D%@=aM63Xw_e;d%w)j}OwVALYg@h?M?+Qxv$8NQr^J`-^)DIiotCm-@I43Q5S#QqWa0+&P{#i9XErGAM8poBvwL4%ZcZ#_B$`*DEgu8vpl42+>-rA*{<X+}j(Gq56B(-A85BE5b5Ih7f8gpl8YfYBN#`Vl99pBRocO>Oeya_d(5KB-7dM~XoGnEwZX`ERY$BPNgmVQB_R=Y6G?>ppX4?&$gV&e|#`km%NitHvlu1oQ1`!;xyS+HktWru2lgP)$FqT7#XrxNi`XGPN2S;P|;5N0h$}dx*III>>T71JO|m7|CCWSb<srK@e%*b^upbl|qD8v>X%xVn@HB*m|N1tJI}e5NG`n9D)eruY#|ol>r<!LD)JoT?URYisp$@{A|m-uJ<Hm$ktt1i!VAZJd2~T6NZbGLFAM?aD;hFNx9D);pk|dLEa9_?2IGD>1g{3fuwD$bfsNYt$zx)N0wAb(FY7rtG?d$*Hoq3R~l_#06>Wmfz<Ml<=;(xcZaYS!7;CWf$$MC`l%^ZG~!c&1cBu<*PaV*1caY5xnLcNu*Ln3le<dS<y=3A>e*vI@&)-^Y)m8uA#iF2abu4Zlti+UET+e<N3NQ7tYEcuY*$dLDqcoMVk}L>?<X<bxxvm`IH{;S<m;JLd#q3G+k{0D2S^HyESMPEIT~sI;v-fG;77-OTZ}&d^G3m~Z5eGbZ39288xO;HAOXUL&{Mp$;K{ZJhsOn1f)F1b5oi%(Q3aXhaR%Ae(6}!4lJ*Tej5`bmZkX-5@*T}}E=eGh)<3(00@hlR0`;P~glE6ZpX)d%I?IU!Wi|vi$<XN_z#9P+nN(tgt@GYOtN(p+n{ZPaP>7BaehNzhBITR_*at_9wCcr3^}`5Q!>g0Py=wrBH%bCK$V$`OsNcQ2D1}*WW!iaNd|Q=v$q)eZ*8kk0zKFSYYNg0j%t5NfZYPpu>f;dXfIKmVP>B-&$OjK$&G-<L=n#YJOAnVb#1G?g<eEx1<%C)oC`B9QW}qQN6)cKEfE3hF``#p9Mn&7=2VzM|_l6VjL~#*o{nrv6JDiMrJavp(NWxtQp3jNM{)EVuDb_fd14#>q-{Mac+(TQ=4S{C5)z}^mtHN87CCQk!<<uN1W$yJriAB{n9B#pt%aJu&2n9-JM?YMowRRt(&Zy)IzDuSdEif?^*bI=Rh;pgNY_j;ca8W<ILlRthiOAG&p)vEX5!_^SX$n9~f)L0AcB(iXjrduwdrg>J7>+tS3%&9j6vu2<yZ1vbCwyVRDmkdl^rE@L5iiUUrG{9pH|iUUQT;w9dmd{w9`zBzVM?+0Z7QQ#Lt+%ajz17Ui}76)Qjn6z%S$mNRo4q0H{}UO*7IB_fRx3<X3N7l+u*}HDVQY57c4vEW6mHYczclL6X#J(`j2;!td|K9CTBi49ef(4AQ=U&k=Fqx=dSU4;#G0|xKmZ`XC_CviYcEkjCPah2JY8J<Q2k#Q|cklJSndp(}6;LI(#pL6b#7vwqS-y*@^*0fUZ$UO{DMCnXjPNY9IGzHHxl25FAB5rPtr55n$YW$Y<J8#pXj>sGt5v<SpG5Nfm)UA|+J2mu>icYc6d&O@%*@ZLcn1F@z(?^@H0U3|EZIEf#NjSbSUpgrMyVl$gGIH*6T3!mjT|85sj;UdhSn6+ojV;shPfIsi(jQjv_#Gh&r;{mf?^G1mD9OR}t$l3@CwJZe%bo7m(6wsAj=bZ}OeJ2WgQITV>VouS4KsK-t~OfAh=$_q)OhL$Kx@Frf=Nimtaz@uhgsOl$<)9HM;5CaCVtLU3`CwckVWTc4fi{u=6HVlgwryXK_eTcBlw1aF&-JkMqawP{<PaJiCxQs5o+CqK7hd5?Z;U{`!8viiW$}Rj~tlup`L_WR_<N8KsI5>V|4@I$8|L0t=CZPEeq~;7p-ZjUM%^`vcfR7Rss!K`EPv#!by$C>i#*cFE&oUdii{BmNX#px!{SJXb=S&6{O!?6@Q~vU>br6424q^cf;jl0f&hqJX6a%%;=QEWTct>V;eG87PfMX!Nhhm|6(-)(g=uPvZQ21p)zvcwpGx6TcM|Pb;O@4y8WK9pICnp>)y+f6XN*G~9@efHIg=>klY68e_VMcYOCv(|8N0k15^h7wSBw@n+?sV!W=8Vc@4Sw)|7z-Hu_z^He`>$R<grM{8eAUxae;vmOvjzLmGVo)7+-D4ViW6jVeHIH?D|i>Eei_Il()0h8Tz#XEcBmE(#NDv{4BE?70%OGT{2ej1qt8N?TG8c#NvjhV3`@eM`TaOwK^MyW#o;D0e8vv+`G2Unx8S3oxwD|UJ&OCZ4RYlw9iMa4Go*#jVK41WMTf@dS-_vMyu(_=DlUVuG*$@to_*ZlKjCcFJNX+oalVAPsxWOBN|=HwMA;2zTr}2;Mi4%aJ`E*+;j)7W#ph9I;n@w3h`_Cy{NI*2D($#|x^`}2D?8>akRbVKzT~*nx2VR4Jxn6J0NNUCjoHW_<H*Sqb!`=yV)IMIQ<=WhP0;Ch5>9ZYVhH20h-9eVh$m8_VPuv0u_{S8QD`Ba4p17OnZf_<04Qt6cMmH0%9MOe#skGiz(T4lfrxVbvD6l#+!$dsVL{M5VN-?YP1#4YyKj<|YEXF4a&A;Aga%Gf8R9J0;ef%za-GV1RN&81E~04&m|gQS1M0Kp#fgS=9E))NPs>pvqin7cZjn*qBKD|&ScT1vGt#_<la>jBG)`1-Db#0{Jk&%9m7WATx#ZrWJAE0Nzi6*iiz_c2ZmedpT^IT03~$?$TWOFe_1tHcBB2Q;pvmCW2c#P$M?`z*_SYGSn-Buy({(V;$k)0DkbJRzkZoT+CQ5Ux-cJF1j`^NHg%Su1+*o0*+0(e^Y{WVni=B;FOBX)(Xxl~yAn8SsT7ykp8W061%spU~g()v`Jn$olvOGdR4jluW<}pK4V_O$I^9=pa#)aZeYhOFroziwEG-S{r-e4OuCpD*Hx(>nM%PHVWf#$=c!>4Eu5O9I9y$m0hIf&LaF=)b{gOsejPVKvEIsj?91swU|(NX;!^G9m*AS<B`_?HJskUzC~p+f+K!G7!V;E9+etPC0D1Y|nZj4370?u+`saJ@n#1-^sKj%aD{d=`LY#CijE;0l+$>U^dHR43A9(rGWr)YOq6(PYH>HZaP3_MKXrHX48SLi+okBKlGPePyOfc~J=(7f@s3XEVStwIDZ&<)<aw`>Bf%ls9PTnxpyhUxeV;I*^pHTS~PCiK94e)--$^f(l1}MUE0oGHdVUyr*xBBE4{D3g^JI<qWTfCH&{RZPruGlUy-^S-c`=2z8wyiDnOqnFKWD4l^HSu)`t{V`kQnIW2a$@ip*Yz+uyzQz-ZxS>p1(Thk2Y-0gPeP(Uamy?m?-%<CR{^3uqEGN%E-iI9Z)`+%{t^Ed*`c5~y$?XKHdF44+_1-(mGD(L;~3<~x_7;x%xn4b8g@9=U|PHCN~3qfwW!6{RaWQ}<&-(b&oDt~n)3Wfk6cPI~$UJhu@4-r3H=8%hF1rM}68^geN`R5JTQ;Ym_bHk;PKKxJ8u7+2eFj~l?L9e$+dBT_bjaoo-Z)P|%*U4zh{b@H3mkZ)g_;cB}uP&k8K6OHl*Wq}nyk|!@yU*_2%zR}!VnRMs4LHq@Kg=Y2_np$&%@E`fe{TtA1Ep*IFA_PL_W3JVEkWpEA%xkMm43OzZ>E>tp!w?^6`-@hql60>CM3)7B==!(Y0EXJ5NcOKM^N`B0710$W)6M<+6N*6`agla83D?df&W-|pzwSi7VEV4t=_;<F+#!Qqg#PK)6mKU5Km>}?+P3Anr75)LbIv{&)$PrTA|jR@Q=7W)6W-5k7A{ob%QB_P;D6plW{S4@S?rW9pd*Gt|%1S7S-m>ggx{nS2jdF2H15#=ABYZ@e=*Eb@@pW&PMw%c%BZ+Hz!g7g9f0TP7|&<xi!Has|<0amB1_dh$|^=b$Q_#=K>rWFk9;3CT&00nvE&<^($mnk-Yd`iw^wZTOp(?j<Q1sz6qI<4t<EWv*QhDS(e0?WgR1U8yJ}dD)ASMy7#D!YnO8?$P=8VGtYtco&+1;2g2l&G5-sxdJyjl@g|SPeA|iY+$FckDt~clH?!lMp%>}Ctb_t~gFg46K-(2s{qwyoZcDUPky~E8CzgtN7P+$Fw}U37pWw}7US&*WKSa(GTt?GZ0Z7?7@^O2M3X8IByHcCvq2hZrocZv;X&<a5sxEOh9_}ci)WPRVAOhWlwU00yd(Jd8;ggUYMO&u_FDI#(!rDngbhCsRemmdoF7~wF5sYCi7z7Z_B64wxWrPm$?|RTNl;Q58E)s|~18me9FqaJ7;fcq$ML$-79_|4oqm(v7HkJ6)ue0fy5{na@#?X3ap^iiHp_##6tuVU%1&AgG*)WN2q3EJhcNMLq(oR1b?x`RDpu2gK(t+9}76eIm2~>*oub{Fi0)(!lFDw!-QQIbP5BJh>9W@!VEMOv;G_*PkYYY*7*63JieT3%P%TwMyJJeHiXL!2y_`34wMws?|D6Plr-Jo_h;doJgqguZ{LiTnQBFi{)gR=lh7#Hl9rStVuk-iC^;!LoO6BY#HE0u>WoRxIYL<j&tzGYXy`8Y%M<*5y1LHdsf#=*xi5{c&L#JD!m9b-|XO=fc!rayge)g2&BsZJTi<O>p|2gN~2t4RxISBcKOwhb=vBgcUC^y38U<xtPPjmM*uJV?afkE^4^H-|dERuf^JOe#1D0C<r=StcOPi%{#<QX?nZoP0$<{e$|BF5Qs=8?F*DuZZ243qxPLnwoaIwD*$7$thVQ?FWGh%iY|D6wkOI5j4<DDp3~L#xXSPrWtflS}4B!r-3~ppx9H>C@CgwR0xFkc43L`%*Y2}rwjAg-*ml7m&@lh>YK_;FGeVJ`Md)M#?tKY#yb|l0ew&)39iE{xSq=t>^TGKflFq7a!7F2U;+6&1U3eZK8%=4^>3-F6(J$d>4XdEkmK~XhrLH~_J_UAD)M#j0)2Yf3_n&2YoEP_!VU#Ql|U3Fj<?Y|5TP-I8-SVC>j=*i$$1eY;AC@hq9^~GsA;t}J6{2;Fc@(T8#?|6l@_!T?i>NqqT8l~qqJN^NTReajAU3jac)*B$u{`uxFgkwOKcduqUg`sqtC1c#_h9Hbk;L?m*%(2ypVmtHKIIFyr2G@`hw9fTxd+30HN4-cK7Bp{|SD9!iGxq?fRQQ`VV!s_sINE4-z42af+ahx2-kW_;w1XQbfrE7yPuQVwR1#>g>ef!XPW<P%1&&-onWzla-Rq0!zbVn}ai!hwTuB7y|<{G=uvJ+c)Yt5*p#?tSI#nzu+PQMhmd@lf_XnlfpZ>?~yHadqhs)sN*YYdF=whMCE;@yDT8#M_^jzuf2q(F5!)|%P${;ACk|dA@QEg;5YbDy@G`rZFmZ%mynkCKalM_p+gnja(F4QdJzQs-9qc+68w03boju805nJga=L^-FxcgMbOUfFn9ug}w{-LE&PLS*<9tH{Cz@OfaLB=cF~`F{IZgk*Oh@Cln%(a40DO!gC0<g}q>I+8+_%VueT^8N^2>(BrYm)3&?b#~SmF*1i-D@wB!WyC0Xiu+R|Dbzj}+4YhDkv@vHQq}`*WxWt81NBM^pj*B;n<67Z|5#p6w?5202EafYbWEb>Mf}q?FKk;=;=c(KpHwoiRlJN-lRsL&-HBD5xdG7UzD2hTPLHgRPwsbtbE9sm(G;pa3M@-y$meNUm}}>BJv_+hAr+)V`jSWY``Pt3boV4q{m##jKYsUASYdx<r)MrI#{MJt??ru(l1HoHs8d9fu3(3OylB>0fgtRjKYH3yh~K6GP5Z;HX4qM)vW&*+)XBKftvxy9P*u2SSuc9>lD+d=kGR{|6N#-gw9-F|tutOeoX5X7+9v#pIJ+s4?Uz3gE_ZPJfx*MD@1tWsj*Yb7j}(eQ?Z@Dh{BAV&#2gAW18cBuO9l$Q3)3=pXyC)0V%8hPzbsr`Sq<(JtNY1<+3~u&@_QZP+`0^7zNs@Q1h~ARa`cfA9ta2O%SXCdS9uRI+NS00lO1UDLQ&QG8iH!M1s+j#BXiPHRVS-&&kRTQvH68)#E-u!KZo?)yD0yF>~7PnQZ4G(Nj(Clja{y=mEi$SveHCIWw{#4)&u7^A(^Tgc6ds?!D@326F@>EH_eV1y<nC*(p6N!#iEo(U-**Gz%d_|v;9Cgd5m>%SK~psQs>{&lWnXn6`SBpW2<we?)K%)4hEN!w&&CMoE)PIXld&9dst5FG#-MXW%rC#)mjcC0yoVWkeZ_7pV7ZbPcT^F3S!@DIoAFeF9Lj0^US%r?cCLeyFCo{BRFdF)0g5MyD#y?Ztj0|SeCM<lYk&6X956vIz~p;x$*!PtTbEW)IQOcrgwrn4d(tkAn2Kv>!%%vly2&Lj^`8c~^Ge<6o`P8-vHCQu($rx#eEG0KPnx<|D64nmmw0!V#4&R#Ai%y8hs$}A>>Qc!O5$;y54DQzq1JZXx`?p<$=P4f!_esD2YhO)bvg-CWrP@cA)mJhe9je-YB3R{^)F;n=Xh}w28DQx`H3yFKJ;VZo8d-~;n>UmAqGa=I<ev6zhSKZyDQdOy^54tRTRF&}27%S|-j^eBY&gobkNK|_2A@T7LK`5u9=NF#~G~)pwDbyu#;QlnbO$m91pp|1T1*%^&2fdh(#oOtT9QBhg8OWTh0ME4sn*hKF&e<o>^rDPD$R2jBnpgeAec_ZxBM8s(H9GAPjxa1nJJS^vreB}d85tJNwI~A<H~&*JZ4O*>&K`XCyXOX8l^0hzP2-JBsA@n^@!oARL*Tx+Z{78%fn5jv6}rglw#a0NsipBEM;h;@d=Om)>*`r4LofK!1-dMm_KcnXOtUO#T<*vuV~25T)eJS}cYy6vq~GbjAT^Qjimq{t{-4eyhbT#g7&?8dqTJiXR4#Lx2ipM^qItFGd=j&q5?IUVMUwV2D%4qgTnM<hp9;sG0*)F_St!%uGCjUbQMo1}ODQ5mP$Pms@lNt*z#v?MqNI1}LC9EGn1`!5p?nNuOwoks{LCHMXq?VDdeus*`c_UWOFx`jBTHs6Y-xb#5Y$r%XSXu5q#gV_;u8DEwO#gyCks?jd)&Q0&QNq=$@{}$%D0ZiK^x|#Fi*<y3*HB)F9-e3k_+9BgZf*OVsa~Kt{uS}bUZr&k*Q5XS;}8Qx~LPQ{MRct_pY8~BuT-2@3U^ST8Woxa0JU++~hEfQV%Lw?JTG=t!Nh2O4?L5<fCgjqUz8Z0dv?B1pyuTf~CA6dzI@3wJRg;Pzmf9k1$7&FU~RZi+Hkke8etc0KdC9flFXl!TP!5lCndE;7=vy>zJChlhthT{7E3x1Hq2G5a=oc3~~s-pB$t$h}g>}Pa5cCgGk6#R_7ZxJviu_cdYd`zgS(xGb9i;Z=%d-%xOmDSQsntSIOdwiv!iyrGn2#Um_5Ok{DxMTUYyH3)vR#5i~rN#3T+Y7YHl$Q||2c{>Hm9rF6^{dW^^X*L2HGsEj_-{}jFT&quX!;DgOxCfM7X<Z({5kwE$8T2CGM4`^=7%}<ojCDsMTB!&YwWyU*Pai^ypD8sq--Of;M84d&0(78?*jQPTm$N189#^<WhI!USP^mr&Ex+YH?4Kg~~jKSkm^^WFn(PtH1ZR}c@`ai!F-i)Azlc}gVj7p0{U{pLhKqr&pl|wAGwE=!J#C9VvvqMZTE)O<ArM-c{Qe{=n8SRO`ReivKUo;|5>#;~o+6AiTmx}6>+(>t|lzf4NJ}||Nhb>$>pK8O1CXbotu&_(*^j+hPF92O<%X)Za5l_}we5hshA{WpDR+7H9<yLSe7FyAWu~9qW_8EX>R#bhViw9274#ywoF*DT?g~846CZ~-t(a{~FG>eV>bI+&KILfF#3JLsFQP9dEnI)rNVtsW#tmstb$ubR^8z=blN8h9PXn}V&=Os#37$fb0i2;zJ&y`JgSw?3tC(nIVro@+VPlVVaoE<0hc}FDwT7}-H(74CeKb(w7&onC#))n$ReRO>rdDyT-sTDXB*m6P%-ox|;iAH&EDTk<EJ^GvKQSkSRK2J@gu({b2JmUxVLOuG&KX6uDQ*c0>{PU(Eb@k7bY_u}$nR&U<-YcluZoC=w*lmj&#&0Q)|6(Fh{dc)^pEhjo?#g)w6wnc2VmmBwLAN2_Xe4I%(5U=*l@I3-isSp!+t`>^;xEheqh)OTFp=5ino_X?Vj~+51SssHkmMe$zaPc^G=iKjsLqc#oJQ-&h7N~t0A^f|rX4<-B!%TOPib2ZY1H8@9!@GG0M+!Tt+5H<^(BbdFsZfRtj0A@*Es(ec#BVtZUh6bFTZ%!1K&E6y1>lhW=@;Trbm{bSf{#{+VwoUo1!}>DOxfFKBO|#hs11oXsD*ofvp}Fg5IqV9Q|~TCwGf(g|igAY?rv7_?(=PK_?*S4oyRbYuB={A+TC5YWaBp59lgsZU(PHG+z@4Vcpdj>Y%V79f2In`TA>w`i%}FswyE-fK<?t4vAMLqdIUxUYT;D6!;csY5CGnFD&2_{nesFxMh$_%>Z{?FXi-5t!YmJiAnY=+agfENZI)1Qk0*6fj*<HtZC6><}ZsSR>)PzO_u%GA^f+NgECZzF(|EmCcH4{eNg-eXqM$p;h3GB8%7h%&%a3iCgqrG&uNqfDRZ#tI4`_x;h?_xZuMaKhvD~Lf=N6EZ(oe!ol9TFJs7|(JP7A!;4h<hy=Uz902pTO=(Wmoz8I&fY!OpZ+fM22=9)pO`N~^caLgaunnW>2-LfG80g^N$PW^A=$<8n=9e4+Hvr?@D)tHLDQdu90&5s<MLC$(V3<g~I6FwA^AE=>{tJ$!XM$zr4dgU4voPTIayaeu4*k=rDv<DW6yzR6r#rr4HJa&LK-fE67bXu3k5(;+y_wF=?ZON0>IuGHwDSJIP*6Iaw75$!^(s@D&?hU_YI$iK(ft3E9p!r!K&dUO;9n!5Upg%K%A$3WSkKL_UUB}?vaR}=|bsLuiXal=0M2BmDL=kyDTz$~v{>1<T!SThvA;JA4$yt#ERI3koI8=vN%}=I8y*2(Ro&Y)|k}Qdlm=5+=YC6%*x?>^Mm*YD@0~#Gmo~!u|<)ZTlid%cZq7CR0mr62n-Qf%!{^oYM<fza9z(^kx1CY7hHB>~jU2gwdwi#v6oANa#Zv>(67Ms4NB)NMa2(7WYBBjF-PfH4n5?=>MKc_*%`u6+e|5hKIL`@!Jz!C{D9~8^$SMRB5>UTMu{0L3C96P?<Ua>T%xKYV_N7H|}vXC^^{Wk=t!X}fhpRFuQO>*Fm#*mNId5hw0hEIA_fZ)Zmw7BQ(j*Q6YU4J9JnESlC%u^CV;0$z>F5o%4z<;l+GU>m#51WfGzE<AaPMBSItv7GPp0^DF(n<j}Xnzky7pYFzL8mZF#tgVDSXgdvj0s%6dQfla%X>IAlX|sAn}xtMJlfrxyAO5+cxv3_9?}9PktcF@4jR$TsX>78);P)KFnrU!Q&ymZpYKB4@%BTX$K0cj+dX=kM3x^UB=eI9ePKk`23!nhl~0IRZsYsz%2$1<1K5o>8F$%&hswoEwUU@p>E8De%L79hTb+nXjO!|37t3RNT%uulx{0&!hyAjKbrTKTGGCyXM^C_u4#km{Y%BFEnP0TO2XW~z73aMK%SYMRG1u3Owl3go4hQelP=a3)*P6kjx*e>VHWyGp3@OlvPXyZl&0Us&#_fGxyj^EQ(pW5>xco|%$+NXZ5J7?Txhd<BKD+?Ilv*yH;O1?V_d=70?7>tE+*Kk97vBFz6>x-FbmjI95gL*4*e@I*_6cJiC^w`mO`zsOaKo7mi#P0$5?#%!qtK<y>m?1boyK#d2U4mU{dekMJ%Svf`dgBd@CoHA7!t}b(G$IYwIG9!uOQj$@PmDfFQwa?>RY{%|J8Uk+``nE@7jTqQ$UwWF;D%~4aVqrLISRmwE~r#*i3Z8tQ&#N*nA+vF4oKUm+f`Iv<G!o&*%@|$y23}lVlv*eNOEIIao=&YcR6aV5}U-r)`DzEQiTRi&pXU`<_%_8h9G>5zjKBlhL#cgf85gVQZ8wAV<kOce?Z|i_=1Ufl9T4_Uk=H-OHScHi~dGRD{TFrp@z=-sOV`j35D8XEYKwz#6Fo0001?Xg`dAhhc8ou>$Z<#F7%d5Xu1nU>1dh5Iew|nvzT@$u#ArO-Jm0Tvt&vZPS4d0V4qp0r`#pA@ja#XI96)`l|jZ(NyE(y5{v}Md$6Yx+dylK3?bYwG#cjr-cJi0*?a)31Unxy8D~|`mrMBrfy@ibMGPUCo{h0Zru|dT~k%}-+39^7dH`9vTI@pD8fgAXp{mP`SPk}=Ay6vcc#C)OU+%k>#{X#KE8hE+ON5N=lb7u>$_~qt-kCYyTc}Ag*9S>nLrt5JKF83dO!EVl9#*3SL%YOJUhGuxYO@au`<qxq^bkj(>XAcWxEidY&@ImKt`gWBD3Un7ISf<HW>%IQ{s>SWi8qbo8fR+(RIqfI>lKHm$nPO3NEQ_Ou&Z^Da_;|GPD%{7B&~mg@74LwHlFyZBmL^aSY%G%u!C3ZB?<jfdH;7lR-5ZEOcc{jR-IRh03Z^+jeXM1lF~es_8)cS~V5l0qem}87yQGkwN1I>EuLBPPRn4CP4VK%5p|dY|Bo)uI44G+p<!HLUGAvxz>kD-DRp0t9F?*wPKpNIGLrJ&}Ku!K}?U%G!H1LYo$aoa5A+{4QYTx@<3uC1?bEOAZ4UYhT%#YnNOox0K6frRI@>SuH8JW<0*i$E(?Q-fKztDup}envIw7(3Kc#JHhikHH$LajPkXh~@#=er=>6@uaeomws1=-eL<~A)vOC15uiyKA%Us=0bX`xAB%GMeTiN&Zw|(eVS$}(-(fxba&pTHgKHg6+0(Kz?Ba_n0igT-r{qntT|F`I$?f%{Q+qn-*!;1f&2$;=%Wz772G>NED{8rYt?9{n^ll6IX*D0?$fBvuae{MR`Bf9I$ckP@@O>Hr?$L7@cw7s{L1F5-oE9>X`{O6MKCF_3jBYFO6vg+r)x4Qfo-Ny9q_cAM{YVxjj%W3sx^1dp%zkkjA%w6^MJWd)BH7C(Y0|i(p!%!}o6oA&UEGLK<l!!(ZjS9wf?Wf1UdN$3)VFRuN9+jY~o$GR;fT6UfEN<OxI-T81+4X32z06s9e7Hc@G*z{8X^8APS=?+-h>gGHT+gbuxt39_#-YKG7-@)|D3BmUBuW86U{LaM;pGArq-w}*bzNUXnRS^c;8dth6sn;GqK4#&PSxXF<0qDbMH16=G*<)VTcE@WOpK|7n8Zd4%Rj{C0mzP4xAn!TM&>t1?#6JHnQ!TVnZaDLb}*gPRo$rCdt?Vn3rwqUQPGeh0-<n09!GrFHPI-<D;ADIqe|u^!`}LXMhp%#EB%n)g~i>qBQzd7Y|aoO2QJ;Ndy0KAQ;O-QpEydg@nh~79%<I6L&~y>SSc}RR5M^wsOs9=y?pOlaZ`QUtv@;=X1ee1bgbRX>DC`V=4XGK*!k-DnsYyu*QqLNJIBYm-Q3H8^j?)S|NVEL(|@iJU4E|W(?(=<YV~t_<EG2^5|z1go$IHr_DgRTzUJb(Z`OThUjE+2%<$Y&jmQ{)OhloKGu7Dvj6AHgH~A@|82|tPAV|Yd02CGt35fD=Fqnloj?38xO4Rdu?(S+Rz_mK7EnqoD`ac&u@d)Jotlfy-1KD$F+WULrEEsOV5eyF5`^(%tBVO|?gM-w<|00<-`Fx?1O#D|El?CArmH?Eah|g5Yt`x(w7Ht5T8xqjG5p?L3GyNAfnt)Mw2SIHOJ8xEui%{OT?L8erz;hH~Qhv4SkvU^)?=?oN{TV3ZZZt~f#7S=v9B*@a6`|K)SA^6r?cjJjjYc-$M6%$!L<`k+*_IT%EIGN*oo-K%WcLv^yIMi%=O`~TH~GFYkOsuBBMP&CBEqb~@UYaK@Gj8q0bRPQ8xDI%pMp#eUz*?ugy%l;fUkq9X2TLJc|&HgIj5N+uBNU{voQh<4!X+8LJ;otf50bYdPPJ3hxuOs7bbrmv{w&EjSJ$@&7>ZLZpUh}`B2Du8RodeK~+E4la>AgI#w!S)t=FrlN#CP1)vNKWa2))2)iQUnU`d%_}_?#1UzKAZHyu=?bE9hIT+$>ZR@F*-&$;GVZEt$A)XI_&6UslW)JLW0fIXZ&)kBd>2P)QxF=q&;MSxkW+*ftHEjAHj$mYo>OeyK8+iJpQ%-8dxNYwcNBZCl1Sh~--bJ6&T?t_E=afPsU)o7AG4n}pcQSJTrmk_(bPcDVe6Y-6%;;=6loV47tQDt3l1j+I>Zk~qqzr~nK$Hu^%EM>2DA#&Jr%QySGTtQpFsddVr&r{{F*lv~Y$y^6lofUjKB%(4-m%qS*V3Nj9&Row_sbVrwW0m{2SF4=@HzYpWpE%!B2#BT+&)1yQDe7L7esbo^nJF;-Vbd)mVC%{h)Dllg^IlkyU(g6S~ftOkaWozx63#|0o~-Dvyg$V!YAEQ#u)yS03|R9?pui2uS??+qE3o@S}9hO+qrYDTR5*iv`$=~wJ&9Q`4&AS+Rkx#&~k*^=TarLufI;p|MY|15V!Q|KbfH?C@Rr?Bzt6*G*jdr`4P@{evJ_P=^0ds5!$%$Kq#q?w8(%2J12L$mvF?wI}qyQp^7t1Mg}RDV}x+2S<p&mOdvyhk?SHXgcT0iq2pc_X#)-I05-*#F?%n!g+$aRvSzxG4VAlI-m#Kgm|~0GohUR_!xB>zD<mc|rpoKY#*`!TOLA2R9r=$?JwhYH355sYghPTqrVLg}+(>x!5`~;ZU5KZ;3@NT&ZcBZ`L3zn+C&JlX*4nmE%HfF+G)E$mA}HyNPpVY|b9zVyMfXFh`&PzN1PA!dtZ%|jDO6<bmPuJd{S)Oo3*}sV2+SCFokjw{2mM0yK_6z9@_AOshvmsk=ht-4j<<Q|L*GCM9NEOq*)!t~Y5kx(^@;X0JkD!qdPb8{Yav8ByTQp>z+zmFiZqYv+$p-vj?&fMgjA9)@fGWnITRqgvPdd8YGI3C1A*|30VH^d(OH)Bi-HCWAcR#a2Q3bAX9oea)xZ5r%h&<BKx!K@t-6}hE(|WKfqC@L^m!x;m`dS<v$H+XHl64iYGF@Qzhw8uwR>CcGc>$`JthvBzQ%Cc|AYV+N9(r9X)FK=<vLF!&YKoNl!dD+6dH@q*<pa|Jsmt_(pFYN?|-@Htg8&WQEp|LZ4>i=p>IV(<s8r26eKFwSCj&Qm`6y4#uAP2AV`?o$h9ywGEIYPBE(3A>v^=YNYo(b@r)pM^>J-^nUP-<C+eSearw;q9|q_&{z>?GL-1<K#VzqpvHztp&WlHUDojHtZ(}-HvUnmNo>WpV-3Cqn%1>r3(J?o#j0+yF!k~>SXuUi+WWg$bdO!L+KOlLS88YXk7y+6!xe|<RsgKJ_=TVcAl}hW<kkjTLet|>ER@n_eVmOQc0==;n_(J*9Jc#^@`A(2`9?mZ#BkL;V<$%z6<qwx!a4zY}|J&8{9^o#v^Bnc<O6bhRC*xudP?fs&rHCY6Fn@=Dcy`M)FVRu$0_Zuxi-G|bvk4_oa(=HbSq`+cDNu9k9wvjgc=WZI#49yWN{v}&063hhcj;~G`e6mTy(JVK5eHZKjl}zod8ixx_P#qn^$AY)$u70+ur&@M;MWPktA@NQ?scSF=O{oG79CVKC9gty2*~;-my9qmFEYoqb);%tMu{p`B**{v4*+;N&lY}EpDqH<QRq?re41Rmdjybw%%#=vdVf3|aw5(tlEqd}yJ*16e6f2Ee*!H|?@+zaiedVJQ$3<E(s*l^q#_Tre%S=0ET@GsT@Q?$Vhd>jij(f>vv{LG=V^l<318o}pj5&EWy=G>yp%<F3|#UI!!F{+kMi`MCP%(cvqMrWYdHVm0AM$nN0B#}vJre))Ts*#89SS!1ZTFT%sX^8aqLLVX1c*4)#>j#TrwD{GJtiI*q!w<GyMAi5G}7RWsj9Kpu@?8O!|QP;6B(D&uzVAiXIF&N<vG8xd<=+C@*I>-;>MxEqDw*+l=y;jeu!e_pr;_cm-v@(o_w5R<+8bIZi=uQWC08?|fcB-t%F+73FeZH=GxJJHw?HB*}XvY1-~42)>2O4iUIP$CWRQWe=bDb|~A6vPpS#3&7-LJR(_PFm?`6Wk8ki9j`L{zKhe1XsWPMp!hgQ+Rp1LdV5@=#Ni@Yhj)DerfOIvuxl7Sx2nCB3W+~yZwFq=BYS^*%OJd!(gDop{5$Z$gh8?QEjJ0hx2#@YayKJ+DY7>&$f>A?Bz*1g_$eXC41s((z8>~3IA;{Q$4A$7_ziA)U*EcNU}Nohbr4ng)%+175{6p`bpyJq##w#ZAtvjzELrQ+NbJ1^rhs_X5J=$OMy;QqgK4S)r41fJw1ZQ;!eqrE(H6X?0uJs8#2$1KBk1SaTid`<{u~{?_!f{c4+JZbu6DLeVuT4TL?p3!Q!u-s)mZmLlM{!Ou)R@Q@e=!UTzPbDxpp6*`@GXuJ&s_t{W+U_kSy2@rohtd*rLqfdkHR?Y{w8jvV0T)nEs);ww@tNIgF>G^(?xtPV|zWid6R`4)!4x+XIc&lY2`2<JH_C)Sm2^`_zbw#miC<3>B&!R7<~(?XAg54E|6#XslY5Re|%TX8%YT+`bC^1Zx=auR{P^qj@Ai9qHf)tTYDIkDIJy8z@!^Q_iUS`57d)XTSi7U$YUgCe_n>Kzkuqz-R0B;b31juz3|iu@vzEtmwVqdi$+MPkwfMS?^P$tjW3*Ffq+Z3Zp@!RYDOiN&xS3(W)oT?M)DUj9$z3#CExt5K8Jp+qnV3Gb$nm<2FRR2J)E|W|VSMijFq?MG+d8ofm8j5VJX9aiPWNFZk`TZXs-BA~soro+o`gU}3dh={fwPd}UySmjCoE8kg6)t=zR_6s`Y<EGL;xkj{u3-QU)sc;jkdB)&93_`qgGqUag=rsNao$7k8%oo*m>QxbZ$4dasg2ax|2h8#u8VK#KfY3xJ(?d&TY^GQK87LAFYp>x$4sn}d0qKhS;!NMoRsiP2#zJ*IaYND&cDwDu1&7uu&FdJ2)Lg=sqYAogi%D>A!=1w;#lJUvkF1TY{s1q9~Z5@%<28Bnqft@4dT6%Z)l)E++9;gkx0oH)rs5`(@6+Y#^YBqCGP@C<l=P#p(kmm-dO{r?Zmaf*u=67J0#;}p348o?7*b5AaVhf`4n<;!&CQ5<;P7I9GA{I_xd+5hCom+rf;oetxFnlnzbc#>rtx1OzinJh)@Uv?+8BAl0bivg~JOXWV8}p#ye$m48tv8MYs?SjqT9Z+S-Mg<w0J6M^@ogqxY;f3VD~h44)*qWjyg0qPAb(IQ1Bn-yUTpGm$^+EVkw@$dx633m_d}esg91ceh262KMy%@D5aUaGWORWTgF$=wRfd_tgn_>z-YDv%a__qoCBx7X*=_9Hr$N+U;NtkYH-Q?lpVr`jR>f-0#ot?5LN|R}Rz=sZJq}4=38bNohb&Dy&o9)Coi&2YyUlSxR5oW33?b2-UJ`ZM4jF>N`v9jWAa8F>t@7AjbXK6oZzi~RWhKQUUNB|@6l6}^CCd!CFo|!Ga7$FoNBAJ8LgOV@s}dU%$DBg<q%fL7-@8cbcv<);xxx_EQ%*ihq)nzugFZFO#0CPF5eI@a%<iL!&po^B25Z`gMvnD|K+v<i@t`naF_5O)aaj&IOe4E=KP*j+|3y?R*T}at6}?In*108HI|?ZE{<ddfMK*C*aD2Z}yoR62hvcvEa;m!fnw6xIIKxKLfjJqsq^B=mIy5U^3;{lnnSZ8ISZ;e12}z>>r!aG}Pk#TlhKF_Rfk^c}u_8!IO{Z5*0#?lukXFZm8}P|1Ro@eSknu{*=(Pw%ppQEoe?;QQ4uVocI|W#=rhDnBw=4w9_|YduQx`%_v~TGEccG?z^6T$gR4Kj7*e!&@$Y79)nEyLQu|QbSd0Qo{mBB3?uYsWM>9gYQg+_hAKr0%s7-z?0NBi=G>rT16AJ|0@%_)g)nl^T%FftOzVPE4X9R#+T140RpaAm!AL_x+dhuk3<kV+O%3XyEQHvvA_fXUZT(CQC6vJ8;f(<Z99kxg&uMjHtL&4KQv9)ZNf;~6kD>%Py_&6|`lKz~|ucxlS&JJ2<VJa(`Qj4_kfWQG-MIg&+<2fFg*RVoO-zS1PH8e0L2Aiu*S_4!;HlLu5W@$^#879Sh@B<$Q#Xc{L$fmD;TT8C9L>Gz@pF$9(|Ny+_;i+>OI*5K+&xxNq0kf{VrP~h@<In?ccm0PQK@)oeT&EN8<@f3?wVxSVTLbOnl&0Ovh<n}YPM{YE&T@u}^V#}oU;#6K?ffzGsY8FoMX73BzrCqA+Py+&9$^!QMS8PApT99J-->|jRify@IKjiwO>nGU9M0;4rbBQ6*PJ?`Ti@|4X69##GY}!8|KM^I|3*uO5C5C*q&h|=#5<)jfBRtxU&*_*sVo9wRsh5Z{XykUHfxD=nx<OIW*cyhu*yy5^%55oJ^l?`nhCgj^NHkjCg1UluYOJ7$a$bB3mQkWj>IH2vgO`#MWp}-rdkdoMUbuIK@SX-=p=pEf)=v|OyyoYo@~avs{N^mU5bl934!x}wIQm~lx~7@t5zyh8+*pmUZULTJhvtW=ktL=vwlcg7veJ3BLH!4D2P2stsmfrI(WN)=s!8Cn97LsEb^KYnncaL+Nxb&6Djv%|G)G`pT;(AyH)Xzv%499oQAw-ufpUU$!fOLT!GmJf67pf2?|a=!XF|Yyc4f9d0^S?_!5;`C^BCR2xv{neVy`flk;E7AYlcbx_otj8`?yb@hB<xOET35y-QT<e{R4+9=gr}Th?K<?oF-a;`$U48bw3jnnZgCBV^z$iRMSP9{pSBai(tR;y>_?=S}oSsqeXE^fT^-a!CM(;2au>~`$zfcl%i%x=hSO%TGK>H1?)!Bz|@L+ba3dpiadgtf?;X`yfQwDhpORK91iTwUeA4)19`!L=I%+IQ869Ht#G3$>TcFA>VzF)+FbQ^!mei@$!J3;_k?bvuv2F0KBBjVpoACpSCwVuGh~{E@Np7!RBI?j#Dc*5a-3RDU05}&@<ooO-LSzb6Y}RX(hw{5iD9GU7}nNfb!8WhaFRbqA%0PH!LWg@+$4X!{tWvoM#GBtsA0RK7hw>(9{8#y6Hrqk%F2`5TOt#_y?p;+8GP*gf`uR-AXG-fYX1yzY?Lp9iHn3<r?n$1b3?A+B}2=P2&1Ag3ph7$v&8OJgw__Dap#os<dQqLSaLsgi9WhhsEbK^AFNkU&!%rjf-oRnL0^J2BbN_MYP<F-pdvr!G2{(l18p_7K0V3W-0sSGS|H-sWtw}wj@Pig<n{)cQF9$>)z-aPpkyJa<Pah7G_o-%5|Dbd)N54t+LtIJu@G{^%;tMwHK^rvw&wbU`5L96;HMnaRgRCXPvzHGUYBU1i=A6?E(W<KNC**+dyYoyyF1*2>PP38(kA$9@dU^z@CTY`i?FY@Ol7h4gYlViT?-j6sF3nso4)B(kfcr02djH=BT7p>ils<#^yU<{;i74Zu#R(0NF;5qXu3s{<Nr3_PIHb(QuW+{17`Ykce{CBq3iE&8#ZTBV7Gro9<tu{lsV>pT09eKnjIC+FxBA<Ld9?VClP0N%frkg<9gV|KWU;q^9vrISVNgWWR*7)3YUZ_cy=o;Qp_MqSqE&6K}E=EA5h1au4><Ku3~3b?CHTmxHyM;eiVFd9S%@$>ggM->mM9;n1J5uLtzRqR#v`XNd`24zw4Y?I=9QEU(X6%p?sN3PnqE(7qgw}K^l<ut;K&q!p*-|$`*RqB0ly!C$LNvLXs)n%EdX(B;U40FC-A(-Dcj4(07`SzP@&cJfrJu-yFgb=c3<^TEsTb85>b|p3w7*k276jA_Ge^d)D2_rn=xY>^oJVbMuf5`^k8SZLvGcK5rt0;;?&ei2}hqiD{xBqNal3v7FQ8m{O|0Ah>mKPfi#WoSHy$aLeS{6id|YMxeAn{Ea>v0gjq79b0bXk6P}Tdv{Q9t1n6(L@!RJ*~2;3kYjMC18Xewj<KJnv)w0AYB<m!K`Iwa=2&Ih+esUC>W}X?xrScQ+AJ5_v}9}_&k84!?|97RY{QfV$U;<SE0J|XD(=GU2?V!;Uo`1?0j%jlzR(-qKaD`j2hcvOf>LhjTs-b2XUmKq7zZ=Pnhqm2dgz2#ErK;2L$Bt3LW&{4hBfp|V0IJ&&J9j#fqCNzR{_(b0s6*{N}y;Le26`i9dGgB?yDF~(=iyRY}Vvic6KAjV7{mHZs`hTRn-KMh}R|$5ZxYFqL{Bi>AdHO<60=x%jsv{at)Gsl8YsIOwKd$fmuVscse}!A~^i2ZC**sY!#Nk2IRp$YLYyUU-5@64G7Lk8h&*&b%iVoL>GY8fLe~$L|76pR~jCk?*$1)nM^1yxWBFRe}w)y`9Ddy3TOk+G2#9!vMa5iRgl^!wOwd&Y37Kb{t*>HaLTJ7mtf;)N-pQBq2a~VDTjA}ltdw}i)`CcmAo&YaTW7uoaPyCgJe%UK@NJiW{nioA5(<KjUD0zlT6;pkKU2&AA+o(o9;{JHA=95u^OXlFoUeM>Sb#Os=Z4De`7_*F)-wD-=$A~c=~JCF9+i!GYX0><oX?!Ab7@f62utxHw4=2p1mc#Nk_-~v}RMMk0M%`S8*CDa}~Bokl&1meYFS+9H_M@b>Vn2jyCO<Wz_W5J?PA<)zVb^KpDOEy~XX=*0@RZ8uN;&b>pnJ-`T~vCuA|Ygof3I@G7)so<*#?e@|vb<LD+QFzdSgDzB&@UET&E4E|P<Q?0x>wrMI*1KFBd(zzjFk&1MC%emC80x}QTGf!ig3F1FHgUD@hQE^~r^jR&`05!kIN6NVb?I#qL2N`(P3~!9MZBww&o;QG7E&0vrQVlGITg2Q5gxd~u*YVt7)wvs%b;wr9s;yaN+>s3lwMgvDe`x_`@K`hGc(?-nXSc*U=O-Pj@2h~cAp{iviA+_w^Cd+rj>h`u^sJb%adEiWXF)AH!OeEHLCbS=Jy@{pA_|s*{}OpE0~O$!;zPH9!J3rzRiRv90-%@JvpikJZmY8g$j+IGG?~$b@+p!jw*#19a188%X`oeL9Ge}mOrZ}NDW7G;Go2LjnP@a=83J8qY5IBWk}up#{poNmZ^5_g+sULg!g$d2f52(YP5qXnN>7Qt?O^?97FxzOfrzV-^(fyzcLI1ab>_Y&fg1u+E(t^yMNj0x19%<Ll8&Cw<18(YsMtDQ{Py#Y<i90~#m|`JGn#!GFkRlW_fT}~AZ;FaeMk-G#*)`fAPckbiqJ6;YTZyF?s4q%+>-tfm=f&68TauT<hL=Ru;gX7WAjbhyoQ?RSa3D-1<PFR^!QK{a@f${{gye%ANL~{ldXh%-Lzjwg&oVAwAQj6;kQa~1rrx9WPyDOq)1nEgdxMFPS&!vwX+u3qZX)X+9^*-mX7^6E56IH>Fiq5R5;=Uga;AN++l;aO%X0uV3QEH96f*?fJ#n|MHBYxhMMZ~K&-?Ef`ljqpALOq;m~4tq0A#j%mye4C@+!}xvj2uRa4%ZvP|F}jRqv8vJWQ}Q_xB@E+T%I$zi3HVUAqRDOo<s^!GrUgS0*Z*POPhbaoVa7;1jSa{N-v@tSh~-KHQ2+6}Z?vzj`H$ylIS$B2$4aGl&LjezCmW)DZeLKlRLo*KG|S*SBKg_l!~T3L$~n_9RaSoS3gM^v;6Sl(Mll+)Tri4R7ra<-<yBkJ-7uHK=1@tfv70ek=!(v#L-g`VdGq$olt>v%1rHbbS}ezkslhXV)<5>W0!STy_%B5g&wrCy)2i-H<vEPFFM{*5w%4pT-&RaPArtlJU1v5aH1o5chcf?gr?euG*BQPypImk4sQH+KZ$qnA>Iof2CNAzE@CStgnkOz)~coI&oTczw05&H%~7kjv&wR3cz7y#9<V<~hzQ@wb5oST}?<^YVh>F1@T=#Et6r07RkNaHqLier#$7A4Nz}3AEN&yGOtK!SyPby|}hFQ{)BX1+EFU<^f0lUVgdCzst7)JU!)VHli}uJZJ%lN<W63E5w11iKr{<L;y`ta|2|XqDgVZSw!<Y6`sygBz7^D)>!ctZvGxWc``Cu<}QezLjlx>i<adsf@KN__}z8tm)J%l3T#*uG3%$USW}<OUdp%FTH;`%Wu$L#KHRl{TTs5|7_koz@H3Zu@%WzV5H9#n#$I-d3B<?D@C^(o*tAoB7@qRzB>1fHk5l^LNQOMAq2-ajiBY9#fK4?QUP+^Kd;d!VE(Q{RgfZ-Y|3dg5VJ;KfL0Ts$v8K`gJ2&t|jxxceA*?pEqf$Y=x*l-6BVfF-G44oifc>z!igO=D==!1bQs{SX%jeql!H8044q<KTi!cJtUU}lv^4(iKe0)rHC)q|EB|g{9ec|{oT5gJPF=4^)@zqtWzoAJvZOW8%Bhq)`AwA+31F=oKJ0JXFeM-eV(CUs1>}{T|ER%8a!JBqkfX~hGun!6eDtbpeR>Gv%;c{{%(gM(tDHnj+Nt-1v%4!rp({n;BnX=plD>1mUg@1co!`xMM`nKbWM;hM`9Sy7_gEC7s|CY5;sr}*mT&vJKu@qz<!32na1e6c@Ov@yK?Jh5;Q!6V4|8n+UI^MCXXb~pP*O2s%0PW)%IcE@18?*_=87AGXpxB-&uJ|Uk;<jL4Iu6j3sbKkm4CK3&w66J{sj=%7XZhfIRS>===q!pdl*lzdGL<!ZV^U3fHx!H013&XzC1lG@TkvjHzo1>NBC9fiz*1W^HruVV)=q+G<6%yrCZhmhGYUlCXde_+482`L=6WYCbLQ-QHXAuohVdcnZR1sV0y{Az78N0%8s405cyc;#A)zu^+Mr-vhIy5f%715ZEz`(Reg|k8hQ%XeReWCK`TubmUKaW>cX07>e}=hF=ruTc>$aL}POCOeQoxD^MlC=Aod*ABZH~-jMa3%(Di#`bDMYrLc9Jfa^C6O&Cy*p=@VK)+5@T{@0FXHvKzTj<G3d4}(f`Us<IF%79@Te7G7PA@;7;EI2!?p&G~F27CamvbBWVPo<C7e)Jt<QPyr<s1mz$bN7Ar|8y(6?t>@q-1?&08DLxxoioL;9a2ZPqRBPzb%)V71A=Z6>9CkdH*;?u4fx!%WR|8wviriLOkB-k$4C)67ng)qV#@hvo6l9;vp(=QW+TsqtqZX(#x2@yV;fRey6d`N589fRybrzyB+75J;4zR%DHd_XZ;6pn<AsGmpe)unVG1D=5Pa&u*1g3(9uxJrUwfOi3g(Au}P91sAoP2&6$n9JHr6X+7co3w@lu`F167#^+MkL8glek32LchCkt?F7wa1%Yt9!dJ*L#5FL_bD0C775iU*|DXQtyAP@s`bthqdkHjiNFd$nda<fz7HUYya?W3d(p~=76>~h77%qxD!~j#KaQBq;K`fGxA*x{pEkg|*Om&l(@Nos*7$4go!sdyqEW!wjfK>Hp(Ifsa>M^;qTXABF@Ei;IL@mKod#D?veuaSQeIWQ0<8g6&z?cLr6pc|YU`N5vveK`YzCb^A_43+W1W5HaxCt+OT882D<avAcJ*G1W6Y$6Q1l>9JSUItbf1Xv^JC_t`rUYWx?RPZf)YXs5XBYL!7^9&&Ya0{3nAtsB(%<$Qt#c81wt?Dtn9OJmmDj8yY-1vNX}ybF0Gr4{hvXwTuFB<4NRK4sY}Y<-9bg68mK)L~$lb0|d=+J0xCBg;##oNfyfQ$iX<8Honvx6rfx5LdmNXT$YleT!(eSDEt8?>0oMgwlIKzVNG6F=GCjhEXM3WqH<ZQXEb^BopTN(FNx9>5X)2M_mdG?V9$sB!WTiPskhfnsKaXzFh??o@>sT%d;j4FyDfFKoTOOlJyvMZOuvk}ua?RtUDQfZ%POO{%ZXIaeRe+d_6C^oP<;9AhkLvJnFLUl*CWzl8BW8dLvHd_f&ZY^X1EulIFbmap&59KjN;7o?N4e&{DQRos47UhKItdJ1}mV&DRmGcC?VHySe4|a>XMvUrS)j4#nTHg91#sN@o3$5&(k>8t*nmpQxVT`c|GcP3r@&XzI)K1u(Zmr9!f~4t8ChRcFb)H3%8*4`QUjCpalaFL3UMIe5C`i{r#rAfViGvsSBl7w^i)v^}r<L6r>z%0ZQf%fLB{eCzxeik=^DK*!OyR90a5V7ZlZ`ky+~tsdBW~F5h)JN(FfqWiacw7Mu+(2R&MLd(K2XMyTAO-7UV%xvWko>U4+t(S&@^9$_K3XM+|zqn*mRzjr5=Poy497^*Rvgrt>){XY*s74QBGxdbo$ClAE?ve=7T^WH$k8Xs&xO`uKn0X&9B!3J?eg5kT&1HqxB~#6Myh@#?$jFTLj6}%6O<sU$wK&o4K9~Snlm;<h@WA7Yn8$Y#aEDCYsN>BNb0JT~C%(WZ(jK`*?7${{k+cFME1@OtyW%Z=apjO0gqNo5&YKGW0?uGcnP$)8We@fhUs-rb|ukPNvFs;ly$gp{0?8B!JHN)I={T0x^1g$a6@nmvo48oF3t10msWBlSeuz3NybQ8?bL?0w-1`H1Q@hLfqV<OsF+N)8xbPbkPH#Fpc5d#Z^d2Tn8gaF8drS_U$y7?G@*<e2CSF)Bb<i(x+cOz2T{h)1<o8OO(0L9T)l|p;S^Kt_gun?&MB78x0`flTi*ZO_K(u$pbIK#)d_OYpT2A;n=8DM41ExJz&6KlGq$fG27xOwxc(D)C7|NG+!!-%CZ-{^rQk-bZiPpJ!ygrUgr$8>Go)oHO6IXVH8%Dgw;ku|FZH*JiR6adOcK$gb5ARy`4^WFLaazZLJ>nVdA0UeXJ59SU9<0OK9EYu!Q9IW)+$iNm1xS8VzNH$&30mWgJmU;X?$i(czQvV}uWBluR~v<7V7xA*8xhM@FTvL+XyZnE=4KOmMju_D(0lb@%oQTKG_bwjn|Gh}LVd_TU~h1&OInlGZX8$z(K5(=<&J8bC~w$E6_Ao(Rt4sc4ul=RXMi&u_4u28RjlK*gh>SeN`m#lTlNu^Wl46DuXO`a@8d4_hJ`@DjcRYy&o;!+xkguXpDFMSg9t*ak!!51kIQQU`Ekowfn1ky1K)D!>C80vTtWz0NpZR^5$R0tv2l!6Jcs6;l?6#X+%Zr6;6H#vFmdMr9)h$EU-(@InvM)9OHtMHCbh6I4~<em)<r?(4`NLnyFBAxMEZ#jTL3+HxI^3Z&S1NsLavFiNBKM1CF`Cst|kf>_j*S9P=~)E6pF#bWAKoKd8b!od|yIH)Q(h>$ODS{&*zcEM_){5$@oaL^MDx`G4u7^k8%Q#Dh0GbYlvI&-_@mGK->3oUTS!C(SVLAlvO3Y)&QJ*%5nrSF+fcDWyuE6N4p@>Zp6DBMJ#283Hnn^1pmG}tZC!eOyEj}{C19Gzd~-Gp9`GCX8c_trGFF!0N`r_l^~?p`3g4bdAJy*rYHy(*?lmQ4G6rExx1-J4E%;kTUL=f{W1l@d!i-|~4)x4c%?#)Pmtbj;Ggz^J${mxhWWDN}S;kgoM&bQgqt-st){`?t+btWPXcc&T8_rzD@)W3^|4#3%h&VWsa?@#kBgz7l6|(iwIBlS!Q!<;3XhrxW@>ui8(sj#laSy9b3i`hQU)YP*?ikPY_Qn!0m?JNSjKmVD`S*v7eal<y8L7=jAOE}f&49xIg4x<fgmwCrC!B}OBC870&xCh@~}xM3K3d`VRn9+4^LRNv~y3Ms3v`wkl=)l*h?4^L(FY01e_QY#yKYiKSIQbrU?Mf?b=jkVdhYOy%D0XIgkzVwmwyqk{(Q+|m<gYC@1lZFYss{9BYON=7r>Jn;YecNv#Z!DeGrj_M&UD!`p0)^g}qby_dV?4sx+_^bU(6n$c<tC-iPG>>ZqM<-QYU51kctrffaA>a|$Ia!GM#=0ExO`EHR>st1P#>uzWO#ob!Bzd|$&d9At<tpWeg0$l2lBzZPu20Bu=>xH{<-fkkPb)n*RlE*YBZ7(!!EC1soN`7Y*w$=bhk~b$4PCp5|bD9@7Pt}-(Hlyoz&8L$%sWMsg*vOq|+)Nd+WAVDxI==l-SR!MyCN312LCJ;H7`&g_sCHXJKi%x=M$d3b*R4sCPM^12NU}uqUx0zQ?CmZ<vfpiNvbqiP;N#$^SPvW@GI5>eff5Y^~3$zGOPk3!C)U31+SA%cFddvG$Z-ZHzWDr5HA`4>r2S#)HE<Tn(>MQsdd;w7yvlKOv~RuAa7DZ)yM4R5m<xof?^R$pSeX#z+t&0a7#+v{MW+1`I@^Np?11ODv^LV@h+TIrlt+14pr^3>@pf>22{wup4<yCxg{e#Swb|H3&a`93MnkslDFKT<qvAT2xFR%J^R;g%!HrZB7XuH*-Ci%>6ix&(-Kij(Njju|)+{seB4eLgG$N^pg9_G-4rgrbg34-pHr{MDuOX5PdbIuU=v408l8Xw%6OcTgB`avn86Lo8j(g8`{-IoDNHrOZCwfEk!1U)X|^jd$kQ`)R}sUSPa+G8WR;5qqPy_Xcbz=1BHkN9-~TyKjffhmLbuoW<(;blMxDO9Sa?@@SSI&X`Kp(3)-|ph9wGZ8f3X5kVEL*kf?Iq2INMZuX_JK6@B?(uU?2_tXQORQhuS1N?Mi0VyQi8?+MhO6v?;XHr&EjnCt=5$|7Mbjj8|wqH1-m5T>fEP^Q9E*%Mi$2h>A<a4)aoCwg$<cdJ=en=38!TWGgXZ>Zzr{Lq6@LI$DgzaoUWp^yd8gwNQdAQ;Mtnkf_t2vdP3bOeN{R{?~oqC+?yh!Qz;$e}?Fk|>0M0D?(Fh(diu7D@#Ba3uWZPfO4T0|<1fd$VZWtWx%7tY5{}%cPH$A1N!XI)fiKnsDmK<&NatDyTNm1&L<nLNX8z>~Lx>7Z3=<pm<5r<qQmre~)?>T5jEE&^odUU*l{XsBN3;Xx~h6B(2KZabrU$xE7sJM!6gc2D2C0wvC!u%(SZEGM$>{nDhRd=Imvg5T#if{Ys;(#~ut9UpGfjq!MnB3HM3hEL0H@7Dq&cC30_qs_-J-r+mmjW#-+Dd+nJ30GSFx(F^T-yY9vt<a&>^X7z=aBh-fzi7KxvqRPfusxkUw@OtXEfkcE4o!D0zF}J=+pYfXRHAX3=yynGc10yl)irz1&eM|i#21a8s`Z8Af*kh6g4m8e6sn;26jn|dd=e(xG?%RvnkF?&)v5C<cZLIXGlz!>;(`T%h+dF5Ka!x5P>n^V=Vo|z%EYesl{pc5d;nTlXioK04>-)4n|MKXw#uzKTH2$fz7?tmry)2boEoLjNA1`}Fn{k2Bi_3cK<$lG-D7BJWY*NgBT8d#bexw$g)kep#o-SndYU^b$6G<}#f@LBAr2!UTOXboScq++B(iMyUsLD!=Ay(L!Yq5Mh`B6OThkrkyMRLsYqN#tGTFyb>a5zj+mqCKkixKCd<)UY>rEX_9uGHNY+?fW4)bV6OR90~r1))dxqOP^?5^TBlM)R!v5nQM@YXlw~&*d<OGve9Tl6|E6kjV4gra;IVn(0Po;&9vu^Kct{A*X^jtbC3$O;SfxTvtugZd)|GQ9#_%G|Fn$yhkqMdPuWMcp=6SWm#aX7Yp8VM-h)xVrdAP&4(#ObW0Lncsi_&P&ihLgB}XQLZS3C*U2&pXstyV`H(WSii}RTiD>U?n+*zzi3xY_1*!swO`|k;^+y&bmwBUUEy5Mrd<{al9TiQ}G;JiolJQy*$GMO5n6kKMa7<bJu|V!;<CKlXdmY^g)ZN&K2n`-gOo#yCL85}5Fu_C@gr(;BJe&EV|ICg>A=(_}rPPgzCWAs0*u*t!)9RX@^yRz7aaT6>EV@FJ8RTjCn7@>>UfQdRs*NSJgXDohgVz}u6~tALOHx{I^#)y?LbPaf=MSmfq;u|5;c(7TOQ{pXIrk7zKT0_vdGO%S@0WrBtWcL?kmftTSHqS;!||#jWl8IyeUUyE;jKPh;4YYM+aEN0_s3&w;gc4;b8|l{QkI00Fid?M2w?Ky?#Baf7``xv-VIe0L#PT(Oz?}gh7L{wJMe)ET;QU!Mrq$Ke)@G%7EhP|IOD1GNu_FQt4*jhn5iim0RRA?0kc2=92^oz1oCh+7z?5#&on<|LJ5=!kmb`jB^(R^5ydhTQHCL-06+l<1_A^Ce!+m8;HhM|l|U6?)%kD97(({zcXT4t+C$S_Fs8`diy+ki|BM;U0nLxK{)ZVHDMU(5vT&9i*&*9|?x+ahxs8J;h;kR;m_>`~ecIpN%^+=)?t~Zv+Df?BGsYygme{e#_03Aa!G+39>Q7gA=eiQi=qT$aKl8J-Y5l&Qb&o1MvOxp-(<nFRNrsF4KJ=|{Hx-iGd5ta-_%Lgu33FJGZw|0L!4p3xD7Gob0^Gt+#`#*JN@mze4XBvR$<fr`*Ci?|Fakdy2}0s+<(ugUY1-2*NyR!c3pb_pe=_JTBDYbUlv_TDM}M)~rC4h>>pL=`31W&W0tLTyC<p!|d_w$TZ~muSJr=8Y+wYp;PR{rk<11n}#BCs^3~GB794xxLDBPxjsxwEsa(B-vs$`cti<kHe$<|!!i$3@oX`S{Pz`D7_dzIe46oQVT0(5bcNC%&PNN8_XK=)tHI2Ylirt9|@0Jy!CGL_1V2w>Y0%JtYUX9y6RnHM^q9JYSus4HrvSFQ**%psX)S?j)B=S1h1au|FL93a*PwMQG>US7>(=8)lU48Z!L`rO*i*1G4kTlF-Fqikl~HYKiV)eW)Dfv*~JA(xr<M&@f_%DHG@s24^qiI2f@On~ARX=I|m6qdLaM+-g<2R!(3s+%<A=pd5VKokO;gdb2o%wrXK-%W*~!2f*F8(O6SBMAc(A99wj12WK3Lj|gQH0(HdMgO61*FBng3c8aIto@4a8a@_uZP|SiBu<mzZLFJL+t(g5qNPrw(q)m>qzt2?WwvDc`7;jjD=n4FhOF$fXn!L=E`yL=<YDMyZGvkiGEBAsxxT~m;fF4j3lpGX)j}j{HyTN_;Yb+Sl^R5|(T#b1PMOh2N7*8+IM_kL=dh6iNFdT^6i$;l*ITJzM(_z{$S^@&dlL&`gG?<?9VfDY-oBEZoJFcZoUy>Bo;mt8r{jm=7dBD6M61}az4|sMbv)4v|DM;Fo+w|FqM^BtuV2%Xw8AXxrbm<uETr@Q0n8oN0yYkVSaX7(WXyRuai^b1eb6kC$FQM!3@ZcNuI?h#$8yuu2JA|qEWWo)_u&B;>ekpihy0nYc;-q$1*OFy;8b`v*BO-FLx*)-A=)&p%{RYSQR#B|(?%NzO*FyF26~b`5f<1I-3t6!^AlIX;cVk_iaeqG7z05D>{fRv353ffx{(+fVRi{gQOJ;&Z#3mjv?vHx@UlAxvY5&T!!LYwL{VG+De&aUU~>gSp&}B^wNXcpHX$I{pz(Ia5yHDGHU!@&!*=&YSixs{C|p)k0NYc4@NF3bbE?1(+6Od|t)z*pCcv5;ZxBVdhJ2qeo9vi86Vl`pI?<HeiKXYOa%T`sq96fFhq8`0M>;YOr?g62!CzrP8$>psr7s)WA-Jo2;Zog--F4q%t$0J9w)TQlG5_(iA?<BP&}a9LGQ%*#VeL`bP5t8*SjW8DMbKNnJx2Isd+vG;+@0;9MdN{-l7BQr4mhfr%nX%=j4Fyp#`x0X(uNauWG2CwB?iqpR&#B6HB18S#l4YDLN+CPCR3(lF1}xqtYaP(C|1%Yh%bKwmd54{ss$C)Y{6&<=ui;<C&@7TFa@p7w+4yQA6P(|_mOxPKgr&Uj)EBOIb(W_ZtNceMQopiL#qZl@p6-4bCay9Y4>?wKg@wDiC|#r+kbF!$0;89X1;yBL)K9rqWo<~EOk5knjL4E)8e$@#VkPV+B)e)%rDV|5R8d!!3W*cx7f++AsT6ek(%8=E|uo}HQ1M7t-#76LNo}^>?Zkb1s4t=n73Ia1-NHYWBW!y<Lm{osM)-i1od4@b)<6!L#m^KaA(;Mkh`&(FZ3oh32-8370r&KrJFYmB{`d3{_i<|EctZ;KNv&#4pFy{&#=SV(0%aTj9$lohLJBZVJa;3qT&Mw59#tub%`>;lS6Hb%j*5(8SP55#41i^+Zkh%Nd-~1?a3MhVo?qI7828!w$UXn>rQKJAaJy8=xyP5IFK>OY3Yu@?ZwpJ$2w&!e@6t0sm=UKup|sCFsNf`97}JBHF+i!%}?VcmH!O`zBy{$zZPf=={}**tKM}Ou??s?M%P8n_QoN+PqKX2q`C66k=ba0qSYO|Z;2HH2OtoOEZUS|%MKO*IupasrNTrp$Y!G22fnKxnr+HsP5wZ?<lzqUzFpwGKQh|oLKD#@2(Bn#y&;pbrj#N=%1I3LXry9H36=64q6I81-7b7(=BXqu#!=!ZgM-CgXYLjf^rtk|MlnHy=pCxK=e#9dUJTUrH1?mAX{RYrDq>CFu9rpe#ChXwkN<&<xxG>sEci<`oA(UUa19GLh<p|F3bCIeZ^51@^TG1;0u&tLhiu~Qs(&jvP(^5b{_JfgtkM13c}u^<j!5*%n~v?q=|&t^6|RTE+eOK*(6X0?`zU!isuqe0q5=|h8@sg$4YdaQSIz!5vV?Ryuj3CKQsS_E!KFiz`S1x}CI%-0auGTZkTCb*$f9<)PeRL(qA%tZzGpT3eCFYTume++WtgdX5-cFiJibz9%>tyPs*+ULWNE}vA<12_-x>=e<A1`zpRKe_KC$GSyt`$Y98SQ%PPOBd#&D;|0s-1WoW<~V3{_Q_0JL9>BBF;d4UEr>F^+1hPVXZ}rn#GQD?JW-weHUiKzl%Sf{n+u|HEO!P8Q~QSyP0(x?8;`K_ek^nKtn$S0Gw_a99Eh5;+|!q6V@Te9gboW8|Q_N(>EaH|&y?G-{C=6-(F<W!yiCcaAnmEV*}C!`s*s7p+jFs&x?(8GC|MGX7*AD!U0^18#RADToqc{ZSa&eKv<=J+O8Dyo_>P<Acr(KbV#&^)_Vu64De!n$AC!;3$Nv^zgKaErU@a?m+7+QNTAimAq>}NK?XVfq<}Lu?=Se15vrHD0PQA{|Z-(O{@gF$i*uT<;?_=k<&o^^dXqJrKQh~#&fO3#wlW_+9PM1GwX0D5Hi2WliPOIkZu5Oh*Um#8>|Rm<d;No{)G4?KYRJo3OO#&bPFe1VF-1wvbDmApBy@3)If`xF`kK;<;e}Mpgml_X2eDT&H&ttH2TtL9fA_zRDE~lN?0oCT>eFMMSE!=)!dAsK3a|W0s_^Fs~$(x5x{($3;J;`xBl@oXK_wQ+(OV_X~M%q`2sPu*Ip2q$~-9K6&V!tO`iF|f0VAy)b^p^VSAc0kZal9ftgg*TKEK*Jotz>A)TtHw#yk=6t=$)1GzWDuXB^nInzZzvAJ|3sozoUpj<qVj!RjH=bHl}aW|*;xL^Q31ajH1R2#+UNF5~D^OLuV-*>bfT#{{7y!sFtZJ)|veygqUgi`B?3+pbBMAV|6^~WJV4S&UpoKh_IEf(=owuQ(&7>CY;4Nn#JGMOL|^BD+%GBEGS&AxD9Fr<=CUdiN{xbJ`2tke@)Yk>})_)beLTMs0d{a*t7pLp5=aX?fm*!G8rNIML<-H7r81i<c;29uD1mbZR6;!K#z2egyB+ii2=oKbeoO)f9G5zNI4{nk$1#7+y^sR$vtOOho{i%F7rf4v&IP~K8A6+cEN?e%AeIw)DtUn5?htAk{A>uI5USM;}I_)5?-K~vxt!%SS+7jnk90X6Rn|M=nX>Bpp(u$e$uD+Lx=<nx1!^c!#B!z@gr+SavG$u`ia<380|-!YG3%<Zs|&ZrQwhZj<K;LrWT!vlNu^<}(`OG!D3liH0NSLwA;XV-Z=MXd&?vM48XsJ&`Y{SKGt<arPfq5bcDzG^x5G&&+vpx!uWB>HZ}5(nbOf_(%cUqWp9YB|}oAHkoNZOoAZ_YJUMgy?~kjghvF&;bO{?Ox>m4)>lSzJ}X2-LBe(seW18*z&)j-8XlGDm>CCHz0qv0b5+kf3(wb;eS?tu@0{SYF>Hu$HH%h&+dvHp}+xaiBWC|J93jXblDhE*h-?Zq#JlIA=UgUzSnj7JNp$J2IL7skKSNyBCAUi*{**3zt}>|TyOzV&h^XW;hSVoa#KX?ik50+9zeE@ac2oCvPx~OGqDCI{njV36&-RTtc~4K9C_kv+YYel9y{E+o9R;XGFFXLYQ^!1j0~y&Z32v-uB#J{o^5gd8CQLB*V*@~&eN&lJNldUvt^riH-Phb5{zIG=(!30530ApYz)xFhAiwx%B@^{B>>P7p<0ns?X`N_k8j>pz8O&}J!3NGy|%X&i0IveFK$ZKWf4I1ZBR3eAH@Hc@;>~0u5v^~U7m<5@p%4gri4n~C4_xaw#s72D<XfkzO!_cLBk2d+jfuyDFv{>K=twgg%alUFDCy9Hd=(dZpzs_9Ymhs!&U_0hYY{_r414fCEVY<`WbYh<c))e*^$ILxGAFmK6uDiK*7=MzqUIj_Z7)U9*&trYg>WJ?MH&wo&axL^wW`#o%wG}ok0errXZta(&RK^pg(j97^_Ba2CyotElZWk$une{_!9n90H~@61xlnWq*>xJU~r?cR|UikgQF&H-~V_^jhkj#rnevT_=+7iZW4d$oYB9z!IbSM5R;Q|Jg^VD*nZnT=}Z+kB5I50px@dD*Qb@#=g7lV5XAm^z?7A|tN7;q8{d0ZppETenp!1r#tV2djB%8Zzx?tvG6%A_B0@E*hfCZ;2Al?(7=d948pRChseMD|_{Qy3z0wRObN<^6ItZZd=;0sTQ39!VA=(>{^Sk*W_|SnNW$UxOI`m)Ew8i%t18Nt8WQMRR?pdNnZCcOL(D>%GxlK*n-%VSVQ98nJZib_3s_3Qj!DCOzV5iLDth7&@hu>bIs=oOKOIdL(_Q(I!AmM}TlcnuP2b2aXNCWPNaO{Yw{e8iX&DT85{Kj<883CQyH#^#$5D%5wucBQPLD0W8V3u=hQxee2NTrK7+cQ^&0x2dd_UkBF*jFyFyJj0InUY6z;9^(}#YXWNJL40W9y{cVApN%j9JH|E<w;>+(U7p3r7t1ue9CsB%iS|LcJ}@2XKx540io?{9s6svrP7a6VEhO~4UP&<9U<nh^S(e1q<EU+`X&+6!w%b=v)8tk2y@2Rk-t+8adr9CRXe&!4zH0_A?_{|j)Xc8S@-J9LhHn!?@&RA1savkmXUQP*RKp%>zK0MY#wrNMdlhxifcqWAYk&z`yd}~_nR?*a6{=sN>+rME^i%F(}e8%2Z(vogOO@O&|^K2m#U4u>jc9fX1NxcFopP*ll(0GhBf4e_;bd|?Mg>BY3#5~&~iwGxSef}3(#^5U;6rEPtYgK_{vq!0xZ}ZPmvC7g0A5fdOl&tE|>Ds1n6;;D(+aKCf40>)Fyh5Se2ncN?`n;(6tjrFe@$tuoTRw%la2t=QEA+-uB%M+M>G`g>B-{!YdYiM(7d}@P<3=<HGo80z`&a=DU$OVYP9*`yNcmy?gJFHo2R!HvU=jmZTMteh#U?rX%SJz-Q=&E<b~FUATG9CMu9ebLw0~Ifn~qtsku^%7ii^Mfl#|*aV)JwF(h$z<ukwYEdmncs1EO3U{5)Fj+qX&rd}h!r6aIG)F#vTp3ztBlH(i?UHpsx&x?2)NS2bxMhR3mkQo+DiIOpcoTZu8{FEUL+A{d-X5k|G9bbUa8Ml`?U5(I&8NBsU=(;`1JMQct1^!IwATzG2*ZLEPFBH3<pq_i3Dw*$oUgM`GxqlZ<qbh@g<1upLZ59!2M!vK5u~uP^DN+M*iNWEVx%}D!<xX!`POr{HZMoWbC0Bwca{q`q{@l7;h;6a?~W5PdKUtgPO%1%)anMM`qb4I-JE<oM228WfZnp}gJrmh?akV+q_R2ni=2T}-K@b;z@hB^n7E{*At(W4(F2Olm1<<Es_TRdODE7CBlu}Vzf;SXFlW-Z$1iC)JL|@9#-jU72N)Ql)c@;F5;qEO=x_wM^MuJJN)yH0@)IwhvY`lU^UhHl5!mz0BqIS)s>s-T?hskLrbEzWgAmrsLPk^>fK2splFDMRj*<&&6$bWoIwpzXXmZ5RrVr3aL^(|4Y=XxS5s-&TppduS08?Em#^zH(X9~j-b%s0odNu=vsPyv}t;!~<y5s?JQ}eRW0xtr4(S)$_NLr~(YJoF`W3R;;Z>E{Lgd^K(G{<&m^Z;;CZJw!(GImfDYA*|rm8#!aZrF7&#WW9iboN-~J#xj36c?;|#P>0zxvjpb4I)gd;Fd=w1edp<Yl${dkECSDFd!i%*sidImo9sMKqQTi-4T+K8*+@X8=phDZ^t*Of3!~9*#;{+37OC^Qr1GKxEUUe#*oD+rQvbXkahIl@eH>F&vTp>JPzU1SghZ9_q9Y>{U6e3`tSXoIC%|u{@4nk*yz8SHo)-?jlg0X^4qR0I8Xgj!PGM<u@X2&sncyj6;E9fcNaV2(6Py-bS8y?mweDPkU#`v7&mMkoj;E2wt-rKkz?-eRH<~}6;_ds?fG7b-$02c{peS8`FREEkHR&#UGQ6@iC7<^Apl|aE@Eu8p8I}wWUVNzR#D3suGbW+a))vlQQiW|q@|Ys#5R^gS*!EAN{1pQ&>lcQ!K6G=2k*AjQvqf=@|;^`S_9Rp?I*~gqE>*QP@sk5eE|MCcUwT!E_Swe^rU`PqH2jD#Y)|Smw+S7GGHE)i8Whj-|K0l4#W=(hzQ0gW9=108xVbtMXY?jP2HOf4J0P(keyiyIb1`_Z6;_U5ZYUCz!{6<oLzqZ3P|Cex_WH2n=auk)YV+go#l{^W|l{X87xRCe;{<~g0ds4rCp63bt!a^#~sQInCPE@MS`T@$aVvj(kM?zMqBHFw9)@auoxs^4`9Ofl|hK4tsjziTM`8^)y8O!jhKd%N7oTRc|qO)C_u}K=($s(eoatyV4eSe#&Ul^mC2=j8F7D7)CuwGK`-6zTp4g~SxBo$AseKVyhtl(jqpE=egGt0LrZ7h&CWK|Kc}g|0!5?zD7_YL;DPoBh70ft2ihw~TL)J{o%-p%qkwvEYQKO$j68xF@V_OZn7c8%3FzfSo0}mTy1#)3=~5vOHfR;2?A8pus?32bIw03F1Jw_7&XSYCDrxV5l+jE2wwk95c{9RN>O*aLAcZH-A%NdewNwn%d^1h8;#NTEjU+=H6fo?gebc6#;8jjLW-Fm^X)68|0Udak$`PV$f>5#r7$VqVaA~MH#DNhR><s}wgN!7x*q&FS@u-}#IhKkfL-PNEiyf(}5q#akjwDWou}zGo;*ZzfetnXUo;Y6r(YqLSR&&&8i(zLItDtBAS`Jkv*=<19T};UBN2&$@pZBiZjg21)OfZhgQ4`_CYF{LCEhF5eI11$*`^%|yO!a`D<UsN9TWQjyPGK>w1k26p?p3;gkq4;m9y5jcsbMFv$pY|n1&9M6V(spw`pX1iiXl%Fs7Xs#^tDNh4MKXnFv>0_S050*Q7n!%)We>IgGQ#u8eIbmRuE9NBh{YeCbitS@}(w_nEdn91lG)YOYR*(23rKY`!zOYnq2~Lgu3wF+Oun@UTYXZlrV#X=aew84C}EPfA<+oUs;9D9A0|rP-MDnGwfseV~kcYmZ%heX=r`NWUC(Df|UK1+*b{74^KG(mDfP<akZ^r2*5{ncF@)fl$c5H9HS%o=28tjj9+7pS}77_BddBnh_RxjSulLD;&rCXF<Qg3R3LX65`y-3soT^eM|IkJNH~1p0-4T_9;0g;<V!q~zOTXhI)3Eoajf)vDK8&U$+%uGh~R@ktT%2bD-%Q)5-5n)jo(Z*rzx+5EVQmf;JlZ+IT1r!j)nGBfP1Oc>el~qX(#yrugLo-5Bh<Gu0v`dlP?`*+0b8f$R~ifr2jk>o_9%y5Dd57Hn`D}QHTtOB-kON6J?Y#93P(DcAU3fe|i$4-#5JyO0Jv`C-#-VctKFM4lWT^FkQT}RDGjmnR@r?23I{3ZvYYH&=jc~!DmzIkhAUcz7%wnO3rF=LR&+lC^|Kw2^RBX#MSPj$Dc+Z*yKG<x8z32LF8I<h*TyWcD@vT<n=F2@~)cO{{(nqkqmqY+M#9M+>&PTo)G8;CClAhl~l#ot<D~=1pV4d<7P16iR{gr@$4_{zEgxwo#35Krr7cDslpRX4^Y&SGMoWI+t^{QF#~$3Q4Gq}g7MnneiesVOADr$0?<BWL*%zIg?Qk14fGDh>SrD?&b;tJ!CphOxL$ZOe=*LwvQCX<acR`>?g>i*9e@P7z66-+pzfn#K+NVW$x7Ad!MB!R>WPUhcsTc<YVeQ<`zR2q(twR6<k|oR*Hbl<eNxgcyw;{fV>^hTZ<bNm&j-Uo`*OAIp>(R)=<&N94`<3BcGV>Z_=Q$XPJ~=|_KQQNlSQ;AthP790Y8RX`1X^~Q`YZoKYB$?#J>X}v-iWp@2aS_FTj(sQJy43a|Hpl)ERRp<OTesQSK&ws<%L1h{pNYZXAe1N!shc1NV~s@5f2zaJfTgkZG-Fxx_WgULrsP2~*F=#<5^3SwU0<X<^r8)Lk$a%mox_lc$7uhiy}G^MwmYJUDTFx@Ln(%$jAmkdU(M_5cS)Ai=he&a~yHQUmWPC#lb!Ni?8$u5>i!`IZ&xY-o+@aeD9{2P}$daVYt0XZr~kba)b))Q@;5NEbXR`VmpM*XKt*gq`rgB$aEkuA`x5N}=Wz$3jG2cA~9O6W%X#;hA+Aej7TB-T^j_RdhAS@#CL|C7|O~Z6Q{L*Nfg$dN30!C6C9TImHBwqjFj8=OM<k_^EPiXRk^UoDNVoA?o)?F$P89pkd3@{U!Jl1IsaCcdum-1J;~?sQdm+>QuJTrVI_R{-ogGBa+NVH*_;4l~5+kM{yh7b#Qz34DQu*FvS)s*;C~O3<FuYFf&pJQry=W1_A?JwxMkkiir4MzZU>_45(x}qJs+ewM{+Z>&d8Jw3i&)+U&)9_ItF>z~~|Ur~EgnC0u_Nt{5GSk=Y_|X479!{oDL;8{`nET%yM1mpV?h%r%Y3QEk{p85K~2S1$E=XnTov3{Pr%sV`@~x&1dAA;kOv-k%mzoX12tUo4E)Gpa*@tNy@LDN8fFyg5h%z-%wVORKI__(0q2x37z4nmC^UAhi;#73ffi&$fi(tR@68-KZ=H#Vjn4xAQBws&cs+K;o<8(##Iy7*Sme&`d5XL&^3s)&`Le17y4(NXOj;3wUW9#29q%vW{!qdeTF)-#jW}vpq3CrPsmC{ay!;Mo_31%RSG+KI=#i#*MrA0U~|{o$MyKWa>g3wGXCqx!EWCW%p9hSw2KT!s08u371TgCm(bAHM)ywtcgE_X#W2^LNtL1Icg_Uh0XFX?tAqXl{eG!e?=R`T52S7@lI+<RGmGU0SgRclbD!LHX+p&@pFnPKN1Yh61eAmte^K14%barq4VJ!Jq`s>7BkpN@vWU3Qr8wV1e3!0Ey(H)lah6d<l5~erR=?=WT{$_@ytxVa9~n&CM9hqDg1I3L=^(CkZnnEo*JobN`Mcr4;0<}ySeC^L+45rX9QBw!4VJ+u(5RCmy991@(>G57*Pw3mmR1G9e?=q7?*o1I#??TYCxC}#`vL)Pvn3F#h<;cF%ed@*%hm`1w`$#O`x&rgqP<hM|(NgWSzi!KE=xsAuOkD=T|aP^Z_DbaOp(a&;+C9ZbM{cuW?&*`~N-1U{D<UDA2zc-)wp{-}-IjYcclB<V)eeKHf#ezBv?;$V(fOKl3ZnymaWHxF*OY;aE;)qIw+D%3b0+9wdGZW9zbN1u+vwQ)@^DCp>e<tSy;Vg&jV|%OrbZ=p&8Cpw&=YIG~N3>GGM6a_@@_JdmQhbkz=hc_#?!%XIgu3<yOoOqHff8CChwJJn1dklDzoIzzpdi}7<n@uq_yzifGNC3&k2nzL?)hM^Zw+<}1b!w~vJq1@yarmzjLXi*L0Ns^U{(T-mlV})`%2R9d96IL+;mGRS}3X!pU;jS~lX?KTECPEA~AdH1KE$a0hH}pHQnYp&NIdx>(k#pRJ?42v=zq3_`TA7HpQlw+zrAT4Opl7xumLe!_s_3%hC=w$L>PnzAh;w}Kpnw^Cx~NMJ;$cyKAi?hNQ0A{f7###~QOhDd+|+mnjZ7fGp}&~}dUZI-*q;SoPGx#oED>n0*G;_LOXw}~;pobt_^2^Ub*nT$on-Gj>?C*nvH?aN0#fH~YT=$XF0O}}mwuDzi`EQPw@8E#YX0e(j!Hpsx{{mt!slvLUExMOcW}{q=mcVy{*%)fTK<kBpXM<SKrZ;@sa2d~FDMohyd~_}mMof$A(VmTRXj^=E-+f&Cq;#{$nfUE$YA8U(gXdJK!R+B9!X^`bt3{ZO>clg(WE}VR1rT_QH^$Zlp0Y<-1wt(wg#_I{tSw<XCOoL86j!#$4;QL_e9mW{bM>Y8Lr=?<1Co^#y^$KB7)V=I>9Tpixl?zvb0gwL33*(9DgrUJ%vOxco(ec7hlFv+`Vs!KMhi$kvO=8x5*9%Zp1@G9!_Fj^9{vdQ)JWF>mwONs_kKTI^}UqZmzS`#(?KK2km%odZ5BNsak5C2*44$b)}bbCAUXc>P(>{$3ln$)5?mY5pyf$!EFY0dzw}Kd2B$ED63YGsWLMIfvu6-R(8|ez;!H*Kni<ouYZmC=}4)?VI71Dok-~6fbVnwMUqIf{C3rt8xCI#ri;Mf>tILz7H$W_EyFOi-PGRD%h{Ht6p}65&bdmo$KAs|Mc&v1-*~dig?I*2Z#XlMGc{lKE0Ot1m=4deEs7Y-;`^lpM@&iV|Lf8DF9?_~<oe;)I>OFScA$5KKUf7*@UbzpT5T@dENI-;nIY^&7|RYE%VjtC8lS+tr=s@@=CnnEL77>a_blTmXmcr=me)o`%i?9toKon>IEu34j2O&wkzBMPRJ{si95$>Z4jat@-z3T4aA5uBAM|{6glw-4F8A+Y1)Zm*b4JXnPKog_cfk+uJK5MxlVg8`J<o2f(qY)z)%$B&BK=|Na3z%CkJ`OysE0VODWBs1`G3u+1Ca56=_5)~Dq(63qrEX^Q^IJ(5mUlA{gBuNtCy1rbMco^L%$E8lm()reMj|-$)RkO<Bk8v;a~49KGD`@7w?_B<%^a32j~#BXs1i%b=kl?0<dk#2UML$mIoEX;~+Z?fu_|RC%YvIu*T;f1t;237hA&q33LOBw)4Dh<|m@p%-YBcA5|<Sok&UX_({u$>W0z1y&J}_>rl8>(G0I2R=BhDAl>Ma=svnp_OSDs?3R4@SnM6r3%Q^;9S|WnPMBK((arWMH<S=XIXH(Q=*u~d-So3~N&zCEQk<KmDGf&cg%Y_ujw%(Y>2$n<p%oJqutnHbQlwI#(F@}|PQ<GeE-Nty_ls<PH64$V=w@a~G8U?&_Z|Un{UTsoyo7W@l*-6(lCt^$x#sP1?{Lo;3t6WO7i8LySi1n7^@V~WWisi`vQ8_gY|D56r2awz1GFmX#$$XwCdZP;+<&dn{@qkJ>g4^O>q_N~kgDNaq$dnfUdR<Oh?UY#jwE}v(ZOu(Wh<%53OC}^EdzKnz?w!XwkP)rphC_8_Kv*a+Hmi?g%!nxJ}}dLos49Sb%QLOQKA5&vGzW-&D1N}eJMBA+{-&zmH_w9Fy`j4qwJ%wDOzMeaU*H;UlF!mZL}xE*`=UN6r+X(65JS~wv7N0BHpSCr}%DAM7YI+<F(}T!XA5<eJP@242X;Ipy(9Wih|6#npayZfNN+|eg^!DRikH`p!Ht`i(Vi@X{c`aH#(m!S1{hhw~F;NwSaHRA&V_m@Efs(6OTeyz+loVYYgc=FckpE!4(`Gfb7hYQ%q*LR`l84Mw8~?2r-8K2v1WMt5%)9>KiAvu&xLs4x@%_pfknt0a<jejtMJVmK%@tY9aHhQ-}7p2o*e_Gwy>Gyc#(P8?JzklZPk6;0^5b&{U!s%1>0wAZ4ewvhHi55)nN1;6uW_B*_xcbOhMJr=<UT?$3yv54RAee+f_jGjkUJ?*CBB-CWHP;yqQA13jqj!bRZA@9ajb7=A9JyAh89G@N`0{58GngTr&_05`FC06Vr+E`s+5_1mja4%z9hFd%;azWzRr0Ivc`>hiWl?EcGmvC1smY(z5CnXRQ#L>Zio`bw<2@red6rS8&8`wJ7U?nts>IwPmLN2@c`R(CITTcN$*v0^$VYx+(hU`m1=esZolM~L-LsvOGAowrzLl$n*1m7+>^T!b+4`FI964*FV((W<h2HUALsYX#0iRMsj<r!wMQ9j`Y1s5?O(ssM1zp7zc;%eZ!Fq$IIVJAQHXaQ%}AygeBr#(e@^E5JU#J{aR-w>aW++v3g@b=r}QZ1Q2o>V-_Bp#-*SAX}i%S6noOt9I!Ap&Q(Pe*SD*|H_op5EW4PV-HIfxPtkDM}eh5|I9gj02;#jgXTXB!P-kY%fkNWMHUBs4oTAoLv+Wt+76}oJ0>TzHTAlb2)17vq=SQwIEWk!pj=ueO&d~X(FO8$*^QmQ<99$z|6V}Ju0*L4G{12){dXZc?D<`LB`0|F(ykd))h1<o&CK1USafI$aeJTrV#KFGl#6aF+>C#eUqaGWt^|L0r%p{hp2i~?Zr6HoeItZ%#lInGB(C??a=q7&TN2~CQYYhDy)&*IC8hHMjq6gSy&XL;m!JyH>Fc8C>H^*|fn$$ck5OWwh+g()L~dT}!C8RD{?tLg07xY+H1hf3!=*5I(sW7IG0vO>cu7w@I+JxNve?6ZL3`-r9HHIDnmx3S0@ebO539AXDDcBlu9I#MOVY*KNRj{MVE%aiNkc&y_$P7v@K~fp&>hOP<LGWWf_L=8+Q}gmnTx0hq%b-)yE)kRt*2Fm92B?`MAhih@q#X#wag_ww1WjJ{2RjWhBsmy9l~KJ3fR`(KSTLUs<>Q3awRspT+11VVY0HU1FdlXv>>;QtKA_|vT&?<pvm%f-eB&-t*ZX;w3nw7Cx9TXJnQ=S3MNP_JC{uVH7+<yXk<%sJ@d(AJbD$%;XPr4u3o9Dy@0vlS?qCwP4vpcC7Kgz&a%fHoalxO8l`c|*GO+KhQ7D9n#{2=_~uE**7+9-z}6Vk?Xslg{nz@@GSuK^xh(<iAjZ3G|5=0yp=$X-2C)E5eb8n)_cFI`@rA0K%S>E#VN`tmE|3d#kZ1yaCJfbxX72U8aO+yJ;#eU!HE71X#@|eHo>!7HwlEok5a8<CiYi+|MjQSiz~0%vM9Ng!WFH=SCL!(}C~}cVgOT?NHBv|vP(7jK@HZ>E_{q0`R+htPVJVmd_`zbh*m1qZ0w?@hV!{Iq`Q<B-s<uHenw0`bI~;0{3EZNZy0+SvGV}ptC}KRP<%5<|>Ei^Li4ngTIlY&{D&!iKVEXquIDC#FMX1WJ%fit|$TtGMx<~=?LD)Hge9FMr!LKy9{qr#xV;W}{JtjQR&}_V27c;O1ikNZSDwB`^ck!{AtbGx7$BpNIOil5Q^T1p@<wwG&Y<;u9IDT065-7Zqnmo2I7ZB!y$VG%(*Hd1JqgyM*U6(f`IebTbVC<IJ4Q1gtwN8B2@@u9%=B3>bsSAkeWxD)Oua*A~_?hxn5TP5FLnqD5v6pzXVZi!yw_nO>#CP^EI9!M2#pL~wFj}{|PZ9~QoMRW%=y043ia@1Txz?uyba=cz<*uz5)#Qs&jr4^_n+rtGLN&+WxPLdljLE}Vp5jr~mC^VFeBNtdoT&Y7l@MZ@N#@)9)#5u{kdHAfdsu~Zy)WPiPf@DR6NntIpPqD;`*VTP9QyCgF<!D!pA%)&fwdQIPGsONItkWFZ(@stzQLWqg5wCo>3Qv~*Z;yOITTX$Ua_Tpym==niuS3rN7fQ8TTClMT<9&iAxqaLUu{oRGA^%C+O&*@2@Tw~e*@FTirWis9!g1Vn)SQQ+|eCsz`Nub+EHb9%IKIE6r1xSxnh%l->6s8@tcVj1Lkh9!DxdVy*c<sYrhC3jT9V9|H4v-ZnK82-F6(+ZWoDi$?QgAXb>Jtrska<i<g!Pfl9LbvLr9J<<tL?u83)c-8I<SYY6^eiBk5dF!u9ihckP)f{BaE)Rgen$I)5D*zde9#7gTvrO=!Kf#nL`p<~k3`v#X)6De;O0f>J8D6Nt;6`V{oC0K$4lE00$Moo*fzt&NhU`zdLMe9%_Xs&CtJ?2{<`(LELJU__jy!Yg!G22UXg&p!t?wK0VRIJ>^FGc~|9MR%5R1ih7qvfG4s2qRxTY>Z%9Y;0RD4w9O-zU+$cLbx^X{UX`N7D}tTsg;E4!nlm_xE+nGH@qtUJqPVvR^~ns6g6>KU6Fi@~i#iA%SHP3cEy*HRl`GYYUf02m_N4?s~Zt8yo_inNxr;zPF`8v#%o<D4eQj#UFEN{<BbgFXfpV5W#`Ks3e)od3J17`huO&SkBVoMICV(kKKVhw)!wXQ$sE(^nWnsa-7l3unUT|F3Y!I=NGWXa-5ie+uVSx41Mp(_jH?C=J4#I0Y%`MD$Lbyrd5{#%T<{2vUs92h_PGy<7<iuwxmTV_dY5|`u{H$2uj94bBfD^F!eeYHwAFL&Kx86z^iJYdJ>`iP6#j<mJ$G-gGHPuVLuoiIdZ-#%LRcOK^1KsDDZNA#gJ9{oICNDrMBtWW;(Q=9}}@BE+`5eKeNP)^mC>e4h!!zCwBNz#RG-gex=?}<fXF`&5_lYv|vdW`#%cOszmZenk%a>?ExkEQDdi+r~9f74ADsAK8~(E=F6}iSg8kM@p8LxAWpFExfWvfaAOMHr7{4DBH$u~9)&}7>1!(LP#ePwP14uq{7J??*coZuX&h(MxK^0%>glJ}0ab!#I|g(|IcL$_P0Yjq<Og88-<*|G)R%}aT36xw1DY=kYS6fayMxO3fis5!gMUv0!)K1ok_i@Cu~f65fppA`UPA_+7oKs^;_w0En2nm^c6DsBlG%GL=E<VJBP}dQ`<<I43e5Pf;W>&%DCy|A$#>>u%Mo=Qw#Ny1v}n<yF5n*%t65oAIPmaG%0yweC00jm=97sDW(~|F*4ajq)Q{XYi?-@_u`x-Iv_*do;-0sSl>CWV#T^Y|m2B55RkAq@Q0=dZPqc9TB=*CD5-`fj2wH#p_s90PA>@@RExK$^mDC8j(SIFD(buwZ1SI$AO+=Zcgg#2WaOG7`V750Ob&u;ZELY0^A`O`piTOy$Cnt0&y_WCPS^b(wI2}t69o_~SIc(XWajdaj-Tf(~9H{{boJ6ZmAii{X2Xgp^R|CO)i|Z7rv}7{O31|BQ+`qpBo-YDfMW0fMT2v&3R>%DbV<#64LyY>O16rMwWwuVRu_wgn#OR)P6!U#S%5f_pLYW}UK291g$h4>n<%Rn=KQt9i>62(C&=JG++{SC&U8DZN*Rg}$t%nn{&z@$q*4EA(f($ofSX%2K0RayUS5Zv7@##m^=#wG9{IF4UAK3eiVVlW5QuBSL?Z&h<E1~F0k7(GtKD4v<O^CXt@C5{YrOOI7krgy3efsTkLZi54`qLnPBT20Ns$t!P?X0%YNlveRRrMm04cAJ<;2;`EUIkXb7XI+<#D(~UYSqW!zVoTmKds$#3UYbFDORI}P{-j)dkirUQ|Z6`d1Z%QFXr8arA=7_aPx})FXWw*2Uc>lM;qn|5aOQTIqEc)dHXu6oaf7vHBQXoVG00J0LPLbdD;jwFwSmx(HJ(`m>##ogxtZ=oIuI(mYJ!a3e@FePJ9e4Sm^j~J%$W;_-M`CUi*REe#XWyYF|6ledUr7mXV{F&7zA-N(K5JTIzn*7mQ|V#|HlPK!6i?F?=&!^@@M~q&k44(FT<XaQpuo+xu5SDELB8pSbRBMv5gR60omz#lbny#hxh}-qG(*3njuLe(ysj!i61Z0#{JAbNhTw?q_o)jTW|@*;6dVhRb~QeUJ}~&yi{u%^3;?7-1Jf%uINXDe*#w;^;)Kg&jUC(0Cqhl0vKP>_+;C_eR54(-5yY!A^xt7h#RS^qyU@gv=PI6!wjpuE&ntNE@#0H$$lI`PLUpK4n3jRx+pgWdU@YQVvouFHUH<<9yB?aREA!ns!g9!TL7-_6rUa<#s>C`#hv8>D<td%SYm+E-ypQo&^;e@5T#M;6Rks*u;KGYDN>(D$)6P4kY*`6ck+0IhNW+AW0dX3d!lbov<!1dnZ{ziy!+QEcM1ENsE;K03XGRkt#7!dl!{dX8!o2=9;33vuR;Y^Gw?pE63XbiH*<9=U7uaH^<Inu<oA7L4GJS`fl1~68kh4efQIRN^@2Z(ro;UrQ#THCsZ#;R`BwmksHb&2~6=ztl_WVX(cH$F!7*qVjp1v<x)Z&#1*1+=*-E{=KLm7m<I=-<P4&8I``(>PMS8bX=IR$FZbpfqiI_en-->Rk9QDFlKZ#x&^!xmY6v#wuQkEl2MV=0IqyKFSQoK~ZJr$_l2QX~|F@hKE9l;sZ>l%N!vyR1Idlv28P*~(uQAk##bAF~uic#<B1y*7H-Rfij9@4sur#VdO89`iic&@gxt#WP7^EL|smoTo$4WG}Yyh~pc#^K=^#Gct4#{cTK2S~rc$+2$?F<t;?A1eKDE+H%(}g4wQUHHpAXqRyI^yJtTLC(GKkDEx-Yb>a6-laDiJ(BTrvtYEQ9WcHK{W~mTwI8ZA<Nr@C`8e`ALUF~`&{y_MGG2+$h4H5fKp5BK$I+x%;@<5H1J9k#7zMB6z%XJb0aXGvB|m7|B~X7c$H*^qxcii*N*@K`Q$N6oZxiL0!n5kOw^a5x?cqdZZI{^7d`+{43T%lK*PI^Zi{5V|DH_klBd-jOdXKHfQ<reQru%WWHBK?Pu_h^g1N?8R9tn^Xs*4IhM#CyqT5|TU^imqBdM%KtjPcL*NhR@R1;25+SLYnWkgC)`JIrxu&%Z{e$JaIEJog(Rx}QZT>c5*-La?f1U+E!4Ij9i*)F2ESO)jBGcDGgT4ksJwn5vatsRCnij+R|0JPL@AF8h@KoLosBK{(qH7GTL^L38rY8Z={CPC#-_<o60-!WKTM<fas0X-2cO&rn#dKwDB1qxaugD}}*Z8_wVF-@p!3x{qYu>+A2I)^E7i?gH|65EB7^!?sTQ0R(ZZw95%+GAZ2-3oeZ>ZyAPmmkk$SRbt>i6O<u$&f(F8B(cN6ey-0EO^vTQe4PH!4u5Y#NB!(mJy9fhR)*X_7)HV)kNB_Rm8bwP)&j9q82Ny{J~1x3bwEs&d~Y#OLvPa52j_41nqT<=@_t8@gl&QqXsGv*t!~f#SthIxoOq>pWV?&`VrWg`_J`B>}oE&SY4{SSnZ|=VZVRXS)mB&*!G_<jWk>WHny77SB;4ozy!C&Z4lEx0^ubjfgSeQU$b*b0k(n4XKgqFF_O3+#cfuWnCH_G2uO5A`aC-v>}xxrY|&{8m{qmUC(;IQ5)<UsBMoQERzAclzoS~zk?sbw<X-~e{gPoxSC>-hO>n-ro=%q~BOz=20V?g1X3;|@T&2;tK$o&^G4`R}6$MGi+c@{DBMR|`G3jhQ1(LIen&<mSrH`i@vfx@4bHae|)NH{mU?GpO>bJLx&z?Rpz8YH<Ynsf9ExRPoAsOsq`yVrJpj-2Hz+zjX)Xm-!HB{)JDglzbe`NC4I(V(7!CAtB7UCcye6*K^<n}d^A;wEnO%8J8TZf3D0!lhw*qTtF6<Ji)Y;41r{cUNOZgP3+MLCw8F*Vt4++(~lNoy$5YqVv<10bA0{E=QvSveufTgW+~$4R4AA-YW#@9`(xfyS|kT%OqtopZ+A4ekQ~wF6P^xFjsv8rmth<Lrqwz8tJ7zIbYo2Cbf7bR$xjM9AfhQSI(%2PJ3xkQelgA7%*O9+ue1o_WfTvUm7pz{}Coz-4YoH(^=~QokN}`PUuhke=}#b6!M$fApO$euf7>I+oA(`MId&?-Rk7iTdaOoT#8jque#v?n_UiZaa#+=DE$<9ZBJROI%0myIxxW$07`-GS+$n;<ItBKH$j59hA3<nW4N{7L8lz-Ib~-V_Pu?Y0~a0T?kb+EI^PJ=o1G21g!sS{?cgX??$IM&S)|ibTjzG4L>8ozU<AYD9<0HG!O$S{X-#3faT@^VfAP5Bj9bz1_<5%-84|t@a6X(np|AV;-?N&K2uTa0a8F(%3whopK}anysqOUMbH4d!&@(o#p?lW2)y=J5H&4@GOId*w?NZigrSAq2J<)v6tQqRN^2HAJS$#Rlx~o-SeT+$6+Yt+s#8@s;1u4>d<QO|o`8wvQa)dgEL<rpXEsQ|^Gt_J99n_4&9hI9c#L{lQervfLKZ5GT`dAVPL-38gd8o+t)qgdy2xWDnl>?DMmIRwo19u~!n7~?E&;3&O<qVBG?1yvu>y*{T@4J6)PDT%eDt?$cQOd#2Bk4c%Lm@4Uv7%+?+)6Er<^@~Br5Y}BY)9GKnAr28)%Kno0ka+!eaLH{LteF00zRNhiw!a%=EMPLq@zl2#}DVHVtH}bcFe7ingsje|d|)*L>2~gd6;^%i?oW=F>P8$Y4G4or@ikDQ?jrJc~4hKf<2&Zt|KVKF`c;EU<o*`;jTej_K26;-0lV?YnSc%#|$pNe?F>j8$<BfwI5@DCDC)ngR@X&}XT6A~I08g%<<gk8Xb2|0*<G(k~!*bLm7(rV_vyf^K&}6LJA4c8$z{+=w3Qz_1iE_E9^o&%+v&Y`r%I6aIs~D%XSex4OyjTz-ZDHcNrdNbOcYQp8d~111ehDoFd%=-p1=9lrxE$g7=P22DcGVOY?g%pNKV+z^`Fdj%C3r`7omF09jt_~liK+`r=*k-NzuV1>K+AMqM(Ig|AT^i&$~d+igxwW^+5_@4?YN3Ugd40bSVQUam@&fHrO){!?E7uQL!5)2s<Yv6uaHU~mtpVi5?s$ac)_;o{OihNftFIrm@HCcp(pQ_MEM8;Zm4-O0!N4Jt^````jt3x<hIV(dj2bbI7S;&;s*g=%Y$atyA$lmnkyA?%Y8Ce6h<D3NWFP*;SgsdgYOe4a2k%nqg{DG7PP+m+S*`Rl3IS@Ic02ARJFX6Cw@K^$^mKW5>$%V%!_bmr4ax|M;z6oU%76=%4-q{3R#xeq4T@?)>;R&Xd(wH~1GnQh|NJ5h7PL7#4xSOUBcLTEAqy2?xN{3Xq13Tsc>)-$X20^znEW6-(f7(C)LX7Ygq_XEL-1m1Hnt5k)R|3BXVmX9uDc3DA=7T5?1OaXfIY@?h!^;s*4-lNR08%m!@ZzwGKDPlpq(#6dmW&F&DiFV(D@3DIC4CrFR`rDi%UOOg0CB37EODN3MBq+X;35o|<^F`IGu@iA+T62N)E|MwlibdpTo*o#5x$F0QdJkzEnTkB{fkE;=MXEzo!O^C7&Laq1P`Gpcspp=3Cy~5G>i~nS$2?q1UwaRuAPHh_=_C2t&ZFo5?KIdQdW}cP<1y{4ScrPT=pxSpRgXWsI@tcr|KX7l~}n}NkK+Yk6hWWj5r7{f%(O~8Y2oS=^(;oH~7UT$+c>LOipcygD$dApSYz}N92JDR>HBv#;4LRH>|*NR6OnQ#uOujjte*{L=8fz!iqwJP&B`(L`qEZKh^9qj?=B?41quTeGA=i#Y>9fOdBubKSd;1#wH@c3Xk_A`7glffXEv^jSV<Pcm6_O>sW&M6!8p#Mr(Q}N9A{SFS8tmkYbIk@B+R$0dA5g2b?WcE4G`Ewk>xrNRZo4LX^fk?msI3Wj<2CbJQ8kVCe05C4p2CGj<}DIQ`*}xrw879ldC^to_ha7@!L8-Om@qPP*@za&zzbBJW`)^{7g9Mm-QSo>Ex)xbL>+s?|rS_I&-AUf?t;=x$g+{pFKFLI!LuE-`(+m=g|1c!F34#(PRZZSx8HH*{JwO;E&}j_-fXRZhcq+Q0?tiW85fyGJ165L^Kdj;{^hB<3$zWt^Kq0hx|-@ElLwgQ(!6lMJ|y%#JFEBQ8aC$YeS3)HeziqS+fFC{CyYthsoXNzVx;eXf8Yl%uQ>TxU}J06-x&0Zx)jh*<oGRVfX-S&#QnFWAGKFbzr71p+jWn2TG?!ohrElt>AF2<F=#I+CQnP3{h0Q{Jy|tVSpK=nb5d>BO9I{HKTv>oo$z*Q*;OsVO;ro)+xyoM}Pw+ud`Xs#X_kg8@0=!Uk0*6lj%Sy^LvINq?@^K*I@W<hCYyh!V#dNRCJ3lm5={^@`(xD8sye^3{FOeBx3XZ7;u{oSAtIIr$t2$_OzZB1y>MbNM`Gzau-y3^+RPo%07ZZw1p5VYI}JV>)8E_GJIC^tWUZAt<KQ4>$Eo<Pu83kiWtW&n(75<~&q6L@IpMRFkQzh9gU9e2j}W1tD?ig_y};?#CK}*9DM-@KT-PQXO-|+Bb^-(>%0d!Ik#5Ygjam6)=8gYzDgD$!|^nwIE0YD2ba7OT)#4>HHT{I4t>*)NT<wib*4N>MjL<bo?n8=3xMoLSq7Jo`~v+kX(m?{`)t^_AWA4_p%L@#~A3j%wN(GssSAh@?RT^fH{j2hmqyV1%flrq<&l!H7QcUE8b7{5~&%sZas~O!mzPr4No|ylWbAd-0@cE%S)`b(Mp*>*1)YQsFThkQ!Z8^4&*cAi`MeXk9b?X?m+~zf?)^c;HgeKF_6IyQQHBy?lLH$Tk2>a=#701W#~AofR(6KDHliUr?e`6jCSMiE#f_J@|4-Iy>D$effc<$9EH!j-@B0aw2z{(=cq}9ee=-F%vNLdYa<|HoBh-dPPAhw>UA!iQJ2jWhP0$tB35k2s@!27z4#75W)HYmL=9+zOH%bo&w9=>eQ<oayo2EbI+kclihkS<mZq|kZ#MM<UtstE_`>8RAIcFhTk)Z><lJ8ea>I{yP^6Uah-k&E4MuegZJw<c7DzJfappj<dapDUC3-#u*B2M&avLE^Kgv|D;77bs3{xD+Py0AiUj}L$^a6%ZGyQ-frhqJG2@{R*ALC1wiWIdafU>0&UcXkxhAnz&O#m@HM!`Kghs>mX91R@opiv)4OH-ze#iniWl_hIJdG6f@J2DC>)1RejdFDsReE@FDmjlpNAVI+}4iSMhw+ZR41I6xJ0?l8^Rc0^b*PFGGWiCa9DKE-!=EZz0MS7CNEG<mpKh@?`woHiozeuiEmA9CZ8rCwb=SmaC=z(6K#h@R<?QzDG1y<j$Refi=;&aRL@SHlmlQ^*s)TCJWD6T)t0zBeWN$>JDD}d{!^ApF3WDv1|zOJce0`yKm%!=yPn4jJGQO`@AT}x-e*U)eFU*&0fNoQP!3rxwTi-@*)5!;s-iBA$V%hQzaOOJME%oM-rtq2<#5KwiShr4Sva9FG-->#^2;Ng0^_r{Qfm7o<&Kfz*Mz|@`vRbXCZc;{3!w7wvFPfn3Bf%#sdpxy8M6^{*YUoY*t_9k^{<3a`8xwJ26x_UB}*l^4m_CO}mlc}se97}p_)ezhQxd=`hwpg*gkfhE1jL%&EplfcwED=lQ-fF2dm#rXa5?MFV+)ufmBhtLfk(rC7xM}XyLN1pw&fyv9Mdv`te-VeVnngn5=v^Vg2F4fj&vG#P_4~TJFv}O>dOboC#?@mTor!>04Ez1#1Z;%}aFj=Nqekkx#tZ_)Y{n08gaR%A3R8vW2I_x;wEjo_Dh21FD^!9JG}veTw>}4o$qn@!3LgMfTjdiz$1s=NIAGWF4n|?XnrK@>Vc1CR0d4%8?tQ(feVp!f>&`gs3XK5c))7<kk%gSu;5Jus1db{9ViQ>EbRiRm)DSeBf&}ej4e5}pDqh6&T4RnbQ1uuv{xVjsE|u<Z$8Cw!D2(ZR&6)#SqR_M01divQ9ip5!Ii=K=u3XX`A`;h+|ILX~yb&@!tdN>Fb??tB><Xr|H$B6se#qRN@K$GYNtyyfG}MK~#+eU1QNtb=4I?ome$?2d>w3PD>^oH25}pdxBf-Ifs~gQl?QpKNo!u~>eNp%H0r)eE|Ix;yl6G&}Zu4pb9v*qBc;B(ZfJ@HpoPjD7{7}uc1kttCVQ*d#|GK<CG9iqZZdEEMfsB=#I(paiIu{bExryugR?-w@vnfJdiRJy}HE$^FvwVo(b5B(bj^1@>A&k>S{8aRQpMjA_CVvW-CSsm}+iTnff8n@S=bKSgBl(#V2N~;E7)4U!E@XU4%t*1iQqH7pfWlW*>ao$H2BgWpENB`0PR{FAJ_cS&+NUs*-6mFMP`fDDs&J{qe0M$p4N3!kzIFP;S^0vj#k`P(_v7dgixHX@1wVYd9s@g+q(sUhFGDPTIlDknM+IM01F1)&Tr<VP*jk?qc=7ikJj1d4$i#Ts-!}~tN_>qcq4G6LwE9Q*8+{=gTEoLsLpgA=1>|AaxdJF&_lXh$K0s+IExt(N0Q5v0lur^s%)gfwTE<QK6Mh+SVWB&Y{KhU|{tN?0bQ6(;`P(ZO1Y>IZGE=T(JetXW;u}`qwiGVES@<tP%wWa=EWUQAr_pCHS^+P$(tET+0A<_qr1_C{DfIE5obx9lp~Y%Lo>{DtSbQX!s?`UBiSVa(F&<V<sUQNlg#3^tgI<@v5SkuTOBD3S^=`W7s)Fe7+`VOt73HsyusQUI;df#xE)`#5zrg9u%UxK=;oi!Xm>v^DKJ#nadhde)UO38uiM#$ARDHM3B|jCW6iHW11OWRP1NzpBPT4IU@+DQ+?YzY`xMHEg`HdJ{(3u?yVgoD-3786<)b0@$v9k^V1dE3}xazwqST(~DUricLfV!+!TZY;ml<H7r#6(Mq0DV%6g=40No5w?{fQ_~<0hA=_eK4W;VOZ1M`0j=*J69_g8#%n~9vcjbo{3l?FA1b%wLn(?D7D8WI@R%yNX^>~*iZENAesxrCy%c*^5EVe?YbZdbNv6MeWiCUsK#xSHY2u<Mn<I<IYGFQ9BhSo6&(q4EDS^n==`8eQfLPU2W8Tc_@j6q3aMzL;GpR7gqu{S86^~ADl|zt=@_D>O^a+H#662TMAdX%M&XA~Ps5|ypD2IRGiCI)uTlW(Va|?{t-og(nUi;~nhqH?8jUj)ZBAy$tpX*7R}RIPDFhYqF?)xyBCoBQXo3wHC%)wm{2vscSpQfmNQ}#yxWLQ;k$%H4gbwdxNEQ-8LK);57W_bDI9m>pxyA#MG;S0dtpPYc0)Ww}QLr>_37LYG`M01EB3?ZnrpN1gaaL$VvUTx^c`H4Vl+DV*J)i-lY&axU%0~BwY>(KKjp*ji;?s*Vb@^PIB?f4I=ozUJz?se#$cy(FPaJ1bBWeL@;5#^=EXFvudP=7XryTBpO`_2@J$9Wik<2gY5deSzDp6^6=n`U{MBx5Kb+~-8<Hn9m^jYoSpe`9MoZoWF<rj-O-}+bkipehM-;$uKNF)k){NSFCzpy}P8>?M$FYl28!3UMCSihmO7Z9jX#@gP2-!>|=>(k#339!D>BIe*2VqbO-<I*=-6X#*7eWc}wO3^C_C28S$PXxr-8QPgc?XJ(}{3C$GF{>i~2qSz5NouALAf6eB(kK2C=_Ic2Tm-&d7E?V=TW0HGyd>C^@h!i`g%f$$JRZ3AEonRBG88z~NLy$%;T+7jjI{1~vU;_^Bd<VD1?|JhWs<-CMD+rv$bs)fTq@RpD|)YQ2<Y*^K!a+J-OW#AIZK-DcPUGNs6&6Yuy^valLcppXcu^UF7p8`m;gnOI8DjoMFr%PTu%kp-J%?frEr&>*R}rcGp0mIGo{W9dcG5RAA&CO!_HdnndP6s^Aj=?XJd2{Ei@QwLbSjRxFGHAK(hx)%aVqX1rlOb5l0=^M*<k`=V|hFs>p`=lEB+5+L*RS>+Q+=F^)l0loQfaER{I@FEwt?MNCz}J2l$KCI^#7(^?;A&Oids?o8Zsr4zsWz|<e>(En63JHqm8x9djHCU{Ppj@)cK?vF@iOtyark-8m#%y-U|f`M}B*D>E0n8(Q1TU8skescH!l(~uiaaSvoQV-8)KF1+HB3w}s)P*qq<c~~*q9D!}2vns*4{?}wQk(j#6}aSVrw?9ZtX4jBOrG^$vG8AdM^@V0I-x*VjO*<0y*2^j<K0&-Di)`Headnyc4;4qKJ^U%&IlTdrlUg6V61&HZ$zTYpm}+q4*O&4e*kk<nf>9x>`;?MPy$H8hNJ6Fs`o@9{h^;5%`?F~C#!}`-R9lzhHuKz1ha4f@mCImvk@HOq5F)G?t>6V;ZfZGVm#v(^${<*w}S$IG9h7xI1H<8U<DUER9#EJCag_<8$ujL=h9@$c~SWB>C$z*GSze&6jFj+Xs5}4sl~=bqi^)eME*sMgvtyBie@_7iccA>8+DBlqGOL#+KHd>9q$A!kfngC3vs5M5iu(xA8Z{yYT>itKWR0~VsAQ-SjBjX%>^GLOPf@wM}#i}Iq)nz!XCB9jd5c6j@(^-1|n(I?mN7)LoKK-Qz-UJ2J@8iia73;8f=pS3+JrH`kYC9so4>x1UB^gc=oT%VfQ?$c`@`Y@#b=$ra1Vc`ly-rbp(qm`tAkl0EP9*p@BCF<*U$sW9_F^ahwl=iGaQ_vxZ26!TL0I=#fnEdR@-9P1rc3gC_;cArUJ8v_7O)7%`3?s;RJ-cYOFUhQc_W(i2Iski^BB#%k$k&qO`qiK{E%>DezHb$Wu-lDr6`v&K>8=`r@mLDISOI0WRJML7JAM|J%>NW3&ovT>Ap{0>m!)&5i7$J6!1H}qE|TP)0NJsz<-$iTC(@M$qUsYzmLbxu&m=L;Ej%UU@PuIM1hqnlri*%E87h?l72xX1JZxVLz1(M0P}eH^1{pxT=|F@(RS=5z&H+(he8=pq&fZ6QB63hojIRXH+%Xv5PsF-{cK;w7=t-%vJ1yd_{UpyH)@uUZa#yZmuf&pbZLcK>w5foR7r6J1Qh)X{~V=-R3b@5V@%zd2a6Y9pS*WjCZ=%$*s@qCtqzR#MLfc^ZFn9oYQPY(MV;;%x8w8-5BiiZPEK+XvfRPk(~iO7u4#wF7y^2}!O^qmZD$5*biP2{N>Q|HK4PNLb>0ryV(6c-#j%o&s5ZQbFFaQoO(5U`ei8V6WD^OFC1!1dFWYow-UvTWd%aUz{DCi)TXy-Y&Nf@F&jBA!jLox4!A}fKd_V@C6(n3Yd_kJooq!Y`Mi3bkrZvChvsemNFe92S8?R1`TnnhO@EzQc!Fxg7$9}DPatYckvkE&>MA^ZSk27H9g3r*FCq)_WU>1oS4OUAa~Qc%v8HzT@yQU>=qHsJgkxUT!s)L?boRbMa-QLXCA#vteep1MQ&>T_Ggj+HHaJ5@Nf{iGq8``#leUfvtle_2sUky=ISG80O>C%$XqbIY|or1jsJ@SU=qt?VJMX2V?E{PJ1AU-#1(YQq#N|4UeW(l7!1=RYCdv9@qlo$_{j4|9&68o*&{#AkAe|-eOJ=3s45q=zBLFGBVGI@aPN_o*A!BG2M?1pqhU*C_+SX{3%v`14bXMX|K+l@zz}?V>wfOQ&~};*g{#iFgVRaMpS@ZekfkJpSjz-*h3Ms<nuOul#hzi&0xW+B)|q<~O<?Kc-iu6p)7=r!k1%t{&HN_%DYCRz={~<Ymd-SqHwUF$MD2VhfVU&>XYu(K(f=MQaD8JR(We3aL8)xXulPM{a8E5AiU}f;AMfKNO;s(jx1#`s9$+|GRNRpNLv4a@bYM%K$gT&Jx%5T*r|^dyNEpOps|{^-T-v6hWOX?AzT;l-#;S58fA}*y?g@#$4p~CPy{F*m8yP2XKuT_qp=fVd_avZpj*lKH&|FbyP5T^2;eh4IThvK29J!1ooeESEP<=I2J1#Zeb5y_`3zL0J6Y1rJ`z%&{6;&vgxLsRbu#zPndYC0966&Ot!ad!rUPonit}#X~)Mep)=YE5WwZM%I%Z;U{>~!~4Ll2Z%V<Ip=Vijpjd}^n%v}W8#x9A<z1@7c2Nz!*8koz*g?TBj1Yz<*iOdlW%EMky|@{^8>QIbCp9QwpC@`G<+^LENm`cvE&2R+AXt%WhFZEhA~^iM(!<qg0b0Wu)P0~uS~&@~;Zv475w`~ur?;nayyzjQx0cI~P^hc~it7d!)Vbg<`y$Q2p;8QD?lfI~;+-v>xyBhtLwt<`#QE=c7^S&A)nj09LW;rEG!p8-kNWnl2IDynZsxuqfG<0?;B)$3l62SVEAu)7LjBot36ce~SpZmcq<5IUq!**1(Q4;f2fJaMBm@GsPQ=MsC0bi#aA)81iCx6Yh4%Rk#4w-xQchH6-ka4j(!DdX8@0M=RlnxSs3EaYJK6<v#6YTXH_y(eXaN#5s8B^i8)jF%kd2^Jq>C3BVuY~a9=sQ7OsZDN85)?%5(y8Es_>UU2qg<U(=5Zi<GXte4)G4G*<ql{QSO9_$%+^Y<FUQOnG;1@maX&UecQmm+7NJfs3A?7vHcro5ATXBiZCbuvroIQhlURDK_DLbu>`6qr*J;g5`g~bQ48iM};kqVZNG14L;a@S)v(vzM2Qk|=<zot7TP24oq5slSRe@Yrx5llST3i*UzB_dzTR3|g?zKZX6J1x3hu&)yD-U92b)+`A3h*;=m7_mqe7%PJAwpi?Jj4Skl;^tBM{>I!-t7;+vCds0GP=G;FH;*ErQweJOADyw1t=5u_&EpbFd*{*B`CyO%2ZgvrOpI}O6K4~YiY+Nd4exh&`>vzLJ;kByyLAbbduapAHGJz=&VsttAb1uwRi^efU>qmwz6%KqUV?dMeUP!rg=E$u^DZc}_Fi7=sODmEu>M<;?z?P*79J8;Z=>CWeX|-=-q2)MqAqQbIhfGYuA~>3gc>p6!PQb#?}biu4W(&|^pF1ywW&H4*43&F#O=i$WWgej%Z8;z=!ppgTg7RCfhP)Gd*YX5u&mT)qr8rgs&VDQIzWM>RQ0h}VCC9|oZ-d?03OXS7-Kx^VduqTLbVb+5+-CQ2b++rX{noc7ULkOLD#-wQ$})c*6PqQ`4Mabtl8CpE4HuX&SaZ#x^*@XICnqsN&|RI4b%-rCgg3wo`{1EdO})T-s$TRMA|g6yrnr@g6876R4_xW;qZtQecG~j)<BEly_pzjj%NS+h;gDqi+fwG;f<ZMSrPOZ>s{P9ew+lDzpJR3<1}<(O9UBonq$0yWX~`!k-yQI?P|Ed#I!~cw0?M%BolW)K_SBa5Tu}Ljj|==%VzS(=!VMyE21-GYceswvPn4|op7Ev2N&kB+$<8zCNlxl^qb1b9{9V-y6Xm~GOu~B#>Jtqb4uNd2c5y9X)9|)8A505K(VYrEG%oFE}_#JeEIG!foExpI14BwnuH0ezd-A!z?L-xW%}t#V#RK3A<m0Lm3LIh%o@Aon$kPEX#&R5(()3+Nk$Oz)rC<W((1$YO*>j3kCc7g=hH*GON>>N0+Fqds|zal78jRAb4STo*AP+}a~zChn2!1o;cJtN5b|IMVV?KGUIi;C;nj&SKGS9KvHeZ3k#SqoheFZPNln6vb#5dyC^LYW=kr9&o*DzL3_pqBHsFYlHX;$<FvGr6_EUw(o{Z1Tmzj-UJ1UW@h}EI+R$r0jXPg7EykgR~g*i~oE0S!1A}YveDDy$q3fZ^Ap;ja>Ql}Gi*=rJ4dY-5NsKB_$ks{H4$yFvfME18dMF+N1ae0BRBHg@X@YiZYSW0tk{WF=U!z^-~tc>SFMC5%e9Q2p-KC6LV4mp>I20>^O#`#!`=nx<AM`USCS5_rMaEb7k@O6wmK_RO!rN+gFfYc{AOeNwVi+{AdyRSs_{z??vvqz&%1o`iTd_k|8sAwQf>x$U<0k$-jUNejoCCDQ}*lnob17!<MjgbXfBD!WV(9AeU2+y~C(v|ACIVV7+zc~Y>()&=#E+be6>+IaMXK@?QCRrLO%54IN<tqqB^RI1qZpF$x)|-B!Qp5FA%Zp_YR}Ky9hcRfO^x@P4#R%5Sja+)6pG>AoXXdZ1QOPfqEf8l#oiT+qlp#sW|Dc2DFb2<JhnIYEx4V3acK2*Tz78nngt#uFqrD2_JMtf4xZ$Z5eZbR8dA(DFeVuH<bC(0;*;<YV6eu>;=pX6%S#^74dLriy%Wm+ZSSq6VvaI_N=Gajk5WLd^$Q$8Zx|s@QxTjA-9k{1|qIBb1@LBmJnZ2g#ANQ7KK)M{U6(6<xIba*9_b;}9&D1dRG(nkVE|B|V-=A@vBG}>%uxdoi!7dvvoy&W(CKns7wavm~{Wo`?TOiU-EgsRZ`7k@@6>0j8L&jV2Hn#HJS*Rp{R6B~gH5b|K_944}(jW#QG#BqUW-bcmGZ=T_#ii`<d~=aan|~?6Xq{25^;7ZWH;Rg$jDijzU7zuRbHYqP`@aU2gOg4W|8Pf#-e3FEZoYnbow8cA?67Z>Kp4X!RESJT(_*dj|I!b8?dZQ@!cRtA^N^maJwpc?b7i!7mKo%LkREo8JxH26$;=q;mAc2CQMLn&EeP)svM?mvuTK50Fl^C;61Kvp{1@@*j)HDXyu7h_Xq6mG<NOgtx2Lq5HvAO=i_S2jWQwFfSpt6XKZ(t4AAg~Sm&$iv!&aZY90X-C#V6(^xiWQKOQTUa0*J70ljF{<3hHA4{U<0oNLay8NAY$7lma!FYXk~V499<AD}JY_oxz%)1_qrZ`9_+fqXg1actq;@_@x-k&d0xJG+<I2mkvp8I3esJZ<t-qJ{BHmLL-2B#avglMue$JSYL<UC-R%+x`F&_KSfPi#C5=Z2Sn(M)|c8r2!loTfK;;cd$i-QWy4Mx(=!E=0y>jgud%6DrKw7vN_1FR8Aroi3W}YVW=?6I_0b~5lFqi$<6LA-J}rMa@lcNj#)fsaK$%ii`}dO@%htfs_L;H2ax;IbQT>CMAKU<O^4nLADae(pz$1(>RQw!)f920MY<Ji{qK}DtV7Rn?V|`Lp)<}}AO{NP}N-)VqXgwO-5o)Ftlo3S62>HT14@wA<X-0$wZDy{CZ6ec<z+XJXw{C_W5RO>MvJ?Yb^4(9h*o8XloI|67ybTFgkOuoGJX8fi$#nw7jo<I<q4c|b8Lq6M=>d2F_Krp!Zev~vT1m5>y<qoYDw^uB7I$I?S;o*PZIg0Eu#Z9^`hQ^fkQ?Y$VakoK#Do?EF;Ob`5_Wb}jSAsZwOI#c<>>kStj;~N(T=tI-evs&gNN2rrelBk#=%dfK(cupivFDK?Sd?;QXg;UcD!2Rg>CEfwe(?|lO#VXuVIwN=d3n%Za6^~Hz+wOpe4uH8bwup4al>aC+J+^;joA04)y{EG^S!l&|u&fY?=RS*XW0`w>*XpaH<;MjQgQ$2lr1^8TsoxQ7TUnyq-nmf)X5Hn2xo6F3v=FWYvta?MKjBq{AlzbgSXjDIGE5Z}S0djt5Y@&mwRi>ixeSz=3Z<>a`|~O=meXI&yB9_f)4=G|<ZSyB5SkL))PG2()4^T9a@gEDW@*3!EBKW<XBeBtUR$IueeT9$~i<@F~UdotnakN-%)rAUwVBrJ^AT31W$tCzYqj%NDEA6zSc<v=a2#>i%V|bZld$gq2bmM0KDY($uL7!S?`BKpFPVg*|hv1XjZ$l^V3l>lcuVmxvLcyH0|!vZ;WQ%b6`z$tp`@LZ%UJdUO_}f>O3*TBF>=E<hr?hc*~uCv#-PTl<pO#yUUr`V5(L2wKs6oMOapz|gG+FLK1rog3~B%ar}~i(j*)A$xR6(A`el%t3LRGD+deXlketV<fwx9-~By01U<soVaqPRChse55N2g^IsjTf(0(<a?-(FG`9$2y&gG54cM$JW9})%|JVbya#_bV@|UENuK_6Ul82_>54`jw$0CfRC%BXX9lv3f*`MR&>K3MGzbk?O5&T;>wbQE<e#1YS^cP?R46t80y}_ms6jH>zT_G&>WpIkGsONE&84}|KIZ>bO)sv##R&R*B3keL2kLg2ZaF&bh*`7#F1TtdLY}p{9Y!bCN6NZjyKQ3QQQRKzNY?!RF*(2g|{RY@q!@$zW5so0m^9_SgCiG9WWT^d&NT&iykCL2Ppl+;4lh*o$@l)`lWQSmV+#ZY{1A3>RWaVdeq5nKVA#hMrLd%5-3|j5Rd!SaC+8w%UuZMb|<IGc-Isg#U$J;zYNHZG@i@#rI37Bg&LIWHTRD^*z;}<|+%!XtN<Sw&1r@5pK+79V6Ik=*qRuIlI)Wvu`O{&@MS^jn_Jnl_44(|5}(wR(MZzo1`zsJyBdA^yTP`Rr!6LPAyT*G+H;EEZ*N1Ry@Q^KI~pob;C8n1)z1U(!NWj2}pINClrd`lu>R}VSUx|_}KooLm?bNxZhNJ@VA$faOW{`guhTQ0B|_;u<AUUDFQq)8Zpo;6myt+ZzU>!lw}Td)#5BKbAJ8rh?bLz^&z(nbN8#~25<rOSYX4~raO70y+z22su%VKBb&=QQkuApSQ#f4+QqK&K!BQvT6*GNAC{W)mpNGwlL}y@&wa7BOM>(AMenzvqz^JV*9%%3HuGK=drh!n6*VswwnFkCVJq1lmjzIUd*n>^5x=K<W7k6`E1n_0^~1#S%*0#38VgNZ!NY9#sJ-OdQ`a?aGiZD*&>F`~5@;8HCf(l0N3YW;;zjU&lzjY7)l#SP}JaI2zen;WiPa!LVX9@_ww=$fNB3fsJn!wgFFHo2OzF&PO$YCgo+?k&<cs28~08183TQB{T_`fKh;aGEINcmNlC{O^0LinfSp~c#iA!0^5^hjrQzNPP5|3#bJQQg^+SpL;KGXAK-OOPb-LKWP|&$<h$HlcEr#BbdomcipSQzCCo+Jv*UR`@fTW=q2=NWYM-4G;iF>U|J>EM_;M%zJc5yrx2B*lj8vUy5qkT(iX)ea7D>QoT;CCiDIhM`EaTV6O$bg_ZK-)8KIeHgYS&268GOOGw-K(bVq88S1Npu(z|eSyJFvvR4uCLq^H`2vbWWrEsJR$f!5)ZkY`XhvE_`N(PPMegYe5x`8_(!9p&@FJZkr{J$UGb?rF8V7-Z!y*h)NN409k66AA(e!XgtwGr$}1q2>O~q9PXAl3<fZodTl4$2^hb;q8Vftp^h?FCBx5KG4QDWmx7qN`GHK0OfRFzRi5gOo#98gY96>*a)E~}!pYY&1+{{)0Q*&>tf@CTZxYccz_*L55>u^Q+9{a%coU*#3mE35#oByXU_|Qr4J=HSfDH?f%vd2v1TrvuPjza7FStQ~+>PExECeWGjdc7;=ncQfO!@kqZ@UTWk#VlZykEZeM(!C#KmW~$<_kdQxDvo%!Pj`IvpedW>A}C{{R^*M#Te4U82&)OvoR$od9&(oA4YHtlF}XVd;e++tkfb*iSe@-r`Zfl`WmhP5Zn1PP0@OiHoreg=P!)ZXtD>g8s`_(^U^E<iAl;lirkix26_aG8}w1Jp~|57HDl0CvHU^6C2-Dy3bGE>%n@^JKJvJ@nhpZlV3;ZcG2sTTAoEMfGPJ@CE5Wl7%GJT5YfAv{B*lsjV~2*E44zxv^8HOZ@xXGH4B{Z77IbCCO?Kw_RgvPBpH<9e0{cfpJ}`)6*qS%|Areoa<fF54MwZg|LGuA58__ujM(fR)qEAFfhH$1W4sSY^_ybT7KigxK37*+=FE)M_8unfIGm6j%sb91rB?x}!r@S~>p@TZ%i{u<;4A3jKzK}<lWCByb0mA_Gm+#5**<5WHtc2_)BelR6e2tSML&?Nxn_^>}O#X}a{VMYw+7r|%mAy>frldO?IbwmFSadd6ks0}2gGVmge;wAyI(l_tZ5tcnzsSM)(P6=iAnhq-vpM$gyb*bDRh;Ob2X%!bo;bqUN^oUE%I8zUc-Zt|I+Fn_DHRDuhRLxA&*^>ILEEh%r~aDcB_}xc_-x@_x(isBbSS!+n?C`qji0+|jN7&I+<0ky)l`dRgKuB{0A2vO&gwdi^-Ap8HXST|ta$^_SBvqrnXb|(x}K;I%d3o@N%`)}d6-RxQ6vtD;=cyCK?rm;$Eb_kfeWCk=6Ud}SSRqPbb8kOwh_tJ*g~hYN;GVUeiEZl8nftYs^x8vvTXU@H{2a#q>`h=#yGHJR&gW05G2)atoNKAosKy;VC(^iN3Jz`ks;fNo@{m%y$#98y5b#!njYp(g$xuKyHi2rnHa#vuwDwC*i>(i?V`b7;mXL0Cu*@3@`mAAVF-Jmc!SeuLu^ci5h950XVJqdHXcv#7Q;K6X?GtaGMMk7?_?jJW=}g#XpEhd0&b3uYo&=35a;$eeKZ)>ilJhj-SpSQZW?35d$Q04$l*8qJ!LTaLU&`fa;f7)v+t(Bc^6?8L=S3b9-pM3u1^#{OV~PUp`w+J66S_c))6+E)&yn(*ZUJ}M05`6QZtxRXG{=*NV&#c1MSs#8z==w*M78Mjo1C@S^?)>Ni&9!UBfjfEy?5%JO2D+N3AZKE$<qsHNj3{qWq)`W55RcLQ)fLlzAJO7?*zaaH(Sk%!3vgQ3!fzcC!z@#2NA!%Uw-f@&gb8XnEu2O)rnivqyDcZWsQSw&Z}4Fbg-XbU?;ghQ+-9TLR)98^xvOgD<MLkaFlj+{Bo4n>cl5b{Wy>hWgsqBu#M?peqdyHKW4O@MV4*FIgg-^HA22&CruHXC4`PJSQF`ZOOxc$V&&rImK~CD|`qGORNmtp7Z^u;5Gvl&o=O;_(7|6Xo7EMrZ)`BTvsRVYlRX>S{+Cv_?Y70O3df+e5pw;H)AnbQpm(bl)*sB`HQeWzc#!t^X!LM?g27d{}})zf))b<8SF*AA%>J%w2+TPGzu%3bz2hcN<hCLxl}{dKH_}dkbkdNH^MV^*RrWX(Hn|+mR>BB?Aeaq4q<7*HvL*Jy+I{#zo(6wezKhBZOP{EP3=+oc6mt|n+hV{;Aw0m0D#pog_;0TuR5SiDjnzdl=Ie(sBRcqzoav#HS8GTKd!`sqeysxt{7J)YNr}D#({RxrW$s<jCCObqk4!(-8tmpq#Of{8?I0^a9zkMX9na<IqkJe|2=9QR~R4DtU{%Ee`&2=O4x%qbT8lM&hBwu&;jM)Oc3V6zu>%3Ps>}fNbGd2prjzw{IHo944GD6uZ7zA**B|k1<p*|O=L)!6r}lW+^y#?E0SHOWPnY#Frpv44o8}{qs}ta)5U<NNqUlWtK{IfeMnW@bMh*%HY!QdE1cgf2Fst>Y^#<Ze!@z9e~I<H-@%hXV|iK#F$d=XwgzQG2tW5SK{fv20LXFY6SCq#1t6|@O@*)@G5+c^T=0{51FOFU{|p?RadB}#qiK{Gbt?D}lqLDpg>82D=BQ4~_;*Cx2F=tIvOh^{7rkABIf_j9BBA(_mxZUctUn3apmy{UaQFHoXi=1dr*mZv3^usPRXZ%gvGunowws}m6P9JC*ggVB4_-HUFl;s&7&I9o_j7AI!$)gK$tMpscD|T9kU2X2FAdvbRrm3?_Y9YSC4auWHI;Iv(}CZ}%rS#91f0ah-{fs$>`HnAN;I?s2M(@DgE5DsPXg572?1Mp^&B+xLd-*}g5!K5jjYk1;M1UCT@8F(?4!DxVL;(I{vP}P$pgZ^p`}<Rj<wIGvR;ZW?Ij%sV;*J{MNXj<0;IiE`(Ms!AEX!PHl=}H43RvyPD(O{pz2C%#UTyA6sF3}2^2UP!hN_#)ji6FJGy6SyBata*+pd2QSVh{rIl>|(Kd~mmeDeB<!j=|+XMI}?yOYH<kGVGMHQk7;Xaz86t_&gu{bC0GzGgm_WBzT`uVX4ZQWf>2h+v;lTU!Vg~K)Z@%aGt7hP6MgQijj=V7~<C`#o$s3z2p<gU}>p*gQ{7HYTwxt7|z78|Q#3L}7~^oyEl46E%km%7a1aW-0p1c894LR}p`C^?cDyBN>2@OC_kTu@>$--SYzx{!EF(V*E@Cgb4<i$!)Ek6}tkX34M4Jxb6{I0<;lM;qr*+N$BtMdhP8`!s5`#ut&SZ!rFfaVs#X4OsMzEy84#>Veqt<Q}g>o$C@9FEXQjiR0w?sqO&ng8BrCMF=QQNLU1oYWn2><R}3Gz7}M+Ftx})=woq2bcIJotkZs=042sm@*n>}oNJ%xQ}~!RREikD+z}qV4%1e%pM~F(3Ew!1T#nmrNhan=Q%!3RuI%#tTHlx&EFYEiiKBDk$3PbZkEkr!7ZW1I^_L!$Hy1=)vKDpc`pfwWJ*vyljVJDf3G9?WkV~NBPW<Zt`P4ASfO7YtCdm(5WVPTYL%C08u&+E#6w&`EIUS2OLx%37yq1`?Ja_j=7h>349!`5FqYM8eI(F($Xlv`St$=j8nwSeJ`p61_EDv~rJtsP>LOKS=3RzSPs_5qwcdxcIqGBSS*mmcGTw(dj_!q^sWF{x<&2j3;GN8_JuvVPTTe5%Mhuqmba=zCc{zuO(-p9*i>Nl`wiQ94kZ}uz{Nsqzu<T+;V?l<`s1tOn}0?DDos-kbU!D$Z}#{RZ>1F8-I{2=+;e6z-<(1xgsr@r7WBRb)_N|F+Qi+}|H)CDlksP}$J%=Z#?ge!p|#%dvRfUY>C>yzXm`BWgJd~PZhwI9xXWDI)vjU)!el-Dc*-G{79#&S{qgj->!te5LMYWds|AwH|?(!Kosch?!mW{>+()wPU^rEe|stuRTPBfRn~rv)X--%wKhT8IK%`o&8jOK~kz%0$W!3G39Inq%qDvG(xJ+md#Q7WnbqPEuGY+jwKqg==*&xdP}bBL9#KZ^@fXw|vu7R_I!JJ&F#0pBz5E(#h9n)w;TBu>3TjYd|pal|u9_&TgdtSNTY6S!XZ`)J`F|OE8a1_&=<)vd`~@id%?)LHP|%NmQLW)&Ye+9u&9&EficL(^Ly5-4wx7z#|bd;21Mu!HRrMzXrT}0eD)gwFTiPTyPTKZ8nDlmtC-Qh2sIA9Xl>=aXdeWCX7#v<v6?Ncyz}2lwAh;Be<f%s+oyP82m>%F9vUyv}IxzXEz(A^ud-G$yDIcR>>g@W^r6%y&wtEZfXxDivR>fEnz3j>J<k<FNi_z+x=++-~R8#N5Ow1BRB@{S|=s}se+#MU~hOx{t;SI?HHJC@lst?<IL$LQ6qMqC2+cxFsB4rH}Y*++sL_Am9$B3YTIdMK;?B3hQlIcgR!AT6mboq;Dj$|*nK`in$qO%^QH6+VRmD|NA{jU#^JC+^9tN1i@IXIRd&e9T!XLv9nJKl#sA7-^*su?s4K1k3R>$ZyHC;v!UHOru>f34_Yoi(j^!tX8U5z%f6Sg01$Q1>?q9CYaRB|xLf-|gb^7@ByXlVXMJLBR?g{jtdtd?>E2<97HuPep_i2?JRR<wU>eIrSVu2oak&Bl}U#or3q})FAF0&ba)wK(@0ibh3s&9JV>8mj+cgPB}Ez3oP)iqky5YKE(7H>;QulSUSy;lKL@A?K=ho%VQ8<SY7VjNg9pfL7C)T(yQ{)$Ce8ay%TnyVe2B;k9rTwt+3ql16gX*4R~(1;%tbOI5VY!K55)=xX*si>_0S1>Miq5jSz3pXUx5+y6+&sKz-P7Djuff?E|sFu31Zur`uon&Q0jLcGrTp&(AG=YsZE%M&ZMWqFtb>Adwm{q$^yWsfXVcw%Q`Rn!qZq&+`1g?RjiR>p_og~mTJRRM@)=s!6dgVe{S8Wt2o*P)Ud@o>n4hTd~80Fxq_WKe>C11%feE<*H6<y~>6(pPW(%Gn{xvoF5D5QjZGkb+v^SeS=$g?;4-TC{Zh3H-jQ?>F-_Kg;7QR!o|apzSB^CrK=TwsCKWCWTe_rUg~tZ66%72`_lG()61)((aHA+LxJH7Dy<3BNPGCCRYJ<1~bsB1Kf|-WWQSZ)ksKxr@V73ZdyX2h2V<X3Aux7hFm5Q+qVnR0s>M+dKgPu){2U4iBnvRIOE=l5R#1;O$_vL0go38T?czgl1|~*`91u@~DOk724~MO5t^-`1GJ7U$LU+bX)|S`}*0LYX}!HLnsN+06hO7p#x)Mpfy1$;#wKWJ>_D{ojW;jMeZkd*O)u^&M@OaSb`h?U%{^>oOk0)qM1;k03b}N*aD^)Ksm%yXMQ9;iN!}Gm0$bwWR)rg<6>yO8zV8<q0CZ1cPD(@ZNB#(Op_@rfY|xS{p3Kn!~pkNqBwimbjF$nK{8jR{YL~z0&wx8>G29LM~pzo4oNUjpUTmrRW|pyrS^6?y!l6Uv1qzRFKeHp29}*b@)h8gjUZdDIY2jI62b1m;wZ6IvHSt)65-8B9FiIrgAiI6uZ)&B-4^%-@tRgSA()xqiy(5PGm#8j6Su90!E)r1&b7(Z-G++#R1O9H(pEocsExO^b7pZRsA->JDrZNLDcBZ~Z2NN^xMLdZ+1SO(Gi)B;a&!G@ErUY%&s{eh%)rq+jMvFn-zQz(qZ}|@#%}L%(W@i*>y!r23y4CFuHHPbgKGd=2$3o1r4Q!QcEhsw9(LXgmbhrz%Xv4R46MPV0)CDo&G^E5>P<4<8#VC@VXgUi{&G1`x=A+xMKaIMw*yVa$gPWAGJ`Sf`ttkCbBrgL;Kx9ok}k;)Mjiu!b2_oX;UBpgk*BVI?fM?><OB5)axKA}!+`T(zr)OBcisb4>$Fa$MkcrCbhHE%X;p?-)F<4fGhjOm^-4V6yAZ*E!md6>_+hu(cXAZ=SFHBo%S$O}su1uNPpXL8J$K-FRj=p{d0cs+ojSEf|8TAIt34pClhdpoLDRqnagY^uNv_h?F?(80<+$z-e<H-)fX}ho!@f|v9VMT*kNsw-?L6&3iMV)i_!LkOC~Id1vQ}5>IhL<{NZcV4LEj3!z18R!8=@7#qxLKs)&1rw+F={OP)R^?0s$VqyaY@<VDXrP5z&aJ01k<690zsh1fFRlh-+{+wkgB}J^svnC7d0ZZx4~T=balbqqr*G)IO6<zc4tRpF=o!kG%*Sx5doE7@GHkv{Bo(P`bMBcS^73jFR42RXKT8(XLZFq>ca*n}W)hNk5^ZA^+^4tf$~+I;0HU&ooF{<VU0>Qp04=<0Zi$AQe>)aQ}gcSsmi5Lj$(CbBFra*gT_lN`9V0UcOXM(2V;>m_WjTeW>8asadOHrH+u@?^IBL;sbzCDwUu`8d0({(jy>Nv&_0+)IMsRoC@LQ{pUj>m8Zmuy&UU)e;(*97Guo?rM<kBS522hh9SxHVE{Brf(N_=K%oFDeSlb^0<1;=h7mp|Kvx^Yvb(1dMve>?sZ7@TZUB=^QBpx9<$lduXiKhBj++Fp0u#6}05bqI0CS|^kE6cZx<9<Jj^Wii{BYbji}-Qk(U_jqqNsmY4chCeV9uG45PIN!58q6%A2gM?v*X@+=c&jeOItS!f#;HCCkBAN;}F>0R*<WTmNM@;K=---q*`b<?Rx;i(YSa6bAq3x%fq7?Rmf^@$xX0H>#SxAAq+({S~_pJndIvSHSmLM9PC2k&`Wkc5*(81Y>D6;00E-=9QykVmrqg*1jF`pz8&7`*)V^M+W%ZZUcv2&nnmff^D4aBTK(3<^+j)>6v+mI8mvOLCLK~32!i2Qm}NN_BF2a(<pB<G6E11n(^m1o8Mr6_9_t&wCKUjHubHjQU%3wEqzXu{@S-@kX?5g0<v_3b3gZ7UEV$qQm|T6Iy+03ofe<Ys4u#Q%Li3p3I}&K3AFzsY<+Il%tQVq|*V1sg4+no>1AnB;>*B*Xn-pK1DCoQ=HTiin<khYQ^glXO_NoKGV@W2WBRgWMkpx7D?QR$1^Fc)fne6=A6^6^9$P$1L=tk-41LvWoV#d8j2ndEwl-vtNr16zPqTVFp8!_D4svpcSb#w%ZH2y?XN!H;0FvV0SH$ZH(r<)qal#LFb>0Bm+@)?=59^`D%eJ8N^NWRToDCGAJhlcaLCQQm?_ZgayA1QsZ0==2dpi>C$uXuFgu|8}>bH45`-`l)QUN-6mh5Oh*Dgk$i^4>}J`EysWSh>GbI{QuY3=b{}Bhu${g*oXAuZ_*iC%j;_j)^VJ45<31l&Slf;@z2Mv4Q}goK`ESCd(4Q%BHtxjUBCBN+E<?Yth6B5;TN=RY<g)y^%awpyADlV~BSJuawvO<dk8Ukt=|oZ5=^<JErC}0Bf&o*LK3ba*Zux^Jd2C5@8G1GzXxa-HU2)T-HO31%(g&A-9d+_4~prsnz8-b<wf5UP7>$1k%f!Ja$oEpHBGVb_3cUMG(l==y&6(wKJ+p!C$rJBm=vNfy&nzaF$<Tl!l={1G4aGN*{*8Q*HC*F7~~%m4%LA+;$~z@2w!<oC%vAojbx$dHUp4NG6b#l|q8DZ<S_ah-hk68L8jJwkM?ZR~LDgJR8~tDYbY}s8Iw=yhwfUBFUTvIMzpQFX(!VVq&aOKIHufqzmPlRrefUa0ie!w9Y}50rj?Cyab3K5j;@T6Kt`^B4ML(hrOgZ<R%F!++qnW;}t#d9}lOV(%_z_Z8}5nT`Rse@ygW6Q-&Lw0Gq>ylcG8HNuAP<|H`#9`4;6;^XaH8o8BL;!tCz5o88XNAlI_6a)2Pl77&gq7M~p^^gL#e>(ba{NZ@NR;6kfiN(TpLVPq2D<RnLqoah&04I`%C9Zr6LpK(zx5mHIx$O&&d8tCOloV4#O)4>ws>zsmoccdc(YDW$oWP~6pjS7fS675msjt?*>z==OCPBkQuOVz*1aFNBJ=AChDHk(asb}<E~5;Uq1A$`(vmbiu&y>sOAEkam{>a!SJEWwKHv;65AvraaiIp3o_m+Squ<1Y|_pdFY-?xuk?PdHwraj`4w(*+f1EGhu^yL325&pkUG-;CHEGGRoC0j#@0bm-P|!Uem`)!A@kJfRwJFufAd+8=WLAz*B3bFOxdl2AhdzW!t-Q>)rg@J_o+KQ|%V?nQ<Sd>9XXt;vbINBA^NYzQg<?+RLE(_^i$Y+7oKwOEHt)5COdDIxAlToeWP-7hSq;~Gi!-U(s>KL9a}$JFuF4J3>=xj}9SgBw+hKW(F*<6c9}gRVisTfbCrk3cn~qBce0equIEJN-~2$3IZQ9%Z}=l=@Nma25NBHuwdGthd*sMIVEQ-udJ=#_x1;S8+q$mei#7nI`Vw<<?xC;7;^T59{46-L>1WOxWfNf4V@IH~IZbD&62aOp}RTtjkkKZ+g;usfd$Bd|>Rsz$iEjH14C|IES<ebDF}(7*6HQ^FD2&7?3U@1mA<7wP2XfS%BDpRA<77P~I&DgPfr)S=QY&v}zDV<G}{lLkt9=H%ija{Jt2S|A3tx1;B&m`Nih7H`)c!VsqvYrzwx;VGr|TyFbzgz*&5{Qk3;l!R3X6r1U)EEBs{4dpy)MYXimBkdC$9MSc(f%dTC&$azu;UWYgvCkA0$NoCm{iji}?2kz4T+^1(%@~z<wT|M9GtN5197liS5@sAooU@npXB#KBm)RJN=%2!1RzmG>X9dq_@!El{mi|_JZFv}bOg5&%fNq+IMGyxX_N(mihF{!j;_?gasVpEzttxcn(PrQN2DhGGp(ovM?#HW9$XHT3VGEFWcJ$y&!OerENyb~=A;%Gcc&>5O&f7laMln8{!D{4L6cn}XiQ0T_Yo{VQKx~zP<^LeGkoKKWGfJm>Ccrik2?+ul|OV%fx1~)p`UQ30h6IysTXrXmoJF$FyM};$@G|+)yM3~ffX8!rUwDG_qCw)(RKf$;OFWOv7NqT+?M(ZzpA;5$dj;q9woz1O^0E;cwTsEy&kVEmkQfoy-lTZh!p6^u;s^9?qk7=V0XhWt0r%JauSR`eBKP;tuYRq3KlWbR6Y)FDp&w6@bJ(8!HT9SIS7i7_?jY_M`2UJAMPve??6-@gXQ@L475FO;Z6=31LZ`uRDzO+a0r3=K6SOr#C)3Od$1!9UuZUPeBF>w*34p}!wQ(gIp_ja}1IsDl_e1iR!vTKFpLTaWN*-%>2xp6A%qRY`j{no~kSd@B=rq0?IwZ>RcCpf+hNyhx6PG<;N(l~Y0Bp_84AR$l#Ty0-8DuFS1Z9ezs1ZPsv(5jxNP3wjk=k8*&mj`&tSb<*8SPo#emhIlW$(CmtTDukmAlH=l$YWns`w<YD6Po*%*@Kl$CTVwc10~W#(nf1babT+=2p#xZK&V=_6Q6(<B22)V0mMT9!ippqFxvsmw*;1~>hYV}q#Z~?DTsU^BFaJ-=m^O1v(lz^p+ETNAMCw(5Wm(K+bggGiFNM&)2@5({l7dlNpvleggR;q<>#=-f6b8~Fmrt2PM8h9Mo6$Pf6UV~*vxVig9f&qzWCo0I&<ao#9f&d+h7RBK~;rE<v91czcP%7CJx#@iWBAFitZ~x5c7W@1A`l^;@%rF5CkA36lpn-BSEE<bC3`3^mdpP_;Wsth{oqx9L~eYH{ZN+w6$WGQIuHGvDRW5H+mbNw_#`LKGQs6EHkH;4jm}}Eva7~ZoD4Wc1G*b(_R&S%7*)Gl?W1%NH^YgdxfT5+bb90U3})|ga=iS&Fw$)KZNQeC6>tA9}yUNgpj3w%h9h-<SKc0CwQ=mjBHf>moDC4>M?KkqIr~hrB5k^ZxW&A2sNn6iI;|mmYX0#iom!z>LH4Ji=i#UU(4b?I-_rowJO1X`}}DGuwi0%<HQRtgh=c7y@QTcbPCxOQ}8iR^v4z%Qv4&FaFUX(Wa;-cVBR+cD~2Aj5V)M7(JK(t&hOK)``B1)i;-@r-BIA08g<H_PLooHgnEG>DG$IT_V%y($v7TGgg_LaG~iyDP~&f=aCiV#JEEbw=$xMcwwy3~30Rbp?eRX{6J*F({X5KqTp-Q)w9tU&LRnId7FvaSx#i}l2U@(4)x)__bEFBga`$muR7MGybARU6=TC!dqoe%wp6y@rqI%8=hde0czYZ0#joCYZYbi{Tpb^}?Pca6ro|IYZ#;Ngww`b!+@@lYeN)R9UJPQTV#<!&yLg{w;7MnXKia~OKO~LJNUv%4>qZ=UdToL>awBa7jy$6adb3jkWZ&g=gStDfo1(q$b4_j!Cn|VmQar$560~M(G$+e5n&wZ4&pso%kCzBBvg>E9+?&saJ&}CB9>n=#;17<UC+}euGBofHMJNelaOOj}UR5(eg)IkfsvT;rtEOlsZv};F6aI@CJrS59JEwC>Dn{F(kByY{GBNhGTm@mf|eOaRiw8}0LtWXMFt%$iSI`er1lmw<Hi9w!42`;8`I6}(LS|H>vNCS>Bb`M2s9LR&zR1deXl+urpPSwGNTrdZRR5F$)jdi>o=&^KiV5$d-kKJC%ews#2>TrR`Bmo9|JUr}gAf-rC0Zf&!rE9$QU<d7)s=?m~MOX?3(So8BnT<d86=_0|gS6zyBzPxHo~?@XS=&olEq|DpqqQk29j6h5-Znue>jjUuG2Y(|$~Ne5Q8dWz=hR>7<y2dkp8zWs#Q|?lck2NIFT@eOg)`pyJyl}Gpoj|YcO)qAJd&$Or)sur;h4C_T@INj0dSx{+VML&_BvU0;V3=2akk6?@McWarR_@grdz$rHqxp0x+2gEBWMdd<g+&!D=7JoQCvo}-?eVjK`3i#j9i9YO*4^zyZ$moD~`6IzkTSc79z4hU0<_zoK(o~VwZ1YxI5;`5mvo;L-4lg+u?8h2-$K;_P{<Byfh}a@_C<5v}?cu!Ta2b+h{Cyd!I+CDl2DC7x$(`)!G9dAi?%aS{M2Sn-LlDuJ$-JTm}vMbZFR5=ZFY;tjX@*7{<>j=zbZEJM3CYM*HIb9!lY23=v4#Z~0`+#7rmj?Eo1^bV6~BW*HV3vlvb#^V;^FPJ0r~w`eB1XE>4BpwIr{o?>zFq8FRdOg`G>wo0<0RQ>c+KyYL`B$hSZ_7Cw-5AIDy#L5})9!Ol-wImS7>eR!@>FK&mnQP!dTc{RUwuX*LPe_JWJCAxqwE+>TSwbm%i@trkEg}iQDIxx0t|Vs%&Yj0Z9PoSeF*Mp-{H@&@^`-N$CEPy4MY5>0o42bzpYRb|IG5xFHfrbZ070o@WlQ#sF9hfo1(r$3Kg_k<uj`xnTLpFEq*2{J-3ID!HoSZZzdzd;ACj_iO%Qgu+^7Kt1znQjwT&uNa>v)@$PJLDayQmj=oe>g+jp5mRI?);>z7^+fwJ?jbVl4Mm%ihf%i?4Q20(gl9}3SGsX;?$F(~Lp2l+J?TQNG=R1$bo9SlhvC(Dg|C8emaT_@fY7!^&3+-EQnzOOJ{X2Mqd$b5!32tFl8P<{JBRNm$LgQcjDvHOZw($_+GUsEXP(#Kxbn(p)djzPA`*N!((q0*}_#1_DEH~?(fqtee)7<2wW_Si4A3hF@5RXKZ{sI)^_`IW<C&Q;;bf?yY7?sQ(2&-PRf3rti6qIamf{Ys$D&Rr>G(h5a$m3OAQz?t;T`k+Y0IgP-2=yDFKSP^HZx)COd3d+Upq0H+SjFMj_*3l0X2(cLChpDbFSE7bQYm83T?_Z+>5acn_8fC|Uh^+IdC&AGi@)sqxSjZuG`{3<S29`6ym5YV9sjiVVqd#@16dSFv)fIfugZ34H&wR}c0qmpun_m}(M-^eiKuKu*2NTH81=eECy(0L6OfbtN0f=oNz1Cp)qxdrB6M1fZ>S2|LO>@$$RbG-wSef~UJE<pqF)|SUulz{ILyN)?*pw?%H?_wcH_3IFdD)7zWZpC1O5(~2{5Y1vlcd-}+X_3HDd>1^1|+#x6ba2s#rY~Vo@gr@Jb{4=7v#mR-NA}|yn*yt*Jmzl2nTU0MW$^#I-3+}5(V|V4_~Z$C+D2$AbgZ*t%ggd+s0MYf2H+uvxEA+(hv7U<D4$}tAa}SRT;2M8cAw=$KWAf83}0+p|RXhSN#x6hnc1k_9v>K-QE`jUMukx2Ix2|6RoQZyMXk_J^`2(CG|p|alg^z#iZg)U#(iWP|LOLfkH8`Ip~c`oGw8egxWe!nq}QS(b}?-;k>+0paup9bQT2a{@g7*0Bfk)oU1CbyI^l`0kEtcqxvxhmT$iz`Z=%PMvTLNX9gz4Tkd^3R2bdL?(R*?FG(Vl;3n|@f9XGz+5*S|)&h`jz~G?(2MaKV(S%NY6rs}yUB>uzS_(BII_;Bi&KfDSRZ{t$t@P(V2M1Etw{%wOufBb9*7>&jR|utq^QZKOvqEX%Q;!x#`PKf%N~QG~->apOTKX`~==Q}q>3jGjtv14tWwJDOJ6Ix=>B&|88+NBq$ioin+zW{a=eZWn<0QWpoR%<f=m*NAL6WGHY1UfzAiEtE0y4}+70%BIoJ1LE*X!4lc^jFF5GDaRii%SgINqTu%bMlw4H|G^<byvax6i<c&t!T;T~=xP;e2l+tnOjcH=*O8G)p#WF>MX9ypP7Wx|@qjch`sm1MJ~JHz)u?6VQMiFmKP>vg6(Kw}k%;9&kVy;9=AhMNv(0Tqk{`DUp5y8bUVB(|!47OwpM-?$b={sXzjP+d)Yq+gG~xc2B_g^?c{Jg)nZa!t$+)k;ED$gTH4{42*Vv|BxVX{H_gL<I5`|>&NUuZV^e7JtFA2mXPa|R^o>dI&iqf_W(u3w^y^}+GO$M^zZk6TvnWRhMx=L>j$^V>9>A>_wE$oa|-u~E>%WLG-Z}3qZ*M&#9iqIMeskwK8MdhS4;8y{yQPx!-VmnJq$p#G|dAvC~$n}$JAw0QBY7w8V!j0*Cs;f)ggVfyUWTkb?Ih`qCkNP1bdJYYav8ZB+^buF$yFi@rlH~<ROgjW2BIYQIC*_{e$+sSEh;wH4`d8$c#WtVlhd9vSDPt=hhy}1I3jHqBla1mM%{v3f&F<2e(May7PNm1<^)@)-H2gj_csy;lY7K1jik9MMVTxJg8Zk?j3b-ge*)EL19s;sAvl=1lJ)+92gK+NXr1ipu)faW|o>okC>9AU1%Yn?U5oCp%Tf{OgY!B>6UsF>R`~g7HWcT$L)A1T^KRl`4}vE#BtkoOx>wufGF*04{wAT#1aZ9!7oFWbx7I=OcEmS?RXuZb|oSLwEr<4KmFi#KkQv$h3N)2r1A8{NW{TduP@x#v*`)OCc4uY38jrU)GmnO#4=h9sk1DRC&Oy^n(K2<#&c{5{>I)mZlrIh2TXY~T57)FcXcyVCRo$l{ZYCWVk$H-3_&=nD{L&Si|Hw=*JoWz9j_}L&Shbs>niW4Zj3vj<S>j0Y%*z>INbhB9TDeZED_A&D|8tmCc1?XmT@2wLEHrw8g-1?!r~0@S++v$#r8{_{xf?HOJ{rYrU$=vCPT@|+hce2xL2sUYQ6;qP3Yx=xxZOMx^x|=B4v|XPQh2RSk{OA${z%TQ&^G&h?Y<RLIk1tFpU@vMSVie4JW)Tl)bCLnsF8pYN80PbN%Dma0pzP%;nxoM#p=yer-5D5$Muf8XC;yj@J||$?^%SMvC%k(3h4)&Hpa@uKDn*_0K+^?_LlEXcXVQ7=M<8FjAL{E~b56QH&e${bcGb??E(ZvtfwdY&t;qR@ht&#yAg)EKt=hO@pdS1ET>wg>_B_P4fnYP1vQdS8*v+st?PqsGzh`uyBBg;15E&2-3sku{-z~rG%%f@6Y)!p3tf-{^c;f-5d^+oIWswR?f$;P~@BMG5<~l<xQtJM*rJs(<mRySS1<ZOL$eEzPQ-Y#!lyQk^cVCSLM8)zF=HpY<36{{t0E|UDkUqkHI{R^+9PLc9kq`*RL{K`r6}t{jTQs>=tbMvCYUQX=gI_WnyglJ#l6A{q#7KK<=Q8>~y|jDJ{@q3GW0pzqJ+@{{9My2;bz@h|{0cz33AvSfkNsCal2+svV&Pfk5t+bs664JZxmRK`d{^(ztc2982C8<94R`Evb``8c!O{#Jr9LBQeukEY-s`-mD|h|4|sZM^5Gh!dP`VVPvO7HW>eUB+3TmA77UYh{$39ca&uv8(ng=oVJ2R`k}!=nF~d6qg(?F%p9uQ-{XmUWhx#^@al{qTgb9zZf~BzWJu}pxQb&v_~I~FJah}x1#tPnbSLR8@VgRVh<9QM4K_E*`M#x}h2xy2eqegLogVM!ewwNm3*bNm4|n;C1n*@YF!YV@`dprDzBEN$t|x-_WL($^Im~BIXaK@+TwH6jz^=G0mMfDapJ3arv{u^^&WC&5#1AgIsn<}R462)w^{4x)y3&Negn*lHuWRXxz=xxAM}5%{7=3kb0o&@Nl{hwq!n96`R8=!?TIJHhNTsW>Y5u%<6)JaKN&W{fuC-y2u4sN~fv-n=Qk!nG1hv4W2a_9d)W%}MiFPjJciLD?55sF&E{x`tOMA5IRU(UZ&qJL@<6aH^ToePl6P^M#?%g+W_9O!$zzGt$8Xjbd0HNUvz(5=U+<r7GGP8)cLxHdHKtP1WlVrkwhWQ_cVEU+PT(H=EI-TY^pQ-X#I3sQo_evM7Z8ntVE{Gs7Hl6EsKoRosy@BE81#5G!t3}gg2hkBY<gf>aIcMoe&gC?qklRJ(4oCcc>G|TlbTmvzw^bAf6eVGB>6Rw0uUs12YoS%7Cm+L)GD2{o%ZT6VR9p={he=;PE{}7*M#VJpV`TBCdRM~$5>J+~wM$y{o2s<l%1`@zq?Piq!#bVvd==59>4JM?8PCyANB{b+ucWNdnJtogHK}Y^#QU<iJM-tBoD#ZcUrS5%q83#ltKE&hu*hVg8sFoq%7ovn-(TA0;&O4bOY_x~NG5rJYU!pL>U-&IP4B9#(mU%djk>eG6O@-R2Ic@>Q0((r0<uJW3>;4TX;^nB{r9W%VU?0PPZxtH-j71mTR*EK?O&q1x|!osY;x=h6#$5+FyiQ}?L$hR)@pgL1%I3{I2K43bA}7HBJ=##-tv2=uC?|^{<B)bxbPmGRi$(s50)3Ef+mUo(;l1*kPA&yC?sh*ZimDa0cv-;kOfVlP^x_CLtK4zw`z9uxn$`6*-Fyu`KmROsFb8-NywQFGrZLT=~i5&`&B4+iXXsj7FeseyGIEf*LRh7KRKi<7Ys1D<genS2{WC_tIq*+dPAKFQ`<P$Y}%E4&dE)XCL*`Eig&1c-+L!A&SZguosI)X;wivE$TVyq6w0M+CIcFMLW4=h4^f;XWgI}@WK<xNNOR}nVpOojUqN0z>Z%29)0wU^8OdF^pQT~YG~9+3vPjR#$DnDJwl0@<-Rdl8try`xwedd9rrO{QiVO-CcLZ&eKK-Xd8X>IJlhN<ct%Va#Dc^gP_|v~qsy``Tlo42=#|rt#I~%dl`lLqxSO4u#3RWYL;uJ`YcK(b}Mpx~OU;V9&*jh2lWV&=LQk_n)IEm6h>L?@v-=D^a)#}kw-jlpaJyP9bG*UUAes$9)P(G9p%u=w(q>+iG|F%wl)18!*NQ6_``t#YJaZ;y0NP$F)N$m9L^xurKK8)}0A&*r%iC~hSM5kab<6HXmEk#P?#6njmobNewclT1dibW<?BTkWaPUKUkFxm;N6q7HdeDmF$U=^zpe~<4J+BqW<60sJ0kGhNw!Rn;?+eool<;Mwh_ac-vMi+a8-K@q39sb1{bLb)vPDV#0#H3#h$EJc|k?ZjUcYz*Fmtua(uQz=F&9b{Cevp}b>N|CCl};yT=5{%kBdjiYZMRpm_@b@N=M^{a`RS3x-Mn6FX8BJYyrQG6o9&0i@-??_rs9z>z3Ad$=XK#2F0Q1n`5PALBycPouB(VP*Ya)GdRM!y#l;p+6&<EkRZbG7j^u2$$Mv!{kzLn-fz%!`Fe;1x-7Bi_SC8Rev&V^w>k{uo1y8He(eLJhLcJU5^-)x%Gp(CKGli}`sI)kmsSyAK00g5z02~||Nd)3xFc^!|G}4<7^Z^KxNsa{y!<C>g1yvBsu!u6y7zGFvjKF9E0H)*S;wQ*EHb0`G@VcrUM4@Xwht)fvya}53lF-LPd;s&^{OGQx+s+WAuiMrCeCASSTdv)~Iy+=+6!S?x7~X-F``48KzJbmPWp*Y7O;S&<b!Bfyb@H5oyX0-t2ut9ka)@kAj5h>yX4xz?3?~vW>+tK6MB(M8^+V20_=_ZT^Y3YBI^O)o-IEZauT^6m7fRnDBpwRi1C)#yro>2n#)*<MUJih{z=`~mMLazYH;f7*(G#mI>;bM>Gx0CN?sRYy=zHlyyNqz|>8%fT8`!eaCk3}RbuwGALl`sfk-d>K9O$U^8S^HJ4XM`yRyIibAsyg43n^k(u4Em^c_HI^FhlO?h(F|f95>*cUB9xez3RbAE6UeEh{>FZ#Ieg=<Gvgb_AUy4*%=YX%CYMSt7A`AlgI09d-0fB0(oIDFaq1|=SFIuhyNXuAJ>>{6;>~heCViJv5ZuI4?L9YHj#cj%++Sd_jD)G$`~Pv1w2<UVq_?8t4_tUQMqwZLrcToiqrUEgpOQ`w9e)}y8~=8Ltm<@R*^o$AyL@!o<(_3dfK)M1o9F^05YK)@&Rlv_Vthff20k%zo?BS`64;;(}9z_I~lD4$Y%kfP-3iVL^J-bE80VEa);di@neB;8$#H{+A+p~YCdlox+}T@No<%fv9ijex51}oUU{JpVGS-lNcRh3XaZU)|B=qc{uwsGjBS<lAmrVEJ3!P+Z;4@uCBG~|flKkDxhsDJsz5u6nlWS2h8jY4kp7!n`T_SXkbEZdJ%{-;Hk5{3NVzZIGPVZ!F~^$HKcYCV_9pXEtLzXfQlnj%!S%U+hvzw$<>$t2!l*12GkN7|4yW|o$(G+m4#%z0JtKH68(Do7!4V3#{rnR+eblx5w$s52FMCa%@1NhecxvGBGxL(SpV{y@;~e4p+~HR|2va8E>7EcBEc-;+NKWvc6?o!?${2oA$7W_g<GhmZaYw}CD*n*=E>fpRMYRN3<(}ADOt#bqVd5A!xhyC8Pv}-&GWiTk*D-hvO<2sLP>XDGwI3-`fN#*Xr$#be&#=t=qclS0zBz_gtUjHVOtvg3QHjO_h(M@6$MD}jEV>vRQo0+ZS@wLG!22yrEodgR!;h1>Lawg5a5y&SX8-t@N4c@3XqkgK<jE!k1mPhZY2%0+C2gs@t&f{0saI8y04xgehq#N4rhRu1D86lav`8WfaI&AV2jH-6k%Xw!b_#43MlNAV%9D&{XWuOernNgb94Eh#QBlc%!U4;PD}yrJ+XX}t04Ww+Nl3d*wIFUBztR}KbI4#V62|-s0q=q9KXfyeWGCbK2OTTq-kWrFL+8xOi$DppC4T6q1n*1(5oF@;5ldRjaMtIXV03zILviaIm^2zK;qBRTUh&QHxwYExhJXsWklvB1fqy#$Hq?YTF1VcXh6F!Fw&Pd#_$}7va_)YW0LuDFibhhI%aY0`$|Pin<A3N%Y7M1(Hk7t(SIE;J&oGEV3VY23xGdXt?hu@s;4<e44=$f^Y%eeIq6oZ_&QBj?D^rxGWv82Bx;Y{N2h5$;_6o|g<P>5CCAfq5qTY^FgCF*E`RMGqa1{2s9a!bt2`_1SB!<j>QA|J-G`R?WAJxZm!$aqD)|pnQMI@AozPWF|i$?c@cN%6?N1qwnrF8W&K6pSFXjp<KmHU4M56MDkC=3b}*U6Ca?TJ9{C=5_7b8$~~%KhnOAp8tZi|H1!iF$1nUIPSB)ycoH=ULVjp^fgD$~t)(Q)_H2R!r11_gFB2tW2{6KRG3`zR^Nf6VNNSF)yK{!tV6JZ2`ln^23F;?16hvN&pHp`5Fmqz|OFrtQ?0ot?rO46}_-nQ6OK?fRCCWRcUA$Bx;S<2J78mfitDUn_9HwHx{fimqNkK@j6>SlK)?_Dqt&-NhdJdtOdvZM~5o#bRCv_EaRF&ml$5i?%-c~wD(w)JV7GS4Roz<yHP@-^~;x>Rd9w3Lz1g&iYbm8SH9Dy!n^M25c>@*V_RO?Gh;L23JPo15DbH80-6>xogpGUib?||n>~eDq;#oCRtN^Lz}7UIjJ)6ldVqxw9dWIcW`xNw=@7$Ee40vZ9T|2&QF20QiFJUI&k{l1Iq0#rv&bcJmcj$Mf+U`<2z{+E3C1<B;^~zKl5~{P`wXz?)?e-gM$d@QkjO%Yhvsrqb<0(Cv)A%2k%LSa1BL+*Q!Yvg)Zh~Ms3MoX&|O+MB*;TBzF=<3DhKSaw2^+Jnzt^QE$V2lAKVjvBpzDb;<bynjwXMSQO)bJxb*0K?&hs^rkt)lksxuH;9iqpvKt!K-ab@mH(}5t16OR|{C24S;ZNV1E1On|LCRC6{skKNAWdKfsQ&C~=a)6z^Xva^j-qgO9mRHS^5*{;f1#qNTL5UUuF#MU7DoS<_$}&I4;^1)j2u@jDKf+w4Y^?pb}vp^`I!$76lTzeuym7Vkx*++?AKhIYDHR<|FxTY$~Oq{!4UJbwB~o11c#abQTjUPc|#b}ci&QfLaN=+`y<N@LcvT|2|ILJ`n69O3^K3f2I5lvUZ9LUYu0AL5+6K%lESDR7udPX?s_!apjO6#FCDSWTYitj?iT!W>{9U#e*kJL6M_o+oB^QtL5CEK7y?C)V!tYej;K+E<mFK?DgXc#u((0ak9)V<mzTKHuB;R%ihdVVPY(oxRL;k=9rIS|4|=CNAS~KiKD>>n4a&%@fG=Q!%iZq{bq=q0$|Qkfs;R?x7~Zlfdp!=?M0M>WFP7xM*iv8&gC;Uh2JDx{9~*v<v2JrH3Mladt9G6=fMtQ9jX}`o^h*IulXZNHe6o*$%@JrcxjrptwoEhwW$1pU!6?XjLn%82`o8T5<_dGz+Z>EWA!PJ740du1;0-*xFjf-(*>8G2G9`Z_q`2bfBVH(;mc<8b_Xqy<XD&7WS#}$GF%U+Q;b@_(lo3rlaA`h94u)8<A%H^wmoh_;0KbEY9^qa@Qo8ks74bjCyJx+~@**@cawB*Nvic+I97a<AUKom#R~M6BrW*s2j2L5PG?<Jdp5MyT0e<EGGy9DKe@E7MoYO4M?2?rpMJGmHMA}Qsq5*VWX5O*JMaxD%`84B=+0MD;i2(v)a!p50P9qDy8Mu|ab-}x4?xPJhKrOtQJhbvCeQJ^wo|&@&KXD(3ez|RUYmw%d(<qn$ypc##@nKe!<+RW;2t)D$TufwwJ<jmRAzsP3Ryxt<AEZpVl`_BgDvExnvM7Kon-E*Sp{J|0@^@|;&GGQ%3gTNSsv%IRGW+lzQ+2frc`Vg}GyXOm;cF_~T^;YJI$pI$CsC}i+od(vW(v$<nUy?I<^w&Tz%!4DAUT1>Anh`sYo6dqGA@Ga4pfIsDKQ@@&YdG$O1;ux0`P4n)MR#ik2Hef*<*IAS3AuKg2~W~_({CaggH~gBd>!n!2b5U0e<_nDB#aEq=^UlUP1)VE>+=|(9gWZHfIhJfHMl`oy-haKu4_kRQB2u<yl)}INyhk3cV1`Oz7IVd8^YOFpS78ZvT{<Mv5|3BaU)|!%X)yb+*qo$;5GCT@*QIAB2m4XeNUMq+s4oKi_(9I2wMM0n!Fs#TK@fxP7H_#Kcb`+OW7u4p^TLkc2+UKMw8lAu#L~cAjX4nMOGYmp4pn(}2b>hdsmVc0k@aGr)vQ5?Z&|5VfZLGi)vaYko$3R4?8nZrPIZWV;l%;~=LK9DyJ}5vs&n08yF?0Dqn-XOdS7sI&$q7unD{3#yWA%Yuv^Ov*jC%3mSTcxDti{u@6Bg=m0@S;t(UuJ39c;Rw`c1OP$N9&%E+DGKyh%KCLJ>G?P;vlC0R5DQsZaBda`?pD;6|C5F5F1VOK3w7X(@#+q7e7cPG*cutFopI-Y_L?_Tbm!a0;p^T8CLBEu^r~^lN(>zgYeJKN^DD+-aQ5=<;0fsqo&$$YN61#xja_${%Hq~jA($!v_f`1ojuKKd>U>rc4oJ(w&$et`fBT+CJ@}XqFf9l^!mBHM+A^#6f;yX>h0Y!IQxw4t%CZDaOUI7U%_pIO>9-&f`1=EM%6^zp3lolZ-!lToAl3R=KUg(Q#}4iq4Sw=LM>~!j{E0y^>kywx&qKn$Qy9b*(vU~z*3me|^tJU8D6v`3e2HKqG{V^;ejHYG1@E?#@9tZq|9F>OTKpwh8!`)LIDtt8{bh#kHiM{PO*9EP4{lbF1<QcP9|l}tO8g5wYwWcmU$(e%(=(-1sDE31W#O~f1D^+C>O?oO)SWS#a*!_}c1=7A5m6-QEs7L)0!%lpU|4GIlUo_J<ka!9Cn66g`Yd9DJwD<76Oy*LTB3<sddWS>G{#u2*qglCj!(ve;dpZ0v^9}{M32KIDJ`bbMatbq7@LJGcIlRb)qsK)D*>^xQ{OkIGB#b8XSM3XFr?J6{!HA4rw*HnlT4c<RIrK1$&c9q9jBT#(w~JVa$f+eaH!*rfylQ0{C;i91N##klhgpY5)lQEkM~96tz^*OP~WmWZ-0VcdZgx#BFkt2{Y9x*;2G&oKsAu05kBVZWqdg)%V(jt>2ldY_+)cNp5}k&d{_X_O9|qEJEqS%brVF8Q&s~zQ!1BG_+DtkKy7&I-|NXI5pLr+P_%8~?K{G#Wh1TG8$YK!vhcC))5|?2yV-yrSIYwi_Wt}E1rfryqp4#_@B49Djn>mApC66aHZ&max~(K@%MzwTC@K3`5B`naP+4>TTnYfeTib9cR{~lAE|Am8ygEZ@;c~!OGoS)LgC$T@WZkJ714Us8!Bc;8?Q^YCGpSN5L;j0)XY(m|2Ik~T_|P)BD{g9pNd{;u+ZnHET}$kgcOQhT?PWWnfW!-xa{2{id)*>@)qiNdIJX1o=+uKno^iKylKd2ZJAgLA%B@b8V(58~DZD&jDLlSe9YPJZDHJanfN-@xN{IWL4sDn!LVU~bQ^P4XGoJ=PxU^1JAJJ^%{Ty5%+J2+5u!|mv6DUrzCQXF6$gb%(HzG}}siFA0xnV5RmB!c%aygS0LI}!ZZhew}<&{s8r*`ZsQS=aPK|cx&#caU2hi+oSP#h$S-0d`Tbi9K&5f7`7=92X-(bgQ6A14=NLB#-NN^3gpmr<l&Yg$EF2^1LNHn8%92gEc0jIIJ{-}o%{-U}tr^{M&8t$##E?>Jw9<bBXhAm2hY4B*&E5euvhY%x-jddj#f=`7kwh=<*3yCDbbr}5U}BBg#h5`~iJj4T?^EB3FWqkIX;@76KfBT9fD*C+e6rE6$v+H@(Moz++Y3ZBHQ36v`HtipQ0N9GM0uHAPkAB0^?@9pLrim87w)lXc&`ShjUvjze$|A8d!KxYvZvCp7*28PmwOb>KDW}yU7G^vs-5IEIDzjzRU#*oVPwD;p&T-}-g;ItG47L9xq$xzksPE*VLD1MCu`p7BYe?3as?I>8BN9C8aJW7r6JLbxcToOZz4fi;5z+FAM^)t+UTgU_MA#T65Rs(OSK6hyt)1bGZUhtHtV!Dtm{b#(96ATzICDBLg6dEn^ote&I8wVXJZFBI=!+Z9@Y>Mgw-=h)msD`x}^|l&ESK;-P11}&#%m7IX<-8KUdb4es6pPkthirhyWPFt(>vkDId|mg&!v>rN8C7kad_pV6Q@%shuKkNmZBa!_6KA4ug_g+q2)GMK8<)ZgmXw`#;Fw5Ktiw!A`BZ5$V`If8a1_x=9L2f|`E4}97usx#`}Dk?0K`H(<0F6?ak#B0&jPIDI##6R8s#F3N*n%&Z2>r>(IurhI%G)xk$N-|#CB*SK(85-|4+`ncx=N!0x_11$csOeO}CR1Cpz7fkufh-Xx_&_CZOPE(vY7?8Nx;pT)6~r><iO$RCGgi3hg1gjM<3uTV}{ONDUrOHe*zSP^-d&t#Esq!grjC(<v~gL^&>%`BZscxI!>aPDPi`I-*_&TacSXi*wS|Ql|-ObakTB_(pc+oXZf}3QQ6yaoe1N{e}B$U61&$@UBJDPT6Vy^FcFs8kH^Z^5_D9wU`=?e~vsKi1=TvJ^$4TWY}nqCF0RMY~Jv^$W&Yg2r;!)QZ6Tm5-p(*(R+DFB;8k7eu7BWB27U*s2j%o=GbANYfad<#SwV4b_cXM6MX#C(Q1KrlHgilkc2y8TF#o{#3t8CVID6=xU@|;=8I+EN|T~{x!4Hdb%nTH4dCpGp&vX4S-++*Myu_NEY%GrpIomO9%VW<(#S_Z+4Hpo`OA@|aXJ-GOH7q#J+2tOgs$`@1oI~F^AZ>ss<3cYl@9S}BWq3p)=sI|h=ie}c%Q<}FTHSQs|f{mFV3E3>Xa9<gkWWABXE-)KZa#IHuFK+tiX)JipLM80>5+&6W#KGj!6l$YkbBF?5Q1^D7y2JStKf9Rjzhjpr_!R=W}j|w1sMx6abd%K;PU`k?64z-Pbt&{Xrq1(}Y7P9FA9<CJmC$GeOk;h$bS8KT!g!vQ?~}8~z?(hAv{<3IwaZkFO)5i$*Fx{MO--Ar7deq$M2UFqQ3ytP~&)Ck}6Hvs|8k{zfLklmCrZ6n*p}VJdd^oDost7js|b_awY9ymwb4C^D`KKnU{AEk!`>+Hf4Sm$kK998O|aDV2{@x57EdMN)4nWB=US+Rd6;i1_RZ!Bma0S*1mh0Z`Llzi$I^wRLLCKtG%`N_@+KZjM5CiJ6JL1$g0uTV99!RYSK?6uXWN_z|Kb;Aksm7_ey4PI9yL%us63WTvNQ0z#&NP12Y|2ebxxJ03(JNpi!0h-&B<RDD<HbFJM;KSi<hM0hZrrRMyI?vbEk-Xg^Ntn(?!n4PqlIu|o&F9-{&vB)S}RWWA0ub-*R=w{EU#1lg3TC`f9RUwx%spEcVPs#dbK{((wUk_2LH<0VBv1?8OO{iNF)ODCX>d7fHc_j@0d|n&r9`V2Wzu~vz;_sNypMC|7QioxJeYPDRJWy2A-k{#cVOCH0yhXp~nG7DSXJbSXl}Pn8o{=#J&_EVlB}6p3<YJZYJg@iwD8<CyUAezOK9gW3NE_dr_%*Zbbd}|m6ho@(8ua1;U`2faZ{Z6;LWkWf=E2Q{(vDBi8(=(|aRpi-6f?h8-2e;&YwrhEO{=@ywloS=yP!_`!PJeYs*<{Z|2AK;IQ9mP(br6j{ZGQjq#_FBacYi-Je24i;$^9n(BY6!DpEKGngkXDr=bS7tU=&)ipEffaXOYGREcJg#{r{6MW+$ubNecDdN2n;fPzL<6j0z+-C$CP5g0Cq&T;^o(Xl&#K$X_<DX`m^K7w5NCvZBVZWy}9`${C+hlvn`?4AjU7+nmXCgk;G;jgnxq^4OK1cFHK3j<<A2r>(NZ>ME??p<{@nby_@{hgpAQngKL->4pW^jn7NkL>WlPo;;6GP}21z2wm2+~h91GAg2(PA`-oUd7d|O|f{-jU>5Fd8@HO@{PeTb?Iclw#4GG7z3512b1H?rh*bX$qF7nl|0^9a@$NCnu95EN9w22<xIlA@JN%R-|RuBvxWstKdNRB|HURk!3!IRC2Xg0GwQ!r|BVjWLVEYbVhFD)*!mErgmrFvCIW^-n-DiH_!&dMML?u$%Qpxj6^w~X_W;SBq#zt#AIYJC#mWLs6(A@UkYe5+b{_Kb38we%I(rL|fS|)1U^SUL{P9=UIJ$#KT!_rAj5lr3nRq`?mViw2$4K&34pMg@+kKIfcop-l2vioH-&)EXb57NaS3TiIpH^&Jzc@DI@`24i_)i+U8V<rL#KZm1kK4&W>x|g;|6>9kz5)fm7{G->Jo8eHI2qB>8rB;HC=^}XD&{eWGCn8akKUu-gcS-4ORj%NF~NU1tv8Zsb6c})^fqjkJW_xTMJ0kQwC1&2Q?K38gLA4pe~Oq_!j!Yn0%!)G{`RFc*pb8Gi<QEw+dbf6-(=o1YGHK(g^Pe0q>95+9P$rUWq#EGZ<JeLF`X8-0HWT-6IsiP|5jF3Rt`(1*hqL;d$2&g_d?v97Bu09^^L<jflkcF@+?Q<k&u&<cS1jgo}WBRah}+Y6!3-)4MTAG{NX`Kdv}|K|H+d=FcfH(?!e&8F@u|DMHN9~Do={oi4-xUl9hx~s82vdpA<T>i79Y#EI^c_1;!@mj^D#~8>(sNq8FH7y6Cu?`TUlXq4$k06_Nsfg$Kgd2UyvnLVfNE>ftStT??5NttuwnoDB$G6v&IY)_q&mvv=YHl#r0%$hvx4i?t%7RIA*@;5rCz(=)kXviJDphmkI=W6LyxI=WWCz!fyY#Gt`Hm28y~5j<rafkmt(%PNRA@MB%UCn?=T=-k1xX+Y+c7N2SKAM&aD^_!g{NTt;<`NFp9cZ|j#w?g`{aTdX3Xwi2B$q06UJb5r=*-$L#*g}!?@R(pSJi$t*u(7by5)LF4XV=))`&f{N#yv!-zlg1-M@5xunsl+4&UK<8GnMRc<od#j-Jh>>0Uw>-abB!#&1?K&*5a-Gf9VAN!PEHOXe<81nrnTW|FAsD)u;jP)Co|Qy>RkIb;a5<q&vs>W7CkFj(-Whc_8CPdu^wtIms@s=z(^PqDukwfOw9w8Z~vaxt5ym!(3MY>=3-1an@70Pl)G8q@LJ;g3$R2H!3FAM%7#F6;`f<(~?X42^rLNQP<1b?jLaJExQRP@83DbYlU_9xlzC^kCiF`kB?e89ks|P0CjT7`#Fcj0w81+Ei1>wZl(k)d33^$jv!w>3h3m@w>g68YM$j4#+GjOh3!C;kf{db9HB%i9#n{)qgR=GF{u&z^1RepZR{D~2#~_RL6PnlC=RDvuKL@<2xmxZ&o#B`%GHqq@>rq#^%%;bx(y)Q5V?f7adg(wzOQE_iUKxar!R^pMY%hn{Dq`?g&Lxb1Ax^DcdD+jP3=BfrUo)kutt+}$N?KW&546@Hr9FDRKFHiv9;}B3#x5@!gAK)dYt-7`&c3kh|&UPoL0jEG-}S3u*jpp;DDcpKRs0QBPJ~`Y+Q$?-Q~>?amA>Zb9TuGznfBd>_q`9x&GIJY$i_9shlj)M40xH(lYTG+5oU(mN9l3@UdO_yb{pLDM8be-g|>2tGHSD1m<XjVoS7<3SQue!dmYIz7T>r598(k8P<xn;W+u<phndVxr`;LV&w)dop9&n5lpEe7d#Nt9RW;btiz3SCV8S7^-VrRS29|)O0-A&gvRQOVLhc=B3hw1MOBnj<Xj%!*sx0!YX(zjBL3F5LB1ph<z+0C0vdLq^2}62E&%{)Q}9!W$_KgTid9+XEFxcV^HJM5?{rQq!ELkVYfA0J2Z(~Z23h#NPNG5KT>FhBSxk+kbo`hrTdX8^)e<Am#Sjo;kCZ!ndU6SK2SSAX*J1%%Nn{w`W<#rwTIZx1hyBjB%QY0+<#`&k5JG^p@`+-tJgc(&yJ^v=!1O=z#5-sl`)2W6_&Q}clw+m;*O36~_M`hG5@XiO9ibyljds+KC3-q<ph6p0#`Inu+M;Q|xvQ@9vDM{;zAPdlYojKDV4C{W?p7t=oegy&LCj^Ib=1%%nz3K-!N0{vrSYR>*es<D-}P{v*jGq54wxt1Q2K$L%_w4$QB9r{Tzt3&KK=o|te-uUuZra^W)F4HQZ0Xsr+T5p#%3>qL=|7>FisYV(fMPC^o1KbG+UoTvIVZhA&_AUl622oWRo$|bth)R-OVXSMrn)YqobVfo(lJGi>$XMOr+53U>pzHBUQn-4{bkDiP{AU>0qb`lKz5G{eM_!mLm6;#?e)+PW(4?jwodmr@efhxr?5PxK{zf-pf*waYp?>E^!bvD@%U<tz4ZTRTcU`4pue{XpablVx*D*!KnD;P}=$ENjuMCaUc>R$SkU<R{hvo>VQyH16Yf+w~lM5Xr^TE8PFQK)#jAs#OQx<EJ$wZiBnoo@V6d9knaP0=nT6-AQswTqbTfmURV*!85(n4u1LX@ui(@=!-+CZYfa1HH-v6^DrAwZi&%u%*g0b58DrZ8aE@ly-G|90HdnlW+#5+lmy#K|Sh%bJibDrDWhlJjPu@_y^E~S}&9t!%)og+U*5_2Iy1!LEo>Lm1A@ZEsS-=DsIe+rcEBpvnQ>hU7ooIF1Obb(tIxwmr_2N&_#!H^KJj5p9Y&A`n%9(!u_98bWqs*&t*RX_I0$#b%N5ECkA5LIucd=<kmmGH`E(wW}6Df9ogaYu!)JCW^ifX9RXSDX$vbEM4%2%U8<Pu1IPON9x&u3_>eP~oH6{k4nbuXD&x;v=s)81y!vdmK{AzofT_&~`i)tEdITrJ>tJ{b{|oD~v{MAZdyuM3nM#@U6#P;yR>gHwVSoNgqAqH9(Nc&GK*f#l3p^mB|}QYD^7+o-3)Ei0Dsv6D2O!H-Yvpd^VfLR{|%J#rAOfTb!29AdPXV^KkKi&N$Bbx{*v6BKtvLOp>gfAK{;=i(`chK-HEr6Q^Lsfnw}fz=scE2_u}zb#M3y<W5J8jZ6TX&vkl<}J|D4D{71jzlp`D>tu`Zvk4tmFX~0Uv)y!!)u`KDs||5w`q(`ig{XRXAA48c0(g(PNKL3;e|HVeZP59S>Nlmi|q9r?3SyP$dbp+#}g<u59r8Y*8(e9z$X-9Rru{u03N^|xj?jXc#54x=&?RY_J|*joz-KQ3a9NkM=^MK<6dyYTrBcBaScOnmKx7<T^HIlXN(1Ny(fW*`<Vb8gNoT9Hef9Pe2^5~VNPZHpc^u)l<YVW2tz<ZhKB^`3%ikiD{w*-k>E)#RygeCf{Z?rvVEH6(10EgQ-uKgnSSVHUxY%t8W*ymXC^`xeeOOR?zWFNqo$?$V1Hn%%Pg~2q^xb?_&UyT1M{+!(<-i&p%Cz`VLQwyK%RB{g$Tyhb_Sb?GLApZcD}fUqVWMnC_y$!I0^Hvc{L@N_cB!coZ?e(#;-?5V&Kit!-xYryy`W?&;2>rFr@>qYq%2muEOx$2cUpwfrwi^+iuB5aaRR;zg5*aw-G$!jbBS_swH_z#x;7qrJ_kwBt6_c985!JkB6LqU&yt8>aq!Yd=9ODk4$9=wpqmGw1g+M)a`GjCVy`;?%Sd?ge#}*dUL({*EX9*)WJsK$k$AfhR&W^sI!bcoG-<T$_{ukZ<Nssyk>cJTbm21K!hjD9)z}n*>dZ~FYTih%#vzm`u~>L6=02SjOWKa365G;bWj}VOWsP*zpjrwom9bgX1K+ORP}J<*4sZ__cGcjb`qlths&%BQK@A=5vL%%4uhlGF~eP+t0dKXt_km%#Gs8k!)s>~R!)sxn~jJaxVlcI&4(==G&AnzupJea`i(j;L08zg1r~<Z2efh*+zgbjwb40gJE}G-Gj!yjwkgUB6?hz_>aQ8T{L*(+=X;K((L`EM^H`b81Qs9DQM$iYu+19bWC3V<4ZoPi2CZ6(*){Bs#B(H@JV<bmd$%9Mk2DGJboNVQfgQXiabhhv3a4d!%-N1Bw|4aiCSg-DwxPjNfRS9eNfcri9^m1IGUkZbF3)Mjb_$TBQ9nIm9IHc^8<=DyXeUw8%VBA4yo~-OLrz2J{q)dC2$@Kf=^+xW+wKU#pM&z`(dk4aXKSD)gQw(fw+IPd{&#;0&&Ka~doDfBaVp*D%r*K~;+gpwVVS$Yl9u$T5$rTo8f|8_y#HPJjXxCv1~P_fJy(z=m1bW+@iVkl!8zz(Hod=T7fj$RM-&vjW4>j;2S8tTGd-oKejHw7yQf}?l(Z|53W^T1H}V0;cSVZAv)V^Dflzm%rm!r)WPTFV?{7Mx@_!*4K%ZBJbconc@n`_i+=8;7pV&4&eV9ypJOMS-D(M@^;;{XjB&gw_@Vn+3dT!Z0^eF@$LyqEn6?&#Izp9933MMcbY$#(%r1K0?>vn+)stc`x=Zk$xz`Ol?eAl82kR1&OU`kFGero*whgveh8dXZJV;ivB-_?`!>C-or&r=a`1@Ug{le*99`83KjEqJ+j#}3b6+vawO;vJL%U8sX{lq0i1I!Z2UfE@Ip@c<_VLkn5(2X+-JHWD}b!+tTABmyIvNUSS3$s*k1L=><XkVj^9v&lFu0^!ckd8*@(pU1fM&&#saEbG=VO#v51L=P_gGU-?gHYvww`wFP7g>`BII#O=&!IpF-`}puoR^;8Hij?i!80XX$kF$FG?A5ou+z7PKh6x4x1G3bBknCWZ1|pTL?Y%fNR8F9qX91Tu@w*5UHJNu^1`wEgfW$9#9QG^9NRd`(YB`IQ1hBpHRhNFe6+DZ)u|UaU=bRc)OA!KHMD0dnmpL9=bu64a?g2--J7Rr|=OxrdN7j5l$_M3aIU?X`pY@j)8MKay>UwPa>{2_9*xJl%OSj>sC+Yi-Jy$7)I@5L;`o``SJVx(36}H8Su%PcC^kf968KMBoI}sD7g_!KrcaYumegc2)wOdXxb*R$i*ha?4l@ldwd1$ezuv<i&jiI@}oq&m;3Dtk%Dk!WcTskJofYvrB-_;<O#qk_zYOQK~l&p(j3%8UQoyV$X=Ypv$_^ixRX-22Mnk^jsbPw}j!FFfR0s5N)SEz91R%7HD%CEh>(p1{vV>a)(Y0$`;Vr@QO+e5s#lP&z@wNC^!Sh@W|uTOhxY(<=j?w~m($B0SH4mE4~yeeCQFY{X0fK4|iu^o}ZzNhU%ePUca5%OJ=IGTbRT`d~rAtRknqmf>#eQb*D;waAM_^frw;r+MQF!Qs#%pqJJ2<_sjaw+ktyJ;6K*Lxh(CFp6OLoJ~Qsay}86?Y}6Ly)Uz&J00MO}9u}Rx)O7u?&Aa7@Vi#Oh61@#F@$X7i`cUItEyC*PR~<^ziX53;gOs!0W(>!~fu{6yRE79EZE5J|<XGi!%z@!eP$ND!cWn_=BHcr{vGKIpp$1T}>m}SBV=uG;w9=Q(&nwY+xzLhG3{`&RZr;4qoVSZR=|h!pJBoEGo-^VE#R~EHP+>%*)`aXv$uM&cP14=xTy+&Gd*6P(VEXQhe9~Y|%*3Ee2*01lKFJrX|qg$AIU)8WUd2ogCu%OMw7U4e1n^hYP$P+?%b|F$T-181z9Ss=kZ>GFl!rU%&7R_^HtSw2_rKFOo|#WxhNXSHLrUH4cdPDRkSVh3J{FX176;;$9o8cLz{dxiuCaxB(Q$Z?p?S)<exkY7!LYGY^vqYJzr5XzR=dDMU5o-Pu50>Ox(h8CJT4<_caZ{#V`5p|Lmv8V18?R+u`$wS4Ykr+NTui4Fz|*$O*E4xqVx+^h$ORlB+SeTpcx2aFx~Zh9A)4J#g<fW{-v=>13yD{hZysdrI&sXncv7NkMchPTPJ{hj!xU&9}Vd8E;1E0YhJ6*54U@*ErPZKgpx;*66m|15K$k@8R5fqMD>v$VCwa@VY>w~CeDiOVcmFqe=wCF6MtrgU_>BU&M+F;?skiH)4E^@w81@qRL!vM+XUCCFE)SgLj=NvtBR(rRkKMx~6w6TK&I-a$+v=5bfWuORlLLv8481lmGJqcC5`|KE>wQXl`tBC<W$VR_MxoqY?81Ns?NDHLfN0Td^j`aVTG<l%mgM3f6SKDf%zm2F)lI3hydbh=4oE9B05g)kUFS7kFMe*Z&@fb?KE+<wSTl>C@}pPaRtUx1K*YuTH|>QWjoB8`7-Pb#HQL`?4vSvrQc4RMfXNrLovY&_*Yx3<at{Zwyt$^(^H>n);_8;g{|o<eN$Q+0aR>9{Jlx|B2FAFwzs^Dn^nsE5&e$DA#)MK*CHpz`~xK4~2uog(+a>hitP*f7qm1nrF{=WMtYN{bxb*3I)tB&`378JnDI_;Sa_oZcKoZ$E!3aC{2k;DRZme)vj_+K&kGG}Az&hjRN|Mdev}A?A1C{=M8{D;I8IAi+Y)%NtQp5$;Hp6j&HGQ1<fNBNMhh87o>j8xP{EBF-{KNz-n8*?)GyET4B416mD|@iidk(6e|F1*u03?;&+llbDKz5AA<8?{xG~eRTc+h&!x7%8X2t;yt`o6yX6N2^Wrl3Mw;Ag{zGu)R98Q*Nx{8s!h0zrlSkz3!=50(1%E{ptwUQq)rdLBgPmy6kQ*<xm(8ox5{&|v8NBb6B&%V=giQaKVXg$1NH!g1c~VW_5lAv;2@72W(a_yK1{b2)X>vMciUPByFx01G2qU8qOb?tE>u|21PiZ&>?_&|aj))H`&C_#)@4Jv+UeIcJ0w!A%pgjDJ3B+mRq|j>NX|d-Q%so-ho0yapAo&%(TX;jP!j`4KUlsiS+bB7n$GITTA~8$Gtb_9sB4#sm4A5wjzmB+uM-g9xPizQKQ9(t0f|}qhlsu^W5^$Y{CE~;T=v0`8+G;J5{HmJo)h!%D~+f@FIzXyF*>r{rPLPs39b=m3G^p1IkMwlQkX}LEzO_7()jw90G<)8owi+LiGc^0or~kaP}wt~FU2V397y!<%~(v5i8wieR0DaYxXjhp&bZ{$GQ?7F23Am+pZ^><2B3@=)CgbPX;7`ywSNzhnwaY<AQx;${EMU494)<F&O-@?IX8MqHD!zuDy+5yARvw4r4ilw_7KBlQbOt<v__|l(dss{DC%d6NWHvnG$%ajdzp-Ax*Ea7<h6~V()>Y1?foRk5VNza^Zrk8rJ`ZS{{&0{KsMz#x=jG%4I@tAGXy!T$V~X$pcDDV96W`V?r&e4-z>B^EH-F#PPGCuqCe(G<K)jPqnCb2EqHN)g954KX;%V`L@C{Z9kui<$jD;e<&EJ{%58kV9L>Wt9S+dl_~|H`EH-^?VRdZ+E88ZRjMoP`T6t|TDgff3!eMD}xLs=GpKSX`k$3-TbnWP+N;uQ5Pek(X0W1c=yE25b+aGe&ricBC#&BvbF+6NP`V{wqov$b9pV?xu$=txMMg(R%?xolDKa=x%IEWq*_uWwrwBq%;-f3Az=+W~amT=JTG54M3u@FOarkOkv1C{=<NR-(Tt=h8HZJ0_Yg;HBWG)Q$xssE;fB=x%^3n+Jh!)AJ)Ik!@PBx^wcfs|cHbBTQQ3FOeWZs~SCg>XXu-*>sf#K_dwuO6$MJEj^FEl7;vTGE^MKDo7-KQqwrB^AT5lZKv;R^j0BjOjj2%tk_Fg8_JtVSHColH3y9>>8u*z(VMQq;nOVVXo6Gdibl>I$Lj&RR`*)+GT-BDs-20pD<ADUO3r7tcw7!nq(xL`74+|^)TI|GC~TuaRlrSrs+4Ff=MXowD1U27CUZ6Nt1*<@MUSZ@U$5Z<LirX8*=K4of;fik3q==@YJsgl})xrh@3poZv%F#Ki$#u1?pXJi7;R;J)rX8<r6!?;73`26BzJY*tWzD+qHY1Z!>{IAfNVF#Srp@4f!r&vnXqHWgf{r!s%Qc!aVh>IXsq+)a*>Mn)dcD4M6pv+JKqYS$q7l5XCguvT7DV^A?nwf#C@`GhlaOAKP5Pz(cCQF?KX46C{pBV_#aL?F>>mPDny{O^YleFo+*WCZKF&vWW{O58uIvijbY}qZHyj+=PSHgPUU6l&jhps?4oyQ-V-IC8ow-N9Y5z2{ba#P(i8vkyN$~mnqH=mr2Y171)Fr*_uw-ys2?@Eogcl4>LQ4oz_~}cRR)D#U&ccIQ8RlT&vsycJdg&XXGBZmZgmPolTuS$ZW=^b6P6F-f%$}ts>5X_+G*w0WM?1O+1IOn!;AM1N{Z~W=ud%YkH7IHzr9>go1oprHNdCLTaR08aX#Wr=8{gE*3|6U;wdCZSUe;IkhNyHHF|A3%j}^Xb{Nn@HQz2N_9V?OE7ztl<vThzPEB2sQ#mKiK;t92;$@6I?TuSzHk2srAACSa}Jk#c$kgP?BQ9t-E~FMw1+J&Vz1?MjZbNvVbdNs42udfU-?b($ZZ7(dk%C8UA7CUDka!Y&ta(Q;P6CJY;L8-4Wbocz*-PElZj!mh)3r!qT^{yvW!|Sf9sfv)xFTUWd1^ff~?pM2>pI3fS;;+YZnpWaf?>>8Ptl(_uU6Xe6+pl1xhLTL^TXH|9&WaI>r(;L?9!<VQC`3vwbynFAZt(MgtGzZw~#pO`jLW{863J8866odjp!)$0=y@zk?xqHHm9<19vRXJPrv(NMqU%ZhpInLJdXY`trEz4GwanJKMPdX>8?cdPR`S*7cqTIZU9DY>I<Hl0Thq*zMuK`e9FHb{RVxI^cHG$soH@2ZW}_F;f6+jK167!2AGKZ?wn&tT%RMe(l#aJ;ZiCyIs@Hq^{k&P*u9K5QiQh+GhfAE2A{5YZjIfMpC25>O+BH1DvU-1GZNyKHetgYyiLPzCj%_^xLPOS|j|R)0ee_-bnpGCu>MYL9A;!5bLHy;Sn%H^2buO3pPD*<{d@*IEmReP6-{Lf_<wz&#p*#eSb(uu{qU1kGC+Z^dRY9xTAq^CB+3BZ;6Q#@dk;!<|n>|G7P!q0}4X?G#XdRCug)mg2)~VObeJy!}c@1uWs`oT2>tuCeLQ9+?g@>U0Y@=yoKl*r2Fs+Frbf|xgg=IsE$$=wq+EM;9kd~W?~gWrW2Ze^3LwHE=+w9$3|W55x5YcN0711I;@r>!yD^83G89f>tW&9>0cdYZqUXQST?GMfk)}~55<_QHbrzRtIodyC^~|FfI?4`<p>7#4Y9%yt)<>JL&l@iWy7q)^hTwXI;VomEJSyM#dADoVGx#E)GSf;AM@I6+L-An`YEZD(?I2lZ9%M&tJ@0AU;dZaOm!;bE^(eZWzvyL4BDBD*Br&CW7@B_UVL0t)k%s_`!g*?K|pR}!1y+8FyiH}Ml=ZtmH8-KFi1^;bw@8El;2A<AAM6Jj_+?l_0@#V4J;f7XdyYUWUYDBNRHI0=j=AbkvIL9IXn+27_G@kpVKHhI)Dr=$?5e(BYmP>wU*#}1mTi}twoV|BD|fWApJNFMP_qo*x12<r;M%?W@dx@^9JremD4eb;E)PKe<m^PsOvfo$nc6bN74)Y1H=$MP(|ZbK*2<n>NT1INP4%$W+TTS!a$ISg64M{J=N+B^&d}_;iVa)Wxsv+1Ca#Eu(13~Fg9LyXBy!7UNbvQPSXABZ6|DcBc1FXPd3ahMJ7nPR+6xCc+LS8%GYocZ7o!2xud)YenDx~6GJdhckk$xWEwJvejCF$2BDU=u6evVLA}G^4%9KZ87O0OrLYF_bxDY$tp&&7c9Pgpa|>zI%0~Tae#4z8$F@X5q-w8ebE_sP&*@Qowd3tDYlMLW2nG24pw^CeQzmt{!;71a<A@YeQCMkFO5Tq_>QtAhexiIleX8U~qp?_((g6-%nfofMc)1%Hq3LwMT8=&Rq1IFR$2mEae7udFz=AK^|Dz{tT9ql$okGv5^KZrt%<WCc8|x=Q{JcaWXbt2^i(izua04c!!-$v&sx!g{yWybbcxj=!Tpe_%6BqR?#)Jnli6L*t6Y`7ImMxWz82ZrqcsK(qvWnFz4E07`<Ix45490a9mi&(YsgNF){8jm6$<v5f->&u+zVs%FqE8Ubqe>{a+7#4}+F?IXlootTjeVHY!C=rcMH)M*EPe?v`P@25J7J8W>ve&9=_D0J-T`27riZut8VEf7=7+`^SKA+um7{k}L69lc7>K(R4zvDNe6hiuChmtK0=c_=iX&Nhkezud;aJ^w*peEpBGk?q+aYjv$(~M1(?4^-OQD}dj?K#AIyz>G*_&6Bi`^jTY6|MmbO*1ahuEQoHigJrK&_h$g6(FY?6SdoM8XB;(FyOVDoV*t5+$5B5I#5)7h&gUC%deT5Y2#NTvo7(N@-JeUmxNKvR1>lJgG{yoq(4aE(CXE0sc_Vyz(TyVO73Z3g+3z6m@6gzsv$c%VQ>b2t4H?nfj>z)bdE{sxC9=Xc4rzl*ut0y5x7AJVo)W<y)uSJg=2{KI!VKslF|GM(3;}7|Nhip#1<oL^#jqn3m+(T@Cy`;Hrp<)zB;88UZP8p$ujnGLk{vl|5BttgSZ-yLWGD&)Ri)q5=p*C(;%1(OUlWtyIn$KH4A8L|_;kc0VnYLxFz@DRJwn%*7~yI0QT@x>#p1P3UphF?I~@M!y~=F`xw?agKoU*lG`~!t@g|%+&c6ZwyE|MvHN2dSR+xGnCU{j)dU9QYNbMjae3%Z_@fgtS$v{u%c<;ZtXc|N6LOe7||D64?9U#`CvaJ>}4vuh%43OZuD(xk*c-DdO}6t&M=L`J40+vKu~)+D3Mc3yfy;=n+P-*b0UGvh1w_4lQ0`j-Ps*Wb=GvkZT$u4SPU>$^tK%F1aPt2S)JH<Pvw+}w7+_)N96Cjs3&19CaB!|b4KgOi5wB+Aj9c5d-=w{{8yfA3YEVG?0^}H3{)MZH1TKP9VFoql&0;>FlJ42${I@!ea=n>4jpI5-Q@6Sf_WCWpQ!A@e~6ec3b-TL&9+&~9yHL%Gya;f21~7i;9=&9o~Ij<EyNKW4>qq&W~~|z#bI<RL4A7EHHv@u5Gtm1eruB}{?JaTeY=(}mh%prk$nj8y|6?GlX9}qb3*~VbC#o$5mis0`N>H~;i3^^y8VJ0Pq^kR*xVFbtnquD1l?zU?o*<ldI&7U&rxb<^9w~Mn&v2wlpSo*gxfK#+ca36y}^SDCWgnF?9Y*Fc=)AQXrQ<2V}W?MOr{lnOuA;`a?Vf%lC@ugg_pB5ptc+^b}KJMA<Qo|_+)MZ8a5)kd^eY*A1JC^?ENcvLa?aq&mR;u;NIZ*8adJ+G6KSzOfuuDPx1Z<%s^e*4FAV$nXB1;1<Typf%&k6XJ8DY=K+ak_t=NMZO*JvfY(2LMkjIx%=67ygy(7q;z`YyLw81F0#!l^n;$@@P$-Rc8*y=W-2mq*7h>|Lje=Z)Qr}vva@$wRs^Bh<pAvJ)%j`_xBP+N1`zaUZrboz5laV8TZ@$S`vp?~97!2+BuPbwe4^>BEbW!EM-BkN7B594>WpN6aEuK(^9I;y?;w8n3y)eCVakPB5)O(t%I|<Wvfj^2Cy@8o(iH%8pR%walv9YCo$*QzJ%vc4k7x*spJeAsmNx;FtdPg0=;dt12an%Q&#sz$!3gi$!uEa?VZc@55f?3Or6q4apS(SK#JMvH?BP@925oSTE3)YQ$EmL6JGlT`SJw-B!+0Jx1Uz-nGc*I`Xj4_&Z{Da46=R1}n<Owc4gkJt_+=!8iDCRARnPeE11v~B)KYx_}ezJw9>OtocaLD}FR)PSp6Z5j|A>tt+_r<xn+!eL~5OT>`&-V8buCNzEkAm-QAFl7GTpMQhM6?T75so>{DF))`Dy*X8{qAndd4umN08rC<WmXO1zF6B0$rYzXm5**An;RNfhP94%Ed;K1(@5FoL~wOUR=x<JgR&^Bi?aW~q=mfZ;8voQ9i-UkRS|o5iZZHs*LQ6Qj(a6w_vzxGzyXbktH*wnsy7D<kA1`_J;|&jNqj^%falF}MOTZ_)^M634y|2Ew%_=qD8G1t%jAV9Ep4h6WJyUNKE*H7e_TffCk`@NYiL%*M$+rNO`zG9T!P<`Tc(JwZLvV8LwpHEDH~$>x!-A>WRV3_taSlPDxj|8Kbm@l8-)r`c6ePGfHn_H*PZfv-mGAS86kdp-Cbj*;}afXbAfsqM%nxofKB<HmhE@7O}$i@=;y?=YjaA`jvWRb#+4;x`ko{e4_Gd8#ooU{&V)m4*QU&`qoYN5K}*jPX$67l77ogG`Mo}RIwPUxrC*4^`sZ1&)E$$x`XY+>ZR(n+k%M^$?gR`@9R>SJVfp2@aoEb*uK9VYpvS#{>=-p0nkcO-1={k(uk46%1w!J|LRCUUWCWiHWn6$y-;=_g1od8GP3CHgv)m1j(;5PqTvlYNsi!m|vkY4Xc#3Uh5SgZr)R2Zsllab;Kv*{*Jl#;TpRtv&xovTgjmJ0>`eq-R+V*X&bSKp*AHH6et!=S8z_*WbZaYyXg6FCLbNVAP_tsTJNC()@HiZkYh72aBaiUcbKjn0x?fu*jM3zp1Qhb4&9im2YqsnFD0`?2Y1KM>_c$59_MD*~{nWMxi>UIJvv7BaZ+<6^vyM-I3Hs`pYaV<arphnzZR7XX|yTPtYUdP$~O9y8AW!a;rwX3=yifK(=grlW4ERr1xKK6^yh6-?~NJSpuv>2w<UEX4qHS10cns~)Rtca$IZ{2L}{l+$B7{8$)%J5WA=A^X4?ieK9;gc=S<T(S%joMy3$a^ZE2qvA{Na(f|OqiBWRJBpUhAU8?f)DY@#)9re#2Y8lOc?(k(Kb38r_)axeKhEPwnj+X(c^hPy8iX1>Jl3mytY&}LiVhzL+GQyD3BB-mu}oEaSKJ(9xafifpo~A?m<Xs!0LJk?CyEhO5g3}J2n0n9H6bK@!A^MTMIXcPUr0mh7Ii5m|H58giV4oIEEzwNNF_18`yC<H&WZtI=DmR5Tzc~l`H-FGlgDFM8Z>1lEg7l33R0GK7X7I&cj@QNwtoGfan~<-?0=zgE|Qp<2Cu%=@Y?IqghO{u`B*HyW0A@{Fw`aO{0V8ApR4#ngg)ykk;LPyCY5t-v+(Pf&f~Mc$PJlLPXzn8uB>!2t1-8k!;nXy#+dI>7))Tkijt#T-HEo3$CM>#~O_(Njr71Z5m+q%`3e4o;+ngAHMF5(FxF;w9#0hTU)UXP8x3?JWeSs2eJZRGtTsVC$N7O>oRAq99%B;?K9FoBm*5Q6BntD(`x@KYHcN_s{WX&279g=IKXW%wsRitruaVy|1&fhyTZ`}QoqyAjw4kIw7+eo+Cyg^3GJ=4tmL2@yVckOuK;LR5K+KEWrHg|?Hm_pLW6}IklLI0xXP6#75q0iU^%Y}bCHm^E+s|VhiBmEucD@2j$gQ-&cH`~fk8z~ha1oJ8Flr>K8jMuMk!4C_OIzSw?UeRc1(g8L==Rlmeh<uQ4=<g`wjwUgD|<Df<YutLn5A{a3-N!o^%o4^FZG;kmv`*A#k#U`+f}!Nl}1;NPe8X>9^4CX;}zmY&cyp*Vi?P)@z76`daLCir1LEpC4y(NLjDPcL_&o?ACj^cd}$(fG4Qs^2e%Cib~Zw0fGy@H($i%RmyIgJY;PS8yi8g;0%coo2VF7V`EenrD-pGxGreB!?YeM^9Dy6zzvsw(SJ~cXWq)cb>b8dHyU*k<@BW%L(@_pwK!OBHzk)}q(y@|AG@);nyZcFSpt+}Dm!{NF*7_|XeD?RD`7qjfK=*%Rdm0Y%g}ZIKc5?F(!v6XFK6hGDpuTWI@Gas7MTVEU(Y-QbJmCGV;I|=v-W`^J8RGKNdx@tWZw-*NlfOg*=^H?#4P7Yqt8vf46V~MItT*}=O9^9KN4-|<khi+Yj@EC`|NekS2NQZ>zHm7I*Goxh1$Tr6$@vJ&qc7MVGYXn;<D6RpX7Qw{0oqh+&!;>z<rv3P*7sBprrrj;s9`UTn$jj=Q@W)X|pH<*lKq;^7&17&$-Jz?46zG-sP1!k8K0O+y*u>dz50Uh0UXLz8_7O!V2}&-H!ylZ?EQU)MDl+Svp&jFQER2*rpyhj6`$smPaRi(6ZYSmanz+zwXy~oN$#nc8nigksQ&vA1FoB#X=?_<T@Frygi2{O)pcw0Px0F2~^+bTJ$Mvh657=VEc<cI%DZNNMXynmb8)xm8awk5`t90DY`q)9{GEjgYR8P3u@{*b#4+`_H!MZMS?gc2E)r-u6tL5K-d8raK6<Odn7=G;Q|{5sOEXdIIAL!%hTfyu~~-jD`19#$qeW?5}=c;?>WhMK|<c(gfswDAQ^<+@FDmte$<L~`SXsP1wMBC*FF5z;Aud`|AW(=`*63gKtGaLzK{bZjb*32@x50cUXm*NJ@7qL?mbZs+jm?z-b!6XNNn53^ylB%R_d!U{U7ez)dixXQ^46Of2UJHY%;-#(Z50`==?2NINBD|(8eY}JvY?oo3I@85I~wB?Xb9B#93a#L1x@E`=u;D?P4lNu<kwv^N}ZwEe=7+x~p`RHxVk^hFAn>#!w<n@#swBaM!SSWxn}+BSViu!weF*{?-BFe7YWEA3#Bp))7}f**UtzSv4N!ToSAB>z~~vQ%)^yBafzSa0M@YfHTdJ(vx3at$)%jHsnoRDCpS1%AVN0Z{81##P&J$bQ`gNQ5gP}9`2!VR#X1C+P;L2LjhOEHb5JEOTB0z9FR}JaH%UNfIOB|cLx35@&!w^Mb+bx<iJ55L2r}UNQJM|B43zd5-hMet2+hFWM-)TTm`ymO#>piYDC)$>A8txg&n!ubghYqk#h-HnCtQ>W4_c=X+FUCBn-y9_!j^EbaiT~6?G!;Kty^=4A3B=mP8>4P+8n$Z}*5t0?DyOi{jL%uh{tEVhWo+oZiDVuF3T3ZPkL&E9?h;SBaTiOwO)P@^iqfR(7Ci*mlnA_wNAZknR}agHZwBH1L|fGS~bCj)&ePg{xTA12?MYkqe*azqjO(ZVQseNA2$?`6x0C25ix2_6uf?Fhww?d(m=X5WcSyVjgtf?-c>a^|=#D-FP}!6N#J5Xn<EbG&`jNWdW|PpK~mxmY9iuRWxOO-Tu|8Rh34HLO1H-G`uwyq<CP2oLR8Gx;%6$hElCu#Tc411Q#Wd0hwS|nG*^c&f8IZfXh?T;Jta(*DHpX3PoNc4>uc&hv=J*6BG316UAvU7TDqRN2y6PJ}3gxRia!5IBH3Eh-FS~p5MVnFo#Xs00?M#+)6nl3oC(|#}wMf%&bs+%^PN_V*xjaAcNugQ+){tP{W_dqkH)k*q@6^x}Yz1rov|F=c%dkwCNV)JGw6DhL9AUqoKyxLL=EgZ0Oj!j;JZbr;Cy83^F6Y$78naY!UFutkkdbbyfhYyW>9&ULEQ5WOkdYrz+yHfxvalIk+O3n4T2*+OjEqsi9g;hS+b36|u%;ECtRuS3g^jsSe!6X<cjPBM$wqAtO|m3}117U~AQ(`#VH(Dh55SFf#;d$B`?qqc(qW&opF^1TjHQH=&=s9$`pIMdA6+y%T)!Gnkk3Q*T3Mk;1T}2oNHKQC3fus)L+BZHPQ1A=XBhwAO`o4n;fjMH_z^E%Fsv!<^Aw)UFHnwF5$aU^h2H^?okz&m;99Eap1I4TyO86Ob1TrHXmStnT;>TZ?7iTGa42OR@uRpa|l7Zt5E^l|Txlvth@tA^DLdmzkJ#OP1LLUrH0fK@4Z1kNbiA#C(&<yYj!#^%Rc-{I~Kkm@|3c)CFKd8T{&iQVdg*#Ko=5_zOlZeOuaEn1Fx<aek_GgpR=?K(mHP)Ljul#DH_~%yM1@#Q`3!r@D>Cl7z$lTTimy{xpon6IAE|v=sL07@B0<F`xdbv_#ybj?m0?YW70LZ!k*gPlFPp8l@u1_bqKPpjPE0`H66ZnPfa_USLSFz#9s7%#RjexHGSn^Mf*kGh|@`BExa}ix9sXhTA6`s3+WT14Vew9eS|H8C?F)+&`G{(a&IMrXvBx#hYUPYH4BIP42sa#eHDu&nOX;3|KJ%pA+`9N>JDi4&w^vb&6B=gstNu48VLYA$Y#sYEd;gYs6RzIVW?-Z?yT?7-N0)OIXUm4Gu&f`@vro+m?DT%c&L9^2rRB^pra?rH3i%zRU#4MQjM_@NaI+7Z6|(F*3%=&S~D%gCPH!64U;QM%;Y*0hE>SoO?VMgEWN!Q5(HM`JmXJfl5rOD*sgIcNcf?Xo=-t`mhh3r7UlHo6a-=u2+fV_5+0pJ%OPrL%y;Xs>G0~zoUnKzRvz5c4Hxbs^2&fl!Z(fa<Dv5N%yDADViNB1o*k%GXHM)oWNNRkxV%YUM<J^9t7_*2Sx^>=onBST$gN1%Q-pxWn^iBcF$>Ke$jp|hh><dfr2shWMr-u?LVMl7S}1taW!rwN3>PIU$d?GYfRE{?&Jntat!sMjAL_W?B??o)fh@PR1YN!FndDT6Q8?1ked4xm$qjs0dh*~>Rc4OrR0i2oKtK2nX}MzOQMI}dm?fr$sQNeM)rA8NVMxa+r(nxo29rlJ?H2bmasZZm$1%GTn`<}*+}B{&$kiv4!v3AOb1XMxfsB?T1{UQ6Rr&>KESrxk)R45GL!QKwjHZ(rt@LXpL0J<m8cosDKZ9YmAkORtFKan)S!)Sj4Pq^nOyZ*P-p+dY?6p}7l!$mt$nQPB?ZZdq~)irWx=TyCLTK;BZvW5&<+Zcy(D)L?@{CD-8jg6wVbE54$3O)NR{>apoVEDM@BnNVw;@)kc1&^9|jQ9Ak)Bc|J^Z_VDecLe?#j*wUH`(7LKR(NycJsinGS1A11K+C|AsMRc*+?_NDCQl0(INm{Z%6&WIEo8@3;1iRbv{w79KUUD9KBuD^+}kMyVip_7GNMNgL&Zb0If9%%&TSDzg8j5t_KHp`gGzm`s9_VIx@;T|T@4Vf|S@6MNdJ$=tgh;oZxJ5j*{64rC|F#C?vfq4!=`nA>~)96rIZ?P1<7DqbQ4pV8d3Nw#xe2GV-kr2Pa^<$WFn+hm(>l2|{l?-%<eK`kYr>Hy|eq{E*s%n%TBW!75b&upGJu4D1S!>k^2Wn}TWU~qNNL~ZD2`>&zSIx;HP&`*W9la|=4d^77H}T7s?J1c$UTGh!7#@EF_4~fC6!uESAPGj*zEocf^%SfOPbko(5H9-wjoox?s6lf+*Hlc80l^2&9H+A(tLA?07j{T%#HIIm2AkWzld4+*lldz{&tzs5Ca3c)s?1nC@BQWhrR$7MW|9{(L@d{F(GEA<{x4_icxJw2A!0P1&C#4;p(NSF_oh#wYv7~>676M+2%YFLygojM`AxX+?=r<!G<R8|^0MkuEL*JvNi$ZlMy=ky1jI~_p|I_q08{-E-$CR{0pUC3)NYP?2xZK`*P$ZR-|+u57eamLjuu4qb~7>rM8*=x_su!VUx!C$mlh<5n6o4T#&eO6=tqaArMUBY^XsJT!Fa^xhHrPA0^Iqg#YeKwulwE(B7nGq3Enxp>EK>B#n{Nk{K$(s2;n5gkXvZ`?PXF-y`sDV#yO=O1;@(TMspnAg6t)mG99#A*+l^6%%=CeE9dCDA}l3~BR5(_#$_B);OaJ#LrC-Q@uQeJSpL%A0;)xCtTl!Vd*nLPmK4a%*7OH|LbkkP@8~;0%H;>Yv(31pob|kO`B#~UxgB2;gSSkf0=2UUx}aHr$YiI?O5>TG=YBdlWh~bp`gU;MXheu6RLkw9DysWUj|Q%=h?9a*$sx+eTagYFq~G>?1_FC$8=lsDND%0fKlV;qRXDc5w1ZF<yd}Ueh!!z%&Wire3^NwxC>i_#7#sFHs(0)lYbT6I-{X?_m=j3@I>y0Iib9m*TXYcgqF6z%1j=!tQBJCLfSx5(N+h4uL*b4Z-X!w_&Q~y>acudWcAI~bEdXkqFH=Z&BTr+k18DF)$`)KX5hYYX1z%=y(paB|glYYtJRFH36=MadtvGau{7{x`ManDt*r+XzC4$0P2PS2v;hfhX>XHvF87ij=$2zBe5jl%koNnB=%=u$g0W*}KZ*qY<gO9MUJ!*`xe42IrrEqDXe2p`*CFGC+yM@DM9Y{I6L&$X5CU#DN0t%ZJh(K;}!^N^DJVcg4;D&l&-Df39m&pqdf?Q&CDfu2Y@=(^1H0$UlJQT`gQTZTbO6K@R?D1NjNGloqsavk4SKoQZE(1l1(b*EN^D(oiFt=qL46L$zVXV~88?6IH;=hiM<Of=t|Ncr_9Cc(uvK8_{UJIh{gU{rv80g93AyDu6w{0g2u#*mqdcv*S{6CCxU`ks*ItwQb{sQ<Ne_Bpcwgi&x4K4H=Q5ZlmU+}psi=2so$#?|gC_(WOXO#Y@4YlT5eP*tw|A<;UN4{yP-6r4U(h_h=-%lmGWR6+qC}}B_Kt!p`C`kiKz7DvTQ0t8R#7XoMyM6KggoJxCPL{KvR*wo)-m-klR;+MPFJazB1eJXlr0HLy1<`@HDJN~#l5qJ=L$>eR&Xp;kZPM;B14PKL2BNybZ4kg3g{XYL1=G0ILp3$%NfIgV13X$)!h)PSxp7NJvP&tE1<D3)^h6^L(=ZHiaWTN|jE9&gc}i4p?~XH#JfAb?Gk%r6a?-1L*FZv9`{A|%5*?zgZ-vYY6m)mUy+ZFu_FoyG9{<iII<OyIY`*mLyPTKnGQaGeOVQXFA}6iBC?Th&m@-35>b4KD`m>TcJi;(1o<rw7jb%<2DcBzcp-`WM1+YO#5rqVv0HYgA{{o}-Z9xP~;$%F*`6~bnr0s!{%ZpcEs>C)78NJOMRm3IIV`0}txM;14OrMW%QFtxdG8JJXiAY|`rw6;yzpdTvzX*q9dRYOqG3DU_;ZtGjc=Cq9O6w|4VWY)D)}2C_YAHPhwwjoqjf^P)e2#t0JLdv<fBxyXqM+7a1lNC%1QXSQ)H+$ZOm+0~I#=euMUEgr&0q@j@u(MfNToWM8Nc>~<r1_Wwp^3uO_09i(vAJefrmQ8>dZ(HfY60UhVAtf>?%NB$^^nw2Y@uy4Ttg*B>l{hcDKhMV%pQRN$BCGa3FD`9gDExAPytYY;iZj2j^2;Ik5?j6lsvFpOHaEV`Le($O<jd{?muVE-fwSRg;D0wnZb#<uy*+T-$5z&&~#-wn^h@tAzXSKY|g@r*dvfLzPjPGTrrhxPEqkfo!`kw7F8bN*5TB7f5v3;|fYR|Kxz5snlu(jZ@szXYc_{1nH5h$ChS!$78E0iQ(`^t{HO~m*)lPLuUv*kSveQtjf~0f1`L7;A|hPzU5~*wWsUJ%n~N2u_5f2f@O~f7f#w1_udWr>^)MMAsRlK2+$#qWf)KfucCkgpT!eqiIOg*G_*l9Xoec3uD_BFnOVJ8Y$_Qbg36cDCK~msb6vW3<If1(K8B3U@b;-!<TB7LJ2fTB*Wo(S&+nUQ^*eHHPki%1Szybz_a*Fob@W6Bgv6$*L`PqnbanGyF)-n9a}w=O{PQSd2=8Vj6sik>KSvfBBPgw1ont~D*#Ua#hHKV(ucx*5-vTTQ2{yovMS%KXJ4GN?@8RA+VW5r^J?a2fJzi%N7ZeVBGqcE75(rhDksaj<{rgKBMAmD!;4g?YY(Ya)JG35Zg*ePrEt|kPq&W={&=3eT7TO*A&&agtgm~N8A(_fL6PK@OFK<p11wDFWWanhAzGK>&DwP5LN>GvPtHj%8rXmAG|5wgwY{}3EZ0g}4wb+7vjrbuVc3|)!0m-X-)A_Ad_Srq)m_WATwZ!A(1ra5+a~yb&SWK)Fb{U(j1;x4E1D}>OsElPVpA3w*xW*7PS|8M5u+wqW3)&}<-?BKKA8Q$`X17`qRuDs7MDePrvsu8gQCyX$|2t?ZLsX=G{i*Q=s*Ob(#JS$g_541MtDRY^-V8)bBSKsdv^_B!q+cUKV7DKFSN?PN!3?bUIy&_6X}2w`*d}$xGe~#Z%cq>unZywcO2~)oGKdKpQ^qL{1!gJygOXM>;%iu0P_ZKemp}49a)gl}b+siew9Bf>QbYcSNAcPT!(&y2a<e#v-~ZcDxA1VcF1!4+Tdu6*h&f1Q63EV^4Y@BFN$>p`@B>KTneYyPgb^VH^zVb@>XNBqK%{iAnffiiCCm!9e$kRr5~3V#R-$WEPDl+hz9<dwL6atEH3N^#w?*{c!5<08RP0H~4!t^|Tp<O_1P<y?s#3_H48527j~MX3jP-DyYot@qkSvWZ64Ufmaih6mQcVk6A7tTcAL3q_t0<XfYUm^k$D05&pD|<3TWiUmgV%rVEZ}YyrE(=)0(X2D+BVWyy|!4{`5IltZhl||=TlkB-7e4z9et$;XP{&68oJ{9zHYVQ1q0rPf?Y+0z6$oz2S5kQj-sF8u$$@*?PrqLfr>s(dg6>!_3Wlo)GA`w{N1_JrG4huIAw2C)NaU{c_^yD)6R^K3Nb|dL@Tpgcf}03oJ`APJq1G`FfBR6$37*kXd~nMT|zLtrV8{xPt^ML8yBSk8KTxXbXM`ypu&rMUAqJUytTJEia68Be-(r7dp0sd$hDB?@{-F5z&K@xv*O#C`4NL}035kKCRFRf`Ju^iyW$t1*^tN#@v>ctyioJOM%Aw4BK4efMF_7{n4uK2aVuuDhKptRtL`b-7N%yxNmN>{@rlpGv#n^dU0Nod0Q)+C^y+xue}B~Iq=16%c1O{q0AvA)f>q@cwB{P@peDB~zWo_}n{S0l$Cp0>R#%wgQ}eXDzy0j)y@i&cT$#O_V7~q$f!+SB$d4v~XEMlgUh5ak1K5i=s%$dnFHsSvX8^%E5mRo#9>9P^tGyH*Vrn5H&(h6Gz)o){*X4kRKBj_2cbOq+8a4_Q`;IN8<L?ewWXC~3Od8+C(~s6Ac&jS<3~1r7l=Lxp0s6-9i+){2zf|B(#pogpfX*lU2vPj~o*$~q_nP5rO$2tG3+Uop;P4$cWfCd6tP;2ldCTPhn(_W%{F>go!EjA#=#GfL%+OpdLSyDObFi_lYSWX=2KXlpRkqOPI7WioT?ws9C<E6k2z0dO?D5CGDK@1psV%X|!C3AEg!7lE$OgG%0Xc_cKM_IA6C#YpHHZ5&&AybZJf8IjK_0!pN`KT%+y%CHkoRd6iFlw1GI+>7+|U%TUY{oRE99Z94YV;g7kE!Hiy>|$>;(VtN_(XJJtH6GBL!==$^)B=)6<s3KLbNP<^F{IitASgDDCoZ5<r~Te54i;HbkU)Jz*6HXC6I{WPL~RRxdvvzF$z2_Iz|*>`hWc2pco7BnmS{uAU-;3Ismat5J+ou_wSn&_TW&eRaRz{3;60#`(8;R*9U0pkE#W>A2KcZw+8^gs;9FJpvB{m3!aqKAMrGsSXu@)uXTzKvW6={rnt*DqymA1mLESdI|x{AKoD>5rTcIS*N&1y?#gf1-{ZqhI$CT;}b~t0%sczE^|tT&kOuc)f)=J3qAu#2Z+i*81*Rw=|7c$P+oG8F;ep_qJWT%E+ZDnP<b0lu78mPNc6}CmEl!I*psC?I%xtVV?mH>;bdb(<z+!Y&}4trAR37ZWdICSl4jKgbJ0H_o=cA+%nr;&4QmqZ_cq}RG&0Ui2=HBlM@L6U-Gs(c4Mr6+WcW73RZIKCJ=ZUNhF7w3iJ`1wn&wXt{Ij<DwK|abnD1!-H$yISgec~=UP6pn@O-OB!<&I2R)rdJm=9RNZ2F)b20r=bMd#eAGM%^DQz;Swz6iE4WbMDSu5o?!?S(Mfbw>Yw-F;2fI@~4(g;)D-EQTn#6sWHKzE4&2g&3R`dhQ6yi_TF>ms!6Y=qS-jfPJQcq9_ds;CXjlLMU->ql5#$U9k#{6#56i_LZ!_&M|Fjb3%|L6Ny}MVH=Ra|HSXSxw-(X4mG&JBOV~nxiR!^3ZIwLwhJ)Fw}i3jiJ9YMb)tGIh_y>XoDR^qM)TJ&tuJrdTeWXtwv%Q|OBq%Z%_<a`ruN~A_^R0Jnw+A9kE>gnUi|o~vZ87$(?p1mOc3XdjLx>{vo5Dr4HyeLEVU(8MaAIZ1fR~1fXS<-O8j_lSX!_gtQcVWHj;{9Y&na;?Y?!9tA^w9ZMw0mA~v7>6!hY$AMsUi*ZjOTue-oD1yXgS5J;mBi|`-K=!^h>uX<}e1yC1eWHcR!r$faa&-#f$z09f9I3ey2D#OIK!kf@;QI>2{bq7@;=551;A;esa?*nMNe*j_dHD;Rr`pP?2@Op=CK-CZ&C_D0n7{1*K2{N)s0LJfmA7@cQ-}kHca#NfQ#q2+6x&Zw@UvT%g48xp5{Swun=N=3DmE8^vI05EtC`r1|E+kqZ)@nOI**^4-TzYhH$ptqLKGeqgz>HG@1+7#QONwOdb;^Yrn?E1sN>oa~jQomd3vzDf5akdTC;x0n;CA-hlL2_s+lv*M3*j<sW=<qAuheO-J%t;pOL5jrCCSKG00Y()c6ZPR_e0Nc4_@{b9nx$J)qc~DjXhZfs25m?>d5#m(6~RTGdq-+bXku3)i>BMvT*!TbuZr91Y;t-uA=aSlnO?Il00=K4N72snT2Dc?J%Wj#7`WyG6xB!l2;LfvVL5aE!5I1dRup}-3}@W=Oj#HQDQ*zNcU4@tbf$5i=-yy{&~KH-yVu2EaSNfX&$m~$AJ5rbtbDW6xH+cLyU{0m8ci`yD0J^-;P&`$bfAxUIg`rAEs=h3da2jlSAY_$sv-=wBVLp!Aj%TH0(Oh!_~jFOFi@WU5fj#q}JTvv+^(+a5wVL1HvzxJ8<<0uq2Dh5drotek}KpUQ|RYa6hEx5S)^sz^uGA`e7QP^dyB<H`k?aMoU2<pdrURPsTg9`lHS*y-%<_JWDs*OJ!`ro^Ted)lu4oX$|IZG&OglFB+dA{y{5npT_Mih#rUDMa2YZM=)eSODb(-U{>Wm#O)CmFnt|(QwSJ(wy2X1&aIN*v`!MtFu6)nlFFa+JF~jbo%5aA*WFL&!{AWyD7A@S^=L!qw~AEIVtc65(t+y)%Oa{4i!E<hb6lOVm=s28&zo-iLGr^Htt@1@u?0NI))XlMKOz)|g0`-rw7AU3xnrfwx8R~F_dQbXzdo~i<04etb%P$Wwh`TCy@=6M$-Xzmp6{!VjRVL<YeIC9a0qWgvWS5H<@#+D(LhUZ+?ty~>M;l7FclSn(-bk2ej_F>(}0MQHIVcp_r{254fVxAi@WkA%`kLvpD}dE`oG2o05K!aX|83!AOq0RLZ_H1iptW1EVo{pe;);iYe0d(-$0i^i_h8wb-zF(5_rp-=H`j%JT~_}P>k_MZ%C{f1Ex@@Un7c5c(VgTO`Mwd*40Y))MLiGWcP}lGc0y6N(p%FnKLS2i!R`_fqeUx(+i%Ub@kS~D7dE=Fjaa+qiV+giSuwKMzf<7Qh|bWRM{*xL`x>glEK%+I4-KD($(@c$fp!xd!Rs1V<#7W6_>dEJY%V^RkG*VZ7FERKfD&CGxBSro?LM(0-*dV178ERg>^lrA~H&MthEph>}1P@=S50VhfxG3c5h8dNTX+fCjTz$B52o=`Bd=Cy_MGBcL1>Fk`4>fw3?YT3?bto;-N7mwKU|K`+QSptf&!ibhO91vypWcb~?Vq2Y<TqjExg;uZ#4zRJrIyar(50K+_)$0?fJns6e_Ih}J8WjwXU<q)bvUM*~o)()PicAT^=pp@t^<;^U<>ZrBcu2hteq9OQ64LuKcw<P?sLbZ3xDWg0L!(QI626Xf(?=^eq0U^;Y?a9=$KVk!9rG+SZ7N24K=+jM)<x%oLRl~J`jYg%LLE_yju%MXh2&c!!*sp@WC^rTbS#ly9SqOgL6?#J;}%Vk#jEkr7d{#RW-hS0019VXs1U`;a<_2Pr-8(lz}D*z}}SrDL~<)Fd|>wS-<O{S$&{`LnHp$i2sLomoP0rAR--Cjn%Op7aQy}5O^nh?0ag!;FX)YN-!FCTvS{c36ML6N3^`ViisRKZ^!!)vf}R(GS2roI7_jz(wzr!i&r@{=hHkkoF3;S+e0TC+jyu{12MUqR&!kHsbFoH0b>2?Efy8|maxG8BbWY|tT~SzgLAX4`fC*QbFzzCk|wou40>dN%}o1-a`~+-M$j9WDu!Pg2UeA^t`>@5Qbn?!I8TdFU6)EAp`=v4Vh!KaK?V9K@QJt%zIV3Yzc_Mosl*F~0tJ_>f)ORgmsW`l&7ddGRZ|INSeevjC`C=;!ML1YnHroS12g07=yXBoqlTg+L@<FM6szPJAk>3e-ydm9!K|d_0~4aTrpsq@^8ji7g1~kkw1N{SErDZqz_jnSA;~hZS*HRoN&2xSbwJzP*;jx8s(LJYXPKNnLRMA#P>uP;9pjmt%K|0gKukE#RcGNpuB({FagKG<^T}wAh0BU`2&MW1C1VV_>Zw$c!eIB!PFwk7HNQtiQwz)eSwtCO&6a{a<|hsPjtkvweP$b%l^$jej)Tz+p->>`@9jj;<PlV!y;oWB>v((4!<u$&X;-EdGj*y%p62bzP~O!^dtn6qOijsJa=B<7steByR>>%!_f}D|0lv5k#p~<|fiLD3qE@dlKc(sgoTJ>BBDl`4!!Fj#^s8`rfQQL{`+rOjT<#X7jw_O6#3Y7Aws%=ZH9p`bu9o&@K~DZRqq`Zp6=O?x~tG6Az@3a4N#$-L2pH^I1bRFsnC95W>z=i)Em}E|XxfX~JB{$C&KyChLEUXeb+x5kORX<bO+si6UnaoghK3Vz#U?XE-7TV4dfFh*0mG7@vhOM)PO6xtqnanl*>;1w}Kof>+s~`beAP*yuE}m{rHGxtR-ZG$8Xw5%s-2`Dsv$4*SP#c<LmUqLZv|k;;aqW-u+LCol@ajaEVk?y@Y22{#BFae8sxB4RlL$jGEU-_)eob63o6w5P;+vdL{UG^E?hO!;w(N+ToH+~A@EMVZ+dJ^jcO)D_fsy^5)cOW4p;QrfL|og&0l#e%4I9wdR_heABp%r|E~?@{8IMYRJCNDK*-Ck^74DZrMm*N4#@Zrv%;1Ea^}MLNjq`(*4?rN0$V=uQ-0B<E7ES=9T}fos>W)VhinWH}Kj^q%;ZD<Z@ybYgFht^Tu2mZ6N2^@}K<NUv46-|$^!%yV~Wl!(w(i_iSY_Ey^sQr8Zu8X!1YU{#<8;_ftGx8O(#FBZi#9!UXH^}*a#$(k<7>E<t|YXHRQGPl!YjW>`#-lC@h^645nRec?7E{IxHT_n=-(P>kpAopgH(Q?^OlQ!t$!u3dyHaTsNo&w_mBZI`z=DRn^_U+kUgOxN?9$Q~Qf9{3_Z?`N!YY3CL77(0)jN<@VJt@dJ8j`zef`3@3AQ!FcibO8^><GV?=pM;Wk8%4crm`$h9xi$+GK&?qKpWv=!p+lwWNJ$?$?%G{u$|BA@Q9Z0C6>~akG~rCR{VfU6~u1j8h>aRN-yDObAh(Fly*q1Mi;|-OV)|6+u2dUFG&V)Olv}?1yA}Cu5w!1)ZDxZc$76R+p6MNV51D=!swT((5^`Ry@&Qlv?<-O)o$xHI?PD;IiMOG_SjxY1=h9!O<nF;jE$2UhbPf!B3{gmaM|ZP8{<P3$(rZ9-ojDaZV&SpdtitP`hY;U&{-uhX_NM(z0Vl?SI<~*pAbAJs5Xfa3@WE75tjBixTveK0Xiyr;Yms2@J7rbbjc8o^Lx)6PottupaCf5*Z5J=_{r~WycR@vcauxE1#36ez$A*=pp>kFgH)?)LWBxVwi)5eOiUQS4*e)HNF&WI^A#|vh0np_9D+lqW9mj!+ape%OneEC_lGI)(9GDiOettb0r~40DMomG<H0$C(=`bM@T?PR*j|=66=Siztbv5Z1y|<N9?2y)sp`^S4zUm%soZ2&ohlvEFlp4`TNjxgr$WcO|C$=2AdX?k3|YSH1R+H8e$FTxm7v&W9WB{EW5{DOd_Vrp-p9yP+OL+5^%@42q!yHe8Lmsp9H<>ZO;fffNh#g|z6_;^N>tG1#qRF>M&92dR}PS`y6l9&e?5E@_j_pWs)vF#<yu#jqy}fMCQ73^mFaKPu<GK)T^;2aDC$Th?9^WP%#u`gZNG|oT!YvrL!`Z?N`o6gay^_$Q?<f^$0H{uFJV9t`2Br1`}U{olfpk9v!&kq{OkIF7=;|KL8rs(YN&Gq`T9o-YWv39X!(qY8&PMQ-d-xApJlY*6$8D`MHtfNyT?i*3@3juq^q&}Vh9IN&G_@uV~_|WhOPQ}aS^@?YcO?vJuiAVuE4|)(T$`pXs!XRMQ(xA1E3F6hOs*+r3daU4d$wt-EZ{-YgX+unGwcU7ei3JLj#%^ED<M`@L8~anmZj6`dNi&yAIxw=KJc0ynF=V7+i%YqT`=kuu9$%6IO6l#6;pOT9mLFj635UP(m8C9S{UUDU&qdU*ERmBPf6Vikl>mH*8LTG<GIqCZO;ry-groDYNQd1ux&LfDm`v@!m#Co>$(avc1wN=?T{w3n@r?OOS99QX2@%(Gt4<l%SmsWPy4j2Pfw3NW1__SST*Q1ux5Z-)cycP(c^A$C~HzCZ8P3xY_P!1Gvz`3zuV+#9ovYDm!t@?Vms3k|-C{3E7I|{Nmf=zn=pxLO>40h1{GI?t2H+hcNu`>j=r6Ymy#WH0HsdjtA1@*KP_vXYW3U+I0tL@?v329z4q_B>MY+-Jq~Na3nX>nGHLO@5pH#?&BS+TeF$eJ311gcNg_UvTQd3l<@;^X}=Ct?0bkZZ#l<-?%_EXkK@oxc#3kXL*YVlIQ<O@7f)+A05^`COpHKsd?r2sPXY06Vfjs9?bpuI8{8ll6MJ=GvVR67wzI?JNaDq*!89PgP37s0&gay0cDi|0wJ4;=oe+pwT0Xntaw&f|z*}PT78#cnhyZy|_hFnwXcr(s-}A41m8(e8oqwrxpYiMpcoD&Rkpk5?4RT?#YXDTyMQW!LMDS$Q1mRFRzmHv_Oh3YQ7-Scra2p5bu+tpyxm}sWrC5QHsDd%MM!xOh#{BmI^wsl~F4ptwfEW#<-zUh?!V3Z@dE2ME1n^`$2*r2{q2wYcU%}d{iE^=p=K-h71<8kDc`s@j-D#0D7%ziYrr3mGDVJI_Tsa?V(zHZ?Ttqg7OTx{PSaiMf!@CKZRv(&6tLw)$#oYgrmQb2t!v#BEgP2KTvfM0I_w@oA%NcFOKhgH5cexWCj#SytEJXksh!%py>V`U6y5!4!nA$f6(Ko-|H%2==A9Q5a$4Y(@lh~+`P#m&IqqkZ^P{G7^;0@<3=cMn!y!&D>3-R(|afA${mB<T&%+8U0rG*=+pG2dc0VvFkHAOeXxOUcY(5|m!xj7kuCSX=D&mTk+^;J3EAqdth5Vh}(oGVQEm=86m6=sN(Z;2A6z_yr6&?dIe&)~}?_$a|(tUz6)y#%D4<*%+KP#Hvleh347$me<(>>^p7ouBmiqZt?jyRg}&ZM6LW>{9uT<@C^w6EDGq)NqpfDu0-t5I3*m@DsxSDrh<YynJ0!f3EvrhU$(`e=))D5l5Do;7xdN5~3#_P{^^7<h^8qbGF>2gC>6n&w-MN`9~%9cQ3)T6@|EO3I2c{LaaX_v{ra+f)7ScxE$WMN(F5gMCVBqfJGVNIwn5T79)_0>N-<*=Hobj^|)!k8|hQm{3y8l;~zzRcnZT8HQMdZ$CV@XJ~@@cVmwonCdilwi?G5!`e~#?u~MC>70kE&u_#`+tJyp5<;~cXYUf%<BHWd5+b(rH+Jg0I=fHy=XP)!}pRJIHL1sA!oDKl*5W^*Iq5dYBj$H}>qlp@LD~@J;+$(!T>guG$!mfoCt$8tZ<x>IhKhj<Uhmw32hUrl&6o8~R(hw<qmURD9u6%-D{^YY9=-62O^P~LOu}C6N*H;qdDn#Ft)zo37vWkp?D{JTssA>!rf(*H)8a|-~dM+x5gUGp{t|!^ol9+~$bpw0VxQ&3$e^Kns<V+XwXb6yqQ81Af?6gG9+ydiA6Ve^O^)KvlmH@|rRBg{<L7J+6pJ%18Q@6o_WE^=T;i3)=-?xR-UBe#2wXm?*y^NaJ((7@+_}0PGAn>FE=K9BJVgzqVS#Z?m?chR|MqV^N_`OuYRB?xq0)iaQjod!eVsPSbs=ygO^;O^t+*-PC;#vYf4rG>=lq5pU`sI0y)mb2h0%1Vs5ThbE;+t<9DitQ-ofH+k`mN=4t?2|@^Nk5Bhwtnd;lVPsNFkj=H&Rbbh;5UFMK#-E{&wEY6>(VKDwg(fxD#L_JUY?K5VS~D;~nekCpk{438uErpbqsX25zzjfnE-;?uBVqe(>p|`C5f?T!$#Xr@a+Q@f1Z?wf(C9YE^M@2FU59rO6<3DN+#N5;B>hI~@yNr35NWH>XeoR&)d_`$|Kj=^{}bi1oiDkCw(k+En{#;@$-zN<!H+9v08a7m~_eWJeUO>2^h$d9doW6D6|y{^yeRKNSP?GV?i{5K;ATkG)E}`sZUt&|>W9j|KcCQTP#jS~TUnPjU%6u_LA=GT6~G>AOdV9h!;*;I;GBk_)h2hUl_b?Q<+NMqlZ}FtA)CYq+Bx!5I&hkZJB3D7|u+j1CbOx835#FDpXXVsAZ1ZOHoy%i}d@&nB;SIuOY^L}{r}D!KBQ>jm%TZ69h=Vfi9HLtg|axlxtZ9YxjwaPKIvQt;WeRI#3s@QL=1&<X2c_r<3?tG0S(WnTQ@ozU{iZ9Pzz_NWalER1xKNgW{`VQ>R1LdCL{E6q3z3&D}Y`s!cOZn2t`rxj~hjaCGbkSm58nHxS1il$MGp}9~G$8d9;N^0xaxRo4Nj#-e5!O>Jt5XT1@2RIzQGtzRBQ7GKuW^0bmlHIz1Il$<zerU8XPlB_X_dunHf^7e<j~X)RA8o5CV*;jDB|c8Zii+EVMI3WkJmX};chFt+M!zg^iL=EDTksX};SrRdU`))e3!#PIH5#DDhlUsuPjJj}%d*Lkg|Pt9Y=azZ^Dmgw&p(6A+HTCKvrYC{@Ix)6<cM?B<dp6|TfDnK_qKVHLBJ_oYgot!V8W?LNOOKi@r&@;YCd7IPpdCx3F#4GT-kzlhD~=nBiw37>BOW_FG(q%MGhXke@9Og_vim48HQ1{dayi;>0rxCIWh3llNm1S2>loD%Hmt}cjTzbVftT8Sw8Da6=E@<b}?)D=v{I(S)RJ)zm6uedtLPya$H|vk{$n!vJ|09#VBJkHRf@^R^T0VC%if*2fC7DUjBxAtKI`9VsVUijG*^@@h49I<4?#wQLx<^G7TSi48qcVj>Khw5_A`3&G(2*msNixkx<0qg~i*HyMXl7QlInkE<$jv!cmBHqkxrKQFS>!BQB2A8Q(qm$qVq$L`RNCki{bp<KE{MGRvrFmhuYoAo+O;_r|v>L*0vEMV}Q&UFB1`1qb{q{gNWkuAodLjM<Aj+N2=bH#=n;ySCCmUO^%<zBIB;Ni^mCR=6Kw$x)&6qQx5Ho>Lj4`Gu=F4Ur?HNYvfw!!$KXkS(Gk2Q=EZ&&;J#3c2LnO=>vBq4=5*uQO;5FJsOUrQPsYgEZ*_-mPtxyWI5G!M2AVR~)5=8QR#)zC}9psV}iPibqH~h+ze(+a~%I^y%rh8U6bs-2ev94f*CYXh+c206P~A+2+Bfq2>uM%O*BwOq9LTAet#dP#@^~%7FnCl~Y3r-6`B=eyq(kNI%wtX-IKuL5XXr4~P7l!LSqA^j7ot#|V86l6*PmUdL1)$l0%i;^~U-1g_K9)x1Zg_^0e?W=th&Wl7w$9r^F5cFy=XMJT5z_eC`RG!L#RM}nHhh&3dh4%oBN5f43l;y`%wH_$-(fADmX0eS}crI(7-)Vyiqw>s&xGBmOVCP99l6V)JjdCvqcswL1J{|RuG#e!o@W>k;;D^4qd%by}Nx*~^De3TZdO@InNh!;1qS7Iy%G9x>LD`Oe5D|s)+sDVX1Rg1soT<k6|sM<D|@+mH#66Myqz&fZ*yb`=h#nX|Eax)0YPsNBZp^RO`5jpS}32|Ak0)xiXDsMyJhsmO%gORu4^2>16qF_#+a?}GZmUpZoQj?DeT6zPYw$6)u$JZkFWV|R94>NyDG$cpB5oH+T$B)#xD8bN9fuxZbBKNkzR&uPAOw#YDaXiFHB=w)CmC|-LWQ+aSiNt^7@`C|1c0xyu;j8mr0)vvHkLe99i5v0(r4kHc2FGu#3LC(2-uWU70vsZCO@PC99aIBfhV&FaAipW92XL&S3##D(_$jOrxVbAW1RSmpgQperp*dl|AyzJk=TF3$1(CRA^_1aa7gBIge{?+Z&UgzciVpPTycxRLAS>Aj#zY|2IzG;EY_~Nb$JHd#yYjp!OAOW6dVBxIjjbt|B5TWyFMm@KPTwq@d~!g!OH5<=sz5)CIzYPD5n6Eg)w@Dg%e7O%L5hDU4T~u_c=AGwAEW>)1xH3T%~}Z<A49FX)-8dxW|TlatvnpZg$v)tM2?38Rq5v|^uQw8r2^b<!vPD;48JBygfln*VY=kWbA`fs;}S*8S8udB-vJKAx*8Jl18(YPyvIT<_@Qtd2cFnk@5()J(lVRIZfoFwMI)`J_y**g^Jv()2Jed(wFnwQRF6_8gPQML%5x3>RUai6&*_%80=cq^E@g^+=66iCB(G!wvQXen;C-t^YG9tdL}NO_@Eof|TE$AVs?a_peZ}*qx<br1DbezI6a|SORboTor#UUFn-G9Wxb-$W0XCMVxO*YxN=wEn^W_Nm*!UYxmcoQ#UOPjCsD>C$r7uV|L$`4?B!(AEMJDqH$%IbKDF{Wfr7Wi7D9HblZ6xWBR<#0HEqC^QzNm%Hn;hKZ442V~$3#;H$h6!245dMge1%v<0TcnKWy4d-rP7q5u$B}<@6^BbDm5hUZ?eZy)G?^;3s&4G&q$sCe7U^!wa!(X_JZD2#krGR+%Yn8zynk-dhMu@MdOXtgQFM;KN8%}nBpNy!_Qz^jrs8w2+ql9@#myg@nvnrtY2zFDD*)I!cj_j(9$j(X6I|ZwnVVjsjV$`MOdB+?#%gesEp0vFyu0ezJO+Z9CHjNxSZP7K9ez&eqdIVuP*zC-M~7%&JK|h0BX-1N`>o|S%M-(%(IN{v@i4u$U21k60oW{p6-4{_CgtsPS5>)k7?Y(6A_~5=7Hiu0aQ`%A6!(nW`C-O5MxH7?DN!z@!{vz4BEZ-)pIdB#g2q9(ryVWfDz(BP-~{Vb}dqgxrt1;0~2!ycd~n~raw<Mb`S9G5G#26deSkW-`1=n-ns<DkFwQEy_j{uZ)?LruVr%@J!ls<Hr>1G>dTH?V4Qlxq*n;2-{S2vU3h4-rA^N*Da+?qnb3n`juiV*d2h8WGQ_A!2(gswqB_OX>uD8=!<#);jl_%A<gdDJ_z>OKUdU|%0YiwN5`$@RgKXghN!{?<MqyT=ff3%OG%80G%g&IG)K`%#4MNy<$=1KK(h=ib*5^rCp92;Bomt9?aURHrx}e8e1V|=_GK3Fg0-VsOHS~bp%3I9A+}NT-x&1;lBxFoi&b&o%emqH1+A_$~1&ugDrp7e&)%fHz2ExppTjlJn*XkhLn(eB2hTlBIOdI|-9R!-zBYm|swcXbil-DR(gnCm7d^_kpX@qh0oY-Z{+@o+w_zVFRu08vm!dy-av>>3a8_2S8M6jflr@N!HBNKS?B?BK`_RZw(Mecc%JGt!7QI1=eUY7mc;@*D;&0>1!o=U=huOD5S&o{P>12gnto5(p|&s0E;W&a46%#68Ib=2Au=+ae)^f-5!B_Fh(&2zO<JWm~PL2H7z@P-(twHD{}!pXoUTQv;rw(sb0Hs9KgaDzpu@IegnWC6@=%v+|ZM{7DeX1)O}XYsxM`Ve|a1<E{}07!S2U>yB{ANXQ->b@?wEMqw>6+srO=5K4ki94pQ7WaV)YRYC2kDH+r;@ZFSd}sPo`$kEb@`+F}nQ&922Wz>3*tFD*c$W}n)I`55u28!mo+!+JCL7w)s-8jK^8urg{>3z3;E&iWDv}tIA!(+bq-4_8PBF%R+xJt0k_*tCCU%;jq6U00yquPac$n&yQV;6B(|-D5dbu2VrP_fT1N>0}3Xc34KLBlr+T7{iNy8R`0K^~+%oCE?GuRjB*>Q|$uZEpk^qeEW&!2w&Sa`O0yhMvEZAm*Lzc;r`-!_;2Fa3uShXIuVi2>DnsNlGvWdx}}sAY;`F0a*p_bPb?KWDT#*=#n<#V0WtyARwBqDnf0EjGM|do&1%6fvO_CR<hUbvo~%qC2#+J8{@Bg4aF9PNySTBsey*`myZ8?72huS~q01!yMQ)j#ck%IJ}U27jsXWD8{<kU`8eNCO7@L#K?dl*o;>5MP9oLZ@ddezSBv)PYWL+)41xYFSc$2n-kleBwL+md0WIdZ6}Xo>l$c!Bt9|M?Bnm-YFgXpP5s+xq8iIw(K6<4c2)W7z%&g3Hnm8)7Uhgk%sSZ9tlQdLQw=v&u5;%)34&oNw@z*A&}hWQAh~SLjt;hStx<{lx*HvwOhb~meYf*9G(6hw)0o_+YC6`1j*WPEJ2G@s**;07Mhlww!_xXkYZJ(_o&}1<M1}$pG8BmLyuIag4N6k4d%o@p_kOj41Ou#vlQjT)dGKV-Y`imuOQZku%q8bi=~=atlP2x1AW$+f3bpHp&o?{nBrDlZ+K-^{>{XJMTiQs90y0W!evDC4%DaMe8E1-ICdN3`{p_!0T=gyulzD3Vtn;&UlYTyQDf>@M#MqF#Jwm(O6ZWKjexwV5A4njC0Kxu6G<gzVSejs?rC?pSqK>HY^GXl_1QLLTiUtT|nq)u=Sp_nc`f;)RN@5<dZ6B2ltYRu#*B}hp7^<`i(V2J-qJC6%k|d-#K?V|cfB`dwav?yPC=<A$T*s9GKKikBG>Tqj>R6tRRilbmDz360B@jb*QgYzxT74JQEG(+U@-a0Ahf3#?z@5dosGJ(=P^-1!G9GcCVP|gHVRIR0=dKwl8k|1SZl25Cq%&5OoR!ZRT{PbtQop_!Ny&alGq8&9!9aLw=21ABh*O0h3osB4;X@_hc$9|<i`&m<`f%{NWq)NAy)EyuQw6EQ9xy=p76bSl-+EgfLTS3smn@&gUg(fIo4R+Ir~8==jXsDe;ty7=fiq3lqj0br7|XIW8VrkN{Zp<Q1475>_m+)8q#2TW(;?NN^*B3Bz#$6Ygijsw!F-Glv6w4toLB@r5JBaL38YRYAa#N%oCXm9hXki`gu188wp{X}luo)!E&H>r3Ary&wMrC}GXhf*{N14f4Ho`O2?e!8G&)JB13SB;jzDCcH{Olgv{TL*{w>w?r{YrkF5h|3UW<m|Li@C&D4a|GFLd}?+IU_ra}&XP5t&u33i4Hz`}?_}NGZ#ZwmqCP<xKSi&ty6eUxh>$jyIa-*xAP8c@hVG9NhY9j{b1FfG+Oh!XSR$ZLJ-DoGb$_9{kLrO=n3!9v6!XsG^(2<--1veRo}4eRJ(2_1U_Qbo>DpmPPrfuB4Y#?cR6g(On?$VWcSs;z&?-a5^~CQHKtZ95>hv>3qMy1#tGPo`awsHLrIq?G5dJv04i&+4579%;g!Yi815}R&VZ7)euwiffW1<Z!Czp^YE`DW{GHg4%blVtA+Bsu4}$1xu(y$wBO^Io|G_|vzqWM;lgBqTBE2zY!ASj!Am7X`dDc+n$E(nKsy;WMY&V|PNmCk`0qDV`IOxil~fF!hl<z1Ocow6uVLZhfAYK0wnpjVVk2cr<)o6!#P;JV#oC~nM?}JYo!zKL?z0xhEZjQyB1yX2$+Cw%%`#cs#d2_9coY~c@JE-u9G#MokY*~*rhFyOhuw5a=%M&eeus%qSj>F=od`NhV2l*KYXo0l4gr*Mtm=dWW00V{5hk#jGy&G@B>?lCF8^asm@va^{L>{B6PqRhit52IfkqMeOj1)RohP&@q#~treuOH%1m#aBe6)CL95&85krENc89yXxqik(m!Zt^U9_fDs*@hkzt|?q&m?mv11Zj<~HfKioG&dwWbLNGNajw0e)%;m{o3UM(<zDVw$kyjky_VtQu200d569F%u7Xzb-~!kwl*OOZ-CcC*)o@}N!6>pUu2>eNz|4rl_$Xm4eUgjFQdHGM2g-b|JFX=g(S~M2k^fpk3XdWwNImA9W$`2q8jVJJjKr|vU+&j+aTtdq?OTq?Q@z=qYJSjEM37qRR6jOSAS|_VOgB+D%z;A)vcUrk@qht_G~hs)$*j~k+9?4L0FyufARZG5q|sn35D8^zA`1RX-I>x{M0%*p)(HpN?apu2#Lr1~Bp#{F2v>tv+^tNEA{z|00lDLJXw350XT|Nu1Idz5c*GximLwPONaLWPm+m2p%MT>1bq7u>$V8z2rI-&rvze`XhlK*JL3=tGd#V`r(MBafi16nXWK}Wc2$TN~^>F9pzRSPscMZKBW{up<xLo@HVl)=}kq0OX3FFkw`$cZG1i=9YPIHy!O<fC6+JkoKQQ(-|i5d#4lJ(X@O~X*1j$J^Zy^1D;gqY5PkqUXCMKpe;TY)9N$inCTk{E1Z@^JFmm1*(S+u0ruCbascw7SE^E+iXoMs0&wFx%lV#e=ZSo5!4h>9~nrMBH{5@P_ns?#boB)uI7a)ZSf!kqkX5fGi+Pf2^umzC%wiz=o;om-~Pu75hGT)wgr;r#EkW8+10A?-%2oiyHH%USI!s=EQ2>`Mi*1r;-^V>xa#0Aa4zBAL=Mhbo>V)!+fMmc2U|qqM|cTVn;~at_ucwdQ5YC**0EIr6}}P5a7L-!}23f9u>jp?DjTt*Ch7W_UdZ=G^H<MnU0XM9}g_3uzTgeq%c*$$37O~F(n2fOltYKMcv(qBd&Zba_YZdmG7&S(&%ZzNpSv{rJ{Xc3A259K2DxcN`Zu!G^!7~oTX&6jc8(WH=sYdnOP#RrNieE?Q(nt34g4jILcL*-8x|^NW5hTu0<)v%o;ZKkcm+8Pdb^`rzlyMhKmih&W3TR45%bmwt$XQD|1@z1m=X2UK>Ndr|ps3A8l~P(_r;h6H5=8x|_C4CE-7eIW=vj@Y=Qre0QRx^l)~=?g@P5*?j1w1mv22qQ3wPcELzaQnt>6GXZI2rrL<rZTk^&$_&aNvv#!cm<n`4@n^`JHVG+oXl$eoEKnK%Q*4)WTV`?>6D<e*u`O-6|53zyQm0M9{Bl1jL+nOdBxexV1=R_P4_ffgSkqI5h*JdUC?nlvk}`))Kpjh=4*#JRWYU`i$2;Odb7GMK(ST775jxW<a@#`p(j*jz2CV9Itkv84CSesVS#+izU@AcMiEv(j14_-!6vNHhttFC^yLA~LOx|Ph`=Y=eN*J24GkpgEx)ksVLFxnRAq*ykk*zAc5T1TA&4<}6CZR$?l0roiL}Ms1%Kr!jF_<8``W{>SS%M!VH1HCnEuTRP?7dXv4r06%pR>jJS^?KD>XUX7ZdHvxA?Q*(HON_D{xwqLPTt5Ir^f;fkb>!yJO$rVDK6k#R-?6l9+i4?>(Qb{g)&>nvWA9mX){39s!~QHSbl3~aMUwlbORdr4^;U!?vN)ppv!{kO5;3K+<2%15V=TMlKuWP|Bb|Am2DFssU;7sBd^(u(JGj-NTFt)LS{ED?C4#2-+C8=!>W9bF3m$Y=ZxuWX4+GEvjo}gVTX(DjrkM%^?!79=crTYW?OfQ0fjCO!B7>oyX~W59F1zil1Zj!HI7o4z`B1bLf$4z+qH93hk{d71=*j!M|Zjj70vpv3lwAC;HpySWSVW1PTojdxB#q~s7L6DA=lhh0GBIAKK}(SBIh5a4bL1R;h(hBCL!NW^>{+nBn`3RWSGq(!}z`)Kj|^G($rv|>TC8>{d^KPDR?z}r9cC}VTBj!jhRJAgC!ww(zRxhtmMk4VwL8JC`n3N{}Np&P@JS(5X4?0%fp4z6M3Qn&(CKU`@Pn=16WukqE?d#F^BKaYS{>F2sMkNxS2_NE;1>03-2OIB|}NbFc>Wah3f4^IXEai4!02LDPL`F0Cx70NsnHL76uyYnH~hl^mvRqkCm_SXAp^HK9Hl;vBosGlX{M(801iNo7nUTQn=KVjiwQ%4NC<P<Rp@9f=i7MRzA7FVo$g|`B`pW;JxE7k5s0X9w0^TOvPF*M9o(C!5mtinn*l0+}xf^#zv(V*j&_*VYBsL;^)k<gb8aI|JP%`4z2pER$8mA9=ir@M;-_48a(P_cku(M(5+=3HxGqx*<$mln;77LMz{!Oc+)~q<hFwQsiKstjt}2r-l4_7BfrIm(vEgFe7Xp_@v&m)PQ>?oHj&D`Z(B1gFr~b<giYl%xz*q!<8`NdsJUJokw%4tMA{bc=z1^H1TXEYG{r;6<hykRSo>Xe2BhJM5k)RdrR?rF_h(7zvm}s>x|{Ra5LBgiGIz#2>dwWp%29W>+fsLaz|>t4t^bX^(+LNFs*4iT-joGVp{RxWB%pj(x~6v5wOuk!3MntzlZZ7r%m+!y-p83AOi0hXB)1T{I-s61DI_YzW!J@Tgffxd`Ne0Cg&I?Evu+P!W@b(D;HFZQ^fkm)DMLh)%O$XV*YIO)0}CPrKe$EPUV+yjZ*#C-=DxR5YZbqqbl;bDz@h^7@)M~p3c3zp?V<{Upp98a?2gR<T5e%8(3<(~ZZIeK+1SY=hudr7sAd`F?>JJCi<RJ<Gn01Wd@w&5QCpHe0>;*W3sRoC5{<sfAg;&vp4%-C@*hLp%ZO{7QQ6#)1^=ri%T8R>ot7ap=<cCKP=c2BmbU8?6U>F+tpy!Kw<-fH!h@#zE-(&ni-2AGqh}mJ%=-YILt{#WBLK6i^;FyOrj1YfkOdxfX6SX*-VfO7s)s9UEec}mlz|v6@yI#ZX|KT?h13L;QS0ND?5m_tg%1_r*Enn6>^_x)l)iFr227DpQ#m@7B2*y3Ve+VTpaws9z1$bwKXW~`zN;F;kdh%&-5c=yNwoh2x0OI9aNMHB#~%-}ellduWz-8&*vp+`tR{wLLJi~^h-@Sn<Z))#Tp85?D)dRHc`COjkT-<9>f8uh-yeZM?}H1CxH>it6+9Bv0edrW%?!05$xdnPt$aiW7-5zuEk|K|bJqu<Fc4$VA`8n<3aC7KBJONgC?5_T2x`0%XH%+t1`|#<p~?_jPQjJA{wq+&6sO}s!|`q|&oM3(QV%G>qunHprx_}O1||Q;%2xx)j6u2E0O&INO%al+q(Roj089><0Ky7^X^omenUkt_7Br=yVoU+xTrLXDJ^^UZJb|<q-fT}0^O>*5loBUq<^Q|KIH;LP2MdS(647*%7dY-<i8fNc;wpzFOB^FC%K$ty7(1-xE{==>$huva6b-ZBG`|y9cSf3BqXFI9ivls72@6eMcgzrKQrm9Cs=)ltUx%cgQQ5H<lqa%wbyE;e=f0#FzHj^?3D2G@-H#9A&lL1-eZthPgaOEL(F+t{qRvMuUKoJ~%QgZOS#i$hps-SSj2x7bz``v@W<FnU4!e}7rGa7d0A<<L5?*$Kl(Bc|D7e=Azup3CL+IcF5+--6`{#Avz}Shj5-cbwbdS<EGQXj#NIhVgOD&4W#W2z!AW7P{D9*yON|3u#(!^HyZu0EAEI<&4aD%Le3;f?4kSB*=oTKO}cCxd1oG(y%NX6NF4dx3Pj(SZ*2puIb(m~1~!oa{bjd@745MfFA0V^*+1M^%OX3I5KTGr4^s@3#kmTECo+Bdf5lCE0OcsK%WPX*TPa_*N}18#a7r%L3p+2>(~HOD5%WVg<0h$|k;=8Cu}xWz{IEX|BzWg#tWm^_@i3VW+00sW9T4=(#(%^A;QDcfnXrDv2p0}I;obaDGus){6~0&WG0bRy`U9kl9bHU4H|0ogmhkuj*HA#lvW)LNEm<D*q&9gZC{L%*>P{`d^Kt^n?byZ_3Giu7fi&1kd$vm-Ju3~_VBAXSEZStoeH3Bn34s<AA^kopL(mF^GX!lfKWA3y|<!PUpqART`+Y|=VyOoxv{SCWP2K1y}T(|Kdi%OG|n*~_SQKY@`#-pv@?MOCdT28G*|URk3Ccy%O%tAdGeh5b+untSv|;i3;xti6tLFo=Y}jtW=qKqOyR^xRwoRmdO%5@;Byt5>~T_m0%f24gu(*Mh5SdIJlcscjgzLZhP>&&o7AaWgz+HJ43^&S+T!mSE*Xf5`(8t!_h#_4p#%V*=zS_VxZfoQ#a+M9MGve*7=k0MWY`BrR_)@^Vf>O4qn#yPB=OHtv*Q=_C@`o}dCX{Kdx%W9C(GiWtU6tltV-Dt3t%#cWt9rDRK_11EpFheV)mp1Zw9YV*~j1N7nqc9_%C4Z)1@(~L3?>LU}ZRQp8ul@FNHj~#|;7|EaIvSDgCZ8}a0QZeeP2=17dP7u1k|3@r9Lk!*AWCTDQe|IxjVZ}aN7ZuqgqY+<GgjBB;<#(Xz5n!w36HO&lEJ3euNE1aZrhy}G_9sl$?uoKuxpF=gZTu#KtimusSy#%UfhZKQwIkf#rj^ah?lBJJ&2Fo8=zC>3X;03n0y3wnh*1ZHmwTq=?v4=IczDd=X27N;!t&;V)~Z8KtWn<kr}vPLoHV2KtGucPgM0nCz`7;62C(h6x-4{ngt2+{-Y~ibo4@`QRKVaoWZ)Sk*{PyZIt6T6p#r-`epU=CfUfjKda;oXs_?24h5ft8Ix#h3tuZYmrznABknZvUY(+7m46a^O)`A%5zC|9bRy@&THK=elq@?gq23^*-$jz^GZ%>t(m}R$IdB`bXmp%Mr0)}gcOdKGJf(Kr03T@%&BCL6kG0vc{!i_RtnkCv@mDg<u8ci)@4&HJT77)8j%H}xgF4(UA?dl5=ell%DA}Z}JP=ywrJgX|ZHURXCpxQ4g`(!kH02{0hK$e|5qQmVsTeO;Ny+VY=TI$}>2EmV#?5$9)^SFu3jCIOf*y%Y>>Q+9WPBUGgIv#1qu?hzkk%4vK9kwG@t{uoli1~uJMYdTmyprf_T`-Gp4`zzL@W7ltF3Lu+_6H0NtRNK{hwpAdnd~q+Es*8CHz1b}Klu#(=eFQ{08QNW50hyG_bia>@M*~xN1>0GDr9jpAdx8&+y^q2mo5ovbr$*P>fc5xI(@O89;=!+pSE#%xCC=rpr1k#M08!gzxYR572QG5kAX1uj7|k68nBEz45~P_%2K5vS@Hwg$05FK1cbselxm;WZ2Ko}kNwHd-_JS2oqPdTrW!&uOHL)p7JLsW0N^-XkUKbRo(ih{6Sa8%c(9$JLD62U`&uI`lFRBSAOy$yYPScp058OK9MuDLAQ<gU6oNV!F;UE^n-d<6qHK8BjdI{Uy-lWu0lQB^JqmL%`}TNAj|j6M#b7ffz|HF7kx~cF<*blmHU8#_C^nBk&(A@59GfhmY`I(gqn4zB!O|%9l?zXDubH4TApdQdffe5+Efsz4mxu{3n^EXt0c_<co0{&iG#H@}ehEUyJV8_|v#GIe+2SG>7K+#K{HyL81aew@jm@G?J4%cf(Ma>E#9735ysyM2?TcGC)0(x?ae}GE#|o2{QV9<zshO@dgfGt&5)*7>Z8h0-QubyePe4|<-NfZZ+Q<OlrP!dTyH-`cOexDyTi6*;*O)L<Z~y2vzwPhT5>>E;%-sa{%e6}UH3h!X0*Zvz3=Ur<*V<=a%dF`_0BTBi7RH%JStLI^`2vf>4!5&+mx*T!$gIp|fuiZ(J4+Wt<RI9S-qVx$)$SrydmI`vf2qj6HT-mQN+jK<<h=b+F<hxt#n*(7C{u#7F#F0!S}!`zojG~6uw#l^`#_jZO#BB@*F4kl$(W}W5p0c!Q8!zkaJ{tt)=-r_s?TgGItR%1>FXHo*4gB%f=*#5&@jXHEj_;OiPrc_;OarRWWxETVP9b)P1@^5V5KJikYYz2%q)RFzHcj7wnT3U9q4KInI%Ry(a_vOg+9dw`_El*Kioaje@EC)u9i{8)UNPJe|$C&$|*51f?JCWq{}VQAC~Jq*+ukaH3&alGJ_5Txqt4(c`Wf#L*`C(8kh7*F(%7E6q?5^KC3;J&wIysFb4o;En7}hYSN8@rBab0QUrH0_dU4gsg9~(BCzE8QPsEGCu0~Amib&6yz;_;$l>S~;v|m^AiR6l91)u=KlPGi70Y|SN+;KBD6&JZg+uNpG+=Vca67!<%;YA5%gre)BN-@4%R8KldB*eS(5J7YHwB4k0g?a8q*Gt#$OaW}muyHiHC4i@w0LON8D8J;BoheY^?h?HnoI0e^rd6KTRAcYIM$QaOJm_08uZ*hLOhjCQpyjQ)xhc5$2;xr&v1H#LfF5`Catk*uzk~VHx<)tL=7Nsne2cRS>n$Qz-LyKfCV@lqco{+IyGqPVwq(cF6=bTY;Q<M0W?hQimCxLt@<Y^M)M`An$bRv4bukwb~ub%{ckCWr3)#AZ=^wlUhV^2dpRR!gl(c?`>35GrS6dp(sRGUvW93<ETA%io80E=7_}Xw$P1mW+9H0$<~4jJYq_(0B-7Xl+zyr-+}A49c@8}t3%}IocUxoyv!g@q5zi!=wzXl0{KuX+qzcQl3dMFB@svm~mecRl!99v;tJ~YY;axGEQy<Bjt3-IVPvEGQr0Bq(pl{bR!IxDw631S~b<RcDkq_6{IGyDAD=O5ySS0U@>fd3;{*okV8Mg$Tz)LtRaK)RLz_xK|e(kgubi?Cty0J#)+|9_WN<i(=z50<|VeMcb%ci*-`2;QoT(wiKw7{os>?Pn~OlnTTmKPk%TaE#AYl4hS)YeCh#Ue%eVhhX_E{O>Ui_&qiHc%_xzO8w@yEQu{NCIm3cHxX~7m@^6n`P^9Ii&;#LR^kKAtXiv{y7ti9#4!-nmc1m=bcppL6yv~LAhR5@%hD1PaAvB{Lhh{F!;51SuX%T{pLeN`L_N!`uM+T|2*HH3f_bObLzi+^madsUqGQ3a~w1=P8yy&!FG!@!(lfxFDYG`e<0LcKDeajb9?Q!#o8|>TEG+HL|O1>F9gCZh<0U<&SiqDW4QnrKW7``Y9R+V%eD`G?N6kEjqeMhumA1w>}d0)@11z#lPK91e--hKywHU|EX>5<EM$5*L6^K8Teo5{Q7`+5HwrxHn+5_Y#z!@67p2$zqIX!rjodTj%Fd#~rRLd6NM5a+PRW|LO1V`iL*l~tLJgt*K}%HLN>ztQmGfTWJJ&C2uE6-Y_+wW1<aR8az_?%I&jwJkgVv@}mT#yC8(5S0LD;rp$3}kpTcM5(S$+@w*%1IM(R9Fs57xsDi`tK(zOQNNxU&HiY}*#2sLu747b@X7)hRj>m=7{s*%S{&Zcl%m(s9XxBu1t9uK4QCU#Og#8XPKj+MDn}!{<8wR~CXm3>9Cw`Y+>Kk{Y$dry}|o6wiXIbv{S40FytLs!cA{Z?y-pb><1`_)+}pCl8SOTl`4*n@>4CPQ`^XK4<r6K9mej>0`}<eN1f>g!YqlBSdo)0A5v@9_IrvK;bved1E(-N+RCd5)%eH1~H2ZUrA5$b~3^lzA(K-p1oz3OCIJq;Tk-rh{8a2CcJgx_qZ25Dni)gl0<Hg*Vn%ab_S#mvpoqy;yBkgjFY!F$pG;M#BEjen+<^1dWor?X%JC8(QueWL(LP<j6Tv%p`4A}yVMQYT`4-nOdJNUI*@T}hIE8+H3diQD;2n>>u%P_0jKc~o(%-2Q46E7xL_Se-^*KF7dA{vHpc35h(lMI%l1~z_+1YZ5O_~aj6v|W*z<#HUxY@>*&>6CCFY(hn8BUhW;_5&0~Tu2h^hk_<^sRw0;DD=zwcW(aB{O-qwfD|dz9ZpOXakyDdevHG8I$^QcVu-;9nnj-g~GR`Xk|I2!GxZFW%>S1*J|j?ZXKB2mbY1`@r@yr&IsDze#1{Km?rId;|FFk2Gz0vk-hj9+5*eMz{F%BfKLDI3=*c05#u#NGqp1>5O$F8^+C|E9;z`fXEZt!s^g0xI`G7rh*n?#0=(~U1c#DDRU3!DQ8&^(7*nMV@GVA=!$ZxJaM*w$pO2JNCd?YyU3?g^gjG7nn1@q?wVv_HJ#{1c{~<-;8>7x3s0F@;*>|VU&NW<l>UiF-d+Ywb}VKw-LW*q43CHx@zq>L(L#3IN@mgPKo@C}0$wwLjnD`%0mIywv6LZfJ0yq6r3;5(!UD*~6Y4&J+W{UJe=a+8FMvVR99yMK7;?zK=UvEjkO?~E6I6K**R83yZi0K4i<Wg_k<2v~dAe&CS0u?4!0*V*rk6N++zn)HnJDE}8?0oKU5+Ia=?XR}t_U=A+CZC*e~b}K`ioF!u#oe4zjXIQ-ZDvvJ9>4K^!{Rmu(M^kVtf63dc%T(RX~yQ__p^Tp-}3nPQNb{hChPHdSsici@@dSjg8rCrdW(W8CeNBxe{uDR+I_+rlk$Ugw<+M196mUJ;*Z2xHCH+&SrbLgC+XIoTYLoh+V9DI1y8NbwFp#Q?r=#1`_>{m2xE73OYA|ajF+e0Rr`k3+P;ltLFcD-dY6ZtfGZ$Yk;NRy6XRIu|kc$unmh-ybPg8r5Wv@BW0ssHH8GD42#y^48|l1Id8*o0O8Jc8e`MjNo+(O%hG;K!BOMq9PTk;KD89gvS!85NRkw_X8Q1jQ8I~}nc^$QQWLQN#A*Qux)Q=oSlSrxQ9RmXP3I7wv?7R@eGAN*Kht&q9srOn!M2gkOivXAxsgQ~C9mU@X^Zx!8`1VLWj@9tR563lEVJ8g`7q-z>!99dAOQ>BeJONOTIB6u0xVP5+Qc`$V>wXqbZw|dbaW(~E+)85-K^MZ&eVq3@2m=vNU{4dRZ`3h<5VzsERQi;Qj)z4L<5$Rq^K8)S|O2R*Ot>BYd~ntHLlb1LPk=iMZPWm9Fh1plIpWTh<S`T_U7w8fkon((#5n;-KMRmDkKX^UOOXs-tOgS7_rj*+fJgSzCmU8)@buCr;y*atUO4>;#P#>+C56dSClhpfu8RB%ITT=p>I^i*_rT^P@}VqEBu|JLu|{8&rJ*50KNd&P8pI0Gfs%6@?j>ub%iM4ji15%*K)x8DE^~U{d%KXZ2n&hy$Fzo?HejHi~eJE2LYbqF9^+$I{@6tRe70`s_G)rsplNT0xpOyv*Q~xqA6$TQy+!|Nn3%lLd|9$0?^%co-7@dG>{KUABJ{4P)-LZxMv*yU@S}^j9tv(7<$-mw#)~0p{&5eJv18oZR?@XhB;&!u#odb>43l)LH)+YsHA}vVvYBrIls%{*=SQUFkaFE;GKgqvyo-+JX{r?M{RJf7`POM5LJ6C<%X6XU|68fS?~zEu2n{<n+3YQT74ylv;IB}=_h9{rOrdB^#$(ruL5bNuT%R^ArHI7gCSMO7Ta`ZuH6+!VZ;B2q-szFIRtgMHa=?QA61T#DtRt%tFHNZvQ^M3Y0ZmY=qizv?~Hw<34vJnqxmKYgJ?$jiJO9Yu_ZBBnzKFBri&gQSM59b#Kk>Evna1)OnP9kcQ>%<m=+lN_ctxsh@pNI9qy$7OBqt9qH)zl6N@k!qK`d!a+=8-ePf|Fo&WZTnSb8EQ6r#9JJe45;sY$=NrmEEIc<(?lR#cOEbj+Tbt6sUi>6oq{JEsqa?=y^f}W+fx?V`ugc0E^82o8Z1%_Xe$Vd);k{A_Je<M#y=x8<%Y_juD?F3<mp}GMYx61`6<#R^>3&VYTg`Yn(!1o{Q+p^-FtmFfh92IL&uPRsT$sHBkS&LKnaoip`XLk_A*z-Jp@==t}f>-|*!NM|6$9tI~t34q*v6_7hQ9Fssf1!-NYfVasUIUp3q)!XkMYfbEFIUo?{MKq%&Jczq?6cR2-u{qfAx2gGx&Eo&dwMe#+gRlI_M-{JzuSNa)TpN#2~eij8|N}pU6FX_x(D?fUCnAr`6XQo^&I0{xFZ4xo{L!<w`MrrN{?ai?>Z8G5iuLiPUV(8$M=)rjQpgpFUyj}G`>G*4OZv~v?tD?kWp3}JOda<wncdy!>N5XGN4Rn@vTb~o${Xz4A_S2r`_;XpqUpAxrJqT;+aBNblhZ?(+wJdB8u&3Wqm@Z7I)JP6{?>q$w8B+JnnEydwWNG<8}OtNFEIIs0<FOSbHcBK(yUNxT>KE)#mj)N%T~69eR*eR<YyV`?k4LQ0tDEHjK#=aVZZmx$;U4Z8Qv!htOxSlB?dm3}~Rl9S4p;7h&ZvNTww|m3l__V}llOjv)*W;95u_PrGy|)i{X^O9^5gc#iO3o!peAv~K*=SaZ^X$$fBF>pEcK3rU2H2q>p{1u@%<+Y0mLU(>{5>c3?GA+7)B@>1Vh%Umfsj@#5<BU|sK5`IoYHg-W6a6t3!Fm@TP6)bHrsM9#M%P>jGy|V-=W1oZ^y?!Fv3y8ozSswn%FE<r*w6C4KT6YO~L3}h%=H)jHo*<%gB{I*Fr-j15_bc;c<QJ|_keEk^L8oh|-)X5ZROv<c=ITOHf0@>vL3^$)|K`2J<UNH5(@z%fwR}SI0&YwdU5S2<px0viP5N3a$6wA=&12s-&XoT^D+5*<B}4TBXiNSFx;Dqd0-sqt>%|zCufUqMp7j=PH!BSy*Ej&Bpev<zhK2!!(ehj>kq|TqfhQt{CP*dv1Zfhoh7PH`cOc2H?$@EKh6RJc=)R5dtMmar=?hQAQrK-;#?mM;4$?*51~Qeh2dnorxKT}P=xXZs;;@zT4<s&3%HJpek9S?_WJ3nf5^-k=2zD{94vUWIl~4ID-<NOu!wFrhI{zu8DPhKO&WC3qcgiEfmt}@CI~wI83|N=HXFyt%#MiU*v*xGcsT<9H&*!idKgl%HU`H?tQg-jKLiYD5>;C?)Epk_Y#Foo%xDq;{kw`RP_(?ZHPg)O?@VKeKADeMauwEK^7Oblpi_nMi^1s^)_GU2LOyN^5fg><4q57&dJo{xgZcisI(InW1MphFEbTQ1z#QOK8^_ccpwX?*i0JpaWJP)f>Rx~b}!I$RtHs}3N1KovP5{{dQ_atE}a9mw4ez4R-TtUNHk?SStIKU~COdL>Qu^|l(xlvXeWvv0+I$tiDT9R>4o4gICHpsX*-D?b(g4wXf&OI1O8ODi#ob8+5QspEPHaqx4e%-(!s=324jI$~%fEw4u*`kFl4L=MlnqJaf<T=wVftjFJM5ApeI6zp@!VWLO4^E8ncT~0Vh~m$4mNmoilNWoUtN(Yj3_q;;ALK#Tc>?54y)yufn7!sdt3&{)EpHWom{@aY++_`T%2%4wz4xS8*gZ|iy>fd9sEV(LV%18eT*G+VNsAX#IO32H6)_IhJ0gW>LVshya**>*ApYwRZ8#|_NuX0fTC15#nBUMWwOb^oMc0h2Z25)KL!wYJG&}w@uS!A?dyy5!hBYEBaw2AXdzRq1iJm7eg8_Vfiv4~lImn0*@sr2q*45}9Wg9wvrx=&}3=D8^g9WT!_M|QmXXGPGtk^mqIV?l3S5P@rp$%(l;vx&0*M347iQtiSHeb_0cvYqBxN<%we1S!V&cKicX*;gNZ^znMdDEw#plt+E3c$_b9;ByFEF2GRwDV#QC+Ag7?S~?EUf)o;g~GO^JY=;}Lyrbq)bDjAndVXV#q@bJk?<pB;v+#qpR{$Mqaz#IOnu&^mgc(7q$MWrZ|Q*i*mv`$Ecl6saBP&+&RW_h8J82l!HCsGe^IXoU7~R7l*V=Jx+)s-$F=$Q5a5Qkafv7!0gIiEn&1`Cf)LOWD;5-s6Eh-%QOQ7^G+ZK7K!sH1y{T&EL*3>kM!7B=UDoB{2$=tHTyvJ*r3fE-$;l-L+We@fT50<^G5D5=dClP2us9J_p$0qji;#&2GCYU?f+{W%Yrq}qahg&!;s(inh^VChguNKqJB#5K(;rwyNk~7qe(BEg8&qi*FMC)g?+HYXF;3=ugR%Tclv3!%*FM%=@Ak9|stXr@8Vpb(()pca8U(xDBF_Z~PWUY->}yg1MV`6WcFtv1xTlB6pcNU7GM-G5<trZ%K+}uIB#7JyFcE0-i=-ro8b*R>=Ba#G3I0sh2V*IL*;4(vmu$^g&NP)WyCM-W@R3Klh0=icejl!_;9TQBF522G%-zvxG}NXSo{m(v4Q!GYWsEM|0f4WRRx8vHK;u+g7inM*Cwime$C~dMg1QWmp-^w(3=$;ZUY*t!vPO5-*1!wocwZYwE->?}Fi<<DV18KkF&6aIljZ7-R%}IhoTz{OSj5ZY{5yJ`%g6N)ZE%ocYDkn~g~qI&NVL)++rEh;y<}2;ThjdD9X!G|QGBl})KZ--C(;2vl4Fk|%Q`m08dYVvuo6*dR}^WuRA&RD;jfVDu=^5wQdM<#!v@s_-EgHA-C<8@OR4a%QURH1>s!oCFH<2C&sA-yasmClg-fV8N1+-kn~C0ik@75b2$SL5h~76j`oYG=n`}73HZ6FR4`Gxoc0Cf=r!SikOC!S8@h-X5`U%~v;qC`~#o0pt&l&AFMR2un{GEEC8bFNE4Sd@vP&quP1rxiN)9gb09w8S(ZHHh}O*D(2A6!BEe)JcQn2N@FFgne1;(kq^L6lA1N(W#iebWY`CFFoTVF^KY0*ramU47bv-Q1ipD1@x@a6uKxvZ9Nr3KT@13ZRHt+rO%XzeT4Kc+43-d8&*F`KAb`S5YUZV*$eg$$3y)lIvV+cl8L>1!K$Ks=GbYNoHErj?bluj!Q<!+vZs+Iq=~U{mv;GFexgykJv#5M{GU34g6%mu=iLPJ$QPRuaxIg)I<gKDq@8N^7NzIFk0_HqOdO{Q(tycw{NfsLC5V0mn4~FG%JUyaFNAD1;J%Iz{8Fyzs!s<kj#;!^>hFj(*<O(n9x~~)icK;xlN{LJwQfWC{{0>iV%%F@adp1J(*^c2$VwcD;MoxPR-d|a0iq<CT2pH{Zef{tWdA4WLvi2j$U88mCrL-EQdjbH^;S(7*RynmQ$a!b^vZT7ERA_nL{t>?u)By$&tJi$4HYtOGPX*!lyI|OV`5^^hsAK^#9r*?N){<>p`%UjV;b7-bexPnZW*eR_}OKjkq3#4F2;_F!eZLU*1;Y_4OJP7M1O;HiBJw+r*k_13F4zeob{Cr_+nCiz9{ex?9{VDmKP$2w>BT@u#)F2Y6_6EzQVkI^cOb5%Lchy+fhU|4ktYNuBAA1z4Y)CG@~!D)2cWt1Ftut*vZjZX@lSFTVUsiy^v$wz~JI;v)w>&B)_IDh2DVLI!mrHK^rj?j6;pZKqKg$guS-qPb;t&ctTa`Prm{XC|f{Nf-e)+~}>lz?zb6dQ{B75GN<jjLt1lxlYFN#_&(bM9=a+B$mALVm@);$%MZ+v}D+RMsyb<!cOQCWx%D^?N_RP3TCb$_(kgIMOUfzsz@KXIw>egXOrvs+UF8_M)?UT!PO(WJ1BjJ0ka2!ONpFJ7ZNZ{6t+r4)gSiU<dK;#Asvp0Q|yOp1br@cN~ZsU>DL`e%q;DPVT|-hrVQfy9$@3(AwDTtv``9Ha_0~-lbsJEDE3%q_`Jehb>56L*RZcecj9MP+0T6vu&=MC4EV<cL2_A1_cHZIk@~uvuo$CRI~6k^sApLk)eib0-qs1}4a_`{wx&8d6W%2S<f2pNxGbcJ!t@*CfKzF(kOzG7nILHWfluv--5c_EDgTJ(8u02$%hEplbIc%%76576dz*<nJJxDbRUgDl3H{QWME=HdkMzSINH)8`4&is^LMTI-mAf=59m5063~t<5wqy<(k3bJzWB%Toy4;3!tDQH@*pN@Mtbk{#bU76cAOgJeRd3(7U*}>;p=r*El>fkped-8h_MF1SxpG3j$gG@zw}mYGhopHQHQSWUjtjohdyFxkUBflCxk{@-&WuBlZ_?&YCdlXHQqIfFK#J3b1fc^$d`$<?>@k<foowBe+u(u$o(Gxj4EHpJ_|#hjRh9`glSMFd6Uw_Xr$a(J0`WS~Av_KTVRj2e9^lg6JQ4$uL+T_<E=r*a(RE3$ut{!ny?%5hK}0kUwcE7WI>s1bB$z!{+6Ib-l9eu-FMA2;#EHeu-AE=WmnY^+(FQkoHUk=0F{5>-aP)~$I}c1na_!>@*c@bBaw{z_2szbElIG1MJ>dgXDi`=jXYr~=)j=5q?3hsBPwK<-|1}UvAOQFOWk{W9h&tnWGmF#!bGlHzS{+O^efKbgWj)l|?D9=h$(e5jsO2N|HRvkM%c#ih2;+cp%SX{21xNp%V6UUs$p8%%>_Vi(WP;absV#*s4#)5}M^(w2v1%6kRu(&;#PT-<ObE|2;enPkzq+_DgpxH5g+H3+`1KbogVoeB*^L{{iN-@Yv*eO2K>%XO4MyIeuHFL6T{Hc-uT*J84}|xUgtIy??%(yezqN3-Uq|9kkW+GTKm;j85K4M{85#ts=vH0D6Ya~o#xuHM0!^cUtUY^wyoM+>T0+-!PWxdTUvNopECU6wrDcfYas2Ow8miqC^N<=aeR#A7=Pn~SEqM|%EIx)#Y<$Wj{gPFgXLGqGxxqDoZ6ftXGa){p&Hz_KEj9guy7`b^6iyy^{xZ1CQ}ydqt1O2FRJ@BpRI6*r9{514zArSe%rm}s;%g+<kdh$#l;Hg;skatZ#UB-Qg{dI?7RALe74SxS3Ov}2p4i)IwTw%N&=&hKI^12-P{>$0Bnb;Z(~}Z?LlVXSnHan%O0)L(D}`vh=w&E`=p?>D{ju$uD-!)T6;gxyjuu#Qpj#BpW5%1W9om0)6&$^|&%U^}lru)<W_zzIljj9wRtme_q;gz`S_3sUmgKmGo4R8VSCd8p6mp$JsGpIYRwE*IGeL8ni)#0g^HY+GO+6^Gb4KNcfjCyWBubZk<CL-;d;pDgd}SBbtbccVf)!V!;^v@hfM*OC7ON19sjw{~BPb)h`OVi{8<*j1RmLeWvOKKRI4k=f1Ckk7@O`Top24;+&8yM5>>_*44Y@EFG0f_wP^3q4hR3*;fI0}ubfVN7Gi!|JvWs91fyG@^THpw<UrO8%e`jh5tUK<K6JtXIbwxI+mpc4why{b(x=&TTd$P@Yk-D8=)bIEn<=LM1x{7<O(7r#2pTxGE=R(b56Q|RYscQCJ(+*|Z(6`K?ygUod09ztxFp}Y3AjT_i$pI~Bfne6pM71l|OkmXkmuqavQ9@l^^u-5seseDlXODO0Z#1Gfi4Zf?(UW6CVX@6pt_l~XamwRyted`;zEPY;$^BmCg6P;C;ryn8{PV5Ot9f#{gNmSUX^qWW)oDZ~SK;X7st#U9^8tHT#j8AVmvnDxe>mv4@sbY0K=W|m1G9wYV?vT!>6}Kjri%DnQadopr<k=W2}Jlm_c++J)rRKUOWnBJ0f#S&M|LPUseyt$i?1+ktD$l*OB#0;S{g*J1^$uhLk%c6>JG12EHR?rUPd6m5W7O2vErVTBIv<M%aU)KM&o8B)`gx>mD}!?L)gZp*RR+mS+<60_~b9Crp4zBw2{@}q@P9qPlF~L46h3)iT6rLLHu5=dUupR^kDCQ5g?pMl*x4zywpm;A)uY{UMPQ_2(A$XselX#c^tb#3u$1r$`$|=W5K9u;~%vUGZ5F+YoerCMC)4BJT2tmf;3PACsxC+4$vLg-@a0H3+jp{7;{0NofHLV12P4vsbw$N%)I7qFoF}Ty#rwfxV#{zP_BPT2R$QoOcPnW998J`kaW8ysc=$z$9QTXPUT(L0Y?6FO{&|x8Wr5$bXB+P=HUP7r456quv5m(cSCUz#9*E35;}hP_~KO6@tkM54TVfME@@%ix!b3%lLK-9C3j2^kL7Y;(ln|rl@YkQF>uULz{kVX>+g>uIXuJ(PAV)OZtJ%A#k|!?Gjt2-(8Pb)f<*e!IV40SzMw-+e&zc)h9AR*Uj9gXK8+&H(=AQRPkolo3xJeK#HG@aH+l34h@Y>;<fx2oOsC8SfedCue#UWw*({izr5UebxfP)kDWX^tNBH&e=v5#F{Kz8`kF4s$71K|XsPY0g<TG&7Mz6O~1K*z}PboDd+Ix?~zNfV*TFapU_v#;zwAV3IZcaY9|5r5}6d%zdlqVuNMai$W7#{;=%&EQP_K{}^uJr=3!GUYip;h>JhG4s<rXRgr-6PolE7>P(>F?vK=E;w!JaC^&e_@KntEE#q0DN*vZQAhDB1l__mN<#=7{{bR5>-=%C-d)GWTP7nO)=Oc>o4dINOLHK<EwKQFG2Aw>mlZKl5b$Ex%ggIL|}t}NIaGa-gLei(XMwfK7b`>sMmxP?f5`Qa{;VCxi|$IY-q?A5cOk6SrGWSTf~j1EETnuX?NRGBsh==a~EwE_>4d}DCSwqnjKa2^?&-U!^>azpGwo&x=-YA`9EVKkDWkadR;|%kB83(uhFx4plMnrRz8^ZGJV5g%50(kZ1aXIlRu71_3hix(knm+mdkhD9m<<J`z$6h8NJnU&CsVY)S_irjo53z!H{b~$CjnrBAPegVSZ10GE(sglqYBZ1;?ASK+BoN%M)bKgnnwQRjz3CzH$E)R8!K^3M_C`DBUi_b*h;#B}hKPl`9Anx-9lVYtD7M9AxqO-qF)uEpc*GG83u6ke)^SEZ;OHv+bvo@8fCNB8wULg~SlISGHjiMnI$MecP||F+csyngW6l`kiK@VfOB=mLeyFwN<}95%_%QTn=lQ_Y%q=w6WA|n<csmWmx(>)s_*9vWA!_{RfkM!g5%IjjuWv;5>t-LMt3xQ$w4ch9D{na@6;LI}j4BbXrJhb?jmOB~F~Ih^gzlH!z1m7Din{b|=T?`KfyylNNeny=KHsBvccdiz6#UZOFx%C)(SNoO7lOUKmmZ78G46O?)zMNZ(nMU!r{DFNzJ*5C*(*rr6M<ca-J6@AMh}U^DPqQn)2HA*&Wydv*n?|Mp$o@FFZ1#3MA^l@2HeS6uNTtvtc)76i?i06qV%bRHU0mK|8qYrsm;>T&qhmNpQeVXN~O+--sbGX;h~wo#O2^BZ*LF-rzSZ{V9mHYML^jwP;4#^_4sC%;PQl$m6F6@!RuUnRc=#5f|mnZ2>Le?F2kFnDt=g3O8LToM5!xreM$fA{0S5;S}HwxEU)rr=!l)q0@nl62E9O9p+uq-utiPKx38W(|tThDvs8VE}ZuA2L#<iu|g*YNI6^++2OVUI}nRFptCVPmU^mLnLw<h;DQIr&cn}c&aNL4cmvgJ4ooUXj$&)xJuU!cP?eRdiTg@v5MgC)*+!hU7oDuf@QOhZ0^%Nlqx#<u_t`iyz@u~ueMH3%AN<wq~-a5F+>%~<*pB>O*Bj5Rl5*xok~A;M*y~50os;y&v8zcvrG;o)w*Fecq>yu#bim<1Alx;#~JMAxW*9SR#;kn<37XoDJ8}@RghyEh*>MfmoR=QI9()>+Ueg+JR34{cAg$<0vcLLg9S@qT4iEP78*}$00P<CX(&C5Qj|C7FJNte$K*wweDp{t%k}m$$mhXc+~G}C*VqSd!L{IGsxa4vNnQl3Bg)`do))jp4l4I&TpU>wjxL!9@1qA`m>+cJ4y8$IZf5Ghd+#x_Q^*as!N9Dz93ug4;XnaZP@OWGLnAQO(aynqcJ9p1D^Yt&TKy-1098MQ+F$d<%HVTj8s8oK?zpSt8O(QPO5&db*r-AU#^F4NRFK`j4UHpe(g}~g^05F0F-BS^(sSCBkMjim3&UJ$KDZ?-{9Kr(eQd8l_QlNyy13<~lDfID{KNm<+*}YXs}8_s+jUS_qMnm-lbj-2{<Ule4HsyfMtKZhz#X2ud|%*a)hZth>K99i>vgok3}G><;E^{UuQvu2#E>9iSu;zq%!*}!7E4ydnvDxnqwrtZUa(w-Qg0jGI`Sv;JBC_oJID&^^21b{*62p*mE;C3B0>oma(6b5T0;{{7UVae(PnX1*<s=Dyp$llKG`19RC9Llq+Q5e#GQtJW~f_EAQ)1$uw`4UnQ7ed)I3;1cS-!0p*L(5CuNl6RzL?{Obm!0bgSEvr(~5@A^UHb^3&iB>XF9Oxf)7tC{*Ip$q=3+k<wALo;q;$VQfBS&t`Cd(;B2OVW6W5zLZQ&bLTHVciO3LHVs#UjREbRcjpQ^8BB?8GwyyMVo6`_N=@WKrRf}@s7>~e0RxK_QYAt;C+Mg^j3t8#VKOLv9OHyvDWd!MzalUxP1TLny>%<~R&fYtu&%*MIJYi}nbMevuX|iZG(+psqMCX!v04g(PF}82kD$1RV2~<Dq?l={91NV0hyK>Q2Vd;FKw%&fAUpg`K!ZDU1$0@HzY42|y+i?9AA4*IImje}iRLY87n)ZiH>u`CyOTt%L)JatXNyAKZnOx@6pzQJytfDvko%MP5QbM|<@7gFHv8D4-NwwE^Klt`Mr@NOT&G!gfg?y0RW~<!EBm?;tJ@1w6-K^#@NLby@NF+z&_%nndTxtwAKIc3Cbth-+TV!EA)t~=KX}~pKgiO9Fk=#1q%GRby9G6v&C=w<^>&8HGcw{jM8CkXnp1s$ai;qAtwL_Agzmt1_uL-4{FQpM802l@fRsjp-4=JDfJT9McOww)Lrn-B1uflQbq^`h#AqQ&H7Z>cA9;7Ey7W+W`cOfyx0IM@x=>4E81a-NqRtb-SkI|C3t9dc^a+w7o_J^@34MXw+BxK+azfDqU8LtP&gP-o=0V{LT8xB{k>s$`T|os`;juF14vtKr2LJBtn{i)8>6FcNIjJHmp67xff3C?7VjLW>>h5PnJG-pA=+dODK9B`jvvk`9kV=)NWuZob%Q3JO;y`K-UP_k^(tvB=KDhriGI~3jHGv*gp1~?egxB<VFLFgYmOK_+Kp4ECGd&G5I9q~bYM9#wyXQ|n|2Zv-I&GWE)VN>3p-_D_IZ#!iw@JbbXY&@vatPbz^B<`+tSc4x;{?XMRW6713}%X6?A<OX#LrAsQIF-+u6}3<>zBDhVdcf$xC@IF?4S##td|^kSmS$5C`NNOJWEgU`cIuq@^9yS-$N<&fN`$nj{5DxJ5{QW1sYh`GfyT5N#c<TzBQ6Fg1VV(Zvus3tuwI)?{K_ywc?lgx>N$sy@7}b5d4Y=gkmB2!Hk`ZQfaS`aN@X0kE2GYoGs_m0N2cO1s{5TVrh9DdiR&Z6GqmH!7C4w3!ZHP_<NiIrQ&aJZQq@2eE@UyPbxXU5OI^!$#y_7SIC*jYn!8-n4_diOFd8=)}fD4u=V&HeP>KM`~~DfAcG=@qh1rra#U^65h(Bp7qcTK&?6|KXMNX?lviri>7E28lq0V1I%VwFLQ1#(3tg%r8DCW}tjAOCuQS^!2?>4U4_1L$J|IlHAXzdK-ol@T-2$&i!5g~+45lbW)VsHivv~eaPSU^sj9w&?dNKgQe)@@DSr2)gTUhR_UJYkcz)QPY^`5;PjKbnE&(O-oKFwhKjw3hRCnxcrN@#li2Y`DX2`e9^AlfLRQd3Gt8o*mfGY22}F@f#q51;@nLdI4?kAw_pMi9yZX4z<Sd(B8Nv0%U$5GDn<KMmq|)Zf%!sB9wQF=$EGWSiGriIV`DW2^~q84DAf9|=e7rF*@z1mCT@Q(8?dHSD*>gxT<xD_hpzdmSFlSnDYr+4O!3Ia_}bGoW8>OitKcZHa+YaFwNS4AISG;OF@?_YIIA*GzzLEKHZ{X3m1T=%jI||6zZv233v@W?UmA$%TG;ZHx)MnUFpN+_6N2*dLeKvGywcd2DXAc*>e%^dm;WrOyfK=pwy5%wrHA@kQm`aC~8AFB6_-wF#9D2|^=$@Xu_PY&OXoukQ_UJe47)VkggVz+&RChNvT|AzC(S-XyRr(;|R!1p#FCzhP1_^fny+Iu(5K7w%<z=}nU2ACVAQ2#JfMjRDl+nUhp=JdHj&7(xB5NCQ>-|Ee`Y=cy)V=l8zBHQE<<T+BVYlOFSz@jhfG(F%M%>XITIUgYM1V-Zn}I#uNs;tuG|YczTet>KC&zEU80;6eBdx_%#O9A>bS2Sok#=V@aj)D|ej|A9VI0d2I&%8{)cjFx3eVu{_^Sz{c_!gHPJr(6iE(OwNf$WNau6^e=aS*18Z7a-%t4`ydw-O^n6i)N*RE9EWT9?c+;HlG7|FbDT6bG$g1>-jURJAEdh+1q(l6124fR<Y37MUM!lv=ZTGEY{~mRtM5q{Pobr(gqCDGS3#C*1$A#LMCBw&6raJLp4Zgo*&Qzm-$2Ov)n;a8Bba<*Qu2&vGL<fZayB=GHe-FVD|N*R|OQx%bVauyfrUIScwN(D<Zgn+bH);N9cP#i9fP6)lk_Tbh!=f>T+qB_d*-1eW$JcmCp_uHTBOrL^SGVyRDU)7|`hM(Y(f5e%tx(GaK=I$_Z+&u2W;y{|E}Jdq$*8N9vM7F+xNzlHtI>GijpL-_%F4k+1d2sjHenOoqE)yRZl_rRF*Fev30Z85O9J%A!FtEftcW$wnS;8jD6fpGlnEw(YK2r3-5_YRhn2qEb7E;am|J;vn9DL>iVT{=}MD0d!0c-xwU~7$D-sgDrVuc?P1X{Dmz;DQ3(C*<7dwc}hdxbGbQo%#TwAvu9hCQ#*4eV42IhoT12!TP|Q5-~p?MD1=7fD#Y*(0TPiN8S=;{l^ON_8pmV51qqUVbTJ61iY$#ciFrg^1XAH`=NVRHTI40I9i9!stwE3Y#CW|u0RWq8zD^D)I?Z!P0G{?I43;S%v&Eg72l`C38@}xqyLwv+&LE!V&ET;T)FI4anbE_$*$1p$jo!(AqfB)nW4<-fxYVD=jIoxW^;?hSv9zg_cPj)*l|HZ=wY188e(`E}9avo40t$>7-Z29$Vm1$uh{#I`7P^RBw(kQK+rt#Nl8BGcQ%#pw7{UzGVRfpGPfeAm=rCsW@9iibB)Z>+3UqRi=BHS$*9E0#73q~0qN|(IRu>h$#XeZ58d1T^UvshI3>E7dGO|nn0S3ktvyYQP4MeD7&{N8N;D^w*k=G{1d1&KepNK#?x*nn^7`3QQR3}ds?P<jRnQxvaU-)az@#a_>G7!52u7h8#b9&r@O(eYyESi)QNMj^kUemHIZU`MIXkm74QLjsiW*S9C3b%m2!1lDvRFGt7u*;wtY;uy-Laj)mTBDUHE^yc_S|T%yjoUfQs9^6+h5)2)m(2^bx~8-c!yjr}hoaLTd=W~=gi2v*WqjgaDrPcHA&MxrUQgz3xj361@1<L0dES6I&Q}4Lvyj_d$iN%`s!4_~oL$)|@IZsw?!}dWwH_NGuwnL2LmRs(Wy4?C-1A|fQ?S5~UW(^OcVN{At4kPa@8wFDuu@!fN%$(F^wC@7IJvi$V4lBrEl!ca;x#Vi3Y(Rc?NUyV3MOzdFm33Q22r=-5;pQFU@)`dagVMmSy8*TR)%HW(AC8@?{O=ZW2IN*DKb<{wxMuaV?Bh_YDBqOxY?BoZJvdt^5p{R;4Sghkgx$sU#T?!@3*^||DilBV9&=5hidn`3gZLgk2?+I_g)$!JnWr+)Mn_!C|Z;O{pNUQchM@xb&#&;WaJp&dQlWmSD~4vR^aZDi|nk(WlE1+`mD_5&Lw0}<#nl_ZbQ44gwt+G%0w<ny}Bfwt3Ilm#SqrU<8osM5IC(JlvlVNv0un|xiMwF0NZfq6YsK6*j$R@Km>@zo;E+xOV1KOu-KHd$$CyfMW47it^)$92nQKrB4N7m7zAUTZ57ueGa<oz5n8evEgVDrZQRm~btU?Wnx6TNZG!-j-B3Ry*)Ng+!e^4kHW^WSe7aUQ8O#K7Ae%ZLpc`aIUK0I)Y<rIILF35zGD`H+i|>`{Sq(4Lv-^^$CP51q8QH_EI_tp*%%gYyp|-zgB^U5O-cnk$;LYV{--LSC0$(*RoNpm9rxkw}?8M4h*(R~tQ{bqznbT#4fQ)J)&ZNhYQ8S3hsQCrzD<Pg2qr%BWkvApmsV&^5+F>PJYFDdgC>ZQy&=oXKnboC_ra&wZfumwMb(R>l5s~UtW&&zR1H2r3Xv&vk(X3dzvk6gsbjIMSK+E~~UJ$OrFZLN`a?;gKLawgcJe-L`VViS>zbG|jd;S1&DcfouxpJ0EsebLcRvp_%*=+jHL-<Z;6U~=@b`>;mR3h{Q>x1A2La7lE-8l4688kDY=Dr4S14(Jypvntwk0Zy!)zn#&AhW{-WW6UdL0(~Uf`nq>VA5h?(Ad<Mal%ADF&&R;W>naZ47a$1ZN}XVdmx1iKv~}e49s@WI>fbZ+R!*d--j@o@^EAw-{myipAI}>B^*~Y?s(E5-~dbAd2cjzr0Z~+ATn$Gt)%(_ov*Uxk6<)!Y%!nIdK@SZNYYNwpR$6=9<iSC&JGZH7BxFh*T9b`)5-^yD<-vCy!{kaoIqde5UEK-q*-e_1;)72K2s3<WJLY|)Cp}+Q&TfG0&6<ic(&mVVNew&ZH#)HTJS<R(*T7Ntk^*;f;CoyqI%;mKWXc`Hf-OHtfM)!`6OjSC+?E!RBW@}i#CnL$m|04;buGX%7GyPK~*KikrIM?UG${d3vBBA*ml|fN9ggRuVvulN?d-NI)E!B;&a}yRLc2-9}4C=!M=0#=-=|E$QZHvp<kxUkG_UAAl}%7zH6w)`M#osAW3fxQ$H?y0$n#a%aImmbo0L;8Y8zg*>}}l6dNH1lvns%K``LFo7)U;jxC*FB&0wkyoz-)u%q8^im;aPBMZ9zBH03rSOF?Ki6kNLn52>e#C5$_U<?b>TjEqq-?=GslVsRkRUV1MqMMusfC4N6DFPwL;J{KzR76INC1zw%Z<8SBvK+Bpc}8!Tymx{`P=reOU^W*H6>0aer+S}$m=I2=5h_xx_lENjXXx0)a5J*BhiGaiRanzuzzfbULKv${q;snr1MR^unrem%5i*WSLnIp{)O|Uzzy`F|Vaj{0H<cS=0%a<8p);3|4hy5}qf<2Rg5clanRCXWZ49ain+aynhz?j_LXn6_kP2lWGKYUU^;HQaVIayO6dg~P3AMD`PRb`__{bw%xM^4fQ4oWm#)>mt5v`H?59OIe!39sHk&Z^E!r=@K7~p_uc>Wv2ER_4OAz^t!d*VC$OWf=sc*KsOQpngr=`rEU43C6~0Sh>g_y;Vo1UDHdWf7b%UN=ZbonNIjL|(9B5iD)xt8?yG5QmrpO2}HE1YOVLBb6{=yV6AcZpP7|XObX{n3nEDXk;g3AN$hBI-cqX>2D$AnCAULW8z2-5flZ(K~+fnXtWRV&^b&{f)R*~D7!Y$AuOt9$sLC}&KhIc^7!PV!q&m_a1>MqJD@CP0t{Sz$nSRw&7_Bc`uP&(vBJWX$*-JE@XtL&T<K_42+bBVTBt%C90=VY4koUMZd|?D>X43zgEA7V@Krv6(vKRt6rqV4NXnRK$lM`x!iE!l<{|?gP+${cu_|x@`ons@1{?tk`0yEs#3-2l45bYS8C!ybr=kluArugzdI*08l1Zk-5E=vnXy62Q3Q#b1bm0vMbt+H-asV6{KotN4Am9KINWcXTct8O}&;SuM-~a>=00a_nfdT@+zyJd9K!Xp60&sw#3XlRh017q$0G{9k3_`#H6^Nh!AlL*Z4BP@?Ac3nx;ZGYcRLpE1%7t_gajzv8!w|HllWi&7(=R3wnaL}xS|?3J7a|Ub6NaLkhcd%Cq}^Mwy`bunPtK3<yNIghuOx)DbTDR}4&oDunMEW%#X^N#@OVmQBt8BYUWeV36^kO6ZRH~LfrRW57n%)YiSczphz(M47WX-^h{o~p?;`{~36+I&W=xN-FpcIwXT_0v5;V)@a$d$<Y`(2~xyV$pNdyTFhGTwMJyW5FgLU|+EY$oz<j8V$VU8y%@oy&RFb4kPI<g3nutzpRNOv%!9-o7}P5h`r-*Ful7+ervyw#;eaMe&NgqGv?2tgy|nRPRteXvN-rDN73Zdk+^TrgxO#54`QV2Vu;#|gYgxJ`nWun;eZtboBP?hn=6Y@%-Hxv$rdCGN1>{$>WDp<+G~(O(z;nITpYFU$#1xfHlgSWE+HdTC)oIGj9$MdEbqFsD2DO0>~S8`GE^Mv;lw1u<k5GFF8%6Q$LNf=F(VDYJt+ge6Q_33M<T4o>VuXGIp%|1pm;>>CNMFwp3sKu?Hq-yo(CGphaW;Tl?YU+au<I9F;HvD~rH$jNNVYKlFgLwbEh6&aQj!9Wq-L%BeV2RHk&h^HP+&&4U?WKDqv!lUjp#ZRb^%Sc~k2=O;MlX9Z=V|+o8?aT;TAq>XSAi0cWdoi$wi_(YQz}2E~C?Z5N$TK7(W4Wc#BW0R)Mn^pzn(!zXTw)7im=|5oKom}BDh$NlAsD7%LQ#34v34*EL($(H&QTZgEh55mm0?kg7U>W3!DM9lPDUuSu;j9#%v7s1)~QGkeF~a)s5CenB0+>8GRd>>N6;bD*yWjbNTRbv%q+w%l!$)lOfU7Thm{E{#F>0gg_O7UYxtPxKTH}VVhnS4GNSmj$a?0|uO(AX^^o}l%S2c(LeeBA(H$Ok@H(0h6T%P&HTkRHh$J^+c1W0MB*`<HY6u}=G7AlQ(9m?OAoaK*Zrxq9bHeOj@6A62HD}CxkC;=_32jhJggX|Qk45@RukGlXz_^HFro}zePVjP<=M6+l<Q1{X`MU*8r&owkgOCP$ND`T;db`KejTVm(-Gt0kn}Y?}<j~x2RwR|E%oM57YizPvlL~jR##_pzK16wvA@=;iyZb}M`JNOrb5w?*(9o`fn0WzZN{D32E_Qj$>_d2r6nQeCMby}i@VLj*&KuGoh=MPhAytDif*G_2V#-*~UPQ`izjplD^w+R*c_Bl2j4YX%!&5@!a0b#br2%I@17pg)F+q7I?aDm4Y`z<culC%S(`z{DdZWaGgdz^g5RrztFQ38YOiay!<+Ku_H3>3A{cZ2io~gS!Cc?7+4N7?~^BZ`i`>vM~{D@f6nUokry1lr;6V8cBVaIWL4a^|Um=HBWOL-ymLqu&F=sGA#RtST|6zYQaUy?+j1BL!5*>@*7lRZIk)V=YFsdxg%Uc``^I-sQwZE62@8ZLM^nn!KNS1Ep;Riq-`uDV|6-=XOvvxNkYvK_deP=tbmX1FQB5r)%2`hq5e+M$8S;9!D|u+-XAWZ}MsF$*0!!BUzMR(l}Nh)M`8DiM4t9@atsT(YM#JR=(ZyCAP&Z9)3z6f_YRxCxF(1X5Z|Co&N{YrNU4FdFQz^l>fYC6pA!PH0RNQF%bg!(_-<CL(Cpe%LX?@WYxQ6GOyYoQ9E%#EcO<(;yBMZ;Tw7zmKFCGaRfletohs3R3fuhfF+{#jkmUi6Vb021;baGQrNK5<%v3G_BCa0xR!=jQt@W#Iyd7IZ}%Buk3M+ngf~HwlPG7!Rb}sD#M}2;jtgXYQp;uo4$T&dr=kmm@DiTs3{z<z1Ha!9`$nReyL-ED5&L_a`m3MNJt+Tp^#~4haYo(B}^8<qdFW*hJzyLUx9t!KnXV?yes91#Os)cP>?9iK7?>67TIQaIxK#Ee!K8h^=`pwsfEu}A+ADV4cSIQu~RJPqWpw#NJ<_JJqW{0Sve3H=Q1IGlsQns@Ty!aq)eDZD-4e~95jnWD`SH=T-U;N5Jjjd7H=2UYs`DrI09RCtWKgcqoMsDDk>5)txokpGRpzAD(vw`rhZ$AnYOX$wrG-;5fc%;k<^Z|2T#^eyy{7KIB4)BMC|v7DH-eFk@z~AiG?T`#tvpElR1M=my@v@kOinz4Grwu2?)ca0SFWYiowV*kP|Hfn0gceNR=NNh^8?yG#-SEaU?}F7zQ&y0s;&G002-obOV$9K$4l~lAWpp|E{FDN>m1=nrc$kR|{?p$IMP#77j6xFYx7+ikM4g<W6RgSY@|0=!37r8BZ|kn`2}*)}aoBByL~79zmxQ*b|0;v$FM{iZ~IuUm9-M>^+kAe4bP<@yt??j5EMPlBL0i<juWxtfk*;W>iUu(}GqkTMRN<1W1*}@;6X6N2M-s$Xy#BG{I4Xn?#kgE44onIG<WYsr`y^K+A{C3Wb9PC+N#)^$%H77M03*=r#f^pC}%3%3@`z^b2wOgp@n);5;#QZw4a=L08BfPylkd8_*76*mQ!~{*T`{%{O*6z()hTnWKhx?ll(YE*Oz*4;y;g&~!oLxr+|=GrJpOb`h0~TSXiKj)nZOo-Fd-&8#|a9b5Rgv`*ZbaUKpLg9PElAp&7EO&>!_1QpA!Kg3qsSf(VRhJ?1TEEo~b$2ZbcyLW4YsBJ5i8Fm6JjrgZ<6FoFQBpzFYqIiTZ#U4PxSSY!u9#k3>ReW1FX3a<hY+pFjYl)q;_c%<z(ke4Ahe);Z4>)+|5r^phl0K&YfR43IdMvC9M0&K!(S~nN7#zbuLV=TWNC%wBdBa3vRHBrP7~t$w6g7?3gM%F2<NPh#$P3XD^$1D}x)*DEr8x5}d#|@<$Ix8go%}9`g$Qxh23p@cz%QEVB|0h9j^y6>6;V=5#SQ&@E1b|0pb&teGpfG93EA~>ZzL;}_PQL)=w>Pp0c*0Xk|5p<CYWtD5fV*$?&^(RkmJHejW+7Mi6V^Y`=7+?pD_h`XQ$h;FM?jy&26g!<t%Mw42OSEUsG`~au&+LP*D@XS%WQI1))iEYftu6kvy|)Ehp_mH6n70KNK<9k;!Tl>r0IyX&8-A5^2Sj2%<-6TWX{yiArie_gnMc9;g}x^+Y!c?2%#t1AR6dhIgYcBMBfD1@XOG8={0mz^^`JrW@}uL|FIUhDV|Pv<r`$TN&cNjJ@f#nQf?!n7>-RJz|`d>!2E=<;0m8ohF|UtFVhC2fJFo=@s_sxzYF_pFDJpU}jX8XV*%ZsLnDn65${ERv<2sHLgD_BOW0uOzx?>kK`|NJCeVLA%RO+VM@2c<As#0$ula55JL_1-a-C4cJ~Q|5NhrZ`kekgGLtmLoPS8YG8qa;MJNG8e&iDx5XaeMvM64K2(|YFMlr{_!Pll$p}UN#k={G{UR8}HOzT8Q)Ng2#E7|6p=8vF&WjYEMr$`o@&o)va(TJ)#%?k=3Hh`!M4itTcF!XrTCi`<i+6n+4vFlo;V8@?=EYg*MYOaQ!H!8-ZS^b$J2&km={s|xdVl;7PdU;2OPR7Bb2PK1>E73Qv(cLp&j$P1Vv*#7`_%96Lsi1Eph1GhxMVbsPo9FWa680fn;9zRuC;e~T8wLjeOppW%HQ88*8?*#-Vo)U@eM#hPNM|E40%KUGEjNHmP%*l2rsbL_HTz_bH#dp?M0^<Hd7#_+NCt<vQhq!hXMhXMQsz_Ve*gyBv=D3o81bw%pVe?QxIC+FfcIsHsN@3-P?onn6hV5xu2Py(I?AO+!*F3HhR3pi&2KS)*+maygP(2mZ_gAtD|;gn!}~RQ9R#n&LQ**QKpZA%ATXZCqWo6@{_cD{z_BTd@-_W)MX#t%Mg=W{YomdS^7S9aPBy@Pi-m$?v#J7+qBBx6@|Pt1NI?=j#yD9DP}#MT5Cmytx?Qn+klfykBs}q&?QCKg+B~<U9Ux<K2YF54-cUSTTC0cO;O&Xteq`_eUXO|w%yz*uQg#?BEF;pzCsQY*s<j7$#p6MA%&}Mjw{QaX@4TkM=nSe8#PU{eIC(WIF%rFE%)77?Sc#gb;srWq6g;w{#IPWTNJWVnSBQ&=tqk@vieVYxuWNU5!Z-NC*nmde?5FCd7|1ZK#CV``{t@(rlYdm)mzTy?5&+zd?|&C4!EZ+P7jh7cGPeKIpWn7UaU|Z)UwhqFNgJHQ5XAzcD-e1B4PzJj?fGg2f-7Cj=y>qS3^V`kgay)2MWsq+7=W%2h^#1T)>Bm)%W)BL$l;IcRR7u}sJsi$j_e{c6U5&wW(YFavQE&8dVsV96Q^+?%w<HNo>8+ZILEfgtumW1P+Oi$px$l*Uy&%|3Q{zeCbnWRjz>AVR@=KbV>A&>(qLLcwKhjVNMph<FV`s0Wb-YC5rUQre<(@Zb5|1O;~OkwGIpUfzd0)GGAIhgKdqf?P|2q^(Dx%2wS;o5+H5$@lG87>=^<-#)B>k};87VJU~cB1IU?@}+n)V2+WeD}K%I={`t(^)^OTZ=e|JQ6E~;_M1d`9mVSXkcYn9NB(c3`=BVs^VkrzzZS&DqdQjstkG_(22SJN2i1xoOsmb4oYp+${}S9Q~mzJyqa2IQf1ATXOV&$qtOCuPhB)I>2sxeP?Jk|mUe4nbOefsRFc>Z_WjmzRuzRxc>CBMWnP>5hmzh{UhWS~uo)qT6F2Hr1wQz@Uq#vo$b^1I+>ill3+A<ef1UgV9GChtEzw)d$UjA<<Mfw|N2Ei9P&18+4_8yz{p}-0au!uJ7Bh1DDp(M`}XFH0-ULee3c)fV8-J4g$d&_72DhD3bC|HK|-U0h*$=Kc%XkrDvc|JpqgY1kfd95@vM*l7UgQ(PVb26_9sVFjbJZ5!X9!@{FBzAAvSakU;DgCo_KFx*%!UII$4qu*wzNL1V7`=qp;mx9K_j5H_{%YG>+I8V8yro;^KG;5actPy#-)n^VT*S5E=9sb93T1=6!=RZ0Y4FsGV2*QrJZKp;)sGcc+_A3qAz5_mH#LC)Zfh;`8C(j>#VqffYWZwz^`f4AzTBRB+$4px@bb&$bmI!Jjfx_1Iz@!RZ{fmblnzvS&~J6bx(Q$}AnPM~raFhev%mzaHerwQ;N+Z5J6RGf$j(^)-*oeh0PKAc9Q>0bc^?LX}YC_s?x@KM>gGhC!xMBlH)&oSv4#iEEr>Ts<A2)N^%b7VCB7@@R3n(5dF<eP+*2Mkr*iyDwK=5e1sHaQd*H7vu&a6EYlqgpO41>=2kmFBw^DoAruU|$U_$c%O`Sw4k7X~tbn|E`IxNK>SG6Z{Bjv=Pm=4M*2fGf;%;Ix1XnF3Fv2pnSWmET)H4uLM-A-Zl!2@Z<-8zf?+?E;=~wOwC#dAZJ$T;2;sR!2Gx{PT$mQg@2SBe+t6t9&bA8Fh3X1O=F6rq%U|fwGn?O9oVW$0<}mFls<q_JO#X#xw1?8U{awX=x*}>CbJg$2dl(A=0<I_4c2+eqp&?=z<*l3$hA!!s2pM7dJJwwZg_ZYipmcQ5&tc_Ij`1xGv{&V3Rzi3#yFBwCBzYu=c}RsU`kTFir4x(g*B2RUq5zyD-YQcMg4}I!Z}Pv(6=2<q4YsRUq1@{C?ljISL+Gk@(X;xz$)gH<gH@w%hwoyZfV2^FOhT1S~xPTPO4_0tV(R|sLh;{7g0W&wK0}qo($Hrp(!J7c9d3-Lh)*_cr0VTYEL*qgbDI~LbWgLEq@7u(5roMFJ+<<&Zb#thOko-lp2n%HF1rN@ei>7-c9=XP7q8Y$pMHH4N02pa!nlGxx<9!&{mkKeRk8vxMW}^VF&)u<Y7__rbP1~+9=i}O7Z(yWG~O@38BfrtoI5#Tp)QrAR5vZO;wR8LxA^c^C8~*au6rq_!og7xcF90%-igVd;6LG4p(ePkb9BkPo|w%?P^%@OwJ>v93;^06-yM>`vp4s7fZDSrNNEq)ZDSZ_~mRwM49%iEDfveF^FQ7P?P&!rIBkeo%5W7+$$50&c*V|!ivf2F-m^L_E%8D54RFkI4lA{Aix3uto6Z6Z~x?^hdFu_d}S#5UKxDo7`uCJ#EsEOC%p)gHs2!}W7YlVLDgzcL;uI<Vqq`|n>`nU78zR~m(DFrlmBCOF*zXiyFyMGtWCp5$ZLjvB_7QOmF$%m_x}@PWuB}A!}i;s36YL$$c@#eD<FUMF!ulx2VtlLK~&1hr69(FuaAYpL-?(cty~VkRn;JZx&ZsKk0(P{B{^N(HL$OwR#fPEEzi)+Un+ncWpO>uq6kE5Xsu=?YWfEU@cPZFhOpQy!v<mfr2b{jRqE!#fPNLOZWL(F#&tY)bmylbjLY!ev9=!6fs88f9O-W&6ouL|g2!L`yU*AQlu;X>h_6auw=byZD&x#2H_jx+RBE|M0HM9yF^NF3^1ft?1f*`F+l=;*NT1b<5{qDwZDuVoa~}*~#+yQVHwb%V+kuhId-ZU;OAJKHlBpQPyrkTcGzb2dS64o;zh71JENqIHk`CoHsdzhOWMzARU=&-^Sh0hYjD})kZWZA!FLA3o{>j+vYF|=a0s&w@erwc&`zesL0A53FR<ah^BmWg}k?g+IL;nK0c9plB&VWTko`t3U*eg|kF1|6{F@Ab2=ETD)1eD3OAy|Sw%2$j)1XB1N!krBIIM;7%P=!|{?ehx=RfD2_g7lW47V9CDCHfWuMM2o)_(KM%BN%+5#}c!@JZ8yl8R^gfSfv~JBA(EbQHHZQrU+hN`A9GC8c0v>CDQu&&uHl(OdX=UDAH=>%kj?$G)&^YSO|SgAa9@lg2n1LIz+>O9*Qp92*nIK&aw7*NfD9gRm#1h-P6Bem$rNsjkm`rsm;ABvFW-lWg9ZQlk=%xG~?hM*7JAE3BMm9H{R^;nz9|vj|;bHG95%;Xg=ui&UEj;=*v&)+8wl9{$Q{YV)d?Z9He;O!_0I3j4vbyYethsiLgK75=@I~4M&d~%~Qdm0M^Y5aG^jp9%D^kJGXn_#L;MOE|)}Ca|n>%b%D);mJ^8oYk@sDGRmkZgLFeJ?H6M2QajwcU>t*~l$%ai6X<sfg8Cx|Fhh$12~NiTK&5=Tm{4v0xxxIc_GfA^(I9_sqTqr<IJxi;2QFJ`9+Kx=4|)m<5Ejv3wS<f+>PA+#qsIpJ6N=~vtsc)91x>{&rLU|AA1b}uY?=GGLa4Z-_J3QM2Ob%&6U;C6$6+mu9bokA8Uk0rm#0rs?<Ob0R`$05^O<>+johM(^W>VV^ahKz461_|4-q`#Z^!bJynNCnM8qA-1Z<EkM9oHFb48yy0Zx)bnMM$6^(PRWxT_)msow2DDZ1l$v<aap5kv17Y($QQqAJKjaB$j^pHm^K=@xo%(4szQY{)V!wV-Zm948X&6-1Q~quio9ye~uY;N%#eOTkcejH+6h_a1t8u`^Cjqo$lOF&>wtoM=GjN*f^iq$ukfCN<Kzaw8&o6w0F+EZRPV65%LlGPF;nlx;5!AJ5V^+<o0WCuqB!Ox2dF-|_gubL#TqaeJKdq2Pp|3ld<xoT>onsX~fS2e^z*EK=(HcS|mUp`^6?C?HV_l?<ZDR|(5HgN72LC|fck0<G{9796N3A=rBB=?`uwkrx&9pN_|2GN^iX6&2<0z|CMHpi!v=ne<TWT~mW&&6iF6Mvxygj&bOkllgWtTAuuTb}6RAK6rP$Vaz2lGJNzSJQyaH9~WgRheSAV6sR^nLeWwWCn9zyFNZ>dG-GqX{sHl?m64(jri;Z1vU)LWdq7ES2R)+(8~S{WuSBb7e75_X$!EYof!*nTT_=x3``gYO!1P2UhPVk{DnhZQK`~Eee5Sb+gl>8a*327K^GGEkh~Q+RPPT$`2a0$qWgQ+Z?2q~SzYMl_G1vP7qDP-hiISEQRFKipIs-q$0G+*6J}<fpz;V>x)&rb|p=fW(*Za+}^v>enA$<N>Vuq+C?XI<v;7}C(FYwp?=J~8s$x00xJ0Rej)XJEMlIBF}!;5E02&9O{-5?UUBtS0=4)|JWun7ps3Sg@%iYi}<z=@|dRb>XV!?S(Ty`}%F+ze=O0B(s)WjYe8+|}}V^GcW~>P}ZJy#B}VEXYVjh5qtom2`VH>drh%ueXOVdeCVAMEMB4+==bznuv0$fz4LxOzqS$MIbA!UrR+U2=;Zc(7OZH@yg)%7#oPiPYuiNX@`WN{$9L*X95@G`y~Wmlh+Qs);NY)X0eQt%YHv{fsY`|e=@Mm7JE#M1I8^4o4vja&e^T*6hllOvLsKZC4_TmYD4S+A~ZlPjCvv>iONU2OMuF`pNhaW+V^f&l)bJrg3Qw-5aL&gc|&MMi^*mcX;<w)&u>H%R1uC|@43t!=nl`#j}0uSlWY8a`_@^S6TFR}>3Fn$FqLlBRy`0tZf77+qfe#y@tvggEwyGor*|2CA_@2R4`@f-l3zya@CPtb(*CWsIA9#*#S{(@Sy2?B+xcR-wT=JiKVF7w!J{z!+G8hhLnS&JGwYuWBw0#8Yrr!WJ`j*+*_53DI#;}YS-{B*YFa?D`P)$>fX^jtHvpg&-vEY}5`F0s@E1sqWbO|lodKu>azru9sb7QxI^}s;Iv=zXqlpDz9Q@2WkrKRI6OAeTIV2RRWF;vU3K2G{CBUp?M_+SJu4x=Hi?-=?^-;;gG+`xGE8;*Jhfn9Dbp5a|I$igu+odK2%tw|#P~?e7Tbt7K@h(8g-h&6eu*?+OndAAO&zH4==#iNW$#P!i*gUy0u_?x@al&GfcJDD*oNo+spD^JkR+9aj2KZt>U*Qff2=`gQ=;P#1b2D!uN((?IZ6YB0<e!xi|N0bLJ&0q9obgCfkofzStOr)?l1x_hK_+(&m4gc$&~K4!DN8AJ1DYM5iI!MoSN{5Aj6wyCBa0$?_~_=k-jFf06NHm>mY3Ld%vk)cW5N4yAU9KZ%LC3aj%kU9)H1^3=dbZde;&fS5GaWxy>l03PF<E#TRABhXXe8Jg}Q~ic_q6c91EvAAe^jY{d$t03GTgbYXa)RWUIj`mMv=b@IIG;;DxzBSm+A-Li}YzpWN8&zo0G}QqRF#wDG<9sd&%-$KrBLqhuyevrU`%Jw&Z>N}+5d-ih?X1At9{*Nm^o$_^-vNJO^^&1QMwOfLTp;eN(0Vbv#ObVokO%AG*M4i^8-_%)aVIrN>1_qca%CeQsFU8E<Y>92?J=@O~4{408fFiGbO&}%rvyAj(19}e9<kI*BO_1YP!wrF>w9L$?$D}OPH_w}~AW)koVY1Y+#vh9OL8AT2>O(H0WqUgnkn~q7Mk+Oa^wU?gIs8hu`Sot*^d$tCQkdv=CzGIV;2Pzp6RjtK2X(E(*%;fj!p>vo9=-xSbCx-?Y?|ehHtlR>u_IKLjanh^=msdCN6v?S9it7c=H4}iSB!K_U&bsk%6~iH{)0{|-cPB&R5cWqr@sp|T6vkoxp=`*RQ)2Rk$K^*EJgRvN>2Fz9(GB0u1t;BU_K#^(LU4Tk>!LXN<~TT)(az*Va_J~&w6oH+xbPCPCr$XPAp4c-`0blQ*lH-v{y_p+p9gQ3C~3l+o`MpBOzqs0Oz(P<4^(s+Mo*cY!cP9eckiikL5Z3n4NJm*bh)x=hB2E{6KSF^>0{cmPe@{J@oEOj+=_*lXuaB5pTL0QG#jS1TYyiyM^iJDrxuj%YuHcQR<oB7*BrCv-xMj35ev4ljHM9A>Vnne2q1fwEO8UQjo9?@2l0O@T8uPK^>ga^u)ALihm&kRb}MZ3QPyt2AMo(ss?(4?_3Se?v;pb1x?4C;mPmGV)|@Dhs1;o9;YG_Wy%0X0W1jSW<J1LX)R28?5*1nF6L#k0f5%pT;4z#auRGupVWt6aiF%uhS_Q*Qmf4C8*k+W9#J+Mf>^^Fb`Ru~*{Z9kgkYu@ZjulLpYt{z~ZCXwqi`t=%?!YHg6W#wnuze~7m8mFV<7w|Nxrob^B0_ETuY8JBTIm%iSWZ<7A-;*|ZL;R7MK0f0FZc-$Y+^)-emLVx3t+&XjrjDH6}+>;F+7p(fDsS5fQyY(Eub&ua+mcQcq|AVvlw^@gRL1^nWn|p{J6pDauXUS5txVwhBgOlwNp;)`L$ZBa}8ce`T&c|RAP*5ISY8ypY~J2-ozM8V^_I|zkqJxG+A8}{(KQ)glLg)_XW_#?v6%#Xfz(E%H%hYc381YRs;%$<a)<!3!BAi0oj$pzn%+CjAN_ualezKRXD~W)>p=X9XxXbACJKa<8it$#hY#UdH@oy<mHNM%Jw##Jw|3V+~kR*AcZquD5!!$>9rmi*2uRRn493Tj+X%a@3Sk#49*)~6j%-5AgUSu<n#ZjqZ^Xqusbig57<PHLX3>d@WnqW!C)@09WdlznFCP(##I5pp+tD*oXcn+(R@k;({+Lfj{kszxN(*KE%Onq0_f@=u9Jt1MdML=keLYVeSqW0gCV~EG|-K1iXQzu0Zg$^%j@^TFxhRCxs@hoX5<PjaaMqgAyoa-ZPfkjp3<&umZM+Qp~r$~2W|92by&}AngFCeG{0fPX>lq;&8=nGNV0}^5gzsZsupPDgQSK<T24wBug-NupK)l$Vlg%i_t_Y}`GsnB_|AlLD-=KwNMM8Hr?d8nVH4B#o5yg2a{m<ZddIi#mf}j)6|hTn0@T+?b=J63U-{SukGBQv(r|lN@_yy{T|oKI7f3#)FtN^Y)Vo_~^jY*p&9W#tv7EwxbigEzD+^)4<!md%QAWQoCy_$kuA1PJSYO-TyZDLr<)o_LEhdy7^l~(bK-l7QsO74VtHHt>?8Kp1iOZgl;7PHWM|G<5sf+w9tB`JlrOSSHV&nn=`VBPU*TG$qiT|m11D)1dHZHM2yaks_Gfsa8DC1)C_%Ci&l6=DD#h)sFXESYjC?hQQcOO{Q91f0v(P;`?=<YNM4!xLfuJ6qYDY3#DehH>4V9Lock}ixY0>o`*|HMaKUdYzzLC3SzC0wnb>JlDiH~+Xkua`&qbeBm?saGSIVJ-nJJjw06tDb&ut&fbt;ox5e)W!_~O_7{I1i?0k{>hJY#$!{(QWUx>!v?U5nIZNu+uT^SrI8Kv;IAGBsrtkxcD7XmG@B&(2$zVr>417-``SK~itNwN<ls3nkZ|Xj@<8<)Sw5GlQh|d=9C5xH&t*jQ63v@v<{eQg9bT~OI&{9od?HT3?j9}ANE7MqEhgR}+LM1RW-sxeX97R$pasSG9|z1hm2F?%beB~bM)|ndQGqY80>AL0M~0_2sD;R@07Tf00aK@KHbp8a#H78B`1onr6h0e5%kc2p6wh|)6iO8)5%~3`5VULd)6wu*U^|3CtPd>=w7%ga9TK$qArCEe(#EV7Y1vYasYVRFQ@`0ltr=AapW0k_>WLz(4bO|lhrx~4AlU0y+Ol<on0AU>wzy&VHV=OgzpTDq$ihY#Vk#mC#MLAH8HNjQ*f~b)r!<ktVd4&A!yP}oTV~bnfJ|w)-;CdPtA@MceVlW-@9YT#d@x0JEX(uSDvAs?YO!otDjY2hrI_<PKZpDLDP65JS`833*{h9UCL#2;Bk{jhhMh^<fib>@dae>N+8(2s%`6^5MXa&Y#+8lAHvXr8ipg?{NZG>6KuBVioxOe`(8H0MDN;zns+980kJfy<FOID`O0l}fJx2ME$>OuJtN%q;e9sZA%!f?2E8k_Qm2J!C5F!AxR&kaZ5%)-kB~k%cO$x^FnuO9c>ORVcVSw~x_p@U@<U;qdQM5)AUCbt@iu2>NRG$7WwCYt7J0S&aQNgx$wr4{G%qJJ^TdCU3wqkiz5RQwW9hP3UP@T=wD(by7y~{=tu<_qW7doYFSAB}R1e+$!7c!{M3t#J&1WzT9sopd+ByiKR<vkS|8NCEJfeI9a*rp=UqG|F_K!NH+U#snx%NQv$AC_tBi&<S}VAkSLwYCa0g9yf2>yJUia%_7d?QPsktSw&uN5neXVs-b1Fp?Y^LzE`UuZVMBAiH(ov~Zm(&~_lkpZ49(V7??M!C!jmK=EExIw7f2{b+TvFK7EFn%qft+mp`BcV{6G6n$<ApF7UoV`}>=Am$J;ubg*y-nC3a>3qA>L#|kP_9+?<9QoGh&Y?tKS96Nbbk?wx$hb_3nKE?EU{;^6Df8_-0ZEeR@%>9|Ro%iCxaeB>-XK=aZMZQ!gx>Z~1baeoG<!89LLdgVy;_LnyRpu=R@8CklfxTXtZcEar*t@DEq&SbA<-rCRWkX+>BM--)U-z%irpM3>KBuv1<XFAD)2;Lol(#IwfuiXKmrwZo0O^x&;LbKpVpG1(p}VRrU2_Rz4Z^%w6THs+=qRmlJ}FtCT81ywDD?cqf}fcs=nfvxap!ZCqW?`gQ0I?@;{FIP(gX3z@P*Z%k4m05i6KC!I0`Q@S7!+KU^>cbiY$hJ|%!BB_w0yf8W2_O|~fRZo2sB!|dH|`w5<*Hk5hD`8P!I9Ql6tPxDeQd_RU2KaH^;Yv<Lf8nuT?jR*)>`I~QwKv-vdmew_dBEXKSynW~xog(5oD-!&R#K#`*gKQsW6dLb%`yX5oeX=qV5IDaCb+tX=thWARW@wRO&G$>L2Cu^j*$r)qm3JacZD$|Xl%j6CWsb3<pLsVYt(gC$clcOK-{U=G>GAZ+vz=IofG3C!phu6P;ElRX|2^FnteI;&%;9fG4H~!AA9nf^gPM4vW+GgCYNrO*Fx~nCgS1s3#i5uXSYLgylNa1_3teL95ZO-Ej@NOu1;q_pDRf*uD_ne2Su2HNh7fK*t{2^;^$A*dyoMup7wGyNV1JA#?spJEzTu-I+mDi=EBEZZm*9X{#KwkGqu2efIkmJwIQaPwi*^>~Pd?3+`_4;QhMt|!@+b@nDr!zlsv_=ycTuy<WJHoJNNt-Mon?MkMqYSql!41q^#j!;-$dgqbo=15#`W1v7^i_CA*yWm?DFlF1+8wyk835oR&Dj7uRAyc_2$OS)gf+DELMt1YFz9Ep^?lnK++E>#u3vNKXLSes*_~s_+1O$dNwQ;YZ5F{+t+>qAUzO!uA)iM6yiTc>e+Ed0X9xji|~iMjJX?70R!)73*bYS+uZ=X@kneNl*V%ts#hlnbQd6b0aRv?m??if^266@{3w$$B|**RS_YeY{2}-2VQPRRXw%q5xZC@nOym3I7qnZZdiO^!cl14I>;Mfh5)-|U8v=2M2F}rxFj7HSxqlf$?sYZ{7=>lx*NR|s*AWs6ZHc+hqs6Wzg&VdFyGI#)=?+l{a)gk_v{`~(%c7szx1ge=^DQ*_E=IPp_3yD{R^J?*;*1rz(?CJz9Z;~Z#$>R#b|Bhf*X0K{A=mTM^)T5FBw@c8rb*Ohr}%PfY%L5k3b+4?ih)T*w>ky{Oasag?Jq$vNgH**z`(#j9V>q3OA&g4-?z`*HKIU9-#)ht93929m?JdjrFnfABfd7HF2ALeGRc%=rA&J-&cYxJl&gXR%mVHL0t2lYTT79uszlN4&hD?FKk1vL;M+{xVLVw*ekwul_YAcnNq*k`-sFFG@HI1*6g#O$xO5MlL+1<%7RUve%T)q%Y970zK6XC^Mc`6z|NSv@ba7H5lHypg5xQ&r6!^VM=sx~G7+qUmrl9-on^;Od*DgAoz%byZ9Jm%1G_bIs!2=Nn3m!0jMvpn&1ivl7R71u#mH$Bn3<uu4TvJ^csw-`Ta_-El?)rVhZU;V6FET$0Lg*6ylM3YfpHMgxReoub5z1EKH5MOy$?wvkv+F|$V{@?bSf!WEy!Qh6za#TUcj@mWM~?lG9bfdw-BiPdZz03C{OrpLox8r<&;ELx4GdV8WkuJ%d{n35^3V99SqLk#f@xsEC5<wg@lbirVdD-P2EhSoYIf18YBAAOHATTD`AHc+KG_(uluxldAO5CF#pBIeEE2zNktC(;mo#%hu-#J)KSF<o#3Xac=LqAwvun1{F;v{nxvPaxI#&i5+rf6THAHA@K;X~->9cn`dyrv#Eg$l=sZicA48Zs>ihVq3KGK)xobbJ|3$0MRx7o{({>Uz-vuHeyURE_LOiQW9C7R8$rlp{<yHn%Y+dJ1N`?YM29iMCWPqE|fcka+JFaW@S?zu`vF*|i{k!=5WEoFPrpp?BRm4?045?OlEi=>v98clFDxv5j|oAi%S_ZGqW9K|>1*9)D}e(YLLnw`Av*3wr@yY6u%Qpfu$X(}Xaqk$SmBXtB}%@Ftx4MsvFG1Z_aBW`=2LmDO%Ny*NsxA5&lhy6Q%m0*yNkdT1r?bWEn4+sL<?1JG>2#n_<lpJ5Wg9IpO&<A2tNg@pvo`Q&SLRC=$BM(y1P;HyS8SAc!XGj>iT^9u70fvqLsOKp7*dt`hQT*KB-@_RFsp#;XdPuqcXX&1|WcmC#x|S5AsP=xcUk8@O#n(o5LUw!db~MYzTFi7odU-s1Wvt2CtXd9>JvJFfhDlh4^Ro8JWVWFb+sQBlbM^$05Xmfrr9&^xwHk*{Pw$%M!@D1*FnxC70DY>R2ppE%PX=l>BxsPY0d?(zSx&ZkRF{VfY?6m{pgSN~C*pPES)o1GplggD1CjxUoPZTPyG1Rm!H?>4P0)gYp=dCascD)h0IJdBxeUfNfQ3^%qet(rzSfwF&!s7v@Ud?ZLvPQiB%P2pYfcVJw1;)pui43&pxz#kN--~o>q&<LC;}K!0u~tHO0W)4KmhUFs^rPQCV)UR!UL_toz9}uxhNV;h1(TnYSk)-2%=CTB34!PEyPusP-`vC(jcpl$x>AF;j;kEY{V+iycR7eaA-gPhJ~$m0CV%0;=zIhzra9M%<pXhAuENcDw{~6?(qumsB|nQiUk(1;1FdN+<I2fcFWLR&hiIhuEW&!b=U2EV=$l*e9uL0%6aSSeXrwtM->#52*QEV9@(Q5bru<SK@|i~1m5vfbf(8Ev_bH;KDbuRIe<9{(AIHU<={Z)zxXYsQvEI}X5;NG{~x}$lwA3b;(hKbIXdWEzk4u3cQ3o8d`|hJWIM%<iVa;l^`d*wL5}P%pM>xsH=7Kh-g960&e`?jdwluq?!nD>Ki5<P4F(11UWN{zyOWOcenymS-Sy-4oNqrFHC~Zk9$a4ZXUNWxd*8RC+Brt=1`w#{(w*B$b}II3*SI0o>>R}`p`;-7UjDZO_WpRgdoVT%!ssZtA5MRC&QZ=ED1gCu&!c2!$&Z3kfdj}kSZn#q*zFT(5^wJxW9x&Lb~<`p5RFkhI#Q=yI@+zPc4@p8rOUiX;QP09uW{isbjy1;BpVxOBc*20$2oq!3*$m+*&Rms?o`=+cc<!b79CDgj;?W_M_7eqA#hNA%SHHGN>xNKjfmde<Ah1Q7l^i_J9OSQB4Rg^1k>IuJE;-_JzbB>am@;5tJoDp<!fv!Dp~ug?n4%GbxL^=9nK+q@Uuvopm*s1;-@~MruaRpGVD2&$tGXxehb~<q?O*>M{dSZWftw<DCXExElv77a_IHTZaKbQ=^Wfsvr0n99_-)jlE8@_^{-SjbTD<Xf5{<ciaB-56m;2E8J0xK-u!?rCXr!RMgsE|_OjlVJ$bYeE_0X4-OAgvJesVIy!9xvgwsMF&oW0zqA^iSxHKoOeMqjcc|rDbx|rWi+~uamUT<C#6SJ~dW(5fnB6dw9QG-~bOap6Z(98DD$-0-<P0iP8AnkZKwgWyq7R$Fr6S4JhB#hkz|5OY5FmrrNrg|<z3X{W;Oio4A-d}8IhVL^w5XCM`B>{v)Si*1+J=i9vBAHX!x=y7Irdk~p9vjMLH@Z>fWnYhnZP+JnU(G@&%(K_jnI6k_{1>)JBWYAqO{%F<1c#4#nW(H*Af8N76XF1y%Ve_fSUz)=BRg}%$0mi`w0ZZ<IlkcyGOZl!n0q)ZwrQBD5pf!ZVI+KW#~hQsizH@Ajml(A)TA?z?!S5&Q!&{J;`!mrvSw9Pma@NSAytq$_0=HA`|f3aKG$qG*`e&5X$0BauuT<F8iulz&CY3>77@D`gf=h4wNvEThf2e&Y&5N|vsGPfSTq8Otn|qnCd^BFJiVE?(;}Tn12ip58yQPOd!}bj?(C%SKp#BV)k*pTCb`%od1z)iEI2sOh_Q%mCo)OqLM1{32oM}NG=kurWl`+Jzk?PKI4pFUw#33NSCfMVB3v9G@UDYx;IkhJ-W%qbY*=R!Sr$uPIYrUqx;zoJWHOQW)1n&jKp@^>o=7JmG0(D&lVJO>71}XvC=<)tiIvGf5lF=Gp!146B$J6}!kGKS*E+i<y40lFRMFI5Aet1?CuyoCCJz%6TbXc7EM+4LNTbXtCoy7Iv6Rp1#-S5zVly){!JBD%JZj0lu7}>R3nMY%nmhHxfC1Au7$Bgq&G5m10fQ8%zysuKiJwo*kFuE#!&LK;={UOCC6Zp8_%*)?VFEEIQ@fDG?6)ah6r5%)EbFTF(rrW#NV`eS9kRQj%+4Ewk&;N_H1;A=P4bW;H#VpCWP409ePa^V&}d)8G_D5GZjy*CWWBMgG3?bCuJ>&|_v+LdplzE6RRqi6F#TL(Pql8BG8h!5*3iHg#$h@GI1zIZMo7JP+5YYe9RxlRm_UQ(ClZOY$h8~@i)D8!C_K}F#%Xn5+UiqTqFEu@OlDdj2*jFHfi%^ivujZYFc_?J40ecBz{5v9=l2b*<lVV&6)0E+Q0L=6<abQv-Ppv}RNksp*F&!2;tNPI{GkB3MQKJ26fow?#{&?c3Ev#4i~1>-uhso6NDmQM0tW#cKmZ63z(SY7h^FIkzPV;|W*ojpBB{#nD#@Q&amYZKcSa@Z#=h~MTlnsn{Y}+(;|O|ih&Y4X<S!cZd6$i%8jS7F|L)(c*pIv)kMh-S9Z488x9Ro!q_RIgsuqFo=zMg}g=B5a(P7!QaHDtqT+`_y=y7)iEz!miIPAH*9RWgyp&2b(EE*|C4sS6x5QUNoP|r7?FVG~Hr~&U-<g@%D#6n4s5F6T%i9e9YPLp4AO~F>#{X>f>i+WhFSx{eV=%7%J>>~N_>O~fd#hUJ!X0eqD6$g!^Uu!1O5QhY$m)+#pGIm7oBK1^28;L~T=YuJ8oDoju6S1geqp82p$1^KdJr$NYt?h@!Vu4T=EMg$BhgJ<1c`VR{^AyUX^WthI?A+8uo`zX`)UBiNcsLAFw%6=Tn5MhKGC}f8kUI0d!eW=DKj1?>lQ}w<sS8Q|(X=3<B&lxFgd!rKh&dxvHuM{ck*Fs^G4n?vWfdIgk;p<Lb2_NTM3JLGIQ%5Ks~nlSZ9OM_?;KI|c<P}MYqp@CqrqUaPlt?sKUTJVO_J2FsIuAUuA`Rf3BCljZ1U)B6)l*lRdzn15}^|lQMHD_O!(01!KA^c1b13K69547KmZ^hkck5lc{mydArR;BKE#0sRLxDriR7e+JOxA;2vGnTXg~phfq}sQ0|1GhUm3&tjbFpRGTr_j4uKZujtZqd!53MT32=Z(C*#4-h5AMhH4QB(QZ`|=xN2#jR#~c`&%Uspi7<S$ihA|=G_#nu{>N#x9f>Zw81fpQhA-BWCs%$OZPuo=P_xREn7pxuUmYbnZl(uJ>?Bb9<}nY=0AqO54TiIDuhK&^*Mm#B$7k||%@yQaHZxMN|BG%Gr;a<+c(9dSK#6OfR|fAV9<ISyghzyZh-;Okwp)Ussr2~Ws00|PrYPa8P!)-9A4TYSPg`RXAK7HK%cc&~`_(5X!(yQS4uJaV)2V%ZMj)4ON+k02rH=LV#Yo=(|Cg+nE46Hj$@{(xbHt$$Ta&%R<;j8m9vr86M_diar;l~aKN{CJqQ45j-Bu-c<nbMC{uY%?*T;4I4A{jtYfM6m3cF{VjdDRu#{_&;w$&swH$p17F-60oqJHbpgnk2@+3m(Y!YTm-LPSocsu7rxc$^kSmJAF9P<XBHp7Y6aywNAk7;c?Yg-@AL@4~Dp3A|jrBt8lpwQUIlA1$~i3OQ>v*J&x?pQ20T1sK35Q&8M5aW(*Lu#tlpJj09h`990Jn8`HrmTlr7@0e}VTGs(q<uJnINREr9vt=#^bru^=ZoZ~!8}AgzVymN@nDglu^N`kP`mnjHQDaoQwZik`>Q;at8Y#rtv3a5KTAo6jeN~yP0AY19yOg8aIakiz>7%ujmr4-NJYHmnbU|Z1&3-*(E<GxP@lmC#c~+KAgTOgo_S=>c^->O?;a`*QZt42S0bT*1afE6j)vjZO3bbfuS20Y)wIK{iWIr>sapx=x{yat3GR*4tEn0}Y5mEJs0UH826Us<&QVTS%`1?@;N^Cbq_uFA8y()KTjP$!!T0R0+9rN^^EffqOq8Vx4rk#?PtR?@qRDUpq4@Eg+lS9;8pIx~x1Z1z5O*r#TJ=+P0>+vGL%fLay&Fh|8)X0y64e7aWTY@cq#N!~zQj9#K!>1Z5pgbz^oD=60lZB{Ck218qd8ZH?VfSMP(4|HjPtYG|k~{w`<>*XI#(HRsQ;Z~t)^l@ltV5ZZ6ydpEkkZc6ma(A(-k!=r06N5Z{iI<+q)4k%K@jdLyg8e4eK#)I#&oZ~{bJS~Gcn#^ILry^c+*&SjEB}?Q$Uh3(5MkwaA+6hamj^svs@@nc$RMcv+dZ#W0vkebC%9pfSvSZi3Q_qc75@xd12?x8DNgcLn`ful1VUaRAO3K+G7@|0-Z@H(cqCs?I3_iP+ilf7p=?bX0_zfjiYZe)Er#!^j>Fl=(Ii&8*8bNzmPbsc+*>#AfK9wWNf+n4DK9$>SC}Y(*pjf6bT@Hp9S{rYoqZ3Zz8RaY4@pA@wJti(ORckq3*>8dHU44I--^4N+}4*z+4HWMM%zL#5Jls9fh!8J9Uvs<mZOib>~7*3`|kuI)M|_gx%ts9K#fUUz~OYx_ZPvlHTU5ZeydHfA}z6KqcsIOLlrEO@4k(R?|o?%I<f$-<)g`&%&<!wps-;q^xmNmUM6ta%sl+ppB3^!?Z;RHmGO<1jR~r0#SVMp@G_AkE+p-v_a*&;WQ6VI){+uIoBVDfdA>z%?c@1bi*bQ0<rB8vkw2rHuyX0{tKwbeGDy<i8!ax?u}AEkqinLB(hhFaVV$=97;QY9Zd$xH(!9oyGlli0Iwn?j<6CRU9c+|iQkZ;mX^b<6xTL!kh_Jbd}W>@^Q4MzUa{=Y!uH!AuG;iG#*5en7g=5T%(1y`@#Hc#x0PTnE?pe_*p&*ST~=l09dE91in26<qTJ5Z$tfbzBvR`_s|_?O&R$G#D+0<<zbqIwzrJQK9N2E@`P~_J!G9#t3A2#7eLWc<RxP`qJPLH*m;{}N0S-;WRWhCKT0E-d<?oy*JVmiG)ns5Az#Zw!kFF_u!h1CHFA*URXHXYKr`}5wcoXdkX<#w{<m>Dowe34qs9E9hPTo-NeFo?uEbmp~kJtFi#pF`BXoV$+im-dIwzN4R?`vf?C)GDoqIAX>tjyQXc^GbvU6~V}e&u7}CNqUb5B!H9Og%tDnF059l{rbxx34Gjkw;#wsfI)<M?gbbB@$oUqoZNDAKaQ^p<r`8_+ehr%RlCzVFdgY3>q#=8G4>&!Obgnsk`DM-oohD9Fw<!e>9y4hW~dZOb6SeoW8)4)}63t`iwl8bvb}6TZC3X4(`1hrp&;Mr_iHo(5G1oM;+=+${s$DUQs6(5y^2p70L4nfW#~r(Dwbd%zTe@mPu1L`mE;CBZJn<4mm<vE;iifpmfd;HQo4XHa(>+?56%_(4WAQ(6tp-fQiW!%?_=jZA9YWZbaxGXKn;Mm9k(Sp+M@nKS4K9k6Uzd2nj?hvW`Lu#}>C}r7)nfaDs5zVx%9yNR`Z>wUNyWuW>P4Thue_4)0JGaxD{TAK>=aLmuM8wn2?fzT$oS@g}Y7i?)~U0egT3fo8kVcX><w8o_YA7@g?GQ2-c`&N4#u8?;$GOpQ;nOYJ?g$S;3Uw)y>18ykpv-M+j*q90HhBDAJt5cIYLOMcK;o4U4Ty98yj4Rz|v464Bg_1*<bna1GD<DOvo44nDlik|BOvp0Xn<RUA!-0(Zn@)gaoRgenaO9wnwp&6KmX~@pjae-(#fi^3W$YO%m(+buw2Qyl?sel9~fIB?Y`Nfz=8}X_?q70b+EA)yXLZ22WVm39|i7y&7@L)}ef|4n;v*~zRa6$yrpsI)mabEnLDt?_ptiId?%!_ung53%7WH##6lodI1c3K%qlW(O8vQ++RFx3Ef6Y+!(Od^%V?$Avpb%cCK(ZVToS+_1bHuJiLv^QU@0q~5nb;8vx%0o+2r80gv_%2Z3UKo#;lItdP$e`>FT&wr8ugc@Ibg#2U`XNTDEl!8eLX1ea^oZL9wVewF+f^Po*F|9G$J4|88QtrUy0BH|x_uhQt?qClu7mlXp5Ekr%zjf#q;~f41-9P<z@B{h5u1vvQls0J{?pkLyUuH=p1?dw_2X*M?x^Ry$91k9Dh9V5ZIi;Q*<B<!=+Q*em5_`{vi;u5elMN@Q}aN0y1akmZ1yw#UsU~DlYa-99+L)SZo-gAvBam--yS7BCOF%<iI#^YKI9R=fS*L`Yrv@LL2U;4h?f7S>xugZAyNN9Xc42^M~%+oJ&~SEg(&?UHL1>IN)E6kt=-JrI0f1HmF+?0&b>pf{YTXFxIJEsD|i*tEq-@*D*?SLX+4gaI$@)B;a5#ThJ;%rQ)1Q2h{RP9HKhjl7jqig$o0OcQ_WN%GC%9VzSG8O@7&c>(n93#6*x4hQ4WpveURmV0~N=vZ;JVz2~{lwD0A~WguQ{-aHVFrNq{E%8c9K^8gki0(X=bz?jk7>F$mlx`~Po*4ue}nz->a%7jHa_d@%}hj1<vva6XXlj;ea2Q1FQIyN*1zm6Cs9XTF!nYUQ#omn5`r<6yY|ZOk(3?EV4+oWc23b_G-8hym}(EgC9;e0;noT~L-X%d`B*S_3^BZAjv{+Q8?v6o8IjQqz+4Ya0%qs6*aOybJ!rU(D#(<5$zn-6<=MQ=J^Ug$n0bZI1hcZX7QHwQZXUV9_Igv&huf!Ml#vf$5wfKrn#do_Dn&0t4=}4Rf#HsAQF7e2fDhb!!#%zydvE4J-avTsYPS5UMQ#3D!Wy;q5eHEdN{l<84LZ`9@)9<)5uKa+r6tO(r{$c_D%~&Jo=ROS`$mp6;)BlMj7W$}8en)Y010x4468&~q<I+lb)}MbLEtZD^^JLtdXu$f49<16!8}PB_4#5bA#bzqE9?aUS+$8IetSiXuM4=gV52XW*$_J7&z2;^Y!PdxGySf+gL_^N1cue)dI4h;}?K_Ll-?WG<DHO#`qw@hwkKL*lT@`o;^bQ-?E2U0d9`=%!lwraovQNW{IFa_hov9Ly_td{E@W;Z?EI%8n$ZdBry%!6?*{Cu;5}A$#t09Fz`1{Nd)COE~;^erzv>Fj5dydcm~b6{|5N6$i%|YJ+sBnqpCoUv|u0F<BH5P(Y)w4T7ar<+w4Ij4~gER;G8DQHEPz|3LT`b1jB=rJ=6P@Gt!I4oT?qkumkD(6UW`719cU%F|{lCRDhu-rmlSN!u{dEOlh6TXef!aNu@h>F!=VvK^Wbv^jD&pRp@Uy?xeve1xSG>jRT7Q*uX~`vrPN%Z{*uW7D`6PZ3qY!@IB>l07Q<=}sj%+swnVX=fylzb~HugCICEGJxL&=FGWkGIV6|iUExWO*=bzJ^vqvHOa!p1<_=sg&#nMT&!tQXPEBjwqlta<OCmtXXEfr`j}O!3_)+Frhp&dE~`pFsEtxJ;oIhRdy|s`0z|s%p<Py?t=NYEhE4&YTL(XZYJ}bkgFz4|xZV)%672l-rr|*Bb(EcEv7|t`lLMxsY?ftHyz^bWQ%mzS-1u3iE-CN|Q-F?8x9MTG(`rHdBXnP`9HBg3oK=;*X+gtWU99r1#4?KEV&?5AH@i}{J4^Jsa*Z<XQd88Ht@$TbFY?55+v(Z1F64}lI0A)w&0YIQRv{3!!9C(If$WJ6e_X$v#YPOz@6TO2z00d>nUDmepbTnOUA+!qD^OCHkGwjOlCK(}t$qRhJY4BGmLB)?T`NZhQTna{YC@2O0~D>C>y)W&`C$R_i=N5Wk|3GkZxoD0Rc}9n4kANv=NB-LXfAeyR9iZXMB;{Bb7F-_*Vh>jKV%N5S2_}Y>Nq*VR&M1Q_>j=FAc3U;QbrLBjp`lLqZskvMR{!B3JAdo&E%P0Kt;Obh1akaI#!?vYnJO7m=M4L*7JLQ;e48|GGUwYh?Vs-3SUkl-wPLMQl|-0VMG?16OI>lZ`16Epqq?Sb-Y7yHyMi^-bT-Vqf&)Zi_imvn(0{2vRCu~(l8De!|);03l8GJ;>dZT0E_S|SE=(aK!7bm<fQaga>rqsTFh)12?fU2<WB`l<v%O$LJ~0z{J805;YDS0KVx=0Z_Y_d2gALS!2#lLfr-|RB#Vx6%71N^EQHUq{S*Df!jjZUYTp0{@@Y3Xysv!p*S5}f=QS1e0s&-8ZBDh?Z|7|5__s)|D^jU=<?IEBw0-4@_?(inVW{DSMNZt*<l;Q$8-qvd{s#kX-u6#o9JnDkX6CWLQc7kqMW`m0n><1DA3cdq<3*v5U&!X-B~RrP|E()$3)1xMo+acb&EUX%#i+aub4)XAxAF@_(8f!E2T#SAO_p`<0AbGkO&{nhRsIs@OZ6qX6$b<NO&${Uv2-LXivdb$8!XRlTja`S5<2+zLBzw2Nfq$S37hLNbab7k+$~G&moDHw+Dp2J6rA-OJnT~-KZ}S}1ag(slX=>2LMr24l$=_raRW~po@(4UleFbfnVCPHJ^0pE({cc)$3i{kVhF>3bnenoQtMZMto)sm*K;D)j>*UFF$60;_EY3SnD9AR&U&*6Ngiu4ID0U!2GK<{<H_BwwK)k}8*gTTeJpEAEFj;vi2Z7=*t#`8x8for-^H5;<sK18ZnPzG!;xlo0rkj61aNQdOH_PR%_^r}0S8J9xvzrdCfH$aw{HIS(u&qBRX)mAM)5q|4n~lsM@<+@GX&m-D0F%<87EeCyv-4~MuSjUBY$RwmhFolG{b@D^+<uXn?ddl>)95?*x*9L8SUaKCFG<hp%h&!sr_ZVS0S|X#~40jT%Y>5&pZU;?E{jWHjVS?PqCz((Q0D4qudrmPkqjQI&12^r*T+sxZ?S+@{WBJ+vEb(K6F}>#=^T8)k&9%jR94?n(i#DUp=XsFX%vHS=uht;z7H00mkhvXq1$jHP3S{7v{H0F6#(41&#Q}2gCp20Ug5CNc=r1tdkow)`Dx?m(ntCaOsil%Z|0q{@D*gD!@>MOW&LeIjJL(3~dHMp^mWyhij;A7;sVK;S{ay+O}RS=;D&{`ACe|BRj%{pc}F|_{0MPQN;<fL&bbrJTE>f@za$MgBxY)caXT>a23hidc!ydC&&km>OhM0u<&R3nV5LKecw=&ANWw*(4w~|b`I+Rw6(O^l3;2=zRcfT)C0o_s++^$Psa_j_}LQN*I>@}>@jB-HpELnIUt?Dkz@13<nqa#CnEvXVWw2g2QB^IQ9DR1>l7q8i(D!?7zVFCV&r(QTZ%C#fIQs=vTHnqU2vXAJ(c57dCCMzxZ)(7-;ozmk2i0S`0cHY_0x2tFm)S5)427>BUE{ylPIGgehuZ<JYG_CEshV^@@T@Nl05@XIV`B80%!sL=>cxc+3NND?YM$O(hyj)9RUF@ky;*^U6LTD5}ud@%Yk05NQQZ)JNZnx|6Y%pQ+k||DPtw;q#|Ik2I^cmM#O1cK9q(>_d`PT*&v`{5<!MG_FAq!&!+3!M;9NiqrxQHpC&JbNv@tZh5(14Fp1J4`^<JR$(BFT#iV}e<#M*L`VW@JR+j)_V^%3`-_1m_F(%bq3XUaFpC~0YP{C2;!wxkTxZOTR3SmCVD&vHOH+yr=`7OcucLbP*JSF;Cq)j%c0qR&$L3!hD_A*Y*$?1&)7yUOMXj9e@n$OEHWSoB`)<>j_@rN_Kr%0wXww+MC${l$^Y?KxCMXv-U81zKM1P;E9P|46=3NaX(yE#<_L-ryFJ^)JFz9H80-wF5#g$<t`@kJLK<4)BN`~1jO93MKmXL>5`qgKrMIzoMm$&nPk-Amd#v9k^?3Afh))&(x;{<SlG8jT6fa%K(*-~9ff>1y#k9QH-<56JA(p*jvtn^&#II+`eb3znbir=*NW&Lt7b;K-~SJIKiM9sv0}uAA$c%i#d+C!n$WHHkiAg%dDI9IYL1@JWQJWdN;G<{r-O_O9=3Fy$y!BAx!GH%hi-Y!+$1ldvpOckiZ^{-|fQ(h#X<gBp)0u<89ndRcm*E4x47<rN`FJngRQ@ma4suX|V{GgU9GEUdq$0+*9XT=_V6PZO0NJK{#9!qWBJXa~Z`8BNPYtNGbzRRHlQ$idV{izYMOmX)(L{QXf>O>Q3r^dn_kmOo^cAKm;$<$2Xs+M3v$EY8<zvC^`5VE7MIn5pHO+L`R>Dr*jWuZ(19|LWOppz9^n!rU>|O3mOejpj$BCN7O4Ts~8R+?So+Xsp!mS5nU{#l}@n#N{}LlgV}-8EfY$r8?|1J2=$^fcZ!wn=w76fn5es?U3epVyXRZEiOO;wizRG8&1D{r)|hwvEOL|<R+K6+^`1<B>9h46;)r3Xd=J&y%`~sL<{dP+1SQwuv9Jmn3GJk_vsVH9bT02{~2d*C8|__g|oz2F(r`9w~ix@)vnbo&teDB&V%U4-WX*x@#STtKhPR<$sRm#fAH);%$ZM#q8e=UPMYELsvLgs#%@ryA=cQ<KcsZDn^?;5)q8TPt~Fi_f#%UZfQG~1(t9Mzb+F|YMvV!CANb?(jn()CZbq!BQw!_Q0$Tvlx?g&)a_h9@!DtaW9*Wqyp~Z)BEtv`nJg7ag{r!jVCI9+#3H=HGPyc;*E}faE2_4W><;y%sZ|GWsTY~uFI4VCfFe^ESA#YD8B14k7UKe|Y2>8y;{Zps@UeP%Oy#f%`zb{k|Q4aLAsrC3ej~P6|+<O7WRF=Q-*X+Koc3SMr=n3EpYF2dQ7q#PL6pj3@&!TOeHO-?vHqCe7pIJ*=t+jMP4!n1pZ{=xkM^w#8sfV;YN(^wt#zSQka`ujoFW3+cNXZ{IAdx-Ib(g7W9I;i7uF;US88MkcAdG9q8{RS{OM-iuBE+*^rnrc&M7vq0#6evwbBqCArmpoe^@S)>;7p7b^%h;x)8^w(hns1362T8*y$G(EMp|2@F*ccLkybOU?g>mURS;+M(s(WX8a_j$r*XUbvm#UKLJau#y^}C1mAPU(j=BpQKkyH*UE!J76rG8-B>eJ3;qz}XSwtDcy%OklJ!=j|^=&^yQ&g@Pyh~W2haeA9ts>DLepMuDWi{-&qaBA<7im2n2J25VaaS?RY_b^V>0d(MPXiz)sOMvlR{SRf+3U&TxC?592jQ32_)WV}-C^4y4Zi*=tBTcHT5pB;?Aal@x{5qZa15!)3GpEby%wWjqpno>oNTu$B6VFMU(gZg;o!ljD-PL4N|ll!03Ws9P?2h@;zJ}Ou+b7@IQ3OJzvqn4A%8lhdZ?3kTSa&R^uYz4!2iVWIDrrpm~pu|{iq!b6j%y>?A$5xG|)nQ^wnsySc972OCnn8nh5zvvC~Ax4N^&vn(zxePKxw%^9o0nS{(hoO_9}mt{R_6rNThDn`;z6fw`L;{Ol`xW2bd%I@eihSDLJpb>CBAir!chK&DmeD|GDR<cWG5vuJ5iNJfkgeA^RQWZ$DB=O;(U%yFGcN>ry!?}csZcJ3g3GUe;TN>)E70C4{W`g10<dM6nJYm@$I*hyua9i3Qw)UjHaV5W6Kr|_r>OYA&EV?RBn?cLE<?c7ARDaq7i5WHa_Z?4uszNDb!GjITM5_gK@=t(}R*}OvA9v@@KOP-9T+_5}D1=LS&UyLbrB>zLW+m>`m#0b*yk_9WJA(qL7xw{v`&2o<^Hs?XnnX}>~6{u8OzfDyuLhEBpxpmBvh^*v}EQGDi895CUY?HRICBrT(JIX!7F_9}-ZA*=q<P%%n<*k0em^y$ZRz?wjEo>;d|8sfI2t>eHh%CJejIm;#z!UzY|FkBeLp%z&_vfhQfBb!`xijEBvTPWN77Gdd-iz$eZy%{J6^YOXzDErCpa-$E_=_&k&T{tAn}YYtG|T>nMBxV_Q$NFFH#F%UQ&~gx);o|x$%!kKakS>!VA1L6c3VPMyv@UhBBfBGB?Tb)j~JGAjRk03IhwR0&X7jfVG&4zw^B^3c>aP%g90|7oQW8%hVb3b%(VXQd)sVqT?O6UA&a#&nG+!=&m?=HS0i>sEj+Pfv#tn{M;ZrtxsP@#5QM<H>;zPHR$-MqU>7N?2_yL1<oJ=N5+u6faFtrz8_=igM#GIv#Fk?1*XpL+IIt6d!IniJhZ?AL6*7&W$^%USG>veEy91H%&~*wbeBkxEb0_M6MepqN+3aoSRW@IBTk7UV@MLvQv{f9NaLTn10!as>njnF?-9Vq4^S?yu*w~fvD}1{e&4P?*-=guN1ofzvzd0>8Y~#V^;OAPQ8{;(rvmV6yYwn2+afgdV{)?A9-Ead=(9xjKeq(7yTi?bOAB%*jFEa85(l?PPG$I<1rHzSC=w6p2$pkboAgk*WSpcY00%g;847&V8-`hgntG|?bH0bC_KysA~$I(vd=^*7gbYcGFXq<BMJe|jv!~VXpz!oR0n${n-)jUUr>35a>EcA-31VfNrf5Z)s(UQTg5xi*TMMrtc4vK8iPC7SSQe<poLnIOUY@7VKO2C{d+^3ZFZjYQAK8UiSK4zjzV%c;OSTs-k2}r#OOv0#JHj))e)~lO)6|c^vSR70RZSERLsRh)QvgGG$HLsHIhi++}4$q}d_C9w^_FgxJ42#rS^h14xF>O>IB)wA4CK~O6+IV%>ZN=r=@w&2+p^v_Jtv>zwKrwr>2G(4yJhTjyfkyopLM#49@lHMC4u+A_a5nJ*YHz*?tFkH4%2jS9!2-;&jsq59#a$DjH8&KgAY~I*Oa;GGGp997NCL<7$qI(LR&VD8g9iTX8Eri-{I-ji&8#WXe)9XQol6VJqK+<^O7O?TJW4eRFpE#0lx8|@y5OT{9LJH)5tcx&^12>Pr~Evxf8jz6ZNiIOP1@q@S^t0&Ko0@BEzE$}E%aya`w;wrCje+>zWI^s5uOiu{S^!UQ&V)84<zGGx(}$;$$zgk*NXt^=(8B9_D3ymp?iIT0iv_K;JqPey-SMwqn7|i%=8VeJ3NS8+jgj)5yLp9<qRD51SVbzzlFrVddL*A`Q(*CYY1!UQhf)8zE>oY3SW2ivQ@5aEtduM!9~!|c4Y3Pym_X;I$+!4mo%SGtQUZ;-F4}+x&_vlK;F~*gZjkSM??Sj0jOjuJ_g%auKE%VOJ7(g^;i49!I*KTkFpPP$Q2imHTF5cG9I^C^Zedi7gbaMkvIn#Y>sJR_H9aguO_RIOKYeqn^By4!M_xdkF`+b-;$!IqN7)6t1)}H8$YXj`2u>O14ut}M^OJ}&y^0$L@l=FOMC2C(qI~J=evhH-PVwvZj^)J8A(~G>gp%yj~T^WC@}FoH9!;^PDmB!O;P}$Wul5>Zyl50fE6j*^WK4YIZ`{+?dvH&iAC}*A;~-F7f@w9OQ^x>paCN*Jq)G()Chpp<NXv8iw!#~a-l8nvt52`GIHIN+cPuMJlBOJjbKPg(L@BWe(ddkzAYp*&)kE&M{Y^BYVw=|G!?~%s8fwE{<CPZ^&!uR4TS#94Qky$i}W7c&)DesO)!uX7cG9h8d@c@>J(JZ%$cH5OaoiM)!xFhDy#3#ZNX~Mk&jcbW8VWmA)nRodh9nk-H?8GxLUD%|8(7k1|c~r4Z%m>h7WaYm+1O22NL1A59{5wrP55Yy3mWfpr*=u8M5S-NBA7{f%+w$e$zrXNrX-s2%_K;UA)6hU53Kb%KaR7OwQKNG*mR)=LoiEy`yNF%o^v3M+%_M1Vu+#FIHkET20*O;4c}z;5a4H>aJqQZgDD7wWcdhUV_-H@*<R5s>rnfA3doky%f2YD&-e@V>JfGx88sOcjs6HQ@W_p6g}PF4taa+CN_PRr$Me)Ar!0v802x*RPKs`gV9%;jw8Rc&0Mq55>n;tvwbx0PoO7ecF0)QXxj!BE*Z4I0JX?+9XIYyi9EeXtKOeb^RJs8N%S(T#?cI-mf5OYvoOkoacUOk3$KZnA-9TQ8zm(coVd(AfghV<H}zK;@X%^rAYV;;ZTcqZvR%_*tqoi?qWd|^;$d=n5*aYKFEMZ%B=R??u`co2pnUaO&d7kFiVJ<FKa5FSF{SE<L!Kl{*Dhw)$dm`#l$m&El&T=agK&wY-6V>Ai$seC7}5uRCHdd}DqnK(g<&g_|IE~CLEG3w^d*VzH;FK8U9dKLtB!=Pa^%c#=aOIFxgU+25UL6AkoO_XvBc_S*$-6|aT4Bh2|4U&V@0qrj7ISp5nUprjBkf*<L;SpP@n1Q(8Ami>ART^-_8omF29Emm$Yn40ZzeD%96#9>eV+>!pNR|S+{?=<O&{&Uenro6Vd1XDD^BvYK_T@IXjrPOfS386NamuC^fZa_YFWfR+#g*3SB;!TG<R=tTBd&*{mPMGEnNd63p<qAfn-Z34<lLb%6qT>Lish-<p&QEi?bM)-Og7-WMFyCIxyQXq1gPo=c;A=^jPzR>CthJRBXoSR^_uLWXiXbb9p88Rs1oFi$agQ}c^_yGAy4okw9jBHjb@-Q#KJUS*_FcyQg?YKVwq|EC@k&Lu`wZR}|`HCd7X6(JKreB{&GW%uYH?)jXV?=>^XCBA)Hf>4_H)TOOaFE>*n0ap!0ln(5~JBIf}Uw^syb#kVlhr?7ODbQ{!c@L^aWK@zS@KcmMe^y{bI0L8!zFAC4yR5bhmmn=?eZP>Ltt3xckfc=}<qNq(qx{-S!-0cxM*vLB`s9V;Q4vIImtm2(G<>orjmeD*mG`W3$bZ$bNwAWehL*g%ll4~0XUC}1Sha7Xe*6|TDOwQ*4Ls}3{zFuYdNZ3)u**_QTUx+bEKXD7@q4?2sjg*^LGzoHPIP>J6m2e5?rr{w8cnefNVYk=@@Ik9>G^hBi25C0K|Dr!;~Kr;f%7`?Thd21U3PnW9^d1v?hK3{qC6<w!v#0(Ga-kU9@a`n#zk=Crp!vLn2Gs3u(J%wg-5wcV=(9NCYL50k^Sw09?t_VjLgA7c%KQHhx;q@AQNt2hw7hKiUZvX;@``=EXAQaP)=`TAau>22?6^jKd5Lo;x}B-B>)cs?d`4GlhP#l+4ttGJFMo(L$c$Qd2d@rwI@{v;!{R_A({jk2sqC+`;!b!qiaT1B}5k8VK1C1TC0gJk!LWDC!{<_WIuwYxgR|DI=!1`9*74l{`vn<wfiO>VHM?E@1XC&V+J!gz3Z@*8Yfq5ch(dObMQI;efP#Z?0Nl83O+G)+=($ISN2kq+-<1(i4`ty@DbqmfrgB(Ob(2hH;~$v&~F51!TEx%bFAwUiRr5u*5uBxiT>st-%#G2?EA=h9znF6c*MG|wF#Pba0{H0iXU#|Ik+u*jUeyr+?QzaAD&{cjCt93Say$S>+|$e1i_*c$U^*trH>Z`ZRHTriZ~{gg5Ny-%E}=Cz)~T?!1EGQ>;o+@d&fIcO%qJZ3`91#j~MD{Y3Q6CcnoK_y-p&;qKZLL){NEc35)(PuztMm-d_m}zt(7jpamgbk@WMK(@a6lFeExpr6mlDjC-jWLh+EtvwdEEYy)=OEgI`gO!O$6=$#bsy#D{?kl>Ar)7f4wy$d<;7rgeWNoJ1;4%}38Hln9TC{rgzVK#)FLY)g|udp<v5~aiu4cGrPBUX#!!S**ioCUu|QQT`0_W=lItktNXNH9xik-<3F7Rz)1TPVWvP^Aigy>HLZ?kO59Z%V)NB98bdMct9B5#ob#vpm)tdO<Vqlw*BLW4g$pc`tYFrWYt;+Hi{drm-2Pa;e1NN`6LXRpTzQp;%M+EMru^d28tUVQa7Cg;w;^W{aSlGu%CJcZz~viT=<=v$J!TUd7k)wU6TwuW%|>Ow`!Okkd5XbccZUjfrA?tyN0)a;(INi#Gl|`X$@!%bXod*7Kl<5swsX0@j1!0CB?<z(Lh-{*-g&a|kd;@Kt~WPjb_anvZj3fco=Rod#%5m`lLPK`bNNi&l<Um(z-*4d4w}2(5tMPz>rY$pp0=`pO_m*N2Q$PrP5GWW93y;2TU>(R+b>hfBl>sgy(AoKXOEH;H1@;EtSCt>gq<d_X>MK5Bo1pVt7n)}eG|PXv8MnhkJly=H+l1ik<qY#9q)QMQD&T68?0GB6^```C29&>t6b*+>YWJGfDZ#XEtR`NVU5NL@SuPF?t2^V&PnR;N6dPRXBz-ARTXV)9k={+*dHz!<9{faGY`H9VJ5T1$kfB~{wjaU1aR7kA;8TrN;vda9Dl_<nK{U__A08f22TEMj^@=*@ZFX|~bH%YdkZ*K_wcr&&3I^)A!!jw0)MQe?RctUyuA2{ILciRRZm12~Rln~tLTuSAbb*oJ8Oy1YF?=&E)HbnO9jnHZ3{`jMZyn;Nilos&xJiy@OaQb*RNIqCaGuJEl_%5<RKkw69M%GUcylS8~H>S*Ud${)=A?oCTQ($jsiVdO!L&E;qFD-%xHXVDPp_%kTXK0;ySSV}+9N2;COUA=3_oH6Me8Wr%W@|;;e$<F%;!;3~HF0l<VP^cxqTm#53QRszuPc{bugjnnYw%u{2*+rfq#*t_(yX3v-R95uTmvLf6D>ZA~)PM!`nROlt#Zm!*Jc*mNnJ)OM_er3h8Ce3G(>?0N{pQ1IT7FMzuqT&`<PNhw`=628<jYE9HBE@NUm9!e-Cvrr+p202qa-SfDg}V@;EH{YzVeb+YKSb+bm~bBn(%w2v-;`<Pva~}a{no8F%j%s0VczD5U_3!s}R%pOz^|8vG!pO%$8V+(T2#$R(FZ&^UHEsciB?E%thrGBvbB9|EswYmaDoCS;jjZj%LoLgt5mMej1J?wWluPa;PviW4`y;s5m*u17Pug!>NJECj1ho9#WJd=cn$#cOr7L#Pme8k6gl1Bd9?eg4AY8v5sX~7W=+chpZSoFZMW5urPgs)ZGpCC^uJ(?7`57XB9p7SD&z3``@wtN;}2MybEWCMRorn_8%L$O@(-7Sx%cW;d_Rg#q(c{=_GVI@Vj^R>PUIpTznqiAa5iGnJ`(noH2;pd7c{MZ}3FVyjJ%`sQz!1J(9Jbj#J5|J*~Txwn8l1q+HSy<mUF4e7G>hQ{D`MN_ONLEU$ujG{MKHqJ}@lc9^2nbH7?q5R=o3w*<ACPo9zsECeVfh9g2$+hdIy0)+oujxLn=-WB^qpWM%e2bSiXZHV8YMl-KDh2OF{A*7;o1ld#B$6~Jw+i3QH%?ehs8nEY=D*KH2x$5qrD`t0u6wfLq%z>oRNF$z^`*KSt=Q`@u74JCng8dvE;B5euwaV)1>BpDHAVEL{YKnNl`KD}uZFg_?7as3iLwa+Uew6<9K!(lT<l1LY)S?KQ3aIWNj{n_G)q7)j>>h>AIG8yZ8auVjpus;9X%=4eH<HhCqZ1H-K35sQOu8%uwJ-X&C9Txt0@XRTgMx?2_j%uEViXIESFIl5l3xw79juHBHq;*7<d6s`iZr6!R$phvr%aIHN|s4xX*|L&89?)K{wKYCKyr0k_=Y2r_`VM{mHVp>YTy5*P}PH25pdYqH_~Un6Nj;MB;@5q>buu3$;y`v#61Xdn4f?Mw=)b?P^edyB#C&n3DIYOS*Z7Ld~-vR9zdOti2<Y;Sr7?#?rB;%S73%3BIxwAX+-9vvL)1^OSngj>8uleP&X7r&aihicNtcLi5Xl<x(3x)nSjM3t3hce)>>{;5LQ|9<<Z7}L;4N7Wzx}@y{|rB5*h{{qjy~jSIMa<lx0E%Ww$~RHN%Cqi+qhn`FlT~bDwtsJ;p%($L?^QJ{%vV?4>Bgf5=p5rFFV5S_@Em_cJ|c0o@Z}PH%L89aKdu5j*y5a`Fvr5p@66^uwtDI#nf#4a50?yh@tokDu?2o%)t2fdmHQ5Lz!A5nZ64ES1VZ3u9^;&V7~~H`sWl0Q@lVA|sp>3X~v!^$S6m0y#*k8w4D)Tpp$dPDWA<@S#H6r45csis}NnG=}@)Hw@9UVL0AOoWA_A0B(`f!5P5#itP+b*~3<-5A6TvDk>XsO8SI##fUBJo96Xr6<{`yg-<?CnY1kYLz#5x+IH;wQQ(V;$^nbFA;8@a$<MlLA(^xlm`Pjdxe8%4r8PN*Eyxk+P%8KNk#hA8bv0g*S04pW2$RJpiW^PcS2nN(WO!ky;4jZC_o?FnvGIsub;(owF4}%MBrN=pa3m%e(<D<Ypm($lrx04#=-4p<TPsA!15D?en`||UsfiVA-6j#O${Ze(ep>3T_J3>2HAr{N#dbbJ^yuj1F+;a^*bOk?rfAaOmyUt}NK3zSh7wis){FweFgV4*fQ&Ix**S}_jgtOphtv+oZzY;Q-`=o>LbO2b#6hDyzOH@c27qczPKD=A&}L*dQOW^D0-Q;|^1h(Ku$sT-Pp20v<%xAa+uTpQwX_2@iG;aghBOb5t?(=ex7sV#H+~BT0e#y*eH_)X#!d^d@nyl-ajkQUAt2ww*yE#6@OhuPh$_x@UC~h0I#&pY{3Jz{eRFjq0?l`Yh+3qT^rKD=QYHt{YKlbG%j{*gaX2ANi2ADCP7e3{h6*e)G&&*=l@iE+QLbP&hprD1`CKDC<#Uu+gMy8QX-)3152}t^yRy9DvqZk)eCWKSb4t&NCl}`R`fgQevH2o$)@=d9R4#aw#01<WiESQMQ%zQ*4x;iIM&x5bH+#9uL7E3tosX_O4ZA2(v&o)(Y%5XK(-KuIFT4kVj^8X;m%mP<xyIhEpWMF?J1%a^E;l#bIG%{K1-v3kg$gCxV<*a1x#TTx%nw5^Doyd50Yz;C>o1`<obybzgEn1!;OL6cOdAwf*II%#InAu7{LRp|-M{Yxh3<E@l?57!sI@A`mnSn>tRP9k4kOxLzryjn>0_TI^!$T=^*-cqpSN@;X=)C3M}7pITMRqhXUfP%5s2GCaKI24MRQD<YK-CB4Z~2_&v>&AH66_hEn<Zo7Bve<L_t=V<N|}x-PxkqFfVp0K$P})9gY<8^6C#Af(r9wA6<qqP>>E_O$_Xw{TLdC{uH7NFR|2*s~$hG${&h<Vs;XZ%ONimMXTj0Ru-9PWwNUwA?1{Z_g3^q%;XNHN~gFVNYF6OA}MF(9GA4IxAidq@wyKW@4EchTMLXG=jPTR_Ko&+>RzyQ6xQcs!`I-6N~Hv{r#<c6KQ=?2F3u!eZqif{%9JM-=?NHwAtAY|jHkF87GQ>MKhq4YNg1sR6p+#w?3aw}FgB|l?kY^@{b^%|NaL-t_R1-JWuzAZmehaDCDbqTwEUhxe)16kj^MV(tb=&nzq;@gj{+H-6${Q8U(a~+XCezO!2Ftt9=7Ah`B=c(@AN!Pjr%Xf%aaT;BB@oV>QJ>+zdO^+LeVU)%YSG&9pXrY94EDt>S^2H;jt@mVSN2F|G6}&2+|7Y>Do=_oN{urHBQx<16nb$dKSDOA`<ucQ$_NESaZJA-U@|%#YHhxFrCLDfImBbVy$+qo?g$S)Eu1{M)<9U$jG2b$h?qKei$p+v!8%1l-9tep0)T@hW;y#1C0b{GeUqyzdju=H#x1ULnFkd3w8Y6^}rw&9GQeLwlQWT${_Rhh-S+elz9F;`fQ?FMF;5q4YmV<vwzU6#ICN6ML9UwW`z;&iCJ%kf{BjpX0Kqxbr0R%oxf2Ok8!RG_8VG*URE!NZN>OW28l6=Rf50O0L$X`xl;mG;AC4LEX>}Pcu5S^&*wo&koeO8$Cdh6th=C8CbQ?06o$U5f-S2PzP{`ron83lFK7jyAyf=tEh!0l=z!BT_Vh;>>5+*no=_|NmB&PJ>-ByWZ4?$}f({-DlLvhOY~uWXj!fj86ws4t-3kbSjs;$gt0UWKm88Wp`=1Sz!eG_6XVn88-wGUavCG5qcTkPC+Idi0-g#IQ=y?{VNNf!LDZRB1QIB7f`4J57&Fi-g#v;TcL!8P@-m63j7v^$WzcDZhHel9(O=~P%nK(6oicCXk$e~%JM#ZjI^A{K_7L!J$Vz~-uXMkcG(=Z~;a{;gKAR%a%tX8D5h3^~s@9gO@Sc0%ywR=~C#U`c6tVm7auflWyPA&+4Bt_xSp=!XLtnR@e9m*X`pBq(KI#eJw#zFy-`;fD>eX@)Ilc2t*w*u`<I4Y^Yl*L5`REAFuDLG+D+5@V3Qvc1*zYnrh%A}%E6F$E6Miq?)NAF*0eWVv+dmUCv1TT9Ji60iJR8CpEj97hyao??`9`HdWU@@e$1v{gUao~rX>F`XCCS{V8C4}IdKFdq{LL4PphI+Ais(j$MRiPTx;*Qx!L3W;Cxj!=Xz+JN+KL(m%*(_IR(h|IRUd$}B`QNN&^Q-)jlp8Mu*3=qd3?nFx(l&QL&&~8K;m59oq7Ek%bx$oGJtS`|Tz+i)MtyMhMg>a&@1!aq8V3PAN~};}mJc?Ab8D_>i*G_>ePl9jyv7KPt+!7=y6FI2lP{%5x6&c40#RBo2p9^u_JU%1pqJb`ndy=f2}gZgWK^MGUfeknQ6vutnk2DvPL%b}`d9ziM~mrM4zUhDI(ChRgnXnZ#{xmPzgrhRsc`U=+|-ktv6+gSz5K;ikdeAY8RKS_K=?|PvijJGM5H{GaHtSP_oVr+%l22q`xxjEfSYdxqm{ve*2H6wO6xO>5#0Y>hQPac9^3>x7&w?HacEffLmC+?t7N@l(1aNd{O(xNb+PnDGxear>+s~H0x>U>a@sc{=GyK$mTh1tgoi<kJnR@Z#qAYLk;JPv2<<^`B#la>mBHYwOqh)%(z=SUlCQ*sfSJ8RU~pCDEt~E!#E0TpI+s+*2Ewis2(wGLBTOPXh#_OMvdR*MLdRXL^$8xd>@ZTCwltu2P60Ix?tTC}^NJJw8o2EpN;xs%p^W-q>rsQDz4wuqTq;fLw0Ei|nhIgWjcdK6AIU0dQdw<6@q}5mDCjbxfK>oHMmAr`*2<7R%WSnzzX6V^g(gGk!7^+?7|jdET1P{xw_dCUP_EWsa#8=oV0WW&r33g0gQcNKsJl3UaMB+}GMpHhnHb9pVhm&VZER3Lhoi~Hh}Nj*`+t^I^x=b54>Ne=&);Z${~$B)N`TQ9DtulaPZyn(BKhQBz?!1Dj`aOja9kLQe@3yE2a=_nf+5vKT$<_r=(`L#`k1B9*7}CGLb0-1$NNXn08!i&MWtu{`3m;8HwXN4AQ3IS3YgjhM6OZasei~u=+k)Uo;!9+fNzNC=T6+VsH_|Hk{s({aGCSJU^D5K_ugA<ttcb+fdG@O<MapyGpb0^BTnB6;n0`^bs2uEY^r>fPOdWgQz9Tgx6bYrOPMa^OYaPulJ&N~JJEYeOUlbO7qZI|5(6J9MH}u)+0NTN=*qhKRDY>W)J$~(#0g_il=%Ev;1EZ9Fup0o4QFA4J3W%eWruodB`GWCmZfcgJPYsR4_wxro~-|fL}l$J$wtUJ+0X!K_KJ&=H;xYoh9H(4f><w9)YiC7I$X8oochk1Vf|)=O9~0&eB?Wj&f!fljH^Mb0u=&HzSt3`f`59pNBx@~7)dOzh;-qwwjfk@U+puii3TXjCe9~K<RDipGArUSXz)>li6f=bF&&tz`37zALCXFS5rFws<eWS?PPYk-qnF3iWmX?J0&rGo{@nDg@{0jcCNVYQ?G5EOTE5%0V4EXw1UXxv@YI*!?1sHU^8U#OOB5)ZF4}KdlI?QqM;c*lD^0?NZ;(wTMN~0foi;8|2Yo3noW^41=9>2(c^PMODeL%QYK&NBlgC5M3mb0EP!Zqufz~Gj6D}i;m8%-j<?!591~u&_i2xDf+5em>4iQ~*;4`eX`m&6z_DbHLI37)uce+?J)#h%k61cVq(Fn&|HPbDVy6p?-w?c5K#X17_@q7pZ$U(u$2f1_s4E|L)9)jnk^@!I<EQ*YN$Ap*WX!N5u(w%cutEQyBB9uwIU~KsU?15C~JMqY{NJSVTw6Rv~7f(@XEl9$%Di%e3!lL!q9&*S)``aL?{#Vw6PPCawN4RCUqd^zjZqFTf+`C4xSgxx<ViU1JSpX1dnhF4|9!k;Ly7%NWu@{#UTPQ_t6|5F{2nO(j4dko?;EQ&cTILo`M){s+JpFXH$i^9$dgwMA*`7c^`75b$PSYtP<LJRk^q8^_2v&|JeyH$uq(e0kiM^tjl5*B2o`Ay~fCAAZx4`TH-g5nA5$uYSt+aKNMs^32H7$)S{|PQj7YF1@aL(GmVqjOBeXuJ0{mBT(JI658yxo&dtB&2XoJu7FeAbHh?|xD|;y6C_+7FiIfF7^1<;lAOkwG=!tQx~d<J*Q*l+uF=NE+Gb73gyk07mo;n(8|H?U*x59f_3Ys}Vat%jbcA)_img#o-1GJz;z{B}SPPAk|;wkiiI02s)uAt~MNO%LMewWh2&Hi%LlMl)RHMcZA>@t|BX#bxWvdpDf!V9xQZg3ytDzp#)_OZn~Az!3t5{g1Cf2lUczb>)-b49$jC<cMJB<SqwQ3qR##j6wjOukyh%7*~Ae04Q^(txM`cFnOazpBi6LP?xM&VF<VO;*GvVa>lm;J$_A6;1v=%GMH(m(&QZqN*j6IgMvcISl?bg{+ViSJ*r&{4xyzYXvCVkff+PTCiT~Ef7>E!*$PIq7z@DNAm0~gM@&gi4wfDtjzC=Tr1aa$T`tT0l@38F*w>^Z3XA)M*^-|7J2(r}%F#F|wtZXC8TexB?v>@k5lrE4Fn#Aw-D|1sy6@yh3s6PedV1437SCKb{aT)WFS@;Gxda$y2;gp!B)y&ac$7Mgcm|QxvMw|rOn}POIt9dYUdItr1nlV<Ts!-_P^k5QyR^8%JRZxz?2CDpdruFj(0BA{K0j|#!O2q#KC|ouCNMj(82@i;ZZ_G{0>t~zoLt8CBj}+ar%{NDm<_nW#>@a`Iin<s3*&YBE;kIBLFVJd<M*~%y+Q7*QLY4vlqE?tpfknw&EgPzX0y>6eiYlq3+3S{TsPj^n`4*+Nn?3kiZ>2WLLxrB#%}f;vQ%2?l6g!N!#DrUmgs#nUBNAz;<zlJ{5e@LzQ#<|Tlke($^#z(JHgC|1>KJneDPt^)t7l~ZwOKCkR=(BnIm57qSex2Z=MF9k@yAbM?T-wSE0$wcvMegtGf)zmLUb-YoUkYeqXPLHdQ6vyLvyh#W8?tOQ`FkQ<lZWKeuF<0cZul4x38fteo>q01(nDB*~}Xjl70$gk0`o-yi_w=GzN30r7;5uh>F{#XeBSE6zJF|mL_dP0QQ~rY+Yqs*wE!1-aVKXocs8boFV8f_g)%KML}?a!8pgj3P;)n;6?;sg<!a^gBLwtf;7JY+z9W<nA$0F6cZFVN@mtW@GR$*JNU4-k!^<<OIae9R6obo=b>LfMi_$yN`yOHZ8t+?6{fdxzU>}Pi5kmju!qdg=N0AM)b1IyozZ}(H55;TKIKIHCU^t69sM7mC5)d`oB-ss*JV91*6{=*-cozD=9dZI;-5e>L3R&7H;~yt##(+*7*_(Zp~swLy)WhwzTf^<pEIHxhI<8k5F$KAoq2ZnmR40N(IKtYe^wkg8{4XMC^S$!SPl>mqIy#oYrF<B7l$y*vhunCa22lJR8>_I$n?RmXSJ1nPnVat%79fjwWc^y_^u5Sy8Pf`97opmHPVf*{T^V;xT7>mRY44LH3S`W4`iw`q#m0;Qe6(3W;BfH#&5ui&iNM6e^uyRx%Nl>Gpy7Jixl_S3c6btBY@-*6j@hiu2sf-g~VYU;90Ir67+Oq@xC{JurTTQZ2AOpubL*1hs5|(ENyu#%r{SCufYGzHQ<-s4D0Ln1XLb5Jr^`7M9fvA)<9GR(#8mM&;!XGN|%M%pCcBrT5Ubn;5#ld0C6fIMBIgtUb`Y+Pkx=+>_WA0#f;DZ7GoZ1DhVY$-y`t78FNgsk6@TT70+_VE+|vPvh|7R8=<V!t1{@awZUY@)iWC=$_p<TT<Je^m9>P@;mlSqz1O4XI<MKHOaQrgFMh)hx5}ql239@)Yqz~*eZ}6OGmm{u{S@s@(0z<dJDoIm5*tOMhER3fj`~>?R1NN>Zdl{`m%JJrw$*x01I;zVb%ppxjuU7qIO3@;LTZ6;QZ{tk!W$@!9UX>9C(d6pvJAAF*J@PUP%|zsI3hUsc1)^fxDzgBtAH?!4eVklOb^y{8NhNCdvbSaWEQW52I(U^qFNWMks9M?HlxJ|b0u%Ma6-5wZ;;`;XNk#L)c`u|`Bb`T-iA1CfG;5m<;(#@5}0cZ`di0GDPlVzbXw5rEEal@$C!*mj^2a}`hvPocC_9gIr+wCPmY8*A6VQu_XgV$UurPK3?BoJ6@~~WOJU?t1Sb+r_D=-H&pDMiPiF4z279U7HZrMO3~;|1>4Rc#QtQ5o=Ugr3=Ig7zLxypu&f@9|t>?&z9XlnJakG=D<`I3CE3b>(;oaYLl|U0o-)e{Q`w)(Oau_ztxMg8^NK~t7>@@VhP@nt@Sh5(w;zbd%5utwdNnc@@RRzVS$#sp~HC=}tDc35)debU@kHd2ine$#Wy&~NCg-LGHI_tSa%N!e$k>&v0?;YaCwnQB2xJ4W}X*F#GT@`DLmqW0eFlLa5m9?4=H=LY&Y?15!te$*WCTJL#av~RV;p39Ogo44!W;Q9<Y*SA8=*eprm(kx6HX0mw1{sn&#y{D!kVkjCYz`Y@9r>&fP@C&xCHR|o--hngRDfiJWfqi&{(R8ckXlq;dqSTWB6+k6;_(c#Hl6EVKRA377G=0hXx=UyZ|NXod17x4p@h*!I~0w*7>o<G4ULP0E0J<c5G`#*Dw>M0FLgs2=30d%LdXdOEA2*8#!twVXKYI<jlPW~aFXr9(hv~rhbXz9nbL&X{Q$T*%F=eZ6!a<vZ@jlMAB&H|be#@ZC3&=(|NSCY+<Yk@P=B)dRX&a6l8v$v%1_6wN)J5gz;#Lx41cL~6unhB=@<y8A@v-`jb_=;W^hIpzdN80;Snm0z{eLJYIEkeE9_bP`JsNLRYLDnNw4NHCM{vGT&>i7+Jwhg8z`c5G;#S{*3@&k&!Xr9N4Lk0_^)v&gKRR!%wh}xc|VFRMYyIf9M+$-ibsp>H#ymBhsAW`npglKH3A-CN~af(x-CTnQ4IGMbclO5@8H1CKd^Yj{KLir>i8w}Rp$V<gAN<50j&wnAvn++u~>Z{*>{r+YyX0}B|i?hPE#_k`#VdU7xY{bnyF~0nrjHR^j874iK6BwI%9`7jpg`(4k9wt`_MTFF0iz3h|{%RnS0~U)2VvZ!UDoAKNVucMOZ<d_jz-Pw#A7B_(m^Sq=#<#-nZQMEBJapnDSFf<Mhl`h5cBA*l%3t>N$V5o}0D|)y(0d2emv6T}|eupF#;=u&ap2>7ME<DXtC@$b`0f{mXL;Q1YN1Aq?{@y?7@-t{l#BY&C}B^Iy=h&EDv-_qwXm0%Dq>TvFvC-&rI?8FIJ!&CnvtSWO&w&Qux<c}%iiP&1pd&x;K`+K4uiQP|b+z*c|Fl1bSBnLxX*^Lb5^ii^PY6+dN|hfg|#>DJX1nIIfeEyn6(Vr%D5BVRm=0jc=W@HNHyUW4T*+GP8Eyz#Z!UoHT_&42Rgw-iX}@OqRlu1zCW*v}XF01$K_+B?khpfaKbB}fmMq6G+CScWU4klqroR2w^?N)9vHC2x+nv*0YEVK<cdnAkV-i{r^|&BPJSc5|3|yjqgI8eZjO%_BBhE3>uB@y|>RzzcTw{=EwJG@ZB&ukge2I!kGnigpoXjbQ-To1|kI`+5|)t{YCkFHwc{C%rboGKIE1w4u902!E*~9>=1)_8m-*Y7vHjQRUE8{`XX7+iW#=T9rdo5mS9F1=oHCnB^w{`@|*N#INK}A_Y-M{Rmq~=805IQeq%X<rbDWMZ|}uFa+iThf*31U$vazPy-MD!3LdcR{+?c%n41EFIR1A(da)9K3Jkun@z^OJ#C66{zKw2BbZYG62`E!lJ~K!;fkAK<I#S29T|+#q3oK`ccI@f53L9QJYixH<i+9bg&2g(0AUi&T7AY*HZ*6lKltX0ookFV-Z&3<%#rvSN!}@&8(VNST6P{A#eF2-nJsSzAmc~7Qi>gQz7OpLz9#xs^j6aXDj#jQ%<<76WY2f5l;vCyxL`_M4&LEuU?QW(J(K+fwh*Y7gbF{zA4x6hRh!*;=8L9))kqIvf%Uj);Y-`LW-6f%mK9>!zyPaUtkoFT$peN73(y9c5jN~W?_%0_Sf1juFsSbkUhjAU&?32ss#Gc251Ww;w2rKTrq&}M53n+hNB0LYdWx%4o>eVH-7))jJL81FhK?Ud|F$(PR}}0gEyM$BG>Ka4s#fvLBl^_`c4Z50My#!Nad8yoN3hd>8VVVA)Xf-B9X7*vvy<s3C8JKolMrBCbAVusnS_A(>@#DQ`NOpFJCWoS9ESzoyY4FYiY=q|D}PlvS!r1QSnstFoGCNq8J>W7f}4vL3}R=d3-2Hn0IZ5cigBOe?WWngT7tFij*GrIXkGR`@CfOP<j~xKgteac>8@0*{9{{^mJ6kU`&T9#@o1I}a8`e~Wd$sf;4Akcdw$_x7D2(GF9Zvz4k7A{$nB|Q$l`(?$q%sLQ)adQZIVVNH^8It{1L9O>&o2VqVu#NL-`HHp_L)=4O`U`K%{X+oI1SvQoDDbkf6{Lr-ecq^PrPG8o;FOv8R^IEX>|LAh5!i#9-qu1+&bWH%`DYSb|y>;mGTQepx7C=!`JF#RdFST5zPnglv|iN9fmvE#Na8;C!Zx3K5>SLW+e@m9a~>Fe=F#QOgzzv`F!l0>}#n(MJ+?9W)@(`kGtz_!2UV;MBrmW7qwLpef^iY=?^p)#b|z05E(@&SP>k@tdoZQ%gQ++yZ{vtYBR$e;MKsP+E`nq_k@lUE5Z*$@EG`SbFz7GuGt?xmrKtYj4tl*mhqvL&&&JRF{JLT_VSFddz!MKPP)_FQ&!B+>eoWF=>~`!z(sELYYQ(M)_*FDwHxQis2KDv^f{EjQd#X-zvZaZ{e}FhpXDd%{^_zztG8MMNFieYVbRObCeH7Ois<O-9&;SkLjYZ@|lw`Y@C5-=m?dJ1a618eL(^2Hk`+<g(6a)*-va3K4>JUVhRCw3I1IRhhg+!-t~)+md+2}IatYVZNdOVx$ia&0^4IJieeX1Bu8y6?6>_0S(c$r7G(x(ekNK13xwu4OaR4qyJ85j9U||(f?LYCSKTKNNZlDP5LJE&`an^2LzQQ5{r{+Otd~Yf$)Eb8!2>4`eNE8(j7!nb&SKPL+GQtC*rWz6Y5@=g5-#Nzh&wLOoLAj`)7aS;Vl`I2`0N?xwRox3KA7sLc;KeKcC>4%hKGSU=g|0;M>HFW%<t^p0U;A8K#`Fsy!jkCLB&Y2=GnMhk1>b7cJ2oXk-v@~@;yjn0|MVcjvx2W%}I<j<@J>SevK=5N<^SZM7_?2nyGK3a^Xo0a)t3P{aDmJsiz2&B~Ds72<<c&GU$Ul<Rt+#Q%~h{nJ1$LcKM4Q8leohCX(!dL;|>QKP8MK!ktnB(kRR^$$Kof$~A+i!i#7Z+*@i6mR7$o?kqUin^ITk3iYb5ad!H3KO;3(W_h&a#+m9Yd`1*X3)kzmjgqYSOF=@L@}I?2#7#ccYzy-QB^l;oDbBW}XZGdjEcsY504Wtf33xp?!`p;2=0Y14zK_$%TmwsM6rikZfr1djd_FrGkZppNr4aC=EBH9}7VZeVpK75lrc87Y7!1qJ^--@Z`cP-aK>i#Y2B5h5ZAe;BV1N?(4T)}~cleL2P=tc8!o+P5VrBl$)#fgrlWd?dnSTcXW&mPC-ZqFT9h$S~XkkyGDrc^ROH%F6xTbw4^+A)y$aFq3JW#<F{U=(WM&UU%F78D~__--Lie&f*K|cet2X)tK?340*DMS6YavXO1Na!3sEhT>s6@dNZXjfbZC2c5<K-EM*q*s_!$>c_d#H1F7^q3fJ!`L@rd9e|Dv>}1CDIX4~vUPlctAe>YSDScHP!QWe7J@=K!z^LD5eKLMr&0@~zXlA2JgI%W^g%2qZ<Lg8iLiP7u}3SFB~2B_{p?F(^-xnsA7zg5y~y&+gLQ)IINaPbSWBUjR<<REoH9uABkf75VrjAR<@zddmP@m$L#Lxxs$o(9rIuobi9|jz3mPXr+0(CtjYac*a|vur4E#duGqLRhK1@WA`To_=8rqY{CgW_IN)laff?#MFs&3|ehI4?zMGjgnfnm2uClB-5AX5mbG*|)ATSSpW;ZAop@R<OgOBk`xJdVGcGTsfEs;SZoyGZr~bFQR1No1UT`(Iz^Ir@xMqNGM`Ol6HKh!6-;>3G_6A7f88AeEgK&Crl$c_t86GcSjJFr|!12=_If5u+Z=Idf060`EW8u65Z5b;z}&yZY|0=MBi!dT_n-VR?GshirF%r_7bfVBA-^WH`9z9rE_=d`n`awA)xHwW;S|D|(Ll*PI`!bahW10DHvl8M=N>$wTtW_SM%K>7soRJzlTl6ro!y6GKR=u51tH*KBDCFlw`^DBKJmAzGoPtUwP<sN0GbP-{h?>JU!MM^f|D+u3Y)ZK5ahdAHvg=&0(5eFi6VbI`g+;Ac1)H__c&y-E*}EH>bu_ZDM=zM&>Xh-Ya7N7^!yC%e141idM`fB}7`J+%}Pz#$M|P}Uu4!O#Juo?VYUqueXiJOtD<!##_)H63Aby!_D_(Wi6$c$9p<;|wo~CG8#yt4LjcZQg{J>uftXJb^(H7Mjyr+Z5cBi#--F7mw>HfNVI!0pdn7=D-S?1H#OYfDJ4$M+1@m_S(Zd>Ih&SZt>0x2oQUuaA&t-Iu+9OaL^0x10tU_x9}Y<&_JN}pJPu1A~1tBjKp4VrVBpz-MkSS{1M!|1e`|n6fJ}KkO{+2gJ}GB6;_+FqW+I(`#&=~0v`x7<QfHtSj5hH)}_DrK}0v9gC^p?vR?1*9Vad-CXhDGwesp1<bg#j9ECse%SrsG?E&a(ZDl#N*r_uCBVW-fPGL|ep>VamSGLvC(Vu4C8U=+ktkw|*Ip2^Q74~~dRTPQ54`_op$kOp*_<Lt4+c7>jTd)LBYw71Xyjx7|aET-=kTsC1)AqKtI(9_DC^L<~LvKCOE0P7b1ygT>@vlfF4K}W!fc{NViMA*0Iz;mK={K1Lh7M%xjIXs#pz3i`Nn7YfUdgkC;?$|EixQrfIp~wf5fHe0%B!Jt7!}jh1fw_Q{W1n$Ux`sZEs`?;dvX{6g_5oGVlj>qUoq==z(09<VV>bYUWt(<lDU&DIDu$G8sFS$uK!S|pl!|PQY&<>iMI@GUJ4ZPr)RgwzNRX@&vthXU2+n!Srtih_*girhyHjloR3%8t}9tr{qo052Vx209kh`O?z4GOjKDJ?M$>)hC^w~x+TvNeTFiRH(>^j?vkgxv+r{7W^T1Vck^Ef3a@A7=SV8SJ7f6vd40%Z8g+K{_+x_uV@VTSu2uPuQG|NHc@!K}^Y(Ae9Zz8XMGrkpu5bc+9xCYy16Qk<q{$|YJx(30Sn&GZwmHBj&24KU<V*-(;=Ab(7TwFWwBiRl?Sk?f6CW&aas8za|uI7r7&VWN0=>OYlP%JcA?B-F5M*SP8Fn$G};I$@YCWMF@l6fKPrqMfPKFUs0P|c!!h}9QSP3}A;fmL>%iJl<yoED}kyTjj4$n#9|*nPlErL-ukzM4NXVoly^KQ&Xu2~D6XemwzyT{xVk3x~PkxyR>_C^9!9d!Mq<2N5rnVnTo1q?qHj)9`BCyIoS&VaEWEea9YWf%dI18dH-X0Y4iny6FNe<+8HEej5;In19^#6hL?NM<MH&d-e?&Ye=6F6r?@-W)-lbj|0)z@~CufSMR`S(=)1~c~q~;B)7^U5Rk*#1?uNz0~x>`WDX;UQO)<)&qJ`vXO>Rt1$+(e!BN)Aee;hy9R{+$BKlHewJQ&2kxaRlS8}ODxlJc^+h)BoC4wwt_5r{QOH;f=>_`ov>g+m4IGr$C8rCR|H$geHLHQzHD#P3U>K()>q`jcXk6fpF%VWmab(klgGhW$Cd&acB&Wg{`Ek;9fz~&WM61HU)mL}nOA?F7f!&uN_qaAd#M57+gS9z<bBJ2optc>qTgnB`l)gcAqNO@W!UtyHYx-NYhK491a?;BA5s4Nn6gpq_opRHz98=dy|#lY|vDtN}#*NWHnd9*>eS63`AIFCw+K0|b&kHH{7qiGzgOutl`I|{jB(FQ=c1~S{u)HH*qn?0iVJECMa4-W92^c~OL!kd=(>$eE&+&=aY@5MJjE}>xwTocbPF|kjm-pVP)Y`3Ai?tA6w`8aL(F2XqF8B>@w!u6<FZDT+oJ9CkQNjKw8sQpta$(vH=${l!-XX>3JRT%Pr0hO-s?2eQ{d_jSxST(~VZUE2@OIv_kN2(a+<iF<np;YWcjk2rps9ci92prL`|5Hj2gm;)-NBd;54ip9aT$5Y|=Bh@>V90#Z_n!{N<!i)-iXDpljEr5L=4CGLv@+MtrQ^%6V8>wDw0l3jl3=qbQ<$)DIfOiMcZIMIr6n-p!M+p^HXRoB)>S5m|6IGQM_P^+Xm~11C^_UYo)9<*N*`L{0k8<wB(>G_a>a25qTx~jTZ_gfL@2#-G}bQhJ(h8==^keQZm$Pl9r=qHSo590TK}^JNNuI66^Z)QO|4}qNqH{0b)YZNlX?8(1tW%|O=jy-{fb0VbNF_|z^`LOzn4P`==E%2s&bk*fcuX*FnQsSb(_5IGnZwz#AnN!Agif_o{Ta#3wi+7PoR?X4D>x1%V;-hBiQm<u)htXFx*qTu#M_lV|{P2frnnjB_lo%At+@`P@9_S!)IV2DeSKkY57EWqiKiM=YW8;u$fXx04`LtQ#4G3)&R1lkGWSkryyl4O#c;Of@)I56pu$&?D3NU3xr)0q>=gLO(sWPi270tEi`f;cGOCTI7=2L0b{!^LV8nMY<2m?(En$6k`Y*k6Jbjxjb<+d+V=s#`yRK}>3H+gF|`?GxS=#@XN2^VuP%4XdaEp5WvEMOS*t}~4>z5&n~bl?h7-22AC;SxZ{&{c`fLGJnt#SVXPz9Fxvx7Wyr^^(RLktqc(`1&@PhD=e&`?`29F5$+>nMhM;XwahS%@v3zYWfN;>$qA48?Cp?fF*vB)8I$&r92qE-gWDHf0BgU(IdwR;OT@|8M!EY-Gygm@Db%|yjZ^><YmimDNrXJ>Imi~a$Pslt=TCK^*M#)2GjGWs{gkOFgY!>>VQB%JdZ)wc=e`hY=7R!>0T#HBP1pq}irN(Xf*PndEce~hutFuv3XNS4kyf~%YdMgqR&VExjS&K&t{cY4a|!BOo(^fU61J}43zt*OO%L3MWvGgj{~@}oah;@x0|^$e4Tu~Hx!5#uAudoQwUe&{ydFIZLef9#V@1@)uvwE()<U%oo5W~_QNt^EBJE0K6NSi9)bM{`5Q0fE9iDaX-Wgy3I?O0&8+*+($NtRfZyRvx&jXSf6zaN#_X#iy*3;k7B@28;x0*_Iq@%yG~6*HnsqrEDt0u;Q&85JWtnEuT*2mf$A;`eAf7e}KTPtr!m{b`EdJ!JGp9oA}fw{WBJc!xo0@#N$XSD@#5#BQoe+aZ-yWd^k#|u4}hsT-gBl$KSY4U~VaPK_&4>9l*-#Pn(kYQbLiaJo$FbqN=NlQj|yBuY}hy+YQXmzPOpmDv^{P9^P1%hOEulV%u`sNG)I8pqK2vVs0bA@pbl}{s|j=H#r*kXCSmC0nof~le!?|LO!=qxL4Nwas;YiHVIR|bif4SszUYRw#@TCi?}jelN0KjNK7vDju9A~WP&Vzz<Q^+e~{2{s}<npdo}!c_CDySVZtY2MP2h03u0ss=oXOc@WL0XEm|J&+X)iREm|znux>ow(<1X#Ye-x;Oy@;+dPp#toORD=Z^#SOJls1*WigJvq6@w}+`?I`j0AkErYikp_)GJY68#><+HWY%Tt9pHKo{-}kaG>}c8(S$eSZ>%1iVoI`8fcMx8rn8ic86ZiDYCKo~Fn8@G!7!L9a*LvisS6aUAXww{JQ88n@?ZWi^u1=9r0uh})PImqz@-I8a3O2;Vb+%^?tX8B^q{m~nm+U7^<4Jl$I+2S8592Za-i<zT_uHkDCBx+mInEq05e)`;k4xe=?L0|dO~xe|`e$pdmS@BxPAIo{z|$GqDhHu_D=oq7X+u_2(us3QNnsB!~&!GDM8264V2Kbm;Mts!QxT%`=bv^E0DwZVFT!m2TUr0Q~=a}_Q9$($-6sK*uOoa+PlMS-k&sglN4@xMt=Xc%zP>WB)3-ES3-UPZ$GK4JLfdoi<Y9RUAQjt53IC0TgK#N8PZV)2w`YEAbkn5?*g<Nb?V7plY&1gQ~a4;0Cgu4Ns0iu!0Za1F7xr;tPL!+qW{G$7}XX}cmVbIk)XBpahQ4`5@%H5>s(YjxhU54j^%32vS%i-gR!Qq22z?=6M$6eOWgs}M=yHlys_yJYKGk0cg&0IWFuC0tJI1Hoj$GN=qwRG<ez8hapIw(deYdKQMtCaW0#=sFMKLx#WBfEgb?Nkb`};I*)s3I)9=OKAULo>EaMvip&dIaZ;=FW_+DZc=xMmd_L0XLZ5F^&h7|CaqT1Vsx#h8;Z2-I*`!J-AbPRWDYx{C)Oe=doBV8fli8&7`lJVx>(%6{(%{K{<zv;^hYfU)l^~Osv)K(y~c(R&xU}{C`(CH*XKEGNxas!H0Cuup*f7kCF%zCQY@DHI+jp^7Ub3J9f;!_-jpZ<c&;=Pv=V+lKN!2qR6G}~@zPWOKpS-XvE-__iD&uQL-K;3&Xx`>0Ibnhpa!{d1IAEz`{-tZB$Ax+HEy#ql45Sz^pD`BB-tG6;|%$5_$W4PbS6WQ<H4~yf&z+3$-&a~382rD^s+ima?Ks-=|$0uu5D=bQ(D6;J8$^{bDT&{Rl^VgTNCW9UYj)Lo~kgDdRYCtWhw{7H3=wci9o!g;lkT93pyUaW#ZBHe;FRP`t0TZJ7XN60z47)JdAlmK*|C6EJBp_p#uOUyInB}@$<e`WK#hoNZW^DO2Qy)<C&HEzRy~6{k4o5lS5&<7x3sgf|;G!0Us)S;kZgRk)XMgBo6UjPOvM`O}$AjV-p|6X-&}aIOV^2?i=U4&Db|}sMdfc5LROtS>12sJST`@G{ua>rgI;W&jQtmGAWRCg)%O(oZq@Ar|yoMk7y)y{Af2A4zsgMhzoE6nH6U*wrhb2=72SO63pxsni+jq#b26L)+Nn6$WPz28<}N?Otmx^Lt`T}0_q8x9zF}}0L~3Cl||K{Wp&7(vxB<JQxRrp(6~K>P*Lnu%#;5Vi%TKAwf}1S`SxusDy<^@jKUI0jd$vZ$->RUcNw#WvS}anaq32Jc_dqXybM<RciWt)82s&u&9|9%QO-5t*|5F}qLtX(m{eIz%=TzSZYcjA{(zW2)Q1s$zVXPw!M~fblGm6~1^udctEVS5tC8(~r%qn+(O7E^h5xxIXFM({*FyRMyO|0<lWA)flKaWAw$Dv`^0ANlD>fJ|Y&<cZwe3~k^ScS}=aKt;(3!ORsmMI{w&JDUf*c_J28uUp)YA#<%qaB;Z#!HKxBK9ZjQ!6F6{Q6Sl^1+sygZ40xc=^TcYq2PMLslhP8`fY_nL1>KgolbzolG2j;V*hT1Th8*;ew=n9QC!a>kG|%(RGZJ)t3(4!LBT4|K=`{unTe7sPTlOB=v~4GbgThZ(|O@Hw&50b=FCf?0W(OxQd>W3Gy~zXO|!5gCu6H|)Rz5@~?aUf8o2Gq0r|@?{XX;c6Qx!~0FPgU~ymV0vwCO)ZrM#}NW8eOL}Zeb&pX-YDrukEg67w=HdY96)SP2du4>Jd)Dws-5Tu$VW-EnZ-@=;mAg4TL?@^uT(ZY-&7v`KPd{0`T@^%X(y1o-x+hjC~KJG4NyAIQL}mnFD&>OKaYoo=Na;Zj9}Zu12UPql6swJ+4HAxVkz7b(*s@niUX$}3!1>K(iy;!;|mQ^3fV+9mD+RZ(s4%~RN(`hs@V;l_Iz%~c3P`-y0;FbJYJGWQ~VO642zN|NMYuaqa@Tx0k(FrH2}9d{QswZ95o$@0-Qe3?*J}vssT}*Oif$6C>Mb6|Hupx0m|M|N-1R`xs9X1rc3{Ssf4Hir2wJ;{!_yEUjIhPY#sondS4U{ReN=JGZz5)@n_TyQw0tR+tyP7D%<-h*lXghR2ZdkG8P_U4XW1{qv$FZd_IM>mP=)=&Uvd&R)dVlb*uif&qT$7>eke+Y^V$JPKB$NQIO@6Od$-z)Yd5c0-z9($w)4PuO)i2RF&yPQL8~$`!`Kdx{~(^&qy5v1H;9~?Nt(ebe!1h#nE==J`ew^pPM#1`r_(M9y(K5GBVx1_nFcXm6yvR2*g30Nd)vvoAGQ|+h`(@W81knQ?B&hZ+b-Ctgq|bm{x!1r}k-_bdl#msht_$n$HYNru1VX5a_fM9tReIK1w2TnsU!9eP`RnDyDmDHeneg_mMR6LW)RSowmcTC7&P(dWbb~$WOk$e<RMnk>9{cvf@5d<0u-Zi<?%eeS*HrSkHYcgLhntd5)s%fzxku2K2t@bUVIxym%44Zpb#QHAc7fhmWgyZD~2iwbot3>%TY0_wBI0nMA@DJBDleq&kN^`+8_&x_N0>9f$t30Rn`CivX6uY_cAq#fmMoSiit3iJybGY08Zt*b~7Xcs1--5@p0uhRWITu@=QQ{3^79;%$dVFS!yFfpQMQo1>EZH)k&5E91Cn@_EOa+_l)sU^w6i#@%~*^lv7~90No!-=8hDu^y#5Z~M0f{QA|VH^uaaF!;HI;R#vq>RVHtw}`d9B(*m3*756CjWg-~-})pHY&Sff{>;?>?rf&D+Fj}Ssl7Sq`%-(-yTLcCuqd<EPOF7g@M^Z={#^RZ^6E^2fW0#4eGj1&s#9u2oUQ(z64Di+^@bSJeXHwXX5+-j-!IeBvpEBacjw?>beD+F*LNq@0*`R0gnMo_pa6p)01ONV#f0*?TryVz1QEdxv>?is7%NCDaU&pxI57$o01ScvARqw+w~g}y9rhN7ILzWFj}DJ8o|kUd&OdkWn?|*GXq?A{+||KSriU_!+K*^?9kjP}#_oqFY*q`7eMa9-Q3wZyILaJ>spDS}2^mccaG7v60hSIB8o0>%_tv55Ecl3RjC$$7E<W(g>p04vd0M9^#GPj`7lS4gxXgeTLf|UC7UIekb81jY_8$>)M7+z=H*Glb-iOt;=njHycGiN*v&L~awhp+F9HYP`{n=iL&J44wVpJHrPR6DuH3%Bla%VLQY|rUJLcYL+$>ZIrtOe^vw2G>2n*A2K{axC47akHE&foo@v}|}M3uhLCz-xfC@q#?e-GPhg`U0=<<NAC)4Nhr4CCk4TBQeYKLgfG*D^EgAf3GP6dT|D`j{}7S3qglrZvwf~zAvg<HCSrQ`%x;qicjGbtES!wt~%mKEiDwHOpFXmw~#WaNfW0l%Lwtge+%PJ6pMPl8WZ$Gq43-o71kBl9`WlB>Z3W>sV1}QVajOxFy@_0P>K%HtKe7&kbf6A*fW4Gqq}CV7U?^|_UJ*RsigS6-^xT$QT^=b!xzzXqowwQhJVf&C|(Z9NPAgUN?mGMr%Dp??h@$0oslXv$g#n8VnaVlVkv+tzKBHGpGJA4O&Vwnwyqo6%~rW9(J>)3u{a!OOzyU(&(0;)F?xhWI6w18Dqg}6f@x-~5QPyTzBA6+253)uZ|0BwcC2NPI1MvgNzbs_e@H8IN)K5kT}YffwMS$$#v;9fc(rvU{23ji=cqDJiD%=i7Wyy{a}Xphx^NZIpTlYsxdzZas|mR-p>P8Oek4|G5Rq4JBd)R%8?O-;GzRpbu(ZI_ug!Wx@OnRi8MMb37tMK=9lmk!{|AoyrQFr<HIGJ8oI52uX6he@mz8-NL8hrmWEGc`eVJ1k|H@p6*D>Xagv)=Qdaw@qHy8CP#{cM#7Ya4ks?m}`|4^KL4z-9_b)F;_Ac?NIF@pt&DN0t0+vX9Ove_2JDt=mO!6WFx<O&2?*`AX^0}eg`N0~wHH;d0^8X1G9m*b{=z`@qGAs|7R8{sR)qWu!8Gr2>5dH9%Q_F`u7qx=SDm0cQls_c1#jTC8k-817M3V<cj%))cZMfSthdb(X7CXG4~*#hgK<liq%kn|mOg5RKzBgF>~ndsL;XK4Mv{5_K-%hiQ+D1k2l^&PN9ugzWRizq<W4=|Z_yi`JtR+1>^Z67i&l3gH#L6^GXZI(t;5v?Nsm85UIsR^-A7{I#gcnfjWLk4{k3nKS?Uy{$2chxR+nF5W$5hcP|LDrq|8Fg9bZWP2bpZ1dxpxDp5eRYeXiaPmCQm1M4DqI?D71pvXu_KtZfj~pIvNU|!$93uN)dq|zVN#TTVaTdMoh09>Ppkj!)E&wqjcEEuw~hl~H37oMg*6?`+ABqKzfZI+`r(lib_`EO&tJ=f<g^dLK9d#wO;uqo6d~l+hzb7}A6a*go(b}MO+Axvo<fL#$_z0ept#*E(HJZz*^LYjacSq*Rp?gAO^14Kc^HX#&&Rh=O}ufcpncJ7xb`+r!kD1(YL+7a`D9F3b-|?Y=T@XyET#6~zxs%du)dLSy)ohinNNlbyeYh<l$T-2Yk&x|zRm=+6Yjj)9eJRoWR8u~Dn_Ep>FYRJCNJL56at|oQhc3>a<dXfn_Lkd5c~vHxVD6trqIX^^0UkdGnY`-10$^g)U+5>^B@D)Vz4KCzLI8R=?BT;0sb9F{EflEd*(50iH2OnYB5LDX43^}m$pzoTY!}y7%dcKF?A8*0#0-Y6i)KhZNRMeO@No*5p(A+;AlD&?9_n>NdHD`ePMpo$>xVqdDqY$E%!ya*`pa=I93slD=4h;P0S|U&6Ra#@aH$gUTDH3F$X&}vn^4@Sw7lfYkG7tCQHQor&)#_a_KtuEhR~{xC);_s_c?SU$`uWtG$sxytl1DpaO2aA@>zJEvzu5)44}$`$@d7Hg+B!#~SSJhbd6H81b-hNBoIpv3CUSS<;-Gc*4&MSy{?ox^EpfvK>Y!9eat1nYozblijM`c#RDYH-bv6;a-p4_^Bb?X={g0gDWFW`L@tScpCv-tD%kW!nar4=`7&j4Eb1YUTkcMYZIvD=LH*<AlONYdRe*hF_3xe%9U*ap}z<+Mn#6QlQ>mtcyjp^=rN`dYLchdGu(UT-R>C1l{h)XXd@}j7~y_u^4M4qdU1{9UCFuB2sQAj(Km~KV$KS;kb?IF#=#<CX=Zs4Xl^#3y_C|V(U+3M9N`HSY+1f-W?lAcUpJ|72`qs2fTX5fCdp09DowBe$}FO59;+ct7)L=RD`Z_0*0>JVo}-TwSa~qf&UeivmuoLwk!cHpTVt3YH5wgERK28yV|`)pW!IKUsZe|HnX{<~BHRVO<)eXFep@D`$<Bwsm&`0$LfFF#SbbDS@OC|6!uxaXj1Lvvh~fJq`v1DvzzU`681V^na4DtXd>Q&1u!_hYSXP`xwafEgbKah5(1m$&9o3f&jI3e2Q=kQqc_t{OpIe3kAjrt=MVO_AQe~vWO%vD-aEjlOK;!&GTb>-sSN$U^<_%HcGTkax*X7tWI0JpzQPYVg=xuO{{lkJ|XLtmC1>ADRlk;BW@tewM98pSzRlgtATny`$k1nl+Ydcw$naWGRS~25)ef$<BC64zAZCFtc!<MyvZ$Crh62Mf4-v;dw>###UKSe|$KvyH#aT}egi}^88vP}H)0yv&X*auHOPwl!!owxF>WYslI0M%2D^VyA%M~$}my}sg)14KsB^<G;$Few_(a>{>+8T3e$BR?pQud76%dgqNZh4>?KhD>m7Nr69MBDZcr+x0+-mk@69mBp`TFT~Et+1n+Zg^83%^ijU~JchYn1|9oNz<!Iq5d}ROFTP7IGV{s}NL+X1sDYHLZ_wL73>k8cf>i2ydA$6gCbF>Pwz5;f90R1zyi5lRk>sbr01-T<MVZNgZ@M36N>)m~hLW0%qpZPzu_}y97?(kvQ~hDM6u!nSV*rH`HN-x%1^jw0S9aO~z+gXU0C;U{V}tc{T%)gR)@(pn8{aSNWW3u9(YJrUF=Hmj-lWRJrcMdEH%zV^UKwDRRdCF~!Qkb#sEFQ|L|9<Uy9LyWfrObC45I}|2IiLl`R+K1q>L<WT2~Aqa;Rq=pJfgS;R!oA|M?muK+XSG*hS~4ls!%T8N|3U47-dFEq5#355upjZ6aScj9ygLod5*s!X@N!p>U0Q!)Ao}%Zg=xkvg|_<_~IRl3vXXw;>mE8^5Dt0o-0cIhuLp+m{6b2N$0Z3Bdj!Jkvo#ssLl!WHRE&HBm0=i6raI5nzK(AVZX7<MEr0`t%>Cs<#!k?2;w^g6+lz1$NDE)ixad{(UQFJ09qPn?0#z$IBK3GV0x)B`AzP`t6EFE3~Ih&?RKhcyAXR_W-zdmn7ht`Wm1i3j}2enJfd)dt~7`0A@wLtNIuEjkwcA1~s|6Qw#u8%UA_tRg_`WOHHv0^N>%;1q!UiYfZXR45;|Iig}y|NG+V|K39HH`XN)E-SG`PH|?6^>$&4l<Z3&}je2CK;`5`FnwoqTyW0yyYYt|EeAP4gPdg+@Zpyx_nxU|i!G4r<Hhym=ZQGPIydk~@@EV}N-wchOr>*&{*ihZaUF2OY*wF-rA*TxSX3d2Iq;CO$Duwnz?`asoBofh)gT-V`vfj=W-QL-^LbYubvsw%$LIviLg=com2&M=v&*j0K+p-D0oS4)j8f$nWqaxT43T-SXs+;r3%^BGuD=7D}EV>xCnggFjWP1ELjE)MvtS0taNI|lU=)BYJYE0->#>GOw-j~&V2m-4cKz}IwS!&<(uNa<X!xP%e%gsME-j3GN;>vs19-G_yDu1rjTLm1*wZ+aooU$^Oa?Da^cac`K<Kk23GiCUg1=>`CG;)kt5|@Co)0No;s!o?KQ~_f4jftDch)i=urdN=J@+`=GW%Gzfyj{zy39L{rc(MGlK}?DxbSR4Bm35fWZ7q6F9}AgfRRq=?G7HyQZDP3QszMr48d=}>!AwvbP(ti2ls9D7-GyN5rW4KAy%mU9Nn6BWS(1*`w-Y=+-^B?4xi#xn3sUN1t!{g`Lkjd3>XPsaQTDRhOG(nM^|@fL=2ZC~(+_@R!P`RN4B!B80`o**YDEznuCd=+>^^(vM6U$@O-CuNK~RbnQH;)wao1lnl2D6#fp*0A0aH73R_KgeGSRBuT*AIK(*lHeD4)csC+q21HoZyx&IB(Fb~hFwc`Ow@W*u{eO}O9yMX9P~m;e9nNi4V7Q{s4nq;H`lJeK$W9xO~R*Y);7sZjQL3tmuQ`p+**RUzec6QsEddRvFQ%<0g;ak($3GI&af>oaH;h`!wDU_;*kzgH!c0m!N*^wQ=h6rq$YyAj63GUa68CKar!_a&uboMf$(sj|x93m^u{uzb;rM_qNOtqp+|hTX{DEot!28@1HUG2HB9bk`L{DNU{sbQx&qv8fBMrbRP^`@9tjOwU=$Rf=MMD+f<_oH>FY1)W{3s<fKqUF;B*QSnUP{eHJIUebECTIt)%ExuhyB0`>m5*Gqn*v1piAk@S0d4T}N+ute@<S^9ib;SVZGvknSObTVEA2qZe&~*OIX`8?nZjD-IwPdraZ5N_ZU3XXHVSOsUtZf(q<YH1*+qgH_^P%oXxc8A<VTX=0*Z1ZX0Tfu32X}aKQnhQ)m27{5S4o0Qqn>+EXSKT>)@v-#;lC}Mp~)jy9LL{t5k^vr_Ju3gmW>$A;btI_J{IZ|igpbR@gxRuxw&N*G_T244%G7LHxlbEXB$>N8i?8cghsF^(CRCq@U^SXZj}hCd_867AogKiTj&#XfbX4zIPA^l>TA$02W}(j#}l}wvus}ca!CN_u9z4%AEO6SR~V)bjWXdU_Ld03Of64%lV0yXID_Z9oG%n3Q27*8!4z)&b#S-4Q(%=PpmMHpwOebenlQF0JmgU-Rbu2$jD|3E1RdYjtjyrlt|O?8vaPEk&s6%hyinVU33|*3C~SvJN18d`bi3~YY%!;rs}!MVHl%y*We}_FSIIHL5K0q!qlr|LkhP-=MVe43D<@BqS~U#(n5I~w$kSkyq#$U4)!VLFrRU%7>4XFj@%{&y-xCg=fp*QfPnz=;fozhu#^l_=Qgk+-?_2Sdh??kjZ)q~$+q!xdpuF!48q!exrb0ceF9}W{nA1l^hyl5UMEf|?1o+HTDdIU|1(T!9%l$g<a&H=d%=~N-pZkIYmM`V$#%P;R-R}G3!mJIT4NC3rKOT!hx3K{#*{!>~J1y0w!Z#@=*ZGoq<m3f~f2E<pk{pJW91ed>{r|35@*~e;UiNo@$SGf*ao%yl8(iIHJP{+8&7wtJi%h4MliAwJqoNmo-FC0drm9gE+^kVx2=uC&qG2=Dn!iy?Q(DL(s!)*OA|43|DbN+y^t6C~Ww8&(Oaz6CQo+p7lqr6cU<Hc<#2S)S&3(3hs)3VmYL0jx?(GZ>If%F+FEE1x{sPuJT-Xwt+QpH;>H{j~x0wNck+_#68b5(uxZ?@r{?lhyeUqyHcc?Fz(=s4$D14FlV3LTBJkrWQ=RJ5;u~`G>@@_a9M?nniI;iAqJvAqO5-O-mH|U~uv95*R*WmL$W_Fk->-qkjnJ;?Pv`PCNNT$x@C)A=e??an+=azI(`FtWhlFex7U9Csgt7rq1=S_U{h`fI=-?;mSdBF&@w_q0dMq0%7wcUgRZN77}$1s&*B31X-UA96W$zTqu6!MSyd-YNVQZeXK=G#@<w>^Q}!d@t*2aAU?p;ATjUAA}uTYGa546?{`f+(S)MHk8fxT!T3%V0`fVuH@$%aCD4!%T<+laFOzvvDsIgnHW;Lu?#)se2Q~Ajf04{K5<)RCB4|zFxVb;(hBZppiM~(4|e(irMmu>k--qPbd53ciSg$KO|HT?&LVNGK^Hl?1(85HTtN6FqvaY6-WW6C<<E^_26}~YZXT;ojr&U{dIt?NeA7q)WS^P`0OF|@mBtIA!*ts4#vd>FfV+W%WIgqTw|=?Cn@oWV%?Nb<fa-<xyRN3R%C$GvV-@cPt2cli;+w}Q)a#4IJ~vZT{AlB^<7~Q?OeSDZ<B6hU68u>%GpfI>enG7vv6HgNcgX;($lGR<59@UY}-HYCAiRu?1GLmrq|eEsik-Jc2*9(P8SFy99mZ5h5bG9Z9nJ4edz40V*+e~-NPN@C7bUKqCR{Q5qZ==>g`ZN!vgK4i*}~-5lb)uoJo(37xoxBflTB;ilKDZyIcw^;J<l#ZFNAwr||kCosiOV+7>|hYpOE$^X_cE#?<}<PySaqkByN1hHmPJ7Mq&r`LIzBk3e}j=X)AN7~HNrVtxlwnXUG_poU#uzKKU{@}9KY1}}caXr?GXmXVQ<1oY&c8bkt1d6T7TaO;oZSVUqa9~VpwL^8*s0eO3N&A@=jBCh5h0r)QsJ-O_v1G%ugH;a6KqQGXU)qcoEoWur_V=$4*mYW4uO?gAE^{BrPXhz<t>fq)Lc<0ScZ8=b8_Z1P#fQ9QS_r8eM!>Wxb$j$wsasJ*sk08@iDZzTNU}sU(cj230L94@wWDNlyc&daH{($lFjeaH^wb|J4B{OiiVLl~*6j49!@%yHe;A0U#zTyjaYFL<=pqJqBZmQwMOMQ|3#EO1vOjTT6@g~=Xf?g+&Q<P9XpC8SnMBNTpLrL41@OTTKONs>ymDjB0tOyDUvI2Fv4c&4>y_&a526d0{!iZs*q$&rLX6EuF*c|P@CpUIXeOH!*C@ER*)veH8cZGX(wGUt^QMf@9j`AWv$zpaoiMs3Uf&rl*52==*p!4)&uZ=UTs8nVSS*gN<;wfD0<R@Ij;;Iw$;~BTq4qVvShpM+G8@}qlI|bVIG}0HjxvZeprsmtd5k5;m!<sD2i8p(VDnj*MO5LCu1yzc{S~FxEe_~pH`wpe{W`rr>mARYuB=~=5ZV7;g%#;1S8xbS0;s8b^R_7NfGr~Peu&IG$SPD3Cy*UkFeEd+@Q{@HtzN|4lLI4`()|UdCizbeC6PpkvfPe?o5mx`5^TnXT>;-5?z%}mewrk_}PVg#QJy$%&Oy!;%i@IP}<h%6z+<;5IL`!DYRiRvR;ghEB5~;9l8=vs>;DH@hwlG|0^i=)frU%E8iq@OEhr*pwcd=@ptQf86o)fJ7mB>d)cNt?5S!JxM&kfe@5F67@#fnaYPk;|T#8ibVR^ySLeZ^!H+82MsT#-|J6gSlLAcrHt^8X^nb}NdRbeT5aYuYWtKJ<!6PVBV;Aa||uOW9HhEEM5zFfpO9R*}&rB5#+M{X6Rx<NM3L_kSAA)h8j5$5o@h8Zg<13VL~FCC+dQQ=vNe`UvKSd6U};J+Uh$)c1;%1p&!o*g1k16EsR9y{s9<|9`4H{+q>+SN?Po-PKa)fj^m>d%CC7G`862F{<^cQd>N!wCnjyYlZ__4PdaNC}u%`m*`TI=*_JROI0)3NGYc6stWRlJMJDtB<wXX;tEGn$o%H)k;<H6We?k&rl(>Ew2OPZ4w)+({?0@8N0^O3U`(eQ;GiJDs@?9>G-yiQaRS@9&(QH`9wcNx(o&D`$9xU3PAG#18j&Y$QyS<=3aw!K9Rmrjoh=~1+pHL>vU7A>LJ1s62(hz6Y+)Y=*yjL@M;EGnPa8(t(vaG_>OuQF*A$;3%6Kquu*!+x=LN_)vOCTV=Wc%J(!!{vuaPM)Ln!R`gx-_k4ttfoflw%2u6?ONZhyEQQdfIi%<31C#jV{>_2C?CA92W#s^ngHSp>liMA$yeNu$dVd?;rcUlR1zY?`h;f!oUUpOh+GHVR?H*078~7}SP6PJHvltc?$RLEqr^);~|4u5E;Ry_Y25Q6HFoD#7JS{nn8~tpVbb;LSlG8YGuzikj$2|DbsAQc|iCt{f@DQeZ~hJB27mVO9QHIe-LE-DH~DN-=miMX9`{zxVO6uPbmbG!BlyfV8&Px7eq*YAuQ323>L<GV@D&i8Ix6yOMb=dbPohFN|ts@67Eahn9XG_g^w9d9$)0Oap=^x)}*TF~sf;<j6SOg%KZfZzSmn+xTygq7kB_S~mJv&}X<#Wiq-AMG$bJMT*>^NqB!fcoK^{;tX3y;;-~qah)Ye7H#SZDZ7?*&m=aAFRc<u8-5{x0gsh~iW`JZ10QaN*4|(;xMRR~p=mgz%DWEqWO<qXRkj-fGX@^b+t(9qSxiJa#cE_aWR>~&uhXB9Ixp=X+r^!K&=7IzGw2nzj}%>q_eicEi9wgNwVM*gz|Li=lS8$hdSjHg8S#F<L~+E!cb$3eB?HG`=bt}nn3a*|B5)Gk7VR`QF=7)&mjRIeks#ugH13XMS8gnZ2l(8)52sz+DuskuYuJwezsBBCFcpcJ4m|5QABNLM$?7u_(r3Kw)?t4;E6fN}qaC*WYMakn)h~l%X6Pvlw=T#{8rCB46+pZVwMHSVXP`SM6=K8DjpEAi__0|;j1y>-s^_<CHNty;TbqK8jp)S=aME-$S1qpFlV2Na7niz1Ww%K9c&W|z6;{wLI#?BtYKaTzcg6L>M+pNJsEF4VT>eeAsPhJVrvGjgQ9AKZAKk12M+NL_CZ#8_zd-_)iB8T>%LYTdASscp3^sBQ<ybYIkc@5g=t3Uup|Z}N7PZ3s_}P1V5{pS<WuV+s%_+GDL5iVv_pP$#@=#gtx@BlC-e2`e0FYG#HX*4OGSx{0?FfpL+Z|BK%5OP2e%?cZ%sJ+hanhSL>fsEQ_Vd6P2MzcsO3$|4YZrOujKL(1qH)f&vmC*#4+vQ*2n0Q(y1wo)n6aNDYL>E9hgkW<w4)HdMI{*F4GS?t?9s}l9AU4q1J5`E(5u-R-51$4%D859UbzDVAO46)L3X_zWb16}M9HL^i9*$`r9~KTh-9za^(ylMi`ehYl!~K2jHIQc@d_kLZ|v}{^sQP2-n%m51+eO4Hlhsn*ZS8Qo}Q3(^{)5Wt3p7?o!I!*_M&%q=G7f;<|WZB>_MgKC=rf^CXG(`^|yQWG&N4U51NuD+%d2Z2;W88f_h%%f?+|DzXx1V311b#dh`cIF~HM+LJwSzmm!W2O642MW7ySO1|#_Pj_DVM905s`DSGFEqz+zSkk-dASib3Y+1m^ZGVg%bVg-Xtlqi|UKj5{aTpj>faC2a~!`q^Wu0)wg2oOi|?U>Z$kI-R@o&2xIqL->g{&|VSn*4ui6jVzv!p_`F&Ar1ct}&gqkC7R%MBSilMnuOe(ip-s69HhRNXyDZN+Bs>`DM=3SB&M1E@?{1gGO&8eF9w@kLs6U)Hs@<9AI0u(S2ZQRv<;@6Dlbn?L9Ephjm?5FI_ME#t?8cw_F;7L^s7u3lUCMqqHOGPb7LWmAa-vLL6#Tj}v4<nL-OZMjSuCj!E#yzb#NRa~|x?4Ffc=7?uM|{2V{bWYDGdB+e*}ysm1^T8lECT4qKdXReRrdacaK%=Kv!tP-LVqKRnJrdHiK?g*^hA?TFF+YuPU>k8m66qZhNBFWdaNijvm37R%*?Xq*l_7LRwQ2rb5nj^WPwJ&T=w(N|!yO;?_-b|>d1Y3q255@9mAi$`9Axi`-!{Wv3VD9xGwFRb40sDHzY5nSLgP9DsB9RnnDyN6M5{I<X31GxVB^6sq_lFudYZ<-W1mC|k$3xOwtPNR$1WgrDl;$gSDG9h&Iio~K3JK(v0(`sKPk{!*!fR2FC?<z!w{H2>C=2G~Qon%)L<Iz}eic|5zgC`{AM9ro<T91L7gg&s*^S+nsIc6Q(G*7FNmoK{1X|v}zN-=gxCA~7iP+L<oh@;obgR={$N=$BnTY7p|89fFg{S7o5T-LmJ)#(Iyz^gCq@m6E-%Dn!Mg~{BQzz%_MKDdlEY~w)|9#rUSSAZX1*-A@67-A8Id&i#`~P!-aJfLnA(c!rjGlF=ab3!ke9FJZQ+V80_Cvj!%&UR@mGOog?3(2+H3i|KugFJF4iCsopWMib{GFVtvF3pRrsr=RS#=TbopB<+aVNV>4X6kX-ijddB6^)EjSD1{C9iibM(;etvLxRw9Ad8E3`Ihzm==c<BZlOL^0Df%z_l0^Nz27evLSeq{N+IKS#eMHou|`^-#FRJxi9Xg&3_o4W#~MQW^4lndsWCtr?s9s`buhCFNVk29|VwBg}xu!d-&e?D!>Wo$03y(EbHVi{#u;t^Q16JFzQrNrxfxNpBZwj6F=`wsGp+Xm35JpxnDPZwn0t0P+51!v??plm#%y?Sx8dYE%zD*W4dW~t`*3^ylFbLm5r#TJiX`Qi`sO4kLKPogcMW=EfxG*{be9dsrg;OcLT@*(P3cCpE`I1CZ&Nw&@YqIK}>3sXKhob2{S}F`!r+Ul9`eiV6nE1`8hujkMdeg|3_Q$dMVoClkru`X;rIeW><+0RVYi-CfygyVwhAVn|c18*@*y=%wz2>dvyEZv9blU0NlN;F5gut+q0}eR-+OkP_e+iKVu9dSA_%o5_`W+!iKn7V-n=EP6anpnpw56&?RUCJ<92JZ0(;#@{WXsILgs@968bT?S!pd>am>_wrUNl>+CL>Zb7H@N_t3|4R!pUbzc{;cI*_W`1*=c<Xfux{(JvB-?O=CQ2|#OftYB2kS%`+@M-NEY#?%hx3P!J@*+&rfV+_A@a3j;0fR#2gW#Vy6~4<b;q7gXdWB}YF(oanUO+(bIveqyMU|0@LJK7RR{~6JvAvze(PX)zqSTx6RG>De)B)u(=9^wn32Pdy&y1Vh#(FCfaQn1PYC=}5GThIGCjT14-%437eLL=&WTZ_l&-WO;W)jQ>4kSTy5e(qk_V+YzO8Qi3VN33qRJapTP8U50XOD9AXE}VYA7Hcd0S#%jg2O6XUy?25m*0AJHb4s9F>t$c+<WdK%kc<6Z9z(W0uNoU8z?gPC45?er5%>GW|8mP=M!u+K{*)2+6YU%Irn~!?|3&0G(NXx9K51&P#AL<WlC`hNR6zP-EJw8`@a47Hptvc?qmYVgpRY=0%+P|Ec1xTLuAEhQhK-3o7Y=;C{PJ!lr}n%e1_gR!yv`Oxj8k`<gY%S#JA;mH_7QfO4l2leUp{_q9sZ(?EooGjjJ-QjD9<)GNlpUJA*|R47^Wh!rCN*g*;3USaRd7!zz^8=Q{+<9c;Q3+ci#i$iT}cPXFxtq=`f!{5vUgV8?@maqSQVctfb?G+~E&LrCFly0#;POOzS5V8bg@$)1yt6%pcRPL?6W=c1w^nYaM*!k?j~y1&xSQ)9aIGR+Wej;T&b781k>DyvOA_;$_*;K{6R%ClnDL&DlE2WF?hnADt9Qap$e&Sfqfk?x}xGN}IE+dt1oq&~qc@@2|>9lXd*QJNCfk|et|g2uhX|4f{8vJahhN31<j->;~jy8;ynL$5(=&>1Je?D>3-lk{r86I(iv0W?`t<xKGwVq~%>h#JxYfjHIBCRnKP??Jjbi$FRXVHOZk+=(Gl+!6A)+%794Y&J=VfnSJ?xvqjeU!QZmdBC`r`;%wg+>e_b>5K^wZo)W658AE?&?0&k=3<mJ6h!3DDucSSlzWpXKK%`%W;;8y6;*}b$!wQ*GQIvQv#NZ_Dx!u1G?Bg(*32&cAY>SZ{YM0lpY*kPyMHm_8C8LFDQy^GH_;e1-d{yQc@MaQ49oAQ<>r)TlRD*(a@_{8Q1UNV72g>#;+@C2HD661*gj~K$861N>Kh$U?m)sSlD)_{`<oT@#NnYY9IfLQ;o+{D2ADkgN%I6XYY@H`Tw!}By|>y3@&K7cP2*5-<~qzOP0EUufH}r9ouP(mC?#w1D~V?Y)^SZSBf+A`7q4Bm-=DSS9<jul9UQ@ec)-JzDL@w!n`JE7Q8?p<6?~Z`D$V_@wYPG4#T`)r5^8peI~m3Hmg-$PY&M2%0W8!K4OS#B*2dHTI%m3$<oZ7`$Ghih!sJ>eIdFW`Zk@O1>`I!w>5BIK@!h2U&LJo0c^8KRaGcCa&pz~({OP*vk9AKt`<DcQ%am_Q4s_2FAs;;J4=V%Wa47DD(??hr4w}CRiFoY}5tG2jD0$CVJ{!}~o?g|@KL-D?KSYRnqX3(j^}+=G7F~>z6R-|9&wlM+6Q|fd2{_6DM>o1<RPaA#!hj1NncehFrX-zH+7961Azc4)<1HH}d?p{IHvMpMs}?W{2DOTnp9*`R#AF8)OC%(0#VynTv>&IWwg_oX65E;G9#i!CSx|fH!9={*q;WMJ;}6RFP2HOAZ*syhDV2m?m|LagJW!w$g7g!J^wJZgOH=mSrhC>ld+wS<Gb`Whd!Fl-k!`bTGtyzRuka_45=f}j<ET+yK^P*sjKs-z-r#2hZgct^t;gzh7G@pi#5hGYlIyZp!lO-}(k;L}(_CD_Yz=0OYA5UA_=6*@q@dmNsSbeKeexduqE0z7MIN9!sxa7fgpP$9LD?9#H((*I``vqm+S5A5U4mcoM@&6UR*7d9lEA&##3Q5~;N(?8-)#KHcNM5q;(iy8*1h!-DHR3LkX)%y$?~1mmB_(gjhL1ZtGi|#SbQ8qx*4vSt3x(1cvLb!J*HF2a1*5j62)WL9vG%D)s5>4*)mD);PADqJHreHtj>!7y6t4nCD7}x4y@&jSdewcgz<QxBvb?(eFK`XOdv%7aoZgH|Np<6Y8#qUJhj<jBdxx|DT5XPHR95fwV`^#(EC~D`Cdm_{V^zIsw(xc1aERnnPf`oO-VWeKM4V<0##801OoB_)&Ugf9#Ey)$CMal6!?r={UH|!Fd)#-u=YVHsvt-_rS+QEypt9OjYHvd643WJ%4jT<(^(Ar=|9?Ndk{#ot&p@T%J|(CfeAefhkdOo#mL!gCKRk(k*oQ2w+%(7BkjkstNXZm?@iCKd8(7?K>telD^vDlB+0y$y^JNC$@?SCPS0Up3G=Vfcd>|K(xx2tvFWu{g&VC46W3SPQ5di(4Bk|;lC=C4D%#v7(#oq~mKORCO35%r<DOF4SlO>1Vr68yCk#u<kSy!645SJQQKmM(pv_88X=+&-j_fz9IrsY%3{5c%Q_(2de8gajEqg#1h4FwqARVAX;@_kPG!7?ir_<4}GK&Pu6Y_4O@p#RvPMqb~e~*r+g<w0tAX|s$`M!0^)+&a{(4H^tRns(!=0crK)A;Z}{~%BX<jL^&xPN0`n0U`;oZaumea=tDHo;%HDFd@JdJI@D_O!j5WPIm;*Yl6!KEwf)HhA@j;81A6180I1DQH2g%LUuZYDCF!fO?C^Bb+K3Q!-q~$L8TWK18Eo3OJDQfcSvGM+c3wBK&QZhfscoXGkKJrw9PUqJdaGIy{aJwGFxE65^Z}M26Spq-F_7Xy(|2D8aGeN_MwfJwv<`w!h6RnzkE;BYs>wd2&+8WWtIxk;7Y%CL(e#!ixw49De>><KWo$q*t9Pt3sXP03?*?T&4za*0fzcC}9UsJ;l5&**JN7kaxcRRNT5YOVgon(krWv4_5DJTS_B7=mo2G?yDpE*bX2R!$x38L9!wzSg;?m!y;sa`_@8Vl4ORD{Zi>WVY3LE2lh!MkB5lgTDJ0wlDTq1NhkIBP?EITweB!~x$K*&u6(?)$s}SQDv#6$20McdHdr(a@ETK+<kL-cg!<T44(7GZ6BwbKT}>hn9rL2`Df`3yfyVh@)Cc28bXFJ5Tl&+>XVO$iAWmp7na40AB<VFJG!8duzmoJIi+SvV0I@)n7utr=l|CgljB^uAuNt|K&9n=0yKUPRg*F7Y?QMB`&}0dr_x2P{B{t_lm#dHadUHk)$;m2&lNNawY?tVMJW#=wO2~IY$#tsboKznY5qZhxY@p4xrp;5MnpAI4`sqvS>xp{MHX#Y+I79CER68~4^dXt2luY7(kchn4NdU^X3#>Qy73Ey^IG{0B?Az+IdE+t(8Qo{|jN6-&93I#S%wC)Kd>Vf(drocMY{xadV`s`DM-YZEYJ8ACuH4q=nl?TfnEgy9nq|??YKO)jiN1E92=WQXFic~bIIhRxXh&5&pw5DX=!{T*{E@DVKHk-{qWq+$Er&+`ljbv;F5}~@GmTQZC9lsi?bzyY_VWqZw`1>P?KxGwn8d!R5Emsb8csq?&!1mxi3<tjLCM@0@JTr_$P>Pvbd}x>F-qtw-mvF{p_MKg$VHOw|Dlj})$!)4H&@d1V0`^1Q>B~Er0I+aJ^V`5R2CF((K2E|!K}`DEs@eytFL%lM9O0EfCwwIS4*-ryILo_Pga=)?#$NXlOQtUP$g+4Y^q#H?_TTV+3i+e(FGa2(B4mll|japD|K)4tV}qU5W2}vI)~Zp?v67)Ib&otbT=`I%d%{tyeNo9IA8@SwZz)jpA&92eC;d3W7y77KPjcO9pz3bBi!9qhd#=EhTgf_2i11UV??Tq^TDRv>z%}H3g)%UDL^QJu*c4un;Ast|92PUtBoi_A?Yu&Pw1`zxyzQUDrOwI4=T8!p+fIh0|po}#@E`?{mqVE+lyoOgOM>!2cDnNv^P}cW5^jxQi8MMtmgHS6j6rT4KpftBNL;uZzz;Wi^*DcXW3NWmDZi0(I*(p;8!~bxzRE0boY*sCFanZnoVgRc~#MGEj5td^Efw+3V3fmpEEk4C#!O5$ODo}leTOO^VCy5zob)uAbImfzdGt<*;(9PtpiU^V%!TzFoC7CnkjI*fn?z|%LzS%S;ZJt*bYYUzAR3GgZ4L}?3Mbx$<D261<B=P$|)yTO9*{N_~w(d#0cp@o_qjtfCvQ)2yG=crBRVK1bFTL5g-#_(>ywC7Ext=bfchFu@A)yMhSU)Oh2o$ENjoQEc4)Va_q+!tHR-MDp-iKujzcpM}_>4MaSswBxLy9f;_p_*OLe7M2ASI8T)8am6R4&lSJ!Hvfkrip|Nl-BU;Y_vqgt+M!EB{{<0s*i&<*0(jx7q%+#rmh1r#5k?b?cMo!#vJlL$NMI2J?m82%xW;I->dJqe1u!`4qcb)bXf6<DMlF3CM#g0(f^YT}y$&b5NF-$c@6sjo-M8O7hQ%#lML{Cm4oivmX7|iQRr$TDRd2!`Y?GH(P_#^u)K_c3ae-Ft8%!F|sSkV$;FfgGEhItB$zFin8hP|6SAP$9v<3cO~+zY|LFf8<uiyY>x-6~evAg?4vPI?#13m3AuFW6~be+FC}rcV#tA3Ep>O*e)`;Xd7_VuWMqzpE!oCVCl{)&)D_06=;Ujwt#^dg8=_GkQE02HXv87)w&I{0imy6eYjsk(H(xiYZ9ZyR8HY>arx_6a=kkXec(Qz4(tn;1c53kcT%_KZ;=h!}9t?os-oG31=8H52q5S<hhsO00aqxFaQ)55eUTbXgC@VXIYMj{q#VG&`1&l3*+W+aTJ;2NCsvUkc2oOKrk>EXb1q1YHg@F=qA#>CbR0NqBPhJtWK~BbOg%rJgRMBg#5(G<CgpZeiA)ri=5GD#RzQzk53z|Hnqg-<C?Q2ZYde63xn+=$kikrTj^El-<`i3o&p58_NKm>XE9JzEu`-qpEQ<jpo-hpTKfA^D{O2E6etk9>Q|T?wybN~@nyQu0Kmp12}%Ft=KO_)p-T6_9_55i$-M1lxG1}nsH*iypKUBPti{)wiUV2#Cl0s;MxqtV8ClFP*;h-kYtWo^)6AO~tNe}&Ve{ajVIs?G=SlC*kvTG+{?ncCtQ=KVw1S5ih-G?F0lxPb3M|EeL+DZ<w)ev=HFK?@m&UrGXnDT|m1tt3heD8JL%5E*!E)M&+{gIjDdmvT&}bDmcHY4fXxUDOg)?;$GkQ!`MyheYv6@psH@y9mR;s)}m_u#KHnejhVakCcysN2z|EjjI^r1gO)+zA49F*RKAEp#oR)PNwP}Eis@}VI3Hf_SHDF5)|RG&UlqJt8uIxK)>_ng(T0lc%d0RtjjbWYyu`3+M`Z@AOpJYdYP4aPdh)8mT}gRi#30`qs&^pKx}#6SenIZgSig5AzXP=F-7|BYdex3m3*Vnk27ru?uv;&{q3;3b#iWW1KWOeV0p;Jzy@?G857#!Rj33m?E4v^4J40bkhSCBL_Id0Y<u28X&*FF*AcKldRVs$dK8Et?BK-otCv%MhiUkwwf!XEDqD`CNGtVO9O429euQBSrpY%`e(plgn<Vu51>yKEfG~PAo|nJ8jFJ=VBwqQTOCgK=Jng-J6rWqwB9N08@wUg0BegH>x~TTyMBIY`6bB<MXBw3@4dBuP(L81@juD%C<_IXA1>PLbX;%h7~k&k^Qpcw}c@93WCANb>p_hNB|QOS<ZbNpRhiit`~YE1OP3QcG73<n(rp+1k4+tTFS$g4=a&N@GG}{kt?rKK_X6*8_+A%3*3AFhx(gF!G9U_yjjE`tRt!b#JUgKX6rK@57pL-EUIkrb)UDzsK9XIU{pn|W0b!IL@vR`Aqo=S(!)Eh6B}QlbWh`^#{ANI%ki3yG~A<ZRVg{C$bt?s_i>1Q4fW}rQdrwu6@WHU`sp#6V>%++T~d8ojayr>^J7%`lLgIg&p@Cak`##qn>PEUh5xZ|I^_@tLhQqDbMdSmQj&1E>Ecs*G(?60xYMy~;*^YC{c&}izlm8M<jl3F<(#{!ZeJWNHCSvS%Wpya4ujMfQKU^gdANfS5_6T4GTQqp7OAU&PIuW<?K83b%Q!Uv?|e#gc^*%SB=b2q|AF3vNFVB_GKi~4$-y@zzb;xDpvFa&%J1!IqGkEf>4+tjT}1G?NjZ9ew!Xvp1X48vxEiW>N(u4s^(7EBcsF#g8XVR?Fk%pL*6flnE@bICgtOIpK-~ZjAd`Pb5C%Vfv_<?;A6BT`%?OWEGmR5>icE*e))V$I3<qkE_jCgkd8QAcx#AR>I1luE#C+z^JA>NnnoNr8l{Y%59b?gwd}za1@)e1X@6mzF_)jn!NEReJL9Ax9LKPsbLWj$blhHHF<<2K(!&REU5@0jl^A9jA0k*OfnykXLUj7#@bVN|HRO)B}<*qhDAjHJgaXqe<O6983yPZ8i9~PlEsInMjl-R$sqI=4qiBo_TKs~f8l{><IpxH_>(~CG>_qFVUv<UbmkS{wXAlKu_h*A*P6c~ytJ3r3O6p^NlSQLxnbL}%D;bCacAmJSp-9ybf8o3;RZW6SB2D7pn6%r`46K9@>5qaIvSbpD}oZ&LFxrUJ&3ySd~4S1ZVY+|bmG#fAwp%@OZs5_8Boc(6Cpu2X$6N33t4lh6lO$tc!-62N~M`nl!kvRoT%Hnp{W8NDJ=}v{S%Q!(xK0B!7mC98b|5THj`PPt<ZsWMc4A1_j&K^ZBG<;3~LnY+ppsD~Nly+}z&sauBuXcO9zi~@_Q!(&-`Cn&`uzyhbnt&t0+?l#$o8s9rarA*o=cA;jS?mUj*#c|2M>sLCik}Fa;Yzc%TQKWj71k>J_+hA`g7}OVVvMj&A2nJ2+DKj>I1&m~Tij$X$-)y;i1!2helN--q}R$Dgb$3^w3;Smte%vRM^}%FCpAO66Ga?r?@oxg@_al%W7@P;Sv4B-yZM}j?wwq$zDfRxP)66*!I_bV;M0O6b$xq#4w69|%W{cF$uK2SmkL+$a^3wQ#5o38%Y@()*)|x$`B>7;;y+w-wfq7>pX5R)JuLBI55H<$YkL?dlIAFlm&Q`<gVtA~%a0Mz-K}RzwulH931L@%)!6e6DvaaS(vu&v%@`sA<~!SrZgI{(r4t8N#>oK9)TmGth-^M57zFYgU@$7HM@pV7t&1MClUZ}pBsl^8|MRc6)gpUZ;|d$`P?<AFS40(zh_BPPApFCv5Qip>M;@MN-E#11m}H4UXa<A%2;Gb&WElEds}NjLU8**HkGlhz`%};mWqYll+Q|VL9I?&cMv<;u?FC*HP4T{wX?Pi%8u5Av&5*bjdQxR<pmL<1&$e0WhWbvgQ8ru05(A?DME$627i&pp-&3@>@mY3Rjk@{Ot_Cx6Q>C7p*uR;u_6Byy>9?(6cyEiO9(&^3+YlD&S)U1bAwV<PR}S#Q|4BZ2RCwMk5iQ`-KQvhb*iIUH{aRQks6C}2ljERl_T|NB=oGt3XI{Fp<s~By?KbSXRj-wn$a{~yd>hsW{I}s<vIXN)S+eiju*BDn8{&<_<c4d%rf*mV)G_v#8rl~FU@&^p{;&6eC)AAxp{cS|>j*52u$1b=G`s|%0SJ)9Ni6dVNMb*Ld;fSO(x{Hay(5wJz(-=oBpgHt23q4GJX&ylE$Ry(#K~|Rk{ETY&&IN>_afZ8(%1Epho~1NF6u5ytiF1KtLPCFi=1obYF(5V9S_xd7>g3GcSVWIrYjPQ6~RT~_3ekUP*e;(N$XYBWq#!3N|DK09xc{L6!1-9&*oK7aEgWTlO<{HBa#ji`#5Dpx~0b7HX$Y6sCOhD%OrZ7xb~fc)`Gk)i9)j#(3?U+H#RhDX>e+2$b-Omol}t)l|)q9{vCXA^2c9dCy7AI>4m*Ar8{U&j)F#Cf#8rjhn2gER&nz{Qy?vcrKZBneklj*gv2`7D<QWIgIj;nRtY9^LZN}eM6A`zMr<xd2X<eQpw)iJ-=V-nilMU%iahW3%*dOK;%4J!8+ipq|2JM*e`r{Z@rD#cD69OcU)Gz9lE?5Emgxae{V8uK&Orf}(nmZ)`5qLeQ*>$CL8nRLKbAR}q;$cS46?9aZ=jpQBmdR&ZHON+cGviGCn;yDkoHogM0xK@J|(9pXLPVk^KNv|n_#<VhSl^<5RD-7Rq+=!Quhna`RIsd@i0WY_s9XFZt3C?s3eeqr^KK9TTdaf)`ID!EDxz#=TDDFQg$1y!^a7>&m}NgBhK1WM)wliJNHlSWiz4z=aW?~qw57Z6D7Iv$(6}=p2?uABu&X~3w4plmYkC0s6}90Z~ypW!8n#`UtdufQZATDN%U{7=Sz9HGyyPfs6;t{HNRZaTvq0tdg`%(E%5KpiGoXF97`QMMmFH@19=-pyzeP?qM%2~PV8oNdX+8hQ&uDHr1C1T$&h*a@ZmoK#<;|jKrr?;L>e(Vj}2~8o;VbRuoE$pJ|L=-g6wn*I_1qmF`zBj4Q~6BFnf*OszkeWXqVaP(ZHFnB){mA=OF*2;IBc2qBsdu#f`-eNS79*9F_M{7j^R(L9$tQ-#bfZQm4(q^w+*2O$<pK*-^rcIArzLRn=n#jXOvaDBWZ0X5hS}+~)i~U=}GM7QS5-EvaPUqkRdfU5(7NVlgWG1_JlR6nCFbxb2$`Ttqud0Dh-#M_|-TlKab$Ky%vtP&fNAyBJ5cl8^E-iFLN<6_*v_6jHf?9yxfn7zV2%rHz4<yoTfj?U)|mTM(LMX`=oZ*9P3`W1^VaisiE(V9PrA+!nK<!%$;WHQr8LDMQkP%4k-XYiH}Dc_<Zag~5R0a_jIo^_i+SgfMT?L{!R%=L~GgCMiQ9Iy=Qqe2P~uRPSDUwa!_FBLs*j+eVS@J0LQB5~CwSC6uIQ0wdJnIOESs<J6w>*(nb7>pW;bsM#N$eTCt))@qn}CMkPxgkxjb%Se;FoNKUbA>Mt1djE01qGqU6ehfFBmb7z;x*Re^o|C7U{X?8W<s1F|AZav1sbt>a3x{-TB4>;jud-S2%=)7&f5kC7cEV61`_?BhGPU&s94NydFAvf2p>jtT!bi(2VBZTm(5l#_4<Kw;2;@)THRkH%=Fov9vuz7+{~3@$tO4V^#2t5@G-6U1J0ho`>u<Jks;xB<P>aTgGyuQ~#a`iCgF60{_dFC<&xvR~dA*Ms`=@jk(@&N2pu*p2E}r@s3j=!=`W1DBGMRz3jEVrlyP%$wf1e`SqA+EXih2Tg(OD9t$27iX?|xrCQH)m54+jJ97LePHQ-N_4Ky9XH*G2`}zSU$_RY$&}=gA9C8m_ad>^Ve3q?ztJP-*0avSSQZ)O<gIAD(t_(i`CwA)*Sxa5UcZ)2h=FOe=2>c417C+*rGmCo$^v-QiH}B8_kAdNTYJX3YZ!dbJGH%$#8X1BiVA2(F8I#{b0%02te905c;RiG?E5bn96FXbc@XMY5CM6nO0nJ6>DVXF~UVnkZFZ7F8d(0SXNSO-+FaIJ$W^GX!J_1n4wR2P{iWOn_`PSy>3rmnyckpATuSN{q+qqowPSsA=M{nrXI{2Rc6@O|#RfrSCu<8w=6eMyQ}w9w~M;79LuL3wj&fMidRR!Z^f=>O;p09w<SUQovx-@#}(`SN6TidA9<s#0$>oI#BzLFqZPbZ^g!!KdkhF_KF9^?xs~g0Q==3gDn6ry#w;DGstgMcr@J5E6o4NS%5it_!&gMUf5HUNTCGG@PKAfd0ix7*sokTo$p~Jr#>FaDSUDxFhmjL5&!{}1q+C>^@pMVFamUz>(^Ok{A--WhYK^w-_jf9AUycpL4vFME{<LoQ~3d_?}7+r$!&8Mwz#5LaJPx#p}z4ZnR7ud3Nqpk%H&RvPv*_iEoGjImNw#YKNEy5v#EWXrJQ2Hv!i&!(USYzYogM_GY-klpoa&nOVy>^=okTs60IFPbtiE^$Y$3#9~z4kM_GoHQ=%vw*X-?DG}==L>alroxE<8{Ex|~Jx_F^JM!7dbRRm)>L;jK|2qsd^6$*IR;?9(73@ii5YV-xu9Tzxr@SzRsLUbkdp}0$<`IwC!P*^7g?neWYpE`<G+1Zg5F3xI+K}sujLR>B<DQJ>Ay=;}@3a^M<byhd82E(cma$Lkg8+|(qlNv=zy)phviZO%-EhdP$i*s_ekM2yq4dvpK$5sl_O3!r%A<}2ex5Tbiq^K3~st~6rU4HV2Or-b$n?`%|Y2vb=hdYBqPhOx93f6%h^97tCwQ@9kL5d7+XZ|hr2wG=31wJtJ^xuj3L+d>ncSp)YWm(=q%=Lw~op(8c|5d^zM?>M2{lXj|G<MNINTxb$r6Sh!COm<5|JXeQ<#pAh2kqkEgOM8q+UBlLfDFeyJ<L}#`^Tj0^}l^~3p!{A-aH+V>qygp9}RY&LLl@!+OHf;Avc$IJRu?wYiHV+?5Rstj+Z?_S*U_(W}1)$Iz%}@c+Vi9lOmdhLWH+ttfuuS-wrFs@cQy!o2-!|xA`mlza3MMOZOPmsMz=b*vaq-8?Dp=czNeKgPLCE<bOF`?Sc4=^H0z{1$yN1od(E4D;_P~!e18Zzc*7`5v(X3_nVd%%WC`Y{>gwvIG6t*AbFb00HPc68rP^@)<LGRP^F9#+U?`rnev>RSn*?>;u{Op>gGiY#?gjT`iQ*NjT~Xck6k1P@a+Zp?b}W$=y{u0{nyYycz^5>?uVgI+BCvk4gfHAMdxedD60-d;z3$SOtpSyBJJ7+Gj6XBRu;nX8#s2hrI|7Gvk2!A_S5`cMaXCm@MBT^2U*HtLv@WRD^Q|!(6=5wS1X8sR7Bx{>J3KV*{eB*Mjh#P>%Y~uN_TsoSCC)IZriqbK|##R#zto>u@_gzO8REzqn5o<bbKGrCAG_*!atEHj#5lBc*A@pvchkOMLdnt7Z_D_@H8lVE!l0m0ozQgg!i{#Jcx7&9UsZ+>GlBqNTLyQZ!+zC=|l{N^yzZn6o$pR>Y0wo11?ji`H(H=Y&O8@>PWTA{e-3NsKw>$qQ;Ux<Ee>gN1x0H{3x8du$)1nr5{WA;y6QoGi&7oy{q;GP%CoFnuwaV7%gfgUiP=x`g_?Z;A*CE-yIRC!z_gxq&)UG$TD=lBQ~cD0J26NsQ~U%Im~-n&-<q8;<Y*P1*3xdn}jOgD@Ys3l<ab_Dhk=hcM5Vqx4LmQIc=tXzVV>~A@t<bI+b%9WVdM+S!JPj<DQt^)?{Vo5yj(t)?}Y=zM2IK$4&I4HS@9GIuo5hKM{DBUp}TIDU_*o(*lP;ao@F%d&@mB28Sk#&}_b5WRY74ILP&C0|Jtpadm?D%U5{j-&EOF$hS~+a&feT;UKFIQ$g9mHswL21C=3C!Aw^h&FHrv8)g1Dev%A&I}X~I;a7*VDIVVE?3|AbTeYleA?+LfMS&CuIg)r&WeJD#IMnPqSU=AZ#)B_8aA&YSU~)x8c;|@=vVNoa$!!#OU?=TC;BFZdwTBE<h0A^!o3au3a3~OzL>w_nHQ%_v-V6jcyCJXX=z$N_%^6*%=dpthy2HUXW{7VF9D6ymNvucKbRGy4@cudSHF0p3Bdjq6gAq5ojW6(v1%o8529K5wTal;V73yxiv2O>ese*uXC`zB@B{)@6q-UdH-Cb-DarOgmdsmMj!vRmMvaMU9eItUE^#5M%ynpOTX@a>+ifhh#Gy1-#wc{P+C7vQ8#0=69Ur_dEo}lAmVm4>*KKbbo2<@~|s`c^MCODZx)WJWC*yFRr*gUeXR04G}Bd^arx^VK}mb=|)xf2T>8El370Uz0BIGgn}5ak*RsFFD=1c$LQtJny->{tXyLjQ48<b1_!Xn8PF22&~TUS1TkGuiLA40V$7;UtIJ<ul>dka2Eb?-!{+6DE$qJ0yJWTk28hlK8R>n8lkU2M;N!K@ps98O(Cc2K638luQlflMiV@I&T~qHg&m_0Zr8J7EXpT%79W;^sSXIqyp{z#v0Ngzr=b(qLJT;`{%f>qr^beZKxfSzr_g|zJ5~dt4{GW?rZxdsDj}y;V!H03Ta22@@PzSIFePsYMBuy^tifI@akaeeg)VaD18v_d_;>A{C5fHj=M#l71rRh+mBD)*7&M1zz$j8CV45Wk~)f&iz_mRq3%Qkkc=ys$v<GBqrqxQMx1MPYgefxn8c$f9_E*eVY#;OE^%DESrATN!%3zS=ZjY@HMaxd6@4I1Ij6de85R%@c=-YStRyHdIHcyyDc~ay)?~TFgs*maSx5NmDZ!a0<{_M4<Ic&v83?>ZRwAf>5zX-YyFPrk(hmfROO-6!*?xY_yKxdD{S>v>o;w<3I+M84heCsA+5g{#nPR3lI_g6idE3?8dP-K9B`pxr^6-V@AZHZ}(*YGoO<HH>_I0m996Jy3E8{0E$i~1wNkHT}k9*d24cJL##%Q%J<#SX$AZrJD#+R~|SywGYS)G>;PO-^ry{ycO`!=!hj{gd$r1UaA!hRrgwQ!M6I$XZoN)E&UNOa#se6bgTSq(VIFd=9zN(WDi#wC9|T-HZ0h}&--GavzBu&o8wj}_YZ?E~Soc*U~}f;ff^{@v>wtxkeutTZC!Mx)gnkro!Jvn&u5w2A$teWtXni7`FEtgIe4f21T}UhTV_-E_a=4bevOe_2a3l-cm%dZ-{V<<hTs1w~x|&BOhcwsJDm@>=8r%3xbX|3Fz(uF9Ei78a&Kd@Y|HgCCL&e(qV2PQD2|87^!6O$K51Lr*3+gpV@Uf^Z`7ybvF#Bi{j4!B1(j-(h=6L=1$AU6jM=O50j3>1@C2gH6|S&0MzKj4;;ubix+iWa54)a9)gxKNEyA!o@c_EIX;bkmWAXH>yP&IOL#qAJMLNMG2Hw2QsCwrVNjH{vii}0K4Fw24PS_aV4hWgEoK`63%4cmgYx3>sBlRxtuREst*2c52_51l!ztO$qynjFEW%XN1u!aNO)|6jDXGiMgzhe>!GP3-0pzis8g^mjk{>cGSh0cIt+_bjOO*0#!6Eo?a^W4@;Fi!MNu)6y!4lm{uxP0S5`vu0P|xr#A5`o&gQHrW~nZD`hZCa*Id!pQHOa_>Peu)xpm@#V2=<w*X{CN=2wcKbml-Co*YN5B1avd*fe>XbsDtFd#>olBc(uA8=z!NV7d9HZFqMiISomCLw%riH{g`%)Ly8)8^i?OhrBo`Ac}O5K^y%D9x}PaCq+4NkKZ?&o#UUvE=`CQaV^ZboO!^nB-5Ec!j^F9Jj#oxUObg4u$P-fv_Yt?MCQbWr8N)jll4cwNvdlOM-i@0Ryh;j{K@=tZbqs`ZHkzHqC1Gd4jT4wD(?~0)j_%1+$y{LJ1W=p)Uxv8KNzxa9*ig1Z6KIibtVI7FWfqV+=jBKHE5FW#q<otw9IPQ;TpHvr&+X8O%44p#tfjBS2pOr69_0iHlaag&_Xp@tQ*nu#*0s5{eH&o8UEbvqkgT<<-!#bxxlXNfcs-o-amY>xn?q#?}xX|7D#1lEQ~im39ZpZQc($96M5JPt@zrUJ@6lh&PlZ+&?w=Ygj0NUJO1<Si@2Tn+&}Et@xhu*lJDP4JYyr`bgrLVei%3`bO6FaiY#{UnF@pj3@GbOf3cH5+U*c&#w~&sS>M)ja06QmSW2t8cO^~WHvpqpOX3WX3K!Cy`^Q(^bTuc;SdakFl`KC??{kZ|$i_7aKEYw51I`PXAiayvFo2<42%Kz4oXu|Q>_~Bzx5t^{gZstH2VZ28Pgvz<FAL`+!B7`mfRen{1UWUt($^k|dsM&yE#X4|gp)hjsp&$qq=*fs=}dSH#y8~HbDt<aojHsezkG-{Zd7hLEDpn$&X3Ue6OhnGz2y>+$DE@l9Ty7;$O2xG{i!~=631FbSRDwdxK*5dqzMt4Ux*VaC@Z_D0UvT9K~bU8VwEeXkQnWDK&v>>!q)A8x>_1qC5EB3w+`T`dMxVcFM!!{XGx%_9)pT*jo?Ks$-pON`<=-D-~phPiGfAXWWx!emz-)O2jT+k%xg)uSL{sf5k#eNn}Eq6iC_~CXi9hCZKtxu3MhC7hq3`1n+lFWOYkTTsj^Xc%m^*9Y9^mdpp(SQ$DF0Cl4a2$aW7LuBu^?>+TB2eSQ)!e)Y_LE;h|Xe9#R6xwS5!0L71Y~CNG~5Lp<VCc)(~P$dN4Swn#R-egCw$27oSsRT`}=uw4p+*HTSjAB<d7!I%O>pDJ61;zaTyh@7VfjjUqgo3<NqU+aTMmCkp-+{SRj4&YLdrzGWDnZanO6OPCku8<m-E^e(|(?MQ?24AB$fJT)<pkAZGA3ErKj;r<);lRQU-U6aXL@kQkoS;q4fwC_+#n2DdmevHg)-OlK9y%lc_aJt4;g)omKS5<Rv6+~ZqRt+Pg5iCk5fHMlPYJ6}?h=Gq%|hH)o7`juKq-9Go$G=OSAN^_v@51=Am|s(rGU2a-{CRBO<rH*q-Uqkxyhn+hp?Sy7k;~dZH0V;m~#a~_ZzJD57|XQa}|^>gBJ31*%A0IE`DNV=`(^#GMGbG1`&(JmxXP`bxK~Jg6Ckdapp+wgmv$8SczTds9%Usgt{dg8R7{;M?SHJ{HS|r(&bwfK*)<D^b+4cbXvr=$&lpMII9@Q;~a0#!VUOJPTxS)HlZS_DbnrrWHw`AC_yWTN0v9Bg6>(tqqf|9Z?B&qbX#!O*BLPS^M<MBSX)qd@)GuWpg|<&E6=MKCf=<${9VW|+(Z96W^rZ}YICzR<9?TRs3KqQe=l@y6wMqNZ|!{PTErxkEb*RAe?#~*t+O-JQ2|r39Sa^*o*@&sh8~^e1hK<*VL4U`dV<=J>OAuK(CeS{oe7dUm}9KGDW8gDJC2V3{l}|VO0^FsnghoD)wOY&<Y7DWLTWt-NpSR0A<nqHL_yyfPAk8FqtRzymhSj+Ehmo;Do)4*C^mcn?7ZV38`FBEjqQFI#^uBx32Wq#bpgGBmD=0_`^3BT!5DODQ&v!c@Ns-K=6(Y<EO_@x{rC`0lmp2iXS%-n-(LlW2oR4P^ZLhf#2Y9S!BK9t8b<WlVpO|kx2S`pL}&x#gjku3k>t8sge*2ZFMaF#y&v&Mnf|xSX8?D&M-xjuj+HmUOGCz@3LJioN{Eu+_2`BYMW8rV?*c-dROPm`v2~XDJDi|6=s>}3`W5UOPi7<T^KARoG&^V_Kk}&qXgCh~>LKwN-nyphsyBt}?to#`X+#7cfqGuou(N`3F_aZ2$t1i-@o`;{;~yoJAK0Q--Ino!$4RtpUMf<_CZ1zBsu8~-u6AkOZ7`kZLVKRlocUIZm$sPKYuA2E`8Flp4Gw2A<0j9OZSssY#|+8#bnIMWL1#|GOkuXVu<9<z+Re^AMn8gE#HE1THkVOGN8k2#%y}3Pl%3f*H$m*R)MjF*2;`U>X+ts9UYyN*d|`||B)>QQwc)WDp7B?+?X!M<2(k=oTu4Glw$Uf6(1DV9QH&TTz*N%l=)$@%Z(QD&h|T61X?Zv>@^6EN4}}I}zc+F<=z-!ON%gJdTl=NWr|cC@{TM$UYp<@V6AQV5*Yu}vEGo5z^O_Qmop9RDURif1eJN9+L@ulYD2||7zo+DdeRJSCes&pDLN8!$JL6>D$aof*teEbV*XaUu(9o#q!xNIF^qHIms8~QGs!JsCIyp6i$)BTtThIxXOjO5Y@+wfYj(64M&}-7h{D>L6{4^ODo4}J-7uQ|A`oD!hO7%LpX=HHnh69^eMUpUSX7uE}ZY@$4X32MwldVI7H;WpV%E)2W2W%_COa}ifPS{AU|Ng5`&-1!BlYbY7R!>u-wziT>k(xXY?{GE!gyzw28;b%GcllW0%#b8MldxNU7g*BTF*qiD(RtGZ<kp&%_UH>xAB~!`ej2Kyi*tA;rnQ@O@eZ)9m`4`^#lz*rtv5DXS?0RzCfL@~IAuB<5GGyKG~=D;KIW=hO9x<rVA+Xio?ZVg>XI5K+i!Sa1`i}H-r@OoNE5$OW@B9o<#+iV9(16L6l_yR_?&4HsSGs>wz0OVa8n?vgqerHu_UY`ixn(4V(IgB94Jv3vi0E=;RpREjl<B$c5?gWK$1NHFA;V{&ut0z!#;s&qTR{GZCLG3kqP%!mfjp#jy;tVz9Iz;NdtOSlzsuSP;Mlw|Ik*kBa-{qAo}8SCXCQy2G-F{#yZMT*VH)=ApWQG2aZ8HHP8DsB@0BWaS-yPdjiZ!d4~D79jMd;c@5VCTDWPzrl=B}8Vk%)fEr{<39JMX@?FBg%5kjPHV@Cq>>Lb3n%qk6x+#C&X=2W|6Rmz6weX#+Yu-E`tIt$X`^c?f?+lv|{hO-&oGq_AuXsE|9MqH8X1PT@7gG5ow;@D+9_o2#O+}dmx0hOdI{=mOHTat&X=9oyyFJmUz=3m~<p$6JTkaVRqnLup(qf{*N}J|m*nm_<Cz~k;bRH-CG?Z@rl;qUO&Df}Ay5uqo$qoH`dVAmK#U-<K5=hEHRRGhjzN;kXZjc+<^RKj&Avbh+4(o12@l)TjRy9bIfm_Vf=2%Z|^@ZL}wCQ<3v$K`oxiy=5{1S6e&li3Uq8@j$Q55qMfk{(`ipa=)<<|o&Z$J^@K@M0@Jat^0lo!58h=Ry7@lbdiwo^qoF{prlLkfRQO|}DJ<76dJQOOB1kvwsMUNM043_{fmYm6OS7Vzf)3(&8tu$9r478CNDU<fLB52Y19)(N~yc%h2TZdohC9j0qfg%gKdF`9H0n}i&xsV4CQ)B<pAmX4WEn-Tf__VEUNwMm^ZSqL@-xPgZ_RTbIY@C%ZvOEAr_KPFfiMev@vGTYzWJ>3gTWNv?KhWtm~M-x216(gGpb8C5&wq8<XBA?TMqR-9U%H4+PnQfwSdxBJK4LeP;ZI)%@GC-S%3(O$_2Kngjb12DvVLXI|pkef7dN6E2!u}?~&NYT@2qx`0TLG+#BCZR319$WDuVwluaCXhpEr4=BQ8PDgBu;~wmOp{*xoIp5En7uYLh?v+?Fob<p8J|1r}12e(Tv>_Bp}gw)HG^Sib1`;aht4#hwpoifMz70g7mGbBprosX~8YF9B=nH7?>P>AqJ+(!T0WXt5wSxfx*A~{aVuE!rV8F+NNM>FSg`Z3Szx}AYX>1hWj7AaIKiLB`ZNmfD=ssW)IMh*4o=_Hg<ODpI`SX7rv42v;03PGhyZrn6wXtfr~y1hqt!D_s!<hfbmZ%;^Jrc6KJ||(G&&C>%GNBB)2XQgJMR55iBj4B~3Ov-0HC%Y?-m#d+pj2@vBvTm~dae_&m>?n-Q4rT6U?`F>h4u_%KQ(s2!!Fm+LZcpMuz|ha%d2b3CrY7yA636uBbmG>)4Cm;ZtvrhrQD(4oIop8F`|0nw!9a}i-|m_fX29OpG?$>x+&YW-O-qA(~gk_<oswY^(3+Gz91jGEVvFo20cWPNUr(5PcnijKs6HkLvy2jJJy1QRUs!;+*`D!ETgWGH!0Lh-}`u*dvhWJ97Nh7B_MiKU>?aW9&pp7FQQZkEExZV+0Er-Hd%T_97KHzkv7duwttWx#C4jq=?;6T*Ve{P=}NBAUqoUq0(B8~~}yv7-3JRA>a^??UUOHKIo>73DfE$txG~qyxalMLRRZ(^EDfITy44={skWPJ-U5f!QN8Cv$Ox*Df~ls=7uvHt5X8^IFbYO8lBlC4fTuY|~wk3bs%b!UPeaO(~#b^)<H7g6D8_=%|>HeEYd-gTWL~TcTd_EKs#(#fuVEIybr*t{<OlGw8XIg{+z$-xm6XVKX7Z76DdOj+vE<WUnE*9};d@=~bFYmF}OFX#t8RCv0sc)xT0{M%a`T#Nml6Jp<+?5=HZ3Lw{psA7Z#%P}ww|a%XSwVe`<eHcbd=w(oA)dfY>7ynuJC2}?shPWm?{MayudX-H$Ex_d9=RbxJhp*<Bf2M;+FVpdqtu{UON7X<T_mG7wA*EX21cS6-qQcbuNH9nlVq?6HNYW_pIMC5(xM8SgKcs*(+$J`R1I9HrZW0{D7OAp~Ivwj6BzC*=pA)NAcArfg=zA542HA7SYcpnkkk+2L023Wua*GLaoW?V$H?!+|BAJCikJvUD&v;gOM-S?+25nOFfuv#eHg!+nNBe$aC*>}~T?~p3ELe$>|9(=TeItdA{WPMhAyg#wCy04#jN4Td?DWt<1p~Z!{8RM3Y5i;|COzaUF$o`b>JgWkUP!?aQg*x+fc%jdho*;TBLU?7WO18>0D7qv(<fzXWpEBz8E3>#T637yB36<eCxeh6qKX!(E>lIM&#AUeEkK$A<E{QU!+|kqST&0tc48Sw&W}9q^&)rC&p|_Rfz7i=-NHe-F!3s|wI|%7U?$l7xJgp$a7!P4}DoYJ(RbOi5fP&R_YC+_-5&x~wL!6q}1?a7@t!Bo%K6$Fhrj#zW&J>Z9fd)xe$YS4^Wu^uF>Q>>A$!z+^0R>s`Se~-Q9@FWUeh?A@H%O%lhWP62b;#8k8G<EoXQG3g>NVd5>MQ|>!i!fsA5mvj9?NCkT~m3iu3;t#rw}(SqmINF7;s(x9Bp)`gBLCzlVi#MM3c7#qJ3GJ<NM=~6<;;}Z!>Z0H`RNS+IqQ%Tt5}RlC2sL{_(>SN(~kuMap;uHC&!Km(Ezbi}##^7PGorx{G!ZZxFxE?8rr~GjcWRKO7Aq!B$<gkClOM*-=QtK&x;pA2<-l52nL0<PZqxA_@*b)K|0huW413NHmOop~;6hpWDGtt?}yWa03I(6H7j%R-H`!+ZH9nF#DnL-ou*KQ_Qt|Hj9rW4DTEgem7{BOr5B(*6)<MKkgv$aV$6=$<e`{;FqY^*gU;B7X+X>k}3huv8LMMM#rhar3<$+{`1;YLDx|SCtSZU**OUFF(FIf>o4@|0NE;)=K$sRpsnTAk;xTGPCh>!H*-pzhZf1ro6L*x=Osu^R}_YWvJbIkuZP^{5M)AN24;$pdU8MkqB(VxE5|+Cdvq|G0t#CRodmDIT5HRdMO*FJr9;g~r*3bGdo;u_@#r0BVu_80NglSYk?qcYUhuEZrKf<9S4DU+$9-hj>^vJDh7yI`l80%3vI63eXWYWY{+G84<bO4j3n}35k|pk?%3NSAZ+R)!P-E(t+JO@LrWqDa*BXUt*MzcOjTT(h$0_q2iVXjD8aJTAgd#a(e?%R3k#BtlXODf-A`~Zqt=V4A&_@j8s6$DK46VnrtX&eeD(K?gu~}$u!dh^L%;5$*G#Mu<txD+bbIz<8QK1JY(}fI&-U@7OyUzY*oM=}T?k49OY7SOq0zleS*enpIMzFbez8VXng~VL`SWe|7`>|$h>xze~gCW*C&Q!qaa4S&^V@&K4@_OPsNFJSpOTY~dpd5=y5GTk#_I7=E`teA%J2t#I;w?3v^|%&}5W*Kw??izXK4frVQ~h=Ot!pz64_ylEioJFFn5Ydm2+&>}nU6O24Ol=<c-M+yqmO>|cvfQAfPKg*{$hXz_8-_A38jSYI>+dm$3eRY<MegDH%C-bPr;(Aj|SK?wR<oIm<l!-(`7Q@B~SZ|*Gm#qHog<6s)VuVh@?7v&;OY(Er~G;Y74Ll?sy6?bVMF6l-emDBoQiTkD-fvY4imQaWO@#P%HtHV4al4Ms_*s)rtB-{i;|_A?BCz3ZDb4h}si`7$Rp35r4)!wWRfXuVR>`9;HBm{$6ItT;zgdHxy=8c3wsImHU8}oiqjB37^xdfdu@{p-25U?eifu<algg(s%H96jgxc`6R()3FI6|VkJ-uMxgm|^QP|}I@UlXXj)_V)tE~<-FF&;WmNXWkI}J&gS*bqw5>ccW8w2>je@7+$vZOMTI8^G+!=>Q^}K|uS^<Bg*8x(*1?qOU47l&c_Ck;vp{}2XuicvNfyGwHyWmE1H-^35*9qoP4}@mQj4QjoIr0>wI@U9?ZAF4`G2#GoYo#N>)ChyGTDV<+3K;*}WCCuOi9G>m%2(*WcUL(@o*tkIH0B%=4j1)Hz#fwHvJkKJv0W6BAZ1WEJEl>fm&71ZQf6|>m46FbbYV~Q==^ump3v@(oYZ1XULjJ)%e?DRRYEpTCHg!GqZ3e`V5IYYN_)~UKiP^n<H&!8N4<BXn6YZ2b7lRa6t!ZW3voe%<ii|LHaS`sXPb<_k+Hc+0nNcCQkpg)XakmTGdE$mzAZcebYNW37^6jq7BDooC!|p-YHryvdM_hJ)c6kdJVxh`Yg$RE-F6wA^b&+l%)mgQqZrJk!R7aPYUcOGo{*n#w5r_J*=V)(`^YeZ2kxuFv*Cfdf}0fWe<lU-6}x4agMxqi7NRFHN71l{D_+=;YUo!@NmLtb;PPl`d~<i)D%|j?_yuRhbN%YYQ7K2ZQ&_QUhwYgOsLI@qU^^;X%d^M#wPX(@Hy~aA;XA2VV<>qtHwc-SE~|SKCxg7_%+>`aj^16o@rA*@Z4V+-VXyHmGO_pq)|Yb-@qoG5fAnh6ts@5qP1g8gWOl10r6eMqa)*rWyJKh37EL44lcBP#Csp(MYRbmp$NnslRb*t~o+(~FqGkMZ-T?r?f9EN|#zJ^y1urrd3Z2+^FEhP)&ewCY4Yva6#<^KeW*EPajF4f@!21qq4HP`JG}IWKf!+lMQYsj})eP|&2H425Xtf0Z4i11F<~v`|t58RCE5&!fm*m$&6!Noi7gXZg9VD&_nHE_rSXsr90#J-XKpU16h!468x622t-Plr`J5_TwJl_HpzD|K7%iXL}fXPjpt~#S0a;qL}eD}f+ISvcmD<Gsya6w40H;jPy@fp+OYVsZRbR{l_pSStNVhUwM>>H}Zq|+2n{ka`EPKA~oTa)YnYVgmjtk3V|sxEtEKnBV+8AR3YTNRfoTY8Yd^FOElNM2;bDf4M-D5D4{xVZ-?33)W}FTM~e7|q7_PGST6RdtD?H!Lkv+gxM7_%hQUE)OnW_`mgNy<Vy$xP&q?5Ur=uP#A;^jp^A_btiZNy6(-L%P(!V>e4yrljx9%e)0h_*G~p&2_yzp3dsyWoCOYhgKDdcjHycw3dxdNsFrq%s;wUeDxyQ6yJw;Syx9oEGJX72z<GgT(&6sb_wBE8!t|P^5;=R#Bez{Jowuk!)-m2aQ%Y(AkHOUiRcE-G9k6P|^6EyBA)-uNRmstN5-o9Pxvfx?g=}dgB~0pTbs(E*M(H(};AecgT?pApLlb)+)<x_v!Jsjkh97N<F`_Bt#}S(sgiR$N(&{JI9_ce^O>6`CsYT&4`Y~=ay=Hvj=-Yj|^Q1p<30140Q=H&Q9~h02poyK&0~K5IhBm&N7Vq}tzF3v#H#Py5c|<zP2)C7(kX_oKO(;XEp~uccdZVxETWQTg%vqB7TJeI|;D5D?&MoMf0^x>Phc+N(JmI_aZT#OXo$mu+J<+oO{00jIDTMZk1y0#zd+{DunT!<M3;@s+T#jbGN}&;Ql}45&Dv~Af;)z>hP53L#<%ozTGxP5hLfIwERz5iYszMV@Aur&lQU)kBb;W7vKyYaqm6iJ|g#qP|%s{W!VGyLvP}A5tM7D%arTAbuuRe<#VUU=-=+XM|8GVWx?N7Lj7tS;Z&&V1vAvG&0rObY4#ilcsmL+24V15fS1_(NWMfS30H^2icCeADB-jcZ6{p>9t6Aa&BA|%{dr>M7e-_WbS??nFa#_5w3>7j9G6J^%g6DniQ)g?9<DgFfoy>DJNm6zO&?e$_u%rH=4Yh%g-_+@i+F3>g~|5U&$6>am6FzihZ=#AJkwcrt<g0UU;mBo@Z)GZM40qXq-VQ>;%n(^R3b-B`~{DDF5=3AfrIy1OP1^MogS2v!{7!Rf>;f^ruZfNU}4cuvwkUzCkX^l0!8@`fF%tR&z3eH%U;8O8j1o%m63Th7Gq7Jr%qDz`8L>Yc$?V!=Zs5V7voy%5F3B$rY*!Y}}|IZckga9ciihAmZpnR|!t;mD|F&l)=oN^8tOS>3}<n9qKZ=<iK3=09Dz36nW4pNjJYe_)PFOf3W-o{A~fiMP8mhzlciR6OX54($&=(2`PN(~R1=u`#9U<658{T^`4A%K#e@!6hav8I;)&E4!SFDCoaOp4;lyZD+E-WDY-ye2nzANSFjnbH3?Hc@yq8mqfWEL{iNcd8HZw}0gV)NtcV2$7q~(BK_RTNzc0n+{b~xz8AWpWRU3)}_E9@N6Z|@Re&#@K_sB;*5-|4GDY9_nLJp(0*W)Zvw1nMq_K(9@sBs-Bsqg^d!1lqwZ-wF7if=$IfWzs{vFdqYaF<xU#+EaK_Z4sT$QIa|WqJ$KRf;W{7F(f)$CrXXxJA6IOm2a^`*<E)_V%g<?#Nmb!AHQ-36_nS&<=oAh=&R3{D^NAb&6uR6}KjUX7?KTiP|i{iO2I<BISJ&J8f*^V5ksN+P`rebwx9<!VRu~L3Y7aj<6AMBGnxV7Y*H%Bwllf6_A!L{l1nE1e<DNVk%s3ZCrPE16<7mZg_QS+~}2!W!(c(BGZ!-gcwitv7%l{k_OOJ6vcHk4;;_V;8M_TYM1TC821<<X+1aqdCueryvfDG9SR1(hBY3M(iefxyvMIoY~~cm#YC_afO0RaUA6_VHI++7cDkTmVs_bS$`PevbrO1~w0~(k&y5%$;+HL|j@o(um>Ghbjn3LR?iAhvFpc5p+j1>tjM*t{TfoRKxZ+lEk3TxKd#5wi)1s?sd+nlogI;kVBZ#f&|_5qB=0q1PelXfOOoZ9v#J>flmG%{)_axFmc_~T$fg@WGe_OG%2^9l?XXcnFr~ia}YAoO3(E{=B;58U{W=<pb-I2Q6z7p%(#Nk7j^c&mY(JgHl<L+=O&sV&YB@TZM4_4INz9rU-+Kr=_;wbLGlnOWgvLVV)0GF<%BWzU_l-?YD>~K;5Kf(cLMec839CZTKXdJI~fi|Od%Dk?DE_H-|2-go7(=;A9?lFF#Me@itn=Iy82n88P@~4H*KV-@ILCV>jZ?9;w}T8j&d=bP%ih6r$fz%!bg`EtD9#n<dhtJQpAgVJr#R&Qr|XRRpKMd%#P%n&QB;>wAPVq^o*F7K55{Y1to6fgMLZ0cMN544&73wyTgS@WQo~PuKJb8h`P%Z62|}}FMC3hv~S7nkjL<LiQ+CZOfi#Pm7$^VF#q@%sADj^fM{0Det7X3+BP|>Ye*UsZRjMFta?RNP;!++7>&JTq-~%4l*WjZ>(!e(Q!g*u1ku!s2U-rw@AXpp+cKpNq>!!@+0r+j$Byncu3iF32xJ{-Y;kiq%`Xp^RP^9<dttX~w|X=^7YF~f`97_4aMoW^N>X}2Eax&3D3@@!Ki0w7gMtgAT_2*_aAJA4#ds!pcV=I5QG32MVUC>vEkA-5Z)aY{_7EoK8b&MDmJC}dhHV;rZ)`Ssiigei0=S&F%}HE%NrSr1;nNArFOqGPO7@+M5nPj!06E<_)(1JmU`OeVPTIxU!fcbp*Zi?GN=YRdFajqSK)@4`W7)_kGRkTf)>A-Ur_&53R0bb0!X)uAZiy@0-YhYDT@;^%%NrOsF?ZReyR=tR-t%7wg6$0TxmQ1vz_dZR#V*s11iQdo@ZASZe4p-vC15quP2uE(>VYrwFmfoN*f6{&XeL;SCCh0ttx2$t?@dNbagiu!E<YO{J)-*nU3w#NYv^-L+BN||OLP?m;DwtuFv>-NVB(<#3$(V}7sHt;5^YmliB9J=^W;HFdY0vnfA4sr;Lu3`1`UoG_Rk`{)s*_M7*%|Na6Qh)21G(cVoqs7SvoA2I-vE}qJV=>P7t9Yo{&$VK}mikaGm(n4+@$!90TG_=#4g~6IWScP~Z8ndBq4a#*tzT<b|ehyui98UGaOy>IC|dewQh7D(d}M;my9?f@kx%Y~~t!y^|^YMpRNA4-Hd-+5g~57^Ybv%ZB4sgzhnFcVR_}(;<<>NE^Weaj{8zv(|Uq0%j;V!Lh+)d(>U6op>@;El8Hh9+_)R39F-nJ$MTU$b{vepdgkZnC}<q<_=d`60v5zMQeSWCP>Af<V}_sQD>7lkO_h)!U4F=`wGAlwe=L}rS8{{!D=}E@h%d<;9g`#ApAD+Tn(}htO>Tp_~LQJ3X>AbKu$1wBLR-uw7R_JgkumvZY0V9-cq+&p+r-SR9%MGxO0=m8g%%7Xc7POqY|`ro!tLEQpU)N*T=(g`a1CONsqLkX92-0Ou0$V=LDxnW%<Dz6CRPwqQG<#sBqCMA?iCREqH9==F(GoYubE@Vk}YIgUM`s`4B-4I`g!~3`2ClhsxOGVo#X-cssev$&2ymm*8!sY0CvogT8hLx%l^X=C7lWPKSr!=uW>6fRs7RV+I25cvE=)jFpT>amC)^m@us2@@%ok)*sr0sDd8irUJ8K-6-MUDAPm<6X(Z6>Mz_R>9eJB<GoaUeQ}=0$L(zQX!zJ;`N;O;i3PB@wc_zV^o#(l28ljaCIJ2EHe8kwu9^H<SaEhzBqwT!-=^4_D=joAo6~6)TpzevMc*$7za*)XF}&L-KL(5mU8^}b?x!Uhi8ykF(J#Jwn(5Gv<aWIcd>oRUuAiodDllvO)azsBc+*fhP#CYH1E4-oiz3!3N`k8kU(|~>R)Xr8!Rl3rz>;JIQF6$TjLT#lWno7^QLkU#(<6MImg~2lQw4*P{L(}E9;2wLT?qa2zAPXwzKI%UiVVXx>-VE7nB2F?*3=(*D)?YBXg3y%@y+H>ZAudg`k(x&fOa&8!DCmqpja9zs#nfZRgw$GEya9n8&vO+PM$HYyWrzYLhv*tuM8(lTQsb{8f(UC^DvCF1{rrI$(!);%_Cig7-9pJ&UzTVDu+)6xzv8t^t9f)`tb|fv(AO&$m9PDOo;Nw+2`=EPt-LcLOBN%qA_arTZuBKFtDb}X+sE=fTuVf)lK6|duz4ho_7{ibV|cxuo4Mq5CICKBR-TR_<p<8xqGc@lHwMg@U*S7iIJ#Lwh!k^^@1=p9ABg+9OF}kjGH~j-RZ)N6g-Vl<onAM%&B8N#i)W{i<w2u?BZI0MMTCB8#Uh}aoQsiFeW(b(9dC0EP~}U%^}JlkA{Dl_h>+0+*w;3v6)LE%F>XB?rD;-1>%S&0_L|GR<u<vVRC6e2-$DpG_c;}dY%=>&kM4&)p#E$h%2<A&<$P-e&}s$T2{1J{TgL<Non)4<Iah!4?9>li%W{6e{y83U-!<obO>PuMF1&+)$6XX6y}u#PPR82(mof7UXSJ!pl`YC^mqR=Zy$cWn85+lu`-L;hY??<V_Vr6pZk*{3Xrq!CbYMw#3U8G5Y8N$5=4;8feG!i46)^FL@8hrFKm~oIc*Us;0KPEp+O1|I)}g!Cz366p^LDBPjwB#g4`<LP-)uCDed?({rz#^YC=rB@o0aahSWNbF00UtcErPn#k@O7`9jCVidD2G<-989<VCx3Q@&W`F(0<EN{;+sJ7H<28juBuRq`B>5-SpNLd6nEwk#>m#f)L?;$x`UP7zw|_LdY}p>l2%u1l(r>ywK~b@j#Qx$P)eleq0slg$wQ^QbP?M37cu#&S5%j*BAJI}hT2u)jvZ^`a*z!}SFBK)Q!Fr~|fo$V9~O)$|^*oJz#^B18nQ73ju=1&%?U$O>N)c2|fVIKd@#tSk3b9gSRT#rqH|2!CcQfg}Zh`BJEi&0YoDTkrqY1F*AN)XghqEhp!qMwH}=JIkixY_Ov91h+ee#WqxwMCB8Ev;I0S#_z=6A;>mtSt?6A79)AGhe71Y1g)cBuVvSUTZj^njObu<IJRSqUi_dLoccR^5<`#1C~z-q$=L^a!CO@{A3EZpPS!K6S>Z1GrDOYX;;AHjT0^!#u1s7@Xl9Nx(?;SoUrKnSOX$09jJ(vlq=8r)ZF-YfTUb3RHtcICV8X{m`XPG0Zi9fzWoV)hX+a5Y`H70sTVj1VV=I0n0|m$y7uwVg%7nMH$?y~$u!7GmL9D1;bS8m^2ALWXV>-ll2ijf$RYO0bV)vCVxqO3=?OdWf&31jA%KogCQl7CziVcyn7SalE++thuR1}i{ua~W!)|2<Zhq>))v;m{2!0CD?aAjwFM52Y!vUG#7Uv@HFL^Y}Z8KAyl|CZv3wCE&jDd@Z!bEmWo?^7a~V}uO`LR!_-R<Ja4Fj&ktg5};}od_<Il$!BJ(+x_-0)Utw7d#MPZ9|TP$I?mFbMB&ri0NwV<dG86WZ2JU6=&1QM-1l3%hP-+Ljp?Q&^;U9%kKG&R{U?aRGGEQhnJ1X7`NC3m*+$r{hvSd6798#^ro4&$y{7N)|s^>u8me0apf4qA-G;+fhz+AT&0Hy{;{l<cWdzR`FvdNgNHw*yoq~l^@BWi-<ACKY~ROs833q(mx)hvqx3Y2rf@wY1gFYTlG59BvkXp`4HRLPv1X{c2DJ0RPRZ7@-(r{s_HV+#7Iht?h>#Rs4xbUbgRX1|K@9fNL5PoAmp|sVqk|7^AibGvnC~#1%pxYJtsph~fl6hO`eR;krE3#3eZQp2@C0iF)wW=);0NpyurBx4pZ$`HBx&&v_^*LqTpre=RWK>0&SGN)X!{Uoz0`)F5FKD*M=EJ{R};>92l$@P+x@`9(Y|MJUJ&e^tUnjnKfN}$IYXI1<oF8NL`b&;XcQPy<sV-jXEFc#|B(sb;(jWc>*KJYjj=Ohn2Q-6<W;+AUr0n(Io4KL!`Aq3ZzBkPLd&mj#7Qk*W&{u-p4Iq}nG~j7BF@Tl1Mnq?knHZF>la$Sl+yMhW(w{Zu`<%VTa7V<0r0Y2y8X_OqSrL0sb9nYahP23=FRO2%P`gkcTYPkpCWy)8x)?SJX~C9jZ6%!oOyJfpbEn8MXDSUeanh!T!!HwGHo|2vmSuFqTvhNm@Ani-RR+(h&Bi43xF%M)r5wL@Xpk!C6DdXWL0uYSYzu=QsUBAHRDMj@sG(QFRE426YZG;$D5MKl0$5ljrPJK0G62;PPnWc%c+~I!@1*0vI}`m7&auro9q)PdMPya7nWTR!={e`(b5yPyi0ge9m3G^IVOPI37{-@kBwxaRD2aNM#_R3C9o7`qQpZ{!6ZbZkDM4U^!Odjl;!PfwP7gkKSH#j`qqu+PK^V3j+eS9ZOH9)JlXFzi++Y(!zB3NS<;bcBHwfn{ZaXB;OPLRMNgGXz|>K*Gi-6{0^DE|RT`1=|3&u`Xo*l|fAs|9*te$EDIoPG1e7U0Cki_qKfy;SJ@(ulS4XF7DbDhqc}E%SGs$OAbc<cN20$x<Ay=Rt2M^QBUYrMkXo57)9P7)eb<!%TAar+eT&<&#Q*%WPy5ILbA2MP8Y*|q}3+#d&D`e$|GIaack6XsKh$(MH>=05Uh;~Y}{?=mz@=htwP;l9J;~jMXhY5`65;zx;Y_0HvL+G091a&?nOiUt%PvUE#BV9ZToud?q--H?E4JNjziDjx6&Pk{r@Wb0z@rl9uw9v#czE%+e4)KPNULAwWwtp1VD<c-6^7VnWDZX<{O`)(kw1bkB?UrE}xu1B^@b$|uVVKlf4As-_jLeDg*_cpqDZrQef$&;VHhCBHq%rIRl>Db$B{D>Yx`zu=zl`Sui83tMIl&7B`}Gr`OUT%xyUw4lJY)TO7MkC*+Ka^G1hSk&)Q|663-t-kvQUqab@r+n)*Nk^#{=caa>5Ae)1L~V=M90EAiX4mF>}7j7j5{p+MC(O3<}#uEAG}3oef?e2ADHf^L->|_8WFM?w3*JI2}hx!O+U~-=>yA@I@guK%;ANRW7+a8baUjxiD^d^aDqthe^pY9{@k*t_`Aa8}}h_Y&3AduKhpULDb)f`)@^$7h8e&7c4q7JkSN@+i<XXM3Gx!I(d;!$&_VE)k%Ai!V?7niARTUV{ShWQ}~9urFrCv+5^pl<&TDg|7VK<ubL{xJ?Bz<$F>urH_ONB--@0kQNYcN7R@T|?ELkA!7$%=r=nVbt8lpOS{E0`@Bc9jYq5&4UjW_69pa(|>pt`vl*=G1eN+UH`E>c9XJOCKYCG5hShl8Ix8+|EryX1CnxGy6`2Ra>tQpNmhlc~~g&c?_dls<l&3PasxU_ev4wc9#oPyOMl@ghmGO-tYq9Q=tUA`P7C(=v_#W&F14^8mp0?TsaLr9;PK4FTr1>ync#buipf-d4u32)MsRyBg5afRf1h=cGY%~BY(ARsXyS#FyU@q1|@T%-OC%~|&%^Cc{{>nM3hKub%n%LI8eK14Zh08X-Sj^U(!(m*Zf@M#-457zoM60og3XzvI+quTDtZ9f$EmeOeeeqN_fbUd22oBFA;<A|leV#d~`tes@EF~<*RnGsu#i_2J-lmNyw3D1ZR6?TAFYe}|I)XqOJULbNq<CKbO?HGl`vkb~K(`eQvrb7l1K8GA;d4v*q(csH<ItIVq9-Z%c!vnklmd|XpndC|@+aXWQ_JOP8Cb1Xzj=G9g^<e66|G=TDk4DzaCJdNO#S{)jE}p-OtdC7dEjA+-4UXU99qw^JTeV!*Ab{1*!CU(OF@-nx{3o6s!tgkD_OM$<#)guB+TJpv7qfste_X^!JT^K3r<u$EQ`ms483Z#dh#4SL_*^XH>s@{9_*)zcz286<MmJ>P`N)E0$gS@fu^$e~y^T1i8=5{Au0Dw?V-C}P`G#Y*dII95vPp1{-8>UWzq<s@YXV-%CW~2pY|*Y^CJ%9S){b7XN%QYsUsAoixp4F=N`rzkx1<PTLGjYGxnt(yvac5inkJuTZNZk()tv^tg=onr<=4+!=%;kW94fo5c>2og0vud{5_nh*DvZPnEI(zcWxV#4QPMRQ796p3%N^VY&(FCEBL!=CDkn0;D9>Fh5Gp+u2Tjb9nyip0f)*5)VnvC8KNL9?>kR}X(?Ztl8A-S+Odgm<uTMhzUIAQMN>PJ~7FeH@mz4=&e~+JG2sdTIa!E&ce(pHrun-j$*Qy;LmaBm-gd~I(LXJbId?ckOD10`JYOtL670v~7fYnG&v$A6^K{IWA8Ygd9uLk1XR#SQktu~xffCp@W#l8knSjz}#)#Xc9D11)S`rBYb;fyr-rURgwt2y4O;Y8jR6q2tEX0E;1r=OLo=td+fpgxPQ>t6T6Sn#MC{6I#7*gXnD79|aBd>j0TN4Va@!GHa~03(6&bY#4s?V39%$M9aZ#F%hXWCcL{y9$Vd^hCG>u^g%(KL+*_gtHzAM1*S+r#P)9{6)Cwk1>%fHP$WbE)V>HFtYhHjCmH%7@nTxRV~S&BsH3(WDuZnu>qp;oGEY+RGY^Uy3!o|-dE88WS`PpAmH6n3We&FW6LU(FuPVM4VpR%ifVj1g(o7WVGsqFlA~|MACo~@5J$(AiWXW^s{pTQB?y^x${9ULG-=OPk^4#n3IECj#w>qA@dH+b-sED(<x8-ua=-+<hNGP;p}f%BSl=npI+!~0Cbt((m~T{6hVs`9G&F?PjpX@uMS$pY)zniu$}VgcIF+|4SGthlQmv{I+0$wo#J=z0fe>bFnIm27h-^q@+2Sfx<CxDQ#A=y2Ov<?==T&-Qh@~?W`}MF+XJZRzxu`i@YmYB}hp-if?z=RSTWAKiQN@S4ScPG%O6ZoBxocl1+0|!9gYO5Qvr;dCk;L49qkwpHcC9|g?6M6-Z|ty35^yzgwD|6*TfP`XbS&7Gu;OItPNDZluTm|t<{FRut?LuK0;fNf{;$w?aqk_tz@eo`2yTB2MYUWYMo*}dmx}>K1Jg4tH-<V%CMNnp;He`Q7C7Mzylam{Ukn6<HJ1Yxrx}wTicr_j!w1l%usAe+h^>j=S)x0}Pc`_4ZYa;hcte3mRBeQ05T0$;@2(ECr<rSrz_I^wj2HS4K!}i#O+Gw=TzF(f>_97vts{UK>qo#l+zAJn>nlQ`YjrlzNfe7h9;H?sADcWUt}O7I6Doy{``dI4L7~6W^vrOGFKS*qy%|D2l$8&jQ0}<Z>yS+lW_dTTrB1h#!Gc}=kpuKO1E(V*J*4A{_W=7(|Fa=8H7Z&fdn}pHiS;fSibIWU<3aIg(2;%Y>UhJ-C6jOY|AZJ!mENS<US0{1#WS50>F|GSnw@|HUWiJdg$U(o;-3i}Eo0biEkqhwh)7dzrqQ(b{m#0gA|IkG4M2BMm=~f|ige+Ed4WqmtWNR`%P$QAipsDAq!JxC&M!}h<-}!xP)dXZH=WqEjdv!*eE5h*2F?mh&#%*}C`(9k00xwcbWj{)C>apVNxRs;1(wtEG??>JAXa~IhJo2>suy`Nus9_;x0@+6&m33)8<KO9oJz;Lg+--p<oYo=^1H|=jVaHlZ(1vh>P#U7P)Hz5g4yFcFWph{*+5uBYJXsNDJFW+bIH+wjcO>OtuHF`iGK8N8D?FBb-StVpF6lnw#m~AA^=Z;YW`qzskRr7Hqeg8<;OHW(Z)*n`2pK}{WdX49qW5Z3|aT`7Nq%hU(pc5IXN_^pss6K>p2Djm;l^Hf(BWfe!|YcJf@NS2BX&e;)1g51rjs4*EPyBi37P$1cpsQ)}|UU6Sm0MwC5$mjxhi4hG4)vT>}X-IeeV02%}JWo?coC+c9hXVtA~$<3z$@VW#14Eb;SmzXmrEOHw7RJW@%DQv=dd<s7V9I9uEp+{3<poN;hE7ca?yrT_Y^`&iY$S}}eevqlfGb}!nmfUqF>Sa3{#9wwNZj(`LUKx+W5?6HTeU0jpOz>J%l<}bogv6^|FR|GlVfa;F;_q8rKGHkZBrCt`ry!ka(>m}+Enkp;5<6g!})>t{9k}m4W^WqoMMMB{xnE7A35|k(b%Oda`yz4MhsGW75jUX9SesS4F3;-ov<S@G^njhP}9Mt@03^}9vu!B-7VG5L}vNt;6#f?f^=*6A7huZeco^_OFOe*CfAUOgQ<x^tMZSfpFJdjo;;J(}K&p0|2wn<SmV01;Ur}Q$|Wn+|<L=!z~;9zRaD1rO4f@W+sn#1)@u!P8e+a48^NWO!mEer({qVh5W96GdPPW*$}OPj4&al%nGq{GUz`aTjXF!3FPQ!slVICfR<K!89Y!g$LuflzUG!zytt*kz(7vbcgeDMlVdUWXtC!t3+mI~ud8$Kiqxr%`2y)}$zm&=iX+{}`YYMu1EC2pFm5Z#=_dIE6TX*Ts4l>y}h$K=(1F++kx)O338QDBUWjoPjxgi^!(d<7wpngIwW1NF@JZnaIirXizhH?*q+@G4(3_$NrpVBLD4dbCIzQ2=bpf?<!E9+~sUCmktUJpkkY0SOCVd5>(;~r#|yDKRIC-mFKf5GUu(9;>oXu6p$-k|5~I#>T#2$uIGDHwTQIH6p?TRe2zScWcmPQXYh}A03H+ONlh*+KNOD^#dPJD`TrlQT4w5b=XGp%p5tX%^%>akzw+?d`dLX=)~ABa0%8SQp#c)HGEEdcA{UBW^Gq&X^ZHyg#EUa6=a81clriRx^ynbfLc7}VVoJil)$h3wPBHH2^j6uN;57E$zO-Y_bBB?9LwLC%lioDR+)4RZ`Eb{({74jpOaqz#I4EbW>3|3*E3XTCS$u=@$(d~4_^-Av@sfQUa*P$l6)~KMq$-d2XGKDj)7r1jI<56C>le1JiZ$<B=7r4MEabRvr2VKl;*iv~o#6ZvSRqvRGt%H7rUOEYP!iMW4T{Tq*6^Lz04tZLI)=@@qz5CcGw2*8j|H1C4|vRFAhQadjQBmPe0%$hRJFTkB**m8>GllXh{xK55?DfU>j<(@iRop6djX?e@l{nuua7f9aD#%=Q*^Khwgi33n3R%~feRuon{re8RMK-8TNY#}ck)-~(8clCa`=-SF|6ntTVf-c_rH^?#Hb++VP}?h+0CtYRnf8`@TH3F%?9k<Ya2whp6@)te~@PL)FJMnAiuG?#M{RM%IDX(sDO{97+jg3J5FBP$9^|PK$1oWCm7;IrCHPe*FLsSmR*R^_q9kaXiUGQw$f_plH?EXvB~Ioz=U^&0kEP@D~1{cNL=q#`(JWd`K7>I^$B3^zlKS}6wimGpSL+I=_ks`Gez*N*sXn==~~f_jp+5AUH*x%nST?EME7+l&s#!5_x<HGtZcN(s6(#+TZ|WZDpruSx@QgH3dcDmBIzDli$uDptW$VOV!+SG3A~CNHn&S+42VE`-pnyclV!^Qe7N)hi-?=zpi!jyEq4SI`lO?mO5_!6qXd~xx}f*_U5>PgmlA|4R^=l_hfAEPsO{vPYcj&Ju8gph2|y`|H2aEv?JU6cKF(%mFk!Zg(pQ>GVBEz-=Va8zb2V8FNvW{mClw+E2>lXP{t*7NZ%6UKHcY^5+&8)*)3?ORV;Qqg_O%~3_tb{yvLPx%;?!4{J4n_OlH&tJQNhbs-b-BOpScvvuM|jQWO?6ganL4l4#fD<(UcY$UZBz)+&uNFB^WKK5NUAG0arfgMSByXu4e6(f|cD&19$;A8ej+WEwH_f)9I<Hx4O1TL7-J~n<!#b(Cae^>OyOI@vRa<cHbzNTA%L4`hnUmq8rA#4x9g1g*{Sm5Qq#wMXQaA#oXz94?TP|8}EQdh^hUSztnN%gn$OZ(nhnLP##&GJ^KU0XmW-UzSRoiDkewth}#U+^ZDfwbiC0Mp7xcjf;MtV;bd7&lm2CijUZR__Kpw0GT#YzX`^y~r)HdK`P}FPP=mG;7=S5Rs8NH|2pl<6vSr^?)^#QVz+l;+R@L*!in?+olHUqAH$5v@D*?PLaE+7DN*11z_kr&@L0_CUf!d5FWf>sj%xR##oEC<H5~NIBZn<^KX}3yolsiBFRMU2fioWg+?_lMDq0Hj%M5h-<_cF~Y)Mr*&6?_~YmTTG>3r)Hb7{Z9oXVnGo;W<SOp#br~^;jiycH?%NTj}H6hf6%WZ9WTkf#;D2>c6hnwp*ysIOu_m10Rz!qN)|X4K{8C$rcq-xwg9ih~V$~2(>gt`4_HFYil`RGS*b}`9%~luF0%+Jc2(3n*RqnlNbe50pJj<fIz%a0L-SJkHSelkD$34$CT=~7}WXux6>e0&kPBJ>%);-9VKKYVu}<W6c|Gd_+;Fx$64#JVaWwn2obiydeI8on)8T4sBRcr0M=Z24@oaO1%}fGJ(x*o&*65})tP%UCBuIt(7SsySr-c}8u<_>&d@5VqcqM+?t>wkBhcegCr_~SLnf1kMJt@@;h@#ZP3jOGHVEy<hhIHnb4gfbYi%O7>XZdsQOd(Q>;tB8{4t0Dedc&S>}@pwM07^M5=~r3s<FwTUQ78L9sR(r!U?|O0k1M#4rywR8vrX<Y20i*+vz7WS3<I;iwc+`yjar(-l6XngtA?apYLoBcJCl=ERKIrum&<+m<OSZ(5MM@9k0Sau8Yu$=y(A1$b_xVm*0v3H0X~0YV{wUN(H+jH1`ZS0*R5`5^ku(`2>nPk0jVi+fa!JED!yWJQ>A+8hoy_4940m;}&?x#y-Mr8cve{xAL>LOI_o~N0oB(ssYS>SR%m;*8hhZp2j&0Hou$2ZgPeqxg_<z&W~d81ubmNRkCQAf%r;=+uCCX9YBW&+Plvt(FJyL+d3%o63PbMQt<Jz4pDy{lDVKjZHKyZpMCfbExmkxfxzNP<V{Lb7?y3-4FOsek(n9_m##!F@T)h`?5A%jTE-MBIBN0!=<2YJ`a$en!|NJ~>5LO4N=oFdao9Ev&bjXCSU^4qAV3+2hRS#^b1x@}Jcd4#$;fUFEBZS-v}+U{N@?^UwSO&Dr!k#q=*qwlSD=K_4`Na?a|k~q$<&LW6<@Yg+IoCwVIB&^cGnZ?&*g&{BHRK@aB;bVm2}^1ZyO?1H^E<DZB#WO@UUXyOff>1+$6_q@V53V-5ZHEPx?-7VGRrexOWSfo=L=9<jf?=Q}AuO$OoHRA4{wIAOoLlKTr*D>Q|0{Lz8ptbJ+{>VC<4c?22ykNy`E5I0M=|L<!Q=++S)dLz*Nz$n0Fv5%nH6oWpLK9J=?GpdWKP3kn%;fU=3CG-5LXTk3*)`?Q&t2%@f0<w}J+m<tJDrA`S!WPD)Zh5056wVnpa$qSAOjir@;&HO9=dwfLmll@sa#bNk(B;K2~*`DXSsXy~m?9GOcaB*bgVsQdh?EiJP3XDP1>W+;rw%#yWYRHM=couaFx-}zKMPvffynr)F!l=a#CseW%DW!`vCsm={;+p&hu0r$VJzINmyx>k>AZR-NqZZ@kLc;tW+H?vwVRXqsf1QvUMK_!}$=-FXx`B)n72Rg9<eJeLobAON1ptu2@sPRvvK6&isZ;+JT-1y0^5n@EZvd|qzV&#-&4bKmjg<Qeyh14W7iGsDB>vN3CWQCL^UPAU^|jh=IBBHNe7rU{n2;dczu*ftJSV)Ibq~O=e%uMlGYZt_?Z$j^fU~e}yYQCHNyJhn$2m%g82bh>prWov%(txs6i@kuBO_aV!Lji<Jqp<XNdj5~25sW!Z&HLtRYH%$+<;OzcO;Hj6B9=7V3x4`7#5|!pi+#O(8ol&=b&#HLoWp1ZZF!Cd?%SOnN(R=$`1yh1R}nyosUDfL1CTRYIp31)zPr1+9C40t0_=G56s(_{up;igGFq27kK|z;$9g)<l!<z>0V22AC%$znrl{2C{Uc!rCJ7Cxjw~#WQ_v5hDeu}t6%<Zawfs?+QWWNQ?fCSE4BKARBWrEX25~v5OWn@)C?w6wI#~KC`lt}5zzYGL(;OPlP+7{%o(RhE$}><!GjFI^T}3d1<=L`uTAe4x^pXJV|ah>>y_B;3CI2;>@yJG(4CtzT+=5rhM9hbQ6urm4|utIrje%NIt^cB9=5v1_YI&J{SSL9ILbuLi1(zm#2HKLaMAQMOL`{}IWTdoeq|5Ev~biKa$H#_KvIp4l%37aPzre<yh3<G9f2w(iKC=^srgAI3X;13IdRWM_?U6opxY$@3j34VH;jd&dyMsjlM5~Xrv=F4z|3U0^-)3Ao{>HxHb&OQZ9UMOBs`HtF*e{mfvn;M^h&_ZZt}9}<|d}t5(1HE&u3ZK?0)f0%oVIVd{P9z4s3QC*bkeFl^cCQbmg1E_eToQs?qPWL!E)SLAD=ik|UxsUv~)11s9ZZVt*A$>=LE~iZGzN<<X_c2c$R#NOvWW;>3k9!AOiq#siv}!KKh~M`@gCflHMH0o)F5ZS&fhhyn(9348yT%o45%c@Sm;S(2XY6M5Sw1f8O+f!Ra6s{4Jy$X&DydnC40`?m7MTF4A@JL}3411`KBAyR*vNYDXHi^UfRPM0Y99C};K^y*V)p)T2}w_PkK)29Y?S$Jjc3i;xJez4Z!$#kfgxN_{N%986HY);GVCKwfQfLlRMNg)eOb+;%=>G1#i_ro?2!KGpvSENn>mV1VDq75!!kl*BU+-nj&J#cVn#qycAofhbtIG}D?d0E+BCoak6cAZdT5uV9iv{*JvFOg}fAaD#69*myJNk$<UGv}XFS-_EeNU*OoyB~Bh`W4S%Tv-YOtb2TcoM5%lBzYHHU+`3uJ0y`L4$b6UaQ%Srn?$pyjO>kEQ;DL|RrM;sALo|?;=p`hw<f@U8R`gT@<rEWgmSn?S&no*ZZ6+2QudU{o96oX!`?Ovp|^paF!F(oLXh~qGOgQ!yFdM&b?_>lo}zg*>%aj(J*X=!Jf70+qWm)U>j5;5KF&`=5#tjFRPH@5d5MWs$?H*|rvCPNquNkbN}GkhHk9<!ph)Aj%S`qmXP$cWZ`-tpBi`775_1xyK5WDqG5ry+tAZ+pNd$y`Acu$+kCC}J?;YW4`SJtD2!bhWK)O**)hZBIG)YsF_=b%q5Jk1R5MgQcOYualeh|$9?d)atapi3SfF?ZeEw$*jgW+*hT3y!{p-N2r(lykJY-g%<GThhP*0K#I;3rdl6;$H*DsB{&adaBIDR7Bq`@UV~E;bndcMRAGzf}Om@Tr_}y(s#~x=kZMZNLc+K_peYP?v_o2+9$fr0WW&-iq#?)2gcSb6%o`ex`{QW>!KrC)f%*r<)JIC1yFx@qt0lVAhX?Ay4lxeYl$`EBc+S&pJ=B@~7a@xM76o7miQ2|F^{GN|?<k*JmWiN6Hz`NLN4%_zlsj2eJkwuad*5XaVv3S3PG!{zGuNk$;a0#Uy53q;n-f95uHpKzy$9VfGy(KdWi&HD3DfPb|OMUFa<upIaGe+Y@7sMGhq7@KzVs#2=DROn&+;D&VC5UdLpudfMKAo7YplsiX=}xX*A#AvDWNSOCrYHLR=m@W#`;QJ@`yq!%r)RKqmH^CL7-=b^9y?#|9bkT*0h9ss>4S16J*0PcAq3p(4Y=8~+MMPE1<V(7<>Pyk9CZ6e@+(+o8P6r$k{IhWOUxMfQ%U0)#p3#ajfCxfs%W4KRaWOk(XzpeTXR;+&+s3C}wbK(?d9O-cm$-+79l*hzFgUPz5%rHapU*-8wPRPUk;Go-$Tsk76)f~8AsQa0kvAC)!U;y4;^^h|4>1t5jbN{or@GZ*fgGQ0IeKFCmVq)P&mXH+zr#c;+D*6Q3DS-i0`7pf!n(-sbsDmDHX~g!F0-?@05OE<9)gDMoaiMi3Xdj?5EI6nWo@Zkjws4n0C-G2+(Il<$qLBH*sM2JBz}2|x;^T<Am#J?}B>!?q{!Lr1kS)ukX$Qvmwb@_{aj{>9nTN)oTkwE=e|T`F&<(sntAAtnlmi3lJwBLw5AH=m+bA*<iMpe^R_zgcm~_F1C57u7d1jxOsm7<O<IL<tUCb5KIFo0i!NHfayzvivr3M2OQ~6Z9phkd{LCZ<BxG!l6#LIJ4x73SvKV6or!~?=vsv%8ABcxp6Ub@#2J}*>tG@rOdku4sjkqSP*MG$dF;opdy^~w++j*;X?Bb@dFJuBI5Tne1LCs{w54I?l*#9F(3<a)vEa_<`Rrq0Mdr)Wi-i-hLuR#g$98LZ<qKHl}s#6D&zFIj5+^_|LwTSkX~!(3<2_y|4Lb7cv(il|Ef4<)nA`hdVD6OIW!{lC@<nxjIrmgn^mFhvLz4xYORLefglearAo3`vNaRAIJl43a=Wo;y>l@GKBEZf;|00jZaaK%s0=SWQ41js>D2r!U{(A>Lf1@BUZukyLutCV2Tlh}_(lj2JC^lb9*)dq^4ANy~X-j>w4;iFJxUBTbS`GfsLKPTgEBoEW)LLc`!R>9926@QB+@&WpZegiSylYz@-)9_b0D5rZ8aldoP?j4rHTxlP?&ODk+q6+QYmZ-RsbxqE4qP-4XPhcUttgg!y{3<y2n4H5p)J@rD=@`nd)rH>YDEPC1iyiqEv=yix}atRM>?9Ie!ZTb$-2PS(&-wr(?2AmR!hRSz7$k>!c8p=zdQ%o)n0*o3OjEL_bfGqlZC|r)Eh}`U3iezsHDk`kl(Sw{ERJQ;zNbFpIWdVe*$;M<iLV92fa=9>(6o|aaGjog?L;#-f%RM8EKt(BbqT4q7!c7hglB3i{fCl7CBm@uUBu7Wf4B_`$QKJYDN~Q5dfdU-10nlNskTn-9Z%48(xzu&x4Ta@DLvOpq7ryHx2zPzuhId?-7a0ExyA72a2aQM0%dnfNIKl`n*KOlieLTnkX1;5=u6la=9{BNz?_4}jV56%PJjp~q-XU&d9LTiml66m{fzra1EDS)lpbOw_nvm#!?k+^`uzkp;hSR;uJraa;7270IOYb!9Vjxt9Mo$MGw3Zm~yG(ata>0gPrV!#Lj#vbNxIbI51@j)OBHw|~{lD`R0pw5vYF5#vlc!m|D``h-U=zA|G_2&IXYtmKr2)s%N~FxWP5Ms9ID^s*e?*^#)En5baGp-ok(V0;B%WXWB9)#wnLC1_L)(2zsUTc*s>`Ol5M^Pt5u!v4PtV5KrquzA$Q?PW01S89T(qE~RNe_hP#WNXOQ^hyg74u=1Vw~oST7r|d53p;8m_&A5zQ<$N7kH@ZsR0&XmpR^cL{YGj5r1CeyNetYR(o6x+l|O`SSr9u2Wrh6>B}+61P)jx3w@R0|=aB5cy9>K(Lhb)=Y>H@6sfSCTG1GZT-5I9uC0P?A+S>sRa{VdQND_UZ*~LNd4fPOG*isFzA5K&!49Nx^H<h6SeOkY#|}-0`I3a0Y9*pe|<0PZrTqEU7^yJXdJa3v(`zWe)RT)O8*F_){Y%@>mSM{o;LXKrX&~HAryWD`RYt5vV1J&@1ReLW*$jeJ*h#6OE>DKrr%Z1a82H1)Ra!A6@_4YNm;DC865*PMwoM7yY%w+(Zl+D5D0q_c?^h-O;WzVIioH4f=ey9g<BVM8Lns4o31h?!mUeCqgOV+)9XyX<Ht;8+=hr5Qr`XXjx5qt81A$|=D6KCWAUi8h+3x3CjO2ssvD1u2S*rjV{Ljgo_e9nD_ZiN&0E|_Lw^~Ftz^Nhztm)h?@**{U8G{p0@M-#hsPM^XC;e;$YjwO%8_lXld}=gbl;^i$Y3N_+mp0Smc@Wns5;bJg${EzVRyK`>CxCQ%@bC`9#QPi>V=xJ(Bi1zALd{tIQGjGsGP7^qB<M)LPJ@xC~vE<MnXLejFL1VN(BQY)%*K~7v%Cmp45?<KLK64Y4Lr%0+VZ|dr+7_yk=bPGjdX(Ww3_CjX9wO4H*1_3apnYwjqdaklHdE?CxuWzQfz#ou9H5dAy;ksrS+CytAowSYX5ROJ+L8kCF}LUbZ@nMFC;SMhMpEcB5=_Vve03_(5(b;lw9lUn_0CBst9MWY1pgFdBR*DVkWWHF5gqK_!<)2ypALd$^SmeQz$XaGRAP6zG?^kEyAlGVIy@_be!}gR@!=SjM=J`y5NpM9_<BmKO2vH_HI(ZB%3U3+M@ODUzM<|Il}9Bzft@)X~m0t%*@%bmjLQrZ`6~m2%lIn)+19T8|48O4ZILV<d5^^n`eaE!}KaROu)Q!ss*1^r$)1kNgOOqgPSM@40;##!y<Urt5q@S@B^YqLO4jq4gVFk#QW7uNiR=!Bt;c8j3nlA6y_bF-+I&X@cK<d$%x>Ys9+ouhIitD%%aXicRNwnQm;(mU&d9m*7?=0#Z<DTth-)ci7s){d*@1QN&EZB7kUy)X9uho0TPc0qlkV=G|d1AhB}?usX=&Uo;8;o0qS*`%L#tW<LNk_CIHLu&GsVnv^mnnIvxKAfE{UI04E7R{&7}Rshk`fN*0;a59kkY@FX=XhRZ8^R!DkKxmgmbs?P_N>tZ`$>UHEEE&c3dXMt9jePmMw)8ri<#(@?K?(h!9UwN+jQ8fKf2tUnzadRLx`IR&Aqjc<HZpEKyHLknxHv<-xutH|rOO$=zq{tV`rC)u(az<|Zu^b9P>&rA01%Nnqwl*4n(lxCEoSZ*D>z^*yF8Qr&!1l^^%L}Az}$J>+1<@j%7>G>WoO%Ir)(>gRl?HOd8$rTjj^`%^_nh)!>Xf2r)421RV<}yM5O@qYI*#YWGr<t*jJ*GmUt`XC1GgVcLPA64JE@m9)oKE)S$sgj@xQ<yZPn;_ukuFak}=$c8Vrbf!3-n7+Q{?@hP0sp^ZHeGI;MtGhuiXQUZUbu_iJZ4yXE9A?RJNVu?f<Xx{(N^VwiLO6R7RkF}#y9%-KUl0DlbeA9*xtmDiwN`^J#Ko}Gl5=n;Ah%}U<D3WKPe&eblq*cqPVJwb`Yf_qWaHKD5wwI_GoN6#UUtvz!q6?7>*GofX`m9vK;jj6HV`l_^ssyrDA6$LVd{pi7i>El|za5?^S=p7XY|&~Sdpc2pbXWUv)4&M?L7|Z}l!|b=;WIt$?y!ERT+gwoJ%Lnbp)ATlcs2m3fOHHbB}YL;XMmlSIj(OGfgZo{HGn*OI>D)K7gcLcIyZv7xv2VqFua2(_Vo!cF=tN3_{-U*fx4PdRUwrlW@g#k1_5r8Yh1eRLe$Lcgcwl0MgUDOm`Nlg8nundn3n&##XiTH_Kl-VRe&$1c(8gjO=<0MQ-ya(y^}`Y1z}qz!dmMXft3d7{(3_YCI57<PuBHY0bm`k!AGQKFAGj~pzQw;&?^X{lFq=`6XqJpBI2V=yQ`_DN}A(=)aM(l6gl}rP0To|#YWVNL^wkF1w)icf>eLfI8dZWbh5$SBVS8u3kR01ONG#%&;F$S^!{R>HPGj(XZxh*{8zcjyEaw3{J;qKe*wYKB9>oq$Iwn@8wM=NQz^79%rI{B5iuv?lQYSD&(2y?IB{27hv9H+Q@FQH`kS5TA;EGEFCc87<4Ay3@<Denym9||ug_57X`gFFEkN-7bm2nB@Qr$aTNf-Y+=xdeTsuMHMv=D^%Io(2cKL7=nJ!Q@t{RFc%?b=6h|3D_Y`l1t8k!Dz_k^7NZyrh>XwT0@=vE|8(t=q<Y)}oFAZgvdU^m2VAcoZTi}FuHg(0ir+J8>DJ_+4j@#P);cw-|kEvUVs<rUybiJ6kPS(qXH9vU#N`xwWsiv3Q9ntaqrP4POhXKWc6vMFPONy!?rUHi@P5oaijBd`8u(!llb*R>}0va_*O-W#w>l+K|IF_T)luF;9#1Yf6uBM}%(2B~+eX&fHVYbE(D!FZ1Ki-xtKE^g$XSY|UC#@Eu1fAz<cQ5qeGT#nv{zdK>5>ITV##GYy*5F*>r(H7Ih{$_V;d2eoznaID!XklUBLIxG7Jt?BsfZF4s2pYk}tefWnVJ?m$^)%p#A^UB(-Z<D~f9I2%nd!m(A8T4e1=oi1T!7Ytt9@UjygP<@A!j2e`2WC1WMGEvEPO?-9uG#3BGN3`{;uM%NjEJcJMEEWin2?gsR0=HtKp}D;L&X@Nn*R1LHnuk!|}CCUmvP7Dfc?)Dotor-9;$Hc<Tkrxzqdk=~S$DL`_wSRc)I>p*`uj)ACbHV)VjeCn6a#`&qMTLTdvA)De``HjSChF^m$l&S+JXRG19eiG#mEph>{v!nL_TY$S=z6!MK&`3E~f3wqwa|0;IA=lv!iLt=l1mqQHXZLEGJ=90Ehgy&^{mteF6=w+={9=a~C`TH}{Z2;k4bujLtZnkbY7_9G0bD~0riwRN~vVr;Y>bZ8fzyKW!e|tnc2>#t`_9Eb<YFQWKvK%t}Eg`cH-hsU+cloctHoQ#Q56Kkg7gN)X#2dje1ApBsOb{ApaG>z?n2_}|_g3dTgK?vl+=Fh!l6Do~1Oo{ZVgO^S$>ty2MdE{O@V4`s75iHPC!2WbkJ9D*cYyDiM*BE9A39~nOC%T;mf1@OEQvu^^`@XHns^?m<Q~D`{QA=muaLGwGS&XF1ou7T^~3@#$(ENocIBOm;j}cHuq^Ut`+cpuF`>oo*$S(1-yl=<L0u*9sF9L7@#81GE3J%O0<m7Y<+ZJPD`E*YzEkBJ3mDrKv7{lJMd@83$4&S#A_b<4dTwn+8&jn5*<{}ljIkg}8Bk|CM?lpg?0>8?5C1H;j)|Fl$m?nnl<RFv2Uv0K4jV%+!ae#sG_p!2w$zhN_NAXuN&{@8B5`PHIkJ4Jy6GtFYwE<U1UDbJy`nCxZ&#jc9+eTDBUlqXvcL$IjCkbiDJ>JGXJH-xkF|wFt&BmD`lDvJC!f^W;X`J5$Tf`?fv4$dY5C~+<TYV7H85W`Od>g<!9$Tnc9&mc=hrNR7O!Py*<xEv+9-}1<|X@R3iu$g11sZ~3w=TEf^uKjxUBj_7ccuDaf#p%Ozllp@0Kc{jH#A_k#HlWLIQDCP1Z~F3K|=Uea;RmiVg}NJx&*7MyjHv7l!5vfJRyEvb4EAwem+2Yem^^Ih0xtO3B)R%67J8c<twj6~BSuMN7{vk-4=z@`%2uxCwJA%V<eaqq`X5QyB$$Qp{;lXBDRt%DImh$JN!R_wo{Bg5F^3{0<5v7Z$IChEw9W`)TD@Vg$h;E0C3=XM;=sD$-BY5I`vWUa`m4XxI4nF#%jaWSJ~X>ubw53loF&;kX0|U*3vVK(c7b!%D+>KVY?vG<iaLRSjwP5hX}U4;NpOXzxEUskJ60b^8V#Y}Vhie5gfYJt4Qejuoc5nOc;2F8a6BMo65vFL}P^-AQZxN{V@&Bu^cRs-n<Bnn?HIm-;<#Hp<%P$((mW&qJtK8{)dHXaEqL>1{*DMlg;Nd1DVU>wtcmlj_GxprZ$3?Q)(dh@xK2>#{@3e09!u$S}<BZ3NJI))xaRl$kgJH^Yzf$*yz)pzhf^XrTjrkhB5W@jnzPpdNu<KlJ7m+fos*q2%^)@f!X1L%P;9@y1Ojg)tv%JY*BIVy|P6zQM48i69IF=@bs{{f_3SL^Pq*b{kL-3vD8DZg{p8Me)g98_W@Jq6LtoG>z&d?%E0Yz76RS3oLZht_E9aZ7jZHr8Ny=ckvniUfzra(cd>slb{u(&4~&C=%(3X*kSwo0ISeDfF+D4*>AMLyDL(d;|mJSqRls$OjuFM@unx608+GRdK%hPq#+w^xy%s8Y?0^vPxQ|LACx~7TAOT7CnWzs!>i;+vqWl^!nRPAw&Oey@Wmrg>njLNSsfr%qS_*JjttjbsD>-hE`nh5Q3>K%ovmGnK*^VjET18v_gli>wC<T|m|c`8Yx=}pFk-WL1w&?OtdXNeOEA}Ih=Xsu&9*6^*WyZ|O_Q2p77ppUQqs3^da8Wd=F(krCp+TQo^mBhEln1+HQM`p3#sAn&IMAFYE-szmt;b|XmaVJ=>Z7b5^9pWhn|lJH4XrEc~}3%3_tFtLB;zq(&%3+_(ZnsH$g_|rV<trgO^qz3JIJMqJj-oA8+fFUM-jsG4)0mz9nOqndU1W5Fr+8s4}F7RVd{qyu|a-ycu<bWo9s@>ImpeB0*;c4OU-h%PXLAT{XY+ZISXyF0q;iPym--N3W;y0?rRQA=H}d9HP%ht4l%R9@NNdG-|Zk@02(ArNUp34+wZMjewPyu5@54lc^SaigM>hp(nVsZZ#%WXG^na$)ChoirI3JV}bfo84fT)(53pb2kmxT94|RojZj{K0?IJp`@g39;wTwy<1Y=o-!oD&IC@w2UPQVn7<CKMR2<~XCd{&$22VY{5cJ0`A?YQxzBNxIXh(m_@@S^EHcgq1MAFX}R&P;}yVO4b8v7Hh%qwicNitjs<zm;z@WZ+14fJXdMO<Ogm9WYYNU;V!3X7;K+?nl$HvfyYq1Sm9n(Kh8Wd_>`Ccr+PC(C$(ib67hc%UYi@qNtqkJo*++*)f4r!z4+pw$<L({DjSPA&Ys8d6qxq&FxW(xzS^M&)58NJgCcu?U}+iCSDGNfSvu^RoRm2>=L7UFmwlN;om9KC6aZjcexZ8UeVYRp^}<h3!$U^xr9hrg{K7jrDIxTf#<-rJ|{^xPIOama+IK9bLfbZd7Ps86JuSI+^MKjvc~fH(@}!!GYa^@;Nu!k|6~AW<Jn983iP2YWUtBzc2D!aD6=vI6dih_4P<;1iRqYX>alCWyQ;ufs_MF79G9ynNB^GdVHDFwAxY`tHCn5?TJ4~!;^T8<GTcgOM-ghQ!wfo*tB)EvG#8sqay9)BDV^w<%LmaN3Ano^-eiBT7{X6!(v0fl*c|nn|gZXW_oB}5SwS=4O3ENA%qUg{htQXY<+{wO0A%I2Sv8`j?GuwlMPmK7?2#azCX9;5o%8mvMyx{O}5MmFlsI=B;>oj+yE<FG-4u1LK0S;xRb41{PkvPzPV>*5+dIi93kgZrR>sjJqg@N&6_>;mosqA)RQ9hw<<JM((;j4V}vj^E}XhwO;ZJ5LRv0rX4&W?-%KQsBhlN#fO-H>4MVMHH4h^qBJ%w=A!o~$Y4irDWrjrJpMj{hw}*q~%ox+Q)uXbekZde6veH+yXuI^>-$HI^ju*Va0vR&+OK^b=;Xu8H-BKVY4I0~}T3<4Z%UIbwn`ul*HTNHP4l8BdEtDUI_x+_Vipd<L#0XKJ!oLaC`q-N*Ub+E8V~W&|Hp$BzLUhF|YnPrOe*KA2+quA8xF8Kb@plM<D4q1>vC?OdkcXq;Gn)x>r{N+5r}dI2EbM!bOnwe+M8D_d%cTR36yG5WJPiWcM)JaR%WCKFD#Lmurm>|QXXdP;oUjngkz9hZc&`V^QKNU85-!33X-;%GrB&?5$cQZt_x+2fbtzF9pJwBYKh<!1cuBg_Z(TnR{@d$uwSH&XPl}qIu@pSMfjX~s!}2L!KkC=99}5p{G%p|V+Cn1}Xot)2po=mp;Sf2S2+3yq*H8&duwj68=q@eUl94J;1`heFg(a`BsTrUfIeeRZ--%7#)9&Y()>tfD-odjC{?|Fg%1I+}l)P#+jv<#FLL<F0<=Idhq8&{w+zs_AW>8>+T6McUx<sK7O`63(2l3Nmg%P$ZX5N}8rM+fzG2nckE;3B7sOZuRmYzQucoq>~AD}t(YU^cM*n#%<NuBF>qJ7G`#)!l9au|sihUK=p50&Ypbgy=Y;EB}4Swkh_&RYrw*T$^F+-^o6MF$~>h?-3I(kqRTh@RqyctTljU%}JX!WpH-E7uMTRK|GdMJqUJNzarC5Pf1nL*eKCOTS8k?pPppnLllyh2Vr($5VLzV7lBTAj8dQ#w1!93J3b+_{jJ(a-fM$7RW4Z)^j(|XMl`$?}Mw}4lpjJwvpZ=rc-y|Pij4<0Gv!ONM8g<(QWumEa#`-4N}_Z4#yj(1OU!fujNVuTvhM-UhDpVECC>=rc1oYiozXQD(t#dwkRpe>Zb_b67SjqTu-i?0TqV<x=Vx&H4v{R2Y?h6fJ7yZ002>6IzO)R@;zL&we^8`XuY_)_(+tC$wP8eQc{}4P?cXK1ONaK90=3^=K!<->tgv_gU;ikjYkJsn@wBSJ|Gd3$I|H>CF9fsqAZD`B=#_Mjf||xg0)COLP##+uqYLI77t3Htn+vp1hwtN-b~l@&8t`imbrcVcde+Lyc-msj^^#qPgeNwvi31M+s{WMFSDB5dM2G_!ZKa?53jn*bu?F1FI6hC&k$^vv)Sj;MO~BEJP$6bLRW4UsPSG~=<LZH1c(D#8uhLyr-mTVXL%|jDn*D8jYJSff<R16qUqL(NGK8#3gx7veJCz8GAK4}W9c;L<JQO0f$qZ+ne4l&ir?MUvafg-e=prbNOvWm{oYqa55VE95R8oi2qFv`*xHE2lA_D6!}JufsGvplz7%(?y;oLK)D4jCK0Mc!bn7^tv+%fJKrL!*5x__inXsS`bV7@=Sei;C-G``UIO!y*Y1q(#rl@fwU<hb!tvP_2fecH@Ntuffkei@I;S6L*_%zQ^M3QC#Ln6{4c{LHGgp~1U5maSr*G^6@qBC+QbucnwLdk@V5{{CJO~nOOAt}iu=xDG}l>lp!peoulG#uQwiUSrK3@Ql}R2*(Y%!Z&s(G?dJT8FhLPeB2fp3I)V`pWx4vGz(U_NTa+V`sHoZC+b@8MV#J&#Iow6fww*am_nxHW|%)KE+zAWv-lGW%uFc=A`_8xcQc9pFi^%$N1tV;=B8AUIzz-?IP)0FwLsgZrx_AV%6@hbG9bMx?xZmWA-$4>of0V#EL1?RP|%3o0lxVnXBbVr|xx%{V$JE^R%;Bf8R9|v%<+}>rOsx;-a-E(26`R5C;elOQI+fG!~=_6VII6`-~rykdKRq1w%;yI2Q6Ll?egKWFmy{IM)EAqk87er%Th305~$OvQep^aFx>ioTh2ob!W(W|2f^K%A#SKO_j^I{MxEdy|c1pkF2ln?wG4S;YA;pv;Wuo-`y`O)#<!KT#7Mj^~mg;$%x6T%CcgI>xrDf4ePHeWPI+{$=!FtX8NDbd{vieqHFpq$D>!nsF<dz?tgtuhBKH;R?E~i&Frev^te?k`>tNSV#$(aJ2R(F9+B*<WV#nm00@czqhJ6O7M6-60+BQrB|#Wukso9W>w5X)d0iRU^gthj)iiBJ9zRtYK5mdGWU3I}ju{EW?&kDhmn`J=VRmQ9jFpI0*b>UPQC+z@JQ1g})Nsd>ltn{<b`dNuunD+<f0Z^X*osD=A%t>(nnSlgY)kB$H$fh2Iws6*8yVa0;z3wKmH{ZDb3F!N!SYts0T^z>D}i|G*?b}AW5P?`7>92ARGEeiU=)V_+6Yr>{rik-{jL7B2P?k#1DbWdSCa$|Q1uA>><pe4OrD$~<;+NmQ?PU+?&S3Gaz=of<xc8YsP*k0;D)~^_MwUgvLdXh@dBJ6b=(*T`NEsqoR3ltfx_3SVX}~Qj;I$4!Rb~)U85SS#0p5sVE>ERbSVP;5?-KaOGase(zyVy%w!y+wkhf7wfDb1qdB|Z2QhX=mTjkEMZ{3YP<7LU)*9?$GhD?aXD@4_hVBhCC6TH}O<7ufNUVWwNc|sZ9X#of_2Hmcc>BiSX@iU_D4yC?cB^Ae3`W<|dgY3rz`5&SSP8m*cEVt^m0Si)*Ig%j<S7kI`z?GG?o{<1di2-hZBh|$Enzi9U^VF#`LB)<U)Wlw0kqK~Pta{M!-(HFn7wc0)O$7+6-vZHFA0=uu0}Ck<E!3J_`{^GDTAY=j@NtwE>5`jE#~2YnyIvSTC;0)Zy(R<YT>Ko+@LCvyaKN{Tn2`hbzd~-MXO**+)|p~PK4wOAx4}fH&tysqNq7<d70*+mK!=!p+|0nVoJdoGLRr)N3Lztgxgn<^siWy5}#)pZ#SOZf_#i{#OcG0zS1fz3rFQfd;+{M72nyY_z=(yV)ujXGtqe#ioLzJ(^!MZg$G7P+-`o=m;eu75s_Wejtc7BaQxSv=T7OCMlRF@%Lt~c8y}E2tM0Z%orZFZJ|P7M6BxJBB70Cx8X<MBxh5RkE5WB%|0fA?>juHqp^mX}ZVU9T`DYP@XE_@;b#*-pL#i}^Q9-<jprKupN=x%l;|2v$f*vJcDBkWxmToV{z1bUWlW(v*?jN%q2hD7b#K7kSuq=9pXhvLmO1@**GAfg@$|M0ZH;ts`Gp&xHplfpOP<`BRZj6364_Ah={8tWhEO6gc7`I>L0C2oh5BVYwxBOxv|2_MaxC~7KIK|sl92Z@LaBH@Sy0Xe`cd^30*|OAvw(+^3iLEp<bDIK8sR`^0lu==*07C)tc?%`+J&<LnO$n1SEl(2FWoUWVjGi66R?>ck4)BmQLx?arz6r|TKSEi(r$m-e#05#yO)A{rAIPw=59bjUY0I^aINUTyzvFW6aNNQi=}bd>0<x^z>iS{jpT3MT&@#Yp2(d~A*yN=(Uhc#(z{dij!IZiE1LD4vn<Y+2X$Uba*RGAWbusNd8}v}M);%?<ZNa<grT{w!3WasVL~n4Tem^(?>c+Hyhd|PC^Y*@jN0T-pMSK4S$pHi_#feW(5I4{Y7FhGpu?c<#Yz>q%97$BF1b~}f`J%i@(AueFx|(c)Xa&kHr(+Y7;ti0_^a{aUPQEBThz|WHQCW{1R(_jRa-xy~2K0_!dg8J-d^e`;4a45e@Xk${yCmFUF6lyT|2=7LpyY4usAdu8fOE+kMERGQV+EB2fiu`YPJAV!L(fu_qcOsQC*(IYA=4$Z82`zE_1Od<lyd1~E@bBv;3p8TxK$CMH+v=&%;7fZU&TIBWkhk&G_i*UCl+UlxJkqja?dU94+?KU@3h-<wcd7*>_$ZY@$BA%Ua1jbDlw}|;ZH4p(XSHZ{%^?~0s8RMD#C_}^m*{l9BS{fc9@gQ>!5pTrj6W##I<m_l*cz>#=xZA?KATl1V8lQXiU$mB^x0dc-Z$EAQbrMS5CM2K*i~kh2o584r+7b2L0zj-xF^eY`=)8Fr!jxsZ1M)50PHN9|i_MQ?UR&P^F1p=H*8JDQ0Z=oL_;Uhda%-n$kd}n|068k7ZT5-JSGOO^J2<I8{^GgcP^Y8`oGyd@S7qI_+r-Wr;y|77JSr@0SOTI9$!n`oAS&wf~2$x!=ZdSe$O?Xj9GX+Wb$*QJ`v>wfG3T+iHQo)TM2?C1wW=j<+R{hab<M^0K3;uC83nKSd5na&rfT<y_U<0$YBc?V5O4lj32r2B#c<No=7C8R=ow0(hMSmcCKK8F4wx$(9<?K=rt``lQ%Xt8Im^mCYg=z1n9*sNvSPDo@&H$jS-xKE8Sm=6Dn->T{y+%;42KeBVE1L);;tC+FHKU1hJu#hfWA)=-h_1PWxRW7M7d2Z#M3r5JRfe)=5-Lh*X1;=elQ5<l2Vh~+J)t!iGWZt98CV^?(X`#qXLR8Rs9$ds|Iir;}jxZv`)UOkndv(uEjb{hGZ<|)sTVzyF(Ovn_DGKciv@>RGort`gOpjNo*T*_)QK#Zc!MqkF)V|Oz$is&a(vf7;T2nfsIy}oH$Z}GEvh4?_xqto1A+(76>nxS0q@tRXHE2%Cwk~EvHLOk${5I)9YPa62I8Dt>uZB+dxxOdhU`_L11mliU;7auf|`Iw)#vnxxd?Q&#nOye!m5km_QLykB;t#=BMYAGzc@k??XToPksP^y#RFBU!;1<;nm;vM8Fu$rUAPM8yb>qB16p&BOyfFbCmb(|+(Ocy5+-6C93GZ&*V;ckhN1B^1fAFn^Y>7E5f5~bF%hlCV)9O)8Nx@1bGcx~4_4vuiPFm3qjNhwu?AgmlRSS`3+5H9HhLJxH#X62KVm(>EEm?f=7MH6#fn}Z+>8l&+uC2v-TC0T4DMV#uY2vu?t7;XUInuAjxJdM_pry(cENWdY(;|8>P=Au|xeVWoKWAJOd{V`K=Y6Xv6(AYg$vET|bzlrGifw$Eo-M#=0{-{=k17<kM!^vA$u!|jqa(%|RZI>8(Vq1aYPK=P4+zYL{+N>Kg(x7D~5d@em3r)gh5{>Bd%eklh=gFXBE_Xb#g);+$)g~vy4i#gkCslXzC~<Z3CA|%Bl^_2SMF<6D?W3W|o(77Hw#MF}qpntf<YCeThUy%j|JlsJf>6PCFW*zF7x*(yd(28xUoCXwtU`yHbIE&P-VFQ+0d{3Uj_ylL9xh!PgPDQ6B?8jCFK)!lbRdrqB8?crV9pCbAxpqs2)j5-6>T1asFtb2u>izre9X%f5X5xIP|6MPGjq`TTK2CdLlA!xP*y(J?6X@HD04=OOld~dq>3pyED%brx@a&rD5`0X$Q&V2)T$73$lmm;par&aMc2yB^=vK-mr^ljs3($~rth}G6(d{sN^LMR&UO((^Noy?6{y+8{~ZZ)#1K8bp$#va=~}Ppi4^S)Wys(_yVp`@#~GMOiO^I)DP7)so0N>XTIs9L4yN`Ntb;+?wVM+WA9|~OVsw*?Dtw0%Mnuooe$kCYA^0N=k3;Q6@YDk~dYyp9i~o@{hCT|`?$r|{4AYdskmYF$9jJUsMJkO4kWBxaaQrKUR4VZ-`d$(Kfq!;Vk1MGU)r%rO7RQo|((gd<TyEt#s26QW{vC!a<?62w&?VG3cW$G^ahx``!Y_tK8eM;Rwu)-7G@dLpJ1fULz+`D50Vq)5FR5jI7R6h{AvbX?)=iQKR1_`(Z{P`B2TV7|_ces-=ElR@ubk0%_PlDx4vP0!`7Z0(kikvP^Av0tgA-pkJoc+wy<BATV*||t)jqArSb?KBepSpsBob7KdX@0@L_PFm#0Cf=rZzTw);2PqU`N)OQNA2(8j2eM?#ooOt)HQBwisfKR@_$nPS3d^wwk|U`gzqjou6Px6zj(PGq0n(E%kKZAq)UqN$C%dsX+J+37Upvd6k=UP~BOopebcE*h<SDNiw3&Sd3iaRfI345*3q`a0<t$9U)`sZAj1@<{&nFaVPAw{=wqWtO?MCWv^TjaE4IJZABn=X7&qqBBU*Us?ALEhofswUJs}_xM#{9$lD)yKrY>-WZpKOXx`!mh?NWx7<k=zq{)T6MThwbQT511V#pCq=1q1avS9Di6U|gnNZ}>z>`z{ZHcvVr+O>adeprE#77$j&9AabX6J`|M-ka{4S^c)L?MXcr@Iy*sW4bAHHUy$Gjt?g~ayIK~g{}NJ%s~Aak>8$_%@fXG<xb@fPg?c5byP?kUeChtL~4$2oq|q33-X|4@d`qJ|Jcf1M5^&}p9EfVH$QFVh_i*jN^t6-nD#dYI2gK9zI4tL6+OZ(IQW%2;y&U>8n^==6SmxM)OL`H^@=5CtIFurP@A4;ck}u!CsmS$PD+P&`NZ*+@MEc!%YEXuf|p3H%M0~lR%p?%HIwyp0RL1;v7-ZJLBfPGaRo~xK$zeK=PvEl7(ujv$F^TaN(`D2SMV;BF{G=nzGm3`tYat5Y*2n1Eb=wDa(c;f!|Y84FMfyi?%@$mKgZ;GTX3FYCphRq!`xJ*oMTMWf5Qy@fg57Otz9t>V~DkX-oeN#Ly;aM4YUW3jM6)(Ec(elvpb!wIvHb2pw#uhVSPBMBHhZ_x}QIrk0+)zG!jGgOGq`aQL!Vkb-L<}o{Qth*#iY86oR?R+?JGj#5H6!Qu_r!z3QFLU&ZHLF;sO@&wNW!&ly)NcggK0upRIKN^4T_8Zjr54<znCY9C{;Gb4IaYc&eYL{J3P{-2pMsq96&oYp@}5{{!b$!dV5O%%$EN$%mn@=80?`A}v~Y6;#pq-^hHTt2Lm@kDQ^!WE%Lcj%?$Y*1M;OycXu${&en9!w`38Jd98r!2ErmQ<?(k;I1SyW?z)(kx)YijYCau!Zd-V8hm_Fyq-*Zz2&B3#-o0`?52Csm=TS3!vMg$6j}*{;xWKJI;Es1RFG0(p5z%$ky<tXc(JFp8fZRTqfz$bBw{=6gxe`Xvzs|lIP?2__*q{e8v<|6G#UB;r&8gU}S4dnXTZ-pY6$e7dS6_7-EG}zw{E348i})iz;D-LE7g6`74~jj>p{2;RtZ4+3RHPI1W_)v;ec$_>yJR6F2Z1m<9`TRCp@piI_PJ@Vbcg*zt0^grV3txG)>(yJ^M08Lk4hPESEnH1<Z#F*&upmM|i;GH87-Solj(Z+#Kc^i{cG`9D6)+B9V-P6)OmJAON*d7>MLBPb;-)Q+eP6`G$;+7~H071g<04z_~=+oQ|A@T6z=9}XJ^Pc0!X7XIW`4cKx{D$F~wB{^__B-o*XT4*ZmEp3?A8W&F&W<HW0PR@yo9ljqQ<k6}hx6w^79BdkW+=W$<>;Rg=$1A>Y<=ag&mzW>_y_UXR8hh%2x`WfhEq(<!_zn7X08nAa>}XhDD9O0>5Un>TvN$ncOqvk)!a8W~Q8f%|A2-RDi9VW8T)Z;@zJ(C@-R*-|fZLgGp>3GLsBr$7-$*aQ)UCX}YYRo4N9jC+8rjDrKkkZc^2<+7k>8A_R>u25P=bV3=g`7icT?g`+_|=YJvov1{+QimV5N9NS~**Q>9vgKe|KIOReoac6yP~+Rn)}l?WDhoI2O1$FtKc8X7M3ez*UpLq~;);du+2m$t+nUc_QP`MSq~#J&2F8i-6vU^Wqt?*%A+uh-4|npN8o%Vv(>K){OFqhNcK6mrK1jqdkdzS?CLb7-x6J&(C=;lw8&(b{Th7!OY)KVAW>V$UlMq)^w~UEJCt)yW)TFASWzQa7;u)=I=ztt!Op9fwx!%c*-}2#4eniCOU5SGE9>dyi+FV=uVmNPoR1rdQ?474{KgU{VbKrZq(L_Yx7rED%$cx;I?=6fGp@%6hW_16Z9@0>M7e>ok%z^5PNXe_<eST-CTg{jHWJfy9yH=*U)+IOmd)JchgLCKFHqNft(^7D%yv6uUKRYpuJrQr}!n~*P6<Rolz==UUjd#L3>IAex^3>=v^BuQ`%B0YkNk7?8{Xi*vr+C=@+IIYG(8HB^2gCMw}9+beoO#K>JidR$NA_Lm#?aSZF-#WaK-#?5cFBw!}wPr0LW?fAbLO_f+r9Of#o|6CYYXy(84!xBoEc9$Yue=J+^K1*IZ-FV~X3J4r_s$V(`zH{JAoC~accA9AdwH?Aq%1(w#pnAZIiBqMrpaAmJq)EpaE_{0oI+9-D>^o0uSO@gr|{v%o=W+U4ImV-lhUpJsi0jG#Ae@+0~?bZ*MRTx0PluQS79ygTRAkZzQa7SXfsU7f(EE?L>(1sFo*_*Mkszo1KDU@Wwr8@F$T;fh8whIJ)(x-l8b(pA=l*d@sq&Gmx0ROK=CD4u;ww+ZCH+IxFFpzv%ZL<o3%~fI{kSJdbt9KcxR8d<1E+lO!tVPR9$z6stp#k3Vrm}8%r+^W;10OsSnGCvzrJf3;M?9oM1=jk=oJxQg!J$W+qP$LBP2P*7AG;sPKbk?Nq@qOOFEOB>*!Qi?qjZM`#xq(I^jr0$=ni@?K?5i`H8$p^pN%;YxmsKfQwdI`_uQH&$gT+GUjv`Wj^=-6VUArBjgD-?+P``u$UIx$C#q-cme)jx_y?buoLgUQ#q2suTjNU)_-J%mJ|Dx98UxB%G;IY|w4LPkJQ^N|<{AzlZ=^yD-@*`ptX66QQe6TcTzJpy4+^<)7tSLO0g{yNEA(b0V9Xp2jlKa%4FZ~_-5L{!JBEidbI+tnl{umU#WRk<3kMlo_G+@=16Pi{XPH%cV>c?E#N-ta&H2I%flKR{YLde+odsfTL|-`3T&PJVu*tSVmlLZ{dTkp8%!+Fpjs$4d{Uq-=$;xD0PkeS56k<{7O*<d$D7nW&Sl2m~M#38;HSar;%J@YVRu|ifzZsH65)wrst0k9$!WcqE(IR(%ab1W8pWKlVUnZ6~yN&p-hc8?$+MBTeLXGu!AFC(sNDktA6_$GKf~T=8_Fg}%Qf(2E{KZ*KI<q!1)pb+Z0jcotB$L9CMCLv|+m2X_U{@pn4?&Wm`jOz8N`G|xOor8qRh!S+<D{9@xg{C3dRYY(G-+I6rg(#DBIOfOxTnU=-JVQi=xE4km>?-&q=jzugBLfXm)9DdU?XS<4lf834xrFh7KgE~wxftz*iY>RPL>GLV?=5QgHpwB5;{!0cWAR0=I?DSdHC4mt>kGZa+6;e>9CfzP-IZY#Rf_Gw#g3uHQAHR;`mSi^+JfS`8ojYu=hq4`u$d=41ng<Rlr?7xKlvqowY60klQFOiv7Y4&M^#?8A$5fH(3%VLfV)p9iw7k;O6`~|FJ%tZiF*2cCS@FokwZdrlYJG?*Gz{1V<6tA{F^sd&qTi<hm}Rc!2me_@q6%Ey7o}GMloRPuM;+=_u}d_ej$!|GlTL6CHNin@h~3HnX?TRXWyWn2vYzMC{}#Ed6XhLjf0t5tQizWK)y2d1Qhb+dW;Je&l$ojrH!RB2c?%&3F8-d??QEUC=IlxbImDzdYPapM&>HOIlbt^ShW!0SQ2Q&HVLp^uSJgXyjA(U9;qsZ#X^X?E+7sE2>*yJ|3>CmBG|VQ8Xa461$(~C?M(5sH;{$XnxJ_OrY|W$Hfx`Ca&eeOKUPI>fmQnW#uRd7~89fx-()>hqRGoYlheAE@WYCwnpjGvu(>!CtgGaN`1P1DdA7GUeqFAL=2o9Lc}QZtCi`>bNTF7^rj{@$7#0*Fh$K+96$=wnlov^%Ky3y11%z+MDTa8@pG`(6$d0WzMWrV@qI7)WvTm>6)-4loCYj}+x=*pQU$FCYG)xB$4zJy-ZPgsa&QZDA6@VUg-~28fpm>waRJCXgck!IrxcWylMOQl|H`cU-@SkYq?$Xc7!NA&M3nC|wkp;~x24rUgDDq;M_9J3lyG)Y#yQ3?h!_YumTaq3iRDIV8{x0#>jY@i0Ig$*OwI>%2nH=4mexnoe6QrSeDUS89}HrEF|b-B4Dmo4{{O=uTHrWKuGL!Kh0nXF)8PS+rF|O|Bi>><&h+8M4>cF|jLd=81!}vgW;b7U8B?KLbv7BnL9)2IvxP{_w9P^hSK|*r@!;R4=j=>aO?T~`^lPz|D_iua9g0~*UIzEX?GVNW5d>@eCChlm7lsHc8V1%uPKJ``$VFkW-Ee@(MR3lWm9`&k(qXkZ=?|_Y>*0~M2hfMhAuSV^QwVR<i%#d}^d+&8&?rpfIPdofwxFsdbsvm2)2kT4Mz4dO^wY;-xYDSGaRzPd%_iHBh?`QMQQ6L0XT&vxQ2Zm(2u3J-ZW!U}_!c%jP<p(?idC|~${AL@M1G6wWrG&+QL3GZ_&=%Ib5ctQ0LMDeFxG3;;=_pud`40{J6Xc0-In8sDoaaRco*d+oQBS2{bmCif#fIg436<laQvzC%|c;N7ad&%Tr;prJ~rx1`}Ir~Rk?FX)CM}}F*{lAVOK>67HYK6rLbp#6_`S`2dh?U`|a*|0*gE^SYr_lZ`<#@L<Z7(MvQS1F@(2GhI&Di{13*(=1QzQ#Ndp2fEl+O2X$`=@-099FwrJLfq%r~kSo=qA6^e&=;i?^a~$^Bwh`Iqsfy9WBnlQ}^ZGc4F<_kPh<Y(AurgjR0wV*yvHadc4(R6ThH&p$%Xp0<ojLWyr5TydQa^*0UiY$yO=QA;F8zU4i;4?_diB{{p3q>XO6(v+j^Q!y+<iuvcow`p!xkdEk0#z%cIqIdj~uIdx>{J6(0*?bdfqXPcSj4<jb*5Lz7cQlp_K6ga4KT>@byfG7O6-uUlnT`E)-rNKz0^cP3<vyWZ%Cb+t{70eJYD48?H{b<?0^^dr;Y{%kumJan_i*n49+^4?<+z_5Ei77;1|o<e@wo>f>IAhN-C1E^#*ns)1JJeq+wjn4hGEeuI`mrDe1c7u>u_-K&H!bAH`;pK0qZx{i*QY=iJ)xVb1;kUe4vtb)2d7(qrV;z{luw60OX?gmvL#|zXS{r+slSKpL5zh;F=fv$M)!95fE1#19+rF>}Nc1=qrnCtBwV_C*+=#lMbrAti$cVq^yT)}HFIAMJ1<`{n>K!~^@;5b-wiJtU}A1;_=#IdrM+(;|6_KC*hK?oQ{BqU9SopQGbJywHKg7S-wNF%0na@Crw2Gy~VI9bylRljS;Uv?EOVn81gG1!|r_}jOI0A=%YdD}%y=um)w0&u>bzTh%I_vd5Qn$E`>%9^2}u)q$Mv_!(y5scTW+)eXCR|_(%5ad8TXP41uM0{N6uBzGaQqeJp$rKP2)mQi%-Y6Z2-Hd|eDx#P5Ae$;nV6j7q>kqoUlmG>oV+E;Y?yG4@*uT(;!0#+*ECGZtPiWw7jW3}zRaJOLHXz1I>)ekeM0*ma-MmjnR|oDK<C34&^(6q6qxw~O#2K|Y`2&G};C)@kkobVvt-?<datGqH7~h_JwK_yO?Fz`dS)MMoN~-6~=847})n_CnL9YT}C*P-J4|88l{3XQ}4UP>d-vK2@mlh!2IPo<eWnPQ2%yeROCf>|{2YcICsx9il4a)}}AnpzmDfh-`unRoAlDmmUz*$g}vAVFMpCNU=<KkN$Q=uJx0+9e{Jnx+e{N^dx)+45uF{-YjgEd)d#d={8Mg~B6LK(3_T==ap6qgj&M>dm?!HOVQ4-xR-RmOArKkGtISmzF|1~<OD@!di*v6=~s_2s{J#I`r`VEy4{u6IU72mBICiP`3~tSvMoWfk^JFcA>iDY+#TO>(U1{i{#Sr?#0xc-~oStx1%CNI%&cL)^E122esR4sF>Yfq6nZp8WCUt3BchrQ>Y;C$$19%!I~=NpoXNW5NYqHl?WE4S=&w+>szF>pHQ(zpwRvGloWS123|qORFl`p}EA()KNMA7^a?l<*UR|Xt(XrzT&Wu5dpxNg|^aSA5*={BfYbHgLE>o8;HQ<6z{KfFa-6S?)G#?KdkeJQ%FJQ<ml$Q^x-a5i(H5ks9p`wgODpoVkKq>IU%_W;^7gD4RnQ7xpJAPT#G-GMIkLxKe9H)mef|s9y^^7V7AAvz%dI~6a}D|${EO#C)~hk#lDlW*6StPXRA*7(|7|^lj?B~kgUq1EDT}3qbTk0?*tDRmQJEQKhX^L`;g@*g;1fVE!glhwIgk}Z;=o>s>^C{hCSk}rJr>b#r?RyQ#lh=I<$0bJ{KG(1XsJZ{qHBe!I(^Il!Svu#HFB0EhS5|gqU&dZ3yTp4dzO`@}tzF;Z-ndu$GAkb+?;C>|S3hi=Xuv>#TG|%AvA00_YvGvI4<SiNcu6-6`q+%`e=_18I*S=61}~V~wEC{f|Ad1c7ZjYe0`GukqeJBPrBC2=iVm9=>8xe=nV@kqcRM3=V3}ED#@qQ7G=OV<13p<bSvS(h?b>)artH@mF>@f+om!i$S&YVROnYN{nZ(z<XX@m;50$T_{ZfLqM4SW@U|F_Th2D0j$6ulcF@IQjRVK>P`5}2?2k<77H1Q=R?LrH<sc7f=LnzW@T6H-~)=T3{%_AV&1b@yVAnkjZeSGs^kiNxR0J3)3DkMzI2ro10(R~ie4?eqlWmL-#=K5+46~8ob_Ahp#Pde7VwYe!!B^Y6ZY~=WGi8(bBMm^{$Yo*YJvbI7TQQhQlIIg=UH5Qp78Y}+8X!Au=$cxDTAYs+|{*#zYG4LN6AqTGGXcQeV8tVn1&D7=?yE(z_pG(c>nVd5x_neAfQ!MFiZGSv`2q-EC@f;;nf*&qD%uSrmwH)N-*n}zS?yP&SW|*Iu!>$zs&v%tCKF9f@%zqr~Z7iiNKlNm7E!K-`^tv7kMjiu9uEMOw6wqy^JtoYW<#5Phy71kQ*#S{2UqQQvFQ!!cAlnP%wS7`FWtwK7T8Z8e>^P4tzeJLrOn}i(Lmm8SeVivnlzD&?2Xi#aS~4A%J{w(p3WjD4ars)LFALLcnE(4*bL&>Zk3ptPOt&(i!_)wB6JBf~o|zhgsEcf`p3E0`$w!3^(P$2pr%M?aJ`gT#d5JDgd*>KP{i@(_RmOQaU`B9aiGNW1IzGBE`aVFIy-BT+=tA1ywK_jP{?$JXN8~8HtEMQdI`17F9jTYBVKtQ$5RiqPmNR311id9GiII*loIrO^6BX@l5oIml%*IIE};0*#&5~&E~2t2U9TeYGB`3!Y<~Xi)~xWfmmS*oV?Dg2T-r_R%~!kyx|)n8U28GNIJ%6!;-*HjtpqnI)2|;+}pt+l5Ffc(dcQC1O8rcmRSRJ)xoE6#Z47gA<cw<KRY!%A%(<~44%2LAT-2Fd@rV%SVH+qAyv`7Zp>Aa{+_^3jP#NA*V}h8P<tez=a35WMN&{Z5<>Z6B6qI=^R4D$?UJN|BtQlDl|F7!czL|H2c}JAJ?q1Lj?&1nk&=;e7CVL!dr)G%P@el#I!)A~I(~vW`Nnku2jXZ}MMe97XF0FlnvDNF9X$>sU61DLxIruNP@4|LX=}Ald9%Wjxs>d_CM5le;rL>psIS)>wbL!a95X+!sNfmO^9sLR1jq^WxghCqSxv774h<pS4$fGX+75?N98id0E=WIeqLjTT@+Y)hZpKSx9#e@Y{aM|C%$+hl9lgX9H2`Va{H{N0q2#W)(W6Y>ncmmwR8VDU1C8&<cfL{$%rSDsTndCJ2knD3ph`od5NmkR;3>0nk6IMqY`t|XKq43GG6UOyk8-DYz15jkfj%?ifIgc0A7w>iGb71Wqr3_f=0x+r{UTO)ZoB+p?F{9kxUR)5+CP?gF~GE1LFal^g^iIEIpvl(AKTEu`nDDo-;`0>VMGV&Gw%wL9^LaI%IYf3RNZQ3$SR(*HTLH*t8X%kA%V9IITc3gyA%5<$GhL`w}1y3zFn9L{fkPIA=j!=h-1!hzC~BU5*THn!IlyHIE!JGJN@o4pQ@+uWvCe%irwaP9e~4D>wzG8p`b_k_fsw=0$P!(oE}uJKF}H?t?g*Dz$`GmPg81idyOy@8%_6WxNMzo=M29BFKTu<PVsG#CeECXgYR`qJP{3AB(Wn-%Sd>tD*JWV0EwI7Su%SNmYpLp`l2o?0?xEb8-W;ugf7Q|P>64TS{9FHqP~rpcF`Xq>>A>_=<Yoz>_p7YH2Bw8Qg%{LnJn?T1zzW`NY(znCV^0HeR1W79e1aDBQ!7FH<FucrO8|8{wyH|SlRp|+S0`hoyiE&TGV+mL6QYjjyjy8so#hON9KKqU0LrIA&&@N3>FAa&zvi6VgbBV&_#KGbNdKC`!kQ=)4PT4EebFl4mUTcNUUc7Nlo2%AEi2y1FpjONp&kQ*EovATzby=mDM^p?dE^i@DyCtZ4hx8_{W}fD0&jxfAJ@lPLSyh+vi(ID=J6qlXKT`?3^b)khmE#@Y%@<HRAvK3=+6ofA62(;VkRgq5jEYnZ0}SOLQk~`v_lIU%99vlt!$!U9vh&5V{A-+q9^--Vj^Q$8>?^rmg|sHJuJ_Iaa@+<+kOhr!4ybgZclu)k<6x&>SS*n2S>acXX?Ytun^}j{!E>=<uuXT$Asu@Ry1Hz6Rc-d(TSd<Q-74PEXpo_OISZ_?~;U=(-BEtt`hMis|;3;04leTvo-U8>CB7c-|<xP?Hcbpk;;&QLuIB&Dw8k>-?W)<Eof3fJ_Zm!gdFgnzg$9S6VbNqoC#Xxdv5~gKs+`oA1!4(d-S1{nvM?i<fk3s;k4n^VahR#2W0c&aonQa3;l!MP|c+2}IWX)r0s50s0o8n{<7Yym*|fg2Xslf^!ACTNU>0oPpWVkT^S;IKi?FNb+}YJ+lF`*la<!7y~&luH%7x7S4oM9naP_r}mN1)LEI?x7Ws|o7YIddLBv8WLzXAv8~NL0L#<nyu%-&Xao#Cr8Ho14z>Y8Vs+>d2SCN?atN2dD3KFjiZLBRz)w5l3`D;fxG5k`NmwXVqkl9m4dsv4_sd){r6|!Ktc<V+(X79`4Wiw0)#7d)#f!}b539EFU6g;s<uv<ca=GzO0Pz6b_xgKZlQh(dp=>qhs&rTkIQ9ARJT*QST)Dq6r*DSZG<gs%<(zIIDDY1ZwJJJRcAATW2%xdpdV)zOA|#f<{e9N;901PitRJ$GiZ4J4JDNCS%fF9KeWrMxpoBQFnh|{KWq#4%`P>}D3WVAglsGa(sbeq6gK?qXt}MugCGH!Yh+RO7gG&AE$Y%YhLh_x(HbB`aZ_o_UO>UtexVb+M)o7+i?=l8;1DDe4;Tv||KPtSIXH0QzjSEyg(2PG70Eeb~RNNpT2i}auSSK8C04XTUo7y6ZL5dl|QD6nQgR?9J+%*;WjKE!xDB$I2IQpkWY#{PiT1*CrSi(Y6#sJFeiC82lZ=$*+b;s-7Ybbw!Dq^XWP{%K#lG2}RN~zq+0p?j4;l3XSBinsaqhY)Ytu9G9dIBAgq6Qf{tb0<u27>a3*JBsFr^%wZYt3TFdZ;T3u&nz&e|k)VqNIOX8c!nahAM5S#z0SM6f<Kf&T%OX8)oOCHFNYij=@wqZg*g8(o*$rnmZ6{7YyG`32Z}m`_=urX&7pAX--vpigLdIM~Ev$3%!2j8F4y9$<$mkJ$dwWKKI6>YaTgh>B=2YnM4DA@Q=iaPna0PNL9KCQ}C5)L$A)1GW*6`LpCDZyh#Qtzt2`bP1frOaqD6FPGu^u)#(Wn8;<yG*~OL$uq!%jJCCM;@d-0pG<1;PW9X|)oTnjL>|X3M<q5C6qCcg)`^ZT*l9IBsHW71484x(42sUa*uBP%0bzn>qQR<Tgs~+IBQlQ`8a!Jy%KTD#y>g?F}=f<t3XkfwNX8D3fV9~TsTrPXGFN^|ReP7%SuvKmEva!}aN9_xwPE^gGX|C3X>tQaI^m3+$2jiyHWoYA{1tJdg#Tz^|m41#2O#`rMI4+hkzKH)fE2BnD-Uk<vm2CELd^D_PwSBWSF0+|!FN}+R4tq_T{RJ`WyQIXECBwkKUMTxh(uPoCsFl`Z?HUlz0qjc~A>OzitidS+%wD%mT@Tc**34e1U-Mmc-2t$Z=iR7)ZXj1$9FR-01lWiM3=6!(BQ6Drmh$&@5$NIo28y%kOs{%J;_Lg!A&vLbgLF^DVci;<W7MpqlX473|Mf5U!<}qj`&C3@YF#t9zdX%^S)?XPoyRdQpU;0OrsrQgFq4&fyJ8TwGLr8&<~(BxGd>Y~+dDs!cTbS_98QZ}lmyr-l`_=R<(3(VSONBEWA_~GYMdFL=8n6Oz=+a-`so}nEL_C))i~=J3Hq$<vgc}K%G|7Bg2MWkguI&~-Yq_yHz&`-eNt9nv&ds#iMvZ6;wsW{CkMINwvHdxj5SrdM`i8ar?98a4cCmBuL6y3Bb4(knlJ5HqTT+e4EzP|qSH0yOY7!s=glFJEue%@(qq7KkWSD1Cf#8M9iv@8;i?N4SH>mz1P@1EjRPS0;FDZRT^R0&hA&_tJS$+wy-Y)PcrN{I5>>N5_OC++C(>B}J_D8h7EcF-n-AD{FWN0C^4G9(lsCg5O+5Ij)1B48uUvXin}o=T4N({4eFic4IrA!;yq7mvBYZPGO0`oU)dCEO!O^_Hrz3u{k>%zzUvq0lg!t`@upurVYpQ5~31bi^r+@}Wgel}rhyXgG8B|*^W?;0pF<1#QzUR)-o{vh^5LHfQqL#%5@5TlbwV{3A^kgRzuox)O-UBS^D6>S=0aQR41cmaDb<@xw65tW3?^Brku|lQs8aykyfYb<J^*m20@B;4xhNggMY0#|q7Ux@^eV}1)Po#WZqoP-;KZL*t6rt-kg#F;&1k!xgoh(=H3v5&O%5c@;a#A_jq;r`g)9u51YYvLqJm{Mgye*?lIYy1WW@?<`F?np4r=_*pzMM`K8k@*s1|4nKoumAuY4SG-P3Kn48lCtG8{lc;fq&%V3<x+R@#>-mj7O=A=tm0olnd8QD$RruND`CXPxIGaT2hy6)BWxs6~8z|_lc5iF8U~yJ!lq9x^fUhS2KhW!%d7k25{37=hj;5%L|rrL#RSkn#h|dDg;}DRmEOprV{@6i?y$&At#Ad(HT9wg$wC1&>LXoldNlGIGH$#6K?hwUdz?iP@9?P9_zWg30WR>yG5ZSJ}lY9U~=Nk!$Am-sQV4#BqXO3$j(0x%2q4@Ds&@^D-bmo%>j&CMtup7%-}VFNFW8Dqlxe6AD60_md756rt(8(Kt@Qo#9=D}$TD}<pwDXKO1fL1CL@!?SY^$LHrCRWI1m5;",551678),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",24705},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14258},{"Aurora",8729},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",56874},{"Dynamics",27658},{"Geometry",149141},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99222},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89382},{"Mix",24138},{"Display",29408},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49649},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",112303},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",13849},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",56666},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10330},{"Works",39053},{"Auction",20758},{"RoomsData",13994},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
-- A server ModuleScript has one instance for both Server and MidtownService.
local caches={}
local function requirer(g)
  local cache=caches[g] or {}
  caches[g]=cache
  local function req(m)
    local n=m.Name
    if not MODS[n] then return require(m) end
    if cache[n]==nil then cache[n]=MODS[n](g,m,req) end
    return cache[n]
  end
  return req
end
phase="server"
local serverOK,serverErr
do local game,script,require=ServerGame,REAL:GetService("ServerScriptService").Apex.Server,requirer(ServerGame)
serverOK,serverErr=xpcall(function()

local Players=game:GetService("Players")
local store=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
local net=store:WaitForChild("Drivers")
local R=require(store:WaitForChild("Region"))
local Boutique=require(store:WaitForChild("Boutique"))
local exhibit=workspace:FindFirstChild("Exhibit")
if exhibit then exhibit:Destroy()end
workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-6.4*60)
local last={}
local carAt,carStamp,carBearing,damageAt={},{},{},{}
local db,changed,pending
changed,pending={},{}
pcall(function()db=game:GetService("DataStoreService"):GetDataStore("NYDVideo_1")end)
local function validPrefs(n)
return type(n)=="number"and n%1==0 and n>=0 and n<500000 and string.match(string.format("%06d",n),"^[0-4][01][0-2][1-3][1-5][1-5]$")~=nil
end
local function flush(p)
local n=changed[p]
if db and n then
local ok=pcall(function()db:SetAsync(tostring(p.UserId),n)end)
if ok and changed[p]==n then changed[p]=nil end
end
end
local function park(character)
local root=character:WaitForChild("HumanoidRootPart",15)
if not root then return end
root.Anchored=true
root.CFrame=CFrame.new(0,-121,0)
local human=character:FindFirstChildOfClass("Humanoid")
if human then human.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end
end
local function join(player)
if db then task.spawn(function()
local ok,n=pcall(function()return db:GetAsync(tostring(player.UserId))end)
if ok and validPrefs(n)and not changed[player]and player.Parent then player:SetAttribute("NYD_Video",n)end
end)end
player.CharacterAdded:Connect(park)
if player.Character then task.spawn(park,player.Character)end
end
task.spawn(function()require(store:WaitForChild("Midtown")).loadCityKit()end)
local VXR_ASSET_ID=71720379915026 
local CAR_ASSETS={ 
{"civic_v3",82862205562321},{"e46_v3",112321609286530},{"challenger_v3",116080640027209},{"porsche911_v3",85252807530005},
{"gclass_v3",91623044413628},{"wraith_v3",133667030597481},
{"taxi_t3",106885601951009,76538950066650},{"corolla_t3",110781600757080},{"gourami_t3",108773174079810},{"gclass_t3",71737591111715},
{"sprinter_t3",89368736876977},{"eurovan_t3",74704063704278},{"police_t3",102330280007088,124277218124135},
{"r63_sirocco_v3",85508825399474},{"r63_velaro_v3",94910244188112}, 
{"coupe_v3",116432893882800},{"iron_v3",116642714159329},{"lt80_t3",122388115410516},{"sw80_t3",76960100584512},
{"urban_t3",100658772454668},{"lb85_t3",108991830147542},{"cq89_t3",75301856154489},
{"asti_v3",131159107768452},
{"canyon_v3",108605313459166},
{"phoenix_v3",113487691575890},
{"rod_v3",117950255861779},
{"saba_v3",120765398698151},
{"tozzo_v3",92949623586598},
{"zhiga_v3",85743566591654},
{"carter_t3",116643469162594},
{"chapman_t3",70504027396228},
{"illinois_t3",101484760155374},
{"kiri_t3",102941475789177},
{"lct_t3",117777501079158},
{"murphy_t3",71843190566749},
{"negot_t3",123425639811103},
{"police97_t3",121996684561384},
{"taxi90_t3",80135179598850},
{"travel_t3",138879300286997},
{"trinity_t3",115256508783002},
{"ace_t3",137199708812648},
{"alamo_t3",105975530190104},
{"ambul_t3",106487982449059},
{"kirir_v3",121849561342820},
{"sialia_t3",126072590388824},
{"vantor_v3",117793267087778},
{"kaveria_v3",77624891592646},
{"regent_v3",83704358779874},
{"maywald_v3",86630857656368},{"hai_v3",108089482077953},{"sonder_v3",99176009620482},{"kaban_v3",116432433960074},{"suprema_v3",77628996995264}, 
{"spectra_v3",132545998687340},
{"aervelto_v3",71115197709801},
{"serafina_v3",133954658790542},
{"valor_v3",95349300600807},
{"torvane_v3",81590591234816},
{"taxi_lod",100653356966329},{"gourami_lod",118850934722749},
{"puck_v3",84645062368667},{"puck_t3",70998231222529},
{"kasten_v3",100771786350352},{"kasten_t3",118507241477369},
{"stamm_v3",126099077597107},{"stamm_t3",132530776949418},
{"lord_v3",75949447459073},{"lord_t3",134333636298854},
{"treff_v3",134132042869070},{"treff_t3",133793338969762},
{"funfer_v3",113503418837218},{"funfer_t3",72727572776793},
{"sek_v3",112311425013659},{"sek_t3",72488774990353},
{"evo30_v3",118981452664983},{"evo30_t3",128916967974115},
{"bastion_v3",104429350578300},{"bastion_t3",100206898831469},{"btr_v3",94746701368135},{"btr_t3",112963829106408},
{"bolide_v3",84413552283449},{"bolide_t3",118621280822007},
{"ramp_v3",75685831042695},{"ramp_t3",128941276401834},
{"gun_baton",88602805043043},{"gun_chainsaw",82978143598373}}
local CABIN_ASSETS={
{"cab_hai",107095390712174},{"cab_kaban",80660952078214},{"cab_maywald",140693763028005},{"cab_sonder",77273146623242},{"cab_suprema",102630712020487},{"cab_kanzo",92145131054638},{"cab_ironvale",81086833361816},
{"cab_braunhof",82132736361804},{"cab_rampart",80099061750257},{"cab_miravo",81852106372965},{"cab_zuffen",134874937682043},{"cab_gelande",79428565087500},{"cab_sovereign",84095264557415},{"cab_vantor",131596442143230},
{"cab_regent",71225949679157},{"cab_serafina",136943183396565},{"cab_valor",122011599463660},{"cab_torvane",130920255101757},{"cab_kaveria",118844076051048},{"cab_aervelto",115156774491707},{"cab_spectra",136929408899622},
{"cab_taxi",140001348063114},{"cab_corolla",127139580081220},{"cab_sprinter",92896559420833},{"cab_eurovan",83424096442506},{"cab_gourami",129104825674976},{"cab_police",93973725033420},{"cab_lt80",98054237132968},
{"cab_sw80",116342543198599},{"cab_urban",117231627414468},{"cab_lb85",139407524184433},{"cab_cq89",96499182587575},{"cab_taxi90",133701872060480},{"cab_alamo",135141247728650},{"cab_carter",122046481481182},
{"cab_illinois",134761510307623},{"cab_murphy",113042586063871},{"cab_kiri",122629642785323},{"cab_sialia",110108499624276},{"cab_trinity",98003510568769},{"cab_negot",118311029735678},{"cab_chapman",80091906236598},
{"cab_ace",117717188400454},{"cab_ambul",94018149774780},{"cab_travel",97186480276457},{"cab_lct",101085981122711},{"cab_police97",91023901958949},{"cab_saba",132802444043856},{"cab_phoenix",102550042828597},
{"cab_asti",82696892522078},{"cab_tozzo",101665744889293},{"cab_kirir",129236999347188},{"cab_rod",129437962338681},{"cab_canyon",112899511802737},{"cab_bastion",100310749874872},{"cab_puck",94946794031702},{"cab_kasten",112042969162574},{"cab_stamm",112736892149945},{"cab_lord",96901247509524},{"cab_treff",117954197443720},{"cab_funfer",123170913039840},{"cab_sek",90330539896830},{"cab_evo30",133353168102389},
{"cab_bolide",87163132401822},
{"cab_zhiga",125367391851866},
}
for i,a in ipairs(require(store:WaitForChild("Rooms")).ASSETS)do table.insert(CABIN_ASSETS,i,a)end 
if VXR_ASSET_ID>0 then
for i,a in ipairs(CAR_ASSETS)do if a[1]=="r63_velaro_v3"then
table.insert(CAR_ASSETS,i+1,{"r64_vxr_v3",VXR_ASSET_ID})break
end end
end
local SIROCCO_ENGINE_ID=107009182757896 
if SIROCCO_ENGINE_ID>0 then
for i,a in ipairs(CAR_ASSETS)do if a[1]=="r63_sirocco_v3"then
table.insert(CAR_ASSETS,i,{"r65_sirocco_engine_v1",SIROCCO_ENGINE_ID})break
end end
end
local Force=require(store:WaitForChild("Force"))
for _,a in ipairs(Force.assets)do CAR_ASSETS[#CAR_ASSETS+1]=a end
CAR_ASSETS[#CAR_ASSETS+1]={"r69_jet",136758512464517}
for _,a in ipairs(require(store:WaitForChild("Copter")).assets)do CAR_ASSETS[#CAR_ASSETS+1]=a end
for _,a in ipairs(require(store:WaitForChild("Guns")).ASSETS)do CAR_ASSETS[#CAR_ASSETS+1]=a end
local fashionN=0
for _,a in ipairs(Boutique.ASSETS)do if a[2]>0 then fashionN+=1 table.insert(CAR_ASSETS,1+fashionN,a)end end
local shelf=Instance.new("Folder")
shelf.Name="NYDAssets"
shelf:SetAttribute("FashionReady",fashionN==0)
shelf.Parent=game:GetService("ReplicatedStorage")
task.spawn(function()
local insert=game:GetService("InsertService")
local fetched,nextUp={},0
for _=1,6 do task.spawn(function()
while nextUp<#CAR_ASSETS do
nextUp+=1 local k=nextUp
local ok,res
for try=1,3 do
ok,res=pcall(function()return insert:LoadAsset(CAR_ASSETS[k][2])end)
if ok then break end
task.wait(try*1.5)
end
local fallback=CAR_ASSETS[k][3]
if not ok and type(fallback)=="number"and(CAR_ASSETS[k][1]=="taxi_t3"or CAR_ASSETS[k][1]=="police_t3")then
ok,res=pcall(function()return insert:LoadAsset(fallback)end)
if ok then CAR_ASSETS[k][2]=fallback end
end
fetched[k]={ok,res}
end
end)end
for k,entry in ipairs(CAR_ASSETS)do
local name,id=entry[1],entry[2]
while not fetched[k]do task.wait()end
id=entry[2]
local ok,res=fetched[k][1],fetched[k][2]
fetched[k]={}
if ok and res then
local model=res
local inner=res:GetChildren()
if#inner==1 and inner[1]:IsA("Model")then model=inner[1]model.Parent=nil res:Destroy()end
model.Name=name
if name:match("_v3$")or name:match("_t3$")or name=="r65_sirocco_engine_v1"then
local ref
for _,d in ipairs(model:GetDescendants())do if d:IsA("BasePart")and d.Name:find("REF",1,true)then ref=d break end end
local k=(ref and ref.Size.X>0)and .2/ref.Size.X or 1
local margin=3.7/k
for _,part in ipairs(model:GetDescendants())do
if part:IsA("MeshPart")and part.Name:match("^[SQO]")then
local half=part.Size/2+Vector3.new(margin,margin,margin)
for _,b in ipairs(part:GetDescendants())do
if b:IsA("Bone")and#b:GetChildren()==0 then
local ok,rel=pcall(function()return part.CFrame:PointToObjectSpace(b.WorldPosition)end)
if ok and(math.abs(rel.X)>half.X or math.abs(rel.Y)>half.Y or math.abs(rel.Z)>half.Z)then b:Destroy()end
end
end
end
end
end
local bones,boned,meshes=0,0,0
for _,d in ipairs(model:GetDescendants())do
if d:IsA("BasePart")then d.Anchored=true d.CanCollide=false d.CanTouch=false d.CanQuery=false end
if d:IsA("MeshPart")then
if not name:match("_t3$")and not name:match("^r6[89]_")and not name:match("^r7%d_")then pcall(function()d.RenderFidelity=Enum.RenderFidelity.Precise end)end
meshes=meshes+1
local n=0
for _,b in ipairs(d:GetDescendants())do if b:IsA("Bone")then n=n+1 end end
bones=bones+n
if n>0 then boned=boned+1 end
end
end
model:SetAttribute("Bones",bones)model:SetAttribute("BonedParts",boned)model:SetAttribute("MeshParts",meshes)model:SetAttribute("ImportedAssetId",id)
if name:match("_v3$")or name:match("_t3$")or name=="r65_sirocco_engine_v1"then print("[NYD] asset",name,"meshes",meshes,"boned",boned,"bones",bones)end
if name:match("^fashion_watch_")then
local ref=nil local cubes={}local names={}
for _,d in ipairs(model:GetDescendants())do if d:IsA("BasePart")then
if d.Name:find("REF",1,true)then ref=d end
if d:IsA("MeshPart")then
names[#names+1]=d.Name.."="..tostring(d.Size)
if(d.Name=="Cube.001"or d.Name=="Cube001"or d.Name=="Cube_001")and d.Size.X>0
and math.abs(d.Size.X-d.Size.Y)<=d.Size.X*.02 and math.abs(d.Size.X-d.Size.Z)<=d.Size.X*.02 then
cubes[#cubes+1]=d
end
end
end end
if not ref and#cubes==1 then
ref=cubes[1]print("[NYD] fashion normalized imported REF",name,ref.Name,tostring(ref.Size))
ref.Name="REF"
end
if not ref then warn("[NYD] fashion reference missing",name,table.concat(names," | "))end
print("[NYD] fashion source",name,id,"meshes",meshes,"REF",ref~=nil)
end
model.Parent=shelf
else
warn("NYD asset",name,id,res)
end
if fashionN>0 and k==1+fashionN then
shelf:SetAttribute("FashionReady",true)
print("[NYD] fashion queue completed")
end
end
shelf:SetAttribute("Ready",true)
local nextCabin=0
for _=1,4 do task.spawn(function()
while nextCabin<#CABIN_ASSETS do
nextCabin+=1 local entry=CABIN_ASSETS[nextCabin]
if entry[2]~=0 then
local ok,res
for try=1,3 do ok,res=pcall(function()return insert:LoadAsset(entry[2])end)if ok then break end task.wait(try*2)end
if ok and res then
local model=res
local inner=res:GetChildren()
if#inner==1 and inner[1]:IsA("Model")then model=inner[1]model.Parent=nil res:Destroy()end
model.Name=entry[1]
model:SetAttribute("Parts",#model:GetDescendants()) 
for _,d in ipairs(model:GetDescendants())do
if d:IsA("BasePart")then d.Anchored=true d.CanCollide=false d.CanTouch=false d.CanQuery=false d.CastShadow=false end
if d:IsA("MeshPart")then pcall(function()d.RenderFidelity=Enum.RenderFidelity.Precise end)end
end
model.Parent=shelf
else warn("NYD cabin",entry[1],res)end
end
end
end)end
end)
local HttpService=game:GetService("HttpService")
local PRICES={kanzo=0,braunhof=45000,rampart=65000,zuffen=140000,loft=25000,studio=0,penthouse=150000,
hudson=280000,park432=350000,chrysler=420000,empire=600000,parktower=900000, 
smg=3500,shotgun=5000,rifle=9000,ak=11000}
local WEAPONS={
pistol={title="Glock 17",damage=30,rate=.15,mag=17,reserve=68,reload=1.6,spread=.011,range=270,speed=1340,zero=90,kick=.018},
makarov={title="ПМ",damage=28,rate=.17,mag=8,reserve=56,reload=1.6,spread=.013,range=230,speed=1130,zero=90,kick=.020,price=900},
m1911={title="Colt M1911",damage=46,rate=.2,mag=7,reserve=49,reload=1.7,spread=.012,range=260,speed=900,zero=90,kick=.030,price=2200},
snub={title="Colt Python .357",damage=82,rate=.42,mag=6,reserve=24,reload=2.45,spread=.010,range=340,speed=1580,zero=90,kick=.052,price=4200},
taser={title="Taser X26",taser=true,damage=0,rate=1.6,mag=1,reserve=20,reload=1.9,spread=.002,range=38,kick=.01,price=1200},
smg={title="H&K MP5",damage=22,rate=.062,mag=30,reserve=120,reload=2.1,spread=.013,auto=true,range=430,speed=1440,zero=120,kick=.007,price=4500,black=true},
thompson={title="Thompson M1A1",damage=27,rate=.07,mag=30,reserve=120,reload=2.6,spread=.016,auto=true,range=380,speed=1010,zero=120,kick=.012,price=7900,black=true},
shotgun={title="Remington 870",damage=13,rate=.85,mag=7,reserve=35,reload=.55,shells=true,pellets=9,spread=.055,range=165,speed=1450,kick=.05,price=4800},
saiga={title="Сайга-12",damage=12,rate=.28,mag=5,reserve=40,reload=2.5,pellets=9,spread=.06,range=155,speed=1450,kick=.045,price=8000},
rifle={title="M4A1",damage=33,rate=.066,mag=30,reserve=120,reload=2.3,spread=.0048,auto=true,range=1500,speed=3240,zero=360,kick=.010,price=11500,black=true},
ak={title="АК-74",damage=37,rate=.078,mag=30,reserve=120,reload=2.6,spread=.0066,auto=true,range=1400,speed=3240,zero=360,kick=.0135,price=12500,black=true},
tigr={title="СВД",damage=78,rate=.42,mag=10,reserve=40,reload=2.8,spread=.0016,range=2600,speed=2990,zero=900,kick=.034,price=16000,hip=.035},
polar={title="AWM",damage=165,rate=1.25,mag=5,reserve=25,reload=2.6,spread=.0008,range=3400,speed=3290,zero=1500,kick=.048,price=24000,hip=.045},
minigun={title="Миниган",damage=30,rate=.05,mag=250,reserve=500,reload=7.4,spread=.017,auto=true,range=1500,speed=2970,zero=240,kick=.006,price=0,pass="minigun"}, 
belt={title="ПКМ",damage=44,rate=.076,mag=100,reserve=200,reload=6.9,spread=.0095,auto=true,range=1900,speed=2970,zero=360,kick=.017,price=26000,black=true},
grenade={title="Граната Ф-1",damage=125,rate=.9,mag=1,reserve=3,reload=1.05,spread=.02,range=150,kick=.006,price=800,arc=68,radius=15,drop=71,black=true},
six={title="Milkor MGL",damage=115,rate=.5,mag=6,reserve=12,reload=5.8,spread=.012,range=700,kick=.044,price=39000,arc=230,radius=13,drop=36,zero=100,black=true},
rocket={title="РПГ-7",damage=260,rate=1,mag=1,reserve=3,reload=4.2,spread=.007,range=1700,kick=.075,price=31000,arc=430,radius=20,drop=12,zero=150,black=true},
ar15={title="AR-15",damage=33,rate=.13,mag=20,reserve=80,reload=2.2,spread=.0048,range=1500,speed=3240,zero=360,kick=.012,price=7500},
uzi={title="Micro Uzi",damage=18,rate=.052,mag=32,reserve=128,reload=1.8,spread=.02,auto=true,range=320,speed=1250,zero=90,kick=.009,price=3200,black=true},
obrez={title="Обрез",damage=14,rate=.3,mag=2,reserve=30,reload=1.9,pellets=11,spread=.095,range=95,speed=1350,kick=.075,price=2400,black=true},
molotov={title="Коктейль Молотова",damage=30,rate=.9,mag=1,reserve=4,reload=1,spread=.02,range=140,kick=.006,price=350,arc=60,radius=9.5,drop=71,fire=8,black=true},
baton={title="Дубинка",asset="gun_baton",melee=true,damage=40,rate=.55,range=7.5,price=300},
chainsaw={title="Бензопила",asset="gun_chainsaw",melee=true,damage=20,rate=.12,auto=true,range=7,price=4000},
}
local ORDER={"pistol","makarov","m1911","snub","taser","uzi","smg","thompson","shotgun","saiga","obrez","ar15","rifle","ak","tigr","polar","belt","minigun","molotov","grenade","six","rocket","baton","chainsaw"}
local Atelier={}
Atelier.showcaseParking=setmetatable({},{__mode="k"})
Atelier.showcaseIndex=setmetatable({},{__mode="k"})
Atelier.Guns=require(store:WaitForChild("Guns"))
do
local A=Atelier
local Guns=A.Guns
for _,i in ipairs(Boutique.ITEMS)do if i.gear then PRICES[i.id]=i.price end end 
A.limits={molotov=12,grenade=12,rocket=8,six=24,belt=400,minigun=1000}
A.cost={molotov=60,obrez=8,grenade=110,rocket=430,six=185,tigr=18,polar=20,snub=8,shotgun=6,saiga=7,belt=3,minigun=2}
A.ext={}
for kind,w in pairs(WEAPONS)do
if w.price then PRICES[kind]=w.price end
w.pellets=w.pellets or 1
w.limit=A.limits[kind]or(w.reserve or 0)*3
w.pack=w.arc and(kind=="six"and 3 or 1)or w.mag
w.cost=A.cost[kind]or(w.damage>=30 and 4 or 2)
for _,n in pairs(Guns.ROUNDS[kind]or{})do A.ext[kind]=math.max(A.ext[kind]or 0,n)end
end
for id,cost in pairs({felsen=89000,sundra=76000,warden=185000,gelande=175000,sovereign=320000,miravo=95000,ironvale=38000})do PRICES[id]=cost end
function A.fitOf(pr,k)
pr.life=type(pr.life)=="table"and pr.life or{}
local all=type(pr.life.guns)=="table"and pr.life.guns or{}pr.life.guns=all
local f=all[k]
if type(f)~="table"then f={on=k=="tigr"and{opt="pso"}or k=="ar15"and{fur="fsan"}or{},own=k=="tigr"and{pso=true}or k=="ar15"and{fsan=true}or{}}all[k]=f end
if type(f.on)~="table"then f.on={}end if type(f.own)~="table"then f.own={}end
return f
end
function A.tune(pr,k)
local w=table.clone(WEAPONS[k])
if w.melee then return w end
Guns.tune(w,k,Guns.clean(k,A.fitOf(pr,k).on))
w.heat=({uzi=.032,ar15=.03,ak=.047,belt=.032,minigun=.012,saiga=.1,smg=.041,thompson=.042,rifle=.046})[k]or .05 
w.cool=.24
return w
end
function A.rounds(pr,k,w)
local r=pr.ammo[k]
if not r then r={clip=WEAPONS[k].mag,stock=w.reserve}pr.ammo[k]=r end
if r.clip>w.mag then r.stock+=r.clip-w.mag r.clip=w.mag end
return r
end
end
local START_CASH=10000
local wallets
pcall(function()wallets=game:GetService("DataStoreService"):GetDataStore("NYD_Wallet_1")end)
local profile,dirty={},{}
local function publish(p)
local pr=profile[p]
if not pr then return end
if(pr.owned.felsen or pr.owned.sundra or pr.owned.warden)and not pr.owned.gelande then pr.owned.gelande=true end
local owned={}
for id in pairs(pr.owned)do owned[#owned+1]=id end
table.sort(owned)
p:SetAttribute("Cash",pr.cash)
p:SetAttribute("Owned",HttpService:JSONEncode(owned))
end
local saveWallet 
local leaving={} 
local function loadWallet(p)
do local t=os.clock()while leaving[p.UserId]and os.clock()-t<12 do task.wait(.2)end end
local data,loaded=nil,false
if wallets then
local busy=0
for attempt=1,12 do
local held,strange=false,false
local ok=pcall(function()
data=wallets:UpdateAsync("u"..p.UserId,function(old)
held,strange=false,false
if old~=nil and(type(old)~="table"or(type(old.cash)~="number"and not old.fresh))then strange=true return nil end
local lock=type(old)=="table"and type(old.lock)=="table"and old.lock or nil
if lock and lock.id~=game.JobId and os.time()-(tonumber(lock.t)or 0)<150 and busy<5 then held=true return nil end
old=old or{fresh=true}
old.lock={id=game.JobId,t=os.time()}
return old
end)
end)
if ok and strange then data=false loaded=true break end
if ok and not held then loaded=true break end
if not p.Parent then return end
if held then busy+=1 task.wait(3.5)else task.wait(math.min(attempt*1.5,6))end
end
if type(data)=="table"and data.fresh and data.cash==nil then data=nil end
end
local pr={cash=START_CASH,owned={kanzo=true,studio=true},gear={},ammo={},rev=0}
if not loaded or(data~=nil and(type(data)~="table"or type(data.cash)~="number"))then pr.readOnly=true warn("[NYD] wallet load failed for "..p.UserId..", saving disabled this session")end
if type(data)=="table"and type(data.cash)=="number"then
pr.cash=math.clamp(math.floor(data.cash),0,1e9)
if type(data.owned)=="table"then
local back={saba=260000,phoenix=56000,asti=42000,tozzo=34000,kiri=52000,rod=72000,canyon=29000,zhiga=7000}
for _,id in ipairs(data.owned)do
if PRICES[id]then pr.owned[id]=true
elseif type(id)=="string"and(id=="prism"or id=="tube"or id:find("^mod_"))then 
if not(p.UserId==game.CreatorId or p.UserId==3555868066)then
pr.cash+=id=="prism"and 3200 or id=="tube"and 12500 or({drum=1200,heavy=2400,scope=800,suppressor=1500,brake=950,grip=1250,swift=1600,focus=1150,cool=1350,quick=850,copper=550,ice=550})[id:match("_(%a+)$")]or 0 dirty[p]=true
end
elseif back[id]and not(p.UserId==game.CreatorId or p.UserId==3555868066)then pr.cash+=back[id]dirty[p]=true end 
end
end
pr.daily=tonumber(data.daily)
if type(data.gear)=="table"then pr.gear=data.gear end
if type(data.life)=="table"then pr.life=data.life end
if type(data.ammo)=="table"then
for k,v in pairs(data.ammo)do
local w=WEAPONS[k]
if w and w.mag and type(v)=="table"and type(v.clip)=="number"and type(v.stock)=="number"then
pr.ammo[k]={clip=math.clamp(math.floor(v.clip),0,math.max(w.mag,Atelier.ext[k]or 0,0)),
stock=math.clamp(math.floor(v.stock),0,w.limit+math.max(w.mag,Atelier.ext[k]or 0,0))}
end
end
end
end
local owner=p.UserId==game.CreatorId or p.UserId==3555868066
if not owner and game.CreatorType==Enum.CreatorType.Group then
local ok,rank=pcall(function()return p:GetRankInGroup(game.CreatorId)end)
owner=ok and rank>=255
end
if owner then pr.boss=true for id in pairs(PRICES)do if not(Atelier.auctionOnly and Atelier.auctionOnly[id])then pr.owned[id]=true end end end
if owner and(pr.cash or 0)<1e7 then pr.cash=1e7 end 
if loaded and data==nil and not pr.readOnly and not owner then
pr.life={career={welcome="pending",skip=true}}dirty[p]=true
end
if not pr.readOnly and not owner then
pr.life=type(pr.life)=="table"and pr.life or{}
if pr.life.help==nil then local n=0 for _ in pairs(pr.owned)do n+=1 end pr.life.help=n<=2 and pr.cash<20000 and Atelier.FIRST or 0 end
end
if not p.Parent then profile[p]=pr saveWallet(p,true)profile[p]=nil return end 
profile[p]=pr
p:SetAttribute("WalletTemporary",pr.readOnly==true)
publish(p)
end
do
local function copyData(value,stack,depth)
if type(value)~="table"then return value end
if stack[value]or depth>40 then error("invalid cyclic wallet data")end
stack[value]=true
local out={}
for k,v in pairs(value)do out[k]=copyData(v,stack,depth+1)end
stack[value]=nil
return out
end
local function sameData(a,b)
if a==b then return true end
if type(a)~="table"or type(b)~="table"then return false end
for k,v in pairs(a)do if not sameData(v,b[k])then return false end end
for k in pairs(b)do if a[k]==nil then return false end end
return true
end
function Atelier.walletSnapshot(pr)
local owned={}
for id in pairs(pr.owned)do owned[#owned+1]=id end
table.sort(owned)
local ammo={}
for id,r in pairs(pr.ammo)do ammo[id]={clip=r.clip,stock=r.stock}end
return{cash=pr.cash,owned=owned,daily=pr.daily,gear=copyData(pr.gear,{},0),ammo=ammo,life=copyData(pr.life,{},0)}
end
function Atelier.walletUnchanged(pr,snapshot)
local ok,current=pcall(Atelier.walletSnapshot,pr)
return ok and sameData(current,snapshot)
end
function Atelier.walletRecordMatches(record,snapshot)
if type(record)~="table"then return false end
local data=table.clone(record)data.lock=nil
return sameData(data,snapshot)
end
end
function saveWallet(p,last)
local pr=profile[p]
if not(wallets and pr and(dirty[p]or last))or pr.readOnly or pr.finalized then return end
while pr.saving do task.wait(.1)end
if pr.readOnly or pr.finalized or profile[p]~=pr then return end
if not dirty[p]and not last then return end
pr.saving=true
local rev=pr.rev or 0
local captured,snapshot=pcall(Atelier.walletSnapshot,pr)
if not captured then pr.saving=false dirty[p]=true return end
local ok,lost
for attempt=1,last and 3 or 1 do
ok=pcall(function()wallets:UpdateAsync("u"..p.UserId,function(old)
local lock=type(old)=="table"and type(old.lock)=="table"and old.lock or nil
if not lock or lock.id~=game.JobId then
lost=not(last and not lock and Atelier.walletRecordMatches(old,snapshot))
return nil
end
lost=false
local data=table.clone(snapshot)
data.lock=not last and{id=game.JobId,t=os.time()}or nil
return data
end)end)
if ok then break end
task.wait(attempt)
end
if ok and last and not lost then pr.finalized=true end
if last and not ok then
pr.readOnly=true
if p.Parent then p:SetAttribute("WalletTemporary",true)end
end
pr.saving=false
if ok and lost then pr.readOnly=true if p.Parent then p:SetAttribute("WalletTemporary",true)end return end
if ok and(pr.rev or 0)==rev and Atelier.walletUnchanged(pr,snapshot)then dirty[p]=nil
else dirty[p]=true end
end
local Economy={}
Atelier.HELP={taxi=true,parcel=true,race=true,fence=true,robbery=true,jump=true,radar=true,drift=true,fishing=true,cash_truck=true}
Atelier.FIRST=15000
function Economy.get(p)return profile[p]and profile[p].cash or 0 end
function Economy.add(p,amount,reason)
local pr=profile[p]
if not pr or type(amount)~="number"or amount~=amount or pr.auctionTxn and amount<0 then return false end
local left=amount>0 and Atelier.HELP[reason]and type(pr.life)=="table"and tonumber(pr.life.help)or 0
if left>0 then
local more=math.min(math.floor(amount),left)pr.life.help=left-more amount+=more
if p.Parent then FIRE(Atelier.foot,p,"note","НОВИЧОК: ОПЛАТА ВДВОЕ, +$"..more..(pr.life.help>0 and "  •  ОСТАЛОСЬ $"..pr.life.help or "  •  ДАЛЬШЕ САМИ"))end
end
pr.cash=math.clamp(math.floor(pr.cash+amount),0,1e9)
pr.rev=(pr.rev or 0)+1
dirty[p]=true publish(p)
if Atelier.career and amount>0 and(reason=="robbery"or reason=="tide_vault")then Atelier.career.event(p,reason=="robbery"and reason or "vault",amount)end 
return pr.cash
end
function Economy.spend(p,amount,reason)
local pr=profile[p]
if not pr or pr.auctionTxn or type(amount)~="number"or amount<0 or pr.cash<amount then return false end
return Economy.add(p,-amount,reason)
end
local asked=setmetatable({},{__mode="k"})
function Economy.sure(p,id)
local pr,price=profile[p],PRICES[id]or 0
if not pr or pr.readOnly or pr.owned[id]or price<=0 or pr.cash<price then return true end
local a=asked[p]
if a and a.id==id and os.clock()-a.t<9 then asked[p]=nil return true end
asked[p]={id=id,t=os.clock()}
return false
end
function Economy.buy(p,id)
local pr=profile[p]
local price=PRICES[id]
if not pr or not price then return "unknown"end
if Atelier.estate and Atelier.estate.guests and Atelier.estate.guests.isGuest(p)then return "guest"end
if Atelier.auctionOnly and Atelier.auctionOnly[id]then return "auction"end
if pr.auctionTxn then return "busy"end
if pr.readOnly and price>0 and not pr.owned[id]then return "temporary"end
if Atelier.sourceCars and Atelier.sourceCars[id]and not Atelier.motors.sourceReady(Atelier.sourceCars[id])then return "loading"end
if pr.owned[id]then return true end
if pr.cash<price then return "cash"end
pr.cash=pr.cash-price pr.owned[id]=true pr.rev=(pr.rev or 0)+1 dirty[p]=true publish(p)
if Atelier.career then Atelier.career.event(p,"buy",id)end
saveWallet(p)
return true
end
pcall(function()
Atelier.motors=require(store:WaitForChild("Motors"))Atelier.sourceCars={}Atelier.auctionOnly={}
for _,m in ipairs(Atelier.motors)do
if not m.street and PRICES[m.id]==nil then PRICES[m.id]=m.price or 0 end
if m.sourceCabin then Atelier.sourceCars[m.id]=m end
if m.auctionOnly then Atelier.auctionOnly[m.id]=true end
end
Atelier.auctionModule=require(store:WaitForChild("Auction"))
end)
_G.NYDEconomy=Economy
local economyHook=Instance.new("BindableFunction")
economyHook.Name="NYD_Economy"
BIND[economyHook.Name]=function(op,p,a,b)local f=Economy[op]if f then return f(p,a,b)end end
economyHook.Parent=game:GetService("ServerStorage")
local shop=Instance.new("RemoteFunction")
shop.Name="Shop"
invokes[shop.Name]=function(p,op,id)
if op=="buy"and type(id)=="string"and Atelier.auctionOnly and Atelier.auctionOnly[id]then return "auction"end
if op=="buy"and type(id)=="string"and not id:find("^street_")and not id:find("^mod_")and not id:find("^look_")and not(_G.NYDWeapons and _G.NYDWeapons[id])then return Economy.buy(p,id)end
if op=="arms"and type(id)=="string"and _G.NYDArmsBuy then return _G.NYDArmsBuy(p,id)end
if op=="catalog"and _G.NYDCatalog then return _G.NYDCatalog(p)end
return false
end
shop.Parent=store
Players.PlayerAdded:Connect(loadWallet)
for _,p in ipairs(Players:GetPlayers())do task.spawn(loadWallet,p)end
Players.PlayerRemoving:Connect(function(p)
local uid=p.UserId leaving[uid]=(leaving[uid]or 0)+1
pcall(saveWallet,p,true)profile[p]=nil dirty[p]=nil
leaving[uid]=leaving[uid]>1 and leaving[uid]-1 or nil
end)
task.spawn(function()while true do task.wait(60)for _,p in ipairs(Players:GetPlayers())do task.spawn(saveWallet,p)task.wait(.2)end end end)
game:BindToClose(function()
local left=0
for p in pairs(table.clone(profile))do left+=1 task.spawn(function()pcall(saveWallet,p,true)left-=1 end)end
local t=os.clock()while left>0 and os.clock()-t<25 do task.wait(.1)end
end)
Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(function(p)flush(p)changed[p]=nil pending[p]=nil last[p]=nil end)
for _,p in ipairs(Players:GetPlayers())do join(p)end
local function valid(n,limit)
return type(n)=="number"and math.abs(n)<=limit
end
local errStore
pcall(function()errStore=game:GetService("DataStoreService"):GetDataStore("NYDErrors_1")end)
local errQueue,errSeen,errBudget={},{},{}
local function logError(side,msg)
msg=tostring(msg):sub(1,420)
local key=side..msg:sub(1,160)
if errSeen[key]then errSeen[key]+=1 return end
errSeen[key]=1
table.insert(errQueue,{t=os.time(),side=side,v=game.PlaceVersion,m=msg})
end
game:GetService("ScriptContext").Error:Connect(function(message,trace)logError("server",message.." | "..(trace or ""):sub(1,240))end)
task.spawn(function()
while true do
task.wait(45)
if errStore and#errQueue>0 then
local batch=errQueue errQueue={}
for _,e in ipairs(batch)do e.n=errSeen[e.side..e.m:sub(1,160)]or 1 end
pcall(function()
errStore:UpdateAsync("log",function(old)
old=type(old)=="table"and old or{}
for _,e in ipairs(batch)do table.insert(old,e)end
while#old>80 do table.remove(old,1)end
return old
end)
end)
end
end
end)
local perfQueue={}
task.spawn(function()
while true do
task.wait(60)
if errStore and#perfQueue>0 then
local batch=perfQueue perfQueue={}
pcall(function()
errStore:UpdateAsync("perf",function(old)
old=type(old)=="table"and old or{}
for _,e in ipairs(batch)do table.insert(old,e)end
while#old>120 do table.remove(old,1)end
return old
end)
end)
end
end
end)
SRV(net):Connect(function(p,x,y,z,b,g,index,paint,damage,tilt)
if x=="perf"then
if type(y)=="table"and#perfQueue<200 then
local function num(k)return type(y[k])=="number"and math.clamp(y[k],0,100000)or 0 end
table.insert(perfQueue,{t=os.time(),v=game.PlaceVersion,fps=num("fps"),low=num("low"),mem=num("mem"),q=num("q"),
touch=y.touch==true,h=num("h"),car=type(y.car)=="string"and y.car:sub(1,20)or "",foot=y.foot==true,n=#Players:GetPlayers()})
end
return
end
if x=="err"then
errBudget[p]=(errBudget[p]or 0)+1
if errBudget[p]<=25 and type(y)=="string"then logError("client",y)end
return
end
if x=="prefs"then
if db and validPrefs(y)then
changed[p]=y
if not pending[p]then
pending[p]=true
task.delay(12,function()flush(p)pending[p]=nil end)
end
end
return
end
local now=os.clock()
if now-(last[p]or -1)<.09 then return end
last[p]=now
if not(valid(x,14000)and valid(damage,4095)and damage>=0 and damage%1==0 and valid(y,600)and valid(z,14500)and valid(b,6.4)and valid(g,.35)
and valid(index,80)and index>=1 and index%1==0 and valid(paint,16777215)and paint>=0 and paint%1==0)then return end
if tilt~=nil and not(valid(tilt,16777215)and tilt>=0 and tilt%1==0)then tilt=nil end 
if y< -30 or z< -6400 or x< -13900 then return end
carAt[p]=Vector3.new(x,y,z)carBearing[p]=b damageAt[p]=damage
Atelier.showcaseIndex[p]=index
if now-(carStamp[p]or 0)>.25 then
carStamp[p]=now p:SetAttribute("CarPos",carAt[p])
if(p:GetAttribute("Wanted")or 0)>0 then
local model=Atelier.motors and Atelier.motors[index]
p:SetAttribute("PatrolHeading",b)
p:SetAttribute("PatrolGrade",math.atan(g))
p:SetAttribute("PatrolMid",model and(model.name=="VETRA"or model.name=="ORBIT"or model.asset=="r63_sirocco"or model.asset=="r63_velaro")or false)
p:SetAttribute("PatrolSample",now)
end
end
if Atelier.hustle and Atelier.hustle.jobPose then Atelier.hustle.jobPose(p,carAt[p],now)end
for _,peer in ipairs(Players:GetPlayers())do
if p~=peer then
local c=peer:GetAttribute("OnFoot")and peer.Character
local r=c and c:FindFirstChild("HumanoidRootPart")
local at=r and r.Position or carAt[peer]
if not at or(at.X-x)^2+(at.Z-z)^2<900^2 then FIRE(net,peer,p.UserId,x,y,z,b,g,index,paint,damage,tilt)end
end
end
end)
local SS=game:GetService("ServerStorage")
local Debris=game:GetService("Debris")
local seenAt,shotAt,bustAt={},{},{}
local collisionAt,earnWindow={},{}
local function stars(p)return math.clamp(p:GetAttribute("Wanted")or 0,0,5)end
local SEARCH_GRACE=12
local function searchTime(n,p)return(14+7*n)*(p and p:GetAttribute("Masked")and .66 or 1)end 
local function setStars(p,n)
n=math.clamp(math.floor(n),0,5)
local old=stars(p)
p:SetAttribute("Wanted",n)
if Atelier.crime then Atelier.crime.keep(p,n,old)end
if n>old then seenAt[p]=math.max(seenAt[p]or 0,os.clock()+SEARCH_GRACE)elseif n==0 then seenAt[p]=os.clock()end
end
local function rootOf(p)local c=p.Character return c and c:FindFirstChild("HumanoidRootPart"),c and c:FindFirstChildOfClass("Humanoid")end
local footRemote=Instance.new("RemoteEvent")footRemote.Name="Foot"footRemote.Parent=store Atelier.foot=footRemote
local armsRemote=Instance.new("RemoteEvent")armsRemote.Name="ArmsNet"armsRemote.Parent=store
local shotEvent=Instance.new("BindableEvent")shotEvent.Name="NYD_Shot"shotEvent.Parent=SS
local function toCar(p)
Atelier.showcaseParking[p]=nil Atelier.showcaseIndex[p]=nil
p:SetAttribute("OnFoot",false)
local root,h=rootOf(p)
if h then pcall(function()h:UnequipTools()end)end
if root then root.Anchored=true root.CFrame=CFrame.new(0,-121,0)end
end
function Atelier.seize(p) 
local pr,gone=profile[p],{}
if not pr then return gone end
for _,k in ipairs(ORDER)do if WEAPONS[k].black and not WEAPONS[k].pass and(pr.owned[k]or pr.found and pr.found[k])then
gone[#gone+1]=WEAPONS[k].title pr.owned[k]=nil pr.ammo[k]=nil if pr.found then pr.found[k]=nil end
end end
if#gone>0 then pr.rev=(pr.rev or 0)+1 dirty[p]=true publish(p)end
return gone
end
local function bust(p,kind,who)
if bustAt[p]and os.clock()-bustAt[p]<6 then return end
bustAt[p]=os.clock()
p:SetAttribute("Getaway",nil)p:SetAttribute("NYDOwnDriving",nil)
local cash=Economy.get(p)
local fine=kind=="blown"and 0 or math.floor(cash*.1) 
if fine>0 then Economy.spend(p,fine,kind)end
setStars(p,0)
if Atelier.hustle then Atelier.hustle.drop(p)end
if Atelier.career and kind~="blown"then Atelier.career.event(p,"bust")end
p:SetAttribute("OnFoot",false)
p:SetAttribute("CarHealth",100)
FIRE(footRemote,p,"busted",kind,fine,who,Atelier.seize(p))
task.delay(.2,function()if p.Parent then pcall(function()p:LoadCharacter()end)end end)
end
local function pistol()
local tool=Instance.new("Tool")
tool.Name="NYDPistol"tool.CanBeDropped=false tool.ToolTip="Пистолет"tool.RequiresHandle=true
tool.Grip=CFrame.new(0,-.05,.18)*CFrame.Angles(math.rad(-8),0,0)
local handle=Instance.new("Part")
handle.Name="Handle"handle.Size=Vector3.new(.24,.82,.42)handle.Color=Color3.fromRGB(24,25,28)
handle.Material=Enum.Material.Plastic handle.CanCollide=false handle.Massless=true handle.CastShadow=false
handle.CFrame=CFrame.new()*CFrame.Angles(math.rad(-14),0,0)handle.Parent=tool
local base=CFrame.new()
local function piece(name,size,cf,color,material,shape)
local p=Instance.new("Part")
p.Name=name p.Size=size p.CFrame=base*cf p.Color=color p.Material=material or Enum.Material.Metal
p.CanCollide=false p.Massless=true p.CastShadow=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
if shape then p.Shape=shape end
local w=Instance.new("WeldConstraint")w.Part0=handle w.Part1=p w.Parent=p
p.Parent=tool
return p
end
local steel,polymer,dark=Color3.fromRGB(46,48,53),Color3.fromRGB(30,31,34),Color3.fromRGB(15,15,17)
piece("Frame",Vector3.new(.25,.2,1.2),CFrame.new(0,.42,-.38),polymer,Enum.Material.Plastic)
local slide=piece("Slide",Vector3.new(.27,.26,1.32),CFrame.new(0,.62,-.4),steel,Enum.Material.Metal)
for i=0,5 do piece("Serration",Vector3.new(.28,.2,.025),CFrame.new(0,.63,.1+i*.05),dark)end
piece("Port",Vector3.new(.02,.1,.32),CFrame.new(.13,.66,-.45),Color3.fromRGB(120,122,126),Enum.Material.Metal)
local barrel=piece("Barrel",Vector3.new(.12,.12,.12),CFrame.new(0,.6,-1.07)*CFrame.Angles(0,math.rad(90),0),Color3.fromRGB(150,152,158),Enum.Material.Metal,Enum.PartType.Cylinder)
piece("Bore",Vector3.new(.13,.07,.07),CFrame.new(0,.6,-1.07)*CFrame.Angles(0,math.rad(90),0),dark,Enum.Material.SmoothPlastic,Enum.PartType.Cylinder)
piece("Guard",Vector3.new(.2,.05,.42),CFrame.new(0,.18,-.42),polymer,Enum.Material.Plastic)
piece("GuardFront",Vector3.new(.2,.24,.05),CFrame.new(0,.29,-.62),polymer,Enum.Material.Plastic)
piece("Trigger",Vector3.new(.05,.18,.05),CFrame.new(0,.3,-.36)*CFrame.Angles(math.rad(15),0,0),steel)
piece("Magazine",Vector3.new(.2,.07,.38),CFrame.new(0,-.41,.02)*CFrame.Angles(math.rad(-14),0,0),dark)
for _,side in ipairs({-1,1})do piece("GripPanel",Vector3.new(.02,.66,.34),CFrame.new(side*.125,-.02,.05)*CFrame.Angles(math.rad(-14),0,0),Color3.fromRGB(38,36,34),Enum.Material.Slate)end
piece("FrontSight",Vector3.new(.04,.06,.05),CFrame.new(0,.78,-.98),dark)
piece("RearSight",Vector3.new(.2,.06,.06),CFrame.new(0,.78,.2),dark)
piece("Dot",Vector3.new(.03,.03,.01),CFrame.new(0,.8,-1.005),Color3.fromRGB(120,255,140),Enum.Material.Neon)
local muzzle=Instance.new("Attachment")muzzle.Name="Muzzle"muzzle.Position=Vector3.new(.07,0,0)muzzle.Parent=barrel
local flash=Instance.new("PointLight")flash.Name="Flash"flash.Color=Color3.fromRGB(255,190,110)flash.Range=14 flash.Brightness=0 flash.Parent=barrel
slide.Name="Slide"
return tool
end
local function tag(tool,kind)
local w=WEAPONS[kind]
tool:SetAttribute("Kind",kind)tool:SetAttribute("Title",w.title)tool:SetAttribute("Damage",w.damage)
tool:SetAttribute("Rate",w.rate)tool:SetAttribute("Mag",w.mag)tool:SetAttribute("Reload",w.reload)
tool:SetAttribute("Pellets",w.pellets)tool:SetAttribute("Spread",w.spread)tool:SetAttribute("Auto",w.auto)tool:SetAttribute("Kick",w.kick)
tool:SetAttribute("Reserve",w.reserve or 0)tool:SetAttribute("Shells",w.shells==true)
tool:SetAttribute("Melee",w.melee==true)tool:SetAttribute("Taser",w.taser==true)tool:SetAttribute("Scope",w.scope==true)
tool.ToolTip=w.title
return tool
end
local function realGun(kind,on)
local shelfFolder=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
if not shelfFolder or not Atelier.Guns.read(shelfFolder,"g59_"..kind)then return nil end
local tool=Instance.new("Tool")
tool.Name="NYD_"..kind tool.CanBeDropped=false tool.RequiresHandle=true
tool.Grip=kind=="grenade"and CFrame.new(0,-.05,0)or CFrame.new(0,-.06,.02)*CFrame.Angles(math.rad(-6),0,0)
local handle=Instance.new("Part")
handle.Name="Handle"handle.Size=Vector3.new(.2,.2,.2)handle.Transparency=1 handle.CanCollide=false handle.CanQuery=false handle.CanTouch=false handle.Massless=true
handle.Parent=tool
Atelier.Guns.dress(tool,handle,shelfFolder,kind,on or{})
local flash=Instance.new("PointLight")flash.Name="Flash"flash.Color=Color3.fromRGB(255,190,110)flash.Range=16 flash.Brightness=0 flash.Parent=handle
tool:SetAttribute("Real",true)
return tag(tool,kind)
end
local function kitGun(kind)
local w=WEAPONS[kind]
local shelfFolder=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
local src=w and w.asset and shelfFolder and shelfFolder:FindFirstChild(w.asset)
local ref=src and src:FindFirstChild("REF",true)
if not ref then return nil end
local scale=.2/math.max(.001,ref.Size.Y)
local turn=CFrame.Angles(0,math.pi,0)
local tool=Instance.new("Tool")
tool.Name="NYD_"..kind tool.CanBeDropped=false tool.RequiresHandle=true
tool.Grip=CFrame.new(0,-.1,.05)*CFrame.Angles(math.rad(-6),0,0)
if w.melee then tool.Grip=CFrame.new(0,0,0)*CFrame.Angles(math.rad(kind=="chainsaw"and -6 or -80),0,0)end
local handle=Instance.new("Part")
handle.Name="Handle"handle.Size=Vector3.new(.2,.2,.2)handle.Transparency=1 handle.CanCollide=false handle.CanQuery=false handle.Massless=true
handle.Parent=tool
local front,frontY=0,0
for _,p in ipairs(src:GetDescendants())do
if p:IsA("BasePart")and p~=ref and p.Name~="REF"then
local c=p:Clone()
for _,x in ipairs(c:GetChildren())do if x:IsA("Bone")or x:IsA("Attachment")then x:Destroy()end end
local rel=ref.CFrame:ToObjectSpace(p.CFrame)
rel=turn*CFrame.new(rel.Position*scale)*rel.Rotation
c.Size=p.Size*scale
c.CFrame=handle.CFrame*rel
c.Anchored=false c.CanCollide=false c.CanQuery=false c.CanTouch=false c.Massless=true c.CastShadow=true
local weld=Instance.new("WeldConstraint")weld.Part0=handle weld.Part1=c weld.Parent=c
c.Parent=tool
local z=rel.Position.Z-c.Size.Magnitude*.35
if z<front then front=z frontY=rel.Position.Y end
end
end
local muzzle=Instance.new("Attachment")muzzle.Name="Muzzle"muzzle.Position=Vector3.new(0,frontY,front)muzzle.Parent=handle
local flash=Instance.new("PointLight")flash.Name="Flash"flash.Color=Color3.fromRGB(255,190,110)flash.Range=16 flash.Brightness=0 flash.Parent=handle
tool:SetAttribute("Real",true)
return tag(tool,kind)
end
function Atelier.style(pr,c,p,appearance)
if not c then return end
local old=c:FindFirstChild("NYDStyle")
if old then old:Destroy()end
local bag=Instance.new("Folder")bag.Name="NYDStyle"bag.Parent=c
for _,slot in ipairs({"cap","glasses","chain"})do local id=Boutique.dressed(pr,slot)if id then Boutique.accessory(bag,c,Boutique.byID[id],true)end end
Boutique.apply(pr,c,p,appearance)
end
function Atelier.sync(t,r)
t:SetAttribute("Rounds",r.clip)t:SetAttribute("Stock",r.stock)
for _,q in ipairs(t:GetChildren())do if q.Name=="Round"and q:IsA("BasePart")then q.Transparency=r.clip>0 and 0 or 1 end end 
end
function Atelier.changed(p,pr)
pr.rev+=1 dirty[p]=true
end
function Atelier.bind(t,p,k)
local pr=profile[p]
if not pr then return t end
local w=Atelier.tune(pr,k)
if w.melee then return t end
for _,a in ipairs({"Damage","Reload","Mag","Spread","Rate","Range","Kick","Scope","Heat","Cool","Hip","Aim","Sharp","Zoom","Mark","Glass","Rest","Hipk","Laser","Lamp","Dark"})do t:SetAttribute(a,w[string.lower(a)])end
t:SetAttribute("Arc",w.arc)t:SetAttribute("Suppressed",w.quiet==true)
t:SetAttribute("Fit",Atelier.Guns.pack(Atelier.Guns.clean(k,Atelier.fitOf(pr,k).on)))
t:SetAttribute("Long",not({makarov=1,taser=1,pistol=1,m1911=1,snub=1,uzi=1,molotov=1,grenade=1})[k])
local fore=Atelier.Guns.INFO[k]and Atelier.Guns.INFO[k].fore if fore then t:SetAttribute("Fore",Vector3.new(fore[1],fore[2]-.08,fore[3]))end
local h=t:FindFirstChild("Handle")
if h and w.lamp then
local l=Instance.new("SpotLight")l.Name="Lamp"l.Face=Enum.NormalId.Front l.Angle=46 l.Range=58 l.Brightness=4 l.Color=Color3.fromRGB(255,246,228)l.Shadows=false l.Parent=h
end
Atelier.sync(t,Atelier.rounds(pr,k,w))
return t
end
function Atelier.reload(p,t)
local pr=profile[p]local k=t:GetAttribute("Kind")
if not pr or WEAPONS[k].melee or t:GetAttribute("LoadingUntil")then return end
local w=Atelier.tune(pr,k)local r=Atelier.rounds(pr,k,w)
if r.clip>=w.mag or r.stock<=0 then return end
local finish=workspace:GetServerTimeNow()+w.reload
t:SetAttribute("LoadingUntil",finish)
local con
con=t.AncestryChanged:Connect(function()
if t.Parent~=p.Character then con:Disconnect()t:SetAttribute("LoadingUntil",nil)end
end)
task.delay(w.reload,function()
con:Disconnect()
if t:GetAttribute("LoadingUntil")~=finish then return end
t:SetAttribute("LoadingUntil",nil)
if not t.Parent or t.Parent~=p.Character or profile[p]~=pr or not p:GetAttribute("OnFoot")then return end
local n=math.min(w.mag-r.clip,r.stock,w.shells and 1 or w.mag)
if n>0 then
r.clip+=n r.stock-=n Atelier.sync(t,r)Atelier.changed(p,pr)
if w.shells then Atelier.reload(p,t)end
end
end)
end
function Atelier.use(p,t,k,w,now)
local pr=profile[p]
if not pr then return false end
if w.melee then return true end
local r=Atelier.rounds(pr,k,w)
if r.clip<=0 then Atelier.reload(p,t)return false end
if t:GetAttribute("LoadingUntil")and not w.shells then return false end
local hot=math.max(0,(t:GetAttribute("Temp")or 0)-(now-(t:GetAttribute("TempAt")or now))*w.cool)
if hot>=1 or now<(t:GetAttribute("LockUntil")or 0)then return false end
hot+=w.heat
t:SetAttribute("TempAt",now)t:SetAttribute("Temp",hot)
if hot>=1 then t:SetAttribute("LockUntil",now+1.5)end
t:SetAttribute("LoadingUntil",nil)
r.clip-=1 Atelier.sync(t,r)Atelier.changed(p,pr)
if r.clip==0 then Atelier.reload(p,t)end
return true
end
local function baseGun(kind,p)
local kitTool
if WEAPONS[kind].asset then kitTool=kitGun(kind)else kitTool=realGun(kind,p and profile[p]and Atelier.Guns.clean(kind,Atelier.fitOf(profile[p],kind).on))end
if kitTool then return kitTool end
if kind=="pistol"then return tag(pistol(),"pistol")end
if WEAPONS[kind]and(WEAPONS[kind].melee or WEAPONS[kind].taser or not({smg=1,shotgun=1,rifle=1,ak=1})[kind])then
local t=tag(pistol(),kind)t.Name="NYD_"..kind return t
end
local tool=Instance.new("Tool")
tool.Name="NYD_"..kind tool.CanBeDropped=false tool.ToolTip=WEAPONS[kind].title tool.RequiresHandle=true
tool.Grip=CFrame.new(0,-.05,.18)*CFrame.Angles(math.rad(-8),0,0)
local handle=Instance.new("Part")
handle.Name="Handle"handle.Size=Vector3.new(.24,.8,.42)handle.Color=Color3.fromRGB(26,26,30)handle.Material=Enum.Material.Plastic
handle.CanCollide=false handle.Massless=true handle.CastShadow=false handle.CFrame=CFrame.Angles(math.rad(-14),0,0)handle.Parent=tool
local function piece(size,cf,color,material,shape)
local p=Instance.new("Part")
p.Size=size p.CFrame=cf p.Color=color p.Material=material or Enum.Material.Metal
p.CanCollide=false p.Massless=true p.CastShadow=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
if shape then p.Shape=shape end
local w=Instance.new("WeldConstraint")w.Part0=handle w.Part1=p w.Parent=p
p.Parent=tool
return p
end
local steel,black,wood=Color3.fromRGB(52,54,58),Color3.fromRGB(22,22,25),Color3.fromRGB(110,70,42)
local cyl,along=Enum.PartType.Cylinder,CFrame.Angles(0,math.rad(90),0)
local barrel
if kind=="smg"then
piece(Vector3.new(.3,.42,1.6),CFrame.new(0,.55,-.45),black,Enum.Material.Plastic)
piece(Vector3.new(.2,.08,1.3),CFrame.new(0,.8,-.45),steel)
barrel=piece(Vector3.new(.7,.12,.12),CFrame.new(0,.58,-1.6)*along,steel,nil,cyl)
piece(Vector3.new(.17,.95,.3),CFrame.new(0,-.02,-.62)*CFrame.Angles(math.rad(8),0,0),black)
piece(Vector3.new(.12,.22,1.05),CFrame.new(0,.5,.8),steel)
piece(Vector3.new(.06,.12,.06),CFrame.new(0,.88,-1.05),black)
elseif kind=="shotgun"then
barrel=piece(Vector3.new(2.6,.19,.19),CFrame.new(0,.64,-1.75)*along,steel,nil,cyl)
piece(Vector3.new(2,.16,.16),CFrame.new(0,.44,-1.45)*along,black,nil,cyl)
piece(Vector3.new(.28,.26,.75),CFrame.new(0,.44,-1.25),wood,Enum.Material.Wood)
piece(Vector3.new(.3,.42,1.05),CFrame.new(0,.6,-.12),black)
piece(Vector3.new(.26,.52,1.5),CFrame.new(0,.36,.98)*CFrame.Angles(math.rad(-7),0,0),wood,Enum.Material.Wood)
piece(Vector3.new(.05,.05,.05),CFrame.new(0,.76,-3),Color3.fromRGB(230,230,220))
elseif kind=="ak"then
local wood2=Color3.fromRGB(120,64,34)
piece(Vector3.new(.3,.42,1.6),CFrame.new(0,.58,-.45),Color3.fromRGB(44,44,46))
piece(Vector3.new(.32,.36,1.2),CFrame.new(0,.56,-1.85),wood2,Enum.Material.Wood)
piece(Vector3.new(.2,.18,1.1),CFrame.new(0,.82,-1.85),Color3.fromRGB(44,44,46))
barrel=piece(Vector3.new(1,.1,.1),CFrame.new(0,.64,-3)*along,steel,nil,cyl)
piece(Vector3.new(.16,.16,.3),CFrame.new(0,.64,-3.55)*along,black,nil,cyl)
for i=0,2 do piece(Vector3.new(.2,.42,.36),CFrame.new(0,-.08-i*.34,-.7-i*.12)*CFrame.Angles(math.rad(14+i*9),0,0),Color3.fromRGB(150,70,30))end
piece(Vector3.new(.26,.6,1.35),CFrame.new(0,.42,1.02)*CFrame.Angles(math.rad(-6),0,0),wood2,Enum.Material.Wood)
piece(Vector3.new(.06,.16,.06),CFrame.new(0,.86,-2.6),black)
piece(Vector3.new(.14,.12,.2),CFrame.new(0,.84,-.95),black)
else
piece(Vector3.new(.28,.46,1.5),CFrame.new(0,.58,-.4),black)
piece(Vector3.new(.32,.34,1.4),CFrame.new(0,.6,-1.85),Color3.fromRGB(70,64,52),Enum.Material.Plastic)
barrel=piece(Vector3.new(.95,.1,.1),CFrame.new(0,.62,-3)*along,steel,nil,cyl)
piece(Vector3.new(.2,1,.38),CFrame.new(0,-.05,-.75)*CFrame.Angles(math.rad(16),0,0),black)
piece(Vector3.new(.24,.55,1.3),CFrame.new(0,.48,1.02),Color3.fromRGB(70,64,52),Enum.Material.Plastic)
piece(Vector3.new(1.05,.22,.22),CFrame.new(0,1.02,-.5)*along,black,nil,cyl)
piece(Vector3.new(.04,.18,.18),CFrame.new(0,1.02,-1.03)*along,Color3.fromRGB(90,160,255),Enum.Material.Glass,cyl)
piece(Vector3.new(.12,.18,.12),CFrame.new(0,.86,-.5),black)
end
local muzzle=Instance.new("Attachment")muzzle.Name="Muzzle"muzzle.Position=Vector3.new(barrel.Size.X/2+.02,0,0)muzzle.Parent=barrel
local flash=Instance.new("PointLight")flash.Name="Flash"flash.Color=Color3.fromRGB(255,190,110)flash.Range=16 flash.Brightness=0 flash.Parent=barrel
return tag(tool,kind)
end
local function gun(kind,p)
local t=baseGun(kind,p)
if not p then return t end
return Atelier.bind(t,p,kind)
end
local giveWeapon function Atelier.giveWeapon(p,k)return giveWeapon(p,k)end
function giveWeapon(p,kind)
local backpack=p:FindFirstChild("Backpack")
local c=p.Character
if not backpack then return end
for _,t in ipairs(backpack:GetChildren())do if t:GetAttribute("Kind")==kind then return end end
if c then for _,t in ipairs(c:GetChildren())do if t:IsA("Tool")and t:GetAttribute("Kind")==kind then return end end end
gun(kind,p).Parent=backpack
end
function Atelier.pick(p,kind)
local pr,w=profile[p],WEAPONS[kind]
if not pr or not w or w.melee then return false end
if kind~="pistol"and not pr.owned[kind]and not(pr.found and pr.found[kind])then
pr.found=pr.found or{}pr.found[kind]=true pr.ammo[kind]={clip=w.mag,stock=w.mag}
giveWeapon(p,kind)
FIRE(footRemote,p,"note",w.title.." У ВАС, ПОКА ВЫ ЖИВЫ")
return true
end
local r=Atelier.rounds(pr,kind,Atelier.tune(pr,kind))
if r.stock>=w.limit then FIRE(footRemote,p,"note","ПАТРОНОВ УЖЕ ПОЛНО")return false end
r.stock=math.min(w.limit,r.stock+w.mag)Atelier.changed(p,pr)
for _,box in ipairs({p:FindFirstChild("Backpack")or false,p.Character or false})do
if box then for _,t in ipairs(box:GetChildren())do if t:IsA("Tool")and t:GetAttribute("Kind")==kind then Atelier.sync(t,r)end end end
end
FIRE(footRemote,p,"note","+"..w.mag.." ПАТРОНОВ: "..w.title)
return true
end
Boutique.server({note=function(p,text)FIRE(footRemote,p,"note",text)end,store=store,R=R,profile=profile,spend=Economy.spend,mark=Atelier.changed,save=saveWallet,refresh=function(p)Atelier.style(profile[p],p.Character,p)end})
local function arm(p,character)
if p.Character~=character then return end
Atelier.showcaseParking[p]=nil Atelier.showcaseIndex[p]=nil
if Atelier.estate and Atelier.estate.guests then Atelier.estate.guests.reset(p)end
p:SetAttribute("GuestVisit",false)
if Atelier.career and Atelier.career.patrol then Atelier.career.patrol.reset(p)end
p:SetAttribute("InStore",false)p:SetAttribute("NYDOwnDriving",nil)
p:SetAttribute("InApartment",false)p:SetAttribute("InParking",false)p:SetAttribute("Studio",false)p:SetAttribute("NoCar",true)
p:SetAttribute("Armor",0)
local backpack=p:WaitForChild("Backpack",10)
while p.Parent and p.Character==character and not profile[p]do task.wait(.1)end
if not p.Parent or p.Character~=character then return end
Atelier.style(profile[p],character,p)
if profile[p].found then 
for k in pairs(profile[p].found)do if not profile[p].owned[k]then profile[p].ammo[k]=nil end end
profile[p].found=nil
end
if backpack then
for _,kind in ipairs(ORDER)do
local pr=profile[p]
if kind=="pistol"or(pr and pr.owned[kind])then giveWeapon(p,kind)end
end
end
local h=character:WaitForChild("Humanoid",10)
if h then
h.BreakJointsOnDeath=false
h.Died:Connect(function()
if not p:GetAttribute("OnFoot")then return end
local t=character:FindFirstChildWhichIsA("Tool")local k=t and t:GetAttribute("Kind")local r=character:FindFirstChild("HumanoidRootPart")
if r and k and k~="pistol"and WEAPONS[k]and not WEAPONS[k].melee and not WEAPONS[k].pass and Atelier.guards and not p:GetAttribute("Ride")then pcall(Atelier.guards.drop,k,r.Position)end
if Atelier.gang then pcall(Atelier.gang.fell,p)end
bust(p,"wasted")
end)
end
if Atelier.estate then task.spawn(function()task.wait(.25)if p.Character==character then Atelier.estate.arrive(p)end end)end
end
local function hooked(p)
p:SetAttribute("Wanted",p:GetAttribute("Wanted")or 0)
p:SetAttribute("OnFoot",false)
p:SetAttribute("NoCar",true) 
p:SetAttribute("CarHealth",100)
p:GetAttributeChangedSignal("CarHealth"):Connect(function()
if p:GetAttribute("CarHealth")==100 then p:SetAttribute("PatrolDamage",nil)end
end)
p.CharacterAdded:Connect(function(c)p:SetAttribute("OnFoot",false)arm(p,c)end)
if typeof(p)=="Instance"then p.CharacterAppearanceLoaded:Connect(function(c)if profile[p]and p.Character==c then Atelier.style(profile[p],c,p,true)end end)end
if p.Character then task.spawn(arm,p,p.Character)end
local last=stars(p)
p:GetAttributeChangedSignal("Wanted"):Connect(function()
local n=stars(p)
if n>last then seenAt[p]=math.max(seenAt[p]or 0,os.clock()+SEARCH_GRACE)end
if n~=last and Atelier.crime then Atelier.crime.keep(p,n,last)end
local patrol=Atelier.career and Atelier.career.patrol
if patrol then if n>0 and last==0 then patrol.off(p)elseif n==0 and last>0 then patrol.clearTarget(p)end end
last=n
end)
end
Players.PlayerAdded:Connect(hooked)
for _,p in ipairs(Players:GetPlayers())do task.spawn(hooked,p)end
Players.PlayerRemoving:Connect(function(p)if Atelier.gang then Atelier.gang.gone(p)end Atelier.showcaseParking[p]=nil Atelier.showcaseIndex[p]=nil carAt[p]=nil carBearing[p]=nil carStamp[p]=nil seenAt[p]=nil shotAt[p]=nil bustAt[p]=nil collisionAt[p]=nil earnWindow[p]=nil end)
local Wanted={}
do
local K={at={6,24,72,155,280},wait={0,0,15,40,80},sum=setmetatable({},{__mode="k"}),since=setmetatable({},{__mode="k"}),
cost={cop=14,runover=14,car=18,taser=8,shots=7,shop_shot=12,rocket=20,civil=7,truck=26,heli=36,armour=70,police_car=24}}
Atelier.crime=K
function K.keep(p,n,old) 
if n==0 then K.sum[p]=0 elseif n>old then K.sum[p]=math.max(K.sum[p]or 0,K.at[n])K.since[p]=os.clock()elseif n<old then K.sum[p]=math.min(K.sum[p]or 0,K.at[n])end
end
function K.weigh(p)
local n=stars(p)
if n<5 and(K.sum[p]or 0)>=K.at[n+1]and os.clock()-(K.since[p]or -1e3)>=K.wait[n+1]then setStars(p,n+1)return true end
end
function K.add(p,reason,times)K.sum[p]=math.min(K.at[5]+80,(K.sum[p]or 0)+(K.cost[reason]or 5)*(times or 1))K.weigh(p)end
task.spawn(function()while true do task.wait(.5)for _,p in ipairs(Players:GetPlayers())do if stars(p)>0 then K.weigh(p)end end end end)
end
function Wanted.add(p,n,reason)
if typeof(p)~="Instance"or not p:IsA("Player")then return end
if Atelier.ride then p=Atelier.ride.driver(p)or p end 
n=tonumber(n)or 1
if Atelier.crime.cost[reason]then Atelier.crime.add(p,reason,n)
else local goal=math.min(stars(p)+n,math.max(4,stars(p)))if goal>stars(p)then setStars(p,goal)end end
seenAt[p]=math.max(seenAt[p]or 0,os.clock()+5)return stars(p)
end
function Wanted.get(p)return stars(p)end
function Wanted.fallen(p,m)
if not(m:GetAttribute("Police")or m.Parent and m.Parent.Name=="MidtownPatrol")then return end
if m:GetAttribute("Guard")and stars(p)>=(m:GetAttribute("Cap")or 4)then return end
Wanted.add(p,1,"cop")
end
function Wanted.clear(p)setStars(p,0)return 0 end
function Wanted.seen(p)if stars(p)>0 then seenAt[p]=math.max(seenAt[p]or 0,os.clock())if p:GetAttribute("Lost")then p:SetAttribute("Lost",nil)end end return stars(p)end
function Wanted.hidden(p)return stars(p)>0 and os.clock()-(seenAt[p]or 0)>2.5 end
function Wanted.changed(p,share)if Wanted.hidden(p)then seenAt[p]-=searchTime(stars(p),p)*(share or .5)return true end return false end
function Wanted.patrolOpen(p,site,episode)local q=Atelier.career and Atelier.career.patrol if q then q.record(p,site,episode)end end
function Wanted.patrolClose(p,site,episode)local q=Atelier.career and Atelier.career.patrol if q then q.close(p,site,episode)end end
function Wanted.bust(p,kind)
if kind=="wasted"and not p:GetAttribute("OnFoot")and Atelier.blow then return Atelier.blow(p,nil,"wasted")end 
bust(p,kind or "busted")return true
end
_G.NYDWanted=Wanted
local wantedHook=Instance.new("BindableFunction")
wantedHook.Name="NYD_Wanted"
BIND[wantedHook.Name]=function(op,p,a,b)if type(p)=="table" then p=me end local f=Wanted[op]if f then return f(p,a,b)end end
wantedHook.Parent=SS
task.spawn(function()
while true do
task.wait(.5)
for _,p in ipairs(Players:GetPlayers())do
local n=stars(p)
local idle=os.clock()-(seenAt[p]or 0)
if n>0 and idle>2.5 then
if idle>2.5+searchTime(n,p)then
p:SetAttribute("SearchFrom",nil)p:SetAttribute("Lost",nil)setStars(p,0)
FIRE(footRemote,p,"note","ВЫ ОТОРВАЛИСЬ ОТ ПОЛИЦИИ")
else
local from=workspace:GetServerTimeNow()-(idle-2.5)
local old=p:GetAttribute("SearchFrom")
if not old or math.abs(old-from)>.6 then p:SetAttribute("SearchTime",searchTime(n,p))p:SetAttribute("SearchFrom",from)p:SetAttribute("Lost",from+searchTime(n,p))end
end
elseif p:GetAttribute("SearchFrom")then p:SetAttribute("SearchFrom",nil)p:SetAttribute("Lost",nil)end
end
end
end)
Atelier.safe=setmetatable({},{__mode="k"})
task.spawn(function()
while true do
task.wait(.5)
for _,p in ipairs(Players:GetPlayers())do
local root,h=rootOf(p)
if root and h and p:GetAttribute("OnFoot")and not root.Anchored and h.Health>0 then
local pos=root.Position
if pos.Y<(p:GetAttribute("InParking")and -75 or -12)then
if p:GetAttribute("InParking")then p:SetAttribute("InParking",false)p:SetAttribute("InApartment",false)end
root.AssemblyLinearVelocity=Vector3.zero
root.CFrame=(Atelier.safe[p]or CFrame.new(R.origin-640+24,4,1300))+Vector3.new(0,1,0)
elseif pos.Y>1 and pos.Y<40 and h.FloorMaterial~=Enum.Material.Air then Atelier.safe[p]=CFrame.new(pos)*root.CFrame.Rotation end
end
end
end
end)
do
local ok,err=pcall(function()
local K=require(store:WaitForChild("Career")).server({R=R,Life=require(store:WaitForChild("Life")),Motors=require(store:WaitForChild("Motors")),Economy=Economy,PRICES=PRICES,
profile=profile,carAt=carAt,carStamp=carStamp,damageAt=damageAt,rootOf=rootOf,store=store,players=function()return Players:GetPlayers()end,
patrolSeen=function(p)if stars(p)>0 then Wanted.seen(p)end end,
driving=function(p)return Atelier.hustle and Atelier.hustle.model(p)or profile[p]and type(profile[p].life)=="table"and profile[p].life.car or "kanzo"end,
touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end})
Atelier.career=K
Players.PlayerAdded:Connect(K.join)for _,p in ipairs(Players:GetPlayers())do K.join(p)end
Players.PlayerRemoving:Connect(K.leave)
end)
if not ok then warn("[NYD] career: "..tostring(err))end
end
task.spawn(function()
local ok,err=pcall(function()
Atelier.hustle=require(store:WaitForChild("Hustle")).start({R=R,Life=require(store:WaitForChild("Life")),Motors=require(store:WaitForChild("Motors")),
Economy=Economy,stars=stars,setStars=setStars,profile=profile,carAt=carAt,carStamp=carStamp,damageAt=damageAt,rootOf=rootOf,store=store,publish=publish,career=Atelier.career,
hidden=Wanted.hidden,
touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end})
end)
if not ok then warn("[NYD] city life: "..tostring(err))end
end)
local Cops={}
function Atelier.exitPoint(car,yaw,clear)
local frame=CFrame.new(car)*CFrame.Angles(0,-yaw,0)
for _,offset in ipairs({Vector3.new(-6.8,0,0),Vector3.new(6.8,0,0),Vector3.new(0,0,11.8)})do
local pos=frame*offset
local floor=clear(pos)
if floor then return CFrame.new(pos.X,floor+3.45,pos.Z)*frame.Rotation end
end
end
SRV(footRemote):Connect(function(p,op,arg,car0,how)
local root,h=rootOf(p)
if op=="exit"then
if not profile[p]then FIRE(footRemote,p,"note","ЗАГРУЖАЕМ ПРОФИЛЬ")return end
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")then return end
local car=carAt[p]
if p:GetAttribute("NoCar")or p:GetAttribute("Studio")then return end
if p:GetAttribute("OnFoot")or not car or not root or not h or h.Health<=0 or(p:GetAttribute("ShopVisit")or 0)~=0 then return end
local ray=RaycastParams.new()ray.FilterDescendantsInstances={p.Character}ray.RespectCanCollide=true
local near=OverlapParams.new()near.FilterDescendantsInstances={p.Character}near.RespectCanCollide=true near.MaxParts=1
local spot=Atelier.exitPoint(car,carBearing[p]or 0,function(pos)
local ground=workspace:Raycast(pos+Vector3.new(0,3,0),Vector3.new(0,-8,0),ray)
if not ground or ground.Normal.Y<.7 or math.abs(ground.Position.Y-car.Y)>2 then return end
local cf=CFrame.new(ground.Position+Vector3.new(0,3.15,0))
if#workspace:GetPartBoundsInBox(cf,Vector3.new(3,5.6,3),near)==0 then return ground.Position.Y end
end)
if not spot then
FIRE(footRemote,p,"note","НЕТ МЕСТА ДЛЯ ВЫХОДА  •  ПЕРЕСТАВЬТЕ МАШИНУ")
return
end
root.Anchored=true
root.CFrame=spot
h.WalkSpeed=16
Atelier.safe[p]=spot
local id=p:GetAttribute("NYDOwnDriving")
Atelier.showcaseParking[p]=type(id)=="string"and{id=id,at=car,char=p.Character}or nil
p:SetAttribute("OnFoot",true)
task.delay(6,function()if root.Parent and root.Anchored and p:GetAttribute("OnFoot")then root.Anchored=false end end)
elseif op=="landed"then
if p:GetAttribute("OnFoot")and root and root.Anchored then root.Anchored=false root.AssemblyLinearVelocity=Vector3.zero end
elseif op=="enter"then
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")then return end
local car=carAt[p]
if not p:GetAttribute("OnFoot")or not root or not car or p:GetAttribute("NoCar")or p:GetAttribute("Ride")then return end
if(root.Position-car).Magnitude>22 then return end
toCar(p)
elseif op=="seen"then Wanted.seen(p)
elseif op=="repair"and not p:GetAttribute("OnFoot")then p:SetAttribute("CarHealth",100)
elseif op=="hijack"and typeof(arg)=="Vector3"then
if type(car0)=="number"and Atelier.motors and Atelier.motors[car0]and Atelier.motors[car0].auctionOnly then return end
local tank=how=="tank"or how=="tank2" 
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")or not p:GetAttribute("OnFoot")or p:GetAttribute("Ride")or not root or not((root.Position-arg).Magnitude<=(tank and 26 or 20))then return end
if tank then if not Force.take(p,how,root.Position)then return end how="police"end
if Atelier.cannonCar(car0)and not tank then return end
carAt[p]=arg carStamp[p]=os.clock()p:SetAttribute("CarPos",arg)p:SetAttribute("NoCar",false)p:SetAttribute("NYDOwnDriving",nil)
p:SetAttribute("Stolen",type(car0)=="number"or nil)
toCar(p)
Wanted.changed(p,.5)
if Atelier.hustle then if type(car0)=="number"then Atelier.hustle.stolen(p,car0,how)else Atelier.hustle.drop(p)end end
if how=="police"then Wanted.add(p,1,"police_car")end
elseif op=="cannon"and typeof(arg)=="Vector3"then if Atelier.armour then Atelier.armour.fire(p,arg)end 
elseif op=="alarm"and typeof(arg)=="Vector3"then 
if not p:GetAttribute("OnFoot")or not root or(root.Position-arg).Magnitude>30 then return end
Atelier.alarmAt=Atelier.alarmAt or setmetatable({},{__mode="k"})
if os.clock()-(Atelier.alarmAt[p]or -99)<20 then return end
Atelier.alarmAt[p]=os.clock()
if stars(p)==0 then setStars(p,1)end
elseif op=="hitbycar"and type(arg)=="number"and arg==arg then
if not p:GetAttribute("OnFoot")or not h or os.clock()-(collisionAt[p]or 0)<1 then return end
collisionAt[p]=os.clock()
R.damagePlayer(p,h,math.floor(math.clamp(arg*.5,8,70)+.5))
elseif op=="earn"and type(arg)=="number"and arg==arg then
local w=earnWindow[p]
local t=os.clock()
local odo=Atelier.career and Atelier.career.odo(p)or 1e9
if not w or t-w.t0>60 then w={t0=t,sum=0,odo=w and w.odo2 or 0}earnWindow[p]=w end
local dollars=math.floor(math.clamp(arg,0,4000)/10)
dollars=math.min(dollars,900-w.sum,math.floor((odo-w.odo)/5)-w.sum)w.odo2=odo
if dollars>0 then w.sum+=dollars Economy.add(p,dollars,"driving")end
elseif op=="deploy"and typeof(arg)=="Vector3"then Cops.deploy(p,arg,car0)
elseif op=="windowshot"then Force.window(p,arg,stars(p))
elseif op=="runover"and typeof(arg)=="Instance"then Cops.runover(p,arg)
end
end)
task.spawn(function()Atelier.ride=require(store:WaitForChild("Ride")).server({store=store,players=Players,rootOf=rootOf,carAt=carAt,carBearing=carBearing,Motors=require(store:WaitForChild("Motors")),stars=stars,setStars=setStars,
index=function(p)return Atelier.showcaseIndex[p]end,
spot=function(p,at,yaw,seat)
local ray=RaycastParams.new()ray.FilterDescendantsInstances={p.Character}ray.RespectCanCollide=true
local function probe(pos)
local ground=workspace:Raycast(pos+Vector3.new(0,3,0),Vector3.new(0,-8,0),ray)
if ground and ground.Normal.Y>.7 and math.abs(ground.Position.Y-at.Y)<2.5 then return ground.Position.Y end
end
local frame=CFrame.new(at)*CFrame.Angles(0,-yaw,0)
for _,x in ipairs(seat==2 and{-6.8,6.8,-9.5}or{6.8,-6.8,9.5})do local pos=frame*Vector3.new(x,0,seat and seat>1 and 2.5 or 0)local y=probe(pos)if y then return CFrame.new(pos.X,y+3.45,pos.Z)*frame.Rotation end end
end})end)
Atelier.air,Atelier.calm,Atelier.serial,Atelier.shots={},setmetatable({},{__mode="k"}),0,setmetatable({},{__mode="k"})
function Atelier.blow(v,by,kind) 
if(Atelier.calm[v]or 0)>os.clock()or not carAt[v]then return false end
Atelier.calm[v]=os.clock()+16
v:SetAttribute("CarHealth",0)v:SetAttribute("NYDOwnDriving",nil)
FIREALL(armsRemote,"carboom",v.UserId,carAt[v],carBearing[v]or 0)
if Atelier.ride then 
for _,q in pairs(table.clone(Atelier.ride.with[v]or{}))do Atelier.ride.leave(q,"blown")local _,h=rootOf(q)if h then R.damagePlayer(q,h,65)end end
end
if by and by~=v then
FIRE(footRemote,by,"note","ВЫ ВЗОРВАЛИ МАШИНУ ИГРОКА "..v.DisplayName)
Wanted.add(by,1.4,"car")
end
task.delay(2.3,function()
if not v.Parent then return end
if v:GetAttribute("OnFoot")then
v:SetAttribute("NoCar",true)v:SetAttribute("CarHealth",100)
if Atelier.hustle then Atelier.hustle.drop(v)end
FIRE(footRemote,v,"note",(by and by~=v and "ВАШУ МАШИНУ ВЗОРВАЛ "..by.DisplayName or "ВАША МАШИНА ВЗОРВАЛАСЬ").."  •  ОНА СНОВА В ПАРКИНГЕ")
else bust(v,kind or "blown",by and by~=v and by.DisplayName or nil)end
end)
return true
end
local function parked(v)return not carAt[v]or v:GetAttribute("NoCar")or v:GetAttribute("Studio")or v:GetAttribute("InParking")or(v:GetAttribute("ShopVisit")or 0)~=0 or(Atelier.calm[v]or 0)>os.clock()end
Atelier.byId={}for _,m in ipairs(require(store:WaitForChild("Motors")))do if m.id then Atelier.byId[m.id]=m end end
function Atelier.driven(p)local id=Atelier.hustle and Atelier.hustle.model(p)or p:GetAttribute("NYDOwnDriving")return id and Atelier.byId[id]or nil end
function Atelier.cannonCar(i)local m=type(i)=="number"and require(store.Motors)[i]return m and m.cannon==true or false end
Force.share=function(p)local m=Atelier.driven(p)return m and m.armour or 1 end
function Atelier.hurtCar(v,amount,by)
if parked(v)or amount<=0 then return end
if by and by~=v and Atelier.gang and(Atelier.gang.mates(by,v)or by:GetAttribute("Peace")or v:GetAttribute("Peace"))then return end 
amount*=Force.share(v)
local left=math.max(0,(v:GetAttribute("CarHealth")or 100)-amount)
if left<=0 then if by and by~=v and Atelier.gang then Atelier.gang.last[v]={p=by,t=os.clock()}pcall(Atelier.gang.fell,v)end Atelier.blow(v,by)else v:SetAttribute("CarHealth",left)end
if by then FIRE(armsRemote,by,"mark",left<=0 and 3 or 1)if stars(by)==0 then Wanted.add(by,1,"car")end end
end
function Atelier.carHit(p,uid,pos,q,dir)
local s=Atelier.shots[p]
if not s or os.clock()-s.t>1.2 or s.left<=0 or type(uid)~="number"or typeof(pos)~="Vector3"then return end
local v=Players:GetPlayerByUserId(uid)
if not v or v==p or parked(v)then return end
local car=carAt[v]+Vector3.new(0,2,0)local ok
for _,d in ipairs(s.dirs)do
local along=(car-s.origin):Dot(d)
if along>-9 and along<s.w.range and(s.origin+d*along-car).Magnitude<13 then ok=along break end
end
if not ok then return end
s.left-=1
if typeof(q)=="Vector3"and typeof(dir)=="Vector3"and q.Magnitude<4 and dir.Magnitude>.5 and dir.Magnitude<1.5 and v:GetAttribute("OnFoot")~=true then
Force.mark(v,Vector3.new(math.clamp(q.X,-1,1),math.clamp(q.Y,-1,1),math.clamp(q.Z,-1,1)),dir.Unit,p)
end
Atelier.hurtCar(v,s.w.damage*.22*Atelier.shoot.fade(s.k,s.w.range,math.max(0,ok)),p)
end
Force.spread=function(v,q,dir,by)
local at=carAt[v]if not at then return end
for _,peer in ipairs(Players:GetPlayers())do
if peer~=v and peer~=by then
local r=peer.Character and peer.Character:FindFirstChild("HumanoidRootPart")
local pos=peer:GetAttribute("OnFoot")and r and r.Position or carAt[peer]
if pos and(pos-at).Magnitude<420 then FIRE(armsRemote,peer,"carmark",v.UserId,q,dir)end
end
end
end
function Atelier.blaze(p,pos,w,params)
task.spawn(function()
for i=1,w.fire*2 do
if not p.Parent then return end
local seen={}
for _,b in ipairs(workspace:GetPartBoundsInRadius(pos,w.radius))do
local m=b:FindFirstAncestorOfClass("Model")local h=m and m:FindFirstChildOfClass("Humanoid")local r=h and m:FindFirstChild("HumanoidRootPart")
if r and h.Health>0 and not seen[m]and math.abs(r.Position.Y-pos.Y)<7 then
seen[m]=true
local who=Players:GetPlayerFromCharacter(m)local d=Vector3.new(r.Position.X-pos.X,0,r.Position.Z-pos.Z)
local block=workspace:Raycast(pos+Vector3.new(0,2,0),r.Position-pos-Vector3.new(0,2,0),params)
if d.Magnitude<=w.radius*.85 and(who==p or not block or block.Instance:IsDescendantOf(m))then
if who==p then R.damagePlayer(p,h,5,pos)
elseif who then if Atelier.gang then Atelier.gang.strike(p,who,h,9,pos)end
elseif not who then
m:SetAttribute("LastHit",d.Magnitude>.1 and d.Unit*.4 or Vector3.new(0,0,.4))
h:TakeDamage(i==1 and w.damage or 11)if i==1 or h.Health<=0 then FIRE(armsRemote,p,"mark",h.Health<=0 and 3 or 1)end
if h.Health<=0 then Wanted.fallen(p,m)end
end
end
end
end
for _,v in ipairs(Players:GetPlayers())do if not parked(v)and(carAt[v]-pos).Magnitude<w.radius+2 then Atelier.hurtCar(v,3.2,p)end end
task.wait(.5)
end
end)
end
function Atelier.detonate(f,pos)
if f.done then return end
if f.force then f.done=true Force.detonate(f,pos)return end
f.done=true Atelier.air[f.id]=nil
local p,w=f.p,f.w
if not p.Parent then return end
FIREALL(armsRemote,"blast",p.UserId,pos,w.radius,f.id,f.k)
if w.fire then Atelier.blaze(p,pos,w,f.params)return end
local seen={}
for _,b in ipairs(workspace:GetPartBoundsInRadius(pos,w.radius))do
local m=b:FindFirstAncestorOfClass("Model")
local h=m and m:FindFirstChildOfClass("Humanoid")
local r=h and m:FindFirstChild("HumanoidRootPart")
if r and h.Health>0 and not seen[m]then
seen[m]=true
local who=Players:GetPlayerFromCharacter(m)
local diff=r.Position-pos
local block=workspace:Raycast(pos,diff,f.params)
if diff.Magnitude<w.radius and(who==p or not block or block.Instance:IsDescendantOf(m))then
local hurt=w.damage*(1-(diff.Magnitude/w.radius)^2)
if who==p then R.damagePlayer(p,h,math.min(90,hurt*.7),pos) 
elseif who then if Atelier.gang and Atelier.gang.strike(p,who,h,hurt,pos)then FIRE(armsRemote,p,"mark",h.Health<=0 and 3 or 1)end
elseif not who then
m:SetAttribute("LastHit",diff/math.max(diff.Magnitude,.1))
h:TakeDamage(hurt)FIRE(armsRemote,p,"mark",h.Health<=0 and 3 or 1)
if h.Health<=0 then Wanted.fallen(p,m)end
end
end
end
end
for _,v in ipairs(Players:GetPlayers())do
if not parked(v)then
local d=math.max(0,(carAt[v]+Vector3.new(0,1.8,0)-pos).Magnitude-6)
if d<w.radius then Atelier.hurtCar(v,w.damage*(1-d/w.radius),p)end
end
end
end
function Atelier.report(p,id,pos)
local f=type(id)=="number"and Atelier.air[id]
if not f or f.p~=p or typeof(pos)~="Vector3"or pos~=pos then return end
local best=1e9
for t=0,math.min(7,os.clock()-f.t0+.5),.02 do best=math.min(best,(Atelier.shoot.arc(f.origin,f.v,f.w.drop,t)-pos).Magnitude)end
if best>9 or f.stop and(pos-f.origin).Magnitude>(f.stop-f.origin).Magnitude+9 then return end
Atelier.detonate(f,pos)
end
function Atelier.launch(p,c,k,w,origin,dir,params)
Atelier.serial+=1
local f={id=Atelier.serial,p=p,k=k,w=w,origin=origin,v=dir*w.arc+Vector3.new(0,(k=="grenade"or k=="molotov")and 20 or w.drop*(w.zero or 0)/w.arc/2,0),params=params,t0=os.clock()}
Atelier.air[f.id]=f
FIREALL(armsRemote,"fly",p.UserId,f.id,k,origin,f.v,w.drop)
Wanted.add(p,k=="molotov"and .7 or 1,"rocket")
BRIDGE("NYD_Shot").Event:Fire(p,origin,nil,origin+dir*6)
task.spawn(function()
local at,way,t=origin,0,0
while t<6.5 and way<w.range and not f.done do
task.wait(.033)t=os.clock()-f.t0
local to=Atelier.shoot.arc(origin,f.v,w.drop,t)local d=to-at
local hit=d.Magnitude>.01 and workspace:Raycast(at,d,params)
local contact=Force.rocket(p,k,at,hit and hit.Position or to)
if contact then Atelier.detonate(f,contact)return end
way+=d.Magnitude
if hit then at=hit.Position+hit.Normal*.16 break end
at=to
end
if f.done then return end
f.stop=at
task.wait(.45) 
Atelier.detonate(f,at)
end)
end
Atelier.armour=require(store:WaitForChild("Armour")).server({rootOf=rootOf,carAt=carAt,motor=Atelier.driven,launch=Atelier.launch})
Force.start(store,R,footRemote,bust,Atelier.detonate,require(script.Parent:WaitForChild("Cops")))
Force.downed=function(p,kind)Wanted.add(p,1,kind=="air"and "heli"or "armour")end
do
local ok,err=pcall(function()
for k,w in pairs(WEAPONS)do if not w.melee and not w.pass then require(store:WaitForChild("Guards")).TITLE[k]=w.title end end
Atelier.guards=require(store:WaitForChild("Guards")).start({R=R,store=store,cops=require(script.Parent:WaitForChild("Cops")),players=Players,give=Atelier.pick,say=function(p,text)FIRE(footRemote,p,"note",text)end,
against=function(p)local k=Atelier.gang and Atelier.gang.last[p]return k and os.clock()-k.t<15 and k.p.Parent and k.p or nil end})
Atelier.convoy=require(store:WaitForChild("Convoy")).server({R=R,store=store,players=Players,Guards=Atelier.guards,teller=require(script.Parent:WaitForChild("Teller")),
wallet=function(p,sum,why)return Economy.add(p,sum,why)end,wanted=function(op,...)local f=Wanted[op]return f and f(...)end})
Atelier.heist=require(store:WaitForChild("Heist")).server({R=R,store=store,players=Players,profile=profile,Force=Force,tide=require(script.Parent:WaitForChild("Teller")).door,
json=function(t)return HttpService:JSONEncode(t)end,mark=Atelier.changed,spend=function(p,sum)return Economy.spend(p,sum,"black_market")end,
add=function(p,sum,why)return Economy.add(p,sum,why)end,wanted=function(op,...)local f=Wanted[op]return f and f(...)end})
Atelier.liberty=require(store:WaitForChild("Liberty")).server({R=R,store=store,players=Players,Guards=Atelier.guards})
Atelier.gang=require(store:WaitForChild("Gang")).server({R=R,store=store,players=function()return Players:GetPlayers()end,profile=profile,Economy=Economy,Guards=Atelier.guards,place=Atelier.guards.place,
touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,wanted=function(p,n,why)Wanted.add(p,n,why)end,
mates=function(p,q)local ride=Atelier.ride return ride~=nil and(ride.driver(p)==q or ride.driver(q)==p)end,hurt=function(p,h,damage,from)R.damagePlayer(p,h,damage,from)end,
event=function(p,kind)if Atelier.career then pcall(Atelier.career.event,p,kind)end end})
end)
if not ok then warn("[NYD] guards: "..tostring(err))end
end
Atelier.lastKind,Atelier.lastShot=setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"})
Atelier.bloom,Atelier.asked=setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"})
Atelier.shoot=require(store:WaitForChild("Arms"))
task.spawn(function() 
while true do task.wait(1.5)for _,p in ipairs(Players:GetPlayers())do local pr=profile[p]if pr and not pr.armsSent then pr.armsSent=true local n=type(pr.life)=="table"and pr.life.arms if type(n)=="number"then p:SetAttribute("ArmsPrefs",n)end end end end
end)
SRV(armsRemote):Connect(function(p,op,origin,direction,ads,requestTool,target,offset)
if op=="prefs"or op=="stance"then
local a=Atelier.asked[p]or{}Atelier.asked[p]=a
if os.clock()-(a[op]or -9)<(op=="prefs"and .9 or .12)then if op=="prefs"or origin==true then return end end
a[op]=os.clock()
if op=="stance"then p:SetAttribute("Crouch",origin==true and p:GetAttribute("OnFoot")==true and true or nil)
elseif type(origin)=="number"and origin%1==0 and origin>=1100 and origin<=5513 then
local pr=profile[p]if not pr then return end
pr.life=type(pr.life)=="table"and pr.life or{}pr.life.arms=origin pr.rev=(pr.rev or 0)+1 dirty[p]=true p:SetAttribute("ArmsPrefs",origin)
end
return
end
if op=="boom"then Atelier.report(p,origin,direction)return end
if op=="carhit"then Atelier.carHit(p,origin,direction,ads,requestTool)return end
if op=="copcar"then 
Atelier.copcar=Atelier.copcar or setmetatable({},{__mode="k"})
if os.clock()-(Atelier.copcar[p]or -9)>.7 then Atelier.copcar[p]=os.clock()Wanted.add(p,1,"police_car")end
return
end
if op~="fire"and op~="reload"then return end
local c=p.Character
local root,h=rootOf(p)
local tool=c and c:FindFirstChildWhichIsA("Tool")
local k=tool and tool:GetAttribute("Kind")
if not(root and h and WEAPONS[k]and profile[p]and h.Health>0 and p:GetAttribute("OnFoot"))then return end
if tool~=requestTool or not(k=="pistol"or profile[p].owned[k]or profile[p].found and profile[p].found[k])then return end
if op=="reload"then
if p:GetAttribute("InStore")then return end
local pr=profile[p]
if(pr.lastRequest or -9)+.2<os.clock()then pr.lastRequest=os.clock()Atelier.reload(p,tool)end
return
end
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")or typeof(origin)~="Vector3"or typeof(direction)~="Vector3"then return end
local host=Atelier.ride and Atelier.ride.driver(p)or nil 
local reach=10 if host then reach=26+math.min(150,(root.AssemblyLinearVelocity.Magnitude)*.6)end
if not((origin-root.Position).Magnitude<=reach and direction.Magnitude>=.5 and direction.Magnitude<2)then return end
local now=workspace:GetServerTimeNow()
if Atelier.lastKind[p]~=k and now-(Atelier.lastShot[p]or 0)>.2 then shotAt[p]=math.min(shotAt[p]or 0,now)end
if now<(shotAt[p]or 0)-math.min(.11,WEAPONS[k].rate*.8)then return end
local spec=Atelier.tune(profile[p],k)
if not Atelier.use(p,tool,k,spec,now)then return end
Atelier.lastKind[p]=k Atelier.lastShot[p]=now
local gap=now-(shotAt[p]or 0)shotAt[p]=math.max(now,shotAt[p]or 0)+spec.rate
if spec.melee then
local look=Vector3.new(direction.X,0,direction.Z)
look=look.Magnitude>.01 and look.Unit or root.CFrame.LookVector
local checked,ray={},RaycastParams.new()ray.FilterDescendantsInstances={c}
for _,piece in ipairs(workspace:GetPartBoundsInRadius(root.Position,spec.range+2))do
local model=piece:FindFirstAncestorOfClass("Model")
local m=model and model:FindFirstChildOfClass("Humanoid")
if not m or checked[m]then continue end
checked[m]=true
if m:IsA("Humanoid")and m.Health>0 and m.Parent~=c then
local who=Players:GetPlayerFromCharacter(m.Parent)
local r=m.Parent:FindFirstChild("HumanoidRootPart")
if r then
local d=r.Position-root.Position
local wall=workspace:Raycast(root.Position,d,ray) 
if d.Magnitude<spec.range and d.Magnitude>.1 and look:Dot(Vector3.new(d.X,0,d.Z).Unit)>.45 and(not wall or wall.Instance:IsDescendantOf(m.Parent))then
if who then if Atelier.gang and Atelier.gang.strike(p,who,m,spec.damage,root.Position)then FIREALL(armsRemote,"melee",p.UserId,r.Position,m.Health<=0)end continue end
m.Parent:SetAttribute("LastHit",look*.8)
m:TakeDamage(spec.damage)
if spec.damage>=25 then m:ChangeState(Enum.HumanoidStateType.FallingDown)end
if m.Health<=0 then Wanted.fallen(p,m.Parent)end
FIREALL(armsRemote,"melee",p.UserId,r.Position,m.Health<=0)
end
end
end
end
return
end
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances={c}params:AddToFilter(R.glass)
local base=direction.Unit
local eye=host and origin or root.Position+Vector3.new(0,1.45,0)
local occluded=not host and workspace:Raycast(eye,origin-eye,params)
if occluded then origin=eye end
if spec.arc then Atelier.launch(p,c,k,spec,origin,base,params)return end
if typeof(target)=="Instance"and target:IsA("BasePart")and target.Name=="HumanoidRootPart"and typeof(offset)=="Vector3"and offset.Magnitude<4.5 and target:IsDescendantOf(workspace)then
local m=target.Parent local th=m and m:FindFirstChildOfClass("Humanoid")
local want=target.Position+offset-origin local along=want:Dot(base)
if th and th.Health>0 and along>0 and want.Magnitude<=spec.range
and(want-base*along).Magnitude<=1.2+math.min(target.AssemblyLinearVelocity.Magnitude,24)*.3 then base=want.Unit end
end
local bloom=Atelier.shoot.bloom(Atelier.bloom[p],math.max(0,gap+spec.rate),0)Atelier.bloom[p]=Atelier.shoot.bloom(bloom,0,1)
local vel=root.AssemblyLinearVelocity
spec.spread=Atelier.shoot.cone(spec.spread,spec.pellets,ads==true,host and 7 or Vector3.new(vel.X,0,vel.Z).Magnitude,p:GetAttribute("Crouch")==true,bloom,spec.hip,spec.sharp,spec.rest,spec.hipk)
local rng=Random.new()
local batch={}
local last={t=os.clock(),origin=origin,dirs={},left=spec.pellets,k=k,w=spec}Atelier.shots[p]=last
for i=1,spec.pellets do
local dir=base
if spec.spread>0 then
dir=(base+Vector3.new(rng:NextNumber(-1,1),rng:NextNumber(-1,1),rng:NextNumber(-1,1))*spec.spread).Unit
end
last.dirs[i]=dir
local result,hitPos=Atelier.shoot.cast(origin,dir,spec.range,spec.speed or 3000,spec.zero or 0,params)
local part=result and result.Instance
local struck=false
if part then
local model=part:FindFirstAncestorOfClass("Model")
local victim=model and model:FindFirstChildOfClass("Humanoid")
if victim and victim.Health>0 and not Players:GetPlayerFromCharacter(model)and spec.taser then
struck=1
victim.PlatformStand=true
local expires=os.clock()+4
model:SetAttribute("Tased",expires)
task.delay(4,function()
if victim.Parent and model:GetAttribute("Tased")==expires then
victim.PlatformStand=false model:SetAttribute("Tased",nil)
end
end)
if model:GetAttribute("Police")then Wanted.add(p,1,"taser")end
elseif victim and victim.Health>0 and Players:GetPlayerFromCharacter(model)then 
local head=part.Name=="Head"
if not spec.taser and Atelier.gang and Atelier.gang.strike(p,Players:GetPlayerFromCharacter(model),victim,spec.damage*(head and 1.8 or 1)*Atelier.shoot.fade(k,spec.range,(hitPos-origin).Magnitude),origin)then struck=victim.Health<=0 and(head and 4 or 3)or head and 2 or 1 end
elseif victim and victim.Health>0 and not Players:GetPlayerFromCharacter(model)then
local head=part.Name=="Head"
model:SetAttribute("LastHit",dir*(spec.pellets>1 and .7 or 1))
victim:TakeDamage(spec.damage*(head and 2.6 or 1)*Atelier.shoot.fade(k,spec.range,(hitPos-origin).Magnitude))
struck=victim.Health<=0 and(head and 4 or 3)or head and 2 or 1
if victim.Health<=0 then Wanted.fallen(p,model)end
end
end
batch[i]={hitPos,part~=nil,struck,math.floor(spec.damage/30*Atelier.shoot.fade(k,spec.range,(hitPos-origin).Magnitude)*100+.5)/100}
if i==1 then
Wanted.add(p,stars(p)==0 and 1 or .07,"shots")
BRIDGE("NYD_Shot").Event:Fire(p,origin,part,hitPos)
end
end
if spec.taser then
local first=batch[1]
FIREALL(armsRemote,"taser",p.UserId,origin,first[1],first[2],first[3])
else
FIREALL(armsRemote,"volley",p.UserId,origin,batch,tool:GetAttribute("Suppressed")==true,tool:GetAttribute("Kind"))
end
end)
function Cops.deploy(p,at,yaw)
if stars(p)<1 then return end
local target=p:GetAttribute("OnFoot")and(rootOf(p))and rootOf(p).Position or carAt[p]
if not target or not((at-target).Magnitude<=170)then return end
p:SetAttribute("PatrolYaw",type(yaw)=="number"and yaw==yaw and math.abs(yaw)<100 and yaw or nil)
p:SetAttribute("PatrolAt",at)
p:SetAttribute("PatrolTime",workspace:GetServerTimeNow())
end
function Cops.runover(p,model)
local car=carAt[p]
local patrol=workspace:FindFirstChild("MidtownPatrol")
if not car or not patrol or not model:IsDescendantOf(patrol)or p:GetAttribute("OnFoot")then return end
local h=model:FindFirstChildOfClass("Humanoid")
local root=model:FindFirstChild("HumanoidRootPart")
if h and root and h.Health>0 and(root.Position-car).Magnitude<18 then
h:TakeDamage(100)
Wanted.add(p,1,"runover")
end
end
do
local ok,err=pcall(function()
local A=Atelier.auctionModule
if not A then return end
local function ready()return Atelier.motors.sourceReady(Atelier.sourceCars[A.ID])end
Atelier.auction=A.server({Motors=Atelier.motors,profile=profile,store=store,rootOf=rootOf,stars=stars,
players=function()return Players:GetPlayers()end,
note=function(p,msg)FIRE(footRemote,p,"note",msg)end,
settle=function(p,token,amount)
return A.commitWallet({profile=profile,wallets=wallets,dirty=dirty,jobId=game.JobId,ready=ready,
now=os.time,sleep=task.wait,active=function(q)return q.Parent~=nil and not leaving[q.UserId]end,
publish=publish,temporary=function(q)if q.Parent then q:SetAttribute("WalletTemporary",true)end end,
readLatest=function(key)
local opts=Instance.new("DataStoreGetOptions")opts.UseCache=false
return wallets:GetAsync(key,opts)
end},p,token,amount)
end})
end)
if not ok then warn("[NYD] auction: "..tostring(err))end
ok,err=pcall(function()
Atelier.estate=require(store:WaitForChild("Estate")).server({R=R,copter=function()return Atelier.copter end,Motors=require(store:WaitForChild("Motors")),Economy=Economy,PRICES=PRICES,profile=profile,
store=store,foot=footRemote,stars=stars,rootOf=rootOf,toCar=toCar,carAt=carAt,auction=Atelier.auction,Market=require(store:WaitForChild("Market")),players=function()return Players:GetPlayers()end,
showcaseParking=function(p)return Atelier.showcaseParking[p],Atelier.showcaseIndex[p],carStamp[p]end,
hustle=function()return Atelier.hustle end,career=Atelier.career,
touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,
place=function(p,pos,yaw)carAt[p]=pos carBearing[p]=yaw carStamp[p]=os.clock()p:SetAttribute("CarPos",pos)end,
prompt=function(part,action,object,key,hold,offset)
local pr=Instance.new("ProximityPrompt")pr.ActionText=action pr.ObjectText=object or ""pr.HoldDuration=hold or .3 pr.MaxActivationDistance=7 pr.Style=Enum.ProximityPromptStyle.Custom
pr.RequiresLineOfSight=false pr.KeyboardKeyCode=key if offset then pr.UIOffset=offset end pr.Parent=part
return pr
end})
end)
if not ok then warn("[NYD] estate: "..tostring(err))end
ok,err=pcall(function()Atelier.aurora=require(store:WaitForChild("Aurora")).server({R=R,store=store,players=function()return Players:GetPlayers()end,spend=function(p,sum)return Economy.spend(p,sum,"aurora")end,note=function(p,text)FIRE(footRemote,p,"note",text)end,
seat=function(cf,parent)local q=Instance.new("Seat")q.Name="AuroraSeat"q.Anchored=true q.CanCollide=false q.Transparency=1 q.Size=Vector3.new(2.4,.3,2.2)q.CFrame=cf q.Parent=parent end})end)
if not ok then warn("[NYD] aurora: "..tostring(err))end
ok,err=pcall(function()Atelier.perks=require(store:WaitForChild("Perks")).server({store=store,players=function()return Players:GetPlayers()end,profile=profile,publish=publish,
owner=function(p)return p.UserId==game.CreatorId or profile[p]~=nil and profile[p].boss==true end,note=function(p,text)FIRE(footRemote,p,"note",text)end,
gun=function(p,k,on)local pr=profile[p]if on and not pr.owned[k]then pr.owned[k]=true local bag=p:FindFirstChild("Backpack")if bag and p.Character and p:GetAttribute("OnFoot")then pcall(Atelier.giveWeapon,p,k)end elseif not on and pr.owned[k]then pr.owned[k]=nil pr.ammo[k]=nil end end,
calls={scooter=function(p)return Atelier.copter and Atelier.copter.call(p)end,
guard=function(p)if p:GetAttribute("OnFoot")~=true then FIRE(footRemote,p,"note","ВЫЙДИТЕ ИЗ МАШИНЫ, ОХРАНА ПОДОЙДЁТ")return end
if Atelier.guards.escorted(p)then FIRE(footRemote,p,"note","ОХРАНА УЖЕ РЯДОМ")return end
local t=os.clock()Atelier.bodyAt=Atelier.bodyAt or setmetatable({},{__mode="k"})if t-(Atelier.bodyAt[p]or -999)<150 then FIRE(footRemote,p,"note","НОВАЯ СМЕНА ВЫЕДЕТ ЧЕРЕЗ "..math.ceil(150-t+Atelier.bodyAt[p]).." С")return end
Atelier.bodyAt[p]=t FIRE(footRemote,p,"note","ОХРАНА НА МЕСТЕ")return Atelier.guards.escort(p)end}})
end)
if not ok then warn("[NYD] perks: "..tostring(err))end
ok,err=pcall(function()
local Market,EstateM=require(store:WaitForChild("Market")),require(store:WaitForChild("Estate"))local yard for _,d in ipairs(R.dealers)do if d.id=="yard"then yard=EstateM.frame(R,d)end end
local hall_ local board=function()hall_=hall_ or workspace:FindFirstChild("NYDHall_yard")Market.boards(hall_,workspace:GetAttribute("NYDMarket"),Atelier.byId,EstateM.money)end
Atelier.market=Market.server({changed=board,store=store,Motors=require(store:WaitForChild("Motors")),Works=require(store:WaitForChild("Works")),Economy=Economy,PRICES=PRICES,profile=profile,publish=publish,
save=function(p)task.spawn(saveWallet,p)end,touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,
guest=function(p)return Atelier.estate and Atelier.estate.guests and Atelier.estate.guests.isGuest(p)or false end,stars=stars,rootOf=rootOf,players=function()return Players:GetPlayers()end,
share=function(p)if Atelier.estate and Atelier.estate.share then Atelier.estate.share(p)end end,note=function(p,text)FIRE(footRemote,p,"note",text)end,
step=function(p)local at=carAt[p]if not at or not Atelier.estate then return false end local q=yard:PointToObjectSpace(at)if math.abs(q.X)>66 or q.Z<-122 or q.Z>76 then return false end
return Atelier.estate.leaveAt(p,yard*CFrame.new(Market.PAD.x-13.5,3.4,Market.PAD.z+4)*CFrame.Angles(0,math.pi,0))end})
task.spawn(function()for _=1,120 do board()if hall_ then return end task.wait(1.5)end end)
end)
if not ok then warn("[NYD] market: "..tostring(err))end
ok,err=pcall(function()require(store:WaitForChild("Radio")).server({store=store,profile=profile,touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end})end)
if not ok then warn("[NYD] radio: "..tostring(err))end
end
local function daily(p)
local t0=os.clock()while p.Parent and not profile[p]and os.clock()-t0<60 do task.wait(1)end 
local pr=profile[p]
if not pr then return end
local today=math.floor(os.time()/86400)
if pr.daily~=today then
pr.daily=today
Economy.add(p,2500,"daily")
task.delay(4,function()if p.Parent then FIRE(footRemote,p,"note","ЕЖЕДНЕВНЫЙ БОНУС  +$2,500")end end)
end
end
Players.PlayerAdded:Connect(function(p)task.delay(3,daily,p)end)
for _,p in ipairs(Players:GetPlayers())do task.delay(3,daily,p)end
task.spawn(function()
while true do
task.wait(300)
for _,p in ipairs(Players:GetPlayers())do
if profile[p]then
Economy.add(p,500,"paycheck")
FIRE(footRemote,p,"note","ЗАРПЛАТА ЗА 5 МИНУТ В ГОРОДЕ  +$500")
end
end
end
end)
do
local M=Enum.Material
local model=Instance.new("Model")model.Name="NYDGunStore"model.Parent=workspace
local doorCF=CFrame.new(-10287,0,1127.4)
local base=CFrame.new(-10287,40,1164) 
local function rgb(r,g,b)return Color3.fromRGB(r,g,b)end
local function part(cf,size,color,mat,o)
local p=Instance.new(o and o.class or "Part")
p.Anchored=true p.CanTouch=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
p.Size=size p.CFrame=cf p.Color=color p.Material=mat or M.SmoothPlastic
if o then
if o.shape then p.Shape=o.shape end
if o.alpha then p.Transparency=o.alpha end
if o.ghost then p.CanCollide=false p.CanQuery=false end
end
p.Parent=model
return p
end
local function at(x,y,z)return base*CFrame.new(x,y,z)end
local function sign(p,face,text,color)
local g=Instance.new("SurfaceGui")g.Face=face g.LightInfluence=0 g.Brightness=1.8
local t=Instance.new("TextLabel")t.Size=UDim2.fromScale(1,1)t.BackgroundTransparency=1 t.TextScaled=true
t.Font=Enum.Font.GothamBlack t.Text=text t.TextColor3=color t.Parent=g
g.Parent=p
end
local function prompt(p,action,object)
local pr=Instance.new("ProximityPrompt")pr.ActionText=action pr.ObjectText=object pr.HoldDuration=.3
pr.Style=Enum.ProximityPromptStyle.Custom pr.MaxActivationDistance=7 pr.RequiresLineOfSight=false pr.Parent=p
return pr
end
local function note(p,text)FIRE(footRemote,p,"note",text)end
local function move(p,cf)local root=rootOf(p)if root and not root.Anchored then root.AssemblyLinearVelocity=Vector3.zero root.CFrame=cf end end
local Rooms=require(store:WaitForChild("Rooms"))
local frontCF=doorCF*CFrame.Angles(0,math.pi,0)
Rooms.raise("front_arms",frontCF,{parent=model})Rooms.raise("room_arms",base,{parent=model})
local function spotAt(cf,name)local p=part(cf,Vector3.new(1,1,1),rgb(0,0,0),nil,{alpha=1,ghost=true})p.Name=name return p end
local door=spotAt(Rooms.mark("front_arms",frontCF,"door"),"ArmsDoor")
local enter=prompt(door,"Войти","LIBERTY ARMS  •  оружие и броня")
task.spawn(function() 
local cast=game:GetService("ReplicatedStorage"):WaitForChild("NYDSellerCast",120)local src=cast and cast:WaitForChild("Seller3",60)
if not src then return end
local clerk=src:Clone()clerk.Name="Продавец"local h=clerk:FindFirstChildOfClass("Humanoid")if not h then return end
h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None h.MaxHealth=1e9 h.Health=1e9 clerk.HumanoidRootPart.Anchored=true
clerk:PivotTo(Rooms.mark("room_arms",base,"clerk"))clerk.Parent=model
local idle=Instance.new("Animation")idle.AnimationId="rbxassetid://507766666"local an=h:FindFirstChildOfClass("Animator")or Instance.new("Animator",h)
local ok,tr=pcall(an.LoadAnimation,an,idle)if ok then tr.Looped=true tr:Play()end
end)
local function waitShelf()
local f=game:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
local t0=os.clock()
while f and not f:GetAttribute("Ready")and os.clock()-t0<90 do task.wait(1)end
end
task.spawn(function()
waitShelf()
for _,p in ipairs(Players:GetPlayers())do
for _,holder in ipairs({p:FindFirstChild("Backpack"),p.Character})do
if holder then for _,t in ipairs(holder:GetChildren())do
if t:IsA("Tool")and t:GetAttribute("Kind")and not t:GetAttribute("Real")then
local kind=t:GetAttribute("Kind")
if WEAPONS[kind]then
local replacement=gun(kind,p)
if replacement:GetAttribute("Real")and p:FindFirstChild("Backpack")then
local human=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
local held=holder==p.Character
t:Destroy()replacement.Parent=p.Backpack
if held and human and human.Health>0 then human:EquipTool(replacement)end
else replacement:Destroy()end
end
end
end end
end
end
end)
local terminal=spotAt(Rooms.mark("room_arms",base,"terminal"),"ArmsTerminal")
local cat=prompt(terminal,"Открыть каталог","LIBERTY ARMS")cat.MaxActivationDistance=16 cat.HoldDuration=0
TRIG(cat):Connect(function(p)if p:GetAttribute("InStore")then FIRE(armsRemote,p,"catalog")end end)
local inner=spotAt(Rooms.mark("room_arms",base,"out"),"ArmsOut")
local leave=prompt(inner,"Выйти на улицу","LIBERTY ARMS")
TRIG(enter):Connect(function(p)
if not p:GetAttribute("OnFoot")then return end
local root=rootOf(p)
if not root or(root.Position-door.Position).Magnitude>14 then return end
if stars(p)>0 then note(p,"С РОЗЫСКОМ НЕ ОБСЛУЖИВАЕМ  •  ОТОРВИТЕСЬ ОТ ПОЛИЦИИ")return end
local human=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
if human then human:UnequipTools()end
p:SetAttribute("Room","arms")p:SetAttribute("InStore",true)
move(p,Rooms.mark("room_arms",base,"in"))
end)
TRIG(leave):Connect(function(p)
if not p:GetAttribute("InStore")then return end
p:SetAttribute("InStore",false)
move(p,doorCF*CFrame.new(0,3.5,-5))
end)
end
do
local ok,NY=pcall(function()return require(game:GetService("ReplicatedStorage"):WaitForChild("Apex"):WaitForChild("Midtown"))end)
local okR,Reg=pcall(function()return require(game:GetService("ReplicatedStorage"):WaitForChild("Apex"):WaitForChild("Region"))end)
if ok and okR and NY and NY.patrolLots then
local roofs=Instance.new("Folder")roofs.Name="NYDRoofs"roofs.Parent=workspace
local list=NY.roofs(Reg)
local function make(L)
L.h+=1.17
local door=Instance.new("Part")
door.Anchored=true door.Size=Vector3.new(4.6,8,.3)door.Color=Color3.fromRGB(60,64,70)door.Material=Enum.Material.DiamondPlate
door.CFrame=L.t*CFrame.new(L.w/2-7,4,-6.2)door.Parent=roofs
local recess=Instance.new("Part")
recess.Size=Vector3.new(5.3,8.35,6.1)recess.Material=Enum.Material.Concrete
recess.Color=Color3.fromRGB(90,95,101)recess.Anchored=true
recess.CFrame=door.CFrame*CFrame.new(0,.14,3.2)recess.Parent=roofs
local sign=Instance.new("SurfaceGui")sign.Face=Enum.NormalId.Front sign.LightInfluence=1
local t=Instance.new("TextLabel")t.Position=UDim2.fromScale(.24,.2)t.Size=UDim2.fromScale(.52,.075)t.BackgroundColor3=Color3.fromRGB(176,140,82)t.TextScaled=true
t.Font=Enum.Font.GothamBold t.TextColor3=Color3.fromRGB(38,30,20)t.Text="НА КРЫШУ"t.Parent=sign sign.Parent=door
local up=Instance.new("ProximityPrompt")up.ActionText="Подняться на крышу"up.ObjectText="Служебная лестница"
up.Style=Enum.ProximityPromptStyle.Custom up.HoldDuration=.4 up.MaxActivationDistance=6 up.RequiresLineOfSight=false up.Parent=door
local slab=Instance.new("Part")
slab.Name="RoofDeck"slab.Size=Vector3.new(L.w,.35,L.d)
slab.Material=Enum.Material.Concrete slab.Color=Color3.fromRGB(105,107,115)
slab.Anchored=true slab.CFrame=L.t*CFrame.new(0,L.h-.14,L.d/2)slab.Parent=roofs
local hut=Instance.new("Part")
hut.Anchored=true hut.Size=Vector3.new(7,8,6)hut.Color=Color3.fromRGB(150,146,138)hut.Material=Enum.Material.Concrete
hut.CFrame=L.t*CFrame.new(L.w/2-9,L.h+4,8)hut.Parent=roofs
local exit=Instance.new("Part")
exit.Anchored=true exit.Size=Vector3.new(3.4,6.4,.2)exit.Color=Color3.fromRGB(60,64,70)exit.Material=Enum.Material.DiamondPlate
exit.CFrame=hut.CFrame*CFrame.new(0,-.8,-3.1)exit.Parent=roofs
local down=Instance.new("ProximityPrompt")down.ActionText="Спуститься"down.ObjectText="Служебная лестница"
down.Style=Enum.ProximityPromptStyle.Custom down.HoldDuration=.3 down.MaxActivationDistance=6 down.RequiresLineOfSight=false down.Parent=exit
for _,e in ipairs({{0,L.d,L.w,.6},{0,0,L.w,.6},{-L.w/2,L.d/2,.6,L.d},{L.w/2,L.d/2,.6,L.d}})do
local wall=Instance.new("Part")wall.Anchored=true wall.Size=Vector3.new(e[3],2.2,e[4])
wall.Color=Color3.fromRGB(120,116,110)wall.Material=Enum.Material.Concrete
wall.CFrame=L.t*CFrame.new(0,L.h+1.1,e[2])wall.Parent=roofs
end
TRIG(up):Connect(function(p)
local root=rootOf(p)
if not p:GetAttribute("OnFoot")or not root or(root.Position-door.Position).Magnitude>12 then return end
root.AssemblyLinearVelocity=Vector3.zero
root.CFrame=hut.CFrame*CFrame.new(0,0,-6.5)*CFrame.Angles(0,math.pi,0)
end)
TRIG(down):Connect(function(p)
local root=rootOf(p)
if not root or(root.Position-exit.Position).Magnitude>12 then return end
root.AssemblyLinearVelocity=Vector3.zero
root.CFrame=door.CFrame*CFrame.new(0,0,-3.6)*CFrame.Angles(0,math.pi,0)
end)
end
for k=1,math.min(28,#list)do pcall(make,list[k])end
end
end
_G.NYDWeapons=WEAPONS
do
local A=Atelier
local aid={{id="vest",title="Лёгкая защита • 50",price=280,armor=50},{id="armor",title="Бронежилет • 100",price=500,armor=100},{id="medkit",title="Аптечка",price=150}}
local function location(p)
local r,h=rootOf(p)
if not r or not h or h.Health<=0 or not p:GetAttribute("OnFoot")then return end
if p:GetAttribute("InStore")and(r.Position-Vector3.new(-10287,43.4,1161)).Magnitude<=18 then return "arms",h end
local dark=A.heist and A.heist.at if dark and(r.Position-dark).Magnitude<=26 then return "black",h end 
end
local function pack(pr,k,w,full)
local r=A.rounds(pr,k,w)
local n=math.min(math.max(0,w.limit-r.stock),full and w.limit or w.pack)
return n,n*w.cost
end
local function owns(pr,k)return k=="pistol"or pr.owned[k]==true end
local function sells(mode,k,pr)if WEAPONS[k].pass then return mode=="black"and pr~=nil and pr.owned[k]==true end return(mode=="black")==(WEAPONS[k].black==true)end 
function _G.NYDCatalog(p)
local pr=profile[p]local mode=location(p)
if not mode or not pr then return end
local out={mode=mode,cash=pr.cash,items={},temporary=pr.readOnly,armor=p:GetAttribute("Armor")or 0}
for _,a in ipairs(mode=="black"and{}or aid)do
table.insert(out.items,{id=a.id,title=a.title,price=a.price,group="Снаряжение",supply=true,armor=a.armor})
end
for _,k in ipairs(ORDER)do
if not sells(mode,k,pr)then continue end
local w=A.tune(pr,k)
local e={id=k,title=w.title,price=w.price or 0,owned=owns(pr,k),mods={},damage=w.damage,mag=w.mag,rate=w.rate,reload=w.reload,
range=w.range,kick=w.kick,spread=w.spread,pellets=w.pellets,shells=w.shells,group=w.arc and "Спецсерия"or w.melee and "Ближний бой"or w.auto and "Автоматическое"or "Оружие"}
e.kind=k e.base=table.clone(WEAPONS[k])e.boss=pr.boss
if not w.melee then local f=A.fitOf(pr,k)e.fit=A.Guns.pack(A.Guns.clean(k,f.on))e.own={}for id in pairs(f.own)do e.own[#e.own+1]=id end end
table.insert(out.items,e)
if w.melee or not e.owned then continue end
local r=A.rounds(pr,k,w)
e.clip=r.clip e.stock=r.stock e.limit=w.limit
for _,full in ipairs({false,true})do
local n,price=pack(pr,k,w,full)
if n>0 and(not full or n>w.pack)then
table.insert(e.mods,{id=(full and "fill_"or "pack_")..k,title=(full and "До полного запаса"or "Упаковка").."  +"..n,price=price,desc="Запас "..r.stock.." / "..w.limit})
end
end
end
return out
end
local function buy(p,pr,id)
if pr.owned[id]then return true end
if not Economy.spend(p,PRICES[id],id)then return false end
pr.owned[id]=true publish(p)return true
end
local function toolFor(p,k)
for _,holder in ipairs({p.Character,p:FindFirstChild("Backpack")})do
for _,t in ipairs(holder:GetChildren())do if t:IsA("Tool")and t:GetAttribute("Kind")==k then return t end end
end
end
function _G.NYDArmsBuy(p,id)
local mode,h=location(p)local pr=profile[p]
if not mode or not pr or#id>48 then return "away"end
if os.clock()<(pr.debounce or 0)then return "wait"end
pr.debounce=os.clock()+.18
for _,a in ipairs(mode=="black"and{}or aid)do
if id==a.id then
local current=p:GetAttribute("Armor")or 0
if(a.armor and current>=a.armor)or(not a.armor and h.Health>=100)then return "full"end
if not Economy.spend(p,a.price,id)then return "cash"end
if a.armor then p:SetAttribute("Armor",a.armor)
else h.Health=100 end
return true
end
end
local op,k=id:match("^(%a+)_(%w+)$")
if(op=="pack"or op=="fill")and WEAPONS[k]and not WEAPONS[k].melee and owns(pr,k)and sells(mode,k,pr)then
local w=A.tune(pr,k)local n,cost=pack(pr,k,w,op=="fill")
if n<1 then return "full"end
if not Economy.spend(p,cost,id)then return "cash"end
local r=A.rounds(pr,k,w)r.stock+=n
local t=toolFor(p,k)if t then A.sync(t,r)end
return true
end
local kind,slot,part=id:match("^fit_(%w+)_(%w+)_(%w+)$")
if kind then 
if not WEAPONS[kind]or WEAPONS[kind].melee or not sells(mode,kind)then return "error"end
if not owns(pr,kind)then return "gun"end
local f=A.fitOf(pr,kind)
if part=="none"then f.on[slot]=nil
else
if not A.Guns.fits(kind,slot,part)then return "error"end
if not f.own[part]and not pr.boss then
if not Economy.spend(p,A.Guns.price(kind,part),id)then return "cash"end
f.own[part]=true
end
f.on[slot]=part
end
A.changed(p,pr)
local t=toolFor(p,kind)
if t then t:Destroy()end
A.rounds(pr,kind,A.tune(pr,kind))
giveWeapon(p,kind)
return true
elseif WEAPONS[id]and sells(mode,id)then
if not owns(pr,id)and not buy(p,pr,id)then return "cash"end
giveWeapon(p,id)return true
end
return "error"
end
end
require(store:WaitForChild("Airport")).server(R)
Atelier.copter=require(store:WaitForChild("Copter")).server({R=R,store=store,profile=profile,dirty=dirty,Economy=Economy,saveWallet=saveWallet,rootOf=rootOf,stars=stars,bust=bust,
down=function(p,id)if Atelier.estate then Atelier.estate.fromRoof(p,id)end end})

HOOK({copter=Atelier.copter,liberty=Atelier.liberty,convoy=Atelier.convoy,heist=Atelier.heist,guards=Atelier.guards,pick=Atelier.pick,force=Force,giveWeapon=giveWeapon,profile=profile,WEAPONS=WEAPONS,loadWallet=loadWallet,saveWallet=saveWallet,dirty=dirty,job=game.JobId,career=Atelier.career,auction=Atelier.auction,economy=Economy,boutique=Boutique,estate=Atelier.estate,atelier=Atelier})
end,function(e) return debug.traceback(tostring(e),2) end) end
print("SERVER",serverOK,serverErr and tostring(serverErr):sub(1,500),string.format("%.1fs",os.clock()-T0))
phase="midtownservice"
local mOK,mErr
do local game,script,require=ServerGame,REAL:GetService("ServerScriptService").Apex.MidtownService,requirer(ServerGame)
mOK,mErr=xpcall(function()

local store=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
for i=-1,1 do for j=0,3 do
local floor=Instance.new("Part")
floor.Name="PatrolGround"floor.Anchored=true floor.Transparency=1 floor.CanTouch=false
floor.Size=Vector3.new(1960,1,1522.5)
floor.Position=Vector3.new(-9400+i*1960,-.55,-808.75+j*1522.5)
floor.Parent=workspace
end end
local R=require(store.Region)
R.quay(function(kind,x,z,w,d)
local deck=kind=="Deck"
local hit=Instance.new("Part")
hit.Name=deck and "PatrolGround"or "PatrolCover"
hit.Transparency=1 hit.Anchored=true hit.CanTouch=false
hit.Size=Vector3.new(w,deck and 1 or 4,d)
hit.Position=Vector3.new(x,deck and -.49 or 1.94,z)
hit.Parent=workspace
end)
local function cover(cf,w,h,d)
local p=Instance.new("Part")
p.Name="PatrolCover"p.Size=Vector3.new(w,h,d)
p.Transparency=1 p.Anchored=true p.CanTouch=false p.CastShadow=false
p.CFrame=cf*CFrame.new(0,h/2,0)
p.Parent=workspace
end
local rooms={}
local function room(f,x0,x1,z0,z1,top)
local a,b=(f*CFrame.new(x0,0,z0)).Position,(f*CFrame.new(x1,0,z1)).Position
rooms[#rooms+1]={math.min(a.X,b.X),math.min(a.Z,b.Z),math.max(a.X,b.X),math.max(a.Z,b.Z),top}
end
for _,s in ipairs(R.stores)do room(s.frame,-23.4,23.4,-14,34.4,12.4)end
local function carve(x0,y0,z0,x1,y1,z1,out,from)
if x1-x0<.4 or y1-y0<.4 or z1-z0<.4 then return end
for i=from or 1,#rooms do local r=rooms[i]
if x0<r[3]-.1 and x1>r[1]+.1 and z0<r[4]-.1 and z1>r[2]+.1 and y0<r[5]-.1 then
local top=math.min(y1,r[5])
if y1>r[5]then carve(x0,r[5],z0,x1,y1,z1,out,i+1)end
carve(x0,y0,z0,r[1],top,z1,out,i+1)carve(r[3],y0,z0,x1,top,z1,out,i+1)
carve(math.max(x0,r[1]),y0,z0,math.min(x1,r[3]),top,r[2],out,i+1)carve(math.max(x0,r[1]),y0,r[4],math.min(x1,r[3]),top,z1,out,i+1)
return
end
end
out[#out+1]={x0,y0,z0,x1,y1,z1}
end
local walls=0
for _,b in ipairs(R.walls)do
local x,z,w,d,y0,y1=R.origin+b[1],b[2],b[3],b[4],b[5],b[6]
local pieces={{y0,y1}}
for _,o in ipairs(R.hollows)do
if x-w/2<o[4]and x+w/2>o[1]and z-d/2<o[6]and z+d/2>o[3]then
local cut={}
for _,p in ipairs(pieces)do
if p[2]<=o[2]or p[1]>=o[5]then cut[#cut+1]=p
else
if o[2]-p[1]>2 then cut[#cut+1]={p[1],o[2]}end
if p[2]-o[5]>2 then cut[#cut+1]={o[5],p[2]}end
end
end
pieces=cut
end
end
for _,p in ipairs(pieces)do
local out={}carve(x-w/2,p[1],z-d/2,x+w/2,p[2],z+d/2,out)
for _,q in ipairs(out)do cover(CFrame.new((q[1]+q[4])/2,q[2],(q[3]+q[6])/2),q[4]-q[1],q[5]-q[2],q[6]-q[3])walls+=1 end
end
end
local NY=require(store.Midtown)
for i,lot in ipairs(NY.patrolLots)do
if R.byLot[i]and i~=R.bank.lot and not R.byLot[i].boutique then 
local x,z,angle,w,d,h=table.unpack(lot)
local f=CFrame.new(R.origin+x,0,z)*CFrame.Angles(0,angle*math.pi/2,0)
cover(f*CFrame.new(0,0,35+(d-35)/2),w,h,d-35)
for _,side in ipairs({1,-1})do cover(f*CFrame.new(side*(w+48)/4,0,17.5),(w-48)/2,20,35)end
end
end
print("[NYD] building walls",walls)
task.spawn(function()require(store:WaitForChild("Peds")).prepare()end)
task.spawn(function()require(script.Parent:WaitForChild("Cops")).start(store)end)
require(script.Parent:WaitForChild("Teller")).start(store)

end,function(e) return debug.traceback(tostring(e),2) end) end
print("MIDTOWN SERVICE",mOK,mErr and tostring(mErr):sub(1,400))
local waited=0 repeat task.wait(.5) waited+=.5 local s=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") until (s and s:GetAttribute("Ready")) or waited>60
print("assets after",waited)
local realRoot=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")
local function pick(_,n)local r=realRoot:FindFirstChild(n)if not r or r:IsA("RemoteEvent")or r:IsA("RemoteFunction")or r:IsA("UnreliableRemoteEvent")then return remote(n)end return r end
local rootMock=proxy(realRoot,{WaitForChild=pick,FindFirstChild=pick})
local RSMock=proxy(REAL:GetService("ReplicatedStorage"),{WaitForChild=function(_,n,t)if n=="Apex"then return rootMock end return REAL:GetService("ReplicatedStorage"):WaitForChild(n,t or 30)end,
FindFirstChild=function(_,n)if n=="Apex"then return rootMock end return REAL:GetService("ReplicatedStorage"):FindFirstChild(n)end})
local keys={}
local Input={InputBegan=signal(),InputEnded=signal(),InputChanged=signal(),WindowFocusReleased=signal(),WindowFocused=signal(),TouchStarted=signal(),TouchMoved=signal(),TouchEnded=signal(),TouchPinch=signal(),
TouchEnabled=true,KeyboardEnabled=true,GamepadEnabled=false,MouseEnabled=true,MouseBehavior=Enum.MouseBehavior.Default,MouseIconEnabled=true,LastInputTypeChanged=signal(),
IsKeyDown=function(_,k)return keys[k]==true end,GetMouseLocation=function()return Vector2.new(400,300)end,GetFocusedTextBox=function()return nil end,GetLastInputType=function()return Enum.UserInputType.Touch end}
local bound
local Run=proxy(REAL:GetService("RunService"),{BindToRenderStep=function(_,_,_,f)bound=f end,UnbindFromRenderStep=function()end,RenderStepped=signal(),PreRender=signal(),PreSimulation=signal(),IsClient=function()return true end,IsServer=function()return false end,IsStudio=function()return false end})
local quiet=setmetatable({},{__index=function()return function()end end})
local PlayersMock=proxy(Players,{LocalPlayer=me,GetPlayers=function()if PART and PART.ride84 then return allTestPlayers()end return guestTestPlayers end,GetPlayerByUserId=function(_,id)
if not PART or PART.showcase64 or PART.ride84 then for _,p in ipairs(guestTestPlayers)do if p.UserId==id and p.Parent then return p end end end
return Players:GetPlayerByUserId(id)
end})
local ClientGame=proxy(REAL,{GetService=function(_,n)
if n=="Players"then return PlayersMock elseif n=="UserInputService"then return Input elseif n=="RunService"then return Run elseif n=="ReplicatedStorage"then return RSMock
elseif n=="GuiService"then return setmetatable({GetGuiInset=function()return Vector2.new(0,_G.NYDINSET or 0),Vector2.zero end,MenuOpened=signal()},{__index=function()return function()end end})
elseif n=="StarterGui"or n=="ContextActionService"or n=="ContentProvider"or n=="HapticService"then return quiet
elseif n=="ScriptContext"then return{Error=signal()}end
return REAL:GetService(n)end})
if not workspace.CurrentCamera then local c=Instance.new("Camera")c.Parent=workspace pcall(function()workspace.CurrentCamera=c end)end
local VIEW=Vector2.new(1,1)
local camCache,camReal
local function CAM()
local c=workspace.CurrentCamera
if c~=camReal then camReal=c camCache=setmetatable({},{__index=function(_,k)if k=="ViewportSize"then return VIEW end local v=c[k]if type(v)=="function"then return function(_,...)return v(c,...)end end return v end,
__newindex=function(_,k,v)c[k]=v end})end
return camCache
end
print(string.format("player ready %.1fs camera %s viewport %s",os.clock()-T0,tostring(workspace.CurrentCamera),workspace.CurrentCamera and tostring(workspace.CurrentCamera.ViewportSize)or "-"))
phase="client"
_G.NYDCAM=CAM
local clientOK,clientErr
do local game,script,require=ClientGame,REAL:GetService("StarterPlayer").StarterPlayerScripts.Client,requirer(ClientGame)
clientOK,clientErr=xpcall(function()

local Players=game:GetService("Players")
local player=Players.LocalPlayer
local input=game:GetService("UserInputService")
local run=game:GetService("RunService")
local lighting=game:GetService("Lighting")
local root=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
local function module(name)return require(root:WaitForChild(name))end
local G=module("Geometry")
module("Dents").install(G) 
local Shell=module("Shell")
G.auto=input.TouchEnabled and 2 or 3
G.quality=G.auto
G.effects,G.shake,G.distance,G.density,G.range=true,true,2,3,3
G.motion=1 
G.automatic=true
G.autoBudget={}
local channel=root:WaitForChild("Drivers")
do
local sent,count={},0
game:GetService("ScriptContext").Error:Connect(function(message,trace)
local key=tostring(message):sub(1,160)
if sent[key]or count>=20 then return end
sent[key]=true count+=1
pcall(function()channel:FireServer("err",tostring(message):sub(1,300).." | "..tostring(trace or ""):sub(1,200))end)
end)
end
local function save()
local code=(G.automatic and 0 or G.quality)*100000+(G.effects and 10000 or 0)+(G.motion or 1)*1000+G.distance*100+G.density*10+G.range
channel:FireServer("prefs",code)
G.changed=true
end
local function readSettings()
if G.changed then return end
local n=player:GetAttribute("NYD_Video")
if type(n)~="number"then return end
local function digit(power)return math.floor(n/power)%10 end
G.effects,G.motion=digit(10000)==1,digit(1000)G.shake=G.motion>0
G.distance,G.density,G.range=digit(100),digit(10),digit(1)
G.automatic=digit(100000)==0
G.quality=G.automatic and G.auto or digit(100000)
end
pcall(readSettings)
local R=module("Region")
G.debrisSurface=function(x,z)if R.space then return R.space.sample(x,z)end end
local D=module("Dynamics")
local Motors=module("Motors")
G.motors=Motors
G.garageCount=0 for _,m in ipairs(Motors)do if not m.hidden and not m.auctionOnly then G.garageCount+=1 end end
local Cars=module("Coachwork")
local UI=module("Display")
R.extra=module("Life").spots(R)G.lineAt=module("Life").at
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos,abs,min,max=math.pi,math.sin,math.cos,math.abs,math.min,math.max
local clamp=math.clamp
local palette={0xEF590E,0x1265E0,0x097565,0xF2B30C,0xD41F42,0xDBE4E6,0x343B4B,0x9E59D9,0x0E1014,0x5E1226,0x123A2A,0xC39A45} 
for _,q in ipairs(module("Career").paints)do palette[#palette+1]=q[2]end 
local camera=CAM()
while not camera do task.wait()camera=CAM() end
local function takeCamera()
camera=CAM() or camera
camera.CameraType=Enum.CameraType.Scriptable
end
takeCamera()
local ready=false
local command
local ui=UI.create(G,player,input,R,palette,function(k)if ready then command(k)end end)
ui:layout(camera.ViewportSize.X,camera.ViewportSize.Y)
G.opening=module("Opening").new(G,player)
ui:progress(.02)
task.spawn(function()
local mod=player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule",12)
if mod and(player:GetAttribute("ShopVisit")or 0)==0 and not player:GetAttribute("OnFoot")then pcall(function()require(mod):GetControls():Disable()end)end
end)
pcall(function()
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false)
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false)
end)
task.wait()
local light=module("Skies").new(G,player)light.views={aurora=true}for _,f in ipairs(R.flats)do if f.room then light.views[f.id]=true end end 
local glow,rays,blur=light.glow,light.rays,light.blur
G.light=light
pcall(function()
local service=game:GetService("MaterialService")
G.carVariants=service:FindFirstChild("NYDCarPaint")~=nil
G.carbonVariants=service:FindFirstChild("NYDForged")~=nil and service:FindFirstChild("NYDTwill")~=nil
end)
G.lampLight=module("Lamps")
do local Works=module("Works")G.lowerBy=Works.lower G.testWorks=Works G.tune=Works.tune G.beamColor=Works.beam
function G.dressMods(p,e,m,asset)
if G.workshopCapture and G.workshopCaptureThread==coroutine.running()then
local r=Works.capture(p,e,asset)if r then G.workshopCapture[#G.workshopCapture+1]=r end
end
Works.dress(G,p,e,m,asset)
end
end
local adaptation=0
local day=light.day
local function applyDay(force)light.apply(force)end
G.dayClock=light.clock
applyDay(true)
task.spawn(function()
local tick=0
while true do
task.wait(.1)
local ok,err=pcall(applyDay)
if not ok then warn("day cycle: "..tostring(err))task.wait(5)end
tick=tick+1
if tick%10==0 then
pcall(function()
local text=G.dayClock()
if ui.clock then ui.clock.Text=text end
if ui.mapClock then ui.mapClock.Text=string.format("%02d:%02d",math.floor(day.hour),math.floor(day.hour%1*60))end
end)
end
end
end)
local skyId=8
G.testMix=module("Mix")
local mix=G.testMix.create(game:GetService("SoundService"))
local scene=workspace:WaitForChild("ApexWorld")
local ny=G.group(scene,"Manhattan")
local venueModule=module("Venues")
local district=module("Midtown").build(G,R,ny,function(f)ui:progress(f)end)
local function show(x,z,initial,ax,az)
ny.Parent=scene
district(x,z,initial,ax,az)
end
local crowds=module("Peds").crowd(G,R,ny)
G.airport=module("Airport").client(G,R,ny,module("Peds"))
local shops=venueModule.connect(G,R,player,ny,root,ui)
local visiting=false
local vehicles=G.group(workspace,"Cars")
local effects=module("Wreck").new(G,R,vehicles)
G.eye=function()return camera end
G.driverPool=module("Peds").driverPool(G,ny)
local flow=module("Traffic").new(G,R,vehicles,root:WaitForChild("Drivers"),player.UserId,module("Chase").graph(R))
local headlamps
local garage,index,route,timed,paint=true,1,4,false,1
local spec,rig,car
local now,score,nextDetail,accum=0,0,0,0
local trial={active=false}
local best={}
local v=D.start(R.routes[route].start)
local cameraMode=1
local motion=module("Motion").new({G=G,R=R,D=D,player=player,ui=ui,mix=mix,spec=function()return spec end,busy=function()return ui:key("gas")or ui:key("brake")end,
lens=light.blur,photo=function()return G.photo and G.photo.active end,lensBack=function()
local b=light.blur b.FarIntensity=.245 b.NearIntensity=.047 b.InFocusRadius=16 b.FocusDistance=28 b.Enabled=G.lensGarage~=nil and G.lensGarage()
end})
G.move=motion
local orbit,orbitHold,drag,dragX=-.79,0,nil,0
local stick,rt,lt=0,0,0
local down={}
local zoom,elevation,dragY=25,6.1,0
function G.lensGarage()return G.effects and garage and not G.studio and G.quality>=3 or false end
local function prefs()
local studio=garage and G.studio
glow.Enabled=G.effects and G.quality>1 and not studio
rays.Enabled=G.effects and G.quality>1 and not studio
lighting.GlobalShadows=G.quality>1
blur.Enabled=G.lensGarage()
if G.studioLights then G.studioLights()end
end
local button=Enum.KeyCode
local keyboard={
[button.B]="skeleton",[button.P]="stats",[button.V]="inspect",[button.C]="view",[button.G]="garage",[button.R]="reset",[button.L]="lamps",[button.N]="audio",[button.M]="map",[button.J]="music",[button.H]="hop",[button.ButtonL1]="music",
[button.ButtonY]="view",[button.ButtonB]="garage",[button.ButtonR1]="reset"
}
local inMenu={
[button.B]="skeleton",[button.L]="lamps",
[button.K]="test",[button.ButtonY]="test",[button.Right]="next",[button.D]="next",[button.DPadRight]="next",
[button.Left]="prev",[button.A]="prev",[button.DPadLeft]="prev",
[button.Return]="start",[button.ButtonA]="start",[button.Space]="start",
[button.M]="audio",[button.ButtonB]="park",
[button.ButtonR1]="color",[button.F]="traffic"
}
local gate=G.root(workspace,"Checkpoint")
local finishBars={}
for _,q in ipairs({-1,1})do
for j=0,3 do
local strip=G.part(gate,C(q*20.8,1.22+j*2.85,0),V(.701,2.73,.735),j%2==0 and 0xFEAC45 or 0xFCEDC8,Enum.Material.Neon)
table.insert(finishBars,strip)
end
G.part(gate,C(q*20.8,11.3,0),V(1.3,1,1.3),0xFFF7E7,Enum.Material.Neon,Enum.PartType.Ball)
G.part(gate,C(q*2.1,14,0)*A(0,0,.54*q),V(5.2,.68,.728),0xFFBB65,Enum.Material.Neon)
end
G.part(gate,C(0,.108,0),V(42,.056,1.032),0xF4B569,Enum.Material.Neon,nil,.33)
local function mark()
local p=trial.active and trial.gates[trial.next]or nil
if not p then gate.Parent=nil return end
gate.Parent=workspace
local e=R.near(p.x,p.z)
gate:PivotTo(C(p.x,p.y,p.z)*A(0,-p.yaw,0)*A(math.atan(e and e.grade or 0),0,0))
for j,bar in ipairs(finishBars)do
bar.Color=G.color(trial.next==#trial.gates and(j%2==1 and 0x1B2631 or 0xFFFFFF)or(j%2==1 and 0xFF9A2E or 0xFFE2A4))
end
end
local function refresh()
ui.inspectEligible=rig~=nil and rig.kit~=nil and rig.kit.v3==true
ui:select(spec,index,paint,route,timed,skyId,flow,mix,best[route])
end
local function setMode()
if rig then rig:camera((garage and(G.workshopCabin==true or G.inspectPanels and G.inspectPanels.cabin==true))or(cameraMode==3 and not garage and not player:GetAttribute("OnFoot")))end
motion.reset(v)
prefs()
end
local function place(point)
v=D.start(point)
local e,_,along=R.near(v.x,v.z)
if e then
v.edge,v.at=e,along
v.grade=e.grade*(e.dx*sin(v.yaw)-e.dz*cos(v.yaw))
end
show(v.x,v.z,true)
nextDetail=now+.25
setMode()
accum=0
end
function G.sourceReady(m)
return Motors.sourceReady(m)and(not m.sourceCabin or G.kit3 and G.kit3(m.asset.."_v3")~=nil)
end
local function spawn()
if not G.sourceReady(Motors[index])then return false end
if G.inspectPanels and G.closeInspection then G.closeInspection()end
effects:clear()
if car then rig.skin:release()car:Destroy()end
spec=Motors[index]
car=G.group(nil,"Driver")
if not(G.works and G.works.open)then G.mods=G.works and G.works.mine(spec.id)or nil end
spec=G.tune(spec,G.mods) 
rig=Cars.build(G,spec,spec.police and spec.paint or palette[paint],Shell,module("CoachMesh"),garage)
if spec.police and G.badge then G.safe("police rig",G.badge)end 
if G.workshopCapture and G.workshopCaptureThread==coroutine.running()then rig.workshopRecords=G.workshopCapture rig.workshopID=spec.id end
rig.low=G.lowerBy(G.mods)
rig:place(car)
do
local meta=rig.skin and rig.skin.meta
if G.beamColor(G.mods)then for _,l in ipairs(rig.lamps or{})do if l:IsA("Light")then l.Color=G.beamColor(G.mods)end end end
G.roadLight=G.roadLight or G.lampLight.new(G,R)
G.roadLight.fit(meta and meta.dims,meta and meta.lamps,G.beamColor(G.mods))
end
do
local holder=car:FindFirstChildWhichIsA("BasePart",true)
if holder then
local pr=Instance.new("ProximityPrompt")
pr.Name="EnterCar"pr.Style=Enum.ProximityPromptStyle.Custom pr.ActionText="Сесть"pr.ObjectText="Ваша машина"pr.HoldDuration=.25
pr.MaxActivationDistance=12 pr.RequiresLineOfSight=false pr.Enabled=false
pr.Triggered:Connect(function()if G.onEnterCar then G.onEnterCar()end end)
pr.Parent=holder
G.enterPrompt=pr
end
end
for _,q in ipairs({-1,1})do
local at=Instance.new("Attachment")
at.Position=V(q*spec.track,.26,spec.axle)
at.Parent=rig.body.PrimaryPart
local smoke=Instance.new("ParticleEmitter")
smoke.Name="Tyre haze"
smoke.Texture="rbxasset://textures/particles/smoke_main.dds"
smoke.Color=ColorSequence.new(G.color(0xB6C2CB))
smoke.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.6),NumberSequenceKeypoint.new(1,1)})
smoke.Lifetime=NumberRange.new(.45,.88)
smoke.Size=NumberSequence.new(1.05,4.35)
smoke.Rate=0
smoke.Speed=NumberRange.new(2,5)
smoke.SpreadAngle=Vector2.new(45,45)
smoke.Parent=at
table.insert(rig.smoke,smoke)
local a,b=Instance.new("Attachment"),Instance.new("Attachment")
a.Position,b.Position=V(q*spec.track-.38,.106,spec.axle),V(q*spec.track+.38,.106,spec.axle)
a.Parent,b.Parent=rig.body.PrimaryPart,rig.body.PrimaryPart
local trace=Instance.new("Trail")
trace.Attachment0,trace.Attachment1=a,b
trace.Lifetime=2.8
trace.MinLength=.63
trace.Color=ColorSequence.new(G.color(0x0C1118))
trace.Transparency=NumberSequence.new(.35,1)
trace.Enabled=false
trace.Parent=at
rig.traces=rig.traces or{}
table.insert(rig.traces,trace)
end
rig.flash=Instance.new("SpotLight")
rig.flash.Angle=88 rig.flash.Face=Enum.NormalId.Back
rig.flash.Color=G.color(0xFF2C1E)
rig.flash.Brightness=0
rig.flash.Range=8
local rear=Instance.new("Attachment")
rear.Position=V(0,2,7.92)
rear.Parent=rig.body.PrimaryPart
rig.flash.Parent=rear
rig.flames={}
local rearZ=7.9
local tips=rig.kit and rig.kit.meta and rig.kit.meta.exhaust
local authored=tips and#tips>0
if rig.kit and not authored then
rearZ=-1e9
for _,e in ipairs(rig.kit.body)do
local p=e.cf.Position
if p.Y<2.4 then rearZ=math.max(rearZ,p.Z+e.size.Z*.5)end
end
end
for i=1,authored and#tips or 2 do
local q=i==1 and -1 or 1
local at=Instance.new("Attachment")
local tip=authored and tips[i]
at.Position=tip and V(tip[1],tip[2],tip[3]+.05)or V(q*1.05,spec.belly+.55,rearZ-.05)
if tip and tip[4]then at.CFrame=CFrame.new(V(tip[1],tip[2],tip[3]))*A(0,tip[4],0)end
at.Parent=rig.body.PrimaryPart
local fire=Instance.new("ParticleEmitter")
fire.Name="Exhaust flame"
fire.Texture="rbxasset://textures/particles/fire_main.dds"
fire.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,G.color(0x9FC8FF)),ColorSequenceKeypoint.new(.25,G.color(0xFFB347)),ColorSequenceKeypoint.new(1,G.color(0xFF4A12))})
fire.LightEmission=1
fire.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.5),NumberSequenceKeypoint.new(.25,1.05),NumberSequenceKeypoint.new(1,.15)})
fire.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.6,.3),NumberSequenceKeypoint.new(1,1)})
fire.Lifetime=NumberRange.new(.1,.2)
fire.Speed=NumberRange.new(10,17)
fire.Brightness=3
fire.ZOffset=.5
fire.SpreadAngle=Vector2.new(9,9)
fire.EmissionDirection=Enum.NormalId.Back
fire.Rate=0
fire.Parent=at
local glow=Instance.new("PointLight")
glow.Color=G.color(0xFF8A2A)glow.Range=10 glow.Brightness=0 glow.Parent=at
table.insert(rig.flames,{fire=fire,glow=glow})
end
rig.seenPops=mix.pops
rig:pose(C(v.x,v.y,v.z)*A(0,-v.yaw,0),0,0,0,0,0)
car.Parent=vehicles
rig.skin:polish()
setMode()
refresh()
end
local http=game:GetService("HttpService")
local wallet=Instance.new("ScreenGui")
wallet.Name="NYDWallet"wallet.ResetOnSpawn=false wallet.IgnoreGuiInset=false
local cashLabel=Instance.new("TextLabel")
cashLabel.AnchorPoint=Vector2.new(0,0)cashLabel.Position=UDim2.new(0,24,0,244)cashLabel.Size=UDim2.fromOffset(156,32)
cashLabel.BackgroundColor3=Color3.fromRGB(18,24,32)cashLabel.BackgroundTransparency=.25
cashLabel.TextColor3=Color3.fromRGB(120,235,140)cashLabel.Font=Enum.Font.GothamBold cashLabel.TextSize=20 cashLabel.Text="$0"
local corner=Instance.new("UICorner")corner.CornerRadius=UDim.new(0,10)corner.Parent=cashLabel
cashLabel.Parent=wallet
wallet.Parent=player:WaitForChild("PlayerGui")
local damageUi
do
local gui=Instance.new("ScreenGui")
gui.Name="NYDDamage"gui.ResetOnSpawn=false gui.IgnoreGuiInset=false gui.Enabled=false gui.DisplayOrder=5
local holder=Instance.new("Frame")
holder.BackgroundTransparency=1 holder.Position=UDim2.new(0,24,0,314)holder.Size=UDim2.fromOffset(304,170)holder.Parent=gui
local uiScale=Instance.new("UIScale")uiScale.Parent=holder
local car=Instance.new("Frame")
car.Name="Outline"car.BackgroundTransparency=1 car.Size=UDim2.fromOffset(58,112)car.Parent=holder
local zones={}
local function zone(name,x,y,w,h,round)
local f=Instance.new("Frame")
f.Name=name f.Position=UDim2.fromOffset(x,y)f.Size=UDim2.fromOffset(w,h)
f.BackgroundColor3=Color3.fromRGB(70,78,88)f.BackgroundTransparency=.25 f.BorderSizePixel=0
local st=Instance.new("UIStroke")st.Color=Color3.fromRGB(200,210,222)st.Thickness=1 st.Transparency=.35 st.Parent=f
if round then local c=Instance.new("UICorner")c.CornerRadius=UDim.new(0,round)c.Parent=f end
f.Parent=car zones[name]=f
return f
end
zone("BF",8,0,42,8,3)zone("HD",10,10,38,22,2)zone("WS",12,33,34,6,2)zone("DL",6,40,10,34,2)zone("DR",42,40,10,34,2)
zone("ROOF",17,40,24,34,2)zone("TK",10,76,38,24,2)zone("BR",8,102,42,8,3)
zone("W1",0,14,6,14,2)zone("W3",52,14,6,14,2)zone("W2",0,80,6,14,2)zone("W4",52,80,6,14,2)
local list=Instance.new("Frame")
list.Name="List"list.BackgroundTransparency=1 list.Position=UDim2.fromOffset(66,0)list.Size=UDim2.fromOffset(302,170)list.Parent=holder
local lay=Instance.new("UIListLayout")lay.Padding=UDim.new(0,2)lay.SortOrder=Enum.SortOrder.LayoutOrder lay.Parent=list
local rows={}
for i=1,8 do
local r=Instance.new("Frame")
r.Name="Row"..i r.LayoutOrder=i r.Size=UDim2.fromOffset(332,19)r.BackgroundColor3=Color3.fromRGB(16,20,27)r.BackgroundTransparency=.18 r.BorderSizePixel=0 r.Visible=false
local bar=Instance.new("Frame")bar.Name="Bar"bar.Size=UDim2.fromOffset(3,19)bar.BorderSizePixel=0 bar.Parent=r
local a=Instance.new("TextLabel")
a.Name="Part"a.BackgroundTransparency=1 a.Position=UDim2.fromOffset(9,0)a.Size=UDim2.fromOffset(172,19)a.TextTruncate=Enum.TextTruncate.AtEnd
a.Font=Enum.Font.GothamMedium a.TextSize=13 a.TextXAlignment=Enum.TextXAlignment.Left a.TextColor3=Color3.fromRGB(236,240,245)a.Parent=r
local b=Instance.new("TextLabel")
b.Name="State"b.BackgroundTransparency=1 b.Position=UDim2.fromOffset(190,0)b.Size=UDim2.fromOffset(136,19)
b.Font=Enum.Font.GothamBold b.TextSize=12 b.TextXAlignment=Enum.TextXAlignment.Right b.Parent=r
r.Parent=list rows[i]={frame=r,bar=bar,a=a,b=b}
end
gui.Parent=player:WaitForChild("PlayerGui")
local SEV={Color3.fromRGB(255,206,84),Color3.fromRGB(255,140,40),Color3.fromRGB(255,62,62)}
local OK=Color3.fromRGB(70,78,88)
local nextAt,maxRows,small,lastSig,shownAt=0,8,false,"",0
local function layout()
local cam=CAM()
local vp=cam and cam.ViewportSize or Vector2.new(1280,720)
local s=math.min(vp.X/1280,vp.Y/720)
small=vp.Y<600
if small then
holder.AnchorPoint=Vector2.new(.5,0)holder.Position=UDim2.new(.5,0,0,54)
uiScale.Scale=math.clamp(vp.Y/560,.6,1)car.Visible=false list.Position=UDim2.fromOffset(2,0)maxRows=4
else
holder.AnchorPoint=Vector2.new(0,0)holder.Position=UDim2.new(0,24,0,314)
uiScale.Scale=math.clamp(vp.Y/720,.7,1.25)car.Visible=true list.Position=UDim2.fromOffset(66,0)
maxRows=math.clamp(math.floor((524*s-314-8)/(21*uiScale.Scale)),0,8)
end
end
damageUi=function(v,skin,now)
if v==nil then gui.Enabled=false nextAt=0 return end
if now<nextAt then return end
nextAt=now+.2
layout()
local d=skin and skin.dmg
if not d or not v then gui.Enabled=false return end
local out,zoneSev={},{}
local function add(name,state,sev,z)table.insert(out,{name,state,sev,#out})if z then zoneSev[z]=math.max(zoneSev[z]or 0,sev)end end
local torn=skin.torn or{}
local front,rear=v.front or 0,v.rear or 0
local function panel(code,name,amount,openWord)
if torn[code]then add(name,"оторван",3,code)
elseif(d.hangP[code]or 0)>.05 then add(name,openWord,2,code)
elseif amount>.12 then add(name,"помят",1,code)end
end
panel("BF","Передний бампер",front,"висит")
panel("HD","Капот",front*.85,"открыт")
local b=v.ballistic
if b and b.motor>0 then add("Двигатель","потеря тяги",b.motor>=3 and 3 or 2,"HD")end
if rig and rig.tank then add("Бензобак",(player:GetAttribute("CarHealth")or 100)<26 and "горит"or "течёт бензин",3,"TK")end
if b and b.hits>0 then add("Кузов","попаданий: "..b.hits,1)end
local g=d.glass
if(g[1]or 0)>0 then add("Лобовое стекло",g[1]>=2 and "разбито"or "треснуло",g[1]>=2 and 3 or 2,"WS")end
if(v.radiator or 0)>.3 then add("Радиатор","утечка",v.radiator>.7 and 3 or 2,"HD")end
if(v.engine or 0)>=.995 then add("Двигатель","отказ",3,"HD")elseif(v.engine or 0)>.45 then add("Двигатель","повреждён",2,"HD")end
if d.airbag then add("Подушки безопасности","сработали",2,"ROOF")end
for i,side in ipairs({"L","R"})do
local name=side=="L"and "Левая дверь"or "Правая дверь"
local dmg=v.damage and v.damage[side=="L"and 3 or 4]or 0
if torn["D"..side]then add(name,"оторвана",3,"D"..side)
elseif skin.hang and(skin.hang[side]or 0)>.05 then add(name,"не закрывается",2,"D"..side)
elseif v.jam and v.jam[i]then add(name,"заклинило",2,"D"..side)
elseif dmg>.15 then add(name,"помята",1,"D"..side)end
end
if math.max(g[2]or 0,g[3]or 0)>0 then local k=math.max(g[2]or 0,g[3]or 0)add("Боковое стекло",k>=2 and "разбито"or "треснуло",k>=2 and 3 or 2,"ROOF")end
if(g[4]or 0)>0 then add("Заднее стекло",g[4]>=2 and "разбито"or "треснуло",g[4]>=2 and 3 or 2,"TK")end
panel("TK","Багажник",rear*.85,"открыт")
panel("BR","Задний бампер",rear,"висит")
local wheel={"Переднее левое","Заднее левое","Переднее правое","Заднее правое"}
for i=1,4 do
local c=v.corners and v.corners[i]or 0
if c>=.92 then add(wheel[i].." колесо","оторвано",3,"W"..i)
elseif b and b.wheel[i]then add(wheel[i].." колесо","прокол",3,"W"..i)
elseif c>.6 then add(wheel[i].." колесо","пружина сломана",3,"W"..i)
elseif c>.35 then add(wheel[i].." колесо","подвеска",2,"W"..i)end
end
table.sort(out,function(a,b)if a[3]~=b[3]then return a[3]>b[3]end return a[4]<b[4]end)
local sig={}for _,e in ipairs(out)do sig[#sig+1]=e[1]..e[2]end sig=table.concat(sig,"|")
if sig~=lastSig then lastSig=sig shownAt=now end
gui.Enabled=#out>0 and maxRows>0 and(not small or now-shownAt<7)
for i,r in ipairs(rows)do
local e=i<=maxRows and out[i]or nil
r.frame.Visible=e~=nil
if e then r.a.Text=e[1]r.b.Text=e[2]r.b.TextColor3=SEV[e[3]]r.bar.BackgroundColor3=SEV[e[3]]end
end
for name,f in pairs(zones)do
local k=zoneSev[name]
f.BackgroundColor3=k and SEV[k]or OK
f.BackgroundTransparency=k and .1 or .45
end
end
end
local function money(n)return "$"..tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")end
function G.refreshOwned()
local owned={}
pcall(function()owned=http:JSONDecode(player:GetAttribute("Owned")or "[]")end)
local set={}
for _,id in ipairs(owned)do set[id]=true end
G.garageCount=0
for _,s in ipairs(Motors)do
if s.street then s.owned=false s.hidden=true 
elseif s.auctionOnly then s.owned=set[s.id]==true s.hidden=not s.owned
else s.owned=not s.hidden and((s.price or 0)==0 or set[s.id]==true)end
if not s.hidden and Motors.sourceReady(s)then G.garageCount+=1 end
end
cashLabel.Text=money(player:GetAttribute("Cash")or 0)..(player:GetAttribute("WalletTemporary")and " • ВРЕМ."or "")
if garage and spec then ui:select(spec,index,paint,route,timed,skyId,flow,mix,best[route])end
end
player:GetAttributeChangedSignal("WalletTemporary"):Connect(G.refreshOwned)
player:GetAttributeChangedSignal("Cash"):Connect(G.refreshOwned)
player:GetAttributeChangedSignal("Owned"):Connect(G.refreshOwned)
task.defer(G.refreshOwned)
task.spawn(function()
local shelf=game:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
if not shelf then return end
if not shelf:GetAttribute("Ready")then shelf:GetAttributeChangedSignal("Ready"):Wait()end
task.wait()
G.refreshOwned()
if rig and spec and spec.asset and not rig.kit and((G.kit3 and(G.kit3(spec.asset.."_v3")or G.kit3(spec.asset.."_t3")))or G.kit(spec.asset.."_skin")or G.kit(spec.asset))then spawn()end
end)
local bay=G.root(nil,"NYD Atelier")
local studioFrame=C(0,1420,0)
do
local smooth,concrete,metal=Enum.Material.SmoothPlastic,Enum.Material.Concrete,Enum.Material.Metal
local function part(name,cf,size,col,mat,reflect,shadow)
local p=G.part(bay,cf,size,col,mat,nil,nil,reflect)
p.Name=name
if shadow==false then p.CastShadow=false end
return p
end
part("Polished concrete",C(0,-.8,0),V(142,1.56,142),0x777B80,concrete,.06)
part("Inspection slab",C(0,-.011,0),V(34,.022,38),0x898D90,concrete,.08,false)
for _,x in ipairs({-44,-23,23,44})do
part("Slab joint",C(x,-.015,0),V(.045,.012,138),0x64686D,smooth,0,false)
end
for _,z in ipairs({-44,-24,24,44})do
part("Slab joint",C(0,-.015,z),V(138,.012,.045),0x64686D,smooth,0,false)
end
part("Closed ceiling",C(0,23,0),V(142,1.6,142),0x575B60,smooth)
for j=0,3 do
local f=A(0,pi*j/2,0)
part("Wall",f*C(0,11,-68),V(138,24,1.6),0xB9BDBF,concrete)
part("Lower wall",f*C(0,2.1,-67.12),V(137.5,4.2,.24),0x42464B,smooth)
part("Wall coping",f*C(0,4.28,-67),V(137.5,.18,.27),0x858A8D,metal,.08,false)
for _,x in ipairs({-45,0,45})do
part("Recess seam",f*C(x,13.3,-67.13),V(.11,17.9,.18),0x9B9EA1,smooth,0,false)
end
end
local wall=A(0,pi,0)
part("Service reveal",wall*C(0,8.5,-66.8),V(30,13,.44),0x383D42,metal,.06)
for j=0,5 do
part("Service shutter",wall*C(0,3.2+j*2.08,-66.52),V(28.8,1.96,.28),0x777D83,metal,.10,false)
end
local sign=part("Atelier plaque",wall*C(0,17.2,-66.85),V(20,2,.22),0x44484B,metal,.05,false)
G.sign(sign,"N Y D   /   A T E L I E R",0xEBEDF0,Enum.NormalId.Back)
local lamps={}
local function softbox(name,cf,size,color,brightness)
local box=part(name,cf,size,0xF5F5F2,smooth,0,false)
local lamp=Instance.new("SurfaceLight")
lamp.Name=name lamp.Face=Enum.NormalId.Bottom lamp.Range=27 lamp.Angle=106
lamp.Color=G.color(color)lamp.Brightness=brightness lamp.Shadows=false lamp.Parent=box
lamps[#lamps+1]=lamp
for _,z in ipairs({-size.Z*.35,size.Z*.35})do
local at=cf*V(0,.15,z)
part("Ceiling suspension",C(at.X,(at.Y+22.2)/2,at.Z),V(.12,22.2-at.Y,.12),0x56595D,metal,0,false)
end
end
softbox("Key softbox",C(-9.5,12.4,0)*A(0,0,.58),V(5.5,.24,20),0xFFF4E8,1.7)
softbox("Fill softbox",C(9.5,12.4,0)*A(0,0,-.58),V(5.5,.24,20),0xE9F1FF,1.5)
softbox("Front softbox",C(0,12.8,-12.5)*A(-.72,0,0),V(12.5,.24,4.6),0xF3F4F5,1.1)
softbox("Rear softbox",C(0,12.8,12.5)*A(.72,0,0),V(12.5,.24,4.6),0xF4EEE8,.9)
function G.studioLights()
local q=G.quality or 2
for i,l in ipairs(lamps)do
l.Enabled=bay.Parent~=nil and(i<=2 or q>=3)
l.Shadows=l.Enabled and q>=3 and i==1
end
end
end
bay:PivotTo(studioFrame)
G.studio=true
G.rims=1
G.previewLampChoice=nil
function G.studioLamp(on)
if not garage or not G.studio or not bay.Parent then return false end
if on==nil then G.previewLampChoice=not G.previewLampChoice else G.previewLampChoice=on==true end
if rig then rig.lampState=nil end
return G.previewLampChoice
end
function G.studioCourtesy(rig,on)
if not rig then return end
local lamp=rig.studioCourtesy
if not on then
if lamp and lamp.Enabled then lamp.Enabled=false end
return
end
local meta=rig.kit and rig.kit.meta
local d=meta and meta.doors
if not d or not d.L or not d.R or not rig.body.PrimaryPart then return end
if not lamp then
local a=Instance.new("Attachment")a.Name="Inspection cabin fill"
a.Position=V(0,meta.dims.height*.54,(d.L.z+d.L.z1+d.R.z+d.R.z1)*.25)a.Parent=rig.body.PrimaryPart
lamp=Instance.new("PointLight")lamp.Name="Inspection cabin fill"
lamp.Color=G.color(0xE5D9FA)lamp.Range=6 lamp.Brightness=.60 lamp.Shadows=false
lamp.Enabled=false lamp.Parent=a rig.studioCourtesy=lamp
end
if not lamp.Enabled then lamp.Enabled=true end
end
local function atelier(visible)
local was=bay.Parent~=nil
G.studio=visible
bay.Parent=visible and workspace or nil
if visible and not was then G.previewLampChoice=false elseif not visible then G.previewLampChoice=nil end
if rig then rig.stand=nil rig.lampState=nil if not visible then G.studioCourtesy(rig,false)end end
light.setStudio(visible and garage)
prefs()
end
flow.dest=1
local function startPoint()
if not timed then return R.places[flow.dest].start end
return R.routes[route].start
end
function G.stow()
if G.closeInspection then G.closeInspection()end
G.limbo=true
trial={active=false,gates={},next=1,elapsed=0}mark()
v=D.start({x=-13800,y=0,z=14000,yaw=0})
if rig then
local cf=C(v.x,v.y,v.z)
rig.bodyCF=rig:pose(cf,0,0,0,0,0)rig.stand=v
if rig.shadow then rig.shadow:PivotTo(cf)end
for _,l in ipairs(rig.lamps or{})do l.Enabled=false end rig.lampState=nil
end
end
function G.closeInspection()
local state=G.inspectPanels if not state then return end
if rig and rig.skin and rig.skin.inspectEngine then rig.skin:inspectEngine(false,0,true)end
G.inspectPanels=nil G.inspectRear=nil
if G.studioLamp then G.studioLamp(state.oldStudioLamp==true)end
if rig then rig:camera(false)rig.stand=nil end
ui:inspection(false)
G.preview=state.oldPreview orbit=state.oldOrbit elevation=state.oldElevation orbitHold=now+1.5 drag=nil
end
function G.leaveStudio()
G.closeInspection()
if not garage then return end
G.workshopEngine=false G.workshopEngineDetailed=false
if rig and rig.skin.inspectEngine then rig.skin:inspectEngine(false,0,true)end
garage=false atelier(false)flow.test=false ui:showMenu(false)drag=nil
end
local function toGarage()
G.closeInspection()
G.limbo=false
if damageUi then damageUi(nil)end
if G.leaveStolen then G.leaveStolen()end
garage=true
flow.test=false
drag=nil
cameraMode=1
trial.active=false
mark()
if G.works then G.works.close(true)end
ui:showMenu(true)
place(startPoint())
atelier(true)
orbit=-.79
orbitHold=now+1.7
spawn()
end
local function testRig()
local first=#effects.folder:GetChildren()
effects:test(D)
for i,p in ipairs(effects.folder:GetChildren())do
if i>first then
if p:IsA("Model")then p:PivotTo(C(R.testOffset)*p:GetPivot())
elseif p:IsA("BasePart")then p.CFrame=C(R.testOffset)*p.CFrame end
end
end
end
local function launch(bench)
G.closeInspection()
if not G.sourceReady(spec or Motors[index])then ui:message("МОДЕЛЬ ЕЩЁ НЕ ЗАГРУЗИЛАСЬ",2.5,now)return end
if G.works then G.works.close(true)end
G.workshopEngine=false G.workshopEngineDetailed=false
if rig and rig.skin.inspectEngine then rig.skin:inspectEngine(false,0,true)end
atelier(false)
garage=false prefs()
flow.test=bench==true
flow.protect=flow.time+1.4
ui:showMenu(false)
score=0
local r=R.routes[route]
place(bench and R.bench or startPoint())
if rig and rig.skin.engineHigh and G.quality<=2 then spawn()end
trial={bench=bench,next=1,active=timed and not bench,elapsed=0,gates=r.gates,target=r.target,started=false}
mark()
if bench then
trial.patch,trial.power=1,3
trial.patchName,trial.loadSpeed=D.patches[1][1],D.loads[3]
testRig()
end
ui:message(bench and "ГАЗ — СТЕНА   •   УДАР — СТЕНД"or timed and "ГАЗ   •   СТАРТ ТАЙМЕРА"or R.places[flow.dest].title,2.22,now)
if not bench and not timed and not G.tipped then
G.tipped=true
task.spawn(function()
for _,tip in ipairs({{5,"КНОПКА «КАРТА»   •   ВСЁ, ЧТО ЕСТЬ В ГОРОДЕ"},{24,"СТОП И «ВЫЙТИ»   •   ГОРОД ПЕШКОМ"},{26,"РАЗБИЛИ?   •   КНОПКА «РЕМОНТ»"}})do
task.wait(tip[1])
if garage or trial.active or trial.bench then return end
ui:message(tip[2],4,now)
end
end)
end
drag=nil
end
local function recover()
local fr=root:FindFirstChild("Foot")if fr then fr:FireServer("repair")end
local point
if cameraMode==4 then cameraMode=1 end
if trial.bench then
point=R.bench
elseif trial.active then
point=trial.gates[trial.next-1]or trial.start or R.routes[route].start
trial.elapsed=trial.elapsed+4
else
local e,_,t=R.near(v.x,v.z)
if not v.edge then point={x=v.x,y=v.y,z=v.z,yaw=v.yaw}
elseif e then
local yaw=math.atan2(e.dx,-e.dz)
if cos(yaw-v.yaw)<0 then yaw=D.turn(yaw+pi)end
point={x=e.a.x+t*e.dx+cos(yaw)*8,y=e.a.y+t*e.grade,z=e.a.z+t*e.dz+sin(yaw)*8,yaw=yaw}
end
end
local distance=v.distance
place(point or startPoint())
v.distance=distance
flow.protect=flow.time+1.4
spawn()
if trial.bench then testRig()end
for _,trace in ipairs(rig.traces)do trace:Clear()end
ui:message(trial.active and "РЕМОНТ   +4 С"or "МАШИНА ВОССТАНОВЛЕНА",1.56,now)
end
command=function(key)
if visiting or player:GetAttribute("OnFoot")or G.purchase or G.photoOn then return end
if not garage and trial.bench and(key=="load"or key=="patch"or key=="power")then
if key=="patch"then trial.patch=trial.patch%#D.patches+1
elseif key=="power"then trial.power=trial.power%#D.loads+1
elseif v.cool<=0 then
v.design=spec v.mid=spec.name=="VETRA"or spec.name=="ORBIT"
D.loadTest(v,trial.patch,trial.power)
end
trial.patchName,trial.loadSpeed=D.patches[trial.patch][1],D.loads[trial.power]
return
end
if key=="skeleton"then G.wireView=not G.wireView
elseif key=="audio"then mix.muted=not mix.muted
elseif garage then
if G.inspectPanels then
local s=G.inspectPanels
if key=="inspectback"or key=="studioinspect"then G.closeInspection()
elseif key=="inspectcabin"and s.canCabin then
s.cabin=not s.cabin s.yaw=.45 s.pitch=-.10
if s.cabin then s.rear=false G.inspectRear=nil if rig.skin.inspectEngine then rig.skin:inspectEngine(false,0,true)end end
rig:camera(s.cabin)
if s.cabin and rig.cabin and not rig.cabin.inside then s.cabin=false rig:camera(false)ui:message("САЛОН ЕЩЁ ЗАГРУЖАЕТСЯ",2.5,now)end
rig.stand=nil ui:inspection(true,s)
elseif key=="inspectrear"and s.canRear then
s.rear=not s.rear s.cabin=false G.inspectRear=s.rear or nil rig:camera(false)rig.stand=nil
if s.rear then orbit=2.62 elevation=7 orbitHold=now+4 end
ui:inspection(true,s)
elseif key=="inspectlamps"and s.canLamps and G.studioLamp then
s.lamps=not s.lamps G.studioLamp(s.lamps)ui:inspection(true,s)
elseif key=="zoom"then G.preview=G.preview==.8 and 1 or .8 end
return
elseif key=="studioinspect"then
if not G.studio or not rig or not rig.kit or not rig.kit.v3 or G.works and G.works.open then return end
local s={cabin=false,rear=false,doors=false,lamps=G.previewLampChoice==true,yaw=.45,pitch=-.10,
oldOrbit=orbit,oldElevation=elevation,oldPreview=G.preview,oldStudioLamp=G.previewLampChoice==true,
canCabin=rig.sourcePanel~=nil or spec.sourceCabin==true or rig.cabin~=nil,
canRear=spec.asset=="r63_sirocco"and rig.skin.inspectEngine~=nil and rig.skin.engineHigh==true,
canLamps=G.studioLamp~=nil}
G.inspectPanels=s G.inspectRear=nil G.preview=1 orbit=-.79 elevation=5.8 orbitHold=now+10 drag=nil
if G.studioLamp then G.studioLamp(s.lamps)end
ui:inspection(true,s)rig:camera(false)return
elseif key=="bay"then atelier(not G.studio)
elseif key=="lamps"then G.studioLamp()
elseif key=="works"then if G.works then G.works.show(spec)end return
elseif G.works and G.works.open and(key=="start"or key=="park"or key=="test"or key=="color"or key:sub(1,5)=="paint")then return
elseif key=="compare"then G.compare=G.compare and nil or spec
if G.pinned then G.compare=nil end
G.pinned=not G.pinned
elseif key=="zoom"then G.preview=G.preview==.8 and 1 or .8
elseif key=="start"then
if not G.sourceReady(spec)then ui:message("МОДЕЛЬ ЕЩЁ НЕ ЗАГРУЗИЛАСЬ",2.5,now)return end
if spec.owned==false then
if spec.auctionOnly then ui:message("ЭТА СЕРИЯ — ТОЛЬКО НА АУКЦИОНЕ",2.5,now)return end
G.purchase=true
local shop=root:FindFirstChild("Shop")
local ok,result=pcall(function()return shop and shop:InvokeServer("buy",spec.id)end)
G.purchase=false
if ok and result==true then
ui:message("КУПЛЕНО: "..(spec.title or spec.name).." "..spec.series,3,now)
G.refreshOwned()
else
ui:message(ok and result=="temporary"and "СОХРАНЕНИЕ НЕДОСТУПНО"or ok and result=="cash"and "НЕДОСТАТОЧНО ДЕНЕГ"or ok and result=="loading"and "МОДЕЛЬ ЕЩЁ НЕ ЗАГРУЗИЛАСЬ"or "ПОКУПКА НЕ УДАЛАСЬ",3,now)
end
return
end
G.homeIndex=index
if G.estateNet then G.saveLook()G.estate.veil(true,(spec.title or spec.name).." "..spec.series)G.estateNet:FireServer("out",spec.id)else launch(false)end
return
elseif key=="park"then
if G.estateNet then G.saveLook()G.estate.veil(true,"ПАРКИНГ")G.estateNet:FireServer("back")end
return
elseif key=="test"then if spec.auctionOnly and not spec.owned then ui:message("ЭТА СЕРИЯ — ТОЛЬКО НА АУКЦИОНЕ",2.5,now)return end launch(true)return
elseif key=="quality"or key=="auto"then
G.automatic=key=="auto"
G.quality=G.automatic and G.auto or G.quality%4+1
flow.quality=G.quality save()spawn()prefs()atelier(G.studio)
elseif key=="effects"then G.effects=not G.effects save()prefs()
elseif key=="shake"then G.motion=(G.motion+1)%3 G.shake=G.motion>0 save()
elseif key=="soft"then G.softBody=G.softBody==false and true or false spawn()prefs()
elseif key=="range"or key=="density"then G[key]=G[key]%5+1 save()
elseif key=="distance"then G[key]=G[key]%3+1 save()
elseif key=="tune"then G.tune=not G.tune
elseif key=="stats"then ui:meter()
elseif key=="credits"then ui:credits()return
elseif key=="sense"then flow.sense=(flow.sense or 2)%3+1
elseif(key=="prev"or key=="next")and G.estateNet then return 
elseif key=="prev"or key=="next"then
local step=key=="next"and 1 or -1
repeat index=(index-1+step)%#Motors+1 until not Motors[index].hidden and G.sourceReady(Motors[index])
paint=Motors[index].color
spawn()
elseif key:sub(1,5)=="paint"or key=="color"then
if spec.fixedLivery then ui:message("ЗАВОДСКАЯ ЛИВРЕЯ  •  ЦВЕТ СОХРАНЯЕТСЯ",2.4,now)return end
local want=tonumber(key:sub(6))or(paint%12+1)
if G.career and G.career.locked(want)then ui:message("ЭТОТ ЦВЕТ ОТКРОЕТСЯ НА УРОВНЕ "..G.career.locked(want),2.4,now)return end
paint=want
spawn()
elseif key=="traffic"then flow.enabled=not flow.enabled end
elseif key=="stats"then ui:meter()
elseif key=="garage"then if trial.bench or not G.estate then toGarage()else G.estate.home()end
elseif key=="music"then if G.radio then G.radio.toggle()end
elseif key=="settings"then if G.estate then G.estate.settings()end
elseif key=="hop"then if spec.cannon then if G.cannon then G.cannon.fire()end elseif spec.police then G.sirenOn=not G.sirenOn elseif G.works then G.works.cycle(spec,v.speed)end
elseif key=="map"then if G.openMap then G.openMap()end
elseif key=="lamps"then
G.lampChoice=not headlamps()
ui:message(G.lampChoice and "ФАРЫ ВКЛЮЧЕНЫ"or "ФАРЫ ВЫКЛЮЧЕНЫ",1.1,now)
elseif key=="view"or key=="inspect"then
cameraMode=key=="inspect"and(cameraMode==4 and 1 or 4)or cameraMode%5+1
orbit,zoom,elevation=-.8,25,6.1
setMode()
ui:message(({"ПОГОНЯ","ПАНОРАМА","САЛОН","ОСМОТР   /   ВРАЩАЙТЕ","КАПОТ"})[cameraMode],1.09,now)
elseif key=="reset"then recover()end
refresh()
end
local function canOrbit()
return ready and not garage and not visiting and cameraMode<=2 and not player:GetAttribute("OnFoot")
and not G.photoOn and not G.limbo and not G.purchase and not(G.rise and G.rise.playing)and ui:cameraAvailable()
and not(G.career and G.career.isOpen())and not(G.radio and G.radio.isOpen())
and not(G.life and G.life.isOpen())and not(G.estate and G.estate.panel)
end
input.InputBegan:Connect(function(io,processed)
if processed or not ready or player:GetAttribute("OnFoot")or G.photoOn then return end
local k=io.KeyCode
down[k]=true
local key=(garage and inMenu or keyboard)[k]
if key then command(key)end
if(garage or cameraMode==4)and(io.UserInputType==Enum.UserInputType.MouseButton1 or io.UserInputType==Enum.UserInputType.Touch)then
drag=io dragX=io.Position.X dragY=io.Position.Y
elseif canOrbit()and(io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 or io.UserInputType==Enum.UserInputType.MouseButton2)and ui:cameraFree(io.Position)then
motion.orbitBegin(io)
end
end)
input.InputChanged:Connect(function(io,processed)
if player:GetAttribute("OnFoot")then return end
if io.KeyCode==button.Thumbstick1 then stick=abs(io.Position.X)>.13 and io.Position.X or 0 end
if io.KeyCode==button.Thumbstick2 then
if not processed and canOrbit()then motion.orbitStick(io.Position.X,io.Position.Y)else motion.orbitStick(0,0)end
end
if canOrbit()then motion.orbitMove(io)else motion.orbitCancel()end
if io.KeyCode==button.ButtonR2 then rt=io.Position.Z end
if io.KeyCode==button.ButtonL2 then lt=io.Position.Z end
if garage and io.UserInputType==Enum.UserInputType.MouseWheel then G.preview=clamp((G.preview or 1)-io.Position.Z*.045,.77,1.4)end
if cameraMode==4 and io.UserInputType==Enum.UserInputType.MouseWheel then zoom=clamp(zoom-io.Position.Z*2,16,50)end
if drag and(garage or cameraMode==4)and(drag==io or io.UserInputType==Enum.UserInputType.MouseMovement)then
if G.inspectPanels and G.inspectPanels.cabin then
local s=G.inspectPanels s.yaw=clamp(s.yaw+(io.Position.X-dragX)*.004/ui.scale,-1.15,1.35)
s.pitch=clamp(s.pitch-(io.Position.Y-dragY)*.003/ui.scale,-.45,.32)
else
orbit=orbit+(io.Position.X-dragX)*.006/ui.scale
elevation=clamp(elevation+(io.Position.Y-dragY)*.032/ui.scale,1.3,18)
end
dragY=io.Position.Y
dragX=io.Position.X
orbitHold=now+3.8
end
end)
input.InputEnded:Connect(function(io)
down[io.KeyCode]=nil
if io.KeyCode==button.ButtonR2 then rt=0 end
if io.KeyCode==button.ButtonL2 then lt=0 end
if io==drag then drag=nil end
motion.orbitEnd(io)
if io.KeyCode==button.Thumbstick2 then motion.orbitStick(0,0)end
end)
input.WindowFocusReleased:Connect(function()
table.clear(down)
stick,rt,lt,drag=0,0,0,nil
motion.orbitCancel()
end)
local function inputs()
local gas=(down[button.W]or down[button.Up]or ui:key("gas"))and 1 or rt
local brake=(down[button.S]or down[button.Down]or ui:key("brake"))and 1 or lt
local turn=stick+((down[button.D]or down[button.Right]or ui:key("right"))and 1 or 0)
-((down[button.A]or down[button.Left]or ui:key("left"))and 1 or 0)
if ui:key("left")or ui:key("right")then turn=turn*({.64,.85,1})[flow.sense or 2]end
return clamp(gas-brake,-1,1),clamp(turn,-1,1),down[button.Space]or down[button.ButtonX]or ui:key("lock")
end
local function progressTrial(dt,gas)
if not trial.active then return end
if math.abs(gas)>.04 or abs(v.speed)>1 then trial.started=true end
if trial.started then trial.elapsed=trial.elapsed+dt end
local p=trial.gates[trial.next]
if not p then return end
if(p.x-v.x)^2+(p.z-v.z)^2<41^2 and abs(p.y-v.y)<15 then
trial.next=trial.next+1
score=score+150
if trial.next>#trial.gates then
trial.active=false
if trial.race then trial.done=true mark()return end
local record=not best[route]or trial.elapsed<best[route]
if record then best[route]=trial.elapsed end
local rank=trial.elapsed<=trial.target and "ЗОЛОТО"or trial.elapsed<=1.24*trial.target and "СЕРЕБРО"or "ФИНИШ"
ui:message(rank.."    "..UI.clock(trial.elapsed)..(record and "   ★"or ""),6.4,now)
score=score+1000
end
mark()
end
end
local sourceEyes={r63_sirocco=V(-1.33,3.55,-.35),r63_velaro=V(-1.22,3.65,-.35),r64_vxr=V(-1.38,3.30,-.20)}
function G.studioFraming(cf,rig,spec,ui,orbit,elevation)
local box=rig.studioBounds
if not box then
local lo,hi=V(1e9,1e9,1e9),V(-1e9,-1e9,-1e9)
local function extent(localCF,size)
local h=size*.5
for _,x in ipairs({-h.X,h.X})do for _,y in ipairs({-h.Y,h.Y})do for _,z in ipairs({-h.Z,h.Z})do
local p=localCF*V(x,y,z)
lo=V(math.min(lo.X,p.X),math.min(lo.Y,p.Y),math.min(lo.Z,p.Z))
hi=V(math.max(hi.X,p.X),math.max(hi.Y,p.Y),math.max(hi.Z,p.Z))
end end end
end
if rig.kit and rig.kit.v3 then
for _,e in ipairs(rig.kit.body)do extent(e.cf,e.size)end
for _,list in pairs(rig.kit.wheels)do for _,e in ipairs(list)do extent(e.cf,e.size)end end
else
local inv=cf:Inverse()
local function model(root)
for _,p in ipairs(root:GetDescendants())do
if p:IsA("BasePart")and p.Transparency<.99 then extent(inv*p.CFrame,p.Size)end
end
end
model(rig.body)
for _,w in ipairs(rig.wheels or{})do model(w.model)end
end
if lo.X>hi.X then lo=V(-4.5,0,-10)hi=V(4.5,spec.eye+1.6,10)end
lo-=V(.28,.28,.28)hi+=V(.28,1.0,.28)
box={lo=lo,hi=hi,center=(lo+hi)*.5,corners={}}
for _,x in ipairs({lo.X,hi.X})do for _,y in ipairs({lo.Y,hi.Y})do for _,z in ipairs({lo.Z,hi.Z})do box.corners[#box.corners+1]=V(x,y,z)end end end
rig.studioBounds=box
end
local w,h=ui.w,ui.h
local pad=clamp(math.min(w,h)*.025,8,20)
local x0,y0,x1,y1=pad,math.max(pad,math.min(h*.28,150*ui.scale)),w-pad,h-pad
local menu=ui.menuFrame
if ui.portrait then y1=math.min(y1,menu.Position.Y.Offset*ui.scale-pad)
else x0=math.max(x0,(menu.Position.X.Offset+menu.Size.X.Offset)*ui.scale+pad)end
if x1-x0<80 or y1-y0<80 then x0,y0,x1,y1=pad,pad,w-pad,h-pad end
local cx,cy=(x0+x1)*.5,(y0+y1)*.5
local radius=(ui.portrait and 40 or 28.5)*(G.preview or 1)
local fov=ui.portrait and 56 or 34.5
local y=clamp(spec.eye+elevation-3,1.52,13)
local pos,cam
for attempt=1,6 do
pos=cf*V(sin(orbit)*radius,y,-cos(orbit)*radius)
local base=CFrame.lookAt(pos,cf*box.center)
local focal=h/(2*math.tan(math.rad(fov)*.5))
local ray=V((cx-w*.5)/focal,(h*.5-cy)/focal,-1)
cam=base*CFrame.lookAt(V(),ray):Inverse().Rotation
local fit=1
for _,p in ipairs(box.corners)do
local v=cam:PointToObjectSpace(cf*p)
if v.Z>=-.1 then fit=2
else
local px=w*.5-v.X/v.Z*focal
local py=h*.5+v.Y/v.Z*focal
fit=math.max(fit,(cx-px)/math.max(1,cx-x0),(px-cx)/math.max(1,x1-cx),
(cy-py)/math.max(1,cy-y0),(py-cy)/math.max(1,y1-cy))
end
end
if fit<=1.0001 or attempt==6 then break end
local nextRadius=math.min(57,radius*math.min(1.55,fit*1.012))
if nextRadius>radius+.01 then radius=nextRadius
else fov=math.min(ui.portrait and 72 or 66,2*math.deg(math.atan(math.tan(math.rad(fov)*.5)*fit*1.015)))end
end
return pos,pos+cam.LookVector*(cf*box.center-pos).Magnitude,fov,cam.UpVector
end
local function view(dt,cf,body)
local pos,target,fov,up
if garage and rig and rig.skin.inspectEngine then
if not rig.skin:inspectEngine(G.workshopEngine==true or G.inspectRear==true,dt)then
G.workshopEngine=false G.workshopEngineDetailed=false
if G.inspectRear and G.inspectPanels then
G.inspectRear=nil G.inspectPanels.rear=false ui:inspection(true,G.inspectPanels)
end
end
elseif not garage and rig and(rig.skin.engineAngle or 0)>0 then
rig.skin:inspectEngine(false,0,true)G.workshopEngine=false G.workshopEngineDetailed=false
end
if garage and G.inspectPanels then
local s=G.inspectPanels
if s.cabin then
local eye=sourceEyes[spec.asset]or(rig.sourcePanel and rig.sourcePanel.eyeAt)or(rig.cabin and rig.cabin.eyeAt)or V(-1.22,spec.eye,spec.seat)
local seat=body*C(eye)*A(0,-s.yaw,0)*A(s.pitch,0,0)
pos=seat.Position target=seat*V(0,0,-12)up=body.UpVector fov=ui.portrait and 88 or 76
else
local radius=(ui.portrait and 40 or 25.5)*(G.preview or 1)
pos=cf*V(sin(orbit)*radius,clamp(elevation,1.5,18),-cos(orbit)*radius)
target=cf*V(0,rig.kit.meta.dims.height*.55,0)fov=ui.portrait and 58 or 44
end
elseif garage and G.workshopEngine then
pos=body*(ui.portrait and V(3,10.8,13.3)or V(5,10.6,12.6))
target=body*V(0,3.1,4.4)
local direction=CFrame.lookAt(pos,target,body.UpVector)local distance=(target-pos).Magnitude
if ui.portrait then target=target-direction.UpVector*(distance*.18)fov=56
else target=target-direction.RightVector*(distance*.14*ui.w/ui.h)fov=39 end
up=body.UpVector
elseif garage and G.workshopCabin then
local eye=sourceEyes[spec.asset]or(rig.sourcePanel and rig.sourcePanel.eyeAt)or(rig.cabin and rig.cabin.inside and rig.cabin.eyeAt or V(-1.22,spec.eye,spec.seat))
pos=body*eye
target=body*(eye+V(ui.portrait and 1.65 or 2.5,-.88,-1.7))
up=body.UpVector fov=ui.portrait and 76 or 82
elseif garage then
if not G.tune and not drag and now>orbitHold then orbit=orbit+dt*.115 end
if G.studio then
pos,target,fov,up=G.studioFraming(cf,rig,spec,ui,orbit,elevation)
else
local radius=(ui.portrait and 40 or 28.5)*(G.preview or 1)
local dx,dz=sin(orbit)*radius,-cos(orbit)*radius
pos=cf*V(dx,clamp(spec.eye+elevation-3,1.52,13),dz)
target=cf*V(0,2.21,0)
local direction=CFrame.lookAt(pos,target)
if ui.portrait then
target=target-V(0,6.65,0)
fov=56
else
target=target-direction.RightVector*(radius*.182*ui.w/ui.h)
fov=34.5
end
end
elseif cameraMode==4 then
local r=ui.portrait and zoom*1.48 or zoom
pos=cf*V(sin(orbit)*r,elevation,-cos(orbit)*r)
target=cf*V(0,2.1,0)
fov=ui.portrait and 55 or 36
elseif cameraMode==5 then
pos=body*V(0,spec.eye+.14,-3.19)
target=body*V(0,spec.eye-2,-63)
fov=71+8*min(1,abs(v.speed)/245)
elseif cameraMode==3 and rig.cabin and rig.cabin.inside then
pos,target,up,fov=rig.cabin:camera(dt,body,v,ui.portrait)
elseif cameraMode==3 then
local actualEye=sourceEyes[spec.asset]or(rig.sourcePanel and rig.sourcePanel.eyeAt)
local eye=body*C(actualEye or V(-1.22,spec.eye,spec.seat))
local st=rig and rig.kit and rig.kit.meta and rig.kit.meta.steer
if st and not actualEye then
local n=V(st.n[1],st.n[2],st.n[3]).Unit
local upw=(V(0,1,0)-n*n.Y).Unit
eye=body*C(V(st.c[1],st.c[2],st.c[3])+n*1.7+upw*(st.r+.45))
end
pos=eye.Position
target=eye*V(0,actualEye and(spec.asset=="r64_vxr"and -2.5 or -3.2)or -.96,-47)
up=eye.UpVector
fov=actualEye and(ui.portrait and 84 or 68)or(ui.portrait and 88 or 76)
else
if not canOrbit()then motion.orbitCancel()end
pos,target,fov=motion.chase(dt,v,spec,cameraMode==2) 
end
if not(garage and G.studio)and cameraMode~=3 and cameraMode~=5 and R.space then
local from=cf*V(0,3.8,0)
pos=R.space.clip(from,pos)
local free=garage and 1 or flow:sight(from,pos,v,G.patrols and G.patrols())
G.viewFree=G.viewFree or 1
G.viewFree+=(free-G.viewFree)*(1-math.exp(-dt*(free<G.viewFree and 9 or 2.2)))
if G.viewFree<.985 then pos=from:Lerp(pos,G.viewFree)end
end
camera.CFrame=CFrame.lookAt(pos,target,up or V(0,1,0))
camera.Focus=C(target)
camera.FieldOfView=camera.FieldOfView+(fov-camera.FieldOfView)*min(1,dt*13)
end
local lastHit,hadAudio=0,false
local footRemote=root:WaitForChild("Foot",30)
local armsRemote=root:WaitForChild("ArmsNet",30)
local StreetBank="rbxassetid://126947639420129"
local Peds=module("Peds")
local street={on=false,cops={},stars=0,seenAt=0,shotAt=0,spawnAt=0,reloadUntil=0,aiming=false,hitFlash=0}
local controlsRef
task.spawn(function()
local pm=player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule",15)
if pm then pcall(function()controlsRef=require(pm):GetControls()end)end
end)
local hud=Instance.new("ScreenGui")
hud.Name="NYDStreet"hud.ResetOnSpawn=false hud.IgnoreGuiInset=false hud.DisplayOrder=5
local function chip(text,x,y,w,h,color,parent)
local b=Instance.new("TextButton")
b.AnchorPoint=Vector2.new(1,1)b.Position=UDim2.new(1,x,1,y)b.Size=UDim2.fromOffset(w,h)
b.BackgroundColor3=color b.BackgroundTransparency=.12 b.TextColor3=Color3.new(1,1,1)
b.Font=Enum.Font.GothamBlack b.TextSize=17 b.Text=text b.AutoButtonColor=true b.Visible=false
local c=Instance.new("UICorner")c.CornerRadius=UDim.new(0,14)c.Parent=b
b.Parent=parent or hud
return b
end
local function polish(b,round,accent)
local s=Instance.new("UIStroke")s.Color=accent or Color3.fromRGB(255,255,255)s.Transparency=.55 s.Thickness=2
s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=b
local g=Instance.new("UIGradient")g.Rotation=90
g.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(170,170,180))g.Parent=b
if round then b:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(.5,0)end
return b
end
local exitButton=polish(chip("ВЫЙТИ   H",-18,0,150,46,Color3.fromRGB(24,30,40)))
exitButton.AnchorPoint=Vector2.new(1,0)exitButton.Position=UDim2.new(1,-18,0,168)
local carLabel=Instance.new("TextLabel")
carLabel.AnchorPoint=Vector2.new(1,0)carLabel.Position=UDim2.new(1,-16,0,104)carLabel.Size=UDim2.fromOffset(190,22)
carLabel.BackgroundTransparency=1 carLabel.Font=Enum.Font.GothamBold carLabel.TextSize=16 carLabel.TextColor3=Color3.fromRGB(255,140,110)
carLabel.TextStrokeTransparency=.4 carLabel.TextXAlignment=Enum.TextXAlignment.Right carLabel.Text=""carLabel.Parent=hud
local soundLabel=Instance.new("TextLabel")
soundLabel.Position=UDim2.new(0,12,1,-30)soundLabel.Size=UDim2.fromOffset(420,20)soundLabel.BackgroundTransparency=1
soundLabel.Font=Enum.Font.Gotham soundLabel.TextSize=13 soundLabel.TextColor3=Color3.fromRGB(255,170,120)
soundLabel.TextXAlignment=Enum.TextXAlignment.Left soundLabel.TextStrokeTransparency=.5 soundLabel.Text=""soundLabel.Parent=hud
local versionTag=soundLabel:Clone()versionTag.Position=UDim2.new(0,8,1,-24)versionTag.TextSize=11 versionTag.TextColor3=Color3.fromRGB(160,170,180)
versionTag.Text="NYD R91"versionTag.Parent=hud
hud.Parent=player:WaitForChild("PlayerGui")
local function sound(start,length,volume,parent,looped)
local s=Instance.new("Sound")
s.SoundId=StreetBank s.Volume=volume s.Looped=looped==true
s.RollOffMaxDistance=900 s.RollOffMinDistance=25
s.Parent=parent or workspace
local function region()
if looped then s.LoopRegion=NumberRange.new(start,start+length)s.PlaybackRegion=NumberRange.new(start,start+length)
else s.PlaybackRegion=NumberRange.new(start,start+length)end
s.PlaybackRegionsEnabled=true
end
if s.IsLoaded then region()s:Play()else s.Loaded:Once(function()region()s:Play()end)end
return s
end
local function character()
local c=player.Character
return c,c and c:FindFirstChild("HumanoidRootPart"),c and c:FindFirstChildOfClass("Humanoid")
end
local Guns=module("Guns")
module("Boom").client({G=G,camera=function()return camera end,sound=function(...)if street.oneShot then street.oneShot(...)end end,ignore=function()return{player.Character or vehicles,vehicles,scene}end}) 
local arms=module("Arms").client({Guns=Guns,G=G,R=R,ui=ui,player=player,input=input,run=run,street=street,flow=flow,Peds=Peds,ny=ny,scene=scene,root=root,remote=armsRemote,
character=character,camera=function()return camera end,car=function()return Vector3.new(v.x,v.y,v.z)end})
G.arms=arms
function G.ownBoom(at)
if not rig or not car then return end
local body=car
v.speed=0 G.blown={t=os.clock(),seed=math.random(),car=car}
G.explodeCar(body,{power=1.1,still=true})
if not body.PrimaryPart and rig.body then G.boom.burn(rig.body.PrimaryPart,CFrame.new(0,2.4,-3.4),12)end
end
do 
local say=ui.message
function ui:message(text,seconds,t)if street.on then arms.say(text,nil,seconds)else say(self,text,seconds,t)end end
end
function G.placeExit()
local on=street.on
local vp=camera.ViewportSize
if vp.X<2 then return end
local vert=vp.X/vp.Y<1.17
local f=math.min(vp.X/(vert and 680 or 1240),vp.Y/(vert and 1160 or 736))
local inset=0 pcall(function()inset=game:GetService("GuiService"):GetGuiInset().Y end)
if type(inset)~="number"then inset=0 end
local small=f<.82
exitButton.Size=small and UDim2.fromOffset(math.floor(122*math.max(f/.6,.8)),36)or UDim2.fromOffset(150,46)
exitButton.TextSize=small and 13 or 16
exitButton.AnchorPoint=Vector2.new(1,0)
local y=(vert and 288 or math.max(61/f,77)+97)*f-inset
if ui.hopOn and not vert then 
exitButton.Size=UDim2.fromOffset(math.floor(math.min(150,124*f)),math.floor(math.max(30,39*f)))y+=2*f
end
local right=22*f
if not on and not vert and input.TouchEnabled then
local room=vp.Y-451*f-(y+inset)-3
if room<exitButton.Size.Y.Offset then
if room>=30 then exitButton.Size=UDim2.fromOffset(exitButton.Size.X.Offset,math.floor(room))
else right=345*f end
end
end
exitButton.Position=on and UDim2.new(1,-12,0,52-inset)or 
UDim2.new(1,-math.floor(right),0,math.floor(y))
end
function ui.onHop()G.placeExit()end
function ui.onLayout()pcall(G.placeExit)pcall(G.placeCash)end
function G.placeCash()
local vp=camera.ViewportSize
if vp.X<2 then return end
wallet.Enabled=not garage and not(G.story and G.story.playing)and not(G.showroom and G.showroom.on)
local vert=vp.X/vp.Y<1.17
local f=math.min(vp.X/(vert and 680 or 1240),vp.Y/(vert and 1160 or 736))
local touch=input.TouchEnabled
local small=f<.82
local w,h=small and 118 or 156,small and 26 or 32
local H=vp.Y/f
local x,y=27*f,0
local inset=0
if not wallet.IgnoreGuiInset then pcall(function()inset=game:GetService("GuiService"):GetGuiInset().Y end)end
if type(inset)~="number"then inset=0 end
if street.on then x,y=12,9+200*(touch and .63 or .89)+8+inset 
elseif touch then y=((vert and H-437 or math.max(93,61/f))+178)*f
else y=(H-200-8)*f-h end
G.chipY=(touch and y+h+5 or y-5)/f
cashLabel.Size=UDim2.fromOffset(w,h)cashLabel.TextSize=small and 16 or 20
cashLabel.Position=UDim2.fromOffset(math.floor(x),math.floor(y-inset))
G.purse={x=math.floor(x),y=math.floor(y),w=w,h=h,H=H*f} 
if G.cashPop then G.cashPop.Position=UDim2.fromOffset(math.floor(x)+w+60,math.floor(y-inset)+h/2-26)end
end
CAM():GetPropertyChangedSignal("ViewportSize"):Connect(function()pcall(G.placeExit)pcall(G.placeCash)end)
local function setFoot(on)
if street.on==on then return end
if G.rise and G.rise.playing then G.rise.stop()end
if G.photo and G.photo.active then G.photo.close()end 
street.on=on
if on and rig then rig:camera(false)end 
if on and player:GetAttribute("NoCar")and G.stow then if G.leaveStudio then G.leaveStudio()end G.stow()end
if rig and rig.skin and rig.skin.swingDoor then rig.skin:swingDoor("L")end
if on and damageUi then damageUi(nil)end
G.placeExit()G.placeCash()
stick,rt,lt,drag=0,0,0,nil table.clear(down)
street.clearInput()
motion.orbitCancel()
local _,_,h=character()
if on then
if h then camera.CameraSubject=h end
camera.CameraType=Enum.CameraType.Custom
player.CameraMode=Enum.CameraMode.Classic
player.CameraMaxZoomDistance=26 player.CameraMinZoomDistance=6
if controlsRef then controlsRef:Enable()end
if not controlsRef then task.spawn(function()local t0=os.clock()repeat task.wait(.2)until controlsRef or os.clock()-t0>15 if controlsRef and street.on then controlsRef:Enable()end end)end
table.clear(down)drag=nil
task.spawn(function()
local t0=os.clock()
repeat
local _,hrp=character()
local ray=RaycastParams.new()ray.RespectCanCollide=true ray.FilterDescendantsInstances={player.Character}
if hrp and hrp.Position.Y>-60 and workspace:Raycast(hrp.Position,Vector3.new(0,-9,0),ray)then break end
task.wait(.05)
until os.clock()-t0>5 or not street.on
if street.on then footRemote:FireServer("landed")end
end)
ui:visit(true)
if not player:GetAttribute("InApartment")then ui:message(arms.mode=="touch"and "ДЕРЖИТЕ КАРТОЧКУ ОРУЖИЯ — ВЕСЬ АРСЕНАЛ"or "H — В МАШИНУ   •   Q — СМЕНА   •   B — АРСЕНАЛ   •   V — ВИД",2.8,now)end
else
if h then pcall(function()h:UnequipTools()end)h.AutoRotate=true h.CameraOffset=Vector3.zero end
input.MouseBehavior=Enum.MouseBehavior.Default
camera.FieldOfView=70
arms.leave()
if controlsRef then controlsRef:Disable()end
camera.CameraType=Enum.CameraType.Scriptable
ui:visit(false)
table.clear(down)flow.protect=flow.time+1.2 setMode()
end
end
local function footAction()
if street.ride then G.ride.leave()
elseif street.on then footRemote:FireServer("enter")
elseif not garage and not visiting and not trial.active and not trial.bench and math.abs(v.speed)<4 then footRemote:FireServer("exit")end
end
exitButton.Activated:Connect(footAction)
street.dropButton=polish(chip("ВЫСАДИТЬ",-180,0,150,46,Color3.fromRGB(24,30,40)))street.dropButton.AnchorPoint=Vector2.new(1,0)
street.dropButton.Activated:Connect(function()if G.ride then G.ride.drop()end end)
input.InputBegan:Connect(function(io,processed)
if processed or not ready or street.menu or player:GetAttribute("InStore")or player:GetAttribute("InApartment")then return end
if io.KeyCode==Enum.KeyCode.H or io.KeyCode==Enum.KeyCode.DPadDown then footAction()end
end)
if footRemote then
footRemote.OnClientEvent:Connect(function(op,kind,fine,turn,gone)
if op=="force"then if street.force then G.safe("forceEvent",street.force.event,kind,fine)end return end
if op=="patrolImpact"then
if not garage and rig and v and typeof(kind)=="Vector3"and typeof(fine)=="Vector3"and type(turn)=="table"then
D.patrolState(v,turn[1])
rig.ballistic=v.ballistic
mix:patrolStrike(turn[2])
G.patrolMark(rig,v,kind,fine,turn[2],turn[3])
end
return
end
if op=="note"then
ui:message(tostring(kind),3.2,now)
return
end
if op=="takecar"then
local i,at=tonumber(kind),fine
if i and Motors[i]and typeof(at)=="Vector3"then
if not G.sourceReady(Motors[i])then
G.leaveStudio()G.stow()
if G.estate then G.estate.veil(true,"ЗАГРУЖАЕМ МОДЕЛЬ")end
local t=os.clock()
repeat task.wait(.2)until G.sourceReady(Motors[i])or os.clock()-t>20 or player:GetAttribute("OnFoot")
if not G.sourceReady(Motors[i])or player:GetAttribute("OnFoot")then
if G.estate then G.estate.veil(false)end
if not player:GetAttribute("OnFoot")and G.estateNet then G.estateNet:FireServer("home")end
ui:message("МОДЕЛЬ НЕ ЗАГРУЗИЛАСЬ  •  МАШИНА В ПАРКИНГЕ",3.5,now)return
end
end
index=i paint=Motors[i].color or 1 G.homeIndex=i
G.stolen=nil
if G.estate then paint,G.rims=G.estate.look(Motors[i].id)end
if G.leaveStudio then G.leaveStudio()end
G.limbo=false
spawn()
place({x=at.X,y=0,z=at.Z,yaw=type(turn)=="number"and turn or math.pi/2})
trial={active=false,gates={},next=1,elapsed=0}
flow.protect=flow.time+3
if type(turn)~="number"then task.delay(.4,function()footRemote:FireServer("hijack",at)end)end
motion.sweep()
if G.estate then G.estate.veil(false)end
ui:message("ВАША "..(Motors[i].title or Motors[i].name).." "..(Motors[i].series or "").."  •  ХОРОШЕЙ ДОРОГИ",3.2,now)
end
return
end
if op=="busted"then
setFoot(false)
street.clearCops()
local text=kind=="blown"and G.blownText(turn)or(kind=="wasted"and "ВЫ ПОГИБЛИ"or "ВАС ПОЙМАЛИ").."   •   ШТРАФ $"..tostring(fine or 0)
local lost=type(gone)=="table"and#gone>0 and "ЗАПРЕЩЁННОЕ ОРУЖИЕ ИЗЪЯТО: "..(#gone>3 and#gone.." ШТ."or table.concat(gone,", "))or nil
if lost then task.delay(4.4,function()ui:message(lost,5,now)end)end
if G.estate then G.estate.veil(true,lost and text.."\n"..lost or text)task.delay(9,function()G.estate.veil(false)end)
else G.homeCar()spawn()launch(false)end
ui:message(text,4,now)
end
end)
end
function G.blownText(who)return(type(who)=="string"and who~=""and "ВАШУ МАШИНУ ВЗОРВАЛ "..who or "ВАША МАШИНА ВЗОРВАЛАСЬ").."   •   ОНА СНОВА В ПАРКИНГЕ"end
player:GetAttributeChangedSignal("OnFoot"):Connect(function()setFoot(player:GetAttribute("OnFoot")==true)end)
player.CharacterAdded:Connect(function()
arms.reset()
end)
function street.visibleFrom(from,observer)
local target=Vector3.new(v.x,v.y+2.6,v.z)
if street.on then
local _,r=character()
if not r then return false end
target=r.Position+Vector3.new(0,1.3,0)
end
local omit={vehicles,observer,ny}
if player.Character then table.insert(omit,player.Character)end
local patrol=workspace:FindFirstChild("MidtownPatrol")
if patrol then table.insert(omit,patrol)end
local params=RaycastParams.new()params.FilterDescendantsInstances=omit
return workspace:Raycast(from,target-from,params)==nil
end
local chase=module("Chase").client({armour=module("Armour"),G=G,R=R,D=D,Motors=Motors,flow=flow,street=street,player=player,ui=ui,scene=scene,ny=ny,vehicles=vehicles,sound=sound,foot=footRemote,
look=function()return index*100+(tonumber(paint)or 0)end})
if ui.radar then ui.radar.cops=street.cops ui.radar.wanted=function()return player:GetAttribute("Wanted")or 0 end end
local cashPop=Instance.new("TextLabel")
cashPop.AnchorPoint=Vector2.new(0,0)cashPop.Position=UDim2.new(0,30,0,280)cashPop.Size=UDim2.fromOffset(190,26)cashPop.TextXAlignment=Enum.TextXAlignment.Left
cashPop.BackgroundTransparency=1 cashPop.Font=Enum.Font.GothamBlack cashPop.TextSize=20 cashPop.TextColor3=Color3.fromRGB(120,255,150)
cashPop.TextStrokeTransparency=.4 cashPop.Text=""cashPop.TextTransparency=1 cashPop.Parent=hud G.cashPop=cashPop G.placeCash()
local lastCash=player:GetAttribute("Cash")
player:GetAttributeChangedSignal("Cash"):Connect(function()
local cash=player:GetAttribute("Cash")or 0
if lastCash and cash>lastCash then
cashPop.Text="+$"..tostring(math.floor(cash-lastCash))
cashPop.TextTransparency=0
game:GetService("TweenService"):Create(cashPop,TweenInfo.new(1.6,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{TextTransparency=1}):Play()
end
lastCash=cash
end)
street.force=module("Force").client(G,street,chase,scene)
G.onEnterCar=function()if street.on and footRemote then footRemote:FireServer("enter")end end
local hijackMap={}
for i,s in ipairs(Motors)do if s.asset and not s.auctionOnly and not s.cabin then hijackMap[s.asset.."_t3"]=i hijackMap[s.asset.."_v3"]=i end end
flow.onKnock=function(at,power,kind,slip)
local d=(at-camera.CFrame.Position).Magnitude
if d>420 then return end
mix:knock(at,power,kind)
if kind=="r"and d<220 then effects:ground(at,power*26,slip or 0)end
end
if R.space then module("Posts").install(G,R,{knock=function(...)flow.onKnock(...)end,eye=function()return camera.CFrame end})end 
G.patrols=function()return street.cops end
flow.onHijack=function(a,obj)
if not street.on then return end
local _,hrp=character()
if street.menu or not hrp or(hrp.Position-Vector3.new(a.x,a.y,a.z)).Magnitude>16 then return end
local pick=G.kindOf(obj,a.id)
local at={x=a.x,y=a.y,z=a.z,yaw=a.yaw}
flow:take(a)
street.seize(at,obj,pick)
end
function G.kindOf(obj,id)
local kind=obj:GetAttribute("Kit")or ""
return hijackMap[kind]or hijackMap[kind:gsub("_lod$","")]or((id or 1)%4+1)
end
function street.seize(at,obj,pick,how)
index=pick
G.stolen=true G.rims=1
local nearest=math.huge
local actual=G.color(obj:GetAttribute("TrafficPaint")or palette[Motors[pick].color])
for i,hex in ipairs(palette)do
if i>12 then break end
local col=G.color(hex)
local d=(col.R-actual.R)^2+(col.G-actual.G)^2+(col.B-actual.B)^2
if d<nearest then nearest=d paint=i end
end
G.limbo=false
spawn()
place(at)
flow.protect=flow.time+1.5
footRemote:FireServer("hijack",Vector3.new(at.x,at.y,at.z),pick,how)
ui:message((how=="quiet"and "УГНАНО ТИХО"or "УГНАНО").."  •  "..((Motors[pick].title or Motors[pick].name).." "..Motors[pick].series),2.6,now)
end
function G.badge()
local kit=rig.kit if not kit or not kit.name then return end
for _,k in ipairs(rig.skin and rig.skin.parts or{})do
if spec.doors and k.e.side and k.e.cat=="P"then k.part.Color=Color3.fromRGB(236,238,240)
elseif spec.army and k.e.cat=="C"then k.part.Color=Color3.fromRGB(52,56,42)k.part.Reflectance=.02 end
end
rig.bar=spec.squad~="army"and not spec.cannon and module("Chase").bar(rig.body,kit.name,rig.body.PrimaryPart.CFrame)or nil
if spec.squad then module("Armour").boards(rig.body,rig.body.PrimaryPart.CFrame,spec.squad)end
rig.barLit=nil
if G.glideForget then G.glideForget(rig.body)end
end
function street.sirenTick()
local on=G.sirenOn==true and rig~=nil and rig.bar~=nil and not street.on and not garage
if rig and rig.bar then
local Chase=module("Chase")local p=on and Chase.beat(now)or 0
if rig.barLit~=p then rig.barLit=p Chase.flash(rig.bar,p)end
end
local s=street.wail
if on then
if not s or not s.Parent then s=sound(1,8,.75,rig.body.PrimaryPart,true)s.Name="Siren"street.wail=s end
local me=street.me or{}street.me=me me.v=v
local list=flow.sirens if not list then list=street.alone or{}street.alone=list table.clear(list)flow.sirens=list end
list[#list+1]=me
elseif s then s:Destroy()street.wail=nil end
end
function street.copDoors(x,z)
local best,bd
local lists={street.cops,chase.block and chase.block.cars or nil}
for n,list in pairs(lists)do for _,q in ipairs(list)do
local k=n==1 and q or q.cop
local ok,far=chase.takable(k,x,z)
if ok and street.copCar(k)and(not bd or far<bd)then best,bd=k,far end
end end
for _,n in ipairs({"tank","tank2"})do
local u=street.force and street.force[n]
if u and not u.down and not u.exit and u.frame and u.Hull then
local p=u.frame:PointToObjectSpace(Vector3.new(x,u.frame.Position.Y,z))local dx,dz=math.max(0,abs(p.X)-4.4),math.max(0,abs(p.Z)-11)
local far=dx*dx+dz*dz
if far<10^2 and(not bd or far<bd)then best,bd=u,far u.tank=n end
end
end
local pr=street.copPrompt
if not best then if pr and pr.Enabled then pr.Enabled=false end street.copBest=nil return end
if not pr or not pr.Parent then
pr=Instance.new("ProximityPrompt")pr.Name="HijackPolice"pr.Style=Enum.ProximityPromptStyle.Custom pr.HoldDuration=.8
pr.MaxActivationDistance=11 pr.RequiresLineOfSight=false pr.ActionText="Угнать"pr.Enabled=false
pr.Triggered:Connect(function()if street.copBest then street.takeCop(street.copBest)end end)
street.copPrompt=pr
end
local at=best.tank and best.Hull or best.model.PrimaryPart
if pr.Parent~=at then pr.Parent=at end
pr.MaxActivationDistance=best.tank and 18 or best.unit=="army"and 13 or best.unit=="swat"and 13 or 11 pr.HoldDuration=best.tank and 1.8 or .8
pr.ObjectText=best.tank and "БТР армии"or best.unit=="army"and "Броневик армии"or best.unit=="swat"and "Броневик спецназа"or "Полицейская машина"
street.copBest=best
if not pr.Enabled then pr.Enabled=true end
end
function street.copCar(k)
local kit=k.model:GetAttribute("Kit")or ""
local want=k.tank and "street_btr"or kit:find("^bastion")and(k.unit=="army"and "street_bastion"or "street_swat")or k.unit=="army"and "street_garmy"or kit:find("^gclass")and "street_gpolice"or kit=="police97_t3"and "street_police97"or kit=="police_t3"and "street_police"or nil
if not want then return end
for i,m in ipairs(Motors)do if m.id==want then return i end end
end
function street.takeCop(k)
local _,hrp=character()
if not street.on or street.menu or not hrp then return end
if k.tank then 
local pick,u,n=street.copCar(k),k,k.tank if not pick or street.force[n]~=u or u.down or not u.frame then return end
local p,l=u.frame.Position,u.frame.LookVector if(p-hrp.Position).Magnitude>24 then return end
if street.copPrompt then street.copPrompt.Enabled=false street.copPrompt.Parent=nil end street.copBest=nil
local stub=Instance.new("Model")street.force.event("drop",n)
street.seize({x=p.X,y=p.Y,z=p.Z,yaw=math.atan2(l.X,-l.Z)},stub,pick,n)stub:Destroy()
ui:message(input.TouchEnabled and "БТР ВАШ  •  ОГОНЬ: КНОПКА СПРАВА"or "БТР ВАШ  •  ОГОНЬ: КЛАВИША H",4.5,now)
return
end
local ok,far=chase.takable(k,hrp.Position.X,hrp.Position.Z)
local pick=ok and far<16^2 and street.copCar(k)
if not pick then return end
local model=k.model
if street.copPrompt then street.copPrompt.Enabled=false street.copPrompt.Parent=nil end street.copBest=nil
local at=chase.steal(k)if not at then return end
G.sirenOn=k.unit~="army"
street.seize(at,model,pick,"police")
if k.unit=="army"then ui:message("БРОНЕВИК ВАШ  •  ПУЛИ ЕГО ПОЧТИ НЕ БЕРУТ",4,now)return end
ui:message((input.TouchEnabled and "УГНАНО  •  СИРЕНА: КНОПКА СПРАВА"or "УГНАНО  •  СИРЕНА: КЛАВИША H").."  •  ВСЕ УСТУПАЮТ",4,now)
end
street.block=function()return chase.block end
do local ok,res=pcall(function()return module("Ride").client({G=G,player=player,street=street,flow=flow,store=root,parent=scene,character=character,Motors=Motors,arms=arms,chase=chase,Chase=module("Chase"),sound=sound,
car=function()return v,rig end,index=function()return index end,
say=function(a,b)arms.say(a,b,3.6)if not street.on then ui:message(a,3.6,now)end end,
ask=function(uid,name,done)G.askRide(uid,name,done)end,
fade=function()if G.estate then G.estate.veil(true)task.delay(.35,function()G.estate.veil(false)end)end end,
landed=function()task.spawn(function()task.wait(.3)footRemote:FireServer("landed")end)end})
end)if ok then G.ride=res else warn("[NYD] ride: "..tostring(res))end end
function G.askRide(uid,name,done)
local gui=player:WaitForChild("PlayerGui")local old=gui:FindFirstChild("NYDRideAsk")if old then old:Destroy()end
local s=Instance.new("ScreenGui")s.Name="NYDRideAsk"s.ResetOnSpawn=false s.DisplayOrder=57 s.IgnoreGuiInset=true s.Parent=gui
local vp=camera.ViewportSize local k=math.clamp(math.min(vp.X/900,vp.Y/520),.62,1.2)if vp.X<vp.Y then k=math.clamp(vp.X/460,.62,1.2)end
local function round(o,r)local c=Instance.new("UICorner")c.CornerRadius=UDim.new(0,r*k)c.Parent=o end
local f=Instance.new("Frame")f.AnchorPoint=Vector2.new(.5,0)f.Position=UDim2.new(.5,0,0,(vp.X<vp.Y and 210 or 108)*k)f.Size=UDim2.fromOffset(420*k,122*k)f.BackgroundColor3=Color3.fromRGB(12,17,24)f.BackgroundTransparency=.06 f.BorderSizePixel=0 f.Parent=s round(f,16)
local function text(y,h,msg,size,color,font)local t=Instance.new("TextLabel")t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(16*k,y*k)t.Size=UDim2.fromOffset(388*k,h*k)t.Font=font t.TextSize=size*k t.TextColor3=color t.Text=msg t.TextXAlignment=Enum.TextXAlignment.Center t.TextTruncate=Enum.TextTruncate.AtEnd t.Parent=f end
text(10,24,name.." хочет сесть к вам",19,Color3.fromRGB(244,248,252),Enum.Font.GothamBlack)text(35,18,"Он сможет стрелять из окна",14,Color3.fromRGB(157,176,194),Enum.Font.GothamMedium)
local function button(x,w,msg,bg,fg,yes)local b=Instance.new("TextButton")b.Position=UDim2.fromOffset(x*k,64*k)b.Size=UDim2.fromOffset(w*k,46*k)b.BackgroundColor3=bg b.BorderSizePixel=0 b.Font=Enum.Font.GothamBlack b.TextSize=17*k b.TextColor3=fg b.Text=msg b.Name=yes and "Yes"or "No"b.Selectable=false b.Parent=f round(b,12)
b.Activated:Connect(function()if s.Parent then s:Destroy()done(yes)end end)end
button(12,240,"ПУСТИТЬ",Color3.fromRGB(255,176,58),Color3.fromRGB(20,24,31),true)button(260,148,"НЕТ",Color3.fromRGB(43,54,69),Color3.fromRGB(244,248,252),false)
task.delay(26,function()if s.Parent then s:Destroy()end end)
end
flow.onPick=function(p,obj)
local _,hrp=character()
if not street.on or street.menu or not hrp or not G.lock then return end
local pick=G.kindOf(obj,1)local m=Motors[pick]
local x,y,z=flow:bay(p)
if(hrp.Position-Vector3.new(x,y,z)).Magnitude>16 then return end
G.lock.open({level=G.lockOf(module("Life").value(m)),title=(m.title or m.name).." "..(m.series or ""),
there=function()
local _,r=character()local bx,by,bz=flow:bay(p)
return street.on and p.car==obj and r~=nil and(r.Position-Vector3.new(bx,by,bz)).Magnitude<20
end,
done=function(what)
if p.car~=obj then return end
local bx,by,bz,yaw=flow:bay(p)
if what=="open"then
street.seize({x=bx,y=by,z=bz,yaw=yaw},obj,pick,"quiet")flow:emptied(p)
elseif what=="lost"then
flow:hoot(p)footRemote:FireServer("alarm",Vector3.new(bx,by,bz))ui:message("СРАБОТАЛА СИГНАЛИЗАЦИЯ  •  УХОДИТЕ",3,now)
end
end})
end
do local Lock=module("Lock")G.lock=Lock.client({G=G,player=player,street=street,input=input,run=run})G.lockOf=Lock.of end
local runAt=0
local function runOver(hrp,x,z,yaw,speed,y)
if y and math.abs(hrp.Position.Y-(y+3))>7 then return end 
local lx=(hrp.Position.X-x)*math.cos(yaw)+(hrp.Position.Z-z)*math.sin(yaw)
local lz=-(hrp.Position.X-x)*math.sin(yaw)+(hrp.Position.Z-z)*math.cos(yaw)
if math.abs(lx)<3.8 and math.abs(lz)<8.6 and math.abs(speed)>12 and now>runAt then
runAt=now+1.2
local fwd=Vector3.new(math.sin(yaw),0,-math.cos(yaw))*(speed>0 and 1 or -1)
hrp.AssemblyLinearVelocity=fwd*math.min(90,math.abs(speed)*.7)+Vector3.new(0,28,0)
local _,_,h=character()
if h then h:ChangeState(Enum.HumanoidStateType.FallingDown)end
footRemote:FireServer("hitbycar",math.abs(speed))
end
end
task.spawn(function()module("Boutique").client({G=G,R=R,store=root,player=player,street=street,input=input,camera=function()return camera end})end)
local shopRemote=root:WaitForChild("Shop",30)
if shopRemote then Guns.bench({black=function()if G.life and G.life.black then G.life.black()end end,G=G,player=player,run=run,input=input,street=street,shop=shopRemote,Shoot=module("Arms"),camera=function()return camera end,view=function()return camera.ViewportSize end,chime=function()if not mix.muted then mix:chime()end end})end 
do
local screen,draw,sel,scrollY,busy,notice,detailsY,link,currentData
local ink=Color3.fromRGB(17,22,32)
local panel=Color3.fromRGB(34,42,55)
local stone=Color3.fromRGB(168,185,201)
local paper=Color3.fromRGB(241,245,251)
local mint=Color3.fromRGB(115,236,198)
local gold=Color3.fromRGB(255,199,116)
local rose=Color3.fromRGB(248,126,133)
local function close()
currentData=nil
if link then link:Disconnect()link=nil end
if screen then screen:Destroy()screen=nil end
street.menu=false street.mouseFire=false street.firing=false
end
local function rect(parent,typeName,x,y,w,h,bg)
local f=Instance.new(typeName)f.Size=UDim2.fromOffset(w,h)f.Position=UDim2.fromOffset(x,y)
f.BackgroundColor3=bg or ink f.BackgroundTransparency=bg and 0 or 1 f.BorderSizePixel=0
if bg then local r=Instance.new("UICorner")r.CornerRadius=UDim.new(0,9)r.Parent=f end
f.Parent=parent return f
end
local function label(f,x,y,w,h,msg,col,size)
local t=rect(f,"TextLabel",x,y,w,h)
t.Text=msg t.TextColor3=col or paper t.Font=Enum.Font.GothamBold t.TextSize=size or 15
t.TextXAlignment=Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd
return t
end
local function list(f,x,y,w,h,canvas)
local sc=rect(f,"ScrollingFrame",x,y,w,h)
sc.CanvasSize=UDim2.fromOffset(0,canvas)sc.ScrollBarThickness=4 sc.ScrollBarImageColor3=stone
sc.ScrollingDirection=Enum.ScrollingDirection.Y sc.Active=true return sc
end
local function request(id)
if busy or not screen then return end
busy=true
local ok,res=pcall(function()return shopRemote:InvokeServer("arms",id)end)
notice=ok and(res==true and "Готово"or({cash="Не хватает денег",away="Подойдите к кассе",full="Уже максимум",wait="Повторите через мгновение"})[res])or "Нет ответа"
local got,new=pcall(function()return shopRemote:InvokeServer("catalog")end)
busy=false
if screen then
if got and new and currentData and currentData.mode==new.mode then draw(new)else close()end
end
end
draw=function(data)
currentData=data
local portrait=camera.ViewportSize.X<camera.ViewportSize.Y
local w,h=portrait and 412 or 754,portrait and 675 or 435
screen:ClearAllChildren()
local frame=rect(screen,"Frame",0,0,w,h,ink)
frame.AnchorPoint=Vector2.new(.5,.5)frame.Position=UDim2.fromScale(.5,.5)frame.Active=true
local scale=Instance.new("UIScale")scale.Parent=frame
local function resize()
if not screen or not scale.Parent then return end
scale.Scale=math.max(.1,math.min(1.23,(screen.AbsoluteSize.X-14)/w,(screen.AbsoluteSize.Y-14)/h))
end
resize()
if link then link:Disconnect()end
link=screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
if not screen or not frame.Parent then return end
if(camera.ViewportSize.X<camera.ViewportSize.Y)~=portrait then draw(data)else resize()end
end)
label(frame,18,8,w-200,32,"LIBERTY   /   АРСЕНАЛ",mint,18)
label(frame,w-172,10,120,28,"$ "..data.cash,paper,17)
local x=rect(frame,"TextButton",w-43,6,36,35,panel)x.Text="×"x.TextColor3=paper x.TextSize=23 x.Activated:Connect(close)
local lw=portrait and w-32 or 305
local left=list(frame,14,54,lw,portrait and 202 or 351,#data.items*59)
local dx=portrait and 14 or 336 local dy=portrait and 271 or 54 local dw=w-dx-14
local item=data.items[sel]or data.items[1]
local function price(a)
if a.active then return "Снять",mint end
if a.owned then return "Установить",paper end
return "$"..a.price,a.price>data.cash and rose or gold
end
for i,a in ipairs(data.items)do
local row=rect(left,"TextButton",0,(i-1)*59,lw-10,54,a==item and Color3.fromRGB(42,72,76)or panel)
row.Text=""
local cost,col=price(a)
label(row,12,4,lw-33,24,a.title,paper,15)
label(row,12,27,lw-136,21,a.group,stone,13)
local state=label(row,lw-140,27,118,21,a.active and "Надето"or a.owned and "Куплено"or cost,col,14)
state.TextXAlignment=Enum.TextXAlignment.Right
row.Activated:Connect(function()
if busy then return end
sel=i scrollY=left.CanvasPosition.Y detailsY=0 notice=nil draw(data)
end)
end
left.CanvasPosition=Vector2.new(0,scrollY)
label(frame,dx,dy,dw,26,item.title,paper,19)
local stats=item.mag and string.format("%d × %d  •  %d патр.  •  %.2f с%s  •  %d м",item.damage,item.pellets,item.mag,item.reload,item.shells and "/шт"or "",math.floor(item.range*.28))or ""
if item.supply then
stats=item.armor and("Защита "..math.floor(data.armor).." → "..item.armor.."   •   без лечения")or "Здоровье до 100   •   броня сохраняется"
if item.armor and data.armor>=item.armor then stats="Уже надета такая же или более прочная броня"end
end
label(frame,dx,dy+27,dw,24,stats,stone,14)
local a=item.mag and string.format("Темп %d/мин  •  Разброс %.2f  •  Отдача %.1f",60/item.rate,item.spread*1000,item.kick*1000)or ""
if item.clip then
a=string.format("%d + %d   •   %d/мин   •   разброс %.2f   •   отдача %.1f",item.clip,item.stock,60/item.rate,item.spread*1000,item.kick*1000)
end
label(frame,dx,dy+50,dw,21,a,mint,13)
local entries=item.mods or{}
if not item.owned then entries={item}end
local right=list(frame,dx,dy+80,dw,h-dy-114,#entries*62+2)
if#entries==0 then label(right,0,2,dw,42,"Куплено  •  дополнительных модулей нет",stone,14)end
for j,b in ipairs(entries)do
local row=rect(right,"TextButton",0,(j-1)*62,dw-9,56,panel)row.Text=""
local cost,col=price(b)
local title=b==item and "Купить"or b.title
label(row,11,4,dw-150,24,title,paper,15)
local sub=b.desc or(b.active and "Уже надето"or b.owned and "Из гардероба"or "Сразу после оплаты")
label(row,11,28,dw-138,22,sub,stone,13)
local status=label(row,dw-141,7,118,41,cost,col,15)
status.TextXAlignment=Enum.TextXAlignment.Right
if b.color then rect(row,"Frame",dw-182,11,32,32,Color3.fromHex(string.format("%06x",b.color)))end
row.Activated:Connect(function()
scrollY=left.CanvasPosition.Y detailsY=right.CanvasPosition.Y
if not b.owned and b.price>(player:GetAttribute("Cash")or data.cash)then
data.cash=player:GetAttribute("Cash")or data.cash
notice="Не хватает $"..(b.price-data.cash)draw(data)return
end
request(b.id)
end)
end
right.CanvasPosition=Vector2.new(0,detailsY)
label(frame,15,h-30,w-30,26,data.temporary and "Временная сессия • сохранения отключены"or notice or("Выбор слева   /   Модули одного типа заменяют друг друга"),gold,13)
end
function G.openCatalog()
street.hidePicker()
if screen then close()return end
if busy then return end
busy=true
local ok,data=pcall(function()return shopRemote:InvokeServer("catalog")end)
busy=false
if not ok or not data or not street.on then return end
if(data.mode=="arms"or data.mode=="black")and G.bench then G.bench.open(data)return end
sel=data.mode=="arms"and 4 or 1 scrollY=0 detailsY=0 notice=nil
street.menu=true street.clearInput()
screen=Instance.new("ScreenGui")screen.Name="NYDAtelier"screen.ResetOnSpawn=false screen.DisplayOrder=120
screen.Parent=player:WaitForChild("PlayerGui")
local token=screen
draw(data)
task.spawn(function()
while token==screen do
local data=currentData
local _,r=character()
if not r or not street.on or(data.mode=="arms"and not player:GetAttribute("InStore"))then close()break end
local cash=player:GetAttribute("Cash")
if not busy and cash and data.cash~=cash then
data.cash=cash
local current=screen:FindFirstChildOfClass("Frame")
if current then
local scrolls={}
for _,child in ipairs(current:GetChildren())do if child:IsA("ScrollingFrame")then table.insert(scrolls,child.CanvasPosition.Y)end end
scrollY=scrolls[1]or 0 detailsY=scrolls[2]or 0
end
draw(data)
end
task.wait(.25)
end
end)
end
end
local function streetTick(dt)
if score<(street.lastScore or 0)then street.lastScore=score end
street.bank=(street.bank or 0)+(score-(street.lastScore or 0))
street.lastScore=score
if now>(street.payAt or 0)and street.bank>=60 and footRemote then
street.payAt=now+2.5
local points=math.min(4000,math.floor(street.bank/10)*10)
footRemote:FireServer("earn",points)
street.bank-=points
end
local onFoot=street.on
local outside=onFoot and not street.menu and not player:GetAttribute("InStore")and not player:GetAttribute("InApartment")
local touch=input.TouchEnabled
exitButton.Visible=ready and not garage and not G.limbo and not visiting and not onFoot and math.abs(v.speed)<4 and not trial.active and not trial.bench
if G.enterPrompt then G.enterPrompt.Enabled=outside and not G.limbo end
if onFoot then
local _,hrpRun=character()
if hrpRun then
exitButton.Visible=outside and(street.ride~=nil or(hrpRun.Position-Vector3.new(v.x,v.y,v.z)).Magnitude<=16)
for _,a in ipairs(street.ride and{}or flow.cars)do
if a.obj and not(a.hidden and flow.time<a.hidden)and(a.x-hrpRun.Position.X)^2+(a.z-hrpRun.Position.Z)^2<14^2 then runOver(hrpRun,a.x,a.z,a.yaw,a.velocity,a.y)end
end
for _,cop in ipairs(street.cops)do
if not cop.dead and(cop.v.x-hrpRun.Position.X)^2+(cop.v.z-hrpRun.Position.Z)^2<14^2 then runOver(hrpRun,cop.v.x,cop.v.z,cop.v.yaw,cop.v.speed,cop.v.y)end
end
end
end
street.dropButton.Visible=not onFoot and not garage and not visiting and G.ride~=nil and G.ride.mates()>0 and math.abs(v.speed)<4
if street.dropButton.Visible then street.dropButton.Position=UDim2.new(exitButton.Position.X.Scale,exitButton.Position.X.Offset-exitButton.Size.X.Offset-8,0,exitButton.Position.Y.Offset)street.dropButton.Size=exitButton.Size street.dropButton.TextSize=exitButton.TextSize end
exitButton.Text=onFoot and not street.ride and(touch and "В МАШИНУ"or "В МАШИНУ   H")or(touch and "ВЫЙТИ"or "ВЫЙТИ   H")
arms.tick(dt,outside)
local health=player:GetAttribute("CarHealth")or 100
local puncture=v.ballistic and v.ballistic.count>0
carLabel.Text=(health<100 and not onFoot)and((puncture and "ПРОКОЛ  "or "МАШИНА  ")..math.floor(health).."%")or ""
if not onFoot and math.abs(v.speed)>20 then
local folder=workspace:FindFirstChild("MidtownPatrol")
if folder and now>(street.runAt or 0)then
for _,m in ipairs(folder:GetChildren())do
local r=m:FindFirstChild("HumanoidRootPart")
if r and(r.Position-Vector3.new(v.x,r.Position.Y,v.z)).Magnitude<7 then street.runAt=now+.3 footRemote:FireServer("runover",m)end
end
end
end
if now>(street.audioCheck or 12)and not street.audioDone then
street.audioCheck=now+5
if not street.audioPreload then
street.audioPreload=true
task.spawn(function()
local list={}
for _,sv in ipairs(game:GetService("SoundService"):GetChildren())do if sv:IsA("Sound")then list[#list+1]=sv end end
pcall(function()game:GetService("ContentProvider"):PreloadAsync(list)end)
street.audioReady=true
end)
end
if street.audioReady then
local missing={}
for _,sv in ipairs(game:GetService("SoundService"):GetChildren())do
if sv:IsA("Sound")and string.find(sv.SoundId,"rbxassetid")and not sv.IsLoaded then missing[#missing+1]=sv.Name end
end
if#missing>0 and not street.audioTold then street.audioTold=true warn("[NYD] sounds not loaded: "..table.concat(missing,", "):sub(1,160))end 
if#missing==0 then street.audioDone=true end
end
end
local tx,tz=v.x,v.z
if onFoot then local _,hrp=character()if hrp then tx,tz=hrp.Position.X,hrp.Position.Z end end
street.top=spec and spec.top
if not garage then chase.tick(dt,v,tx,tz,onFoot,clamp(player:GetAttribute("Wanted")or 0,0,5),now)elseif#street.cops>0 then chase.clear()end
street.sirenTick()
if outside and not street.ride then if now>(street.doorAt or 0)then street.doorAt=now+.2 street.copDoors(tx,tz)if G.ride then local _,r=character()G.ride.doors(r and r.Position)end end
elseif street.copPrompt and street.copPrompt.Enabled then street.copPrompt.Enabled=false end
G.safe("force",street.force.tick,dt,tx,tz,street.stars or 0)
end
G.lampChoice=nil
function headlamps()
if garage and G.studio then return G.previewLampChoice==true end
if G.lampChoice~=nil then return G.lampChoice end
return G.lightsOn==true
end
local carHull
local function hullTick(on)
if on and rig and rig.skin and rig.skin.meta and rig.body and rig.body.PrimaryPart then
if not carHull or carHull.rig~=rig or carHull.parts[1].Parent==nil then
if carHull then for _,p in ipairs(carHull.parts)do p:Destroy()end end
carHull={rig=rig,parts=G.hull(rig.body.PrimaryPart.CFrame,rig.skin.meta,workspace)}
end
elseif carHull then
for _,p in ipairs(carHull.parts)do p:Destroy()end
carHull=nil
end
end
function G.autoQualityDriving()
return G.automatic and not garage and not street.on and not player:GetAttribute("OnFoot")and not visiting
and not player:GetAttribute("InApartment")and not player:GetAttribute("InParking")and not player:GetAttribute("InStore")
and not G.limbo and not G.opening and not trial.bench and not street.menu and not G.purchase
and not G.photoOn and not(G.photo and G.photo.active)and not(G.rise and G.rise.playing)
and ui:cameraAvailable()and not(G.career and G.career.isOpen())
and not(G.radio and G.radio.isOpen())and not(G.life and(G.life.isOpen()or G.life.sheet))and not(G.estate and G.estate.panel)
end
do
local told={}
local function why(e)return debug.traceback(tostring(e),2)end
function G.safe(name,f,...)
local r=table.pack(xpcall(f,why,...))
if r[1]then return table.unpack(r,2,r.n)end
local k=name..tostring(r[2]):sub(1,90)
if not told[k]then told[k]=true warn("[NYD] "..name.." failed:",tostring(r[2]):sub(1,600))end
end
end
local function render(delta)
if not ready then return end
if G.inspectPanels and(not garage or not G.studio or player:GetAttribute("OnFoot"))then G.closeInspection()end
if rig and v then
D.patrolState(v,not garage and player:GetAttribute("PatrolDamage")or nil)
rig.ballistic=v.ballistic
end
if rig and rig.skin and rig.skin.steam and(rig.skin.steamFx or(v.radiator or 0)>=.3 or v.ballistic and v.ballistic.motor>=2)then rig.skin:steam(v)end
if rig and rig.plume then effects:smoke(rig,v)end
if G.roadLight then
if garage or G.limbo or G.blown or not car or not car.Parent then G.roadLight.hide()end
G.safe("lamps",G.lampLight.tick,G,math.min(delta,.1),CAM().CFrame.Position)
end
if rig and v and not garage and not street.on then G.tank(rig,v,player:GetAttribute("CarHealth")or 100,math.min(delta,.1))end
if G.estate then G.safe("estate",G.estate.tick,math.min(delta,.1))end
if G.radio then G.safe("radio",G.radio.tick,math.min(delta,.1))end
if G.prompts then G.safe("prompts",G.prompts.tick,math.min(delta,.1))end
if G.career then G.safe("career",G.career.tick,math.min(delta,.1),v)end
if G.limbo and not street.on and not garage then G.autoQualityStep(G.autoBudget,G.quality,false,delta)now=now+math.min(.102,delta)return end
if G.photo then
if G.photo.active then G.autoQualityStep(G.autoBudget,G.quality,false,delta)G.photoFrame(math.min(delta,.06))return end
G.photo.door()
end
if G.copter then
G.safe("copters",G.copter.tick,math.min(delta,.1))
if G.copter.flying then G.autoQualityStep(G.autoBudget,G.quality,false,delta)G.photoFrame(math.min(delta,.06))G.safe("copter",G.copter.frame,math.min(delta,.1))if G.life and G.life.air then G.safe("life",G.life.air)end return end
end
if G.rise then
if G.rise.playing then G.autoQualityStep(G.autoBudget,G.quality,false,delta)G.photoFrame(math.min(delta,.06))G.rise.frame(math.min(delta,.06))return end
G.rise.tick()
end
if G.story then 
if G.story.playing then G.autoQualityStep(G.autoBudget,G.quality,false,delta)G.photoFrame(math.min(delta,.06))G.story.frame(math.min(delta,.06))return end
G.safe("story",G.story.tick)
end
if G.life then G.safe("life",G.life.tick,math.min(delta,.1))end
if G.moments and not garage then
local x,z,yaw=v.x,v.z,v.yaw
if street.on then local _,hrp=character()if hrp then x,z=hrp.Position.X,hrp.Position.Z local l=hrp.CFrame.LookVector yaw=math.atan2(l.X,-l.Z)end end
G.moments.tick(math.min(delta,.06),x,z,yaw,street.on and 0 or v.speed,not G.limbo and not visiting and not trial.bench or street.on and not player:GetAttribute("InApartment")and not player:GetAttribute("InParking"),not street.on)
end
local wasVisiting=visiting
visiting=shops(v,math.min(delta,.12),not garage and not trial.active and not trial.bench)
local walker=v
if street.on then
local _,hrp=character()
if hrp then walker=setmetatable({x=hrp.Position.X,z=hrp.Position.Z,speed=0},{__index=v})end
end
if not(garage and G.studio)then G.safe("crowds",crowds,walker,math.min(delta,.12),not(garage or visiting or trial.bench))end
if G.heist then G.safe("heist",G.heist.tick,math.min(delta,.12),walker)end
if G.showroom then G.safe("showroom",G.showroom.tick,math.min(delta,.1))end
if G.perks then G.safe("perks",G.perks.tick,math.min(delta,.1))end
if G.gangs then G.safe("gangs",G.gangs.tick,math.min(delta,.1))end
if G.market then G.safe("market",G.market.tick,math.min(delta,.1))end
if G.cannon then G.safe("cannon",G.cannon.tick,math.min(delta,.1))end
if G.yard then G.safe("yard",G.yard.frame,os.clock(),camera.CFrame.Position)end
if G.convoy then G.safe("convoy",G.convoy.tick,math.min(delta,.12),walker,garage or trial.active or G.story and G.story.on)end
if walker.x>R.origin+2750 or G.airport.active then G.safe("airport",G.airport.tick,walker,math.min(delta,.12))if G.liberty then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end end
if G.ride and not G.rideDone then G.safe("ride",G.ride.tick,math.min(delta,.1))end G.rideDone=false
G.safe("street",streetTick,math.min(delta,.06))
hullTick(street.on and not garage and not G.limbo)
if street.on then
G.autoQualityStep(G.autoBudget,G.quality,false,delta)
local _,hrp=character()
now=now+math.min(.102,delta)
v.speed=0
local walker=v
if hrp then walker=setmetatable({x=hrp.Position.X,z=hrp.Position.Z,speed=0},{__index=v})end
flow.footMode=true flow.realCar=v
G.safe("traffic",flow.update,flow,walker,math.min(delta,.06),false,D,index,palette[paint])
flow.footMode=false flow.realCar=nil
if G.pump then G.pump()end
if G.posts then G.safe("posts",G.posts,math.min(delta,.06))end
if G.shine and rig and rig.skin then G.shine.tick(math.min(delta,.06),rig.bodyCF,rig.skin.meta and rig.skin.meta.dims,flow.cars,true)end
if hrp and os.clock()>=(G.shopTick or 0)then
G.shopTick=os.clock()+.18
show(hrp.Position.X,hrp.Position.Z,false)
end
mix.away=(G.limbo or not hrp)and 0 or math.clamp(1-(hrp.Position-V(v.x,v.y,v.z)).Magnitude/70,0,1)
local s_,v_ if street.ride then s_,v_=G.ride.engine(math.min(delta,.1),v)end
pcall(mix.tick,mix,s_ or spec,v_ or v,delta,cameraMode==3 and not s_,s_==nil)
mix.away=nil
motion.tick(math.min(delta,.06),false,v,rig,nil)
light.rainTick(camera,G.limbo and player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach")
return
end
if visiting then
G.autoQualityStep(G.autoBudget,G.quality,false,delta)
v.speed=0
if G.shine then G.shine.tick(math.min(delta,.06),nil,nil,flow.cars,false)end
if not wasVisiting then table.clear(down)drag=nil if damageUi then damageUi(nil)end end
flow.protect=flow.time+.2
flow:update(v,math.min(delta,.06),false,D,index,palette[paint])
if os.clock()>=(G.shopTick or 0)then
G.shopTick=os.clock()+.18
show(v.x,v.z,false)
end
pcall(mix.tick,mix,spec,v,delta,cameraMode==3,true)
return
elseif wasVisiting then
table.clear(down)flow.protect=flow.time+1.6 setMode()
end
ui:sample(delta,rig.skin)
do
local q=G.autoQualityStep(G.autoBudget,G.quality,G.autoQualityDriving(),delta)
if q~=G.quality then G.quality=q flow.quality=q prefs()end
end
if G.automatic and rig.skin.lod and not rig.skin.v3 and rig.skin.lod~=(G.quality<=2 and 1 or 0)and v.serial==0 and math.abs(v.speed)<1 and not garage then spawn()end
local dt=min(.102,delta)
if not G.pace or G.pace<=0 then G.pace=dt end
G.pace+=(math.clamp(dt,G.pace*.55,G.pace*1.8)-G.pace)*.09
G.owed=math.clamp((G.owed or 0)+dt-G.pace,-.03,.08)
do
local more=math.clamp(G.owed*.12,-G.pace*.12,G.pace*.12)
G.owed-=more
dt=min(.102,G.pace+more)
end
now=now+dt
if camera~=CAM() or camera.CameraType~=Enum.CameraType.Scriptable then takeCamera()end
ui:layout(camera.ViewportSize.X,camera.ViewportSize.Y)
local gas,turn,lock=inputs()
if G.hold then gas,turn,lock=0,0,true end
v.mass=spec.mass or 1550 v.ramp=spec.ramp==true
v.dims=rig.skin and rig.skin.meta and rig.skin.meta.dims or nil
if cameraMode==4 and not v.crashComplete and math.abs(gas)>.06 then cameraMode=1 setMode()end
if cameraMode==4 then gas,turn,lock=0,0,true end
if not garage then
local span=dt
local steps=math.max(1,math.floor(span*120+.5))
for _=1,steps do
if not D.step(R,spec,v,gas,turn,lock,span/steps)then recover()break end
if trial.bench then R.testWall(v,D)end
end
progressTrial(dt,gas)
score=score+v.slide*abs(v.speed)*dt*.59
if now>=nextDetail then local lead=math.clamp(v.speed,0,330)*.7 show(v.x,v.z,false,v.x+sin(v.travel)*lead,v.z-cos(v.travel)*lead)nextDetail=now+.117 end
end
if G.pump then G.pump()end
if G.posts then G.safe("posts",G.posts,dt)end
if garage and not G.studio and now>=nextDetail then show(v.x,v.z)nextDetail=now+.16 end
local near,contact=0,false
if not(garage and G.studio)then near,contact=G.safe("traffic",flow.update,flow,v,dt,garage,D,index,palette[paint])near=near or 0 end
if not garage then
if v.serial>0 and rig.serial~=v.serial then
mix:hit(v.hit.force,v.hit)
rig:pose(C(v.x,v.y+.027,v.z)*A(0,-v.yaw,0),v.pitch,v.roll,v.steer,v.spin,v.bob)
G.safe("strike",effects.strike,effects,rig,v,D)rig.serial=v.serial
if v.crashComplete then
cameraMode=4 orbit=v.hit.view or -.81 elevation=6.9 zoom=25 setMode()
ui:message("УДАР   "..math.floor(v.hit.nominal or v.hit.power).." КМ/Ч   •   ОСМОТР",2.4,now)
elseif v.failed then ui:message("ОТКАЗ   /   НУЖЕН РЕМОНТ",3,now)
elseif v.hit.force>.36 then ui:message("УДАР   •   ОСМОТР   V",1.56,now)end
elseif near>0 and not contact then
if G.career and not trial.active then G.career.near()else
score=score+85
ui:message("ВПРИТИРКУ    +85",.72,now)end
motion.near()
end
if G.career then score=score+G.career.chain(v,dt,contact,trial.active or trial.bench)end 
ui:update(v,spec,trial,score,now,dt)
ui:hopButton(spec.cannon or spec.police and spec.squad~="army"or not spec.street and G.works~=nil and G.works.can(spec),G.works and G.works.hop.mode or 0,spec.cannon and(G.cannon and G.cannon.ready()and "ОГОНЬ ИЗ ПУШКИ"or "ЗАРЯЖАЕТСЯ…")or spec.police and(G.sirenOn and "СИРЕНА: ВКЛЮЧЕНА"or "СИРЕНА")or nil)
if damageUi then damageUi(v,rig.skin,now)end
end
effects:tick(dt)
local interior=v.edge and v.edge.tunnel
adaptation=adaptation+((interior and 1 or 0)-adaptation)*(1-math.exp(-dt*5.2))
light.adapt(adaptation)
rig.ride=v.suspension
rig.fast=abs(v.speed)>14 and not garage and not v.tumble and not(rig.skin and rig.skin.swinging)
local cf=C(v.x,v.y+.027,v.z)*A(0,-v.yaw,0)*A(math.atan(v.grade),0,0)
local roadFrame=cf
if v.tumble then 
local t=v.tumble
cf=t.frame*C(0,.027,0)
for _,k in ipairs(t.knocks)do
effects:ground(k.at,k.power,k.slip or 0)
if k.power>5 and now>(G.knockAt or 0)then G.knockAt=now+.12 mix.crash(k.power>13 and "r"or "l",math.clamp(k.power/24,.25,1.1),.88+math.random()*.2)end
if(k.slip or 0)>24 then v.scrape=.75 end
end
table.clear(t.knocks)
if t.down and not t.told then t.told=true ui:message("ПЕРЕВЕРНУЛИСЬ   •   ГАЗ ИЛИ РУЛЬ: ВСТАТЬ НА КОЛЁСА",2.8,now)end
end
if v.hop and not v.tumble then cf=D.hopped(v,cf)end 
if garage and G.studio then cf=studioFrame end
if G.works then
local was=rig.air
rig.air=G.works.frame(spec,v.speed,dt,garage)
if garage and(rig.air or was)then rig.stand=nil end
end
if G.blown then
if G.blown.car~=car then G.blown=nil
else v.speed=0 cf=cf*module("Boom").toss(os.clock()-G.blown.t,G.blown.seed,1.1)end
end
local body=rig.bodyCF
if not garage or not body or rig.stand~=v then
body=rig:pose(cf,v.pitch,v.roll,v.steer,v.spin,v.bob)
if v.tumble or v.hop then rig.shadow:PivotTo(roadFrame)end
rig.stand,rig.bodyCF=v,body
end
local inStudio=garage and G.studio
G.studioCourtesy(rig,inStudio and spec.sourceCabin and G.inspectPanels and G.inspectPanels.cabin==true)
if rig.skin and rig.skin.lights then
local lit=headlamps()
local bl,br=(v.damage and v.damage[1]or 0)>.62,(v.damage and v.damage[2]or 0)>.62
local stop=v.brake and(abs(v.speed)>.6 or gas<-.05)or false 
local state=(lit and 1 or 0)+(stop and 2 or 0)+(bl and 4 or 0)+(br and 8 or 0)+(inStudio and 16 or 0)+(G.quality>=4 and 32 or 0)
G.roadLight.tick(dt,roadFrame,lit and not garage and not v.tumble and not v.airborne and not G.blown,not bl,not br,G.lightsOn==true)
if rig.lampState~=state then
rig.lampState=state rig.skin:lights(lit,stop)
if not inStudio and rig.glow==nil and G.quality>=2 then rig.glow=G.lampGlow(rig.body.PrimaryPart,rig.skin.meta)or false end
if rig.glow then G.setGlow(rig.glow,not inStudio and lit,not inStudio and stop,bl,br)end
for i,l in ipairs(rig.lamps or{})do
local broken=(i==1 and bl)or(i==2 and br)
l.Enabled=lit and not broken
l.Shadows=G.quality>=4
end
ui:lamps(lit)
end
end
if rig.braking~=v.brake then
rig.braking=v.brake
if rig.skin and rig.skin.lights then
else
for _,p in ipairs(rig.brakes)do if p.Parent then p.Color=G.color(v.brake and 0xFF2936 or 0xEB0B1E)end end
end
rig.flash.Brightness=v.brake and abs(v.speed)>.6 and(G.lightsOn and 1.12 or .22)or 0
end
if cameraMode==3 and rig.dash then rig.dash.Text=string.format("%03d    %s",math.floor(abs(v.speed)),v.speed<0 and "R"or tostring(v.gear))end
if rig.sourcePanel then rig.sourcePanel:tick(dt,v,headlamps(),lock)end
if rig.cabin then rig.cabin.cars=flow.cars rig.cabin:tick(dt,v,(garage and(G.workshopCabin==true or G.inspectPanels and G.inspectPanels.cabin==true))or(cameraMode==3 and not garage),headlamps(),lock)end
for i,emitter in ipairs(rig.smoke)do
emitter.Rate=(G.effects and not rig.gone[i*2]and G.quality>1)and v.slide*23 or 0
rig.traces[i].Enabled=not rig.gone[i*2]and(v.slide>.41 or v.abs)
end
if G.debugModel and(G.frameId~=v.frame or G.serial~=v.serial or not G.wireView)then
G.debugModel:Destroy()G.debugModel=nil
end
if G.wireView then
if not G.debugModel then
local m=G.root(workspace,"Structure")
G.debugModel=m G.frameId=v.frame G.serial=v.serial
local cage=v.frame or D.cage(spec)
for _,beam in ipairs(cage.links)do
G.line(m,beam.a.p,beam.b.p,.067,beam.broken and 0xFA3932 or 0x48CFE3,Enum.Material.Neon)
end
for _,node in ipairs(cage.nodes)do G.part(m,C(node.p),V(.23,.23,.23),node.damage>.3 and 0xFA3528 or 0xFFC458,Enum.Material.Neon,Enum.PartType.Ball)end
end
G.debugModel:PivotTo(cf*C(0,6,0))
end
view(dt,v.tumble and cameraMode~=4 and roadFrame or cf,body)
if G.shine and rig.skin then G.shine.tick(dt,body or cf,rig.skin.meta and rig.skin.meta.dims,flow.cars,not(garage and G.studio)and cameraMode~=3)end
motion.tick(dt,not garage and cameraMode<=2,v,rig,body or cf)
G.muted=mix.muted
light.rainTick(camera,garage and G.studio or adaptation>.36)
v.scrape=math.max((v.scrape or 0)-dt*1.6,(contact or v.obstacle and math.abs(v.speed)>14)and math.clamp(math.abs(v.speed)/110,0,.8)or 0)
if rig and rig.skin and rig.skin.bay then
G.bayUpdate(rig.skin.bay,v)
if not rig.leaked and not garage and math.abs(v.speed)<2 and(v.front or 0)>.45 then
rig.leaked=true
G.leak(rig.body.PrimaryPart.CFrame,rig.skin.front,(v.front or 0)>.7 and "oil"or "coolant")
end
end
local mixed,why=pcall(mix.tick,mix,spec,v,dt,cameraMode==3,garage)
if not mixed and not G.mixWarned then G.mixWarned=true warn("[NYD] audio tick failed:",why)end
if rig and rig.flames then
if mix.pops~=rig.seenPops then
rig.seenPops=mix.pops
if G.effects~=false then
for _,f in ipairs(rig.flames)do f.fire:Emit(9)f.glow.Brightness=8 end
rig.flameUntil=now+.08
end
elseif rig.flameUntil and now>rig.flameUntil then
for _,f in ipairs(rig.flames)do f.glow.Brightness=0 end
rig.flameUntil=nil
end
end
if garage then ui:audioStatus(mix)end
if not hadAudio and mix:ready()then
hadAudio=true
print("[NYD] Engine audio loaded")
end
end
pcall(function()
local function sync()
if not garage or G.changed then return end
local q=G.quality
readSettings()
flow.quality=G.quality
if ready and q~=G.quality then spawn()end
if ready then refresh()prefs()end
end
player:GetAttributeChangedSignal("NYD_Video"):Connect(sync)
sync()
end)
pcall(function()G.shine=module("Shine").new(G,R)end)
function G.freeze(on) 
stick,rt,lt,drag=0,0,0,nil table.clear(down)
motion.orbitCancel()
if street.on then
if on then street.clearInput()end
street.menu=on
if controlsRef then if on then controlsRef:Disable()else controlsRef:Enable()end end
local _,_,h=character()
if not on and not street.scripted then camera.CameraType=Enum.CameraType.Custom if h then camera.CameraSubject=h end end
elseif on then if rig then rig:camera(false)end 
else flow.protect=flow.time+1.6 setMode()end
end
task.spawn(function()
local remote=root:WaitForChild("AuctionNet",40)
if remote then
local ok,k=pcall(function()return module("Auction").client({G=G,street=street,player=player,input=input,net=remote,freeze=G.freeze})end)
if ok then G.auction=k else warn("[NYD] auction UI: "..tostring(k))end
end
end)
G.photo=module("Photo").new({G=G,R=R,ui=ui,player=player,input=input,street=street,light=light,vehicles=vehicles,character=character,cash=cashLabel,exit=exitButton,prefs=prefs,
now=function()return now end,state=function()return v,garage,visiting,trial end,frame=function()return rig and rig.bodyCF end,
inset=function(o)local g=o:FindFirstAncestorOfClass("ScreenGui")if not g or g.IgnoreGuiInset then return 0 end local y=0 pcall(function()y=game:GetService("GuiService"):GetGuiInset().Y end)return type(y)=="number"and y or 0 end,
marks=function()local f=workspace:FindFirstChild("NYDWay",true)local out={}for _,p in ipairs(f and f:GetChildren()or{})do if p:IsA("BasePart")then out[#out+1]=p end end return out end,
freeze=G.freeze})
function G.photoFrame(dt) 
now=now+dt
local here=v
if street.on then local _,hrp=character()if hrp then here=setmetatable({x=hrp.Position.X,z=hrp.Position.Z,speed=0},{__index=v})end end
if G.story and G.story.at then here=setmetatable({x=G.story.at.X,z=G.story.at.Z,speed=0},{__index=v})
elseif G.rise and G.rise.at then here=setmetatable({x=G.rise.at.X,z=G.rise.at.Z,speed=0},{__index=v})end
crowds(here,dt,true)
if here.x>R.origin+2750 or G.airport.active then G.safe("airport",G.airport.tick,here,dt)end
flow.footMode=true flow.realCar=G.story and G.story.car or v
flow:update(here,dt,false,D,index,palette[paint])
flow.footMode=false flow.realCar=nil
if G.pump then G.pump()end
if G.posts then G.safe("posts",G.posts,dt)end
if os.clock()>=(G.shopTick or 0)then G.shopTick=os.clock()+.18 show(here.x,here.z,false)end
G.photo.tick(dt)
if G.shine and rig and rig.skin then G.shine.tick(dt,rig.bodyCF,rig.skin.meta and rig.skin.meta.dims,flow.cars,not G.limbo)end
motion.tick(dt,false,v,rig,nil)
light.rainTick(camera,street.on and(player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach"))
mix.away=G.limbo and 0 or nil
pcall(mix.tick,mix,spec,v,dt,false,true)
mix.away=nil
end
do local ok,res=pcall(function()return module("Copter").client({G=G,R=R,player=player,input=input,street=street,mix=mix,ui=ui,root=root,freeze=G.freeze,now=function()return now end})end)if ok then G.copter=res else warn("[NYD] helicopters: "..tostring(res))end end
do local ok,res=pcall(function()return module("Convoy").client({G=G,R=R,D=D,flow=flow,street=street,player=player,store=root,parent=scene,ui=ui,now=function()return now end})end)if ok then G.convoy=res else warn("[NYD] cash truck: "..tostring(res))end end
do local ok,res=pcall(function()return module("Rise").client({G=G,R=R,player=player,street=street,mix=mix,Motors=Motors,freeze=G.freeze})end)if ok then G.rise=res else warn("[NYD] rise: "..tostring(res))end end
do local ok,res=pcall(function()local kanzo for _,m in ipairs(Motors)do if m.id=="kanzo"then kanzo={asset=m.asset,paint=palette[m.color]}end end
return module("Story").client({G=G,R=R,player=player,street=street,flow=flow,light=light,mix=mix,kanzo=kanzo,freeze=G.freeze,done=function()local n=root:FindFirstChild("CareerNet")if n then n:FireServer("arrival")end end})end)
if ok then G.story=res else warn("[NYD] story: "..tostring(res))end end
do local ok,res=pcall(function()local wall return module("Liberty").client({G=G,R=R,player=player,street=street,parent=scene,mix=mix,store=root,car=function()return v end,cars=function()return flow.cars end,say=function(text)ui:message(text,3.4,now)end,
gateWall=function()wall=wall or workspace:FindFirstChild("LibertyGate")return wall end})end)if ok then G.liberty=res else warn("[NYD] airport gates: "..tostring(res))end end
do local ok,res=pcall(function()return module("Market").client({G=G,R=R,player=player,street=street,Motors=Motors,Estate=module("Estate"),Works=module("Works"),palette=palette,freeze=G.freeze,car=function()return v end,
garage=function()return G.estate and G.estate.garage()or{}end,look=function(id)return G.estate and(G.estate.look(id))or 1 end,mods=function(id)return G.works and G.works.mine(id)or nil end,chime=function()mix:chime()end})end)if ok then G.market=res else warn("[NYD] market: "..tostring(res))end end
do local ok,res=pcall(function()return module("Aurora").client({G=G,player=player,mix=mix})end)if ok then G.aurora=res else warn("[NYD] aurora: "..tostring(res))end end
do local ok,res=pcall(function()return module("Perks").client({G=G,player=player,street=street,Motors=Motors,palette=palette,freeze=G.freeze,message=function(t)ui:message(t,4,os.clock())end,chime=function()mix:chime()end})end)if ok then G.perks=res else warn("[NYD] perks: "..tostring(res))end end
do local ok,res=pcall(function()return module("Gang").client({G=G,R=R,player=player,street=street,chime=function()mix:chime()end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,os.clock())end end})end)if ok then G.gangs=res else warn("[NYD] gangs: "..tostring(res))end end
do local ok,res=pcall(function()return module("Armour").client({G=G,street=street,camera=camera,player=player,foot=footRemote,car=function()return v,rig,spec end,garage=function()return garage end})end)if ok then G.cannon=res else warn("[NYD] cannon: "..tostring(res))end end
do local ok,res=pcall(function()return module("Yard").client({G=G,R=R,Estate=module("Estate")})end)if ok and res.frame then G.yard=res elseif not ok then warn("[NYD] yard: "..tostring(res))end end
do local ok,res=pcall(function()return module("Showroom").client({G=G,R=R,Yard=module("Yard"),Atlas=module("Atlas"),Estate=module("Estate"),Motors=Motors,player=player,street=street,run=run,mix=mix,freeze=G.freeze,car=function()return Vector3.new(v.x,v.y or 0,v.z)end,net=function()return G.estateNet end})end)
if ok then G.showroom=res if G.copter then res.add(G.copter.hall)end else warn("[NYD] showrooms: "..tostring(res))end end
do local ok,res=pcall(function()return module("Heist").client({G=G,R=R,Atlas=module("Atlas"),player=player,street=street,input=input,store=root,parent=scene,mix=mix})end)if ok then G.heist=res else warn("[NYD] heist: "..tostring(res))end end
G.moments=module("Moments").new({G=G,R=R,player=player,ui=ui,light=light,mix=mix,bank="rbxassetid://126947639420129",now=function()return now end,
calm=function()return(player:GetAttribute("Wanted")or 0)==0 and not trial.active and not(G.life and G.life.race)end})
do local ok,err=pcall(function()module("Prompts").client({G=G,R=R,player=player,input=input,street=street,car=function()return v end})end)if not ok then warn("[NYD] prompts: "..tostring(err))end end
function G.homeCar()
index=G.homeIndex or 1
if Motors[index].hidden or not Motors[index].owned or not G.sourceReady(Motors[index])then index=1 end
paint=Motors[index].color or 1
if G.estate then paint,G.rims=G.estate.look(Motors[index].id)end
end
function G.leaveStolen()
if G.life and G.life.hot then G.lifeNet:FireServer("ditch")end
if Motors[index].hidden then G.homeCar()end
end
G.placeExit()
task.spawn(function()
local remote=root:WaitForChild("LifeNet",40)
if not remote then warn("[NYD] city life: no connection")return end
G.lifeNet=remote
module("Life").client({rivals=module("Rivals"),lane=module("Chase").lane,G=G,R=R,ui=ui,player=player,input=input,street=street,Motors=Motors,flow=flow,mix=mix,net=remote,character=character,
state=function()return v,spec,index,garage,visiting,trial end,
taxiDoor=function(side)if rig and rig.skin and rig.skin.swingDoor then rig.skin:swingDoor(side)end end,
begin=function(start,gates)
place(start)
trial={active=true,race=true,next=1,elapsed=0,gates=gates,start=start,target=1e9,started=false}
mark()
end,
repaint=function()
if spec.fixedLivery then return end
local at={x=v.x,y=v.y,z=v.z,yaw=v.yaw}
paint=(tonumber(paint)or 1)%12+1 spawn()place(at)flow.protect=flow.time+1 G.saveLook()
end,
over=function()trial={active=false,gates={},next=1,elapsed=0}mark()end,
home=function()
local at={x=v.x,y=v.y,z=v.z,yaw=v.yaw}
G.homeCar()spawn()place(at)flow.protect=flow.time+2
end})
end)
task.spawn(function()
local remote=root:WaitForChild("CareerNet",40)
if not remote then warn("[NYD] career: no connection")return end
local ok,err=pcall(function()
module("Phone").client({G=G,Rise=module("Rise"),R=R,ui=ui,player=player,input=input,street=street,Motors=Motors,Peds=Peds,flow=flow,mix=mix,net=remote,character=character,palette=palette,
now=function()return now end,state=function()return garage,visiting end})
end)
if not ok then warn("[NYD] phone: "..tostring(err))end
end)
garage=false
ui:showMenu(false)
do local d=R.flats[1].door.Position place({x=d.X,y=0,z=d.Z-24,yaw=math.pi/2})end
spawn()
ready=true
G.stow()
render(1/12)
run:BindToRenderStep("NYDRide",Enum.RenderPriority.Camera.Value-1,function(dt)if G.ride and street.ride then G.rideDone=true G.safe("ride",G.ride.tick,math.min(dt,.1))end end)
run:BindToRenderStep("NewYorkDrive",Enum.RenderPriority.Camera.Value+2,function(dt)render(dt)if G.boom then G.boom.tick(math.min(dt,.1))end end)
function G.saveLook()if G.stolen then return end if G.estateNet and spec and not spec.hidden then G.estateNet:FireServer("look",spec.id,paint,G.rims or 1)end end
player:GetAttributeChangedSignal("NoCar"):Connect(function()if player:GetAttribute("NoCar")and not garage then G.stow()end end)
task.spawn(function()
local remote=root:WaitForChild("EstateNet",40)
local ok,err=pcall(function()
if not remote then error("no connection")end
module("Estate").client({G=G,R=R,ui=ui,player=player,input=input,street=street,Motors=Motors,flow=flow,net=remote,palette=palette,character=character,
car=function()return v end,now=function()return now end,
studio=function(i)
if not G.sourceReady(Motors[i])then
if G.estate then G.estate.veil(true,"ЗАГРУЖАЕМ МОДЕЛЬ")end
local t=os.clock()
repeat task.wait(.2)until G.sourceReady(Motors[i])or os.clock()-t>20 or not player:GetAttribute("Studio")
if not G.sourceReady(Motors[i])or not player:GetAttribute("Studio")then
G.estate.veil(false)if player:GetAttribute("Studio")then G.estateNet:FireServer("back")end
ui:message("МОДЕЛЬ НЕ ЗАГРУЗИЛАСЬ",3,now)return
end
end
G.stolen=nil index=i paint,G.rims=G.estate.look(Motors[i].id)toGarage()refresh()
end,
options=function()
local function flip(name,on,off,get,act)return{text=function()return name.."   "..(get()and on or off)end,act=act}end
local list={
{text=function()return "ГРАФИКА   "..({"LOW","MEDIUM","HIGH","ULTRA"})[G.quality]..(G.automatic and "  (АВТО)"or "")end,act=function()G.automatic=false G.quality=G.quality%4+1 flow.quality=G.quality save()spawn()if G.limbo then G.stow()end prefs()end},
flip("АВТОГРАФИКА","ВКЛ","ВЫКЛ",function()return G.automatic end,function()G.automatic=not G.automatic save()end),
flip("ЭФФЕКТЫ","ВКЛ","ВЫКЛ",function()return G.effects end,function()G.effects=not G.effects save()prefs()end),
{text=function()return "ДВИЖЕНИЕ КАМЕРЫ   "..motion.names[G.motion]end,act=function()G.motion=(G.motion+1)%3 G.shake=G.motion>0 save()end},
flip("ЗВУК","ВКЛ","ВЫКЛ",function()return not mix.muted end,function()mix.muted=not mix.muted end),
flip("ТРАФИК","ВКЛ","ВЫКЛ",function()return flow.enabled end,function()flow.enabled=not flow.enabled end),
{text=function()return({"КАМЕРА   СПОРТ","КАМЕРА   СТАНДАРТ","КАМЕРА   ОБЗОР"})[G.distance]end,act=function()G.distance=G.distance%3+1 save()end},
{text=function()return "РУЛЬ   "..({"64%","85%","100%"})[flow.sense or 2]end,act=function()flow.sense=(flow.sense or 2)%3+1 end},
{text=function()return "ПРОРИСОВКА   "..G.range.." / 5"end,act=function()G.range=G.range%5+1 save()end},
{text=function()return "ДЕТАЛИЗАЦИЯ   "..G.density.." / 5"end,act=function()G.density=G.density%5+1 save()end},
flip("КУЗОВ","МЯГКИЙ","ЖЁСТКИЙ",function()return G.softBody~=false end,function()G.softBody=G.softBody==false save()spawn()if G.limbo then G.stow()end end),
{text=function()return "FPS НА ЭКРАНЕ"end,act=function()ui:meter()end},
}
for _,o in ipairs(arms.options())do list[#list+1]=o end
return list
end})
G.estateNet=remote
G.works=module("Works").client({G=G,ui=ui,player=player,net=remote,Motors=Motors,now=function()return now end,muted=function()return mix.muted end,chime=function()mix:chime()end,
shot=function(k)mix:pop(2,mix.kind and mix:kind(spec)or "hard",k==3 and 1 or .6,k==3)end,
respawn=function(capture)
G.workshopCapture=capture and{}or nil
G.workshopCaptureThread=capture and coroutine.running()or nil
local ok,err=pcall(spawn)G.workshopCapture=nil G.workshopCaptureThread=nil
if not ok then error(err)end
rig.stand=nil
end,
preview=function(t,previous)
if not garage or not G.works.open then return false end
local ok,reused=pcall(function()
if not G.testWorks.previewRig(G,rig,spec,previous,t)then return false end
rig:camera(G.workshopCabin==true)rig.stand=nil return true
end)
return ok and reused==true
end,
engineView=function(open,instant)
G.workshopEngine=false G.workshopEngineDetailed=false
if not rig or not rig.skin.inspectEngine then return end
if open and garage then
G.workshopEngine=rig.skin:inspectEngine(true,0,instant)==true
G.workshopEngineDetailed=G.workshopEngine and rig.skin.engineHigh==true
elseif instant or not garage then rig.skin:inspectEngine(false,0,true)end
end,
paint=function()return G.color(palette[paint]or 0xDDDDDD)end,
assetReady=function(m)return rig and rig.kit and rig.kit.name==m.asset.."_v3"end,
look=function(o,high)if o then orbit=o elevation=high and 8.5 or 4.6 orbitHold=now+9 else orbitHold=now end end})
player:GetAttributeChangedSignal("OnFoot"):Connect(function()if player:GetAttribute("OnFoot")then G.works.set(0)end end)
remote:FireServer("ready")
end)
task.spawn(function()
local rn=root:WaitForChild("RadioNet",40)
if rn then module("Radio").client({G=G,ui=ui,player=player,net=rn,now=function()return now end,state=function()return garage,visiting end})end
end)
if not ok then warn("[NYD] homes: "..tostring(err))end
local t0=os.clock()
repeat task.wait(.1)until street.on or os.clock()-t0>(ok and 22 or 1)
if not street.on and G.limbo then toGarage()end 
ui:progress(1)
if street.on and not(G.career and G.career.guiding())then
for _,tip in ipairs({{1,"ДОБРО ПОЖАЛОВАТЬ ДОМОЙ"},{5,"ЛИФТ ВНИЗ   •   ТАМ ВАШ ПАРКИНГ С МАШИНАМИ"},{40,"КАРТА ГОРОДА — НАЖМИТЕ НА КРУГЛЫЙ РАДАР"}})do
task.wait(tip[1])
if street.on then ui:message(tip[2],4.5,now)end
end
end
end)
task.spawn(function()
local frames={}
local conn=run.RenderStepped:Connect(function(dt)frames[#frames+1]=dt end)
while true do
task.wait(60)
local n=#frames
if n>30 then
local sum=0 for _,d in ipairs(frames)do sum+=d end
table.sort(frames)
local slow=frames[math.max(1,math.floor(n*.95))]
local mem=0 pcall(function()mem=game:GetService("Stats"):GetTotalMemoryUsageMb()end)
local cam=CAM()
pcall(function()
channel:FireServer("perf",{fps=math.floor(n/sum+.5),low=math.floor(1/math.max(slow,1e-3)+.5),mem=math.floor(mem),
q=G.quality,touch=input.TouchEnabled,h=cam and math.floor(cam.ViewportSize.Y)or 0,car=spec and spec.asset or "",
foot=player:GetAttribute("OnFoot")==true})
end)
end
frames={}
end
end)
task.spawn(function()
local ok,NY=pcall(module,"Midtown")
local lots=ok and NY and NY.patrolLots or{}
local folder=G.group(workspace,"NYDBeacons")
local lamps={}
for _,lot in ipairs(lots)do
local x,z,angle,w,d,h=table.unpack(lot)
if h and d and h>=150 then
local b=Instance.new("Part")b.Name="Beacon"b.Shape=Enum.PartType.Ball b.Size=Vector3.new(1.6,1.6,1.6)
b.Material=Enum.Material.Neon b.Color=Color3.fromRGB(255,36,28)b.Anchored=true b.CanCollide=false b.CanQuery=false b.CanTouch=false b.CastShadow=false
b.CFrame=CFrame.new(R.origin+x,0,z)*CFrame.Angles(0,angle*math.pi/2,0)*CFrame.new(0,h+1.6,d/2)
b.Transparency=1 b.Parent=folder
lamps[#lamps+1]={p=b,phase=((x*7+z*3)%100)/100}
end
end
while folder.Parent do
local on=G.lightsOn
local t=os.clock()
for _,l in ipairs(lamps)do
local lit=on and((t*.6+l.phase)%1)<.4
l.p.Transparency=lit and 0 or 1
end
task.wait(.15)
end
end)
print("[NYD] Ready",#R.edges,"road segments",#Motors,"cars")


do
local function report(...)print("[PLAY]",...)end
local function guard(name,f)if PART and not PART[name]then return end phase=name local ok,e=xpcall(f,function(e)return debug.traceback(tostring(e),2)end)if not ok then note("FAIL "..name.." "..e)report(name,"FAILED",tostring(e):sub(1,300))end end
local worst,total,count=0,0,0
local function frames(n,dt,wait_)
for k=1,n do
local t=os.clock()render(dt or 1/30)local d=os.clock()-t
total+=d count+=1 if d>worst then worst=d end
if k%(wait_ or 15)==0 then task.wait()end
end
end
local function wait_(s)for _=1,math.ceil(s*10)do frames(2)task.wait(.1)end end
local function near(p)local c=player.Character c:PivotTo(CFrame.new(p+Vector3.new(0,3,0)))end
local function press(action,text,far) 
local best_,d_=nil,1e9 local r=player.Character.HumanoidRootPart.Position
for q,f in pairs(prompts)do if q.Parent and q:IsDescendantOf(workspace)and q.ActionText:find(action,1,true)and(not text or q.ObjectText:find(text,1,true))then
local p=q.Parent local at=p:IsA("Attachment")and p.WorldPosition or p.Position local d=(at-r).Magnitude if d<d_ then best_,d_={q,f,at},d end end end
if not best_ or d_>(far or 1e9)then return nil,d_ end
return function()near(best_[3])task.wait(.05)task.spawn(best_[2],me)end,d_,best_[1]
end
if G.story then G.story.auto=G.story.playing or G.story.shown G.story.shown=true end 
local function status(name)local ch=player.Character local p=ch and ch.HumanoidRootPart.Position
report(name,"| foot",street.on,"limbo",G.limbo,"garage",garage,"room",player:GetAttribute("InApartment"),"park",player:GetAttribute("InParking"),"nocar",player:GetAttribute("NoCar"),"at",p and string.format("%d %d %d",p.X-R.origin,p.Y,p.Z),"car",index,string.format("%d %d",v.x-R.origin,v.z))end
local function shown_()local n,l=0,{}if G.estate then for k,s in pairs(G.estate.shown)do n+=1 l[#l+1]=k..":"..Motors[s.i].id end end table.sort(l)return n,table.concat(l," ")end
local function shooter()
local HS=REAL:GetService("HttpService")_G.NYDINSET=58 local pics={}
local function hx(c)return string.format("%02x%02x%02x",math.floor(c.R*255+.5),math.floor(c.G*255+.5),math.floor(c.B*255+.5))end
local function grad(g)if not g then return nil end local k={}for _,p in ipairs(g.Transparency.Keypoints)do k[#k+1]={math.floor(p.Time*1000)/1000,p.Value}end local q,any={},false for _,p in ipairs(g.Color.Keypoints)do q[#q+1]={math.floor(p.Time*1000)/1000,hx(p.Value)}any=any or hx(p.Value)~="ffffff"end return{g.Rotation,k,any and q or nil}end
local function node(c,dy)local n={}local p,s=c.Position,c.Size local cr,st,sc=c:FindFirstChildOfClass("UICorner"),c:FindFirstChildOfClass("UIStroke"),c:FindFirstChildOfClass("UIScale")
n.p={p.X.Scale,p.X.Offset,p.Y.Scale,p.Y.Offset-(dy or 0)}n.s={s.X.Scale,s.X.Offset,s.Y.Scale,s.Y.Offset}n.a={c.AnchorPoint.X,c.AnchorPoint.Y}n.r=c.Rotation n.b=hx(c.BackgroundColor3)n.t=c.BackgroundTransparency n.z=c.ZIndex n.k=sc and sc.Scale or 1
if cr then n.c={cr.CornerRadius.Scale,cr.CornerRadius.Offset}end if st then if not(st.ApplyStrokeMode==Enum.ApplyStrokeMode.Contextual and(c:IsA("TextLabel")or c:IsA("TextButton")))then n.e={hx(st.Color),st.Thickness,st.Transparency,grad(st:FindFirstChildOfClass("UIGradient"))}end end n.g=grad(c:FindFirstChildOfClass("UIGradient"))if c.ClipsDescendants then n.q=1 end
if c:IsA("ImageLabel")and c.ImageTransparency<.98 then local ro,rs_=c.ImageRectOffset,c.ImageRectSize n.m={(c.Image:gsub("%D","")),ro.X,ro.Y,rs_.X,rs_.Y,hx(c.ImageColor3),c.ImageTransparency}end
if c:IsA("ViewportFrame")then n.v=1 n.t=1 local z,y=0,0 for _,q in ipairs(c:GetChildren())do if q:IsA("BasePart")then z=math.max(z,q.Size.Magnitude)end end end
if(c:IsA("TextLabel")or c:IsA("TextButton"))and c.Text~=""then n.x={c.Text,c.TextScaled and 0 or c.TextSize,hx(c.TextColor3),c.TextTransparency,c.TextXAlignment.Name,c.TextYAlignment.Name}end
local ch_={}for _,q in ipairs(c:GetChildren())do if q:IsA("GuiObject")and q.Visible then ch_[#ch_+1]=node(q,c:IsA("ScrollingFrame")and c.CanvasPosition.Y or 0)end end if#ch_>0 then n.h=ch_ end return n end
local function shot(name,only_)for _,g in ipairs(pg:GetChildren())do if g:IsA("ScreenGui")and g.Enabled and(not only_ or g.Name=="NYDPhone")then local l={}for _,q in ipairs(g:GetChildren())do if q:IsA("GuiObject")and q.Visible then l[#l+1]=node(q)end end if#l>0 then local js=HS:JSONEncode({o=g.DisplayOrder,l=l,i=g.IgnoreGuiInset and 0 or 58})pics[#pics+1]="LOG GUI|"..name.."|"..g.Name.."|"..js end end end report("picture",name)task.wait(.1)end
return shot,pics end
if PART and PART.dump then guard("dump",function()
local t0=os.clock()while not workspace:FindFirstChild("NYDHall_house")and os.clock()-t0<40 do wait_(.5)end wait_(1)
local o={}local E_=module("Estate")
local function n(x)return(string.format("%.3f",x):gsub("%.?0+$",""))end
local function cf(c)local t={c:GetComponents()}for i=1,12 do t[i]=n(t[i])end return table.concat(t," ")end
while not G.estate do wait_(.2)end G.estate.keep=true wait_(11)G.estate.sight()wait_(.5)local list_={}for _,f in ipairs(R.flats)do for _,k in ipairs({"NYDApartment_","NYDParking_","NYDPortal_"})do list_[#list_+1]=k..f.id end end
for _,d in ipairs(R.dealers)do list_[#list_+1]="NYDHall_"..d.id end
for _,nm in ipairs(list_)do local m=workspace:FindFirstChild(nm)if m then
o[#o+1]="M "..nm
for _,p in ipairs(m:GetDescendants())do
if p:IsA("BasePart")then
local kind=p:IsA("MeshPart")and "m:"..p.Parent.Name..":"..p.Name or p:IsA("WedgePart")and "w"or p:IsA("Part")and(p.Shape==Enum.PartType.Cylinder and "c"or p.Shape==Enum.PartType.Ball and "b")or "p"
if p.Name=="PoolFloor"then o[#o+1]=table.concat({"P","p",cf(CFrame.new(p.Position.X,(p.Position.Y+p:GetAttribute("Surface"))/2,p.Position.Z)),n(p.Size.X),n(p:GetAttribute("Surface")-p.Position.Y),n(p.Size.Z),"3fb4c6","Water","0.6","0.3","-"}," ")end
o[#o+1]=table.concat({"P",(kind:gsub(" ","_")),cf(p.CFrame),n(p.Size.X),n(p.Size.Y),n(p.Size.Z),p.Color:ToHex(),p.Material.Name,n(p.Transparency),n(p.Reflectance),p:GetAttribute("Car")and Motors[p:GetAttribute("Car")].id or "-"}," ")
elseif p:IsA("Light")then local q=p.Parent local at=q:IsA("Attachment")and q.WorldPosition or q.Position
o[#o+1]=table.concat({"L",n(at.X),n(at.Y),n(at.Z),p.Color:ToHex(),n(p.Range),n(p.Brightness)}," ")end
end end end
for _,f in ipairs(R.flats)do
o[#o+1]="F "..f.id.." "..cf(f.base).." "..cf(E_.room(f)).." "..cf(f.door)
for k=1,16 do o[#o+1]="B "..f.id.." "..cf(E_.room(f)*E_.bay(k)*CFrame.new(0,E_.PARK[E_.tier[f.id]].rise+.02,0))end
if f.house then for k,q in ipairs(E_.Villa.spots)do o[#o+1]="S "..f.id.." "..cf(f.base*CFrame.new(q.x,q.y+.1,q.z)*CFrame.Angles(0,q.a,0))end end
for k,q in ipairs(E_.CAR_SPOTS[f.id]or{})do o[#o+1]="S "..f.id.." "..cf(f.base*CFrame.new(q.x,.64,q.z)*CFrame.Angles(0,.6+k,0))end
end
for _,d in ipairs(R.dealers)do o[#o+1]="D "..d.id.." "..cf(E_.frame(R,d))end
_G.DUMP=table.concat(o,"\n")report("dump",#_G.DUMP,"chars",#o,"lines")
end)end
local function soulKit()
local t0=os.clock()while not(G.career and G.career.state and G.life and G.estate and H.career)and os.clock()-t0<40 do wait_(.5)end
local K,S=G.career,H.career local Q={K=K,S=S,Car=S.data}
function Q.book()return S.book(me)end
function Q.cash()return H.profile[me].cash end
function Q.foot(p)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)player:SetAttribute("NoCar",false)player:SetAttribute("OnFoot",true)G.limbo=false wait_(.2)player.Character.HumanoidRootPart.Anchored=false near(p)player.Character.HumanoidRootPart.Anchored=true end
function Q.car(p)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)player:SetAttribute("NoCar",false)player:SetAttribute("OnFoot",false)G.limbo=false wait_(.2)place({x=p.X,y=0,z=p.Z,yaw=0})v.speed=0 flow.protect=flow.time+30 end
function Q.till(f,s)local t=os.clock()while not f()and os.clock()-t<(s or 6)do wait_(.25)end return f()end
function Q.race(id,place_,len)player:SetAttribute("Wanted",0)G.lifeNet:FireServer("race",id)local t=os.clock()while os.clock()-t<len/330+1.5 do v.speed=0 wait_(.5)end G.lifeNet:FireServer("finish",id,place_,60)wait_(.5)trial={active=false,gates={},next=1,elapsed=0}wait_(.5)end
function Q.log()local n=#Q.book().log return Q.book().log[n]end
return Q
end
if not PART or not(PART.home or PART.halls or PART.dump or PART.music or PART.villa or PART.water or PART.doors or PART.walk or PART.save or PART.careerA or PART.careerB or PART.careerC or PART.careerui or PART.works or PART.worksui or PART.works63)then 
wait_(1)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)player:SetAttribute("NoCar",false)player:SetAttribute("OnFoot",false)G.limbo=false wait_(.3)launch(false)frames(3)
end
index=1 Motors[1].owned=true spawn()
guard("start",function()launch(false)frames(30)report("in the city at",math.floor(v.x-R.origin),math.floor(v.z))end)
report(string.format("start: avg %.1f ms worst %.0f ms",total/math.max(count,1)*1000,worst*1000))worst,total,count=0,0,0
guard("cameras",function()for i=1,6 do command("view")frames(8)end command("inspect")frames(8)command("inspect")frames(4)cameraMode=1 setMode()end)
for third=0,2 do guard("roads"..third,function()
flow.enabled=false
local bad,km,done,n={},0,0,0
local t1=DateTime.now().UnixTimestampMillis
local function wall()return(DateTime.now().UnixTimestampMillis-t1)/1000 end
local list={}for _,e in ipairs(R.edges)do if(e.k==4 or e.k==3)and e.len>60 then list[#list+1]=e end end
for n,e in ipairs(list)do
if n%3==third then
done+=1
for _,lane in ipairs(e.k==3 and{-19,8}or e.curb>30 and{8,-22}or{4.6,-13})do
local dir=lane>0 and 1 or -1
local s=dir>0 and 24 or e.len-24
local function put()return e.a.x+e.dx*s-e.dz*lane,e.a.z+e.dz*s+e.dx*lane end
local x,z=put()
print('at',n,lane,math.floor(x-R.origin),math.floor(z),e.k,math.floor(e.len))task.wait()
v=D.start({x=x,y=e.a.y+s*(e.grade or 0),z=z,yaw=math.atan2(e.dx*dir,-e.dz*dir)})show(x,z,true)setMode()accum=0 v.speed=70
local serial=v.serial
while s>20 and s<e.len-20 do
s+=dir*9
local px,pz=put()
v.x,v.z=px,pz v.yaw=math.atan2(e.dx*dir,-e.dz*dir)v.speed=70 v.slide=0 v.lat=0
frames(1,1/30,10)km+=9
if v.serial~=serial or math.abs(v.y-(e.a.y+s*(e.grade or 0)))>1.6 or v.x~=v.x then
bad[#bad+1]=string.format("%s k%d lane %.0f at %d,%d hit=%s y=%.1f",tostring(e.name or e.title or "?"),e.k,lane,px-R.origin,pz,v.hit and tostring(v.hit.kind)or "-",v.y)
serial=v.serial s+=dir*40 v.front=0 v.cool=0
end
end
end
end
if wall()>150 then report("roads: time limit")break end
end
print('streets finished')task.wait(.3)
if third==0 then 
local hits=0 for _,z in ipairs({700,1300,1900,2100})do v=D.start({x=R.origin-640+13,y=0,z=z,yaw=math.pi/2})print('control',z)task.wait()show(v.x,v.z,true)setMode()accum=0 v.speed=60 for q=1,60 do v.speed=math.max(v.speed,40)frames(1,1/30,10)if v.serial>0 then hits+=1 break end end end report('control: drives into walls noticed',hits,'of 4')end
report(string.format("roads %d: %d streets of %d, drove %.0f studs in %.0f s, obstacles in lanes: %d",third,done,math.floor(#list/3),km,wall(),#bad))
for i=1,math.min(#bad,25)do report("  ",bad[i])end
flow.enabled=true
end)end
report(string.format("frame time avg %.1f ms worst %.0f ms over %d frames",total/math.max(count,1)*1000,worst*1000,count))worst,total,count=0,0,0
local AR=G.arms
AR.view=function()return VIEW end
local function onFoot(at)
index=1 spawn()place({x=R.origin-640+13,y=0,z=1500,yaw=math.pi})player:SetAttribute("Wanted",0)player:SetAttribute("InApartment",false)player:SetAttribute("NoCar",false)
local ch=player.Character ch.HumanoidRootPart.Anchored=false ch:PivotTo(CFrame.new(at))player:SetAttribute("OnFoot",true)street.menu=false frames(6)return ch
end
local function hold_(k)local ch=player.Character H.profile[me].owned[k]=true
for _,t in ipairs(ch:GetChildren())do if t:IsA("Tool")then t.Parent=bp end end
local tool for _,t in ipairs(bp:GetChildren())do if t:GetAttribute("Kind")==k then tool=t end end
if not tool then H.giveWeapon(me,k)for _,t in ipairs(bp:GetChildren())do if t:GetAttribute("Kind")==k then tool=t end end end
if tool then tool.Parent=ch end frames(2)AR.state.raise=0 return tool end
local function look(at)local e=player.Character.HumanoidRootPart.Position+Vector3.new(0,1.95,0)for _=1,14 do local c=camera.CFrame local d=(at-c.Position).Unit street.yaw=math.atan2(-d.X,-d.Z)street.pitch=math.asin(d.Y)AR.state.pr=0 AR.state.yr=0 frames(1)end end
local function dummy(at,police)local m=player.Character:Clone()for _,t in ipairs(m:GetDescendants())do if t:IsA("Tool")or t:IsA("IKControl")then t:Destroy()end end m.Name="TestTarget"m:SetAttribute("Police",police)m.HumanoidRootPart.Anchored=true m:PivotTo(CFrame.new(at))m.Parent=workspace:FindFirstChild("MidtownPatrol")or workspace return m end
local function live_(s)local t=os.clock()while os.clock()-t<s do frames(1,1/60)task.wait()end end
local function finger(x,y,processed)local o={Position=Vector3.new(x,y,0),UserInputType=Enum.UserInputType.Touch,UserInputState=Enum.UserInputState.Begin,KeyCode=Enum.KeyCode.Unknown}Input.TouchStarted:Fire(o,processed==true)return o end
local function slide(o,x,y)o.Position=Vector3.new(x,y,0)o.UserInputState=Enum.UserInputState.Change Input.TouchMoved:Fire(o)end
local function up(o,silent)o.UserInputState=Enum.UserInputState.End if not silent then Input.TouchEnded:Fire(o)Input.InputEnded:Fire(o)end end
local function marcher(ch)
local group=workspace:FindFirstChild("MidtownPatrol")local rp=RaycastParams.new()rp.RespectCanCollide=true rp.FilterDescendantsInstances={group,ch}rp.FilterType=Enum.RaycastFilterType.Exclude
return function(dt)for _,m in ipairs(group:GetChildren())do local h,r=m:FindFirstChildOfClass("Humanoid"),m:FindFirstChild("HumanoidRootPart")if h and r and h.Health>0 then
local at,to=r.Position,h.WalkToPoint local d=Vector3.new(to.X-at.X,0,to.Z-at.Z)local way=math.min(d.Magnitude,h.WalkSpeed*dt)
if way>.02 then local dir=d.Unit local hit=workspace:Blockcast(CFrame.new(at),Vector3.new(1.8,3.4,1.8),dir*(way+.3),rp)if hit then local n=Vector3.new(hit.Normal.X,0,hit.Normal.Z)if n.Magnitude>.1 then n=n.Unit dir=dir-n*dir:Dot(n)if dir.Magnitude>.05 and not workspace:Blockcast(CFrame.new(at),Vector3.new(1.8,3.4,1.8),dir.Unit*(way+.3),rp)then dir=dir.Unit else way=0 end else way=0 end end at+=dir*way end
local f=r:FindFirstChildOfClass("AlignOrientation")local look=f and f.Enabled and f.CFrame.LookVector or d.Magnitude>.2 and d.Unit or r.CFrame.LookVector
m:PivotTo(CFrame.lookAt(at,at+Vector3.new(look.X,0,look.Z)))end end end
end
guard("lots92",function() 
local X=R.origin
for i,g in ipairs(R.greens)do if R.greenUse(i)=="park"then
local cx,cz=(g[1]+g[3])/2,(g[2]+g[4])/2 local out={}
for _,q in ipairs({{"N",0,-1,(g[4]-g[2])/2},{"S",0,1,(g[4]-g[2])/2},{"W",-1,0,(g[3]-g[1])/2},{"E",1,0,(g[3]-g[1])/2}})do
local stop,road for d=q[4]+2,360,4 do local x,z=cx+q[2]*d,cz+q[3]*d
for _,w in ipairs(R.walls)do if w[5]<8 and math.abs(x-w[1])<w[3]/2+7 and math.abs(z-w[2])<w[4]/2+7 then stop=stop or d end end
for _,e in ipairs(R.edges)do local ax,az,bx,bz=e.a.x-X,e.a.z,e.b.x-X,e.b.z local L=math.max(1,(bx-ax)^2+(bz-az)^2)local t=math.clamp(((x-ax)*(bx-ax)+(z-az)*(bz-az))/L,0,1)if math.sqrt((ax+t*(bx-ax)-x)^2+(az+t*(bz-az)-z)^2)<(e.curb or 20)then road=road or d end end
if stop or road then break end end
out[#out+1]=q[1].." "..(stop and "wall "..math.floor(stop)or road and "ROAD "..math.floor(road)or "far")end
report("WAY",i,string.format("%.0f %.0f size %.0f x %.0f",cx,cz,g[3]-g[1],g[4]-g[2]),table.concat(out,", "))end end
end)
local qaEngineRoles={SE11_ffffff_bay=true,SE12_ffffff_rails=true,SE13_ffffff_bankl=true,SE14_ffffff_bankr=true,SE15_ffffff_ducts=true,SE16_ffffff_housing=true,SE17_ffffff_ribs=true,SE18_ffffff_fittings=true}
local qaEngineID=107009182757896 
local function qa65matrix(q)
VIEW=Vector2.new(844,390)
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
assert(shelf,"R65 actual source shelf unavailable")
local deadline=os.clock()+50
local CD=module("CabinData")local required={}
for _,m in ipairs(Motors)do if not m.sourceCabin then
local d=CD[m.id]local b=not(d and d.kit)and CD.street and CD.street[m.asset]
if b then d=CD[b.use]end
if d and d.kit then required[d.kit]=true end
end end
local function missingCabins()
local out={}for k in pairs(required)do if not shelf:FindFirstChild(k)then out[#out+1]=k end end table.sort(out)return out
end
local missing=missingCabins()while#missing>0 and os.clock()<deadline do task.wait(.3)missing=missingCabins()end
report("QA65 actual cabin readiness",q,"missing",#missing,table.concat(missing,","))
local oldQ,oldFlowQ,oldAuto,oldSoft,oldEffects=G.quality,flow.quality,G.automatic,G.softBody,G.effects
local oldEnabled,oldProtect,oldLimbo=flow.enabled,flow.protect,G.limbo
local oldMods=player:GetAttribute("Mods")
local attrs={"OnFoot","NoCar","Studio","InParking","InApartment","InStore","ShopVisit","GuestVisit"}local oldAttrs={}
for _,k in ipairs(attrs)do oldAttrs[k]=player:GetAttribute(k)end
player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)player:SetAttribute("Studio",false)player:SetAttribute("InParking",false)player:SetAttribute("InApartment",false)player:SetAttribute("InStore",false)player:SetAttribute("ShopVisit",0)player:SetAttribute("GuestVisit",false)
player:SetAttribute("Mods","{}")G.limbo=false G.automatic=false G.softBody=true G.quality=q flow.quality=q flow.enabled=false flow.protect=flow.time+100000
trial.active=false trial.bench=false garage=false cameraMode=1
place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})v.speed=0 frames(5)
assert(#Motors==59,"R65 baseline catalog changed; audit every actual index, not a smaller subset")
local issues,passed,bodyN,wheelN,cabinN,glassN,detachedN,shatteredN,oldDebrisN={},0,0,0,0,0,0,0,0
local measured={r63_sirocco={eye=V(-1.33,3.55,-.35),panes=6,gauge=0,aim=-.96},r63_velaro={eye=V(-1.22,3.65,-.35),panes=2,gauge=1,aim=-.96},r64_vxr={eye=V(-1.38,3.30,-.20),panes=3,gauge=0,aim=-2.5}}
local singleGlass={r63_sirocco={QTKG01_0d2058=true},r63_velaro={SG04_808080=true,SG05_808080=true},r64_vxr={SG01_000000=true,ORG01_000000=true,OLG01_000000=true}}
local maxBuild,maxRepair=0,0
local function finite(n)return type(n)=="number"and n==n and math.abs(n)<1e8 end
local function cfclose(a,b)
local d=a:ToObjectSpace(b)local _,ang=d.Rotation:ToAxisAngle()
return d.Position.Magnitude<=.025 and math.abs(ang)<=.015
end
local function visible(p)return p and p:IsDescendantOf(workspace)and p.Transparency<.999 and p.LocalTransparencyModifier<.999 end
local function maps(p)
local a=p:FindFirstChildOfClass("SurfaceAppearance")
if not a then return nil end
local s=Motors.sourceMaps(a)
return{instance=a,mode=a.AlphaMode,tint=a.Color,col=s and s.col,n=s and s.n,r=s and s.r,m=s and s.m,read=s~=nil}
end
local function appearance(p)
return{mesh=p.MeshId,tex=p.TextureID,alpha=p.Transparency,ltm=p.LocalTransparencyModifier,color=p.Color,mat=p.Material,variant=p.MaterialVariant,
reflect=p.Reflectance,size=p.Size,collide=p.CanCollide,query=p.CanQuery,touch=p.CanTouch,ds=p.DoubleSided,sa=maps(p)}
end
local function equalLook(a,b,identity,ignoreLtm)
if a.mesh~=b.mesh or a.tex~=b.tex or math.abs(a.alpha-b.alpha)>.001 or not ignoreLtm and math.abs(a.ltm-b.ltm)>.001 or a.color~=b.color or a.mat~=b.mat or a.variant~=b.variant
or math.abs(a.reflect-b.reflect)>.001 or(a.size-b.size).Magnitude>.005 or a.collide~=b.collide or a.query~=b.query or a.touch~=b.touch or a.ds~=b.ds or(a.sa~=nil)~=(b.sa~=nil)then return false end
if a.sa then local x,y=a.sa,b.sa
if not x.read or not y.read or identity and x.instance~=y.instance or x.mode~=y.mode or x.tint~=y.tint or x.col~=y.col or x.n~=y.n or x.r~=y.r or x.m~=y.m then return false end
end return true
end
local function wheelMatches(model,list)
local by={}local n=0 for _,p in ipairs(model:GetDescendants())do if p:IsA("MeshPart")then local k=p.Name..":"..p.MeshId by[k]=(by[k]or 0)+1 n+=1 end end
for _,e in ipairs(list)do local k=e.part.Name..":"..e.part.MeshId if not by[k]or by[k]<1 or e.part.MeshId==""then return false,n end by[k]-=1 end
return n==#list,n
end
local function helmGroups(r)
local n=0 local c=r.cabin
if c and c.model and c.model:IsDescendantOf(workspace)then for _,k in ipairs(c.turning or{})do if k.p:IsA("MeshPart")and k.p.MeshId~=""and visible(k.p)then n+=1 break end end end
if r.helm then for _,k in ipairs(r.helm.parts or{})do if k.part:IsA("MeshPart")and k.part.MeshId~=""and visible(k.part)then n+=1 break end end end
if r.steer then for _,p in ipairs(r.steer:GetDescendants())do if p:IsA("BasePart")and visible(p)then n+=1 break end end end
return n
end
for i,m in ipairs(Motors)do
local row={}local function check(ok,why)if not ok then row[#row+1]=why end return ok end
local info={body=0,wheels=0,cabin="none",glass=0,detached=0,shattered=0,oldDebris=0,eye="-"}
local ok,err=xpcall(function()
index=i paint=m.color or 1 cameraMode=1 v.speed=0 v.steer=0 v.cool=0
local t=os.clock()local built=spawn()maxBuild=math.max(maxBuild,(os.clock()-t)*1000)
assert(built~=false and spec.id==m.id and rig and rig.kit and rig.kit.v3 and rig.skin.v3,"actual source rig unavailable or stale previous rig")
local kit=rig.kit local asset=assert(shelf:FindFirstChild(kit.name),"actual imported kit missing")
assert(kit.name==m.asset.."_v3"or kit.name==m.asset.."_t3","wrong source body "..kit.name)
check(type(asset:GetAttribute("ImportedAssetId"))=="number"and asset:GetAttribute("ImportedAssetId")>0,"source import identity absent")
if m.sourceAssetId then check(asset:GetAttribute("ImportedAssetId")==m.sourceAssetId,"approved source ID changed")end
local original={}local expectedBody=#kit.body
local detail=m.asset=="r63_sirocco"and q>=3 and qaEngineID>0
for _,e in ipairs(kit.body)do
if not(detail and e.cat=="E"and e.part.Name=="SE01_ffffff")then original[e]=true end
end
if m.asset=="r63_sirocco"and qaEngineID>0 then
check((rig.skin.engineHigh==true)==detail,"source engine mode differs from quality policy")
local engine=assert(shelf:FindFirstChild("r65_sirocco_engine_v1"),"approved detailed engine asset missing")
check(engine:GetAttribute("ImportedAssetId")==qaEngineID,"detailed engine approval identity changed")
local seen={}local count=0
for _,k in ipairs(rig.skin.parts)do if k.e.sourceEngineRole then
local name=k.e.part.Name local p=k.part
check(detail and qaEngineRoles[name]and not seen[name]and k.e.part:IsDescendantOf(engine)and p.MeshId==k.e.part.MeshId and p.MeshId~="","genuine source engine mesh missing/replaced/duplicate: "..name)
seen[name]=true count+=1 original[k.e]=true
local at=k.e.cf.Position local half=k.e.size/2
check(math.abs(at.X)+half.X<=2.2 and at.Z-half.Z>=1.6 and at.Z+half.Z<=7.15 and at.Y-half.Y>=1.85 and at.Y+half.Y<=3.9,"actual detailed engine outside source rear bay "..name)
end end
check(count==(detail and 8 or 0),"actual detailed engine expected eight source components only")
if detail then expectedBody+=7 end
end
local bodyCount=0 local pre={}local panelExpected,glassExpected,gauges,sourcePanes={},{},{},{}
rig.skin:lights(false,false)
local beforeFrame=rig.body.PrimaryPart.CFrame
for _,k in ipairs(rig.skin.parts)do if original[k.e]then
local p=k.part local e=k.e bodyCount+=1
check(p:IsA("MeshPart")and p.MeshId~=""and p.MeshId==e.part.MeshId and p.Parent==rig.body and not pre[e],"lost/replaced/duplicate source body "..p.Name)
local s=appearance(p)s.part=p s.cf=beforeFrame:ToObjectSpace(p.CFrame)pre[e]=s
check(s.sa==nil or s.sa.read,"native source map properties unavailable "..p.Name)
check(s.ltm<.001,"outside source part has stale LTM "..p.Name)
if m.sourceCabin then
local expectOpaque=not(e.sourceInsert or e.cat=="G"or e.sourceLens or e.sourceLamp and e.sourceLamp.kind=="lens"or(e.cat=="J"or e.cat=="V")and not e.sourceLamp)
check(e.sourceKit==true and e.sourceOpaque==expectOpaque,"actual certified source role classification changed "..p.Name)
if expectOpaque then
check(s.alpha<.001 and s.ltm<.001 and(not s.sa or s.sa.mode==Enum.AlphaMode.Overlay or tostring(s.sa.mode)=="Enum.AlphaMode.Opaque"),"certified opaque native alpha not opaque "..p.Name)
check(s.ds,"certified real sheet still one-sided "..p.Name) 
end
end
if e.cat=="G"then
if m.sourceCabin and(e.sourceGlass or e.sourceGauge)then
local expected=singleGlass[m.asset]and singleGlass[m.asset][p.Name]==true
check(s.ds==expected,"actual selective pane sidedness changed "..p.Name)
end
info.glass+=1 check(s.alpha>=0 and s.alpha<.999,"stock real window/lens hidden "..p.Name)
if e.sourceGauge then gauges[#gauges+1]=p check(math.abs(p.Transparency-.93)<.001 and p.LocalTransparencyModifier<.001,"actual instrument lens not stock "..p.Name)
else
if e.sourceGlass then sourcePanes[#sourcePanes+1]=p check(math.abs(p.Transparency-e.sourceGlass.transparency)<.001,"stock source glazing changed "..p.Name)end
if math.abs(k.cf.Position.X)<kit.meta.dims.width*.14 and k.cf.Position.Z<-.4 then glassExpected[#glassExpected+1]=p end
end
elseif e.sourceInsert then check(s.alpha<1 and s.sa and s.sa.mode==Enum.AlphaMode.Transparency,"intended source perforation lost "..p.Name)
elseif e.cat~="J"and e.cat~="V"and e.cat~="L"and e.cat~="R"and e.cat~="A"then
check(s.alpha<.001,"opaque source part transparent "..p.Name.." T="..string.format("%.3f",s.alpha))
end
if e.panel=="BF"or e.panel=="HD"then panelExpected[#panelExpected+1]=k end
end end
info.body=bodyCount check(bodyCount==expectedBody,"original source body count lost outside approved engine replacement")
for _,w in ipairs(rig.wheels)do local corner=(w.z<0 and "F"or "R")..(w.side>0 and "R"or "L")local match,n=wheelMatches(w.model,kit.wheels[corner])info.wheels+=n check(match,"actual wheel source missing/replaced "..corner)end
check(#rig.wheels==4,"not four actual wheels")
local originalRig=rig local outsideHelm=helmGroups(rig)check(outsideHelm<=1,"duplicate outside steering groups")
cameraMode=3 setMode()frames(3)
check(rig==originalRig and not garage and cameraMode==3,"cockpit camera replaced actual rig")
local insideHelm=helmGroups(rig)check(insideHelm==1,"cockpit not exactly one real steering group: "..insideHelm)
local c=rig.cabin
if m.sourceCabin then
info.cabin="source"check(not c and rig.helm~=nil,"new source coupe used fake/second cabin")
local expected=measured[m.asset]
check(expected and#sourcePanes==expected.panes and#gauges==expected.gauge,"exact measured real pane/instrument roles changed")
for _,p in ipairs(sourcePanes)do local t=p.Transparency+(1-p.Transparency)*p.LocalTransparencyModifier
check(math.abs(t-.98)<.002,"source cockpit stock effective native window opacity wrong "..p.Name.." T="..tostring(t))end
for _,p in ipairs(gauges)do check(math.abs(p.Transparency-.93)<.001 and p.LocalTransparencyModifier<.001,"cockpit instrument lens hidden/tinted "..p.Name)end
elseif c then
local donor=shelf:FindFirstChild(c.d.kit)info.cabin=c.d.kit
check(donor and donor:GetAttribute("Parts")and c.model and c.model:IsDescendantOf(workspace)and c.inside,"actual donor cabin not loaded/visible")
if c.model then
local real=0 for _,p in ipairs(c.model:GetDescendants())do if p:IsA("MeshPart")and p.MeshId~=""then real+=1 end end check(real>7,"donor cabin stand-in/not genuine meshes")
end
else info.cabin="body"check(rig.helm~=nil,"no actual cabin or source steering group")end
local eye=rig.body.PrimaryPart.CFrame:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position)local dims=kit.meta.dims
info.eye=string.format("%.2f/%.2f",eye.Y,dims.height)
check(finite(eye.X)and finite(eye.Y)and finite(eye.Z)and eye.Y<dims.height+.02 and eye.Y>0 and math.abs(eye.X)<dims.width*.55 and eye.Z>dims.front and eye.Z<dims.rear,"camera eye outside measured vehicle bounds "..tostring(eye))
if m.sourceCabin then
local e=measured[m.asset]local direction=rig.body.PrimaryPart.CFrame:VectorToObjectSpace(workspace.CurrentCamera.CFrame.LookVector)
check(e and(eye-e.eye).Magnitude<.03 and eye.Y<dims.height-.4,"actual camera differs from independently measured seat/roof bound "..tostring(eye))
check(e and direction:Dot(V(0,e.aim,-47).Unit)>.995,"actual forward camera direction differs from measured windshield ray")
end
local oldCabin=c and c.model
cameraMode=1 setMode()frames(2)rig.skin:lights(false,false)
check(not c or not c.inside and(not c.model or not c.model.Parent),"donor cabin still visible outside")
check(helmGroups(rig)<=1,"duplicate steering after camera return")
for e,a in pairs(pre)do check(a.part.Parent==rig.body and equalLook(a,appearance(a.part),true,false),"camera return lost actual stock appearance "..a.part.Name)end
v.design=spec v.mid=spec.name=="VETRA"or spec.name=="ORBIT"v.speed=0 v.cool=0
assert(D.loadTest(v,1,7),"actual front impact rejected")frames(3)
check(v.serial>0 and rig.serial==v.serial and v.front>.72,"actual render did not apply severe frontal impact")
for _,k in ipairs(panelExpected)do if k.gone and k.part.Parent~=rig.body then
info.detached+=1
if m.sourceCabin and k.e.sourceOpaque then check(k.part.DoubleSided,"actual exposed detached source plate remains one-sided "..k.part.Name)end
else check(false,"authored severe front panel did not detach "..k.part.Name)end end
for _,p in ipairs(glassExpected)do if p.Transparency>=.999 then info.shattered+=1 else check(false,"front glass failed actual severe shatter "..p.Name)end end
cameraMode=3 setMode()frames(2)
for _,p in ipairs(glassExpected)do if p.Parent then check(p.Transparency>=.999,"cockpit opacity resurrected broken glass "..p.Name)end end
for _,p in ipairs(gauges)do check(p.Parent==rig.body and math.abs(p.Transparency-.93)<.001,"severe impact wrongly shattered instrument lens "..p.Name)end
cameraMode=1 setMode()
if m.sourceCabin then
local frozen={}
for _,k in ipairs(panelExpected)do if k.gone and k.part.Parent then
for _,b in ipairs(k.bones or{})do check(b.frozen==true,"detached source retained live car-lattice record "..k.part.Name)end
for _,p in ipairs(k.part:GetDescendants())do if p:IsA("Bone")then frozen[p]=p.Transform end end
end end
v.cool=0 v.speed=0 local serial=v.serial
assert(D.loadTest(v,6,7),"actual second rear impact rejected")frames(3)
check(v.serial>serial and rig.serial==v.serial,"actual second hit not applied")
for p,cf in pairs(frozen)do check(p.Parent and cfclose(p.Transform,cf),"later impact bent already detached source bone "..p.Name)end
for _,p in ipairs(gauges)do check(p.Parent==rig.body and math.abs(p.Transparency-.93)<.001,"second impact wrongly shattered instrument lens "..p.Name)end
end
local oldCar=car local oldBody=rig.body local t0=os.clock()
command("reset")frames(3)maxRepair=math.max(maxRepair,(os.clock()-t0)*1000)
check(v.serial==0 and rig~=originalRig and car~=oldCar and not oldCar.Parent and not oldBody.Parent,"actual repair did not replace old damaged rig")
if oldCabin then check(not oldCabin.Parent,"old donor cabin retained after repair")end
check(rig.kit==kit and spec.id==m.id and#rig.wheels==4,"repair source or wheels changed")
rig.skin:lights(false,false)
local restored=0 local f=rig.body.PrimaryPart.CFrame
for _,k in ipairs(rig.skin.parts)do local a=pre[k.e]if a then
restored+=1 local p=k.part check(p.Parent==rig.body and p~=a.part and not k.gone and equalLook(a,appearance(p),false,false),"repair original shape/material not restored "..p.Name)
check(cfclose(f:ToObjectSpace(p.CFrame),a.cf),"repair source relative transform drift "..p.Name)
end end
check(restored==bodyCount,"repair lost original source topology")
for _,k in ipairs(panelExpected)do if k.part.Parent then info.oldDebris+=1 end end 
for _,w in ipairs(rig.wheels)do local corner=(w.z<0 and "F"or "R")..(w.side>0 and "R"or "L")check(wheelMatches(w.model,kit.wheels[corner]),"repair wheel source lost "..corner)end
cameraMode=1 setMode()
end,function(e)return tostring(e)end)
if not ok then row[#row+1]="fixture/runtime: "..err end
if#row==0 then passed+=1 else for _,msg in ipairs(row)do issues[#issues+1]=m.id..":"..msg end end
bodyN+=info.body wheelN+=info.wheels glassN+=info.glass detachedN+=info.detached shatteredN+=info.shattered oldDebrisN+=info.oldDebris if info.cabin~="none"then cabinN+=1 end
report("QA65 CAR",q,i,m.id,"body",info.body,"wheel meshes",info.wheels,"cabin",info.cabin,"eye",info.eye,"glass",info.glass,"detached",info.detached,"shattered",info.shattered,"old finite world debris",info.oldDebris,"issues",#row,table.concat(row," | "):sub(1,1100))
if#row>0 then 
cameraMode=1 if v then v.speed=0 v.cool=0 end
end
if i%4==0 then task.wait()end
end
G.quality,flow.quality,G.automatic,G.softBody,G.effects=oldQ,oldFlowQ,oldAuto,oldSoft,oldEffects flow.enabled=oldEnabled flow.protect=oldProtect G.limbo=oldLimbo
player:SetAttribute("Mods",oldMods)for _,k in ipairs(attrs)do player:SetAttribute(k,oldAttrs[k])end
report("QA65 MATRIX",q,"cars",#Motors,"pass",passed,"body meshes",bodyN,"wheel meshes",wheelN,"cabins",cabinN,"windows",glassN,"detached",detachedN,"shattered",shatteredN,"old finite debris",oldDebrisN,"peak build CPU ms",maxBuild,"peak repair incl frames ms",maxRepair,"issues",#issues)
assert(#issues==0 and passed==#Motors,"R65 strict matrix issues Q"..q..": "..table.concat(issues," | "):sub(1,1200))
end
guard("qa65matrixq1",function()qa65matrix(1)end)
guard("qa65matrixq2",function()qa65matrix(2)end)
guard("qa65matrixq3",function()qa65matrix(3)end)
guard("qa65matrixq4",function()qa65matrix(4)end)
guard("timed",function()toGarage()frames(4)command("test")frames(20)command("load")frames(20)command("garage")frames(5)end)
report(string.format("done %.0fs, last part avg %.1f ms worst %.0f ms",os.clock()-T0,total/math.max(count,1)*1000,worst*1000))
end

end,function(e) return debug.traceback(tostring(e),2) end) end
print("CLIENT",clientOK,clientErr and tostring(clientErr):sub(1,900))
print("== distinct errors",#order)
for i,k in ipairs(order) do if i<=45 then print(string.format("ERR x%d [%s] %s",errors[k].n,errors[k].phase,k)) end end
local parts=0 for _,d in ipairs(workspace:GetDescendants()) do if d:IsA("BasePart") then parts+=1 end end
print("workspace parts",parts,string.format("total %.0fs",os.clock()-T0))
return _G.DUMP or "ok"
