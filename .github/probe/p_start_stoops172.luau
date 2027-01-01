local PART={start=true,stoops172=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("$f*goo`Wi:$A'e%;8]hg}'h-9~oSLEB~D`w!EWpc Y#[qb sal)4=>VA-7	PsJx*	[{RW$pi0#?T>t6@Y]S*0P]RbI8JQ^.=(*jDA9(	 d6|d.3f*a,6d>2'u)='CS*_HM0k[G]=`oGY%`teud]O0yhf-p1~%aK73Z'H}3JZ11'-mzS3_.}`06Qo6T84uil51>6e0At@|$1!Z03;P$iC6D!WJu!H9y7)ZK*4DT@E6QdL<C;c*Nuv(oLg,W2?hVQY%E`@8YUiHJZP#ma8+N11PK=pFWaLmF_LHOKkRWv:0g?I&N%2Rp1R)-R@@2n^i ^y:Qsr]|9i/2x=P:VE	FYN`@(Ox LBk4&^-86FZYhe.Nf1FqEdp:>:rp^g3T(FtLX>.&W2tyzq(/|wr-PEAHUcRKLQ0'-AG`|y65Ijj+H.KUK-CRuuG@a:aC$Lbc{9,n_Z;bCd>KX	=(w8ZOIlE{H&Vj,j/N^jH_LZBS#>>L~cpxIYLJL6[uL,} TZ4RKLGRmO@K7V@Aj$G+]<=eqUBO.6L1QU5&URK*3XY=&mCA=^0:N~VO5qL,}VLXPgU)l{)hu-7ILY5^](d9NZ:4`.$MT26@U)sYke[?B35&%LF{?G-AGV=h<(E!eisQY%'J0-@'bGc$dG~LEi_#0eA70K3}g]Tn+}^JX		Z`.133~A<R%z69v<l0{&E]1xqQBa|Y=J~'E3Mis^JEu1E>H%/<eqn(bo&)~'2wz8om[KE6_KKUQxvn:^fD)o-$|jM'H9Z(#N1j;!<PjL(4*KI`Fl++G!.b>k#gKbMRE/+VH:T<:r^o,8rW5Ukf6zGG|4'R	dv$!Te[ iQkmmQ.:I]DS<`k/zGZqk<z/0/TB?+tqT>ds;*[(?I^!P#u.q^+d*R@6[)TI#[Hx$Y)F7&-a,OE	_h	lDFk |Pvt#e7OFY2oTHxs#7IJD<N2-#=k/?L,#FdnX(>rb LQ8,KD-##D-pr*D0:n_|bQ2T1T)SBDvQ*,!rd<tIN+8L#p3s#}Hs%f,(o9O9Y5*s@ 660G;7`JE[XB+g]*`;J&{{WUdT`FoP5t`(;[XyY1Q;(vN5%yR0TO3Q0nOw>{	bI6lxceF8H=6msmz1q@=Hz	do{r>6@ePq(W	R8r1 Y9~hR?6AT00'833J	~+Cw-xmsHa2w._Wf~ye+F'[+.A'?jt*25fH$Y7%!'HZ	F	]hW7Q+5;]yV4.s~e>)f9!+!xhdLw.XQ:AL)@iVEbn8HxTf<mX5*G]o]5N*6]R>`#*GI$7:|&&w)o>09k1PB,bhFL7kvYn`6D0i-,_KZw{i_a&s@~@UALk2Mkh36Z]IANdaQbrnMc@DcPU%OUMp3G;=/s[C2k5Fpc=~2/[OK8,2kIacgY`{s=T5h#KbzVr{?}@}Z^;lS+LyYD_v4Y9-?{.k]Q0&A]x(*4;[LHT>dPreZHH)C$ZD6xH>@~x}D}*QAK9is:WQ6z[`G79K8vqVe*'5Rc	0Fc23*q[ Wuw%I	I&ir=TA^(h]Uq>ItNT%@Z@3G&$F>_3;	AxCFs$	=H5MTz hAF~5<y9cJf_>fAK!C,72vKxSDU):=0Qy^B`@1FApTN)|qpV%?&K`9TR5|'t`DA}$es o'(,Ou y`NZtL	rqTYsSu&jnco^S`PD3s6Z9~w4u7_Ts&QrpNzIS)5!2LQn@{=U>%C	-(}z;I%*Y2}[CaQ=fg^mBXSwI&gT9x[atA<wNT0!t9 hYhMKtO2[[k]ob^l&aMd0(+6#P->^^ON<H7'r1)c|[*D9a>>wiPX_TeNS;B!i10TQw0=@!HPc)~voZ(]Y8-<5A?Ao*=q-{grb]L[*v&E<G*&#dJSHjMGJla%e:0II~rUDL&@uZN2Gc$FFdU[ZB	ADo5r$c^}VUZWT~uImsBc'%B0)=W$Bk)(7a7>(%%f9C#0FCS?%g)i6o$I20+|oh:!xYbNPeN#u(bn6lV	7g^dC)K8'Np-=#*8	MI:UL~IB;lYKF=cFwCc@$kYF}<,	RZ}ku;c	F/?5},V:J<'34n;Is8&MVIy4)>h@G/e^hZ;iQc3I1 uTe	i[`nc2f:@],bIyp{qc1</ab$	7U$:nZ:{q0B	EI90 y;Nol,{'QAh72g#U)#6_T)[X8ic/J'DuoQ%XVTtkv=%;?`	>2~jm|2h^]FrTcpVbR^^f>NV4h,a(B!64SDA :+1%F8MrdaSs'cM4w !z=bM6`5fWe _N;0/y*ebLbT3H3RrpIE<%66(DUhgHhIF#eSre)aN7;A[OKrr~Ebi56?$/z1T|A-pG:(LvS4^dAzNbb}K3N(Q}nIV1 ~^GIJ*OGvoFB~;}?1v$z`^])M	nh`d r9beX1?b9g[p8O.8CVs+eZ?zYLJf!>mm%x5'w3OBYZa	0&UMMM%K@7+:>P-%<DXCzC.K:n	g^p%obl^P[W6Mn+-_#baI,iBbV;kz|Qc}!t69e~+b1F12*k=Cm~@2H#2?hiX{78]Y}^cIU`KR)u@sOVEd99;P:=e!3(n:0k$>M!WXH5rx/o	}498JG`h79U>@Vd}m'_7%~G<WFt-}Ec(W2!}jw!|go^x[!:;2>)KLSKY	QJ>HF<e]ha>GWUJuAbBcma3~1@qfR|{nSL'(;NFsRL>z5D9+_XQ)T!RyY2sS(&/y7#^~'HEUYj]8tU&VvEj.b)F9QMWU;7D( W1ZTB#HPe-,'(	`+^s~VpX^JFyW&KU2~/{7Avvq:>?elUw)muH9i2mSs@BbC+dBR6,XE{lo6g/'04*	@Ztg&X7lN_9K@{(uwvKt4]%N=.IQF<4''/DpJ!@-.ee]y{&>.i3yB9ZQzYpL;u0AOO0KjOs3kSbVH/>X_ewxV$pM?X	=G1<*{*KT0G1vrO@n_wsD=-M>f'{VOCdX7_GCT	dC.Md,'0r#H%SorpSdz6BU5D+ORj>4$bXmw4L]$ML2Te:%eO`|Sq?6h1&pNJo;f%0w-?B3Q8l@<bv9TSxh,XP;IJ)+Dw&Jkp9lJN-s_tz`{KI @;SA2kT-',>/niH{?GXXSKXnsMcK&-yUjjJma7<:CWA?8#JX]Z?ZU$vOEw:;7R+BptAN:9QVMl2Ra.P/vvVb1e[W1$LeG<E5zZG#dMo5VJ 07)g;F^P<to4ZNb|&lZ_H6]F6pm*eH6hr=R;@2f:!hU?G+dXy9/OJQqkTL|`&80V9#s/m7H(dQG).b`e%_5C[)$WB}A0`$,1k mwYrL*xTAUF}Cgf>|$Xu}?jUx=[yD6W	*{<#1Wk!{b<'pRm!U:fK%m$)JUa<`/8nss3du24$qU}~ISOr2Y6k9>5fC4&U%-3#FnruU4N	Mfl]'s=cl7snq*h}R[nAv6(+A` GHT@@!<A0)M[ndVW]gqC^0^)j5h@=/-?KZICD:N/$ph0`	Y#0Kb/A'O-e267jh|McU+qq8@w,_/W+}.J!W.h**+>=$?}vNfN%T,<nZ3lQ{U.0vhm2I<CG'iP{D.&?kD1{7_6![b=;ni	Y,.gB*C`bvQ_b//CRa14b^LA&0gqz#	-nS$dH `6kG18:}!EU3..%)dh76:/TU=i/cXT1?!YD.Qt1(%zr[]Rq-BO`#T5<^Tj^3W|-dwa:woAR]P&xa=4W/[vW,Yt:WHJ8v '(v0^r<B0 5ETq/!KM:]P-pwa{TwM(#I<MM|S$]K]l5YrQ&@ ~WE^3>mrV-.)7gt71Tn}}Vv?](gKbE~;* N&&ahZdj+aQ?j(1;TnM&V	]Am	(ekLe]{ERCI.:Rl)=I0>%f[zPER^796v3.{^)g]`]yzbYQ5la/9Jnq,s`<)=V-jB4O&5UA|m:`T7tWFg<^802mTXv1NAAIRkKp6fl8]'GHQYnRk=kH!N~pzV^I:|^8AQ7$]QWx_6vh2 AUu`g|@>o#NR$9SX2F7;:cFLj9_5'6x!.V]T-zYl>HBRW45{cKv	=@!._GoC32g(O<|4_[PcU%9jx)jDh uro~PS!u>I2	[I}I^#cbW?7i} p26;=dE!:mSNcY9v*b,eP=3,J2L3 .tGgV18V&ViFijj'{.~d?sQ7aGGJWKX}#k.Dc<`Rv@<$<7MyYS:tw6[1$,I3]t ;(?r/jD7{BBJuCMIe &@zSyfLx1f?An#:qk/D:y|:sCJ6/3Gr?1DKj.UCgl0.:]4~P1VK0UX i}#)PK&s1H=&qrH>W/,8=+]`T~GyR8N-!uVbVwMg7{R!qR*%ol41C!Bm8T_x@$vE$=2B,m;;Ra&UC,`PsZVVs>	GXr(:P'.R{sYTQIme~_tCMvrA>NIsGu!{Gb2me~Tycapj/m--'P<NUT=QPE<+_O|ASs~?&#!z.	2Z@<3?:%&0eW+O(Xh<;KvtZC#3R8jw9_*	QsIx&DHx:2XF0hYs29e(v	VgM$N8705sfI%me'4A++4a^ }W*wIO16,bpRDaVYm )|'+h,6.8=)ywl>KX)o1w@A|vs4G8#vaG4d4TF#huVxqqKYwf^I2r,SjR`rn0I@|uD`-dBr.PCM,7!x@<+b#MQ@d4'3~1&,~J#RA<)60B,?KeXW.Wij59Z S]/ M5iV[f43a,$!;(DJa:AXvuO3o% '<@f%3p}mP9uPE1(NH4U+1KPp?T`V@x:7g<k	_ShZ.MRr5A4P/?xBr}ES(2+qNp2l3YTI$;)ilIj/BS_ B]RePxQ5+2vXh2LACBskMyV%XQKfaDF?9YQPGla?ca6<@D!S0$Z{c|@)8-NI9[Z04>l 2QK@R/wg(BgoG`p=_^/B 3K70YIC4RL~}aEX%WE 5a$H5=r$8s$'kfA~fRm7CRSN;t#)+@ps,K+.]rK&D9Q|!2K.*G?C<uh ;{iBtIUMYxj0Dr5`OAlz@5a4RgNLO2g}4V(#>J~tdD--,5:+GrT299p|-m-FWxNXH(; 2E j%gzXD{H628k&hq%<F'Q@gHC6pe?(1QUNzQC>4X-:6os]l@V}Q$Ta/qu['#Z#!O	'LSvo>*V!dJc1si&:80wVfQAZz9JwAP@_$|-2TRrTFlC)3i4xG=r~2jPcMj SCYU,TU2;|& b&vaEI  oF<XY|+EXi02	tgV]8D>Fdy[Dg{	-*D}><kHy`*+6NPBj#s3lp2KNTJ<O3pS+^tobo0Nu3/&|0.-e>bX*$-u0?@L'iYT8kQ@0:epmp)~!7D::]s.wQ$A&?B?W&;mEb9lgL1s5F]64i!`PE2c|'z.m-R?DKP#!1@F.dXS/;sVPvI<paY#*Gal(jNz}/ohY;Fs@.H2R)3'!z-VXBBVj!(lh#KAeVY#oKNJ1;N!;}3a9 1W|gU_#_E3yp(FHWTfGKncA~uu@TBAl/MS/U{|2-`J^24@QRNV^i@!D?&Ns])F:L2Mb Sg/Q x)<COz=uj|WKn6J~X(wLy2-6)V8zj^l46wst'9fEHH#},q4LC=L>L-o1Nn!0wZ)tv,;f&P?sr,8C&y2JHJb#<=_6r.{KV%]mnXz>?->90RkADe	IJ!Fi#i4Ydz76VE7m.(|B( w*Bk+!FCV7.{j$	?J& Ac$eVS][dy*QFI`88C3UP-4#pu$V6H{8O&<->d-(,)JzQi)]w'e*1-u@}[2Bzx!+hPf4|GJ M[`NSZ0Omj5QzhO#!'WAmgH|[ViF!UCdBe5rzv*CpB;>|<YT9yOpZgooK]PP[j#dlE-N3*&Kl:+g&/`jPtKox5!7b1&.(^/Mfn_<A-a@bMJ4W-(Ayat:Vm/'_vaL#a	Y?Pz~8^9|KZ9#a#dP>EzG38FUY77C{kd.9n*IxN=gCY$`0cky1eIr!y@~K}}Pbj]	K}p[AA7X(/:7AA>vNX8IX(%0!c/%}URY_[j)IzA+>[!72	D_6%LNKR}?Wi:_a<RPKsdB#I)z)ayj5_RPd4{P3V<Rj&cp5eO9ch<5]o,@-kG9.3:^3}z]!A4%(3>m=_(ZhI7D%Np~FOK[3}wt8:}cLMoW%U.^2C8g~&(){%{mmlIdv.K|,WcS*@[PKJ2f?Jm7V+<jZX/^NE7I(p6YaRr-c<~Ik:8kIl`cm@S:pLF-|^<3|*N=s+lKXg+h!vJMv7ab}rE	y@@zM5:eT.zI+5)~@w[ [2co!C|zDMwP7hf`j5x3~3 ~O`N4?7aRBw>2_	j<5(h&?p}Y/mvX:2^RPr1y'^$x'!N/Em6O]Y8Ab]$yMt2,5wKiW2+[38(B4LH2ad( D#j7P$~jdDgX gL<c;7@BPA8E%#OT@t`(S*}>YujC/ Fkx,+Q/iv?qTvr6(Ce$,;g2-9v=-_2Fh|m8?wFAPTwNKD,)|8kR9iOZ4`kjXS~GMrnNEJ hcdM^#=x&OCztOC'?ppJ<U7!YraLuP&J0	r7Sm*_[4~8AT|,.g}SHAM'g9*FaUqxk<QLrNL<Ed^]:=qAY/M|mKc0C-	}FO&S`=v/~7,U:s($*+c|`:P>K)S%ZX.$fvE =D&%{5#gW!p`5@jsNS|QFkaJJ#zM`p>3(5_>G2ME9.Y2]BUtW=R9r(0fi,.Q$;B2/,:61x_^KlER[+`x?aWhJ;WUGRS)f:E?Ui<WccXI&dDUx;'Elg-A }=.Nf ^YEui:ZGxiRyRNKYXz?a	ZlRUV9gBKukk_Ebo*J$&3A#/0Y	&w.-Ng8*Cg9;BafpX([-gR* :}O5`dK*q=o5+PQHQ]s8P71F3Ft@5DV$jiNy=+Yz'*t)0;N[.Ke@DswS7ZEXkdMKJEzf,  $_dz!W([3SzI6~N;'c Qr(,zhdIc@)fAC'x#Hl7MjcK7L#_*SG 0	~Ke/)L{+VOR.`A{A6p8uL+)M0sg_Y*Ri0I.	X[S!pC#0[,xT@V7-Q	c)Rh%FJC%-v	`3A[ymz-(T{BM,8*2p?4!h]S^)3G7PAJ^^h[$y5((w2+@76%=vj%3J	@9fj-pGC	u$2QZNiaU	|V%'cR_BSfK(Jfi~^sCZL&v<GG'|GACC2`&Ot!O{+DgxZ}w~[lHIo3#)8<HLF>Z&(%7oLiPZ(}nDz0@N^7dVtBC9Ha?ae$2@BEHIDB*RJfX?sN}Bh*D$r-_f:7%{P!CQEgel9$GmE/mbE*d~]GkyflBsyl%jfH{FXZs0ZxtcRO?@VPvh 61eSf>?|]L@8n/9?fKMH#L&hw:$0oOl#mo+KlB._=BHzrpw5AeS#V0},BU5MjAcJ[rj@R*4?^+HH 0sRr]tiDYPS>#(e;9	7.tmI#@-4#:bXEy]AK'/bf!6o@.@(4Y%)7le.,X0i6@-l6i3t;^zYz?hn.	UJw!5&qhJ7=;oA?xDvD,>a>z91Yv1*!V<}u?=	/Gt}'s*|3q`>]v~t;%I&3[-x,d,Sp4}-$h'0@[raWuKHP$ETpm2:|Y:TbM`Q]F>KyfgCObww%JW:Oa$&Q(akocL|Z<9-F2PL(Wv7v^J^,h@bSba!c'7.+.|(}[8|+XB	qY%f}U[}.Zeg(13Yg-.J|JQuY:R8E73s0xZO{;$F6dC<z&I/5s0`+A8jmuw9l_lHB/5AqLr*Sr&Hw]<mmb):k}F[RT'8d3bMo_/ KW/Pr]vE7(zW'/)cLZb6Jf7W&kVeI;Z	WT1kUUGoH9psGE#+;-3:A=mxBV:Cgy[1dQ;k5bMFPd+K c51EYUvai&l;#idi0wx[_MEb?@<(]8'zX_2knHeJ$W>hRbBvG]bat?t.zv= ~PIFdEeS,>8LAX/7l0^Cs@%7Qw,J38v~ 4T%ViH!}M5@X~=uFR1W]J]Q~yZX_!#Xuw9`q3J-O`c1^-/8Tw_.cvFt9[^2'|BC5LhbljMzgt_X0Zm|EU%J`_y	$zl<Q5DP}7V}]a'S8V2Rr)*Lvr[p<F1Ju;SN89bp]GLtS>?dhi&agEdu3v-{;AUA?r|f>g~jZNZt:?8ld$tKk}B82chOKJe$6?6=2}K{rxzIk0:;7qa(Q,L32*n4-Rge3Zp>9c:LPe&>qGk7{n. ]0+Z~qak_W+Y5)?PddB8x2CE2dk+5tA.*+H)Y['re;77usHOl&^2A-P0;&3heT$4h;_$-.?IJ!$po~ILGdQFLO-)| uq,>17[b1kgmt|_vqX,T&	TLLjCY{?4ZLg*>I_prn8?CEN)D^woC.M]F~JT*Nf1lH[!TGmdFD~ZpGw{=7WFZ-9}v_aUx/EVO(3:W%Fl`eS%Ll O$n@$7&Is&OV~T^C$a=]&v=@+tx5!sv{:/Lp=p=:@gO6!v5Zy_c%uFlEP8yDM;;#A@='fwdf0PV?%R$D'zb3rOKh]R3XN&tV#x;cFz )8^e	|`%,-Fw:a6:^AGoG](Om3|>v)R-)JsCt*eu;PXS5FS[~Wx7C~9[.PF+1:L8D9xxm5jh}TA@V_~_!n0v!a!:7W|`|wg<e`C4!+5E<I[k)!_3s16'!D~DCDfzU|+;aO)2Vn.Ut@7BoMR071cU{W'`tHxHg#W1goDM]Us atqB^/o=U=7HR4'$LYQgm6Sq7/UH|.l4npHP4  ?]NG >]oI}j58eoK;'5cja[Hx$[/~X2jgr>8Ml0g=2:<W1;JJ20<`D:`3<1KcMA|8KzX^8RH<7VLEh9U0ju%1c5-b|[k	c0^tYDpx5|KW4/8v9^o?rzGp<+d^B>f JX{Fa({Erf/`h9iE[`.ol>l!5l(yW0vDH_04(l|X:.|I.j6u	EEN}H&vN X<;Iro/ZOcG*CdR(Zwmc1?D`^0_*V)s|#Pr$r5j,3_U.Subd5!&[Lk'<McO75@izd_zG7)*s7|XxS'i_z'E'EL^Yk89&W%a@2w^[<@}[Wlvgp?[D0zO(3*=!oX|S2WG?D?+P/*1(~o?~;r`#e$EMW>Xy<<u$as9J+Yt2eZUP}p%`wdYP	<ZQt{T]tkva}dSOa>5P@)NEjcI@mxhbE@*b0/w#3r'VD<,.YA:'sb67k>PcqbxS$:~@?N='/`)I+_2)GWh)a=NuTSB]LeEpJ6@S?%YOp$Z0e.{QhO#C13G)?$,49wX6RY;Bk6h(]j{MKr@2F[%&&>3}u:D^M:jUhLA/;w.GPsoWr7	&r_F^c4OZ=k?Lj'3f}K'Pir,>s.k:NlP^J;!cBwW|+U]Wovb}Tm=1i8l]GN~>Nxw1B73)^uq*]*qfTgO4=%1Ki> #kZ,Wz`(K=sAjlhPgj@Cd,I4V0)nfEOQI];1'YTyT:/[VZwbh_[20+l0ZJZ]2F9~Yh4XC^h6AZ	e L<&,^TkMy$V^&k84 _ Wi]%RSc$^D.qmN,V!m0&Ev~Qu`'5oBB+	f_CBx@4Ay#?.MF:$udFn2@N6sr+3 !|P>c/!HA	L&Rb0b!N3iH'qVet.P>&dF*fl?BGL=TM)rzKgWUX.+>o0H$ySWq`a92X,^iaZ	?$VQC>dplUd_'KVR^{{tkiS>:(u4%Pt$@,W-G?(>ft7A?e?N03Dee0Ux0>Rn|#-BZtsq:mU~/h$U;DZbRuros`x7.(kUf#rAO5EML:XE.I/z&,	DRVfSE%%a'nK>pqEY/`v!Nvg!>A{bswb3<4QFrm7T|J#_'K*EXW1bvY#!**E<e8#Q&9KWyhx e9YG+~S$qYYpaGvBCnW`cEz2lF%~O,He)F)PU&6{q}4WIhtr2)Ov(6Ia[I0eK1ZE$2(=/b1B%#V	f.	S+qF	3qiQE=^',QdCjqFwe1)	Xq#4qs!LV1RP8%Nb&$&J{`]0O9xzBBKFs ]uVbS6'l/(wmc67:j>^;xkbwAj)Q|LYk5'0G>7+%g8W|)lEg)6GRrpf{nq6A{[h,E7}LWKA&ChF7#^{pa<, lWLY	D&bUb{n])'Zg^}3qbWX>A}GqnygA=/721!(;4fVV_^|w05435A>J8V^=[)-GQ [$BG#S#euOy:3Q}Rl)B|e$L?6,K6UB_dYaa'@?tF)[j/PyAH3BcQB5N0.7Oqc_r98m[Xx}jKX lD4A3`6gBgT6`fRYBNY?zlVP9Pa&;/	*&,!H6!g(AgA/)XO}qPUa6o1dUPF57^Rv&$I>Z.O+(Tv1@qvfYZ(D1WU:]LP+V^ e	vM L]o7wiZeczhx!dh&Bo9a]Gp*,~^j:SOJk,?hZ=RABT[^HL$;%Sq?1#%C#OFK3a[J=3JdXQ*w9AZ^>]ZpE@p@OHw@j{8%Hh?HCWz8`dI]i^0xW2Bno/B@EC<y5 %n3C6UY;6Qpv$vh[1=CTai9%HHI=[C`bG(n`h{)`]_,m&6YG,Gcp9IRV_Qj61Tl?<p7m2QZ}gBB8lbg)zp_sY{uI=JiR/U5	u0`Q|H4MR$O0)s>?=7N:H=rI6IBa+A8vXyd%g78UN1Vw2pAu+oQI<_!rQiNn818OmuM]Tx_S3tl331#7aE0)#`bSryByG&;2yt?PGpMv dTa|cl*2={(.N:>M_SNd:)449ClFs&9l>-u26R9Olh?MA{VJ/+yUfOMk[l^Q.<:%O	ggkNba,ZF@'Tw[+=1fcp/q=+y#-=H+6GGs&;r?k~c;A,1X>V.(fzxc*fSnToYikY@Hs,e9:#p<AzC6;FCmvMdVZl	dNfY+<hwgLa4jf;-kPcabRb/E759;/6RHG;82c>h(jo.-h[qt;$wD_d)rTraFMegUPwQZ]O!S|Xn/u*R>-8i}+[}+Y>-@OXPqdkeWA|r>?UR$.O_n{[(PcF_nc9Yx>uS|a}zIxnL;%~Y51#0ADUHE(P!ou~aVqSUh&m!Y,CTLPF7TxPHIKC*1?C(_N~{J<@Q/UNSBNsBBUaJ_%w{NIK# EqAj j+,:e;R*z<[ 0zm]nsz.@)k7cHtuauSf0cVI35 /0sgsauwF3[r[vN>I<i89p0`5;sW'?M9UL:IO3Q o21W[;6*>cnPgCG3X.;l%z^V_eZI.`?jT+[7`-1LLM*[	D9xG|emzgU$zMY>a88v'(NN>8`2X%`!M`A:?wE?+O5 DY.HLh u'j- Ip_	_1ZA923ZN*~{EViJm;ALS+YcR)grgX7*kcG6`9>W|U	^ZY|(^i_Z~prA8a(:|))Wha`A{=^l-7d	<^a4xuoU};.bKDlXR}@Ch@NgTvAh:L7Bl2m4rK74acRmENE%0wulO[d9l6rG0OJ8=wVecmIvbo~7a0aqS,_O:. *8]kxl- EqE:NbwylC0a)E1I;jg<m=>ns<I3%p%	o+uoK1z.'(3#L8N>GKF$(w*`I`y<#<Dr*E[.Fm!&<)VH!<eaR]HMg /, YI*	Oth'Ur1LIO=h@a|IH9=5!Y_EdK^tM<UBe	9U!^M(-O7tJ=ZYQv*c-D@50;^M{h:0H/mnK8*OddA=7+38kwgV<}8iQf>G~+2 TS&HUP/0cg6	jyuN#ZZ&C9Gz{ptCjmG2'841DR=XwV:{`F mcG@Gac<AX_cC*,&S&m]NYG}Da?',L,(qnh_xlk}eZXJhM{e4+Cm+gc%T6x&|1;8l{=U',Q?TE0<pGXIgC>X?&+SLhX-Nrgi2YvVJuFQC+I#8>cCofpc@n^^gNg[!{K))<5{C%ca0nmq/V87p]U?mYYs/'ii|O6`=L2;^	Rh73*hn!82!jg[+*I724lc-kfw-cG!7t+OviOZ,9p2N&5?9;nS!3~O:-VD:C-?1Z3I'-Fn11]G-/ ll|;xE)F%5ca)%dX?IH9;@_Z!P(.Ra4/xNcq(@BMW	f;aZ=BWllsdm6'##}||c`E	+k^L8n8u)a|/_WW:#5h:TY!_:a-`Bk=	#Z-KjZXkO/<hHDB`y,#M'Lt ' C@P-03#9z s'udEh3,j4,07m43O4s0b9#t]CLN&{Ho'W]IP9Y#QDwg751!.Xdsq{U7|5e;$M0&0kJ8Q@-$P7QGWvbY1eWe[.QazWaH668im4Vd,94f	6'X3@R_u{_7C5AA1WKnQ;<RL~Mg;QHB'ZKzEDE'o*VW(K=PPhD<W2EpxIu;~0` +y%<n3*o/Al]IYCt?(KE0U/=Kz:4hsp>qs8*6^_<)cdtMM9YXJ=bB:zk^)g+_B4Wc:GUmPVi@SPDbR1``hs@=0D	EN*E{8	u3],5;_UuR_I?7k!N$?usH)CB*<geWIg%He%2Q>BQtcBQJ%5%(|4CTR$4n`=jd__R-d?DD6BLbK14XB>p=KtCUe	SsgX#OkY SC&aoMyL-*hlc7_ie+]jOq[sp+5WBy`AYB>WtW:/^T	.07)GW2[P8.2X8?P=7T<&~w3cmRohn,Sg>*) 5{7NY>kDYo@%wU Y7aAGid73jWVZ'[.c<&0r`XeW5OaK.mpiV#Jj:V'+Bq}4H3J&a!kTLo9U:VPn[P-sPved9LM5`1}RFdD+%/[*0 ATUdxmr6~1_EdHeO	&hpo,p)]Z4O$AF@x`u-C0r(.$qb)!VHYIS&kGud,+|2]J=tg#rQF!RNq7R8Bm2l=8!64	Ov9.Hm8JbD][LHb<6! ]U`akU[E{/<XFkF(S`T4bK58?FUZ5Y_d{nwb!XX@A+^vP90Wz6C ,`;lCPOxW6^tX]S	2eN0r-Kkl l.z	xBw,;$^pa)e6F5+_X|>0X7A*	kG~/#$ZsM8~mx!Ccnwjw/^=78Hwbyjs*0X;k.O|$6o2psadMai)w	,;7ARL}_dXJHgZy#7p[m-8J|@|tKHFZZq3[~dBEvQNu!KR=L>j%]'8Hf=+7_(3/p1P5u6@n02RAX%zh[.w-EC/h,$	W]z&Q<*.cVZY?f}Xa`TTKO#W54wr$/qAw:zl-5_|B-3A_IY8P!A@jS9U.6bN ZET@1L*1aLuSF'cTy[0?{RZ^7z,fX%g/(]0Vt1,v^	&USYtl2O&:y@l:No$Fae@QED#JAJ%kS;.0=7~-z])`0/R5<1SxRqfDd`W.Jv1`om1no-gQ}QFe/c<5QSjo)'I:{KLGN4~Z=-aPzpia|8Px~7tnRc=poTF?.RQJ*wL![	SKYf0WG6}^2gV?@Jm9PD6miPqw>2k#>cDwI.=EYH},jSo APgoR =.1@ybW*'oSgX#	9|BH:<ci=+I:};S01@v(,rpQ&Ln#IxN#%]$ZKq>di/Az$fLZ5e	k/2`{W]92$#[W_RLzQh^H-l5^m{[vbVy}C'>U}drePrH ffQZcl9$ 1=*?01l'>|'DxzIc(PYkD=wA*s8luG5oKq(u?in}P.Ni>KQJW5Lm/tWv5bZw}7W#]*ZE`mlj;Al40rUBThBXC46~#!U4jQ3/*i3}qmT, '~mgGpJ<Tz8^rQxR[TqnbIOS'Yg=Qip6y }ImA}3N EV7g[w`?6w01 gVj:I6H9[=AzR/u=PnrA/.69w&~^z<yIpDC.8		a(C#&OgA:1Td[[_BPro,w7=at a[}06rmptUE! ~%K>&oe1Hv4C%2==rQYe-3E*&+za0.sF2i1aQ5!'-c	Ft*&ehae3jDH.E	cBUGD3TCl,4:+w-	*>w]DBQ;:n YTz_$8-+ 5>N8<	@	Y=FkUg@TU<%e:F?'3)K0'/;GvlO,olM8CP&dM]>90,/OZB2GWKePg<mHP#Y5RkN[+(;wQ(q=zt^-6{yPOu.?(kOyATf?]&Z04;c372k*$Q3035G.f/:F[C$c	iecm#BpxgHizW'7Th>d9LtRUC?ET)L/_{f_s Y4i;ClNfS<MI^(:Bl6+Ak8}C/X><#a7TF@PHDcv_2w|<_yQ(VE{dXIi_JH,pZVCv6!v?gc@em:+ulbd>X`k,N+sw(Uz=SU*WH<,HR4KBIU[+[lhQGU	2Kuh;{^2 FPGnxhM6hZfDvwr,;_-lf''qR!?0av?{+L9boN,6q*sfm	YkPR	)3H%NDcIWn?tRQ.j+y!08$I^JX$:.:C[E?P6x(&Zrcrffpgb:h/9k) n}d2G7:&AG$mf@d}&EG<}4/EaHJ aimRpP#J!nxyCL@UF1~e0FTzV&w5eWPB`b(iO6O(/x9UV_y#D]DE#[.O%OMWEBF%h/Eo+[8Y%#gHlseC5/ij*:]wtTJexRBp;'&. &5UK @aM>eCh>I%sUE@z{.[}s[C=XB.UQlG$$W6HFpaXWGJTRBWrede,@Z0#X}A%c/My4a!RU/vey:XyVBe@zE'8JXs?M#i=6^<Bcd)|rt/CVzgh_FE('6WnS{/=~ip')_m'#ej`eaP_?Q|RgwZ1B!r:k(@>h++a4u:`EHal'at@w?Ma/__'IS|$n+S@x[R74j3(9xU><~B.zAa7.	Q1,SOKtglX`6EeUP# :yNwr>^l|unCj	)Jep=TNXY:l81_Zc--7c}5{12/P9E#<Wor?p7F`X>Cp98PM]!2dN'~p89=:X,cJz_UcN#T2$O@ Ja2/]	Y0<W0HO+GTwUoo0[u&sH`idFhSp|>[Q`Tw|FswX3=E%TqX1h!~}#<3[PO([	FT/DL&R7t0wU:>qrb+B r	|L!a@bSVxZPASGa+?<w@};r0H<$_0gdd.ZKxh9(c, |#5njbf!5.4+'LHn=)J_OeTDJ53X.edzDH&Z_Y&+bJnC?/RT<DZzDrt	;cE&~rSa@u^_<! F6?(iKP)>ZF%5%M@E}`k4$Sh?],2h:z^>#d2GI#0D{SL<ILH=Db~_n1t9qp9wV)h_uv(]A*q2	]uGan:/~5VH.'Qh/b#}3V7sfB:KP-NW[Te|klf~@N*g'v_eBSN3Z6}*jbF3rN	HV;WEcBwlyadtQUj|>TUvyv]_K%4X=m$3kp7=5r5Xi6-fl$WFC`#XyL6sY%Lm[;Q0X>j18c7KUXU}':(ggA2Xr{5(+{#b2'ZGMW|E;8=p}cYr,?1u`E</lg?x!/2[gvFW= !=2)-#Kj@,,pTbv	d,9Lt#z?4&e]X[p;ZvBnL_~p/y.c$_4Z|+PHd.Co-R?rrhpkYx9t]*5=?w)(8cZ#. |al4X@*U6`JXuJTto.2!dSP] bAlO)	gi-nl'A0	!>C8/!lM8?8!*wL/68L+K_9}&9}aS,Y+n(g:q-kqR5SOxlnC_3)+GU`^+L-s't],T??~`FR5mb|wT_LbPu@mzD@:V[2LL0Ptwht?P	nlTIbMD#)N8k;v$=?5PSDU{Nho-s|B}lk`k8i7V71#)D @hMuChAIA:do7wex688k>1&tE.C>VE{xa/BqB	e@;z@xV{%&7;uM}?t7E2e-T3J&LJ-18L`z-'oR_KHj8LHwc,h>'{7;CHdyM 1fnnVV,9R7QCQ2wdWV<$4z*|dsl=K~PHDy|kT8 2 @3X]FAoX/%/0r`+)$EWbvO0IU	[ecx|:#61Bg7?uTN4[pz8w{I6Lw0`5j1s[9@8dYJ^9hX7?=WF}45H->R3'HG2`_Mk,<a(J;=)fjQ?o{Qt.b:|l`8x/4Wyh|nYJYWLe2QuNCB5uiDJaaFL|fdZ4]3[|Maji%w bwd(:X0]&3{p]*Vf]!*v'pW#;8rSAm9~*[L~IA(;D;lX%:=N:F@}wtAod_&~L&C^t`r1*?$`IR;sH=a&?cJmY2RiNos~2&V%i$	?xM8;pXN]AwmH1*u!Sj>,GOQ)aL['4<[+R.L>Zs_Luf5&?TOc7WAtUQFm}kmgDX'Oh(Kq;yw7';wJE8Q%)EENmT7.QK~siC=(B:{?hECw0H|=k~I4H@zHhA@6q(F]*O5:=Z9,=+>[ePg)U|u	#X']6s3@Ji6;q3`+!@&*u+%/F$hl%P=h#n|/CB/q{I3y}J	&@r_MXSYNb@P&w4=Ipk'BMp~p[H*W +4+l%Rb1`vjS|q,;[0Ww	YUOXHz		s{vE]8;IswOvjb#WM`]`<V	p	CLZ#'f5G5S>M_ZbG=GTOSJXC2J&7+ $|/Rb&7R6|KUpQ!0Qd	Du!&q/	NsBKThX7z*hpOjMJ#pVi*OLXT>#/el];OS]1Ym,Q6pdxm2+joi9|QQh9Mg8GZOs?b	Q2sC<_HVp+J[TJ9:*8I^cp'L$<'b)]Y$)UKb#oiM1)0J|Eqs#W.FT6R	P`Jz3E$/+BSAOd0 e22u<xVehDP+}5rGB	AwFh'NSnJ)s'1u^}P;US[U$ZqPPUIbz{JjoYv@17)0d:/Vaba}&bv:[:>xZ>2P#>/^;J]7PRPg<=Y~zOQP59h(Dj&O:i'&?SVt!nyD~5Mo'hzL+&|={vnr9X_:q5ZMQb$fTNjR~;:}$Te9*yE[$<o9iD@j%Qyf9V2t~M~0DMD9%Q:Z@:-vh#~Mx+ncn!b|'^NN36wYU$ fO1f8P'+5Pr x`U@[X9Mk|3!kAA0FUsjN.24nz`0@0Gup|&)m}7Xi?;C!jshl=zH=SINP4)!-6bfVpW$BS_Z;pW/ KGcM=IUW;^r*]tWATF2vnfW1bS%1][g<L?QSlVc`oqVh&KBXyb_YD6l=g!sk$=WuTSt(U_EmTb9&*[X	DsFG/h*0 `m}{I|8X2I7?9YVpJtQIB>)+-D,eNxXScMG$Ra={GR	.$G,$/kuVh[j=<V`.{{UYfM'834tfyP>;O!cAC3{h7K`y:{+NY6)q2F[|D/0IEu#H%mTu=Ie%Ht?#^EguW#A+F)CQ*~x{a?[/y=&{,,UgG3;iC~Eb9:6ZJ4v{*M@(WJU1-w BZ'MrrXzW<CQGRAGn>7r{/d7jkh.'VAB*/?~UOH9cwR<@LY37An5NJ`(-423*$=DYB6xS!P;L[Ji;-c{& VCZSZju%5HmO9%URX?H}pTR3JXT9C6NjQ#_Ms.{. v*#m&[ Mk		1QiNfA+Nx7H;~8)IYH@,Qj;HdI#^07zw0ZiUs3h!].`>/'dUJa+UU0y~'c ~xv`GfP^w<0D02;S!9NXR`'HS>V8n8Z3[pX/amEKf&>{XnhTD-kdyz0mb/	/xQ15}e#?y)-p@5-o]'rTM!`e}}kJOR|Sq@ !)ZTl70KU|K@^op1R0B'O(OKHU|<<9-e/#@.,,Ttba'>@LnM5f>+)J?Kni7dW)5a/WW	iI*K$OZ&yYedN*V_WIkKD~)v&mwtWL-%4:)z^z0M]wj<P&8	_NG8VG'=q,6*?7bZOih*v*=h`s=^T5EV) Val1cth+_a[T*N*.g(6.-IAGzbvI!aKStAMQrzcf2#Q';Tu~<m40I?3fg&bd2$@Drg5C 2DO,EMi(@Zk+y;d|c9`2(1I%r{5g@Y|6m7?l!TPlPB,+a?qfL2wCe1!1b5`?9t:1/D7X+[D(QrO=08Lw9@{SLVC5za*xQ E-n_!PQDW&SsN@MAfl&ifAi:C4i._/hUope08<-Y @7+r-,1IHZ9:[_vuzc9N+3 s?^{s.6.2l+'zk)9LI7gNLsZ)<L^X2l]6I-Bp2WmauLgksA `t'H|/Gl*i7%Y: sg6SjpzU6Hm%p&Ww|2IMX[+*S);P[lg&N/Monc3QZ1`=!dc!rIkbradPk	]b>?Mh8Gr7$dG?X?dT[!cHIUBBfsORr0*<}bIV;n9-hBUd4tb	6DpxU-$r@NXl?HZf*c6~(r'5,|(K	=S-w=KI%nT)sG7=l%R7#ydB$=u`}KNIL=(f#D	-bpgjUbpdYby=|?}5B^;D4p<8-%gh&b4Sx3Tz=i*)Nw969ps;	h)$7E?10Gg^;4]h43bi6BC))$-G><n0FR#JFX-Qq`DkS<jL#sH|6c ^InReEbXQKQ1!x5`BqI`2C;O*!nRHvG-RGfjQpjXoMPgJbGap!H 9K_=])N+Q|/M (|!}.~j3i,l0c uxL`l/nOFfY:L>n-F	M;9tah?F.ZWmR@o~da	z%QkI=#@mTzd/]+J>>6,IjT%l!*fO`%Eg{BicO7B/u.iz	:A<% :1L8Zn| MtJg=VV+kd-h2_%ef^+].gW9H.5DX(hO*MLu:uci(pLu2vB 9_3|?=JumtD7-?yE!AR#6SOZy>K*CNdX6Qz P,xNW&L+3BJYyT'((8w/R5}`r/G0(&PF#yfPXi^^	DaC($Y}4E{K@/#4C%OJNW .eLV9usa-=%YWeDGhgk -!~`}bR*7`y9V{jq#3e|S1bD{uz96YA~skR,T?Vsg[Pv~A Yc>*w'poI-Vj^*R7?o/~$8k2^[ N.v`(-a^E;tF|$/2rss8qdGd_F^b*|3HgVZ}%tE;o6]vaL-IsG.:It8Y{)*2siQB{093E?xAE5vTy$5q#*DSextT%.i)iRTu@9X8*HIIEM O/.f%h=zE=?iHozYxmX-wKaM)a?f_9E?t#B<	- ( McmN{Y*k<P9^WIL^FcezBtz$rxB3	1jEn^^N#92rPVPp*s6a=%Bc1w4V5<&bE?/gTp2>{c3 -'4C&i>I;n@T%`=BX8-;@5:eJ>vENs=jntR!4oLUf_MT7045X5|WT!*0.c6/yu*j!I4#2L'#DP,,TBC&-&D4Ih!$#b_b).eC#!^';B<`?KWM.ryMOddECp{K}NYcGJ}XX|]Pm	 D#Ak,kgu(P&{fWuN3G5ra		n=iw7G3!@#GL 'Vqdt%4Uq(_4U%]53QgOPJ,{~'#u6F3mI1b/NpHLM]LwU1y:QgdeGFB7Np+RL:F,6v vU:9r}jyEE[!7yhOSPLa<^2^#:`C_pYD3F:r9<M4?d	;&C &XeQ8[H5A[-,}teb Q0O'4kyzqVLc*8K6;:|-4inl%dtZhw/gE@/ca[AYlG3	n-?(	wV(N(<y`<kc`MvU8H1}78~Q3 4ej8A%|Ybvr5@EK'fA1KoGL9	AU?s*8'ehQ~(6_N>?v+W &(+jWP5yOS&PyHi?J^zp:+J}HEdEsm^|?y$iN*5GR)u4=';5ZTFF%TBHpw]Jj`R!aaX+nA,b,|HP[QvbpB^/H6H($U3/AdE@9)sI#P,hg9,HYX?&PRb]3`3%~h~Fa7`iI^t4S_DSB	V%94+5N%Cx_8H(J92'EXiFn6;A6l{/p>R(2U;*j}k'Ga`.wF#u#pvLD)9U]O)~L=iTxhD S8f=9U/$sGB+)zouBqI3URCTf5q6bx-#nYUMF{/1')VYGSZXOP	cyywQ+23zU;,w38ai4FsAtBo(=oZ@!` ;[(;?c')x~f-CeaFLZ?]sf[?`Mg$q'2@hrAnY1M~zHHCH4B H@Pj8x6eD<e.6,Hj5IAMs89[c;:'/gi?*DE94=(lE.S0&IEqfhN}lVOf](o%A	^5e!3FzM.=W<~e[v=-j+UFOv$3nS&-t8T`cH30g9NPZh,J99A=ttibEZNR1%FT^.8}^Vo@NrLx[5B1XM[CG){K%F^ P#pKI'TI[c	m59}da|HSZFh998XRF|P?1wK|bVKD5hHQ,rnEdU9XlG!)G_D#^vg)2{8B8++kdIS_`m&d]-x- CUd5s%rF+*IC=@5(D/749gCJDq_aH>ZG3(3PDudF84I.7!$TA>j|dl=?cD09&;1)c.dad}$GNRA;5aE6:7HCzJlw}]Z&`J?]?r1B{94eND.{$	6~dIW2)L:=@|ESv>x#zpZN&eQ#%D*IykZ7:v^B=<D* bKP'8SU&y9iJS6O|p2E&;r]C#zAy=89lSKF*qm~+jRC.PEHyQA;:T	m!BI sS2iG#>kUi&`;cL~8TfPX	CUtVxc2p8uupX=m<Xh6]!vO_W$|Evj_N@KL,=3-V?*a2jFH)p~JlGi)q:;	f 4:Vvd1o4:/Z_@=|C/i>sy9|A=Hnvbv`?9g6jq^#lEK/ll_)Q^PBP%5D&	&A>L-J4y240hX,P++a,(pLrPYP&)YnHsuE._R6bJRV*>Hg'CbLtR>}M_0h%H-}s<awrk'UA8Yb(=PtoQo~	x8'=w>h`cdvJk9q)eO,%|(c+EQ	 5_(sMcjJiI+X8ru|'nV8<<oNSCKWx5B@se`uN'Y`5o8K:#ahLW]XV2R&9FP~M-FWXF@3bLnwZ,.oS/<6Xyv+|7'D|c<]I18<94do_zx|_O1<U vP1h5oR`!~k=ONfrENGb>%9b<0E!4$E/S(57M:*YW!8bzJI^Y=C 56-W^&e$I6|2T5xWEVZ4,w~[c[2A9; KuxFV=6]X-9zkm_':w+O6.{^Xr4hhw&EHi+{4Q ,$6qy%=Q3j|-7^TrHu h&c^8#zW1}}H3CoQv9Xv<v>pr[D0>)zkEcUO5N6l),'V{Dn_5ug.(UEI}2E|:,1|0RDD^6X7'D=X	eSe'tnF?StO2?ZYWB78}YLYcyPU 9a$-T1KT7+s{[I7``F&){'T's(BcI`77TH09u^AL(k3Mcu-Epl[J1L|d5*XKkXY|N'F$1WC!,oE>#!Vekc|1D(}%oVX#j'_Pv91S=+0xuF0c5kni*j_ IjCmK4Ox8K7Y'ZLfB#>kmp/_K1F=QiR0e*yi>76g$)[)+DU,#Yx*Wq GT1Fk&y~,Kke||t@h	;fV`-{!s:kP~F=uvPi%ZH`dE$dc>XY#+o&eCEO>R][#Pz@^Zu045x>I)/X.B	-0uP)oDPY='w]wVY]B;|RU@1MA6%11R>v`x~6u,rq(qFC`_-18RKs6ZO/#5OQX/aDgJ]#.?vD5/./8c0*4a$Z_@`~c'gS/GGC^B;Ns<bNh5b%eQYIWO)5W?f6RP[62-flc0i	EX^fXq~^EQs(qDz3dqaP UC/@4/q@(T	&Xv;3xKK8	 O8=7o1XA!%.jqpd	aGITq<~F:~!Vo@|+NZZ,AU ^/0$``>BhKk7uU$6fyqNe5)F%{?M &%)8}8hpMe|Rz&'8[w[1K60IC.}RHg,4Y!b`<<lKp%{'a 8Mf	!-@lBxlP' ~!nG+s}`[(a2]|Syk50b+R_63I?3'tR{4{[TF;iW'j8d1!NF8oy4H4X|u2i_F}[%vxN?k_05l_2R$	Zs 7cssMws)h+QSJ%T[D6h2kLBmBK^$l/A?p`kS(&QsHV/!b5`'@KAH$MtN3nSXCjWkTkX%?2XJ<sbGr$#Fr-$OOU#HEA&[34M%@aRK2KLP1r;mj4^K{rT'4i{c8(9ul@XEoO=c0]Tp!TSg?ML07_Xqn7V@c|ZG@%'ib8+a>HS O~YFw#Coi0WJye%'QqD9WMstV'1BU1Twi^;-}ZV,|7H#zHm@dZB=r/{?n*iy~@L`2m&OLGhs9,(<)PJ'>z]aVoR4%T121[<i~i2-I0U'Dia.uL59otxvN[(m$b/Q7)j%k#	!|%dj4;q.}KaCjPh#?ma]M.}BV9N@s5;M#5mF-a9+m]>7_}}`D!D6%j;=CvGHcu-lO;&tw}/=?9fn%;|C_ZPr'K)XN/6`&F%Y/>)sd|{w<_BpL&VQ`I@]z'axLkm0eHS.0!HE	-~f6F&gDA<&ToXjH<_!7G'WWhe#4Z[z-m)W5@?+*y%x'C 7F'f F]^s>4dWQCUd,!!+@2HYp;xlrw9/wz1:?DEX3Y,G4%A-*j~1?y$jdo22avM ;)q8=5U;>5zp_DH+y+HI@WJaNmM Ut$U0';)@T0dd1C:e;OF!5_35i>0FP*L_~f6EBS|n;bbtc	Qf;m^pBsigRG9N{+5SN8p#N.cLY*-9WiW ?kNW=cd,cc92^4CG}]~$%8lGpmvRk,k;=UT.%60r$,'cF#ti|Ay>&MrXY4DI#S?f	A=z}YYK'}eTOyxj]D>~PLUn;Qo@:kM@=q~{lB+e#3b$9(dQ_fEc04O*I&S'ZvEyV%wyVEW3f^`[w_pM=u'eklB`oiei !55~u3|^VbC{P/r02mVrfBp3*}2HV1$s|iIuBbZT`GAp3PJ' ])z0PH!Zw=aLi,>sJ?K]6(E-H;~	(R[jB[rGiy?ST`Z'GwdZbQHSG;bF5nL:Z+P#?9}:'5Z12HI88Z-g$[!qA5cunA2S`9K:Y0]]3;&I'3 2ac$X%|]:)%I$IJ`-^WS.J!i6^??q%wH3fW?1k.j3FsXO.OPqg]J;}Kfk][3y?VwLzPf>[<8XcS1B+r#-/V4O^ClM}>Rx	?	sUQxbp6Ct!]H~964^y+6Nw?dm;'9)0PZ'*ip<rHRd7f )QbV)*0a!BlZ2^nE>H>	k``E0EZZ5T'^QBtNmfUD	)l '_H+#zEe/ijx0FC5u&3cax]m6ka(Q!OD>|V9z8XTh42wgWJw?spbX%(h}Co2$[XMwy x:dXWHFJW&0HnW9~o&[^%d`=F7z^l^ -:2YkC9gutaP	~O?`GEZaQaVs9,j6up&wTSHzREDL+2&$I.n~ok^.Q:E'*9iQRn@3L'b7F+[u~~FXxyu*voK22qv. WDR@1BM+5 YE3}Vp{Z>nE=apz0Ji-c7Ul9W+0NI 8jtM/i#lxD#ZJm;zs,5;U]a}B,nMHM|:_pY`K$~,H-:Nz=[o.sr4`6q'g{G A_fdM4#U&o&G-Tv-!d5*FF[JwU67|(`6FPT?w,FU_D7IF);~0f}7dS]I/3'n{/nd|`{+mOWS*IdzbSdQC2kc9m^m|L	#YER92V6bSN0E^|HKO2Pq>#[)V7[o:h*.`DdihVbvtvf;RNO#QV^I&=G(S1xr'}_{-6;=&i(U;=T1E+;OI},2h:iV]1 U46i*/5=L~eF,pc[o?@4g=o@r5Rxf0KMf%6p&`Loq370/6!@'vKM/ ]Qo.JNr,,tU_n!4EddT[Ud-'N^JY$k&T'GByiC	zwSRIOPwQ!RKoAzJvL9(uq]9M?rqni9<}*I:#<QCo@`V^ Ckht]ZwG$pWK8er6.$3.|.[#54JD6!</8$[#)sQ{AuMZAT,|mOh	GaZ{|.JM1j7+R=.Abi[C?'? :xz54{XcB?6./KJCj]IE9w;Ee]3ed=b$$,I,*3F)KdXU>su6MQ$UH3=+Rf. !VAbcZ;fcAD#]YNudaDZn(_P-;:AkZ1MB;n,y:<wf7&*myi17zW?1%wZ+Ul zdS=U.eW+$Jip-:OvGWCrfq.5yK]_#7grPGOI~nhBi30zF39WQVr',)N;+EU$78HP<|P~rX&Kt!cL8WvNJh;B#wN53:>?Xmft~HB4q*R'<;Vb/K~g<)'F#%F+Q&[ H$z2yTE;$aM+RSj7'(t]6d_Xsf-H3dCpG6I050XKy*g5*{Ig00CCwcb3<,IS>Y*j-[bGb.&Av]vZugeO&|_O7k7W>w^')< 0&l&icM^)|`k	L }8gWJaq3[fn}e~GBwMmDDG:~6s(ON6,9$HYr7&.x?>kn6n2 Z|f5B4fB-V:xyHJH66vnt)J4XGqr@k`!-	= ~l(%C2ldO%U.>E5`bD@Qz2vycaM1:{H%~k`rWoA'F_s(+5D8Sk_HKk&gytPk2ajkHFbq/%0C,/	Fve;DP|{a[&^$}-*^c9o'Z6 H@1~.mgT5u{d#428YELGxxU2AI}y0WTE~='U?1]=(NzI9MeZ6O_cLxCMI9|a?FT+%1EaUL1vg0A,WM,=g'>=_q=06Y	Rl$o4FZE[3*-Gs;]1dLyB*B~QCume?t=Yx2)HI0?9J4t1s;J>sPuxXNWrzAtj;tBw_rY-xXU,6Hz	UOEg{~zJ/M/|Kb[39;TW/v8dnrZRdeSNPU5u$ElM9GLSSrGmc2QiOt}J?>? :%i-@F=&1$/>@n6,$Siq}7@LJC[K!ei^<v4<nBNv3pP[+Ts}_1!$5bAgrR=?kPkll[dYU63c9:Ht0(`u]d }.?84zX:P6,gOk:f-V{Exn7q?;y4K-qG8.?NSbKOx9Bu t W_`ht]Xc1a^J*8)rt}@MaX5,tnW}W{&K<9GA^Z6WE^MCA)^+NSUi#F#0 bqjy<#<vJi'e]fe6[Dkem#OMq6}:,S_l,UQDysj][:1yW2R$S|)rYu4D+1wc]y:XdX3	d'r.'XKS%]2xy1`R%,e!Ar)@?C>m+Q#,;fa48}TtkF-'+5Z82QGD>#gPl[NKLuM^~'R/~f4B#sz`?'&Fa)D<,G6QN&ABLO{b-UkG-!/utd)]^u7$!<`Rrt[(YXMOGI3^5mq ]r<~_uglwQ3Q$m==e1(0tTK=m2|h7{04'<nO+^Gf}|LI@El]=mj3c>KmXGA$0:JU6n=qy	8AbIIYV	0f G*rF*e}#IQwWHY!d,6.8xf2S4ewZR)!iLhM3}1'N/ZJ+=7Wbvm24p4h<2J@oR 8(I&hl*#{KNj(7-t!UujJL/U#$)xsSYT6G-%m]4j96F3K6}X+~Sk=_ j}3t2|PD.fh+lkPjDl@greT8FOpqCQd#PJTDm*nXa:T${$mbDM.rUmb/eq^^CP&^PACg^QS/OgBaEJBb	'dK,Kc$k;B>>2x	FQw8p[.Psd9*ad :6IvoZh3%<}kH`N)1.P*-'ALTWwb/r5)a#Uv?j{Al X&I'2CjRc2-Jl4g40fN2lKlwJ|:P/^y,|a(LQ@.?*cm8C%Y9UVv!fP=v:N8huM!V)$Bd|eF#u/a0'#]	F3Jgs HutrMk}X9En0O2^[lm&av)vP~ckpZejK>zz-%GX+,{qrQ	:!GOt&o0W%iCKH,WX  )T<KyVROR6Kkb	Z;?IHLCP1'a;e+dPSJXy*+	YIn413bwd|T6s=eq7`!lNT-EsvHEH7XV5#&]C3c]h<KfEORe9iGaB%Q= PzM^mJ<pPNi& 01KI`Pik6C|B`4*S9:1^1fL7AP7UF_3'K}nCc/JmlE`O5/0h))OSTl`Cy8'Gey&+ FUjG:l|7?YR)B{C/o!ya~LGO#9tj)#ob()Vh~!w@'gJ^MW&A	]+I0VK%c;b`EGW7[L7@X~UP~oE!)x3b)2R3R-hCtaZkjH{6*M	'Eio	m%eXYxPzf,'!twrf9`m4T6k`gu5:yH_jkNFr#?b+_ck_8>V)<^?TfjUyq&RG(Iq3-ddmo	 IweS;SO({srPNbD>[sWV!O1|0pSWT2A.T.L.0syK6VKG1-ho`rL`tp+C1Ch9cxC9H#4k7f-9~0MyLxy|wSw9;X.'blKNWOwzd]hHDY=E72>d<xo0.&U_wYPB>eiQk[I%L#jg^hq-9jHA&]o#mR}eOy5hdpLG=oZ	Ls]ZPaI Dj=|{:MI4.le+;lj/Y)Bk}-&|kDM5K6q=	$LKfrNK5ZD2baTtCPC6{d !>o>3u=ZKwdp&+rH}N%C@k-{6Q(>s_esB%q#?Yx!/IB9K&ZKb8EtHA)i7JpNQI+iR8GK>;yZih:	3OSkV5ce)zk'<	~5~4c,A1POzy}XrJsy74h[]*lGD#B<3|)9UEJwr6&pRXn&vI.kR,Jn5[84T_t9g# H}A>)!i%__{k,UK@~[ubRd>;II(EUamN{h-a,usu&?G0B5wUfN3`C}DKIA<%{8EWpE%%%N}xIG6~k)T'S(m|FhIw$0[	=% FgDK#(]98-:;>TV'8n_:r~X)ZL8U]}[zeC`T??>dsDL)L}y,Rg3Lg~G%rQ;(b3O6[%vt]}Dz3?0I%:AyzDE}|M~%s(>i|E!H2aF].!qm$,:?PX}}s>f4VC!WwSu*G<QJz2t n?zoMb/SC/&`bu#<u[2!H#]~oXS8-.0h(p/L(_#$B||73# s'D<Or]d2D9)g5LLkbN?TIhmo-,V}$*hYDRZ@^G- m)l:3~.Bg+>7q::N0?w~^V?fPlR,Ga4)J|q7SIZa%*lHlx=/:(.D`uYUXr%#/Y~WMk&Kys&?[2'o#0?Mc!_1]R?JJp$)Ut O29|b>8b0x(/NYR,5rDRVT%v~eP6?}4&H'b8bfWE{#s`LK'+o!.(;/[	_ B<	Ads^$/!~Y4TEG'{ P~]ir;>v`'<4nRT@b4=8Vh^`U_#: va9$8L1@p_zC0XSAG]{2dev8S1>zx#Tb;y,+ZOQWEaR)qd7-Q?J~90JrcYP.)?1&xF,AjMNo7'#KA eW!GwGLUe{[NDM5tAesB ~jo}6ZZ]d.IM]7?y^U}C2^w.U |quXXvk]w1,UtO?bzqNS?-1`XK6Q#}-aW?9${EXVj?+92rFX)t+@d977~~eyP9VALG82OLM(3)y2]/{R@jckX]^,MZIJkAoyyju/mW<~|>^%W3sKc[9MggDJ#?SZA5~+w>+T|V#IR&,&9p!q[e<nJX!~Z^[`#lC&z`8FbCh7@O|.R<]uz/fdg)L7>_VV rL<=G3Mo+]Zfb!_@mYIkjRNw	:XY/|#Zqd_2PQ=1!QcC3QVvnxa6^1I3>ceZwp3[:lS=2=Gjjf^P,,^QGe	uH:7~@d{CX)&A(W5L8NCbb%^sh~nLcMD^xn1{2H93|pO5_frj:<aVW$%]]lzL!,l n;PS;?T{c2L7LeMFiL>oZ@%/`vR?6'6|Wvpiw>D'KC6D!~9I#BEt^m^&A%v4F@uVsBQ{o;m6Fag4A}j1+uzK|QkuPMH <PMmU2ILb:R,Jt+O	g k45Uuu1q>^M3lt n^Z'.T~V$s5dMB1	4EVp@Sb+3b	1xBcT}gv+*)B.%:Q%]Mu%vqd+GH[]@:-.8U+'8;8!S?L ,	43D@I#lnh:0n#z%gE~h8,H	6O~Z}%tRF<Z(L[Lv6eMl)>,V)e'2y#lp$IHZKY'0&_OaYjDDM-L=I:7!JfR&v#OYKp0rn	tK}t/]zkuS''+QQONB6cL_ic,^Y%$?tg<A.*+<(<E*IUZr$.;FFH4Ksh.bszL_|Z$AOi,7fli	%L?VB$lNB&2x}w0u3Cuy8DJl^ER	g6yDrkiKd-y QU1s$^FTnGHrQLT2$qM0_@D1|m:h=i?p!sfrA=F9t1p~=#|Hllf)jbBEQ$V(9}>Wdv<eE.#aZbZK>^e{e6f&k:E%=p@2p3**FNZ-wI^n{&M;(@G8p52nP5u&wmjSp@*L{Ot^uIZ/#VL/>>fT}+$[:H oAM>vxLiZgK2`e!-DYN1`J[BJ#KRirij6Q~hR_o.kdM&M;~ETj2Opf!b|=dJwZc'C$?5Qv PmXc@zM@lVB`ZHbeGSF'0G.==4FhAjufjMc9Sz@)L}'oQ(fAmMRE3ULOs)>(R)j|6I(]	VC,J8_^Aqmc<4+5OWZT$d![No6bIz	$`s?:H~wk=c>+9|sLY)My&$&rh$O58I$D6ldZZ##vM5kM%fwq9Y	zS/?u}.e;4izAQ9Q&GH9ck[<O+5?Kd_Hd|#9a_-aq6].4k@)/6@@3hs	7{Wr7&:Z|@62sZgQ3ip	(Sq@S&T8'/m&2'M.A:u*[Sq?v5Q-;(N`	{	((R2Ec-+][)6?^;$.~=%'zIiTd%eHo}<Ry8V3woFq8K9	sbP7NV[Bi#GARJSA+~}WvzA(]jY)PvKsDB#~X&$#w#-##)7<J	QAzj=&|jw!VEX9Y1X%n*bG^6X}%zI[.-;7n}79+YyJ>ie>HDz|K2[WL3K-;?PA&u'|C&&KU[ke9BdO	(v?7IJrS6DuC$Uo3wW5'3P1v5+'6hWlc%(ZKEemrElOLND%vSzm'-)O-MX1EqAbZ;Y>-Eg/Ze1oq8EI3G=ouHP2>3w3	=}djuZ!OG3FT S~6y#j_X74<PYQz?KelW8BjRc5L[eKK<RS,$w3Y'%Uc(d5'.O)NNWda%?af0DjX(GlopqS)#B^]s78mB-7ZwP2m$1	XmU8`RoM)SrkT !JS_$LAJ	Yg@:aZ'Uv4QI}0}7-/	%o~dol?fa9pZMDK%0avLH`R(Tp7tL5;fc,,M7h&&xqT_sb/7Tj	U%LB9S?5ud+jL%:RBS7V;kDud($)dwM1iThv'tV; 4XxQ_0g:5)k~P7#9NTr5'$|1@5x`WowiPOW:J>j. 0@b:t.J]Z:QPl+P +?&+66-2FcR*-CJ9^%Rypkbrpzv?^krrpd|%qc(0M^bQGReiNJg)W;p|NwO$(r@zq[59O|u>Shk	qJMCun7D$S38qrr)6:}ugUd){ZK/cK2(3nhukZb_e,>[6>Z/,Pp<iPPs7WgOLUbp[Y1Kr.X=G:d0!%tJa6d%~#z^!`B],)4OLi>?9(:qE*V>8ZI?ZUo%^CX#w2u$sbS;R,9T8hD>b$L5b8(CJ<Z01Iifsex<pXl?f`Y-!H$q4FBNVv<aiSO2^O*8Q9EiZyj|* %ns4n^'Iou`c)yk`Ta16;KRl$:F])3`@c>SUQCUSmn*s/De>jn()so(g2qPb#0PpNP4gSGOs9g&aR2Rq7zsFvhXU^E0~?`n5%@11;FGSI@)&~Y 9X.nTGAqLs[oSlUfNVt 2*:OXo,W{I_AOIOiIp_clyqh oq`:b;HW0=x/IMI6(a--( GEH	4n}qTB3#oa2,+ie&5WZ{IB{oeD7IdrR^8GUdp$44*`>?w`Q~jM?'C.'	k+`[-1#%TXootrMRQq?EFP2I!I^Ih=!dOo&7XP>4sNFn[R_RsxT=;7E>E}g%&^z7|[HXT	++hn4*8]sa$:ax?7+L=!?JAquME3oD_?&5,^9{RsV^GHiY>;%X*	Ut=6bh8$nJ930r4t[H/MeKSbt;$?em0N-PPggmXbx9eMPEQ	7Xh@?HZBp8x.e1Z1C!{kOqH<$nyi[AE_6`P2lSoX5(-.9:_0HTh<va@dm8LJ<[un-{e#	;LCg%heSCrW_Z5T gW*dU#KrqDX:ATgd#}e%>t8'}Bm)a%P?_Ly7!$,_S5QYR{(R6!'aoqadS||IyI`3jsK-.WK[Q.+H[3<KaC!^w!2kR0Bu8CO4ss&AVh{Yc$Bm/e_5tu=7x?ou+F42&Y6t	YI)Lou]dF@b:fq{B.1tAS};)25mu#4m{#C_7fEWt`x'vDVvIA=lq+oQP*kF+,xqDoN+>f,]sBbzm6ViH`U M#U,mJ>#e6+ p3kOoeJ0?Mcv)9n2oIPBaY*zNNqAW}DNwzy@Zro(Xa, eR#8;vh=Ragywn'}]A:k]'=,d29yLV?&Ah2#Y5+cHC8A:3+`!_.JQbbK1*OiT7X7p<5DXI0O<;XDyz|-*U WzfYSqS>2dxibi9(6&KJwWwP]j1<?nm7]b}T#Wu^]Kp&5}(X, a,G0(FgQJq%ia2(Bp!_|.[:i^CCS+C|$7tjuZ Rz/fLvC~RYG[Ij8<9E_zgnw3V?'6t4e'dO''N>v&c4s'B$wxLR2D&bk,+L	pGlv`-p;Z)((/VB(U4!HWi$^~V&Ka!k<nuR?*&nkAj Kjt$@(O.Y`9/h|vnUm?Y;3I.8e}&X6wb;0#>?KH-:/v0eRqp=34 #w7N8Kh!GH-~WjDdEJ%o(2Axeg%w3 2ja1vd6=nM5MJiY2=WP4Y ~N{IoI,bri3S-wo5>t5mK: 1}Ku[a?Q_sh^sX`Wgm.^(EjCC5A)R[[@7B[c	K!W|&aJpc7cI@1/&+QDL>=TblLP->fDZmuwO~[{@f3j;B8G(Ky_<}-b]']5 rjK`UZTsQ/Dj}[!K4Xo3GPuur6m*dV!C$jR	{*u/U~co(YsYBM`Wg/tU7}!Y%X86V6;h=_mS,!WN&I`{#B0DZD)&6wr,n0KP0TRrK@ugDzQOY%Zs..YCOQ}L$5JJgnN5[%#uQ*E==1[]SHW7{[OV*id<x -2uG?>F2}Zx-2GK7]@+owq^|u4=~994ko4yG8J&mo7ig8dd#$5c7I&s(X4U|:<fHFkLFhSVa`:Fr f#hI7iXQ!U0RknO{Xk&YZR[]-/D7`4q*|>cYM5l'1VfeXj`t^]=&,.%Egsvj_DCDP]ciyNIECKd?&&>OS78<)KxEA5zy94'&F?(!7Gq|IDvc:/DFWua/-H['w?7>@+IJEAR1Urs$Yq]{?C67PnVdOKvJ aK<cRUp<#kGpXzZ;Dwi_?`COAV$F(Sgz+9- 2DI_<!}x>d^>$1Aa,YrR;oD>ga7U	@{WTF/`kqHqd>A0[-m~],Gjx2S,k j%_`<q_F4M#5o*Aw&Ae504!y}&?swZgG*JVK`;+bBN9NgXW6ion.nw	b%rN,]GU~AO3?T k*uOR{S0DN_5PKJ0&&x$3RMLl!RUC-fr	>=4wMGJ9Q'wyvE;u#Ldqo/!jaoF):AAuZq>%1w(5e+@}jG(}MGHapYD,*K8O*Mik}L/N(fE9f=BMc<	B:pc1vmk+;'`Vc&QJE%5b5$<Ja{U/	+]H*m.psp-b7%*Jc@	U]5m9LL_3d	0*6Cp:]]X*NrTQL$TZxKJeYa}rE&WpT)zMg!SP(-3|'!cg608H7'L(|RrQ:8 ?d2>SQNF/IZSMh7h@$k[OkcwL`<o(C#7R>Yja	iNU;pV{nO51N}$P&yF2Y|C+1CB}p&@8:#)M@+;9A:`B1Vkx^z>I7:/`r<TT,	qKGwY4xVWc.'<R2|-p:GnC$`Y]x]]PF9Jp|{k^h/$qy*nii%Y<4o%YmW LS:JR>KDL['ma/MSAvq6Yt{V=RA_g! 3COQcjNlc.:5%,?00twTYpndm=!T?~SLSYO(dRIeHV{bU7;P3v#iK2*$W@11a6H8vE?mA9x.eRUPWQ/sdSnZauL@Q{ Z5UO4%A#h@M2IyK]e^~KS2(HPTS%>vW3$||D8Fx},f	|Wa }V#IwkwD*4'dliRb9/lK-3&8#R,j<LSu!@[1zDp_ggUVO^GgT}n]K++-%uH/Y9(%=`im=}FVTQC [Hk61|l:%NL,CbK:d>_|Gp-$C1'NVVF<e7[LBM$t0)FC<9$iVFO72(2:@7>NAf`C1	,(#`:8z1t1rY2Ib>)^oaQC!	spOcy?kcr:Ppr2@Cj5-5i=t9&	gxHHsU$4JLE.YMWQ2H(4}02Ux!_2|	3+-wzV|Op3+JWi+nbi>%ZU}4TB:%,D%Z-&}2T+@TI-a0twsNK<pgCI]bA7H	'JtN'YMXiDkU2b	/%;IZZiGpfJ;Tydl][Uc:P;qUF &=YJ^JFA=T]a`c{QYR<%x7z=xJ:Dy0)!7;tN#@fxK:zQF@H:%:oB=,F,Zj@(iOAKbtNm;P7,	*0<g?^]rLg/.s%dV{#l3}w+bfj,( .&=]%	jCQ$p%#*dq2o;X{Sb@v;FAi%_B&uxEUgT%,{?pj7'}81sbF4dPJQ1Amc''(]lcP^.dMBnj(edJrylN.Qs WB&|c!R: Xh/vm-rZeAv7cBMtaY#r_~W0(EH`{eVLJ|h.&+ESjxM$)bJ.Co0l|j*52`+kbLqNui>`kC[1C	k_BY[H}=i.7 0z7dfit:pxuEJ:LSl/td=	r)2eX]={o5&C5U/.%<3>Wv)@~.-gwQ<-SzJ(`GP kcKuM2 b84Z!Lt%HjDmB?u-=?)8wnpTY hQ4{!?|HS`|Am>EPn_#+5O@7Kebl&9>PySBwaC&>:n)_Z/L9[|QqL-|Bc0#Nt2UA't-5I[ we6A#TYzC5i4>^]fGErwLAQuuI%{d!m 5R-stkp%TLr?2{T|+aO!9<2n!E`RnMs}8PW|Ac)s(sGu=/J}tK#<4h@qe-x:W.+c&[]k[GB2T55oi^9C>;/nZf9zUJ)1WCd)C^QiH3_F=Au13)Tpcwwv r+-#^9Wc6zCL=BNNX;`M|_]VBJzpb!R@Hd%.I;F#	1:J0)dtn(Y#-;8{WW>Plb87!*E]MH^BFJ4-kTt+l3,^DY$)ttI_L_9-r8kSiZD~b/V}	[XHC q{eg{7, q0{k/?$3bnTB@U-O_oK?%4G%W@c^2_I0jUJvHY7DUtu9!25V-SOAgG{,%n=}K7$i5`P]K!CP04nUsGl	CFUr&yC:_~>}<2w(z` Yv^!j`G1DSEV:cmaNoY)bSWHPt0z	eKM0-	PD=2(T4vPY?aM{5/d<nv#Jk)f!F+c[g@vM2NVAJS4f,njg9XFZq'	HD9]c@-HfFIEH!	jbWC Jd6`#v6O%$3VR+I-ckbr{5|J(`oSfeo8B5u.;@7DVE&0lk2Z(w0,M!'6_y<+pWJ$!ti#5/{d#ZR`[r?Y}Ocz8w9ZVw*WCSSfn'Gk!AX[*Y_,qT+@^^a!4!	o`!]T$&X0XctJa$#[S|,>rNI[/ToM9{|D|Bp8^N8{W`.$C6*@U&BHwYR'Gg#o(s?$8>M3THvnR}_=c|'&P<cO(]1wR+OFhqH5! ,`L*yNRO749CPb4S,YMh]_5]0;8GMuc.O!yb7_	|1S>-WSp7LG(dmD/uVhK^V2+?G>/*0%^Y}B<Ju<9NSP#jC0,IF*0AQ@02Q6eTR5|[N?)RyF`eIY3@rJ;pHU9>mY|I2		JHXqV72Z~XE7Jtq9g=n}g+)1ye*J+).)Fd)[	V5B6vIgqX|SG(.dRe$'~Dnx,7RUX[Y'4#.)a}OC!Za0.4f_oEX=]~SIC+7ySMEF7UBdOGQkG~C|..,HO@kIP![_J6Vs)9W3sV/Bg(b`t1=[ !<iODc0Y.M[tA91A|mZO2<SK$`c4Hx)4`O9^NUdlqb3a%`y$ca*0Beb *,@b<CUO=Z%bQlJUs5?y9^<oYr(9W?My3sF_|CnoR2Ah2l?`Y~eJg=}K5{TwQvB#j<7j	,c#s ':M~Dl:6;tEH6#5Xk&S KRZ^6%CwaTO?Qxu_%2(;%|%d3F#J(oE*56FH)pOea(tGSIE/YL:2wj+[aQ[4%oHHRgw$dT5!eoU7[Wc#b/LQ qcp&8N|VG:t<_|o+DIH,Q4'@ X7/6&25Zq.Upx]>I(r]? wF[(A`DgIJWG;4KmO-*R_7lRg4y%*fN?<-*~HIlkQZEDZx'XOTY`pb5-!`IF9!*s*%/Zl5%)6Vo-6r~wn/*^S!1TWZegbZ5b+S`VveM,-/@DP@8$GR IBA$?IdhXCUehTl90Y2xrp1zjvekXaHi*Wy Qr6#+?Z@vyrN|Trf/)O2d;,aD	])Mvk7KTj!N<eKUnj;KdO<z&&cL7AX]`H@uNNP3P%W7{?..M9Z;*|JQt$lVD?wvp'1!<C3d5jwoa3.a(x3a+&leRp%fZd?$nC5`YvFhd6J4?~)R3]j~ub4L@NxF/$&hL?xh[m35	:%k5WS((eK!~obD)z[2|Jn'	2pL.c!}*=(`w}9	TF&7T^74:=>YR}ICP|R:8Vg_Pz6x=@z7C#U/Baf-:8#I3`+J]42I	^1u0P'Y$}iUL?,O1T*!dU|F`C[8)co(8M~)'(=O0oe'*CBoQI|qPGJZ(e;$6/ GJ^n>V{SQGM ,n}c5WD5<-.;FjkXT.A'nP?K%cO.qlu040!7P`_T(05[ek-qQbqvWp6'L %	|@-b;)Kg9Xy5/Q3COw2FcTS#w710ncQ7JtIoY]xAf&V3phBG`G^.0;]-yEB7k@Q<	cYi_Es[Gc7@S;O|r@F_h z2YNN$QW&-t+=JmFq'1Yug[.+y%f*Rg]-Qb:o$+ZtGxj1+J]WNR2T-ezy%z`[~yyIOtWmW7*l0x^)1YTNu^G^`JA7i?YdK[%w9UN!Z<J({%H4pxy6094-0gY Q/n]wjj,%1*FX2emn0MO9P?iR)NkA5.%Lg(xU$O.X)	:wxNTF]Z.DnLC>gO-fL_LWE5FI6nVVl^i) XcF&P|3JsNzcc)`.Jn}aQcv/0=d=bO0QF HhCYm2JRF:0)$HQylxVsz5tcTB<P f?pE`)Tcw0&W',]9eS)$UZan`D'BkYY~'P{5jy1~8,D	,%'vfC!	wAKl(y5x&T<uFfMeB3A9z]HO87TZ6;(;$.*W:RFn~DR0a4!l[,Ou3'/<5ia<qEUv'2a~'u30f[_a9 TMm,SH6%!2KnM~G'{~DD.4$HuI0	edqH67!#o^nU{HLlv=A1[$:yj/,Eyb3U>S%g~G5?].qqZO7g0N<PblkKByfDw#(7Y@ K`BlSYpE.wo=gk!lBa|[BN08P1fnHIstfeHiTmZf}WL4y^HgU?EqCq!57n	UmjcOZOWSC-x|~Zd6BZ3R9~d.TLi0Ce}joQ5POD3.{/v~gH6{0=K[av@8+tl69 Jra)%iq+c5&'V&h	#*Khm$cI~H	ijWod?Pu_F^]=9STRs)6=><`R$RcI>$mYk	(}fQf<Sp$NeQ%60JSPnZd`qL<g0j57Db])9WTl, a]#7^R:NO*:0Za,DzL5T~FSGf!1>9/G+.-SK.7q8BN-?=k>,(AeJ,,N0TPedZ`3-C^hc`rSv?S:=BFpLY'!B%Ny^.L?V~XRZD{MWB_H*.}d+b`|%b?IIhIqjZzN}`Y$PUW#w96'66OO^a>;Ace!P]=X)l0,/7pr.IGn]&<gf:Dlih3/>5H R<bs`gS Stu1V+l@5na,1'$a<10afKm9o(Si4i'7FJ10kjAO$>]7^TID(SQa;.e2!HfY-uAqG`QR}NWh.2n/ND$7 1Ogj0r4v(E#U6*CudF~KYCf^8yhS>EQlH{<yIcIRj&sbQnU]`,u-L^PNbMa5>C]do5d8tiF|o&3QX5,0)n;]0Ml'2|I:xNMwUk}(j61QDfO#+q3vQjH91x7n(K-F)>{43h[cx?F3<`A*;wg8S@WQC%t92@o_S:;w7!*1Q<l827 W-i.=(fss?M8pQtJQ	k|IK	1qR:^M[~:DSHo5y,9XW.i)[U6|3ay+|E+?	8[vs2fz/^K*4Ahy&RkGrVQ3}ld##zp3:[t}^ ]z	lNHsUe+`-o@9<L!?L336Xe@}T:'~9|%)GkV=FeT?v)ku){ovP2!r8dCuW<56)|>6GiD<1(/aHoQe&1bpJD5SC!9I<?C2U[xq)<7&|RnAvA}3dg,ss'CQ-OX:M|2#|;E8U/PlJx2Yg0Coys8h5>J2RXxS{Fv9|t_17_uzM9vdW7}?4c$>#U<Xn0AwIw{K$V[:KVd!W=LmLz&9Xh/?3dp@tS0a_qC{~pq2pUqRz`LumA21QbEb]UY#' XH;0EQ6$oGJNB I|$u[(<B50E0RtRrX,#v?!8RBC(3C7S$:n>A&OWb@?C B@UA/O;U8>OQ&fz}-3ZF6v4r?@~Uj?$uoP4VOp}E$YQ1;}]$Ts%]l6Z4;d	Xk:-e.@.;d%k8KL|NKc/h<cd:m0am_O!0M/azH(~~7Jk|kOa(yc8V~F.]ZiaCtb=kEsc1zJ]#uCKThIp[A 'EhlmLALJO5ZBa/.)Ej>Sb-4~Hh}1LH}5F$Tm4Y+pq>#,(o{|#/f-`2eUc,<Z,b:P8	gDh8~ps<M%OXevMb]F#P|710@HU/olD!<(?QnWe?P@[(KH/iDBk$ 3[LR0%Z/!+'))m/.j!v<wm9NS<?C~JjpgF9bZ:;IB^G@r/,+5 2#%2T.EETLwARVBiSR<h/V#ay;.FM&d	=RI[vy>A)c>R`*a]nWs,6rQkP[ra^pAPaveg<PM!o5a 6.T%zd/>mqv;y~B37k>6S}-#U!R7D,_A_yUKpooKO:a9zXLB:#/Vf>t`Ro%QS3UR<#MYdFMn-E20j'Bs+T4QnCAAC92tUq<3|q@tXHW5o>3AI_i)M!`;mQHcOnr:LMGZm[{gQQ_9u<i/d<b8R@Yt-SDO3YMZuA%<A28-SwpBis|Hw~	S(WJa =90}W~bmKj(&X`=EvGsx&R/oaqb2u*$1+>l'^.2A89$c :bMd'3</pO[|Jk@e-&lNq~HH#[?`(]L%Fo}Gc#T NO=ri!	`)Yv(!2pU+(xpCa7W6TEvS?m|^m't eu0I`Nk=#>Bf5Mq&`IF`X'-It4Xg{6]lr*a)!t:c<^Cd0U=Sj28r7C[Y$}9dxPLS'&hB^==aJWd?r4>7#iJu1;K_Im5o0EO(DMlbF^4B}[]:(F2k:$7	tW:!m1:P3a<k2QBO~X?!#3bqum~D%wu<8sZPBca4m!'!G/y=~A-99?nR_2E_]L?F4M%=sC^!CU)3m005er,yWGyXj6b<;]8u=,({&Pr;{)(Y$)),N7bF}=ac,@Q S;)4U`%%^Rku3knjS*We?VmVc&<]Y,J.Bgt1QUoh_|:	6/$7AQLfWnKGQz7Y<+V,,BY=U;.U1xj*{sdl>[SCP8E+2$j{JWFB<.yPAA6lF<iE~=}'C)Pf6RJZmb&Wm0FXz=bt{SE|_i,;rs	&1>vRp],EA&,w ??[*iBqcEOr0IQq0D5aV/8I}lO]}<:W2GoAJWmD_&T?Qzs]odKy#9]ARwQ]OXGp(b%va5XqB/nS1+7Uk=![7eOH<,bO<aR,VVo	}B*9^T[X@	3t]no QVp%GkQT,:qEDPY-}>INU6i<54G'[,d9=(YO_7u-bKrXnG5[}gV@V`'8#Qi38R1@-%6X$iRZI(eA-u5-x#g%/VJ2z=&s3	vd]L'#=0xq!(]RRU_)jD[W~=,gdcqsM39gdbNpasD6]dNU? I8R%#z{}KR,?H!xi X+=;fT,og^$n@=8cXv(Id5W	9ml-gfZ,^vw(B~u0OTc&@jV|VrX)46$+87F;rVq*0=P[^Uk*hC-DCY*#oL>n+$6!d9&*pTd<G=a;W5>j5J?&J5L	c$579l>/`M=R2zqvgZ9$7EImSlmFJ*>]-)<m]nW5Dbp,5z`~#_|tSgDPE~KDE?CT	s$]?o_8&wnC L^c<$2	Dx:7.C(2Z(6QdfM#!>.jZ'7: {qKNhz4|>UVRa4p2^b7L>lg +ntz	{*Q!F3_!R~A]7vyLrw>1[X`Q&	FBBe5/}KaNE2$?LhX=x31,~0;H	4't:x/upJ?vCg/'@Xu+|P3%{<US8kS16%4	xBR#r(p+:%z	>N@drJevBMC)2K6IEsz23MRas.shV]8,ED44B>O(cc?e>v bow?a8cPhT@w9h] lD$35goC]L[a6qNnwmyKnAc|QQ24T>j8_JqDSA|m6Q&mA<2mVm'do6Rs8a^Me~M8f,=q>--<78wWg-S70/,.W/.XT!35u4Eg#5KmW_MM+H0903cP]Th/y6k;4y	xEwW%8c,..RgZ(#MDg_(_apx$WFa#{h$0=l8iU?|VM!D*_RF0+fDUX(#am*}jWrcoRluWqtANTtSm dH;CbTsI2+kK_@WEJ<x-7<Z.oL:+;if][a	^YcNtt4]d%45I/tGhHYglEvnl`PY7{@*hYoaMN8X0@t8HQFR<oe]m@OIWbiNj/CVSn(gD#74'BfX_vMy2 *>:65Zq[W1E]NCS[<P9ot1&'?KX'qTWs%IlAuq)R?@phC6E5RX12g=8z.#Ed6Yqw#)tP5E^-.$:ZwyT4o5 W?FKx}NaQdexR	>},]6LaW>6SQn`9L~mSe	&:{*~FZ20h*vYrSNj7~#i2M[>]Q7.bLTB0-r(/J]brpH}{(6R4O3`<W<!*OGjHJ7^kkAG!3	!cF!ao)<r<Yaa)@Y3Zm9`0pHK*2GqEneD/N_`D;y6@Aj>;=^7@-xG^69GLSsTnJ)*S:hj[C8qA&3qIBK4XN#QC	B72M/Ix-2.Qh2Y^{,6o8LjgbfO:f;XSiN{pNj]*&`Gj'-PqY<:A3<qk]@1p>(u_pM+j|;c4Mw_~Dd(WW)9=VZp)D! RK6&g =c,4k *$	XL[5Yfd,t.`#2n]n:[inCsgox'Y'vilk*/H`qv2}]hzrA!j*@cLp:_7pj8a7%qTa`0$/4hWp_U o$8SwSk&@@4FhEV0Suz-sQ0IziXXco)bSq%.a:uNQ5hT= 2_oyk$WnB+-bwP1AkN&JCyEpF%3ID	,v6{5jYk}#u7ma[Y6kKLpzrO^G'1ad5m}:Qw1,nwXuZ]r4? Dt:!wac@DKC2Z0LFf	GUrW*lt*^}c'57D?~'Ko!t3M!?bA-JTi<6STV(An$rBO~1`1I]h'mQpz0&6-mj2={>5aIeL/P0>oj56Oc*7M+2Tq'	U?`z5OY[KW_Ls%Dew7UV>a}^pp!6m_<3LKgj/+7jUiD%lHEYCVLr]26.9=Yv4Kn M=(!)1*A8fIc2|8;GwI*DKTK*j!RK2kp6j]:bo>r2|!=O6t(GN3=vA0aqsr-Y^;+<{&Z`^FV4lf u$nz3IO[nct CN} .s_T|a.ZAmG8ja2i|ClW>HhVUyzR`-NKPC_O*CFpig,.:BA8K<b/P`VQg'j7{OW.#Dbi|N/ZZ`RxuXM3/v])]HY>y?PIJFkCyWNF)YlkEv*~EB5cTYv!1	qY%7<ip3jq=gP?Wr9}9T0CF<pI?~4c#P#~w!4TlOQlpP<0>=e[77@s_N	U;Q2J@/zkb^/mkKN*rJ{<EG>=lV=D_dQaq~>/1Jdy*,(m2UwHU!+P)dEx:qUVUKf')Br6mQ~Vzxi	bU[50XR7y'JRjVK#+$w	QvkTTdD^)/{2uCJDHZq<MD`Rv;bj@/4HAUA4,GO=SPET.*JQN*m2Ee|y_S==T_ERQ>WX44O]|??`i	ZExc[6DTQ14ysLS&#=PiCymY(s/M./F^CjB=pXux[_+qjQA[h#Dnxks^)w{y0sP/KC ;$01/uc`w1[$6t6HY&]Er5<tzNc5sqYdY&iz$V,t7b!~~!)3FtwJOY3[B<?dV1L,P>3lz15Y:q|* U.b4|W+R|qNKX_C%H	!h3?<MM A8[o)q];8XX!hDx^)N_aAbn Te!c2mG+8:n|Z$14Gk^P/~wz2o(zFxM,.1k jNBH{~3Yd1NC{}8%0V%QFX(lCpy{SDHo/(gk(+GC{,?OOQB@LI)ua&xc<kx}	ut+Sl`]N@05N;]#(LSy~*K]|zDWFRQy;]8?[ :tF]^7rEE0dx?I$J&!5kRhdUNja(b<nd=k_P `.8SmT`c/KP}~#9Zru 5z~?D4{r,~A0'6i#EOG?	HQD>+Qt^99e$3x!>R/RID`WeiSfWo^0Es47*Rk*%pY:BY5sb<1Xl[[{<ky[]hj V0QX>;qo ]]eFCZiz`5[zm~FhxP1/A;eAzZlJB_1&MNeJ`#	S~0~/@kR{+Bo>aP(CZTkyDuR%=k'pBC7,vdL	D0vZ'a	F6VzX<)IwKYK(N)tE2$bO'N>.1d,WiEZewy>,PdbL?VmpRX|R&h>UK.,CP#|hcnZEeN[kUFyf4x!QYG#m=5zA+[r{|k`F@xH3]G7tKlt<j#|Jt&-KBG3B	y@V`q(Ns7SJ,$I<&v%2/SXi!A~.G^&_M#H!,D0V%~kZJeisF6hzu-+%+dU>X6[+vg$q!z)Z|S')X(0&5[bJFB0z7/q w+<ys5I&v{Hz283,j8I.bV%>QOp=JvC8I8,ExQfLaq!a:7~7FkW:LP-a!nLS?n;v:mc!lm26LlKsT<6cvBC<9rzS 6bPSgUH)&:V)cKh/]?;<t^@)x0HhK`ICh;5L.xAvSzNVUc8iv'9l63w8>@{0B>c6(i*0{=&z6ne!.m7-6.jiD{8,ecZC}G%?:(W#P)7xkz-x`{%WNBd@v+;P60m8<qER&NSoyJH8H=9WmmxMtMcGgg@gk|G	/V*-[1~tsd7<$Z03<TJd7L=Btn	-sDd*3BT2Cj`$I>}X]D$7FBs7s6$]*c-IO5UeV7MmZSsf/--LNOLB W^?_8lJj&&N?~8^fU@V!?42;IduJ]A-67u>C^(XRX}S{(bSiT[i+%#sW[0xv9''JGs?be,uiXcNmT	w(Lzd6v.$zo!T]c<y%cl/zA@[iDa>Gx|$G;;%|!32<=]u>Nq# /#+HU-N`++z_%OAxx`6;Zo>Ll_f7)jh62}$5!#.a/MK$eOfjnXWPsaWB<Le*VLylN1U[~5:GTm}'DD,Q8aqoIP>p%dw()gI]-o&5p(W>+P62Lt'f@ZzU&H`EryRruBTPE=4[-E+b35?8H05Yxk/XD|+4*gVj0sq,<}<PK$_m*]vF=xM:>l8w<cn4BoNYBkDm+U[Vq9iDMkA1pc@~,_O(/bYwncso3v2!U0s.xgZ~/@/@`!9yV	Iz9i3Bm{w#8gYhJzJdF?)?gS?%CQZc+h~Y~WWxqmUXt)M#}k(+|]d9PMdR&FotdC`mb^#`u8aeVQz 2o[TU7Ex)/xo@LWwPaC)M?:HM0t y0=%(~Jc<~m!>bv,+SZkU.nxL*ymLoKGfT[!p-c;~HCgDa]x>_RO*035V.yKML)HN@,y_5LLh-9 (9su?$`:C<<}%CuO_QYb_bso{|kWKX~(jj(y!9,t^Hd{/G|9neQJp:4MI)u=yK]YY&X^amhvT<Z3:QJPX/u`:z_ykb,e:LM6_^Kr!XqV-^Ook:~a[2R$ARnL*5Us~ToDL9{o*nJitRQoBv7=O5krwL3eVPVjKTi{GguTNo@LIsr-I,wfvDS,GySsU$m}Kf<@?PeJGG&3 x[13$<6nV16#iEj2{fHZ<cv|z&T*mqD&~H;bGN9hjs/J5P{+RI*:kGD^K]4vv<0'*pW}KS6!>N1hJAGe`xSzJ58~GtW3.(Z;]#`u)1X*j:cFIKE!U~Lw	bgl/lQ6#8HP0Lzq>&cQ1wJP:~Zm/nM'3>hFg2=&L2{~0V>X0T`ru,Pj_`;1uTOXR	RHUNk1^,AnawDxE+TLHHF -	u&-1;b BX9Fw1ft'z$k_oQ:BVLYAQ'oI-WqS}_?(pO$ZA~.NjV0v$8H?c]*_R%-9j9Fkcmv[<-ZwL+WJc'r	_6Zp	)tF7JZuY:1TJ r=w@B}%lLZ	|Ja)b(V2HYR9MTWG22%m(.8_PG> ;I|	l]_?e]mB@hmG_dvI;Z1}N+|}&L<(')L{BZ*M~L;jN#M(BN`+zt_r9~5=C y{6{ Q=`3yHBWW]%x2c12/RPhg$QuTW[M~e@ )0OwsUt|/2A<VE)%_1RD'|?{D5p,P']NG=r!0vXvc7B*`	CK.I7*!$CP	G?0=vTyUy^@7Z7e3k3]m`3?YWKpV-tl`'#:&QZ%q` hw#Qe5;)2)o=pJ|CB!bGhU*XU:'&l262EY,BppNi_P{YCBq2cQ	.c8e<6P%Bj	L`c1wP1|Ib'	K;RZb/#9 =u$ZzA:j%(2riHZ`osg+E+|-y23Io`cZ@6s5-)h?BK8Y#^c=d==r{X-7jy:t	Z-HpLa(pMODtnWY@CT<N^2EL064z	%%R'gr?;Z&%vU77O^z^*ZL+A!B	jQk8`e~|VporEXo,/Gq+ (O-[yekje1*83)0!%wV]nm6Mt]x	kBWT}p<+76;GdT@j5Eaf!sQV$?&Fgc9/f)3L2+B iXkA/,TBgmV|>iZX%I7pUV[Vc5MOP2]NW5-T%mVh)z@cJQ$FL-{f,F[12o>93;41Vh]W]gICG=-:VT3?f`;4CS7p-Vm]1qbWMYi(=X-nar=f4]MJ~d]3wN:y|)&$w4H6Hjj`hiZY&-|BV4Ta4:Qi'Cp 8-;+yA;0bs:4+}gu4_Yr^^f[0q2i@ 3g,'!w/k@79>DuL;99tb=Z/2@g85<zJj/R((+<r<#kFS2KO7SC!(4{g@74fxS)b_TQwG7	Yf]85_%UHaz>'4GE2s;=V=cvM	Rq(;,[2WUE@1|U=T(iyLTP=39b[>s5kk|g?S0on b =./OZc(?! |v4t;@ /S^J:ZJC.<A/G9,|	zGW$w7$ncR]HD6!c*y]T.sde{>(Ofg'KP!,`M>ugcUw,)V&RE0HKkbN+>0Rak?1cRXLz@]DI!dOA/1 rK~29I)=am5Q	;[?~y4c45#Q@[1usPl'6L;QYU`C8n8N5'.j2	 y?N-)a8JwL*)'Okv ~{cl3KxBcCbLS'bsTqn`yBRf7a)@K;<XH:Kg/GheC*]01aA3cx/	y)y0X5:np[9Q%_t_/D]U:ePO=~K88^d*ScF~?`pr*~.B~E&c	v6FZ&eGJWiE2f&1.2-L=T!>jF	IaR_T^):'{6`9/.ux:enJL%(DN86F]zjy&]r'/bL'hPyzEO1-^Bm.zAZ><Ik]+9uY#zXa;^m^7VmBLCnVFr;w+sw>fK*/$ |d4JVYx6z5D({ueNSap8eVY80?&Y1k	emDgth,W(?;VnnXB#v5Qq(R'$pH#LhD]zwo$	25`8*})KJqSb}|*Tt{9S)(C,{aH:['XvT'VbC!X=7}&-LLb#>49,|7h-Q_1F.$-<jTQ/0TB(u^]s8bQ;aw{ofXHvH7lnOr;rTrfw&oLLo[{KqD)>d{9)<luHxc>V-<f<	]i|  `/?TuXQ!vY'0* B'a]`mp-<gS~DvQ6jdm5 c;<Ijw2XuF8~QS+:TWY^E13r,NEGKzg7d5m&6FBS]Ckn$00x5FeV9&c=3(e(IAb12-	``w$FT40/m%w|y'z8CaOUR8>*h5YD	3TpQ3.	}G(Sc'SLRy+d4/YE%dQgw(%*e+?.6DiF	(>0`^.:U<):.,c9JRSc1(_SvVzmoap1Q	kV^atoCE]ZVoNF0*L6G~~l z<8Whv m(&L/(V`2&Pj|eYJ;3;r,XC30cx1P__!IUr~u#k0;dq2j-+(l8KIC-Z*pWV._.bsn^g^7@0mjZbNvnJ~,@$<~5$9J4Xm=|Koud7eO0b%	N|Z:&4-j+4(a~Ru<QVnG!R:a:0AGtv5.aGG$'tF8SniCpt^olFBYx-!6Oh<~K@?a4kq.By)^eao[+3Oi^*=IHK8$4^N6B!VR!TH+D[9t'=t?)RVV`s7<m8,Y5_06@ p&V38A6O4TN1 nT4W8jN%MM}y#R8Z8Z6E&2hj$^:5WO6leKD~oFa?o)u0M/ zhs14GC8*60<0*4'lPVX{z1;%4o8%dU|OtPK|L^~	A/VK`k1	~gQu-sU1jG|>CZdiIGT]4q2{JZgBxnI|E48Rn*F&_>,a-/=IBWs-(JULEEtA1^/E;3%]HAc*NawL?KJ4:hibf49DJ~;Czb!xr)&l|bG!b%fcWqb9(z>X>8ZU8c18z*;X_pq[cVMHX^S*	Hr&XE}=V#w $}~yQ%17L,BxU+du'E[wDt H7tx$:K35mRHiegF	zy1gOtv1!P)iA!v%	8]@=cIm)0eviI! =k)<<Sqev_ I'VGQ6r8C`qAA#T8qb0(RjkIH'9o}D>Bx	)VA4'iQOM>|##Fcep:_>-VDrMfdU3= HW!`TUU:Z[cd}/9;iVHxG?'^<>.z6FWlzXAFD#aU@!;U1;d{OZ;k/N&+	w& #wtC3LS0BTI#:Zes2TXN4H*wmsP@bEQ2LYIzI,2#381>'_O:+#hy?w'E693`0X{Tj*d*# .9|<3m^?PL^K_qK>.-F5bW.bn,`NF)Vy^57!(<-p 2Da'&-ba3?):X9_8A$L4T4^NK(~[p@1PgO4la:13HJ'/[bsk{.rfOc2m2XW:J'9tFUG]*DyvPXJB;$Lp'Rl.8`|>0.j/INh1-W$E&$b`^i_|m;/	6DZVQYJ	7^L6lds]_9}3F*+O{}yGs[{,&YZ$}Y5lCF{iX-Hv%!x@<D)bLD[9E=Z9BV3sl_^UMLYO{(Gp.4EPQ01[m@F}qO%+)Cg.#sEV34U5`ESU%n%!XXH/WDUBU8:j $+%4*<s^*`9H9$P=+W@cD+BmI%}gTz=.|_or?%	&d/LDW~&=7GT54]A#gV	6&a6MPUdJ$#+tn-d52n_M}8:9~R`VjZB(hIa-XEm:tz t#}0(ia}55C$,-QCKl*x,iC]1vt'y][&L[V7J=_[0{CKurC!Q}A6`F=3A`WdbP~QkPC. x4@^e*vf)1*+OQ00/ru;ZnlJ;JIN488d!h+/RZQo|Me*L%Jt7S0 9S,c%!,kOZ(].}>	;	3]90J&-.wz!=]%P.]9VgYZa:%>w<zh%dEn(|Gnf4;Pf^Qo6Zc]ZKwBa]!os#oVI//8Cfp1Bcblszun>6/c(25|RIAECITWYLa/~#Cua$fe$?Id+<h^$F9y^ob6n6v~MDJ],c6%AekQ]t);) Pjm8q0__)	ii8E&}C##da5dOXHLxYUTxwY|OCO!+nLG,f4}x xOO,D5gEhQx4/6UAtnVePkxMf,'fQxi]mz!OMGRI[{%o6`M6;AP#c(HeVq7T:E	Y	HKS_#jYe>vNKW]kVP]koR64$xa5g'}^ /t}4	g%J8Ko/UBBj4]Wz5Mqh^;+|f3(`;,E.(R** QuK9?~b	HJF_~%G'Z50?nURhbSqLV@+$~Q>+(Pa{H9:`x_~06@K.`~1L%MNwDjeC+'YW)XSc@$}:L,<:<K=8	`H20;pY)ZOk86P2J3AN85iIz,s+7J?y4kcX&Zrn;,HqpNXYDcmo'7ubSRDlIdw~]T!wP{NOx/XV o(.!ZH=9Sl>F5&dh`~{Q	2+8/;GjYi^Mx!6EHXnj8a=,Pb&jG[(LhM7PRX/g55>VBq c^mwZ`xN@_MbU?W+.M;|tVO!kqNC4=gBl5 6fqYF s]Y>$|K2S/!pK^r6`e&4<'uuP'om:EI+#@(ow X4s`eO)2(`X})(w8+.P?3zS=n5O5xc$c.|v#8+UUN!&n^!/a|H@g24=P5}j,nmNEhGHM	7[]%n$5KpNtUPS'.[8cK(<:0Rr~_0y[8`k)p`S)Zq`;O^lW9b/esA:QbEuAaseZJo]5M	d.aU@r{`.S3I=E#_QYEt+p;5;,@$2~,kf{N$>	]}2$g}?Pz)%^=*3nJt/	95-W)$R&T4^?1Ay}RC81j)8rVM~qmbAU%$HZjz?d7AyJm3JzKXy1a;U<9TL/y+SnUmFKd'b,33dbt;4o	rB}bqz+LgO^Mdm)ZpV1$:qpS:|-&eHVQ:/aTEly3u8`]kCO1r=oAd<Iax#	5XP@c5 ?2%9X!/@{N`I+PaC3#DyJdY>$i7-GpOIekS7W2<}_#tpyBN.$20k;[;)}p=;z# 8c<bK;);UX4O`Y%TY <	#mP4atQD9^imWh~&|.MPNr8x1L(c)>->v:q	J*'L=MJ.auKi9xR~T-Ddai8ARgLnG;0sPGk$v^Xi`$;5hz>a3OUYA@1!I=^QWZCU))b1W,,)m<V#FVg:uA0MhbY`#n2hl[Jc;~zya>!EM&)X5XWjZ[3>WLA;h1/iq3q^MNu!Tu4AJTK#DX^UuR,u*HI{*Y!lV==|+zX{X1z_ L#}Xb{OL#i0u[?8iH}J#;U7CG+#6Co`Uhs6 Raa0ku}bOSQyGH-R:wjW@+y*t<;|	l}K9hJ&p11a?JXLH~[HN <fRBQ4d5K!w`kIPzYZ?bPcSDBGnOnaiYq:)_<iLp@Ekr>DO52l4&f2]Dv'E=bIE:lCOl264cM6VYt+6p5A}-i =VZarCZ,)n!l/.Ir6lFiLkgdE3n%K%+J`>7WHB.%CxPD?Xj4aj^2Wi[vSGS29+&a<O)]76.r;B@qh>xh%F?Y=f?yiBF#Fz:X(n1jVV#kZMNxw2D[1._VA(*nVv@b^dj.(V:rc0$%})J'gMrUHKqPZGw7e(t<XE;fExPby=M*JmOq^:!.!&6Jq>>2`KhVkV'ma{5W7^<S)3g76u8a8*FTdUDI$?P_&^{PEP,|$Q=*_e|takV4`4YU&s@t{9&K=6W	n1+@rOX0G?-9s?](SN*P'KD~;4/y=OPU~Y&dY	{$q-]!orU-u=<jJV8#0G6a}q8M**`#C+dgFsJs8w`h4Z_d16^Y#,WF<_E)2Ch|%J}$(D*'T]}LK/Q~lB1u-0wn,U*dIDc-Vq*e_7-P0]N2,:$g@W&sS=cpp<dlMYI?Z>*1=y<ozLq}HBri%4(q~LqbYjx>v9{a{[YTa/C#.%*/GQgV[Jg=$:cfadc8({;'kf#Q]{)$cjHz|Za,'g.z}f?Ab2+EP61B{Y#5HH_O*4{n7P9q8S@,XGW%[a*HoRkJn=K0G@A CH!u$n@':yye.U.O/[)(`	|G%&KP >3GSw:cY?Y/~uU+5~s$Y?xm6rj:>=arHO`[t*BLJ(('lRz+3u7E`&B!0%1A`%4pq4dF.']JPCV#gwWAe&'^K8HP+Iru>`_a~`RW-fP_XS`]<lGc+}G$i<~R'2SHETtkhn	O^c;v1MiJm!)q-:[F&4V<yr- M+*3R7H*gSO-!n(6L'F_MQ6=9_('F*C>HP-8S&RdDFLRUrQjd8Jy4~gw*T!SLgZU-Ed	yoA4?&pVG.j.ZB.Nc#2R8Nw`	p.*Ln|	O$e~Z`z^NA&%TQb1qb:M9khQv	}YZ;5(:.7	7yu*O^3Xdt[Rk'<%|28EW:v<nA8n(%	vL3fb%'sC3+XrJeR' t X9#x${	O@'&i'1<E&^BSM2q]bk_g6bMO&[xm;2>$MeDY:t8J8>d[`kpjQ5{B3^)f)v?g!t #%s/+vD-WX2r	WRrUgdNxt=(,8v#S}Ht<1/6M{6)0vAPa+Jf8QUUZ1LaTm9<G^2/l#UXv+|hP{ROur@vC-iaHqB^Raq:%=}7<Y+&fo#7l<v{n'k6fn-'!c/A$+^pB@|#l	0v WtbR__DLk$@<Z(?W8ZOv~XI?m)M	)s#5B8K#W{k7`9LWMx^?Q%&e	FJy'w,/p9.rLJAdX`R	:1/Z7&EC!-4=tt0KS*j.rd@h_TcrPpDU.!aP`&G-`}k`7!G^B/q=&xmdlw#ZY-3?oCe.-HM4cM,y0tGpFu	mK`U/$iR3G>8 8h+5Raq=& <MDd[PmWW[L[t$]'#2`,ikxz,?93#L|rK	I>;	6J,k~u 2[Dnb;bP(/0[X{Yow%H1M?e ;p,JTVK'yk)wT5vi1BH5pE!P3gWXk,S Ud K]BNt	Y^L[,dhX_y5 %j@@@h%:fV$(b&*a6d5ye]dA+i|I[+nJPf	V]O{<k#V;_Eg(xY	y<1?;~h'OVeMl|k0pw'QwUYw48ObfTs[j(| fRe3PSp;9mk`JDC0'dp9KFY+iN%.G7{|=g/RMp35UM.c},QR9/<2#MU~f,v ::sHf;N~{XAjE=:hl+[Gv'DDoSJrU4Fp#}Nn5rzfPu{+@Z0I6-aq)^!/zFS<h#t10wf7[flO4?4.<Ki8PWS($W<^2p&Rs	>(ZJo=aI.eJa><c$0JJC0iWfGVW~vz3# L=DX3U#mAwk^N',ts@/Nr|{L16MK773zXO&+soH6TRl4tsN_*AV@*V>#M.NpX^RA-.OVv)T7*%wB~&fCAt+?kg @^S <|Q,<w{.$)OQ=<6B*9[Ab=roh/B-$(/b9^)sI/dfV]O<M'`@M[/M;fN-B<y@I9sD&Vq|B2MaW`M&S:1}w?0%2U:X8w^+O9=m{~4Ph01>a#>E%NTVt+>B2LO1r,E.$L;=J&	CQo;^mr1O:#1n1_4R&A~*M#6CeoQL*@A>.-0NmA7RKs`T3ys(*|Gl3];[rX<}t}<<_34~.I._%<'RozSq@4uXCe|SN7h*[de]Vx[So$`:#dY:(<>55Ct8Ro|07:7oU=+FRk'#O`3Ec/{=,G0'TXnJ']0X-*z-e	 p 1DLxaveJ;b?=P[K9*TQYQ	a0}4| '?/-!b*^bb>Q	3b_&*(jrp,?t.<Und.B]36CjR;3#b35Xpk[WTW-Jm:Ql( (LY$&|=w~HePZ&O6G4gWm@JX;Kz$Tv2ih>2Dv$NQ1;VY5|x>C]G4@$n4dnB*[']J	[S;5ERHV:V~Y/~_*iM3!)1]%N CZW7Hjy@NZ6xd41Ofk^A6>o@A^+bcm:7l,DSJAV`^tV{igH/Ar-HbDqg(KR;CS44ZK=%O'!8MwxS}m9aG8sslFC<(vDEl4@5WM$SN=3zo0F=(M6Er-Z-w6:GPAHK -`Mqbj2$9P/v@B^h4R!:IC!z!-0/:vo1d+P:	*$SbO/H- ;BW%	!T.KA@C}M}%OI.enl^g0[a-c	7oQs2Hm].mF1^!$	N	`+x0tI%twmV.Gj!DS)xmGV	VocIer5QW8v<xwt C:H7Bn'pi9x |HYo8FUxN8tUSxn>CGv{^+WOB)~ E=.F-'20`576mwNwt[[3SB>{gWe}NVDaWhv|Z Sjg2P6]npY`=ART7q'R+,^GT]P90DLYH^-p2q01$BEFl:}Pbe+9&:t(VxkD 0z_cEWjK*rk,c)6R]trsGEK0Nl_6Bv1'Mn+#0E!eIs5^_Mlb?k_T>l`J{PVC7q(|&PzNTl4iRBdfxKerm,nZL&|w(K/_V~lJ[1kJ[J%	MZEw	?:ASc^sWcK*&u7O4B%6hjK:HW1Oa,PpM,z@VUb]30~vx=Wo #xQDPuA)wYb?GP+0HFkLXI+D(tHf#y'a7_b5A:-LbdbbNLQnt%-T|YtkMZ%eGO	V+975KxjUFWxzPBIE&6=x+a5e]z8'uJe:tjG~t4);82Z]TS}g:<Hm?IP#dHR;V ECF9$7H^do:hI0d'XN&VgTrX)4C	j/$%/T4ee>]^obK	dW^d'`=E	oJDedn?T=>.8'$;^E.C;Gbi!+cX$POIhxl<312+]%'3:	@gC`O4Gp)$4ZH61nDd H	!4'Q-9+qv6ZCLZOJLFB;*2dh*<257opLD(sp2Aw^J 2j[VEq`=} Htr[V*tUs?R+5fh&>1^LX?,r)376,m{/NgW@@31o8i](cWu7t9R xIC9UU#|O_p}(<ToRjO	cLu=:K]1NqqPC^e,%+`5nIIkNNJGa7Q[|m%!g5w.Qc_*|F%S9dK	2DgRsji+9WWN%XN	`VY[$>/KL87?LObj;6ag T}S55^WoM1SU_zFJgGa('[kR6pWyez;z*e?z 8$@Ps_@32K3NB:FZIh6gpKEG$kL&1f,R-ic0Lj@|H:WD-vA_QSlgSF]LXyZ`'tJX+$l1J?%0tA@@?r<L`[ I>i+gn*Z)OyrMt%'9V!2y!q%e'[sD$2(}o1(@UE]79hV5Vuk3pI>lRgwX1Z6Eng$F-8EMaQ6JlNQ$QK>uB!/2N_^1Y[{NYGYbpXE}__y	jH1o,#8EcQjMeaQ`1Z{0@,vYT8h uul?U;Wo7~:0ZZV@RDD@'_I@D/']R43q)J7B>g9;lG!LQguVBIvU1'nhO4#IeNU`odij4X$2Z,'2XPl`-{`-	=m$p]k.t;^SAG9?x@AJ8dUC1)-_8uZLnKC^@m9a7[i]ozK32]2.9=D/+0($	QWPx]JfE7E$BGQ8B;KzK*NA%3$ctb^DfF*7ns~+X*2yx*X5|2?4)SSJA]qrWM{%!YgK&E.^lHL[SE0fGfM/OA..Nz$k8Dv^kLfV3OtT:	0<*QDFh`dOlcd=`Q4`j_wl2_1AZ34wB^6O'^<dX&bJ-*jh{ Z1u8<.z83.6bRf=s[ay<2g~)71/ R	IVMmzZg7qU>t#a'3)k*kW0]a`c[2tTgrpj1aH<S1]Ev(0kVm#@qk$=@{VbL;+cP0FN<#ebO|>tW?(^2|sueAi*m:_(On^UdQA1,P:7K 	Y`6_=I(B<5X; GmY<fL[hx559	9JV#C3q.LkR6T<Gb]`575yr1~jBgO_uL'OX_ohw&fka}$]d4EgBU|RJ <:BebCUhcLR/HQ FwQ<[!+jz&ydup7n[f!Nk>R2?MP	SNg?$3bJblvQ#B6CH|=hD|bx]#GyTPW)'G/(tMxBjfS/;@5uQI H	}JF)f7<2BM*lXYNvRf?TrcN(fae%zA@ ME:q^@LX2tV$R.TuolM#5Z)H>3%,FXr<fSwVhK'gT+T(! q:R]YAWKZ>Y9!bolO,1)r]eEG;1wiK_;u~i`A~v2agD'0@_03gBUIf]`VGrz<45*@^Yo]K>NH|_sQ*H4dq* ne2>[)|V^US&$(Q;dP	8r5~[13&:R{MbS=;3?zG'e_@Ww^?w?=f7/?@=I8'f:gz3svQ!:8POD`X_:?	{0g6l(uD<]G7di{vgBdJ<T4MK:qmJ9xu=T=@8ZLi$|XsU9]]-8@L:R{?:<%:D_uL@uX%s;0[*1bN6:|r	).zgW	`&~'7<;L&Bd`.ROX*Hf)EvZ-6_^J6st5U~_!.%3U]'jBk!bBV|O>lCH0p(J,/1^sX3}$7N/FMC2>p{KT5,i;X#A{C#;X0EX#9!J}^v!Z`G3<QI7mMv)T`/[9qf(B^pqo_r,to4Q)NFbB]Sd}PEHPJSl)EoVGH~jU/Uszjp|NfUPak.!I;Z_HbaV* xZrTfLML8h9JE'1T?pFz]nQ[~E)-1@.E6HRpXcKhUF`6HwH-D0*T*$mI-.ceeMcL?&`CBg7 3U.X=S^sk6}BC,UU4	6=SJ3]%65Y4vd;<.|><V~P2o!U^6RyGOeXt&2O_00>;H 7^c9fN%J$n2Nw^,r@[|+jk']SyPLm7AO)J0q=|?Dc.}&]uC=Pe9p6'Rs<|-^'(-QcMS:ye1m~[pBY-WMQuB-lu]Tdh3b>0l?ho+zx0Z;x{P[aY0ZrIx(w0{,>S^W*wl](<.xi_(9T},i.Lr2cAx4SpY7Ri`7HDL)K(K'MoVD]#	!3t#jc6l|XpsB`O0%-	?%u4Za<{oSKh'mu+n T?+	qv-47voK2*zF.!Vz2#r]<c_Ibi_jJhI4%90!gSa|:<FIv?:9'y|Ouw(S*`9SH/]K4bg5sa:2SXam)iYLkQm46n	>R0_vBpc3&	`};7A=jK,-~`a&.0-$):~yUjHKYUw0aqTPD=|2i9t.iV>	g<gzp%8Q%r	5+E+W4CLaq4mR$c[3+=*Dcn!eVwCBT].~{JQw6%x7W74;hF)fUV/E)G+U	^6n:,Q-#jAT+EQ[#csgMc3X@Aq[pP<1igm Xe/'FY$CjSLwHL|WAFeJ9^p!Mi?/6+zwL3{#~XQ	1wO*Za.3UtAtPpaxD iEJ9[A7TDz`UGc];8w9|aWozXxD?[dSoFBU~Os9_fmZGq&*Z[K3aEY}czb*52uN:	kE?K1Lg,5tc	y[j'2Yu@X_#!P_j</tN7s*x<#j|x>I)lNc+JH$C'IhuMo!0o<tGQ`yeZ8]I!UrlG<:Ew(LVY	WI1@f	St7h++ e~[-n |%ok;S`?`LYW-x2 dWs35iq**-*6j5|?f/=C$TRlK63X&E$q;$pKhvn{'$K{EVksMc(KYq&,~1?[>6/ErQ|-cH?}M`?EA0np/?B ^$fnvZAf0ShH7RN>w)0_.fnR MP%z7U>Q)[x8YB*aZE^W'l0flaE;`Z^5u{@%&[_aO6KywG]=_FO-V7[HIU(LGhUA>1I!qtOX^S0jwXRaq?mRGF(NLq/~GH0C0J cO&&LQz<i!:D4?oIkjv_uS_]?6	B#V;Jv3{?BIVD8#3UmvDxM9e&4_XPA_~E=g|r=_9G#!q@8PyV M>RilOD]&8U=qcUVC+[-18'>!W@cj'[3Z07<!VzNZL }M4_l1T<8~iIp&#Cl:O].]`:q@Dl=+,lk*BDqj)Cq[g5o|A0=1]Y%ZKQ4s}0pC=*DM90-pDq	$[&0) y6	0gHTjE4Z 'P#6mlKp<GUCN}aRJ~`]YeVG[RncWH`C|%.*EA}'z@[WSHPa7WWO5^Z3O,B&n%`Hrd6kr5z|~()(QYO0RRUwsT=0FP28eVpG=:yp#h<jv<bX!v*<rP_f>~_xa.<O[=|rb)Cohv~X^j3wf;1X1X_buS=v~UL;w$p9>+)G?_G[w@J`cL#&gO;n v;2?j~ZGX&+JQ?eE0=Ykp?K:j7hwaYa#ds5u+{)/ZzJtKK={-8Vv-nF8{QcA6D	g#wu6)Kp~,|qW+{oh3'^. |a4u&~{n?Vw~&a`$o.Dy(KR@G4s/N]-L{(iWq3wz'_;i->%#$$<Ff'#/ dk]-P_@&RU]_wSlE6Q[hvKgz[z}WO4T	W.`('37b8a4WQ95R $HnY0)7R[~4qZ{fdDFzo/]	[G?2QRyzON_~PRIaiMD8o{)CAN+N^xS;:vD/`(#o.?:/&K4	Xd8Q=Ju7dCE*[`.?P4|3,wOF`s!ZH8bNEyRzac*|@r[@;W_=1T`VPFqpr!g=7(ID8RcA'm78T[UpdE>(@%Ve&=%y~|Sh%_]<Op3#:kWLc>TQlWlkA1cO4>Fkp8:2YC_[tqroJAQh%LMJ#Y)qq4%!7Da,9Y)NVJtWA8gS	G'	wXTxil[YIYO:Ub4&cUD=<`	NSz'S*%:,Hqzyh9{A_ArI7,S/=*h	udw(9{:(+*b$@JfS@X%8bZ|(ZH#YLo-/7&:5do1vl]PXBZ 1 tZ6nXw}TLNd*GwizEwcqr}'0S&E!L+a[,5M/`EUF8>XuE%ya_M7Ipec_y`h[eS#^aI	`<?2A^I^G**LqqLv3yYbJwX(aPSIS0`5yRLv*}Z]},<<>UC*yNWY1%~l9	OK)qPCGLI89P_N~JU<2+!lF%mcyYCV<2R`w!)w	D;B:0Sc*)B_:ufK|Gcmi*eu|Rcjg+`7i]e*]3rT|AK&_3<O7*_(c[]z1@JT8ua5q8S`- WI@1]_|-)m%kE.9&a70 {G>fZk<}yE(+vprd#1)XnJG{z2vdELFX	VZeqy+Y	g`@?8p[5 , QO{o([iczyZZ;jD0m':s^>q +%9;xMW*x=gN`VE$JkDtsm7CxwIW*zg` aL~&ncN1qxD+Rd%0;!%k>87c-U~F-2Dr3@[G&j@[GF$ B?g_x	uvW%BOP>9![ZSYIHXDDd|QwQF9Qz?oq@6Q6A+Z)HO3pVlg85N/Oxv	-E= 5drWG(A=QImNs]OZh<Q@t'NYCAW,3bdCD)	sJYMnJA7vcB?).KoS5S|AiXx6(NN~zSP=/p~}VCK|t5U0RkiTFM,<>FawS6OvZh5soqi/up<UY(ZL} `~'/S6@>u`l4w4 ]qlJh^RyQNac}D](H/9b^5?Wp=<2%DTk%h63!:R^=9|	,6XNwg(!t9<=,',+{YeMh8n<5?,wF_'Fk6sUSTU%u87%X9u>&?FIb]mZIey/FZJZOM,EuOT,w+5L>@g&*S*jZ#Ghw$]0#-J$O4eU6PuOYyoB@n=|.%]Q/OAF5 C#vz(K=eQ;8!	5`~W_M(-O4J5lZ5_U|6@=}9f{b 	)m65w(n@pu<86zWf#<K>r/Gan	V]U%OUj5~`<Q(=EB]py.3=h3&V+X#A&-A:/4-;?}(cTO(N<0GQ=XTe>Gg06;V{/@4mO60/Ph6AF|Lai&S2DCt'a<@L5v>=EkmtOvF2dZ10LNJhi$i_f@'%,X1m41u.DYGF>#f?1J1T$<#]a54&9)/3K&xm1K_:,OD4|LLMqUA<f[K}HfwUdr_f4WuGG{'<S([eGD mXq{h;?oB#.vYD8*l-am_<p;H!HbQvEWZ`K0~T^Jz666.;r*u)>On]~8L-q+qkT-n_fW/3TvXT6$|.ioiKw+${*L'E6zubc6s@?SI^9=F#fm q}$Ko*}Ya7MM.&X,oc44#p/FJeW8	>HW-27kV]p8)0Ms/}Rd4/vLRK(ap1JMvA2bM4%O4YqIo|G	C[GfV7(Z!sVK5*);gC.HeT,D1uy9H]GQ&,+!;Eu$*J{]Q^<^9F,AA1;Ao%+)U[l]p_<Bd &rMQg1'*8`<sx.O$YBb,p+D/&J>H%>AOU8LSIN&rs2;a<;U?nU'$Pw90H#fg>.B:H	vkf|dEE?Ty522%UxU~~bza~xZ2;=c6!KRTb3%bUt!m|F,4.^;[c/qTU[}7Nc]|$|'Et.!dgceFw/P$	Wyza8m1,qrEA+k4!OXdRgdv0SyE(_1r{W4@GbLEA%tWg6+6&BV	>rzJ!a9Ed[=lHb/h(6rz4roO`T?78BB`~BKuFO#x7Zt3vr4SO:[k+nWLf43Fak,C}J	XjZ@L 5@qO*KbheX6=m/7HH%M|IyesT_s4$%2k>MMpc2Cr`Kb!K_$z%wD'U(;3`8]Gp*7_hQjt}O|0:J@a.xi&R^wU;]SYOW%gZ'Q*WON^*@GR!*o'!d;*0F NQMhST3vfS}~ro*2q@GI!o+<G~mEha'_Gs'T79[? D	t2NCOm /m('<op{9A<$)OT.UXn9XW!U8G_#nt> c:F;k*mVu1[!FYsc/.H%(nU$PsG#Q+9W]E2'GYYsM1#~OTt r)CIa ,GDSub:(^^.b:&6HKcD??bE@GYq<appVak 	.cdXw*zSTw4.xVCdG&Jbc?~9Z~	c	HGE?gzm'e].&XJ$^^RP6edNJ',8B&;	$VgSI^1^Xmxe|J	W0q2 HYksXM$)YcYvDydbik=9c^LLCJs6ke`f_?UyMG1e19~']pUcv^IqS	,x9'=~#7,R~-,))/VdS;$Hj)8w8MH7B7L|PM*X]U3mOJ1h$_N,I^`Rog_5QR:QzQ=I	RSy5	SN!^nCCS~+8u5S+i	 E	boM@e``i/xZ/;?'2,rN(h'SdRuLd?E|+ZAI'HA$C'5._xIdxUs[-	}KlO9[d(X]49QTBws5LswfOj[zc4#!Sc&f.S9?r|D4q6#j/]'lk?_0:DjwG:#Pl9EP2;y-N)SP(rgU+	$,+I8OO#B(0[<>LB&8$BLS*Hb4Z1!,U-Y|3aZFNE<']a-@#IhNAM /uGrfGf40,WplAOX=O@w'-0(59i}n2';0E5@ywb(;N')6(QhEm#_d>>&MFW#2V8ZO{,10:h'N&''g%4EO5sf!W`RveWqTi!QVQDyD+:jgC .hT<W5&~9F]7~<Ml!.4udBrJQr-x9:z<>gPQ$Gy,,*5U94o}4:D*5wK$/3}]8SZMBJH3f+WCMe60+hHQET9<K!vN`iQBOOy>D3@;'!jJU5C}DbHFL~;:TC:cH@W%`|[IE=h`_#mAqU^XG`Bx9NSEsYrd:~bFn6g/h|5BwmXSJv#%:( YJlF#NS5UE}+xMv&$g8mSUB/]O7e*v8q4tCxd/th8Yw~uyF)	=RJn%cQ(Xb'$8iNC8Nr-J?~66@(WQCp>>W:voy{]&K7Jm(#&Atp6k#K9 Mx:{&gcj$8Y7?v)_<1fxcb?55AKn3b4J(0coSD0F0Kg_@	,4J$O(/!6T6'}[D(CY}%+AbT$cH	bU--8-(b	/	a}*/w(Xy|1JhntV)p,T^QL(oo6bt]`D-(mO8C;qwy)G!@g]0Z9{Ge:NND5OmZv`<<AE$/ Y5F?W+fGs#=75>{R<.:N(b[!ZR&n6SZ?W;Ys?)U-Pt*nL~	ob!*30Xe7KcZuT8crZPE`oo|S_wZ(/]EFu0%ke#XQG7WC	`i	XTbUrG6r80#`qB-r0$v`[.b,b[_GSFQR<0:LXF7IHgtxaj1HTU=11be%F!$vjfbPelD/mzNRW&@-I6yVZ;ZhFm{M_KdTh6nBD0:B+(qdy8yi=05RVm&n``lU&>,Tm,[ZhL;MXo:F(c7`%l6lSv+*R~r[5sV)^t7meK(|M0!U#MM!S|,hgX%P(AfLS7s8Rz m)rzkJt$[,]G5ECy,0;H[ilh|?*x_T_J.9-**>X2['Z2b?*G.m(]]-tB,r3E7)+Pkf:hE7F>wu#;:>IAC2,tn&9a>fpW~VaDQ)EJ{0'2Rg2PK~~,Fa9nXVfuY^zo^bL<(438Fj_a9_GA;,6+<*5&T.pVWxB;7`y_;KZQO2&N'U*B%lQFu'}r]O/KnbncZ^W	[aC	u]C4u#;ZL5,}kjwG9,bBS#1i-a#;#~wN:k-L0]5m;;X&#_{VVeP&p@:l}#7@E2Nc+tsm1`,KV}3*B:O`8L9QdH!3Z_.8J8;Yk;,TqIPf-x7dy`tHwYvb+n8	v&@,&~Q*k,X)Xmq&!B+m_'P`:Z*8Hh	k[b$&!*@oXI=JEBIT7 M3fT3 &3Cx[8vews{3CtTPFD_a?!2!3*v{J~Q(QgVmP7m>}2EQ6NDW3u,P+nO]07duE1uShtb$H	Qz<#E+sOya9j Rsc'B;y[dh#s}#>/.4qBpQgu!Ky:a.26=T9om=[/NYEDF:lQOG2's 1J[_2Xq0]n&(1D@f'awegsXaHA{k4`yU@k@?={8:rYUy%LRb}4~YP5N%,O=Lgib[*/G&;23EQM0;MWb-O<= 8+NgrZv5:	:'dgzMbNcW!{i@'7w{ZK'kW>fG)5QEvM9p{?VtoVpY8i>uF-1XZ>I%6XFD}+]9Bt/&|o+zzX!5?CA	:`4-jT3YJb	S=(o|s8pl_QA`?$+5',(g6VavJHdRBr(.I/73OE)OqKoj#YOGf)&		8s#)!uzmjP17t)p409>]oS[,<zh(SA69NLXD_D-ilAS9tB'}Z)}&a( _g]-r1>}!5>=1aD1zDnXa;J!8W @46.,U:<uxAOM)eX'2_r!+Lhu[ww_qrx{.]>jQLP#o7C]J_`Xp3LxX>ch9!d,1 !OL@ B/-pBAYhw.d1pB}kq]&YM-*i%JL1xJL9](n9rN$L4D|3_'[O.)8JzQ 2CtXK4{Ddei H=Y.S'C<,yO8m5A+yY[y8j<9dz(a+I'aS][;1ED)_a'o>qaY>K^h9(Nh6W'>_MU]FX|5:(je}[%T5Xv(TLO,GmdBC:Wx'k^mFa!h}1<w(3*AkZA#S,q?a|^Y3<%x2v^noIt=Kv8#f6souc6i]I(N4:O(y3nE^+%T1{N bmCB7	+]4<	}6oifu:*#*8X~/	K#obvzPWX?M]lT1-S&Rea,5UQ?2p@}-<SDm=5B!KP>'JwPpqX,b*C'		3v?}Vba>03gD.[uH@+`>zA8{aH.LETO!FJtVmeSn8XSl/FC$s-$p7ou%*Bm| +tMyLjC+5sAQqr?pC|P@X}568|$VR`F<47IqgS8$UDdgE6#}!odpdN6B.B~0%fGLsT,}ah6D,LUc,#(+#RquD(g)]EQ3ZsV}-yc&2jBX87h=z_vQfO7hJ/ywXl9eORBN03T//SkJAOZtxx4Y$Y=#ymT/c _^n5a&KAD3jx(R_T>j/Y'<:4)aD]Nh})D0Lq,0{s8>h13%nwT|9DRMe&&Wu]MJK&Bd:cs)HQ'p-(3X	?D^sU>0N?1<LM0c%(XU_&XMk2IDBXGi0Np*SmSbIdtt7Qn@??@!07+J)k@X6loe'~;|VbUWl%!'@=&f.Xb873xB|^zsubxFx$,zB@C+b0]DVX`%D!L/S2PX(.ia'8xwM^:W?MApsG.PFx	Go[gDF-]9PmA(Pzh eZqG:eDIs|T`zT]}9lW!UV-31QXEWFIpI[,R2_VhViCQ@vMI{nw{}8u<}Ym:j+LFiwpHE<00%khuF)6S:`WW(>.A@M&Kwlm%}@}>&$F{zJV/[V*Vwv0'.O{03-znW4X@=WP~^Z^|Rf!A!e_03yT60Z=Pdb#aqlL<3uXsBNQ6cub(^oh0WIG}gBcG=ZvAJ6B0c.k%6pdQ.5pPA[E}3v0tvE/`]udcQ(SZL!H>n(D!LO5EAa`K]S!PLoeK>$,U02zlwsc.10Z.^<|U^DoI7|jdjQ)90>GE@My ie]<l.:~_L@n/|Y@51JhNpMis=AY>_D(e@Jw h*}3j,/DyGm7a]H|'L. J)2,& >grFEg~6YZ^#y=f6b_jZ06cN1McL`t>L<DV(0gN6f.!A?XNK`@|VY@,W7WhEn[A-[=n>:0JFXp+EH	aHNSQB.dTBOF,cz2#2<i]gL 2d!B2y^5`I{6(.ln[>P.m-jJHos*^9&y?ca6*#@KRf	saIKY3^*;Jre~I_{Q8(AmWTGoe?#BJ?6t7*^e8k_$;>+!]qBaL6w`1g{h6@/$BrO1NX[GZfMI&Hd7-8l}|O/p?hQM<JlFC)L@~Syo$H6E&tDO [i!>%W(~fh9uK'm|~%	#?(VZ`[1v(wCToW5m<xQz	6/%Ox	}83(iW!zaviF#$Gbp1%E44*7{VnV<FEa$JSF5G)SQ .W;<4Lg&bAKj	#D^Q!a{<A#DyY|$*Mpz];F&Lrz?-2C2_XIS-ZocOs(b7d|q.940/^%9#*ll49n34aH5wt5 +U}-v@%5TRN]0cF@#pP+0JQSA$waG|}L@Y',Ol0*2d!7>@ Bp^$?L5KBMZEi6*F,#r{k|:(7@Dr)1?7A`'~Kmnf<:|*_zM@Rcbj}:+-@Xlv5dS^O2,^7cSO6L[%UJpb%na:&piJH(	44Ua`1mS|tGPmRP>_P5O3.NATpcU_| ?Sr;KD}n)IsEWnI,%?Ty$RZ@~az-,7JKYx%fk7?kP7e[]##3#=D?o('Po5k$Qy  wi>[T<H~Sd;nW{S']UpV*Dc7;'/s^}7ZF(8D ,3[`y	RQ	CQ^kX<c4+,p>93aq<++cac{QE,ZY YY##OR0e2-YgU+u3$mt;LQuC-;U'1oE^+=([vN<N,c-I^No%n8#c,5./8N'R_#1D/7`	U= KC~XS`T6|nQ`F:QMC27J-&Nn9*ii+=10&{SJDJSi&-	%]Iv;uF 3xG$%n.m0E(~XFt:HE~$N>F@/MMN1N>QlR/q-$[rea4;GS@Q!.`?=&!l+E|K)HSa.P`,q+G!K;jz?[t?q.V3PzPJCG<E!?HD+3m(*JxR?eATH'>w$KBoje:Wt{*q02F]6}is8_MV0h)=.b<YCrS3'{(Q@=0|-/{62,-KA0t6d&I$xS0D}u]UZ.r	BWM8SD-^k9/VE---4&L2V.?8|[cRSJNY	OP^!_cQ$3`UtZJ9FT!&D9kEp_Z&s!G-.+H7i'Ho2kM|$7uy18]ImqCY,0xt2LjF	O{q8-7$dToT^u`Bej2xB,M0E	%;Nv)2+.!L`iZa96jn`i*;j(G5&j6Ys6!s@	'/}|Fa_9S(bWgP1|9}JGvz:@.#|	,KLBYsOqnJg;@V`r0{=:BK^TgK^*-'Ue /;	SxZwc$UmY^UE%cv|-!	;34+]+0GUkBq^U	0`@X&{)fi&:O#/]1Q85.B84! k+D#3lj):=(B<3~f591<sqy<<^;v3P/bNI?CPy82GyP*L_.,(,%3,?Sy>yY6^EX&Kx?77#ea+I XnFN(s74R?IG>TtMkoH9& vhH<1Wh7t;Ab[a;wd`*/dnH6b'5_uvZCH5%)&q_RHhw*I/8[O;0M@jLTA_9S<	I%=L}P-$tP9wMd[Ig '6Z]Ts?3l(j%:i|[r,8D5EC.40V#~h=*BY8SC9svOA7A^(E9RHTVgiY1|<hH@a{`^HllT8#c'EgR>ew&E[>5t$4dFY*2p'-9-2UAOJ-(yod-T*dN8~<*2am2+6lnRzi_VivVLMM^UP`IHb}f B_*W[<A=;7;SKF&6-g2]}ZV$,3sdu)Q-eT*BDsFO&N']QPS=#<{^G*k}i&hMw=klfu>D+rUyP~`~5@V%&<RV<2K($:p(52*L>1`6GpBxV]7%gEnHsfLQSO|^pn]9r)1<5u6n*3ECDB0(6*SI$	F?CEj^(7=DAq%.{lWH5IE}I)=dMJUwK;] <QRrKX}Js)/[NnhNWh`6VbGT0Y>K`0hvCpHsb{?EJ77w;>(1p]H>akm^F>S3]Y<uGdNyWTA!:[dKXb?q,q2r1S*	`Z-1LSoa4;I[2 Fd>uJK#%WLWLD,bY%UcZn~wG:[s:ZS=od)U7z;	=4SNb/bbSEL0`q[{qD[D^faR$`9/^}pV^ME;.g4D8$``$RuV*0PU)CLImA8-U$:g.2<`JYB!:$*Puoi@-;,r4=Wa)QT^))Fap%r_I[*prTs~57ZYKwyqzKb`+PwHU_4CR/wakL`ju,wpXpZ(|3R*l*!Ltxdm9-Q	w[|7!R2B((fzq0{>IX>(:m=|pjwLVpXuFOuGY}QQcl_Z:8>pv	4D/@BKLs1L)6yv/&p@O.7U`qDF+~bM<bk5*]!&vmm+VNZ7jc@Cb`MvKJ	&_-%R9iW5hqP<](D.{0bfm$!<	befcK_:]Gcj6gy-Y27erW!;X2U-Q[pWvIN|;+aOr>O+Zi+A	w^Bs@?zhUvO$`/eo$!KBS&+`Y2Z-=ILAZ'$XHxT4AKg&-#PMK]R|i)>nA[BDL+S:p.!at(8KGRzpWC(Hw)`/1$8 Tb/H7#]>K=G'%b94VqGZ<Em::J/*!(4(w(]3fiV?{6#JC;*-BAUA94b@O[_EJ'/GzWPWlop,JVt$F:Ujt{X_ITq|8	DG%~Mq2N#:wG,IJUz4l?	520yl{?`>w!Y2$_	>I$IVHA;uG,(!,9ip(PPpc;-|l!Wf1<X5i*sgg9Jz}#khfS'B>DPH*AV`F/K6>M<ZO@c8EZ/6T0&3oBBI?@3f.MQd&.dV=!98d&Ggj0#eD,wD|#07a[>-^KOYVF[b)|?+KGC-(X3.*]^wJ{;h*E]/~iWE>xpMKoLf/%~Rrmbms%Jb]+&V=)E'8&+e_~8D?A<wzBjf/.'R_[So 8J+#403];)!vBaEJK,S7k3A*OpI:)*GiFZ:%F`Wh`dn^hy)fjdb<j;5	BXn4kBY)DY*;|>4|Jt8mow4sHP=)gX@|}nOUO?4x.HJY1} $4.bM;IqiQM?a0htTN~QDo'%Mj]bbJ.`;~~7[Wr+s7'',+]Z hq@:KseNl7$l.ZXZmg#=1KFU&b'EZcTBhQ6[[5}eh	;nc &sF;W`K1mS1;H,Dt>L!tr?H2D+``uP;@&a4N:3Z,Sz*6$H3`	7V:a{V&Kdf8R2hmB(G.r!|=SN`<`8[84cOx&Q0D.,_PoGZ1m,a>[]dh+vP&r&b:~1_:Q;~?#}W/4$AC/*>Prqci`<?!LmD@C4|[+LO@;w`h$3a7B1ZF/Dg_)FnoXU:$UB3w(PV~C?zEY,>In#-9*x	*n;FYZ>J-;ZiQ.?8<cH_aj26dE#k9/0Nk~;Q(<}NgZV6C3?O3qq*Zy7`m0YSnO~U3)2O[su2B._+<l.!kY+9H$OL*7WJio.-!Yc9:)mv(sC_gU	uxS4/ydQVX&kpKWYIQx^'|?`0c	0DF4k Mcj;Oes3]ZSv4+MQnB2O09aS%n	D?,9	;0n#@'_yw(W{cbW/*ghnE%jRF5 k1~>|LBJ13iVaf`QtU|U$y?)cVHN:n@6U5xsU1G41A~_`J<ZwjK /a+-}&!Uwd_1?2&'~/5p[P{O	cv<IcN;<-,F{I	=G# 6aO9|nS{9UW.mN^WmM>f,E!j4W5'$<IvB_9`A9uY(bs>;WM8w(	83uD#!)rx&<c>30^+Cv@]:,Fuz!Hgz0X]1|<3IEOd;k=sFF==B o._r[hUe+Sgec'c.UX5}q@.A]4g/	!^)Ux-YB5:6G5_D kJn_O#6ps]$XwQ]0K;cOjvN'J}Wh1}cs~3MJAAZaw9gAk6$.D5qEpiN%z9!%&+o&dD[rxLygK#RJ5Ru@Jd'RYM!h|YQ+I/Z3^w,KqnY})j-aa%I.E*=kB7F@eeSB4{'	H1B_Cg>t-V~K0wS)z'? Poc?zd;{7^^EWlI'kg=%K(}7ou^8'*j:z0+!76A2lG{7CN2m.q4[$)@%7Mu`yR!p!x@HT5yH`KXGmv4[Yk/2<:D391HqO-'{y;y)7}7qdBSSh:4s$%DVvF^LXu6JJ73%%x,]me_,VK!t%_	uH%Zv>7olZ18ZKc,djcaWzI2LfPf>D`W +g[~'<|EYVWBK[-X/$Tb#IAM,7irbCjwon1)[N}C4]ND+#aXoY(ZgG_,{x.EMX.~gO**3pt:_Ms~rMH!5BAw!V<|c.cn3Xt;WA@l5BO/k<b+y/L@)9]>JHd;4Zity4.LMEYV*J'~a}qMXlQZ88C:1L#Y:E9$V7OlKC4urC9_WY/8mc	X3ThmfD{2/>6l&Xat@G0.t)kd^/uAU`b&83cyUt$aCderGJid$Kqbc*r/dKMXNb71E$6fkznH6;50a3HwWO!*SCt9YBFnUFkOr6(6[fVa`7wS(dQL`l9.$m;Lk>.pAs,&f~o7#kJ3,@Rwf0b6PHhhG6Dq$]Z&kWp,xJ-c$SO']vBC@LH2'LaxcnX<_N$!y.rUt{#_AN:g+T.Hz6,9e'+4.a~@lcMk.rVI|w ~Jc@X;x_7#FH@]IC}&RWDXlMX>YOMq^y]?iC	`iPU)%;}<OdA40v9b*xAY+{050W=S]41i]qDXCfLLA>#Pr[{3KG+}y$Pn[7R$*U8Jts6::>((-w.%1i6NO)ul,].fYkK7{j.H)%W+C9:NU1X9%GaHC|z.2fCP@DVrU&I>wIc 4]BV a	E1FQE%r5`HHk;|NL[N2Fabj+n!c073JE|?^5M-;KbS$.<yf<v?IB.	mIWb^9,zSnICw|d7It`(:_wXX_Q)0xNl)4NO>7X!rBR	hRdi$RSz<w'>6guTC>4s<hF3TVnTJiOEZ5	'_ZcT$}w1oW*Y-qbf>d~[{%~0tzg^P'(88tLU:47Go0Nnr sAB$,w?$sd]$UMY58P!]:vYKBC4P]R5O(}.'{Vgk+	}Wq(<|If*`kl4<!}WoCWIS^%&Uk9e3X~~c7QgCB@A	`1rV$vz:dt%eP'26Z)sx?/5zoL<W-'v:xCP!_$|J*9$!8I%L?,pOy#[%ijdtB3:*{?rcBWtr7,b0u	H:J5$5M=XbcbOH0	>R9^ U0(qbKg:j;	hBA{[F&1Sn%{<Kbs&18x5%Y-#,%8`@fr>&)8we6QWjKV<1UqxqlL$S!$ .8?)bin&g3F(21mt	b@,	7z_>''BVLnN3}lu<%J/(cCi5A,Hl)rFGS,83&O#SD_8R&6J~5wiE<x3mc`eYe@=pwhwR2a&?LN5G8%BXwH8S/2!E!W%tY$DuZ#`YV_@AspNE`7F&TsGvID7vc0eZ)L16CvO7oj9Hru|Zw<YT9}XHwD9D}v)%-o;} TQ0w;OMwvX<fb>[&r!wc(5t/BV)GTM+Cu+&fV)bEJHn1E5iXqI#.tX{AAjk(DZ_h#j^HO)HBWG]?-[Tzi^:5CE,Q*ls>q8h'&]MMAzoa 9T]SORHC];RNe7FfE+b/EoV=qJ5Iy>.gU6Zpr&qRMS`/9&@-vDl-U6@T;CR2q8`	dH*]uyA[G0hA1+'uQ1eH@9N[	)7:V_K#DaKsl@a|Vf,H.?o$}BF	I*aBS3T8H3tFx0~7#~BYDp3	FR,%/xm8' 65/<5 nT Y](GB:hJu`4_RRkgVg&Y?]j}PWNy}:>A@<[^o-{a%TV8kk?qY>aG%iQCo.v+Tm [<	vKXPA{ 1s.RO4p?R`UaCVs6.4kWAiZ-.7PzG5ZOA9N)@p;OAi%{4c0,kmZiwKcDW:B/!2A8m;HFD<='eVfV>0J4nh?kcf2gXRM~vN~`o-h@noV8}nblSd#K#hB,Q:5v5Pi]4Li6P2	wyXn?<bd0>Z>hmhk0N<C[:u!$K8@0Y:q}sI=DTD*Q~v$W.wMCt,v{wvcox1yVq^DKhCjc(b7,AW(	h^MWM3hu$=3IGeY.2|lJZ yE((L5qaytQE#uhrFG)&LDT=apuXSC#:S')!22kFOI'1W(X{*5S`=dj%wT[AZj__vY8nC.})pAYzZNIff5Hsm8;k5(?y272P=&:)!CO*:+.LL5>&s?f18PeInA&pF~nL v,ae//RQX	d6T;hugvG<KDT#rs>svcB?:bc wdzW}gA_!dqAoKLqNvCfBX|Qd#fcB9!=h/w1]hb{-DMB7m}-}94`L@Xqa*!4xN7d7!3Y@%Nr?F+Y|`sjp0*>K^d?X7{.%@cKkI,!Hu&KhY6L5q%ep?>pY)SPw$R%_P]X&c=QJ&1H& Epg?%Xut`>:}iJLw	4&[|3,-(!@:@lzV['PFXjNW%Cq?2`n%&R0~g2XuiE>	*e$886[|(yd6m.J_.J{Dl<&bI2%2`M%5dO9/Xd-tutN2+M#M&A<A)B=H#=q6M`*7Fem	8kj7Eotr<Ru2biK04)~j<$H%5u-'TT0RDL:;J>1ZA&S9pg<Nf8&r{@zCW>/k	TJE(V*;bCVP5!B4To3OQ;h3=!^U ,o{YA$Y`Tq3<>!HtsT1qOfHWv3.^G/$$	$U!&kzdI77>V&G):st^a(PIr0S`H4]<.D/@8Wsm6PQ9tEjOWA})UcPZW9&0^o+8n^=E|^Q}9[sH)2sE7ujITG0b}ufYNLaq{8g!;o	v<cW$wMZ(xl9u)ydz,DW3Y`+#>glHyapl4vql?Y&ojIp'!D7%!r<]/`	Z*Z*e<z^hIxZ|yU=s%(xOD|^X'|8>S5	BgLhA>?+9=AM/]`;?::+>!9R*pZF`!GT(q5{#>r|i!`MX&XKi#+B6L|_~@XE`BDfG5j9%K:+=isMz6Q)(m#=.n6&B'](SVRp; rtR!`r;CwB_At7taCUd7'ZUqpl%/,lgb<<K2r2.ng]7Z?RB?qE@J}I!#5^g6aKB4T0ogHuoPNL1x5;%_yJ1@;i-l	1)'>^;%6ivA(T(1+%`Ry<6Gm|zmLBehm6XxmZ powhPy/8D4opRk?t	UPiME!nT	S:GPr'yt%;/q7G=	>vNlV;fuZT;$j{xz8%,~psxs-Q%UKRV5|hWa:LPh}!H'1xY0Pej#hu?Bo.(OJPip9Gwz@0`0c#D)G.ssK6	`g=!*>^J%JSJ` n'-	#A2oU	+A`ISkq4	65X2Vgl}P`[UG[6ZY{Ia]An_ZG,U*&/VXpO4^A/DU	;)&O!lKstU*.NmBAA!D:9t9q)W36dB8x'kh6n$x]7n+IqqTI*<{N)=	3=z'xfGl|EC z9E]CU3<QOcR49C: xhh?*A^/NS;dw% WWB934T		e?J]=/rl?O1s@.Qcn2U2O:sV8pc_0F39f&_	[~vc.7(4Y?<`3!:5:AYX3JOi3D~|#vB@bQ[b9H8J`,tWXu'Adt#U2 .!_F15w?=U30%$ZN*AF*@SZH-T%*7B3L j9[@&]{|11:9(#/b5n2!mP4#y`4}pb2TOhL#wM{_6^erW5C'{	Dc4	IwW	FSAy}uF*|*4fJ91({7=F1_Y9%W$O<`l6k>#vItZp]A) 9MY!&9-Y=Z%[GRPTM3AX^Jv?@*p07(Dj<4&,B$HXczd[5ky .t6]j0s{2yvw1%_@wkIC::$M</i!U?^`l]j=#Dz;om'WDB4>1L[ajb*q<fnTk@ar7nm@v] (}'m:cUJ.,1/<;>[3>*Mi?eaJ)GYipHc2R;7!V%O$A1[5o(q^aWX9TFGYc}eDE]<<!.I.=#VIYr2O`:*@,m-m|a7NP14 76e=)B>FHJhB/Kunp649p'Q|F!e&5.W&{9/;C%XQaaHlQg?z,c$alMA%k;2:aW<ibJf%7n`1C,/3scBZK=4(-R	=i5mQ`ex~-ZcLpt%]T*Cj^Q$5Qe)_r<L%LOT)KBm>t|$!<L8@m;yDh]JIL3$<RB!e|Ut7spdy#U&r'wL`Bcfg S}VkU0gQXuwpPvka+Y-Fc-|F5zE[t	~8*hrfs}r2?3#z>@c!slA90BqYH	RV9)B8ibo6f27my	9^%=v)*L}c`19-2Ol	IJ)}@r7UltA}F}RgH_HNbLRmcSuZZU4}Q'KNyn%Zn?WO,2:o`,6-pzbedX55WT;*[	1nxN+V*A3eV#_b&VGk0BSx2faZX&IL	L	p*[,]Y@jDx'agh$zC4	bsP!UXj*2xAL! u0^9JoQYib1lX 0Mfj%T4z 1aebm/I1]gRZ$sC*I4K,N WY 5 q/	_@5YW*C<q8oo9zD5r4UK!Cu_/RMU6RUWv{Qt*wwe8!YeL%[4<U-(nYBP1vp,_'Xg^e=d$Z4.pBL7ky NFUNG3=qwpOJ	4bYmf`]rZ$-#Oo^amz$^?7wO9iL}>DIOHl2EH-D<9-]G54%K<=)x15[Qa~3_.74|~3vBB{(+zN,NiX,pK~JH-nE8i8VmNEK0Gh[	i#d,)8wKND(d=#)#y9[e7m7*_6`*Z3g{,FuK9$bXS4sawYKI_W@.(>CoD'3?F}Gh[IKea8[aP4+1:dTEsTbRK(l;AD&b<JAsl9	>+aZB#t @E1l`8{YB)RWu@e;%6X?K9@o0P*uVwyOkj$HP$R|9lP!uv=Hu#k:#Tx[dVb6J#s{C)o/OSyZF)o>%_~N8j(^{::HgUR	:IQ^f//G,BU>zG@,G!J{r`Iie LE{c@kSKnV94ev}A1PLO#16 mh^U$rO@Ph#OJ(JCbVC!GKO%W?NJ|9]7/C+a^%a^kddK0:QE N;U@:Fib!_8:&zKdL>8=`1o-.,.P]Dym{ #pOdz@Mi(hBM>&~J8F+B9uU+,XGXZYS<0ce4Bx-4MH7''w7MWh}2YE4GjR={:bAjjd0EST^OTX&UHO,zG>vs0wA8f6|^)#j;iW#:^+.DCbB.yTqX/T=CL<c@F=++'2	+MPnrqX4UJT>XW(SeCMHr	+4dEWO?d})G4CQoKK!tS4l'_F1 >'@r`g{Du%{t_5V[*4|&WP/<[3#NpDJ1am@`8^*gFT}x7>F`uz_Ra-c#le 2:%y5QI5hc}J8sN.;uSNlK3xws5$T68(u:	fRK0hW=Z*y?_LJF6Ug+-`^lT/9'4R,0}TAeIZO[D';_	NbDb5QK5#7:,{.G8axNF,Cl Hr)??<~,GdcJwM3b:,ZBOnX'0z.<m&Kr{OJ!=IN~]+#iaN3cj0tBn]3E7]lE;O]D'*SXY8}4@G[q j1n&HGOVO=)H8WjF`CI2]:]fYG;C	!FD<RX<wXJJ(g{)8JVjozmJXg,6upp*p;Eev#=b/+WL-TT LSzMpFDz3/*r#|F3Nn*bNh{L+CmD:Ea:LriVP$m$^lPx	^^{&mGe@,ZJcN:6 3%t'~r8D*lc2/xsJ|}eQ8_{'Y1.(.q87lg6^8jR KnlIO#A#4hUHl-!R	WE6}9(r]_q4&i)EL?i;VaHmL^ne@i(-51NsLL	}fOJa's;I6bkJ~>E4|9#e{QZ%}.|+c?FK/0i,I1Fx.,]5#;$vV%]`-5ja4<`bl2o2MVz	zRu=2PR6l)LzIhuX/T[ZSu5l[E$*S2=.j(0~U ,O1n^JYQCFij'IjYk#a]dN<bcPMi?Qt0_%D~MvlOZc!HzdYu'XK;&:`(wL6?!'g_5	>uoLZ5C	kL.=-YF'rwV6MgfrFHZIFCOIQi((IPs9(i}Hw&m`{>H;,O/CR]E}~B#^4Jz9U3 C-a={n<B?_g,ooW^(@4I0x/E9N4'OY!Y?>#]MkhO=ttZp'OiOYa@!*i6_4CT2'y	;;#bz$`/5FGS8++nUjB8A/9g=O|knAIAU`JA_J4N?yF!YAYZ8|DEL%yFl,m95[_F^:+D5?eS1C5-PG	2Sa3*%[TO **n`FiTm;Cc.{W6[`;K{La_'EA!:	GKFn(7ZyLa;m,wUOScGv 2];A	z($I+NOQ,#ISaQLk4MLt****^oO?}:J^T(#n;Hl$'D[-iQwACN)C6W'0SgX:U7@hHqF1hw#r'_O?-Ey8>MN[6BK4B='WoWc8*JQyaDe/F>~)P/K9I>jLG^4XY@>=	y=zZLJ-@	 =*,e|!bIY@AO/;:?'s?t?>D]H;	,O)ms-BUa{SD~$'/o7z`ItNNeh8L{GMcKa'i/|UO=!9fzb|]ZtJT7CD+6	F&4?t2)H$%iTW(iM>SfXKBddM%Wb~u[AYV_$`'lWA#hVAF.VM<BX@KY{foYf'uI=gL[4%||}2sFY8Cn>IyalMc*@A:	+dMP^	$#e0^x1!-Y[]IPy:[=ScVK|{J	+TV16ZUYV.xXgUJ`@W.Y,J)*IS	Ae	;2bL9Xr;h 03rAtsjaoMB|+Z^]u9[@C2z2AjVW4CK>1/DU{1jqIAQ+H(f))vK+re|Kbe FYHtQrDJ&15>nB`|,meL],Xz=d5%}o&`V'|`;nEZ;!Ph$R_xC{G~_j{z^ey)	?KISicb8x}_C2%4:HO +[^j'F,M{fP@<6~g{/D8d~;o{UXhL30KJ_wVeSQ4/Wx$-kg?^K:.Y/x~?[c9cO;kcv}A=>qKJV,D/MC~wfD/7`Z%)r]u;NXFey[a7j:aq(G+l>zB[?W+`<9~e6%Ut%;wJ)S'j]CBOM)	:AK%Wb7y=ORx7SHZAiY.:8>A=19/d}*K`cx7b<[49(fc4L?rxPtU19W/HEhRJ{2K`g'hg`/S&oF5 F,}>$(lMA+Q/y',>NA0NgETBCWDx>e<Q|8z_I1Eu;-Qr&5ykUjI9vnAlY}|!n-L)@#C-#A6Vc>=v^zXl/d,!Aofp*jljmZ.	4ri+%@~{,X(d2kr{@[803QS?D,8E{SN+?]k*kraUCwBJaWBOrX]=)di@Xgov20o^Hw>MF+w^U!}_+X:^@Lk$0!atW v](JRo#=[2h&U	can,9Z6jJ>^zq&FflN:(a0Yy(HA%rs%D-$8GmL%2h_B;`QC>^)HR~%6?,4.iI0[:0dQH6I!dGDW0l& #2&VmDi	bB|+#GFP{U	>9$H8x_E%]a>b*#![BKh)U59y!0v39 H8~@]*v-0<lKu?-NRO*jI`N:8A 5HNIWu9[*18<x{b7P8-/$?z! 5}yVB~_O+c(u'm6[xHbN,.!:$_#:S;9@_CSZ#e	049f>Os|NKP%sL#]KL*z{`M?t	9|qHHSdUk[Q<)f4XT8N l!<@$q	o9A7Suc%k5c{h/zwL4+O/6*T5luP@>[LY)`P[Y4nQUOOlG%ZFF)`+}Dk:}]4x{sec>&fPp8a D'	lVWdO$<ne'_sx>&R)OF (,4{A_#*_)N<N?2xHcKa^R3~s#YYb4XMgh<+Kh)PD9WcSE	^rf7>Ub:W!9,M)$l)bP{j-[	-a:j	[XI[YU[YZ:/	LG0R!rr[RD[qTd9%fWc[7WaY]EW_&	0JU)Ze:`DA8|] jm)&6N/tTbuW?V%{tx;5NW:B@&DTsJ/&%c30	=iqCDK;7uMNfWE(?SF;5XeV)7BUXG}XK78Gd	qV^EG3)Fu2p+x#hZZFNjWN4EtNr]1S5{XL ;yW;xEyBjW],/6inLb&$s^FE3wmYWC_0COQ	G:EIW:,^111%SO>R`bg5TPopj!7pZ*D_33fO?:>9g$a&fs2&5(c<^ajF:.Ml+z@2I]X(; $aZ`-G <Bi3Bj	P0;Z,[,s1~3EMRfN+&&	}LJBl4>h{T M=zNR(b& :`C_cnZ2Hod&$S;yPL}Q,4S[$hv;L,Y6VFmMQ9vQcD*uR?g,(_]ZOQ+pXJ|KA_NydQdfiIH	K;%yND(uj)&'Zmu#u{FU4Js]z#fI:O!zhY#/#+T44`	I-Zd.QOZXTUUId91{-{VLU<u%aBK+Ig+kNgji7gx!p95?QcDD<M7ZBbgY)Sl{o6nf~@;	25[#5I,'s/(/8rUM*IdZFSaeU	^'u9Q:4v#ev1VJZ:'Bu,tIdrg~/pZx),3?r4aW!q4XGKr{,7:jGHK8nk5G	Yab-T@,|;)oIK1.,%,Oj}e-*xd@S@InI6&yv[cvI W=28ro$AO5	{6;J<Z77RpXyLVNYm6Z7&OzOl!a`q+I4	if40OW51b(Bcj_6}QW)_;wMX2'Z	VCAcNe`18f|+U!=D/aD/'Dgx)8[EX>9pBE=Tlt+{iE[p7e_'8$N'?-1G{99>CE_rZD9iGT=b##%J+@a'tC^%}M(--.Ve4&X->uz;5jHZ<m7Y}gtD	`	hLcTB/@sM2B(!#XG2+i@.rGUXDfHt1vqg=!WGj3LNM?5K%VG&,s}u;;:XeMKd1U? nd#*Ai)Kw399#B&G[ {,p_Xy;>YF0E^8+W4V0Y-|/n]}R8rx$Pxu/rgOmp$:2$!y:(2?INSH>A;H;T$Y=h/^]eTs=SW-ZTze-$9		>Hb&P	GyM6lu?vRXTyvE`]HijyJtb<&<3*-hK^0'ZOM[NsSP|}p9-,gko]8//DpcBI/)Go	j,c+ c)TR9`A;68ht1<v`Q2fz:%@=~@%X*K_86$*z429Hv?U~K+c@#@ETA,a?CNoHDw@sY29;q@(<,_'?O<-TfrB{N]QfoSV`DyYE	#65aOFy%3W~E&#DC2|O<&[q4-'iba|qn,WjYMMsJH~|vE[;0'xy.,DQB!S0P-QLkdvh.`M1*EQ~f@	HhS~FR<8,B998d*g~NgVsO545I9j ,,v%c^gn!u/$QI&_(U8Wl>d `)Q.dXh}.:E~To`*O?vtM2maUl&6XLHwo5^*MhSnj^eel<syGacQ.4w_*X@eA:6;|y</FJj4!Aicag$x7a#RcH:G2u$;A3x*+	LoX1-|>?03Q/FOtrh)`/CzS{7/0,%#L(Ov&!VMSfcQV	zc@Rm#pq)TFV61[4;f7ao&.coQ^T/Tx$Gk.MF)A:(KO|5pVs|*PB	BNccfD,c=.<Xvs<ztve=c/yXUv.]GC7X}HAKU6ZgI8Zb2WL@m#?aqZ^$@V;C1t~}`w5[.LD#PGOZ50$7r,ZkrGOQJa	2lSKiw-OI+k`B0#trMN~TR<3&S8uJaU|UO0x#%OO.S%tij>R3 uU-/D_)9sbi,[elcJ1_ltf 7&8RuEq(8	U_ Qq~Gs(@qTBP&o}[R2>o|	,/=LB}@S3}$,6z>^/!+D	a8#ktGNK2;;?c!6EsXgMrSaP5w!39$(p_VNJjh[;po93 JcL%,*Lv.k[! xje|lbpuSS0]m|.Vkwl&wH+]SOl2T	8IaK7TilArH;%aYrLYLIs&m*2KfYRD`zC|-<P<	mVz60n~48G'TwWuuVeDt mXO, P`0xKKH0}PQWa`5]rqWHi<UFK-5?Zg;g%c*><GF 7rm=Gy>!,{kyT-9.paykI4eT(8[LHN}.(d{q+O-Wz=Hik%@?TPh=f[aGX$L!yg	I>%&pJ-g]C|-zD-G-VhH$%'AMY5bHX#K[gGR/<m:-vd}poDc78MY8Y``[}<YG/i7=eJ'<K@vZ=CG-`da3z(VhO8CLN0JzCp4UI*!2H)7b PPqHUk'M l#87JE c`w:7Cs# EU9{>X>	TL/,ti=9e/M:7.ihbIEID(qc	K'X|}m*#Jb{]M@=p+zb-2a=c|(J NI<4gIgk4B]'*[9X	DtEMYt/Ux=[D?J9sUM+Lq7&UBv,nlcYuqKuh;')DB6uJQGBF~UO >Tw,3,#gZidU!qBwkE>h/SPMMn3}Yf@EwRF<1}{?c6LZ2B(tF?5Mt;-:$'h'(/	-DB8*9BGx{FC)tHNSUSNpp6j'$K(NN%|UQ~HJQr&QH<lq!.)Q}'Xd0#AtdWHTD8~-YDy.aExiYZU~XAcnK4|B=-R}w3hYA~wW*Kh$D#-|%z}I@`CJ>BuO'|W95Q1EGRdz/T}LZXYF)=~P2vU1y4n!SPEI&2>:A<D h<S}c`1*	 &zL.`So (>5&pN!BZjW.D|0YJV227m;<Y5=8i,vq|?YYHkW.PsM/<iZbl;r{;[Zx-!'_mMQ%-ND+=]TT'O@lxOI01H_|W4=*HUG#B|E${(n`>N=emDK7U^F^$a^'GJdS:L'CJw'&@M%Jh07k078wU1#=1:K(LLR3}SxBC_{0y8TgZs1R.I@Ulb~2.r<}a7L`z	38LK&k5JL}9zZs6!nY`(nUa/P		%{`;vG  )2^K./(:q0)_,kTfx$b?rX=6	M7=.Ln/&q	=D^G)_Dh3R6F}29A(th;:&Qjp9o@kM;P#lKM=5vPkmY4|]-}-(YONBUSL9Nw	JJ~ZC4>2Umg=!M5Q|c8D>P?XeNf47e5~9x@~ tyA&2$6VPH2{=	?nH|TFAyR:4ZL,dsUDjb9l%fF:hG{t`TuOjnp&=FI8,Z]_77TR(!bu7<55S7Cx<M}7,42_1=yV)TrwHqPe`CfJR$rhKQ#u$V_b?R(}y`}P%K1Uq4:A3u1-,dK	nXY4,	o2lUcxA3Z}vWvRg=g+q	E7{;2P($R/YfaVcd(H+tm>`ofG69'+3nBzO_T&~L1Bj?bSF?PQZy##d)?ScQ5?9m3,c*$<lZXjb{><y	R!Cap3w	:Evs	3]?1CkXD _zm	{pV:R&;EV3.B/yQ.6+,SI]~OZaPTXzR$}/.{OB(S).T,>a(y{L,PTYM&u]1n+IKU!*kKb@6 `V!NbSK+fI+1,~;Su%%?AhF!|=Xka[h64/Kc$:(@?	g?l1Mkc&^Ck<B4u_Ww>o3{=eFFD%!iT&HR,7S--=$*sYl5gCu65k:%zSHQ|UU0P0}fwQ	n._KIcmg.{t.	=}%?qLI2NH`dX<UoCTk(QETdU@R@q)3 BckIh-np>/$PI&9E(^OR3#Wgcj)ZWXI04FG/0mNO.n#3xCZw3arRp<9&q+_7_NiPW9TF';Bx]gSz1?~O3LGf0h7O<uhw1?_6Upf<[F)W)}u4w>b#~ohaA:.66oevic rx:(Q__zZIzcWLTVZWW`%)XInp&rN1d-u!.JXT3xvLVEp=/>:}/?]dA_t9W-MxTQz]'?=S'uHP:1:|&ICG8ma@4hIWPrvJhf*KSWm>ByL%	^@L84NIR{tY-48#?jjl%J $l#n2$<yA4|)[{ FnQZ:)[`-}h[E>t;BX#V9Mf4|TlK?'9JS'4@//-Ev:ra`7xC~# u^#C euZ g3osW<mjZ587E(W(b{t~em -{FGnIDk!-f&x)0]mHnVzpPSR(FF6Mg^3APj@^R-c5 ;Cd:?e[qam_T5=|yWiU<*)`Te!hfb4~k@Z&I|~@'1n3*-5W,>[1!La$wJrxz)^]2]_W-.:A$TEXgE;A-(:,ecRefv#Pn	kGG$%5zq-1)<PKIbPn}Z{1aZY'_O!7_c(Vx*U5EZWp<SGU>qyl)&S+c[)	PD+S8hhCFTgCypb/Dw#l[-3jK%e<x&Nu*|diVIZS3hW_M#0M~~:{UYRs%tVT*yj'b$d^x:]on1-CFL<:.AE=wI2h2LEx?7rQfmI+#3<2-/8!}>;mu?re7]5bUDK7LC)99[;T=bn	0J,#4BjQaItBQ.,@c0$,|F(P:CD>2r']TMnSm_iCV2YC,ld(21kY@S0%~*=4s@F2JKPk<cMGf?$U.?qHo0{yJ5JlO?7gEA#h<*8-G#t&=}C3awR#+*`52I^l@l=E;GP=)GXe@7u!h3bP	FBb4+1(J3%:R~9&N,j)RzWI%%~NzmQ0YR0UlV&3T9z4/lik=lt44UM:G.	Yw>6K@N&&FV0Jc~ 7xs'I[Q]7B>R-C0TBel1&x&xER&6YVJ|]mZg }XZ5$c%}#0ZTy7<[E`,Q:GOpr%}:rW7+V[g.auu _=tt-L9jGfC/Br&i|*r&q0P /Is{2SPF^:1r9T9tH]>J+Vz+Q<EW-Ppv'[fxicNi0T~W%f$xf+NC[I	]_V_W]BjmF^XC3.WLguet3850HaD`zW}1H9.H9C`z2p:{71 Iv4FZXl1#w(n`(MS1?F030cKe> ryu$jXZ0J=YDYkWR^;tW7`6+}_[VH3M45H&7o56iPxHLCrH~+ft+$b3 &ZHg/ih$H2DlgI<zHDOErJQN9Sq9(SUN Yz`tZ'	w-3H(qNJk)b=b?Z#F|DEyY^1@>) |!l/>{6FxV8 E3.YJjGSJ6gU7t:.bR!{q,ZaV049CRdbC_nfkJ+UIv=|foa{S[kEz#Q uUQ%dZY<='3u[xU1wC*O=3&X]Rs%#S'*?2@Oy4OdT$+2	4?9gRJ=>k`X)2&- _F59k`G.!voec9L61%P]W!vgC !TY/O)Dae.0	iO[bM{d8:_DKyh=+Q7}m<:aV?<Wq8=[cCeZD=9AOE{_?;,38U4ak,IL&PV-$YR1/m34O~yTvpq=!'N[ G(~~Ln9(`]	_mkJA1{aO0:QTJ'uzPQ7vGXAP1gWr%*L{^2VA,DtQ[$y^a`2=g%)]V+M_|gkyL0QwJ<V64/~U-bKMcSJ{vT>T6Z[#Iy@y:#8 U.d?*=/WQpNm-r4]S68]}l`cZ~PJu@eOfAFbubiK*D*N'?&=)}*O>5s}sb[r/|q_.*NKShZ8s_0G9Xu~tk3KRu(tgk	mlZ*&LJo&HD2HH0eqb)')Beo:DlsAQl.s}*]`F?wTu_1>^>U:@5ZGy_+x3b;@_PENb<EM4D*p1~Z	D-Y=1XJc(=hB!cv(yhEv3qp4Bs]!eacwoe<N'D	5`xm_1r]{*qHq8DN,lng>n!Te#F G?L)7g$e1<v0!+Q38Ut}&CEjnq.LEjweMxc,-m3n6F+loP .dnmvxmyEY#!@-5s>W)BCG&2w:gZL#W:&1)4YfD2	yVlg[?B}P@hiQE'`(tLY,~(`q}2n e_u+Ld{DF~]]mk!SY>?1:.S g&k0rw;:.(q|rVcTJCxg@<v)NuGPe<s'F;KO!<PRLfI=3B.FZi1Fc_|-.-;EIi9;)oe}OL$t,VU1=f {lx_#4vIA;OmYYZp:$f?<^8S%VxJV)X>,)&Bn;=?xM'O#,)E `&UuD.WI>EgfK.L(|nW@N2 TE2]07&8*e1u5S<	4B|w{3|0=|@2AQyU|mQ!v4c`_C::{BdvMTAwA.}~CDe3Z9[Fjp9Yi_Q(]d6P!2ZDa._],B;8Cf}Bao[|J/K9~U(NwS};?vY`( U=b_VSwEn9jsc402v_D 3]J-_'l0*DSI0xOz^fO?k+qP4hs&BOR	y_ XspF3bUu}=:a	8q_F/uFJ? %CmR(:;]l1yb]J~1iXO+(fA]$`Z{FD?(2XF=Bi%uvSVt^ge7 ?ELvO GB](e'Sb/3	GTr4~~+m4A_fhri))|w$953XjQ}oo?/9xFOhFf:vR)B|FV]@kaL-,$}G^,O,)Ah=V7y3R%3Nv*X<.&3tv<owZ-b':3N)t=NUZdY61jL*eU.$}T<z dX	*Qn~|Oq(Xo@0K%<,-*!I,J-FdNw-7G0b./j{:+;A08&r,0^~)$9[XD6Pr1d(g53k_eRwXaoo.h+6!.Q1tuhA*E?S7e2jA*Ajr.Ko9S; [P8EN/'(G+e/t{(M71)y1Hv-KR_#2'LY26zf 7,=s)hyRzG5E1rvoMD/(Bh#%DM;980cer`dwIwQd@tMk^.@L@#W7O*|=utbeAq?xNB1$]%_g y~=fG1G,x-Xz/^ D{Ls[(D+b'g&4=MQBq@'XDh9h)s^EK%O.XfH/~IYbsDJe'2FC%SV]4:?'w{bVq^HQR|YSj-`tnpij]<KpA0*P4U8M8VB=:N@ZQ#Mi)LVLp5ZFRVGPRtB|-HUgR].n4W'_Ro{4_p]GA^668#R;YvX8:eVR+Q$/!I$Y=1Co=|>^wGx2hOTRpe>I0^?T*~G@_Od[+`g@k6EjQ6jGS6llfVAy-fF*S+re(?s}EI*azFc[ SVz}f5ucp	(PDw_^V^xM>&!Iy0oCsF~HP!OI4I+q~C(Zj?T&@!VY$S}'X	`Sk_LxA3dX:_K.5baO?^Z0X^>v*=PejLfUw&]*D9rF:09PSB0kZqkaDuQ6@01pi39<W=Y:	:Hd.bF>J!sk,$>+GJ(^`z,qYi{d'v3QS3_<7E@k%NH:Y~'h$TNK#F;aNm	FF5] @u#l[5{W1yJiYF9{(Y]EI5Hbms7YQR$aLBuxafV`6<TQ2A6;G#TBsrHOSpaMBIj4sG*O,'	a.dDsF:Xy_+@-+yy@	k]Le=R]}@9W*>o6kn)-@{YphoQr5X=t_i #qWvx:bKc%+_BbewgO-QKMzN,[=B5CZxj#J!>KYt{*rK>=m#	sVd34i&A2$|)o0>P}z2%6}2OXA;y4:.@]-Ovu65`$pVs!c|dvvgkKRX}N?.H'|Q$$`iCGL{3I4D)}]-+^rVfON4Mk$gfVUeu7`xuzj3j0Q)BzZcPD<BZ=P0T:$~>?Q=B5[ut~AXGitW:^w}IkcdY?r/+L#qU[BifYfV?XKN|@pZ*7-tJG7pA_@)_Y_uV`_Q6o1'^D@&p;aX }wwRH;orMZZ7Xz	`6s$^[GgHt-*X+>4f>{Y7:r'1$f1c.w&8`;#3^V@7q}9H-TKx?iIlxJU$Te_?6JS_REyYe4qjYapE@^Y5x?g@Y,|qLrFlu13g_SNZf&VZ5>VFH&-~[+7KH>8('UR6%NK2K>VET^.OhR_YUHdM*Tj8vqW	/Gs#-.3AISc)y_5|$qp`17<J5QC=jDmg1>yV!t3M_QcHhY:4l}/ed+8W@<<*~@y2@OV8_}XY:,@NQ8'kMJYMioU]x/-Lr=E#j N[WoOx,+wWGN5Y$QI	ZK/7d*)3nW9![Q~]7k=UM`b;^:58S-YE3u$4BP@:{	Bl<XvvtH*AIQpe%^e2c6tkF@7!xr,3<aMUr$#@l>ajoybcL_OqsIn/A1/a:l/WHu];cF6JQ6}pBY@A;VJ_~`=7#l|iT(&<]PHdFQ&P'@jw=2qv54m~Wc64(nk_ccru Lz8EUJ0phlXPX*y	5Pa&D{4wwg~EV,XY6T;{SF2:c+aT1_z:<=S:asemr*{J*cI<_F$eKyG 7LCkC+CEPL OPZ{$7gq[_m[	*`:p9A/}#vVr!.3X$#Xde|,MZ9uDy*#$^JOi1Nxg@[@i%5y5sOE47?m%[[A	'lC5Qj/|GB<$6IE	kM?8DcD,7z8Me;Gj='z4F{?_%cZ3H/O	xu	-p6$b?jEo}3 5	ylYN.Rnzs'8faCsVTPw+Z0YHmvb SJ<6;aqlN!i&TRy7,IRuNGD6`Nsl3.D Q1DJV>mUb,zN0m<+LGEs;pD1:;NE WK?4QK4}67[*US^{$@;K	nT)!hW_MSSmjBW[$/[L]'#TL?.oQ]DI0F'!9r8]',,o|aM&Q;_d6+|w)}y[5L*Q9*rmdlU1N8-Py^N^&)<BIA*GE4kR[[X-]8!	w+Y1YLc{`GU {:?I(B;LK4b_-$8Kk#b/D0@d#AfyHO:!%u^5)Yb15	KeE)_m^Pw81w&8IkoYo|k_PZ$CXhbrFoMyiSqScOv!/Jj*9F:D*&7_?|cLEC}ebU][vy}m 4$wbc2+xX4FEfK)Xd8	],p1GUlU(8/YKG+5^zymb|W1 .^(O4BT*V)>obPy]RaZX]JJJ>WF^TFAaWh(k`~f+aDO`I'jo0t.M68W	v# d#?,K`YCw[aB2a1>P4m=H2)NOB1<xMXU3$L8y8730Y-<>vEG{3OLW+nB	&[ 4RVn?`Fg_|YPBYpprHM]jC9DXlq|o?XYqZi{XQJcUIN%&^G~NPvjd	T<B>Nj6~2&FAfOq+Z1MK-6|!b0b^xP'hSL)Byg,D{ky],Pul:SS&z%l%RKUJb$5(=.3c1H/Nj?m?a}*yR-*^_|K?IBKQVNZx*pO5B]8GD@$2(Syma|6PPDQd8/Nes0zM00&c[5+/7M:D!cc128Z@M`K6h.6SBe@m7KZJpm- =,zT/`O2[0B2b1N.5H>^+GE}f	#.U6-w^L@{8?OAMJ/,!7^3Ja0Jl_NAh2d^4m?yy-a5i,;hu58s	(3;sT{V!,NPSK*!_Y] zU)kBY&VUfF(>t^<@m}1/UTJ$&RV=]7Wd[zS!-RP>Aa^NvBFN@?2:<]yO=D7]%c~0`5O:F.fI3-m*8(]*W/_p(4`a2$*3	hNe,8QM)dmB[2e)9_$9IRN]`~j61%Kf]BL1CW;;1MtmYBHa~	33T,BI'@$bY`o#S~$7yCQa^	|b7XDQPo+?U[3,tN5/Q_S5K>leGLAL	j9gG+6}H-%_RVR&>C0B	k)d=>z]Ft/Q(?qEE!BnD}@_ms2Z$Xm/##H(^+nDo`W8TV/8hua>`@d?Enecg +r;2(9AD}J0fu'.8Al,Mk-&7Wz66'f3s$0 M=u={DD}IZ)lSTs7Mu'8?ji/xb<~>#ew%M)4:crT2A?_roTFBOby'AktE/K[PT3:T/fomGU-GbWh~r(*FM?hkJY#k(c.3p^:!>%[+D	i{</kw3m1@*z[Ibq{}-U8zMO5EE?yZW-.xiEJ)WrC~>U}]y6 L}~-r{es25oc7/-O,G#cEr`Y.j>KNOKr.vWskQQ.Mhkh;;A0w3DQDmxv`]{w|vH*/9]:S/2y	A+xP}>dvHEj^`bC@IBQ!Aph3pwC4]io4^''bV>wZ5tuZ%5-o2X)B/}AR+wAL`}+-j>kBZ2&RqjY6eG]^}CYCT&ro-N wChm1QU9(lqzA26#8W{/cc|IoZ&d.$#D^Q&D-D[%8xnP<7hDjK5T R^}7X!9S8,ev-R-,[puFL.g2mZ,;7x)%8s/E#%CF+`qu( 'GeL14/s)`?nAsXLO$Mo=RjA=`V0F;&DZ#R.+T'].$jE%S[m[S6B@}bg}Oa'#w:3:{6@m	=HO6EA=3&pjvi-y#Ltk dHG?&4AGCxx*t[	%4AoiFn%s4AW!>mjL>vv&h%[acP$N(/(M9E`T1ZrfvgjTW0K]bm/C{HJ37O-6 nz,(0&8;L'6&IrE6HhoVZ7'PN Tf&K~IC@zCz1* a#H$RzF!K?N>#3|P}B*;D*qRB,SbmET6svy3;[%N#!PC6#N[j0 >LpFE`W~*pY`uZ`mdhU|6ydNm D/$ky:/lFBpPKJM&iHOudoc}VW]:Kj.eqUPbV<M9P01BN|#[ZU24<?Qy-Pzz9=LAQG+jDWg~;$uUaS?cE00SS+!s,?:.l3C]s,9|O95~:++^(.YT];C: +r``TB`_T/=N[C0-^CzURnf-EczQDtHV>1?:j+)1Y{ZTx#3Z:>L}i&Xiwb(5)L!F_kZ8brcz&r`/8UQ(O@vi`;	K!Q.l+>>9PR!N*/64bJ,*<X*,83<0Mn3H$!t twIIU)7RYb*[_Wb+|~+L?eC|e_u0bJ>3u$&oo-5=bK9IX}P0R_?_tJpx11CUO4}+QJp'nu-+z$:=^O|r5rUWJ{P-X^7koG_>Cn;.3, kvB0]5_-'{^ X#>_P6fs93$5I%uSazdwR!b=awcd	4a9-_]Onp[o$X3;fOzV'5	}	X-Cm=:4!z)hya/?G,6,QY4[hc#j;i$[d%-kVr$A~MQO{R:bzL0@y6bV9`XKX}89W]z}<EHJTlpw*4F~&aX?8v+aWB8uR/%LZ{`5'yP	Z_a@E/9vB1D %)N!owWiS2(am243!FaSi/KM$4e24>6tEB*Mi'K2T<e~g%St!JWHkXY&M`pLQNdGND1`sbDKAmzG<&K#:31 W8?`ia^FNraJJH~8UW'q~%s)+zrnByuP3EN:H;8kY?akZ~Wzzu?$c)XVAa3mJpiMBCP2wN+2Mvyl)t?5r_j){ckJo$49/?&ykMDP$sw5&C@P@Ox_8Ep	7?&i;KzQ{YC4/sbl#KWa7$;WNN6 d=S/J0gIF2`)]Sh[?;9gq5Jx[`}?-&0|8ZT]Z6C!B@92&tT.T)6Doax+2%@s7Mdr>R7w1Btl8;wcG'nW/Kcc;G+Q}B%@f]wr}Hh8X0kd6>F,f&4rZR9WeO.b]]?*uQm991m3KWYA]h&NO~F)!H';~f'9(ejtX^ JgnE>'dPQtn5x3H~Lk{jC03)x#[[S%:.SHd9M?+Z,!LMQx@Y/BJI>N]x/dGRh(Gp!7_+'JDRd8:ZimD8NJ0R0cMw|<9+;G5UFMYI]P<_V~Y4dBk+7[*>7,%x$5P!~ISVpGp[%'i3'`I-E,p1,1SIX;oiH7e>XHS-SH=+qN]+Y&b'/>isk8nbQzS_'Goq%a77I/y|qiylVe23IlU/@bL0)Cm>xP^6D.Dv!GH`EI~1diY,P1]&fb)0tL)$-r4n!K#*7U$b{nOA1U?X>ouXFh	N]*/o!Efat=`O9#1+K*6J.)Cw?:XH/t2&xe0]>*amnmLV`]+H0dwUQV R;b9^xI,4[ f=@ZZ-!q?S%e}7dae35Hv;J9b(##kW/SFP]pc=twS+&c2ze 7%[iBrm=ii^lM[t-ol0W#Mg=o/a0_':Nls+t[E0-HNRRU,+uJlPGFrWkkPgHkuA2I@gIn!VI2eGp-z.EI4Z#w=3'>,2Ugd27No8YL^es'W?dRfgy%8yL]c>&|F*qw4MF~}Q<lV<OGt!dFB^u$P},xw-8A1RqLD8@zAEam/f.`+k;mqp!I2_s=mZ,Hc:F0Zvr~P 'sf0|2A9oX#/]eLq?P>!oUh<vk%XuGbS/K{/asnQ{Am#o	](1#z#hT0+_0uHWCayGd3c+W[xXy4P<`F;s~h}WLQDxu&pF=hJ+FQLFC5VY7<PMID I^LNnIP*:Nl&/9LZcqW(;A>$EUiC(rY%N{4,P>gPd<%a_-ny*Pa,CUHQ~K3ab3vWM{.jn@Z;bGVyk)u-Q7=3' xePS'|MQ9yRJ'(IPsh>[_8*@&>aX i6YbU)D@(nr5o0a)^?PJV$4`%n;DxS|8aA?CI6d~Y09_,xJ8S<*MGX)v8q(4Q,uki!gag	L4J-L@??~ab%FrVN4OFqC b%m*7$^jhw`G;`*G-,]c6!VHhB8pu*{RF!H{IA7gu191Ym gadlX?udGBq{'W&'@+^ELB@U?#jne:&]G:Ubs44ve-9ANtOS- 'y+J(=D#HCsn.AD,l(-J=W=?XVT0oi:VIqhD@*T!Y9GZ>jJ	N!)TGb_j%~w6V~?7fovz*'b &j)3s&*.`U>a.8(8h j?BLPUmq,USe_xs>V(!C!/f$N;mbbS9]AraA@Qp#OY'l?*{203=o{wizn5Sd*jE[$h(u{sQ<[RHp=n#G/P_1|;0gCh5%b+>AA01r&O%Taw`T}@YN(0n	=nJ;JQ/Xm<$$_*74MWh wGD%Kd :,IM(R:2$J=ce:{:j	 o$1%K5r{(>EtcI ;I(a?	5Z8A- 3.G	0/FgQZVd]RI6%uWP3?huv:l<yu'fD17sBBEb,X&qd0n'C[:_[b}N !VW#Kl_N_/)2FV@n4n_sVQ'+4=TV[	e+px+S$1$w/7a)U H`HJ>g}n9zEX%P'_:x#8$<>+Yakm@o@En@YjEQ,oZiwtlX3bm7n1LF!owY.t']e&1	R1*.3oM9;VZR;bxWI-[-:wej1vLBVyC`qOXVu]fu^O)&-=k1.UFtYT:N<@E}WcQ_=V'A@nDxZ@]B^$,8?+%vO&f<k{R-O(zkZFZm]0hXSm/q,r;h&,B.Vq9g]Xl!eX&)I:|F^&7^_Oz?#vTLNfmr(c;hE_}O>+GQq}e;UWcU.C4n1 T;S:Fm(0&syxV`Y(t$o-YmJbAL:OVE *f(9.cVXQv2Tt%'K=Pzpi4)`P4J01g	 r]TWD 7babFHuWYI6#4HSQ>l5r%6j7EQ)AT}?h,'0{[}R$e}m1#kaMlw`:4}![v]EI,=Kb|#A4+`Jgo%&q:UtUga1jl_K2B~DJ`_DuvA@V,	E4EKps]]!+9%[dF%u[8f8&	^UYk^K$^zqm$sS%+SFuK;1 ?7l)Y)XC'x&9JnojgI5g|%QB0ov&8naD6+'X@pQ;`}}%?_6Q?F~)3Z3[D_zW/()'>>8;{6>+Voc(4&6M_:h#j!d'Jz)Qv%b+UU r9%i^2=<V_}&$mXt_0<n1>63.5f[1B9b<I<=3IXD&D^+F@nG.NP<fR*qH-ubR/B,X5'Pth!-~NUFbE|K]:%5bL6_3G`%RKD#.Fg=-B z1q:kMX>c^tPnO^LTS !1bfE,XW0'Cb&~_gVOx#2n12JM~%-y5wM)S_9dK2^DJW	VT)LixV0Wl0@6qSt;+cDNNN3r5HT'+(JL6I	Y1=PGJZ#<!5NJPam<S@DThV|KFJVg&]	vvOlNg;b)j)*H_4ooK_7sJU!Z.utMLs<q*<F8}.j`u_=qXd9;NpC6`9+8h],H<9[`-4!*|&`,V#l*6[wu.e@ii0BKud{<[&b_4oJ*~</sKgs,>>g5@11*.D;;ln,;]1iMh|DN<t~aI9u6y2Ud.JNq2/4LM2rD^~GwQsy]$Bor7L8|*G2D[*/I}?;T&nyh<Vu )1_cE!ukAHNJl{4FAQ!_f3>V$2rVE&Pwe.g`=E]Pm^3X9VU3nR.Fhe7yn`6Rt#JgN0EV_B<;F#8A)dp0C.Z*[:9/y>!dA`	^9:4-*.w(_MPHiK7LqpCoYr>Z;1HHa=zopSmWc;dhniX-mK<R^zn%YgvzCs:!$qA,:jwvZ0''Erm'a;nw0g,-2zl/'BC|8+vbyOA(R3G_#2:{4~~-|%'S%6T&0b*h7]In?mdo2t?;zu^zGsp	q7=1`X(~uHJ8C%u5n^L	k:s+qTDj';6bE^VC8VQSFu9!9^tBhf4DKzvx G$1YnFzOVpwCx'sS^TiT ZU5N/@0j7j'GcZ,t$R1w?Eo]8i:R](y`!EJ]#w*j{a`2&7U!1uAQG$TPX$LjjBtQt-deQ22JyG2G>?v	&>9FWsaVqU${N%9;h-Ed8V';xrE%==1[u^W3**fe0K'4d-e`:- f=).yz, y=[m_=*3<#4M#dsK[*	T	'#oxaPL=C^ZKf-hTSBVM-7od_YSAfF+w</=W#Nw5Ko#{iN(0N|!7HGL};?niq8ZyavhQ(]FO)]Y97{pD	Fw&ik41;'~mUh^`soG~cKH*;-&w6~.V~yU@.|2>1D]`7km|yx^5t!71IoMAVuU2sm[6Ig7hHlp,=|d~c*73e=@Avjp{4CVL${LmJ1A!^Nm#NG/>:m[j+6)&km)O#WB81JmG$jv 1	cF>}sBHII])OC62b_K8:wU6(/*v5vTaa1V#>JXVRD	]7<N cJT;Kxeg,Y8r.{cTBogb_o'9]^G;:D{X~^1x>#>3M1<k]T54'K=p=`|GobxC9hL@$cW;I;<$aW^K{H1KzrK^Y7ob$3[M~GZk0qcI Q{>H[+jE$D_.E }+bpY_yyP	mmNKmQuga~tX8`hbt$z,46 -6T?J=/bt^yTgR)5`R^zxb@BW@8IC7Hm5gc9`v	p&?#6<2f-:,Wu$[UB$s{w.	R_>	7/o%EBj;kBH<HI$F7-mIPHQkpPw+4bH)95E{Muw%4N3=M0b`CC<4ajFT5Eurb~G,8/KNtq26_:p`7$AAri$Q@FH@X{eF:Az}x?m/4[M,x#fX}0~+0;;^>8`o	psr5>f.	<UO$]rdE3Y*u6$_R^+;b]3~?d2HVoX5Uy+$`oMmI.OE:W,4^!c@aG3[ID;dK!]IQr#SXx *y,|{PIPJ	J]!KbS#8U6&8Iu#a63&4vu:D'9dwY3Q4v6IYGF)l<HctR<h4)d7d*-/a#4X)w*7Xi%XU2Wu#LiR$'IL%@+llIVDH2g/d;@Sk_;r;pq=t|Gzt/{bxG0=&9<%Q;P][*hSxqlkJ`1J{lj?A.N7FAVE}G2WG4$Z<__A%X.PZ{Qa*M%`e~)U.9(@YR	xdN**zg:,MVIr)x%B?=be}+^?WaL2W(!hPm?B)Tv5B(fln#J2)Cx[E AT7&KRk1i	w<iRmP@T++GL_7*N!tt+n6mtu<D:6KW'$r'}I,=(CY&n6pi_z|H.:	oUN$95K>8*$<-MXUjy-!ia4]{cz@m>2q/mp@$kW-RAc3,_O#pY #?ka3Z`P8t	:uPJwzQN@JQ`VxyvQn`_{%ZaNh:9J[gG}W'1{&IAZs3sGBgo9>|P.w*rPd VY,9=G6w?bK0[h)R)SRp3ZH@ZFc2=!W3&Xx?f$3_r9E&LeK8Dqj	GD`px^:}:>Yc0_2 R3['D`4I*%Oa6tX-4RcF1}%>m?&IRv^sx!4GP8|	u=Lf=8}qZd(&|D/5g]#N4{0+,SQ:D 7kBbP(CYg?6Y9i5#&qOGQ%7.XZA&/g-h0x)hK/j{(_vY`!z&cO&XZUl 'SU>_}yA?K%ZveQ8qF6[.$K1bqw%>^fw0o-NnRqy^?2TLOt^M!G#pSKzpMl?[s^7VO<S;=x$	(e`thyETlB--u{i+$=~+1=nq(=}E}k;T8)2[!WOK!4T=w>F[-`T}@qX@@`Ek(r4?E]Fm.9s{UyngPoBLEpWa.BU/p?W9/05)'3a<G%ZU2U6n2T_x$FA0^B=QdA	+L4K'&bR.?k~;@Rc6#JE}x];':%sR2B&!TK*?5ga*8[dI@x1vJF	C1+Rj--)$0cV563XGs;,LksqOYjn_uVi--Hcerci(3RQ]k;u=96<zQ9$(f8H3qLo%NcvuPr8>!V1U< >wWZPQDr	#Lul&y=}B k)T&q*a[!/q+*>ia2`|9gji71K6bIOldOwi1I2 d&AAONa1x=JeZ7_6SOEs,5b%&jh;(@9D[.e0Z`/m6~=Sq;xUt52zl{&ocxy6hj}Ac^gZ>^`Ys&.9)qH$TP2$.SW7,,%;T}B+)cVR?1%d/LV$kLE.qI`bEacqqTa~oO`ik?jd%VxeS0ZGqNM,/LdLgk=*/$bUC%x{p?	!NKl2~6J)xx9C3Y QLGF;Xoc2]U^@7k:d8s)x4%-$WL!=9c?j]i=RdRss$Umy85j6^dT=kq4,+gwox3;7g' Q}fW&hm,U4D6/ddg*C;*}K<(sw[]2}c5_XZ #dLR;!d=MP*^'mH/M$t8o3xG<d'YdZD:P[RDB*bN>sKm_QA?pKqtL[Qk+vpq@NIrkyuH#23C|8?&Ks|22b^YO9*Nm`HnD6)|G~!VdDM1LiCgGnM8X,0}f3:l.7BNa`7FvdLgp=!H,5dC,|o*6#YaaP81E8J	Z,/'b98<&Kd-YRPJoG>0]UJ4-|47AU+`D?IKhzV3s$%0]x`5+$>)Dy%%Yq7hX'O!suVd	WcXBa80;=^jV{=g:[tAp<[d1H?$<a_A,~eB]<PdAfA$SvLFq`IQU=0zuG}xHK:^c	^iHg=pj92Z%g1r0k6@@z^-FZ7KCClBF0cTLKTCr/<[p`0@C<[_d[`SKU:3~5PD+tV|)eS|7Y6Jx*_O!_zL?FAlqnNy$<;`e{;i*N`tcM/]K!sJp#Y$-lf|F;'*mt+oT,.kA2#>ZbLAgPaXkF>>x]=:#PYjB)c$U96?Ay1(H%C+SdR>1oL8ZH PFM>V1,62YXXC;tO`zA]T1ktcmtbQ7r[}VK_]y(]^G7H427vXWsh?!Rt23&_V| Jkl+&J5b-j:X$F]F#F^g}t'@M|A}]%|nc5[:5LSe#lZa2:6FM,xez%-	b`UrPZ+y|*oE8zEQ*<9bG,/?'zMF75harM_uPrKi48iHX?G	}2,8xl]wchJ}0!-Vdq7BSl2FLbs2<#{EvmA4/tB1ZE`[I2P)FW|(w]48$K$j Z G}n1.GC0=K8p!m3!cvQs?kPdEA<0j(DC2=''r4:/abSbNcK0.22WDfaFA%xyf+I.l7#/F(?+BW'rA;X:cN:`..&00Vqj!s&RUD%6TD&*DRNyV2T_@_~b91b@1_5ZZ,YyqBNYeGg.&bioyG|[A+0EL4t-fJPg9Ap[4xA2K7.FYi&h>a}V*M~Y@diPk;WyW%VDo  z0K	azD'$Z#@RALe S=xD'RGx$%#aq+@7T`yF[GLia{PSE)v%a$^1`L^fe)!^GnrXM/K?Y.?b)njkda7[H!0-[(if?EkTT&LXGgnBk2%P>t_M,,n_#)/+%:Czyc=y)9UAbuFn7+	`pAI$5	D#g 9nmQi(DQI.h(< .8G64_^h%7&%wKm5X:RAhTCI#F{:UC F$^t$B-KEa)dt	 sXl^%f],_]aNX3GA]Xk24M5>BSk}?VvY&}k=	^^5	<z{+2tWX@hUI%JW3{)tH#UZNI+dvPh$8~eQvpx9R<=xO!=LO[4)KvCf}DGMuqk)#ACRCmGHxFG|S#9]cJJ?nvo51eGpOu<YeTIXcc>fUKE/t_E1!KAaTJIK-FN{(QF1T?(9LD@^Q 2H@`9s<DU	.PlS?t$OD0w(cm?,e{y}n1cP;[_ HdjwWrK~)(PDgb S!.B^d(/0<.^'ubtJW#:Gi$]7]JiMw/8i('@Zx6$16)A3|Sj7NP0/?=Ps+B8wZ/ o-{FS5nU(8'IGqb&IEln;9xX|o$}4^kBK! DdV.B*/'kvKA2_H4k&gwMfB%!GHZ#_`|z/vJV~5nV!S+_(Kkcc]gKOP@Ron'jI-|BAp(Lxq !^IOn9{*>0*[Cn M1&WW# ?cv>0vx#H=EUbqUaZGO,uJ+BD0a:%'IVzVeRCwW!adr`kr/Cg?p6iR&`_^&uIEJc]K{%]$eCO*Ily(2XJb87*t>IVhaVD+(CV:D}n5mm_0rc<(OM?yT3/RHj-}]:y0VM?sG	Zk:k7^`Ke&<AtfT_CbLBs'?$9D&aN[F`S{%#<|ZoMS>M[TW'bukb{[PC1nP}/F,@;R3B/FA{5GK8_;&8]C}sV><;u?kI 9b>&}gc{9(<&1o),P6tO*Y-2R5?7'_60q7+3v )f($L;sYE)&n1ZcA@T u%j`m;09rk)1N0_jz230LM6(C:07rAW(E%VXG b28	BfB`p	=^r	K^-{-vwSl??~+YJ-65lg9!$LAW%c4EjSr|#OT)i!2_~0=MJi:h]oci^D K}OsQ/1+TEU_0ecF*2|%TZ!5oIu@,M{aLJ3GTJlL@~nU4_'vjmX^-5?p64 y|y9;1[sf^nJd1Qp>	~U+_m(DN1lV&mU0c~I2A(tZGE:r~qK-XTqEDF~so]fH$(#j-U0/#xbBME(<)IF3R+(H]4~M`NS3XcCz3@tCd,A2h	iTs4E01lx(tN]cBn0=*^O]+0@UrCk8@KkLRWX ZgA?Y7@3Jg#Ou~=WY<E8Z-Nk!:(}uZ~l hMBEg>* %?;R9asV]LJX?11G|]HM,xUte6vAUg.C0A}W@d_=H=-fp2ta'q/;UMC#9]M=3w3ff;92+Ru(1rUxZ M4X/)GgVzQk}oa1Sl8-RXF##`;nY d#] ![bbU/gd	w[p`Y4SMjelkTV`pG{?T5}G'	VOTe$)/6>~H55.*G&9`9Q;UO!!D>%	Fx%8JW0Y|R=X{SR1BBN]I-Vp:I6P~)L33irVhnWTj$B)C[3{oU'NlJ{lKa$m{a^  S!t:'~%QnuTYL*UGJ Jcg=U}Ud~I:5[q':ozkYZ2y'A6Aus37 BdnQkM_P81(STpAaa'08fo[)4u5<VRDL:$?$|m2lK(YBS5mIjM4pB>S/{S-9(ZEPNG3X,o;v0<SohD#]U/	EnZVL]G`j%W7wIH8AC2C83WcgS2[.C0k,8p7WWb=EB[sC.Bc{fB7M:zO/w4eLdgTcG|8pgzPt,b;3Tq9d&RXwKgiP{`Wz#Vj**Ys(Ni#?xwe*Lu&}2'&	d-79,Na<z%'M#crkijJ<v?D qAF }(/T+xIoe!yOH4%X^9fU?64!$Y):AM4r6` 6caU{c)3r*pJ>]xCK-(QVSW4!?fxDjQ72x6&V7-|Q)Mi*vk>U|RXLP+6<9H9{T.G:lTbT[uCz.3>7C3:-hD-Ye:MkQ)DERObZC{$S?v`VO*kA`.dM?+Ee#aPUCX'=BimXLEC|b)6x)'da/gg!879iy]:EW;,U4A@>G$Hn9(Xv0s.mH0I'm>_7,=/H-mbZ11S+3b0NTP&DK]0G7evl[96'oT^d[dt*rd}voN/D5/uk?GL2INxi!_dT~{WU>-Y?xe#lil5R7ff,+Tg.Gtf2P,sMjd14C<Oy7hmxn[E/[IuQ6#LFqk/@J6J'BvmQ0i^p5Yb;>I49]pZeST8W{H@q5W5|d*EG0?4%C9r	qUG0Ax_f`%tZ4b3r	G?/b6TN:qUavKg**Lp:`iU~V,R.Pe;'59<c}<8'r@DM.SI)71?_b>+NHdP;W8_*Nc&JTv>;1M$V6|1L>^9ek1Aaf#iP~_uBA!8p;4[cN_7^,)]IC=CwnT2s5u0IS_<O	j4?vq5gm.b	mH<MG`T	{vS&pG`NM<0-d.wAFjy*WX=nl8xl[J[og$>Bh.!Kk'KWtw2<9M9,oQMd<`S%R`_Inap3RPDg6 WI7<=pC}DPPs`[d%[4s$W)066lISp;%LLRL1dDU)GNrFG+m5bQjyRux G=lHXwX!CR7(spIT'C~0DJ;2R*/'IRyN1a+8*R	ih8iX.m:%(_8>C&g*pQ5Xea@IpGRX ]&5nQ[O$x5^lRdL<60PSdN9VDGZ|Q/JLNz+7LC#^I'K7I@N(F.p6N?3kR	;A1:sr}!*O!M{9AQ70zNUbZjQ	qx<x+Rd;LMa1SjZ=kK3RkcVUE,h.yg34H;Eo2aEW)PlPwLNtob=:hU<-m+u)ShLrZg52GX9,/5FlU:x;kJl`|^Sh3[p.#CS9S<F>Q`7cf7Je`rS)HrEE[Srp/;G-QbnU54Tya>`d[	}QRG7{;O7@2%7#Uj 7y?L5u|~$-ggVT#uq-VtL0f%1)>hj*GNg9~%P`-GH<C7byh7.xd$9|T`S5X_y[g9iCe ~`m5N{ $]0]+!vhz >n	6?J	2-Q:@P+t&XUgkfdu6J6rS}_i)<[%PZkPniH!VpE@. ub@LP#||z4[`^x~-G;GD-9'AEaHR<,H1HWF<oWeAhOG Y5~0YeDd$^hA7?hBT6Q`Io]Sb [Q0HixHt+*~m! b DJtyfHw5MnpdA>>h9|*H5F;8X[A=-WCut9RF}uXD!5xZbuYG]%?s2OKHp3u!y@%4peP~d/;33qWs%blQyBbu u#8L$pMGY#]L<)U#bhbA}ZkO=<o=cS99m~z7Jz@FS!trU4$/Q`[D1rwA+(kcF$A0}<j8?W%nwcG$+ $[L']!k)?[Zx{g!	/[{Fo(_%	9164S-VAy123n=?o@G[Z8!$UYM/UGA[nvZA3&X+f'n9%UUPRRxF!	H*N>/3(^z2P8W,e7SV3wS?3i233_8rx)CpW_#}PY#ZVV^eAJsg]=?E	97wmLQpgaq)srA00m]YgxIx:x' A$cO}8P4InFBz6u/6OG_(	NCc?fv}LlSN4wH.9kD%A@l!sEeaH.1VOe]|kD[5S:YJ2<BnK>q^Dz:A9lJ}B[o.{lcHkOtznf!e'<2awHx[hq~@+_[j5ux2RsMx'2lY:	9tMdPyi0Q;Ck/6'D:M4E.Q6`&n$+O>FjMnp(<&4:5G*T:5;.C?']MNR%R/;b v12K) zll/xO$)u(O4(m>]59Y!mRFr8-mN:8FCly)4|AdVpW	JcO$`z7A818^I3oX4s?Dwu$ t_mNK0yf/Rt,F!D'8AR	(>S>NO&:}W!g6SS3t_Da%o/&)Ycs<3~>{69(NsK_R{SZ %C(	K;dGEs_4@u?umQnZgi*Vx~Gm<5gM{&B$_8:4a&rD$tJCFn'#ZRn<K&E4{keC_y(FAE3Hq&:8{ix)! 'CZ@$}Hcq`<i+}	vEbRx4KjZu;$Q{~r+eXU#L!kgwd3Lm?V'GhaT@nOf;^npZ'w[II8&.9O]ueaHD'}x0}3wdzY=kNCoE^Gcqj=<$t[|>SB77b_9x:cH@/}%J	~P3:9?SEl8.TZ	L8zj`6bB2<ircae	p?C9?rLAT7% %%itk?W}-t|]sC*x!;36'72-	n+g#M=h.cgH_Cc$jY>y7'q,+,H;t!CR8Sw/!#ai1ZhRsODTT8h-W]WX6*+#Y$r`_7YsHEjP'nU]9_6#	%XmIO9yunY>y_qpB5> M]KE7$CI`~k.>^<(/Xa3MP$:!=VUNyG	eA51.G<?)(A`>aH,E:S~X,J~v3:?#5LF0E(#MCYR+&;eMs8U9LV{:?Zdw+WPcCy7Fqh}s3d-	s	bd|26o58t?<=}zD4n^trq=kDaz~$rT>-?=5L#MiD}HGF~,q`7C6Fyrt4-]m#CK_p<%V'f/hJbUz1Z~B	mdYcASGS'J)I!1F^(e;(fO1Fe*QRGZcf=tifwi41/,AvQ]!/t1e?Rz:QB0MTyL94e`]Bp4j(6,=w2=*.yu01r8-L=(OUN(=hcVa-!uG~8K}>K}R9yZ!7|/UmB<	5s)Wtn8j?k!-5<*F.-~=b,_VGXMOXh~qkQ!d)48^Z8QF+`mpN&}q(d.6_	DM!M0qD_wh@Uy$r' 9J{LOH/CO_V%IiU5oi&T] 9WZ<QxuOf@ym+C*+Z:yeR'-OzaQW_oFIcT1}l!xF&Wr5MAh73-M&0bwMb{L PJw];D$qWlYHL+AQc3u}GTAq%z~Iz`P}UW,d0WU6bJrMU3+fFX7!@at[DcVr8;DK]	rh<$;^sEba#K[s FWf5 C*%0C=<'l=}K'o~1o^rY@Qp	HO*X+bW3hqW^/R#8~(4p6j(h*FUn*McVnwX1_<P9QWnW^KRFi ,T{ew)#UKz~Yb|b(2}zXPv=Yu6#2xk-zr1s?uq(Jov!c'~BW'6{xbODO*ITkFI:sM:i0IBWUq#WV#WH+`@S(,C:tGd{E>e,is~e5_O'c+TK<OGUFx&NqcivOAirPfKcNljp@<) U)|I<A_z;	LTy%!/8aA}Fk9f8p-Vn	K;X6hT(d&BW,J>qE1j}''eVZUDg*ud.X!Zh,Mdh=^?)MIIN,U0zu,/><R(:M*@$g]BkQIJJ#c8	R.5c8v]!;Y? p'vAL+C@EMzG1VZ!pb)@>CbYe#F;oekrf*>romUC?AF=[DEc(q`&e]Rz55Vo{T<^w6_dkm$RT,~_y si>Gm	c-Z(%IALX'6aoj}Iq|>F~)e	:=PzhFGaOrFm#*m8KK.7W5=9Or1'C(#	mLZM8b~!{E>A}YmU55^>u,MZ5-T1SVjP(?sv#NXJR*i@']zri}!O'5+$HI7lUfw'01DJ#7?G7	B%<-!;|czCUG?0leG.VFpP]'GiHny,Im,~j@)R#/czL<p]{##US<e]^uw{QNTB0rvuj/g% 8J|MU+9kjS'!4r#c6bG4Di-	#YNQxIz*8qPtHZ9}!TWi%wR;mE/@O^:?kaC`A(uVN;D+N2_L/XD|D8KSIYn%oEoO$7Jk#IcUY0LF*Es&;4P6<I/T}' 2z$goL&ZB|Qh(ltH[4Np'o:`o+g>h[B>[W6B&tIy:`r7[26Scm[ fp%1dDer	s_Ys;q20q7>X(zN*.,6#Ta+f@=rjSJ(qCfab}aw,N[w8)%KrL2kw2{u_Q#fab#BpAO;6GBk@q8G!S43pYIQ!d8]] 7a*#6:4uKC& '^]b$1Z<$TU8Z{+FJ[,7e8VmjxxTK' Do~sVQSg$HL>a&HzRhAZU[IfS/V*d4rRp`;vfm|A>%kD)@R(=h01mI>Yu}e1+KZz5t5E=JG}pT1o6tQDA!JN3~7HbKb=%HYjHd.thxwfIY_}k;}-S]gJ9Ht8A9q^T/|OUR{2%FkqK(OjGcQP#Ru{1=Z?GKn!B)j1FL.Aoq	 RH(9KimT}yIa7HH|0n^hyVJF>&fy,$L6EZJ_Ed*=YWk(bX,;|dVN+D*-wqYG.:[[.5'n7lTT76~kX	AZ&P YiHoL	SA{)>.~'7y-J	{4j?6X|Tv~M{Nr_I@(yuy%[Pz5l/T3!JSt|:+.^x2jq%L.{*gnN!TUy'Yy:Rh:/7:WHNAU9U_D7'&Vwmi+}R~I{%-8schn6Cx>J$/Z TXuM]ztnX0^q+MkAOnu@g)O@NO|2bP;|uN",97603),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={8351,1,0,108,1,8349,0,1,0,7601,8350,8351,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21075,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20666,0,1,0,349,21028,21075,0,1,0,1,1,0,10},Jets={29933,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,29933,0,1,0,1,1,0,10},Solara={18404,1,0,108,1,6822,0,1,0,638,7482,9767,0,1,0,457,10229,17084,0,1,0,109,17206,18404,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7173,0,1,0,1912,7221,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,820,0,1,0,312,1101,2327,0,1,0,311,2664,3572,0,1,0,386,3867,4007,0,1,0,83,4091,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,35339,0,1,0,275,35587,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={37891,1,0,108,1,2521,0,1,0,1895,2896,2964,0,1,0,582,3368,4014,0,1,0,178,4199,4288,0,1,0,111,4382,5421,0,1,0,283,5448,5736,0,1,0,393,6078,6113,0,1,0,247,6366,6534,0,1,0,89,6574,6581,0,1,0,466,6950,7127,0,1,0,118,7227,7234,0,1,0,117,7350,7897,0,1,0,431,8310,8482,0,1,0,87,8483,13622,0,1,0,348,13964,14237,0,1,0,175,14418,14684,0,1,0,163,14829,16662,0,1,0,443,17111,17443,0,1,0,117,17579,18006,0,1,0,153,18148,18242,0,1,0,61,18316,18896,0,1,0,165,19070,20401,0,1,0,545,20672,20787,0,1,0,629,21054,21333,0,1,0,342,21680,21761,0,1,0,871,22610,26059,0,1,0,454,26503,28714,0,1,0,490,29124,32375,0,1,0,383,32771,33947,0,1,0,264,34192,34301,0,1,0,276,34569,36843,0,1,0,503,37306,37891,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89625,1,0,108,1,89625,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,32660,0,1,0,419,32863,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71991,1,0,108,1,11802,0,1,0,1375,12136,45341,0,1,0,48,45402,57734,0,1,0,64,57811,63725,0,1,0,96,63834,71991,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24622,1,0,108,1,14892,0,1,0,188,15105,24622,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={102904,1,0,108,1,96876,0,1,0,64,96953,102904,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",7720},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",22198},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",2031},{"Uptown",1211},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",964},{"Burglar",11498},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",538},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",1702},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",152932}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R171"versionTag.Parent=hud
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
guard("stoops172",function() 
local V=Vector3.new local X=R.origin local St=module("Stoops")local Bu=module("Burglar")local S=H.atelier.stoops local B=H.atelier.burglar local K=G.stoops local KB=G.burglar assert(S and K and B and KB,"no module")local L=St.list(R)local Ro=module("Rooms")
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")local t0=os.clock()while not(shelf:FindFirstChild("room_town_r")and shelf:FindFirstChild("room_town_s")and shelf:FindFirstChild("crate_art")and shelf:FindFirstChild("r172_town_s")and shelf:FindFirstChild("r172_far"))and os.clock()-t0<110 do wait_(.5)end
report("STOOPS172 models",shelf:FindFirstChild("room_town_r")~=nil,shelf:FindFirstChild("r172_town_r")~=nil,shelf:FindFirstChild("r172_far")~=nil)local e_,w_=0,0 for i,h in ipairs(L)do if h.west then w_+=1 else e_+=1 end assert(h.id==#R.hills.HOUSES+i and h.data.marks.door and G.hills.houses[h.id]and G.hills.houses[h.id].h.title==h.title and B.h[h.id].h.title==h.title)end report("STOOPS172 houses: east",e_,"west",w_)assert(e_==6 and w_==7)
for _,h in ipairs(L)do report("STOOPS172 house",h.id,h.title,math.floor(h.x),math.floor(h.z),"turn",h.turn)end
player:SetAttribute("Wanted",0)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)player:SetAttribute("NoCar",false)G.limbo=false street.menu=false if G.story then G.story.shown=true end
local ground=workspace:FindFirstChild("NYDUptownGround")assert(ground,"no solid houses")local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={ground}
local W=St.wires(R)local bad=0 for i,w in ipairs(W)do local last for k=0,20 do local p=St.point(w,k/20)+V(X,-5.4,0)if last then local h=workspace:Raycast(last,p-last,rp)if h and k>1 and k<20 then bad+=1 report("STOOPS172 wire hits",i,w.from.title,w.to.title,k,tostring(h.Position-V(X,0,0)))end end last=p end
for _,q in ipairs({w.a,w.b})do local h=workspace:Raycast(V(X+q.X,80,q.Z),V(0,-70,0),rp)if not h or math.abs(h.Position.Y-St.TOP)>2.2 then bad+=1 report("STOOPS172 a pole in the air",i,q.X,q.Z,h and h.Position.Y)end end end report("STOOPS172 wires",#W,"bad",bad)assert(bad==0 and#W>=14)
for _,a in ipairs(L)do if a.west then local row={}for _,b in ipairs(L)do if b.west then row[#row+1]=St.hops(R,a,b)end end report("STOOPS172 hops",a.title,table.concat(row," "))for _,n in ipairs(row)do assert(n<9,"a roof without wires")end end end
local function go(h,x,y,z)local cf=St.place(X,h)local p=(cf*CFrame.new(x,y,z)).Position player.Character:PivotTo(CFrame.new(p+V(0,3,0)))camera.CFrame=CFrame.new(p+V(0,6,0))return p end
local east,west for _,h in ipairs(L)do if h.west then west=west or h else east=east or h end end local ch=onFoot((St.place(X,east)*CFrame.new(5.4,4,26)).Position)local hrp=ch.HumanoidRootPart G.limbo=false go(east,5.4,0,26)local e=G.hills.houses[east.id]for _=1,60 do live_(.1)if e.m and KB.near==e then break end end
report("STOOPS172 at the door: leaf",e.m~=nil,"prompt",KB.door.Enabled,KB.door.ObjectText)assert(e.m and KB.near==e and KB.door.Enabled)
S.look=function()end B.pick(me,east.id)assert(B.try[me],"no lock")B.try[me].t-=5 B.result(me,true)assert(B.h[east.id].st=="open")for _=1,80 do live_(.1)if KB.rooms[east.id]and(e.swing or 0)>1.4 then break end end local r=KB.rooms[east.id]assert(r,"no rooms")live_(.5)
local n=0 for i in pairs(r.items)do n+=1 end report("STOOPS172 open: door",string.format("%.1f",e.swing),"things",n,"solids",#r.m:GetChildren())assert(n>=7)
local fp=RaycastParams.new()fp.FilterType=Enum.RaycastFilterType.Exclude fp.RespectCanCollide=true fp.FilterDescendantsInstances={ch}local cf=St.place(X,east)local function fl(x,y,z)local h=workspace:Raycast((cf*CFrame.new(x,y,z)).Position,V(0,-20,0),fp)return h and h.Position.Y-cf.Y or -99 end
local way={}for z=22,-22,-2 do way[#way+1]=string.format("%.1f",fl(4,8,z))end report("STOOPS172 the hall",table.concat(way," "))way={}for z=10,-14,-2 do way[#way+1]=string.format("%.1f",fl(7.5,22,z))end report("STOOPS172 the stairs",table.concat(way," "))way={}for z=16,-22,-3 do way[#way+1]=string.format("%.1f",fl(4,20,z))end report("STOOPS172 upstairs",table.concat(way," "))
assert(math.abs(fl(4,8,0)-1.2)<.1 and math.abs(fl(4,20,0)-13.6)<.1 and math.abs(fl(-5,8,14)-1.2)<2.6)
go(east,4.6,1.2,10)live_(.4)assert(KB.inside and KB.inside.e==e and G.inHouse,"not inside")local pr=H.profile[me]
for i,q in ipairs(Bu.LOOT.town)do local at=Bu.spot(Ro,east,q)local ok for a=0,15 do local x,z=at.X+math.cos(a*math.pi/8)*4.6,at.Z+math.sin(a*math.pi/8)*4.6 local y=fl(x,at.Y+2.4,z)local base=at.Y>13 and 13.6 or 1.2 if math.abs(y-base)<.2 and math.abs(x)<9 and z<17 and z>-23 then local o=(cf*CFrame.new(x,base+3.4,z)).Position local d=(cf*CFrame.new(at)).Position-o local h=workspace:Raycast(o,d*.86,fp)if not h then ok=true end end end report("STOOPS172 thing",i,q.name,"free",ok)assert(ok,"cannot be reached: "..q.name)end
local function take(i)local at=Bu.spot(Ro,east,Bu.LOOT.town[i])go(east,at.X,at.Y>13 and 13.6 or 1.2,at.Z)return B.take(me,i)end
go(east,Bu.spot(Ro,east,Bu.LOOT.town[1]).X,1.2,Bu.spot(Ro,east,Bu.LOOT.town[1]).Z)assert(not B.take(me,1),"taken through the ceiling")assert(take(1)and take(2)and take(3)and take(4))live_(.3)assert(not take(5),"a fifth in the bag")local bag=B.loot[me]report("STOOPS172 bag",#bag.items,bag.sum)assert(take(8),"the picture stays")assert(bag.hand and bag.what and bag.what.kind=="art"and ch:FindFirstChild("BurglarSafe"),"no picture in his arms")live_(.4)assert(r.items[8]==nil)
go(east,5.4,0,30)index=pick("gclass_v3")if not index then index=1 end H.carAt=H.carAt live_(.2)assert(B.h[east.id].st=="open")
S.look=nil local S2=S local now=100 do local gx,gz,dx,dz=St.guard(1,now)local a=St.seen(gx,gz,dx,dz,gx+dx*20,gz+dz*20)local b=St.seen(gx,gz,dx,dz,gx-dx*20,gz-dz*20)assert(a and not b)end
local walked=0 for i=1,#St.WATCH do local px,pz for t=0,90,.5 do local gx,gz=St.guard(i,t)if px then local d=((gx-px)^2+(gz-pz)^2)^.5 walked=math.max(walked,d)end px,pz=gx,gz local h=workspace:Raycast(V(X+gx,6,gz),V(0,-5.4,0),rp)assert(not h,"the watch walks through a house")end end report("STOOPS172 the watch: longest step in half a second",string.format("%.1f",walked))assert(walked<St.PACE*.5+.1)
_G.STOOPS_LOOK=true B.drop(me,"test")B.close(B.h[east.id],workspace:GetServerTimeNow())live_(.5)
go(west,55,0,10)e=G.hills.houses[west.id]for _=1,60 do live_(.1)if e.m then break end end assert(e.m and e.hatch and e.loft and e.m:FindFirstChild("Ladder"),"no roof things")K.climb(e)for _=1,400 do frames(1,1/30)if not K.up then break end end live_(.2)local on=(St.place(X,west):Inverse()*hrp.CFrame).Position report("STOOPS172 on the roof",string.format("%.1f %.1f %.1f",on.X,on.Y,on.Z))assert(on.Y>50 and on.X<49.5)
local hm=west.data.marks.hatch go(west,hm[1],hm[2]-2,hm[3]+4)for _=1,20 do live_(.1)end B.pick(me,west.id,"hatch")assert(B.try[me]and B.try[me].via=="hatch","the hatch does not open")B.try[me].t-=5 assert(B.result(me,true))live_(.3)on=(St.place(X,west):Inverse()*hrp.CFrame).Position report("STOOPS172 through the hatch",string.format("%.1f %.1f %.1f",on.X,on.Y,on.Z),"alarm off",B.h[west.id].quiet)assert(on.Y<20 and on.Y>13 and B.h[west.id].quiet)for _=1,60 do live_(.1)if KB.inside then break end end assert(KB.inside,"not inside")for _=1,12 do live_(.1)end
go(west,4.1,13.6,6.4)assert(S.up(me,west.id),"cannot get out")on=(St.place(X,west):Inverse()*hrp.CFrame).Position assert(on.Y>50)live_(.3)assert(S.down(me,west.id))B.close(B.h[west.id],workspace:GetServerTimeNow())
for i,w in ipairs(W)do local d=St.way(w,0)player.Character:PivotTo(CFrame.new(V(X,3,0)+w.a-d*2))camera.CFrame=CFrame.new(V(X,8,0)+w.a)assert(K.ride(i),"does not start "..i)local f,low=0,99 while K.riding and f<900 do frames(1,1/30)f+=1 low=math.min(low,hrp.Position.Y)end local h=workspace:Raycast(hrp.Position,V(0,-12,0),rp)if i<5 or not h then report("STOOPS172 ride",i,w.to.title,string.format("%.1f s",f/30),"lowest",math.floor(low),"roof below",h and string.format("%.1f",hrp.Position.Y-h.Position.Y))end assert(not K.riding and h and hrp.Position.Y-h.Position.Y<9,"lands beside the roof "..i)assert(ch.Humanoid.PlatformStand==false)end
pr.cash=0 local cash=0 local lm=St.mark(X,west,"loft")player.Character:PivotTo(CFrame.new(lm+V(0,1,3)))local J=S.take(me)assert(J and J.row==0,"no letter")live_(.3)assert(K.job and K.gui.Enabled,"no clock")local sum=0 for i=1,8 do J=S.jobs[me]local pay=St.pay(J.n,J.row)player.Character:PivotTo(CFrame.new(St.mark(X,J.to,"loft")+V(0,1,3)))S.post(workspace:GetServerTimeNow())sum+=pay if i<8 then live_(.1)end end report("STOOPS172 eight letters",sum,"paid with the crown",pr.cash,"king",S.crowned[me]~=nil)assert(pr.cash==sum+4000)S.post(S.jobs[me].till+2)assert(not S.jobs[me])live_(.3)assert(not K.job and not K.gui.Enabled)
report("STOOPS172 errors",K.errors,K.last)assert(K.errors==0)report("STOOPS172 PASS")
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
-- 1798777732
