local PART={start=true,news152=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("3Bfi_Z^Q&;Fu6j80PA'6,$qR=>oM=70}C(&dt._rH6VUgd-IM? .U_H@gD1O#D&r^}4|5~WF@Q)5tQdV	'v,ZAZ_ f<B7Li@Z8Sh>'CJw|c7]8Q2@?Cg9O>OEh}AxPVprmx!6PWTvHBIN%uSG82b;S89UY`i^-geuFj)MSxQB;QE_w-m1R);k`z2e>@=qi-fX#rJ/V aBX7~t?lDBTbohS,vvX(+8mk[W[-IU(/2_HfO:O-G	@`y.4i>o78+,!o* h5P^{PW@bSu @[JQ`TDdd8nGkFz-$+BmWS!B[,B%, w1wRI1h wnAEC3$rLK?3<K7]:3!@3f6,-z>{9iJUfO6h97nOb_q$oB)<<R0:*lITdvwWa	>g// G+Wnx<M7mM-&w!@aZN_8^qC<Vvo9?)XD)Y^{{ihwzJ(` h*VXe6|Q>YDz1Y-i!+T!MbJ&mcv,CnO_f&=q,!_Dk&Z$3-F-Y!f=ue/zp*cAq@Bf}$Na1W.?6g~6;5E]gKSA6&Pan>L!s0(S7A=	C 	FUn'JoU3J106fG	o_+'uNL98ihtK	B2'NP,2hMBCBsk7sp+v4`J	 #(!0u{Q}V8<	vP!>7m7wLT#p;:n  r|&+}HyPd:-U?[JB?]1*&<K;%_.6$?!B&b-7{{/MqN]EPl,>L(N$P1>acv_HOLbk`@?<apT-Och(LrCbd.*bFzNwV,@`Os=d6~_	EIE&>O)k_}:QGS*xGX)Pz:O<Ys58+;[V/8PIW|j[nE>C2,caT2QxL'ffEH:b&Fi%ttf%Vb)-W}N#	y?_XL-#4`#U[}I_6#lM/_t-ZUNGFzi{DWaI+HU-oEHlbk7%mh^.?Br~30I~`z$~e=^M	ic(Y2b^S%=/P9uGaTp~d!GnpE(HHOFj[P	bD1R<	r$iw`E<O4nJ[Qzk8+	90!Z|vb 9~i]8	'M<g4F$qX/:a]s.O6^	>E<[rkAGi_.N42rfY~	WQ3:jZd6M5-]/_wA51~9!nA[.OrQN^ &oCS)du+QfDM|=[Ua<m<&-Dt/4G;=	RkjS/4EgL_IG	C[@$]}/A|}/?!M4wHfE	W]ilIHInEN[iC-P`o e'i&OIhBdsoNGEe&b2H4$l +F(zjEr;PyBD>%k&S{B0}<.~<$#	e/6RQH{|p	7ZxtMD	MD4l2gDbLDd*]BNai!h+&uNM%^Tb	l<^K{mUS4EFuW%37L=R@?0=?&		IodRN3Nu-%8IC`Kk9;6mdc}nqu(G'<SxwEZhI0S^jQ:%Ig:SzT8	S*,>2I;m`S%(IwPdZ;QMb+*R<3(zT;CxL.9-Fx:HMMuWr9'124YTJ1$8W(P~]'2agyg,DMsBNZI&c/@ )>U-&E|-&TI~M)RYRx?1ILC 2&]8#q@_zS3yR0sR:X}LKBzx'E0p]VDO[bIdYA*U%ALlVSv%Fq%luH8uPcAy|3-*j5EYJ[ZKb<{*gPm25$wHbX6{GdVp~BE=gw*U55Fa)^WZDAK%t@<Z)6&Be*QBL]yjG*ZF;yiUY>v4dHuJ:014GtTH&TMJ0qZTkY	i`$324Rb`Zf,m	R1SJ'JTo`Vh4)hh9bnn;X8OU(nqBTHR:wMFYJ1G8ZFR+r*}^NB%40h`F	g%PxQ/&	t;kU'cm4du9/)d~c(VDC [_	Ji4aWD8#0n0hJwVX'TPCma`<#x7b^d0GPVpZG&?eC3mv9:A/Ykr']ZnH5.+Al@^$ck(MxhY( p$~<P9Itb1{?#BMHQM7J%cBN+km&OiE%'J<T	U7.v=[H->sBfULG.0W:gO2@cqtJWh986#LvIS	<NMgCVbpD->eGE@Z-Fu? ]=78-a!Oyz<R,sGhwRKFx2'dG	.L`bu6Z74nXu%:!]dBX?dPmc0>R`K36Q-S0aR`Dc#c?)rMXLX(X!ESB8=p=$x/!~Ce@a-i<>T[f[@<VID%Juk!lEXLj(nmWk	IO,^]lc]8Qb~EQ,H*xwDo<19;Z%]lVDc>pC OF	6byNgKJhN	n=3txi.5:)[0<G~Y'QXkz1aqRUvt[	U.lV+YYgGAI*|vwVf_,8KC.f8-4[>1w&p%dabZ(tM`=T8GlX])26*	hX?=v-aVvoIUP7[v0{_:jJ.gn+mV0G'y{e&djnE<X>{gRO}G?BcxKK8&)~3)++dqv97PdPj>b+h?8z4 dz2*a#CD_h@!w.'FuDTBz7tc[773zb[#B~fB&RI.DAdd<-}9.'KwU+l6bukZG'zexPM6{h#t?':s:!nwWCj=}q]Lq$!rq)	=@R{!3a^#;tY^:.Xs-I8%|zKB/@]^G#Su4w?h<9B<;e|L6H3zS4=R[#>[] Ne{FSgp[kZ:C@lq3H[1dCd<Tp|`F-AC&*9G!x[~O/$QyI.]JC*}Z1IUeO.ag!EO3/dCkH]l[K9N(XXhbeF?W1`&jf.]:R9=%G!	4*Asf29GW~%;G2@XmVJKx0SYZ:SyVUq![/gzyFW1-a(OL vu2#@n~m1!;QrI|;XdYm8IEF	r%FJw]7g-,Mw	0TrLyO*-lvFE+ecOB<@(O;KU?km[G}G:>MZz '#x%jBV%!{#(uLWZ[5ozETb w_oZE-:?+bsJ.MCUR%G>uZfNQU6<M^srL5<5nP	gNu@t[[Feeb(, 1LZ+c*,~bU{`Z7=6M=@8=VLEr$&{VqeRZ7j-5c0<>'cvO%JY	1M<TVjk_v	b	UGUM&%5]cJQIR][T2J!aXk&J&SBt9G]wj	R	I-8T+b2P(NW`$Qo4q6hX_me&/<3FdaqTH43_T8NoV5P?;_syK;w,eN:*TGF.VAT[o9Jp#wOB.@Fl=1VZ7SV@8lQ4=Ct1Yf{r'*2=b	VIf COn$oCZJ<_51wmb &i6'*5PH)RF+7swA{rw8!XN+k}]NS=_{w,WLd%	f>*[<%@d#4	[e1*<F_J#orv7{79HYThYN5`~Lr2HmCyrb.k7<z{TJH;4N0+O;*Q.BxJXsM(S_&F<;Z2ZEck!0ps&Bk8gL[<8}*7G:;E8vew$Qd7puv(@I 6HcZ6ST#@K,E/V={%K |`3MBx2`~nkN)Ul2m1M	s{zH&U(KNs,,AZ26q43pMc<F6g A%_l@rOG~R>rwp><:mf=c9V?4q34j^/7NKAXku?{%lb]E2Wm?~19$a#(uz 8f-u.nNd+&[^4bhP=]YOoOqD}zL#3I0G`xqmv=%C ,+L J<Q/*IFQDd	j+k6hQ.p*<DJ|?24Ln8`x9e*6=Vj/dtN^.S5@,D lC?Hi_1X0{@.Y$:(mw.+~XY$/2otLh2>4fQsd`;rZ250KA+WFT~d&;R`5x$z,/R{c@x$3n1fW#-n_x=6mPgZdjH-N'`y=V7[2dd|X<qu<7ZTyDg8[PMr>fKG^sW%'HT-5ML6o2{9>hX6r@1jRXv^|U&YmKaCidD%A9^KT|@!E<Ao8Jrv/w1d6{[Tt:QE`lh'w-zp		_rJ+rErRTj(WC~AN,aoVT&:Bf!T%8W`mPM	ai/Y6c	Cqf,_cSMxBLB0-M9SA_*ky#-:HH&QC&qpTEL+c@C[(6,3R/$+BK(D?as	H8IsLoH1*y=$Mu*p{!iP 3?IZIb*[PxAK(eK*t!*TiJw^`K!Q_2q<7y'=0j?io`d2X5A8aa8H%X5c%@QR_ea}Qr;^rudr/qNITGsfgyU	+6.}PZ{aARq4/i(<*4|ROT{Wh`5VVDBGLlUGZoP	>kzM@3+#HA@^!je3k?qO#7B*Q$$^r9jkrbcLo.Qc2X0/{Pi{U1vw~XzG<*Xg [Lt5GnF*etv:|9mEx(^<kV6nCt*pqm{.]S{3R,SnV!MEedi2-vWcv{cPH;Q_Jjk4iU?n#s;!M!>WdFEJ%@KBJ2JUp47eRHbM#4DSy0y4X&|%=:,=a.n}/P7RI	95OpWrFeb*o[j1wS^$=xW_ILHk]99dea[7i<NG2neHJQA*[+I!b;+>/,|DqF*H7P;QR^VoxV_0iSb(2Zdyh93I8X(Bn,!#/h/7H!8|VgCCkYi)fR	hDGC3Nox/1D=r.sA:hS$R!bZ<{]LP5WQCPjU]U_? q0D&bR(;zn|JN8%f^^2%268pr]=Xu'KQAQ|5Z	Qv?f%vX|,lW0UC4a#[P^}yv!$2fHU'ICCAq5^kM_^a((H[Ek]A@4+3z,$-0Ho(?$eZC34B';ZGN493	:N$H-/2@NHV_zDtz1B`kDov?t;}(Iq1c]?M5&Oj !1oxOZBNH=jQ2SLiJ!II|RIfNF	)?3if Z#QOadV+w'dWr2UL).tym[@5]f;@DGt=	bLw/A|*gC1eO	K/LVyfG(4[DQ$8&'4pZ5!J}YD&XOWHrPSS/&]N+).=:WLP=B`g7ZbU`fGY!|:M$=c.@m&X2~4=*t]` >@	}B>]4v5m2VDt$i/4#!j*{E4tCdCvuF*5u*J321Muhjq0J8/OU?2$Q{T2_g>;}RqozKUI_e#l J4T:6`$ 	wi4D%H`X=?}VEVK:[Mh=GLu	yZ^g_B)OTe.DVY-+q+HFl`Dg%D:31,S':+(nNAURUSH8bm4LosfBXxL Fj9Ohk`w+	OwI/VDe@TA)4POIA=bb9QY,0d3~Vh/<'>+6Ij2;;=gmt7^h'!	;d*QR%L:{$t3Xp}Fs^1vwG}W6Qb3V@fs]Nz4>+K&xk8Q=j!UMgdJmD[G7lSXcbwLOFfOV>'K<#[*fww7!O*n^8ys!;Aske[|E5]Z5LC$|y<;NGQdrJaOdoCg>sN0j#BF7xFBsY'b1qe% d*HBKHFeJ;-Re8Z3b*^D2?fpGAPP8FT%; >Y.3o/eZFN$B)}M7cXT0S^v[<Ry{N^!,o#GyHCnN^U0T8My6}9a(rg{/DBCz)-X_<GoEep@ph`1$xuA2cL`$	e3bR%)Kw2,nC7;i^xQ&pzFKYw?*}~{M^=t9_~mF=*';]@P:~XS:^O(CPj1Ml,	gA4.E|JW^W#`V	7gaNV<}nCn7xc8B*8)+w Ev)r]K#lm|g0(27X->us/?FIP[~+!)?9&x*Xmz&$*J9-GZ3c$jXu ,DV_T1~.FzvLOUZS@0'`hx]:S5yW,I`s9r*	zEV=L;CQo>&68av?c.w[YN~FF6nEh=nZA)HPb_L-6RfX8@4/+@xA#Ug@/|>o+n8_0B`pe7_&c^JMKOw<nx!wFc#Qk3B2,B7R>Mf8*Xj<qN^NhG&?pWCkA0i8b-7tEHNk5E<lJ[MRz0VNzRWTAD?t	MAXA8zAjQ,q>%rN_BxqdJNBS1i`)EiVC.m>>0 }'IL5}b=Aia	)zf`SO>fc|qc~r=iR $idN(:!{+rZLGC[7.Q{F?ts Fo'Q(-2]L-$]Y3HkUG,)x_lU%V}e#)~GCq(DoID9?O).3RoR^@tS2lI9)pVwADv:O1Kil}g2g+@OBnlp{@ty$?0=Y*1]dk}UbT4uW&j[ z41-p^pgsyONaKjM|D7$6W)L;QG%)XrF,qm'ibTZDL;KC|*+8.(JA$|k+4m #T.WV%) {[	'W,{'B_Y5_J;Ao&[$o.lFq$ln{AtA6(9jO7*@88gF95u/<QGYVI+_dZI2Z	@C=#-4[&';chTLj#D~Q[-`EXK[GUqF[ 1W>BA4L+++TstFT&.lA.1;	Rz?A.6bkJ~62UB%7m.C.Rk3xu#3;uW%2OX4YLF_[8pk#;q3A|-Czb7sF%bq}[3n95GJ*O`Gz<!sC6XZ~j/XUQBfO[<@IC;!=%=3e#1_*[$_v_-[8y6M+ItLL/']p2$Is/A3L;h~*npC@r@+]7-].vlMwq37<q|5J=$E`|?%:`Hm/9*f.{t&R<hxae*m@VkaY	T8q`olW,~o5cbL$C%)r3!t8F6{br!xx%.DM^eP/^J/Xk=t	]>A!s]CM=0rt2Q%%$m0+>_B/u'zCA-0KP$bsYK^8Tp?0s/7AI.=6xrddN!rofBg?W>sQ$82p8*8zY* @}9_imG=f])wa';=/{l cc(V=q[5Ss,EFlqVHZ~IA_cTDsnE!awfG|f?@:Iyj5pY+I1P)o,ck3r*Jab!?,T-]akeJ^~'?eWPHx/VI*%tuU#(KAtu:jOYP2^b+O{$^E={pNpe.'i$QbGGZ]74@-S9,lcPU	/L#sjo7W:uf;aacX&UcCd>(Hz	hUGXn?S&V8=6.LU|^88O'5&!b>Pso19Zj9ABCNR*^	4^k93`3@wzC@/O8!!)4$Px}qPfNsOr	xk1]oQ&s	tS!}{fPE8N2jjZE:a>5Jm=W[h)<ca0!7!3YvLG9h7w Ed*Op}9V84y{13go^{mObp_EewLQ%?$?06c	rAQW!y'+/@	QIVCB. (md	-_WioRy9TQ/+	}K7FC5q{^Y&i'HnFm?4,iHz)b`6q5MpmmwK^~m>pZS~~AU8>3i<p(l92[V/RaVkl[ :$Y,,$S5nH~>!'/z0q.#RygO$J2Xtgo46K;~;@<kM-mB&3DULN;Jfz|LE8OjC:MumUG!e_t2`nMBsR1 %~iI(	PU<77B!ZfEEM5oU&B`3d25]=~;k jBk4$??V~4NW8=BPAY]_DhXGN|aACCk1`/16[o	YR[8Eekn[5qBsXWNX3dX`;?<D|G2:F4QbV<Zi'<AcW;W3E)as03)(XF:zr@DSY,fkC^7	^BhswlxRrRd$X_N ~VM>4tx{T0n8}{_<g;FB =VHE/zCc4[*1I2yY76hx};!Hd.	,$fxJpSe+Aiw-]SL~dn7tlI [mJchn%w1CBTG:vFqUtbK	9ahbrdZ%9AYOi!Fddh-J	t:(6M`%:o1W-M$Z}	)tdkiGoDzc>%dRmG<SU|b^b?Xn'MiGk:]Ej2lpF(Yk,>=a`jYhNIBlzJ,!u-A8cKe_@<3t{;|;W(J8_4:cR0ZyJ)i^J6Q,TT,6$nNg1Ix^9,'m!A%>mmLQE]hS#o+{O=o)tEjp4;0N	W4}_4B6UN|@r?4+>a,YY}M|J~=?Nt,j{2cMQ&%E`QDk5u:Zw	}k0^`&o6?D@q4ymK^EbB9s7w#zobA6TR=f=K,~Hsvx!civErVF}|Ck-[uv;P	IR=(+XfEd;%|?#q$*IhSTo42AFbsJ$F!4i>Ao|Ao~)&hKSRcOVTy6_?+W<2$}^cNWSWS_E.hjT0fBnx>)G~}	#F&m@D8PHow;zcGvCmDCW_:R/%}ql2`Hx'Hcm{! scW*IHR^!^&;6g8+*0H<8GIm=@Wr0$t9K=*-oDO_I^EY]AFSwF9C}$)#	y9FyLNNhzA{A/?-^h'55Z!Yfxq;)r_.S{R+p((90(G<-pq%@idHI25[6toJp8U&T2lD3`u|'6+q8H3d	]H!I_:W5I#)DjA^x3G4G=ehkF@[=QGJ@'+mrnuIE8I~+y(.C^rfR4U$v;)%>r19UAgZF^2^+GB3})ENG!)g||e_JhTi_k{BwGGT>=9W$D+_*)Xp$;fbTf [9_qL6pCeP6^Gzo9`4%g(w+M]4k]an3 {NTRB:#S8RQO~l,[LC[rq:cg)_E^C`.@!/JJ#;1+0& d8}- roZR;nYbEb1lF?:53Ks7&7&GDNE!,]6L.>As.d/V-9]eU#F;:;L@1qUUIN~JC_y-pA18So>	*Wns51bD~q'SQzT4o:U@fNIq!8!az]K< 5ML>+YU.:6^ a?*V	CV>QNfZ;1s--$9,}TP,wJd&7R!39P=+odJi,T$q,A-W*'_v0}sQnntS#Ig|XcE,lXC4!FPcuI~J[U%a{~+i}HgZ#osSP!U]w-@+ki	ji#3/mp Z1cg`pu}M)A%?r3(dEu6|	0v}XL.-xgtvX@BJ<E!|:H.8?O:+2$'bYsoLC:H:cOoA|x3?T$&,YtiW~*RLB.9zPcH0uXIUHBp8ia bgg-A?,m0&5;8^SIu5eChhAm/Ed-2?++Yl;hgQ!npI4^Icm_v0Pk`pC1k`X~d>txPK21c%~8*`@R>kW!ISG^;P)2!&XN;%_-UiEZV-WLjzgdM7;F(aTW@|,hq'd=ty3xHOl$#p0e+qe[C:8$;J^&*)43b5:m4e(4n3M@irU |yBWx+#78M(M&2]#5TEn;<6-r9[w/*l8^cc9`4b:VSN+^m*[YRH<Jl;0Q9*,d2rNr3G,&[*+aa.s>JvGf=O1u`qx3|-~lvzk:+N	b>oyK'!2H$Xc3Xq}=.U:q_TVQ0OCxE#D]_&-QuV`G!#T*ElRX)*MB'faZ?1RlKE	Zv`2lFobAmzyW,LeHKkS:*8'LWe+p*9$IiKb'~ait7ndA!!JOE8]Y37Tt]9F@Wz]C#<;6Vi}]YB!*aYk	F}Um	rTX_Qu'({>?8XHU,3Rx`HEhNe.Tw4GA&}rZ$|Y]01[B=}XF1?cNXU!f}Yw0nXWkt2kx NBdS08cX]1CK*oJ#3B(?*j>e!<k0a0Z('rMfdC1.o1H+cuQIV0cvG3T)^MXx ~q).DMj+Kv{cE9)	FDDv R(+Ow;*bafoStM?}<94m:nbL(W(@BIW@|3.ri4x}Vp;VBw~!NQX[9{(q9G66%B[sWPCf]Ltt~R#joE!QPo1{J>* },NXenlQs*~tQ=1*+u1=Q{6	T 4DSuO${yz9v',nA7PG&[sA]WTS(4#omraK@7c-19x%}B,N+Q$crSfL	U&?'D4!U=32GA2nc)X:0e} z]iNXa!6^,H {H^kP!%8c^YA[vD1|2{>=bbiE/	SkJ/49U9%bU0=f*FeN)&>c{FF16	IT2jU:<5{[21n^R2Xp<!MwDMM Hr*t+cE5.^~sF.OQeX+8*o-^W-(Fa!N(oBxZTNfGZT}z;,ep1?8CY[7'R+qgI5AWVAF}c+3Eh).G(01#Hl$L5<qjH76&p	F$MSN;./[}g/DTqa[ykZ0 'Sc:J^2~VdZ)eb_+Zj<@U)>44VoD	t=cb`%e_F/>}D|H.syue;NUZ>pc!hB_-af+$,Z-(PNGBh[qvKq MWu?*{C@^I2>mddKC#:M=2D:>DprQGCXx)66#('Sx:3c.#?L%*/6&	T;c7O4B5A!Hk/0< WH?0dcn?_2OZ(i_|QBGd<~}.Mc+WEaBb)A%Nk.VlznI;*7`N/~18T*G6]474b9D&EoLzC|SY=?]<,PRU~m+%e|`;i--)b*J-/dD>1YGqoj|m?1ZsT;;eP~OS[AK/|S&[Gx.Y6[zz'<I^k>3{]p)D?TxY CHVz$G.X+bm?Hpqp!1wsga7'd$Q0d`#)R7NOJ4/F1Dlw-NIY`T7UEc145M> ^?lY5Pxyei-]Frl	UpUdrDJpV1X!=hMY7?'<2T@G+~{Typs]Vsw9?caJ7eDlWDgfWN8c#(* <z!z6/Q3/VF0/s:1]&c/-RI)#)(eG:sRCP7 4:Z'>u uG3rVCMR.6pbCEDE$09fKQ*<'(KmFfPCAKWLT}LB[mZ%!oPiQ,t(2w,0ZNuo_Nx.$jD2<EO!+lg0Ab3#jq1z:()JIM~8>LZ>=:fv@oG}q5X[*R6qqPLn+.h{6 McdJMi+{[e:6MWNdqXV%GKJ4G@.h]^B9>6U6qW2<Rdrh;HfeA[CzTk&4r 7G9YkCzN+X)M>9A%.1Pp7j5#G.tEm]8Cng82TaP91+T6B]y}{`!$M_a9S8*7D I(l_?nWLVA>UAE2Th^:DY'&(-8X?=DN|<R|FlZ^j{-DZGk,Y% ^V63V11zzZa!F'?.;(H1u:,$I=vVND[5)s/ <qQI,5kJl.4Zhce2P/ng0HwJUV?^:}gSPLmu-A/0vT-UMv0EWf=ko}bO=BmB0U>)gX6Zn#Y$>shOz.>U*@Gg	~1Hdg[5 59_S,@r'p9];:({aR'G'aJ9<tBw@YBaQaV-`oX|ob3k6UMz&+'oNR7ZDdD^Ni}<jS!qAEH)^i^y[j^AoB	Rx5SM4/vfPEFX?'#e4J}'!mK7AI2lg%-W&:/Z60H!JsA_SC_bgakA.CcBEhXeM6?Z B$MWS3	%.{<gR4 V<Ed`~t3H;[Te5%`U$Sc5GZG%X07C	!=@@H	Z~LH6c?%[9>x.U_*[c[,8l.%[~3e-	7cAHgCO2*jP#//Y`,M.w4LT|d:/N#tiTcVHv43ynQzMUwoBi_>C9]Y<@s~TCf;Sza lTT5~43jQMGzcCQrRI%ojUo~1LHe!ISZ &#A17r.%gMUA<vxpRejB	P=nB-{bULoF$44U}#O^%Xi{)3bm|dS9RoAXE!%G:b;FtkhZJC{N`X+k0'[7|^+BcmU1{e/;/VSiY=Jm-FEt1%_V	k)(.NV0H*$mKOz0mc18QM}mj}o3p@-W8jsDOive39CB'e;}L<tdbGN6Z*zs!,G'yv$J`0yXj9IOZo7Q:1TBGY3_Bp_AEXyTqTPE:{D|njAd5br[>a*pbEUa]7Y,Y%}4t#p/QfJ|U(srhI[s{-6=[.Ww#'0=%aYAd,w$R:tRe'	1n(R?<2J,T#7m&K:V#xr3%0d[2}/`H'+fNuG0+VJ~.gkHR{/Z9LR,s_BH@ 05O$YSD`	M6AaF5)1J<(X}OstKE62H_wH}-A^[D4S:Hag.`*/2q_X|-Q06/+	v,YP(`S.V5aQ+WISn%_OG`&}Gsv>NL7~:IIqp)F1Ro|AnI*^_BES:KaX{pL('>eG=#37d.e+`]MuFf{CydTlK,&oW4D'a8R`HfDC|LnK:O%;USy,t(6;x&)BJ*=Qe1a=:g|$DVG9sH+V?6t<(VfD8[wvb8e.	SN^zC/H2;|K^caw+0P<^BIiH&Uy-z	_]I~*?Puq`F_n{/q>-_*NYp`Ny 8~#23~&8)%~a{k0r:X|->K?F2s)p=hcUM9A'OT(7z50*d1v_	*g/de*J4Du4Md^csKHV3tghcH;8_>G&*$(PDA)Y6b#/F7-X5/{?$]mx8Wgc_Tn'bCp:?0U?=~chP$	P{lS/}vct<)4D@b-D+SeJCr_6XO0FLIKlHb~ JtK''^TyjoQ-v |v<~u	@f-d2AUnPx_qP759H[?Dz'0ESTy1$IOcc!8!0>I:9UTphsr9BFG!}=$&@q=qu)9JH b9kA*IV2sS~&1/dO`qEUl160QA2x5'^XEh~gFj*Y.?`W.9nqXIdXQY'+F5G6mlso-NB:F:0FwO6gGQ$:0+TsFb]JTA@_n/6	 %ECQ)#w{nQNnlRga@UB0?ha_NUsF0G]k #^/-WO>#_dx1E}QD^@_:ed>>:rk.C<Yt|^/=[	EZyV/X.X	8d-*::OC	/RX @Y5OJ00-)` 9aUb)_l?fHOd$olSH+l,aJaCT`Jhzr!X:Yb]3On=yV6g{CTg>)G;BB;Afy;~*PI[o&E(78DFs8a=::Lfq}=@ I)gm0g3^ICv9V*Ve[~.cC@'{.ayTRvXI3p%G*N	F):7:re;gh4OB~;E^.'	RrYwt~k;K,CVs,RIH $<UZ7DmyI%dAxaDosw4`7z}-9t75:W:|ou;M!1;=BG8eap_x',kJP&	xs#2Q5Z+H,S;0vqy2*p&yI'zi4J+-eX`[|j?j-VG7$q^-' 	kiY&_W0N8A!kklpwk9I 4w/Vu`cdS?Em HP%,[bV{9N	>u|eOqh7u.4S/m99>wYUYa?O	rA?Es#vo1L/uLv=V2bYU3w@=!|~-t4;~b0dkJ%)u6[cA^}-d|IrC+Qd7lP'?_WHt0lYTZl#&96h5	mS{N,Vl%	@s	oM8^$qa&h`f)z$Uz!>z`^aUiB$_j#N	8.f0KQA;my/B=3uQ%g`RYS,^N2i`'Kdz+?z8^QEJ.TgJCZrf$-=yq3*LdXFy`035p!ok3X>P!Tosz7#9iA;$6`N?2tTmi(60`Xc0tew%S|J*AzV]!|P3#I	F~7Xz~'jOPOQT/5;e,[5j3:e{,QbW	%2N;vhNO^t$pgYxG0p<_*?}C`9JvVoXJ[u'Sk@c	`-<!|j);iIxP/%#%D{#u8ZaPG S`1E>W4D;vI9d:v^3OFSTHZ$Qd5BI+l/IZg qc&d	[$7Pdn^I6]&|ONU5AKH+%#PID|Kw~zw2fE ej@%+e/F/a_PNEJW/@m1z|$@Wy; C4]fR%nZy/?c^LsJO@h053ikr#	puH6O)/1eK:N9uJM$T	 pLae8' DkywnOJ5Y~mh/iMC8Zz`mA*NDv,lijAc8]3%T)3+ <7G_w&vD}6_*D6jDlF,el]Z^'$;iRNu:2lx,sye+<>_Z$!H6a8FriJuDEhM<=p~}Ev +n:Z.fZh	~@2!w3-#^sWjOHw8bJ=<^Bo<>jPrtGa 9,BDjVg/ {jC{1Xz=Vu7,6-Jc46paAH_0Tc:7m}/{c#)  9<M3'fsZ<e~^!p KKx`0YFyVId+rXHOp*tM_ke-?;9b1.HiQv2Wup;6N6%2Dad>7I57Gx@jVq/m{Y@dq#'1tHC`nZ0=EH'(COCL(Ub$wZ e &/EuaOZ.c%%DEXv4&8#ri5O|u_(0 1zjf&hB%}OX@EU,F@^Y5ZQCkGPg:N#jZvp0LJmYb8	%|	<>mr%_	X0(f72YWU%W1XonA#s)U'9TA$&MHD#b/_8'}#,+xw<vJ6{sELjsl3&}vQGewTIl=s`Y$K/f<EVf3Kc@;o(Rz>TKOD*UDoul%*^3|N:ujdj/AB{Xl7nty	WO.8AotZX#9Doh=U:0@ e{!mL>/wd#T!Xm ]U*'d`<5wI1]PW&^31d	naSc?|cN<3E >	tGQi!rmQzeb%>Gb_PZV8Yj[,j 5kk`;Y1f#YHri^%R+&YqbC9&R+'^zaZgbD@	&z`X'^wWXrxPO2 NY|gw^4?A]SF.t.tiL5|pL,.i+*|AWCP-VL%du3:_ZM7E+|/YH$j_kbH+!tVx!*^nbKW8/qo3@}p7ce	{/jbHI?aG0O[zg64 BAaW*JT+L_d*y0:4?TCC_58]9H<$^	W3?]Pf4VO@ a}lBx?42V49#JZnOF-_S|@8q(P([IVw;HtWowK`]D%,[EmWJ	#rRd!6IV2k&?gT@E/k)*lR|<GQ_h@?ur^xDx*Al#E-3U c%30@>F:){ K!'qwPFW'zE=@ <fqf-Bj5RIQH]:8s0;^io(6<8&~U]CW:3%n2V$=Cy9]X[pGeL3 $?Z#,K?DE4|Xq{P[2l.:&wpbo2wTd_QzRLVU'0$1B%:6i8188B[#x+{	,e9 5p-sk^2^K G##0n93.Wo,24:A%%Qm	uE{<i0Ul!0U/6mI%4xn|'rRgWSzD/M`*P{-21'fmOJ#Nh/UN1-c9+-`W{_?I	ITp[s['A5Y *-v9r4@;5Tz=*r<LxYUt0MIB$rw:/kXv9Z	rDi,BB*d$72%VEW-}Y3Rr2fc#Y] bY@2x^dZ#-XGJ>VSzC@4(q9?L26=zUgcl&p(;[/;EhV'BFraKS?<ac 19IWBfO>'?l2OT$MH@i7#z=QjO1~OA8N'q{iEt&PWk{dG`lIzhXU-<_WtlXUje9/UY7TMXtnq[[/u~7g^p	}'&r2SmJ=__>E)	*OZW%M!,zjECQG16@xp%EkJpT8_V:%lt2OqwlAb=+'% 7X=kV3(UO.%b9bZ.:_(/OZZ}&FZz#,_Cf57e5R@)L_~&r5VS)Bm]@FO]}e3=^}Bm(6K|SGD6+<J>YNz$3gwWhSXFCH&rqV'eauk*>	0W)9eVQ}Z]D[RiX(*~g_2(swLikC%DK,0k`!n=MCHW n@)b/>-ZiRd)cdDJkAroJ1iSl;JGj(1%P){|-jAn!&.>gS5@].&N:rh8wL)$w6pQL h;IpZ2OXA6k*q%?]RH8@yW%Kg+kS-b5vhL7c~!D()`(Jz^8d1AA#uwqCAtb0)9t/PF	b'a,k2n%ev	H2=J4~fm5s?V6/U6L3AQ|:s9~_iI/J}6q%0mft,X*AF'4nBul!-+(_)BBD7)V @:f2)6P,A.,&zH!/?JSHAr-8*$:pqB!_t/rK81MEe?FL=a7N5wPM]%7[v	6	v{Di7$2mLn:tEyz?I6L:ka+wZ#PM<<B$>_ gr2.>LNcFphNCgIew!./]S<R=`MTuK>nY-D7P%,2l&W<Q#tcy$EOSh&6c,?*UkTZ`g}k+;X=(EUQ+{6+aY@iE,g`IP-8zRmeU^=Wk!#Da7*{]+<7HA:+&?w`Oo*V-W=}3t`.Q(B[3Md%aay%a`5{~V		CmJ]Ih4N1,i^K~xFZ!#r?H[>|(:$z`;WQ7hIET1>dN6<}xJK]oD:UI/>S}M4Nq4#+N_xX.@yTr8`)B0_4WUZ;`GL3!.iuB4BuY:bh#(r&r3R<)&3!s@;i>ndA=}4;q,-Q0(S?SNi)`>yh)h0 F:i(h%&y^ti| }wR|P6<@QGv9yX{-{(FZox(,&wSa0@Kk)X6,PTuo+C^-~U:Yk@z'<Tcrmjt;R1up$	}}lU,6vs/T5vIKF7x/AJcAL(-/UOij(?mEG=	Cg^R#D]D_@	k(7dhHZ%,HL>lfL5B-QK{l'z;PB5x	g7El$Iq3O%$PTo !$QFHE,^8a~R`!GiHAvSi*BG$PjM52Dbl+`C%dmsa]=!_<fofR.E|P}j4q$-.#q35_a!]/_IFc>R?Q1NPYi8J(:d=j!1E8=Z^Cw({8xHIA(@r+|+i6*7,AGjkjg),##P#qb_<3 sHCDX.)?qFlWUZ|~	7&k^{-<4MJ NF^;q$m3JSL7v0wC.eOZ}.,SN4Z%A^d9ibEsl)KAev7`R=g[+@D8U-/]id|3l|L8+GLyMO%3U,VyB4AZ%5<!|MG@ 0^!zHpD^Xs.D)S$oiX+IU.jj-1T8Q,%^-*eup2)%NLu#z<{m@sv6E~H<@P;J4i2 ; 6:Rx +f~f!G<vheI1 !33,f!7VHlNDZh=A%t0n_pT:oz;Y5%pBx%+F|OG2*:6ISr_E`d.LB'q!W%QrZ=tj<	`IBx!w^r$3jy#>KbK?8o?_YXV2Ym{?	l{_^(2 A'>iXkWcQ%_A%KA}@]]>WS6l(40]=bp8o8V$&:DNXvgY_``,P`%o{4#W&Fw*,<5]A;L,o(0YNYVJ>?XK>0aL5=HPJ/UAJ'N<Md$7MtJxS)KiTYkkL&	Z	)XG	_0#47g#Zm3E4_#N)9aSfi(3X_3q6[.04rw5aC/x) Zo{1Fy`t=KBxPo	eR!9u>uNR71YyuLA.a@h9N12v/$gp'h3Yp*`?bW#TGGZgR$xyLb!]:-5s/4XMX1B&CN(V1< {x	B&Ci{.,lIM@(-- ?IodHlJef[[3Cx9*Wdm{b*<,0p}HZmc05# ^HE%=;dQA],x4?SYB}e?^6OX1Q`YYH0/}H]F`ra-2H)2Mo^-wTE]>qf5ovuK||/.HQ0p15F9{ZQV.0q!K,9E.06;N%J44pIw4TUj0(m(o;k7P_~qCH)'6<{;8}q4P]E^|V2ic:9<BphzR:NNX1jT?O5ZNGE-iKdG.^6)3<GAEEKUrAF>6L&T.Q/.3R&~8 2,bgShX[[K!;nzz6Z_vH[!*/4+&48Mu~$_,hC<~!Es#TG/H_K7zmJIqwcBKJEE8RoRc;2[[vwqNS6AWq$Cx}WQn^_qfBXbj+<@uP3p-HQl1?y/5#fn)bVa=y`NkY0can'hy8AM~f>A%G7+o!UT}XCAHd,0R*duHF21mlU}bRJCc0Hb7f0H]V^rcB{S!?D8~*S,7tQd -rOyVV]Wg_FDdvE&KH BS9eq	n)c6d:1^0@VeAY[?aY&VQ%+_+Nf#O02Vy*Qs/>Y)pIWl9u<^*|QyK[8Sy=r-(>YBh#KbBqYg'Wal:(l*dmsj!-F}1^,DO$-1;o:6_$$nV-a^J#ojXb^3 56b]='Jt)sntRx?,WJ0.4I;roH^xX]SdE+ fM%d.<f&,A.a~ET)$r&Kfm6SeL2Z-Z&f[yS{G40OKEfB[A2^AS2D~8h+)FP]s [Vo[lv^'-UF^?+6LQDoMT5P	WdPO#!NAC%?DUJ[*38>7x<7+&	1%!=]n$?3p'v=}Pb`uI$L^%s'_KR'>&gs};z^#&B1m1FK#`]PT}$Em`IG	xo^bnR[5A7j} :(O?m#.SV9}	H:!}-YkR3i2<T2ei*l{`xc+D};Kbtc)M) W.DJV	s7{c^R0y8	$`6?=90IU2~E.[CYRGi,,Oe{;xJ4:P.Xt.iwp# R .di4X5udd92Z<i:uNL*1+9vv<l	=I|F4!WXE,:j_*=%L+6C>0s2M/L4+[.4r<4K1j	+(XV1x$HHc-yOr[E+3D)#:NYcrDR^g8D%95eF*VG /6E$20;7I+q	tp/MM8P7k|E1v>DmraV$>kg	5G`$aOfmdLm;7z<.)hyO: Gm_Ey<UKi	brttK(;.<u&lqM@/926u>cI.	s%a=K]3f5= ZWRs.Y3]	u9x[ryqxeN^(z.q9Bu]@p1B;NvPplJ!*Ibp!O	??f9`bhikvggYU2.=r_}J{Ix2~=:3q9Ewk 3(T<VoW-^,4vG/Got+TmPmN,V  9z[Xz6cH=7Kwj**v:	8-r:@/|E?q%$Pt/PA;]wbs m#1T'BSkLj&|PROiGK<N^k98~C24DeB^^c_>3os^gTi&=T@N!$zMbiX!	U2W;$3~49BL!!8	WfSpMb+m6aoQ)=E	`>r0.F@'Vz2&Hl76m!trq,$S'Tj~rsv!*'XfR1/Tbq}DPUQ?Q*z'JOR^d'D)8%+r5`^	G'9A+#9j@)b<=_urR$31MZAb@Hip!?>3XN#~7_q-Dhlecd8GA=46%2E%#Hb}ylwDxx GRsV&U.BD6J-^^|yLq;)FI+Q%6^{- |A!*=;=)Ido{kcq}6xoQ_m;t4F~XkUk/S(%-2,fG@!j|43H:6H_FIoL,W`u]{I$ZI%6Q!JQZMj/?%[zUCC8Z{J	^R^/n}g=!3O.G)3oC9Tx^(_.G($JqGiRC:F1oFB	|0sb$^Y~0L~A'0I);KS-bZsScNsdl?yEZMTN#2`ep_~~<@1J,} 1,<+|:p63O*bBy_t+-%G/kfpD)+	&1$!Uw@#oR>=WrTLqVccnXfP2fL0aNSgWo;)cjnP)ftrpA33}/vJv+(H=drjG-x7S+f8kJuZ~4h][?*5Q,%Z*L*#{/S~'Bw+1't#)tSwF,tv8Eo&%oZ=%GoGAJ-#VNm|bvD4,%$Z/SLML`pNAmX,W#M}h/;*o/V*d]wW9E2_KXeA2X)>OaIVn)!XRB)FOVrkR63^Yk}@=jY^bbA~7%)-c/cQvVDGP(V=Wn}*0W8)g^*j)gW'Sv-6J+:`Zdq@8tSKum	SgC{kBbD|Qj,H]3MzF'^-oaSykCl!r-d}B#}SZt-l*;v_	1tv<=B=XWHN~C*e)RymJi8wD	XMm)eC2;x? cG,0gMI$aVHKv6_@OWtY!x^41n-f#*$tG	6Lm!/:vtAWT!(#bG/BAepwGLV;P|M)r*>]ASN~VP+<'J]b3%~Tj}V8p'5U3-d{.<KJ@C;0br]L=XmB:Q@6cR 8y@<DTc_.bsaX~D%4dw!syvT`G|#	Zy*m`U*[LkHY3_,NOHBrA4+0XLkB}b5q+k=|HKi%.?PbL>HHP1.IDv)dOV,djS.%[VXj-?bq124}u&O$Q[%O!?CgmOR-jQzC4w(* -v	.vFUqM(d8KRQp9y3K2>/xO!?/q~9UmdM5 HA?L0ZqdY[uZ,R#RJE8_u1$PDH k~G m'6qq3>[d.@_rUHF,4o$S`p*@	qpVJc8?T9PlV)n#'`wsbBnY~20(IbUKRceig #*8&R^@]bTGGmsQm>d+}Li:&+>{7Qfpm4RM=r_:)<gG-;SB6g(w6KJ`T06E^l	sM'HwYeU$C 4AH0UB. ]b,_q`'vr'(Z[>l28#O0Y@kca`MTd_)Lx`j=*Tf+MdI(/V;oo%$AJa<cvLc+#bEkf6'mPuoy*DO|)#JPL@f>gWZRC$7Z}6T1Th,hJu[=Vy_yG6?u43$Og8DX	9'$a#YkHCk@Amb{BbP5v;WGVB7i&9H.xCQDc^(eI6	Hm.1;J_WKW23JU;ityuCGp6H:,02d%	h#J$#nWd(~.5lSu3_O@/uKCzN95B,s-~lBLez@Q34++ 'Cf<A`bwqg)n=#.AHjTKP_]RF@s?/B,Ct7g!'{{Hr/2dtYDlmS_o2OsF	QV)K)1v#xhGLUXF(y	PisrLO>sJxr8D7db'1+^[R4nur]0==<B=Ad9}@Zg+m9! -_D'k .%YE]XaWq.~a=Y,i)wy}u~I.(i2A?]POFw>Aa)I7cP+h&`U $m#tR_CJU6}S+{N	n VWGF-exbLi6}[h+e8-3CUwH},7lW%2tuK$5cZi}.+HqV 3~,NU*+/8@89KIXBP6#GY@P0e}?5iH*ZuVk(ffWBZtKi$e	qAJ:fOd-'ym0!3^h64XYGF)5so'_/|?UG2F-%<Wmd	liR={,`/F]W>c[!=D&Q=*w=^,[6XfLb:6Pq+'$[O=Sq1*8  oUi:=sU:u-s:]c wL4aor`P0](T6[m5FZ+[${rF	adx*q@nC>FFa`+5>0.XDR4s*SY<ylkD9-1>&pf/._TueN(SXbw/!KIB$Q)K(*$&lNVEM/wM|'rO^DPR{-dKICuHlZt)KsIU?-CA3#&y>=`;/KR TNrX!mWaTW;mIh[7]{Af)':qM0JE/Ym5GdW(u_	GH.Zy=`*YS%wW[( x(7_4VxgR8ZZwI>2]x;_.!4NxD9;_'2(DNMR/	|$XT)Bs.QcZ][0r-<jGE-{G>J{dBBQ5Z.Y6vxj$A$`2w?x'KA|i&ij'R0mbp5uNu{C|*V}!f~[<m57UJ2#2f-&&LbXKdis/tbH3m~ mV`C_MERrW $hXT,2P>BE4A|)v/U<O,5y;mlRSaK --1`<&& I[IXa&//V@@5kaHrYbQPSpMPnY*x Cn2cLEtT]M1*p! v.v tqO0oC ji|<B&j`	]%_dUn./aHnye/N5e*~joKs'QdD6QH3sl&<,N]fOfCA0% [/8T??Zt%koP?Bpvq.W3`RvWDA~F@#d},6dT=?|k^C@?^-sN9axaJ n.wjZe.tihMQrxg4^h26	L}&oJM3n.m;.v9eG@gg/f@O!0M+Myf3VF_!b(9gZ0<]z0:Cqcbv~@I=NeS:&_`~12Y084D)>w:(32e	Wn,%I+uy;oSI<#96_3zUd{wSME,KtaGLV&PIa<mnrX7.lHy9Rw b7b$*J&U#obV1}T4!spe	S|f11714Rv)O=BdaVLvGg<0it?sOUJmy| (DoB)3Flckm,T*-taD:;f+G5:R98DZCw@ya|Qk&Q6Y;X`=-?iKjiV~Q1iVlfDSnbaB(h&2Bgqf|x_1='q&GCnuG0S~'Jr2]ML3$QchP#^ _dH(#1@/#e	,!X;ng?n$aFPHqjW&-liTUE<5p/(-F;QmVw7+%+dfF@m/r/L;EoP,K:/N~]u(}C#V]~qk:!NaAHZ`xoiN3$nUk8$wlg+-Ira8QA~C_NpuKH:fdm![28$_?BJ_;~JMN$Ea!f/ExvLRELtf2AIezV(,[eA<XV?y9L*-o<&86Es4B7j)D3Ys|>K#DbxZm2me7hl~mf34MGwTLB[X7;ZNB}t/unWa`wOq4%W%;~e' Zf*0s*<(/y8Ms46=c$H<M9^h]uFsWRr+P$|Q	<1jOCPsT#z(p&2~$^r=_VQB0xf$a@G{YyJ|RDe7~^A(6D}EIS83r}bBbe>D	OXd|i=ABs:>lZ_tW@&gE)k;~	Zq[vG2)msZ4.PmR[U?rc[7iO^?.LJCkvB4z*~ks!h	1**Q5}w2YM	Vv&VVfkeWy%7~dtSW_2*TF0j$uEms)G<[@8f;w|Lb==)`fTsn?XC*f1T*oKww*5oM}p.`OizB:O?*8D==&7l!ZNI6wC;b<Kyz9JDM4t-K6p>[)FoEe}>J	;|KB0t`,.7N(LD}^ail*h:zZLC_3n,n5YD PuKIrAkK.!]PHX_CI`5T;&65*6M/'2-Ut)(VvF?>	ZC:OED.Gh 0qw}c DdA#coEORVlUnzJzvR*tZ?B).`k^jZ)`w:XN+|z05c^T(Li=MW5vf(N.^|K 5#* #5'a,qEE;Fv5^/}q3PMez.N0G%ah|8(5aT;n*5W4FqgLT[Qe2H^^UE[S:MMrkZ@E.uA,QR@o+X!YF?e wGby|LjU1+<Q`?peRm8EkBy]*6KQzo`6n<_3yq^yy`&~rQ,lAPy8=V@P}I=oT+XAU+NdS,&	A#0$*3]LlG2OAr@w	E*;SE8}Yo!gYMbV:YcHgwQ'}GyCms2N4g3SB9Fp+)|R5IcgN/X!@{QKO_Y=A[bv~6v<uF4yE}36F >@o=o?t[&F|^;k>7#GT4$IoY[J M}IbyT#YDRJnH4D %3A8_N-!olJOOL|_9)ROYR*gxM=t~PJ5:+Uw-?6PUIO>Nxyl$F>n|9:`D_w:+p5GXVDgxoS/DyniZy%sdzpP9=}$nt3'9=IDVnE]y)xh'P{(BEM;mR]k-@<{!k-i=bXnjD+3 Ql0%~~E|v2Y'3M	CnY0_iS@uMH|3+K%QQh0XAWT4w)G+sM!7n4=O{TH5,[B7g	n%>:*AB>)6%z<fvIN.CO=gwm	)hF|:|9u+zk?I$I}h IbX+[M(^(;S0HPc{F}E)73OG0y	DQC';q&C2q|('K#HN!IE[!qn~_<N/%EI>TieE[dQg5-C;=1ID(,JzB~q44%s+3zXN(NJ	A4LXPzWjJ)S(sV`7+C@8QT39|1:ECnyN8cQZ,Jv_}8I1<6|@IZ53|UY0	?{IwO ;B'{OC1'GLDH_kM'21[i=[6>qH%Fs4!Srd~d7`t	F[e3Pt+<g_%zQ6{IJemV<vCw-_.=cW;*'1MXi4jU^uN%L%6n4sn<m0n,e#:sV6R+<&	(`$<TQC08BU1w>W7E<d_891&yG_uPRc	u1/sw2v72{2XIqO@P&R~R@ HM_y[;K_d )EU=|{AO:{evM%47NR_=^2)2>u@cX-C#SMP(nY'I|+5RF_w*}] sMoarG:'	*{m??Vodu/;Jm9Os*bL^+YO:C<[;$DH.5NFmU`5i?O!LG]M=NtQB!z=(-mp5SOrxrs;P$e= uZK$/D+^B	n>5XE%x.n>{nZ(L|:ZZEc>p)Xs 0SS!SmtQd+oQ-sc-E=A*v)^]6rfOZK;'F!0G`']m1YdXr{ xp/~U9_~D2,`T{VGPW3/W,{ w(R+@&`{3ARmO CZ~(xQHA_J9Ycm_{V46KFRWhB.7L_80%XifU^I0u~F?cejB?{20L7)1;|:$OU-}R+D*?K_7%/TM3O,fU[#VFq'('Az WGh+hSG56yr)]oF!jeBK_ [&9uVDe4WmhHQkH`u$7'&tc_3YCJJZ5~Lf@`>:.oP-T%4	BIQaUFn=6QkV=bBT+n(86Xv<W9oG!m}fV4cZsCBZ>25i-|1(6pAQiV'a$Iy,ISABPl0e`M<,P}='8tqF#=* gLNP<hCU[7Y){Ns/]X(P,S/qzF^4pkQ$E&+j+Z-TLX^e9:5c$a1Ds5g#90'`%g3MUkR:[Cz=XEsJ^f /36fzlPGx}IQG(Y^t$q?rD?.7kh&_Vw[lPr @/([R<P!.#a2/)J!B5 `)'HW'a_d|2`ss#4t$c	8Lgj}*~Wtk:o	d}6n,_`G*(]6V;Ukw| +w5CjM*(8Ph45r_+U+1fUXX8pVmE%>bcf,B8YQn]OcI.|md!Yyn7z!S&m4qfq)f-:L?XB)b?bt?Ux o&T	?;Iz#B MCX>Tn*0fr-Ax!TE)59ySCj}jh62r.3bXT<fU#IG	*9gU*c:_K9 EIwnsgLfU[JKh::LO;Jnc3[>JRZm2{'x.>x@;d%+92+S6KI! ]i*O4pL~Yc(4fx	A:.<MCt~)NIF>pDah'w1R^wK=SGhM9Z:GhpX;'GdVO`nq={2:+i$`-g564M0PX1?kI?#k}IL=4.g{-V9^//tK=w$`TqAfQN=GF)g@U%niNf)GUNQECf[n5@6qWLAPk/@zp=?;TNOHV;H)d#8ca]LMxR	V;N;%M|=LRD8	&h^iNmY?>4R0/12K(]aCc}#oRsXI_42DVp}%r1/1otX!%uXdg/C:9Y$oLRVi*7)ktX-fV5aw	=*$E~kYL#&HOeu1fm'm6M:'Q~vkp']tiwmXco3Lo(`}@1;C0hFh[.GY%a/'~H6On(f/6gk`xn)RY89@>&iJZM|%Kil69P68K9T!/K!bM$K-X;1VN_;G7VU[~G~IuB;S$XKrM0l1infFtRv !'`?IIlc>]N5&.JZl`27A]e*<Q&sHJiN[X*.b(_U_CHI:V7.<CLUi?h	>`2_66tJ**;mLb'-$5U,I1,ct2t5jc8&~MN?&tvug!_.,1YBIe608aa!sk]AI3aQRV+x^?K(B`l?8V#[>6o6./!ru%/+#}Kq&#1x'Jf^?|]MHh@s}X?JM.H5D+-%?D/7w?2u!v=KS@_KNi,v?^n5q:MG3=S',[u}(|Y;BgRV`p?(;V-;LlN)|`30<5	/v8X^kZJn)f[6D617ll_eS0C`t3ER-x-@w^#({sa|(ZQ%]V8eq$	ck&	b@P	{@ns4x5BR	HcwEU SE;z-j'u GyQk3j	$7XSkM1U=trLAK.4yL5Yi>~te><1T?o{%>Ot030Bc[e0;X:.7g}i7//M_=+P	P<:OLb|%GTnL<Hp-nasVFbJ_3%Dc@>}4*Gc2%f(Uv=4~WcYgE.YikGBqwS.B7z}6-se9E61$gs	<|?f!.!yK+H$$F$qaCqD84Ti9t~L-:b]Q(_~,r@aEvQ[OgI(e1dw^BKTL]25,Svs:HL#)[qs4 %6H[C@ME.PN]o33?A8vL`N	R<@!U?MP_b4QG)Vd>6o%tsQXCUZXax8Ny7a&goH7z^NOxgq]ppk.M4E5Zmbn!+t+9cc'~<qE.5P8iS('t7YXd4G%E|z-Kc37J#vpM^VydWpjJx:'$q[!&/`Z>0JkW3IaBTNac{c0o1:Dmg&dX8&qRQ%:5XY:-=<-y%af,}44l	`M,->mBb(I&(PDv92gZi5(OUe'0dg'~ne6nAj/PDd(;]n0KEg()A9G8n5h7: k6x@X_6!i~($cMy$J:Hb(J^w</%!kVpE1h.n_,?3NXs>~adWg&J)!u|_^2}ai+Pu2tclgs]8/tLW+721o/l/SUVGH]MnSTTw71*cHr94PhGP5A[{En]<]8)4e!9EN}I_	pGzbfL9d4NV!L~.YXx,L77^ffV2Fr']x!gAi,AF: w8HYyE;c	G%)QPHuFF(fg1lB9gQI*@){,9'mVir75=>M6oO*#5r;_>&*yy$2Cr_d!u3P#K{)k(g)>67Z(6N=ZDo'@/2?6Mp^,8Pw_HI4/S!j<<Dq3}QNt+T(}b[wmC-f$dE?X0I@E&F^Fg?J8L)C5%W1,A@-,)TA-=+J8QTH{i2@P+w6fR*Sb6TbQ1YEzKI!88GPQ7jRN~_]e(2#Un>d pLHk[u(B|I6<R:.qHa0J>sa`As]+<a2:qO Oc7XAYm)I?p`{;>T((<*ANUF'xBt]T&TDH/!	_J,*g@	r.BF46JN^85	JrIT)*wT.=6}s(gNq*wU(&b)rzI.x}YSfToZvO';tG(ErQW'Z)aL420:x_`M^vFy{Sox1s0|R$Kv7?KhdJ ,&Efg2%)R,}i)twC<>37}TYF:}zK/7QrH]]0v2F6CJD'1~<duScHEe!Xdi;	A15%Am2G:Y<oVS4-h]nurGrP_>32=>;Ntk%P-ZHE.rgR@=$	i!b,	)'U'q8yQH;Jo{;pq(M>44TcC{*u(M K>K(:-(T()WUL+D-:'%T-cq2y;8rW5A*s$5Ce~?WUxX'H.q_r=v/c6_rwt_(OI2zKbme?]C|Z?[.vo/&TI>ndP9]%by`Yhgv@[?^4	,#D_^WvGr]v@7,f['V<G*=hr5:[_D+$3&Q=5xYX:9TBY+b`7;k9A2d;<A9eY@uq,IUi<C!KVlVnHV}	c<:)rA.V1hUt-TXl~'NIZELw3[Re,3?pD-y+Bb!ULd;=f>}BNUgnNRT&{OQ;nmo')x7ID6YFU-G#.nrK#9ed|8Po8oYZj~_Q3@qPT$d&rj@9De3nlhW O*Y&M6&h,K{d/u^Oog{'h%~(5;Q I]A*mm!Oyd]K;:be5&%?-XNu#P!H!`#{T?{C_8z_(|Vd*YW_|{VRS41lzMXoZ?6hjJX*R8oA[62~<H_+qg~5n6#4CQc3V97U,0BzD;Kh,}4?xvS9i,1LRPJEbJ)0c[+$et;dG(@PILu/w*mE8$%9~<va?e,{aA`9#?4YV1$+I`z26v,j)%V86~U^ij) O&g*=E*dn	a^vA0(X`JkzCJu{QMQ<:#$oo( 5L)FcZAw<yT7[rhKL9$:F ~$VX0L_EV7m9tS	-ZXGL4Z<vc^-I#K+]mR'cPtJv'_B{1K.CIv#aY$*0>icDl	U:!AQM_:2whPc~@.VuUVF()EPD`!8zR?P_2MeZe2MP;q$I:'>2fR O]o=P&%^Ds0D7z,Y]3~Go[6Z'L5|~2W9YrgDt/]O#$&sLrlm2=CAPS)yb~E&a-s80[)S/cBMbc(Lg]vL%1}8Gw/:i;X$5/ld E.d=F(^G,c+7,L|6R7OHS'1.QrWawY=UC9;+Ut)epEWE(:-B<`#T |EKG e(2RV&wlIO0SBNNlAxSZW-<xMN37QW*#p]=9TRODt!wgR$d	Tv|i@%y$520v03Z*PeyZtiAJ+;;D>L%*X[ZH2L+`1)9&KyUV!+x3	G2z8HJAg]Q+QYLWn<.R<+t+QJklj|JQEVR?hV4FE2>=A*wajC8#d9^Bp,A=/8SnpaCC^b&6GX'vYEy$-zDTUmi'~'d?m>V^wxXK	c:-/yi%z8&	Ak*HzlPDZU<A N~sabd@gI`bDYCU)<zW1+d	v6VYJc QsSVRoIMy4N|Q3ra<dL4,#^KnZa|u^8V:||cG1BX]#@YL!S(S76Ir^ZxB$g1|XVOIiZ=4`DO#>WAzV1O]r<P{Y)!RV@W^},Qs$d G?!=,T0gA'4<:?>c/3b4 %N	kU:;)2{plT2J&<;l9$c`.YF^97<cMdMXtVmZ9KN6|U	!6)tZKU:C$Rc:6jGO>Mxo7t|3)'M57>K	^P}__-[^4J{Cz>W_(Hh~[G$PCu<2TA1bw-^)[)3&-E&sxR:z'X#u$UdN5i$!EIMd7F+$@{.AtJtKie lF2n)d(~Je64-%z_va8<bo&8SBS45a'E6,r<&C>(~,(T|](5$S	(H?IF;=u|8@+<0Z*J<Msx-	NUwDA_)lUAbZfIX;4AUGeSy~[hybN|M=]Zr8/D	fDnm0G16wV/gT&t ZY3TH%v#l3P*B5,CYFZmT%0>PF.EE-I8Ta*],G5be1v42:'x+b&9m%*fZ^P3B$.'j/[dH0cz#fu.+P)hv4?YjH7t-		XaLTpqptd3o)_`:fd8VdCd?XR-yDd)*BtEcS4U#W9{^@=B&M~%M[*,5BC%JG-BF0'FEHuC/nst7;!LxN		X1J}[E)|w}Rse~1L)VbzdSsHqIAQBa,#8{MA-4JnqEtd@FLGZ!wy#b!W3ls[~H2[;qy_QCcK~rt}/x92}KNKxA6;0j=eF7Y9Fq$5eF@/(]BxRs+o,Zb!rFn|HwIDYGw<!-1-ckz.nXnJ9@Y<w|RY&zf4iAc(GBQGRjh!;Q]_Cc:pHS;O92K${WA1svdj5bt&T5 o}7}a3yv$4CD=-C@=52]ya![OiY4PB-DU~fo1_)ja((%R?h=)bX%n|eG:~T)dv!hpZf&:NODq&(tw)'s14LvW*uEGyX~Yi?^qH893(QnNOn(hK2);Hs)d:GBtLO3)el-JWL.<$FSB?l)dBdp2o4Y(E%@Eo8gl1xr5oO#Z%0&2!LI%i84>T^} 2K+'r7J[L3>^Y8)*CkB!EcF<4JZ7vbaFNV3k'q%PL{/o~4tm|[XX{.N9T&Yv7c+g*66+:|@IqUyDl:Oz}H,$?FP<M0c v_2qYVKe{bH%	$,=a3:bD,~hZn@yV~V+{g5]H#-O`wU;]-j8$@$E> 2@?-;j8_S'FmX[rXY^Xl@xUq *MP|oK|jzMkSEO/W-=`6#9F7#33~Q1%[ g6%W	 L*VXPDkCBQ1z(e(htEZ]a^oNA?C[5EG@Fr~E&9zeFe=C38Cuz%KaNr?EN'Es'n+e}<R^@HB'4wRQc<ZQO]s#e<!j{~r9o>(b:;z[Hn <TW1$5wzh!eJ)'SFFu=O&8AxP$^ZvV8L9.aXz]YO?9tJ]|+@CaM?bT:Gfv=ZJp&Z;#L(l0*H)RFs7;g-]!2CM3dP|0:'ti]e2P$#|V%HZ}+:Z(zDU.3hMAU>+X{x0O T'?qY74?m|5O30:x:NC9=67oS9.jWYJRI]mI< n8vFPYa)7eE9tZ+V$sQd}!8DP_K,y3@3nEs~vmJ,G!e.l.+647@Kt z;m@cYRoygKf8,>{W)'g':d>_~'/AG.^6&{P5I]L?$aHJwP&Nz?*rc}0Vw]lG[7r;u=G9}Bt~J-Lm[E3:|&HI%cm}l,X0u9=+pl	|/+t#~K5W{E?{~WLS(}Z9d)0	&DZuW],lm`9w9=gltNSG4C9g3]6ELW?D00e|yUd??RBK1JA2FwjoM8s%y(O[$r?&W:a_|8])=zHpG;@7i}ZE&0lk..fLtP+SD@1|bZ6Irqr$m4f'5R}+AyJ+UsOI,jBo,)gHom<kI=@,|UCj9-Hex)Hq!Xm`x+Ul9sMW!(gEyq<='oi`F0FJ=U'VY'!d,2!im.LbP<8JR@dOCnof;!M2OP9PymuV9.UeMhkLz<qG8F[9,uAHDO7Z`^4vOO,[ZSEu@}a/p/SQs`'SPsIvexdR;4TI* o:8FDc.u&!%he?YTP_V$`+m@ScDgG`+XSZ|l^nDahrJ4NW{ ?1KhL@g[FaeFMO;m8+jEY	@<|.vx]EU$Ful++F(4 J:;&T_DB%:Yq	y1t[pJO_4h:Y%3A}8Zc;qbd(gc5-y@~3dnZ6GS(]kiu{3XLWkZD(.e+f:fOO:Ua#=i))c+Wc:/[K=tC~<s.I^qMlw%ho.$9Y,pJ& Z|@*P}3	fH/b?qdRO/,.divc<t07sZC/}Cj:7]L8bPLn*Z$7'cUI](2AE;-F%}zA60/Zs2tfT-}kn08~k&[gA){t*Y{$-M~ojXD)`sABFv/qBtd<f>#F;N[sF#@A1_syDGN$9S*R>`]vm 8bD<,]/k'Q5??	{n1tME$(M8$z}L&qpBDZY2E2CI.t13+d3G`L;J]&B1B		p&@od;k	(wdyn;B?7.>(w&=ML0Oe=a`j(E-w6mU2)]aM&HoO;Qw&,b'HJ?Sl6.l#c9'9:2-5pgEAW;~C^$R0Dd3.cLz]+e	&&>C=cwMj48HV%p!6{1avG%.*/ ~fBbhXy+`+Xn1tA#9k*<<pQyeoYQyLp22V;=[^OUPKIBI,RwMZRToEL_@7V_m@]zLls$_N3v771@9fbU1/FJF@Txb28U^t`'EH(A>L@BH,)I	iA;c~W1B^8qFIn`/wJdsTn	F@[RMW~9&Pb<Gn7+	m)a*$^7(ThA@d!!/D{bt;3pPkiU,Iws:%Bv5%y8^W?T'iz	1hgG=66x#M?Eu&hx(1vI)g5W`F8'co_nMS;euseYC{4 S{Mydl2as,<H=_]#UY9v<:=i0%4%m5WYTtJX^=2J/MctO.h`c>Jt!/Bce^6Qdub/vuRh>Ubw6}y_U(VJ(-isX,agt.[(r[Zq/Z{T{t[Z=bJ{nt	G*w|kb]QgIsZ<2<u?llvk=>CM]$3O3&$[8cwwO_(!u(~VO~@{DBX/6(e+h%ETpSB8F/!>J;]z(OKXv;E-[DCx&U<Fu>3qZ;0hFslg1xo^F|z/.5?X|3BL@8&T!<BJy0q]3EEqT8.Y`iCx	|_}I<c4|Z>LTGjw!77d2N09Xw$=6$+jh[IWT4^c$=W&uU-[QE?C_@+_S!E{p/xB]I&zv.C7WJ.?y1yKU$Wu%Pj?>]2Cn~K;6^tTpGvX$f^w&6NzN;9~7&LAU{:B-`2~OPk|kIW%Xcr&uF*1IJ;yX,5cT@tV(F);$OL;I`!<0~}I+MiH[C=_V -mc#N~]7CTJ|y29{e&(q:^7g1>^Z=E9uJ=$[{ol3z:v#-atba+63c+Di/u[P@s'3`_!(Ibt<1::&IPr`n@](]$D?Yjja0K9s[Z+[`7M1~:D9`snN[!fyYoaxCzb?XEeO)|(;MPH'6~ pO}j2p&iH@{-[A}jE+}W)jGKQ<o-N1Q9+lWS]7sEegZ;jZXukd,z3C21T@	7%o#1)i5{d!3*bAr	{_=DX1%i6uLL;>7HZhlu2K!HDh2Ee{ggy2&Xc^D^v<udlAkI:Ggh	]:Gcp1 /9W~<h4e%zK0e%oNoI}&sF@p#DV@=Gg+C @UnOT9f_ce5|B@d8[0walJUcf2XyoB52f)|U_t`ko3s?I=d+LBvUrm5gP%?f9$OXr;AL/<q@{$uhryyZDU<}^.+/cn) 9_nG,a<_Xxb)c4r93.0Bi._h*nKoT!);=/h6N#gF'QFF,-4)Mn'w&;pru)4[oPR=+}KRa+kU~$J1|SgQEQqym/)!j	;?Iq*$GZ2)$#55=Im,J.09-IqC=%/#d+$`3&M(,#8&U$xG+@0re=^~(,^= UKyXK,,N6_xxllZC|N> D&;8,Z6a@3bQ@_%lO/Qs[9w?LNjc0`J^'Ag*uY1<g]5*DO$ICaH`}MhqQCnT#:b*kP=;m}o>m;M5mq<hPc=m2;ejsYNy,!!W4T6AJ}^'H1[-E,#9cqU^{35`T=b=Rk'WI.IM*6n?%ka}35FUeJ:{fa@B@fI7RdZnt{HQdU^e&vH%7Sb]fm;2*J9ZWj)da{X$itXw=/G;T7@W].dj%!|C7U*Lgk$~h%	J<0r{,]_JN4iKhL],d]Eg/~{^_IFpEl41Ke,Y&1RdE_lJI}53hdJ<QL;CN~6})91>MMq)'[YGT=eR`+*^M+iAM9$|.39ixC@eOY_BD!Y{9XWs<xy2-pj57D	ZCIQQ$UT@?LvPO8u-l^F)](|Ouy!Oe.b<ba5#lM^2S1+	4~ZeaH#[	(ldi$23,%J5c%;Mq15aR%~F1Hbtx>MycbV:$6r;$[Kn@'U(VIt[2!W4(__QSo2f_4CrGBJXEZC|$+i>d#j@PbVZdOgV]gLA*x!4$ uq>ls8E#]mXJdqcqmr&k5,(SMSpQ`8:LN={%(HA=E5K=pX;.59iy6[Z{Hyi09 @TGx``Ka{JbwyWd.E5	%#-E#5VTXf$HYgaQK5p{>xTicAN`t|^(BRnRww9f(jozoN'm 53>c8O&7EF,t/%IaYM i$Z]*_0^+F_&k6c}.SCmhPd.LM>cTJ#tVHqI#x%,3oT-;hr3mk#II]&#nC-UDK7?$Wr4i:+M* nA8&]xeRa?Z=K}j4^CRo58fEkzB(WC+}E?44Icb6k/	*v*7qNi@S-9+`	F>X<.pbbb	SuqN2'<|iOUnB+`[,dnK ;Y6{w'Ox)ZG^~,1aQi`-n9yPj8w}n<$oq1T(AdYf{P_O+ImQpj;0Uv15j}m3,K$;s/ ^,e+A/X'Z<G<#BMU2@G'>Az2R]ij0|{^h{6;e_dv^e'#qLs&gj+[$;nOR'9<8(I@P_zZpcKA/oZ' UX?Z9fB[)<8p	BtmbS*G9@++2<p!u<L]W,cz6Tf&tz.F'8yx,'6@0w}q*}.'aLrfwwk1|@${j19/DyH `_'TJ)qGN6JpHpBb-Xd/38Vg{ybdA0:s%Q$<n1XS2|P;)g]F`8e+pgFPcrb2;2gF/ts',	09I>UW_LbwPUoeIl(9qd'3[T@ Y[K?8-e.VPM9ZCTBdVXV'6If _Z*WM:UA)?$jXqS9&T  fX:QAMHK3FI#V{^b/>JV'j[OH',D.U+R@Y3_%%FRgha;rTA3R?WPI<W^X:v:u*~;)HvS`0S:<Zhh_8@D=#aNCgdP`Zz92D@C@eG2XNVGLyuq!O7q;GLzbPE3xm&IUs!C!m,#VbVqyFfP=f*Co0[g=ln!<nA*!Iz2H35Pt1_TVWrQ{&B}80K04~!#z&oQz$,#4tcEz,u)^aM!3)~`fOw+jKoG]AakdCR'WS&pet~Zgne^$<$DsxMB#iMO!<5Sr;(3OXf|,&&z)#B{Y818WdK']jEKQcENcAYo$vxN =hyDf$ea=bQ+W]Z'W~`y5gQ?0eHoc!~[1XhK7ade|tBWi]}?79`w.xYi0<UvX& PzA;RMFZ{LP' YS;NF2SXx~oq?fhN PvTHA5.DK< nkE@G>#Q@y/M>}Q=F+P$!^p'L<j_wm3x3cF(Et3FU`So/AMj*5hg;Ad9oA,=M8f+t{@'o&=g_PyQkDXC'KXqX4>zyz/]O.U)IL&1%%L`J;$;idjEDIiG?DTN['NH4H(PmUp%8Cn{Y0ms1gxIi%+D0c8H0] lti`e$:Uc6jcDuxAs]!!dV;91Y8gm!)>xi/89 74D.bTYq!./+2X2aP7Jr$JM^CV%(q1+&x^tCD^hA;< e@91@Pqd`86A}^'biJ^0y<1Y:LKP*6bLFaFlpKj6SYr[	%^p+)nl.s%r%(.Y6APHz_aUo@.=I899=g1	o^^.xQ]d7,QZ!xvE2kR32`pP@<;>v9YB+s,}s -?X(afhX*J>Rg4'iI,d<<?U.EHTYBG<$-$9-	.`3'c)t!w[e5JkxLP-1uSN?>~?*Ug#Vqq@.QEy4R>N:8DT+;9<))5V(rb>R,sJ.><IC5``s/Ah/KSOfCD3QK##JQl`]	=pVpH8/@v@rrMSK1au$ ;K%i`RDvdDTTK>8KBBt~'nVPHAm}0q#z$b&J`>1sG;Yp^!!&oKP,CFl?Ai-6UOa2^@vjs74Y&	9[p-[]-Onbq	(4X}N&N]AT8L$4#rR|0t2@2KPpoMCL+=3VdhVHdGiQ:cL'^$GXH_dl3Mg8m2GlYI_AR]gpA&u%66)3qgaM>j`p<14&oDA1%>V*[_FtgXO6j>aU	^E=VUi`0)'Zu7BH$ SDZr.%,4p0x0dbS` ^Zd]J:3tbp`_J[:=&4f*XN;'7Q'1<#iG <Rq|~}Q'rxW#X-:Re:t84!O	MpK*pR#W7SYK]Z9;W4]hSQG{@o:43BOVx=ErD~JtV'[DxZ}I3a	dj#T#7JV0}uuZu``!E1e9&`>='_O!p446&M#j5LMxeieOp0%2j3&dB]Als-Kccts_S+0E{:QJR?^HP&X4sy3FxB'|Q~7)zs{ec2snTIY[B5i.EVH^sHE,d~9hnf:b/;k{S51tI42Ch >b$up7F,_c(b?w;?L-6qnQJ?#%4[)G$0yK0rgmMi,bQ8|w(ST.@J[Sa4OY`RP_Ik/+-9 IpTFAKA`_S6nJ#6<G#`QkH%*mjv4.R&7Jr-kdJa0I,;.d5*6Ct`U^/N&K e6Jl5P~S}$-r(ksO6-S1V6KkYQq<.`T L} 56]^+sU8]LkBkF[-teb+ DS#JxQeRxD~BBSW]6bj}+_a@#tl#RD`D7'%(2DDmx!E|XBg(dcD:6:KxeFH@KgKx;Kp;(*5yw[7 X{_}LImE,#x>In)R$N/_&3]Ir+/=*C?I=^/f*mF97$?+BQ15Pw]  *.{]	;hdq-#mk4siK46?jD,]i+yKVB?kcR[@15+nzO;8YA1~b1#F7'(^&w;U~WFbEQ6`EUj[}g;HFB G:lja:hJ~|s%!	.'NhsTpT6XZHj^f^$l+	p)vwajQIrZIl+R?ayI0w3m`&>dk?p85wa&ncW]1gVsm`z*)wA2SPmc*<~y_!e)p) H*o/h;%Zjy@McaVHq]QQ	.}X0EE jl,<NW&>y:GeK<dcxz8@z[B:e+E~+1[ C*(dQG?whF(&dDq=iL X*!#lY24]i'fYoW,)qh~ndi9OUy|	Ou%7/PM '/-VI(m1B`L7]m[PSMNntG{+FtKHU$R[vm46'g0	cXTh=^lNj$A&FmW+cNNfCN4h/8tT!U3W~4Gei9FY|/WDdxE|	%lZNHHmVmT@86+<:=b2@- d_?KjH!x+OsrRb2yrO8Ep/	Og{e:CN'!]WWv&QRj0b,DVR@}H3;P-M7F=*H	.Zad-2@WoB&of]j	Ev4Mb~Du-Y~xL61Dmk:T7Vwx(c{JCWdc(IPfmVy/)BAaa82W 2f#3A.jO?EeZC?&*lm1PidaD!k?TLP_R.3:|! r5<(h(FR7K:1l:Z./(7%/vP%	6?4q1Q%rC 3>pZ|+TC>J9*m#GzN2YDQbKF!Ss}KPB-,@yLH#	_x:AWh}O`;YDi)K0L[Ko8I)qk;uc	mPg/k nAVwUvE<oO!P<iw&v^Zu60CSR&bHV{WM'#%U}})znnGD_hY#16l!)&aNu k9vU,YQGDiECvZDF Qji3d'*KTf[,w|	Ob}6hZLB^zCvS#K=W'N;mm/N0nGi6F*'!MZAPmdJgxQh)GV7eEVEbj@p&&6>ums.-T(G<#T	%3F]?|k,KC[]4#LyW?IM{pc#T2dmDT&-:ngH8k8l-GiGJN[R;tRU9ThqC]('=V.S?3[;8v,rwQ8rzHp/9Sn3nX8ni%,ivUWZIvj>Ep;HWHI#{oY2}>M	vN	e:$V9.#[,V*uw5Hd9u4(#r3VFEYd;K?phSe[Bc-dM3+&O1T{q87 bb/u0Z<2Z*1:HI7!6XgIXAGP'x`1LLM$u1^>xXpFYUCJa^9Hi._=A|9P+H`A*-<J)D^S$.Tg@5+d-WXeqZs'r25<6S_|J^fiU$b%-G`(QO%o*iQ_sS~0LY,~2'-,xNJScD3nA=b`xgPT%n{PZa+:VDEltT (cXMJ&gT_57/Hq7o'[,]CoA)z@C,	z&QJ$V5]A#WOQrJ7.Ol13h{aIYZqRm $4x8:J`M*?]c6E1><'hz3ToV`Yl`%(mcE_zkdxq+y`[(>o1$0UkufFv}/gkAq1n]^s9a8d9_|7#j$vGTxY*O7:Th~L=??)[z72pagQ<gE6_ZKW&xg%aE{g=%Qvd)X{B/gAR pVx>N~'q=g(Pmb[RVn+I;$xxu20_@y~x2]8#[.;TT:n 4Z4fkIONnFA(yg-sOC<qQ)II>_q:c&yf}`_-[e~;3SvSyO>lnHYk,D'L?-	(FEk'z>rD-$<z7qc{dU|HT0v66S'>Bd/8Cc}$v!z_QuwhnAqfc:%?_f+ hk#	twfv}+4~@>+X2')(hZ*FRt4th@op!2C=E3!n&G0#fP54/*vDFwx.(36gkbZ:sQ]?f^h*wu~Cm`RK,ub6NWfB5@^/E<P*.!GpGN:Zeza6IP4vyt)	@ms^U778v9d0#c,$3x1u)z?3PB;>KyLoT:		|%V0I~'hC)/{_4SGTu+MD1%uRAaz#O29XE?i]P	5(_<ybyEeAooO5+4TiNXI?Ox ?/4uMVMP61+GU#-}dr~%XHmff]Yj}%W7-?cm_FaIu}%TSGq:SS?CxRT6$j;j_JjTd|N+X	]S>gxV be,lx(UC#[C.$m?GpKv6{ 6K[UymIoq_BarO 2oy5U8u$1R]QcvH{Bx[/nhUJeL('3_:_ nWu2_H&IN6R;Zf64+N9:%:(2RX(ep>_p,3gX	HR)*_C:hPQ':pTESI[twYt;'!)6UzqNQcSP|4`z-]f=]TnBx,/X{RxD-tsPpgwmA)5p~pOp>G{]3h[a,UaX+?VpuMM/Wc-$v=E2P3M{SfW	J#kLJH_F6/te}zL+^K))XFWrV~aV^wvk%r=_uHc?71=aKuL+~P6[m*b{ho%DEH[yYQ:4z*!(c_zeZO||AvSD^^VP@m1/xs*Azu^Sj+$+K`4wY&r)rdydC@0QI@LX[~BI*[;m28-R|Vzo'%{?+n7P(e s,[L]33a%aDsLeZ(Ir701a3`RM~~<+L%VI_9*B#kRW15+{G+	ZJ2J8[RS!#F>b]>k7}?}< P1cqI0;Ho;x+Pa5AZF%/4?7sFC%x1L-Eq6M;3_';8Y4$k?=OaDg2K |,]gK</kqRGRj2	D}N!.VGWV/+SX-40VZe8Gw3m)S	FNDv?8<3/4cHCJ^A!DSEA6#bf*)+{`]%u0IZ`fp#[b&z@/J^U5tXaVg/}Nx<0JZ'Y+Xs6C/J:nSTB`X@.#$UVGY .%t<]_`JI@]QYQ>$CX9s0.lA`v(*`M5_@}6=T6 Tul.'s+LL}%kf6Q5g+WJv,e:88}YH@7IthlQnU!7U/FyLk2tpQl_ <;mi22@Eku?;PU-?B`#e1]ZFLxd_XA3Pct9E9|~8EipL^#u%|[2/'G5aJB~OJ1F';J.F5p8Z;%xCt	[a3;/f(;-zbx|WlDqz^b55'v? }n476i!d5TAlaVGE>u7F+fn$xJ4%9(f[|JgB/DxG'N	%lqhF^rxLNxK>6|LUJsIXhJ@ba2ktX_;,t+#4]W3%v.i-!h!)X~^k8S2z[1{*Rndpr(S(	3%'n8D`JbD!<.dWq8bF1``C:s4tB	AV%E'O,b0ZsT9V tL&fr{cy'hz!Q36*DtSOAg*q,ZMmn:Y,{R}W4K/!7M?DMMXe0eg%'ju(6Xar,7K+~p8_ @dLFO/D#~oCE`.r*Il=#d28ET<:qARfT]Aw:OPZ-R!l{XZioR'Gqg?~njNrdhEN?JH4IF8D,&d`&;m`j}0FAq'Jt?F_w=$^:;~s:ZQiBd] <AD3b*n:s%jP8EO<!Qc4a!zf@#Q!U5nQdxSNFdO7.6/]$NV:IU,?h#)[/Q35[B]A7Rf_6JpB9S8**qRs*R7A-7v[,gD)]=J7XY0(L66{TEZIP,*'+|g!Te'@/v8or$+a_LM!A]7!LCPIL5+1zIT	a@R.HQ'1e,pwJGTH132#9L|}ZL	d$CpAF~%i2B5cpoTQmG1Q(1h.&U.cQ	V8B*Q(J=i^&?*[GgH:T?g6]*H^S7!s|,I>V'TKU53><3`a(s6]L4]g)$.Xf4t,6>I8O/XSbvDvMA&^M^2,U^DD*,~=L&@)ZS^3XQ`b5~@aoP|2%s5QNL?y`(Qmjq~(XyBo(c5MT-C5PY*)NH6%1N0DYGlt>Lw`(C44EjqZ~>d3LxFMaP]{$YES(S21o_L	QfP?xtdql$,v#dYZXZi(O*@,J EoN:_`@w[-de^xm*O'8p#Q.//LoC5oGi~.e	(5VK^ReKHDWeF:]* K?WYQ:4)^&m{[kV oH^|>):}'Vg20?RfyScFWc(6D-L	6``kVFo5WKJSY>3.%8LW	%tDuH/4;-t..+=dgZpvbC3;d;;@(_WK8yE_za7~JLF)yhU[ fg>'l/;4NU	6]RcoIY(#])JTFG=FmD-?s^g9E_kB2=09+_lwgd7rO>l[oW}?:C9fO; Z!dQz{NFHao>OJFA|y/48sE>v1h&#@?.ak<nrpdwdUtOQe_ry1OHS#WHn{Jep2ACi{5`dKP-~7s{^~ev[<A}$:%$A{E!Ka6J[G	O_CxlHP-kVgG;@:hXIS5]8N58	*h#k^eE9BR/eP(W>@:w{Zp|UzWTDcB(T#[r]Wp/nod`+T^rqmEY7<M,@]{T_pU3oX+<<=1S+T|L/Q+Ia9=4/fJ8Ur07s33-V({81a5]$YQ#E!Z0z8Y0`0b{-/HA!E;&]=IBaOne+@&LHSwK(bA]`L1TLvWKBWt0 R'h9n;Jk'O-fO.vX%,5peF;t	tcew$2./,XKr1>BFmFIER?2|>!E0IhR+c46t?768gMDMr;FT]px#Mu76m:H|3WMkeR<Y7al07CN<R|[8(O%r7# ^lJ9,FAkWJ_l$Gi=@&Rx)kbmU?3RV> ,q63JVusnm6g8SrIRrng9.SuP</{yY~`K5!4x!BPEoazMg8:;-(({(+O+>q86)M3b2:*k^MW$R+`!0<WGe?'~s{8/+q)3.^0SDL4Eplc!SB<Kpg'u-L6~HSlr/-.U7#	A29mt<c(3$W(^OrR[(CTg+=]cO ,(0DO{3Rl'PIif>iXPGFb5M!9 ,IY!|UI0=*iH9G_RB&))Qx1'/xr%I#y8^TL82(i3]bJ1I?O.0a7@t4?;gK] Z1q*Ae9!?:IV<]L>:-.T_1Mg[ING;jR}.d!#:G+9oAj-.7i%Z!n3=x3foDOa@yY(JDVkq>oXLg*>!Z)U;!P	zVT+U@#'0GC9/HJ6S]ejHXO<,q<)4@J%%9/Onq$>{9C/6]R;A1AbJgtgpB=]Z|5V;~Cna<:nRMEWhsx_liTC!&1mr	(}|<#7$?guM$#inN(K_)q^QEF`(Ui.*C+Q+`E/)9[2?-/AVZ+^CvBUI77SK-T>#BPEuk&OS,j|0T`_9o,K!#? Ofs{xDUqbda_>3<SugVZv37gr4xLY:MG:g EiQxBYZ!f'ZRpH aOHH)*{;:woHLN$k)WmE0_9rRdWm=w^[$XEyc.rEk5:'TS:m2m|1EaCo(`9<S.^I@:oiTo]1}B/VOU8g7hU#%!CmG%!RQv4URsn86#(*V&r{,>u71LMvm ^Pvm^S4I{LK$=+?X:wPH-!h0C T6V(gFV`4p&FXkidZ2=OgGQ};,&V_||=(sR6O4Y%Tx9{E!i@5yA<q~ pgIg,H ]Nzj{'<NoatitvyT58@jfaM`FYxc5F9f8w}R#4~6_52hT 397q/zW[,DsW$@MT UW~,2dx!25)he`=h(]w4:~>AJ8'/yze.MPD$LEY>V	EV'Y)?]!HQ^#VM.v|6M'4SgwjdBfu.S'x*zFj; SjN$*W%Y_moqW^p1]:3H=D9A g o!6f$}daj*w?WAcALS9u	HZG#!l7b52b_M,)C?Z2('7LMeb:gG@TmNbME?hKV/@m52%2@J3_af*`f?`4<!$bDvWG`Xc2o(xjVFFy'F;_e	lBBj!;q;v=K4OH$[-)<G~5$zZxIQ{C(.H6V8@l&KlZS5@3LXN*uW`>aYE8oAWk-W+N-e1W_xk6$a):gEf=cZ8)9d`a#U5Q;,+cTd5Zo{|+Ia {K2m1s Vo7D+5GXlD5vhzK5Yia ;2,E-e0,)W cPjG+c'//f_9H&nFk!DH12Qt=QA23EcB[CX{I{ZVw::@nX#-X&)Xj@*6mbyM7sUx@3^aYNLS5qq-W|6X)Ml(bdy`FJgE/R%_/A;1[e;'+u	}F3r~l#189i=JX!>Wt|B7g[ hAB?+U%WfcF)rq_1#+pg)/xSXJ|{&M!RG0aJLFS.@8iHRN$Gyti_o3Rl	x8euJiW{}u%94v<Fi87]5$w8C8iKP`Y:vrKK <@*)+~0lG8&FZK&IGRs$^680O44Q=m$vCQiXNVLg3Cg6=t{WI'%nNl3	O>LCP? VQwmaX.a9ABCIPs%DT'GHbRAtkgeU,%OjG@Fu_,w_)]KqQ*=2!07CKq1R>tA~(D';S4kmM4|]	X'54 xLO78C0X5rjrGKD2H:?+D$S?IdXW>b06b`F}SA<QegvP^OEfJhNMVh&=z'>I'2=uCGtz+gf$TBH*ZVI?-k	2O-!)!2dp$$b=eBJ-UofLzn1|r_Kq;y5Ui<6rZA(^<H 4ZY}@%$hZ?wvEeh&NMYR6CPBMsd;nI,_@#<&H{~kDI_ic^&+A//b0r>sD]-i.ye8.O4V_,4Zk.7?k1@co/fIJ> `,t%3crR2%;F=Ph8|`;rS^y>/ wdX~6o ^ppOV'}neG;$|J	]8)haDfYyJwE=o}{h86=ACLe?gbDje<9.p]bfV7y=%F&,BED~i2d~=K7&k)C7a-QfM4S5J[mnOzl!sIB$KU+J$QNH	];ZF@D5*}<. X[NZG, ?SuT<JKqBADm:%$_t[LH`ulA>3O!>c 99W8M^Fcm2^jf1F%n3V[JOK_3JC`u$NhB$U?OnsG6( J[.N[xXyW^%[xm-]fauiPGY)w{3w,vUv5Yo%A?GYfq<+paGZ<<~O`s;~qU|*8(EM5lM2m/'Xs6R/Y7*P2Lnid	=Z`o1h{#BOX?B02<?%Z$eb/p F!jyd	Kr:a0>Oj+sFkUV	_Xv4aq;H7j0;I=_}6_Oi|EV2W|O </mP$H7o&*AnrC/QPpUM]]C79`k,aRf06v3LX&#]RV7.APF ^}W-l?f7Xb`+b~FqdUzF{EPvr veLX/?gZ'PxMxoed*:q$lwsS4BXUEF``JJ2Z	 a!}qP]9c1Rc[JWSb>iLm(WDd82!~?,rtj5PGW3#z5|P>r~?Un.HV7S!Hj&o U`N+<Z][}'l.>'0BU+90s0|'NaTLZp8@N2A0Wi;|, BRI{XHc?}RD;Ddbw	5x~K.?04ppoG'=U05<2Fsjd;F_<ynOnx1&	eyScUo7+(t3xO%.to6Y?<,[ wF!/w2V|Q*yPZDn,&[hOH[?!Mw=9Hr7G	~8zJy5/!{Q``&JCtcB aKp2ku14c,z+VK3.Eo~|_T @oP!NOACjE_  =KU0-'fN4cq	-2hTFc?<pp3,^UlOUB=-NbGy`#hF%PCZMU^r.XcX7OVb-kK!@ZheJN6*dH:-VFBI^w+TrRY6!svwYYq$~+T.}Sa%#]e'ZbL	bearkXrC*V?)GgVwC9Xd,$_CS%I%rZ_2uE:w#5qLSR>PS1Q)Ag+rHzoG?H7OE6D-w-PFm!x](P%zUb	~Iw/SH=/!CUG',r#|+6utY;{LNw.LVw6/NzTi(P]3@g}%.bEOKZF|QeMO[#N;_kc'f~e76!n?#a?S>xcC@N?o-K(mBA*]o%a!2vC2vnNAIg.FVRsdACv^ft3%z[!ShP`1~23M=3a%<*8 Z`u?,I[BuNQ1Gz7	5W4X/>w1)kI!9K6s7I0c^dD^NLh}@]q}.RY+VS&-I4vm+bBtG53PB*PWcc$=_FT=AZe#T^mH&sA[7@IcGYkG@_Qvr~.mhuBzn7.  I~?(b	dKF1+-WVL/K?8f`I4n;jd=6>aFcs+r+7Y	VF:bm:/=jS}5OS6%C^EcawN`7w#z52	M2Hc~GoJ~cv^T^g1w$DG~d.Z9!|2GK*qY*DJ2dGf,^lY`)^(n@(I3{l'U~VK<#XL4=Z~_bS42IajXEI8LXm8;42_UFj=vZ./k*)j$[*H?J;'18Lj6%@T#R*CcqIH=ayCfMw@a*_h#%u&Q-[$><=fo)N&rnO4/%ne`J_pcbG||wu#Z:;`dP}XSN%kL/F_C-H+a2= ;x&e~<O6>!#6E|voB?;6A*Lye	]=]x3m9%5n@7ms,9MEBq8,;78EGiWaU41<e7P9Dp}{F55	U;Rh}?VpCmPQ;Tt0H}w.%wh!!2|k9[t)?;sG%	r3PMO7p_Q^l$Rk2+-dQBv:R}aA1J%#P,cF,}72KT<2	uR]bqY0)~0$&Kc3/zRFhF*J^KwHz?K8tlJ %iR-Xkz10mi*R}wQbZZ)HN'1+_U,)Y/pdiTIc9B68CmTK;$+q[_NgJ&OJm;@	pB6cB'd/aHqg	l[;t*M;q]Z@	r%$(Fcs &>Iu0dTXV|TmFf;^y !V7,>(jp?%djI:,snyD%g>p^or6GLN|B:j9]1`dVqVo=/sR})O%|g;bjHI#t]W{)d6]?MLkAj~Y%fSN!l,,=eK'0B}k^=aWPeN	+Bydcn(]ogrHzU{ arc x2>L]kwy4[zLI5pT~Z]R^OIq+l-X@MvOs-Ww0^ne*FeD8GRLr.9J[x'5[4;K-[*	Rk)SR=Ry|5ni#%'_5)E$@Ci_eUwJ`6b$E.@x&igJ08y4?8G!#~;(e~WJ#nd23x2~iteN*~,(Z2wC3dG=5=Lq`>QlSas!~NX.6%P#		21G9?Kjs%SbTp:TzV bxQ#LS5>LlH*KqNrbrGht	#Pu%2Vz2Z6c+XtH/v(*4OXIQJUp	5Xi!g(;K	wJdf%.dL0OiUZnw-M4@qOKa!nt>%y+efIjH1qHPd-ay{c(;_*UUb;D)/`aLDUoS8.	|0!q9xfk,p^LiCGOT'CD|N2HHs?:KN4W1Z(Nuso!P++1;YadM+o<%Jc`H+}/L!Sv?Os[DW$!A#-cuht9^R^:'5X@`*9::YC[WxI7[26'$VaWX=U<%])BSK6#H}Kcsf`^1Qqs/C<|m;$,Qi@06.>O:.<_Pb&K4K*Rs3LT,9-@#0waN&/|}E*C<25^c] snL-gS$g^O>|O::<2Ht,N*Od=<G}Rs(;TRq/~65/XPE%VGgKoN0 1L`[RNIe/}L7@E,}PBX5]!r,;.4GA@')'=c;9c= :~MH=UgSI,+&0-SJ`G	h#Fat.z=.!#l3NH=Y+=@X0//kKe+yV~8NzaiH6JQcT}oW@dRfjjBwX!:n[i6o}Wcef}	EVmtnW)#d5UJA_RXRv'];_NJ7DVrs&FgVS{}wh046nGPZ!;`}R&*T9VIO;KtUg&U/Ww`lB6B*V!s;?lvw0.XMoYhEKra&JaLGs@jh,JBV$D&}HFDYcs0{~ O['7c8`bU	LG1SpL'1,)/xSkd%m6FSr7W+	D<YhTfX/L++2*@w-KiUgnGC$+dgc&optMz6W&2X0?RlRTE)di(!qax'6y*Av7rzR{I(<5#_j5QDLRunS0h6^G?-VX|xd8'8-,/2T[8p5?4	z})AqDo%d!/s&k[<`&eF,2}2	L9[-x,(VB(E2<[4U^OwY`KuU[5Ur#NucMn)~MM({az}kDe@_JaFL/R11Jes=NEG@K|`)`nl4}p`RwKWaCYC('3Q_0$z#9Mv8QED; QKv[b2RD<nmQ!EF%4S`to!+H$}(w_Xk9xQZ)pP3~*{bQtLmf.WxV~1eA2[&`!Z#GBV'xIk.mU}^}K].#]Zpf#;/#	Pky~'kR5TbrV$_$>+##DMcB63$brjg/%|	nkE]D=QEXcqMSii+A.oGH%s2.V3ZaHE>yB<4~I1GJ@@;odq~yM>7rXa95BN.MP%?WaXLk[A	-CHA,gP2E-CYPxV2Bbxl*0DA$'|AVP#VaFuO7J=:Y*=.;,Vg_rsN<Pt:M*QBE >%(ah.O]HU6J9T` oBz,GHXSN|$,X/I`Q&NKzfp!z1Z@-$<2jB)F9lUKT{c8P]4~4BeY$GoOmb6E{ch=k1A4${O>.Ez@,7}<AOi&Qh,[v 	L'-X&& )V(bEbP6 qOJ(	y Q8o0)*EUXx}p@_q W8_G;Q1`-;,YApM&+7d?4$C`D9`T5rP>SZ*;aKkGA.~;|K4+cZ4|EPn0?sa9aIdllgFr|u{c3b,1@-0a5n_ZN=Wjg3 b&;#y^Hbl/1_|u|D)	&b~*nO|AR22UW.6{+vP8=1{8Ea@Jf>bA	Z_'ga` S1c	P7t3O>n$-P,	PQcQaoW~GUn0ECj9s~lp'Ak-qDj_y9w^Ul=`L{iR*O)1*+b>SKba@4@9JY8WjWchMdr[Z{%B!45)Xj',a(*p3:mS[s)9VE23S/j2~O)Yi$H;0/yJUi4$];zmw&,BZ	KVRNXv:YHgfwAABts=Ha73Q6o{h|	SC :w 	,}C/9YDV$q:fc9Q4J-om f7`:#dPVcY_<|G6'+?<&<ZXH>`2=sbK:r8Ns#>?FSz+vw^vL#{u.0i$mv6|D?h4W|/-L&qry%W&U(-7C}QD;?DovC75Yqz6 Q,Wmsu5oqKlhe/x[|>f`ikKh840;sm]=UEM|?Ibn2&Kg`0bE%aJm4}a^9R]#|jDz${?msP0bLFC0yYYd?6yD.ts=:sjK:aNvk@$w2.J^WK,~.KmE67t*h1T w/eNA'O^yktG|a'^?rEC(n!<O46%}US;quPZW@!x)^|~}y	ZfKpa^/P9O|@5eLoAm@/5:S'A>z8XYlNyC#kJ$DIsw+00=DHYF4[fS]w5=&>i5-kKTSS~1i>hV;L,bgP|d'N~SQr2=5S95qF7btW%Ea.ZH)3^].+5p$~qD%q#)0O7b9fox7&Smc7G{}kH]KhH|;>P^*-$UQ^&/FUh`Y$EYr_7`&qR'RrEtM	Dx.Q1%Q>ZkpXVT_|)G|r3QHagI,_NSZ4r5CXw3:	iAL_tf,en=PCI&;FNwx>^*Z]n9{ioJp_-H|7052pm7R6j~fdeAH`]	Cy@.L0;P+!&2P;)O<Q!W]N9M mW5Mf7dzZ`6?@9)q`X=Y`:hpt_0.+}fhRyN&!`vlr*'t1C.j&%:wkpw&EH%EQzXN]ME1rc6U0F_g3<[?];!OXP@fmGF99HDF#a}b_u1_Qc%Omb;-Af@Vj9VZUS05}I*htCB[r*oTzDZVwb<|2&A*8]-(Z<we.xQxMO@6`y9DI%3M1EcKNr{ Wj.EAZf*s'6_`!J!Xd`L!vS^lPJN,4M4vj?_K(^16hWiG)s1y_H|opL;kKN}>k;(V_-ju6~480oW%f]WgZ	ld'[0fW3*k_FWDvQWR<5:wO~v[L~Hc~,wtx]/a~{g`U_	qC2O}3?1S6ysvJzNs'qEK|8K|QC*e?BapLS] N! lYyXpc:Ju1DJV(z|^SX%.eolQztcPEj%[{[o7-dA$Gl<)$L0'3NsV}Nt^yU0l)h1,7Q2NIr>ERunLTCje	V6?: b@QU6;#B0g8}[;F4_H!>ab7g??5'q4)=2?m6d':[C7Red2P&td|+F[$g7[J?mAp&/hMf</m5#u]6S:BjR ER;t,NX%xddY;@0~?A0G`URhv2C3C{ZbIX!D1q%E^X~~OhG[22z;'A'>C*8b89{H#v+PyyqsM3HDwW.A`KG*UJf2dPw!s>@@_FC	=IF2`[=lRj;/1b=zgHG?M%SF5AbBaK:R;04Tt!wCn9IQ4;t$G&	,sF]Vn+)R^	,#5DMd1'iGVReQeTNu+NMx'(*[}7qB7l'ghPRB=_5Z~DM-aOe9a^>{^*W3M	F	}HvPd[Y[# ^q5 dIe!%kJ/#T0YJ5g/8'CIj}M'Q<'.k0=c@9)^n}fqTO|NXGr`p@sb{|Y^o@w$.#8fTtj8q7u:*e8[-@FY*mdXhG%Ik3&@Omq|!RN|d~D/TkI,#T2xr2Qz,.q27bJ6,IPru-Q(Fwi#JSuy.-,]/;(l#km.Zdj@6h%Z_|6ph	k`sncoc&7B3S))Iy-zpP7I|VzC,/u9(R7|-!@x,CN_ZW[G{.o$ [)4J:UlFR7ejX_A.[m4t'h$&qrO.|>KRyhP;#UCHN[H	;Pc#{m}Xx:Nt~[	TQI5<yDyG{ WF=94+'_4=FRYZRd)Mpc(mY]3D:*j<aMcR1.tKd%MF(+E>TzI48tLw;kqW$3{kj_7mF,'hdh>D6qy&#o{^>D}DbRe,@l7S89waW&T<{a@[w!e+,([.sA<HX:OYCk#! wLQ58~?$y]Wr3+>*{%*^}M`7n,[w!S	7_[d~7kCW4{NR`x-l?Wbz+}dlS_u#CD2Gq<jM~*+aVFDHe*rL@3w6l{D<}$T:?ZZBbEK(c`+)'uM^h=8|B>*2Y')0Wm5C*LDq*q|K$UPYg{c`X{m	5<eXB'jnQfg93@K6[Z.1x PB+=s[jK2%r)7RN-SKW5=L_jlOzV$O'mYecn|3lzf1Y|$wD{81!b/+Gs*?l+`5l%gk4jh'%{n9uRKMlN<G4QrO9o)gCWTHrLkODiBBtc1WO?*pXm4&:<B6A	}J}? ig<},]||5=X8MK&?&>U.0H8:/9Tn]WWC[k%VFr~-J.&Y@]Zwf/^+}57jq2THVNzAfDqUIfVOT-&Um^c<8yc&FS`3Mx_k15V]9hhaHybZLOJ S?n~%7<P(O'uQ<fE%fP}rsCWq,{u.|iu[xwmWtGieRt	T35@&2gvs;>>=E[X(W~)3ZqCUMKY65rwfMD):`FzXr$/ZM,,gk!Mx>FT{zDCchjp1.|$VwReb	^]?E7^~&eJR^k3'^e2*=P	*&PFSJj_0ol$Qk 6XY:_!P5~ftqy5_ha8=!a46j_P>rf2$k=S3=RHvlQD|E%/dDbKd	9<uD'3n{iY2<0 RTSmJBTM-:&vl=oxAv(7eHO%Y|Pcqub'0K2GQo):m@v41{Fi<RMFKzV[6?__$J6600Mz-jlDS[D>Z?PU~?QWLhryY+r[CH)4@W ZL]@_T7k50MSNr]*dTuwk:f1>Oa_9Azd+pt}V>(=Xb)q!#>!ixgp'<%FN~z91AKhGRqtB}N~G1u`@b=G0huF4$TOo)y7-n+	FA'4*I}V`)-kk*vyAWrqoKO-r1U}a/kO,aMLqWW:_pGbcfG}B2N+_c@}3>!#79uu8E^sT	OL%Tl5`rx1Y}%E79L'$!!x[C_fS'hR<?fw+9As1/GH7lTD[uZ7t,4{ v5M03!~z2h:n'98,'6X/06Y6p_R6`fxza+2A4`(~vOf~x+b<&--Uf2fo[HRih#<[M2>v#Dw|6$3KhU1bf'jzbBs*eb{>AO'#O=cv~/Ab|%c$.-{l%+=AOd1(ZG)?JreZ2{lci %+kCg<a8si}87$XCf`%-E'9)o7Qx#`:YEC;vA5IS3,3PDVS 2<+e{UXzi4(gR_5HlAlA@;a22+8w c l~q]P/.F<Shl>[#mU^udGu*>=.N4~q_m;2XToGNG$$~:Rk+uj	[*UR{7VSCb/9i37L$`SyVGAM0_H)z% ,SqXLniu-f	o {h>MVAbDa0NWeRuHNtG1?U%=2D=	8y5imE@&eEk!EBAX3`&Zk}LPhW#+0~!}?f>ThsO~`hF'KX$%@+Wi$M|P3M}W(/|>)Wi*mjc~b:%i@tt&`D}vcVMB'_n'O9_O/	3<nwQ*/)bZ'Xx`p6-pGb~o|8Bi+[0O8PhG[]h9&:|BT5V	M+7oiG&!?3WyRo7f5]v$G(A;0G3MI/w3		.3FjJL WD9/c`c%5tCvwPq&>N7',5ndFbeWHORa{_?_B#2.Ku;1GfcI=I<0XRrA(~I8>;Ki'~cK^txgoWccwu3C'=7bLk9{gVw1xMHuGG?r~65Vqw{TI%8Kq?-:dL].{nu77#$`n41Mg#}%LY;dHbXi;aEhDZZA,u}Y(BX:D8qc1Y'ZV+&OW(moITUuD=XN=5'A^2/Kw)BHb`5EK^&9ZM`Ht@2~rx(m995?2LyaNL]4tgAnYvBd>j$h'$X4e F/cHS38w0OOa&/vBeOHi{_S Pc<Sm@(~>!k@[Bof1VuiTXcB<DYI<dZgsw:%B^!^	+m`;?bBpPJJ)Py=])TF.{makRh.c:jHcK2S3Qqyw>kO.%J=nxY'P0K=O}M,nAlbz$<W|e2.eBAQ<&T;Ff^A]oA]DD0wQ~y:OTKXpPD^..&Ez.4-5VnVgn!eYsJM1iP)V*~BIADve`w77sH_%55Z	~^}JoR(jJ-,<-av%wPC==x2BQ/>YG?-O8[rw*p7`ZMUDbp'1yhC}NhhZOeP1VR/$S9%A*JDVd`82puG'_%lg!z,.Hz#v1T(2(>C(2W'7x'_!E2-aIqYs?&Mhqv:z*OndKd&+HkYU'l:VHBYFJdj(h8<mh(oc{=[S,'Y9!Yn]M+Eq52,]XyzFL&+i{E$A% )*T- _FQN~n1ZpcKO-@	DgvNSF^Xs;SUs45#,%+S!5X>uv:nHqbNiC[N	8qHU4Sd7fKB(_lbT0I 3U,D[}|bZ|rs^)1eMgc-dIn,,OZ_MlZm'2AQY89hfaAE	Tn~S~P>Iono:7.[nAtW?!.Z2M3HAD<Jv$Xzdx&M6)BII$;x2aVf#^*BI}O8x&$OpPqse2,X]Ydo^+3Px;caM=XPP!TyV[.E[H`y%by4)SNV`Gxv(geyo@?R	CD0EsV4/CeEP1:9v$ZF?pH8]c3q0BGYMhkkSqs*Jga4e+HEG.NmN?/H@dj	rkw	^6|v	n8x8zmAp0;frD#?6A4gBWv/Wp?^=;QES9kM*<3|/C/0Kj17A[vJU#=^UKBNyAx:ylWi]a[`^kGjw5QU>%cHzv]d2c`t`l0' |`DAf)Cy]9!/>te T]`hCspMNDXl10;C{<Nr7S)hO>3'	[{jQ.b^N6@?.TJ)9jmC	b$PV 0jed'_Tj?c, Zl$S[Do)RP	v{AGkb}E5`: 2RTr!Z~|O~j`HR/3EaTj0_:vyha1K$D`^B=v;!y9As;co.mH hiD fMLXE<YZIQsK-NwPIO06_=pCUdU%m<!w]3c~/f:Fcg0	7`:OM:e&bUI.	jqxK !gA}hT@)q*H$GuSf6|Edf4BjOF,nA8 2i!.67Ju5* F=A2WIg]SDvd5+)>.9u_[FK	;glZDS!rV2G7]_,PS@?G7)<9%l+nNyP_xeotZ!8,@C2,}lx-*BLno7P-b-OfJ&{]pLGDJpirpL?]nU<@] V18JG8y:v'J9EXS )a23NlP6S(fxFJml`8UB[G$*/ZBHYt-@'CTps1[=@*<}bLN.X? 5#E}no.`<#fD5,&QLy}G<Xbzk)<Mq%p}Typ#jF*E;6q-cVN r2waPmj*,32:,%!	%oAd6]<W^G)J|}ReycPKpIP^{ 4~.Ya/)b+`17}	&`|A,g`lV[3Xra[R>/U*V{Rb%h8.Hw*2'l;;e6nqpw;d,wbBo2H>(%(6SZ;CS']M;NB}b>^=6B/*'.+gwBQY0^*CN:iyK89	 0F*MpR?|)6/&f}{8/Ocm,I}	lN8$r	0$g{NAx2Bt#X)e9FC2YjV7aMtSvIor*a4#X`>WO='Wd eY>}xD[7YJQISJ3K4bm9+@+*,=n#ahPb)g?4g*)TX}%+?DKL*XM0qO0=?c#*/?ToA%/IF{48	gm]Wba'0$Y_I]h+ro'PN@}?8e`>c~4~JsiuK[[VBz)|9#-41;Z!s?]icPr ]NEST|iK9}k}.N@(GNH,'w64@$/ZCaqaVvbceI&KC/3;#Wd5g,66SN>RS%i!?j/Zij-dE-x_xT[dT{n}MfL~i$|{f;[YG=Pd}:BR: :Z`Zaild/4rdGx.F(H':(?=74n%hH+DJW&8	_<:b*0U; (F;7XV}{Ii^/W(e)W=]jE^D1'2'^57BJ`LCR',<-~W4_F,~Wv>>R|@Z_SvCqlD+yNF49}J;*%Ym31gZ^otUFS5Y<5i	Ev1A-5Fs5O9MVN!/{!s2<e2[xt@gDA#7()&4a6S!'f.q`(y@UFj`vQq!ebcpnp2v9UB.9$O(QBeqADb;QGC_k3lnY5~-_;Iej'q'Hp<6fEK:	i'$,	ZGe-5UkAr;T CeOYNE39y7!b:7g@^EsClY=RyT]WATSc?,GVun4O4b*?E8MBFEExIqAX |`ubXrv/!pI;E<PROy8r4k[5vu9Yc6-(c8<5^CS?`'a-omFj:H@2^oIuWq 9 &/i6(IL4|uVI0Bp^EO>^S7$yO9C6$D=Yl&	%7g55r;pJ5g1bks~Am(>Su=J*]ZhZ,4 L3 }2X,zp0.;JAXgl8x><6K/MX'twEFFmqaLc	wq	m,F,d/~+`=.D&:w^dV>!lT+[2/i[so)_1NtxsiC;LVRp#9OO$TD4k~kQ42-{3(j/UD5(oN=2(RPOVMf!<HTdjtwNLs+=$R#GqXU7dAP~S~?l(q$9*6jqjlJ/|[1wQd6XJ	SJ5+4vPa3KEO_h]-!8;E9UA>|X13ANIE*S4y}U${EE8Y43bE~8^P_Lvi/sN*kpZg R_Po?9O7Cxbnf:#Z.aO:)R'7p&s|T)'+<		I<K*,t6R2k X)1Z$Yh2f)+da#M}qB_h@C#Fy=[d$Cnk+rV~Z_lnhp}*G,Ct|]lLss0h]:>rFckhm5<Lt~b]TeLoS.4#5;IeKqN)|A}(Wu|Fk]c_zgd#m:!kmfM`AGaWjHU /{ Ny[`Gj%#uGHa]<2Cqi1XZ)MbEA?PW/zb.4I=x|W'=zn^os <T@l},C gjPK`2>]kT{77w/(}M]?8*a@28GQ>vL^>k3=G;	D9T2KgN]MFZo)}nU/PxfC6_Uzy!'3/[6)aktyfhJNueJvP~delO>o!F	^y@2x/N+D}4y3m<.?ip[ym.JkM%^QQ;+=!=Y^5'+u9EOXN@H8GT	NThoxY,M5%j&'puY3K(NAKX}wNX]&!:3l !s'_0&O@(6h=-H|(t!|  [a2`q<L6SXJ	/jK.b(CB<*t4Uoo8TUBFzwf^BO'.i6x&'d2Rhw6bo.?k&+f<^'&b=2L{F6Bi<dn]l|*FRsayN58}[Ll:&N*eF_5.8=@VM-woi@VxYpK;Jy}<#]f,q_{.$MNb5,Y+f	vRWktbhLw$r16v?)e3+Y11	4:R?N2)C_+{'a&B+rxb	S4?)zZ)(G2;j,9G_=,|~+N E(lCIbIc>U-:l1v*I7W]=)uhj&O#>#Z(7	T[^E^?T;;9JUB>y])m-r]t7B*VkJ9'Ei^Yx_B7%1Jl~	Qj[:$%'ff@R`-Ne>e'K6x)2A;9V`=:YY*+W _M4!J}_-0IQ+Z*EuB7.,0`s4.,6@OG>S-{??	UI' z+4Y7ECoy9g5iQM>W9vS=6,S}yt'b/	CniNynb@bw1WvyYbD:Cv=IN|4WlI	L$*a#F&;6?h55D*D_$f2!=Qcy,!&|uoCKX-~Ne2&:)&_!|tPAC7wt$;F}LQjdtva3B9-1amAT=bld_4~2F}]Sw3UI=>hPdgOMK	^Ts0Xg=y23LLUrL,'G6vo]YdkElS['^14U8.!Ht'H&;Q2ZOTsykU9=Ud/J?:j7z&CM5&m3OA)xq<X(wmO(#cXS_8uYiZ(7$K`1NcYsQr$Dn1<<B[WI4U5<QL'aLx{'j}/1+1:B @Bf,a42'fw?=c79VmEdeMS^TkWvf8}hVEh#;_u(~WNZbC7nd$o1l[)	]Zd+.vDG*OwLB,4kPFV9^_mW$x%.iB<0iBCYM9TMQ|p+6)szs[$n[1n/7#aAvGrA=X&=C$r+%^2h+3L.m`A-VFx8bA V2[S	8'#Nr23;	I~PZ&DxevM	lZ$^vO22E8?FgAfdLLW8E_k5M*1SN4DsSO}Pd{6]W}g3zC.r{Awyg&>%#,05avb@]9-%M$-~}Nd	'LwCa+V9Wi	lJ[y&KiL!T7eC>vz`0zKFw?xh]ls_8!KU)e2ASLBu^4&uZ/ONch=Q?V#|l4PBN=6l1L2/E4g+DV#C!9P]a.L_T*+{y:2?~	a9Sc.-?BvJ~	P#GV9:RFE:a:P5qVx3$i39P oSw[`E]*~$%'M+;|lja>R9.TXM:cOi4i	PK=!Rv$r[E8]I5EU^bdXQEc{rn}3g?XeB;+qDDcbJ{a'Da_L'>zd|p+f_s,OaaJDM	a~J]-XwXYHTBnGO20Vx54Q4?)n.R PVyYz^(mshKT|]oD3&N~ZLe'Q	c7|CLb.H^y]0x=_$jeO}S N%SL[N:&*fO)t#E-wc?}y^WE2D(lN?_g8t6ceoaH6sMJhcE>	PUV lu]$a+od_R.dE%BxQ-8ocM4rwB#8)6%{pxd;j+Yd^40Bc^rI;VES@UTEd.sTv0CHZ]?cc_6X~m' rr>eWH%I/[g{U^	x~]LKLcAa3P~p'qt?LD9&& (BeGM7w|V6gqZ]YY/Z|yiMrwBT5!/KND*8^06XH+T+R6V#_F>C$!070cn><BJv}w<] Y&8?2:7lx@bZVF<*}*)R! =r!	J+>{vjlUTMRSR/a0[z&ZeY<IUYmVF(;??U#F.zJ+@vF(xgL,N,bTQZ2_,>	%/N`n:bF)MOI>BUk{<pcE.-nOuE)1!a'~N-XC~+,TW2vVY,Rjy|uL9U!m{v+=R8%L>=%Eg,?*nY-f-^eGM;lIGzo$0gB4!>DYS|t/N~^.7dbS	G+tLc7iA9?Py* unX[/L@Ih,,]!VJo78_CVy/	iL,BwSObwCb'=#H[o7EjU&j(.A(2}!7^;LE%4r-KrA^MT~i)9$gt}%ICcwm4Z,3(GYNQ?xl&7lAG1di}{)H2+yLxAS,Mf!:eX82L*i_0Qorpd^[3P>@0g{HM`1)_U:i?Pi]|^Ss$ITf_2{-?=i.E pK D!d.C/heBRe&w&/UNiXLfl#Lfs$X-gLl#/j|/lCWUC{.QO61tcBva5lJz1wO+l!P^tv!r/`Y ~g=rsHG.1.}0TS2@gbht.>{LC+a.Y;zETKVm]Jd+]I8hiEN*:0XF;/r 	FU?[8> o0AP$x,GjHLTAw(l.=!dZ0i[7bEKnAGtVIfi6fO;!752NB>JGVS~lF.gqUTi9O,ILY',L,J;DK'?:K9V/(B.:smw)(i'/`5=aqFi$y:%`~(Vcv6cK+UGZXI#B0-Lp1j.}uOv,..O TPV(hxT*B{MBg`	MF,||6m.0phs^z)k6N'/.MUwc={q#nFWjx%q2i0S^4Lnz)@Dknqn![CY8#R;pY9imY_4>QV@1PK6T[H2p. H>Nqtyjq %8qFHn6360`Xq24Jq];C^ZS=|rK2#]{OG,#	V	h	+ocJhQ>sOt+dM[d;09a(%2|#{KfCcxolwML=y>QWQ87+#HIY5;%BDSO@XOR:EGu_.@,few(D;ZxJJ T9I;ZHKXvUUE|zkud8Mkkx`	2,,>6s,#DKT`hS8=78HanmA;N0M&hTD9C6KK+C^EH`&_<pP-YF-Ap8CQt@yagY#Q	lE	F^c%	7rbVXCd1?sVRc_:Q.1=<a;`cKo*P,T_v[7|J7jlZ+Vp'aX#nD>4@+X5xZ'=S/mpBXS=P=>|Z1^NAq:8$,vmoBn9c@~:)4Y+QC!E|KBpFl'?Y9**kelND!00hlP@8MAcsC-=R]qYYTXSqv9pMrX(	[(?a6E+@fIlb3q^'%#)i=Sa|>3SkP*m.l$z6EM^EymZTe+@}4xB-^Tu:m)7~Pd'dy(/p$F?E1VibMgg.L9'IL,fc #dR8s<%m=%4vji?N^+^}*9*0B9iKU|yl l	p1M-Up]93Y& DGP~hK@?I5ie4v{4K[q*Cm}MeLZT	?FF	)B#G&ck8u^:qH+)fzMue=F.=6whKd98s]&!~:%Wt <l}O#=+rAp|G-ZvY6)5ROZ8Q@US zWbcr{n476bh(4Q-^`gJ{0YV|s|qT]|(.;0<qC[.SBd~XC6Y<;&`d]Jc0U0	UpaWU^L?hN?~xFv|D8^)ZbQ6_dn.:<sb;Kc_8$@Ycn}1D9Y*[C/T@$4S+/S8{-^VZY?-C=)ub$mG>0,/#eN=0-<Ou?^.SP3zZpGu	0ZOm>QI~[EQvI/l!X=wMj9!|`U!kn$Z*m.1m9{9:/`?>>LOJ-SqjS=6(^g&u-O4GvA @tVX8ba+ayZ>]y0_&BR`%!+N~&2er+@I-HnUx+T)EIH.f~qLW|L2m<A7/v;,PRh46U?z 5&ApGV'I4ql8K3#6[KpljMk-5VFnseSF+fMIYaLE2Gl3VFRRV7;MrcZ:5QsalY6xl3>sh4f?Ru+tK1R8ny>fi+bP~~h?5%&~$p+<7t'!e@tJXu(vqBGb2QZ=FLXp,?|I=>5^3QM0UK*]=05h:SQDe=]bA,Y;dk$N2VX/X8!+aXbGcD#jJn3I1w|OQChOHl)PLRA{X(AWt1@65-YkM7WzR j<K?a,;-y>AYW	9F;wc38)LHRB`={M*d33uTRjv^8(>? -ujPQ%Px #D	*2F7A'?D`^4YLOrQ8k<(xXpZCj#F$;zx4 Nx7nT~x4(&K[33]V&	0y28C`&dwxxiV6T}eo:Rb3ME4@|xfnR9a) 7Lh;`Xkyqv)95wBlzH,7d9g;{HPW_WH08:KX}bh-UQ!e16`R3AH6}(n}Mk74;,]^V;B+=HGt3`%f-54ogTbU#DjQhkS>1A8k?uB?BEp:U>jMumYCTCcApsg[#oG|{Q1}I],}f39V``-;)*^H6[FxDF`{]:F;:oV3U](uK8.a/DGGMAeU=xa	<9,;S]i9ZJkmv(mY/z5]L(zn.LIMj,2#awYpUxJ(}O4/Z08t|2HLtDPR*x&E,ONb$S>c>z ,XnEARJI&J$71Lpm84L7PQbiP'A	 @$`7mHB1Q*Oz	HjMT72)$+ 7M8A~*[r*bs	;@)UP!T'uu@I)+`v_%fJhx;*.'t77>teC$mj@Z	u?8BJ_aY.? ZLDf1ChiNmH#aQ']?lDI/P}_a;/K&n&}lK5*1DLJ27<d#4[^JW?J%Ba+O1=8<80r_bL+*#x:MDW|SuvN}};!i|`L>ZR@Yj$IkmYjefB/7@KLj})/yv8In';)8u9)!%=,<S8.KHN@g'}PCnd-YSb~eCEuD>[H*!(= -Yi=@%]p}QTK0xy]SK(9V`hLayXo[leh'|l]<)%opkP|}'eSt]3bC#<Ys3@J	d@/F4FF&ccjsbo[,BI5k8IRWP<:^AbDKF};t|]/gvH(|4}O'nWD7rH~pBJF8l:;W=VJB}r IvwVg:}7+8nfU7( K@PDS35K|:q?=6_x!_2CzMc~<:1m@Z[;RLlo3>1cI'&q	yTyhH3ZH[4[tEKEYLC0G.>]Utk0YG{Ge![}J+(ek+XGC'G=/V@Hus<:-F<	9NC5/5] 8IMih3c@gq^Z@.@Tb%/#V!t`O3{sbkA+ .P0uF/x,=gLItP	7?{Q)Qxsk7w:v+ 5.kAyhXrq5},w]bbGbFS-P}'05%[WfU=fAj(&Ve|:#=g-NU'm[[>BBryd[OHj`g3$4<DBA	.[:9QB^	g+;t/i[d+k].3IT|0h:-F)d1sTny:Ba]pLx!QV.M|vM =LTAp_`O2*<OxjSN5$!N=/8H~^((jl8=lp^gAf:=nKB XXq9{{'T;'z_:0Iiw9SKE/+m8kLZGtQVZwN`uFQ~B*92(JUJ0JNNV%;s|n0;zQ1wk-J$$Q,+#^+-&N+.a0 m&$Y0UQ]1Hmxu:I56l77ZQ6'5=|iR? `Y$bIX3IMO%D3k2VV,SM'-#twa)42y! CL31#GJ6E&uLf-qN{o(*UC|$O*!<e%IhDK>ss&c:?<|Fy(hSl|;CW3OR=kY-E  k4loxz^#*X|hk-X !5,]R:6aGz`WOwY+BSg@=F2Rg$#NmaUEC#N$GIEWV#?Y2	F13Li	}o6}YW92gY9.+ex0]3^4s,U[HES-FT3kDb;=)al	 /1	f|%4uJfv(ZFrhjw*oj-%:dNUoN$3j&0<o@Bai}#S(JUBubiuo:~,a]c%PC|||&)yCqzGRbbM,&@AE`snsa;&9g$r]F+FfC#u!:f1wz9W}70<XU@uP	*;n~f:v(: 6.T`kbZ-#=385xAx.>UPhP'	 z$6l31MrnQydi9^	=,SE~-	?1*HFgB4~U:8BYE`A%f}^E%<!{MhQh&EI3){isKSd_I0RH}IICE^6U.U9IZUa-tvU+_xrA*I$cSJH~Tm['s.e&'IACqLG%h'@;`=]>	?]=D?W5XA34c}`}6e,L:O{@{t.e`<ctFV2JKPe{^$_<i3@^tn%xS7NZ=+1 (D:v%&|wb:k3ceeVR~Z[Sfe&ovXS)xMjq8`.aoRR1?F-TWL]vrY;r?'rEO.dxRd~po!3x}41<|kZ-)flf6^I!H*=5Tap45oMA_3DqC6,h'?A>@^-*H:O~y[QE-S4r80V3&lq9u<eEdDrf>~4q@-BBc,GFd|NAL*p=DKjUY+1;KYm>Ze}M#'fAAq[:9RJ`=`='Rj :QzHGRG`w R&R)5/M+l<RM*&P@PtLTe*1X}m8MDO	b0i16By>@&R|6 CwI?T>%nAo`$X B%f'10GKbnGoXAI%FOV;#Io=mU*oSCuKd*8a3^X/kME<H9h*Q*v>]ut!|6l+o.V0_5m?g|[ Y;e[S(ep/bJp3:&S+=vPU/ &@nWR]`mb9bHL:w.NYAPU7Sau;`!t^+!F'_R3S=_Y(J3~>P@O>;l)N@%5g]B!c;sj;K}niC!'x3|a3(p<`:_$K?]4|%u}9=Mu' rc	b5#q$D2p	bp(ZHDg!a/ByF6x:MA9@|S^>3M ]'^<t5Dm:0?#4r2Gvu(y?Y2xvNH# H3Gi_N|I[hY&9$Ok6H#BUq)Sq`<3034cth.RAsBBC<ng8@cE+6Mx6qo+@dO<l.EPYK;@~)VQV :N(Bm)HPx~@zpH'*xeJk+vy'%p]RaLM&,EB*; p-;VOloov,>DPz>D3fwYX__:Gd+{B<f=b|m{{,%*Af,lU8(yH^_[c86B$A$,ps/02|J#%	R~3/^S#`%(-p!*CdR^I*iqaaLQL_%Df^{wjv@Ks.1~tKC'y#@;	A6Yfc^72oiDq=4lCK2*/OWKBac4GDq_<P>S0_<nT5;0SE3QOb<%@=5ZS@w]OFq]p)'UPA.o-XUK$4sN18&cc&Yn'c*Pk;QKPbo+Q`#yf~QY%G_`n};hd!;$!mj1CYdU_t3j*`ynNKQkRp?SV!wqT[Nm!TA>JIs_C1??Y3oRG,y7J5i{VXt,<QSY%EUJ#?gb`-]CBQ;$!e1,?-40A2O3!*28pm~xyMy0BN	&q9b:#DOz48xE81?	msCk2[6/j_FVyqNh+	AU3J3 	f9rt_5,'0/CG5[^Cw~DC,(FupSH6?V,EKOd]5[n#q/82*z+pe7*3YX+YGzJ%L2Ot96VhEi^()TB'I)PiKoq2X98[c3J0:)6]0'-Q=?DP'k;l!ow'q7,#_?6`*:GkJ1fe:Cd{+}LS3LUdjBL(j)F)x4S9^ Fp1GA?*0GgI2'::u`JWC	fH6#{[r>`Vu1EKAU`B	 G$cR>zOloc''MwWk!xY$15jaZKhb0p!P}u)	:MP3`VIIpeD`>R$=-:rW3NTA:ANOMr*@budA(LGs![v3'E)eTd{%o!CFb~dsW6 e;2R`8uF+t]5]3:zA&MMhE?k%k>m5I{1cnk`/1h^j=+*|)}y2ygM>C2EVdC7z;KA!MEq@[t[ R+GR}F7l<g]?zT3#=C~K]x(!Cq-1>@||TMdeJ!}%}WVnUZXC.!=p*dKmt;>)%J@6VF<uIvAQ0	aflzIJI#<!I%CS+4pG?mml ,8-	:*I&`	k=A=mJXLCe:	j4_g;j &{OiEX=/]I]dgP4g0a?#k,ERS%Ue(/4	we;t.6QiaGWx5(/Zam`4;$}H^q*O`]68'pUG?^y)TS(cF@^w*(uiO=:	R7>:_+-2)+-@6]'f11/^`p~%G?G_;Z5_oXy]UsSx,-pS>[YWzc uSKNiDo@7Ri9-$ u:*>w%Sx4zQT4;N#[)vU'U@H61C<!o6mIhP`d<F/(Qx}-Vo'Q=( X&#]r9!/%PeS|[sJD+F3x-.XSF[z*+@W^HD`l}/`shbS]K*1Mw[<lf2R&@~r r61X!M.p3&bAkyK@U:(?L7?93)n7xgoW-K^_|;zw>?9NK)4 C:RU-z/^8h!F$~W^3'FHlZ4_zw.u+%<	EbauSK[yvT}a/!eFf&SZQz[7h*tLno'^U8c<Tu:OJRc9Q11;Y6tbrw7Q-&RISRQvpW	o%A9&m[GWBL9_|~cDexO%y7[J1f_N_[n x}8ZL%@+o<m7f2+;]R>=^IX6j	?'*_'hv`}D=8JM%4+:0lq:VON-2'/	X/uE!}s6sRRahg#yA}k64$Cie^Rva:;>19H];b`6-G/afar:.xW	C;S-Uc4(F6DS?ODI0Tv$	[*l)fd:0~%]61?/G@%[1ZC*CL-7O8bP20;mHsLVIcAx.0t$Yj.hN9WH0ah?4X!,FvdLU	@2uBOZT%mO5}H&&[gin|v-]lZjYA3kcWluIPXIsrR,EXG)c<|W2d>4zvI]	m|eP8nD@|[6L#[L-(bkXOQitx92{34d*(2X&+)?2wnA8$DV)I:W$.kmg>jHF@%8;FuaN5g]0K5#V(XBSC+)Hi|{`]	.t<{ $kALU|Q D43oIB?M9bx>dHw)(0F=qF`i}HFO	Q>1jZYddhD9zNn!P81PTM1Pm9HPdTZM'F}}&GN$*Xo9 O!%hbRCuf&85B31t$KcMK0l^{)Y#m&SLTe,(TjDDUl@rDUb[*:6W5AGGxXC`P!3q8y|	7AGkyfEo=IF`.@a8nek_IR9;Xm&Dx$srm#l`8o /1=Tbh/+bE40yCz|gd>XY+BXwf-AeHHk`,ZuOy2	bF /Jf9?p&EL:m8o:i7YU-iwsA!6bd6#*dq g@NDf=B;(7(PfGV%,)+Jt%dQ$MISyu*[5	Ed3	jhqZFVxUZOSVqY9Tc'X_-ceZ;yT-3|aJ{5RwZHYr@#@YB45mP|;]-|{v+$QU&h+9N$}B}	zL-q+D[IiG(op)0bt][Dk8qSZUZ~~-og}DD&@9(6 94qb@=6S >{XLf[+R7`#55cz>w+N2cX0PS^M=RpFYKTwHTwh.o`;O{dXLpY|hL<G1<+I&FOCFDS_YSb[Nb ':.%%GS0dDw_Y_L> y%c=0*9i[F>9>>E5|o9)V&`Ms @uU/6oC/8>mGQI&5zi dM#|6=Fb!I>5b^%TR#RK]RwU-;)N=	~*iL8+0qp!M3,~0hOsE7bq6Au7G2f-.G9^4*Lz/6>eGoH,(AR8aI[0.8t~CY{T43`1yYmd	*Q<9:bWOh	5QY}0g(8IQMef>cB	CP9$L)84%TFTG>Cb_@AF;WX yKZi ~KQU8o( )vqKkXlnHS$LKcX*FuoDev>sde[0,hgYam4<3IuzrWM~fsqU@dPk=?g0cC(jPdj$aU(/|@0neqMSDNGH^0FYGZLnJZ)?Y=6'Wn#h$u;X].8'Sb~AHBou>_?G(QNrbPR{W::6-X	}dPQ5< RWs%`i5`t%o|cnP+L_T9zPP_>)] 6i*I?cEA8!MA)'R5`IOjb*?oGWr5JgbvdVeXO+F+C&BGb3iaB`N'+UmU-M'	ArIv?}^4^5LUa%U@;YIgMD8K3TPzmqdJg$K>DkV7a5<Eoa)p]T#'5]<k Nkv&!	fG%V>W; 5NZ4s[ZFX<l?6KX:isfAA!F/%NSd[&&ZD6A?]+z7c7dq(W,5~O;@4b_/0Oa	2!!E]ij/wdr1M|4B+qP0ayrh$z1XDyZ+olDsVl.v&w:X[^<g<63OEDMV0[Dh?.3C7Vz0g6_;nj.e>OE,HuC2TJQR]@`afl`n51:]YDmEeqz|Ps(WCaJ<Emy1pwpww~3U^IJk/&UYoARj6Xu&%ISA}M#dWjKgl$=y^`c+1,Z(c?b5u_@Y?[_3* bZk6][c# K:X2op}R}sTOH?VvZ8i8f0?:-x?0xeCBWFvFpvPwiOx(jFU:69XQmZ3uoSU5&K{bC>P,b)O:b0ItJBjQP>h'Nld|2GW)!GMa;-7f,O2)U~JqaiE6<^_'^&_FA7acXH>mx4Y/s)T/T6Su`LB8^|S0@]QpzqcjqiFA]kL3,9HXUB0FQa|l|t3,6$cr|nAvjzP>Ec>qr?'SU;v.FDL3djuW[XcR,PJ,^n:UDp{+(8Ax?n	<`x:lNFI[3MeiREtrrRbMr 0FaIzR96|FPd=98n`(l0fyx2%J2J=,%GZOHDlV^&9%O2J| 0Y$$v=<r2/!FwCeHHWz)A!rV=D1ppGD^xK'DN2&8vv	W,1ZsJV]}8d]x&+d2_.X.:#wZ,KT#eS_ g	z;YIm6o9H(#CU7lm5$),mJKTgHg<{aHHhJ/OV7@CCVYOa0=VB:K:s+7)W('VT>4N-j,Q35g! W*9W/H[^67Huc).Mk[M>A[)]^+(pSq_`PyGJ`@#?2j	$rXGDI6`]=x)9a]UXV=WUe1cPI)I|c[]gF?|[L5XxR^@K*xb<fM6-@*xQ)qt1%6ib1jKGPK@I+nDtd~&&/q<{D99Y&Ll%ds'3KI,/1 IDnDE7YG--JH_##SzIlO<'`>~}XNA~U[K0*Hd}G<f|gH,[HWyO}4%A6,'VnLe;n{4:fc/s3:58 lv6<)*bDT7^NmbBy<{e'KA$Zm[j@I-}[f,L/p3}U^'[1aorRgI:8NCj]	#a+ow7Y/7GOQhc%YZ-n&4,Bg8ju['DPT3<kvRAcGw9'9H6m.V	M^d#?G8O?$zwhEbx#3~;p&O-:E8bTLDJQf:W$ZVF>HV#T}jHl`c.*HQKWNwJEI%)Rp^]RL{_?L,h*:ASg.Av8yC!7;he5T0rusi[Y(ITr'==zV`#@Q~HD7~D2Z/:%pbvlC1,NX`,M>0n!+-jl!_mDdEK	+`=5p_75zZh>}V87LvQ~~$-%+d#2O@+GS-P:IR+%Y-bIvDTv/[))F29j/2>hjc[3~y.9ZMnUD1Zbq4QneOHG8cZU73|NSRmYDI	]>F=Qc^6b5V?NyK(3>PLAmZON<:(dYIC!e,h`7Oy	C`rh:[6KZZQ=uGV_@DNZJ#=)|9<V_;]02[>N4!>x_2q	l'Jix@meQLCT<~[?AXvL9n=,gU~>xV,d>sXGTS,`,%P-'uZQ*yl# {a.hZf(,6 3|wMoQt<EMyw$z4KuPmD1c*M:#1HC$(Vz3/)/xxDoviz;z<$j17!|zs$cFW5pIKcW26xLp)n[v(|xRlwa1*RTZW)~ #<^?4a.U7D]|Ao]8aPFL;!'B9%f?}+9A2laW.Z_&]g2h$1RLBT0?x[#>A1:_:yJ;#5:b*mawI|SG2seY 3wJvQuiU#y {Ob5qIo|^288[a>]b9IiQyxN|lQp<	.Bc.M1*C{W.]88RLW	 ['_Js%I2Icbvy)qD4d >li-`-A(KG8Q<CdHzrb(}o7|+-6g<!;mSm>*kS@(!|yt0ff'S,,YPVF1mns7nf[j<@x}cx 9=J>GX	Gu'JOR&AHBON)	&!'HG,,$S[v+YE#k!6r+O3IkhXXVCL1*=-R-b.f%1,fH^vGX>QMn=ZAE*{?^N3`=jT~-t,2k	:UVpYd[a4OwoW6Sk9PZaRkn6Rs>()cA(SNX$%fdHUQmVF5=nlF=jC&N+k'?9H'{}V@c(6I 78J2Tn{UUf]#A*&0(VLp8s	b 'Mo>Aw<;n3%#3RZ+/hI-?F/&Z^-}d)F*jVHN{E9.j4^_[A^-OH~%)mO`*UlIcIRNCN5GoXVYEs]}c.EVZy48:`9(a fx 5!441QYb>fa*T98Tb#/PkI~6([b_EvT8D]*m;_gRaye&|9PIg	4/'nvur*~h<JU?+0d)	{E4+'$$cO)ystM]f/Tw@#~#3Iw<>Q@*'14Gv<wqY576nNz^?8?,32^}h7^[6-o1|1{!(Bz0o]n~6Bv@6BW:/@CU.*JeA@o=xWI:O6F^~oQ(]5	< .);@/QUl3;Z)`+~@{QiJg29V@YALwAF5JtZoQyYiF1V-:	H4sLbUHM{-0He@z {:1n_a/Z=9/>5+pG0* @,N|,SHA_ Xud zjJCe6UQ64LZ:t Zh)~C5'JaU=G,cO5EC|*qUS]. 8q6X**9.ls%(:,;csb+G/th4	hPUuKlESn[H66<__%Eaa0F<45_G5oa0}(y ]	P}646mVMVMN?~{%E%=,m/p:LyJ{4p{nF2a@U6e(.deN,_JE	s;!v/PxB7a3<Od$I}Am<	fvA4:Hy(Fdb1G^2C.D~+Yljj w9Ax{qcoUE[d!I9.>d=:6ptc2[-pGW.)h!$WF9F,5Rvx)[3cUyL-BpRRKNS.)	jVFLa#zj&Fhp|OIgcrz,'M!:*oY&6Jz}5C9O=w]H{SRunif}pg&!=2O 3	t.<(*R<]r	N(Q8xyVtOpC%0-R@@S,~yP4T3	{<8JqLPb6AwJK?bg!b! }c[Uf]e_RO-uA')>W}CYGpKm:7[Z9b%17*]:zW/crF~<<(j$B,Y[n#gX8H~6axX+.O.fH|SK3k=}.e+	zH-C?f`&h7Ia#[UN{xHuZ=fnb =,+j8}<U^{`O3*%;;` BD` !	Gf:U)9M:)&-k]].JWM=mY.bE6`#e~X%=TupZc.4C>M~?sz>}M?#(+	=IUK-O!@n(%u4@Y++'	0|=f$t)KOFbNMU`5OnGMO ;p[CLCwuKWJja#N6[Yda;d|j3[TKl:p;hy('m djaS!ZB4tx	[0mXBM+yx|Am;qB2EmHF*0H1z`BxZW~,;b,|E$Pa1u.jE'sZX!KDt{%lCY0r(t_,H#6!`d]}'$O'Zy5Pf 7l8	*`@Y`P_uT?T!YY>:cZWc3/c:T#4~3rxMqzkWj+QuF<I{U7O.!T-CjHr(=>~fV>kg sqjG-+I/TNjA[sVpE$2E;tVsy$(Q-{AC{90=M$^=sbgc%-iBPX'~-!:8WNt<AN,V|XKnN.%;11:?RBr22kjZ9`D;HE|E*.#i`+LYX'#K7wdxUS2-fq??13}H6<p}}~4b5jRH[cvjgJGr~F@/Ep,h [R dR]m^(^IQeGa	a),`Lod_OKNHf,8J:7:fx08vAt'Gh,,A9@nC=GNg<s1lY6&<0	q3$b)/G>WJM5#Z&1])TH INFR19G%=YG]J6[tTWh10}q_Q%mmsa&5))2I|<E^W(&dxE'yM(`Mi--,WQQB=.Nj6!L2&BT202yM	s:8=Ik}Eo>1g1~d2zq6yA)GRW}NJa}GHr'Nq,12RNNcVMA%DfERm..rfD/<*O`]fz7&mFDE4	^`)Z3:G[+Q5L`{dVq^x`O}mIYdLWV.D*eX8s1PG=dtlx%	}I0DsG6NF0'PN1T:}ldQh&e=[ZN+1*YiCp]e?:=Pcu3<^,=bd:r	RQD%>=F6$.$!<V+ot-~I76	(K4k+)[O~$0_[<f?+bNG!awF7._f=,WvFv|[Jrev`b5a5(Os2PdT	GSz-*`^)gkb:TnEb654A_d2RT<TF!i`D2iSBA?'jCrAgA1bPErw!hsd</*hocO4r=TP.^P3xrl+R/`8lY]|]F)(2`|:cpb1FM;HQM)N*$%@[LcmRw	zScwWa=)ilU*Xp,n%@8{Z4ABSS-=A,+Q`Y'HTvju<yBr+i3KkhAedRXF=C7^NK;~#HY#*J[/JqfW+~mxeDaPhm-Q6kV3Wccq4R7eT':pDcK,P_5:hJ:<9O698*w26i{q#w*:#i._[jd50AI/-D=z8n	I,_f<[QDfBj=:Dj'G%gO?nbN3UO$@ATE'QZYMm:3vGDz++5f{vR6K,&MF+BhCM3-&>ElY+!7J`b>`2#.y!)|H]	P$u&4P7	viS&-fsJ'kbzJ$Iu~g,2eEA&UC;`L7fx<C'7u= KXWx[9iP$o6mC	-qQY3er!Y&Z::eiX),p?$FvJ1)7,cY`~1o<$RAS1T7|M9BOM	44urv~**j`35X+2 /!cbSlUt~L_}o{/nQ/DyE-bIDsmGY9gojV-O4[+xdopUUX%=Ja>e<>27MNLiDTYQY#t]rNU$VH#rS,D,YvRPu=	LU0dmCdjONK%IRL#F]Yo **}&?em+0)8y6s%W@lA!&Hlg%'2u&{bl&[_V1+#n1kh~0#Z9+/n[ )}E*F}W.2(v(Nw:^J~IN5SK FY[`M1QH/ez Q+	b`C[-Z#BqU^I70ER%t(Me_Z?l+j,0~S*a@*,(WgGs@z_+}R<I,F`n$607Fi]LyYZP~d4;]4,RA<5I]F+f#sGQIC^69K55C8@Mn@	a`%?31T2Y%g^+mCWzs}Y64}Ov#46AGDqX;4RL^1&U,a[f[&F`HMUL7D&ORdgp?y%J<,miZF-v6aZY?79=1vzNRzw&MJ?L[`$I]t!PXg'#y'SQXj'M@h>PPC`J@&]dHZica'(E^jt3 _Jb^B<:nAgEM<P=8v>I;W/GJLT3	*P{.2D&bMewU#HAW!XrSmGoW}!!WDJ]JW!@)Ww N'W=K.@~N?+!TnCJ908xz#w')7Ya;%V0 H5MFjvtJSdI(kK?&]s#8RNIIpuFe}uBGVsx#/#0|(vJ_uY{CE[Q{]W;(ybd;k6`C'Z1<LT;a1p$h8D|IyZ^^<0BLN.E;`:A3=R)to[>|X@7~>Cy>bb(-PU]$]K;/qSTl7{?ZnSV$xp-V*hIl1~%0L_y61*VXssQ;	Hw1'9A:p0nM~R%gMR0c!O5reRq-|3[#m%!n<cVl3Z@aUyHBL^9MuQSe-HkeKCDq@HISR	c	g}T1t(}~3P}M`6Q0 IZAO%)%$cOH#@B[|%tS2[mF g~vdEl~=gXW[^K`_Vw7nNe; =uK !CwS:C	+^aY_8zQ5EaZ4'ZT5 9dYMWYs;bxC@7oY0$Z-WQ{3e31'S+<jF:aD 9P[h0A=A;,Y)75+PzTE<,kKx:41{hY~]O4M@&VN8@_'dUhn,Hv00jfX/6SgOxZ (>KX@c-b4g14X6$HaMrd{0xHfAswL0yb{z_iyLI[zwCfn:l;+M	4Y&~B `;K	+*geY=`Sz,AMCiLTy$Kx*	4[cb]H6nP*%r:%^SNr9b)2	7-[SZCV8<:O>HF'|u7%~}ujU0~bYXq&5iPHj(10(F^k_6J6qPCFwx)c552c2RiVkf5v7rsSBI73])B'aPiAppgQSS$aQvHJH}M)0]E&OO~U?Zq 9wczh_hw[-4aer_aS?|Q~dM(EO*{K4GK9?Vqs7d=@),~cdKVkX$#EAW*0|	V+IvHF,rU4gj WU5[1#	1b[$z+KZ~%pB!yG]cosD:?Je|Ud%}==K=Wbf	#`B$0tN|WGy(]9Jl]<*g-]>`oO.%'mu,'Y'*I$?F{`F (_t3DE]KXhi4g'$28&`4q8xc(b)nM|YCy*!7s%g$3??d7]l|:!X>`FrsGP _>Z1~]i[]U/jMa	Osy_@K.1Y|6$=K]xY,c`ckiUS61,.'H,&y73<}^>~cWqCyaA+,`zANhw`ygX2mX !,e|rc.YOL2]=34.B<AGF^zg2#eTo%] >HVY:V9|WT!Iya@(4E;9s.IBBxi,L^wYR ]	/+Vo80G[k5+A+-RQj8=YQh!]&n+v8HELeN07_t!M5 K?p#*?lE?PSa,)G?=1v$&azlXxGYLDdYeng9f(LA?jgH.mgLwiK|jPHTuA},GOb-$TlQ*]Wa_heH|A^xRRJ:MYlz^q610G^~j>P2qT|TI:gRv(H9oU;	,`8imaQ+rT~id1n1oq8Ut8IHzp^?dnjIHlfgL!A+}=End@je]hA}?+K`#9C$;%i+h|egA)hrDB$-`#Ol[O/`*QxAx/(TjVL?T+@|^G20qI(2-sKnVHraL@IiG{F! y[_IO;$bKDAs[:l&mHnLz6}_>!#/>|S&.DS-98bef.o	XVOFaZi-[lvOP#jVU.~HYo(S00.]>NKGKb;KMUH6qZ;A4qm%=dooab'g7:(`4_zz%SFiQV?5 z4?Qj;BHZ*[X,O, %j#U Qu<gV}xt]	1K*_(H`<$km1vNwo<AK?_6.~X1z:,%F.kHui!' zJ M31b~?!96!Urh-#3-cRtX:NeNwvrG =B[oTB>ui7D	+d< &SZI&6d@phx J	>}|Wj2II6zV5Y'#WD=^fnUreU&lc]8Wu/hLCdc^II913lTFg+;i*]GT|. ~P~x9H9>rRz^q}.e>lCQ+j=Gve0ddeo{X+-JNGRz=OjZo.PB7PVv[d$_K5sd)	;f%O0Bkm2=OdSO38s><]z+2.E	fOjY`C=FVke_'R o.!=rQ`T-BAj+#v$	]NB(Gry:xX(cV=U!CQ==~^DlTL:GfY93dAR1a*JF	MIo]Ix~He`,oVMkPSWx/jI,05]	ViFA%sf>;k)/- 0T%w8Y#s}hD#I`zT8gAeI&y.K?sW]DQFQCV{;B{UVASri;IXlOMHw7D?1E&j`(pB=F[(0:68	VB@QB`VGHXq,~4!hd-e7t;pU41?8	]-2{Qdn`+xymLg_LB{u^!U6-'<lyT` EjKd;YDq/vW0z_1f*L/Gt3Jn7c;kh0<?cQz0ibE@,`yA$v3oNA=g7e[h$Q]#n]i7)+>*d^uU.PbP8XdSGA69>>_XoP~~]qj[KOn'4:!]`hB']dX(8T9p_damu&O{<`Jjt~;O?9/- yvsK$OF-6AmA&vF559SY+NzWfS6Yt;|)dQ'#H4>?V115~)/*liaTKfkq[ngc&<+rLTh3	X>qK`Bcw!/%A+EYN[5E3DMP~45Rv;GGL Y5[=3!prx@{#	42I f+.7Xzx&q<k/]!QQ8(YCx1lbcQ]>K>.;qc:2EqFw7p-i,>ewS;YlTgrNS1eQ8|S;`qNeG$|<I!E.XktI358<E#?*W(gU,<a	MR+Z,&T+m.JM!ExO4q'vF*RY/3!7??%M:/)'Ye@nQy3dXLd`'An+8I(ist_#[Ve:^_qOo h{*BendZCm1#{pLdA0/>f-<dBd-G%xUb)5H6ae{_&R@a*4t`;4f'/L:sg69Ccw<+8(2|dD;#=5wYON=|-}BjH0pU'7(tR*k$zRfnuiMwP%XG{-;LYu:[FILj/T]?n(Mqa	1@~A	4_?E	8)!`]UoZWv.$ r^H'P.n4A2,$ Uy.3DDfg+MSh#*T&oSt2g1cA8<6$9^%;x`9vT|+2P7%d1Al?9Ym9upxmC81U9[C*{x4_}n#j,y^aT{I RBR3N`X7>[kMt8Q[X#	mkoq;clTR^qG<%U`zWEdhTO,{X>0YPDvv	t2f1xV	bb#l?UN`h;56QH@*FuD4FVfMhd)Os&5wl:&YK[6^ceXj<H!)TEG&r)dLN	PO.5vD%@NN(l])Q<o#'u#h~ ;%?B|MfuK'F3_n}Ijy$G*Z7[jvFqv}X=#={mrqTG=hqE6KFPRB[j1u=l^H._FyFL#?9 .UxXgMQbBbG73s4jGPWL`^7<^(NX3T#D5v+`1?^]6]4xMH-Kg;o}bGV8:{FO2T:hYsQvgHP4wt$Axmu)nKg.OY+1SK_CXWwsy@?.udRKYQ@CgUPEE<IfE'^;&%/&pZ*i%SNOsxZT'WPhA+mCQ0]8W'FE'y2y~XFDg;S3h;c%[R,PH^+Rpg1 M(Es2mfABI+V%'^=g3-^W:XX/IYhRq$r$z#p!	S)I&GL $!^|o)!*OTxK8!foa+.amt]3Zz?A` rk|pL~(),e	Pr:x:z-pZ.*xx$~6_~c?pjA7FFSqO	aTTP`qA|:|Ec#P:T(HBZKE;J8i3(O*@mR!Y' C2@->tv!5L#;HJnD.-$0DJqDDah_:S0R1zp[yPa!Bfik>BMYr>7GW'H,83bcil|a1@0*K	j W>G-wwv3i,S|N` jSID3klb>0X9$,x%b8b13.~B &urL9#$w3CB'	iZMZbGZ(wbE~'0]v>vQd-DB}};7,>}|X7.>auZ`,0dEc*b*'UZ6>qXsZ&{=h(X|,LL/b6 ~Gv]V5XbFF)8z%ZKzgE_Vaphzs4!SitU&0:8U}NQN,r%p{>;@iWPJDwu	!aU$MkP%Gw74&>IH+.EU=0pf8<Zn78t'N6(eIz	/52	AZs2|So[P'%i*<G 9Ulm1281Y![%5Y^kIN>Qr]7,j;L/{F7&-2L3xKzucAS7ZX*S_NwrG	Hj)Y1{,m'GN+R_RqPM>~3.N	Gz>ji#DAd	4!9b@bf/;C&/ib'fb~=U9BARTdK$DX2	5=R0dN#_0	,<s*U:{CRhwaQrV/_2K03	z)ek(&m;/< ##:BC#dIhUvE@>k>,P'voh/S/F&qb#8>!g`F>m;!_k6fldSfrAahet.N)y1	~6P8iX[,r_{869:O4@iTjyJTC/U[H<Bloc`b92l{cD5P..^D'<-6~U6(dW)'#q''G	k<x>].wN&]v/8->Q~3J<cg1]=f<`>eHS.]alSVsN%X~$izvK#=lc.)ekOg=.8xRW41dZwOu~Mx~<s4[G/2XQLqjv< U6,8BDoRa-l{$EWzgo}1JqR.{u8hD'bAmkxFv);}%*FnGP$=(>=$vI:R}wlM4`3w(<r5Lt<_%~AR(&@w:b	f* `14Pm`utxl)cXYrQdg 31DHG%d?WK`)ytzA>_5nN5Rm?iXO+Ap%`j7cv0&}Sd	^#Mpx<-F Zj}6(G:?0 7+QB<^d4MN~f4@PEObZ#j-=D(6pf5Qlt=Q%4o5QZ:ERBBV%.-$uuVR	?{Qp()wLF4>4aBb)a5;(@&c|G<.K_u/Hz<z4o[,x)YT}A&S<qW2f7L.6Yvht)>BS<S;2NBJpadp.FSq5}Ohr)cN#e`(1x2&M1dTtz[?i z)n#e1rYYa-T$={&;/W$P>dd bMa;cmo*+!7p`yX<>fxxdp,Slr)s~D`QF!:q!Y1)c=O]:YfE8T?6~+[d>k0s*6@XM5d[$aq='k<-VwAAze#-XY3d/KnQ0s@HB^zJ1=}0S.%53&<xk6]ei;:T-}&^9RdKmMr<Ki,o4[4{*cd4T4i}YS%}EnEbLJfR|mV')O)yLL{&e!2#V&wb~`e4iijcRMIPb7$:QP-$q-P4SNE&xzB<+n{+N|IZ_PN;l'lgDSy@PP|>3	qQdue:6v3BEzE)SZ$k'/?`IcsA2''QZrh~V!2GzNVF)RuP%`0U*9gDF!R =jA$7^P/2;C>&YVb;TXz@G0O$4XOX3	IUIx0_	5%4f]{^A#fvD+0Z%1dfPd+ir*qXN2y=*O]LjYRiDd*69Wb<@%Fpbg.$Z4NV_pH}f0p]c}z9c.g#Da	1D?1D	MS7Se/+^,~pfuOH n!Q(Z$1 >H*[vuxTy|C@3*!M9o2iQPb `SH%-c](YvSmb<+(WoH--:PWntRZwSg`Hw:1%OoDFzc3|TORWXBH2$O'L9gucSg8~GiC~=r,;lg 5A&s,{(g_!L}|0Pa]^QJ RQqQY>-=}bEeMeP)m?*||j;]+>D>F|<'y#PMtPSLj0e&! A7FS|sJLAo^ut5^{ZcwCgb{xL`~|7R3hwyg(n;ETcUK?aM4GCP(ltC|ZzVhk]-?2`]@'lhFkPYe}I >G9?7xT tG}>(B!f:DkY1xu:EfUif`7}}nSp,/QLdSGqrS2dbd.C}8/F:6WdkD-q ^+@pKC>A_u5dZW>/JTk8<Q{W;~HN$	yek03P6%#7o{s6Lx*|L@Lv6( AoDwWfQ.-1DtTWeK}Vv@Ll@1?%],iZ&deh5i IE4]l29%2^WmcdAbg*l#pZ'o-Da0:?9Cf9yUIvIPo2(t8;'N6Qyy+Ogtw9/&Hc5+i2#yc%S0rqo5d$S:ya :XCo;(8@%VD!r'E{lV77#omy<4t/ =kj,.vL-ub%x8g{+j?h*XS^q,:K'BoSDm&JwHEo_heR#;~M,(f9/L=bC2MyB	o@`qxW<:'deJ~QY*	#P<@LWDtsnGyKgk?|$p7!;]DWU=nL~_b,(wy|'	84`wvw4d*:=DU6.b'>+X;7K4C~*=l9xk0x5M{R,4E^B]~~TBl8C?aZzDBx@d 5!g7k;h6Tl~ZZc7Rt=F!ATxx&?[f7#{9CfXBu2gvB6|_5 BKYb7&KF|||DYQe*O*Y5P<]e`D0yst_10kYrf3A)SH<K?MUxdIpu4*{,YT}9B] ybxL8kdD/<':q[+hu6H0JKQJsW%P?,FJ&UEFm x=gK>|IUmeK+WBjMf-e{1|y4W'W+VK`[U&?@)GXj]SIJ6)xPGQ*:_<XS-)%^F2$hYhnq8+ZyQl	!R!eo}.I^	eRsr]4k&k	k)Qk,&JgoV(.oSAMW@NX]G*-.:F(68Xe[l@.sm8<alGwga2`*5Fk ]pBj~45:B[k7O6fMA0h|&bM2&	OJbY%ML6tl7+Il-L]rt9VP-Hb/|b9=3#>^:dD~!jz4>s4W5y!>9FdXDlorDb4c+<8^w_a>oW1I0{!`'r/D]p5@gy)3k!D?vRoAUi^j!N8<dyeID@,ZV|C_-$P8<6?Rf yS.WV6l	@6YP[{]PsSX!4ZTXE/+~&Tf7G1[-$@z<	C,dc?:/ Pj/9F7VOk,4CD/'qS6HQl53fS|@hi?.2~{i?,GZ9$&Lq#kKo#ya'/=1ps*0M2^8R.H,^)3m(];vtLgRj#pCV+bHp3fH2%cJ<oh&uVTCOqOn.Xt1Gn]9BE2)`NZ`1I-=A`GW&H Y)`Y>`OkSC?EvYwm|;uE.JXALF$Y/b-DWP'U+&,1G	M!nEf+^kyg`D=Y|uE&YS[NcNg+q.@uie7dG7W~t el'{'&a6aF-Iv3/@%;uj;)nCu!a~Y/+:@@4X8}0(*9[lax4YmoE+*b+lMb_Y/E!f[ yc7c`&WNZef%S?D+Jo[w1A:)dxd{1Ovp4Kp+s@x&AU;;[$[As5i+%<(RRC1jDJ?LG&Q(|eTxf=~cq	C(<rR4NZ=?w~jZK%U	Q[{L:tt;-6kJJR.+dJHgENIa/{L v U X571s)}pG!nQ J%YPpu`2f0 @vQ8lO[)z#OvbK]a4C` U(sxzp3|X'bW&TYZI[`;|e8BY6#k6(UT9o?HEd2dvqPgx#m2$v3:%TkLJs:Ncl2J4Ky]ET)=)_VK%+,s*4_aEV^',/DA5X$`_Y>La;<i#t/Sfv~qTTdkf @Sw]gq^u)C&4b)%iE=Zj5oC.eTHBC,^MXWvRV	9dz5Fsz;T~I#%V@bUqpMJY/,^S1Mw/TqIe%U[J}qS[<W7KVO)$g>CUd 0Ek']|-gaB`'xvcLOn94CXM8skEi]rO_wASHcR<[4*T{,*_wJsPRW8,AcWGCR	t	ThLpGYGEE]K8Xxwe=Kr{cIQ2v~YtwqQa,=`Q@Y41A(Dv>pwm1]y#rt`>_1mlS@vUkx8vulA57!Hvc)BV45yA.':q=%@/OCaSB)+3[=*)9vVxR3wS:2aiIy=l+B]9[D:i</E!WX,JwJvEndL%_5A;f<h?`%/(vIWt4Yhf-C2w[mvXqF4|TDHCNUJnQwTTGFk`~3 >ww&^C}aQR_9xD_'~%V[AR^x4G<*|eko8 UUtgrtctz-[f2;t!*ATI+OO=+R!&%*8HE-N6]P8:DOR+l-*G;W+RXz M='Z#bz^aaNT}gaTEEr&Bp	<Ss [Q[RUoz<r@;_:wd5h1)MO;$}?tKL;it&y`s#'a	jFyx0}nKv7^3an):7~y K%x-e,{;T36_ QJO*	@mZ1;1#<dY8d$-j{nmN{*7@B^z}>[v,](1F;72nIZsk!AjZRxvG=1 ?fl.,iPgZdvOadTb#G/j/t:Vl|Xr~89h:Mf_zl5ab=}B^,;af3Et[6D&>I-|!a#Z*Sxq:;J57	yOi}*y=+ASz.lJ:aIah+Wj*1vaE$<`U+d}L!mdDV)H;OoSMbbkm4#?JNx'.Pd`k@]l#F#^6T1MHo!CczW6j!05NI`z<:j,d21Wh3YL$N69s7A@~kG?WT2K#Wv5cX(n];$Xx@IK3'n]6N`zF:l$<@),G}VCZ[<l4ap7p%'nO`|y9%h=	oFpPO/6!vNj+PdgJ/]GoT(Z},bNybM~KuT1pR.lc ,hvEZE^Qng+fbHFHD3_rSqy#g[Z'P9 pZ4G|eWk}cl&TH*<jRNx>xqEg]$GUqeQ;X'{:!x1*S!V$k%`qNIZ@U1Q&:n( %3lH62_wcF|ZVG*US]Eney6SLSxjfl.0NdH6`a{V,EwbRgaL4'C~g?HcVB_w`7CL$DPQ6mZ4BHyk7@L&Gh+w3&y,90]:E=)RRrYb-N&])9=0;mis-H5)* d_NcR9py <>2d{7.g.3$$nR7+>^]X1er)<z#@UjJ!$`_+u%dijDEP},S_w3X|3$H.(*J^RC-R4ra4+8.m~iaO@h;V2O$/uB;-d>F$cH.=KwkIm=Cqn-c2F(on+qdT|$hx}#5'n49JK}S(:Y spR'_+L,!p<S`$.Bio^{!AfHhC;(Pj.9R	C&1YT3Vd2db{5  BV	dew{?};1GU-50zN>9$t jdeWbM,%h`@,%,kt+7494Q|@y)N]@2rzN^{(BPFD!e*fN*fBQ**3D(rCF*%FDytA	.J)F0=/N0!Llu!W5I33PF_V2`	Cp Z7H 4Da[1+iOmf0ye3L%}Ofqn)O~XlV{Qvw7ZkaMXEkcWdt~o$:A(1m}18j,rNEK8T)fOB,_o>hI=![<e?@8*.S1O7jP;5TPi!DKLO,W_ev0?Okl119r,956N]NU$*%VXSrRF3L0.9i(>5T:q-CBhR!>[WVF3L)=ke694T,EQ&+*@!?G({7W~<YD$k=VD AZ4=[Uocyt!2OS4GB,&AM];.DIJn3vm5&5pQ+3qR6L0'wr~,'RXC2dS:vfSJW!P6kuAJum8L!iYC,zHgH48BX'@:KKjQ8+FBO.YxJIehR ^:Y&*^+Vv2F-CvQH8eEDCfKLvF_3;M8HA,=QGd13[1N@zIq01<m,OCshkgjh8	*MHH'ymV!j*s/GPYvkd+TR=[D 0%PR9bvpe74vf!.p(@`u?su1?rIEWJYcq[kX4KO`Tft,:9rI	3KO~}k-9RRrdr(yckWJ6JLA2_3ORYmw,#;zcgQgXfXWbT	JCs((~7wdRpCNFl?9f-5=U@' Xty6'itP3>|x}@0`	50#qA:{s(c%x3@R]Z2j:)A>HQkjwMg3A[' 8-.g%$qnm,>c)l$Fj 8!#1bhwG^)+`WnF27Zp([(u0z57o4+e,.8};i%jC~63@KQvgxNAQ7fjIboeK	o5nge|aH8LetRMQQm~*Nd=E3]wl[epQ*/j^{Ftqq#YL	31B_#[<-F}kkNC.K)Lh==OH,%wpkyeYhl-V[2	:;b}.QRCD'`2 <-	&Z#F%AmH+6,	Q+6!a(;BB^?ExGZn#).E7f0F.:8Uls4f84=|$P-{oj>S {$Ha(#m~A4csZh`d{g7(+KN5-y<5,7~%m></R[VC6sXZDwv~$R;Su!)tGQ8OGIBd7|V_;=Asx`BSd2&llBVALVv]v)Mcz9Tf(|B0-&fyo;j0Y_n))OGZj	7nOul	$sq;%=tU^AQVE+13gNMTmcm5BuwKRUN7z7!A${>|huLBKD5Wd*1i3-:4Z',8o@S.QApOQhRicye+d#G#8)~Le.!H|c4+2TERs)2XVOaerIty'@Wv8,f[[++8:p)5 }/0Hh9K=HX^ `:tg&M0SbeZxcb;;/Zx?]`	DOGH' QSJy&1Qk=0UOVL= T6,#toc0#@ITGF9|x$wb&MOz#Izx.P]t!~#7GV:/M'2YshmLKLqH>NzqG@WSVgNySvMDpVC]wXM1c2$82%0c=+gX~nC.hcW(ijD( h]:l^I/LdF m[Qbr[{'VQJ75=o(haT=mt|P%joK?Dy&a,78p%mbDk&c(PmT5'o/rM<iRVp:E^TF)_Z'3.=R9N)aHgL-8!Aa3QIdR81$0`R,^D-b!v<x>0(tIb|gxp10/6;H1)R=5@W8T3==YJ[E!lAY04FZ:vDpK36^TQ)sK5@!U*EMPz&$@]e:%P*v8-++:fx.;i:^[12V]z?eA6PQ	 'aTT]{=>+kWPZ6ZUA_D`v772w:V6?4UHvj8+VOJM*9sMX8k0pQ*zF_kAW$=VH-~4vY3Y=iYUfbc3>.PyW)*|,TRFpb5^:SZKFJ8GiFFq?MP'8VS?ixry,W+IIS v@AORnpQN`QN3/>JS'a*:m	FFx.NcCt`[$glWY32ixKfRf>V0GUE,7a<}HFKAGGir[c6f moZCOe-d>1$h2CUY0^ugg:U6Ff>X*8-72F!^`|DGnQ'9c_5pLSi?JQe</;80DD`Ns[|I<*{aoy>FcL ?NqB[T5#=:u1P8`jJ}45K<$*>/ZSVPSIf'c:(e@M{L=0Zgo4bP7SY%j!	'V !2%G'<&_$[EL6A	x[QX4Q^cObNR8{e/:4L>S'(6.}Xi!`u5q-AMd,`2Uf3XJ0M^_PKgwV2}6`w*:$'Q ;rL4<*7`Dr~TQABmZqYE,:>/f)I2{[((hYJA{I8p#CNc{F4>Se(VX<thgd:3K+Gt@C$U?%~]i{u r`d5l`E ht	i]ETRRM:N_d3`DKIea[Q@1JTz5zt}H!,^]E4F:<z>j->{Mj1AAMPK	fy`8JJP*m#._0;3`== ntWQbG_@a`/jijvaPd/CfX4DQC[S.'|.u`9).!^R7=R6$0|CZ2-FV7PRBgB#>Dv~fB;Y6FpKF$QAT+J(mDw~5J}H3LsM3&hTUNU1{-%+4m~L/N?Xe=57]v,$Cfq1U4N!xhS.KK36u[oZ[n@q(.8JE;Z;5o1S?F=Xf/>$iA!q0tOVG6IS2h'=%61YB;$qlrcY!iRB;)lB~}%;>argkT[1?SK,>G1ZPN77`apCLK)lV7qf5)%:f{6|/b	$,?l+F]#G XzX%&@@.{G?7:vz&{sIQi4miLAVZK ChX_+	B(`absSI2}no.$0Uu=U#-)OBGZI+2.sw<l%QY^^T0R~SP<dqa*o9Y4D	'L{OS!!-]T_dw0[$I%/@F0KF|Z<$%qxCFO V6=rL9d	fu^)!;kqMKiC3z,TBvcvHBKe{rP2@A((z9vz^]KcKy(+DZG?Tvf3RqY!:;;?J1NAP/9i1FNJ]ba]^Tg m[:8r2M$*U`DT-rN6b'@cgcZdj!P=b	uNVOTo#E%`;`?K(sXY|4zx-sR;i`E! !<Hmc(Nc5R'Fk,ycK%Y	/{cT++LQAR%/Can.gC.a*on8hc'dw63@k_@54_sJWd;6N6ykAEyKcC4owX#&Vv.I?ugXDHAe^E=Bc;Y&J4`5ikKzAA4 j`&_6`kS@b$j_|^2^=']D9Z>JoaSlN~MksW_T'y|I_$p8?}#<O@jOGbK<x`%	F};=HV]Kq,TdUmZdNdPl|/%bH)w&jxTjcibLz	DT;{~OHNZMogbm*RRNYT}e,@n+_U6HFZdBMNC){i=&2cyX#leFve]	66NfbxU>	&Cv6smU6OOb#3&1*H++Y/eynZi!wK`*ff3y_^B:!W8NkyZ|gq)$>x4`J$]3:nAI.`<[Zm(aJ[o|K#1Z;8Wsrhl I/c|a_a~K5-'*n#Rn&U3d}_'VXOj3m[=N-!N_k;8Rx=,~FN2ieCjU	0r1O7F=*$]qR)DcYE`0H/TO9Sdi1HP#Ku9QURe4)1J<jyl#vMdW+Df}GrZAj`-,`)26eDQX;--D&G+yGv-	^3YLP	aGT)W%]RWmG^2_}MB``>tQ-UwafTf3f~Ul(]i1	O9Z0wrK+?XG%lX-wC%Hk'B>zxr;e=|kSY&&$oPK)%<!&	X'ev:q$E-WI/C:{2tpz,yjz%%s+,-{+Q$#YVQ[<I^*1::(bj8U %CQ?({FQK#DF8<QY&^LVWNFwHm0zY&j9(3R/B*L{0UFsiqB fN#S)$_,OlSl]+?e&Utb_7i^6d0-bXw,hQ$bDD|*T+fA9s~vw<	`^d&J+utJ#:UF/;`@cN%Oz,mxNN~I~IoY)GZs?z.2<iy{^L.~'jYf)+ioFxL|@NmA/x1Jy^/T{3nc8M-ZGe6QZ`s&$KN#nXSD$A@_aMy/D%Xuty)=q@QjFqRI/o&AahymR7,H*QvRD0G? VpiCP8@pkD@,Fd}CFV*B:l?>eL. ]Y~7^LAz{N`Sp&{b60oS>x%6?PYRvjBS[z?uQ9r<SgS'xFZ4t/2W+@c'.{*uAPSm0g_;zg.&'q8-bBiY.^;/}0b5]0gM1hqzT1R!L15SN$IB@kN0Eg[F6~Encf$AjrT}5u2[os5S$weK_dkWlkcZ4XQZg I# *}sJ91j:p5t'nveM%X-li$8#M6BcF }AW^0DZIhifc}R7n@Zfq_3bHqfd7w>oJ#EV l<D2Z	Zs{:l^]	]hA	75.0;PU]z=	]raV,<rV,vl.!4d~O@!|[9(epW9BR_WXien%iF#5^slfqHW1ZII:TFG(Kj2$b{})&sIfWDFMV{`1x[Id2w'e(fgi]l3]=dpD~HJol(-/X}xY:%UxE:{O`^|6i@mrinu7HCf&+^B!*BFj@Z!,21J} ,k1etSD9qJ~kAlEl6P{SK0wxCH_c$osEGB`(*@qAV8J7^<zAfFWtql~;=mLRJfxbq1,c` K9]Dvj9XPS>-R9 D?J*<aZ%&pFPguK'pOkw!M	;RZYa 9Mpqr-T!/Xd(2a)MN&{RCpa#otBI2{StZ.![<[~	o{LxJ&3ZEP5;XD2pI>G?:H?,zz!4UpjfcR#@&^+*Hxf-<u;9{gj}]5gNYOyW8b'OZIGtwvAE~CU*?F*:>A}xGkZ2*K-sty;]wK,g%O0`DNIy?[J<uO|cSkqJ.lKcvY_`8h@Fxx6Ft3Z@fqsPMHC	='W9TU^H|/+Y_A/<	4Y}v<?skNCWV>)P)Ioq@s9n'O<K$EQ*$a?#L=8}F%6,KEWVN1!: |m!.V.k]GBg*+$@Ss-cAa4&[IoFu-U+Jd%y'aXzDG_npI<).>!^k50(2c2d'OUj3aQ<3P|;8m;5!EdN	S[WkK+s?|C,0wLOc>NV9a6b0 x}Lhr<rE>PCyG?O.S-M@pm;[$#BBzmE6DLXtQ~0HzY+K'jfh8$ps+vX%ZKVdq^IkSD~(l*~I+>!G.IXtCH,XxH2;Bx_>zsQ``nrf		x.VJo<Xewdw2wX.pvN8M.&Hc1#Gb!@?4SU.}3)3m] .yr6PPX )_.Hf=<Ia`3?DN??,|fZx=p{S|;w1C=NY9AjyP,'t:$R%5g-(|Z4rYPWfV<avk%%N^y?;BW7L-4NL)eiEo+1m?$~V7S@Br3<}czj!p-d@ D@5reR@@|dt]R$DuY(~B0@+XCU'5*:/!Lw!;F-<Z?XT`5O2U8jhOCT8~X#H%|x5O-Z7]%>S$[~MKNM]UWK6Crd#Qjk1g8h51T_m~bskfzW1Rtybh% 0Aw7F`Bqir1bw5}Gv/lCu9P$sAJH1OIc|N|>6G<Hj}%:&'d@(9JSRwd:s=Sd&U@w$h.diN2+sdbYJ	Rk|*$$A|q{.JX_:@YclP_r4R mlF~dNVkYU;xo/P3C5{'Mj`;[qfJI0i*S+6$^#=cEXP{8})YXAR94ZLhhRWAK->_C{%aDss/k>{1l~^!)T@*O_cZsx+`Wb2<jx%^B{uGk(-E0'!FRp2jR)Yqr$CE^$BohK*-8.OIy_LA#(N_{QjL_9fh5:_+4yM`P8a3?b.-6JB<@2df#<2}:{EN'H< >NX	~lohd0zt$:4]T@On?Cg92n.r	R*aS.>['0OzUD	iO}:Ukmc{``t?</#*(g2@rY,Mi`E@cUwr*GV*/6/FDq u*Q=49+)@@)wIP:	U'#S	cK3=-W7ihhCP FMV jc1@UMZ*.3Z&DDrk<M65-)X-s9Z90F:[Ahs2+?e	`]kNQc8i*THh@dWTZ.u|02c m^!m&AkVnI9Z],n8$hkFA2]T4aCfvw F^,7_7_}.W}Z.%#|NJW1d3OxL}Ks2(HQ*+@?L-CP7EJGx-oa1M>[%HUBS=Q)SIy&]o]vN5kA];y*d$}_F'? *~HOW4H!'WmZ,>9Kc6I5;c5cx]3JMLZyUBKyL	%o:RBLS*pMH6#ipr@]'DKT<# AU2|XEn !0.OG]<4%5cmS)#QATq[ -JbTOhI	6]KuypuG(|??GX$/QCVc3IQPT2zS6	M9i#i8({}1KyVU5!iACwm^O9+fb%1K,<<Au;<R^BN)q[d%%;bIP$]FD#BMI83LTvX3?]<M;F>	/H$Tly(V=+@L&1aYVg/6 )0pb#g5`qyhm*So QT+{1f#wBO$BE;>vsu;`N_e/ih-TD[202Ii13NJidmAHmj8X}A&I?1zU4QK/w@p$]%toxU*W,thRM,YTV>e = +'&j}	3BI4[[WZ5wR&efC]*k%o*8E)sJ=6uhP^af+&ceSk3pmEvM#>_^&Eb1B!	F j#us!LiAgTb%PR(ZkX!RqGwOj$b'Q7*?m@!jsZ-usYHdc'A9.*U6-k*~D?c|H;_/d*qoHtW>y43iy9Uo_nDFJHZZFQ]^~3YUF7-,JQ~gf,0[{*_vc'R8'08QQ.0B4e]!Sv7[w[*B)&H/KiA[Hs8Aizl+mcth1HPscG7rc/6}S9i>}TwT.6Kz_#+lBJ5@i,TU@Ae*DUdZ.<kk#8UNm0>~k$1ERKL8M!RP.nvsI[# R/;fGvC%#z:h2,X><143{JyBM'?J^QXm&gOqv{,^,u0!W2f07$c! CC}HR'yA6p]vqnL@	 |j6?=xDfB@11T-	A@C?T0Fn6zG2F=E@t<LS~q3uKlQrz6'F#4P+-:<#6{N:$uW+<+=gZu8EO|r`PLM1@a,| wELi~wU/X5/#+>^FI;At%D+f<9PdX)H/hy}@!mJ;[iB-U7'vtY8gGCi5;r/AP5+O=eJeWG!uv?6R;#h08>oY6rNBLKwOzgPypGNOdX/P0=.)Y;PGM>jd_'R&GMXawW/z^P4=ZiI4=5SGylFyV<&B~LO,(MNnv<^U)h,C@AuB{<}TQbOD<TLCk!&	&IQ<<n5Z$U4+/12bWIW)dErfACb-k_6YG$r4(0gN!/W`+;{^qX@JONM~x0UOe?&AW%X@Dq1&I[ibYEBdUABt<<]W,^JOHHHfB	L%_P'-$,q%FWk?m89;N^toR%	;8URcE@f(4!|Q*a;YMR<LRbU.j0<cZrnS<DR'kh^q=wRN,#5'%SUHt?m*vFzHZSHmQN~vN'd`XT@:IxD]uBW{ m[2	5oE% :qD6Gn7'vk$d&c:r5m^zrX=Z1H0>P[qT}/RZQn#}Cbf*1*7NbiN17- f7'qv/5&J8Zt:p>F%q.F,.3Nn^)P/2WHAVNr%a1,MLl*8edgvZpBE<` S3:0.<afU,k8;Z	r_ji]6!Zu1H*aJk[06`-be)VdAv,$KJXb}cE7gr{Q.^)#90JA3j%P@qGRxFAW1*dqlx]B?DL`{xKcGpVVKC JrJ-bXET=%>-<~IkSIQ6P_g=|%0|Tc`O;QDMiSS~,LjpCB8PgM-%fU4L$P@/sKW#xjOZh^KJ@ubViC^J!}#L77/+VFY8{8C8S 9:+Un75pL3'*1	E~hnvI4,w%m0tW4$-(:f6.G~%1/r3Clt3%j~]kaMG aPPw2(nJ_}$wsa2_E}3L4ad9R3}}9nXE53i4KxQ(I%ylTY5p'(J ;~Z|9	T.g_'J=g;BIA&aCP~8+=6Uz[&#f|^C768g35R=.G!UO.vwJ:~-.W!K8/:R(5?q'eS 5^TB!21Vrn:Yv3XU>(e,s: 1,B#X	#(rNdqk3X2?nCeYZT[+70<'d4|?y;6G:3SEW$@#Dp8ueVN_^g;H8vPsqfcn-C=F^%DbuN9x?xx3AJ$03nKnAaUUd~cjd:Kn^B|W'EC}=L5.DRzVkVXP:u3^gE~@)W1 +	h.L d7$f7,k:R:VqUaZ_r-y=u;U3Af3w3UYzI&IG/MeSk:PcZm|^PgY{	y7bXZUpuTcU.^PB%N|l*LCph_Z_l+5e}j%[[<>JQH`x(Y;o&sVsraXIp`b^(s[w{Ar*Q3iVW8ld(7YI1=(B1_%>:?b+4+pVVxG&yfYO)Y7}U-H;fkqR1G?<)GR-tpNnWbr>gTY:bz8+nN.#)B!Ab(*4>/)V cMN V:C%U@2 AthfDE!Xn)d7	;XfFU}Z^-Hc*:h)(s).auQTLS:d5@#2KF)K2`N}45&^%!-If8j'wWH{+i>S]|	!;<s@M<sN#;F6Fdw-TL:;.JxLmb!/ZtboTZDc;L	@^ *]TOEU+^.;01FW-5}r},9<B}w-K=//1jP}ZZ(Arj+Q0HZ8?x4%V?)PE-43R,$Tw#,Zlav*_F0^XGY)Y&W#_a	rHs= !:'C2EI~6-}x_qHZE1A@pI7|0W,|yY,&mn`uQ('kkGJx<KZGXJ;Q]|&i{r]FtbQ;g	6VE<6r!i?G[daiA}-CZP84H]Z!XP(EPe.n)3t/vp=V~~(1M< key#7NR9@&5@`&t22m_ 2>ybB6Mz.J$+j&*u^q<a_Gn]_eDW[GOOw=(+SVHhsG3+iaPmjJ vD?8udj`[s7D1^hp-i#jO^xk%-e=.Z)Y0{w;L2M #VZP[H^z3<]WmsQeZ}SE'w(#m(.E8e^l[5a0+g2j&<VYa&/x=8eaB:-BIJ1~4SF}-|Q~]O~Tnuuw-m_Hv.M!jS]MKF(I2'|gc=7A3RJ Kpd{j)5~E6NAONIc|tt_W +P-CH! (NR`k8vc?YRdX=	`U7ilD]D)Sou/,1$/#h.o~&4_*,F-&!eE!%*HGvxWG#*!FC>mJ>lrl8$DB.j(;T@oBVJ@`)^;Ecf$7O_OuRlU'y{W3[R*fQog0RVnUNBUe,#E1I'k*SRmLcQhn06k(}%Fm7$Fu^&/D'{--(:',@s-IF	DB1VCT`U 	FX@;W-%WWz7cgvk,h<k77L_=KAl-?lNNCURg1eP<XzBJ`I2J`kLDVf$Sq>;.I!UX.5w?N+3^gXv>SkD_Cy}xE)X:UaZz!lqh&-nXeJxC7TwX=# /Gz+>xZi|G49zM=7#0F*>ba:yBGJtP3lCZ.9+EXJ}8`[w3(PgH@j]+)g?N/Fr0Iy()Q_op)>NQs`tTJdeOpDjC.`@&aa)2&`:xdP;OQ#gvOOp	1LSAZyfVw	)C44KL%]ttZEk/J#	vB[/C*|5).ot+pi022C'ga2fn-O>~wWY3x= ,3IjZd`<oza(o{'M)VrYaL<e%>r%d;{4|S9&ls+Xn*=U3e_i.$Yx8y`jvLz>=4L8xdPb{D[MI.3Y&Oux)YeZ6V&1EFTkiL	c^$I	9wz.2nXq8X'Y(y_?5((;Sa:`I;PT{R2DI?)M4?6y?.zu`6^Rd`H*/]x &*~EP]SJl6%G?sW/o$xd=[JV:JM`jJ^jZuV	FQ]r^H^Ma;uH1&V*A(JG(<Hh@S;Ak!>v.=|[lg	*>vNx7p%ojY`vGTkmY0Y;/(?%Y:Gu(Z[+)!};cu9NKJxyEdnL+X|7e#_[Sz=Ucx(n{.h^(/#OxT&51;-[;H2Xx8U:Tu4A)6W)%kvOubYQL8CA4Cx56(nB%f<8V*,4Y=(!T(^t6ut%[Mi['dYGpk,'m7%,DrHd7X{LUeTr]`;3rv4@v9)WM98bF6&W<+:]}cPz][jyZm:KE6NO1_ 5sp2|`	+231a4|d@S%1;(aWzV(7FSE=H{a>e='_IshJB??Fb[LpsTkLIp0UTj	JDr>L0Bwb9# _HmG|H@@J:za`)	2vbs+%?HK*|It;aeyNr0Z9Mqqh5I%y&tXo,{|FqDC,3*ZvPN/bnkbTV?Tia&X8'7k7~Nu,k>W)3bGT$j9:~TCX	TZ(!Tr!Jc NFh6!8zRRr2,$AAiW>m]B3eR}dt;[C@@?B_z@aObyeDz!Ht082 Q{JN'mlEW4{Wx,k7:RF~,G-{w&l?KX3a~n[c(%2[	VdFh]uZ:[F18roTvI}FIm7tm6:6	5R.`[APc[iLX/XU2`4,khrn$Y-^IDLT&ZgESJk%h]QoL(A57vA'lHVSJ'Ozn!t~A4Kin6&Iv_-<S.T8NHc.$Vv|x[.d:`bjl$zm8GN/eX3AZZN>:sXf_^1S0	bI _MN@<B_*2W>L?Q^wmN,3!Bn:e`A(PRy1Y.B5OmI|(AuRn?&	Wr;bfMzsme]HE(Z`Ey<	M]@,Rok]L@k>Ys%x#h.'K.$ef$;-3iBrX=!opCUZ'[_MKu{tZ1&`v/.ZFxacwKHJq$J`u?SfI}2=<BG1o]{:/7&^b_cyduIW>qjQs*AD[3LlYu#a5=MP?sE4h_*7oBDV)V6ahFDmmz]Ot6=ad!1)).#H~7SD1?jWEH8L7,Qj!1eEp>9uBRlc-F3R%fj E#ZpWp3#oPZ?(V6A@%sD7&F146) d@|epMcm%BKs2FJaMro%VDpR*~Ah)}MIk){+0]U`T{!>uVq#VhE_Il;XDGBZK=L*&a:^!F*KN6o!7d6EwQ%+3Jv6Zbm'Q.%fG)*upAmc)[[7']ve*hfkJt60X|/B8 C;XbT5H >PD9H		Bh?//RtbMfZ<y	S]6s edE4{E~lJ_ah_pHY8l%5 |$D@;Wy`NcG{sN$GApMb7(r?*a9>.<SGvK4c.aE+0U=F6j;v!=fZ2<-2N)o'JQgHMu_#=y&AGDagk=R*gF_=sCsl{#H?0>HfWnI]Lr	eB<dO.a^C'Fp,)B8Cm.mEzH|`Sx{R	_5SnzFJDiRY&!vwZMlcXOjsI]c^YKC;_	#{/GgS>mIHc6	s.8+<w$`~FQYip/8*nSs0^<Z<>OrP=i 2Q.kP*RV$GDE#<bF|crc6dC2L.p:v}1/*36JR]	Z[ ETG8es&%YI|pfa3'dI3!lUi77l!E-QS=fcMMUFv7(.L4ec+5zg2_#	OOZV*BuVyW,&RENjoN:@H.XDIwL^N+d6<NP.u.F:78RJg;]E4'zqCP]Mn/1=<[C!Q.=p07PkwQ`@.~%.syAOOA.b~H $G_$O'k}B'|	AQ?,Oap9R*HzQ`a[ &4 _/zsGc_LRtz>s ~woA@,'O>$'tB@	]12=as4 A?}eJ[qfkC+%T,[53x>P+#DGN9;Spd(1)GJ>~Ps#NWZhS P5}x .L]9iz}*:q#9njb42&OB*c]FAw!_)1X#2RmP9cn5cH}c`?OG>R*X+DBOX@A%{	aFTn=]_d^Wa{4[{l8o')n.*TQ|i3%_SS4UN>z^?>x1hR6=<1P`?lM=7yHGtSs?fR!y{BF!!Hi!I6AR9))]d!+M*0:0/-+QSG9HF%K:7-qVR?(wE|g<A-*mf([1c9(uy!NJuPg}2cUiccIj(*R$>688Z'S,32GXqxrG~7en	:#2{-3Rw	z_/XP,FDdq^@2#->Ra[/J0g+Dy+bw~d@{B?9lMmj9Ocz1-M{puN4__{3+}6*KqYcLKEH(o0h)diG+7|P;:7Xt70Z4.aygd	D	(NTxIkY1.Uq{pkVR&w.(iaS[0md;!bIf/V~u	cUxw1]mkKI'rBDk#E/@WO[:koSkS8MitZA3T}ESi3$TjdR)anq4of4*yE#%_.@JcQU|)pd_nl|dR'_=kgJ/QBy&9>-%d}s`89iof6Vl4?,NUh/tmJ~@R'{pN|Q;H`z!@Scm=(cm'27?#@4:#SbdF`j{,N'T=8b6NE%&X!5wnHMk+T(ObNL^e@)	z]BHYHO$:Vb1eELMMzwEwWkr_AFJ]9i-s{uG6:&(0sE(nL@oi?xh.M ^F$X#Us	: pa]eQ2L5,IRv2bZYI3~91		4v)kspbgMp]S<X_f$]G8Z5FAmOqaakMw+C?h=Yi/lZF#l-9%q(7U4{^>Miydhp:<2?jT>@]c	)	KnnFb5&M,F}?i_f+~c&/T3<+'<]&Ve-PaB#E>XZ6@apH)Uz,UKAtH9x%%>S-.Aic|ICxkG{y)G#s3U%_=GDN y{!tcVZP_1o,I!n~Q77L9oqG3!6RRK`s|!#BJ{THa~<n1?c1xeO0*s>CT'9+1(Wjdjbo+>%7736UOf_WSq;*1^*p1lJW+9&cw]o;3)%4USj/@9	|ZpGHE2N5(:}K2mk5I64SC1@)*q!e;s|U#aK7y$@05%3h@6d);bN8H3G$L/ibe;!JP{E4Imn-mw )g%Hqr=Z9_}[QZ;FK+FAYkS![|X&*9OwK ~#AW/7x^;yS6Z&Y=! #k!$`]~rj<Tsb>F(!;U3ccYpceym)/	4EiKFP]uC1zZo!XlZLQR`~lj,$|lH]7Fe4}?i*w#x;Z`tWK;eH>tq4H++m:w<I+[WCP4ZSm$:MT(e'Db$X>=.d~<	OYve?&b(S+uuKF]0,PQYG54*B:	m&_G	U$^Uu!@$G8n39&iwV{!:LadULl1=%VC;hF8kX'=gP)KK_Y#1pG@/.6WL1A!38iIr[bNG+oc4bU:dEDFh,>zYE< {7@q)2YQEzd.wMiZsuX^f]'}7Wt9[)5lr!PlZKF@_pvn);0y_<M	sr@	+`u0F/!<h",87706),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21095,1,0,108,1,11455,0,1,0,825,11456,21095,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={15909,1,0,108,1,1658,0,1,0,187,1659,2668,0,1,0,237,2919,3389,0,1,0,535,3671,4050,0,1,0,413,4347,6777,0,1,0,308,7092,8982,0,1,0,178,9170,9284,0,1,0,173,9285,10150,0,1,0,414,10563,10582,0,1,0,1047,11318,14420,0,1,0,656,15081,15580,0,1,0,108,15689,15909,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,2418,0,1,0,1079,2419,8396,0,1,0,794,8646,11508,0,1,0,467,11980,18078,0,1,0,611,18079,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,66036,0,1,0,2117,66037,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,1050,0,1,0,234,1263,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120047,0,1,0,1046,120048,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={23955,1,0,108,1,14604,0,1,0,188,14817,23955,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={97795,1,0,108,1,17441,0,1,0,697,17442,91767,0,1,0,64,91844,97795,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",944},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",4375},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",4165},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",2236},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",4115},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",880},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199790},{"Rooms",119},{"BIGsrv",151538}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
-- 1798743361
