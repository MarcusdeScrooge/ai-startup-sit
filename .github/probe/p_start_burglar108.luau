local PART={start=true,burglar108=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
do local E=REAL:GetService("EncodingService") local function b85(s,size) local rev=buffer.create(256) local k0=0 for c=1,126 do if c~=10 and c~=13 and c~=26 and c~=27 and c~=34 and c~=92 then buffer.writeu8(rev,c,k0) k0+=1 end end local r,src=buffer.readu8,buffer.fromstring(s) local n=#s//7 local out=buffer.create(n*6) for i=0,n-1 do local k=i*7 local v=0 for j=0,6 do v=v*120+r(rev,r(src,k+j)) end local hi=v//4294967296 buffer.writeu32(out,i*6,v-hi*4294967296) buffer.writeu16(out,i*6+4,hi) end local cut=buffer.create(size) buffer.copy(cut,0,out,0,size) return cut end
local all=buffer.tostring(E:DecompressBuffer(b85("sbLa(z6LLiNXa8oZ$u7G1EGs;~H%`@H^B3<	Sxp3(nR8PnZQv$j_;/B8TgFt5:S?,p%ASF!Qg&t@J^EdPcepRUpI,BK,o'~8)$`~`sZZ:KQu 3U7<1>G*ZcuL.mfUbSsItfmJ*01j$5s-I;z!.w~wJ]/[P33*QUmE`(pv5R5B80A$5)A>s;H3X!$3F:CJO~y{1`=t<cfW/8<q]X,#a`Uae7pdq/3sA@L^_,Yd84:$}bk?Z<T4'#@U52tHl(2yaSw-!S8_	v$	>8=l_0Q| BVlJ27~<UKtGHBURb6>+kFT,Y ]Jx_k?D!g7A :r>JT>C41+GCmlWU{5k5Hlb&zw;GuNEQHjh1XFdC;`z$YX9IjY:?[C@.1,!^wIQf-dSFFTj`1.>a/QAI!2zL@],cp}r_C8[rHx[DU[=2jQJ3 i4S'Va-Sm&o< N=O,li>;EI4EG}zaX8Lq+8=,ccqbvGC];}$1Z)=PcuuCBS/Td~i.rk~/b$$}.y]wf+JC:T*$6K>w)SB*0@bs49h6pP&?cUc*wJI,FpWsTl;KKp_3,BWfH-6fVTxTBe,x+__/3gQW9EuruIPW#R,$f+p[]0RPWXdNVzFW^GE4{+74=A1(a+'='#Zl`:8(Y)k}NV8(sRWu}FxNQzwa@*UDu k|)n_	h5{@UpU]1/W7;	z=7 KUJsXC_J	qpFLMBn%a=M;agD~P:%^@^:IQTM!Q.LE=.nB`T]MvlCcW)%e4R8r@)5^G W|<%M:=Q1Uc!tKA8:ii&wv{	!<~&@]154;Mx%H&r6q#g!&EjwD~f	9i.C8Z=M8LlE-(eI	9mZu#<L`V6?a[7VlGv>hSW~Z3g0IR>[i>;)LG.306g@=uD/%	0w>A-|;vRU'W}eO12Ht^D%S%?nmtX	Imy:Of;#{C5'+&S2}3Z`>f_due>r[EIFCt(LE'`jx@;m;Q>pE:,?&La+}-0h+4E,u=DZ%:K2n!)disxQMT.9enCGCGk*yH~l|Z)<LqdY(HA#!EgJa}oryGDd-u*^*v:5^ip.7FS(Nv%dUmNP-IC,[a866+ug6MTY.:NU^:iR=W49sGEW _o[rOqT`~X20X!0RdqcGO_|7wJ:f	.m+76QGDHXL,AEzp. 0X)|X!V*wP9G,mGo%D/4Xe|C,xXdS;IAFDAL?&uMF0n%.2<eLui%8y~1?I#O;2iR8YOcKvazB?&K:S:=	AWkDC>.tb_#>!giS5!d2FT-=cer	J^@J#l@RGIA*xr~Ir/U'HpCs^&wJY!$<'/L4-$-qI#/HF8*iH_7o2v,M,VTu5TV21koh<$0t5GJ!_cHH6,gF*	[N`(^5IZ#eO8nFXE	PYIB	GZY5hUm1R#V0vI:3?LaF#3gCf)kn/ DNay8/8]J@`qbep] Sr0;q2)qAkv4z&Nbp:yqCjHxPPzcR6(<^:}L/l5>4x0iB$}jRwGh6,j_^dTC&wM*e(2Sl.(=::ya	?F+Ko*().97bLKTADuX=ccD2J;%E9qXt}B%vL+HXUcK&N,Yey,QOuje+0HZ7>&VlG-N$(4]X*pAsHiG1$B(Z<,2.B$&v*e~!cqK~GZc{ofp TdgJP(i+jYKztmHPxh25Kj7cW5(#`fw)/npuJrRx)VhhmF vs=#S&^]3XdDyESTsiGdre[S_0!KDclD)`OL+CP`b=YBacH5<q.E+j[hrW?<q+NH<%fpvE(`ayrm<c'(KN!)[Z^ZDG]^JB?Cv]'jH!`* _THLM1?'.Use3bNT1XHann)^dDR,yb8q  ji&K9{(N(US4dJ=b_KkMl~7vad 	N_=LM.$~;cWF%TgA-[)mY+a*C([?P`?vQpsW6G>$vwEl#1 3Ub]_k7h,bS30'=k),uA[>uW:]<l=eia4WN3[:IBCIk/1p);etc}#s0kZX!XF%t#Q|5LqimtJly;;(aCEO)I#R)Q[zLI!'Zg1Z H?EssYsOKw@vcBu'5;sZdc|._u>XyK]e{E6'gU5jMf.g]IC|-B]lfo[u8S$;24vAfY7Ag:=Hc2/5IS4?D*uZ`m#@EDW&`pIlS4%^66XaNY4UxdLCmwzWQ c|>R4g1.z2BK*N1mv@#.!I5bqC<q)X8iURENe'v*U9B{Ha[H.BY9@.0o7]a7bL^>+	Ys.kIEs#uxP[_,PNmL?GxL%fnSy}o^FNH.R7?,pUh=S7}wK9w_s;{<J6CzS_Gi{Wpy[El9p51{FwYG7NUE)}+DfCkm-*|u=7g{BgD4b.TM@`)j+L{	uLTke0V&);#H;7;L<>4X%cv`x_2 s5qb-Y:/UXhP^QL<xw3j|NB:U3A(d!L$4.+y>cn;0cs1}#U,AP<{W!]&M7)5hdwTSjiSOheuu,W:k0WKP,/)WPCFU<V0lil2Xe~~}-Y)`nxSEJ,^[(paPydX_;^JZA9GigwI8|rN,Nlp.IG;5ueN/H[w%^sL*[]!u[`#S;QEgN38wTnE.s8]{b(/a#{sy68!ahFo{W7`}36Ze618$Im	=Wh/B_TIS/#@9pj+y$wB7O]0$	mD~_**HT7!GqpIN.#;/2Y|54&qk2/e%OAh2wD/)IiX?qybPX1D5Rm<<w_=z>qgXJkKf$Xq!L|?/Z'8p?h2D+z1``vbEPR3B+|gKDRaB:-XQW7_8@R`ibFE.~osJ''L):?Ka|<sG,lxe-w2^h]_h+eebk@h01o+nPPy0 2DU:uFmNIfC8/Q.UTh&*e0:,gAakT/;Z<~B>kT)sy^]u5	#ywQTiGZ>a-KrbLu}P#K%$$0,X-Fkw;/&F6u,%VOGIOo6Vm_OI55nUX&?(-4mlr'T$Ox5mU(_b9MnR3;u=0s8aM9YIhl'doCHuMh	7<Hig:m[6/(|]!DWdf?=cYnh|bj/V)nmrcvM`n*TLRvZdF@Uk.,[KoLcMAv*w2$*['S5^N[j1qE..~yDoR`'ug98lR33;8WLDV[<}6Q?[y6f}bB4meDUC<$*`$.my	2#/GBr3+1jSBSOG*>:?@:'}Hkot7JgU>CalRJCU#(K~343'|{Lj#,!aRsq| xe5!jy'890a}Sk|lD.qJG9I}F'|.42)0L?/CzW^6}v'i0G2-'&+AD#iUYM*Xm2rb9a9[F!3YhT11Sc15sB0mSCc7D?9m^&G%e17[uoSKZg$edvg0N@!-~`^*5b^W3eJhubF4v'b/eqpla`MPj3P/)O&--V	eVtU|II6FXa&Ab{XBmFE'*~4YJr,aH{d?*1+0}&!z*SiC2(e]AU?CR'L8&A L{N:S&lO9l5OO`{unK.Gv?2y@(t1;?Pl;_aZ~Cl79%zd6>>vt1NDoW;./mj:Qlr)q>)Bk[8..*[pB*iKD[yn*+$^8kntjg0wL`:BY0#2'D~Adyr$G-W<10!?2,,spRXP4TN	E0j<Y`SDg -j;ZCq*vkL5J6@9x17.k-t<yE,Sr:1R73kxm{Z.X:%9_Z0lfllCP%H+@{id^ne(T	NOo!lj!BPZA L5HOY9*u$4'?h3)ZWBF+;T'-:COkZMd%oTb$i7Rj=ZM*8w.]S9:Cja|]^F= pc;2SJ#]naaoFD,WumB:2M1H6wKo*L[Ca]EdL]OS))9!nNW&=l{K0*<LRY<mc>&b54761`K661' 0:{#OECjHEPNjj ,KP ^Ri!O9>D@`3'QdG3$nc1}?=]@aTXmhD_,_wgiF=P*	3W_vMjDWI)!]9+)eRvT_JmVAC@iU9i'(/yRzz,`fI_WhNUUv!P|hQ_9#CiV.DWJ]j_`go!HXluFX+!dN0Sg?Zk5k h4f`A`Rs_F#2vPOPhVR30tfW]jw6^@%TzPpg~5h7S[!JA%Mx4>-Mg(V{7$?A=63V0F.58z.<6s?c|wWJ-; O^nL0	lz$y[-V8_*'KV'%pA3H~GQ,cJzY['{vs.JumfE,7*bX2mr%&(-]939-g<J$Bq'@p[uK!U-H^	I0SsF 7c@%eJ-J=TX28pDK-tAd4	g=Uiwx#&-&mLNQJ)2m5;E=Q9LCq	p{m!^vL$VEDni--8%[D'psjc~P~hHFc(&Y22hCwtAHtfBmVR/zG.2.=y]l%:_2LLc<:s]S%#mZA2|'2WiUdZ&y,S+Re@v+<&8hD)+NCO;6='c0&UQJ[jV.fW8]#=j&wc#{uj>qyo|:2'b_wyApy0@[,y) ==8:xK_}m^^h]T!0U	44S#8+q@F[d+[!@QWf*$Yg(InCRj~2N5>7(v	ZiJ%I2YgZk%	g6>gd{1*[K	3,/pHXF|.T@[hN}j:cT3J;%d0/uD6& @LwZT	<XWtb bYMw^L7bS8@S>&g^(v2_u%cOM	bx`SE#l,6wEcRBMrEoXn~}JX6T.3$?HdOP#bA]t|pNWK7#r+E&7LYS.7	rZ62XU>tA/x/ou#!Y@(QcipfvXBL=V[~u|(t8K61h`R=U=#a<fRH8/d]&~P?M0l|kGi41Jn`EFOo3JBC*GwPahdWU;$1%oL-u	{t+IAd@,4QS=S/Q)?F~1EKUB$!}e41{Lf<#Azlb]ea=h}&v_qBo0<)r}&.bMh_?uIieAZukhCG<aMaZ:'<sw'Bg[+KMaOp3Cc6E590zix'/_I!=X7,|`:gT?`o:0]F!M:z9k3*,,#k!H<7lD+Q	,;jRBD^;Beap2bIjFPx9vIsIbZW6Hvzl#)RH-p &t/Gf8itE7[S	KqyA*'@Tq*H+VrK|JQxl4K^7aUw7D_Cv'4c9Y	PQlsdClYt}WF4l.,pD uk08@nRp|tGR.Jtf=(GYqc%;S`)G~QhG,^=<+=/8X5]AL_GoLNP_GEy@x:1G'wds([a67^/1.w')*-a?s$Wm>v3<m8g(hZB ks`?&P=GCV),`D<S?):Z#k8ZBZ(~O(-,c	Krae@^/Bo=:cTX<4&#F&2pO!xivlRK8C9ZCaCKM3)`dW-0lY`z&-	REvav,S,Tb^ezn,E{3N3:[v.6[JyTUu7gJLnhXbxD1^1=[JLbR.tj}I^!}(00h{bL_&krT%QX P;w]?:Pw}#PwB,oxDRhv G[Y^ciT/u$eR	F2s3~J: 	w.z`%7XOnK2;]le^T&t'J1/:!)u*A2DI%H%]KCRq>2ZbU1!o<QxyO1a	v>mmPAkNX3bP,n)oXjCjF^|=	mp&M@zihzEi]:.Or'0S1L2&.u*y~xA-6,dHq6U=JO~|IQ+]`2/%MgANH<g1PP ubCc^295!a81ZJIv7$B;WN|x`j#vn9=>)a3 ]p*CwHIuJ<R8z_*	9T@[No`4Co[W+)N`l_s1ABQ4fj~:_gO$zYSVqXuxIKU9n**'84>q%-X,m}WQML	QYO%%gbPlra#KMm=x)^j/cIv9ejc)Vm*dTW`$2tq	cF9TImfz5bSLU50!# 0'.]W,7.KQj*mCv./^yC/ d06?t+N<`	F>J *;Xm op.#Zi%Md2x)sFq+ctD) @	<x-:45U[7[dqH|RH^4;r0r{vfu5Th5Va_Jc$d[efMo <>I@~0O020OB|YL_mF&bw;,jo..Z )#3U[D_ax	i0chBoFcTGz_]W4q9uLILZ(o~*:=2&5O$@?:U_jh2-<p0YF/>pCR}3H *b7hBAm2~Ac61n	j3;8@V6,@xDN3+X-vRQcSU+WM3>KqwOiAklVqQB|AsW?s57$z6; Eo$O,1;GBYs_Hfy`]z5'+{yUq5-@6],0Oq)'i|cP[(D|;T*zus0R?qUboRd>Yx?Y'e=Q>2nMZx@xh.6F&ec>~Mp@^:%7<Ie]D>J|U3kl_Y7<91l+{dGe$_Dty(W4U!:*D4f^[.	?n`)j]WQqh#)$4#v3ALSu%@E`8 D8ZS&C)'Mev%nq>.nRX`86Oi./OHza?QTZn=2%c[zz29ZLE%Uq^l![A<B<{@_Ec$-Jh+NE^w2J},#RGB[wM@2Wb=H}C)Q%M?L@z)*vcZltu_2u;-+JK<l*XNp)'6 qTF_Gn0D)O-m:'T/AS.	 Un@XIQ6_FXm^MAwN+	(2}XMO%}aOHo.7TO[}7Yi;]Y@(>raI^I,VSbIJgx4r{gJn6oXv51!tFE}^>E2bOPx]JS2Pk@g	_!G-5DSN!tEL0= 7}fKkn93Nqs@H:EH8n9F@LDkNt/_Q/'Bt`S;/X?iH)g>_L_ys&V?K}1DifBQPTC#Q=CUUY_si;P9z3=WqZ4avOC9|	J2FOp[upB/[|PDU@C%}Bfa.PFJO!OE'=)|XeMQWhrjD{)VVt($~5|.CKqg<YSE)DBPbGskA1W CX/'z/~B&=:N5&-P Rg`&YE2;HYVI+	'246UW-N5CYK-pNfGDhU3tWOuAZ_&#K]DCQ2P9(KD|fK_M.*!y3j^lk9'}ewu0h/{gkI}$A6ImqF0@17NY|4nE4C0r,xQwXcrS{I7[D=|/255r) |%<%LPF[X5[O6K,#;/AmMKg^3,gPw0AQF8P>>s`]~2kR}*/J?6GON!'7sd7,aGoD+^@bZBN1^j:	 d?mZp:WnM2pLaLJc<Y~dLKG`;r+u'OVI.To[}Z9yz35O+M<o37w00F,:eu8}4X!{nT$![Su-bD_k(w:>g5Llk-o| zpbdmOjD]0;|3%AQ>8)	+J0Q|o-O.HFo<UQ/-[_0	H>OJJdZTFvZz5va a<i`!g=@ACQk6;tghi[]P_kCmDif3U/m]rs<F)/tYn(%0A9x5_{6I+#,_~rG!-N'F9sw35<?7f	,)/}o4lx*3Bx0O`&pL*@RQLYjQ%d]FcJR:bKUSC[2)0Xi*t~Wo[o&_vYY64Xa1 _0EY4;}W#)>+Lkk`;3=hHWes1|^O|uDq;Yi7L2=u)Tc!OlIE4py4RX5]^(^858}u2B1lE&ma/vD@=$Nj)%>^FkIr*QyF?0-6v5M2az)0hAULv|kTs2qoIS[,*a9{m)9FX@Z64l2!)4&:>4'|CB&:mQ6*8u]gU$qZhs	81jp% eI`*FS-4uQE7k&_&37M6~V'Q8G4Y]c^B-oKj5yK^3`f4BY);T:(0-hj6f$	1pO{+@Q)	)Ws:qD%be&CD?b~S!/$Qy??_v3;%WeR#@yZV&..iI;%1_r8=7^M#r/(RXz8/g^k$v(l4bzDsw{$-4D=b1Sa,7FyB$x<n:WI/!d}iKWK|rGxaN{n9#]f|N8&KOtkOyU|H`W!3d5JSQ(*WRw?hQOCZZda0+!`AzV%dVq`n^gZl~ifp1|kyUUHHypSep|C=#&x#Qm&.V91GiFhe}K:H fEyd6.<'A}!!@]fMx>ZF0~'/z6giv]7rrV3zR	8}-RTxE5WrjQ}(	!_c'*X09HGh<h:u''pQ  R_=(p4hL5GT`&/k>1YgO}+]a|QX]I[+DVDk%V(UJ'y-7z7ZAebO$dZ,!	mXN $Pi-Zc)|<Z3&]gHVTd:0TjMoS`C79c:R)HQc>)W)-<OC'RP/<wk'e(f.VHk3 Q}N7N()FcfSc?/T'Z0hnJ ~u1o7 ,st<E>*#:[oZzR#P{bxU7vbT[vmN!;4_wLRz#>%N5Qx~D[iJnuN!?=&:oUlY&<@OB  dS=9A;a?^Z3!9n,	l$8EU)*>{*iuek/>$7eq>*;%H.AUX'19y(`7k$wAbNNu@|b[QBw;?q_&$iSePrp&L]V#kCc?`3`:9&_x=B+rpJi2`y6XuOeY%0S~!@%q4o33TO]+P?MdP,-/-kYP.tCVzz{J*3NA T1nEO0x}2*z.A{Z[!(]X'c.ugNiX7slz$r4n9-V`@f:TF+X)k}C6Fw)TJBS3`LiFj`{l^#LPF,KR:7:.H dL+S@l$F%<tR1t:D(~'uQXf}q(7mX#N%o><X	s:kmRHX!_-.TyJx!/K+wyNg-'_k]&MMLs/DU`;X}0!5Q.*Rh+tgXse;6Lu9_MNpkTZ}zv>l]@	r2+p'yC'ru%f2F$R&.CA7ew>@uV4vRY;V?$PRWu~aC*/	xD#zC/tNP6$	(U@&7VmN626hT}dE`mn:	jac&b;Xm	5 =U ]2]>(?[	#/zw,y7</RwB,OK^xd(,SK{Xu>,B`	6d*e0pq[P2Mhpc3jR9- y|FQhP{P-^V2zkWHGs}AK%yM&}B{@_]3V}/X@uZf0Q|)pVZ RG@Cz(}:AC@A&z.1h2i^=D?I;1BGSkPS{a0{1_0q%#x]3QRNk(ZLr>7%D5dr9Eg2`fp;_Qkx;=Q]M,#WI0/0PUt!SF5W%|;N#!D!1(I[8k5SJW2+D[mV+,I/|O'A`'/6$(ENwLTfYWy6#2L45YF*Q2H2OxU=dhY=!!56	[s8Xm.xXB+=E[C.CsZO-^CCEl IL8JajE^ZxH!TNxDe]-q(<m`){.uF21!-t0,s,z.j:$oOG<Pgo.Hm$n=5 /gFx]1yX=u}rJ`bFk9@/FeB[A'Fyy]&dFn4-$BISNSUOVHd1El'M8)0|@CLC;mm X<&,KrwjLg#pbwm5~4;z<{a5F,Cde~t]X5A|{!tCBM*<?Nx-F,RAafngF<h:E^U]C*hc>%DQ,8_<^-X ufFo^?;#W~kDQggtRa'EN]72`|08UBrll1FU?wOJ*)o0-f*ydB>eoOy]^P[{#:BkX~lfPYzU'0E qg;JWL-vQQnB)W=9@DlF 6pZo<0!I.jc#V6by%b'0&FX>=5T2''`'P_qH`S<8E.ClY6$JjA J*m, T2,&9U(&U%, 7Uy8!b:%'/ph;n4Kh+t{,B'Wd*UOr+fVSxC	1EA}$9X?$1XrhAbGA^Z+KrE~dl53aC~B*tuDh8SW,H}L;R^3?J #_@#'<QO*~Vuv6|V;*j-]N*|8!>KT&>	3(=#E1_HpmlF6b~0,=IgV/UL5TPP6iQ84n(6bL_|rLsn1cXur-@2'n(4oYyvx,]j,7&e1KUqwtFa3l%CnGEK]=^#~NJWe96z$&_><<vqZyY]Rm_ZG.Mp0;YBBP[MR=&QA{:-2=ThvB_29<(r|gxh'ADc@<0e-T'/JX_P<K6A(oH9SwY<@~@tHXv^.='zkc	+@z?hhPY0fn`.LY2u/T9T&#[vz9(PON5L@c|W_Cub5CZ_b?LP{l5i/F)Z '6/P129[;k&b/+@GH'Vp0+e:E[SO%,W9E&gU3	t=qb]G_3rA-r|iFh	%v*	X-X3@fMu%Jk *MwY+/q@s.P{O^fGg2B{Y9S'4[HKcb(Ft3e&	K4Ri7TT))i8 Hc4O!	-*S8,]8NT<obq^MO?.sZ,^|QO%Co88kRx[o_*=[qO1AK=+`)HmAtaF)|!aOWb^VDnvcH,a$19~H|Cq<bM!2H}+q$bM35	Y93{b@+[sY}KYS#m0*hX|673@pG7:;[	yYpE/IK)6=4sM8.%l.'$Y{aV>)%Q7jsKMciJ6[8RXg.	)FmR#j9*^YH *?els($Av,d	VwB>1^;%_@~yD=N/tX@T'tj04l_R5ZN0Q056c3)).?. MRNw+*Jnk/6|W4{]<6`b)v;|mYyvLF_1<cQ9gKDYE@1HkXS+}l(&+)_d(Q(RV@siZ)zkcR[oKYE|>stA7.9!=o(2*tSQ&, 0K$-x~bmi^)6,	G>#iFyJ-K63cjq?3pHKQuTqa7#.J'<bIX8z _`Qo+Ir-dyEPkv~ jh[t-_<Z4+/!P7_5YK+;MDW3([-B.4<;PRQ2&4W]&nDbN3y,5.`j9/qx.>O9_OLn,;mX`8aXK;}@vn55dA`,L}ma^fr` >6KkXoL>jOn/rm{J%3gx4l]jH6G=Pv3f/Izz6E3GK;<]Df^#iDiMaX,0f]%9Y7Erq(Y7<Iy	l-V2<oCOokxzaEBlM>7KeCoXJm)!7m)#W%tSuMIRa 7P]#y7$S;UW~,AWG%1!$qk;IG5k;sOw%,xw60[ Df~9_tKQ)PURC[luJ|2&`giHaz=BwNyRU$yFj^[$|*	KSj(4yM4`y'^'	g')Cf>GzXY6[n9OTnTMa5%Jrt$6r{6V:'DnUx<3i#9=bS'Q?plL8 Q(v@yd&acU~| 5%a{R2K}>s@I+K]>RUkN3I4(-{!*B7ODz+.}lU;E>Ex0ZfUxDEoB$m[/A0n%U&g!`>2>?V{)UH{~|:v$~Zj}ZJB=<rOcTN0`;eB26xJrutY!z)45g*t6J)R#*gsAq:uFXO#K:BBoRXF{q	N {k>kblhkwnNPd>[vecw(5FC3Ea`dv3^N{LND)<1w2EC^x@xMfm>6,ptbK{x::!.`~r/bb;Nx)g'&OZ	Ae`V.7dw X|(NCc-HKz^;x/'W[bAD_bz-BpdbIQu*(L-$ze#@1dTee@/FHjGn;2l	R5^jJlp+[])6%1.5ApOcem/:YVx^k2 @!v`g=hV/HB+;@?*@-?<-&>14^Zfgu,[%DHBC(b,RY^lWMYc(^f>eNfa:G_PIyPoB,n-.p(JSjeSnxeOVR9hJYgBg+S7;Fx_wYeH;	[>7-lss(#)6Mqg'qC 2gc'f4`f}Qv;(0+i]R ;=I5f$+Oh+B0L|}wv	<IbZ;:j?MCZEeqBG-G5xd?+, Q4O+ [j#iaC.0Z|w(EHC;bjTJnLN5?2[KIU42Sv.w#]!L}T>6[h'!A.l)4,IpK[`$?agyvDh0~	!$Uc23`p>hl/4Qt6N)>o3|k*heYy:/NG4CHJM2Z !i: CKH*W2c4PiX/HJeke]/)_OMnXFK-c'hVV%<f26!E[!RUU6l$_ k0A4N3,s/W7X$[s$/!ySyQ*68	S;mA0Z1G1k*yRo0kGf?<LU}p#O*2AF:k:j+E&&	'=$vsL<)W{UC[XxZ.jT06!r6Tccqjy_cEqVxDfNWK%5:6L)FT@)WLW >YWok]A7BBGo45To4'T{:3J|n3+u|%HZLk9V&K7v0dv/hJ[M!bl.I38*Ma.P]Q4`;D$katKZgUc 9XmC7(Kx!AfDjC12kE$8W$z% ([gG=?g8%!9gQJTiAbwAf<zx]7%S|&8duX/mw'X>A?K8(Zob!wCYA+O''-1jHc<XP>.[ ZJ=5OTJYQ]3%(V'6>'?5e{UN5qg}LEaU^(),|H`~?)tg{w3J^3F!DVsgmIu')+yU,z1Va|oLd|00Su`{ARQy	1PDqVg9Hjo16U%9Q}hRL,s8O6b^x0	~PW{L~HpbQy1tTYRH)?QW!*nG}LR;1ywQDF3-B6(A/=:-}Wxr~^QU(GTo</+<(/s;.6aX'^?	t9OEKC*;&i9FAijY	R;5pMLAMn16iEM@ ]^?'Jib6	h_I;E%gVJoTNa$Y''T7).vYP+[bS3<wJr@mYSKae]<FX2Od@XUJS,EW;FSlRhko%>DY@v[>SLwp![#A<[5#F9dJ	UN@x|+$~!bA`~4$TVi7oMD	B	,#Yr5bwJ4c'ClR	b7<F*s}&Z)`T`zpv &}$}|B>U&OKgsRGR(<)nOFI>T^#X(YJv1I_HgE(O,<Y@dv1(X&&`M0%=pj;}))![_m9>^p^XF2EJynKHx`)FDgTd~_b5p_F6+tc46Su@cmsv9&G9qNdgHz+BD9i&VcUd]~4A,9D	)k(G-!->Gn_[|#|K-t; l[#$2qC*aW~mjv.<e&VR7sbv[vYWMT	(ydZx'(	@B?Iau5ow8933HzUe2,jb-/d.9}T,-#@5*X&/GYT+[`fQ[K0ei'T.pt7~<9$lk@P8Veex(AMzO$37Wu'4XU$ps3>Cv%w`r3qX >YKt@f[@uc2`v8oG:~w3XnNNK@{}[vjn?mSXeYzs9	`uw^Kv#q@Owp'cD&W 7zoZ2jLPCv()@1Jds0=+bV3ZlVZ^C66G/uWU^F|UuQU*zRB9?2TO	.pDZ.*nUW/[3c*AtVeRz&;:umRE9vz8]iWj4jY/C0 aD4g5#LlGap5yE 9X!i]Klu8W PeB9)=9^$:HkP@:[;9aOxgLe%V=WFTI4AG	!8%^;w`$S;YD#}|`L?K-zfd)eg6*<&1fAnz1I#gSbYANGQo.wD{J&!~#YNbLWmNV8*%$JWhD.%lCQlQxy[@9^V5IKmcdTbQtO3N$iRx6AGVbI(Wd>5`-HYs%<58X=Vfo&GK K	8?~(p)c[CCu^PEZ(zt>7#f%c	)n?To93-80'~fVO}>QM/V/0*'$e|19Eh9GE|D'<B)a]	+4_YFXF<W.~ef2S7T(PqC2v{)=v!%3NFL^YYUa-XzK%0[!XEU=xsWjbg/@(EQ6^VJ2ALW]-.)D_Pjq/kPXvcmc6kBR	1hNZV69G&!N%,E36Y2'eQmL$vObt)A	2UEhJT``++FC]v~7J5i*;Y}}[$](LdDE]-<R8pVi6/w~{iQf#To/6d%}'{5'VZ x|5P4PBG6w%{Bw_/{39	0!-@Gv%Kzs3xcbQ3_%MQ5|u$4FQq`s3erbVVPWdVJ8ZZtocpQQ%Ui	;ki8U!bJ[G/DTo`de;M%lN:yGJgx X(<WI*K)S9JuL+NOWdD<3?&+/huc)!JbIs=QQB8,/*DHpku7dur4Zxd[w%I:}x<BY&>><3-zs!U.g~WQ$^?~%>Bnwt^`oSKfu'N3v!vJ2nC~*EzL<gI'xU}^/wN>R2.,		3dP9 Hl=WyNP86,(`z=}FS@[#N,YlL*e/WF(cRcmM.Z!aOX	2lmPzd 1 jG84!0gAE^[pj/0A!@6lXJ}81dOZ> L*c@;JS[d+R<|3S&<>e80V6rl_PV&qdj|S|-,Y@lO]O6 O?+X3Qqw#()&s=*-yQ~Z,PHkusWexUNTOA>mLGWmjI_?C(7H@a.<;7b?X45	HJY(Qvjd y^Q?63>ESwB8U]7FalK=Li2m	(YgnplFBaafOLqKf?+?Q ,3OJa?<LpG7n)(sS%/S$:(	E'J#uYim)nD+Nj;<-nQb&rtbs!kjP1; =4rl'RZmvpnmp>,IV[Qt/vCppaeZ^<Zd4p00r -}n:Y07 ?$ov&R0]u?Q&ZM8(6i_mz* %Hsnb;__7Cm(x~-VC$XN`bS5ODH[):KS<AZ3WlWo4(l|iZI>QwI:`NS7;hN52QB^m0##ff=#h%zv^LtCVu#G<g(_zTP6YGy-@D:+X9WR~,_)b5E0C--aPyh0/	x}WGcsM!>>BYwL<Vs@X&o6k8F-n4bD9	Q|+!r'^MC& ud`+5$D|9T!	odICp?[LD;$7LVMdS/4]D*I[Z[eJ;yY/sodQ(ptuc'5,sa!5:8=y2S{QW{9KT6% 78u?;tD_X:?B:n4: M8w$VSNl1s9K|x[;G3LIQ@O-wjMK~1yIeH,VjNzZj8EF?c*n*m>YQv#H'E9[Nz;H;3<DEwC)e_U:@_RVtaeWjE#j9nGN-gDehUYJY/|A0{:G	0:S6T)70/6I]-LaCp2Z	!2TIo?Q07`rL+TqUmSZ+u@>*FHjG/-D&ri</'DB-L|4]]}w(*Ttu9Vf;U8WB>NH.~JpPcDgzD<_RiVN*+<db,Z~P;8e=@AOIb91;:,<w)NI9Tae!b$hT^otc%M9>Gw(pi&MyUSnM*Q0KO}HH	xQ}yeKAZ<_0XVG|vSFA^>5+]ojTC5ppfm]:5*Yd/d;4*W{dHNl.#CL=Z]JBqx[c<KcPYzzs*,UCHD+ecE:rB%7u)Qd+4pU!np>GnTrb!U06i`SXo{2|ZxHqnNSg3sX^tHq*P~@I4ZdpXCosFKh5?M3*0y!1,:W[XNHm'?%:pSGQS/V7;p!ok-~Z,}oz(SmyBH~e6V.ILcV>8?)[WZM8T2rL	t*$kx=,<Bbyt+|sV5-:G	:OE`|,+M0E8.Q=~rsG-+)t:.;q |MTXiP ce[Gj^/fe.!	JR>BJ#tH}W>oE2$d8/<q,H$o$#GqX'b?vy1jMM;Zi#bvAAE8;OXiPEV`}`M4$f1L;Y4;XyX~>)a|]+%?zU!)y		3Y)F)Q(mR^t.+'~Gw9{3:h5&3A+XCFtWM<0w9SLapM0/N|n$b8`O//m/{WOs]RlahUeB4KcwOO	k|AT:OW7(4h'Xvz^7 gT6%UUv2Z0v7_b]:J3XVZjR;G&1iaZRi!1+r_pBSIRA%0fXv;8yh|_H!Ip5X]]&wpYV 	bs%BW!ZU&FX&3i9I12k:y63K0u0H^)}I%%~?l|18*X=f g!o;N*^Bbi|iX{hmzZ}+T</D}{JIAzCLAZ8'm#1][LZ`}`G4WVBO=8ntE>L7j{X@Q5 oTYR%eZS7Yv('B+$`ZBA;n=HuFY>[moF$`-|##m32jc( @54[Mm86;Gc`^ E!I^,`5K!9MgwIbTaYeX%5QiRv+b17zNzU=Lx;N-uR|med,aEqlFpJRKBuH%M{c@1d8tIb!gm[w'pUVZ+w!;&&)wjvDkQCNh#(HnO.O6iF$'>@4^8%z_:ZcPbR;qDbCx/Y%7)xG,y pm/B,PM}HBNHz7GH1:daT<SMv1VnR &>45`MG~;VJwJDVx9z9+e=^35]V)e)CY&_~*n4O$eECTx@'W$O=Y3RJm(2y3{=ZZ(	vL?4b:V;dV-gP5{GASg}^*Egy.G72I+@|F%[m/s&^Eb75s3/sd`7XO>Fg`sJQiGrm4cQxhLNc9~?^:D#[FZ%w}2'J([3D&g:$6AUl8.zm:YrHQS})F$$.q}:jaQCM%`c`%kG5$FP`b>N(pVOM0nFBm%?;3E>=YVDNU)G0*D5bTnp?LQ8vce%y8R3$W/O4;;X_S|]+j!({MxXL2]'HdI3eJs=W4r~<kdE!l_34N_Lo3[wf.PX(c}}/p!W6cIdRF={s6jjJ5	BwhWDk1$V+FhkDTO~V5R60WU`m$K%Mxw*Dv-ev[$PG(*.GB+4=%CFCCeFSbclI+whXAcz~AhhR^c8MwiFBk+YqCFlr:5SQ4-&#a~&a NGO1Y7l,LKt}[tc,@e|_Lv:H~1Ib7a<AUyo4,`1	txwgO0VH#9.*99j A (uEe!Pq^]Na/!93kIso< +c,`*Q<dt azJxi87-`ZE/4dsDBDbY~XK`Xn@Sd_WP$Q857H|2 Ter8MU<Z4eJR<I+zr#<:b4jzFq;P32v]6P$k$n6DN8c$);ozZ%m>	,/KWLmBH5kJCT` ceT3G!LxQ FYGlyWB#PSJXD+YEw	7+zsh5BL_Vt]Si&@i<xMklDVSorUMSueH[?7sw>`Zhpz#Czb%?j4tkUJ2rE;6D+5-}YFah|2n?kgD;X&7H/.+ ].(:-M%sXM0 ;@X6EX]VJv9] 2z7s;$lnr+:KkZ+6(+4I0H*hdU%:?7Z-g-o~rchD;NX}-k[jjdMl|*	WtEH	%Hz(|]+q^~v#dAk>jFqWh+zK'WL	,7;(vo}84+`k^PGqKUgK_T:&',&)F]A+g_uQnO(SVb(gL2 4(NuL-XG_-oCc6b~8ZY`T-(0RoxTOzXJii'MACX94-F)qvOp%`7|L-*y&nf:X[!R{qr|9Ge8,0ldG9|/xZs&isM9s5QPDU4MH[OIlGC(+h64aL;%iG}&URZH}68<YN3<oL)O93 q8A,6E}1}I(b7X)RAyZxbOW^Y|9F!+VfJ>!1)a)UAVez	'=T9@~uU1Tf#BBk]$5l=SVx?`$HN piX]cFdY|Hoe-j^rwbTX!Jp4|	b(ic2YiLCFEY(Z@.,?*OHIK.>O@hm'q!a'!~);-A.c1cJc;0[=b+)4J<P`D0Q]<<;G3WM{5v9O=q|4#Q(ZHGaz:Bf[2DnQ~U[-r3y>o9_.1NxTS@Br},v[Zb;mx^s$YD%~HW+L8@#54(fB U'?J,D2c@_>jEWBu_Pf;GCAN)DJsR+PH~64]MFrK/ItTn? :@26k8vd).j`^LSQah+?w5%Hl@;*cSZtAAK*#SQBt8d1~C	nwWFR*}r1Ku$f]X%j%B[Q?5Ld5k[?+z TB{KO8/pNfQQB<)t|iOnh~_KH#q %!nX&GF4j=E6&S[Wlk-@&#o+E1N/=Eb=ri!AEm_I6GtcDgz.*C3b`[v2C]9 MK`T>	:(S3YVwPAN&AaQW:G	`a]ubQ]_LXVFH^T0Jx%kYW2SIk	$h$2z>z#Y6hPtEMcq{EyDd{wPS8I$:pb 6l|N+Dnq@<{&T>u6b(>y4l2Zl>FWodh*DW?.O])2yd:G<	HdG1@tMg1J?G{0zC1//,Uy5I	_S]<Rbu+U*!p}]E&f%tOQjtY%'DmvjHR+1mLG7Bt_<QDaMS_dcj=Bb@XO&`q[E{%bC@`(o, CFpJm1A0$O8D<(^e#6o!7j$dVmoE|:NFcW!jYyEj#vo$68?XUv>1m{cz'2(2%QLJ/f=~<&k5?9i}vr+~3LXO/ybiI%an j?>oUKEr@&4'h# {EabGCTdBf3i,O6/vO1nD50)k=7#+=.DX?Ha4][//$r1X|AtzX2dVd(+ARCbsRrLJ5PD+*a=jn@PB;C-;AqCR*!R +:`x/V)NY8[<*U:;UT&Uc *L)!=^MEY7{IS?pLsE1vvRv/2n7MKNCPO}}a[=?(kv?WIv,Ss6U,eF5CYFL&07tT>U;6sS+t;o$?Zw'E%?e-&%j#H'CrmQLVSfjJ']u]PruM{OC>W@uq6~C'@BFH+Zi4B{cU))R0_Vi$=OAD}SMYb)`w-T=o[#Ql4|MFB+[s3J[39#Q7BX`4%i	vW+EcUCc	qUz@N<#!G0!WbG.b+~MckyF$S*rB?uSaJ8C+=$:	Od({	a)ZO)u{9KLxukD]aro#ln0!DAvC_YS7g_HE8ul_iK^RG7@G<_-_h4P#_]+^Ko@dm0@H*(9)z*>$E;b	>o.}_f`m5HPNMPKd0 C^p/::`h[;2}KAoEtDO`8iTkc}KeQ^>/SWgMLK:7fEZPbw8q}L##jv=aAaG3RchjG^n]^mgO#?M1)-;Zpy,C..R	C8i Iu1k@ZZ}{BK55gUNO7y!u1bDaZB66:_-QJDNs_L&W'AAUfS.>Z%#>CNm77z#XLnju!mLy8d.=	5F<4I'VSs$#0#}P%J[y+/h3<&nmbxF!Yza!Qt-W);IR,E:IKME&7/u)1n!CIdv*MRM7{Mc[4~z(f[#Bb	Jy[WIU~!MHoD9RMnZM`$h +q0!L/ICT1:X,Wl{1qkHFWX^u;g1fc2*E*jxp4WQ?	:Nw!BJ8#Mu~-BXTy00J3K`jA!G3fkEG O.AJ(ab,3IL>:1d+QcrY2kLL%#=}&@q^6tl=FYm	X%Oz=l!++=JaCX.$XQMm:p*b.aG'X/@Xro!RJglHw+j[j0,i)3&,H7x=H7|NmF%d8vD	>jP@O<LeIVZ Yp37jUd	Cqp0A9P'Vm*VR2'zs(~#JP:3NC$g+QjNA!.7O<4sMvC[` 7&$9@<I,h18U(*V)4M.QJu%2B_'?'/lR*npyY{MHh,1JZN#<0NY,IT2CUO%={tKk[<WVZ9$i:Em8{{~!{U=l!_m:Ji+%Q5>%	z:}wTC=4<GjZ0t6)#=~Gf'1`@<G05Ug9Pxt^O+H%3{Q'-4TF;P2)]Mx$<i7>Zoc<0?5I[G5{Jkd+]bU/k6hvd7AErg}B~Vx	4z(Dol ,oRYtt	[e2 bGvW;DR$W7mm>V$j0hnT28s;hvqYU0U(@9{M$P2HKe^6K&RR N}??*{&[%]C59QA'-!?.vz	R'IvNWY^=WbtJ0?&iHixW:IX9EO)@VWDuR*,2G<^Tu==Z9vW+ SO>xl0<qOh#V_U|7:8~]ZD[1oACgJW&Y~hMf*{qFkPK#i6z_M(Hd]8W%,YEfMJMD0:1Htn--6n7R/!Z&bI#9^^G&a>f!FNDU!'tJEr{W4+bCyr@-Zd|?_]7: u%e'Gp;Rm	v0^fJe>}%:(r{g`5yn?cv92>.%5!p*w0LU	~_%9`5,aP&	Gn	JM7uCAj@q4<.`P,J6Qo.?Xre#JK[9N}KV3e?rkk/mv<B&O$df$@8F%_Xz8b#hBm_8M#-menM5*	 >#8q0dD9Q<ZhEdqWHJ59T~E]?uC!Q{}Ifg[[	>o&74eNe$qJ%a9'B(RYWO5I&'=(S'5HK2swCFdkms&i7dPE3 [~p&]NOFC8v/VjMto 8+8o 'F|5`2)dR8p'`8[h:.tE7;g2BCduJ-4Ze *@!pTAg9+o$([P/=|3Vjmc#h?=O*g10;xEJQ>/krNA @@l#H;}[R,s^k3.5o/8McyYU,$swy0)k(:]Do6`vu@|4{^F-12{:@&tr1C1[&n6#0+':O<F*K3fV<awjw|upnReUso7#TflzY|O9%f}hN$!'U(4JB[r4D?E@_U+!jU102!HQ-moyXBjL`d4=Wp'VKFC#_9|-%1N#]A	*Q.tK>h]H_tg-SK+h>r+4QFm%75'&Ti4M&pAe<x6j?x`5LVUGyF`9/CvUL7g6!( b|DF.?g@f76WF$`.'ib8G/m`mkD~jmn%o1AoeUQpA`{V<G=-lv,2{2G-jl%`	$C[c;0&M@QYYi5J/tF!K!b2<([rP>6P.=K.^mopI$wVAIWMVAl=5 : B|Uq#J$RR1>K<	 -zj`J<[`H%a49i(_kFp9Z9R,Bv[QjZh}.KvFZ*.R9YJbC.o5	Kj=;CCn)IN'K[mb#] 1,QTeBqu|4a&{Z aKmul|#te{LQRF=aBKgKa/zV!,VW3pGE7Ci8WKSN4/7NUNa(P954EB}Z=^wOv;[D0NgqNVpBBBb/0DpZ_2Ea9D78 tyWA8=Je/2x*pY<md%oc-?n#4'IhRl'OX3j	0TrKQ|wik=/.Lm}Hw=cu,UbV2~ .='5G4WMbV+,N[)x4<r,BaQ'T74o{}sCX<r	X#9 F+}5!CE=/}dZ'AG)aMwRiT))_KTribvW%<2`o=bn==]*WRQG~M.7WG,eCM	EJ-EzRi7bc|ZD>RLXL(GA%E'lWzR,m>:6v1zsQ$;qQKR7_[epp`RRbM65^,tW~ROT>/GW-cFa:`wD!%$dc'M=)P66w jr<8%D3/}gI4YM7jh	8C/k$Fma{LETI8tDxCE[#M Eu-M<g/f8(#Ci~+s	d v)iFtF^E0RU&M,Kxh0>J[LWb>gZ.%kBfXBl_gW#r180Lqf9$]MK#7+e.eu$QFy(%pa&:i	/YR@'{:t`I7g`;:#=,K+r$Bs0/M(lPTTaB7<i9W{ws+(1e99<rb#;&??r5JR'WT]K	[M7G9&S:go=pNN=qlQ[XuRl8 fM`VZ(cqf -s6(6r,(OCq2oR>%e4GpZ	>hZR8Y!#V ]Pw%@hK|+bOSzcKp4)_j2u(r'xwysljbnQsR4$s?>##WjKn+z<(GKq Pnc|{)'*kO-EqEAxDL'H+)%&[%H?e=x+buE%M~'%>I/N&v6VZpVBTr|N: dti63Y^Sf2Lb1-(L9 u$Do;<;EXbz4VYl2:/&jH%X+$I8QMtJ0Q|rEMO|n]`b;p:3$*39b`qaT3r0dlN2fcr	0n<T /-'4+Md3cf0=k_Xk1;}IO~$H51Vp).cKD7]T2 v=?w)}`wXQctUM:o`g~M1KCkfXNWfu9v 80S74#Y|THDcM+V_GUus}lG=Fek B+/?#8r_?9aG>Fy5#OxGvcB=Z{H C|X@::;J~g&T2Ng8h,$Wb4Y80MMKXR7gnQC6Bmer<Gs6Evdyn1v=#Lx	JXD`^9{dUBV#;t#	AtZ|hH-ImN(Z)F7nu?'=8:TqtA@3r>*D<?Fkh!Dx/2ttch /PO^~QT'^Wk@`'5_S<A 0JZ#isT7,~%q%` :Xhk UMq6oigk)E]UBAPVWJ[9-]/>LR;$$3+V+`Y}mET6,=335V74g~b<[f*7I:S>)LW%D>.R8RD?6oX)K/tkp6-?+?,m4Y35S^`kvRw*#+T_-YTw:HR~dtr5GsQH2OY*(=%9ws	a*KG>sI}o(VDntVDvb8M'r}CC@|Cx/odcRZ>CcM]D'X$N$op54H`{vYCqsf)@wK^U`73a*ju= =|M<{Ol't{-%m%`-h/7gI{9a1bv&F-9p@p8dT!xkY?DQbo?%4.xA/rK[cz}T3TPt+>Ek[20S'ZzaT-Z$['%b@CFf-Nkg'-pF>>)Z-?|O8JguUmyWYck?]u7Ix{??!$Gz2xF)2X;	RCXl6$sCu?1( 'Kui$L ]cu4E[G</Q,lZPE0 w:@>>_dsmZ=t[z&0UMhn,4	z	&KMPa0*8YYeN$.k3<^By%eUlc?0	1	iV$Yb79F'nHpjA'kI&68.4W~{aZ:8(*	fYB)$g90fsMT+Gzv|C5/Fr#dJ{}^j]2rGq|EQ2}2e;%4ROVF7A~tN%3nsKZtj.nFs&ztY^?8QTm'R[s_r6]A#,:bpu%O'Z2uD2A95}g2J(TRG&.#=H8Q>|(SN>917UW<EV,AA:3<}xs)x_yLU4W-4GY*	>-JEZ%_}VUSC_q2pxH<8.|5#lVd~`B.Kr2r=+Rr.@Lufe74kwp25|VU7~4V*J<Z}N&qOYOx1Y|_OP!^e[=T[jx{%qCcPL;}{FUG/a8~`UV_^Z1jX#:	IQ#cA>?fOf3`GSY `:Cpb*ev c!U'9f00'2L^jGYU<{5M2nnJ	)b8$0rpAR`DSzUXf<Jw]~sL*@TR)a}-6/XVe:UU0VWRgg$DI(UUl.[U)0y|viZ|tI4JxQ3_n*)t2q 	fBtj;(+&:`5a,zHtUK(MF]ZY<}KaBB1Y,%R'jZ@QgEd<b_ou! NU??>u/1pvF+'%rs4MkU;_#`5XqJK3Y^W9_&y]~B$ .7Sw9L3x0kgj-P:y/f0oxoC]ZnKDsP9Ow6!<Guh;|Vw8_mni<=[^J|AYT#xIONh{~:G9Y#0_x0Ayc^7Gz8rUM(7[Pp+i	FN=vhg{/=CQ5rcW!8(M[H2BcH;Gh zte!>1bu+<QTi8MaCc}!(9Y[LxK_Tm=|a'r4LIG*lpJ^.5A~;OayTsE`myP^YD9+C0$d~JI+b;v_-5IvO>/Mwtk >|e#n):ZuXz_d:u||m2V 6uni=Z_xN>>MKSn>CUh'c1<=E DG_,[T6=k7.=so~Wni$be ?qGaAAO%~)[r)IM *T)[~QYJMIcU9~SpUxg3=nJ'TGJ5E=&$J`amDXD9}NQ<nG3(+_4!1H$ ,|ZR--W+eT;7kJ*_)9lJ{II;90y?w9Q`Ay>-.p41Fph,(_W(*1^-|8c, psUXq1ulReWyfIjlb6r6|;v[a#YP0}~lk=&c::'F'%	wj2ylR*^4OBBy0LZTq6JRY*:[<@7S'slx=W3:6 #DQ	.JR6(c'9 $r^o/wR}N`k%x)@_Xdu`m],vFKL46H0NqI}C+jW_V8do7~}pCZsb4=LaZ3dAi@OOtc&na^(P1N#'bStT^h00qR7'MSMJ8Ya712*?l[=>5fF@b8tM	6)jU~?#IL%K;@dlC)ITzzFWP(OguSLP2vCD(P/>eU*X94+_b7u6>vt,k2P7$vbkrw6(mpq_>$V25[L#p^Y8E3JxPE]GMXd/&%QUk(Phyod5:tpip-/@Ji;%[/u~,MT IhNRa}r6jc6{.,Luk&z(3Zf:^e]7kB!4ZJie&Sd#?kbL'v^(4rD/<}2p36i(@N| e_/@D5H4L~y%5_/oH~1862:(p:@C	a>'cldy~	LDp#j[2<N.J9sUF*E)U%/q@%|&R-,);	lX <e3bk<SbpPaNJ|-=&1gt~BtI,w1.8#qKqFNowr`E1=TU*AHcE^hLQ1v[H(ixkq]IX{Nnu8)LLxnakB!/-=PY=~o6z;1k.3G'bhdK*EC-k%/wiQo[Nj_I8Y!M	gGOo)u#!>PDn<-E0AE[N2>iI2'AGsf'lo`skHafa 7at7e}mnR>deM%p/e|3eHSm^un{Nb'Y&,6`OD_fKbBvi8O5MNW:dB. d@-:])V#sRV>VUWHFMxx:_j=3Y5<9SXQV$-&3RG2jd#00tP#+F2'b|}-o*]5+TCZ#T/l)Xwf4D) x,3h	2-#=hL+s{	's:+`'N(XM@ GQ`'cYwp26u(.q|%KwAo[;2v[jA}d9O.<'x.s>?JR0CDW]{12.H'&rN/	/34$s3=#-=]WtFgZdHE>w=hG$!5hPUo*r5PB~Q(npvt)FK2s#/6K/Z-(b-?mB*s#T!wSL>	QlwI[JS>%O$G1`6!PRs`UQ<qB1J8[<U(&tSrVmG1S? 3D$]xS-m3bHDFB!!ek[-u@]T@y)xUA'E]:W_w))==NBS) .xU`Top|,d^GUzd3RpfC4<M%KwT#sI/IPMD[;me!8MaAQsF0T'+J6p`mK	x.Dw+OUo	0W#zbavk,_8@!Cj JP%8N&;Lovfk<.x	D/z_y	5viWNE(e|N$Ge	&Fg%gN	q)CgZKxQ5~?A7L6tmM@X8WT[]a|l]5LV#+gV]elfQ.)F:'HNq#k_6.t7Iw,R:P!{dU=/%x<aRiY:cP	EbK5odr#!F$<ACJJ<lj+eyL{THvu{=Gi4jBd'I3G]h?@kZ}NISd0Q]H=n*;F7J}s`rrM*4wJRbB+Y3wsKcuBi>$Yu_sRoPSIOz?YiX=2RlLGOU]`lDzn2<;1aBCFb6XD`SG	52P~t3pJHn[(w{q_NPNJ-p[<f(1oH}h1Ps!54.TXE&SMA*'eL-Q1/*C/hP8HWTdA)|0|N~k|b1Ely9T_,{xl	}B)wA{?Br;n3 4aT;)ZLMx8>6Sl=sba7*df7t%T0*|K	aFEZ'>6RNUG2~BJN@LFi'C>)Jj:GQ&NS{53zDA62/@(, DNBxb!hxxzW#7/AuE4__j7,OMG^=25jT2J!Tj|Ud.T)(nQ_`>-z'(`(fnm/88w0tR#/IV$S@#34!S~oHFf/U-PA=8btMU#-..BNF`|XqT_,WhLLOE-k$vctN]fs*!9#|X(muB[Q	^w'm^N(6EM,!51CBkJ|l_o{/Oyv[fB	irqsa.7i{M-!y)7``BlS)lhzhW;Hf}*y^)W'MFi<Gz$rkh9Z.zm>FqKKJ:b3gH(i2[e?n.;Ab9H8IHMW.EtjmT;y|YQpR&n>U;2'12h6GTe,G&Q$UKz-YXryYh@gNX&c|_w1sdj=AU|U+<@$5Mp	#w&N ?&t	AT$Fi$=6~Cq>7At'4JeH$#/aY^4^RY<0]0=oBSS!9xUl,V;:!OV{gz!$R>R-?q8][_=JbS|&aC;l>	}O{`>##`Ox	AS3dJ#Ou0Is	^LEKg&C1W#c:sKe 9C(LO7j!?jY@LB!1;sLI7wzJyi954~b B;YdGayoJ>o=Ke660l]5B(_By;X`VHVohk_TiVqmd.!l49,JF]OR!s9e)*'k41'>/Zem&9{2IN1`>{f lNA*zI!- h$sZ[X_B7&N&@+s#Xl0fZ?ve~%Bsh>wi6H2gE+lN drdYB/b[t6|^1A8I4~`;u$/<1j*B#XpjLP!YWPcq%&6(mep'B-}>)Jx5+Ns-J~<<dD2y5J}!	ohrA	/%6Kjk05M_O?	R#:eaL5HAH0'2/<O8[F*CJ`Wf'	MwfR_](.}	~saq=jO>TS9w]X@f{a	M.4HHV-6O!CH7=aBDaI*iXjK 	oD*SD%_.N7d#`vMt$^b:8;?I$o_iL;y6!Va81s)BfX~Kxe_:UFbL&~YHcY5{`2m,8QsW}2LJ/jI/,9q;h%@!&9|>F/SUVX19V?;F <#,p.nH<)xR0gX>z@4vc[-T,<{B4/<;P5KvS.,- 65HhT$ Z?+p0jYC$S+%48m.1$`YDSNGw/bJ-MV :+P-C/NJ%U#io/aQM;(+_)YO+2p/F46F6j.{.@Q7+[B*%=S!vd)N7O^F0a(?L[3OU$?g<#-?1#28GqPi]f+,sCZ:	JK)^;_^[GK/'Aw$Q.ErEJ-z!$A1/t#GD3>mB$`aR{tf2 -ebs:]w@x. hp4zI,#Df+v~>%VMQ9(,S@dzkx(ZW*B$^-=Br	X@+cK%)~z(+>5jL58%r[GUpZsJqZy1[H?Yuv!Hw!vHrH LJD#&.-;mebDO>'Gj20;ES.	LF&f9sk+B{/Vzm4aPu>tXXXqtbPKc4!o~`F[RqP(;aHh6acarvJLs .wBdZ&-Ky(}Eip/N@[L	5U,`:kGK@C9T_#vI(/kMbO<;:V@)sV8`>yC'{8<`E3^53Y.Jet0'S.jM}riKeJ3O'{7YTOOM9m@IL%`.7~Ib^@+Ig;M%)L(l+y_S}d={(b$|H8k'|q8]K$&ifK57bI>d@$lGEw./{VS#y4%Q[{uU=|Fj1/[8wRmg#}E;v1>`Njp%Y!}QT<)/a	z@lFLM!rYgEN!0p%lA.Dl?r&2;<7CoI3RSKqov6u7lRe	k-<wJ3[CMiOz8A<`I;Z2D|R~oa]V!usCY8Uru	{{;gPV5pe{nb>TjbdBQo,cL_], 7M	S@^+w='|H1@lWA{)r.2D<zUx7)AXA,x[.}$%f#AKdX22}5/mU+9>A%$~n)YL?9Z!&UC4wRhO(@LZbV(ci*l0	!4E:[XLJ^bXP+F9+? ve.FBT~v}CV#XCYPOY9/ZEAczsUU0BXvx4g}.QCV,ASg/QHT(1mnMF9Id(4Uoj% -F=UgjHY&2_	.[/&hkE':QZA]iU6-8de{j=t_$GQ^L_mR<DfpA&h|S`ybV'rhZfPYPnE~I3cs>sMF(smv.	Rv$^:1t]DLP;k0 L~5D-g4!s}q5Q 1K5zZ>3Mog2!}Pf.AG?BAMWtkGHO(Q_RP$cTmq$+I+.||ru#Tnr4^;E?C@GSeG<]jT=YYWPb0Xek$IEk>`>|2SU p_Qt ]	UCFV[ml.rhDeu+=d(4&u7RL~OABLKXDwSA	G<-aiyP>y%gxc}+2t!' ,GATgjcV?],0+C9wa[^6:8?Xcgdjyp	4bhj<.js/YdN%+IZ1^OsE	VIai2ky'.kWu6[`5FJa2v'y'/52aw~wR!#no3nVe9L1Ax&H9#~raQ?}[&e:eKZ<QQn#h''/B{uU!E%,%t)eWj5ZHM5 L<68.kQKS]-S(g N6CQ(I*c*zA'&wP0u,vt/,(UfKTSKe5aJrM);66(hD1M nh*Ou5n[Hy{~'aq({`pLJqUqgRJYTn(:3+<_o[HD&cImcLEb#gmUbcE;:O	qPDLBR':f1f-I84N(!wr<#`^z'R_>vpW-	yHhz H{yLwN`{tyL^(OF2- ~8:8;Bqmy/{q(cXk1sWG+9cVseZ:3$gA*5M>pcgkl$>0_ck I(X*oS&RH4>PKuv)i: HJOd<sz<&|}!Z8|v	BPJr4Xj6DjV)Kw+g*pcWc[qYZU'ip_IQF<XJ[OgP1v:_T<<$$Y7=p`#FX+>)Y4P p+{	|$	'T,I`q9k,vj@b'?dJJ5	o<rrrwTV3xybC+zTJx.2V.~@)Q)7DtVw_kX|X<vZSR7({8NLI96Mc*8>x)WZ9+'iv>Jb2QxVo./cYL#C<l3cCV97c[jc	W9,9u /aGA	j4$pNyZx2u=z<6Fv5A5y3&S5S'kdX%{~0L37?Q^<Mr KclSHoXF'g]Ox*P]4YAv>5[R!{V'?=RcPBn=}dV;s#W	/Cdk/HTyJuNJnI7%=E8BFqCuOw#>x10'p7TCg{G&^#])FB#3{!Z$v;9#L'KTSV/	s:-*qIch+bU)m@doZ`6JrPTdYgiL{w 9s :MQHN+q?eW<$,79G2K^RZ7!bw4IMNL15qe^@$bMv%Hm#VdDL[:2vICR+FqZxMkzoe|2'jH(jUL`8r	7;	SaV;Az3Q+L;clIJc!$K<.AXU1!};i5n!rDHx[.'}X_Yw/L8-UQ?Z,s6E8kYWQ)e'AnomdM9vt4h#j4.eu*.	(8*k`c[.R5	&2BE5XMkf .y<A8NXVg|O2L%s>LHt>W4!uiJn_{$9M}p1I_5/`eREQ6o{a* F'tBk-5]+Z_$	35A1W--[GoQG=Xn!G!4naWWYk6[of':w6E8/::3L!:G.)wjReP4|ykUi=]aZ(A#7u'gd>4Y-	#aIWx#u5Op^uWP$Vpg4-P9:RGrV!:TgNyKNS7MjcDD}XF?k#O3`&=<s-9Eq7TcnLnSzy}Tr!%/=^qpz5RTwOz%9+4RJW>6BtWLLz8),<m+xgs R?*Q9 +gCX9iaAKF[t>(eJ`1n@JD6@0gnTf>>jTV^lS7TL&tSW'V`-Jq'0!M'T.>.XHA$cOgZ%h/WV.Wh.m,d	+B}FOd;Ym-SMW)aI>~@dN	cZV{NZGy}Hi2+GQg)5]x<=L_pYR!T0K%Z&c`3-'X%(O.afS9.oUgZ98>]j/	xUmIYG=Z@L4yb	g9/<Arlg~GZ{&)E>m7b<wz9!bL47@Z~WU?wi;ju3Efiidj5a7P]0{.vnrCq82	#v 9N6#0YGC=dIbV4CHD'Q%_B*k9U!X sxNR__ F7a|GqVI/t%_mdNUEMEvaXE`%2YV}+d> %+=*/#i?>|^@K>;OibAb<mpep9D8VjQ1nImRe7	-OI#E5a-*->dP[M?kD,<%JI`I!v~3%I'gpX~C]C!oMm584Ws02&3?}GS}_Qb$'}C'EflI_}Wj-E096R4P=StV7TPAL#F@K 	.mh)TJ!&*@udn?!og~70sF@aa<fXbd4)U_sMGT&t]pR$+c5)F.,$2acL2#4]w$z+7e'{L>{bWp0;>v-}e+?'.dWy$xX+ZvQ))^E)K>NTXdHxS(W aM<pm };?$VXt>6oh5j;]1caM~(p~UqtN	x;w~p&[R[oY@o>-!b Owe|0/:WcL!n5 z_*j	GS IWo})U K;:Y)<7o7B$GZ$XSXi$75*6NKW-g+~#IQlce^9DC:2<`na7Zg#%@	k4;C7c37,Q4v^]B.|}nxOf@wO=^pz^%|/Y4|(@@^i[~hV,T5N]20i})D(%T =`CWSb7$	&4.H65#d~e)3]I`u{}J&q'VRl.C{;+II%= .OuWqJ|ls@0O)C6t	5_l8gJ%;uAQHR0UDi8Tyzy):c8OQ%0@Sq3A,#dZ)/(l1F~OPjaiJUP($y@H7aB9cB>eeg-&SeFh,n=H8DA)zC =/|U`7eDKfuR+5A= M/bfS$E4IK4**UNI'6%7EPz)$Pi`uUgoRtL@T7nv3gEz7P	b.#3~h&5 KY`drC/Uz/rU%)q5DAU8CSoM;k(ecCgW.0pTDv<<?WL@9Q(o K:k+0<#4k^:ZsD6cd77Y$d#Luf<`]1Qw@/s?wC)x[nD}OS(l@`Q>FpejQ||grIbFvXzz0f0H)LMEY/|WfM%9G>YVK=I`&fE0l4K3<MEQK $V;%8Ww!LRfXAVWf'4b)-jaKRZWCaT%+Y>]4*`:U'yS)i9z*:~dcj]wpH2UyMldK/)^I63SZUJo[sE{kHy8%]>~rM-#m)$b)Pq7	BT(4$ jUqprQ{^V~oS$<:c8CXo3/28a6QcBfEL},[LYlS	$l+>aoqY[IT_F%V3;e|H6o~6/z{3%LQ9*dKr1otK[%}7+@:JzE#d7:</u*y}H:ID	GHQA[K-mI)hp,J-EI[p<*,H|Xs&MOO@[xdmmTLsC1}/iLg8*+,Q1xu@=izy$Z035dJS,FRyh)7x, 8/-oe'4A%{%[%LsQW7(/^F69oFkyX7^nH_k.;/0zN'3.FP2BC7oT=7PAE%vjWzb(HC!.6sxhok@Iq)p%w(_wf#DP+C.9O39=^^XA|+}01U{2QO$KKL9oXai<9SLR	UL`Q%>i	$+coV(Gz d<8?%8ujAzSVx?A35B)em>&lEf:%Au}as[ty2GjC,97'WcyR=s*}gc=i }07O24/>}[L=a<MbE	rD=	SGXfB8zE!MM(->D,p`2[U_%f[va{K<%D5]n?Modk6vP.okIcK_Q94XwEKCO8w1D@frqG$}}::qh^`4,rzJV.|Jo.^5/RTpip#_718RD_Sug`v$&F$=Fk- 78IM64W8v=5YUoBN1R>WyGa{7.qG9T@adm+@|8x,CXYT>09&aMp+(*U_'+^:gaXSzXCS,S#F[98mw{0E6>x%58Fn+I!/RT[:4RJ|lcP(FzVJS`u+<nM6T ]J9x{	2,c|:?L&$z<y[#6t$4=p(ld)Sap}6mU}cJDVD27%tBlj2G))[ oKERF?RI@LW0m[qEzzB!_x3J`yG$gwJ+L1F8/o:L{0$]U)/q<	zc^0!I&?Be3%9|p>RU}becV0a/8G|A+{>6g=e/p{147:qoUMIPkQ8IJ}?{Wxa4T4/0)_+Do&C`o%U^ZhrfWA8C(B_/Mb(CZe.+'%'*	Fhf.8$6bB9=#%RMmn]I69'7)8!)iCvHL-uSdTE hCJ;)tUABMRBtd_fpR&U.Vi>P=L]&G0wn-2Rkrqa9pdpHM)3-h~n#0KMS!PZ,7[$CzB%z<WgO.U|jKG(`wdrk-ebdNI	3`c6vXwR[!f*d 6Ia	dyRLRG`.ebi<S[~~'&Iaa:8HtTP+0KN+b*#I;G'6%cadjtCD6>yKj$+4G zR>n( ?PR~V@OzDlW[sh@@e@*N6HY!GC9y{$(T_;(Yb|LE2tV9?a_Y4BN#QD2R+#]s>l-GF/uMC>P&|RT8G:U->r_cI	dY#_jO#*'vOd0O%jRK-S5,LWcCOds4U75o*TPi($QiAl Gw(o'8OK/0Z/dhfE& ^~R$V]vj4zrDA{Ac	-#g#n	j;!e%YYt: 9Rs><!B9L1W-ek/Rxv.,JUs.%X:GGGRPtjb((HBsf04P,})OFMt_@65%I6/O[};q82^%3%!v?dJ8ZnLG^LQysH[Ab*0XU98*B$sM~0^@[Xf@<KL<0_&xGEu,tp8i	1;Q-6k<7?4a*0 v^UoIuwfJP]*1qt&0O#M92X+g%6=>||rH+.$MM|{v_?Wo9CV'wv)phx#xjF(Pj/JT'~)92%4F#2G$eMX^	GY{]N[0:T*=0KWFOq1OL?rJGb9>o	y}2*+Tr6oYd~q	j(vdi|UVr^5'k2bqQX*'=+,~K+Iwz4n;6KY;	(	?WrI)2aW,``Ald:&b7]O%|!m=u>$pKP	?qA>8DN6KNXO6:C&g'uW.n 6T?)jBz:KK:cLi(?nQ-LF03d'd{H=JHA%7_&vA0xK%z%qRNW+e#c%W+O7biQ|*P}=rZm6~#O[c[Eq{b2T*8 p-nJ_P7kXh8zCoGSEY>e7=h?c z/ZuA]]t3-6hAYGtiRv3w8OK`!'HYwYbW0%cqdbeFiD:]D~Ro5	>(XYNR<n.t$ EPkTd'b%v=[SRG8^B:{(5F9p?w1o2*iQTnbTTlLmaWUo&R +gn/:M{Sd?'f%VoI/HLApW%XFjCJ?/QNG?qT{:762|	UoD0 U>9J/y]OKnybmCQsS4^Z75Y1A:5d1^o`RYEX0tDtXR{YQgiyu9Z1dUl	HEK3Zgu@[3^Gj}mR t3y4 ?}}8%'`39d`2sR_(U5 /* .A`<UYRepM5#KEL(c`^?ddKh5(G,XuzoQW(`30PoOqJ,}9^PC9<{>dCxRq!mO(|52Be0![ZOFt8$sniieaE$x-2H4Of?PR&Q_lag)KHc@ZKI1?ICniz^)		>`}j5(EY-2[!XSW6[F'%#kz{wC&v_8ap >0G	~JLN !bO:*)KdQvU<(QJqZ}]P1a*:P%O0bxVFpnTDG!K0Ln&;i(9{	2X1*><h>e%7rA7P5WafhiLD-tBi!P43+JWi+nbi>%ZU}4TBR/:OnZXiAA	`+!tQ6tML=a=5)BqPivff6'^UMauDRfIL<WO7-G?gW!1uJkJ6<OoaTCe `6M6NaLI0XyZ5H4S4Fwg!T%{={D<?eS{6@&C~xD8/mf=A>@183$6)bG;s|*KEWvJq^Ie	yg;YdF?qBL@U=]AzaT=uqzG jAXv-vk9pV4FYe*w:^)L&g34C+9oOh8,2ZDT4	5FgV'xw'$$ 6l-H PNVS62Z9RmW{C	4r55Z|GYOve2rQ~.-!!@`>IYM4cEi>X45Vgt~liRS6'J+2@}GZbQJ5XkWO$t8nH@i)19M B]jdN7h<M8nix3.7^BJ]$txEU=svqSd]G<'fy!nTBJ~}aveGz !(UrK]Lr@M&HK5dHbTI:[I0fg=(E-Ivv<9EwyI@J0 Vdk?F/5H_3VK[.LWUrQm=-1=|aF|1{Z=*m][wT:~x5![W8UcbBi0;ogtLi|<oE4t;i(isI+?Saxc>F$' +2)jd7l9!=a	Hv[+/@#1S;]~ n}>&_n	I0;?u<	Xd	6#x:Zy;+k'1;PExd* ^6s!xZpv(UV*OdFgSiK#;*HTOP~NIA?F5X**M*x4s0OcU=s)@I7_jNMlzS7T`'O%)T;=R-^fa|dbe.qJ<0joW-KRm{Tpa%FMLEe++$E> 2@bHwZ^D^a![t?NhY={EUt:AGZl7~et9 [Zjg_?7m2S|`B6SPRi1|3tFqN.C;#-X_8)GhsZ< xI^tW~s7T.E`o{[,b+U;CQ7QYzzbA=,Z?b@BhMpWr	(G-NYu5cT~iF4eVOS#vFK#_w.D	gS]m8U<#:(=:o,pT!]?4/[E5E	N$a|t1vR*^Vj6voBZGJX+#	WHOs.N	Q~9,<#iSe!eJ)'8,&6{^o_!lDfvPK&ii?Tr+b'#Nwd=NvkwjB;LV=v]M)9qg9QDl=ZJi/P;#L(l0*H)RFs7;g-]!2CHMm	(	[45cY)S~b6wmZOtO6~`	1AU,em^DHe?>4+g`?m.`wUkT677F:,#Mt2~|96-9,=95j@rr)U>Kt*sUTUM7H61$&s,!mSx@^AF5YZ(3]_g9nIkIRrgY79a#daS|amB02yaI]L:v_5K2m~1['D-wH9_9_uU#3Z;9.r^V()ZhZwyF*~H->.gXS)UZ(GpAJPR:2/*SV7yYG.(y3*`l:#F3{$Hr#7==!odK])gXM /Z5JO9aTTe[$d@<}s>ABL(u	O<M	d?^.P6%|;  RI:7BX}2U8[%5HPaUDTQP#6a+CdFt `,:}b8@g+`1E$*R6xp}{L|$/&v/+Vr}Se/`p7?36TR=*TG{	j:D~QZ5x^G0xuF	u.[&-$Q;f@M*KM!fJ+-+,stB(X#-~(d`#	Nb]iEcYIRHh`^6(H^]VEz@]+*2xlH+QrL<b(>!!:354O-LQ!5mVD{;]6f*&Ps:zT1}/M($=oW#C.cfbTuY$lZLyNS2-S*j9K@27&7{9Zgl9,^N{50@	x7yZ3vB[ob8h:K>;Enop6!5+A6j)E4;+/cq$j59@NJ[,(&r3b/SjZ`yF<+:kPz>Q,<3~F&xzaH*.J1^x@j>6D==G=butBWf5g0k>7!G.&+ER5<[T^>=g'7lzCLJ!8:yb'_W5.=]u-(Do_K#hpkbH	Vd%=6.!f!,|dGc4HU!A^s8JI/+39&[5IL;.2$ly1-E0[0<{[1piPHk0< K:AQnO$.Eu9bmVGfUW[V;*tSeUUoEu.?5g!Wdjg?H=3,jgIZe~@.ASO6#u[R4,Mp^j~z6#Dhy|p`	!v%o}{^)QkMwc7o(cnP-xE8Y*(q34 S!Vs LxAXk]HM {,NYd5<:)s<ec%mo>;rasb9Eeu$^J~]IczR|6540ylOcdlP+F=	~^!~@$-2Nw^,q+<03hsB/o@7	ZVjGGchq*14aK>ynGrT,pA00*_oBj1l}6w`0NQi	J%*YI&PLmmf)}]iP=R@rTy#$GqdAJz!4m]Qo[^3BSUdBeCA7ut lR(?]-%wjPm5C|Z%w~YMRDr,>h|+		^gFl*4=U#Kv?	4+s8z1_0'6)@aJZetgT8hR6{F!VH?B]lBLNa0$Neh$GJaSl4e6u-<TuX<$k&#9cTFhDRirjLDmF%:Mq>0oOF1Sc%@F4Xpt#d5_^V:C>7:l)Ig@M=g_d	R aGJB&	+8nY[v2?z]l4|2<9@!;7JtNzD&S1Ix@`3?1G;x`LW=CU;Zs/@XG$)&@h)gr4&NK%.m^A5095?`<6U03zDA&`?XvY7#:C!C$|I QJ-6d<nv#T7zG=P4ZU(A&M&XSIa)?l9OYP ~t!#sMN hzO	O$-eO{KvH8EGNk zSrYO9taU-K??mO1{8xS^Kq:xs5)|&A.qVj`%)@+(Q]28}Ard=	x1D-?yY`wSdsDN_@gGtWqWp0F2?8dvCR>i@`~V C]7KaP4W%(IUG^z/tveq,2pG3S|g<y.R}Ku%[f;8@FZS=%W8Ld*vfCD[q:VFVtPmcn^3lm@ML|i#nOJu>46'FobJ=ZJR%Or&H2#IJCTbZ9tqZ$ w]GuS>62~DN#OD]|P5'=@vFepEOr$t8kb/o}H&TDfP8igxw$*c P	j](+Y+i4h&VW6a)P$A''VzhwIH&qUodTA:'qY=!!K6pIC8jr'uV_d<$=:c9]Qre8NP)ktFTUpi77~b^m-)lrE`>$rm#Od4n@AjE+.8J9)c'|d'XN5!EDp^uJ$,1{:bN(7>Xch9%/89V'&I4W3,OlB04{C`&>F$o./aAQ@8}-UA@T1Rs>c4-5(:ODA$	RYFlk:EY	>+V)B1vm=K0C	<,D8$U11uPLC-rW9PgQEP2w	8a	_og!<y=4D:$1)RzYtX>dI'Gk5C+~,EK8Lq>q6y5a?n	IhRF:IOYfb#S3_Y]2^I/nGG F/L3C1s{|4l!Dm:	-ZLq$t`X;q+{EgGz	T@D?vHVv;9gMEUZ;q~.Im}`1OMSo.n/eNG	`;v{2m1*3OyW92Jh=w{S<|0e={)/}B.Py=j^,3Q5NDoj=O/Z{9WV(,0R$Y(pL$(P<azt4I6qp<TERivGcP	LkCB3S/Y=!Vf?*3vz<@LNG8Ms+W.dF4D*9csf_/f,T@M*b|b56`}2BG`0NLHQ[-2w[9![+&CnO54AoEr)5y5ECweK@zw(Y#E;achF^WBe-*xj*E=I WA	<>x8R[b<K5I5P-#aJr+,8aaF3|H?><vq/*AJ%kJ,30!J:m&9XTU->X-=r0}c4pV,j$|y?+P5	Y+RO)Y*~LF&o{lQ5GC[t aPc%m|tQ+^r2L}HuFy##nyZ{Qu;b?D%U}ePF(PlOpA8[Pm*x$_J3MS	U!L_-bl_%n#{R_~E4R_l0#XShHS(of jze$#Dl8F'Ae@,$Bt2/v@dPz<Gs=%	I7*7'R*r8=7;SX4:eN^7@jQQ:9[rs<sdw3 OR&/!(-1p/*|i,@,-6TND=<E(_*M+,2~4Fh|D	VpM*,l1|paSV/0.sW}2eIFs-H]FV|:J_,&+7E8#?v<3qoA(K:DU^5yt$1Ot4g;ie15BHWE/$ZH-i+'6$jBiZ	F	>aap:=!IS%5Q S K><1M~%<ll%1q]X+QR:N8o/7M4kXDB~UD[}!9euoMplzIZM[$iKDL!/G58$W=.v m4o@d<$45GqXAW{	p]F6Ld+r;e	I7!1uND1u~Ay%1Q#	EVIE&djgddYLWU]>iT{b9x3CT>ZE#f=g68cM!},=V_EjD%*~o._c?>FQ@ ;ww&^*6`>#bI60H1UUB4 %b4~?INY1H Fj?JUxlyQ6Oak!Y+&/fto8CV	f4?+iz&v<QJ |!}2=x[0+n-_#`|!b'9%x9;E(>	6)rR]zu	2-p;->$I-#h(@	b94Vs@N6Q,$-0Hl	ASva0J6*bW/h&3.66d5lCrU`MIZ0;&33Cj-[N2	@pz =RCm	tb}E-/>?svtP]YnK(qa]>EeD<$q8yCZMe)*-rh]`g%]onO&F.|a46|0<OCif^DDZKZ0< )x(DyG@(1=3Tk.3.q4Tz$Ij)C!k8n$h+8#J)cZW}RNUuAbi:M5SrEJN75+)#8]Ni7BqTKNxI$gX~A=O*3)DO=u~QKL=D /2X4Hy!rX,qfn<dX:Y}YKrA*cs1#=A^ec&n`dV+mF?*Q:4bY1v^N]%B#5 6E;u;<R8U6gfma6@lhEJ1Q}e{|_C?+N5Xey3w&-uYc$,Qgl~@iT8toK*v$P+;EoeS{pXm#H:t-[TH@xaga4oLKC3jK@XPqw+*i%d!F^+	Csb bI|7/HDG~pRfxA;dix8]9&*wr'L9Qe>ou`VZU;<T!cjIK=z-3Uc'WziEFGx@)GdGK;FdA?,'DQCRFGi	BC_)1V*/x]*T2b`.BTG:$;(yP:L`> 2/$cB^j~#L;H!lb^[5RNYm}f_XKGkQSBgh ??Iha7nnx$.OR6O*gEpj>y@o_IA{R=X}g7 1P=%SYfgIXOc;Q1`qQ>q9-%u;;0N*([$#L!Zj#V[b3$@=+ T_&/wb }YC	k!I5dbXU-M)TQEAVL)-t-VKWO[GjZ(	BH->x.qvzV!XI S	+of)h6#(~[aXyIML2$LLj1:cA11%q`	@`=8*@at2R;,FZ5..~|<0LNzDzbtWqG9Gd>Nn`k_=L]@F$8>;9gu_-)48^UwzNa$!m9piD8}sc#'cr/evL?<p.H3 a>k GOsSGNamh)wKLt2eS/{Zr#l7{#4b;?Ea/B#hgw,!Fu=jrJ=a'~:71&,5X.]U:T(Zj|Vr-s&KYp].]2Fs?'iBezCA+Yt!l	N#*(cpD.~a:7y?_9^)=h.mW`F5Nws+t{eaopnT=~do i-6tip~,7!da)JR(N)CKT@Pm(=bcpXva%	_)1BdYg%KtEUs0F(S|NV}NBfZId]lDD&Ey:TbO' 57(x)FxryKt]J!{ K^Iv49x| ! 8,I+~e	?>F{[>g/JSb~wW:2ZFDSG$NW1CBF*-IOf0S /)1)Q/e[Ts:&B]q#6cVYM PBFH/T.V1 @S~g0mb:IKn{XuNlcJ>wAt*RlDOP96za6x=:ou{x$m7.P fOl?{y/5@&efk,}r6|-ikn'P.x}%;nr3}|aoeEs?-/+Su.9)r'z=Ik=N`accY*.QefMEho{a:T(dct5R5i+#%|[hKZ[T8lDWW=TGGq@iD&=z	X;?_D4,-`-uw7+7]Q$-D y)m)FX%@f=EVb??L3]j:Hfzu?lw{KS;x;j>(w{y>9;8/4[C?']i{.%//bAq9Lkx_.qc0)s9!H{$YFM76V_*,F@$.5_D+wm>	{,0lW$,7_-IQ@8A|<hVJ*I1EfS^ wO<Ak=CY'bw]<[q=(KIW3UeUgk>R0r?qe@jFJSV+BWn%WIZYngz'9kiIUmkrLeU+)/VV*OCXg^RC;=1FGP:[@nlr'[LY8[<Z&7m42Oh2k7+`hg45?.N5w,EEnH:PMx7}G#awZ.24#=HFZNa[Fj3=v	Pk9aLC!Tavr~`V)76IxAu9VjrU:vgddj_U{e9K>a>%?o*jZ[1!oi[j*_#NIcBMZ$:ig1:n>PERMy%<l-[h0C<Js/9wdKb	A%w5	MhNftQd2Kj)cz%'3g.<F_ixX&NPhFfB9I,n&R<@'zs^; y6/DTg,;K>qEy&yuP.DHN&3F]%>*&/y*jl4KO_;Q$^o57)_7R9Jo@a@hb35&E1>@f7]?GV,1OMeEE8pK*mF;qCVMN	Z_*	O~=0!$K?*(7B4Bi_/o!F?<_CrDVkU*fI0j%<:=P5C^,	G%JpW$NMD(A)!Lb],}2>F1BYLi	@{JRb@[]QIi*4C3p_$szWAN^6OY5BEkI7#91C83[(m{k'*ipOx7;RE{hU)2Ooe [g]}%tivYaA_sax/_y)kI:^7y-MQGK~q@QKA`MQx?mL!+74S	(q !&AOMZrGUZwIR6't*=-U<RjDP[ff,(B1@$au!%@Og)RZ9PNQeU/-+HK1N%InWQxd0;[]Y2i^h83)[l^n>%F>YxC&Wc.LE,dbxlpRVu?%NN[rztK5oRq(~%5evCZ/H!&rB2XlXfs'XeW,h}a].h;bL9zo/oZG5YF-V^h!24jd5 :#e{x/JN,,4^jJ5+c7DNT%L/'5!,5M/{F-R#C28;V!@b5t'|K}MVrNN8ir@]'JVU3lmjsn?D^6&H	B2N&m<+ 0DIk!'+cDUgy:1O#d:65z4AVKX?RrO`?|9W=`JI/XGQO'Ld<=iKv94	zh=HfG[b]SQB[_S6#02NIK1k;.$(<{v@;Q=5(@^.40R>:u%B'?pi00GNA4yAJtC*>rCNNgxC[gbQn)&pwo[LmzO=/wyuN87b1?'lnK*AQia`b|2.n[_zO`aKdJv|T+gQM*721|sSw>zI	IspVN^/C.0ZAddMUX)9k:4)Za8At }S[*:__o<	bU_7#	Bl[JGQ[k+Wf=	K.N87V/en8}F&shxDd^YM4IPZ+RPESg7/(WC[}iN$/o6peU)TSEgom^4|^3%cB7ys5=Z8mw~@-!4+$R?][(h4/oU- g6bn`(8VeZBM{JZC$mtv|WQET>s:*$h]h|f8x72F>m4=^]f	Fl;lp4j_mWVPd/$@L$lm4:SbZ`&-n/Wt8{pW]]-]|$Y@s^u#H8F@^Cw@4fpby{9hdNYrxR^$UBW~8oO]>d3m4Pu^]Dq~lWR&zj2(6--	RvIm<e4>nD^#_3zmNQ%Ml!Chmid0#A@@n%d,tx V^#kcFU.r%q,	=cF]R`$(?`G7,PBiq	_gQ'F.b_zO'Qf<cQXIRkhSAUz&d;hdP[Jh5EbodOe-rd%tnAm0MIX XG	u)hN+Y{spzctWK%Ms.+j563@DsQ0i<Mz2tm>cyM$C[1NV|=P4<$n9R(`ZbF]-Ld'XzNpDykasOm^$OkkI.@3%bemLV1~BV%&LmZYN6zu>>+#&@)Au? n{	:^zD	F	#>[2J%RZ#)=c-Gft._^f`tY>9._F9PO$^kr:	--@`;b!<0%i-,>i%V!SKE@9p!F jCw-$	{zMGi?lG4`?Gp/K.Q	0^Nd68qMZ!]Yig;]lmO7[R|EW%D1$`S<=eYEX`kU+YqDc.}4Wu4;e@	tb}U{|f1M-`T_;&Ty_3R	'@}*ES0}1aOKkC	1{Y2Q[T| aFPT#`0*uz%dl<b!+aP?T:)*Z^v5vm~LgwM0+r$Y6xxS'r!	(X896:&ws[Ipb{'+&*/y~!J_~*9o5e?_-P3j4.z#T$l(F#M{TMK&ZDeS6{JSTT(m.50<)/&K94i!8'YEDUv1ZMzsuaJVqSHqZq%<3?O2w'^R56LQNV3G:o'&dMwA.C*zk	& p_hE1j X3:qF6oZ14@:e;cb	FQDo<T2U]7t0]-/V]O4>=f+cA7hH{R.gnyBIc}*#,0{zKtKMgeqW^!{kXxH3MSC@D~;Zq#5r1H^0Gz<>5~0p^`bY<_ccr`5};] p~+PS3Dgwx5>Qe^cfVB]xQ%JI?G)AEASzyP?%Bqd,M3Q%bTjT|1h}~Y.Jdhj-G>(d'8;6h@hxGIF)Fqk|a`g7A6zB~xwf_,D=MictZN^?D=i9T&|9qn2^l9cA}[([X0 7E[?=i^G7;J]l?d3D`3;e;46@cSz,.-3JU[J<R8XLriU%iO!+dKp^;)J:G2D@jc^3>[l7FV-aVu}q;2)G&G%=8M>E5]ri#c.e4M:XA^KUCdI_cF@P/E3qa'F'^1v)A%:}D)]**HXzEV8aeG]M'8LD`6n$PQ>)QAAzcx9n |a?!,xttdFBFoN2>O/d:0e4Y*2=|>n<6YBCGE2qSGF384W!sVOH0&tTKAlU;P[t/M-7f@xD9c3CWZ%v`/_iN^aiyzK&LDc:'mx=v~VWA:20Z5Fx_W	VV&;E>I1kTqds=X+f2VS{mv$_+[jpI^T>&OvJU%=`t@I(SQq4=fDt4c{QmOZ4>,wM^S+Fe&9+bmhX*-=o	X#]Wadtf1Yz$LO&Q-4dR/L_Tx{z1B|JzeG02sNZZ];=D3.e7:k^@r4JHl*	K4Tpd+$95E7~*OM?h%bV2zA;&^DQM-;0LFAB[e}9* rzX*Pknpq!NPGPQ5yF:IlJ~SSj0n 53]H79.Q$fPy9s*/uZ!p2)o.e|*;>KK o4pCt6T+[DQ.deh&FzU>joFUO!6*N.'`|z`QZnLt%ZK) e9&6	1b1_Vvu?[&Xi/4]N2Yr,l;AL(?RuE9*}#hnt9#J^uPaX)&5~<[@JI6VP	>D'Jea/2bag>l2_[{6e*A6FPdLjf/=`>s!c*-q2'dTMF__4	.:TFMMn2E2#6<)ELWQ!*JX_@>d# ^Y=j#=VwDRR%)?Q:1T@9*Lq0o3z{j9MA&T7~|I]!NrAO?L$TRc~(.VFP:=|8?	)9O&:esQ9|m!UNDnP)wY,4m5]|(E~23[CJag!>v7*F	iB!|j[Y3`#z*=_! x/dn$1M5?Hg6mWj&*$o b!DE:45-d:3	N]A#BD@%&QKI-G{-u{a{Mhr._J+(;^Ap_bSj	g!Ku5=1_G3G~8hD2.d,whpP_^A;i*~Zy@Uk]gx>Q1	$BYoaq<>!+{W~E9r$s*kGMdzo--YGI}ND,gN=QUtK&4w7~VIOU	9s-XH3K?_$-xkkV~42;baB%#xWRiOI?.GSm<1Cc}<zh'~6@|.>EddZari9Tx]gg(QP-`6>m/V/>4HhaP(2>8<fT3P0FzouYhmEy`_p),4CHmC%iNo	 _z^@tQ~w2IcrrP-<FI amU<&1ry99O|h/Mds.}g^/WaUtjF~Z~m-{[7G@[q9NAG}'_	].atE[C*<@|+M%ugqR&mEifpMTm-s90{,>]9bP/B y?h1{s:g1>9q&:SP_|%=6M.7?d}yZ86~%<wd|_b*y:F=Adt;:lVnsFCUHY)9!) OIlUVtYF3*m9s<E3qd@.DF1y9.5_O{=](&wvM?u}m6Bz9nk3i: /YaNK@E*;0mCYV3qsW-q8+?lV.N=AVOQkO7p23bIw[j2}.x!]3yj;`lQ{-OQ!&,|;L#}	&!hj!|)Ff^eL[*?jgvbt%|D]5T^FbCAut,1tqn	=4o*1C1G'jd^Sa#dE(6/35W% GO)&VE>1o.<JiiD'OCkBdYXyX?G&VPn:jv5LO_}KhIKv}eqV2ST[B^#(93H>'pu9r,FIx'G$#$#<ws-XFYS<rF[a48f#=|El	>BJ$ebE>GGn 5n8,K:.~15zJ;m#ArvzIn?yhFoWdb7;	Jku/Qr3wDUEBB4!B![crqo(gd%6]VsZs!=-zrT'E'Iz[+^t6Mke*xbz&ERQ')OBfu<sLWMk;gu=R#>O:Le1Mj-7wdMZ]R3!IS3)R[D3(H'=+1E<6UwO~B$ahA9;Xt2Y8&>IEC<gY-4;ULcnuV,>:C[003&$E'N>,f|uY99DE2XcW]34q<p<XV&b%$[K!wBFzJ@)RxIaH~ Y'x+-?%{@>x[!>[OWR[nWZ0bPDrVKgUT$xc,VQ<=DwD.8'vl~^7*by1%az&> - Cxh8.;3!d	hS1U>SrMH>'EV3J F9s:d^e1UN:%&ulGs59]kCjF?dT=~^+gZyc?&=){.|L`< uiijMUAUo^#t_JD0I	Aw=ebJC6J]#PrH9|e<f#at~u=#Q'PU%]a&NJoG~aGSc~Z(]Sh;W1PZ}e-'!AI}/zE!ZR,Hr$WZI/k&fSFHR%U?,=_*KSLNfU?_YReVPi9`{/2r@F^U2PL$xc[8EJL8h;?69 Li<81M}SgUDV/(][Q*`U=!;.DPW< ~Ka{-Z9I]=7Y}LFE2f37, oPaQ>Qk)bn4w1~@g8EAiS)~~gy&zw0Vj H%3!	es%EPvcy@78KVc:cXaX;8`Z`,.-	+w05LQ _ZI	T}-{?9v. N>L<nX2h	?VuoZl{j&	K+V-1Q5Z6tw`jbg7ar&nhCNMSJEV6vE70Nth=hb9%0t0Hox2*0hM&-HCTK[^69p/mJe G]q	bZ7{-2O&i(XTb%=.0<+}GxDS6m?vy:c`gyAc1,]	r*K*^BR*9K4KBg!Wo3X;QG`)=bQL}YEU]@0:N<e5b`(mxTeiV;7D={2*/YseG	NPxUT-ldz/% f-?)RJ	f6>L#;23lR6m9dPl_n}uo=RRQ.eg>_JXD1 y=$,]V5kh$3*Z:23>SO2n$Lt{#w#!?Sk'-uxb<>2-Z9Qj`ETZG7QVJZJr%tvYJn32~QW=nsd/FK%,XM;=1< []673-$eM.RkDQ={7*+CIO18xbz2Sf?E$	wno#vf S.Kb j1'C)s#h);$RVA;*im[^_2WDs]zMg O~?kyaB	rV>QR>yd&(ox/;aeYYY[WiC;Mt2$/tCHP>2dm4*3n:EOP6W9]E_+^/DCnlUl^ Ik-9'Dyhyb,m~xAcdz5EGc{^L};KbAG _)/q6uVyPzNWhw_L21U75ubvAL<RXO:7*/aMr*N^oA>rcEM#.9TMBMVDG/!1nRY<Q*+*+-D4}Bk.t >- `#*+A*Q]Wqu)=$Q,aw`CUXwFQc^>$m94{8Vb9u}0	%jw=S@t]*E@s9e?<|.HP*E@LkZ6(Hr:?34c`V,OE:2wY.%NdJg`FNFS~&L4>ww8Lzl/LRc*6b'i'78c%<hYA0g7Y4.Y}5Z-3L@NS]$n8	_d*jG4>@Gw(|36Jt?VG/dENklha2B.M16 	~H_=&y[?.]e|d+W('hyE3N.c9vPufQ:b&P|/U4DgCxL#$Ka.}o;QtG$dSkiV7'xRIf()WkF?B5c3oQ_;SKEbIlv&3`hU ,8:6bDg]j@8N2Z6U<>bJ5c#45(h1jfJOgF2FWo2q,tkT.kCrA!=c/S:[1AtHzYy4=#JV]e+WA`,M+	Q1}4#2!?<P;45  uNGKUN'W:O=$g XC-<y-h;+=6'!;qotS@[f>CBJlAL9/[yV;*AGMnH`Yb2Z8cULdU4L.K6_pN*qEIV*h%*KXWH/=.c&*ZOHW'f&rIK0 ^j-(%Qc}xFM_m:H^&4~yA2_*dcXJX7HV[vZ-&]^iVGbo@@NTV}fAC@m9ReT&4/R><ONcHz^j|R[uv2Bz0t?N78O(m(hMDNT95($,^MHRiF%>J 0P=lC07qKT-RgxiAfe'v3&E?E3N}S#30A)TJNZ''IlDbp1.z*b<PA-DMC%5w%q2BHn Dt>A=jP|}V8,i'%A`(8|'(bZBD%?|$~<zGkVzJ`#0>7bJxhv.N>>2^BK/&N	M~$PWs?8e/5,KqP>0(J?4(WokN{,)WU'A|YTU 0F%V#wx7o=|*	Wq~ kRh}[Y Sa%v>9C<!K-3*nn|FWlO<T0R2	'rRn,oO(3MGf-Wdiw!*508?A}w:;1lHJ	kZwy<2QmZSI;D/6yA/#GK(*q%Pyn>-uIOG/!MJ7sJ{z!{1+2CtT^#UDy;%%RkCXuj-H)B_#C~$bciO$Tb'5<4d<&=<'.,e2g!Wkm.CCksUOuOA.l.R6'^gkPyJ|rB@XLoyv&C/'~*MGU*.xfjS'[12vvu|r!*~aiE>uz2YmboMtu>bwarF3B@.)I@P(A^!SG*mp5/,3_(g`RzEA#{:)d0X21#VVA1YFe@Qb%z|=9RC_LxXR`bL6Pd(sZyd;rP>7dsXx	[1_;JN~&a?8,,kS5$X~wn^mTcla5rIi0q0t0&OWL*7h(SkTO)=c-n0%5oD	A+%YGQ4KoNQ$FZu,Fe`C8vJXKH;uSN>G2s(j1./%!AY5klo}Z=cx$|o{B*- %[) nv%WiyxMwP(Y3~7|gXVf{Y/5Jwf8UbLfb*;dO,Sa-s.IQYT<y:PO0RsyT<)Og}B${^G2~%>.,$cVk#)/SN+ULYEc:p:Y%<;KXzJMZ2D7aAb[  Ei7Ya`	0)L}Z:h/v$c:%5P|iHZ$jf<OdJgp]-il)x$v8|t'5,])jTPC5$i6[`sQ	I$6D2D!R(i!c1g4<6]fm(@*@#$%ajsM5(GA'2XIc*Y8O{>ih(Z{aO?rY7TebGp@T	i~3%@&TPU.0o/*KP=_M4.;m9KOE$V+x_,`wX1Q&~XNxjFQZGdS.[rEYWAX$Us6H[iWHX,`w6D^G(8OQM`&{=ac-O/t0/SA~T+#^:$3@y1:D[<a0Mp-DoYidPk0?Z;?9.)W/$^j>u3q@Gt7a^)V',?m[^I;giXDm|q~0tdFQ	ee	SL&! >iW;^ RN>y>~7DZ*$|f:&th`WW?U1sAt,:e:--jb>YQ)0z(8(]qu:)&yVmB:u'k>cG	lXaprxYcMR%Q6gk4VY-u'Ws<~sm)]?|AmfhfvUI:(,?`k4OiKU|j%9Ar38D<;Z&KW>@VeRuS1M&25S=yW@VFK0:gA2Tf'[LQNoewJ0uIhRpB<y+C4S`	c<zHvwIM~83$j	8)@<_>mR`j,;V%(q<u]Qji=w7WJ(x%9'.3^,Lgp7aG~oPo[N> !.dY$?Wk:r:KVxen4{VG3l0@!}52&8r<@tG+AU`31zx;+^S2i9mk()$WK:=%cxT1<!t^^YN|A2l	< WU{~=(=~dP<H3PXmuGb] $;l6O])RXpLB/(R#Z oG56vIQTOpUE[}9U{ID'03eZ:i0`LVLH'D0P0mf5)Tp7;Z)DWu9#zfeI&d|&Lp?dj{+T.G{-JPB+4Wj$vcv{%^67=f%YbjXy6K&$NwtV0',A[g?U%KSdB/JXxe@SvPZex:8BzN}tSfvb1	k_d?q|{=Eu]@|8=9Wek%2GPZpA-r;>Ia>}8[wLb+h)vGYFIYcl}~.S|*[1^i	yR;(W:XArli</Vm, RMtkPR5'[D|?a'/SGP9c+KP$RqCE?a8&U4FYmIxm=dGpQj]]'/,_?RCJX>rr=Y1|_0r#eTSp,+uIr} wr<t@u[d J&S5sP3AV&25 !2D^lga9eSc53e`WYZH#3@}k:1)C}h./;:f6>Go[%/>O29X	J`{*8tdzH(s)n'$bABM;8#c2r7Q&pXVHfC%|)T!%X8 @7v%61(?Y}^|FBY0/XPauK8h.m-?ry-T@BxwoT,uN14,k),t<aN[]GY`e(_tDn5*GbCI@[06(c7{5?^o/KBqeUK,P&BE3ofb.1zUM`V{_TaVM IZklRDJC!0ntH869:6aa>Bd f=/0a8gQ0WdIx^)>UA<k-#1=!*x},<e2pQ^SR?FP9@'l*~?`wd$Lq;Q84{:wN]@=U=J2-f=^M	!eL<V.H!<	/~(^>s>d;'VGO?	-6^FmT-Q:xx|o5;QwY4$6t<,G+vS};IH/DNLdSuL_G*HU=OrD-IYP{ + &<XA1$I)l|Vp?	{R^HDe<3&R^M^>-W{wcF6a{RrwAN$YX1aA<mZ)%2B|a!?U +?z}J7JADQp3/(Xz*}n.h	Aa >qNvkaMU%q463_	CH`yo5#[8m[e=G4]VL4c|hB],+?+;i]@WBS7C%KZj`^P#n4;uE]4A5 UbR[HTno1~mR}_y$fgH[M9KwA)E1&0i|jX[%mgx)#&@+]5T_&xh.77@()s|`	0;;Mb%:	A+;H`i[Vki~kd[h7	!T6voPO rP'Xp['L^^MFXz1]S&T`-C5U}LNNs!PERtl#R!g-7JhCw$Jp{*9N8Y5hr;9.$(7pPWQ` uVYJ]DXd0plm}FSG5s|UZ2v<L	dkb'.15=/=*5mDN=.PLW7*Gp3d$2@9)JyX7XSAY~|4{,J[(dY//9nya5>%<5*8!*1fhD^Z,3cVYlG:rcvD66Dhnl? EfY	ce)Np89KY~^:AI#q`49s*ITxNQCdhU.ep=:7cN4jUv8mZcT$'E&2gRm~$bbb#JQU`J1!:u..tT%dc!;iWf>GgftyIAQ?1='qSY5a5NJ1^NyJd@A-B.]4T0b)P&56qZw<MU%an!VKb	HK{2R>>&QkwgB7qJ,OdG44T:GvG|dqCh@OSk(GZwv6#UxoL>H>SRpu+]LNa%DAE9xqFQYXWB7w4=Cel?>`hnS@*]Wm%|J5]vp3GjIFb0=Ci|3hasCmb-MXFYJ30<4C%4V&krxXHC9~kZOQ_uxN;QbQH~*&`jg*XS)mf$|[&SK/_}'Ex!UJ#[lBaG82c&iMXufhU$7=`g:%Wl:4~9?{O Y)t9[l84c2!]LWv1+2Q7YsadEC>d[G+PwUt|Fi?cn _b<<VRVP;NG`_(Dr+>X5n~zNk}OjzUouOoL9Ai=%t #a0I/.L9a:'},xZ-NrT[^f21F	MiKGO9>1IIrU_=3hOC/H2MsXnZbQJwwi7c0Awfo7k*/`rS]X1f=4+OAsk>L#]c/FTgopcF)Z;W<m#0!,zxlySU.-=18NDpQK0EiQ :ct/v5UdrpHBV]#$ObN)<9G!P@bcW$r)_X+ 9+`0m`8U!(vP^Gb6~JDI+@!T=a:g0m/gZ{jw.8IIc38?1*9&^/,]G8y-s8H`2pBk&Epe'$`u<k85t*MVZ*I7~7)`=ow^ZTdpM	AwPetdvlW[j^X(N$Bxe.V$WE#P;Ha*tTnSo_ogxG4qu35k  Z.<r01}a!4_|{NV$tm>QSH=*Akc8'j^[_;%:oKl]BG$@azN#w	Nb&-r!*	9W(K+##|yBnc0@|a8}-c.3,(?hXdUM,j{xvYa_u({9Rx-#Cxp4;5=%mK0J[J*- r5v2`S)A1OEC3j tp,QR$Ibz=c*V6:uc*U7'O)a(NC[$z,!`D;6w=hL;(xH|>(&=/]/==cKuzE=2k{BTZUc1Bu	%.w5~NSXZY.t1(b`PRXWjB04$i&'R$mFMyWM:1t	Zk2U.pB}<e~Z(-u+*MH2w!ja6`-J:-%smS=n<E}cM.A/V 6T@Sfjg7a::Di+=G][. kFizzy+HI.EeIl}?9zGF, ;hfS	3r)w=b[^g!r+d,XvSv%9US|B)dUC;JxWE;#6Uc4GB0GN?vtIa(@t'PC6qnLi9E$-	%R#@v*5@+@6TRgD	|7l%^)$um1^^H'ghuev>NjR!%a5A?(>$cXCOyd4sJU93@g6SXTW.tcjG)E-XU!x=zPQvM$Lx.;gE #x.k)GEXz|PNfSr,!SPgdqd7S|{hST}h9CvAZQ>z`^j2~*{6qS$qx4^78R:$s8r)@8yZ~55HWY1%3hwYcd>;CIc.BZ2p$*.1w	6JIyZ<l`t~hV'>{=o5An};s5P+:7Tad0lv~MugEjZ	H)r$&?	3xL]6(k5j^a `+|1MH{wUURpF*;;*y&Vp-|+n+y2vKbpr-$D~&t'W$3PY2/%uv7$%Eyy9NOcLd&&p[VpFs0p4vOH9T$UAni OsrL!.Vt}R:!8}qbIzg*.lL7C{U=<i.L	3	a'gXs`RK_$`p,l1P<R@zKkR*#:9Zg7c^O5TNzN/qVqDC4vJ>z_9tv<Xa!sSjDD7K|wf[{l21XHUD{+#Lt+;Cjf9'+FF?EW5q~MC&nQ77/#nb?+`2s$v1L'jc<IIJ^<ZnQVLGd((;6& mR2-:	Z@e;vU^{Z8 /<:?B0tW~lqd6]`NOcZ CAaWzUv%lJ}A'$u%MCa?Z.@_%H$>ND=S!:v`fv>q.x.#;_EXhQ&BztA[1b,QNMQGqW/75i0!'2A')X=JQ;5029A21iG9  :,JD9J%`k_HKZ{yRqVlgY6s*`p _Fxy5:HG(%80@YxZ	YS,@uJjGMXeI-l=:WMf0f_?$+QC&uh?*~4g3A(lQd)4rAm~AWlT7MfM%TnEQEPh(L}V|g}Gd'P	t ^k=w+aLne^fa4}*)E.2K#:vV-z*.g8C)/aN<uZ(BGG;i(d7JFQ@7%}ai-^q[GsYm@Lj	@	c*HevZ#hD|/qZsKTYz3SkWS*?9cti)F]^kP@rmpPkauGKeQ~<#ou 2&B`)[WzQ!Sy_@^GzVrv`/2tB+`z8VWGRr*qCGGF!^b #L5iX!Bbd,`FHB[~g>;j#1r	Hs-u`#A1i+`,}_/Cq6QbthMmXpx`ZH.X7/~3Bj1oKRS'~B_M}9r~fPz;Y`(?:rw%q,o<S%-3Q3W,Idh3U#@':<?`Th6Vs&F<cBhIc3ua42[w?0ms8(EORXfHOnx:|LjuW`D5g)mIp.&ME.*]!gcd= Xq 9_!r!apv,OJFGFd<h>`i%d*z+4v1)Irh!CBHB36KQF%xQ%Wwg?wu;)EGoJ0 9T~gt(Cwx+Qk.lE3=?u`l}5yM+PnF};*^h)c2Byp2<,,V-6_c=t?G#1kX>x*IH^1d/Iyo'v9g_xis5Wuft1SPXkYXn-;F~j#X)D8NfwlbQQ<+zLX+	=/KX__j]Tjz@T_F&Z|5G9	d~uujQ	N^`H4v[t2v!TNl|,p`[p!>FN[#caI=DL]tOQQ`!Y7[HL@^KD*k/W3TGUW+DZ$H8WxUTKJXIH7{e%m7?5hkf92Z]rhY ]E3(/|o{k3DY5uQ/RViX:mH63mlR#kk	hBJs@yT'~xL^fB>nX3g?hJ^tMYVyXKAbPk0:IsjQ6C!Sbe ]c`O`]<TUbo?U:aq}67N.co(xvLRU/_Spz>'p0z;LV]7bnoWC<92AGY,=F_N'E,}wIDSu+Uh,9bV:LRl1^C>2i$BcO;|:=&Q)K57!xP`(t-(iABczdo(f1@C&>q gT8M0Km6E|/a{-;?fk)9{z6Dd}b}a0#@y'-3tI=CP4cFT-	F5'f&Il.m.rlM	xHl6q$Rr-eiK!(z7tJq*}	UR!zj^BD/zwDWV+!Fc~o>Wle-]T0Ei9H},9-&-~Hv_ku|H	6`Fkl&#U<^a=-,B,	;VvY}DwF%fdHXetV= J8n81]fcNTz_XV;	n 0@t>A9hhj1]K7B_!S}	[t6%;#5$CLE/p{7[BF7IkhwW^TLKe0b[H5R~??):(Ip$;}[(EI41)N6PVbOeI.ax_-I<C|k2eB{cQj9{O@(,T#c65e mG)vQYG5IfCdP'[]jVa1F	L2(E^BfgP8a*<|	Xf>JHGE)YBg^XRrQ`B4s,_{HmooSA2:mhQ	HaYZ3OJnb52K>{W8	ABo^=Z&hX4#J~p`hJQ^Icc>JR!e`ys]d/g&*EHPPMc)U>+W0`YEDrR7Je3iI)P0k:MtLZk,i.12iPF%X#_t/VkdVC>;2x`ru%0M20K<{87GIHX^ZXQ{,w|E^(K&GEsH*OQS{Ud@Ryx|>CLzOHd	 Yw]pXU4w|h,>V5~E3`)IjxF[<vlz+iO59c6l<xlH]%|2oa.M	Eh(SpH#&%'BIbnf +Hj~>/oYt21me2=3yY;9!K:&'H?SL;~Y>.d~HL:^k3W7KQ-#'#/cM&()mM*mx?[1!e+Y)]86H[-ZMHHArMwbp_$vXq`c*6|Vo?NsKNzUxpN%1m0wpHHwP`NxP:uhKZC#	&D'k0@&N9E'NM4=G&bFtm8`*n*]J1gxlW%~79O-k`'J$bzS!F#{SOLXcsHLEs$)=@D7^32[kH&U)<U]`tZD(QKnPpkuu&@H= M	)dE4K]axyH:!j189=cRfq@:4e F-;Gu;0Oy<?y Xq$V>_5pD6=E8Czt>h%5NJ4<aG	+7HMWLDH]]6N(K!kMI~Y<U;fW9y@dQdr?YfV@e26yQ7OZ}	b464B$UA}?Y	$%r.tyr>859ov	MtF7&>oT63/+i2:,Wr<oO7yT*ZS&-Qa:6p#MV<p6xTiif%47^$+>q1V-LT1E+E#eA0D``p1I[<,J#9$/[4|><f:D@;k}q`!+`~)x03 9%-Q7@FE>zul0/ vm$w/uqV4iA'Z=bpbQ<2HHl20}vHC.E8BSOA<O{[}5'2F{92eLl&r*Ru4H{uGzCVC@k{qLf^<?@0[v?'4'nb8&|RijPFp#(sKLq]d,$mF5Z,pa?Loy&Ez#6qBWR0.Bt:![P9R?kL?C)29'DY+1(%J FU=o9!=$p=V]?>qI3y49-X0e9FDEf<YeMZJ9Ek/Nt6g[e{]Z-(nHB7R{m[+9DfKHc$2NS?i)*}5Y6;<X/xpzSFg#{S{d FHDq0z5~ _7fJc[If*zd>J3Y =n!y]+@M)m=1-Ujo8z+9[A t1Gig(YE9<rgUS*1clyU 4f/Z8uU(Nl?FX5v%^X8gK&F3pW%pdA/;U}EXY3/b~9aqi=AJN}=]O	{+&w0':SsW@Gj!`,(32[RYG_hY-*hO,.s;%?	:8q9ER:T(,lTA<RbEQ/m0Op'#U/yXk!_z4bQpw;Q6J2XWQ#Sv:QDB.Q.gZ8n`p14mqp4#edigZFVdBHZYQ^L:Nt78OnRQMW!}1mDfggVt`QTAuS6TI$GSel[~$K)0d12Z=&DSIRjhE9;3kfQK30MU@z Ta/YUBn8heTkRGctV%;~*m]aWAy+{*%.G!s/+%:DHL~+n4Sh`1,CU[4y8OV`%7m`^^/_'v/ghxn~XO{Lx?S:>5C}K'}?XYS-l0s-ZG{43gdZba#C4]x)?lvvK ;fA[J/P^mF?./4-s?`'Il0(o-ZZ0(pR?OG2J:58{y9	zPULvt-aQ81g1=QX5lEMYGMa]@$WR.f7o;l)is6]pS[unx]1+|KdAe8;p&@PG@8{0tU;Q.	=QgIIM%WYruZO`	{FY)Tj~W~FD+94TEJQ--t!=_~^s<$#@W{|*7$ms6_#=g!1qv:cjhrXA~f]{'#P6o|KE__D8^3&Pbmub WSKmE/X;<$QwMP-wu2p(DEw=&MOTb[;j)YH5W$f	%G'ixlViGCZ0DhYH-x9:MAG<(vd$8xU[;Mt-I`@FeqSiKc!f@q#<d]?dBIE$*H>`S$JXw6Yk:LWbyRkr!T:>t24?2%]h%n?NBeDY%[%VX&?$`C0ukN-Hc7v8T%6crGj8IEo4A4)+f_fVBM{nWuKPcijhOo$e=1VA.j<[BKiW_gGh4e[ae$k]PyE/V5){z5KJ%r_+sO	lT%LxA^W`Q[k;2Ck,kKy/Z~SNt=[>gxB(dD3Dg`(|o$mx9g$M>kAxV['[^&oED?X(Da2L6G7eULGyB=w+bdr!7O5K#*id3;p @&2_d{;3*`o*^U@jY~c]1=F05v ^mdl>[2T1_(#;*L(*y_xn0}#T.#OFOjG7b-X4H=j*6I#<N_YOFF`'SR?8YF.HSUEN^nUxG[wFF}JpYi+QsUs 3II_LK#wwx]n<G~f1a< K#_7b#:GA6y$*5IKYfEk2#;f,N6D/T|[w@c4a4gpHUUi}As?2|ln_EwR-&,;4:,	mL9U`?X+/_~X}',l	zK!o$#;(N`c0{ZcE7a'yR~0U3>ol0!i;&<2Hf-v/i|8,HASJDL:><R*RoF]nF%/7`7OkG&fX%-o6-i]OG2I=2C!UwY+NAN+8Dl8*Hf*_@3% >6lKh!)2r+5a{`QaO!Hk@@lt5qxm0u>c9r@rQyXF@1|f[~7N?q;7[$kl>cEO^UhG%Fb4GwJ' HdmO:Z/{W5#guF&5b+,fFS`FW`d7s#?iYp;abRhX2XX!_}?WF,9z2..o()$`.%kv	<D8cH^~+QP7~V`5I|z|#v/S)K+Y7n`wKf7-!t?MJ5-0yh$	N/$yv=;LKw`1y.y'1e@E]RxY)km>'T8]'q)LM4w%<WvV|RpE1/+	_DX|y{W]Y5&p82KG2vaxbS<)oU}c*ld**z1f/7b+ ul`,$_x9X`#k)>vL	bbNCc3=AgJ@o1~XsR*aDN/9eLru^JPA> W[bR(o(GX6(b	c '}G8#9F )++Y/mIv!MyEbp@=?J*9o!z_PIg+|aL(rGJ	66E@]2vA{xt||>Mf01&8fR>*=UM2{uDm?4G]E2/jmk}tJ[8}PM=sEP<='v-axH&SMP~Jd	+;W<B?	)Q!X#v`Ij=bd)>~JZAe#cV/F!'9^cBbFh%g2mo`Ik%2?(*mO-];q D^dfAD6ag7+'S@+5bLn+4*=IU?,)lj& <hgp:U^xqrA*qS(>DN1#m	FzlH{df3.6<s3I)]`*&6@pEr~&ufl:QP-7lN.:E0$+<()aH(7L^zj?'3i.)&d>`Y<y]/1cxo_AWe7@Hr(RjOZq|K{R]$#Ii4FF`jXo.>v@s/fupxmE7+u<~uk(n}&sN#I}t]F%kL'>f|o;sRA2xMm$9Wi]w^F1e(m4bk9)@zU7).%'H(K&*@ih4gZda[K-@ITW!j=	Md7@)?Fw5H78Lj9#vK-t5pCx4KH2KgGw GQ5mGV(jv%<P~`,;MOvrvJulJ>6HrmPxG$.f6|;.esB?(p?XGi%;F8`RI~f3/KWP0m~Dl]	+)$q,GHM:;x978dbZ?`Yic,T`=4Wb,voD	$.Xw=XA=y$k1^!]pvK7C>ix/YITz21B=Y*~/~3^.$I+]L]PD2/D	WIp(<(!$AmnRNq78=9,I*UwZgQ>S`nVrnk}F8HAy	?/oPj`,2jK6!}E MPpusU/RB*&xGO-<WUc8vpou/Pg,O~IA/x(xI9Olv}/5?1lNTL@^uD161RY!Gw5A2MX	$K^'os&UH>xZ;`8=+,@05+6dZ^'	TDTT..VRKO#bE_2Tb(&%/lC)r9[@MdtCh+P*_=Y8q[^0|i%TgZ3x+r*FWkqB^1A[Z)yM<P1,]I|$R_6WDhBYS=_U	80{9RSx6)*!zd_k+V.VdbZt?,+B<8)QaFd^]%z3<hy}.	E>H|`G:BUi)*+$ 4]F3A	hl]8M7	1#[/om<[x1P@ERD*/o9c=~C8!<=Cs *Z%qw;}]O&3Bb?d tc/x7MA,{W	GZ$dN=V[&T6N_nJoKAZ|JgV|JNXO	n8yV	|'M<gME5>XTMm,[iT)~]pOO)0X?'b5^7-'F	hK.N,Dx]x7Y$8n-W0]J7t	iO+wU[tKwN0_fK4g2%7{<-!]m&;_TKIZC(L<(&2a`!)de4<&&O$V>UG+V6Q ;R,[!WUxs kDhE5::WS~/$BD	>_0@rs+fk3T3#T,NvvL(z	O[8U7d=Ff^87!98d?C#n`j_,aOlvoDQf}	`D1 1/5^bB,BV-Kcp*:mR$L&mRl-&poBvdi].4,U!Qa&FF34yiSvV &{	hq`_w~GaX1mZsS+dp =v8'	T};s{)*Qxf{.;.]!!btK:5S;paL#pZ?_9i2^C?Ev|`aB ~V5R[I^UN.j3Q/`9!H0gbX.>vHS2|~$#SRC{DZ4WT	do4&HFD+$jiI%SN9Wp;~`35a;pTJiIa<dO	tez*GrD6lL&v4GYpg1({w?Z2*^nax?-H]Vh8CB?VhT)Uq$a	> ,8.28(,kV0EA2 <K6eKTNXC{  %dw`TGL(N2qR	I-PD42[j|;~y'd12R4>O2bs$g4vT0%w5?g;|1p9MFPdp!of3EE0h6,8LK}7P&?YY)v}<cGkv;4N3!FNg,?6	4[Uen`x1(c[Ou~*>fNOLDsw,A%cc,Dk15X>dnz+]FD%qyb^0Yl/sVB?!SQ]-)~~ogX^z3Hz|87Mb2=7 Tx_/CVVow7p1)vs2ngLjYN+`_f]MDC#k.:]If{%$Bs?=	6=fD=Ryx6l-hHfnCiFj	u2,F~:z;qQHDF&&o&ID+gXA;=xepMc {4e;)^>`{,-3mkY&0.^P?y4|Hs;4fI<Q*TyOg^%FIh{kOy3B|U})J 6.U#^ae@5cj9*< g!K-x6YG<6VEC~Ss1'Sh&,9I60}SkJ~F{Bbt2AcY} --+V|9JpQ(D	7u.t@UgS?^4mCTOlw=`w=k%.#/	G.(z|$qan)'.HttKSphzq;FVLA8z$oyOo	1?P^b./@OJj-%dTh(XN29A(Pp_/!;9fM:}Hj>_DBuKXow/){6mNVLNI)h; vGb&Wd!PcNF{nvQrvU[%<2iDUltd}O''Qx'XT1&Wr+o9DJT`f8qqxF3Ce IkSH7ByaP(:`?9VN!-ehV^(d5E(Ot6O4=UA nV'e>_6i`@	a-<3m@v=YSRxrtt;Im=	_HV(	*<}t>4WL2% bL49JJ$@|hmfF /&!6KCAD1*87#iZ`|8j+%#W@BAG2}G-`xIKhc&#L.4u<:}f[ce]6PnY/|uW;l/mg;8{c`Rm-1<[L,QUG};4+5<',>+6!V<2k1@HawNsFU0(]1f)NHqzLXzVq'm>18ok9+E`Sg_UC $ UPkFT8]T:if{kv-'S.^yK9N+|5w0FT` w.X&n$>c0_S|K/r?A7#@Ni~x[}lO2Wd/,x~fte|7w4^.;I%^mJT|WT-(:C	nzc?)rzn9)^	rq{vsmV-usOd;q=^,mYMJfQ61U4r$n%v=)JE;qv!)/a63pr7{:P-9I%9-:bK#={6T&+I8Ibia)iJP! ^,AzO?l_1L X4FR>8^lHLY{IrUst='h`h>hYL+-}4jA*OD&lA{:!hEQ*}WEFW22>EGa+?$V47x(LDz8MZj4VVu]e@q-aX.ell&;^HN2bEV)Bf|yWo==3K]9]c5@N(`OU)750`~dF[pK&WZNPUUHQq?WvhDZ?/X7oLHtXzMk[0y5Q4Ps7.>?JL<SGlYME	qogo9q^yzD-5AjjV@|Y>KuAT+ 4KBI^Q%Q=I>|5DgH%1Fq%~zEbWq*N5	ug^>Ktoz(c0c7-m`qoD_+5WP!7jHpUI7w qH9:q/^>'Q?^^J50pO18S%4D9m()+h1 OPUO9eWo	o^%^y=bSBKg<o1xoGu2Vkf2A$.:WMF<=	.hSZ9(;Q]VYWu^7P<-a(O}u/h@wB[^$9p&%T{1^IJA	3//2V`U)Ysf8nk1!qPx?`1VF*OXMU9|G!W?/6&eD}bB2$=qV<kRF6Ypr>+g&V.XX+/t<QXw%MwQeGvcq*Ntc,NZ$F$-7!FS#>Kv}4G8{JOZ4dpU|!.Yh&6]f5t;jv<`[G4cCv_P,-3u<p<SIm|%B-n +5ac[?Fr#1$'a)@a8Buy&p*AR:mg X~adGES&Dc.DWRq<vyrC,|1(11leG%gSw&([_=,5xoI*^i fZL2!]C[|Xg;[VF=2h3ccQ`>eNg{t&962h;EFQs:*Px6`caWIkUv]V_VSqE]gVE0`0Ct<V&u>fwInPE=k7MUfHeLNkg#SS/m{la['`M)TwJyv.4TGE1c4q:I`?GnT:m[#aFVB0z!4M%	LnVL8Yr03PdpUTZ1/gW;f'lZUkEG0BJ0^OrN_`L5_B~w9N:Nzw)IxR<]7EO&H'8WK!/A{FQVka}kw(P~0<;}6F.UCB 5Pc~++6niIa:',:r8%;?4YLe{_H;yO2R:Bc/EP&7h+3Z/JSiq%3jNX5&}W*0Yt{'vVVM!6(yx#[o)|[7&:.:Ih %RVPqRmu9w]=R6)i^NJ8)-VwKGxT{T_G69c4<i+0J~jmYQkLp6 ,Q#X]h#!L,)[Jv!UY,Fuox7@nAOuYs.ar8$XFf ^/3K_'[7>p,uY'=*I,_etf=)/7,ixJ.Y*JQOt;b{I<pFN=)X|W]nz*%WTl>6	en'<qe>	x$E74TsbV9hXy/?*4g};Y3Lg>(,EORjm>^P<[YsMUv?&yAO8x9IeGJNw^>pX:/A5!:LC@V9k(|%AM_E+fMTM9r26*l1Q@S$.d^d8WrY9(t@	>.]<Dr=:&c:MfC~+,Kt`Y[=PRg!3osSS _C?3otRdu427	A=wWTz6%`Kh3J~Ki]~rD*$	Aw4[SI]Z^v[]W	H8l)|XER!E[u8>.,BA-L,xD>bR/	QOKZ50'sR0[Add_zEae0w&d`craZf?GVzg~0%+z):h;]t~u{X2!Pl+9VPsI`	_[X?`~;,5T0( wkWr>(#<Hc'&)a  /?Y=UcaA(^r2?Ku^qW>Tn260!{4CO{eR^a<<	j|b{D:D%?CglSbc48_)q&,i@8*ui69%FR3!c[a/'m[9JAdiIgku}&^zfxycd;'73.h)ZFAL2R1a89.OaA3^03Y&mMMd$)#U@*i>Lph:~}`|#(Eh0vkRUw>WA'Wv.|@)	Y~/y[!1R?SSJ<n0&8M2 I	j(Hl`Yzs@L~8Sq<Y%S{J{CT69VhJT/x|pCG2~K$AX}>YVQtOe	UASt{=0AGK.=	T~?6;yu_SmVeH<Adt9=1F_.A?8xP0v+S#@qkp,6'7YX`e	u.*0N`9#HoJ#HQ8 =~M)b^YNaZ1]Bm`1EJj/q3XS.By2wj0W@#BOA~cZF{2lCfB_wM6CEe	4-7@/z9w4}G@oX|J$9Zl:TXJ7T#7Z^UpWaIr+bqpnqdg%n{	k#Wp+'7EX/)2=7l%#J!	S^FS(LeMn;[Ldt@[r Z!=m)%^8h#(eb!</FJQ]B'Jvb-SX'3|2(;6TP&Qrwyc)E.N#>|`u}6.A</Si|m'&lWsmkk8Vg|^Ws1,ZZG$V`m!iM&$t4#<I3y^lo,8Ad,#9bk4@`TH)&]u~y%!;dBHM<KQF&;0lF`c 1$c}za]KIiXD{.BMINK)].|Q-5dP8)A:~)`S{LHw}$~LB2WuK1JN)Zr@#ka4E/(nEhp}inCX)rYe7RbQ2OA-XQ!f {uL.4O/nV|Q]pftoT,4qr3;|Qc_[^4z&FMOcN+-@cV6Q?<F3L0FWuu)PK1r6.L^Kf,~?WXI3YW^h&xIpVy-:=*ilh{N#Na@y.l5[,S$/j}dNbtwLyEx'~klv9,Oi6,>+8FeVq5GJl0Y<7b,!LoY2#}@Re[#.'?7~-SO)Dm`wFG z6v)Fyr:sEqb4L'X R+@v7`kB>O1FO$iD4Q%j4*[ MOmlQ*^G}/7<*LmRw6loRB3?ctH&F:^FB=ESoP	lj}q#H]n8teDXf~jo]M|5&rxcVr';JuG-#o`)Y@v(u?Ns}a{T'i7-N`$LJp5L|MrF,V=|/CFJov?`[<I'n}eYh6*_[';&/|O ]@r8h+k7@YAdE?SFdW7'.W.PLOU(U+F^}!09P]Hm?onT@]@hi 9KR-	G5.,C;?D'nDStdi>=bmas5^IS.)WR*AvT?-WaMurj[MW(9Hj}OvE}jFhBWbb|3A5<m9j+^ #t(j}SbLpEC9C{/wAI:7;/R.VF0@N|W]Aesda%tUR_4(>6xAK@C8%,vMxe=7DFe-Zh5UqV(l).LlpQI*fHKaFX9^+@'Q~`=1P7zgE:	.wgB~bg*Nl;HE%|g~20O1[Z4Xc4EZ1IZQ&mK@3C]wx*`;PGY	cA IE!RRdgG-t8!((-ry}y6:X<q5YL`HB`=B/`rCCx75R|SxO6[R7NHq's0$IsSO{2oauIK7h~J6h;):lI<u{+zOso5f.WVS-<Y*J?-2=@UE :V8G}1:qLy/!k9.:TJtVE3h1+Rd[*=J<eTTw-IIS LoR9&5%5`$_nlW7F,xRd'k2E>?icC	Gh.Ws:DSNY,%F2e81N9ly+|eSi8`3v,A!:!~GNG&`1Di^XJ>2=Saod?c^oe.5	V6^2E8.b(	n][fA.nI:K%E1^kn>AQ}E;Ad]Q-c]^*wmz9=#i5^4y-<U]<}'Gbm2?hJQAlpsP!.fSN@l;SR&*gn(T=$1w aP47iV92SEftdAX,R	E}}u9487r3:B#_TKHj;*lg]1S@v)02$9n3]B,M~qh)|[eoZ<Y$YC]]m6b|5'|CS5E.)%$?JNzlv!H:&BC}5$rJzuGy#0:c F.DEAy1m%cdiQ0|8 k+!?:;Yb)&b!s26P{/4i=Q#%;b~rxNdM&E*/Yhvb;+SK!*M(tGE;6rnFm)4cbJvFDEJ%xy+6]DK`xZ`p^wY^?H6>}4|<H8Ry(SumA@u-w;wvk;&9hvjga}4tpM5&]dHVu4;sDd[hTU@.tt[`SI=]'+wd=%#3O.@>AOdK;x<LtlmU<B[[(o]Q/bzn[G_3POiILdJf{BJKQ,XUL4yhf_Gyl36[?4_WXF@y~KX[B'*=H1Ml|	~ooAYJ|Ad40t2o(BN%qm*a4<`CF~NbWvR[?cP$^J%!W</'6ZP,*L#iuOOM0B<_?/8c	:q4 %5%UQYzTT/;qC)BpE;zQX^m%d_H*>b]-]r/-~5=`1Aq!VWz!d>M#>Q`8_?AuJQ%2FM&D%UlkgHEF^^#[E(5iOjMVtO6V CyNtX.wfM2+9p,Z)0eoA'4Z~iEaX	]4?-@I%Y?T Q_GiF!pvd[AZ$(}1m_,*tL>e`T}LO{]c6Z$EJwG7a3=s^|Q9#	z16@GNJ6][d-Pa^.UQA9rP!*NZsY`AU~nXGRk}4nBe9F%&Y5PU-rei2R..!2h8%I:2if|7 pOlgP~&vl3Q#/zd85m2yG+%0nKSv9:#I7GE t kTqNneVG!*ZN=|P:q6/Lv-6'R36Bv0S?LwAd:eh$<CP`v;`nzEyu9r)mvQ{#VpL}<%?'J8ZIYw6LHu#7uKqs{5xU2_S,U$VFgBD4s_n'gRIC:7{c]~Sv40FCfIfDD!?@P]UU9`][@]-OgoMJ8m7TvVM/W<nC0MS/a4ZE)#22?aEuk0`u	OB%u4F9<p]Kv9PMdrYt7+ZOxBB,//>jtlmhG(AB_01	W{# J[_7c$G2XA)eA4ck!D?ac[Kr}5J;%lk<q;aP!0:l&Dh]'TGj@hO@@y6UO[K$i(`{aIr06:[ukx|P=i6R>eM=+Z|#KZ_s!)A1x,~zj|[V8N:Ln1>1m	mcb#3ymI;5MR(|8eJ8t:3)[i&`68s(MZ.zM,e*o2C!)gL1'QtWhKLHjFfA$%B~81	raqB/drtH*%s6zo'>{?//8[h#zN~2ut;o@]]{$>>'*_@ *>>__WWz,:gO;R6(YNW?jlEqp`8ZQ%S}@0Va?0-T.U`.0*(VeQX[`1Sj0d}, D`4z~f#SR[zmsMv}d_(MJ?$4x][xwv.4+y5N('A8j	E-%IO5+OTWJDTH9_aFl9;9(af[7QSsAYj__']n:2A5w0E1gD:13Y]v]Y!e	Y0zA&_~|6<mt#i`cxlvZc[pBMZHDBz#Nbp_L@G!:;'Zc4d>=Dperx~	76_3|Ob.i3._ut>m?FnYI9PX!7=c, }pg%,81o1#*LC40=r|ja@^Nx4S%JS.'um5&kK03dn3n?S3/3DRu#[Jf:5 $Q4	ej!qDMu4520/F[/fe6@z]R[H{~t`#IKcPV45^E1Af:]ZQ%Nu0+y( 4-np#NnX^heYUI/]*4c<d%>NJ%=VJF%e	_WZpMs!)#<c4?fs?=aS:1q:;fs*egPS2M}p7auCcT&JS23G&dR_7j	{	P]V4:JSU<<uE3NSaL{E|%00;0nOXw3{?2?P?N,9R#0a) 8Fu<K(?|rF]0.m')[]!~;MRbK?`dAn.iX	_tC<n-?'C/Gi4GS`.+Wa`6(2sq~$e)Bb)A`?);[zbw9~ Pn7R+q7,.mQKDAVZTz*6l]XB^en-qyS|YMd,kBM@rppGL]FHgZH;:4YiVYQKVO&/]q@+)]WyWmHci_mBT^s2O|`%zJS&DE76b!V-U<%4:W?,:{dE<dOzSh?BxdO:G$HOu<V/7%Q9T6[09TIT8&atLDL&p-ggJ;CbANtHCv?8>*HalX[q4[mBewu{D!m5n2qs$eqZgKuC[Ty>j4NN4*&I L!_iKIBi5HOQ 9)A#<0g7Gi!g(c;cMQ_Oco(Hd<!PG9x'NEwFk.0A<B(MNa9<H =XR 3]{cS=8|UWmg) nbhd?dV/w9WKPOu2~ub33D'lBE=#7_0F87V[i#-$c_QuL<u%%d Jw,H#@Q% AR=DxOw[|&P,A7(@A	asG_,0NSqhM*cS$vD|<OYDTSgmN5Z]aLc.bz|VZk0'vxB[y+!I_#E;2ZgP7EceK-Q5>;B$	u.PM K	Pps,MNwDI1Jr^K`7&( DO~$Vc~K<h[IX 15_Y;^mB8~sDEkdbP?r`x  R~FtZ^U+n$#bP$iM)2%J2I*V!P*./	8^AA|aFOO|(B}on9H	CKky;YRI|#H!/h>ZQ@!NZe,daaqf}yW-gnP~oANeiX)%GAMD1A5t.<l&bPt(=7+rp^V:s[)QR:A=&Ur<Hx(vD~M0{w DebBve}3Fp`B+,e4V5a@cmeGsgU2W:0^KD,;o!BEe7>	mjmty,32s>I<s y*#uu_qcM$ @KNHsS*F,,r#fAAbJ6n	!m=5k8DM1R	O]y:7F0Bili	oRSxo'~ 3:	afL1_*0>y!NV_;L<FF	|1aD]g60$:L3]Fc?Ti8=I6$HNDq<7%Y,!WRzIBp7	dN/!k;P`>Vyq67:DyRB4_IA`V9J,(lj>*&]'qyAF`7.gir'X(#.+My.a|JW%A0,+29.jXxuxHl:r(LFqPL$R- *``F`bDgv3ZFZ<,('BC3A.;PjH}dS`/Yzg_};Aw|]zroR9(gUJq5%dG.A9B|y=7qrD1`mM)`V`^B-[PKlB?CsHFm]a7t$gp?fmU+NiqK% ^{Pm;>cEAm!>n^:#ChK%#k70oa~pv(Z=0_~bMI|geCQFQ2BE;(:4JKTQEvh}i #2]*pGv^I$_dCev@+x-AP>5jd=PQ*p?#K(:20.]<JfP8K?4b*y?w RCu85kS!Htkg&N:$[r%&_M'FCpoiYI:KAG>S7QkchfA;d[MuH6-X[:A	Q.3ndQ/zJh]ua^f6l'h{/<S=j=jNvix)f7 =)U$N<bw;fVTIt#Ki9p.b,h%h&ZQj	]&!@&!w*z` 5 &Ud76jX0S;c7)1-.Q:;CJwU7C-:wG>Wo$cCWHao^{My8DoJM&Tp*wI`N-)PXC=0QICRURq~^u235K7%t?.aBICe7G*yPF^`D?|OT7ZBDGDxDCmMb%0KZX9({r-q01 uq>zBo$u^Z&^ikr 5C>)5	,ur]JAoT-1p]1R 3pQ^4BI[(RoFR3t#;|_IK'_K	 z[K'@> +NG#aq(eF	tUNuQCSuVelEGV6G;_kNi}/yZQ8:GNnx,PNfB93	'gn:,8$V|vD.j$iZ-S@4,kE:V-41a;PKtB9JV#i Tg>]y(.MH*pKz8*=s|%RJbTb9uTsYH(!v	D^Or+]A2+!C^![cR@^^BG!4_'#1`Erf&$Qm'k#hpu{3xQVSQ@<I-%4/=8y/W]q	?^	+ H}uRW^`:-uW^c;A:	jbkt8(O_7z2H=BWH,&gGo{|J00PW&V_GW;`S#}Fa:F <`-e8 A<lH`7)9gR_5% I$C_UwMN0j'Kb8nk348jn8)(V-KRv,,;bM9*^?O9I=Xp;?$M^Ih6v1~7S#78q)C(l0Dheju|@9<)@}?-6[^*^sQ6>p'{29'-f<|$w_}k.aCMasp@)l C6Iv^zH3m}i'ptK3VHL;1H)!YQmott:.Q$?Cg295zIaVFT|csf64yaR@Me(4z&`@+5Og1w2BjlpZ#E#iiPX_@YLg.F)qxITo.EJn_w?)&WDT.y4VUD8cA]$g,Mr;(Dtl:5zNrYf'947M*':mzl,+eQQ6}l#)Pm_4G1kT@{'VL&~,G',iMkg=[C*e-($17:yH2yN	oOg|	T3@x8OnMC}g&=Oq?94N=OZTL]&f]7]@6f~*F.eQ(.;ut,hJ89Y	~Rp.WuZ2V#DtD$MDhboi4P?xhv26?2|8~[!P1:sC<H9I>Gb[1.7_SlO`OniU.G1bxZ@%(6aoij/.{]CF9Q:rdj&RmUYqRt]irE_j. ~R`O?~,')w5+}SuRq+!Uzy2M6I8G_(!0|Q3|iWQ^cI7,.	[%WOhc}]jPBO9GNW_$[|2Tgs*Xep+L7I ]E5*xmZbx;o` (F3TK^+^Hc7[([XW:-Y_KVl0>9kO%1xQKvcP:[;1!a< lZp-47k,=s74,E7=CLBXGB)9|rM)	(7T[:gCV0b^S/2^/ofh/B v?L)M]cJ:J7}	J]'?R@fh.m%*HBh^e}=^c|v]-4U.DJ0w	zHs/k0g-'<M!|!_?b86qb8rpH[s6vZy`}V]w)pm.#~-o^@R3^ak8Ai=T@3eE>/g]<K6BSTXEW)rH(cj(?cEN}:%(NOG[[3@wV:S(-M[YR:H~}S,x)1-I.rM Pkz0M,lB $LZ9%]`C:RWY4m2[v_VIn@H}R|9/*'$WX~=^;+kw2Zu|:bwHyfd%D:u%8SJsA	BxU`JJU0>66Ip!8iwa Je[D/;=HrnW{$8MCdOiJkt6US!](/ZtY*phZ+cH$?[6n0H:dMPrB[RL.	$:2%KTe;3fC7r9)A:i,1-1f9|;gt[P-{@A1?-7>1l]d/c!ey^w3&s=s1,i:h^HAG{?9*7(0e&CCUYc=^cMk(=~;o8&r0kZB_hAPU-F{ cKIDV:Fi]h$yr0[G)pe,$TS /?+8$-;Z<[=2=5&:I_,Teau?Y%g7Kf91(c$&sz-S]:X_bFh[Ad<%[E1)+[9B[%B7N0']ISD@QdTVuM8%iEw/O77c2	c8`(cT;OZki6*Qc[NU>s&S+Boxb';y0@ql	7a1cOz79hyS+chP@}cfDY/NXPJ%|NUeo2`V@zza)?7D,ieeK,5=6+tI.^7)j=e~106OI7atN*k;u	aFv*Vu_P*fOcMK@d.'t]Qba]:OZH^X]8i[1!K{HE,X}lHg6vI;<91`#u<2SH6F>+F=yq)HAMc>es}C&SHD?@<^~B34+92#/41}T!(N[/|$n6Rsr6C6mQn*-3-,J:s()E]}WaN}Pfxs:>KN]8S!;[el%{KH#P-q5W/4F%aACqmF9s'G;M03F`J;e(|UYC>&3ZET+M<XB5=z'eB<C'3n=$]j?%i<Q890yYMnNYkUQ293)eai+']HFV6	JYXyy12L;{:G>)_9e(:0H0*H@ecu>t*9mEj(-^o&=,8,Gy{I*%8EJ	wu6	p2y&[to5,6(~W/k&d~	Yjn#1T7	lv=	c[i.Cd%	kV<YlVe	1avL8K$Cp<	V'T/5ow@nP&nk#t <^}N?s^(d-4D*Jht#G3$K~A=XCmB9]IcE[d35#HSAkXLA7dgFl_p=Zu@u#Bd^/U-a9-w&03YiFI@NoBHBCMjaORaz3QpXS}%u 	#n02E0C1:|&&1`cwEVQYf=*I>cLN2A[9,n_WC	#6/>V'rRay'J>i6{k3beEu0n@4(JO`JlBV*<L+%_*m`>Oc7Vbo%?P#538Jo_d;!N3Q5K> -gO8%:N%Pt4NQyaS/&T@9yP22m{ApdsErp J63Oqxsu4q<%T[Z*o2z:=QY9uJ&DE8bZ%ntl`oqS=oen5uj#F	:Y@Fdq#y< (ehw9d|Y('$	6{4%I|{F|]Dw/j5?F.5_`'0+&PG-B9I_^o5p&`bndQI'FR!YUs	@8]B}St6I( >60DEWUS4*`-'#q0v::4)u#Un(VA#^7	[UK#qh,=GvVSe>%GU3Z_/8@}O go$9MHGg0<`)q#7rAH03f6A6-zF1}gIbwW/S]tdA<A)qix@N'bs0 IeSOrNh}::dS Zl^)iO,,Q(oRqZs_1GYV:ueLeK+{PqlX o4Y_|AE|ZarI0[[jt%mA2>;j#J@t-HM0'9#5u$G33scq=im0gEq+=b8O~R}-C8JBY5.>xGrawuWMm$.MmD8JyUEAL6i+jeXH0O&z	bXe8;URe<W5CidLTU+%31T-UpcT%9Mckd73	Q0;GT;dgNgwi+gGMOE8S%b>|P,YGd-l1VKBWx3(Y?t+^R;5gpI@EzdvGT0*cf5&9WIVoz(@4G5-9uc?$`B(Fomxt;V:vdRpK{[0(#Eirg8CDo]dJIvI9>`JLOc$3Rob8;UcYTjb=0ZB`7?3Op#/^i1 r?k~]m}RIG;'t>qahQInDo0)cC8smMn|	(lHF<x|fOiUQ>FDR=w`2i,b8YU&*8cO@_t}DRd^Xl]i$S'UFC@]ZV;3m9DXfbr,8	?=pWk8Z-qp&MQ.,&/?R4ijJ!F,[&t7qS.n-q=5!!;O<X'$64BOc/F	Y(CI/{O&s=>MGt.D'$Dm	]:NDAkVDmB;nX.yk=F9/wt`#hm! Y(gI8SBA|giX	xR4m88BXes-LC2S'uSC/jkqW{`^C;JaAKkcuCZxQo NW]_K~Nl&os@^ux$gR!!$HHp7a	JY8u#j|=e^7q&N~ JZ9e&O/p5o+>'3pn@`]Gin=)6;qzx^yVNX3:>=y=&cagY$TdBXy`_1`%U.nxsrjq6G<@xQ*<	.F1xjPYbm+k'R,?8D}aSEGLa{C?Iqo/u0m$B)FjcYc F:DQcDN'eUXyL+RVj/=.9~Q;fuVzi!b07/T1P:u2:]%$ b6)}@Yyn(m[XrXyj1m]M$ScIS94S&:e59{C*^iGx2<OI)B#Nk!W!OPF^! X;m>Y=[7(09ZB[HhWA7j:qW'30<Z-J9p(vgm?noWlc0bP=eN1S&Gmt	t+m?7c,?#]r#759d?V+1>U'b0b+FjZb]lZ5Wn&-ZH_=Kg;z-C+R43MwkZ;1ybOaG&BE3/,o{pq10(@CNTN2%^|SL($VQ:vu;,,%54t$VBB~Y#M=?NLP,{~Ugq>|HuqBC7seN45Sb|pp~,=&SA4g&(^cpk:[IF8?X*<(NWeU*}^E{|9J=T3[,pIHl|HKoF+y+SL*Gb!SN))Dvh4X67HE_/idHMzoR'a{/;KA)u=_=	^5ZDfaP;4	y	hzUpOK*Rg'F1,kZtCB(Q&]t(	pr8>LakvxDi-a=C#1A0XF)91:+]I7)e;S~JCFi1{(9H[<^TC|Z{*N2+=2e:7cCsH`>#}32>)%HjU]={)5v0Gr*QD#sN992Y7)r7m0}+WWB9z_;FZ-	E	odFEwCN~^IXG3XhH{	ARS_PMfYzW|S:4HZe'180W+)O&)kBrpVZ`TQm{M!P/-[^j$0@u&BH*WqIbH4q=-`5uK+(Pf4$v4xd:3*=>^)CMv-1**}HF^gT=C}9%b(&9h.I=k-o)V_(CmuK,Yiue>}&G1:eb_jYZsCsy')g>;Ya(IJ=Ee4:h>^&H51Q=ZeFcFw'D]xRx>t7ep[Cr0>D]Jwp?gA**/=%2~XXxz8~P{5wAtU-H~FO=6F'(Ca?$'pY6S R02 BSRJi!T{Mb!j6z%R/%dL_DRt,Cd;=0,{ XI++1:3wMSxA<OYR`GG[nq>)k'2<8`.E2d4HFcOh!ge/d@oSf[.Kj`Ip,&C8^PG8(s	JfozWZY#qI?2^d7N|!:'8L,v4:l&Ibbi;U~Y!FJz?fvDxRVZ`pkdGR-+u!(EzW^Q$>nBh^$_cgQsR7<WjkueMNyCJ{CX5,cy~U<=?o?f =X%>JSKIdSAvx*HAqZ1G_V[B$N.uwcBUYYMABUMd|G;0,rtZ6Dc$;Z`&pRx?Yj8~/s]1)DVx>FnXfAEia.8j@/3J`	%zr!B,u/O,bB2_~q$$_8I^QFFh=[J1;@39V ZndM4WUQx:~5f69m`fp/H+*_,1S	z+|W7L>;Of0H?,30JIa:_EYV?oH7*D:PUs:O	iGLm*B$@VpYzQG`:T'{4]-Ky8|5gF0!v)QT$+OEW$5O|K;7rM T*kDb4+UTy}dV+E?oq:9R9g{j7ubT,a$8z)>z%4mICP6b3%V6`N?'>I#/%DJq:D]eB&TR1EY,64INNHMI5u5FWwJYnOwKKGo<ZoSyW,&&SHATZp#S%!:^^MgF.de<PU0BW(aE|y!>j@L%=Qz]2tQ)Luz$O@b$Ie9A$_Jl)%:0SW$%|Ut<kqL-yfaZNH'o&Ov&5tdMo1+,'jAn9!$g73GOAn5_T`2nufhMpg3<CvN;o)[2]?{ #H!Z&;;zj	bYV _(%d4YTALM)WH%H<EDe-#@&^{PmJ;x[AKD}( k	k@ne`Vy}f+&C=A>6(J*h[	ER><BHY4&^.xO4F.&>XfF/r:Kv@_6TY]G6`U[E?mnD)>r%[IAis<`JQ-xUIP&0PEx`2w{H xWRc?Oc lWw>OO?wJq%)QdCqfHa8Nl<qL }Ne{//Y?hUS&g,/x7'&6UbrBJuxHiCO84i}{+D)*Z<`^&%}~Si0^zP'yG,iOxr3(	uJ`970x2,t>Oapn1%0h8g!>uBA;s5A#2G[QaM!xC+O!AgMvZBX2P79U&D3U[1		_Y #nZ5a grCc1VLdw4D7(U.99[ 7KMKpv]l	gg7{f3k22USnQuWG>Zl^k_.L~W3AX_T0fu.NvA>zl5%Ic9EDNSm3>Q:Mm!751O;<aCuq*}(,6 k@}iX.CYA)`6G_qNJx98)cOxp::CK~6-E{Lg5Sv>`0z(/U}d*x&I+qA=FTSoQVL&opEgSIY)kDw@RnLX	b^>c?=Fxb2%n+z:c;&#'9ZAgYu*'*'O|r$v`&P$DlODX.gL#|:tu5;;?	L;##=N_^DWhr.kEAR9qO(k`,#ZMW':5HsO_H~;b&4oH:`OO465RXAdeBVJZk:H)07H@^SE8gq<maPi<k6zxvMd^_[J3hSD=Tqc<.ZC^Xz:]+B&};PfJ`!Rq;i6V7?A	ZIKc$Y+Rn1<lu-WZPMpUNZpee*U~N`w;h,>=$z]Z~mV]	.J d4}WLF)~bF+N6s+!WdNxvX+K^JT@B_14hUS	'D32IL:_I/D)RrDzkjk;NdW')+Gek^jkj,*Z`?8vIbxJ+q1,T?s<YxN WNA>Do;kaFbzX^m#Tq?SW	wA.B?+jd{k]=T;9UV#,N+uLx2|H@cc]2^.(q</B]7dc1a(W}uxjFM/7'O,K87Ur1ii$kN*P1yBXM}F=;,r^x1YQ}kv]CQXiW?4FhkYpWTf%144Suw059XP='YHf#Ihb32krq)i$MVj  bq{b ]MizE!~~qGpRyq^D,VFY&k0/ojS4E'em3,@eV`<!F;dn~b'QKGINh#c_A-WOi0>p-Mu6s@`WQxk?XBEbI4c/jLog,+e'[bQ'[WELK^Y,+2=*ZL `H2	R!Vs6Uy.-6j<Uvgu	1dd[@R$?`z5y`n%nVoce%h@YH^$M[H2X-tP)<`#cXTuL1*B$lC{J[o0uU5jZ8	=K@-v&DRi<c>kh:{!%Y.:b[*zd@hq*:r3/0A8n-0yE!c3>*3T@DH^^(FC1XQB0DcM!=oUi-lbuxGY`|!b)wBGB!sags&'dj@L;LVZ<]du&f9Rt	e@*c)Rf@m5apo}!i}]-MO3jF*M#ZDY$H3Tpg2,1XO)f2 	~Z`PLK6e.QX>IK+->@q0UU /GR[]@8Z+9::~hJ9lD I.m`6K+g6R(|;IH75	6[E4>@]z#s_JlNq`t.pGd|FA<QU^W1lG-t;	K$O3qd9B(5cHQz~:Tq1~0]<_6mIda_UDq4|-{SW75M-q!Rb}n*JD'v8p=s=9`/gB*-CGWOm3B,AXb~+#4=dU H65dBYO$Ze'm>3tuHd5]LJK<CG>Qf9mbw&j1>9>1e2t!;dVhI9d94|C;<~'AX9o%r55Tu]w<{BOcb<S%j565ZjFg( (O5WJ}B}(U{4eS*.?**{QCKFSNa*Fl/JZUG-s?CJqmk(>-axR9W$0qA2F{#~{[nw1_AUT2[=18&EHw2C{3~M;Jc(bh%J6YDL9c.Gs	X)>c|?ns.X?@}nlf~$i!V0:-&k4.I Qy~YYRxFwb.qRl0O*Us&g/{NdY9BF/z!U+$T<0$]o'xGeMRp/&og	#uf$G2CZaDjVRV8yJICPtrbr]K#+DRGz5th	*f]+dwJ^U3U<}yVYN5l^d?oaJ&F8mqdTPlR_Tk<<(:qX+]E7x0D]^nY&PX%D2$amajPSiLM*%8N1eXTuX0h,he}A21{Y9NSrH_}Y8 *I(t)t`!ox*HoNv;$P,I:ZA~3p0BbdGXVZ	AaLX^X$6(Sv)~+2B-zaxT.n5uK@k/Cv:RNEaR~fq:@1E=^sqK5yAm0PvGokz$dZ`O4I3m#JEQv?VqaP$'N-t{qR$9r3K@:[pl@6r(vW^'s#[bJ+cvn$a|l&.Sj$E06UdkE9ITYSYTz=T-G7cwRICw#[@W i0R78SVac]*O^^s0jb2sK%RJ^+d$zy,$J85^44i>|#CwM6J}fBaIX}|48'#;>nHl/$M:pY9r{?[*_G0>OEekI}+Ph[uLwkN%FrLP# ollDP$v7jV1vAwnT5KO^b3Mwn#h=|rMmKGE=p=IY|J[EV-*0JpB,b>N	f>Dw|8dV,7ZUA-qFC)V!lhC,y3s*6y=&_LmcjMqRImpM>$_yrT$%Gg:}SRodeaWO$|,&Nk%|WP%Qd6 S+v.j.w>J1;SdqsdTgzm4<s.$Cp:)Q65*/Ed/5G3+7T~OGLfzR`?F,yWyt,y8Xb{	i@+]v$J	@0Q](3g-54roz+Yj?sfPJO{^gd;!u61P/trJm l6oZN [>AA%8aU07w=RkNF!B&,@j W{MEWycPSc*3@I9s%ZFZL|BL F7oljL&o/G,f)~^&t+<lX6gP'*}xGU4]M^u@Vcs	x[,Fzu8#]w)<O2KR*0Pf8Y>%Z>Bve):z`n@$AK!dR>]N?Fm}V/B6y&I|9u?v=(Co!nDC&C~.i6Xg[cL^$z-L7{8:*%=f(~>K2d!:7/I=#R[l5mAZMtUgr~q<_+pZp/b2YyJZLJVoHO9Ls7UB=1&M%IAtH+OZC]ebZ/BzW}Id6$~Q<hcS'4See:5/:n}.Pn0XhTZjr4h[@>p|(9;s7GF!OxXU6s&[6$!2C$+5aYfBJvUN'v5'_@I+)SufZi:4OfL5/I&a`zVrOQ7)($nNX!y4|dH^b41gPq:GyMA1q1tG4k[X_vc)nW8j7Y0u>R3LCN=VF0qpJ;_CgU(Tx{6o[ScN*StKL7Wl2`&wSc9'+LBz~C,W	w=|x3ZG!l*[G[IB(O`h:C?P f<TD+di%A'YwNrY?CrnL0Y*;b,8&w+-!e:J&].A+K/9VxVi/ah~`tJ9%[jAO oM><LFBQqVK	Uj)9-qbMS@b%V n'yW;11t]}%8$F@<hR@)oTp@PQZ'|EmN?L[01[NU#/}O'cTRCkis5uLds%y+2}~^hb	<[oUo,N9yhnofJaZLkLo_:'G1A!AhF<4B5,G3g%3Y$C4?AkpZLd1)_eMqg=eLij;=zEkc^D!P Us8{#S!!r;>mJ6}#l^[m:'p8eWY1c4dE}Wqa`M0	E&tw7'HMvAYhok^a|;iPB46AxW|E55F)r9x)v`r~5mk9*uaaM/(CZlPxk[^;Nkcs=ltoAlD]6fi]V^/ba@BeZ[~e,#JNG939GK8627M#cL<taP.N	M_l	&_I>W>$Q &o.}6	hh>>y64^jbX4_Zc=uDk@L8doTj)d)%	M:Emqr0-M&]L)d;[v&S%B%d?@3<G`GF(%g5[RCru.Q>-4LQUP~c.IRm)Y77.}%	QYaMSn=_	mY1c_lx%VxO''{Vi;'oE$>L[RZ>kjK~-!0C-,/!E+!|hW!pdytJBj&qaP9#k5~e%r^,1Pw|Tq%7r#K!75)ud4>l4sR3i8wXI,_L)MM1'Z0p[L,B%~$.5%7<	.611`)vo40$cW0R@dPr,?4Z C5,%DWnBZhZKLc5XgOA0fCEG(zJIEs>$TvL(`((1m*)&Xca#9R?I4~WVV>{(KK6Gh]'B:e~Y[)GIO<s?+YymDm-jx></%/wbofqvVbMY=cvb]/1W 0(8YvGolQ6A:`sPaH[A>{/RnM,,XX!5gStT <DSMP*@1t<hL*1gSkp^Ja`e(ie@7/:1*Nn-wi6t_bDC8c.@aW{aCbO	;1aRM#Zu9@UU<*lKkcESD9|Q|W2.G[q}r<E)8vM96AbRUgX'O{F)O:71{aC;C9_5IWTVrybjx+)[b4<P{uRH'_`+Rd@D Wl`m&Hw,^$yHvZbII0Sh3>,J?(e9A=/m,~4H@;.P'/Px:]fFdbo0Q!f][dS'`<edu?BO4zs-UJNOJmN[pys+o4)QKJG6gC[0Ir-#^Sk]Du.Qmv8#Z1Q$Ca*(L]	m00`R&VPwJ$l4WZbOwkT&V/z!IZh6y6/K>c#'>,L`ECH1&lIYV[;R>VL<2h{l?sKRdGJ-e%&?tdC@u7*}/`[Msj5eHGo3#2rZ~dGD6y#/6sIG&s0	uV$7UQ]YDz@tF-LfGg&%M:6~,xEw|p%NoS*$EV!uhEphC ~S[FNcTG<C[=J4ZY&(a	v$MugA3yoq{<1K:'7	P9G|/Z)b_Lqv|L'O&u@akN-hwpH;>L;k6;pZ`K.Zn7>H6vx'U{	[URb=O(<h`,Kw<@WcYgh)hk#8H`ZfJzPXc&$^B#riSVJ#njvN/V8 >61uo2TQe,;R;}SvGzyc[SLUJUrv<doL;c|?.,)hB(c$6]w/ jLHN.Lwn2-Av'7)uV>`~([7;1w~u8pQLGcD%6zf<X'xxVVB<qVY-|TOu_*0J <f9E]Z)]?RXT'8Q{dvH$L@O%-KKce(d 4Pv/-ZB}L	7F}W!(-J9MdiVJw0d(mV`Oemd:H:NT	(<iy}LGPx{3AcPKSm9?9KqCNMq,^lf@2a$tK#deNBH/iY@[|~er+T6MFJTbz5|<BAUm}WM}zUqaQz5>#~|c_s6lX<-9	+pLhL6;e+B`y}aGqj&oZZ%$rI$r63p{s@%c	e	v4`xMNhQ`gN|l0zSy9/{.m.S.:q/004pc|RkD[ f.;oQ+HxrdGGpHJ$Ub4C.!LH2Cc[M.5W^qC>Kh^0!`2OP;{eV~2!{=lv5?_TJ'FN-VJN#DBMcKM@'qz=+>wQh/+bo}IYY83sH!{q|2`soZ1t?qH];h]u:HmPO|CJ?=!;gXGjTx7QvIU09t!Vq*COWw&c=wf5tu4>#D&CAUY8'iRc@Q&Z@&[Iby7`fb?A+!`wMZ%HtdxB71jX25~eFP'!.A#o'dD<|^Bu)UZrA_r`Y-u%F.qzZ(rJL9 K;t3_}=a)s3N(BaT)K7mbcHi=Vc2U9L}4x)?%xZp|QCyp/4O=G!CK?<X1P(#%TU?CH-%32lQn-Zo,S?s>_	'%PIC,THkoM#Q[tNg2yZ@m	9+%w8S7q}SV5qD^R8pysXW)A_IH9L6FUy85wR+wP(3*IaIR-!l]#o]Nw}<_Cv:g36^2(n]9^6c>}Do>v?ThNQZNUyb$#T[f8ru[)]KWg2Hsi5PX3$&Jm7j3v 8$lOeR`ae`;W3u'`?2^uGD<Q|(`*E?:ci!Uj	E4=NnFtR2^VgdaR824%U;OPOpkIL(ke.6u]~:>hzU}=jzx%7&T1T0FlD=AN>:uCF<s[t%+P^+_XIDv=4O 9oJRw'}O`|JdKP-0~$0uY<#.x7>:Gt?u#0H/?.=N6SJm<o<+-]ZFq1zL}^7Xsi21Wcal+E^a/Q u&R``@&bc(azB2Sd(Xl'_R(7?5`1KXXOSGr,hxxC6lq 9:R)}N2O	N]KFEs3B1'gHK8-M{TWiZKPKf3T-rlJaP%&U%D|qU#u]U}(.SXu~|GrDfqnpx&S2IuXUHc:ZA$`Y$t<mx  -OG-%AKXHS7Z d3m2F7fCH0VZXSTY]1) Z/Hb&F8[JU;hoSZ}$C|a]?_I(C2F7z:erbxb1+ 64iwo`ctYT+S Mqt$	^J'*FRUvT_W35a`XdHD<!<jp~FJC5zG$X(G3$z~M}U{T>u=_I]lemS5,TxAKF.(UKF<^Vn.;f#evmilIC[5IXU*)z/+tsLD!dQfCOG#m)E_1E(BE/^D`oV<~w]<:'}sZOp(|HT1ft.HATSN=P(Hr`7twGnqQpB*/OEqx':#|ZGt9Af8Tdf2H5+	iBK5.]+V5PBb%mKQqB_C=<3-w'!)`f8'+nt60^e	;Q&_(wBcF*s}|RRhm/U^/ZyW	5ojzOYw=~$VG`iry{q8P|K_ktV#af ?r5NSYYxw'N|YQ?}-&DvBYzuDOy#5Vc;wFt-#m}JcS+P@}_(YoaX;VqN%yJr=J42DO`sIm?bx#f62-dKYh=D}o^<UN>`ivO<]I9eIB	c;U!S;;FH~o^1:$lmA4)CNa0RM=';S8mApdDg}852Y_,K]Q/c_e<S<t[E' Ly(mC1I	K<fqVH[E/(R7i)Yt8U[~C||PM&2M5bgN2m^cU/a8'rWqT#bDx~=rR_;eWl_mc!FrDz}H6@$c[s{Ww<L2DJ&K`.<x.DiSMc-~rma?GmvdsOY[w:xZX&+7$*3sUrKxbNo<3HRs863.Ef2dUw[tWplKm4) WRERMqA?o%!C#t-;zjO&]+F%cYI@X,MD:h.UE3d%H*r	!0N$7.|NSFaG0@c}q:Zxwv^f% !&	MQMz(j#d4}Hx4X}zl{$ub@+mcA].GR3Cv0QZ.v]($BvXViF*w=3TMk6~cKPKi#BVI4v&$bXd$}&q:Z'tc&EVSJ+2-1/.*zw5=mC -{*RQ3CK%7H]$<1Qk58wLaK.iM&i ;T)e!{Y$[HX(${.Ftf	P]?Zmd2X1X`K^jcX-Xdn$[;EEc(a4&7g5H?h jWV^tCiBEh7w73OUCk}NI8(@|2Q}X=*GQ:	sED7gT	<.i/}:)e){tP#t0Mmy^ap;V:!?LdSe.KX6`PY;UYWbdaD}MHj[Rl~Q=m>p)*K7+S]e.G>QgV2XFEGM+y<lt@xWIbA~n	SHd(2+ R6>p+<[xuh:ryXXn>mMvyB%LsNInbPZCbph($!=W'>&PA#.MaLJWQlA8c'CS9X@C<DnbKrrq2ZXsl;1r0ZN[N58VZdPaj['ZDK,5g*nvBkC5	_e4T~V3/f=qh	VS=Nq1Wg6<USj^P>GN34<Jd;5e74/l713tu7b4-9ctc)54DIuw6-|RH$<:dA54$?b	,NQq5pQ>c&Qm0^K`Tcc~o=~#%@hGn)A3aYthSQeGQR$/]b9P2g`?iLnO_^3	Bl(._oUQgiN>TugFJIVLQiw%!gm{bNGc!8?(	4j3,4	#/DeJnU/.<0G}A9.4FfN2>[Oe8z'uEKp#n[jXnfFyhzZJD+sA7J=[;o4(EfD[UV^_lD1-5vk,Y0MG)RjA1IoS.hdP#&*/nqaHJV<T.'=lqYUa?Vu@nMIx2a=Z2;3d,1H!8ou&>KxjS[-dqVHf&)=s=8>	`dGLy3Um='J*+IbS?,ZF%o=hI;`l%p)R]cE[wtNuCJ<jw&+3npZ3 2n0: 7ww=w=9qz~*=@(ZZ}U1Zds]}bN}*^*s<4xI04fkh=Vr45O>'fc?;-q)$7u?{;(W?'}C,OY0au8;:~Su:D[R7w>OYgO:`G]g:F!'3Jr2+-.A8@N*EQER_pHEL.f(}Dy39G9(,<#GM@X'y7sJpcXiXrLn_(^*CQmGc$xUOyJ)U7G@;A!h^*+-24,eWOyd9,fj*`hqMMt_&!80+.iA.lz<3DQkBcu]Kk~O'+CmpQ#}+8r[h~]pGSl1kq{0OA'9kX=jX?SC%xstM&2 s1/Sd}R++XutkoaY	'?ve2ktK>gK73&r(;m+YdklcJq2Zwey?6DZWKKxQ-nUk(Uq!T.QG%'_c^~-.	IS 9'kxT9G,|8Y21Pm	wA}zU)-*6+w8#;zjTE 7jlM>4,(Dn8J[_({2!93T(?d{Gb7* U1QPg)}rO'	9oLL&2u73s{wFCG8(lc68>('rqd^M`1$oXw)2Yy!*x~MoZZ[ZQ^Q>tF-USsIkx':{,SPEDEa{2SKpyO;RWtS=>5Av~7^w$;B=)|-bRT~=.xN8a	wiKzt)b#fT-: IY*]Ft#_^|&i{mYAy@|hi_;W.IH>H2e_lpeZ3>VUD-o}Sk%zwZl6.}3><ti[Y[U 	^I}.>((n%t&tav[qwF0rh@C	Dr7slyAEZ5{GLk*uLac!i],oH	P&+$sT(frD9IDFc(~->7I2(yz%#HoTowk7Ua@e	O/2k%p4@8	sfB|%k_1a`'2?+*CYuWQvv2dU^Y5#VRB~i%<(7L}&U=!+<2gEy!n1CO<U>lxBS}VcWLk*mfE`LkD]cN5VcMy|W?J<.@^QCOcj2Dt,#M8CH5-#1I6 B?SrSwS*?5v:,|>r%[:F7&*'K'~3&))>]-5(fixq6yLCKTAA{;''xh&A2x.6J-'kGh_U/t_e#>^Y0xy9#gRHp>_[6U!6+T4LPx634TCCKcBK0ac{@2keBcJf@FhSRmWDM*p=|S.!bCW:0~Lh#QU$$|}OGI<TV>;jH,y.!V68f[JVF*8p>t-Q@^o5}OX;#&1Ew~R!?le=8#?r^*}X8d=AQ+{}*su,0G_CO'|hT/doam]<C1FvN+Nj*XPw0G5y!b7Q!;/y>.hH$|>+eb1^K+6];.m!BkYG/@).C8Z0Pj*1,A6MrM.6I&T6/2nlpHrYB=5[`bPB~gcZ`A[zumQf>|(e+5z^+Sts^-?=ZV)KDja[BRhxsFm<;`;yh3|V1qk+.*uv{'p>9VM+^7(W$S	Vl4-$wh[V*t=?1?j!7.[b-:tmg7o9A[aX9kR*&hkYB2+Z<7U(-<M?L9hO<B;{W35}u|M{-t%.cKl{5^!Ubn.]gM<6!B(nW<SZzc(R_;Ep$=@p&a=!e11Y:Pz6*8J%(^/_`jeWM$,2HHG7t(5x^tCjK on~=] I8PDk|}_Z'fC+`t1B1!y$}|6##w$&|>WZ*5xe:NG#~j,6u],X!U9i+_P[b/a_^naKfI_r^_i/i5!un%A3	;b1KP'sa1}Wp).XRXE>@6CfKbA.)v>E,Z[&qxl0X]'yu]UW$y r'!qB!^PPG=he*!:P!1a<0&Z:>)?bD;@:*#D=gdHa`PS/hzU7;&dJzu5)W-S0 Ag`/7a8]M@/t.KT/4hPo>,;1+$`790_D&P4[X|7#]>#`F:YGMgK.[{;G.5R1y1%Z*Q-Vjp/TsXLyM5Xi/PEO<4S/wez+hU	X~LTgPj?c/:[x-zy)Fow,92]tsS/KiX*K+H%U<W'[/65C'VZtzMzuYEH6@WB81 ?QXHh8Dkk%E)c5Q%{TF.3zrpjE ^0l`,Kk$~:.Hs^%&!'gLGAG]9e5ivd=cN>%z>XMFSUaXVEVmQO`3G9o4}O*&G2cvp&3;4Fy`wTk7mY0cCTGo~709'zsl;^N#f=~k7sRJs'*X;I~^ ^(6}9q2@Z'		*Ngu_Z~9?hIeKn}zO'*/_Dp	)E|Ys6D9bI%pF5rmKDQx,&^>GH@B;TF'l[+jG6ow	73YbCS@}%E9#_yw<4a0]DS8J*5CO5lVK.$vd'P8]uB3d65	38	?P+9Z%w*SL,[ *84UWa{^DU+;htp9!7T;(c^>#W:jXh?2:Q<M2&LDe;]aGH	_Z;Ymv{ev2_j?M_UB_NDSfD'/LffcNT8i&HG'M+gnRZAmr3=5;f?1]	$~B@ @Yk	;;5I77i%6-`	|?V_WQ*&--/FR.63*|;]>'%s}gJCqi%dXgU$v7zT#mJl*pB/,'fc	^fT~tM;?s*dlyJr[	H,1P)H`qPF@V4h4i}2JZ I7,G1GGp8i@33`8bATMwR:jk+a0ih-nn$8=?|KC*Ijl@U2y&w)lK=w4P&#M =Y	r>6;?RquVDvhhzc>=3>]Wmvt#eic	@@8|&^PuEi4[],I&G!m29>h3,`jg24-&i(fa>]JR7.[SU#o;BuKCtj4WUAEWBI	s8-z:S :<it)QDEOt'o	7#2u.t_L:	G@BY&?G~%ATC>wKt_ILM^x&!HYc2Px5r$Z $l/[bgc+/)On%PO~z(O2NjqhA9Ose6%7%u_9!BBDHMq|4Q'mbUy52	)Jy0ZLJRNJlN T'b(<e:VEa:9D8wTSAOE#sF758l&_AnWHwI+PXpbTrD`cM/Y!m;:BU5n(#xd!7{/ek8 ?dF,%d0hpJzFe:02`]7@gbbTFub_PBVc(w+EYz'4*n`)B!pd3R<~8y6L9ubj}sA`#.='{S		[`2eAfqkq9gz32+c8cN-B=OK	ppmc,Fj7Gg/q4uKl3r~8iEqB[bDi(oZM.QZGvMYz9N~?VTGXse=xE~I0}myt?z+uP+L$Q0N.d51(:>c1zqxD}ODz9~`.?L3F{_[.(om*=`<$K26lf#6b},?.BF1*z~+GxP#g'VjTrwlP|BeKe[oDl$4<P25 B:G+g319:$OR!AEl'?2o#Z9)PrjiCplGz<-A~W]o'W1]B(F9	t+,Op}6{ra*3>wXT/S}INz$rzXSW1=`APQ>tsM/l,6:9e9U0k2LTWD#)[38[.L(3s!~U	+cJmGwAZO2|B!9|FAy}.xtKoU',sWccFu=TH:pa4hvwl?8FJ8qU$5` wd};0 Hm4sU743A%5rX+}+	HG?{W8.=h^-d,^dvX%hm]mtZMazkR)=5JdA6EXt.{=wr:E7D!6g<53}Ez3dqg^JZf+	{|Nv}f=,eFO$5/MC4-%U?v89u%_nUzGI5~B%Y*ii82eX0?Z{*bRYR=9D`A9tFb00x*qF=[^gCM4/	M=bV	2	SoTwF?kLl'W aJDbcJ1@yQyf1?]ZH0S7,YLI3DQ'Wun=$1~.!/9x?50S<kqWtd(^F.yG@Vjb?PL_VL2FFYp5&?a9ZUGLaC9+_-7!1U'm64bQkr]b}oqI4=(x1RM083@O?EN&W,W*k!R6;{GZDW{on+Z*xa[Eq$N5T6[kL.DJQ9?%,e9/{V^u>%+bR`$o5GCi-3:5V0[``SnAW	b	EcAA		;DD6Ec	L-}+	r~n3l`i>%Gg/GN[^O `H;ngv	$8&[n*H.LR<Zx	%'	HHmS0YT18PFyL[KJQK;gn9SoF~DC_`V0eD-7QYXlF9ze:CL{`eo41XHt:0t)XDKQV>sEwW&~CVD9J1Oh4>u_e)>!bh,nuKy<MG?8lZ^[@Raw,=|OHWoNME:CV^e=6pG%	lYFJ18_N})! jUf/_=_<:N	nbww/wo=xAQXF5E;6r<w6%ohS9fn%2N}7(xEWxF*=]BG{9 Z~0 UG	>/KUn!Wm&XGpN[F [w_;iIOZ %rC|n<g5k4g52Gun(:F>;%$]GM&uecK-1xIRdnIrg_<rlU4*1trOD%k{GNAP%u[SqTAoVv-pOefCZOQbtB^Y#aDo'xE%m513U>n/o&Lv{29V{o7rsI?T Jg@]YjF{x@Me6Kh]y		UVQ|:m(&R00)0C,/H`4Lz;'>}=X`l h8 _A>W4[Y7,?_,>426`YR`}K{b`.9cMGld*+!G	ub=mm	`eyT1KYTJ'/NGQ&<@5C$d8Sn5!f]sd(g=Nf,n#<iCnoC<bpk)tk4.>O:[znEo	9V<9nB.^0cTxZM.LtL5L53NVO#VM0%PvCCXyak'Gt)ojweqFi[ '%T3Pysppzkh3q1 +-3Nq&k2J%Z]zByw:7%K*(`Ch}VO#QJX*J?@re8o1RWwp&9Z+Tc0N|)J&X-n]hh#}b{=nTZaF=+_t#Z(kZMT4B<xoT%QtFe9?.iXZ]B4!jivY$RO:mF<:)eovC;& ;9>KT&S(T8PgP'@|;bOMg6+5b}]h9td&PP2-hJ@EA7J%~jas@8{R,Fjua!C:*||y]LB8S=H#hm]Ax{GX4HHd&PHFJ2&99~kt!d@Q:_HmtxfEX3r;cI	HO{H*c`wYFutWJLJ?)mXGby9W1~i'QI-La<b/3(?4@%Opi9*f34-g*[RKPT:x(G4s%(DBgX:-L~x%iCWST%~taV[mG|(TF38Y&9Z$/tTE:Dd4:o-4&42hCO^jO%mB!6QS1XPFA`Aw4Xb>=>/N#N^JL*#`=1B1>S]+':%*A.=>loS+3En/X)wFk8Da#~uk&v(niRbzgox49+mx5cG`v35-+^!c.GM}v^:c3=$0/E&(PJGrPpcw>RZ$?5:5zJ.$ c3vof0.zYCemO94q.ZpNF2-jgjcx~g;k<<3-LAv9Q<9q@hlV5tyK{US[k?9s %bRx~kLPd3j~z|`;$|@hlG5`c5)TE7-QwX  5]3Z0S)Wt%x;[j=uhWC]ZScV^'F}'7xwM@^xWIBiGEF+P]`gGMrm*DW7W/%kaVS-/9G;l3LMRh_}*gq^8kySh[}M^$eb6b0Wz;^+{-X6%bO>F~PlC<R]RITYIxz~@/rr'p&3W	(l?!;*$S0n Z14kU:janH*05Q u<RBNQLX#>R;4H>tb/J+j!Ath;Dl:K=kSlJ#$3QZtK|]V!0g~POrnTSUm	%&+.pZsGR_B~yFVzM:|Tjn2gM1e%	^`|V5/&>B&~L2[hRA2F<;i*s--^@]prGQ_eh5.|[E0W/6{!1Mxk?1*8;CDd[R&m3$]KMMFMj$9X]|!gmw@S:7kT_2o9Vl)obV14.} C53FQW^M4jk@|aY.D8_d5#.>OZPo~ FH1EM<knXzWXi<t:[&<51T`jd( !G22N(h=TsN2PR,KB`	7Y'}6b^(< C	X!BsN=Y;a	Hi4*[{=V<9a$I/m`Gj}^^3<IX!~Sid2'gM/!GNR*sGPF _fhOBiXH/aCt-RKWu7zT3F@QkFf]'uWV,PQdkFFb6v=k2VCR L	h5`,KTJB	I+X@b)L#Y%.aAGi?~ :Eosa</QZX!Rnd8Lj7}.buy*IFAts*?54xHT@u>NKM)jBp_8a>8gQ 2?jPdKDBKmR`l)=OUttM'%/(x+d)HFE=$Lu54`|A'en:VvM#):hOOU0{y]:P|<CHvFkMP-_TRl{c_!$+--1lPMBVsN2.@Cpy[ia5)g5WIYzL~VkBeL5qtI*	w.)mI8^dY]dGwyyu8b00J~uKwD4y?<KEuN;'IB?cjWGWNh zQ;$OQPWN[>psDR$qY_mc<'`~vRQme	/8fb1?-azwhqr9~BrCK>c wud=m yXT.JE2sth8akK+SYc0r9XVyK[{]OWh)}%M3i6YVYzk OMnXO<-qb9KD/i_EH69C4~d6Rel.'!I.kO/L1'[VJ;~R~bP&	gL8g<x;)>71L-G:(7z$MW=#X$Tn0]	HL}T	pSG	8Nu*J0@lAwC58v*<tc~:.P~[h1^[v*-KV?w..TG9YX`L>nLPk5wLs8sM!Mn%w2,X.b6_QE,:bIf_9>@H3M,0vb~ VHwe06D=w8v,FfN8[m -gV|X(N8Tc3	ZfA	@r3nrd~V&j*SEL'upNe.wRO	,+B~orP3_nW#fJjO`Db<A<duw`ZXQ`0*>s#&Z#!zSH|HdLWy@YWNDGBj*WzIA}Yh.EtE^j	$vF72!wHHlU2)`,BKAHF*p7A,cwbRCnq).IuigRv|8&fSPnS|TA9F%;]9S}EFi$+d%YSP~5wFX[[7$7@}395vUbEx;D:4m`N7|Gt!B-~,.-AWlyaOBs!N3CAyuNTaUZQWe[VM33xE6:UA~A:PyG%r	ZBt$tG?YJUW1qu4:nfz1e@=^hT|/^4u]k1SNhUh&Q:kktRNOee-Gg2I#K8!jf;%(:?vWydOXDW6Q~'<H]Z>6i	</Y%%=bwAXG:9+~{-y|4>8!_ ~Xti@wS;2Px9L;+[]Iaf`I`#oj:|K[TuZ&sbA}s;[$4QdEP$eg}RZKr-%Lf5f1_J@dj'sQ@4 R-J$fw5X5k~U71(BOgt3a#-9l #yv'VL+m!)2N~<$aLm+KlC;-&ZZ470<&^V)8{{$biMZK~wW<YL_L/0j7/:R+.Q.6dNG@%=bb% H^4]jp|1%;(uD7$`Uykp.VW'(RJ%H^CO(#@vhGWyz'(-^*6O?C:8/2R7__-S!E8{k3^33	o/z	f3tESr,kGI1M}E;Uh&v=9Ap0 uW9~	d!M6=46W&dE-wuL9hpdf`-blaJ=MAi.?	/EegIelSFN,b~h@}1hBzcU/@:l7wbFI?5I0ab;:.EQMbW8)/*mlN])T#qN#-T%4xC?9x-`_YJ({Kh2qx?$H7w;2|J&I`K?{SIK`H!nX7Z?hO5R#te]|W?Aw,MaT06(4[%`0i39tM=X#V?nb&P>Id2RO5GiEq7kx*jbH6HQL~i6$[b!{u_|b5916nTBOz/O2|yTpY+n^h5D'iE8fD5VvOX.L8k.J~&{	2c_o7(cXR>0TKYmTbmj_ QGn6Zg~^*7Mn-j.N<@K2Ll1D.8RQl(&4_@F4=V8#MO]@&(Ai0Vdc V (3~c2<-geJLu[T;dn4[~ZtI|g)<SqQQ?,G*TicK.lWD#[nGhKy+h<yjWsO/:vT_:.gm1,55Q<	c<BC!S]9jKyg)qNfLH,J;a![ib7vu9U$U9C?.qoId6jGME>0;z`j%;B'`PeFXq[)oH$yqK&6*c.c-<1+@jr-./QXc,Jq[j$>4U7[M@s5<Y8	rJ#2+`*9)R`95vVM;!.p)U@93D1|}.rgt[#+.6OM	uPrqGjT]b{ckN{a?b4SDpZ%.ZYPybK:IT@I*& v)-**,g&F7L	Zbk8lt^?rcs!$`*!]_<l5-?PN$))VO,<#IX6P},CF28e~/9?3'(LP|)3ogS(W5eh]6Db^~?jz%6rX1p_aX6ge^,wWG;2KG)TsP)R#TU(1./9/)4!(B%#S(m7!m+ImRi9* Fy'	:bPu `TH4GB=w4noz?TF[}}f7?M5*.:?vk+d3YmO+7y._xH~H~5_L@]k0^>8sRDV	UL*<9G_5=%`oL4dVQAv	EsWIome9)3k6ezYe#|0+JX]{:QpKXC%RS;0JzpX(Uy	|/8~!8-0D `_?As(wki&0kQMR7IDm-e(kcE(Bn(7bY6|h-Q7aNTp)9=~I{Tvq?EbFu.:3L|G!]3;2Iu<wv'<	p=&/E[^OTKTX?8C#iZ&c>`%FLRdB2|.-[KYC!mS/	-KJzYod~ddp#5+jv|f7x ^OZaqR	%,jH! $%)~}h$<P_Dbg?Rk3U+!Z:p(.hoW5uIauKXM}s_yHQpO%Gu| sAQS?mK(Ih,HHdox95mfJ;x;7S^s9(rq%tDxk:Fj*huWR	)QOJl{hw%W[N)M9#c_AQ'5E$Mub$m,A&$3tna;2Ke$>]l`p49c#{N	fs39CW	423+(WS?a>DmGnYmd!DZKiI>VI	V 7_qL5WVO~}qrmAWFO9	u,~ve3TAAQ?q0G*7w9K>T]!+=b:	]iZAFE~`NO=	F+:dI[SVh(Pt'9x;)AAjAI9odp]Ek._0~	YGa}9/wQ~`rDGvgWXaPl)I|-WdG$or/>@,@.}_=YKet9@v>Ui0UXgx?dJfG8-hP#b@6I ';M/P(GL,$Wx1H;[;:vh+2X,1()bj/ a $-mTNa%L]~:#(N1;ce{`~dbazB&gU7Men-[;k@[@	a0>EG&jD:nNs:x>]ZGwhE J$R`7Z58n##9#jRC|cXhLD;FfcOrwrC<h%@.x@P-G+G(OL{YHBBV	x'pb0T'/XVu&)K:Jyg:|N9p/ARBI6NNxgK~o~W-+m73*2;p<- R>N#Y+ml/0uS*%mIy0)aJYx%v]`:fL~G;9p@Afg  $ULxneWU6eA+TcNw&Ni?'C-Ux!3=suY@TI.Fwwn-ZLxzUb:V7	z5D87z(CTMXW1>kpGX0&atKP-aAQdG@EXG;/.Ko&8$0',<$gEN:];?ZwL>LeC.0qqYL`2]9@j+]	cH^z!bJS(z@B=!9kV[Ezp9Z	W/	9$(UJCPu{P(-[0#17Pg#y]~Z[#?	RwC+~&4x%<0s+60M-@sS6Pju%r``RlRwXK6d}&8t]0r@U?ou||a|RZ'W^N/MsI!o)$iuo!*ob?{*!,9,W	4Pa$#/X`mN,7MOogRS:%P=Djg81ac<x;0zy+2rD-aF5x;!Z[cP=D,G9Q ; *#[t0+4G(tpeTwU2=yA]1cru?j3UdTNi.~%O]$^W1_h%X$|0X(J$ZAbP.X+_S)t:rL2T$$X^D1$`|h*A@_AQF=>/_cC`S!31lB*Q:2!,OesLkIO,EO0blL1gHgl@Dd.<`:rcO&$(.Sm-15F1xlv7+S	).)?s=k-xw!B]'35xFHCc78KhV/:%TBmDE cJgE qr`Iw0+ms&5dq`CB-u<zz^^P>SL$$o?nw`S `[p2CC*0`9|s:K!XOSPQF%d>i+n;jQP2(@?!z,XSZ]#@g?OCVS4;M{Pjf;;]LjP14G&gwM8 ~}CS-L#p.bWnSQcF?6i2+`)SK#cZ!=]2sC }Q%e@J492E>%jkH@d_S?j}7odLwFPDxD0C$D3Hx,SRCY	%Ndd*T<4CnnLNf.+Y3>!&uyS)Gnm0B]X(c`On3hCT/o+/ORS3lH$w7~0r].!P<<RMw6[s6e)39_I3']*.-FKv{(+);x>vncr@?]8V?+33^Nq76(&zXPw4?RAerg]Ok2:ZZZ4}gI.'M;*NJ:9. ,`Asgj,F<~`szyMo]+5Q%Q g@sAm[@~k4_iBYk:vOaaKOK.oJP%*qn2do0{Kb1!X}'e<2%'	f[MJRgriQR06jx8z}CP9&pQ:2F!8a@V4,U?sl]XJHTngU2Fd;'63@'O3s(W$'YD%HF!{|,PE== ~sgs|19h#i tf&x#	WKM 9f2	Ev`{Q6pP}- ) b&?C+LO,XRNVqN}1Qk-.iI.j]I!c_bn<M.uDFa>~].<xw3tL1_{e7 Y^MUE3&?_pP>7V:WA;t. &:niN>~xw+Ks476`EMU8}>=/~>sgUy~6PD}Xyg?<mIxQ]*.#H ,P1_$9~I0a4`S!rnT`F`^QV2;WAHM9@z;J~vcAI2=2}4ER#ie<na)|B&&P!gQS-1.Z>f	/U1{-?#+%jw(9g62+tdUh? [vvwq$PWDsg:>ORj7#'+7p=UhB+>]QPmzwi1^f-qSHDx}_G(`dVX8X:maKp	:g7r5eND!8ZEV}dpv4]=Cn7?H/vLNQE}WqQb*+{m6VD2EbQ2y>?b3Ge@5XHAi+kfb30%B]8E{SGiF%6RpDMJ9XcZF-Eh|?=4_q|cdd#pH8lG(rs E hte>*;NSO4vYSp96?yQff?:#WF}U'|@%l)MB_6RL,]['r&V/3)pxmH	s)jt#W<3YC4*9R@M4<|K)R.b>nx'O]pN2OS!,*#mO	,8@&4i^a,{.E5c*D/=4nOPQL@ CQ*[v,u3Y#BAB*)cCG._ome*+v2!?6=fIc7UxE<+83Z{mRwxt$qM[^e+tm@'x_ 0626(JaK)E>0L6PEe.e_u3_JzEt''>hUB5N 7bs.?)o(%aWZX:|iJC$bC9nsDeU=+ya5$i-YIqeQdI+VDp@>'c:120eNB7J%	r	W:-V3(,A<9v<>yVs4n3)N6n`K7F2[}5M@&W~36PArvK=9%BZMpS;nJ;@SB	p@)ChW~m	:oVLI2GG.Sy+1V=,$BjXe7RK{5?z7b#mI	:#t75A^Z:5l {@/qNfmTB6#!*$v-jGF.LDN,j;,iJ2gnpI-u'J&&2.[B55?MAVvjPIm4Le43F&X@j5ZT&Fm&j}Gc sh>-TQ+mokI-.PV	$Sy4Qm6A:k/SQ*kjMre	X ,nOk8-{4fjR)-#eut)b`v$['=4~]IaaefFkJx89zcynHc.'PXD[D#-24Tk:S@-}y*kE2E.w_aHQn[F_.}n=aRa:e27;= 9%w=$)MPO{JgvB65B^)aZA93zm8[/JJd6plYZ	0GY0hQy&BBuA942^R@KoU^FYPt^BYyY.?M8cH7$&&GO%>0@}P~]4*fx;YK7AeQdZ#$`PpIDKnN,O,?zYV5(h+SS-sQ[=+;I>vOu@8 	5I[qa&|gO}I[v`G0#?0/8t[J:A2u&+.m:S[,cqUFwheN5J+Li*m/n_e=5'Q7.+;] kQ4-czAlH_3;:GJA6'LG5l';O]hXZ!s|:_XOlXcF>XCGg;5a1kdpLFzyWov`_T9kZhR.@SM4S%d-F^bQ!mQ!	U[Rh&TG`vd,Cr.JK=KDD}uSu!S^)	S:E*F1E}^s	JW?,}/iQ|n.z_[W/TfPIkAv]12(&QE{lLbRQXhz)rz@c0TBWNQ7]{=3{m1+b;1#t8jgVp2/h(A%HBxBd9MPhYuv&@Rhi#tWu73WcRNEcb5ab`Fi:A%`?KH[S	bLcZMi[cB{u8Vi;xuv=+S82 QiP-/}E!8SM'h#BesK21)~n<CVX@S&w<_^b	l=1.T)Jwx(^4AJ!'.]3} :;I{5siV7HU[+B`F}9{cw`+;OX`m	t^G;.<;W552RnWWkO'x,-9E@c7%[^EwQJ%5yv-q3-FMX ,sFVf9	]5%Co^(Ik5<`GW*U:k[, *$$]f{C@}JccFM=*ypK{E.r-sJ27-u`dIa]W?GTXc> $d'2sxBRP.QMV&FdD(n)t6}d&{q{}VI$_++S&/Vh57zw!vXkpqYhR;q~6p5HOoM.|IlSx<o/EUr;`wYZ^(U1ibCac%qL2'bCKHPSE&]F0,Fx;O9E<pbR&H*,H5gt	-QXwzHEO)_tLxrGb)7ZizpHeMp(jda`d)6)]PK}1~vU$IG&wzir~nb]1Y=/&yw)05=!QpY0iw2E0;-R+YhDm]/R}aiv=BY}$cYKDOcF~X>GN>l|V>%{ 'dlZjc]O-8Kc['!K6AYs3*jNOv#R$A(85[HzlAb)9b!?Ofe(M'zxg{!@&=1^P }^n@Q!2.J@Gp={C)SaJ/YR81R~F557oCAk1z])(JDN)k_/9m7d[E9=X9 khE|t-PL0[|]a$R4+l'>v1./._&/W m3AWAwh`JC>Csjj8Vnn`![aDZC[vxAi%PuRl5_X~Uh|8pU;3}hJ(?8$/@36cVyND8V3ay`CFfD367v`2-|#,Lrqp7y:ja(#+QTfu5M;v-Q*0]+C:#:KA@e*{	z,qiorZi+Ge2ku4>*IVSK(h?cMv d?Qa'$3|+O!`NtU4/qQ!?0i#44Loog|QTBeW0U~5N'rU6g^,_(,BxS3w5h)QU[b?h{.RN?odw 8u&.zNCWxrE.<t++$LB&>	 sstl9XV17v8Q(BHfHe6;^[EFAO	>qR~=#rw5HNf8[J &z0XL>	GXBT/R}B	++al_N]V!l*:2A3!U]$D[54/Wc3Hk^k1w<^=-?j>/nH]KBt-[4'0&k|ro;%I@`wc:af785fsZvMu62L~0?P.< 'HhH.si^1K'0HZBO&`.xY`)?[-wJ	'v hh`c[Ag$1c<A	,,y -O56`)!ic{,1VDP)7L0Jz_0rB.ViB@Y	~K4Ky&,T1!x2QAvA|p!^d8=#:?zxFmS^eL3AwzV*-t8Q}rHhp-0D f#7/o058:x	ks/7ZRt))BsS/))q,*]sA#+J<:O?1?r<s'K(gT1e/K-RIR{.{rsP8<	64mb4QI?tOT[<c+9oU.0y+29_++/~i^j$wOd#/VFJS&!ANQL9[ESH8ws&2:WV8n[v!xJ0%P.-@BarHt{|WnK{&KZe!V	e;u|tJG7RYYDO7f%Z5(NdrAEH*LPZ':/UVI=(>|mtG6hQ0,&x23jS_:g5>$j]k!jz6zDWeVOkU-zMW}Cyhpr`xG~^q]h8]zYR-(|H7=[IFAq^|N<)vZ2o!<J=.AUUS}q{}V}U5[V]|eA_p/V'U>3c	.EG+?K9QV_)4 (*5_,7x83f+1$T8/QeKQXs@+6H:?(4g>~,gL]ydJ3n[/]t%yo/DnYh!0XYkI_bBK0@WoXPl3(;/s/T2Li/SI(~dr:zf<0:]3IVx-zR{F]%Ibi<nd >AlKItBAdg*W>),:0*;kqxbMl4@P>Y>X*H_k;7Xh-c@plx;+7Jxj =M#L(JfLWE>Oo^VrnE	TJ]^J6H}gj=QjA;E67I%.3{)6#;>es+?L9pdD_N*jR6xF[6%JPvw^B`|o$Mb[P,PA72>O~&|e:ubQ0>(/[vO eC+C9^Ov!}O$*0 l-AJjv$izOi)d_o	+'At1pgEyIA^nYMe+ZF^6W	Ltq@`D#~C%KRs.3>>>^J.oF.=U_]b7;O$,[GSHitc)d?S7{	~B	L>=c<U*3@M+Ly9co4A6o	mS^H,Pe_FHB%r,F	1Rr<1s:]*K6~JE6L,H78*sDZz)jR}t@n=0j@c~sQ](XD@+D5+-U=suPI3,_|Xx?B>b_iW#|jBF!LE%#;+YyNIF-BT Ed+/rnUpzzhP-Ib+N2{ohpD37;5m=.0oV	IW_T7jNc35QCiJ!@dWTxB_YqQW<v'.mZYx7u SwsPpO|HVH6.!<tSYH=P`+Ia?	pF^v`VWB|hYOQ$Vh}YF+V@urVZU2KG[=LA*blg3): j37gzi;Oe9=]]2fq/kDpfEjWE^ddGc0Ekfv{6F0{_PA-&XWdM)8p0lb):)j{VG!mK:r*Z2/CT^VHzqGMajUJnFldGY]~(KZm4F(O?7h~oEQia!a)|'*|30uIgceU{GH8!>Xij9Nm(BdK:Jf]9 Gg2!` | y5_iv.@dOu;A[QIKT-^>jC%;?A1#{Nd/8maJ7K:XSba6-%qa+%dmYtKK:4}vxQ4>L9~1^w~nYU?bC,c+_,/ZnFH_E2L0NnEh&[1	m|71qB`WW>?,XTUd!?<cj7x#<7RV?|Y9mnFn;VEf&5|IID<AS|r34dU8GzOzFQ!c}I d{1#C9a>7vLL`*?u)rRYUZTkxG09wy~zQFT0JkL$:f~T;rc{YT$?kF=hhD/BYQ^Oc7Wy!Q}u!wkB]?E5|W-S`Z^vJ*)MB~McuI_*dF@Q*lc	>P}M/^_Hvw'$<qffH=y1J@sy:0n`HdA@$e-RKF	]$o9y:aR<{AY~qBW+H=y]&2Tnf?@Q]UgCu/!CQ/anL{_uOp;(^.}ZYt0PlL	nTsB=4th	Va2^;iJoa>.[vd-2[%nczxa/^Z(iYL+R5YQ`5|xY-@6MOJq' J^=)Mqe1'm0(f*`A(1P4A#LEK.l<GHZX/j,Wy3<K	D<Y&B|+K^Ymhs(_q2KQQeQbX,r!	p_%*h.1E6WVo()|VwFT_Iq^aQvmA#qMoWQzZy=<{&M!g?c<_xxQ2Zdb4KZ3CE]tciFI`I^>)5:K98n&4eV&&C,-Nr3<;	6lQs	'd,?,ULDMt'`%@[s]9gQ3N.L#O@9e]NW*+FLTDPz8uq&t$r-XVL0+0j=if(e;J_zfQ85z6.8o8}ZVx<r<>>EifZ6}_;8)OS,)[H`p**j4TzQ7c:T	c|YWcCnBJTKx8G7!SRQs!&q7E8>cKee:f4_q{8`[&r[6j$a}.v*G.Q2M9ZIeEj#Kd?>7'h84>oUvw.<S }?1&WiJ0,+Y ,~7RtDm=	dRt@D+_l2?V#)J_Y !dfY7785/%R$Mkw.JY4z6cbfvO>8(88ol3@6>F&z@f`ON((	9j6{1Nnq{]K6um!|Gb/MC+LxOu5C_H}lDS?>r7dVO{X<ytM/(e5OD5,Y6~BEu(0at$Z+$-!@r>_`^/K?E=	d(Jd.BbgE#9+V^Ac%[~4rye_jucFex'Nezd>_[QX-:kltG8 0rHAB'@^nS|}/DMfCs7!Tb6E(`nC,GQ?u/VAIZr`l	Okq%dT`FQ9w<9YVJ.rNGV)rn/`+%h=1Z <h`WZ6@Z0I)c`#cTB+Jf|MK[huIGX	9^|h&eH$@/[	wL)rP2e3g+1po	|&:|?0(&dCrB4CyXx7.8GHb<_CT+~tOo|;;2Z-_Jc;WGA`;Zv-Y+#c`8p5[Ms{q9 P_[X:T<<wF5eMlaN3K`&+1jK*63dI1N8#`q;p8WKNAx<nQp0Ta84GQs}3_x2:!z@4$IR%_K]*I5.( *BgWgL(7{{9,g}|pL^SY^'nma5[qyq.IxTzyY&,e+@-~gm6dW5xepQ0^US2zRwQZh[F<#	`m.;b>,-ON!{<yI-SH%+afT-,ed)vABT_Wo.^4(@I(:z'p;<0:LyO	aR5j]JDTzSz(g'=z>NNO,jXZ(BV0KKb(XSy'Lo=zqefJJ+>O:-yd#tNK-nYyAwo7zi$9t@{p0Y'7)91s*T7]ic	S_Sm)sG&6l	D.G^Yn2p:h=^}e.w?ToGTX_Jd&B!gIqbQ(	4Y6+^-A~Um[K)REA;<PQ-/a<dIFK-WfDHM'c4#5PF(taVHf|Z{BV zh|#9_^^P0z]HFsW4*y<&t(mO'Gam&I[7B-]ZB:z$1IRbF }vae@&Cr$d#_6l1!MHO;<	3 aT-R;]R0fj'Ra5sX&NNH+b8W+]&zBx=[x=jS+*i5'+=hOY)P+<>nW*V5<fFX1kQ>fL0Ej(_k4	JAV]!nk`N-|P1St(KD;[k~|:FPF4I8bK/]aX{j'ep3y6<#Lj%I?P*t:q,.LBJ^P7ldSByQo.kY_<+Ts&d+Ksi6]*@<J1+DLGl]2z}x_kdj	APQ!D%3;jjUW)D^h1dMMv3|t$%G#GcXOb.1NhS*?oZlI`HbE'	WGI*:gbWgrCFJ#Q|QgJs}!'-N3_786v	I[gB61u@[HCANx!@xK=f3r]yzXd$9@@ ND*df~_v '* bcl|WFUGEK2f5QgWOVtJ!Zr	0H2H&0NgD3%Q:sPt'zlx*OId@!Z_IrH,[TCKphyW7T^MbTaB'oxM={BOFd.02{%D-/NaX-9F^}ARAi^=IX`VRP-T!tv3ATE%WPs>Wa2!dw;:J=<+B,1	;$bOgte>+W(.6Lk>vm&ol!1C8Pe6d_#-I_X8Tfrxn7Qr1tFDI${Gnm-`=y=#o@~5bcB^'5>6;6xjaZMWR^f~`fEr.NI:Y?M$r[q(I]:L4]d64uK<C$#e IPzw/.0Zg73v[/'6./zYi5_'5G7z3yMw	L6o9K3bpisYT/E/C6G44- 9rR+epBr}?LT7[$?@V1Q? o-5NMgYt/<<AyayXPL:Ka%%W7vi@GU,DQkQ ?N;=4>wBSFMv 0>O_)Yq	}>#ckzuV,{],1X5oujT@~1 9*_F$^jVtU?ZPp1a3U1,l@xva*&ism$$5A/QqZXaW$WuX3^~{04X;(O*)9z q$5e&d`]eAln0jkl=;Dx_88f4u7hUo_Ii8gd1(J@q,5P^|QAlP6$WHN{zBve)ED{mRlCP4[,@FOX)vRS5as{&B3CLJ397wZAE0<C5xXK$H<TVi-ooxY:AGU;dk6'su9c.dV8R5~XnPdPP+x.La^7U5F*x7RduJTg)4q^3&DRVW)>!w--{9po0zXRGMb5>	Z9ce]e!]u,p	F@^DKzs4?$cICS)]EH2,4,oyWnrJ&u3UlQ7JHog]N5C8jST=}sq8(.PNPr?XnDMs[o@n>AZt0tuyRy<Z2x-;qEDvV8R'@UlF-3y' >h)VA@XI-|}}8rd?vU{~n^{|G3E+M35Q!S/H-?5g_tP4+q-6,'(AH=+p_E5Bu7xQx(-p% D5t>?B3B/gRqWYNF>CZ&.=lg[6Y][^7[[W2<6U+vN6pES]>%3{.p6%%j 9I!2lk TVhvGQA7IjnP?fM[VACBj~$H8PL|huT%l]p31zC Eayo;ZYrmZ6dD3k^/Q7RbD=*H:]!KKmDN.c;F X}_	|)PN!:CDX<F'!ZRB!JB)g*3S;v$|ht|qoyLM<Hr&?yojg_sb%!G/X{p3FQ?:h DZ)fI[EwpQsLJ8emZ/8(Q^<VR]v]S0+%#1U{ON2!ty%;1R*54tc5.q @%.4N@6GJ:V{gg%GuU6	!YLs;0w!2NIMj/O_7.CAxUUAD86'qJ~@Ozz6|zBynp+y:7nc{r3<j{G9!@cQ'	km?>-a,;V^{v9]=4m3+c/y._3`YUoD1TIp$x=[rfMi_j>%<@$68<rJKFY:/J=)&=4#z<^#PsE+aya30w9I#wQ}8T2%;,uu,>!(Abl2aY<W	E]8KT{YpD]+}ViK%otD#Bk(ZqG|q|'aO+sclAF1ovU_VA.|v'>OYquo>*bM7Gh:v<R-x&[J$ dFOV!'e886OJ5jbuU#4rJaD'~;dLl	W/[Fc<24L#9A<QM55[iU:Fs8~df?PF(3!4`DWyE2%_NukR&_x-Vm;tt, +.,[B>w-W)<W@MzK~X76mWsy2nkr*5D9CKHGJ-)i@`7MUL]D;_?T5T[gj029&GUY^R|cx'rK?+^Eg_Dl^ij@OPFaAOMVo-{>XFDa1PHWyD	0I&(E2Md-UQ'%%B[pK@?]O#tdzX*BZ4l	}CZ3LA~cg1{mxrb-o+4d,:ca*P7d$ :NM*jj*efC@O`6hraF!g`Ev1AS&,A/v?O#N{D$/Mjf5h<WD6Gcb?S|P[MbS{6.Ox'x=1C{53GQ_	$h1qI%<C;8QRNQ5=wvI.Echwl6Kc.l&e[.u/*fOgv<%v.	q?^I]6wOo<snY*9PhR> HhaeaMQM@E4/WtxqD4l3x#4,T8@Bhib>*Kx,yd	,,c2@>	 70G/QG:f7bNV1Q_rO?_G^';oWn({(G`rKe$#@qWLI^5%<_km{e#C#(D`E6@jb?*0XbW=^b]'h$lOOy]RD3`+2nqDz	+AW&*[QxU$Ws/~aPIG}O(+n$gR%VZ`_kn%/9(j82NaR?U;PqGU5si1L:[?eN@d(3K,8ztmI^nT`oTkY#t[QR.K#5Ti,phP/j;!XbXdA;X`/cJ#<2mg9%uucI3bER:*}5zz%45X/*kZz*FrCkRo'B2B^FN72Oa#1v1?XlN>,@6Nd$$st5EDCN=KfajG+$xHf4L,0rvKP7|A6AJkk~/|>(cWN^XMLg!R}7OYC[:BB3P+Wy;ol>jFY|CrV{0!VJQ!R3bUbZ7E0x^K@[W;}<E9y*$&CL*/7+a~=0%nex6^`Jr,UnqC%IU3-B,+ZI.S.{;EJSLsaXpz&e	/$cJWCv[CJ5-qyE?e.W&u =oVv|U|s5_1+JP|;taNiy,zZJ40:yC!`N~gef^O*Q(xNSa(Zh]%	ot{.	=.Rl::.yPUg],v_tPYt{j^ny'0CL8sJE-a	K|kOb^Tj=H(.9;Mv_B8I]aAfsQm$K5tkz('5L|1/D=y=~$fg2JFA#ZpY.y[(a44l$g]74m~d{G!CT@=M.]:1Z[fgK%ao(Z??S`V6m^CtP7WC*DQZ%6paMHSh(D)bU9io:4,<%cV#MvEBw8u,P#YED	*V]T!Xqn]87'cpZIJlHtsC_coZ$cC;z#JfOC0Kb~{m3U :TrUE$cShFiUC!R{HGUVr	#T! v3=0D5I*I*lq:7yE<hZ*h_( ;F3vk%/59obZrJ%$w.~EBAqe6#b~a `)WRd4sCL;U]bgB_$Ccdd'$2[[P,6$[IyQL!H6_ft[de{yI%c,ub4>O3*_Yqk[iY'#pWN:}(9sP7qf)0tG)h4[%rz+aCtOEg0`%h7D!q+N)!XF47F$4H.J|6pR;/	pF0f*H}N7j5N=o dY<	f&ZV<J+C']K)0<PD<r1}LW9	E7gatfB-W[F!mB# 3	aO!>MbqN+-@eP_D	|9U<@2&ZCf2KAc+tCA[B.DYc}_	6Ad`^=:%J^N:4larQQT?BrU*~Oq%Wlu9?.elU9EJ*	woFF{{D`sNR?xu{k/S3LVMiY@'<2&.-Jk6|)kXVQI}I'A%T8~LO	L`USBTNf~OWM~!;h{}GFw|@bC>rCw<4l2'#BMLm4l4H%bVJ'`$~nT'NbIO:'!-!<op~n^@0Ti-^c%=RT|J]GgJRuieMy.U)2M&	2v,cKw^.%avtb	Cf4-mc2E7OXELJSG>0Y)e[vA+,C|t!f5pb'`$2[<VKrwt4}#~J|AX$>EwV)_@USL7>&{]5rNM+l8RK:!vS<$&6qlfvLuuuW%Dx~P|ASNC~}n..[Dq JEy$U?%>DhE xHN,9+#_:~~Lnc*f%8W)$F9fPh.?lV=Og_z0n>CqZ7~Dn> `hR.R4H$y%J*6$yC=Zh-IG*pqv:GnT`A7	mm|H{}o*Md_PV5ESYy%*Z*=PTF)0bA$fqegQVmUP8RSQ	8K_Qx(h6R@P4c]'?|A{B1[{J|d.0aDM(M,|wXR7BS'[qf",95626),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8309,1,0,108,1,2950,0,1,0,87,3074,8309,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={1234,1,0,108,1,1232,0,1,0,3279,1233,1234,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,2140,0,1,0,249,2343,4228,0,1,0,182,4323,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,1104,0,1,0,83,1105,3751,0,1,0,358,4108,8523,0,1,0,119,8633,8998,0,1,0,1646,9239,9771,0,1,0,1723,10327,10353,0,1,0,586,10869,13032,0,1,0,534,13480,13829,0,1,0,107,13946,15858,0,1,0,370,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,22133,0,1,0,361,22401,22422,0,1,0,75,22423,22488,0,1,0,498,22977,24312,0,1,0,897,24441,25552,0,1,0,751,26027,28793,0,1,0,768,28794,29116,0,1,0,244,29363,30326,0,1,0,30,30603,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89378,1,0,108,1,45108,0,1,0,343,45243,45428,0,1,0,98,45489,89378,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148786,1,0,108,1,126974,0,1,0,88,127036,148786,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71437,1,0,108,1,5414,0,1,0,262,5642,8182,0,1,0,335,8183,44787,0,1,0,48,44848,57180,0,1,0,64,57257,63171,0,1,0,96,63280,71437,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24471,1,0,108,1,14892,0,1,0,188,15105,19504,0,1,0,251,19639,24471,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16437,1,0,108,1,4921,0,1,0,270,5174,16437,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={101586,1,0,108,1,95558,0,1,0,64,95635,101586,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",206},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",3398},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",6856},{"Cargo",18288},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",550},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",10441},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",560},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",207},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",924},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",558},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",389},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",151897}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local serverOK,serverErr=xpcall(function() MODS.BIGsrv(ServerGame,REAL:GetService("ServerScriptService").Apex.Server,requirer(ServerGame),_G,function(n) phase=n end,BIND,BRIDGE,DS,FIRE,FIREALL,HOOK,Players,SRV,TRIG,bag,invokes,key,me,note,ok,store,typeof) end,function(e) return debug.traceback(tostring(e),2) end)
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
task.spawn(function()require(store:WaitForChild("Cast")).prepare(require(store:WaitForChild("Boutique")))end) 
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
local PlayersMock=proxy(Players,{LocalPlayer=me,GetPlayers=function()if PART and(PART.ride84 or PART.people146)then return allTestPlayers()end return guestTestPlayers end,GetPlayerByUserId=function(_,id)
if not PART or PART.showcase64 or PART.ride84 or PART.people146 then for _,p in ipairs(guestTestPlayers)do if p.UserId==id and p.Parent then return p end end end
return Players:GetPlayerByUserId(id)
end})
local ClientGame=proxy(REAL,{GetService=function(_,n)
if n=="Players"then return PlayersMock elseif n=="UserInputService"then return Input elseif n=="RunService"then return Run elseif n=="ReplicatedStorage"then return RSMock
elseif n=="GuiService"then return setmetatable({GetGuiInset=function()return Vector2.new(0,_G.NYDINSET or 0),Vector2.zero end,MenuOpened=signal()},{__index=function()return function()end end})
elseif n=="StarterGui"or n=="ContextActionService"or n=="ContentProvider"or n=="HapticService"then return quiet
elseif n=="ScriptContext"then return{Error=signal()}end
return REAL:GetService(n)end})
if not workspace.CurrentCamera then local c=Instance.new("Camera")c.Parent=workspace pcall(function()workspace.CurrentCamera=c end)end
_G.NYDVIEW=Vector2.new(1,1)
local camCache,camReal
local function CAM()
local c=workspace.CurrentCamera
if c~=camReal then camReal=c camCache=setmetatable({},{__index=function(_,k)if k=="ViewportSize"then return _G.NYDVIEW end local v=c[k]if type(v)=="function"then return function(_,...)return v(c,...)end end return v end,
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
module("Doors").install(G)module("Panels").install(G) 
module("Dents").install(G) 
local Shell=module("Shell")
function G.device(w,h,touch)
local a,b=math.floor(math.min(w,h)+.5),math.floor(math.max(w,h)+.5)
if not touch then return 3,2 end
if a==1032 or a==834 and b==1210 then return 4,3 end
if a>=1000 then return 3,3 end
if a>=740 and b<=1600 then return 3,2 end
return 2,1
end
do
local cam=CAM() local t=os.clock()
while cam and cam.ViewportSize.X<50 and os.clock()-t<2 do task.wait()end
local vp=cam and cam.ViewportSize or Vector2.new(1280,720)
G.auto,G.autoFloor=G.device(vp.X,vp.Y,input.TouchEnabled)
end
G.autoBase=G.auto
do local vp=CAM() and CAM().ViewportSize or Vector2.new(1280,720)if input.TouchEnabled and math.min(vp.X,vp.Y)<740 then G.autoTop=3 end end
G.quality=G.auto
G.effects,G.shake,G.distance,G.density,G.range=true,true,2,3,3
G.motion=1 
G.automatic=true
G.autoBudget,G.autoFoot={fast=true,floor=G.autoFloor,top=G.autoTop,quick=G.autoTop and 2},{fast=true,floor=G.autoFloor,top=G.autoTop,quick=G.autoTop and 2}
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
local held=G.autoHeld or{0,0}
local code=held[1]*1000000+held[2]*10000000+(G.automatic and 0 or G.quality)*100000+(G.effects and 10000 or 0)+(G.motion or 1)*1000+G.distance*100+G.density*10+G.range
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
G.autoHeld={digit(1000000),digit(10000000)}
local was=G.autoHeld[input.TouchEnabled and 1 or 2]if was>0 then G.auto=math.clamp(was,math.max(1,G.autoBase-1),G.autoTop or 4)end
G.quality=G.automatic and G.auto or digit(100000)
end
pcall(readSettings)
G.winter=workspace:GetAttribute("NYDWinter")==true or workspace:GetAttribute("NYDWinter")==nil and module("Winter").on(workspace:GetServerTimeNow())
local R=module("Region")
if G.winter then for _,p in ipairs(R.places)do if p.title=="Rockefeller Center"then p.desc="Новогодняя ёлка   •   подарок каждый день, снежки"end end end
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
for _,q in ipairs(module("Season").paints)do palette[#palette+1]=q[1]end 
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
local light=module("Skies").new(G,player)light.views={aurora=true}for _,f in ipairs(R.flats)do if f.room then light.views[f.id]=true end if module("Estate").tier[f.id]==8 then light.views["park:"..f.id]=true end end 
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
local district=module("Midtown").build(G,R,ny,function(f)ui:progress(f*.6)end)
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
local cameraMode=1 local VIEWS={3,1,2,5} 
local function ownView()local i=G.arms and G.arms.carView and G.arms.carView()or 2 return VIEWS[i]or 1 end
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
do local ok,why=pcall(function() 
G.bodykit=module("Bodykit")G.kit148=G.bodykit.client({G=G,player=player,car=function()return v,rig,spec end,camera=function()return camera end,
sound=function(...)local st=G.streetOf if st and st.oneShot then st.oneShot(...)end end,say=function(a,b,t)ui:message(a.."   •   "..b,t,now)end})
end)if not ok then warn("[NYD] body kit: "..tostring(why))end end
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
rig.paintHex=spec.police and spec.paint or palette[paint]
if spec.van then module("Armour").boards(rig.body,rig.body.PrimaryPart.CFrame,"cash")end if spec.police and G.badge then G.safe("police rig",G.badge)end 
if G.workshopCapture and G.workshopCaptureThread==coroutine.running()then rig.workshopRecords=G.workshopCapture rig.workshopID=spec.id end
rig.low=G.lowerBy(G.mods)
do local BK=module("Bodykit")local k=G.mods and spec.asset and not spec.cannon and BK.grow(G.mods)or 1 if k>1 and rig.kit then rig.low+=BK.raise(G.mods,spec.rad)rig.grow=spec.rad*(k-1) 
for _,r in ipairs(rig.wheels)do for _,w in ipairs({r.model,r.twin})do for _,p in ipairs(w:GetChildren())do if p:IsA("BasePart")and p~=w.PrimaryPart then p.CFrame=BK.swell(p,p.CFrame,k)end end end end end end
rig:place(car)
if G.kitOwn then G.kitOwn(rig,spec,G.mods)end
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
pr.Name="EnterCar"pr.Style=Enum.ProximityPromptStyle.Custom pr.ActionText="Сесть"pr.ObjectText="Ваша машина"pr.HoldDuration=0 
pr.MaxActivationDistance=16 pr.RequiresLineOfSight=false pr.Enabled=false
pr.Triggered:Connect(function()if G.onEnterCar then G.onEnterCar()end end)
pr.Parent=holder
G.enterPrompt=pr if G.doors then G.doors.prompt(holder)end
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
fire.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.3),NumberSequenceKeypoint.new(.25,.62),NumberSequenceKeypoint.new(1,.1)})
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
glow.Color=G.color(0xFFA050)glow.Range=6 glow.Brightness=0 glow.Parent=at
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
cashLabel.BackgroundColor3=Color3.fromRGB(9,13,19)cashLabel.BackgroundTransparency=.5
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
local function damageTop(s) 
local y=G.hotLow and 330+math.floor(140*s)or 314
if input.TouchEnabled and not G.hotLow and G.radio and G.radio.state().on and not ui.portrait then y=math.max(y,math.floor(((G.chipY or 0)+50)*(ui.scale or 1))-(gui.IgnoreGuiInset and 0 or 58))end
return y
end
local function layout()
local cam=CAM()
local vp=cam and cam.ViewportSize or Vector2.new(1280,720)
local s=math.min(vp.X/1280,vp.Y/720)
small=vp.Y<600
if small then
holder.AnchorPoint=Vector2.new(.5,0)holder.Position=UDim2.new(.5,0,0,54)
uiScale.Scale=math.clamp(vp.Y/560,.6,1)car.Visible=false list.Position=UDim2.fromOffset(2,0)maxRows=4
else
holder.AnchorPoint=Vector2.new(0,0)holder.Position=UDim2.new(0,24,0,damageTop(s))
uiScale.Scale=math.clamp(vp.Y/720,.7,1.25)car.Visible=true list.Position=UDim2.fromOffset(66,0)
maxRows=math.clamp(math.floor((524*s-damageTop(s)-8)/(21*uiScale.Scale)),0,8)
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
local calm=cameraMode==4 or math.abs(v.speed or 0)<2 list.Visible=small or calm or now-shownAt<2.8 
for i,r in ipairs(rows)do
local e=i<=(calm and maxRows or math.min(3,maxRows))and out[i]or nil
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
if player:GetAttribute("Start")==nil and player:GetAttribute("StartFilm")==nil then ui:message(tip[2],4,now)end
end
end)
end
drag=nil
end
local function recover()
local fr=root:FindFirstChild("Foot")if fr then fr:FireServer("repair")end
local point
if cameraMode==4 then cameraMode=ownView()end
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
elseif key=="tune"then G.moreSettings=G.moreSettings==false 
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
if G.career and G.career.locked(want)then local need=G.career.locked(want)ui:message(type(need)=="number"and "ЭТОТ ЦВЕТ ОТКРОЕТСЯ НА УРОВНЕ "..need or "ЭТОТ ЦВЕТ ДАЁТ СЕЗОН  •  ТЕЛЕФОН, «СЕЗОН»",2.4,now)return end
paint=want
spawn()
elseif key=="traffic"then flow.enabled=not flow.enabled end
elseif key=="stats"then ui:meter()
elseif key=="garage"then if trial.bench or not G.estate then toGarage()else G.estate.home()end
elseif key=="music"then if G.radio then G.radio.toggle()end
elseif key=="settings"then if G.estate then G.estate.settings()end
elseif key=="duty1"then if G.swat then G.swat.send("spikes")end elseif key=="duty2"then if G.swat then G.swat.send("pulse")end elseif key=="duty3"then if G.swat then G.swat.orders()end
elseif key=="hop"then if spec.cannon then if G.cannon then G.cannon.fire()end elseif spec.police then G.sirenOn=not G.sirenOn elseif G.works then G.works.cycle(spec,v.speed)end
elseif key=="map"then if G.openMap then G.openMap()end
elseif key=="lamps"then
G.lampChoice=not headlamps()
ui:message(G.lampChoice and "ФАРЫ ВКЛЮЧЕНЫ"or "ФАРЫ ВЫКЛЮЧЕНЫ",1.1,now)
elseif key=="view"or key=="inspect"then
if key=="inspect"then cameraMode=cameraMode==4 and ownView()or 4 elseif cameraMode==4 then cameraMode=ownView()else local i=(table.find(VIEWS,cameraMode)or 1)%#VIEWS+1 cameraMode=VIEWS[i]if G.arms and G.arms.carView then G.arms.carView(i)end end
orbit,zoom,elevation=-.8,25,6.1
setMode()
ui:message(({"ВИД ОТ ТРЕТЬЕГО ЛИЦА","ПАНОРАМА","ВИД ОТ ПЕРВОГО ЛИЦА","ОСМОТР   /   ВРАЩАЙТЕ","КАПОТ"})[cameraMode],1.4,now)
elseif key=="reset"then recover()end
refresh()
end
local function canOrbit()
return ready and not garage and not visiting and cameraMode<=3 and not player:GetAttribute("OnFoot")
and not G.photoOn and not G.limbo and not G.purchase and not(G.rise and G.rise.playing)and ui:cameraAvailable()
and not(G.career and G.career.isOpen())and not(G.radio and G.radio.isOpen())
and not(G.life and G.life.isOpen())and not(G.estate and G.estate.panel)
end
input.InputBegan:Connect(function(io,processed)
if processed or not ready or player:GetAttribute("OnFoot")or G.photoOn then return end
local k=io.KeyCode
down[k]=true
local key=(garage and inMenu or keyboard)[k]if not garage and G.swat and G.swat.on()then key=k==button.One and "duty1"or k==button.Two and "duty2"or k==button.Three and "duty3"or key end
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
if cameraMode==3 and not garage then 
if not canOrbit()then motion.orbitCancel()end local yaw,pitch=motion.peek(dt)if abs(yaw)+abs(pitch)>.002 then local q=CFrame.lookAt(pos,target,up or V(0,1,0))*A(0,yaw,0)*A(pitch,0,0)target=pos+q.LookVector*40 up=q.UpVector end
end
if not(garage and G.studio)and cameraMode~=3 and cameraMode~=5 and R.space then
local from=cf*V(0,3.8,0)
if R.space.inside(from)then for i=1,6 do local q=from+cf.LookVector*(i*4)if not R.space.inside(q)then from=q break end end end
local want=(pos-from).Magnitude
local free=(R.space.clip(from,pos)-from).Magnitude
if not garage and cameraMode<=2 then
local way=G.camWay or{yaw=0,lift=0,ty=0,tl=0,at=0}G.camWay=way
if now>=way.at then
way.at=now+.2 way.ty,way.tl=0,0
if free<min(want*.6,12)then
local best=free
for _,o in ipairs({{.7,.1},{-.7,.1},{1.35,.15},{-1.35,.15},{0,.9},{2.4,.2},{-2.4,.2},{0,1.25}})do
local q=from+(A(0,o[1],0)*(pos-from).Unit+V(0,o[2],0)).Unit*want
local d=(R.space.clip(from,q)-from).Magnitude
if d>best+2 then best,way.ty,way.tl=d,o[1],o[2]if d>min(want*.8,16)then break end end
end
end
end
local k=1-math.exp(-dt*(way.ty==0 and way.tl==0 and 3 or 9))
way.yaw+=(way.ty-way.yaw)*k way.lift+=(way.tl-way.lift)*k
if abs(way.yaw)+way.lift>.01 then
pos=from+(A(0,way.yaw,0)*(pos-from).Unit+V(0,way.lift,0)).Unit*want
target=target:Lerp(from,min(1,(abs(way.yaw)+way.lift)*1.2))
end
end
if pos.Z<-2160 then 
local up=0 for i=1,4 do local q=from:Lerp(pos,i/4)local g=R.hills.ground(q.X-R.origin,q.Z)if g then up=math.max(up,(g+2.4-q.Y)/(i/4))end end
G.hillUp=(G.hillUp or 0)+(math.min(up,26)-(G.hillUp or 0))*(1-math.exp(-dt*(up>(G.hillUp or 0)and 16 or 4)))if G.hillUp>.01 then pos+=V(0,G.hillUp,0)end
end
pos=R.space.clip(from,pos)if G.walkin and not garage then pos=G.walkin.camera(from,pos,v)end 
local free=garage and 1 or flow:sight(from,pos,v,G.patrols and G.patrols())
G.viewFree=G.viewFree or 1
G.viewFree+=(free-G.viewFree)*(1-math.exp(-dt*(free<G.viewFree and 9 or 2.2)))
if G.viewFree<.985 then pos=from:Lerp(pos,G.viewFree)end
end
if not garage and(cameraMode==3 or cameraMode==5)and(G.motion or 1)>0 then fov=min(96,fov+9*min(1,abs(v.speed)/245)^1.4)if ui.w>ui.h then fov=math.max(60,math.min(fov,math.deg(2*math.atan(math.tan(math.rad(57))*ui.h/ui.w))))end end 
camera.CFrame=CFrame.lookAt(pos,target,up or V(0,1,0))
camera.Focus=C(target)
camera.FieldOfView=camera.FieldOfView+(fov-camera.FieldOfView)*min(1,dt*13)
end
local lastHit,hadAudio=0,false
local footRemote=root:WaitForChild("Foot",30)
local armsRemote=root:WaitForChild("ArmsNet",30)
local StreetBank="rbxassetid://126947639420129"
local Peds=module("Peds")
local street={on=false,cops={},stars=0,seenAt=0,shotAt=0,spawnAt=0,reloadUntil=0,aiming=false,hitFlash=0}G.streetOf=street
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
local s=Instance.new("UIStroke")s.Color=accent or Color3.fromRGB(255,255,255)s.Transparency=.6 s.Thickness=1.3 
s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=b
local g=Instance.new("UIGradient")g.Rotation=90
g.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(170,170,180))g.Parent=b
if round then b:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(.5,0)end
return b
end
local exitButton=polish(chip("ВЫЙТИ   H",-18,0,150,46,Color3.fromRGB(24,30,40)))exitButton.BackgroundTransparency=.4
exitButton.AnchorPoint=Vector2.new(1,0)exitButton.Position=UDim2.new(1,-18,0,168)
local carLabel=Instance.new("TextLabel")
carLabel.AnchorPoint=Vector2.new(1,0)carLabel.Position=UDim2.new(1,-16,0,104)carLabel.Size=UDim2.fromOffset(190,22)
carLabel.BackgroundTransparency=1 carLabel.Font=Enum.Font.GothamBold carLabel.TextSize=16 carLabel.TextColor3=Color3.fromRGB(255,140,110)
carLabel.TextStrokeTransparency=.4 carLabel.TextXAlignment=Enum.TextXAlignment.Right carLabel.Text=""carLabel.Parent=hud
local soundLabel=Instance.new("TextLabel")
soundLabel.Position=UDim2.new(0,12,1,-30)soundLabel.Size=UDim2.fromOffset(420,20)soundLabel.BackgroundTransparency=1
soundLabel.Font=Enum.Font.Gotham soundLabel.TextSize=13 soundLabel.TextColor3=Color3.fromRGB(255,170,120)
soundLabel.TextXAlignment=Enum.TextXAlignment.Left soundLabel.TextStrokeTransparency=.5 soundLabel.Text=""soundLabel.Parent=hud
local versionTag=soundLabel:Clone()versionTag.Position=UDim2.new(0,8,1,-18)versionTag.TextSize=9 versionTag.TextColor3=Color3.fromRGB(160,170,180)
versionTag.Text="NYD R169"versionTag.Parent=hud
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
do 
local n,last=0,-99
G.onFlat=function(a,deep)
local at=V(a.x,(a.y or 0)+1.6,a.z)mix.crash(deep and "h"or "m",deep and 1 or .8,(deep and .74 or .92)+math.random()*.1,at)if deep then mix.crash("g",.8,.95,at)v.shake=max(v.shake or 0,.5)return end
if now-last>9 then n=0 end last=now n+=1 ui:message(n==1 and "В ЛЕПЁШКУ!"or "В ЛЕПЁШКУ   •   "..n.." ПОДРЯД",1.6,now)
end
end
G.panelSound=function(at,kind)mix.crash(kind=="tear"and "m"or "d",kind=="tear"and .75 or .55,(kind=="tear"and .92 or .98)+math.random()*.12,at)end 
module("Boom").client({G=G,camera=function()return camera end,sound=function(...)if street.oneShot then street.oneShot(...)end end,ignore=function()return{player.Character or vehicles,vehicles,scene}end}) 
local arms=module("Arms").client({ownFrame=function()local b=street.on and rig and rig.body and rig.body.PrimaryPart return b and b.CFrame end,Guns=Guns,G=G,R=R,ui=ui,player=player,input=input,run=run,street=street,flow=flow,Peds=Peds,ny=ny,scene=scene,root=root,remote=armsRemote,
character=character,camera=function()return camera end,car=function()return Vector3.new(v.x,v.y,v.z)end})
G.arms=arms
function G.ownBoom(at)
if not rig or not car then return end
local body=car
v.speed=0 G.blown={t=os.clock(),seed=math.random(),car=car}
do local sk=rig.skin if sk and sk.panels and sk.meta and rig.body.PrimaryPart and G.panelsBlast then sk.field=sk.field or G.crushField(sk.meta,sk.dents,sk.roof)G.safe("blast",G.panelsBlast,sk.panels,rig.body,rig.body.PrimaryPart.CFrame,sk.meta,sk.field,sk.dents,1.1)end end 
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
local y=(vert and(ui.rowTop or 109)or ui.below or 174)*f-inset
local right=30*f
if vert then local edge=((ui.rowLeft or 320)-8)*f exitButton.Size=UDim2.fromOffset(math.floor(math.min(exitButton.Size.X.Offset,edge-12)),math.floor((ui.rowTall or 60)*f))right=vp.X-edge end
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
table.clear(down)flow.protect=flow.time+1.2 cameraMode=ownView()setMode()motion.orbitCancel()
if not G.toldView then G.toldView=true task.delay(6,function()if not street.on and cameraMode==1 then ui:message("КНОПКА «КАМЕРА»: ВИД ИЗ САЛОНА",4,now)end end)end
end
end
local function footAction()
if street.ride then G.ride.leave()
elseif street.on then footRemote:FireServer("enter")
elseif not garage and not visiting and not trial.active and not trial.bench and math.abs(v.speed)<4 then
local side for i,o in ipairs({V(-6.8,0,0),V(6.8,0,0),V(0,0,11.8)})do if not side and not flow:taken(C(v.x,v.y,v.z)*A(0,-v.yaw,0)*o,1.6,G.patrols and G.patrols())then side=i end end
footRemote:FireServer("exit",side)
end
end
exitButton.Activated:Connect(footAction)
street.dropButton=polish(chip("ВЫСАДИТЬ",-180,0,150,46,Color3.fromRGB(24,30,40)))street.dropButton.AnchorPoint=Vector2.new(1,0)street.dropButton.BackgroundTransparency=.4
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
if op=="ram"then if not garage and not street.on and v and rig and type(fine)=="table"then G.safe("rammed",flow.rammed,flow,kind,fine,v,D)end return end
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
index=i paint=Motors[i].color or 1 if not Motors[i].street then G.homeIndex=i end
G.stolen=nil
if G.estate then paint,G.rims=G.estate.look(Motors[i].id)end
if G.leaveStudio then G.leaveStudio()end
G.limbo=false
spawn()
place({x=at.X,y=at.Y>20 and at.Y or 0,z=at.Z,yaw=type(turn)=="number"and turn or math.pi/2})
trial={active=false,gates={},next=1,elapsed=0}
flow.protect=flow.time+3
if type(turn)~="number"then task.delay(.4,function()footRemote:FireServer("hijack",at)end)end
motion.sweep()
if G.estate then G.estate.veil(false)end
if Motors[i].duty then G.sirenOn=true ui:message(input.TouchEnabled and "СЛУЖЕБНАЯ МАШИНА  •  СИРЕНА И КОМАНДЫ СПРАВА"or "СЛУЖЕБНАЯ МАШИНА  •  H СИРЕНА,  1 ШИПЫ,  2 ИМПУЛЬС,  3 КОМАНДЫ",5,now)else ui:message("ВАША "..(Motors[i].title or Motors[i].name).." "..(Motors[i].series or "").."  •  ХОРОШЕЙ ДОРОГИ",3.2,now)end
end
return
end
if op=="busted"then
setFoot(false)
street.clearCops()
local text=kind=="blown"and G.blownText(turn)or(kind=="wasted"and(type(turn)=="string"and turn~=""and "ВАС ВЫВЕЛ ИЗ СТРОЯ "..turn or "ВЫ ВЫБЫЛИ")or "ВАС ПОЙМАЛИ").."   •   ШТРАФ $"..(tostring(math.floor(tonumber(fine)or 0)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))
local lost=type(gone)=="table"and#gone>0 and "ЗАПРЕЩЁННОЕ ОРУЖИЕ ИЗЪЯТО: "..(#gone>3 and#gone.." ШТ."or table.concat(gone,", "))or nil
if lost then task.delay(4.4,function()ui:message(lost,5,now)end)end
local by=kind=="wasted"and G.fight and G.fight.words()if by then text=text.."\n"..by end
local bill=G.bill()G.city={}local full=text..(bill and "\n\n"..bill or "")..(lost and "\n\n"..lost or "")G.lastVeil=full
if G.estate then G.estate.veil(true,full)task.delay(9,function()G.estate.veil(false)end)
else G.homeCar()spawn()launch(false)end
ui:message(text,4,now)
end
end)
end
G.BILL={cars={14500,"машин разбито"},boom={52000,"взорвано"},cops={68000,"полицейских машин"},posts={3800,"столбов и светофоров"}}
G.city={}
function G.tally(k,n)G.city[k]=(G.city[k]or 0)+(n or 1)end
function G.bill()
local sum,t=0,{}for _,k in ipairs({"boom","cars","cops","posts"})do local n=G.city[k]if n and n>0 then sum+=n*G.BILL[k][1]t[#t+1]=G.BILL[k][2]..": "..n end end
if sum>0 then return "УРОН, НАНЕСЁННЫЙ ГОРОДУ:  $"..(tostring(sum):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")).."\n"..table.concat(t,"   •   ")end
end
function G.blownText(who)return(type(who)=="string"and who~=""and "ВАШУ МАШИНУ ВЗОРВАЛ "..who or "ВАША МАШИНА ВЗОРВАЛАСЬ").."   •   ОНА СНОВА В ПАРКИНГЕ"end
player:GetAttributeChangedSignal("OnFoot"):Connect(function()street.seat=nil setFoot(player:GetAttribute("OnFoot")==true)end)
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
for i,s in ipairs(Motors)do if s.asset and not s.auctionOnly and not s.cabin and not s.duty then hijackMap[s.asset.."_t3"]=i hijackMap[s.asset.."_v3"]=i end end
flow.plated=function(a) 
local who=a.uid and game:GetService("Players"):GetPlayerByUserId(a.uid)local m=Motors[a.kind or 0]local q=who and m and G.works and G.works.of(who,m.id)if not q then return 1 end
local _,h=module("Works").shield(q)return h
end
G.paneHold=function()local _,h=module("Works").shield(G.mods)return h>1 and h*2 or 2 end
flow.onKnock=function(at,power,kind,slip)
local d=(at-camera.CFrame.Position).Magnitude
if d>420 then return end
mix:knock(at,power,kind)
if kind=="r"and d<220 then effects:ground(at,power*26,slip or 0)end
end
if R.space then module("Posts").install(G,R,{knock=function(...)flow.onKnock(...)end,eye=function()return camera.CFrame end,car=function()return not garage and not street.on and v or nil end})end 
G.patrols=function()return street.cops end
flow.onBump=function(uid,q)if footRemote then footRemote:FireServer("ram",uid,q)end end 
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
if G.stolen and car and rig and v and spec.asset and not spec.police and(v.x-at.x)^2+(v.z-at.z)^2<260^2 and(v.x-at.x)^2+(v.z-at.z)^2>4^2 and not v.tumble then
local kit=G.kit3 and(G.kit3(spec.asset.."_t3")and spec.asset.."_t3"or G.kit3(spec.asset.."_v3")and spec.asset.."_v3")
if kit then G.safe("left car",flow.leave,flow,{x=v.x,y=v.y,z=v.z,yaw=v.yaw},kit,palette[paint],v.damage)end
end
index=pick
G.stolen=true G.rims=1
local nearest=math.huge
local actual=G.color(obj:GetAttribute("TrafficPaint")or palette[Motors[pick].color])
for i,hex in ipairs(palette)do
local col=G.color(hex)
local h1,s1,v1=col:ToHSV()local h2,s2,v2=actual:ToHSV()local a1,a2=h1*2*math.pi,h2*2*math.pi local c1,c2=s1*v1,s2*v2
local d=((math.cos(a1)*c1-math.cos(a2)*c2)^2+(math.sin(a1)*c1-math.sin(a2)*c2)^2)*2.4+(v1-v2)^2*.55
if d<nearest then nearest=d paint=i end
end
G.limbo=false
spawn()
place(at)
flow.protect=flow.time+1.5
footRemote:FireServer("hijack",Vector3.new(at.x,at.y,at.z),pick,how)
local ask={}street.seat=ask setFoot(false)
task.delay(20,function()if street.seat==ask and player:GetAttribute("OnFoot")==true and not street.on then setFoot(true)end end)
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
flow.calm=function()return player:GetAttribute("Peace")==true end 
flow.onSawn=function(p,obj)
local x,_,z=flow:bay(p)flow:hoot(p)footRemote:FireServer("alarm",Vector3.new(x,0,z))ui:message("ЗАМОК СРЕЗАН  •  САДИТЕСЬ, ПОЛИЦИЯ УЖЕ ЕДЕТ",3,now)
end
flow.onPick=function(p,obj)
local _,hrp=character()
if not street.on or street.menu or not hrp or not G.lock then return end
local pick=G.kindOf(obj,1)local m=Motors[pick]
local x,y,z=flow:bay(p)
if(hrp.Position-Vector3.new(x,y,z)).Magnitude>16 then return end
if p.sawOf==obj and(p.saw or 0)>=1.6 then p.saw=nil street.seize({x=x,y=y,z=z,yaw=select(4,flow:bay(p))},obj,pick,"quiet")flow:emptied(p)return end 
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
task.spawn(function() 
pcall(function()module("Watches").client({G=G,player=player,street=street,net=root:WaitForChild("BoutiqueNet"),Boutique=module("Boutique"),Sun=module("Sun"),Guns=Guns,Rooms=module("Rooms"),camera=function()return camera end,
shop=function()local s=G.life and G.life.byId and G.life.byId.boutique_time if s then G.life.go(s,true)end end})end)
module("Boutique").client({G=G,R=R,store=root,player=player,street=street,input=input,camera=function()return camera end})
end)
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
if not garage then local hot=clamp(player:GetAttribute("Wanted")or 0,0,5)if hot>0 then hot=max(hot,player:GetAttribute("SwatPress")or 0)end chase.tick(dt,v,tx,tz,onFoot,hot,now)elseif#street.cops>0 then chase.clear()end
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
function G.autoKeep(active,dt)
if not active then return end
if G.keepLevel~=G.quality then G.keepLevel=G.quality G.keepTime=0 end
G.keepTime+=dt
local i=input.TouchEnabled and 1 or 2 G.autoHeld=G.autoHeld or{0,0}
if G.keepTime>40 and G.autoHeld[i]~=G.quality and(player:GetAttribute("NYD_Video")~=nil or os.clock()-(G.bornAt or 0)>60)then
G.autoHeld[i]=G.quality G.auto=math.max(G.quality,G.autoBase-1)save()
end
end
G.bornAt=os.clock()
do
local told={}
local function why(e)return debug.traceback(tostring(e),2)end
G.heavy={} 
function G.safe(name,f,...)
local t0=os.clock()
local r=table.pack(xpcall(f,why,...))
local t,h=os.clock()-t0,G.heavy[name]if not h then h={0,0}G.heavy[name]=h end h[1]+=t if t>h[2]then h[2]=t end
if r[1]then return table.unpack(r,2,r.n)end
local k=name..tostring(r[2]):sub(1,90)
if not told[k]then told[k]=true warn("[NYD] "..name.." failed:",tostring(r[2]):sub(1,600))end
end
end
function G.around(walker,delta,up)
if G.gold then G.safe("gold",G.gold.tick,camera.CFrame.Position,math.min(delta,.1))end
do local e=G.lodEye or{n=0}local q=camera.CFrame e.x,e.z,e.lx,e.lz,e.n=q.X,q.Z,q.LookVector.X,q.LookVector.Z,(e.n+1)%600 G.lodEye=e end
if not garage and G.farCars then G.farCars(camera.CFrame.Position,camera.FieldOfView,os.clock())end
if G.woods then G.safe("woods",G.woods,camera.CFrame.Position,os.clock())end
if G.snow then G.safe("winter",G.snow.tick,math.min(delta,.1))end if G.newyear then G.safe("newyear",G.newyear.tick,math.min(delta,.1))end
if G.yard then G.safe("yard",G.yard.frame,os.clock(),camera.CFrame.Position)end
if G.convoy then G.safe("convoy",G.convoy.tick,math.min(delta,.12),walker,garage or trial.active or G.story and G.story.on)end
if not up and(walker.x>R.origin+1700 or G.airport.active)then G.safe("airport",G.airport.tick,walker,math.min(delta,.12))if G.liberty then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end end
if G.luna then G.safe("luna",G.luna.tick,camera.CFrame.Position,math.min(delta,.1))end if G.red then G.safe("redwater",G.red.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.parkside then G.safe("parkside",G.parkside.tick,camera.CFrame.Position)end
if G.coral then G.safe("coral",G.coral.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.landView then G.safe("land",G.landView.tick,camera.CFrame.Position)end
if G.riverdale then G.safe("riverdale",function(e,d)G.riverdale.tick(e)G.riverdale.swing(d)end,camera.CFrame.Position,math.min(delta,.1))end if G.queens then G.safe("queens",G.queens.tick,camera.CFrame.Position)end if G.scrap then G.safe("scrapyard",G.scrap.step,camera.CFrame.Position,math.min(delta,.1))end if G.spray then G.safe("graffiti",G.spray.step,camera.CFrame.Position)end if G.uptown then G.safe("uptown",G.uptown.tick,camera.CFrame.Position)end if G.edge then G.safe("edge",G.edge.tick,camera.CFrame.Position)end if G.hamptons then G.safe("hamptons",G.hamptons.step,camera.CFrame.Position)end if G.green then G.safe("green",G.green.tick,camera.CFrame.Position)end if G.museum then G.safe("museum",G.museum.step,camera.CFrame.Position)end if G.fort then G.safe("fort",G.fort.step,camera.CFrame.Position,math.min(delta,.1))end if G.port then G.safe("port",G.port.step,camera.CFrame.Position,math.min(delta,.1))end
if G.hills then G.safe("hills",G.hills.tick,camera.CFrame.Position,math.min(delta,.1),Vector3.new(walker.x,walker.y or 0,walker.z))end
if up then
if G.liberty and walker.x>R.origin+1700 then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end
if G.jail then G.safe("jail",G.jail.tick,camera.CFrame.Position,math.min(delta,.1))end if G.gangs then G.safe("gangs",G.gangs.tick,math.min(delta,.1))end if G.swat then G.safe("swat",G.swat.tick,math.min(delta,.1))end
if G.showroom then G.safe("showroom",G.showroom.tick,math.min(delta,.1))end if G.cannon then G.safe("cannon",G.cannon.tick,math.min(delta,.1))end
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
if G.copter.flying then G.autoQualityStep(G.autoBudget,G.quality,false,delta)G.photoFrame(math.min(delta,.06))G.safe("copter",G.copter.frame,math.min(delta,.1))do local f=G.copter.flying local q=f and f.s or camera.CFrame.Position G.around(setmetatable({x=q.x or q.X,y=q.y or q.Y,z=q.z or q.Z,speed=0},{__index=v}),delta,true)end if G.trade then G.safe("trade",G.trade.air,math.min(delta,.1))end if G.life and G.life.air then G.safe("life",G.life.air)end return end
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
if G.trade then G.safe("trade",G.trade.tick,math.min(delta,.1))end
if G.gangs then G.safe("gangs",G.gangs.tick,math.min(delta,.1))end
if G.swat then G.safe("swat",G.swat.tick,math.min(delta,.1))end if G.jail then G.safe("jail",G.jail.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.start then G.safe("start",G.start.tick,math.min(delta,.1))end if G.ten then G.safe("ten",G.ten.tick,math.min(delta,.1))end if G.firstNight then G.safe("night",G.firstNight.tick,math.min(delta,.1))end if G.caper then G.safe("caper",G.caper.tick,math.min(delta,.1))end
if G.market then G.safe("market",G.market.tick,math.min(delta,.1))end
if G.cannon then G.safe("cannon",G.cannon.tick,math.min(delta,.1))end
G.around(walker,delta,false)if G.doors then G.safe("doors",G.doors.tick,math.min(delta,.1))end if G.fuel then G.safe("fuel",G.fuel.tick,V(walker.x,walker.y,walker.z),math.min(delta,.1))end if G.drifts then G.safe("drifts",G.drifts.step,V(walker.x,walker.y,walker.z),walker==v and not street.on and not garage and v or nil)end 
if G.cargo then G.safe("cargo",G.cargo.tick,math.min(delta,.1))end if G.burglar then G.safe("burglar",G.burglar.tick,math.min(delta,.1))end
if G.ride and not G.rideDone then G.safe("ride",G.ride.tick,math.min(delta,.1))end G.rideDone=false
G.safe("street",streetTick,math.min(delta,.06))
if G.walkin then G.safe("walkin",G.walkin.tick,math.min(delta,.1))end if G.garage then G.safe("garage",G.garage.tick,math.min(delta,.1))end
hullTick(street.on and not garage and not G.limbo)
if street.on then
G.autoQualityStep(G.autoBudget,G.quality,false,delta)
do
local free=G.automatic and not G.limbo and not street.menu and not G.purchase and not G.opening and not player:GetAttribute("InApartment")and not player:GetAttribute("InStore")and not(G.photo and G.photo.active)and not(G.life and G.life.isOpen())
local q=G.autoQualityStep(G.autoFoot,G.quality,free==true,delta)
if q~=G.quality then G.quality=q flow.quality=q prefs()G.autoBudget.cap,G.autoBudget.fast=G.autoFoot.cap,G.autoFoot.fast end
G.autoKeep(free==true,delta)
end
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
if G.innardsTick then G.safe("innards",G.innardsTick)end
if hrp and os.clock()>=(G.shopTick or 0)then
G.shopTick=os.clock()+.18
show(hrp.Position.X,hrp.Position.Z,false)
end
mix.away=(G.limbo or not hrp)and 0 or math.clamp(1-(hrp.Position-V(v.x,v.y,v.z)).Magnitude/70,0,1)
local s_,v_ if street.ride then s_,v_=G.ride.engine(math.min(delta,.1),v)end
pcall(mix.tick,mix,s_ or spec,v_ or v,delta,cameraMode==3 and not s_,s_==nil)
mix.away=nil
motion.tick(math.min(delta,.06),false,v,rig,nil)
light.rainTick(camera,G.limbo and player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach",hrp and not G.limbo and not player:GetAttribute("InApartment")and not player:GetAttribute("InStore")and hrp.Position.Y<40 and hrp.Position.Y-3 or nil)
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
if q~=G.quality then G.quality=q flow.quality=q prefs()G.autoFoot.cap,G.autoFoot.fast=G.autoBudget.cap,G.autoBudget.fast end
G.autoKeep(G.automatic and G.autoBudget.active,delta)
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
if rig.cabin and rig.cabin.inside then G.wetcab=1 G.roofed=adaptation>.36 G.safe("wet",rig.cabin.wet,rig.cabin,v)else G.wetcab=0 end
if G.hold then gas,turn,lock=0,0,true end if G.swat and G.swat.stalled()then gas=min(gas,0)end 
v.run=spec.run v.mass=spec.mass or 1550 v.ramp=spec.ramp==true v.crush=spec.crush==true v.axle=spec.axle if not v.crush then v.over=nil end
v.dims=rig.skin and rig.skin.meta and rig.skin.meta.dims or nil
if cameraMode==4 and not v.crashComplete and math.abs(gas)>.06 then cameraMode=ownView()setMode()end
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
if now>=nextDetail then local lead=math.clamp(v.speed,0,460)*.85 show(v.x,v.z,false,v.x+sin(v.travel)*lead,v.z-cos(v.travel)*lead)nextDetail=now+.117 end
end
if G.pump then G.pump()end
if G.posts then G.safe("posts",G.posts,dt)end
if garage and not G.studio and now>=nextDetail then show(v.x,v.z)nextDetail=now+.16 end
local near,contact=0,false
if not(garage and G.studio)then near,contact=G.safe("traffic",flow.update,flow,v,dt,garage,D,index,palette[paint])near=near or 0 end
if not garage then
if v.serial>0 and rig.serial~=v.serial then
mix:hit(v.hit.force,v.hit)if G.atm then G.safe("atm",G.atm.ram,v,v.hit.force)end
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
if G.swat then local on=G.swat.on()if on then local a,b=G.swat.left("spikes"),G.swat.left("pulse")ui:dutyRow(true,{a>0 and "ШИПЫ  "..math.ceil(a)or "ШИПЫ",b>0 and "ИМПУЛЬС  "..math.ceil(b)or "ИМПУЛЬС","КОМАНДЫ"})else ui:dutyRow(false)end ui:plate(not G.swat.busy()and not(G.start and G.start.on())and not workspace:GetAttribute("NYDGold"))end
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
if v.over and not v.tumble and v.over[1]+v.over[2]>.01 then cf=cf*C(0,(v.over[1]+v.over[2])*.5,0)*A(math.atan((v.over[1]-v.over[2])/(2*(v.axle or 5.5))),0,0)end 
if v.hop and not v.tumble then cf=D.hopped(v,cf)end 
if garage and G.studio then cf=studioFrame end
if G.works then
local was=rig.air
rig.air=G.works.frame(spec,v.speed,dt,garage)
if garage and(rig.air or was)then rig.stand=nil end
end
if G.blown then
local b,BM=G.blown,module("Boom")local t,power=os.clock()-b.t,1.1*BM.LIFT
if b.car~=car or t>5 then G.blown=nil
else 
v.speed=0
local up=cf*BM.toss(min(t,BM.flight(b.seed,power)),b.seed,power)
if t<BM.flight(b.seed,power)then cf=up
else if not b.gone then b.gone=true G.safe("gone",G.boom.gone,nil,up)end cf=CFrame.new(cf.X,-380,cf.Z)end
end
end
local body=rig.bodyCF
if not garage or not body or rig.stand~=v then
body=rig:pose(cf,v.pitch,v.roll,v.steer,v.spin,v.bob)
if v.tumble or v.hop or v.over and v.over[1]+v.over[2]>.01 then rig.shadow:PivotTo(roadFrame)end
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
view(dt,(v.tumble and cameraMode~=4 or G.blown)and roadFrame or cf,G.blown and G.blown.gone and roadFrame or body)
if G.shine and rig.skin then G.shine.tick(dt,body or cf,rig.skin.meta and rig.skin.meta.dims,flow.cars,not(garage and G.studio)and cameraMode~=3)end
if G.panelsDrive then G.safe("panels",G.panelsDrive,rig.skin,rig,v,dt)G.safe("innards",G.innardsTick)end 
motion.tick(dt,not garage and cameraMode<=2,v,rig,body or cf,not garage and(cameraMode==3 or cameraMode==5))
G.muted=mix.muted
light.rainTick(camera,garage and G.studio or adaptation>.36,not garage and v.y or nil)
v.scrape=math.max((v.scrape or 0)-dt*1.6,(contact or v.obstacle and math.abs(v.speed)>14)and math.clamp(math.abs(v.speed)/110,0,.8)or 0)
if rig and rig.skin and rig.skin.bay then
G.bayUpdate(rig.skin.bay,v)
if not rig.leaked and not garage and math.abs(v.speed)<2 and(v.front or 0)>.45 then
rig.leaked=true
G.leak(rig.body.PrimaryPart.CFrame,rig.skin.front,(v.front or 0)>.7 and "oil"or "coolant")
end
end
mix.wet=G.wet
local mixed,why=pcall(mix.tick,mix,spec,v,dt,cameraMode==3,garage)
if mixed and not garage then mixed,why=pcall(mix.traffic,mix,flow.cars,v,dt)end 
if not mixed and not G.mixWarned then G.mixWarned=true warn("[NYD] audio tick failed:",why)end
if rig and rig.flames then
if mix.pops~=rig.seenPops then
rig.seenPops=mix.pops
if G.effects~=false then
for _,f in ipairs(rig.flames)do f.fire:Emit(4)f.glow.Brightness=1.1 end 
rig.flameUntil=now+.05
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
if here.x>R.origin+1700 or G.airport.active then G.safe("airport",G.airport.tick,here,dt)end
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
do local ok,res=pcall(function()return module("Copter").client({flow=flow,G=G,R=R,player=player,input=input,street=street,mix=mix,ui=ui,root=root,freeze=G.freeze,now=function()return now end})end)if ok then G.copter=res else warn("[NYD] helicopters: "..tostring(res))end end
do local ok,res=pcall(function()return module("Convoy").client({Motors=Motors,G=G,R=R,D=D,flow=flow,street=street,player=player,store=root,parent=scene,ui=ui,now=function()return now end})end)if ok then G.convoy=res else warn("[NYD] cash truck: "..tostring(res))end end
do local ok,res=pcall(function()return module("Rise").client({G=G,R=R,player=player,street=street,mix=mix,Motors=Motors,freeze=G.freeze})end)if ok then G.rise=res else warn("[NYD] rise: "..tostring(res))end end
do local ok,res=pcall(function()local kanzo for _,m in ipairs(Motors)do if m.id=="kanzo"then kanzo={asset=m.asset,paint=palette[m.color]}end end
do local ok,res=pcall(function()return module("Voice").client({muted=function()return mix.muted end})end)if ok then G.voice=res else warn("[NYD] voices: "..tostring(res))end end 
return module("Story").client({fit=module("Voice").fit,G=G,R=R,player=player,street=street,flow=flow,light=light,mix=mix,kanzo=kanzo,freeze=G.freeze,done=function()local n=root:FindFirstChild("CareerNet")if n then n:FireServer("arrival")end end})end)
if ok then G.story=res else warn("[NYD] story: "..tostring(res))end end
do local ok,res=pcall(function()local wall return module("Liberty").client({G=G,R=R,player=player,street=street,parent=scene,mix=mix,store=root,car=function()return v end,cars=function()return flow.cars end,say=function(text)ui:message(text,3.4,now)end,
gateWall=function()wall=wall or workspace:FindFirstChild("LibertyGate")return wall end})end)if ok then G.liberty=res else warn("[NYD] airport gates: "..tostring(res))end end
do local ok,res=pcall(function()return module("Market").client({G=G,R=R,player=player,street=street,Motors=Motors,Estate=module("Estate"),Works=module("Works"),palette=palette,freeze=G.freeze,car=function()return v end,
garage=function()return G.estate and G.estate.garage()or{}end,look=function(id)return G.estate and(G.estate.look(id))or 1 end,mods=function(id)return G.works and G.works.mine(id)or nil end,chime=function()mix:chime()end})end)if ok then G.market=res else warn("[NYD] market: "..tostring(res))end end
task.spawn(function()for _=1,400 do if G.treeKit(G.winter)then return end task.wait(.6)end end) 
if G.winter then local ok,res=pcall(function()return module("Winter").client({G=G,R=R,player=player,street=street,store=root,button=function()return exitButton end,say=function(t)ui:message(t,4,now)end,chime=function()mix:chime()end})end)if ok then G.snow=res else warn("[NYD] winter: "..tostring(res))end end
do local ok,res=pcall(function()return module("Aurora").client({G=G,player=player,mix=mix})end)if ok then G.aurora=res else warn("[NYD] aurora: "..tostring(res))end end
do local ok,res=pcall(function()return module("LunaPark").client({G=G,R=R,player=player,street=street,Peds=module("Peds"),net=root:WaitForChild("LunaNet",40),freeze=G.freeze,car=function()return not garage and not visiting and not G.limbo and v or nil end,
breathe=function()task.wait()end,say=function(t,s)ui:message(t,s or 4,now)end,chime=function()mix:chime()end})end)if ok then G.luna=res else warn("[NYD] luna: "..tostring(res))end
ok,res=pcall(function()return module("Parkside").client({G=G,R=R,Park=module("LunaPark"),Rooms=module("Rooms"),breathe=function()task.wait()end,car=module("RedwaterData").el_car})end)if ok then G.parkside=res else warn("[NYD] park side: "..tostring(res))end 
ok,res=pcall(function()return module("LandView").client({G=G,R=R,Park=module("LunaPark"),breathe=function()task.wait()end,free=function(x,z)return module("Riverdale").free(x,z)and module("Port").free(x,z)and module("Queens").free(x,z)and module("Edge").free(x,z)and module("Hamptons").free(x,z)end})end)if ok then G.landView=res else warn("[NYD] land: "..tostring(res))end 
ok,res=pcall(function()return module("RedwaterView").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Peds=module("Peds"),store=root,breathe=function()task.wait()end,chime=function()mix:chime()end,oneShot=function(...)if street.oneShot then street.oneShot(...)end end, 
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,foot=function()if not street.on then return nil end local ch=player.Character return ch and ch:FindFirstChild("HumanoidRootPart")end})end)if ok then G.red=res else warn("[NYD] redwater: "..tostring(res))end end
do local ok,res=pcall(function()return module("Trade").client({G=G,R=R,player=player,street=street,Atlas=module("Atlas"),store=root,freeze=G.freeze,car=function()return Vector3.new(v.x,v.y or 0,v.z)end,say=function(t,s)ui:message(t,s or 4,os.clock())end,chime=function()mix:chime()end})end)if ok then G.trade=res else warn("[NYD] trade: "..tostring(res))end end
do local ok,res=pcall(function()return module("Perks").client({G=G,player=player,street=street,Motors=Motors,palette=palette,freeze=G.freeze,message=function(t)ui:message(t,4,os.clock())end,chime=function()mix:chime()end})end)if ok then G.perks=res else warn("[NYD] perks: "..tostring(res))end end
do local ok,res=pcall(function()return module("Gang").client({G=G,R=R,player=player,street=street,chime=function()mix:chime()end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,os.clock())end end})end)if ok then G.gangs=res else warn("[NYD] gangs: "..tostring(res))end end
function G.ask2(o,done) 
if o.name=="NYDMeetAsk"and player:GetAttribute("Caper")then if done then done(false)end return end 
local gui=player:WaitForChild("PlayerGui")local old=gui:FindFirstChild(o.name)if old then old:Destroy()end
local s=Instance.new("ScreenGui")s.Name=o.name s.ResetOnSpawn=false s.DisplayOrder=57 s.IgnoreGuiInset=true s.Parent=gui
local vp=camera.ViewportSize local k=math.clamp(math.min(vp.X/900,vp.Y/520),.62,1.2)if vp.X<vp.Y then k=math.clamp(vp.X/460,.62,1.2)end
local function round(q,r)local u=Instance.new("UICorner")u.CornerRadius=UDim.new(0,r*k)u.Parent=q end
local f=Instance.new("Frame")f.AnchorPoint=Vector2.new(.5,0)f.Position=UDim2.new(.5,0,0,(vp.X<vp.Y and 210 or 108)*k)f.Size=UDim2.fromOffset(440*k,126*k)f.BackgroundColor3=Color3.fromRGB(12,17,24)f.BackgroundTransparency=.06 f.BorderSizePixel=0 f.Parent=s round(f,16)
local function text(y,h,msg,size,color,font)local t=Instance.new("TextLabel")t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(16*k,y*k)t.Size=UDim2.fromOffset(408*k,h*k)t.Font=font t.TextSize=size*k t.TextColor3=color t.Text=msg t.TextTruncate=Enum.TextTruncate.AtEnd t.Parent=f end
text(10,24,o.title,18,Color3.fromRGB(244,248,252),Enum.Font.GothamBlack)text(35,18,o.sub or "",13,Color3.fromRGB(157,176,194),Enum.Font.GothamMedium)
for i,q in ipairs({{12,252,o.yes,0xFFB03A,0x14181F,true},{272,156,o.no,0x2B3645,0xF4F8FC,false}})do local b=Instance.new("TextButton")b.Position=UDim2.fromOffset(q[1]*k,66*k)b.Size=UDim2.fromOffset(q[2]*k,48*k)b.BackgroundColor3=G.color(q[4])b.BorderSizePixel=0 b.Font=Enum.Font.GothamBlack b.TextSize=16*k b.TextColor3=G.color(q[5])b.Text=q[3]b.Name=q[6]and "Yes"or "No"b.Selectable=false b.Parent=f round(b,12)b.Activated:Connect(function()if s.Parent then s:Destroy()done(q[6])end end)end
task.delay(o.sec or 24,function()if s.Parent then s:Destroy()end end)
end
do local say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end
local go=function(q)if G.life then pcall(G.life.go,q,true)end end local row=function(t)if G.gangs then G.gangs.row(t)end end
local ok,res=pcall(function()return module("Swat").client({G=G,R=R,player=player,street=street,flow=flow,Motors=Motors,Chase=module("Chase"),store=root,say=say,chime=function()mix:chime()end,sound=sound,row=row,go=go,ask=G.ask2,character=character,scene=scene,
car=function()if garage or visiting or G.limbo then return nil end return v,rig,spec end})end)if ok then G.swat=res else warn("[NYD] swat: "..tostring(res))end
ok,res=pcall(function()return module("Jail").client({G=G,R=R,player=player,street=street,store=root,say=say,chime=function()mix:chime()end,sound=sound,row=row,go=go,ask=G.ask2})end)if ok then G.jail=res else warn("[NYD] jail: "..tostring(res))end end
do local say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end
local ok,res=pcall(function()return module("Fight").client({G=G,R=R,player=player,street=street,store=root,parent=scene,say=say,row=function(t)if G.gangs then G.gangs.row(t)end end,chime=function()mix:chime()end,alarm=function()if G.shake~=false then mix:chime()end end,
character=character,one=arms.oneShot,cam=function()return camera end})end)if ok then G.fight=res else warn("[NYD] fight: "..tostring(res))end
ok,res=pcall(function()return module("Aboard").client({G=G,player=player,players=function()return game:GetService("Players"):GetPlayers()end,street=street,flow=flow,parent=scene,Motors=Motors,car=function()return v,rig end,index=function()return index end,
hidden=function()return garage or visiting or false end,cabin=function()return cameraMode==3 end})end)if ok then G.aboard=res else warn("[NYD] aboard: "..tostring(res))end
ok,res=pcall(function()return module("Tags").client({G=G,R=R,player=player,street=street,Motors=Motors,store=root,parent=scene,garage=function()return G.estate and G.estate.garage()or{}end,car=function()return v,rig,spec end,freeze=function(on)G.freeze(on)end,say=say,chime=function()mix:chime()end,
cam=function()return camera end,hidden=function()return garage or visiting or G.limbo or false end,stamp=function(at)arms.oneShot(109316755832781,at,1.1,.55,90)end})end)if ok then G.plates=res else warn("[NYD] plates: "..tostring(res))end
ok,res=pcall(function()return module("Loan").client({G=G,player=player,Players=game:GetService("Players"),Motors=Motors,store=root,say=say})end)if ok then G.loans=res else warn("[NYD] keys: "..tostring(res))end
ok,res=pcall(function()return module("Party").client({G=G,R=R,player=player,street=street,flow=flow,store=root,parent=scene,say=say,row=function(t)if G.gangs then G.gangs.row(t)end end,chime=function()mix:chime()end,character=character,car=function()return v,rig end,cam=function()return camera end,
hidden=function()return garage or visiting or false end,input=input})end)if ok then G.party=res else warn("[NYD] party: "..tostring(res))end
run:BindToRenderStep("NYDAboard",Enum.RenderPriority.Camera.Value+3,function(dt)if G.plates then G.safe("plates",G.plates.tick,math.min(dt,.1))end if G.aboard then G.safe("aboard",G.aboard.tick,math.min(dt,.1))end if G.fight then G.safe("fight",G.fight.tick,math.min(dt,.1))end if G.party then G.safe("party",G.party.tick,math.min(dt,.1))end end)
end
do local ok,res=pcall(function()return module("CoralView").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Peds=module("Peds"),store=root,copter=function()return G.copter end,breathe=function()task.wait()end,ask=G.ask2,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,
row=function(t)if G.gangs then G.gangs.row(t)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,car=function()return not garage and not visiting and not G.limbo and v or nil end})end)if ok then G.coral=res else warn("[NYD] coral: "..tostring(res))end end 
if G.winter then task.spawn(function()local ok,res=pcall(function()return module("Newyear").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),store=root,ask=G.ask2,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end})end)if ok then G.newyear=res else warn("[NYD] newyear: "..tostring(res))end end)end 
do local ok,res=pcall(function()return module("HillsView").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),store=root,input=input,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end})end)if ok then G.hills=res else warn("[NYD] hills: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Walkin").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Motors=Motors,net=function()return G.estateNet end,owned=function(id)return string.find(player:GetAttribute("Owned")or "",'"'..id..'"',1,true)~=nil end,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,
car=function()if player:GetAttribute("NoCar")or player:GetAttribute("OnFoot")or G.limbo then return nil end return v end,model=function()return index end})end)module("Hills").at=function()if street.on or G.copter and G.copter.flying then return camera.CFrame.Position.Y end return v and v.y or 1e9 end if ok then G.walkin=res else warn("[NYD] walkin: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Garage").client({G=G,R=R,player=player,street=street,Motors=Motors,palette=palette,Walk=module("Walkin"),freeze=G.freeze,chime=function()mix:chime()end,net=function()return G.estateNet end,garage=function()return G.estate and G.estate.garage()or{}end,
look=function(id)return G.estate and(G.estate.look(id))or 1 end,mods=function(id)return G.works and G.works.mine(id)or nil end,veil=function(on,t)if G.estate then G.estate.veil(on,t)end end,beach=function()return G.estate and G.estate.beachBays()end,
bay=function(f,k)local E=module("Estate")return E.room(f)*E.bay(k)end})end)if ok then G.garage=res else warn("[NYD] garage: "..tostring(res))end end 
do local ok,res=pcall(function() 
return module("Cargo").client({G=G,R=R,player=player,street=street,store=root,Rooms=module("Rooms"),Park=module("LunaPark"),Peds=module("Peds"),Atlas=module("Atlas"),chime=function()mix:chime()end,car=function()return V(v.x,v.y or 0,v.z)end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end})end)if not ok then warn("[NYD] cargo: "..tostring(res))end end
do local ok,res=pcall(function() 
return module("Boot").client({G=G,player=player,street=street,Rooms=module("Rooms"),Park=module("LunaPark"),freeze=G.freeze,camera=function()return camera end,
car=function()if player:GetAttribute("NoCar")or not rig or not rig.body or not rig.body.PrimaryPart or garage then return nil end return rig.body.Parent and rig.body,rig.body.PrimaryPart.CFrame,rig.skin and rig.skin.meta and rig.skin.meta.dims or{width=6.6,height=4.6,rear=7.4,front=-7.4},car end})end)if not ok then warn("[NYD] boot: "..tostring(res))end end
do local ok,res=pcall(function() 
local k=module("Doors").client({G=G,player=player,street=street,store=root,flow=flow,rig=function()return rig,v end,sound=function(on)if G.work and rig and rig.body then G.work(on and "open"or "shut",rig.body.PrimaryPart,.5)end end})
if G.enterPrompt and G.enterPrompt.Parent then k.prompt(G.enterPrompt.Parent)end end)if not ok then warn("[NYD] doors: "..tostring(res))end end
do local ok,res=pcall(function() 
local hands=module("Hands").client({G=G,player=player,Guns=Guns,Boutique=module("Boutique")})
return module("Fuel").client({G=G,R=R,player=player,street=street,store=root,Hands=hands,Rooms=module("Rooms"),camera=function()return camera end,freeze=G.freeze,chime=function()mix:chime()end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,
car=function()if player:GetAttribute("NoCar")or not rig or not rig.body or not rig.body.PrimaryPart or garage then return nil end return v,rig.body.PrimaryPart.CFrame,rig.skin and rig.skin.meta and rig.skin.meta.dims or{width=6.6,height=4.6,rear=7.4,front=-7.4},rig.body end})end)
if not ok then warn("[NYD] fuel: "..tostring(res))end end
do local ok,res=pcall(function()return module("Burglar").client({Atlas=module("Atlas"),G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Peds=module("Peds"),store=root,input=input,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,
carPos=function()if player:GetAttribute("NoCar")then return nil end return Vector3.new(v.x,v.y or 0,v.z),v.yaw end,fences=(function()local t={}for _,s in ipairs(module("Life").spots(R))do if s.kind=="fence"then t[#t+1]=s.p end end return t end)()})end)if ok then G.burglar=res else warn("[NYD] burglar: "..tostring(res))end end 
do local ok,res=pcall(function()local kit={G=G,R=R,Park=module("LunaPark"),Rooms=module("Rooms"),breathe=function()task.wait()end}G.riverdale=module("Riverdale").client(kit)kit.player,kit.street,kit.store,kit.Motors,kit.palette,kit.estate=player,street,root,Motors,palette,G.riverdale
kit.say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end kit.chime=function()mix:chime()end kit.go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end kit.oneShot=function(...)if street.oneShot then street.oneShot(...)end end G.queens=module("Queens").client(kit)G.scrap=module("Scrap").client(kit)G.spray=module("Spray").client(kit)kit.sound=sound G.uptown=module("Uptown").client(kit)G.edge=module("Edge").client(kit)G.hamptons=module("Hamptons").client(kit)kit.free=function(x,z)if not module("Uptown").free(x,z)or not module("Edge").free(x,z)then return false end local d=module("Land").road(x,z)return not d or d>12 end G.green=module("Green").client(kit)G.museum=module("Museum").client(kit)kit.freeze=G.freeze G.fort=module("Fort").client(kit)return module("Port").client(kit)end)if ok then G.port=res else warn("[NYD] port: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Pay").client({player=player,store=root,chime=function()mix:chime()end,say=function(a,b,s)if street.on then arms.say(a,b,s)else ui:message(b and a.."  •  "..b or a,s or 4,os.clock())end end})end)if ok then G.pay=res else warn("[NYD] pay: "..tostring(res))end end
do local ok,res=pcall(function()return module("Atm").client({G=G,R=R,store=root,player=player,sound=function(at,how)mix.crash(how=="ram"and "h"or "l",.8,1.05,at)mix.crash("d",.5,1.1,at)end})end)if ok then G.atm=res else warn("[NYD] cash machines: "..tostring(res))end end
do local ok,res=pcall(function()return module("Night").client({G=G,R=R,player=player,street=street,store=root,ui=ui,input=input,Force=module("Force"),Motors=Motors,light=light,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,
veil=function(on,t,s)if G.estate then G.estate.veil(on,t,s)end end,glass=function(at)mix.crash("g",1,1,at)mix.crash("d",.7,1.15,at)end})end)if ok then G.firstNight=res else warn("[NYD] the first night: "..tostring(res))end end 
G.voiceLong=module("Voice").long
do local ok,res=pcall(function()return module("Caper").client({G=G,R=R,Rooms=module("Rooms"),player=player,street=street,store=root,input=input,Force=module("Force"),Crew=module("Crew"),Scenes=module("Scenes"),light=light,car=function()return v end,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,
veil=function(on,t,s)if G.estate then G.estate.veil(on,t,s)end end,noise=function(_,at)mix.crash("g",.8,1.1,at)end})end)if ok then G.caper=res else warn("[NYD] the big jobs: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Ten").client({ask=G.ask2,G=G,R=R,palette=palette,player=player,street=street,ui=ui,store=root,Motors=Motors,spots=module("Life").spots(R),say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,
where=function()local _,r=character()return street.on and r and r.Position or v and Vector3.new(v.x,v.y or 0,v.z)or Vector3.new(R.origin,0,0)end,slow=function()return v~=nil and math.abs(v.speed)<6 end,draw=function()if G.career and G.career.tenDraw then G.career.tenDraw()end end})end)if ok then G.ten=res else warn("[NYD] the ten: "..tostring(res))end end
do local ok,res=pcall(function()return module("Start").client({veil=function(on,t,s)if G.estate then G.estate.veil(on,t,s)end end,G=G,R=R,player=player,street=street,ui=ui,store=root,input=input,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,ask=G.ask2,
car=function()return not garage and not visiting and not G.limbo and not street.on and v or nil end})end)if ok then G.start=res else warn("[NYD] start: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Gold").client({G=G,R=R,D=D,player=player,street=street,flow=flow,store=root,scene=scene,Chase=module("Chase"),say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,row=function(t)if G.gangs then G.gangs.row(t)end end,chime=function()mix:chime()end,
officer=function()return G.swat~=nil and G.swat.on()end,car=function()return not garage and not visiting and not G.limbo and not street.on and v or nil end})end)if ok then G.gold=res else warn("[NYD] gold: "..tostring(res))end end 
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
run:BindToRenderStep("NewYorkDrive",Enum.RenderPriority.Camera.Value+2,function(dt)local t_=os.clock()render(dt)t_=os.clock()-t_ G.frameCost=(G.frameCost or 0)+t_ G.frameCount=(G.frameCount or 0)+1 if t_>(G.frameWorst or 0)then G.frameWorst=t_ end if G.boom then G.boom.tick(math.min(dt,.1))end end)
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
local t0=os.clock()local O=G.opening local function say(t)if O and O.say then O.say(t)end end say("ГОТОВИМ ВАШЕ МЕСТО")
repeat
task.wait(.1)
if player:GetAttribute("OnFoot")==true and not street.on then setFoot(true)end 
local t=os.clock()-t0 ui:progress(.6+.1*math.min(1,t/6))if t>7 then say("СЕРВЕР ОТВЕЧАЕТ ДОЛЬШЕ ОБЫЧНОГО")end
until street.on or not G.limbo or os.clock()-t0>(ok and 30 or 1)
if not street.on and G.limbo then
task.spawn(error,string.format("[NYD] no place after %.0f s: foot %s, no car %s, flat %s, ping %.2f",os.clock()-t0,tostring(player:GetAttribute("OnFoot")),tostring(player:GetAttribute("NoCar")),tostring(player:GetAttribute("InApartment")),player:GetNetworkPing()),0)
toGarage() 
end
do
local _,hrp=character()local places={}local film=player:GetAttribute("StartFilm")==true
if street.on and hrp then places[1]=hrp.Position elseif not garage and v then places[1]=Vector3.new(v.x,v.y or 0,v.z)end
if film and G.story then places[#places+1]=Vector3.new(R.origin+3300,20,1500)end
if#places>0 then G.safe("warm",module("Opening").warm,places,street.on and not film and 170 or 300,8,function(k)ui:progress(.7+.29*k)say("ЗАГРУЖАЕМ УЛИЦЫ И МАШИНЫ   "..math.floor(k*100).." %")end)end
if film and G.start then G.start.film()end
end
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
local part={}for k,tag in pairs({tex="GraphicsTexture",mesh="GraphicsMeshParts",inst="Instances",lua="LuaHeap",snd="Sounds",phy="PhysicsParts",script="Script",gui="Gui"})do 
pcall(function()part[k]=math.floor(game:GetService("Stats"):GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag[tag]))end)
end
local cam=CAM()
do local long=0 for _,d in ipairs(frames)do if d>.05 then long+=1 end end part.long=long part.lua1=math.floor((G.frameCost or 0)/math.max(1,G.frameCount or 1)*10000)part.luaw=math.floor((G.frameWorst or 0)*1000)part.star=player:GetAttribute("Wanted")or 0 G.frameCost,G.frameCount,G.frameWorst=0,0,0 end 
pcall(function()part.ping=math.floor(player:GetNetworkPing()*1000)end)
local stats=game:GetService("Stats")
for k,q in pairs({kin={"DataReceiveKbps",1},kout={"DataSendKbps",1},cpu={"RenderCPUFrameTime",10000},gpu={"RenderGPUFrameTime",10000},draw={"SceneDrawcallCount",1},shad={"ShadowsDrawcallCount",1},tri={"SceneTriangleCount",.001},beat={"HeartbeatTime",10000}})do
pcall(function()local x=stats[q[1]]if type(x)=="number"and x==x then part[k]=math.floor(x*q[2])end end)
end
local rows,words={},{}for name,h in pairs(G.heavy)do rows[#rows+1]={name,h[1]/n*1000,h[2]*1000}end table.sort(rows,function(a,b)return a[2]+a[3]*.05>b[2]+b[3]*.05 end)
for i=1,math.min(4,#rows)do words[i]=string.format("%s %.1f/%.0f",rows[i][1],rows[i][2],rows[i][3])end table.clear(G.heavy)
pcall(function()
channel:FireServer("perf",{slow=table.concat(words,", "),fps=math.floor(n/sum+.5),low=math.floor(1/math.max(slow,1e-3)+.5),mem=math.floor(mem),
q=G.quality,touch=input.TouchEnabled,h=cam and math.floor(cam.ViewportSize.Y)or 0,car=spec and spec.asset or "",
foot=player:GetAttribute("OnFoot")==true,part=part,x=math.floor((camera.CFrame.Position.X-R.origin)/100+.5)*100,z=math.floor(camera.CFrame.Position.Z/100+.5)*100})
end)
end
frames={}
end
end)
task.spawn(function()
local shelves,list,turn={},{},1 
local out=setmetatable({},{__mode="k"})
task.spawn(function()
while true do
task.wait(1.5)
local pick,oldest=nil,os.clock()-40
for _,m in ipairs(workspace:GetChildren())do
if(m:IsA("Model")or m:IsA("Folder"))and(m.Name:sub(1,3)=="NYD"or m.Name=="TideBank")then local s_=shelves[m]if not s_ then pick=m break elseif s_.at<oldest then pick,oldest=m,s_.at end end
end
if pick then
local l,n,todo={},0,{pick}
while#todo>0 do 
local m=table.remove(todo)
for _,p in ipairs(m:GetChildren())do
if p:IsA("Light")then l[#l+1]=p elseif not p:IsA("Decal")and not p:IsA("GuiBase")then todo[#todo+1]=p end
n+=1 if n%200==0 then task.wait()end
end
end
shelves[pick]={l=l,at=os.clock()}table.clear(list)
for m,s_ in pairs(shelves)do if not m.Parent then shelves[m]=nil else for _,p in ipairs(s_.l)do list[#list+1]=p end end end
end
end
end)
while true do
task.wait(.05)
local eye=camera.CFrame.Position
for _=1,min(24,#list)do
turn=turn%#list+1 local p=list[turn]
local host=p.Parent local at=host and(host:IsA("BasePart")and host.Position or host:IsA("Attachment")and host.WorldPosition)
if at then
local far=(at-eye).Magnitude>p.Range*2+(G.quality==1 and 90 or 190)
if far then if p.Enabled then p.Enabled=false out[p]=true end
elseif out[p]then out[p]=nil p.Enabled=true end
end
end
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
if G.arms and G.arms.carView then G.arms.carView(2)cameraMode=1 end 
if G.story then G.story.auto=G.story.playing or G.story.shown G.story.shown=true end 
if G.ten then G.ten.off=true end 
local function status(name)local ch=player.Character local p=ch and ch.HumanoidRootPart.Position
report(name,"| foot",street.on,"limbo",G.limbo,"garage",garage,"room",player:GetAttribute("InApartment"),"park",player:GetAttribute("InParking"),"nocar",player:GetAttribute("NoCar"),"at",p and string.format("%d %d %d",p.X-R.origin,p.Y,p.Z),"car",index,string.format("%d %d",v.x-R.origin,v.z))end
local function shown_()local n,l=0,{}if G.estate then for k,s in pairs(G.estate.shown)do n+=1 l[#l+1]=k..":"..Motors[s.i].id end end table.sort(l)return n,table.concat(l," ")end
local function shooter()
local HS=REAL:GetService("HttpService")_G.NYDINSET=58 local pics={}
local function hx(c)return string.format("%02x%02x%02x",math.floor(c.R*255+.5),math.floor(c.G*255+.5),math.floor(c.B*255+.5))end
local function grad(g)if not g then return nil end local k={}for _,p in ipairs(g.Transparency.Keypoints)do k[#k+1]={math.floor(p.Time*1000)/1000,p.Value}end local q,any={},false for _,p in ipairs(g.Color.Keypoints)do q[#q+1]={math.floor(p.Time*1000)/1000,hx(p.Value)}any=any or hx(p.Value)~="ffffff"end return{g.Rotation,k,any and q or nil}end
local function node(c,dy,dx)local n={}local p,s=c.Position,c.Size local cr,st,sc=c:FindFirstChildOfClass("UICorner"),c:FindFirstChildOfClass("UIStroke"),c:FindFirstChildOfClass("UIScale")
n.p={p.X.Scale,p.X.Offset-(dx or 0),p.Y.Scale,p.Y.Offset-(dy or 0)}n.s={s.X.Scale,s.X.Offset,s.Y.Scale,s.Y.Offset}n.a={c.AnchorPoint.X,c.AnchorPoint.Y}n.r=c.Rotation n.b=hx(c.BackgroundColor3)n.t=c.BackgroundTransparency n.z=c.ZIndex n.k=sc and sc.Scale or 1
if cr then n.c={cr.CornerRadius.Scale,cr.CornerRadius.Offset}end if st then if not(st.ApplyStrokeMode==Enum.ApplyStrokeMode.Contextual and(c:IsA("TextLabel")or c:IsA("TextButton")))then n.e={hx(st.Color),st.Thickness,st.Transparency,grad(st:FindFirstChildOfClass("UIGradient"))}end end n.g=grad(c:FindFirstChildOfClass("UIGradient"))if c.ClipsDescendants then n.q=1 end
if c:IsA("ImageLabel")and c.ImageTransparency<.98 then local ro,rs_=c.ImageRectOffset,c.ImageRectSize n.m={(c.Image:gsub("%D","")),ro.X,ro.Y,rs_.X,rs_.Y,hx(c.ImageColor3),c.ImageTransparency}end
if c:IsA("ViewportFrame")then n.v=1 n.t=1 local z,y=0,0 for _,q in ipairs(c:GetChildren())do if q:IsA("BasePart")then z=math.max(z,q.Size.Magnitude)end end end
if(c:IsA("TextLabel")or c:IsA("TextButton"))and c.Text~=""then n.x={c.Text,c.TextScaled and 0 or c.TextSize,hx(c.TextColor3),c.TextTransparency,c.TextXAlignment.Name,c.TextYAlignment.Name}end
local ch_={}for _,q in ipairs(c:GetChildren())do if q:IsA("GuiObject")and q.Visible then ch_[#ch_+1]=node(q,c:IsA("ScrollingFrame")and c.CanvasPosition.Y or 0,c:IsA("ScrollingFrame")and c.CanvasPosition.X or 0)end end if#ch_>0 then n.h=ch_ end return n end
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
AR.view=function()return _G.NYDVIEW end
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
guard("burglar108",function() 
local V=Vector3.new local X=R.origin local B=module("Burglar")local S,K,L=H.atelier.burglar,G.burglar,G.hills assert(S and K and L,"module missing")local pr=H.profile[me]local cash0,life0=pr.cash,pr.life.homes pr.life.homes=nil S.beat=function()end
v.speed=0 player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)player:SetAttribute("InApartment",nil)player:SetAttribute("InParking",nil)player:SetAttribute("InStore",nil)player:SetAttribute("Wanted",0)flow.enabled=false local ch=player.Character local root=ch.HumanoidRootPart root.Anchored=false
local eye local function live_(t)local t1=os.clock()repeat if eye then camera.CFrame=CFrame.lookAt(eye,root.Position)end frames(1)if eye then L.homes(eye.X-X,eye.Z)end task.wait()until os.clock()-t1>t end local function put(p)ch:PivotTo(CFrame.new(p))root.AssemblyLinearVelocity=Vector3.zero eye=p+V(4,5,8)end
local function solve(how)for _=1,60 do if G.lock.game then break end live_(.05)end local g=G.lock.game assert(g,"no lock on the screen")local level=g.o.level if how=="left"then G.lock.close("left")live_(.4)return level end
for _=1,1500 do if G.lock.game~=g then break end g.want=how=="lost"and(g.L.goal>0 and -88 or 88)or g.L.goal if math.abs(g.L.pick-g.want)<2 then g.force=true g.hold=true else g.force=false g.hold=nil end G.lock.tick(1/30)end live_(.3)assert(G.lock.game~=g,"the lock hangs")return level,g.L.over end
for _,id in ipairs({3,1,2,4})do local e=S.h[id]local base=B.base(e.h.kind)local at=function(q)return e.cf*q end S.tip={id=99,till=1e12}S.h[99]=S.h[99]or{st="closed",h=e.h}
local D=module("RoomsData")["house_"..e.h.kind].marks.door put(at(V(D[1],4,D[3]+2)))for i=1,200 do live_(.1)if K.near and L.houses[id].m and K.door.Enabled then break end end report("BURGLAR108 house",id,e.h.kind,"prompt",K.door.Enabled,K.door.ActionText,K.door.ObjectText)assert(K.door.Enabled and K.near.h.id==id)
S.asleep=function()return id~=1 end local now=S.clock()if id==3 then assert(S.pick(me,id))solve("left")assert(not S.try[me]and e.st=="closed"and(player:GetAttribute("Wanted")or 0)==0,"leaving the lock alone is punished")end assert(S.pick(me,id))S.try[me].t-=3 local level,over=solve()report("BURGLAR108 lock",level,over,e.st)assert(level>=1 and level<=3)for i=1,30 do live_(.1)if e.st=="open"then break end end assert(e.st=="open","the door stays shut")
for i=1,150 do live_(.1)if K.rooms[id]and K.rooms[id].stocked and(L.houses[id].swing or 0)>1.4 then break end end local r=K.rooms[id]local n=0 for _ in pairs(r and r.items or{})do n+=1 end report("BURGLAR108 open: rooms",r~=nil and#r.m:GetDescendants(),"things",n,"swing",L.houses[id].swing,"card",K.gui.Enabled)assert(r and n>=6 and K.gui.Enabled)
local rp=RaycastParams.new()rp.FilterDescendantsInstances={L.houses[id].m}rp.FilterType=Enum.RaycastFilterType.Include rp.RespectCanCollide=true local a,b=at(V(D[1],3,D[3]+3)),at(V(D[1],3,D[3]-7))local hit=workspace:Spherecast(a,1.05,b-a,rp)assert(not hit,"the door is blocked by "..tostring(hit and hit.Instance.Name).." "..tostring(hit and e.cf:PointToObjectSpace(hit.Position)))
put(b)live_(.8)report("BURGLAR108 inside he stands",string.format("%.2f",e.cf:PointToObjectSpace(root.Position).Y),"even light",G.inHouse)assert(G.inHouse and math.abs(e.cf:PointToObjectSpace(root.Position).Y-3)<1.2)
local PF=REAL:GetService("PathfindingService")for i,q in ipairs(B.LOOT[base])do local w=at(B.spot(module("Rooms"),e.h,q))local best=99 
for k=0,11 do local p=w+V(math.cos(k*.5236)*4.2,0,math.sin(k*.5236)*4.2)p=V(p.X,at(V(0,3,0)).Y,p.Z)if B.inside(e.h,e.cf,p,-1.2)and#workspace:GetPartBoundsInBox(CFrame.new(p),V(1.8,4,1.8),(function()local o=OverlapParams.new()o.FilterDescendantsInstances={L.houses[id].m}o.FilterType=Enum.RaycastFilterType.Include return o end)())==0 then best=4.2 end end if best>9 then report("BURGLAR108 out of reach",e.h.kind,q.name)end assert(best<9,q.name)end
local function walk(speed,sec)e.noise=0 e.awake=nil for i=1,math.floor(sec*4)do local p=at(V(D[1],3,2+((i%2==0)and 0 or 1)*speed*.25))root.Anchored=true ch:PivotTo(CFrame.new(p))now+=.25 S.tick(now,.25)end root.Anchored=false return e.noise,e.awake end
e.alarm=1e12 e.back=nil if e.sleep then local n1=walk(8,8)local n2=walk(16,8)local _,aw=walk(23,8)report("BURGLAR108 noise crouched",string.format("%.0f",n1),"walking",string.format("%.0f",n2),"running wakes",aw~=nil)assert(n1<12 and n2>25 and n2<60 and aw)e.awake=nil e.call=nil e.noise=0 end
put(at(B.PANEL[base]+V(0,-1.6,-3)))live_(.3)assert(S.quiet(me),"panel out of reach")live_(.4)assert(K.job.quiet and not r.panel.Enabled)
local got=0 for i,q in ipairs(B.LOOT[base])do if not q.big then local w=at(B.spot(module("Rooms"),e.h,q))put(V(w.X,at(V(0,3,0)).Y,w.Z))live_(.12)if S.take(me,i)then got+=1 end end end live_(.4)report("BURGLAR108 bag",got,#S.loot[me].items,S.loot[me].sum,"device",K.bag,K.sum)assert(got==4 and K.bag==4 and K.sum==S.loot[me].sum)
e.items[7]=true do local q=B.LOOT[base][7]local w=at(q.pos)put(V(w.X,at(V(0,3,0)).Y,w.Z))live_(.2)assert(S.take(me,7))live_(.3)assert(player:GetAttribute("Carry")and ch:FindFirstChild("BurglarSafe")and K.hand)end
if id==3 or id==1 then player:SetAttribute("NoCar",false)local w=at(V(0,0,60))H.carAt[me]=V(w.X,0,w.Z)v.x,v.y,v.z=w.X,0,w.Z assert(not S.trunk(me))put(V(w.X+6,4,w.Z))live_(.6)report("BURGLAR108 at the car",K.boot.Enabled)assert(K.boot.Enabled and S.trunk(me))live_(.4)assert(K.safe and not K.hand and not ch:FindFirstChild("BurglarSafe"))player:SetAttribute("NoCar",true)
now+=1 S.tick(now,.25)for i=1,200 do now+=.25 S.tick(now,.25)if e.st=="guarded"then break end end live_(.6)report("BURGLAR108 left: state",e.st,"card",K.gui.Enabled,"door",L.houses[id].swing)assert(e.st=="guarded"and not K.gui.Enabled)
local f f=nil for _,q in ipairs(module("Life").spots(R))do if q.kind=="fence"then f=q.p break end end put(f+V(3,4,3))live_(.2)player:SetAttribute("Wanted",2)S.tick(now+1,.25)assert(S.loot[me],"sold with stars")player:SetAttribute("Wanted",0)local c1=pr.cash S.tick(now+2,.25)live_(.4)report("BURGLAR108 sold for",pr.cash-c1,"known",pr.life.homes.n)assert(pr.cash>c1+1500 and not S.loot[me]and K.bag==0)
else 
e.quiet=nil e.alarm=now player:SetAttribute("Wanted",0)put(b)live_(.2)e.seen[me]=now S.tick(now+.3,.25)live_(.4)report("BURGLAR108 alarm: stars",player:GetAttribute("Wanted"),"ring",K.job and K.job.ring)assert(player:GetAttribute("Wanted")>=2 and K.job.ring)S.drop(me,"bust")live_(.3)assert(K.bag==0 and not player:GetAttribute("Carry"))player:SetAttribute("Wanted",0)S.close(e,now)live_(.4)end
assert(S.pick(me,id)==nil)live_(.8)for i=1,40 do live_(.1)if not K.rooms[id]then break end end assert(not K.rooms[id],"rooms stay")e.till=now S.tick(now+3,.25)assert(e.st=="closed")
end
do local e=S.h[5]S.asleep=function()return true end put(e.cf*V(0,3,4))local now=S.clock()S.open(5,me,now)player:SetAttribute("Wanted",0)e.noise=120 S.tick(now+.2,.2)live_(.5)assert(e.awake and K.job.awake)S.tick(now+10,.2)live_(.3)report("BURGLAR108 owner called: stars",player:GetAttribute("Wanted"))assert(player:GetAttribute("Wanted")>=2)player:SetAttribute("Wanted",0)S.close(e,now)
local q=S.h[6]S.asleep=function()return false end put(q.cf*V(0,3,4))S.open(6,me,now)assert(q.back and not q.sleep)S.tick(q.back+.1,.2)assert(q.awake)S.close(q,now)local d=S.h[7]local D=module("RoomsData")["house_"..d.h.kind].marks.door put(d.cf*V(D[1],4,D[3]+2))live_(.2)assert(S.pick(me,7))S.try[me].t-=3 solve("lost")for _=1,20 do if d.st~="closed"then break end live_(.1)end assert(d.st=="guarded"and player:GetAttribute("Wanted")>=1)player:SetAttribute("Wanted",0)end
do local At=module("Atlas")local e=S.h[2]S.asleep=nil S.h[2].st="closed"workspace:SetAttribute("NYDHouses","4g;5o")workspace:SetAttribute("NYDTip",6)live_(.3)local a,b,c1=K.sign(4),K.sign(5),K.sign(6)report("BURGLAR108 signs",a,b,c1,(K.sign(7)),(At.look({kind="burgle",house=4,p=V(0,0,0)})))assert(a=="lock"and b=="unlock"and c1=="bag"and K.sign(7)=="mask")
put(S.h[2].cf*V(0,4,34))for _=1,40 do live_(.1)if K.marks[1]and K.marks[1].g.Enabled then break end end local n=0 for _,m in pairs(K.marks)do if m.g.Enabled then n+=1 end end report("BURGLAR108 signs over doors",n)assert(n>=2)
G.life.open()live_(.2)local map=pg:FindFirstChild("CityMap",true)local hub,one=map and map:FindFirstChild("MapIcon_house0",true),map and map:FindFirstChild("MapIcon_house7",true)report("BURGLAR108 map",hub and hub.Visible,one and one.Visible)assert(hub and one and hub.Visible~=one.Visible)G.life.close()S.show()workspace:SetAttribute("NYDTip",nil)end
pr.cash=cash0 pr.life.homes=life0 S.loot[me]=nil flow.enabled=true report("BURGLAR108 PASS")
end)
WALK109=function(only) 
local V=Vector3.new local X=R.origin local Walk=module("Walkin")local K=G.walkin assert(K,"no module")local pr=H.profile[me]local cash0=pr.cash flow.enabled=false local ch=player.Character local root=ch.HumanoidRootPart
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local function till(f,sec)for i=1,(sec or 8)*20 do if f()then return true end live_(.05)end return f()end
local WAYS={dunehouse={{{9.6,20,0},{9.6,12,0},{18,12,0},{19,5,0},{19,-24,0}},{{37.4,20.2,0},{42.6,20.2,0},{42.6,18.6,0},{42.6,-5.4,14},{42.6,-7.4,14},{30,-6.8,14},{18.4,-6.2,14},{17,5,14},{-11.6,5,14},{-11.6,12,14},{-18,12,14}},{{-9,3.6,0},{-12,5.4,0},{-20,5.4,0}}},
montauk={{{0,17.5,0},{0,12,0},{0,2,0},{-15,1.6,0},{-21.4,1.4,0},{-22,0,0},{-33,0,0},{-50,6,0}},{{0,5,0},{5.4,4.4,0},{6.4,2,0},{15.7,2,0},{15.7,13,0},{20.4,13.4,0},{20.5,12.4,0},{20.5,-9,13},{20.5,-11.6,13},{8.8,-11.6,13},{5.4,-10.7,13},{2,-10.6,13},{-6,-7,13}},{{8,-1,0},{15.4,-1,0},{21,-9,0},{26,-9,0},{33,-9,0},{40,-9,0}}},
ridge={{{35,31,0},{35,17,0},{40,18.4,0},{40,-15,14},{39,-15,14}},{{40,18.4,14},{40,-15,27.4},{34,-14,27.4}}},
azur={{{21.5,20.6,0},{21.5,18.6,0},{11.2,17.4,0},{11,3,0}}},isle={{{2.4,20.6,0},{2.4,14,0},{2.4,5,0}}},
cedar={{{1,19.5,0},{1,12,0},{1,5,0},{0,-2,0},{-9,-2.6,0}},{{11.1,15.6,0},{11.1,13.6,0},{11.1,-8.6,13.8},{11,-11,13.8},{16.4,-9.8,13.8},{21,-9.6,13.8}},{{16.2,8,0},{16.2,3.6,0},{21,3.6,0}}},
manor={{{0,24,0},{0,14,0},{-3,8,0},{-3,-10,0}},{{3.8,11.6,0},{3.8,9.5,0},{3.8,-12.2,14.2},{3.8,-14,14.2},{-2.6,-14,14.2},{-3,12,14.2},{0,14,14.2},{0,20,14.2}},{{22.6,-2.8,0},{30,-2.8,0}}},
ashford={{{0,20,-1.2},{0,9,0},{0,3,0},{0,-19,0},{0,-35,7.5},{0,-38,7.5},{10.5,-38,7.5},{10.5,-20.4,15},{10.5,-5,15},{0,-4,15},{0,3,15}},{{0,-9,0},{-17,-9,0},{-17,-13.9,0},{-28,-14.6,0},{-30.9,-16.4,0}},{{9,-19,0},{9,-43.4,0},{18,-43.4,0},{18,-40.6,0},{18,-19,-15},{18,-16.5,-15},{0,-14,-15},{0,50,-15}}}}
local ROAD={ridge=function(x,z)return z>-3400 end}
for _,h in ipairs(K.homes)do local f=h.f local id=f.id if only and not only[id]then continue end local base=f.base local function at(x,y,z)return(base*CFrame.new(x,y,z)).Position end
pr.owned[id]=nil player:SetAttribute("Owned",'["kanzo"]')for k,q in pairs({OnFoot=true,NoCar=true,InApartment=false,InParking=false,InStore=false,Wanted=0})do player:SetAttribute(k,q)end me:SetAttribute("Wanted",0)G.limbo=false root.Anchored=false
local leaf=base:PointToObjectSpace(h.hinge.Position)local mid=leaf+V(h.w/2,0,0)ch:PivotTo(CFrame.new(at(mid.X,3.6,mid.Z+7)))live_(1)
local portal=workspace:WaitForChild("NYDPortal_"..id,20)local room=workspace:WaitForChild("NYDApartment_"..id,20)assert(portal and room,"not built")local rm=room:FindFirstChild("Room_"..f.room)local om=portal:FindFirstChild("Room_"..f.outer)assert(rm and om,"no models")
local t1=os.clock()while((rm:GetAttribute("Baked")or 0)==0 or(om:GetAttribute("Baked")or 0)==0)and os.clock()-t1<60 do wait_(.5)end report("WALK109",id,"baked",rm:GetAttribute("Baked"),om:GetAttribute("Baked"),"price",f.price)assert((rm:GetAttribute("Baked")or 0)>=2 and(om:GetAttribute("Baked")or 0)>=1)
local rp=RaycastParams.new()rp.FilterDescendantsInstances={room,portal,h.fo,workspace.Terrain}rp.FilterType=Enum.RaycastFilterType.Include rp.RespectCanCollide=true
local function through()local a,b=at(mid.X,3.2,mid.Z+4),at(mid.X,3.2,mid.Z-4)local hit=workspace:Spherecast(a,1.05,b-a,rp)return hit==nil,hit and hit.Instance:GetFullName()end
local how how=function(t)local q=base:PointToObjectSpace(root.Position)report("WALK109 "..t,"open",h.open,"foot",player:GetAttribute("OnFoot"),"wanted",player:GetAttribute("Wanted"),"at",string.format("%.1f %.1f %.1f",q.X,q.Y,q.Z),"same body",root.Parent==player.Character,player.Character~=nil,"clock",string.format("%.1f",os.clock()),"seat",ch.Humanoid.SeatPart and ch.Humanoid.SeatPart:GetFullName(),"state",ch.Humanoid:GetState().Name,"speed",tostring(root.AssemblyLinearVelocity))local t_={}for _,p in ipairs(workspace:GetPartBoundsInBox(root.CFrame,V(6,8,6)))do if p.CanCollide and not p:IsDescendantOf(ch)then local c=base:PointToObjectSpace(p.Position)t_[#t_+1]=string.format("%s(%.1f %.1f %.1f)[%.1f %.1f %.1f]",p.Name,c.X,c.Y,c.Z,p.Size.X,p.Size.Y,p.Size.Z)end end report("WALK109 round him",table.concat(t_," "))end
live_(.8)local free,what=through()report("WALK109 stranger: door",free,what,"signs",#(h.prompts or{}))assert(not free and h.open==0,"the door is open for everybody")me:SetAttribute("Viewing",nil)
local look=press("Осмотреть",nil,16)assert(look,"no way to look at it")look()till(function()return h.open==1 end)live_(.1)free,what=through()report("WALK109 viewing",player:GetAttribute("Viewing"),"door",h.open,free,what)assert(player:GetAttribute("Viewing")==id and h.open==1 and free,"the way in is blocked")
ch:PivotTo(CFrame.new(at(mid.X,3.4,mid.Z-7)))till(function()return player:GetAttribute("InApartment")==id end)live_(.4)report("WALK109 inside",player:GetAttribute("InApartment"),"stands",string.format("%.2f",base:PointToObjectSpace(root.Position).Y),"even light",math.floor(game:GetService("Lighting").Ambient.R*255+.5))assert(player:GetAttribute("InApartment")==id and math.abs(base:PointToObjectSpace(root.Position).Y-3)<1.2)
ch:PivotTo(CFrame.new(at(mid.X,3.6,mid.Z+6)))do local t={}for i=1,14 do t[#t+1]=string.format("%.1f",base:PointToObjectSpace(root.Position).Z)if i<8 then task.wait()else live_(.1)end end report("WALK109 path",table.concat(t," "),"mid",mid.Z,"far",(at(mid.X,3.6,mid.Z+6)-root.Position).Magnitude)end till(function()return not player:GetAttribute("InApartment")end)if player:GetAttribute("InApartment")then local wi=module("Walkin")local pp=root.Position report("WALK109 stuck",tostring(base:PointToObjectSpace(pp)),"asked",tostring(base:PointToObjectSpace(at(mid.X,3.6,mid.Z+6))),"anchored",root.Anchored,"inside",wi.inside(f,pp),"onfoot",player:GetAttribute("OnFoot"),"same root",root==player.Character.HumanoidRootPart)end assert(not player:GetAttribute("InApartment"),"at home in the street")how("outside again")pr.cash=f.price+5000 local buy=press("Купить",nil,16)assert(buy,"cannot be bought")buy()live_(.6)buy=press("Купить",nil,16)if buy then buy()end till(function()return pr.owned[id]and player:GetAttribute("Home")==id end)live_(.3)report("WALK109 bought",pr.owned[id],pr.cash,player:GetAttribute("Home"),"to buy",(function()local n=0 for _,x in ipairs(h.prompts)do if x.Enabled then n+=1 end end return n end)())assert(pr.owned[id]and pr.cash<f.price and player:GetAttribute("Home")==id)
me:SetAttribute("Viewing",nil)player:SetAttribute("Viewing",nil)
local low=9 for i=1,40 do player:SetAttribute("Wanted",2)live_(.05)low=math.min(low,h.open)if low==0 then break end end report("WALK109 wanted: door",low,"stars",player:GetAttribute("Wanted"))assert(low==1,"his own door stays shut")for i=1,60 do player:SetAttribute("Wanted",0)live_(.05)if h.open==1 then break end end how("not wanted any more")assert(h.open==1)
for w,way in ipairs(WAYS[id]or{})do local last=way[1][3]for i=1,#way-1 do local a,b=way[i],way[i+1]local n=math.ceil(math.sqrt((a[1]-b[1])^2+(a[2]-b[2])^2))for k=0,n do local u=k/n local x,z,y=a[1]+(b[1]-a[1])*u,a[2]+(b[2]-a[2])*u,a[3]+(b[3]-a[3])*u
local hit=workspace:Raycast(at(x,last+3.4,z),V(0,-7,0),rp)local fl=hit and base:PointToObjectSpace(hit.Position).Y if not fl or math.abs(fl-last)>1.3 then report("WALK109 step",w,i,k,string.format("%.1f %.1f",x,z),"floor",fl,"before",last,hit and hit.Instance:GetFullName())end assert(fl and math.abs(fl-last)<=1.3,"no way there")last=fl
local over=OverlapParams.new()over.FilterDescendantsInstances={room,portal,h.fo}over.FilterType=Enum.RaycastFilterType.Include local n_,first=0,nil for _,p in ipairs(workspace:GetPartBoundsInBox(CFrame.new(at(x,last+3.4,z)),V(1.6,3,1.6),over))do if p.CanCollide then n_+=1 first=p end end if n_>0 then report("WALK109 in the way",w,i,k,string.format("%.1f %.1f %.1f",x,last,z),first.Name,tostring(base:PointToObjectSpace(first.Position)),tostring(first.Size))end assert(n_==0,"something stands in the way")end end
report("WALK109 way",w,"ends at",string.format("%.1f",last),"wanted",way[#way][3])assert(math.abs(last-way[#way][3])<1.2)end
if h.case then ch:PivotTo(CFrame.new(at(-30.8,3.4,-15.6)))live_(1)local function shut_()local p0,p1=at(-30.8,3.2,-15.6),at(-30.8,3.2,-22.6)return workspace:Spherecast(p0,1.05,p1-p0,rp)~=nil end assert(shut_()and h.case.dressed,"the shelf is not there")how("before the shelf")K.reveal(h)report("WALK109 case",h.case.till and h.case.till-os.clock(),h.case.k,h.case.prompt,G.walkin==K)till(function()return h.case.k==1 end)how("after")report("WALK109 shelf open",h.case.k,"till",h.case.till and h.case.till-os.clock(),"way free",not shut_())assert(h.case.k==1 and not shut_())ch:PivotTo(CFrame.new(at(-33,3.4,-23)))till(function()return player:GetAttribute("InApartment")==id end)assert(player:GetAttribute("InApartment")==id)
local c0=pr.cash local take=press("Забрать доход семьи",nil,14)assert(take,"no safe")pr.life.trust=nil take()live_(.4)report("WALK109 safe",pr.cash-c0)assert(pr.cash>c0+40000)c0=pr.cash take()live_(.3)assert(pr.cash==c0,"twice in one day")pr.life.trust=nil ch:PivotTo(CFrame.new(at(0,3.4,-8)))for i=1,200 do live_(.1)if h.case.k==0 then break end end assert(h.case.k==0,"the shelf stays open")end
if not f.garage then player:SetAttribute("InApartment",false)pr.owned[id]=nil pr.life.home=nil player:SetAttribute("Home","studio")continue end
pr.owned.spectra=true pr.owned.gelande=true player:SetAttribute("Owned",'["kanzo","gelande","spectra","'..id..'"]')local bays=Walk.bays(f)local b=bays[math.min(3,#bays)]ch:PivotTo(f.gy and CFrame.new(at(0,f.gy+3.4,4))or(id=="dunehouse"or id=="montauk")and CFrame.new(at((f.garage[1]+f.garage[3])/2+7,3.4,(f.garage[2]+f.garage[4])/2))or CFrame.new(b.p+V(6,3.4,8)))till(function()return player:GetAttribute("InApartment")==id end)assert(player:GetAttribute("InApartment")==id,"not at home in the garage")
local n,seat=0,nil for i=1,200 do n=0 for k,s in pairs(G.estate.shown)do if k:find("villa_"..id,1,true)or k:find("plate_"..id,1,true)then n+=1 end end if n>=math.min(3,#bays)then break end live_(.2)end report("WALK109 cars in the garage",n,"of",#bays,"shutters",h.shut)assert(n>=math.min(3,#bays))
G.estateNet:FireServer("drive","spectra")till(function()return player:GetAttribute("OnFoot")==false and math.abs(v.y-base.Y-(f.gy or 0))<2 end)live_(.4)report("WALK109 in the car",v.spec and v.spec.id,"height",v.y-base.Y-(f.gy or 0),"foot",player:GetAttribute("OnFoot"),"shutters",h.shut,"server",tostring(H.carAt[me]))assert(player:GetAttribute("OnFoot")==false and math.abs(v.y-base.Y-(f.gy or 0))<2)
do local yaw0,x0,y0,z0=v.yaw,v.x,v.y,v.z for _,m_ in ipairs({1,2})do cameraMode=m_ local worst,wall=-99,0 for i=0,11 do v.x,v.y,v.z,v.speed=x0,y0,z0,0 v.yaw=yaw0+i*math.pi/6 frames(3,1/20)local cp=camera.CFrame.Position local q=base:PointToObjectSpace(cp)worst=math.max(worst,q.Y-(f.gy or 0))local from=V(v.x,v.y+3.8,v.z)local rp_=RaycastParams.new()rp_.FilterType=Enum.RaycastFilterType.Include rp_.FilterDescendantsInstances={workspace["NYDPortal_"..f.id],h.fo}rp_.RespectCanCollide=true if workspace:Raycast(from,cp-from,rp_)then wall+=1 end end report("WALK109 the camera in the garage, view",m_,"highest",string.format("%.1f",worst),"behind a wall",wall)assert(worst<12 and wall==0,"the camera leaves the garage")end cameraMode=1 v.x,v.y,v.z,v.speed,v.kx,v.kz=x0,y0,z0,0,nil,nil v.twist=0 v.yaw=yaw0 frames(3)end
for i=1,60 do live_(.05)if h.shut==1 then break end end assert(h.shut==1,"the shutters stay down")local s0=v.serial down={}down[Enum.KeyCode.W]=true local hi=0 for i=1,240 do frames(1,1/30)if i%20==0 then task.wait()end v.speed=math.min(v.speed,26)hi=math.max(hi,math.abs(v.y-base.Y-(f.gy or 0)))if(base:PointToObjectSpace(V(v.x,v.y,v.z))).Z>(f.gy and 88 or 44)then break end end down={}local q=base:PointToObjectSpace(V(v.x,v.y,v.z))report("WALK109 out",string.format("%.0f %.0f",q.X,q.Z),"blows",v.serial-s0,"height",string.format("%.1f",hi))assert(q.Z>(f.gy and 84 or 40)and v.serial==s0 and hi<4.5,"the way out is blocked")
v.speed=0 for i=1,90 do live_(.05)if h.shut==0 then break end end
if f.gy then 
local P=module("Hills").ASHFORD.drive place({x=X+P[1].x,y=P[1].y,z=P[1].z,yaw=math.atan2(P[2].x-P[1].x,-(P[2].z-P[1].z))})v.speed=0 local s1=v.serial local way={}for i=2,#P do way[#way+1]=V(X+P[i].x,P[i].y,P[i].z)end for _,q in ipairs({{-46,28},{-26,22},{0,19},{22,24},{26,40},{17,50},{0,50.6},{-16,50},{-30,36}})do way[#way+1]=at(q[1],-1.2,q[2])end local k,off=1,0
for i=1,1400 do local w=way[k]if not w then break end local dx,dz=w.X-v.x,w.Z-v.z if dx*dx+dz*dz<49 then k+=1 else v.yaw=math.atan2(dx,-dz)v.travel=v.yaw v.speed=math.min(30,v.speed+1)local s2=v.serial frames(1,1/60)if v.serial~=s2 then local c=base:PointToObjectSpace(V(v.x,v.y,v.z))report("WALK109 blow at",string.format("%.1f %.1f %.1f",c.X,c.Y,c.Z),"point",k,"by",v.hit and v.hit.object)end if i%30==0 then task.wait()end if k>#P then off=math.max(off,math.abs(v.y-base.Y+1.2))end end end report("WALK109 forecourt: points",k-1,#way,"blows",v.serial-s1,"height wrong by",string.format("%.1f",off))assert(k>#way and v.serial==s1 and off<1.5)end
local o=b.cf player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)v.x,v.y,v.z,v.yaw,v.speed=b.p.X,b.p.Y,b.p.Z,b.yaw+math.pi,0 H.carAt[me]=b.p live_(1)local text,fn=G.estate.offer(v.x,v.z,v.y)report("WALK109 offer",text)assert(text and text:find("ГАРАЖ",1,true)and fn)fn()till(function()return player:GetAttribute("OnFoot")and player:GetAttribute("NoCar")and player:GetAttribute("InApartment")==id end)live_(.3)q=base:PointToObjectSpace(root.Position)report("WALK109 left the car: foot",player:GetAttribute("OnFoot"),"car",player:GetAttribute("NoCar"),"home",player:GetAttribute("InApartment"),"stands",string.format("%.1f %.1f %.1f",q.X,q.Y,q.Z),"on its place",h.at and Motors[h.at[math.min(3,#bays)]or 1].id)assert(player:GetAttribute("OnFoot")and player:GetAttribute("NoCar")and player:GetAttribute("InApartment")==id)
ch:PivotTo(CFrame.new(X-187,236,-3266))till(function()return K.top:FindFirstChild("Dim_"..id)~=nil and not rm:IsDescendantOf(workspace)end,45)report("WALK109 far: rooms",rm.Parent~=nil and rm:IsDescendantOf(workspace),"house",om:IsDescendantOf(workspace),"dark",K.top:FindFirstChild("Dim_"..id)~=nil)if(base.Position-V(X-187,236,-3266)).Magnitude>420 then assert(not rm:IsDescendantOf(workspace)and K.top:FindFirstChild("Dim_"..id))end
player:SetAttribute("InApartment",false)pr.owned[id]=nil pr.life.home=nil player:SetAttribute("Home","studio")
end
pr.cash=cash0 flow.enabled=true if not only then report("WALK109 PASS")end
end
guard("walk109",function()WALK109()end)
local qaEngineRoles={SE11_ffffff_bay=true,SE12_ffffff_rails=true,SE13_ffffff_bankl=true,SE14_ffffff_bankr=true,SE15_ffffff_ducts=true,SE16_ffffff_housing=true,SE17_ffffff_ribs=true,SE18_ffffff_fittings=true}
local qaEngineID=107009182757896 
local function qa65matrix(q)
_G.NYDVIEW=Vector2.new(844,390)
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
-- 1798771405
