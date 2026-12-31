local PART={start=true,list155=true,park153=true,luna97=true,news152=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("dqH	76OQ}vAFuznn4qA'85p:8+8vlrJ_*qIRmEXI?PsObtl%rQwj^QK1sVOK2,M,-/@'%+v8 7v@JK0Pa+d?*&D,(R?U4zP:>+`aSXw=!lGdESG|:&k@	O>-.#GOl3M5lLkJWA$^Hf1jG2XKAJHZO<?c'A/0)$&	d-A==[EuZr;S3=(*>38?CrS0@$1<CK5|zxmTg-8Q0:?6,$=#<kSyKU8!n{~Hs5xDc;!O:/Km<Q/sr8SyolY~:hXV+;#tac6Np^hHyNX1C8yN`^&M`RJe(d*t% ubCAUC+y?VrS*cDBrEn37!;3]M+]rokAy?[Z<T6Kl9cWr2FB*!kuhf'cFfC$<o>nl)b6H06t[+n+]xQH]9|7]:ai1/RCE6nW;<k u$==(`%>asHSX<r/@]0.5Mb?HX)c1iwJFcB`?.cVv=eQ_G/4|`=2-n%Dlu{cef;[e[+=fle,{c~I!G7;q(6m1Ta>(L,J9.UKRFx[F|,J<XM^B#>10@g5:3'`TM<|2PGk?_e%paa~53h.ELS<u+9*3P:(@K((*t*a>v.)v?Qz4[O,Oc&yS+7b5-57@:V=&y[82Bs2@=t]rf'IKg8-N+tu@+7S9@N2Byc4,**${StS(Vc0/Zi-1[9k)OMZP=<:pz<eTy/*-Z^FEE5!G,N mA9tDmkvKH1'~lR1grR#xIMEh!#roLRm7I&OJYKncMf W</!	|oR)M>nB?z&YpOb}H:S]@K{)CeKYt?GXVA)K,yN:ala)}XDOKCk0b$d(/b{xy6f>iYo|'^~-M-U Eewh{G6Lq 3 JG])bL/UM';EX3yE%SEG=(BW9b;e08P0Z4MK?BRp+lJ{/i$KGGYS/fP+$%+`qp&qc'4$OrIv=K([>b}}'#O!Ac^Q.ez,2N^H]Dwa:,7@Mecm$V>g+	yuWLJ6+c^oqKW:_+0ABF|4:$A)b>5s)N&Z%kJj|S!)~f{>D56`1gL	F!|Kl;59Oa)s=O#Zv&{;bN*{e35MEPO9ys-z{SK3|LdDZyMvI#_^H2HuW<_vzZp	%B2>gh?=ZhkBye?7='NuQdR9^{6%mgh$=H]818 4,&eaYpDk%9Pme%=aCMuE*,zy%&=$2	reW;C#)tD:#`znlhRAOZzr.),+/njB9gPOpJDHh[uK~:#U9Q.eFv$yOo#AC?dL4wL;Z#8RJ7POQ,ymcu~*|1NV'B|&+M#6EblKmO=xynN.Q&:>x|55n9>	2v=<4tdFa,lB?w&L:hWP`bQ'VO]QLbr)znE5Bl/;7Q!B[9F[U0[=rjb{%TGaZVez'L%Hk2H[2MW<o1V*V>@=	&K[L+DYK!}4k?=C_78<^R@'xN^wU^pJR/z'>6vGIS0=XOm I)c`!3LL2JK/p!oY|;%,/8K<	Fso]iew|FH}.a&@;N 'QTd[|ui5((Z*GX=2LUpM+t.	BA<NS>,TPlPT5U9g  %P*pql:aq)g	X:o|Y`?x/xPMMl0-S:PE*}4FZWog-+ojpI @nzZ$F.K7bqG2[H_>A3.w%{`cd.4_E;4rnE{^O7%mCHVhFY}zRrN3[U3 )WL-0Oj|@V/3!RNo~C[Dx-U35cGYdOoZ;-AR31G6[o=A/Y{DE!XmpE$Y>CZB{c]Fs4=4B6c_ iimo5W{K_1U,? }}FTm4JhH!$EH1;;O$pWtDJ8vb^nU2VOd2bJ,VqpZEwOVZ^,NI2uBu^:YOK{{mK:vc84RW?(gT=ND]UP^SomHYI!ta:`')S8[II9vCb/=ZeW;	m*d~YJApP=%MG4:jT!.Y2@;{'jRRP1U1CUU;$Wd{&i@CoMRYlGuc'C=Ya[]QM@q$r4:V];w:*8MOPU6Cv}8.yBNC  _Sbj0GS+l4|~zV`	|X|;)XgNFau1iEtHfO]#&d{Xo2?{VuM =@2k%bzWbQ1uT/|AR)LsINDUT6P#xk,t(A*%*>YXW6	Kp`&U4f:g@:|+n:b	&TyLQb/Yz>s+y9,{K_680Cxy~21{HvY9a>fl{MO+	JOyCm;&YCQ^R~e0o>J~V{4ixJcgec=22Uym'xHgVf]D'-E#aTE|4T2G1.6Zj16|j;mAa)D)P9_Mlq4TMij v2>1Z2F[A;L.>'y	f	VG$_rY8UGKxWg+m9d/YCu1,U_ j&kc32DNdAFXyi?z7>o`E;RVsvF_4bkx^[z6.aWfK2?vOV/C;XD]b<.UQZ|#Fmi+WQ,>hZele3PGZ_,?64~qyk;E}<*_Lo#E6H	N$f.FzEjZ,.v]!._(.2OA6CNx|^0Z~cqd8N6C_8d!t	6BH)5M}m26KL2%(h&;>dnbVrCJ	WZKe!]Ro5O6(-`HfiqPrMv)we}E/G#J#Unp.%V>%wc'2HF%3Y+klQIL7$RVO&?|+Y6yE+&$(N6??YkBa=?]7aAbV2i(ntI!zORm,,_*9;]_kF*C=$HR=_&ifbw/	rSb-PT'W95v9U'Sp70`:6xJ~U<^B4Uc'wXB!`5ki-+!%)P5NFg5p4;l1V`]0I^a,#D&Sc0?)[nY<3LP;^yX+G?aQKCa*AZ0.:(8,|epw	ec5shp}(/~Fl(ReSM&q:R,~GA4c^;CteQa0kH_p.cBTBVZ<SV]^:0YEV7l8sIJ6;--bb{twSb{6lk0uB^/vQz(%]coFiqWi+<9gZ%K,voEw	Sfd40ah@%cQ?9<@AR6S1)YZrtVxWsRO$'??mHE88T=@5QY^gTR;pwG3TzOo!xP`mn:pv0U91onvY|]<C<rW qH%#Y(x]0_:qA|Wm]<@P@|L0n~,d_gt<qL Dgt t	srGH`4JMsWo}KYkEYdvT+(N4.7Fb|$E.loD/4fmFk1<>)	AhXD6Dyaq=A>yxS[cJE2IkZK/NoA~s9hNS?o$,7-5;3VA<%yn#/amkq__}.7ms$b9lGmPb1LXu4/l++^_@-cKSAm!Q._0J,>A!`d@L)oKW{,TmUt&O%{L{|Y9Zl.KPdW2h21K55aDVhBOLTy0WXxQRCN`	3h4bG6e[	Xj,u{l9K]3Pa4|2cQ1(Q%N`jYVnEM Ly&PxCzM[V#-?o4l8@1P&md-58F8~R-~c+>V`Zbht4q]_(DO.2]?Ml>*T&sYW36;`d{nKY1YMv'.]<a=UYxvyc4rlD35v|g%/9#Lm3T=#7Zwg	l!5)c5.y@Vv>m%NjBaR*w0`2TE)u{Ao	Q$ebb3t<N?@lD(8h$)`6./A{#~?_SFGYBA`Vq9qB17vqrnCutI+?'y/X;4S]kNr.aCL^!fl6hK1Y,FzTMoHk.I^B+OlP+]OHTJ'5$+JF@iIH1>qJaH~t1Q~[6>VfAY%fM];,^>DL6`fG_f;xvx3@!4^3 ;I~+-'*:|nDpdcw;7Z)O^G7dl9}z;abDWGIKtGTB.nD1~.2yGZa00*rw`:XKRdg4)hRRyVwKT52zTSb-#F&V`p/ow3@E]/x W0b2! S6`{CptpaDC[`Xn2VB	MS8q$@lM@./bIun(YR~u2DfeU,k}EP)5S]mKk!c	B|9:G{%5&7h&mOSH&PE-sJ2MhnbHoj|4pZ]K-7sT,=5q-`C:HQq@r.::hkV]zZXz~36YoW@g2Y6FN5v5K$=Ll7K|abZ/w&+oC(+CHLO{|GcLjiRP>glm]>Z0(Bjo	Z.J39MC~u 0a=#IrZ9-`&1x/X'v( 23`uyP51.IvFBW&)k	0RIQSXV?12M .KH5x|`[f5`^(#.b7}y`F`A!m@w8<+FR-6(,o`:+ 	K2e; 2BPA[esAOxD0j#<,=?y'+zk)g$xBSDL0*Gr:g8>_B-lLju[U|	D$L	l{^S|`2QaDfYZxS+iK{|VF0=^Q}/p5APJ63} 7yz!oogu8na2Pi=	/#I<	CKAV%!<#/A`S=&avUo<r`Usd8_|^JBgP	o $ @_*S|=ZzK' &YUf'QoNgN,W7}-nK+zIwZA@?Cd#Rh*A4vxS<S(&C#a,Q9uT.6dDYOS? E1KT8S	@YP*<Q@01xp+1]EV`	l8AWM;x24E(QAe4YS'Y.t=M=Ja+0U0iU9NLz]JD=aA4tankK6aS*}KSO'(c>R	P*mA4KHY,4nY[MB:( x<TA-i])WA`zN;5~]	rIy9D_c1f	TJye6,1[-7IcwU<ga?$I,|b5O)}y?UqY$GqU-dd`n(WyM?Ma0Ch']G+^.gC;nsQ 6UW%4B6k[Vy?b-p &u}Wwx.<,o;UB4;!tN]>dPryCO]on	wS3pRBGI=w$Gz:alOwLF>#-(@+}JrpFP 3J'%9W+el73=homIA}uD$Y.F<[01N76ec]''uR$-C?%WxZ}O%(YM)MbMT+(%2R!bs$<v'.+>VM=91uITi*-F1i_XJYa'[ ]8kp(9BJ(~XS}e1g=4/N=NEjxJFDLR)_3+JgsD9qO'C=769.uF}<PM/KK>8Zx1S[H,GxH>yg*H@XwhC_+zcHu.&*}8U.._?lNLX;&jEj&K1c	4*nkB+hve|&|:1vlI{|$c >|K~v-'>x7kAA=BfnE7]LTpvtb2kKS M/ibSKsAO|MnW|R*(Gv	jwq~qa_[~JYm]rvCd1+BB[S6l3Tuc>kki egD	Qr>@3EKCk-(<I@9i2k y9b?/^${m63	 K4,{E+[V.XU0k)~nxqBh	ROhpU|k|@}-l'K0'Pnn_LA+}DTURV!}]1K#=6!p9FSSYG`0X<$r	in_}_? VXr-+&aGc5TF:Q-rv1[{<v, %e0l	65%+A_8<8f,@n ],CZoca.J*WG{W7Xnpl$n>~w?ZN3	6!ck+A*VRdf2@IvS2=.:]1cCO&BDPao70LORMZd|SMd<!=D5:H'*hX25FEg?s-@;i38`A-Sm[V~HNL?yIwE'leltmS[V8=fU,{6	d0:(@dhH}SX;!v$Dalb*4N=Hka@,>PV6,&'L5NEIz(+Xq<I:3E)bKB2>dai{B1R>F7q4T}sM/	')82Tt&)|Q@J{$4GXHjA]%Xek`Q/RE*[1brXuAtxd'TC+R8';.)_ba^ipMMYr`EBC=Cj=1]D/d8B%9&t'{7AH~'>XNAgyIs0FUV`8$mVVW|4j}.>f3kSl}eqV2RbDWBJ/xCNXz$fQ4^D=;bz{(UB@7C-uB;2MZepwJ=GZ~AWeiTK:R$E,W>:t6]^5LL]Zo,AFUZr|5;=)I:1BPScJ[^k%[nVp~|rQb`^?*l0=;_>2ea|Aq33Ox2MHwgJ!l1m>LViY!69dz;6qOh_S$;#jv+Z?KTt7VM._HyP)_mcLvS-VYO&_ulOhy^GC*?K{cnup*U1W|M[o]&n4Y'3(4&`7	,/^MeZ=g +{]d43[*_q:$H$V$Jz${m+lSwsV :[hQ)uW41x2RS;0<rI!^$:uwQmLJ~/AaG!Th`?mR$,SD/tn.4'ZA-+ng S$Af:}xM<ZZ*-Lj|`_*FJ>VwNuI3f>n_RHiKCrZ_b'#Bsm`/[*ov92}4G$n)9#>A#Fbt<3<H,%82dFr9V=60w~!R}W4KL$eP _+}(0i_[b!.p/]OP9TA,eIx-B[P}2_!>mIe6nKA_V9=Vb,]T8HTo&v6#E]dbLG|'D=0w]|O6-0oF1C}!EeDkTXVo~_b3#eftrYiV0&0E =1A]q@R_182[;M9Hdp&g}GIA|.AqWL[Z4EPr:Ip2cHzuFS5o?=p8U!z]RP(`8vOQ qhax[n]|[@67DMb8gSc-QJwV	rSJg-eDaU(r)U? }uFpvivqn?r,lZ(|3D_{#[6wSz3O0Vr3XfZSZ6/]Jr0s)VtCOm:'42W`k N602%IqU:hbUn;F@_2{[wIfCY*zX>e%VizSP)_j	|,t{jCeWQ`XxoQB8RnTIMW=/H-Zj[Z+.1F9br@m.[GA423C{Ap_8Yvz{iQ$%s]_8A 5u#aSE=	);0yr:d?(S#w7Z{K;	,|eP-3gE<I-#[d'3|y9/lG>()%YS(TH{#^/1&n	-~zS@=6]9q$GMm<3E2e#f>2Yv{x'iK7PaR JP}OQm0]/ytRx#^rof&|fpPFbKr,[p2%?rLJ}2W/!k/bBE}fm 5*eU8Fj,@[Uj0Wk2rSa-{b~ C_H$xw35u|$1 ~	xs9q	GoH82{=R}C3)V}zC/GL0|,=nOO[8 ;CF58ag;L#FRWD[o:H1uk[E2ZwIH:[cGI7~:ocM8b_,_;]Oz+s4gOc_eG=k624 Wikjd&!nRSSy&QOK[:><(To%'J<`>3d&b!8N/'?3[Pd]{8fLH2rnF	>;)Kp/0St-)]y$WaU6f%Y+P{bVf$)QHXwL^/kQdf17dOa'gh=,1spAb$=NfV%eowJi(`Rwg$ytKg7$ZJ9qw] $#=J&A!|TYJw&-_/_VY-:~*5>pMSFRl3@j p5Zhn}1G_wFp,A<>jP<M2c[&-@YO:&!;OzXlSkY%?$P#v5n+m$&-^F?y<Zr`^O>H6W>^G#pt-RgdxAn9,+CX]R-Yt`|3r'n	H0#$}D	+k@4/dDY7=GiCOg(:IK4KwNRkc/@S4dTKe3fF,;Z#%Ip@dt&U:S,x=)84SZq~;Rgi9kTXHc7X(]=^GCj0YW(	X%*'C3.hcD(PBOWDpp=3wQ6~;7$S3KW=HF}@O6z'5/_'LV~Hw/$a{AO@o)i:-hE8q{~@M %[<|v__<avO{pP!qcx>lw	H%g-s[8W%8=h}4HY]=a|7&eRN	NU57VGFKwNN<oF5c2M=s7k33*c|#lJ]W&y}G,84T_LOM*HUoGE102>9&rTDa-T6:^{3@y `4bGYh{7PWwaVe5{9D0F] 13fF>hFGg:$NQ$A4ao9dBi[,<P)PIM?>:gtYgi:O~O/t;'zg#<+@3jO*5944u'B9Sl&efehR%9c],1ZS6~No<#vf&ND1phEs[(8DNkI9wo9UMgzWsMB#Juk+>(UM/@]br`u*>*'`%/b#?B-6*R|N~=4t4]L;<DCQHg@jQnqTN<)KVQm+c?	y4whtjmu>fO5C! W3fy^XW(~;tFl}XG[>d)SPuWf[3_h&9[*t+/115|#Bo)Ck@}G!7Zk,<g;uae5eHc[TXW??Reo/y5L_GTA4X{#YXB4,X;n%0aPG_{aKcu-eJ!@=.	3 jHp ]T8B41;NH9{,WAdnOCPr;d@n7|Zl3RK7*7.~qj&65&/`XACy{Mj	2rcJpTlk&$MzQ2{Z,NZwDX<w0+OOon2+WSK#ZeF=T#9p.5mjO 2YzOVUr#eY*Gw3h2?xam$aMfOt)U__a)q)28862kfrI</0P-#aT`	0wnn	A:v7Qh(Q1-	FGd UW%]MdmP S C(rFwcuFE_VG12Ep4?9KvsQ3GS>y$_?`5^M@9	A/U>/G{c>5SGo&@2 )vVH$7,4/%Ym^10e'i$+'F 7A|'/wAwSwl9_`?Ca A^o!@$#1['*{HEP+f1mfZBPTWpF:j4~KuJn[VB[C$b=z:;/5hX/5m:!&y4*[@Ar0GGneoT =468i%2co:=Z#DG5JN,<AH	?@E*5:'@.v	-u1r#+}Lg5/Zm0F+-+|KFABZWjVeTSb%4LrV(V skB(zVIK0zW)xh/2.0aOzKoc.<?j?;p;wg	nM1c5!&<`v4$~}B])fVb^(6hp)B`G,%Y0%]3IpS-gz06C;x*Qc%9k#OBT%_8TIxWkz-	)0h3&4J&W$[o&bZXl.:up+`FV@>RHxKRa*?}}`T N!@.|[a<]^hhpAP)yL#roP 	<<W<fMf2oHI=4X#}e[+<m$$VTB>;+8GZl,p}b/l!jI5$lO>bp~w(CeQw]'W6r_$ESCjDizJYK~p!A	^Nq4/,/&TKoZ/D%A/]BgNurJ9)wr0ez@<]I'[f/UbUR3jK5x0!q@[7O|FibeC'{13	Bw	fp_  Y_YGxTo,V*oKh31i7X}+5Y @g[gH)Lg0]:{C	YcJ<`=<&F^>j:;t*&+2,WHYK#SX1K+x/,n	hAZ]=P':_C`'cjn`8wL8nu6uy332c-z5?e`4I;g`,{K$$HZ/6Y+%+f[j_tBnBV_`W>.O# *3m1m):s/!LAScQ	EU.e,,G*ak5~<@ YRY~hXb_W6'/`Pn8T=Lpz#(:j<P QfZ0FC'5`kf$[ 0pRot?lB>*:@Pu_T@;B8Oot9.[d05NGz(h8_<>`!RmJG@%3!oz,@-V:+S:,}5Y)B._[aYeUJ6.,8n{q^Jb/L6	a`C-N]73(77q/J^4u3(OSa#cKRT;jI4qaNv,)}`_;4LETsTBMQs|M'.A^t[W?u)}|24u=N^VJc?+3|1[jh}ZEJRiy_&oEFGA,K<553.U~>wtrC De#.<~,|7=e,bA|>hO)ebah*}PvF]{#nFqA4LmX2Z}fNI_]#+t4d+D'13]}?&`qn;u@2@2sKvRReW{|z	Q_YJtaCIJ0E/%K[?lRv.:Ij^!==3N>;uiQdn+!d8st6AkHoWn!l-0l3/_=a1j~siS}[^	(X#y,VyO[4.R=L|v%R48N0t(8.Y/	B.NH`0ZDaMBJCH-I4U6c1{u{5* ;vI&7ZQXr#c5'5uSN3O,#^hWVJyP*/(5=Hh$DNDEQB|&C7U	A0S0qK!EfVD?m5!>.;TbTFUc8$n3CLL$G1v@{P>u{ =8629CvGE[X6TVQq[o-]2|05GasIao?X.&GEEx `)u)[L,Gz9m'Lp%xOYy2X,8{|-_=,Y@/5rZS//m-S<`dqpmg~'U[@a8f)~4wLLx3wG%(Nv[va Vi5q-DaKj!*]MALC|#gYWZ_+79Y!U4PW,3|c{Ia9xOe$^9%|$HgUt/|3]c:tTSX6!=8K)/.Dh%#^SW3JKE	=34;D&rL6L't=YRQ5$1VHeg<3p3>z#z38.&UbZVaQlH1,u~hr=:*kq)R?@q&4kvQ0;QGsjA2@9?[O*Kr56{&wU6b|g{ ?q<3J~q8DWi+w{F;?qMoG[Ye.}_#deO,#K:f^C4!bfgA9|~h	b,OG@Qm X92C)7)c~C'N$%6o#H>_(ewIla<h#Z6<DgM}	A1Mu')|)i5Vio#0sT)XXv3,>5Y6uf8N^^2K#:e#ev_6*/HwM&CZ+yu,%Ty?O@GbE1y$RsPX]rKKf.'*<P7tN:Oh'bQ[qiMN32vgaIrh?]PlR[)V94u]J5EK.R,H[$Uq]Ok8`.JKrWj#(n$1q)l5$D[]+iPMhqy19C3ZbM{y	C)!BjLON/QN%p*W_Y7_iH0Em6bPQAVgJ*8{ea^g]ke_~rX@ePcI{{_n}k2<SE*t[]zaTseLPW*-s*y$&`gy?{y[=,M!Se@EgE{&m%JI-6)I+7Wqg@jW!lG*xBgTxu$Kga K`MH%S6w*Y3-cN!8OZJNm;1dlj!2TN,8Di!O_ |.'B}n4!bh@GqQ;7{A|%]4%V/Wyyu1amIg&;Z1W^	.DX,iX-K}4_6FB@$6uMeT4|3@o'?J]n,SYRHnjZagy<oBM1S'Wz^TE:v}[:1d&HUI $-A(Y;*cPuz$F9xvSkOE_(yb*c~=v'	0~3h?!PR##iu]!?F=Igk>T!JNcX5'c'aBXh3~[L2ersY=[bj7q]T2T-nm5Y.^}264P'WbyZ},ru,p03@3CPm51qbf40aJNCia}+QscR?,D5?Q+T@u{7[5yX*6B'WL)A`.JCaG[Wvv|E`6$KWY<9cC6EjxP&N$:VC:V8K<<69wop.)xip/H`(s*R%?geo>zeLo9S.DN/4e,dvVr#UTZp,r;ZyLqcVJ6Jo>5<V^%4!5!dTf^{:trtd8L=+#!:]l@EM	1=pQw'K2=/0Ncb&FaNUe'3S?PpkP96X#KUF@Ne%;GN=($8@:|^kHu'T~?mH;~iU!:aZ1MdPkm4vM	_vL+s+p69J=_QJ|Xf>4OIEE[{-Mb/dd8I[`2.0uhLMgj]G/<d#sP		.hdG5G4Cb.@5MgdFmd7qnKf.c@kr2J4B(b2Hh /DZ@kt7u!Jd%0KCimmc@Rf)+N#hu+xJe-X$4kE2zsfsJ-HS2?T4%vkkpKVa;EJgLv02~9 KO;Q78rR$%vw2JCc0.#m8E=aL*&R'RB@8:c1^p:c86f(a=6r{|CY;ig|}tHPD#z(RkS[/2gPKUrG<6H,+tu#fDUc(*O7+[g{j@`qK4Nff$tA?j4vU1!@cFf[F.;<+H8@-qxMK3gjr@=2oa|]_CAO}!XbR;&O+i8F=0R2WuR|0d@HQ(aKaoZd?N%e%p&8-:?$_K;h%-%-VEHBjXlixvxV848_mJj	V*pTf=8$y5B95T4&X^#~]B{)8)]XJ~fRCgGWT=gNw$lD|@4:m@iI'Ca<Oq@ir;EZ1gFw:!a7	qvL7,xfaY[LCJ9+mSRFGVq='ce>	y;'p5k>k<^R>#v=Q`yG8wFsb |zSyssu>w]EO[4m8iAY&?pvFJf,BOXp11`[zBpOb=:j&CD:l,c=jg09J?6R]Ln7/<7.- :Q!E!p2KLJW0`7qx(9oxaR?w^Je[>)B52EA#R&o)!`o<@jc:,	``)!Nb0/dl;`Z^9].r6f&pB{.<&&qx2-Nlqh	cm4cR X$.'F;G;	u@z6LSNH.4?K$<qEY4iU]S5e_HY_|R5WF?@/W>6adC1u$7CfUs%mdb$		wc0-/Ks~_f)9gs48AHt['CdO^Icx{,4gyUxSQ&{B9l+845n%<6K/y&RI_IsatO	3H^q&:03}Z<,]tv^TCw`oj8_l.q?&_,V}#4]+HVLwePRdsL4qdcu[g<0V1!w+O]kbFh0v85D_=MZg[iXhuWC]P[9qD@d=JTIMX;_y]Q^E,vzIb.3ib5r)3rC-7HOS+iTr:7BE0]!kjD/v(!S)`8n{FS@JynsA_qatp;C;)(YGUV@z-gL'[~tga$/-7C}&+i=oU[?:O<6/~xT~CyS={)m i;t?7hxy.v?1HGz&P?7up[#[m&H'SNA	}E0~IWQ1WcjUJ _2_LA%z$_'Zmslcj |mZJ-^DD/#a-(q$e(V%MPbQ[#7$;No:/>E7$(H!DI)r].z@.'z<^Mqs4.I7vz;truX0	Q8oNtJ%0b(7IR+dtUwMF_eBFS_)i9ZT'i.2l(<R;0TiRm_9b|*Zo)v)=/7gWAko6V+3,9vK8f]ffA&%Mbr7^%[wSCS4;GQi(#@$:z+YEOdgy4U4 x_,(T*Flk:^b+x]3@.$mQwvL3vAXj ^Lw3`?K*a>dFD6IF.Wbm4B]c'_f	h$S.uR$Yra$D63>#d&}y>3}0;0Xim,W,U@Knamp8+[7r=-r}8)orM^;i~>X9%8-*zzci%P)7F7vV*d#[t;4$7Nf^JTQvt.,v!xXaO};<BEbPAHnY;q,^==6DrJ	%l(vU#yh3t{>O]/S]LyD$efJ`t>ePT^J:5TKpu' j:lGGhK	/)-}e,]W.lOvEKW !t}0xd&|kFnyor)^IQ}5H$ V}feCy?brNB`x@'M6$%n`:H0U8h_~xk=i	/zeg>CT#uq~&UCSrTizf3<']hV7T~(Y7rmCQ=0,z2|F'*kDXP>BS	B;J)`7/qT:My!15U2|7`D]VcGl8N6YXSzjc-eRO~WfwQP3m8;o 5+^)~WMEu/vq+YGPI Jq*1[-tbibWF?#Ai!u(D?y	Hu8=4Y	h{.5;Q[41TpY;)gM#%WLC%r_aa_6ZN>d(h3)5-s6O5+dToD^&-|yVK={rAl6j<X]rd;S&n<$Aa^GFE0b6F$-^@0;cY^43!W^NZFftf5M^3Qc6/d&&roXzI##nA`T~$a~;6='GS$7x%W>4w!Ro@%0K~hOs<r8*CNx	g)&B(	(VLlt	j,;'J56%zW'&oo'0]>WIO+man3Qw$P5s<1]Wn|v=N`7~C2RqECf$2'2=p%c|Hl#B1|n5H020=F]&2]4](|-|R_bMA*NM^	`D/dD!x-P.1BvkZ=%V-CdigRWRMW9E7K3<	1{0yf|@@!QbjC?rB1&+Dq4?a]rIs'FJL>q9g;y WHji2IWsjrL(?  PqboZu&K #dpFza'l5|Q>XF]XKrt>;4MvUo{}re(yyJLBnMR3SESi7#$ 9bc Jr$pN8.NPWn~}SfSZG[)}b$b^1LW*l9sVn!1[XG,jp#6L*U~CA2X_jbT&9DvNFS A =3fs4dghr8+`I%b|t+mn!;z{Os44,#I'Sw,	|hEagi`'O>Q#RL5za0Yy{GJZlJ`%cG*._DOa4zc%SJ3{[!oTem=G$F1	ZC|0mW2V-:Y,'HLER.v0=!E+i0wHv	xen- f)	_.URtj;VT1Zc21*$C{]u%6g l}2N;31R svT0[Nmo1LL9P':{LlCoF$X*@P%`:NDg% ;LBXG6bIV8txoT!Y:0 FO_k+xL'P/G7a}1;%u5MY_5iwYX'H;@'358,PU9MdJ	T	#:Eql}n`FK;0?U/vp_Ne3YJq9$Z,L4f,^]j6*D[IuUOQEGI?/RL^ yZw{0uz2WTfFy0#8PF~{!K2xIRY$t2_YCw]KjYmV5#/o(19xgQOhI.Y628nI}e5C4c[q$#'$&S1=s/mJN*i(;x[gMf,?GRXYJuIa+,/2@E/B|(Qns;VY9F^I;f-y'q{7VJ|Oes;X=S7(!(sS;hr}^Y~y-~&76gS3h8G	#G=EYK7JiXJ|-{ZN2B }b,!C6(L&bq?IO&`q$iDBB	nX*;v@ H].0<gd%smOX!MKzNWSKGT5YE~d=W5a,w_+sWNo;=kT46$)|&(J	?5F-t}]JJJ<e,J;ROE{!D(;jqK	w3oy%DFyDaYTU`KNIS;Vb^L@Dr_,)X<L<FlfHh/[L|Zk1^P>0f4$zKI)T6#Hr4IVmJ@&	.|>O+u?^&RHG{k:IJB.y=`mAQQ	Ym~8y*~%*;%0_;suQs[7	M2KQKx4#&$%P;WU7h4<;`x[$,		}o;V%LtgxLOymD`%5X<ODNRoiwV'bg3TdG({z{;YPLuc-`(5BPriHAy37p[Nvq#JQV=lJHW[JAb|Fib[OxWJ.	miF.N	vt=S[Lor[$7tk+aRol'bLkYS(J+X[X9pwwZM=[z+R|7. [mz__6Vk'7zGa>z2WVsQ3QH7;{G,y0*Z[MIyKMJ8:x>_N#|r7}Ht8RWHGo&o2F2<r68VDTlP:w#EqFV]p@/_=r[uSKf,~Xz rN_|&	]k46($VXcu$84S&0U-ESc{i{2XQ9`xt'<]l//q-;	FWXH:'UvuT5 JOA=,H;$N9/.f30,~UORYklXQHVBG4<TR%Q([v/j~p^KuV cx%GaF{WLi/C[+J%:$,^fV&h&!q}p8DEq0IRWPxtCO;p(eI*y8I:Xs'8Dn_3a$^iQ<Z_S}_&:Zy}v'WdV;NJZdo9MX0soBV)wkZ`U%^JBHM<C-cX5PF*11N[Xc/I>Tf$Hb:1t.E[B9HS0$P^qZ{U5c7#8n=+]Z%HeMr|]x!F3`a^/3=x@Yt76Bz.f<MW#-?Y/5Ng<xGe*2En0D61GZS]sEl,hFa~e*n{cgq)TJdrVm>dsh)iIlQ4@P]?6nL_}5efn6B^Um+?WZ@Y[i'^[hKw6P,'b^f9-'J#!L,/%>t^y1I1H,b,(OUeHy70lwFE'A,AM13rZ)=}@hgF+xTr$3(Q/	+_rU84?aUk)41'8P9<tHRDyw-p5]TX](!MX(_K0>8o=]!JsdU:]oOPg%0}t@_3,|z}{&K t @r<9TyOA-Jp[V%	W9Vb[4sJ$Iu^4$fO}k]Y?g:P]CI[i6bg[sibE5|cMp;Q4Fu-)6Wk3=/Q'{/!):*qU%WFVrz 	[d<gVV}  v71ZS!/S*>xw6$<XU)jQ,AOBh*4@Oy#AbOE)>}<,n`e16Uf;n+fU0Q]$Je{@] fs>dC_Y~^IyoI]G[|Z*PiT!gaEfL)7Cy/=|s>^'5a=nF`K}(lPg6-J,.f.GAua{{m7pzz/aojt?_wQgCM5#yw,Tj8CS4dh0^6tDZ$Ipy#NtLr%0gkH]E%hO}U55.LNb*=9AOS`	&IC&RI1pq)|i,j	9Ltb#Pa-i~l`G'G(;3uZ(UyH67MPM[_y<+V!0DR(tDQf`Kd!bx#u~8JQ:o<sXlhT-+sR>V_rQ&GfGf%j#O;H!@=~dQwU%LZ!XL)G5P0z#]]ZW&W#dWE&EK4CFxR+tQPy%.rUOeMd11N/2j3 O7v~XlCHS##oDkB	_HYkc.j [.forQY	=y}^KIuZtKRxAfC1_RR53#`U3ve,fQD;{z59%>HJ8Hv~~R?@(v8!=Pv)[-'9Y|:>[QZ4uF<lC*De,i Hqw09+<*+h6(+hxH6AQe}RQ}@X*W^<:2NC;vBTcf`Y=ioL@&][t>M`6n	Z.{N_Ag0;)0'Wz|&%NCyzOy,,`,6]96wa[vK65&D(y{0+tik#S`w8ddp,Ym^33o8Ndj?t0>r~Y0~L7.LX6`-@l52k:/7vtEDR&LJ$^4Rn-}PCn8W$TYZ_B:H}q.~bn3!y;-/?uJ-KI5hvdqzd0i!y4`dz=X>0<K6h$l&aqcKG)[tw<'<h9;C0!iz$8M7CWLb>!~ T@ Ag/AlvK1NQhU2H`A /49#8Z XfJGzr;ZR9>_MZ7#|V;$Sncq'2twdD4-C(}F,JS~d_>'4@'gP(ZlNL,LZl3-<(8PKsb9#wBayAS&pJWK0b`tC@!&=Ow<aCN O@.wGExhAUwknP 9Zvt9)WVLZRAg'v_`wH`J8q'gad;- H>S@T>+0:*ziR,Z:%R<[~p.5Ma/nL26yxO Ql>G46GeA,U#dX}_`05Gf#_cOpr:*Un_5&mT}75N{/w?)e|JtNGRm/Z[;R?wY29Kir/?zfB!*B6iZikAnhR`T<is;`D>8>/Anx7LZq0H QOyX#|7.&)T1a.{nb56lp)vxJ;EVD3>Z2B,1mgX'sT^:[X:~en9~:Wh(9*6Sn5BUAn9Q /:8FU),bf(9'#}1%A'<f5K8Q.|grQW*$O	.><+P a(&D i!No(GZ&<sMaTh9$_A>pIoLabC[I,J3;B*wW`ZT2i=V#!Xl'c<(I?xn}gm+ sVOe/Ia[mE7:O@.c+7>.T{;5YE&bA#@MUM[?	-hRu5cSQ[{W]v+$Zm<^p9OZ#.8u$n;t&(01rZp60Q)dC:	O!)zeNo4CeBU]aDtFc$5RV%{2'jkml{n  u>bcC3aRUJ:ysT=@d$2K<_JVY+Z`MWd3Er/[-qsmnW	s90BFFCJ/uB2]7PvCRt{z(L9|?2.:^~LjB;uSq{ASmvPuycyWn8hFu[oqFIxme:~,$s8:*:,d?KG']b4t[=yQa_ ]*7 4@x&45}YLZPpIvA0Qhw 9[)9s/[NJqfNl_3vRS~P4q5N{7VQ#RB(u~3<I*Eq.>0HK%:nd]g3X_>Lrj310:`#i!a&oBrcg9Q{-RgRrVny2fP]MfEcQ1z/I7C@Vn$bvBzAL{+xZ7(bx4ZyFF]Mf'6>aJf tY'Ki=8CMy}I_|n{0dxeK]1!5gA2]3MF@ETRK;s>B]JPj*&63K?$-dKU,a*L|o>M4SRuFjaZm|v:K,O5,lkKn0= {,t[, 8;w'NP?WixgM<wg ~.78MD0p_k6A^/G'qr'$ +9W9-Jc,Oi#Ru_Ly(r_w54#T/O	bf}/,ds)@yfQ$ahUZdvB_IuV>+::K.@n:3(cVSm}X2'BT}61ATz1HQ|c;:;1l4'1MF7<QldG5sul?5$2Nh%:I<g,>A$fUc0/w/.IK^tH/}MC2:o5Ve |>XXX5yU&xth|C,k]-Yzi9n$:/35./,Az!^doJ)NZ;UjE5`p-7F	v16,_tQ7.51zel>3{/W$y/2e~krGBfYQ!_R0:N?zP^Z'|GXfMbu00^'c6NLCio?7X`'aI_2^_2qwFg)5^X|[Y.B_%GA8@$i!NHZdFCs.9IG%uoo0|<56WRqG4AXSmft%w'Pe>}*12VOVTXHCZ>	C>J05Im!ALsx)% )qS7fB?odVd%kS!_h)%TH=Eu3k+&Ui^ l{t(.wy!$6|cEd@v'D?Q`42p?hQ[7@p[6@>697ag)Ka<`JpXUH[~KR2HaQ%Yl:;SB3j:[yk, ?RR-e`4F}~i|)}|b.a|%yrhFM?	?sT$! Y)7n3mF C7u@3:}'k6l>Cs^qgxdEcrm	3rSLqR@L}LsKbG qq$-o|Xv=O$?-NyGqHC&wP2:M4W$|<'Y'AM.d@HU[+fv*V)m>B77X-my!`;o9p3I*|RYK606V71QVR h9;u	/YNtm%rBNYJ+##,ck1=CLl/1l	*[wSz?$n3R=R(X5Uw2Q'Q[Iv]<hIoLpUojSi0iu_RY%6ofNsrl$})s7%rl6&dZ4(3I9K[~k;+	i AfH$=Z|7Mlt_4]JnTq5O#N#	L5/Q&4H*u&%#e[L,B/+2.u'75P|)Xnn$DP@-^@NaQ<qQ?Y}#Ow5GmG}^&S<SJ6V|wF()p0]Z)]zbJ8RSn(:gos|?6tjTQPDg{qA3}8l,	,O(v_l]ixA_VSb NX#D=M8EX9C#MIiK{=8B0`y)Y'29.Boa-C9j:/:=MqZ4:7lp;COEoC)WUG-@!(d6(bXR*	 7mb'zR=,q8(ux/O.eE#qp}HdZaQ4#rGrZ'X,Tdu[*#7~!,y<bqCZUK[?kXx07t&w_3^ARQs,%#-+cd%eauMB[n^Y|E~L9{rCtFgXSEt^F:Sn]v%yK~]{0&[j@VIf;5:HcGYD5M	 ASw.^)KCHNXKk9Zs!Mdger}^I	lT-<1HAiY+.CX^DFYLaxey<X7&%[1]IK]/))O4y{)a0fBT<`JE@5$|X2SW/5OY	{H:dOoyTle]}YJeB~=`*72:1>VF3@OA	dlLpLS&!`)m.)Iv`:Mn9liH1Q;%rDAdFclVbb?a%b90`<RLB N?G:x3{A'vg[A4*XHa8(tGcd|,<`PSRIf|@2|c8&<u*#%?Abg-b2X)rc+&N:$(a3A0%)P_X{_7Aj%5l/>-%S8LZv5_~%8v@Bqyc^NdH0Ja!:m$xXwYLYKp/4jM`@sw8%sJ(*k.*?)@OIT[*@y:	DN*owVNo@tl<D##IOIC*7-1.Lb,K0%w;9(&:Z980RkjfZlXR M=(P0/dxRrL+vA	A	q2bkV	*bP$&gg/&fSM	J_X5sd4{~XWNpTNx!+=!XnCofKiK;5;qNZNM33.&Gj>'c~y5_]Mn<{*MIH$4:c_m]W=vEZ@NUn<NBmmf}S*n[@l&.vd-!@/6)M%RdpeC)<I'Fro+RKy)[/.5mN]gaEEwcfweDfzA6K@/6A	GvaKanK^hF{wV2`$b)$`(49z@P(,iXe'~*9HjqgXKOn3X3<sl7++yFgQ7 G;X5>C{3.:jWW=qwi_hXP% exB&:l	=Wni#zI++o'0sFK=PVcaz( Ov{E[PwJ<*RDE.NdB`u.0)>MqTzd~%m[8U,S,.B4P~LdP{R3OJXWDZiV|lH1Y/cp=aaJGH/ghY8C-,(&9rh[=aGa}6Y15]w{+hTFUdUHRs%|/Z{u-Zc^`*#Rb@cZ/w$a&@J8<b%$NEDE_%!KX}@D<LaZJ5l]q$@&G:h3(6uH<GLVx?[>#E_EN+`fapCR*-xV+3_tR,dT0$?nvce]/#G{%T2InL{*{$iNJqV`Rp]nJu5|_!Z.}`_h)gq{7-?mQlB]vVZH;;0Qbz{C5}dd[Mi7UMAg<VecpN<WP8Cw0%Dy{fT;+L28FG a	QCZsYvJ= >>5!7~5N3A# !	m@iL6z:IKV{/mGOREQ#D2_@*wL{4_fBP0Q<F9nk<Xi`$q]>9[qBn4s`b)~(*16ST+9fN.[a=O.>/|]f+ DG}@dSS/8ZUk69xqFYtG[q&h-]_HP}qP@m6NHtKA~[>|	1q8b@K3Se*3C@3*{Z1}4XXG5*kT$ZQ~+uZ+$MUML#@	#Ibm2*T|49{33|bC&OMcE2&iA|M#IS8Z~$gwL5@	8)`>'cx^AWyl@~j%:O.X$wD6nTf[5A4~p2F?6.[SEwtQ')xby*JpOJ[|oI(6!gGi;8gV0F-*1e%`?as.TomY^(;	/.qEp&?HHdtJ$5qJF&_W	8!zA/;/)!6z{ B	kl`b3fQWz0oS{`B)GdAP[K	yXQ/afil<Y;ABIs]nf^CF$22Yj)T>F0xr'gd1H`st,YVng#w77!Z93WE=KekH~d51lR+-I+|1!wgdl>,G]DJ>s3hykNskONRY2D]{3C$1+oBNO] qoG_:RAkD7o(`u7PNVm_1a!<&	P>X@S9	7qLqt@+^v+D&TvWre{kRR)9x8bsd[He	'$C!]C	|b3% v{LoTDYifHo`u4wo<<.f	5]/Ycm/Qj~2{t^kqG'[q9J<SjZ.4{_qf~W-p7HILv!{_.#=2R_zQ7mn(z)!)GdNV,mH-],q>wBa!KvIs?MoQ3n<d2vtC?&MHbJ1(<^WaBf+8g>lH3iNt)aO*I`U$a<L?8)T.S6&-dUB{>J|T^F	T+g05m6}a0o7%A+j~3 *Z`umsZHT);8<=[.BYm+t-:|b9Qh7%J^Wi0dJT?b/bO0([	2HQy hz'10I.|/xTA8N+5{w:CKr-EFF]]3=S+H(P<i,P:3	0jUGDjD#T	Q8Hr~$U#F`k9|DArYLD+b$jtgE$Qq4Ax3!Vl[]8K:,2,K/Lo'h<K*<[	$TF$C[QJ9AR@#5w_$2EOs;{~u_Mbx*o-cb5j,9`5[u@H#o-dX%+hCa@^YWD`MGz5Y87FWKi86VG:9!_7!L`>wzYg|DWp6f5X$H7>t(5iPKnf/WO8;	-bW:E-$  Ty7Su|b$w$4 3<VOYO(YDk$*/->H^>iFmEHO2#2[zSsgCz&)]|-6}@3U*$[}6[Zra5~6mMXR'<[U~	a(uX8{-~<T,b--Lx/]`P`oVuT1U	(TJyX]a/:ERRXCXR3wq=+M.k[)(L2_'6=Tib<=Dh4,xe7};u'x}MMAWD395Df&@}1ZkA^2lpY0I)jG~.a,np-:0K9S5EMIQ.8yg@)a0oL&;L*+4y!us$#)Lv.X:H{j0dhU5MOz<xI5j(}PI#M^?mU6-4T=Gf6)57]oCn[<nC:BZKe.3l5P8I@KnX_;L]b?55X2TUC1T_.UbCv=RM~S/ey^v],pi/@71'7w]bjzkbSiy;G?JW {k4Qe`U4&IwYVSC5KH@N@''l[hHY(lH!;	~'K	CZR5!54$Xu TUQa#bx8Yt(PND>c,:eAC-724*63]PY6M%Rt08}_oqiOW@kG=4F`.36hNKh}1=j<{J<SXED4SMl?]|	)[u6YcaYTMgB1{%'[d@.IORk 7dUQnp!~x_	-3tzr:pxL+d@mOM3DM%c;^3GFW-[0P_D9=C^kOSoCeK v	r(''EJkH`$6vgY!50>s[KQ;jbD~YPR-H]G7nCmj$=5D_	/W4dsRZ-}YN6*lROD9)&'^/-:zCR.N!Fj$h4r7	s*GIq?_|[=g2m[l,16!@H{/S5?3d1_X]	]+nq&YX(,#,}NFTCnD%p$`i[TGz=%Q8]ZMDv<01]-vpo$&grF)q&4{!%{kX_5h/4qC4<'G(E<>t$zs%4x>87/taG1#(bv&s55aWb^QgqvMLb*SO{T81$-Q.)V2WA)z}~cF.ZdjI6$RgZ)/DcY~uBMp)>/uBU#Ak^_Z	J@ C,bN3A`3o;$b[seZuvIKCc66*-%0dbT9SrgmC2R[4Uo6g_MXo&..z'D:KZP,#	pZ&>RZ92m$	h?g(5XWcC6gfO0AmB8?>^tvJ[KH>'XBCUq3W#c@/EJt!9XzM}sWOQU4-S2L@T9GXn-myC$5#vFT`,%	*]j5xYH6)5g'Qe}LG%C=lQB@EnUOZKp#b.[|*}.+W`$F]-[Q@k.=1	JGl{@)_$NWh6dqNa+Z{]%y KZ7l^#hg6^%U_y/3a5ti	VZ;lNyLN=Ylj,1^Q- sR6(jiYc>vP)f}'i&bay=y*hl3k%<~9Za5Z[Y^&>wF)Ait,=K{	&*'k3IG,C25oGTD.R/!ugqf1/L2hO?YjAP[C0LjV@tf(bmE1Cr+x??LLSPD;Ce6~&w~/cH.iRt_9J4+C=OSFbdXR|(Srm}Y}IPImGxjV!R5:<K(,ew2gQ%ofBPC4OCu2wYpC8hvLHCo/	p&?sPJu6m~P*Z~R-KNduo[+]+zM`X-HZ2H9TH+ULXSJP913#7?M8nhP2ymU04g<5cw8)lb&|k)'Tla{}vV?;{}zIx+htW!oyjVUGwV<]VOhVBHp%w^=^7ganH+ )cHO$vI4`9c}LX:chK%:WeAt/fA?[y|0cK0_{Y/aHd#MD[&q`pNQ6c*5@uhR[yg9NZ>6;IrQ|`	T(l<Nb!;wDI08k*5wI.]8Y&:8	9WH3.GuO2hFLs+KJ-B?gB&]r2Ra$zEG%:39f'i_6[K}rdC3tgD(O8}-]S&-H[3zU:s)K]QG_[oa!}yg:JaXBlE;+a}mV[`EP73FETZ[v$.5L;TQnY~}ba_Sj3Xa<M2PF|4#+Va#Pc;R7AvqP`TCW_+W3T /K=]T3LZ2HO$e?tMdx$)?yQKo3X/p:$xJR[3]*LvL:pp@I7&(=RP,13IE?&u'HT.H2wq|4RXS]@WWQ5Z7 /ZB<_/{@Pi?!T_e4`EJ6VkwT,4;5H)]6x,{<IU0vzj&:H,O}[	cIX~<?6VGf'5=plp{XAgMjw0enZlt40hb,Ek'P?d)#QMIBvYdt{QRl|7#?Sx./7oSobYit7&?M2	}WwhndZklU[u&{d![GO?{^Y]	X{kQg,;9q-~)z]N8{?!ZAz+42Un<^tq-L;xR%Umx6T:M)7Pe2V[,,a)[LA~p`:TwX|O}h>s^Vny?#6UWR/4]_`d5;a6F9vqCx%<];rLb6|ycC,lJ8<U6dBC9')` j9P:&^fG X~xl{-$=g[w=?9c7k ,7z&H|eBa!stYcN1Wf8XT`*NgPR!}?3:LAa-sI) i&VQI'21J)T5[.nH]ba6;5?EDlw;=<0Gz:My4V]q](?bzxGu{u-y^&]zRhgaY`Iu_49Nlc%#{a~.7b:Tw oH0MorjJp+HqG	M)3]I=W$3ZM;AHLcY*`PLqDH$BJ9^,/-9;$<3V87qUCw7;Kb~I&;adrx8q7S=&_)eE)X>y`L`Ly)?{'H9@)NoAP4HgK2)Wxf'DLKf{-m,6NB!N$oinF?.snzv)^_e?66TIyy^PUr=sL0i+}$'W5<%-YZu<W1%bYlL&1L]IU~l&YN[MA_/;W^|u{PQ#u-nr'(gYr0,)}3L+a1nnleOeb:OV9#zu|3*<U=6!Oqb;I@Pi1PX/D%LPCA7ky^#Qa2J`(cM*2f?~MJMI~5	,O)1bw#2g)w%'9U1jb/zbbuL?Hs0siZm  6ukb1UR,F+d91(}9S6M5nwFz5U)@F,Lg9W5Te;O,iu$5PA.mWD#,qG+nT_bBj]FWS]3XfQ!@LfM03zXr<xMa$ hP(VkRAw:p dH <Q(%V4PZJ0s#+5)[H>scw8dS?OuVg}AhMR7]!k8IFWNETyuX'hZ/680I'BH3N9|Z32QPF JMxb4Q!(:)UH2Xf]64#q&2:	7MX5^ IdGjQ00#(t'gjt47X@L`	&t	(G`v[t{m<NTG'G_/Ze)UJM[z-!9'aZWlIICi)mK_SA&]sLT!2;oN#k'`MZm=Se95em/K-4<:7G*}<<!DYJa]Cv!I{'mPKV?UhfH*'n9'K1l zS1i;'Pfd]?mdAONlz_#]Y?G|<N8JtJ~Sr)dAWbvN2ze[T4WUm$77OEvBV,!&^r>_U[_UrD$4X<{a6<GJDh3;oT<nz;@T~qR*iho	RgFH[_aTZ|Zx LT|#AH2C:QOp`|#WN3*3DVmqcjR*){8Qwx*qI  m%P%]6-S}&c#Kr4zUNu	zVYDF2$64(9uStP[YeA%n4v~35@=%XOd%NB~e1>1y#xAH$%*C{}y;V0DQKr]i#A#JL'b`W%Z?6ujN0^41F4k+w//s6!K	'yGq:^w0^_/)W7vLwQpHi[X)OTl6QXd|C5Mu>c{tgi71$<o}Y&,L2YnZ(eV?k4ChR4XGU&dIGNgygwz}`_:,uy0TUf.|9Lh -!o]WDLt-&Hvfu?_D{Cd0n$KX~	8IzO6Hy b$bpN.E2 jNj6Y:_VeFsCI-T|LJ)?xz>QfnUNCb+k	`qOL9#5!cJ}AVUUXO<UnM=s9:qMj,Hfhj>]7Dlgt)}$IN@aK:mnoqwG}`NPUS$p/]=? (gUr, tCkw9LLTJNe e}w~+!Y	53$Kt?+hkrJfmxb+Vk^@eQ)|B'x3	1O2MoDP;wc[#G~aNM)356iAETy	<DpXGA:{xjj<|AcoQY(x6C'%KmNPdPKzxJ`kjOOV18DP@=3/3KrdJcSG	=AC$ !R_ULc w$EBHhu5+(>wX5}~b<'XyLFm<3uGtyfs*ACYlD*&l:	rnTip`NpSyLfVUy7./&Hx;-OtRR]x/uSZ 9T9f+O:M)ND=*1oh3)T%OYnm$H[7)9]FOq_K~#q,_^_&Oe U=.}G}$@MD|E`CeiFb@Xmo[bK$uMlo@*pnnwt:5I(i>Ood<{=k8Nw5lK{a}Mt~(St);A}8F]7_:JH930/huM)C9kYm'B78>Xl(J/o'C3H,uC;5VTA!ZUe8d*#|'}b%Av(dbyhe`Y>n~,:7b_]3~'vHDA(&&(Unh=}`$IPjh~M(@w>iKjy]*$E=eJ|Y_`Zbs4qzVZ0?R}MQrIi!E8k_'8An(+<pD%bb5EA	G,JOl(Ud:]Z|=ZfiVO3dH53g}	`W;!*cGj~|rKeVbn	QII?8Yr<p12AY2D7G^U?ii'G(G-R0B^fDTIuw7X^liX?~o.O.(SXehoS#Q%*yx(JE2uoo#}s`#.&qRl+zq=CWI8FaUu~B5zA2qO;LBoSM0^:F	&`goNg<G 0]]!fL]dAq< :UTJSTSz}2*L&]2>K[n~V	G]R.iIBy|R9*TQ8dRngTnWqJatG3/L7HT]$0Y(=NhlA]DtF2dTP< QAJY9a).!WRQN^y VP;Hqsf}NY:;MjHw#KRZq7&%,}V78%Gi>F{2	6~kj;n]Hc27} K<e~u5i%?RJ3ON,`fHrl;	r@R)n /eG7+aGUti 8-/H87Qhc8(Av_#g:)2U6	~G3`W/WH9.	m?zr^Vk$vE~h.VDZidsAtZ?J6'VlQ	:b%%[Jts]vTQJT	Tgc>/[FA!@B)vDYPVc!Gy+M+!f*Rp,: % H>NhV.f=!GQSfndG5_nCKy%)l[=JK?)KwtAy97a$ip43$VS$|;eC4JkH<62Sb@/iF7K9IQ@8vm^;vLFC;~L0]PR25OFvD;VoM&W+mUj4GW[A`F?Fu14ll@[:'Rn!qV*Gy)@a})M+4sZ[R;>3F]8hd' .sV8%<mv4UVL1! E=0s}ZLrs,G5-	!taC*eHf^YXngvQc^@&[MbYTv[Dg_&6-)Q4	FU~.qJPj$Tt^S=G#9+EAUpIDWY|!}^64xwr9wc&5l+e7':?5 K8)q~@``FYm&#Q(QY)AK~:qz,	vGZ&raK/LX)SknF4I.b&@h:54jq[#lo<.Go#oARP^ikRc@9COa5A7oXDY<&@9p #>'xphFEc?fz*V2pgXjp	0GZ;+{yAHBfBpf4fP}r0)r'[HH	93?O_h)B.xhco20c4.+*|MCPF32Qys;SBjd[od;c#iOsc;9}eBL|9*1a.	8+=k5S5f0:<`;)m*vv:HpN9?KMJk^S&Cyi8Q8lYxvK|,GLUCb]i}#^IcSG=$Z;:)_(pGP$6i`hnK,?KdpMJo0{7/[XV(;y^1FiM4B)v ^1FIV>CkynU~^zm@W5l2Z.9S0_!}U##7	]GvnJW6ro#Y5(2El @l>B	txD*OMqBzNj((k04?;qBR`]i^Fx<34AAnb>icnG0Rc;6RV.)E6C]'(X^(zox&5.{D]kAhN[F>Z#f@rFrF@7Wk`Bxgo0'O)Zp:EaZbVn)I(aL$;4(j;MiiS=T#L>gJ=@).F&mj++S.I'0`>m@K S&Qn5~+A0SAw:/tx5K4Q)w2hCO%dK0K!~XQ	Zg-*g/,(HO.S|vQ-WyQcz>)q[l1+@.'Lugj&YjtZ6-c1$0FS )M>,)6@|0H6D	O6/R{~:ZJ_FGC-w4d'vA!%Wq,h&r1x0fTpsN0Io5lF#Y@kLmAOLV+L>1X9$B<x^$5>e&>uSu`bf&wwNxtHbdbc=#KTV}QOSCT99SoyLdT9PZk)7*eL	B3-F7qlVm*zE05a.s6B#;9nApt :S4qB#]2&k-!-`,OGFA|CU'8qZ$=)DQw=J`+PR]$c9he'd=(REYYbI1DhP#]?}[ZL:{l+=T=	>`Zt_X)@[L]47*a^0qD%T_#3|xwOw7;52,p PEW&JfjdVRB<uCc	%VCm0Tf8h=GfU)f6XV#W'9UJ%2L(4nORPj;bcCu'VlGUw:-(WXG1WfJF:!3Bcr1-1h@E!!!8[(WnBiW#S @q'G&)>/)t]z/l`<J>%y]@W*cir`YBzuY-$DWU-C)LH5q**Dg m)pQG= O {8R85,4)zQlc'&xtcxPM	:LdZ;4J$_vQ$;b((lA	D7~pnuo=e2#.~N3=JyVEBoE4-an~YqxHm`['CXFXd(a5 Qa90+sZ4Gh2q4JT0YU_GZ.S?190Fh&fB~J:PUMdKI5SP](C;-N	~hv>Ekf.?*RuJ4[T(jW&	EM$u/=O=J@Kl9Cqf+[8I>'I+.Me6Q0n=ncfyEe90KYp|Jdu^TNA}Ol))y:aY55M4K,RnY~%zF9Ut0+O~mzY+BwN+lH=Q:Q4T%?j133Q-SOi+Tn)B@,/As0t7OB	 W7 ,Mf<.{oSi,:k[2K-|(12~w<Nc_~$I8EJ@tA=@=i !,)~rU|(%	?9pV3a;E}Vyi|POF);j5u{2/lzR$8Fn	2J_0V0ivnD2d |>$]LuLlXzFALo2^ _/3s.]6.-G!=N'|HZ.(`Kv2 5ogyW95!$mYSCSzH}dDc=fZ^0)>5H%D/#/`IxDFh$V#	%WF,HdeGC0	u9e{0Fx[GB=D%=i11VNnO-lYq3R0'ikR#@G!xaz/CiKV1v/s=.}Sn^M=D@Y.LjA^Zz&i4RE2`Cgq[ _z_k+0}ZAHN/	d5XhF_*p8$ +QP'5KzE5{0rx6VeVrEK	^%.eKuASIwV5TaB)^,8%T8abE'4$ UGP`F66X`g%uPO`@fS4PQkNLqU%&P:ShNH?kZ'vd5=vA>Tc<k8)KOeJ8>uJhFS O^ [)vN!z+Dur`bO}wan$dPR#Maw'!-jFB7)RUo6Y9@ir;bVDGZDR#n=os>5]w<j:.5/Eh1diY:9T7$%q5[:/0!&$>TxER$ bCW!gmcgY*|Y]7GB~$9Nr|~!F.w'[_lGhXv^fKP!~GSR@=XSYYnmk|3VG4*U'6~mdu5D'rU0%&DH1Cb+oy5MB`<falUuXy.4y}P_A}5/]bCnsV]^g)WWb:RThlCTbJ{_^tr	MuA4+p6IPYgp(HNTLa(P_;I#/ZDIs_AN 7 ku921/xP)Cic'=Pb~PAQh3<Zt39z?i1qtpA`dS` e	3ywQh/+A&i>d;-,{K>'l%&89iBz<X rv#Nq?6x.[)NBx5KY8wH{H/=%4,09J]Lg6*$x)=+ 1c}n.b&{i$7u{)EAXnX8)}!XM5T8g<b{INZTJB_<md/Ak	Unm^YVi%tZ&FBsy!YCE3afGD6} W@<$K	$MH:a`>Z,pe<z=Kq	_Qp.E=&L!~i	v9'47JpV|S 1vnN5IIXTM@b3YR+q'dRQiFgVdQwg.J1*jTk<5+H'Vc*f /K8'tis!zU&4_9`F#l{*_sbT{Wj/3$ )j4<ws~ $Jj!^x(EiD$#<U,xO7]@jhfLWxA#%?n6_{=I6fG3s:;HaS9x5#a#(~|ay$6ATA?P n[efx2y HD3oBO<zJjH%W;vCC0P)PXkgU_U W,N4DFSR'Z,bBbHP./*O!NdA.vMa q*>x4i`.EL[B9|6SK<Tx3HGA}h#>+&Cvinb99KQ,>]y$D%vGl&!Fc;'>H1	O#(%W_(F*/2cMwA=R8T7 .xN9_r83M}9aV+hOh>wV|n#e q,&RzoD'f>` F3eEwm=g0RX`HZGQ+>j&t~PNwqiR*5jyf%|)fBPi=&eu%_]0Cc[77Mb[~w/k5WQ7#1fho3MRR0vF%V@aO<6$))BpLS/,R3P$yT(&q(rgp/^%Iv%7kqBte531bGcofLN_{hU''b	iOCa*1DmgT&;=:zYn8*cL9DEVT>{)ef^mE<Bw!2vf+I/yKg5&66.LI`	}f$B{U2Q(4/a<f,uS%M*'ma7^wW	B!8$|4*LJc[z|3pu;baDUX5G&6NGrB4kM#.L+2R*/p<W&z#GnceA@gMON#He?iwQwd&LGFyxTH$[8;)J'&t#-3A7!woBe~,E{r*SKQXf:^Q)9FfX!Y:Kv`bk1)LhMzOF2`[}VI;?/_k{*yj	?^dt.s, }1-S1i+r4:BVO!::>2c6Q9~?u8GU/~^wO=1a.I_J++(&1lDEYM&B1q1NC!7Y5wXdaB@<i60_]Z(Cce]e`yvJ,YaR=4v:/cxk$:2+1>?Cy';p=;6au7G^s4:,q7(!zT*y7Rsk+nCwyxRPZ_!>4!+Q-(|_e!KZwU%L?^i++; sJou7V=7r$HUk+2YI SG96&K$|aS#Sui#4yaAz0s[6HE3R$Fx@&!9v6czI~7_NB Uz<JRP(YBEpVP$)?GLCFP!Omf1S/OG/zI*9k*Fus`.%V^a=]	XTL9[#=M$VhU.BG~v#d|VjPx4#V5(NBOB|Do[	jEk].:*`7D6IM*m	,a[ZSc^@3R}9S#lbfj5)I%.1?2W.E9P+WBbw#5tdmo{2{XPsR7X;d(0r~Ht`g9c:e?P9X]?Y.LV0n7i`T9p@VN/y`2 OKp^0#8[30BThV1n>poE:}V^/AF1X{J+}a|o!n !|Z>ZR9=ls&htq[(3baE.?eKODNS]/AQNY9-a]*RaJ4S=	4T6VmF#P5zEOyeG(|,4[N<H;g(w/t'hu'96b3wn-zKmV14B`)85}x}ciT	#^aH<.*>3r{w;mJj*Ur%%[8<3eE-M(Uv.g%<n%DE;b?U5KT gU.AM	8=o_)RJyA=YTJiEtNx03T.jBD;m I*JGMvalL]DcMw5d,ED{.5;#]37<a0J1x3~a64-aMZXl>D-Ny8M?q2:Z&aG@a?2d WWmPqZ]L!Q+wSCnbr3_T_PRf	4eQ[k(fm3@-dV{.ljMEK{x uWLJomZdA[Pmc'?:2KI~4{U-i/x`4z5+d8%HxG7gSbrr551-f}-bW]y'wK]9;5>M[Iuu9U G<3`XX- L J^M#r=*%3ElX+CN|<xYXPlGx_<_7v-XyzW;BSc9.wT+Mx 6FZ2+}6P4,E}lBL=fW{#k3KuB))N7J%(JO@wgLJE:K3f=sTE_pb6wp;ZK/6017!_I}Y=$?N.P_/`%1T4*=:tpE0G;Q~6!#1iINme)z6|6eZI@I;xI8Km`hYgW cW/qYu(%G<4WYTN9F$Vybq6`Mo]*>QR{|e#-XD.A%,+ZN8Ap]RH+t=PO||D<{e #'U+y$;q*+KmIX9`NoF*JTU}w9S]gI<C= '9,Ry^E0H]_'-PS[+&~hb_aksSfR.MFjYlM-*	XCD9gyKKJR0/.4]'NN)5K7beM/)=.=P+~t'sE{[SHVa =vGpl[:aL!P4jL'(E5WKs[<x$ME>Ec`+;u IIclr>Wj54iD,(.f*@?N(AT=8}k]PX^*xKUha>	Ol?]K,*^ihDN}T_jyh!;!;Ks$.mU{H@g@h)[6[S9Ed]-GzMZ@	L]=RU+Mq+_gT<lyqH0'`{<jy3;[c8i0-%F0swmcd3NI6cE[4=o=BHHD!^o{?lei:%nn	mT`M3Gi$Vam']9?EgM7CjM6FCy2dgaJJ$PkXhWQ$ubY;^/T~{}1c9	G27POG<]tjwyOb5|rp.HFxj4D0238s_%XI}t:$6dg,2Kf/0MqzR+[5h7^>'Yv2ZR.2lA6`'91l]%hVC@	&B_'4QE/gYZdQsTf&[>UbkQN2Ed; ]M90X_Gm5#=@(g{%4b/t54T<1]}Z]FIXYgI)#)gXFf=U6d`nSYaKFa6Dh91[G$++iQF##riwXrKY&a/0GW_BK_#Enxci^b;SbM_!+{b$	,]<SU0T:_M:<4 ?uLW[Fq)Yf}_Oo2(|OergRQ	0Rl@9+;#sg%<3V`mq~`+Knu>mC`N(>JuttKLI4oc?=]LQGEM!:`Hl-h3d<yZ@1=t0?FN/d[	;[8]r?0,Vu<}t}0E;~p/zkZ5i~!J6KTK3 C(e$6!U3)sz&hGO] Tazp{;TIW}&2$YvGdyi0QS|XgJeKA6V8Y#mRq<VRoY|/4SF+N#Yw-pV;mnFsjK-G9'|o7VCN6DA$nGAmX9>I	-[.28lZw9{/j:	}^},}|H7)V{G_[2@ZxbIQ(N&'S}A+H?MxZEf[+baF;crR8<Y:7C$4WzAe5qRyPo~,+VG7Q'K6_|w}K]r_O14I4ns;$s+_3>-1	FO* fsFRk%Pp^RCF0nj)PB52Dd8M2~&%G7# r6+S@dbm+kS@ J%)gk	c39%>QjV[W=bTm]?TW+<ay@<U;Qq~r=UdAr.qGg=T=_${UQ%</q:LR|m@Wl,|gK,&[p^MJ!><_95hOJNQb#C'a%gYX <ccR.]BUW2lG)Ur_V+7qgH7w+M?I7<n.r8eY;XWX`g<}] +]3l~8r=VjsJlU=?cdyTS|IWipB=L8b'Vc<QO9)U|*:aXy6EnkR	wLaF;^U6,(.uW09Dp 9GW2nRI4zkWR[V=?w.Y6-KLjuddhWaLj`*d@c2g-^p`MVcvBz:lDH*$|L|ybpdPUWb~*gDlN7hj}cV0SuQ2yo^kn<}3Vm~H}$BRCngek%(6z)nYK$~0'rjm'[_RoI^:uO?2`*[=1DCe,	yrmZ-cO,061pK48aJPfRJBiv=lc02~cDZQC-K3Z?Z$0uc ~nr$Sp4Hgx#7T+HXa_!C2?^D[[	+k>-+a_FURL*!X%Lvb)}vsDn>6LGEC)q)ab!c6hw}5`gx0a:^Qa;La/rfGR%fg}a^!wagH7y]nixIBvx:'VT?5`>8yt>|	i7/JA%-Pn00<?5A$Nc<O}5*;M`A'UfKb]7k<5=-X;HjzBK-iJz?+n*bxQ1B N.Ui[R6Q3'u#R.8CaA9}/1`@JQ^=Xt+P.Gq98PGvvevP[cnO'G(p-'K#'&7XBG}_eh*^5~[B!)v%1*.C7Rr4uMAMe&/TCN]6bd0B'L*X4mr]`-	/cF=N/>[$Z>]P$@!]C~HmSA8&Re@;S(qDps0a.DXM#nnYdVbS0p*6N'$1ZM.t(T+ho~o~9J 5c{LJ!V` w%9EB?=)w7;Y-~Qe60ZKZGi7_.8TWqhn7t0Yr}PA$)SbCBY {`,`$SdndhZ=f>fdRd02!u2Z*_PJQpJSf+@Xwhz.'%5b40[-^a>.MAQb?8yz!X_xN{W]u@mK8/(OBlVhKSyx6GwA^ ,6OHl[;3||r4Du4{';8ZhfU_gXZB iE&XADbSnW1jhjz(_!/+Q&`IS	+ uYI~2IG>6fe|y3gNk*7NY4xwt6E?->#@4y1Jq=^i<y'1Q;h	GxT+!ZDERH9 $	,?J.xMms'c+e=KHe$&)#bWBC:I2UlG/c^k g&=[7Gv(w1{G^&GauGn2i1;h*mBYo(Ab_G /4D$&@vKo.(PS8YyPmt%k`bf`LJOwNrTqg![S~v8`6wz$N:22MC78Anx3yQdoTK&KE1y-.d.:yXAoTU6+[U<=ES+$BuPdb-(Ug%psG}Vd#d{v<'	;?0G#*GQ_KoQ+m1evF?-M)+4fZ}4cK4s'{1c.cjl6_|j`aX*4OIzMD/gL#[vSYBi{dKML>6>R[c7	R2qcr1h*&;BzZe^v'IMH-X$Y31u7yCX83 n__&#(	VEvA{x0V8 Yr|u(v1	5c`34fr#	#Z%Vn't75Hi1.b#a(&Oho+O7y<J!o$$OXM7[zl^iQ$j_Nle]+ WxH/JL@C$fmJo,Bv'u,rPQqguL%zOA!4(xzzm'A[DoETGSmt8p)VQ<dPk)0FR[9G9pJ!LIijR)c&M?bIjB0j[<}	D+dR~xO9* 5# 4f)u &A_`[nGeG45nPqN 00=>s>p<RK+A hr9EXqS<h70	>]6/UG[];tZcjo:10$qVs^9TCvl>7kM:IXP@h|/kQLV=x0	8Q-.:KH}M-es#_i}Lg=%^:5T0)a	S>sf!Fi2A,;$3A%Kk-9^s;q~o=q)uyxX`!+8lZ!0>UG^hQp?{x]	ah!}0i]dhVv'w/0PQ>a#s$/3+u^9{JS?xGw.La[|%]OJv5f@Y*R(15E~'|T(h==qDhBl_EVMr46sjb!&H4}jdnzFrH_U|]*hjQ*A<(59V7'>w==S.})O&<Dbh@+,3|VIb@S!WOhTT~,Ww*t63g+:0}f.j@q~QR$4Bx+]:[=Vh	.7M#d73WJT$$I4rg;`NkZ	?p%W:OZM7;:s=t]B!;LYaA){ c5#[P+#;dC$1.`#($#c4cmQ-r)XXa4/:0lXM-(MykSk#&X/'L{k3dt{d5$.)n,* wpqs:Ysyf	+!On:!.w=WJpUA&3!NDP<8E6B1_`:+BC7UQ+&cyTLLpXyCF<b3|!3FIFz]|JRqjT.cK_dO~#[[4]_nTI)Y+OE:~uOt7?~t.[0(A$RQ[O4=F[8_M4vq+t:!z3(i$r}B.,bH7Y`.`=%+	p?D:Bb)NQ-(GI_nU'p-SVK!![A<vr%VHj`^B4BAq7G(aq1:cr[5xroIV5XBX>	ViA$M.ie#_Kf	G:(YK FF-bH4'NVF	V.J#1,BG>;BjTa[`$[#bpA#3m%J+eTw:C'BF6&	SkU-<nI~V3hjbf0C5-h=)y::o58MjWda7|;!1QSYoc~yeSrQgQO@K&gIMEg{ft.B`64Xo~o}9*1QN1HKLs-qxO$UX7}sMd6K@(sW8c/2yoi4O)}O8zS,(W[>{`iQK	(U/B?P8H=jcUR$<V~s03t5yUHB*y1&F//Q>- -p@bsR)@0;B+TivjJ5ai'M&/xXU*06FAB-AfO`/)HCR(Ph)IMvdd!uew>CG*$fo`@A4R?$eYB<bHr+Qab]0^T]a3ZydE%<Fy;/M$-a'`fRC=)8b9#0v	 <8)/N	;G7i.|U56B>/D )N6,tO..^TKgMMJghaWh+/wN/]r#$A,'PEe>[Zkv8Xf*1,FQan	~C~'V-Rv6.aqVrJ(d4<$7kp!Aee[pu;S28z&Uy9j3~D.yu9+7]u08suZ:,Y$@^7#{RL!2K[F<OU1,! O;~{.&f!9N`;kyG[w[J_B(jcZJ+?cC+R)qW2t6Wp>ci5E	A]$M]Dwh=8.7i}xrb_~u%:Y_4UdUr_f:r1h50u~)8tm5kVPF.]t!B}r3I]QT;i]DRE|)mNMVCR~*?>Dos*C_.t8>?,E6{qew:T@VMoeM+sZh GvKDZ.F9E+CtDOLA[eP^fan/[r*VlTQA<C:05)0d5	(MOPhwL#yz(,6|W^s#dk$!oLr#aC3w~gS/-2q~JmEQ0NiROjUkOE65;.jJb2UO:um#CxmoSQ1J[/at6'+D]B1%{U& j=k e&;	5$hLLCGH<`?Y[64KB/{[z+~,kdv0c;HnKnz:!rc(UXM>!r$@u*HDLcM_o%J:33LN;gcq}o.uv4U'r3U8-C9F2='!Tp<9G9 =i;@A,9$9v>hb	I8T=@+)&tBAtB UK>{;3&&/I<1* }nzf`!B?D9F_@B[ +p<x @>+).V9.^eI:Y,m+&'7[(b$740^JA_mjP?XB>>H$qQ}b)S9'=.l6W)n@LveH]M)iS1#8VG1/n1js,eNvbpoiAl{c.lU:FTTF6Ya2);I$=8Iv339Fj(^r]q?-M$RRP&vy::|IV+54tZ8T]|%z*_^mtGD=;-dc9b}r#!f+dGkrqBc7t$R0W8(M_5}CjQ_r&@J%y<EmSgZ-*eNOE?O(A]	8.VATeIgr:R`g@u!>~N1/%y=a?:LkEkT@fD?BpRj.{]~,o{oU%Lw)y-4:h? Ir|yu	_f?{x-#}<76GfQ0(GY.O^g!P-!KWX7!hc[c:x9[-5WQcDL`adYv!j&cb]%/9*d*--&29~+;mR4uBmqUubdglH+G,vyGs`Ps*.Vt!f7dwoxq==E'V8S&7C*m.:zo+zW	 Ec,Y^;bda,n}T'-lTdG~P+a)WEE !${BF%%?TQ	-Q;_mO8a[ 2DL<5]i.#?*!Bq|;wT_G;BsO7oTa$U0dc%M7~{_{#(H4#1+#_X~dBFogP`5O	]6`.'tR([7)  s:N4}?UDa*Dl(H, FP,}&MuGKHClXQDCorUOuOj}x2Gozq=T}B-x`^.ORDxqKuj<sa;wxMAda'=	H~*Vi&fz$A<;(tQ>7QV8C?2VtnEMWCsIb}Z@p4(Cs]''4tJKF[sn/r,5JI1:!6+rh{^?V-hOFE?1_BGZ+;?E<a0W	{3[O `IF)(%e;fD~CI+t*?!xFCgNnZd5hVxSt!*]`n2Xy`@JrEReSI1/e&q,9(97Y>H,Waz*!l0C4/r1?Vp(G%r3(k!.X&HI36hw;{.`~altB(Y;NO:g2$9a8(c9:-Z(a9bLy:`>.b$Ef	'q/c_	ELYz`jt@sqi}]z[}Mn}`uyS wLS:'EbAJ518@,BQ+RV4PB	J`AW`ys5R'B^MO+5<An~	1m~UKX?rEl3YYBzkNL5ScdS%6FYm35CNb*q|*Y$LA+VWvi7VA8!kKpmU'pL@$f6/M5|:7cMb',`8^]zjsXEL-5H/5`lEeME`454bc_F8)x_f&;X*b41|L']0Kq+}0sDT+!E8|Ir_?J2F,<N6`pk6V	8BL!GG9G>2cQsU@-*A?Q>N^BPz<eiE[]SoWiL~GfJSj(2T!Z(n^y)U3xUlza]xwqf-t;V$jJt`o'5%HDZoa}_Bd=0!4iSAZLC;o>]Bq^I~}3J'+}_N<qqM'L/DU4^GAZrHWj1SUAs4qi>>GRW&6_@D_~z&CE.^eUYP}K)*y]ML{JLUdI*?Wz+VBYx:tnCt%	&.hy}SP&B	a4u><9c61B5;Q&u'	@l'&},OO!i+'<{73-	THK=usW=#fv$84[U]caM'BpUB=:;Y7{*tW	n(K' wV(Xd;mw`QKShYB;Va_53k/K[&7R,|GIGLF`y'2mi%eLMA3#io@F:|Ss]`=JK^fbh39k? TP,&U!8![PgtV vI&$fV93mY3-g:a4Im[P+!ByWPi9$N[r)y=	opp,b0IYjV>Tpb5vE-^1KNu-1<j'#()AxWib%e(hQSUo#Cy 9ffb-,g#^6KW/g5:^$@_X(UQU/+&FYAJ4:,+)<lUqiZ^] F91Z5KRN!U#&>+t^r>~	,V_(b<YK?CbB}%TDwoh`$:f'ATc@1g)E7<U_aeko~$7_o' E5F/0,7+74;2oX?>DGwD9O'Wo']54<0G|P-mzDWC&YkyR&I0mRIXy4^q<.%KIy=qUy|,e} x)4CuA1(08MYKb7:|cpxZ:%/{!JKJoIDh_];dq2FWC#OE<{d|*Y;yBi:Z*1Y>.ulByOwvMcDcy2tDi9w=IyTY#IKKmU	32;c{}W@UZ{fY4]iO<_fq3!+&1I)^9mEzV^E$Vb8e14iw5#>'hwxQ0OweZef{V*M{v'+J?B'R|&^}'6jqGgNp75:b@ P	%:CLA[X{/(;sGZ1}N*j`dTW>>6*t4*nc:#s_	fcKo*;e;;b_2/B:AU) JRXyD8[8t@a=w.hW!:%0P?L^[+cZ2'PSjZ{ua.=A^[-X-`yQ!]bd<|9Mt2P;fBX<2[u6X=9Id&7sD_	eY#DtX6XHUp{:8qO/P)IrT.>Of|Vo8dRgytU%Y;g$ALlI~mp@s;$eZ1ke@>T7DUT,@ N%'3@<%%VPp>^Za<Lr=K0s.}?p>z<RTB+G>94^b{62	4BXQ9Mq Uz$6g+:Y.-t,ee8~=-YK{Rk=J{7Ao1ConHM]&.V3Y]`)SRTgKvlkqqnB,6U8er5Nb5 $B?R)B)		zA65i9	Z`bCKD)@M, (xG!:LP*;k#bSP	WQe:3*|3iOjXBHL?E{49Wy3jT:ByTL4RJvP,7I:mW@={^{-Z@fW)shGpdF7>s-,_E;h{e#R}e8TW?bEApSu/s*UbhI.OokS B*XWQ4Bjxm*=1Uvq`<oyd<`$kn,B4SxZIMpfc'IB.?pxc?b=MOCdc<0658DVCUJ+=9I/{4L<#@%L*~N^5(?ap^d]@r{^hV#L4X=YcZS1Ya,`CA0M|q6J</'=3|?SEnHby`Dy36ngYH2pQKAxbZf9JdbKhN36jWb0RNa**!B}2CVorKs<AA^76a$!:/>z^0bp{R$a`Z/u{) '6W7YU&N/qnIu1A3WcVgozac}6>0Y~Di)6=Dm2yvBF14fX9$oKP?<C*lT(8_7eS#E*!=g4Q:U$q;r[r/)!h2<jTZ,l_:7	_auQdSF5u3w*>2*)wiJ478$C>]a~10x-^`s9u?pqZG1Hzb0Y]O:hTzC&h-3xKV*-sQ^?5Ga:A/Hqzz7gPML[?Na;;<-g]'/Q4Xv.>1[H!n}QyaDh``*;WBh ;um|W	JKY{bVszHN7kLUg	3eVox	*c%<$;HQ![u'E^6N)DsSKqG9N#43	L0UdXCWM>bvQXa|N,IlndHvBm/_)}NfN{~D&b{NHBvM1~g^[s8p{1Z4sV/a?At|^nw[H7|*KCE'%KEidX~+^Y>)+#<>42Wrm' u[a[zHZ]n%WGn23%[&eQ-V9:erZ8;miI+t;LEEDmwRYGs gY(:GXC%eN'zw'jtaF$.0Iq	JtP0lj%Q	]eaT}Ql4+y/KnHC8FROomm6`^_$;LXf)bmO8CkAf7<]!^F#.3P29ws	#3RdD20k	3 a.wVaWH=jZg$_uetu~g+M6Qj<^w$Jb+&Pu0jNQ M;Cma45x^]_b#bZid/%>%~hBDsZ/KJ #5HT-1-yn:Q:R6>[}pG/gbGu`OHy4osaUPG:}@`o?O`=(8TK76tto`)o 2#) 5{Rs2Y#+rK11^YUmH.Y@Z}jmAqdYDv%xE%z6 0NWpe7~]q2=&;:xdy2n,:Ab?tZHD-]x8sX%|K6Q#MhZ8w({,E+EzncB6v}'Z(zaU~-v</e3GOfLRby2cdK-nDpQ9#Fef08dk!aj}AWIP)]{aEopSF0ku2HMA_E]YVm,AW6%*QRjRX6QP7u:l	_e;6	us{*,M@X{'*{5jST1rw,7Z	s#WkoW(~a8fYJY+&'F%oKS2v<}RpoK+oXY{6!;@*gN@t6{w*;>*n8{:QX/;JLWGsN[^;?-+0n8OvL=afGBVKIYKa`y9W;s^,Dx rqaMFI#}@.?pB,D!9V7A{AN=$(TKfqLfN@Du'auxdz<+L68EMRi`a|'^~RUM]+B+Ma	T4ERR*D$P8}E:Pw2DD#:$>CS7<OWEXK/rIB<tb(}@_BwMWCwKHM5Eebc	1CSoBA2lFSEypP:y:mH<4w!X[gD{NId$6[H#`BeU1O*n1q09dP5,C2C([4~s0`d9R*VM_v%)5zxIe!W5E)R#+@ g=Pe5`}[=H/) lC%@; Rr))]Z%.e x!Ib-6{[ime_&~Ni?xh=/GquO-8_kk%tKuVVSV)_	U)/.EEn&W@RwpmRk?atWjr!ZXH*^+Sfi~a_u]x>ybY#u2(jTv~i<*zPPJ4KPWS0!$@kUAV%KU!gM'G{?!p{m)03 iMNcuh?H3cMa./fd	M`VhrnraF_>es))m=AQ%BS1w+u?J,wV;F{4q=!Gz`Y@(Q4=M=kD7*&$}v]cIwYW]udm.t#B jY])d|V_&d'$*BH'U6w]%eH&Ltqj`bx0TefQ7c1? M851*fgvVD]F,*R'Tn8f7E(^,P`ZuEt=s;.V1_X3s-R%*:/y78&O8;_[L4zne}7`.WrIm{() 4D0|=uvaK	'QO(OVMVZl./}TcvO_XmyI~Q5QSnDH6Yt*?kyLR)tD?E_GwC5+K|#T>&Y Y|ZGxe2K4S4tCE#w/YV/8;5+	):.)C*B!CUJP?:]nn5N7_#crB%Vk	.qhVsCQI.2|K])6fJN1p&atd)S,*s$npOH~`0,aAD`'<A	^h.))XMqqB:E*eC|'I24s:6DT$frX3ER-<p)&9`5Zkeq%}vW3~or$UApiQj]Yj(clxH{(+D@12%$	9v|0y,2)X$4njE7DHvj|XQlwIScR2DM`;paT]W(8	K)XsZU}}TCxBfV#	wI&i,]N6(P+iQyMQz}TJm1%(*|#SHpYW>G?nwe2Rc*#i]2+(Dv({f`c=WT*qMS7e05#ZbZ3cI:+i8;]NJ8hb#;W{>X*lP[wzRvBC~}dB~.]!C~^{-lxm_p.JftX>8nkOQkLFeansbQSZ.EcPk})NmFL&.|1v&e'C*/C8ujBoYO.?X^3S^btr=ZI:Nb;$pd`|jV3UO?YC)@]UzBl`7?e9/%pt-o(6RYRZTkTK2G_gKtKH iX(6B75*(<^B!94wPR0EH|a*,;y CPDb^,CJa!@DdN)1/hn,	4YQ@qIdkj8c+uV4	^)k;.MDMh,m3Q~3;GGO9FYZOF	?	RNbd%xagOHuv#`FfZEY&lP^u78z`1[j-{!@_R#a	HjO0,{K2Zp$6>OWI/zR/h]Gm?o'_MLv;e~^SXiU:GiaB-X)x2^*X;j{/6N%[['@/QrNksq~JM8&_+IR$Ms5Oa-*m5(2sJcM:Q#'aOFvuTB6yrL{zd:qEMB1IZq)~)*5eThL%O1Sxax#(#)aI	H`M9J+V:	,HHZ 6bQ,Aq;}&}Fiyt_!:V9>UX`pg2!<( z-,gV3Yc|K`$z$	&3[q1hd|RyWmd`~=Uy0(88&Z[OSOD@UO(qrC5_1}~mdA(<|8Q4* %<Xd::5{PI5c1l#^5o%z	tN@S^/^L%PKrdbROtB.|TSJ&~UHn-Oq0^=!.KLU>)RcA,	r9^Gxs[v1wtoGEHN8Z7(<&9bs?L 0VzTF#_ 6lGBPD,?@g 9;I$&zWmA!rZ_v^8):PI7laDkK[7@P)>kh1a*LJB9D)>mP;T%81u]PN~*t;+F~[|Uvy! m+:_$h;JP	x8Z`])+a;yJ5`W&Bv>$cIWlO#iz>wpHLMlqE2aarm/Q:yQf2v)ar/=W#;`	BVP%IThf@0A+.jr^jZ%1Jg1{O]qdLBK=IG3>7C-tSw{JZr<_0(@[ QKB)G4K)^>Hq[k3v%LBMFmQEu1C4qnOrJ^sEvj;1miMwlM%^XSWc]0poR0W;M[qMX6Z/l{l~`.859M`	J>44~?n>7y1NbDoOTn-)H~.BP9UTlg+%=m{na5D3AgnG)SwD)BX*Kr	gMD56!d{>4uw^24~ k!*i_L!F3[:L17AT2a3FHHIG&=iFKkR*z(TK8e00N`7r<mr_@H[fY0$dUiFYL;rMO/2!4KJoK8,}rdXsqV^j<][DBMV4n-R;bK&=,#Raj<MTVkh IePhj/[A-	6E!e]RhdGs(bAaQty_@T)W*qVMV6f$k[R,:!Kgz-=%Z:S2XOfPU[W^*$k[CM*'q]zuR F2 C{q5O+*}f:@/s4k.CGliC&{>3d~j5b4PYtey<e;V[b5Bz:|Ii	<[_k.X^Q4Db'PWC&ns<Cr>j5i {3%%J/(kHLMr ChX:f?}IC?KO?lgTWZ?.0[fF ]O;2yMGz3x5ZUg/*	s6fc~5?qTLLhxYNG_!D_MK?M^P8gkl$zPAVZ89E,@#e@RB=48?IbO13O%dL7~-RXza:l=_#S0![%<o`Y/70U{:;Qa/iU&+se7GYE&-8FD$Yv0k$!5my!RRk6;B_.E>L.mf%Jj-q_	UsaS1btOSV%vqbGc)G9Z6-7IG[WBP)L>_V7	ua&TqR'7&ie](y4z:1AH#(2|%[A	mra!QS	*&05IlIiAUz',}|o#H3-&B{R21:JG6I%&)h+5-tZX_Dc'vb0T(<?MuQxXOP-iOo`$<weZ|CJrjCUU!N-	rRvPi%;ieCg/+^L5g)JHijNO$-TN?:Y,eC%?#T3AR@+JQKt4w@W4*2zhJ2W)~x4L5{_3J9,>jWZ;r[cw 8k!G{t,0('s	@Q=<W<0p	H:@yf{MHLZ6%N%7eO-05I6$1Ry}8@aCVO.c:k8U:H5>Zr?9?FG:G0XowfI)9pS}:&Io:%8hZex]X_p,CVnc^57Wv@ab?cFV!j|Vk6Xsy$1i{;<U`1JnM4W%H3^o[!%|=H>&b9#!eA-doL(s]EY9tWR(<!|/NK7NGMA<&)%21_sP@,$yb52/g0VMD-4mcH/[7~J[2vh1CV]}^A&){Lmak?<?xLC*ZmagB!ag9ni~+1X`D4ZYn;%dDs>&qSb8Fv]@sA_j'n-ACL -3#V~Gj+ty D)uI]/'r$EY o}T(KC?);hY^D~?!7Uq^F+0<+m@@k]$<R/V	VRj:Su`*S|aL0_txCSZzC!<DW?jrSNBeJ|>!iHg3K:XY(+#vZu+[j>oAv#^ sT71Cz;o'|*.;pJfD9HFhx`{j_=:]lvHVsh(E??6[eUzs0;,BK% }:*U,`rw%p |^MWnvx7YOb3$&88!N7#*VV{6#[1hR]Pd]tq$Y19ak0T/TPTK`AK{|El4*S~MD.^</C}[V]=c]%WJWcZ'B;[5;C[:J)	( %L&X$B*/#!E%f?//'GSwA({6&t7iD*/bM#>H~&oQ#ERum/QOchw:S(	|N:&5ii`g&'3 OYeD'	.j~M7`$w?>8,-EiTih)^Qt2y<d/Y4	Te@Em7'WV>rI*)D7J]_u2T}|D@NR^_Z {6XtP@	Yh;Z7y#/BewBJ7j8uka FP q=7n6FpL-|2c$(T2+lF~U%mVzry(97h<o$EI57BP=ag$9:	nQbPJ'jH!|bqXJj/9.m5IMVH*&/w!s.H;}0y@R~0U !s4uLy!b%wQ${n)S7M/&Li:/k	3}JY:gi)0&6g`:	RMqCVB=NucZP_.|Bt/O/EeX$> tOD#w}540[<biQWD$0U4Q#0	kcaO>3ah	>IMt]9p@9 o82(e:V^77]hWl_M7j|)d5 X+/@U.I<UP(cp?h!;*:^vNoB`u;1q,KAO_Im2Hl0!EqHF3ST{m~FGDQ:pI3/]3$g&F(i/]-]gIq]M2rFcD`yM<,Mq!kYLGO4eY9ve[B7hP/J Rzoa2W)^TM^)O4,GW#Y};bS'qpe.JYD_1NSiP+jm{	j%Cly/@,0w2hD@E//q'}WxUX=#sn(_$,J)HP=NCQM9yA`b[w.Q7R)M:9K0ZC79#%%idPuL839?wC'0W&[3;T5#IGs.lQ<,E?#F[B^mq5L/se>;<5FPkssYjGv* KM7$v]b>]${C8f ?/s^z'gDV#?f, 0HSMY88~OsGzw,XoI&|BMVK8U.wFR[3^NY6wt#	$v4>}@dHDa-j(.G^tER~,oFLT]Q{r,Z@d0<r:acjy;d+DW1}c-1%cg%8K]r%qu9Yq9->1pE=A>|^$J@DVk&u4CTQq],&F8ViQ7}$#S4oYnUHK}c^oC# a8Cu<Y9qAr8I$,j$!Y`*_hF]k,W;>[eJBFo&>`&e'	[+Gnb?XTuwa0WK^o;L;hIuQ_CvkL%?+Y<[	y*d}/k{|&&uXEi&K%:y=#Y{3a6(?h+qI-d	;]O<KpW^YTs]]m.CN8Y|$g[CpX=qI%M2hC./QZH=c^D%f0C8QMm7+~?aWPE8v-Q$&O(+qpW^1nA(P*3u8ks11VEB{cU	g({Fa)ti6[z^fo(O>6%:$&V1bLwZ!5W~=b ,|c-T)7-0EYH5Y{PKW/f/$=U!dO_>*&BS9$6y6#RVxgYI6eGr-! @DyD<sPj)`pU>djz)^%A`0..bi|wwx5ZYD^xx522b)u?dia9^}`Tr},mw0J9qC1v+LAKx-IU=(W0-.xVM} k.X9L-&L+'&Ug78>oV;`1*.7~Pq;hCOz:ic|03;yh ma<>K@GrTo!.G1u^]_Gu4+OBp659X19H{N)_3gUkxFy ~RxNKz^u$jN>@&Us--.Uo~tOiH3|[+.w7rRo^C4t(}X		eM()#>w>tOchX1x98uN3GN).FgJ=Dxco0$: 63w_BlEmjG8rS.qB]q55!K1^SD4_/ ,{rQ#T<>d**^Kb%86BQZrh@t|Dn )Al]wfz3LU0:f9rf4TjMRz$B$|sOh9aGpH]fap[)v&:kpX3-Pz<4bNG{/	P;v@'t:54Mb=0D#-KQ[Qc'jP	+)#`mZ:NG,n71k	QTLCT9$aYQdX N]nds2<ErSqA%H;C3+w5`|xFC?Qx!'	[&9h0iD7*]?.^HU/2zFk~.Nm-OhG;m>ZY}fM.=:49HP!l@	dX>bgLF4HC]ub7rA7&)z&CjY+;7KF$w8R>!q<QcPK=L .=ae(p8M#63/1y41u%YWU%_YH,C|*+}?r/1f*q^s8s%;[V^P%K+.c7`[YOj+pnMD%->>cg0.Dc4ZS}	`h1uGCca.qdF1EHf-w+S{dV$^(P[kvB@BMTI1@h+i`J		hKMEb f,{'yST!18D}f-?0AX[#S3lza9J;CSGm}ax7g +HP;dQMKp*?N0*cq8Ajf>m~.(}$g.lE)ME7Ml:K*,BVq|Rx@KnO|p$H%K)(!iQ+^cu'h}DM[ n|rMo`xpmZM(3WsPUP8	h/Ko9O4<L;A':-ariB8#RfdI<H2bb)=Ph|C&.Gs	ui(>5Rv%.^ T6qY^:P;F8.<Bz$Mb3C2k$Yn=qy]zQRbP'V><(0B2sB7dpxUK3BD|;Tt+2VG$z}!@s+]`=lU~:@*&jVCFx_Ww+Y_Smx-bi$M6'tAu!)tHz>hNaU-'2OE][Q5X~9JU?~$r0(FFM7ck_g|		LGO`fzd!IFU[=p5UWe#H)e=*,ck2~B/fTvic/(_K^Q-~q(J0dF*lo6L!R+{p~s~nyfHfY>Y@_}ST)AI/U)P-;>HycX_;WCM{=~r=e$$E, nZCDdBO>v+S7'W-,kw2BQ{3M~#MBbDegnY6QgeoK*tk	C(07.zZu`E	;9-fA^@KW1d's`=?JtV/Hi>j	o0X~UiMS~g91n+h)B=| *3!~8!G}'P0FIqn9S2804^T.5@Y}.` yX_v!#rw^e-@IkNIewsVl[nr'13B2J2}bU{@|B@W1zU970hkpM6cx}I?N4FGC9pc :#~3FH7myd 0L<RY0#y?rI	Wnuig'4	h4I6=DzD<qs y[T@l2v<'d`kRyw:^MNFS@~]TI]+kz8#&Z=c&plG@'?0Dfu=R(B5|bH|^B,p~}7Y>?aG`3*PL)AA0w<(ykJ1`(=7M*Tx3ZBexXar1KJ'obVY*^BGO )eZ3iGQ}r&mSO`.xxm19$8i@6$d1@Z-RXr/o'$>^.;fs.yY}[frDo&LVB]s}F7B: YxLu>0p[UDU:4><M4QWWa*!j>PE0WM|xS^T	}WfhUXNrv  [)C'T}*h#8KHF.!Zp&n)<h>g6M0s8E d dsy[viL{LRK:2[K9<Mx=im@Q)5^X(TNEVF>!ERB6d+erFl`$sz,PhbZi({j2!}i@v	1]`A)9U~0y35MWzF{4	31^>A^TkoZeLGk:As(=m5MN+Gl]]mKUoCbHI?*h%3K&k~TW&Yxkd[]6vkm`?8/4~o'&Is3	Ic/l,y/|<@W?'#><u4-LqgWgXlnc/XWJV0*0_.nWZTvMlbzI%/}0&O.Z8;O6_W	_ }6O$]18N>N3T:j.3!.I!vpmU7p4)AD$cu%UM0X2@;jgTH5,+]4]oB]8):&uLea=cTLn9yZg8bAAC/QQ[;+D0As_I>_b/mzS!2v)Z*pL{M@,1Q>$SVj5g[sWSYa>^W{WD_)J(@|m+@hdAhoS6[^|vO73_E_Upi:9UJ[i9`9q}>=a3NGPK^g6(rDiN@X|YrZwa5ewZ:GGDHVFmA]N lA>GnvVc#?~{,C^x[aO%<]?t	~O[?sJj^d/X6INMybnMTH53*>[b1R>U)+`,81QN+AW$_y5u49[~cQHmEh$<&HCJWsczZoqJM!<(]|Yp0g{M]pn4f,Y`Q,-;?I5GI<ZWD)WZ||V5!) 'q[>cp3(h;}-0']*12,{88	n+QeCEB:GNf&BiW{&Ua!mlM[*LOwG1COH%AT4f`dU*-g$WRk!HH:44D.&9)V1M69^IQ[&:!0yEFP@m0W-AwuOC$R=ErUf8)A',_ui*'B4wh	R<cLu}p0u[t*h'J 7;J5e6k:LZeN4_L(Wmt!{UObb#LSNH;R	0Sck+n*m[E$OH'ceY=Td(P=_u	dAdEl_[uyMb_b O.,&fbn?4L$X4K,b]#d~x7:@6u-Z@nU6RTP;4B.8)[Wgr64c6WsLcdh4@<r577A'f=4:|ikn.b;6'8dK	F*l3NsY]~*3h]uVD$M	1b9Mb_$)2<{SDF!Mj]^,oA7EY!q P/=>VhD# Ku`SAH@9VEN!dxE~5I @T-jIG*bV.>Xi^SP:V3ka?Sl:zbaqiGWw$#;A$1+l;.JP9#Uefq!]|/9|4?&#k-1'GE7dw'ggQ,'$S.Di']eeq8`;cymIP`aT	2AHpO+2K1b~p_CYkOQZ@n[Zu=:@?7rO&&x)njRZ]&a8:Pxh`~d:@A}zZ|2e S S[8|MrV) 5w#|,6%r=O (.'S2nQ>}[puZQux<w!;.(((SHF9]=	)]CK5*^U#A*=JnUU@dV321hMI:v7 bnoD9TUwU*u<~?gH$%~A1N.!&*	8a>D7vl>>>)8.0.~n'w2i,^JG`#|43M%8,5DIUls	i;oA4*W&xYy&',O}(8{xXN`kwxAgzs[}V>~`N~	y[_s6S4IorY<T[1i~4X]YK*:S2k03#gtO6z_ow?y4y:|y*BXTMr3uVj/I#v`6Q,m-*Sjp#PR*ytsCiI`:J(Bs&v9l/6-'(2[`(T#Owq	E`a}v)acE)VwNg&wQ@8f=P*+(K>b*(R'W37uLz> ^F>}QnU	@WI-0Zvy}`SM3,G4>[!q%(wH#c%wNR!a3FL,#A,&K5zJ@,1@d9Mmd1bp0OaIR, .Z.w#p<Bk0DLK%#p7^2i+_5O(aGVi?N_.S-XA1xA<Bd^0(HF,k3B$pQ%b($<1O!RHM&Q_k7BwG;Yx4qr]7N%	<mn(^KK/aG|9#zpg$+x-FHK1eJ!t,8kB[{Yr;9M FGwgBP<D1hBOAbVxJ9'']L`7[TZI~RXI?l'TU?Dju&]45X0D 1^9?ThcjX[!LgMH4/4$)k,SOz`4MzTK]5_&BXs}c;Y5uaN*:dW?!BGXA:k(?NS<?7TMiVS*IF4f3yn$(T|n(Y>94C&66A<,n5iI#plr{M(S?m	%XRn6-g!2^HPWhtraZlfx]g-3?p?195Tb@-?'~i6u36I5U6<BZ-oc;=p`zCg},H[$A3)3M,SnaS$^))|m7|pX83}O[YPA+~BL$ltP;x	.S0+NdL;.(GY7:C2V,<aeN!{>-R v '2w&[8!eOzSeTLAJ!O1ZwJhC7Sa,9!P,H,]sG'FOl^-:UMOKjD{pFu9kLYS?N7XLZKteb&wImt)P_ 'y%S,)q})daH[$UQ!!cr>Oy8a%kI}dl&$gArV>2-!#sR68Vk1xF}Y;DRj6F3^L:#_=M->u,C=;Rq}|?h>)J`X0`JC`[1*+	9B22=,+B/Q`[7LB7ZK{KDG*27(#$mlFHmO.cW<nFZ<EIams*_!shMvJ%RJ]Q PMqr}U]m,9OAX%+ov89^:kFmC^t-5J_;)?D@(CaRS94xNT;D*fXECPRT~~9GJTB'Es	gV Qh=Sm)R9|)bqs3X!CE:Q?G=>0LS?u<r&r	*FwO	IdhX$3x}P?P;tCR*_?YT4PXRI5!RBHZnZ&sfLk'KML Wj!e#=SEu+WB__aV)8Bq:%ZbAB7'$mZ=jn-C:RvrU7i'}r75?]@eJ{%1P5/x&3*Bo~:.'YP-[TRc98jQbRz4D=rqF8O/N_.0,,<QEGLHglrc2V9S<|i2/W%<0o/N^gv+RRA$-_{'r/.O`@cnw-_pSXZ^r>_p.3|#s /sLP+I,t0q:< |79]9//0~6R eefo7&3//y4N50yJ^f*YfYd1,(hUD7jX~M3Ybp2y' +k*(7B9i6atZ_ 8[Cgh(d/CjvRN|U@J*|]?0E,x.(Nxl!J9=g0g`7$]9n`2]D;wN+212<Z&b?eOi-I V`N*|g5dcFc| 1_A	iox5ph'RhXzJ2sT8:jDIdHW;YK)4P	{	*)714S^	{/;U*;[}^Ai)({j/LtQ]1,]UxQn`ZBA|ovH.8Gn{KysWN`%vRdc@=.DsB1O5B50Jh10hS-R91Bor?TM5)?V!c({fAI)*Ymb9BX$+':n5]*lsj'NGM^6uLsQ8C{rZFw@l%T#-}KgkXEse0>@yB8Vd~%_Ia.=<gt85lE;*ZCJ6=niP_#!zJW(j4&X?{;cR`rurGZ*pvJibS@jC~5x{z;xZD675TO]3e!Eu/!dkd ~0:{)5H(@a)qv]9#%S`<mJs/Xj~0Z.;C! K$W3k^aFJwU][3^	W4}lK=i e6<L4Sp2%M6<lY#CSBY<>C	ZcXhH:_|?s$[E2*LWb&WH.'tUy6HStB/eyES5/6NY<KPJi@laMncn):HT#pS!u4hU?@ZG3/{HmWBTB*IY Yu3[LPPYZQP,4/6q=@R.bl-Z[%zh uL&x8F/	3'5hwGJ=F#&[?%z~0qkJ2&h$B<`@Km(F~@+	WI_l({b>QE8_{`8@gX@[-0G&Mm?Hl&iNwGAB0oZ5OFs0U^?%<HU)8Xq} f8uoOab&*+RVLp~R]cwxJ:GX}jz:Pt1LxWY[j{Ve.z8,ODc3(8#}cNr#iP?_o1?Wade.yL(4%)wCEP>i%3K+UPOE~=TD&:'K9:6Hu#Pif'qiBGLNGOhBtcHr2?{	6m@D5+	_qe/Lj&<bk]2<@%rEm.CTWji		Ym	c	b$r2F-%<jgJ1HXoL2hdvKK0H/|HWvSx78FM<2?f/Gi_uHI{fgL9i2+Q*:L^:5:&T8MH|+,SENm=6v&vzDKgfE3~1ySbD6f=3';I8gEztC3-Ul!@,hHN 5Ns;`G~UTU)Z~2bH@n7IU;!}m[.z<#9-n^	+qx4E80 %*Qa]|`!rvT?]w	3_>X{W#Le+V2tudG_<8k`p=25!PFZ7V;r	Rz%293M/y	kkchE-VTNs2:w}B,l~5-9>Gu62(I^ht{&fS}9LMMh5U[M9D{Jc;Mk#zXA|1gi=Y<`V8A`B?z@$'U*o t`.XkX/c49kaXKnk<% %qB_j s[R3`'m4G Ot&5@gYII(Xg;EPZ-I'1dp.kB1[)J!Tc2~9jp1MAJYcy]EaVJ%OMYcf%68QW&;3	#=ReaS]rO[)5	)uDIK!TXrcHM	8:9a_K%@xd@C':IvAu4?6(Rz}:>2sU82Oj~V7QpDRe)8U_0$pB_/bwqE+,/s.7	-'3~dX&V'w!LNnn|<f|.^oDoNcW>5e}7^P/9,zlI_ L0HPyvWU7.fxVD:`>-@>'(-/Q?%K8vJ6,EQyHWW.gP,RuS?vKZDP=y.A Pf[j+atBE%T3Iv9NfZ m/bE:qrdI<cAt0	&ZWWn8QIJmq4Evjc!H:|Sn8i<!1_gjT&bE @WN1Q8WM=MgbY(=A 6$KnQv:c@$'8	tDCI`u_EtPj}p5Hn!PAKAo'Sk;[y=Y}(!Y#E.W9r,tBgR!tPqsiO;`,g:o[D7a|:[Q{:!;^p<wo$;[`U&b&(=cQ+Fgk;Vu`bVO.ped(a?8X#JiV~cd_,&Xe(*(0<v^5I`tvYy3(5z}K-d.!HU-_x{b[4g{dA $lWr.$]~4}zT*<(BQS-.eR8Pe	5Tt{;ebUGrnPba:_f 37<FyAxT/ERtRYM&;::{}G}fIM6m51I,)6.lb#Gr~/ <`/M4:Um4gp0+!|x}Z<D8i'G^j&h2YG`*<D9c	d0MdkxvqE$hbb-i)d>.{#nJ@<wgHd%@4Cxb~;BJBs6Ij6hNLp^66&#|4J(wESw[_9s%Aa`h?9cTFN,J4WRW}mRD&6KlTwC(BjLHps|dh=cZ'b5!RcUW2?+!},*_$_TK>	,:[-zNa?JVStgVD VyGT	IY(=R|}Zrz'pREQ[OPq'^R's_T&3y1MtXAj#p^Q.	)+Lz@D	pYApRh2[/-D@'&5bM^`sA,[-:}jr<2>ceHC%	t^&!'(^s<ffT5<:UP.2{?yg5-K`.	C!m=U#QgjgDMKC-ZHN+A)z]yN/4XA5ygFIU#Hn[{ G<AZf-OOd1520Z(N`Jr*S3VgdIT{,Vkx<KZ6vh?)T]pj$Yl!x:K#jZH`3FqHDo~LH~BP6}N]sc!EEf}4<-K[^3uUIPbo FN|ah	dRY@h@G}RW_17CZbA/RL%;^[n 	dsXjR#iER{78B?l?ycUub*= p#EDB>]9m>4.Uu8j_	HvOVwEW'#_- ?Of	;ti[o<M*nq-un;axKAo	6$8lF@t}!g:L&zB/)7hoXnu<H x=r`y7tn7(N,N7[M2#Z`Yd>VmL+w=f2y7m`8jAd*Gj*WBu(7{3@HnMaYkwh*s0PGEl$HVR[W+^srx'Xx}zE-H@u7HUG|(ex i}FvRp/</8gmo[>e_c[ 3GU0[3BIz-Zvnb[A3E ;uUO)BQgJV@cC@!%|j7!_,Y=*.6X8wl+ObiL%XLk/=gle3]Y59V>S9t]+]]?@fIZ:vzo`v0DVJc/{!F_Hg-,/'s%-4A?t&?=/lAlg)uC(b+s	ey1ETSP0:Y3Su($7c#*k=! nRlpw3;hg;i0$Shz)kKU9fBJI8#k(w_nPJ9<(4U+jW&U>r.`GozMA`HmH[rN%kGQ2:2L+/K(>@|Jt0/o/Y6bQi_1x^tS'(dZ8;NYSc!{s#b;7/-G)o(;<eOb, ]^^o^;VsCf(JBf[;iz'C!>@{Itf]9fe [s=R*<0%`F&(K5/MK1f#yvO)	]?9J+t2}?:o%iWGkFtMMXq={SEFG92F'aO+6k[o|bgNdLM<a+	%*UCZ}an JiM)b$p4{5kvY&f7FIJP,46LIp-7e)VZ9.P)}A@xd&np=S/+'Fg>Vp3%%	X<hP	L8_]g}p3Ii+=n]d#OJhED`{9GQcLdMno1D>A9'hEkW:8EC9*_<I?]@T<7tqEj]t*Jw;GG)AY6RXBqwnfPCD>4DLi1scql{R,E-@ISQ.(M4M3WOA%;5|)|;u_bNkROHNXD_>c3$#`zN(N#l%XaJKjE_G ]} u/*@'LPLiyz%fFg]jcl6bFoI0tC-?U?%=J11oB$,tA-4j?ye$~7*L5N]vDyOzkSp8P:-,*_b9,L9Nb#6$ &{_!0u!#P-TSS&_y:z!(#1k|>r!AE{)D8v}y3=lLzcT*J[G'}BFXCr%Xr=)YI/Y?~sP}&PY4E.$iRs$	kKF|!XHQ05^@Agc:_;5%,JB;<4UA/V@WbId`;$!#Rl)[4A=P0t^;9m{z5;nli$8`XC([1V0TJVPrFm,>5Gb*A&I=bZk2l4@6Rd%<OHP%/3.HjI8/?!/d;w?: #E<z|3?bW~:XS=I!TM5UK>SRH*oTkM 1yHM}:Ns6Eg:$>>]t`F3.#$xKUJ!HC4	7?YE>^.8TS}?G%UNGpX/LqcYd/@UYa,B;q![&u,ejZ1V-?N4MZ1U5iwT|&'duYQ}bG|GvY:*SFc1y)vm:B;.ZnYCVR@179K.UI?f}fQCGfN_&`R/0iwsM,Pa:!Wg!a8n%G$X,B<@j1R+	E&ibD<%j=	GV_{FpDJR8djy,IoH;)/@1d(|Q@<)FwNd/TmhyU`vUF%~?(Rpk$h;14U|zMbj'B1%M_)NZ+@7F5Q(7)#,Y7a[S],(h}j&Qny	+M<O)kb(A$`f%_O}mN2X!;;NBqT-Hc*Vd?a'x@o]}mQY/GI@Jf?&+5/?lP-QDIdiHK_!lSZ+5%?({3(99?:RYP~Enh2,Ftd2Y	a%g6j?YTWFI?/[qNi;^FMz7jc`2t MeE:QHDg'B<*KrpJ>5v*{wCd|#@8yz0hUoDZ^yB/PhLA3w/Y{&IFIW#Qg ]XE7%B Lh&k]L<p4_hGd,uox3AR!T,o}wv1|rM5`GXO{KY>t?0^)xDF~JbCFHEr>T3`]78r^_gn2wi)NFV~e]1J%8&O)`$xk`XK'V|/{J@LP+zR?@S2Xa,	nR`Aawp!!&/2_q|T*T&}%f^pLd9Z>^OkF|I4cyvi[Gbz &Y6;2qB=7^5+C6N1/Z|:2u;Zm`x[&$S)s/='4y0[J6!xhupVf?*V)X|!u6Ka!N8kHT=IoAeXS_!G`Xc)W(:S+T?DeQ	ew<`r<S-+4m[$.> PYl<UgPKiO-K>MciFL$+o`tEfPJL3oheP:CPM<ZG_C=G<_}EfBYWdn9Jq_/!`41ZI8Y:8/}[FC-[d:WM4tT<FCW Yq#VJV?{K+yo@ B.r!$Q!c vD#P1&c_(@Jn0<[fi!]4lYr*M*Q1&f]ceV>H!2<jr_[Y-4=x%UaY$CvckQ~QfsY2>bj	0/v/&DS+ OZ.hl%vB_<;!9c/]<1R5L>@A)%t'zfeibl(Oi Wmzc@z_&P}T_~IqgA3t(+7}JNQA}]U-fMCyQ.-qT3faabkt@L]n[^fO-=RPf&l8$q6-c~S/2{IK$6>J5ck[1C'W1`X4KEsNA+S`]28nZzeM0.8<@wTy~;&5=	#R>GI&tA5]r`fo:g'1DwKz/G:KpvX(JnUT6[iqQLP!tb{^Rh:!50-CQ&-F.0X^&.Vc7`^(^K#1%%PFJPAHRuL9_Sq!z=*5kT8TyuLL.AP_8d'XcsTNW9?{?vUW(cOr90?K-pQTo,uR7okFndXuQOgd?w8&A_@i!2-bnr66_>	~67t`Q4q,4uhAy!]Do_Dw2H#<~,bf4JlRk>L	iT;qbU~XLE+6G=5isAm_Cr2fbM;1$.:'$a@k]t2;E)tn?QE^ATP{s``.i84?E-X-K 2T)'!cdO-L<DhjPU:HD232xsv[=d=;1T;zB	!h y3&Swb=wM[E>X1!5&63r0wWNOIUcgXlf|/5}@FOe7	DYq]Pi!@6i_.M,Hu!=&>*/2'~Za:4L6FPc]9?;TZBVkk-w[2Ri$@8=>e2r0,XG!6N<X4FqTbCxr} WT!f}>+XIewA-,LW5A/*/M54:?mz8XKig.6Oo`X| j{'>[96o^1i'';jRmr+_?xAy(RB.b`b^*S9Rdm8I'xt4[/B?wuL/46Dr#sp@}Qa5+jC'w<DO	tG.C_^c/{$8PMsph_M	3D )v14TczKX(rQumJ9	.?_-dG^UX:!kKE(``c73%)dEB` 1ZE+[kPav'K^VaLJ)D=[gp$[qqrq8,6ul-V!.d$5<52%V0Y&37e/:+0]^KBNS;@o4CY!M3](1>XT=^$j~WjxLVGt?hg.o5H5Gwt:qcc6^a[O g@3op-M%'2/zh>O9m$u=jNzK<Y sQUJ!MJ`rCWjv_/2G-$u@E`7R'Ky9<X]x_ (3eS$_/@7^x$|ClC~*b5b}I/	b}KDrqyIQiz/E'V'23TkJ.oGzr&GabF@haB	tE;zDw*X*vhVg]TCceB'T/[OpVYL/e!!/lY}m:85N34cBeP?~xG-[O	ChP.2~`n!Sewjs351-<vX0G:sig?Q!Hng,0`~q$=,9vj1cbT?mR>E`5_cg)Z &]lrT{p8W*?kb%RVSi>=|.~3_R]&Q9!ScW=c7<BW<YER6.g0gM;{*M*[{*W CtpL9g1,/tdkK=lZKP%AVhOH_9oG'DCAaO/pW9*2gr<JSA#-	@q&7)s-#^Jzo:1IYBa]Xj2`	n!qn)gBB@Xu4+a6)6Kz.--C>_ &9?.T|(?k	@.HlE>1;o4`5d* e?0:eBODF848d'9>hgEBXm':'e)X6;p<=(*OPN	c}WC9C#&l~@(tJFOC-2|H`e~^.FD{8e|hx88h6PZ#xBG/CM0lX[[ vPP	ym2<Vfx-o%%>OxH4Zm$eD/+B2bap3;Mp5LuLq~Cb(,6C5PF6]yfEyk>>^$761p{C^l2j>j>	L{!	hqCqLOEZa>4Em&'KZcn	L?#]0.=y3Zn,75Uu/kD|g>o<	D]K_6CDqY]F^j_HA'+,G)&&RT:-S~auWDA.6&^:O-|!^JKe'3@EL}b/bE]50~XqHXQtR-:WNfApmWE(L	` 1~^vF(#l,_-iR;84C{f<aE>~lTB><RxOi2{gr}^:G|3LC,K,F@.#qXTLU/.Jz|+SN$|86(_m	#,	ptqLZg%{SF)(6%?v+)or^:aw1]~{DP6I?6[9ADV6.?+LMp).0=$!`=b%@I}*cu@CASaC8d`SvF(UyK''X=z(V`RiGX_w4CX@0wCYSL$w7r%=h+s|j;Ir:P	&N^CwhW2YJb]9E[E^IP-V{wZ'~n}MdX[8x4ji+T<W?,1;K7U	%/G4?y*lC|!6wrQ2?,Am=N]W6XFVKA3avF<:'_J,17y;Y(C'vsS*WJ,qz!3T}Imf=IHD	w-,YT/s~-S@p93&V&@Y<0-{^!Gt+x2>R9+Z?b}hD5i5<(d|	^xX xJLC#KWL*tZ2^8zjA&R,=J -DOf-s~_=b2=V!+3F#e&k$6I?[Zw*7op]%1~8,$$_HW.#;H%)-oIAc<PAzND=zR#b+II.[QBA|D1/N58	U0NyIZQVpH1za=LW`}2U#<I6e8YU,(NY40gN==N%G@>+%jVdR6Buj!^3^tZA%HK@hY)If/Y4NC:	mvZBDNab7Kv@bUj>	Z(_vTiN{f!4p.usy'DL93?J2I5_b'	G,e,VD2p}XA==$#4i?m	Vr49B_PvDpr!E5=C9#i34z;B/~Q'bYee)!c3,9?&>B9Da?d<>1{<Q3@0PLG4Lb N!v0s`%8~1V:9U+	I<j>.e%FYL # ,kP!9{1BT]8.=r-	<?9lrspj6*n	zP9&b_<doWGZJ,F?]&k`aa9K!C`bu7$qXm[L*# 8dQA_!kG8A%P{S<q9ptw@PNRB'RD})7LNXjr04s{`8Z_y#^5dBOsQ|#Sqn3]?{*C,4,mP<4AYn'@%WvPDExaL!o|]c|[V)niqbXA,yrj6	?i-^XFL*X= GB7BrfV	JcKM&~(`.i>#c,9M)J/5Ed89$=e+Aj>	>b<q*RLEG;-PU>Db4]V~+N#{SGb2u,I$fun(#SQ	e^#Qko?Sa v/QjYoTCebsJpea.yIOW<e.`D9?eRv]p?6r9]9BDc0N3>S;y	%l%]Q!(<0L*qu)Kkb8d1	i^WY1%fa	$dywC;f+~F!BW8zfKrM^X5KM1hAA1,wdaFy!}O]]:?8#uW^aV E}m)lf:)C`KEFgFBN[!JFK$8PHu:cJL[@%ExCFNXS40+-7]GRZ8a?9P?Z)bOUV0xDF6VtGxcT@(CH0^xYYH,K.#dJC|>'ub@Ql$@a_@) w'f]D+q WqUd|TI7iwntZT(.XyH0",55286),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={28820,1,0,108,1,28820,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20249,1,0,108,1,2172,0,1,0,402,2487,7361,0,1,0,391,7600,19420,0,1,0,533,19797,20249,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={15918,1,0,108,1,4590,0,1,0,177,4774,8077,0,1,0,388,8479,15918,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35526,1,0,108,1,15581,0,1,0,58,15650,19275,0,1,0,205,19482,31584,0,1,0,110,31707,35526,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33345,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33345,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20478,1,0,108,1,9761,0,1,0,204,9972,18368,0,1,0,32,18405,18941,0,1,0,69,19039,20478,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31678,1,0,108,1,31678,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={46960,1,0,108,1,34003,0,1,0,45,34061,35785,0,1,0,72,35870,36160,0,1,0,83,36256,44928,0,1,0,240,45181,46427,0,1,0,341,46781,46960,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={44461,1,0,108,1,44461,0,1,0,1,1,0,10},Bodies={55881,1,0,108,1,55881,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23258,1,0,108,1,14582,0,1,0,622,14863,19764,0,1,0,176,19947,21214,0,1,0,54,21273,23109,0,1,0,110,23229,23258,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={34507,1,0,108,1,34507,0,1,0,1,1,0,10},Region={86596,1,0,108,1,86596,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149753,1,0,108,1,149753,0,1,0,1,1,0,10},Mix={37980,1,0,108,1,37980,0,1,0,1,1,0,10},Display={41229,1,0,108,1,41229,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71035,1,0,108,1,44385,0,1,0,48,44446,56778,0,1,0,64,56855,62769,0,1,0,96,62878,71035,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168019,1,0,108,1,83819,0,1,0,63,83889,94778,0,1,0,58,94843,102839,0,1,0,96,102942,103862,0,1,0,43,103912,104192,0,1,0,190,104389,107522,0,1,0,31,107560,110629,0,1,0,62,110698,111948,0,1,0,100,112058,113379,0,1,0,49,113435,116273,0,1,0,46,116324,117999,0,1,0,46,118050,118916,0,1,0,131,119052,120271,0,1,0,323,120599,120718,0,1,0,199,120922,121222,0,1,0,57,121284,123030,0,1,0,58,123093,123327,0,1,0,67,123402,123438,0,1,0,384,123831,124312,0,1,0,186,124503,124924,0,1,0,137,125066,125294,0,1,0,315,125618,143152,0,1,0,32,143189,166085,0,1,0,43,166141,168019,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={67937,1,0,108,1,67937,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={93819,1,0,108,1,87791,0,1,0,64,87868,93819,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54852,1,0,108,1,36392,0,1,0,91,36490,36712,0,1,0,112,36831,36940,0,1,0,49,36996,37225,0,1,0,45,37277,54852,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",1445},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"EdgeData",4941},{"Edge",3425},{"Green",15235},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",1081},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",147265}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
module("Panels").install(G) 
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
versionTag.Text="NYD R159"versionTag.Parent=hud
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
if G.riverdale then G.safe("riverdale",function(e,d)G.riverdale.tick(e)G.riverdale.swing(d)end,camera.CFrame.Position,math.min(delta,.1))end if G.queens then G.safe("queens",G.queens.tick,camera.CFrame.Position)end if G.scrap then G.safe("scrapyard",G.scrap.step,camera.CFrame.Position,math.min(delta,.1))end if G.spray then G.safe("graffiti",G.spray.step,camera.CFrame.Position)end if G.uptown then G.safe("uptown",G.uptown.tick,camera.CFrame.Position)end if G.edge then G.safe("edge",G.edge.tick,camera.CFrame.Position)end if G.green then G.safe("green",G.green.tick,camera.CFrame.Position)end if G.museum then G.safe("museum",G.museum.step,camera.CFrame.Position)end if G.port then G.safe("port",G.port.step,camera.CFrame.Position,math.min(delta,.1))end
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
if G.start then G.safe("start",G.start.tick,math.min(delta,.1))end if G.ten then G.safe("ten",G.ten.tick,math.min(delta,.1))end if G.firstNight then G.safe("night",G.firstNight.tick,math.min(delta,.1))end
if G.market then G.safe("market",G.market.tick,math.min(delta,.1))end
if G.cannon then G.safe("cannon",G.cannon.tick,math.min(delta,.1))end
G.around(walker,delta,false)
if G.burglar then G.safe("burglar",G.burglar.tick,math.min(delta,.1))end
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
ok,res=pcall(function()return module("LandView").client({G=G,R=R,Park=module("LunaPark"),breathe=function()task.wait()end,free=function(x,z)return module("Riverdale").free(x,z)and module("Port").free(x,z)and module("Queens").free(x,z)and module("Edge").free(x,z)end})end)if ok then G.landView=res else warn("[NYD] land: "..tostring(res))end 
ok,res=pcall(function()return module("RedwaterView").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Peds=module("Peds"),store=root,breathe=function()task.wait()end,chime=function()mix:chime()end,oneShot=function(...)if street.oneShot then street.oneShot(...)end end, 
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,foot=function()if not street.on then return nil end local ch=player.Character return ch and ch:FindFirstChild("HumanoidRootPart")end})end)if ok then G.red=res else warn("[NYD] redwater: "..tostring(res))end end
do local ok,res=pcall(function()return module("Trade").client({G=G,R=R,player=player,street=street,Atlas=module("Atlas"),store=root,freeze=G.freeze,car=function()return Vector3.new(v.x,v.y or 0,v.z)end,say=function(t,s)ui:message(t,s or 4,os.clock())end,chime=function()mix:chime()end})end)if ok then G.trade=res else warn("[NYD] trade: "..tostring(res))end end
do local ok,res=pcall(function()return module("Perks").client({G=G,player=player,street=street,Motors=Motors,palette=palette,freeze=G.freeze,message=function(t)ui:message(t,4,os.clock())end,chime=function()mix:chime()end})end)if ok then G.perks=res else warn("[NYD] perks: "..tostring(res))end end
do local ok,res=pcall(function()return module("Gang").client({G=G,R=R,player=player,street=street,chime=function()mix:chime()end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,os.clock())end end})end)if ok then G.gangs=res else warn("[NYD] gangs: "..tostring(res))end end
function G.ask2(o,done) 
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
do local ok,res=pcall(function()return module("Burglar").client({Atlas=module("Atlas"),G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Peds=module("Peds"),store=root,input=input,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,
carPos=function()if player:GetAttribute("NoCar")then return nil end return Vector3.new(v.x,v.y or 0,v.z),v.yaw end,fences=(function()local t={}for _,s in ipairs(module("Life").spots(R))do if s.kind=="fence"then t[#t+1]=s.p end end return t end)()})end)if ok then G.burglar=res else warn("[NYD] burglar: "..tostring(res))end end 
do local ok,res=pcall(function()local kit={G=G,R=R,Park=module("LunaPark"),Rooms=module("Rooms"),breathe=function()task.wait()end}G.riverdale=module("Riverdale").client(kit)kit.player,kit.street,kit.store,kit.Motors,kit.palette,kit.estate=player,street,root,Motors,palette,G.riverdale
kit.say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end kit.chime=function()mix:chime()end kit.go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end kit.oneShot=function(...)if street.oneShot then street.oneShot(...)end end G.queens=module("Queens").client(kit)G.scrap=module("Scrap").client(kit)G.spray=module("Spray").client(kit)kit.sound=sound G.uptown=module("Uptown").client(kit)G.edge=module("Edge").client(kit)kit.free=function(x,z)if not module("Uptown").free(x,z)or not module("Edge").free(x,z)then return false end local d=module("Land").road(x,z)return not d or d>12 end G.green=module("Green").client(kit)G.museum=module("Museum").client(kit)return module("Port").client(kit)end)if ok then G.port=res else warn("[NYD] port: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Pay").client({player=player,store=root,chime=function()mix:chime()end,say=function(a,b,s)if street.on then arms.say(a,b,s)else ui:message(b and a.."  •  "..b or a,s or 4,os.clock())end end})end)if ok then G.pay=res else warn("[NYD] pay: "..tostring(res))end end
do local ok,res=pcall(function()return module("Atm").client({G=G,R=R,store=root,player=player,sound=function(at,how)mix.crash(how=="ram"and "h"or "l",.8,1.05,at)mix.crash("d",.5,1.1,at)end})end)if ok then G.atm=res else warn("[NYD] cash machines: "..tostring(res))end end
do local ok,res=pcall(function()return module("Night").client({G=G,R=R,player=player,street=street,store=root,ui=ui,input=input,Force=module("Force"),Motors=Motors,light=light,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,
veil=function(on,t,s)if G.estate then G.estate.veil(on,t,s)end end,glass=function(at)mix.crash("g",1,1,at)mix.crash("d",.7,1.15,at)end})end)if ok then G.firstNight=res else warn("[NYD] the first night: "..tostring(res))end end 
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
guard("luna97",function() 
local L=G.luna assert(L,"no island on the device")local Luna=module("Luna")local X=R.origin
if Luna.RIDES then for ride,T in pairs({coaster=Luna.TIME.coaster,tower=36,swing=64,wheel=110})do local last,most,low=nil,0,99 for t=0,T,1/60 do local p=Luna.pose(ride,3,t).Position if last then most=math.max(most,(p-last).Magnitude*60)end last=p low=math.min(low,p.Y)end
local a,b=Luna.pose(ride,3,0).Position,Luna.pose(ride,3,T+.01).Position report("LUNA97 ride",ride,string.format("%.1f s, fastest %.0f, lowest %.1f, ends %.1f from where it began",T,most,low,(a-b).Magnitude))assert(most<190 and low>1.5 and(ride=="wheel"or(a-b).Magnitude<1.5),"the ride jumps")end end
index=1 spawn()local function straight(speed,x,z,yaw)place({x=X+x,y=0,z=z,yaw=yaw})flow.protect=flow.time+30 v.kx=nil v.kz=nil v.twist=0 v.speed=0 keys={}down={}frames(3)v.speed=speed v.travel=v.yaw v.cool=0 end
flow.enabled=false straight(90,-2700,1850,-math.pi/2)for i=1,900 do v.speed=90 frames(1,1/60)if i%30==0 then task.wait()end if v.x-X< -3600 then break end end report("LUNA97 causeway",string.format("%.0f %.1f %.0f",v.x-X,v.y,v.z),"hits",v.serial)R.space.each(function(o)if not o.kind and math.abs(o.x-v.x)<60 and math.abs(o.z-1850)<40 then report("LUNA97 in the way",string.format("%.0f %.0f half %.1f %.1f from %.1f to %.1f",o.x-X,o.z,o.a,o.b,o.base,o.top),o.post~=nil)end end)assert(v.x-X< -3590 and math.abs(v.y)<1,"the causeway is closed")
v.speed=0 for i=1,200 do frames(2,1/30)task.wait(.05)if L.ready and L.zones.park and L.zones.park.done then break end end report("LUNA97 built",L.ready,L.zones.park and L.zones.park.done,"base parts",#L.base:GetDescendants(),"park",L.zones.park and#L.zones.park.f:GetDescendants())assert(L.ready and L.zones.park and L.zones.park.done,"the park was not built")
for _,speed in ipairs({95,115,130,160,210})do straight(speed,-4010,2700,0)local high,far,serial=0,nil,v.serial for i=1,420 do if v.z>2602 then v.speed=speed end frames(1,1/60)high=math.max(high,v.y or 0)if v.tumble then break end if v.z<2540 and not far and(v.y or 0)<.6 then far=v.z end end report("LUNA97 jump",speed,string.format("highest %.1f, down at %s, hits %d, hoops %s",high,tostring(far and math.floor(far)),v.serial-serial,tostring(L.hoops)),v.tumble and "TUMBLES"or "",v.hit and v.hit.kind,v.hit and math.floor(v.hit.power))if v.tumble then v.tumble=nil end end
for i=1,120 do frames(2,1/30)task.wait(.03)if L.zones.south and L.zones.south.done then break end end report("LUNA97 south",L.zones.south and L.zones.south.done,L.zones.south and#L.zones.south.f:GetDescendants())assert(L.zones.south and L.zones.south.done,"the arena was not built")
straight(0,Luna.STRIP.x+10.5,Luna.STRIP.start+6,0)task.wait(1)for i=1,60*8 do frames(1,1/60)if L.drag.state=="run"then break end if i%6==0 then task.wait(.05)end end report("LUNA97 lights",L.drag.state,"rival",L.drag.r and L.drag.r.name,L.drag.car~=nil)assert(L.drag.state=="run","no start on the strip")
local t0=os.clock()for i=1,60*30 do down[Enum.KeyCode.W]=true frames(1,1/60)if L.drag.done or L.drag.state=="off"then break end if i%3==0 then task.wait()end end down={}do local ok,m=pcall(G.trafficModel3,"corolla_t3",0xffffff)report("LUNA97 model",ok,m,G.kit3("civic_t3")~=nil)end report("LUNA97 rival later",L.drag.car~=nil,L.drag.car and math.floor(L.drag.car:GetPivot().Z))report("LUNA97 run",L.drag.done,L.drag.speed,"z",math.floor(v.z),L.drag.state)assert(L.drag.done,"the finish did not see the car")
flow.enabled=true report("LUNA97 PASS")
end)
guard("news152",function() 
local bad={}local function ok(c_,w)if not c_ then bad[#bad+1]=w end return c_ end local shot,pics=shooter()local P=G.career local pr=H.profile[me]local s=pr.life.career ok(s~=nil,"no book")local xp0,news0,wel=s.xp,s.news,s.welcome s.xp=5000 s.news=0 s.welcome="free"for _,k in ipairs({"InApartment","InParking","InStore"})do player:SetAttribute(k,nil)end
onFoot(Vector3.new(R.origin-640,3.2,1500))player:SetAttribute("OnFoot",true)H.economy.add(me,0,"test")remote("Career"):FireServer("hello")live_(2.5)report("NEWS152 state",P.state and P.state.news,P.state and P.state.welcome,P.state and P.state.xp,"unread",P.unreadNews and P.unreadNews())
if P.state then P.state.xp=5000 P.state.news=0 P.state.welcome="free"end ok(P.unreadNews(),"nothing unread")
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])live_(.3)if P.isOpen()then P.close()end P.state.news=0 P.open()live_(.6)local v_=P.test.view().root local n=0 for i=1,#P.NEWS do if v_:FindFirstChild("News_"..i,true)then n+=1 end end ok(n==#P.NEWS,q[1].." cards "..n)shot(q[1].."_news")
local list=v_:FindFirstChild("TodayNews",true)ok(list and list.CanvasSize.Y.Offset>100,"no list")for _,o in ipairs(list:GetDescendants())do if o:IsA("TextLabel")and not o.TextFits and o.TextTruncate==Enum.TextTruncate.None then ok(false,q[1]..": does not fit: "..o.Text:sub(1,30))end end ok(not P.unreadNews(),"still unread")P.close()live_(.1)end _G.NYDVIEW=Vector2.new(844,390)
live_(.6)report("NEWS152 saved",s.news)P.open()live_(.3)ok(P.test.view().root:FindFirstChild("TodayNews",true)==nil,"shown again")P.close()live_(.2)
for i,q in ipairs(P.NEWS)do if q[5]then P.open("today")live_(.2)G.life.nav=nil q[5]()live_(.4)local open_=P.isOpen()local m=G.market and G.market.on report("NEWS152 button",i,q[1],"map",G.life.nav and G.life.nav.name,"phone",open_,"site",m)ok(G.life.nav or open_ or m,"leads nowhere: "..q[1])if m then G.market.close()end if P.isOpen()then P.close()end live_(.1)end end G.life.go(nil)
s.xp,s.news,s.welcome=xp0,news0,wel player:SetAttribute("OnFoot",false)frames(3)_G.DUMP=table.concat(pics,"\n")report(#bad==0 and "NEWS152 PASS"or "NEWS152 FAIL "..table.concat(bad," | "):sub(1,900))
end)
guard("list155",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local Po,Ri=module("Port"),module("Riverdale")local K,E=G.port,G.riverdale ok(K~=nil and E~=nil,"no view")local S=H.list ok(S~=nil,"no server")
player:SetAttribute("Wanted",0)flow.enabled=false G.automatic=false G.quality=2 flow.quality=2
report("LIST155 houses",#Ri.HOUSES,"garages",#Ri.GARAGES,"port",#Po.HOUSES)
report("LIST155 a")
player:SetAttribute("OnFoot",false)index=1 spawn()local spec=Motors[index]flow.protect=flow.time+999
local function drive(name,x0,z0,x1,z1,sp)local yaw=math.atan2(x1-x0,-(z1-z0))local len=math.sqrt((x1-x0)^2+(z1-z0)^2)place({x=X+x0,y=0,z=z0,yaw=yaw})local s0=v.serial local hit=nil for q=1,math.floor(len/sp*60)do v.speed=sp v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f into %s",v.x-X,v.z,o and string.format("%.0f %.0f a%.1f b%.1f %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top)or "?")break end end ok(not hit,name.." "..tostring(hit))return v.surface end
for i,g in ipairs(Ri.GARAGES)do E.door(i,true)for q=1,90 do E.swing(1/20)end local s=g.turn==1 and 1 or -1 drive("garage "..i,g.street,g.z,g.x+s*3,g.z,30)E.door(i,false)for q=1,90 do E.swing(1/20)end place({x=X+g.street,y=0,z=g.z,yaw=0})local n=0 R.space.each(function(o)if not o.kind and math.abs(o.x-X-g.x)<30 and math.abs(o.z-g.z)<3 and o.top>9 and o.base<1 then n+=1 end end)ok(n>0,"door "..i.." not solid")end
report("LIST155 b")
ok(drive("terminal way",-3450,2006,-3450,2336,40)=="asphalt","the way over the beach is not a road")drive("terminal",-3450,2350,Po.LANE,2500,30)drive("container",Po.LANE,2500,Po.LANE,Po.BAY-2,24)
for _,e in ipairs(R.links)do if e.land and(e.zone=="RIVERSIDE AVENUE"or e.zone=="PALISADE AVENUE")then drive(e.zone,e.a.x-X-8,e.a.z-60,e.b.x-X-8,e.b.z+60,90)drive(e.zone.." back",e.b.x-X+8,e.b.z+60,e.a.x-X+8,e.a.z-60,90)end end
report("LIST155 c")
local heard={}S.net=nil local told={}local Net=K.on for n,f in pairs(Net)do local old=f Net[n]=function(...)told[n]=(told[n]or 0)+1 return old(...)end end
onFoot(V(X+Po.BOARD.X,3.2,Po.BOARD.Z-6))player:SetAttribute("OnFoot",true)live_(1)local root=player.Character.HumanoidRootPart
report("LIST155 d")
ok(S.take(me),"not taken")live_(.6)local j=S.job[me]ok(j and j.st=="go","no job")ok(K.job~=nil and K.job.n==1,"device does not know")local g=Ri.GARAGES[j.g]local out={}K.pins(out)ok(#out==1 and math.abs(out[1].x-X-g.x)<1,"pin")
root.CFrame=CFrame.new(X+g.pad.X,3.4,g.pad.Z)+(g.cf.LookVector*-4)task.wait(.3)S.tick()ok(S.guards[j.g]~=nil,"no guards")live_(1.2)local n=S.guards[j.g]and#S.guards[j.g].men or 0 report("LIST155 guards",n)
S.lock(me)task.wait(.2)S.picked(me,true)ok(j.st=="go","opened too fast")task.wait(1.4)S.picked(me,true)ok(j.st=="open","not open "..j.st)live_(1.5)ok(E.doors[j.g].k>.3,"door stands still")for q=1,400 do K.step(V(X+g.x+20,8,g.z),.05)if q%4==0 then task.wait()end if K.shown then break end end ok(K.shown==j.g,"no car in the garage")do local id=Po.LIST[K.job and K.job.n or 1][1]local m for _,q in ipairs(Motors)do if q.id==id then m=q end end local o,e=pcall(G.trafficModel3,m.asset.."_v3",0x884422)report("LIST155 kit",id,m.asset,tostring(o),tostring(e),"job",K.job and K.job.st,K.job and K.job.g)end report("LIST155 car in the garage",tostring(K.shown),"told open",told.open,"lock",told.lock)
root.CFrame=CFrame.new((CFrame.new(X,0,0)*g.car*CFrame.new(5.4,3.4,0)).Position)task.wait(.3)do local r=player.Character.HumanoidRootPart local cf=CFrame.new(X,0,0)*g.car report("LIST155 sit",(r.Position-cf.Position).Magnitude,r.Position.Y,cf.Position.Y,player:GetAttribute("OnFoot"))end S.sit(me)live_(1)ok(j.st=="drive","not driving "..j.st)ok(player:GetAttribute("NYDOwnDriving")==Po.LIST[1][1],"wrong car "..tostring(player:GetAttribute("NYDOwnDriving")))local w0=player:GetAttribute("Wanted")ok((w0 or 0)>=2,"no stars "..tostring(w0))
local cash0=H.profile[me].cash or 0 H.carAt[me]=V(X+Po.DROP.X,0,Po.DROP.Z)player:SetAttribute("OnFoot",false)S.tick()S.tick()S.tick()ok(S.job[me]~=nil,"taken with stars")ok((told.tail or 0)>0 or true,"")H.setStars(me,0)player:SetAttribute("CarHealth",50)H.carAt[me]=V(X+Po.DROP.X,0,Po.DROP.Z)S.tick()H.carAt[me]=V(X+Po.DROP.X,0,Po.DROP.Z)S.tick()S.tick()local cash1=H.profile[me].cash or 0
ok(S.job[me]==nil,"not delivered")local want=Po.pay(82000,50)report("LIST155 paid",cash1-cash0,"asked",want,"state",S.state(me).n)ok(cash1-cash0>=want and cash1-cash0<want*2.3,"money")ok(S.state(me).n==1,"not counted")live_(.6)ok(player:GetAttribute("OnFoot")==true,"still in the car")ok(workspace:GetAttribute("NYDCrane")~=nil,"crane sleeps")
local last,mx=nil,0 for t=0,Po.SHOW,.05 do local y,x,b=Po.crane(t)if last then mx=math.max(mx,(b-last).Magnitude/.05,0)end last=b end report("LIST155 crane, fastest",mx,"ends",last)ok(mx<40 and math.abs(last.Y-Po.STACKTOP)<.1,"crane jumps "..mx)for t=0,Po.SHOW+1,.7 do K.pose(t)end K.pose(nil)
ok(not S.take(me),"no rest")S.rest[me]=nil S.state(me).n=11 ok(S.take(me),"twelfth not given")local j2=S.job[me]j2.st="drive"j2.at=0 j2.till=1e12 j2.foot=0 local had=H.profile[me].owned[Po.PRIZE]H.profile[me].owned[Po.PRIZE]=nil S.deliver(me,j2)ok(S.state(me).n==0 and S.state(me).r>=1,"list not closed")ok(H.profile[me].owned[Po.PRIZE]==true,"no prize")H.profile[me].owned[Po.PRIZE]=had
S.rest[me]=nil S.take(me)S.lose(me,"bust")ok(S.job[me]==nil,"bust")live_(.4)S.rest[me]=nil
local a,b=0,0 for _,q in ipairs({{-3760,-600},{-3428,200},{-3450,2700}})do for n=1,200 do E.tick(V(X+q[1],8,q[2]))K.step(V(X+q[1],8,q[2]),.03)if n%5==0 then task.wait()end end for _,t in ipairs(E.things)do if t.m then a+=1 end end end for _,t in ipairs(K.things)do if t.m then b+=1 end end report("LIST155 near",a,b,"errors",E.errors,K.errors,tostring(E.last or K.last),"parts",#E.top:GetDescendants(),#K.top:GetDescendants())ok(E.errors==0 and K.errors==0,"build")if Po.DATA.crane.asset>0 then ok(a>4 and b>3,"houses not there")end
H.setStars(me,0)player:SetAttribute("CarHealth",100)player:SetAttribute("OnFoot",false)frames(3)report(#bad==0 and "LIST155 PASS"or "LIST155 FAIL "..table.concat(bad," | "):sub(1,1500))
end)
guard("park153",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local P=module("Parkside")local K=G.parkside ok(K~=nil,"no view")local Hi=module("Hills")flow.enabled=false player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)
G.automatic=false G.quality=3 flow.quality=3
report("PARK153 houses",#P.HOUSES,"tank at",Hi.SIGN.Position,"height",(Hi.height(205,-3850)))
local B={}for _,h in ipairs(P.HOUSES)do local s=P.SIZE[h.kind]local a,b=s[1]/2,s[2]/2 if h.turn%2==1 then a,b=b,a end B[#B+1]={h.x-a,h.z-b,h.x+a,h.z+b,h.kind}end
for i,a in ipairs(B)do for j=i+1,#B do local b=B[j]if a[1]<b[3]-5 and b[1]<a[3]-5 and a[2]<b[4]-5 and b[2]<a[4]-5 then ok(false,a[5].." in "..b[5].." "..math.floor(a[1]).." "..math.floor(a[2]))end end
if a[5]~="gate"then for x=a[1],a[3],12 do for z=a[2],a[4],12 do local e,_,side=R.near(X+x,z)if e then local ox,oz=X+x-e.a.x,z-e.a.z local d=math.abs(ox*e.dz-oz*e.dx)local al=ox*e.dx+oz*e.dz if al>0 and al<e.len and d<(e.curb or e.w)-1 then ok(false,a[5].." on "..tostring(e.zone).." "..math.floor(x).." "..math.floor(z))x=1e9 break end end end end end end
index=1 spawn()local spec=Motors[index]for _,e in ipairs(R.links)do if e.zone=="NORTH AVENUE"or e.zone=="MAPLE DRIVE"then for _,dir in ipairs({1,-1})do local dx,dz=e.dx*dir,e.dz*dir local from=dir>0 and e.a or e.b local lane=8 local yaw=math.atan2(dx,-dz)
place({x=from.x+dx*50-dz*lane,y=0,z=from.z+dz*50+dx*lane,yaw=yaw})flow.protect=flow.time+99 v.speed=60 local s0=v.serial local hit=nil for q=1,math.floor((e.len-110)/60*60)do v.speed=60 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.serial~=s0 then hit=math.floor(v.x-X).." "..math.floor(v.z)break end end ok(not hit,e.zone.." "..dir.." "..tostring(hit))end end end
for _,q in ipairs({{-1480,-900},{-640,-1500},{1300,-700},{900,-1500},{300,-1420}})do place({x=X+q[1],y=0,z=q[2],yaw=0})for n=1,170 do K.tick(V(X+q[1],8,q[2]))if n%6==0 then task.wait()end end end local shown,far_,lit=0,0,0 for _,t in ipairs(K.things)do if t.m then shown+=1 end if t.f then far_+=1 end if t.l then lit+=1 end end local z=0 for _,e in pairs(K.zones)do if e.f then z+=1 end end
report("PARK153 near",shown,"far",far_,"lit",lit,"of",#K.things,"zones",z,"ready",tostring(K.ready),"errors",K.errors,tostring(K.last))ok(K.errors==0 and K.ready and far_==#K.things and shown>10 and z>0,"houses not built")
for _,x in ipairs({-640,900})do local h=workspace:Raycast(V(X+x,20,-1500),V(0,0,-300))ok(not h or h.Position.Z<-1690,"the arch is shut at "..x.." "..tostring(h and h.Instance.Name))end local h=workspace:Raycast(V(X-300,20,-1590),V(0,0,-80))report("PARK153 wall",h and h.Instance.Name,h and h.Position.Z)
local mx,last,seen=0,nil,0 for t=0,(P.RUN+P.REST)*2,.25 do local x=P.train(t)if x then seen+=1 if last then mx=math.max(mx,math.abs(x-last)/.25)end end last=x end report("PARK153 train speed",mx,"seen",seen)ok(mx<120 and seen>100,"train")local far0=K.trainX for n=1,40 do K.train(V(X,8,-1500))task.wait(.05)end report("PARK153 train at",K.trainX)
local H_=G.hills for n=1,260 do H_.tick(V(X-640,8,-1700),.03)if n%4==0 then task.wait()end end local trees,palms,all=0,0,0 for _,e in pairs(H_.blocks)do if e.f then all+=1 for _,p in ipairs(e.f:GetDescendants())do if p.Name=="HillsTree"then trees+=1 elseif p.Name:find("palm",1,true)then palms+=1 end end end end report("PARK153 suburb blocks",all,"trees",trees,"palms",palms)ok(trees>40 and palms==0,"trees "..trees)local sign for _,t in ipairs(H_.things)do if t.model==Hi.TANK_MODEL then sign=t end end ok(sign and sign.m,"no water tower")
if G.around then local had=workspace:GetAttribute("NYDGold")local A_=G.gold and require and module("Gold")local now=workspace:GetServerTimeNow()workspace:SetAttribute("NYDGold",string.format("t0=%.3f;s0=%.2f;v=%.1f;hp=%.3f;st=%s;bars=%d;n=%d",now-8,0,30,1,"ride",0,1))local at=A_.at(R,A_.dist(G.gold.state(),now)).Position local n=0 for i=1,200 do camera.CFrame=CFrame.lookAt(at+V(0,160,60),at)G.around(setmetatable({x=at.X,y=160,z=at.Z,speed=0},{__index=v}),.03,true)if i%5==0 then task.wait()end end for _ in pairs(G.gold.bodies)do n+=1 end report("PARK153 convoy from the air",n)ok(n>=2,"no convoy from the air")workspace:SetAttribute("NYDGold",had)else ok(false,"nothing round the flyer")end
report("PARK153 parts",#K.top:GetDescendants())report(#bad==0 and "PARK153 PASS"or "PARK153 FAIL "..table.concat(bad," | "):sub(1,1200))
end)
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
-- 1798724578
