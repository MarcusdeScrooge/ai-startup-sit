local PART={start=true,park153=true,hills107=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("_NS6TMg<Du6tc~Q	?()PZr(DDYHV.4|ul>A5-e3@7voO8jjsz9og%m`g[ZAx*	n8#^?cjl_M%h^BaE$yRb.c%;	<E%|TI1sq}@M*!Kx>7C1itDk#Zp!]52fd&L%91+DdTz!II_kcqV1K#b'~<?/Td6+f!c}[bKggKVZ E3}]XK&	lP$0/,@aY!_%tKm:qr=E!bz}.D_At?6^Z66rwIc:mBK%|L m|m7h5Ak]SkRDPP&7jN2~J@Becn	rykiB<b(%,ku5e$T!k?LhF[~cH>u'K4#0&ATF${X0<tFk%lYI.M~sSoE*Cv/|P$P}=h>~VgXVza;tU-<`b:N)kG4%1Y0k*3|%pF7.=zh!ifO#zt{}b}5Nc& BdPMn RZn1^!4T/J>Gp/tX{P4ri^G]dtOPlL}TR}M!/ftk);w]w1Ek1Ay~Ts_s}~D,f;=0_Dn*9CNkHF`Vo}~ldr<n30 't:`Sx@)v8}H9|$v?MHs>UN]B9;^DmRt^y$F.&x[DlV/45S4'}FKl__($@$GO:Ue2})Rw}>8.2+W)MWHY['ids!yT]>:%K=Q:5PXh~+=p>cN!? G[ung1%2MEC`AJ#UBtmh3BdLuuAI,04-#(	q`qCN{.cTRt{EQBbZM22zB_:r;CCF(M+3>MK3	V@DX-]j+Y]GM([L$pU(8egd{#X1.+WK(]x	N]!.yel_6At$15W51ChWdO)s4t`q=!bW'O	-Zl.b`Gi3IEi1Ub;o,X!>.[259;D7(gCM9V3t:XH68a@0k/#tcB+)@&V`n]$%D)CQYhZ#W)OF;b1r@['>>l.=P k0;i7TN9Mtb!]ayHO@@OQlSpZCNBg+8TL/^x.ddPs w9Hy2zr{>70,.:3	YLU(?	 m5|:xV%dkMzK	fDCVF4Z10MEFy{>0@EuN {@6KVB{bt)}]A[meTKFZ*o?6L_QJ`+iI/ucIwLT}%N^5Q8CS/2]z<;<zTxz{T@Xr	IcLdn;<i6|P4mA:I:;EtrNHK+I5:bp;UW^u*h)H:I.#cJKmNpO|bY:2^B2!W3vRzW7' k8~US	k.;9ixnJhFcAa{9z/YkwAeUDiZ(aaCx=#]5Qm>2=B	$I6ZK@w[s4[E^t|vE].UH6IZ(?nv*Wnx&j'8&Z'c6^ZJUSr$7u:fR;zoW@g`:h1]BNP!uG~3r]('K^2nV^Rju{4~ehwAK3zD-)yZIr@QZ`aVy%.:G}6$^w@>ts'UeK4XC:Uo/r]>GCY%dbXVwy#{jRN,fGT2,TW0=`<dNT!cLno|<Z|`9ZRC^dBA.t<3&/HCf{)n=WI/Lo<h:M4?XDf6[aKX5/)6Fo94<Rv{y#sc]=oz-VO`yduI*IC[[rT9BujD~bY@8VuV>W=-y+}T,81Jda,[47k$7'p(!}_]+F(, u.(h`,e%&y<R+o<eR ^SOK}tC]pMX.`maaHa#E~J@>8Beo..T*e=qFV-CODnUtt61)AEUWX{@50;m0u:LZJk5ARFpJ4uOA>8UAym/oRFUJ*u?|tTI)bZ<	+Qn3_kTfij<rP0_V8S:e6u?!0j6xi0Tsmw!Zkl KCdd['(WaL,?mP6_ =dr8O`$K5]))0v/$0]g7[y$)#Phv8nK{0d5='x$A+m]S:	C*XjB=GLcEg11RKs/0^,Hn-v~M`'g5o2?.RDl*Zb}5zQ5;0@1~LT !W>(4D<	G-%4<W/&sar(Ii!$@[K!F$/Y:U.O9+6./=p}CvlIIb'Ui]*6bIQ7a!Bc>1rs|HGd(kWA~.u e81j(EpHFrRG'`f[^[kj3&JK0+1-~iGu>d@C0IV))CcCr#W)Hrx;O[1JrVn(2[N/vCj4lD]i6Y`3_xsMHKiMbVkI%c+DU[-X+?}7!a_#Hz37qz_$>.]vd:0is'%KVO`=s7=bU8a].)Ci53g#VzG$go*:UtRE$oHk/;m5EhSxoJY|!2SjwAL`vwMm>V*C>LL5R?Uku%qF=:xd]UOU0+4/^j@cja^)U#9/fbZh(jpu-X#~bI6LO>qIBxv&eg77g)Cmyb}'.XUVu`y5E@	CtFeX0,jbsEUwKTH7wWcqGjaK>1hqKhy	~e,s&1DN:s+d7n <B$KhShi=[W	vKJi6/w)QVL]p<qbR}xsoe;Z[L,[	1(wb{lV=?ZT	9%}DM_Ynk8M	 !,{FA@	MwH7P+nI}93dYHsD=rbnD26WVapm 3{#	0.F0f:sd^1|]3?REp gu2I15 DBb(K_y%GC ]`[z|E=OFo5D-SKIw:3Cb5q;MqzVW]jPe+B)$Yb<Z#e7sH7dW##s|d:Qv15@/WI''{a9h.RADb7)7Yn/^,D AZB@i@IBE0iDJ97/826;qS*SzJHPE&;vj.])I_ZRULGkdwt+!0zR.%{{Si|Jggz>Beep.v/{|~_-K&9%d2$2=Uj66jxK)&7%<yWGu%aMC71g7	%>-4jJ`3@tXKbp0si#cLq:`	/KgZkZxS0Rkj)[C.p]~hyb=*dhYaYM/V?An_Zua$fHO|tr)h]<p`9}[gqUWBttCkJ~/<4GVm>NH{:W4j`:N8/+r?N^K8qaqUe+ES#O=rAhK[|@ )8$Zm.<^.LIEIAv21xrF%kT8npk'; 0i/<#Z('fd7R&4ijAWM(3L[K@ibLG<?k -''K<-/EEyMF+aJ/khJVVxEX`)qd<+{7Y2Ot}fj5.NS'H&Y 5Oe&:ih}Dp(rvZZ1)_x(cDm#Pm_M<?|&O,9O{nzvb#s,Vtd>6V<d#_#s(6jJ?1RL3CFup1R+.:'(',)(F h$z1uM08)Q8^{cNBvNu##Nt$iw=F *		nhP6$3MnszE<iH?(9at,T6Ut.)	K.E489g,%YeX'X3M/L&v$lCsp{.F$Z8}Gx{Yf][Ir=	U)+ihiaxm^qlaiRt/L/uBBLTK	?MG[mm!kSBAO#^{yOR5, 1ic/'G`br+]1iq@ExjK&!X jZB6&gA+W	J1xOLw(M;zA	^q}0C:g /r$O(1j65%5cV?Nj.3lV,mu9tM]N/N/M7Oo[;q5#c6[.Vjq<NH@M__}1:80)|Q 1 HA5G,6i9B5uoTX[<KZK%0sQedb	b[P96t+^]GTRfo`S}iV.	&aJCwHzdJb@vyS=TNZ4;CYi5,tXcuH;h<wa9A~>%` F0f^g:1OF>P~_zjS@0ZuKesT3K~a1=@Y~1G)FRe.oZ]b`z -yrN'xd$}V'a{-@OVOIz=y+a*&3[ )Ihb;%^5BNI4/;-%C@m	/:52gN(#MRv5$uhEQYM>I./Lr0<a&z@ic8`&:n2yS1	d3d)>rB%V2K	/XHmF#%H;fmb.eNc[/^=kqV86_&=(.-k1!4nl4S2P`D~wV sGoK_s$H&ipKvLE6^b]A.1NZ#zQS;F-wC/8RdQNqNsP?D=cRT4_**v%m`QiSUf!l$.8wK:uht7By'Rd(8TJGE[%NWue6qli]SP19:=rB> ^t*@fDo1*bZ64U7@7kyukjef5CC-ag|~*-|Il#/LN=x9w}4%/_/5[gQ3{!-1i+	mnaDFuk/'Hf[_cY  h<DJ;.Me7^#+aG3+;f?cMuaJNJY`X;x=P_n]%W}Qh!Mp0Wuwe=P3v#9S2Ho>adQbQwIJ3XXNGjQT%98}aB]<eL#C=UXG~F?Z&Ndu [OyU+}E%uqcL51tbuHkw#Ax&)XX%Af{2D3=Rx)Wd.1`f( UV	3Ln9g8rd1uuS;ok!3|4,JZNH3%o!,+sz=pPBKb{```1G	g)0]ZcD%KE:k7	L>ch'N(lE3JLP`i._)O&#0	AX6B`P~^s%U7C]W=YO*hXu#Id]m@KymiSS8cHl+])kNOT5,#t)hel<V5y2;?0gtW?TYThy%Jt8nC+CJ}Y!bh;+6s7HK@mlY@cfe*C J^)7=hX%qZZ)xA}v4nI	KG$ )h^w5EHNm|W&8oWPd:v}	WP-2i.+f=pWn)u	GTRB!r/Ld!052kz1Rbl^o!m`- fL-GS'8ZVT-RJI[j[nx/WCf$t.W-2_^wQZc!qAw3wL/d5KANwqmc yiU5JRAFqn=t)6dfNe$h8ei y/knV0gEl?V^]f|XUfq,'8i+%`,(ppe5o#A3a[QjpogtZp-rL! 0`X^9C::`/feS|4#n9G1=k3KK&5?.Sj ^OAS_=;`z+M,&h|T*C@;G^6U$c;;R	dKj5Gb89yUNNwtU9E-te[I]j31IhDyRoIa5+dA4T%+by|SMMn?z	P-}DCI@t&K[2(82&zfJ9OC[7=#y9,{}/RS0>>uhX8^VE,A[bknLSBg$l#&C@NG,P:9-cctY1'J=XzrU3#9A.r;x`VLDP	LKuc#CJ-'Ky4s(.3fb}!?1!)aKvg	Y'6mSF5S)_M/*]?Yd_r7{.Ah=%ulHZ|2K4;S-I~Mr 82/)4BR;nyE=Pe]4J]H	Tn4YXth?+Cengv	JKn5;VrM_$ds8aL$1%I,6a^QG3rV/&a(e$Q$/&wnl^[_0y<OrAg>&envj	I:HOb#KGA&{L$D:CqAV$8@gy9L7a&K<?+w'[{X:IUo2eq6`A;TM$i93WkxpzWc[ON:DrRWXKA{H5C&2,Z|w/>!'!K4>Anarb]#=|w0MhZa5o#s<![w<l]^~d?AxEAo%5#UB9<D4]|cI76Z;e`f[k@tImT6@*f6ZN C<%{}N#&EzT,o7M2	M(<8I3D/,ch#k	5:Rf	:Y$Wp}-X)zhrq_Ma]T-lJwajJvsJ.zX6k}Y4o2ZpKQe6:Op4NcYCV=U	YpbB*(iiWGbWVl)YY,v@axijr^R%( k>,}b?~*';M-0w8)IEKsS 0roGF{{KI2s!9cMzOd0)UloV66:  ;eXq'K<'&_*DEl!GpQqWBB	(9t HK$>'5vd- GZ`EgIM-}!b%EPI8q2D#f=:`A>knHpXsbtlG6cNslO36R[q]RW$?>sY$DN!tdEH^p~1kXPm.Z?6D%$!RbX|OQ@o	5EpR2m#s2 d:VD/.JkM5Cfuky/h<+8CeW$?%]p?v;DySR	|;#<F?	cm	$Jna=o{7eDh4s6bp-gqT?'UWcQVTg&:{i2+`GPiOBNHw[8uJ,-	qv/Q8ee4]m:2/V^CFyar<X:D?0Q7T!I~Tz2{BcJH;z61Ks|;6gz?~t#rQ>=T8iP&KCZYy<GI,k6U;=.ML^h)a4r&/IBp+ipG9_o{E3^=<'O *X[5^qL,?hloP]g0]<FVHvz|1>;.hcN]!sbcm_*(0HzuIC@j:04^Vn+f`.K%S7&QE*iZARLZtT fzSIo0'en*.d&el-#@:hjRNN^?Y	A5g%kKBD[_`cYu;2EAg	rxLB[RM|h7EOZF_6Oe)@*:jQxQD]UJlMgL[MtZ3RSOJ[0S`0|w64=U	!7?d|~cIL;I52xOKgkAFF)rq-7xWp~J4Eue+c(|Ae4R@bP9 <cg^g S0zMf#6|Mq|;---PLK-eRPRX&5`+4Dpl(54[y<Q%(t8~'aeX-w>j5^!%Bh#]l0H ^` 4(lQV#)#(^~dl	BN2s[XXeFjP$Jf&[?8b+a~D#>DDn!^Z5ETaieeX'An,U%)LXhAeEZG0K`Q,(W?r8 YF+&^xI6wNN[MHo1|Fj	56|E|k[+25>S#+0T+]Kwn=>?Ge#DDb^?`^h2B1-/U*RUi(PufBA`,0:8dG-wa)0R'=Gwd/G&,889#=}X|X9%Uh#9X//56rZihXO>9g*aiUJr_zv70I$:LX+#93$o?e9kAX* 2yXL'&/[ Ud^}G#U*>W?Q 7eU^XQE~7Z[hZxn,:Bo|&N Q9}AzR<C`7dZMVRRJrKC.?#'s,.q-/l%XS'8/ev|o21fSD{h+DbI:sNH(;?PE**VN8vaL@b/bM&jG7a#9Bd%AX]_6]'18UXQyM>mKwma)6:Fayb+M@k!,9Fgk[1PM4UVY^GG|A=RB/<(bRUTtcj.XaH8VG=w#lXx]exX1	8ErxkH[wSTcBFyU[_ uY2%%gSVwA<t,[3HM7TALY:7B9oe-.GIi^VTr3/`AI0p$FLw*pex>0ib?HaD2/KU}:35#BVyQlDP_IsZ^,.BZXdv'LlEgJ$nB+G>V*,y*/Q]c{.'*$)dg;21gi0$[,4%gBc'ck	#*:u-E`Nh:h3H[r9{!A/yOYEY'!$#3qW'H/?+_yMX8D@JPJOgH^Qge{Y&OlR->8LqeCelBx5_9bX{(vVLR?w*M@ZblYwo/y	n#X$#DZ1 W4'}=e> R?+XteF/` j(Y7NO7DHvLV/mXb'l!>$~KUy12GnzI<(XA&Ob5@VoCZ-W[<c*T?a5.8G&EiN=c_oYp)Nj8Mlniw+dh7*,T<D!ImOG*FjIWw7TS d*Q x'o;AQR#gDdEc8 _0BY?<+_/D)/^W4P/Tl;4q4^r$A#B?L[?eU0}T1K>a@>4ia>mo3Y3^?GSlH7*|Xd0(S3Hzz6NU T}>jH@?Bc>ls#%5m6tX{qH#S{Q:Zh{YD-0:l=}O+MK&BctaMWqG7-8pc!#,{y?:yZi[R;vN6S![#6=o@dmQXt8(um08rR`WS*Tgd)`eNCbX{gN.1iX.E`/sLoWYM4f?Qi`jLSEg2+h3l{I5R:1P<:k;JG`H7cR~CHQBk<F}	4F`$tB,b{[TcPYCQ# d^z9d	& M aP9~)(tb#K)u}/kGWm^B[<B,GBK`0:mG%jJ]XA(*6	!tFSLXK:X/~+6ZGmd.;_>Vb'ZoI!g|MAeHp/wSPGay'ELbUgwRZDyP]?#~G#f}_>?N-iC7%L^]&ug7 MSoP~X&#t-:+88D	?}b|Cq(#P/.(4xaHV>DSJCWG+C>:JO:HrTVuO1Dt)mJ~u*b!A(g57fF3g0zBbFi^=~P@Hv=&yEtVczTc(2Z7#tH!Hp]f4VT)#9hj*2uW=;{|S~NT*5V]]g>C]	cnQ6mv@'=kELA#{T[( v{cVqOcS,Qc(0(@lr+]4qZ	2!SG2]y@C6KcC.DO5?vlt/yzGVlMGsm+8FLvYl($Z5DTyG]'7xG,jT!J3;3GwT<RT1OO,JLi4X?:pF!Mz[|k7xyUTwq!.e^4rw$L4DZ=	GBOYCaG'IbUSoE#!C3->8;$abH>YjDIt?E^lH`mId3.n2$^?@E,s#sFs22>mOuSq^dyK[>[0X8_JW$<){+H:=7be=QVVp+(lQ80	SLZ.EC`Sg13K*6I/qGH.[1wb3bO:7i]9a&T4	!ox	I@&]znL^	hH-pZC(VhV|cs3l<|@-$hXJL4uMWDFCJ5^'_uB	'Cr6I|$4U	 1t8L=Tkp<#n?VaCG_*.s?Q~DD	mSkjRXkAcf'13[2Btz/5dN%8H_LccXxNlBI..$}.;FE;NcnDBg%G }5OD!j:nnFLN$` N/rQ,2!@SJ=XFS,Ko0S6~_u }RbZO?[yktcT$5Swh`F>[Dr&!Zg<0q0'>3$ByD~JoNY%M}IvCHIeEBC38A++'v#eVp=>=qSfkd	1g::2T_a|UCbBE#(kQXG	F@S:rU)1KN+TGG8U7`'V=%7+<v(kj=q,?kg]-#tCwY3*F%L[C@,u`9p=QhjsV+x[9=>3M<LBjFhPx*	U{*|V[	`sNF|oKN{$y'+h!1aJd.t^o(hF,D3<H,zx4D N;?yXNVaHP	==Vi[[&'0-.#q7_5..iq(al{b	l$ss3rKr8%?]rFMVQflt|U'-i5|/a]~JR-CvHzy=+]UdKDz1@b0,uZ[7?`tIZ^:eJb)+?k#x%.,?Xn?'@.;6]:nTp<#VJpf1rq;X0?Cl},)S-%Ua&^hDGJ`|LVR,$xc$*/b!Db^^UZxDfB5f=pfr([8~p8K1iz?%9-y'4-Pe >`XfHN:=`M|6?Gi,i~P5i_k'4U_m#4#__LUCY bn<gX}II^BEtb5	;/E[_&nAB+.H?Iv[?9yzS}R{ch3<9u5THRJ!;%-a-f=q)9G:mv}BhI_X#?6IALIh(,am&Ska%huEWv6{j0Sl9?!S,+@O`C+BR{2m`yI7k6ClxW6t1C(>XCx+)@3taaY-,F%$(%_$EQIZpOrR,)zgxaah>sPbF5Fx}1N$[2J8<hI`(rA_ LrE/8N98zF=@+Ng{bQf f5%IQ0%?d/VF~`$#y0:P^?}Mwp` (MFg=(LT07e)X]EUqVdyW}JSw#1}(b9SByFmsitsf3^+2cGtc'J6@XP?:42$YB6_#M;{E,]	cBQ8WlL k_=qqTc*h>)VsHk[;Zv$l;7:WBxsu3Aczrd,~B$!'im4QHRWP`dXNTMk%	^1[[(P{9FKg;Crd>cgN/?8Qx$bKb<Rlhlta/-b>//K0>z^Wxd6QnI@B0tb^(?*l8.Y?$L5mWi!qM+~'Y}Zd#``qXx 2_Xp*G}QNFQH>+&-|?dYA:6rM^@ImZkeG$vOFaDPvq	20kH7B)M21ZGJ#Q61b_6@yi3seG]ra%?'Npg(~hg_V6h/<Xo:$^c[>,S:6	 tT_3ct}wJH3(E4l%3q?A.MF1:[+5bHwtlG|'rBz3m!}nq%<I0wYk@sCQV&!;UI^#D*}_9ZAEatS&aou}vBGb<5 m@$8=;t&Q`mrqUQ2?p_HZHXd,?^e{v2WTfGG3|+:~	KpU9 5_rg`0JMHjl0M}`u2 *kv49(!#3Logf}JiB{.3-Q{]8hD=l6P72B.:'[eRNWwplT*yLOzQ]<u	<{P1cD'PWGSb. )m&4)X$e}k (S@KrUQH2AK%5>=-7HR]3K!P^KfJ^(WM_^C&956Gf&B>Qo	2oO2%>pk:M7L+>.D`F/C``z&p)|+aF<4a0;}f!ZC(%i`xapkJ:_V>VcTE!3+ )4c,p)v8TnxQDn-K>;{Y{&eC'#)fRzB8N<:)1RQXm0)ZuG*tGR X5tcWt2):(hMCBt}&&ansE Z4y]67EU @:P<|cQ@XGM/dczS |Bd2=tSOsBG?|u0B?ADVRSwwD8Bm4Sg68:rJTsMz'Dz,k<&aE_4% 2jC2<B,2,V:7DY	fc$Tzb<m3-MV	,iLA]~6?L`^]=|N22T5tV-I;4x an !^0XD;oS/P9{ov(UUVkw:%|1XAOPv@)	^=6|>L)mmU%E _)	xW:'KI?9Te5!BB&w38c!	[o*HAk(B`8J~8&=7qQ!a38*#+sL_}/a=mf(<M$j!:BQ2!}t,dEoa_z_K);Jb0y#0Q-@'q8nZ8&u*z`d`*@v9jnM'> Ycr!EdwM&hFN6=dL*psaEz }8t8KbX7$<}kak`:4M'g(DrRG,@4&*	wr<?nQ,*roChhk.xN2(4Z(r{?j;ZDFiD>E}=:,<lR}uMs%]7@[XKTsUBawXNbwRwk>OZW*!u|;u`Br2k,>ngrN&(m31/nK /2U),ZOhiAM7;<c#c;?J`C*f`	qao-KI>	o]:Sv;22ZZ=ML=tmri:'lyvM.;U%Er[r`FYZk|	d[L#8z,s_a	 VU`r(GIA.WPz;NAZ%M<SoE]ao!Fm@272~JivvPprHd/YXsOhD`m(Jg`mP<dT,/)%Kxbxr*<rYs?N#(pf@V1d9DqOXsvdY/L dLZB@	ET-9.48g)8P1F'q%^FZS.a?8A:Q;5]TV]4b1]ik+yfP9NZ21O!8<;%#%>Ast+gy=C^Y!{*6,|w!Sco(Mr<FX/rfGJ+E/^Rs2N;MpB(v:+Z;	X23saKEVoOCO2?@;[6^E?zZTiA0FV+BXNB!s{]3?[> @.e.K.^58jW|,rwqm3$#Zq&UG!i;Nh@JZ	2)'-yPSc0=E!oj1aeah}/mGMc4Z. ?o*?6TU;D!H'EK1Zn3=}O]k$Y:fWDtI-WvdP5&#a?~T	scvL~(3'2')vbN&Vo02%!Cn7XOXc1egA/i7.OW;@YL-]PjL<:cTE>Y^'S9V#Q0O(F{k+])RF3 )	8<97TR(?Pz.9;;QHl9 MF/^1`/qsT_:U:O<}wyy*lDARY#Y OpT(PI&1'O	,{[?[U{yP)Yo9=<?4s2d|*-VgGM	1SeR=/LbmW(?lV` &f)Q,RHS>N*V=u*:)TUDGOv*dKln!Gje6qO64 )mp=[VJ$`}={TWKZAm6G.he!G/inXD }b[;.]ciC.Rjy}3:	uiI.Rem$'bY6TWb/i`/x<3	!8us[_'6s=$d->XN .!rJY+~/<cOd8R&|jcX>6FKt9.MDCVT~bzy/[DA?nG.d60H#/W4'U,sbK}Qs!1m=KA.`fuw/N E`!74w=7JxZ6PJym.2+@dp$+{4HV8X_;07JITU`2*u9!=in@@KXW&WDnxd<Tm<6901b)G'57tiNeZ%}~YPMI&~.vbNSHC@!.P0)XwSr3G|P?8q<$xc*,XW0FoE,S,$%~zf@e	t</)MKE+8R12}TJjG<N9=	;7X_KLnEsR45r^*@/2  mZ:FHZKZ	$?Y?=$Z:@=f]T*0;N&v<v&a1yBDLl`XZ$N'<?20JkZ=zZJxhT_V)e@6D`4XE2}bDnZ=4t3QzI]E)?=cOt_E?j#cXyFq2EgJWS%3lL=!N4l[M]BGKQ>0m!Mr nja*(mV#g~N%:i$)ip7Vxb[B<B#DXQ=)D*f-a^{z.:NOdGvx!QL5%r-&v$X|bdT2trA>+l0m$3K;W=GN3[sfN	 PK6P|p7~q&wy^owVl=$QP=Pz2 4Ba#<|Xd{S:pDd^A[!9:a=/A6xKxuI+Nt2'ZE-9uCdwMV.'SG3PHe}xf	+K	O*E]'ztQ0!.3?$cpRG'{h3nSgmm9'q7PoyKk_yk9$9VF>AJBHQfBQ$4]h%]m>@oi*4.#'R2rG<s(-G4&cYg]3Eb(3_/`824[j}=,Oj8!RZ;0KvO|HRSkT<*o6dU`zVp4t-?{&E#x80s93w8=?,hA-^EScNDe<R=*o]E#e	`WK6iYaHR};ZaLHns	T:O#>CM0**3ov'ajcn,mGaq!rVY.4K0_#/+x%`Y/&%;%uY9-9P,a$:9kOQGX6~ yr#j>8PT_$QQa.=W*MzgfN`		8q: E!GR&,4/d]5jWD;RETilOd>j&Er1lw/n!-h(Bv8}9L^j 	ZCq@rD6f=8gLsyn]BK*OfJXU2?mM`z	}VX 5V%RaIP>HS';6(E8O4O{-5_Y~q7JvQr'ZB9-7%RFjf'D?^_&D^W{iPECaz,BJsPzuxPJ%N#LO]VXJ]n&D2dv)bZ4LEG+9ztWFb!MU|[|!#%jobG	V^4Rd7p?M9aDw6l2%FK%}]9VrkE.y(3W=bau6nh5]61!}]?}Y:+{C#HmmVD_-kRta^cp,(vFN/U]3|KL.8TN^EYDb${$_=J->;#%4BCX[MYw>)II;Rq{h ZC^aG>ukx.[Dd~)^;Fw.)NvSJH(DzZU5@Ja4prUPi5#a3KEp->GbJy+'A59cS3AOC|Hl@AcdV|uvJ@46g(@Z- `#xXd!7hLBPu9GoDX@ndcOd_	*[9l:@5MfNoEPVI}tZ6L@g1+U3/.V/Hcz>>@(I%5q*z3jxtVvQ0o'A:bMpxZr}||Xa7Jz<5j2?>sHjNmAqz86Sf!xht6Doby.fN%i{0tf*TO@W2vmi%'6/p/if_	kPSVBUhH> <N+C9&{l#J]_X))yj	b:0RNvO#hl`P+A;tm`[e$Ya/^A(y*Q_POUpSXW;@,4:5@k}K6+VSf&zA22Y'-vUmA%va$X fKAdAoa{}U)i-eSf&4nC89&n*7*)VYL/z[31i}:W]D`4TSrU-4Sp6RaR9z)NCc]BN2y{o/l7_sSjJB,<WW4BZi*NUM&P/r0-F7b'E3.?(!$cW:hJA	sz< Uq;||)+Y!h=!2;	!1N2Vq>%l~)Pq`+o5Gll0mF	,!k5*9i~';SqR<?//:e4M1rIT-P*	C5q7~ v#cb*OJTb//p%kI+Ki/eM`/^1+iRZv.4/E?'?QR;*|=e6K:5^J5GA4&sO?;5WuV_:R=%#]S^B/pT;C%n2n6:=eJkJgsj.LVweOHAHXJS=GhX:JkPL2^G	avD]B&$7}r2%g	ZF0l<b%K,:G/8nuYaY =yYIZoP@Xy}SZ~jg3pc?)^bOa)q6x$|_Y	`J&du%nJF5PRMd|IV4^>8>H]Wo,YUHj-%*(C&;GMaN`?c>r[c!2cHYsjNT3$El7=?I)rN(E>M,4QVkcH(az&Oa`UIS/f)8k%}5,rSjTdGx?D9<sPVBx6A R$Ze-4i$?T&(X3PT{S#]PMJ-4>KDB0;;!x!sCU0n u?>ZA8%~x5;],?[0^%Q} Bp$&z|72Ywc_bqX0Js])P5T'jLbRO,q[?cZH+RHtJUm&$d5|{Eb.kC$p3y*7#Y 	$]hyj;PBYS,,S*]zm3%{w*(!t#<Vx#_HD.P9'0N+YFmcb^.AeX@	}:Q9/Hs/)k{Qc0oi<t	[M	-4dBGvaY}[NLTkpS*sBuow*jwqVVhK*Re]BcPB;`1,9`)WjqqWd6lxYA>R:iRdv&a666 5dQG$a3t~7NUhd,t_';s#7O]X>A73rUeYgf	7IT7*	gZ82Wc%4({$ }9vIoQdOCv'K@3i2KW- &(!Bf[uC0:#	@G=9kl_Dw.[h|_^y>[s')VN)HX+={@MFlXS9Eg*[DEoOO8,/2S};SP].I}1,Ov7j_GvBL!nuS-f7B# $Sie0'n=:3JQ3[@xr6Hx@9G%T$=RJ}*mpq:CCT[icEi*@. ZK47X,t *::GVr>oS3?s#ZcOd0f@h7Vp]U/ Z/G	AmNWkyQ),DOdgaOxj6O>dja8zd0B8aZp'a;v]	)v+b){2$c4Zoi:aJ&/is4l2N>	3MCfM;j,3X:3du6 :4P>019x-8{1&F!#XEo0T~,ui+uEIJ	}KOV)?C	``*]i_qwJ6S7aMuKYygxgW0i4cu:i_J @re~`%46iZ;wSFH w<g8c}Hl7p1#dE{%>Sxy#J#7y*>[	B`-E#Er5eO{! ?dE%dU=a2|4iq|-nA/f:jO>q*!*@*L[*/qL|td@U/x9z1/;c^w%S:S7j,h$&G~6xUm6</3-|!?W0?9H,ax(+G0HHDc/eYD:z&0G'Gj[sgEc+,A<fZF(YnXX,ew~Y^(g8.Yq*|[>YU{Hb%R s]9dTq^u|,pd)~]AaWBawGr^[b?8N'f1+*Xh;=dz_UYjK;aJwFwa9KFS)MAp(&}6;URh]/	1$Vk5V  KGxw|8]| s/uD6.Yer:qA/%	E#aI:GCq$r[q&+iI=Bf4G<BnR1*Bn/R:L-VsIb(@p3>=?_u.jdqXp>lB/9F)(h}t[*!>k5l)&lORa1TOoal/.*'EDa#A:!i5 HsKyT_p2@iMjO%o{w'k(U0dH<yR}f.#mY<<*p |a~9zE_;'y-=dX+3}!	%1aH4YFtm+AZH;s)9D>#7$%x*^&v%HPQ7BeCvO~O'B%zDKPTp	3@eWjlAvdS})8zPj.2e'~7G}o(HS>!N#Dy&wLs	$J9^$DEfkcDo7lMW 2*3'v5fTKPr0YqUx`GNh$EfY]U,9{6@WYbLE#b+JZ?MUTn!>6*WvXK7&*`CN{9EjDRP]6W-Q&xN+?rq~?rF1;tIsuUf:Fn0]dkQd4VhxP[&T&c||@;SvJE%=zvD K%~O'bPZ-y$nW?EHKmR8dy`;@dz.Gr>!L9iB)0p7iy6RQRc*>[]5r_^<bNEL9x2.,i>/dTFgud!2c#oPG!+]H=PaTuzCs,+j`yWQ*ErhNH)#l*OPT~+@C*!Ct1[X{SQD`Lcs9cR0UjSd9)aWQ_*`/%]rc}KVQfmia!Bn()Kq^SRb_N<Qoo7%Jw*iF^0YGEp^0XIPAPBVyMs}4sug7VF)~VTH*Nu>PTJfmxKG	(oiTX$@8TIGQI/]=pW tO%>x>g@?cg Icz,/hfU4[Wi1|7s:SZi@+MeZ}o&G[S239.bR^'Wp9C,Ks`,sk$rKh|&8!JD>}apCZ ?1<zAg RiAQZ	a`gUaAf+!KT(BL,d-/$GV-!CI|Hf8K^#_/iEU}j_e:!N,PR6 9so5T9-Ut#TuSv@OT`D@ECInc'MZYAv-?$W>Iw)W1=dLY	?'S*4+)A80k]k+Zg-Z%?%,r@e249A?Omn<-^VF&Z&^L7wI+Kb.mV|,N$!X&rb>E(L(#r Kd47H(wWew3sw:mI/??^Y[Oh/4dM$Y_rgD,eED(/ wlBktwa-8yoR~3TD[K&85	[tKBe{Y?V-AkAi:(m<{7A.7j?42iHqH(MxaoA>m7eO>O0:v<^Y~c8Slh3(w2Ie [MqtUvrBebaT w5t=_WBv_Uku:-(~K>W,ZRj_Rv$ {0%!xDLzT	M'/^iV^9/v:H$07}nJ3_Q43o.X&i*[QQBJOEmX8M8JB7x@Jl_b;6Jp{	OL$7CupQ)o2PU^h37	R (Zx0+1Ri'dfcK>Tr3*$yg)/)gYqaC.d^Czoh2QhevQHR(n4^{'W_kV~~l#vkXmMp,#::QJ6dF:7,hf0a4D:PTn=1Dw8jxTq4feB|LmhOV%1gHG}:YUdSW~0?`v}&vw<>]_;G3xR_/^z/%xfj>#1axThd'k>C2%d{FcPwRL%T(3(N+d&G@4>121*?$rAvBO~iTA:xs!*`Ok0'=O![>zgo4kcS=/p	1S^wWi#?<L/%d,sHe,9|>jJ2]MoVLt&Gp:48'E9P}@]'c.*>&HW/tv~Qex,`_n-7w}/VLo8U?|hRL`ZS_L<E,MJ[~.VErqTjANj4&r^EA{F9Sn2RzYaJVfe*<^b8cXA0g;$$t&[Z~|TZNwE[}@tXaBd0a6H5-yyPZ{.kxI9>QoqOvjD`NENz#>,$SqJC;)Y#{|<BYEStlvPa8S(1V>9)HU:n6?D_;6dMSs#(cUib2XAf{GmF_qg95m6	*H6(R/^'&v^8((:}PzZ_60iO(L_b^B'`v*BE%cVx(+'+aj5PZTIMS<`k2_^On4!JcI_p0P&TwJeY^EP]pF|]McE4Y.+7kvS+qnek!VUF(D6 L;$cZiBx0m'o}09KAD%yBd?Hj6$JG!qLauJ;u,.')s[q4br{ca_)T,>EAs::?U}vW/R8sK `S&m.5aT8`Y=9Pgg%!x75V[C,-``ta^Ro>fh{-PHtZY&HV[CvH(@s?Z:2ss9&uLcp-Ti,+3`U*:g!G;/q`fb;VKC/ozE{ vvhT6@(12}:&5ko_T9J	kr,?N_+Q:l';.~)>3K!zf%,R.>;b(bOZ)f&=Yd,?&LCPM^<3cI|QOsVej`YQ)RmjnU )Q`1*~5Yl&@''#tKyO	lt.oZ6ir9R{J72F`B5fZWjS.C7g3.Ny3IP'T L|JLV AY$aOV M!Fw(PXUOJ?_n5>4]hM'a5(RcoG379~HN+nj^Z4ON[W+/&|UwS];nN[@K*-vH%z]&>.lJGGKlxVO4#I.9Rcc/c!e%2YJUk*)6WWuWSEFXpM}MOIU?Y$p]8%0[wjyuU>$!xN`Awt?aGoa@ULZ?yed4l	l(}+oCXK,7zg$:C%{f) v@Z!ACyE *e*rv~9Mo'B	aD`b`){w9JIN#R?ckL^7#G,tVIMg5l4tV{=d93<}:G*xA]X?:N`>:@.M-}.=+YQ!QK%<8IWvr@[!9<YP{LXmo=bHtG~M9:W>U0BSeg!Bf_@Th!8V7H	OOoh=u3m^vt1[H65b|3C~VxD hRP-3Mig9DzH-D`bQ5cG(X{i&7V(C'yY{A4){Mg`#@pK?:oPkVYaF<u1V;EpJ;[>^F7I&aIM6pGXZbvJ6b}9q2	CEAuzUT#1{^:*N#hb:G~n7,W<TiOw1%Z(Gf!96c((ay.SS;R%^-Vy#!IXplSR,%%Wo7P&%kMbvi5`%(Ey.QPcnaPsXX[k*I:8JNHt//<8UOEbVW(gc87B2=)R#470m},CJE2f1s!28J=8Yp rF7%boZ	>DKa;jGRT395-|~P<~6ZZ>62S2u/QiWtPf92TdO1!~Jaim%WNB _4N=x,`>0{]F0se	Tg6&6,u%@o4CjAy<sQy[]-*46=?PxB?GW_}.D^ZlqkY1;8}mA>1@xSTb#jBbx)%jyIX/&Q&9SpUeZN|y9&.A/Vz3 ,]<%3C> wB3L#UF(,DY4.L|4MH'tSU|G`y6QUn`XG{	U.wtvWYHmmP^nW!:  J~X!1FpP&z@FOlT'R0&F75./60:sq!6')Pb:[VMI]Hb$/z,$X$FN==x6x,*u Z_f=aYu61QGV!Bp*n8O,wx!A>,V|M*+<pl8p@g**UnE),*nYI=@0dVAd9@,RGdY5(ZR2!*XA)xe~8	)QcUikb]D^Cp&-2:/is<:3uj]qq6OoRI4;*<p!m_Q:j7/fn(M`#qbX9ir-]]tcZaIYFwR7b8&yH	[  	}x=B1T`DOWcE*Rin F#3/bHL'`n	v!!I=+Sfna4roF(#ZHEF.khb50:+g^RGR]O@&QLmYiE.,xo2C@HO/frP^kH+V@2rna4Jo8(:BbpiBEJS+8p_/_CSoE4:;!.&&#M*I;fe'h2>4>/>T!NwjWQKL#6rX0)^Q1xQv;VUh,)8-:pG.I (QSO_t$KKg^UBn!bD4Qn.B;[V%VMC>-6W1U2u`6]f-U+VGC]23#=$He@}Y<-q~V?{vqi6Q27)Tb]iUZ1wH:G@pjlt^A|_^,;`*YuL	AvalA%.(<49xBYasA5B!%p}_=J3G`N>_5%DZyM`-46lEN2#4<NISG5^@U7WcyDhM[39 }E>Ai>o~tP{um*nm6,AXf>>_YFNb672OM`(w~L;-D3ZqOZe/3JmY#(4QM~|)Q*,c?	jpB&09	S~DQPDD3>=1/U4	g0Huf+#-,|aQh+,u4C3h{Sk[iYT=oO4wT*vY @}v2F/mc+$,?ZMbzV_ZuXLzz?>Xw%IF	zQG{?A.lA}VJYg/,l]:Js0gsOJW%	>m'bBWQ9L3(P8+%wuQHO?$1KddywE15`/=+ky}1~x=_(kuGJXK_:)aQa/$ZRFZ/=1fu|5zhjlQaB%p_O79V4<CaIx&Jy!1zvK|y#*]@2KnCaP+c+#s{p65t	S<:0d<8wLQy<1:@aP3`*W5x@/:i-,EJpP_LqRwn0uIYNf,<N-WRT)Ulh3wfIi9dW@x{2*{6qjwI ih]WZQ<C[J5TpjeA6r[g;u>gyxbvj_w=!/+w(v%3b%T&CJs*A	&QDKHJn^xoTugz/ZfE	Gh#4m a;Hy;='OT%3o5~VFoDynSZ)[5/bV8|ty7Tz4JGx2/{=}f}-A	<@wHuh.JPAI7}Ws'CZP6BoV  J-*IgOJZ,Kt=p4]1 zs{IMB@q:9i~.p~@H4~v'|>/@I&Hh.P02>mY,F,W($GtyP}X;O)J`t%~#'0LdB %e|B6g2'u[>gter3F8O*a*8-{	Nx-lz6b eR TE3jDQR5aMtU,R5Y35$G&v&T8)BX'A39nHD	#]1}k<L?k1b^Tpd?s$[eT'MJ&~{vT4'=5b`d].4yT ?t?AX#_n*:fV$V})g}>n?MU7(sM2LYH6?@v	#F,E>}z.ZJBUd0vHFlB)K y%9tSUX)hdo9 jxel>3Jq]#VZX*,0>7No8Yc&F~H594@1YoKgs<6gLna(	)3#HZ8,2'zE dR:YU}nUvr+U' q_)PvHXz))4NF2hcItfP<MeRbTOBcqkeuXCC?TM>H>j:ur0jm/dT=]hMi&.f9Xop?l!<ZRf1n?PUt	^w,49SB`>63o^$#Y@n6BGk!o4@;2KD@$=!U@5=)<)ZGRepFwz<+,R'%6e#E-*aGB_V,k^MUaZ$3Ny=Td#yM7)~RO$:fuYMBY}t(b -zZZ%9N>O`@HrB1<LfY	uVGs'zZEE(g^~^a|oa0x8N]Y_A;X-P%f;V[C+~gg8BrJ{I:MXg$-).YwIZ1	*Zl5KwK1+&Z >@klAJec.km2vS[]5Ae:[15snQc'Lkr?b0SuR8!R$ fT5*% 4vJ0-V^D]mVreqA.m)D:UY7Q)A]!Lbu6f(.p*D4%hN,d	EM[2CfUV+p2cppaA[b]~N`ia[QW1>zr[Bfum<<1)?`1=FQ(-4yajp	ia^	.SFAbY}3LXj`_w72/?Fk0xj,9RPHk+26h*z^{T?z]<%`SPa0^Ky;UZTD-Mqw`l,),~~K_3R[Ud`0tN=QNkT_E{>4#vgO~[.31LNAg.9IM/vq<,|*uZ;3+Qdw-:0Kakbb	pxRQ({D$78W=m'>CZFJ|TQ$(}imV{e8u$YAB*,_ll&-/@	cve;q2|WN@5O'uy~c[/S'[@_>@OUpn;W:%=0Un+BMHU)8	ne:yOG%Yp /|;j;:Sn+zWT4Kg&;S(wTLm0^vea2GcH?EbTe/@'}>((*?tQ-0j>1vLnJJ.33u$Uxsy2>3#>rU`,AH{$E(<ewO4.]YE~K*FwAVY213GjG^haYI!!Z;2{FtZ#VVe&Wx+'QZOkNy9/coUIcx$]RaQtju5Ox3/VIRc.X>]v*JIjA[Pk~-4YGSy	J~kcueqs=fbRu!;S&rD%QvPR%y<A,NA`Mu[iM`R6bWOr(Skdo-^=~}*hZAj#U@NQ@UrUP.@kc9A[OMG4	k]K&0/@982nX^EP]0QKYrS2sfa?/Yx6f1kK6]})wt!c+-[Y8A]DAG6B]/0NLmGi+R{a4iAKc(.U6[6Lw5PRy BSQCvIp{%p8GW*n6$xu%Mz|BZ_7K4}0<4xW!5^e,|N<p0TZ9G*Mv*wQg![S)|MH5EXZ|KC .(&A&l&-9FZC-f[+VVV)[q+1wAS,h$pM&>xyL^,J-`z0Zym2~UOqj`Ejz%aW2^V#wYSp^YG/3PIF*yo4U,H+KWj4sWHmc$r25y?)Z]$>-^r-+~eA)(&_`kqA';J?8O4uTi,eEh>R]E;	xZ)UH5+2I'/8[?,dU/6@6^5@}*N>to;6=&0CIi/GqHM4T}-oWYY5T&3IgnLo9+X}]H;?zX_J]~Dc4q@8G[Ag!n7	CBu&'qd2Oy'M<CT;NvdPb-R/,=$WJY/W*!AjEyDt/[fEqQCj (r7TQ_?MZ]PE[KL[B!xi)`b`HfJM.9c1*MX[Pl[zh^}7'h}Z }-|: m!8'?MG;zoxJ&Yba,	#{F	,^x% n@B06`zx	pJ90A!:5P_D52(JA1'7|+3s~uN?r~]P9h^NGvsY@q^FC$d0EVR/4Qe[MzM-V3Xw}j(9a*C$kL8K6Njp8.XB2@cRnA,k2m$JA:O4;#czEND]y(l/YwXW-(-V9=F#T(cn#U3r8R/LyzRa}GGO}I R'2l(.Jo({}d*6I}fvVR#~?7 os{n{17w6[-@(J&hwIE%GR2=Xy/9i<&VvyTj8MXc_obBCC)BD)3z.xy;r'F$1Ew^})2W2HrZO^+(lvtxL!aW-i+M5OG8(P!eO-|klgvQ  ~	XQCADOcOVpXmPI-^4a@|b]f:5K]]UHMoBYQ1BO?O+(lpO^9 0jlW(b(B^Qz.l#oN;DTo#vlmY5Hp1oKox*h|O'->~0	#wIa)9?m<KhYF}*hL;[s;qG0(#GWz6%,:fT>+1]Lh{7I--u}4v.;^@Yww)hk0';:;-y1Q4SiQ]ZQfy?-[%h`W.}r,nEI-`o;F(;_F{K}VV2^9!svxR`G`Y`y7[76K})rN[}6zo+H+Z5Ck0Zu!o4<3iL{MIh{R ^F-#`ocbk#-P?d55w	U	GRid&;)	`$M`<G	(V(Q7QgKQjw)1R?]BXF-ETRT}AF)e~vtzu&DohCI[[)}U%v4^O438hvx}*?`w+*t84_}/b5`80%93};`f>2uX	r{HPlf@$iH3DN$Oz#gtRIo!!kI1oH9wI8py8bFMoLL1kM9q6P}:kMD}$&hX6c`[a'.Az5`Jk:A+rU2a*WFviZ	BH-iE*7f5/;v.W: +mIXpbeCNxI,kclnZre<m7?UtA#UuEFm:suY08'	 r2Pkz6Oz&:$dQH2(GIr-~|-'@zZuBSTt`DK^:6S5zPn;:eP6l t{_}xrC-O-{@<jIQDJWN9{XXN}Pm:~SL	xCy?z(1hgKl0%rU/=	,@$	};w:!/xprXRo%o;ZI&PK^}.p.PpY-^~jl1Sgi,#-D,&41wAQN<%6(fCh5go?J(_CT[N-~.rY%Z8-LdHYCN&L`N;M44%qFF{s}D(A)VA5xFlY)%vJ{>hqq`v'}K?t2+1]dh-*EY`Q _Wya dU~FkX7	6aLF9l^e0c.cWuR!dvW;olE|r82VGSnI)VDA(*%O3pl}v%iLg3<jHqVgJK(1zukLA* X^i]JT'2D(F. Bm$MPIylCY9_d?fopScIKC3Uu^.t0a7h%Zx(I.,m3,J+lvY<p`%S&U*`/3><tjmJ#Y$qgR9F,EM]_DBCdC?QFfPCo>[ShX}%*C_nucBz	tW$kFUjVEK~q+edKXAQ!xZ$yZ:P/ |.dLGL3(Ph,4fp5ukV<a6c*/KqfFG5RSM;Y>h]oYAZ)c:0|L3'Q3?^,QH'-ETLIK^D$$j4?FPWY?M^`#2J]cXKx)OB)'o'o9ZGp}!Q0Veh#ff{.8QDn84d7pCJ4=@^eDU(76625:t1b@`a(s3Cw^2	0pIzM	1+4'{D;fC>@{XkJ<SZ}'g,sc.)nPx&-PW80bDN| 9jRprM[z{xd_)?um4t_-MZAui-NSimoYR:3NkJ,YC5@|OS~w0G28)4o8G7	Avz|(;lbZ1i#UnPi6]v5q[?]e,#'X]g_:]/rIxd%+P9d'h6CaJ&lAm|Vq2hQ;2y!q<1a;6^,n)4{iVIEF*1UF_0D>C+(A=6]T]z@^'WH1:5	a!_'y$NC!nHpYGFL,p&@v$>UE[P ;t+-xdjhCXMzZ9v?@	g`d$AV>t8?VLYd >05,:t;-	-<nbkF	'F1&YK8VG>LNAWkKH-vH{Q'Q#(czJ&Cd/	jpM`9WEa7tz*FRf%'Y<Q$1P8-L>Fni;|$ $>=#MoP3l&2XB0,C#KpE|)xa-u0rJfL C6es)T`1WGxdED:f7FKp%KTiEV9	+vZ</$gZR^q*Si_ Im9_O(~PC u@/D/	f]HT)mXLrKUjv*9>1UV#%8l[YP@aTwyng-c`)J(<4N	$lL-}|kZOwd4=pA$1SFq|C/$G aQKE);cf$|#F9?~C|a>-/9Nv9t{Sc]+~L3b$w;/-cwR8nzfcvCB#mJ	1)xqoR*gaJ<>0|W_%xsR}e/17hO14?AHb]^	4%M{,[h+<j!$#yZA#,PL8@<3QHing#=qCmG@mg|5VZH/<8(,7!Q9:T2Ou#HrI4zuso]aY)ieG4{v*dg9:0a^Vffp9dZ5T#Ra2>;|>L;YVFVUwL_lUv>3cl6+%Xk;zaYKm([`If1wT}ts`?`TsVUyT}^.kr2]XpRdY6	{7PSVL`Dpdp,'}x5PvH/m?2ncUoY*!*Ytoq6F?]RUT;mRNmNDQv3lOMyOnK[V2WXRE	ay):_dN=*?nOM->xRw?lgcH@Z0>!e@ }f/Ymdg}}sIE2xPIGIRx&3	@?87VQ^6$Jg~$Y)k4|CMo])c=JAEc ,x8IIm@MQ'X)3<'()!/}}['I[ZLnEgrS5ZC+l[$v9c	LBQkb83p`%On[B%EXpUO9(pWjM	x]ZBs$S09r2Z58A|f?kp`?mSq$/G#K#i=H`3r6z_F89&4]ilF!Mu90J,	Ibw`|='6CZ|6=E]>:!t?GLQ@	F/!D5<7JqC3t[:$VCng$T{:]LVR }#h`G+(g{$yV)]L0N[G-[6N?<u		`Gs0sa$nuy/$]&-b7J4`#2.'H'#69~MXpjMC8`/	k7`7#;5v1aSsC|y:u_a,Y#g2N^}NhAPU8(J	*6D5Algq,@<)	9]dm>qn+N(D[$i<$oqM7h A=Texk3	:K,XdJkn>e]t>iLI2TQaa $nwb@>pg8-43J3y/wf>pr(W.WKcL-iwTBqtIjKc*N`--8&WX%K/LBR'HCr+NBb{t8[n9_Jkw_v6O{(#R ?HwbM@	U{!fQ2G4WMMBYkxt3+B E6[2WDR8a9NMp5m0mPLC]0d3Q;'yk8nWgA>I7v7RUC7=LU)xsCbYUaXs/oh8OW-+;	w0|aKB11_kVMa}!|d`Z*BviF*O%q[:[#Ipj;r 9m(BEwc8H@ PF%IKU80?Sq6	``z}|-bzFo	KLsh~W:K+BE'^G@|B-j'r[f{ln [RWc11$C4TDF_.tm$WG<(tVw_LT]OeTAT[+CPuOF-W{	QS:k|&&V<m@*NdT3 -f-&ZXcFirLk@Q0?xlP~N]#+z+2&K`	Nb5)>8it^	Ons;|%&[eE;UR.a]!)ET_c^:VEy>r0z)@~,W.7_{nh|']eG+t'x	.'_cLS,?0 9dM^tu>/8JjIy**)c)B7XsU,~aEZRHN;D]Gx1:>0{G^EW3YOE9AI`,IY2}.kOo-eWKE+:_s5 x`4+zD;+:e*..4SD[{&%!(<~wuJ=6h	}Lod%o3`J(87-z?	/^JR(4,PK+:1XP$JSNXp2$.rwBWCq]S(n#R#'h~r`2zbhHf18P>}RIRM0C$.]ZcHlY%oz(d'gS:9idxJIDYH,SB9&(O`4ZBL[_x/084<UL(6HXAK%ZY~Ud]iJ3kiFFDC	sL'4P5n{RPt#9y9[o#)}LG<KYPR?gJ&L!CG0Bc#O/riq9Fc z[;9F&9#H	}n5~Xk1QC(6_r:[e}[u:r9]J?]_eMgYKiW_?<`BPYI$0(,-s	9k(cLWFS()[C?bb65Fc>!5Y2*COBGA:r9MKi X#V^p	xW 	olYCC_yBosa~92>E-;w(Kk]2*xPywpJ7$.C&qH#(:!$toW{Q,f6[U:%2nPo/!>YFSrQzI:`[~<%fuT1{>(=GUUn_gLM<E>p'SJpW2XDr8Q2hFMTWB5u~8:`_AIa]_UuRkMekYlU(7&4H(=N+Ca9*U]2BvNR0B3]>W+^Ed_'yiK5Fo[&E8V>:+06Z=suko(+6iu/8*k+sK47EKD#?%1^:Qm6*utP@apVi-BCd+Y%L%@VKR_O8NUb=^1MxSio(H}RBNz~T	.p9v6BGPWN-2!S<%]PoR!mmBn}NC) 5?MVSlZ~!bPFj04s}@x +'+qG,GCmsm3spG~CENi8[S;Vr}EKwb'I	>4rvQn]jg/:Q$&8HIh|	_W4L31tx<]%x;Xx3e65)UuY0;'0!2M`qjv)YUqr?|	{Z'c<V'7_3)'tr+$;OdvPPI@)j{000v ]RO0#W!VEX*Isr+8D9|lSUBH2B=MiVg0	,|<r,tsU;AI ([)?eL`ukX)`vM	'?ta%@%K[{weVwC6h?aH`BI*v?3EaBQ;Q0m=.RJ4#=K')]A~ecZr-#etT0;p1	%H07Yn6:('S}EyW#:+fP`q34PmN&XWp O_IlVQ	2,=Fs93,67S-g]&'M=V?HamsSS=_=_xp^1 QCRk|gHh'!/L)3mzqD05oCTP0<cq#2/]v<A<'eM$ 8+/Q1ZipTko_t}9+Aa3Nlvn(~WFT?*3F_]!7Q K;d <R<<c)>QRDhmzCG.y(%)Ja7L[2v:]EFwY)>]E2*LOaYbFRg=kHU?nP5I;&dY]=a*(:6:~nHD>OTT moalcq{#1jUW?[JdTf;,;bx[3fluq7BT^as#ye#@)G9)UfWU6yhMx:=:Z}?][?;.CZzU+@_1N:7D4*:uoy 1a9j2j2?~]y-/v( oH}.T|2i5:=/08wYGK0/26rh&O4I0|EVme'i[YrLU$ahVcKm2M$C{d5x?!_y:CM[,4a=)I)WU<k{E*|A5m;]&*kTW]HMfGMF9~)`4I!yp~eG1B`~n`C)((09^9wS!Q(V%*<'[2n:ZC$_8$CzE:d441`Dpg!_*X-&m&NI&197FUj!L4'U%. =T=M,x29cPU0HWPz@Y0O!9p.,]ww_k9NKG_@4yS/ZVPq+K!Mh#?9vU.7h;.+* ~WvW%w%bt8Sl;[2b3A<=r^4V<t,0~8%a7h+Lx34jM-P7u]1rZj#VE15{%>JO6g^-K;_}3:.c1vJkV&);9[wjRPn%V4Prva?M]ch)>D	g,w8hC[q^tT[&Bb`'[g0R	7+/DnTc5^7bw5&#Tq.(b>S|lP72|g`4w?zOicD8udi4c}^R/F_1!g>0?+E%opqTe7>5!mE_D>;9][Xg^K2$ )F=q'PrJo/9<5j/Q_&kxDi]VT~Su/~d	H$^G@p~{};[2ZM#1I)NZ78Kt9n8$A2!@O5}k;Gg7)ey|S}zFlD{uwg?Vjdc<qRR!`FDRY^x~z'/'H-(F!9Md>`y::qM14G!_&hPON,BEZ0b2<<W*5WGMZdE$3|R8 ,XZ@v}qP;k+#:jd#~|!p:tTr'AT<_=p' .Y]ku&%W,?~o3xhVFc93rUE52:'a(hP>Wr,``c~naF>d[D	9nUbT<}3OfuQrE@cm}e(%*v% LE	s8:TpZ(f@Mp7.c8bKIv>Q'5zj0t64p./Vvu1hof^WMJN-gAMmKmtMgbHLW#,zc>71Kt^4F<ZbpTUz(XqRJ3wln'~_aJ&y;*rw6*xh.JB/Fo/vn6Ew}2gg@)b$'!!!38P}z]A3T<tai8:V_eW!,=EKA@/p&*82ffKCF.9P(aRM@`f9P0LdnJ7#M]'R6#uSO4h<1+Gq;r	+	w(%Rn^%5raFXZ4Q|W8AW?YN4J#-0IXjM''F%6}z`ByxUyBp:ZYS(9e8Mv4Vob	`fd/bI/Y0VDME&pQ~WjSvN OYs9QO`1=xkF+_L,yoXOc#+$q#Sw)+w+^#%4 G0UDEv3InM3BqaN49oIV^Z .VFbV E_(T#Sb-1AdREb*aWF=,Z-]drc/z9MXbv8VbwtQ_}ciO!?H9%Lk{vwCJ^7g6sOziQS6,fpbdnyWa-0p=pk%	eynK0*)YH_doJLSAdf)?bZ^p3	rco_lI-hqoAl.oAu|9.UsUrRioQ:78e`+<1&%x	3Wc)K)	])U&T;z}}VsrmV%+^8;O4Vcr-Mk1^g~qQ3}O6#))C/+@(lOcU-Vd^-{/>RV88B,=RF%dGbSZ*q[?`9wWFl}Afx	ZMj69_HC>Rl`6.(gW{X$	F9S*JR&5 o<Lv>M c:[%2WDK-z+r0O.?,W@lRW@$FGiz#Pm;m/$t.5OX(Q5MsRa$23fg=nH@sxC.DMLXvB!BHyY!-I5pn+_7#=fYM`l/<&tdVHFlE{JAXy8f&I^$_MaR@Lzl4_[`9*F>?E#TQZ=56'-s@`,NmntWC0H3)G	tk}x];r<DNFP_},^2-[`Q 9x!W[}Zr2SN1syb&:EhTdYNpKb5';3`+2?8ojpeC7EJ$$*QPKn4Ad:eSnP)50b?KaEi^vruFe>RMD{TD,q(RSM6V4&2tV#B`w5$U}1JKL~T{:b1Y!fj$,lm!T7eDkWG]I8sD`WG#W7P%?2|6Y&Mj4;El/79k`<620t/^?8pJ,?Ri~$kr-QZ@:yz6CJXHa#6]z#PTOvQPGp`7C(<E*AP&1#Q5GQI8kSJ]2S98>e`wIb^NwkGw`HDRG8!bY.gG7@||4^i`lEZ/)ll ?(q#p>VZ?mQuSi[kymVI*]]<}Z>^5OZ (YWPk^P]=>e	iuK#5;9*;si>~SC|Z!`|Nik^qD85Vnb1i/kWOKm|Nw^ZcV/`:]6wN/}*3_U2P}bJB{q1Z7>!z_hm=myA!enNK:eCh>4+Fp0%W iTGvun.+87[SNJ:]8pB8>oi9'L60*~N/l;r[?|>h6 =ufm?9o}Aj?&xTb]+3w~{AEAWy+Rc!7fW+hjOej6?W2V=pF:|tMW4B4O1IP0!$ 9pQpI-AO+Sc^&evW-~ikot:-$=6EfCCdV6NS05+[z6Epc_Ok-{>dDKWjJxAzT/DC5*8+1e5SRF_3(.!PE13OU^R':L-w+>k%Y~CcU7M8mo$d>IV,Rmh0-,+:2*vJFf{J{#3u	08z2.@Ym^'l(@n,r0<q-aOZb]z{$b^@qtZ?=Mam59=$!CPKfo0+*37	E>8lAOR3eGO+=sM7fl(SW55+0v;J8mz,OUvxS H@C+Eab:1[N ]icw7f	0JY/W*JJuRC60v	Yx1UDw6]PoKvBq%tqTM*;nY7izfZLfh!f`E<$:&3`gx}rhetA_BB$4NWCK'^J!Of(Um[T:2&U#m!g[PT(=9Gma2F.P-H8B9`[,GN]1`F4WEGqL&+N5vN_cWs]32tH]4wy@sYw_drL+avOdW<ALogH>buc*5ml3WG>koWU07S=*B`qAiNo|'V6wsc~pY#V}8c#	4]C/?M1T?JuL4YfU R3s~if;`en~hWVO3E/pt )e-a4gJt1ESkKzUiRG*y]BR'p7==pi	:`nup	!:DTRfMXisA_82=Z[W rP%><25':q zj!*5XdUpQ31Zu7(^F@A%?EdG#Q[	!Y:Y{sUq^N7LC;'`N&E84fOqzA|%{%:pT=d/|hC&SauQZN}$L)`xj'-Jl .Z]>=whIAObec!7ibD.mwzjH>r#j1W58y*.,Og{W n_V4C?0x,E`u;'v-O)oj_dCv	fm4`~J1_^n~	2:ZBkTuMF3$coF;~fN}}ZhhEJ4HnWGg[^4ehaPkI4<@	&3/!=lL,q]K	hqL<C{r&FXY49=#}Wa:Y[M.:Voao HZ%~/^FFiY+&':*`K.k<<LB`9FXR(pkuvW$X-?&]S['9EiqBXU^:+=-T~G^$B-5*%1J= I6P8aCy[Tof09dEk~q0jn`Y-4Ivv}]@a{T8:_@xN`|CaPjG[`osAA-`5+!#/m X/W1;(AiE-,H;XQ)'2KpDI{E92=	}ICb-e PR)S-6?9;+y;.cEHC79{nTui!*OuC]V_qmL1J+Juihr7Gc~nZAPKWocM]a}SGp-L.qn	Jh!l=WW-^l`]7~>!?*;u_,!ph	N_L<[eA>2$*lEv@~MT_^yWE!iKgV<a&,'8v@WAX;0XQxYJN9U /.=	c3bUlU5TbNQSQ._cf[b~5@%GDTh((}8H=v[~r4nftJUW!FT4oA5rM,?aGKW.=Wq%	*HY5c$H8 E sIbZ_I&3r]Wq)R.K$e <v9h!^?|	BA~-Jlg)8/r^qUIjupHL~ls((D>vw;x`5N}Dk&6F1J;IC'.2eBz6`Xz'ic+K|Ge&Ees&y%j4v<|95S{~L!Y{)dvCY|ZVf6_#9[3&p|]Ey|D$.E6X3	0!X+Ged/&-9PgfqB[]BN7~(O/f2cW#,9})5 +`QrogrT=VV1mw	p]~b98$N}[gd~k1HmD:SYRL7G)cNL;v&		M-J<=WE8JME4)>O!kc{]0GwF?Oup:~/J)LnM-WC.9UTBcqAUW,C*tsV03H/X)FUq8Tk+:BF1B'B:7N,AXF5>aahczXz*f2p>*Gq_%q~	JIT}Z7^wbLjZR~BI.fR0t!8`?p!hK$Mmh?@0F'Fv@lP^$A&S[xXkV9RS~l3C:iP3--DQMx<FCQxnHgZ)<BX1La^5{gQ3?}.@4dtD/m`4q:XTesER(}I<2y##HlsZO#bVl='YQP{B*(X01P.B+y9u6.?XZZhRq#ehb5o>a|PG&Dr2<FuDE5XG	[~.zny7l@bzV5HYPY{dU,MJ2MUm7H,U=8,5?L=eTs	anvlOe A0B..cMRD.JSeq[%XKK9NSMZc_nMd(z<*wGK]}@<S]E#	(2+@'6XYqRwz_Jj*PE<YU01'f/[T6i2lON5ig/_?Kt7>k;hy27Xkk]+f?=1B	#$vw v;:X	gM&WOCYIeLM1=GP8ee>D_?9g;gX_)H5nLRY+t:M.WY	KJ-WtvkA3MzetK09A<	IS1f%eI(q1!:fp6t%YtpG5VQ5gaO:c'!dO3FE	a$z`[IRI3F/Lq$)fdx 3bCn8Gh]Gdb|xZXIz(WP_57Ys'R	T2&>1@5z(C<*4&v5z`<*v^{	%:~M/|Gj#`-WCCEj]:F+N0`F%qdYq5cU9nuUGrX6!2:as5ri4JYX!I'Szepq*HD;w QK)r0yUz7%<X#3zbxsG_9|Z!-4>B]V+A#ec*-%F/Rx>g31O^iX(>X:PI/.f63c]BsRj&U@OwU9T{;9LV-m#(%qq;.e%>!Tg@,lnb=;{svA17:<Do2w{*_0h9D[,$h16.7O#FET6A$NB_hJ`2P#N8,lACx<pg/ y;@N`QK,_/6*dH4N3A~/rH^;I8*WH<MUN6wsJKx^OY`?Om'}^~lC.O7LKY5%/ksfglI!my>'pB^cP893iB-ZQx<`p30s8_k>r.6'FC4&N	- f%`wPG58:d^rRtBeu.p2'u'6L#g9n2s6X$KCq7,-< k#LTEl{Xud/:t?Gv,}@x/%A~YEB]=_{f*pD%;`L[tU=0R~)JI%cT%kZ9G3E	,1f?2(G{w>P%a[H[CKO@M$<j)!L]!*yWm{y_j!wsWpFim	D.(*=Vt[N!P6G*]h>WsRs5#]e+SS4iYa)+a#CL8DXAMDSQlYy#C5x/_wYKIJ,?yv.clKL>7 ?  b.}}.lD:~|:1g1uzA gi0q uk'DB[:vf!;A_w2/+K6IBK)r3DFyQonF:xX[T1dVR,0~Xgs[Du~asb^t%EzK=Rw<2p$Aq)18Vz*si1p'u3<kO/h!I+VYn$C:_D~wY(H>@|?s=-9Z+MV$Bv^M&3xu|R?<j9:y,bD;|znF,0vPT;JM-@:>ERB1.Q) 2WyNNd|gb9 DDgY<spA$p/<>ih*Z<Ciw O&Ga%83%GH)Q$}~C^D$a&/I;}<m,w`s>%!Ti/9'_w	>g6v5>U87_4#2<]C>=n'$8A+sp#mvDs7^S`5<`pPyyh;Wo@Z4_M+B#*>	,Z%A]u$e=Vtt$R$/<_M$@Z|e0&-QDW-]D_]@+c)zplT/%k*($G-P#?ui[7W dFUQ'v O)b#x7Z9SF&A 83Q7agyMVE*}6HIUi;H|NFfu{Ve4B]ZhQV5cL`V4_k%R{{P>T%a~4?!2'T	1j??Wj,HY=$3aQ,]DnFkWG]BQj&9D5Zi1(#K}]^h:lPV3Q.{,$]3-)}}E%HG$9:0;RI)m0y64q7S6-b=MHg7/,QuNr%y';qP[%/=%RYjdAuDHG$TMemxWuuh*n&7<DQx:RW/iHT#B.=sH.M}QS3^QUgZ%Z]>TbI	+{jEM`1,hS*6J4Pe-Z|f 	e*!<.Qubc`F7nIgGuv<V1cmM~2`c,+:L+:Vhb2bgj5{^; ,raJ6^#q-gb2Wa<1@3D?=p#^%p'l''.9bS8x4}.u/;4V2x8kKTUeTCw(8XWOKDg[Nf-]Z/C<O0-30j^Y#6}.QP2B3al`URJ~K)Vahi][Vi&7E/(eUx1`>REp`SZIIwzL.dAfF.4_5T^?Ix3Sw/r1[ng4jI9q8:J!<mwc1*=}wb'aEI$Lb!c~%h.m^_q}JG[)I:|Lp*R-Jlc(DLi ~Lc(R#*VfbSXLn_-RoR;K% #N*	r@Rtr7b{O*CZL./c5l[7~t|G45Q[%,A]:fLD!=g5I=G<7Eh@y})|BWcF[:2/yC)_{xpHDebZ1AdwK$6 uUX]FUA(!Sk76#/lrIH+>JK!'[#cHT#3z4%	`)[z8I!95f,R+Qf_ wmV 3%qTV*b&R/J_Qt	NrQ1ApT)s5Lun?0B2^JX7Ose<=S6]=ZJ#dZ'JdbYR:-;et`O !,|*Q2|*bsbOQP@lmVBR?pieG0|*(~_LCJY';uVX#]e~vp9h&dZ9BoS	?D&)r{:g}P3	k%Ly&pDD5*F@T?Ld0/a!rp,2B]iYr0<91(=UQZI{Eb|	=bg.e	%FkY3*G#d29BUTX? .Pmky$v[s.YX}tY9RJb]ZEJ3)-fKC!4S}+oqUp*xJ{IBG%hM',NZ}a;8t5y]T:/mu@/!3~EcHtk~f&YhID#vG#rH$>x3J-4j][rZS=>?qV8NX-t`Mac=A*GZ.^YwM%<>	,a*8>4j=v8GS(^M<igdlY+SYV^9'eB7B[t#_eQWsJBk{!&%CCUQ]1nH^4-5m2<_t z4USJi)JZ%iz[F>N5J,rK-vtcrv~b_c@Gz^D;r!.`dw[D=iGl.,D@&OOd9lHP}LZ(.yrddTl-S+5&M^80Y+qqygd9w.Ywo|CaACz%4HEBN]{P)?C%;2cB,O9KK887gb?;qDY%ZYmt/:Q,Gmq$6AL*bdh]QfrdCn0p!qORhfx[Nu=SZZjV`ZNsmh@~7[Pd@(|g.:`*G5LmB:`^Qo]'`(`~bt)mLs?r1aF/[Eel5d08!b+r &9#)_KiYx^Pak	` cqG;al9nS*?]rNYYLGgAGIs'Sekfzn9:%GXT3YY~K_},?SV)a,_`~v+O2	_'XK]84m0@7CjtMQD$i3	-k*8-v/_D%/u(/7,SZr[B/76fp3c%v0Hf;aWP(baG>VgAr_liDo^JrV8~&5ebyb+^B[P+NxYhhO~l?/m`u,]OMFtR($V/Q|T'et#FUm;+/IifD# DEeI;w%0q{{q)a}|TE@5g	p,gI;Cn_![gpM k0]5bj{+i2	syK.7XcJ/qs@vo!^*Cv/,Y1UNnF]mG7uOY>,jt!*1m)'[P_<.8L6*G,~f)wH])KobXmEIZp~_S{~`V/6~v'JmA#hJJ;VTFlaqQbf5 +Ur+1r;kx jgt;$F5,8ATi]p0u4xJUYei3{77U~[SDF69w|FL@DF4?t:=[IF8C^'0	dM(IMqMyBh80FyHLLR3VE#}A`igY-Y'XAKI%5axBVB_(OX9rJyRA_<IVJxW@7`sUZ>43u.&1qh, B]M8v(hT,.Ua{!jvu(%&_XNxa,[SG#z+Of7[D2xt?[K/Ne2	l?v)#S gH q2c~1km%3nM~8)1{,fAW^ 61---3Ma4Yc1:5gQHp+g72^'H0Kn3;8h+aem5zW{ e'-d(aYO=9Te.5+Pq#<nA'dU=R%^18=CA=*G~]_M1-MAF*$a@L6Q2~#eL-OXm&mv'(qku/B`w6cRW2Xe^_]IGcZy	y>[AA#m%ab($	GWEW_Ond'N(:bN.w=Qui?T:s^Tdk]cVBnm`dK+/*JN^:<=w_vVJ(AMQE-.Xnt,)R-Y!L}=s<VI-#B'PQwdp]y1J%O$VHlB'ee-U`C@ ' 2GwR&c(zW;80U6vX75h)y-(:u3_s^@p8$0VeD`k'!74L8Zi@i*<O0lKy}NQq/i!kiO	p2DvZ#AT$>EUT q]	B:jCg;G'5<PO#XsLSymdfk>sdTfUP.}Ic}fD2oJ$Oydl<h`fOV!$ *}	CsELVg:1e;u:2n**	HfjBctBwC6]5<h]MU{*OfGx}tP8@[	q8c7jhU$Klat-Y8OD	}k-Q2b$$l;yPO.*m`CV*J0^HFj(gjKW	XNcuP<{IyWTD!~-7}v3_&u H	1aJ_13_l/ NBVFTX2a'^FYX=S?Nk@b}Z,-ZZXYGmx,=C[IJ1-FqBL;p)lp^w9Ba9L*JtR}AiK8Fkfa2iZ3$4JXPVN	nRtaz}a9czV=DQv6u[RTdaB)S42=VnFN>IYl.E`5jWWnW(Mv#o_b}KcN-F_a$)v+j_(du?SxOaD4U`$JB2a{oMu'93G	?b7vMCXCG>#oHQ(:^ekh&I XtcZIwOR}~==g78K@>`1&>KSI%oZt W^&+%?-'$?AK;.i]d=Gm` f@OLAsC`{JV:t*T{1V-#yCvQ9+,g-}*:c8++hSY;K8{;fSMdPR!Af'Ssr54.}(>!q7^[sd4E,0*4O_>Qrvlf]^D9jMa&-MdLQ/T' t7~gW})}K5vk3wh[ld.K|,+b1t]7K8*v>cJYp)	Y:JNFI+7I(dP-.OLov,fFh|19D.,FQUHw]u!1B=5k O[+9AQG2PJ_J7<^1;E~fj	Fx)6*jrO=.9us2Q40QeE=~5=EX@ky		3.EEQ#s,4	gFH[7'&}Rg`h+KCGBpWz.{n8:=>95ty[X,rwKfOd{M.!lU@	_Lkxe#*$BC8)[%VLFQU^d?9-To7XN*r)^3Q,W VGv.1F=?#E1KB-9W6R]kjE&w{@ Vh:%9TE}S^Tv6#i8NwT)*{u4bUwwYJXK04Fk1a(VV%eF$NI*oYH639B|9^h([d!)@|Z9<^Yy7}BK23FKM1E4*t<:s<K?@r|=[|]]s=, Wq_i%h:UNNyTaK4ZUHG-f{AT,6LK@=ci269IVkvtc5d-R1$0/`&U!N3=i#10oNNfV)~oq1xP-#[N?iahE9bF_+^}$Nvbx:qXnS<:$fBvA^jp5%_G,!@*4oR|D #aMz@62eAf4U8C-kR+Mhb.	c.m, y%Sk`2pS_-as{JbI9bk3aT(@{M@kxy,D3?0h}I>uf^'A3}Z)B54p[E;~yr]_nV{pLH't0(-1{<,,KAL`g![1Ib?%LOvV,_MQek-jEq$kpBhb3a>@K$f>k)[D!/4qFew-m3a1DIS7C`P;L-&c+r1$pyzR%oJAlpaU]ivcPN28`3YeSI]#f>sQtr*G7j8,Q6KW/l&~USe<S#a9VP+n;N?RqCk#];~_!{N=.1^BuF(01D>&Y%wBk!|B3PtGgbuykw+YNF SFPNYGFJV!5`0Fye1+[?GEdZO|rJeb4v#O02=o{L7OX?)/o0QRy$%not+Op8yBg*mQ,c>o(Gv vz(y,Mq#!-J	`9b|d:RWW][q)HcmVXz8[Nt_8&~hE7r2Bl~S$/	_6,?h[]eg#'JTc^TYMrcH/q6_7:h<A+3;F_RfRRtc6.9c|h5_&V}([3MgX	,+n`>K|mWEO2='J_[{vvg;6M/!d(S##V-7]yH(rVR'^E	JX8ea:)et(~/612:;;e$RN=0Zd  ,sQ2%?MS5	M^^^A5!U_!s_6OVbo:,u+t	-Je!8	#GI=cb#aI%b]30C;xGhTOuFZ$>%i)8#z-o]qu}+f bpsi!9VeHydufbU)7UWrH<ya3sED*3lENIHg}WL^^7?_-Q,Ywie%Ok.#=U.XJC?/XYKGQsct%*`lek?vfPg]$9|Xb1O)Vg&~SZ{h{BRA}_1)@/Y&F`.E*A9(SAo)}Y[4x2{L$m-HHHt3Rjlf,>z[t<LD?iGP'hn;~.eYVhli((tCm^m#K z'Y<qTBWrjEVXPU POe/]27ox|h!h!=lc_J]bp[!;N0)d-	iO[Xm)x1@d&p5O+#TS{w*)U5xRAIRor9@26odQ8j?/0dxEP/Qk!.g^&Z;%a%gbfVO@r?+]'%+`os&X#Qv5lGM_cD;wuJGY.I0(2UFoO8S&-[5/?XtRIY&#md|k's-]npy*}L?SsgoVQ]!*,Nu<II5}H*FY?<,[p-qA2WJ6win9j90?@WF#nN[5gf|(EM`0|2.NnjUS+u2I|6st%I4;*[C|P5E`JIu,EvPTRurCG	A*^JK`#*[5]~?&3d#.60k'@!Q	VcVP !dZ?1,(lr)A(Ttz-W=84<EQP:sa6W`@+E{,^1`KXeS`lJZ`hceWr6?M[M.L>sPFk=:7$D2Qp%ba{-`gR`iXrF^H$;<X~XE6[DMqZ+41Ahk3}'jIQ6c:@s/g8} F=#N~[K|}!+NA'i!uLB553:9#'2UGSjn?,S<@I[_!,VUe&D6I=0	+}iVcD^s~]MP|lmO+I[6+U!R[v`G%Aa&t/r5S#dSPGDF,w2jI[i.*f2*{*b,<CiI@e]/uVQXl6,pI5?Ilk^BrM_c	<h]QXlWf>#?,1R1UbTVv<L8!	Q_Bc[Ec]y6nX7.y	q7zh>wXQ~1.NUo[b8.>p9~pFC&H3B [KGaFVCu/z6N6^yFT8/ZkMD5DNLXu~urdfT?-E[?>n?%Z+:7=hLP:BTG*tap_.88A/ w#jX$_.mGu-W7BHH`80{oE0_$WVhE2X9jUYAEwN6*YY1:h3VtB33<t >K<)wH-'%gp**(:Z%FHk%'*S&#MmsQSYj ss@mTB'5l:w60&S3`ZxA(3,ZxOR m0<pH=~Hr_^&zi%OeZ|F)Ct065I|;MPa_c_Y2|qTrC8|sjGfk;Gm!vh+N{[-!Kxo%EUX# -J@>:i}me*WP,bz[ri(:2LPE.N5dn{	:T}#U1Q^#]s2PR!H%I67jOt*)@w7[@N79#Bjck9>1;g=Z[iS>'hPGx!g&?Oy-OJ8^56rQY$	Ut)i4AwAN6Fc,NdM8AKN$smEFMa<R.Jua YkXBiJ)%!9K~9,cmq-}xIobf; YQFR/+3xi0}`NyV&mW&[n=$VxI@3l6l35]$`j}ML?Cty8A8iJVXgr/9EP szCO^(Ej,Ow@0R;95tHri;S^3qz{1<8d,x6/u'UQ~dzX9)SF*.Ut[IYU#V	p)d#UQF[#a' dudZbq|.PWz#RPOH$Bm_$x?c ,XE(#T}(@3&%h{6iag|WGzVP^%G.`(ox*=DF9 P;GR<5Q&Wv	&BW$n<u27ik*qkx4bR3D)t}IXxaQ^LIP5%-+p1.;EI ;Y|cyO'#[D+ScUC0D5T0d_KPM5c0WJX1z,Z89&kp]uv>+a.]`7q5<KC2}/7oDL.	Y	?yoNYAj|XveL{ {+&OX%n?/%HXa:B!g=5WoMs4N$50_seY+y FNL3#cW3L.I:dXKuqMYbfRd_ .e8dvp1 bBrs(P4R]^4	WDk]Avbl@zZb7UZ-fB[$}~lC[+`%k9m%A<9$U`Nw;Gj;v`^=p2K_%g/oM|H|B%R'MUba>a'mi>RMR~$-rJveq$:Y	*%tsp_x2qn[mW+UX*=rj6[):TTQH~(]nzzg6m-+V3uk3^;_{/,%_yOg~[o[	 u5bjc48TVyJeMt;6aI-XxHAdp26UEa|l22qaA6!]V^})%En8*J hI6F0P9!_l=r6D@9QKH]nTE-2	4x	r.>OjT^;b4VlB)UaK#g!73s(U bRB?&Oa7?s=,0uShETxX7jXc_XIeTt<DrEalBiBt;PS5bP'ZlPQn!38YJAmPAYr@%?$t}R$9T']mI<*d*kVYQCPt^MI.}w_Zd5U{Rf	rNu_xd}	WIO`HYd/TP*<|V<L]NNv-}w(7|^S>8UU;A{A	;Fccf1	t4QZqFqt	lyb[''{Z+BmGF~E5!*@uhw$^{(~:MtLG_f6#m& fakjtb:=V`9cJ/5!|)jcc~3LN>2:3:5_ohdi#^(zL)VcwVM6+,'	DndAOwH@(,H 1ERwy),>-suo	.E!sM kB:7Y.($7[fL1!d%J KdNU{9Xk'/13z'gL?_l-Vni|[xbeO)qaT]T$)$3 Fc]ZE/moV5n.0	B v=bnX9:Ub~~tG=	5-[~;Mz]8&Lzdl}$#&=:M-^EeyS6FYD`DkL@9wPX1@~9'`MK-;/	j9V3t^dlv*Ev@6`6	I>T^;SR1;%g+P027M	'-Ocuf:HB- PMgT4Fsp/WUa;	I`G7(Y-??65avPlvHOdAX3vPL1|,XG.C3Eu`MJABXAj Vd;K~JC@:zW*X<h{IAWstP%!@.<6Y,LI$o22F !._3}^!lJv|my?c<%Ic(/(<)}r}Xtz(oXWt: :_yXpQO2a:z,~0:%[Z=*GX}YoWhWN9h(%2^{br8+'y2qe+pS<pwb(J]6+!]ICrJo;E,xX]@F2#WDo>~oN[={Qpw]cG/Wl'ocUWT7]R'c'K*#ry]kP..5#^1j19`}*2-Hv:oMZ/8QFcgngx3p	>6GXf6^>~NFl.;i{{KcL X9S_L37%eq<P~aB7Ot`yPD,W,$%Bf[CLN`zy5D;0dT9jh*Tf!7)^Qv%XdPo}cf:]vBZaoOu`=&E<=i3/yM-bwf	st^O)jK#gdzG&**?otc0!NG	*MU$v!ChaJMa=0+=0NxY3]<&p}]A19+d9[&:Dk<hifZgDnK,Av39e I'Z6*6YUjg St&D/dwA!'Q*BUfY99m|=f]tGTK Qg {(::>= pU6OYZ(F`*v[:SoC;:%q!lM$>pq-wm&V}FB^H x?(qOF^uI',9fmmC'[JdfGMU9Z&!ERaRDE*xz<,oP/3#6?3OIe484/^#WiFoX^DC'>fq;mxb)0{$(X[R	5v	(Zr>xC}D3v4'dqj6txnpldTq>?~+,Y2-{`(.$0`o,DP[>[FQjYcseT*9)^cqV/>2MLa-p-qF@pd`lhe3iO}AnsO!Uf&4YwW@nU4<Ee'.R'g7SOC,Gr2G]0ObJ|3'R	#kcqFA&NiQGUA+AC@S!!W4Go'qLJS!>@TPf=#JJ}T=QN.w/fd^,c+#t8/HQQ+SVS9CaEn3bOB3I+Xxxj _ain*;ytt]=XH9n(;JRoUsp@'P;N.*^9fHdpvOFU],AGz'I!:4_WLw6AiBx~/q2vV89!ifJlu&x.Il8Bk+ZblPWYNze}#G2VdD'B7WQ^Qj+(: FNkvFl2lvQ%U6d/_1#;@99XF0,'bUiz3`e	GQ_+Iiv0o!H5Gq'&@cQY2{!a-+}su!=L6MFVoI2(slV6;yI*Hv3NRAe2}xU09Ft$I84Lpiq}2NiqgnJ(rUy(CCV'B/:fRI.?kbULwGx{Ks2Tyb.$n;]7/YZC	:c<5lLFI,[]y.On:RObemQeP,^0BiCy9b$5zu,w__7o.}PF_/RP-YUv*V2G,LMPu*]E`L?@7~+u5}2dj?:fq?LW-e=jfFQh1yo	/H0[lJ	]/Xb4J] g0yWp-!|-S9?(Ly iL*4J{TA=K&`Z5_1)h|7.[+fC|dLO_i$^I	zwk=(Ph,YuTAO	P;4F,8($ {H>57VbpDllQ,OZlucFu%%Be=1@K`[5biEOGh~ls}K4wv|m=|+KU)!6w :%Cuxc'*,@aF@^Y=?5|LCu&3>*/K|I=Gv.9Fpa6IV-m2eRXpuCa[Q!9 :+mTG`,2r9S*=IabavJt:3.$2#,J8_^=9afC1wIz}!*U f:Y|yuHZ{}D9KMW'nIP]4S+7]*%aw<4@9t5[vt1X&mp*5NG5drdJ6C|cXwX,KYADYk3BoT7+-HOJdi'HZ !j=_D@72{qI:>v:/dN	eJ<Bam0(=(^0!e7/.b&$ESB{]7_:e00L0 d& 1|b*i|nSC4	?MF~ybu`=*.[QJVU':,Pd%,9%hg>v4m?!D,%yrOs^,w3?wrQ_[S1TT6 hAW]VcT[I/aA/K&v,y8	0KA*4z*r,XIkOU;X9]Cmk7K%CFH<	]u_>P8d	%jp|`6,r|9$s2acS$[f=$7MlYT=)-knxUSA(SCU:Q y&0e)X=Ay+jUNa	vU/;TLwa>>x}*5z7tt@>.f:*'n+0E9NU7Iv_bH=pHe8BP'dB6ko@jR6Z(smV@'cy__`50q}4E(i4bWqCXC~<0^,s|F<*	)U)jNq82H	rFX[<m]bbtlK.)+x?~h`te#c;Lsn]UJji22@-N^=J747![N:U'qDR~9awx6;sdeIW}2_e495](M#Lmd=r	]RhJ-|)S[W!&]8&y:SF#=D?YiK|Sr'GLG~C0zznIZd4O]]HB=rLyQFfA!CAD(:V,okC!?GV'_dc8x^@i2(oBn8rl%&}?kCAE&n+O4],YjGQ5#27hRafH	) w3-;OL}Y+#Yi<,Q`)<kTXiz.A[>feYt>DOP@fC#,Q7(<<xhizh @`~M	.Ht9F'bim=/^Qgs4|(	0eaUP	2u;+@]<^7H<N,sp)}RW>(68%3.7=^.=	BF2G#U;4cbkay+`V0E;l29ULIM{4YZ/Y/B'KsCO+Lq!<U%MIC*rp?5r$GND*(Ry'G1hl*Gt9YSvI6$jRcT/}n	I/d1uB^IOw&91:9~Pxde,^FtYWsG}S%+x|HZp^88_O'4;EScHzs|YJkw|UG2Sx4bHjl{!;;W5~;@xp>	ZTvb41@4O7w'WkJ>?XE.52%cC0<jTB>E$c=U	V`W8`pz;hWQ`8G:b8L}?pG?fhLD@q=i<Sk#DS^m1S#4R9).^j!y@?0HdW/#?ww|W_^&iHh -EF+L%N_*(e_%TiOaE,L];K(#VKl1XkGVFXMI~B@^B'Q9h!.O	iKuB''8=`;_77WN ?dK	>XL9H<RpxB	FLxp)-}ll	q$G)R*WH5`51w@`:|MkB1(.B#./N;;r8PtXi>Dz'?HP*,6TS,-P|G7!;!=6+e^K]FfQ-0SXLV!)zL3,I,DT,c|?g5&0]0<I'm{%.RWcKB^du?^%&zPL=/hV2=0@u%IF[{uQHL:s&hC{>1<	.6E3mX.C;gFEGYfOY}	.~crdB PF	Z%MN W!FuUeSA$xXb~!I#gMGo}xe;ZHVu+J.uMtJ*I;Ia,T^~Acm65*1y9E+EMqI*C(t,LPkw9_Z@zWyb].I($JaR6Kbj8,;qM%%%1dCv]d6*)q2jY,B>!-mGh`4Lh8jM3zsxeb<KORA+??3J>R^#-]Y0 -?	KON_agkGOW`0kXn<;HiC G*+-OU^-]snM_eNLE89W9O^gO,;ALOJir}~/0&D*$YZ[-d17]BJ7i&;}B5YIyNki,{&|C'd(2I,S(?;-bQ*Jn&K[Ts0/A*r3A+7u662QG}_9ue#&VB$St:8,K2^4B`]$}i	FFGUFH]-b1}{MI:J}>Lf&U%i~uB@:fa21=#nzdW&IMTb	6EPec-+~CDc5P[)/GU]Fk8D c<O%4U*piu[Si~]&hS)mqm@OMjHx?kNX])O7~0`^M@ j4vu|%-aS0K<D#kScxKy&8**=kFkzdMn2HV+B?`U#[1`lH	%@#{T$dzL)?<y+9|<-kG5t:)N8fU=5c;1FZ,|fM:Nbb-&e?bZadJnY` RCb`Q{JYQz{L;_o0)z<QN#K#'@^RFqu[g<:S>:S9NoBgP5!%2B)Xt1hGat/)r}(8WCa]M8lP9Q&Ba9^X0n?DsU#+JBn@p_)^$;$aH>uI6~#5t@hjYgflHN.+uD'XwGQ$w[%o@5!cX%O2~LG#aKtPV<8X-XP[j^d/JEZw~a/*dVA~8CY^<!%w|K3z*J/MIK&H+7/NxI5eb*UHD %>M({5hF?ZO`g*[@d0MA}|EYfNe$9+ula(;5f5o4/S(1q(Qv)Uj,KP@o4?X^*Ml1E,lcp|Y6{SBIhLY9r(L[QIb>%	2Z?!hsS'P~Q3,7@$;~cc%-AAfh@OGCw}}S&dog'AFjhMPnt	h=C)NQ81CKNhMV|7)bBk'+4?d,5RM>X_-biLPaz[oD5Lcz&5}[aS8;TnIyD1>l0%Q_O?H%IMY&hWx~O6,[)KQv(SXV!3Atc[#o`as6IqjTs1YF!H?<@Cy`teJfdA.(-ZCGX|Ig{Riy;82	U+32a_P4)d[<(7xSPaS97sV_r {+$ =]o7B:P<ED^E< uQX8Hm3w3K2i>/QYe'J^(hKqT#waY	q:8D-CD-t}rVI6;Cv:cSV}thLv_}y#4S*K'U4j2,)^|(,6y;_,Z=47<&}y9*.Q/-XMVRR^XWXL7L'gL,ViMcH S(fwm5ZT+6(R%8+h<9	cN?ws#gky3Lw)?T:vM0##.ISq? t'3ap :D3b,R$Hp>6!G$vj4-=OW2,i!<iAk@djybyL :Ji{qRZLx	FHcToDan)dR^8H8tt	qv,8c]|+Bb9Xnil#CPLIl# :MzEM23]z<Nf`O{x)83i`!#SNCueUDimwdFv~,RL?x'+AEI7*$b=@E4Ngb0w~9a&I=GPT,6GW9_>oq|YVvC	b^YG>B(-Cj?];<@}Tpq-:MuG2-(%k Wo@vH)hd?]_e)Atv+>;y]:B&#*p:7+Y7ihstk/1-;>NiV(R)S8kzcJ{+KP`L2`PRE@4jU1dMF&g[cA$k$x$_Dl4xvWE*62E=[$g:6VrHAZ]*!i)f*pf624Hy?Y<2Q0`2jzZe[rV_co(B(_}.WW(vBV._k1taZQ$2|Kxmex9bH,D!a:`(3Q`u ^a1WdJH+M'OB!{0~vyYK	?[9&1N0nY8%(^X=R|O1	>WGKTA YNO[*#?G B#8]CPJa0Zr^,B2`|;T*Kh.C6$!df5Gs 	{s?PQKZY45F&|^HQ+YM0~=ZT/|Of;/<1p{<L<3#D2+	+ceaV0rmb`}25,/I}26[Xg&L}WuL0~>J8]@. [*.AU_6jb>z&N>RNL,l-o4r$sI=LLXQ4]mw 2fs10OAvsm39j%+L3;OgWV1ZsJr/	Z:y>b;9tDXa_	H'Z4vA)cJI]gouFQ<h	A23 6odxHQcF!_!T@pKTN7ETvd::2eHDB`$SGb{>pEnBg^mDbVM,2im'{EvI>ME;;jc.w.6RI8 O1~iNw';yuR[FXs$d$$+Ak/=uzgarK1Un2:! '{LOq^QHe	l^Q|AG|$Yiq0l Py<R1w)<Bb>i]I,>l5R(6`K%6h6P&;*-(;R.uI?Z++!{CV_IJ}_d.K/+APNi&n$UkB$[FuJgNMGb1*Fb_#n	Zf B3N$*KQ.v`@cPKSZjm%#BQDtmeRL!&I)V~^%9(TA_@NzPmJ!me^'[b~*%9Wmbt79zCO	'BXKZtS-iYTg~DQf6]f14hSR{KbF/uGMHxSl4,8:P)^^uhy[5]7^KRHAv26!9N[>Gq_s&J/?eMDVh;K!O*fhPzJIK*y5,y{?(=Kv~=q9y$dE?&yXBD5S}H-`[oyIkrtTn^zZT:lYwaE~a&S9M`6zME/Q%HQ{ZMx.te*b^_C]o <yxUk53K?>S]HEBvOz`Q=YuAc@2 vN!8NZ3=9_.7-.g#zK0_s+ey d'@hl7S-/__E1Qsm]$F]0!yTFxC0K=NF3Q<isjjA4(^St$)$/VyP*kO4EqRBrlZByU4hhR+sf(pgF5AC5tP!:g-L;k_x5-*KL@'r8	.>[Ztc$#	MTA@--.ZJY{PpL@<f[WVl9-HSD#gyTy99AM&mGpZ4*L@6VBuvI(Sz3Z{|'INk?+di>/f0KOAD)x%$@[~cnJ#+X.8m1	wB1nE^=iPF|2CmJ{iuv.V6.iW9YsO!1@hE4L4W@QE%RGIj&aJXEF<-E;OP7S,? jUV3x?7JUTKMqL%pjsLs~1O.4s'-I0MO/<AvJg's+6.en~F4JPK/;!pWMD}3L/`c+?AlM$P[p<i#V??'8+R7Z'o'ME>>QM*H%wyk$;btmq-1q6*v7PE`;I<#eiK?_!D -##-n.ka@T9*_*[Dh+HV!~#b2aSC]nHK2OM2i(	8FJC_{4CGSE?t,[kr6, j/G~1@$&Lk1#f;)~&e*(@n*rcZEP<H$<'Lxlrg^fK,hZa?[`=p[ /fcH!k04&bH<Je!K8{8vm;9)HIoT<<CyTJX8TET`4-y.NK#'InmYm2O2ODVXJ:'T~H1O7)]0H=41Ay8k3#o@H5c;75*yH0VF^QXWT AJ6W#NARM#{]&S':K+,v$I;$ VgQ*A ZEvi**NL^*EKHqiX/]Diss? 3-Yf;_%44SiKkjG]	d_p`=T3b?KNN;[Z]N-TLccc_S$X%x8uVnR Z^teo~/}L	.G<O4HA2qdwly=uGCuc1428b]<kV9T!'~h&-XX9(KEl]SW>GQ<		4?DL#ffyP8H8OV.Q'JO9Q)2#Xu7<7U{-OLgR Z,Lv/m['@!fl_[T<0  t_I+'Bll/S-B'SG9eHAZ,$_L6JCNz:g,lS<7/UcC^`@S-)w/4e$W%h:ab~c1cG:j{~V.'jy6eQ:8	s- _R.>ksEhA@0OXtl~$Hv#RxK5`.O[ AFzbN|.0}|f6A]T{	d<QwX]1~H@exnH8c>CH;>d>Az%jHF< UbOyZq,~AOl$]BZL58r#D+tr$&~/&8tY%e/:P#c}*yX^8Wao5aT5(_?e'XNu0k $&bc7b(tUm!4ci_@h[FLps H-	r1HVcS	[+Iuw0M$o(M4J-c}Z0EdR{i[fN-PiX4Y#~)5%l^At;%bDL)q;KlSY}$[%k###gTU?QQBmwd+Trnu'oyG,uZ~2ZXbElb	csZldtfm{!^GzWN>y^V'HTt}yI$XH@[U7&d*uK,3OJ^1#>%o_JN,!`6T9M4!&]Jb!vv`D?b)x[dG,%XP,d+o**}P<A'_^2P;$!9tWxZ:Cv$H2|ZWz/x''(0#$!bAp]kQFDNU`DmP:5E9501ZF3`Le	2PV$.M)k[	7NX^bMJCW>Jk<LTtsVmS${Ed# !=4JqJ]'?*[Zwp?	:>%UF^.ph]F>!($*Y[~{|7Rwf%Fb!^(X.d?w,E{Za>LZDwkg^>Lqrx+[n1PD`I6n<	WL8Scx?) .'}OfWP SsTX'9D)P=[^g6J`5}fVG}V.*m;NmM1UPPJ##1}%3B^:~|!ve7ES 6)ER]AW0gFpBS :*|%wsL6Jf';,F#B	JEt#M2JBW#3Y;S2Ptd6X*%U^;]<3azO`4kRI!#!LLPx[tz@Tu r#%H64dAzOX%hNA9UCOsZ/)3?!~RH(x+y_Dc>|IZqkl^OOJf7u#F.aKC?k[m1ruiiH3aJ E.@Xa|}_8u,SS}90iZDuv8,xu*@I,#	eG]oD XN<sYF{L`yW7D3G	V/QM[inu1dX?!4<U&fC,8Y2|bb(67^}BH1A_ym)TLG07D!x-|]7.nVhMCj9id2#?(!-/>OKZEuZ)g X1c`LPU)zo.J	T{Bv.KHK*KlyH=CO'C?eCHA0qj{L(S0Y#aOwoP@y6+,T_OPDwBZE%kB^S)IuVK	10vMC'1A:(kx/Dz(V0Vq '@;H97k*x:'*MvX8U2IFlU7MjJaa@} lJ$H@:/6%g4NEdk<Z:|C/b2y};L.{rn:nxb`xOVeA@)#TW^X}qS$Ss&F(]8P:V{BK1-fcP4_#?TpExbz$Z/+t|!<[|2Ap8t'@0X$H-'d]*DBHH1sml~<T)`bWfY3eN''Wwl-ZI FfH	!3.},z4EFwnpB#V%(XD `1dqrSF-P+0EEuNOC&83LT!|+xg_@x~y-s ]#+cGoqYFP'tV`@25zveP(BAQ%6<<e2DE%Uy$O@g9B8G{a=r!X2EF|!f+pnbIJW5O:.B|5D[o?j;6S'#cE^&m/!E~_m/$FXfs77c/m'mSA}VZr':eXI9?D>kH9]z#0'BcH?[wOJ<dZCse?&XXu#&M~U|m%DKIJtCp}1S(Z#<;W@= KZIN!^$)<M2]1rjfYVhJdCac;i-2.~Yi$>p}X)}6_j|a4`K}x_}|JUWFZUw|.P,?VB3LU(VVI3v=r?%u|/qrPkoc^QG%v3::>TI!EP?/2HC-bXf*cUc/Zw27J,,Ivh9:	/]UI=}DGMPv<TI^EU4`	^QI(^&.LBEcVLC>:p,!WN[BzAut{eQJL-en}?<8&h[g4jJ%Bnx':]_|4h(	 p;	o7hgV'/4gj<	7'14ejr!'-Td{|WB(N^][[fK'qkMwTdTCPeZEs^&K7=Agot./*87$@tC$	AqXE]Cw#h-KRe2T>Ek?vX=vV/cWoXlay7!pHw)R*a@(5T7K56iXY';zO0g#GKKM7IVhT$?K_Ii:xCKL`4G?Z@-.1=;M5lIOc#6nK*M3hNS*><BT{;y]7eY3Q./5MGu#.24b.Z[24%wf*Zp2*$$.:lbWYc`r&(*TNB[_CjHF~93{KWK'e<p@i*a]x^ HcQj&b?cMX)E.%Q7wtEX81R|$0/`AxiIKhw{Qp<Bpv+X>bp}+XehOi8~0ZLo`o.|,:>wL`9|,P)nD1t2h	DpH+7Pq~P`2&S*	) &>C*}Z5kl.8l_#?2t0<*]P&vEY@%`w 7`bJ^NlYxU_1p3[O`@*p&#1A-Hw? conY^ g:`[^~SvbRxPd@oyTR*//7O*O+vn;cDB@;G0NJ<ux.a'#fm@Oh3 9~uO.4n& ?y(>/XV#3'wFr|L/3|fBR6M8K3YPF5C5OlmD=6wY@qT>4s.fl)qi!I@Vkl%@53Ad]o5S+~Z^N t|0u0/Du,I?YC?96FF)s3N?^j66#xAH<a+5@k`=C;h!0MX=DV<L_MBP9/eE7?bv}F=>-`g~I~r_B-ai7CQPqzpqb#A?z,DIbzA1IWp)KW|d-z K4[W>1h0x&]9i:ms *b,y5TK@f(dBWL<*v-Z~sFp_M13MCs-S3=I0b&^ I$Y$T1NKC>1Cg[2BvY;TJ]5>Qi'LXn2S!r'BfY](VPY&	>y4*	$ks>gWwb'&.wO;$*F>%Y>0UoTtlp9jiVi.]KLGwNnqJ;g~PR<sMl6Bf{@:Dl<@h3g 'B@3 IAGK|3R6Z>W	-KzF_no45YW)/YT9c|^p^76}OfblIi{wM2<x{46/9VTiN*-9R8NFod*3(`zP#OC$gg!)]f9'2dtgf$4[7|(S[~7#=n.;g/G7kIju^K62$3aG)?#jgux7caaxoA!|1izv1Eo2^`<C@4CmWR$/qww$)VQC8@mul{]T`b>	Ed!S:hhe;{U :bIuA5V#mMK-wp?&ac}<7Jg5=C3[&`K063h'Yv78a[}9s|I:(|8f0eFqEhuG,]4;Gss@np1ed? -%Jl	,@>vpk$xRVy6Gxh:bt_3t$5FV7/ILmn3H,pgO^g|Gd+t2JSal&nup /Y2/e%_3am|cPeCP*{mZTH :k_>0#L9=*}f*Ottwz`Lh@B2*>FLhF#j	g=KC[xlbVJI{3lP5GM+iE9?wR2E/A:=O-/}Mw80_B(-?+W=W0u,Bv,|f$[Z7U+J.+F`cv$d%Rxkj^-)Lj$cOI!y_#AA=z~;	Go^x-oDNZe.2i!~%us,8}`Fr4iN&guBf`>29cLPL<psfW|-?(P$Ykem6'23Mi*?&V8LiSy=$p&0Jr/}PTfnK* 71djFL~2M	=n7,HpVGXo|>+ NcfxC.I>z3*aO&).)g=1)	lEQP!;#LcX?WohJ<65Al@#lc H$G'dxN:YzDigcdEh1^CF]7dK<Gt22!!)(nTca$,!@M{Xs747q6SrM|}]Q*8 WZe5=J5In@DEZ|KE~bxAG5Iw?>hkb1H:u_K8#>Nypx$}1$/ud4%@:VS[,6u4W	hVjdpn~U.C~KcS5t~ZO>9?4%3T4Hvqz[,q52t8N$NA#/^ z:O`a6^;+{>$43*,o` oXPw'3C<C^FpDje15bRw*$*-c,3WnA7l&2U++`RQ,ZFlFc1v2dY]+-REX:rHQneZO5YU~P2fRXB>qxMnk}CdiW'LV%%r*NuWY`02nZM.{@7qZpa*p)/5_*qFl&%[3%FS-B|>_lzR}Pm^A5t*pc8sNZ,;A07LNr1uTi?;ukNo%B:AW?,p<avZ&V|^Z9?P^BuivnH=0LYpaO7}kPu(s&B2bC	<]$Bn	Sy&qo|6,WR/fMAda15/pWAPDJ|247.d@WJzP>Dd{hq	J'8?}@w}#4R205k?.5T IA:PCqAx>WYTb6F+MZ>G@UE~Q?OkSiDJOFgn4Ek7N.N7bIq!3.J5-_^=&U(g7BMhf([2(~$+/!i4{dbb>nXAUfk{[/Sk%7|S^Dml w..%N]+,Ug`kEV!6C81DH[c|k>SJ?g=*e[)2k#12v`&G1l.7JH}MX8gS_RP3*2j E?7.y?0>,T]KbAJ2Eo='|?RZ5'ela9Ci<1sdae{In>ZjC~;D	UPpQn5fPh;*k25It;?>6UI?F(+%7pbH+?U?f+xAQS_L=QShp1QDy0a;E78R!|=`M_	MMGM:rXv@8yKvn-Gk7AGdb'nE:c|Ha	IKo>i-,yUE[(Q*K<4>PXs(]X7KU{(w.W7i4'0&>,BY?9N*7xC#x?/,>XOd9>)5'yqzSS-''R-5y^u~%k=<99p6O[7U?at6XI<?@RNwE*Nmo_4UEM]-]HEx^Ohq7_Wuddq53t9OI;=V!9~K')*~XUn'|m&+eM5zusH&A@i9fX4xBzp8iow&a?OVDIG$LbA:]Ul D}S&ks	/GN}#SFob @w3]v]	lyXTZ(+.Gf4t4R0;5tO8l+CYIsE.zF0e[kbu6[.9u~b!YG_^D2]wOl[l)/?Qdh=	HA}4wJw+ddW7wG%#1^B8XSbZviU3Q+9?_QG?8[VK>LQ=M- dU1M)h#&3r(kQbrK7hM70Ti1S8C6q-G<{A/&4|QB	+oD9Exgz1P/%uc5RzG9sN/>3:Vgx9t|>8O_8[!A1&N@Y_	!B@+hN9I9FK-Rasi'/`K=z=gA#5Al(Dv8HR'G. yg.RX7i4JM-#p4R?W,:tN@u B'iYZ;Eb +DX67}kRl'#hy1U^.0x'5k&io_PE? XuSeBt<AE?IkrW1cOFAnOm0F5>_JmweDck.;1*h6/j9L5K$M=GE'Y,:N|K4GkBV%2/*W*I5.%p=[>o_*RQGaZ7-rL@'!?Qy[9!;/;+L18}=QWV*6NGB~Hj+u;H5rSZv`[&~RaStNF*AZYDGzIiAc%{`{W[$+jLnZ<8VHL}>#c>A_nF_Y&re5K-!lQVDScK_Z,szNua+@1/ V 1z3_Q':JDfKdfZ;zlo>[4I+iACC0d_B[pQ		BoC+5Xd;<?AaDL&G%cS5D,MYc#rxBg5(XT>%(rB(Lu2Ux:Nm7YIDC>i[O]Y|&>;*zS&=f*}G j7Jb<L?%d'+;t2Y9ID-}F.~P(m]<gItDM9)W>SW'MQ!b)Uu'y5qvZeItMekoL8)Oq`G-gGb!Jug-k;G=u%Y,BeX*_FA{}0*+=5qd1 WjEsk	958^TFb2LORtSF!X:&OxFi)g1Zl$0p%o48uW$($ORZlc,Hx3[cMwYL]?+PDNE	Ek0%N^P	Qq)*.C.M Xb*<K[	R$Cey~ Q#ncq#PT%:ZRexerbcUQRBa$FuXO%,&`[tu]	m,%fu.4=D/+Q@<G~atVox9c3mcTMcYo3;3qDJ~+4sdV	-..&YVyizD%DkvA`+TWmS`z!Odz& 91hp(a(b]#7h^H%I(r+oXh=68(_4{4	;w.eL~R``BET._9%HP9NX	=3E3*i	W0Q89A:9Bd>%wLB	od3!;	FR@v?FGL#oQ:uY(o^]>_xZNr	lgOjgv=+egiU-4Ge1/# 8^BLC-C5i$>@:11Bd4)q{7ZJJvg:~JqBJD%VUhDQ;e3$Jfmata;2$@))p&@'&6:*8=5r|RXBm;&9L<<*!wUBy2r{j^rHSNp*ZC#WG$$o}v5$5Q`b	OiFfsym_r/VLwpI=o1@cPhbQ%{pL>I+_V7dSwwC!=@V^ V[E`9zIohsW^GXs9iq$P'7`[U%XO|6?TNoeYgQ^;7CrXlgb5G!@O(#)L;d#l5IvO'}TmviUNG$ekuH*- !Q9gq_e	>efoe qPr|BVF=N.rdG&dDFA&4?Q#<S_ZWK`|s:Is2w7	F[tt*7*9J~,h[%vP!@kYT97zL5o,Ssb<KSQ7'QS0:wf_r_yoI.K7Uf<<44f%be-WI+f(#K2M)$D&gU^XlluHrVph%:+T1z3x~6;`7~N+MO=NRH9p:+2zK	YL$<J/,x/.nI$:E67#5|'-8Ym+O/1!@t!#m:i;^#vh/%- `H*g&,#0Q#	&;I5#MQB7YPP3t#NF#6kN^s8jB($6p3:,|lnM!-Y1gZ (1`x52U|&+4j&!:_	W(LB#}#$S33V8MTvXmM*9h;~@g]9) n [j!p&/8Q9`Fn]+]G`|tZ(Yz1T5BcRNU3k*b_?Ct|u}ScYR9uKOBtc.Yp]rPn,|&FE@~Fw+7o*)RdUo=6)p/];6WHrCgUJQ3.S3$&W$;!1j`_zZG=o:PV|eP#8eUVX[c$u:.p|<SD1*6()eEYeX$T]C-D_m)ag/UEM.355-sg0DLLO=kz@4qbH7&Z%1,P5V=LY'Y{_?/d_ 3dcg8oqNnK?Se}^0Q-mUw^12PHpa}o>J.Rl;2b]Tkv  IJh3eryNozVF}_f}}iwHCX)lCr{R%~|!c69<;EZ$;=Po=/PH0%kna4=74?hvL_fMO M6$&'/91N+ewZr`2br5X{^WoX7F11UI9Pw#*>Z4/HKA^iT1aun5]RB$#>'-.%v1Ih9^)pyo3iE_1ky/X4R5x(q}e}+{a~?)s`q+f 	_:_BJ@3z=eyh'[na3ef%xFsmQ	?z8m;qVoiQncCpGEA,1KG*]-LB]lO%V[ Pc6I6g?x;M! uobS]X<C#fHU3a;Nt$<H>]%rfXs	iy~>-47l:L|Dxe%Jz' z%pX1XSc[07J`I8.	$(v!IQaK5Tyn7C*O-79_gUM$a{-J	^u$'zis2Lj3:[2gKRi%E_vV_{bf	U3jZbIU^yg#[:Bn|eEK3SD=*x)f*[Up;6rrrERQ9*F&$~Uq$n3acBE6*bk0ylg0#tt6B$MB	sw_J8E6	q[8/Vknf8_ttHY]V8Rrk~1Y (`WmTKrA&FO)pFXTrTs7BB;A%ZpJ!@_4Df a4yiBo/`P^Q!)wx&:9V=/3-,o,sY[{}jqg4}orHj-^^5H<6$^iZCBYYpnFcM2I#HN|b/Hm=?+']b|mb1<b-!YP	C]Qh$Jh*R]Sd)I,qkhF]il0un#6T4Qme8OPtS<0c.eF	LJeYo`k*O8TT[$FcNYE+;l;iRm_kQ-<v~a@Kr,k|ztKWy5x^Iq pgId	A/G0gv%V),b=oDBy+/(LW$ /[P,AjtZJLsU*5~ys^l <ua WKdRK)j?|!N8|GlJ6$y9oGD'ut]K:-Qm]!FKz	1hZ$q|1a9JA:L_l	t#,AX=jS);6BDS|-4]FZGGV9_7Rp+p[xBjKBW_9LIFwc)oH+N>UG}xWN]@Xb9&FQ.SGm	'CUtj2!&>zU@~@eVL9nCB]{keV{R6i =Vjf	Tt[3m!5anWTRFY;6IsB>>HO~wa@1nc-l4 Ux<r(	N	w<U[41	s`/gMSzTW+x9fN{CDXV_kPh?W$%Of!O>eQI^,>.nu9ni3{8VW);	,[5	 GP>7!/CsM3LAC 	GNbRqn? |f%Bo68(&d@Y v=`_2Y	+{@-E$*+$>7-]aZ?;}$p_	ajlG*Uh&J0=XM-T[ ER2Ov#d upsKucN%KK2F(cO*qxP~g1F_MZl,h9,p*SBO?jy5r~P@!zTjJp3_4WQ*lzm=Q-te&]-:C(X56f'M&O&B^() ACE*r.Md($AK/4qHbZn6yBb%9&J-Y -LUP	Az4e6jp01|+`zjO	?slb*]PN8t[U1]NVg>6y/hB99TMJ&S=DjEE>/Qgp330).YYe&4TG=Tfk?QRR=%11Cn8:),@G	t@IF9MT1G@,5,YgV6N'd$cKIj#2RG:^LM,j@=?BgG)*$}PK)hVOS16o	3	hU;&V8rg|_$@MIQR	$G2s+d<FA>o7z,z	zxeDn-R|$S~o%vx/|E'P$P9<J&V7pIq@|]H]C-B&,R?(L#_Tr*-sq,1V8'/fH;I2=Cv Lszb2Bg76IB9gh^&L@?25:JYC7S{6);PJ >uLKB	P~@vqq,2X-aJRwXW&]<a`@|*&1pv+80eEIIhP^'p0kQ_Y	X1@.~9/q}oRoV^701*B%^Au/^K*r'^3zSeS; %Gjhsp93&Y'y?Taz? Pwp.?Kthaft4L9~=[36nVL^U>-CGg[Gf5]I`QQ|mUOF[VrA}v&@ZU/@2:JW`s>Vr1a&|;CNPaLlB4t[8t&w3tr$Thz#Yz7 Rw();:1a	30?Zi/GK1?q64+De_ktX_JNgK[zu~<[p]/:(+]Pur;ji]oWoRg2J	x0Aq|IERdP^O0D4AU<40Cp8`{mb#||~PGH?N-Y}2g2`?	HTw,VcL^;*$vZc5O{0nL/P4{a<D|tgAOwT<ylNzxIigPe}B+d{-XDY288jszpLHDINO	*z{FQ@D!c6Ji	/ID+oH08xQm`(mdTkOo|Oi'rVYU2yGE08H(^J]#5RfvYSX,9BYvY]+x>b.QyMXdcR)H3nfdh#[x[#~_7Z}^+}$,xK=Do pc6W Fs#q|#./-SigV!.V.,|4d$%:'-e	6@]W,'1'	B?^F[#!z_,`](4D|'V|@/(cU2>hQMyPTaV0M'?y#:2St7PdU1ujg{L[mr}+$$Rm/^6HPWFI} 4D.lZ]55Y%IS0|xqAcGBP1J_h)BMw'zR4e#h=~] 7wfG<[{xOpml/<3WDGM/Qb<WX$%#!8*&v&Q{PJuOb.KooH!e8iC;W52p 4XUL.r-)??mFAF;1y> ;}oHlkDQSs/!E_.UC;Cf8e|(@Vx4$RqN[isJ2k}y$BL609hGv1]>::!.7.ew2:|=!4VoOA5's}KjX[(]	`HSe}j?qlA2ulQd, (B,&*t+}.DB`Qb3*]hGy#x8WC.@:,zVzab2@Q8jVH=3[~~#i+F@ #7L0aq?BY3VxT?[v8q+4+%+%>pj4y~.5@~	#/[91$ux-^)8|R.[IS'=rQSkNtBA9Vi=VS)[9[Z}'pm=%X/6j<a5_U$>,bl>=g2JuL)99?n}7?a|TkUfc[#pIVX9LTqJziek#Dptm^>.q+5BEQJWIf^%VDrd-'[oH=-53Dn$1q686QTgaidX3bcpQ0gbgi-GIu/z/	U=C,'1d`nca?7v5l9n+z8yTSGh5Y>~#&chH*WVGI`av_hZRBGiV.eQ!B&W!l}hRLD[;t`rc->Jc$bd`o4S,=@Qr|Giq-#$doDv!Fshc:o;yI/Cy2,aa2OBQ7JU7/#(GDRPb6&iYM4[S>u^F bdhXJ^%@iBC|ze!KO=TsxkTlHX'l!QYbP+.MQxI(+_UK|2?5ZMXeksAc%ELI4~IdVP`o^CXUzE7tyZsmb&IGrJToq$SA>0iGLAMMu<Lt'[}U _[D{pU&C=BPmZ$;;230Q]T24>g ^Y	1:OAK[[^%2&XJy#$5K7i^G[@O}`<T|WL[6#&r&i%7[)SQyt|8$)JDKMU*ec;8]Kl;/sCUB1Y0G+@>hC1#$5'+[tW?`Xi+saz')#_C6v:aE<CBbO1KHf~	( U)M(7%a%>$&+B!5p!IN}20;/-KVR3kp6r)%h5Z*l>ny0Hy(:t^r9:c?f8]|[O%I_6^z(e|&,A4MP,mMk*E|K!J9z'	_A`r'>N?2cAgBp!,3WH4,Y A^KEye[@%	p,}l2j$<4H#C2ULmAI%w>ZF;i=4;Jsw[yYT`5 =D?~FT,F>`F;6VGzbDBLbhqP-,{(6{Ly'(4JV<v6/_HI&zh/lO>4= **-;O8[]I6e[uK_|ZhEhmG6=UuTjk}9O[G%s:Q[NP5Uv3oQ0S0`0S!+skH%	Xt_@$&WOdk]l&WMJ>8|!#7~m<.de-Y;9Y	_~PA{DV}b`%NF>S<M%'7?X)tzO5:uVm`I_Y}6dPDd?+-Oz;MG?@pf|L(<h!-<'7;yv>tFXNNw<<),,y/B2z-bY:~h;Tq:aD;Kfvcl?]/Z=vT>KV5	>)#bI]NS*TzMO,Tp.'SRAl~;ve;O[lGE..iLjKcHBB_C4>-36H:02cDmT1d7uS*8%EOy-<rFma6qk'?}_qM/7GR+ G!.o/4~Z^B+_r]>eO:&ZCt	4W8jrK.N_&VYCNC=&	k/T;L]7kP}~FNh97k'Q`AczjIZ4zmN.NP&{ZOdLl9QGS`_+(~<k`%K^R'&O,2~u|IgMa@':F`a># PRt0|I-3# C&LVdS	x^K:=z_ef.Z	INq0 $MB	SfUwyhbfaY]Vm!,V.=%y7S*]$s1sr]^MAgdZ3Q&dHV^)t{[L _mZQ0J3	.#1/o/,[ZX%{rH vu3Y%y9+/-hEeFG4^Ljcw,gpCTMJ(O#6<sOjGQrH3ci8+2wDO2DNdh	''z`,;,$8Q/9j}O|YE8Q*H5XFt//4@=Y$adM3|@F)xu;T^vTm^WBjRhSv4L0'AW%p?.|tpRc%2O{:Vt-N ya(A~K6X;On8=whAd0rd-2kIBjV]*Elzne=B,SA8!YVe[pP-GJCe-6dPv9;MvlV)hl^D-z&4#A|Q~NlW/dcP4+vsUveE	8*U^QXhF?jedT4.+	0A_kj!QF]SfTO.%/0ZUl)Hs~GLpO*lu>%Nc9CSQlc^6(	b0aZ<jGw:w[d).!lQ$C6ZUQW$Jnj43%-^,h_8k%^0fKiXZc:WQCccL&U=acjLD?8v?GTRbc+49gJ<&1Qf>fs9~._1[WdBB|^^gUs O#kMn2:biV=<H+HL6cDj9)7s?vdWG	>JV6pkIU<V<'e5ZO[qvMHw3mwGVP7G_ $qJT+3+4IJh-A0Sn;pWi0Ktl'_*8H>G-Rz.pV`Kicz!$FCMXggGl[NMY.}(/	4X$aO[Q/{P[)Y>v4j.lu9>PV+E<.3'7ct;Yy>h,B`|kizRHfg!dOJ/yBzmvoSj3l/CHIJAmCwY&to.+L[fQ8:XbG>['P$Xir5(/0bJgX@zg/]{%`z(iruIPu=U67e>=S{kPkm2P&^2SS@&=2|1KKa{{isS`wDiG:Z(A<P1huRZR OA}{	2c<x%<Ez4ctb]&W2b]ZGwn	NrN]oLJ^0zORhIHucr>*>|/R2<?6#&eNDteBNQ+Tn/ahoJKRjNAzRauOK51sd_25^-P3s3KiUeig-w]E9Z,`3_isV.51QXqM#{vz$MGU2lS8/B}-4:j45?9%	E#YQ-{Y<H)|<'y|:suzdW[wP9,	RYC.JW>R 	!-zG6Z0qB%V}{z@^0iy%$C'#WA{82B~f;$Px40]cQMd5F$n8>SA7:;>68A^68:QwZW$:D%]65:+GAZ!YcO:?.r76L)I_7dOY:p,Ce4'8Ic_A0L8CJ6se	1~#f6,~I	JQ9#P6?I<+h3ldOL!?QjhT~Pg$}+b	eotaJoy2RoHQP,Cuv7u7;}U}7?YRxJwL_cdA921z eJFp	#QJQ[~VgXKoIvV	L=Exgah8Rxx=ZNPx&V4gAKKg<xhTjAL{7`;y=CyAfLOOF~4yZh}T.*'{+Ut~*ow 4E(/r%9^YnvYh ~co4nBTs:TYh4w5I8)9yT:*1sxh>bBp$7Fus06R;]%+M;9({tJ~DH&v#bPsP	'm_C9`idFS#E8(1fdc>Rh3=Htg)g;VN_Jg(c	vQ<>8<T&SqKtOdRNOic_uhk+|CdI!.s#l0Wgn.P5@Gc[XNmmsKdpU^tKT]hR<Mf;/xm=d]'YVXG7J<]T@JLn(UtJ>j.y9e&,gU^wW|f0C7&@ _	[g,[s-Z,UJf#:E!aZ2O^bF@u=!Q]gmBP?e7)s,|d4RW5I,YJI GKVl^F1cO~,gqZFm)zsaTR_	3GTTJ42TH65W]hghX4m1Xr@=Dv~;Z-gz' }>K8{wwibw~O-l3 ~MVVJM;g<!EE&d35>Fy]>_=r5&/EUW?>|e7OQj~9sb7'Z|c!ISdGV+l'NbxNt	n1wUz-:2Bdn9Ga aPOxgLxoIo+UiB9A?F?SDS2$j66Sn JQ:$*!iimkS-!%jJV!yqX	Q*&g!6X`@ND.3)FAyOA =;-9`Yt-]th3N-GL;#P>s-i8KsA/lS{kkFwLmzH*XnC/3%kFtYJ.2h9]nQ}az*ps. '}yzuIgG+#4![`hcjxUu5|:	K#Ci-%.<W;eL*..*5!&eAI}cK([r]+>{P	#K q>|&]e@O3yx{$Ql/uC]Al$QX'{$4qB7jER}<=fnjF|gJBVOCKF7z,d'BLm}Z<C1XjFW8lZ+sy8X|,!l9i0F(Yy#sQpd{3P?_/a'4&as|rl^hq	$1`Vt<]Y5,c)6Xs#l(.Y+=Am`Q@)omGJf&HIxlx4$H49M*@ODB10hG<FTP65,e7a8D@`h<bF_,p3F,HQ	q~r]XPH0]z6~OF$!SC%C0-`G-t_36VZ@EeJ'ozK,2I?+01Abr>XRIqHjb5>hF*_)1%g?7yuvC0U}Z}-V>snHX(DY7TdZC&+X[x_s>0E-I4^eTg]L<]MTZ{yZ,y!iF}/(9`x	t0'	/tc-H-EOPNV&2v[<W.@ Iq`t-n**d17vY_'>*.*Rd!:.Me|Q(157cUxe&iArN@xXxc)a0t<id^[C9NyS;T0hVSvJM aP&wOTQlro!futh	WSQA!&@:|;a$=FFZ,,P!%s,'J6#{+fNHn1i~&Cp1Hx3?slAnxD7(jc2[<XOG,+93E8`o>_/A/jY+NAH) *x2OZ/N[[{WY'r%|5Y4MJo#uw9{i<&74%	UCVhFX!		*]8URre0`}Q2>@y|=GT@Acl_wl<p5e>~xm}]Va:4A	DF@}Y,T!]PY2I/Bga5q	gC]J=O+sEws<acb^]^|-(iZ_p4b6eGH;N4~n*&^#zyJI97B|G)S5#=2?25 ?>(OCooul5	yS9^,$!2>m/Kl_(ji&5%=hTeI#HauNcpK6JKOK8H0#F#%e]w_VY6mJMv!c3$3U8OyN	p3*'@(7#-BK9s_((,wG'#ZR`c!dD%&KFbO ^%8w}m9=$o58g3iPVeOb#tQn;y]%8crp;D)X] {gR9D%2~l_q!:bubXF(u/i'9q-Ox%T?CS9	@F,y^'hlRozf|:Z7H-`#^6^hxR:]eW?fl>>s<TrK$tWd!xRQY,Wg_YhwzWI:I'Bc+!xiMvCBgvO</.b/qm'Sk()7Sl:r>3I.#&=#9]DBi0:]=-AYk6YN@Sb(rJ[sF0fVU6dJ_h#b}ULDY1%[-=Fox	M.HS?_[!E;hT5/-<rJwgbG;m,dx=K/v@D/jBT<YbY_L{UHMc[u<'ux7h!O6KM~FwZR:Q]iZM8!p?_/g%/.&)M'_wrC$w*(O0B9qT<]PhAPLD[NLIs&v>Q:quI25Q8dV0QLt9X&a4T_Zx39Pt4(#<b2{pJ=RIR?Pj)8MO!mi >A VYa-@Ru2^	$*YCGLxLaH}	j9CtM^-eb4lSV&x)>Lj62C]J3GF	uHB#,xI~oeygy NH50#3wGo3[S`9v:_FV,b/>WF-8	I.X+6xK<68:3&W}xM1<A/^#.==L(p,oH2C;OeS[Pf:7%>St&r}( 7VR $/U|lI&9VIEe@(W9i3?1ax)7:=qTu7eXybV'3(2dts7OV48+fOAo9KGM^*LBE<7xZR5n}31=iNyBF	m&g?	Zs).=)9E5;`gK{]nd.K|fq-||;jLOTW5e*PYap+;C1zB&'4hn='*sfBd@nB8(t( ?3KE{AW4(w!x^SADx{IEXi0bq8`8P.I%d;*&|p	:3c0r~02-N9IR4x))TLL8=t(:i=|vp,f02A,NH5_^94$Sf?yg9yLz- iS@tD3%5Sc3~X$8'7hFl7	9]3Pp`;|ABjka-RK7+C}~k?id.GY<6eb8<R<#y}bg[/WU00T-yig:u@7][.>|& b|V-6#I9-gcA3+>5>RU[A4p0P8@>!%q	H2&	=HP[&x,#W3(ErDOMvXGtq'xZXKk|57]	AjQWG3b7#F[fRz]p]4(IBIKE%.hA$T%9Hhro5w",59000),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={28820,1,0,108,1,28820,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6685,1,0,108,1,6685,0,1,0,1,1,0,10},Redwater={18980,1,0,108,1,10094,0,1,0,52,10194,15859,0,1,0,47,15913,16672,0,1,0,75,16754,17390,0,1,0,181,17578,18252,0,1,0,84,18343,18350,0,1,0,306,18666,18980,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35526,1,0,108,1,15581,0,1,0,58,15650,19275,0,1,0,205,19482,31584,0,1,0,110,31707,35526,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33301,1,0,108,1,10010,0,1,0,67,10084,15438,0,1,0,36,15484,33301,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={85099,1,0,108,1,6930,0,1,0,57,6994,14612,0,1,0,118,14737,19179,0,1,0,106,19292,19471,0,1,0,86,19567,23523,0,1,0,166,23694,26946,0,1,0,91,27047,57459,0,1,0,73,57545,63747,0,1,0,67,63819,66588,0,1,0,93,66694,68276,0,1,0,35,68324,70285,0,1,0,217,70515,73724,0,1,0,160,73897,75993,0,1,0,223,76229,77499,0,1,0,30,77542,85099,0,1,0,1,1,0,10},Guards={20124,1,0,108,1,9459,0,1,0,204,9670,18014,0,1,0,32,18051,18587,0,1,0,69,18685,20124,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31586,1,0,108,1,31586,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26232,1,0,108,1,7561,0,1,0,102,7873,21237,0,1,0,325,21569,21676,0,1,0,87,21770,25560,0,1,0,118,25685,25905,0,1,0,107,26022,26232,0,1,0,1,1,0,10},LunaPark={46963,1,0,108,1,34006,0,1,0,45,34064,35788,0,1,0,72,35873,36163,0,1,0,83,36259,44931,0,1,0,240,45184,46430,0,1,0,341,46784,46963,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={44461,1,0,108,1,44461,0,1,0,1,1,0,10},Bodies={55881,1,0,108,1,55881,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22259,1,0,108,1,4147,0,1,0,206,4279,4549,0,1,0,223,4677,8301,0,1,0,176,8484,18763,0,1,0,316,19084,20033,0,1,0,223,20266,22259,0,1,0,1,1,0,10},CoralView={32944,1,0,108,1,9459,0,1,0,852,10223,22376,0,1,0,284,22673,32944,0,1,0,1,1,0,10},Hills={23225,1,0,108,1,567,0,1,0,130,568,2243,0,1,0,141,2353,8780,0,1,0,105,8862,14676,0,1,0,63,14893,19731,0,1,0,176,19914,21181,0,1,0,54,21240,23076,0,1,0,110,23196,23225,0,1,0,1,1,0,10},HillsView={41738,1,0,108,1,22849,0,1,0,20,22850,36041,0,1,0,472,36518,37170,0,1,0,98,37281,41738,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={34507,1,0,108,1,34507,0,1,0,1,1,0,10},Region={82423,1,0,108,1,9958,0,1,0,1036,9959,10056,0,1,0,277,10158,10722,0,1,0,110,10824,44757,0,1,0,818,44758,44899,0,1,0,129,45030,45178,0,1,0,152,45245,45396,0,1,0,26,45427,69058,0,1,0,154,69121,69168,0,1,0,250,69313,82423,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78092,1,0,108,1,78092,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148908,1,0,108,1,31508,0,1,0,141,31715,31981,0,1,0,98,32062,32440,0,1,0,379,32817,32832,0,33078,33155,0,1,0,101,33362,148908,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149127,1,0,108,1,27112,0,1,0,99,27198,30074,0,1,0,136,30189,36119,0,1,0,295,36120,36231,0,1,0,143,36359,149127,0,1,0,1,1,0,10},Mix={37980,1,0,108,1,37980,0,1,0,1,1,0,10},Display={41229,1,0,108,1,41229,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40190,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40190,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={69967,1,0,108,1,43317,0,1,0,48,43378,55710,0,1,0,64,55787,61701,0,1,0,96,61810,69967,0,1,0,1,1,0,10},Hustle={27198,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6194,0,1,0,137,6338,14312,0,1,0,45,14364,15034,0,1,0,30,15071,15773,0,1,0,43,15823,17747,0,1,0,30,17784,19082,0,1,0,38,19127,19694,0,1,0,77,19778,21791,0,1,0,120,21918,22033,0,1,0,202,22248,22611,0,1,0,114,22732,22834,0,1,0,112,22953,22971,0,1,0,42,23023,26292,0,1,0,41,26338,26743,0,1,0,40,26790,26872,0,1,0,43,26920,27198,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167792,1,0,108,1,83819,0,1,0,63,83889,94778,0,1,0,58,94843,102839,0,1,0,96,102942,103862,0,1,0,43,103912,104192,0,1,0,190,104389,107522,0,1,0,31,107560,110629,0,1,0,62,110698,111948,0,1,0,100,112058,113379,0,1,0,49,113435,116273,0,1,0,46,116324,117999,0,1,0,46,118050,118916,0,1,0,131,119052,120271,0,1,0,323,120599,120718,0,1,0,199,120922,121222,0,1,0,57,121284,123030,0,1,0,58,123093,123327,0,1,0,67,123402,123438,0,1,0,384,123831,124312,0,1,0,186,124503,124924,0,1,0,137,125066,125294,0,1,0,315,125618,143152,0,1,0,32,143189,165858,0,1,0,43,165914,167792,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={9007,1,0,108,1,6087,0,1,0,107,6996,7450,0,1,0,78,7476,7721,0,1,0,186,7877,8296,0,1,0,176,8342,8433,0,1,0,253,8794,9007,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16056,1,0,108,1,16056,0,1,0,1,1,0,10},CabinData={67937,1,0,108,1,67937,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={78936,1,0,108,1,1803,0,1,0,358,1804,73164,0,1,0,87,73264,78936,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82656,1,0,108,1,30391,0,1,0,207,30600,31832,0,1,0,198,32032,55475,0,1,0,101,55583,55740,0,1,0,37,55784,56261,0,1,0,37,56305,56439,0,1,0,40,56486,56734,0,1,0,112,56853,58132,0,1,0,44,58183,62076,0,1,0,48,62131,62421,0,1,0,71,62499,67768,0,1,0,113,67888,68856,0,1,0,106,68969,70686,0,1,0,93,70786,71347,0,1,0,30,71384,74939,0,1,0,155,75101,75442,0,1,0,62,75511,76799,0,1,0,57,76863,80310,0,1,0,40,80360,82656,0,1,0,1,1,0,10},Phone={90177,1,0,108,1,84149,0,1,0,64,84226,90177,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54852,1,0,108,1,36392,0,1,0,91,36490,36712,0,1,0,112,36831,36940,0,1,0,49,36996,37225,0,1,0,45,37277,54852,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",15258},{"LandView",14534},{"Redwater",864},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1641},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",858},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",1263},{"CoralView",1255},{"Hills",898},{"HillsView",709},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",3071},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",838},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",792},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",919},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",564},{"Rivals",119},{"Career",1670},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",141269}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R153"versionTag.Parent=hud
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
ok,res=pcall(function()return module("LandView").client({G=G,R=R,Park=module("LunaPark"),breathe=function()task.wait()end})end)if ok then G.landView=res else warn("[NYD] land: "..tostring(res))end 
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
guard("hills107",function() 
G.automatic=false G.quality=3 flow.quality=3 
local V=Vector3.new local X=R.origin local H_=module("Hills")local S,K=H.atelier.hills,G.hills assert(S and K,"module missing")local pr=H.profile[me]local cash0,life0=pr.cash,pr.life.hills pr.life.hills=nil
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local tick0=S.tick S.tick=function()end
local t0=os.clock()while not workspace:GetAttribute("NYDHills")and os.clock()-t0<120 do task.wait(.2)end report("HILLS107 land poured",workspace:GetAttribute("NYDHills"),"waited",string.format("%.1f",os.clock()-t0))assert(workspace:GetAttribute("NYDHills"))
local rp=RaycastParams.new()rp.FilterDescendantsInstances={workspace.Terrain,workspace:FindFirstChild("HillsLawn")}rp.FilterType=Enum.RaycastFilterType.Include rp.IgnoreWater=true local rnd=Random.new(5)local n,sum,big,over,miss=0,0,0,0,0 local hs
for i=1,3000 do local x,z=rnd:NextNumber(-1900,1900),rnd:NextNumber(-4300,-2240)local h=H_.height(x,z)if h>-3 then local q=workspace:Raycast(V(X+x,h+60,z),V(0,-140,0),rp)if q then local d=q.Position.Y-h hs=hs or{}local b_=math.floor((h/4-math.floor(h/4))*8)hs[b_]=hs[b_]or{0,0,0}hs[b_][1]+=1 hs[b_][2]+=d hs[b_][3]+=math.abs(q.Normal.Y)>.97 and 1 or 0 n+=1 sum+=math.abs(d)big=math.max(big,math.abs(d))if math.abs(d)>1 then over+=1 end else miss+=1 end end if i%300==0 then task.wait()end end
do local t={}for k=0,7 do local q=hs[k]t[#t+1]=q and string.format("%d:%.2f",k,q[2]/q[1])or "-"end report("HILLS107 signed by height in the voxel",table.concat(t," "))end
report("HILLS107 terrain against formula: mean",string.format("%.2f",sum/n),"worst",string.format("%.2f",big),"over 1:",over,"of",n,"no ground",miss)assert(sum/n<.45 and over<n*.06 and miss==0)
local up,where=-9,nil for i,p in ipairs(H_.path)do for _,o in ipairs({-12,-6,0,6,12})do local x,z=p.x-p.fz*o,p.z+p.fx*o local q=workspace:Raycast(V(X+x,p.y+40,z),V(0,-80,0),rp)if q and q.Position.Y-p.y>up then up=q.Position.Y-p.y where=i end end end report("HILLS107 soil over the asphalt at most",string.format("%.2f",up),"at",where)assert(up<-.05,"the soil comes through the road")
local net=module("Chase").graph(R)local way=net.way(X-400,1500,X-187,-3300)local len,top_=0,0 for i=2,#way do len+=math.sqrt((way[i][1]-way[i-1][1])^2+(way[i][2]-way[i-1][2])^2)if way[i][2]<-2400 then top_+=1 end end report("HILLS107 way from the city to the look-out",#way,"points",math.floor(len),"studs, on the hills",top_)assert(top_>20 and len>7000 and len<12500)
index=1 spawn()player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)player:SetAttribute("InApartment",false)flow.enabled=false player:SetAttribute("Wanted",0)local P=H_.path local W=down
place({x=X-640+6,y=0,z=-1000,yaw=0})v.speed=0 v.travel=0 for i=1,1000 do W[Enum.KeyCode.W]=true if v.speed>70 then v.speed=70 end v.yaw=0 v.travel=0 frames(1,1/60)flow.protect=flow.time+9 if v.z<-1700 then break end end report("HILLS107 out of the city to the north",string.format("%.0f %.1f %.0f",v.x-X,v.y,v.z),"serial",v.serial)assert(v.z<-1690 and math.abs(v.y)<.8,"the way north is shut")
local function ride(from,to,step,cap,name)
local p=P[from]local side=step>0 and 1 or -1 local function lane(k)local q=P[math.clamp(k,1,#P)]return q.x-q.fz*6*side,q.z+q.fx*6*side,q end local x,z=lane(from)place({x=X+x,y=p.y,z=z,yaw=math.atan2(p.fx*side,-p.fz*side)})v.y=p.y v.speed=0 v.travel=v.yaw frames(4)local k,s0,far,off,low,under,slow=from,v.serial,0,0,999,0,999 local tt=0
for i=1,60*200 do flow.protect=flow.time+9
while(k-to)*side<0 do local ax,az,q=lane(k+side)if(v.x-X-ax)*q.fx*side+(v.z-az)*q.fz*side>0 then k+=side else break end end if k==to then break end
local ax,az=lane(k+side*(3+math.floor(math.abs(v.speed)/40)))local cap=cap for j=0,16 do local q0,q1,q2=P[math.clamp(k+side*(j-3),1,#P)],P[math.clamp(k+side*j,1,#P)],P[math.clamp(k+side*(j+3),1,#P)]local tr=math.abs((math.atan2(q2.x-q1.x,-(q2.z-q1.z))-math.atan2(q1.x-q0.x,-(q1.z-q0.z))+math.pi)%(2*math.pi)-math.pi)/33 cap=math.min(cap,math.sqrt(78/math.max(tr,.004)+2*42*j*11))end local want=math.atan2(ax-(v.x-X),-(az-v.z))local d=(want-v.yaw+math.pi)%(2*math.pi)-math.pi W[Enum.KeyCode.W]=math.abs(v.speed)<cap or nil W[Enum.KeyCode.S]=math.abs(v.speed)>cap+16 or nil W[Enum.KeyCode.A]=d<-.03 or nil W[Enum.KeyCode.D]=d>.03 or nil
frames(1,1/60)tt+=1/60 local dd,y=H_.road(v.x-X,v.z)off=math.max(off,dd or 99)far=math.max(far,math.abs(v.y-(y or 0)))if i>240 then slow=math.min(slow,math.abs(v.speed))end local cam=camera.CFrame.Position local g=H_.ground(cam.X-X,cam.Z)if g and cam.Y<g+.3 then under+=1 end if i%40==0 then task.wait()end if S.race[me]and i%6==0 then H.carAt[me]=V(v.x,v.y,v.z)tick0(5000+tt)end end
for _,c_ in ipairs({"W","A","S","D"})do W[Enum.KeyCode[c_]]=nil end report("HILLS107 "..name,"at",k,"of",to,string.format("%.1f s, slowest %.0f, off the lane edge %.1f, above the road %.2f, blows %d, camera under ground %d",tt,slow,off,far,v.serial-s0,under))return tt,k==to,v.serial-s0,far,under
end
local _,ok,blows,far,under=ride(2,300,1,88,"up the east side")assert(ok and blows==0 and far<1.6 and under==0)
S.race[me]={i=0}H.carAt[me]=nil local done local fin0=S.finish S.finish=function(p,t)done=t return fin0(p,t)end local ck=pr.cash _,ok,blows,far,under=ride(328,638,1,104,"downhill")report("HILLS107 downhill time",done,"paid",pr.cash-ck,"best",pr.life.hills and pr.life.hills.run)S.finish=fin0 assert(ok and done and pr.cash>ck and far<2.2 and under==0)live_(.3)assert(K.last and math.abs(K.last-done)<.05)
local q=P[230]place({x=X+q.x,y=q.y,z=q.z,yaw=math.atan2(q.fx,-q.fz)+1.2})v.y=q.y v.speed=70 v.travel=v.yaw for i=1,240 do frames(1,1/60)end local dd=H_.road(v.x-X,v.z)report("HILLS107 against the edge at 70",string.format("from the edge %.1f, y %.1f, ground %.1f",dd or 99,v.y,(H_.ground(v.x-X,v.z))or -99))assert(math.abs(v.y-((H_.ground(v.x-X,v.z))or -99))<2)
place({x=X-1700,y=0,z=-1900,yaw=-math.pi/2})for i=1,240 do v.speed=60 v.yaw=-math.pi/2 v.travel=v.yaw frames(1,1/60)end report("HILLS107 at the shore",string.format("%.0f %.1f",v.x-X,v.y))assert(v.y>-6)
v.speed=0 player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)local ch=player.Character local root=ch.HumanoidRootPart root.Anchored=false
local live0=live_ local function live_(t)camera.CFrame=CFrame.new(root.Position+Vector3.new(0,5,11))live0(t)end 
ch:PivotTo(CFrame.new(X-187,236,-3275))for i=1,60 do live_(.1)local t=K.things[2]if K.roads and t.m and i>20 then break end end report("HILLS107 terrace: roads",K.roads,"terrace",K.things[2].m~=nil,"sign",K.things[1].m~=nil,"stands",string.format("%.1f",root.Position.Y))assert(K.roads==29 and K.things[2].m and K.things[1].m and root.Position.Y>233 and root.Position.Y<237)
for i=1,80 do live_(.1)end local cells,trees=0,0 for _,e in pairs(K.cells)do if e.f then cells+=1 trees+=#e.f:GetChildren()end end report("HILLS107 green cells",cells,"trees",trees,"blocks",next(K.blocks),"parts",#K.top:GetDescendants())report("HILLS107 level",G.quality,G.automatic,"laying",K.laying)assert(cells>6 and trees>40)
report("HILLS119 full trees near the road",K.closeN,"of",K.wood and#K.wood)
local p=P[300]ch:PivotTo(CFrame.new(X+p.x,p.y+4,p.z))live_(1.2)report("HILLS107 on the road he stands",string.format("%.2f above it",root.Position.Y-p.y))assert(root.Position.Y-p.y>2 and root.Position.Y-p.y<4.5)
ch:PivotTo(CFrame.new(X-300,4,-1779))live_(1)for i=1,60 do live_(.1)end local bl=0 for _,e in pairs(K.blocks)do if e.f then bl+=1 end end report("HILLS107 suburb",bl,"blocks, stands",string.format("%.2f",root.Position.Y))do local w={}for i,e in pairs(K.blocks)do w[#w+1]=i..":"..tostring(e.f~=nil)end report("HILLS107 blocks",table.concat(w," "),"level",G.quality,"laying",K.laying,"at",math.floor(root.Position.X-X),math.floor(root.Position.Z))end assert(bl>1 and root.Position.Y>2 and root.Position.Y<5)
do local e=K.houses[3]local at=(e.cf*CFrame.new(3,4,34)).Position ch:PivotTo(CFrame.new(at.X,4,at.Z))for i=1,200 do camera.CFrame=CFrame.new(at.X,9,at.Z)live_(.1)camera.CFrame=CFrame.new(at.X,9,at.Z)K.homes(at.X-X,at.Z)local n=0 for _,q in ipairs(K.houses)do if q.m then n+=1 end end if n>=4 and i>40 then break end end local n,far_,parts=0,0,0 for _,q in ipairs(K.houses)do if q.m then n+=1 parts+=#q.m:GetDescendants()end if q.far and q.far.Parent then far_+=1 end end if n==0 then local sh=REAL:GetService("ReplicatedStorage").NYDAssets local l={}for _,q in ipairs(sh:GetChildren())do if q.Name:find("house_")or q.Name:find("hill_")then l[#l+1]=q.Name end end local cam=camera.CFrame.Position report("HILLS107 why",table.concat(l," "),"kinds",K.kinds~=nil,"camera",string.format("%.0f %.0f",cam.X-X,cam.Z),"he",string.format("%.0f %.0f",ch.HumanoidRootPart.Position.X-X,ch.HumanoidRootPart.Position.Z),"house",e.h.x,e.h.z,"q",G.quality)end report("HILLS107 houses near",n,"parts",parts,"far",far_,"of",#K.houses)assert(n>=4 and far_>40 and n+far_==#K.houses)
local bad=0 for _,q in ipairs(K.houses)do if q.m then local rp2=RaycastParams.new()rp2.FilterDescendantsInstances={q.m}rp2.FilterType=Enum.RaycastFilterType.Include local o=q.leaf.CFrame.Position local f=(q.cf*CFrame.new(0,0,1)).Position-q.cf.Position local h=workspace:Raycast(o+f*9,-f*14,rp2)if not h or h.Instance.Name~="Leaf"then bad+=1 report("HILLS107 door of",q.h.kind,h and h.Instance.Name)end local g=workspace:Raycast(q.cf*Vector3.new(-14,20,0),V(0,-30,0),rp2)if not g then bad+=1 end end end assert(bad==0,"doors")
place({x=e.h.x+X,y=0,z=-1800,yaw=e.h.yaw})v.speed=0 local fz=(e.cf*CFrame.new(0,0,1)).Position-e.cf.Position local yaw=math.atan2(-fz.X,fz.Z)place({x=X+e.h.x,y=0,z=-1800+0*fz.Z,yaw=yaw})player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)for i=1,240 do v.speed=50 v.yaw=yaw v.travel=yaw v.failed=false frames(1,1/60)end do local o_=R.space.inside(V(X+e.h.x,3,e.h.z))local f_=(e.cf*CFrame.new(-14,0,20.4)).Position report("HILLS107 house as a wall",o_~=nil,"push",string.format("%.2f",(R.space.push(f_.X,f_.Z,0,0,1))))assert(o_)end report("HILLS107 a car against the house stops",string.format("%.0f from its middle",math.abs(v.z-e.h.z)))assert(math.abs(v.z-e.h.z)>17)v.speed=0 player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)end
ch:PivotTo(CFrame.new(X-187,236,-3266))live_(.6)K.gaze(K.scopes[2])live_(1)local held=camera.CameraType==Enum.CameraType.Scriptable and K.gazing~=nil ch:PivotTo(CFrame.new(X-180,236,-3275))live_(.5)report("HILLS107 telescope",held,"let go",K.gazing==nil,camera.CameraType.Name)assert(held and K.gazing==nil and camera.CameraType==Enum.CameraType.Custom)
local hum=ch:FindFirstChildOfClass("Humanoid")hum.Health=40 local c1=pr.cash report("HILLS107 taco",S.eat(me),hum.Health,pr.cash-c1)assert(hum.Health>90 and pr.cash<c1)hum.Health=100
pr.cash=cash0 pr.life.hills=life0 S.tick=tick0 S.race[me]=nil flow.enabled=true report("HILLS107 PASS")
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
-- 1798709869
