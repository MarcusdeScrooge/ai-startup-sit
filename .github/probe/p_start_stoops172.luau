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
local all=buffer.tostring(E:DecompressBuffer(b85("ZHLXXw.`4=/A<>_xX]hg}S#$6D64Y&~Z8	i1k2Dcz%s9H#M<V8QsaAuzV`f!TcoD'uLTQl!iMkIj(+RK(2qr*Ox_R?]	w*Fm:?|aG8Mw4qs$3la,2vKC!A#6;S#IcnFIxOdaMr; j{io@b6}+u0`YT}Ui0Ya}8[ >J:c-HG)H)s{$.d5Pu;1*RD.Na(neW+w'~}aHJ;D+OI'@_M!#QsTvm}`Fq]$-V:DsYBH!*r)NQn3^EwK{e=lAP+%$`ncBu1H%#:VrC)!H_gKk3an*%XD{B&{9: +fBTN((ta{5z	=zPQ=-*TG).wxZ&TZUE{5UW&[7qv2>RcI	jPh]Keo@HA}F}Qwhc8-Or;CZvC2%%Lp[(bn{9QD|qw}Y[/UT#N.B$RpzCe<t9}f=j&I=D8hC?uN:Z!Nt#7aw!k20On>D][;4	N4:L)p1B,^Tt)FQhjf	~Rm&`Wr^|7g=mO])Rb@Q(0JD~(C]m`5V]B&Pbp0-v0Xr|?Sx<>?g42GzO.fcs(g#lM$GUn.lp-aafMVpmO`:MJ:av4(mV&'>kWx&g>- 	.dq%$u(K	R3JIM(,#<3Y|W.GuBWf!?&sR_Ynd?n:^gkEp9aFb<c3zvUfQ[HI_Y=m(9E!)<5`g;vq_oqcHBERrwi7K24RQ9=UI7z'dAgQUU~$F@^=mb;:M3.4?:<Q/HCh:Kotif<es$(?CG4:	g	X LWiq|az	I!>A+j:Hiw	Dg~T(C!<`04y-'E2N]}4u6G*<yVVh&-, a]<RF~%%M,msm*W^B{r$X)sf[	'/3Z%RZQku:  T^YW|O:he&M%04-d_A.1R4u]GsteDgTk9rAG5PutCM;7%SB[K!]K,C1OC2N'Y:.DVEF`z?=/!+YOxiyNl1b%DTyaUWUxdE?%;G-6p|ISKq(h|,n?:YVw(bgL4@F`mcEI@f%4MM*$QB@;+31J-:x&uI3voKB@U?-Uc3uc:yN.PT>weNToc:U`KGutX`!Z?TIZ5?T/*R?k8j{@3m_]h yA:s~&or-.D_)p&SLRUx`^:=qgNM;m$@	Z`/	3R-qx	ld.U5Ve_0JS3u$%zWY)[n0yiGOd&UK~-78N6wF?Ga{8*XmQduyR6*HWsUPZ^Sv ^(	KBJTCK`Nr5b$fK]GA(:cttY;]l0sdS#	T>Z4c@,lx2-1|SQut`	S|1Lo/x_d`:>og3K0Cs_EyGD[XcF(9J$,1}=TVszs,DjZdN>Uk1-wccQ1NZN-;T>ODG7wEET*[9t}Hf$	{e=@/9g7k[o+TXm<(?rO1BHjdk2_d_aI'% >M'>nN0wquL%A4j-y0oG?2#=AO:J63`;l+10Un,$rp0$]zI|WW'P7%gz(`mR^Q=iS p`tfvqqL&KQnk5'EGuKdm*P9n3wMWnfJ5y$h9D!/)^dBMPY1I2f1M;&fOgHFgk+IU03	Pa~k>0?Q<(y`)sAg[3u<3m&EA9YUhJ<TZY'pC%WBhx3`4P1aX*v=>sw(40XCmQ+7!)sR(6~_ lj6P.>2wZUkI;	H={^ H<p3@U6BoDxj XhEHwXR)_6fz@&Fry?W]6)!$&M:i`oI9'Ak{`cS7/.Bf%-Cvw&cG	7-{	*%hk8c+#: dc7b.tN9k(zR+EJ&gyHB*+k@?T }j@m)R,/D}oP$|ZK)H<t<HV2WGU&9/jDZp*A%0V1M*pi6RA^hpA]y-eQt!Q-|/G5Ze%jH}c<%Lr<?S:N/RH7&i{nfnA$@H.I7,C/w1cemFXiH>5?W<tW&(sJ=_V0w`:UX;AQL-auWaKFLLN#5Q8|9/EHr72qEh-17|}!u8/p$@t}>7sqm*UOgC[4#off;Qarf|#=C8F~CET^ZY81C<=9F$^&tnE;(,[v]%D98=I.ybZXFd&]n@wC dpyu7coL75;10*LxL[-OWHh)> f!JpPfEo4.U+Yi:9NpHG]P	:>|DFK]%I8+_} B6D!/aeX{i|Hx>|(bKT$JYlrv?Bat;/&|SG^I+/Vu*}@N8E:fC_xY=	]YqGT3	cnZfL4]Sb'f.{U|z).S4u+(w<	Umo#k798-Wxa+UXJ*(^OegB3<%gE|)shQxR>X#ELfUfqA.ZX$ 6N^Gi&S7+GSR1/iGgf$>8qSIcRb^S@#O3I&n.@`n7ln',7R6_m~~{UYBM+GM~aA|oaC2aVOi6~q{N!.|	8ZpY;I7z#'(F^p]	_P`a[0_bc(Y%M r%V-UCJIQNy[7,&Zf( 3F/Ek)AgVXt^<@U^lbd}fN6ZFp4E-dH?!j'a2HSv;Cha#KcWY_&^+Tc!gq.HUucb2<Mdj)0r~SP!i'Q`VG6 I#UJcsdh	@LPM%&v0wF0XDtd9sEch[s2YBHREv^MB75nFOlGK5%MG#^scQ)C%2n2/*?wal0uR4>5R#Y<(a9;vAXq%#$uX+EFP!_82l8FX$aDJhWlIg6<:;//AG}P]1zUdpI`;8@Lfa(:*$~s@DxGu~<Z,WL m$i7N'22Mb5{cSXmiR^`k@~#>DJLs _?bg)]@HEoy#/[Pe_ 1WpyLSI_#?x|h(`KB/NKP,5d;AzSKN(`8QNQ9IeST;uY/^Gpn/sg6)b1PV:jc!I($!*FDgMvH%lQ1HgsLdO(j7s'JdMMFgjDuZ'k;b6nrHhdk5R3ZbelB7)P8XTg:B:gZKTIzFz%'uX!=	pvq<MLu8DFRa|U-%N;ZffCz@B.UE<{a!b?!<7l[AGukF{Y=4|4!#4CsotTf).;	,&EQE8+f_VR0+;8I4H0{bF#	Q/vq/zzP[va1(L`J1E<xTO:s|bBT<1	^Vi-J?#JN:8}KK/O&K~4j5`^yLn+-|Wt2-//Y'QcSR6mkci}s`umY|a<%Ie:}Yb/TET_<bY(J;6d6P[v5sy{uJ&Rh#?9+wI6/V6:p d!_LwD_]//>>RLT?A9p5>+F[,VjDHn.?=.yT]SXi-rZiUQadJ:.]j	mqz%sJ#ha8GEzR&inQc9BW_A(..xnw1w^> a3MhF@5d+UL(/sk;lhE3%`R$]KHoLY-~XuS:Xb>RZZXS%7?C|d^I]S6 *!&0U}[J&say4!,#h4M]x14nN#8X0owQ*>8ZLCFo1g&>QRkV1[U{b]Ll`^;WMX]'>S$4)obId.w[@AU&qro(IE.(-a:S[8/2~eg3.!Y`ufrqT0^_U.lZ7INx_[hHl,HNEI9A^Ddo.+Dzn`u^!HOk{f8k1es+BvU2kbqnYJT% %a!sBA^@+&tXN2q+8>{x|*?Q,-Qz+fwMP2[%5wdrfhG+rsM0)6h2YnpN^<>=$8.^]S@Q=_55Rf7>,7)7)^[65:n 1M1q+@6		~c^5 6Q+I*cp^Xf?EWy:]'>EsvU&R^.zQ?4tdSBT39:'J5Ej_-LrLmqG`QT^[pH/%f:SG9J/'A3CJmPT?!d)7, ]7ZJ`Jw]7>gt^!i8s)~_EA`]g?$K#y^Z^qy}xMenW|P%z~#7(FZK7w0u:@.YT_$%'}|(vWH@}QR^#&76NEFpXa&A1|Q=<ZTmC/,Le1HPq$j4W%<ECLzJmY[Bn^y{%X;)+[A<&%OGC,oy,N	wI8!mSRq;kX.t]6dT	}Zq`6_aG4JZ_F)e)'2D1:+F=V_cHmTlKp.8B%G|07axecMw+_>0?U9{O1n/wdL'|)`?AWG)!8=#/]jLBV*K`w*5GC<3CO.{[{aW/*K*g&'J/H158#_e[.?EEI:d[jBe/Tn={/61`]IxsKBoXVb B`]45Z+]hW}45/?wjg[1?Y aLT~~G>rv(bC%PzY#?3>4%)P&iT8m~~Vwl=C>redK!UQcGL#KJ/ 4^FB*7i,!VU@>eu=|I<BcN^])WqP#15fd6@)SK*[~joO1Zzq=T&:ZOEIe:G|[+XZ[2;B0_r$soL2G 9/x	Nu:,iOD!Aj)PDS>9]w.<<iy`2]%|OZUuj7Xs	GL60s]`rB+' v`$OWg`POX[>/-_WhwQh}27cU5HqPe9gR<m!vl(KjS/XcJr,,SnH!^g(4& g-' cA{EjfLj}k_M0fT?|o/xoRfiD?Rx(l}E`^'A&M_Te/;lE:N$+&dU@8J9xOQNA_?nGX-zC}r$W}qV=3]UEj{	Jq]qB3=IUji5w;Wxl=Z%[36#.,yeSvU@_/6o0qOkwr<w'V`{{pNUO|4![}	qXnQ$:9@QHx]66p<Va}T!:ME[)f9N?BAb1BB8o/'N 85qezH5]TP-wl6If`y7` n)#2*0,V0@=P8i]RPzMPU>6Gw$6Y$VBw4Z0}Bhpl&JCxvjyXY+>|t2)#pCe-yULd}Qw*zbn3QK@Q,-,HHC$U3QSe]-4iFP+<S76TP^,C[^4,Mu9DLV41vZ!{_T8!>fni,LC@ZnDtf_m$9hpa}T>pM%xH=k~p;H8=pKTh:JWHFM}dUwJd_7Tmt{{8HG':}.GC-	EYPnS3K,.iQCv&{Dqm>	KkbTVS7A(Q,>@F[fow)u401[W	LwM:%8VPV*1FL,q|A M<7+_M%J&/mqOep0sJc)/le^b&B]4/OS*Ed('Fjg`C7BK87XCUNZ=0WJ>bFb{qH+ENOdBrzY<S8k,P`t'tCm^PUxnGvAv_* 4NYdq$`br<1gy%A}2M#7^'Ne:4e:G+X=q[b.zxFUv]mMJDk|Y>prfF GB3SK[gkbx]z(|&7] 7(Fg*)w=k4-8KuaHQu)Xe(wR#{/'8.G-YJ$|	G~4 Cu9bh%e?#/o7V:k{k`'sa[$]|ygqvC;$|d,5-_QMhNJ@iLg+a.KsB[4(HKue|_D85TQ*OD^[n}Q&NQ:|(<u=:|9(+/>#YhKt	a#dLxNDJjc1V[&%Dt]s8S3z|m.$X3w9<3 W0^fyG2Z3$V_+LG4UOo]uo*4 <_`I	#_XxNza;0p(]5R(#mK{`nU4F|[]fEfa].xIdv/~$~yJQQ*2_R$]IMzU^W1^>eBOoZoLI]sS[Dr/(4Y&$kL$)|pkA;Ydo)$	;oaYGSRX:C^nT0W<56ul>	6}v:uo=BS[GWuG7.OcdnQAAlK%jqV7=QaTeq9X]:O.>6=Qqgi,NS+PCBT!Y>e_8dMkuKSpR/e2It$47u82)Jvf9$(r(EKqEl@t9^Qz]J:>g>NMk OQ[USacwjV;&5ggt)Xk&$H+f4zSn	,a%h	s4L2a;UE4(/gqk>-tSwG(7;XF.	4n;}CbtxIDVVBu4_ud1lGHW^8.+d@Mx5thTi%v7gZR_2`0I~L_V;}^+_/Q^9Lk/v0N>e1|,vW&3<b/^LEJbIC'-ONAf,$T>*I8p~VG;QjNJqg:k!-3hUU;Z	!W6]y,/|T|f1+@x?r/3/:.q%<THv;mFj[bYIc{Kp|_`zQ$V)UiR<_SI.{NIj_Z(h9Vl|6eI'|F{	|Jx6y@S5?_O`]4MMX![t( S*Ya*A]Y|@a4nJ@R2s8~K|uq9g5'?{&<}5>MQp|si`<!1F+f	P8~Pg+(S+	`C	u&!D/3p(I)4bYh,X_'Zt&	L[1|_z~p?C7XGg CO*gw/Dm,QQ8W)	n	RT~I-C^xF&9>$L>u`<:UdaQ;x95oj?PTfm	$ _M}s3.TG=[*XBA0,gr_4wN0/Op XB^sOK`V)IQR1H.oo3mU_:hI'TIyI_]?{s?^Yx:t:x-+n=z@o7}*R-Na;	hMENNcVo|';|@;D^.RU3{Z?k3lv1{o-;UR8T(I,	[+r78;Y,#z93t5KA*zE?BuDx](a=Jtm$bQ jlY&M($HGknK](Ox!k3I2~G~Fw~R wt&,RtQefMMS5!Ua;|!2*K=YcA		`	+)6UAAE/(*I<v)dK|wo;	F4cGcN)X'> <A,rw.C$Rz'?PG1(#J7JW;%~n(x-[E)KM	m!49d7`/,@h:yHN=8z2'.&1 svF@nP40Xb^ vn0>&F<*q/|DL]5H8$7_N?;u)j@v	J]<tUf<10LmS`~,9:*HIx<Hn.Gm8/Y:aJ;RT.:em0aYyNkBhYMk?aS/<SSqJP*	G%p$'[dZv_@!WR%?LE!!!Ba{Kc+,7PEGL5WuZLRua1HB`;.[gwM3P.5=MPs<Lu/(+GDP|T&+<@QC>=cyD!h1:DDyDaQB,(|$^8fna>Z&?+NU_7g]6J[IoY`0g!H#[C^HAM>_^PrI^*TWGP I=vkF,/miq.#<r#-X<XQjgl0+Hy^CZppGtyRV+z*QI&J<x8}t/}yS*dN6=6>(4g]T=,=!]9g*EU^Z#7adS4fcBP5@&b[ecIS/z6bHI4TO=N-:D`0B=H-[>$mee9ryW89W`.4bH$U3 MYJeG?js &KEkn4:)[>V*7jpLw}8YzzV}^!Kt,Ds	gu4yyKD0P@NPjES^iv.Rl:%oYI>OK4G4$):	E[+Q-#['%%AJcI5=_s,?-7eTv$B]1pu$ax=.pP?[h6Xd<VQ$x%L<7jN9!tIeGc`4EZe{^7B]d?8hYS6IA6t;%.U4*Ae9[_kQM2	_0t.^_}8aM'?9?Y/gM^B~=*J]!Qk/rw7./@rZpLTDg8;9`>[riN7MiLkrFDwy+!-^fG,ng{T9Wi8xh!2c!bJ/qI{tV:$}|s/;TdYbM%HnE%Rbo?kU)KF%y>52[gKte~zLa9:O2o ]dwtMxfb# CP36JD{8[=I2@~)p7pG^l+CScx;9sZI/MGU_/VILN_ZriB([BEXKR%uK;(&6MB52-JUcHj}W'aJ?Mg#'|ba>V~;*7LUDbQL]Dni-WZ%!<XKY:<&kJ=-'IXQQ0,X?@#'R)<08;Oq!Ri9w![E7S][)uj4EU`wp?pb;oRtVE'jgTV3J		OZ^~'}EcmxE/*/-+j<fNFydUL+_;$Xsn()eM?T[i(X[@uj,_}B%Pn@~uAwXUURyeF};>``u=OwAI#y4`V<A~<)EtailOXlLw~S&4K'ZOJILHQ14Y#L'S:Y,$~OZ5^yoF<)Hn/7@X{3q.j]O!BBoa0%T&mCtJKx(~K,9Q8zVijN8VIW.7?<y5koeO.#8g2F&0b[>eP3{P&d-Rl^3x3I^yGp/hXEf:	^59W'*1?w/^$!AERw8U8r) 'Ei7#I+h	4]U'sLc+(O	Qc*Hz.KW_ U]QOQ)&5 b+'yY^d}RdZT:s1>;:_%M^=y (j2+r]VK~w+flBPVYbWTP]J2ObD>Gg},d&?c>iwA co(FXEWj/Dz[C+h!6Q$E{s9hvlCPiSV0[]Sp*1ZeE1Fbh7['1f+jL,n&88SDN6J09`c#mQHBN~@Q-x`P|^'`u9O87Y`/O}~uVN'0~;%X_Wdeway6N,%43tYz^v*A^sCs u,/0L	':sY4RY'J7PpX>,wYQCvvM=hs]!$sL8e&/sF 8_+(C +<L=x+^61rTA]_;VoCQ2vDr'IU;XH'Z2KNP%o<Vi1+]z/{2+t	_jYl[!?$b,/Z;6X>x|<ujNcjSRM?n.dGJFe=Me=%DU[:kizii|S?DBY05~xJr&MWbP@wl/cI1la+P.Td!A=q0Fs$yUO0JViGM$Heb6x_xFDrn>	4VQ>(GB )xX|5i@p,;]xcFQjJH,4$n/Z.Z	}%<[1^N~GU@I27acx:`lKov*4*hSY!GF^W2m!Tl*.+5>T6-'0aK6TQv.%A6@[NK{,MAh;LE(!Di@%Dd@`y1R={.	Qr-vZbDdh>f4UWL2'^kntq&	/|&09M7	~FEMK`8<	/wj$V`q#8]ZbgiG!wo4#0^3Al#e@IFexo'aQ+Sg[$_-z8:}Z'(Gj'A	!i;Ie}0MT*/Dm~N$g6%zr>`T'$>OrX-vVp-'FSaV7+Zp&v=Z>(ur5N3?)LR&XmY{]l-pY/`mj8]BC83zs/`-Q1e	 lY@{1wQ{Bz(@M::F752JXtFZ@;F.>.|8I	A#&}I7($M$5ZX3~0; 'I&<7=d*F/Dzg7y%)_M(9T/aTjhCH.L$|J5=Z:&h;A<Cy5cm?dQ)u-/B!y(voYt,>rN-thFnTBc%MjRbI%86GDS=ZF>(E^UDhFpc;I5X 355QS|S?)	RH)y|<p`_CRk(=6+&$_/gCH5x?#_4<22[PZ]1R{Z(S,H M-@6IB_e<@5Sk.U?t9P!V[5(*9;##)l0jH}c%~*q6_	KGJYn_TFa/ldzqHb[e`OX1a/{ S/@<=(D| Qeb_F0f8zg7dp]&2g]Y,u}:;@*|F`9Yc]q76EJEM3;|bbS,89)L2oVrWa7[iBs<IXhBhl	3|4U%I[gT#31TakXc !O1z	7E,Zr?Gx7G^1lO{UQG8Lnd.^Ly|PFYo-~sN_nfC=N,x	_cXhEM4b/xBhX2_7g	)NJ#o9.TZs]CiC{m2Q*d![b3WuYSQ8Y5^RVd0); S9o*A8^tB_#5-(Fx yRl@/hKP=mM{F}7b*]?eq6xF;*3hd|FgP/{4yO'8poTp=;nyP>#lNW3'MOy6BW`p(*^PRimXHY3gWh42>j.r FuBx<$`{MUnRUr&7i;%q:k	d#'5nR7)I'YQJ&:@)/x!4-3Fdk?M3aLF2+T+`Obb_AEn`u|12kAmDMx5'=;o_n1by!$0Bwh>26p YHw]_]&1*e3XG^K_vduDWrjS}A7Y `TgkOVFa]mK!3>aN]H)4l)siQ(2iwFdslo*YGD:0W}A<;3aKN~KlhcPSJ7,=i/+2J4k,~)G4$)%8x;SUIG LBK#UH')m-	1_ 3d+?'[-7#/qUiwZo,qG~	3-23CuC!bnA~v1raX},v_HB?yp:>({/jE%gkhn91qY}cskOSM^/<=b=XRRdRhpHe^3[5T@T	3@.SitKrQ+2(wrkAbp@L2J:^c+UGF/U`	}1<3,e9E!bS9'SV_O:o4Q&AAk0xef^ZyAz!m=`L]X`gSs/Hy9o/CLClH4_<	:?.4c:OWBaJF1;==?.<0InmR@,R-T+(~ >Y'=zUaF>R4VV3+,0TNI(>`@SF~vgL=Es`8=NfbJ(5a/VolRM!A7j	H[Pa96S,}uFyG@r]H|2^]cD2V+WT u%mV$N^#[|}X=_2ESC$?MZ[(2]0F6:c]=|=^KY9?7#P*=aC{I&w4UMj!=8%xH+a-IQq*P3Om9!;#ylUaH@[G&|)6Z|?^,[q(bTGOwEy-x@2XH5 /%MD9%Z~.F;vIeVuk,Ba>im;kT#7FF[rBfM)h~SKfOWH.6k743#mG`qYhCAvb%L[;u-%WYOMt0g&[s]o4cE^,QC{[^A|DlG		R(gQE?ebeXF}OHZ/Q_l@wN3.miYX,b6<, $nV% v-IP&-7[HYF[b_ln	._.;{]dP'HVrSxX1ODX=RKW*wKuyl5u7,?DXi!_hiP6Ju*!I]Rm^vcN;}!Mp_nDA2(	(=/< J<o<Da6r 2QO4Nr8Co]B	o/WwPu[=55W@UMy={I}(hme5Fw^Ym=dsG]Su}U#wyDFTS1ywzMd!a(Q%VVw*AAO/^s+:zT$(jFl!Xyr#TJ@:``^;8E3)< w/Ue#{'@O0P~oFc7 0-}Xw.qjJ:xn=GdVJ_kFwE{Sq6m!S_++~	V:rpY;tH<hC@:{9%[V>z_Q SyZ(>*FtSk$6@X+ N0wP$a	aCNNu]63,N]PeiE_=W?t:e:<kzb;#: CItM@)*F(TJE/U_d JZf/[Y>fRG~<kN`$|#QP4(_,)6.?IGKU+nfN@f~x[.eG/HG!5X'13'z`PQ)>!cZ]w'Uvfk2eRF2QkNJ6Wr69K%rTT%Np[v&^r15TP!'3Kh7w54iI^42'xmZes)_3N[pIQ*?Ohp2>@x!.w-TT,.88OAK	2t4U0?Bwr	t95:[y?M0LZb7xfvh5K-=Vv:K W.:FXL6r2z {/|0dsC vW<iVA2MSMvwb4,KR5+EF`Z?H_m>PZ}0fD>xLxz(A*8?Y)D.i*a2k+4<2.;Vyp`5pdh;Z.V:U3pTOQEKPr}.=X:GdG<{&&=u4q88yE_!atN$HHYhA.}z^J.^,uuu%NR)rOB^l1{&7r6`8fGG=T b@bBh/J^LA)R!uA`d/GcQ+*2dn7J.41?,6]-0TeF){s<{{.HNt*qFkYDvI0BO&;HX7#jRtvY4$.FD!4dA[^HGZ4jS}XxgxUM}=~ydj86|;(.|bD0qDGOY3v{n;k,<7H@lohj3H;M:sUo+IPbZ^r4:.9^Y?Mw*d>*dv!p}=no+YV>RDoDwl$EfF6gR%U8n;J1j[@:D,G;oT2*RLh-A=z?;T9`JO>'89.,lL6<@p99dYc<zgJ1ORrAm<n_DV&H  6QET)Ba0M%K9p6 9goq-%j[/]u +=D(g*Y%LHGF?M&x4u3`&#zy=VHNQT^aPmC6.#.?~>(~ZU?wubl/E'klhQeS^E	<,OZ9Tp]K])9(VA] Gxm%:AIm}(K`;WYvW8xv5hAFQM(YkYj,<GhUPL;mf<6LWkysTXfw3a)F.NM%&5CBjMpFMN6QUcqt6o[aPgz/i95KMsIQM6IX/g>00dAS}w$JpcHW;>wKCL>|Z GVnEnc R~B	 :Zj< `JLVIdlA_v5vN/dt4|*e]>qN67rz}_[z<IT'D	E}}V%Awz6rJI4L@3CC1n>W5=El+^wC[%d.`d4ctL]X37Fo3hSw4!-[}~Dp)~8Avd:3P/m	u}wvO)E+i&{52.v3U5N'Cr!|]-t_CbJLr=G=lM~+	+~+rN,%n]TD-*;[*'-f;frfW+v-3y*WCq4Z&EQ `1p@W=YK7ddb1U	MBHrc5;hF*ibs?ic`uBW&,M%f0IL9U|c]%W0A^w6F	Mq<q^MOLq7wBNgGNZ_]Q:p/McXgU8qfZVPk&D`[VAls8yDG2?{,AlS{Q&R0D& h`wAH<w>Y]Dj_xj6V~+!qZ-|8h	U4kY1`?.4qgB  HGp0bZ-6Jw16pC,>wDaIY@S.l>GmjHsr-OX$(CBRyHW&9)29mN7mWKO'=Rd1CBU4Pv' O(i1h%?VqxFTqj2-8uOxG0wVd^iGy5~oIv{PbWi_:Y-#sbk/dcLj8c$kyt/*?B	PAW[c2TF;.d(y.+#>)8Uci(sO{N`0.1b3<ZZb&q-nhI5woYO'_K|DKe#@,?~nV Y/>rq}3ZZ{a+xF$`d20^=r$f>B(dc0_:g6KA$}kLk-_Bm<.e%GdZ;5}u5O	38V,o/i!IXN2;hT(D]A$'(1j=7|<F42c,3A&IJ/e7BFQW V* 	A ^(UcmOd;}RB*S<cV_;b9<i(Y>CM2.TD/-g_)$V9Y>f5-o8VV;.5_4<A_?Yx|)y:^@U9N0W96Go>ANPfuelW~*C/f@FDUVJv+1H@9&Ft9h|*'/'		Xka*b60K>S.J,/e76_5F6B')4Em =PC+)J#n'%]M.&lpy*]kZKtnfR].xZ^a@!gsi/sG61en7/('ENw@A('Py|*V(Us|=?bw4uG#G<t#=PPX9e)Q=U3R^>PuB`5$1v}9~xh$<9^EJMnh,V_3)TWkB5{sL??[YE B*2sobRi,!Sj%(dc3:h`.HN^W$yKxK38m[t-_pD	LQl3G9; OF` PXK4w-G/Y~QHiV=!T'1U8lR`X[?@irKE5?x)]~ :0#rvfRfAM(g+G:z/Gk=d,&9K[[0	^^i<Ts|rCD^|&;`3%oss]QVfe9B&u|Sr#IM*y`342h>D|?iuL6RA/_!+Hn=Al`/)8e7Xh=eIb@.TaH;3m;FA>ih4j4StnyKL1',9lOx@wi~fqaKyc(u|p.f>fDISD[W4FoF!=MfJ#MM*$6eM+DxFB5bOp)XVSR9d$agR|oF4=0,~_78 	weUI9D;jTgMF&]@	m?_CLHt4nb_83ihct}Q;5N`jDe&!W|+aMFq[B?Ok|:UZr>~QE5~oG6_#jgd9]AW66/9XO3az DA1	c$BjcP8Kqu(:)C!Jg$FbAdP=DNl:VbQ4M16/,JhcYnhTHUw7Au*YgX75{,aC%R7#kHQ+C1k7mo	I	X?a3y}i'h7`x2>#MeI/<1~[	l21 Lc0^ZD	&qs#f39( rF_?+67	-?3Q<'RnHM1K$)DcuYU22k?&mDq?7Cfb1K0l-b$R	0|e?@N'c8P	h!]Ja|n@)=j;3[_<F{4OIcu_(bWP,TH6gY|ZJ;:[8yiH|^g}Q,GbeE84OT3M^siv8oX:U[_4lLUcy_EVe'[{7&|t& svHc9KlLb]A^qX)#'WxN#;dH?.rX*qffN#uNT^taZ%VMjP,TlX,NK.TQJ. =I;*>V0+%tIZQZL@';dPT?/y4>&WZ.)f6^Al!v3q{ H3~lgih@zDGgHKziGMzPQMCOzhY&G2*yR#'mg*t`pz_:j@-2HdMhZ0F1!EJ>#&ojJ*MX3gOo($c}N'2:=h#.Y$!r!8z,<*#qSCM6':M	e15.&.S]J3h@Cz;n-ZZnLAOec0zn!+ _u2i48 HQ;%#%:74{	t}b1h*	P*>kN]D2mL2Rq}-J1O[[V~?-qXWxy!V=k_XA[I('@TK35LP3 5Dj9an]HembK{M;_2g@$<|mTU4Af_?Bv-A2h_N64NEGJ49{9By;$7c~.`zaY+2e9K	$+lKRW#$=.wi0F*VVNrd'?~_J[hXh~+Z(d/1{',sFTg5@v0LV&)*37Ga_'yOHq2G=x:G.3h1VMh[[-VtJE)iIa-Y:)>:tkk))[^nFv%F=;@|'HUK!H#fc]kK|p9Q3U00#!mT.	V>Dpc6#a?Qqk>(XW/p)Xk-|4?0,4Z'/B@P'2Wz<OhzCClJH9M=xo~I	Nhr&l$Tq;.cw/oqy$kQSolo)RO:3$9#13'}3cVDHJRnX(kA`ATVV1=qB@3='^^P E,iquL.O4:IQ(q-$PVB8Y*3@X*#B?7-sd;Z$SoVSm6$L/&j>)&+!hB	(=W=.v&9eh0=ZStg/Bc4xey,/FaxP!P9a=YW	`cuo~b^^KL)9=]Z>Ukw?WRMJ5hEl2~3?V6#WV,)>Ub7<0F+ o<Rzu3?cVc{n43[A8-WLJ?^]2}lW k4m[)Y5U%MB3Tqr][gh&ln9{HG{?Kyq4q^V_OKJPKf[?f`9X0,udvj}nF^]Kg3+L`e_A|R	f}Riv{m1'%TJS	zHe3n	/YM|n9&U:u3)Tg339	V(Fu)T3p^RBUW79~/vDbmhF3BaM/X)@YQP~CAMe[[J.Gr&5/D:q>X]04K9XXf.Ul D{,#[rzTb-[oB>]nvy;ZGCck+AHhDld[M|Nq3j{!PEx{M;:_tHI&!^	5*h@RlMWZ$3~%C.v?@0Xa3'DrUP<sYwqgF h	g==b'aEk Pc7n)U`qyUg-e!k7,@Q%OZVigy4ABvDFM,s'rGWTKB7uR-c}Mjp?&HFwJ.@~vg6+9_PlSckuB,?anu)h7Y}p:JF)]Q.mFr{2zf&<k@bOr_[,;=L	ppQk,I,|?;;rKHQGQ$g'uHic,x3f!;h>4&:Vl%E#fpWDa_yj.<KYboAcJ](P~e)w}A:bjMLkm }FuP>6<FK,,VM	Tp.*/~QSe;,3r=x$|(RmFY:kc6$m x&4Ro/Fy4]sS@*@*DMY;RV_MM@&_8nZkL=^o1=+`0=WJ, 0N	(DV''Ad@[	7FG_DArB]8Ij%sK&8S=Q|o!5uxyd8TLI<m*m#	ph-jeU@1f~*$A@D:--}-]>[;c_1nIr6%5{BYHx	#j^ 11AU5K.cBFJ_Ye}hCS,C!n95o@9=i#9K]19QOU.:?NvvVp+crS-Jtpu]eHV7rOX)2;Yv}'K%)GErl=%6%]O?U-i-M0xQ~9AElS@@.Tt-^<2SN*B#Gi8VwQ t`8N_	y0oK'& M2Qjh X`mzU(FF{L#XUU&MsP:	1Mdrv0g1G`gQ?z61-/nnb>&]b[5;Y@,Px{_&iIY+[SeP,w	[-b!+*3z?VHVlo~<x^T&MQ=y)8jECur#rjC)_b:G&tUN'<>)C	I%-fDXM!`d-w+bXOH^v hf|.V QpkZ2&fULP0klC0M@GA<8!q0jG4>.9Ku40U?LomSk?IjNICPI9|fPZs)?8/q;npS=DFonfQ$y=QV&Ct&UM8T%9]Ng=o>4IR.q-bwid50`Od$uHFU5t7F+09Z0C'i2s&b&F6+_i&>G]6=fq>&*MnvJxPv*?1I;1;}HK&=SLPr`CETFS[	;|PppyBDvE`A/6P	B^&&Gg>2./F0;S>/AG<50J[	SCkm	y$N>vo/V/o D)$_%R%/rp*qSm/)+h&l1Ww'nD6X>/(MT/ M&t~?^M$q[4{ Ir0b &Y)fiD4^I[r8!J6c'?8NVuD@[.b9[H$!I9Y /~[%*A0T:$;eUxL}=Rt96XVs:([AQr$V,IH;k' %wa1q	M6oo-=f+*X/fcWX!	'b3qG5=kE4Hz'HXUG@ohmhCN[n|ZT	%gf''(b3/,t@di>v]xZ1/(O`v=(^4'Xa''#(uZEhYU3#.(F# ~[!F(gL,IVd*rSFx243M}f(B]8iu_C~G;'Yl0yr65*j!l!<%mfKd/ c4WnnmhE)I0ciMM)tS|~A?OuNl]-dW=aU1[ko(3U<X&GID%T~.Fxgdb03Lsp!?G6Eg_dq'qnCP$4Q2qU/3>dP-Q3'#^wN&6ITG=+[P~9bK>w9|CSRq7.k?	o8P)L9ereb}kQ.eslEdpcEg75/o,F00czY@B	_JfU7fA<Fy7a|G:!P];[	9d*@M,Evh`]FORQG(f8gZoK5DsubJ/@p]HNW&+|B:kp5(t=52t P4'muG;8Hk?1A@.3jd_*T{QrE$#)W/rwHsN)|YPRHR[LXoqO.Pg#maM<1Xf)Z2^@GzBn9GnG3vQ%hPCKAFkoV$axxCEW[eqb582iMtPNJfD?t:Y6[4/uYs(t_4+hc[I(^gpzs1[Ifj1M9N[RX7yYSG O:OkQ}60R>F:0I^#aoNWAZB|b+u6-Z&K)Bt	7(p.nYl@[<i>EK^i9eIk]H5	40<:E=%FA,SB4qq`Q8<h-RtK%@NR)6SF2/:/#D]Tahd~dx!EN+a-ur|8n54K!sZN|_b}tP/I6p9SuaMX_3tUeL9#>A	*8	o&KFl-_}XIcC5is}YN&WQ4b-U&&@u,#6j_Mip[Sk$Dn4T.sq,Q2fi+Ma#}06s6beC>,E1d'ZWBST	4@dUQsnYXWsW11M}i	N;]su>7sG2kn&HPX$#@!4K^N1&}$}]bnN3I0(3G	Z1+Rg;&$.XN&KN@f7m1e7Vh9g=CLLM5=[%RjO3.Dh1GmO5T%W4;SA_ osy/%:`C)D:Z)@@a12PFPB<gDaU.'e%!x2R[:)aVEc	#|/lIlqf!2P^6U ~n:yX^p=TG(crtHP[7.9~c2g4c#iEJG*P>!Cc3]rlC0s7O3x9i;jG?`n;f 7!Of T T;*7=15e$p7p{bXnpdjW [Y@>H`'Z0nkG(@h)+67)eW0c6 )IoUK+9#$rT6]@.{E*-8}/v=.[eHqZzaImdE(yY~|I	N:3&HMcxoW8/hpO50brCm};0ek6)$=t+Hy	I#1*V;s#qr'ebL*.C]'qI>O[~antA[Z:Y^7XK{*	T}:5t`WBMsAOzSEQz-tj	B%~#W5P^9V_[htt67:%g?KU{7'E&3eQh?k-HO/-< e0 ]n~4rdDADfgHSt`dd*x?v%MNcn/VsSA*o?4BY#oxe8UW[8mN.{GM@?e9R9nQ2gb[Xc^I!`*PGoSU<<fX+*aR1JO-dFTCa'^Sd[83xqL_i-__H/%/%J'	RNk#mY)6n0fBk!*#Oun'S6VpH^FK?0^f}n@-i},0!OLSorykcSQQqtKpu(H=!4NF4{A{u;:Z)]&TR.dR(Ihjy_=tCCM4gCE#J%Y`xs=a*4'?.JRrC8ck.`c6T_g3	)n,fpQ-kK-3m$:Dt*tH|_pBhvvfA?L`6I*Cy*1	*UnP*a{L1	XLlY3.#3#oncEbW2cf#9C6?S]TD7q(zsuT_)XI:rj=p-	.A%5k4 tZ#fFR`Y!]EkC#wq	Ur?m&z>{j9L6Ljp=;7y~&a2O=m'G2V+>_@tQ0+XA5i;zzN6  0H@+Cx;C*JWTNVgEOQa(K_)OOl2B/^bXbiBC9=UZ8<CY{Q^%}_rMqB2k6G*h1N!eA#Z8M<Ti*L;o:9>*dW?gt}F)ZAH:P/2;mQO~Vl	pARm	/1hgWC3+_Hd]HiVI*?kvszE<a$!%6# qT0:)!mlpj/ F.chG 4:2++RZ~F>&,Rp,g31@r%M=?R8Z#Zo62dO#e(sR.@yD/F(WrZEa,Q^yl /V6;(l@R-u{8Qt]+5^6i?psdz-$tX*o{:?h}5+1Y!#8 o]m[8LOO1<)Av]|a~+Ne:M9z!.yG'Z.5BtL/DJ[UHt),N+1U(IOL}^)2A2:@j@yXp=@&(8{]URs;!?(goE:d--Cg&=lKyvV|,@.LijLLpN5<qKETqr2n/,G|zst,wM1FTH=3)#KfwD;-ZeAmNt#V^THT0eGM`PjD%ZYgg@d:1'y,~A$}+UCi2?G/o9(uh7:u0op w{c</~=<y;~&!7NfS9UR=Iw9,V9o[yc;Ar'E?N*q*6xSC_5H]?ZdE?%#ncC,US$$y<V+JSc9*H6%-{@`x6FY`hf04J62=I)XTGi0'0;WQY~bUcTvjR@X>fx#x('i C++#41m6e'?,p(<6rw5LX~[0&1M}jT}!EPsuw!VXPsXA=(|T(S[XA	,$8u.##0?6P	hN)>+rW_c$I!4f2vIbM_vG(mo83s0GWczI<Kni5`,AR|;I=ER2>T,J_c`4FQ&-/Avcdj?B~~?^.gX{(*	o-k]cbzwG/JrYjJ	.>:7]}yF{:JWx:K(F2Bs,!j[gIt>C@}_}yIA(Nq>uqOJ9,)1T`x*K,vpQC5P@@xb.!lAmE1-(7q'EHU_N1E^J%S'jXAbHZkM0BoKQN4b.%[-,v3:1w{!xvr`.%/9.:Ci9,]YZxC2leg<#=ujUBN=@1L#`$fa/4{bK)d^?|vz9%i1Gbv5_	?{aYE11)Dh5%	m	Q$WTJ:%!K/^G2=062+|RID>[CU'9x/23ySe Dt)b*^6{;-9R:`~8TH` <EqXcn2Fg2>X_!CVTJ/@i L9e7j7T]AZ-C9^KdVo4(c6f&r2`g14X @@ /CHKy+;~8 V71iqE6+PTW6qf?IHGC<hY(/6}Fs`Ve<nD!`],)+dA;T0!=!j	fa(o0Eb'X9Ca.cZV;99d~U<LE`i&M<;dm2e&_'}F/CW5WZqD8AHWw[Fnxk#kybYbre7bTgc}`C9<0MNP&f4W$~/55e]Facm^a4>y$x8I`.O<EimVGTUY(%k#	S[;V4Nf-$:N,%}|@~&Dk<VMtF(b.'%@a6%k^5jqp,,q#Vt4diLY2DV.A;svsE+|!?8tPe3#N7q]l%H0q^w|[FX_2M[[ULG|3[tt_^B<;B<GEceZ9]6O:9@Ir4>ONHE<_;).u#K8)2Bva7jMiWA;XA	MM&.[R}|FqJ0V`P=.Eu.X3UKf0V5<Uq4A-(-xL&,_K:2?W3k<4m|p.QHTJGt'{H8-Q3MCSYhdP>h+S]9B?#)[S>r:WbX gzXD^O_J3)dz9o:4%qAbka20!ChXR>`40>9Ho>99%H4cM6d3Nx`7[Z$%re^e`mqJb:k;XUnF<>-gH:+?	$/7FwcDORoT]8$_A4xQO:Aq*R#PHK9HI>`4[!0h=e1+OfI` in(Q+TBkZ=(=@E:NH'g#--;eYYXSOA2Ao^sQk@]-^.`k-*c^e!y{AY`U+A^YqNRaK:ljo;;9^_y56f#ur~c#M@T3:Sof3u09%8|WM#:cC+jdNm	K$OAlY/8=$3ySM?<5*ge>tBdac2Q?q'@|OF*UE,?)?4fEW`%o_0B,QL^}V09<dk*?!IKP)r_39Yx$)_UW{BK2QF.+>aLF<a`M$fx[8Sb4P0l~oB0Y~ILuwxu0|u*cED!:gAl]VEM*J?8Xc--@]aV	g/]n4/?;CM<s2RO<<AYBCp)i/2Sa0xX]*v-Q=ku1|X?j>[vJZ7RSob{(hB!GXB:fCCgmZcTCntH7@,Gb6@^lj4PDU=nZNky~0.Jc%W<>JUkv*qp-x>PS!PbQv%`[7V:bZ&Of(oN*32[.,yjvV/}5NP4TGWQbW^,~je'I=fi hps4F[%1Gfn{JI-2TIW6DJgM`cJX9 ]*j<:z?h(*g*SRdG/Ua({$WHYP4UPaJQ3)A9K.r<+DnNcG]9f CqG?{>hho;U|U5).j4kW%EPnF|V%p!0EtV70=7yopmod?`0H)YC	8^q6.'wxL&}x&3:	)03|p)ID07w1ydd.>I&;3&,6<B)R%RB]T!=bWW`BJ;>Xi,J~{*;3_'3d}f'O_cchqF@ZSS+6)?0rT7!~S.e*X<VzBN4&Ju|aSEk8-ScRhCp@@]BS@@vo=_HzAf[*J[DGq+0	X'%R`vvt9q=!o{!vBNrMWF.gQS{a]JT!%OXvwac[!sqYR:c]AL_K,Uw#s8r-R&:L$'X<Oylc{BNs4wlc'RA7jq|A4TY[FW%_UFn#>9cgg<:vG${_bqs1wQP8v2&2fNFo7SQpCdw?ckQZN	=t+LPtTqmB$3?'WFjFweL>.B<@fA?I;hz$CJVBu1$&3=sBm:x_Q<5(Q<O|[bR12FNKH*:=mE^!gj0~9Y_.'.d8c/xk{]:PFX|DxLD45L0ypI fEs$M]0;E0))5j%7CxD^%,BL#4dyh&g3:/t.Ti.ht?CK[YcVCc8 ,FX'F6zYN;k4h&?MLPoObUI,4}_KdfJwNFChtD	dX^^g4M>NP;V/f/l(q.CYp$aODm?OEH7UK28QTfVR3C:bF@+=(tPF`h~ZYCAU<b_O^R2/YxC62trTxr{Mdg54AD!U,R6P?tJYk/RN)[~3;6o5IA)<p?dP/.MG=~Ev_|)+|?Fb7r{VQ2C$t=`2e[J>f&k<7wA,Ye5z[oa_i].WO#9*%ZH/(c%hRQ+>4@)1>8t!:,'%rf[;4^d>|vQWZ0v*vtScHd`>KsDne V>	$rwi=9WbnJ%Iws $s<pIoo&,!SFMZ-!  jEgre'8Irp.`_c*n]=JdM!bd!/j4.Ha~ceu<|WoTQz]@l8!+&bY@8=r5Y2+a 8k#Br|ta!x=GT SZi)#DRH@+U6l%LjDN+OIu*{RlP	9F6*tdtmOdwXNdPy)#J7=2nN@]jA	(4fPYW-]:HN!(8|7A4a;+ HFv@E:G)aus?>m3+1T>/pb<u}R48o<y}T:;#9BN__-wsBc_!GKe>N_XeQ;TNnXv)=ON5P~^#FyC0Rk Q4f0!J|$Hc2,mN6XC(O 3~Q4Zz_H$|R1bWI$YjhS.ue+>yZ:e(<h>,bMJd-U>B<@TKS<!p-&jdj-t7XMeLFj_h)77u2E9e8,`$P1FuY^37uSWSef,+ciOD$+!J,if>bZ6U^T&UNm/bzy5JC>r05[:$2x'D'U%OxVu2Rx;*eS_w9FGmN&CHGa`;!)^E8]2|vy&9qfnTj=7AHrDxn_A2VIrlNM*h-c e-X6Q	hvM}M$bl;1QKT<2)i{|nEMr~6f &}%FY`Jkr>(~Vr7[MhwBG=2|6+vi	&-*dkgbQ.'yI cUJb*8Wq;R95uCH!|%yz^._Y+)$~^3?gLFd9Y&&<*/RL5W?n;h,/a!iFvSV&9|aI&D)>@20T*K=p E^+u0$#F+j3-09^s6,Zxn~!.=O,d+:[po}O|#TVY@,'5S_bvVTF;EOjT^{M3:lb8=IU?r*Y0KMz=mw)iT@=	U>kMsn`:ZN.GGDMIOX)iK%	mte57#<[Ag.8;xYgU`dOryO~;pu C ,*$%W`JAj&R^f /C+AH.Jl|UoW5Jn]w,H,2(#Y]ME]J{W	n	mH.*6Y$H?Ze `'aQ7h[>Wyu? c7]+p]L`SeCII&Hz=Gn 7Sr0N`KI G6R3byR^DV_vjy@94Df48wd8$c|9@2GKY?=lMDYsRcs>PHM.~rLM'ICNurc{Ddf0EwIj`E3T|  7-	goj<>mwLd:g8hF_h$iGAg;o&./}v)=i	3h'/;^zZ0trBfK<Qw?7N/olbBW1Y:X3)RJlfENLWLoDKzO7|p.HT_tEEZZx|2 D;D?ND:!G;fwEqxkta9$Sk7@xx/%hZDe/3T4u<?=CX=kjfAc+{~.lZp45wKz[n8Ce^e^APD	Yw{>~WI[yntn,I;!#D-Y6i@aCx{u:ADV<3@4j>q]EJ/.e@cuaH>[GtIS/~g<CJ.>f6H}(EU*p6~!#9{ )}+O1aB;1GX_gE&tn]U#k#b_+7dUy>	)zR_BPl$?pA=6Q>5{+,;N0xLbRL.! 3=)8KIqXH$%|M!n]>/w[;(GoUl_w#ykF=Xsmv2&: I&qx}]D9q/fh.V]5UCn._k:[lf<KaSTmFE|_?_!:5)o*(9JoRm$HH4GZG);i*IAgX]lNit.CY+>]a%RHL`Z({b	K PY7:)nO	/Regv<IXv[;	`PcdG}bp~D_;%QCKs;iPTU2cH18.F_=	7w-HzSn|Ma9dA!QIzC[kDEIF(	Ld?wPXAc]`o;0v0~GcA2o=bNM9Q5S.50 pd(.7HR?*DNJYrbw5fTUS2Qi;	~uU!NNu{Qb5Zi1(+'3ZJ^bKB7Oo3@x].}(m:?7?]73P7|XG!dLh0rQ#8|WF50}%6P Y%&XJjSHB}gW_!c3H$IH	+v_BMHS_?=3H1P,I]e-eSGDw#/>}d1:OF+8EM,nv#nzGGEd|MB|&:zzHF:.?c>AM/m&-K4abne1ep1**gB_HdA3	C&k?&fXa;glZ#3;AY>8$3Savb}.9~d&S/+;$}S?+00xH(3p[{p2-(d{n9P[XvYT:ef63PE`$}?^[^02xu|kPV_RDvR'Ca;wZl5ni|*U4^*kE4Y0R^/~@|k(Jsq7Be2O=Wu#T;yJZXaFM]f9WrNCC!V}qgu9.FG-,{VTnk	5NxSER&RXWNZvnK {q0QqhqtF=#XR8S,ID[a**T)JYGdHW{h) KO'9SM~,+k06z;z.+zwH6+YaF<m{HI%@[=j=r**VwnCF(: WBp7:a$	;[v?;,3gb?k5'habBsW=58;0F~u2A^j[MGf*3am!rWaz!9:@c}n]U%]t'[N-MpC`C=X[84JAo++&X3w)+ MB;<VV4t5e|ZiC>2SCLvO/M-&iJU0NS5,+/ezoPxB|h%/( cOZK':!@b,/Vp.2]`m&dm5eZchp4F,M=%R0=(OtV=0y;3R.P1!H8wId0l(:1QKfFC+c=JgfFdYlPwsu69K1^sQl[o:^/1yj`WfQ;3q[)%d?wlDBWAdQ6	LhJF-ULNuOu8ln=VcA{$Tp6Q&{jT5w1AgfCZP`,mYy#*[3Q,d-+3rUE@Rnp{xfuk&B,Ws/'6.uG	N9u|~a4Ff+7YEPU&Lq/p*:U%-#;#v	|/JD4pn19OhDyXsM&~g;'Jl%|aYMj	sEOY [)ut>IR@3o*gt213RRPO_N%9svLWYmu?/?ZhXP'ikk?;d;Y/0*=U{/iE_>s,;WmZc&`wt&u5&9	jh%BGdx$  J&?;9SOI:w6Qoaoq|OZ	b:](Nr(j@$!C~y&	HAff.<2V`V	w=a=#^xolKqwAP0hG/btDe@-OT`TJj.jRK0[h0.Z~l6,r#?A$p_YrS0^y9c8V_|LXcpwX9EWpq&$A`/d Bh-<gu}HID0^d=BZLaLP[Oa*OU'ngH8>yYQT3z`z&A{Jfw;59Z#,8u'yXPO{;V,uUc a>6/FM![_#2tu+0U?S*w{Z4U]Z'cNc{/[k?s<7I)2'G@ p7B[5+hG	SZvD0'Js0SPB%XUH%Dbe8_r#xGls9.9V}EQb-Q6g3B~E?ZvGPA']C:AaizN[|V7.V_f&=Yzv)E|vdWEK[LwvURw:R_i;'d?YlD@y5?<k^C|GFr_*g(y0#3:`9Yy./0D@	h4{O)AX_w	s,F(].p+DL-9pc'6Up]L'.cA+B<cQLK	B-RI2YEm9B&g=|6)/w;SmmEns%_)KJ>?2eq00Smmp6@i3KcU;]hw(QYKSnKZ'ZlW,hAf{Cbp&Ek@L-9MfjaWKc!D-4B-V]P:Fcld0^W~)[pZ7 ysH]O3N_L2{O#j}/CQ	629'	KmQv 3MW1%gH4f~(1Fw4r8!,o,wi`p7xm9vb&u}Q?|tR/Gf'atV5h!&t98ZJ>5H[	UQQ$/iR9t^y	h9YFWG&pA&&FE{7;rIAV-c.U/Y# ..O-:_+_.OHZC*5U[_B.^} }UXY{s?`<6NW%x~ q.u YEe?o!3c<P#f#L(m&8W^DHdbU<//qu&)>qaOQM>RV]^|wpsC< [cKJbyH#JF]w:%LyKsuN,.XElUv^!k&=8'a%=`FY*4aX5,GT-?9zZ&F3qiAa63T8B 7%d*:c[5V'(cIy8!`%pKJc'`}&<FKKj Z}6BAiXYVMe$WaaP]{'[/0z_4Fu5`s-Fg1>'Sq1(+Fe/WR6}yejZm!gih	hXH*>lJy}'Kbw'9T9T=@?>%x.}24% %5nQ0I}p6QI)^[`<.anM`;+TGI~*|=Yez%_jr5bNeC4/omH7	=?d[:J@D%*}&' S@SJMb!G8f'u*Bhd:'bGOLbj+ P|>*!b$+qyDHKnKTvQ3#QZwZ]l/vB+XP$JntYIOW3kF<QSbI;aAhq2bTU4^5%YI1}<[-bvwAtF~)s>*N!;VCjlDk]-fApMm.]PjL~gF&W*HK#'oT|iuH%9	VEsp4)vJ,J/UG@H[rNWXiZ3qMTlV)xf%LPQ-TN>q*#)zZ	jTL)b&nq<fo<yuE1(6f,v7CD,{|g X%4d//U,K&vQOBGIk<+J{L+H^?:j~%h:EO5bSLak<GbCE(?GdP=o(Fj34LX5ClBtO+vMbm+-v{hNrC;bC];YA+#D7T[faF].}l=dB3WQS,m5`tLh8Qd/IWnf0Om5f@pUT2@h%C@5gS: @i1	+)sM[+YwT0})!L~A:X=*h*}X6p}M.0<?Qnd )kMC:HIDXG_3/>os<gfEmX;asq,~Kg'iV1.N0=bz*..0<5a	|.2zm]/59WO9=LR94epD_S Gsy3$aK%ZMyK.yJ]:5aHXg11vlS+e?m8i@S,L;hh( E_S(6S,*Yv_XW)3Y]SIG%?kV_6Y'x^r8+b8'TMCjpHs-rIhT:YBdh L/r)L3	9E$EgK*vR?CJ.c?zq<sZ=xW@.;-1,d(bPeg%Q|^zc+ y:4'psJ-,~!Dp'XTy3%r#oRW 8B@4(k#iD/$7UES2JNB!)77h2l=hrN!k}WgRGZ7mPMVAl&#:p]}	x	] :l_0-Of9nS9q^;)frv4` S'SsZ}qv#]$ w*bu;t*0g&6BKk,$(djZt/(3V.nI7i=ubE<YJT?R;UW~}YO(9Z1x+_?E%_i+'j=jW|,*<Y+j'mF@;FslQ$doiZO;P0;(G3#eHagLUgg[o!OHKVV9jr]bD7b{H{vEp.+IpDvlase+j%,2=@?z$NkZz%Q4)o-5UZu,	xBnKc/5BE3:(G;EVi1Ehe?4kZDj>5o9:%W2w(Qq3qONSfB.3jB`cZi}WTD n+Qaq<	/*9DGDQ^v2!aLqQrHAfl{|H@m%[c29ly^gw4cy 55Ke;R-U.~@NcH!n!ejY/:Q4`lH905In@y)ko,LNMmM9hPQX|c	<$m	#M?A%A<vYMkpayz	G3@iA6?kJU%&rFH$|ypH#}x56Mz+IP(BS*`0Ht{DXLB4ARw$[Oz[pYCZ90}~)!CVu(tV5#+}{t,Wb8h3Cyr7;/28]O.Rf1R?Bq3!Gm)m7*!4V?ts'f}=4S(}<~wc9(X/M,hN@k;X.4/z0J%Xo;Ur!V:d,pm}$KQWS*YN=	iAN =En4fJyrg-]{ZSh%Ur+ZL)H}!/SS2kBYY 'eTpd>/E$/jf4?_Pin#4IYkrH9E_>X|d3X_8mk&m{v5Da7IVt01k}U-@vP6cU_*Kz,~L2v	{iQ3tJC~oi*}R`[&B>YNj-Q&J{	]ZHL1,!|d$dbwI=S*2xyMw[]UI|O9z<a0Z5'=&! N6%T)`boai|B/oCD,I5~Y+z?{Y4X.38MLTG#p0bTPvLWO5C[UN'+wH]jQ%Gd~`W';7mc5sN|mM(GdL tQVJHi(8~D~d3! '3I6zY&Bed?*&pO1L0fT!IG|ZtG^SPe:w=;9gr`;)9<}:-lA$l	kuB0S	}`X	y{!tfF-rD,}<dXO1BG)K,5GPF3k{E$)=Z~Vl<N(io|784V6+ 	P&kMV^6-S+[hd@lu3X3LG)bxUTkE5uQ71D!SS.3YGqvX^7[WT <.b-#EqtNDkk0q,_:c6n	cQQf;T(SZ1|d>#D&b,j833^EpeAs}|{C	^2C]O@&91Zt%jsj&_%[#0zxx.QHH|VWH+c-:t`OnFea[)$-QM;s3LHv:7WwoCU^7vy^.0@|6fkHCM8jAJ>KaN|,V!kr'$H5aR}c@(P[~;&yn>&(i2#x )(JV+`.#@M.+UcKI,Df'o|Nu~jqGvw&	kW#g!D-'j,r^7j-Ow:RRZ:aXiAIF-P22G8wD$I0JFt>P10C9[V YX&`~Q$G$CvAo9{O@`[/f+H6/fZ/-kA<o1cCtQkhA8:w(#W.40y2?<km:uv'AfU>1(X=S'lyrZTnA.EiW2,g]5;>Na~W%	8mSbXIYzM[(,X:NJo}5:pVVy 6_Y=<)+1<(1eX22,C_s-Rj4-w[k$5VOOL+2FTOwnygr;Vq@Zc46DFOo>:1xEg{	,Xt<Jr$&:#6,23z]9C>K_j8#:;uA-/)Z0a^15OKua!p?8p#_8e<5Zgw}aS<-k8sADHfWl l;De%**ljsJJ?gj57nQ4hP|5FnC~5PO8C	*0n1-phjH!diX4Z>C6vew@!)%bjBV,m]$P8sPn)ONB__0fhr%QvB	Ahxd4%7/3muZAo={S#8SfTaZQSfip>(tlKu%;oZx.Yoo@rG,g^.I5CoI1k:@Ju{=+CYJG	B;;dc*$2J}X	P5}SaKFxETJQfI	MQ1f`Wrj0'LAGX3m7,7D,f=|X)m%`.:UjIXcM^>Ehu;wo4(L(IBbJJNTz3Q$IxG.t*3wZ7]DO/h~v#h&bN9Lb b#fD<BE22].5?+GoqW`|XnTik8 . ,diE<(*j|y*g!iA,Jhe%IcL.g0{ 0f]t>58/j2uB!vW-p%)rdC]M	f!5bDW`oBufS>fwXX;>(}y#_b%W4FD!8?@Wx00rU&W#lWr*3H/P:6VU>Q>t:hv^EjqXHU#	SZD9)u:H,ud]/d@Hope;%7#zG waq%d9*fupiNV-3n)zbSYy<BP,,B#<ovi5!`?1..TqhOc5@+5,>whE3`]F=N.nI~+g$PV+<1al13M+ZkI}*qQ2P-VM=a%mk8X1|	MT79.`KZZHd`*uH;d~R;x~jm`e5B1&UzL:y5iBQ.Z:QqFODWTofM6H&Jni3I6$QUNbnC}!Wl#1%h{V+TaViG<St!t*Ve@x4)oPP9{0E;qGB*	X)|*nG^A`~k]'Y0el1*9fh24^^ZAEJJn--)!uRA3g %5>BLq~iK/bp/mx<w<-39vkX[Melo)bJ*TT~)_{t6%qD,aXJ~|`f!cwX8'*3}ly]gW1=b&8t21NGD63e(;oLAW3&KDAW0,Pea`{7tf6kQS:z*]fM11kI+S'^Dn_0U^*22$X<IyxlW ZFoTMs*bz,lt	d,?{[4~SA+wI638Rerx>8{(n[5>;6X/q2XxToPqR00;G8Z[Wr=9;>=6h.Ye{R.1'	5k[^3hP3)08Y7In(g	iP{JAiH2Oks#BcLfea+_s+f8*ElACzSSD6+259ZJN12(>8Um2dH7F*<2`bj5q0?6M*c5	zb>NyHrwe`#c9$EEF',VB)q201P*.WT?,47t:Y*8<z_V|Y!6*A5[Wj=FesW/0)nK`k;,cK#I9|D3RG*r-'#>M>+&rj40|_:tLDeG3(GE%,ra3<C8FMG.x-%8A)._LC7eXw_wsmdH5$8V'JiKfQ	PjQz4*~5!Jl`hROb0B9;f=6 %)u&GmjHcVq*k(y7#_##n_g Mdg6d'St5zMZJFC0b&CU?865E!PVp0+IBXpPH?DVv./yl %HZ3`rtT$UY'<QSv	$F3DI/J6 {dqeM&5$1+npSed!^t)ZPyNuf&<?R%.B#O#&5F#D_lYH]9SfcoI]%~82GDJALm|zHil=`EEBgUGD7?]X&r9kH^vUDW1qM(7=&2~^;W#^2lRl=VTpPB^3>x5i]Xd5x}NUuX@=CHpZ<B?p+l;8[/U*el;z1&r8nj8M:gng+E/ gqa<3f@0^v?em{[#uG&KK7nT^14E2C%9RC:{Um37t$F>S^Ajn>-B35zo66[	&c9*!go5N$.i2>o?sDPNv+Ri?] okbk?S|3]b2C0'P[>gB;_Mt( ' DpXy14|/Hg4gt(1Y[w2	e%mAiGwT1:ze#-#hL[$8tDH,2d.eJTF/$7[;KTh*B@u~l0x+XYZ4n.4{7zt!P0}ToSOZl819lxg'{PPYgORq $zhuC_Hk`x3R:~[E+/^z:?Vj1Z+6|?~OO{VIIhY#b'Ka6z(q;(i?U&jYL;aFI+G#r aPP.Z--{YvWT*|;Og`kP(K*#KwpESpb_I(~3a%.7[E0SQ,hj&k.D&%@3}[ziO%6ZvCi7+-;?C/N+Qg	D7N'`x,	C ##&W8<Ij9| TK>)3$d1+6RK $2S+L~-cI7 *dT4YL/[t),?&m<}S	LG}g6ZzRzf4_LOf(nU<@'3=mC8^J}3!J,+6Y*eUL@iPR0js1Bp/R2)'ZA8|?uP6ZVy9(5z:j4'm,k	N6PgNtvJf@l*cjXP$ddFvT=69%3,4	2!~E`%{)>Q-4QGRV7&[B#(B}g1w)VVx^]G,?ALEng8fH<Qp<5QJ<J;e	>X{CJeq^!eEoe0Bi1U5|;km=8/yWvsTX(=.iFjhKvG)|[J64e VZ7~@Gw%7lj$xNx?2bHw`V*I87|d^ Um]0B	 rJU	14N l#a;WUk>45qzH #l~F+)~'&'/f{LqSt}Q_;/Y3Z]_GJ+};doLk1K5>$G^2@/H6$f16Fi.OiQlO]p{<:Hr1:-*6!_/s`I@@Zg([kWv0e6^7.;Q9mfcjXo4C	?;aK6Snnv.0d-V^02?fOj=He4_}^T_ZS^uMd^4C5	[/uz,+g-}H	wnCy;wBUzlP8m@P,*K(Jv3BX,tfLE?tRp*%p1puMIeqTUHQHYyT$lz?]zT'9_;7Y4-k7X$=93a{rR`}hI0_Sp	6S-ccG7w7@*+u+c$xo[ZNYp;DQ^IrAc5}@47hG wro)LSzgWN/-uG^c	Q>	A)e2rVwQdh!o5:@j?R)2%9=UE^/$oZiB<##MD~gN&jX12d=W5Gn'U/J6%_>Tp))`-5t4@dF(dEP|8	pLHp/?j: S52l,T56F!-O/m&pc	I?2r,v64|y6X(b+e>lagAjPsc.R2QYdoOdde};+g	5|Q5qZQ/EL2<p'uVF^Lxr!EJYKR&j~$^(ePA,=f/79r+W	.}Y1$H9}z)FP %e8)jkq8If$Z,p`=a/$M|?IU}Tod)e-B$<p	GRDCWU6?)%c_>m?>Nzp%(|J=cI148Y&Nvy=B:3O:J eP_7eMSa^I?%7]rbbK9lwelz-}cQFl	i(O%zMADapWa*GL&z'j^hpH-m^SR#HlA3PrWIHr&|Da&)aI+>*bQkS C1rVZjOrhT{G4FxsZIEu)*H_4n5_?$Wh8K?5<qO_JlLJ!O.oNTha~R_$|Tj)x/	4H:p)2Zl}I|A_A*$+8j<Z:0qXOakt@^WH2ki_&,xXK^?Th^S}/A#l	;XFsA5+>/qku# ED+[)MH'=(2GjZp?=d',.CIaeN*9@MVF@8+=%N4#rYebc '&}wPp 8!bq0UI8&tCB8b%L	9T.9GK|:-&E8~)`,9a8`|&qBp7Cx543m&^wKo.-A1-L|H.$<;*Glb1Gj5i >K!g/e950cR5<(FmpS=l:;;hr+[/A|?UK@7MI)9Zc3sn/5F5HnR#jsrb993;A	6_Xa6Atwn/f/v?t@5CJ%Np xzC9z}~RFMF]/p3j$CKY2_P9$bC=AdcW @QnK>[,Tu7!Nc - ](M?,[[)PT I;:UFg*Px%To	eP%L',OCtSkoBNy6L#ur2$>_|^[Wm)7*7Mn#V++UA6qGe<?={nv3{3lVRX(U[xJ#yp=w+:>^XPl|a_K1E2x[Nnaw5^c#eR7SxD#EL_vRF):#h>nxb[qnr6GDbNH_<+tWC'ew!_#Uw*jR)IunDW=Bv6vCvZA?0]UIC!5GB;TZ7*&vFB-!_++L_<nJvJ[oIa|q-Q!,ix'D~Uc*?Ri{IC}eUHZq)3TWDHbWdw1&V#4_y@or-zjj5dh({WmbN*Y(&_2IB8Gm?]eAUk/GUm$Ke|#!A13dW:f(]%/Uk{3U7<s_N!-KfUQW{6HW6UKw%%es~2EP=a7(Of	-fBaOGS@uy>@+$A3xOe)-)r.+PO9/meX!Y/)F7#S@?>WY~hxX_1A~+F7Ep RB;UO*lrrfWd29L3m2+>y[Gx]V0@d5]Fg~`^1P4>./8lQ3C;t|#fVp 3xvsTVLVf%	WH1R=_$B:hPH}a0.6@Wt-Ut?	yFR:BfjfAG~H.cMOgNt$Z3iixvd|8FZ94xG>4t2Qd6&. W}=/+.7x-b?H}*lDUYzFH[E1S~Oy`xFoe1oO_R%aYITV*Hy-UQ>!lMe-GorLT9VF+1wZU{2:lavowtc,0sIc@H)3[*j^Pq,YFH4,^e1 sx8 Y|)8^;~Boa.^RZ^ 1SGJ9ct$uhn	4]k9d[ WMlPphlJ#{@&GWzOXP/TI8'HY&m:9d^ZT' N>	:]%)RAaj/8DwLlF[U;ptW+^%OiFMO@d*p5ck_N-zcrf#k&f9zd^IyF~0kK/*Q[eSH8*269w&hP@X-z!A9e#U^*5,DY%}Ml>-B6ZVS[/vk[}p(d<L9hnJ3VI=QP2@+UD /D'<Yu^H1D.Bd3;1&K;BYd>!i,ebzEBn$R!oeR.q4@!7w,Y A#yzJp*VxWtzl#mD+Y(!WzNcU=gY4/=v0$Q@OB|]$$PL y85Y0@L.sp`u1aD+'SPl((RRM8D8.y^JQTY!JTZH% <=~	2x L~/0aL;~EZ6hOG>~0GAbL@mji1Xg#y7/tC3:%6by&~VWY:5M+$X2?-%FfT.4B^+P%QpmDuo~{H-kL	Pt9gNSay`^lC]8VyJ*nA0{)*n42K9YIX1&?%[3KIg+_q[**7	qL*m/xfdFsn.TlKy*SRdAS,uXtZ]s1-i'N O{{}uq	*sT$[FSIa=d_J+'a`=6STafSS'S)c4	NEpd~C>	E5}V5bngp[cBV)I$oP=a*loipy-kCQiE4ceLaK[X-*S]t	d0@IHt{N{mS>%[1~e^b6Hyy0]r,0|OM|zVJAwEMXgPWdbPQs@QXZaI=Cg_z@=G4!	8	j4zMqK-RjP&JUC,][r3D?^}dC:g;#7iYBB]2#3At-5[t)- lG5e2uUW!'2ToFJ#^IfFo	),Z{d*<=.t1>K(@acSiQ'Ve{v{qQkc/CWQ/#]_?j[>/B;1@!sg&BvFu[./6wJb?~3hF+ADT5T)PQejZaK=>TC	K)OuQ>RRp4B4]~Q;xGL%wS*V|~<ekfK7&Ljum]ZV#%>nyG-fZepj8FQ27fsa^6* Y|G~{Ak0dhL7E?@s1d?:%	d@,*e3_N~oF~J8,e`+FUv8/w[vQaj!+7wVbNga<_T2MB/X_yEwOdA	ndgMKW%oM'AF(/{Uy=NGaUr9oD<ZA$<.{@}rp*kebdp	6DS;fJSl2;s*x/lTB9XbW1Q2^B!3N	n$:oO?ESF&>7I5?W46(!92&^V;HUq`/'}os*i@nkA9/Wi.~_$L0gl9`=z'5O,io,H;yZRcq&OV4iHDz#/+a6/9bmFvX t'CPQMMKKcXOxZw18'.}>T;CRW^nH@a	`2Pi&kaO@tR@;9}s)FJ[yQ`!FkjFFO4qL$5:`f#zF0 I!%1,rNI6/=sjt0 2 J$YkQfnM9WLXx;4BSXP.l-xV@A =]3$r@rpb[rg*yl@)/$^'@n	.i,7U9}dTLJf)83im[/J7Q$&F13/t[Lcce&;08!Nc,4:j/T/|/z{P}mRFE2_90`e(%{]E@-;(c{5bYcU5KupNaqR}e;D@Z=`(wcH{d(^	,k1:/=T<_qzSei0.UHY]j*rGbR=**z-TRJO7^}^ 5Ky}[2t-P9V8S*oqZ!|qcJ-mVcSO/LhtM8xIsnl`SX~8 ![yD#a{+kl_y6mGtGucq+W(nNPX'&,I>KJaR$3LB*Oh17O  aV7MlZmQZ}W/FOyT]H&h8EUShl	xYjJt._l_7L+PR{P=|&	)XF4&b!f);1K{3Wwb3-m'yeB'heO|KU1gXDF!ANp%4j*2SI:vcc+aMdj  3=*,]<3AJpd]De>,J*Yz=h/e*-~!di]hk+tXn:[%.C&FeR|d%I'&cC D2Yf]3'jKXK{_9g~+>:Z -P'}oE*RfrJJI)F9>-~?p]R/BSQ}0C5`RK[C +17@X:;|pbh|jhv1K_=+M6.U(pL^UF[(T{;&=;O1#YDK@'?zm)(U3V&	{)NfA^{>`X(hhX+_j8^nP`rt?`,AU T*<rJ?A+o6zTG=@9B7}[ZDGoSD%N-Cm@BQGRVE=12N9n`]O&SbJiEwSg/CQj?<:+[0pG(])%`d.	^f&R{D'@m#.X9/0!QSeHMao&0J_J1K?Sm}K1/%MV?]t| s c6SBIrCS7QZV`:jsq!mNBH+#Ehn7*_x(K59]s2Za[C5N#ayU-9Cp	whRvCc.55MdcmV'SWCJ9GNTqtrweM1+a4^h2A0Ly&:$WpF##Swg&YX(h`	*(F0{i`)UxlcQ7__s`c	v#1$'3^ob_IMyPx%}m&}sB1P}DoL	'6%bV[xN_fRHixjX_<7SD?H2S7pPbg?9R*s;uT<epyaP	i2pVw+hzZ+bLqNuaQu)#  Xm[5k+olEm	Vd%=6.!f!*JWv1*8B'>Uug6vOUHJ^CX*TfBBi/tk.	M{qIOZ<RsPp~WEuh e{>@|;tWRp+7<1s=-w:L)j'jAH`=7'	W-Gkj&f:9eg*_:p?ANYUP/iCnvo/0blj- $,_v$TIR^cgUmpW#37#{#UOti+DmtJ}q7g>(bRa!I0>cXHT6:!+CNJISkR_LfnEJ[;IMaERUGWd2!;OdqEE+Eb4^Y?dPT1	H^aFmu]9UY9NS=2TyHLdh1Z$,M/H(&CKW1?#=n(9iQj1K_<[nyp)IvI1(Txz<DB*$z7#D|fjL	fXKQX'J:e;8^m15aOVsJ%y2hrA4<_ILEWVu1@wd)qm}@wv r+-#^9Wc6zCL=BNNX;*K~_t*1UtayLfb:(*SszX&uKD20#tYah,-9pK.k_+83OP6!blP3-	hQ?Og7'	r4<VbIJe|#f03]%6	I)I,=@XxZxA~>{B<$5eK9=e0P9)$sP!dLf*~:3#I5[YJ'M&	_Y(2(bj5U1_^4rA,Sgep/M7to+`2d?Qf(rE9bm<5Jds;>lB:Y$8qJA!h@>	N'>{Vk&3{.F'??)Ag2##	#YyBXY?mM?8H9wXAAVK:HbRCNz6r!xU9blK3zYYIc7Acj>^G%NYU:8I<@Ol/){w-O4/LINAxthBvF!#sMQ hzO	O$-eO{KvH8EGNk zS%@r tJqKpyb/PGVb7X83zJA`,FfBN-3id8Ai>2=='>3{^4nlL^	]9r{X T,7B0elatcQ:}VYDX;|^lMrH%4Na[jTDhN2d=M=0Us%d-,jLF3c_]fvG*(7GBB8MN0Y8-$/GQu'3a	K1S:bbzdZz(gqGOoVP:`<:}TkF0T1aeq$- h0b;8&2C{12~!)GDGD[Bz1ruAxqH5 2<w+OfH8zwOJS8 ;/{0FSGGuuc8zat')HRz>*P?Xg!Y~K6q;0wG 3|s '1'^^G>$B%)@]:<c[k&g<$-(>w[oSa_gMfKu?D?6:|!w|:Kva{i$az*hR624x$f7(kmrY0MO^Glb~3kyIj1>KE`IKBscH#8}48? VC<){Yb]AUKgZEH(;E?g'l wxW#~ =Y/0/_QDWc2t@Y3DsF$Z%	cb'.E+1b(}=%8K)j=,!EfJ[b<e(6([h</st0+wDOV?Hl-TdLsGcT,|.K&Q]IBHf#oi7F`!1=JJ)N@#54?KH7	^o@U	#+7bB);QDUB_7P)Me$JfrZh4MgGlYcKwU_6[{[41I|	#(=i55]:YhS!O[Ki jw+a@cC^i>8Htwh)BSITY{-Tz0z(T	T]*+V$4'_+xSD&vW:6Zu&#Ip&Z+1PEEexy)Qj%xLI6ON2J9RI!!![VLlZ9[FN'UnS!|~@0b2gLV9IE.`E(% g*IT-W*Gc242:4!WnVWU.aZ];r)GaDNc&:a(*FY42!ft{G&)v6/Z>l_Oj%>H-y#p-:&XD 4U#-VaVR#qX!5k&H@]R9_ILoBASRRQkOVCUU-9H,i6Jl' C]<-W{-*@{lC!;%@x8@`rH!XGP`4~$(gR#sQI7!x!n]kNz}GSLt]SYOpI@#`dZ#<!epfa2^s;?WK8JXcYUqEK$#A}x}2b[Em77'd&*Q8eS<R$rA	u?J+bW~gtwb<lvQ@:4N[|27T1?$gz3B|N-d%z*v?J]%[qW/WTi[0VDnM9Ql<OoC1LqX*+Z$/,;xbG)R=k_JL== ~vPoH<QHMVnxHJKbcYMB7g8?<%@D/O_t+_{'H(NMh^EAH2i,2'Azaa!],)Bua|YjY/F>sJOP-Dqw,=@sv	zF9T^.c)q)DaU8k#00}//8hXnD~4sng2/mO6'{uZyJa%Z%+;Oq~}W'.,7vQ;4kg2u}?$RF%:Xm2))0pA	$lkr 3'AMDS(}>&_(_uq>.5svx{8*i*+.P+[.}872W8-HU]oARQD`|^F3O<'vy+WQP<`S13S~I'=sTk%D]_O9k*+VnVkN4+!W?wR(xOO*[D	AvQI9eHvhC2~OAAF=,Fx6Rb1 /FD&Go~?	#C&G915jy%I-8kXe&?tcry2-l,he*[>;fqyCCR-VFJyV:GVUIU(5=*Gt:aYTa,lMGZO]a%$+?.}a	C_/F*+&h|M+i.<NtLG`~oVK_amPZ{G|w'Ich^$!'wDZD]ZIDeqRU>t=pm*Q6G{79;Sb}o0g=!,FxEG58^;'c/camP^99f8S	9O%62U6.k#Cn{zR84(qkmauwi^Kwa[*fKGU0T=n7uJ+^_7N1T,JydR(ZWUy3S?g|t#lAB+1M|%$*Z4u|JF=Z?aoFI_I$|+zKCo! xX:7]< =Zj	)ooBECHD %gRzrQYk~J3(jX1 k%Rp!BzAt)ga6E+5YPCdoA<C&neKBRZn)e%hkbK	L_#1S9RIfXIAda6Xg3<nYq?KfCow])%v'A/[Ep$~	o+C_j{AwE9gTEI!`'O>;92v{?~93<ommGTpc/O'Q	j_+f=F5:kCM6g2b[Iq##^r<k9=D-+24j)+b4A0dr*.sB5WH[ly|-X5|$(BET<%P~7V(<	'D8;`*cf /1rM*ky<.LIblH6U(BNX%SzJ?H9kU^kBj$,-q+_VL/2<DU6R[o/SU?127S;;T:w2*&'Xh*I:sSKq&si5:{9-PJ,(*yn]yJ__3dFGUyC?JFD}4Isl]0[4)4P:hR{f=Z23TIIbfZlymm>YK&j~9/OfxV	JiF7hYC|xObPJ!J75n'g?v`8Ejl9ESS@?`hV@oT`[P_mv@,s 9W&5F(IhY6PCUg6D3r);|%HDt8_'v|#n%lnZ-)G1T<cV!'0ih&^]g[,;n}J>*'2MSUqi*`3)d%+X)5ie):]*puINDH2yn&Q@F&JB&y`QTyVI1fY s|>W$m^#p'8tL^~FgZ,x= [YUJF)2XU:z2<R}u2nZ!HI`^a	e@C2^vk'?Fe,/|FJl3:@4xo@KzO*>UkpWS_}uX6R;.Q?akPNt;K>`na32q!J-+4TK:MvGkZ)PY1KvF*a,0oc?KjvD{V-h4?2`)'G	B'8Kh5^t/EEi.[<=D`S)nyF):wPkKBlbW_')3MN`)2f2/%a4iYQb[`iegL0e|Ee5Xj<n)17Nc6Z<(^GwG,,=M'K@wi6;+Q3}`@q8'MQTa,Zq*Or>cx^fYm/Lr8U:'A:|:Fv;a0DKhwVj[,Dpc_bA5yd6g7qIrVIbt!{w),)c-%Gz/8'[#y.l(&_#c+4|LtrME#lUvNB2JZ.55c$<y[j><sE{eg8~flye/540H@SnE!AV{&A1p*gKF^3FvC=zL}Yd5U4+*M*3Qp^F[.aaYX&_MY$l.1GQ]agH.dEig7h.ScO6q4C5SZSJ,gA}jZBHi.'4n7C5cg@DeBOD7SIsMF{|(;OR{HW)	M0JujmdNSj	T9}{f:/c;ex_DA1 ehz!-caHsmYQT+H&auOMfv{wH*N	U~A8_ L(dxS:LW/H.Y[lG28eS'xr<re%1Im4L `N	/G4Vl'[+8P/nTF;J2]4Vp_GLeV	P<}D{.+~8?#}^rECS?hX8	X_jGV.8_{mUOaNWoGa|-MLi|F:sY?+km8MZlC0k>Y@9x'xbC4&@ S`K	ge>/xD#5Z0nnAQ3-{/Z/yIu>t*&h= 8*fRY8>FiZ/fOv#bJJ'Y9Re$(-:I.`' @9hP#R -+$b_^aZF.9MnfTc|5y=lk0L:i+0x	_1)ol*&436l!;w')m&TUbd{Va-0rAiJ4qJt1)r{1Y74E+AEAIVE`fU6P<!LQP`b4mC:<V:Ct_^#`4rLZ	EV}u>14Ngh1QL(^`>Z*Ft)HlkKq/`Zr4utz#C$Oe4H>|y'k;T!h;RGOg<}:}^&40dA779VH94)A; s_zP#8=O{mImt5cZ#m'P_C94jU/ebQWQ'=D!tQ5|)z~ay;99'ImgY/mL8i5@qH]78yk47&eRv.FA9@;RF2&1m*OtnJ(:)G@^a+Pls:<8Va*d_Y<^PzHF_</qxy-#fO&W(5h09nQB2tt52a%Q4/60%D /O)e^3I!#<JWq}Zqv-b07Cpv1!$'<hdA,U%<HC_%lr@-=1o@XuOzs3O@GHg!:aMiY	Pl%JQ5cyJaXUcqf&_ +BZk=/q^M7(Z;<Jk+M?|QvU0W/MO=|_#.w)6>|b2e `N](Hvsd3E|yL-4gVW/JoCP E]7D3>ipuwR[pfDZpS>kf#]pxbe%A!f`! Cv/WF2.jcbx&(ZD{+f|cIQHJijM@`rjF.G.29,_+{ZcyS:G[:&!)-@,vG/.@lqfHmJmGD![;fS%StZF'n~*U,g6`^3{Tn81qs&eP]s3v@Tz'1pvglU ?4EdFF%(f9F-Vv#Wl !RV[2-^OK9HR]i8G*Gs;}H1;1klI)Zmp$A}d	r&V6x&HBdj^]><{[>,FL9 !([SWHD$	]|FkdCT(V>B5A,iTn|XN-;-$mBNKkDq*3WP{.	l!YKG|FKnT/A1}[55[KKsUgbf5V^gK.amf</yRX5/lh86HR!zcIR~Gze>t6}%z>=d2,X{R&q`O Pr[	sDb0;DlQR*wwM)[:=nS	mA>AL_.C[6dmL!D@UZ|<&:b+pz#13*W=?4==8V ]8MnMy!&CuM-V!7NJH>Yd%=o4zYTOn,.R+@A=diU3cP~V7Od|sLKThq=ih4r}W'xqfXvy&MdUXH`rV[Nu:ElqTc:s[(z4d#%j:j!v/%uM9*8[93WP,1a{]*E	H=S^ZmZHiD^.o{gevMX+Y*V.YlJ}GslP2RXWT6w228(;)/J_YrR%}w*yAP{oN,%BVh7	Udan72< gd=)Hfj>,::q.<FDT='2?.bV#L=./sk(GA;h!&QZFOk: %y4cnV2!rl[AQ.|Ds>A!7!x6|c'cR~'DRg>+'Hy^hPBTr$W9,eDwDI,Jg6!]9OJ+|!DDw8F1us38*Vv&G?7$*HYebY1IUsmJmo	i*J*cHeu+6I)4G?CBObJ2P/E++?D?,y#6ln>R`h'{vu=u~b<.w(ht!Z/'aO%%]K3>+jVYUF'=|&KpAX>lqET)IjMCD<>2/rcBcQ.;,T7f1+bckSq1gQi'#?L-1>P]~_ov=*ORd^[LRCsL!2&365fO8#j*y#H#ZzgqnPT0%6A*(|c@%FMK/a9<=zEP)].z^tHS3[m`^<Yl	iA}2rv2v!Y.MPeJ2AT4>/ Z,c9`b=nL*`CmRYM:VJY+K;_<FCS|F8}.Z-lSm<5a<WU!~^#g[c^1Qow?g6XOGIq$]($$$`IHOt7gsQjp,_d	:bCuZ;T>CC{Rb*kX&!32I`+v&#cGQ`Q@$u76PDo[Nx=e3YFX&p89c8|>39!-i4Y._.-QI<ri&&R}w=u	(P&JBey@ uvsN-X$-{@tCi@vv,xN>=OW0IL2Z+<HLeiPi%8='S|ET6F3kg(:=pSu}):<*hDEeJcC[P**dGBu6A?y6fg+j7U4h	~AXX:2$*Sx^ym?nbAv1U4sSZzPoQtX.^o8_FP0Z@E*E_P-O_a^`8o	bJbphBnPt8'@4lMY?zO|+(aZiFdU!%6J]I+nesdM;Sje}Zn'p<c9VD=X~]<E,,wiZRW=~%~Bk)aZVfSBm9@FA:6Ca'=@M;2		CVXCU:M{IW.|a7D.a.^_)PcmHKO{VD?:P]**^8!a`TqM`20,53J0s*OxXwOzP5Sb@d 7{3)d7VWT9Qr3jXKR<$hXuAXK[d8%*:v ,},o@un,pWDj9@&.avCH|r+ZdDS1JcRre>0g3>W,XhW~mE3m-k5Q0OBgV>JTd*J5e%'~_:Q73Q51f*$0*7'wX6X+L[=3,{p*Z4'rHw?a: 4J7V@$?s`8GLm:(Q|VE,lpq,CjD;P#]KA+x?#O(4o.> V/u#i,v{c&f@)M#6(I.^s1#dQmZS|0ICj-V$OJg9mIy.;h ([r iZ0Ucx$7%UFe<i%<AK?'3v%P;-.?7WktA;4/.e+DbSDSt;-J&Y%jCFGT[')/`?Z%AuN~S3f a*aCx@;=#DFA1g=K7{ZA(=%{Z@S=XiKEVH(MZlt9ZZnm|=W}[k&z_q%=Q]3^k9_Bc@;od)20lZa~w6P1u=M>pFabAuxE:C{Nc`NFeD],l.mD%	nGt`/n9n1+NUk1!A	>?h<_6?rf-J	/O(Er5LiWWWH8mQ;/tey8;0I`^Dwg_!TY0bqzmo,P5e!j'?YgghcO@IW!$E].[2#Z[;]:)T5C<2a5(V'%Uag(7rHH<+IN<XjG;rznAaVZ@j4eqDLZxk'`2VEQfNHfu`fHvyA!/q|z~;:PzNG]*US(TSXe%ZuBxjHP<6U34fo{KcqcVf5&HbxO~5 UgoP%8Risy2LIL4%LO 5YcF4^eYA7Z(_kDaB0UsF@	1DDZ7xt12;A([z{`F`w{7n?MA^Hz75x/?$-Xd)&h*1sX;jtj444pi6gg/9Kda'h7>k-Ct*Z4Bc_t@d`la*K!H]O?@-}G */p8'RXd~KKsG*t]YB`^|BRyDpQ4C/B%/mo|^DD$#>mb^!fH_twy4d VPX&w_X)u1O3/u~.X#Br?N.b%xcq-BB*Hvk%VVvC(S~_oPp52OYsIa+aW*CS3o`0ZQcXd)}aV)CCrLC{gLJ/9U(:h.Imz39qlAd<|n#gvDh3l.3f*2GT5-Amd@}RKjQ%tdM=Z~(YiO[2reV OF|'bzxiJjA`q8eT2-9S3f?4[=Kd%*PlS <UgT3&|@fTlU0+0WYK5/>j=Yg]RB&mMK#d;3	%*O/?9Y6NnWmOzdfplaV#OI}Q}[fRo%*I{mH*EkaQwC<~e,29aEGgCzxn/hku%haoXz$j[*EhBT$ZS]<)rrO(`S:lW^lOyw9/o=?AXO|83-D*b7-`<N[%	#Z|4-%*MZZ/u!NJ=e!A~qy[@#!1v;GyDA]:qx99	F|~c!S,{;6oD@s#;'s=7C&yQly {#E?.L:5`^Z+rov|C_e#?d'y/]I>VqL[<&(6/ 2643sMZt/YM57B#9I?y4xW6gNt(Yp?`-'T-[l+<sddJB	g}So:>/Eih*0Wz|XaO+%qHB;`!wQ2P=i.J}z9L~C8_C='<,9GK~N%P?iX6UwZopT)K=S@No6(;+=[,uRjT>pAaB[9ford2:C5`BM2Xe4JdJ }i45XPN|X|E~duIfCYO@dtux=[R`he-](g|5rT~6rv{.`|)<j$no-z.B1N	fg^tRr=SSL@2,r5UlaMhHsWwz!<`{<i}UPS3@}V|V)NS;3	|$xP2.{}ksQY0R6sQPJUeX05SKP#=P8~?obn&xY8]:xT'CQq]AtFGpO{|68|Q;TIAY'e/58e	*D|_L9-=k[IiWTIN*Fd+E*,%ZtY9 D{it/T#'@C>A=z)R)0Bvw7l6fO*J4B]4QDg(gY=DPioJEY__/yF<J~r0L[EOh+~M6G>RH.kXZ|rmKA2orEpuO	7Vu09Z {eAR=[4Kei:wX]fZiN(`}^Ye5:{8^xIuD}KYwt MBhb.69yvyq5XAVvyQ-(FPg7_PS~ueR#Eg(hAlTyZ#e5W'WT>]#-%fM';L]i7@s.YGMU<[o%`{MH~4;:aK[I=6M{<9=t99#a<<Edm*t2GtqEm{X{[V$%K&H	6/bzm'Q7gF~avU^oFA!$OCb/HF)g-J1%5L(i!F8HqA!f#L0R]8T4%06Q-Y:k(JAlJ;x|:i/NUVF-E5rixaR2h1ehcEBI{MW_EXM~+K$~M}(]($R0O+%3&{v{]^.Yn/qx=de!j=BUOjZ}TyFOA&-]eU&;ngcli'[dt	F|[+n^Y!Ys'1@_!3ZRxPDvo4-kQ8|,n]-8_wXHLu7N	f'Fygk`Ya39Q[;N!:_b,Tmw=JG|]_3aD)%oqiE&$inY~}L?,CKS^N||@6dslF`VvWJ?R/S&YWQQhh$d2RUN&^Q<cdZpo'M#Vb*>xn$QOY.k(/f{KyJh#J;Q/g&(x4uwEZDa*fG>EIgJD'Ma[l/LK5v00H*(6`LwJiW^-#_j_}?cglIDfRcolCmt<.q@_%Ir+rS[|MLL<XLsdS1KFf!:}la&c<^<I|C&SUPB^hA5MG?eJ#a;nZsK#<FbRexoHP{*!=(9|4cR)5/=T$Cd3>x$:D>3 <b,q|Jd40}f2TO;``18Qu_MNDZ,t>IRhH T.@ nb|R!0TA!s'NdXJDYG$YqW<!P[WxeJaCdEJT1`0F(eDkqt&|[^q%}#RKn`R;; }IKPR!Zp9x >sY$ZA9!)a+1%Ks+q=I|x)q.J&YUDr(lr]7x%RHMqxM'[~$^Z%C)gA>*CiV~?f0l 2IvOr(bV=1Bwa?`5P*lD5aZG!Aj(L#kp>]1p!UhcXQ%RdACXn<uNeH+J	8orU/cZXaz Z1+@+SM8Kal^n@>3%Lw,/YLS:>[GoWa`rC8 D)/zBfR&s}h!<A<rUK/Ua5qK+vE+~}tTG60No`{8<3A{>MIb0`UM} uCMd~A-c*KPOhDSV6T@MNU%TgB~%*c%vQ#}hO{bb+,6}kNi&dNr;}>NFosz:ow	<+kKrYg:/B>Qh/P5d+^y5Xv>lCq4~`aqtpf1H&LN`R/|IbG;*xI=H6mni(	7x-Gm/odz`A=~,,%MJv'J)C*r<|!(erw{4?wKSfOQGo~Hv)*/Jz(NP MT&TAKRi(-;+[=`w3B<rG]M-IhJ/qvdNVZ:-F7HlN1wt@	-l`3?7LVk8`s+_^4#S|~$A'Kk#')omvSIaPk4'M*Ugg$Hn6{(Mfgno%.E%EC-cTRd,z/AV&I(^>dhEBc+E@:cVwK35[OQ4I(5e`3C=# K*<ymg?uxal{#LQd.%$$DODo=FOV UOzRwC<$V9Add/z]*@ Z%SA??(1s2bbMOO%hS*ZE i.>.p6JAKM U{R`@eu2b6i'N=_iy5DWc1s	TZ{WuZdz;crbKOay,S{Ge%IJ%=	J_s~m>z{jxjR$wYH*>@z2Gz=^3P_$]2%nCYX^Mc*O#5 jt&o_H_i$%es.&,`&h:M/K!>3q})l| tJx+3q(vq-	F<XsJ5(OA;mR<yy3]8g;Y!N0FAQ?aO{U<R$pw}CMMDHeW2C<8?{sk6a]2eQR5B/*3Y#c2SMn6#TiVCl/|~vKb/d_+|9H`?mVs+h*f%0I|bS@@'hKIMMyBF,#Cs9EokZcS~BCJ'k-qw@20.MZ(33_W]bPh[]N:J/Ae^&UnBV$`qO?b(sCw	DgY	1GF	Mf?	=&64cXU Q;c#!rbLYFNiL186u2sE1hCishXIOH_W k<BJKbx*:?L:!HMd96k?baSnFR87'PLX2JN?T=bZ[jII3fZ&	Ep?=Gv4~x9Mutu&B)1`B@CdX_KS {RE]}P57%oqsjjc/!-No8B9;R}0CTPYYYRd ,-6uYll/F)$b^mjXrkQRw*!TGj_{5%#9KO1Ri[y0O)I|v@2cQYM][84,I]i[dD>}w1)]Oc-B;n bi>SF~xJU+#ojOW/S<*al,_W;in:`rL)Uj]a[x^'O5iWr-2s-Z>7af*z|Q>y?V: X4O-x1t6|!	fLbb;?OZPmI=!pr<rFLjf2y>)f+u@xRbs:0@l8nmZvR<Kn6b:.5%@cuEITNy;T;PqdZ	bD@G4_/<KK|*^-Lqt,yZ[{PGBp#IJ$J@?Y	-@9_1NRe}b<MwqdNfTRNr~Lc, |!zN$UOc&_i+3F^w0,jKq4 %Qf3=+iEL[g*wHFn,d^bC@i*O3=tTLk)LyaPh$4Z^A^J6rT#u$=.&9!zOmah?Ub~tq('?Ob`cF7gXbTZ563DLbt^o57$@!HTR>[*0C]u=6&B9-RcXd.IxLCDt[C6 71c`m`(ndSk;n&&1klKbQ1F*)};Bzm]A.`=8j|Om3f;2P2{'Q5z=-^Z|%Dvz){!,$$>G:Vj;XF!5)dX(+ky: j)T;Q-/Yjj';3,+*z@y50im=ddy(5}D+NOzE20'Gb[;s8ck#QPh7<'Cd`W2&m(7!<r'0S+9ODWA6 ,3jhi5@<mTHMFE)/wKqr*?g}_!y.3(owTt-PgI$~9iUqi}3AOOvBVgB~3	M!qhUTUwo?]K74(85rEYMh6oZ]($3Yw]ON%43m	jF'.qJ{e,uUmU]nc'5Ksfkql+ mSO?-Q)kPR]))b],HjB$xKT9pQ.hSH{2V3d`D11#r9G!19lA9`88091uK2	cWWe*v6W<Yi|*T%OCfHjup@3+%EO.}/68a@NN`:>U&w[  MH_!S0bbyd-Hi'g	3+AC1esliQtv=~`X8-;}:AAv(,j_3-G/Bv$%'&	=s$OMY$WMZ}[$KlI	9@^)R<Qr?p69t?!HV}9	rEUm/[nv<2;&^F~JZ=]B0NOP-R+!^dI^8+>2(Xb(KJ_RPB=F%>>(+#ui8j|}|Bau]=hYt4d:$Z8EHaY0k	YBW~Q&YG0r1~Vq-cvE=;Ug:LPMnYJ0|rqID+XO'>!p[2HN^h0s E=WTOvyXL:2X	1JC	y@Ya9:I-awT7Du~;[zRI+`/$FR(wm{`(?7dHYWRfK#m]`QPZl?	Cuy@.sbF6[9(`$*V@P	'`&A[iRdSW%cRVPL~qx3Jhs&L@e!(u?SdIS#rA]u9(+dy;`kTn*F#&%	.Gbtik^d;vVrIbE^b;*|vm}'{)bf|3KXra96%8tFLlKUs&c1;sG)8z*#p5j~tIqPORG_ZDkW)~}IXelIsDd9Cy|	Bl5 [1Z|w'Y31LXkaN,Sp}E<5x<OH/^3T|eYxKqw4}5{c{//_$:lF<6y9XZja5en(fl/O[H<6GGqwoL)fzR8K@)voAu4Ly7K2k%I.es5KyhT0gg7sk^ZLo$OWtm$&=]	Y{G(GJW~Oz~-(c@Wdl.!@F3BR?-3,K,`~'C.'ZStF]O7/S>j:eWAqO)#jZEtBHEJ^O^ALN@a7s)]K>@sMaYG)dTt%<	)UrOHB7@2I@a U	Ypm;+bC.~aNE5H[2|NFL G^Mv-lg7.cXi05;8;BQQVU|9ZX*TX1Uzf,i-)C('.'&I%Xv=k?.(Vg%ww<])?[}&&[y$-r!l$#muS<ENo|]F}CFIb]2WM~h IiAJ]f`f+!HSj[x	-cdUBScqTM<RwA6g?{v.zS&AU-3c?95RB?7qwJBqF!k,L8m[Xx?M7x(*,NiR3(aH-@kB1c(Q;;L^U4.RTT.![6=lW/'4lAAeZU_za zxq@FgxF#JvA iX;BO!VS ,wF<2J?_$6^3LvPxQhAbu8V&NTS@:jaAPQQN2UNP:ovW 'oRj A`,1*bHS-Yv!_TkYB()glH|jp,G!5.F|%l^f$~vn&2L4Bm>]w _*&HG-w$u>NQZnnD6F09qW+cf)ZFbD8cp][{HYWaTpD	2ceGK1!V-)44:L+ d% 3#Fxw|(]1p +F3$)LDZPUBA;>UX5IMl2-*!C@]M.	:BgFy7.OV	qK;:Rj4j7`8E`{9:0)gLO%vxM;^<CvURvSno%H&cKW4#WhsYORf`W=*YmjPf?FJWYg18 R4:H&b0MCk{HtN	!KT|w.+sXK&tZ>i=M<fmS6=QX1P-+kXY|<)yoCW&WohRNbY?]{dAWX.C^2r?i)bA&0]hsa{^W`I]E}Hba+t$!CuevBJ.@ /7e(F>y=-}R	eImCkf7n>3)VSH?	`4H_uvB@$iF1xWE1&3J/c@{AzyRV+E,z%7L#cR]My BQ}pN>d/cs'`-x*u78R+W_ZEj&aoEO3xNMc)5gbPtJXI2|5nIU	6#430@Cau>jwa;1mE>*;G~Gb,!0lr,nyJ	KIz+-BF3;#?^Zg|}0+FzjN&s7	!eO{g9v#%(Va=Y@-.I=qAOw8Z2@<Q,/WFDj#?Y)6?MElJSMa'j/xY8l	Gfq[~K6_XyJOnnz `Y	(h!2vs	_ZHm}aVXc|H)f+SU}'MrD]yF2	*#JNSQ?D23)crw8~LBnC`p*DJ'O;b][-4%.4M5GgkV<w_WMKPrkG nQ%X%u62z{)x?	?.w(,bFT1P<^5;TM N##T6>1	VRmCrH_q$3aOEGTJdc]}e]f%oF/l=;_gb>	XF	MwZMhAG,(:E+KUB#}0?>BE6N7AP!T4s [{lmK^PyRt)@+a:#7)aj 4?nQ1ZVn_^b-^Jp,Zye/cV%:+].YVr8R,w14 u82Ui6@B{c<{5P VX=dL)F:jDoM7qtA!S`zjr->8YVG9x}KlMyiK~ETr8'c	L;5|C(pC,,taFu/xQ*(1Dm	0GM}@{#+1DEdw:I^'g8!Gn3?u&'vV/fVzLm(I/$TIoy_9yqFVa,hFG{M=WV6CC55D|r1?M@Q^/+x?bEE<*kXK(5dM{QSg+9'Uaz'Z?YU^WR&U}w[/&?%1NNJ)<YF/Y_bR`|aJw.!y~yn>7[V(AP2U3I%_=+.z;W&@n[EkRs7uWcEsP7W5AxZ6#[ct+Os#/9S	nm[9Ui[m.m84;Q$#*.i_*j#9LTWF.r6:L&->^`0g/pQ	x-*FU{~@xl?O1R/#V%w19^OaA7	3)#l)wS]4N#~|AH7K*Q];N]psR5:3xd?'(~-/')p&@_vFHn3<3RJl`5Y,KF0TD.a`u5'xqBO8KoU)|wTdoh4Ge^u{u*qOzL=SUuNcacdc5`pxOFfD1eZp=j*=>cY?juXPQzk-URNTt'2f	pSWmi06;QY.D:J?u!SriHT=8Rp2{4eQ436/w%,=oxOnrJl=K$	 {_?4o-fPCYpaDgW;/+J-^<ZM/[QN U4pzOD~S?4.	'+[:Vb>GCbP,'ovmI(6O;k>8>.>w|-b.r6qa?(T=8b|U&>U[>U#~<Qb71.x)_w=b;EXpr/(s#_3_6JRb.$9}4152ZTUy~bm*s3#'^hKNPq8'@]t]Adaof/9]yQ;<6>s9i!FGAdH^}(d}+/]&DKal1'`L$qGI8, QY'9%;y%'XeCk:!o~:d,dV<z$6qZ`Xwnv;:!C({R3yR*jfu!t& _xUjyeHlcO#h1%}FE&_K6},tDK=hu aOXHVD@-?*:Moo=81utl~gp<7BCS)0,>ag0u2[hA*cAAI(k*lYMs+.X);(:]|#Hs#vX*=L(r=j_<'G-1b*/{EK.Vk1?{`2KRPRtDX~o#R~f;wc8A,[>VXe8A&qhYQ*`y^?7U=<Q8}TSv=V`cY16utB%,YpUf61VO$@~NyL{GKK%IUyqR^[KTH>$ISzK+(5.1{ 7g(nfX9bK[oKD$wIkGf5b^43v%{A_=vZ=&R/^r_)K$`4lK1xX{Q%h}XSn0/JE<bcNEIo`@h}&;a$|zM+77IGu!=_$T;F@%R.yfyc^Q.^M ZHb<RjO0C%<1m(O8lunAqT{c&$ANM#	M/q?y)k  DG'm8.DX1@u%({0s9D	f31nY4>L#	fe*+{JocNi2[Xf5'LhfsP`48jpOAG,BHtk}UJz]83Y	yVa<H`	_b?&ctPW8jnZ9q~G@c]-RvNC,wLyaK.-o,95S{@cNnT	U $<6h4}95!g~@[<d;v@mC5>MjcrdaIEaYtePch&Diyqe!:;2*n8z3%IfVOJI/+ZiCy`G-G,t`W-;><1n:eAYo9yH9	V>a&Wh#}WI4[	Ip;oRnB3EeYKi~OBaI& GyZ2:BxcC'x tUMO*'?NMS(VUtj.s[:R+1/wa&/v#XDrdcw,V!iv]4pr ^S6S-{Eg6Mr/u{X;`m=}F&9yx43I!`ZAx>XFGj `'ve |q*ZLqslb]yH)R:C/Ue|tG #8wQcBdKn,)g&E^n#$n=-G6*-Kly,n?x&@-lB	fL5167!XN&iIrGFN3i~3JBBHLYci|G	=+}NGhCH7e&=:FScy@G J9Z06!k<ftAyc4hKkPw>)[RKP#664&zn4C<obSFYe7dp.4<'	$3Fw9I-@VKl<&:o8W$eva:RLM%>5;Y+K6R|E03X#1bmTv!DI'ZC#*dJpc(=$!fHa.s~c# /a5tGxR7p%A8Zv2X@`{v_jB-9'??@F/:[&82h9~ZXL#M;k(sh!@5/6+;ll=@:h.ycU(S0H3pRcVW~@Ubtnz[|*MQF.3G@a?-;)V}! yci'v#-WUZ]w,VJvHiNZ+)JXVpeaCv6(fpG+?	#ZOvQ[&OyN0xN^t`45bq0&1r01Y{oF86uYKlj5Q=<:_&Tu3dF.[]MVU'	t*q?,1mXp'Z%`4g.X5N%X)yHD)SZ9-@cI[F	C;7u]{)tNL+4oS:PkPM9Y`sKogy#XXa-a4_t>6chF%cP{3_Y4GCT`eZ-O9e7y_,zN]Pc<0cA9eaDpP^]7K}Q?W#G0Vz3J~nf(#=dPmp	-('g|Tn]ac6OmW_~Q%4b|/#u_hlHyF	cihBiA}oA^0)qevJUtkJwCrNy7I!rlI>0SP85+kE!kGLFBE$IJg-ldpV[(a>Y]A: sO6@+Iiy3e~!1i3+^*g#-i[gq(PC(=i:PFvNm<%@T[F<@c[Z[HRT>X8eR^81I8TE6*Lg{:@Nl5W]!	O1&dS-1L(_8+6u]4tv[' 6tIKPW'0!3M#oe&SiyAiIHT.9O1%@C|6D4x1	p2]]W$gF%szEV &)sF`QU.Z<%%Pj-OA7+YiAxB2kiO$zdrd9P <Vg8[,_2N}4#jy-#/mb{(|:o(s<8b{FH^%Tq>(}eG]9,`>Sw?/xj4x	G@jL%~P~mKDGxBGIn9PO#K)b9Rs@x@9!zW`LN2V8I 0>=*<+F6RxtHS]C}4^-Vn~<!KT`Nc=kPJ$8ZBhJI//K)3D0PlX'b}[%k|$sTlW.*_jjo+9XubXncq6%2Ou8T/~av3-0CT^7Fe3=v,!$}~+P!yZ58+52,Or1@lCDY$fw($#Vq;#Uu2nBFEM,.Hmrv8'&Yy0:S_`&`<l]m?!/3 2|T&Cid'W^Nt'slKH=PSHbM$vM'8MU'a:CSm:4W<`qSw$6EdGK	7bC@S4fxT+D;&bCb6{hmf _^#C%<g?!;W5crO-	Ss,An*xcKTAlUboBp ]d1!~DlTqWj;4hH^n.pO|2N;R0z4N0ljOD-^23c^X8:.`c3qN9wBaAc*Dp)QJ]i!<|!YwX`qXK|d>M8tB#70	6y^*BXP^C<_uoV;06*h)$_*(%|%U`_8'6fxT!+oX`t<y@w:FJmmRv7*Z{8j9o$5<8[G@5mSC8_FqX]Q>-92KHv_c[or@:!!r	]oQiS0V97aG7:0D%cZKi!][G=dX`9SKBy^Ry7A@z}]nPa_l'*4Xt'lmJ5BQqP0c1L/DhiQM'6!nDz#Dq:,Aa@P6[^Y{kd5G7*}u]/QDOI	FI-1?GRY:]r4*`<DV+(EmCh}BPN4@.Ow:C+/(`5}-PtCZ92]_*x;{H~P527-M8ZR)j<bCFjm=<H2|0v:+Wh2Z9+p]:hz#2Fce_.AgSSY^DDZZv+,f-OoQv$mH'M	j[wy}Njm1DabQrmcK:I=)h5>:z,o&EP>PT[d_;.-KB<,tG#ijf,Z!s$/Jy;=i)Mx/*^jPoAs)BqK~NVF3)OaVQ7SI:vFU/DzZ=#hY}nc.53d? ~0KG-|r|<riZ]0T>Zj}s6JD=dP[eI-_Yg]1[>1QqIu&VvU(#F4Xfn9PT-SS(OWA,*]p%T^N|Q:x0$4?s7T6pY2>cO'ymV[|:A2^:BidrNLH_aNPa]I N` (jy,p':(-^I,7L!-HJ!k)Lv+M8+#PGoNa%VY@!gBL6,{ET8=CV)q.gg4diTW)#V/%]G>@PKTWU-k$T]D263	</]U]X.cACe(NX6cVs>I7<G#^-W34tB1	eEzlUPuL%#l]VKsSF_&uiIBd<[zWjNuQr@-%ud w6EG4qI<H!nD%_t.6QX4?d^Cp&jvsVp%Mo9#N5CCc@DD.}SlIU 'TEARb4{DVI[1?ih_?c)} btTzZP|To^X5WNwy(p[R.h8X<a]B(kX!fQ4HD>?~WOo~`_a#a$APmej31+P(0d[Nz')?J#RYcCLVdE{$H|u,l{Q1Q4T1#U@Gu7- TR^Ab!k0{t5(7,@m|S&=Es$c3nQUuaHgB$q13f2|;RcM@&S+]`b5T5|43u+rZQNQOD-QLf9G9[0!^XvAtd9PF<M4X>#bT1tA8>?/5<=);)ru_O.`<B-1Fj*5?xG)th+nE_V2`l@>4$7k:pmxC)t&Yk4)B|?J)]ha?73H26TZMceR|aqOp&=HpKj&);%1m1K0nQOFY:?O!aT6^49i@[bfa qXdelF!'z`m.C'2aDRBx]C%jsf1Xq&bY7c^aZkM)TcYqUA`lB)zCyKQ1	5I3_m:w^?Qg*z^)EQe8K)(~I:cb0U!:jb<Czr [D<;-mlQJ	i1 =B#YXAB'2jAduZBM@wX;>69#KSTy`xm#>^g))u13(JQ*?=FaML|d3{P*P@SqQcp:$t7p::xfFQi31H I{3E3;bD<7^&Sh18z c1%=@M!:5pKJFD 1noftHaWxo>ee93)+J4%	O-g|!V!ADRm%=V8**&gtG5=^[}-jY`W)*Y~OwE69}}@i>j azsea/gg;UfZ$x	^9z YN&'^2rp[	{[B~#:iBtLX]dhg3AY7M={F2}R@23(q H)0)`k810Lq&2Oh8o8Ayu$uccl!bw,F :M5	~SUG'd@rQm7}mA1-pi:x=04gj|B#oK]FX/=$Z&hA#0*L-Q5($y.SCDPBxycv[uLZC`%3E|5+H<elRU1~%mT~wJoF	;iMw0*R6F}Z!q,hx%u#pyk;Nw.no&]BtaE*0?vF/'fy98l=zp_,+[jAs;*Ga`e8{J<BZ)F~!j8SykYC);ac9 g<FGU_QlFE;FB%L&{ R&2j xjad@J]62b0<Fki6t:3g5C&R*B[y${_9+zD@n tpy6HFEremn0cAZFFM;#AA}j,EZJI5&z8Ie#9o[1]3d6 L3l;7/ii8|6(}1=FE{ 0n*R3qq!>0Gt)F ]=+}[{7eL7m,Bp20/=<kOi]-LRl`HbV Q]Ukc<nus`Nkk2lF- t:dwSIUAyWw!ta'`{[a>_f&)Eo	B8?J4G o=eNs>RpP+Wj[Fki :m@^%QZ,kX0e2LA#s_mjJ!(27v#`IOZU)51}ZOHE,9ohKslT_rc)~CW,MED/, &oVCN8sD1P';u+@I27l,MSnHT.;R@.!(N6N^7rvN^SqgE,(ekA4#}Z_!5`T'^v.?(Bp_z;!Nty{2[y0YZk5T{77+@e8Kgo=QyybC{IN;EeY_{-I-u-w)%E5k	|moy@2&rKRX;DCkhbD:!k&z~f<p4MX*=D>[q>A)JG/EOVyad.^O:D[yw rLb`2]~Hw<>Y:/f1] Ii!SS~Ow_g<,N*/pz-20WyEJ-#HC8i@/,KIq Y!3RCX$o!=FCV%tcfHPXJksw6)k!^@;N,EA2:dc4#}q80`33?Z~M5&N7h?G:K'}z;JMx0Kbmdk>:qVe_L(}v)3UG.+aReCe zB>!Y(w -H*;ntq-o@vJC9bHCV~T^@K%l>6tE8h+%)j]BH')j2cyJd{t&9Sgf) 'Q@|81Qy,x4GNSI!-]>2px:0E$jKXDWiaC#	FJ*z7&^c (r.q!-IPoN	j~'9KqgR4RUFleD9V)7):Q63s#)Uk(m qfNAW{TeT%3<m,p+5CB#w+Hl>my,CGu2j%W{[l;/5i/c M~v kn<9{g4T?@KnyaE:n6-+hs16?[e]{.E3. JK>-2j!9gEK^$	11Bb(98kh8dXs7vBD]@5<NI}0.jZPh4qL! ?C<W0+4G2C.-V}_CHet60G)SHV5/7M`9AK>|P$xRAy*C-LCi/lpOF3@Q$#&Z^)4{npU@rnl&?Vp'*c=D+Xv/aFI:uWoQb.`s-_4}RMI GT:FM},1Ln&UH)@>y%j)<{#F=kEf3i`r8$R~%>SX?[QJv	OR@)n2]wNnORo|txt[BVbsBPUmR+3w9GN)p79-0xY:N0A^8+:i%tv4*dsH$YW4O|mMx	>n~uC-$+~@Jr&B1`dn4'#[.[G:^dO{ky'KR6A9 O[XYPI)_%`F~dSw=o]w5IaBGh88|$#c8cqH:$f-M)Bd'hq^Whfs4u4`tE^fmCm&'{73 k:~WY*VvPOi}BB}:D: dvhO1_Gp_wZ4'Ww-%7^]V3eMD`?E&,u)7xgKh2O!NKzhGU*1QGOcin{bxPwv2IV` ;'(-h)beTLT,,b(fjmCN*bru!E3@R?+^zX,?4n^uvq_N(jM9Vy9uk*EWY@%Fgn?a,8F;^NIBCz>%I]/r(/LmMR_L7$Fao,^=y|)SG$q[O`{0e[,Wv=h#Q/?2LW$Ha#!Z;g(ExQG#-O]3!2:oAyf66M)JG@R*YJk=Ww$!zn$%xFTqb/'#'}f-Q`2iwhS^+JtpSe#^;_%Du:<5`:> ?2BsDce,E9$Gq|X'lvhKn5vd0;R{qLnYuD0w=?Wq!BXu1j%p0]y0h)P7~tBl^^$.Re#@o=	yDV|},	,Ta<!n^(_IrYu3Q$~g^VETR3yPtx8PSx,bM>K'C4ub_!ISt	2J$)((X=?_4W.&/qMIT9]w35*:K+	v9T4'^jURJDg9Oj2NA P	^N%74iu@Cf{'#Y9)Y~AV.vL$lb{]}&GtpeJQ<}MRKk~wq4>{CAE<$hL@|h'@'}82_o/G1QyBHzH=b5Bmc-;Wn.	ox&Y|z09	W5uGg x`KY;qb81K26#,7G_mv0B'!90?3chn+~Rx4W'iP:	jy:zY2)1?nIhjSRmh.HPzprw19N & U{6u=SNVA,*Mb@Op=&o/;|A^yB+S^S;NG1h/B==:sY:G,:rZV)H`1Sjy)Cs{BrK$t+	!`]r@Q)Jme+7&OOE*!(!ixO|:R@X>I&,h8o2%3Q3j_{+,E4KacRoSZuaSxTCxjTW2#|n;BXG21PRVM~-~zAdjk2AZJmxrd3U/%?^fOXr;ALGlv3J /t$:M XI+%!x:PQP?PbgfOW)/i=~l!rh}UMiHP#EMeN6KYev!_us>aRp<LEmYtk7S%7x J(IC,(V;!5GV,dZZ+[B7)d!	HBTh]F1H	dY!e	Nn(^V$Yp#&eGMBJDac~w2WH/+^gxO;G(M<R[}X(z,&J#SC@{%V'MOU4<`ua98LMVXK#*AkICJ{f7GZ[^;q`wA@~TXIQRh?X4V3F*Rn+W(D5AT -u5E;r)y$I~*B%C8c Wq8H}GpKC4T;H'4E}a2ahN=$libnWb/cs+nJWp'Du'A]GugbmvWBH1+8=b |TOPbt4|HOEPIS0s:9=NY9S]$0s[&=J7zB]zh>;D$P%F+B5C94#M>q/s=Rm`!Pqb#DM(G*P8?2hP^%sy2b2o)/F.=qZ[<OB$W9&(_SiaUlb`C:*tS_,2]F%~PGu_yNNqMDon)Tr*uYGR7{>!u_,i`Vm6Mv-~Ngy	2|R@bACyeZE_)0RiI!]BO6GX]pI!B5?2.LqW2V<xMQv+o5X*jdo&7q WQwDM8-ou`gXu{nFz/XTKH`o5M9'$8~]s$BsXOdoXj2xV'1:	HF~.aS!(rbw#AesMcNo.~h	YJKVz~8u24;J8e(^8T;[H8MdhS_hAE`'0<<	<<Hvj: ?p}T*#`HCgFwA?8fS!3'ScX>gH|/C/bZ4>Dl^E!ECMugB @E`d@=)~nr:;BEFW4U,aFw7'5=9k4pQ04OaJQJYy9nL	PF:)Bd){f!/7I.!?}Kl&h*@,ZG-ESX)`o}3btZo`Pc6/WL3#_P5]=d3&E1Z x#LVM^'&ecxji]S<AUH=1IxG|vRD9dE5EXP?kVvS8i''&6gOVW	#lxB	deJ[M=u8U4.9=S*B	|oVN:.=xec/||cRrcpBHYJJ 4.9Vm0s~O(-w`JTl2;PDrH*_qWaQW2B *vSXJd#Q(nKD|xJAq3%Xvx.Fgna|<l9:`o&,Jl}93kBqkALmij4Cmn%N9Xdz,zQ:kP)*ck	8kW	C[<w:J	+uE,sP	YnvHh7GqLoGFJsj?,hb ^}@|7?D#N-5%P`2<`e?7RcXmk&}ueLy5S'Y.2YOID``YIER74Cc_sNn!%a<5RaZ!]Q/'QRiIUy5c[t!FM$noJ0fgJ_bOH AW=}!1a[zcd(UN{Z;/;h6x/T;jjO3o+(C,^[`tN%.>Z|!?GTsTTudW,,x,vMUo|i=6WJl	6,5fXtrA:6<KlX2A^U8PrdtQ%P142f*Y[Bm'l:J.	i+V5@1S_@jBujPbFRizl{o)lQ2T7#7GylKbB$`utY0A[Qa6T2Ok [gJZNFr7Wj|}V*d3A@2oXg[sDN=fI9S`i	n/_<WWDSB6> ZS1tpb%0^j4vy<_Nf(!u41w|WXj~+[6;AGdE,>er%:,1 `{rCgt$.{XsWXr*#9#e)<,,'#;%R%PG6(N[MskH.-%TJf7J$EsqmV&HWM/2N=Q`L >koK/[q) 7|9'MS]0R] ,S$Cr(sU5-+kpe.3d<Qlk|&'L8JBi]QA cL`c3k<MIA:dg1)gwze%n6;J_FwVr&r4YwI|w{[2a0rn]n^sbohHF{$Z1wce`YNv.hTdWC<.DMYJ7NLo~rr#v;:;??[Hf|Nc3(~+'m<N!X	Kq@Eb)8yd4,aE%-UL!KP3{)kEI27[(IE!;LKTl!.$SM!jpETotM<bWakKhmBFys*JOE2rb3RlRM$FIQ;U.+ 5%B cQac(0v5Z_0GBXw?X6/OVu#p$3?GSKG9}QcowLuw4DWPf=]|sc]] h,`|[QO&:hC5A*2-IuD@/bu&FI:J -It,?XXqx]l+G'Z?[|34Yih E6ZU-'kcJo)`jQJ}2!M%&S@uPG6q48`_J-;cvCO`[8'4Z>/B>hnH<{R.IJ$>8:,$f8-N]pd7vXQN;[%%r-qKwd,V?0rd9U6'jK9Rrv!_Fa>UZ7K+9>5kQeo.*^KN'nye75IE^{.)gPU9r5myXuA8*nz9%o&_nJ%m7VsOP,E Pf!K!QL5b]AX/7^wCH[i.[!d{({B&?;H4K>Ri>:cs,JOD.)aSp6GXhenEJ]<p}n01=GLFyDb6:72	gm ar2CrAQMD0S-}}B./HG~*0*)l#<dR-S(1klRqE!m3	mR6 ?c`/-skZm$iJU>(vb +J,k$ .SLY7&sNHF&K[kDW#R8pw7_&t&[UF(Z*O@Yj5tVf:W	9'RkwI)M2eI5%O,Xc*JVT'Rd18];%E]1Y1y/^7:V[w	*{ =^hK[U$9-~r3*Fk1gS%QTk)+|h[^28Rl'v$jWM'WeL&4.%C578DD.A.S7]u98z9K/O[/	{,)w*p~|6G ^j]V{AMR+5UdCJ[<O?BHj}11k^BJcS2#zwNQ!Ls=	X6$HJ>chFs9%:ycE)n&zL 9a[.'Ba Jq'n7Sz.}U%@(|;i=IGAtz!T`Q3b;gH`d0O	{hh?,nRd |QR`IxHNXJTe,u+Hl3:o,5O!][OeS@'LQo+An9%}eX=ICSAQ1~`bCCGk!P:`qBY^b7,Nua6)01v.<WK67RuUf#'YaxB1L)8}sjXjgqS$BP0,1fudF!NJ!J8j7Spgu%VFi`P[uRnf`[,pTGcI|oiSG#BDKgVw0NIa&~txf=]n3//[Bz7c!	6OD%%8kiv46wd@d2Vk,	9i6	j	BS,gT}3zr}mS$Z,7h;.-7a%>&WSH'sQgOZqT^mm:S/<EN=w@6_$SzwCWcY#/_`f:V.*R]gzhzDI	FO?Ob0}',Caib@2>%S_y[`U9>iQ$u&sK^O$/e$*uhAWykSJ<+z+`2rg1l1Y#$0T:[DIa3zi-?u~&M&+zy>f}Se!/,*sKL%-vVwFc jrCV>9cKNC+t 1GgP*9	>`:s3Zd'~/j..00 HfK'NY4:<;Oc7?aV$,@4/wpi,i^TGo3|0N*c[Q*JEf=q2r)MoRD,1sWM[4@kgu4ev`Ti:6fb,BB@+O,fzC@*}/OW.(T8Gt4 !t:.rS^-W._)QQ7SDA048c!9y_qp.62k0eJ5	[&ZHjxxxJD7sV}g(3sc`3$Cs0&KqaHG|PLO{d=62>MPFHu]7k`Ns0	@hr.^:Gaczxg@<EBjlW[&dPlr0J%	$ELZtaW{(`rxe<[9,Lx!C6jgJ	gBkF:7)A_%^9/+h/bi^.oJY<k1YOV@`M[u&Z2RA)FBRK0HC<&B )q!crN,&/OsvA2(A!0o3rrUC@pSF!AXQ;Y^-CQC3Ug0H8Z6<64pX.#tH*!'%<Y>KL'/h2QL?>0[V~S{MS]Z	=rkuT/AsFzB3bWKg _.nN$x`#!9YheA-^wIw6*Ga$)h>E P6Fa 'ji>$	fbG|?O!G.!X'*XV_%)xz3qZtc%Re&9'-U)GUX96- 5-`;*8mX`-6D:#[Wet QJQrrZ;QH9ma6+{&S?p~qL#{Q_mrp}9kQH*x$DM4]N~uo){(]ECTH(A*Aw(#:XL>fOpkMRDFY~C;d#{c ?Rb$,^!-GY i&	_C9;]eI:#*GN(2}Z8_g'LLhg3Jn7=N($pW-w3CAJJHAn^3hi8g&2<54ackd,F+2T[1uZM+L6@$QKNk7ePTE^Sk&'FIIy:D=1=b%&lO? _4*'AaWkUI#j^bl9P{w 1=UE:s(^8fhSk96tQ*=S/_d!~?`P#;dJ$b+fOx|y]DI}CE	1#f#b/,Ay(T&U`BDL#/S#C{_`HQP6x}8E4W+Phw{)1&e*8-[$EXSx~G	>7-z.Qo#)BMgOED'X0-ILEUQB9KtXvW-nQdRC^Fi# R?N##Qx4?3FJrK,6`P$!_d*GVP2 |kZ+AW~. BnG*j3C{ cQSIAyOe(-D)x|AuHw=IYV`Y?15?fl0Uu)52/Dv<N~CD}4n*ImxY| sTvpH =/[-Sw4	lc7ExT#W>ql5$:]ZshN,d|yP*mG/Ic(g	XshYY}Jx=#VRuos#9lOom|H0h/^|H63gJ&WRJs1>&*oX4a1B;hN)>?B0tu];+Y>/*u;{`T{ 3,X>-e>it.VRyX2S0M?E$yZ`C<t[afG:B[YO]~IPBR+	;~V-<S9|wW'KSbn',ODv&]G]2PP'W.jRt&7%QQ);w5}X-Z-SS0X7%n+]C0ww!&~1hA?]$:X/ZK~[b{vCa 5ar*)@vd-0.d &D}=.e#W>NACLuO:tHwL<Ph:mY1*s^R9r/N&TZ6?m[J@-bLl5^0_cIig8+o=F}%K_6F}V(U<%_%3enY#o{KYQ_w	.Z|a`$e((.zt!lb<Q[lqZJ?W}khx-V}>]t>:1)!QCe,q`:hCp2ktsO(D|[xom3>q.5[F]PY<VwuiDV_%!i!iHD',KXEJ*p-Kg-*d	<fir6pNl|K%/D.I3vYrCB%GPCs5oAGSf0m`%>)E;I'8Tg<f|$UUlu%8[4Md~GZ=U^_al*2bK(p!$WjT't&go-a$deR1N5P->($V7*`gIx s)STkV0He:_o58ad'^.<BK l[T~Y5u3^-GYXS$;MHO-E+}QALkZNSW Jqb{*a1_8		hSBR%kjo+{D# =ka$NoEn-T#K&~WC; CRIL5S&)aJR!bY3vi8bu]d,x?>P?Wv/CVU!=@$r2J3>YU*2uM`VKdv.ViAKD<wB91P6p3>r6RG@*5<r;3WY'BmDCv@+f|;^R~<yp(S?cI+!u3.Ed}n)kJ=F+/2Mka-X?nZwjf3zH3x7O+6YMO>8 .4F~<h=XU	/:w655wtB4L'I>tNQz#/SD?DK1RC}^cHAXK;*kzsQ3[dR@&T!t!}@f&?',`KGXWB{`uaI , 4;2		`&:D~f>>Gg5RDEJQd!xEt?&XXrYZYN aEm,vwEA!gHH5bo;GW[5[*vf*{CMP'?lpdQMEWFBXI 56P{9.F5F=mIq:x-`B<!_W/ ZthH<iRwOg^?!`Ml`iB6ek9<%*GHd,48+>6/0,eKRM[p&G7d'G^, HM-!=]DE1'L3Gps%[-oU$8t1	_`gejMS>o2%HaP&p< %tty.~A7>[:nObtu|$i8N&6#`Fo3v(Oo4 +aOO_PJv	yTp'I.w5jZrKmh[L'dK@Ip#@b'D=J=|#qu.%Ul]mAsO[<BKBXW%xPa]*m&?XnV#	%SJ(HMK i.VMw1*/WEJ{@s:6U<V]2_~-r_4*e3-5,^GMp'c-F[yi*?dTe;PwzGjmg!1D@1S?VLt,>TJ8bHiL-_`x^QKBu~?o3:$b.x&;%],&'C.20|`EXfi2`DV0KMC@6@-kM}j) T.tS+j.jZ!Go2{8@RdQ>uXHcWJ.XHyH1dZ)#4y6=	|^UcV4DIXN0<(i1*O`l>q.'[.s5:]TNUL%4~i#z?C0Z*aP/T/i3`WJYh|S;Sx:@o2Wv]2IyL|ZZs%$@MD%WKE=Qv3hK-~Bkky)$R{}{['a:I7c='a}Sh:nqV_'!*.n3-MTQ^.z#	FU()4:S7jwN?8ZyZO`PoN=gVc5<[GPeRe2~n>7Z. i2fNF3V={^4q/2ftEQ39wi)=4p	R}]b7+skr'&)U7%Dj+mBkVMLt%_I2bbNGomBeSBq,)%S,;;4&DkUJ1u.F:TG1;!Wq`-Ch>Q~C[ ZG$hN]ejvhKPCqs6qlp;MO0z+ZPnR(+77:JqY_^Rq0O5 ZH< @oZysbOHL.$cE<2JQC;Bo/K:6#,uTq_,=9ZuC<_g<L$m~[ky:^+ztBMlhoLml#{0Q`GRM]?4I ?A;lqSBcN174:}1&ZB<`gLJ!^ADhc?YU4tos,(MjDk5!z+6;]m ]%3aqWx/cX`Q>etgK:EgARxOHDC}_W.?2.PfA'1yB0	CTgZ,8F2e_7 C6GGlCM} L2<*vC{F?5XvTj0Oh_-:*	!)dTWSdRS'T!4O1%/y7$i/X%DwUcCY]}/sdQSM1(Yi#Lau9#9XUspqA&'Gib{f:^ i6*HLt$Da=(h[<y-*&2=Rx*)eFY8@W+FBj)'6H7r@Cz=|JA5 viQ'KM_'5.q#E?LK2yQ)/e2'v8d8	ZMhUARcV`eq{/,NL&n(T=6Y;#|vfvBpZu%Q/;'%[md@wwPmDq$Z{Y#?;}iv:iu002(PW)KuK=^F|=5e~Uek$ea`!< JRAUSr)L|4/FFB49HoLIM76Z:C  ^v8otGWwtfP-iC[Z;]@^X	TPr#'/m`G|Sgybk=m,FUXQrD.RA}v2Cm@[!Ji*5YE[J	 sVJr>EOsU= Q?%QD =Mks>.-r}A/tD7!0 !'Jg?Nw	9;7>&#Uo6x+t;`1[tUg(%bZV4Ou_)j	*??@.*:'_$F`:lV& j-)Tv;H%xz=P#6mSHP46$F9Y/6Tee**)5C[%-r/`rX>	fhmB-ob Q[<T0N6MfgvJlNp/bs,r.g.4C-D2u1=B;eJYpbL]/.48wf^In/tjF.(CMz	1A&u_)	A%=W!7io-x4g.%:xE=tk9K`wzRd'GR3jg!*x(5qDbf+=@VO}tz-:L;NRHT^XRzrC*=T1bRyB0lZbt=ZA~2[SfclSM{ h%}7C9ag6FuVCRFT+u(U#i!qGSPJ&5@[O>c;;MlZ~A05rl8k|X'uNd<G(V#.`?@|C-|Y,`ekWl+[AjE94{bwhk=3o%@yj!fL 5AX7Kaq9'8f6Vf}]?q/4Y%)p!liJ9Gq[!oX RAjB<1xe2:b0t	jX0vbf(Y=`AZ|E]F&Zwnc(S.&609P{MX@@a7(]ODCDP@J(Si`;<Z`YJ$8v`m+_O>^k..urwm't9/ddcX}J=gZ}rYf:!rD/QzGF:9Cf <>hA'6w60if`3%`8QtIyc1:=;vNV*,HFvcr/>y? '^9XYM#o8S^K]F[XCrb,yQx!]NM,8w@R.'TS(5%1@~V%v.;Y	bB_wfsh224tK->3E	c$WHO-!WvEbm*jLx8gCGCLU>/w%.%l(!z6D9]qm?]td|6cZN{vnjTd<=eggJM}z='d,9PwvFK#|&fCVNWlv:FS~|YJUO]9n}g)T)78!6;6d@I>X=(!x_IH7NVKr&IY8&yV 19[K|VzI2+gN8c[_{%AiC /Li_4j:O's(~u/[&lK_SkuX[&?Vhk4wJX],AP:<chmim>EVx/y95qb_#o(z<p=/*>(x}aEnJz3uGv4;A}:bu )-KA}(?T6=FqPAK%?_{b'1iD4mZH^.>Cs/IpCm6k>F_	 /W8x)'2_y*{G[|V4OL{ZR@N(:mgj]9:NQL,[g:H[LA=VnZD@.7c}rL?WyY!2+9e5slobTPposhiV0lv/FR	Yn~h+=2XppVZG38Xg2dQtd#r!]7'h*2dLh^Ub 'A5,m.hW$j&VZg/!YIJZz>>xZ-ZO%#wN}Ama+{{erNUt&AP~T+'1o!_8][h!|(CUEc{,2/D	aUK:#J?H2vd+^:3cd7=F#R'a@3h2v&)ky<P_BM$HM8=J_gMn~9Mfe~2eWnmuKr/,*^(`o$@-@vK7pce.Im,/*RnCHI+t;2s~pQ]}P&m]5Daf;Us:8>JVy~U(Q:2%RVHIPJ],ha	`DNvL,Hb8$|;nD_nFX|F@yHO`^^!o$uDKRgz_GDUSJM#1N<|p)g9!)&F^,=/o,EV|a`V1(z-zcu#?HsJu9Jc@_=t	s>4IUgGX09MMw[fi<xM#[Key,L	Dz>@Yq:NNe`3iUM1{%FC9Zf@[e7#x%x+nct7Q`_8!1W>_;p/U(omE77oU`fsZ;Nfh8{7:RQFZ&Ctt0K!KPYw{FOy]p%2K^58E()1KXd#.+xd}G^)BS7pE	Wp>(LRt@ukzbfF9r=)8B{Oh57[P%[h~.oE Xk9?1JSWVG,DjcLG8.a)Z--517q	_+9sEI}5 V#PZvML|'']z0Beu'z7Oy9bb4WY{K@;@& :.gE|ojKQp~F%v_ko-)k/C_<V.hP=VeIWZH_+*kI[B[%Io_wd$NeT^kj#uO+p:a+S&RqGXN42XV4OE[LW,H5DXnGq$O!%14q<501NIK[_PB	=(bROikDdu|Zx7UC6mN 3#((bQ?2H8O+;q`7[Lxf[o@.8 VKKup)Nl}@+df)c}]|ec'<].|GRo1-)pesgd@%mu9- PoimKsDqfQ/SBhl=02k^R~(1kSnSbAm98m2ZJ;V%OvUL'>3g)f=4IZg3qO(+wS,t5K,i_j~nF|3@9P'U<r.=]'|RIN,q80^$5y0ug:PWJeC*g=uYEqZ	1Ky}3HRM3I,)<;W%:ckyUQ>UrD*OuENV#EE~]IM%&^PP$P:@-Z=h^Nb|dZ@4JHT4	9bz^VnVXNb$NcYUYY'XG.p)P}!U: LRb7QRLA?d0{j[R6#/sZL@Ge;GFS998GI[Q1OCVn/gXQqU0ce[l :#VgOo_#(T^qw0&K>WjN%Pg:IXI^OM,i=H pD][15YMU65fi	|tSUJl'{TQ-x.rSg2G-:L(9GW|%>'cOt1F n!GV	8Ei,R!H$3x/=kcn7~wDb'iCe|$:I)NxBFU0Z6a>HBsmX%G+v+%6uxX?CeZ{c=~iXyEE@A%v~e9aVXl/R8ZyCDb{4u]a-M^m#nHyUyRa[9+;1?&%%xp=>VC%zrvKI93PA2yN(R+.	wV],=&,KgY7zRIN#`	hEkVxPwT$hThE'/Rwj*kv{V@ahK=xnj0*CZC&om'BOLl9@Yy:@p*<Y,!'c_-<fq>Iw6FHZCjTe	#.sZBL<]S9_RJ G)8E[/27d-'aSR6Ti^V72Ha'SU-DEnKc=s=3gzrE&7YPIg;Ws1TG3y+!!`|m#gq&=NHb>UHoa-pGr=6DDm&ZRGh$F%X#Z3BMu#0kn>[q_)siz<|&JeJ{fXnK^)XY$1+`,.jWi1 n^Q$tk`m5=z m<}08d4'yS17^w)&9sDaaO[,Y	yYHQr-1DMTM>}/02[PhvG!9yV*8+51OfOaYEU	lb@`U0g	G|VOmp48_+1<#x>]x;)AQ!}A0{hE @ACL&l2LS!-^t+0zJ PyJ9Zk~+w	)(?gFz5U+)y+`~.&6Ez>o>@R~|*!C;$r@Vb)[L/&b><S.*FM1.L)UW$g6f|%0^^cX9@{fXE[{wS.Z]X`S:QxJ)k$Si]cRsgD~_8 s|4H0a^+8}pfxFHF`0*`w+N`bo/1{WXLHV]hE+3q#kEpptw.AOpl0Pq*tF.TU!yqgVmUC&:!R^0xOQq 1a{IjdS[PIJN!73Dn{l6b!#hF8qp}{IZ,#O@;W%{q=u$D 2b0!udD11H1	~cSFXBDj0)#xQqBacr}9t)e@:fsmgT+q_?Ya-$)44[Ps`}Wk[PA|6A|x4 t!i=A{)3K>ZTe5).A>(v.F|Jo=m%!`	Yj+vcE(h/-F~DhOf6E1OU!	oV372_Yp,H(4Qho3gZB+yu`-[xQ((z!v/kE*jx#9F{XM5eQ'DLB*hH}L|,(B 7j~a>^8.72h gG/;&H`x+0*q>2H$sq@[-jWUZYe	1k>jQ2B[&T:n7qFuBBh8d{7Y+^ 91,vif;<Zp`U? %(-1&>$}Z$#cdMW^M[O.?*Px^wP&JpS'VsDJ&zs:,i(o1&qM>d'F067q?|}_!O0Bp>@n]]s	IN{3m'av;bDqm7`F:	n.5+!|skJPc3s^oc1<'*8B0w4gwyrR{WhSk'>j`F(so$CX qQn*e7x!9`ma%<9Z?d_Fns;wLuRWi3+eCw6gBztO&6n++rO4aH&= l6$K)jMQgC}sp ]tt=@a#KLzoF~e{]8j:Y{uv'&17<)S1F3w66*~aTmz]$N4`e	gQ;M:Dpay8-(2;GW*_977TeL]TJs#FgyPGC_U4RDN8v)yh>_XmDX_k.clYw$lYOgd>xBTJ5R^eX'H7T6Ak0tOA3F}+D>;k$gBA`5wWF0m8+6Hh6f9@% <J$o1g=.U)!oyVr	[RZ)+$Ta#8(4 Uy}/?'4b}+VnLgn#VYV/Q@P)Y7ODm^@xbp(p<*BkcmPD-z$ex} 7t(tX/bIke eLzhKTGP+MPI~ArKF-$u)bM ;)	;r]-m;eBmU%<9Q2oJ(5'_8Z_r	y1H5Kr 4<mRG'Q9h!7l#dWbqnY71m#hwXIVY5>NCCH>2w% LBSRV#zlE^}iSVLg?5Y#IZ}e8Hz{[=YGuzz;{iX/xJe11?q7Ba7V~&	zB$LDM2<yX-:~@ej5?LhR-0$XXM/,.B:pBaNg/U}B.s)UfhDQYc'rb.?w3R`(p	A[?[9rw:{	s~eLq2e=]u&&.AxC{;n%_7rd'ZI#0*s_$/U~Ypbs&%jX@(i@w*}RY+q6Yb]Q^-S`F29)'UHyLuZW~Bx	OS$v=d~5/<'Ii(8P8Q2 {G$;6F)	51_}@-*9RO^AN`--O=Dg74`Dsbw_~g*&<|L8;oK'IvXnn'('0:Ajv3knYMs>v5|@:ZKZH5;9EY)Bos_!@DxE=L~L~gSRRuX2@b_)ZJ$T?[YSqY7+:Hhl.bG7#3FR6o<j>O(2XTEa$g+SRCww53x|ORU	uX/M0.[:Oxap]dYS5/^}H1P.%*ZRX4/=%&bClk=:S!NzW|sl4WtefC_mD oD}[,xq1*WWGuZT9xY(WOs3>$mrS	DB	~`J'Eb)L=Q{e8Fc`}aD7{SJ](ihwt:<7e81mQybi#p1I}!2/Q`R)]k|#nN3Eix]1-B93Dlm[DS31^LA?@UH,8SoMYd4#8Y088c=s0Fcw(b/#'S	z8ZD.,qHv-_;M~,SN4=|[1bmraUg)1:YsYWNk[8wc	s1Eti)2ka/U-N7+LOO>Dr9./R6YMGxj1lX!Qh	a&%62;`s7W%/`:h-52@:t%=sdWH>$#>L,>)OK<k'(F~<i V/p([sgY}:=kW4.._/(*]RA`pK<=de$pQ8(Gd{HSW+r,ys,.qJ&ZnHf8WAfqZDqNRFrC;H$KA$cI&gNeo~F4`L0%Vg|%=b+9ZKiu?ev<;g]5YEn)X$ylG]itg;--oes#ul>j0b(~]x^np~>wA~f/CR[	Z3ARYs8<(:lI4K3gDj$iZH!4fj$nL_7/l$8lZniB5{>_8=H#r)$G&eUd`g}0/]*Fri>eD~*#4#*T^)[kw3~wKZG=i|}'aUJ?_F%$IvscrC.?H?>SB91X^{'P?S$edXy[?f1/Um_N_T6!	vH#/T=3jH<Iask<ZnB2F>1(?7{|]Vh@>>SE4|A*cq#5Z,6tbr1kl{5~&aUjO/2}0=+:x7gXLq`{q.Kf.0(;6Iv2*)fQe_z{L0G$TL$2BQk9<@Ai#|4&+PF[i0NYL0:A<064e9GrK.p5)t/eo&k+ZA_l$SgsVQcX/	X,|?7R6U~)g><Lo 0kM&&k_)h_H1>0Cn&7LP%:@w[iti?L=PJ#3KVojZj;en5},P?YJy{'iSp#9Sz,-aGiMvDsD;M5H[L=W<y&_Js.(L+{-G=9EZ>3N*<e@ht.PDzbNA[=Y/4Hw+$U#NK*id(T|A}~.l`%8kfUX%Y|X/r-G	&	3AkbMf6%W5Q#,wHG8!:N}.RPAg}U:I6IHQ,D9L8dm6GVh@XHXD>_^4,1%#<X9R_C3{p*A2H0|:a313Ll!/Ck@aIW~b:r'GORgPqC=A4d?rVn(.gHOsY!p'|sqB-/Hg#7OxT#u7QP/s$C-a0mfE]<49MrbD|D,9T{uAVJKRFO@9Yp^P6; +G1,ZW84hYt)6L}eFK+2s}{4^G#zA&tY,{|R<cfoo8~ 8,<9jUt0rv.9/22]=![}	IE>,$?**6TI_<HEW=7q]UgD%`8' 2bx% E1>uId'2e&IxZ`)qc;R&>H>	}vz</2:Yy~;dy={O0}m|lFJWn	=G7t24Fuw$)@Sjd2]1Az?_94>P9VCo(Nu8--9@~Q_PrC*X_$rdXzE`WS{G5?	4c_WpTq@&D40	I'$Y+xcPgR;|3O&jI*SCm%'*Z#VfG@v?RM;u:ZXx0y)k/pq8;V(BDJZC?%x0i')JXE8D	.9G*fUL_#v./ 5I`bv_ecJ< FT0NIG-S4]vSKPKP=.&@Ij6;@G[!>7B04V(3A0	Mx$*H%29EN`MFU&Jp]rIcYWphz%J@3seuaoR,^E)`5F?X^spFGc>t7l<:nOR3#D&v(	#?i_1O$<c,mTzvFTeb4yK<.El{1:T#,-a@h-PAuFoS:(PKyb~b7>Fq^h;df80aH5A9&K5,UnY	uGg1 5YfA3*v?ek2xq;Hw9`[r*[7M4Uw?P&/GGwu~9=C$!,?wz/[uSF*;xc]<W# KuUgX1]Pqo|%JOc&,s!o'~WMG		SR~kvI(ixqh1;}6M]AnZ1;5M O;	<|EYB6KS^!%|>#_NLDB^RX8+qlp)4U],o2=(I!Ug]$bKP+<r(vSR4m9/,Sq/,YR-WX#Rq%!#R;<8<J-W?Bhp<Txg,G^.k5GX#x-7&eP9e:2a{n5QBFwebJ-/j;I5	`}38zCQ~874..E8 u9l.8z72|Z!yGAzcjeq#W_(nSDMZAgEF zbU5]DVog]^BHtBRg])8XU}8eF0u9:%6-8s:&{TA^-2k9@Gn8Q`k?rVI3<Gzk0!y-R}05nN,6^~Nob >LadK:kEn~!9H=/c&&*qA F)<De:kC~M)%wTto.#^O;.[<g[rZi5 b^7i5>~%~[o;ul_TmD&93*u6+,K-yNQt+8:e$rWZE5 PPITF@.i9edUqG$Ok#KOyiE0l;j.+lc{f5_OaO&F@qu.a8Z-{SZ?{#E3sFlW0b#I8~TFrf @u]H!vuOhRZs	?]n	^3K&S CuEgmhHRzR7*#{+%=$sW]2ui#%3$7<lbI 8tDd+'M>p%O[~@b<c,IUq-#(DMygR[*KZ;JS= wP3,A15e	81:+H8nZQ?a+^^g[tH}-:lv:PAtFyojaTZS.*92Pj(JMW[a]{'9]Ne_?,'-Xn+W|Ov#uw#ZNdg9E({|e t6=u;r@C}=P}_,p>G5_$}-dHp;9&PSf`M7c6*>[^s	AQ_S|<&Ct_}c-l(qKTCc`(V4z{(f1HUps+Ys%*SZkx)N3}n,E@4_J(a1w+)nW~[FIXsDfUYCc-{?x `'x=-B6A0HHuZVc	`;$_S6xXp:+8PZ2r7|@>A|7sc9&d*.v3*]y;5W-)*ZtXb+$vB'MkYB?pD~qm#`9(EQV3SAvK#74[%nLJ=`DVwThY|BHYM+RzHCT-D/>rw_<QGJR^vP'uaSYH]EZ9n?G_E&Fh[G?Aj_^1T:1)+coNcXxljYv:Q<8X'g!	;-,eY!2KmCvCGHr$GTn<jjx*8B: kX$ugX `CU}} ,+&|&#33=deUR2?PY /,n=>	'AsV'Q;2SV<k-D4.Ws,j2Rk2;2,?A19<xR;E1v[dkcv{3&$$fAp5`$+:P_<5zf_R~,3BFQ.O.=yW=rR9o~k2_2hKs2;fs$vMW0 7}gk^e*{e))JoM0kzSGRRd8/@]NQ3YwOI(}gWT[rig3dh7C+	X$({`}j09KQ{jq+nYDyec6~}Y(~}RCryRlu)$*XMt/?EI*&L?si@2smhv'S6WXu8T^9!]G!8U=WISB1u+(VFMFJ~k*M`0h_	+P0L[Cj9ABoSaB90uge,s:_o}34vVV{+7+^R%OK_RK]8>Ze [olR9MPjZbj5Z_{N8?>c-EI`fvt:G&6L$)79&2qdA>Q>p`V7N=],yGH&!#I	%Vx'kjW&	MZ$WU1kmFgC1B}S6=dZ9!S8$ZN_!Mwr@ pWFTvA@,Q4qNn^}x8,>3c->#n92(?-b-YWdF1D'l4uc6F;Rvr6%0,*.wB%eJ%KH7)iHKK*HI@FHaFM]p6	9J(z'$v'q#M!{ YC~/d)[^y^835J+d.XL.1J;z?E/@QQMV'x&R%3bjg<wor[o/|_Tuvu {[1;tIao iaawl<*CM8(NB~s[_!?oi':WDJRc}>CaPL+Gj7	b7R9RGB4z@P8Y&u$KM?9K2sGn` d?h<A&ik;Dl[*uw(|!(KYL8~GP%?<w&POS v9%pZ=N2LU$I	bhsx,Mkm#8JV`BO1W3Q#f9F- *.O(09'k!-M{XNZXaS9}~li9zEKI20VRQH:B.e2UNFTR(%VI%,x9'`a+`]&;?<<k>	f3F~jr/AdidTU-!kA$4jk*B+OhU>`3H?${tI?t`b3C/Ba C1G	3(c/I#M2:`d/';Vr~	&^@Y_@D4g*FNCL~LDK)QMMz$5e;Lz:zdJlY1n&7z[R9R>`! @ic?g*-3rgx`&zQ$187@ecVDhaTTU::KV,,IWY@X$Sl(N!6[_u'lG	z]:M [B3HzS-HFYMJ:r:RAsBg	LVl?xZ6P!@/.|69_~E#&&)MLQZaRj>Ldo+F[!TnQ(qyp;OuOaZTG,,#q|gKDav50>B^Aay%e62h5VgMYA*Yeb{5PzgtraeW'%Gd46>5{<-_`2f7clU.#eow5dqinu	UaE,[	im:eh37CaF-xQHGvZ`-y&qZnt0fbc`w#dM`+0zthz<Q4{:ZaU:5a;'@=Hu1JC)$Ngki_N:#C/H_C^,dKeCM/dKf !d)`I- yW(~B:$=`$cPys.mDlFRM<~kj]}K4UT7wkzI[UYn(2gV<Z9LQjVJJaJYTleznIVJ8'Y#;ntH1QAW2*I_w7:RPJ|]Cb5?U;TB3*)P1U_rK8FuSv({kdZ%(; XD'?L$3+4B^YS%:QxRy2A(SBM$8Y:5Uc:`@W8*+I@`_LsX5qnbU4^/M0)=W_1#*YxC&q}oFvI0+&UJmT}v*bhk-*8XEJA)R~d3] Z:y 	-DmgBKN~cSqwnW3hG,w]yW|VQgf0%=ip}H,Y*.87)=]7&eSPYT=W7?'3wMY)2UpT$DG	4KgaJ FOcHa[bL2BayPt%&LlX=obvL$,9I~V5alrTNQM~k+NhGPrbm}(G5@#~L'S)<^a:b3/QYFzIr&V@`FGPDG5b%0zpY!~v}`1V99ZuN[K?9x^QIvoQ/	'RxRa*%TfF>XX:?v @n>$e6K'J0.gOJ`@4QaTjqM*hGt,L$#xp,FvqKlXdkU r#n'FE9CB*JT93iWq9}%e*|Y%6C-;BBH6_o<$OB9KZ`Dk<^?{vQaLaS3PdN7y-C%/aQg	jJ6aqfL2()KCuR|[,pZeiA%xy*2DvUuCzQ{9$9NW4O+}<7lT*Q{KWdfQ|Xx{SyT01S^9v&+3qwcp`b!YMJ0!JHqo|G3>UnQ5+fn3 /RCz`/!%;Y3X6Lg9hmE4a2c8b>qQ?sZYOEqOoj-aWLK@{0r?_%?,!bF7c6.F6|ODd< 8y#]|=GWN3J@3+Ks%<p{&G(eNRd	uS'Hy$<UuMl6x;A?Sx$SRU?aFNQ-)kNK7}&HX/nT)|KZ	W^[gPDY# @v12TQ@>%sY:tFXU~LZ#LScl485B+xZ?GC/#D])vj'Qx`l_I<an3BC*vbMb0ZPPHG.0	9be&?&}H7w-bbJXEJk.&cH@G:*)5&1@3|^Qk%zBQ~p3zyy?p;`R45Clh%a+B nRul!qtBIRoF6dSBK!bVLgSP@uEh8#V?[<yn17ED)v!Cyu9LZ~y}&b+_P;$Qw=>p1YzC3=?&[)a<P&B	//sI	_9{K].^^BMGVuW7QR?]9/5A}odjr1uF>!en#S)f(vZ^>)gh?dWV92iR	V`#{`JRt5}R}-`7/z0nW[CIV -_v6r/vzI)W6GYg<G+q;48 4wN	c6'*0n+~^Wc8J,hB?@4l#PMC'n|#?.5K[c}sWSwyv_Y33>h|,V LH2,yhGRu14'5U|nYX]_E~TUj^vxD;e[R^UAA/R9BgZHDn*7L&-A5E60`[Egg1svKCL hrM_A tma	AD56tIsOUVkX3?3=`~y7-~h)|_1gK3Q)Rd+Jg8I&4cBlAM2Oy*J@{A-s(1B5M9i?Xm<r$`wyfX1:^dt0o%a2-A_x:4|Z4vyT)l/'`|`et98*t}/'ymd0ky7_`S<	VeJrs3cS%KC`#RFW5VLliK^;NrgU(T+'w~{V{3b0JX@8A'@=by`lLm#HSzFJ{)[?}+K!]hal#b/ij%$r4)b!c@!Lv=Df=M&!dz6eUF.:9h@$lmU%|'jt-iY8rl<szSKacGt=2dV$Lh$]Imoee0Sz9^[i=0zEPr$ZKwbm	>.L#n&t~V)D^!^,J>jWIvU'HOhyPnh,`R#*}?:@wOG12;H$ldi(>|H4q-kdOZ#8gP7&h|ABJpU]E#Vvi4ndy^H2H7y{ow,U>*2S`:T))RyJ$((?dcjy}j^#Z	RA0?2tUn>W]&8oK:2QbqpQuXi6e	Rtij6#]:	6~9,+<TA3,yF+8.N4lan@1A]RNgA8bgQE9UYku;0peY/qFD}R(f3lc<P.vRVqMMK4`n6B`70:v3u+*zBb&Su8d`{Qs^9BO{j_3)IR::d	G6([+/hd#Z5P='^w`QcFW%WJSbu,2k'}5 A$fc[}ZWY:{]R4]Tpr&$azp2	 Y9KB8:t*-u.XJIrY-~H7,2QN4AVo%(jrd}3=3u/ABse-;fo/	EcuM (t1,O7%* +E$o ][Ug7+bsm(GnWzKJ3lc06}>A@asN6[&lNSw;3tb;%?zkhE$1xgV;OdrCZ-j0%^X	9yy	-{F+ng'INm</!V:[L+6G2Th	t8AX3Y@>:SLGG>PZ@/N{6{A1t5CXM+r4X{/7qOj@q8wNH<@<=R?F!7dU=kdqK71{j*VQ@#Q9O.v17[vLT6M[R~5Zw&uSSX&eNY(B2*pG_XE^Dr]Z|S& ptD}68M5}VottEfrzD-*?,S~	Ov)1#=gVk#ZdIJ6Bw%0F7XEjT;I?a6y~%Hz/{/?_5`3VHVU3V$]q6i2YVz>9@ v+{7U#e`04oP!*P[w/ND+O<vJVjXV3~#	d<f`JGlpnR.[_$C2d?=9^p<Qp%;d_fDaN5	ZSPtLJN{`L!g<7:>4U:yWK-K	95/GiK4CgG{T%>4=>N_;|1V4Ds,MLg[&N$r7Hf *5<0[N0&^_KK1wU h!6%Q_Q_U(,l@;x(2CK@p<r:t^]:r590?yt_bWA_8m+H~>+bAbPgz'8,Q(>pm{/y]jJk$<I^y)zBh|9$N#P[<j|4/ty(06:Si	If^%!zfSUr+QYJMZixl6UJCsa1r(R!:/SXLjJ.!fC+vT&K%'mdNcN'8'gwk(3U|B]WDB{MN)	C1@62T36MX!kLi@S%FrgJ_&,*I	|^PQ_e0*svO(/2x<`z`gJ-PF1DcJDbaxY'RO*J)s1Fd!&-D9<WYL__DP_Vk$#PI- Jk|KHM*]iI[)ZX{PXGedV)I?O5Yh1Lrf6vOAoljcPh&%S'6d:5:8rwbiwTk#IAtRkbPK9i6E(7KlGMBm@f:zl)lF'B:PHj))0L,Ap'|6L!N,9Ge_Vl.3{D+Pf8A0OeX(v=a^bYb}2<p;.qCO-+:J@W@u-,.A:L@nd!.PWX8&1cJ}Ja2T9)^M 8xd4rL	u;&B70FM_TC&,K|: 7Y#L`'`WBCcu%]&l*H%! L,&G>$QH5sy??)dA'krvEVR!xdRJY>O|j@/ g[oxh4OV.sN({y7V`/kgyY2&s<uATs=2*J]_tA%0/s<~^v=;RVEY8CfKQ/J'/3}M9pAm?:({f=T)pvodINh5!/f&Yj`6eHGxlP)C`+*8|H<#^8$kA9QW1`$V_	pyZEJ&5_h]MW$A{:Jy$la]_L}HqDC`<Ca rCKLj	?gRTm:9~_OG.;Qi~#'Z8UJ06.$gif)P5{M$YG{;)21Dn 'bQ!Mdfp,RflR!>,}><sZ)Aboc-&I=tXf>*RO~YBM+T=-tvs I5r!D/bFlM@*PQ!+_(u i ZN=AI?WxI	;]+7CXY9|Eg<M%tfl5.1-MLfX-Q@'_rbXQ~c	HKRn!Pdb&IW2NTom^l*~]gH}8uGkw+m5t]=]PhT{{0 =,4	C>8kH]';EZ2RIeb&0lr>Kb[[^vHE&a_sLovB:];0+GN$zoN[2T^^$|2?k&l	0<{-cN!!/clJD5;'-wAX#+9]^XV2`tQ'<TX<fPY!+nz*'W`95:+	I4)_6Y:BdT9IGEl9_4o*0IOv`{ju>'-TLnI8W['uo2]efo}wniyU31*]ViJIV.fHKYYJSA&)M2h'f[]9zMYI].F!EyNJNG	@>2 j&hu8nC YC6/@^-+K5?]It|bKy!2eHby*18}w' jY8A|(!Y]_BGSV&SMS1_xj[bkF<x4%4 ~;'`=!|AJH8E9_O!Xn3},R`i#~ti<@$^D]Gs]1b*B`P;?cM7S&vn=0VgW9F1A+-R+ Yq(gRJVu*^(=Tn#nq#z26T_[c|g(,]T!dV$qS>N 2OD$7lOA[WfkwRNf4	7!$Mr%[Z5TgGI-	_9~XfgZ:q1;.cj*w%gx(v3oK;YpI:&FcHIH=|Q1sYP+i}Hx6@]j*QP4	W^*bBtpz#fra_3J}5w6Rhs)N9V1FAMOF(mTLYr>FTUow;u9u@ac2j=o{NVK8i*aj.CO>l9]L PhceJ-jO}edJ}k8ox!FMXea,|T~rq@_bn?G*t~dW-auDMRhBV04g	kjI1=lOV/[<Gg`05/|E-4xVvgy`D] KsIELjvG6#n]$aM5L=NL)+su%4VD+)E~bMYUw5~w0uf5D&	,%%'Je!a<=G)Z46b{1Sq6LZYX]VQFw<!5udE<&U@^>^7RQULzW?e++[f^,?J1zPFlyGR<}hYY5 0l5+@<9y 4-C]p@z ~<Rr_)2V}%[V?>$5Ty~6j?	)<>c15&%Lh-d0VP9B>X~b?*&NjXI2a}]0;_f*p}2<i	P7@~[+p`~XJa*KUNo^{Wt9S #^Tk8Z7K'%Z&(71r:=aBd'Xoly:Os(S$KYCYumm!Ej{4*8<TVcyHrYqJy+vgGBj!,W}keAISr7jpj~r%FL?1-h}x%.M3+[wn9Bi_lQ-F#tw4.xhxiGs!TRLbGWm Dh:D-N@d@z<=o#f3[O%K#SyqM`]V6*RDSI4' 8/d	ZP[l^]vB$`Dk^s_#z$R|@q2*z129)3^0AhF@COM	KyrpRPQQ$PNXLcRyy:CU[ERb(zXV6FDpC6	GTvjZZgyGNrc%VXUesFiIs8<l.9jG a&60_!(rK0%mx!5Cfz	x0?b	<8u`^_ri:'5z7T4	.f_gd3OC'h3'xONf@M oSo>#%ExtzYX.Hb4y,E<G_+|i?ME}'QfsGYAqcY&<Q&Ziu;[q}#&+ds:w^L(=U}D'C`F'<-7dSa2$Av,17fhb04:+#6BZMbHnzaAab{$iDmGd#,&'}*W4d+n[8y.@<%Jx}>s-H-.@).=77i0yE=WaABW3f^UK]GE3}c*(yWYG1FFU*0Vx25^l'&U_O/z#7QU%4@ NPvxaKFva*PS?fljQ878$qo':{EIy ,[>Mnfig7WqFEyzs[-:h!KALd*J`<]b~P/a2UAF:%eu<7(SoD.^Df	[-ps8,R2MCe6N3+JOxce0JD6Qq18Bkk8n%&K;mIdEkAoOAeGx<!PI[kN	t{*=.qD.9:Srwp5Rg4sdr0iPV|&#X5q>B6&Eys>	%{vOYP#7JWZKO>]/[P&uZ3ST%vIIc0!^hP>~@=P+z2L0AtI&n^0[_}UVEX2HaTSi%Wi2acb1(#'0	.P]n@%%`sz8$T?^}SW*{:yzhKkD,~[^2;^Ys.yIr31]s`r$xLI;4TP{W)^:nfH%_OZ_u.UrYRN8CBn4ZeG1vIy)L.*:I(Jb-oWx..23!-Xd.iN=.C;g?DT[bf{'`qD,f$5Jg-o?b*~_bWfY@Gphmb}F+d!>g0C(/1`[<?OACp-S8T5O)q|:hO $>(Yn(`Z0,gDPh'>G|_KcRvq?H>-KDL8GZ[?60aQ5Z%|_a3bI]UD{xN`[c$>btX&_.X'0>F;C1u*/DE#vpnj7rJPjehbu	We5 $'@v#[-8Q;,;	m-GkBxsUjINNv.f&Odm(L7;_) Dg/iWA!a8n3<#^U]^1t)')hJLOZ=T+ylDa$2N,jZ,rjw7RN~5l|l390^ b	-E7cDyyJ?@ -G5OR]~HP|(EGS)w4Lt;gb..TQDPM/bB&S'ej,6-]`U7A%6j)gFe9n}@zN#!=^|08'EdU_G(1@8u7 ZTFD&cUML#s~'yFScVnI:%S!$`249_&A5QHVP&zi{j&Slnd j$URv?}r''$w4NF<,Z<3u<436'xKZD<J4G^>]@TnHE{#|sH	h4W	.@Ig3z-jhWtQ(ngc!ci3{ht[,SaEp#=p7Eg;#z[AcDCJ*u?YTjBM;Q.=NX>ms6Dul+uYW*x?#H%/f<e}@CMcF:[ODYzy3Ug0 C]A_Pt3eF6TN9o<T9Flqe&N~ifyyfG4{WRI[i@z[I<Ky}4!|WIA:$+JZ;:YQ2QcZ,mC6#=_M3iH$D:'ar3Ued=-012*( {}(M8D6C$$^-8w.^H'6eyA0>XIu*+0[b4nN*Ylv:PrIc[[6g-Iz<;n[u)s$7}s#XUx4J+/<wbgnpkApZ6/SMejZFXg~4$<au|jL=7LRRF$$MD37A[/1ApF7x'RQ['H<e-$,I5DoD((;G7VB/6M	Y[':=H[:.;4X3TZ^0Fy2YN?1ENIx.O)'fVHb@3k#[5!!g{@1MemCN@frG%UCw(Z0S$Y==Qw/%r8P-TSp[B[1u-`3U8-,	p~Ot]Po+~]!%&trm@d&laC5L .#y=	Lt{i8N$@8`L3.<urAzx6,Tf=J?(Oe4b$1eXE]LI-_~X8':cHP6 W[88+xs	(p2_cf.'#(sTQ=7EaFLD{+Gh1i$L(Og2$U`[H{V-$,gP_`o jyU| LCZV';dIYIkOj[y}@8)m'R1L*vxN[8s~+9eI:[ydPV#jR<G)7	DLO?T^@,`SOw	,MRxVr>6+`TTW)NnO|124Tv?F{Ow+_~V]tNuqmEd*AvS4WB=9=M*N!	y+SKaL_G	q_>:X^C~A&YEK	~*;;()gn40fZyF;$r/X,n6L@Un(}-QM|Izc|g{f3HWB9F~%i`f<>*BHM5r![X)8aLa_|YXsrEhYDC.Mt`S|v&WjN`xOGh`PO<WJi ; Ci[$FjJN5a+W:m.5:o'}tcR<B?HcUH~?Z{1Sg}0nX)!N)06>cof4a-iE;.$9&d;d>zQp5N]qe*aT}*)}XQ_-E6UF>+T)[eO7X1Yp#4F=qCo?MN6M^2_Z^7'}<gXBV5cbNos8,>Sd(J/|NY^S4;s[1NN<M46eyPC<Qen/;%Qre0k|bB`[{k dp.}c9RTWR-t)yB9BX~;1oxscHQzE`+uzw/(B8@-uq3oqI4o7pb,tQ3[aRCrMNRk!V&;j[EkBkA.TF9Du	OqP^~qYU=H2T=Q}:8cy}Y0)SQh7Dr@E4NoNCKImmLLZ]qE`_;6P nF=9zCm1E=D=0;_{l(_n6&6F^-Sqk$ %%z4s*UuLw>?wV#+*l>AyZOPM(pq(OXYXrM!JJI[)vaMs ?jcX}::#@qZ**[=&,07&ASWUG)q,;z!S~|/C`f(A$3:h<2= YbNGA,A/CHAJ*4y{Ub,$#'b0Zeg&Fo?E_|x0'DXDa[19Y`b~dj8;Ch{T[v`Vu|)Vf=	Sn^p**OYR~h%x!<*kMnBV9Jj	|Rt@0Bf/d=JEt	A*D10v%}uC(33t/h6lK5X8K0eEXNVbR;pH/RCnMpX.=J5j^#kW%0y6W)#M;Jq4i)#%$R5=hN{M}d8N1f)Tc3Q=[JwB8sh{[/0l^^,;Y/KBEY@`l9iDOyc.N?~ntG.wF ,$5?=&RIb&{ 5YNpR#*5dv_dJ>	%f	uZ%B%o5U>o>EM]g;f[w(@u-Q!k??_Xd=Am{qw	LXM'VHml3b&DEjC!S+_Pp_`{w4RoOP[5NHGLt#=m`XlR'6P%=e8A]wVS4d6dZp8l=@A;~l@z^ZjY#	w$XTySR_Rx ]iLDNWU7#$wtcO68qDD:m$dcdaU[Q!2)WpSX*Hl)3a@e+]]q_*=z. Ssj?EQiM}H^v?%%h:aoa6q#u<]SP1t;SuoMl^4wV	H=PUv$Pi,g%a;{QmV=4K1RbPhb5I),)-i~9f7(xTJ:9E4ZHQA#YF%[8als'=FO%h)[>z@n6FRvMd=]aa8FA2Pq[qu[hD^'LK1oI5;=I$2rOJw|c)'(C),c$CE^-	y6~%*+>,z`EL##/VKT&TJ?UVz}-xM&9H|/'0o1aIOo*+7/H#^akLDw#N$?`xB5n]he'Rr?0.Qy^*oSYX7=6YUdQB3#u#1AV	Mz8XEOR)}$e,bFcC$sm,Z>P*7){otb	1tRRZc3Y'EJ+m|A9N aOcX#Y7Q%X49$7W}/<g1bK#ESnO=&@KVl.Kxu|xU_+X1}p0s)(CE$*$C87D37V=rxph4T#q[=!&a0O*P1/dRv*>N`bYkx[HAt^m)Xxm3O]@_4,[{%ac>_AmuA2}M `j7cCP===;q6y6cl#79>o+|8nQ>*FTQTu&;{fb11/F5Rti&T`Ig2w(kR?san!H&UypZ^vu)Ye!;O679*?X<jbtXj>u	JC=k2JC_9bsK4r12t_y@Cucba924E75Rrr8aK?'`m$tX7Ht;'e|R_2]x0~Gv#5,b5E!G*;d8]_MjO*YL6m:e%D99!]P2<4WZPa*Sff^FH@&h(+6bmzdgam]N-47rB>ZL!bIjHV&/&9,!TEe:a!|;/P;]a4b>jw^G+V.1h8>$Nw:*tCf`|;i6Fa;v]!._h[OrYFie>5,Ikp}SAc^h$873c2	{[62Gj3Ml(S,CLjsjIoln 	}~{<9EKacH31RJ$/ET=Dy_C20|gWV`O@z`W_+%0uM(/(7%`-@Nn58+eA0o*K3^u6B@(z~tgsXmYA3uZDL'#hX@* fpYjsSSw_ R$}gw/0+2m/}+oCp*,A-aR6y}q6!O#;y #{_T`#{Ta.mS D3Uu@>p=FUTj{G0#pfKJApZW`rfk3/Q(5xj9sS#	H	=]mtT5L~<)xLSCu8VqLrCi@<M{Msk~8l%0:7?N&5vNTp&+P.VuZW#T0C@P_kZzJ!$qD_^h_sd0SWPKMLtP	8ZL#[]Y}r}'#/m}PC0w9WK5Z6'Af2xX0SvzMIp8Ma*!_WTB(V0_Zbd$/6Q9<VN?E-h];Qs<A;}'wC2(]T:)&<uzx#|<QT4c|^)tr]$L^	&.Ka0i*+/fQ|<Y0xYSn+i%D85JUQ(ZR=^kNhL/qv!HPuu'<&w0WY	9%_[vJH_~.MW,6&F5I-A'~;VcvN/LWb5aMKd}#+rQ-9QHXJ feSWlikypk6@}7m	)')h|+8XY+0th'm( F3+qXx<QvaaG:%8*:Wl8;/[ta?305eF,kO&g/:k18<X(8R@F2rY+`$Vb	0nO>*Jv1>(iq%q21&[P>V+@l~PldMo;.k?YNMu&,|'XpH[[^:p^%}~DAXs1Ip'yD@em8o{N/N9%hcjJ=fHhFe5u6^[@?xZoAk7[]]u MV84:%$H_h6?QRIYUo})B2!Et8Xc}4Og3n*O]6x<LFoDpH_c-z=&Fp|nz*qGdX7MBcTYr]+Vn>7oBp^yEQY'[MTJG=Z9T8'v(-GjxB3VSc?G^TB13*.zHI_T}.I?4F-TNt!.?TT<`E?|T/fdMDpgcKTQuxKv]:=(+kyi_JR,cex>$+n.%]z<Ik>0*$S*#R8~'*sh6Vg>xT>t#c~c92lzd1pxoNZXIL)evyKbGE&IwDioq)<GL.&iR^=//RIeM8`tOk|SQ^]lnclWo]HT(EmL:Oj7uf=7@]SJS.M,r[%?i,A(on	Ryw!1i|JTr&=6*r8);.b8/DU;nW{S%rLhAZ4^%XA^FO%Q1Qpm8J>`)~)Zf3H'hC.07t>)KU0a08c@!K%: D*%2}*_yKlw1Spf4obPi7QaapL.]!`leLy	G|u/h!zig%NX%WI(qUd2Q;2;X]]h5DK/;3OoS$%	M2_Uo_8Eq#v6]2nSD8mW[hoA|#Y)| #OtA&f;Y<NTGy%x1?7R&h# {{]T,MDTa)C^4yLTP(J+%wZ0r`,F'bRXO`SYpg32hEoeN'&1{/S< ]WX+a`7u(&fHr'U)x`j12,	A5B'NF/BjwgXyL;>.Nv<Yu:J`6tGmQd}h	bV q@P8ngU$)o[hW+S1z,5c*ArV-/0Z;8CjvVZpcf@c<#nb^UA6|=2s;J*&aSxJrNtkcpE`x`XgV$]dq(+UJ-gW5a'mJrva1>w![PvuQrgU5_`-*},m/'%pLg@(>	=HJk	zt:%PNFBg0dLW_@	 5H]*5aLZBs&`4+Gei1=<X<xv)J+.$$YoY%}+tY;9e-X}5	4o|HN7k$#Pg9-*@h.N-<7pd.([YSJ%U>(ce5BF6QHT>Om]Q6G`.9(>$G-,0bAxJl.vp?{KYjVX0ABM{F`eH.jZg9`6`#LE~?R&.s9XR	*tj_ lIG8%tEK=VynDK6SW2	y3cb,uxJ^TIw^ HFcnC>B-Ux_Bn-q!#|57Xj Ie''J' rq`m`A#a:vlD(3}o%+q/z*UeD8MiL'$N-,3m}n.!8N^wE(QE:!&2,4f$8&a/Yf& }4-QM/sZS&!z6_w{U+v6#oXQ#x[`TG6ykl}u,2J#h)`G$1Yb$hhRvwv`P?SEukF*y:0{Ks'W,L@'2=1# hs,6z.LnK	[Id0^$zA|Wjp/#]1DYd}Z6od`yOPcKmh%T)~^~Sa4GM7=QD]b;7NQ&2M4r]Nu8_Lvqa7Fa~n:eYWPw3',*Zy{	2[N=ov!4K&[ cj/*oJ~?1IStB3Z4V,$Ha]LAL2|os,lU$}6bUnMO/=HQ=M{_K[[78RW!3orx#]2A$<ar^qz3<S:@>/ <M<Cj^ 9F}j	l:@E4?_Mob,M[8)N?_i79U-crrX^*EnxcDmC2} i[fRC^+It=t,nL<t7tUvVEEL+):C;'8Lh;1bbSW*U=3Z7&TYB2K34z&<:5,eRGky`Vpo=rXURs..K#_'{E}:2<H>Tby/BK[Q&gLdF;ORn[rBV`UE{C>OXhd{j2s~wP+yTYQ@akM RY[sy3xg] F8.<-r+KV(z&pr,:5%@=z_3;8GY|-]>w}	YR*%%W][JdbDLB[U+y}3*S	,G+wYrNM0]{',za]u-.|f<,0SNvB40bk(Zm;b^FUCg##S#@TCY=g1=[FQVa=:t=d5+C#[w21U|&x-Dt/bSLM$M|U	$G*g?)GA@F4H7BGc1DzNZ^k	gQz$*VTmHhTt6gXE<KGx)K(U_K&-q/H!tf#;/3[IHA53GQXT)4d%9ISt+H9HxvH-f.b230/-db}2]g5PlxYsF+x-[@PjP~,xQ(0b'eHC3>OM:7?Q.*#{O',Z27.&JF4b$e#o`{s1 nbsU'C}Jp4M	24-[O<oLVOMyaE],NlJ,yM%[h<;8}$	XbBH`[E-^P6(=$HP=WOoNZjq}+bMs'gw	5O.6{;?(o9ZHq9l%SR&r(/CQHno:O A='%#nmwWU7DA)R=M&%6XV=}Sh|s7^nX3's=ZOiG/G[<I5`b)xZivM[DvE2j%0'BY4pLDjM7O.8Cm;t)sjTu,R_S$NoP*O28)i%f5Jk+7Yit3=C* X`*oUx4,k$xZfSHKvEPF*'u3a]$WRaRwI&L@ca=2%~qS7${HJ^2g|~OTAsBHD@|13V8^(?(Yd!9n|2>7l4L9E @$.##SQZA+|[5i<hHl|h+T[=?f,(R`Bb9YNzDu,?4}L{ HF4K:(8ANILlC07?Cb:T`,7S%lT+mA(H_]Q;(A)NW	(8!VJ@jN)Zc+U;u=7s^|STOvrMf^^y,`_qdSi@)s3e&WWz)bw^9YYA'pIS9+R!!#/+R`cH%%O@GA63I<^	`.(Sn;wwYEDzWuH?f^C?wWrZ=QM/Q7%qg0KhAc	2L!Xe!^eh0Aqn'	|i$bS?bYN	l}M#Mc|S_.(*&|FCXZ)&<:0~QPU]0y4,0XWYd=1rOdQ:Nx<6#UGI4wFMHJb./T)~-:ZWZTd?8(8B238_C`EbIW<~8!iXkOs@OOURJu-J]P3FygiW7$1fIYSr.	;8`%%=BQUfgB$ORq/	8bkKzT6`iORH,U/MNSEiUoc~Q0}8URss:<bHiOaT:t) oA=i)Qc#yZVK%!<6S~y-8<QW-:3Jd`5xl:/F6OSpSDeUIx5?Ef?0>n76gJ%sK-+7$G`Z%}]=*!euBv OYTS!fh7azYiU$f'8A3WmQQ'&k$(_)Up4'[K7g0oxk-4qZe/HTiUjjERhoc[}j::J]qj+[L;dScy=;e+DPMTSL>={EpogFEO6>o'7P_)Yf2{:7,T'1?jv`x@q40/'5JZY/Ou$ENp~`HsM1e;Hr@[nnfyD$Sat6]S^O8ETX!e@	uC:ez0&8(p*LA3}/W69FleVs2nzR	d*mr[oUM!cPB1G3lYV>-)[0pr0:4r4fs%(-(@)0Ysah`NAxs`_T >,C~DQ(UJ4yX{Rq+<]~>LpC$.K]!8CLi^87IuG)5[HtegO+ lU~ALcR1SX:@9Xle`s)vO>A8]!9V^;< ZdT18k4[1+6ohXYqM>cD[gBKLlscLQjmC>btK5M&fpF1z!LV8xKKz:6WU@[WQODp`s|$l_2#@	rv @HzAA'|k~!mKuMog5k9WCy	fcb@[I8A KK$<Cmw@FHb2eF%fO^'B&|$1nw`KfrGZt,9lYYjoLmZtwF-.w -+Oe_6{hG)&UdX@.oL$w=]^i	Xde1`rK2_m>Fest!ex6q_FN>MZm3)U6;3,.FfmS+A~#S(fo(W` >#!33 TxM4>'	Dl+e[BF<uoyE|kMM*_T3 I6QCP[1NzI%|O'BOktq6/QiKLpD%?|bh(*3O=:Aj'V]<[Y$/SU{-@BGusSV1mrBD&l!7RL}CD[NW9j>pawD<y27_4Rm3qz1]rl6w	:E])vF&)XZSb`k[:@aEyqorr%jJ}=+k'*.4~6<C},jEwsxhxO`>/,zaC(=m#3G^YV1_-MdTgKT9E^I,Zs1	}{]	d}K@e4/SbE074]OV	c	C%oa*|]C[w4{iT&yK Y<[UEwzcW$W0Q<^89iUl.>=S2z5OF1y~sW /~5M,/h?n[3+5&eU*^=9'Mt	XEf	NSVrN~k]^>}g9;jSZ:jI&5.sX96REf7. !cI.@=8UtW:P0S^Dj1n'oWgH2F?F,N0BR'JsN}'~| q?)7'OOe?L98/)c'Y+.d9Ye'|KG$2B/m'duhA5$Wc#s1-:|fdC.CB:T]]MY*'0Vj$}m )U8Qf:P27V;]XMI~UmqN_S6b@Y&eRlnQVeP#HJS9]$	S+AN~X1MOuGItL~4kuOqMBO,{aIq0wG	uGJM_6	JG<]n2Jg8<u}nR<i.u5a(q#N#*b*<A2j,&]h#=!9'>3JhKIrxl-?S@6~@(&XCQ_8d01SkBo-5+@ova=WAUE>OvSfrO8$lvJAKkCfw,2!Y Y51##`._Tkvs]Zk2 !b&_9])@,pK`3[!0rhoWPa{--c$%pp!V$;_g=c/wN/N7|y@UW.@lG@$oP	|/`6`MEYS	;i'e`[/-c>>7iM&<	hb2,KY+We;BR5#1=xAAI&T;0Mm{NWA)/Q5jrNxptWRMUC4Y|OVCmwmu92ZC	3xu9	Ddxu[>BOv5, U.1@OG,;ktK'y_>>C?VtsbT}wV/2L`&hXW;}Ls:!SGoW1(VD(6M6y_#=o8+1 BZ,W8Se>-`$q,;~@V48tuA(V)fB>=8Fv7|ua`/.a^HE!yBQ_#,Ft-@6/T3PlB>#d=]5)Anq=9_2|]5]c|X[Lw,wY.V%	GQNQ<oBA?z 5GB:kJ{]k2`)QX(m+/Zx-BMy9rXSnnl>'obsrk%	w-4i:J8pa?.Eo}a-3VOS=]U$e7)uy w1G&$}fB|5A|MBjw;?9)'Un;!8P%C[]s(};#*/*c1/U>A?.F	p$/8NNDIt#%Nz$7[)`xd%%C-f}*0!	)MW7P-0ZqM7T~nE1S[7&;JCU_]]PMENP0P*bVl.EK!byy^Z7m[E&(b$r^%icW2.n83UbPyyv0r$1:f!5@.A~kEO;R4CQYih`_H]T#]|).F[Yvu$*OY7(!&~7rb{#k)^7SLbQ>maL[*& _S0+T?#viQ+,+C8%gc{sT?^'4j?5['6#cS<*:gr3&6,eYOLQyWhw/|Z[Pp~?Z!Nw[nr%j>a%)RqBCM,0`	%a#i'^;5E]g9-%fI|(X3loT:iXa{)a<8d[3 ;j$d6hM C1r?f]R;~BB,<pgOpsCpEFH)Q	q&igd$tlS(h:GRKF@qaGkZ.[`]Bak:Pxo#eW7q~V,q$=|-~r0kA8QsU.L	?QyAjrY'UF?bp$[SS/-fPTY>h6e*bCwx>#(RZqG*-aFQ7N{zm:84gn3OX3N~N*lh&K}A`0KZ%(c)`#a6/H`4Q``lH<r T'	5z*CBD[O-<ql$3FZj V'^3j7w''yPz%uk3B538M^9I8O_brQ%U^t(McVwVGsIx+E_oq8:CLkZ@<#e&F]`.k	k(Bh!4_K&vN),@8SS6aa0&EC|m.	Bc2nS'+LMN(T[.2jIP5=*?pKU3U?C.{VgeBRZ OD?w.U=Uv?mnU )3F>,_yIrb!)DA DmE%&lEidBxz	nH'4x7~6Z1^.ey$SM[hz'=t?w_j>/ruT#Ut72W/xNE%/wP%]Pb#r3)MF=BjN/.9W~x*4OB%R,bja)tl2so1G;?:}S4LBuuh[Ufga-5~IIYo_08)Gx#r5iy+OH&9_^CV2*!q( 1LGBLG6D]v`-u-$*C=eGWNbi@X>/0GV(k'FM(P8cZoZAizbyKskE7e	Pr^5*eOg9)Jfj=_@Cr +*!~OHekP?Tt+#qocA7 	Ye4H5HBc7d(i;	??%TO|[txWs3WLH(E9@BpV'^&Fh4zH@yyDCJybi)F=D*XX<Oj=DaZZ*/Znr|C/vLTfBfdY+G6%(#|GmB- ~Qf5H^3z7]`]wkGO	sn@4Sd#	&~6#AaA.,2uk(B<hd.9|=#r2b0t;p];Es': Qb=vmf(O~F?%S#B_&*wH;,{]8USZty' E5K-'Vz6XHIYA<PMGCY>	AY3f*G[X>rW_}CCZKh	4A})O_@3C8`P9nn9OHkJN]S&Hz,K!#-/.a`M	X[slS0=v&5kH}'<=LRT-qw7=_q{],p*d,#ad4jQJpKwMizd`y>L0sSVm*KbN_gDm[^ #`n;< tP&7}Dh>;Mr6KN+9/v1L{}0mZxs0h_JVfpleB9CM()8W1kN|[DR7V'6z6+QHa&Z9vYHb8Lh](^qK3d/(jY!=e91`pPz:w e	Kq=<B!I*)7h+tL9`5*+dp<]`('3,nb%y9l29F%!^nJH-[x|IdYM=)6JbtA5O+zP<,7K2]DH>IS92m5)j.c%,qGt2PHJzFDr7pfJKJ_zxtJLP^7]zMzC98I R89^e	koUGSzYUNvh3WrvWS	s2OQ5	~7?Fi:7HBjx*7JgZ=/107/VvsJZDgj6+2SJ=Gcs<kC7K >[QK6z*c*ed_DJ,Sd)s2j-ho8+ay(EZOj{PS3mPo,?7Xs,wj^E<TSteN/Nb?}TV,!f={7K!0<>c-i7no	={)	~bTNH1zADUVO+,{m[#'EL;hbH3jr5Azs	65x=qt9fd}3*(:m50?Hg~;*|L4JY3%MVvSa^%5?DF:eT^kdM#^9><7RdWUlUyS]Lv-zvcZB	zs~*6E>bZ@>*%YU=?W1#G	{u^Vmeao3%A]etY.Ix$AKk2+t	JI%_M'}jPXJF=l<2}_Yi #[_ZYyQ.Lh$e6,o{M91^HOx6'v3?Kn39X:kCuHq@UKVw!n]xFO@2P>5b`FLi+wMmW<_6FvS$S,p1tzN93yH&V$%#@ O('}U/qM6Vvc+vJyU55 X4N^>:;Pn)MoIz$LuL4Q }^qwNR0PpLzYtW7AzU-8?%QmfBl l6FT![R*d#GiilB<h*^XF18}p^NCUO^(&tg.M]pCws!7F;:vbYMaKO4__94eW)e=N0n|4;U<9K@oUD=i(Y8uqt82eAP|m$I*8]!eIp/nd#/|v-}Cayc:6!,bEaBhSF2Pp<~:YV)_Ku[o=_uR}PWg>ZWK'@ov)IRBIMDLY,<_3.`H/(U7	754lQoF5dQxAm:l<@]y;Vxj&Whb :U},CG^bHGiVI|[g+M!QONHi^[XFEpVvKZoZ :Cn~=RhNS^c=!qjIM>_z#16{l??ghu=GLM5o_FgpPN#Yl* ;1(0ye1Egk2P_1T}|Me9l5|cXLpMNJP`GVsu9GTQ *z6^%{HcAp=t X{)Hje>c75=8.y/L%8#ch@`Z;lt)	7qr`2D}-RtR[psw07YX`){hcX80gt%NVfY5Y<Ma<ly$^F_YKBV%X(%{ml>p(GUWLl&.EJ6:y=G6	AKFT/'~d gF6}*u-D:oB'GX-]F(:s	d;(ZNX+/OOe$=ob/mOMH$,l=.~~->51>]PG9G}M>7,::exTLD[Hj^X~,&c^~0tUkn/+c*)KfNT0,RgZVF3jLWMoiaaJEq3](=xPAps[#=L;XKDpD-C#xs+oM%>H7UAc M&o)oWW5LCNNAwpSIS{sfYWg)o_gD9CaKl|1>|mV/3|*Bw/G61u$J_3r ;-de[~Tl9=7;i>lHG+^b/;Ye=;Rzi`*&oENDwhP`//[n~m??4&y .4qP-5Y2^9N0(IF3f;.F:X{D~.B&rm0vq<&kDWVX?-%g(ScE_jvwI2,_A@_1Y(^4&T9hOGeHMx,vFqK	LMaEW)`B?~c1$EHhLF4`!	E!gfw+A![A56#BD]'f/kUuWe&O{3k5+1Fv/Q7Wye6v7[+I=6HDjY~{(75,Fwy/Jb;FV8pXKIkDKn`}FLelKoxS@C~&zTQd!'V]7gqVLE .0*N3P=QS)Ts,eBKA,9T_JIPjy;_wmp5U |uMpl/^UdT7X5e{?>6&9FON9%Owa4N|bx8ZuT4S'2Q?^kO|QppE&(F	)Io]N1.-:mrw`9U@AA~_ ~T$9k.dB!{P7.>c`pO]q1(O~Yea2?!!Kaf,@ 6eaY)MtqCew0c}Iv9doMwJFho[_W9! <.3tH`/(OpU XabfcVmXUB(qZR{K%R/^J[0B&Q-aXVG7422	41#]#rv)N7dap'0PX:J(ZF6@N_`)WBLW*!}&{O[#'i})RO{JQYg8hF&#7'~S2S<WV	`C1T!y<h=G/qG(a9c<J#b^EgK];h_50I&gTv+n 4xkcqNy(1To>fk|j#NJfiHP:1Fd#YD:z}= :zZ5xsG|u11WMBgY]FiYs*+Y;(S/>gNL~8l:O Ef%$Fj~.I/RGM=?+8)ND)[0j(z3BQewb9Kq#;S^-OCv_A!Q4*` w?vuA}LL!M{X/#K^J'w99tTpRyFHmJd'&psdkZp%_G_rV.3A!;$$:jl#48	#pD,AJKLW1JwafODiqX2v9NR*@2R1D'6^+Jp(UK%hm;asZbdu;vMqFk^N9v3rmy:4yiKpL<Yi:ud2Lr!-.sP?AA<J* eNLZ9[J`l}I{i3cMxErTF)F1D<^]PC=@'k,H/LfRv4QpZgN0pXG_D0$xBhYgxj>^YxW7c :3E|,s=@L/#~Ka$P9|R>GcQOdUa6A&6staE!8r2n)7,0]z_PM4HM6-(@c{]61U-j2i:D`x@1fW&+(.,86	uZ!ayO7ki+%'7y:Fx0qIpz'9=7DoZ<Y77UYV| `:A*B>e!<PQ.;4<dUJ$+%l7]QUy`;I`p/]	[v-}P6b .JT#=+yWN:gV&hv8>,uh<<.[/^A}?$0.tSY+RNS!U8XBO{B$%9T65kbf^[%F9^)2zDU&Lz?!/Q3%RhR	4uYJ,^R'#xf4#v!MGxvV?X(>(_)<M'Hk=m@K5WEc_sLS7lkn~uDMxCnmHM	bf9	E4I*Qpm#6*+bFy*>MA$ctEO>t_@galHA	DFH,UwH<WT[PQ&8&9gnJR&JDd}+_262{GqeCD{yY>^L0bZ[5hf`h72}YI:uu&(p~]346Qf!0#ddv9Rg&'~v3@]V~BgwU,K?%}WQ{r`s1?u$#JA8vb]MXwqIT/*3p91ZLfb4F)YZtv	(WuWaa	@W,c9Hg:xobM;QeSN*2u||S.47#>@z121	U0Mp$*wh&@e[3;3EGPoQxI7'}Q?`Emc-FoT~C{IWY ^2|[&a<O`2ZM]e1b9J0!!Y3*b+3CPrzqmz9qBf']oMUX?dJ{iwkp-g	9S:!H?j%t 9Q<	bNJ^X:/4lgIj5/yk(>,	0F>?0kXUh.Fx	lp*zgQV0>)_R}=`Lulho5&|6-:u`SP}5OX@Jv>Wd-pt%Uy2U'xz?pZy5C0V]V0s7>Oqs4O:VxQq'9Z.R ksQYHB16i1?q?1vA&qy~KE)>Qe#.(}KE6H<8@0}@c'r[b0vkKOO*M7_g6J^8>Zg>NO;W>}%9M6^gLaOj2W`S?FDmG-WWJr:CXX2>O,gtMjy}	s	|<u6#Q}}gvk:7{W	0eG3d-[6P>vWIY$P<iGstwz^)!x'8;?Z.&QyiD{~c6QZ|H+X+<%):@pnq02/}x-yPj]Pmq2=@40LTm;IdZm;;9[bd6Yle !EO*LDP=^JFT0W(X`G[N?	mCP8JIv].8q^r(	a37IY}?-4SVeNiv-+2Qu(-}}Afhh@#t^	Ui-mE5k|>|_H9L|XCWM^0(k'X^%>*@{6M'C#E[jdFJ!cD z| 'V@&R<&,g+Gz>`84^@=;`H-7d9Q[!{9ka*d,3D#X3,,_<e;0c2Y9+&_w0e~&?j-D!A/]ZxW!C?9c]2 w(;(x%y,sTVmYE|20KW9PGc(O+K=]bLh5+v}=$%v;7NJ!|3Q]O3(o  66Xp!/KAs=&5~3G8WI1,[B5DR3*KFON}/v;>uqb_Bseg/N3w<H4TP_Y$Y2vygaG+>2I7~kNtOAqR.wT/)MW0Ec8MgUQ9e7:yIhRe8$c6GwV+xsXk<@(bd7l!`OzfKE6#=;uY;L-{Ir73/&D-a9anM2S1&3I,ldl7Zm[bg_3QfNfy'178bW=Qj`h%FQ9uXTGgwZMe1t+*PqmQ1*wP,>.@eGw^K7QFF;Hj{-bV@MBcIc-vn][b!~w~K/Vf5.Hb@Ic==o9%]9[Z,}~$E:4ddxuS*6:abe9M_+=iwo#ke9F?TagIqI4QRr?8&Fl	N7rFe*.xk4%~DU,%-7qkp;JG>=YPN3Svu2,T<k/a=loF0O|u56`	IYNQ0j6u+C{7Xm/H5R=aCkl:.APxD>6	O]+<Lz	#$I]>KoL=eMkY_wD)WdT52z&Q#Z!w0-<>>t-c($SK%eklRBQf(}F;Ar$bRGd8!s`SW55CAP+Gan|5E~{J=LHw 0y3HVb0Kt-nUM5WKtW|erp;,4=5P,2a*]1|3JMUm_Lb/Hg;R)+t5OT4Dp#!Spj9M.`@Q]UK&:M{V{Y5  >'aIvg997$GpgQGqE),LIEEE!;k|VkA7C*EO?aAlo	VL:(9oNHYD`^	WoVA>4o#IhI1?1LT8TIU!{c#%	Mc/Jy d|DW*!RJ^fZ/YVH|wge	J V^v3S<TE'ZL9D'rYA]rPNBKolWVO:]JuEezZ;Kn4mR=M?U]ZIsAvZ's~$Lpoqpay[*eN,%)U6E1!	/2(QK*HX?t6.>?a7fB`APpHU(MW(%@5_C/'c5Lc-TBz[[PX#bda}kYn8jP4#8N*%9l3Ai=>:O:uz4$7hO$Pqj(XV:S@-3*%UY ={hSGRph[d#{_Slch|3WbR^>Zthr<^Y(]F3eYBVZcb4OeE7[b]g$SI8TR%mpP-4;nIiAJ47<xS4Wj(lLlCy`3{-}%UJtEyOp	B,c;7l2XNb_}sZ;nJ*Y-SSh-!Nt'W0j2NkO	jGXe$n8;k/@-eCc[1-jBE5>I(k&2OkMN4b0{A>f_~/6@$ %:#.X-jM`iY7X)8Z(xMo!i!!8-cpD=z~35O]^Z#PO*9pz+}NP:.+`HM9't]%HtKBPADI&e4$+X#pqL#oP5<b/<KQ8hKSS)th(B4&q(X@aAcQW_`alp!,<38`+3$h=/),|MVW_y'=[Gj#%fzOTz1N?*zpbZ08$q2a65>t]xd-'4!c1npN5D[_	OD;ay>)LTq~8T!R6Q	s~I,-|#-^L)tvM@d5|av| ,kxkdH5Ie{7>ClM73]?aZX4}oG!'f^y99nET/vt>5Sr~Cu?B%!Tj kPcvz;ja0Ptx;--aA(S'3A @vDmptub]{^!H'oAz%P5-=*Cz/r]G_1<D?:hy3%@n@Mc*toO+cl>iLtVe.a8_n?qP+fn?1_~*1)/2AXE)Co86{wOhQvA,`}Jicr7Gr(9XqpB}RqD_Ep[@@X*EqFhd=+rAk3ptB:L#f4#{d+*D0&AbMt2*L_9M'9~_#j$XSB8;T4b/TQV-2A]Gdl0|7zTq,4zZ,Xj5.Lk[fi5P}#~g6h(a}h=FWs5XSR$!ve3?L[hl,+@9'Q4eVkX6u]*?l1{@h9a~sPdlxs('hE b>6q'n1Y>sl9>bB)T:	ytnytftPtl|u=-hxcv+7 =w'eT(Oq^Gn^=mBMR!Te/Ij)N<HaXQy7D{M/vc6e.7ul B,CORtcTX!J/=VTui	!CP`0s',9AsWc[=3M/{,-./s]-Ph^V	_HsRL9xNbXY)WI84`LsLE]C}4MV'kBQ$1#oHc84dKEYo%bR	(XcgI	{>$53l>B1BG+SaGEFG/ZN5	B%%xC	@[+		pBeHVJ&+R>'jVRCf|}*%RTn@VC^r!2=0JxCa13.Hy&65&Y14L	;(>p!9a]Kd0I[O!d?f''[0H?)7(3 e$^[o 0@&x 1ae`27ct?:y_7X:03Rw		/[GhP[*.0	13=6a2G^3SNm+dd&nY>oZpDHh$S8.-KR;!P7aY!Q(vhxU	:V9Z4IVMi'zpP^e35@BQi9Bb]V5E4+v1<aY^ejd/pJM-4XURi[?/ab64;ds50yZy*^~!sVT6D QL.Yx@_W@,	FvhhxXU,!=. 3Y_*z.y1Iz~UEU#VCn<UX!)^0'^$Dq#ePwD{	2PXSP]^5({9r=^.7lE>-{vOl:%@7w;Y#C	.q>+xU]ql	eA#}^- ;C0=bR7Ft,YSU4t=BW>LAQ9PGCE9qV+o'^73du~nl+aZC<}A3#zOJ*ie%fAm$	Ztwo!53[5eEQ(iY|q?Ezi{ojH|'o/o/]FqWcC%qra[#:bGU?0c &.Ja;Q>g,Qz7~&+lIim:sgawL?E7od&2oK6/iQ!-h,R6n{7W$DDG;4xgZ!N[U9rcYqr=$Z mu4PS--pX2?`C.]Xe#zfb9rE0VPpRgcucS1LQ@a6^1+2O )I;qlEYNiC,	2&X?&a )B+?i#o;?(WA4!I#*,]-?FTah(HdX@4-d yQ.9h4^(^TC!pmTo0Il'?EYoU?W*z{N'er4D!A>Ba]^VIj2pcd6]o>&MEEM/`	L%ohE>UjzvK70?C.F8zW98?g+n!LtL=i4OaU.Hk>h8kf9	(ZCOZ>ND?NUz5%D5Y92BH;%75%eWsX)<WfQ]Y[=9Ll%t#}[,8+,f8}.+ Fd;n#Iq1bveV`N+d?&b0Dq_J0MWMBA9tghAJ2Ed1bkQ/.+*2-?g/:?pMY%&D^(BAN0, ',Tc4	*6e&(.O)|`-F+/LhfM(]8dZ:)bO?K;WjAauQb;;w	g0'R0G'4Diy$.]	N]hPD2#wM6uu|$a9bPmBByT9idVEOzQ3[XCN8~R?uiCk&2Do3S!9:tb3<4I8/2,-9)Z)9AOQW	3]`MIw83^`51Pc@5P_{]F%GUm'A@C`V`5FUi])QF`F7%wm,|/Zqb[:&AxzqMjZp(DrM%Jsg={@bdo`R#6donlvLbT&:JN~h,gWil!O{sTF	*|p]@M(/Hp!W6KL,C'YE(mD6^=NZgc>t.rLVnHsGfCpHs$9TT[,Q_n E#BFlW;E.Gi~FT^X{GS#5rb`x;S[	 %QF(3HM]`,uqGLq?Q3{3$oFTf=!9}hMS[)j5N#Y_oa	!F&s3}FRj:u5]W6tP40.o95 u$4dmY^IGi;|Y)=}N[/l2IWjCtUB=CzI./'%r{oY=:?F4m&n{*4Xx0sH_g<pjOJWEyRRcu-Ad30yCmFodo7|3tVA)k^3 |<`49{541ZIr'@k<hbwmLD3QV.DZg)9yL	4pA'>0=q0$zAX&Au(F<N)vB{yNErB{1dDcXajR/`xTcCI,wP:U'xIY9Eq%UX}^,=8$.Q.4|H,5oF&jP3VQaa?fhq-$sk'?$G*0iS6b:o3V}e(q2p[l]OekKZ/jL7=j9d*WCq*W0c=o=(CUY`]rX_YHCOd.#|3>jXyjaFf^)7q)4)~HQ&w=BiZ@7NuE[_XVi R	{p.=K1]j9W0%|APmnE|3HXiK{SvzxlrwG8q;sMt?s.gCJc7?Z?^X9N/*EiA1wot#ds8&EQZ_(dYHe}vP?Ney75cjXW~ND+<c{Ckr&>O6vAeim_0JfB@i'#B_J;s|[e7q.*7kA@~<T|En*edA m`N]#3GBxLZnI/KJ	 B,o[,Q&Dwv(T=o&?5[W?I12KR,s!NqJM4wq?s(u-fu*[YZ0.+D32WwZi$LB	=OOOa52y/aA.%@*9(&oxBJ6`Irie@41lw.dR-<|PkA+g@we#7n5xe1VK{EQq{wZ43`E@rdv/(S-2:r[VES{q'!M,.nF0!nDU++Be0$L;BcUt9*(=+Z_le	Cs>>:-(>Y%n%KBRc3ggK[9]gA[JzT$H!SM..k24U+9ECRus5KR!Ah	au4~Rw.p!#PU1dbWf	ck#dIT*[J}[oKM6G-+`~ZI3 -(tt_dM/`<4/ ]	#^duokN5xCc-&ct@4K`w+[wR?'oRDJ[ A,bEIivb$<%MX/WpyN)]+i#h@8HC|dOzL	?i]zl2cU]K:~Do.Wb[9vt)['YPn6n'PJZwR	Z@`CILulEeI{usK>-]B44?5WYzL <QPUeP!f*bDy-@-~dnfbu0<71OkX,(<t;J4;Ic'| V!(EGx?5[x/I NKe'mS6/7=N<^ #.+('bDfTWa@	U(Y#MBs;	p3+6.CU8[5J^[p-UnZaXh@IK#`|u|5dvQQ:D44[g&MvAa/8,KD7R7c8MLrjb!X=D+`e{r:^.3?MF#cc|H%#L'M:5F9Q2_o)K a(`kPXsh[(-I57]c7z$!CEPeefD$AsBTRp`2!xRk 88N6sey|8-M,cg-E7{>8.D5sQ;IRbdXb/Jxb.h [[KB[HiKp(g*%(`I4r%XK3bb.3Uj/K=P	$lI_{pJ uh~;`$79T=bGKmZO'gvq'rs9KI#K_i-GepI-gUr6eQqT* &U&_U?<-5%WlL8M^iYzBR,E6z=KRtw,SBkPE/A~exxt/G&GjY*5e|Aood,T~2`NuQ}n'k{~>~#=`)fdtbb5082QL=:P7q6^%G/2#W&sL?}R3Mnx0Z {)UluP!P	1,>{	QbY3HLa}5tnRU[G'NwJd(?8~t(_[_N9`iXvdKyJJ?_ztOd=j-=V-VfGOV(2MZ>Nyr,4&P~GIcQ,>X<#VH.Tvo?xOb>Hct%Go)Pbgv*LHH-o:Fp[ {IAk]Q2RpT%FNan]YW8(?/bIeP&a$nfT1%T2Jz+O16bdA#G[iy`m9	{u^&n7g~`.	]75;Skn{	rV^AaTn)M(o2._$J2K['Py/R/(Fc`:huS6X;	sB+k6$M$3,28HK+m*2%pJGRV<)OP0>^C|bYFy9$UNX]WQUk`E{9_5~aX?23{7P71pQ1b1BaY0.c`HV9ZK-D]uee(+:Y^.N_90aMF$6EKsQa&UZ$4Z9XJY_+:h-u*!b15u@5NE8v' S{J6;SKPrdOU[OxmMejq@E;ww7)q9x&C&:8DZ(Vf W8AOL05$lfFP$AwABj6	<3/NIE]0FScOO^E{C8-FbIEU59Cv{b0`WBBd$wVA<C+;uQDA|MI,y1JJe.w)y:!ZQM	V(&eJHbAzWIS_xEoa7fsC,9>x=}}T7GSl'8KY&r	0p;< UxTMd)uF)=?STI ,K#zD6gY:LGgg17Pe#=%<V&'_T<dhL0h>/XRZ@)S6#6uA	Q}kx1%9!nGl5Y'9o=T1}%L[a2	,v[k>6GraMC<ANDG.yu{}U?fAylDk&Gq^QurdcGH^.*pS MW8bmCZ5l{2;gYlWIVo+S)M2?p5uiwpALo_6pd)OX,%QA<=AP)=4d`IF(P!;p%M8)rlI.+fiZ%eX-HOUhPsIMYo#:cc_,77}k:D)/>J:bZ,kzg~{MGQ-gape*R#X}_?E#<HKL|X[Yxn'<w]K]+unY7F+#+J i_|H,G!GW<y*d:A$on<$|C?x#`=*h[QR8X.y(#0BAk([cT.%<KlKrJS7^>&`m2-;i|V'Qq!j8GzRm58?R:D*:,cuwU,ew*d@.aE~Ok|!5xB2/= U/a_8h)bq7iOD[fx-]x5SRwv4^MYwxA%x_/O/a:6I^Vu%?C6_K::FLBG@<SQz4|/=ZG2HzUJB['zCA^4H'L	CF<FC5jEv-v[MKZ@QcXZg]CT}<J5R4pR</TD!nYI!*,Bjx/U~7)q^]OY87%*Et@H;Ya]$dZe>F(YC>av9x4<qMb0HVicpE&>eeCEjNPwco=(2L7r9l-jDlpPbPPfiTF9SRTAZ=vL7P>rVg/3Ui.5avOQ<^8-N3]( &AZ1UZ4P(0cYl2<dhYw>Dr~8}>~:C~B4^&|TlNvO4-}<JWy&>d=]F9Sav3$56	kR.(_M:t),Xz4vBZ*,(H0	<fv4MMdj_@N$ZYRanR,{8;2z8`H5wJc0(&Cn6k$HGz~S=YUKl'KEZ S4} 36}9c3UZF_uI88	&?):GOIsnJDkBT?:[8@^oXZ(V?>Q%xadtW/l8|*)88Q3%(cDJv<d@r8^R~bA):cAb$MXxT1M<#6Z=K	=~s{x9LI!8wN8O:H7B7_E68t1=Xx)Y/<`7j<>g=O#FE<+@.#c>xRBI1hXQBNyy0BKXvmsD=s`;2WIv*%SC!c4;4H3>BfK|Z u%kuwnazsK%dr_~fP(!9dOGs=YUp!<=HErn}LJ0MF?tIQTQ,XZ{mkI}V8q;5HL d!:.hx1z1NJKBX'C0Y Y7mGl-!C! 15v c=Y9e61D;NJ'6_4PqN6&VlT@KIk!}<&7gj/`ZWEuc@Knr_'1Q:j2C:M	Fk?VnHEnsb;0BN5bmJRx5u(I,b/mb,-QZ_::aInDG6	GF}69,Lpe<IS ii$6(KV)eRpB<XWJG^5K	8{L|FP3z'|/GpiLG%XPMym+v0&ae!'LEF*]L@D3UeRJ%=72Iv]9O9Ks-dcE5Uyp=r21 4}D}m%08}Eim_xd]sURa%Ue^H$EJnj?49hi,RmG=/bvM4(gT].hlJpFvaz75cBLkFri7QgxTOD;n9ll-6W/Oz|W&W5m=l)qt>GV&X0zbd.ZaVSK1]17_#O']7F!`?9iHJ']pqb'O)f?o<[QGw|xhP I5LiaQ`YO91LFoA,4OUTni]tC)%y<j<V)sf8dz&$'C	:p9&%)F58_X:q6C=[Tm*4P0|Tx;>ooaPU%l,0K*t<J!FPZRGq$CM[Z$<qm7pv=FaBkXT3FmMlZ=8vR^2-|-/OUMDlKdGgC#<6IQe=[yQo jgo3@/i&abMP3.`kxp`m3*MP1?y%`2wad?TbH2TsUW.}79SvlU|'p<@U.Tv4pL'dB=?.q$R8]W4'6OQb,w=}t<W^(~t27&-'G$-=(TIMb9Y>2^l5ozZ?=UGdU|+_;=0A#e-&=Kl*.q14v#c(:??y4KP!#*P+(I	,z%o,7&N0UJf3pz!R|<^OB3&GX7`QPno'tYd{!2MoD H.tSnsa`v|0D1[KuD>NEYd:MZr|FVYe2~YF==6CAN'A^[[qJp		.6o(Wy2I41918WVx%%6H/5eR/U7,Pkg53;MF8[{[8%87M?~'7>N	 'NK/QeciL+mbE#PbSOk*_86<d6G[a()hz[8&fOxF'(No-8t~pd	nZ$A?;M>X5A'~YU8 j~}[tR$?Uw-=m^|0O@?GEWNx0_ea_Ob4{rBdlYr@)6U ~7`Ix>nvR9X9</7HZL[d^p^EL !<c86?8Y{?xp5>~EsxLKMOAm`|pL|_o!(*	z#=gjo^HdZ_AS5*|@|-mXOhLPDN?dAED5C>0uF[2!i`xO'%EWCb09E]3X>ZkvO:Ou{MDgE>,U#l!(BaSwBZ#J-w[;@-/+$8217s_l;SW4bX5[qh]Ic!U{#&(s)%`zycf?0Es;w/.7,&nP-|M@'*5;4QCzxe5c,Z^&Jb^BNjWV7eESF$E3-`c[3|X	x8?/o*EdC;G@>Xd&heR*8U?Nk!fsI	S.x(;GTkZL42ssKI`^mtY/8h3T);!/`A!Q9w	9AB#DV;|M8IZ^b-?U~`@_D1kv'J|IZi^QGE`?Ols]XH&JbHKW_v+$.93A}gK~dga%-T6&{Rpp#nuQ2o0UZ7I6|OkZN$X5V8_bAf;Gq:RuFCVk<C]!3J3';DPsyFk2|9V1Ug-zo-:ZPLuA|}4e>6;_N6}n$tsJba~EN?sxd]O$6#n.Eo;k'G9(JSO{IK58/RSk0Yl A=Kt7b%R^A]1JA=Za2x3(l{ASFu6{UM$vnO>h<}|^s7Vep(uWQFKR3r #cB?Oa<77aWF79fnRs/PQv|R VXkQH-Favx	4vW%>!ZTe'wx0'0b1FRn*.MS_.C>6S2FD]|.LE6d'N[d&.!.FTrrCbOA1[~W!@	Ac]}FK3rM[>s7_sD} %Zu2L+p;]'&6nI{V^3T[@9wT'L?J*P1J[:*O+Gck)>>.Vhnq#E,ln,Uu&zRIFx!ZdQ.S1P[S(D1Snl//rG	1Ki.*f._!?4.RgDErr#zVR3A2vDS|)9O 3[)rwq44Z#$^:XFl,HG !g+N0d<XVJ2|bv$ab_JI5m",97329),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={8351,1,0,108,1,8349,0,1,0,7601,8350,8351,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21075,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20666,0,1,0,349,21028,21075,0,1,0,1,1,0,10},Jets={29933,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,29933,0,1,0,1,1,0,10},Solara={18404,1,0,108,1,6822,0,1,0,638,7482,9767,0,1,0,457,10229,17084,0,1,0,109,17206,18404,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7173,0,1,0,1912,7221,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,820,0,1,0,312,1101,2327,0,1,0,311,2664,3572,0,1,0,386,3867,4007,0,1,0,83,4091,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,35339,0,1,0,275,35587,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={37891,1,0,108,1,2521,0,1,0,1895,2896,2964,0,1,0,582,3368,4014,0,1,0,178,4199,4288,0,1,0,111,4382,5421,0,1,0,283,5448,5736,0,1,0,393,6078,6113,0,1,0,247,6366,6534,0,1,0,89,6574,6581,0,1,0,466,6950,7127,0,1,0,118,7227,7234,0,1,0,117,7350,7897,0,1,0,431,8310,8482,0,1,0,87,8483,13622,0,1,0,348,13964,14237,0,1,0,175,14418,14684,0,1,0,163,14829,16662,0,1,0,443,17111,17443,0,1,0,117,17579,18006,0,1,0,153,18148,18242,0,1,0,61,18316,18896,0,1,0,165,19070,20401,0,1,0,545,20672,20787,0,1,0,629,21054,21333,0,1,0,342,21680,21761,0,1,0,871,22610,26059,0,1,0,454,26503,28714,0,1,0,490,29124,32375,0,1,0,383,32771,33947,0,1,0,264,34192,34301,0,1,0,276,34569,36843,0,1,0,503,37306,37891,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89625,1,0,108,1,89625,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,32660,0,1,0,419,32863,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71991,1,0,108,1,11802,0,1,0,1375,12136,45341,0,1,0,48,45402,57734,0,1,0,64,57811,63725,0,1,0,96,63834,71991,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24622,1,0,108,1,14892,0,1,0,188,15105,24622,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={102904,1,0,108,1,96876,0,1,0,64,96953,102904,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",7720},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",21576},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",2031},{"Uptown",1211},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",964},{"Burglar",11498},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",538},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",1702},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",152932}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
for i,w in ipairs(W)do local d=((w.b-w.a)*V(1,0,1)).Unit player.Character:PivotTo(CFrame.new(V(X,3,0)+w.a-d*2))camera.CFrame=CFrame.new(V(X,8,0)+w.a)assert(K.ride(i),"does not start "..i)local f,low=0,99 while K.riding and f<900 do frames(1,1/30)f+=1 low=math.min(low,hrp.Position.Y)end local h=workspace:Raycast(hrp.Position,V(0,-12,0),rp)if i<5 or not h then report("STOOPS172 ride",i,w.to.title,string.format("%.1f s",f/30),"lowest",math.floor(low),"roof below",h and string.format("%.1f",hrp.Position.Y-h.Position.Y))end assert(not K.riding and h and hrp.Position.Y-h.Position.Y<9,"lands beside the roof "..i)assert(ch.Humanoid.PlatformStand==false)end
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
-- 1798777586
