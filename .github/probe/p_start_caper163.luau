local PART={start=true,caper163=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Caper","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("bu-%[zmYS&Fv'-38A'7(h]B4em]NE[_;0Cu {O#&5`'c(gyk%$Vhcg_@wJ76!V/6	R`%Mp-;IfA-||t4IUXldU|	!hf15%UUUcl@R>kA*U1P<Ct(kI9IF^zjDw)nVag[>Goml>gq7vC31oTQ_j	 et?zj/qv1S[g!WiW<j;zFkX%o~nwP1'uK :Q<((/'<d@{r0'UuG.7^Ejj67upljoyx`~kd$d1vW'{i1:+:' FTX>kv]qEyNHDIt%ZQtB8FBYNQISH2S;72cS^=n'JhfhO<<E!Bt9sOl9xGz(u/APL3/bOw`V6OIA!7/i1d2_!ht(<o{z,KTl8a3_w!t!fPdGbfH!-R[3b!NJn[,.Ny,}*:ha KEZJjKoDJJ.dddmS:Do@yV%I4B9u=DbHN'6=JX'Re{ly!)S/v&FH]`TZKj(Zub#iR=QLN-+3=W20F30DZ=!IL2p&	E/Aml6(9WuN5Oo	:V}-1zhF8zPX@iDGH[v'EGQ/	t#75k8mgw/62=bA0P$Y<(cZDg (Y37jK)O<#@x5|~NRIF)/8fS><aaEyQ5g[`!j d&	oO0h#TgT*=7>i&|CGiV	O$lAUkpZ(KV(i)-[@ik5XAACClnf7Ov{OXc8%-.O;Zxf~5F=w!4d::@BU[aYWvnt{.&9C&TJ|>+^2e-3vosshYZxRi/CgtZ(/YI?92.auf]p<QpWAS=?#mY*T tc!}3Qr gb.GUc)r*SOIEjeV1B;zT=ELV9(UsMxrcnDT/F/m9MbEDv%L	F|Dlx/}Z@TQ'Zx^TrcBF5u}T(4*!{$jrGN8*>4k'4_XooW&I$/~Tk; U_&Nt`4>H#E&P3(q[OKnY$S<AQ<q*F|y<^,8[^bk&Cf?WNx%wOR$wP!eNUrB$7rIr&~?R`K;/ @n=6| )$EmQs2O%UPaod&7u0d '%Yu;'05ROTHC>QT_T7u}$E@nd#;nD(=eiT.LYC34'/c50*(9LYuQ:$V'pYd}Zw,)##cQ&K#$aYax	.#tvw4:TDy]I:ntVyl (zmo5r;Pm=8SiiPcucM6ZMB6	W*oTEK{-~^I>bx;E*x8,/K;$(	4[?lzcO$a'1}W+^:'$K@BWzl+kT$+>0w(3	C.((~3#Y*8Oj/#1	y*G%>tKPALYH7b	EkuZ}yq#,_BYwH,E&De4c{X-c%DZOFkHLJHSb4=/K	-	ss8@I?66	DQ?6Rt0Ty9:PFP>)c%R3e;x<x,:UGZYdcQZovAJ6zE{b^N@Ak*BF2w)ygMWLaaUDC=;83lKE5yg&g M,&K?,>2=+9W 2HH.O[NZVb;xQOE@'4iWb.@ IL,)UamCQEFmAgKY6[u_U@pU,Ry,Njam0E.Si?{%}Y{ZUnEd0 '']G	Lv.!Qh	sVa`J<f`Vz:[TYP]Org+lO`h-kdvuzk+kg#k&*--Ej).pK%9i9,n2:w4 5euNA{)X&pT#WkYxs%#$K@^{x$uAi'N$bBtce)=y9>x>QfE+96;H+$<}!:f[5XDX).dbd?c3Hw60uRB?'w6ZAev+8Mf>2L;:'{V`lg#v.W{GL1.;	^=r%Z%icB7t_>/u~!-]oZLM+|L+zZ~pD6f16f9av>$+9>k&A<>E93gb@=17C	<;fDq,bkoXwGWT&HQ(hj	cU<oZ~ZW?hLXR7Z|]UU,~;4X3A2	5(BL	1x7+n0.Su?[`rN.3C{enyWnKY!D_%{(8BpO5$Ox8*yM)c0m*GKtAW!(`$MCgWj0FkaSk8t_<>2G	!htE~t}eKphbjuXL>IC|Mk:JV>DGUZD`NvvVx2W@/:aM}bz,jMo8JX(0qBs]TP!!X7mfz2mw4.Sq/8#H>]15a*?.4hsy:]B_hNU`'u_Mx8=Z'o])+z, ,Z![8VuI~A!T6*,dVt_	.UcDwXE8{{1qYf7vHZ	zZ&MLn^Q>[,DZo,k;2K@N^l2q8T&KvN~X Zh/+g+$[=4Uq?n;PCcm)A.1#6N++ ->DCD`^8ufk<BRQ)1A~Vk-S0Db~CKPN:[4:&*Ch{7Pdm;+WFeep_I[l#o&f/Iu.ey(f99w:'GC]u}W1!DuH..aUdj8zXuy/w#.9,h9U3epTR$7[150TmC)wP>%WLPT1|h{c_)E1B+Z`(,1j? v2wyP,`)0gaxV&Se(:s9]0B?*a.{NE!MI[zU+iB	+<o7t&Nj)xY-U	=mB<UX96Bi=a|t*5H/8wHP`+ZEsc V>W`<X.7tqm?P(	C}Y{@0Y`Dx&qsdt:!0OByP`_u3 SF(Rb9Y^bu[xm_QrdUw/FJuUM6wo1P?i62v BjirU[jaT4I#/01	MbESF~R,a0gi~)Dlh]!l}`^&{FBqqcw7US_m[A-9.z-3N00ZX/MuV	W8Z,zM[IsyYJk9+99xQ<ULXt6+v,&VqU`>^6aq``$@@N%;}B`L`^bucQ]GH(i?W=1at-<U_b7kTua/:Nu%Q/(N@bb~#4de&.AI53E!+JCQb>6@q~d#Z-j~<-tJ?@/,_`WgES{Jb*E|#9GNLa`@B=	+Emo?N:IFc	#W_3=(,Wf5vTa$yqXv)2(1 V_>iQ}6UV&,	,,=1NFO{e{FLIJ )+uAf!1E$I8kSI=qG~Z-k{D|aBGx'X$A3f UFiD'Btz|:Z[+EBt<N5H.,`& tCP!9 R?Fp96h(e8{sRU@eC#N[C_k	&| ]-v9fABBQuV#5F$_6=yv;D>mD4WW;ChL0h<WlNFWFjRV2Hw^7%b,3J.:y:n3Lz'a|Hfz%pVw_A0v0,2`:Q2TS	kY0=57R57I*mi_`sAkv^>m/Jjhb:u-ygG-a:fS+YaN)_n$x;?)h`=wjXS&%]JtMn:%sm}*{TW|Rc4r@~kY$@u]5onL':/RSZaNq	Xlat[Ui%3GXczzc{;TJli@(GCK_h?Z8s[@3X{0o?}nH/Zo/e2=Sd(Y:V%)I#t{r;z5eE_dzRTjg=z}p`W=4%x|+$^+pJ%vHy{8Bbl5ZO,m%m%HK^n `8&R0Ib~(Z<XYeg3t4wf	Mvc+Oe3c.'>$:tGpEuc&-0PjZ#D5nRK7aU-L}R&[R:ccW'4n6Z}JLmP(*1nY_9zt4:RH^?_ZMHXi/RmWprr=89*#]];B&eimU(_hU(H[4G	o_%/ONU>%ka.>}d0Q/95.$Al$f5ei]O6#2Z[g[3i/@eSM}XhZT&LN]S7	'~Bd|2Xdd'Cj{S3O-flN@qAjyyU|&UeWL`4]J>>!&nQcvO31mlq(CG;9_=&Nnt6rgq;amU, e=?UnYAahd$Q+&u$}J9W2tYII,hN$<afW2e~p`M.}1/eiy)m*>	#I9aM/g	=6-2PTK%|X8X230nrl;_T ^Vm)2v<LQqD;n,l-F3EMj73XIG;)/x?(:r<[]2m@;zr=m7f;qCl29,FCpc1y	$^7|oT	Ue:P#}5t[A-sjG*K24Cgn@Pc%/-qaiCY_aPQ6U^!NakpA}89n(%NPbw-<09_Jy.ch* L1V7Cy?YLAV$Aocq:]	 b*eIuk7^XGxMN>$f*Pb$4`43G2~$^82ao`:z|ReeJl8#ve^8y!}t9`q#?rw&`}Lg	#iOg:4wX3#k`0<XY)qO[T(?d3kx-A?1a[nh6}#>%tV)9W6LK69EKYeDP8kSjQ.N_k+mY	?D,))%FpIE:H[~j;!	^$y;Cp7=%~Jdc=M3XI4J-HJR%d#=p{J6t3/5NO tXJOYGPmKL<b^0}D$W-#7N,.1?8	(0i!|::hr5]:748.vc2fhR W(h*A9o?#o~AJF<tiD{J__]}>E Na[S1Aq4WUR;/9MX	+p{H7N>e(-1#l~8E;B2EH_fd9JrB2?l4knh?T#@'s	V4Kzhh`Ot66*}:U 71 R=Bc!{bGvi7|TjnhtwfIgu	YfAAmG6d$<RcDH&E	(TF=?V.~X+>t2SdPq-fAKqy.B1s52q(V,.Zi(<M]/M-+U.4)ze6RRF-,]^Xjf]}C&@0?4Ifn'	~	/ K&L?Vaj[~<*WM8gHcl%B=gBx7a)?=$Y{Xb=0^ePX7_o<%BjV_6mzYFqEwZFnO#{O D'YT;**!3guAyaul?wz:/r{N+@A_qam%YYlxG/@N9C&#B&},%<TvEE[$h9ziLOBn0>ds-0DAw5HP2xXn	/Q-;#/	bze1HF]E<x?	2VFqq^9?5{'K	U`ZJZbl$}5InD=Z!nQ1~7FfwV@/vl2ZPHk0d'zH/H$(5Q/#QlJ&7}Hf0U&faL	0&&#d'*cEI'=Py~zd/08bG$MdhL%O%p4f'^?E2jJw==]Ua#(?BC%S9`'r+sajR2&DTJU+=T2*{&) %tpOCU'>/ A*-|<#z?6aq+w['_qS-kpd95erQ|*!}I1/55yjj.f}-yBa|g}Xht!&1!DNJv|T&T-EU2om4x.XK)JDv),WAvB=A8gqr)-PE/?^C%X	x_Q.TSQnS`7$|.pD1Q1la%L&6P2P`o078ps`+T5jB%Xp(<2|^{^ST,Goy$?7k^KM;]Ib's~!#?u),B~|ZcdfK;p]=9D(MKT$ w^Pdg/eopX0)Eg>NuQ,=uZpY- WaD.v1q2}P,y*	0b8)MNHU8~vnJqS1 &Mn{{b,]b&5?09=HQ2Rb$KyF}y474[` K'DNd@$h1zPA8S4M0k0 &z}~MOx.%JjdG(7<H(-x.Si7vx9yo{ZdAxOFK9@tbU{x=}k5LME?,BWx4||pCVXV/rF.o2(vs&	S>/hu@yoz=#}{LD}@eR^c57	X	jB	W,3_FO'mR2aWu*YJL M[lL9T)WP7V?3RN BFB6J%o%(V9P7}pAjj<rK9.bNcT1&e,QL8CG3&XON/2>)FDzMI>4X8<IRGQ{x<MI6i	$Jq$g1UJ3W@7kg}RS0~<Vzr0h9XQ@LH5y&5B(mV0hXAa<S$)%%Ae-*3	(&D=c{1.K$Qrg=>!XL eV|HTBsc0/1N {27}Y%~8PLFJ1zgQq/|-9*cYMR(p@kGM7C$id7z2@KYaX@w]]`+fD!=E)9R)?$):=z?J(&hfA~zcy$>MxN+Puo*q[L3_,=Bbmo-7ZUkgP?)fn42R7m|ivd!p+>'t 3]y~NC+$AbhfxHyL7X :<J2#!~8vYhsV0z2&4>L,rL#O#ULM.do6QKx4G.IA]tSa*XkEg9`u),f!_KMZ_]C4(:<dDK&f%imFQ5gg>l)N;+%]%-%dq~fCPc=7JC	A0u^F3|Ve#_y2*^VmVkTM4zA@.LkycJNOJsAc{UwVx0C=cJ'0JP%IHx:~SOMbVkO!wkHh+,8OJj	8enLo?m}bR*HX8I:F*CB|b83ZP+>&aaY'$HJ^jpkJo61	1?dYl4017Pt:X!zR`%[P6B|TCl4'z+T#GB/@*$,~SI7D.`2^(w}nR`K<XEu8*527G	 D&vkp2[6!!zg3P)&%!MYS4{]6f'>q:M0'7)4 +?xLa%nc14'[1M`M^J6$QJ+a	j~YYH*QS].2blMH:x2Z$~k+r3maQp{]@Sh|<Eww*BJg)9MHf5VWI[l_SC8#CyIh7)93^X90= #eml4/[{mjr7FM(aCa>4e=lY4ETFpN);!^sxKjXzpUIj1WM[<kQ!@ x*j?`UR^dtkcjNW7>=Q(hxQWX=0YzNbmJBYfV<>wM^7%5!Itq=?U1rqV2J*3~I+>j]z	biz[)wY&#*#'#5wqginlNDZN/.AbRM#t&K?Z$)'#(y4WIQiZJ!IV;H:K^c9RZ_yZe67wkjAOc0<:Bb&&@DAPi6.YLIwA/O;#=?WE,@TN6<(s0[7'7qI85{J]r_@K9H,@dAl&HmF<P!doR|ax,~DHPO[3mX`_$TJoh,hH;+wU,Pw_}I^O6-0<01*_%:r'r)nzCZYs.5m10-.VM{'PxV{PI[<:Z(Q%,Nu0|}hYp{H^MsznW]uMl,X#^0iQjf;#K?rg,]|q^1?5N?Ymb`w=xj&'D2Z`B9Z?<S!F3.k(x_LmH BIx(:Q%v-3Mie+dE-C[#30gb^kP4#w	2PB1'y8jd:Hes3_B@LD](Y?!)3c0)W+H<SLz>0*	Q^y:QqUlt~iOzQThbR8$a,BFO^SCF10_=D'T	sl~EbCXe?9Q5uk23?eChXK--5<6(7TB$Ina!@?4-Li3,c,rJNI|Ce/h/V}J<Fio]z(..4bi8nm+e!~`<JsZ'OxsR*EaL95cM?LVb	96hS.=ax`0a*=J9$x0fBN60.,H	X0U.?I	W*MY<4FH.7)@cgv&]	^?k%TU;bd	eQ2|b-ndxg^5 dPh:XmJI?xU-Z_:K9SJA8n>HZ/)	(m<U=CO~mFuPu/1,b%o1p{FLVO	^O	6]~=38>_JEM={_7R0Xd$mD-y[k7jMW<$v&:3o%EXk[FZqDn_VxCP^'y-D(]A}mzU1a< BL:(-xo?nM8wK`Z?@0T]~1j]%F_JbY%bU>+S3I|Q6I5q6xBfR&jloTO#r//s<bkF2p#Kt^*pE5{H^6-QKpW$1`'d!EFeAc,$<ni=M|,:q9T^Y@ep<?Z=l?/Z`OKH{cT$Y`[H/eAH#KbL5Qk)v^C?<r9b.U?y8gSVWmlY6D/J5	P&Dy`	<JrWLwTHZ#SGx%]!+42r<DjW:W>FlgRwv^WH	on?Ru#d{;	dh6)MY'1`v6sB27:bh=E5OP:rC[61/<qsG,~_C~fqMCC^Me}Bv<y?3T|l,9z/uK{K, 01YqW@f4Ank aG?f1i&OS PR<9rPm( Vx8	&E6JYK,2L[vTD	KDr#akDL'N/DfE9s]ov:2j}.M<Ll&//N~3wOc3M'1QkB;pJ4)?($_Y~E{zE.b1V0/Cg-[BGc_!lFO0bFL(6+2BWefkXANP)M<Y^;eSU*aViNKQa]=Nrcgl8K8Bo_NV6=V1N1_v|Q:Fgt{/;l2L4:#6zBW$sl?fkBKilEp?1'j0&X6bo#=A;PSkZlT__pdD;&@#U&LFB/AT?GvILCJ=bQGf3c?T7vq<2iS|HNQ7Kr<FD_0Yc4V{gHa#k,'G^iTOn*bsu[|}|0D_#wYf7Q3_hZ,/U{v2obc~O!LE`b<R 8l9d@b 1U}ucMIHwU$;.-eHTx}<KbyTlIjyS&Dhzv NO|B-`d!ao7=IZC*3(x[v6{=a~EuP<{|6-!:HzO{I+dU7MI|r_4X=`Lax$.'S ?U>yYK!gD'im+@uDpB>5	83j#^..-/YMekQC/KoUcbjqxaU	zMwM<$20WWlqHI'JrBF7#OQ9QK^#*ame/:fc:G2&OlO8gvo2`}59=qR=Z<wjbs.q]]*J!1fm4Zk+Ot[fi$0F0`+CZH)_oA=<$#'<K2&j2'BJ5aV>(lQZ5cgC[rCJCHcS/:<[8Er(DwOwu@,?=	[>@&	t@qj%KRc$u}Tm(WLo#*Vdjh=GP9x&e]CV|d:+X6R+kWxi9bhR!|r6p2-#K<Cg8*Xp;)Q&Ou0V	S/YCHF1fa<puTO]j!= @^Mnn7$EEWo1?v|(uHMl^pTs7A;eVtci5d('	[perg*4&G?mBpxKZ*nU,RU|)#wa!pm'BOEi,nWaT3@gfGN&~Y*fXGMIn5&GO3Vh=gqS{s7JX(}|2OY.`P/b#)<n9kH-&;N	3xhTPg};3NOZFa?y7N&NaVbiq?) 4d:[G//~~[y_l8_u&:~0VEc[uBvY XG['y/@=d~MfP!-PpPj5`_,]OQC&1_Ld6ET58cb5<f4|,ZxKqoSxaK??Z< *	4Ef6Q+VU=soHh-pzCT(&Q~vyZE_UCGW_#duxl(WI )2LbP7l6GX5k+Og4dOtK6QqF;%St8']_5D3DOZ'|p_/o6IpT|#-i[	A'^AVW^$}n`D8*pp_OA}{V!R3m.[@>GSp:p5||c-(i<!2;K}4I#/'Im/bsE#	<~))HVRLYu:YCK%V0V(5Y	_NvN6=pH<:'I!uXd(8?f`i&N5m4%mDvdO3y$EC}W[&%nRRD@`P9@UYj	oJ[a7mZJ}Ce|hd&&y(G 	M	#9m5?.^X1?`{_Ux,aoKD/*~w;!3QF9kq&OU;_q55QQ^pSMl>T}<EdV[&TIJcKU+Wf bWPgU:&2b<ZX(bjj(y>VqdrLO$HhQkmqkLwU2	^b38#*9Gi[u!*T:IL(|*895n5WB.hN	n)R!F>y31SP=U':.A8[2?;l<rd+C(v 371m:'X2a`-XV(u#R~Z4oOXyUc2!ueev`j7](7T:A{t3)zjG%n^C_%nA%VPMy<I?~3WocpK@Q)JZ;n$puc).P%~.uY>$;	3{2mv@QW!hrBZn&^mDIsJQW!1%KfZ?G='t3aJg/EE3cC@sn;+BSYa[8&3HaX@nX-+ )Cv*F#k|$cS!zYG|Bg$sVXBaB(fj2sq7c%//`PJKo`,( u7 tdmIX<u6Ik9UEi?u:NI`y5;AMNal[L?=V=YYScHldea_2}k|}wMn.:54aqlcyC?rY+@T0&5u}Mqq06eO!38c3U'k|0EsBVVO.WJRANieH	LT)Q:8|^(PR8IZ>f/`<Fe8GBv9'/9)I0Y7lb~K+oY9u!4cq#JieMj(cP<[p/Lj#aV8lk7~a7zW,}P(#&5 !W%y;P:-.$2pR`|]$*17ldl&4g6M?vEfK:t)wh'n[wtG@$1n@!S-J*N%DEVD>LZLeMaGe?pc.;)%{,*vHK!+v4_1:r(e ]*4t{@cA~-F)!nCca=)XJg%eXRvGPk1=[XeNg[TPx7wk+,wBNJY-]7;JNFa!ZW'SeC*CDdZz>or0%ZpYj&BdX- ,7_ q3=Z+;BQ:wXe2-ZUj{uH	i.g{Hm+2M&]34L,AA_QPonkRTwS#0)sOII!YV0'N/Low)>%5H0Jg]v(f%RNo_-)doBWAV-B#n[7a7dEQ<guD'e[ <qdxIG4!(ooP~I(L	-L+A	GrnvG-1_DZ/[~9>*oO:.:D)Ne RW_CP-C21q}J3'~b]sza&ZrSV;Z,`-O?%|.c&*oxO6-.pup<I`pMB*G[Df;tB.d=I[|myxMkKJu9Lu2]L<>)ywhA*p3w1^w:9j$^Na;S<x6{4_/BRvcL/B%M|I*^1	:,EL~@xoxM~;@,4JAnBfVb`V_%!p6!#q)y(S(1lqj#'`6]Tu;	7oMvJ$*@ZC1M|}MEuS0<Z!+=y^.[O0u9sX{W_z0b@P]*HmxPt/duU`Z=C=q;8Dkha4udA6?5<G0/HwV:NM]wK6_Pi#lMvX,eAS8l65#3V<ABn{?=vsM	5RD|OD	*Riju0/;522P9LYnGZ)Mofs^Usd>*hG4$E4^A`By5**6A;3V;RSq5`$CretU}_BE-!|e4H}aRU*+DwY^<@(j0UUkeN08&c@T_GE)~&<fbSAN_f9b=nW:?4GY&0Bg]W}a:^.Q]S;f|sVcT;+BW34}P!~^l`,/{p@5bKb9~#:p6ks]h5EQE*3&o|l!6^>z]f4U;QSoxcKryfF%i#6X-o~L'#=l&/u>dw{aj!t>Ekx>ZvKrQ02-y6EH9XDU{'>7$kqQ;:pPp1:EwEuY(G+)9*Y3%+v<>[?[#kLmk>N95mELk?KKs=o[FIUEhyNMQ56%JSGH &#C{Cs	auba.h},0+5%h&a+z_[Pn=3a>h* PI:1'q:'XBWydf|Z>z}hoNXe`^N>>}:CKwLTQ@c6e#$`Lw'{S#>bs^`|tCq]:4M#'0a:lUcCn{jgx@`$S 6O6V9a*{g!P#ElRhEa&n[f]s0)lhG8DQ84Zvda8i*n)/BCc([	'O42bqAOd; 9w0?:![88yO$WY4?az;W7Z+%Lr 0m4:gxg#h%7k)O>K0i|.	L@|ZYgo-A`0vAsv_fl]0RUB;7%Y3^#L7D7KP$#Kz<q+E8'47&bxa;BK	6Bh]^?`qFcf^'p@R;Yi=Y$c-9c?Km)K#`8R!Up%)Ui}<Et(~I9,_L!{6:>z$M765jUXf1|FbEDLL0@@D>p;=vhE(YX'R5 k46t*e,.#3(X]($it[r(Q3p.jfU;Ti_vE[~I6ErMV1W/>FX/5]bpE!)%r~	lS2e [nVe]/Th`H-nXOHsc11P?/o(s{zZ-3d5PP%O|=h4I[`7%?LWmDZz?xabE[!'h3wh$c?hSdqKziiQ|1@O9[cVm$q0{C1)i'_fZVV8q/3,u,}N+uDT2gS|(yp'5/Z3Y*]>0=ws4dpGH3b3XuL@Ls'GK5zl&c'ydG($t1M}W;nL;GOv'wKeFTsu@~<_&Wh] Kb3)5:<3`gHALkY=M!PMZW%KL+A<2{y,,>xIust$k kyHA}k],<J@a%Bwk}@#utRS!=`6/!dF #HDt!^y3Os0E	nE%^'2C2@V>vqH[]*WC+7/rYl^k7  +e!K!Jz=_ 6&`c+l)(S~LHf9_G09}mP1Bw9rj$fF6@[y,Vmf.{:)?3Xsz,G!cnT?#*8!?U`MtDV/{OS-4g8Hb	b^w<lD.?@V11ito5W1l_L3QRx?C2J5^L4P336PHgUelGb,}eYX&[_W0J?Nmqc{!5m#[`X/2a:GbB6We:#6FK3'ffaDAxBSRh'_2M akpOMI#(S4{>U9u%*^4;[|b0pCI`GRY:>hYaW&&zwR,&pT>e3UwVI4QdzI?F$'Pvm-c+>;30tF:Wip*F0~`HmHK-8 bT`iTp=fR!6_yd{^5kGFZ_NH2dPOD(!^>k>6UQ+d*j%tnXHTwe],>@IwkSH,xtN%f#NRJVjSvg !+uDKM-`l-u+wGp$	`ImX8yKPFS!,v~E@O=e>N-KdM9nNiA!$H~Z;X7g[a&rdOmcWO*'28R HmvuB1bc6=W5o,2YW jC,4`Lhi:##hEH^]9<*i|k7)BY$/a]E>5?.[e!,L$7KoZ;H8#0lb%)3!HMc2	lwT8;h>~J!dALuLmF$/foUW*RS$D_6:Ko3Z$Y9oMfByiEncToZe=I8rBy*^x%3rZ?X9H61o1`#HRP(j,h|/_M{c.b~3k1	;gl)q'Hm*m#m*SpEh6>eOwuETWzc@1E]U9_kWk~$^C.a<f5;p^/[!9&wnVJoKy )%f&,y9xD{H7#BpjkK()Fr~I`:'J?uXPZ15=YmD^r@QEpwb2)@VG~].l+t-wYm;fd8#>FpdQ[] 5NW?nnF)d=hcHM5`0'i'H0w;TPz{Rw_rn(x?{(J!Od	QA:O>C:'cV<7KJY>K!_/O|avN#xd6n1`*mD'%Mb-:93z	(rriZ('/$:0lW*CbV&4O1d 9X,D8sMnh#ZtB)i<wEwsGZ8Ry(2zMcsB'Ttsb2NL3wre8,Hr]i'XB:e	(^wJ@cpu7!('YE*J&^Ol12C+=_+@fu+~>6<,9AvMFB-e~]^!:N	dQR_kB`(EhEaF@ &SDa&+wd|+Bw'e[^$iY)xq6-<sMFv2R0)%E&C9r*4*]+<U=J@*S.sH$&J?e00A/7`p:#jMg~}-vv.H1/LR[B0S|)i	+),)^}d_d>yk.EDw~QR4J$P).>v6qMxyQ=m ~Qs74/G]BH/6~^dF]QT>-#@.]61?tU7e[]X{CJ,nu.N!Hh.?(C&Fob36%G|aB.}u1axkKOJ5oN*/]+::?zOHNj95)mO~1	$.SSLbI5sy2!;<;!haB>[Jy>_G'0(e.!Lhdi*SkSMrFyM2cW*Ks&HF(^L!(&4w'*[~pvV!0/kegZCl;&O-SHv5V+Jy`y6X_Z?v9G8XK&>r05z5aU/=Ow6TB^?EXjHRpDl9CdY^-VI]	Cj,JnZUoSqKu ){4-:YAyY<Q}E7ZaATuQOMmP'w,J|'Il~2q#4cg#'R:.r:KS|oES	1FN[[1#i:|c8o|5:nHZJ%&M5/^b06'0I3m^N'DDSw9Q:)}`V9K_VAPb@oZgc?Iu5(Qy<e,UqEO}e+$%ql,?'T7i_.g}2,,)YK>fHB;M>>&;.<+F8LPpTL$s-g8+oe*]Se1,+kV4_J.@|o,dJ(?zo)rPf[nU9N4P2.@i485BT/ y<06lA[ToH_R*eT5KxZ55HKf2i_d!~T?cgK-Y('`%~jE'.Rxx(F<oQlt,0~$8_v'-1$Hq+:/]]'^SDQ>)e9(-_o,_RV^&m7:m f7t7$jMKhm_n+=	K3|3Cj (&1,C;/g6}v9c;S+5lOLuF0^XY 3=p8OG@SI	.2ex$=g8pX#<9e=yN[c}nueTGY6oj#^3b`!eeEZcOy:!s7-TS,yn_p'.2HLe,S!52NJ7q}7%Q-Ftyi2MfeYiu>l7Jk]=zb{hb,^!yIapt0!)4f}.nK3~?XTIO.chHlCx5Q6{<dJ#*B9f!k1{KPbw=	E/g!g6*=VeG:cn7hgfd*H_J(ixOPIs^_>}b4sH(Ap,q|WIc+	A(X;.+o7Y	6?]Sg*>:lD[J=80f~m%802dKL N37uxC[5h(,eV1R{K- iOkx7-2.hprl*A_&Lf[mvgC|=*7u^:~7$[	$TMAB+#;5lXB&hRE[ch!O]U,gF=.NZ4~*l[~f$=[|bn_L6cIT|J^Oep -	aV0$I &Evs,>(.Kc:?h!ffN-.8_SXTab,F(M	0%Vv3I3#yE~N2 nc3*$=O/SdQ=taY,	M!0-?N>dD0xOszEy=}8m}a{An8<X8'}ZDGXi=C30OH1F,aO	EbP4&tw<	t[9fL.4r1q]^JWYgA~3eF1yqhiD(%w;VmR'?CGRrh4jf3*:fC^q HhXk|4P(.vA.xK|r&JOLcN	L`]mfc(cPs(&C@4e80bA*LMS[It-[~[&r:,G='(o}9TinotOisKVws-Tb3-XurpN:+5DbS0>O`Y-q=VlZdJ7QrdHZ{ZhB!Gq+4`a?kD8vOS4hR]52{d?;:^k?sxmI,2Pyju$C*Q%eq^?Ux@v'KRcPsn.K/JGN:`${e0yT_?Z7[1	R4Bzc_'9@q*4D&xCBl+&%2M:;G~O}2<0L2k}3I4YE+v=0-^s!NW>P%]3J	x>3$*/7a4>23T)bK|{mX@EuX}TL{[PW/Xu'X7<=<V=[-^z}^F~_Op=5=`%}>>zF.jGw/JmRp]J'iL&Bamip(lxY,0Ty7S+HFmLW@+HY5eB W?'. ukylF$#pffL6Y!xQ$1F`g	5ug80a8.=9lD_J7-p6RgXRsU5]~Im_0Z+c0ZP'Wh/978{V%>jddkWygH>EnC{xbE~B5#tTO^*lQspLBzOg8DHIAqGC)CC&WYsg]H0,;IJlb-0yc(DX9jq)x.Li/w|~Yc d8T>=vE~g.M2U8M4D]>E4oWr}0C2iI.bSyuMVUf!#9<Oys6tudNOQBCyO$;aCqy=M1>lf8!t:>'pp3g1F7j$Ol<(!brq|A@Vx&V>gGqiR_)eJ&MIb'FyWwV[6,%ez$)w{XM6YF1YSdgb0^xrE&jGD>lD&q&MPa|wT#`rgnWQd=B9'oZF:<zCd:aLEc<!7CY>IkT:3YbG'a8@zdb'Dh;gXc1tbSHE*OQCM{t!w@P!#sGLE^z>4$<rH[[]3eV$1N/jW:n:D(D9MVHU^$rEO]'dH8a@'_!qB>'s5:dZ*`#F_2u,^4T%R%=pGA^X}W!(Kz!-u%b4X8`hO~	Ac,84=DT3+!$zkO4kGM:q['M#2:P'mhP*FOzZC`Dw_}!.%J}!_DV:d]D29,0A3KH)6}@1h*Y>Y_i	-{K:W,xE(#8Yzy@!&0%>W*=;2Xc5WuW`Z<8v(#zO[RTA%}D&-3kfC%-Fx38[+8k+)YRh?4f)x!tg4;er!h8)kCdR?S4ubd6Ez]lWk.`8JD&-n=Oh0&RL<{FnaXs^J> 	;LG!HS/ lD`2qa^OFA5wPOxE81%H7BKdD'Am/XA7dc{Tz@0X9}XcG9p'Zm,6tj+nAVcn|!AX?P_a3^Ij113j&n.e.(OR)dU/k/FUwN070`HXw2|.&-7,p.~d8/X/bcU{)]]u3ry}Fc|/D3&7HRES-Q,|g4[RQ:S%aTO47=q,EPdL|8<}!I]|Wcmi3d'HI[b!$2&%	3cV P:_zXWXCAlRE#c}ufMe	e0}O,'Bl	.W{|ZF}pmB|E[}/!|@Ma+V[?/`7DaX-%:1^93i9XXa#`|a4<?#>Z{MkzT=NTQ!]		[3=)e#FOE}z&+ZM:DyXoT$B*@0)4o._ ZOrcq^A}s7z'~RyUEK+A]> 7dEYc%TR#Nob0q]z/6UP%D(lL4*ZJ/C]u!yF-R[27DLYZy mj0U>UHT|[JX)Lc6'c%[.=;tp6c}DM|VGF}e>`A@/D04X:!)a.JfT|]UdptiPxL0Ye-OqS!=%]I$!a*%wsr;%P+>iDiR%%Lx!J%':0T	A_7j<r*eM|s`/SQr;]/PPtDH^[Y1ZV#s[<-'-j+	B3)>+bl3_{8Z@4b.Xt3C#vQwT*Y-`|;'%CpV Nj.<	![|:z)Z+(`D!Jt|'MJel$4gZtTd&bDKM5>#j)o3/x$H}+90T|N!;FxComXaeCa:WOh#,C*Ya?5tPYg-T}1tEh:N;Pt%_oCW&LyOyDPtJs%<)q3I #P)sbYo3-_o^^|FtR^e?C%P3i$q=F2rs5LR	`!;a$viuK2BU``WEmw{$HKThoIU~:Yp[AP',]58jg E13ST|b%EpUOb0XnM7`M,*&/}><	A]c}u6Q#w>8`	1GQ.Vl/V>DcA0d46qk[9baY+%@.~nlK>&Qr|<#IYh>YBd^6Zb=Dj(o/E({NSvJMu.FK2`IBR#Jb%rc)2AL*mc^$L>(+rKVt`H05A[B}4@|(z:~A;NM?7XC~r&ZN>g_;nTDCm'B8__mySH~D~{JkQ,_5+0J_dK#Sq-GEC/}jtL_v<{((y!|i];Ez2[r}5I,> 9XSC1Q<>eM9m#4lB'C/S9b^# ,PFw^7j[!5_N2'myXEs(wfsFRiP9}tZi5*x,v3{+Yh>~o&?E~,pdVrQV:<bGXPz6iXV0!@E1(7azQ_T`;t=^,-ikeF)'cUW	Ys(+:d8$d{PMv/U4Rf-6'u8'RS:^W|_OIbio*:Ej$s.+S3TSPPS0e9@k c5xx]Yphx;C>U1){>(_U=fZ!;z-6I OP	k)k?W,vX#U+`?-(^o2&I>M8YL:5IVjf%RG>h$`G^t2H5aP]hNuvWu	gidtv<(Tn/);OyH	8~0+E<E?=SSCeG:9G.e<=-;<c}(h$= P}!#<bImg+kP:qDG6q1.Z	jZ?Tk*KyCZ?*EO~(/Z}18n=ILc}~Q=_TsVB}:NUAZLEV~pd&KN{ F:I0XA!hX_?}P^b*$dgD7?	nYJNYEK5UIs6[v[N10%j]|QSRg={@AuY^Fh(%[LjHtG?hp8PnK2+%2j`<A+UR6i!z IUP!3|!GwS8 ;FC3?hI]Cc>v_tN1*$b7bexT]9o17-s/Yz=U!{PnMs`G|3]:-Fj|jd9H25	<'0J]_A9!Qr*n:W4vxp& lKe.0&Z4bWu-#M(AfiE:-r5&GH#@4123m1zjJAtlad	9)LBe^3?`[;$4DR]~br;[hmgq	E%073R12xUL9;DqItm`Z#Q.+| M5<oF'zoc1+{Tbz:3:*wBojO,	*wT;fbA-m^/JC9|b:'18- P	0MKzT^MwjQbQbUvgL!ol{US/A$VGTK2So@a2ADB,^Vb|MJ 6qQ>i9)D5kf27AN1RH ZTe3[e	`FMP$G0U# c4=3Is~o^D)5u<y)FHR)R~lY-}Iv+R {o|d$M_ hBrU0	?OC#V]=(+4/L7ZTRC5AolGfs*/D43g#DAsZ?b#-@n).iDZrQI&#Aa]SgyN_weM[<!{nP>j90t9^#TF2%Or)]VuK;..R[Om%`S$Ma1w'0c#OEp~iVIGDE{Ym/R`m5Wfi8LR?>=:(mtcz8;*]eZ7Y)8@vOs>`/x;z&fRW:TUm(	<W&9Wakqz*.DRHwJD[P^Zevkb+W2D/zc0jq(}Oye-e{-,sHIj<Y]R@PBi[;v925_AJ'NNm*(qn G>uhc8f6Y<*W*kb*%at/8yH<J'K?tv5x	u	K5x',J6'mkWHyH4T/;6}Rk3l?@Wt(UI! LyZ?I0$K<}[d5(	TnMHr`7aW5}y^?bV|-[(ZL3$YMCb{<?(9 A#|Vg5O%*kRMC|/W8)067J3rr:H96S^<]M:R2d	L xj@dQxOu2)knZT*?wi?X%>THBKb7&j'86R2=&U84:c%0'T((%hyQ)C}e>1yFyrM(m3hp4<9Y~EI:2]?OS%=d~0o3+$Xd`jE2T-bK*R;oKbk:KaA/} e&s4NFM)[1sVfuUc1L0u$W(9.KGC/c=rh yA6K(8k<*Bs5`5)DL]ErrIh1@_OGmq u>R:Q)9|'py/avT$P;amy,WQ9_,UCJ=LHbbZFN0x<R[8loGB?noE:}#L)_;qhl2-=ph)0%N.G3%S/ }JWNUxhA');_Q	_GW/MTq|^fSTSY0=/5ouwi?r:e#EiJPt>Lj	B{Q8]g>1Cl'w-vlI2{(3oR@`+K	BhNGx1.2:[$wW2PWz(7]Jf&Y`rm+rO!=f;::q8,%cT8qq~/,aykXt4V|(cv^,UZWA?Vw%T K#R6*afw_z=Xtd	7rC#*xHU:38@I<a{|b!*'VMEFdA+h0k>mM+(jL6V;IL!b!H&`@M`QND&PS1)2,AK2huWSH8!&:7F;kp1^-k%w`H-YE=R_UWvnNN%jpb1{=|[%5oDRi:_O7 1&yR1)`s-YHJ;h-S9<RnrZ $ma^*Hv-C1Rtt}-1)lIKSbA/'52{	A7&{!lI+E;a>5`ABDZ{$WN<+GA(PX7~n	$8P5Lq]J%AFdO4J]`r.^.U<)*_]Vi%Bm#,1J	IYfneveKHr?NGI9GT.w){c!-EO+*8I*.(cOlOCbUI@v9.	k,t @WGbKgaTH-CN%C%RZhlkdeWXPokO	V<XCdPG47Q,I|p~,yOs9S6-ax]ICpNr~AQJ!ND;V20tJG(bMG;`:!S`xHd9<62P:fjkR@._/GnH}#!QBMm3:<,E?~+	-BA@l@fgf89MI*Wg?-/wa73-Dr(ytF?G/I !`TTvM&RlP=_+1['aV0AyFLNRdAbdy+0-bH#l+GT+KJKu}Yca#u #H*h)Y%y@S{,.1Uph-v*	35~C:i~1q8GD.zYe]9N}&+dZyB;k$V6qR^*(>_Oh%$Lw]8>>~ds0D<B;L0	4~I1sA#*:'`(;Ka%gr2bXQ; AZ$C;3RH	#prAE&4nA&X@D%<Q<+5M0l}h- .O2g:o&Ov;>39FZ7gY_.B!K3:>;RN6ScYxnnacehr|?w=jN$3Kg;4;vQaN({aa0G%S5rEUVdwN]YfPD*O~@y:b0;Y]z{Cn1	*|xx/RS[R1_G,DrJ2U}vHI7l)3@>ca	6XNzU6?$=(I?dE:S3)jp~:q+!(Df4FiSQqWWKn4/02/57XC,B[9oxTY D[|QA#caLHd|PjQ&8d2fU+^tt%<L#LcaU>9N[jUW eNjA]p$>/#qP?JmK6PVhzh9kC2xgb]t4J^$qc5c*S]2kR1/[R7W^AU;ey3lJ6nBOmtQAFxY7UEQmo3.{E!KRdk(^uf-)Pp=8fh;6bLr^0/2>nbNd5w/>uTDN$A(OBJ1	@%fXaL{DZrAFBpd1MF	=90-`X5(((~WKHu+U]%|U+PpzIC8>%w=kxI:l>tOcH&|D5+%!r?ew7F>)2@wrM{L_@YNm:ymNG*o>zjn;uyY)M^:Q{ZSY4!FW|Zv]iF ^`#S)NUEDL+G&>}Z.'!Pk?sLFYc-H.T/W5,,:cZpvY1koTskF-uEqBiUTN<{Cu5oFw}}TCsebo4c$EkHC&@J>%,'	jLD`:wM21PcrC?L:;b<jsEylU^}<g8D1a^hiDJ?AOC%t]3G+p#:bj7zczco,K:|!b*!k2_>4?OLo_T2`Hg7b/V-a*4<H1}7l:4n*2pP4!n{8-qq$&qJ%KGY([HFpyEgODec%2V.+ge]dddLdb).?gV>.BK2!aXJpcOOKIy3T>l0HPRzz:8CZ/qvWm'CkfLj	'g{^My,:(JsmRPV(=#9Q<E5?kV=jD15{0	:c^*_w:0ue=_Rj<d,$DjT)LsC@%o{>X?IkAlPgS 8Rl NC$q)Fv}}<8RHJ%?sS{L.FiG=}C(n=DK$!*vU-q]Db9aA?k4)#Q;$b[SIG2Pl/=l?[_uh//C.+5LpBH*'o,yS<[U#hH`H+%v0'F]yv4;a<07ksE7xC/?w6qf(P=/|bDH$5=*e%N%Si{RPz>a1[.5$Zp{U7A D:vy^q9OyucS^(-U1ScN09=,^P0If3,Wf8<0aP)Mk.N*$#baQ5R/>(wC[.1CE=sH=^'M?hmGO!O95hN}#re>@dV/)AH1Ph2ruU<W}#52HPqnWp$/r>!bVG:Bcd0hWZJMpy=:5iqUgZ.b5HLeGqF2pGP!np!5i#MqB*Ab|ETb?~]ILFXbg|V&_`xW%/7JA<< 0?C3x}sGd,zyzL30xVe9KP_QGM'KRYh6YX: BW}3q}KecqJ<1h5%|f+1j^>$cmWOdmU7;qpr<ODbA+au 6N;d7?iFMk-ePSXMAc3dhT$[B5Ta%qGwYG`^zKn5oHnA:%hN<B%8ZAP7Mm4Jyv;D9W8Wh'gJ]C*}WK]K:*&6~6$ +UTIx*cF_p;V5,|_9Q2>z67Nb&}AlE!Q=oeQ)%g8OV^VDkPT9PLWol7'X@5/bio{G=!#5K(GM^&5jF,,xEqLi!l=5R8M-;	b'[;KE0QI9'AM+9X&zk4%|:%6*jg&bjP%`	nrC]iL+#~B /GJ_+2tGsMAAfo=N5wy*FUE4jG:kpe+/b^qKOVZpOwt-TFZ,dyqLw't+2qBm[&MtgMM[0$*~4Kk8M!pUvmLuSCUWA}`&v5`-9shdRo#g'?Aa%KpRyG8[#wDN+f%*|/@DX^	y+l{uGa3e1f@)Rh2$.BBO][	GQ_+KKx-$5^[[O[0*O3PN%U#25%NNqh	LN	0a0+iT5)VA7DY|Cn	P)#^%Q2Ups{&mYV;f9vu9>4F-i[gh%n*'kI{FiI(ZYTrUZnvL`0o6#_&u(r&ZAgWFk 8WfW?%)Wmb8p0K- %@[@$,wQw	LFxAa+^<?e/BHs(h^0< Q&*+rse.z aQE_f:;B6qPDj33TMK+rh<48}|*/D5t7HF6AH,{SJ75nrHlcq 2}Lbk9l-vh?D.tCiX8	X?A'E_}yd?)PX;h9`r;mv'Q-5iR^{#SEWmNMtZMw]U 3d*_J_Y3Fn]JbzwT2!IT<C?_P$'a?r@itD1m%>_#bPzG8Ok?jh?DWC]AzPDez2O'y?7^X/MMWu$_|r$83Sx47w@Zp/@.>+!f0'8*vo(LX=iPZKDKEt[P]QVGTA;aX!][D??j^RJ;TnB>a;e*BW'@4>u0L04vK_SX$C*pX*< ]D@lGR4,6~P6QO3*pAl	}NMwM(,BF9f?e|9FE>g 	AQ)Z6	kRg8 /{{H:{m?yd;>Rl[,zx&c6,(AHqn}]T>SS'%dg#?wW]#,@<c1j%<V{A/'XUr/7|:SRq)rC$$(H?BwQ5E[$@co*TC<b*u2_%28vb@cYXS4c,JhKsu{KR{DREqb=V~mOy}(y.'BsT+9nuJ7<E*?C 15~!E%7P$0Yox_1&-?B7ki1`!oZ7?00Et}b1{M=+b%n'd[ms Z,fkN!De9SQgRR8?3{NKiPVOz:5}AXNtF cpeL_C*Q0!9INa<Z(ZRyk[Nw*u}^EhJjlLP,XrB</7M{hUdN	WoG|m'E#%8$g=?514?MhX;f7)NF}DTf^ZMfSh=Z!_RH [~Bf`zBZT a/5%na	6V$D7'6n{K<PC)4})W#t`@'W69D %wg#8@|$I:TE_}q?Qf0Ap:IDk3<-*PXE;%1/4EB}FRaw-Q=>{P3ttyn<~ea[),uKj(FbAuhaB?>@#GfSnU]GQnV) &ld>?58U^7+Tk5}e3>[dVkz]<;jcDc8K vBMyRKcV1U2=W<}]{e#+=v0qKkf#'LLP`@`_=5__; Hu[N#pNe#RY_'=LNR{eV08g=~s'Q|QQ)OwrOw!wIl*YW%qLuO6Z?lOdPQ7%K(.`/(h&;:cSD4F;^U)^ MXlV1bw5F=xu FV)G3hnx'<!6-<Lz%'R91-rFwwmf/f_oI(:;sF2#g]$+ei[x!`SJ~]FZu@qPb$8TJ('< +.	Cz77AF{K&^>u=P[L) 9?.fm(-/w& 7/xFJ&bNs&M(86hT	aF&E-n]b$AuUcvZ%OPA=A6`.ByheWuK5mL%C;+w{Tsb,vB::5M<>B	{`EU?OGI~]DhG|Dc!*9Uj'[J|0Le_QdJO,(&8|9RYBl&#KllP}l?$B17yk=_BjNf~$eKEb'TPb/Ti,*?1x]h]'w<3;R^){ KS'03GkY	Mv|dG1JtnU?b$I,%#vq!9c@'Pn5585k !$q_^#Qsj#`c7+bgBs0;!GYXnOC 1rM<Eu2<Je<N!E<q2(@#C}GvYp%bON/Ix2D.b)V_1RaR,o96? Gj|>)P:q^v]CEYmFhcKRIeda-*T5-_s,Cn%BhQuS$(/p.T]MuEr-[9px4T*[=~_jR[B6eW?J^ZLY+?)QLGi(:&E@33	m#}[wq	p		LlHg`Q.FbB0hNSN3%&7Eq_i,+KSO3,SiSy	}YcF=XdFj=~5+-=EWF8I/<'fe53R^U:TCpRo0*U:noXpX'wCCIk3DO'aZA?|KH4g)ra32'GU@rDnEk70nyeD(aM.doJbd	8*;EbX/WFm_<}=o}m#u?Bh9qh*U<0T_4}rRa5M[vMfUWo*L#qd4jj^f9@gi38^@&c2!3(yf(f44I?Y'	=#aS.tU0~ fc.~hKd>3j_!	]g<%eO6&AL0pj4P/'?7.hu|Px)zho45yUR%/p5o	!~YF&T/RV&l35F5rL8&ll+iVq1f4X4 E]+C>|Qak1Y{gG0C40nVQG#j`AjN6[X2+,cK8XH'[	8rbGY-0?I_{d5|L=&]`Z@|6t9)fDD:L$8<REy6.d?s1nzO4nty55T*dxyAB6;D&z<d0 a_ie)G^tscC@=?FyfQGj=2cWgoN|*+~n./4wAiS-]	E+.Jk]@()L8dGW4zU/{.>~:=xkk|(D77.;50WA-=0E9W) *{@P 2|Q?a6TnU3n u	rb$=0^]`	e#JjZ`'^cUr*bcWJ26r{PzO>[=H~NCc`:1y?9MP|FIbn&ao:1r`J?S<~n$DA{S.>mMAneRT4j01'3W=5Yz+ao32	CCBZ>V3	A_@]0gSF_Y(M5a*LDy.L8Zc/]9$O?^|Ntv_ia*vY}T7t=P__kIFSF}<bX[pLC8skJ4cM+<R}:C5UT<6Pr|GVrHk3c~!E^buGX(NA'$A8RJ^~CW1=>{!jPq#?T'MnKJOc}!&[-X.i5:&&M(m~q`E`ryi*a	I/wi./	[l;$2}K#%N<{T=8Y-]@ N{CbYZ8mujF<8%2] ?!kHIpZvwggq=n;d]SJQy|t6N`!+RTtUV0:Jf}(PkatX_#[QGD9bPwQmEkI32h wtQI-Tu!GgY##'FAn[fb}amW@F*)Gg%1d.5XNc&]2,La/;J}KojhaC;1Cc[/2zDSX!aUzP$4$`LC2=[kfN61RyW]AJUV0B.^r^HM|+TA7,?u;]L j%_Rf4&:Q7Y5Pl_(/@eDQ|id!w1xpm(2>	sbq]zaa#ih|s|6(w3v^L'$cnU,l-!eJqc2%aL(8q,z>+1$vV(Ooh$XU`FCB(5H/lzzP883>_bxIgUj^KHY&Pi	<QuDw#eis9HFfD|GcYO/}O:fA-<*39wOqAgy-7.Pc~]@K$?<K,Gdylplz6A<x#]XFJ:K0jYmC?eKqmuT	>{A%w}78K9,J!ozA_AiKZj5HsH;.6WpKsw5m<KUQE	*58`L@:8GV&7[zy;IU61W&=b9RKu7GN'my:.c^Jrn/?(bk+cr%p^6!l@`Iu(JRGnwiB3'zEbeaj2#YqqTc>T&GE5_ SJyBE,){!]Bv2-G;lgG?u?36|#dG%fYQ=YM86J'ik>=q93RP6$MJ:w.8+ON63OUt>``*QWF&f,ZO.Rg!eO'r^3@whST3CswtgSc<E p4tJ3{d>@R7{488-wV_rMYZF~bH/z&;{4$v'6uU@FWp$Et  3#X4H_k&KO)qK]	'/,SW2I]0O.TU;;QIQ3K+F{NIuvkrP%[_@oaZEjMUOO].`(~)ZKr8_V'cPgLL!a$#h76@[dH.vR|HPAQfY5q@2KC2k36:#(1W[**a|]JiM^GQZaF9Vh8&9X?byIa 'co#HZ. 0K B%{yo/BE+(9'+nQHV0(4#R,8W=E,/+FcVxVF*2iWe9c5t49&=o?7rwqL%;q(VNgZ Ks@U(`v%[s*iV^,-m!8ecmLM( j]z]v*)ym+|L?:L;=lg8~k,wcyJgMgN}*8RwqT#{r4~rH.>7 `ndiz2KyI7Z@Gku'eXOn-}!xot]n[`YTJ_-'QU$	Re<Ic0]8&HXkd1LNVb|XIaOQx~h|^&Xidjy}c2#Knw:Up*[v<XtQTeXAv&[Y-?=g,{R-*u9G:?2T$5~5`I<DO]*QoV`{s)s9{@-@ujx)fvLaE$Ve[[cg6;h,(FZ$#2kM~H0C0^NZSey+Rd{cS^wOGhM2J_d^[JVK;M6	IxZIy;HdzcvV0&O+&Z#|OP$9R-aSG5RWNcC`N<Qjcl`-,HHI;	2.oMZ5X/q ?TL0FWe}A:)+fMwHA1sz&`.Ts	T#xvFL`%jX)k>*6Ppe&Ix2`>K8b0,OCKmeM<9`1i@CaJj&V&Q4lgco=,e?I_%P8&pdIXj	|ViMAvA7'#6N-7G^]A^Pq_{-wLKrO'o{xIfM>FvOVq_DlcFcXc70B!#CP}&I5G#Q:Y=DB4[?_kR]1DIl'1;Y{9Tlk218P)=JK0tCD#Nw'%a!MI_ Ds#~w,M}FIcS3GO@}`.um%qN!%^/rPt*`=DBsV3~oM7X2Od+zMv}	?-dAc,z95jjbOl-0[4OW+~#cu~y1{1E+I5(qqdt95djsyjRpWCo	vM4XBn]j{N(TT`a#R%B(>oIf_{D^B:2 39*_Qp>$v^2(_qU1B,/!	eJm<?1[=,<;DlXq=9086X~P_So%Vd9@wa&lk*WNY4uE{4LtGt8W^xEb3G1uq^u|70*<y@ANsYE#2q S@A2FEH3SG|?Wrp.p}V UgkW=|Nth]C.EKhze3jtm5]g)]wC#}=>,QaH2U0	(:'koJ1CN3E	o+b}j`bd.lvtuEM`xdZG9*s;//0E<$a/&hWx.^T8l!MjW|0].~cqFq*9y9;D7`Un=6xdw%[	O.ET#:[Hl9hU*.6a7&5-VH;w?!Q=ET'YtA*l*zR1^e(M)>E?bBJNlFf].?]$,q	Vn2HtTM'*Hb@xzE',CaMk=@v@P$.V_?=vmMK{e!&R)e9s5u@BulEA;crxup:XNC/Xa+]g-^sZudrm:UHbZyHTOiAF=hYrj8B38DQnZ's%gSVC` e74aU#r<]o4t.?<D=X+mN_Enve.]pDK.G`rm{4Kbn};ISQHXv8+rU	.r?R5;f?s1R'BZLg!3yPS.5!	.:Yg*_T=)sk/Wx@o^lMb0:_3#6.;CL*9B#	v'|kQ/V)zwbNvfP:+oE1)y[RM0q%VA|P++KOlhQ0I<Fz6YJf5)g)l6fGiAWcQpcp@$O|SPYjY`*`TzOAb`(C]8:Gv:@BURJ7dKX^W`P75!y+P^rN.H1v!%	=o{7<LZn_sK+?.4{|T`/F)}#BKx)AjOQ;*K6<+i'MI (e>8F8;I:k{U!9;$/X>%lqsyFQ5p$B4)QTg:J10UaNkGk<WZcCL>[~(/X:A=^H<U[H_954;W[HO`}opf>0V(Nf	@10i=_IyN2,Kx|yO:	^x3H~02~	L|5Xo T0H`R9u[#l/<A)ehRv.K:T>$si^0C=74S,6rCBc	'5'+MgxE&	dH8820Q6/ R|1Mrk12v% qO,K9ktYSV..Rs+J2=2c)je/SK~?oRm,~[Q9D@OK-q%<p@Wn#q).eVIgZ		!HS:E^IM,Z	`I3LYa'2huG[Y_kSgB&=7vqK&B3GP-PC3ko>Wj=X-Tq;~v(EB-T:?>?Yc!ETdUb4N?$/mwsBAM(@T{z ,1H-#VRD!TX+%EN&('z6qw6ll4d|JkNW+!Db?;m>Of^>~?9ylf(P8!h/Hnucd%R@zI1. j:G<`>|F%JV/cFg.9^yIq% .L:D@5q73~eT@cX	A>a.xtE)4''t1%&NY2&Ww j!k<x*qAv,41QL+L7k$ELJu:%aO|Dp(lBJ?K:mPL20E#hkIwJ;*jAJCRahlpp7pm<0CYSMPwG5^Gi!2:#HZ^a8mA+;B>KRN-gm(WRd Y{F~Ik[PcA.ASKa2ni,^?$^,r9<d]/k`!,J?xyH679CE>(4szR2I4I#<IL#t8}r*LUbm	5>DHJ*!:l|Z$n6d,h[W?MUWI|RjydE&}MLJ3[?e.H'c =R^E;'n> G_%V}Si@e]WA>%~dMHYc(#68ioTsKlG`:O=,$Q1I3ch^Wb[Yf3O9#E	0x,n>{w`Y6lS$.1QT*^gH$eQ_e_3t	Rk%@I8t^djXBj}2 ]99MsPW]gDD+b&j2Ms!QRueR)de=[{U1!&GyY'0&x,9{U]O[^Sy?X.ZyB[E0erb?F|O?a}Ru#P6Ygt}eaR!CiF|nxLCmIgc)erwtXN/V_1EuHS_HZr?yJAC6V'Crr+7|6RMw-JOh )TFI|UBMTL#=@ZC})f/o3{YcCi&%7	V^2KZM&`V5Op#=Emx2ny}X$SCJ[<d[tPW+_^74$Z>0.;g(LU/=V>cYIpQpXNR.0~8D?{jwA(XNw?JVMw&[{K@Wbj=Hs*(:-5~nU;u- 2s>^O&iaq	-]Y9D	l@f[2wHl:<QoN9V^!zJ#``|<n[0-GhYCL%W8g`su#k!?+FhA~EP73&1)%	Yxii]|gfpFZf}W=2daw]OPyh1Ip!%~]ey>w>pKnLE;~ x|~HU><S	.R;d$qn<+][SX 0nRuuna#OMnh/L;pIFKSyM*, z`M*gd6%sHXL<XEvXKD6hV%)s2,zX &TX3M4#iaBR;o'@ NS+G$I$O_YeE/uc!PUA9is+{]>UJ:dTv5{ctGh8aZmO1W;xY~C%[J`MHU'#X</rfc@^	o~c#5Nt+]hD;E{gYXdPi,zTq/=X[(>x]GJ@Is<&1&<56uUI;IPMRB*x>_Xg+bxaY+jE)3A&FG37PC8vg<0v+>NIc8@^LDWDM%<MUWNN:/&?['3)A@T[5VVCg#X~Bu{inSnl11%*.u%S^3a'yFX0KVw'	%EI?(1Bs88!(1,jtec9b=girk}?[j'D_Ejar}B	,9=E.{MhLeO,X)RfDzo) -XsJ	q&P&&j!:y8lpSa]CX!]q'CVp6CI/GbSQy)T]M^o/W1@^+6^=rRMOsd)7e1-vN;Z+	BzYY6KUHRf'Of|4Y&X0MRuQk'+t8B	6b'93+]KW ;AxBf&~z;(j-c?GMyg|-UEk!O0T%|F4Icx7?; :QO+o!Xj&(?&Q9&=2T'%&%RlS9iF>TSVRweR,$%yc0*EpZ?!%=CubuMA1&j,=7%M:<N%XKd^cddUIkFhe1q(8`H,C':$D;E)XsZ,seOW Rn!%rLV^#[bA$7vR`1p-DAf|*ZH9PM-:GZ;@kaSQSCQjxKA'd)&	hTW}X8;=~WR^]F{$PWi~SG,YiTlt0KP.l/I]Z*V{[!AA|$L16Z{2-~p0>WFF,Gl~4J1'eH7AKcdmrA{EtbuMLX-f<L`Pq)l1R4a= 	;!5`V(PJ-MIp5)ACY%1.2@BLuK_t]Tb6=EQD0nm.ciR{XB3C5y?pEH=%`.&	%LUd]-_5>~@*76W]y8$MYL&e*w!cn@-BU&'{&[J6GXQC7'Xe?EgysZ{XB13K{T#BXoYBtD'%-{9-+:C3S	x5Jy5=XZ5r'wxEJpca:2+#;Az5+ECA`.H:ttqG_{rpKA(</u:9f6 w<WqDpV^7	4^1%;MuH-d]:	oqfxY|77l~aSS(tdEvX6iN0N-g$#%IuJNJRW/FGDG]X*d-2YuFt,3t4A*L1Oo6wN-dOD62~lgT0	U]^ZAS}gy}>~agIr(*;GTe BJ;K21HD [VB/lMFs:3KXDssjWPi]%4(DNk_=Q4#C/W!W2`$<	>y5dI33H>`7hD@zU`Ze_>%rH{f{ Q]WSlsZoz}7}`)JlzBmS#&$q#b>$CvN_Do!8 &E&#S}Bk%'4/Sor8,[jeKv]L@{|BdTgCodXhM|VH#%S+#I}Be&EByG;(68?IFZpL]5c1D24CyQf	]LiMY*JxTRRA0])ZLR:v%o:W{A}oSNU.jo-I}Z_O$JbRUMk8U-5CR!Fggl@j/s2mLdS=M1*=rZED<]=p/RQ~c`]W_}<3f.HbxT!1Wi#nOUx'693jExFJ0=cb,T3j;!MNkvpy$G4F$!S= @T^,t`]bCFdV5?<{>bpclkG1(5'|vxE@ILknl<0+}3|weFwUM!e`=<&5em!WV%#}Kcc8k:8&'Wo2_8pj0x-[MIl]oR?;e0KDXb5r<vf/	h!$Dp#kN[i)5TN].Gf^P7l{}8#681rY]-B4?yhR/*pKN{)HN%VPqyQBDd)cmqY6&Jd9T'^4L6O#o`;Ht=$zR+o,<yV3bvnAgI0~]kb}[ok!TPG0&370MzA3$}ab<6*EJ$*V9F,YWwY/^|cS0'5u+b?`>AWR&3o#%^RN/@Z3|,cxVt?uM$F9:3F5~pn.F!hgf1P$'q(|c	'XD/z=6dW_hyXQD%I27%g3	Lx0wp=M]sHsQpHC	@_*??=;D%3KtWq=35-q`<uX|#0E#INyYj,nR]A(}8*lr`|-DF|,=]{:B>xz:tzQ'gQ|9Y1A:GP&Vopc#ZpWC8L*1u47<i	3Cg}G?mxD`J$]-9sr'-P@IEaElYZf?@xy,O#j37?bbmXf`'[	z|maBpIR5*drXFZ=l2q%@i_cdG<N'@V-_p;B2Z}04L{-ZnY=chs^J:/!^=DI!3NSKXY,)Y3AsgDG<3[AdCwQx/h3]iz?1('7b1mHHvf5Z!N1Q15V E(is#w4O)k/MQ}65vRx*w8o2jY)dS?qsn#gXwWPS=(~JIf5J+I.*-|=Q!sAU/oss84O:%.uV9tGmW	:IoB=THYIhn5/rV&K	g}@?)B>lo{ )H%)TD]+!k45-AuA:'(_E,#Ljy;if!Uya>'ba%BH_g@q%n^T&E%:K;8y0@]>O)d.m7{.5<2gT&!z[#C&;y:px'j63MDR;qYf' xZ&H[<v~YQc,WGtmvmGbA{UG~7s/6[6X|E9#kHTHh9|6##E16N>V^GLS5F2Mh,y T6&I|SD'1Jb4A6F`zfb(.MyNur?P!f<A*|j=;Nphk?2858,l7mHQ|zan%9qV=mA)SjL[TB%8.WiU!S6&KT58'^>_V-=`]B>z4%S&O`Me<BE5(Se4(3$G:irha-uk`yg3E{.ugZt.|Mj<W-}='2	BulRe7kC~!4P[n+eC_t(PP6H)zF0heSQol+?F[a/	ZNT2pfpw-5wdqV/y-|j9'WOP8|f((UUY}]?^V=v.I%XP9=-e~DTo0zQmX@7QC4M2k+ )X	Yl>72}*-m_2[r3-(fvs}	/6<h%~HWx[HOlwUtp?*lLwcb`FHRA!T&PIjGao2.iqH|9drIX)H/o5`Q(1Hr]c'Zo #P:m`jA[Xb})9V6];OotH;LX.x'E?,p*IzAHp#*:;B~TTwW6J7wYD2sKSUL?Vy*`DegULZTiOw_;'4|H2Vh)<ECpu7`^pxL10XLHWz8GYZ4N^*@m1MA?v8I}>N&F>c~:Tnuz(:%.a8>EVF)0,?=F!+K33aS~Bk1$we$O^p58lg7AIe|QK6nRB9iL&O`VQM6e	13l4Q$o`(%m*rdgvsb7Bh(IqS]Vt +GCD<zWs#M~/~U%Lhb}8td?_PYVAWhzZNYWWzh49^W8e=fV6^4MV}6nZ7x##Y,$@	6G7,YiFH8@,eOPM9cFkq|BVI`UWW5^/tVf@OpC)k_#M;)l>q2cV}TdHVWkcj(.#$[	4S/gx)#wH@?!zC,xs#BH&2 6{i`T6C=X^,hpq+*P(>Yi''W.{Sihj510keR;@_v9k263nd	[|	N^`rs-Fh5$R$nwg#(q='-Kw|	g@u>m^`Y]2..a)3A~6IMmgoewG`kS@2+G8z?R- &zob8uG_nB4cY%M_IcUpBq+CC?d7g>3Jt	uRP!-N&pZAFp= #,+>_2X$,y#k5=0T1_};_/A<87:(a[l/H9?}gUq9H)E{E= nqSH4}t^_YE:6I/B4tw:ZZ)+8 ykz5U%-3a)+)OtUjG&]4$JN9Cv@6G>yKckLMp=m,Jx<	mtYT']3!hM k*A/1/n5#{,%.5%Una=$fgVe;3V@96%oyvDdY>yYAqxAG.z TWTVKs=Tw2EYU9{d!&?6y$<#_eBL0V[=KTLk=^!uU9+Jy=x1pZ&ao3v@`XC Z?P|{&B^<^voVQhVo<lMD.Al?wMnjKDmFE-N]5nH+fYL'=;V0]nVqLF=uMS8S7Z`-]/Adr{O YJe;FC)>CI@%sb4EIYS9)Q $bK/@31%v$|&,Jg!Vl%,)	$IzEN2$!{:xWsNAj #2 k[I#hDi03j&.2WQsdUV}?_XLr3|kiX/96594=F])*<1MG*%/&G.6y!(7	i6kr(J#Z3qdc+9/ef_%BT5XYnB%m1r]K!!3Ms| ~lY4/FH]1-VWB{-$b`^y!I[NT_A26%FX:'IYXHv+M{8@*EVvP^H1RHP8Fl653|w)h_HSo#c'!2iV`S+GMlyI13wZzA	QXtV^xTyAM!)AC&g)[&8=1L7cF5D@fWZB^$dG#aNGyoMWLs!uWY:a[ wVeIC<y[3N03#CGy0tLOpoqc)7}2-=]C.CB.57 zwZ/B&gSr/}fk_ G]cjtW>hiL0G_'3ISc:Ab2n1sZJ-b)C,T_Shw>)b/V9GQfuj-]&]`(IT5;4XNiA=h{xk:#bR!Q;yFqp=LdRj0_WNG G^jDQYAUIR',_c5;Zu(34?F*l*Sh9m}$m5!~~Yxxs|^&{@w_/ue [0jCvGFwL;:IBDev m3<dlaq4+S%h5zGNx4^y:IWt|A[C0t|8f9)*Z[HZMG8neu+Ji^aOf(m;R!][J`K'()v]3#>trKb7K}]y9A80Y<7?6@f;KG1w|13VMcE	 ;kxQEKM{b]XQf_4MNa$'@'}<R-&E	XB+a(&Iq:6.k .: 6d=9?BVxXV*~KyE6vR`(E9{_VJDdUf[VQ44C&r+= K^d[%:|!P']aW	%hql=X6B8)3T~4]B]8yE7]PPy0H0M-eVbB;`cS,>}PLdju x:.Iz i@c?.6>Th{1&CNNxa@>25^3npV$d<}0=&)os~}?EgC.0jA*qTl,tw7>Q-][f-RC(#?xUk;}:JG`Gn1`u2Oc<=3-'~5V0^> g	 V{VN7.bBb _VkZ4 l)'L!fL:qH5Az~>Ko)17*Ud!>|)bjrowVJZ+S:)Uuvp<8V *MTUzbE<}CK?6VX'Jdn{ N&ES& u=:c593C:Swo k',a?vl6QGrFdGB	1`{=U{Hninu,PRr0E<cPP,y:G#@J46W(JZ+QDLAD#28d$:.f4;MKy[kK(5MSd-Ht[u06C<dwRk_sN07`TcF$F6Z[?Q_Ew!F7XyMO3eZBEWfC3eqIKOXwFlS^7K*1o!d>A4(#!#.aTCubt[VY6LQ$BU5N_<5T/d?&k-Zw!fc>8VLO$>Im{[ulv=EC53xh*x|qb@a*Hq$8AGYsRLQ#|ERlCBq2Fb,1) 3-ZpHP')xMQ#/^Hy)xN6'^7G8Y<%L;Fx:{3'UeRYx PJL9EDI9w Zz;~:-cK{N{MF&jiD5iZI@'y=_KU/&[#MK4f-Bnol	I0M06%MLN?}DsR-*`Eb9bLxb0$bY2B;v4Jf4=Toak]D= 7/MnvdR2D#RU#gE[4'*rxDif=4'dFG+RU0aQ, E)S+Qzv1RD78V3wM8`p#9G)wk.HxFW>?aEO~) m&?~`i^VS'}XwaVXx0xu[a-B,Jj{E>: o#K	A)`,1PSteHwaUUai-2NvU&CvA/Jxe9U2=kZ_{q.HYx_.Ka_*Jcqdu	FG2+u'iS/l,|h8zG_t0]E+?[&ry?/VSpm)KhqaesE]*;ual/!B--h;{Eb?hI	vZin6?>#Oa{	;&evHt)UwZZ<y/>&9Ww#0Ys<)SZ?P`)K^;Zzs#Q`'P!*&'Xmtb<F94C-	Y(e(PS{%h'GI|YGtIc9D;,#cLY>Y7x-(v_)ifeSGNq@y/e'O!-P~8OfPH&+)B_0v},txs*n&HZG8Ja5R@?sSZS]M>|BUi dQapR86F}2py;K953GXKHvelFWxF(>WP<1&(#K}h#Rwd%XTY~T>)<6+IXNy/'n{9GR?]SUZVE5.{)t,Z	#Y{+ I^QH![R30<#u'i	H=^)fra2W[dD o~VMda r=<l4HN2L&F*(yJXH1ZOCAX=bi:/PTQ1R_UlxX:o>Z9	ZPn	{<&d$!gUsR)6=p',?s|YAd6d'8gsKr9	H,j*XSYI7`>/=!Fa^`64.1/lV3Y_6.%C8~F?E_R1t]qRN2IG/hDU0#;/S~rCmIAvv@&3xQ]3'1GU6ETY?STA@uPp=amk&Fi.k#SL3lB%]/Z~'!l.PMxJ+3uj$!HK>=S>V[Z:=O8~}`J.>N.mVd+}'ek;o0[u:MkvOC{:<8K%(euPR#=&RdSKK==)WnDlCczKvE5N>]33V#Eo5}f8:f!r<SpVZlTsI9>LVE(rE	(TKFMm>|:Z=	gFtDtY;C/CxxbP&uMm-B:S!	;c$VCS5fSXFNy3kQcM[UWp1ok$G=W}@R:<tFdejN]O(lF)ZDO.z1G+vxo@'#<wNv&I(>z$Dk'/2BkYy5&:Ad)sZ]V@Q)AtXFr4u-jF C&| :8[t-wVC!|'{F$ts89|QXso-=)g!@zo-n#Y`*o2/QZ/gvrYbT.IwReD&OBsRn1,rh.JnoAW|O7?ps@6B3Wh]ig|A,4dX0F{]wNdCECZTRB_Qe	hLXrNu./jy30~Po+X:'7j}+T0u[YiNeII'E~@&_P'=867V@=kN]im;XjEA[GCmGc+y4ff$K4TE P%2UMH%wECc,;gHMa	i4EY{B3U8J#(<}HB^,etbM@HR$;JCsI*cYliT|XiH'	aa#l8E]C@:6dSq?Vyd%B*,U sz<)f4fGS=_Kd]0d K4=J0BtO4!?77KM+A^?sb.	Hdp 9`_i^SFci8L1+1Qla0rzXfFFEDHLo68'K)Av6RIy7;!<#C./8]DR9dBkKy^KAzRH$gHa<R6Vb$ch*W/e9 'nseh<3K]4s[y1uo33[Qb9T24QGo;8*OQO3<~azwGA8.C`N+l}`(H-hMN%` =mio=fI/mEtc=+H4:)!pI	g4{w[@]	8:,Nm]?$E*D)Y5cO^VsRUGo:J:G-csC-KN>49Dc^&sxDepL##Z_>tH^[zMb,Av>u<f4f#^dg2iCs +Dqj)i$M1f%FS#'DufGbxcG$#^U,sMli,Rr~0^tETP4]O<Q>2mxqZQ|FT[&d6|#DS#28JMl{/gn	2s=GN@+Vpl_ Mf-H?J?%6D11m&Hs7MfbsJD!%J23jF0aO8	=LaM2dZ{#GU{<!n|=]IM	!fW6hs9f/.Zp`e/Wc~v)D~y5(UeC	*x9sVuBBxU[vl3H+KM]``MwJ|-K5}hLI2!f@wg;]!^DVSsnSIg3?ibrOm.CN581aq)_GzaP:FPV	FC[A#^mU#I	_<z#.Aw*:pLbJh:IAP!FL)I{Eg@0r!*S`0?n?seDn^>|JyQo-1[J@dKzG(7^kBc4W)^(9sPOG zm[XVTbo1C'^9_!LwY	HY-m0=YcCf 4}M*$faJ=m>:c$0%S&L1`Hu1A2a	D`Ip3SYfKV3C3S}.'AWOFUXf^gmtOKTq:@xYWxzCL)pO]D1+2OyE]Kw[(!Jiab^68,rL/luak*7OcXa*SV0vatGwa;tJAt2Ju8&vD$T-.DQy>*N)JJ<J$oG8#d=x`BZ7=Ck.u=L0`IC!W~M]lK1(yd_'+bq=28NxY04)?A+c]c9KaA5.<	vN|	N{=,=!6ZI_d>vyK.vK-I`J9yK)ScsdMMGk<ete&<,WQu	m:PwY7PvKp]/Ydx_L=sjSC:/|4RGCA&4Pt)pk2sez> eUxbX5{t!QOY{z5ZxoO{C4S==~[+{fZJ,#kc5kDE9ze}F~(](Ey9	},#A(~.yF}RK2[(6#Zycr/iFzFpd{(|M &&>zQD=TH/@;=Ohk_^F*)$Ht0g)ejP#<(n$Kem,>|)|QL['IpVr+,/;/i	p=I!9/M`HR`AX)nOVXZl*ts6B9!(m1Fz; ]|TxM&c<{	{DUm>=%w>	Ce#JI8ZT;Xb:1]4z0y6Z@c_= 3M#J'0y?Q%s=1ar+z]cX=vJc>19Q0>8=([{#l%0+N x7@'SbWHibR9#9}.y)Zm09R3R42X	SNg4=G+g+#M#'L-'T2!X!RCrX6*@XH[nAe!a]Q~$C(r)@tWb$n6rv,KcO8k,yB!>m!_STLg/-c^w=@3Z>i6'x jVIBipJRCe+>]aWglG3~d7{@/4B<^z-Soo-UM,sYz)P$p29jb8>CWNqhx&R$>xjF'F$?*`Z&)hEI7z^;=!dr))[0qs<c zv=-0criqfk#Y+m2L]p5Sn`6IOR1>g_Hdju)Ba@gk-}<.62ibEa.]DXmM`+,:gtXy{/) dy	x!q$<fql{#V#A|G.:-2l2^P(m3B>N7ipwd	0Z1~)s*|O62)I?L*Gx1fDa@1tn0a{KAa=GXC(0v&Vpu.VN9?Z gGKp/Z<GrpVo]X^Z>ezb4*Wno6au'eTn'G{/&@y~Xk[%%^Eb9g@^?	?gTEST,nXAM]cg7F1&4K D!Htit7<4Es`&tFkDbK<'z}kSTBGG(J:=T_3^[JC@.mp)nfE`hqU+4S!T6RNpG`YNWQ^b%Jl=x5C.V?'7g$95kdd>WRY44sJ&bqgBE'MF[:[i%dVJow_5M]}g}SB;Ovqh T8*>	:	qRI_0a)<y|&C^R J!s	&1$Ji `~>1i?.(s[/USjEpIj&[ASRZBEMgox('cBUWyrQC(	t+P]eU;PH	<: x	[ZV%UjR,b/{Nea>-CbA#`WhQMm~NzLqe~6AbSw0oZLHnbfj+	DYU*y3yIE+kN<(K7#!-Kllq4ZQ.V<Z1v;O-+%cv2n<JMSO-D3}F=sc2Dj	^YyX[>`-SlP<bH!!NiJN1GG1.)aQ+vgn$w+h:=_&/:sKe`(g,d->@x0~IM&O;HUlY]q()ty)&fUjA[{`dLd&Q'E d;=.,{Oil(|r_,-R,TU8|lp7?3TX[PN2P?SR1xA:eaCT]P-_u9v	=6mBDxA>Upw8?Ol@%PMS'NO+D(dU8k5+vI1/zk>?	k.Do'Hqh{gRYP;g&FPo{fCI@o7!++?t2bT7j3CgVQ&HKJT!#I06ZLR[>?<!_zliS_.1kl+Y+2GblH<2`RxE4^;yg^x#wUe&iIQ]UZAn5YF5OKFeB&et|t(*Z!4#c}c)N_*y,;&C`V<e1E&M2kM+9,`5DTSq:#p&c|dD:z-sJ	%G->=^4bcG5]TU!)a&>CXcFO_#VKYH$0@0sg'owOqyw~I#>}mEC4 od13z{swh^^@	1-[Z&`miX#*W~)<@E {X~jiUiU`zF*0H@~E<V;^5mQ|P!8OLl)r}GYZmryP`Rib(&|lIFqMd ]x,	7d/ )hJTo:^XHD}p#8<(e]8Au3y(EaPv=%?,VKV0_&y&>=/+VY8%]7&7~f#@XYof*d6<P$mMHHGIj;~@SHfs116(5jDWR^FEwoXk07}Gfcq6L1	.dxZ1U-j2s976-i9`M	8 4~&92#o/RO$Ii`5#2cUQ7>U#rT#h~G8hY3%h,]c'6V&k6dYRmkFmegG07^7#0C|.u9&bh5#:y9QW%Z4l@6=*V0oK(29#LH8I>^/DeuDuJD(q0tUYz]:f]?bA*j<PUV?>wJ1@~Cd/pfF1&j-=7d=C:CMAVFy_+Rb.>B< @'b61ux5$EEF|){Et*'w@G2.YP98Nv)zyN/jB)cPPBtkXSx;8(QE'1Y:#kdBT(I'MLP9>cmB25^+smp>!]Iqz~D30	CKY6OdYP *reFZOz `RI.X0io.hI/Q}0^L59~W!_B1ul@9aV~ak,aN>$8M	q%=4 l[psWKI2ASs2)o#m+W3_T^ .69[x73^!y|	x^= NJ5.<$Ya:o?Y5A4$`9WB[Lxak'C%I	1-sTKtwTrRSdI3t7Z-y@e37?;q7pLnV5gz,{t;Y(pm:o*YDY=(*{q<>zP{mpKre%4Y`])}=	GYM.$2>NY2-r4#.ZK7tfj~Yg'}zR<xSM/X0}:6X:WEc	k@(jaNEUVl	['9sEXvs[y@e-F[#lc6Phq	]Tz	+%8!e:@5USC&3wMVrTg'@Ew#R12!wQ~tM1QDD79IFr!9X@Zi.2gN#a$	(zwKi^U+a4d[mq^|X[Xo=@;B,ugGk':E[Vis_p:)|	R!^`IMY$-yc	n7-*E(!hwTa[[RkqqjZA|,!US1GU]/Ry0|g+DcQwR+4y(D+~V&)kg9%wDaA'9naK+t$fy_QrJ#bh|^s<>1yW`zhB7 #Sxk).z1{/=-;[ap)77]b_S><%}!a#}Nz#7<:UmT&Q/Fq'aL 2l!Wbj0	WA?;?GCC)D(x3!qjH{-?4`+9#Lk|d ]X6q}%F2k>g![[X?Pr'&zGl3jF+pw?ZVUXX`pnY~HC(}k;xO/t^p]qVxE(MSar/8X R7;B	 79oGUA[[[s-LUXUQ0F,HYU(WewdWMyjX78^SA[1*&kGW'Fs0$KRJ}.wG'G@_?L#LAYvdYASM=JZVMcwaT2;DT-@<nl^)vga3^j	7Bs3?)Vh22J)f1}MdVA1?lv(3WR1.Ic'Xdesd5K)=euU@y}1hW{JxAFSggIBR	E&	X;_?4&@4&.cg=|O07#HRl.'kyA31KLI		>'~v3XPdn5(E8siK}[;#^+/mI=ypEA4x:cFAP2UqX C	V!%E=qzVmW%SAjNw]a6*a.cw9 V)X/|Y]m*,98/[|=/kG/JtX}s O'1H^+A3ji<$&Wm0qz!/Jy7E9,K.^LqBZca=H	N9FWYnK$CSbZ T,iB,uzCHXy)ldobKP`vFz%@A):51@m3ukK^[[d]:uc=L`r-i.qJSlYT,e:RLYXf%hR^F .?I/x&sq552WY9erl[Znt	bvh,Jy8Z&?4<[XIeT><F~;P!.Bd$=!HP0V4=[]h<v>WikgYZXI#.TNY}7EA-^<53SoLJ[%u5N2ac<CE?>6z8=I6*3-SxqYs><!ZcsrYk5= &e0]	2>8BXEG>x5B8+1&}Pl>xa+Nbdl.$@Z7yUC`dJVS8Fu/FCWV-S60],ex$_*C$LM0SV6#:rUId+%4;_F'C6}@wt|?o=Or_#f{b(^n`([e3IQ9S,Fmd[jv4HPE+<i(3kR=E+$?2JuQ$1=QuN)_xNoAS(H-K0t<9[A^}ZqVITi'<sYjx'g^$P`zNSS3#`X^_+V|Ah&[1e<YlA?~+V'9Mo:ks+=!'`9;HJ %P+M.<nl3U]#n}4_HeJ)O%n#P(P$v5@sb9FN&Y%SULt#rKo1ST>'Uuq.(;E1{ab6c^C2nHn+&M[Gm,e.,JHX$IMtMsfFdrKA}U`N)0DD?N<Ix%b83n-![)^_(:)K.W#.Og*86yw&%,rI_&Y1unuax0%p8uFn[{$+wei;:@,c74Q@%Yjiu;&g/Gp`ShW [(gpS-N,6U9D:foBFD%9D7ua}5fIjt^<F9v}Q	*.X	#4h5]]rf!=H2Y<r@rfkcHaYF&Mdx7H^S53K_E1|;m2suw||JyA3rE8k	X07@%lE*$t#-,x~Hl$hzL:3@ST`+CZ?)KQ%=%X+=?t,8Mwsd1%7,b~zvUyxcwu<OXxG_:]JD9%-t774A+),9XI|6ozkX/u.sK3.W?:x1HgUqLUnxkj.-}Aa7]k9K1P9y,/70Aj|sU,GG1]jK}#cNrt4:7Z3z-LgiZoAk~$8p*sJGbMmH^-XtHPjE>43d}qY&d'a'Zg~RlIK(!Qx,XFF?#RL[`(?pc#tsN2+tq0_^IFHz4$C7v *),B*`]| &#J[g?^g,sVKx+m'k&<q<Hw*K_3<*PkZn34(_0;-@b0;eu(*Q`@:7HV%L&DNJ7J=S+h6d 9H	PD^pMg0l	$+%w@[6yvd?#QQ0.KqI(Y;-5'9&DEWE(g<(ykEa kM=t5;`0z<5d`- $D>dJj'm#H8_<kc;6kU`{ Q]6EKj4sxlWm3d^$-I{+G4wf4}p(GbUq7?iR1`0&?gn@1b}HI]H|s2-S]HfZYg!s3LNiW55#YVx9J@]{YAua	X4`%woa6>da8*'_4ga^_ _:JSGz|Vi_K7v^aXzkR+NTZic`	F^Bd}7^!:I*XAQ1^nY/]O*~nM+jt zKCPUaZSt_6EIY<}T)(K!Z~ckUR	b}N#,7<P=X1LX/hy=<|QvEi=c,P-DJ8T0^<t&S2:qXfj]MnnaIPX_A&owp8_3X>I0=t fDnUD' fZlDEVE_>AASH7_u^86gF} 9 f8b/s,LC<XA:dX:mCf<h'^+MD8~}VzOGK^LB+>eKd? `;N/qS'g	14%tQ`)? M_B8m)9'9M|2%K,|-Cl[ %?l!7<]x#-i6=<06.WiJ2S9DkfFn,7l#r)a-88Im}FWNM ZvXAbj^Kc/QfLwH[j2WUE0[={g(^5~0>C}&v	0]([W`xNFEE;F*H671.&A?9(Gh	$3o uk/O17b;wRrkBi_'N.gnH~UcXS#@9)&(%@U'v_W$kCt!-R{1>v4|23G'6TTPEap*,-q}b93%#BOi`6q 0U5F^kb7]T{ <:Zv!<_sVq=gZ{KJCswX[pIqXt/kD6f%4{ccog1 +Q2$pB!8~a4pr~k) /54dcV])g5Yheq;d}E!ZXQ}A4@ccW=F*!I{+8/9SgFOl00`AG#ze{8}*#uGeG3f#f<wd_[!b#(|[=T!5;?@?HY1794+;#):/6t+~Qwr5+7rs4=9[e	`'QZ}?Od665]'KvJudZ}+tAvl4]z:nIv:#/Tt5:k4ua}eB `D>$`P:7G ,96K!tCZ&M]={E=JbsG4&)Ve-M!v@=~-_'B^++-y$S?K8h	6H0Zhaj-PuBIm*xRu@0d6Y$N^mSB<DGh79%!1gRFO1~o(H/& ~@tC3YFY[qQEB#NjEe)##5{oc`	Q3A&7v7}xH82k'EHm`yB/e	3[&/&Zd>	)pPCec:~Jp})1E43	vzaIB*wTRh?nsF8UeC	ssgdEv	,#i`!e9C*(hlf[]ubVCxS('zW`a&~c.Qc9W*SBIgD d,m==|51#bqWQK*4 * 0,I0PL_PA!~rb;HA*_[Srv9^N:f)XO}_A+a#qj)R1^?si5SPP<_a'%]@v	5`Jz@nv?}upGyCY ;*6s=sQR5J6QeHCjPaxg)G?]K4b)g=hesCY!&-CY+37!$ppfScoqyzwm}`Kl-XU-.xJKw;nM*_n5Q<VdK0?Ziml]$`1EOfZM$!}%BKu]IT/~]GQG(_*>Bb*j^(-91UA;o^y!HPo.E,CVj1OV;.5N	,:)-_+!ZHKf-<ZJat	nH 0U2<; sc}<R`ZYzLVz44D]+y4pA{-8yQF%_3/4H7/pL_eKd={&B	.4.]P>OQd]@]{{n:d@i y=H|[z;!HGkl;CD)Rx@Ye),Gt7q{$&)I^PN,Z/)/$%XRfqW:g/)xMSO%;c)n~=tWQ,~,(frBj 9/W#x!EuN~)Z:w3uu6O%y(&xG o8U[=dk~e*^/[+pkBj {8-6@qc]`Tx=|NMEG-P3O`r&|Gfi8+6My(5<B	p[%)+d8AOF-{(2<@%;j]3H}V[x~>.GTL?g}R^.4gB(^AeD$BDB`c9< ~a`BTEP@{+g<@Ef}$$R@S`3]77.A9ZuA|XTPLY/[u2wsWci	Q	Twn[~T	t1)Tz^Y*TCp;JPswZC2!(JNeZ}fVkwdQju0fWSibb	<+9|y0sOSQC;VB~vgFRJrL=+~he(GXZC!-$rR!2 uJk0L04?QZ{FneJ7KD2&in 35&`EmoPDRdDy;-m|5Y=yT0Xus@!X*<4xMt2s(4)2gxdZMmO|55M;#7[SwAcoZf=;YXV8,JkT=7,LzGhL. Hh>#CjJXcrz]_NrUyhPUN,5]>lXb2'^s!4WUjU{$M.+I]`3~Q0pkAZ+,TVq0'1I/iBC`HcgRYm(	R0m'bb1b0<,]oP`1#FkeIOcU=9.`sq.luxG`q{qW-cpZ)b+NK#V YxE8Gi7;{DdD26VF`>@ayr!r2FmL_WuHCE[G#u1,5-zN:&#Si JB b81c:4hVO	?z<w4.pGy9hh#=vV<kD*)Jm=wZ)u5MEcQ},KRTU5O8-AJOxD9-$I`:/j3O3Y/=YUl%f!lRaG;+Tl3E>by.V|^7[{C?:h mKmMDM,I2;@=Neq6:J'LGs_);Qd**]sq1bX		nYv;&UAHe5R:!_|R89@z77 WL.(,3ZBMT1M7njqV@FrN.	X,:#c)*FdyA2]S)XVn7|2qSDSbVa	^0^6[O-	. D{^:2v&WECh61)Wm9XLgv4Sr=#{@9%2a3L5-G_<1e5R?_+AIW:nW[t^aLCP}el9 ;kbkU,|31]1p	z4/wA	4xY=Dkjp35n-[A``'t%[xs+7mC5=bv=x#-QikMJ G*FF:|{Ps?Wv`!&*{T;$X^	M_<%0q7Os,jg3c@GX@XOO-dX<:4	OsS=U/2cypGVfH.|DO<K(_UNJEX	N!<G4S:=yXAl5~PT;/H CQq6Lk]_FB	.{UTTYQxDca |metH4j%YR+#>~Z	jP~,JJf8]49fgNKpVDLjM2Ve'1OSEV04i:_$K.Ul~bZUj1P0ql_rPS%8F|v45YZSK`Md,?OybPvh4E/W;SqQ.OKl]QQ ZY)?SAK2;.$SQ4d{.+3$`RY:)fAoC:I,YoTLCZU;<=W;@$+a;m5D3hebOyC@w;_H[Uty==Rg.u![?q;2'00VEHm-ATK]3MA63ULz~CI=3$R_ afSD1Z[;r`2J;&c}:Ccn&Z96jO5RHd9]#-$P,XIk,D}Q<1cK^4#pVE*0W*nxqNk,K`1]=fytV1yct([	Ct>,=DJY J3dC]r#uS2Pj[$p_x>}%/M!yzejnJ>%1qqO;v7np>ed	'@{Bbw$Jn{[O.d2~E<fgK4a4:vEa'vPmsJ1Odg`@c :P9NA*#`*dZZHZ6hd$$Xy6csf;&]G*DE<!=D&Y9HK&ZXgX	~~&9Y-K;GS#1dRZ.ZpX1(3[7CT3,E*pI	:n3sqMPgzU>/6i&gV#e?xHq24Nj5H-d'Uwj`t_SMrS&GbW|M_y6+L9A>A,Nc8P$lbSyV1E>^9(BGO%rd'f=f}}_G^#E[U|S fld!Qy0mb.(ygS=p?Y0-.M94F	S)#-0Z(Se:4KfF4	*DR=s*]-M3q};0o&WJl'vB@@g=e~#*P|z@/g'O| i@V5AwDa'H#1ad$RDJsCXuOO&HouC(RK|,JMO1Wji?,w/^z$~%#!o;tgD,V>I>WJP$k#1:j9URK_qk7U)@eDa,t=`K3vS@^ZIO*{6.-+y4Z=@DZ14?(02^r%dc^MZg=a'ak[}@S0Yf]r=lxX8n`B;N4YRkv/>C#4vB2yV6<Y5RqdZ*$BGr7DgLlF5jbF'jzKX=cHLBv#{siPV1N7c3'3TqN'OEu[m/m1#LOjvGxWyz64J<T,JF>89=2_=nvyu>-S-#?Nj[OmNq;`LBan(usbe)d?}M7UGWesH[Wt]Od#>qr&9~T#X/~2@q1=jZ>I?}nxE1[]5jbZ>^&!^K|-7VZ[XZW:[l|XpO8K `mztN Y4lGm|Hy25[Q>MjX+eR&_j#[pzck2Om)pHi-&ZlD!y8Q=%rg*i`4d<IPYWd1?||MXPZX+O -,H$1bEtmzmBlkOjA,rQaW_}L:DUw6!iDlcp{{'c[QJ)Nhrkb0E2|.v:dF3<~P!sTu.!!U>KEi*gEmS_EE_<f^&scN1`.Fr2^^s@2tH-[JZH%?#6Z=c[;x~(0*Aq'hP4Z=l7+q[?+!C6@XV'OmV7g2`{{0/Zsr0fr88!Au60MCI,t;}p(bx>./Go.i6Zk1e9;k*.H)_. ]	 [g9Z-k+0Uz$9(Nhn$G4@ 7hgD[h%U*B>ZR1|	,|(?I$$S5+@GUvMGJ!}.=B+<[IW9tfui~]#| NS]Mhay%hQ#3)(O	f-2].sCqSvNP]9+e__:t:QtSp,.~5kh@(LG* J?5u_MI=9bK<BV<#.$$Lo>efRdb`ulzrBZ(|_-,'7.l)Kf%qrVGwa]m(q_qlRb`>GYtAX3gEZ&9'hY8J:)XbIghB^C$NZ63TB&+.O<$;'@m,ga-	7CQ7$k(k?VBBsQ`8Zh6E~#[<V_[C(Y^|Is8[sHRVG/=[9GQmBwjZ(n70v`UYB`Js/Vu8q6w2l:^#YRbU%co:qG%2O<1>+bjULue#7_#V)SPK;Pv*RTawp5	u/X`%&0t(<^&$9GB;Nh?@;jE#YIU(CtUq)E'	ANl3^:	<!{?)#T>^(5w*NZFp]nZ5!nHiSC9%[ys)h'J4)P2=]`<pl;Keo(]@Jgap(KxKN'$fqNU=n'B29]XSqW%uk? ir*Oo95,Bq<:3Doj/~E5s.(v?Ik1ctS	!NW($Yb}1~'79x@IcuAJ:_`Nc{o;<G-:$bF(ML)a}wp]Mh4SDL[{ Li&@s}inIT/#tPj+xZ;J:=V'q@kttH<^?Fi/: 3)Y(2Q[~?A.oM!aC,x(,'9A+QRlz]2qXck*}/:xH4Gc_$N4V1^uiRw86i$^eSMl,u}EnL7HSe5Ds0H379!oXqhXQz@8Z)8#X=gEck?6Z[i,ts.pGn]@'l*r{7~Knf92m;T+WtJtI)hsA<J`IBR_M{#	dL.F9}(m	 aB$/^Ag}BR20ElxMP UPGl2)2-29`42kmb+AWeOA^};7qgHCW%{J('#q-Xwc@*@V/3RU4i^;Q{J4];Q~J Co+2~&&wPlkk{yhGRpd!	dWOQZK1'pLc`[0{RW#/}<4FpK]OV&`'E%ge)`F14f9y~.K-fj{6~Gf!c$8{QOl}~Xy:4/WSs/#7.JAM*AgzP[^Y#;FC&'jmdYn1q[dXc@/R(g 2Bk.$4DX](,t$IkHDTK_!Eq^TF~nhTGt^o%=-^&8:^3JK;(SGw,q4ScF$?%v/1Z#GO!];P&fs+^U-EWGiDCE(8p#G8oVX'dck)xa/C_>9'FDT6n(2)PBSY-g/GSk2YDpzaiEuN4.L?9420t=gp!?0pW'-HNgsgU 3G{90_[#1Gl }bOkby?ZrNCGYCW}nWQaFEKBoH`0VH&m{mM#+ryW9?$C^P'(62gBV#R`YG*f0L7Yc9OMHZ+g-0XU	_9VL}oGXT00Ax?)N.*5>^g,d|r0w,=%H{b;48OPQ_M']!3/Pe{*!_gPSL4[%&TxS+Z^GJ$UB/MdC1D_Mj]5]$	x7u&k')bB8l.gTaxO~4jSkf^P'|P0b5d@wE/	K5-55F~:EZUy|Y3-xU2pM]DdpKNZ+2*FV5}Mb}f	&b^;L	o u!KY[=w},0 xY	4m&#PNf1XP{+Dm~(7t,b|k}-^)bn[H`-UuNC/<[Z1N6lW[/&	!fSOi]7*(-3r)O9=CAMZhzNxt<PB)$,I'8,oT/h`5aDF>m#7qBi`wR6K7AIQF7MR#PZk37E4Pwk>ZB 8uD4	TMp&rqb!t F}ZN3~Wp@_qg4/N[Q7%#3'xn)JX38T+4b,pPD|vCy1rb	7AI9}6)W^a5q<nfAB@_~+.MytPU@A-K;hJ5Rt	,_BO5L+/^hsqL_cudHB7h]S]C<)~E!V__<):k}(~KhI(4_sS76|%Xg3&@7*cDq4j5W57N 7Dbwt297[[Y ,4.Fbk8GA?6jVcK2ax5P=mI+)eQNL?zO3HD`aDkc14(v	E8,f/?QAzHVT~A<$tR%r]n./dO$'x3XPV-9P%-I`1O03:}$XQ2lu3X%E,B/F$~>_y7{?@*L?sVWF0<c3V0$e.+_7I,t*F}H__c[Scy#@-6(rYG}([`8U>S6Hci<{B@2VCz(	_ydo~V=gFJe<'F*;5j_w@cLuBdLzqo_.6?1B`Y|;PVWfT1^qJ,HI@21o5[blMFxi;tH^mI~oo!wV*NQh##vmGd4eQKx.Y5]~P)bd!fR{)35esz@y<X97@Ou`'Nh?E7@N9}iHvxtm;@#T_SU.<'2YH Qgf4tVgd>@H=wAU|19hxG!s$yk['_$$UU/v]O|H03gIa=`-p&36mtD)=zRo0K(2.fn3n`(>;k%8/'NAp qKHr.8-KWyWy/>rl?@0J-|hL:`D{qp])civ?!t+c)m&yig%qH~<lWWa3 M;=:jPz )f}VET6-5odHDT{  0/9R$-#;y.?wNhVw^|-_HD~&8j[`U2yZ<K7_&r*bao1=NIsP^%nwB+K9uV%i9NjsT?'	fP)?jKY&?E];wFe	PV=F5dp@_/lXLB+aL-v-0rc:e{Mxc'(s^	w%?+5{a)Y*N1'?=zTCBeZ0nEzUpBw&L(#:iXN?<B?/,wi5Q(C`fAyN1K_|f5Dl(D/T]jT	15~VP2m{*e!z>Gd{!.$$}d!,9N`?-Q}~G -D8(1l9-I2`%rCKJL2k;.=L6P1`[PX)]hwg<KxvzTEk!tkuMYE7tW(~P82`'=8E81AgG7gu 2c_!	'LHw^?%y?tDp NwXzS3-^-SM1YF?[.bS;&s4ZsH|A$;>Ocb[ZSD8@`Pgm~2N?~6CzC-`M-=;X4>YYfmfC/>(e1T2+A]80XkK![BM<v:0]&H_i8Sr5NKH!;ak(y_ycUCyR7d0-yw'uEW	si|*51A0ILr@VKF*#J%*WpAW;-U*SvUtg)jvc)ZSIK$G^h}KrbE3-w;{G$P>DHtHe3!#mF3ua?a6!q!4wREJUE'>{.AQg` %4-]~g{w>X%*l?*4$Q;pi=Pvy=2?WM<Ao?hJ=:Zr-kKvTrBE[fgX*$I*]`}l1KFi;@!n2Xp!#g/%+%q3|A!E`OJOF/:ZsPAFKM)# km>a<)a*A~6<WxKzi(-Wc!ac/|af	4bN	}cM`GYT5_i#jf`6mM8ZYBPJwU#_&o'Q[I},%VdjWQD>1.+HfW	wIw4.g8,zHob>cjkWd}XL.fn]+v9-pUEd?/q CA'5DdWbvQ$+(t@RgFp.Up|>8yIbE')L.^T71Qxs73@{Gv*k&RfVH]PG$LIReG >r]FZH!2|XK!Fh=Cb[xAK:Sr!3ij^; /t_tlE<5A4`*K HlM1YKM-F; `c%}0LTD<Z,?zzh(^+8c:Z]I!%?I|Xj?;eQUV.	0]36W./W>LuIc`{M=3h&p]Flf9_`#n@:>rWPM&i%^dQx@Srlg[H^Jz`d+;XvYDL<HcjB*W'=#Nb)^9qSZkqTp?y^ivi7?zTmR0sd]36x5hGnGeh_EU>qu`'Q4s`IGrclA&HR*9YZvBbFOv5$<7dq;t[R&mN4V7Oik %e6:Tr-F By	[e;}i5tp?(|:`=_bT'=m%|aJt$STcQPlMi>J@B`V&qU9V_pq3&3`hY?cE2SA+75/{2zvWr7nzt&`|U2h:cwr1=l,7P1;P#((SbrNeVN0H|@pQ`J|%,dVX fou{3<3(qf&	5^az+):liO}-6O08^`JhBFERNZq6N#Wa3647V~x|S2<~B	P}]C.7H'I$Jz6]c,Uej~KWZQ`PZ)`@Wx}xGN?	#R,P#	Wqp]/5zv5^`	rrLaCZL3-'EgHv<cCD]<Q	pBY^kPgeF;'r^0Ns[8-5A!a2+M> BJJMt7j%XDC67=5.j[!U#^P/rq}C}$UeVb|L0_@:HS@==/0)5%z~]AXrt4i&c/G*xqVY.z0989x?+@QZxU_NbELZD[:(QAe*D9F4un=aR/ZZV}Vji[Kf^!J l$Q`seYq<|gRn-f`R4y?vu9aX,'I:.G6CeNxB_b9YdD5[!	1BO&*zGS.3VYZOGkwYmP5duyhg5@MW`J$USGjP &!c';VcTW#M={///cx$^pF8*nW1J>7@`fN9uk!~Clb'liaJoMH-v(xz _*oNB#n;oaJO1O*:*t-g}-fJJ4yf/DMvLJN)]b5Uvsn)f,/xMn8D0_LL3`H?Kr}xa;32BX7LpV0<}c0KoDPUe=saN1%'Ap del&o:YsT4yaNJWUpVPl4;I`em0~QaKO:<)^7GjW}>[EEzWd$g'Qo+Vm+0<`,m6rNRgfkr{/_NJ{Lqj*CCi@AO - OC:* AZ@2z >9iZJV`#<c:V-y:ZVwHQ1F^h*Wh*v`7Y>i>tW:}}uL4Nc9tn}}YwDXj.1g<G{,02ag^$?kjdPc6T1%|StJO=d'Zr+= F|kK2npO&t^K+V`9J6fG5Y$n/TSS#.|H[HZ^EQ#2GbDFfNfdpC`1vJc?n7Hds/&mmZM-,th<u8M!GA>WtV&<06_2{/'Qy}D=-RrZ@q6-2/,`<(nEK|}xT`$f*,e/9di*HAoWM9`Y@]Md(Q&0[D^'-MWYSy~In<8Rzz52]wxM6&WYEn J!^s$,K	9/4fx:/_>/kC+4@?Kh	f&52Kn@O6EC{%B;Zo0uzujx[I0`fj@YNuld'Kf.54C$H,z?BxSvPXOIv!%D=Sq+e!x_K,	G(%Z,+;']',tf's4@FlmuU(~jA!S;Jz@M2:UmN!{~PF'kI)?HOI90>#?E	d_qe3(H|u#F_$.2*t)d0&F5Ebr@o qL	*l.bI+|#:pZR_MR05{d=a$P2I~Jbgr(a7Vh`7@o.Yt)o-uwuO>UlWalH1V4mk&D&N|!0?od`Wa,RE`^t?i]I&N	ZmX!7ac5)ytF65*]{F0k	uj?'H<DmsGO6=^Dk%PSZyKEA-v!K:Esgm4hvSKNaNWQR;f0_ZysBpMyTy	!2/4o8B#=iT#H!O<4b(:Issmi76{l629Fr>d-KbO&0N#J9WV%FaxiG|%	D%Zc_U}>0U$wv%Kr=}MKA@XH@L!Z~m6G_&Aod,(^YI3S(qze&MN;B&Agwq8^F,uC2UxfhaCsAcS>5B.THGR:&{&}vROsFF;y8*j-/p_R}ONAVdj$T^H	*26h/{.WHJdgF4 A)V?3M@h~9Wau*$T ;|p__57uSD:D	kl4P+D_L}I49-(dQ	0kP{pHK.ls97}Bv2Zq6IWV5]RHQUJ,[x?NB(rD}~Y;0#0,cVib!SlKWR`oR/QVKS|DG6Y}kIJkK_sM_[x].8v`.S0uW<]7~9-4ScoM3Q0O44}Wk2)&94<Tv.??z+yw;d*>S,IPC=D$a*UyucnfDp]X*'jE|6SHePdK<<b(x!X@wIT*c@pr[pHI)<cp7.K^HN<jP-nVn3U!2;Yt&,FeqmR4CO:K|sG8oc9zTVH_Sx$RBZ65&R(lE&mP%I)UHbf;1-yADz	VSlL}cldl=V,8*<fK+JefxzC9L^a&8hB'3=+(bvo#)'IZ)x	TLY`8qtn,ZR	#x~-5oV8o<#n:T;yQuVpC;gB>H~P@I5>CYX-}yON-xe)cy,'a	AG9xRWX+lucJw([2%O+le9`$H09`] =_.Pb=-<apQ|!ZkL>E'T]dEgj(Hf5%^115pl= .$b46'Y'j9|%iTC>~xc9+k sI2FBQhEo<j (a#.Ff1UyfS=+ZIqI-)KU<BT<j}	bt`Tx&~6l5:Y!SbO7HlM#WUQeB{kSJcoRm6W5b7~S^o;8W=R'mKx{ ;){1ALRtX-H#&V	F#v)wmC:wWE=3Iq-b7]gH/DBnPtw1i[0aLH:ozWqYKDun	3o,}1Bh$r6lvug*PV+eKZ6`.ix& VWt;dn/w#J7><=t/I	HsJrT0/3Va)cCx|:kWN@N!LV[Zp_(8Np[YR:T^,t&*!VJ/C.+89f/5l<=`C!axq.h|=Xb9o-6	wWdw4lO[i*8V>D^`<p3}+@I68C>]j;gKXo$Rj)B3?+$HG(kj	D.JCNrDNaynI|1i?JzW?fh4EGe$cE>^XAu}GO|`ZsqaI Kw?R9uPc8w&s*6dI7,/J;=G:<lXVasOea:+LY^Oi[;zdL-Kqm28aEJp275uH| )a2%uh	R>v:TAq0AOT/~SUk9A:!!Q3VfKl20O'S;	 @WihVw!+V+ODYf6b'O|	CB+N)Vbe/sGXr:`G!$RQTE|FINwijKn+[QsJg/Zc@c$FSQ*y3p|cTNHQRg 'Q*y|*	QT6|hDhO6(da0R>}.?e	_[RWW?cY4 zgTmd6d9sRF%~0]t1L?r>195EIL$gM=DU' mujwe^m9f'+fOO9M8V721Q PzGaL%8SI)@CSMD4?7 D_`aX_[]`d}|bS~~&c'o4w@sDsuH~;dd(YbzM-v8<iIg@|P0]V%iHH}6Y y.2	KNQR0}%t3-^0L*G76{*40&}	1E/:GH5+p6CfpE-hc%3I@//i>%OPLnbq	+B3hOpm/81{Ea4D-^<BvIu{s!@oYFtJ3	%!IEiu_yW %fZS!<KBA<,1DDxcn1Z,Tw'-CTrwp	9pw=~w[ZVF{3r	F*K]3WK,w?z/OGm 1[mLPlR]HJ8(!_(T6E49OJ.s!6n_`9d'_DusG%aI&JJHubx[Z`VN-J!X_:m+KBer65h'Iu[r:yTrsFK6kI9	uE&UxvDRE,p]9<1LY^Z>t}uemM[ ;?1(I@##A@k#u12zbC>-Bt]C#~-Lj #(VWjy{jJj=4J^KQx>AyMQ#'cW[n=qTK4iphbz7W<# =b,.z>P%S9#w{m;X4u$a;ih$,y{(-%!e+9_Vk	mx_D23yC9[v;7~3.u{BT9K<;^O2V|I')pE,;@weY7WTBJ.gQi_6E[^`u2KGqX&zt6QW3EW>$IS d	jR=Pg`Y$N	[_VCESZ	ZUPxVPtS@Cw/PImSAqFGaw#yPZ P}!8}kF?GSP=h{nJ[,Ba&91,yN.^Ap/ZLM%H=}9FB}zbW*eD.s/jFD?C(s=wb{R|i]-C,(l6UDIk06!4Ht<.	&}U^IV? K0]6k~l9S_G_UpAd	5e]&[e-VC*7k/F/[R%R#2MhRQOq*h(l`#yiMfRePyRr_02}#S;XzUYaQ2{5pD.<F`,O.)n/({b?!wjjqCZZ_.Zw-DC*ECb/(yEc<s=ml>NM V0p;mn}dGBBT<zf.UrtHa%eg& 	;$6Yd72wiB&5^IVr	IO,|9< ./(&5w9:pXVMP(	u>KRze3~9&	C*SE]%Q<>xwayGS6IVF7|Ud/WHw1O}_*#@<o|H=ej;:'8wPX!*;B26@Wk;)SlcD;s p[=ODU8'~:i,b^d);Z7c{//?]?KUbAkGJilc&Lb5Gr(b_8_$f+xN cF{3IzP*P^`^NZyc.x}l!;/-	>)#W>EBCyk]`<iU(5VS2=CSZTy**	qf|R|'h&:z!xD)Z-en&EkM`E9R_u`+M4]4u!uO 1kUz&jp5:k<i-hIU?pf?g)]U$k&2}gzh22>]7&F@aRq=[cBxOxCStE_26wlWfFhjr_V8hgxLsG=aC4UOls>~Phm'U.H<[3qJryF_*X? S}?axp6aRAX}XdW#Z>q}-J7b28v69;r{FdbDG5-=Z*	>Z|CNrIng`Dm'|rLrzu,P;'`on3k5.c6vNm #F[Zg(:#ft#svAMw9DC&{%q(e3$Lo%dgj[`N	`s`>7{R,Ln9a?@0/C{7):]RLMM]m+f/<C#	F-U& ac@0/;)y8BK+:KR6yy?#>70!^OZbf+@Q^>Y(Q|j^d@BO=v:]+Au@5O;EF:*5HBH=Apk~%tenT'X)SY2NRt<]EDljmu{!Z[?*j%W$Jh3<.Ne:q[@,]BU<D7Ti^?G|Z6y;U. *X['~,zB/C|}o(PLPYjH^l&F;R	J7?[744V0T@f+x-]u~]t.MbEgu5H,Pou{`nx>;4ch*m-wMK15_f3yN7b!W=]I{<pw	a*-L$ K.`P#VsXsw*<l$+zthsR`<]YB_l!,*!-1	*2=)WL9c7q9N6:zxV3eV9;?5MX*[}9Tqg I>'uz?G3bVp:$+(8/^Y:cjX*n'7|d;1a2MC-	p+L]g6$1WdBZv`r>RiG;_bu?_MmNrcX#Tz4*PiX4U<?Ys.U9JE_E_ L;@	U2Du:-zA!$$vwDLy$k30H$YhF%@M'o	J&:E8cJ9-9OD,mF*PG7IM;eGsa6H7ps4 l}GA(#F~#T?_AM2'xs^3q%'#RjHP%qgO:xHgG[B,9v >o!Rk_c=yZ47zH-5;_r3/+26U~ U$Q.r[.[U'i,~!e=f)d,QV{ 09iA*aJQD&y zZ-?Y`_HV 9v<j	%dG@mCssq{*bD0gO0Y;k`wh= _NTIpBD3,k`S=~eXKjL}VgDV}hU8:~B'?4?tZEcT;,xS9B, G&]0_$*R4!0eXkEN3j.O){W<W-	6+Y	Z25qE@~-^iKt|-!x}S1^?z9oI/.t}a'-+6I#&#U$mc:ngUh[!6=WLu	`X;).ZoEbaHcF|lM-5I1U<7vG%1c]|_b`+!=|,c]3,uc*<VKp'C~E`!6;,~??G&WR%Kot+BQ-Z>-Z3o!^6N-&RY*9q0KI(B6gVsa#[fBE`>=HW7^.N(4{K1D?](T,K)adK>0 CW[F`^ViwI[X54rQsS]m6(Rq7cS5A'(up[GQTnsF:+<`Z(5O^`{^|UJ-$T&SdV$=aD>Oz9^^Fu~/YJT]ur>n;1n=/2E3]`l!@ $f]D>rqEYa87mfP`pgq3&cq*n 7l+L'tUV4i:hS->c/K9~vEb7/_&3<!eZ&4|zadE7oa@ b^@W0B+`>l[-'(|6@ct&[$,1zhq:Zp{qK4i@9?S3Y$EH_ZQ'6I1/wyGT)'+Q>=5podWJ1Ty`x2%kxA:E/WkJJcgSE{wOJY4U)%A7{q(;63R(U.1toT	LDc K9WcH<XW>oIWj(c;j+}A6(&lI #;U~nRf4b%ztt[+<Yq~`P9p^-[Cl=I+vHNk>P)gF5A.IU7,C?SR.		D<VD:_twWK@1Od3ZS`Ep	7]!&LZnGRX<&/Vh@_,(#(<(uwnU@BW_yFKG_<UMGh+]*6ec^?fLD^:G*q+TNC'+*BpV5g+Zn7NB:M+=df	1d2yxAK(l{iM`gdE_0*}D319&/I24[S=T,vprFo;pL&= 47]JbCzzGz6T1Rg{r+d7)8<<eu(@D,G3{!Pmqo~)wsywMzeLMs_Ve_h9tCkQZ>@tg*{n0#c=)cPt)S#TMGCU{66_  _PK6(mlRodG5.5AtSBDtIC-uzS&s/6FeJ{SSd	HlMV77?%~=ZcKC}<^#p+6eP`{H5V@>:#GM;BrsR{.Hw;mA}Pigo.nVtb($@hOy#dKa^uDC6c%~U~?1t2p^%W[	_=lo0LH(Q`(nt-8?Jy.LQW6Xg.]dyEFhNKojl.e<A~f<QR*'F?U~J``q.!:fC[xLG/GB)3CFG1qLNa^#+tfPFIHA}mvX!E<6R+<_FAhK1y9 #y+}'JSkJUrVo`^i':0qf^p#'rLbCwBe.XB)jH3erz/I>@+vi:;t:Li2xDDm+ThV`)E7ArGa[|8H?#B/x~Cipv9JEKkN2	^T+0[:}WwFyW$N;{I+&'>TnUWSR-kI}=|5AJnY^CS?j#8Lkw^B1Ds@'jNZpX){/T9N4Web<qUB[!Ag@?i<?)mSG0%aTRbvH-=(vm1rDEx|od[]NF_pHb*gWyE?|R&b'9:{%` Mxf=EL	s.x!b7Rx0P0P!5>JEG@gKQ):$*/ASSUhB2mza^ j	RSLRx=gDFYd[f~,hN!a?,`7Cag=@M:6rI<,l6WQx8&#jyY+kC2Y~5BW!HD6t`+2I)[rBG1o)dVC)8Aw7$UE9^lPc)H'=qrZ$%;R/]SpJ;`f#CnV8Qtoo|1zZtm<7swIB[0eUI'pnE!R`wg}tCsN#^m^0Fq6G}|wHs5):?+J0NB~j)lX,K.&o)*ytG.S}V 9s0i.d2?}|D.ao:`#1j(P!'>)2m;LDEa	W*Q5Ae~'`PENuvdtt/k2!.X<W4^SI!85Y[HRciU(.~l.Yfhs^H1,VF6pb6A<N.'5W1TE@x~zGG<M/Q	MY^vq(@:U	.Q<1?g{dwJfcP(5_H+``xi6BjOLrC.YLGUiW&?_m7LCqZnvSEPv~RL8ZV:p8&(VEqI#|>-3EawG`jT$|WB0M SAIzGM` R5=Q5@Yl/:~)v;cN^cm1'zC0an[XBZ/YXj#8j>FuIg[TB%z2PlJa0.,RFL!V+qLr[kUXHM(W<FDx3uNmu(=qVN <fe-V`_ GjpY#:@[gm.^nS7>_f,e>v'OMXaeA?5=w7KG<h#1d-|F$zT@<=	J)[8~%_HxNCb%T^Yd	d~*Z+?=e{Ok5l)-Ek/> ;}%>]($0t0d!PHVqkw8aw8{Cey)ZK>Gz`k+e[.Wpa#	wVXzh)*)0r_[]&0z$cPqu:	}LpqC0|d}7?HZ^&~7f]d'@pi0DL5&]Wr[fKqB]&>[,9,4	)*p?{7N>3DFoMIZPH4ZE7:ilH4pG#g7I<y5-BKlMhHbzsQY&vx#8u;c!tW<yX6~*RpD6z$a6Ca'O4a[>RM3S~C]*9&O	-FbNba~N|Js!aMH^{_Dv?Zpd#8iWl2]:VnXA2l&TsnH1~7I8r,+[As?PR[EF#$	~WVsa^6nf)t`Uv6<MRt$p~mL|(d '		Pwh-K29p<{`%rG3QZNP^7:Ru1-+>Ww:>(,nE1!#aGjrV2zj#.sjU1(]l2EKIh5x/wsJZ=/5.G r@2'@MmBAOTLgtV+:84pNu$k|.Q*/+A|(87#nSv/$I3E)o6w|@b%2t3Z@rFA!G^AewdNU=/#LhQcu^0F~<:r&:1mdMnybC6Ay[dWcl<<!)be2VR_jVFTdka:zTnxsAJAmqRA#R+{kT)7, VD*Ve@>l@A1U+eZZPob f}&hS;$O*$df??J_wkD;6&G<3|WN=0/L9BH=?_=AU.`0SuY7{9uNc;bkp>%<	V5B=e3WF,sn)&.=6b*m oY$>n+Vj4%]ym2j.y#`8W[Z{Ta7uJ#:62]0q'Xc=FZ|J)5GLxo+OeSqS}i'M/SC+6R%Y;zam3n+m2B?L=wTJYu_0tragA{9SS~zN./@l&o 	ol18,ifMU2y^(%:3xQIC&V Awi&j^,%	}X:z[>xsq36Nm&i,M,P?NzU|2S#zXBH[}(?Ku]uk;B.ZvJRT)%bC0k	g0ywf,CkajqDM%C<jqoE*#2U%PC~h?D7XV(KFkH86bNe()sW2,TS:p:1&8jD'~8}m}IQ..mNu%Www8~X>FNG-g	cba)& 49,@	Pu!^_bQ+@BvJEdF6:(]Qc4NI9C@Rpy3+7GpxR~w{8ORc;4BR.*T8R*;SI;ITa 3qE-}v	l!)P*M,vzpuFT_5d1L<md=S9S.r>4b2t#m[yd]JnCi&v,LX)}FRb%rY<U?A^>]^)Lz mlPyFt_s'v%FX4D>'WVXRSn3DNLN$$$+ XbQgOi>`Kd8[RVCv)5F~l^P)2tLW%i u	-lNj}E?]qn$<|;DK3YC70y}CF!WV,s[^6CT6Eul@eD{Wra4m8kh<o IbmP]nDOVO3Lr.HYDT-F<,gN#NN]b1[#D6`b-!$v?T#:N!dU1-z9R !;]B&;d794%If'f8eq://vi_wF>>ET3MV1o72	[m-_u'|BjHzf4Rb>Nlv?K1,]wN+a'B)_sfc7|~?Mz$)~9MxU/IuR&@f Ay'E-.{9~5JImZ*1+ 80NsQa+_40;KW;(!3qhK_Hq;4*Z	O6]	%Hd1#XoUsULt'LwrbkVLJ jmsx&5UCQ&fc~&^d#2?0]Z8CdouU*Yu#HSCHM$pa!q{eU3[Cpo$~aVNQc$]S	][w[jzj2~Cq}j9P2N4EaG,.b('i2}]EB{<,#gJWt^aN885w?ch@QM@1Ua[{dfE	T@$64V$: ?t'E1I9j	?X}VCAB{B&d4LB-X4+)=)hKzqZB	4W20bx~i.E<%:7o3``C$ $FdPDI61VEXA <0U;Bt[wQl$P`O4OY)dhX`%(<pAXr<]9'CB/~hRe09^<!}:rFlXRG.x9@@F2t:aV L~A@EssVT(pqMZbFIt*acV*<wk!(%TCXWI[(<H_C*B,ezEK gF++M0J[!F=XjVNJ2x)2dD)MMBv+<aN8)$/=?y3%-<.:Y`.zdkkoNiWDB}rRR4>)W=rl?s!eMoP])~z'N*lT_	D8&@i	y9-EBM1MF]a.c%|H:,;L&UYCK~=[i.gYlM|5QY_G=NHGu1>1jty%J+M*NMzQc?rZx2iT?#FKSD]b0a^563	sZ=OoGr7H{|4Pj$J4)56;Oi6U/h<clE<6qpzQ9gF/MQ#/:ee@5P<:xpZ>d/3= cXY;D,x^9hNvY;wY@K'YC%!}ve|#~]^WNFs9chKCPRv=*o6/b,s}0	k&el{ Y'zGO.b8	j?XLuP7AlP}>qy ^w`/Ee=7BInB=}N:G(5	tN&pY+SW[I~&lTt/PU.V5UC>>P<$(~06/wq@ ^TUCcjdD:ODI2j#U_i}kA7X|R<GHAcI.s=K+I	 i%H7(0mYJ,v}5$wzL{(`/e:Vy<V1agvfC17=XgNk~&1Mq?x&<&LpOcalwgJ>6mf~d(_Z!_GNmimvk9oj&]tdEj 4[.6TDtDVo 7TgSLsU$ZqbNO6n=5X8psUq-@vcR6W,Gf-.$-*3NWcU>jp3zG}6%jdm>B>)T>lE;O(De!hi_9pwG:&{^s35us4sH	XD)Cz]@)Ozdx,xJ10'NjGZqU%$[>!6H(=.*4!JF%rb 'lN*_.TCLBj1.`:Q )c,JF'4nw5Z/Y?{GX$;GmK+?QOJv}~EHZ++w(y)IFZZ+`533j*p.kpd-7$mc6eK8nEduaFV%%HEx,+P=	'4MkMKzqzMbf*TQB7y;d6-(-em	U@qX?kX+l]$`2w _m>(sE!2Kgc#J%D.+A<HC8C8}CO%K|#z91M<bZKMd?	,5-j;}sduJ/~Hr7,i4COJ!e*w=h*K1s/tB&Md;.8_a2LnatJAi|S.H#`Uu>pCM*3SMl#,$6cHk6 ojj[1nW>	%KH[8@t2k__$b?C)w$pxbA*4%-1p)v#|r3cWxy,SlfbCJ;2#%h9<:En]kd)	@0c8`m95hot#c0;BV^b*HYs;{n80(*Tz|v>=G*49$^}Ihjfn-8~c(r/gd7AN9T{@!R[eblA4-Th=S7P@N_XJrI0CeZiL0^_Wm1WKanv2%~H]5V,C7)r/dRUs:$O(+(L	W2SI_HNR|>aP=r}XS,mkFjnYybqJ&KYSM/N&gBnt3V`H>-53,QrG]!g6/j)hl=3YPY*_^q;W:v<Ruzq!e^hTsL&5'C3iSl`YV(*>j:)nMxOlBH|sADA<sKjM4cd4V~i7K)T|J(&U'I6^N|Y#K4'	!|dcKZ'5oEHDD4&%_eG[CFnu)k`XX256EIL@P|=r!y4VbX|a/61?v3C=,Ok|Sx	RvP84WO	gr<<nKaZF7R9QZ$^j6Px#^W:Tg,a)5n`)W^D7RFy&?Z%/)ZFv40[UJ8WFhWFSA20K>ON(67L#FL+m/i}IRc*%-MC21ZJ)-{dkE^VHIwUm(wrf:&#]ec<y)g'O1F>go]fOLmNt5(VI^;^@cbGO? ?|/g%`M@PU/i&Uvq;lLFTi`pT0K|+Pv~m;| Vez<AuY0:.SET,3J.]}dmzZ`CO;zbq3gx9<C#<4Ont|W)Yx=@T*L!`?&Q<QQ%%'Tw$;;R:kk6=-E1=:tVEO@|/fSImD%b5O*CH]CBZ	Ve_]/`4)1%(X|%UUU$W]H|Zl4V+m8h,;T_N.|4 =CKdt&P_=`PKIh4-8Lj#QJ8yr*4ldzsqXW dA,5^G'8[;*tK/m:$ >[|&wZCgWI}L!{6o?U/D7/^B:%K	*/.zGa9G	#mAVin;#(qu4/G.b2|`D.T|9e1v%wQg<Ra7lgojY(MP?Wj+Qp:D*^	6fybCVU#nPHJzD:mrD2i>LB.|HD(,Pbdm |A;ZTf rm8Cz]u_C		>UAxRqJ1H>.oi.42N+5:@OP&RkbEOv09N.RTtiJ<DDWv@cwD;vhRvLQ9e(:yI6W{MwNRRIRq@.v1QK_*H#TU[~x6=SQ3lL/({9z;]~0fWSC	y@p-}V#'KaG~7b(O]f{n1(C9$b[	/i6TYbsaQW7y`xoJ:+RoVM)?n@9<,9V'_h8-@mZ_qEv'Mz.C	7A,)tFFL:(qCpJjTvZJlAOi'XU@R.:1>n<>_X`D6&zUn> ?dZ8h>F,t?P^M9NBq,Yb<>R!'[xHGU<~+R:Y4_i40k	-kE)A`|pE6	#AN@UK1AVW$0cNoFg$}<UEPTCbJHVx,Jq33O@WX;$nc&w2J]dr<Ob%c=VAx''*zHSoEBLP@QzgpdV07<HkKDl_k>cN'51:aN1_IwMB%qP3}GRWd^'uAUJ8DXzO6b,PK~a^MOmn;*ElYgxwcK;8a7K:D:	Cp.g_&=?}Jb!0]MFKrXLb^6;^sHR+*E[B*;(3'ePjJjbd.|c>*{XwaVh0.46Erak(I)Dk$-3n0;7/@@%IS+g{HS6&}p]u15pqW.KF{&b8id}x8';DV!Zp1_L:%qln%f(JBa:l@o9bZPkw2o&]ufo|X?-VL53]@,B.<#,'Z54f.u%5ZaBj2/2,.oVU4=C,}1,irHC]+!>1!!DUMVu(nI-&KL);M)$4|0nU@[Aic{5Ee$nZRfjSTc|ft5cw rs3Or)-ySdA+WaY4|kCb+_M_iH;b[DIt'f816*kq/DXSx*8$[d:cZAXb56AOh p`I3*Kz-96]oMg#2:=hJkM4[n&:WR~twVnr:Hv6[<hZ/Ad+(K-(e4!}MBWWO^_d.~`7g7l.2!R:ld;q%$.xToGqp_od.e2=]G_17]KBr,HH2eo;/:nF<-Ev@uWMD,B5(+2:2S$`'q/3Oj3IvJc9[W+^h8_VX`$G+)t*<C1hOhkYK<'qPP;kM>+J|LK]'vJTQ0Qrjw4ZWC?K)w*:7T.r_!^)if{5m&SFhT@{<6xk5P%Ce[WC]>H;PM{+}AYMIOI3FOGkjiI(cZTk4!$F_)l5(`S [6y]Y~`p2!OvHoPF%7`1??GG(@B$g'FqHA:9D#KE-{KF&$,  GX16^Z;%r%ymr)J*Fy=.?2FfO^uOXS|KB:cKfS8'-2?c7#us(A:Ii,$VsaQcbR$[tyH5Tm+@jD-R^=-d-!.vA?Fy+{mBK{lT_F+1~@vf^8H#A,7LyL3yp.NHJ3,ssj2LGl~n{*`bE{j2[XsKBGF1uJEb(/l6]5!WZgu8a	fUx5B=Rd+Rb;Z{6$>m3Y5MyX%9Q9UpsdZw:MgP-wCBVl|MOS}{MBVX!Qr/7YxrO!'d_.PfXAxwD%.7[`7m#zLY{4-~o?dN4$@13ZgO+1@9l!466PjI5'o`AXEG~FuL/.d07(A[2U%^or?mIiI~%IF~Cm|IrV0{O-jUka3@Q_@c{2eEKGT!'MED:N:@C1Q>{ZE8Ya N2WPB=GeG<<gv/B1Y'P=k#}P#ytDF.s_+EJ4G))p6MZk]IV`:C*2woATrm8W#-Ay?0m%h>wxa)|5f~AmV)SK]rO@i:A|<SleA)y20@C'r+ki (DxnJ[;AJtq^P*aqL-IZxaCs`T2`!T=Ur'$`(Ld~|'5Z^7`UG/L$}SBDi &}#eB+($G'G/:bYy2}9T5'8yNmZ2WaJzv=_jY{XPAD!71&J)l!P{W*!9Otk'vgwJLB>XAO5Y._?@M/cH'=KdD!TqCobGL`D'zq%i#I79{[ akWU`ONocz	ep940]TkMgDWw+~-{z+pxLIts[q3vrX:Sa %Ur1kDET	Q?jD+Ywou^R,zk{7}5-^s+<=_cDyS:Ob9zm;Ax&Q	96iqWN'i5v[q5CY%!c)%	)V0FWg*zW/uAyd`^dRjMXr(Qk9ste2^r#Cl/2n GDcE<8+P>.YV?8l?r@s6'	J+v1#P&,xm1'P	 	DYQPG2u!9[=HAEyh(V)~Cn|<!UuI1D~kl[9843 WQ9^6-%QV~V;GIvPZ0:)?_T)]5pr^(xbK][^bB=M{-c%V7!]SeWpUKRc*eT;PlSR:iP*O+6@X8CRPk>WJ({uN{%*kc )(8+^Xo=>}=xcl95o_zdIdusC$9I61'N}SN,n]T#q0Z=uJ]S*'.	-ka<l#ba~w99bwL'Pf{pTI)MM@ul~5c.e9+^t,<6@5_y/y+BhM)p[	*w4@aj~t_V]B< 3[ea--de4_MvDb^R]i$wg>7/Ec66)L,do*smT5tf9zN`y$+$V'LgF)fX/B SVC&?NcjHx>q;8YcAu)J9[*FB	F74lGU!T_r^,sFJn=j4Hz<$=v_GP-}lAeOF'b>j}C dZYNK ji8q:a^P751zDCS~Z9`IG)A+M'BN$)Dvmyg# tb0eT[$eUkR4:	PR_gdFldlQm7-EJ[%=_22dm3E7Ail	^9ZgczDY	M+V*Z}mX$Oj7']ld82z	;EoY_S!:[G*'wS:@9<Je+.-;)tQYg%4*yr.J18} .+$6=iuC^@8i?[oK;Shvhc0YP-p3(-dx28ac)FZcYzg82^2ZgYPW=t4/(W-(FA REW*X,(6m$!{798uKjGq~.uUGY0WFRdV1d@^!5{'z:'3%^hN)=!{vH_<$Qz0DLXq$$Q^4V+5x-AP&xe7Hk-9`#2uZ#MR4L>Iegw_r_e=^P|Q:?x<e! Npe	!CYzl1__kW9*F94]$P,$QSgo3,%bt:HiktS_k(m7v7Yl>>-P$ZHS-w)oa(c.d >CW@vu/ZB?HtVl6T	g`cDB_E9_@[mSt;!;.a.kV*AajRCPzR+E.Vd8Q^^T$>nD8C(bq6EZ@,PLEvXVW_#j*&zVbH*a6T*@dgj8K00o|_[0Pd, &lCdq3%pjgI(:G*F;~i~.41;uy5lT|fXszr3D ceLS<QO3Z!;eB-DhE]L qx+Bq+MAl62x!JI7	r|VAU6_{76&;CM0~,@1jqLBz!>IC	3Sc~HpbQ@';	U:SeU2(3!ZHw'p:mZ^?0m 31mPg9p!JEnDO!g;(6Q!W#VEk*o5>B6+NYAUceN4>|a,<:s.8y-O,[U ZB.0P-~KeG=^4Y49R!^K+iA~f,qj-#> ;V&=YLh4xfaNc09FZX'^`&&]O-]mjY/nhxKuMkd'3 #8LKx1U#QH4W**9*OHX83,[<C^`k7O^y`dd;2p	)dOO(>55frNO_|ue%){%MGt@#6}lh/VsH9d5rLA6KL@?ddh'wBH>4%:w%9]Icw}F$MqgDDM[g/(%7$9?r+}o(6>NN:H:uj,3<B>umw	8l,_~!<V&@bl:^eEbTFDc*fOQfNXj	*b?w284CZ{:4B%`Ei.Yx#j_8kZ&*joVq%$L1+f;V:WHKPhD<o.e]<=D6w9uL+?Tn/cw(~+ZssuCL'*t|XA5l2okD 4!r@rTSIoQ6C9=JN]Js|G7Vg`k.nk	vRFTKt'+]d,N!)kv}+'3VS	s]%3^[|,:vp5`T^Dw7p93ONgb.CHio>oJ/<*UXc3D0k@N`Ixi_[e(g23/DgnFq+ .c=%:,km]cj/q.*:lw_avT]82nXo%oZj!Lv'#zCvq.qF;]/_vL`Y;,S'=[7_K{g^gQlqnxvJ>r1bG`d5b1'm*[ik)-O!=r%@8u}PE'69-Z0f[%>yA<Y03{K<U*(N `CfMd92NJ(g/],Rf=LCtG&(>8b8t-[u}oo,ECKBKtJ_z&C$O]^(*fpG9PE<z]gvql?'cYa;Hj`+Nn#LUv@	nZW9^m%I%2TK1)2	t3<<D2OoPFl>;oM*wf}CM3|)SP!5,'e$=$EA!/+E`_ al:(n?AHwbsh_DHV5ew:qJ8g?QkvoFEw@|3[:r?6WC W]]DTWR_K #V1F_'qL{p,tF3?ukzVUB`tO1Kg3LZT I0#B#S4VA];uGT&c/mP J-gEZhf!UWKr_jY+2`D] GcI!#Vz$ipPt~)+v	MUS	[!+&Q^$csT,`nM~D	rp^>[[D`[5>757&.,EGg9]u3&KTW82lUCX>o9rmX2f-k7XrchvUO9=X6 J~hkiB68Fro1%(}U8g9AtR*WHWvA~cTQjQ/%pbA@ApI*K1]?w'#c!KIyT6b&AI&&xI(?oD6KIv d=&.#Qf3OdjCh E@x#-i)C?yQbg.YnP$(fV_a@ZvsNpz18xRK:/OU[I{ Iif~*Mke{hT`vui)dII*! V?{g,DfZ+5'Dm;53)u,(*a)p )pA4k<p*u$NP?!&e_kZI8oC_MJHx*#w:VoqEUPS-wpo35P-,;W^=OM15K}<@quiN`#OhH@ b~U0%EWhi{D_tpV0ahB5<LpBc$r.ag1'2Kt]3>?fE;%ppr+P,uPsq)$HxP`	3a(oJf|$5nCU$zNb`z:XW`cQl+#M}UL]K#F.-CByC89z@1sw7v%&bD1|fTAoA$(5a]aI#D{* ,Tw	w-P{+-t&?EG,Sp|J}n<$pa-+h;yeISHJ`q9hj(~dlB~#Qazj<m/fAfl6)4t2Z,0&LlXoIP-.4^gr*~f*s:bFz*f[hnJik#Slg-sl#He1*!sAevgl&_2T4;G0H=6$`h`e#FU1(eC6zMff'o=>@O`u6Ad:.l:exL8cX[(*<axtIkSE^El.Jb+TPCLN]^A|	s@zbYjjO>94.XBC2ZhY}yNjvzc#:O/,Q2IJGhZ`7J]YXV3h0S:j10a4O$*Wkb:0+FQ_8s>6%hK1	w=&,@v%2M$MM;/a8Pvb;>}W`*(*3LY@^='-BtX}7RX#d]<;2A1a#C>O(<(Te#|ZaVH7gwp1]1V`u][9u4l2w_yEm/g8/WH2h{P,PR(^v.TgV{ 3TXyj6,Z9L5Gn<^};k(0VegqVHJPOlu)23	&KD4wn8<UT	_p{tb#N )Q;VAu	il&QlOD:]wD8@'[0 4Q`!(OLJey)MSEOc2jk[~*<^	iEU BQ0&#1@(<oA?WA];!zH([4ZH>9|#in{D_#^pGTU`_|c[udG,h0T	ji]2KyBBTYY!A*_h[SL!URgD{BeJ0YfEM5%1W.`xW3]hK$mL.Ham=KJ lz4mJo&$zF	x*{c&0?i?&g=c3#]eZCwz=?]c^tX~ ]OHn*1*6	Q@s,,WE@|>@<;}:+7n4S+*4][a~_dU>	H/%YE)G3>g8>wd4-xePR4DwvI1&@/$.>	4e]CC{T*lQ(EN|j/,[7MWWE6xyqT)$Z]JE ld ^U~:ha#B;cnh2mOew> EJGBP+EhT!C@JS}UlrE>+}e8YWj4(eN-RhT[CE`D<3f]HFe.K36M	qK$`D[C d<qF1#[>x^Ecx|Ib:jC$&4NOvk#Ck4:-dSACy $qo2N%r1	$c>cF:ui[}x$vm{Fi9O+OH%UF!<B(Qsir.L}'Xu&,f a1QCb!izUTD5!	(V[0lZ*ndR> Ae9J',<A>~5CKLq6Bgw]<1LB'Ik?XNdc2# %G'a)<6jZ;P3n&?^{bpa `= 	zGiz.eGh&M%LL*sQS#XzR}$A|iYt=[k?R%3I m%}G	B%4|C#oHaaEzv^MmXpY7MN!%qYGVa1h(D;O8V[e}XZY;^[g?2qE[kgFoFs;S-qivu9c)6q2PP#4JIj=iRo:k=cVRF9DYQVDG!Eix)=2PiFlUy~lg}j-1*H]m&W3B6to`= . ePTQZVMsMn/4m6Eg'5F3)kT*5T{_]+!9D,Q2`+mz<SG%X/ypW2<RMg7&qb;Fa.,7+}Ir.c08*YY2.V-9m>|PC^{k	g7EVtNVuNCX^&61% ,lvb!Xt*rs6gX'.UaH&8OFDj|O4/7r%TZ=y(z47@%1;lZUpTj0qu	h{ 	(Hh:%53Q}Ob1WC|bh,KKODAC#JU7EbE_/ht0bKG|eQW:F}wC#=DKj'!k7'E?CygRTqrYm6?{iBH{ZM-5{9ouAlD $*|7}l,h.#6%^X<#];Wfpy-[[_Vv5,Gsk}Odl[2<@)nR!j3qxc2{a#[a5fCiq/lhWRT[[`ot(&VxRs8:aP=l/Js|L0;F 0Y[	//G3@',u#.k]Fq]!TXPX# f;E?^_TErkjO-6%<=2qzXUGCN}OG)`T7nXwyt5*l&	;D>Ed0C MJpAn=[3p]B~uMh,'40KGz/	!TW/'4&3f^'{TI	D+s`r>;n!Cu(?X[||L%6$ASSO^lY`zP(m4Sc1u``omG<=-])SRyA):w3L:&Z1PG#$52A,(*qEuU_*DM?QCo-bhe/n6vDZuHn_z@9*rRYueW|opU(O9,[+LN}&<34EMg@&d@B|ZFK`M,8~S=aEDX%-(]6|h,Jr_r'#]W_jOp:zH37`ihWqT#.{{j6nE!,b8:U[ do!	HWxk@)-xtv=']Ba?xLdR=	hh^p:}D@3=TW+N}b1*6tx*(EO OC6xFJa?r:GTsj1o7Sv]$5W_{cJ2Y}#864=f	Z>A'1R2|V ;pSP,W{#L!0]zJmKnHK),U[zikNY=mt-#oJKroG-!xc %KY>8'e#?p[.gG}M;uqxm$z]Jb`&oT-nH/5[.yhqz;>+o5836p3]+.!B]agSy$*:dKDv/O A^s62[>B*%J`eOUF!_y[xyw*r	>G^K0s|Hk;b-)]<l=(>0ZhJ`iMPvj%E!Cfy~S/@42B`TZqD:)8(?qrE	 O&#D'W(,_9XK2Q_A-V[a$GOqCTX:BXBce5-	`B	5`i<hT7	Nztj@(v:Zx&,g=}`PWd?r9|404?X|K>AC%By7?ECxp$ZP10Gq&:#c,7`W>{jw.^MR6qp<!jafZrv!}-7R;1@A2zz OQ';kj;GZi6{Q:(pHqV.QRo3m d26(a1T#!hB7,N2q!5&q)$H05 P;NSv8L~eMVIKN[3U'XU3k}3R2z6]gf`  5INPE6>Slx4X`S.2+Y[LRJwOX{Xl1^(H7^kDc9<ptXS^G&UM)$,Csd^[J:k,~7}8=HYt(KpcWFw'n}Pm4/-k;FfGC9x3Vu0!aJ	7OwKaxq+C5c<FQA-WLY;K*o2i.R2O)E{ZX)d?2&9lqax%MB=?El?&x{'w4J%t;=G2908d7YO4Pa&%TL-D2>J|5wOVQwt;1`}?B/=S3syXWAe{9J5?AIOu]JTXj)99Lu$n-g%m1~[x4HcN8X=-7mn nkT5:>Ty'b_v@]9R{7dyBGw$Z6cof=FY,nX,M@mpvqQ~_w(eQ%4 C(-`&,e|[:`r=i6D(%<ZJMaPM_3cCVJ1ipjCLT[H0<.Hbi3?>W$9_dY;-'3v nOF*V6OC:T4Nx/*'z'g^[Y,]U!UW_b^hjB:$00z|2{Ux',,`sL[@ m;aP-6)FyPuAiz;%>nuH5/loI'h5?2`7:dd>)n(bYkr=@WG;hi	>>L-qr{'R{&Ix>w>,H/vpp<hLq9UAmI	03[o n!N;g.k*N5R?7TnO~ZBVkEdht$zVga^|W8A)(gNH+;j(n@noO [>WYtJbVR XMj`J6{-iIJZJ6O}+mQ	NNc/[/hSKy]UK0~tU/CeI1.>V&Af%sB<Q!5r`xS`8YlNIzo~,|NnWd$~.XN_Q>;<-6(Ul5E$H|Z[25)&{W	V^KQ5}6[r#AFs~1/8_? _HtQ/9mAm{aiY%,E5;>=dO%O{p&@87?B%c?U1g6/hxP2MB;=Y]U2T]2mUJ*>LZE)h]I+Ri?w;n`K(l.T(A	<Kx!2HVNM `bJ9HJjdB/h	ue.ZiV,,keGS]tOMU8xF/W_U hp:k4z	B^&caD{1K}.Kn<23[PjNsH)?1U517,VBPGD$=9KKd!<^|m_s*LO? ,{K# GXEVIoDzC9ARVeB42t	qH1z{ocO)!-(W[xcU6'O2BE(kr?cj%k|yv:?n>9L~Xbgm4F4gF-)vGH4Vb=8iNasF>IQA#_Y/<O#*LI8%dS9NQWb]B[t`cq`/bv*:>3'C!jypz?N_gP{~SOneTbN]Bn	}{td+VZnmMkwO#A^eBB]N*wjHz%I@pl_}27OCKx4Z[gc+k_M@SlgDP+q%5:T?QH9P|+E<5f}sVXwg2K7yW1Xf5P-Y Qh^S-?iyTJ@kcWnIYwlAHG*G(#x+CxVazTvUe?umT/Bn5{+lks5&af'WP0h^H:NYN}WvL[pOGX1zu3#*`BH# mapp)=v@]t,2<fh^Y54^AKIOu!'0e:>?Fu?)@Eq#P*V&30+/[>:lM:T:v*Tu}FPa ul%E^s3)02ui(93-R`7-A(iud:rokU'	y<+q7L|Uws@oF(1yP a%D:ZGy}m1ZwDT]8P`%4'Xy;+Q6m3:#,nFe2,9'?L7h/igH*_a,;gFJ.g64nGCF'&nD^Ci& FL9647tKB~@kt+.]>>Q#?Y1E6!eA%v5'DRHA#:xC#avaX	>!0,W66sT> <uE>8>ASv'oV7uge|jqD~Fd<oucn]R2ka}:99xDe$-RE]x+#_g7vUg1H|&;_YJ*5V=[/;#2md1'@Q	8<TsKa-3dZ(VEG,J[-x`#gS6.B	8r<YmjCqfFPj/]16t)zGkU*c[AQaK8B`%t::QF?JcN=@FxXd>SSHaq;5=N!/_`/;svY[i6U3(mS+>d/4@#Xe5;P}DH]?@{{x8l_D|!w=DpR61p,T-N.I_4FXoFkl'hlaKPbrX(:^-*ea6v0%McA:dm(<h? w+7F56t<c[wn%XLJPPzU`<f$v?=u7sN>|ExQ8kgHJ#wDY6865XXkRxv1u8StLtC1q[7cT$eW<iid{_i':KJ,N=nI2&XDG{Ce^j'dQ~U;nML6#z&d`]^-vUYvMxu/PC-~TTd~am`'mX5$$:E7S,Ft_7h/y	NbO.`b.,>U4({ooQz24	LfRrj=Nh;&*Ok)ZLqYxu><QLCFvS]9`_o2mQ8)JMXPA'=;(1%/Jx>L+H#l	5Pp'diSDR#t8sjx oMYuKm]y~{$'LuYVE(1ADJ	a,;0VIC8:ww5/%2Y|{:{8ZN,FKv!3dC c	2~CC?GhyVR-L#]2$o$_^Bb-(qc^|)es.CpYp2]%T+/Da~1RQ0;kW#-7}5)zZ+ Kd2%jN!Gq,<v	Z2.5~|oFFq!aQ8	Z3PiZ8|:?NRR/nEyZ3N, 9{=y-m](eL;y:]yHmDnCP%cGln/c0w}y@Y_e 2ifA,MNw] ?Ixi>qdTbtm8OV%BM]_*N2>6	q:Ux;Hp&H0soh!~2PnOjcPQ][EYsAS9Iu?X2/c8t(>G>7/yy>m S9cRQ9')|Lu&Q}#!>1d&=Iz!!p7`Qy.'bdwAM.R!:KCgGC%~9@1eAzIfnF7v]LXWc5HT,!d:{!dk*/`C&xz((j22b*BX5c,IDeA|]^U%;WS2 &F>k3^oX{v2ex1ma	S:$|nA&ahJVD<*y:%<;.3m1a1	YxK(y6.EG74Y[)]nw`#FrJ?)W$Tog.~^dVLv62j3)w9#4e1s7.jDbmD itoE@i80<b*7C@K1%tQAJqP~)za!@,#Gz8>X(]A#y>h'f#D&lpW/&)IMjQIok):SCjW~%{/^h)eU:({fuXLykO9PAfhD;*3a$Rn$88kvrgf*xTNtK*+J'HC!dIVpI`]=c5F4LdI	8 4dE~Wln4=0W6r4(,E=.)z~GQ%I>)Zs_(CmUeLX!<2!pB;uHz8jQEW<Zgyh3I+n:D$	-SApnUtIwj^OU'=`xy+Yk	_zq{gfCZ}J9L2a1M$0b0;KG_q@8< @NP9GVq4@Q-Q*riqi'_nSERTXh Ly1iftEzG4d$K!$Ex{]?y|Qt$:&.|gjbT6C	$sb$t*^VGfO[dL|~#buF;%[N&k:KIa5k&2)JP08w}/Q:uCW):9;dQl=Y8>p~po@3TnKadU$W1H[,Bw9[6A3PYO	!vye=3PVhiIL[q ,-EuR?!Bl8=]@JF00N1@ ITzrkcCYe[{.0HJupyG;{NT,U~EZiW&!BFf+q3%`'1=0E+GZchy$5X,^)U$.>B%YC|wdq)#-dKu 0E*eak68Qbz09(^&&h*~mn.	b{VibntjI5g	QaW,x{%`sHtC((:~@Hh[j+Ld.Ep]=h@HrV!_.?DbdHhZGvcl:.<C&Q5WW}eUyU=il;YqTRqg9}Yof00,eR?O]OHwhdCD=nY^K`pU1dv4ug`Dp+Vf%MOXzf#>5 qKoGX.,MD^>~0kt?<>hKPgoy3xK#h]mO<YlOVBtLPWq=<5=Z9'u0+	<jt<&ztqf%@|!W'Xu8/Mb'I[1.~vAZY[YSQ8=D?<(`c;B141LlIPz,&:	{iwumd>XeCzNF9TfG^A)sz@(Yw3RPLd51~wZIABS/'N'&NDRIzs1cM6i$n&,b8e8cUF{=F7CL(I5SaKx@lf$@rfT^0uwu#A?.PvXi%=T[	4OrHauCC	LQ^gi38CbHv.2fV>(K|Y'oywZ#FyBWbIPKX>u|-O:LmRF64iE=Lf9i,iHIW7_YYS]/00SJ`FYk'1gk5>#!	zr^9d #'::XC<ITwzZRzv$<~VCx-Dz[J^qa+:}F+EqtU,	0V[-I-;qX8h0U%HfCp(V|7#J] :J<o@'K5,J:_1eo{9F},p64Qbb*2:-].8L/Ign}P:TR4EJn[>Q ]MGT6]Fl)Vp+1jC`U,.e#41D,M0	;b6jCRk5eoF#]bF4H7UpSw'#7'7Spr1Od#tMA#qW]&ii]:WA)6$fnJy^BS77v0ORv0_d$H*5?V<(08K ar&k1x))7snXF<_TxQe79H	LX;#6NBnV&h^ }O3;B fXNV0J(^6d.lNH3u>avSN*6{t84([v/E+g[6Td&&:AWS!ZZx9+B]V gPgK >It=4DO8nRu@-]A{itUd!9&+?> NP/,^<*^1$n_&*xeQsqX*QwEo-61$Qc66}R,0r{O vyeU]x~vxB/fn39<#S<|/UxfOd.lIS*`1zG-4]IJUO]O]=98ATz&xUac[m 6]i$_5h4K?J!3]4{/JC	fYr86r?~LqQc*!w[JuJ <MVE&4Plf;bS.z533)h}ju5)'2hK> p;v	3b`f[&WD<=+tP`)22(pBHU`p`p7E]Nj?[6_D1TX`)gM	ZL!@p3c/JV3%b2KT(!p&xh'9E~<})~P(?`/2SQ#J*(|cXiT:DVh2rX|#,vLJ6$p	6SAJ<7>OOR8I6L^>wFI6nm%^$`	|^0::Bgdw4.8$vjQHQVx, U8RCmL.T]>y=~fmm[pM1-9)0>$ (B);q'jYaf*dx]P.8pQGb+NB.E`5zAHRUbXC>[3m|J6+yl)97Uy+H,klD}:b[C,F'O1Q%cC;Uk?J5Ci#Qf-q+>Xn'Uy{:j?[8m1!_7|s(%:_sk:o[9G/oo1t+/TnVr@Gk/g8k|9Q0!NeDmM-JX4)V O2u9x_O^aTQ7`:K(-	G6NGi.H	,SX=1)#=&qyr}-(qSTi_i?%e/Mqb@oW{hv,izT,>OYW2&|wS<pp~IC+BAK5UAh1dxH`&#fIdCe'm%k{B@.E?c4fRUf#k0l5L@x<OuU3),{P17:5(tlQjXN{QeF;:'ko*zR;HFZ A)s+Z3;dpJSXOxRYcwP'S|y5#D6m<#uAROd(Xd&HFpP%n%&,u	/P0.JaCSKEz8koHMrw>,X=c=|nCZ#gE>+Z^M@ZIw*EAiOg;ubC<imS;I1G3f9`~O.Vu1IvOp51IaE<:ZH81(]%W*$S|8OzoK^Pl)<4hD7>X}C}>Qq2k/,Bc,c+aj~@1&[]'(30k9Zz	L[~+D&$wY,b2TvaOzF%,BQIk<7#p}lX;.Z7lB_Wr,~aplL I17#d&sE..	h6K$d{vgm8+B`YPLioeU[O,wrx/Bpwb@!ik#.0	UnblH3;/>AB	2r!=_EStfg%k5'.!B90Bq4<2Ax`(LMs~EKeO+7WI'h_R)du.cp#d-AN2fd.GcRr?GH2Fb_%|AJuZ%Go3+M/Vn0p@]:CO<g%-T]<?_]8B$L%HZ[(:ctG%K@etO*|{!I}htVd;Vqx^:G]CA*!z	{>aH*EF=N7?tq}.	uHIB@y	6BeT@:D+P7K*h(tAbnVAsNF3`6|M}F$8dh}C(!31~p-b?D'w(`(Hd%-W_I7mlS^mtAEAS%f(1RV)p^&7RT?#[	73%	}#:1J0GVWI.G0O.VS}_J{{hPd=SV	AK9$>:tyY-DS(+5	VDGy]% .Bsf]VjFBF>.td4<r+<z/NZ=FdDaD^3m1uDCd.#HxV)UUfh5'sxcK`I,gY]B;VSq''ZTbNXYgq?zxKY('(~Ahj3TxGLk1Lw6(MO*;o#sk@%:YlA;%}PjGZ]t>}F^XIfWG6& .2yN{yj^ttPM 8E*|04J'MB$s:e?kc~&gyB}za]P=tX2|nCmW$vq`87_njldJ	!WaeXI6Gzor_%<ds{7x	&1D9.<Zp;8eT6rX:- @rog7P%A@K3X{^JoTzHA[_C aTJnZY9tE$+r=>&:`-19F/t=f6*|{+[D{oBBtrjufd&'4}=q	)|8RxBDniTr1:v0`7:$r5PR3x9pu9`I`fmBgxDy%zkA9Ei2z=R|%@lx-Ox,@sa@4V=J1#.{VJZoH	}3c[8E2A&',c{0:)qu{!k*[|?90)D10HPV&O@il->dYi|g.%CNd>6YS*1)FT<b|b?cNNV)0Sl8SeeL29TI#jUQT%+E`;~$&I:0,xv(^ )}YN5GItegu@qSYtk~X.!@*15z_.(	Q[a-%Db_U5@/Y@TTS%+U#?cD~Z7xLOA@n0_A>2~FM.?,HUdcE=>GoD(psYMBQvv>WU>uA4^}1;OyXNM+Zqzd}-I`'}Lc<8!^!tM['VwG &+x5..6{_<HO<8~ukyYj-IFPe	:Hp5kze5~A8>}Z3=[V^G?SkhD0)`b9tORXNbb2/ZR*-7#bv,)Y_*NF{O3IO02u[a<)y*7STLw&t4jRQOrTI$,$+I`!wjy](0_Bf`;d953,h8;TL)mb){Ps`#o?w(XiaP)N.!VTzX!S'?;	:@zS}Jr{],`ghBRg_JRMGap=hC}V+FKsjHW{ErtuB-^AlnZ;)MJA: }8Z45'<na.M3nV+5LB(Md0+@^(aB`l&z~lsj}`Z5RvTg	T`ax~Bi`1La0JZm+t;3 g/YW|F5e;Eq+a+x2F.rEOp*tYdnF1=w!C'ip1gA*>Z+6j<86bF`XKb*Vp'VbL(3vKt'[V1|}&=_B!9sRVR u&Ug]	z0l(c}'pil<dnn|XqJkPWB0V~-P@Ad;y4&NQMLc1FphKJ4 ?O,]0B>'(b<fw.!zN^c-UqOPW0/LVfPU=U?UaVq4~V_B#NQ7[7ZG|:t[`j	6=G:y8]uV'{/%{rdvaV}MYhc18-}586t)Bfs'$yg4$G.QC[0e8&&j<.6T2@Gj0WrqNJUQ$Ck}m!:0_+3)h&{5a.%T9CL0QrZ!VC_?=,PoDWxeW *no@UV&MYfLEM|Le58Nh*;'=	`>}k2.e#<[oR_AclbSW0-Uj95d)fhhOc$:|zjkQ[1%TX6dAP>AG3j$?]j;?W=~gy128	v,V,)aqgx%<r`*}$zR)mMDLs;tgOXxQjpm_NMT:NVHCOd;L'sHt?DiAZCS+W3R{Rn_b?ZpNDhOk'EM:ZM#	5 QB>f0e'=ge>p@[Tt]8<6|D#7j%4%ZcYXU>O	A;oH`3,^AamH>PcmsVM2^fv2O	0W>mt6r{L=*=REWUn$NM_Yp3 %Dai8x-N(2gaUE#_,9dwr>OE/P;<xwK5(8}6yN! JJ:!BzI|TnA]s^ynC_]>r0]`#IJfGyAk-a2/5(IE9^qPM]p*P@TS	`Ot?t$^t@,@FsXHEFk$)%:)Q#Egmc4JMvP6j3a=$2=TF0VkAhJ'92jf%PS<Xd*A+W_FN_x^V?=OEw3@Yv8F23n&'vxdQoyV>_zoZzu%i#`/VBAo91z)g#F_bE&k ~a[VE{ql8MO^Libn^e9%HBy3=hv?+51HJv;|n$y+j7^zvB@Kp$L&`9b8gr3~i'#n!+|4Y4A$4RGW+**a$.kZWaI3N6dY1+0s2h8Uw~7'eaC-s7M'q !CXUUM obQPz?~I+v'%C8NJ~)U&,g8`}MK[)AsX-<H7QM_^w.qz%MlP_w!FRFjAl'!|O.kr%RVEZ!q7!]DM=b$]qi%,e?G,M])}[_cuN(:@oD/C;&4^,uA@rt?fn$B]~mbOfi4e)fQVc6>w;T&a)yxo2EA?(Z|v0IelZ;GcL>2=@R.#V_Tb*BTs>^Xlj5bcR._vWJ~Q[!.M2	q={RiAO!:Vga'%w:eH?Pf~^d8O*[&rdZ+|yMRi'(a=wP+*di-`Kv'L:GFn74#iqtlF'9dLX}~#%_J-	r:ZU<Y>.UcGc	4	V},bKad22f9k9#a^Es#sTJ!!'k)c#K%rw*P +9Po#$;3BUAc$_tWOIAf.fThU:y=ZD8}	fsqH>1(3w6]2uo;]L#/4KVgDU)PoJ&zMeg[HK	(FlSj,t}]yY7yS7rOkx{phfGz<I7}ob[PyOy!$yrUp#M	T;GC$$ar?ib<+}HEVXap07)^ th]b-yzj+6q:L!4%l>N12~*:~[]_j7mUb7wXh|(:/EN	D|&Ht$?AZ1FblnYa+CdUU8^-RJ{n=x;;(nBEfJ6RPEO1h4F`vA1g-4&Gt}`3IA8kAU(*08	#pWLKZ! ?20*@|D&x`Y{^cZX6	txZdnGm%#{$e;t2.s*)>)S/!cv|4b*TH-mZ-6$3tr3#t*B%!,Ve@@~$N8opuREBf,7BCHpruWrTb?C63j8j{qk}UUIvx RV+TQ,AM$TAiv`%t!SHRe(fse9.|u~2XGcI3=`PAy1(b}xN;[Q~_MSY]-Gy*1*7k9s Z*$cL&YYohd[Mw55`6hozSw6JD",74129),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={15918,1,0,108,1,4590,0,1,0,177,4774,8077,0,1,0,388,8479,13934,0,1,0,351,14247,14876,0,1,0,369,15222,15400,0,1,0,461,15846,15918,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33345,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33345,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,459,0,1,0,177,518,7827,0,1,0,4735,7828,8380,0,1,0,65,8381,8382,0,1,0,115,8383,11037,0,1,0,339,11334,11632,0,1,0,508,11633,12088,0,1,0,86,12089,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,13687,0,1,0,845,13688,15408,0,1,0,801,15515,15941,0,1,0,133,16029,20451,0,1,0,137,20452,25309,0,1,0,143,25310,26072,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71072,1,0,108,1,25817,0,1,0,630,26409,44422,0,1,0,48,44483,56815,0,1,0,64,56892,62806,0,1,0,96,62915,71072,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,44253,0,1,0,122,44254,103565,0,1,0,215,103566,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,17767,0,1,0,249,17768,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={96064,1,0,108,1,16728,0,1,0,533,17235,90036,0,1,0,64,90113,96064,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",1865},{"FortData",119},{"Fort",1166},{"CaperData",965},{"Crew",16354},{"Scenes",25267},{"Caper",34638},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",6144},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",2178},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",957},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",456},{"Skies",556},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",716},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",150771}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R162"versionTag.Parent=hud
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
if G.riverdale then G.safe("riverdale",function(e,d)G.riverdale.tick(e)G.riverdale.swing(d)end,camera.CFrame.Position,math.min(delta,.1))end if G.queens then G.safe("queens",G.queens.tick,camera.CFrame.Position)end if G.scrap then G.safe("scrapyard",G.scrap.step,camera.CFrame.Position,math.min(delta,.1))end if G.spray then G.safe("graffiti",G.spray.step,camera.CFrame.Position)end if G.uptown then G.safe("uptown",G.uptown.tick,camera.CFrame.Position)end if G.edge then G.safe("edge",G.edge.tick,camera.CFrame.Position)end if G.green then G.safe("green",G.green.tick,camera.CFrame.Position)end if G.museum then G.safe("museum",G.museum.step,camera.CFrame.Position)end if G.fort then G.safe("fort",G.fort.step,camera.CFrame.Position,math.min(delta,.1))end if G.port then G.safe("port",G.port.step,camera.CFrame.Position,math.min(delta,.1))end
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
kit.say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end kit.chime=function()mix:chime()end kit.go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end kit.oneShot=function(...)if street.oneShot then street.oneShot(...)end end G.queens=module("Queens").client(kit)G.scrap=module("Scrap").client(kit)G.spray=module("Spray").client(kit)kit.sound=sound G.uptown=module("Uptown").client(kit)G.edge=module("Edge").client(kit)kit.free=function(x,z)if not module("Uptown").free(x,z)or not module("Edge").free(x,z)then return false end local d=module("Land").road(x,z)return not d or d>12 end G.green=module("Green").client(kit)G.museum=module("Museum").client(kit)kit.freeze=G.freeze G.fort=module("Fort").client(kit)return module("Port").client(kit)end)if ok then G.port=res else warn("[NYD] port: "..tostring(res))end end 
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
guard("caper163",function() 
local V=Vector3.new local C=CFrame.new local X=R.origin local M=module("Caper")local S,K=H.atelier.caper,G.caper assert(S and K,"module missing")local J=M.byId.museum local pr=H.profile[me]local HH=J.house(X)local shot,pics=shooter()flow.enabled=false player:SetAttribute("Wanted",0)pr.life.cap=nil K.errors=0
for _,n in ipairs({"ten","start","gold"})do if G[n]and G[n].tick then G[n].tick=function()end end end
local missing={}
local clock_=os.clock()local stuck={}local function march()local dt=math.min(.12,os.clock()-clock_)clock_=os.clock()if not K.crew.folder then return end local rp=RaycastParams.new()rp.RespectCanCollide=true rp.FilterDescendantsInstances={K.crew.folder,player.Character} 
for _,a in ipairs(K.crew.list)do if a.m.Parent and not a.dead then local at_,to=a.r.Position,a.h.WalkToPoint local d=V(to.X-at_.X,0,to.Z-at_.Z)local way=math.min(d.Magnitude,a.h.WalkSpeed*dt)if way>.02 and to.Magnitude>.1 then local dir=d.Unit local hit=workspace:Blockcast(C(at_),V(1.8,3.4,1.8),dir*(way+.3),rp)if hit then local n=V(hit.Normal.X,0,hit.Normal.Z)if n.Magnitude>.1 then n=n.Unit dir=dir-n*dir:Dot(n)if dir.Magnitude>.05 and not workspace:Blockcast(C(at_),V(1.8,3.4,1.8),dir.Unit*(way+.3),rp)then dir=dir.Unit else way=0 end else way=0 end if way==0 then stuck[a.name.." "..tostring(hit.Instance.Name)]=(stuck[a.name.." "..tostring(hit.Instance.Name)]or 0)+1 end end at_+=dir*way end
local look=a.face.CFrame.LookVector a.m:PivotTo(CFrame.lookAt(at_,at_+V(look.X,0,look.Z)))end end end
local function live_(sec)local t0=os.clock()while os.clock()-t0<sec do march()frames(1,1/60)task.wait()end end
local function till(f,sec,step)local t0=os.clock()while os.clock()-t0<(sec or 8)do if f()then return true end march()frames(1,step or 1/30)task.wait()end return f()end
local function root()return player.Character.HumanoidRootPart end local function put(p,look)root().CFrame=look and CFrame.lookAt(p,look)or C(p)root().AssemblyLinearVelocity=Vector3.zero end
local reel={}local function still(id) 
local set=workspace:FindFirstChild("NYDStory")if not set then return end local c_=camera.CFrame local O=HH local function num(cf)local t={O:ToObjectSpace(cf):GetComponents()}for i,x in ipairs(t)do t[i]=string.format(i<4 and "%.2f"or "%.3f",x)end return table.concat(t,",")end reel[#reel+1]="SHOT "..id.." "..string.format("%.1f",camera.FieldOfView).." "..num(c_)
for _,p in ipairs(set:GetDescendants())do if p:IsA("BasePart")and p.Transparency<.95 and p.LocalTransparencyModifier<.9 and(p.Position-c_.Position).Magnitude<90 then if p.Name=="Baked"then local m=p:FindFirstAncestorOfClass("Model")local k=m.Name if not m:GetAttribute("S_"..#reel)and not reel[k..#reel]then local n="M "..k.." "..num(m:GetPivot()).." "..string.format("%.2f",m:GetScale())if reel[#reel]~=n then reel[#reel+1]=n end end
else local h=p.Color reel[#reel+1]=string.format("P %.2f,%.2f,%.2f %s %02x%02x%02x %s",p.Size.X,p.Size.Y,p.Size.Z,num(p.CFrame),h.R*255,h.G*255,h.B*255,p.Name)end end end end
local function cinema(name,count) 
assert(till(function()return G.story.playing end,14),"no film "..name)local seen,last,bad=0,nil,{}local t0=os.clock()local worst,sum,n=0,0,0
while G.story.playing and os.clock()-t0<90 do local a=os.clock()frames(1,1/14)local d=(os.clock()-a)*1000 task.wait()local o=G.story.now()if o and not o.wait then n+=1 sum+=d worst=math.max(worst,d)local s_=o.list[o.i]if s_ and last~=o.i and o.t>s_.len*.45 then last=o.i seen+=1 still(name.."_"..o.i.."_"..s_.id)local cam=camera.CFrame
local rp=RaycastParams.new()rp.FilterDescendantsInstances={player.Character}local h=workspace:Raycast(cam.Position,cam.LookVector*3.2,rp)local op=OverlapParams.new()local box={}for _,p in ipairs(workspace:GetPartBoundsInRadius(cam.Position,.45,op))do if p.Transparency<.9 then box[#box+1]=p.Name end end local folk=0 local set=workspace:FindFirstChild("NYDStory")for _,m in ipairs(set and set:GetChildren()or{})do local r=m:IsA("Model")and m:FindFirstChild("HumanoidRootPart")if r then local v,on=nil,(cam:PointToObjectSpace(r.Position))if on.Z<0 and math.abs(on.X)<-on.Z*1.2 and math.abs(on.Y)<-on.Z*.8 then folk+=1 end end end
report("CAPER163",name,"shot",o.i,s_.id,string.format("%.1f s fov %.0f",s_.len,camera.FieldOfView),"in front",h and h.Distance<2 and h.Instance.Name or "-","inside",#box,table.concat(box," "):sub(1,40),"people",folk,"hour",G.light.filter and G.light.filter.hour)if#box>0 then bad[#bad+1]=s_.id end for _,q in ipairs(s_.say or{})do if module("Voice").long(q[2])==0 then missing[q[2]]=true end end end end end
report("CAPER163 film",name,"shots",seen,"of",count,"mean",string.format("%.2f ms worst %.1f",sum/math.max(1,n),worst),"over",G.story.over,"lens in things",table.concat(bad," "))assert(seen==count and G.story.over=="end","the film "..name.." was cut short: "..tostring(G.story.over))assert(#bad==0,"the lens is inside something: "..table.concat(bad," "))end
local tool={GetAttribute=function(_,k)return k=="Damage"and 40 or nil end}local function beat()local k=0 for _,a in ipairs(table.clone(K.crew.list))do if a.side=="they"and not a.dead then for i=1,20 do if a.dead then break end K.crew.shot(a.m:FindFirstChild("UpperTorso")or a.r,V(0,0,1),tool)end k+=1 end end return k end
onFoot(V(X+1384,3.4,-336))me:SetAttribute("OnFoot",true)camera.CFrame=CFrame.lookAt(V(X+1376,6,-336),V(X+1392,4,-336))live_(2)report("CAPER163 contact",K.waiting.museum~=nil,K.waiting.museum and K.waiting.museum.k.ActionText,K.waiting.museum and K.waiting.museum.k.ObjectText,"figure",K.waiting.museum and K.waiting.museum.f~=nil,"rested",K.book.museum and K.book.museum.left)assert(K.waiting.museum and K.waiting.museum.f)
local pin for _,q in ipairs((function()local o={}K.pins(o)return o end)())do pin=q end assert(pin and pin.name:find("БЛИК"))player:SetAttribute("Wanted",2)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"begins with stars")player:SetAttribute("Wanted",0)remote("CaperNet"):FireServer("start","museum")wait_(.3)assert(S.on[me]and S.on[me].step==1,"does not begin")
cinema("plan",10)assert(K.errors==0,"errors")frames(4)assert(G.light.filter==nil,"the light of the film stays")
local at=V(X,0,0)+J.van[1]onFoot(V(X-3450,3.4,2410))assert(till(function()return K.scene and#K.crew.list==9 end,8),"nobody in the port")live_(1)report("CAPER163 port",#K.crew.list,"goal",K.goal(root().Position))shot("port","NYDCrew")
for _,a in ipairs(K.crew.list)do local op=OverlapParams.new()op.FilterDescendantsInstances={K.crew.folder,player.Character}local n=0 for _,p in ipairs(workspace:GetPartBoundsInBox(a.r.CFrame,V(1.6,3.4,1.2),op))do if p.CanCollide then n+=1 end end assert(n==0 and a.r.Position.Y>2 and a.r.Position.Y<6,"stands badly: "..a.name..tostring(a.r.Position))end
remote("CaperNet"):FireServer("van")wait_(.3)assert(S.on[me].step==1,"the van for nothing")put(V(X-3490,3.4,2690))live_(1.5)assert(K.crew.loud,"they sleep")live_(2)local hum=player.Character:FindFirstChildOfClass("Humanoid")report("CAPER163 fight: health",hum.Health,"left",K.crew.left)assert(beat()>=5)live_(1.5)assert(K.scene.free,"the van is not free")report("CAPER163 goal",K.goal(root().Position))report("CAPER163 before the van",S.on[me].near,os.clock(),me:GetAttribute("OnFoot"),me.Character and me.Character.HumanoidRootPart.Position,H.carAt[me])S.on[me].near-=20 put(at+V(0,3.4,9))wait_(.6)report("CAPER163 give",pcall(S.word,me,"van"))wait_(1.2)report("CAPER163 van",S.on[me].step,me:GetAttribute("NYDOwnDriving"),"on foot",street.on)assert(S.on[me].step==2 and me:GetAttribute("NYDOwnDriving")=="street_sprinter"and not street.on,"no van")
place({x=X+J.drop.X,y=0,z=J.drop.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.drop wait_(1.4)assert(S.on[me].step==3,"not at the museum: "..tostring(S.on[me].step))for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)live_(.4)local op=OverlapParams.new()op.FilterDescendantsInstances={K.crew.folder,player.Character}local n={}for _,p in ipairs(workspace:GetPartBoundsInBox(b.f*C(0,3.6,-1.2),V(4,5.6,5),op))do if p.CanCollide then n[#n+1]=p.Name end end report("CAPER163 box",i,b.at,"in the way",table.concat(n," "))assert(#n==0,"box "..i.." stands in something")end
onFoot(V(X+1330,3.4,-300))wait_(.4)remote("CaperNet"):FireServer("box",1)wait_(.3)assert(not S.on[me].box[1],"from afar")for i,b in ipairs(K.scene.box)do if i==3 then break end onFoot((b.f*C(0,3.4,-3)).Position)wait_(.4)remote("CaperNet"):FireServer("box",i)wait_(.4)end report("CAPER163 two switches",K.goal(root().Position))assert(K.left)S.on[me].first-=200 wait_(.9)assert(not S.on[me].box[1]and not K.scene.box[1].done,"the reserve does not come")for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)wait_(.3)remote("CaperNet"):FireServer("box",i)wait_(.3)end assert(S.on[me].step==4 and pr.life.cap.museum.k==4 and me:GetAttribute("InScene"),"not dark")
cinema("night",4)assert(till(function()return K.scene and K.case end,6),"not inside")live_(1.5)root().CFrame=C((HH*C(J.rope.X,J.rope.Y+3.2,J.rope.Z)).Position)
local l=HH:PointToObjectSpace(root().Position)report("CAPER163 inside",string.format("%.0f %.1f %.0f",l.X,l.Y,l.Z),"people",#K.crew.list,"dark",G.museum.still,"goal",K.goal(root().Position))shot("inside","NYDCaper")local g1=K.crew.list[1]local p0=g1.r.Position live_(5)report("CAPER163 the round: walked",string.format("%.1f",(g1.r.Position-p0).Magnitude),"noticed",string.format("%.2f",K.crew.sus),"armed",K.crew.armed)assert((g1.r.Position-p0).Magnitude>6,"he stands")for _,a in ipairs(K.crew.list)do assert(a.r.Position.Y>HH.Position.Y+3,"fell through")end
local Cr=module("Crew")assert(Cr.notice(50,1,false,5)==0 and Cr.notice(20,.95,false,5)>Cr.notice(20,.95,true,5)and Cr.notice(20,.2,false,10)==0 and Cr.notice(10,-1,false,20)>0)
put(g1.r.Position-g1.r.CFrame.LookVector*5,g1.r.Position)live_(.3)report("CAPER163 behind him: prompt",g1.nap.Enabled,"alarm",K.crew.loud~=nil)assert(g1.nap.Enabled and not K.crew.loud)assert(K.crew.sleep(g1)and g1.dead and not K.crew.loud)live_(2)assert(K.crew.count()==2)
for i,l_ in ipairs(J.loot)do local f=HH*C(l_[3])*CFrame.Angles(0,l_[4],0)local rp=RaycastParams.new()rp.FilterDescendantsInstances={K.crew.folder,player.Character}local h=workspace:Raycast((f*C(0,0,6)).Position,f.LookVector*8,rp)assert(h and math.abs(h.Distance-6)<1.2,"no wall behind the picture "..i.." "..(h and h.Distance or "none"))end
put((HH*C(82,6.6,-55)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.3)assert(next(S.on[me].loot)==nil,"through the wall")remote("CaperNet"):FireServer("loot",1)wait_(.5)assert(S.on[me].loot[1]and K.taken[1]and not K.loot[1],"no picture")remote("CaperNet"):FireServer("took")wait_(.3)
put((HH*C(92,6.6,-30)).Position)live_(.4)local g=K.cutter(function()K.won=true end)shot("cutter","NYDCaper")for i=1,400 do if K.won then break end if g.heat>.8 then g.on=false elseif g.heat<.15 then g.on=true end frames(1,1/30)end report("CAPER163 cut",K.won,"cracks",g.cracks,"alarm",K.crew.loud~=nil)assert(K.won and not g.cracks)S.on[me].t-=20 assert(till(function()return S.on[me].step==5 end,6),"the sun is not taken")assert(not S.on[me].loud)
cinema("trap",4)assert(till(function()return K.scene and K.scene.room end,6))live_(.6)report("CAPER163 out",K.goal(root().Position))assert(G.museum.lit and#K.crew.list==2)put((HH*C(80,6.6,-24)).Position)
for r,q in ipairs(J.rooms)do local at_=(HH*C(q.to[1],6.6,q.to[2])).Position put(at_)assert(till(function()return K.scene.fight~=nil end,5),"room "..r.." does not begin")live_(4.5)local n=0 for _,a in ipairs(K.crew.list)do if a.side=="they"and not a.dead then n+=1 local z=HH:PointToObjectSpace(a.r.Position)assert(z.Y>5 and z.Y<9 and math.abs(z.X)<112 and math.abs(z.Z)<63,"out of the house "..tostring(z))end end local far_=0 for _,a in ipairs(K.crew.list)do if a.side=="they"then far_=math.max(far_,((a.r.Position-a.post)*V(1,0,1)).Magnitude)end end report("CAPER163 room",r,q.name,"men",n,"farthest from his place",string.format("%.0f",far_),K.goal(root().Position))assert(n==#q.men+(q.boss and 1 or 0))if r==2 then put((HH*C(-84,6.6,37)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.4)assert(S.on[me].loot[5])hum=player.Character:FindFirstChildOfClass("Humanoid")hum.Health=2 K.crew.hit(20,root().Position,os.clock())wait_(.3)report("CAPER163 lifted up",hum.Health,"times",S.on[me].downs)assert(hum.Health>40 and S.on[me].downs>=1,"not lifted up")end beat()assert(till(function()return K.scene.room==r+1 end,5),"room "..r.." does not end")end
shot("bag","NYDCaper")put((HH*C(J.out.X,6.6,J.out.Z)).Position)S.on[me].t-=30 assert(till(function()return S.on[me].out end,5),"no way out")cinema("leave",2)assert(till(function()return S.on[me]and S.on[me].step==6 end,8),"no car")live_(1)report("CAPER163 getaway",me:GetAttribute("NYDOwnDriving"),"stars",me:GetAttribute("Wanted"),"goal",K.goal(V(v.x,0,v.z)),"scene",me:GetAttribute("InScene"),"light",G.light.filter)assert(me:GetAttribute("NYDOwnDriving")==J.fast and me:GetAttribute("Wanted")==4 and not me:GetAttribute("InScene")and G.light.filter==nil and not G.museum.still and not workspace:FindFirstChild("NYDCaperMuseum"))
local cash=pr.cash S.on[me].t-=9 local fell=S.on[me].downs place({x=X+J.port.X,y=0,z=J.port.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.port wait_(1)assert(S.on[me],"with four stars")H.setStars(me,0)wait_(1.4)local want=M.sum(J,{loot={[1]=true,[5]=true},downs=fell})report("CAPER163 paid",pr.cash-cash,"wanted",want)assert(S.on[me]==nil and pr.cash-cash==want and pr.life.cap.museum.n==1 and pr.life.cap.museum.k==0)cinema("last",4)live_(1)assert(G.light.filter==nil and K.n==nil and K.errors==0 and S.errors==0,"something is left")onFoot(V(X+1384,3.4,-336))wait_(1)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"at once again")
pr.life.cap.museum.t=0 pr.life.cap.museum.k=4 remote("CaperNet"):FireServer("start","museum")wait_(.5)assert(S.on[me]and S.on[me].step==4,"does not go on")till(function()return G.story.playing end,10)G.story.skip()assert(till(function()return K.scene and K.case end,8))S.lose(me,"jail")wait_(.5)assert(K.n==nil and not K.crew.folder and G.light.filter==nil and not me:GetAttribute("InScene")and pr.life.cap.museum.k==4)pr.life.cap=nil
for n_,k_ in pairs(stuck)do report("CAPER163 stopped by",n_,k_)end local k=0 for q in pairs(missing)do k+=1 report("CAPER163 not spoken yet:",q)end _G.DUMP=table.concat(reel,"\n")report("CAPER163 PASS","lines without a voice",k)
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
-- 1798733175
