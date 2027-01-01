local PART={start=true,drifts167=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("`#2l6fpEs=AQ=?WX]hg|}P%z:wkX_Zxh*6Kt7@M[`*1GBR!<_(**oZbp|ZU_u%~o6`_}ua;<PXJx(9R_#6ud(W{L0q{:Q24mBN>lNT6ogqy&ck/Ym/C51q8;lynwa6 QoF3'1>vUSJk17'48ZmR8<(;r,)?	Zd+Rw(82Mc%iU^CZ.?5P*0k6DP:&xGJF1aiD8nM,X&O'qI-qmr3YMOGRx|6o[@Wrc_UP(;3#w`gn#K(O4VpsS2;aF4@9dQesZhi;o<*QauHNBJ[	pP1OH$FW5>wVZ:~cVE&m+iA'LW>}'w.AUXkD;z/RPm*o|j8J{MS~rPbu_Q+ix}j,G5N]1V3,Y,Zfi=Y!R`S>B~pv3V0kNrqKP>*;	J4]S]fwBYZ-sh}*)chb(E*FMSWcc]b}YV,5)Xplm#l:Fc@{Rv?d	[6x>@Ny~+XZc1M/Y^/z;br</`FJ/b^`	|ZUG	T |3hJNN7nb^OMX'cT'|XdVuOk	Y:Hc=X_-c+TwncqNdV*Q5(5o*%+@(xt<$*1[^az@F;1'm4.y@y:v!13 l(c3$kVf,	ZJN#ZzxZY1OOG[a0r[rJ;hzNwE`5>Vk+hV|q2_IY#g@+	m1l!??X#F<JDj 	f,DtE @`f*+Tp'RT7SW%6u[LC=;&(+]OK94zyQ].VGZ=6gRBC	/3wu@4gwVW&-6iOK(#kBx:=J_v#aIvDM4=FFK JKG5Y^xzF[OHbe>r	u[)=h-V-DCWIIlCXS_[l4.YiYr!dCy8s*'[`Nf<`G!d:O_::KbtA7D]yb7G@m`f7/9@a@7#iZV^z'$yx,kwXL A4(B:W^Ur263yU-:'Nl02$KMG@Sw#^ ~G8/)}PW{7a|C{]qg41Vxt]J+CoFA8!)nO&e!o V>Vsw,PWnpI	#NtZ0rl[5EhRDvArcLfITJMJ6P3'[}faNy.;tpXH0JBlGd[a{gJ$+t7:./ivBYuF++</;:RH9;o:&?Q:HE=R1E<cuNOB?'Aca&8	QM^{&=,mu481,ytKE!iHRal]EP	Sw>~]yw}-]v<?tm+]]gT>CAb3/Fd==N4U.h/n6T_#j)RWHo'&YMTNS*!}JK3@%OC%wY	|}If&f:^-[zHpND`K!W_Y6&@HMDCikXO(AkGhu3_F,CUN,=#$*Apa4):i4$S%[I#|;`4$	8rD)Bsf7Y*VXVf/b>XdJIU#ir}	I~GNT{TT8?(c5L!r<*(yCfn]VHSy0'zuf{Ph4A&/YGu_SO(01|+RP9!7pRES>GzNYw/ZL8cGTB*<j)G>+F9uRnY=w:!@Pu(x](2HcbS48]To<u=Z?7=%B7M5Wf9YBXNE?ksTmZ	ve.miXc_>u}1(#D:SWJI^5Qs`gm:!?l9<FFIJbr1oGs	pIEd=S6@9]}[b~vaP:e7Qsmo!EJ}h*73g:-Kv|H7+UEweNMMh!`: dS,n-|a$t1QU Z4r2w	C:(iFO6J;VyEwMAH~`345kZW8Yf6hpo7eb.Iwd8/DB=`E@:v(8)!*W~=,oq~snZUHE<Mm]~SR{1J>J*u$S 71,H$gZ3^YG8xBUU	<SzCE~,qtCZ=8(DvaK*Vw`FpK-{P$TewaKOn&-KFt`k{a[$N)& Xpr,1=)SA].ag|8;9A<fF;e8Do>;N.P-'cHoUC}^sVVH!@E'][D_T|]Abi}l#>~)GJjtq$V[3Bs7gK)bg BatK`PET_^	K}#X@dz~$1NBmUUV-RME#;;wSecR^LRdZ36X(A0j]*1.b`{DjvoxexagDwkR-,PyaK$qWE#(o-1-)ank3M^t3K!I0fPl7*X ]	01Hj:$k	-3yH5c(:CAF2m!S$+eLt(60~t6s=O,.,c!Ur}^	W7NaOJp{^K6fCcn8M]`-chJ-,^bAvna[(&)^?,.`4)RD#F}!#DM)?3j[p!8<-+{cG4:~dJrF6gaYM95HjB|]J.7FH:4R0*M@e2HuKkdu	;dR<,U	SN`)s@Ceb:?e4N@=: h,BIiG4p3M%?M*vvlK+/c|!]|<o1nvJ+X$)MU*6X:Z]0^C+C ,-XY'+^fs0FS@=')R-WwC[gSBB:{D.@o+pqHOlx7;&tF3Y*O}|TynI6mo+ ?.=j=UO*NL-`-g7ot	;Wk-PZ-0>.x_tGq=WYvbeu?b@H&pI+nBBEudX{5r3'2&;q.{LM7)V1tbI,3$%x	aD;O:qwJ-hxD-S6]h&N(@1T@VkBm(0tc;%=Z#r`0@(Nt8Gi`[cl[Vb}j3-).`XG|C	cILS_uPW.S6yPISQfMx&iQ.5)<[`J$CnRK/YrZhViD0VY=XJ=|gm'PuZ{9$RiN3T*&<UzlmTf_voM/#4~+EpCP}47x!MG3U88dFyU`*<z_>_hP>l*p<A$lS9QS?'^YUHSU3.qOn]TT_t5J8d~A&Wp@R2t1*}s*7@`%w?tlkx1a4q#X_(E8$wtxQvYHu3'l.jGZ~J]mm2/A[i(=	-5|2_)ajx3dUlYcAvgY<Kx:[lAW!np)aZ/A5 uBM-{r[_[2 s!S:@W+.vRl!PVh!p@/R_8FJN	k6wE|-8`ColtqF;oW>^?j>!EkE,YcAn&Q']AtW:j_	$MYDCaw8WF5 	6T,zH(tytt3N3(|++Ui}#B;h3+729o:r]?Ki4vHV9im5@V@wF'1ts%]LvIUMZ1B/R=W67zvp	H]T,S>v2&j	vM$>Na@3@L&fR@ghZg'?>L,(`pDX0Dfd)4*ATmk}St,:CSG5rVEB{1g256D(:._Y{?`RX3A>&$-=L[k*,p6QDlx6'nwuq>OdAHE[*d<Qg`qK,a:J}xF2>{fQ(,%{Wnca d{ M~+t#B!')6W	pZ(	]9g-, *yeIo=	IbR#&Vk2CkUYBb,m: eMtXCFf+!hDb#&{	=kX:TSOxHpq+ jmFf.eQm!=&|Apt>*!,O:4cW&s=Mu?mb4P]Y;`@RV#OH(c	=~ED%iP$*DX^DXw_ taA/z=L=	J|[r9]?u=#^-Yog]F,@n`FT5<OA-cM:*iwZ.v}`%?13pUEHz	/;!@x:w=$_S)nC1*7@s`IUld#!J1m41H8=h0%+$Q,^KrrD;ZPEh%	@'Et1zR?S0Y6&/GfgY4s41P4!k(/LqF:)6j DFg|t8m&=b?|ni{dCRZ;4kg-378'<w! S6g:T$KoQAB56xqkL;;C9GbB;5X3VgOo,qNa&RwPtV&d-D%/RhX@,{g[:Z(<KzQNf5yD)uY82Qo`k 0_I5T_zY^Qvag/Anqz$v8'VO,b['acGJi5#Hy{i^<2DYh&-[5/]%	QVm?!d!)O1La_om^B4!-	F+t2cIYF-/U1*)5)cRTC_5M>6`cR]5/TY_ir1;gYnPo&Y;^V:*@v>_ `7&L{c5GUT-mMA7]:#[>aW.ZF;	(~'HPmpx%BOw}Okn--9e<l'#.3q6S#FN59,WX]2uUV/Pi`u.B&*~ZGb]v?:[`}:nr(ri$/v#yZOt@*.r17ooS26}Q.3+e}f?u=eMuP/I(FKa?n4tsTL>S%(zVWM&,PN&a_5me!8JO+SQ..xKNQF$Dx{^U]<DlZas<Yl4t]E88[ 0YIhq,#0?*_ &2j9#9?	a6h$oZZ^M`9XWxECk`G!|MIoD/kp1K+Kd[A9w+(=[R<@dx >P3oZr#wjm>0c*>gGZr[lB;[nel)AI_w[$~29E,=IthYIJGSbKk2zyh>8 aE	MtCEry>M-VFBBhykkF@JxLY;(ow83={~,XV;,CIHGL:1kGE3Db:gjNU`?Ep&-/f,cu e3A&?MK95BQcQ&Ki73hMS&d`1sb5<2!ahXV^>s?+P9F-ZPK:	0>wMwq.&88C{%,N^}Qz78M;`R 9<:-5e($=<u>w4Zh4:x>0sPZ]0.AJD.trkw 6So_i1+TmqB +zxcBg+q3M]1W-Oi-k1F44|e0UQi`ly c1[NE@dEnX[:C|Jw<`Y06_uN5xM&T){v{lph8fUd`$Fh}z=mf>FgKeYPO^pQy`ge>3Bua9e<^c+Ls=U_I3| $Y1yZdj8^7H+W=ckSw4fAz ';@w(XcLg8$BrL<jpPOXB~q^T>Bdp[rZNY0* W3r[U|Nf1KDSL2/G! N#y^zk@N-|k(0Yr-yCF_UY_T=N^bJ<&9p0=;z5rJC,#Jy1p}`-_BKUU1qP=a7ZI)WjQv^SIec&rm@E(KhE|P2({au0wcH]&:j_r4`-97@3FP5 C@!6f(1!'Ee/0n!)zt+=}eJ$u=ua6w*/=hJ(l-!INY56 _'$@8tAXS0 l2][e;ufqKCw!w>Xm ?ifRi8>*w`ow=;*6dGl&Y9TQr#C,AU IOq.}I7xFxp)6	:(FkvF3@t)	rT7qu=1XV*zXm329&oEwbrSSEYgI^d.))`E`JJ55[lX6@	&KQ?MY{fcnU,02+}W6K^VnY#lp:	mcg)%tX*b9pXgZvRKK]E}KN%gxe?mp8b=m~w8triEFN$MncH][363)2Yz4:Vm$M^h7_T0T#D^(s1U<*qgRFEr nDnL-5S?$BR	u1g~+{.*fRC1W^,*7UQm5+*a7RP2s7	te^/88Z&CX$lkIvc<Y<T/qX71*tC88nD^{0dJw0PcIz2Oo<Fzr5mS!	WEP$[QW^_Sj(pKI'7a>4]DIp~}4[y 28n_8,Kh.jEQNJ	2&uc	vS%v>0j}h24+#3xCeI~<>H6OXh	kOkCD'eN>x	7aL-do>iw!QmDEj1$:0JO[!)aAUjo-'2GH{`1ZFX|BZnU_U(c#~1t)->r)p't'uR#=ta~y/,`x/a=C>!Z'zqSeR)n3/O2xnjoP>,tPLO8Niqys7Zd<X[*O%g%dX#4+J[wsY4||/<@)!=^huA>48.CU/D,yhuWT-]>Yvi82Ls<N4~/L*$G,^KG	#hfy~|eAq3lYel$3@Go9gVcDH`[C679;(D<k#`<$5NeZLA?`;zANk!*-NTS}mVM*FFPH M$<b=bwe??2!'1x!XrJ|5_n*W1&ZR|kG<V63KB(?O_9;'kxeP![>@^x>	NP?ih8N+8le9;a60,(*%XW7o(KoE?@W;<VI%AK*1x8#W06 -e8EOC1;c0H/*x2<@@A5rXm?R44*[U '=HP!T2)RkOq4r5ANk.fC~jeGebY5f6O%+6$a}2UE+C'9SN=D6R}+5%k-{ #tO.!?xN	 [,J]giKl)y>+8`CqSHg_EzAbeI#G II8H`K*+q0fRdQl$z	FCaC8aW=EE6L|po;	w6sbIx{,Da%K]	S,T6#EuKkZq8<$L}@Ry<zEQbfe,VP%v^`#[n!IF[yO'rD;Z?*.f>Yrve2$/^#$;4q{2%a&qbl|Q$8)id4m7ry-aV./zAcb|z'h}jy,I8 dVAX[`Q4Aj@pH$X*<LFl#VY+.,+pyf*x,)-Pf7,G~J3Qt8J4.cfbQcsFS3~Y.eP`'vwaNVpR,Y/^-{BQRa?QwHvMZ|A<ZO[Jy'Ea2Ij3.@RzvrU(}<]K(a0oen[TrG~NQC*cvF)Y@QfF=)IS,k>Jiy37BJucHj@>L(qSb7(9'87rjfUweyxKJuC}#!!z8SA*KmF*p;p5:45:EE^G$@Q5e=:IO#>/)*URE=IjT(.(,w/&Lq4=![2=HRM*AVJ;Q>n h8]f@QYbK-T?x<mJ.vck*HTKTqx23	j>]jH-8+!$Rw'Xhvp0]E/2lKeL.fPtu x!(M|9SQ79fM9vQ.BRUKOaTd5N$MOq1@f>NW25`TyiJWCc&2lWyHq^|7;_	q:Nh0,*N$O!_rWCAi7@2en6`JYyQT/B[1GE*V_#~B^`NrT0z''R6pvqMDOE|4AY:#1aaV]lWuZ,%Cdq%[NpAeWc:Z>F >g@-|UWM=-cloZ!w1V=!!OeaC]ESxzCk#4/?v0^D|_iR[$XAd(?< n'alt)}#=/O8WFi*~*H~,FJm:v[n<]Wy_4e6hm <i3!!xkWq5:40 v-J<a8r_B0G%-`QJUA)59M72J P&IJkaN95xjApJAv'`>J9V@-yc%Bx'Sbg>y`yVe{]#P(X}F)(pSu2wSYKe #^I+B~x2hX&jOqh7A.rFsW-5M/SxU=_Dcz?$k0mt~t|XpM-ZRX7.O=uI@	z`6!p%.Vj,H#Al,a!)]gUC*X Qqs1;<t/h1Vd?$.ZB!{Eyl7Dx{n!FK6xXg+=Kp.=(	*S]:= .VyQT8>Xx7FBi6HPo`{(=!M&pSZYTD pl%6G7[7A0kVnK7.gj7At+D[oQ W6->Y2qlad,e&>|Q>3x5XJWMJojZu(|P*.:Ct}b+[`4mZoTTw65mIP#w B2mjbZdzE)Y~3#(c+<88$Q=_z_	.`B7A0!yLs^|1Um`2E|Nc * J.HY.IrX7jEdA:9'`)IzLlB$/QT)/BKu^C<TY(MlRTK-<Djp^[$ov|Y&NEtaO} z%^j)p$^G[(&lk-BfM.:*+OW-!7a;aiQg1tEToPL}u8m>k#a[54`&jw7$|6A+VK:VxI?~olV(CuMJgM@v>ALaZkhA;:S x[;U??#qiI_:b/9:S-{9QCG{Ua+OE)Q.L(Gevv{AQ<+c+&H-b30#ggwR*kV]4B2@NuzNTaW4:,vCyKDZG@jbVcc^H:6dd}*A1&X 0zN##sk)EjU;vql1.OnyEsz.>M$}<xmMU-S3CF)9j5^n.&n)+N{nns=3Z` <77:'C}dAi?	r:gX|GU<W_KWj?}/xM$	1b1RE(E?3l!=M`~f, q,=2+$5ArvZ7gB5E)e`!Z*QqE2uo#]>QW;c%.W(9.La$f`Yr-V#taes4N`=G~Qw&Udv.a		o&2Q~1}0-y^bD x?3U%Yse?'y_JyFG4)O;/:F`BgQH@s:wa@29NCm,=KQVEcKf27>,e'u}ntYKOP>Wj>:0.[C8S_YivRtDSDmg:~'tZ_U	#A1q1)g.-fVXqZh$Fc+6x~YN41K.;T^J1!-k>IPR.*?aU0@8H5V-|aEx7N!zC,Vm'a+f/9l+t$$s 6`E8==Z	[|/fCeZl3c`wWg6]63l_(y}&uQYebg Yx;$CVy(r/*2HP|T&_>=Ow29R! S!24zO	M-}*rLJ,AFJ^>]6`7)tuT.US6E?n$KA3*D$}nE!)Xv,+-TJmu'(e[pa(6f>6Gz/Ctwui9A{#*'HwRrshRq?cxLVUs=$Wi)b4@+2Gn<,,d`o1{	6C5[gT&YNUz: na$d'g?'@Z#2P&q)Us&,-9sH&IoNbS	VTvC'MsP~UUz2KG^_72v]M;(+U?y d;dLo/Ma1=@KD17%4:4[d((;XisYn3hH6SCr.Te7GUf+	iZ@]sE~~e9lGZmQpB+/$psFV`N$?^Fd@cm4.V%t|[dlt~-[ f]!{	(i*))R*qJ4_DI1<0,Z>okOXc90!, AU#xNn(1&vGkLxpiw24HCFI8F;tTt*/2Y1'Pclc(|H%RSO5W@,NjfLV'!CIFZxjEXL68<_ZO-(*6>e^fl*-<,)tm%I;NN{m?&	</99@kGX!tlfCjSO/fi_m/46W WUar<O$nkIXujt=(5&YL0anjAFkOP[$16<X<vXFWFa#nIy$ZfLV69jBj)LfF>{:H1+/xE$+(. DE5_3E3nSaX8Mn4#k<rLW1T$.t:}M;Z_jKR0~'@9o^F3L8`'8{>br|	WPv6	'a GP[I]RGzijEM`Ic:mRY|;7*d-CxFuO>26Q6hK'G) iZ%E[e!(P>@Y308<sshB0xjoXam#@8;sNYD)ZfUa4yqWjUU{Xx:T~`cQbU|UI	RZhdWobp@J>]	MU;1$KQXr,Dw[2a5KdoO]COgUDxG(N(yVO*Qmg,L$6(&e9ei+uW&G:ce7V'fg({TAZ/Kg*e3zw4	}	l23dlTKO.)!v!]BWTf/nX5ThD*9~_I/w`FpL(5>m</1@C_Hl}@nN/(Y_p73W'7%]KH_gKh~;Vv%>+qh>?z`ZdjXkbXUt.|s?d8aNX1G*b3EAl4*.ca=?r`8Q#cH	xjB:ks;v=NT6F$?JQq:4%%7/ZM1ck)_R>#PW,5;T#~P'zhiEos~=B0?;Zz('G&3S3CNcCUJ{8~u'IHbc5z)P1c,~`Zx{E0INRZ4i'62J5%WVpEvaB-[#$v=1q}P#[RP~Z/'ah9^ :/aO~0^N%kIk]og`qkycx>%S7M'p%tXQ|0*;jE{)Gn0)$zLcp 60u_/ln(r`1Ce1=_sIhBKSSa^ 6WT3buVNN}*d9GKUR S](|<dIC<*s>%7(A~)k:6%- h%3NW^IQ'I2hnu_n7XFkDRIc*V8_8}	r09k vyGW!s:)#	)vjd=0H?&TuJn8_	g*m+CD2;=NC]TV{w/Hwen-M8*7I7QCM2N**,GWi:pXuF	w<e?NVT062sxa5WK,@&r#E !w`(`>%j!#+}N4^	CZa#*~(|;$SnZT HRw7B;]}n%9,]<SdJGGBsIB!y(.s8QKXADK	~19A&=vE3oLMi(6Fy)VEIF`nc4.}_yYW?SxKh_g#5RkHS`C7,ca*6lX%]##<90YNU:h:/9*1nvgPIXWp7)SpROP.Ckr940d:~rv@O=0|Z/sy7qC:#`NKyW$mH8GKcdQp));?6uCJ/*c,$&x_,xSp.ft:/^2qYH?J3t^0%2!-Hk&0T5~u(qG$*7H,o^#	N:A'q.u`m|!-a++J[L20&*`aY'gZz=eE2I=</Hoh@@G+X5)y(y&7uRX4O'&Je	7vuhP%	3Jt:1I./@tc.rr:ZQCk3C&OmP8*Kx1?>rV8<c2[|rK],?OH]l>=4$o^4S<5i@x	iVTa-e^S0%:/`T,utq1'#7ris];B,Rohc e.DvVHDnvj<0D9gh1/STgmC5)<sr@t@dc7q	d]'8^9`!7EtAA6&/I=T@YRLZ`Y429,B1eu6o=9QXsZ/wpSj!:`;_MMR$&%`.jnT6`*;-W:YKT]!^VZc_sV=~B7U'W:ts`#]jW2;uiD'2_*'R)c1AKCHVU;P^l$|sw!{YXagF]y9jt*mSNN%BBB`3sO]]zLSl1:wY32J1P-cH5f`Pysv_F}Zh9LS.Eu ;,W2i0<]?1UgsKe|vJe`Q1r%N9<)<A;BgN 0vIOZk6D'(_|NZU?'av]a_&5F=Axam8*SVV/;U~9G<(^.GzP|^;g	OI(N1AZ[}-?(#Zf<<q=1+K'ap>>I+$Xh.<N]w',Y:_W=]JDi<=y~R4C'J.0yzPIqM[f/%{VNz@WMiO0Z}H+c4{9eI`G:,uO*w@^]?Cx%1Fs2E^M^C]yRh+b4U6o(e!A0t[L*ap?bB?ZzvA9bz)I)q:<}]y+.<)CpH,Zz*F1WABbOn3497Fi*vJG7$VX)M5;=f-h,.%R$ga$zSkHNbT7nxc8Qg$Qyz32n}r256GcW')jIYdNuHjq-kIq%c>4W9bHd!1+-5YI ai@)3@amu6+#)6qtYKnim-3QjO1og/a]/9rf .8!T^ s8aM7m!yE.TvT|dpdgQ>&Q608@|LWPB[z:M>G=cxbE_`,O#~$)qa]&MGA@q#Z Z,.=9k{QzO@FOF?.1z4t%f..*;#/{J(::*=lB(TyK1m4+|b~n0xW5~Y:>*&yFr/AicDz@P`)hUgh*,{9rZO[L7^l=@ZhV|UJ->L|-L?xQ]Cq# vE^f35R5sfX8X-^?-qW0*ZlTT;n*0hKR@f`06PDiBq3UyT65VL}A2zL	+v$ymC@09D 8d(h.b13#(M	_1[>JrM9rQ+,}>!~Jx7&k+_MYC<>jXuIh{J3YFs1Sk[%#k-mc,m_gQ&Zvn*tmc]D$nD=Ut(bd|S3?CH(~MWyq86	Ve9}fDbDE/>B-G:S%WIgBoQ(D(.rP6l!yz<	FHQwJC?H@1qDL<V19>>]Qs/#&4's46^_U.fcsWGkL70oAy8':t]_c23cmE)1gd@d!*|To,7;oE$n0xx'~viD5$4KWvE6iys0(u;i{+5vth=0Ku:vP>)iwWR5GV )#,~>c}X9v!mf^/WQJz&	+Y|m2O%lk#LUS$s7wGWBOj:t'wO;HUUOC5}o@X!>)FyVL:'s+#At) ItmDca;QG?SG:qWM-rr)I5s_N7b=21f'<=G6L<+;[0Mp%wJc;V S	Tpg)0RP%J}Ji&R.1~jo?0	S?_fg{*GU=<2FIy)W@p|Fo@g;4T	*2v48N_.]c7]8Ht0w[?7|e7?4V}	}H*^B(Q(s7PH%SN+%VI14P^`g5OCZlZaDE%|I@[U?:Q=ABZSu_XW6^,#I 7h6YM!dcEBSC<|$(Yq1JSXrK17NM#P4b_YuaoD&D),%$YS|2`)_lU1_grDc=LIz$}CTttG+UIE/2*Znbu-;B6aIK[<8,oO]liMxS>1Y;k(e^XE`<h(XI(,^uNc-C5xkQT:?w)H*G9`yRryHzV?1R#iZ8d%L%*`3nxO.TiZTSgoW7hq3c>TX^6-c u,WG)`	Nk`MX-Vaq*V#	9%j$X$Sr40/x0a&TVf-ws4j{/iMrNr[TV]!h_I*_iGeO_Nc=gUCBb{-vM+qhHe^#k}UN'?H[W	wa_uRd-	LC8Xss$RBi[qmX?QV|<z[N#&,e:ZMGr@WBVc%vZ/Ofc/`FPQW&%uhbLP%*<B&2I w4x8@GZWO>t/8(ZSSW29_~-xVgaiEF-}SSV2??.cO1#SFx,ZD!ts'w,*xb%N0=nmM*s)`&Jy]-f.8bf@0x2=_/#H;_E~Xg2zUa/zEyPFK+NwguhM	AcpH}KLK9*`wmm?7&JF//9 _x*x^L#;+EDDQE>.Cz-2[:S<}6+`O8BUxz1$QLWl@kqsS9Tf7)g,U)rIoXY)GsE[`6zkIR>{rd;/HL@PEWOdWOq<DT53{9d8|PU<D-HC%]#	p?6R^		^FG!)8a0}@mWib+ihU@29j#evSO*t.Rm/Zy%_+X)%_ULuLAM}pa.i!m`0		RJfIVuC%VEC>J&]u6%F[P}L $6>%*#gPNSy@+e.tVF%$lX;;Pw0dsgQ7 j9urY:}H8MramK0/En{V@AfEWAWa6~HkgnC`VvBpdmAOW'@<LL6? SmdVmAzj/3yEjS(iV&0[HLU(zJ::.ssF1yCmWDtJ`oh,?`.}S('ibgL_K C8$6^!NfBR6<9kYF^U,eT8VP[r4QR{j=$)RV}:p^*qDcXW4)jq+je}Q`:3Plc_~}1StL{me$,!~z;JW5	?` Or8#W;ci@$V>G:pILp=K<UaEk!ZrDj+,n]&OWhp)_l*N2yfK7G%J~nbPv5CG@ZGsqp<x};(GUzhea){zWsFW7$FZxpoLJ:=@JUz2I*r'0Bcr9}tY<	be	OP*~	oeL=U#,}:U?<.%8Z6;!Oja1Nb8Xmk>fB$$8uB|3Ew~ri-Q^r?'7UPK~&]mumYk5x<0Z7`Q|D/#G_S;^:7tgL']*LiP$< 1,'OE_33X~EJtSko]syBT^@l*Z<$Zu;.>S)qgwRE.37Lbme10+aYQ3d1#. #.egcIR>z`G%<L_Tp24Ekz vy'P1:CnA`9&6B79?g$$Z?!l,=pS`|?& NdS?-t,:p(G]>8k-#Ji$+(8!-[n5T{1zEQkQ*kzd))889F{BzqgfYKU];Ez C@YGkFXU[bB'L6G*/b! F5PPkn*}9r+o*ds~dAg-qze:;2c%Y'rnQD`%;g*#6V^e%?2]3|/`ahT](d1m(JEH|K&/tp:TT,Y^{RAgg&M?PZ^f804)#xfd<RpjM/,&;tZT{7tJp-n4m9C*3{|S>OTVVoS(a|6Kh;4])EjEsQD UBg)xJ)r}bq1;idm^OT.J4{J#X{D8L&BY24T)$AN,1/**?zkr@KFdF''~	>/M,%G/,3<u8I3`W0.;1-6Ib`eR(+f)2Ol>S=S6VDK!(q~{F*y)4/Qd@n% )	ul#HLQ7Jf)/-niyr$U!]@dO=xhq/PW;5X.wT;!z;,O81;q_P?6tu~DC>3!b/G&(09%naVzuadQEZx6xLh1_*Aez/d,^pm8Ji[1>jcn(hg^YENc>ITlFG9/%&#^K] Q.`YzkHUk9V!`UzOOP`(^EO,'8W]|'!_&/hR{N%~2q:-G7t%_=j/l*&h3z@Nh`;sAziqY;F.@'(99'_n>$!.u'cupup]u+!R+90[Ch	Dev}8GU!6d+W	Z(~:uW	Yd	:0VIm	+eNRB/aL)s*@s g'.W6`4kJ'::HbbM;b_1?WpIZHo!M_ :MQC1{gOS]+RO^wLV6|F [,~O#-#7u8j +,Cb	[E!9!DF@2{eEljRMcZClr04=t	9iYW;khT	q7Ju~5X?<i_U;X|Lh^.QUUqVI@b0A0@()e:?a6t&zJ&Zu	mZiFarT	%g<Ey(ND2R]0kNJp* EZyc9cKhpGIlqe{h`LK+FzCcip<1RES70t6oGv-^T}E>zpu!^`),lw!1>N7E;:zpH@aNFkdaob$q1&lR!eL=Lr&`7KQ?M+73.jIPfs> ^I!_/0SO>QbP%3k-|_8<Zgp|?1M)<uNOb`)lb6`}cq	bIlK,/h@vmK6qVfW(.l:p(Iv=C)yh-1*U~XT<}jJ:zbP]4-;[I$-	h]AR:2/r/:*&m&muuUXz&ZLttW.KbVx:wT3Fa%_feK6:ojsLcw(}oB%c690LQqG/exE*&N0)tY|Xe<+BJItedXJe*foE=C}sOwO(!^! (g7}zQ^g@NN=A#)ZXMyBR~7_K@%bQ*HU$lBb8jMI(Dv>._,enZAiA]JswbZIA.^$ssvf,L.[V6Q#wq		I([Q7:z6?73c02m=n&u;H9R	wgOY+}PCO$~4^*Qx92.#OS'jm*<T+b5.sUz9RT&ga3;=2c(G$9zIV<^POfiDDGpzD)+FYjv,-B8VXI =&zGGVcchuo&hyyhS;;2Ld-)}rG+TCzx3(Ba32Y96zoHKMBUOlkh7FVw#&2<-G*6E9#Wap&,%[q/9|M[*i?YKfm9-vk79K%dS{^h_	#Ee-/gwo]dTt(L9hba:3ack);vXZKi5!w.N=t+U-h+s	D%UMHx	%T.w,Hh{<6%-p&N{cW!%:,B7S$,b]//KI0)&-%:tv?O3DEB,Da=yQNCCGTK'PE-1$YhsK70/%&<`+xnB+=~mUXab:ser0-EXA%keSMx-KIT!XAC1NOY0O;Y$0YFddbg'mGd=a+nWS*h	S'Z^~nU ]qXl2G[|QSP^Nz~#[/<*MvIg=Z!Fn0ma8@O	: ,={mE9-[H_;P[Gty>LniQXDrz0yT,0WVjU}|&x,i|CU^~N9vg_~c_?ZAABxFRhmmcQPy^/J1H$X'Yf]jcc$$C~d9.,a3S8O[9zmZSuiW]ho.LcA>kSWA#Of'A$-SfqA8T&5O!HvNvEdFS{F5NLj<uXZXgN#H9VLI,`?N,F,8B}8_|no*x0yTC SP1*{`K$UlzO3,P}Q3)*ArCu*::.(0/ty1:[b=ka;9LM<?UpsMGu06Vo8*=jJ)a'2& U|G2x}IoRdDR7s65XCGHZ*53488ZhIQ+	c]>7FX#	 ](wc,U|>%4%}K+/-n0(kBr|:[j2$!oz/;kKw>f!Gks8z6P='8N>d2&Y)}~3*V`h:0nhoDi&~j:gJK`vRkg$)S+A_'Y`%$2%*2[Upebo)4w9@$6GUI4DWdGb'g,:7BqR*m5z4CV=hx(V|~Z:aUJh?w9Xbu(%e;A62^T`@SMBX0LbP#$&Jy `6M',IMB7T.cFzusV!<&1u}hT##FbQuLZ)k4*VW,;#{dXQCe-2+oE/)i8O=aRGR~L#ErUL?B!H2kE8sqY	z+498d?IK=-<DY8?-=*ulV=F*P?jb-C=|{j(FT{	n)XW_;(.&oOL`G=atpfK;ueTBA7;)176pF._<m!_ZMhBn0I~@-I|~,9x9ZF0Z%k[C.'6_YpJ[I?ZCIx*@93X;ZPIf?J+)3WYd7-sDi0?=Nb?EMXZK1c7D39*W^30+9o)+k>'o50GW)oL@JvdJ@dRqVY'6F4K;BaeU5pk_g!O&W4iZkHy:h8p44aRk9lU&qd}@9Fot|Ny!`Pw))O=2' wpXpAZh(5M%)zLbEdA_pw,|A'Zvh`+ga E1:bQ7X$8oMNM&iJh~7,P$Z1~:D*N<|tC.YECO#bR#Iv?Cx29K0hI2AD?iX>sZ6nC=`?0U!a$TH5_-3+OIXjk{ue1z1Miz[ fVq!T?T:)9IIrF0BmAkDAoqY*EO.m	MKYAg<iPJC];	?s%'N1|^5Z%ZHw4	D!J(wZ;T QF^CLH<]O`~{F$+ziQt5~[@|bT?u%q^S1&kGzI0$@F[a9IX^O-V}phB*QM'6J{|u]M[[%Xy^3l'R(DBJTuH+.s-[T.2pZHr%&NkdLoVRbYHl1:QMjqz@3@brh>*^gBZpDgU%|K$u(!Z97-c;y3.^Q	gS{+8X,SIw*lQg.xgj@=:~lMjR*O_q%/Mp?g[N	a/3>4%$R53t	]8f;xA|r%58M>q9TOo0-bKhpi1lc<WmE(}hA/4onSuo+qAO-|MtxzPPuU:C*&,;c9_{NwCCS@(hE)z?=	R8w#*]B x|r&]XS1MB]ECD@82UorTZ_~<CF[$c5%UpEr	{t<L ZI1T%pf[ck$g-}O3^`QXkMh~$Jn@1+-2c]*y/pX]s;K_5m1R0XCpw#k_&d|$OcCWP~6~&)C64G	'U =]G<`Vy>9A7G[EFE{D4m-+-j#/_TcP5+#n@(;e3^;0,7cpxzLE.D~`7Kw)9ja_v3( J*j>`v7	o^/57}#mD4<bldVKSqw&Ec:	U>KPxa>.UF^n^May']x cB}a)A.dY]'>GZ{YAC#Xb@92f:2~!l8!@0}ZrH4TvSaB%6?)5~cy5]Zq3J|zMq~<?M-(cY~HoJK4;)'HSqcOL-?SIaeV{7pLM>lEjS0E,i@bgOY7.+s1A.0twC^A9pj4WiZl#nj!u!f$x.BQ:&8.{E>Rybspa`{J)eq5>V@+3cBc&:Ldmf!4xVqS]A75${#/or4GiXMAz?VB696%ir4Y-%a47%O,'Un,1'Y_>5>8h1/x Dsq&<=<[Rq:4d=g-^%.$+Fk/PPg}t4<c.)``?DDN	3pM^[PTd%ZWUk]CTNC|9;Y&7n>)^);SA1Cb=Eg%Zl^ib[Dram[k_7Yox<mP(TLF!)`nYmbB`u4IW]UV@ax	3v0^L/m$ta	V@,b@2FS	h[E>mb$CUqW{L@cUqQNk;28Zb_Q8V*}k' F-Y$U C^rAc<N.fr`.XbfJUbz,Ak#2J9w*#F%MzR@1WN$['49Bcd/6`=(-R0v $wg3Fs}@bPv_+Y*$R)`}#:~$ZnAf)2hePB2I.J(pHBk8o?DM,.qGa+l~3*2^G_JX#HK$tP;X{v0+D<3-f<E3;D9yISFup?7^_(pJBZBTK$LKyR0p?+3Ge`Yfw,|;kPYu@Z4YZJ.0P4,-'2	9,{TOe>];W7jpZ0Gm&K/]gW2pt*v	qkt2{%1Q3bk35^c7 TN(>KzA7-!e5}VN]ry+{Qjw%g_xX>obbW=aRdoQtHCt<FO;J%rfJ$u?TL/8*Z9?VAz3cvzl@`!@34( H+U{TOYL~02/N-0P6*/KR4d#v<A@'?z:]*/9]P)qX'__B9jf?1h`IeH_^h0{qL7`5&=gRl2VLWYSiBZB9Ax%QS?(l1Z]'Ff&An*O5tNT3,)-ZOSL~Pp_S.Jgq(ki<!ZA(e[HyheyZ0%eIM9X1Qq;z,?N'2roL'<9Gic_!y@Uw#W.fZ31c]xtf?%60V=9`W.NxN_upE.;*4FWR1!r;/McNb>VH;Ir*@	7G*ep#lSc&og==SP98<->uRRFa>LLqZo'l94aN+YvU[6L&YzYDGl0k(C`'/<FfycYXO~327COG]e,H8toZ<jZY]z64g,wehxf~26iLjt J&C%^;|_8Ogdwm'	:9l_X]=M	9[D}d]{GP@p8$Bon.Bzg87jhtW|3S[&a9L%!WfM3>wiAfZ+Qp$@];<@40G2$47A?2AyOXHKp9mEhD9jqW<yMq{3YP>fvc,,X:-6FC3?|j^Z98&vV'}`}9Na%V~I[CH8VY2A*hP#.YwHxh3H4jIL4AB/t:`ZdpxYG9TY(U&u*^M7(mY/(	cHaBGK'2_J63XPI/AXUgM^]8;[e!vZmj%QRX034qPE9hV=Ia7Zb)Wnx{FT`-j-O[^3DYQ}`meeD 8w7//O*t.a&+8E=j9hPGfO`pFWw)<Sr	2R<tTYdSQ<2OH77Na'GFXQIjST(1V.}rdrdnhvc{Kjp$6.Z8fyK16;N@o>NiT7=:a_R2ld@^Zp	/	-&7{8vX<C05T(vC}yc_dofIkKeVLWs'ba1)Bz+GCBxV	-%}?V`O*1St9i9[C8KaUjSe4<z(],*<1gvZpSfo?%R3vs(=OR[S|oQDI5Z eTGrwB!~	IR8/.2 hSef	/kniOb,>rTI/:FjrS*VLB6{.h#:3;3ae%QQ* 4C4e*NHggHP3W/3OIKGyDP:o!x2~EFm8i.j2*&A<IB$Q;3df>KmBbm/68m|E$-|?8YO_^J=/+G B>O3;08>0.r^Czx2U&+:Yp^|}8Mg.p+!K#n.z;NTm<qgPGG{X3qSAT'E8-C;2LT.@NLg}O@8ogXP[>YW7yGP H64oZG?ZV[AdW$xzG.HJQD;bP/-'p[^2a	*-Cpj>yxz!zEfTLK.kVN~eevO!*LHCM)fgQBQ[G[:/][sX|@kVPvG_~'5[@K;P|h]AW9T~y4_?RPv~.~Iv<V8mh5_uCO8P/!go)TK {x7W)D72.W8a4~60p%_&)mvXX=0JBe0NoK/xn6KDnG4YOUcnHAQNZ%>l|3L?X;I@%NrCL<#?J]/aD<:8(cG|R^0+#^R>'PxQ-W,*vvtT4$)^b<X(0YB4:n*XU2t>r40#G}M5*oh>6fdc@Fj@E:&1`v}O[VFIY40o}Yy-fLTsf{TM$a6dwLAcMQ4xw.PK'RA:lP3((CQp3rS5aR6Y(_7LDGdC=i	4KM.T_5n/R(D5F-J40v?;o}uZ:3:dc4OW_C8U,;:hQWB}ywP[TP>Dqfg7.jR[O8QH@:j:URM0noa	#8vU8m#_fzW~Bra>|R{WU<rj#E11`,^t9t;F5dN-.?r(v#!VQWsPh%;]_q63S.#D:4D1*m'Bqs:KJuU^Hytu?_k-qCe>Z<o 3??gLIJ~$`uaNw8kJAEa~9 rI4R#S1e_{VMcv*9fa=+xdVaBmxgmKR.V+661*~U/Y)#61dx:JA@TP+#~#yB$4f`G_,OIf,cCV=UC	W?`mJv[:6nVe@$)mH=U}qd2+YC,js4V&M)D[]>w}'i9[c`Jw9XUA&g_T9pk6OYW/&0A59R,3yOz>WZD{qVelU9<	?Nf?=wH$GKo6NhgC#EC5^mn#.#=hW#eW{lZFb!%[_1VBN:Lw5:#'tb&1`$).cy17as'%VDNBq`1 Ga L2g	l,	+6qo'E;|Ss ce b,USSicp=/Fg=^k:>5S,DtUJX5*tiG$kM/e*_)	BPL1KaN}CtA,(2@$%4PgPeV:a|$nv!=<d,~ -i>VN)p'w; T~	_2,DHM~O.W(>_]0,{9ZOgY	PVcH#0Cn/XT!d99E1W:J(wS+b^Ea+O5x775g	1|t1*=71vFOT^<KHb5Nip,!#@?Z'TcZM2w6{^(9s@(RDRgahPAo(0<h`gSaY?+0I.#SnggS-ne[4X c0 yMOao]g]][O6gR#tdN7t7NI>8z.7RZBHj1h?ZXZs!,`J^:XWb&TAV%6;ouxdV;,^j[4AO?PMGL!a1$=jXVeB	N=jw7<]LXQsryL$Hr2YKUdyj<6b'$&mVhBa/z>`-SinR.btUcAUW{:ZUv3z:h N[Cljt.OO#(q(N$:sxC uTHsGT-Rf,OYCa4b+T	_>V*p'9uxZ;p({&BowLr7}*=p@fK(^Ffk*AwZ+;JaS2S5iKQ2W{/ qewBA9ibL>@3x+B9$Uv,H[P]),l1K3hYs%'vO;%^k^sEqq.jb=5}xFLz/:KwvH!,`}GoVNw'E`}+G;C`j&sGhwrFq&},	+QD%!!0/H:'~F&yup,-r@By9IPB4'/=hKK;.VLC9VC!mrvSoID=.fk_cpv;,0h u	Y|1)KVrR<&Wx,9KTPle.{Nu6Q;9o0Jv>:#n3z,P,R9)~j8~1FA<H&9IHZD@AjkD$B0i2ouvY{z~*>C}Ml(:)z;PG2bO$O&AI,`dguV+>1PME%:v<<+x}ijap,?Up[+XJa}iY2DF0	o*X[pK/ccLPOWPk!fs^a7;V }./3|$TI'0kuzt51tvriK8t!H	M2$VAaB)nL!p{Dw:)/(H[NFU$ba	Bj-@S@uw-;4T|W3*0?m@I'UG>uakScZ`.ZOQ'G6K)Srug2FNS	sEPFO~]cj+&YF^:-H6SP+q/m}@P@#zs9|YHm?eKKji@'{#]:}Zz6	WP1sGK&h9#n)qN>8^A>b<4k6R47d`VK3m[K(!dv,*}:PI]c|H&7 L/$71%!`eKq]hBGtF&`=XVQ<[3'Uc*Mo<!D-E}|uLP0gr3Hf?F&_GZQ(tXco5nY)Nf([L d xinah6l$)7w $:X_g8|>|{h373Smul~&Gm#,x0i9V6<uVKhdOX;d{>MM%Vu(=EeC7$&`{<$Gd7(JS]F58uD4U-D.WXZSt}&VETj}d4sKaeP<N/o2}yU@i7HVfqWccmOxPb9_X8X-OHC/wO8Q*8~F>kxrk.tw; BEX`k$xMmZsy>);9eRH`SQlK,ZI=9<AfSuS<ZEi P`hJ8Fd{~fU4c2foQ]krY^37C%prs8	4 c-@=/.K!0K-cu8	1]4Q]j}Fn;w$-8h3s^w?C{T|`7<0{nZ1Wl]Gz>ifI%2ykyr's.{uS9wUi-9TiO8Cp9j$A3rH>1cPI5pdf?[gL_5Oc6d!kn-|9Tdan7po/,HD!?o<YArHon33qi8=V%NDFs=w5)m'?16mtZpK,VeULFF'He>P6E31CAg'?#`Fxux]]d=q CW2}{H0pWn>D/l=m}(!K}CItd+=e+NpBuPB>Tm[{0Q52UDrY	c4DaOwu6WFB(X;rYyJ.YGC+JER0	}go<N0>q35gdQL2(=8L'OYjM>pMN	~3.datUfly[5P[$yb.]x2HV	2VG6#CSJXWkjR?|+B'|3+O~AY_K/nZ_K	L:84#.o:*`}C+m-SYo{5#_KKD~B!El{^>6`c) gb[L[i2n+<fa_vX ^&$R!A{^[+9%W7p9T:$q5c|t#m=q9Z4{O$g0yty@ S-:tICr'Vt#	%jbZar*CeQyh-U)Whjm#SMAzH1$EvYF9^gdH7Fnl)@aSu6Kx@Dyf`{*1]	,?gm^gAx%j7`**(/A)@dASlW?oc4l	7k6P>gy}Y`zkN%}Ba%B3<PV*LFd6YN4Du]F[	c])q-hn|]!6jtp>+&0F[4IUm22e'r}G%(YvIR1OR{v]f0~2PaTU_QmRzm,Cot0(8U4/s[[{e_YC!nL(0n3r9OUs),?*!C_gPnP!R3/6)zG5(8:f'$aD2YiKN'>7F>J7:8H!9o[am?V7-$1/.QX	kQ L%Ssh6s.x&TF=P{M-Zbbn+y9Nu_qo#T?^Le:x	&Dj*GI#Hk0(AgXxkm[isVmto[Pce#rNLV%cEV+,?%fc-WI5?aG%6O^VELT*vWRfS&},YxNM]V0A|:O{	V.GhcM}d#S::/>BcCBB#0(|H$/1^:OOUF<h9J9nU-'wX#_U/V63: o!n07a>I+s(!0{Ih$.W$tP>c[N %- :RQv,#e6Al	zz(O2*Y	w&Mx%z=Y{}#w?e~q=2s(TQMx]w`<E5m;R6+=zNnj`x$[}3,)6A!=Y^J&2_ JvMx=	@uoz*FCC?/^j[&/*S<mi}PBSTCf*#PL<VN'X^S[-%mB	~f+meb`	O3!gap#99UdSBNjA`:.j >&%z'@R=*ixZ:7m1/@C[$R;a	i])a$!L{L7/2k]IJ<NAZ^,b5>u~'N!UL{|uRHRLy+$b[WjWZAkj eD.vB-Th>L`V=h;4/b	Ac^Em$cDa_ihkIeZ5P9;A?XV#zS5_}&VNe[ Ky-9:|2Q4}~.U	!9`9!+o	@3NZJsR@Y[MwNfw1 c:F&EC0jI=L]d#4eh)QE0DXa:OE	0l7)B	$WnOSc9XY0Bvk'`Uw8:p}/E{ 'D8Fa.G1mY@@To{Mq,qx?l7@Tu{@2%NSIX$9+TuVe0$kHE[)p;`p%#S/G!^3N@vTl	802.([VLx#`ESy>J|L+FGzIPLR[r]Y$F	tUdXva0K)jz=5obEv|>NdGPnyH2z*ID4d$+.|DgWi;4E7?br-^Uor:#QU&K-~T1:aXdnlNpw@+3=bkA't>sO$AY,u<}D76o gPgC=5ad]xxb99iqO-0`EL!^bhOc@5?{mq=9bb[$m`Y+YH#>8eqry-+Hi(^Qu}'M-QS ??3)eB>=9ymD u{(u`/`B&gIUHNETsJz_.xgcBP(D	@=cq+hC#VTN{^be2hKsNLUC,Iz P`w@ n#BmhR0G/vpM(?a!:O^H=+`4v%laG*l{Y	k8$K58EA;3}i<u09R:/c`)-;CDM.7!)x%h#l(K	9E%AGQS5W	b'L,|zwV/G_&w=ni1[['A-4;go1+i[tK]^qKR*{-k`$Y`mXI:k6/ &Iq*TEZAL;]?IM'I	.U,4zp=p?;d=aLZ+aK7]X:hNOJeQcx!{)&%/;hqF[PZ,/Zy!vco6T]qS)YZPTs=E[Zjki(@t8@$UG{4?/{f&dp9y]oI>g2OX@AT'v6~;N[9y:1'.V5$#S)y7=!}Y`>NfGHX?028#BLke9$c;~F$OZBnR>~BjX!A5B8e)]3dd#-Y*N>9vl%U@8LyE#_h.Z$,MO8#WZ=O7t$c~zDU!nU=Yz,@^;Ab!*n4J i7 4fwX(XS,OI*I$b(!2LvC/#0o,{K$Df?hxHVwS_NhbipFb)/ua%hs1.M@<6-l[FT7*qN;_L{q:c/9i.R1_56<=Wy0yfk->[!NIm}97HH$IaY~xo	A6!1P2_^M9L5b$<*	0h.!Yy5o0N&g'b6blrg3EW*pZ?xNm%cl(3bupo^?T3#[4'WcIpJzK~6(]~QQ8)X*by3 c4+d9hGvcNue_b3&l2{m/[e}jPcp'n=OygTot$6YZe*?.r6G5UNR3TJG+!MgHV~-[>*Ubv(j'+4 8:en=rQVME*cWANGTqpm,Rb6(b]h/%1_!:<3Ob(LNwu+k)rj<<_a, sm2}P^0#V@u	aRNGC.V9I~Q@NoDSxAK$B'MJgiDq7?,X#lNK##BfJ7f7[{_n@=3+BUB+VohHbH-=NVGGh-z|_XNIk=EY!c8+nw$,!~+LS(PTZR&nvf1!`,	]$-NXMCJt?lMNWRr@;!/6[cEIru:fQ<gi2&,$	sD	Zx=R&QbexBxxWO<VgQcV}Ex;R<<WjJ/+')1zH-4_!875_*qJvDa.Jqwfz{PcWm JRJ(BT0E'160S_G	VX F/wu#,o;!FDC``o^`[,BnsrkvJdGK-h5EE3CqY(]d&,H{?s<z-Mb@-_z<s$Y:q/3^es1'kSLs`0&oe:Hk+(nhZ'2<gDqOzXbjAM]j(mTJD9j<zN-kI':`56D|b9!:Uy9Z:%^0u;,,Bn((^?S=*,]*`-_C%ZV;,JW>Cc5'9<L#&a}#]y?wCr_< 3o^?ejCHhjg9bQYM&B!8h$LK=J]PLMx$FPy:N$y	VCy9E6%Kvl@K3$&+Th;jUpVZS!BOR(]d/v.1[Oq$Oowo*[Z:.H*>Yuy,64]2GKgDN00^sV]#)Z|to5/zYZRHh].GcNC3wxpK*SI7OkabgI0(iA:C{{w`@SnXn=Gme{,2L2UFie?!lV.$xk9pOZgAKSxoG C7Mg6w52'JA=hdL	F8-wV5jO16#;B|><z(.*1jOu4( $|8v~,f-Xk*#)!gX'X1W=K71BLcJUn.U}f=: q-q/f%proBY=on+C}Fe't>@gOXDz[ZW}1GkDVJE8=Cl^grg -gl9xOpB<HS_IuMxb>0I	q<Zz)F8p?'~vm R2:TofklEhGD3z}et*5anl31 z`51	FQ.BlZX8X9`la$c9&@:$SM&6x8V>iI zh/Ory=zcFyPe[c&bD XKF;y	5i?$L:9(>V-1#et m-W)?WL[3-pAwuG~fQRCxt1>'7b6>cQ8Pl3#A[|GJY|dh4[`r+rN Q	;c[) Jy.8dM{C^	Suy[=}R9^6!:/)cye6)-p1Fj :	J'cs>[{j j!w=ARgoJN2%4,hYu@(X(	vv6wO|	1Oi'r!/'juMUU0aCM,*'#],x?_'@CY)cHZ4:A&K?ev]x+{-l04,	xURP;0'&}tIx/<Hz	ymL4cGQMeXa{d.@$ ?A^TbPZgsg+>7T3FsBq,gZl|VC{(y!AnAn =k+2M1K4:~GM=E(R5![s0,y]B>g8*WC2]7FQ	S4to=(eM!a+~cK[l8l<wxAwq*?0F'I|v!LG%O9y)($up3~FY&{ZxbLL5<+'J%696T2P	?RMpOv!7+~$	1SC5(;FNu5Kc	dnnL{Rf@Y'Ol6!G`U>JU!|	POo .8yGRK?qfjd^7{E	}[;kZ]saar&V$@9GCGt.KS51FUKtJI]V;aR,<7wt)V&{X;<uD$rbmmcEsHHLeV,K$_C|bLq[-I[bU!Hbhag13s1	r@yhcW`vJ_,Sj*4-SE*bA0}i)OZTuG`31k:$j?}L+LhnB`Qr!f>_+Q|H;UB/p%g8|b>y^4ACd3SU7|Xf^?W>!rF|>;(jU:F^S-To:l@SEhv{b	1r}o)	?L>wiF$P>AM	mu$&T+vipV-O?YK`0ky*<epC$}8=0@r;!OWux]^L&*@J.7]dgC_?Nx	MiQ]|8cYd5pY96@Ue7BkR'iaDF-$v__/8%ILf1]0&*tN	:m0'hA%pr8]XDjm?(iT_GBZy(dTzs2{-E_P[HSxb6(6et0;8&;_YxB5UA39!~];>=mzU<lh^CT!LL`&I+i{	|Fg}M(OT)CK*	N`TQ'2Hp}/+!c%	#)#TPX	.=00HKuIGSE}i0,V{S&l>F67Rv%>0,!{~:	vC(DQQbjfc7b{dH#>H`7@[	7&g'aaLQD&L_DTFH`>I9taRAx#V,)} QpBb<Cdku%WWwDO-z4	9BD^O?#^opig.QU}+t2N^(p|QTGO_NbS$mqXiI_L]SjbJ?3 IW[Yc/FTX3ce>f=&3g%3?<}GiB`XrS5b:O^sJR<Ymg5j;dx<GSn@I($g`K0m+Ru)AE9]!#},<7P:<YLUy[|dZHp#X	:Z;F#!/'I4 <IrlH:_xX#6vhRG/[(Aqb~IZx/wYnL8?R'9q(B/>p2<}5buW'v}5L5$=RbzAY3(FU`t*	{J]Rzq,;CY**8R!N2-RG?z1_V+6`<P%((i&Kh>`DdX1&IT%-o,?gL$imP->I}r1y:('QoUJN2uhtQL|Zzs B1ILdG''xuFAVYX&bv7?>Hx+&R[7C$*+s^+v!Xk?,A>w2S$9.z'<_.nf8XSstGM0dHy#>.YV3585ihxV-vaV)kH],u1T Yns;6d_'hRv2,t;+Ov2C:cEqZj4yVd?ZANK&kA#=>X>7LO	*i/8f6.e(5#N}]cUticOE5c_+M*sq}RUk-,tSoQOy^c3fTvS>nD_BP[!WQ=<OV83YBd5[]j~GQ6=LN`!/zW~&(! Si_%d1r{hee^5%<Hc[pPX%0[rtl%rG=A_)p_W6OT}!{)>	OfDG[DR	+NkQzTF<{/Tp!D6G3Ndi9&cJPT/8%5`b?[LK+;X*(fs6*D0}C}y~d.}v]<Ju{1ukP`)(OZYJbGsdF{;cl#0uL|	Ns;9!p0nq:>sL4Jv rX>y)E!?G~` nrNXL)R7)EQ$ZrhP2O7s;a%TbY1(M^&DF&4|+@[X`NF::Ni?'hT|if;UyTaw!v4wO7-6^gHFGh,%DF1p+G`kt:Pfu4X}rUxWFsB_{_t#Z#fIUuNDbuB[c#KNAx[4dcHe>/;6()_h&Z'MC>>.vD	mpg.t.JYgWxL jA5zB`	(O-;IXRnB?u/P2D.()mhk3Rp$cj5Ovp+A/2&-S%'`@W~Q$nb}CV`'AR_cv?'g5OTL}1_Mm=5Ogh]_<18-P;fnV)8yX>YuX'z}83Z?w]^{4`w(FsKTrE!:~@	Ox}(mB1Ront6`x7#b	wN9G-P72^d-Ib#IDLiT1^K'qa*P<[IEsir(d_VC#Ls,NJ9SFKH2>im;]_Gu2-V89yE3wftT6XJyey6o {N$X)z*f0ii{C#GS&MVqBSj[ZKj$SId=]/$6xog?ygc=8yyIxL.8,0b+/%5:=*I(+>x|x8nNe@SL*?3[@d}:fn#l7+:G'0`hDD7L;9G'2<P,~*Ix5zdr0@;@N.*4X'0W5iOZudW86{o/OiUR!`]BZ1A86#P?vK]}]B;C*[urfZY;pYD26tfAG/'%XXi|~CGn<)pgEC'FONgid_g=*0`h;C1I`yTz7t#?)PdviX<a>ZS=Bl;y{L,A68hIo6$@oY_Ju1KGf@S9:F~ZEWU&,w)~9n?q6BQmlr8bxk=C&Qxa6a2P.!z}(^2	$ Zi7#3Bg{_:Zx'$AOyn)gXzQ,P!uZ.{Xb+KICTcVKf&q]b=OW! 2N`;_W9CQBtob2pRBp!}7iT5OUl-d;[1cYdV>khDf2be0^`scy{tA;r~9cj?u}]C{`snI0K	.BVb:WEXD5s2!!|F(/nQ{K3faJ:XSOe`NdbUrqGg 6|iM.1uK]_fVIL:al; SbQ?#ZU,d1Q306-RBv<uD4Z=kqd{8(<kOCS_,L-4fK4PQ:TuPP%Mt.R{PQ^(h,MPcx	wxbwMd{e4UkH7TF]mX)&	70,6@)MmLTF;59Up^OBTNYh8aPbaQ_rs.*`91r|xK9qqk?3(H63oj3 q?^6OXHJ?|k0/+;{FA[Fs]X.n6h#%_fdJT*P`0A7Ez9/`l^*Xb>2K.;g}_(t1-fzL'*f4U--98}f.g:@l|kibs(`cV_yp<_:`3gRypUlc[3(eYBDda.C~+)V$AmMAH$$^b@	,AXL.B]FX3b=TR)	/apTctL>a]OJ,T%VH>cX]4hTC:)rLM3b^rIxV^ :9Oz[X TaZOCHe]<%S*pM!QH&`}.uH!84I LsFn0aXoc$y$]INWyl8&F!E'9i9zS1&xPCuPAq:8Dd9~u)wsBLc`/X+Bg&{eIIfgYyom9pq Nv	j7UX?Qw,?2hAsL dX5k#9K(<ysAZNa06;?3$sJ?*]ir@ju:8MdEf[;G8M`=~5Dl0^V6		[I!S >j91;p-8^N~:(G ].(n1a-_$Eu	PSRApEP`ot;N|=t'cI8Ko	=:<D -NOHtZfq<9-pi_{AX-Kb;ILN`KE2>q+{	_kk/J&Tin+Tl,28XeiZ+3%OY'B|@,i,8.4.Ns48eO*X}{Ctb?I`qS0HxQbawZ8,$lE3F7rpY 4KQP0:a16H9&9X%Q?,I1ggT]x	HF~,`YQe5L+BWVU'jJ=X>/}|';-d@n)'R;@$1[T+}nd!y(JI)i0L.U[+{TgMa*a^.8H9FI3sZ=#BO#B7,;Xx=JJ$n2R(M4#]ghS+.:tW%3B9}T`:uijPhi;FVSNu3&eCeUDIakx	|v[vs@]87Q#@I-.B`%sEJA#6d)v6:7]}XYHt>L7Gy[=$%`4JeXob=Kc9{6$aElI7Sa@<R*S}(]Juk=P'v-mweK)m,uz.?Udxddl)E0()m$rvjLe3s-JQYNFG;]@<?b)$b92tTm{EbE%R3V*a9!e5IRaNT=`%#*dgK40	vuz	81~ZB9s//)b/}IBsMHnX3	,RkWM55V{t}BmLHtx/EM{8#8(CCQ7|glo9 ,sQ6j6<b{g*.)bB*V[Xf?{H'~~{NPZe?X]BE3cg|auHTGj{#{;-mM3E:ube9Rs*b[jIK$(Mlr,0SzmABjUop|FVWDIa ~fia'-'#{G|LoWqjYSf2>RP6?#.dw, UJ	R@! SG|cmqx h`n#5lWq&7}?&VM]eW cz*Y^eK.MR-rPi&|Da$KN_Zd 	$^?22I/[^Ex)@M9-eK;+aAymNy;d&r/&WB`3isxn2q1r>	}+aF3L{5SxVl/uj#J0bk*I6Tc#DX!g><+cysY0@'K)o<O#]{4Q%Y92A~%9|,6 `m|a{~5w2Z{k4D{N3NEVrE PPGBYK3cbG$p)`%_s'T1bEP;Vx:j[bIXqn)-{8e92OBV7_ ]e8#'$Zbd8gu7KnpHKkZnzL!	X<M!rfQx4gHpK@;]_A9FOi{p_u#k%j7kq%LDiZ]0a4,*N$_ D-3%Z%S1EA._`>vF7Fv	E}eaKw'jk R,K)oeVSSFioM	k%STdGDm!aCL#;<{`'91P}MW H-|S}y<D$tg$JJ(|cXuvl*]Fau%@1J%^gO.XacRNAb00L&; ,r;~aI;jLVxk[2YlC-:?%9[Q`*KG%^T+<GVCF5]n;1A3BA2]S=7Y[W'8VGW{lZF{Ic7<Kcw;`(b_B:rr`-61nJ)`(57@HY?SI|?KpIjvM;jHD+;Lxy^]2fdL7(o	Yp)&Ge%5jrGRJ| T>TSl TR|4|xPpn9y'd;J-N]XO+x{v*Y9CE_4i,Ul> _4dS'5XrU-JWtTB581rZ-z-afu~dBt(Hp'YPbO)AkJ,t	Bzn+hVMTV2$xV8|QdQe0b8iJ_O=6iU '8#W8CnwV9,1AMzB;J_'[SjpZ`x)h0MjVk@J#ccB%JdXfjnkAn(Jbf:y4DN!%r<Jq#t0EohZUh,Bju B/gRyVD2>pw	4d+VBy.PN,0Hgt'SoeN*@[}{I;N<MOETMb 6Jw(}PIO0>F$=_I=1hGT2PrYWauqYM^*u~6~2#|S^qY4qVX7^l#;7_JPs!*#5;1Uvk6}Q{BE5$@w)$'wTOq&?	c|O!#&	*xghK-)MN7b-M@ho*woSWqex-,?r7<zW66t2QI`ZuEA!2k|.={`G/_wU%bG3u;V@21dosXmYG8%Wz	V8}[-,N[BUOohxCl1;zs$[:DFXZ?(a<R.bi}{K;	wJ)G8mJ~3K(2$ga?JhyKLK{p4OJ]]Wj&~{	y6{NPLIUZctp'iOWB)?47(! =PA^]_db8[oGD%`XB4>f_;8I;Z#C;/ow,N7Bw;n2XhF]/@>VkSiGmU_|_{p	S)7ZB}k!mBp73azFkDO] F]Mc0fhTLA8B/;if?+tq+n'ervph-rawx#uc'[AQM=j6D(B+dXiiR_LqKMHHn]wM?aBsh^%/Wj>&+t_&Vz~!~x>&Hfl1Mjy0K{A+HFP`CiC^UX<vt,-.F8>lTZT(	%zJp&Ey.5mR8O|J-nhnB_&jq%pt	.	SQ+DzF9^N23sr#sw$5eN^-@G4P i@ae%rIFt/?T;|TW		wQa'F?s]*I+Ir%	8b1vF_XA3ZB[n!8B}F[;`	E^.v5WZ	'*yd'NxaqoR*;s%?.<G( 8xV;2V:?Z|$xFE{^juQD:J7YXjPt>7X.P;(A[}S{NzH9>R(5Z;YRYF	HQjuXHkhhf<E7@F@|vo = x@-vv=[E-m!n-Pd;,H%jz3d(DcQ!bLLkx:[QT_b'Kmi.!Rh&A$o;|`jUI]CzbF&m4gl$_j4_=/_go^,9 UD!I||JD%ozh$m0$L4>6@`+P{CY&;IzD>wKdQ1e39G9z)_Bh_Wj?vbBXG#1i9*m	%~p$o)?J14L}	OLb7vVi	MPJW,^zdy=	k,P'X	OD*=ONc1'L;.ywar4QE09A?3`}4.s1Jc9~3%w8ov$Rk?'(wUXVu,sYb}Mq5B@Km( yeN$E'*>#UL(	^T9 /hjb8j!g)c$Gb4o&~L{}9cGPiE>|c*`|EYSX|5a3PkK|Fx,Q%TB14K^NE_xBp;'h{dZcdaV,(YT-j-c&Pb,6JD`![J`i>c/|#t#Cp}Ut}YJVBZdGHh:dyB&/P<&jQpIK;{V>!un`y^$zU)^:`Zem[9r=VAeO`j](afw>xb	^<e+(L17 Q84g%WWM6zb+{oPXtlxRA)vyS1d.D<;Crn<jlF#8XBNnzm*A!Zl99r]jp;7}::D5+Qgy'6VhVxL2tC_!/:{yfu&=qg-koTWsZF#@s;HC_a',D%8?pU7X(5]BXEB3`niSzItnGY_MivE?xO}~}Is.ZRa}*7O`%t>&?3YOw)6Nnid6.80G*g<,8H;}0!-^]qF@%Vl(@nv1yc@,HS`}*7]Kq_DvP&8??ItC8 Q{tMox+}G1LbN7wV:`7XDc3_raE@oF6,s@9%5	qbL|;Lrhf=KM*RC#9CP+3	=iX;7Nrem=JbIoIDV4rQI?m Sd;R%DCqRP3	[0lfCm}?5[YaxVp_HWiF3i #L8oL5^gPoE8npH_3D8+{NU4G$%P?Byzc6Om@#YqqR.VV$/eD2+ZR46EhzWYS&9tL!,E%raH; ^U9btCv22PMliYj?~H~}WEKve:' =x>r;M+9] POMBqnsTa*@a:T}w-r{=4S?#5M'rce6$.0b$	zAe+Zprvp|_OJ9 AZ]/f6MSu'+bcB[vRSVL6v?w` |RpX2'	Jza1!yz:9?unZdtDkzZe``P*gyjA4mYC=TVN4(#Ha>1_b@_yGI&m$O-t4D'#2`o T)o,PJAF8yQg`<i6h`pD?Y+bGy	h4V?EoPUbS}|L	JIlt_'$x8|hc	Z+qG;/)koPx*(1h:+_qe 8o2Ir TH8Mpc+=[[ds!oVvF9/C}'ew38.NOgd{g<B6e-}2:.)4|:l?A=ExAp+LuZ_ ~T$6vLqU5qMt&!v( 2tK1~XkVv|]N );o{-PCFA?1K$R!uj I;t7]P]L~	Mf{rf=g;B33*7m,BxS	{dB88H1TES%VIq,=;Q(%IB6J` $v7C-t-MsUXe0fAuaV`BW4AZG]vb1IF?2-Y:V1rOcm|L+lXUF{49!tV8}#u#b*6I&hgX20b(TjRmH|wEEj`#UF;Um|zZ-ML'61VPELMM=pI{r2S*.[JkoEba:<[5^6xpbvg(sPMVC{NA8GLL7	8y)~R9)k Uk+[_^_N+I3'(+L@*?6-)5#?hKY1{V6#K] X%EGb@x5[]&	]R5,i>Q/zo}*|d_k=k-SG*Ee$kSa2}U,a2.@M6#g]+p3YT6;Ko8:-@w5pz8b y!@9a fKz NJ	!CI#0<{~wSI`/;OZNxVDLS?WIP;Ju!)}K9pHQINancF-|MfhZ9*QpiN_|sF~:R*@/]7QN3G3'pS}$-&EE>5pocq$5SdD)2GGZb5[)hZ __Z)e%;NrF?S:xN54Az8ls(	v6tvP$Rz4sb-T- %;OrFVOY;L~,^N[+(}h[ZV;6Me83/B5.Sco0&c1	Nqb@1KyPqr;CFEzH3cf'>n<nI^[hM.4b4CIT07c>MI	%v|lBD+$%Gq&d	_ $;pYB0y?E[%_cNV(d-O2en>xbOJ>85o>UPj(O%>o@Ba@3&ba@;:+9!)396`0YJ}J%vhb,Q{yn] 	h0IU`#$4,7K=B guez{SaWXdGU!BD(4f;uJ]v 3:(wzM+^N'MoB	8wFlo}aPo_v)ad851t;pA{dl.NaS=bWX3 aekchQiSjc%|hYAh|hsZ$Zp+h.A}!$%ZV$l|/G;}p^4Ic'+7ZemyfiHB69'P&0rF`R[~(7@dC}A{:5|T<8q~o![M#!{_F&hBBL,L_p ^[f8,6 VPc=Z	}L#CDa_QeRddSF l8P)~Rse'+5b99mQ<N?5?&	7DK+Qbgh)#+No9 0,^s- }`|8feQU+,XO/RA&| >()97-1{S)B%lpHn'_W]J	n.AcH!Bq#|JB nGoi+-@G0tQiUI452O|Fk.0-YdzXNIOd}GTXlk`QwQ)SGxw<G 5%^Xfe)N]ND9x:I	(U|+@+TcBg%bDv&:zQX]1}SE&Ad<S(+]9{+s2J)Mo|a8KSt		;y(n1MM}=-0l2iZkJw=i?|33U0/1nS `zK-7y5);J(!2^Nv09e%l')QXQ`YU)^V+c.kRcW[n=$:*~Sh[QxW^YQ4x,nj@Ls :KD8v,)jH3	_U:gMb>wByW9:ZrDJlg+u@60r;D_,'cFW@)hN$>rS1^)_idOJt)tQ]T;4fmVD??3%QA~+ARbgNfS51rP$bX-t$f6Vqc_{09jr#JL4k,{[.E6[E }AAP_6lAH<&Y5Bn>n4#W,mI?zU.Gn[CxBH)kXG{(Vq5]NI|`E4[=fEF=d(UQ8J3-6@0x1sCL#BW%Mm	#60>z<)v*OZJC<12a58~L-es!3iNho-G%n<#Pa.@}SN0nUoHw+{}T=b9Cy!Nbo7Wc~-8'rF#C<Ky[f[JOKJ',z, LVb=+Qq!bU5Yt~[(	VSid,]$s##6BhHgfJh;FOXz_FR<NE8e5 Gu^_-k&rP7	^&IZ1dAO@4>`t=nAB=l<W8QEW7PT3adPv}T$dYL~K1n0q!L4`?GCABi+-h@$)'~-<XD`EUFfH	]bZ@*fHhxCiLo&kHK6%irw,'VNM8%#8dOKB6 wS<QEHAoaJb'2p'VR/rn<//t	VW+XorER7hPe9B8jktL~hX9K<31t`~B^6I468Q)|jABc:8]gzg)&7r'%7A$LE'jOCG^3W*uM${Hk|tV#u!8XL!ZMh]RK[*V0#g)<NysY@&5)320@781$<1md(^+S9M[h.qbi?l,r^u12f?nDx!Rkh~B}Gl739>O+_cY+d9{/+bBEUmcY)H,sa59,UJn#n3'MKLsT}:mm^B&^G?&HUD[aa?5sBvLjD[2w+P`0~UW!W YzsV|W^r]tC3Yp/2FFPx{&^A9{G,Ju;xS/[7 LN={[X2o,^J	P+/>,O1%R	t*1ZTL(~Y$E@2lO`gio8;:t`zb8nK(-&QUvQ,lYOip[HYWi]797>;zrz(Gce4S8aL*@/EXS&x(mX7sD?kxL4Kan/^C%pe{v!3mTd.{lR<P0S/5o`p/KW%VbeuG^pNt%YxO-TIeS;?dh[B*Osbf(;ST)2t|hAui@Ds /@u.Z-tBi!Tr3+JWk.Q^ETC!2Q	dBo@9<rbW?_S=4]h6HtBm*>&!I,L0oFj&Q`[j0//'5`jbu.,4Y{sE{Uny~R^0yN$0Y1BiT(}u+g51Z;{?]dBi?/1bHYt~aS>G,(BJ;2Z!:[4WKPhh6mD?$O&Ee@>/bD)D7)Vr9qo&.B=3C,Mq.1%Ra2}f7!L6_bl0uYyC.AKHobN8YAZMk1/KmqKj{EXVN:/PbS`HR=ftEw	kC1A{t{OyOs=g?xbIH>}(K[Aas:./aBl-Idhy(.FGs#2'|fE-Whn.KP#PIT7^Pqb;)yNXhzXhbFPAj^kHqRYvX5:I/)QRD/g/;G'Mc[H}?#k}aDNH.-m!+r?s(ZaD5Z9<h#(G*7UR-Osi &#7<$s4pnUu~RR{S0nKDe3gCUOr&f_p5J	nwv&PRd;EPwC|FeH3gd2.' )bBrczi%G$#jVBI^!*|Q'Kycf?6D>U]5aIFuAT8-;1lEb4!5rd'8	F?mEuW|_,6E:`+[84^b7-}`*a*8r0ZE5h^e66J]:Yup*Z}Xf)3Qvn#0~GlwYp09Y)02p+L){>.0bfz%`wR1'59n#}~ZHE~tn*V$r)YaHLcueNyv<uXTRWZ*z6CSN7Mwq<@#8Y,|)Ky]|+bN	uGB|@zj*@jSD	U[9C~nT'~> jOY5#m:91>?Kf[fZ-{,>=6^6[n~_],jYH50d+M8/ro<;IX-6PB!g%.]Bz*>dc'K$kI-X'WI[F{~]C|o1>QiJQG`z#F^Z3a5#9F6vh_]5(kY])N9b@fH;*BcP&yFK%Z	<geS]J7Q1De;@lFK<uA<;HHytE+M!(XUQY&dZGw8g&Rm&M]En#	I-][N*;B2@iD.tIw$|+yv67usYyAWWE}7e/I)-Ea,ZR]k1/li,7-`vWS5:o30Z/#]G$[;!d<[@'na^8<HZPNXk0N^9{?I{q^^'Z#CAU&r7g'lNGgv=ZJi<@;#L<%0P*H)RFs7+2?plEdq5m+0:'t0>]e2P$#|.d0EZoF^7a)FJbQ~)0-P9J6[dJQYPx>Q8:857HY{YG*Ss!eV]2cFv	Af[#,#gJ*x*5@Aw&cD=p'1!<YB:H~ya	R2A!-uq5k*b7.}T)Pz.2}5+Ve+f'g$h%Td%fsVn#l-;EEpT&igR7B:?ssZyw`yPPRWX&Rm`2LJ@ -sae=7a>vfb'v	cB%DA,S	-K6;SP62SQC9DDxgVD/|+<H/_ncx{;+ HMYK:S]O]DIL:|H$O|IXm)b9N~IS4#HWr1+)ue_ E?HZ&?'aPa)THLLuz&IlTBY%lHbB(^(pEEu$d	i5&0nhRt)2mVcA,}$T9Kfm6 :#(._Y~+]}CWHh4xYcuT4N0?Z|'DepH19355[||VpFJG{H^jTjH{&y`A.ucU}@'a`|]+zO8JI~i=0,ix$Yr}#O#)[UTcCRL8#$UwuAFiyWCgS%tX'R9%YV|YoaM6sX6bV>6miA<qxpy{?EDj:N=aKVN<Tr3DH$&CB%U?Pyl)(<1<{BFs<U.!wMYzixjP7N`WZ1nwY%lec<p<Q>q5)v<LDyZr2%'niw`7X0X,7dg5/RgIs<$,zzSC,z.Z7sUN._c<h~o7{Bi1HZS9=7@qcoqO<7=&sz,b;w|L*Q[[KD7g#%Em]@^:-	5eQCp~#Ymf	1:VKe/i.YY_J#Dw%@%{Fv9o+YM	zFL<CB9%W`3&NiP+0o)#h6f;s I%O.*RpC#I8_n{HJS	Wex^FG0Gocg@.V;Q)m3j{C<eTScJeUk XBCg-1&{mFYsjAYgTS.Y+ZwlGGY3=Oq[t_gak[1RNw1&EJCLSOOzbYSh.EA2Q4DV(,WXxjFEykG+Me?a4S!_{hU>!c&),	D!,G'95n|U(h'q_RhB<jzBwTatE)uE0(`P'.U4}y;mV@?-Z1on?SV<Rr>%&Q|x1VG:JjJ5lA!TOC<8&Nu)qcqU`:.K5%Yx.<781aO8T|h3d4Eh2qRd av$WU!Cbu[,b1TZ3N2?|s%-0bwQ{/Qh|2wL43YTGFD	@5zE;^*p.t1N~O]Xn$h!Xnd4M@A$	P9Ke(ZI(	e9stC&#x[Tk=+{O-koMHX]o1q(	GAcuqo@@mJSsu[i1;$tS4h@ow?/zO;i^@1T)Sve(r[ZqwQWQAio2R<[	r 7Ilv-(-AzI:AG[VjI]#^(g=mG,9?9%R@6	`-H3RXOj[RL`lHS~#FQ~(d:s|!A->TPBFZhEKz2'3?!9Pg)~w[,OK5`Hz%LUGw[O[J$xc^??~r$sjFG#G#E$Fu'[#TGU$%o!4kQK4S1f==2;-r06_nO&L<J2/ zRCNz6hI^K1@rD_c48.A#}l!-v>G2&gvM*cQyBz{akFxsr	vfER)@de;28ci7L6#V:4HNeTcMi1?@TN3DgBnnNJ=C	/%:@+5DT_7u;lcx@4]V^v(S7A	b@/$z}b5+8;6#zp<b-1pBmbOm}	GbnSN2HG&`:h3kOsU<h6dr!aoG^WZ?2o9~*zX!M-0<XvO<#8'u0`u4u}~{8#?tn!GduC{4]BdgyT+*,G&r0y7FTZkt,b%pLO5gRDjnRu{V#K( =%},c/JY3_Fc;N:cWT.	@_	sgn46,%^%PLd#_$RhJF4FT1h0I)HK]	AtH)C9/f9clA({VNc^|3[@/`%;e@NP=ZPG>W>9&HW]1],@*0;a&6'Xez}o. X6@b+O8!9k^Y5#uRLFuc#eVmfb~R^=LRPY/*@ eyDOX,Ua=F@%%.}N-8Z5x11Fw2vXcnmoN^5H=VLU:O9LmNFA.G3CmZ>.<>txqCGFp=qv2-4Z}$[hN>(g&R;;RX<JLUz;p'A3 7DKN^YQ&LYf~p.6OkFLU?$y`lkh9srQN!H32C;_	(:}&I,k0[oNw|m>OL~e) N;0S%AIIL'.SK}=C?O@SGI3Pi#.co$<?~B,AA>QYtrq5x}>=E}F1Jr5.;O/[M1J^p8db3+ky8[ppq1X?^qX^~hmlQU^ocd||)QBRjD)7KQu.cMhrz?v[!(1k<KPcx/	X-L_!5|?,=e@L	1d<*Es<GD_+wnzFmGb[jA8t'33zt50qZL2'HFdt1/4~*gV?A8348.|f/Ghfz=5*? 5gH>P2a [X~UK]<uf/#9}.zx;KuS&I+>@t!6zyd5`xc5pHWu[|y9Tka6LRyVcjMgybPV6j8HB+L|$r2fy#Z01tSF7fP-h0_sgEpCM[ho7EI*2$]|?cU6ZH/gq2K&*Y#Hc_6wKf:Y?5:IG4DU$CE^J*ZvYqe0e`DYreZN>Nu'z}2`6	>5rW-/QvqAkT<8Xd24i=QA]ZL,/U-`:K+au	F?q3qmEg1V94X12PLFgwqT|sf<LKH@6ZP2bTQ_bqMhc9VC!t(DosGX%N5*F&}t1Gl-9?>s,jB-PsU)Daik_2Qf@VP#L:Jf>C@b+KJS5z$S;wpK:0-{A0wgs>4zPIvGKbIDz]PBdJ%vK	P&-,0d/]x!8oe6T02*i_1BH1Slv.tAS$wI(.5[-|f<?5g($>oy-}0{$4 iRxO%o]boM4@&@f'XpRoO<R5tzx[{EJ?!,OJaM;>6KGwxFm?({g2sFW$V6/VpVEP5>@ZQtNh93Cv*xq09t@eai gqaYM#(1h#54}3}6Ee0]!Q9}@|{dZ+E3;=8/_xB:sN*&t|3w.MjugcfsYJqvO~1KcK(Q I_E(}L7=QiS0D+a&Y'ou 40>lY'l	0nSszdPdETSS8&I&rGs3w`ZEwes}8vTU=~p&YJ90_eHYp&~C8`x7E2JLZ;l	r~I8G@9_DT$f{d,)W5WPD2YS7Qx(2	dSb)D4.|2$,JI?]YU|MnCe2/;_1]RSyE.t?Jd/W@J	/^dnq!VEfm>Y'5nC>v5r]^rbZ >hd1Vok<`XwROM#w'E{%c^&s?O* IcT_sI,00ZJ ?sAv&o3{MGDt--kTsC/~]';EK`. 	,7J:nfu/<>i,$0	,a.>9^;i7cV<N %,zpG*+bN/Z!r|m#4y$rV Th02369fZ9IlgsSuC|oy3:c&(xS^*Sl`U10rvT8j19$,	[)<6$#}7[b20$G,5E?x@NQQA:YGRVH/ruU9qdjf:ypdb-	Z:SHo!/-Nz5X2+rWtJ!NX.S[q{)D4:Y'+.d@$&p	%QTX9meZ$Fl>6?3`J[vx)^rNGx;L*H.{Nx!,Bsg,!|ySXl@^W<63Y02K,*;|;,VrqhP&^JA3X/@8P9X+wyb{&DqHAc	cj+XZ&LDQ2ae(2,/J_#IQM]T0:L}T9?7NcJd=p}KavEKrL$QQv<K+U;BXnP9Bekh-pJQ`NQK2#l}J=)(O^I42O+H]sW]	)es2EQ--!4^=I`LBJP;~V(7@*Y|ZWj!A@J^KT1g3MW<0W)A$_$*AhB3_v2/5Kl2Wv@-GOS3a7z7,I4O4'y/^T8eX0AL2G6=V	J!@DZ01y.WxVIZ/SR~xa,<4u9agn!KIyw3=0q&>`iv&m+w?bUm3h<[MY`M!]};KXT&	@z4C2l<;FwEikTXQj;nVIG.0;P	W`E0$F6GLCT	`fY?=QkF.0kR/#v9K~Sf)vU*=tUo54/WH!S]dH[*H0sslNr?+TB^OD{/&I]	T#cY[-?1cO3ig}SIV?f{C/=Oo?dHJ6WLVPgLq^TP/3q?'VZIDPL6_0OU,%PY uTNPF?$(T58}._uc%BQVZ(5br)vRkJq+(}Qga8`L~ox<a@@:AJ~9N[C7iE-e3,t*9 an7{1}My |>%2E. (-QaXA6bOO(DIS:%U+}O3NZ*cj2!&BEzl:~FI<d!7s^{nV[RRn -M8QSyl.ljoD%Tc/x vY/SF 9zc8GWjv!VJ4>.=|rU8d*Jr1ib%UyW[OYdc!f[)d[}-di3_+}8q-W,10J`XT5*By-TIB8JTS'%N,al:]*4S$,Exn_Pvv?K'eZsG(_4l@Xd&1#VfUhYTH#7	U:IAc#qw;fvK)+!G':T:x*]b_R=h<,b4X7,rjBNUt6AM1M9,*Sf!W&9An$e##-15pEujZ&6vlK_b5wr}7,LNuB#&?*SOB/7]<r+MTrs25VYqD[qzz)R`l(,&;:[})_<^mq^}P;P#/>2KSZV=pD3w}j0!Th6?:>35wymHF&&YA a[sA[$BWus>Yq&-[X7{[V,Q?VwME|f xEi[Q^$rfyH@K=Mq-6'oI9b/ PO>_OuCNVt:[ ;QA_NZo;<]i8CNE~-:-aje-:7;>g:bZ4: mim-_uV#t8^*Gz1cRGw1($S%'eY2G^h(16#nl%e|V v}G#qc	_UQr2alhE6	pVmFC!Z|@=(;$LIzy(v,6ZN96v0$P'c$[zI{7]!g='+8VuXu2PMY:uy]8|*TO7#[(TQiJ05 ><Oe1To)x>](!c)2&OVB*hE c:hK@~]#7%f1g[hvu?_C[`$/Mr4Nlh2Cb	j<wQjwWGE9km6{#V$ZHR'3e#syLkBZ.ZXI4$f5!kyMf>|ET=We1A*b>e&{`'_cBXM/II?BqH?V]?qpds`qi 8o8{U-E&4eTS+Rv'PZ3~LG7!dwq?J<t-/]9M5ro!mj7r>wvQ6e(E111Pl,;JTj{7YkC>2*t$/,`?cV2/|} acS@W&:vH,m?,LMf76G>)xGx60_H'oB>cS:&CVY1)5!JUmP=|F#_)1,(2B*.uEt(dl<o=9/&nP>:dxF	>z?Go.g	_d-Xnw'p4.dxW_(p+?|({@(b+$}CLD&e?@IsK(G^I,X@XI.@rK=mGp@qo@'tZj%)FTT~l=*]E	mAh;25d~.Z1)OO'a&aQ(%N754rKP`L@L{!l!.,B[u{2X%s]pTD80&}F@SvqO./7r[Gb5py$~&49y=49C_6K'M`5!gRoZ)'^(pr*RMIFh&-bgS>^/{OI|$OU#3]yK90+d62Eo3GByE:,bV?XfNQD9ao8U[U4r@*&ASHjt]5S2,6c}+>7|#b?HvyvL<<*w6}a('PFGIIOha@^2latv!N	U(sUuP*U<d;~Bs*klYg0U1c+W*dJLLGKER6?C_`^2)%,m^tp-U9FBjWB/Il S7]1w%SCqAT97 ]q*e4n.TbQvD_47vV,UY{<:]%/E+rCZc6)/.B.!s&);6OBv 73Ha3O>,QTssh5$4hZ8ER;_}?>L1&oR>C]OXE?k2~mf,{N>K;&;<15+.iOa^^%HQY|-EUP`AeXDYcRSPo4F$>F=or%yY]lwnrF#b^A(9djR=eaD ,'Um9LiT2WyTHc_^LVh4_!SVQ'yqonA^)!Xe ofe|r%	y.Ze_i,cEcM`d,;B^r8Sktb]<!(+.2 J+W4OIBxoaJK|;fcS]ngVu1`VWO@`g=[r+R:K'(WH>@Cc2F#+bU(ETl! !FwItDrk	_`O1/y+)@XX%P#b0z	v2k=)d^FW?;}>7tu)yDTbA}z9Yxm/)fVYBBtNSoxQQDf],m5Zfy._&S!YC-v%I:VdszS)Rg?t J#w,] 	N~|H}GrOP9C!E@bL9V]2ms#4/su'|^c$o< Q-G#>25#tN6Qm`+2Zp-Wnb%mF-XL BgqKSefype:Sc6qa sKMS=!KG jg9$ad&~t(!GPdK?e#ht- n,P}`9>.uXMIOBx5|O!5F<DSXz%b]K~<XIBi|-($P'pC<02AfnLnRy,FQIiq[bIn@=sPnG](S^|Lc7Xhv ]xw;uWYi>02V4S7g%Ir1Ugc%!c6qEu7%J`jCyfZ;srD/=7b*!UMU`@5cycly$v$/SP4	nK^hZ b$Y^$ >u[bF/hqukvG5Z/;fDl<y,jcpf-Dm6?e:A7G#5(<i>gx36lhE}F:X50$}F-AV~3Y&9YB%~q-1~6#S$ Nqzgz}(7Egw	HOp+vw/y*.]1MF2hm2]*vlW}9E~Gog4zJ{Hi= a5zs@ODK*nt,P0H	JW~c=XjE,.	/(!>%KQP$Wbc?i0(Cs		eQ&G6V<2.J*Ec>uJQQiV	F]kyD 	dMRRa^<BO+	}'Hm$co?aUe=D+?R*:!U:fYa|iGNu8v%. ?Q{<V}qyQ~EB:}{3Lf<+F'}FQCb<.;eyLn{rW	STGoT)AQl	en7;NmY*Y7:FN2uES;9~HVox+D$4{YBV8CEZ.|&hseZNx@+#n`H$/ #t0%	a!GOTq)t<*dYpKs]xn2^#`6,`A~,!) 2<B2?()KmPJ):^mSQpg0+|RLB(N{}A'{L@#&iB>q*5ZkH d<tN@W%//cs )mDn:Z2-B6`V{#Kc$:O.$y&/Z6nr`RF7T?@%M!l`[?rbb_p6ZJ=D.Tt%?},|]QvfB CO]?1q4$5)DowFwU{y/K3%.yQbU|taNq		OYywBvW,H:[X AL*%W`|*`KLq9ELE	#LCn5Vn_$u253MWbh$Z+0Yo,(x@Z:?zo`c(qX>Rt8TnizM'I{S]<PCpJ'yI/052G%[$pQ[KxmsY?/;2(lN4A&020KA|	wG0fcM/y)l	]>-j)_-GF-M#=G#afZ[R-jt~T)(c7o!n)xm!$3^y:k6_a(DCJbv:@FJR~=7mQt#!?.d@~(LU4ODns)IlC;P&<(kx?_(Q>eSDX|{7s6YCt]D3`6[!Z`QCp={KDA	*gC:xz6UdfigB7a{R$Paj%+$rwJuJJY3=wou9N{F'Lus`v6ZN,`Ma?gqIP~gzrj r/yvc,+7 ;N7k<5P{5d`?9ksdLqo(h`4K5NQN:6BEA8%4G`3	@!|n%Q[i='py:h!6ww,V#qn(b8$,Xuf*AGiy=#L[]50ihO=+M'`vW+}9F1UxAk>nE%axi*-2; 5)YD#V(F.Y/V$@eROTvq~UD(XFV>CFCH^^|[`jD{`{)U_wLiZe9ZN	;$i	g?wYG,W^s6/pZ;YR'a[kYl7DKTd)'EqlUr^S:#dSjX-~DN>;3>8zdXG[>QtUA-&-{1|V?Dy,?^;S?]g!,Ezt1ZhmOG<-D5KAc>Z{T%3eL1!@CPGclK4TLj#i+{h}>RZ>bIxSsLrC<A_v<H!&YA<'ci5gDG2dx/i_rb;`+VVmI)X6~.d. #I<^r<Z#&QX2xR$s@C?+]+42Ck!oRbnTjXB?mmE ^?Mn,gx,Nwk=pB1A5	0q4Xf]Fv)5h(u@+Z M>]d)TH`6WeOqwDJy3PEk[SK=W@y*;-XkDNbILXGbi<a{NYfu<45'G#UE]icU-`B3D$(sfP*aYc! ]*yz B)$OezS3#BC	tHkAv@aIOV4)I{	Q9k%+Ad#Cd]XIeFKN3&wN8~S9F4a6L@bLck)G`WhSAl3Vk, GTe)%c)LZ';nVZ}[	$b.h]C7y.eG2ONf,RW3U&{*-T-]#dAqVR(Z`$p>y37cnl9fMAMzhaTkWW-P_a2#GxrK]!QA,]G[X4@8/PQsnml@b]Oy(A<6i;]ygZH!M]VJ7G#G&D1~S	b1Gb_y	9zY{[>KJo0/$i(	*f`@mv/9p-NA=),fF4P>Zh+dxZQQO;(_OVCERLd~W0]J&$*_AUAw_[=yY<ALb|tlb }ncI;t6n]lMEM|TF	lZ#}rfvXqXVSx(OUv0:E2g|V'r{8d1(sw@J6TGe;onN6)`d2&V6a?ltAsX^u}4j4	aRl>alap4;l{o=[[<@%17[/`MO'_(>4Vm`22!h?(Mt_=@={k=2*p9nTC3IO@#3dS4;H1m&]2#'@-75_Wy#P`6!>kW135CA;Z<	4XCB*tDOL)O`g+,GM 'cG]cN@gM&fW=).vX)N>WIF' Tr[vaD2!VpucY` qY:%tXE=qGMz5xHcopT?w))#(ILE.hQPLUi%p8H(U?2V)AZ`J;?LAO0V00b!l:J9Agzp=J?imYn/XyKW#nBh:*Slv_0d.@Bg]*V{B[j%SKG0HsF2vFm=p_qS<1l3x8!E`x*]	66MK*a;	oR4=Oc$	@? O_TU2 o1B;:74&WK{tCC&I{,$=)#N*~T<27	.cMrH+5dtN|WRhJ7 }N+';'t/?n&z{H	];:#2.dp[IV`BzyH:-d*OBnP3m|'Aq^uuc[KF?(SL1qA>$`>?[3M.iAD6xM3aCbf'Sa}(Bz[l6 }V!Kr4-nBj,VLFtypf)G%vN	8D2Zf3US>2hut:rmRKd.MktKlS67Kt:8P:pyEfB;mx7k8$_D({kGeM7{Do1K[Y HDE~@J@tpq=X`T`+jPbs_`@%CPY^-0`p P9c	uzbe| YfK^]$#'&ZlK2Y%}V$VO7qIkJC')?BR7d:#3c+!H4<[O[B	m@P#t!^PZDT<UDeWuhHCtv&xxD|f,}_)s=F(ey9^. &ItBc:O1}C}7:^2dIlS[HJg8LyuHL7mvLT4me_NXi <#O*Tb)ALb#V~5HP>+7K*:>`M2H	l!mP{LMpun,`<-~pbbvOm'pnQ;TJvuB}Os|W{+|&Lp1	f(^G+ar;ABX 4G]rG|/sb'D2MgP`(T'FKOL/AP{e#<Sj,q	]>!C$jAN<UCn;Cf&XfZ`n~*e((:zCt:-J^v}vQPOkF8RFz}/QxYN-t!Y1xe.;q= l5;}z?9t4eLGM@zVY9-E`PAbaDfnP{4C<gOE^/D! hvL*ILNM&h3aoD_h6*$hxYmP'9	tfYPuC#pO9L6LdxP;CR_BC*PyY|W@UIxu3KoqmV1~;a l4t=G%%WQOjlB`J:w	XWh&2Z3v3NO*GaDod*(bQ`-Qjen@><9l!VjhM(X+|a=:C:w=--OeR$Z+%(,%/-d;+]nPA/N0OnYid{Oh3g-MN:vc~brD.Y(8e8g4Il`3rufe`3;zlp$H{$e9TXdTUO0~gey.%Y|Q jAu(#fIN!O'}P:ZTwpXrq;t 9AP%Ku|X`P15m	?!N`+pnG7#(4v@70!sB6=^1*BE3BEXZrqoC;EW5X$08=n7rZjVp{m|QY=VPe$sqpEYsA#dCb(RzKlHFVG9#}&.:_[$4!,0!1B[K]GP?5)|KH!JFHlG9:=q'!/7}S$8 gRXXu<$EP vr^`)%1[WD  y9F@!rx,);L%Z`m^HX?2]TUJ=%[cW.{c>p}+cKP40=Y|3*dz#M	p)#)2-|N<YX	nHNVlO :;J:XX'{0Mh$oxi%^#EVJ0OmKW%&EC<Z3J'JRuEcX]*`+^	&T2F WgiC^l<V)-:^Z6!Xg()vZEE*:jz@8JeOnbGr$GBx| }L?jN2Pv+Azh5nYDB}+)HFhaR0<VSjII!f$RC2rscBmcxb+=`0J$@C`_SFHZ~Fs8wcM>p)18U(Z(,> jL7Q|J?o-cBsHzmRqQ$i2m>*G'J@.#UKc4>	RoH![,6kw|92G*UO.&x~VjU9;;/FI>/' -{L.sgaS9l@!RE~REY9!,oBT%D{'zWL`H8Vj>r'e{ q]n=InT.8SSNQ>0L]mw=AmI2^c=vE$$!'Ba*CEm+&izVc42|i{&{HVwIP2=7kO2U-.3%LPC%'hxF)4	C `},Xi,Gh	;EH :.YBZsjwa**7h	`suys_$Ep-b/z0#>_(4bp7J9~p'|<EMIpVUgSw:ntMQ7F/(~IrE>V})$Fl4%J*q2D(E(ljJY>aR v9tZ7.d0*A#xo4,:REVv=;.9$Pe(wT'RG*6Oo<$D4bWtjoS a!V^@K&2CL;iwv.t2E JO..CU3B%+(~/:Q4F%K*+FT^Eh CGb11h$/'bgWZ;~zjW&K$bH3nC|AMB2x W}(:6eJ/`ubQed$Ev+@0okYBLv  L^]v.Z3T	%	t<~-rTi%3+_]e5# ozd<Mn+4gN(|uk;NcF^;Ct5Mqn4edDM%e2,DC2 4z`]P8?DRfOH<_^x	LUXxu8D}4LcDAa`}2O{)_ILb.o%JVTM4C,1-a0DQW*Er#2~P2MG~RZ	f`%inv?!U(]GU*3ON#L;kJOOhPd?Iu7KD4by;Y;Woye]>6%un`X tI!lG)h qGHF@nPhR@6;fjp9qIVMI_3?`Vn&n8a$Wg+py'%	TZ-$y/Y]5v_h!SYa4Yg[8LwL~al'$LAFhqI(q=];:7&0(ZhY`DW^HYPCg*;?Y$-#S!mrau5u8-)Qr!APA>G0`%'pi rGr_>t}T:Ta9#ca<8(%nL~c9p7gud:5B0f<EMjyRx:+kJV0PkU#qw>i_RQ/W*Wyq?-mUg#W*!4|*2Z-VS{zNCNr{xyV+<HyL9D]7~ljkN.mLs{BE/ZrG3KfF^2F:u<eFKk0tt$?|Qd*b[dsbO)C%FKa-31,,6wwdra,<7~.?IL?<1)Q7<E$FyRn[5}!$N(E2C->tLnJ+yUZFTK~KA:.C!BTFW3'%6I?h<bx 4kRV2 zzw_vn!I/{gtfbA5mmTG*N'0mO	O	Sj6LJ3!u;NF#wdcDi!]w%%2ec8-{4QCGueD6Uc+xN;_TASpGL?PoY@.y$<T$dbDM&.Yc/webFGe)<AI@RB<Et8.qT9#x l|%lzo>l$:#Hw@[LB'EcX$C2uEUk*r`oo'Z5P8Xqj#b<`j,uLvezv@+pnF0.}[ma2u2_(~SV'5AP>^{+{i?_+VVfK0?{[QM_3c{2dN |R8>Cj]_=`;*IXMV3.&Mw6?y7.lL=4LXrTn-phFel	$%//@pXEHlX^cSpmt&}5MG6,*SCNO,mN2(_PXN(-L-3uy^IE?IyH%=eD4__.=&$M#LPV!JnZ_	9HG$%W5q_l6u#8bK;%Xr>+E(@>vj0g>ZcO&(*$a$!>d3=Yr:i.|A{,h0;5Hl3p|yoD3z__N6Z#W[<B	e,-K~u.,M_/E@rWsx>jDwX+:]D:rnNM$P8=1K%I)y+~5H@ kAC;7%7+_`dE-GVvK|L&,{F9 JY*_ZUljFisy$</ _Rx1DN%d@>,xnib+7U_fL67HvCa+PJlZ_'0O	XgM/?>9lDr4:3|P7EOq4fA=cTY b.LyNp#| z:y/Uxfy/A*>MdT#l{=,UlJ5[lJ%01!d(|9CyF9Z*~F'~Y?uLUJ@6D6C Oc7/;!D6-mUlF> -/]syfZCOrv1)kJQl0%ca<>_5T%w	@]X|)m;AVHIrY3?NZY{sG+b3-U(Qz6=v6Q8z[z _J	;{6.W]Q.D9C>qC7ptffY4y>L8&aZDb:'*kKZ`(F^$?^f2X,A/U%V[dy/rbJ<tEKG:2/O: 	}PtOaM;^B$+Cv l	,!XqbW'f~ar?-jr#.fBPp,?2x,~:!kBJ#rKQd_wg}I3S$2i&+uE	coAd o' h$j7U2v/^+;(JTV&A^#<xa|]B7rEOUPe lhK#n_9	!C>w$FoG3' y~gAFa&cK?#dbwmK/|l;8JO.b#E(0a7d@JU+@Q1ycGr<F!*<D^tQo(G*Y;x7`<0wR[_#G$<{gl^(.I&Z{9*O9W}5t)[+V2AzDD8**<!)-!7Q/.|G<JLG=XnZs++k:'	EUh{R<vkq0O+:GN )91wG#0xp|_ IuC(^N&^jngMTWU/lC)u>i.8MiR3s#yD$3HkB!0-w8S&d3x(hDF@Q0;tx9/*g-G5'0k[#p<m.,MR',(hJf4Aemf8&@24Prj`'UtrA[}G#0q[H(1Xhff4{SZs&q!$Zp#'9TCmylt7dU)^0{*5r^;bAh}@>KTktgJA{0z$-W:[',^n^Y%Z}jLVeP4M'h@~Lx<LpRAmJNwR<xOlP/YE#l_Zi{=u0yl9?3&O M`Q!ACA}!T#9/[SH2Q,x$aEE3:0KxNq.-b~=b-(aSw>4#MCUEzN?;U%3*UR^J]m0(5o ziX<Gil0<C4&:6FWp=n'Bz`@	Zb=|bzH{ 9Ryr6. 1H>)|f'Ht$UrUs&+wb}z4P5D@J*T0`a2a`n7y~PQj-wuB6vZlQ,3a{S7L?7NT(0Ha1	p&h1HYG?][Ha1_.M0fnl6KIRuVc7yT[Q|9>wE'xc-8MN,:B$5(0T^	(0F/|6Z(c+x^	r.;`tS1Y(*4`dEQ!;1?To!BA8bMc_m]-cp~v:UUW57	%+]vn~jp	TGb	yO{|K!;yaBThRR,/ND#am!pH#H'>AN%Bua{5V@3iQO-YsI8KxV`gq~,'Am)~AgnAUX?S o:f8UVU+JG;^v|V-WcGG >i	[$S31}X/TZa`X'];GR[h2]X,asb[mggByj0{/aVnGs)3'3/X2	2#ug:*tqru	?- sNhqrD#-<T^.T(QcIrYdepuK2O~s P.([^q,Y	BUzmy|P=Q@YEid!D02_.}9P7KeJ}7ynKO> lcmT+Ne6G.L}s{C5'vOQROfszW?2<j)7*&$E$'(n4.Q^Oq'2	PwnYcC%)0QM31/IBb|@I.HHY3I]%j2lB&	x+pkd|7m4?Kx7T(gdlr+Nm8tJ8Gd+_5cLMeNOBL4zc]7p<7to&CBCo8:Z5~}GQ[Rc(dvsSjc-~>V~|tZ[6L{9<B)NUPeCU7Hk;78y%c0sh_ar@Xr]%n(_4dETP{'CN;&1LZ>#}Jz|lU.vcO9X3{>sIEUr#.];Wp.]$00DZ( BN6&><oT<b@o$	=%N<&^%y|R50FP8BIU]mWs;k6Va(#&SmiI!=cu[$VV/O'2-P!^!kmV5A!c'+*e; zZ|u`<'@FQ%2D|xLA].|eL$MhXQD<Tv|c>do}]d.I;*gf)/{P`jV3/]c?M{8xh0bh3a*)F=IRJq&YnJ<	kI-2WE}6vJ/<gYZctIhVw'sw	EIfzx2-w@?V#	BV**'wX&l#[j?/D&'_mH_bZOd.LC8so(d~=#?]P@z%EGRg3##GHyPkk@[[Mn :EkK+ H;;>yJk#H?6=q{zG9.U-KX[cf^'[H.Z47[^omwN4C$CMZ!3lDsM+:?PW~v+8P(%~N0~l;G$@XPv|*J3v~`]?H5R5x!^W	4~}P1S1z/rI%JT[t2$K>_f?6	0584S%^wGDd)V=71@W(e.h0^]yBZ	v#mj]l?,1}i(aA_(o5RRr|@56CERLl%]`wb_KAtG-s??#W>(f8hHAD oK1gw`0:lUH|Z~^+A1gY/	gdPzny9_(Jesi]7HKLbCYWq?%:@gkkml-#|ivL<*M:^#Y+cgUQD,7	YzhGnAqoB/PY*7AwP%JWr5[+	h)_=qn-2IY6[U8=WTf  oJp!3RXN^Fm}R78m*E1<	gVaP{)Q=Q3KB*i#zx*]*q]xgF'VS8H[ a9KhAJ3su,c!)MkI^!H.36h[L#Y B>0=?_7e8Lc?8 V=p.,,T;),ei'.Pt9~_d{c 1iEqa{?C	/.2GKH{F@24{{~_ZJ>QxzU2FKN0Zl,& n&-RGSIWt1)TB6P	hK66fNZ*T.vVI3Xa's|Y5WHO-=h^/*=PY@WDe0[=<0r|}^7lR<ODMD3B1<]v4$ZOJI$syEF[Xk%.+b`'OZO)+EXB6B	._DF$1r!nK%29zxOA3uN>hTlCWv)9!91]e&*IyENm*gA<(4I0^^=eg2ECy@*0WNmx,a;:<> yM?sQhX6e,l,0m|LB#fToN>bP*iE#|}&G.-,s%fC&2yV@l HhzG_YN~N+u';+k$g9vs:PS'7ww.D7 )9-?G+Gt,Nc7;S|L:DKxHd)'/{Idcu^TOKW@Qpj%r5}pW_4tr+yOlbB u!THQ}i$2 a.r!CR+#A@,vH*2#.Fn#FBI	ehV1UO>HpAT`L!I(#$D]PM1YoI..pN?}KmgI&zd}4eJI3,1pmc.;FtL^`H+=x0cBvMC|lD|qP:G}'i(p,KDHqo^gir~V#a~cu]9,2b`^I`P57N+3Z$^E|z5//'f3z/$'l20c~a=C}@K,{A^Nle@7|NI&;,iLesV8*5(j@E]^>LK<X;2prWKQqg4XSaj:cwVce%hy]hy3&aP`cL/MTy_i?J]$U%vT2O:w5iHN-O|&cN(Bp_v18<~D6[i8_[B%`E^*sByPS}b Q}K28h:LcG	OQY+R9}]5;uS0@e+/nv>W:G?+I;cL#yzX~ct+Y%CZ{38KC'hDZKOGT2Oj]dl/[CQ=41sqB|bPK;{3OcRe7$B/42yww'T{4>7dm0I:n+QrG>#T9:J&=,>']~S*I6n]qbxq*^ewIP+,$:SpoQ$Rc:V.cqvTN`c7+VTI[tjJWsor]#A:4I;Q0Gz:%?}14lZ@LPGtGNLCL%ju6Ok7c-pNYY?Ov<09Cw	f$:.=>Klc30u?-r1fM$CmnPL0)f;>}[Aj; y#SEq#e>w5D,<;mO1z{/E_Y@Xk-kom /%&XAs=$6qn=_mv;$&L!;bRKSv+-dDa4cf)-$jDz.*k8tZ6/SqvOX?cLN}_EKY(	X;dr8|uVnReZGR7f*hF |IMM=b,Y)Z];c6U7OFUT8T#hq4&6w:~WYnIbeXLWPrjBa&?j9K&JRa#/Jc%_4BAb	qv]'8oM%zU:V<~T2~_=[KP`eXqhI{^aer!s	n|$[4k#Y'Hzr?SPu0P}HB]N{5iv%8UOOJB]7I/(Eo(.o6D+)gu=e3*=)814!F8'c<['v{j}Do0mo.5B:f<1x*Dg^|sW5>EM:a:?4PHTSG-zb1Y9Yg{JIFJhm2<CUYb*WFhDFQ%DtT(G7J?b65p0/	h	FYfu+Hj$X*ybIm;Qe>	}iZKRAbZ o^@b>*l	YMc&/sc:1IX3i=ILk#^KL}^^2ql*!SVmB&be1q=FpnmP<j$[kq?Yj+B]M@75SWY	Dcd1dRQH|$Q{	x~!Xalw%0g:^C|nf-e#(4#d6bHlo^Z@0-We0Dxa=seg/+&B+PK	,_<-E1Kwdj;BM&LP29hCrI{!q 2:O7;T1d=^5m|<QIUA]rd*0>FSOLT|/S(ebL3bT2]<,vx!Dx'Y#sHG+t0*R1zc*G.I.S>NALz mezDd@blt)*EX>Ej/ Zb:)R	y!3M+>}nI=4N8qX-<]+g2tCH3s[a$#`jd:e[^<a3Y^urk'J1. hc0&@G%x$)8>]I{#].PLSe?b6 Pse=8AgX`;U$2'#JEB51PE.&8YR	4^B]a0iBw8.b-$G=pe~gR]r%U26{fwzBBl)=0q*]wLa4O6bGE*~WOchaBJ%pPJxn?<j%$sDPo@.?@T7-,.|<(]`Xz^fjoq@hcS TRKKJK2-r1z3[|)ceo`2!k;yW4q7Xz?#uKO.1]muhJ:WS^CGsx^T0M.-EB<TJxtd=zHEx+dXz`?#!]6{<AdB{C|P$h/D4=O93}4i8Fr(2]p10--*,}>[fGfryAS$1oLDH8[j/^Ij<W( K}XbK2	sd,a,?i?v(,]o#[>NJbvqvWwl7wAhszDD(8+`t!1H: '&kV*CvIoyS]MLG:Iv.YuC_!,m3g3F{ja]$5!C37J6ZxX2B0N Y7z2gDdC*pD.B<1Daf<^*ZE:'2?)yk`ssWd0UJ=U52iy[X~n/h;-A<yZ6?I79)qMQ<6H$d.kwSt]hAfN@Cex2/u?9?Z{[wh}p[4<]H+{W&Q>zg[	| s$Ce^<b?A8>*h 7 sDgFIvInboUE_R?!./v0fOf~j#mBlY<='$vxr3A'~<4h(,&}^,	850D56t[kb(;7Z|8fY$ZGK=xUE![[_(jwh|dF<n^eXvBos4U3vTkVC{o@m1AJ;!06:Ki&u4HV9bd8w(L<1$y A:ao]Kk$,u*-)FwYR'gjhqn`NaP>XsRr:o8EJJ&.n3Ok,K`FD/Ek2SG@c-]Yo1b^Z_y_hNtR&?50US +y1S(9#IlnT06DPy v6`)%F`k,h_(mD[wO	;&6Xv?A8bn_R7&%H^W)81:{c+'sd$a'4I`39N~k%>5*aw!4EB@p$-mD$%(3_	 (hS6]>*6'Ry`VLe_!U+b9O}[FGa'~BSW(P3GxXt	@&	i2k,!rYBP+PWQ7xxpsS<Kg{FmRA0'l#~x:hNS:HnTY[>7uf4p,;UD>YaxD.E&~j^`lmRLg^|FYX_#+Ky('Quc4Of*8{{YR9U0tV_@rW%N	uFZzu)RQ(K{bP.Rr<J/S	=RD{!lmy/!$S4y&@T51A`LvAn-q6pG/a$!(/Vmek <#?%03c%[?~rquDFP~X@<%qtq6P]8ge>TP&CUR}omifGRe48Orm~	8SqDP<WR2<B|?/a<&z]aq{+dkI_9J`:f%d8@)	.9iCH%_CT,)9L'JsS9(k[wZe=k?Gs #_Hv6/)69,bKGvETFl|s)w&A(}z}N!]N4#X`O~f$1)<@V6nI->?=K4l]w*;1e&2<E?-kdbHeD~8	Xc([06oV^CS9i)ZxYg1E6y=h &C?L]]KJD~#nMNgEUU3c2+=WFd7pOBeQFhb$2}	$PioX,R6}c0^Krt?Oic,*1Qv_worN i^*Nuv&Zca#>b+rdl4,!>Wh#D?i;%HL5lLkj8}x, c	/8-l>*T>|vrZtdLXz0g>1^/`|<d>#~rc#-HJh&E8ERtR'3:exd6[>kL~7$u)e 3IwAK^xI23rG1Sg&cpV(#v!ET~ZTI B(XcW;f)Ca/1pF@EfD)E2Y`?aEsu?ra2~+@r@=x90E@xR`f6nUD^ l<RKWvu5%,h=+|V@R06DA5rK)mbWN+1,f$.kZF(Rj:-B/	4]aac6Y^Q?93^*qC%a{=R>/Xa$eEV_JD`yac@&i-m(mBG8G_2uCX71Z;+B1Y=<_.g*o1iC$J:Nb[m^#NJZ;tgh(d5DZ# wjK1k/	}H4Ab?S1&14vIL4!Vd^w{Exxwuld5+c=v_]pX5a_dSSpKn[?gj,8DLUz+L5=h#PBxB/2K'iBWr~A.L~TSvWXX&gx@T1.s,$1TM#W)c&|xmrT%O(L?0=8Xk9M|VkA8Sxs4x	EqAZ/!BtezM@Mq  I6pnzs>Pf~ymEEBc!T|,%vio0*'hIeAy>Kd_7-A>mbQD5.NP	&<bfE#zD23bGMd:RB+*Xv#sdiKCF!:1(c>C'-nxBQVcs.He8?`6S8?T+K>wB`e$HqN`1ZZi6N?IG	azcU)|theWCDSyFwk%M?~^XC4yo%[}aKqtS	H E>9XmILkO~<E(4&`)CQb(lA`9>|2S2i&O0#av#|aK#hob=%tH/?X?0n:V_pq}{4iNeuXH[	GhW8Cr/xc6|C6Ty7Wn>wDN$6o:J	!y|V~rJ0-hKX(aLT.FNT!}_PE9b~-_]mFtbd8_7Y	@A02MZr50A/@t0=&dHA<Ws3C,[9W+3wA>e{WIBVCSu)jLHCj ?DkM:?e!t/|8	L1U>T^P#>69qWeH}gSK6tlk7,[Mh=;?D]UGB>gAmu~:`4->#Jj%j~IlFNpJ?,@.Z4DuL Hsiz$BWK|KD&:EC	y.?'[!E{u|%#j`'zobX}8xHYf)1	edBt<Y-UJm$!Koj`b{f:<	nci[YY[(Vp'SEb7(,Mt)#.<g0yC==E=znW`5i7i:i/Q'rqePRxRMP^DUJ%abxFAWDRUO.J$OV#?Xb1br/7!lx|DX6dYqXA	f@CYn?xeO/)2wxU1>fX3oGk1[	jpNSX@5;Y*ps?s,SC=vV'bYw3&&WE.ZM}ZPA-eN&(%:mQCaYyS?Kt~b_Nw[h>7p[rs/|sC5;vuDq4.g,z%5lX9(`DT+z	vXc{~/O_,&~VFq(9eq=VSkkO]Au7pU+3Q0,^P@bW}@1H0t	#tOJ3OX/_UOKx.a{*um8Ir!2T$$|6KAz^6yUDra#NX_!GQ?a~hr(d^=F'H ;fF[,:`Gn:':37j>KE^hF6p; :IQV*ZcJ1S@ZaN;(JS::>];3M.7Cb	b'H1,Mw.9mlz	Uz__WJ8fkZG:-vvC8Z~BE4_k0&Zu-EIG6PjUBK:C~]A^|~Ht!{yEZ7x0n*/IK+.7%_P%*D/H8.F@.F<~?u4ykO3Qh`ni[^pWcY@nS9l8YF6S^IJtRaK!j-of<g)<gPK;!y@P9cSsz@`zQ1#5(,]ir{?)BAX!YckE%lrmBE8?H7XB8z+=>l2SZ*? )c-BKPIHMXA N:Szg?*6]eC3]cv1:/qXaf`-W}l#D[))MZ!c#>m{h4r~8LAQs@SA;5F(/Er>WIJvW5iJD<cGcbpESE_(lf</PX[DMIx 5]^c4BXQ_EX4W9:Un@/W%T<jJj?yL%c?%pHYS_ ;)o2:Zh4MC#+w2gh	f4wP	`1J3V7r3ukG/fIlJL` K~0]RVoCx0Y[db]UgW-JMWn?r_jYgq}[7),&:)D<m61zx[EPFE]&uLo1I!E3>=16)*8JE@JPw$hOiWJ9`}Wj_9Lkz'^&;9j_|J56WKX>#$%%!#(Ie6?3F.#d^<pZ Xi()pFqd;~BMWgDr!;}+DdKtY&t%	zNS]uc	H_#Nn85'Yplxzi*qn]7TMYW5Z|Z3|X]oeuO)C$)Flr4vSTyZrJ@N,4qe'Dk%JUpT)Y,`bqw{IL*iJ,b+i($lM<7u{db7`r+dkZ0[->aODX%&)z!!WIBdr?*:EB):cAR2EjISQjTBra`Cu|g7oxHgLTgyw:Wc8t+B/`F!7.|i!l;&klqk.>czoOAszQ</V#<;wNd**< |3M)GH?=YPhcc59v67k:j^u*8xLSDv|a!@{'ra8%vN!ycC^8Q!.{v1#`%f>XaZI=cs#%U{C@N;t~Fo_?#w#)mafxQLL(B&dP)hPp4u)F<QX3X&HKH^dx>.Z(&teyckA7f=~LYgyuI#&7?lwgnNDCWl+ME(C,N3nh	Q`*Fq3b_4,F~X@LYAmqL`bBo7hO+=='7qg^AcDkVDjG<*#!EC-H(W*jM@YuJza{}fN>Ps#!K%c_0;B=*N/|}NCsNVQ8B?pV>n&`REh(N/Bjp>m2(R@=6c<j@&-`uJ,E:5J`<W8:.{iZS8lbT7':.+_Aat	M,3,0mP@CGH%#X%N-sCV<BT~a;pz,@;aDR0]6UP'1RC7<MC;NNCxD/tkK_eq0%rod.QsFA056hAB%*N2H]U-+IQ$4@F'<CaL?OQPOqQ<}ipEToP9IV1!X{-i=lN^)t;Dqd/}TLo'V)d>Qcrl@Zif[)-*ygy L5v]On]a^MS^SNl.*VQ;VwM&pQvqx:aX5:IU@W fjl~C5Ex?s5!lSvP1E(.bga'Cf?5;h&RYFI]$CT-es!)V;HCJs/io$<(V,Xp{M/A.<:w	:~d|/&Y+a8;@s*>k_WbH`6Z2NE.|(VXAR++xO`(g=Jq8^8J`QW^Pas@68lciK^Nd,{5)0BK0[V&qM9L5g k*}=`o;_fDS:3Z@1,*2aw=!Lps+UP|vs9 ~CMgKQlU%-T&CTy+]'M{|&3Chj{S9JHdg&*-qV!*Zx4x3=%8YoIDygEA/E3t@R]8>@c,CGqQ]/bR#RG>%p!_k3'7 f-5+	hR!UC[J3xDLVD*Q/81I;@Pt8K@.VNuZ#U^=DB+Y~+8/{a/WrZMR91LN/'9iz$hL,:zc}y8<5H}snJR;<zgM[jHK$OZLR73uFQ0;!+PV*~KS2fiSiD?f3qPo-.)yCh4v#5;czXuN,@;%^{b$HhN/{rl#|2	IwtyS9p]{^G}f#zw_V4eXqoz0K!VI-m5g?z-t!RQB $5mzA Dxpz:.sbz!,JWE}D[/9,!D2?(ybU{ZaZ'fD`%D!Il<8R,+~XEnKrl~t R#K5gx(Y_t8T;%Ap(!fwP!FHw9??QGB.`'-Y4Sk=hNh8WQUeFb.7]%~|xJ@o	}#&e03w;&}z#MTC1X;e^C	nRO4V?<>>3(uM,`.`@)S-#;/){%{JFXMVA~vTk,?gSs&JR)CuPu~Q1&Y>+)Ddtc33jZ	e*rXUm	Z><=JH>6M=2c{v4q$;5 h[[Q3hU-RfF%N4Rh N-Ga-_bLt{hErTE,.PK}..qp7)fl'_E.|y[40( -_{SA&V&Zn|ghU0v5!d0G}OLR-$%d9HkUv[KV!-ZdQoIu=z/,B{MX2Z]-;NpVRBg>TH-.[@*HkZH=Q~5J0jm'+'/jdPRjF|''5R{Aij@XBY.(Y||zCcSUOEG#C.|61wELABS (z;28#4<6X1>u(V4fIVP>LEM]:'!(?J7lah:Sm0BA;xHUkK}]fW<!I q`s~W[T}dKi<`J>R{TgadN/X8	yTotUYk_-}-F0q2EB!8Hb5XzI]uZ9Ia.:8j/R40Im7M IWv?UV*q>f<9mIIoZG?;XE1U:y|>!;Qbf]6:sqCEW$&SdHT0~L	y	M;E5G:RB07#awZ&:@bc!G<K9QS1Sf/ZXgX';KtaTN`bYWudIP.|^X7+M@,(j-{@LKj+*AY1XB'HM))6Ds@M?U$*t)G>?~4i_/8/gZw:%N	y t`L@0HB(*9-x+!)Z[q*Y>>4Jn$,+2[LgJ	];y*(g;7uT49+?v 5^Zw^B*2~!wS$U6H!;7~/<-`}a|/b:n+9WA+-/&&-g8K28F+G1	FU*pzr^Hd-[4i83&_E]g=z4=)hh:<%;	GH,(QP'I(]]wzYH_6Y`rM]2es`D0Y SEhz2,D_pre1BNHPn.BK}49Xvx_;!HX!cW |4kj0V+Ib0h+dTUq6,IOA?Q^xx.wqIm$,S	}ar|C_gXcol)	renK[Hu^b(RbLI[qQFd6|Fqy+JUrgXN't3<4*n!e~	=i9|x$uMFXB9z!P4f|gTRZ(/&w9?wP4:'UqnlfWHVZ?#/i3U>.;`pOV%ZnJH9hT?XAKn/y(B GMkq$v=.4g2Iidxy=P_Ev?7?7}G5#`kGzkFC<ST]n$FTLQP41yiJXy?#3/WzBV.c1J d1@.+rQC-|8'/Y~aek;>R5X%77?y }7NR4aJq4agb	<		]MRc+fQ_XN%21_QocAG/6EEN#`&	n/m 288$!Zn0?vg-]O.b/cCI.,j!o349|3=)t6B>^/n5(z&bhvTL	F~s.4$a7FgJ%I-:#l{H-Ki0(['$~a xU^eejO2wDCk0{-J$Or<,m{y]yaO~;:CSZR3]#X3*41&GQs9hd`O;4]c]jso_w$d`241&hUsCUv;8Ks4ib^H;mPL3{vu#r&R.eO%?h>>,JY{b[lY+X=m]g-@.RqH)oXBFB`4Ies%y]Vwo#xB8!@n([5}RFvsf1mU#zmM#[:j8U6LMjZwySq]M^'wy<|6__X,/?tmM8`P|0[d1#1 G;%Pi8x/&z0@QEuv//5lENi`4<d` ]OCIbFs(+d2*mF2	3W<g#^G(NMDW-P&n7]1=wR]oP,R0wEu*fuF	b.ht)1L?&4K:_uiUP#a}yMbC+d42GJ-:;{8b eLW2AS7C (6u,NXAi1#@k'A![8 yB=h.Yf_);2_C3lw9M.^n<Dp!'Ix@1l~#A=%%/E;t&^4/4k}E	axeaW^G>=cV;O>>{$l;	l`[{FrK~UV+VMw8:9rO,-I.pFhF52fCWCp!/AR0Uv:#EyMOjl:l8mh7NbwM.J92[=,]1.RzCR_qq[6 qsxuKR{db,Ae'OSid7=m(&R9T~}lpN$l[s-2L[(#	6Lf0%GChJPv8(rr4C*7o8C#+fA!7vzD;32UBKs1R7 $;@kmZ S>'N=agkFaey4,&1@o0TQZ=r}b?3X2tu@-:=xL`|PpM)L	%`F1W(C$uDcdv*XN}'hf@j~'z`r0:7tk+c~IwS@AgOtS@zsJL OL4v`>MS]WEakA4g2o07%vSVI<c4MdrRYOH1{^.D(@YeVL6RG7%6>U.?c65fdiP9Qbnj(n@eEumb}WiAWt]Q#?P	tdybFEg	k$61<<X_jED(~o=rP6#^Ld= Y:'{+(GbQnH@6R37Yc?3	ek,E53*oc*Ud$`BZ/0(&ZI_b&/ygHce3TwZ,G4uROwU^P/V5e}/b 3sD&TcoA/&f)7F-&$::AU$D--#7mSZ^C(Kc)+l0r6oC`{SD2Iw4*i1*cDTXJwQ_eFj(V?dX&n:}CFanO6W`'W)%M7uh$e`=G)j*@2YNK3$EGU%whlKQB_kQ#:h/6)H|c]AXx&9p8`du#,Sf*@G`69;mil@+b/~!Vk}b./L`vQTGH7bw+jWRWT(h|$)h}0^T-b}6Q-s&3EtW_YP*sCz?URORW9m{NDl7eZe -cEV /C'>+lrq?,YHwT k^ZA~DN(P#]RdtCHzv+a!3.5($6qjFNg`^7]/(s0MO9]yVP#n1@l;8xBbd'HGp63>J_wooj+^]4A9sM<q ,e}c'R:4DHf0{oPr~Jd0$X&lJ=wJLu2x*`/10 2KM:!2%<t3I3#7 3V2$yt:rsPU%}_x-aTVvR[	x5UC4(6|Q8.PVBj'Q#RtS#y	sPfL)(!Q1U(XX_<C+>R<O>!xE`p;wF?d;P9,&35&AANUy%S/dGCjh@xF~{M;'s}KAb>-	c1HbUF5]+NzU]1?io}aulKn1u5J	`xzh+0a*~Qnk|_$o_Jo-e&E*qhUpYEQK9ecE70EYN}8D&xH O?9&kV+}]2eT:x[!J[!~wG=xVi)BB.:5X5WiO2opJ+*,EVU7%%)xk?Ri-;M1D*5J=AA/aXf6cE?B [wR{m1`&j%xC+	3`ZX0^/GZIh11&8c: 7*DK/4/U#xyLXlbqQ(z]Ntj40~ Zj0]4hT8RY,?br<kDYFbA|$Yp T@D.`PE5;: LbjmEBS+PQcc19Wc2D.JU[&T|)r_|m:x]zs9Scr< ,j  sS{eBs`	7a;JB:;3.OAw}7'g $Au'`dUA#,X*:#l%]jZIM3dA[x_O)'~/zz7`^>O;	B'9c#v4V,_W~E5TZl3;G~tIYV2cb:/Mibn	OgtxN4DGg1FFHo:9#^D4mWv	zV=9Q1(IR$8Ba!${].]X^W;b71$0SnxxWf(~Y75DF P*5P%<F3!8M	4W8551D@hJQ,whc1RBPTRAT=-5$ZJca+(w.Sg'%~4lQ*q ;K_['[+_R?5CATqm#c23PF7*f7o;OTZmhJ!pmv]s HFK,3LEGRk =QD3*fS1Wn#)Ayc 7)L$7P5zB>SL##/3c~<	o5?1lK_!;lZw0re!05 *y@R~'-#`5*ZOWCh@dHx{~pI*A@2^TV3+ou<]pR2BA{(Q#Vs5$HJA.wt<EHEz2Kbs6/,X+[_52#?r@{H$Nz,St$[6/Xc:|n]m[-*/<r$GMTtI,F';Q5;s*qkie@F4SR]z,k$3n H01v55T@21dyEMuYW@@X)~Cj*_1co@+65[s^a0J&]%0I:7[w!Fd~LDh2Dv(W	WOIQu:Wst.DIieF`=Xxtvq;7jPmKUd/=8n!< ^[a:uSd6GW1p 11Jd&AFKUD@OG$!a|ialH.%7*3|W[5DGmR7KNE][P70QSKb&+8,|u`Err:qZ~$	.y!1g!C;A?ZC'K6m4c]KA<iT FuXSoT&,yI_WhH)kuxO*)44O,'9[V&PS.|1#OkR{-^3z/@_PXM9y=	dUa#7TV|/|`0S*>r2Vx^M%W>{f~|cxA2Qz	3'-uR%f9i4)E4PTe7Al,j7X[1512QIX=X5qWQpPuYosauNNR3PJ$A^MhQ=, !<*zer;yA,`=;T41wm;LIZ[53@k@q&PziDlo|T1T:6 XGSk/3#7B]OZ<&n^W>ALG'/KtA1UH*P:Oi(#ePP]MAoX!w~ySZ/ZW(	yFpG4,AFAkdpdRZjXgjvuP>6Ud!.x~1m^FOx8z0]}xP|E)j@OicVW:~A[{z}Qo^GCzdzk>YD9=Sxkx{P(/By[CXzd7UWL$1tf/+4t@)JP ht&uEs7tHHOr]<b)RpXlX.,F3xX5v{h_$M/Z+(VXH%B.)Ikk;6s2N*RV*{8xd[ px:c~)NKvb,AYQ[!k7QiS;?X7#)e1FmCH8=X9v9QI~t%P![8?B|0hkP5br/>R<&X@D+s'(9lJy 6Pxwq>5xOxD!<6U>$ub&	/{sH,@]*Z9DG3|2e' &'nzZ}fjBBlpUETQjy9z>z8N;DY+'$=*=QfLj2RrN@8F'{$Eg;qEL&`50a:20#g8$S+b[@QQ-;Y_I/_n}^]uWQqOu,.4LL]PoS5ldD'aX|CB-4H(0!U(ShdvhF+=n,*{?<.U%*d?S~$B[^DWrVd:;I,i4iTd+U-0b8KZHF*:A-gt(N BqRTw&A_smF%3<37@<X=v0BJT>Sy^])c'Zc dd3tsa6R7hOrkHM2@ 8)`$3Sd>$$}!&<YMpfv[$i/lx	=CE[KS9#,8^-6'dW)$`kkJF@p??:rK k?$zU6?P+2V4y-:8eMl7-PN&nFJp*LD<OL0_Jb.{]Eg;a=$(Zc	:<VHzJV/:i/~z)p?uMq/Rs!S4^]!e*bICN|_|6c4/1w^(nojY/s,O)P}<|A&@HL)D3XxFN.xL	|zVjSR[hi]Is2Fz.Z.ke{L8VN66C?VkU&Bp#bIDrc#dIGJ0] Y&D(!CcJ1]C5KQ{$fce)2!P!#3t8S Ba8D*RGMp-GKC0?BXzx^z>=13sw}BKJQFwSYNwzYESvMoiAL.W0E7@qL!v$HM]qTE|_:j8eQ)M4@CE!}ZKMklavEe9d:nT3g3go6?D}JXm@7*?GtiC)#cXZl{U86XK`*RL Fdv:}a0qB$$y{q(uv	TBIlh_:aK$6Yxy{d>hL^w!JILCK0V$UG[[n&,7b*pOYic||uAL($s	+e;mR^0XAZ9snTJiJZvO6xqbyjx,RK[q~kF6<<`k`>_w)HB*t)KRpw.RVK5$!Z)<da6SpkdnIm=}mOR52sav@Gj?o0',?G)PdVS`}#&E9` 8k3@,V=JW*Z=o|P4r:+4to|Rw-e/q6&mrMAUE5NO6jLbiMBh~v6~:c<[VZh!#<yFn}`QB)%5C1FIeM?VyQ25y% lioo]zKzXtRv;a76t7vOtv2zK?7C/OD:WYO^Sq`pu>5,6d`/(k!$$&i1bFSP#$-bi/$+1QDr~m$5 c WQMb1%o@.W#%`V_!*E	*#q1UYOZU-k@gsm<<p4SS#!K:G/|^Ra+->kz%i:}8mt6Y[cZ[fKw{_*sd')$	;*..=!F#VPMB<=LB9lLm_yEKB-K,dD,Y	8B_d;d WrK8tm>07(V}E&`i{'C`[	e&G3;lY?GTZHHjM0s=:+7@q?&w4@ 'k7Jg*M~qhjHj&NzZVeCEvC^G}$gRT9=V0mXH2]6eTTcG`/V*ylyS'8GbA8_K@%	BHO.!1TWb6At(KND4mF^.5(V=>+e6 zb/u~,631J%KQa{gVq}0>RmnbBB5!GV>8Ei,R&jr<pMM&08Hxq=bbX`mKmpP T$B)NE71[4[W&=P9HHfCy}	@i? T8EPz[	oQF0*pJW<xW;Vz<KW=dq?t1N~bwE$=7.F<b,EPW(qu@ t=?;Na,)q66 yA[L1/ihUS=tz Y&.xtVSjUkTte:s([c.lCkwTLwn!:GQ:PZ1'1bopD9@eHn9	BV-53zH+]GdwWCf;o8Ng/@PO4o}LKa-TBX<3{`Fnh0nBn)`& 01._dgwqz*Y;8$QK4LyHH(As79YuE9J5MKCZC&o'BOLl9@Yy:NE8*<Y,![QVnji)fGRb j~~.xW^][|9Fd)41Og!+mhL*VvS,	b3|^,'BNSHa@>uP=GRJ% gQyr9BnDtk$Q1#A;pHa?1tR;u|]b>)CIj6_Xmr1>3y*HA9HL~MEzM	~%5ySIjK-K0:X+F:Ue^RqEdJPz',dS&FH%>]qD|VJF%g/fWK$J^6Tc4?fs/GKcC/UwT`Y?(-:BiFV9B'|9)mBqNTKCx|s='w0>SS6x}_XE%dds5L{UuRKN&<?^Bw+OO)-PZY3NP/qw$zWU(BqNAf!W/@'r'>)ds9'rk7XrV+@y(	L-}W=EeGIm>-6w7+BDVh1-:k,3h;VW3g,7bY:;|'Q'~	cMLpk!GO!C|P+._DKuH[h!#,AK@MH'](r&sPIYIb8x(?,&G6|$AxY%:6lEh<}+T<uGkh5J#IW1U.5!(UrVbtc|.fHis890lZn;H$>1LN`}+XLF4j`cjEx(6m-Gk;XCD'Bv4:aKqj8$2l*r]S+ga~[O2Ey)psEHx:cX$T2tLGA^A~E[=V5wR6^il}%zD:r<z-u^!u>*r6SO-/H#:p!V8VjLJG%0N3Rs	,q5:FQ6SqcWWg('ken.Q@<=s:AT5`a|sfM?{IPI4`Rb;IC`b4*'*/CUq]'D`V#e(Fx=VZ}tJ/B!ms[-ACX7;;OuBk~e862?A5<Zg%CG5;,{o*?n6.Rm+UZ;7Q5;<054y<7nf{{WyCq-{,G(mS|P0#q:0NZ;NmTXqX[S`9|J374.m	tkkB*dq$/H]Xa}Ncq:M>HJJ9*axB<JiIaKNFlblz@7hRjgOoN]V3(b]Q-!82~'Zgwe`bUYyj	^zH!M%/`>bhqYGUm`%bdeF8kaZm=/rrrI)6Ni_uou#dO0n0|4mQ5f7M)x&/0]&`N@&@[[MB[E<JE~ASP1%Ed	J~nwU?L>hYhR-!NYC6Ck$_n2,0EPB:~&Pf)eZ`:A)4^jsYZD*lb^V.<n/Fs=>RCT<a={3kD6d;!5q_9]yhm;:E!lWv+9b1+LgQ218;b-h@J*:y|!y%-.O[~fJbjmJxiF=MoaMA`RYNC>0MAo%iLrp($Wa,P[HKM'6T(4*uxRx?|L?%}0o22^N {Z6vuoD(z7i5dLD/5-e+D=-)$?Klppyk|+brW8<'EQFDI/IpLZPwd1G)CH<h4oqwD>%+}Y?b{H	* i2B?>7Me([O)Q`Hc-(6#=V{o^@A@mtz51W_aX:>R5.=XZ6HJg;2OV#B[&V kVv4&D=m+SZ[!i	nYX4ENpq'q#-+29/U^HDaY>${09eF7`+S0!La}Yp`v$?6O1bmhSE.`Jrj)w`*s+GXD(:~-5D*1b_N9G$ibc	04]6J7aVHS,7d@BPB.	PNsg$IC|MkER+F_1k$V,SbQLiK2vTDc;C659`i/ /y]221&dt`!,9I9*z[;8B#=WX&9A?i=*s9F`0&[dsZW6xnj]Z*K$V	@u!YZTTdJF9k_#/n+h[o55iSn8jBc>5GY.-vemUR(>dY&c4ca)_l.u{*G_,[1KT|l!vS7+t.0wt.h15ue`(9Uf([TA8iy7EHWl]X14>ao5,a =;{u`G+HlF.[=e{h!Aa%e0%wIG%!qu*B&A*SiF>~oc,dlD6<1flf!~zil/: K^%L9& Ji;|g)Tscm:C)o8EGZ,M[@d-YJQVH[yA2f4V jpqq%F@^@x5nG'-CWq<93f@z^T[%6VW9R%'ga}KyPn@adI+	p_M$NpeU&&Pk/F$#|~cZ9_|HVu0%%%3}y:]4 Z5Rt@h7ptu/(o/^8UOPT-1ujx3EE(k?}^}lGX]{	O:rC7zv7F^$|nSPCb%d1JYN}/)`~Hc+k#)#1&PIRfA}cQG_tBY,;LSt%&y.qSOQ6&+JqlZ-oD-r-M7MQP^)m:GYi8<86p,pC/L8lT3oE/gt'fUtF!!>8lb0/<Bl{)%Zq[RHz&r@U9/G <YJ2%maI_yWI=f#2-@0.-k1GPMkHw!<`QgKDiuS)x}.	`2|:[%Ht!jLq>aW!j	=(Fgl zr?s#%f om9H}GdEK?j.FazS{[95e1+pY,^$^l+UJ[GydO.$B6	9^W%4sXi1&N/@m?'y&3;@%N:Y#p+Z*QWVCTY-A#8M4BER$8?,)C31c7rZHv{4zU/CN'=B{>&6oh<q90`U<*+v	YN!77ZU{$O1m<W==.QVff}<?(EN<OV!>hQD2]YoZ27O{/l{k;py&M5t0Xbz		L'0.z;m/+bW=.:gNytch'/+B!BM[(A&g:9b+S8^?zfnbbVr__$6yZz=+DH7Xn[bR5'hTX<r8RK06g=MX=>?4NBP|O$T	6 RznH%N~o+=|^v D!,E})Ku^Yxp<Wv%&	F.hV#8qA7)yLf[rcCCD/CpYXFA$zWim[Q?G{l-Y`fg2h- KT?mO.,{+Y/0g]<L~B3b?E'<LZ0}bdTR[}pzO<s?_;LvKAh_5 k2~G*SiVo0XegL7G{Qy`Q%A{Ma{.)^&;,9?hm@uXK6w,%1>h_[4OEo5qb&^ue3~.C&rA(U%$OJ^	+N,N/d/H!6J&2{5u;5Y<oH4YsM+EAf'W0mSS%-z(x9R-@0s=Gn_tH+Gj)f_7oYn'7x/U$i]B|tmc,7;W:s j*g&6Um_M- TNLc@3UGESJxVhAUaJ@;R;e%8r _471+OG?F#^7%y]%Phv(#OXv6w.WP!-wzt//4[)tdP412}OU$ZX1G2m'2:EG*{)M6}}a~|7wLtA+I{,V?-WMGQNE{MR>O/h?>|/XFTM~d`MKF/ID;]Yyn'IKzrT1d}:6FWYrcF/)Ng?y	~iSd>0_og,mYli!Ji/)^;pa^AI7(Ls}?+!i20ysal[+=}tPvdk!wS;6yblk2TOowv25-(f>C2PjA[nd!/0PbElc8t%O&lXA|	BD=KA7`x5nt;%?{d+kr7;*Q.r@gNzdF']C'!tyWTN[!AJNcJ;ZK7|19VaM;gXZCH4q /P X4R<	8= pxhA~LkwjOHxrI1<U0Q,Mi87gL:#%lzP!pIVB;rmnjmFqlw,dC`7@H[ChPxN#'Pg?&Aw?.MQ~0)47TT8I7mUv1|6s5I&9HK{'`B6Q0btQmp&dd3pO/(i=9f&4Pz~y?@)&@pik&*<ZSt0ft>=v/kaars/J _sU@GJ.v?VvN0~^HKAD;%5dLKM gt	EG0{4}4~3N1a.8o*Ggetc-'/C(S4jaC]H=oR.iX|'FhszLS>9#uJJV=|$q1NfjtfF/,<s%X]`}cc 	o H]<{{[R%1SSmNms)_,;'7UlXIC( 8*6)hXWA]o3R*^nh>N{g:]dD8&`^y!fW>TR$XD|!?R;?J-_/U40r0^S}#,4pDo%!/cRp{_;4aS2QdOdGJDNYA`Odnq&.L#]rkKE&:(!+]ZY$~*3?}Sau`P	|UdnjI3(NF?Ji4oe%yrXpSm/7g}9*|x1+#xogOa:pNkCp<VjO`KV}VL@,V93|5dV3yE(T:}}HQzS/	BUhl=;-RZlzb]O%nLNQXz-/A zdW>$/zd^a^9+-k!G05t%^DGH%NjQ,bb&Rbb2|rJJ]'	`Nh`hF];$-U	>T1=/9!qR[:uFx~!g^fq&E:ORBi5a>XBm%N4Ge)CwT*{AKQz?JWCf~c5Z6VwU9tuVy!u 	IN%tFw=<KyS;n(3U?t.Ux!ZdOI6k{TeFYnR:zf<#j{' (A>:_[(6,$3kd[jJ{S4g'FK8:@{Q?,**nEOP~)!j@^|9&r2+#K*^}okGf}mW;>|- 83fFB.iEJuTDbb;5?{o0u.TX	Ukou&$9~ZHWKm|?H8{SWrQj7b%dw_*7tpHRUahBYhV`4{#3:,!D}$/5ymU?UMQ9o:n:{5g&a!IiYBSz_zR-$!e8 E!95yd]*t[h$uIU>iB>G2:vf~wfI{g^;3e0U`$23+:5e;(#g7J.@6L3]'K59J4Hg6MUyI*141gqI[ZNQ`5h=f'XRz|=@+oT<bFxYcgO4Wi;:Awp9iJf@-~S1 WmYT,2~jY-$><,ISAKI()nFL][Uh	8>C3%((x{T!Q08C)[_$?@ 	]IY.	(!oGfqCv?>|2Yl!.vVX ?/o+N1YibSNy1`3@;td9y#09*`* 'A}rYXo^H( (5l?+389m5zF?b'VQf{Z=1F*KuUFF`{CfEJc[TvXF;DLiW^_3?|cF`I(4.l6i/d*,'DPv-#g|%n`uI,l_u^;a,+P-bW`y1D_x5BuB+BONY*uUfSY/$oU3}1Yf^&#.{xO=c-IzF'aKK-hNjt`,M5?1,h+o6@Xg(8'ZAd0Q&RAp<Z>.M(mJ}Va0:5^uHx,zLck:Kc BD_P5y-;Y9f-Rc&&'Q%@t(guPOUEO+YW&!Mw<b`Q<@,l},8dpR%'KwVHEs09}dpMNY4MbvK|{upIfVW.*nOOmcl2~vK7T?9=WSV%W HQf_bap_Du<~}CY4B t=9`<dWVaQSX@<9^ZTitCcu0:H-~UkN1WCpfX3702yF<xRk81=2f4_]{SmqEB0Q06$d?d?+lks!$RI6J>$!{ppS:`AKU>P $_D;ELA4t$+PIroMOV>eUJs<`AYDn<ftCt<OK]UA359d^V1NM|k1i_i#{$;|F$X7#>_4>6gs[d K&$+&HPiWjMz?NyxKtN#iV3.83d$V^fGP#?sM ZHBcMS&h`a:-=<NnWVl,/ spTBWYXt{*RN*E p(V1NT$E==).:ZC;&+r'2$uVQ[_o&HrCz]mp5^.uuF.zSM(k075d_v5[NPn= 7:Nc;r]p4#p-)g4(O%DV--OzK3A:#e)Z'Ym8!R(O5l$XF^a|0[,@LO%G~QvR9-sYVC.1.|WZ0nW=mV+r4dYP6L0$m#b%+N'OU5~$&&ISo`(;Kn$NZ_[NQ34 )Y[6W7{>e%EWj#Ec```C=CPLRLTZ%'YOjq$UGDKck]8iHF0)(U;)l`AI1&,S{B&DG2 bGXS >BKpj)?X;j8COQ<<g}wxx#Bv@*'')W+RQeE-[%c7n[5'	NZ1MKDIMND1y??$mVM#!<jVDKLVMP:6Ja3~~|]Q9 [8Ix('d[4F/H2Zx #kXXkY<LwhKbc.~a<,E2e'Cc?n.='w`ccUGZSsZvO?*3eP%]cg*EfI,&9_6>))@.xd& rdZYhS/[A1]]>u Y_Zy^EfM%8KXT%9SGXx9/IWvtg>`2'-.cqs7 []CN||4`TtbgDBY7=|`^$?]dmG-w6w-`Me|&k_Jxp(]4EdX=c	5/&	R#&HYr`4Nz@D9};bzhUb3`|6HosI$RG0s1iyHER3D	F (>FK~5_n~:%qj,}Fe+CC#<8?%~bZi4>VR@%2I1=O	7^2 tyr?;pIaiz+dR^J_<h]bu:YF$u<F6VR<K;&d7bHL4=`cXzp9 [H`/#oWaHy=M'zAR/U=WzhYAh9k	71MnKqYFicGvt_I	Og=5F?/6]hYVh!49iWh<cKQ?-3h9RN;>8S9#r!ZVVe<a77H3&$t+R#O89S`%Ty?.VPiZC:X#XFIk,fURGBzr(it.l+Ox Pl_??d=rH;U5t!!|e<[!@|P!J&/e=l]	a@MMmfVs4gGV*4EbLT@n5{&u(M+<b5N<zBrC]kb`+Nq#^'t)h35HGs,v]usxUu_pP&%<5IrJwDPwXc|G&Pq~| .g=aUGwJ]~%=]&.R*g]RJ9#K?B4!q#L~TpUsM8 q`K<b%?q4=F[J(Np*M$pd:Df8U~lPdUm'TIb}.R|cV1y'u)@SJ$%TF:nOQeV%YA06F8#<:vC8m>T'~DYZ1:w=vd3tZtaq&	L<%CSq8/RT0}E;s;/+8S*x%*:qQwJj Y-^}T5{`w(f^/gA<C{({ZA3(AHN`X)P4oEbLq`!`1 PN5YJRJ	bq_b5KcxLd/EXCpGk=Uk/ua!%7{:+-R17czz[+@K(}0&EFGCVTgsGLP>UO(h[=kt-]?/%^c*zZKL,	D]&gQ-4RQWdC2<oL!p<f8IdG)x$3}wxs-',9,^0rRgT6:BS4L_XK2F)-aIg=VF848/#,P}d]`cbS2RicqkL!bZKY]dg2qKffpIr[I*1+,>1|v	K4Pq+P7ZBC4aHT)'TyVn@8K<ap+	vs.8(:C^Cc=Tay'7rB&aJkWr6<pu_`./<2s>p0qyDV>,fhoGP.T~4+LtIhoHI%5R3a@T42PX1-Fk*BDJEYkg]Lv}eK@A u!gm?F=UekZ;	`?&AmDM?4N*<KSmM8U ## *%kTY`,$-{iez&hUMf}1*^{z&^[{2WvBpH_%Y	s]/Tx^}=</VE@D%Zi`6M-VTs^h2I?wJ/Tlp_f`<}_RK-%Al$pydZ<j`=KuZ<>.k[DRs~'F%ce`dkVa$3:xGZ#csY`<+qC283|*#e2y1&xJK5>-8^n6273{H(s97	&`<8.UZU XT)d)tJu=	TeNpFS	X-yW$.s}A5(WAm+@(%-T5E(Rhz}#j]q6sx]_QY)'	]R4Iaq _AcP3U,o}O7guz6Ghw=%UPwiS{M%pf-5s]7Mn<%lRU*j~?g3)^&X`,o&rs4x+<^	BiAEz/PD3;8lG-O3~>=9<eh'8-klj^LX0'0>>]@-ZZB&(+mZc)>Hb++weg-@rna2OKT=;BGyMSAd(!@E1.|RXLw<$UB*=9t`*IE	WOGM5U4<hcwl|D ]EX	1 a{>U!!HPi.`XM	7-JS1Kn_AjM.eR@7@>ARK=Ys0@]< niJ]WJh$	STNegc+lYuT*_A/krKqCzw&CMcd;b!9(P%(BcC7Z7]syOn^Zre0PT$c[T|B?mMV7	#s>$IT'3wH5)RAvyk5A#w4vjTjMm@5HbHp)=f#B|MEH2GeH~G7hq|B'&Y=a3'w*JmXm<@>1{@c~(_/VlP/[$,or|_`O>b+Wy;#y|:ExL.P7_/01sER}uM^}$C$]Z,6A&7.E1x8T:DTdk.{0cO^n<g#QI)qad^}6{QU._	h4i>dxHyfZV!iP2(|^4rKxZA'Lfe9+_?,uyAmDMNGCTxs<d~?$L0cxur$pXT96RqK^1Vl.%)Xgo^aC9p{MdqJc])bWW1c_G|Za2~ROL[Bb ]]uZx]qp`I/,?)CTM	re.T9$G)L}l	K	Q:f-c}*1xE[iZ:gIZd$bCH%SN	]#sx<@a0ggxB~=;qW	Qgk];7Se]N(BMAf?.T>P&h_|Hk{XHCwyJ2?40ma'd#+c[lsdT_DTv;{&	x-/SSL*{Ez.CG94cfoZGPNsqlN]Um :GK@5;Zj,S4U(]O5VMR!{~iQy&?3rwdU1cpP1LkRZKOg,ogJF+g49-_hpQhKgYfZ4Lb@cn)73cqP][rh4pOp| .bYj.#`&nQ@gPPWT9er(UBdmJ2UYe@])MeVX#x|_]d`IF@5r6FOTl)m!n|ny3FH&E^,QyIg,am3	$@T&=[tY3~/gn0)dU3eH+<lQ^v`?Y]pzZD,>b,%GNJtDUPvxBWEV|:/Eg3885!&8w,^W1NfaUxvCR&$m`Mp4y%@H:$]EBChaU!P+iVG<>u2d*nf%u9)/to?+86,.30I~:<KW'N@m,dj/rQtE[jT{$['>S/'0s<*MYNZHYeC5$$Hp	R^xcx2|	mf$2]m(]#5!:A)So67W2u^h?AyEATdjdB]'r`_U>=S*7~#y;nOT-FT?(gN!UEsCwxzq`)'5IKmNK@t]#DtTve8-/Lm:cf7`F%HMjC 8Sf::-x1pcMM kd~z1TL%&&wd=ON6?YS|YTF,UDJsw8/*,8M*]pA&Y=qW#MG4d|ujiz&K>$:E tJ'LT)`!bg2f=%Q.sfL36*W;i72zBfa:f_)lPA;EA;lX4?D9u<	2)X#.^H'[)Tr8KFog:8tS9uJ76!LjaG{%J:P'S|?PT_Nl*[)-C7,de)Fp:$sG#2kOJgASGZxGr{ R[L	It:t9_+ HUo:I@3 L:}3)|q%D`QCMR`r/'YkIi@Z4Kfhyu*2AX|Bo;W|V7;G%'e	+0Yi <Ac2Ya7bxd#1?]'<%Z/'b}5&[IO?_]i<4boWK0jA2&Y@n4CP8cdrJ@<p}rEw,Vbk2h#cH/=	|Qs/	h	V	F~Ku<sA4V'477Z7oJM#LV8 HUf/h;_kwtj/KCLF&!hlhW,$9 |OQm4	Gf	?]?](& lH*{EX5N[Tx';+V/X4b9n,Y:NBIon+<+N.Y0L0nz,[Jn2Eyw347E,R	|k1>kHObz0OUh;xV<$;l<f]lXzX?>-9tm/kk^(SSeS*pCF<.G)[:w%w]4f.MYg8+C0#ZX3]Z#!$M .itULF[	LD%S;mhN*CNohZ!eYPpd)_F%K*!@f+I0{)/,9DCL*?J_{UI&E/_mfl.%|Qq{RMlaS	~V Aitt!	#(WnZ'I$M)_lcO0:fnO!8/0,a,I@bVK1c-mN6cGrI.5Mi>T|{_o3E-Gr4qFXX](>G7 -XKcIpOw3M#mO$M<.O7{~(##_YCBN;0>8jW5^1y( KN~h*},njbOmnA)2&f:WL~EG	b6Bl%vrADLnQWa`*8& uVMKw@$r4Yn0	:*W!7zd'4?	QPf6v/I d7]tkeEBjud*1a_u?.XbSc)@;Z		| if9|<Pe+Ox`/Qz*-@9e:*+A;F?Ff^e2VOO1oOQcQOCK(LY.GX:CcBYS?36g@1OmQ]_L7wW4Y_Bk2Aa{AR^x>*K)nc}qb|ebiL]W~7BkM])3Zb,4:u+0[:9D P' #$F;tCs	.fux(fmgd*EX79ur=r5K(r8I!]a:CNuvb(%gt(1}8HuKV8(,~%$2wq:yc'(O Fy.;tV@J@DLz#OFnt{VQ5Xa1Ho*-ube7ROg.A}UX-LVMv$U+YMdhQG@,*WD}:.8h1~~:1 bNE.!!ZohxO[9ka(OIk94]4AK7;JO4'(:WY@<%~Y(pT#vN]@6-c-c=Wf-eU4>~J]>H*X,l_>-yHzRphqzrpW^ZSNZ<YoHwNW$Xm4X[e`v8[+9GUciI	]jC`8h|=$j1DI>ZXpF{TS=z.M^If@PF]P~6kSSY-?aNC#U_S%fvbJjmr4nxlO-6n<v,:	!rtQj[$e}qe5-.GX<Zd|QN?wHA'p ~*/0.M|O+309+)WidC%8[v!/b6.7iOidOhlDsCVUY;VTSzOum|[Z{<mSMr`p=7E@Zjb&1@{|2p4RxQ1e=w+}Y3Ncc^>>s CX2Y<CQ-tOmVg2ej-GG7a_(&C-5558~HV`M=I/]`!=|TYq_,);0?er^P+yyaj@v2G.AB?V9S}L.p#D	3<GerrWN[Vnz=AGfvTsV&I9`b%NsW0|[C4dT^CYE(1]DabPBGYw`*/a`3+]R}0c_r{J^YR	0>g/l+($b}9}HX[wRlTV;bxP>bGh)L,T1MR:Vy{=8Jimy`wK3E6j~vU,}c'-_&a;@K,}EVccp;`sx:Xe|_4#qQMt85qPpfEg&<GbOwV!Os*UMzI?#c>rJ9MK.j4p16	Zf346Po_eU;R+CtGX@SB;9Twg~R`N: qW97m^S f#0Z!c4V.:4#8y&Qb8i9Z~'Y*Ky;&gsJHYa=sN+XZiA f+>iX042F!k1:I`n8*A%Wg%e|CY$~ %gv[#B&vE)O@7&?!(5g,@L~[wsdK=50aX,Ss#3+t`+TP~'o3OT;h}7lkl`AEVs1ni@AQQ[{EF0jI4>TT^[i,S]zm,f0z YJLASR'?c5#KhN=u$|<t=sbSIJ$iTmXgpW j~^:b<`I!Wbh<''`sEl!*,LzX7O l~=&=Mb(0B10=U78eR:i=Hx)|bKaKxNZEOcaxYQR6kcT7Sd7]cRCU%B5o#M@W`R)[G}W(	v=yoyW-o>`m1OC@w8'V74Yn)#-Zc'sv(x;#7,b=m)pAZ$Sl!Jz^&A2j`es	(#rCUl46u:pTmHd,}9^D.Y?Ipu-Aq'^8SU%**Nw`q3 ^-@+<d5=>@*LSc<2x-g	.(u~HK5XZG$8 hbPRQ&Tj|oH4r JY:Y__F/TQG6_0hV%rUqb.m>BR.ka,&+];G2,#=vRq:2}cK@|2mw}SG]~$s[R~Mq~:9g:l1G'.*oGz8vk*xYf?d)~_R'aFJ.t>WVc%&p+YOw`rCC-'>CMh:CyE)	-YB@Z$(9CFjvul>pZ)P+]&([b`H$%$CWO!9^SkU7RLc!D*Rx%RKb> ]o6zCK4l!bwkhl{]'xC+R_Rad0TU4{`H#	juKXmVl3D+0`grM9Tp%?LX:NE68lq8ZJD-$*j}|1[`:m NbfF~r7*indSc<,	g&CU	$OQLQD^`z903M^^?RE]_Q?_.	b|e%&*j.l7yRmChks'<%`wPZ[JZ5:7h8)oWG6V:ubF2p<xr[1/:9mk,H-,d<p1/}Cpc)ziD|',Ekt.Tg:y$Jo:DWh.l#fhi	[.<E8T&-#j1_gEaQkH!_6`TD[o66sy3Xne.%VL-;>K6kYoG3fs*,$@3Bf:1NI^1+>g[P,@y-qAe&T.obW3;3	c$Ph|5Y@%%eGv('90ranEN.'5d	1c|I@w.OrI8'31ZeX8]BXdJTO<H0^~P[K	aLzG{6b@mEa% dmO;_<Mr!`6f[kF2N:%/?*LEA,!w,,TXkR4c'.@'cm/^KFOje[YBaey]u13	=sJ	<9|lkZ$%NXiY3q1%`V=(P_W+HOk=1@;-D	l'=a)0%Ev5|;]]e'lh3:M$swA+@5	 #>B4lS-{V<5]gnE+AAH T:v=4y%V`^2yBp%VD3!|N7I0wkURAIgAw`e!0D$	Osq<lmMVBSHD=S7|O0CGYK,aWa+<r_ApE:= C>4%$OS(DhA)	~~!Nd[nX,7hc1a/F/|{2d3#E?Y9wxy^@!!yR.1.FImSQOJ4Dc_r0fAa_9=(-,%-2C#d_uF@@@*1ojial<77a(-!)9g)2t7Td@*D	7%/o6kt.M2&{,LGBG7~l.S(TdiT>.u=ZZ1'ruo.7NvbZ7W|^Ro<NkMyYm7eN)6_Z>0!;JiB+KTa|kLXG0|W/Sb-rF6l/@ndM!dBH}	.W^VR+(d m 9/6C:!9M7oX0y7S9 7LgDFr	`N7GO;>Gy4W{=XTBzU>q*dnRhh53_29&6~nt=t{1Cc4uqbl<W^qXJS Hswn6F:@Y~`(5BkKuD6[6Xe(]_jd2;L>8P#x:j9PT?,1AO6*,2`*_r6@LN=v3_sfI3|pM-DXlQd6|A:	CH]^b?jL5GP<pqOXz%Q)sWzVsw>6W/|8[p0jm)r'|~uw_#tv8+2>F+#.4/A.8Cv{|4dAV(E%J%~w$`Rv8w#vu#+tFS=d!P%=S283(}'a.{5	qFzDyyeXb1OkH<<DH%L<w}U99.#z#8:cWOOER<0 ?uYc> Jj8O(ht7{voT37m=g9f9Y=_!rDJ8:Ct^R57Y(MJ%=_Tj}~D.+46Fte'C5	zXE9fTt*`FuHs/:rUa_{7COHyYNNJ@(a:B'1'7^lh.*(mC#A'AGD!J^84&i 5 36@6]MY n_IPhYeSprR,;].x7Pb@uY|Lqh';Q|o`-6VQ3,af$@u;Oye|{<'*dDw31?70=/EB!|`m&OI`qIOf0I%Poz-z#6(4XpOKAd8U6kI(g_q3G4TP=	aqS7HqO:gesOg}])RPYWRpMFh1E:sX#W>ke^WV/@l*D:%8IpNpjW#oJ!~t)`9?dzp?N~:S)WTL4[lD' 35c e/nUNGZjj[W;2 mx1!2FRqmmK(~s6Zg;'N6C=E2sI-<LY6y!).jm`^7Y=x)w(DoIKTjTNLoV_OpW<FPUhR8i>j)g /R4Qp2	qnG:S;>EJ^oUJ/_:>%7mFn@N},*,4.7+`a. EUSaW~NNV#)NUC4Ql/Jr$?n?.q,jEW)7'')N3|'*LQ5$/KkK&T3|?zAe(]!YxHse!Y*0&?{B9<1msG^TAF/,NHP,q:dPoR% ZcET[=W8h:A-nw!$-lI8VL87.D@|	k~]No;)P{OaSPj!;uEF	H]8Z=R}}Fy>u5Oqd=Q~.O~;z#}VTJO?y)4liyVS=YLq1b6X8DA2 gKIq).CR';dyccwvnwI!Itm~Ki3JH<}baD{-IZHR@g:K@N$LB1V$RbO=5QnqDN,d fz+p{p2(69 (Xul5p4K{<t8qAtAzfq?Ze3:TWM/0Q&5 WA{dKe{hR6}X|&.EC]g|=	YdUs[RgpHuYFntV=t3v&xh:A|QUUbV}ETDgWW+&wtrH4=22yUU`<+X$Uc^fIH`J[{A<JlauYy2,L:Etp3(Bjs5(E28Nmt&5=4Ot^/=B(+tC?'Z;4dkpZ7DC.Jh3vH1a{CBKS}D6UYf	FKFqrh_-i43NGbu7d&bQ?6sH!z9*[O BH&3tYI0[^.4.Gr{Z<M.dgf2%9iZ:BlIWDq[T=x{OzNOk/)He9-/r6E{q+SI/IBJ)^JI4=(sk=,K:|p=p4)5r!E<Q!{)K$b(4u7IHW%1O<R2Cy!K(.O=#<d#WtOX*$NPCk>E;5|)$T<2!ePFATxCt?A=	*,.&i+-h@VAzDqU)T.dS*uo*Y?^6(#FHN^:oYPfDJ4T@,'pITo)_v{]_jqs0%bIwIp#)_)a%Q]]FrFCCmL(%fXPHS99a?BeY~ >wM/%;zFk2sF;yTD&>gG>nx> lr'	bAoxM7@,dfj,o[,6F%|XOqF9p-1og~vmIV	HC)7Q~lB4+nZU15V[ ]{+h)e]K|#TsK6[?qY!:SG]A`2r*IQ6eUduiWdJc8.dXXC,bM@Iq/aODT MCb	3eWm*B]}DG8vCbDW)Z7ghGEd[#J07{w7_!16Am>WWw6Ezz^.qV@^J}+Q~?9CPf5dU)d3c`)TG>~}Nf)eG-X}N1cB'*2!Z<P3yZ<G!Xa{=!_a &/'2x7 C!MsPDpoabD.>(dW3K@51#8}>1GWAV ]{/ql4SveI.l9$jQko9oeA-h	2J3_RO3I}L>~cSJM,7^[ }a.(#&`rA#N}x)/PKJ=_U|+(BIVgIq#	[W($A-XOjBLpZUV-Y{jp/*o#uD!@x(*=0[_+H2R0WKXR{IHNssZ;$aU=-[c_`!xAeojUka1s1#4WcwS1C6Y,s5	m<1o&`$mXTQIQ~cow=^%Sq3wU&G+!3M(XLC2MLo:$4j>1s_Pn@DArd_8&jAVIZ%&==N.GV	S*ht-OWwubGuRT6b`R2[8+b2_1$,FYjg{	9M<Blc c%ZIyN</>4b;%vQpi>sg<{^ndZfHUu@Yod`(2,q/Ht_j*7TY|	IK~#8PedM)*M5$QLajjV<%PmkF~.KPQsz;0(IW8?^+1aHfb^prX2!*&e	;zEx|LqQ~Z.= 8mcGbc{3%e=d_Y`Q&`+~Yq%?<zXJ@~b&#9Ez@4tKvrV<SYYdq+T)CbnC<@U	1	PQ`MH_O@[qC1*kBJyP!W[&<pf:z^/XMNi	$&K%!{i07},8@|%f #5wh)5vP@G=P6+9&9=>*Q?`HX!aV;> M[>Fc	B_1[Y86a){B'}$y5>_dEi	NbAk$2?oHMdbFi{bCDNGkJ#Soyff&T~Q5&G^@+[`9/29M-$Dn%B`69+P&f1Q.;6YoI3|TVvDpkvi|%:N!5`Kr!wP$R|9Sd:H-yU/OW#Ku|UWNu!p<$:U.B<et)y&?>:12ji':C9l7Z#_2k/Hlul@W>X6P=bHB4j;/R^FAhGBQso$h=Z8u&BEPNa>07W{^e$oWGd%dNF8*b<)W*[c})a=r|SV^iOaRov:?9*tTXQY<mDC	`~R:OO`MA2T41ETqZoje1wsfF%PNAXGG:]U7aR}/ua|yHjuYz[/a~1]_sms}cORGVp2S$	UA^sx`ZiPCD[(rGz!_TEO[RA1jnx7e#L~NXlERusGYro1J^+yYgj7*N:HVi<0rS^C:'{SXL0pQr?{__6mO7AxLM/6c5FZKBd5[:-[[_S'(U95<sT7VXgA`Ga{rZP{; 7GxtL(@*V+cCBTbe<9pLhr]RbF(&Q.7=G>aiRN	{fS]k	)w!w_FKwyc[9YV0b!T(@dHc6+}@uqd1`-X$jC:_ugm9	Bi::G6%WFP1F#0%G42/C6-~PJ$C*'#}>@m3;*WD>q/eJ9QJgAP2	D/O_ZNtZQS`H!M_7YB	Ezt5mLyR@Jg!Oc(HNR&dT]'.Bfe'EB7G2M,'SHv3 ``a<LlY|gz76T>]&{ei,cxYb((Jn	4FCspb|&Z-)u2T{dD%l+ aARCoUi'xUt UD=|?Z JZ`r8MQ_Q@oJ}*g:D?4XX3f`#T`q@{S7%B>*?$y6/-rH-(R=jd]$URTXyu}8pAqT7:!&TzDi09T)W]v,5-[!9X1x$X0+Ovm-YN~c9oYN9tkkh9_yhw4	+w{kyA%M%9oZ7n*EQi=O$KyF|5.dm%yA&r3RwXSR`p@USJY`ckQKqS<GHC{h^RK&tSj{@TdO&=d/W&Ue!!B%,x)Vt@XZ,k!2;L2/{6&OU`JE`=G1h.16g%l	AK=YmV/.^#K.,CJ4B>7QPB.g;MM|S)''AOGUjJu+{8;Wt3nA^?6xyRzj>,TNQKb1|L3[U/X&`]1:N2A(7GC2Zq1(QJe6^pKP!W8DM8TvEeR+Vo#$4E./@#-@C+MGp@HCWDJuIug?~(g5ej8?oNxMf?aZ'6Pi7MHYNHf	mL!89A'yNcQ`yDJJzLVtk /IZ[p?0dW{1~{TX`h_Y]U]nI?UYpf< `LtgB;$CF?^Nw5V'(hX'@S]OD8$JHZ#5CUhwO4|D#Gd1']WbU## W-h7 TPrs4X0=sBf>A a^}V4[,2l'%<Pfs4/1 Ph*-_oP)=fM!bH =YHFxI-M5Ns^ !+U7>^|p	Ty/X*yJ$'.Ka*L`~Rc-}oc?D_oAo(^zUoY?=nx4o5:4}W'@EzjCG'-&@G8w[W_HJ{[fcGd^d$vUS<`kyiXx>Zfv8_hm7/Ec}x~J;]HWt.1-IkBU_4g-g	;IJ46-R&N%6#r+mGhAbK]	SvvE9C8A_!vr6r}-N~^/[q^x)ZJcSi%Qo#W1goOZ@M:0Z5:T>'2I'8]cmLu&}<.5-zR;t^3FQ^D^:5sI~9#*NSp1AEesWqLk2`v+P/./uD@1m&KsqHZ#-^6?;`#U3R:>S%z8-&g^:oI?L+}ti zOD!	@R0xaLz$'aoOL;J12bXe`L^$1t<GJpfQw.5qbp*dBznOANG0l<>.dV2.<i+6nD,2j5|G8j&'58lcwPT+UN mb^.UBA13D[]Qb15't_q2_G1db$yw@=(i$DD#U(@R(=6,29mbfJ. 	'G4yQL>YeVVJlvK#,PP ^D_'hwUkF	b=$7Z]Iz6DTg`8X/7S(0yvQiFrDLe8?'^L#vT|f3C)GL^=S@re&	;]cE/N;RMXb]W^4!3N`C'PO$a'avukx/#ZlXeI0H%<{o+!P&-8+b$MjW* MP#WyAPO[MDUEG?|HQ]l *jY}m.vdmB]BCi{3	P;_i6oK?oQ19nQ%kT!0AP`?t3+~x]	S/	&XWcmCo:b;a!	.9S%P0;d?J2hH&*( 	%|_PVI6s IH,:P8'^	O,MK0 e2JJ5'|8]RVsu.wP,?y&A!d}P)JL6Dp]Y{(	7m.h* qQ(4+V/&/7TjHw?6W:iYf/IE0W>D:3998PL	#=ULCzt?_`ricbOxn{4`'c/m4]+^Cl*E5	NX2;48wAT>wX-Qx&aN zTHSk_+Zu!4{`mgS@U4B]L<d5]7%gI47%%V->]%_P?{&8Y9FOWR	$%uwOV.,B~2njQJ?]I#>*R,:#:0f.]O]6WZg:)@.'Pg!q-	cLKdB- D2}O[LVpg-=)Pn'Vzc7)toW'ih!a%;5MKq>iSBSP.+Jfv	E>:m*Gy*9C--R/XaZ R!H?|V=h@a+$1Q<J2*[++MJ}	,^W06#]{GBb,vvI%?=,ClBjkw@=:j&edH<PYVi-/95:yV?ddD.PlbZ{cOUfKcA*{'jZYOgBD.P+9SXR$UY8;XG!)zV(/Z>f!m!M`[0K0{=&*'L@|zlKHi`7D=sZE=j L1u!4h[yLA1R8qNtm=D3Y/#w|)Tb9L%3[q/C[Nl.U4j}J^Ex+~<XxYx;.Dzm=vyO[jtAE*,:wfHY1*<A-V[w	T?~'W^/7^+'@_^#h<]v`<1^+)|I-c5;Y.=C X28bDYZG&ScdVx6Hhg@/@p9S'P +pvN+uuP|y2UdkV>UA'?e57Ux:G-8JCp(>ft^D9|[/#h*<gZ!DV?;f_#.f9tuH@:DZ40~~^?hU|e3x0vkjX|Zf9Y{IHFC1)LB(%[SJB&UU@VrQP$:2u z{(i4Jg*X;l}sD 5TG|)7hLWCjW(I!s<Ok:N-fx-T]kuB_Cg/U1?j}`*f*g_>GrFS8	-)85A7dy/;E$ySy{UceqHD	7vw;v3$+^l#dI$K7zVJ+FDg8:[:?5DQyTK&>>f)_X@qZ6)1auVmtzbm>zarEt6*kI~fB=vpw3~Qdvu[&BH!MCephXs<X~Uk@NP* :cFpKOs_UK2I;8 %@+x&YNAU^D}#.}Cg:{~%{dA0^	<h[y%1Nqh8aJ?3pOX&OLKQ!C?a<_3NDIm-]:>hCWh|${SQ(=m6&Yo$33$eR|<%ae;2l6_NdoR$grMVMTxTd3kLF']H'T^~yqFgBAfcL^dJqvdblGIA17Q'PS{o@LuX|&&*@!'N8w3/HQ%)<JPd^kFfq;bFOa_N	j=U-Cdzd	0!]'qjM0lz:<m[w$PqW=;1NpB]	a#PVD^]*tr4=P`Z:zPA53W;_R%KAx3WzDDV`RGyH*Y9~v,:cw+YMl_8~KY;/hY-+zLV'guk/nZ`~r:V0+O]W0<bo:P;kuCc;7[h-(dSyxgEr~Shk	H@$';;d7G=R-$T|'?f-JR}HEb+tZOvc6.Yt+mlFM|UGSp6>3tG6:YgJ[a!lNP#uyv9F:g%v-t0?@}fX{==ai.i]R4/o}Va1a:CgTM+,`$!.pS&^8ccGoE;oYOKO7Yp7gHSqVST#TR4.YO%2aJ%(PhazGsqNwqy9YI:cJ d9d>}08je)Z+>$aJ?z'BB;Q,@zTJI4XfuZ/anQ20Fz=Q 4V=cZ^evrg^!WME&yZX{wxap/EUb-{m9!KP:B7-O,W 3YRB<2$kJ>ByE!M?2);I 4p|]Gt~*2F($C-nQ(=pkqr:=KE*+mHv#YU)7LysjsT8%D} +UsmVJ@U$^9#W~H4R01'T	x0KqItVKMFJ[R	fYuyxc7aGcv5,,X)KQFv&FI-[x;,1,pj:I%7;2+(G%OtT@[7P	_&9&z@X&0;HJHB@A$zm'&[!Dz9 (55PaJk`k,2%WV'I_I(9PwZ_m}NkA$=M]LZ.u ]M,-V$E?&KRR'_']NmR@`%hAVd_@)EX1XbCLXkO(7h0{*0=yZ'?SKd.kSwar4`+0+@jFb8G</8-:8-;He5.hH>e@oT^u&O(J$T_je`</5,=9;U0EDz1iR;k%3aPN1%i(`TbYERLLCi+S8@33^nD'$[q'fAanTj6C:kM#O~:>8C2#2WNE.jOE{<Q'fX7[]=Psy'IH/=kfaCkL6R^&IE:I6+a2;YP;&DF2aR$2mH']y6_;r#wjE]DQ7iS#!R'WJmAG;Vl{%H.3KuWCU`-G$S((l9P,-~oa-;e95S+|-_r1ScdNQ&e):HmlKzHbPO0B@o>*fhNEsK;f(1YIV_jwiz23u&67BO'mD_wJt#6`?X.H:@HQt);f[v>A(KfyZNBO	3v	eT5:]SHEO4T2b,aLUjaD}k;_F.i=5FVmK=;`M~GH6:(f5lPb![`IFBM%#IAKBPM[DATgw@$]GS0)7;s89jrEVGP(0|=6~J'll`c+UpmH<_2Kb= gJj5y-*/Wv.,6[{6})J!l{kQJybP.A_JpETF_DmuL2ccANaS@E|TRjJ#lG|alU((E1BAo{&jS7>4(6TBDX[7_5?E`k&F4];RQ%I>	u;_:>d%9s+A.2;KwXRdosFt$#FrMx XdZ`JLJ`t1G&09x6d@+;uC-|e9$(a[Y]P_.2^Z+QHov3*q?Af,*:iR&w/-}^'`%,9?kB) (EGBiG>%gc6`YAB8?fH>_7.c'x>gN@!/`5O]bL7y^w3??$h:uw/cW=-;MX#tmrXBe4pTQYo+i%A?77<YN	~452z1b W}(1,td,)#CA0pEX>}*GyC)ZyQ%m1](bVWLvN{d<,t/EyhKDL),xfGH=]pMY*-Wh!QaYOmNnd? O4Z2'6Emb[5s4wyN.Mj?a2~{`;UMC]e0wjr%7hH!a%EOCY>iN>O.^4OLF.bq='_F2^I}WWjw7vbI8E~6:SHkDd$Crti-S`+&)rkJDE>EpBH^1$W)?;IMB*ko9D6-{^$3A:EP8z&[$6V*_/~<'L+3VIxbAYq;;F(ZOf}3rykjf*=sMXU}/PG2&qE!@{KD?FG	wEq``7vKa	`)#>EH@dS2Of%7lFd16?R4^P>l5}OmnY0T_>+eTwxc)AjS;^OA[e0lA7J-/nL wAKy;V2c,w9?kUECa#O	>mAi$%bI.7mc'{Ql]:K0;rsR9tap	ja:6D=hO+:BBr]=$Rb.e8x8$aHXRIjqmzg$WBat5+E[#;P5_G|^zNW'Kv0T-}y	_cf|+H-@ibb6{tSOk2x#Qnu4(X$F8YckiC&7KW~<P(<b-4|F8FvRIADo^Q=Rp<^(SvY1VY4;p}e4H69C1BowNGlS^1F>A008?H0]11zjF;zu)Ye#y-0;e[fAE8&tj}qICY/SiO	uR%k]GS1]Z,/(,1,|MXq.td1di[wCXiiy+1F^k=/pXCdHYu*:HWeq	;uVE'W{YU<yUJWAQj*J`;oS8*(GG~*8Qw#X=SeEBGhZ}eLx pWElQ]WID-Cw_52M5K{ca4yb=rO'O?WtIUuOe5&<[+=N(sl>bKv[;:$`Y(M I1ijui1qU{:oFdG{uxg~,(I1hCYj SX>+tWhhE[Ie.(~2T0*?FN83_|jW+@cxezW#_q4 <.J@W-'0%GenA	=h%i5Z&_|K]3j;x<{K82y|%JX#gt2TV%d1A[=b2)+b{[[7;tEyk1!z(2AIe!~Z*B/~Rt-/!8cmAkHe8Y-I- G2NW<%)^]uZ1?F>QDn0@rMykX:,K|d|e53YZV^H/burjX00$5c9)a=4V|iNS	C_)5-P_Fm)yd'~RSbd)P5F5MgX/BBx+Kt|L-&bc5F?^;-w?4eD=Rn!xg'CS!qdO0Ww@qXY{W+;E1Z=cL!PDTVQ1w(#k=JGcY&XRnIZ5gY9tD8bB(A(>mC(:Dg:jlH_QooZ atCXaY))Y_;+E'ghx#Xf;U*^-:U!$$Q;3s72!MAz)sWo~Y!K	aiDwP!O<~2JE%|/w-,uNzHVx~O6b<Ok-8nQ'e7	mIiy&h[	>>l5r:D2b=XL3Gq-k Q6}URN+4;+d4zN:d-F^e/~]YQ9?d<6I'NiCMl?(9[[$NW-mZgMM~JEg4RuR@7Noxmb>''Dxq`kw1tI2*;b;DrarJPY/>U)!'Fg]:p,nDZ[x[JP?UG:<)>iUX25M|.0k{o-4=2%*7YVMV`#])QW1)dZef-JbLhPwB;Ion`'!0<Qz,kK7B0	P7DI=%[ywO)%8iR)v)o<_XcKUR {<*I?4?p7AS2uh|4;	I3bSu6!KF{QD64yQD^@$?BQ7a,d<w`kk6mNF'=vy`Q,n:p[5kVe48Q/Lg+zzSm,<{_ wzCa.9f-tc,PV%yLH6 !WcJn4H	}u|^@'(o%xPX7#hPcZq7=#:8v>7ROtxXP8sdd=r1;X40j<O/Aq	sIgP?	7PNDkZUvW[tAQ/PA3'h9=^xEUb:[U, :ZY++L<0	q3z!YlDGR wB/vn|XrUYT]3%dX:d@2sI<u	4@,E g7gx#iO}8I3ktt/WO0_c+T/7!G#rMeP^mZUBHNf!SLIsQC:0xW;C?2(y%%ypJigWPw6By[NEA:SuQ2tPO[LT1gCwJQO4Cc<(s]Go#	dGU{{mn+?}N6g0=nfT4,snq{rE'?oKq-UUM^N0@YYhvf -z<)G!]e*w/K%	 vim3`3+Oe;O'`UrbbUq>)JdB%La++T!s?'Ju+KM:+;/$X`cCt2[p-(o,b~,!K72v(T:!)lc!_5?)EUL!f.H?;UA*F#^(T*o$5?+uI &]o17r:M`#hLrlI (:vmBICWWb1i/(&hB-a+ZY<=^Konv	J|Y3]mNg2[Jss7bJBL=Jac}HdcLG:$d/HJ9'GcOm`s9@5,15Z3NtN>]3%`	i+@Qfcnm.PM:6PPQ,4zI>9oNNcJO3-;#W?)9Eh#ubOo-QpUobC8II!v_AW##zs0#+e/R9#{gLxqQ*^b] qTppAXN]AlR 	W9<gSHL);!1Q$T>jE0+=e?P+Qf@m-3FwIzWHwIZ0)C2x.5rVZ=2R$T(PY!=F%H7,zKZx_SF`f[^<`>Wb!	Hq}{c)0v5]fFPB/ZXzqI	^<r?8JC:m:('	<s2U,UdV<^E#*HIxhbD{-42(MJ%IzmBB>8yMv1)dzG6}M>XxUp%-2wLO=_we,g_]?#DGcm#RmXx{<O	x_+[/;r(5Thr<0pi&wkGvtyW@y|QjARPLTLwx?DNB`z6+Rw5	h@PTf%7QCM7QgD@'M&d=IiTWZBkRS]p(]KTWDdLc4k>!*Wd8-|::BH/@n TW[s!ED#>bH^(M`Ov/>g4QWtSQcE}m[Td;4! P4r/-Y}_B*aOC:$D?V	rT	<eW]Ln/,.rDW@Mii-Crd!aXYYBF9	H|$iX/S_p>D+hgBwc{7AFl'UX7#b.){8mA/;N!h.@Y2_cGXK&&`E-R+-j'7cZyF1>VC5eBB-D#hi;>Dcp}CR=D}[VKb.s?N^ScN,+b3,b$OgRM)U_c}wV^a	T0.WX0j0S>3|{+GUPD`82(&l9l{Qt^m2){6yYv+aXQkGXg`C6H0YW{qnHYqSKp:5!5xbI	$'sOAOIHt*OybZ)!,ob=3a7Yc_]Qeu e-S7?vMvAvAdT$H``t)H	Q#5DDs4!v}D5l9z%Z`<kmUQ@!UYNcP!R]!SAaB&0cZhv[,;2M/60Zu]?}hH!mU{}LaNolr&<W1/ReT>UR*eSbVLIhhBy~]|q3 K8p9a!L!fnHI#@R}cOK,v6#hB9!4/U.B2_v_ciI)h47y/ vtM5Dpj;<Miu6q-W4BQ{eRH6]YR3C4fG,g<LyXuH~1nC6~AI- bR:!JyKfY<cN6#no7/}in(0[+c){#I9,:x'ah!i()[p!1BZj<n)*ALfNbl?	W,e?wUQA@x*RFU+!Y;q`zX<=t	,pWC48TSNaFhAey86V]_?*;S*s4dt;;.YJ./MeF[f/>+:$G6ZW+(`a6-!'uRN,/6|A,];a$cXD&*|HT#p[_B&/!b+E'(PviD%Y+*,ZP<h>HJ%U:7<,tc5@!Ns/@,N9?#D#N2'a./JV,|A)=c$!{~p2:T'b,MU3'FPYEdS{7< -h+3O+g<A~O:Ay%407S5sW=<mrTcI?MG7DZIk9:.2/zO=<0=_y3 (X# i^.pQgXm]'6V%*seb?bKKO	 ?8	NjFCkG>Dmmu6C0hD8rP.q%1MAl_[D!a<Eda6 xj8U&n!oT/DFpL7Z>h%|)~%L0#jy!do=WRN=;m4Ohp7qwNL?'M0=h:5gWe<UhIh}zGaHy[9wLg;ZEw:}E2PJ#XuvOd{Au'*$0`.M8AD5S&U=#/hqZ;t-uDT/WD=m=%nIw%xt9o:R{|UPYAdu*,.SUh=S=In#xx*#'C<0;9#>*Bvxq m(xH&o`}?]NnRT.h`<I#]bO0HJ(f<f)q&g-,F3z/@V!3,9Pbr!bFof;El(Qz=8VjKnjNVwQ|b2?JvUl<y aOX}ScB?<;,#9l!+<Ia&k2M*B-Z`eQ-4/k63l.|Vd8:(Z/1;0jb<S$BCBIS dxE0dyWx^6+b$f(SG3%c)sDNOQO&:{?J`K%EnS6*?pzv%::qY<e&[l@d:DfjDt5p?+@Ia`/%%O@4YZ- ~6UuC[*Bn64(nAEENRycQcO80-DyN$}er|z)ZmLL^W(Rz$H0S6mG#VQ(lc_1>U9IcXaMK#TNJ#){N40S`#32r];{@[G{2A|>a7DV>Y~!a;%#L(vL@[lB+.C~d4fDr:58JO>;~U<TBsZ&w79}.>rL'F]')ALD5LE6K{L/%`xt6HM/_!,>0HajA;$%0D.+CiWL0IMwl]8vf+~6x^xnN:a_{A{,N*uv1*1?^E^>C_jN=	>@ube/Qc(x-%YiLUXD!]XN6e$30wl&lH3Q&la_29~ojTXM	U-8_ Xq+8j2mbQ+xHt#0S#Smf967!LBt8)V:48Q|GZxv[@W*YxdZbc:@`[T<V)/1170X5K=)8.SHd2!7Ww_Z-EgJ='YAVRE{N.G6^59RV_q[Mp&^Jsbq]&@<#L}1'o2oBbou:[xAJWSsmJ~QCX+PQN|?4&>9:-Nh'0U/N~=,1WSR:o4>^+z($i=frmxY]_nebN=X .`vKwe@t73K<[%l y~Ey?!BE 1O~?e)0%+;HXB^q-v}{@4'8~t#.LO/=T	n)?:8B6A.ZrVhW!)>0 nX	A;2g{^W5'5UcEzd6ee.~/'ea_`ehc<E7@bfv!-jOQ05^6_6~|+33(-8eDLJOZO$[(!43ymx-{<4GPm.2*X$-@'LEVS*pdc<,=n-`Z@Bk[7}9stD7PKU~2/(G>svV~&J3C1.E!!28Ym<#z_]P=+dnlAzQJt]1,+bA//$H|Bf85iE9k2,> bGc?P63M(J'o%{X%_7czI(J}5WNE8<b6wsOVFPCq,#YH*MX674:M9Q&Q9jAl].u4gZtEbN>{;2tw-$b	?o:o&L)',:?{9WVO*)KJRt~l!scJ:2]uQ,h)a%	0B/b,bl*Y9}vpHfN*<3lQU	#phuCWH}R6,MG(6/1)L10_7L;'{2c#LMUB_y=7yfB1tgEZ?[u^R.U@9b2iS=, }(6u=QmR~,|YJr/}wVk8v)5 WBt[$u~n6&X|mVc-8!a^xg`MyL5ml.y^0L?'W`k>6tWIev2)(hW|d+:v_rP.T71d'x@;$_UJ5?.Uzv3KF+LV?3lL|X}iH#lN)B'Ji+,hli!`w=46C(.h~:p6ech}H,6vBMu5.1N~A]!W;3K,rEs^W<.sorGB	XxzatSLQ*x`,u[,(LOX)03wDs`%U 7&?|IE6jSB0x`z*@jZhMSYR8FQ<AS3PINE7TOGTm8WR)<c6{5Em,hefN#@o2B:dAnIx@&0$l#DA!cI h]xSOK,:`DYTln};O5p0-L:	nK H,KOl|Jq	DO]a,'8,+HlB&6)3jn82aH 'Ur!%Fnr~o&Lm,f3(d)d~	u7!oN[/Mbp4DF%ad[:a8P[8S=L[ZCv>A#SWUQj<w2y?8KgsCuBiKDmAE!'JV1$c^R?k.`=E/>L?2~W_B> .8e]uqFYF1l~0DCLsQ!|@vP8BQ,&+O+QXHiC4m{GpkS,Q]g6;7EPP'<LOI&6UYkMa1AWc*&m<,f`	^;b$k&dIE07|cMOK/UT2 h3Qv-G{G6<z?~{h(h/d%dYwg>Kj8'E^|P-{)]*f3tCp}4dozYQ.%T2Nz|sjuE!'D|nMYu'Ce+=``0c2Z[:;;PXSyTbI%a1wfJditrO^JNrDF8[<!/UoYII+1rT^7?d=<'YZ`(k1D}l{%.]YOeQfXGbA#r2s['v^Ud-)gy$B9mP7MWi+A+$4jt@2egt-9l*`LnV0sUVi|x%1 D*Rg>V	Ou@Wo;z!s3'1/O>#o&^SjbIF#l]xHs3p[<jsJ9sU^34b3lvy}y,@v3&xZ$0Rf#,Rk-#<`()mB;MTT9Fo0LcTh4GN VBh7^qSyP0Y#I&JD}~9Mco.kE_WPA93`^{]7zhhd?Q[g46+s)wrB(YvBy%o`>~@UTjG2~h	5(|Gc;3(okS7i<D:[R5*T3<0eq$Q}]N,XBM';UIS=X.9@]-:Mg5	Y7lT	B@@Ph ._/6qA|PruBq;Y'MdUES]g9Ki{?H9_No@Q.VnPJY'na=}TYK0BVEN$xxpbzGkF2Xo3&7='~`Dr'xn] #~9M.P7Ez/A1d%)cujgFX@EX[0:i_iX2VQ.T;*R<bpU;c;{x`b,A!xM_a,LI9Q%cSo2Lq2|1fX21S%%w+NmH6jLIF4$DxqF4p0y.PhsM7QV'>/@}+a	%BMS}X)5^(F	bu-LXFP	D9t6t%i^|jD(F^L5I7BgXL`xk^uW->L}|3,}4*z2+^l@s=4=bAK_<wtvPPbAKxG=L4~Ej>&Oz0lMtsmJ-*.E{Z`X$,qVzhzhqp/C$13]G' %f~i9Wz5AQBtiA!X3!5QL4>LikwcFMX22Bf8d;1G-C/.hcQxS%voQ,I*Lb{mJfe<yfuXBqO2VrY2Eyb%aGUQ&G;:BUc%BY	Xk'8%I'[E#2NG	5~FGLX>b50s#}<b~|4&O&H%2}RX}([Y(2BTltt3ngKT}*DFwd[K1G>'u-FZ tU+1XatS,%j90FcAVU.#c#q+<t|*$:6>T0:El(;gxH~NJ+P(urd3*#}R:B+*kPyx4|9u[;#wQ_F(+%9GhZ&Fxd}c$8e8k	DTmjE1o]94UIo?un}]0^Uyr3W8R*	|f#o'6xM~uV*q49V(?kBI8a)NeJ B3OOCc,m(DV7uy%$T_Yc.=/ WlsTZ:x]*F*)-z?Gu.lMV~z0vNyDZN`.`B)]15<	KB+=*Ff[UPDy_`Bd#H]NRkI|*&,@w$ak'm=?SrB5Onyj:N8-N)rH^W,8Qd^Y`~49hE-yjF~a#YIM>SoNj@UsG@2]Xo88KQA@7.?1%/y'y<MQ!IeJa4E_O'UE(@)H]PxLP*+RC40:JjGnRQR#KW&hO `+C^5jY2YKciK5oe,o`e+!.e-L*oxE9NY51f:BGKu-_XEo(ncS?AG+^?- ,TO$$vKVCZbR4p4&|RiV*jY2:z2DF9.Qb0.Rl1DEt8bEg/o.5C]=OQ>Ko=0)^+~?u}>0O*3:(;X+v*Y%yBF01 [d#2nd&MO(9Z*YD%{I3>Iv! |m9_COG= ,f]>l_VE>;bix_	.b.LTmySAyU>bNz4*r/EQ7Z]QONmBE6Gg>1+AOPZ-9=L1+`sB-TPNOr	%V@<J%}G3?}w?&&~'3M(oYR?ZNKtayxBk;GU&3JM	H?mNXd;':@ fdB<H	,}av*uD,d[ToLP]yfbF&Pj:%}08,.Qpmr#*dVh;f8{h!E2:|jnMCh-4Z00_H;dJ!Ei:x+:C^nYS<W];(;Z[^ W0''@A8XD	!LfbvpiSbBBM'aj!w #'2CP:k2MmVPG-n>tMGpP*c'/!$Q^sGfv4CQi8)vq7N]^#tjfYU6Gx1tW6acQCvuyW!GFb7bJcJvQCAcPeiFyem+nj@ld:7l%edA92@J:L1o&F|J3dm$hXDzg53]83HU&fANS_#.ocG @aX)Bvp+(g.sy{UxbFL ~;& gdtqW;EB#NQr-q5I#Y'U!=Y0XI7,OiDO7$J=yNcc(sD)~YlY7SLA&hrV&q0P NP*0-cpCH2n47[O!mb&aUL,C1eo).]'X	K#*^q9I<@K?Y/{{E	='Q84/~Ak]Qs;bs`l`@n 'J(qC,~P^I-Z{WR/[>L6:fK=yaAtD`E4	/`sj:5QG,wk(q_kjX!s6wM8}*1*]-%cfu(P9 '7a8[~v@NB)351,Oxo41OCky$s0g4#W8JBD8+o9g;R^!YCrWS^E>XM93B%4>b@8@=C{3(Vb nkDk4jMs<sr'z-bl5VoW/1>@j 8V^qDzVKm]AEAZ4B'+_T+[S<Y}V_jj6=-)ZO,PS<9#4wH1w+~rsi5ncZ~ZdnZB,dqCo+<*C=Fmn)@O]?ew&Xixc!.x:$2 U`e#Qkq(_z^-sLG[vguUJ9r)!Q@@,k	Zebd>1+M'n]WN/>_BYu&P;*3_E7[Zs[=TB	x@qXZkp1q_P3~G0< b1M(`KDQ0[:K~J:l8|m<Rg|wQ7u,-E'Ye Y];|LU&6bQdQecc}%`,^l>-bWB`;QqiQ4L^(*i+{EqE,0OSF&K9D/z%~KV^THuE@S?x#JQO5*8[<XJ]%4^:5}w/G!|cR5o4g	v	flE]2xZQOzN;}x^?YrqL]o{GRo+6G`m?1 )Ke<9}y [zZ[57{o/*&VRad9PYwyN}y$)j/eeM`Ub*04?gQdQO)k8/:zX)gHl8*rkRFJd#;sY:`Hb%/<VXRsa+LN-dFlL2,9(>e-l}iBc}`pM-d}-Pj5F;cbUPBHey-(::[4GI|G%)8~!J/c52ZIwHFY.Ibr+F8<qrN<Z;~*/sf8yoTB@ihkzOrn+}Fzjx!={QI$F}-p%`g52SD&[YP	-N6i!'0zf2mz	m~,oG#;~ByL5m;Cqsa!=~7Wq:D[ GZgc8 &!wF*GW8wEd[5-$M89Z'O8q	#s	Fx6_Xl^|UFNN.3KFxhWQMV@R=BQ#~?K4xjIp)Rx)1P`Ijh8K>5Mg	uG6?nI{Rg!V{)`M<uZL;D&8c*G>5L]x2K:vSL;NQ>wF%'A}635v2Q|1MCwO~:,7X*;)(WM^c~!.1(F$@Ce{>]+K{o[c<G!Yt9@InZsxnu5)-+g201~=9Re<%),xfSNHFC*Vq@G`5wEvz*&<9P2h-FI6r5'Y<0*z,+,.,6o[S]@y:uIUHQ;?1`Z*k:F;}=JNw9cLMD!taM:<YGX~it;95.$'rpajg#7Ao6,FOEW0}?jHL:hZ>`j0Hsb#H!fkuD#$S:7=|B.D+odT5LiOK>w@t'g7}f,PDNNoF5	gNHRc(Wzb2C+,4/!X@6|HA@oO[n;20$Mn!C<%p~^BId[] 4{[:'<25a~}J6nL0z056	5j8tm`CrlP50K/C.<&1Gz/,S{IXh_oK1.eOF7J]F	(LjK3XH_7LYjl0[!QnU5~KH(,ai?h{`-k6@LgHVWFd-%Pwz& qgP5owut)FT3$?)VTWqem7*)8$*q^MO9KSW2+|PJ2[<l;<y}vhCs EGVuTF1&3?X;B9]F-r!s	l:69KKLp-VL,Ysb~@HMAfOc|xf/RIK{r>!@Z{=tp9D5@'I[9OVFc/nC+Z-GA<i0`1_5=&!7z*r[,}`eEJ%ozCt7-/JnR3]*g&tX2FiR`lv{M[&$n+}w%u21N8b%}&6 ~1Bz?N N!g:i+9>d>tT./2Pu@@%JM2u5^.{ C]n`ED+:;tcWvLT-$COHimzUHlAW1<RLtz'Q.]+N`_?Oy%WO]/&5z3Sy6O)G$G,/7&G6,v|dB|s9)~5@^JQiKd@I0ZkLy#`8tw!AHeOs*rdvO15hA_</b}m-lIE{c;4{?k9SH9lCTEdYir?T}}O'q_LWQ!?%;GOIoQ P$BH.B?R:yWu.VLIjy[+O^d<A!QMaxon:3o!optFOv+wZ2O41PG&F8AAlT1:a8.htp(r-q>bHuc	h:D}?O{bT[daM)h8	VU{0ugsJkRzS}E,Q2fl/f#Gzjg}3Fvc.li)jvo4RAY)tMxb6-iTbY .?Ks<a6x#|ieUK=@MH/C!OcmUX%hv2N$%!B'lA`4/Or]&0(|r>_xM%F{AgWIrd8)HL5!]wEdpJH,F4:C0m<eMmoD.C<jWLa`6>i.-!$o~N'C&]!4MW:`02P]wN>_g#y<(<!(&H'b}I@Bhv>q[,C/P%(omCr8'Ho^R#:v7DZ+]_nlI<I_n'yb+P' D+^jj.V4O^0F>q'!q$;rd}a@25owK~cnN`Da!iL4Jm|e92`By./)e11i<<:)yew3-eq?5Q[GL/L)oM.:2Jn8d{|D(bX2nTaP4AdBL)SwzMJ]|i9`8k$sf#0uzM	@Ad]n*RiL2a8@!l;<,p|sx<IW*l qh'olZr0h	VGy].%IW)M~;,PI_YCYQ/_NbyZ_@	o'bxd5Jn[_	gs'cEqO`{Fpw,BWw}	vjZ~wb5y ?XY$R;ceaWS+o@KCJn6'*F%W)m u!OWT69W>u8p$TXrKDxlPU,u5 g3FYpZo,EB8@JM'[v7x6p;(Nquv>t:	3C.%+Q?J-/yYJa03JS3>M*j1?vLzb_*CO6]eb1L3LyuK~p=C.i.O+x}=C8UzcuxOA!btYZxgIw'B6!w(F&)jzv?	CnU{LRp%);a8F;Al^`YD;.qf[{b&Qm+Csj!Z_$ls1,A#E2vq]dPIDK`-B-(lw^8h:w3Vx-Z(-r5y*d=GTeK|3Ih|*-v x/!|P&`u j8#`55k|=KsoQ7&)1Ah]qU-'^}4a-:B>)@UM`vi8Aj	uA?ET,&K_G,S08Q6NCTJ%FFawve-<I}@GIsIT!`;cYo/nNzs+|:)3gQr--?6@!n=WIrC'/Ka#~)`x1}F%m`-m&x2=1NjYK?pVSw{D4(3KUiN1QIgEA1/?([Hq	)2XEne`G~3Bf*ZV[<	U.kV/(y`UTE!PuV U5>Mq}B13[v4@ot$F_,Q8C5:g)by;?gf{x9/!i+m2#p[R pB^g*'=JU9AkBcX;z>HkeKNkB)`E3h8SBW	#OVE:(	/w5Ui	!XJ')9M])/4OMNi4-*fIsBZ&A(iqIwOqQLoF=zNF%?~zt30}]@U	M/m(.	X%kE&VPJz6N33JbCC`Y8&+96N?(+V20{~Wc_z]qYa.p 5Mv0M-FZt@{8L>Zbq*X-9j/aC]a>ba(o9ysj^-8z11Iy&&GLwb(HmX+7<Y?W=0ORv<-] M/wgHla	F(^kOH)u%L-K; IF1.0E;rFT-l:']	7{FNZ!`7;(]4ylI]N2W9UuTLzlsyhE6k2E,CjpL[a3RJlBK;v'0(ta`	qo@q~,M*=^bCY8kTE{IiwmAbV^. PG-a`0-7+AVTv&=F^1+&2-jm_27{FL@_yC+t[M#U0;D	GvN[/Q4cch/P)[u4U+&)%)Q0MUdGHM&o. OZ9fRr5>bIk=5se12{n`1?zqPmcQQu$3.1{.SKLL	|<IR`J?E&[&Po>h 3B?pb$[^8;.2.Po]9dt~8@;A283ntcOwIN_%RvS,2|MG,& @^<hOlud=R!C3{]i_z]LRgisPTWb8s/!ed,:6AXY+,C|Apz	X}q4:@|1C(q!Q	F+P*XW}_9E`h-Z3{6;+7/bT0Xc(cBz,X17jCPjJ$g]bZna79'	SEA0N;_ha#x-;!~i0{w_*aE79ob#fCbO`PzZ/(z~xq<_!|f?/BAJ}ia7 V}fN@7hDI8aAWpG5Nr$MR/$*T 2&/K~:)3-=&P;2	UMp*N<keGr-O7gFR M?#Dxi2rw0.G+EZ^1'A[u(^rQtt@gm1uRGOyRAznb: 	XR-q tw	$pT0:ve],'?&r+6Uh.3/+(V,^TaTh!,s'mA>c!)[7`n3Zq/VF,@tx|^W8pWCMa}F=xiPE{^$K|~+('XSFR*]p54:Y@/]w;. Axp;3:(?x(bU.etN4&d9aI~?p*a*0#S.E;uH	i30hH?v<+>>0Yp:Z$3y2$ yPY#T ]2#;C})x1Yci}I_2Pa :8[Q7)R;u)W+-CA5dZg&5>I)OFJL-eV;(l-Cc/R%M573 Z(GL9)vZ6(Cr#@dRHVK/$J`g}QD:N'%D-U0->>,sGa<7?mM}uz{2?*TLL>Arg'WvoGaT.]w6ew[{<?8;RZJ0(gUU?gNzj	}cl|5C[uq` hi<8z(CQ|lU_)Nl=W7B%jDga(x;.*6;<B@P1cAeRM]QG4,8~bIF1$D)29`7&XTQEf`@<iPDtPgVS66I>9X}X r]^U~Y$(CxfNfZMK.u%X=H?<q)G;@D^G]y?A_W!.TLT[^{^L]7f;s_#7%LE1S19-Uej3r#^3<y*<Ga.4'LI1Y%c6=_`mhZadHN1QR$yi/<$:5EK)FEF1vYM(}Q{]C:<duU}:XcRVVYAL_;p<?Cn3m~.pS9`mH:c,Q _RWPgNX.<Ox|MaH$vbac}A9O-$Q|IQ^ S~Ms<%scj-39||x0`f3GQ1	7E+aW^Xc8XNe G,W)E)4P_4@02Oi]X%$:[fU<:v~WV7s)&%7GM<Sw^AGkJYmZ{ZqK	=9C-L`{J?D{f=k+jh;8UXN{1tGN[#L!KNX%^N><[xjFSd_?f1[bYT-hZ0g 	KH;eT.U9h/%/6j1$	DlAc%e}0tSDQ,Op+:aNauL-UO7h]I#j2:%	NHogcT}Cy^<UkIS?xF%R+Dd5! A%/~nGPN8#'0YE;lk$'sTb84aH#[$yzK&6@E:|9]B(a?prARCh*-.U:`DMx-jjyx0pN2%.%*4T)-+	N#b9F#O.:{Fv 0Gy!-Rd`NC-&KwB	H~EDRFIdIA`J>6z:P9F-;3wg$>#gt_5Nm^~Ez4eZ9PAA%LVMWQ/8AU=&k1`+:0(C4_f:8MPA1E]h0w4CPzi!u(]xy>V,$6g<ARx%W;7EVSkB.b]Op*iKjuK%X%G?XN#N?7R.Rfz6|uJnRH&-tcMzHI:lHb(tx7TAb_uPa`1efE'_aV*&`'.>#G6,.2KOOWHw3&}m-2W 	b~mZ*p]Znm=70/uy~EXb'6*jV%t6;3I?;hdR1X	N0gT,0<|->aQ+b{$ukZ]1`]	LYbdM8K76f*:EfghlC.}d#I.U;Iw7IV%].A!P	Y=Z:EeSjmokQMct)CiJDgC	$IBtWGf8axsHW<u#J~OxB_$ 51|e#auwf|_ 6 w>c:b%'P&	c_*MW)H:N;^fv?#ey:WZT_=x0,B!<X_S)Mb,hOw9k)1>MC~)49*XDGihJ&s5N>,^DQb$Z5(.ldMF^Y1)|d[r#%[6vK&S,?|va6u]Qx6EjB)Yq>tc|fNCHVH<hy>6mBiP.$k72}}EPg8-U1INaV, kb-.3C6MOKb7CS;nPG.T>4cssM]q]E]y49~Ho.@o9;.t#hfYr*cH2)KHhpJLT5z+#,-7RWTrJq0IQ~NDVubl/@){&s'ja2&b!t4P%7=bHA,@m2)01'U%f7Bn?]&d6QJAw4 F#&u	xuX,.LS FSsZgXXUAw@uKFK(i,)2Jf:H+ry5?JF6v.FFo9:lQ?&|BOT	koQ=P2S1bS:cg~	whLPYh	5-raR8gsgfFo.rYqEKl^CzZ,E.3-8aMf=P%RN$cZ_6)LdnmsH{=$YJ6vZOu	*6tf5S]qg:B?11w,acdw{?gdPaQ_uYb[0+ B.o%jnfE6[>H^n;'l m#+[D:df le1|&!mn/Y7v_Z<	wT02P!:,cSg-o}{Yv]I:+h; e	3{7dW	Qd*8v5<x5+vW6)zPepc6>ws6Q3CS27;& /dLl(>=$C8{Vc	[HqDjiys8([SMhwwrSB	4ST-!blCjD=5Uo-Jag,>LTGj6 -P`EcvV``m}0c+w&f_`. YyAgK`#4@s&G!Sx]^ )dZT`$?[-QeO8;Y>Kk*4ziH?NoEm&F3 ]{XRGV1bg.wyEy$luGp& HgW1S{bCEq(<JHr,#r+F+U#3&`cBy`,[wH,$JRPo,hbu/J5#7+O~-Z:_F.xnQ-r)=.jxUf~<e)t=`%nLBX<?0-9)c]l.nJnl;{.	G)@bUy$s?gepXZOEd*dM>iD?26k[kI@]Sgyz=zwjkL_e'n5>^tZ/KCu:6-ja4TY'pJ8Fr1HIVi-s{K7*<OWO1@3F7l^C#zc()2JQL	17TeoXL@3#?Qt6,[Dx5vS;w$%JB|SpE6Mvxq|)KeAcbIsXt2y(V#/ww&dFb_yC}&TX HMF0@?`JFb!znbGc*T<0AC<_]4b^^0Oc6$U7-9 0mKFaV*qd*KYH,]%%^D7=$*rVbk%]N GHIXj#WNiC}K/:f{p*++pA_K	or Xd=]nu[OAL_+T)7]t9r%sOK!0]f&N&]:Wp8 !ctW5|9wYD<a|a=)v8%I8[0LC`O-$Q/M>Fp,ny-164 )}=cDm4&j^	ZMD4hfD=|Xg5TpKM#{NP/rb(^c.1S[R:/&~A2F t*_@{	Z:r8dr^MEyKkEnR %=@/_>OHL*b.B0	=Uxg&+HM4&`U@F;6^ry]M;h/iJbrvdH<}H7n.~?F&1^7hB 	s:=k- FB=P_$6vS.WoJ0m%dLMlimR7pUGdxPy|?6fy<1sg_(e	T4glH2| *t&m#|i<|G_DKAyxYpbm@xL'&N/4>)kPVg+Ig7%`1`e+-p85#j,	4}hN$94*w^[E~?2.on |A.KhTsXoj(Di7exN9MG%o0}U`kDX7~e])y%;g^#k!,Kwd/u3Oh7S Oyif%*ac,SaYD>g++P8Mdv9i_[}!4.6n[=:?5sY!E'J^M(0;`a+23%=,7.y_LN7Cd?C_D*g}dDkX2>R|mde_Ff	h	@:SqNJ@Qg4/'RIlyD5	r<v>	s5C(DHiuG-H{f`.U#qZy@hSZZ/F+ef1Yx.:	AxFC5}|9|C<bv-1PcW-#.<{gcg tr8<%A|OOAdv<R;vU9	#2}ZIfAd/7YXJb8r,SP/BLRj$dK	JR9Zk!&VN9;`)0B:U+qV5vJG}W][I(8w5w>5 OhrX,$]a[BnRMYqQ[X10o;b(A=O*#*uhZ4+enN 5&",96261),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17498,0,1,0,242,17681,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={88986,1,0,108,1,88986,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,114772,0,1,0,149,114837,117678,0,1,0,232,117798,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,648,0,1,0,280,1052,1779,0,2074,2113,0,1,0,286,3190,6103,0,1,0,1335,6346,11826,0,1,0,354,11827,11857,0,1,0,117,11981,12013,0,1,0,190,12262,12374,0,1,0,284,12778,12826,0,1,0,311,13042,13061,0,1,0,179,13132,18394,0,1,0,307,18673,18734,0,1,0,52,18792,18823,0,1,0,1175,19113,19120,0,1,0,1118,20451,20462,0,20871,20878,0,1,0,16,21780,27755,0,27973,28073,0,1,0,261,28367,28382,0,1,0,93,28501,32788,0,1,0,54,32844,32929,0,1,0,849,32930,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,54793,0,1,0,337,54794,55125,0,1,0,81,55193,57208,0,1,0,131,57209,63228,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={23955,1,0,108,1,1788,0,1,0,1533,3322,5594,0,1,0,329,5896,6481,0,1,0,83,6564,7750,0,1,0,72,7823,8667,0,1,0,272,8763,8770,0,1,0,44,8771,11674,0,1,0,206,11850,13967,0,1,0,301,14262,14496,0,1,0,296,14817,17004,0,1,0,91,17078,18905,0,1,0,76,18906,19122,0,1,0,79,19123,23955,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={98492,1,0,108,1,33071,0,1,0,137,33209,33354,0,1,0,116,33471,33778,0,1,0,163,33779,92464,0,1,0,64,92541,98492,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",3837},{"Drifts",6657},{"Watches",14612},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",984},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",500},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",8131},{"Arms",119},{"Skies",3501},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",599},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199790},{"Rooms",119},{"BIGsrv",150763}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R166"versionTag.Parent=hud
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
G.around(walker,delta,false)if G.drifts then G.safe("drifts",G.drifts.step,V(walker.x,walker.y,walker.z),walker==v and not street.on and not garage and v or nil)end 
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
guard("drifts167",function() 
local V=Vector3.new local X=R.origin local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local K=G.drifts assert(G.winter and K,"no winter or no drifts")G.quality=3
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end
player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)index=1 spawn()place({x=X-640+13,y=0,z=1500,yaw=math.pi})flow.protect=flow.time+999 for _=1,30 do show(v.x,v.z,false)end
local t0=os.clock()while not K.kit and os.clock()-t0<60 do K.step(V(v.x,2,v.z),nil)task.wait(.2)end ok(K.kit~=nil,"kit did not come")live_(1)
local n,doors,roads,kinds,size=0,0,0,{},0 for _,q in ipairs(K.list)do if q.p.Parent then n+=1 kinds[q.kind]=(kinds[q.kind]or 0)+1 size=math.max(size,q.p.Size.X)
for _,d in ipairs({-q.L,0,q.L})do local p=(q.f*CFrame.new(d,0,0)).Position if G.kerb and G.kerb.kept(p)then doors+=1 end end
for _,d in ipairs({-q.L,0,q.L})do local p=q.f*V(d,0,q.W+4)end end end
local ks=""for k,c in pairs(kinds)do ks..=k.."="..c.." "end report("DRIFTS167 stand",n,ks,"longest",size,"in front of doors",doors,"tried",K.tried,"put",K.puts,"waiting",#K.waiting,"list",#K.list)ok(n>20,"few drifts "..n)ok(doors==0,"before doors "..doors)
local near,best for _,q in ipairs(K.list)do if q.p.Parent and q.kind=="a"then local d=(q.f.Position-V(v.x,0,v.z)).Magnitude if not best or d<best then near,best=q,d end end end
if near then local p=near.f.Position report("DRIFTS167 one",tostring(p-V(X,0,0)),"top",near.p.Position.Y+near.p.Size.Y/2-p.Y,"lowest",near.p.Position.Y-near.p.Size.Y/2-p.Y,tostring(near.p.Size))v.speed=60 local h0=K.hits K.step(p+V(0,2,0),v)ok(K.hits==h0+1 and v.speed<60 and near.p.Size.Y<near.size.Y*.5,"it did not burst")near.down=os.clock()-1 K.step(p+V(0,2,0),nil)ok(near.down~=nil,"rises before the eyes")for i=1,3 do task.wait(.55)K.step(p+V(90,2,0),nil)end ok(near.down==nil and near.p.Size==near.size,"not whole again")else ok(false,"none near")end
do local p=V(v.x,2,v.z)local t1=os.clock()for i=1,1000 do K.step(p,{speed=40})end report("DRIFTS167 cost ms driving",string.format("%.4f",(os.clock()-t1)))ok(os.clock()-t1<.12,"dear")end
local men=0 for i,m in ipairs(K.places)do K.step(V(m[1]+X,6,m[2]),nil)task.wait(1.15)K.step(V(m[1]+X,6,m[2]),nil)if K.men[i]then men+=1 end end report("DRIFTS167 snowmen",men,"of",#K.places)ok(men>=1,"no snowmen")
report(#bad==0 and "DRIFTS167 PASS"or "DRIFTS167 FAIL "..table.concat(bad," | "):sub(1,900))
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
-- 1798763656
