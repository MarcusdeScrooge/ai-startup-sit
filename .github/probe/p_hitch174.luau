local PART={hitch174=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("3Lh6c	UE@zFu HG7A'6,#22-=2f(Se	E&HM8wyQxl#u-1f>L9zy.!lF.$Du(GPd3U:U	n[:*H?EA(/(SI6|`e)02N<Ws<VilUN/db`&ZsY2y&24'vvdpp_1$l&Jfp7=z87dLn8~%2Vr|8Kpd%jeNw5v^R^kP:<URzf&ZWo3#RM A)K6k.->kz=(c,0Vf,3Z8dTU2.9%T+qyZKf_3D'j}Xp?mhZ!Rsjj.y)+aHIHt(C}G5gM@ap6qVt3EC.v~a4;WYX~F/AG+.c ThNx$)EIIR>1<-WWa+w*IXbX^?gbF/JwA9le9d9CK`R'4apzWR0Y6K_[aKG+3Y:C9N'33[Ua|rw_iaP7lwT7C<=SSq5<I~By+C|_gZ`QdC^Y~<w5W948F: 9q6mr()jE9D@c^K-r#/3O`E}w$5/!`;$^{%5npHp1BH'>Zw034RP]]U#	g2%j+6U:Va@P.x+(gZ,LJ<nSbq&sq!M#MD_2Yd3+Qq4L}/rlNGM@YS::V;2}n|!fCPm&-WUb`GD@Ou,9CuWPcrIfK=MAryODO,'gSW'S?.A'BBg5Ey.Mtb'Vq8x$FIO3=,3*{IB.hDEAcp_}&4@)kTFDQsVS}H:[Yyl(on44FJ}:*0]?/#i*HfChw5X%DQ8O(W!0PW6HopXUJK0'g.5s7imtc{z'aI+N731<b([Ef$~ik/]q!%%Z!<KNihkE8C/96q_m&vIS'$x[9>m2oHP0Da7u?_u=A;CiQR]Bd'ECiMF~F{(Rn7_>W'LZI6WB4CCEo[EnU5GKY#{;4f=?WC:'G<vL*#IY$S =(_md)'bs:x%X`(V83M0T_)uZ9eUWAv!bj38CT$`^%08S:aR)O#Hc*g}_@dWarE7A.t#%OFvSv	E2,lBk(MpqIQYB._E63 vWQtv;w_%]iS*nhP7M.=/T$`4G|J27t%F+JGH(T:/a2Ta$_J9hhQaGOa'Ixzk&O/@0Z	OHj7w L:K$C	b&Yh9ExF5_($%^>Dej*so$$b]a|jfs?!>2qMm^J;gE+]g0 vKL)*O/Rfj^1(E)0E,VsKiL@~	bP}9G[;9-vM3+uF0uC(|#`FmK#)?kb#	I`UvDpnC1=(f@t:!4')gZ)]`Bm< .eZXI^O>u;OrUimSzeT=_Pn&#Ohe[@e>d0>RpOBD6d>B*GHOI]/>ik^Ue)wobD:8p)ZMacsJ;Q;Q-]sOdx^*>, l8_cx}NvbhsCpDl`m1a(7ZyU>aoj|sA)*la`fg;{Uz[gyoRRRlk(VPRwnPQ`RNSTs!J?_$?q0PS=H;)Qf/.W=842e!Rsfq+:ESiV/h,c}|=XIy|}.dsF 4!^Yu?p8_ 5+57>$ nZsDrBV}m>B9h1d;3T;1<M/(AE[B<~-F}9Sjl;38a?E<}Ma0kaWu9a,)^WOk7~M	M(-LwM{2/DxQ[.ufdd.Zb=mY<!Hw)UX	y[-s:3 GkF/S?GB7RbO)_LqXAc=]]'BLdE}PH)J0>ZDJ,C#-n^WFln&>oU2^/3%HWr&np7%W#-w|$(@m)7'dNr7H.B) J!k( Z]5,OL#,;ExGw+OMF03 6fcAtCgxUdZ#kQ<9SjkB@g4}X61YC'	Fk]FNo<A_r3Qi6];-v@YI2m7o<ysRg:_#27((hS_N{2+!uB;:R=&8(gd;9^:,E:|q+la1=LB3dGX1QHCM:tMV:bH#1ojd5}m>{Wsk XX9dn*=jY84<Ta]g/j2'cyLz)86	kDR'*wAB&Bn[Ux57@nKe]F0mL3/W@2^kw% fR0`R{>*O:`'22*m`s]:D0;jXDtO]xQ_*EFfB*193]H,_o~GL=Lw s)Pr3lMK?go[	[?q=l9OQK>9Q#4zy,`80RV`@?O`>`|R |ua6SpQ@26&6S|d	)Z:cO)31a9)7idgs<h7l-2o2#mX~	Fb>WC&#b{o@!cMZGZ|(*-%~iSd<.c#=h[@1zOyP^J7IV	'!&xS)!SrjLBHwuG8Cs:Wk:B>o@K$$DN^9P]`@s]h&;$sWQ;31xw6-*?+<I4a'#CFD)syzH5juF{bel~fB}~zV1F?e5;6(@O*E	jZROGJ4T+>a!i8*8]'*_3S.NJ N/*0{;:+q+a9-P;mW;eFL|MJ `5/=:|R;W+G7:5v.@(VKfC'D'##w+ V+w')'KhPW7T?nDC3:cp7keTO$(.WLCdJFe!^#5b)v0VsNDn+K0@p1_mxuy:I'05Q9!kJL=YPSs	)D^'z>9w_ZL]/>XxA?9``AOu3;$Eon;E2~+&tP!CunoY2TG% Dy@!]2z6BcLgaHIK:gg1gK!NuHpeL')H01#j=8u;)_}):`~xS(3AT^x)!kUE	H}RoTIkzSC<<S6N?!#Np; o]Aam2SzD%#8;R> <	JCxb=aWDu~Yjl;PJEAlw$fUJ%R|QxY~,f>6fHXL.ad5;fPCBE:C;d+aQ4J2HU*:P>!iqx9+KphvN6CIy(GWCN|B(FF-	OcmG{U,x	8u()mXpWK|H	l.:]I+i<Ey]5f1C.)_f?,LXk'V,A#ZbTB0bXauCw7O-#u_^Lp i3	>78` 4)dW85U q,;lykq,PYH!Qy+A[F}Y}~3)<|EPLu`V0V^Wf$mzTbYZ)11O#JF K[Ue-Q]?6J5?q|_f?%3$.qb0]MH	m)-B^;]g~@`M{y|KP8]M#wRh-&]DGa'!52kU	qV+dc<=^eV@=$X^V|3_ttKMs)Pz?db*(L'KHVASA_&v	9i (%' *]uU@#_r>xG] UJMKz_cS6w6{9Gh6BR?2_pE)d02T('cg]|]Ni>y^p@6RDwef{s|NBJ1B% |m(;|&Ve%A982SN.ir_!lz=?@^[u/;!v)UG.?,@,04d=[mo/(<>SMh|'phR%:QPOA8BUZN~^=_$6;Fbfqd:$&VM2%`9RxbyuD=V2Q!R.#.jvRY;vN-L@gE>bfF_V9p8$Q[:j<c-2T'2T0D,s$8^1!gQZM#,$}EQS|-8C$J{fWQ'WMW	p<!OO$mG(FiJaM}!dF<~3Vl[KTXne=_,;( pYF?:Ob=f#]2Y#!YpwWB@!S5];)LwWBnVOw-o^48BbW{ibDEW:3mZwic]oELacHUA) QTVPa]G	A?O*xB4ROES5}|`d'm>X<H?cmde<%PPH7zCuJCqD^[`3UR()r:~YOk9{kCf+PcQtHO2N0IQoRmR5l y.W7ehq!OP`cP#SxV|S&xtkAi|4sgz$@iscvT*=_PE=YyacQo?`nWpHZ[8Jr4B4A=	BLR?l)6P98*K&	UX)K$	l2UB?R@zC=Si&[g4=U&muL<&>5) {p1r$]JX_`}2Vs|`TTZS N5/Vr|GsVh<yN0}G3BPMA[+uIl(PEz;.F/F5wB{_xDV1&}Z`]D*h%QQ_6OECLpIJZK	|{05mk%cZ^F5Ys^P<Z%TYQ1 |uPC!UJGP$W7A*rwB/JzYElC=xqfj:CjfAP0}31*[db&00S^!vzUm-!XM;5_	]9&+=VFlgr3?,<Z6'gA;N+z:>bF(*e)L-:+2<!#2pf+Gj44kSBGd75zF+XFly$8n{RP6X~}G):ztSR3uA	(pS(-rYeOQl{Y`kk>&aQ8@jA$0;4D@K>-RI~x$[%6DPgsCKPbWGzs!HaZMM<!PEk>fN(NUR41AuWa]y5*$4L~PvCg6:CWD?uw+J'B=1]=t&+	Et,yeq`n)S&*Nug:>,S%#TD<9u[:S8A,HkbGSP}?'>%JE@XfAZs,[iTQ5#{:FAwu'iU$p^g[2q)DaeIO*aA'MH,`E>CzQRt>&}S(18Xdu=wbH`W{qNoyG99i(:1O,	x:(jG-/@'N	Y/<AP--.#;.)y:UC%`05NMIe8kLW/(7b=&+U<>FA3./%kQPraqE`)@W~H',A>O_2:$Sr:`RJ-k#H(;6;RE<ZZ8r#c6ve`(vGIxK]V7;E)<A4g/A-?|X&1-D*yN7kDK$ko|b64$XFd6}}:U?xomENHW(d`v}q<5X:+t:qifq8U	Q[RvG$P'44{Ib/n#Mr	:_7DU|(0+=iz)u([?N&il+Kjw5fQ(c[K]]	FGC&ADYCGg]6h[+hT8}:YvM	>$A0Sy{X):`MukWs&N^YQW/3) Fi7fW*<jP	R-+Whtzs?I>'cA	$46bV+8u$/2Jq;g>J;MW|Zt/@^=IB*<I R!$diCwP1m{!>AndMhIXwn[{KaToT@XVByX_y1}.(8!1Qa}J'NTB	kWf?Ro{(JAE9qu:j'>sHJ'u<2yu-Kv~XSO}g)S(>B0iGh'|GL!dH9 ~F(oOW'=`X^/ph/~(8U_XtY2%%/#B;8sv+_-f!M#GyA#H#c1-.YN0QH*70k*Wb@iZ>fC{	,6AuZ2H,QdSX_t0cHhP9 ar?CM^kzghl-C T/2Q<2-^{RIbu2_eGo3;M5?,KAR3)Zu-v<fO-xM MzoB$T2|W>3D#[+C:[NBA<qEE,67`P+]d^V+a?bYo/#eBQO@	&;3U]U7FLL]I)Rq4d34Xt6.P6-4qLS_}7`?O^]ggA(riP&t~@}X+$x(._DQ({L@.m,MuH_Xs#`j(~W3s/$c+3mZI}8sn0R.*2+%+@o,,RK;#`l[KIh#a_]bLaIqE^w;GT1%A=XoOcvPTT+eTae*AhmU	T.),m${w edyFT*9H90)lDGK<:sB|[6Lx/f%LnoY-;0cdI-3|t?D.H8#>C~7)0O4>!gFFR;C6u)b*'-5x)p@Ug)N1fJ	ne%)O	Wa#@h!i9F_'/vfzZJLmg+&]JiSu6M)wJe;pgq_|/0NcQ{R!K3.EG@CBiP%7DAMF7<5[,D]oChA9JAg[OHV6o+#oSSp18[/H3+jmY=l-VPd~3khxnRuBpF-0i-G5mg^OCCOZjJuBs_[yJv:=~Jjv) R+yA^_PQwY#R9vv2g(8p'AN0IP&.|,40nU`xepXYNFDv<k`9PgUd^ZcB3 $k|`^K<m!^nhs`-%!8u~m`@{]UUwY1osRXJl_8rW.b]fJhi3~$#Sc;n,$8K]b@Sx>%!#w7{L01ze&AU(wW>3><A:x<+venqcf.d'1	e!`W/=$}!Xk%yf(G4	HKU>1oDv(1i,!4^Q	sl?XsVRI(fEBJ8B*efg]AYzOhDj EkBS]>vHRjyA;(;jKMT6S)	fB&#(qnU{ =MJ= |/zvJHgm	~DtvU3&T3#d@A{$DE pgN&l#h9=6ST#3by<uLr<E[BTpj;*EW}6Tn$}JDy?UoB=L^	GG]D+sO2%?]P=j2kNZA=fHE;IX@z&K`R]R`=_GlK?m02vBXMBZnr8jdgPXFpOG	1{NjLTv%.2Gyk8OP5#h~p'RM	U	}NQ'|d)Sz@E{*X)PZ@K^R ZN9Yt#Ce-VS4gxJcrX2c:RJlBKdH2BZ{{GuPZNa|'GN8$!VDN.tP&N+F3s5De'A@/BZ'+V) 5=.(MiJ@_5Y'	_s)Rda830[ET>ZP4SlpC76'gbA(4-qB'57:80#q!S(hem5-sTVTj!_=_O(/f9#DXSxZ,Ar&Ar|y;FUMEK}%CwEhgava_FD}'lK@b@6@5?zRd<gy4/zM1zaeynM:Q8~1gIs*;v0Xbw`(*oC~7FC+IW^X`i74^$T|51d*O[*e4wce>g!<%%A,90`,+.G),WL:aB (C-+Y!)CfE?'IV$8^=_ebs4`7WoZ;b>S'+hMJjGF|T{~Op	4~$a_QtbhcP1rU+VH )PXq}.2`S/6f<LF5k/@@jx7'HAm-	]OF]HpY:	)zK|>+oppX!bv<DH]$?bq_;MP(GSHjQ! -A+>5MCe*<Gg0K9AI#TZU O *LdV)?D*Uh2fAMao{snvn/D|LRk~*LSn7L=`Pt|Jrt 	U%@SwX8DXez|Z'wW+1zc5#y_zQU>N-$*sW?Jp*fUZh5;F]GSv&D=14IEB TN&46$XJZ7.^`Q):h>6	63{kfQ;kh0D+&:5(iIE*qXCM	(LGf/R1MtqV-?q^Z>/$R.TU]1]oFmjT	qX_/($lgK[( .d*C<Z4/OLRr8=;aRARHEh28L(a1%&l m0=Q;$)4QZ3:dQ@~GWSM0e6K8*K?+K(	@TAQr?7Xf3kG:LV6f`}!dfGr<C:EFQ}m~?Jxs`qB(Yy,+(c;p(LVIcX:f@e=b(ZYTWDy5-,%A:3v}[W7zJQQ2cCUwET?[{[~YpBbAn3^C$m`YVIj@>3?DL/cpUcFxFO!X3OG$`S-07D~A>xF0h;1,( QJMZGC^e^Q$8{C!~2@%ijWZ?~AM!RaQAD(pc,XL=T(,(	v{V/&8#4Fe_fR%|W5%Arcy74B$^|8P;Z:Y7*fUgC)X+{L3~:O5p~-%)3-(9tWyrnNxx$zR_fg8Z4}C R2?H_,C QS-g+`18!^?2xoedL=yt%GMc*Z&S[{% mx(o(ou}i7`v$MB-#36s!] 7=bN:?p:5b,EXS|$[MxdS]b8	&E>C~S%n>kaQdJ'mwh.4X~J4U?{K1]ugFU'hS((6.3:hJ CPGh,HGRc=GZ R>RFAziD.>3*DO4x~6+?-(Fs`]DYD@y%!/WgQZWR8vS>e#JG(>6u{.]H-[#gD^,~H9	%	0*x`<;ZWV)e(k(6GGU IgChtwuQ0 5	.NsCvc~U]''9lO{+!/bk~egL'pR(o7=	G1Xft($6`yT	}o<YT8y/=x*K,Kat8=%7H[a!/mH*KEPB'Y(dx#O`8 'q(SbasWP:Rq_%FZb8wky0{!DZ} $X3,3C!-*o%JP,c}!!XQ,kS3?@~#T4|1rel0Ti+;PkHq'A$^eL~+eFjb1x^@8&??@D`5X|S&QaKM7F52kUiMY.a('b<Q q4Tcu@baO6Q&$6=T:rE*g#-oo1sCgFVK;<VW(RAR9B|O77WG9[K5Kc>O9P;YXOeO-~btX)f|@I:DM5A#?NPts(]m?KF3E$hQUY7>@Q{H/4C! Ux`+6	Z7MJ@	/hZmmh?,'CnZ@>6/{{& 2 /Einv{:QY8!_Vm2:bIU!.YwM8rSOiM	]6eN@[X82=TmCA7[33JJ!M%fEo5niz*Pq'|MO~0TE}=L|Mf3S?W:W7'8};F@<+H5HdBL9cN~!>4Zhf7!`%_w`!kCKPDs1^sid1!L;g @$C*bzA@?Z`yaVSbxiG[G2@o+.m/|NPgH/VN@e1Xz/G150n	dTASJ5@7cjcj|K1cOK_awL< C.?PLlJ Ja)aR=<nayVhW>e)FU||A#	+`*t</]OZM!C|}d^V91$_%>b{TUM='q<ixH9M4#9kR& ;zf0'EiT9&d+-BKN!Oyv|=7'Okg?30GSAM@/Rt=057>vaMG3F@4V3<%+*fM:='D1*Bim'b0+YV:7V3VUNEJazBFk*r=({;XzOH(	 erOx vL;v{B,B8y9e+iz`Pz08~tC(3j'UnoR~E&O!`~T)9{'?z~`+sVN<!Avo`0o+Lo~Tdq)2OX1ADm3Clr!tuE^%{	nE,Rg4aSw>mS||`H<W9CK]<r;8gdrMP%RGbACdk<ks>1rM_DIj/^7;mxkf*X7(y$2jBp>/MGHSXhVM''z![6mm;>I/0s	}a@HI=T+h/Ny-JZ9E3Xa_#-C:ax#?xNze`B7;.~8L]f3+G@,H3P _n*|H3${A#((Yq-z~6dA]q3+Re!`8H* hG8SXtsyMPzD7K?*e;A[&@@L[]9Idc(@TIt!02ZU=C#`86M '{Y1>9)YC|[=I;C{c-P04XWimlro[8	V7`D2`lg1S>RoR|X1-MK[XUqhy=zwPNHJ(ikY @~]75J!%R`0@=arGS{Q8oA4		0J&)/KdgTe<4@Z)]=w>b2H%#^/rpN-*yrNKss<3KCys,og0<.4vP28mnOY7p{,WpK7Yk`1tt/vYy%r)OYCEz)(O]0OASwip+Wah O%Z,GoUkcOP|Vg<+#bL5w$OC<L$w$#2	0m	y`b{]RfLLoOib_3JgJ.]S? eqqiG9Jy/d}IRc!UC-lJA7kpsXU$'	$XjGTyoXPZ{wH_[TGvu Me+kEb]zVb(%;RjENFE#?;5omO3|#(A+z%zNqY1QzJ)NvB&WUjLYw.F+Rm bTaf{Q:~MM9>$de,p~pm0{EC,>lGuNZbml-$2.2wax]LuQhh%l2vMHBG`L[eGcDA%dZO^lh1#.*U4<`.!,Pm~!oJJp*.-wuVf-R!TTVs#1O[k.LXcK.6$r!klWov~?c0clF'9	-	cO3(,w!?cxuBQquu^(=x&`8azu(DZaJ(@R::jTVz4MnWF?B1	6t[6#Cw[Dz?(_].Z2k&p-%QW_mPqT#&{7LKCS'xy;!|h}^dM_,7fRE~|uW64XElfZ{5q7W5.pDOI&>dK~;lcC`$_I@h_n~a60[?k_;$Nh2[|n&L2?vd#7g;T:Ip~NnV|{<|#@ZPj;5NA(?*nKJ p,G@.8}d/~BA|VKYUxT43?n?	?@GslJ=dQ$=MLLiE+~%$vRR:=4<'IXWLdkt$b4z#t-[!LG.<[&tc ]/rV*YC.b`d-gz56:bF!c'sjd[y#'+R0Wc^t:a	*+,CSca}xs)sak1>U80+GZP*3g!#|D#YF7v|'/Ye$v<L&e}s6A5*k,/A=V#Z(e/	g.66Z~;]`Vw(;~T=d@?+t(CLh1gdnMkS|//:M)=y&,W[DcIF@ +DO+B:@i0aGE`$/Q)`28!['vZHxdb|g(`%;=D_jY2j*G{g=|0m?2bick7	t)EVDC|]H^/Zi-fRK^#8A2W>ruT`2a6YkbJpd?r2:8RlW|I+?I}+;>X]nOi*L+s76wEkG-b$1la* &.i;DfgxEcro&Mcj(s<e9]sa4c	l)02SzxqNJVM/PCx_e6;rr1]{/W7()xu`L<%PqQfe(}2.cDO0I9?IGqv|n+pRaLTa&`cbR;QQ+/e.^pxTe9~*;>8Z[r;@>XC:}PLbc,o[@eVT<u/$80gaO%sys2GKE'b!ey8'fr1OaAN/A0o(k[[)VN-!zif]UcDHF3#|#CBgC_CusAhQZ?9|&bM2oc-<G&TLb_j0<#/swMpB4 G;k`NuA'sXTsC'A2)w0sP{mB^*:;9RX!3(xXW3s~FM)$yyS7oXb?#?1r??9LnY>Wq`)a3D/&'t}PrPSZ%g?S6Aq5stS	V821f0Hov)BIX8Czx|/)i}@c.>*}5.jN0W~I6VmcfL4M(l2%$,iHY'fJahdNj+FPrT#b>!vK%:)GO>x&5.h]@Wx-'Wn9xJ<[9k)3F>!~Z]GoKrsDb<bnEiU9GpMAQgA<e,ThBkc$sCO*,]8If$*49]E6`j	TIPNp,*5.q]	6O^}G~ByW9WV{cK6Ls~t_vC;5YNO,2^r8a3?lq(SO8TNKpWFnKVHMs+zzuKAb%>}7	 W_5O8PUFBl,BU m^X{SXC>w@_<naB-z/#y_#oZ<g:>FVlf#(5&=>R*@j_-`og&&z4O=tx}m7w<=HePk|K<tgSnDmk++@~rP3@Nn''$u3C5E%#8hNlgkTW	 b>,v-%bPD1r.LA@~(q|%Ma+m,hW;&^OR]9+34>iLfQ(Gj`HH0VKb	gtiF?bv_q=1!/Zy )s	CvC%j:tIZGy3 Nvk~ZCA#t3/6%:%A$FHqMuVFU))@]tqDjv8.6wWF%d^vT_Zu7ZH;aFh-AK3s/{eAmxg56S&{TUN'Q&yOU]2-c/7XjD[#ydw:7 ?7Bn3-?@~=9()X?'9qY.h0>gH_V{=i*d'|kh{a'CN$,ay:B`onv`qyEzN%QR)^H-F=+Obiasb.RWA/O&[JJfu0.$Psm )7=Rg/P$nPk@ 9V=|P=m`'Nb9@G-8LA?-lGH8|0#)7U+Zw0!Q:%;?hH_~b	cuW/v)W6/%mG]qBd6l6eK?i?H'Z22by'+DO^'~b;sa1|$+=77 TN8K#hj+ixdv0iM[gI);*t>vIC>Xw@?K~e? :VRh70t1r!	z0tRR1p~7A hULcSH1oY|>YD1s5}q=w^(=Wt@XAKKSuzUTv%bMK&!~AtY>O<weBBgl_.@{[r8peiQ<tOY^<s1]#l@;P<i0ROUY9UU-g)E548	>1)K>/=U2=QIA/4KxHp/ujMn(l7p:?fsZ$'H.#Or!:?]Z_G*?l/.iP>>Y#z7x,@mFZE4-P;uuk/zpY2C0guRK8Ot@X6)RP9)J7f*K!7~eptS-B	&(zR.9FdB9<Z,-6.A__G?-%/k<g?<W:6OTVw!Vw`z29(#[/uB+ L;~7X>Xj32JK$M,U??kaNFphB.HKu`@O&x5-L4@ephLXMM.E7 ?%jh4#x<%Opl&de	{X-#E>L3z`~p&|Il)W?}GV>N&v;=,*g*ZA8P9x#|L/'G>^YZd@9='pt/Fbn@AQ1:0jW8X;?WH!B0)5N<]0^[#C=b;9	Usi>j?Fr{[&sKISURTS=yfv!0CpQYU:=#~y(-coF2SSW!CqQf$ayUi<_&CgS bIo5Ks	=N36&{Lv>y<&/-y3`A.&ir&xKMRQkEaK!a2ELc_Q]:?qTUCVX,GbXw?pU'2	|q!Q|LAK&R)o@ao%,91=XKTK$RJ.I6[H&j{]'5E=%R[~-;t'i#(^BoQ:U|ZKhn`wXKfrBKji-VhMb#3<9J_z^[A@%h0 }Q(=989_6i,`BT)'8azOK2?u8dP)QT)=9qsPkfWB52VDwTH}*m;b'q4kx!cOclII;38MW(Gl[.D9;GR*eVj7udU8+*Jr:8aK#3	I!4#j= vF<<hI	:Q^WE2 4g9^#yC.#]-e,l.Ev}I#!;JKi}Q>9MJP8#I@pNDL &C8trn,giOEa>^oVWN{)yWC9 0+Z.O1O))rTAP2mafW^QiVkMCdmFDBCg@-Dtoewb0c=:?X[2(%6@4Gy>MGX	/>d:@3?,H)*RI.F	^y0?6WU2vA=t@TJBr[I.qs+)0OI#BQ%p-O@&L C%Y]zkeO(sCXkrbK}eV0ttWuT5CThwV!;IRoTS+W7l=ZYFCJwR=X;J]E$WHFwnvV_h.i00QB5ga+M9F~M9GCx=wb$XbL5<#7 ~rr#^.[&ZxmeDh>|M_*EAz-UN<.~`J}3IWjck+$4r' #r&[Vs8HKd*4s2r@o7NCT22s1/	Y`>[%a3~== 'J ;xf]w9*_G?ARf|iG0VLd~M=KoLX)(4U;;@_x9M8Ln FF~!EM9w-=G}4x+a[w3VikoPa=F,UwH]7	@lO(:^	)['K3.)W/B]&vNLN`DAmBY#&uy#oDz$EB=7cjVfWKb02	y4mDx-P!gC	t6<P`8/	!uLr8-q%VXAMeW=Z3jVrTKoDKB!	E}:5@g|s&;<E9i4 ,*}7NmxHj#(Mf	uO[ AJZLH[rPN&IaY9d=MC*5]Ywq:{R/= NVzuKy},O)/R%=II[Xy_*:yV>[|#f02|f,M=]rO%	cCv3T]yCIs0<DK8bpB$q|I~G>}[	56O}3;Lni2rX)#'!W^s|%T5A	H<W? :VcC*7O88-l*K-5]A;6ix9FSmuOPAcde%_'VE7>=E}1^KyZ$!O/SC%b7gP*#j{vkXsa`.Qv!;,@Qlo(yW-!o(3+ckK28nLiZ[U*xp+Lh4/LVz:B&zNPS*0n&}.^.MKzdEs!yJ1r% xp)AJ-~/R,9))[QT>QIm@L~8z^[DF[WdV0k;}wx,c,);;j)	LH,j+!*s|%16$k23kz/z<5ReM8Wz6v F	*60ei~2MjUX7 OS-Wn)Va$v3tMUx;h#Wv5j%AW'<Sfm./r`zA ^%5i))fKPxOa]wrI.dIt7Xr)SH:l_#ZUOBtaLD! OgaX9`~[Rg(4}*1'KItu!	U#Ba*{Frmax~D7cdt7o_=Jpbwo	p5YpBliT+aLc{E,`[t-cM	5N$8N!Nnd^;h=Z_l:_m?L^G_N{[PeI(1T ko87{6`nPw:WE!!.lR]S;z3P@Sg)TA`MhB	&4{tJ8WNo><v])Z3@|r4 CASWh=@/a/7wZ6AtUu*mj;h`/qeX>D!fMM}drtd;*=Hb-iU~KH|H|03O|rKVl@|v_ZxHnnjc]pI1T_$:9tU?ydd+irR_Z VA~FSr;rboN+LD{-9i}p ZZL:7 #	HqwxLA>|'6>:[aP& 71M#^	u.<>Cdqcv'Q/z0]=t`2?x2s0^(L%zF A2W(#8?Y<>Z%f5xD6ROwS[6CO>2.8i3q^yd+Md/^Qea,o2c =_	AV&+Zv#;tO'{S%s+D=tcA.]M|MxX[Y#L2Z:??5&nxnC-~5vh>!Qs}Q%<yxMdo[e*)W_n57tl8QCWE%P):2K/-0(r4[s9wdve cm$w(]g&OU}J!	 bOugGJPvZ|n<{9WT>b-SQ=+'A*H3R`@	#!>8vZcZ#(IAgk_	TwGd|W?N'p~#~`~!oHrQI2#4Y&QpLr#RN	F6gxvyMATd?hchNz(GL${m@v|^j-?!J	-<S5*Cd$ZIUvz._Eb<Nq@~;U)LZK&f%pp294+7B/nxNr0#<ae=[g;7;QDahP:vCG7TeI.6r& v{ZR*y.HSLkI*vtp;0tA~h@D(#-k6 lT]]0)(}A$(z4XoUR*eeY[$k*j7]+l?~xY;upqF(Z[<-J]M.=A^5UnpDNb,a3:+06{'Xc9J4-D]}7_UDCW]u`@?cF6zhv:WKHVm`E,3N)=Eu)IkNq]>D5kz	.0N5VW:658j*dzDuP4Oo9m:SYmmL9y^4BbC' %?YU1l#.+. Fd6Fl[EryExJSB.G(hAUtDe+0F.[-8~Z2hYLV	Y&)?{.&w^#H!XTXMA>=02.ztJL~~_`nS{?FF-[_Tf*cXjk8Rz-=+rekueC<PpFq Fb	KD $XQ%w)`$p?ZAM1~]C5*	:.qb2sAS3KYyU(c&(x} cc4AyL^BCti'R!m'(*[z*q7O2z|*k=}VkYQk&oJ1 y>nV@U|bK^:5:ic!UvN	3^B*).4#7'{6xhT_#`w7ly0sdH{sq4A.Qgxg0GID{7h$EWS7Lw11.XS[i)z9s05I/oPA)Hb7&[>UaV0M@xl?DOcNY,%GY9k p=g&&P`h-4XXa#HzR?!Lj0k+J,>bQ6tF!6fDQd;<`AqK;e[:X1al^;_*7W(#-jJa	Od[0)IR|-FwoVqy-;pnuE1Y_^?v8T12W=#H6{)%,/';L>Y`{agZ|F&6.-R4S V4pYx*bB`IxL,k$7P44N)kVS%$}:5r^OeRvUqfe'Bd;kZp?4A@^(~;LZ_^9N!!z{9Do*0^#Q<UjRwW;N@Qm=Q`<}^RXxla[Oi?e(*u_h`~&	$N^Sc;@bC5G7?X4l/u6=/7RE,qXHqDqY:;u5Y&R4`(4dA/,8/ca:NWp/06L>zV(raqZHIyQTT'{[so&G[oK?z&1B@4Rz<Tx?W5lc&v$D],5Oa[4A;5&+S*,Xn3c%lfeC#M+i+/96NiyNVwJ'fIPjXiAl,lvA6K39ujnXt4/Y51%^W5V= 3#lT4+Df1Cr-5(5uHOYAP!]4qZ}TOyFI7Yj^e@7J.J1jZ[6yB45];*?	:iY+:)GKle>Wl$qgK,F}VCbCN-[Cxf,OTC(;#_cHCWtCW|UGrKZOaG_RTqFv0BEC85AV's$I=j6)J4gMBTDu./AUO<i|R3+2/n!+Oi!.^!nnk@	59VIp{jJzZ4)X(9Tr`9-R+o+<KB=(hu)QTn6%oR1ZHAN64#^^RS2'-Em;Y/+xAT$k(ZU]LP=T }@)Q7Xx]}OO8RISi;_G% WksJ	=8-_fT44	y?C%m!Jh:'8:Ch9Uu(y.{i%`!'J05)BDee#u3u[KqIfu%kffqcL	~s:gAT06>Ry%&=4eSI$[AM@+Js 9=N&^<x5H{.a0<gd8hGPq6wt*9V	[R8SdB|7	p5qDj/k`};pv-F_In,=e(#zXgwPW+/Ro		,PAfz<,Y=_1$7M^oUvQCe;s[1')q3w!Ud9O_,oOwTn+!1$p3M`[~B0Fm,:f{i;fOyUShO.8;'-o?5/17	LxEQQP]pOY sM|G>@1Gi.0>O2i5S6WV*PyK(VmsjX`Pmn<)w5MG{	?>`^wb?` poa4{B-(oOYyP>L)YdGbD7_;'..z}={b_oB8=)nSNKi#JG}giJ_I F:nd9N36%u_EAfqhX:zQ+i:KN*1.;<h(BX!+3KZ|fn?j	2!25ex|z	eHdnA'ncd]vH3lY4Y8J3G_kJ/CsIG_LmrFnE4oCB&&w1nW*a@X9XJ0(E;e.I&+{dX8L	]0R=^~'!&0>2K`2CbvW;6<Nl+H>O!t#{3-* ^&8GP@6EUh(!&BL.(3UcUG(h}}YZG~	lpa)n#9w#)s6,+*:b6O>,jR3ZK5~Cr)V}%jGkmyp&5MHx.^ [7G Ap>2Kb='9.Sk`||c8Zjk]x|`,E^+>w!3~4l<Q:HpRsfdV8X[GTEID1z5Z$Mwa>^#uS	Z$8*M~)R48S!{KayaK[|nY|:#y{/T?!x	AQ4=$ml%m;@a{qIL'?Sn!-$Zs_IOYtWu`:mA`|!((x?4iS@3KX{Q#H@%_dto^${t`X:5^GI3)?qV!Zx*(N^@y!BM1+u)EBVF4DoC7wPTPnXzS(FAhSv?<#JV/b$DUb2NaVx8B!:dvT4WD2~})$Y=69&-eI7b!zTR ;:0M Lp'5OqtC1y4~l IBX'>PI@Ber!UTgR+cx4DB&O`2sIai/	j!/S@Sy|+BvKl(2DtNd{9$SkV!Hm|,tU@;bPQUPBy? C2MP/$$7UX;^n|N,E&C67lAE;>	0uoc'D`>F]	[shj'iNdDS[2FxhohD<RQ!#!gM:Q#V~L&yT:WX4D;[!dVX93r,<!!=s[P	&(2);%<r?$vKvy:Wjr:,CNN(y?#^gT7S(WF$zY,p=78gU&Z8>zBU SK9}1_y6Q#9l',@E*I}z[=eOJU=Q&L=<>B}$UIQs:F@`|S?Bj%:E0y'jX0;s&|ObVddX3Rr-~qTkA3YC0x*Nr1.<ub;D.Lp:1gP`%QSX3K]HR$Ye^X>]4:,CgPtn`:HDWfFoyz]XP9O	?0W|dD[T@dN!E1	GpM9VC?9SdyMWJz&*c'[`.z2s47L:>D;YaagLFA0K%I+|I217oXf?;,`QxX4u'w8oc0`> @?7-2*OGFlCN)La``[OvqdTfd)UdzXu1W2s%HVpaTyDjE5th:nRV0.DwD4 vdcO%lHxu(@!&Cjxnw=QE`(`s^8NaF'O`Sy !!-9PX^RaTgn'^<C2I&GGpr?rT!s%bR,-/(: Mwxj&_7H_+H+boaO>eEKTXnn$5P's;A!6lr(YF*Kb N?W|GMmZP*<d2LKz#@[D~:S0jeufXTU~k(:^F(I9DD)=m$T{!uHZArQ+gH|kL1{KNzcTG:f0s|i=W{UdMu8%H/;w`,$OI;-tn[Ec[F(%DVJ<ip<|NrWcWUbP0> !T7>WhO*`4w<pHLCGFja(dTw@`R/uj@ Y?OrX*_1#lduZQ]w39W	*>jN-WsbSCK/M 9 ]?o7gsv}85+;BP:1r];f>Bb1%;JDJ9T.tR<?]Yq&2JTG-*>=m77uH=ffo DYxCF1f#(>V(WGYsS5.ELMbF2yjf'`w}y0t<k>4X2 B}N_s/5c5E]7YtPRz!``q+:3>HPvR;L^b=&gchR}KSvNkR]OsL6/^kdQM:[eFrz,`T%[_GJDZ$+^HSg _:4	s,1_-&s_qDurx3?j&Bb~YzCx /6M`]?S#G}qj/8A952.Oxfo/]JaH'`.H[D{*;l/Kr5YoE%;>+/e%*He=u-$GvwCxTJ&}7)EM%Q8Or]E4iA-/eX_RJa7'Ai-0;yrf~D,yT6S8qZ^3=/G3d<vQVdR@$kd$.b&,h-=D7%1-5QOO8* 	/I@V,ZhE4$JR3PGR,AFNzWL[^R^.>5P',^`OD}!SSwKYVDF'W(v@|gK{Q@+RR}4^9>ZYE[+F}MrA(zc,*AvYc5LBQv-0&6<rzh/6#q&U[Jh^e,VY3AawSq<(6!AP;>Q1_Y`w.&OI'F	Ddv@Ae Y@l*p&FBJUjV8gx0VB/sIof'I'{RD*C:A6'Y!R,c5<+_^K- 4I$|/qp?]<y6/_2XtO,!Rs(oD5?/Ce!Szz++1'_Q]8RY9R3,AWQLuyt6XulqMznk0[	b0r-	$52d52(3kPLVGkRASZR|6O7DIwIGUAa/q:HR0%b%+1rHZLcF		SSuo0g0H1Fo	o+qb@[&>4[VYetu&GgR}h0t_ aW2a48+E-bituYVW[cqL2j|=)E&daS{QJ/0s.ER%IShHGmwJr&B[;!]R-DD,[lIX'GW?Agdm5Cv9q#!A@C7g5=-caBzr$Aim$``d-5lO$e+ym}N.&uWd97	+4W4EJ;YN$Hacbx 	$.2}->]PTgMjQ[Q`3!LQ7(	y;$#qdz(^kw9wQ{44	,n$	:9 T5zMih0o@+mVzBN}Ntg55,@agYx~$pH{sPM(`LEL/SRRB#n=bPgBh4.uKj##}P@a#fHvGXEjg[a@iD}Bhn}a 1#^RZCz%r5=5Y!5hpN7guR[=cp ,02/Pr(	/	 JYv6WYwiVf1VrYjS[g5:'s>CIA`bdZaI_2>!~2?1qY*TF-6//yOqv*pq./'_:K8 }J?*1yG8e8?	?uFPhK4)l]Q[m#O6J?j){AQm85HdI?KcU	|Z+:	{/DUe;s)1~Fn-@tTP +#-r{=p]/J+HLgD:9exDXt/3;j1waR'#MZxkx?$hv6X~e+G`nS*?`Ei_ZAY]l7bdnTcQx{TCdMR4Bn(&9l<a6L~S,wYh@$Ci{3.4t&8U?X*tU:[a8#h-/00MLP@ rDhAOhrn1};@<0{1=H z85HTRM9=)`_)zAT1`DMRI+M5HF1`NkkfL@5vA9s{;Oy'2AT{Fl3('CQZ+04Ba< zN:xKi2.hdHUv3lann=@e-p3K|rQA?dGfy!RQjj}-@wnrNI3i;:V^aD4 8S)efI XVu8q}Hfne:-o zuv	@~%{>>49W7OY*dyJpo].kx {&_<^ZhxY`;a=pS3Tyx=lt2t{37x}zWVz8A^yqP$[#o%-20-+y!`ndwe(M	}6l'~8>}0CO4R0G;i$?X-)Uj+i1T#!guVq#	}vfSR`t$5`V8dQN3jy9_87CqLSEo1@=h3LO$):E!`P6~rCgqdJv&z)Q*K+vSBI0J+0k+uF_@,qB8P8]TQhI}4-YhlLC%A#AMf'',tfhG2k]Y2T]St2-mCb q-Kkvo/MS:'(7(kmzI~/vG+'1LAR|U,,{iLu2F-Z'XLD7*FJZ]XRh={R/qX>*JW>YRH	gFk=SaGxk-W|85D7}` CTSF3d (ehVthjbG@G*pU^)eCC/_?r<Ls?=	md(7=$9lqVn_I~P<1wQ	bjFkRTxBH1T;vVO#Aqt-d	V$Fu~ -%,Sqb](x	&qC_!S%f/h<B6ldK dnlw1<L~XP]0=+<k(<$4>W7&#XJ~Rg]ziH/hdIio.MGeTP4WN^W%pDaI!}:-4em'r-+n^^H~_'Akjki9^VM%BB9#YZTe:j1	jt@lOsKF%D?!}'5p`F>~#,z%a|c9;z&<S{~2yK@*l<8=3xK50(e_juf?^Ow7,8-k>UKvtk_L%zJ3;?z!Mz&FT-{_^#{jX1-YRR0zar'Ew4WWlT9AG[Infj>L+?^xrRcc%Z18,fp>s-C@64MxQFIfNnuH[wL)][S>RD(m%XpndX6+z$dm=Si=OmDI!_$6{ufM ;O}2^1UqeS6 Q {yxFD*H[Vk/96,wcZYq(1VK['+#-akay@#T|jBX.'`96>T[Z8-?CB>j4GkCXD(o'(R:&L5(`X+%m9>Eig>>wDE783kU{3+oZNUpCa[%FA&R@qVk%@hLkH!o{PBk7z]_3bL4VuQuKr;AcA0rcUar_h_?@9+V^(l1/7x:B]`W&wASOyD)OZ:|/==@gL	?@Hf(YrLA|l``E@ZLahT|Fd?|5H(UW+i`uI1IYX1X*ZNTXBehs! dBm>RSB)?C ''=p 2GX,WgftLgIW(Im5]3<FU]MYQHZkfDoJ%PK568+eIbo9>R#on*Q@s;Pk?96&4`lUI!.MkzaR.#`RRD?9i-cOZ7u|o,N3+.I'.aCdnA~p>&'QIX7 ^]2|f/U.Yle3%2+(VQ2i7O{c0#2ljxx?VWX$hz	}[pU#4vR7<hm/#oe	v)OV+w`p-jX9_]z(tId[{ TDO[+4caC	kWBiO${P;:?UUq4tWzs -0>AEUFNp[7En0*hWP VBD_HX/%&9*ki9$dN}@J]q@'[+cD|fomet]JD6t&>~4]_{WYZ!mA`u*?..Th/PniY9{?9hn0@&URf> kBZ	)Uk.|xN%,]:er)beoG&lS7H-5Ssr1=1*q]yjd>VW=q6.seB#JoBa0^SN5n3G88fHX2]qW8k	%`%]eW:jpHyc*T}M JIS0B`	!q)1|65m0IQ.:7nDC?Pvr>S$TY+jI_~	]?b`B5X|4rSDz^-|Z!mb)LC&X; 3qIR;V$~b)tKK&IwdJmc+I}jBKPZ4kKw9B=48L+{@GU9v;V}3A+t<t @pS'OhYch/~` s`R-B1G,NX_+&|y=q`3LL<~L<3YCO9;v46PBW)(R0+Y7aI{Bz2U>JSl3;OaJz>a`W:[xcDVn,;sfW/2T|NlW>JIXoUp	]PJrVvX$wo5~'p3=+@VVw9;'MCI]Wb,N7j:Y#FAy8M0HRkQXV4pHugIU*`c-ej loDjr^4u!mc8O qeF/s2;P9Gi]P8|`#]5?JC/fx(oeqb8GX5qnB'e%DJmw(`F}zAAEPn10 27RGHE[IA!{htGoF%-!&WkkOC]xc	w[kIq8|Iv3Kxb;U_C0!%d6;y1D[;Y[8I(<$f.d(tCKOU3,$]_6 L(c'kC^4-r?Bo}}&0^@xo#w?g|9VGydiEQ#/**-_6>,;HTe4/(Sb3LZ4H XlcCf@Vp)Z4WgjX2x_8^-St+L=vFz	cNK])#_'O&>EV>5A_ZAg_i$dmQO'%{	/gdL7Hc,,:{h*}c$#3{G;*bMFU(Zz1W/QBeNH5Kki;P*qkTuOc%3'/#k#!J7[FrG^@>@FEM7fvGuy7.Pa7s,+Y~lsC&:a?Q%FEVP`VKW5l1E,l$;99R;ulmYJA,vPk.&>JZ[YR*o0VRp8Ww97O*AMSsW~ll$]>!m0LRE:Q[ecM9fLZ|G*Da?p:[=&<Ri_VZuS$j|<8VSp_j:'e76=16C$j_rx=/-1Ug5@T0k;9HP|M8/s?oPTCy:r|U`*KoyNijSMs/c i!*A6YP7.IsB{,r0[Ku|`9DtQ]7Oq;(~.g^`,>MmNf!dILVnhLZ!KC]#feb_c+b o'_D,#x)CKmZ}#^2'7+[KkH1dh^rzCE=Pn$(BNj05z$5A3hQOX$*%s6M;NX:n=2#uwBmOviK+GT0-4DlYVHK_deI2}*Ef%R. DH0y~=O	NJ[+QNb(]+O'r}S*	WI$sX[lNSBK}cg)lgXVD-	3&^97@qH.tXIyKe~$(n#_2:MQA0*['iFQ8_v`BEU_g/UT}OZO-Ukw	so}tj)juAd/IEzReCTI>Zn!jqfBti{Q/8YAn:P=TnYJZ  &i2*FyE6X4x/I3S@#GU_!b0I~jSw57$;8b]!;O?#[Esj)Ak+Jqt5L}R%Ic,B R9t#sd2CNIBZ%13YIR==l#ywa2,h<MoV91F#h6Lz+N[y| 2wDd2V*!SP=n0RJLk'<$^XkJ@Dg4++KD'dS>`l)'v3. qv>cQQ+stAq:kD;MkIh}QMLi=;d-CAB?rdKF2$`)%caw1Ej?,k2I-#~r`qkG9GZ=#!nNVz*,dGh10|)e?rGXv>u88fWjrp8%*Vzr@?+EG:58VCF*@LxA^l0y_uwJFqtr4f1'EsWZ} 1c1o5sQK1^mY	fg0JXO|* 85mUn'R'k<i.RfG	hJoNeU]K.aPjQSCXCfg+11!O@,/Q?0IgnM-*6C43)%KC#]r.*-t; wk_wo=q-Y&gC F@F-wp8XO7lcR^j`?`!2349~9|$c`X+KQ6q3Tyr<&Y;w4 u)%6%y?bu	z[$L@S[W(En7ov5OQE#V*FRBz^5e]l3/2swX<'5*	*Z)Tx-<bl_B,oeQT)[MN@(xAjm!0N&O_dr9$d0{Zi%LAjE{ungSmtG6lmP;,EP|V@	&68.%LW	{K]jR}:tukJcNoW&5Tr+ HbF_==8$:'SAl(@H,,1_]j{l0()`$*`K-9JD^u_NpL6),<#UyoH4%8%v:n([$-N`Z~j3CbJ-UE]?P%YEJ>b]yR	fxPN(.V5'OO=zZ$9/WMJ$`0zwvb% L(04G%L05SFU3%=PGXobj1O,;(zCRCf3#[{h7u/[-}AcaS~LS}qEuBa!$mFY',o2fLPSWw6ouG:z}	 YK (hUpV>H1?O?!G-7$xx5Fy[@y-+ydIA%PK{5{nU<<e]8|Q$e6FqEx<HDp)G)vlzA37]$N!b9~pTfFDY,I4vFMD@Wo%`y|&8hBL}KUK?nlCag1IINcgs3sn,oFukv:ujza;td+`'k,rlCr4 ->o9`1G+^vE(c`u8#G:cyvE'8[7((#sBQT9$q$K`9pocA3sN(JeH]G&Gih	<eh/I'-+@~O(l70nA!?N|w}bvi>QV_wS83kLliaZP'U@;ZsVd1vv <Iq#/EBN^k;Z'h/(w_z3:v7a'xkD2X/33Dt:`,mB(;;~$ltP|hFnK1~+v}2-c&oY]imDdMkZzEdO+d4_^wK](Z~*}7eAb#]*4@M~	hP$7had+!	~lb4/uzgls)#kZdWJB_|lg+<NSsR	4$^Rfwo9R1 a&i#g&{znl!<nr!&~xL443TPYvpU	pQ(6uMO-Om/mk>*5sOYON1JsgOT#bP@	)9+#t5W)V>0NDK3DM?hn9g[Pj@b@Ao;{<WT.eO*w2RQ-$b6:VL?Y[~J~4gcPW5ubh,d:8VN=_W>	UYes0`D]]tsPG?XU-aIW z1 zLJ7x$,^VHuJH	kK4$zaiG&eyI7fScU{Q^V2KE8~7Be6&$AzywS@Y37^@/I)t<@~{E54w)}0_NBmA|d.J!l2 Gs._X0/G0m^;xu~#Dc5@mB-(=ga>:|tC/fxG!&(]jcoN}!J$Pr;/];P|84XNv>6t C!u H=GMe$, uSwSAOWEX]/r#q7;${ffx|(K@N(lg8^Tp@Tfj{65`y#1M][NHmFB	F%YdLXY{V@^BaLCLJg6-JK=1r~;WpPcv-I]/8j/QM}z .jr]/6D{|v'covRG<ev?Q>s#Xt_9LD_P}lc8OFg}CZ0PTt/(#RGE$2#:o.prXo1{aa{[G[?xY9B/D#}mNKFmMSoT,PIR*<^'e&cFEWnm/sRpanV8VBBfXuDoC6pUEwUye(lsUpx7r6ANV(Y?0z)k$EWM8}cK'`=2<ZkDHi] a<*b]@knU2jnw5@dOrQ;aYileAe:g_T!hl?X[T~Z))s'aJ-rWw?='c'i.@GuR=T CLGX?#&g1a>eX!HF]%YimrQzJk3~I>U e=h^tK+Zm2qkF8|[yOiK=$	y}>d3UWZO1*)7j^2CU?p{	.v]&w}uwjtw  |iZ9	A>L?bBy61 YynM,c2`g*O<J@b~4i&FZ<mQ-S4e@wUU: ='`*@JD08i*1&vD./b>I%D0p?#pF,wY*Y&bnL9&(Lj4i:J8CzDKbo^tz+.}fr%B=M4D;i{~~->t1F)b3<*/rR81nG/h*|ZyH@Z~sepsUa-v~d0sF3!q0z$L`Z}U9jPu<ih2_<AyC)IY3E?9YAg?XxCcQD(KaW@5W CV0<DCrJT+><+.@B.EB>GKg7FmCkAL/3)NI}1:]	IEn}%c*Ue||~E5 sa]	H}<43!G!H!-2@>SO,nL2DXexCThY3d1KPZ,432a&Kx$8 _DHh,spfW8%]Q9@WI w0`&(YzB>:aDBhY|$|'_USQVe!N--^c5q;oP;&yXns*URr=u9.Oh/2!4JJ~`E%q!}[Zh4O,N/3{ a8mFL?l+@M~+SW	Gl%9PG:{	b;@HQs1!1=Q#+#9'D$z9+'O4Ul`pyP:N`{(gTNUPrZppu/@?<(NEC mQfg#,J~,UuTUL<45L.(	}h#J/;mMY0cDV2QLi;?MSHq	yE7-%eS5P~V9B_jeXiu#Z`M3t5'oUP`52zTtimj*{ay*Vg.3/Pe.lkdq;0a+_t]c[UM'`?kDe*spsX-r5n	>4W.@#5x?iVs[yJvFj`U'lE}o8 5t9	:C{'m%`(7v+$x[bCUIbsXC!R&3:`0:wPW=!U^|b;b;q:zI86R_t*O(t!	3>6c~B[8Z=*]E'yGz?9	IjFO*L3No*,W-5P1gbq'Dc;RPHgvH6j9YxSM:1BL0SWz4]jLr#kA0!!I@=m-X22j <Q9Fe0 p5a|:qLR,|zH5_@-T-DZ7hEC{10{u{M30ky?#TPa(jwXx>#mL@PWK1!.p763GTmMtFIP1zrQKArH~NfqVzn0$HwnJJP%Vv]SJb_Ak)RR @.G	Gv>1Vyz]ZoNnm.$R%OhPoLFWdWgn*x!TzvAJHg:>>>|-8_IPK1tk+7=M'51Se3_GNpROVSfcQc_;6jY[${UfdDAOu[(Jo=Q@&}HH%!0!+QG(-G]/8Vr][XG32@)sKx^S=%YaM'B:4>n=;,Gf`406&c,DgE:DjCR0kSl6 [Y3?=ar$)T Ps$:es,g4'4[mS];GC3[P@Q0H5[Jy8vlSG^UBU9%@kmyuF1f&i1Zh;(r&Z<,ovt3JAM3M})NP3I'42O+D;?<g-(Q4ZteF(	md1Ko.+KKZWek</_FU[]H1r.6w)UQs3T<TtrD`k=Szl75G}/!BRO}UL4b*5f%G{ZO>I<}S5.Js]BB)	$Fnoa.1+qbSTZ8zF7$6C1Q-Q@{I/.$ BIXu?vj	>	&W?z&o7v>KG:IorAwJR?qG!8W)%V64%i?N!o% ?&E8X<ce*bfG_ZxCb&xJ !293E%^QUL/WzYbc4T3]ABfp6,$jn8hY,M)Dos3 iP)hdLoV6}sPIxJ^jsd	^OW$H6p6Z&n2DS5;dmB4TfPI9^p7)3W%IJ?[wnHPpKa[-QK&L!J'<(#O[ce0j8~J]O	mzPG4{RGD:H8UrFeYEfUI?*?^wN >v3b}M.XQ2h04/Z.o[gAWXMwoxgn=1% _yyip^sjIZI2u,]7C	A!a5nu{`GHplrVoLA^;0&#iX(Oa_j{FQt9%(h(tM1$+OSWfcC/6QBh>U@e!E}])G5iyy/wc@We6e$@^1%?eI^ `|sCU2+Cnkti&fNdqzE,=us9+>/ex2:E4Ppz (Z>>&eUE;+|wvJ3iL_o:e:K8E-B>@hTAZ[QEU1>|e+NBTYT`J0!`0=ESP V{-h	P3ALoca4DeXndwidP;3(sZ5);z7	fAC~3 JSKxajWf>GaT1o{_@|I_f^t/`v_pyZB{Z~}<kT<]	f((E	BQS^0[h^	]h2Yzli; R5/Ee?e'dWGB8GY95unO[wzIua/d9RN#X SF*&ReJMW3_G@r ;mu3_%y/:OaG1]?%! /Q[}(MC9i1?I:YAM7!E54-wq8,JJN4lXQM lGkm`:Fl>JqG&a;!P_}kPQ{7ubFXao,1TT^|fq5x]G20a>:D|QEqv5SuuXoK}]& 0 3@{*s7hIe,4h<#h[SARK__2>FG!L[-2ts(S3%ed3IB1lhh>qf:aXZvA&qS.Nl&D#.ewS>FD$p!4kE)-.DarOEgKSpOBmbu1o/$31WJ*FDu4Y^q(T>Dj!k>I,@ZF6PHlOd5s>`Bu?thL<|yYN[KV{E=^sO~x?HdoO2_ALT7xbK;t8/}+d?c;,D3T8hD5U'|	p^flm`NGu0 |+B3Jzr($M-;}KK<QOE/=)ML99U({_f;U:OOaut+}R<`%(}-'&|u&;/ZkpO4P#ROBH}((;^L@wapC/`^#iIoE7n&q;{l5wFA&c|V%r2v'+ E !+[zkaa.[brcQ?v$3ZX}P5$1L1%C]O+<-3 t5	Mc8>*>5L8%(q*vL)zKk!q>N^yNq6]1{{M{Jg	P7N4-EF[;P	9yb@.kQuu'Q=|O0,Qw9NMq?1~Bu9BkOs}QoalT{w*cUD1GW7$u8>@!bw-8^#|Xww3'<4kswOMPzswi37Dw1&4l/G2)|A)yNx@Z?IZd74x{=XqQ2E16q+DT.FuBP$574~+2DGE)l!/c(Y$Rxi2'0Lycc?$9'F5YL%Dgc9R&7+$^O+-;T+Hx.3/!)brTU;-4kBQOqSj	r,FeYJ48Q-{j1}1O$4Vi[MsHNRB?|q	)~Ufm-7+S@x^X[xFk Esbq97Mp4_;ox?pB!	YZ_.^!Ow}H}ScwzHR'@TNKHR4gBrcrDzK):}vrJ0b	?KON%_]	`OM'Vp.hVyq,vm3=)c0fF<PXZ^J2:zoxs]e]	|*8f,*hxLa^;g>4*?:_:(wx	.U;v/F9jcEn>C63UDLp'3sKj_d_.k[-,bX%kw+'$_icU~v6%w9h[0M5$?cAE|YY'Z(3]+UKMA*-D_/{9ENu%K61DpUqW-1YY:d>_~'p$jZ8+rN@[!XS*}	!DrzF~.C<&qzR*'u!4	,!:taISR77MI|H(v20a%LY^uIJ6'_l2djd+Vo&`	3o9<,l1+	a~=i0N p+EdoSYx7Ucxl	du7Z^*L(S$KmHdH.M&r~CpF[h9Tm<BZC>5[KU	K@X#phC8&G90St`JZBU*nS(U7b#Nlfs;@7DVN'7>vh'6F4	j96h1bYkv)aDtZ_'eq= }j<QijxAJEY7B_8g:HPdHqj3PkY~7!/W}G&Z(/cu8mI#G,Xq+M	VsOA.P6%|;:(,(	!.EVQU)wA+8ECv7>{3K1ftUJtF]JC'rAIa[%w6(6z4P98$4CJ+kVS*t=b$Fq2@.o(';X,4uFt{@/ojE;X)+m(9,>uJ;fqQVJaa[6j~IPJHO20fO]#b?o$b!`E`NPSDl$NXN!bcr=>A7z	<UD,MVR4cR31Y;qP?qC<i	]Q[ A7F3mAP8s0TA`|UAqO1+7Af	[ G-|<}](WxnMZ36/<ltZfi(@IS7K=W5:&py<[	MXI25TT^Gswgcm@Jhiq]M=we3=	%kk C/F.+8@5M$A|rWw|,UEiPc^SUsLpM pCu05&_mNV9c4QX_0>bW7>0izB7 7+Xp UQ~@B&*#eeK-uLc=8HP++|4t=q <J.p!UW?VJ%#'d@/)oz!mMuZ 7..(kcts|m]IOOx:V,!C	k^mz+i6ku+*XZ=_6Z7?]L}sFCdIFL5UN]&<vLF/1 *iwVHB3o9W/bp	~i0+:J67~I+/Yw6(>E=4QM%+nmP!i.|*^&>]OX,{Z+1P,n	s@}-)57}+QJa+0cla~ui5.OQx!qYIgOf'6`4H2H{O-='x-aa[BkdhegWJ~++=.G9FeICMob{g<|86L}.'WN/hs%j[TUq~$m)Jv!!v5<hn,2M*;iPF~*,[&MRPc_02 5w/>eY%!{b{cKf.e'rA`#i&.v5+A0`a]R5`6==	G)qa!_xsI>RX~TVX,IlV4K+/EU,oVg#g=I=59)]F-EibJ66h.T#;T3fw,k[^C$V`RI^N1.>x;'2up&(3)v$s`odQC;7De%{(@pc@c~S4Tp;MqWW`J?7)1`Mw8A>A;e|XkaiFhiULU$1E0%J!s6M^Ih'dJ	T%rM5/(OO8PnaNbuU%GcjyPI1K#CG*]*L04hFGt.aCqSa>Jm,z=w?X)4q7DQ7'ftx6q=m`2{os>K@,B08?:8A2%V5h&)4t8*EKbt#vII<A}E}mLu,n$D-'{}',7yy!Tt</9:[j.9YS)2AJ{>VWSHm4.+3%HLR!4KH(+	eV>MAGGz]*=;1LqU(5ii	P5_^V:C8LC-y+52)dk4A^*j*0 E*;[=C6dz(3XHh{-|:#W{h	?1)A<H_J>cytI'/2wuWy( jxZG	_}Tx8KLM[ebi?=&4Po80)IWLL]GOD{Y_['K+tR<J2/ z,8_FM,b&+}aTC,v1Flx=7?VStfA8yt9O6Wg|bc}tZ9swo&U KLBP2$|.UQREmKAy#GWiyF]6C>gKPYGy=N'PJ#v9kF{bY|G_H:{0i&`gpF|CseEM3zHfgMk[!x&N~VMX2Z]-8NYJxt8yc@.Xy]'&W&j)* zST%;hxv1rF=	:tazZb;F5k@N7iXrkl},(1QiIhz=nQ7U>Q)7EMU<Zr=3Shjbr>p<+B?L84N#ypWL  vgNB9g{N*uF5ire1*IM8HI,kW#2FG3y0T</=RU2|{lw5Fx	5+phQekR]RF]vPgVd8@c@^<:Ub>NQL%' 7o8Ws&M8APj)P^>{1m-z6A]J1XC/Ga5:z>7(I{g&%lmnz6AF4&x5d8/uo>Th~kDjaH<q,CTP71ly8;EBVEv/zh# !Rzm	|-oB@[!SKB|`2	IvZ-<vV0M+h:=7+Kk1?Z?~]uOWR^x1&j<+c((Uw7:pBZ]<Xn1}4m?L/GD	HbZL0VKF%de!S?3OCqN<LlUQ *CrQr=?91?`WN'Cyft*Z#|n;BXAWb&/_hW,`N|t8@frNp	!6SwTJ#767c/Bq!9=*HWxx]N3Q5Aqje1mGlYDL	@f,;MS;7^=^B(&rK!J^Nlxi:/	|,%K&S@YJ7zzbRp&.iNf.Y,6$'TCV`kBpTZAX<GX$gn5Qc`z&Y_HX4Kix8 Xl2l~Ni 8%)Cyi)t>'J5<-w,tz`9SH/eK4bg5saV^}m8NS+>>UDm`$70^>7iwP`5`9^13c7e:piA*`>C`9qT6P&][u@|E:n'(Z0zyQ@@Z4,Wo1FF:[_r>s)st{>.kQLg<5`tc4{[ELN,m9ZH@aO [?%mz8dNWJ2:TiR0vF9_Ei_	ze7biuVw^E_oIN,oP21#d_E/w]>$3t0BSN%8vIAho[qyNqU#b{:oH%O*aTaE@RAeF`FT>!C/+nPd,U:_ATe8aE`Mn>F5!7,0Zb~cai!f}6#]&snuC(:jT%Z4zl}H0O5UR2|9RU$Sc+B_Z0B+peYC`Ys[;tF>0(b$wHyxxaUbI]	SKjovX!Wb/}}.'q1:7[)a-}9F~^T=ChZxv+?lr-U]~	zcJkg^;o+8`x_;M7NCpTtMLO[xo$^&mjW>s{/_Oojl^3(2+8%M2,1>g9S8L(M1u*MV*F;1_PrsrK(]A&7+<:|b weaX`%oM65 ian:e=UfU|G0]B|_pl%SFsW8(^n*{oOGiz6v'	eKV_<>< P(aE$&N{RjD>'MfROSb,mp0qK)!^g`aPDA?y-Q 0iOds3:'TQs(g0!-'@<puG	^2?238x|u1F@.E<c}{~/T*NmpxlGH79f/aS*V)U1LF=D-r]AGj=(X+^.i:UC,1cBA4Rk4@6.h)-<ZA1VoiWUcUPysR.eFs	(y6L/)C'D67Z(nK#Yy%caMdS-$f{rWJ!^]+`nNoHZ-A1}lpa,#y~'|~K<yH-l_LI)F4=}IA	3Dy+Er	9	b@t	=hf- ?kAQP<09yy%P5CkMQW-ZjrLbP~}`G-BCE|1xcp)7 aUKl:*c'h`%7|yK9&	kA-gy^J@#6`=22zo U-R.TC6}2LJZl.5JB{1U'8OC2O/ivol+ho	iA8Zr	f!{zRg4_iD].m9LfTt?CHJ4:gSVCrmApN3b)/M(RK+:kJ#wai)/7F /_%=HWz`0U9@$|&T<30N/J}kg`Tu	Ma5<(87*7Fm&[F+|iz`N!Si#2T6CJxC~OTU+hSdRGl0:QayCKp9.|q|Q(O*0GUZgVgR)9@c[bad>OZw/J8W[:anbQ@+S%+ 2?7th-ie*y?(`fO(#O,yZ0	:0o0=fV7O[:6z].bJm3[WIahO5A1G< *46b4H8x;$27O9ieUK9r[nm!~VILAZTw/P>eM|d'zQnt=OR+	Yi1M?{CO>	 ua2%s,^TEl.>z6Ug8Fg[86Pf#m*n =Ma|&M^.sQ~`f>}Kq[SH!CevY)-1g xqJE,'=TSM3100dgQLGOKVOg*|eD+`3_JSN&<vKeS=85sn<musTwY)AoBK:?Y8{T];(RI@Y1Kc)6=sH9dNqd*-'#>nu=IN5AF.%u9:m%>ma[jZY,*!=zR	*TZ}L7jux+CbA=I$151%^ds#!(H'-x)Ur|96IP,X=KIOD|,:5f](ZBeMP^[DMJ;G20/T8`SEvoetH0n	W*A<3.U<AEaTWN~;UZKhtRSYuHK~>_|]48J8~pKn]P^M%o=5Nw8nU(V5E&@Pqy7Jw.bNvZ?%%8q0ndcxnjLl_9uQ|/E7A_fz~h#h,FqdO~#lW(Xu}`Wkm/ZT[S8*y|$Aw=lJsPrU@<[KT04QmD1WhE,)RU#x{).q4o9.0jj1B?;&(dLe*F3zw<>lYQe68/x2gdQ 	UciSK8fS3Qe#V4lTt4Ew Nx7TR<aO@K,)W;`AQbGh(.Yb-eH?c'7@:tHM[jD;><zAS_k^sq[2_K9#URQaD)	j}[;ymBi55SFbHs>-4X[{)~Y:T7)`9XB80vfGm@- 078Ey6)jAJ@w;vxZ])C.D%0qa}[V(KO.	O@YTtTET<V^&}dGdO5xE'Dk^3Nn*H)B|DI<QawOFDT?Bqen7U:{SKE	O>H@=P`0TloslYCTfJT~,Q)owB>0#;#(%G2W:Ga R}BEdRks^^h]xw!9f5cpRQp:?H@U9y2qq2$6~V!~A8O|NCe	W/Tu_XS+VQrKGGy~N	2aky;4	RkWXml-[o>j>#Vl;6VK#uIY7M?LGc~:G`P.6D;rCf$PW t$c$os:hSBn_C<~|G(q7/Nbm`8!)%kg4fR7tQ}u8*PA4GK|sJpJ:tGpdXxc%,bW.xG)}8W5=d'3L?)g#~`dqgh}'6G<621e&2<vCyNZ;%:9W	!FdqODs-@9$'f`Oz^rL>5S~k;>JTena.$b%xv5MPsB'b3Oi?v~G$B&{@ixkvU8$9@$}iCSS2d_H/ PP8y0;.(G;a7 u2O7RRbDq}20o8S'^Oz2fB,L`.#dqDN Z	4B~r@nRu(i %d8G$t5g&{so(j)=M#My| 	|jFd*=MHAv^X`.Tjnv&A-!ab.	TrQ7Q,ib6%zGP2Q3dZQ'b StB-sgr.Y`P .c)j&0:=5[=BkiSOZI	}a`N%!Nq8V%&PF)C|9y0`-p/&ZDNB9f=HtnL{WlP=1-HOCAt%? KSiPh_.	;*:YLKc&f=[sg'#?+ckkf*{T~Qt+	Q5r+y jO.fziqq|!-RW>F;$/[	F	D{7om1NUZ,LqF&qI$7u{>l/H#'IWU`kZpx4sa`}8@W/RIQOGp:$U2#Wry]LU]o;iP1,(q adlVC};.'P4Tzp$,%Ai^Io47 laLv?88PN!@@MR`sa^BgXYiMN2^@X$'8cFA9PUb*$sWW1K}	/fQQ(| f0=!=.Z]W3W)q2P'Q}4};m%e7H_bq~0W{@L)&!G'gRW`(TK#>	h4K>hCn%vm;9Y]s'a@S,jyT.D3k+zFI%v~u`Cd,<{?_#(fCA 37|P6r+K~J<$R^dELZB<m[yk^:4H{1d`	Py 2W3PrJ9o!.OU0n27)aX&.3YN/Zb]AhIRT[?]XV}wUEFQS<vGnp7%L`MhmTXpsXJ2$-OPCBws<bV,F'A=f5RK<!bQ.#'5WZqu@O&$aX9>W3j [4+1;<h$X3Yq>cSFU6m~D6w6<w=_iHN	y2R73zf'JL!K@%+tW9`yH	gK,i^y	+P7Ar h~ztVQDeE/[n5v$@.R~tE;T4o>T9_:JHt2fG	~&?)6V@TE*}W+YXR7C0hv;Wz;L=&P(8F1bT#l@yde#U4,#VXuPgIeda$5ZyFCNnXM7)R4BXtl3:	8cY0SA/Qcsk&:,s?a,di~ng{Tx,Mv9.AbM3!M|wy-hV<@:mfIb6;im>2:ga;*4XBp+,_	!)|{K{!4D<J!jG BJwv6T;(N74N_=l|@Uax;|1BN@CZ=Oztquk`!dgo1NL-Lk8Y9c<-.'o{HZ%0`E/J'',<~BTPpAP &zh&2j7eKiJV_-P1+B]BIJ]n4h.-P3P@Au2GYKkORfDk5X]~}-Y^EN,:'%uL/(:~lTlV5meijLT7.JU#Pf'(6w2]KOW]#6}EpbV[w>K;=c^9O)b,OVwvd~dK&NzLT-9m`	`'#HRTIiYA$]svW@&~/+^P4BMS)w,Z:f,$0Y6|s:u/^T#}x0^7c]v029C4OgQg|)`tlb,jz[@d}5?DVfa76j~m-aQJBFP]+'XN`2f(C`*&l_NU}kM6GB'a`M5_o/jW:-z6Vx6r0Pp#0W5b#-Qm6K?!I# E5wdQWI6}< U@1 j~5%4rU.h(Hxels(TiP|)vhN_E=6C.UZvI_)/oT5iohU`*,Oa24K*6zV B6E'wuJ.-(xO->9(MRUn>NK#mGR['9NO*_5J}{|*-Z#K]m(tf.h.$#6OZtQW/fi40%tCOp;&k!Z'g'=><EA4vE~|h3 3CGVEy,U4SJ/('>!?jJFMA%=-ObTG4/Nk5ylRko uGjbpLfKKrMQ*?M%Wkg$61vgbv2 !)EH_{GgFdKlcxXb+6 <5=DvfKgWNvB|=mkA0D'}8:,L3O9b+JbZ}ENmmf&4g%:Bdv{X'=2%=+U,@L&C??}vg<P0  ?nr%!P6&;8|K!;]I2cASB*%ihY3[nuE/vv)f0a<C<6o;IgjY-X}7A11v-X:cmYI 6o^Gh'I&4vKQGJ,Hs0!&b>~4Y{=kG<@eN_0g2$DAPmgl9P^T [/R*3cJ%TDs4x/Z	L	6}$DtNmCg<O|4Kv$*.ui!$sV Df	vkpe?b>FSaUirA}t_pbm.Jzr.mme)Y%<[x*8p	W:	2*uV7XGo'A;BssA<:xA%r4joj.j8ziXFQx ev?M(VQ%>Ow%T];~uuC~YZ[]ndN&CyVZr?i0XyK}V6#6T,2a~P;dgFOS*YTx)''Q9x]opBTFScL'YoV,6CYaEn>r/XQsU5Q:_OMKSd1K3IuAuz^+X'fP#Cg7Oe|4GI`J&Vy`^;qJ>T7)r'DtKntR0ERbdMB(Zw jtRNR`yh3iH+(t[An{Lbr?v!HiFA3_E!pLoI@SabK{h^,0}B3Vmgd%S]!OuThx4UnAX1iQ3%ZB5MeCT=(L,o/5TLhiex!y3ZnV79P;u%8e&|v2/LHd~UD7m-Oc4iS`=`abLt&Je!v~~.0	U%A44]0BDI.yf0QHe	+Xs]{s,&'D/?e_=xbMaITksUfRypKCHGlvHOSY6T5f%T*	`:c''bAXbZ^p:--9U NS,]*r%=0&&r{^DcR+nS W)l_|&DeMLR9g*GC|=FF:b(5X$g=!6dX?1#Cair=QRR'/daF07IT8VdYZ8>COY4r^BpBOnm6J!3ZDY07?>CCbr##~8b6u2YS_vV)'Nx+G	CS`R%JfNeE>h@p]&a}6,l1`Ew2*a5^h0azX!j+r1VOn%4bL48yNFyg#-N 8V.|.	$IRt{hm	k~&7CAce}6JQ<:WSoq#cwJma=m,#Ta'C331*eFR*5(qbum9xU0raCtk]dG`bFc.HoP2A+SY>9[r-	HMC*-EohNXPt<u[42WR5]!_ay?V{!:O+Vwi35%lZ+Rcfk1M}o:c 3hJF3Zd1lK'R?)}?C&N$uJB~'%{?I6h4#E~(ua~	;<T3=Z	6R h2 'E%&n_55#^ROXM4_R1*3ZS9d&SpdTwQbD@}2<`[IYUU<^	^Z,1pLV948<#7A*]1$Mh'Bj4Vxh89v@:b>*pgpDoVE^qWL&X{`&JGd55{'2gQc@uj5fFC7{_d5o6~_`HB	A,]w~'[aHvlOE-.S?d2D?/{B/f4d`IpUUi/t2_Lh~ 9Nr:DOYV_:]lG3;c6Zk3`vzGwcYs9(LVnl#UuVC;Jex/G)@G}oEFXnFSG`iUP`}E$}g`[>v7hH_LR$$'jmaZ  SF?;x{I|/ShP:q#`.xGLDg(~B-J	R+OrK?-@Uvwv#O	CrX_]=ltiVRZ[[8#;,g[+$B8}(< ..4+8BNF<R/p5S:8SKpXoIW*tYYI }+zV!?xpZVUtZR|,UH7cIA|]z9N>/@Grd6	==7.IX#5w?cGN4`!%$w5`b(1FFQx[VAU	0UoJD9h7(dbYPqn9@F%}{+o$LPVsU+B=ko%K0X=y258n!0-`;nX;cW{wm	cTRM8meF5L>v_wTM3@RR@I,[B]zOP~2GXv]|WFe!.F	kOje3*BvGaUA4bfxc7b;&JK<2f5.+B	pJ3N~OC~Vj9H	k7[#]WYL.dp<Ly7,9dw_iNB,>`?d ,e;Uu{aH.>cYzzC|OiY8q?&`U9OTdnAPSaIn}>1n:y-FKbk5?;`,$C|6f6S36dhAHF$PS(JKL !q,%2D;WzB>?V~UC`)&i[rAme9yS5i:JN%	OBU6;Zx?/l8}h@7cwWGz	_ }Yh:-sRTz8!>?nA}^d9E)QC2./`m)iQUE)f@^E%JYq =thY:W*Ee/<q_~e-<%hw87/uZ3958@?FozDvzRJakma~^s)D/rYg*'vw'izI<s!c6|(X:!C(:hM0gK-ri11)yk3 FN-*#bze$~36J	o<AAB/c0&1hw8k4&$hF>$ntwC.{_%XC):-[4M%JP)MOMER`A!4/2a'>iC(>^An#XCM35Un/5%D]o%xSL$:Nun 2f_l^'hK3[>T%2&wT/NS~P#w =x/i_b66=);d3@y(8l]F`'ZV(r' dnu4m)2VN)U4 cMshG9	+%.$i(.l_(I?4qW`~t>d*`BFd+o%5cejV0ihh Is0i,@q!fTt5ZtJjzHRiq~kWQnwCp$,+zy8R4cj;[vcgi;4ST{8Y7V&Zv2Y%g3k0,UJq0#BS8*+#dXaAx[yp.V r~h>Ps;#W9%ia&lvXAY@*9	>EG`?s20H2;zg	lxYm)Y3dF/d^	O<m;TP.gUad|{g,*Y^7AMWs?`z%4OICO[r3~LU.& |xq0Xn[>$oi?-diD&gfj,-J.rLeiP?StcX<)oGzwMS$:eM*]90^Tx**)?5/J};w 35UJL~VKz*(%p=>ajIkV(]AA,a6[gl]Hb)5wwd5cdY!>P`5r$8e3JXcg*.mXEaD)3)&BR<fYNJU[Xty?+Q[>/zvs+XPBrTW&Ey!H%Xo&:D/|7EZ/FBRwF^Rk~x1~yZX`W7S;<^{uxXvIpE`. XfnXieKH+fo4m/[oCR<$Xh-uFr!zQN(RUOqO$4yf72$[a{z2]Oe!!:w;MXqZd{<83chKh%jZCZMS]d1BP w-AF<@8L&},29w,SvN+mL~]'E?Iu&X.]Oz4Vo$U?=%(k&wgC0;)!<@`'#F&4f7Rdp'0r75$,&`iM<DblmOwL_v,4og=*PdSjm37^([BGK='dY W:`[Re/6yECU0v&7*56](;3r>^)*&PT}ZJ)(D#lAm<2Z]k,OA{nDKcB*ryf$sxR	HC6w)l7C+Ya''E'~RJkGb=]YHZldB.	)LN[S.^R9`@!{>a2/YhSEt[1U_R0QrWZ,0l&&Ir7DjI/VD@pk#zsSr;3vqDjUC~Md]'8cL[$PPTS_0K^z_inui6KIGVF$qK poRX[!Lax@s/+UH3	ppER8F9t FeXoo%.M'G~NG7G/G0[od9fr{_  )cj2.ME69G'!1lnB%4Cpd(l*h]Fq$HJ^t|`XJ66syXfMV1_>!S[L	Ff	{=@8q`-p!}`@QYI-<u<#jD<Uo`|JWX#?6{*=lZ3Mm7E|,+j>h/:y_?SyG#lW`ID)IG+(=i?`r!Jn,]=&89kUo<QlB)c)T0+'FfsqYwV*0[Y{Fp6xT+3B=&C*~,jHelAJPNjx64CYxA}qZ!uk[i~uL9fscS+lqPMpagL7V`c%-4&H6]Gv<H fD<0PMRR#V2X|WO%u~e*=W)nJGr~WWC;CG<9m?Pp(#W..qC@$_K~jLY1#82Ei[vw:~O!@_Ma^o@9pQR7D*p`^xqOm&?Ym0LI`>1QOI|[4?Z#udd<qYzkq'r5Au5n`XFpVWEY&GjY&kB	SP	ysZ0(r_wOAzbzh9o*^&4562I5T1:OK|,abf(/saX'~VIfyE/kOgnz*9'J~hz~S%5.-r1]zNthh;-t{)r??c|KYoczkGoB+^G>pX<S+'^A}+B.Juk_O$,8i-W.R> O$m}Y&|TFWTd'c8Q~+z6r[e	2TA#zD*?&=V/=z~]W8F!IAqJfFf0A@JmFEFMAu}yp[eiVO<UGf!r($5K@Y9<;gW#JhoH@vSBH^ABTo`D;^J>eIG8R@Wq<}}8H^JPQ:@`~c~F2W/qrPy<b2bazLY>Mj/&1c<5yBKD^mXc'h;07A:3Ma32zyT<-8vM`)O+3%.&at$78*:-L'lP=t]Dy~m^_!xc/2.. U?tA<Ep~UJ29UhOE&f	n5hTRW_M[UbC$swQy,Yx*I4W_+h%f	:z0*Dnh;w)88H#_Lz*HF8([ZSY][b&/(b0KW!qRV%gOlX(H'<-UEB-S>]Ir$Q+xl,gfFEuKUFXb/!-1%'np !*BV	TX$V0v#f/G1m1	si)RJwL-H[e4vfNT`bsPV;]6Bb_5e7`]N8kq{=Vp|FWO%14	|jgR7q8P6ug{@$%, kOGWt1;N23m0H7RGl5ygA9/SK,-[rR{5*V:{][`QW2w`8nBSb-0[[`90UH] :INoo^,k3AE*szUbpkW^oKv^f%c~zh5%,N-RjA3RM$)t=^C^KNb=EVFBPN=x [ 1WsY)0(l~ne WMQ_In]7j-I;Z!8a6=axEJ~;v)(Q7GKD6N 5!vH+Hk:Y5)-<NSB&pn.4-E?E0atbL,[,:n]kLtuGr{45w~)Z5PW6yR-rc(IQe3pcB{}qa9!}UEz[.7!Na*][e-`~#a):5U7DjYm|RR~b+!4(L40kSQ%6-O7G5idDs0/91Xz4XKvUw;TG/]4p9{N(~xv$vLe4eT11;q	!8^4wg zi~~aKii`K.|v6mctV6?dV,i `*JLa7Lb^f$Yf]5/J4ZYCjDe:.A{^Bmg5R6%1:pB9Rqh@MRb`X	z5|iM5<]P$ #qHS*2y@X3S9W[A|B!FG/(X *)t?0q)>@`i'aa%Be	BWRYawFy#TU+j5p**9P	2%t908-^9,!-f/[[7cH'izyBsbbvKb%h1}H*ww,fCgWVg'E^_2 4A%SN}Bum_4Oq('Z>`|taZc&>jS*jyN{J3'dmTk*s,X4C)<ZL|LT$s+5'R_'.2A	g-k5^=t**DPdP}1Ojd={iivA`EUiDy~Tur*}Jw{UaJ5bjXI *k+:o9ds(EW5]&RE26abJA<';z<Z`2ED68HxK$(}FF-C W*Bl14>?<v/=kpHy5V]+#lKR `G3.we'	J'g4s:4e<v<sQbmM#xBfSV<m.4 *lZ+_2HBavaV4AJDW06hmb&UB_d4vh@% 5kg(nur?asO(2VB!=Ii$qeM84&P%O~3)AL4}3gEY[F2*5*7^u&?9yhVwe;,zabVdW-n-&+GET9XBnKQ}YbctMw?Li|QBR_wjUD0:zl=[rXM|[#dYEx.`6E^iLC[1^KRad;e7(kvo|OZ04kE~IhcmjpG]@=jtwu;DP)d&%-LtRj|s#,s?$GimAy-RVibS:iT'(IEr>s_M9yf445, OxmX{U+Bb)q7{m?y9sW`8cy5,l}|u<	*l5A7>S2>!M?=ahO7q#zr8@2r%!7%sJ+wxb0, U#)ohMHWG)]nN17|hOPc%**KJQx2W~J+@AK+XbV~;DSgYa2rr?./MD^=H(//}2jP>XUR+X]N{R.d2ky9=xR#T:pXkm(jD8:zR%YwX]*Wip	`7Qzu=T6NkgX EM:)n^*vkWq>B(ovigA&DD[V`4Hcs`6*R{woX<AZtS_<D/}+g!zB'fbwY<TEb0gHN+t-]+{,NkqLgD$tRh<N-x~V,(+JCxzl&.|B_^^T7J%,#mEK[L@u]OEs}EM?mm<_csgKzgw7Rl@3Z:oBKf{nAzT!V(->scf_AC_#sxq-sM_~!YK`SsD(|S1?5]824kJV<%	t $B86zqm~MFU`6~2k!&1Kbe'C[5I u=X*TU2m:o^b}Nww`_{zSoQC+1D'3Av..+<05cO.)FndMxWlAbGeDqA8'yj;f7'gL%:wm#k)tuc@'wJVoi~_^I-Glz$(kl.I&WZ{>=<R5M;+`v#CNi .%UMt592rL`+y!fc9ZQ69BsjJY|6	5=Q!Lc'{ty'wmbahApS>.?J,FKqW-]%;QkH|[,F/4VZ[lyS.&]bQ5}buIvE<~063H94UXl:-L>%Kg+yWehh+ 3$j-B2v0 QLoA$9?c(,N/y	DG!jm!9!PL<*X!3k<h.4<&I)sLHL<E!~q+|V5iv	+DEEP8r}10?|/R4yy:_#3>{Z`-$b5d_frX/dz%1?qRJ7)t+=[Ncx@F'&>*kXDY3;w&U|DX$R^uy;T<2oBk**xlKR+/k~(i;N=m{OjK:c.Pf'.3}f>q}<>{}_C~d)Z88ant/K}&@ULJ~AJgLk{vm31Gdb}$/)ye]P4#v4iMcIa0C^,^,7$QPhPU~dktSzBIBG=H(8@FjS`Y>U>S<*,>@TL9KcRS[6axY52{Acnv<F`)n/r {dSW?NN@)3o(SC1Lc6U^7,(M	P?xU	_Ik#vs{a/uaF:-Uxy>^56H8.Y5]PHd;+0$pvK 0o}`:F!(e9c$2('t(?Hc^wAvj#(<[;$mRzO|LN`+q5ci695@g0BBcDA=6l&CZh^L0NVx	*AOp?K(7|/G	o<0	^AbtF}qgDppPGP226=8eJ-KQHyc,A>I>FcJ1K{Y<94E*f#&,!:;Ehi/KRj }	')HP0Z$&Jd4fE)$^|N3Sna>GO<r4)]J>;-&VNHbl@vU>W1&y)lr~RxD@wn[l3@*#b #;dRmw+(Xjk3!39m<'!	gCRmp2R-I9/0!#8wlYN`sc$HOL`gHi+PFMbAZ.ld(bpsxKg'E=KGPB+*oZsYPQ(iE	U.dX4RT3IV'au'/B,R>*[9<#5MW<dj-mWAF9`9KOswWM~~0orTY?EgL(&Un$y) `,`x-o5<%FtHYJSN:^g*4if=@;&lOi>Tr *FAXpz+IU+G>SN/ZycV@g#9)<rl;*yO/$'P sr!v0TG?P||kd8M3imR&~@Y`{1>}Uezmq_PV)MP#&JnEZ,ZPx^LM?b$$a3;VSoGAcu$dS} x$ht	*;WOhXIDI`JN78L@)aX``#R1PN@hA?.&N&-ZbM*0Ei-92RNtUK2%2{l+B=:i[43i&53LJO40=.yBQLf|Pc?:.UKH$8C <oIq@SEj<b`I<Fq~Hy6<(})*( ].=Wv}ar*W7m#tyDn`%onC)$C,<V.6=X~=7F6F?/-=DpYLUP`9*RB/nk#>p40p%b}yVHPb%Ewi=M]|.]&w:u?C8$(Qw:A2Bv7FW/m4	e^HlaY[%v%y,]4i	66$Lxuq P)c9b5MR(1U!.|Nh+c&c-U$OeK|HND,$=Vk3}gZYWa%PWJ?6#|hd8QwQKC@'o;G)Qo+:9wURE/.=* s`Md'DXXxZM;EwY/Xk>iZST])^TcvX- $1A_'c~2o?<]?W	k&18c8S+OF;ivK@gMyV'?W,BG!2OSHf0e;jk/kM(U<=8<d`.!eufBHp}KN6ouIOxAP,7;A/Fj:45l@zpVs ;)mw(4PiH4R	gA35lDI-,8cs>l5CB7UL6$G:B4Z+#]R^)%%%YA/uKW Bt#zd}0&A`}siP?cD+#h/W=nB0a;C_WW' {<SfQ,sjR|BRw=ear6'8*N;]<8Oy;X#^sYY8rZ!WSFW#!nFOC+ns,.hv4lGn[XAd<ZZ,t/	#Y4SAo@.hmW!,:'U^Fg^CnEe):M2m?hKMBPd.Qe4D*`CBlZj9k&$~i(cTFTd^o?Tl=YP}q3j`>mN8.6hD=:/mIS.$G+	b]7{_`MI;G&=7=@Yw9aZQ%%0>i( 3eXBDTpR5RD)#9Os$&LCsVTK'm}mkA6;K.[PkS6-7RM<bSO/yGa[{RNLi&$r%9!YH.`MIE+EZ+	]E.Tc0{$t1-7Zkst=9)7BNMAuIvM^!I=	YE%+a%*9Ihbc44LxB/a:PXS@bQSKRyM|03eL.`fBq=,c`Qv]:55?unlf'KKN=G4ZT[~uAuZ0A!yiNJf*Yvs4g%k/dB,	Xsm2x	d@g2ES7&C8D-!PIdS<5*HqRJt4Mz>5myd=VUMY&KmLrh'HlczSX$F.lWKka,YvImDr$]mof,VfTDL(+K-`<pwb832P^^:+HuCEIf'I#0{fb2$$wv]V$+Dy'?zS>m)8/@^txRQsTX#X~tOUB04#Ae&|hT':UkjgiNo(f[&7yqB!n,RH$nBwL>w(1Ge,Qt:l&Xd[<HB0!dF-'p_]n|~#2Y%3)I@G9~b*-;OC.lp'pmT$ OaQb}Fn+x-T!01{]U2,U_&MMot1tX.Z`x04zJm:?'>sSX&pmd+BP	Pbv3NKGy.C2]3y+oa3^D<s(IYp?H`)o()BJhJ]GSv2:2n#^7A}`d+=}^D2CZw$Jhm <t M9gTV[)y',;@u-ObP&qhD~kd2VLA VFbsb4	|KK8qCX:7<n45X1=DRtC<ZVb5'|qr*iSoiLy_i1gs[R!mbQ!2^60e9L< (`[Uy	fcV0&~	FZ:d3L,lH9P^R9{j?$@u^Fd1Y'b~HNi'lX		c~CfJ*Snd)w&w	~JL_s+kNDH<5G[eKt())bs8vkGB=nxn]:Zl)eK_>iRUM.)cR5{TyJg8Y%i_J<|v@bT #Ni]%7KC=&9NmAA5U3bBj%(@LN<?0Y22)|ic|UK^6a<g^)bq,29L-6bJ%w^@|UVD$EHKOd40Ucj;I{,I`UJy-Mf-XXBP2.4S&0-TdJkn[tBX4.-k,.J..T'@SR.W^E oaW1WcMTO_F|O691FBvHP*RQSHSL`{Q;HgP=4bp%yWB=8xE,_/M51gW9#`;k8Cr$p<}(,;b:)*wjCWYn|QU:lfaWSXUh*exd~yukL7`FV:V+ wd?1m<aFWN,4=tjn^q7;<	`  R(0@f/vSW7 [DbCCa)b:#pQvFwD0Pr%U?9bNj~u9-[-SJW(TnaNBmb=;<9X>*o-H>D%%*ZY8_3.GW>@h>eD9':]W'1IN1>p~P^]s31eYnhjMv9G'7;Cd]0]y[HiYWM}%s' r56tL1>GIVIWAr<9av}!36PRA.#)4[DOi&#sXE4R_RX({n6 N ,X?V]6uvlm(ou)80i>k=UYW]l	}.=f$yKCidy(z-)JvEZdM>	,q}h/vJ4da}l-WN2|v;('%Ey (rpO*6pWcB0,GlE3v+< +#]1JEL^y(uty.u~d=JMxLShIZ`9JB77^ :#_we$Z~1gzX/t(P0;P0r=MZ,,PX*SSvDO)439idm9`-!gi(E?&i)XB-H|z5Q <a,9f2-P,WoC[+XA#._oAo8]+Fc8Tat'#.~>tEWaNuH,0Pn0n$ 0'Ty	s8Y>cGOy}lx?xL~L=ejttqbUKDTQ19nW~3x+|0GY(l%)CI(aIyKL?iO)}3l8%&0W4d:?>FAFIhHF+hGGIPl*W5!X?`F0	#hwG	lByb(YXT hyQZ!k{X#BmI;b5_AU+a#Hv;;Qt@Zd.+=w<HZEu+eG_tMPqw&K!#e.1b;W?CWiRSdMy$!nipKyO)9Jl*$K41JESGqGcLuIlL?+,*1YUnBp8uqmy=5h]b`F %Y3Wv)[J(br42Il4EDDWCbGI.uVei=G)aLzHt<5psM3xpusy#.bkLz:~3]	e^.i@fOP:;oB]OM_nq=?{K:W/H([wiQ<dS?Yo84kRK4XNEg^UtAt^`N #mP)4 LM/ccC,i,??VO4@6-.=+TDhyph)KdI sn{`)oJ[nw|/JZ$o_9I)@t%ka1JK	Y3uY}0itf.ABcD{P-+/zi?omEnTo	Sa,W=yOe	E4G=9K*Pei,IV=qKu.kQy+Omk7Yj$J@<B(W`$CAi={v?*pN,:eU@5&T e2^vb$w=P4-TIlCU0Q(^P1bt/,>c`[2i-xfz(p)(Gls8}*p+^Yp?)RAx34NMb21`_gQpBI~e~UHAUu'U)R<kWC&^Zo'gTksErJ11hA$i;c)_M&g' ]:P@L#y6-]@>W?$X#zswX4ocoDhPUdSF-vyMAce-IIPa7mCI_u*c-MwA	MF&oLT;#^<_<0XO1ElJag.CA5|]oC ))0d	5,6uqE,	SmZ3)	]'U-oUZgGE*QXF1:)S(L)3%C+P'B*z@CU)/^p/}n;RsmuMaN	]24SAM#&2D;I..++|4Ij*dJ>4je0E8Q{Rxb &-bC.CNcFht_sMTac;xFS2qIv7Cx	R1E.^v+E#NL0mGNZ H#MV$Ant(ZpM2G-^QDA;*p`s+c}O$z?>N>Dz!P:l%u0`(c1,5.:;[ zeJDzJdYNb(fsASXU89[*xk#QreOe!?D{=~q|),,1rr^AdFGEZYof!]3@sL6/_csmPqkeTyf>r8Q1s(m1X jD1I_EJPxO}!w'uZGEGi[YLfy91IlKyhK `{Xt2T%DU@J;hipTP[)p9E;MCKubRR3n2fkO's!]&yFUYatZ-*~WSoY;_[weB2]3:<4*/^_Kg?:M8lFw3>	k);H	Q)_$@;A	AYz(;m@bLn3X 0,rj-M`^IA4W-84KR)0TvR*O0>D8gX:&DQAI49pW:W72`=Z[AMUd-;*[]2b#'/BbRdhpD-5PL)#^Hd6'(+D9)L%c`v#adi~HEGkKFedLN~y|L(G;F`a'O0w$&VXh]StvwL-MaW):BC_@(rN4%GTj1L3sqt,~=,{Kp3Bi/eUTM|^q.Q9~DqEoB[ja{zOA=*Gh1(-4$[m*%=M.figu+aB^Z;JNV%i.;j7$IN)RaKNX.M#L0=	%%cD*?>7pWuHWqb:%?rEAm:us|X#]h8{#.wmr=f/QCd(WKV:P:!rj;NM8j	VvVMHY}AKjd:qz5ajqS01>B|7[[#^&THDTgD[%a3u	+SKgPi),JP;=>GYv~mxZ%>-b.9rwi-E/zS=cF(H>Ql;L[p+_b^>M.{9l0qac	b>EdJ,Xr~Ov[FPsm#D_?+=DyeL-}=4%>03*$xMG`<k=3F9<EE*&yHzto6dIHY	0TF^C.v&sG`tr.@4=>WoFft^I{(.Im[97c*>M:Q|-qQ%lp:l2(zfzr0 ]6Dr2c<68DuTsN+0	Yh[a	V?IDQ9J/^$CIztP$zl'2@SP::m_DCQ>S6gu&7s.N`+=3M9'i4	bNd4!nA,2kS9}xG+Px:!L-P,~U2:Y-r1P.WVRl.HHRNX Zl22hJXDI9u^9Q-)/%t~fT;&I+b-Gi>*;qR	xl`	4BIO@Q'%1+%a?A#K:.VAd	1YyLHr$HLY`sg3ZL'mc>wXk'PS1qEWBs`0 bEAE'9J<pH/QmM)|YE[adj1A~G.35Z~YNwxbIGz	|O;.qC~_t1,si^'y$FBUw7!b&M;X}`:M=@twNT-}D6Xf-BY:yPB7'HBNLY;Cw#RR#2T}c@Gzu6V`KO+sL/1P]b]6	Q'c G/QvT,3[o@#5rAjE	y`azl]E&'3;q16=:'A+IFf'T	`01ryN<8[U[,cObgUq$ CBCbPIMHvC1Si1ie-@yy [?NL@*byG0E@:@qk#f> w#H:U[wa;`M,laPdXfM'O#E5QX~b/&*g!cz6b{t@UZR|~8,,86&*UeVZOpzDso9#aBR[su:-Qw4P9j6O1mI=4]cx/:`KlM4n{E.)/S .^Gb#_7}(M7[3aH|G{u+DEB*9Fo<wtcc$^2v?<aV8c8h1cuq<I686*$=?rVQg7[:uL8DSbNdbRd't6Y%eS,!p		LnL#3^]gZ3!H3D0_KJJ:Ear{ Z`p{~&|PS<%F(mexDVd!J]Stc0T.qA/{h?$Lx?`E-UBO[!,'wjQC/AO~h=^I*ctwe0_EOH4WKOnWa21D4iFE0/z]EV`]0I!-5K7:Gc34=hws!ChGHh4M:$5;Z+w-2)PS=GBP5:as5RXo5X!=~g^5/!&Sx0d}R.O&sslRI#gT7Y2_bNsU( SY%_SRX3w?0-X@Xw>x36@,G3#X-/Q<]h/i:oH;gBx/nHPo5	h[d2%$(L(2wfG'sM7DM?[DAIWr cR#y4N`/rnSJ2 ,bT3rmM},-XDfLz.^D|`uV[w[ysj*8.MK3T	G!-1nO:30b]6	]O1DUpRPlQ6,/>6<U&D5$k0_K1P%E7?48#(,VY;z,nRR%QLL(Kxqa Pc?021YZ`3HP~*BO=rZ* Xm+6V0HJ8!LK2)TH4)EnuLS~;n-$Z1z`t@V!OUgXT&WeG]U8/Lo>W	eo=(HNis$iGx?T6+cV'H	D*Njcl]dT.rqAZ'/dJ*<]b0QI)w^Rv7dd|s	?Jn mLQN:Q,%an7DDRJM	tzx3&`?E5G$O/nE43c,(	@*wh8{K#3`	:zUd6FF }-+4TblD-C!g~uV*u6V`GBovR9P?z,-GK/4X7cJ^9VxEwo_]@?0tHUD9s[W1HIY3h^-0WCc(=KX}{JIp(=b[PLGFi@TR8zX9){E~uI /*^8_UgGI4Ju`-$9)q[[CdL<doMRosPl*7uoHUAdJ}=$EM4BUa71cGI}/;dFG)R&>8KSkA3M>zAMVT8C-gqU4$08[t2|s%VFb2TI1Mqw3P;b&cH_psSN`uxh[0=AR@e}`])pQ@!-zbh-},YYT~ 9l)HBqcgh`> 55i]Y+L9D(K&9m::<CxGumMq=A@w*L]E$3zA Mb76}xMp806K1vn{^4kWEUaDT7e|s!>bqII|9IgUTjNlU6-K&q[RTcNG^Sd=j]1^Iik}lQ0xI'e#ItuniR+W(Qvj[{NAs}e30:b)!T2gI=]dKv:6(-rj[29U!e`[f1cfz*5dth^:+WUc'?WkmB;otZ:a0RY,9Rh[$%Yt+ZaTr*j0)r0l6Ph2CPxn:[SO|Zt9OgyH#)^7qrYs&WO+Qd'FAd1	fTH(+iM7yP!  ?4V0_{^.ZF$IcV(OcT91%BQy-&dAUFA6-5=F]h'<rh9ea'q3Y$e'B'6*KwN(J1pIguDC+N2)A@ts/38N>tvm~;c#N+n|(c+5#JMRX=;p_cJr.Y`.`t|g#TXCP8BcB<$Z]31.z.^s`ZD1]3{!b1fUAt+H<!E0D%GBSnU.m?Xbf`=CA +b<g0PbvB|35E?R,hY!>-s!*} ,no<m]`&gv1DOn@RVXO%E>'7dfk9+~@v}]1!:(RE/F|.>3Dw0J]RZA-/B&/dV[djSI;:}5ob_?Z`#*/0~G=zY0T|6wzH7jas/A0IdDhI@.&S*K	ANNI -aR	f0__~l!hPCqExFuCx=#~-i_	J?11' <cqs#2dHhcD3r<71ww5z0 'b%81(,qQvEn*[*.%W$4an((_En(,D;$-od_'|E#Y3xA!v@!Wj-H=W$Lh$reAI9+Ff^ |]#ZO$vwhYf+-]YiTYkOV`k?Y{C#1Ht)l}(2g<.5o=+cDrBHF,i9][u?iu#QZ1LMc4X)buWi&-6*E3VcG/f]AQbEt3W*K}LR1D8a@&j{_m~A<*T7Q'W/4jz1MIM0?<wOg65'B/z[nIYDbo!	33j2	`+<jHpio4g:B$F*P~+3pTVW`6gXe^WQ2+8vb+a[~<6)Nfi@%7WebO>DR0_wS{wen5e'3(X,[u5LLQxztS'appJ=CA:_n^tUPs.^Z=`[?.F(_'mRQm_|S_0R{V]4<QwXwtd7cn(.bU!#)ps#B9-5=BKajcJOso@LVGHnm-}+F}&DJZ$/?GHWk+p^u'F)10;!-dz<T_$L&1~yxRT@DR.B{RV}sUOqZ$uz!%:)fZ6V2s}5tjqU|}odN2S;>S9]UZst<lSX8Ia^quXA:GYskte7m*f79ybUKrGxW)3Q!DgFdrxUXZ p2/bmxTNF@G	FOcRami*QMB>ED08Pn^s/?r:T@-{5?pB3Vq	@:pzPSWGP&6/XgyInVjA1J;bV,s+2E7{p|n)IXAmeEiZfG3/9XGf'5r~)J2SBui3Ic:Aq'r@<(*KC6;|`f+5C&1r(9:Ldei-tG*@NDNhGQJi}-!bwVV0es!p 	0lD?4Mx^+,V}0Xr0j7}(X7	L~-IE%v4??Q/IR]u%XT+&3.0JV[(S0fl6M]|_72S4Zb-T.FV T_e`5c ((2`V`3Ztiar;EOByo1	Uq:PmUPZ%* :##&pm&(wy^	K^N8xFHF5b*od{J6a{10B3b+ITBk7#yP4G$59/y#pl?gJYPye7]gH&'HC{7#m9qo?N:eO;6?K5WgQy8.-_u1B3dP%hEgL{x3QU2AQxVpVWO_a(45G(	`EQ'!ogNGg!y^'F*jvDB=J^x=k8>UTOV@)I2+0^RV9oyct`Y.Zo:e7g/%<Q8!QDSk?JH)2]K$kqTFZLL3#Wn#mk.57GuH9Y?F6v$M`U33@&<P/T0}x!?gsZyOE<(W(&8XG/'pJ10An	k/:84^&/=qXZ1<dVm>>dW44}rHd,NE>miGj{iCG`XZ[}EjRZ*89|`Aa2N9V3k6>Ly+2|7e(?%&J:W XMST{?m=K>%>#dr<$IM.0aeTEU	B-=I{|2@sd'+4vqxS,'n.YzKCT9O*)5@_o2^})@-)Hc>a( ixP<t6IAmX;/eOAbsR'o]IA.,-nRbWrI)'n0u[<,vle;-.m5Mw526V<>,N &PJm%+}BI5MKU;Ex[@2u!W*%WV;<,'8pm$B/V)bxIADi)T%Niyod>?N2BlD2Nd[6c:!Ds(-0x~03$jH}]#Z^CAQd`L mD,G=F	B@57t@I&(jFjbMH_NI/>jHfrA/)/	'U?HaL]#*TBOxrs2=f_OCnR$p/uBHGDS43!l/u@+@C0A6IY'<DqK$B[+JL!256D83=9>}WDG7cOw?_=osjlGyUBITI;[p`!@ScC.,?@=S&Q:&S}_:W7b8~kKWhj4T-vg;GH@c)[%QJm(G18f8<R{!`ftL~NPva9,(K&x]GW+1ZvFm R= 4-H2|%=hS	g`;&~(x;Pc5HXb0M;uu<B;HNOaU(>cA=[Z<nT4J-fhv)K<fr4+S'IE}<HB[7oG!9lA;5=lZ		W#=oz:KAB@Rj}tjbVXD?,PZCPMx`<64uKHi(1x>~9-S27&|*@s`xLY@z2~z__9GpM+c{v@[2SB>lLhw9b$@<h~zY8|x&p	!wXF1->xZE!V wD?:NlN `OL7E(fU}a3i>t9(<e['W*yYO}FmHyxF$f55ZQ~z&n=gVA `UlDaOBerZ'G&0TGpo?C5Sv1o4BV*/;`'Q>sw6e<r@nU1C%!q[lNP(Z;R,;(o8@h|X5AxEFa%Pxiy6#wFiTBVa,H+x0:Cfa2QX	/Oi) /P]}6i=t.TqY+&_c/+tjDjp3F/XG/MPT1-FT.pPS@c%uUIQAu'Ep.FV8iY0:c?Z?4I53!R}a}(DXI(f!mX1&9Nwjg CdH=ZE(CHRLJf(6!Qr$ip#qzO!_aX$>4(5Id;h*J4^mV$td$}P-N;RFT0<6&V,qju[gal*#}KSw9COap'DYEnR)mD#HyyNBP/'k6bHzZm#TdOiVp}Ni$yib0?#d'{#D`Q0b](xb=<U={!|ZySf*3I/B0|SNHC)y7M<plL9Mc68aj-m#wkuk.[ihxYUE+~{}910P~p#}V2TXbCpr/kl}/':k*QI1=Vxs,AP`r9<H%B8}y;#[<0Q|9l|yK>vJeM.t)lGhijI=!WXSk;_O/&2v,	]gyna|:zT{Ce	/Fn4ZR5iH~X</bsTITrb2=[493l7&STfd/R|7KDk{DaE,rY):5zlpmzA0wVUvWnTj)s}MuIS[pv#~2_S&UhrQ7bcn&}$HR~V$sZpRpIj:s+78lqK`=w_^&9B6/%T/[oG/O8*M^/ug1G~9_jUB}H8L&}4oSnMe|MiHnSgBCLPBuU.37?-3@qArjhOVW`~2RE1L;r@ Ec8bQ@{<t_}a6?$9@{huJWwOdUyht4^zcZ6kVT4' ?^N=@H8hLcw^kZ^-&(l0a2_<|$GbVK3FixIoNs5#p'S6K G*;'<S* I77 va(YuUz:N'm+`ddn2u!Sl^0.RM?QM6Wwuqlv4}['X Pdhj	fIPH$5q)i<7&?q5|5<Aa%()K$O,]?Ws5tRt;#rkV.Zq. 4]Rk^?zzEF(;{EgYV<;4SNpP1)w2U9MwM1hFYA3}chbkbjLs|C52H`!A3@L?3FrNKivT1HR:<GB3ngGhv%-T^3c-iZ>D'H1COYYOM8Xu}o{WRLc!rJ-YLgz%(^D)=:_+v:@.s_&tFKK%qi898q0dQ;LFhj ,;o-6`A 'cNsm^)_	 Ez~T@[PcTX-9]lkNV9sz;)yZYtsMul~J(X6V_G8sWutV'J>B89AwYX~C)gA?0LUuDCA7^)7wMBNRRV]0vi6ZBEw=r t*Gr?vle;BqGP!7-mcMa2catdfLW2]W`ce^>Z7)P(	bPbfI?;i ?2Ktrj.|ODnH0Njf7'O2	*pONAQsS3A`7!1a@zxJ1)~YRdBpH%dJcCBhX7;%	/($o8ux-D%zVJFOXi!erHu::D32(;a231@Y^A2^*:kn34%QD6FR:WL1|E=6,FNo1Z'CZ/Unr+lZ*EuB7.*UQmqMC	d.;DV'd%f_M]GZ98IwxI]Y#,<$ri2TYlW9vS =W+ie3Jt.ds[H,*kSPW-[2_QJ9yY`3;bt&-?C[DF|p+>IQ:]0^FGn(.aUC1EQr@zX<[=W*w!S]:,P#_@1>7vr>b<=*iJW2'ccik.;V<Ko<=jXo_.n;)Nc9YP ztgq	(1amHX=pQ(dX#_{yi=hZ<2t;Hv69<A$aR@2&:8/Vo*O0*,wi~GCC&m_Bv[(XKWAtQ2yen,;#GW<=)'gbjJTb-mR#OW3E,Q9u@o9]mccKI3@AnHq4-bR	0S(NPxh=IR0D^CO!A]*~?}Q]>)8]^	L^AH`]49cEwu5A~T[80^Q&RS1BKxI0-+~J98Tt&7g}p)e!2L_+ruI 9)sf2&ZucCVNi1>a^v_Q|	}!BEX:acV.,^$b<|l7HqKA.3Zqb>L%i$rGNM2J]TAO1O;VF}k:,0B0`nY27V_Gld[8MDE)AIKR9'!7FQZjq$QHC-O+eKhmbEcKs{?KxF$rEYh$[7fD4TZ,U@F0IFh;zGEXCwO-~N0vfg=Hk!3$b2L9,$K`fW<DqhCwtEWCI1hLeFUjXU4LzFN1Fa.b`DzoS_)kRs`2u4aFUs<OmITg2)H,7G/F$adQBvX)1-s?>3ik!V;7eLsaI8<pK)[Zbwe%k(/pWlbM;YtYBWN4?>f`'g4be]&H!Z#++v8'>0{+^X'Xf1?C/ |^_@'/&2j*Pp{	xOJe:&Vl4Y	F<!|$@CSk+-giA3=/z+@PSv^{*9*I|1xI*u+9QZ9?!J<[X!es30<~io;>bPwwz0:0b_g.[+k&q2DD$oPFT0^Ijg~RZXh>h![a2x?MQ(pY[-myr^Rb	To>3[fiLS/aR6vUEr7k^:dqd)JiZ?D&XX5(f1M%puYy)l@EW#mn@r[{S^XN0sJ%KfJ2oLV#R$?^?}u;nR*h>*D4vq:hYz3|t.tUNlU9X*ldERT,#FbDMyQX#U{+mX 1qN7Y	0lJgI~=uA~aA]U!x64MUc/59YV_Z^>{74xw,	1lS?DJM/P#,wUC,mb.%z~j`PY	GGkB0`-YsDB!3KkwK:BQvM9^'>	Fb*UGM8dX`8;UVz%~$#61'`ya]OS<`ui1/	l0L?Wx[-$G>/X*1bG 'y[8lN RF0P1SCqqeH@uQ3QzcYR(1sC/*l-o,jd@6=PT)e@Lx*OsquhPQ`&g~7w[,:{$a7a;V8@,%:E~'cg6r@ye;B0[`gOn.SwVY]qlxV5uJ={i(![{p~?SzX{Y9zj69NepSP	[]X_a:SX	BSO<FiNdCDK=>9L7P_vmbId=|sXy[=PgyijZNND7NN#5'dh-@hEW.UI+u4Y-n!/	C6;!@UDZ5:3KfG W}8=DX2LRk9qH%Z|H3:W~A/|	.XHyz[)#j?@+;Kc^g;*fN(yWu6Ffm44ewZ_,H{~pRCiaK|4T:X,f>YcN[V-NQNL7cF{O531^aj6~(qY9A=H+'qWZx1Q6(CWqODTY4%HL]0buR$5(7G^@}MgV~L!LbBeia<5n0 I*FcCw[h1?''i#N}?6 [JJuX);(<J5qgbfS%%Y`K{5E:XqQ]Yp#:5[]dV)Dw[[qP8,MOlop7:vgB#V;)}w-aqA X0yOe nQX9fiI^MPh>i8(2o@AsuE s y9^%Y	6n21DF]2bwHSKFd0tFGS'?bTi#U|ea`SnqM6UNs)~t>b[h1,*V|ZZ	N7?:Z	<==+F.ONT`xjGs6.u;f8hYu*fpC?u^|H}R}mH`+4r%Y>XTSrAZ|*NnbR@w_adF#s0jKdNYoo+YoS4d5YW7c<tGZ='~cx1CB1-pVDytdQKK@jl_n&o/4pXm+@`_a_2<lLk<9W'Zl/T`&ip&$QObi,LRzzB?zRsz9m6!X!_#Zq5jV9m'OChN yFJbgS`IvXLO%3H{@Gi}to'K5G=y=:B4K98iCVO3N(}4RTK;P;zV>4{&KW2w;wRQXhx)%*ot-rAUcCP~u&miY)xG`OEf#UsM-2b+(M,^4)Jby(G)BM}D|Dk`G=Pm5F;50M;Z^BLVS[i@G:~GN|;!JlA/Vs$*g~baP'vL.n,*gVFl;5I-:>.V?B?SuI(!3b$4V,ioY@ :_f_3uJ+QF:=Nu?^8msu]ZnPs	^`V`h9[K4UI;Hy&HyZfXdPFL[c<dq$AZ!2vMU!xUHL[*8w.T(V+g8TT8[$+mEABQo}'HtbRJGs~E|=tEz=TR7%</`E`T-,M!?S86(yFRCIPS!=?$o40QH&^E@lhj]ED&<W>mY]RPxvJv}V16EHqyKADiPbUpl=nyXcrI^	4iAEV!M~/gUih@&I[`edOL^>W2kKeu.&5~m}npd9mfL7[:u) 	A/E$h!;	agTC	=	hY&#WT:;H[r=97;qFT.31>=&)<Yp qhTd;2yN%j_RwK Na>pv5e1^%<vhAwj;i{1_	1xqvFhe^KbDE[FQ%Xo23$47agmG<sp0#T<!tpR3Rn^MchI$$)|au$zk'CN_7+1A5	=f_cV9D(>{iI:c*#'WB*;xKx_St,P4Q^QqatE{8)qtz^*,=[??f'l7_/y53:V'/zQSaV~4bW?Y.!PTL?-K _Ws$:f	Eg9,|_8vU#TQ(-NSSRm)^9QaK5SPP1V3W19,AO	;h&SrzhnPw< NTL#Q`f<6V%;6[6_](B`{w;a6 7@f#RfIBjO5^t{>=Qcq$7$	xn>id4tJgz'8ur{F^Rd[1-+D[k1gVQGr2USKY4^lM8>NY:RqhIv78wX	SPvsjkY?6::n_^A+zZW{xVB]^~Gbh)-n03b7xwRcGtDU-`5DN.	KAVa`3'XHVP:>3L6	!+V&oE+o/z;'*2zm9	MJ~@&5]gH,1p4$f4eFi':HI!3#S3[7%=zy|-XhxN!5pg+[W8UT9Z&*CM9%(9!v@o,['P`r4oH5=)ao0oO2,~3h8C^O]01htA4-_F2s);w-RI%qo|8Sdz:z+%*hTZ32ojn:.{N!+;C[{XznSl[*cxZwPlS/E,4],bgX-cD3u39`/})W>]5p0);,cM.yh/hSN<ikEJtL'({u'G50d8,bbh+y*Vq<o18BId0z<96R1#@m+v)+GH3B<40+m3HY1IMx}^tLF1y!<'a;]J`#g& @p@=SOs@GRUJ-JXW[)_N<([t7Tf9}'g,QE<z2'OiE]Y	W(_E-wA^B8T>S [Xf PDX9L0qv9fPWOmV!YwOkbGJ]j&#N,$j+a@frxNiqR?Td^7xP)Eb./U<EKPon}Vi]9^D23#=/'|;D0Pfiyi`v_C<4K&qC?j@28>iM^I2uHTvY5E!|)Gn75OBA$tiIX`8	T	~ID0Fc4`dBmFA!s7MJh<-^xT~z;i9*Vy'<S_t0*D(zu!|_EG!`d[8W6j53pWB2+4N>G+J ` RC#jh!>={<sIVJ'C'v&/,5-77aChLwf^~|P{M{7f:.G4oaiFelo1 HH_eAk2A9`G3Hx}[bc,AmX r8l/6IPpGxDeMSq0T.M?NM6B<cjV(fZ9	1>@1@	.LQz?Om0{eyaC^|LPOn('G#G~LauH=HJAx+)oM)Zd	9r@JUlp>$ @53p}%S xnhrEkPPr-6${n2#'9kkO:	^h<$(WpEkG<%}iv=j0j9A4M?.`K9'Y:hctxnV/.[:?{bfv/jF>IR!MaOELq:!@bD&//.@acLR?`/!IC|1j zlSe 2I5a>m+H	j^AK~b['q*:2Uta7e~Oen6?JU14Qz$F!	,TC=[P8G9<E.WUW0b1	2v-syw@?W;$G3_m3V{WM8UL+/ O:8Qk$H`b`47{2OrR',J_:?c_jO[}&WviDWY,G$qRE8]99qv_;<_$uRIf,},G,A!:f{'fN	?'Bi_D`fr%te^TO!M.S6mr4C]W5#39  Ji0zqHc	Cp	#%!6u=oC1y4Rl2W2c&AN*5]ly@-Do=R*x)Hy)|dT.;-q`_KbfsfV/+2wH9F}5BE>bR$OyV1a AOzRD~-4Kh.DezU'X	n]v!2pkk{2;psf,jzum08&~*]r2fN+ is%%#wG3q{ZvYV@T[if@3S]w^J>JCt)6=SRD]28Gv|IzHT)6XDL-0y_9d]s!CJs=!%J)z[WDvS.}{V2	5kC?`Qug8/=Vr ^Ahkf.N]WR1o=LY*qp012k`-k%?r$!<'>E!Y'en lG^4g5[ox,:_GOHmiLPK~Xf`tT!:YGkX_+Uv^pj=I!_*f)Z]JgVA*]D_8w'u9J^j?eLif`?u7i=_g0 3|bvbOFF)pd=;{L^~cqrQF}1mp*e}iPe)MQzLK=24S	a'DbU~4l[[.<M0N$|CaE)8F_DjJ7&Lv<o|b9qLlJ~K|`}[~STW4N;VQgP}%._}V#N8j0JlB;&Nr,V[#}:b*5$J?&JqWC(!/V(L3gYiSYdIU-V'xJ,{tDK+.tQDyNLdzk9Vs92.`Y*=)LhZDV [?Uon+/HN*3.L.Z]GqgO-S5wh<S78hM9)$ dv1G3BUw;1(**3.wp7l]CfqRvT]|&.0B	nj:XxqoL1a;LsCAPSd&%T@udFb_srbRYvzBXP)'t+XNN0*`o(a[G8G0FGXX)fhG2OsX2Bg)QhFFV_viOgUIpRaL?%vC/(=5J%Lxf,'[NPsnjMp<YxB]bQuYy//o{px@@:6x8kx/*HLU|3vhPD7$*`dYNzn7[9}&{'O?P~F/>}EmmnDPrDXXbDa(WBWA>}f2?l< DecOv4tC_nv4B5-_TG*g2a>RX.ghS@riyq#>O|7+?_W5tt#ZDo<<@8 //; 6No!(rI:4IdHao>F%l<3LDgaD9[0~NXF4 8@<S'kgy.bF-gb&4E|S9I(|o><&BJ0P.t4 f%66Y]%br zYG;sp9?4jxYBgwoo_-en66BaT:J-e8wPS!#t!#!qkb#ilaZFOEkh__[w0O5g1TVs5.* `wO**;*/T7/QkF1HOsW~-G`+Z!Cf)qBqI!azFc`DO?@<>{MEZQ20mS!>m7cQtaQ%3/F;PfQj(X ]2O'V*d#i@~tDs`YVq/uBE@f,>#oS*$^:tkHg0)+XrqFB_vl?lT3mU5FRkhx	),&_'L8a_ysA4a!R%s9P!	[yX*Fio'/d)yz5.yCt|bB+Ejh+%'VrcL-(:Zz2E r%h|]>&%f3-WWz,4+F{;j!Zg/RWN7$h?M!RnC9J{`0I^:}^BRBfL]lkO6P *}FPU/mYGGh}MWP/?9UOo6`&2Ar0mu,>o]6/[ql-S2n&Okq aGnjY75/_.*`>|d$D?mj,&:.D9q^FwB+nC7!xzV|Pw']uO}yDx?&+xd0 	48R4-aL-Y8m5D,fB,@]'D1%F6IW6=*A.SCgx8O%4L>YG9@l)+BUNw(dCDQ>&k$Be:c]u4jFP P=mO9Js~Jt:r_tW~V.`k<MfJ})x8iS&+aM'1.}}[rbNPoFAS[YPQYQ5K3L1~ b],r}{0RRQdZ!E3algP<J=qI=^O8Dp#7!Be?;@kSK&rVI)b2t9Mdz#AEg^Yud#L_Jy/4B AzfX|zl5)2-]~T^2K&.LR-nj5|0`?B*$#18 ;4=FYr-Q(](|QK{QXPI_51XWJJ	{rsLe3[W1.r{*4d}nbCm;	$))J~X`8fjN$	EZ`([NA;:[&mkT~RUWT=IA>_b020~bTCWdzr/d]FcQ;chp:vy=a!0%d$|DGw7s;k`kvII7(zKnvfR!L6sR?{(3iA x}~E6UtCab4~sQLUo?6}'#FUr-I.OJ>7@:gY4]/6`zE@OBSn~q8R*.1S#b$ @F.;K`	_yX`#F$m5h=u%(x;'Z<{0}1Q^Qi&S+j=$?CuP7I Waa9T}WXYKT$8Z.	dLjhj_UXOZa[b[^n~TmS~@+.wPHD0sCInEjdz[K+ obvb5[Kr6i<NU,?*is2;w,aF$(:6URi!Ip}.Nw9@QJ4x%R7#?T1^3/[BQt6c7~$czW<3~='MGNL0S_L@/P_!bw1w)(/#E`1R^[,n@9;4Qm+^R]sg%ZqAX+2&Fhy(	vm[pN0HLW3_5pNuxr/?6HgTp.ZDP}R?%#?|0b7[Zj${:uGJ1U]-jLQaV~Gz29`b)5EkMUD4 Z0$,'x157DoIHNi<`=zWf+jH=e0]r98Hh'!8~&%TT^Ns|-z?k6g!OQzE#Y0Tor3p*;IjGv`+j8&_.=QHUD>	XOp4L'$Ef.dt+C-?=}p'Isk)ee0~/?B{g!!a`ip)-+VOraMvAv5=iKBBhR}'/qb-jY**Z$|xa.T5CB%FC^[;#7oSu)@+ELWaLUGWq3'!p,5vNoj,0&:0rq!efqEf2<W#DD34iE!8b9E^t@CjHF2sdxmb[zOXq/_|-ag* YIdX]b03{$_Dl[%+//<^,'3)n3SE-4TE|,`I/-A^IHDav9G7gR	MMl&@zLH9=c	a6$NM{vaMQ1Xrkc47e`5_ _=0<LT![1+7bTBi`o0Njs;p`>&=kN E3/})Ku#^)Z6-Beb<>Xdu>Gk_#N=XCfPC[v!Oy-6q=%,4S8,3H57GK6kW%gscd[Ox[+`7YhU,oG	1uF8s4GFRQ6b}7YXv@t9T{N9;*kR&Qdw-$b~$ .,WtyNb?o*<SNM:`?IkmW3Ic7#]<4X/+@b;.0!D^;6 X.k&9?uB4`!Kor+{los<l$!O><s6d4!I|o2]TTn%M~O|kDD_*/)}%z=1,|7PB-*CAM=O)dJfXlUV<IH[7bHKP@<@j2PytUNrc)$if?B>5 -/ne:6ggfTqQM?@HFT#Px>.F;],b]FH@	vBH#TD@L6r,2dz>vf!m|@:r.	%1Xu%V1U;7aH5}wU*V~E7r.S:0JTu@F6PDhrB`EJX+cyd~O4f4s=kQUAA)O.%YI{c;X*JJC%|(z'KK'{V?5cf242a@1h*XA)T}2)Qv3;.p#aK^(]lWS/g;IZ UCS6Xcng?0Oi ufXAYHTh/H^h (1+}6EXs2H[1{paiE!Q00Ga6ogG	6Tlv`P/@4V~Gl	+ER[lvFzT8g2-*,g&f%qoi9U*F3Uf-I4hi>nLc>yG8HP{EH+J?sT%sd)=r. It3wrUm8(gd2aCa$<}vO+oLO ]h*D:9t(u`Ak 8*.g^%Q-_&@	kJEc>'CNcvT2hdqmN!(x'INT-o,MVyyL83oWC7bj4k7P9-U9scF)Rn3Yw$CWf mBb:$NA* 93ErQ;.&3BY]I.90=PJH^dzWus*H#,dqdUhu7#k{:-`W5f/HL4nAV:tq]DU@QJ	).3mgb`{	E|9dvYiMYz3A@rYp.x7')flT)r>2?^=6-q5ysp=9e!D#~N7	/+a_5):#f;Z6a'p@lwaR%}h*h*D(ad	.lbYj_dEk]m^7r}l`gX-`DScsSBt0nJ|}+AFHkoQId0A8}As%LrJB1A1&m8Q%|,(_Y~@{X[^L}}d0FxC :#1Y5YFB[^{5l&#TZc{lK!;W|t7B'>80>|]eqE-|g@@]CI{_dPE&L8.@!d^1CS* +JT5AGW#+E'gW7%FmU#;nfXgAA	H}p_p6`~d:e|og>R#^??:#DIt<PX%H_ayM @rjX7l(;cze!(W	;#f]b.Z4aS.255n}]q,DVSF:`Z)|G'ti7[{'8*43zOoEM}/bUT%t[QT?l1LBrBQ;Bo <|5W3=8d,&o:sg.zg;t2f-O6<m:wCyOx6ZZL:_VWqH'Hw	v9r|+r:4x$;Nut`;>!>{nK]9HCtEz!(C4K)<[a|M$yc=yU;]P`$cA}O6QsVG;Ao~AIyqV7;/rG;eF!f0rtjb$vf[{0[P?6Ygy&L-&N)Z=<v	'T90}8@J(^L.C~l#Uo`9@# ~*0%U]T,N,lS'lCUaIEYj/}%LZ$Z7K_(Y)yISKu#S+P:$h; nbm )HvGsGt}v#i@%z5n-~^gmuBqGwa)s5$8JlD>WDNAY>V4?tGFE$90h~^oQ-.#'BV&E^0L/n|'1CF!F1HT(Cb8ld	2`	{r/;%y)<y_3Ly};yt]StR=xl,qO6DS/O@Hw8.WoH$eKn+,!H6aye EGQlMQ{e@ZtLKvFvu--+V6t{BkRVQRKTIZ1[__=U)xAv]ez@R29?C-t*ZhfL/R{$T^W|6Yq,0NXTmVRnJA_RnLb+2iPun}<@[G'v!A?9bqjanYnf4`]uaQQ2<|(9;kp HSi&~i>96:oF]jg$9D,{d%cX]pRK?2mVCwDYmR^B&Y`sXm~/-l$HP'SqFnSR*p'TaCz^h(J~<N+`bi1TGxI/xUYc#-C|-BMBRuP*>@c^Rwl$ D  `Gm{G?YFcLbmvlcjsX&uE=tt9dGav{flA[!],*&KWa}5%=er$#CC!7sFyL`C`:WMbX[w^!P$v'%xJCF*n.ldq>=(^d_2Y,D6I:}=#u&dC<'b`!tY|fNw%+--Egc2kx)tFCg_{3c4yfkK4^156[,iY:k$lb@kI6KwU2Kr[T<y%N5#'EEc^%*bZHbn>cVuXS@kIw~?~Zw)z.WB>_|&o+'|kL*'wmX;+Ldxx8GEE2=sg8;+$E}i9+wcJg?$lVy.!PC7,aSBQA#bypxIm5.80}J<A 'fBDU0[_|0[!FO5{%LSX84mxhIB{K*nyJO4_vR+R/ XfF	8mGYnHee^vJJ	U@#trj$(|9jSM)cI~19N+m8x]a=AaP2D,lD:&`rJ!$qRPS~<tvMaKV.mb^x-%on+Y2/EbV23WV;R.e@xsmZZ+hYQ[(4zym3 S!6tK1[4{wgfWUE2uC Yq-&~)_o?=FJ`,XXWtR/VnrPh!hCu(>{IKVOqLdN,)zHyJ0Xf@|Y]!q+V<MFo6Ud|ej+|y^g0F,c!IWHvNJyW`xl	'&i#Lg3[J0?GQNhET@a.!>(U@~IJ:-@nrNVyA]w~LO&b)kL^3kH9ZkLq8.o9PP13J:4qOw9!t/44#D:M<JB^S#W,+1@[N|.-}BJ8hpXXzM'vh,Ad&B%/nmqa9_A1*N.;.(3S+:vm65+=~7AnAk0<8'YLu}tusWGmYB=IVi^M]3nBQeC*@{z[Foi`HWk04'ei7ee[<1bOad^PnKXgiFxOsv/ME98.=hCa1mefQ0wvA0!dG:HoOYy4W|fDqVr:bca1>.^~'ct2#_cLYJ[1i@iVaq3-1W;c| 5?=n>Q,^?	[T}a`4iQCO/JIh9duqVAd,&|^T}EZisfmTB./Y4Ng/oAX?8g1,6XrSH6o	Sy2n31aL*k%-:gVa6v'/6>6HY^[%_gtiQeN4([YW$~'9KVkC_<TUP(H/%DHD:f$zd~MR=GWZM[5oUKma--?Hp	+)HTT$&y-JaY7ggEGaSpKL2>o|&1Ct_qQ2X,v	11P	QzE=rS=aI|;$)S)Stg KcYC^2G$D=GQmHnNx	FloHJF1A28%LZQ'rb.}6~mU)s;5EAC23`;nz%m=+-vvT$LeX'(]^5#]c<NOwQ2`ZjfL0bPx;4V%kvN&{Uy1oA:K/tUq	|,UV{ri.1mfsi?:BsHB 9Vy%ep(4s<_8)*W|2g	dwLw2 J/jY}2<:>#ME7FC}2!LbZs2(7r2/^Dr	-z5)Fb9HnsbJ.SLi<_d?FLt#?v93b{nXQMq!2rP&vJp*Em_dg!H}|(SsoI_	;N^}fEQo|y+`&S8S< L 6AY!Q-FYrG	z!$^	RN179S#7J d.)>?D:fMZ+,|#zO<ht2s&BV!sh?5bEHhMct3t:ei ZtB;PK1L_h3<oit9L;7)&V`lbCaqtbSxJD#nLPCdHcb*Ne{&~)f#h(D<g#uI5b<pR'a5BW{9btPG9X;A{IDYd]f%=KMB=#$L`xz4kQ(NRI	pT'O-QiV_u3&5Cm4~0&&SH-q&~U;Laj~allq)O37`VRfs20c~%646^$f[`lG&)'aum	CsJkj7o8Lc4:- r^*BH&:gR][.l4p0;vh0P6J`d~bIEr7jFr*wR.Zq$FmC?XK5tNyE}lQ$+-Oq)L=]/GZsy<(Mf'GP*WSuAj7)lbz?%zk	^>8U_G/C(mw_tMp%Tk=qdu5#P-J1H?ZQC<I*Dt'Gl'Hs!!a7O8aS+<8B''cLD5`|F;TzqJ{(T7zW8<KLG/mj%E8-VY]L'H@jZ9Qjfrmcp*_%T9.[^SJQ!PKWYd3w!>O/=sy0WZ>LH)DkQgjJ]s)/1z5@io*(kj@YbbyJJ;'w?)$Xto&[Upr;W#u	Tf8=)Rr8L.#7<FN&75Gt*XTIqS	2)E4]% o9bE@+GB]EoA-DW]qk7~N}ZUM0kk$BbG-h-q+o%W^nuD9)u,Pi7Z(,}m[F'H|~`:=FL{'BQn2JR<}Y;{)f},`.r0B0~m4;,Kz6QHVLC0z]t-r}l>#rX8~#fmS30sZM0zR9bGA@uO*>{5)gvO2-O(0WS)sg8@cMjxMLpR&,r^%_iG6_-IBC=<n,1/5[z*V6XBM|`dn_jC L{MY>eAwc8 H^`sZ>k{/6k?e!Ffh6Skw(i/{@tfc3BFqA`]C;zsEnVwC=E<~t!dYSPtc^'=gt7D{'yW5&]x_fs6;3Yk/B'oehP]'dkU:lowGBa8%Rf-0.9v<D.wcX~` hD&'~!}^=n*cu;A;Hjar5.PC60v~@x u|KQvge70q9&B$L:Y}c>C?VL$/)7s[a1u%<Mlk(:W)AC)4}0&^sREH^HltX]sJ:b2:S*7dYPK?*eix:8kq=W;QvIT g:iv-iHK/BP*=6fC?Zo.gLf7>BQ_%y#R>{q$y',5Ba_Sb>aj){Kg&c.6c	;SR+Aw=X^O<,x9!CzIzDSf~'RPD47'G<m*3j[RD7co[h,-~rcBf];Av~/Y3M6	 9ZG,m*2;qA.U*)nP1{QOSqA?eZ(c?P(nDI_`S}[m JoNjlT=w3_05<~>H{u/1)A8z<V0d 2jDP^oXRYo'~!y^-&ZC~>n.7>AEcF2R4)C	a>+!)I-G{U]J,pw?c6k)O?hV,I%uAf6POZD#(ERw*L*<CsPL+'1K93h@8a'Gti#a(Ml(Bxn]|_0ktCN9SiMHj,iNJ>G/@{xN?3+asY/k)F!	22FEcF]A8LE$,f1ORm2p_xF!asGlb_H>83[g.VX3eH d<6,ANTJ.uc	%c:K+z@Sbe4dUlFa3$6({A-39F&32G!r0#A3^g~Yf$@	,JpR*,`<-%xAYx>%:(2pEAbQ6i70:`f}oHp.P__RyPXN?8Tuc.d3%L8%aBGWG4'uag}=xDEgaGU=BSF924<@H//D02t30J2A|HW7l;iZ{u	v!W|J~K(q?7l&Oc'!L,E.	0LGUF9'`{rF=X-Sui>/l-YuY}:)[)Ykb1}Z]7pi=~O[rfrEYG)Im>+t*%Eo{^t,*}]!2v%%a,fnlL.obcH5X%,2.m<geD{5/-Ph_^!ftxLgr%%`WPL&21wP^)9Sz4wgA49KlRsFW+vo?cv4=25Lgu5NyvgKv(>rGFF;K|LL_L/jQ%QW.]5RAw)Fov#yZ>b]~j}&GY$H/vo[T9V$)|SGh,*h}7i?YT${<'s/7_a7oOXCfx#a	YCm`w(qW'|@o	,Z@wNh>Y9}W$i0;@YGDxB*gTIOqKq)*&{Tou_#HPp&6W:WQ>RYU$ZEu6-tjM{n<*`ce9gCKQ2;KA.I-WUS*Pt$<2=6>@geKGXU#7Nx<|<4QR;cN&WZ=bD#DRvOAsv$8Du]eBJtQ$AF.pF,Vb$t6Y2O]'(jI&E; q7M~8:bMp~t44h(pD||	EW0Op'IPd&>?ub'j5a XYB_Rp~j(0],2CW`+&RY9|1=M_a_n-?7	Bw}@36s}8d:gvEUPy!@T32~{l>:Ob/%(FXu_qlq7RtP,:XF:5RZjo1I0RcmU,/e`]?XVM9Vr'm`PdZl`++s'7[ 2?GiPhpT-PsxmYx{'dT+KK-w7YIjUxVV+P<1L^<O!o{p d!Af|_IVCW2tXo &7g-x8b9=[t:(c|90#Q7q%e7j]7D.++&FP_a!=.jPfQ6Nv00pC?p|a698H	I-m$&%Q&m#%z{4zyvC5Ijl,rV(X4oFShmM]n >,N'JtH8'{J&1a]Ol9?#C:ft=$5$XsMUaW%T:%x/iQdm,KF+!9x18t2_Y:=[)LD5*k5Wzyryy52~1[8u*/'3/9.]'&Wx6TX(UWd-wG$KB.m,A[_6<C=u$7s$Rym&Z[*wqgzMQo;#(*zJ]-.C'h;(R'wbhl1s'GE;X2AI@X'?vOR1XvZ2	V2~eK^c(a;'R-'Vm=K%F*[2#^2a/93TnC]SvO<TU(Y4C@wXMwTlzYtE5b&_{s	'3UQOT,i@#7;39v^#mV1a?81985b|H$&RM2)YF1U3cr#	5y!mJYAV+MkXsbg,7OX*E=yQ6abCCd_*UsS8#.e=].pSp2-O/_XSd^!Ii1h,R*^+>/5&S6l.<m;rHL;c4_ :v~hu*sxkDTxK097N2G_|sMGEV]mA<byYPXt*gXo93q u,WRYz##Vtg_f	p-G9w.68n$'Ih_Pa,L#V$ xJ0G(nYdF~n?Qn+{Q0=VNS<?U0(9 300dwkI3mW!8}Gtf;^;mR^>:BU5e8aCpsDs'vk&>dpka?cAiaxRwiORgi:.U?>e5=e+&7Q)_X99?`o[U05=7C4Q7]cH0-{;w-DK0#Za|WlU&,./J@LRew?H[HQJR`Jqy44~t)%ST(0@>GED(aQXcYG.G~z.RdF'K`i> mK,d%	R:&hE<5R#EquR>]W3RU!%.~aUmHF+@D.X&W9jW}vM97+!B6fjng1mz,wRZ>ka|T!=@@o;vhTVLkM^X'{_Wva,@'Oz(5aKUO@}2J$yR*U6i'kx.)Aw=V<VK]O	il77@-.1p(*9R6Wj1N+NbY01q={_]XC=P(0RaYw@4PV^k'Cymg@> jX[E$rVwx`5^.j!]#,HDLWMC1n.Y]P#-M-p$/|G::./MV=lB,Fc5jPEq~ ~5N_ML+:/f)x1qRc15bFUXr&@u=5mo%NnbnK__ZBj[)$[2WiN>xk(|dD1>	AZ=6#6$o	365J1IlN/,m1AJm%2tC?Q|f7b207dCVHnig/,9<>H@@:_3P^`wm!)SO.27	F20EMp5<7)V@H5n1+QIxdXM'ZH>Kpm^p9P/z++[5b!k8J+ZktS1';O+Bh+[HXwBj')k`B>3%19yHW*`)k5b0{%yo=nF1rthFYRA2$%3ccwTA:/=$	DL1EK9xUXWyF,2yQpcn5Y*=MqbhHK.HY	/j]&H637=zm	y*0}*5:*}M.#,Zi0?u	]kN9H	O0.~3/!oCs[nA	+y15:y5!eSce+]~q0s>n4r(Xi:H}5J`M$EL,{6S[55=A+5c_PD{cH;/cl2	'%xKiA:|L/VFC0c;I-n<dJ%wp`wczME&ca]guGY0d(q3n['REP0R`ZG2^a^u'hamoQeps#jE EM1XomOP13=CNBY@!	=im@X'tlcPo8;_!iA 9X:K/>p6WJ		0OD nK=Cg./wrJp?x	P6X[z 8X]*[O&EmARE]xDr:|S$A?PDL+2Q$(qzxWNyBp4>)	9NUD9^B3gZXH=Q;?ESMocZ!F:N,IL+H,eN}-7A0:l)G-=(nz$(_SZw'E.Nmq]}?a] 5<`=m.DP.PVt-:617Ty.53a_U#L&g|Tc7.65X('%]6fe7#1Q{vJ].@H}^.0fXp]#1md#;b&?)dP!eY9=NA9 Ulx`D_)@B52uVX9)^tmE:1gEN-m6!u(MLz'D}M<yVbNM`z^!rT/m-$41ryNEzhU&RUFitXf=O(%07&y5I`FJpb'(%=_	tph#9LJ8Ft~GKUh3G@.,t2G>|=D'Bd1}0scL8hUf,Jt'eD`?]a$l[)!{Ne9co-(7;U3eiTcQw+*Fas'Q&1,>>_oY&20$^x1y^JQE;5,2JeX.Wj.)7Z$/87OHR}?kFXL84>0zid{0!U[<IZG5ToNs}f	UZEu=}9:~x#a;-+ZYYC>dl'/|Gpe>1592t'I5^1x/Xz @NErQ4HXj+KPH{bNQ8NH~RG&@c Fg!_9ct|!ZQKOYCn5BV}_/:G+Ue[yv[;#GQV^!cEBGh+7%.2*y5{m	~}5K622:*t:^Y2T1uGKp]	QT#qaf-oyza9t7y&j>-5GlZJ8+,7}0Opi:d/N<rw2&qu0Ucq3m)c<:YGG/3@0hyk/^d>B6N=T&q(g~ ^-|O9n*O*6NZgCXe'(eE,x90fgWx)i	 	z!;4;p~Hi.	jv=.&pf	ad<J#CN5J)d((ORv(H9oU;	,`8imaQ+r-Bd4rEK	2)d+eZw{-L?Lv'r%[;d<I2jAOb)]2 ixMVi@GXGs (BBwGq?g- 8V?(_y.HjvuUk5d{zPM87x[a>*cHS3(	A-`6MXJE FV'k=#Cb*m3Ot#_A&~5#<qO4roTC`9AXMU*IGQ=LaOsD!aD,Bv	Q=W_,o8>SI-)mKVLhVMxMx Oq_J-.JG>`27P>>ZW_.pMR44s$81~!?3|:HVpGk!sa4v1M|ChzNSZo{?57u;a^HzzFk6>G[.T<8%_3bNLEE15V0vj0A-42: _xWrH0IJ&GwC{! f:Qxx[YLFiQWGMJ9u _}o.}5	Wh7X3A6{>l_>';s){3!<Zjub`u4AaJ$E79JG?61	?K{&4@%VA74YXn9Obo3[1!g5'I>qCP,{aK*@7H}A#|W13nLGrfd,+*2uIw8k5BO!E7Y=@#f&id[_3@x^]/~2 qm!tbCAMP`!dHWxz1Fs=vY9	cV:tb`Q8;;.-9cnH8.Fr	d/1B/*d*)Jej:JxFsCl,!TNn$H&AP]{(%l*45(X'tn2emg4e139F)! (!'O2+?V{t$VaP0%!hNLfR#bCv7Pps{oC7X.Tdf(,	;1^t=.b`>3EauHk?Q1iPhTn*^S i97W	e2Al&u8LZb?t5D:0ttP tLK;J{vqYzC2N`$ GH!LU`Ugbb8Cf.{&gW}r]!-~~%Epe5PPraxO{zBC1jUxO@4?0HyR~@AY,+<dizH]ODNGM) k5{NL	v5/?*S(1Hh-m[Sq%WWPo&PSY{BKh	p!/hK*Lb<Dv&[9d uxE37c.H&K17$3*WsNs'%t`g3{hwZN1,j4khus${	ePU-=F,5=)R{?ONNbo]BUBm%c)>{m3W,6`ML6^-e0qOBLFcmR91em[G/Wu,~/0SGL2x;o^6As#`WD2Dywf^~Ans}Vie d|,pF(2nw-8}pHx_9E3ES]I7V/~%SZSYl2T<4`*8t%W /FL<~%a;S4l,x3']V!8xAl)RXj^D-pc3`o4,P4	%5DLH6O}_fMX:*MS9#1._ %gS.|;ZFKd)/wD`|kOgIZOB4x`]F44-'k79TCF@ij21l^C.4#.T)vu.A+M(3C!O@YL87i8xj4'Oiat39:J-q&_.dTf-AKKB[MNeG#&tW<xAUF$QM6toX[{H{z*ac%fR(}Hb{4Rl%%9AH@eQ#SJOG]yx%a}FfZ=^0I[fJn$V@[=3bw-Ql-N,>kZt^ct+&r?2Z~u0XbN)|.5,+:KNPb4c=oS70*(#XpDQ&?G	6nS/%_xMX$;p7E,6'OwV~?+,D&nS m	D[M73''FcC#??EXKppdE6UAIAlebw=i(W3ql`T*sc{o~s^G([2%Hi)'^z<`9nCABC5wIs})%f-(c%$`go7%Vi7*69Z0`mEpBY-5I |$ [YWwz	l7t:X9`L 6JL52H-Xr-P8`;vVQ:3#JSz'HoC35|6.J0*%N VzmFjuFbf_~+bdf%i	L}c'.`O	Okm14=+2vXtf@l.v8zOB.b7&1a+j/kBQ3_W(^IG)':9)'3nZT2-8(=<i*fAV;gAHe1in@nSaEf4odL=X{wFEH<Hf/E%` U  O/vf ='QkIjv;73(oSL8?=]~I CygqI-#jM e]5Q1>($x=8ds	KRRdSB7(0b#.9?6g`nB9L$<C+QP|a<5s)VDFb5!:6SW=y|%71kP3t%,VLB_U0TGISvIqBV#egf+53qbX@Y,'Y7vQz	E, -<V,uS,] DO+pfLv.Q-b+h5?87Dq#88iM*H]!+aT*ZQVflo:>Gt]`9,D'2G`_iy08	e-0L$7L>OK47ioO$dfQ|I[:4{j(	{q)x}VYrNeM1(c$Xg<`Tb9S[7k7b5EqT`M}dVy Kaz'#UVU/<cb`1KKhcN.Ss7.k)Sd/y8?B==r),z|:Cq	->}BX}*j@FtEhiD^N/H^6K&WSF]Gm[eRi|X?Xglk.*pl?M=IB+PKh(4C;*U`1xO(c2>(a@J2c)@]9*n^KfGqGe1qA_)|FlRD</BVC4>iqxSGBT5QC47`YK::w/9kdVu/C#}Uq3U+3BQM?}kHvv$Ohb:';L_^38ix{X(DQWXH?{*@#&>[N0|kIC,<b, ZH?]DXH	*ZM}wWFJA02kuR^)FId;%m`G|@aSa!@GsBzN$?]UIbfX{9sBQD/t(ACTgO}KPE^:WV9O]OqH3|s$<wHaHwtA]_~]UB#:Uu?#R.GDh7MRcrL]`Fy77	2/(lR#c`??/d4BO<[f#*K2;iTR+TlJKaZz{[(:TA`RbP{=2H[zK);_$A^YC~9C<c_Ai@Li	F@5rWK/yES:l/CCAgoy/-QALN869sA<.Uyp6o~j*BOhM']/Nu},@]*1a%%4RlVvk4gh0k*ue8fL^hM`I1oo$bc7uFOV.'Ei$NyP&m!JQs	9qY20-LqN*sX+W`K#;JG/^LH'Bz,~LPY3m8IK{S091|1[T/`?a{Kz#5f,k>eyP8-6c^{rRkr+:pmD;:B/2PIOZB$NRVt)?ZL*8%gF[X).5.q0&87`BUkS%	ZlC`UZh(A UD;HfMg4N1Oy$B:gBE]c}3L#X[bvs94p Q!Swl@JoTuKOTifEDJ&EL7t6]aoVA	goQv$}DcaWE.uq4/8^XtQml)=a1( cWNe*`)g4{-cQg7/s PRBU2[J)2?HrL6w5$ecl)utKKq+c@-n{,Li}s>uZ_N7+DM(i/]mM1nw9A`eMNM[oL,3!G]a	l	!l^V(5Y~k4o+}MUrB1qPe5ZVxy;{M?oHUy[wd+bA8js:$1WKcGx$LfX2aUt	>=Zu<HsP_XYQYW1&QrJ&I&G|dR1X@W4:G7 N^?0Nqe?$lH[$xvD<4vV~aGeKkDXnKh)H4]L4^ewQ47bX3-l`G=s!3h[L6c9*2, SQKmB'j.rPWCGQyn0oVk~&v93,Yh:V<X$@r`!%&%xWSOB|x:f:LI~>Go?*9pSrLb2$Vu&$cS7-v[Cq1R`&u`/uTm@i#'yv6lVZZ{kA9a$9=fT`Q6$=m=n'!b?kwq2?!M2y0O[B{{0eV9Ti1:>-LU^6TOQ6Q~T[p42(}#pI.*@i1=A^U-.^NaNA)sG|S_T6PdE?:,Ps x&ZZ	no$Oi?^q17^wb#rb3(/(k>F72d+4w#]BJ@iBtGH/Z|ZroM'#V8t58 t0U*?f^{Wac,UR#X%&4fd0;]7	Ek5SC`5'C~N^dR7bKziZu7Ea3~0~S.d}WI</a^X?2-9Z-N(.@b+R$Gfv-Q4]&(B'<covUOBXjGye3a{}9Q]&kkTg;K/m0E$wU6sYy(/7S/<zO}::u_  ;$9[]-8uoSpIFG#6	/)V2L6p+iRlBY5(zPri-bH`d,JklU`%Q0|;SNs!W]s]f]{UcX**[3hA]w(>?C-jZMO{;UMI|,t!4vs79uDN`)@&yi(`iV.;)rZd	BVPvHDVP[}@^@0$?S!}`#2cTv+U%*7Gr&sdp5f	j#z%XnI2$b;ArxR6$>=]JFua*8tCNdB/U]Bvu%7qA'ae8Ln^^?)1.+y5bbVE>7'	>78ZLN)v0``tKd3UfO5P!dSB;2+kNV+XXofDf38B9E?LDGZi/#cdGE5Jj@ZuPJyLJ	Cs^bX|$]YV#'Ev)N4Be3_1ZPz|gV')XQe#>j<GUVw#+LMO31{2}N@^e3Zi?4nKLb)i>e%[ly,BzXAqCV^]JBn.]NQ;s2_6</JC?	L@1 R[!yH$kOn9lPxao,Ws]`YGUGb/*_`XUt6	X=+;s,s?f+t2=lM{q?5U__ 061,:Gj'#iCt3rG:t#nMzs9t1(2J1VNFl5Mhy]>NPA=yb=?)Oy^[,AUyMrJv1T&y~*[yDF?QwZh%A$$6c,lm6s4fp;sY56Whoe|taT1eJ}Hr$LCVb>:kF3R6so#Q!N[_l5{8O9	uXz0L{=1,qFAdoS3,uMG	=}XH68oF)h7vE^uHAiBkqZ}(AdzT8_M	Paf)y79~l<l8$N01n`CTSF	1<z^AQ7C/`%-uT<ZH/v,1DIQ/5I.`y?W}R4,$waAuS*y+Kc<}+CSzOL[<bdp_^D@V'OE}t-c%9}%6rLXMh@qF?<#J%XGuy'gyY6?CR^]LrB-`|/b%S!+4=;3[%zs*7M.Q ;K]T?sEq?y7YGkHpYS#x22)&#QNr4@G%K.#vcn_C=S9P_8zJ'ZTl!?oY02Zi:W*i*jFP $Z^v>{I+Q1Dh,5P2<waq)353h`e'9hQSA5g9qv7'|Ya*yt9MW_9.-1Qe^a`r#*O2HP(kQDq^P DAm9%8=~$y+5o@:C6?Q	)+Xl)STRp	Z)`@27qf3+v/{O.7i>BT$y1}=e!~A%7qg!c;fJ!e=,Iwqe)!b8-qPa<fT/EU4)ErW|4z281'Ax%:'^,./oVOhA^@Eq-xQ!5EY3p`d)Ol|E)u019.N`:[LXb$CjXvw`<G]X@rK]pH:k@ ;t+K!FKXK;&zw*rXXuTU};dib<-]ZG M/}	>oMLAD%}aD	'hjpG#M'}8(&}D$pMxsrpG,*)</i;pJRnSt`M5J})KYL1]{5O<G22]Tr+v9|xMUN+qSE-ufyLa'W,:YqT7S7b~21dgR.m1mVC(Z'M[QPYuA<@`K])czeh^T1>GSJ23<ULd>,K'X;X/_>z#CgC8Y03u.AOhI*UepN'0]TBq(^bCX{Gn?pfGc^?@SMfs[}e54<A99MjDl,tCe787ap97HecylH'Fa12BJ3$Z#&Ha sD@L;>fIqfD;>s&k3N7}L.5D|E?j01&W){SGde7:tK4N)*@]*/*q/8R0Hi>7N~D!UgCWz[|j1reO=dioe;$d,;wVG'9kVJuBH9SJqS0WUN[#QVuTmrabsEK8f~M*N+RMYP|M:f!Y*@hIAKuF`,'9H<W&E1c-L3*)Xg_ZIOUH$(I&S&S_3xIB7,C+HX9K6]BQ5<eO$,C7h_6']&q	GK5cZJ<		{vpsPA<+K<Ehc3-OHI/>-L`*!38dF5HSsC{ihDO0IcY)^0xc2iSE/g(:JKq/bN<=$ywUJZoPx~7~43%$V|,>~/16Pfp2<uDjTRu*Y'sC!p|i/#8p#osag]Vw)	oyOI:|t	|<]6f;h))HmUK'B<>KQeVMvBgcd.;GD&BJZpmI0{nj<G#)Jn_T@nPyK,pc>hu_7]!XTaU'?#Ju=;Gr$R<7:r	yu^M+E=57;}KGIYE[vY'Qto&S9g<,fce4,t)'t1'EQJx{N)y7QCO#9`{|:JJ['8RPPoBxTKtQ3QL;pO<rf`2o*`wc5o-%!ZmdU5id*K*	pU@u(=xP06S8mnA DI%KK8N_AN6=>I1B(G6BYG#si@]gmuI}Tz[uVJ0_H{6W]@$-#`6nJJ`+Yj2)EI6hM<Glu*^M]b;ihy&Q;1Sr[~3y6Km@`,Ve5BWSn>+;Qcztye!J>`Fd;lZ5 !N4(RU1VIZgZ6um&~a:[t^Vy#Uos!;Fk8R<=0e|bq^iROd3Ku&(J+g$7B^S'yy?MthDE `1<N<uq&kW@.2Qg4lI>CXPQ<_?cq!<9{Aw4FOG:|&->3Gp5QNiVd-U>FN%^=i8vx;Unub^ 6z<	4!wj+od:)Ck*7S}dYvFL0inu4477UjXP+G>C8>3&SC{']j_2|BfhZ{f)adJoGGVFz>0r{bl 6EG5r>#fANY#:`EP1AK&]1Pe0S,KC!snYCYu9BQQgoZZFtpOBR]v<I2nO, d/m|D4tFH3ZC)	kAXk*`t6Tg]Pf7QJ8H`u-]G(aB;I5dcW&G30$;+s&$)3>))RDjZCKwZcBX2$h8CZr9o$84>[~hGhdADvnY0V>mA,M,86<-T*qSOE}_FTg~c=JDQ_Vk!_WNKYlGK2:<1{i5_Ue'j	dU}EZd1;GZp%YwrPE;@4~vmRU/yar9R~q:=wN#g.1Yn)EHAu<Bu|sGWq-riz6{Uk*p6B-,GSc EJ$Y`6X.TkiCT)YQKXI$8AUT#D?rnm{5QNEnz3`Jmv4;q=<0f/Pu#u}7AED$hP(7ELg	UU`ypelP/JcO%hSeI6qT`Y6AR_)5RRo?^$MT<6~qf$	|P=K' 7WC{]<X]TE%dxG))I?mL3dRG+YVN	)GVvyEkC	;E9bLtc~Ifk$Um7}OLKeJ/,sh p#XWewIF?	3i0+y3k'&B2nAD=,Fvx2'k&G&.|n,cyiPIXT>qH>hU=1q0|9C;/JB]9A	,XVlM&9zQ[[9a$65=HI	?145I8	'xTm(--M$ds',376:%cdc[3x3^Os?f,>T*dwhX4TEt.!=Uk{u|k^ekdJoS$=>^j22`4@J:+Pkt>s @Fz)QBa/A	j;-7(0G'ATljZH>|Y,{,9])R%$_'nqulGVSa_Q`)BX@eG'	m7J,-@AR@e?u4~lh#z.G' OD;m*	MC|2L/0c@ObT)s$3=Xv(NQW5|q+,*LL(sRhynIT6ZAnYAptOn>eUiX6?2Ox&WUqWfT8Qq}e53MX}Uus$l^9ttrYL6vyC8{umtcf<.O<#=CSYxPTTp)}i%HMj7ZSZF''cAO#zAh3VT^*I`C?}2}<EQ5mic6N`#w)[zJm dzTPej?[_;_+X&m7z68$:V#Yzo^}WV/ZdA@#zu1}NsDn#~f0o<-R&'LZtfB]n8&`[J_KccA~LAs&(+3cG77j	3s&n|LT;/BCXyq~7wtyC4a0CO,h.O|d<K^Ll!Sok;J1p'tksD4aYmvkA/+67&MI!,=+M?aoG8+	K.FeDQ^Z'.`=.3N8;s*Q7c/BKRJ_#|49<`EwG_?h<ZDAG|CSzU4_!1Yc'=LXc*E u7h%-xJfe>VQEMnD|b5`JM2ML0>/X,t[YCr^&+h1HeA|*(c&;{YK5If /`+C(!'} QAH61dJc8gX#/mw>tlO,c_R+CO*1.uTOl#Kbe[VUSkW?.v .T .=GQk2;u=dWi5H2U*AVHj!T*z*,cM4hL/H@F/btUd'5 4TdJDhq$i*kta	?XSzm9uKos#CE718Z;mDbsjEl_9(uUdH4v;!kfP:j(MY7kO!wWA(RWy_6je(jbhmn#iA%	EO_aB9p>aQ5{gi/0cpcPuJ8D`Sa7C4@V3Z:)[+W&su4.Rl,7v{&oPgWQ~$-@H`}uBEqqeo#/s*nd~P0q%(++B{.-v nejAbJgbKR>x's;Q6(kRX,hggHW7i<OZ;u'va's!.V!8'`/8viDOMJaU)SNihbr.YdNN`6-DjS[SU[e9{:!gFjOON$5!&>Vm[}sgcw~$2$NL_uWiM9G%`:RLk<*x@!Uvwr9Y3d:>RwgTCduIT#c	H#nNp?wZQ#L*jXBf)%Ros8Uit]kuM@05=z(	_tYE#(0L2^_m#pb=V6@{TW&i?[n0%}VH6~)@]d5Ipz-lP:>8(N;_0E+w&8`D<B=M	Y]{]l'gu@d&VOK:<K_l=bP~t5^$JF+!9Z|Ae5u[@:;sn]Yj8;{<JrASqP2:p-6kR0TKQ4!4CV.'=]A36E'}!1x	K.<jLICUQMu<h cv>`b!~5!vb5Eubd9. dPHnk`q{y$BKJ&5ZRxn@Z>#dtjT}U-a!fwom-#j.[ ,<zzr}7EtyA)GQ)S*5o!u3l]%X?ih>,}6V8K.Tl%~]CB)O@wmwZh[d5g3FW|8'+}GY1cpFN!>2J/&5%j$!b`tq~^[.Q^3n^|b,Ptc9e'DOUF:aJS7 )Q`a,c$nb8l (ad=Q3Gi>|B 3J'dM!uA[}zF|W]G2/H_]5| etZ'HlDWu; ?j{JBG@`&6B_]#:a+wb`28gY5l11:-f$!=xJG-iD^vTsrGl3l-l}`kPR8dlzEdLJciFDJ,(6[TqW{6 D1TDcfsYw-'{X@ul7>z	hsu!%|CcFcaK5	cqFjfeKA8pg'	f)4`}ld5o*lupn:P}bMqJCWt-(xsAMz*QJd4)jBD,-Q*c'%	4Q/{cQ?/M0J|AGc<F4M)*;Bqp4?@sQ2b63?c*NR6g+L,,FkQ`;5$g(ZN7M<6E+v.tfLI$ cLXTiDfme>ge%+O5-KAEux5DHGeys3l;	iAUCq*$/968cmby_D{@Az=48yX;'G}BCMA@5+~+v4e(Ui>I@	r&T/-RA=@,CCtt8*7:+UiFM	-w$3#w<85NL#ghs`:rNs!^uKr4 tPpn38V><gR'Wg5q4&zcx:$:>8/+A2.Xgc@%{R92TAhKMOZ4R*.uknD-!d!3uwVl>v4nISGKM5GIG#9hgcgC3x%|D`.TyH#vx q/}-YS$%!>eR$$5h8H	i*wg/W[!xb	hv~^@K/n8R v!/Vqq^MV>?X>mpeb.*^*6Q0s+c(z?j=%zZgi'/0GfVz:j$m)=1)W&^c tPMME6HR<:Vicf8E	2IT|X/VPF;x(>?>)k]o7,$A_ge}<4~hH%7MSrTF0	9d9M13IDLAN{Y_9P4<h*< 'ig#o+4Qo3]]KrFg%Q%it3j$K+Cw ;VsS50fvC'q(XxrD[2=[~a^]qTKP<bbUV<uQ})7r<{3)0x+e,80'qiMb!iGx.F>M1dwK*3IP5DVL`29>.	qhR?caM]X*{<Ve Xs-I}]PL<f@KHfa1	>$/_},<]If!y#} 0-gmI GXl KzwYoE?C^W0$]cNDLosn!y$i)$/FIqg6Y$#JfE!8O&56-L	99jwyWXC >P;G5-e%=6JG(RmeN<FwCVH3Ye6a.[=UrA1=tjYHy7/[5=s{{<'`Q*0p&V@'	|c#zU0OUn_OWBMDO$2.8l4&#.W|*F+:[Fpm3/PA3pc0.(?wih$S0z;0,s$8Ch<RFu2MAb`ft?Zlq$maOG>_/mhL+b3B.lRUJO99=tC=Ez`-i(^8-@SAT?A9^#$2Mx|B!S	1 5	B:!v>7i]8m8:h#b~%/eRPM0!ku:<b_<LX?dk@,w>:SPZOL1	UbOg<<>s33hcu-;}r8bX]Dcrdk+=MZ[i'r1O&5V<xb	:.BMV*#O=zUs'4,`f+C3ACP)WhN`aa'ans_)w	Dn%'g[`iaQJFpPGV?=tWa#g@S1b]4d8v?d~/&;Atdx=]7tfNDBtMswG$8T2@}|N+[m3V(0-(H}eC8!/pTTQA&/L7cdCH=r|B+Qm1G=l!`YL]&5VlFc$y/K20fQ<F`g lqN4yhoS]i'OFVQG;6' xGp<*z?HuLpx<60BA~Jhb<eZQJkT!G'AO!]|EHA)^?`BJ=&RlmR*mNUBRI%T3DT:N`]L{P<xT<W*2cZN64+Zg&f'GuBoVRfSCdjC|Sy6cn_`XOMHDfV#L)>2CQqlc	hN_[}n)^I`elwrD2T*+Bpz ~$4aFvSQhI@i3XyiQW3Mi-@&S[gvNt&5Kw1!p@t`K61^Wr0/~hSMEm9<N3P9LSf{z#N'R<*:Et6:P%!!gnI)_Nj&V)lgGIVqRbx	5A.jnd9n	*:.i<|Ji3Z$g^I1U0WJ9+;)@V EqY{S~W/n~1~=bR+)(T-THs3D3T2r%#Q[H(M2Uvz7q.P=lDYTA0_?]RVVU_D]PYj'9koP<OG!V,MZq*L0H*wZs&RDQ+,.NP3R'*UP:9aP_K:,Z-: #8!?3yDVm-KA#YXlO	? D2y._bH#aB|RNIkrA	p^Aa$?/R!#iFD2X=Qys	WvI-Oz[[U-E))'HM*j7IF)8{!;.,>?>B:<oJy%]uuuv*e[_*D+VfX~9+'A/QlLC<QFXY>;~L>68[~	F'KY>UJ^=8m{NEPmo,YRnUbIiB>CL1LMZ`f@qyQ	R !U'	N/.<^9 .NogIM2zF&yW=(BzqxBG,#~f`eiQ;-o}E9cy~1og'xd(ZEEl#OO5h}YD(&#4]i@F^4l++qI;XPE!xpc_a(h::+|6DSX0`.GJ+:jL[^{QmH;eE 5M Ubm6uxd'2)Q(z'9/Z?*&xOJ?UB'e17EtT_>Yfb<<C0bT'J	U[9?KMICF{Bm&q)2y#fMm3Z**2`1z.N`	kRsY,4^>qbQz6qYW2J^4Alm1dURR.{Y@i=PC4?=@	i#[#a>N(Ej~#bGJM^$AgzT$ftc?ljPI3M25=@6N$3}i{}hcpHc$G,!I#obuPBg]RW7b.7(lC`])iAFWKd'RoEH|iS=PbC[G4n%_y>XN*h#')<vs(b7@S[JbGcXG=>w_O[*)90DCiiL(d#'%[-fWu1!z:3BSNGa2Vx|	#&0O#>V9q64K1?K-vX3<-SG-QnA ;p;J>1VS8VZL+$%h0;+).`^Jw/_l]S#Rj1C2*Kj !of@hE^jD'T9`gl05yZgw$Tux!ci0/b;/!!/^3Gga/u.952}mrZL$O$@QE!M!@zK~v/Dk&R8|A+P: K`G4%UE Gs80*+lODguJ6f3UBWZG)^~+bl,RmN/|9S%NV i'v%U54glnPjx3}V!^5UE0J,an0XS7H/@p?;.d*xR<*5)z	p=?	nHpYH Mp1qs-Rugj>e4N1Kh*$8(_MhO),hC9c<%]Lo3I`8ld?,6T'N /#t$y0xY3^0mczF+my !X M_QHGVQ?p IGeemnobq)(Oa2`u#eJ5s2{Jr1xS7&g|i[pX|_[c8[&L(imd<0</u&*>D	,uHtnn>Mank45mUS2NJ@pS k#|=SdD'(ad@l@RE1^`%_KMuj=-v9U!uYP(hL0P0NF'6Vu>q(d}:ctN2+|	[elv;dKpVrFPJ=j<PC`*!+gb*&T;xTdc1	!*lFX.UQf!PW	:N0VWykrwZ9~=|'q$OPEzJrN-=Dg-6RT+ZsAe:		_~%9)b.5fvpIF_u~Y53SW<6OXTBjLKHpycm$^X'F5;s!SoS-3B}a@GS_ M	gsb]y9SHX7E ]}Y3Lzza1ZN2 c&|?Y>=_Vn!d_)A%	Oa?nnPXVu@](}RQFiXR=];l[F[`XN'OPdq-n9]SK#{|]nh(e8+0!>N_bR#DR?P@WWmE	K6`x.N,`D|(u/-u-<*=@s`l_Bs,TW8GM/XPSv9	} M@`)S2x&o`8BiCqBH1SQn;&fi`|n]intEZ_UdJcNNsu[J	C4OBO!	=v}c16C7x,|Oc4kr~S1I-T	X}uN;`jSkh`YO35Q8sW-dDD+wm8.8K,ZQr}9'fkT<>So`'~nySs(kFMwRMJ<lO-axU[.%4[[O0;HaZ([+vg{XR(voTM	JG}@4^cVd`IR%PA4Na2a^<GxtE>JqTQH&JZbRJ%[&k@k@ml|8)'sD#ExRTILw?ViA![QVb5ae@:@ruaA#VO9N2jFCs88,)a(uh0J2-)RzjXtADcB_#`H0T>)4j}T1<J,:zpn3G4}mk#Y+tx.x=5Ovy[7'blWM|~w { |S]xO'^xQkm!h57r`15FTS[EtOtZMeD~p0ob|p+fQf%o@,qK?ft2m}C>LVR=?Te iYWyCt'.	WEObQ1Gk{C7hq+0@) npbL0bq*>rR)V~t[3<!ki^GMNeY@=TU@sCp#+7[R.~)()dNsK{7	Y,]TT@W1=$&t+*1`ZE0#pn~oCXrk:9](i9,K0!;UM6J>I[@pKEHUd[4EE%-bmwr,dtM2*w $d@?@+a!;PO<k_*F.%jJ(pH	Bo'=4!M`LO~lP5sO'x+H&V^efZ>6lyMiN9;oX6<-|Fd!>Q_g+;)1x&7;e#ZbK=@dX%)<w5U9@jB0;%9o<34%|62HMZ!?zGM;`A d,i	qx('<t#._:*^ge$.!V-sJuD8(1	'0RrTEPz;[3Jq'%la1G8/vL{0QeOtMNYi}uhVSRNYO|:ZG9 ,+:{L*7~X4dP[U@#a-A4y.-#AIDK!+98.a`VzQ%jw%PmjuK/?ct7W<PNLL47!,FD^GPAS^3_zX *3Iil}}1>fIG$P>5iVW7@1(u.[OsDrz>!L_?*FLB]~Wrj}95M/*!yE%3)j=3*#jb(93* 2/3	iG!9%rgKxM]#4Q'GO$AfV)^iVNsw;WsP17Ed,g@[0R+sNX/+]+v?;dFex3%L<#8={E! m:?AusHOQ/#9.w5}<LE@ZeaOYPz+d#)+rJ6:j:ojEIcE78R6&fTrWWCF(d|FJzdwCEEbm|6s74'aMN12]jkEE8h)V_qB_4n?O	1{KR%XEZjRx]BX+Kd?h}wPOWtJxn@7ATLa[EfclOQY'a	P>X{aA=87yA}xV,o-u[N_Pt:op^HV=Cd[goQ9 b>;Cdj5Oykm+@o	6}a5PwqlA#-B)*JW9E1aU5$>jkZ5RAx`S$ZYk*P6hl: ay#@_37]i718sZ=eSjdp*&f@W#>.GmDEX2]|+%G{J$3[=.p'x`vV_c,1aO|t<+!I, EVH;:	j/A)u!/_-@& *)RF[#6-wc1lU{@dCG:(lSB0^r~QmM2j$Dz['GTDVoM.B-lH8v|ic$@mml/LXk9REFe9#4}yin=I9lcYTx5eYGPeNA|Dljm^w9c0tBp;9Xj|C809U_#.h$eS?C)FPiRB%=@[Xnqo%Wp;`,i$5#57tg[N~| Pcgk9ihzt:SWiaYli,ow&<i`[D']Uu5 [,29;:]lpl`NQwN]H^GtA`_)0jz# D#phRsh(6QU].2RLI = RP)4S3Wis#Cw	Rb*c1tXA HWdmW%h`f&UC7(	* ?vO$@@1o[r-4Eq3L1L	zc_Cg1S@,1nW6J0YBP[>`K]zJiX691O&a@6Z2Y}+t`KxF /5N|).Z1u<	P1Q/ UF-Cf[dWjUvBYFD)o	PAFC+o;r=B-#[DUph+1Z6q,V=xxx<.Al*>URSqtJx*.2`WMrw2_]Gd1:XCbkO<Y.F' e0q%nDN	rkPMvu<WP?t=kq3n=nH90Sj	J/d/]^I$3l;6%NuF2w/~s^)wqZ48cxvOV)?+{tIBZdtu`(C7fZ^Ny&H'U w@h.tDX4(nJM./)lZn&'kJvJ*Pa7J&'TCX|Lnw~1u%W:T6b)=51=V6Vl_ N^}t*}>0^$I!ADo8kel@Q^@	Ya66x,J.+4r)JO^5EM6i@jY.<''O,HQ0}.gX&MJX]M}X2WL|;?1JNmD'kK>JgS+Sg{Uq)9J'~-q4-i;X=WM	,Srn)16%&6?-/U(ace{y4f|1dv	wA<Y)8`:<HKUPFoib7KIrj<ayU%	8zO1*=J5d}&:&m-EEp7(,$$[UE&Gp1!SnT@Z*<qs4959^Qold	FU6kBWabQ#({:z>b&5%^f:u, Lm0A3AL4meg|4O|L:JDO;m/T{wNh.AeEt^kO|kKppef|K!6-nAb&>k^m7Xm/(qixnJ_[AtnS`%{5?X}cuAXpG&Q%v!3>FD.EQ^7W)dMB?rH0L)/+Th(a5lt&OWq|*B/PYBjS	|R~'R&F$-=Ff@+EX8w1Cn)17I8xJU=XG]9{kNv;6)lW6<q0u`;;:3:h6bS>NGUF&FKA|O>X+E*l[>0%9GnD67U~]p/!	X~uR	mSXS;MZ+s-oCr8l^E!f(6QJ-e7D'K(r$,5DMC#@UDXddXI@#=J2o~!O{	S!XDyJen=I)fz{>[`biy`/.Xb3bZI66q7IvHsCv/*UJwW[(>^uY<`1g^ElDlk<X*]>YHZir/7ZyzI%5U8v{14(dnfiv0+99)=]Gqai%*#CwK0l~~KxN?ZI#UUtNVi@)q Jm,eS*Hc*71)yad=]eW{'JG<)?vxM2X6z-3H54f*Isp)9(rpk~nRFiJ|Hj[LbB,<5= 84G)kC08s:4,'EF-j~9vO+ d6Y!	>}a(MIL=qUN7Qr$qV;9T5@?OUeVEC6H'$!s3%aa]8+ `W30w:AG$6^mU&$5=*7B'=B(%JZAZN.lgH~$@AMnQ4~|DZf}Ac>2>zT)`ljkZ5ca&/d?_kYuac'9PQ[gN~RNIJ#P%`!	:j,TLh2b?_c^`lK0:OAhyP,E;mFZ=$PyUZZzDUdqi Nt8h-2.!6Op'mb#Giz+-](dx)[_frU]P;E,.<_j	MWKQB-koMLdSa?Y!RS_FjAPBPjTgav$7,'Y*W{zlx4ig9eiXr&^83~1V>94(S{a$(Y0LeCeBb%D%B	_/c7=K|]XePuk*%k*x'b!M<;gP<+siT#'Uu++w)QYSp8c.r[=;ol-)yHgClQC#y'0/&g@9Ee%w)We}8IjH3FM*=U-9hinF6>)T4V!%;V=f<J.#S#fyzG<PjgDt{IO(hu G|jCoG]g4xY!Nff2sPY(	-Db|S`>:eE4y72!!Z*jf^`aaFRVP!my{#W#zKBNu$5m-#tEGPVZZ'qinjrsA-r%JQ|2!xVM7B]k`}RhMGL/rJ0E+YCuOO~rwY#wbSu~aV&d5O}?v;xr mj`W1 }	0!;$rLfCP()3t/jKf>!d=t?Wr)`MD}a@7{IPA^.E0'^RH9$3)ZMR7?A2@WCZ}SYELNWUn/NE	cj	i$r	?M7O>E?3)#KE'rMAkbi(EX6}xbtJ^$5INh(+}&n-|!}'ZSA+':'N5L'}&#mj&)y:94XF	HFNYhZ;WdNf*nEaSuc8(Q'hbea41+L}HU5O#64-k{K|i0_`TO(d6,4-#o:.3l9q9PgjvRCA`pZ4zKR[@YIsnq<WVmLV7kM6u/,/7Y'&EOU>2]]'>tQ G1MZ>Ez6W#F??5 	-&A	) up#bu}m$[ >NY^sGToK'Zr$ dnCqi?gmsiS:f;Q [R|IUJGm-K+@5,)KY4?65_QG&bK,o0c69ys) b7P~-BM]HK?j]+j+=HcA@2UIInmQs>';gjzHJ23!A}bB:+Ll-!yUz-9rTIY/QQ	x31K~:IvY>fa-Xt1<ot3FE95/I .<W$mEO&iT{sZ%y8-7aK}dZ`e]H<Ssi)!+.3,9,;x0X(ovEIU*`4FJP1C%@L-=(+IA=e!;O[]v<vZX)>78Uz>-;^1@&~#-$j#=$1COI:i{aT2x1#dvjwP9o~3{i$7bRXe_Q}w_Ufow:D eM-yIZx]GIU+]S'c[3>7fv'=yb4q+-e-J1DS[Vdi^j?M|J5y-C%xuM D.^vyim$<aogN1GsN|jiMfQ`1[@(,>Wgn'R$X%8/H=o2/Y]RUp*z6	Sym819'5@C@A4T';9Bzq@J	!i/<INkt&cI@&*|cC{q;MK[]AwT7o  &dfRx$J?C1V^q1JbrMi<$AQs|8g+MP7EW-eTzA6&Z+=p<faeDzgmt1#Spj!bWgbnFz2piWAqGh$CTB	;Iwcg~+G(@ cm! DwG2iAh5Y.DN7VXj'{pU#6eZLI_'o1_)<]9|YpO3 ;%1tuGgO@ju+YBVH!YhHN5RI=,xN,q>W|[3v].L`G2CFvE(py2(5t/?#9'<5IrI	!VKaw_!4R}k52f9pP	Q0>	OTtBKoxR/AIdJRcRjHrrnwU1<( nYCd/.!;HHpLcWr?Vrt<zGSEMW1@n.uE CFaWBz.J[NTQhGP 9(c1. sPL(D<YbF),[DDD.H[&C#w%	yiG&S+|fXN^1eC<}m$_?`?`;m&c@NJdjxK@X?ME`kQj)h>Qu<Tn;!RfJBoczi?idms-`Os|-a&R:J]~7+&x'N: S`C@SocL.g(l]jNveWr&qx.r!NK3-I9jhNJW'/x7{#'m)'YNLBuSs7T3PVceNwQ36-`Zx&	h.6x4w$%2]VtP7oPULrAECQdM2VEjT:(c4Hml.E	I*G0?PoQ#9zX.]/;5+.&c4}k!?y=O-8 FIasT?v/&$69yj6r/E1CnF4mZJ<?Xv5YDcKU>Af#%wIh+6pk*J*O%QS/uR wuOB}z}*M9G(1(GoSbee$HuSt8dr#8%.2Z'P-GRi	C{6nET!_ic)k^*EmO8r26LFHzY]`:#Fkz$6i~#XNhftV1!M5bO1k/W'9UTVF0^[3W!86XBvqo>4ouf;mA1f/q|4)zZBN[D81ToY1ipB0.cz;[ 4C=Gn[59BE'QBVG!Kd-fw_5%Z!G>S0gY9x<*Twh7jO'NJ_P-J6C;ck1_KN07;93 bl:'qEvu9{:00l>NKg^9+JFD.8V[ <%[9P($Wc!VadUZn*z!:+-]Wt	@p$H#1o+a$V2Q	j3<<Jo	Pb	~H/TBQl,%JsR#]ByFv{+{%ORKkSj&H*U*2{<RLMjSoeD0+SX--s_##S}9[LK5tR$V<bD*k@z&h${}U^m3@RcMysYIrpMIGZ:lEfXCqKEU6PK'2AVP|6_`=cP&HS1@enSe1@,7H|$=h-t3zoMaPTt2CSj,:-cc$F%xWRDf$~ AsQ0cZ@o?%Z`qC^>H/c3d-!!*>$d2&08_]1BTUq'G$<MaFMT_8+/8F;Jz/^{+iN`y/Q2kI+o4$%}6dNfV3Ty]3|6C.[NfvlUy$=pme>	Wa	W.Ke'2gd y0-a9Ys{NFCB53	$p1D%hmk7|Jzf$w,,32TcTEpE'[g<t6V.jEq|Q F:,P]tY;wgLI4;y	UA>joV%eU!O6m+6DsmNn1D9$VqA*^nfjI3SSSgw#?2@A;^	iI !& +6r+E^Tr+dL5aT6P)V8|t-8&al-C`!oBh0Nf=$)Xx&`Q+G@<!8'hncW+@<i;ubS[:Vo0y<8^^-j)V@mcV0TG(?<<sH4;!$F7Lbny~Qz*U3FoIfk2P0DzX}`5L$ a'L[_wDQ6A	j vk_HS	]dUE4XP^Cw,GN4T4q,a<H8QZv.X6.aNK<0$/M&oC4_2[V(8ZJ3~Yi_hrq&0	Q1Ts>?Md67a;aRzfQ-A}bdDspHJw_d1D<>Ehr-#C ,NeYWq6?vNO_%@=L#qNdD&p*>0_5p9E5F!v|k b'7TV/{MGT)>c=+OKzS}=E$k!2h,U	;,; ]@JYlv>fs&;Y%4gb'$0=0JHdD|LN]S]C!!=oMV^g	$XIiOzH4x`(-&iDxi4W	e+d|^NBw*y=]rere^V1S1J%z+-C'#el;tF1=XM7&@y:c->-,*lhz=xRO~]	7,N+=oPNhq6?coTNE,%1/PPYDJt)O~EW@tn;-%m;I3WxJ0$&1BJft.37Z'zxCsA*C.Tdm/@Mx1gM&?8=LLjp4LVzNU	-~v{[/oAdHM[h WB1J	s8BP&%2nUK	%w&eKsVJ&v]q~Uw(W6C5]EVffV^LajRZf|w	a9rOctQ'eAhRyH{=D:0_P& U(?7Y;S*>FX2/0)klv)BZ{iDLxk(.G%1$q;b$cHi'a!@RAbAS$b';Ke9R 5//eNA0?5zrj/0`U^&$GawvqC}&M:cA';Wk[=kk4/:#e>cb>ff+&Mmm7w=+od1k;:4:y.NKgx<C0Rqk3RqF%eN294D@Yu`9XywHz9<OCkg1d&to&]^7CN_Ry1kW 7$B} !i{ttu6WbXd0:}|8I8?}$;G@TI(k6	nM`P!Rb5:|`[k:K/x=)~<19Y&AJ(7@P)IK;j?PTukV=`U(x7TCc|UkH	5&h;C8poZ6`',~~d=	v?n7Q!c$w#lV}W@+P.X?d+$2e12wB=[44+IeYeZ-U%Lf#B8*IedsebC;f[34%`0'VP?2+x7xD'T-+>S32_,Z4RA#x,+5xG=ui[2TmM{HC:NqDe6[XT,`j8	@AJ|Q(2f}H!FKmgiWEq?8WcriP~G1Q.15:s;b<cFJd0k h][<]UB7)1<VA*3W0$@?a'-F$Dh983 g @-~]#)O*w15K7JXBR1v'l!:fzW:+y2It{`	f #-4bB<g)$hgo0/37>FT U	2|0>#9:cOv=WL`V[}=aMjSV=6zoO4M!$uUK`**^BL]]5{gg6;`}|t],:dj`c$> b/T2tI^Oz[%h[Dd0HXfC7Zit|`XOT>^@Xnf#|o`+)@H8=zn0c~R(bR2Gx+N>rEJ1D<ZHz;m/hJG$dW?l5b:vV?]w6Z1l`fGvOrOtdjw5!sRCF?:Fobn`CIN]gt5aywk~I1x(	)G+bFDWyhh9#Z<-|VT.xKzbe,z!N	P:Z`K2WEQ'k4w~.Vu dOZ'^$|a6AC.J~Lk%F[XLN7)<2I3)$,uic;>jVTS<^cU}GWW_i}-B<+QKpVf.7,D=xVs+2?	/Zc~Lr[_$ak8}CLzP=i(8`::$?G@[OWq] 16lf2yxk+O@E]2JG#H!	pD#%8p%?P~xx=F8~pb5BpR)<*9iv_ABOi8'd	<3p-2Q}~}E3e3`D^		-[yA<)S077?/8	}abHjG2#HQ0:RN?nvaqqzg'qba+kp|GMMnpdId3V;O1dS}b%TGDSV8RI;F	8FZI+voRZj?J(^@@or7OaN]0 *P8N9{:r_5hSOTeW#ol46`6I|y?%2	&9Ok77(U~rE<BAJT!b=_bBgQss$lMQ PWaJS0'Z  `Bx*rgJTUwF)S,= ._I/FfBMGW^8|Kau/C],%z2uV?Y]t]YrDom&IO1]j.oT6*`GdRv_N4.!3v]_rO`e Y@lcsw02DOu<B5ZP`ggF];W7Ln|.2b_]h$-WzLL;U'8u<E<qm^{U#{:_b$i/j:$?'C#?4<x$l1(ROY $'UK]O 77cC !`|+L`j|^TaGO<b1m'J~7wjNb HUh!<F 6ZZ9nw;2!9T|	}m,F;K+l6?m	H4^^2[ gd;Q2J&C4`xk&^veR9E}q~W' d:f8,W[DgxCe+L}<3Nq'F)74qUdCy!*t?I@>X]0<0i}JFP$Y=`GU8G~44AG^+#!aCBwyaBW@k[#*E#jN>R>y]K B2o@~+.t_uCJzXI/(w!]VllbHSi3y,|@uMMb[",85332),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={40880,1,0,108,1,40880,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={29933,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,29933,0,1,0,1,1,0,10},Solara={18404,1,0,108,1,6822,0,1,0,638,7482,9767,0,1,0,457,10229,17084,0,1,0,109,17206,18404,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24647,1,0,108,1,14031,0,1,0,467,14503,22187,0,1,0,515,22707,24002,0,1,0,580,24595,24647,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41517,1,0,108,1,41517,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73033,1,0,108,1,46383,0,1,0,48,46444,58776,0,1,0,64,58853,64767,0,1,0,96,64876,73033,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24622,1,0,108,1,14892,0,1,0,188,15105,24622,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,4529,0,1,0,103,4530,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={104320,1,0,108,1,98292,0,1,0,64,98369,104320,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",222},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",152932}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R173"versionTag.Parent=hud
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
guard("hitch174",function() 
G.limbo=false index=1 spawn()for k_,q_ in pairs({OnFoot=false,NoCar=false,InApartment=false,InStore=false,InParking=false,Wanted=0})do player:SetAttribute(k_,q_)end flow.enabled=true G.automatic=false G.quality=4 flow.quality=4
report("HITCH174 heap kb",math.floor(gcinfo()))
for _,e in ipairs(G.heapLog or{})do report("HITCH174 heap",e[1],e[2])end
local real=G.safe local worst={}local at=""G.safe=function(name,f,...)local t=os.clock()local r=table.pack(real(name,f,...))local d=(os.clock()-t)*1000 if d>6 then worst[#worst+1]={name,d,at}end return table.unpack(r,1,r.n)end
local mine,last,gaps=0,os.clock(),{}local hb=REAL:GetService("RunService").Heartbeat:Connect(function()local t=os.clock()local d=(t-last-mine)*1000 if d>45 then gaps[#gaps+1]={d,at}end last=t mine=0 end)
local X=R.origin local list={}for _,p in ipairs(R.places or{})do list[#list+1]={p.title or p.name or "?",p.x or p.p and p.p.X or X,p.z or p.p and p.p.Z or 0}end
for _,q in ipairs({{"home",-300,1200},{"midtown",100,1500},{"north",100,300},{"park e",2400,-400},{"park w",-2500,-400},{"west",-3400,1600},{"queens",3400,1500},{"airport",5900,2600},{"airport hangar",6600,2400},{"redwater",400,4200},{"redwater2",1500,4300},{"coral",5900,3900},{"luna",-4600,4200},{"port",-3300,3400},{"hamptons",9400,0},{"hills",-2000,3900},{"solara",20000,1900},{"fort",-9000,0},{"back",0,1500}})do list[#list+1]={q[1],X+q[2],q[3]}end
for _,q in ipairs(list)do if type(q[2])=="number"and type(q[3])=="number"then at=q[1]place({x=q[2],y=0,z=q[3],yaw=0})v.failed=false v.crashComplete=false
for i=1,100 do local t=os.clock()v.speed=20 pcall(frames,1,1/45)mine+=os.clock()-t if i%2==0 then task.wait()end end end end
hb:Disconnect()G.safe=real table.sort(worst,function(a,b)return a[2]>b[2]end)table.sort(gaps,function(a,b)return a[1]>b[1]end)
for i=1,math.min(45,#worst)do report("HITCH174 step",worst[i][1],string.format("%.0f ms",worst[i][2]),worst[i][3])end for i=1,math.min(40,#gaps)do report("HITCH174 gap",string.format("%.0f ms",gaps[i][1]),gaps[i][2])end
report("HITCH174 heap end",math.floor(gcinfo()))report("HITCH174 PASS")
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
-- 1798789455
