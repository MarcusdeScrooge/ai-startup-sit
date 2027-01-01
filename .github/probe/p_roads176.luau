local PART={roads176=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Stock","Pools","Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("_{jk`w`-J:Fv;04R@A'6b[!T:&Kpgtn T&BkK-D7qepJ!]8j#I&&>#50K<|l)S+&%Hdx]v0{8x/zK.;C,:'uU92q$Nl`r`5.y0IfFf@l6JP DGz)	~7;/[NMoX7PD<Q_DW6jrJ|}_92r4TJJgFR4LM&<TI9^1Z_ZV8`._?(8N;E(/SLwm)dr/g}j*YYL:dHQI@X_{+;j	;B`]ufVPsJis4	]4>_Ofy^Pn($+-%xH-}xeXrJq+khtMy+QmF/Q?k}qG3o0B& W(dSMEiMz4-jU*z7X1 86pJ,l9bb	{d+MIZ@{Sw0u;hcD112 	D6paQiw.s7#E==TZ	-vL2iR^BS89m*6}c0toh[%}Tl H<T	ac7,MsY!s*HaB;0976tJm'W<Lr;U5XyJ9Vlby WfM8NKaOX6V$GnmNuL	#c~B/1JGtZ6B|X?U@zc%Y`<!%89d H@_:&!WOM9L.M7j!|ZZC0g29vIF=+s7{aY7~K`|6ng?DzM	Ih`<wI{	L@ku60zS!W*Zn2p{,:	8>?%f;%sJ%fu-V)LV2?SkOM||9!1c(GK5|vGj=.R=*:ah[XsJ[o`.I='4%!YmL.EK%$YX&5xx-0Cj.[|h?y$3Ou.F'58}.CoM.`Lkf$[=YsCby`*XzAi@l_YQH~^,.KVS_Wdkvf1|	J`tcKy/rF)Pw8bcy,Z4g^4iRC	92w`fOdpC*t^98p31/!uws)Z^}7n)s,(='js=p:]EvAGR9=Kd(dAt=q6`QzA(FS%ONP14.o=fr6@*eoG4xA	^[Dtz?c4V(Zr1(U6R$e!q$wj6mXfD8oP`e_	^;@2?tU>%&(~5u+pL1^zT($Ka5q~sU#Mx]l>ld=}Pgmkr%>?-$K	6e:d-BLzB	P7~a ]|wU}hrs<bd=|tPo>4'}E@P.cRYPOdF78LeM;f}9oYC(ZpZ	?awwrGr/Hk/,;-9oZYr#W%cU.gs:SI+gu.`I[IM$ONK>[@a]IUjkNV|_x3!RpZRNP2mjcJ.@J_U2E a%'BJ~h4VW{4u.NE@Q5T~;)%L37w5AZUY+MSd=|64W27^ zm8 AMd2+C8dOOw8cU.gAbd,~Qo9SY:gA& 9Tx GI7yj+* R-i(eDB!rVH^3RyC;=H{~[	fzz	jS]F-SqZja:Y`td888Nn-|wm_.gja^~3qX2/?<m3p PLmAs>~<i];uwtP&1[{,W}#]_~i*d,/%jjba-;JdqoU6^)ErbUK@;x	hu5Y<[_oXCh/WKo`nRZyj'<s@je}u@lJI5?N	,2q|^2OE[r:z,&OFA,[CtEq&:zY~O,>iE?r7	e#^;3F$U2P>.N<XHM; X,Kvb4kE^T) S]TR1HIZy3Kco/ >gA[I2#!}u;VC1=` 5!<]AxdJHiATUQi_9c_6kgkMJP_`JBeBE{`1W{(!}NrWK[i8@-S,R3`Q& >Ebj6D=9deCHcYS_9Yi!$ PDa+JwW-zeWu6@JT09xP#r>-42LU+<	3{./XcTKv%.rb,NBdz78L:XH(	Q0yT'P&yxKOOyl0	O&ou'0Z!Z+JPE>8mT.{!P4/w%yH#LNQ=6?2&H6~t(Xa((^OJ&VZgeMpYi=Ow%TKYC,+0QeX/v#la+m0CWYn5rf2rN7m`mE<DPj$YIQld%#|<B%7PX`R}&MBg8P*Spj4|/W$lOSt8elPgz1#^^5jU^kJt#96AE$*4BG~mDr3C1&[#'UNKtw@&K5;E$lvWX>'?)}Tc0$mtfzeSE :xYO$$	iwPb9Z0ZaqCv{.QrQ.y$fh-N8 O<;Z!r6wXKq lo}hQB?=@QO5C2)}l+[3Qti:MStHY.kuCcl dhmFaOJu(Xi7Uu$;D+RS fB_HC1P%{1fY[7{J%Z1Iw^K`']2?cD+B{5KC<xxr?LN-.L	|MZvh!{|(>}c.h+MvEsX&G~[!!6r3I|a!U-	owcKxIkcY}8g)&BOHIGpR{8RxGYDm#WT'OX5{|^e*b/	L6xb7&B_7bo}&C_H8s.8A?4812ntsf%s&=C$MM2AY)3)0o4&-1::v}}&GL@E5u9g.?R4Y8%zk8Cv0o>>Qdz:Et=$GNM8Vmh[B(?0BGAqL<HHcn	x/ESVB#@qd%$WAN}9>-g72!4n97|K0>_9$6f,!msj/N!qi{=J /H9 725qI1 (aM l;1`a:6$MSJ	yJT)-- bV0!D,$4ubro] 1 M!uP#kEV~IsDR^ZVN)*VZiq# _i5&U r,xi>TQ2S(w8'UydiYT+3Cb-&*~4NJ1.*w-U $^*HpgCx?yW~<8Z::&v/I.V9i:3bTVDXJ<!}qAb7k6-Q:He8hL~13{:XB v?{v@sV{-Z-c[C$];^2L@jGb9aBG3o`=[0!ua,r+i	XjRKL}J{<TP2rQ$nI4n	3E7['WN&7(=1D'^*$z5#|r~I?W[B@|LIw(Z]-,a*nkr#$1{Zxe::rM]+B2AC-F9NQ dfX 8:d9>qEC,+AA,:5;J19;O F2^PC2+V=[z(n]ob-C'^F[S?EMSo1,G!R6N q(H]A'D.Wp( s#beM+W8F_x`}d	*g	HHM(;|Ma	^Z:`;vktAqN%	' m8r]%R{EN16D'.L'LS1/~AaPf8m4)Z8i1d%gg0Lz'Ewf	B|#_TyEZb~MxA#6`m,8]=k|C`)U^k@AGq6LD~Z#?vZ;BhI(W+iGAYV6(x`]8chuOkf +M `Kymj'm0;Wj%/q&ZT<ke$.&^>dGR	vnutO`}(*caj:-&zzsAx<+q5(^6Fg'Y_uy#3ZRj;_;&?Z'8E$BFHr]9!P%fy{6u{u:(,dW|*(NB/%%_V2_^}+915:2dI%w:N,%0ao~)'|?l1QKX8ezBF{cFF*<'OW)_>	$_N@&$+1Z0Cgi/Gv]H@Of:[wns>vp5X4+kyYk2(^[3T'8N+a.`/dUnvZ?#gn2D#@Q~ *KYk[YHl7	%0zwCvs)(H`KE_3o#oV	!}@udY7M0,7^6A+$9a8b>j]->??LxWe4W6~X1K*1rt$bchTK]YDbzKt?12-%4(5a#k3;t:p8H+Z7tnG,anDgX>qX@Ym'R]9Z1r&,Zf	x1n(2R-R^:ywTocRz|z B/FWyYc&f|H,U[*c`6I)PTE'MtUKn3xusS$9)N}HhNrJc_6~3$:f7 D!'/t{~( Sx>$=m,%(a=Q3sy,e!4*k.8EZHRiT)&Q^RJ8dumb40=Q9AaBA_!~ei%i@rG	DQVy0:U^;KK#t8x^a1ymQ	a(V)|tBDQ?Z8D2J*L,Oy}yB(u/bHJ5Jp(Hn|XeJQ& 0>cerQ4^6[0+PQ7x#Kq!X8G6*l	M 42m:2'@]ZQ(-%'0<)>RS;3xNKIiy->AZIWB=&;Ou =g%<?GwTf5K*<	|O_U(kIh*|l-hO}]#R~qY3f5_AwN*`X<bjYk+O3IKU^G,;WR#hG$3L{IIqZcQI?$V38W+5HWz/@))'sF)A2*q84H#F{ZXPZRED}O;neEgn1.W<%SA0UCP%QpjlGdL>#BUMf+,_'FJpUCYW(ggQjTxg4F!]Gj=BA=;8@bc5CqaC)5[5NA6y|UFHJgO-U;b	|U;6kwwiIDF?V2VAzrGhtv4>)R@ jZHfCa9Fj[0CrlIW!8u}<PO%+f;yFl<Xp3{%Y/ow.t.<8 [qLHoOrMwLqQ'@1>PKIZJtWmpalC8 5HDXYT<Q-hH]^hOsE_*}sX#p+T	06L*fq<Zx,h?I+=g(^lD }J<LT>`&G)_MJZ(i0T=Nse]8H 2hKVP	hp=ib0n)R9:ZqH -INe!OPmgJYANG-nZ84krt[a_=PSn3uE$YGg2R.iw2f7}n*QQ;F5G,j<ll9IOAMDMBUPVeP-?e51u1xXmW3kL[z?+%/T6Q_15O~	OI=5*]dzo&Xs7IN11[2[m>~:c(W?jGS;M'R.EM'(#ln:f51C	17aPY.w=5^ /HT48>K%z8},kQ n1 ?$fp&!J9-j&V$7uS]<eP6R'c?6z?PECtN)0sdlV-*(7?14->b*CCCD?VWHTlrS9|r-[%z	[Yz%,+z:ZmuMV%4kT*6(ztC: dzh2^ndn*9'.0(Cq<5:^p692BJ+tA@xdxy#9miH--0,c?p0*Y3ONw=*:L6O *`smYXsOJD-3{?d&(EK}Y_/5yqrXog<#1	s<VuhNAO/hy>W-9E*#^,Mvm'[I@$Q8MF@X13w>V(]i#2%s>'c<#khc,)VXa-~Mfr8%|iL~_ZF0JlWG+<8B_7x'+d+N${o(#CoGDxtVtd-@&^)(XAt+)<9S=CjPme|k{_VAa;zwz]`NN9Nr^KlWadhJ_v9ESR/z0v,Z-YmOG,iw1ErD=DYg<t:35y!E	8QHKS 7vDAX1[M&K4@DT*<O]l=$UGC|CCIF_f:y`QKO:;0!l+?F#]/yj-[RdpII?[@1lYYaknFMXHEbau]WK<C !vx59xpB[}qR@uQwU2QR&69q<X~aPZP83>wP6vG)Wv@Q_6}8}-F_b>O~a+!xSa`cvjqMJ:B>]J C*.	U=]]VL3k,Vp'7>xD@^[%M{`BB[CBArBEu9rFhxR0Jrm]BQ8Z=H`hq[3~9%`Lj	y9i3DIh&p547ShIvYZ [Oy(>[zJqFn^vCi6D(=^M1Ubo{c^k<^!k4%%snYK=rR^NA(*<C> Nd>KrJ'YW 1OXJuVIJ7'<4J rxM.e*UM4,m[}`_n/'{-fGI~`}^wA@N@6R&AQM|0/xl=o^LF.D+/fo_` @I!R0(PnO*1`dp6JA?r):wK&6o}vz+=S6Z$jKFBlFBc+'A{U|F&O2v3q`%ZoL><R{f~PlD:aa;vYw * &Z7J70F5RK2NO [^xcJi+MIro:?l&Q.E|x:v:Vqb'[zWWQW8?D#t	QO@%!0u#0E(`EML5G%>|eaA	}f^R,k2Qxk2k,qA	p{4v;7gVr'D=Xw`7*I52jrj6a-#*ou%q%j7^<CgU1a>g%V4B7GMB,3j'Rcc]M6k,STw4ZbPP%N@)vA7$(p6Q}O3pB;k&k=LF?BB*g5r-^Oaog(Fize,a2*K%E:N;,x2J:,qK&*BL4l#Gfv/V~7@Y~T;vsci	c1oZ#dXP>w_oksMAX3OEc_5}r=#ZABPs[b-&Sf$thk[H?>P#F8Mn]y$6Q* R 7@Dy{x	>{Agbs0wA-xhue$z_QeB80Ex4,/w_1nk^62<#$|UAbZ80^]r5uXXPGXR%|/:Zd6[{D<z92I1zh(9$uje=m6/BE+H{D	Vi}UIGGXjl}]P(zC>^f	+S~gitn0z0J&<v4>e<6Y2OxF91.%.2Y=H$QHga0I&&?EMFkrb,G|)>^UNM*6cxT(bibRn:,|)+8t//R8rO%Z1TLoQT?:!I]ifdrRlv	^U.8wS7oEjp0DR%>c&C-VMRa$s({|$&7amKoGVP~cYU^;$.!h2A0iw^}n~d[(6e/':|7a'J!Wd=X7VAqZAD7}m9`W,4[Za>*au!?g4HDf5%o:O9x{2<w3:uQ8<G$E<3Z_`MKBJK[nv#@7*3k<'$3;* Tx7!(VHNv/(dQ%V;B?g) LSVqT$oHhVC(;q,:g4BeueN:>0D%.[:$LizHQ!nQf#`p4a	%=|n+< A3TS~#_I'Ki92/#!YA(PkF>A<TCiNXE{0-u>d 7HN74Cj{^.F1REIxw:`.C@p<M1X]lq$>.2Pn UDiaw|'t]_Mx^]B7WUg4D9m;3[l%!XOBb=@1VmHp3L15:9Wkt1;T9 zK_4hd4v5eQ'~6w09XRrJo%UK2F7m,R	V#ad>%IIuD*WQ:x'-u:AOps*GS%zKhME*]CPSaSpBLW`Wa3GtxEV2hrqj.,5t 2f)%|SWtxna6?QG	_  sDXW5v/|@LNQU2ZA:J		vj>O@kC59^{eYgW'`Txi4R0;Qi'XM9FWF(V9[SOIeWrREqb`rcz>[HvMA|5rGLECHW^?b2dC1	O*:F?Kb5O%fD,A)@&8S[M!H;^}-;!aL<ENE)!!?5	v(@08k({Pa>;G6h&U,'gIE~JI$ozQV=.GXZ0M;P)m+_69xhg^X<E!X2g*3jr5k_Y! jb	x6q6e.H@a?(	O8oMVP0QTy Pwee:<izVU?J{D7ZNF5f(Gs4#ra<fVKB_YWGxN[UTb&0gy7*4tr/InH[m=FEdJ9~AXb_6x_*:A4TYt/4J=MHpO{u4mcpKClQuB!;92TtUgQti4.rVa_AVqpZy=hRB!lb42/Q6W]3!R/Fh.S|>+oV+>e4^'ZEy 6A#+Q ITrsIgVglV.bV2htl1 (2%>}Xd^,k4$aAlVA9R]@ 'kBSHL+Tt#-`oso/%MiF`O LM|.DAePKH1&;gO	H[D=& &jRU2|.+p<>	WzHHb{-K^Q_]iu70#_ux6:$>GpDZjp|w$]Bo&plL4;A21%O	sTAeT1Vum&KOsS*/LqHCDf84i]E:0`JJ:1%l*I *[q=m~W92!R/j;%k+$%51H#|eF3'` {vAG*=Ds4=>S:%4)C-HV.?44:<C)p]'N|1U6/N.DsxN@W	*-38	,dY'B5mJ[Qa&b<M&X~I+:+M9,e9{w++X u=a1tv_!HU%=NP	@8.,Vp8tGgYJw?u&KZjagHsZ]F=q6o-R:fr,Pc,>4BJC((8bsIhO].kTa  4t{nQcj$z=8f)&)&<Yo.~F,5.Bk(PoST=x#MIVq%h(<r`HMeB{!dEBZqkm9DQXe[/3Z$ZrYv?IkX1>(QZQ?}L~Kw P5Q9zK1X9BTYT($)I6{Eb_	NYzfWm/^9!Hr#E=[HCyl.m2=Jl&en{.)cuH-X;LE[@QB`s@=7.~bR{nm;8WB+'[d0N[P&JTngpZ3(JF$`DU;HK:8[xXa2TBbe+g*~@	)cf!Zok5j?92J$0$2XXJw!PFHGCE=|Q^Yi+sLObYHX?r|o~VV`*KHEjO)rQe;ngJ-Q.M9q}@rr_Ec:PS?*&HnDlXFe4-hC/+{&sGm61UXvQhg'AL)4fd6d=K#YSiMy)}z;(]13/P.Xnr3.D=Gw:LA?qjB&uFEhb{w5z(bbw|<^/<`|8N	}DbaH fa( IS75 ZvN^.s)|?+fP*EI:f&8(P<GGQH'q$3 vNzV{JQM=+r1U 875fFHXA._(-7J2iN6yOp}[?	@vk}7qN2#~;jUMZD8s0OVH9Vl|b~$?=qe>n((+2D{#p'2|b`V?)b8aXPL=!0U!W)'-D^#P~*F/->UlS4XOTam0(!ItFrhIv'1DKU8c}2Oz:v}T,dYD9WV'v77eGLVV)I(e <#Q&[qYW7NQzJQCz'D2'C(K]p	si)$l<*+KY/'w1(&?3.yTJ<RwTV4c`ZoEGJTYa[PZ}YmD.b?*#fzQ{(@FqF8E4s@YJ!-zC&$GE3D{lfsO_{!DW~+4-ZB_i/Uy(;t^!)g4LFb4aGHb=#= 0Som9K	LW^TxZE?Rb9 	,*QUJ&]I6%B^<	CMq>c%_4-&+`y)z	^j5rR`y7|&r|PZ}u@ic|2ppM*|i2I$ZVp:rQ/7&)M;uWo._Zc~K*	3>,]nB[RGw`Qrs,q 3+X'O8Y|LQ~l[<1] 1g)B7[v+-T^Xx@'	fN!A>47U,e'E}x7-S&3A#UsIK1g.lt7M!1ff=,G6B7.5Nm(?WXfdb?n<aN9YYlA7@KEQ*vGY/q?l[FwA5g*oYECIx6>LGOQ:!V}>.__D'i%$EnMDZ)lX>]	2F=K07,tLk>P!wJUXq]2M*sa.r}F|r`~=WAR>9U0~+dzLbW :8BB/Z2MXnX7U vU4N2O)W ZTX~r`5;g#^u5R%1:8%fa4SB_VlaZ>=UH(@PAy2L:./D;)+$!X(+`4uQpxxU]aG*9-<>1*n6@9+lWyp|Bh8M1pcDFZDe?86`J5nrZX=( U3mNyGZ)	+@:$(s#Ey!O(&|1T+%q>B8]J%AU++SgV ArhC5rmCZ#|_bb4[3W9L*l=Hflxm7U4G@62u?x|	Z1iM J7v^uB]L5&' _E}L?0UaWlt6cO_MHE8E`wdqXJ-f7_`(ZoxP#udh]mC~hn%_]JC0oTRn$>fk,7U1JbF`G(CFCZl:u&v:~K4h0]xNlv/#iCLNqU.=V	A8cW9=g=CWyIAM?{=DYk1Y*@73IN<J-2mR4bL.^&(CB#wr?9FeAOo7[TX'nN9U.lMzCf~HSF(DNxuz(=.o	9I=z[?Cp#5wr9m:e8	3q9Iv5H@:2V,Zc)dBr0io`P;}6~abdv@eaQ1TJv)=.!#&[~8e~U >	oA*lL*JM<M;>.Wh,Lr?O8c^a*R,6]MD<2kf&e&dfL4$	OXCr6P/a9 {FkR6X#I-^:.#gN-g0mNC$UL&3zn#M-M/6f2+XxzX8Zg:dp>iSD!iX?aMo^6qZ|_aKGOLS[0X+!Z@]'.(jMku0^;']qv.S1'H3[G8VqpuKS(23#`SHg<fboE9Vsg]{[cps'sgC`gY`EAL~$ZGxVtQ S=4U!#U<z<<pCUx/(aYD.%kX$3u^#Y5>O`Y{F>[hyTl|&GmS~2L`ubjS}GBN.Dac{p5Uk}oA.	%N/hVySCuh,T1_)?rDsEnAGAu]g;49d=Hbue@+?~9X?&hPA?.>pCi(J![6IsNzXWiApsfd.KsI[2s40] (_dQoRhBeD(Y`C5m,1'	x[MmSLZC]YFmrm!~>^y]D_sU48:A%c7Ak[k9y0(P| d	xgma!kp8?`GuQk4N?#HZ:[4y;wrEQ4,STw`S:yeYde/;k[ImE `<7l3|x##%tL;<q_=24>OI#JzNP@B]hQH$,K/9:qA@![k30j3r.VGoC&A%24lgx-hRuj=&'Ce3g^f&$6(M4zx,n5xfO,k>RN]AVHil t=|pn4Q`W0VRa,kP`ST3w-;hk62<LMqWMfMyJcHVSSrZ,onRk#9(}D$Bw%@/nyjTNQYx^uM:]pC;lkzNdu[NDl29CnRVDkr[*IzVM,V*<<W,O~zQn)Hl0/vmYAH:k#RNhr:c<<['LeZt!y^D`IYN	8cNJ7w9n4G|^:(5]c	8V>c{T3:6z*~_XM!RB#	SA?2)zo	&8;B9/L:Q9D/A?TvBIQg}?HnfTR>j%y@xOL59v-gx_?'uvJ$n#SouT_sP:>'k@C+r8:e^s 6~A Z&T(c%<1;2vn_IZ-b`z(D@T)v:7O^}<-mh#b`J,R}=-a9-Pu:&[6L5kl}&_YK.Dbn1m=qs<FOLPl>3*)*Y-Ja~v*d]Xu:R=s!b[]o4	*'U&*dE2c}9&^dfSdFW0?<dKVsd59W=R;*rr isg2'7O<'>&>a&m 2e#eb =X?aV~2Ph3vyq1EoYI_VK|IxHBd?0(%*?%I5N)Z7j3?:9Rl_c[Cao6F@G;h*$Ex	V4!hgc?9$9x@(bU*Z2_ 38u6+(]&+a$F@6C{1rg<aOR]9b{a}B3,AL4UE+$PVh%iJud<[BLvTbV4j?D5vqIaDo/eEz.P^#6B:A]jkYu 3Ltrw=)'.!hL3< %/b0m[n&oW#hY%H?Zz4~2d:#^bVnh=ra]N$bT%Y@|jNh4p]pVX d_<04R<E<c/jGf_?ifqULR zd20=ldH,IZUSfoNLmT<L?YhrTAcOy)83JW`4 94J/r#cSVY!LXyE)-8.&BW's?EFkOqY0^tW^V_i/T4{!*s:uvKJd[:v@XG#FcqQ_dDZX<l}#M2`<pGoKp7.e=HP/>82!2P2_pT)s{UB$^]F&	ARK;^I[A02??T^G;/nsCQAg`9ZI5#Er1Qlue#eq! JzRu-rBDoSHN%1UTlxbA!?+^w*=4z*p(ls.{.75N{Y3fqj2Oqw=+t#ROy`s}t?dA^_G(uUbkM(_Lt=sHp-?^*=.t5k]wMJ|>~HlVR*F/)(Kkf>I<NE%0>Jj'.6&zPEB=5@h{_h]L7$q5{L8I?7AeymV7P'K8?Y0R1E3%*&u!VF(lvR_)Jx_Jq&[ J3C`7>89xR2{a)V`3HxD(>1`-K+]pDlJ<?Y$|E!gd|M*'('4!_JNkg'D9g$E=o{Z{Y2yT	8FxkWb`JL6ESw2O1K}7Z{#/jZ,|)gKf9Sq'>]{M9klcW$dd(S5[!dY#(Hz0M6	@L$mMYEs,FtcErRB}]Hni%xmm=EmKA0w|U!s{W]fw5,*ey{_&{uZvfRizrI#rf7%O+T4YC$?ZT^r	m@UIOQU[-/@o^/cIKx?ID72T=Pqr4:Txfh1A< JPn/Q'~`R	'.1beMN+p,#OCLy9NNqTpriYxBKFae{w4JJi-tC+{ja1m0lO=0)1]lGfK|.5@g? ,Ph)^o97}Y^_JsKYw;hR(cJs,'6zG/Rm.|C?&Sl3%F2!?|r2Ma%GCf$0'CN6(+d4>/PM*FY#`raR+;/$SI	Q,!ixu<U(<.4o6j*rO^=lqv8cgozx1CiYmLv<nZ)*}cR<U<~	&}=x=+2t2vK?SoT-Wa:p+X&XSfTy[ ~,-2af~7F^wYk.N9GSwTjD{]~KvEo6U+0qQ`~;AHb)	hwQbSR)=ahvkToIp_8k8gL6#i>A9AAl'/C<dxnfC*&Iu7*%gs:N,OYrkY'|i=m =`uSbvwjP8(H]ZS`S`JfE{:i$4V_?Qwq>F8X,V}L$f{xS0>&d2ez0F2JzeWJ5W{mx,1r5y15wSn}K$PR%!gnvaX	XG`<QV,9d;;%&KK#*Bd(;n*,=caJ_IF;5Q80..rD+y`<4y6.5B'd O7t(6^?1$h[X/Gjx'/cKcZ&7vRBy]%*84>SbNpC9D{lN|,?[LXLe&]@MUWIDsz@j*NVb4l/!-kbp}r0N?E^`3 a ^(j}L$a!7+,NQW`[=K8Y*iNUwA{#PJ~B+PGCo>*IPe kKk%g		kfoCD(j<x2[e	^];=%JI~yEY99Aic;_*;)>:pMKA?J.$7dn=7H:$Ms|K1p#J{E%HZ&U[?cdR3aJZMe%l@L*f~IpS&*^XtEeJ4UEX?S)g*kF?5y~8$(0tl=!152Z?8P!aW:.D{|>0jAy_ru`i`k&6	49x}9Jyp2*z/4-K'HJ?.4R--+>=.WJY3^)[`&vs=JU[l,%}Jx^S,'0N{A'l42jk@tPa5 xPw7+@`E+[OD?EExB*OT7XCg0bwHzKcU#lbLK T?	:0g0+T_EIb)s+K7K^Y-' @kv2R9<!-0jFRs'Ads|,fB^;I7Z?ccZz|Q(*HT`[S#D64[jr{	yFj%,d(1Al2h*k/3Zc*q|$V+,77~>G:TebE8SZlJvzb7@V	SI[K^;@-bR$h&BOXOlUY Yd8Ai@*LK5T>YEDQhDX}Gn1]Z$_i&6HF,a3@=hCS,;LY1Tg_I'f|H]p- 	V0cKa&A1SQloKT{y/IQP';1bK#}?	qa50m#N& z+(+K,*F@<FU +auW[w7#!l9~y.%2Il%pE]Z^,hUgZ*Ux@mu(R2d'w73)|	$RjJM@8qb=4_FWf.Lra)tESUp7+*Y`-94T7<&={vI^r=Jt	a_(e[d*&(egF>r8/e*189$X$gA0~>~w,'VMvh'G*NJB8/lFN$d>1R'un64@#UmBl&hzI,X)1@V>'=X2_B$__APX).FG@JP-xqI_GJB'	('<H2iiwtP%Z)Zw$>uurPGe]Hg	^GS|Ly0>).K+.W;p	@_F P[jF5YHE%?X,@'_Z?@Vl6b:)xj##o5`k|bE4OVi@gaJ KsdE&x[='0p?(4X7U?VyQ}fi)]9hO!Ej!b;|1L;0{<*]&xw)C:`Fc$B4U]C`3N<>Vz%9rohI|S	L%&PTN7<0!jNg|TjM1!'X?]1BAmGg=@8H)yb1/!.8iZTi+$d!&Gp;)E.y0#W^%|m`~ISmp%'mM)o,	-fWM~J&%1zJ@@hvBe17d5~wRS{/,`y6Hz4 kxS7$v$3.CF(% Ik%B$=?N5[:	2FmY8^rc.>>YXwzLWZE|)cmt[t`Ar>K)HB!l4%~p,/ |C=BCD0X.7U*vv];Sok:`4-xn8[(XQe=m0;.9}.A1#Ls<.tKaPQW0W:!S9r1Qa_B,	SOn<<]QN?9eMG{)|FQ0TGP[uuOSAWJ3~M5_vgBt(;v(U[=pa%YcXAr%>.]=CY]r2@eiU+KID?ZQX~9x.Q;M0D{U&P^JH60V	^N+w> es&_]0Y'O&ucG(,)+~l'$mfcpo[%/KB@<o=8eQ?a!9FV	 >[Mru8])c+1hBK9nc0b4J;BGq'x2L'[ !H=0/=[qD!]U2RaB~3NLJ0DfM,'=Mv25|N&Cw^*[15bdT>MZbMw CR_z+,	`jB=PM;.N	!;JfPw*1sM7[l+56drP#	5%z$AX28Bi?Lm~%t#JaOO~.,wPCZ0/RPyTx<}Z(-G&7.,R)FRabw&-mAJx#Q	<?7Gh|)vp|sh/@`S4s,8iTb2Qy}[Ux:D)Eg5i#+Jy6w}l>*C$+_lsT,]!@nSv4/4TS18QM!:}t2Eqihs71m7:2J'w:7^T:p(_NlIJdI]jD544NvP;.# P|WL`YDMs1V1	_B%}K0v'6h$tSj!%D2F}R^&|hWKd!:['T *CF<qEn}Yi]s~+h2)W<@zJU	3F2uR5C$DXTaW`c2u*1RSVS+tSHwW1pGt!18}yYq4>cKnNb8J+#f[-.R,_mBy_k|`:^aY4+rGz1#l%JNL@r05,StFJpw:D)?b{/gd$9/.6L9-M.@%d<;OW1mq+tM;aBE.UWBL lkU<QPb7( XP9RpL}Y'Vg}yhRI6Zi|C,|pH+kdy4`9Tv)GZb'WIB~x$>>PcfTQ,[)-,mH<M9Up#:rYQ?>_u>CaQ7G	FkOTn'O10t/*72]*VvF52-y1'qYN3-L8^gmh;.=qbziVwn[`mH=m.FZh7ufl ,~/}TK9nn17A= ^|U'1Dg<JL::/bB -`p!hV|c:u.q'`W!VjG0%(R8px>4 X<9#%%gcio-<zaUXTHYyhERR5 Bk?/>$OLh1OT(5`k~CKmHay:06z*!@h4PAE	vgP)e^0g=z.j|7 #T3FI?y*31XctX*K%Fn:=T):#	JyHC~V|1NI0pZICobYQWi#HFlq4ULTKJr2%5Q:DtJ81+4vJVjYg ^5a.@CKZ18?>}wEv^	X 9r=knIT(yLa=Z9%8BwXg*SCv-VF@MN/#1:XPBHj*bXuT	x=.@KrX[UK-)|bxY#2R;9:3`MmT&{{JWA*`.i^dhD	UbN@tFbS!_HJ+=;KD>b7sD8$_qjM7f3'91(L@YKW&MN(&`oR'y8/4;B&J]pqBVg:lzLFRf>JkV2'#Z6$tZfOv`^zz:s%F<AE9iR+1[FnJ8eVt(Z+}b9V-]eg.KoDpMY.`		}d}Z<V5B26g|3wp/=#Ri-T .%y3oa{m14N2GpOMS,b7_F@~aNUP0%;Vuk3^>=')o{cn+/-)TI$1'#9wCwr-8'OO;(OY8w7I:#Bc)X%aeLj3T^nj/6sXOl0*X#F!F5	M&__,=u>Cz0PD8rr*s+NZ{qzx_,#SNdJA^K;NCsxEN=FC#9o74XdhX>}a[/5)(5M'&JQvMc0ycD#Ns4[S4:Z9=r,h+zhd4.,wD},W$!Xu,1#8;}?T.ib4Q_	l^KeoHWx!?=d?	|3zp.5^FkY0r,~R'dQ:K/,,pO7&lZzMG,ac!idunX&o'7B88YdLK![./?B}P@x7v0%ICiW,W69];Q(SQm=OXB}[eDIl5`I,-GEEB}UV&&LUl>qVZ|7&|w=ag_'$43_f,Hazi9pm:bs6*HGPM#u.0A5zQRdB0sLq(lgx.?]6(uo= 0LP Do#+YTqBSs!j>=<!*tbM4x:/lOxqUn>NlZIT5Z}F*}<k%*$,4fdd=Q#.;k0$ Ks^X$t:)'p!Y?,&ht ,>P*z-UWl SbB(Mu=8O*m$yJD$5A =^zS	9#xgbJURN37+%,sj|< #Tes@F	L+];FzML4B_+dT,}O@EQOD'81@UdqTd`g(BD_6=	%`_9?Myz[NluAPSXg	)w!HRE4@B6|s<.z%<No$m?J9G~wyfjqqIk{72&D*x F,|RcWwwGQ_und0=@]2U?)_LFQQsvd|=#+tsl~]qEs)(T;L4&sUqBk,'HsW@M{)>:8#H$65E2Y5'9[_wrn'?zC  hN%Pz:pItJ:9#>YRb8Hf2kz1`7ov2	NT5w[H<{halEOM1$>cft(5|bHU&ES|%K.JDwi5J?b$	HHuJg*d1PZZA2g+G[J~k4>JA*)T/aUwK[A3D_;>8f]z3y<6h{7m]OGaIw7>`t[kdBWjN;BY?T58>3B~I.v/4&`SVWp	uWpG(qRv0q6sIQmwJ'(FT-B17RzR7>6ZbgJ'<tr5b)q	 K|2ONax@sb80iB(K-HU%zV*1,bCq|dv7:Qd$O}izom@<BX/6,thBEjjRRv0,SZtX=FfHyWI.@JaF,m}!uZrT/9	jp2EH8d*>SHnkuT4Agp#=&L24GY|s$[PgBrlm:MSHY:@{1I.<^2Cn4p<@'yGBh$ONIaI(CW% k9-'733#ncIM183FRYS?a9:6Y0g=:f_,`^k	TjopEWo.P63*k%AYF:5nU!7B?z#oX7H@g_mN}*uC,0I5p^?d.Gg[04Q|+Nw%cgK|?1@03cQMY_%G=A<>=bgzw1NBwGMk'W8yzQcwxwMo&7{FLNQ^ifAHL!OGL#-zDvZabmDHS?6ePw3rR0r-`N1a2gVE70nz+*}{r	[P%nH^'xS*.,bd J82>8?.E/Qy:4G,dc@^si|0bu;sLytAD4P<Gnd@CZ0dP%Au='mo3K+h|_)NtvCQIr)!BB,.+{cR`pf;v: 5/f6`pLf=9dz6L_E1~XT:_X^YnG.vd^ZPtes+#L)hMZmpoVCHUqoz9!cpK)(z'~:MQU~JL1E8	GH^vT:Pa]M_%%Wr#ka,n=@90e4z'C;s`qMGyp7/K+OuHClH;T:(7'Du9M nKWY(=Nz*U~oO6_Hf_{th@edN&5(|7bXxz:F=Gv-(L/VzKc3OpX>)1<UIlCla^mXhURQgSJ%[a5-;cv {3W17(	=iRs7hax`?E]G@9t/y=#j7^%m]Fkc>Lbu9D_(~{3VC|<&0	ZhAPU8~38B|x-jbqAhY@( j7V$6;BZ	w1s0Du=%9=E~.X(@?XNL.M}%7m:7Z/2N%|NEQWl9Xe&gI+wc?c;-xTW63_~'&SEF|3c9=_!U?E+`Zi.&Z8dEs+F;Nh&Ep}c'i*M z{sJ$l2,>CT.W*|fG0l:MMm,<_,JUt$o--ji/'`Q/+L tctiE+2[wh{_O],bwlA*uCZlV{.q*(F-V|'X'dSnw[jv4kvT[m	oK7sS~~D6R70Ja219eIhU6.TM?_.LF!	RD&B*_:%XQy.ZxEL:RZU[y`>'*C]+m52u8zYX},GM-^V;0' svS'hKrx!#4.E	kDR*yKej68NC&1=N_q) #;Vc	IDS<?c3o'e{sa!)<s.@Zc%VgdoJb%-DxA&=qR%uNk&,%+T+~0_VM	MEY*GB)z^|.5Ki1N-/	CLE#@`VefB&a6Y-T~v<G[#`~2:j:_#WFQl*>~<i(=UF3jj(=& Mz-*An^:9F+KVU8O8v/l0idFG91j	W!XSHeFw6K8+ac:(*TqSLo,D;e-lv+z0$z4a|W&/T{ZVOWBK,[H/zt@Fp[{thm.#C,Zs_bc)]	*	#`YXZ	'S79zdB6>.X(de+hWXRE1&)(DB5#:z(g2;	z=c>	TSCtdZ =y'ZRDATL/K/ZCsBw]Gp)xh>!M55/:gZztBSP3vm+,<&--*@?WiA<WU9}ih	RGuq3 TZMBRqJg2c_jwBJ4=W)ufK'!`fNB]'.zMcm!uxv)JFU<xQm/Uzo06M ]qU8@vM.5z~&oo)VDDzy9/3.	WF;t#fI!7b2R(:mk/BG``T3UP?JQf[zUas*u<UM50q63r|%'rc&dxs  RS{LvDChh`lFh!cX2Y;5m.;;$>Qgk2;~^b`6/a'5{36xj{XYd|i=Vm`;ce+5. !Ggpez-qdO]eAh$%WR<w]&9{${yFTDRZWhtBbNGuy9'^`52 NTb@&c^@)NwpKA]S$9H+wUr1|4U]!aJY:61Zg=6hOmYv&Xby '~z`q.H_Mm^A73W-*/;]=:7x$@xM9`/[iA=KjQ0'HMedeJsAb%7N#(CNE:Ij$oZpjMqti}+h<sFNKO01F]fI0|qFFP6wZ%QL7k=-.R-)5U[?LbZLvr0sPx3>:I%fCJ?k4f'RIE{!	)%0je;)!-]7H'@Y,t[;vLVy18@DxXy|	<v (>%(/f={-d}sY!!Y_eOO`WZW5!;t6AGK)Bq5JbFfn+6DQ>8p;mRl(%*p r/sZC,`](R]Hz18LRpS=,95}73]8[x+zbS<ex2{&<9x~Vi5TY0r(!f!|:j7@JVKd2;?T@+_(2C9C4B(j	0+Tzz[Z&PF	.S.@?ID9o7JCLy?I+>h%FFOXg*c_*:]A1Rg1O=W]@Cf;^h[cU:^gR	2%{?SW'rF*9I$'@hhNlsR_$Xt~V+^B9HV'hC@fuX>@Y:$/YOAk(zafAlAl0>I+Vk2Fo/g=+lRpg[$xC($wq{L.jy(a/Y,6c,?2b_Y6fqv3AtO,LJs{o`'WmT^83}oID[V&w8MlG|p.{HFMZEMiAVLG@I0S`O!jeFdf_]rO1/ mcia.!w`,'$.9+[gHW1nVJ5BD)P<,s=H$ke8M1S8ibz|q-aq@{^@bqd|.~*w2SZ/!$+*2ifwJ@x'*Hz	_xTxhXhA,=DGdsB|G-M$nP_|W)kprN|v e@<ob=I^N,7q^|EZ|)YY#|x-Hs!PLQwpd t5D/1]vd~GL=.e:BsvLMy(,gVeK*6=uw6saH83kNT.sWz W |OL`rSzOBr+5@H^=Us=,!lt22IL&H#1LJew_Y&Br+FWwZgy[`m8c`Nhka.QTv|g*@Dm*4;}2VLcQz#d{'=Ils*OPpRDt~OSxtE/aX}#Lct%,@H(NrJN%?y^#? DgW|;l?b/:;C :	>a.$V mbbb#+yLUf]RUK$~OA|5M&66n7g&y4tVe342?CV-AU'y?-$x22Br O<LrI!v56Gk$^q<YMLWn=pV0!OV?FG)%ouc,6}DD$+$X:LJ1lrDca=(6$#gY^:=?y!_hG&]]+:X/PN`]=]w<	~T|h)ET,ZJF-!:So* LAc9FztkcQ+,MQHzOFHI=!1W*F*7	,!Q[30,(zi~{0HqW:zba)oS A@}jw8.Ld;7=PO_i;8R(,{pf6x%Divw&5yw;`M!7>	:Y|B6H/uO0}$Z,pB=;F;e:Zbe;y6dW?5n_B2kWjFJ5$Di<z @Qq9rpuf@E&4H>BMTI}XFaP^^1lo	^	HKL83/ }aX>,O}31U4DNED&wyebqG/J4!O{WTH/0>ad1275*y&ER~*Ym(J/6Q&o@P%C+K] A*f5KxNu6%gKq?I~_U9Z_GI;I@.'HL3+Y1R=dwVlMVYNXb	Pz3!,Xe'rD:[Pu%PGm#HAn${Po){&_3&K8*F%=y	HI=7ND_Gj6|(%f66%0X890!Xfz:(&JX*N#CnfPUG/<Z`apTfc1J8eBo6:5OIm[CuH+Kk)$&/dvs#{.:U|rDu+j0zb>;eCmpNPv0	|H4z=?OMy$H3;MELl6'1c.f)C!.Z?j5.$QfmNml;#N[9Y(2MA}'1M%L/tSC|#fe/,>D`cT(ZQ+%I{-s=OH#0.4C/d/o+Kb;lQ$N9*PR5I#1;@R'Sr0Q|5Du{7,jT7BeATbPY2.5Ef8[T%OPTHD{$	3%B,h}lD.J0'>F)K@ B3<{U*4y5fcUfULZq(xQoHfz3(i|(-c<j2#m9|L2G)YiY{;:Zh,pNY(9Nx	gw8>R+QE#dD;Hs3TG43iJ,M1YL_u;)80Cxc>MUBJt=|90'0O~?,hISV` 6Za[Ia?0%kVlO5.Xz<&f!dF:{hz+>w_]c`~$_laToqYZV/)dbzrUAE|0O15?4Yyc(!([<N7qh=).[W'}b!A.HY4d<o^bC8e~6mPGo^ oz[Qg@>r6NDJSgX.]2wH_(U]]@$U5/-{~HYD{60-^j61u2R?~Mc)$Q?FeTa['+[1G<2r_{H<*a&B=JMqhU{'C%SGPCN 36A$Lp1^Us=2x_[R3e^[=~1_iE2#-^zE-4b).ok)6;!^G.L^;	4R]UE@	PS`eNcr>Aoe:Jq3UD~&L9J&f.`B#ya `F*#~*3JI-9ak)mN,+RIlUk;)[Z2rZ7eykqdFb(4>UvP=|KRc=,|d#Klg>t/RuI< 2]7^M]H4<myUY`]tQ~ZwV;78lNRs'V)_'XK^x-Jp-uc_{F	s&#)o0aoE?RxGulm.2C5~P7j0?IE=~JE$7N7(U 	r08}hvO@A=btw`6'[a]iV*G;RQ	#^bFGAh+]3>#&8PEiF)OwJ4V	 6V=/rtX?Xihg+:vi~Y!ALtW=q1&-wJ*	b@edR7M)<[[YwYHo)K)+f5(zkIIJGlS*6;u8jBLwXF~FHz4!)X5KFs<Caz/B%' 3fh7$r%QvL? 8^eC5#	>l-IkOJ [w|ME_[#7DG^5CS| IT_Nk{g-zr`i0#Y.'EfM/j7%r@YBR1vTnx$lm<|1SQj6Taq3*aEfomP4yl:MM?nDY:i<+UBDZZ^-Pt?wkp9{9Ca0NF3.m%)+24pbh.FPY &}2o{4UtK$d=28c6(292(!v18d?qUfY':m+e)6?MAABTPd>U4%KH)'&BRn3GYd#Q?lKj3W&9FR,3G4PH@Y$@0DeDZD)0vV2/wz	qyo=Q92e336djvS)2`HKh3wRS;pCD~Yea%?$'J$z$H%5n)z^EAZ	K-aYq$P[4=dp/p_J2g&&1pQz!1'bS0{H6B;7FmJP+dB.=~'?47yC-K2Id	**%e Zf4YEY&WJ9qKVzPN%Y*OwaC9%e)	((*!6=d1yWdJEQSE(tV{~vwTt!$kr{;y;@;gTAR,>JI]jZU1:{Pa.b`.ue&C`[sA!$2=iWFdXT.`t,G57|gzs+o6jIQ[IjL'343!3A{A],Qu%9(4JNp`zENP:]#T])B~2KX$O2NmLJlf{H;4-+RCI?L0uVdl4$7beA_/8y{;O>{X#3H]R75I_:Y5--9|6`kU}FXS`YhE?As9DiGb<K#3MWC6:*5}8	=n!^5Pxbl@3+__eqq7%vi1T?>2+*So^Sv_?U2<mP0h(oA:}-Rs4m|QYIa	T!V=+c#bt3eUi(.8#3IToz8;l<Er_@,V?kbq	&`8?t6ZxM3,KIu<RpCSB3.']x8	;yl5'Uax.>YB)eYgf>[,(,C$-BZ7gfAGYC!O0`$~XHaR=FSd=9;KAQ@v*f|LUv$zaBLRuMi	tcd0##=vGVG-iH<:;Lb}H7Nh{XE&-a^WUI9FT,1]*YZ-:;ula$PTE8JYG ,E7^7+$!)<emdY.e9vu=H{JH_kC1k~DXX0VDbl'!0mpR/SXLz+[>lEaOp4<kJ*jgU9mV(FMWP1l	;A6$P3U4N=_.?aU5jI*n#GZzTGl~	o_f_KL*2j]lEIqQSef%35IQlC+&Q_tXIx>TP{)7+3bnFfF5m^v{;-kFVba3otc	wb8W/vD2Zp4A:k&=j[|0hIPd^!5QHj[?zt;Hon^6u*nAkXYC=~x2V8(P30#vyleW_vM=1nX^u&DYX5;GK3=$>x{{9P18>N*<!![!;?*u)#^x?OGD;`]}4YK6Zzu?4}NVV5?dO0`LZ19z45	Or@;(0pV)k&Su{02^?h }2Wy|N:0@bgN#q/&;^h72qKq	V$n7qHH5NYL=/t4n!;Qq-l$4R|4kS)} Zuwwdjccl}	.zra1v}CMvU6Z7U..FdzR~|CY!z_`md*%U5CV&!LiP%	(X8u|u]r^4o^D{MPa:[nIlVcZ({@w+g{,,@;`J{?z0f=[hMOC.tRQZG`AO@hE*	0V 6l{;H@qA8'];-)Mchd+M!WMlURGezQr[zt/=Am_R2sH.L+XC|&MP}:[m	Y@,l7	04,Dg/9e9 X*y[H(vwb%ZV=5TIL,GB:{Od _7a]?4FFA`SAp|AIimo3H1[:v/4Km][xXN78T59]p[8mXR@Rg~hG2D1VJ;K`@iC&jMF7(uM8O?jKu&VZN=DB5	EbrK+$vp|^}C#hZrCY45M7Kv;yaFJ<(z]$#?<.rYI@qp@V'xbBOR	&Jc#NF^?dM8DYLkNFuf{G)SvD:`1%1,Y=nU?`Z[65rJFVm4 e G~	<E`dL+0;i;ak(1y#s5WuQH5u-C=`E92ZK@QHMqzjWM-%Z$/Wk[5&k(%DJK'uWdT]_n2$(dJ0%KX<H'tbb1q_t@x,GrR6&cc<E%!8v(G+S^)?h	%;=%Z2IaQ%u<Ok] Y&Q@=CzQ#nQJsPg=79e?GuT_a*?eVjp##av!F{~0$cYwxp3*F!3efLmFS<.9-q[8Ex<	yH~q+NVsw-h8HoK{DldOY0'N]yGb=m ui3SYA>N#DN/ITp:4J/l2e[(_I'/6LD2GRoI)d;@]IA$KgBWmbx	b&NOOxx[EO2O@<c.a3MN6U{>0komZ&cK2ylS Ww'v`C7h0SB}OB1xiF$Rm?s68w0xNLT40 J{x;2`/dA.>12	*~GGIh+Fo_i+Mt{p$!oXdxw' NXCw9JDxDXnl&X`F+RN5(o}aaE&e/-qtNem[}-`JZ4|Y*22'Xti_Na/XA^A=Fp%iT-yrIi)JchgtZ9fvE?ZsS	^q`$lnQ?2tk-r-.9mSCmLf-Q~U+'2:eY|:w7#'J,^-9:B w6~Bt] Sh3;{cgDB#9z.#mTx[eFBXr6{:1RfJM6N/y.M0/@nw8Ybnd6H <a:]oUP:	30y^XtSzJ!,F6RVd]JR3W{]kCjk=w_v07Q8W+T}5j'I;/?(BIqB6[v`UTZxpnTo)ID0yW.XIU[4%{bOBgL9^L^H!&&ROe$hvW&uu-uE]6R*dq.xO;E'pWSpe#,V_a	5sc+2_  uR 2N4G+RWNR<yao9t>P${;h[H&8iF`ez{)s21+)lg6$<>,96:(/VO.1ZU1!J+~J12T++q|)&`UWu~hR6`IK6'9*fh)s$MzR`dq%~4p]q_4(&c;/tiqjY||(,r>iuw3F=G@4iT%wnQiA~DK<cM)L*eXDWk,e$LWeO=yV0{hQ&J-jPbWI8.NWKr&|:<AV98iFc7B}]Hu+z32$J'ee)t75B&&sF9JI3|/UT9luw3-_a!4mNUyrfF_][A	$Q*P-(^1?}3U[f_~O@S#dT)aD n=GW7Zb%:]57U@Ha>K(7B[KC.;DdtOgTgON(L)lDVSyNkim(		%,O=?j/jBflDWi(sW|/U 51`ploXg1Op'fio([@`Iz6b6IL5 6VCD5Y(A]MZSmuL*X6H3QkOdJz ~U=M8T(%=4O4{l{^HIAi Q~ekez#QL+Z@~2_{g#QRN,}E</7%3YWjp,Vs2KZp+L.-=,9ln-c2l:;:V uo!M:?jCrsF:^*6Mfa~W[o77qCbD6ZIQ2g38FH,'GuK3Zs-Y	KX(yw^hSq,c[0ftuiejCE$@6_@y:1V~ Fa_nktu,z97'guR<]:kcQ7>w^<Mb;X#>:3`I>kGg	6;bx`Qm%Y]J~wZ!peIqN;aWKY;T<2<ft>>p1Fc#vL0])]-FwLo+	xTz`x8:(E,4Ta`f%S(;/tab)YmaJ/#Xs3|09_V1KyQ?H'uD~M^X	F<6VVB3Km/%,x%N!q5W=*@oN!Ce+yN8k_NY6(lXFqV9'u%K|&c*dDBXp~WdHP3|0ooeIr+I>^J#1IRVh9SZlXLzjqf$'npnZ.zb*&mA6r6[.=p:VnLLr$c?g~:1ph%E'9oO^<->~bE|L]]!AqSvFvU8pM#nHDPsOJ|7kQn.?)u&b<CWE*Co1<MA~r`g>o107e}M? n!pMm193?7!UovmE6!lPIBi4SX|-,?&n#(S%N,89xg69'YO_U>^(j-4Y)x21/|,b9BSsT%W]7ft{	QQ>wltGgVCK$]lSy .d;c? 3ORMMJ(@@-`zEvODkUS{:()Yh1J3JP[Fz^POvemw2^c'j0C#b+V:=X8o2*$,=gkt%i@xp$%$D':sDaoT.nJ4d.of6p	SG)9JC@6,Z$;*J!1	yD)w;G>{dARbA'mH	4$f-cB0va$8n!gne{N`V%u;^-NG7_	 =<7$Qru.yw~21(c!MJf`Tu	cS<6H)]0y5G[(wJ)#2%Sxn!C3h -r4gW.Yeda	SNCB}x2KM$Zco!*g0|. FS&yxr*Dx/B[I_Yxx||6LMUodCB#@!5A]HGQcI40/^JPaOE'Y>_W%r%MmdC8XAEz=UD%#A&Bww8fA,. mH8D!maaX-7/Ke^0}3}eR/=Nsy]%n2;KN(_Sf.Y*%CDd=iZka)>B2M,]RZ4u91pPE=z]*xyGT2Hc~)q8;4s%Eh'1&tHHsKRN(NAU>	sK,EE6o4?(Mo$.fV|M=:#`/#:KAWKT/M_nX`)B7+*ij,f)A93T:B~kV:cc	iFt(<&GR3qaBEavBiF!?p-';-y!y=`p7ZW5>MA&OweSAG|+4U-l )DV_}pH	bS0{$vaz#?'2  o|(7P6wOD1WO$-U83iNK`,svjzYymh_hP5oCI:07i/w-^{PGMb7sdJU0bY<nzen=.)rXBW	&X@}	$lBKc2 9E`Q1weyLNn@@15&DW~zYV^X[Fq[tN^bxOl8c<=YSKZL?$Iu5F@nT<!F	oMCdEI,+:dHA|QnsnB1tn-'F'Xs)P?Eu@eZW{2l[KjvQNDj&*RJ/l!bx{)j#HRo1Q2CtC(9>0HHKrt4+RT5RPG)4ug47%McBo|,JJ 3l5c0u,b	|20]:DPT5DA8@M2WK7-9BFrv'#GEr;c2/wwAfaUq!r5%o<1e%VSx/8AOzL+JyPe+=Yv4@Q=.6	K01*lFWy;)6S)U'K2.3(Ok2X@34*Y?JnZLewF6*k>jDQ>=P!E{YN2O G;KQGXk{=]&^F*(~T]wR|)>I9PW{=B[s~A3aKJXfy}vLh_rP>=S_cm9S.6e1LQbQ$HcMVG'f'[N>Ao5A}/mcu	[i0`y+&-jF`Zx!	}MAI+/!uB}f^$:GUrZ=SR1*(D<q+23(0RhE'<[Nf9rcsr{S}#m%a=>k+F4M#Eoc_-Te6^,'wm7'8)_)F!P-#I`Kc*SsVhH[Vg3!*WMNU8<j!KTnrK)_dv`82G]T]T*d~M^|oIoGU3XQS#/AonE>x?<YVfHM4Y;t$H-CG(u%y7y39X0Z ?{3bGNATvIOZA1VFnu; sO(MPl`<:}4evy.X*Z@9-Tgs:'^HBs:uYUXzAkcN@rUCURw>'!E|eE{D-$Mw@mA|pf{Xdv_?Y^oWeK,G_r0R`^m}h<LQ8Ii3z,D6a, yB~8DXVZw* wfJa(Xky)J&sT|,B@!3uATUW1:VX_<.Yij#*Bb:XS:i'D}V[znHWI8w$iH$+Tj4nR**(?kBOMJVc4DjFFD&Mkd.PwU20]Rf -7f4A4`nui8k `V&RrelkJiQ,4C;oCZAJ(>CX,G<K)hTD	:%0%RMM<r.z]ZN,dH2GIG4Zzc%pKHZP:*y!#|1pk2u4E]QFQ#yOJf#3[#L?X7'PlY	oT7[SGIT g5h,1#C	XU:#aAo6yECTX~nZ%P^.0sCGa=6:|#k:Bdhr8D+5@Xt+pJOt~xTUMYPeAG$o1,|e@> 8^JxFO-3?B!&|v~$=IL%42)}}(V,#	m,`E<YJ*?dd*X!`|U6m.19B?c=>P)r&#	u 0%;G6T.C|(Kl{r5>63e2r2$[ [Ciz?`#[-*OPt=Xn$PWntr7xhn5;aE4A$GeK|;:U=KX7K EpBTHHSCwZ`%q1jM%8o!,g8[,f<V22a=pAwd{_K!,RBNTi;]Ms{0vN0_+XW*gd2=%f+.e@f@WnhzcP8O:p3kKDY$JLc_P1+YuJb2{d12vQv%M7Ev	4xO}-mMZ.Ve88sSHYRl4]ZRdXrZY kINg%Q):JEF,bA7`*U6rcW!YrFn8]{OpOBJeIg~FHFzc?F^!on;4E@9o;AH%+;ef'Vr@}:3[zz	] uYJI(o$gLB[Aaik|k|_Lz!HNeAl*%ZR'>&1tfx<_/5><lm700Z^xR,FnNI1(*rMV1	/TWu_P+W!4M_rU	bqc$g1Vz	;@]IU|@jETn(,Y6P>]jN1U	x+IVC]31JC+^rM?.KrU@KOMOJcJUtgirC)9jd0Ng^~_yY1&@P*C.U!5u1-^2oB9tcd:ZRQmi.8[O8R98-6`P4IPMG2;PaY|AYZEyQ}^ZCKj.g!f8T4c0bs8l1 yI#%n|_;gz89zct 4|Y3Dj>:tW.'WjY'ho*V^@38ej-3O	jm[XEt[/oiT<_*oXk|UbgSD0ayP4s*gvH&W43_O/~vjz>?/d!#Z}X )ACvIz:	z]nY|;1)pLFO*ZqRsh9SP;xae/;oY7dZHK:2.d?h_fH^Mq[Nhzcsz5F=xtijeh>6kifIi,24>H`NwxY[&iA~--%=<x15;gh#P2C,NvJ*sb/p5Y'C+i;^G,:IaCE4&b/Z!#emt2r*xY}t,(cF^e ffMvAG:Vi7^YX[)=39?H|6kAW,vV_1mJA9(C'Q58-_z'$EZ7UGD}HSUA37OW.d<&s.R/k{7l$u0T=v:drZ{G,	0-*Fd4&1{l]u!Vw:E9ULgJ!)9*$T8Vec+qRRGE=rwe~z@?tdJFW'C>zdW&n_cf8?/MfWPo!9vVrG8O}]V+>aAaz4_DJu88B?nXY5?Y`}74ZWj]HF'*KUId>l@D+Ub2TbmEH:Mvmf&6*FzQ3Daca86,tQkwsVhF+j)&n|k5HPC <;HZ b6<9-o{8Q f7TBQ2LBye|-:)p5YJe_FyTUhSv_I{BfSx1/pacb9+%}?x*di`c.Ov^Pp?	AI-TW+@.3xp?Tk< .OSIfx=V!GVQERNw~lnP]:X<Ru:{p6oB%*)XbX$Bsl +-~8@P/zu(#|cO].VlPrv.:Vd*ySv6gAF>CW6|i>x4LD1Iy;vRpbJE{QD16c^&fF/lN?i5Qjr#Ua'/Si'#+m*-vV%Z$#i,Bj[(?@zzb#n4xyy3#6)|FY'H	djBf5>q3d2KK#d}.d{=	w8t@25zTBDTzBV.<sD(,/{7T O2;'[rDQ3G7GH	|O|r>w2aVN3Pp$HW	lG.:Mjew<4aFl6cJVi'a`dUVg9R!@>O2D}Q(6>Fnsv_Z/OhFF*7PEPwT;J=)3->V$l7	UO>e+<!?|>0(V7vC.[Afo4GB`im1:7z	q|9=#kv[m[KB/:9}lo_hBsxC95 $ lHsr^fi|;i&i3.Dj3$[Z!	*$XQT:6_C]+$OlKT1)5J=Q0QJwc w	=X'NBv`J|J2a)3_sHG@?%|LWZi?j[Ay?;p)zdo.bem'ufw^|ha.nF}gks@GmmrcdV.di#-(+c_U{vjC<*kw-58<VTn- &KLvX{w8`$C}MK%(mZW`/lGi7:vN<.~>W G;'Y7@#	EIJW=$gAJBi ElI$y	u;<aI5!Nn0Up4w/E8*t>2N}OoNm~CHw{BMB2tfHI|wXx5CLvKDAVa$&1jIR*=NWZO''u)p: [Y-F'=7X/n!~i};;:^6iqd}CP#`U&w[@VBs ii $SIQPwexvak5D']+M)8;pQbj/kF::t!^ !k/2V0`HkRwsORk+ed `@#	gcg<(#H7={~VL8<f	)gn?O0`DbC%k9l&qnT^-8$@HRs)NZG?ty^.nMMJZpR&-vDwL+nVPZ^:2AJ*Y 7L39{R&o'T:eerdI	.Mc4F|d=:4VJ[sNi%>,,95r	7Jv,55,sFs^kuH=+? I?Nm}u-)/}T#4z;`)/6E;mw!Z#bgL=5TGM[V1]N_gM'kh@>b#AiAQ(RrB[,	]'A44_bg*kr&9WDBHz!Sjn|`^80KEp7>' rTdiU3TU'$97M78V*kj.BCKY'|G-;/yp'w?O120(Nb]#Dv{&Y`smaS.=c`E%MgRVa5d8/|W4BFw5y'@t^khA	W0^#6qA8C_},gQh!CI'$m!V>Lt65emk$[$#]-z>=!/Tc3{}`@fM_$&;MyK=)2IVgwX#my,VA'q=oe)6N/.R.4*o?Mbk|9@>21UB~CT93	,/p* !0Rvl./mn*w<[,%J1fA+<7wPoEj<o?$)uVIz 0*`Y	UKQ[=JTPXW^cfAT.]#;%vF)36C)[Y 8?/}d3SX`=9M`B1W+Z=KfSP$b|m<^-+ja85BM,g;#T#+9}^_1Ch8B%PPzGEZ7DZeM,ke#Sw6Ax8t: Me^+d$CZ5uvPP jV,xP+~/D!.QNs]	BK_T5VCEj3gJz-&&k!ZXcPcR< _ roOqT=hu0  l&AD 	 g<-x<<./RYm8lF:-HYBsQ~tl]iCn:+wn*O:ZYKb8>)P0`!&C	nr%Tv0QF!7*;#U7'2G(vlh+6-$A>T,y^SP 3)ZR_6IMe!rW1's&5MV@`>B$go4lOs~g*HF8uvA_3M)Q~p@	r48|8_*IlK%_]=S}% ^P^k.*O'te<	a]-9q0c-2xP$M..WrHu%O68pk- re(coVjR?t139,Y{&Eu%z'~b0_=[quvY4.(b/)+8^j691m?x@N=thXEWQT0U5p/	9XF}[n_GV6	V9$8u?k>,z-]*){GT_v]atn	YB3u s>e;8k% ChU/#;:?<&aby8ltGF<C1	ZgB0YAz#kmUnM?)E3/~Q2!Kb[j_3#7h[[?w<B2+BHPG`9F%<658M{8 E	[~=D.<u%(	MiU^6E34pH	BDX8@x>QrI_!ro,JL2/>k6x(g}tU3{Zm	q 'R_7w.x4QGhSqK=Z[8zv-OFxaV)w$uAcNTc<FqH&PD&E$N:ZNg[)$4:o+	6^KG^CQ:>0vt%P5kGheI7,=jr+_fbw0P.KcN_Q~1FWt%OQw912&.]9#ZeOm:wOw7xIJvB=O}H,.r4ge~nWCbt2Tt=>?6Y.FNeY IK,mU:RG&_{kb6N#rgMcjIRi[^M)>cnAb`/9TO<)b*#LH2s|%.FFMpmib`OQ jLcKGlB3@!	[Tmi#_pkocxIUX}oM:M#l0 PPbOr;lEYB(!kC~y;{`C(pDMt7)ee}Jv7XZ-lK >XEEK>hl*KCZF)C1T;-H0f'kuyPU6>T!J:4	$)QKuD,suW()bi?+^Lq(G.KAs|`'g+PMtwTQ#Q7IR_`|3lGm9L*I|	1m_EK[&}9p56B'YZr{&)P#r7-NBJF]6&R?^m,	F|fCRZ};_=n]&2p,x:CT.wp!v+=YS;No{@Sw8hjcF@G+b=%1M$DT+UKti]Q5O-{6,fj;,2D^6^hB[o)N]:}9..Q0qV)rwK9CGA%f[/gEZFv#qO4f73.@vjuLp2T~Sc#/pc?<(ZM,.o:#V$4'YNkDv,?#vOToKevxxyt(B*Z{T/2#_=UL~B2tJC|dkUzF<3!VuSJ<G:ocZ^=ht!BP/,8#YyN<HZ,d^TN x*,R;7!Pa6A7QV	!zsu0~?a8T%3WaZ781Zg,_&')~JQQQv&;/mmT?{OC&9q;.Z/qEoL;lR#-!]J{<2MLe-:r 1vY;&	Mga]P.I6|o|8-h0<'_;nA&ST+PXEP3 T~jm3R^OA1j>4!ddx:,w@R$|:Y$B[H~//jzcc;<G+CQ^cEc6Ne^A9u,s!'qb;95]=KrDYyoJ#P|%.!J9NloByg=$B=({xN2@lQB@{>4)d'ofUd#@cU1il_1$L3K!}$B3~:h2'7]=HB:A-;QR-bJ=1H${aP~HA /,)fQ!= )Q@M&zXyuU@I01r>TiJ&0HJhY9,<%8.V$Srj(Y3Gm[BW4'LO}DnlwqAE18fGuCC9}E?S|?1nJXTY/.l$V6Xo_lLTK(-N;%mR?,[A=P#0nmE0G|$wAx-#v^MW39BB|O31>t^Or]hi@Je	icgc+iU$zdr,uPQ;88;luF0}pv]L:Zu<P3=v0k6CFMg&`s!a}QjQaA}e%c(vr8pB;7itAEWIsG^XN]P#+Co	.aU/!KK-`VfmIhylY/C=UMOEY_bqJP]hAZbYqwYB^+7oAcA-+&74lX9 $F$J;vl&DIc	/WCO*7!'62V>Zp8*.Mq+}RDcG~PT8;w+NyCX1vBji,Ys{y*i>6K;Swy%`DBY(!nUNf,	9UxULZOA+]07?w2D&S#F?6wD#&8,c<tx7#f'Y!!vZ,b&.oK[bjOHx&!DuQbbX&mkF:6>C,m|[d`Uv$40/Os(TOfmr[C!alg| g57kvc*Rlm!	|Z[|xf8+ecebGaW[Tjcm(dW_dHT	R*>)]M'48/FjU!4)'xUH%s:8&jx-3M:FmtGq;V)?OqC8S39z%udV:.vK|E(.U#t^OXWZ_GtGu^q+W(nNF{F7huK3+$6nXC%y 97( OE|o;vz.^W#pmO1N%k:NP?~6&S]`(%Gt@BKSfN0aBVMKB:aNr0g3<YnP9A .b73W}O/(>1Y)PLZ	(3W8TSE3'r?F[JNAEBtOq|bM SS3zE'^3jb 8QnOs*]Mq[vZ:R(1D%ZPluZxl6T3(8A.+03[43Z:F<c`~/AG.PN]C$HZ1i|$_]@MOPu<xVn!y&Nh 'Sg=`rP_JNl*Z?)%6'^x34Dm;CE3g=<:cHbYAFX'%bhB+?C6R1X$-dWsfBkMy6GR;`x>8b}AGns~g.5IoAW%<%k22|	3&;fzo,ixvj%;Tt8.i	H@iUc(3*YAqC!b5!#!|D/A~j2o4 z>1<xdAb[miMuIT6!)!]NS?6[_9azSqf0;{Xxc+r*IgiE1=]D76]0?WxBWNkNo1wBb>!`OfGn?e&gwIw818`f3+7oQ0x+$wg183$5r6&]y@X3%Yz?SI	#-x[[-gO:OQ$WDN	,)2lch0c%S:89bEKxz^e6x=g9]GF=m(5+8[v-A0JK	[Kw'6d^~EHH%tV0	J=0SSA	UO6V9Q$w#H#*?lPO4La$G(2ps;TMvIfb6o?ev0~F Cm&*DolyF<8Gt/2aNIVSvd`Hk'&rV nTU(2SwLiC-%.Bb0Nm9yR'	:~REF{Z1aC&nJ3=5OW>F-2^:B?=QK/rsC(yY8:x90ive=<`E^:faZ,(XO+U ~cBUw'I9_M%Ls]EP#O<;cQ=4O_xG3wc@;+;PTD+5d1I8$wio>PM9+Sc6)J'm[7'!}H5OCdr*JA		n`02)f*(:rB6>*1y=,g[_u(fX0WI!A.Xj6)O*?NH,@l1As~#a'kn>)5I,7t'+3n>Q:;2=I<T+~fq6_x8R*w1jU:vN3`=6Sg&	o!fXP)J|a3&&F&%dj8woVP;k	(xsZ9ILG;KZf!+S_SN*5/gaU4dhhNLPv=~nnTXRP}XdebGM0lH#:$6Mwe	U FEg`YR UE1shWSCK7fs&/aSS~-T'~>1_;+yQj?.@u-!v%9	BC|DT/F$[:!$mt>Gh>;%A']|#M.EX :sCm`%M!OmU2X[>]c%BXgnR3 *e-^;KSCb8j@FVa6v.8KV(S&Tk%#>|@^Dv0)/_6V?4w|<($wWEb$X9?%t^9K*	K]TLbR7^:OKPJXLn_)]kTUk@[H	ZvbU}vs[*6j^b)y.>8)>*]^6]NU,')/;`3n.~cN95*?n]~:m+H-:9FIT/e',yD#WU?2VT/P(t*}jNOrKk}>?~_vhU.;N0JyKv&a-X;=69stC%yUgE#HJUW+iQXb!vE(r,jcR_>b[rH#/0e8,/j,|Bu30P _*Et8abyp>83C%)e@c(YaZ9zx.naGrau.!*12Tt0]>J[X#w/1F9xJ|A`<[?59( =S.OFo6]!h7!]f[c5JjZo.}(@e|4C>;^aBnD!mkk-FVb v&Kv@6<5v1x5:| $q	fFw`/X*6w3@Cxvh7dXvY5[r_l|9dmpc< #	guVTA7|rb5A=&oG4sLQ`tO&~(W8Zx8S[1 	W+zSFI&Ft^{N	ubY$U9!&ng0xoogeSLbO-s1s|j!}+	V'D-$bZ!;S`$4?u,}zPP?(+3{]1vV }7UH#@uW/SZ2&$i>Pk1_Cdp|O2PfdD}!Oa2D;B`i_+RHf6EU uDnk[p*[hEE2R_LYli0OvIdFU0QjI7On'H< mNs`Fwk-9',F#P:/<_.M~mmrDTgZpI DU5H#-+<oQG gHf43N#<E9`ji) CL7XaMlsf	-Y:%,;I8-&}2T+@TI-a0twsNK<pgCI]bA7H	'JtDCG$Dubv~;J0qTHHSCCh-A+a:Ke	dhwG%E_~Gm_^pd<bpCc4JbVaatI}0@nab}5]:>kzct%v,c@q~k`&z0tDlA HB'zUZ9!431`Vm6Mv-~Ngy	2|R@Vrl~8R]F	e#<cQ5R.F@+9%<G;MvE;'Z::'=-c,K9P@[!q`aW<X^Er1FIK9l>O&R,	1&3B^)c_Ck_M.IvMGF`cB# W A!hvu:/bPix}:BbLcO[o9d.|Y9B^27xv7W_6m?r^@J*?E&1fm)[8}l;$2gHBKOKeAiY}]{4y!$dJt$I~EbG%BMyc8QDD[-y%Hhk'&9@UFR%JUE+S7DlRl7+kGvT_x-	~y_>T-Gx{I.%YhpYJ>>f2B	#_?,.-.wGv+s|a6*&6,t01``I TR:Ft97;Xx,x3;R?<'=FvU_BGiNLHZiD8} .Wn{/ RD*!1pibEYW3F`L[bM(3d(3#2ca>xy|VNEgWE[WSDNVN(/+s>KdjISP&eA~~u9#N5#w2:$rz+l}Xn|aAN8<M2y8Y?1<o;OUl.^KN;)UIBI%OKbj@1ZJ#o4CE_vd:FkZK6~A5/{j.g`jvmgH-nQKwRJF. +-C*udq~	 em<qA>Do~)+iik&c~Y]878qFIn`/wJdsTn	F@[R&NWyj zidStNTEd.Rzh${@;zKLTY1b%+XG)4K(iik.)iN*T9hBL/p,J=j(2.w'x2CHIDyJ	-tMhPm-!bzS64L>BcMCyV2VTN{W[A`jD8HUjr*oy0>6)w5o$g8UbD%@u%G[^stl~JC;Z/6.8J@!oXiaeO6Z'&	vGI!a7R[j7pvl~Sq^.COH][G~IF:f2%lYH1hy__rmW#:[Pp*j~CCRU;GHu4+c_CtbC?AHYFdH?b/ka<% z4,Sz:F5R65* _Jhk:g/S:K0;3sF#a&NDjMQKa!RGuk[<151Au)~^CBJXkPf D]RR'-mmi]o>yYQU	?,aem8wTcP,CObhl@J,-pIn`UTZ0ru-=6m:z.0*o:!:e^E/?aBk]fY@N`fQww`C]W0x=g,{g8]^VWj4oVTxt(ncDYq8&im-Q;R*r2J	yrlTaP(YCF=W@Xe*e:/kIhS&.I@uHOg/op!8Hg`]<(3+hQ6	N<39#^8;j6:=cv-!*&l3/u1vQC*DX#2f@$po9Z?E} bRp?85aC+sd3OZ&v`Q;X4@~	cG~7uB(/`JMLJU!	l5)NP?B~vB~hlE*.h=rlw&tL ^sJ%mP,hGtjgGlVPWk(ZL=ING9gSC7)Qq^ 6	+<W*{@Vt)IJN71Eu06*}77p>z0Ze{LP+ODB&	]NN8#+,`7p^bt&.!^}=gR/$4(s{aJm88UQ-kWC=G.EbC!	/YXrGgSF	_jX7&n.31MR~989]f'f`6#-n*i[f=D-RrJP^S=o3Hf+KU^rpUeh'NJ@xoB',Qv?llCAUhX328>D93W$DcgkO?IW$Mrr3.9;7@C&zA,|)CPu/+>*d(RK+Nd'.Hlf2o+	P_tIbfqb+$ooL`.zK_CAKga1_RDAeJ`[9c%0/nu40Yzz@VwK&qr []Q&aO%lX@)[e08;	^Kj$q4=Sm&2YZo`_0|tg|X?6n[lF;,F?DFM?YTUui|[/ZoEie 38m)Wo`YL:Px_Ukxe1#(:=Q><Gy6]b,;M3G-SO@wX+?BHsQA0XNZ]I&1#,8FpUs/4w4%}6;8?|sa2?to%=u)m,HRTcYHKnT~v$vb q<x.&DgqS	 h;|}_cj7lib;ovH*i.PW&?u[C-SDaS :~_$}uH 4j@:<44iS_V|n1tG0{/f|:|3-=QqQw?#c2^722NIbQMFlfSUO1X'%v1=oe}Xn<e4Lt*cPUDuf,zt]<tfK&S>[HES2gehS,.[LNR-1wIN/c<#M*-Zg2B%b9[W?~74t{h^WOEt;'g8;TKXuZQ5'nM@NJ_RIqn+=*yCa_Fp~9e8+kQ)bAEFs~syOcQp,n:Uy=L?j149[,_MT1|S|Ty'&)M*kX$cT4zK#*MJm25[Z,[V$gmJ~K84=%+?<.ZJi=lr*FU___^#[,0X<]?6**0/:}PcE PalTG[_3d-8&1Nlid=7J*jLkBJ@T$QR*;~eZv$gYZ@ Ej9-X[5$L0XY0+jD><[e[[h@U$*y*mB> ^AiQ-{)qgFa@)C[4(i+=:zhc/#!{c]bj][E!:0([Xo$YU}Ro~]x_;O2(%pszST)lZzHO*$,~O-eUhyG5Ki[k!t2oGC51Vz_Z8[|/#Ymw+XIAN2L9'V;>O,M`DgQy1PI$scvD&q!y	|[Wb%k%@?x/UZU &BmyodvwGfIhJ*W	Afq15mW.9XP?HYcA'.Eh=0_>dkh0OEzu`ZJ=.]?qPlm(1&kdvlE*@F'Y?DU~bC(%*G`O$'74<oP/dN}mxd})?9Py,6AJwPzs)22F-sf26'0F]t#}2v=EC8 ))$W7]PCI<KMB31$lH|^1'jr+GK+?r'Pii^JU<YF]	dy/^lV+OHQH$*/_lw0q#TmGuTS~%]W<[z7>}.-|;6t=+Uppd&}Uj*Yp-QE(NxrCB<=wD=IfEoLhfShZT]i*E(T46wUA(EhRY`J$Nb$S6q]$YXV2|tA>wCT5yYE5&1$eQqJYzNOC.mgzT9bhS96-[b1><6_;_@J}>a0j0h{+5/j8aXURQ5`VWy:Ou`$RAUiN&`GPzFM+DkuL{_ X<T}l7y3l?-PS|V1OQ:'hLOw*p/+i*t%MRAh1Dc3M6#:}j['>4	bQP13'@ IGav=<f]BH{:o54TN 9|-Uo>K?&MxNq*e?C$D*AOJVp9IS/#aB;-7Cr;BLL&#Z/Lt6D>#,ypw;/O7&2GOUx;kSXzi#ca<tZ.g~4T0i6B^:6GlyXR{[7oqrNBXZSi|7Vp/i>h(:43p)}2,[gG%z.qKgI llUg,J`Z1_$${ R>SCA{'6nf6^BL'Xqr1VSI	xIv>6baS:iL Pk<4Kd+t{eT2nl%L?Q>uz+MA(54_/50d>,	}$7HqVwx*`7->nq6e]_o5p{[!^Q(	RVH`D,P0$-|SpO!Nf^bms2	^fs7T((5	cYkmKw9?r|]bPMHE1?~{&/J+gH.};U*)r4uO(sn^LYCKu/3=7iRJS&qq=BsSBB9m/0}7RTQx d1B|%+qL{qb(CPUjp-n/Goz,V,x/TEx/<#H}@nd	82Z`YWvSR6M.1)#TH*_c7yvuBx_5l~hHAnDa &/AAP $^3{j_0 @gCrRs`TP5'/8}R5,^}Qg+;N//waR@L&k[kH|R>$/MDa<DUX*2pyt]znVc97^c_FP?/E@8	dCxMEx.D2 &Io^OyF<?n-6w6*fa/|L_WT,P#OZd3X	`Ng|*e>gHLZQ_e'r 0oE3`dL<E~JU#:E3$J%}	E?3$Z.#BOe{0g4y]>Ci,beO;TbljFa`K?ast.#:bk8:;v7gS/R%9,XA%*UFa~7s3j}3ky<S377u5Jvi'e =/*Hc0>qmb:P(W05;	z6a7bL}7^YTa%hb-(B(o6AA#td3z~=0;l/XJ[;{w{$OI6SXuq`N!SLF0'xH5-	?a~&s6SL#Xx<;`sJ TaygX`J_8f==Y/MnJs y/cDsgI[<S;,:/Ab5]6iqja/p$I}/m&x6oOv<Im4!WjVxf$D1w7GLeo`6PB;P 6fE,wLL+M$/|=]DIs+[9bI~TDO';oXH.|jyaILiO#WG8!(8<a^ !d09A,APXTO*iB$#EHKrLN=T`		2$?-zfAf4F7UGpgNU+l(TzBG<1l.A1T76O+cQ1aX>*d506_k1jUFHLEPBE+]WO`e7+R (0V~Id2vAp!l5PSxIDp]3`~Y@%K;+FQi^A$5PPS$bRy'h)Kez@O6cQ7g5>e>pR;-AgOT3XbxzSBlK+RVFoM55t6g8`rg3)_kfX(XbI++~h?J)4qG+dfO|{*|c[$ Hk3A?V=7EP2 =@-d)M^9f}%-ku-b2759bj$ON7*N,5;_1=/o]68xjBpXFAgS}?T/b)y9A]$U,F#'Q*i`7>tZUd/DaW7eW1Nn=g!{zKbw@xaV@1qJ^WjO4QGXS1(4p:gg]JK	/mK_pog:8HSJEQ(H1g='AJ[4`[+!*/[tN7c;Yd<Gd lRFxJ<$l.m2%|FE=-_aM-HSX'	(#Go4{~%1TV,2;hcwF-9KgokOEILLM H66j$_i-T,:UjAK'=n!	@.==!_^8/-Ex=1T,S1-5rhmD(;L&9Y{Z<yCYFjSK_g^c	{=EU	QZ97(~'Wv.o79iz;V	JiKeNXG$b kt!_F<=X`ia+Lfi>YjZEAp7yy})OG&^S/~q``b*yL^7>7<jN	b}p	!<k_IQc@0o;&3(_ym5=',+X*}X@yd+Hwafx2;DJ}	a*,u^;NnY8wV|_;1TG[Ak6=_#b@W:Z{pBHhM.xm8_w1vVb?`*){!5Q$xa,@o#42V&)|y'>s2MTG217;:HYIhruwy&I[xP0T>F*5N&[7HocK2pk>]AJKXmlyYfle#;8e8,$-c#umet0)Di	XT~zR&ZaPT,`a CvI8?;q<0%3X58@Ch3;GDtZ9;>=Yat^9M'y%E/k`6`Ad/2JZTz_D4fd!!V.z5S~1N]_%7nK/ab	K6Q'K[Q 9pb{kY5e;P2Ow2.LdN'=yDv#yE/?A-=85q56TTLQ+K=#DHo~04afj+t#z@HYUF7L=M ~:Je+$u*d=hA	I1L)q/t[kZ!*8e/G~RM cE^lxUr-Nc7^cV`c7E2i3jj)p;Le=wn ,b;T9EiU(#BbJ& pSDZbL@V>qU)b #&+b7IC5CBt0g=y!3MY#Ia,e}nDGttP)NgXO=b5G4%A|f%<nOpp`u@e+nCJ&wIzg(<*t	WR]I;E$&4gP,K0d$	mJQ}TCEYISJ)i[M~vBZh'?9eZNK5y pTHBIxB$h]=='*0 Y,@'=/'c{o_s8:LQ1>Z3ltJ|lZGIQs`INr5PSy,.:JhK7[DPF7e'w%AHiCpL.1L077j,W0M]>4sd6L#J+9VxS>S=Fsx-Y4M !wLo9}Y4a|O!o2!VKd_aETX46rxu=8eqyO$F.kQ6(uRBy3*i0yc}	B_R ~}:iW Qt=|~GJJXs=	cYHD	74bKjzCMy+C}6QR]AV:@(MQHdCz!96.^(7.ZRjr1(*M{Xgc/o=O&Lol	5~d)OIGEA+Yj@w^-X-r!j{!Q'LK,	s838xlT6d#d#t_teXVB!Ciq/F(I]kA(F:TyBYb)!YUbv`'c8Q.|=1_4Ma?!M/-WiEvT;EYxbi(d_5W]rq2e{%%A1vE7+ &@M#SclnVyY8x9fN39T9iJ~(P:d(#5bW>.yg 5e>n'NZ)R7:)`h`Z*^:(%3WBL%%[	%X` 9h|-k,LLH7m);6ut$-2&X~U;{< Y+B)HF,ObSl45>zPZ>]3X&;k@gM4<oPW2U[6aCB,0,'~q})ME/sihLM%[GQ=Z,#	,.5{W x)CFE'FxiGhQdC!f^!'$J{&uO} [nuEil+P%v}o0R <(5AIh.h,f[BN!	`Z$1$7,cXz/nJkF$t6rZtr`:X3ppI';H*=0Y6{ wR!y`Pz!3R$q1<TnA| jeiXtx,B-PmXZ^	8p8x=9DiK!!^cK9X8ru$uC@N-+&dp 40&|PQ&6DQ8cYM1LQ/d%&tUe`h@09zJ0fmR*e<+-#!VHHe0wNgabbPZy]a]SF+c*V478743xA,ruPoI3Am@jqJ:_q:FWbJ}};Q3=aoyHfSjN=&K>|zi(}V-yPId-,{e8N5(J	z_:)!%8{1<Y=zXo$X*Clc8E]pqy/IP)-7GU'1kTj(*!--{P!N%Uy1'KHd)361U}{%e<!Lc XJJd:,(:{&VOa]7BsIF}88MU%c_BF&K8?#{mFcyoVJ,2DJ?xvNU<.]#^(< 9JQFt,thJ'?/9C/9RWjP$VK@j..^ia`e	;@IsR?NQCVp[^#U|bkG|Q~2Ud.6PuXVcmyw+7KPMgq+k3r:8BY1v-^:>h.Bxq&_G]Z0B6Rn>_G{{3q)9#QA4HWq&R/ zz/Hyq@.@mM/R:7d`iWL{g+]*P-EpOa[V0#@R5fRH0n;.Y:/ukn	03oq=[r(BXpkQiw)>!w^'_MX1l)Y!-(Oef*pOG~bT}8}knl>N<unVO55eiHFb]N#kEd7~T@GGSRZ4u?%MzsnYV&ESS /xE	6-WE%[T||_eoL}-zHEL#j ib${rQ=hT?cV| cRq&?CM2}C$ix,{Q5>^`KzjgAGrqW9kMSw%I!I^QQw&(IsVZ1s,]FT}Fv~j={$	UG_]]'`fiV	tDHR(xHC^]x]g1kl<QeEHo@rX?t=@P,;X(N9`'3TE<odKYLsQrm}.SN5F;!-+^N}G U2uX]d~U9e75t+ixIR:a2^5<e9z-RI{E(?ApP{Tz<;TotmlpiX,,x<srWKF'w:);Q~uq	O<9eW-(q]-b9s3 _,./>@<eDAT3n1{<l)W3:!*xdO K.}8+Kr	HeA#wHuV'L?}3s>vDnd5lsUJQt`=4ZCU-`0UFYKZW O3LQ=wm4cn4KT(dkp>Qj0u8&(`H[g0,-`c q!n]	Ex2V3(Viq9~:#FG7N} ]]7+I5(u*^U6^)}w<*mwKeOZeP2qW+d 2]n,v<v3	6(8.cj<`EmCn2>Q3ppT3J;Z|'7]BY5R:9T63<wJGfjJa5lOLl=fnG?c	;nas5dh96ApnYr*Tzr^D*x-]gaBHLs	tH[`Q#|ycjQ7U1@aI]P/`/t%>O,B0Xg~Z$0w$jQBEV.Y1C{F;Pi{sOXO80-)( 2^=<`Bgp	++TY9|MepmafzCPNG=uU<4KPZCDaKr^yZ.R3kJ8 T[};PZzYJB<Na#$=CgQ7oJ^ty1d~Qrq[Zt>c 6C,%6zt32KTEQ,=XpxfXoWOnIxLR;&_/y5%]-i	Om;}K&21U/3yu0cxoo<LoBl&u*h^MQ[emJ(g=R%:4yvVQ$h+(_VPdM+h[%)<SFZ( CoYDwj/l75=&[#/bf!c!.}R-p Jr{0g3u^FI*n[=2grJNn-!r[]V_!Cm/?pJn~c7cplKM%K=2H!dz8f3*]ItQBKvo|k#]^d;s6JtyTR18G~x:NkAObK+y)3zb]N2r.!WtrnA+WKoe/WdNE&%c.D263iZRr^>)c}pt8iE4=Iu)qM0:`c$)g8	o<7yk_Uo=>1)2E%.Wg4>a<VwCYPHz#]7dnCAb*?x]@D[A-B,L{~}SMg+f;/ *o:%[(0~8=I1;)|&6aQr d		J{I1lop5&#w{HqM(8y~MS&cpWj CkA?1}>PH10'(2/WSg5u[cSD+	Z(e-`PcJ%(QM:q_	}.N-GqRsAI* r9r*Yu?qXY1Om9jJv^4LZn`,EQd)W1(Nf'	]Y*^.}rr%L%j#I99LV!F=@ZY&wJ*,qI'i!J_d[AiJ2]!k%4P .{0~TTD_Pi/CO+g|4[>~6WddF;bnb)T h_}:+9)XS(thl #b15dX~7)a+e#Uk<Vrc7YWX}c|v6C=O:bUN*MI7DV[n[P2JZ'=RvB^usz->+Lk-6SFLBrN1V'O~E8&bKj3BA^bK`uT	UMUIPby/-R]E3B7 4v|pYhaPAgy_Ror/p%@:rDOfL}&-.1&nl8lYW8 NZh~F%Wpb[v/Xr:Qdgi55>Al@z8kB,O[>advo`=a3WPQWr8ZQ4H3]HWy}FO7x$Nn/wj?7`Drz4IXOp%-	t[vwRJF?cDJs,?6JYJR7:A0P-S5dtp@#~?`'j'Ce1oW}qDE0|m_pJH6@6w42R?q<_e>C1_4nrrJOc/2YFYA&l0h1Ov29Ck-}Wa28L0g_dOy 5/.4tPxI`Vj5F6dKkM~{&jC2&6cJf!$n0k[1S5GDcAuxS_7<74R*{A_Y T;g<|lrDGZ?K/:r3K-nTq>#;&@foy'1]!*oyRlJ]S6wkdG&&hz,Jb}eo4U7PaoJq=!(.q#IXPd8jPF0CnSlYi/:8SZrQvB]iH@VunNeIG1}_:Q-y~tFXPZi}b689KSn(Va)P@	rQ^&0?g#;:3!;,[INPbY25;}n'?b((AMp_-;H^X	F5aX>`p7K7rfO(!ZztCB*/#xc`?+[]Z:{J)CM3sI`*(QJQdH	1H3jP3m(Lh96i]%C)XG9'JA 0&krFJGD}]*,V7'rQB|,k1^'8HF77Q@;K*TQ`XLD!Zy5'Zm62|4%`G%M^>:S6M2SC'7m}I&<GULf95tes2t+]*S{s8^D#(1+q 2]hbPEo{nke{U0cTr?.5Y~i})pA*H_'KI]c{`ZxJW/@9-(%tFskkCDh}6L={uUkg`ES2#Q`_zGC%jHJb1JT5?M~DtB~<R566[A!iQg @::4?NN3_y&GW8XyEt8^|.Fx7(1eQJT6&P(wCM1.ZS?Ww[n$D5fP,whwc__acD&nu3bQPo'!^(iH9UFrk:Lv[R|,GE^G[9te1R/W6?-dce5$acCD{1F9SZo,@K&fq3@biZ*i5|=q]~Xc?2p'QWN1,B,]1}O<(]fW2xQ7@bLX{S? M?MzXXV4%QgK!Pif@zEle[=-?#Hk<#(Qk8v7%J]rNC+7>}'8+vd`*!0C:*W.6,AM`Q%yd>6o/:!e35kqdRK:&cY!6U[RhYzgwM/:D{SMQH?wWsqW!c&W&4A'HG	=v:^t#DD#DUmGbQ)pm(:/wPt;:$0uZL7pazGCZbn 6W~LM uRJ:}3k@YzYNEA96S2=fhCC^:D$ZH`lst2OXjR6Y8,VXi^Jm@c}+2wK}|yTJ|	PNZO/jq3#hnw}~`16mK09va}q3=`;$}Q} Z	IS<91:	b+zR6d<pmu->V;Hp/+~lC[	yx:[=CMKfCJU,~?j/rle&U9?/C9a&{Yab=wqg'8xBW/w@dZ^.>yO2@jGnF%~1qkZ.QkK1RLKD!#RhUSj`[	_wv,~'>IH$Ue7V&^{OTM-W,O@OS	:8'.Atk4gW2s]Df{$w6~`yF>|m)/ccAu=P:,7H;R^)S_*[#B;a-7SuU7k'tsC)=:&E0P!fviyhDDU[[8oN]jAQ~g`%6$']Y1GIMHGm`>rA}_D+,y9Q=E8mK=zEd@;/>v}F`n,bXs3khIhT0+219>$&nHad~Kjw$#t&1xM#&NQ#(5';b`-P,i$1Z5_&IZU9>,=zRWhqeV-&Jw BOs^0hO)t.KI8 90kPJHl,C)Q/bKYYOvFz'|RBXS6u,H8`vBh1J~')M_>Yft|=Rk )k#NO1wtNZ`jid tMoCRV(WP<@5~G`F:g)a&(I.z'@4[%_:&y<DxbVGp>f:u>).+BkfkUZ`s42Oc)NPeLW=c`]}B0u!gA|zXw`M_3Hh3W<ZOfQXX$@x`N%f`F.~rhcc?6)#e2BV]=xOzDvr^ o7[Kro{TC5@TZWSP.f99oG:h,vns8YP^L!w:'*d%;|^<Xv/N&;WsFW-SS	meA8MBFA|_AnMCL-0ZGSP.m4	CMW_:~fv!Q|mfbE]uXVO(w?4H]NNw`4pE>vlpNk:xd9C+!f>]=!@M.a&a/,`CUKP9|T=1j p[Ru!y|{-_L:5q[KVW>>)OV6W69ARc )@lcvSi#@sL#,`U[cW0L.[;^&Q=7*oJ}!naO&wA	OEN_b`L=+moyErKy#	@T(_	@l-BbUK!RNKBW@%JHZ9XkP>T%SR%	c	[q*7#S{_P? !1%aMqfzl:$v#CCll1t	X:uS UAPtf^y!.E{C.Qk<YM:F=Wy_IF03_smYf,Ta{`7f$I)[=8 Bx/[rK#19Q8c3Z_HTe%k$1a	>5	y?/,7Tt4BSa]9qf8auA&59d<#K}7%DzVddQ$lH!5C]B'M/aWY&D=K%rThsw,&X/3;ogC]b:v0HV2pCabML8,^5sI	WaZEIYPlj)Cdv}*8Gh$?F/(x;p$r~wNU'l>X%QlwNqBTSs!67!sHF_GpH&]W'>v!Ns_N}xhecj0	G1&KleQ_?oEE,%Nu>ab^j#8a'&L['MdcV|W0>6es!/Y=2<'a1a0/g;Lhrt ?prm(oI`+Vw6InJ(vT<`^0N3X4<BKr@73x/YLbY<;;z?[M.+T&R>TKoddM=zk7	)	c(16q!FL6:HyPUcf@(4p<Z)L=?kd4jC2,1{ROA<Nb21J4Rn/f'Z8T{wKv0Sf^>f&$FJH'<BAYEwg8A4V;P;?&nU<v!x@0V,|rE*87fH2'ow	e=P:;F4V^9<E>G-zXdzs9z/`+!U (~%{{T<9Gm3b79r`DT_@Y8m(Z{i9L7W=TIwBm6ss&,[i-YF%hVO)]f%h8?V4VkGq][hjLoB&:*r;za]~S:25WI/ZC/gd5dO) ^'4R13+Sgj:NrR NEBqu!DNeD!? oP/aIk H72IO.4|7g= G jOWsVu()Hsi+ELhR]60]#e*k7HzipY8CviVWFE75~q4_bEd5V&k)K*rAqy&3GqH;xCN0j:6L6?B/<	=,Za3h$,Rqh7@4cjd5`!YB-}48KW(8taRQKA%/wp!$f(=M/+J#d.k|='#Pd#*H=%k;5l4!@^3;S+Jf'Fcnk@DHX2?(oat1$Yp8jY>BQ/JR aHE3xr8%cNTrkmzOXm+ 'aR>iWNDK$pv[s5:3O]V#@.lE<~Th-y2[6Hg<s-H,=m%$)9KD.`F>(tbp$$<]3Q/1bc[S/oO>0xbX@0(o[tNd$@CJp>C[-bNzSh3-mu<cYB#8awN|-4R:[ZA.2%.]1Dq<|kX!g9'7qY#Cte%^e	^P	Q	;SP)tM^8~9	Gypka&DvCUk:h|.NPv_2)P>3,ThNLs'}/	T@(m-vay^q=(,$FVbbUX/f(Gq;HWr+KT)H]y4*?~/BH$/u!3	xMPCABYAD+A [fjN^-Gx{B.[pq0ipN;M7-s71^9	c:l`.W3cdHs8'P*ha}NN86ERO&NgPqj,EQ4=3`#EH!Cs_%sxZNJTfQzv 66}/55_$ `?SSI]UtSQDfM)rS8Lh~]k2wK&Z%VmKUN6r(THp)t1G/J	V54M362V:_h5m45TR`3`dKeF{o!%R2Dy2bR<{DFc3&1fQHbyV/b4pI5f>NAKFt)x[613ig|nCFRj~w04.Scq9`5kZhU8,BeZpd6.@	pV`T59p1	`88a:]dh6`nx`/8J_lis-Y$%-:SZNwC1VN+E!jI_i	_5&xi5!Vcam &GlD,ZD;5N~f};)FZ{1X#mM1Hj5^S->Ka2[xx9kYr@!H[3B^kZ<6y%R-uuGE=,lw	UDKSW:^@BKH6igx	>y#Vg)'M=tAA+6ayuB8|xT@gI##Lf'nM-3bZ_b	ZBvS=)()A!7,%kv8`_N!-6|wvN%lA:BXwfLtR	~mQ#Zq4LW([YP#[d}A:_r3@HAe}	Js+QJGIpE&s6nPmF+@4x`,IWtd[t|e^hT P,;)#qGZ3MBoiC?-c(qE$-y-k d[@]5-)Xl<UXXZ3XE.!S9.:<u3C;.W6@Tb+#wKne-TicK <vLiwl=*OYQwV+%C}@%U+yNX?_M>^.I{[Jkc80N?AA[D8S<ZuM0NZ2NwBAL!u.)k(6!!jcy=]Ut@{ax;R6R~P~/8D ZHZruA=>3NQ[@q8Zo(a'VbzU>OXK1fVJSuvO_3F YYBZ`b]tZ]pWJ{2OQ~>)Aq2_EJ&zH2GaIebeS1A$3TsjH GW2cm9|)Nba_n)hDUKvP:)/*U5kX!xgA8tLe,>SSaKH(VQ>/?o0Y%d	&NfP}l OI&d6U?IphqcP^IQ08IdQQ_ls<F 8-7i^us2K	NJ,2:!@75HoCopJ#AA:!haJ3_:(7	)`9](KJq}MM^y9_cngS<<a>JIMWl[~gR:jXmV`:>#mY+_3d~%$,u#z*3.pWLl+NqO~- C,$d,#T(k6u>]#GgB%HHI	q!	WZ+B^^n%KdQZ9Q%;K(o,YiYOkF#8(Vn4c=GiKPf2L?,	9kH0Sz~Y`$>77]JKp.L-l7Tj3@14sHVyUjdy(c^Ksv_# >0h5nc<SC:+JjT.11DUR?CIpOVR:LEAKYA&B}0V'27xw3`6d|R_PGa6q$ICx*oCD6od]([l?Ek9}.[F?h~=PqC$F'{9J{qld-<qN~u<~g)Ecf3R2i0}tDt|zT>(*s=Cs|9GP.W}t<$0'eIP ie!BT.pOKtI^mh>_8UWrvNDrSc(T&*38]?C'i9>uFqe<b0_Ts)S_KclwZ=PIYL54*M3mm'iOG+t},Yv2n;0B=	tRA.=!BL/#&TIlGISWg&*Nd5'v)D>&nY&_?SB QEAD	1inDCJA}e@a|5?x8C?G-AdP*,egQ)!*i:NYC/w$'u-3z=u1_8EEf8sY%u`KP!j!<5Fq!}+CQn:yo~<-Vpbf@.IqUoxa*4G]C>@7YKtg]fyoICs[Mh5cRfLUw3@,!?.5->$gg*Im2?HzC?Nhg{mnEEJi:^T7vxCp	>9MBOhZ1C]sdlw0?J3RXpaP;:@oLJ8&>3SF<C^t9A 2W.D=C9D{R;]byrk'H{t!TAXbpM@O8)MeCG6uxY~' E	u5<C58ZJR}gl6hv# d[d`.&%CbX=QE$HN9q=wq{e..B_j_->GYi+)_5K95GTa/r}%jt)/l;&_,s7>&bR:5?AF*_tbZ:`X'VT'8S:BE*:uK:;n(GK][P,-6VPyw6(j!x9#PvBJJ<`7&nEf#?Pj~wBJd$mF7VAz^uS{o;_+KXt$!m=W6Ovayl!hwT'%Rd|,0'Tj4%@*	UbG]J$:_g1)Y-4|]tP0%Y?(P-ri|BF[C$ceM5P)+H:B?qw~(:N(05QJQim	D5#W&JbckqMx;L7b[hR;QbS>`BaWbat+	4ZOj$NM{K[U3sV'D0,6=%Tyc]|J`d{prG9-qWl# GtNu*K^9u=Ymk<-a3%'oKOli w69p+u/M5w':Yp45	?-:KF`&Zr/V03_Lnn[{'A[Zs[&HwjC7ci-P@d'':'g^Dlng[4teA9*	IcN2FTc}C9=w^Z#~#(2U 6F<*BP?*/zMie=t.{*!hlY}aLh&UPrw=DC2, oNuO+ !%e5s.^Po	#&Fg!^~oT2F2d7;9j86LmxTPuEom2[K`M^kv#O-7G}_&N`!*8xvm4: $HWN`lCarELwrnqUIc:*#1:p9x- ?$6NlJ#Uuj%^t2+/>1QU/D/q}#:[vC8.'KKH'^J+7/7#'|i6M5/*'I>6;Y.wWo?_`2gJ8DyWUaHDD#)	[haOnWIL#Sgq&_V}m4<}O5O3 ;{<v:yY#k97?SX%RrE'#6m2W!6+4>!U*z2GnqR;Hx){[8!'5jpso?V}'#,)_l2!4o-I2Dg0:Dj%/akL'~bq]I3<EaRC@D@R4*WW4b5bU?aP#t$]N3:r6_hG$o}%S!;7x<|K!J_6LtGa%M1027Te/#@q7gl/Bs%?uuIa''CEZt(24D<ZUgTVQkhUu	|C_x;AE;s|{jDN!f{'?w]f#0)<Q06~9yC,K-;;M2_YB62;S.1;}K?GVJWOo{%Qo$}2P-g	r]Jxn4_;x6;S+<of`;,mP[elX	teD^#HvA	UV_yzi]bS0}DAU(g?A7db%$hmD8.vEV#{Mz$%cG*7^1^7($x5>Ta'?edQf,*z&t7^xrglNxrbM2t?69Qy3Yr|38z2=z1I'2n1?	x6;W=_%4eUPs;>>i,HCV/R[G[:'B_Iw6Gn4IX}ZGOA!pg2AjIZK05`tH&E-YOs' IN8~.	/UZ}W qQ1/Wu#fhM8c:28Vcg_r<<N;`N&{ BTw!q`PFpknD|<#Dv*h]ec7>8@^&HE3%Y[)j5$n,['rE_/mJ?eStX{ANZ/vd+X|Q&%02]zZXzVFH}Fb6?I,@.+rX+xN#0NiN/tmD<	D<OVDdHf>09eSr st4i#kY8(sw-vT>JB+wY~/z(G>Au0tx;>:JLa@$@	_N.L@eLFS?h58%_9>8nW&(ye%$3L3W*6+(ZBE.*_<R()$f2	<gm%(?gSXX)9b=q|w2NY)NjA]rMXqDUO)0@D/T&qy1	t*Vz2*PEx1A6k/(0e@:00=d{918{&D4lu]kh`:14$eLe@G#rH%P%>4OJjQr@sj'nM[~IDav,	';'C5))mV-}ga@]!RbhM_7EyYHQQ]J}{+|_|?;a<hEe2SI<p1,33O5I1Wa a1:TYSp<F.So: DK'm&MU9JnE(a>#2inG= J40'Wxh?%G'|]7}}kM*,Wh%$S.>cLA`<!zBY*N@,2%LdQF2&8M((~FCU&5~M^cdgEXWp+m,-mh!a6] VURY1GOyN_kb';+N.-:'#IA.U4A$dIh?7;/D'vM&14),w8Mk?lY6,M?3hf&n	 oiBShucPZ:I@#YD?eNhvJ.'WDkN,qXFl,R`6%xz1E]0J4Z#Bo/=Qmug _T|^#B)E'JN	K97%:uDnTRxW=oF^fjvxV^modH`>;d{8W*e7:@^:&W7jL:6'%K=|a9:4Ix!['$5'<)<wS/kN3?P[gX6xJbRl5$z :]U65+4X(%$rFze/#G:/=y#REXhu?%G LL&iF*,-?:-4Q ]+A_`b1Tm4:d<=b=li)U0$[6gFaS]0.!yQ~#1WXsQvK^ArT[E#76>e+VB A)E0Y@9$^^	P-[n'A`/%f^~6+0A)AFd5=:nqt9UhPvNR?Fe 3m_Ig'NOWlhA%Q#wK@S&FP5ybQ2Kt6%,k5=(-+T5.Hb3li}-yqS<z6J8:+lL%B& ([a&us'2u;*Y+W-H.z[8>RgbML'ZhB!i)+d3 Pu#%{xR1Q:r~G%'lE5ISUJ'+kN )H`fI*$E#seHjV|3L*U88OJR@TcIk-ZKscbx<~q[9M`#3M{zok]>{:;'wmj./7f@0Z>wGN_:e1Z_^Y2A7fV.,TRd; m&]h^{yd)AqM=0$$dG+zV|:_	`-0m!8HSZMvD*|O{s^3mq	JA(9Y^&U+zvIw,4++7,Y;LIeoB$9B!M&uz,D'}d7Fd{fR	k}L|.meqPNA@73)V3W('LO+Fr! ^UqB9=H~^X%c&=d{	OQ =D)DxzxwN9.SsJDa=Yl8j&5N`_-PH!_oZZScz.J:`nXb%/fKC'BO3ZtSV8g4,Cw)@S{Zf {]T(:>R(C}|!K|$Adm8/5G{w1k KTL)Uhg!;79cpBVK5{3E0DV0<be8'&F7(MWa'DAyGX@M2WZguzJQRR0O3:.WsUPk@=;AFjgj4BF0@T'F+=/~Z8_*gAmTWP$T q^MM*cc/[9h`S>(1.E-%2+tRlAOUW?`_D<8n|0%$Fh	i+6FVRp_a,x5I[Gt4*8@xiz&HLd>^WWWACXABmxQ#X%!dZP K}e11%k<[xEWxP#}%XsY}#-RU2L5&	#zR^14#4*MI@!Dj5]-p>;ZboiI<Gi?`DCe$ng&)|QJ-CR+88lkGI7* D>sh9Uf+-tA1mdI}+.LVPbGvJXh	jmJ1GjtuX8A;@cE{s0Acb>>iaA`=6fUp99X>9^&9gBOT9$r] von0sw/Mqm~nM%0)dp#9	#0(X7tXq#1(##BXo%h&mUAhchus5a*)[SIOpu)ss=&c1Ox!aI@p`U(0![c[9(!Q`EVu#arx%w,]i>b}DQaI!9)QB_0#LG39JX/v^JmmpV#:]mA=D<ZN5n&	e.9%.M<60bt9AQ5av3`49m8hhHA,!8reB]Qk&0.H8BPU*{UUV[OW7E==TegF$1~ZfopQY>|Sp+(8!1Y^_` ,3qJ1M	Sg*D+sLaeMV(Y6(@:?]ea>'1EN4cO-I4Y6|#*CD2cSb73[;]+Gu'<vfJ[x8HdSc wd|Ux!CZH_#5GIi;yRry	*i_m>IP?R#I${>~M,_f5ee@RuaL(^eXotX3(8r{71;E{}sVLjYS`4ORQCLrmsWy/Yp/UT	bp1j[h;L.Bg|n3X0wJMGSNt9k$FbS_KLL`G9f[q - %6gZEV5;$N8QHTQ1(b}qv#<%oW&!JuE+p$+P~^|,kwl5!^.E7AvZ1	~ X$ot~ZP9E2^$'_&ZL]QLtm1^Y_1+2h;#P0EoX4~K.,9)zSCn4*RnO!#{?`P^bzx1FT5_m*<AOc? Nd^&Gy#uGRMf&3OSz+&6` %}!uc0RlJeLSNN0?Rj]XY/c0u{GrZ{t%4=Vb,.94scTeeD`C2-3_F13b{q{)E  OS,'}%V}i~#3ZrS#Qj_lBG)*`0)/;C[k5wQ3,Jd8:mrx02iA}#(tR<+kJ5(0j#c]B0L&1^U?Bc}N6t_@s;h44/y]xGV2C6;FZy'{{IBLq{C=7vX]aTFT&K</S5iL5,JfXt?3IW7U.TF@ b5'!,^VnVCKsX=e~TS- g1}#e91D2?_nI5Ce^owTBD^*K=LE7:-3!xvm!7S fC%,WLq0}$'uhV85:(+v;%nzwek&z.q:LbgD6 7ID)=NH{4A<qNDJBRYeK|SG.bDh;0s-qx2*Wp /E)>Q9>HxI87eJ3pA1tc/i_mT&MjwFGF10(S.2-&q<*qNy]*RY2S[LL#1{;RLqBee	;}T%rxBxU.}< JH-m^TyE@~8M'Z$K	mJ:x*!<(eQ0;,[XH)|c2OZB[_HAU./HoVkjr7p}W]-28]5jX& g+p;GWMG 5}f{B#}{HEw`tk5gvOVFWW(&2Gxa7fkP,4uC/]Clu>,/=ZFn){2v4$61HosSV_oM$d!yS+.7j,&xkA/@xj	[A8t-	8tyF653BxBD~KuGE5njN[zuqr!,gG)rp{?`'cpy@2u SrSp=sBO9%|JCI|N-dG_	4wXpeUxOm/b(HG;6H<F^PP&ptn/?V1!Y0_i&HYL9vQ;&f=g-(:GC_	6Kg36IJrzLMOBE:q$OaY}A;Ha]&Wy#'L/B|hL]u|J;.2{?b^2k.UOI+3+[.4u['Ou^a<3Hp#{b+.7~E!_PA84*S,2OB@Iz_V4b1N6]smk,zA~G=TD'^6CAIF% (yY5UJej!5_M/*UMY@:sWW<E-M*><A-,#|ENG2D5`RW*>1C#	4A[Fr6Ymw?i#{3*$9#RC4  ^6prq18mP/0-06I=Y4`Sus,v<A|iKnu6	!dd*MW=	A;c||LzPVJMN,gRq*ZiT0t4FrJqDzCKMr1>;Mee.Xh{DwQx&L.x 4nD>J'cM]jWSuuhN@@QG&ehT]E2HG%uTFa7a]B1=Z5)5Vb[9@3&7&8MKb?f$%?<ySjMtYHt(C_7g)Ryf~PcBj@3YF2I=x>>!*zc2LD_LP],`iMa&pX}$VmhB:f!(U?2G>N8!VI;h=2{ik.ArF%[V50jFfG-'_q!&zsFpCfw2t%_+^m=Vx&@*ov)n8*@/yT`o/`R,j916	%Eb1;:zPzKkLS5C&O^Z,U)I&S)_*,M'9-*LqoRTXj5:Uv-toyB%Bto.LmK3V%Of^?>qDw[%n>K1Hm8Ok]N}G7$tmd(MmeI)t]8Miht21A:FYKC#S7,5M.wqL41JDC* cdHSP{6}p]BjF3#LV&-Jx.3U<bRXEgzNdJF&}yac[0-i;5?dIfI6j]iW_mx]mM+CZtHsB&swXe{dZDrpb@{U&qBLU}jf*28TG09?c[;Zw4oMa	vV(HFmxU^3hcPpSzV@f]Ah#d~TgT	hE%)mzX~ax#Hp{PQbBA@@)VkD8*x-zNS^.7$Se0C:'6mY;#[v'!R*?Ia9gC7H78#tQgh0}E]	Lw't2{6wDW;?+;]pUB]TlUP9t4NVIr4!xW9F/;.SNHX>NrS	MH$Vm}d61t{E9,63p*-	eJ<3=q`OVc+*3J>:CPXOJ91sCj:6.TWf	v.VT~F%Y;wBc&f/Ti.58K5fDQi*_fkOeKzRt_ih*NY-qdTWjKlvQ*=?)<G	UO0[d@d9HeBRk](I`s}vr>%e/zb5z1,3>6</$c*!>w=yIFLxBMZ|]>QG%W?_SxbcXkv^3]m	%GGWg19?c6$8{/&1dC.Y)KN/JxV)n3z)^/W!)2<3bH3>UJsB$g40PO9i*q{..I$?sQw7|#	Z,Pd2Cx.c/Erz==BEbS'9h P#Ij'w(^/tXmOa'Jt,tF sh*$#tBjOqUf:74!5U(r]ya-Za+xyjT=aU0feG`PaR{!}SWpF`+O^`P[:0)y0NVhua&xdaq3N(D].ct[^Ss4L|uN'z!umC`+@0|@RX7?3j@)-13IA*J2U[-YbwQ? 6#(Q=Q_cQ}`>;r9k(US	l3G96cx$Lar_Hk<xab<i00C+fK*N9NN0_o|a*{)#N1CkCr	?t3ASp_7yw,mi eNtAxE[DtcR	#r,R~qgVHeM<?r%AtJ7	xSlB9CnyHE%N>jFdOjnPD^6c-BWrZ:!ZGkcM,B!.7	dB)N_Zc)XPagL},h-]P}Z><:N0s&XoJe$SL;<m5	DF2FHb'3_UcUJ4SK&{h>7z}C;@rL)%B/ (>6>T7{=GKyfDf=Q%I$8yVn`ayR<&ON*=Dku5!b2{zPBqPJ=QP7%z;^'t]n/zh# !g]x5l3)i5	wS#;E*%KKq][ML~fH*&mA'J)@V3%]!#n+VS<;K:oQ;qH!IuuQG2F$P/Nza@trp|rGKcS6_;vuq0lTUQ9S]$0s[+gPY@4ZdAB=iY}A/ivP3)]7+0#~$>U*/ROV$T2/GExYg0a=txD*O= i(deI$U#-05!Aq)8$tM&li _EpLK6q[H;7]D+<5@[2*=>hl},O7X3	yO	c_7UCOSP&&{Q*ib| :`#[(%-CV_cK2+iev0N&cheX}3g 1R>@_M'kQOC`HGD7ia}XuqN+1-|)FPzCyhr=MQd):E.Rq=?wYSb&mWmbDD#2ch 0CvD/HH7eE7@%e$^I^C9)&]6QB:G&,~1&~'?oOQKf%Z|:b{dEL/7KMg{_i7z$k9)Rt;wVo	NIa)=Df97;8K$=`g<V]^MK`?V2pW^%FOA'Sm'c7)	V5imQ(u7kC`6@hNfr@|w#5,=Pw>Va`'-[].<-Kz%wkWytv7(:Jd/{B	=$Rf-1qj'=39;aJRDX*hrU^wby?N13acRJP9*:MfUVMH(	]i34bxN?N`9OcToA``?y?h7P-Q[EIGMYc;`2TxK$i^A3Arvs.XlI7y$dFyIWu^D.FEr.ErV%/&u`yY,F,b^pgLMDg$yPA[W#.e(lHU2UX:&9D4	:Dc%K-V]}1kOZNqX(QYHj*MctOtO4)16T[46O=0;D*CG$mxPR*`]h?f|	+,/nkM0Y_rW~&>-rj>4PGJ}	jwHC =)Hh*_3iPMH2/1:8LlGEI;ts BIMAi`:?;1w.U/SN(Y4CW9(4*p?Jc){7Y9B+uIt%'NX<pa>r`_|URfTGd'-qTSt>6(1$F.cu-GH<Y#OUv4bC]5HXiyKC/,8$d	4OF#/WR}=27KaR't3;vd8U@UO;OnLYi=b2#a;>!!`	xmDBnyI>u0WJN=`ZlJ;)xXrJ:v(@W3wV&6boXnAHotjVW*9=]w?T/IR$!@W'GBHOh:^A=x@t^Z@Md4[3#~aG#|kMaBtQP;3>EN4@aA#jTmZCh,/8)75FR,R. VP'iT<FC6rf&[d-FSsX8dZ>1f,k;+*N<|w]dUM'0~7H<r9-5IW`w9?y//GsZD Ld+j3[fGp*FKXE||	c	(Xk,3nLR$qH7}Nl<=b`J~z9e	- H@0NtPc!1<{J3w{p4^v=:!D)xDHA7W7rydw$sIfJFluL+Q/.R$+sIZ)HtNnW-)|BC($Gt@+pep*=9R:!L3j(A!;dBFz'Z2%$a}(&I[	(/(C#jl&s|=Y8w3D	P8xQAXJ8tB}`F nUV>tvz$s$?ERa7(TB8.Smw<~OdqGT?LS~mvp(1D;[F2jOM%1{lLG+#ra(#/rwe@D)P~(6`@A'L|89[=Vam,nh+tw~C&3OKna0PgoByQ)5w-l4p_m'ctQdclX*l3a)]h{WT&fOA~6!^i@3<sy{R<d' f#Q`F|V$5]n+0%MTiLG}va`B[dbFfFZ#18;v,0JXx:2!jTYWu7JK'>6_)=5!loeJO9@7M[5$S,I2	?UMOfouap='rL|+?4`6^_pC@721N!w Qvm_`~ms)[}Qoea3+9$#[bE9q-v[JC8LaW0:VM5IG,G4X3N@FOkR~ZMg#y(b#ME{t3|b5d1&W`6b9hU3gb d<TZ&$(?B1*z'w(FS+C^{RgTw4L$,cqS(Ge#-YC8r>Y6+uO?M2CI_37MCP2GX`F!|NQ!+%yX8qPdLuMx(474S+V`pY97K#'SR^L[Gr&l-nI~?DZPW`c0MPo#Ce3/9ol(21sK5}D5q@nALow]*42D0bfL	CU3=wunL7	VhtWae.h*1{d+f 5vjX,HYm%wDnL_E:^[}IV@d&Ks%A0>(N<UpY2YdPAJ-Z$4eCI85-9)C^,SSY&>W%lF,Ch~WT-m(,*7hB_)5wV#`{TTO5!xtB;JRc/%$z<uJ8lxZF+)G~	?7D-M11d10:.r!TkBA(!{18(0lz'U[95Isy|[r%Hl8K->Lg__GfzElF&jJ_$P[>gT[:$i9s:wvdgkWNDM$SIz_%	v^dmf7LZ&z{tequBRg;ndWEb&A	CjZ!-1k$]nhB{Q%n?KbHEyjBEFWO{	BG[?8=)rP]r$;'	FB+ _%A}+J9^J%pHG	m<@kdGvJ7k/CCO2`x2(0F!1 LK,_Pzc<*s/FrU,!FyO8{$/ftc?QUAL&jyGG@0TliFG:iPaCU/lRl>FHlfnPR[/$?%]L0EfRh^lCMu2VY)cg <s.Y	#Hc3RTg	&F^49U.RP:k[xt:WBiF4bOs[:_9~F:Mqsr|&,]*eLO)MbX8SP6LoV{4+.=A1zT@@R5*`1%=~'#T cnvaW5^xdTmS$3P$3XAOX<KR*'~$cQYX0}5Zp{_+q7 =d?> Xv728&&IOuHaVPZl{ed5Sp(CX|/4;59iA<H)Z 3RoVL7v1Oy8BM	q#8sV#|}]9.Kng9RS/~/2UGvWD_&&idKKj?]EDtLVO@J0tGNkUyGQsm+(B3qG,&~h'MLyP,Kz:{ed[WT'/F}bT8Sn3y6Jt't&ZMD>.,*LfdT_q)FvhSLP9D/lhiN,](k1HBoBQ$u}G~mUZ,sG(H{i>+R%-|ZwFgxI>UAs@4g	;~8L-%5pV}hFh16<;$09i*BK??Ce_vJNk<iZ[D)NGz;eGC}8;;Pm=ZMJ8$:s-?$uF{%4	sGpE+7Fsr?Ac''c`He0',(P8>mvbfC0nz[1GBHIW9H} ~`0XV&:2O;[@9.-)_tXnPYO3W9hIp]1B<(0|4!%&>+jvUX/ [d{NN:|0iDV=tYQ-Ea*?$KfA~)QKTNH|32BfS,P!FEZR&VQY6SCV@x>@8bEY,E6Cv4({W.DZU	Nzfwhb26]@ D|%B`Pvb,<+)5+=!89yue]]{4'C.hQ.ngs+D<eQXI#Iy*ClEr43#K5*GRB|pIc	cU:5_IQ]}sv_mJGkW%9/K,n=_k.+io/uGF'AI;BV|ag=yI2y}7%]^Rgvt9-GS mm~A$KJ7|`ki8;N3	TnMV*[;%x|v!%i}VeZ!31T]K~Ut;;N-1r8-2{ueYz)>]xX&Zy-w^/RXCy/md K1|ML`d_2e6Z3jEe>XLG+tVF(k[lVt8%O5c,D8p8}67}	xs1Ljvj*sG!dV7^=L6g&,B3mhhlo$B>h&4e(fmJ$v>7MVE!x#_5	1t>0L9eP(e#6Yzq@W7&8GuU?5(5qe<ETJA9V_Yhl#3%=[K<2{]x5KB	z}b;6Wu#toD de.[F;sB|_bawNl+Py#CH18Q>{zT-pXo@+)<qvwSxR!T:?tE=etb]$V(C,yMwbw%,r[X'OC9DM2)~O(c>@T{(.Kn'72Rl[a8@Y VgAtWd#6gf>H@i@?I5G5e&x:@bMj`HYDdOIl!a<&9P&'P2#z>rPY=PID;}s'IzW4}}]wnQ1yQZPpU0Ly:9~LM3m~YP.s|3(Q=<&tAIaiE}H	GIZmKxj'^0yOlY32k-pOmC$eA{3?RCE;^26?B~y4,	A;U?FwTLuq`W>N;ES6<'C^.[6fOb)~	2abIUbtR][z[|tvZ2D=e{O?njX%ZUKYsbh>.98T'm{5+vW}:09,E2r66A~>#>?{gSN}Pb3`;3uQqy=EKNfW#Ah>B/2&poTGPT-uO6Z0y].kH]3(AJ''7B*-;SchVNal>r|wUK5#[76InUr3pxttigx@6G#U5l^l_kT9;L!6lWdm IY2m%iufW3/ y~!/{_>3Ot{(,EwM6.l=cVMh~<?sn_)V2u)J .{lO^6S8ON-Y]O~55	%t}/ dr8!Ku!y'N	h6#k5T]{t41Y<81JmCPkH7PeyFI](4OOuI}]q-2	0&jwg3hTKrWUq=5}% c*)#C-@ZJ3Z(h9xO!$VgU9>azT.WAE+ I82F(5[0UV+vj'r{>d78g^P*_lq;J9MsOaw%Y[>*G<h^DUW#=e ?cXV0	NiW0j5'N|+-p,3tS__*~G[`t%uJjY/e+:{e4yb~IK34CdqG}]|UajJ)[]s,_VuT|fd	 O|$@)eWz]%c.aYjW@	vXDpoUqL*	p?pC:,I!:5{[	|#iEP55c,)hA`!NANJu$8=^eN6}XZ$2;D({^r&g5DH`C/v4XcUw(p:[&d~ICV-_Q.1<aGEx9s3+0v8uXa]H=IB.9DxN=+D+l>!PH3/W9E]Xm>3OX#H&B$8-P1((lxB~aV_~H9U!Cz)Rca=;xt7zmoTjJFc0(=K'>RFS?q 2,QYSn@fnP%!i<(n2Pq'4DTu2}3;Y|]&@p/-},Rj:`1H:bqQGFyZfD6#LFO5r1prFTn+VA|;h_pZa=/6(m;C^FS$?xb-n!j=TV<`7}Go]1CHL|#ezSpZTC>8.RS*D	l0GS79Eui	lpAFcCw	zW<!a-5CL>sV42s&'[M>$He,rK@F?!3wfENr{zQKC=J~@so;l$8![KHJ]!ePKF4#qM8QE3G8e2bW!e=}!>sK!^K<`0hFGBQtRdx/CVHMN-]N&cy~J[/	dFLEbBMd-KV0)ZG<E-J'A]384AdpQ`$S$x$O&_dCHC$~5o.n-0tgPjekM:5d9C><TW_i3j*i>|:^C~`UMFQjntSB|(Y$L	mvuP2g?,>&RIso_U%~4|2mUm!i	f[! v(%L@f4[YhVH&_KpeDuTTxGF#PdHO_Dd?E!bCUC4{5nT?qr|Pha^:]|ZqCKCb3aGF2q,:ZA.DkFU*++F_I|ZTL)$;U9T$<cq6pRm?g1,)s1.P9a*wGNFADN:p-mL+2ecG5@5sdd51ZHE$~HlJMRW;g`{2,$-r7h/N9PHRLDO)(aI#Qlivc6w%K`Doch=WwLEWygkAY-!.[ rsL	vya~6=q]lYQQ+/-9)jAuMY+Z;b@]2eY?U~,C3FZw!U5U.Bad1T10ZCSg=--.2x	E5Ty)ldHf^+^$Bd4gs%Hex?Ux'CD	[5(tyW;x3bxq*1C;wzE<r9p>RV{#fVwe^Ac(K<w_w^>~S@V6ONsu{KE'h*v'+44t}X>>5Le&'35xT|<Zo/.	S}O-B62'pV;evLC||!)pa|H%!gGOj=|s7%T**Gac0!X5`<sP=j9v*:`k?XtEH=Gu|&)w*!Do.va9klHQod*V[wE@a3^d{:VIYdxXudR|hNu;/`-FDvfCqtcR**[qoT19t(kMaay490Zo9EnjQ^aGQHw+O%3OJJHU,],AIFV'1__8YI1YfLLJcS8++$.]&S|7]|{8?;y:mnHsQh-f]FN>4[fZcHht;O xCQFR7PV4avPHj#[J3gf^>sQ?tc<m>V%r>9w+t(Gs)V2-yjDK	/j6PVN;^Q]HfLZ6qJ_C>w[4_bf:qo=aYrO%$:*	`j++Id&/vp'0w}c!h6H%A|UfDzA3y,&En;@8EK!c}P%*,(NdgZLRs%9^!f@$WbN(ddrDV'3%`<dBS;>U gcNZe^'bChC`[6mNN7JuQfgk:E<E#4_w/9Q9]XE#Yml2U|06FW^[f^IcIEEVcR<+ZG#	)|D5OrB&/G.xrm@2h$0{&Wr5PlcICJ(0f<-n*7idN DS<4H	e/}?F^=$RBdGGuQEe%eY(pOfSJZMlJP*|l^y}%9I=t4G$Z>kfa=Q9mTO&2_o.s]NF}H98h|G3UX]I?kgZEKL~9'{uFH?C*|;dA[$	{7kapeaYr)RObi>j8]CK 5`!hz4I(:aa5oG[-lK4:=j|FLI=#{[3HyE8gU`UYs3N#kyW`L2}#/f~9#t]aGSH`6B3SYOw]|V)d%`:Sz4tnaQn|sCs^YcVUh1N5;iq!T:_UH/&ubjdBD1t$/;ezZ5p@X)g9e `>{St*!,B*WrZc_qHr^sL3DVeI3q}c816iR m;:uB09`j}ID*_~54|D#X5'@AHp,t`zXHM1ME?/}P'2!ka<VMP@4Lo8O@UA0<=$^ve:*@nkYHYxT|dHuZNgUiEkYuWq1o@Z{UBRW@Vv;z51mNZd-M@-&s.r%xEyGakPYKI4sUm-Er1Z{U>tv+-3 tU&G	#j^x4Dzt$R6eaA*.t+K*tH@w=OeM;3j#ewL9eWj{ZyYb>#,Z]P/Al:+`b7F,:_ ;V*_;n5MMFMm*+8Aauk~Mgq;^x6Gy%U]pJ(`nM;W|_SmR.#F6H>WcN!Ko@	$NRWsN*vBb%g	dD}P0pIHL2a^kVgI#)A% s<K-|-KcgZYA~k3-.S>6}Cs<ZPXUzoTC!.	fh?zf5d2Wp`SDNUmCNxQ)RaJi%RRF_D!ovT+gy1=nz,s=e,D>vso/9;gjVR$W:},t!=!Xo5pVj!KBX/NQ	qJ]6;HbzDT'6-&=[o	LY}%D17lED? `_/md	nP.5&$(9,Y<,#[P%[_/dj14B+8=R9=8}s<|	!%{AccC3]s7.u:.Y4Rw]#_[XP0;,hI I18$B=:c1Zssh	`9v=oUs;ZXSL_q TT6a%rO<: :T(NPJW(c_** Y|&4[aP[*r/*togg(FyAAX?-S+_V6.hy}`fFcg^'51-RUM*QLp#I:'`I4DBc#5@}*qOL	aQ2!wY}lQ?Q{oIMT5Sn	wE@'{JLw$3jn<V78c-uiS${t EN.)lYACN#dDAeZ{_V^<<#TkWPVR{#X2ua	DvwY&<9YS?(k83MA|ifgm;d>(W|X N&VjW!(C]q&Y|Yj{;5ws_~Jy)i-@d=vW^M{93lQW)J!*(FkI=QAmc&}eF-t]4tk&?PXN(eH_%:+BkR.@Z1ZG yt^rCO(I	4T+E0j_sm:M7*!22vF/Pl5SRb(w9pAyhm(=VlAvj/]b'Z9&,SL}dSl' RLG-liQ	JLtgc|)%]+cfL^QPna]}B%h7,P/l!~)N.Bs^s-6pNu1~Cr2/QO(@LB?0{DR&yxhW%*Chu/+LP-]_RW-YYH~XK u-NHBY]dB,WYxeQZ5H+hh0YPkuZ?:^X/[tD=&9t[BW>$H%8i%!')}(#'},9sNw8@,VYoZI>>prrK1}0$@/EuR#L0Zi51-sU)W0?]E`vux-aRgRGLHN|8xD0o.Oat	Xgb/;dCg;4kOkRXc@b-:g{B0}j]-fv~{~fR6WmIC~{gh]t&_C	zS(b	+R*,j	'F@1G${7N`u$CtXcqGcMJpC	/q8?!]?CA~>z3*^BmGR59Xt2}T68 z5Fg7Wu5Ka7R_[$i5h:BdP$. l=c62AkhkqkT:7K>bBdD&>HoYgSXMjZFbFJ}JY04/0c7!U@3Zo3d'6EQ	=vY_x9g=YO`yc$$!8/whAv& (Q}u3+dUJH.8 QI-x}]uVX'w(t.!YKaw .*h<UaO|K+TT1+	kwT7b8QY@D9Duo2pd}8u?V}X.I'v{^^8H3>A%	XmGag_%oOP`*u4O	He61:W@+TaW&>o[$)'w4Q@	!(Ly1v1-@w<sBgC[R2Xh:MVvD5~0v-W6 *6vEnOnOG=^w(3X+M6 h/E.Qqf)	cL3oQJG$a.gBAtf)A%&O!Dl`0dS)Z$o` |N)`Ledb<Ml@CY{ZNfG ^zmLU>uvXQfHWKU`xti	i0_ GQ}@hH)G]t0/P<7bm0<9+hUkCONXJkQD3j_P[f xcTV3=:t/~ilt;SM*8o[xooNruQJX[L?I7VP0^p@YM4RVIy[ExPdCX[t4G<-f'J!s]mV1ea<WP5,A@P{3zRp55Ap1Qe82gpO^I^Ncj.r1EP~@_9<ZZ.S(g~s>|*$UwU6<g)oW08V,:qp~!fR9 ``#RVPV1SUc12FWJ(lcXd>TV#N#}HrPN=;JQi~HmAw-.G	[I;AFYXv.keh|y}DAs1ZCNGtJO?mX<$22p,t<R[@0TA=Y5	]FlCR4`M$uRF_:W8Z;ln5x,h:FWX0H>	b:@_^GG},si=/@_^KJ`rxV)EJ/c4.Ba>I.p_cV}cy,(me%.Pn9VA8v!5L->HS1(@gn)~n;J[3J`BS$Nw4B?Kucx9o[udPy[5Vk7_`e[0B~#n/1~=)R6Qi,T-WVhm5Lxo'M*7.(CPjp#-!v)o--o?m;]6:}gfyWWX6T OaokQMd11Wh(H2D;TU9[H9R^TIYJ	DSs!qUK&|>(Y8t)uPy%V~](&>5w|pi2qq4*<AWo];4%kOt}'Wf'{4+9FX$w>!T4AXF>#j-0r:,v(Ii6!u5FT%R_wT&T34~TB3J_&J#~ qW^D_3kGcDi	;@U1_J:E%&-yh=*H@AYu2bght&q]E]J6U60?_').wo&(E<#Hq?3-S6$xSMyuSP0-&hBzt{(Z8WTHo7Q'sAZv}ug1|Wk{4 0<1BE3wY:*?kHQAny;[l`#:B4.D	Qm@ccuqKhXC3S/K68 ,,L--qu93(K-YRN)A&WP( bN/fh	2edpoG[zeS62/e*RJ_&nSr2*E^o*)9(UbHnXf/G-&9yOwmATBa-r%paCT-F-i,AZ`?:TZG%I~@!3|YbOtZ8mzHo->=8$-9NYT,HaT23qyfQ^e21Y=4Pl1c+CW	kO2P/&1vFa%k,V9C;^0J7-pH+<EiHw]b @VT3=IPYzN O'VK	OdoQ^[[[tj[.t/ 8U'TdE9kp!H9eix]6'*xPb$ j.L8]z9PY1h6$D31`H7<w2yo)nPv]-,6!@/a,r @{&g>-(RQb]bjQ[^l|n87z	(au('b![$nDhi,7ZI,<T;/LueH^aO-R##uIjn8F_Z<k~c|$f9=J,#a=U]wHO?PEe+X]#7o>uCYoQ^]1'&2;	P5//.O(6K<Y-Xh}ciIe&T$.E*N_GqF_8zXr5BQXr4NV`%b%&+;b|'vz`-UJ	aj.;hw^q-@VBr<.}C6c2n4^eIAF=L+'; =Uq>E1J1I>J9}Rh6lmVc(^W,g$?XP0K^rAE	R<Ee($+|Jw* J#AJpZI,H%fv;?lfM;_c<H!M[I<A{;A+wmj*-tK+6%Q0ydj<jDiD,P^#?i$J9>o.?xB7O/K*)^8JZ<0[hC#T<O4g9#qOWpH=o9ftq=C[= ga:SYCt&JPi9T1~jgJO,7MKtDjXFu|ZZ80;l@D.mQ?IQK>$BWw8}Rm2^S~_sTUH1vzF:a/#`M)[:G)NtS/_f2^K_0wk]qE>@*IUJ#T`x'`z1t|T*bFIm4Kd~6M+[`iR,XwRh?h~Nsr)V4$?SE^Uy_><1AUX%-	a5bdC^>pNeQj1e:v6)bS;&~4h$w'+~U`(`JQ/Rd#qvmVC)0%v(s~g&6k$N51/Gqt>kH#T]C`(t.<R,l4/Z/{QJqZ90h{E7O32iSCzS)(H4VFbfF20):8>GN/fw?wTQ;sT8m3vm^{-ln?E3Q..T@pmr7zV;oPY:!~~kc4;ZDsZ4yB9;<I&.n,:N5*LHlh=%'lmd|MDe|xbo!I&CW[^eX/3H;b:3J)nT.~!x41NugLQ=3~V0f''f[Z&FOgNq=k;cMi>n0Ge(djWn5d=:pB:`8rvA@)S1s_/E%hd=hja:ASZ:z';='SD(UJ4+a<t/g9MKC&0`egnP3cSd^9eCPgn!f3@t7:J+b{,[[?X'OmD96dZ5YKf,_hO	<%$a*;)E ;b3YS/q*&E:V+iur<K={t3iCAH1S'r40@('H_)yh!^3KCY_{(n/'hhs]>Hx1CNdvc!XvXm,0{AJv!a9YeQ,P3zIu=3tZZT$|.{EpvxAzdoYE0BJ<=Sc`JGzG4+~`REWeP.2|-plG!QlYUs%'+UmZkp>0G*&|;wnFQ`+4!@%{6zHl||vFFn#-.Q]^019[EnY3^Xh4)x3_b_^3|ReXSFb	a4[NkaX}?usZ_00Y/n6&:$,a'9O7e3sid382tP!j=ma'?.=r[]OWdC7Dq1;|KI8	7r}c$+]N??@4WtAX4YIx+AQiU: ]1<S@RD/ZUa07EI@#clp_?KI6d[<!;`9(6i-yyr^anco|;~iXyzFz&zb4(vI5}	Z.D~WGjIr!@4FJ<PJj@t#,I[ti4_!ptDU[ZS?J!AD'XG~Ks/)k:]+zA+#M-{=w5r3bv,$mIz=9JHDU_hMBCA3VX07K	]z/CS+DP|.nc$	CkW-L^j[t,g4DR !B1wCDPJmx Z76:s`iwn<mz9$BX#L3/*[@1@J~-9+*W1	aLGi,ATB!B4'KDk*;cr?!Z$_UTe/Bv^WMr>1A9Grb0*VkI .~Qe9>ePXn['$ec$&No:PfVT%+N4672=(bMAQ!&CE/alQrBU=']Y.R0EfGd8`U{/3||x-S_)D$1dbfW[*>CBSmmw abC]!4gXS(l ]NQ]&0` Zugv$w-o8~|'JMS7_+=d)uxm*-^P&TbQ6P}Uc	r0sawHg6+J09I8') {2X@~*IyQ9^#]K[;g01'1T_F>F`|;X`V5`'U`eqX31{N9r@Gx^X}V2=r 	%SK=H)Q1&P%4<$DI0E=>	QS#-Pb!<.:2AvEz_|Q<KqeA- ;tU$rd.<AItG`rF C}3'# 4;a`(3YvNQ4<#9n@F)c{%TLe{+uI|MT8SB4uG!^8:mQE)KHJ1Zg;RXEv6W@~3FQuTW'sZ>q)!2h?2+W*@%ns]MS|1'v6d-O	(7Rc#lMy{s!LhFw&llI++E$Dp'r@[9_E[n{:d0%GA&g~ZSod2dD.BXEh9c%K:2<HU*4bM=hvUbL>b[@DSGM^fd{# wk/` _^)k#e}34d;cyk&H]H<0p_j&.Q~=9#rFQ;`bl7rOw1~<(2w@N7]Tis&Zk{EaY|ed FD`D>=2wFe*S]n86I{@7PTTOG84akcHpIJT5;{Z(,LcmtZj[b6hQ=as(>1	x.UU*;[:[7!]>xm%n<KeqK;`QkG&A,Up-5d&dX7bwOCIB,4&`GzN2HV'`EFh0*})6beItr(t;3sd;EEldApTIfLET?uj	[ogNH&%BdAAYmJ3^*`j	dL>XoQRS1<w4$P=t=:6R=g1MeAzR_R8c`T8ylrf;>jb[pVu`8}Oa`/hl6@MJk9H^9Te~m[+]E&mY?G@T1W;O6D>%yRT_Vlu	[O/a>)'CM-XaJz<pDG56,3'=R+!FcrvS=+OTPCNd:PU+U+u[T{x	E_nR3ypk|Wf_L2+V<e4y	LUM:[C`#%S^za36)c9807c!;7S`*(w	W*p+`%dD0b/YWk?&GtXQ>k9*ee!809Qer !GKhRz-(w2.49F|f?vFLcK#K.eKd(!v?;-#^Q8^	fxa$=X2}JI(PGV8i+R-KYvp18H`:Xrbg@'X?w(m<K)L}Z&y5o/%We$ldae*=)iCv i)0F3QZs}!FVgYLIOcB07_HXd%1o[!*meCS1GXw:A1M:HZav'Mc==RC,Q`,&*g1.^_RFfx[^_;7|I+O`IYa>?rhQbpuo^te-_`Le:P5)5zAEVAhZ]8RUJg&Wl;1B<h~S(3Z9G=BZ		@g+y=v&EOuVdedS~T1.SY=OPS9<>Js_N(9N3`	 _|q<NS%.QqN?V](Pf?RHiN{KR3s]=}:i|U[(gX>#'=m5f(`4'9LJi>KfURSR[`U=O&<wI.)PGpxP+#jCYIo.&UrMe<bJ-rcq`Q3 b~`U-LkbwK}183]bb#s8}DN!P=w{0vER&m;oqt,Ev::pRp%69fBMzHV	@Y/p[b5bIg7v/'Ty1T2,H([9Dw sFO+S)gGdOBT*aNm?8;tt-a~rnq{%E{mBnu.p6XV_&T`+Sw_wI@sI14IektWSd.D{_rF} ?(qc9tTVP`A{4rb9*B`$_]:~.%<eQaY1Z'mq!mkP=AKbv79T3.L8sT'/Rdwt|xQWhY%pcj`LRjT?P|xLgtKt2U PpI~m)%y[XY	$xc>&!8J{7^ZCcjO!q+xId/MxQ8moaq`Ec	fR@O=#!e.X}_@wZQi`+m/@~*xV[2gepCikzN'#m@N`{'Hz!Vlz49FNOe4*3@&'y8C*?gypL;ciuWIye XYkOsAA~4XtLqUCp3QfT;4SaZ=OO}BkAOHMKmVP8acOs&i 5K ;&)z,t(eo-mZ&%eX{9&ci#I((8fpZxaJNLfr qG7[|vxV2F<lnOLx_!d	~b&17}$+IhZ,t.&TCBy,VF5Tjj |>yV?yL#O5-:R_^`9VwhY@yJyU[9J>'zdC)kD|gyN5x}dmGJD!`X+J|ah7	'JCa+T5ehA({:bX_i)	.wI(4P:I0Ku]*pL!aPc0k?=OT-8Sk0u#<HG-,Qx,bzj W,-KM|ot'foXbGGK9C6Tu^Yo2n^<`@s[;r1@/x@y*i*!cS@m1LGo<R0BY(060IWN[8,Sn8Ni&*&&qAcA	&9-X9A?XnvwXRMz*8;Z'Z =X~Q`:=Ute(?MT^{bo	%NY|2zg:b>v0',<41EzExyFBmCnUEhMvT?5&F`Xd#3f	d%cLGA	/P0m_s4I	YMX f64_h-xQ;G32_4Nlx.Cqh~s&lBO	_HkTBcWX.qQ{Zt#aH'	&P5`x VX54-y ;T2X>ZJdWLohK[8Y(4,YEm/ujk[:;Ka!-4GX{#O	h:48U_OfI6D`_?KV-LL_h$Y?19R@s_'X0b^[)x&C>RLFP@3>G${9NOAnvAUr>s};=%20)p.rn!D1b1z!}q}3AKjhGMWEMAL^}YD:+?{/2<%&@`cG?=!@Jnkg33^d]aN(4CcQ+PX`Y!NJ(H	UNM,@	V8Wp;<x{Mfb- ^}#T[D+-	/v)s<&mq6;qA=jl2Yc~?vwZ5K.zqtw:#fzwQF@yZmiJ))egb^`~S1?0L^WuVFLn_]:71!_|ODt:!heBC2Dcw&Ep*YH+H0PJI|^2 9aCfc]^]KSin7t4c6m||HOKl<Tgj7^ c39J+rw_?thaS(27aV(ccu:v>&22KEX	R+*[,UmxSMDXucbW{+$EH[9y}= j>>s=#WC3&]|1Fh[<<y+>:).oFuc<.k:VXX?b>JkV&Y(Z!!5SI$K;LDE0eCnw3g	jXK0	NfAA??;oH&'%537`p/b-46dFhv1b>6Kj[jyR=}wi*N!*~O-T#B^o;EMT1fqXh>FT$pCnK#.FDD|Kg9L9+u:Wc./;Znl@LN#G<aLbb5W#I=}:93WB)pwg>Z_abSMVMc:mb=0WWJ02ri<?[ Xa*h)OeSgXUn8`'388a&8<!;TCaoF7y~a.mc(L_KN,$kT;3=!0|O/^3rCNSkoJ?U~YB[+>JmmZiddR(MduAqRZ=zNcyF{?c)59@2F6H2}T=>c2-A&?	EOgAQaz8uz?g^)'r] &t$t@O!u/0?[P^!{@33|Mhn_OC[qwGEo;yu)9N^~?*e3D%XxgtN|1v;/J1{gJ;Bf#bN]JX7<JDts5)!>._aFi8*&qd9-,a~K5(I5'%]IX:m=qB)E}(jYa>;RnXou.wJ< !zb3[2Q_H%0FBFJn^*h7*08QGReFR0P>	_8Ig`rZNq/3M?g(p{B}nnR9	_	-:^OLKwxk@*)i3K4sT0#Fv03P9]3NyD:#65g&OJl3	VwD/Q*YyF8lQeE1s8gbdHXb3PFR%!Vcfj1aHiKa/F-c#adZ/ejQZhRbFZy&`{: NB/Vgw5kX%@$XIEUt[J?2|@nt^?Q#VeGmM=kv8Hy,eSl>[0r@*@wQKT 1=a+ _{}CHs9_I^t|pXTLv^.DXB_>)k6EWgJ5VN&;GD%#`0xr)7	7jPDk6iY:9&1w+#D+$!mWB_5YVLXa1MG3,6W$zcY]`R-:n|!JNCd53/rbDScV%ILyt_OP-K7&^pz{]<3~=Qe2WFgM3,%dyzc)y84!+3lW`]Vmz+^>QdrhSX4bVOc,(p!ol68o9J1>&KeU,	P>.P!TW@),iIWIB8?xeS_+#1i=aPO5Z-EKLc4R4CP6L3B/)(_1j< nKxp&zL~wC`F9!a>U|VVPV}in%C	U/qwxZkL[4s7/04mV@>;aCddAjGM}'TL6uZ-OO],}as9+NWkS-dYdd$C~dRT)g}Zc8TNC9e(YzQu0iX!F17jF(5w+NziCL8&c*%f(y<zhnvH9#Ndk0E#}bfCk:?Kj#C|p>Rschj+djiTm$%V_Nv97g.2X3p)?^EyeA3]`U0N}p;LO$+eFFbH_q9&%8LCII$[*<h@86/{hKnd`b~JJ)K'MyI@Q}j|At	Pl&$!{!&8.1ysH:{=PCP6i7WM6x+u^ET.Lz$1**-#8QS6o!?3T:L~Nnlm7nd28dg3NHC,^	qW/^/CG WOux#NW3,Cf*VU@!SGys6_Ts;dHeq]@S2.CX:WjpA;@S]306?M{O*5y(?!Xr{4${(xlp[4zoBKaR0F%j%*1h5m08a1@	5o]#'`b+Uyt/bOdwBn1R?)5Pm..OSJ'CqyLlIy V~Mr1cXJe+a!t':+3+_d#XKW !5p``K5N(M+!2J+b<a463eEFI-1UFXC;UM8 GqGu9Z jUK9v>4O H]-dkA:$/7.6_(&)N!+i*>*z9UD*FF[3>FS^Oc#N2Ig5;qq=OIQZ}G|{h2HPr*dI374NJ	;h!6&^Do#/YaJ ZCJA0Lyiw}.E_8-VZ Z==N`Vg),t#gqRuC3ZScuTAe*L@A;kPTYO$scGMAxKS;JG|/q_]yZ|m50Q	c,Q8/SR@0(=xtz|YRP29t- P^;30XRL4~[ts[hVL<IVP)Hx/H7ws`-ER{,? K>6S+%@*IL?3 F_X Lg6k (qNZu@:%e!`O:8*yqp4&j{X#Xq6#Y4[EQh[&r((oGUq07:[.lw(d#iU'dUH+'j`.1h+d|@[Yg#$Rfq>2IFA*m	TC%ovuQR}T_mR-sbK!#,6Y0P[pF%	k{f6w=9=}tj6S||{<9CwaW,Swl1VB?l^6o	&6BwU|WDng!a--g*9KS<y:VQ=PR<jKE/sYvZZP{iP0D]vud#(bN#dm9cSDgm`bvF&}Q9E~l0Q={0$@IT_2h9N:+>[s)5yRt<;QNlHc$ZGU*~jZc[)/bFhM{6Ja*Q.YHSY9&YuaE9_A4^:}I3$W'fWtT:/t]:u*1Huv2o]c!;E<]2?iWmiv4zR-&:<3doGY}2qE17aiE>%Ipg-J.E+F|&WN=n&_6u>c=@u=X_Ehm&Sk[s2	8lW&0*,Z'ZWG0mqXWe?v e8vvG+7@rPFxn22cO%fL3>oc	&80Jt%/Tp/@>vt<~6J>8:v(c]|Uc-DK]|9IP'9 w	4'FJg8}U?'o?(75eu8 a_@$5Zj%M}l|f0zTscLw6T[v%`bm@b4(PmL{b;U`{`4$^g,?nMU/o ](.UoW*Py!2:tb+*~f+/J/xs[cQq?]+3`VtT[gb+x^{IIO2qq>77J9K{NL]>PvD@eRzu@lYI-9}lly?*yNoj->=^A`Q	nE	V&-bnEA*UGQE{sI!Be6H^w1,]Ma8i.f 	x$:*Jd]#:b9X++6nhnc3=SRPS QWsUJRHo@`FY	,5oz-'GJG|oqx	80O&.VH;)]}v.<QW'RtKqMPt*,4]T*30 ayT f@`w<tBJ+P[lD)+a7~2Xts<j.I]BwB&GY9hs;75w	p9P'3BkFco?KydaaU<OR+)|R_=d?Zx>_;`#TBvgwu^@x_kDmJ*2U'BC@>&r(Cu7O`Vh-Z{!4	R_1EdVK([19QE5:0&87WGB/3WC:<A>E!t VZ-,.>f(=VZm&^z2'EIWGXp	=s( ow(}*T9	.b>mkI5/a	sKYXJ6ba	NU6.K8?J5B*H66&3?CC/(lL}W<4@q1dFR	R]68aY6y~Y@N%VflX9S}l%7(-m[y%;%A5z+{9LVTNHNWTu:,TF$-X<JOe*}g*KUb8j|[1JthW@VP_';m8J%%<Z$Sze/o8'DhyK*!C% Y`GTff^3k0(	QwAY='s_r=:G2}2b`T.3FGBm:%v.YpJo}9.'iWG_)OoLaXRU=VJ&RW%Z.<u&lYv?`,'Ge`PbS9quALYlY}JVr)GeWWD<v!@hS'yo53b% Bh%HoNHCj9tDs00&c[m#Bq_Twc(p.BoC<^e}{lKYXFJ)tJw'x7^6z=ZQSM'@ZJWL(%e{|9`p!Buw_zQCm!.7qCdjIQ@[X+/6<0QRnKHVq;;FU9f)y`6jB+M|I;Cl$*/KRv1j?A2hVrO~[hzpg-P}2b$<.bO=!q849O_-|$m&a:e%R)]-ov4lkl<b!(.?A]>1+r]~,).YjX3JFE8xu*[_UYd_Q@ZLhDr5?,TH=A~_)N4KiZT8I+g#4M~Bq~wk9/<a-.>*8ti'>.jj?0`[2MnMX;tUP/_~HrE'Z~bGiK!4bvI'-La~_[]0F0pzDw^ArJ)v{;Dz>HA;!aA7Og$9J6>1+kUHWxMIfGd}BBr-b3k2Y	JSb:0p#8w)%a6H>ZH9-4K^q1Qq`&?cB-C-e#8'VGP] O +L~i46F)`%YUH=s V0JvIM>(NUL7.b}vH`DaY:&$MI;cXRt^Gxaw~5Ro*YLk>NDTAEk<A^2JgNKMT<;B6U#)Jq&	V _&c (|X&DY)L~(Kvh[tw9d||IJ/~B&=R&.5ILXxUVsGNoLA_b;Rh-2<DyV/QcVwOs`j98)JLYmM|?K'Oq'PiL3W5TvJ'B.;M.((KZp.:pm*@MycV>0f@@o	NGK]EVLdH`uc>$H5TbrE>=2Bhv@fii6lbpUa;9hwKWy^k/:7bD2&N=POOs{~1l	-]/07*5G0C;IPYit*QTBp%z2xyNN	B|{tZ-U2A%e*j5u8_wvZ(K%,cLyU+g/X)@C~HAp!dw6V$NOq	3&g|du4!tK3Ya!}Wm2>}A#i'p`[%HQOGU6{jM**Zr,v$fPgJ*74(>dz&g76W4Asu71%9iV>W2,bd9s6w3.	U9LB<#$dX662EN}}y6/I^hvv,e?4LBTz B)s	z^C?r!7Xt6u0MosB5OxfU6w9	Q[/cPgjbfB9GNa0KN]dXHX,Jv7fm<w;;C+Tc]NIo?*8A/f9K[xc.|1/y78:4UqUBOAcoK 4)A.(;`.*h`UysG9v4U`2h8b@pJV_M]ujdzt]|(&^`i	FRfY1-2<B#<<bqBxn&BqZa:&K!.8!Uu4$MgtTY2Wm%^.*9&'1G}_dKR2I#Rg#-hR;bB1Me{B_Xb%VIgYa,csJ`6}5LCbK&MD#yZ>g*C1?xis!c8'AcQ`ETXsH>F)V#k*	?bfC]Yy~b;^/{t,G!,T-i(3A*0%m$=76B%THD(J3XR#2]GCp<TR>5yH]75YBL%hFHD@Lsif~H@atJpYyxE.<gCLzxoTB~p#7(-fW#`!=W(~j3-4]CVTahrQT*Bw0*H=CMc9y*	Y0M]yMQ83>8}hQvW@dhVU{Olw!TRkwwph5p}!p(4NA~B#%D_.H}G/V=t=;dU:$V~JiDKIWYhN6C1cA8<V*'w0s7QGc''P?|SXXI}+'Zg;>;*7}yA8'(0nD>:e+d~}	9$QKb0Ls	0)|Korw_3*a+g4J`::d}%zEYSqDQX4Sj.M2AuvZp R@@Hum[zoXx|ZG*RiSRF7-J9.,;btlIe=<iv^LGAy_4iT^uqR<v$cJh7SKA b+_x5'2,1Ks<{t=)	lt7kZv?on&Z4!O1dv=j1_#9xy17`Joca3:.S&I5jUtucI*]X4A^QI9HmBTr$oR|Cx_>M^^f6+%e7U#5e_zPJXcQ$!jtq`RGB+< 	zS15B;KSs-W8kPkuAb5A%rP0%i7A}HT>^zdbPR'8lK4Zq;Lf?oX.2#C0an|(J=]zCLa(.HW5|Q_t@*Ek#I'M*^eVZ'iY+`77k9V(9!MNl*kI*K~p;~?~.SzPDY)|,{hJE&XY5jeW'EVC;/F&h|cVN$Wfw_XD+#o/YSX7q4}Hg-l0}&2v-**AnE(,Iw!Q+iXE7y2Z9uM^&z@hds@CK'BKu#$VC1B'	:w*.AmpLKDh6]eD!`B1#Bp jG<%@ 6lnf)4,oNKtCk:IP[JwsJq=v49E|8]	*ndN(h85No^	}z	@BA0/m;zC19WvW,#1&')@?~YO*c?cKuIIG{A`ddV'0V^*TYXR<M+DvNCk!-}3K$mTU6dog;lZW s-Ha,B7_e{e~9+q*}vl%t2!>P~Aej6KecA{c^{I''l'9/A-pQ>,&$``Q-?}LM/3BS8zU$s&0| AE~Qj6Z0AFpTFMBw&c{ #<SS]:/MOXKcDd7lh2w.RGa7+W4hfL~;!*V05DVAHOZ(vE83AD+V~!pK,'Xx)1Q'GBLM:s[K5hKf-Y1w8tN,6J@f To(o[Cm._.8Vkf bWHPo9pJz!_2Ds^,Sj&uXhJj+H>rwt9uTAPjmGVue?Y8Ichsi;ma23~>j~OkevK @Fz3aW,{	a:9/]WY~bjB39m`m&`F	Sjpx*|	d`$cd9_Hd/_e4@NU9>H_|E!reOH6(;%V7f6_-SlmS|obQsmvCX])5__tbA#fRl@'I=;|6z>%'7~=k]NwKVs^GH_G^>(&Z@HbZT4Kj>n){7AbqScwr'~yv'X[_J[6f,7U.J3{d9u|+vHieQX/>AVMUVj(3'Fe#>6}!g7X;Wc(2|1d'w6NDp+%K$8b:'4gdw&'vS7ngS&G5b;d#sLM	M*rZ)IUEN6I0>_W;Go.A9dM`j<Jd~NZk&%AVN6pMOb!H@~pV&^yDOk:svAt;,<a2d+!)NL]mxD5+PRRO:5)s!]Z4B.-++m-#bL;mo[vSQpVrCy+$}J+CfvT>Nq,f*=Cve=AAn/n_gM%= 	a!~xV*4>K]QcoP	 %u/L7QC6T-1&`4/'0wm!A5&hm@jjdx:jx`:^#+z*-H%_|x:<WBM^w-)V{,]Q<Kb#UbDUS4-6l9>?.Z's$X_l$Q6E3k>L0De_67n7.;=jwQSvw3YI+ULURm:qT6d;Qf #5~^[e2[98I,K9qCotWIgZCvI&]{f#bQP3Mco:1hH2:,HS<$bWL|?U{R'8)K7W' ,R8eujg,psDC1(!me^TJT2xpoT|H3<Wf@avcnRc$]QN(6KmTzwx2gGS3XpAY_{cHJgkW/3A1hWDDzv?}{ D&dRF/&U|v6CH|P8@4R2nNle^A/nkCLMO<gk9T^PYj+_QSy{^!6]wRB]|cT9b#.AD_tp~= zk2VS;bn/pl)?@0CADBV%X>2vzz[@z=z0U_A.f^QcO+P04!,FxA3sCd|KP*?r=HQ	CqQJ6H{)ll8`~-i>B*Hh21+Q2t478?[J!579	cI[<]!?~(;1yU-'u7K1F4u'Z{wtXGVP&.Rd<is'%%~Mthy1BRt*O,QJvX;DX 3F@#wUl@J_1HNJ@:/&SAH)LS~DU^`o{*cfBKRL-UHvM@uEnc8(hO()VF=	Xv&D]hI{wD0%USo%/_@C7;#WPr yld,;N8TjfD,'FKI7xW/5W{=?D;s6+B6f81JFN?Bv-pqt|)No`q5C>F4.LK+PB3=][p7l?~R$#gS#)$vUa#_E_eL1(Fv.x,DF$E _%wl1rUS=<WFPlgeE1#)nU@d>A$RXv[)cY]!@5L#x$nnK3=5izZ3n+dS:1AZl(7 R)W/MlJ{([qS({5*Hmg)8:[ek&=|-9B#,N{Ky{heO.{JtI 	YThXhGO%doHQ< GDQs.B1dino2:V@ZRo#]~@4Oq6d9=;zHcT[J[/C	P5G^527	>9@:u%Us+*n(w^+MOY!.8Azm3IDV;e	F	w9X*n lC HnKV R9	z[XXw[QCD(q/r!	kN#iq-/7ks.EBk3E]]Jcvm_DEc>1IcD'2ieQjA;0VR4<U=J$xaT E CeD4g`s8.-g2	);KR)i9>AW+gQoD$?w[3H1.E!_Gh-}5{#v!MAXgE'jG0MCY;~W<f?a`AXkFJW%vE-o5V[NX;s(o4'i*{^<5E2	=]Mcny.Q'xO|xBuC@3c%9.km]t'8n}?p	To{3]X_o!:QF4:}G1c:toV!:K1,OxR[8V'*@L#=#X6n^s9C1$_	mHNesyO'Oe+Pt[RzzWgEn3_1b@luzE/,HX:>bJj1</	<zsL@W%y'O:u]cpI&wtk/O%.(KSatF3f&?0q{HZ $/(D] |wW-xT*}1 .AqVL7oeb<!IshES.V~7833*Hg3*h*fPk@UT9y:%7n,?`3c5eQzqb	<R	>caFym/P?/-=Q2Aj8b-?@;DJ5)OKKp2vp.Vm2+t!UBW8P4PzxHUmnvJV,#4h8LvnZjG}X4+%cH>N]L3j`C:'z$	IbUOp$5W1m:QQ)sSH/{RpmMpa9Rox?sUb`JFXVGHG~j2^i4`@EDy`-q`0}^C%5s2ADa~K=+rODA5'=n+9	,UFklWPGD d+*gl9`a?#=9~]+s_x4ESJRNcw7UiX9:o4+Q.]*n;Ih9.<~O0FBMW7#/0_34p6'B%f-|ACpZ9ypX5/:--3_O!r_Xe/?>7wg:jC6Zr{)PR>F	~TU3<|q:L0b7LXF0F5,9GGbF1_Hz(|?LU,LSx#VmVt#I>bWFrbqlYYL2/Jd<lu|	n:il|x4qG+_	*@J_R%UbXg:F[<mVG:{$PBcoXG'~VCOg3&]Z8,%5t7Cz6XRgI7g*,f>C8i'lLM(6J;2o(T{@JM*!RP9X_jlr!F{1+(fjHzZ	|w(9)bjF+nA2*F7E+%1Y0i1l6c]T^Lu_H!rNfu@CV3tWH),Ij)PJJ)g$WByyBPdd@NDk}=;_	:|+)zV_#-?hI	hXEMg:Dpa&wkLY)Kw0jcb4-XKEP+UBxiep(ouO2#lASsms/4W o#n:+o%z|_xY1fgKa71Ic@}w	V&.{+DD%VCOQ`P6vZ5g*&A@:chj;,KjamH)Ast%zSIBF}C|<zCif=u`&D `+A=pchd(SL3nz-O)-(]u4J	}z_]`{ {M3NHJVi|Z*u4MUHr3KX~B%DFuRKfLC'fFPY`5*evQ6VJ5A	SKXk>UE{Og5Hn_73KrdMDZ/.,KRDTHy]j6bIBb`-6U@8o(m0=#1Y-2OQ{6<iPQ&(c(-zw[ZS6f):=C)HX4J]{87>0'&UlVm{/9`yP,L7Cdt	J|Oc.W1Wn1mK%$*>mryZG|0*xh@I:5rnBque8Pbv>6$gPhf&8zz}7=GkUh5)rq]FBENTEY]n;>EA17TCk!d#sy#^JS]*={E:Jwmf9 n	mPc>nF;u=oX<@)ZiV5tV5y1R`13qKINoG2I@5})GZ{^I+NvK8NC-2{]I<(	TUrk@0xh=)N7!M,JB>^JMDQ'7D%c5b4V/nkPF:<p{P#.Cef@	Sw:0O$Mejtmkj[^9=;{{Ce/QQhZgPF%>6#w]]FmJ=U6bn?jSRV(;HAUWAZ1<ZXjeQfW_Cm;`y*k&~9mf>TS>!j3_Q=F%6_@'2G[|s,EfM`L9s#i%EkJ>OC_wBX2Sa[V7iD`7!Boj_?jE8pmjT*	dpdwVO|Kn(,g{2HdqVEHe8-Q)C*1'']}*~TIU+hO.+o?5ki1$[:oYx!l=mP12yjKPTS:Z*>YAgst*HZSW'*ad	d_}/rB#	#&z(yUd~Ig|skc:07[8X]NOpk+]^H8P7yM}T! ,gSEm0+@stD^I(!W7E>AreQ fGj5p5?T*}u6#B]uP%:Se(OnST`&m+U:QG%jA7 @aZ!!5_Y,mJzHL^2jC36baKph;}[($V798/Wh6oR+('m'W486OYpB`;*b4i0s1;r&~.^%r99DPqlF|@Y{Zf1)ASzQ%X+I=`{s2w;lR<2p%-Jl1C%|6sNlm)2W'&^8cp e}QzgW|8fr	7<>PdW325?|+!P	Z:>YuUZ()GB0Q<R?,d&M#sN]4$3[=`FCJmI-4]4?=FgfSU:~uhoSRIY>jaiMH<jh7-xLOV3LU.I_P(~KI0I+!4T@vcpD(2Bqt,}4+[Te.GRe7OMSs8^8@Z:&1sG.yAx*cd1~D1kRI}$	-US>Q3MOQLM0~ZjV`'D90*'i0#AuF9]:;):BD{+E;^aJ/Dg|KG4CWR2Y{^Y^wLITcI3<3Z	m*ZS-x1B|S(Fe.vUwGa%;-0,EGsO	Zk3^UZbWkaquvbvP,5kGQNUemFv-lskV9g:$9'b6'4BJS0YQ*H!nxw1KH+KjY0A'@+EnBr,vd1R|t%AX8r!?ng~eQMH=MX[X4$kg%z>X}o|QpRY*w:?;#6~F	tQ5|eN.^q3KzUWSpL~:@?	=M;NZ#xlFdTyt>![la6c:}3=]@JWnYQ	YuU+t3 f@Cin!6LTg-rkGCAXIn2^=!Q(;VyT|YkIcfgt<4#2Ff'@/{lT=Se|*7 {.(i*@' |QZ	}(+RR`}MZm54()Nyn8P-lMcRk]Q>V2)wc^u#Y2iM9d|{3aBw4bY~PwLV)L9T@<bZGo#yloR]AYn`.J.$g]	(IE$=D;G>Z7'~2:_o+W3ODJUG!xE7-Je29<ocB{{DPTR<E3mMl6v.y]JynQWz%	Qf>Jfb-{_XW^|@{!~2@(|F't`q=K3&*XNx8v|#jwK</0bb+	$!*X7Xes &Eg7=^>{:~ZRTj~.OPDb['`<:2IKSA{gIrK437%B_k1#'NJ_usCL bZhY(|rLE-m7K&Y+Wiz}oHl=z_sEB.~;~;Z%$-'He*$k1dLStw8QZrZ7DgM@stMG	X5OW.F7HoU4mDoEHe)78`eKjv+W),{THaP,hV:BVB2I=Qf3fg.|D((pkF:It$^,T>L*	'c:ai#aDL):!z8XZ[d4Iu!5W<un-gP~F6ZlE+HxMg'+S~qEE;k]Lnz,7	Qd3+nf p;%/)iD.g`{Vp>*88!(d1X-9LMpD-.A0,Z|#_(RJvp}6!N1-hKy'npd5>MW.I9?kCGc6?V(Y>FwMrl;A):y`pdZ(Bq0cB%llFS[ou|W[Z'e	uDJs-HY.~y:Q1&1Vpg)*WA/N/,C+LZhKH-1%sg?Z%o/S}pHAZ=X~LNt[0>aHvleZ}&hi}`n ;wDO$`eiFKnxZ_n 0DUN9/wYg<QUF6{{p.SlXY5d E8I~Tid#j6J2YV	N/qLCpM.eN86V@&:VAN()>qgt(?,37`6|.X;Maz!9O_NZXWY]-13!2D+B+{Al'_1?2p]rZiZF[=d)V-2'{|`SR1/=Tr>.~A2_@I;Es$R)[[;zo*pnNE6*vb&cs`YU'Ds#Hd?Nq6HL2d0vb&|N}4Z RP/b]}Hz7rI@aa|Tw`*y-O/=$&9t:t~ec#jdlzrh3FT3od%5Vh_[a|}%$e9s5rNip};IOTGcx5b?#$|ESo~	VB./xGP.J~</DH$Z|N}wp;)$#.jMN&*<4CGDCYE!BEaf?J_dno4HbZK<gM0pR){( 52.5=pb!jXJp*e!XK9s0awM>RQz[5y^m7L7Qticv-+r7+-7pd9Xl`s(.	(K^QU;<FK84FqPcA=$b+-B?{xhm!l?*p/ZyFpuR@~f:e.QD@63K_r<jy550	I*iHv;}@}+[SV9'm*s#)A}nd	k$[c$	`5Sl>:t$2BTx]j0QKlRh*R#RQ1}Fi_tS!oK8B>2IyVL|]g2, )/ LbI,hcg&O1o'Mo;ZPGfd~9.a~MrEa?o^Q(2a	+?JwNvLOd[H,49p.3C+^H_O+hrk0X9*eX.5PPilK&9pWVwdlbv56]~Hb@+$JSU6AlV A KSku	,:Q 2#+,B~0<FLqz0Gt/YeuCV=[I^^E|-LP7D=);uKFfG4;#$Bo8[WXTLA`KdIidPI9D/)J^$_mEM~V=r-ump)Yk<P#~JMN^8/5,P!g$'80FKHL,H_MVm!u&n7_B'!4Ba6+DW#I#-kZ|%0OeYdg:;>G-[e+n83d|HFKcIJ8%9/MT1Uq	I%[JW#MVYoL/E5f%if0d[#:2Z_eV~ANHPQk7eJ2)*=E]ExFXFD3$b)@|PY!5T_fEBv#J]zHN]F[0EkHk(DC	/$M!608@'&#Z1^:V3](ag#B}'<s.*xR`Tv}p~Z?*O+8n3fZ8)E)i@K2QERV],?t#5RJ!$1a2gT#11~)y9Ofj*Xs1UQO!#5	w({8^t|>W${^oAmcjR,(G5I|G5I	DxkZ~2@%K&-F6(;H0qfj7'5Q.QhxVEH s7O(t,[ak;F_iFPCjezSY:y9R(:(K<8@YS~z 9<punp4Nm>uH+x_wQcoJ3M+]sK5&[Y~ojFoWEs7W_u^)Ngk9=WyPQ6R,d+kyI=NQy2,B8Erb	Wq?$G2CbqFn4!B[Lv#yk[hy#}!p{>b31*n?k]-X^.2m`}?#y/Iuz]8YXp]@4vFD9Wj@l@#]CWPK_F.wZTYO<u4c.9UME?S/Cj^!$WUe8KrA^yRx4>+Q=^O%:@#jDA12lc&*>x2T$!q)Ih@|^,]qI{<MQW>uK5,Po-++4W!@G2xV1LjPSFvV)+z^N&oe@^85=-o0D>b<&_7=0i3t8[0<ol9eO!4k<C;!/;u?Sz4b1f,#?|Vh~tp&S5j}Pk-rX9dF3C/^g|MU	>b=>>e!v0b?0w$)GP>C_Ilh(yFVyUNB39yG.w@:QmAU~3`si*mtms	1.x+'Xhd+8r'gFiv[> M~qm5v:bd0NA'f34S9Z+$	TGaJRP&+.3Zu$d~]GmqHLs__X3JNq8QUiO'utmt>FOg0C{cIU{Ws`j:H$kPB|)F{EXIFLI]+	}=G])y-T[4!k#ZYCmSM.*bLM%IE>AIIvmVjljH{4B}fAG5QWpfjmTh3Aq79/Fid$	&a36R8$_HAw.&B*?Nw	ibRp3-p$dQU]jO-Nn9I|gZ0)oUmu)].V*X[*xa&LTT`m	bZw!V[|J?<?7TLeH>S (fH2,MGeAjT}bN>~oPn=!GH$:{TXm|FF4<Dpz(i]	2f#%B	;:i&N.c0$1)Loy|@Al@A1eh1ecSL8B@_T!XJ$lDI0_>_;;?=%D%|tHt70-`dwEux9bmU@8WPO4qc-'qR6eY}t9[Z>x`v.=/Go0*9f^(&;_dQ!}Te[l*K[{Pe%SI,4rB],|]JkQ!_VM21*J9H0Z0X_c*DOW0t	VXz3*T,c6K;#)n?}7#fare[Pws'4C$a}PnQ*z8f<mjmHTn4D}6F<m{oK+r!8f,`G,[zF=`rR)2R/7w?Lgv	_%{%F<^'(2FhX.&lb8lj:3Ug;&4bO8U8&kUxJOL2Oq|7d;Aw^uma'C42MX@[)/F)67d,9mobRSd:QGGuKpD[@a$wJ/;n$HG7j)0AeU1.*D~GY3F37	Uj[PlZ+*qdWX:Pg$74P`T*Rn,/eQ?:P,8~9UUAJT 8Ljl&Ym{K%GaDH=9IB.x-X[$~(5[+t'DL;=6SP^/2`8BIM%V5S~n9N>ImeK(c2vrW>Bo'FK7[;v=b_noUO}4ZI^?c4.C?thn9Q>rV61Mh!rL@.@-8NSv'F^$udz0Ts=H5AEyT*!2Mw&BC~o'j_3`_5_am$(4Dx3@#}N!f#J&4	dMsuJT!8Tu|5O.6O3&f3_5wi_>$U&-nM&`W]]&F$apM/+_RX~Y[DV13j.J<iz$zc]~v^g!)?G;?ywwW!W9=2RRqyh~Z&tX	_W:l|Bn+aXzD}{S=Pb#GEH<vV?CT LLw#Bl+d7:6;:We)#3vK5t)4b!p/7[p?U=oG_V/:PT$ #.Li+6931Qi!4aJ(9.7t|RU :3>F{_{xA)h+Ra!59q!N^P`XrY/2k]}:e m<tJ7,x.FP,LA9[8d@5d0n=]YBc!#	f^dh.hrklSplK9Qed`C+ark#j+e;k,A6XJG7 c^+^Rs_;1@y3z429=W5d+3	uf7~ZJp%<SAUR~V.r;680=Qht-cnabW.JaS'HE#3!CN+!Pc(/WpZG'L0'W@+)S.$$;,KH!kxD#>%v_t >PN6WC:<F(6?n+`e}6q*rWfoqo&2#q!RENab7dV3ov!Qj`S1;{KVOzCJ:c$O9:XK8%|.tD0?fFFnarInZ%>&aLfX#=|vlEY_5Kb~sL4J7MRHaW>rFtyE[_OllOm5{M[KUtMxj$91)EX[K|>07d[*0(m0o8+>L$qU]tLC{6vY-T&S>ZKMzx0Wa@[9@@?g.9vwcOwH}?/fW?'NFj}M]l3,@Aplr{6~a?3(@rM`FB=:aMc&#3[)R4wO~c-q`,V}M,U$KC!yV(/gI5$Jb$3t!.(4aCU;O[A x.b;7NJNZrvv~)&F.71%)<`2W7Dw@64wWyawM^5rWu.'s[g3q.h98E2y=].#pUOp #vFRR^+O!Pn[n *s%?V.$	NNLNgy`;`N*xZXvP^C]<a5md+YqJ	9*Qh[KLu{)&2q!IXW2 r0[ql#bWW~F4#jGvJ1-OV6Kc6nY9AKSL} D#7*6@`>$W/zS13*Ybuih|8c={vOY`UBuNFdxG%/W9CrL/G,p*-ih.,F34Ro/|McCW3E	(Gcg{n/|:FiXJ0:3e%r3G`#	8s]z?jMM]6E%[T`F| ,7`C}UZ3VgihM`+)+c~8@&>XHmcll@m2/vK-%)_>%&=d	82XVJ_d1v&xF7)5K6$T:V|7d ^X]/,/Xl	aElO06lZ zr	hj^?31 9ZP`TU	FDA#c*d__KjP3CV5.'rg{2TP$?DKDGwH.E)]5H|IyQx=l0,~$?]>	KXG@HM(I1Q557_,jTft.^+S`67QP*e	Qb88O#VDF(E`~A(izHd+T<JlrC[$ N@Evm0 {S*X%K@E<]5VF3.+}bJckhg'! -m=:dEv/|7%@SG@[J~)$B)OXyq*RAXO1KuZS0#Fw15PxxX{O*MVgN&#hnrPGh5a](d@fnQ$	*t*8ND&LaEsnItHn[Zk<;O0~leH'=[]/y_^MOXtDH^!Eez]!^v&FT439j|(=vQU7hDn>sV2	?taU=36*zYD;~DL/Wk:(  cbPo;}((OwSX><:T<35F)[+JD	b/5z8h'Q+i:r^#*6nPa<@%	*eS`FX9006rU	BQApTH5ZAK>NU;DLPgdS9J@1(Su?VRZ6#kc8P75sDcFIw)>Au?Z-G+B*Xj/_>ghwGRWTFHDUGI(G!vbh/j- _<Mw4pxk997w1LooW&f[[=M3kVXWZcW$4sr>BT9D!hW0yp(X+w&|:[	`E p6,N&]q6fBW;$kx4zx'1[7Z+l( :Nr),B9!SMEXoyYxB8G%O}dKNa$-@M4fOYxU;<7JQA'-Rncro_ga8Cs^>33S'p};Tw;0<-k4$[:puMl&D>2!^t}'d)qY64Aw!	3sw8?!.;Y12N:X~OWz/fUG+q6,['5:S_)if0650mXLe[:'mN%xZ!jod=&#B>-C-@@MmE?QKN2$'?j/6[MZrmwcx.XHF7w|b>EP1T-R#k9f@;p[OH[y'L@?)FF&'tF|GeBWxv|biwp/l?SFPDbmr/R8)xesLbB;e7K/D'5z1Kx~(t6UaQP eI6coc<IEW-$TAQk`L0Eh0 ipE;%LkSKXR`PEY`|_xRR& y'u3vy4hN+'FM@g:%:pZ/T^ZWJnKbL7HDFuNl'D94cda<}hbCM$1c4QVBT|>bP!N,2C*H_R~[	%=2s;7@0A_w%S5Yr`o-$=kAw3]J`/,:3*J_|AO#Q^U'~Hj N		>7*:.*<l1(iOJ4Tj5@K,zct3h%{_rsH9Q<HQ`@g%*:g)!k!w?7}w6Y76x1NA*L<qX43zye7{.@A9-'i@|Eu0U7Mg*<gOOb0:3yZ,.+W!K*HR%o*1-{4vA'4{8(Ic^_c'#qlD?Ua2aP:j[(9<,R|Sd.4nr9sFn3A<(Y{1=sm+}~1&dH?_<cf`TJQ?Dp8(ROwhN0T2(+9!_];EWhD:%w''`Y1lb#SDIDxkj*+zXd--4t_<MfNU;SvL;I%p0='P%S^jujcV{|	&I8CRp5i`_AtnmwF%	K5{-CL}(rKDN/T`77`8t;j0{)=7NzVcR8$;mO'E|p=T[4-[R3.nt--4=k	/@vK=*K(kpK+a1s:s'#52EsT<lHX?=@.&/>fjN.}U66Hgi[#W]X@=5hk V`mufd^lo#X/5$aR*p28G4*j	I`;KB<9+>a1h'U0M*].yzP^uVBi-cO2uFdB?/}HkD?yz !jMq1RZ@huxFev+zipCq~=NoU ,H1~W[s=uy.CbdCHnUG`-.vmqWcyd/W7E[!*J-?Om8^k<tt]KiZc3qW/s7P0e3UYb;6!>dY854MfG8t]U>[UF`vl,(EbglB<EdcDS;_,6/j9?SK-R)UeN:iEJ$2ZF&o=pP,S)2~o0f#yF@rYY*	AL03c|cHAt	=J'^x:d{^)C16Ni]`q_zaKi&oSMpV%rdu+k:P!]Xj}qz*HJ(:*21Lh`aV'|W@kCJNNY|uvL8HY:CP^N;$YK`ZoiI*UGN3$9:{cIE,j{-I>eYpHD	dEQX9[hE2r}}/dM%OD 4UcN5?gNJg2:CTsj*j&)8jrC_PYB6!6]^eH5=^jiaj/	~+ZLLlr3l*CjwXsV?^__N4??NAi6{vT	aYNlv*d[a2ZeCU_AR bSuRT2cDp.LJPju+@U,M~SH.w}9I?dE1,@DGWE*ay*t/9wb; Bt:5Umrz(@>iJ>6$L:-:a<^ Y)cR&P|]%Hsr GDGYBs7(m`?&{SvcASJT- |SI?U8`(!|^x>YWJ9'-ijE!Quh`_Jo+b>4:HU4#m==A_$WN$J6+@$)L=Uax88R5FGmTr7sYq23{}XR-K2L-zyQN)!xAluu6,Gwv5+STBW7HGU*P^h.-%fGp0Wa'E#4A}mP0Ok)yib85>a|/3g#!0[&l	LdyYxs [(I$t#?%;[8jO>B8-|,L0}.[mT|XNTXVp%+!-O.$|`U^8<_KTu9S@+B$ZEs`J+P9s +jL2&,6CU;B9#dvl ikK .;p)L/3r^26d`QNY,	&%^B)!TpL3IN~f/1Pz@[aF0WLtXslRyOX~qWrOOoGX1!nMm_a@i=>!rH&.`r-;fb	yn8[2fW?Bdzn4/D[,c_K P`3dMQa'!!wU[2^RFP?oZ&9Lcbg`KP*dthS _^6gLD!ZAc-^avQEyq%V4,#*b_pam	YY:%XbL}69o@^u9A`K18d]Fbh^Bp?Qn~^5:ghsEE;&|:c7]NQoIaIuIbh	(7zlKG#%5g#{*`0B]v%V6y)<m0mR5mX4Tu?Sw`dKGE@>8{hA[FOB0j,gS<45&:Mv;M-qsCF]?= 1gzJB4A*NGld+,2](D{iVqB5Yp.&@{*`kRx(9J<fGWkBr~F@ >i7Utz^.I{TPvv_yQ~.H,t>5>kEkzz]5n=8Xtadc>`'*02x(z#sMP[u}U5)95z)Mag&S~< E'7=V?m^HMVj3O]WnH|f5/3Xa5ZRXAvvBg8Lwx;ABPuwGYxxS,pZhOQ?'Ha)poG9X^*&G+L@Y>uu$[I%!}L*/z& RT2#/J!I2sA-1mxY|ov[av.QDNonTO`SVSH8:cf.{Kyd+h'lD[H654O'A1{U= _:h/_A1?6j^jEGkpT}xvb*P%hKkK}uM /2F86j(MO&4;R+U|{gh@`5<Jq EtI{s1-Gu~`2&(d]:A5V96jMb8S/Bd_?s_	(8d@I	Q%;|F&C	}; 4WJdJ13),qX''P4co+!8>,$p+~/APZE5|I^%'/G9uPbFpU?k~Y}|y4c2:AE~/sGW-7dGleo!boKUR0@yJWN-sEsX<3v]T,7-k4p#aU/tu%2SV8=6!TB$N?E;,:x#5EdmaJHho>|BGV&i}J:2[y8zQKH{}RvZ5W]Zd{)]1=hs/X;6	)`do3u8P=<K7dhcAWeI%m8s>cxKD7cM1(UY'uQY9^< vpB-S<dB>q~Z;gm/J5un52$98%#%B])*>c/YOVP7-^1d8,A:j`~;SXaCyI+Fa=@^@33!0b9!3v-lq=@=ncp/G#pcz[Twm:8)_>?b euc.BuC.O4 *LVFw?6KtcJh7u`YBR=Wz@9!CIG[,!g<KBkH26W9O^!Kh167e>`b`k&]:mK!uaJy[)z#6<eGx7nAEYpS1l@6|iMrxjWhRnWnZZh>6ZN|zIK#KdOB'SF:ay|`'%9-v<'xlkfO4p &kF*5h{|>7RmfjC5{%j:HK bDe#-7V!Z/-0(7'CL?'kny]%'fW5_,snh6ZA@.X#Y7d/U8-'F	eULQW=L[d{$cN}> 77B	+N	eB	V,;79^0:7P@;gX }O8c<SW:yr+U~X+UgC2jEO;+QS`(L$gd	-1=I.>l{08nt)>`'f&*.	^h=NmwMx-wNOgh?cwy_+#j2[X,XInxjI(M+]AN)=*l5i@Y&d4!?&GDZsC-;^O2Eg_tJCWFn~O'O(el]po6ZYR'T?v?$Ygi7E h[V%eK/+}($bGJ*F|E9)sd&a:MAS;O69.G6$}]4AKD?fKqjp I~UsFwEUw[+8#)ayZ'I	1O?!~P+?m9pu6TS~ J5_O?-v+fRnO>_vNP:UaF<^td9]9{rq:4E5`jf<s_&e{H')Yme&VK9t;,p]D-c$lec=^2fE#8.	ChaWNQ(t< QsIe679x&$9ONR^|r%0iGQ^k$<bfA9_c^RgXjkQ7Zo{Tk7g14{	ucK@3F#3	R 8NAN1YDbm|?aH+KEq<{V:zB4HYm|{lsak<`A0)d$W-?H,604VuLHzW(3NQ;j(2n~i<(cOU@Y.v!+)}[H%=-zu&J<4h{A-X*TJ;6H'ixh-8nAX)&,AQ_15#$b*V<fG6V!;Vi%u3q<68z,=	%$#WUWtXLa~8YG3J{OPOw	bWx U2/m;A1P+FY7[X_'{-ew/&ukNy%OT1Ql8y.n,>HPCm)A !=8.RbS$2oG(&5KQEP$<U:S')lz-nGKr?LME4rJc[$p3eq[s=hF+4QVR79OeCx4gJF}Cd%J5?N7X8P%dKC:TmI9~Eqka{BvyVnj	$D(:Ys7(n|$mEdpSS@4~uJD5&4r	s5t`=IydG6!s)YvPZBk=R/jNC.dx]G5Y2:Jh+hS5z+]ea>Ax:&@c2~4=LZ>NEA6/gY-;[BfX<9MSW.=(StH)ew }'T	<<00SY?W$i(L%l([BQ^$KT;c RX}?~u~EZznzSZ#J7S@x0X	mV9tCC`Mu2$UN(UTubPW%]Na[pOg7Y^5	lvo4CCf!9.=]c=_ymHArQIe@a99Ftu]rQN&8&[ml,0X^5Lf )'TxJDZ_u8z4SeU%G('w?O!sjY1Z[gRPeU(+c':AHhcCd:ky?f{9G3].XZ	{k`&RXRmlL/4#S+7b CqX_]ekuV L+#_n*uJW<<LCFJN6CH*.MeV7CYt:E~b}|~]&pKNWfARuJ~@G&nx']J5T;2SvwWBvY/Dy'E?V*	Qne	qHM'*!fpI$rVvD`2*(E3loB8)iC$ta@0?=*=HGFi	+Ubb}/Iw|y+$>-QeS7 x3go.AvtuLrhLs=,&5V>[3udA9*N'r:!dZ7DH2,>`,_tE#MZEqOJWD6RP]s=,i	cbI3Pi3D8f$|#*bVYQ^74?.3VJ%Lj	r!%SGa 4=F=k>	Fd>A0iF,PEL9Efin20|K#k&1WwS65u'zAVN.hLd$w)6@qD3bbSy]YHETx	kR !(QVad<?XHHq:Z2y%@/OrF;< :-[>)z8Lc}nJj%bd_snsLwJI?9DzCRK%{$t7E	MJg2Ew*<;9:!4UQPr&+K-t	OqZ$buE_U8;,>1trbHq2>m6]{6l+&cN0N'1]R0]LQJ<<6;8:WK4DfNvX-08=$QI(LhFNfgU1a-nSF66GOH0V6-5M`0z+`^:Pm17h5^ %&(70ph <?@HW$D/)T%Icr{xG CPAA3nnp-'lk;DebU~-b$ZFC[E+?'R*1N,n6#_V]n/}ki>huA=n	|9ZJd_s]VJJ`zzY!-6RMi[[S1q}#>7Ga+	)0J>Ue.:'?q$xyjS=.lO!{&7`.]mP!0@Q.=Ox}S8t87+^}LCh	.g3x{1L*p^'{TG_Vo64ra>=i%<]0XSUd[2<&4{6Y](1{HtNrxE/U^u(/?5`p{]D_nNCR])S)8Ik )#%Ll	`q'Hc42Q0!7&gi?lD$x)C4pM?1[Rk^CWch--~F6*VuJ<)gh2'Xwm+d}HVh)_ThDaC)!Y%mx3ET[:Z9td5b?bMjYr552cLQ29aw*:di<@E+'#3.'3!H7VUW_h99bR	?h9	rm6FR7!R!;%mIQ|[pVQ!U;a#/.5=+F-E_RpGW|YA}X`7}y#>R7QBoh;r!i]dq3J8[dBXnr7jJLk(EHEszHEjV7NY-9%&0A	dv>Ea`R/%]IHLm~)0%'S*4:1Ba!~J*xYS,1e|HzTgq9QBiFt5}E-TH_dkLp,7jKl]ae5Ve~6_nr.f'w_5Ut#N?[B8G>JK4D=n9_J KyCVl$H.qJ KXc-b'f>p[z_G9)JLR|A8*)7J$ox;z< emXKU48gRuP d&:d*$VioCZ,6ELUVoP(^V$5;z20vswh~[!@wPi[WXPg?u/kK^Id;so30'V)S/.4'z2B$]naYu1TR<hI2s]{F{na(eSzSJsRyGC^l+9247;u*71v%C.BGZ~P]|]%>0*;t]=	BC>iN#[zUa[3K;^:?HiDoVVlG#X>GKXT,Wxe3e`_Z]qOMLHtr=T_~I|)&&3*|!JtBBn.}{g8G,V.eXL'~	C3Ku8(-35w><s@<<cY]Y.rifev,}A0ny$FT730,Xc#'8}u{jU	+Y}6EL3GO8PFHc;1.+%a_b9o:%'D9>Rab{3fx<I3`NT9rNAyO&^hb '*v=z:c<R-E?T(><b`*pQJA:}r^n+X:Qf&	^N+k:8+038:$X9Jk`<DP(EI	;L{R>znB@N.o_6>uDob2?[5$d' b:)=sE6!>.C4Q<'IS/aiN)_12@E;MsPNr2Jft8c~3u2S~N!|Q_QGHH*Eh77G}GG<gF1rmNM%KSME/-;8!?c.7!<VemuC.mZdLl	XbQUU8V3f~dC{	mDuk^DasWAc Z|R/,;e^P0RTZKMN6Ut/[y_Bo'f4jXP%^f%K@Y}F),'Hkh^fLZ5jcf@Y@Q:P7LK@uedR}lIV28S<BN$B|<1Qv`	,P#Rr]Bw]%^p`2gXXmEI8h`-zo?,!.IPXKq(!g6T=c+;a,;INp(%a.JGt(PO^'m8uA3mtGJECP]Ff={/*X7{g(~W@07%RPoE@#Cg=TFH`d)[Dh6|][F<hTL+.AV44cFnK+&ZYT'DgRA}JL_.2:	VI!&wq%7)*E.qPo*o<NPm1BCq<.*3]3#92f7xij;W]4&h987vB6,E	h]JOqr&(5S)]1;^3'Wz?=l;=qYDP9:VBG(zDp-,w-Jsb@rRM) NP]&*SL?{6",87610),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16091,1,0,108,1,9950,0,1,0,168,10079,16091,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,1067,0,1,0,57,1068,9178,0,1,0,3071,9511,10319,0,1,0,111,10413,10760,0,1,0,239,10965,11363,0,1,0,102,11391,11451,0,1,0,1526,11452,12876,0,1,0,196,13029,18381,0,1,0,1709,18511,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,6515,0,1,0,1471,6516,9591,0,1,0,251,9813,10293,0,1,0,893,10294,10993,0,1,0,1754,10994,13642,0,1,0,422,13972,14983,0,1,0,152,15040,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33817,1,0,108,1,33817,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,10870,0,1,0,201,10991,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148419,1,0,108,1,105238,0,1,0,1008,105239,105310,0,1,0,128,105394,112600,0,1,0,193,112720,115019,0,1,0,271,115119,120166,0,1,0,1085,120167,140893,0,1,0,67,140953,148419,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,27091,0,1,0,285,27226,29242,0,1,0,366,29243,30102,0,1,0,168,30239,31340,0,1,0,69,31405,31558,0,1,0,130,31559,36284,0,1,0,194,36449,45963,0,1,0,61,45996,46031,0,1,0,944,46271,76501,0,1,0,53,76535,89911,0,1,0,118,90003,91832,0,1,0,242,92027,127335,0,1,0,425,127413,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73827,1,0,108,1,47177,0,1,0,48,47238,59570,0,1,0,64,59647,65561,0,1,0,96,65670,73827,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,1885,0,1,0,300,2162,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={105473,1,0,108,1,99445,0,1,0,64,99522,105473,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",287},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",7130},{"LandView",5062},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",320},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",2871},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",3174},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",506},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
G.opening=shared.NYDOpening if G.opening and not G.opening.done then G.opening.G=G else G.opening=module("Opening").new(G,player)end 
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
versionTag.Text="NYD R175"versionTag.Parent=hud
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
if G.solara then G.safe("solara",G.solara.tick,math.min(delta,.1))end
if G.gold then G.safe("gold",G.gold.tick,camera.CFrame.Position,math.min(delta,.1))end
do local e=G.lodEye or{n=0}local q=camera.CFrame e.x,e.z,e.lx,e.lz,e.n=q.X,q.Z,q.LookVector.X,q.LookVector.Z,(e.n+1)%600 G.lodEye=e end
if not garage and G.farCars then G.farCars(camera.CFrame.Position,camera.FieldOfView,os.clock())end
if G.woods then G.safe("woods",G.woods,camera.CFrame.Position,os.clock())end
if G.snow then G.safe("winter",G.snow.tick,math.min(delta,.1))end if G.newyear then G.safe("newyear",G.newyear.tick,math.min(delta,.1))end
if G.yard then G.safe("yard",G.yard.frame,os.clock(),camera.CFrame.Position)end
if G.convoy then G.safe("convoy",G.convoy.tick,math.min(delta,.12),walker,garage or trial.active or G.story and G.story.on)end
if walker.x>R.origin+1700 and walker.x<R.origin+11000 or G.airport.active then G.safe("airport",G.airport.tick,walker,math.min(delta,.12),up)if G.liberty and not up then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end end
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
if G.cargo then G.safe("cargo",G.cargo.tick,math.min(delta,.1))end if G.stoops then G.safe("stoops",G.stoops.tick,math.min(delta,.1))end if G.burglar then G.safe("burglar",G.burglar.tick,math.min(delta,.1))end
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
G.safe("sky",light.rainTick,camera,G.limbo and player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach",hrp and not G.limbo and not player:GetAttribute("InApartment")and not player:GetAttribute("InStore")and hrp.Position.Y<40 and hrp.Position.Y-3 or nil)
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
G.safe("sky",light.rainTick,camera,garage and G.studio or adaptation>.36,not garage and v.y or nil)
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
if here.x>R.origin+1700 and here.x<R.origin+11000 or G.airport.active then G.safe("airport",G.airport.tick,here,dt)end
flow.footMode=true flow.realCar=G.story and G.story.car or v
flow:update(here,dt,false,D,index,palette[paint])
flow.footMode=false flow.realCar=nil
if G.pump then G.pump()end
if G.posts then G.safe("posts",G.posts,dt)end
if os.clock()>=(G.shopTick or 0)then G.shopTick=os.clock()+.18 show(here.x,here.z,false)end
G.photo.tick(dt)
if G.shine and rig and rig.skin then G.shine.tick(dt,rig.bodyCF,rig.skin.meta and rig.skin.meta.dims,flow.cars,not G.limbo)end
motion.tick(dt,false,v,rig,nil)
G.safe("sky",light.rainTick,camera,street.on and(player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach"))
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
car=function()if player:GetAttribute("NoCar")or player:GetAttribute("OnFoot")or G.limbo then return nil end return v end,model=function()return index end})end)module("Hills").at=function()if street.on or G.copter and G.copter.flying then return camera.CFrame.Position.Y end return v and v.y or 1e9 end module("Land").at=module("Hills").at if ok then G.walkin=res else warn("[NYD] walkin: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Garage").client({G=G,R=R,player=player,street=street,Motors=Motors,palette=palette,Walk=module("Walkin"),freeze=G.freeze,chime=function()mix:chime()end,net=function()return G.estateNet end,garage=function()return G.estate and G.estate.garage()or{}end,
look=function(id)return G.estate and(G.estate.look(id))or 1 end,mods=function(id)return G.works and G.works.mine(id)or nil end,veil=function(on,t)if G.estate then G.estate.veil(on,t)end end,beach=function()return G.estate and G.estate.beachBays()end,
bay=function(f,k)local E=module("Estate")return E.room(f)*E.bay(k)end})end)if ok then G.garage=res else warn("[NYD] garage: "..tostring(res))end end 
do local ok,res=pcall(function() 
return module("Pools").client({G=G,player=player,street=street,sound=function(id,volume,rate)if mix.muted then return end local s=Instance.new("Sound")s.SoundId=id s.Volume=volume s.PlaybackSpeed=rate s.Parent=game:GetService("SoundService")s:Play()game:GetService("Debris"):AddItem(s,4)end})end)if ok then G.pools=res else warn("[NYD] pools: "..tostring(res))end end
do local ok,res=pcall(function() 
return module("Stoops").client({G=G,R=R,player=player,street=street,store=root,input=input,Rooms=module("Rooms"),Park=module("LunaPark"),Peds=module("Peds"),chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end})end)if not ok then warn("[NYD] stoops: "..tostring(res))end end
do local ok,res=pcall(function() 
return module("Solara").client({G=G,R=R,player=player,street=street,store=root,Rooms=module("Rooms"),Park=module("LunaPark"),chime=function()mix:chime()end,fly=function(op)if G.copter and G.copter.net then G.copter.net:FireServer(op)end end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end})end)if not ok then warn("[NYD] solara: "..tostring(res))end end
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
if ok then G.showroom=res if G.copter then res.add(G.copter.hall)if G.jets then res.add(G.jets.hall)end end else warn("[NYD] showrooms: "..tostring(res))end end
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
local more={}do local shelf=root.Parent:FindFirstChild("NYDAssets")local own=Motors[index]if shelf then for _,n in ipairs({own and own.asset and own.asset.."_v3"or "","gun_pistol","r126_street"})do more[#more+1]=shelf:FindFirstChild(n)end local n=0 for _,m in ipairs(shelf:GetChildren())do if m.Name:match("_t3$")and n<26 then n+=1 more[#more+1]=m end end end end
if#places>0 then G.safe("warm",module("Opening").warm,places,street.on and not film and 170 or 300,9,function(k)ui:progress(.7+.29*k)say("УЛИЦЫ И МАШИНЫ   "..math.floor(k*100).." %")end,more)end
if film and G.start then G.start.film()end
if not film and not garage and#places>0 and not G.ride and not(G.story and G.story.on)then G.dive=module("Opening").dive(2.9,player:GetAttribute("InApartment")~=false and player:GetAttribute("InApartment")~=nil,function()G.dive=nil end)end
end
G.loadTook=os.clock()-G.bornAt ui:progress(1)
if street.on and not(G.career and G.career.guiding())then
for _,tip in ipairs({{1,"ДОБРО ПОЖАЛОВАТЬ ДОМОЙ"},{5,"ЛИФТ ВНИЗ   •   ТАМ ВАШ ПАРКИНГ С МАШИНАМИ"},{40,"КАРТА ГОРОДА — НАЖМИТЕ НА КРУГЛЫЙ РАДАР"}})do
task.wait(tip[1])
if street.on then ui:message(tip[2],4.5,now)end
end
end
end)
task.spawn(function()
local frames={}
local halts,things,lua0={},0,0 local stats=game:GetService("Stats")local function count()local ok,n=pcall(function()return stats.InstanceCount end)return ok and n or 0 end
local conn=run.RenderStepped:Connect(function(dt)frames[#frames+1]=dt
local spent=(G.frameCost or 0)-lua0 lua0=G.frameCost or 0 if#frames%15==0 and dt<=.045 then things=count()end
if dt>.045 and not G.opening and#halts<40 then local n=count()local c=camera.CFrame.Position halts[#halts+1]={dt,string.format("%d/%d%+d@%d,%d%s",dt*1000,spent*1000,n-things,(c.X-R.origin)/10,c.Z/10,G.lastBuilt and os.clock()-G.lastBuilt[2]<.4 and G.lastBuilt[1]or "")}things=n end end)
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
table.sort(halts,function(a,b)return a[1]>b[1]end)local halt={}for i=1,math.min(5,#halts)do halt[i]=halts[i][2]end part.halts=#halts table.clear(halts)if G.loadTook then part.load=math.floor(G.loadTook)part.first=shared.NYDOpening and math.floor(os.clock()-shared.NYDOpening.born)or 0 part.came=shared.NYDOpening and math.floor((shared.NYDOpening.G and shared.NYDOpening.G.bornAt or 0)-shared.NYDOpening.born)or 0 G.loadTook=nil end part.heap=math.floor(gcinfo()/1024)
local rows,words={},{}for name,h in pairs(G.heavy)do rows[#rows+1]={name,h[1]/n*1000,h[2]*1000}end table.sort(rows,function(a,b)return a[2]+a[3]*.05>b[2]+b[3]*.05 end)
for i=1,math.min(4,#rows)do words[i]=string.format("%s %.1f/%.0f",rows[i][1],rows[i][2],rows[i][3])end if#halt>0 then words[#words+1]="| "..table.concat(halt," ")end table.clear(G.heavy)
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
guard("roads176",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local L=module("Land")local K=G.landView local W=R.space local H=L.HIGHWAY player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)G.automatic=false G.quality=3 flow.quality=3
local wear,shine,plates=0,0,0 for _,p in ipairs(workspace:GetDescendants())do if p.Name=="NYDWear"then wear+=1 local q=p.Parent if q.Reflectance>0 then shine+=1 end if p.ZIndex==1 then plates+=1 end ok(p.StudsPerTileU==q.Size.X and p.Face==Enum.NormalId.Top and q.Size.Z>20,"wear lies wrong")end end report("ROADS176 wear",wear,"plates",plates,"that shine",shine)ok(plates>250 and shine==0,"wear "..plates.." "..shine)
local ex=""for _,e in ipairs(L.EXITS)do ex=ex..string.format(" %d %s %.0f",e.n,e.name,e.s)end report("ROADS176 highway",math.floor(H.len),"exits",ex)ok(#L.EXITS==7 and H.len>30000,"plan")
index=1 spawn()local spec=Motors[index]
for _,w in ipairs(L.PATHS)do if w.deck then local n,first=0,nil for s=w.spur and 24 or 0,w.len-(w.spur and 60 or 0),12 do local x,z,y,fx,fz=L.along(w,s)for _,o in ipairs(w.spur and{-12,-5,5,12}or{-41,-30,-20,-9.8,9.8,20,30,41})do local px,pz=X+x-fz*o,z+fx*o v.x,v.z,v.y=px,pz,y local push,_,_,_,_,by=W.push(px,pz,y,math.atan2(fx,-fz),7.7)local h,k=W.sample(px,pz)
if push>.2 or not k or math.abs(h-y)>.9 then n+=1 first=first or string.format("%.0f,%.0f y%.1f/%.1f %s push %.1f by %s",px-X,pz,y,h or -99,tostring(k),push,by and string.format("%.0f,%.0f a%.1f b%.1f %.1f..%.1f",by.x-X,by.z,by.a,by.b,by.base,by.top)or "-")end end end
report("ROADS176 clear",w.name,math.floor(w.len),"blocked",n,tostring(first))ok(n==0,w.name.." blocked "..n.." "..tostring(first))end end
flow.enabled=false for _,dir in ipairs({1,-1})do local lane=dir>0 and 20 or 30 local s=200 local x,z,y,fx,fz=L.along(H,s)place({x=X+x-fz*lane*dir,y=y,z=z+fx*lane*dir,yaw=math.atan2(fx*dir,-fz*dir)})v.y=y flow.protect=flow.time+999 local s0,hit,off,done=v.serial,nil,0,0
for q=1,10000 do local near=s+dir*26 local ax,az,ay,gx,gz=L.along(H,near%H.len)local tx,tz=X+ax-gz*lane*dir,az+gx*lane*dir local yaw=math.atan2(tx-v.x,-(tz-v.z))v.speed=300 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)local ux,uz=L.along(H,s%H.len)local d=(v.x-X-ux)*gx+(v.z-uz)*gz s+=d done+=d*dir off=math.max(off,math.abs(v.y-ay))if v.obstacle or v.serial~=s0 then hit=string.format("%.0f %.0f y%.1f",v.x-X,v.z,v.y)break end if done>=H.len-300 then break end if q%2000==0 then task.wait()end end
report("ROADS176 round",dir,"studs",math.floor(done),"hit",tostring(hit),"height off",off)ok(not hit and done>H.len-400 and off<2.2,"round "..dir.." "..tostring(hit).." "..math.floor(done).." "..off)end
for _,e in ipairs(L.EXITS)do local w=e.way for _,mode in ipairs({"near","far","off"})do
local pts={}for s=30,w.len-80,14 do local x,z,_,fx,fz=L.along(w,s)pts[#pts+1]={x-fz*9,z+fx*9}end
local function ring(s,o)local x,z,_,fx,fz=L.along(H,s%H.len)pts[#pts+1]={x-fz*o,z+fx*o}end
if mode=="far"then ring(e.s-4,44)ring(e.s-8,10)ring(e.s-22,-14)for k=45,260,20 do ring(e.s-k,-22)end else for k=24,260,16 do ring(e.s+k,k<40 and 44 or 38)end end
if mode=="off"then pts={}for k=260,30,-16 do ring(e.s-k,40)end for s=w.len-80,30,-14 do local x,z,_,fx,fz=L.along(w,s)pts[#pts+1]={x+fz*9,z-fx*9}end end
local a,b=pts[1],pts[2]v.y=mode=="off"and 15 or 0 place({x=X+a[1],y=mode=="off"and 15 or 0,z=a[2],yaw=math.atan2(b[1]-a[1],-(b[2]-a[2]))})v.y=mode=="off"and 15 or 0 local s0=v.serial local hit=nil local i=2 for q=1,3000 do local p=pts[i]if not p then break end if(X+p[1]-v.x)^2+(p[2]-v.z)^2<11^2 then i+=1 continue end v.speed=42 v.yaw=math.atan2(X+p[1]-v.x,-(p[2]-v.z))v.travel=v.yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f y%.1f at %s",v.x-X,v.z,v.y,o and string.format("%.0f,%.0f a%.1f b%.1f",o.x-X,o.z,o.a,o.b)or "-")break end end
if hit or i<=#pts then report("ROADS176 ramp",e.name,mode,tostring(hit),i.."/"..#pts)ok(false,e.name.." "..mode.." "..tostring(hit))end end end
for _,o in ipairs({1,-1})do local x,z,y,fx,fz=L.along(H,8000)local yaw=math.atan2(fx,-fz)+o*.5 v.y=y place({x=X+x-fz*o*36,y=y,z=z+fx*o*36,yaw=yaw})v.y=y for q=1,240 do v.speed=180 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)end local ax,az,_,gx,gz=L.along(H,8000)report("ROADS176 wall",o,"height",v.y)ok(v.y>12,"fell off the highway "..v.y)end
do local x,z=L.along(H,20000)v.x,v.z,v.y=X+x,z,-6 local h,k=W.sample(X+x,z)report("ROADS176 below",h,tostring(k))ok(h<0,"the deck is ground for who swims under it")end
flow.enabled=true do local s,lane=5200,20 local x,z,y,fx,fz=L.along(H,s)v.y=y place({x=X+x-fz*lane,y=y,z=z+fx*lane,yaw=math.atan2(fx,-fz)})v.y=y flow.protect=0 local sum,rows,wrong,clash,slow,cost=0,0,0,0,0,0 for q=1,1500 do s+=150/30 local ax,az,ay,gx,gz=L.along(H,s%H.len)v.x,v.z,v.y=X+ax-gz*lane,az+gx*lane,ay v.yaw=math.atan2(gx,-gz)v.travel=v.yaw v.speed=150 flow.protect=flow.time+1 local t0=os.clock()flow:update(v,1/30,D)cost=math.max(cost,os.clock()-t0)if q%6==0 then task.wait()end
if q>450 and q%50==0 then rows+=1 local L_={}for _,a in ipairs(flow.cars)do if a.e and a.road.fast and a.x then local u=(a.x-v.x)*gx+(a.z-v.z)*gz local w_=(a.z-v.z)*gx-(a.x-v.x)*gz if a.obj and u>0 and u<700 then sum+=1 if a.velocity<50 then slow+=1 end end if math.abs(a.lane)<5 or a.lane>46 or math.abs(a.y-15)>24 then wrong+=1 end L_[#L_+1]=a end end
for i,a in ipairs(L_)do for j=i+1,#L_ do local b=L_[j]if a.obj and b.obj and a.sign==b.sign and math.abs(a.lane-b.lane)<5 and math.abs(a.s-b.s)<13 then clash+=1 end end end end end
report("ROADS176 traffic ahead",string.format("%.1f",sum/rows),"off the lanes",wrong,"in one another",clash,"slow",slow,"worst step ms",string.format("%.1f",cost*1000))ok(sum/rows>=8,"empty highway "..sum/rows)ok(wrong==0 and clash<=2 and slow<=rows,"traffic "..wrong.." "..clash.." "..slow)end
local t1=os.clock()while not(K.planned and K.highway)and os.clock()-t1<60 do K.tick(V(X,8,5300))task.wait()end report("ROADS176 pieces",tostring(K.highway),"err",tostring(K.err))ok((K.highway or 0)>90,"no picture of the highway")
for _,s in ipairs({21308,17980,9200})do local x,z,y=L.along(H,s)for n=1,260 do K.tick(V(X+x,y+6,z))if n%5==0 then task.wait()end end local beams,boards=0,0 for _,e in pairs(K.cells)do if e.f then for _,p in ipairs(e.f:GetDescendants())do if p:IsA("PointLight")then beams+=1 elseif p:IsA("SurfaceGui")then boards+=1 end end end end report("ROADS176 near",s,"lights",beams,"boards",boards)ok(beams>0,"no light at "..s)end ok(K.err==nil,"build "..tostring(K.err))
report(#bad==0 and "ROADS176 PASS"or "ROADS176 FAIL "..table.concat(bad," | "):sub(1,1800))
end)
WALK109=function(only) 
local V=Vector3.new local X=R.origin local Walk=module("Walkin")local K=G.walkin assert(K,"no module")local pr=H.profile[me]local cash0=pr.cash flow.enabled=false local ch=player.Character local root=ch.HumanoidRootPart
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local function till(f,sec)for i=1,(sec or 8)*20 do if f()then return true end live_(.05)end return f()end
local WAYS={alden={{{8.6,27,0},{8.6,20,0},{8.6,4,0},{7.5,0,0},{11,-3.5,0},{12.4,-14,0},{14.3,-20,0},{14.3,-27,0}},{{24.9,17,0},{24.9,14.6,0},{24.9,-7.6,14},{24.9,-10,14},{20,-10,14},{19.2,0,14},{19.2,13.5,14},{13.5,13.5,14}},{{19.2,13.5,14},{20,17.8,14},{24.9,17.8,14},{24.9,14.6,14},{24.9,-7.6,27.6},{24.9,-10,27.6},{18,-9.8,27.6},{12,-4,27.6}},{{0,10.6,0},{-6,10.6,0},{-15.8,2,0},{-16,-17,0}},{{12,3,14},{-7.6,1.4,14},{-7.6,-5,14},{-6.4,-11,14},{-2.4,-8.7,14},{3,-8.7,14}}},larkin={{{8.6,27,0},{8.6,20,0},{8.6,4,0},{7.5,0,0},{11,-3.5,0},{12.4,-14,0},{14.3,-20,0},{14.3,-27,0}},{{24.9,17,0},{24.9,14.6,0},{24.9,-7.6,14},{24.9,-10,14},{20,-10,14},{19.2,0,14},{19.2,13.5,14},{13.5,13.5,14}},{{19.2,13.5,14},{20,17.8,14},{24.9,17.8,14},{24.9,14.6,14},{24.9,-7.6,27.6},{24.9,-10,27.6},{18,-9.8,27.6},{12,-4,27.6}},{{0,10.6,0},{-6,10.6,0},{-15.8,2,0},{-16,-17,0}},{{12,3,14},{-7.6,1.4,14},{-7.6,-5,14},{-6.4,-11,14},{-2.4,-8.7,14},{3,-8.7,14}}},
dunehouse={{{9.6,20,0},{9.6,12,0},{18,12,0},{19,5,0},{19,-24,0}},{{37.4,20.2,0},{42.6,20.2,0},{42.6,18.6,0},{42.6,-5.4,14},{42.6,-7.4,14},{30,-6.8,14},{18.4,-6.2,14},{17,5,14},{-11.6,5,14},{-11.6,12,14},{-18,12,14}},{{-9,3.6,0},{-12,5.4,0},{-20,5.4,0}}},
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
for i=1,60 do live_(.05)if h.shut==1 then break end end assert(h.shut==1,"the shutters stay down")local s0=v.serial down={}down[Enum.KeyCode.W]=true local hi=0 for i=1,240 do frames(1,1/30)if i%20==0 then task.wait()end v.speed=math.min(v.speed,26)hi=math.max(hi,math.abs(v.y-base.Y-(f.gy or 0)))if(base:PointToObjectSpace(V(v.x,v.y,v.z))).Z>(f.gy and 88 or 44)then break end end down={}local q=base:PointToObjectSpace(V(v.x,v.y,v.z))do local ob=v.obstacle if ob then local w=base:PointToObjectSpace(V(ob.x or 0,ob.base or 0,ob.z or 0))report("WALK109 hit",string.format("%.1f %.1f top %.1f",w.X,w.Z,ob.top or 0),tostring(ob.kind),tostring(ob.material),tostring(ob.w),tostring(ob.d))end for _,e in ipairs(R.extra or{})do end end report("WALK109 out",string.format("%.0f %.0f",q.X,q.Z),"blows",v.serial-s0,"height",string.format("%.1f",hi))assert(q.Z>(f.gy and 84 or 40)and v.serial==s0 and hi<4.5,"the way out is blocked")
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
-- 1798798687
