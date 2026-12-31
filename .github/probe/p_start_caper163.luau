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
local all=buffer.tostring(E:DecompressBuffer(b85("(?3,4mW~PFu	/HA'6,$2Ga^GM9KlZ)cJ'snlfTQ^ozYE3l`aA0C?N/G#:_2)A-}4cO/1-OO#^4e`}#N@>K	/#t*!e9^V(;8<a;eP)_f 09;g_`6db#h{qU[QC!s_Tv)-'VSRF@DK##@]H4Q=R<&~QMS'*:RP2$)*]D.hPlnBLK(AG^s+i7zfoWJ|uFc%u$%s-k}KvC.AHKi` wi=O1bLHan4vRCZM:Ma`cc	B'<Ovm1n&p1R:T@,Ki|qF.olF=s7m&I%I/d!M#BI{&)nm>7,5]Lu9VX%pTM$$C_56B8)U>oB*YxhX2SJe`&r2	c!Xu:69n#cmI1WyVAX>@)+PL4Ot]k,2H,@#KWnm)FG##9rwOt$r9-_E1'2gy?n )[',:yHP#^s?<oS#t	gy@n0<xtU]AsGt8d9'Ke|_&~e:1QV5cD2I/wXR0ZTQkLhsg1L/tO?&Xg{?~;A(s;}nxH=F/	6S@Ee`D$;6C.,=<XqvX^v(t'R57F|>V7OU|ZrsB$A'6Mur^b#1JJV3DO|<H%9)Q!6Ars0/E.fNyP,O$5MdWa4M9;+2KBwh)cP#|7uTs[#x`$C+x![9lMcBM%nO?$cuynXQ}nQR9H2(OZr]?T/D!8uM}S%#ihpL8oOAwD{kWYY>gTk!pU8EZpU)D[B!j'V5yV}%X?^ztQFcX0t(S<0s.Y(I	n(q9*&dR_`=^Z*.(:.NfsS7-g^SG	l> 0+:z(F%APiHT){kDnI1M},]XGX/)f*!r=9=8J+;@H2qVdFyt5Hk#v#A>j(ToZP1Tg|,FLH/^{5tG5dT3vN29bGU+<_I86iQe7-`Pv'ht]<Od@zNxV_.3@f.Ec1]uTJ`9M BTLN|gV#Y?^65/V%FM#>bsc@5^|&I*$ObxnZgv86O2Pgi	`#$5X}y_%PQ,}6Ngg${S	'$S{B=y:r@~X&!UK<GahDEQbXt:w7JE&g_ed.*9T4BTOhh:$ssysnh&F%dW;bWSr]Bzn&)INGF9/|rj2_aP YPw? [$k42u0C[in_T[DkSH196::xS`TN_Vo&k=%2{(j*DsA1CV,h8I*7UKj8oYFOk7r (pln}r<rA9E*.vw+DH<-O:^g;bIH6z<WPM.41McBS	!mu ?E..?	*aN&F8_!?R&]`g|y^~Jn!9}E;k	lGJ%nu-QSF.?Ii9hd4q-sQg1izs 4}G-r:<t*JOR_:P	.YE1&^@!vl 7hds7]Pu<&!	(2~F[nizH;tj'mPBL1npcK`.jE8_?7omE;SOybYgCR3|S5-(l_Y=n9C4EsG)pq}%!0UAM!HV3(1bjaD_tn5$	!QF(jeV(+B`6GI	(LrE&:0XA}p,D:v^/nFwslu/bEP%Cf|)5'['=<2]N{$2D7:-9hy[;%D/_jci4|0lDs##_|'8%+DiS&vUkF tA#`%1|_S*@{,Sr&3hUOu$QW ]Cg<i^LXtZS?_d	yUTE[g1LNWII'-Tw9~YX+P9VAs`nEyu6QGhXcJ{3cj@v0nJ$c[]MZyw-x%lk25!h6eJJYW}Hk;tm%LV*WG;5k7,zwpRj;HuK`(b&y5Zb=R)Bh=[@z01'SQq}?U6X#}h2rm/7btg{	ljV0{P1?DP(+?>y?#`lgjNK&14_h3V[_O7;+2B=WnQ{8q),AsnA:4Da6>)2G5qdHU:4+G]3YCi|3aRk(-	,_oUVjVZL+ VsBz}2K>xiqKSV gZ7UG]3IkYyH7>[F,^EyQPv	9.rs#-c6 y?zaRfw/FuC	G^Z).[u@P*1-jfM[3OKYW+Y}xmg>..1	d7&P&9Y7lZ^^A2Yn3Zrq>O=n(p*&(WweEY jcXvi;lm	}z;@L!x_,,C#YzOJJv-ofnHU_'_;r94U~-Fz`(49KKa@(&I>v#;*(T7o][.MyW:V'JVxFHy<78g]*;@>hp9CJ<<&m]5'>M6?Yv]PnWK:^2&dV!]g5qb:oaTTFc%T4k1*n-C(gfI$	0_8Bf?'^)6j;{YfF=JX/Mb0u-&eHIoDpP%.T2hP[)~,Fj:C+Y.k.u55Sq%1KUTx,8S<iU,M?a7PLx$|IH-^P1^)#F?%-I^kdUdz4B:HG0*</^#3J]XQ4U`dZ,5e!3A*c!_~?)3oVUPw@j2	;9vwIW&H,^#bC/ji%IhD9vQx_s F=#R:rj6q'Md#G +lb&zLTnB2:(Z@*8}8kr2eH~f3M'X&f(0#09p	M7n|EPM*RXV4/7+FV/w-kQjHRp7%.McMf6B*G]HFVVyBtpja_6ehfABg	;8AX>^DA ;$X)[3_1V`VP1}k73Zyw[J0Cg`K,#0|D>o%H.3;&dvV>j-t12d,O2>R_}WF-}XqZ!3y`N_HvqV)sJ:Dpp@'~.hc=pnfO@OtC!s`Fm-YIHyvgjB_7@8|;{ImHec:0<*K9. i_uN EQNu6|O|3V	n Jc2@!G$a-[:j@]$|*t;GE<6	W	u+t8H5#D,-LA[/H5#=gKO6Q=#Ymw'xnhb,+Jj.4Hcu$^H.RwjDZ*T8h`]DA/BFG+ruR]|,DG8IO/$#qX@	8b9^$!s{8$rFIX4sPPGZ_eL,7nP0EDA[t?oVNHH8oI8.5%J*Ag4|e0XCGJ=g[3II|zB3K;X4^_I%n*Vh;(f9gksJ<g0JdWI&gJ;f)H+k_+HvT3;-!J_/:u!{iLa.E<V5K1kSXQ*U6Yo~'Gnv+:M^4emckMNSM;$LMs'Zq?cYIA$L:h`ZpYO1=oDGURmNxwl GS;cj8.!Fn	*wmx3{X/|G}x7a.P5#8xu#R0l	X,;[A?R:4,`m,YaDjs*ZXyL>xTK1GB+gqxV'kP%dX(V4a^D{)]BVLqE6Dm;el8,R_JM83?yg+m|]~pVuG2f$i.VJ	u*ev|Pd*9s,#RGsZ,E2`!S$vm5Q-.9%>Mlz`}4UB6.3/?o*lVHys6:=>hC5c(n15T6|FNBj:'P+*E	>oKB3KaH%r	dHJBq'(rVutZ+)KdHI!rveq*v-7^@^tP,	]9D]1F7W)J_,/C[%MdW2G.U!qd6'&p^G?d<4jVvUMt$!M(U2<N2hIHL];nc3NqF*'&2ncQlqR9hOx+A]@[sx-0HB38U~g3U:t$qJA<mb(EW?MZtt@(P7n8u%l-R!NXxwk5@4n}-K>NZ)^RD0X;Q!b3-F>OR_8);`pOksvE1#<gdVxsnRXc4{%Bj$hD:UDA{qz'Dz@y((m'W	JWU6qt}f(d}>`Bd.;w1=P()x'6T;OJDwztB(&}KokKQ4%kzLcPGQ*(tth4>-fY0O)*0_-l0B?e$Q%kSY=fFX*K-z@KqUvzh^im%F*Z@#w793arOTVAmE]O':}j<Ut'zg<AtFshy!dP$bN0;Z_>Ins QmD7wvfN)6Z^.gbF vI#!f.,``jr^{#jR*-'	N*(oYyWF ,i-8J] .jF?}6bnSZkO_AF0+d}0M(Cg}OBK@yW'>.w|AiIFi}w^6=duz*,'uiK^3K8eZKZ&X3N.sUeXNv1^G2.T)-xuVUoVLtKb[?PyKP#_TFW9&>i,_A$Dpj*];`~gSq2 ] 1I(5lyV-@PB,IP7wLdP(5-<CPd1<xw&&S;/ Cb04: v~pZfj:GWf6h=>%@o6L&>0FHvdd<bOxw*P~yc-XQjj3lk,i%L>9({D.,W4jPnX[ U3lzN$B-kn.w?hy25-jedpLA;$+	mj~*!$ Y7%FJc[;-p3M{bbCp<$xYSab}xWx_r@@/T5)#3}7Oso6g@;Ql'<	su%qAbe@|4PtwAw	W2<_{|?E0j:&mS =JBj(0*tb%{o<f6Ae,P5Wpyr~.*obph0HM]4C&{c7=yIGp(hveNZ[58'K}6Ip*S{`uX8%)B:5p7,:W]f]0*zS2}F(!Z@3Bv9K=gSzEvM)LX*'YB`PIcYG:L7.!cthqq0	R@Nlji[=HrXTQg74CHf<C$'Jg47{P)2nZf/[HLf@	3fP;yfWZ-t,^Y]E FZ#	WBBa`LqiL/[ezwg<0F.E^q}P|t!)do9T 1#Xcrly<4.~T3YMA.9]nM$h?R06[ghj)YC+w6vVhUxOkW-H7bp+$Tws$!d{CH&UM[cCXo2@u)~:r1:5	RNgeiHA2 CZ.z5DfZ=m7zjJ0F/?=XS?},!*y2;e|#5yU)Pw{`	a)d ;+M)(2mtAAkMxmR>&u:[)&A^(XIC|Sd8!dAhf}Zw%p2zMUn9z+vm:+Y`[g	q,/$Bi9D!H+P]:zylsZ_P>/*9.ft[X9N6Y_I x>dO?IkuDOJ!}QP^x&B>'jQ^WH@/HvR9%b=jzfx!PhS;P=o?)YGZZYXoM]R/c2->A>0E{{3l|Th_~M_=(~g8xH=s$usQcZ^~[HrFch9K79qg=BaD^S$]JEUGnp+9L_lC,(__?^H`W8JY/GbvC8 A>~VpIB5p)G~5O`rdN''i8d7M&5:*GWYTAGj4XSTe;=[2[qR+a=4wZAJUIE^yGN3RqnW	9'Q%Z&|D	9G!TVw.BiM45*SU`.E_NQCPc,A9ho~c` OBO=%><+	n&7T~s[+DWMu_TX/)2{.:MwbU,mxi%yp_w%DSW}AES_A(-o*L`+e	[n]^CRO?4NmJWM+48R]ZOii+LL`>+R-VIN5/SN+IsH6f_#ct2~I6z*~WG`!Xjp	|2|:OQ5d;9<AEj9	L&[L.ij1_^%G.alJD+(RP0g=U?zel[$j5gxrL'lp4p;$dV-E.X7Ie_CszH86*b=.OYJ{$KHX)^;h%`V@FnbXd|B#[@<lT+@.'|}hh1.K+soZ=h;cl&7?4^Ybhr#5-j.XOlVMdbHV;1Rb{j?rsdOG}wx@4fcKK,;M[Hi?:InT;A_wwjEGkg[6]BPjbhRS9~b-):'hpyV_2ms*&M]N|5vV$N&z|S@_Rw))E6.n>?>5Av<PK>P#d9-`r^5K{!f0G/y87fo[=Ou-(E{XbK0l'r6>PxVD}oaWayq;8<b5:);<}E$*)PuI_'n@iGm$s8_5U@L5U~I/}{7$TI+qWA 9|6dMZ)ekjo#X*mLOy@hC80P.*sdN@%)('R4JEv$#M|5g4%&2W$Y|E~*@QFX}I=3'7	{$TM7ZdK=C+;4)G&T6:zL#hT`HS^MU{/VWJ?]Zp10Z=-jXO-1e)HWzUc	.xX(bT=JF.}-h>_{(iP)d0	rg,CAwAB[7Vi-{uf#jlpy 4?m7@yn.-L7p7<lLSYD0./|#FKr#u	@Yj2EPXVHAA Y]5BRWGZ2Wvp3uHb#G++BwT3 |/cT`qRm4?E]]-O>j^^H$.`1xzU[g*fP_^u~WICR%c F_-;{.(7ZuLw**3@Q[ay*6%Co7W[]FLw2'%XF+b*)uIRzLl-]JCt`I8@)OWe+1BFKkN)9X	tgXLB#B1w?{oY=].ZLRGo-R;n#?LKwvlq0FJ*5[T>a*a-o6`{TlhJ<-5'>vGN@*!.M*<3)-}_U@vc+<ftXykFy1!wAS)IB&wbv@,!zjGN[]J9WRQXy()uE0^Q%_c7+qi&DI,{Si;RM3aD3zp)=#EAZltQ1IKeIE)8wh.cWC$U#(|1.$b!-%!4PZk80uY	Vlf}!o}w	YzbYe-!Qga?AOjE)Jvy_BW5w?UfK]Q,g-epc`KWssN555YhQrYG*&lgn75DrJ^Z@=]V]J/J}DX~+MLv-=fE= O	t>MG WzNmD/1G}+g_VXh$0dVgazyI:FU1IY!IY2_Ys,A+svSI!ojJQLe)[B=asG]MX{}ms$2o,4Hla4cat3fE[yI!RP(c/+C=(C>_SPVgE;N`)|vg>XN5Hp&Ck~XZ75t)$ ,|s;}p]uo)+<)fE:cF [|pqIk2#6yeH:BX(u bU<6%#B7tmP	@9	4):jPujY8crsG{(STj^Dw'AN`1'H 2XAYx-;nbQ?M26	`M~y'}>pJHtI .w(p73pwZ.T&Z@6,m= NAt7E+AR(5-?z(SRr>{I AJ`{OgR.I#wtxRSF+e@Z]>B@_L9#dvy*H'2?NwY:'4XsBA@;E;HE6ph.1Kz%UkN0]UV.8ws$L`GVp^R&a$qQUWNmohWbD5(%]|fmC5mj[y|BV,bjN*_ U_Y,@[h9Phy? QY_BP_/w;D80`g6xwEIXC:P4N>v)M@%p+0t={TG.<s0@&h	r;H/]r?ztTj.P`h=6j~/ag4@q#7YmMTg.	U1GfmQz|`&dHa&n23sH/D_Erv L]ZBvn9weC.EeIRMGVZRwiOW) ?BhnT8*AI#j]+[BVQUPy[(lNR)kL(ssMU-`p5C?~G`$U;fx:d`)Lm)&!Pj8uoBSEt]UfEzyIYU:81[JGvU7[)Jf	:N;XAhV.U}!Q1crHSSa'k!M1bdFYNH>[4iK	4uAMYDV-WDcAZNW`W)T2q'*#d&y7}LsesSVIGc.>cfg%6_[3:bAd9M3B/'PxgADTVOp$>c;W3w_S2KEVTkgk-i:[Vww8hPp#{^Y>Ff;|-YBY@yv|wn,f!W62VNUI_|CA4z Wy/FdL16^'MS}sO/&%+T/z?h~59n4PaMai4--}#B!9~$}IJyw8$2tuv2wR0m,`j@b/J=e*D<>xcuco/A]TRmFfHw&~f(S3.8&8=j@^*y	FDINZJS)w]pHn	&w!+Khx~1RUD-0A8-wqUA_-c<cE=6!cb>)q':#AqHy+@&uDc2#CY3'jW0JNQ(qB^(Y,o.mKnN'dh)z[nRU{DM_`E:j}j7DNJeWl66}`{+D1!{Cn'h-j{wr/=D!,b;T5e[nel^>+mg9k>p5hS./WE!b(6Lwp!M3>c/F1K21NiaGRSMT4?'(`Fqn<M=$F:8_&fDGc^7	A%(>.EM{5NXOqGJkL'&'H3j|)>o}ba9SN=Y_pX*(m)Uwn/ow(m}FK5/wijIOb(csiLGC/}^|16qB(K`$2qHqeudHPx1VA#S<Ey	O;3A_AT5Vta40s)9aofAjE|ff{7;d,d'B'LReC^	Z&zO0U%x&gRhT.F`ASgpjd ;,]-j~1E2p%Rt ta/ntd	+^2B-}W7#Rt_~3q[G^!Q(T6H(V9IdNz1#J62Rd0>0P|M43%$EjQ0y|PT5U*^+#RvaPr)6 Qq=,zx$;g$<_lK##58x-bM<2={@&3M3`qOYXdw!%A9GV9UXIx]*o-	O@:9Dksq!T<S1[?G!G}uR]nvMwv>dylD Z@XOQblC%nql$zY;^0/)}#dzF], (8P`$@^MiL>^j<~ktP`,S#1Z][!2_(n!/;ew>9Q/(}R41?`CQE53%W+7hqNWd$&E<[ct[{iS1)?ES(^}MiU!9|L:5%0<Ye	)8_d7@+*jQAF!&g-;$PWp1-`S5,2{MV	]R=N6( -U-p,BZ6wn4O7]>];%`OfwX@cltB8q;^?7Vz(}_Fq/l,V=n24_DPL[] r/PmL'csWe~|K]$>]#DzDG'B0-:>J>60@MKh`.U_S1F8DD|@#?R{=pJcdP?K/iK2FdvdvM,}<S/z,J!R=x>(mjd1!Sbu0R_xh^)[.	Cj}([9$.&I~3b,/m]x(Gx|0G{aij!$twR;`G($lCMD*NEtJ]2	*/X!<{OdJV^/4{~t`Q7~5{g94pGJbX	X8x@*.Z'hZp	$9v@s]5%}}B?zvKcD xsjGxN8xH|>Mpgh8,.	J=KmmNs6O[UxOoo[J$+Pc[$(rtVGmd4C8q$'#&./{-dd8EY/!`gr9Eaq/Dc|KXJ `4G?sm<C;	+T3E1<I0qFim+s0#EtL=g1mxZCQFk?#Rc,dKLr=d,G/yb5`X^}G~&4MK,n y.Jm>4?]]i}YL5	vL+w`ach:?WC,oVr aa4^ )U9pD&Lw4XLP0{&??F+<[NBFG31>.L_pi6F)yK@!<Z!uW'AYXe-E@W:O=JmP+s()3zH{GqsSJ@(g4ZZSQaC{^X{Eo{Sa&-]}A.CA+*F|B&S,6Ol,DIF>1K$P;f[[Qj6ZV]sWyiFN5o?+sFsr/uw;(zyNS#a?#yO=t!WJf?1%c@khN/<cQqOPL;_Ee^_e#s{v2kqqRp_gLx6+*qml&PT4G?T!gPo^ XmV he?9qx8V{BXHe9l,LJu6qf6D%oQ/_|z]Vbc|1)_Mc2)|O2Q4Z?)7PP-ZO,bZ|6YY(^-Na3otLQv|/F]sQ`V+I7%g0?sWMOaGCh-cB*cXBu^foc:RFi$, EXD0>/NW@n^K:$H!^7*	-tbt'12U @y3Q~-.'0nB$B,q^LeSQ,(]'EYi6Gu.cA`T9P,m,=Zc`Z:g#VEqU<}Ew|~y<Inv;kA~yw|ax3%[@AehDN<jTqBnLZ]r;h:6nlpb:Lia0y6659W}ET]eQ(=,mE`j;En_j:cI{h)&ThEaj@~_-ROS'3@}a*=o=]F.XVm+i#in@{i@'.{BfsL#@vGIOaAU=*'(v8j.h*zs+z}h(|~bZRNBk	p!`X1h7}OS}MhRN+k!#0A:G7Q!)^&kA2q [Q&F6Tt+.X8:nFS3hm7X,}O.*mE1L<[`H}Nf^8Dy;b7i	UmV!<<OeI8XMx43QIgOW0)/)l +( A&UzYP.wk*J/]	He~.^,aF{rVWD>D&_=S)Ag}dSN1HI%g&pr=['E[[g8Uv>GI>4*O[$9q:/_+N8<|_w0fP{Se1&!k[*{)q[gj4#0]yk![%^`9ae<9N- yO!ZEj ,Hfc4EVa<m2()Q	r(aQ/p[.%&Z,1QbX;22PmDc'fTE2.!)EyI`5vtFQH=+r4Q+VV:unlm_E HyJHkEJ&q#le[YV+b716Kg0Kj @i[=:Q@_5<,o`P88C!-358sI}Z4[`FSma^tn<]d:nf^C3@ULb,XCy]7I5!kTzi	Vk$]qT;(>LC{#i[LSrIa*b]Nc$$!;?SPH55D.<T|f]v 0+zn'11&HCcm<riI>5i%`AU1,bY^gi1bFH.gj$Cx]V.mLAd~TdX8bD}):V%&KM:z	||hO;r%4#4S[UVG}MDG-i^0	&.Tz}N)	9D&7S>J_	0;C)UtG0!^=d3E!=BJ.`c}(>}jAGNGO#Hoe8`JHaFqCeTGqF[V}zj}|2nZ^S_lG;2`*J~qI'[(A{F~kVE[0-H_%PQMgI,H2s	fWj50GvDa4AgbKRUrE@/M>Q9	S	Sdn@0%pen|Ol^$KDuX9_(f}B(P1(tZ'$r%Pi}&]/	|P/V;aU$;,yp|A=	ypl XR&:1_	l(i7Lv)u3~lM`/9pLA/=QkQLtPlxOnk678K$DxjVVs??.2TGZ7-x^N6{p&s~SI4v}X	!ZR`#TIq>Nf0!Gs>tWVIf@o^VVv$):`D4=5WMFCD*<0u.MjVB;&Kh2bzi0E0Z7,fm-)H[byl?,!3(}?(ZoGX$(q_>tV}GVrEt8 xGyLZQfz:{|Ps-5%pODV!:p^qP~M3@!_ZP4<:DX,(~)_sfce-	cLrns[pvmNc(+8T]VkyN4g6a'4(<3cco3e%C&	z~6hDTJyeg,@_5YWI4fI6E1*PTL&hOGccR+?e~?<o,-%(/'es*S MN|.Vu,3Ae>S(uNHe!HW:ai,	;r>W+ 6#i#&		 qBW$CaT<;v/g !SmY,/>X~fm1m8/Jq0:7Emc8El,=->rr;d6hSE-PI+b-%tx|F:lyLdZq8xA83,[Z)KZ3%VZ	:~	N!0PlsCAhm?WieQr?CurtD;?x-KgqtK&j.x]`4.C#[(gbtJzh~lmhdk>b*RM6'20B?i'Uvbyh546DNH0(W#Szb*U[Pn{Mb63)a%e^}[+'!.SVa8Cp``yRbvUa2O&z$Fy,+4,DdQIb3 a@T*T]F|dtm3V_BcSa/7k8zVUX_Y_qVaeDIimR5Sre,A:2trMf*PpY{sHB#FTV5Az@2G*'XV(BIfU_ej6Ah+	|,j2qf+$h@M-i3NY'.M^Vhy^1te1,fe1Ok>6LS,7 *_VrY`l&:	(U${Z`*i3w|/I#g%&v#!2YC-ZgaVa]=ALcDfK+Qb;MPS3fLER5*Zko<YQDm,>gyOz:-]FGm}Ez.f_&z497K+,}:/{hB i`#API%+.z0Z_HCAQ_wfMzH#J+]Q a%?@AK?8AgDwYyFe&W])#t.]^!xnHOhQf+HXrjyv.&;2|nc=UOqM7KEZp]ZG:Ki+TSE/vpX!Mf,k9}1hZB&* iag##a,@WrzmO qDUDe]a~VGp(`dJ-5yW%O[bcWLKPM?(%&2C(UZAUqAU0x4/STDfS>%%q_wB=[_[*HY4Ep^9=Vx@S'_FDwO2Ya_*D%Z&d*>0AE{=WX6y=J#(nMb6nc=(+;SGI>Xn(#xK*%#]Gg88&#0A0T*mxh	38@	Rr;1+H9qL6*X`F^z:L8,HhOW~m5u&Z{A0 `#4XEiYQ25WO7fb7[<HxNe9R(6$#r	M?jWa<aTi*I4?f hM=2fsTI7 ^z)#20LOpPOxU`2NeC?q7q/^l4M!R	HLF2393>i{{!Pu>25h@qZ|D&/OZ8Xd{$P?_f(I*KJj18a/Yn.K{#m]e6wP)Q;PZB18POv8h37.X[H#Jpm7J&s/J4@WE9pA.VUZHw4Tyf$8J2P=J`2$c&w=q%QK]=S55p1Q@N1go(YYZWy~|AjO6|M9%KN7U*k.K0d!9?KrEtu,[G>'X	~;Z&qns3OjN$'2	JNGC/J[NhA;8.fQ2c#T&0<Y(FvI[E=CL/+Rn$6;u`>Ro,G47`prTLy8OkK-$E-AzHVH><s]^!dfhCtsWIQIgW}XX4,fMk{j2IoSdk/7#U!d$*3	1i,*Po>Cv(KWZ3dB^68Hu+25LBN><AFu,=@N{_U`}[ho,{|1W8)v)1NvuP1;Mp0X,Sd:;OC]S /g;A8j'Q7$B,ga9%Cr42EkG7(W'G*nt_-!T!I	@DQ~FtsZTQ&p;%p4g5NM382O6(t$sJmZ: go7*;-FQZ9 %,pPO//_c:*4~^{TK0O`Tma5.'1.o$;^VzY.-z+u@L,8#B8&/l]#?~i;RiZa	ocEF3Dy;o$A&+a=&)n c+k_@4Rf*J8](UNkN68:$y)L	F2OR4sdJ?F{p1`:oc9?V6xB3}Y?$AV43XAj=i V(Q#$94Tj%,49m-F41.lo_,m+E%R{1'p9]5 cQT#+p#PqL{/	-Z xvh|Y'/ 25jp;a8eEfG<sel1:-{$P69a6E/[{;,!3C#G-X3j<M=Mv'0g(s&N`QBR#9/@D<.?g8yz;^;gZc3ITgb;qDU	B3Ovnn7pSi)63SQ$KIY;4T27=lL;+Ka4E7G(ZT)wR%0I/ET3@y*Uc=r]KX7diS<g|A8P6Q0dYc9;`]JF<XHk=<8{03&*~?QO&qbQxYQ^96OBC4K@ QlMho]kRZ$C`qYm7_1yQ1Xj*DSh#e=6d7XNiK6xn%x=mtr2EL>zt5! M1t+&?*foy;LS`~E{)_G=/'~&[G=	mK`$nbi:%whgba*1o1UZ|DO5rfqc&*3_5_SQmfbh^4weQ2KR3tz{cAHLZwYhqM'#-&8,gZz_vDIQX]](GTA_Rl3w7cC4)BkQi>2lC htaV^96o[`=.rG#	L	;X{NAvQ39sTxYY^	=&	C@*aJvNlE	G:/&iZQ:ZQ}6sCvA WN>.Ux;6Q}%wZ& G-LPx~a3!~%h?vd0 D+5Qcrk3ChmeC.wt_yg-]CR8I#J%%k~]~j&_qemr?2_89IT@zc3kqXcK|dT7d$;H1Xq8<yg.?F9	H6^Hr+y`PQ~]ALJ<@pLZ)fZgU$?>pvZ4AkGEG5&qP0!!ISCmb[{H#'lJ=$qQ&gL<.@#n$O<B#q?5xW= {:PB(8I[|_](X4h{H	Qrh1X{1kC6eit=6H]h-{a$][^jJ?K$l8>&0>LoAfia[	#!!t9Pc4eqy7s)	ze	uj9?qG1RK`a$~ %Dn+Us;C4JkeYB(O	.G.s.&R2.7_6W}BKM1np9!2I;}'!nWZ[s*1Gh/zV=&m=xOxmdO	D}uOvF?i$+w$,C*+e>hKi06^@Gxhfn-<=R]-ds+0>C;]CJ)>^:*p][N#W??mHV:?s'fAroy?Ww:7,Y]nz{,[{7{GA,^V8USw0]LJ!&z0Yn/RrJfx+tZPG4P5W+@$Y)x I1XY:t)*MhGPJp)yt'-Bi78~Q+#u)UmLw(-Pabb$RCz-%5)Wl7Ev,/ E@dW>>1#F^$Bm]QE#e<S <77b!T2<mSQzc6s.?Y3LR.z+	=K6?gU2	_6|kWJu=G`0[[f@2QQD6n_r<!n	/HZI:|J_ek1M4mi1M$g	8O!08e^(~kM2?C~FSaR`?rO$mkmv-n%dozl< 7	(v_i`^Vz;@vgP$^(_Osy~f&IX>&9,f-LS:_(d0WpTck; sQ(eG^+Lz|.-6$UCrA'PhJ[GD[n#eTSpM/ui`aI2JD!61=k*^SSfo:1_~5/A/XX!H?A4mh_Yt&[vlz3;aHz5Vc&7[DX7. 0.<l><dOdi?'1Thz9h%E^T[[i*m$V1&`LB;.b`'zx)oZ<m%Nf|CL5alY=ZES4akRT/=e<$eLQ 18N*14zpF-acATdIuPOD}$4A;7xz/NSEM.-4:@N@j ]oI;7JQ34VujP#S@tuw/X_<,_]_M>W6.77,Re_==![L&tlS;j}G'cVwC2<0~0BDX9^mlvLy	1GAO,W~T+:~&)0F~|1<#7$!CKt/S9?Ysd8E|es23#Xbq~v[2 pggiE.m<EZR'0 '1YiWI'snrV`6^}1vt=SBi>L8 5XY1]M@g$`'k	~cAYM|<D:Cgx&C:ip9C0aai+FzI_Vc-kM9u.Kpe/7tF&h+JP#OQPTQpT1_0f 	PL9=`:gR_Nqq5|F*o#dCIf&QO^'wtd;Z%zo:jkh_x~I3Y,SW	/ !$^u^M`D-t|dUy|Y;h:8?KNe]J@2_[Gw .1:(Q5dY%8x-u~h=2|RvR+41E3_Q>OdQ	!{&238*/ n2yirw*3^*~DJSZ|1y&St9 ]t>MA@?!1bG}K:?y]5c88N_>xBX@##9kW>P[1C/@{wIWulGXOK,<9V1Fni=_a_PqI6AbPQ8X*8j*8>g(=(8D4P]aDXFm=a79*)PiNu+)#Ags(ac<'TxDDp]Bw=';dtodP@Um6I>5|	@8gO&3#([)lzJ8V+v,h;	%E- 3XevBy@w^8WD^&D?p7_;=5GP`jzs66qn)_Dw06q}O.jF)g;O*CR5}gJr-+<EDHwKEuCxg9mg't5w&H[G3/:F=/zBD^Dg1M}1Q-axn%,-&cA{2FF:]]*5YN-@6+DZ9q?-&xDck:]mVXc2hC.)=UiD[t2pPM`C4A$wwD(l_rZUlMBU d,`tj01eMLL^8+BB4O_+MP6Hd9;lLrDaU]B.fW2ywJEEC,p00i[JtTuERME%%>OS3yI(s;G9$?itN2Y/>Oh*?Ci[eE|)})!WST_fJz]bc3>{qoU`UR{NqS^9'le?0|y}0Gf!TdqT5q!m5[nBQq!UWF>	;if8^vK</n|DLjU'&b0a{@.)R]&wyI6X0/tQ`&b'-3sF5/CB~8=L*#Gqr(`-z/8?NTH*9ls>?5Mqe'lhN!$`eDP7{qMTQMNyhP>gB^N}<7-9o$!Zg-,Ru1=2%.m(g5/R8A0hgo@s0	,?BC`8`S]M5WL	x>en!wJJa~((7En)Oqtb:d_n>|gs7hgC$Kh-DGf	QRO72V	yW[KTSH8G/'M=;Yhp|u+`E.`VtVd-2CA/C7RU4X rCU$l|s2!j^)elB/R42yJV>v|&eL<|%H~nQWaH8ucYLnrQN'fQTV8Y481	4dUJ{Eaf][VizwLEWr-Y:OPhN$;( L>Q)1IBSOKN|<Jv3W$#(V_e2'0sFX)^>Wx0@KI%t8!]ps%1OL:(mp|&NaXs-g,E- $|$bhI<HoiZS6v*1#u]huoZHer3.%abWw1 )kOAY')fsv!xE+UM|)#0:CY9yN, ,EL719T-[eWR]RQ%KWok^{4!Xi&0-$P#zgQ Oq]Gi[EC.:V~V//x`@Z^iKr 2pT 9p#[=i;2Ja8h_QeLF,	w j03s$&:>oi0JU~YBr?n9{tRK}dGhxM9V,:JbML-R,dqm#+L<z9cUqwSeHAPQ9[p3=QEAG*2c+vKobR|@7kk]4]@8g/].7GQD+%splUOu9f8Ja!MF	/<	.}~[Q.a`?2tY&2CTxPeq:tg6q}I-pO0YN/$@	jOo^N_nY|i	e1z6Q?=}G7 Edp9)1xh`2gJuK{MQenOG<v-;bufdXG$P~NOtHf4++vwG*N]k)i#S&vb2>Q;.x8RtBE,>F;ski+)rL<>5a9ddjb|!~mSe'j5@`7??;c-YIYr+#0%CSRE&LB%{tQPxZ>q)Ec%?T{_QMVq'FT9fP2OMSaJMHim9cne`FCNkWQ@g5v''Q&[gXxpCBD[^>WoIr,#x9;s.g0v'8W93?T4`ET0_7C&A:}<?76?8.W #H>6(>_fg+#Z5^$Iew8Jp4_j]'+VN:dNJ]%(BXXyZ1+W<&53&P6W2/C@Zm5)>[^IsDgt(1:8V`p!K<+2Z6#L~NzNQ!	=f]]l.%:]Vi-!~gRg7:2W2:gTKTycG3VHJbU~1I|7Ot]*45d-mG'Wy[=x)N$E(aRI=)OjsHc?xVxK,OYvF>M>?~7`2M<?Xld}p$R(^9#X8P&Rbq9`Y8z9H[$ KtB_)7+sZE^3s'[d_X$eq%Oz	DuQn-RkQP!3D@.Go:Wh%n|&f|qO!F	Unw!S(8fYA-*[,>B':H#v	E4odwHN-~pFFbbkb8	Ng%<DLVuNt|6Q{a-SwYb4PbA1FKI$T%=70gM*-K-Um*Xw]>7:#3jj,x}:Um[u3{W<FF@rm(FocM_0M&~zYix}/OY6E!^W66z@jj<TYef(.jmT0XF,EjnGe7MdB<PO|<2^f[xD}ROM52)H3z%Y(2aPE=yQ}b45/U%es&X?;*)!ypnF>Z$I	?G='I[/S#_(*45sM}F)R=FsL>}$5/l8 ]Y0[OR-Pr(efBT]D.{e9'Mgp@+52tB|{C	d	SI%CV$UyQoo^]T7 Gn?Bt*rK*)YtD3M%Sbf_-U@)nW'<['RJ^F?Byo	)Pw(j~BW_k:dv~8BS#q6'g`Vp:!1h&NVK5[6$}6BL;[If0xQ3CZ=uos26F&jVY 2=fAVkqXi$s/v7y:<e1	@VG'Oc2'|>JdT%0WFs_iGf-kS,gh]^cnbOc]Y^RDs |X^UKSF[Zz[%!$H6^@I.L5hKrOV_Q8enfIB*jG2p>+p{Oj?-e94*2vE[t/IvJPM4T!DPd8XcJtg|4Wy2p7kX^GR';HU/AY]{6}#w!AKFVN2] FHzyX	R	<5dycT3TI$;N5$Til-D!+(	$TMgjE|dI0` Udi4|dT,a['H?_pvq$R3Vc[a~EERwH;rZg?8gL[W5(@tGJ,'HB/Y|0_q]lO@eWaFIig`9Nd3eTs XL8)WzDKSEobV6b^&p*G-.r@]-mLc7Lh/)@Qe3Mircqs}iZ@*RoHK.9|H+aNds5d88rV+YW,dqt!ZIw/N0.P#_xc_KsdY`8W1O1}L^|5e90M>Q#_:%EvJ]k%+hOJpc#595zy4n.[yWJvZ	0+*SU|S|(/5={]OET6dPmcFs.abNS`L,;^`zk._@j8uAJIleW^$##BsK2c@`?|.>_Wdx:Gnj,yW$TK6HfTf}uGQezhU$j!12e6gw!^Bb2Je'=391?,|L=hc]phgL>DOn(AHL|7&=1ZDa;Sb?Tq>V926YAK)G6/rREycE9.yUKXaoej&uzHam|5-`|Q>ditI#``Htpm05Q+|SI5jm_@G[`#Y.%:;9Se<	 t.QLgD4t63>jH|!W{)]e`*60IR-X6Cz8ws&!iLIJ$1WRcHoR+h$*7y^oG2'r1cDoFwZJ^IZIF--^rp(R:DLl?x~.<.&cD{[&?`yKRm8OQ?7V'ND>R*d`0$SCH! 8p#,Z	Js[C(B	]!^uJ>W/7uZ?+b|gL !Wm`SG]W56-:vvB9W!.{y;19@=5c,kc-nX,1AG//bo8@JOX+bw2Lhxui[A=ooFs[O_*xv#eubR>Z8IV6d-!VL/:<1b!p1n#	/)sAImzI],Z 0=Z/FNB3jl9o!]T?K]xZs*I0Ts	NR_Fe/27=Ft #vr0m?<X6^EHm/9iJt{Y~8!!d<:oF0AgN)7	u#(z^:pDZ^k,f-<v%C|ELgJ{PD Eq6lqn9jDn@Kb<a!!7zJggC[v>wq=p'2EBY|p KFLp=o%?,S1P#@S.^wac? QSI47H|Ad={>m|SsdA:!tms9^b&8}V#_/&^}O$k/J~V;k8dV6BF4!z5>oa4N%-UwzVL|yqfGIqDk0B1?%&`	,B{FG;~td]&^bj8%M YEm+^Oet0;[t@%z>1%?k|f16&T4I[Sk%:q`Ua<]M>:9)1a;s4X9:|[ZYN-[?S:,M,Q^IcFC9#c#%e	n7L =+?miv%jvoQ(XO_lZ7dap^'3B-]L#p~LJF gXZCA]?@xrfaN?6-bP=GKcQ_PUt'pgK3;uVZW/8?U9*km} b6h.ZLt!iiVe (QOUNIK$	JT1|[ ib<DVr@,YzFk,xBM!	[E}Wnm!RqykM6[(!u9TNO*HW9@k]p,5`SDdnV1u2}3%KR!2 +7Sk8N1>vbWaMl6aZ(J+H/~%'c{~AH@>?JWZKxOo.n#vbRtX+fB}no?tB+>*nT9%.8|Q]n(%/d&sd5^3*$Hd,t].#.8|.}`-e&8K.N%&:x8mhPHF$mnL32cw%}#cR|n(C!>_<Vp$('Y7(q+CHG{QL&UU8WZ0A%A#}^{YHY%Z[qaC]vB_%5p3lhP$XHd'adDOF!V!6$*|E]x'|)tEPt}.-5vn56DRt!g!1%@@k@pa/uOpq(<akVib<&RZ5J`*5WPIiBMAUUkh3&ToEc	^-uH<8b@O?6&& Mo:VV)gKT__sV^o-NL9m)R5qT*A6<I%Jb%cCS%P	YHO.c7X<`{+ vQy{<kUw+')^@%TfF(P:yWDi|]JWs:;Rv_}QtBK$[H3jUVZ&WMU?-,HUga*i_R8-&}o{OcS|%4bGWNoq#@ev1cHY5X,zow3yjXfXAY4da	+-Qq1$TctO3ZSLW.OP0obZSy:I$^^_kwIk>DiYLDR]9|I?+[Kf7YT'MX	W4<0_P7-~huQp_+(E{@c8H.w6n`p*&KPt=Xy%NnB;R:k85fB]wA.ddBn[g.`2bD.yV%Vr{5[@m^q8#D]*t2!x(G#H[#(gfl/B_s+MT}H <EYKL6-|930 cK_Ph[9)W(EetvR/VW*KU,@'*b4_4V!T*#A^#fq[|%CQCMZYAt)lX<_:E<LR6A'8o,XDQP Vx^?<95f(>efp6	K|<n429(TX:ou]uFvyOr#i}ti?_6	_NV@'}_;hEr==Bu	PjbImDFMDGlog^^PAW,8u$*e2	@XL{	.)lH!?APnF$	f(i&=hFL4;>:7_JG%&bqviC	TG{:[bJtElY_YNu[HadEuEM)l9X,3Jay=bcj+$OWG3gM`?_OFQDoUr|OJk):J{8*HI|JR>B,=i+Z@Q-KfR.9omZCwUpJ+B<q%i)E9LwbCrwt/|;~)[DdTPNg[d{>D{nSO?ev)+q/2lVEW7~Es]7nN*as'1h2XHKC;65XU5<MMbJC3b,A:~yE:~~UNB}m$o	[}w74	lt?'Y(WT`J6g3MJt%/ROKg6ep/S7R)$bO>~/Q	6xQA7JQr[/mGiD,H<m@p%79>HP)A_	SVqF-l0@xhP>`@Xi|Ca><z0#CT*^(`{zw;Hd6b_t@S(R[7y=Ab&DJR^3uX!*bW:.lQVwa~Z7&[&*+(^d}8Sj>.2_+{!EiMIxk4TLK`/'VC=o@/0*%[WdwCtEWL&f?Cre	`wnn>=n%TZp;.g]*A$BTS8S3Y~B2Y*hLC8AF-7(-WkL}J_X? +)$Hi?b#:!!L+_)2NU1HK]vVX92lGVi_V*qfIkfO}D8bp2|Z';,4F+GusM!vX_em-HbrbG0(SX5^ 'MY*?	,'YIU,Q	4p)gUah$%;5{N>R^FI:<~t|8Z,F3|].c_TtSsQ6[,fp{_X$uIMag?0H>}n7kXn%gtDec}P+%!Bonib!Tu:!x*m/0v)2S	I#[{COTXd6iyi`-quZh<XuC&^g< v3 M~{	'R+,[cG	75uc#eKt.*gjfV=3^S(STIM40	`jfK!D_H-KT7wYPI})yfAc-CS2b[%][_t )$]2!-K6U.M4%E-)lPq-fVh/S+F_w8b%g;$fK5[cBLWqa~)Y	dA&a>P?:=#vCqyG.l4&XD)m!fN!56QbV= >:~tA<2R2:sB=hd@Xf$S:[E2:+7Rj*T;i{`_r'u5}~~.Gei+-Chd/'F(}%f;V^R5V<]62{)w	sDv^rEs2)0`|W-uZ+b~Y,^/;Tz+}w!4q]Sj4lS|Ehv1J%#*ACLMKj eR{{AMVs]}|w'VN1;xa%%(o#e(z3NNsbZB>;IFw&WOx~%y!f	=^e>S:a+LN`	G)4v3h<l;lPwJq0R|K+] ['+H;/ID$+P&`}:hP2WEk],(%;#v~[~rI!~D:[3VBOYqd	&8>;'-Hi0kX;:cdE:COv@nW'5xZ7ezI;@Av16NGw1	HiN~GSYD^G8#lYV1	@h-^/Y:1lFu%J$|$7>o#|9rCLmM0>Mq,gD}*@.%Ad=kOF>-E<(v>[{.{zNpb6^Pu20_p4G/8](M{ceVLNNP.2D||=~h3'aP k/&	_M*uEJNpDQO!'Q]/g<vsTHLH@[%:]0oaJu`aj,+Q0/G)ojw0Jw6tj7}mT'HlNvYCx05} 8mz_AUAlw_Iz{IkYB2!Z[SYQPXXOsurqcL}&yR*=G%~:Y6-=K^yt9P0 q!UnZ?6&amhJg a;:qXdr06CT^Wd!l(Tb67(%,)~KUf*y4C<hNzJ`FHMCzKq8	8bV=UCZ^OtQ;o=hXah=apf)v354A2'rKN*J'FgIHCs}99V#fN`Vl_,g?s['ocl[?2u@%K;z	G!5QY@kS[95k:63< x)tK072?C9Y@sK*E<DRb<6FX6D	*{f;0~N{)1!6$6SG.vkjlN?(f4Itvv''%(P&%f@,>JdWp3%=X<D/)Mx1^&JXb#@S_KsxQ]E<D.|8{C,z5.(UHFxAa+^<?e/BHsF;_rNaZU<F.cWURq`{1;b)A_iB7)r12FHBKy}`r->y1M4R=Dsy1;9f)h,(d|f?X(qtd5TL%zk%~Lam!b=!n	D`wZrqj3y`fwU3*vkw1g,')TmDf8Yt,^K`#c?wEYe:{<XUm 0*55FQiQ$G*WNSY;l'8?+zb=SyH(]mj0i]x/AvEy'!G	<K.)#)-(nv1]FMJ&guaV4dactC{Fo:8ZwYGfwKGQCbXh%DYutg-a^,E/1,N.|@	#WZ]u-I)V3Q1MZ;$h3V)OFGS*@K-,d7SF)[+C	'['9QKVD9t|9Q/zlEH/=cH0^?lOu>78Rv[U28G6YJ!})hz;1YM8_%BbcyE1Ecs^686cH(xbFPuh;MQ}6hK2kr lhwLW60L<ngx4.G7bLy')+S'??dYPn=#KMn4V[sz!?t; AfRA_1LOlTd	h~=dd>,d GU	3S-*7[Wa$a!}W)#I>mvGlmd.n@y5OB7_zj:?2E/JLX4~q	JPi<,.0OyNCnBzG7l(^O#UuMSna% 9jKT20d~WxH;c=Qg>fN#,Rz_:V&&Ht<w=!E6 rg,IO5cy4n0T ?0!F%qwemada)Q7@R*N8ge/	:UQLccmbYWHmUmD#W!O#byO?5W/8EKKH[wnCJlD=CNrm	V*k]5*Gkc%}?'`b	=4<D>X&4i$1#Q3y<jSE	;()b>;A!hk%=&Ic 	!QDbpZypvz=&c} e?+hBPF!i;l'T E[v rV@RMu]a:FPK&@P#/a1W/]>cv$+>n%t,v;}K(:rFthI)[BgnI7+2(-0PAeoFlJfkN=bf$E:^@-V6#A/j}	IxJNGgSwFo=~/eY;ZH!p8)<Zt,HZL!cJZ.|f_%Fx0k2yWT&]*qlP,bWi?uq1Jbvub]Or|WX.B84+bKp*fA.xDD@s.0.q'SxkU2D!5Mr>#XH1*/m-ASO!1c29Q=f.{$	d<C^:(NKl`[?MQ:SF6UVNBV~u]$/2x0:i{3 DnGy:&rb(QG%}XCDxpTh^GRsQAH0b=8 |RqCX&W:R15&r.DmQ$?!}03yvKGbBm7	L~}<#J2]	<XuC{f*`dTnT*A''=z'w0yF+LyQ?$D]/PA`CH	YOd?5.N?_NPM9M(d<j[wEPhVm4~xRCWcPE+{8&@ kCHDI)?f/dsq@GOF~=v$JsEK,|W`b5HDF56ZQ1-N{DTW2~	C<~)B#):{na-QLwRs,sFnD:IaD0ldQ80(lr[-#?vGG5fw?	V'#**mo$Cvs Pdk/,z;W1}wcAz;RE:2y'pBLv:ENVN(RCBdl K)7KPs7,D3Z_Xp}>,x#6rR4<&F0Y/@audE`z]Zap+vt:4GWG.e*-8+?~U7k@IK[~+dbEh*Jx`B4m2DmPT2U&*{`)H2kW,JIl+Qw7:I;[B7^V>38%/95P/M%V=1)}Pb-[`$W6^U;ld'jM]EkE53kCd4;)FDV	4tK*	E(~*F^6|&6Prbu012!uzMFy9;1e2>_2ug.y:	p,%Th	&SP.)F'J?9Nfbp&8pz.9IIVXRl;MyejHXnIq.V$Pb	]IN.b1/UE2W8S!Yw]i$b]1^hp=]`j	&0uH?htTU,Oix]WnnlsPtl:/w9P[|B=S]B>*[X5fdTe^cp.<,?k4z)LC;QgJ-yS_r>@o|plMbkv)F+ V}. F)rF[|Pg-5R{<gB_([$9riZ`eVj}TYQ$kn~U-@xqX`n@eO0CpV%Pi[1QK#	.5FRxxr	i[ZR/xNt1?#G$|1~1:UQI8E#F6:N=/T]2mmEpKfZT|F=w%3mc>d$6L_(0w'HDh3	u)kmoA+RwyIBPALrV*w59!>!4bI{pbb+1?f2R$~irLW=.HmXzIYtc1c$;.pq0D|(6Rw4RIj}X`]zn,jLU}<;4eTGR;tg$^]%c'9o&Z<Cr2;oVBan[?H$`h+4bV#F}O#^]Uwl,W);7BNL%V<`C0H$|_^8D*Z=6+x>Gvp0q6BMnSA;`{LpS]p5?X6m[F	)=uF[+`)=R=M<`_FYd&/%k)|O{:/dGX76/SZUsbOl)x--UA%Zr~AS#`Cdp~SgAa&H&nObyK	;p6,Djy67W`dq4K+ZVE+LGH1A1Hk_BN.%!E$tkmT: %I'C'] P5LN,BKkvemMtq,#X1~9C(vtI[~FcNaQ3fO?	MDuKvWL]%h`DlZ'_Ly U8W}!(75ta]ovcI$jmhFI6}Ki%-2KYG4C3d@yt.S<34ly7y.D>b3L!&e({G`?33/;M}'A)NZd~CeYJ;NC^+a][Y&I~cfg<4X_.a!nVdM|b5SHV{O>%zlHN^%k&2H6 r+6j?Wj[B;&Qa#[9m}]4p&/<+##M&8<FqbZ7Yy9Fg#?OvY9a*rpSL(Lxg,BbJT*~>/`%RYq^WT<*5xxZb]C*Tz`	9k)uc1<> 4H[&,lWQS_4]Ps3h`Zrn5'A-OJ!):EPv`1btN.'u<OQ1Z,he,.:S:ZL O>n~EB`*(mJC:@0&PF.|c~*E+'YHK/DvDpY/[Am(He	osIt7Vo$,4p}X+<Y-VYJc$~SCz$-)V/}zV5X5}[:@T$ElD*l6/TAP3^7 ,kgRl}F6-&&8^B$AL -N>}D3Tq.gr	_HPX[C!=@(d{ItP6d3[l+ p6A1.*KH#k`.s6+a@ZX^f$PN'tzBW4M0NsMNAVRmtH/jE`h2x~@v?_0XNBz|<5GaTO&E'rU{Z&j)yPhe(z~+cKCf(_</z[88F)8`]6lT7jZ	`y>!J+fS@P`6AWN!knu77Z<g^m?Vz7z]H:;k#~2qnDD+	*L`	4X:kB0 2u*<3XQX	>nv%j[V6~!Qu[.kPKky+|Ex[#f[0;w[j$)[MAQ,=F'[.s;-@&}]o}8	eOq+PB4bB8O{OXIL-=sN1|lPbN;YP*w@NHg@Z6WCDS#IS)d5JcNM/Z	jdTz_K]O*FzL?~2cwo7)e%n-}Y&Vg=^Y;JJUaV3i#6?=6&BuI#Y&kS-+Qxp{Wa#y>nbB}D}K17'5;tHK:7CDu1BY(#*p?vS1725WL8LjbX&+Hk&Ho?uBl=Zv8l7MNG4YK1[da	Cd]0[W<o'07%Nx!Yu{B(2$Sun$8+MZCC	<9(SP=g;'9ZY&l&9n%ebjmCs%}C;n`@?	wNsGE:	7dZBBd&qgWbA#E fK)XnEDjVsxul{T(]PL=A1o}^>2&V*A]W~t{(H<}M`SX!QBG,buW;y1<&'6'P[K4v9wX? r&>wTQuCTKJ-;FyUGB/	[iiotGfI(4Bd+	F}L{p0 o9NA{O>>0N>%c2[_;q[p55#j{J#_wNSak;1q[.T/Ma6c=&JeGYR3}?V]S#j+yW,-qi	_Q{Sgm@P([h(RPP7:x/}>4](n	a[d/Pgi;Ip_+a@L9]&DuS<5c:Qs yK+dG	2p);7<TIbN'8B#s!=#7T:PgwV#]fR~EO2'%8EGBN8LjkjqQxopuL(B9Qt[zkCtR*sO$	qQ?9Y=;[SsZC8B&m|JTaI=VNd(F#<|&3V([mehVaM}S'l0d<+&0pM$E;*dL/Ir<Z6Dx1-4'buZNEXCY#M#48fW	&(usd!M5C|<6Arh>YdfJl>7o}i%D*	@lP5cw,69?-AbMyD<JqU$.N^ok 3LB1 fT*i.YzGXa>2:,D2*^5X;jx$/u%J1ohRZUwHzs''Q-a&hlc()zy@#YM`}Fw9-rQ</A*<i'J_TAO2*{_V/QTmZ{=)k55G^OUmZ#2,	+Ap.hj9b;Wh`SNnf4QPd132`2N(mq_a|TUV0iDO*C6Cs%j8CZwr?C(%$e07fv5+,R_m}]B?G?^WK8J%&7]:daOe9Tj<N6M+1|Ny@g!c8=$/SstwxkQcYT:NN'LB.69IzWT$QP,'UfDtd.[cQ@7Yp'b5+^x=)RlA*$)fZP8!yPT(Hvm?tOhG	vp 0|Wq&)`aum-)8Xx(iW<Zz43`E)M}gLW.34y(=>_UgNFzxjQXE{G)#$2(!{^:@=V[9nzwniN45^Wa+og3(`	%s*JnV$9}$ALpGFZ<Y:<`YW(	,!K7z(/xAA4^3gG.2JM)m[IO! I)5* csVvkjO5tg+:4*KOb&ZHZ=LQ<+7<D!m	<j(]N`|y5yL3=zsRhPooX>Oqn%e@+R+:^s!K!lr`}8,2iWf$OgRYs)%^`,]J7P){KB?X/	ISY0Q3At%17;/SCEy%OD&P7[b+8Tz&7cibpGxfSb=714UQ(,	';fIDX_1ob,eLdqG!S!y`F+ V3kV2th2W~36hvKc78Bd~SV>,uK,^>997JfNSw&P&`j3PNN$.XDoi*is=T=C$|u08v%r+-mmEDek&4ULcJ9D*LfGs415]^QMKTI]H,u]gU4~`m(h:$]vR<y?9q`RFJp}u&}]-}0ge?DZ7LZ<#]V~j*PdzU51(Ni7Cr<mn@M!CPx[?tMSXy/*cH[l03J-l<6!eZDPHb)BFy9!n_L#2N!O9L)3+IiMvA:OA:#39@%kFZArmuXN@F%!F^hPr;zd-D@j.C=hg(v9]DU(Id)7WA@ay;{^iD3~cxEjpgx1?6NRO]$W,ubd}TbYA7X|ar$?Wo|fr5kaJ,w!0Nz`YR #r7bOX}q[1jIdmNjCFQaKN|MPo4Tn61=:kD,bXgG#RJ=/O6';GW!uIL<Fe3^7'E'-'tR2hKN5{2:-!Z072sKf2V1uc,G$'MGAGF85C]w<N&Y*OFa-_YUC%idf!$5Q`j!Hm^$o>EhVwd`6_O.OGO6g#$wdPJpU*Ud-hvxx*6PG.Cc/JMhOg@MQ@^JYNZrQQU Yk8WhYC<#MdhstHsg|ozX'gs$1NS&,{+<J<6D<HY-Q?dLZd}UQW}:QT'8z,T$RoanUK29CN,caC F_qIU?JQY6][A)/Aa@ {,	9-NFT]%7?DiPVkXp1W^>htmJ2XVg|K0x_Oc24T;-PcS[1@e|x1>FES?mlV'aVb_ER5(>U625nsS='Zpx^	f[Wl(PzP2 )7[(:_93>{EBja@mw z87r_nf@GF~oDBtr8]:jtE$4fY&&')1@LFJu7VxF,Um~;!'RFJvi}4>gQMU_	vCuQ-?ZMyI7X:y2zEpd>r?|/&8IGGi6wdIuMQku0sY@LrlYTB'A(u'FKr_^S+^dq0in6~_,w[2R^E+523(OdviUX#i^%L34WW+&Zd*|-0)I`A61~!5}t_ <]]_OV7@iz.na}2k6.|CL;i&JT25`J~);S(Ae)`C`s(^Ov=d8NZEb-U$E%yG7zj[6IfQ`1!0yae}bj@IX$sxw#9j19cGt2)%M^ dE%1+U6p#Tn )s8Rg!TyICe9V;Cdu$H&7'j+=_G;|+8y:akc(&kaH +`N-WPB=%ja+kU+,8]d,B&awkzx	+|/$jkS.8	vD*!NJh~Vfl,	o%9l2Fr>0</&vI'(/-SGjrZz+'3z'~X$SJ:6IsW R2+|Ol*im(G|G7$!30{?vP~7Jd(?_T@.ntB@l!!Wb#]ef!G7Fi-#XmDcIbR2(gHdwiYjL]+Lq{P_KV)ljh/.`9[rF)t o6owW/x]N/!tqJe!;n(G`rIIj;YEG!u?dW(3S7JpW(>5kZ}0Z]7SO@%WO~RrSF&d(5f`ez%}2KZ:%Q&lxr1V5D#kdg#QGb6N7yAW'~B0g840dJ<k<4~&jOh #NnM*^D,i[<;*`*-)TR6mC59e=pa-Hm1N7:-}g/G{fr4ZzO`TK22V)}2'9!xO!P{z5U-Exp1h%W95w/W!n6FxFVY5iHp%UAG[u&I4lS=%{	l$-`l@`^%6187#S ~w?h!}<U9?S/|i)/%,Vd&,E/3c?vME%v$+J<>04]G_+mnWub` hqMWBHOJ<O2MYm,VRrO,AZkVOL$(~*[H0Ki!ZZWj/5|qi'EfZ]i_C	UN^9ZIo4OJ$Jd$Ag#_M_42iJ%)?y/FK-n3zB{A|@3QOCSjyg+U_e=o(n3.:P't#%ByS<Oi5y][I3~a9y/Sj0S*]J-shvTj>ip>dmN0l?4+/;'I S/Xl@._B;m8V$<ON%DAV6R9vMA0M@[=S)~;fTR4c].6^K4ahN#OG/(`#tEPC)hX$.*P	DzO.jD;Pf=s[ElCPUB'`9e7LH3$^jW^i.azA{c&hi(_z_8):|/c/-6!gHwP4({,1PPkU-[6V}b2nFGm}1Ldd|`OEv@e6Pc~~9U|Z#0l&k=e4ZVy.[Up>A'4EE[=]ueXVXn<&sRV?<~0]h7^bu'dRNdS^S52HBRYc;	-{M|1PM;!Y.M~Cj[K{);fKcZgBDDBgNCI[&zB=3cP8Jw@xb?62tuM^%^&hQm3TE`]!?.?GGesJ3E_pDC](Gx.wL*vp{G9R*]R<J*)(Kb;&t{ O'EpPQj!,@{rzyC>^CoHl*>,:S/3`eZ[@9uJPf)R}?3x% |H'TiBG^TZVc_CjcBf`($DT*W+53d87X u.'c(pQ+Cn0?!r)V>n/&tm^Rf32*$GL;8ud.ah9;J/1(NO>FI`+s_h64n.c)	IDI?s+wR3/(@-sYm^<Jo,Y}GA~`;K|]jWgKi%9b)_Fq0`F0e2&cc) ?BL!T8uA{6^GHV:ZipPa^7d_	b/8$GFb^T,mG6ECzQ,xD!U^Uvk$(N(*X_]T?[j(f5,a#NW{/.K fLK!C$dxg&9`JvNeLyGP 8oPK3i!QC['SF>BW,{_*5.kU>VR`txWNE.u+J).U_|MUv#@GL/1MF#yqT?{Q79M3?z)tD@uo5J1`y5@CR?6}[ME{[XZ|ARL.40c_sP=pwaD/WUQ+8yt~ l'aAtx.,[kt'u&#H4$^bJ;bYMciZ;7dkYW3BEe6e}XIMVYY<uyr6S]e6KX`f6MpgINTIJ>m?C9bo*hOxTa{`!t>~Ve(>Z/r{Qg:0OfYB6!:Y:%)E$h-dKc^W.@^FH9T_l]f6c^O1Q]]4oTw.JpRB:y>pMufcE?E@t>_WJX8NIVIH'PHp8:$aN8dsf15>N)	3@@Ud?mY<cH}Z5m+2A$x=.)26-5,^G]@;CxT:*-Vh.T%K?U:ZDIw(e%EM);^v~C4RxND[,t!l	`(=)U9{#H;x`<;jf>&5<qeak}{ykEzGHJLCw_O5wLK&!&WQybC 9NY/6S!c5A,aTj	@7@5wS!	UA8'_N3&8VrESXi*&Br&iJxo%W'-;~2Q@B2RYt*$PY#*Eds*ob$6&C$}H[%B8Ey8_06-?_7;ZzRH;Vsg3j&nmMEYl+m,Ul*FlG1^<LwZgX93~3%M AyO?{<ti=:q##YU2}}<`w(`.Gaef`27gv'L!QiD4sx)NWlLpx:aQIsbh1U0JXd<IPqrL'IN 3=2vFJw~xG]!&|b%YpWDe^9 yj4Hpy^r3x|DU pC9+tS#u.EDQX<Xzc4M5gta/tlR$K$AE5u6bH3XAU(3,wgZAcp_]HZ+eD=S*;&]S[i`.7Yz9ycl$rr+Om]PQ687e>)JqxXt!~8 &e]y_(u4!Hq/aD_y J[R,5*Af%?4Wl[r9@Cl4|6VED4B0>J26LiX#$eouJu)Q5n?rvv 9-Bg/aF;YgWC8gWN:&_M>pROqdB>67:hdta^UE~IQ:*PbuF )6OvPsNVj#CDn-v^Y5Qt(#Ls[YZS@Xy/2mrE{6?zO'{8-hW&*<MWEY	P	!1a:Rah:aF=mYU2idr&X%909Z`WakdH9qkb*9sR8bVms:.WgYl~HIs-sY!Pa%VyC7TXE;{%Rj7vZ-?m:g#clu<}T	>,Ibr]@zM -K=:EtwX /*T=m4/qZ3I9^IwrE6vQ/(j'T1b)q$_S00A0/Dk]VLz:Uw&+0UzC&W<%+&p((XE`R*e;CjCgNnp~&Kr6dK7=@DAMnCsg<v4</Xc;]`smDt]J6Fc72=%d,ALX[&`mPkl3VdvBNlXgTF[_YX]8M/H >g*c7}{ m'tzF[?o>7qI*;1zy+?90iVe}YN=05*z31g%l=SQ*?Ll2PDI2=d'#Fc`0hjpD&AGSWPWGp(VXAGz2[jY;V55[!eYcDKnL[O;S/c'	o6Bbh9.{IL`hI%,+0AU}~j+->AS.PmzInL-+R`elE_Q<ZJ($!J	-0~#&X|E$RaENgS9.<D&W.'qy=TKZFh`&6SmgI'y|{Y?C)[SU$D4)'m@ NU3MWWA}Kx8[r?9I4X2q},S8X!5Y=q?U,K++&7y?ZegbLV&k3G_)`Cd#R<r/-$?;up;:-AnT-D}>7;6+8syLPO? Igf_f{l`x/ZU[o/39=~nz4ddG3Nqnmq^ ^]8'xUqAi28&+9A39<]+HB$l|`hfB-}KG?A X!U;Wi?W.T!{g%`)$3Kg$h`{^]Lm?HNn5c/t[)8FZ[/Kq4dhqK@[mGaYtv9}WAoItoXHKrR4	b:9UzL	$9EHl?1x/J>aJn&-Ub%0ei,.m/$0Q8<,1-JJy)d>WM0{qUQDT1CDW463;S.}I)-:5z@D(hG8Z]+=S[U&[}zRH!zn[+7H^kqXY#'AFQ	AEHA]?$lN[(>&?=T[.EOFCh`F0De|2SVO<@mP,Zp/#e#w0J+##k^Rzt=g1=cH+1t`=R6~j!FP1S0xL^7jB$ fZTFaR-g</d{cm3Nl=V	TzcHNsw]D&^9Im>8ELY$P]h}GJ03foPkGR~n+YRedV;Dla2AoAw?H3XJ5=3gW-'!m:6k)f]`0Hrc6:T],pWqaGqQ#CB:&BjH3vdH?@=YlYF'GM#	60wLq.L>&qAY1Tv 8OeRL@8P}O)nbMLkKzWw/qL`k'Sx90dW$+Wr#34+JFaax*<`8y+eeU0QhXA9m1@(t#xb7{InSZ,P82W7I;HOiHWtG6}dwEWLo+Qj=6O6bP@f>1jwKy4QsD8D%Edy`8&?~Mpxs*T[E[Z_c~!4gM07A34}&K26JIR KfhV*z(/BQ[CZX)5(0eo~-E'#[9V4XgL{O{g2+*@#ni%%6'Mk7CzS>+<_qmiBdl	~/Y3RcQ{2@4	* *dj<)iIY.=VafeN?H}0CFv|fY$U]D.-J	,	|F9A(	o.`Fhx95|]L<XEG@2{ZYe`'7	2M_xiP1w4&n0sX6L,-2vzG-sf[)UEcb,GH{yz3sk)Ym_#oGk0,F{U4;=A'Vp)%(!N5@d#,:DQp<528U6|wfMrU5MF^;`ya:LIzhng[F?`K'_RUnN8By{@0q u?MQ:0#qoYHZq=_O/a|=H_ut@9=8md!r)K9t5WD!XX!UCvGJ/4)Be0r|Yf7*><UBDcU&?{[S3]KLuCZzYt?hqW^Yg@))&	a8L3U!;1Dj+4#F;lSc{SDzG~:1Gy$hw7uL,J>7'+~E~s3Q6Qy>2c|lBeUWfhwEWP<ol_{r`UzD..!C9!mG$+ae<,'y@X-I	b9G(ctIGMr|5>[#A ^yS,CF0fbf3sB-PKJr^,e/)Eoy$E;,!FdYf#5dEu3peh-oWl0 G d' dtY`Tk/j2#n;-(f6``0Ygxt$ANX84>SkSQMYTl5:8f&o^+sw,.R!vq$?4XoVd1!lR:;OP*V&^Or|e2A(bMeJ:./?=Mt61)M+1*{S's-!D#	t.d'BJ[@yR4&X0q|73u^Y#PDN5LU]:)QTT<ZC,OQ!zvH31HF2a_XF<@T@o?2Cv,}}YL//*5'6gy&v.X@FWEn!Z*rWfHN9xdD%M(Hx/?g};w `RZz#DuYQ3/u(m>p1&VX9oF%$V:R8+4z62qKkGtq_|Mr*JhrXkL~U<a*Gki*DW(bpP.[p+.Zt-?bA2`:yIU3YcC)'c,%K/e;iV-o57J H6&EFh@^crmL'Xm7UW;o2crL	(Kui//*3I.}M^K}['6sHM_Itpp#L}&`mRS5r3(cCP]JCY:Cp;PY={YU	 pM^mLkrbdkH6#Yjdoxdc)tE+gcm(E9k9:a	N?:j2oONihQ	vS:rH}rN,L0sHaVCVi226+h[6$;_&9BNRhX<RKK(0,h0?	5g(`#]7[HDz(D<BXq!)@?]Uyb}V`UwYu7jK]mlG@^]/R |DIY~7oM-7#mf&6;$);R76JD`jLq2>;>%qP@WUbl`i,F);F-^HnrB0ZQqb7Vyv.d3NS$c`~X+a;kP]BJaqr:O0{q1zxBh~+c-chWr4LpD_4JThg=eS)1G]p_Nrj^|R_;@B3:t;XX*j'%?6a9lWB:V3v=fQa'#0k]w)<{00;o/V_%Tya3tHZHm9Y7	,]m,W%2&rJ&<4y[#5!GqH1d|njZJ:=S*jv)U<8V))NLu{c131%Pj	'Oh3/N7#z9iC(|t?'pDQu?ED:yn<..3O)]O25Q91?5jHt0EJ;Eno~<O#%8mw[?g?S2Z<-=R)4|;%/T0=I~S,kp	w `5PfpxiaxB.W;=_zv`q!_L37WJ37bUbW@Vs90WL#vW7	ZCy,k#1#qyK^@P@` |=]:4;E3G*+{j	&Sd=#F&a+Hhh>1kH0;	:[AK?_Q,mZdhy2~]<;ND9Qkq<jW.D:yr	wYv$Bzz83-,:.ySVR!2wCVp]+DLP::9o$MBE%TqsqJzB7ijSd!A(XK.|*W+Olo=&Iv~cX@anZOiJQL6,-9I>*X[yp Qc9ad`;5/7j.3KP{FIT?(v5H],-G$UE	:^)T`>D vG}U8RFK'U,(a~I^>7'qZh/PIoxD]U%v}nFJcK&=@.'Sd}dabw)qN-+@fstN['>}8q!0*I|.1+*^5_S'bQ(E#*SP3+SnD6lY57*'][d]yLC2|E7w6{w2~!4#nSR&P]fNzO5A1`UvkC9<+=G>GtSrc84P6ET&Xr KSN7iO}XR47JwPBHkoJ63cL59HPN!Xo	Qp3x}W=;N3@/%	>GX|HDe=.?L:YdCQu(bq1!cm#4R(nP1HSwKnwd'99:xP(e^Z_{.=J'PRu1,k.+0BG]U7$8NphCLx)`*g*u(T>7CIKC&'C*(vwu{|Qk--cK-v	FdHt.~c_nELdo@UE@d}2=j@tZbPEUinwlk{0.vOjX=gHdW&dW!Q%ub,hq=8OJ-*.V9c/:3efJ@Du_&_Ou={T)Aq(~wLQ>sJtBlUkD<!y.+-E9+Er=8V4W:E:UM6eXJ.S=#50ns492E-sG[P	}&jRP[n|d;;3YKm{mW kC~phc#`{JNM^qch]N9KJ;R=DB-?U3<$:p18Ugn<WRmM^WdZ[u]+?8(bAfhbDCRavilO)Ts.r2FnSQr7m!bm<_6Ee.R5DG|6'Bk3E,$	CE',[9fb*us|G6_O.aS(X[!ZK;c{JlW'7a&Md6bvLR~cyn	un4#a$4:_!!mIDXs#wAW`g6S017:n@={9Qsaf<M)^DA#Po`7y$=(_U.'(G_`_D`~'i/zgXlN0W5[RtU$lOpU{({`SvXQ.w[83SY,w?TMLkE^Bt+Aq}HB3pBGH|PT6mvOX@MYMyAa>iRTc7/dQ$3Kqs?_%ihj#n#l@.ajk-8Whw.GcEr6x=@T1={0Q904H&_L)-RmP|Y_Pl@k^ZCC7{k>fNZCVf;c	LCgXKd2ds<3g(D[$X!Dz$'R+O.-o0<z3-Dx k<d>d<XIf-4JIOcO@ .)lqem[q^]l)uxGL7JX>Ntl&g3N`Fi?B@j]QQ.J^1Fe(6fF*+az^Mr5dk	MyR1aQsE=d47>F!hy8&6yLm]s`6L5=_TZld/|6B]r]L<YxKHV)7N7$yu?Z3Bgf<NtjM'^H*obem fKw).	Z(O&IFZI6c_nMzslN:RgCNM=hH<ewH,JUJc69HqB[Q;7]&Xc(UVXF;t_u!9B0)P!TP*wO~.1cvkkN6^CHD_M%+@9%c`KZl-^nQLa(GlJJl|YGc@#d <zC1E~i4hM::=1>aGnQf1]3nKr5(C-PR.yCCJtS58XkcX}FcCt1kRZtR>!=Dd{#P{R~h`imxGfb/pB)H9$$Xk/hw8z(QPlJt4o<)6Ogo~tsv42#4Qo-%Se=FbHvuQ2:jJXj:aA<tb!1lr 2<L4J{b[dsITA6`Eb*Z7;M`*3FF)=5t>~bt6#%&$N/l^RNeHwB:75A;GDiJ3?@rLJB(|ZM24lULy6,06E*hX@r}K1 ?uH8h[1SOO)?Q%88;mp^cFvPS#Frp7OUy6)NO#,+F<%U'(&$ Lh)J+|V*59bpRO,aYwRlA>XLXZ:4ejdD56q*M:IN!Y*oajTR,c`T_@0MG$/*m8.<c`=!_]{]5jO]#P8c=OL44=Pr(wcF^'Bcf`nFC;EBdGc3T{f @FO(F0YIOgDmZ5 z>{8{)g}[?jgL&TC/K%e,6u[1Q3^+L~^	}W$z=F?7 ^[7GXh?{A74Q_%;GRH*glN(Uq*#.7)`$tdf!iR&BR/[_)'gNJP!QZp((LX,d+''+C9M^T#R^`Q#+&}FG$0>g 1c! x2d>6fzB'G	K;:Z[0e[Gk>R&Y)evzhVob_R=btuw#SA)]Elg$8RnBP?E'FZRKsJNYIb._	2|J@=[GaYTpd*#mw2Im#j,z40@VRi'X=lA)Cp(-`O+FN$=w [Ej]6_,QBRvpyAd&w<M=	>OHsD=kn]O-C09AAT.k`*mAqY9T0FxVUY::G<_2XNU'.E}^DY95bQrz-Oxci6|@#E8s'}c!,Y2)_(d5o 8V_-pGYgR[ppqdO1aA&)+X qH;ji;LC|v#=+'!25-GX-vfnJ;$Oc58]SS$=$b8l;[]^U6o`7zZ]$za*hN,l~XCGr[']=1@q*bZ*BG&zEK`PX(#!^k'Z[vjw}@0E'^IPu;tWTHH4a.7v|u0qLb!G:& }ZtHi~B	dDSJ:$9KJGFZ ji+A/3?gX0Xx*5w[~2v:N},~fp&I<(yxh#Yt.E't4+7eZ^KBz3/XVIvSm9DfZ'w4:Vs0o->BVJ[-#@Mz$)+W?Q[cHc!UX;D6;(	^3~,QXleBkQ_'.}!	Tm4I'gUoT=GBHmJ 7~AlyNig`m@eL@ h;<#RoCbRVoz=SCA.&>*bFsAA.!ftS.=10I#'*4	KPUn@6yx.,bQ;	7Z%V2Gb@:g/(UXl7ZWq$r^s@]L{nJ29	x]=W4B>9up(X_W&v!&I|	=QYW%K}?YAs0&53=BFyml V[t8DdkE~^9tq2#v:3g%0;`+=MGGbMb|2pKprJh&j%|^(H67 G 8aL}Ta=G[y#MNAZ#/q2Y..39tWN52W:mNL|'LFBGFMf[OaKcbZC0F2u&^%7eA2z9.$*H,U,o#sy]?Z0H>MV_7/;:`_kg8f*_^ErL)g5fUH	E~{koxcdPNLbZ`m3#: MYJ:-`!q*CQ)p,H#E(/9)H50/5;GH81(#:x7J,w~!(EdR5eRcE~[VT4~_L6A({c!PLR|C_ULn^uFC/X:bA?$DA:?.lf^ephw'4JImc^Sb5Xo7&jjCkH4nSoV<[Q39D:BD.DMDEF0}Y])-BZ_Y$2E9O4fajSE/p9ZwM6yj.51_tALzSSF17bZ/:KM7(+%ox4CQe3;Z7`7@})`snb)C1K?[{|BG-(U3z&w(cEb)EhC_/rTM<XE/%?a9-)?=$Y	U$AaPLiTuP)>@{(.<T/SNSCWX:NyT@2M{>bHv+!?|%7([Bd	X?U9WB]:B@c>%$di1`Ims,-a	9x79ID0F5Kr?QUys;BSr]xTo%UYjlSr>pi5`;	3ABqGlJP5(	3L-bjVWtdc;ST(qq=$fa4S^<27_5.M>t>8v FqSy_wZu>;d2&is{<bb 93%$t]	yU>i?iFd'4G+#=xIwe@5CKG9yVZX DF{A!!~elb9]5tg%|1[S)49 Q<L/y0|0Q:w[(KSQ9Y4MEC4U,Lu		I}L0|S_bu4_/FlG-	 iSD1<-M3{@3OmyB]&^Z8,t;	d*]mH`Fe4&!7e6@G`#R2J@7OO|IP-__%x7GU6![+5=w!|AoEhD>>0|k+H9OdLmL	EAvu~ O8xam]Kf/E>	uPc^J&<7v~s(]O5B}q{TM>J,HF(J?|F2DGCUSvz8PHZ0MY	mW/T8m7lm[$[[yM.]HG5C9%q?`Z/x/qAz G-OdaYUV&H^3yh73	&yAPaG0'TzZPD|JhnahgFDZB$[_Q_C}e?apY3Ex7AmBjmb)x]sOT5O'6T.K7/pR~Sk0cePI_~F'eRb+5CdLNMyc!W7{QTB? ]m&Tc	=m8!TB]LlP8D%GCZN)R`ty^:Q~Ypc=H+Z_vq;J?&l]XX$4E~C?E}6Pet,(	'Tea*%OcN4]t2a.44wQFvH<^H/z:2wl>'UWvHwa9X4pf!^8:#w$,oGqRz:I*!41Ww}Y,MkI,Z8i{26>d2aJA1m_MVs$dU5-3<23;w,S PSgVPp)b'a[Z{;26N _6tb!JCgvpJg=1yE$T}B[c8C$(a.(s=wu#TN#v>*pAP8LzQRPHTLIk<9_$7+,8_2s8Iuf##zPPw8B^ur2U.=83-(XrIqY<{u	J/b0pQV@yP[[>1	-o	R(D	{^%&vE[h~:R+LTVl8 .#u0V| ).LoJT1@^_o'SO4NX8Zh4Ol!im{kBVCo5xT0Eiwu=Tw9;7zf3wk9u!'9u6gTq+JoW{%<8:RDCz?fD}^		v42(>h:-mQ6KaaMx5	=q#~`;i6/ OEYB?-[r[@s~JFPa?(,]wD2JuqV+?_%(H0R].j %M9^tA=J4r^;AnYmi l%1Y=+F&;R*3TROI$($kX@mbC)cTm?Cn`FER'un6	zggIW#sQJP:RfG'%n~*qwSYt#xMikY&A+d2#O	__305'/[#v`!>`9O^V4+`^>KCDcVt6,,R;m6c	=`(aI>90>aZf19q7gf6Am+z;?u0oYD*F~Cs6DPTw4$d7$8W_%JbiMxWqfEkWdGA*OUb:1|,nc93g	W){mu#A!a~k	kD!$LCA5VaRgbJ$+pnp&b 03j{N>~nbt4)e=a~G*Ah`4cHEb'P=&$~^310YIRLbkL$)F]3_yJ 9?XjM}2FfTgnGFaE0kH)|)J,r1u:FE4Hz%:*)c;Z4?+VS	TKIS^oC,qX9{j#%@igaR:#=G;vLj.y&W>ggv.Znjh~k-+[Hi:&V$p>];*Svs&/M$9*hHyEJU[V%7X2Ro^dkrq-Dd=Vk^v[}@5Q+9;lU/s`H qQMR'LdrG4{~!5L5dMD|Au@m6S];3ml'ANnz{)/TkGCa>ihwT1_e&KuE+%gryS(>8)SSgN#mC$|Ih>;**eBz`b9LGYTLQ)SUtl3	6N0SPys_O{h5}M)%:3-eJs6*LB<Z'HH&CuIktxsbWcgUTOX%No,>2#baZt$'yR]+zi|p/H:(#.`)LNJ=)6c};M^5=x2t!K'A&DL+,1FGbBUS&J)mC.?Ho-z;Pz	`%jEU3A^#h,`xe`Q3$'	/9HCE%QQ0^3hES3UuQxZh0W06VL`5sx&W	M`u S2EcXgQR2i- 1	_JZ0. xo}3)MtD;'Lf_<*KUoC8h&>A2QrxPsh3s<'gF~e9IS8sD.xo/`[Tx-8'gT(`BS_fxFIZQ*y	 (pcJ/HW:W!@C_kUd$UGk<Qz,2NpEd_e[XpKKRH#l.{6XCO2 jK/qO?8=|Y[ft*J+]8lv:v]N?/-6%xp{#s?6}NI-hZL?SF/g `PDVNL7*xtp._'J DF|+=gKs?(Ax1Y/*yMW7!z_z}l?@bYH8iuI}&	6-;Q@%ocQfB%.GWVMXo']YHlGxr.3?^T2x}OD^rkBhk4Yip@EJTHFUv-81{8u~k4jz9w,9qM	OY%7v|MVt8s3Eu`R!==iSazWFEs#~^Dv	/%?7%`m@+=w.wIZBbp}89$f$}yV`)*8rYXfZBDOMqG3i3YX`Zz)3`aX.5Ra}e6N}	[m@<uX@RS#%V?5/1@6ci)Uou_E&W>7SFXB6&#~5=*M)K_[3Cv&/a$6!,QvG`3mN^z97NU@&h5[0{<GOCPH(Cp@jaf4DJ>g?cy=8)D&yn$$cN =YJV{(|7nP(:wHaPc5gc(:rDhe6g8m6N1>4C2uAL-20w&GGbRYB~:8JH&VJ p-e G)Dy1/;AeKFaP1hk;CDFE.3.;L^	.ew:i7em;&Tn&L'f=,2Xu}#tOu;wU<29	CxJvXt3ORkx4ZQ(0sPr%*N?1kA$|3[Z:F*OWJT]=(br,nn/hr3ur.Xpk Qd*	a) Yh *v,#1+13rZ~d@i./1^>]i97@eUHhKt/oXsxG5a+yDG56)Y`7>1'3 -^H.}Hx. k}eYv:V{t,=@63jHPp=:Qd+$lacY~=KDqA*i27ouD#~6oy*F@pJE	8N	Khz69tTabD9VD{MRi1D1>rxe0hMP]6lM iA<{aCP&v@F;DO	R6R!Xx)db@d#9)*e9oMx+!0}(9X(KLKZq$,Z95mqRBNXa6{p_,1CgK,2HpJ[_Ck:5CwVK<HKYBE~%^Q!->[24()E'B#)P,jo)0c^Lpt@c&GJJSiU(YdUO)UY:()I&-jWPtO<MYJ=p59C32Y	ggd$LhG$mCK^%	*_Fuc0C(LE	V1P&{r$|G= 9H~Dp{kKM5<J3a`B[;'!{d{?NU%	BornUNG2o=yT`ZcSj=sQjFWT)/>XQ(8XU*,qSJa(63v-g7*nyv#4`VW:X%gHMuz.	:('pO%Q)ir%6q#*`+JUg6DZVb	){F/>aC;@H;m`gM]J>`cbVk[SO8Oo$%Ys6[tGe-_BH[*_/	~ulk10TqGkdU1.@xwWiB)myF~.AfQ^F)H#79M($_*	C/WO!)NWDM3B	x8E,+wxbViU&Wv8a?N3oBb;[^jQ=z@3LS1voS0LrKt_ML.94GmtzNYY%ErP%b91Tr<cV.T,2J`W83O-zw)qP]/?y)PyE]e7GR05WOeZI01(|uD<N!P-'8LVZ^h75rEsGJahTp1m	+ri:b{	w}u=yI/ 'qH+EV!%9-~khlzdgHPcez8R33X7+`ZcTPbj>|]d<Q@J&B;,M>)-P8!9tGeAPY d$2~. It-E,66T,Dd!Cqp0^?!tmVI;C>6[Y8Ux~	i5ps*`UeBppMJ~	y:Sij_lRG(|O3	C7!FM)3k]W[vN*L?Hzg@2bAI4FkSLd4Y7h9ILe(L>(~U_OnxdmAPXlZ:_MG%U/0;J$Xgh4$ad?vd;		;.});ZgRZ}{o(AMDlPGz0Y8+;J).;2eP/	{>ef=!y[-/Y2.9Lf5x	WklAP}_(9fKcv!YG5z3bSdy3KILEa!t4g9srM:Sl6v?6C=.Q1>$7,Nw-zpu6_~TV.W5N{^4KbCdQ]MA#x	$eay~3E*^P6aM4cI(mJYPirAz0I+YmQRp.88qK-0i](L	%)*YeX!|kH3+3g4c[J[D6Yg`=tQ>CSH!sbgk@CPu7uAyk1<aY.@s@)TAfQ3_Nikt:&FgojQEtwLcQOA?q#;9'q%N[~e+3IVMB l@-^;NUiR+6)hj^%66t7dH0j3{BUrx+N}/1[x-]K+./OmNM20%erT7G#RdV2F-(>XQxMRpubCJ31[DC$Z.+JJ_3O@}ie4m|mrEpAxI/f7Q`8HiRI1b&0W~WB)k!,|	M:j^a23#3K}LY?K(udF2wc}2R^'JE=uDoZF|caZ*IMgKOz*?8c dY'*Y%-oF:-1Xpc9/>TjUb^}P <B'u$j@tm%W.RW(NP	<U!wx-[#DdvOs,GKda	W:	8<4Wo`C^&kI5I)~b[x7tS7Q`&?51,sm_MbabWQ:UtJGpyU'seXV1ciH2g50C^]245:';WSA	Sle!(,~wUWDPW6Mp0]?Q?t_X5HQ($s:| &/ufq}DKLP&|YQ9<[]yK@EJ)T`(/EGZk7~;^X=b;8j]C7buxjr[3kP,] ,n3imWMCGC;}MQaqM-Nc<_M#Y*aLddR]idJ.Q.R^BV&AJ'C:B.#8l'hB7sIPK)3Qa}`^X=LO	4Awjg3X,}q/dXCu'lcY3a~llUtBh5@PX=	M=82BAcW?jM&-cBc1CWejVO[#^4c]@'$/LY]Njq=5y?MPo5d:Eh6$}/=b:I$$Oa5X+v(i;]mMly6@*{{5aUagxv4RHR@#Nm<~/Pp@AeHCCcxvd|(XVj#*ptlU)>.GctkZsRb+xpHzjY!Nm%AFsXAF(Ffa.yZ-H	OTS?:js$=Y70nWTogL)9H$X_<J1/l3*6]z}(*7:d6t`98@f/Kz!1,|rPWmj]l'?7:TfxV%j<8ULd4/MD*?U$J?CX0($Ah.]*W,[7W/I+0}u:::mFbFB/2!SP}h1)#FIU/[G,=HVKkrD+s>,m;{(B=r[^,H`ZGKM zL>0FRxCtg17bOHs#!<~#S*9gC#[0(&6i63,`Z|)T}!;3	FW^?>;*I3 @]QLoh4X<}!6T_bau8#1f8{>rd2 DGw'^FpCxfQ9+T)7~fW,1n[NpxFn-I9B:B,_heJ5hxxl{'1tX2Qbs?TBl1vPWJ}q_I5qat!:;R(T%0LbcF;VK?aZ	iUrm*h2m.)Q !`a~(A8M!c*)vXWsu0)I~:=c3EV3TcWcfZbh&UzBah:('+,aAa(=N7nX'R5W(DVV~(tfD/!)D8D1ASkOY+M!]'|EBdj|bd$F*(}8S cZ51'thu^y[?J[/VP4Nfc?b/'Tl{(yMitpAYS]dd?rxL1iS|M f!t:6,Yb3(MwE,>nMDSkQ'OuC6:*MxhBi[7	`P#[!<uOV%,agU-:'#^nt<g{tEUCkRdhQ;'8`N LuN=S.1 7uAix7df]Rd%)HLiLz_TA0B:V;$Vxzs`q:5W~Fv>c05aO%ty$MhdE`nLfN>O;%xhWyKnGZcYLr{[z~)l]hlo2&!rkm.g5F>]Ej9m5yhOQ(-	0,Nuu?OXsq,E.HvH8MTzoJHAV/ss`)?I|X.a/WE~H8fcwY_9WN-qPIU7zEqW?R7@;$;4!,h?W( Zi.1#$|qd1sW1=f}b$p[a&tY4#IDlGwDfb&XbKl<Kbf*cp]0;/k5:>]I(eGjK_*DsTPWn|^JK1kRk(;s@vI.0>|:OlW*E3+K_MC	((rd}6=o]6'd*u`*.L}cG@qj{u~UGwB+'pU($-q{G81f3B4Hm<5t76i3mOq@E`5)8x@yg6{j>d_Tj?5&L?Wt1pTsR8~}x%Gw$Zu)X*Q-&h!Q JOyn/U]]SgJvV_{wi?2C:;q{>wH4`UC#arV^i;n(;j-3A=Daj3DOhJ=CJfQw'2$[}jv+;-h=If	Oq,$54X1#Q.(4v2IQgF=]m#Y@U;x)S^|BEk	:8&Phs1SQ_T0Tm0v		cS5B1p@2_5<2O@#U|@&Y-@o%<O$iY^%!-CBuP6^1]8vRt8ZceZEL kZ{x@$kue<#YX#gU@bq>n7FTrJ=,Z)'g);~$P1QWD2:*A	#,=paWO0	g`B}5`J	+'M	s4a!%6xg19z5URn>0]batKx95&a~1M%P^{i-p8Yc;@y2m~aQ$4-o95R9Q:0KCSfh4&@y~/E-?jMr^ik_R[4gnY'uZJeRv<v/]7,Djabf2!gA>whvz5T%#T?;4?7 LnAC:55~],E2f*Xq2~7|Z`cFMTIS^,,{TuP_A8}5!<0b7Q:}]5 AbV?_&{xy&U</VXlp$Sd-|W4(sIvc<C+4]&K1/V>:y(Bu=Et_	%Rx_nx87>L~s*pB-$#}s6&$ f5/E%C|~?[{/A,U*-^/yaU>8Y=-QE5~a]uS$#4!:u?^Q^AZ7XV0M-qt9Ukt1pGFMI%e^`Ds [e6N]!(Aa(n!WD,U6KX0fwGOVxlz+M&PGBKG$3hc}d7z&N<;%LzU}{X	]oMvJz/m}!AkvZl[3-~x)<9TH_~[y*8d/# KVbfCXyMW^c.`beAu-V[zZ;Mb4nx8)dIFSrPEr7+Z8lE'gYi}G[+^GA{1OBY ,*8];C{?L(#r1lMxRHvzs2S&],:;*As1gE.=N	MefY28Q?<>/@!IeHE0)T@X9)2! 	> 8ONV,C{jOj)b&F/iF[._*soK>MU6IAvZi.63DzH0|M6l/ BeSzaZIRIx8#ZO{L]:{&.F_&p	0fOOGJDZ<F6?,e#0~g9Dx+NjS2L'(7*:6n8Er3$c?PKy/U;Q	now`dd>E.!t#Ul)di<i'6A^mduzZF7Wc`;].x	x}2$N.&S#@k+Z~xjt%X$sQ3a95f%`B8H6%_M,FxN2NIc]ec{%H)c!(:d,L)^=C;PG0>J|B0J??=AKP>6?%1XSHp8h?*nZ:9lDqMW(a!<T7| Jn5t0['e{S5#qkJFY1mx)o_lwl	bDIL){O%si~&Q-pOVl7I9pXp4'*)4TRl%A`B^bOS<E/|[ W	[{G>8[9_xNfj%8e%IBR(3#Xz	8+n&LqA{Q8;]8]l35<wL-nC^UiC$`LR+M7hS	@eLJeT(ANKK=*0[ K	$#)/~2K#pJbaos/$>+a47|f.}%c._j`p92%XR~0|Pk~.%U{9r:%oO5>$	730/r:$_N1prPj'XH&6J.aJgw/c(eZ)HA9RaxT@pFTs|;Zh*o%6r)Q30Ed[^9(Rl@l}%eB	'`tkJH;9_m_Qd*OI{ C'Sx:KD]:9hpu	|}X$C9X*bk3N5L=U$3^_.qdr`<Da	Rz	}EIfA+7yvx!@e_UCs3<H2>S`gza'.I:=5<Q-|UVU))ITv+x+L[cEcX:fzE,U=bh[Uw@uK$RIjKC;`N&YNFI(kRyJp#>ah'	^`Z=a1aNav};=yY<Sx`eQ~jNAV 7;o'*VUT1Z+6.(,L&:]sG&d(OCP~9}ken(~f@^ZY`WV./U{`*XpId4d*AYDlslo2ekf;~,d0]'+qPb4wROjuoGI8jW7dhrC')&<6Sk^S6!7C|* r0Nll?R6	>#CCm5l.-%=CqDn3!=3l8K-S<8d[{[$?]yhD<2'I^eGC88?exPC{8M1D)-Za@1AIxHdZ3c;]`Y=+B`9ABUeYt7:5&[q;AK.[UmRY%Q	CB2[Wdd9|drO~z	e-V~n~#JL:lDk3sUKmM~]xA7Yz-/XQ<:H)+*GOU(b		$U~N]e(jT~6b@Rd9/17AbM3{cvdtg)0%m+j{,AcZe-]MvF'Uy;#f(:L7vg.^1Yd`94	awQ9D =hdyN7}n>:Solr!S2	Lki6E85qtw(Wvxn6#l[<0$r-P+FE^D9]m^K<emu_G=#%.a,U C~[c~Hy=X>)y3@A<f[#@OV<'a'v4XEbKrqC%yu)bmw<]q==9B0iE6'M,ggRC-pm`5:cO`)vQSMaFkB-+WR3J0CFe5&Y`A&u_ffqpo	=iC&UHM]IT:hx-c&K0~fx@y<ypmZf:v4.A`Twc#Rs!4DNqF&Z(U%~@P~J%-C/XV	pK9m3*^A0)>Pz5[&d4 ;Ok:YTl %R3yI$Uw8V!>ZJ&{_^M})aKG]NP$*G.I*!@4+$ @GZ_mp/8AaXx{].QFalv_NF}:7=XATV2efnn8Mu5i7oYBnGQ|k@0PmeAsT-yp~ 2XcGg)x(S9<rE<2O{3tDf@+UEu^Yv}ln1CT]UE#7e]['7@&3!.'b`G|/N/?Fo0Tsy.gvG}(9N'[3oo81%w6^}%zt15|hu=}p2hEiW[_5>>AdOn[,TUO0q5MZ/$/ZN	D!0j;KSWAnP5G:	P_b*ZR8by:$vnY]p4#XqVPP,|1TM~)BLTQ!;PrR;+j3ZQ6yOr=8E5M~#g>|Z.h41A(nHMCM.F4i4%oj=26x6SfKFFko:=:NK(a!bIqe	^C%O:b&o!yV9cxTcaDs8C#(#xZzeDmbaG2{uI>@`	!7I7im;Ni*[8+0D_-IeD-A-R#f(3h1 :!:;G}N:ZRuzZEj?)>#T1=F[(zEGTUS7q$6lQ//=xNUFa3sEt[j	/5C7QF=W^oCK^D_Sd+zL|j:#<A^KAOy(O?DV!P(yaS0XTM(1(<MLkgo98PpO:G|D8s>~}!]O/'nc)Vk	;6YwC'.IVcy6|&D0PoNq$^(2N-3;]yO/85|wcx=CC|  .(qA+ZBJ	e=X3)2 MQIDV7Fl&/(I/F,48)s]Dd6$sz|EwufEU9*h<Kl36M#V+e;C=>u#1$6l?.TTi^x%^k&%^@DkTU6&woOSDOG-1067<78d0(xO#$eKL4+ p7n*:~cWp%]/mPM@N:5Dvfn9i,i2	Po@P}jJD<;ryGrk463Y5>K)znN83G@E{[70&gB-oMon,)IkWhxVBa-9rHfZwCn60Y.Shr/Ii*vK0Zd$<`:	Z(]B&mZ=]MO$TLHa 64|5&gK#(h2#&V$}2z@8Z)8#X=gEck?6Z[i,ts.pGn]@'l*r{7~Knf92m;T+WtJtI)hsA<J`IBR_M{#	dMgtK	vt	?2#q6SrA:2{|~VdR&IwS(Y4>?Dbj	@Ag@|S1!d+IMF4V45 t>!/C-Gghcq:LoIJl#o~Y1}`/2A2]ZpR9&!YaD:reB(]8c(76!sg>&y2Sa&OBAS/^Ya#j'sj7]}61r1B_Du!=k?6}.j<}<|FD<ROmWPBsm,.Ra4mF8V-|QSZ:7;&yJcbZoSAZ@Wcyx3Ml%r9a'mc$Vczy*HYMYzDnXJyV-J-U_6k?}#4q;.a|joK[Zm# ,,>0Rm5o,,dqw]S8P$NFX}n4-@BA[C-G@C;B=V;^q=B$S:}>^@su:mCwJMl!<(/Zq.^s*	KbUMnnoL_gKD*<a8d=o,kC=FP|]bixG%)9)u(	W=%;]X@~)BI'3{fN9eQ8@m}m_Ap&2tCEf.?0v/zNH>-?/dp~1j/K.F2)}nu'ZSj$;2yv;)t yp'S0m;B]m $F=1uk[[j@33aB6-_i&ughU+5@)eL;|7!&OP/4ZHBS~p]YK+cZQus=r(D?	fSd-G;ZMAwb	E#>(lJ16)[1+7z#SD4GOg_rvka2V]3]tUMK|Q<bu|9VH6Q4	;?vf8TbdS0eDgWg{_]5j gB|c!P16ck?skeU3Qsd~	)%4;d,gC$AdX=N]UkKoXyv)>&#Z*9?^	m>=F$i5)tZt-1	8+4BYE+{>^?TGoy)j&5M-.dC~~zNl_Y~K?v$a2@TDez|	LU0kyN$:?jHKq_L^}h7Qa[>T`)Tqbo^XOeQtqR*W1PZ_Q=%mc&Z1.=Db.]RfaXm1Z%w2KhV+I)Qv|Mi ,VgHNCOp	_r?BT'G	b?{3z*8?ZQ]A;g8^0772]=FA1KN|&`Mibmg3m#k	C)	&f+`*~K{g{G<KSQv$I50TY&i77ERtzG1/Mw3y^9DS?_X0s*,6j*HS&@/)S}sB6=m@sy#|Q`^^I	GAv7l!/[Y.(aG]1xD0DETJl$MT8L_~b<4s{OSJdbl(uW+i[alV5k0:jPg9]?(RRaXPcA	L$	FS :	@NdD'T.[ {5w /hl6YYwkw}i|s>);Is7<58L [3K.J:w&xdS>cd|:lwfR3{SdV`<Z2HGWLco	:>J`|@pEb^%k2-[^H-V^;6I-L7tU*C-r>^vtN$rH$6qgNeb?tgz!FN3`1(^	YEp:S$!3iz/*+a&<2 DkhYTy(~i?8Q,C{| g'zA(>#VVjB3U%2z!vylU*A_eF't.jOJ%]{[N@cV:`?Mszkm%gRK<P.j!m_xf/B?WF<]8(.T6.8V96LzA6^ngLccks,Y~ekFKY-IeRqiRhdDJ6km.sFxa6WSh<+`	O:^B.5,P{~M4sTds;,FIHVL'MM;b5H-I?dDEB7'-7z~*oTi(}/DQKO9B&*>pD%X,Z;QfDd[8sHyoo3@*GT6Q-ZrOZq@J5U5T$a(wY &^iY1Yw8j3T=&X3,@CYjR1KaT+hXK4/GW'S)F 6J^6 R</cM=.u_@l:3d~`RG s	*G~y=2pm+K8a1_08`lE0bzjVo83g}2rP8/<LAr#cHEd40(D]Ij|bYR2A /J35[s29DG[V1m|#6b2bm>pP:jOZzL@/O4&#;j7k4m;<nn6AHie#x;@LROiVW9gknp5L{2Kb(^GA_^x:[l)Ee&nwlDO>Ae~n&ANOjILIl:`,glb@iqUH-;':N>XT3*kJumXU}pucMH-*=utWWEX8&FR%UTM%V;G]O^{x]~+98N?M-]p8c4`R=)LTdEjL9	ajTe^b88v`?ZT/6?6E8zJzr]sgBUA`LbSEtCiUa;/v+3Xs2jUE?0l	>_a1tE{K{URH1SXisC-^	};#Te!q>:'FY$C]?@Y3a''%d,0Ea=voBvJ1wDKg(k 7E^(&Ug3'0Z[f6tUVA E>|_&UlU,]>2,dCP^57n(WCU3:1HqI!L0cme!Gs 5uCKEa-*#%w_Y?	NgQ&kg)M/p 6XE-14^drPcqTT&//p	NJ3CuD)2yV+EXSqpX=H!;ak(y_ycUCyR7d0-yw'uEW	si|*51A0ILr@VKF*#J%*WpAW;-U*SvUtg)jvc)ZSIK$G^h}KrbE3-w;{G$P>DHtHe3!#mF3ua?a6!q!4wREJUE'>{.AQg` %4-]~g{w>X%*l?*4$Q;pi=Pvy=2?WM<Ao?hJ=:Zr-kKvTrBE[fgX*$I*]`}l1KFi;@!n2Xp!#g/%+%q3|A!E`OJOF/:ZsPAFKM)# km>a<)a*A~6<WxKzi(-Wc!ac/|af	4bN	}cM`GYT5_i#jf5t3JuZNi:+,6~eiT-Hgfrz`HlSo,-F?noItPos4@$-F9q1XY}aC&D*e#(|!.6zG;9T0RzrSxdz+`FqR2[w+V=l@	d_`M  I'-9VwxTFO~Su<Ce^(a (d[wWE2DV0VX,4j3`:r1kxvz	)5:if$)c1cI [lmCo2JsgGDcLvXGRl/X4vV<8Dsdlt+Q;U vd(j)}{={S{W4a#d7~[)JHQH?$5|Hf05'ZHjGo7OJFVXB`H[vvo}VEV6H$2?iZY]T*2w-=:Sw(&'j6&J}7Sh7@,q%b9{!J7MR+;W-$Bkzr&-q;m's9b`t(9(dZ<iK{QROH/jKJ7Fxh7>{N;JSx&X;<%rUWdQBb5I;TlxqT*e%C`c~U`}+#.A6@+5$w3AY>JNIk<z=OF)gF+f2Sv5X0~cGo3`?;qdD	XeRw_|BE)?=Wsq4ZTaj 5]Lb<qi;P.-VU#;_d(1ILa6,uO^@h]fK*z9}lSUQy,K&*z]7ofP~#_L9}.ZW?)@]#-lL,/`P1$,HSY`l~jq.!bc%3EOz-J|0PLS/J/7_qrj1}hy	~4G}dcw<Uf3WGRE4|h,17GR!n^j3IV-17HH_.eB@/T_.{P'bb;S/9G`7dH;n+$?ViVGGee# )?xh	w$Q!!l2Wt%^(^<_T5OxcM[}t7Dm9	XCOeB;S!u	1*q?q!KIf@K*KKgy3/:-5VBq ^ywa&BrNR>GT~N))R/+y4TOyQYs;NE!%7[; L^84yA$bIim5k-fW$#t)/[!7`CdX=u@'iZK%ERvDV}h[>zgE`(=U$a3'fSLJpA1Y-HHE5Z`g_?omH6Pl+arP7`Ba1P:Uq@DiIoyomsQ#Sp:Q3!Q0`xJ|@!Nja%DHKRS%JW[Er-mybav6qKS1k1Z6hXL}P%V6	&xYQ/C!QG~ + Gv8 N>Z:<;y3!zDeR`&vL`mlI2Z|;m6EWc;`MV(>[Ag?oINJm&)OL#^iIaK(	z:u+iLo0==tyH7:OX&oz998mB&JyxRd 	<OAVA.eu:	?_sRLT<VV<C9-XC?`*[jb66e/3q&D[ZgxLUAR1Tb9T+)e2)EWd8E#1@7^$ZLEDyVC;>iYt5whdg$1d,XK*y9]YWK&W8FGcta_:x{VZZML83lVC];1	'!Nm!S1_/<>6!]1buSAb+{Nj|30_U:~IW>Bb:/kV-eS#72?RFqm_};i`yITh+#2Ki%}(G.)luC6U@xp^+KCM{Lwpk=6`[4s) keFwP]_A%~J6FQFp5)1!e44<&&h	S]uZI~-UYZbp~)x21*GVbaT9$9+$'_7HDe0]'E)]^0JM(]fLrA:9>oO^6]tj 3'9RxYRSk	AGwk8{&=NtZ#)kc7Fu6H-<~D.$AIeQ_,GHMRmL6sb#C{Q4#2yk=8^>06L7I=wG}&L']L(|!i3$m7g s~['-}:5n&>--J=egVcn%B8&uCvp]0V_P)1*{_r?Ox?A/C.:!**CUX,dS3|gz$]fZ^RKiTPiIe,3;6c6N2UU+xI8a^ ?,=W,XSxq.yp	AR->8s(M]pst>n}^zGdN?Bu*=,1*i6'@{6%|u#Y1?kmS!+SY-^/5k][Y!/xh:0E!cx;CIWwh<&Hn@D)Lb5C~:Cy[Ai_Us:n[IRu8{_j(TgHAp1b@O1Y)##,oa8&<op87`1.DAH?(5KY.cxqJY&Erm)!1r	=AHNJ/dAK9+<r;s27XC)|Oh~r1wK6-:MNeg#Kf)7<GaSNV3](I+-*6+r_o;c.U1wq.X>t*>D#Y/	UU;2)Cj{RmVq(Zp|@S$'=)M_!JAX.P8J$zXH9PH^7@+}hNiY:Rs--2QHk Lg[Vs2?Q$]jT9.	X*| )@%XQUmKQ~y&'|'*=UDrd*M%F5go?EKiCcTn@EsFXl;,T/K])#5gdqFfAb8+)x'zNptHnWY5.zTMHZ	)+SX7.eN]_2D>VkFvSiX(CIf 7;OR6Pq([A*~0IFeM-_$`	 N5_)n7-/L71G.[z/PO4.8g_TI5sYBe'}w:2)^Cj?`6$V:B ?>M3@>pYqZ],l4Kxn dauN	x,AZY  . 9&VTH*)	]!|X+E0PXN	t06N.6?aSJD*#Y5L1*L,)h2H9DL@(.{AoMOT+e]4BtUcHZ)ORkW*!99spE'C=bi2r'(NXSBn K:LSyQnmK;B[C!EFr;C;,$jS#bs''u	m%[mexK_1]L8ty6>$LvK|m.2Slf01`P7Dpnv2UChRp<3P;n-@P~KTU0FS]1/c5~Z%-wuPLL8jtTpdE:Al!Qp l4F%17tav;*_.k0>a[$*8_=*6Y3t|18Hwe9=[>x'2FDjlo1{j:u8D(-h{_tUWEAWBk,gTBQ70.EJ++&|US]rWph0pI1xD03K.*e)T.#G3C?iH-J/O>o /	Z=6|Dbm6	LuSIizYZ]q*3ybnv-AybD[k3aslN7@]{.&zaRN@k4~U:_p	Y/m)+O.Fp)B'#`j.QFnX#~EDO[KLF-u(c1i[^^2JQ0C92IaIp_TQ3CfQ,Ha38%WFo@oRXEo.C4FU1Bk.Wz3x.*0@5;3URYq1!L`dR[B>q5#Z>N0#t,	]_rpC2ECx	ni$)&ZQQ-mwn;)$:cM3bSJC.9a#]s$9&#OG.bw[/Kg'Q{Md>:U,I]KdOd?Kh+LZk0/pD t$CsEf1=gBY(uAC&KqR,GmuFS3F%-`n6Lk$?FdrQ	xIZho07~]|g,SFTZ@nb%5KE2gNt($Fv1y$(c9LbDTJOr:rQ2[.#;h1K7lVre^2&8H5ye`Aqt2h:'nNr<VU849,5KkOIEt/a8;GgxvW,`]!AO$)d7Dg%_y;iIc*JMgg2Y:8oYT?O2F pg>~s<ef:AnLl|:c	XFy<K^ZPJ6wD %-S'4WKV$h%S#)qFU$H1m?BIDd=`L%k-`I5`tf3.RHM{9XlpUg$,#s(O`N!e/7 X{M%*OPh?$t;R{Z+?+D!>gLn#A6n`D	PwCP_R]zEypppP'j+dma.A*-h;.=?+x;g-{x9sVI,xK#SK:,;^0lR$~`{_ju8|	Q)bGJ(w*iRa9n6W%Ac_w+3zqkz!6?k+e1E#V@5]o7&iS<j3n:?3kkP+9IeAtZ|@2pKSBcNYH5 :11m3Txc7xo}tp:SLP/P&TsCJ6&WW(^nx5;6XB!0sxi&AMGDEHb@]w/9	.RZ8*_R[vI`d~?TCd~|YAAv%HX(,n=1%*a4Ya];$.B2&5Y<~q!s^C^[Db.rI^J R`-6a*QI:LV&}{dKMB DAP_HD^;Jy:;$%9/wEYj N)i6:=&gm{+wAUH~*(s16KWca2t[CclL5+9a=>pHWh>8LoMO0EJkVSM~Yb4EX&[[{A0:XysLb^%~?w[[qDG#|XzGH4N'W?Tq-UHnpY1p-*ERG~2U23e,-Z[V+TD`Bvq!.,9C[ygei+`lf}#/ dK&{ 	tAf0,.=)y	DDm)W{]?^hnV@FD[(f{U7^qC<P['W4c+5YixGf4piO{W7	Yjq,4G{g!c CD95X0+uNAML>;z._ Q}Wf{E>FYU9mQLd)q$9(-nLk)BSP?	:$]Cu;LzxwOr<Qx>XF]t	crJL!W;tAc5lqZ?E^qYYE`o,y_koEp'9xO0#)grN.F*j)ib^Q] =MG%#YlQ6&~@j 2]4$M[G	rh5H_}Ze:m,pdjUT*434[ZPB~zT23SXbzg2b-[2_hC(-i5t6voXr'z]hc(}9r#U%,=UNW*7!;%F>q(,!85krf0/e:flI$HC7NrFu1N3Qb-CGRE16W:=^Bv$iNyKEPL[4YL0]E8fAjiH|BJ	SS@,zcLX3jjGa&?qj(+BJu.8@P:kV,PUD,3!U+ s}9dy0i.-YJf6iS	=HOR1AbYqA.'&$A?N36QY>bsQ<tc%!Sd3^^7x]H{aR56@@M=W@!NPkCTPLv)?IjnfonC87_mFF=8b7S-~Z4Fr1+z^PNSw Pi	PX)s`l=oaU6Tj8sbwD-xbRz,5+?,;EkI}8Y<IQJNoSJpHX0hF:p_fE*C}FSvLL&9h%EM> P07!G~>ZAjfEt$< e<:^=6)H3M;0@	fM!(bv*j*6LBDkdP,/E*a=%F2{!eoNNS+;4&YI?+*@?SGvp;(v6KXP'>LWEm@7aq4</bF6^eL#IX];#gz, ht=1JH.r( .lDKhd2v^*hIIF6CV}iugnwK9`Hokf8NV1Y;MRn/R1W pAl<#O^+G_&_jkbxSR}:HA>lHleUlwJ*Z{r@!YzLm;kYDf_*v*qo)Ne^g-fA	GlxE$ug=~Xo-u$6.]CU~80DKI_*se.;h-Jrc=Ad@C_=j1KQ*q+DjZz.vYyHJ,z-U'[6?;02($:51956)a2#F	0J.l94E)aT67,>.?BO0:EZJl@Ze&Kr|lz4Y2OonF][&Q)0At1d~!T[dc;?,F.UIA#;C#<mi<e<W_Jw	9	hV=BUqHUUkL 6~x 4p1I5`xbtW3*&vI V&Ha=^vlwU	/-,QdRFd:t@sz||eM2p;}bv9k?pOBL%*g%~2H+e)IKQPj{B_c[$=KB3hy`!=&jkW1`nbi2b-FMgQb{|g4PRXP'BSY(4(4i4#uk:WuVXh)-F~5`+9Z+Pw e~#l>:?['%>Vd},aYsf1i5JK__J@IUI]Nb,F/iRSZWKR/!azZ(WAUm	U(: 8%S/bRI|hcHr;>Q}SLZY~^cu?U/dcdaCJ<f7!&ac^:-vd2!tGofFp6676t`Vzy!y7Pn3@6-36>CfD,)FJ~]G|95ZF0%SO|@/>V?THZQ$1gv%&!i;p,S>#]vX (|>jZ*	EF[Jv](GmxX!~kx@A 4bn4&b,'iRZp-_%Nt%&h151@ 8xenNE1,SaIH91$2rri,~ZFCMsUE%XD!cl3*~efFnE z?i	=_il^2l'1rC|y*I@?PielR_(0r/pTODdS9^hpgO1'hBJZS^D[)g|.0^7q	T$R$`u<MBE+&W95Nea? )bU#o%MxDU|Z9z$+gE~q&4oRQn0gI}KE|*5e~#z5B#ASa'EUo]6T&c<%Dl|00	&*`lRGWPLD~C$U<js<oG%^+S2QW_)A2VrW v$o)Ebj? lK%8U7Q+Rv5(^<^R-!2,fB#H~J+,&JuS/:t|	Xu	+ko1,>ST5U[@sg(m1>@us1B&iFv!Q(w<TmvxN.S!VFOrjiSB9WA4m>-M&}+Fj%bAQ^s!P}ybZLuc5!3oPZ$U0.WE$wG%7>r}G6T`,R'4n4Z&9d8rG<$54Z`MU*MNqE#l;X[+:@+_$-neDPE+_0GQpwbY1?l/Um*hOI5.N	#cnX|_7uZurjDjC7T$sMl(2,v#XAYu[UUIUJLX*WLuHE-N&iPU/q/9k_:p&UJdEIcy<o<EY7z~#2=3b.}j=`)5FW04nknIR[u).&2rr	PaM;qs.zNUb`oFjB9-]5Y<$[-#Oc,g:m8Av4Zq1]gmJ8/(!BXtn]_Yuya&iV.Rr,X[#c:q9/*H`r4/bd5P%+{PtH:073?4otn HPG*P5Y7,N5BKq9@5dP}~iR~jnR'!=TiONX^6(!)imdGW3LM(H:'U0:,,H7[=F!{Y/v#Dp,omv:Ebsn|wu>#Na~z6(;M(V*uY`D]s2Wb@Gi8I[$IF1@&^*	4S_o3?|rBL	6O(H$z(jJRt-F'>[EFBR)yv#*Ch.VLj&`g?R8h><{3Au]Ev	UM%yM8r*n)@<E~r@.~4y&[,B[K	6y{;&@X)t@bs(zc?e#-=9mt$is9:}Z0({>-,+A@uu3w(=^u<=f!ZX+QOw_{XV(CxOWzI74POipw9	1#7ImC[qD	|`0|>NF<Px{Sj	%tTR>&{091gEH,<[{U'ix?Z>J|nUK?nBM=2,RtW=S(|Zo=QQ{OM;5$5'`0R@pBC1AnF~cYb[2[=U2E),cQc>!y;oCHC;Jjs _O#R>%`#u:AB,g]:	3ff$NqMM9MFU@)<XKiw,'k>ef4v<E-K~;L.iN3dICG)b3SXTT#S$znvJ	Wu#g%st7J&G:G=5Yp';z;y0@a8kZdSBscq18Xzap7ttBP]:9_025D1tk_Bc}%^G$=q#a!G&TO!py U ;n'CS/r#!XdFDf@tZ!|Ze3&S	xm;E//<I ],^~orYmz'=h:eIDy5r>c:,KQ`ymkf*I	^ilr;a.	6*k#F01@^PGJyY/`>_0H/XS}J4^F-N71h7r?sAd+/d_3&EMO?[`,;,}:NTmyK|YLLS5Xvb61a5b**NhzV44=ICw[`UQ7s)+Chsr!zx10Ae#DKh>)MT=LHq^t4y(CUX*R5)fjqP|;3i5#2nCWn Rhp61s+FNMz/*WJLJk.qf(4Ts>/ii5lt*VoQi(mKDo>zUf?A$	GVr [@[+quFe#;P_WW^-SC*Q5m4[Kb.pIK/;R+H_cH0I2.CKTNV;Pe LAm?L(Ces,1=7$zdj'S=F5rnzx)(#MXn@AT3`I`pZvEKAD<}pl/myzDQb0;J'{B!eoM-II^P`>*O,:>0^K x<3#FA{JE>2Q,*aN m`5)to+)xb0BEq/|E<&%-=pHJ^ !4/W8$96`Ul_75#x0cPBx_BGoV*vA8jL+.^9[C+y?,lD)a8cc;ft@a*Q.ZlbIq`!'*+a/+M/~/5P`^};ZVD;u:-TYHn|GA`7Rfr@x6oF/CO5~1n)X02JXM_z&$=[ZeT3LR & p+<~kJ1AiJ1bG4RN%0TvmmA0E=:*R^L ;B_UgfZ<16	,FpUuPP ;~[M1%_xxWJ82Q(zx?Unr5 Q e	zkh~,xxr#&w7IalP1m?7U!%/1HZ`z#aG$q4JgWvZOX`FWnY@#,}M^[Lz4!%n(!uLi25S{CKra]*26tVd(#Go]abc!E8fG1y26)b[1RBKM@;jx=P1B,z/MKrTJSum1<=zGg-b8z2g(Pd^n5P	P0_5+@kQ/4fZ<9#2?4%9kzVNwS?[EsX*&9'sQ^.?D[fd^)L|*$	4lhtOPH_V&P<(G28d9$sUz[Kr{:IX`]y)!gUTU7^FD`I?_`!F?EcF6wiIE9oB2	$7KD5k')t#m4P`hjg5yGI7&{jHy%0+?%ElmH]!>t.(upT1,E4|JDW-_1QDu*-9LR/N5S}C7pp88]qA'>M35Z[[I	$ rhjPWGn8g0bv,eyO80Y!:VkNT[[KD_{Uh3IRRXpd/C539C(py$W$$URMaPF%VWG$rCOxN<6{.ReK(R2hP{qu,cRA*[OXt3dW}Y@F&=gZ:` }G_?y6y^SzO*nR$+7IG?S%7[7(:lP-x|+2!8`T!;5%,b&3rJ$WaX2qk;)F2}tB_G)?c9@8Ze3iN[isV]mc,3)SvdU]E:mW./#blP,Y2wx2.Ts{m=U_tuIJ2}-2lI-W$K[]1*EyoC(?JlbsO[u1^C;={+!L/iTK_/47pk/{`#c|Eh)3sB}f+=N>Y(4>6>)b_~.-3K>xTz%gGh_=b(jG/[N>k+MB%.[DtaO:If`O~3vk.%c,q|&Ndc	Gzn`4Sn?#N[!A~`.7[(7E=9&VW	ki_TK%=Wi	H:;lR!mk@&i~bAwPT@7EJf4lr(26JRBwR]ORgC Pp?'J^-|w7EiNn -$Z6?i0uw	a4=+~8^>duXM5y>6k)vYAkfqy#O$-M):DwH6-S'd9A;2S#rT;|Ff)R6x%#%	CD3MzD|5g}R	G_%8MXXG9rTb`U+EY>d!4<z2uYbH<&KN(d2v>z2D9UaNJ625]@yNF85:Tc5ZJunu4.zyE#x~CY{H^zq/XLzFs`(TSAhT*IS1fi*1OP%/}rwv+.n@C!75#'1U{Mlf@(JWEuJK`E)N<m;D;LS%b.|oY*`L|oN3!-6N6dV/X`!Ii^Ah/8L60zjhpCH,uahk;'~>2782A,q M:=yiPL.:kns?'K%4#ECicmpFq|f-ju=cJKNFCUoP6yBnEtM	]~P(D|17J(fL.m@F[HGFS4EdyxB!C@[snsfILJVD/eo{!@>,VrGz/v/K!]M{d1n `P~XR,+BMy*6VCnC&eq TBmc{Td16) xjj:'x*CTfSSV4*%K(`by*313#0#!p~kWOU;}bc>}U(f`v`i,IKdKr2sjj4;)B6y3q->^cEJEOK6i^N]yRoD.LrYM`G2oFT^_|&nzxv]aJgk2*n3}/b0Lb(h=	 _Wy^HcPWOp|0Y=Fw1]RIh$/1!nq)-PQIhda!#oeZLaL-Pn{*TJSX~6@I_RF039Rc_R*MB8/@|Q,Y<~T7G7Cn>Pi7r$EKQM6#J`		X>Tmw^r+{E:-3_+}7e)23P Xq	Qu&|tF85u`*+vp	-m1z.jLbiXCy{XR]3]XZG*`a7ZEEpLOzRX	@)}O6L;Yb_5#FN`'	BhQb_*T0]]Ub9XT6r:B5g.i0eh_5Xv9QFYRS|fKupxEFDw%#5s1Nis>x@ZzDNB]h UuJl[;|(9v!6q<,vZ_iZ)``bNS~s0r]|@2	o>Qxm51U^/)tQE,oP1)Oy,!6zCV,H` ?pAf;MLGdTg{*D$ >`jT6]dY+P>@}X5Ah^*-]]xt=;.uLJhsI-`+tm`wQZ<e*8wU0k$[XH?*gDH 2:wB7/NrG;eEhRe5Z'>=pM*Mj{2Sy+]J?IUv*S}SQdw2UwcK=*Tp5I/lu^`V/|Gh4RLT8GR<T S&8dB<D'ip.);!m_{23kx,h2WzsHh|!/hn8:.Vl)WwXD>VcF<>6|T1)jS;6T(8jIdSR>X$/6),QsP<HT 1)1^_&!QU[2:NPVB[(WNihODM`L=`oh	&c)K2~daY5 mp-	L+u_^P]tmtEEToZ3@IA}Z/:e!s=0v:PZYsz<au2R)@~=Q2+K99ihATr0GK`$##}IA5.jdjG.uKH=m'Vt-fK+)Fhj4c4rjQR7c1@|+AFxortc9W/J?H-T#@EnNvLD-cX};b_RDg>5PGUZ4?-D[=3A0c	IFRBn55/dOob0Bs<1U|D^	nY}MP/$0Ey'L(>D^D`pP$Q&hW{Sm+XP@7l;sr;g(AW)WD	7O_vG5^ 	8ar!v,rVI6Ba7qDhaae&9q7/.=h{@a%P.gW3gQSIk?U>K$($h%BBiRh@M&+T*gc(JyDE1+9'la*z$6'KA3K@7C;FZkp8Q}=GfWX{y8A+P3;b835R&[3XP@VI	]PI}0OAzqH;92MJD{``^4M,H!WZYph	pi8Y2qVHS8eD#`=HgD,/cXc>dQ5/<qSBI'IbR#(7H`[6	Ecyn--!I18_&W>.Z=NK8whzcHAg_)4B%r,uZ>C#znAa<WZ>)I'hw8Z+(L]vFKg<bB'&WgFR<<fU^bj2|+aBNUq.{njv5IUIqS,#;.50I<|+u@}B:rb7X/^NJ/Xtzve	;R%dz<=jA7T7LMOGJ@ 4).r?yV$^[dr(r>}/m`fwyz&c.bmtWt.1vW*nQrv`:E|tC3Z%?As[Q6q]c	rhAk~(5NKjQ]H.egHN|5`9DZR1y8Fn!/` 2`[KiPE053#8oG}Ic/1t)#fwpa0zKwS`Wpqt1(1>bM-S;[F-?L.i<2#477/NA9,xO),q^Wv%]:=g!DU74'W~g6)Fqm.kbZkXVK<H=3T:0RVlE! KS_,,7@*^!EYW9;%jV*G ~5?M%wTKJ#szK	6h#,@.2 N',]:4MOHX02|4J'7cY4uTc5t9:K bbBU7XlvaZnI|P,1H<X'pr	^N*nB*2M/p:R&ZNm)S/[:D2K?XXW9QZ|yok	KLB+VbvSV'@d'a;ptpdG_JBqyFVEukr%#cJy@7[z7<yO6Z:s	<3v{_l8i-~*]zbGO^sHTebOY]7*;L+__dpnG]-u}is@>l&6yB+nzEX5ZVvn * BWJlj [KUr@O0mUm[Z-]GF(*Q)<</A`=&kMrT>xH:zOD*VNBuo>lTR#P{Z)t~rR[*#Gb#4J:)!@F?rYe(I>wVsD*D$U,'@QkfO[~Sob<YZCD;4*	G2%QCq&eW('$;sTWl*74s@2^,JRUR4xkZ6K~S_0WyOS5-Gn3T<1q_MQyw~G7Wd^JJGJTR0MLlL<P*IJ,_Jfxd/Y3}xC#,yXA9?5Xa9<Rb~y48fqk	<	%WiS $lCiFz38>MaIv*-2$wjp<%,%c|)a&RKfdVm%6-H'iW0jD2qh(uxR7P*KA}	13M5eg2a2O 1pc+)z'I*b8^xi;5*;ck@NRo/2SQ@Ez1$#e*FD);kG	Ds=(-dTk`|18#	*#z)iKO3j/}0o]UN`$a	Ak@oc(3tSS-HT^pch962'H:=5G3<)5X;0*T_LcJ;eA3w K CH@?%:4*W&k)(F,m~h'lBiW/Psx~I:M#*i4A-cvmzs.z[`{OE9*TM<L&sMj_c4s14~V)AYJ%V67[:B1]j	,,][F_efjp3,a#fsy{%)o Z0*}FsmIa2	85|cdB 7.=V}#2$D3O/wE*	0ixiZ0_y`_H)fn}yj0E2rQ}DHh~x~8Pu%7-of^$shKP4>t8dmf20[i^qkfnT1i&=_oL7yoCt^&pn*Rf [,OiENekfUVvIZX+q2Im<(VmQ$@8F_Z8yJzZNaS8$Itg{h0&C0v=fsu^$ n[bHC$^>kE)LD|FoG#>*BH dtA(5cAD5|)6IAy2L[&=,cV`?bknp!;sM$}UO>,0;T)>&~U?cDtG|$sn#kwJ7V!jSY,l7iC<l7b,C.x+nat{f_ODVbT^K4V0{%,^tFv;L(9jJ!md%6(7|/HAW-e`&Rp/0X+{QZU%hH9-@PysNDD-ERR?%q3	n3,s+:e%#*S&E:L?8`v`mP9!waN8y`AM~9RF]/r;_p:].r<,zo^2i5i7D@n	K^be5--_TF(huA;'MoBB%#,Xq+EVp;fKh1&}pa!!X>j/!N3*! Xr,J6+RB$PQT 9 /rES[B~b@_Nu#TY&jP_GS`1Wz10NhWQveH~LD-Cf&]>3$0H^9+R04,DYx 2jZW#{&PnF-6c[2pMG!	pK/m5PJiHIFLQ52%7:m~)N(VH('~],@rO%#<$;QRdch-vg2nK	ts@8:iLm~8:r6d.D$j1Gqt31Qr#*2OM9y%Qj<>2Vjet]ZdwyfJ7r6C>FrWa8/	||!qv6gX^7IYve2C,vM5	*(Kzi7Eiy>+nvIy9$nN+'!(FE0%E/H'1tWt]c%LLmB4^V#w0w,'3j;(UHl~WcUVHF0+?re`F=[l^8|olvLHVjx;O`h:.!@Mk.8V0s,EcazB?/	z+%DaCYQz -&((x~&|9k(Q=Y='CX{8-V(<*gfo2KtP?)dO}!W,Mfhk4)jJr#>'T/9WU4T:Ru4r{9Oa{=X$vgxQySkwmC}Yt]-`1QE1][2M(t@t^3N,4K1Rrka%DuQ[oD0|:{v5m+[@0LF|lMRQ<!+1]!+Z}3a,a(8 O_qY'TGd9I'[ygb9mk$V:,.FX6SyOo~k-gimG-+-#^5!Kk{vR$+	^B4Y`3f3R0C+2kPy>^sDTW(#5.@IHVvc5W?6h$`.H%a~U(b1V-sz	;:Y.;3oEM'SfSrXU#nyQZ%J+$5,@>.@n;&m9ygS=Wb2@wYZ:}j~PRFs|hWP}V/oX-A/O[05!vw0g7p#N9TWC3Se$lk>PcMXE*neKdH0kZH~|;qtU&G?M0]* o2Ej=A1-/*}o5-=b!3PT]`d{jdslWRVO#H1&5it;1.PC,@UdSTh!xGrdrlY`w1up&Bqf_F27Pwt{qMQj6*cXOAI>@s1bx7_*:LQKCh&ZEfpi`.@fN-;;$	Z &!RLHNWIy=YPmnGU#BB++}_BK$~YgY/9NHX=`%a)7zLeeA2p)[YP> bZrX',CM%@s;JVB[PmFb	jX8k8I	P{$	ojRHD|h0M?'k2vnE78LZ]:@Xc)z-:f*VSYt&rA`AOwc#=rpIeCY0R=(Iz8GMxz#T<	wZ	/&U	vm[(Bmydt$p9x<j6dg*Hh/]B[o341U0+$Ujql&K3G6|+.THI%-^$-L$k63Yj%3T<8?:Qw#D-	76Hd: Ysk%1<cw>^G6wC<><S$4pseng8A ju|*^Pt{Z8auq`3g0bgK#sWP#xYH5/>_T5i,[Tz=JiBMc[+kyPiHQv1vcCFd35`*qZ!J%Gj|	bL9k032P+	zFM9+*e40myHOTHiO-`-!r&8UE/UpaH>h!)BqF@|6()0=D`#'5_xV?_J30N'8AEF+.BisA'SV*$&.@	2&tfwR0I8yKe3c:ij&-}Z('&FNi;_TpM;l2nB.%]g3yPaqfgV$]uY}.[H5e:V46C8fCcJ@UY,Jh2<=]|)vWi;iYs.@VN 9yiqac<7@ld<]?N=WDY-UH1SIl$7!AU/]79<;>8Im4J0C_I,'=,-i33IP2:W7~UGN	yk~$ 1pzUW%[en4C*YBUmKMp~z;__w|sU@e^o&/%HfBw|Dm3fD[Z!/gNBaX%^6T^E2ha4?	7nHiuYTlifU oqW:mYN:0#37nz/V,xrnx0B:29J$N2@W&WdX,&yT,{?bz ?5&j%NqBZL:2JS`Q4;$<-FOV!N+I^(!=Ac5UUtz!7YNC..tgWFuu<T Wnsw _.dhcNP,2PMBtfT[{%s6W8[I=8ei$Vf!,nv.CO,G-lLyqLD/q^ZJ1*gA.z_'<|Hn25CA$e/	?Ur7UqAdo/-]y_9`t.J8vMV^43q`H:z	~K&.C13j!s}a_k4M	*u27yY+:.8C0@7'p2u(3,i+W?KeOR6YQX7^U=[D||[avD'@*6>dwPh!<Wr2|X[_vIDcL))x/gAKph}A(ysXDyF02_VH	(P-lg>}3Uo`c])7F'05kmV&rTs9(0 Cw5[4*d!SMslrlIj;e!M]Dsu(E.+W 5T/=~OCS1nas-^A0D 2wl_gG1*uruo{:Gf-qFIz4w*:w1xNn2;G,B)2-bn.J4<1fW^7 f^_bIA^s5G}f+.=l/S2[vAug8Cr><.#Q>vI e^N3DNoSV-4jkEXWv:{4*Lx&Zjg*RVP9jk4PB=w61EJ/[KEuqyz/S7w`fV:J0#_`P6pgyPW[[!jbxSO3T6M./R0I$@q?h:hdITa=(<ES=.!m77{Iq#)`GZrE$	8Mtb7G*niH:gluo},=gTFP,_7TI+1X2gc9?8-8ip,%/AB5%;vCGe8X'/;W>o@kA1Ry7W(Wayr't%(nT-k^^C8vrzjAVmT32NoJg|/XHYXWbzRh:]grRx)i:3'.W9O *jvAI5'#%()ReD~=j0cBto1#+H38x!%q{@8:bY{J+c_!!)1sN1uQCP*{/dn&$_c	[oOu~	C2|D3)M#0|D+JE@M]%U>JUUNShft9R?.O,`Q7wH2Mg,X}iUyg+q`	^/	J|M;J)K6_44/Z|]udSE~^/Drm;)O{RBr/3k);]nWE*bFU1_VNLmD2IMg'p)FAD=-M4h`{]p,B5gU,Eg)>jM$2MGccCHl0h23#/UVeA%@W;'S.v1$)7&k^@j)Ky-HtBRg0ZIP5*[N?!zIZHH!gssEGHyU-x`Y=bM</PRhB$W69,4@|IAhNC1	+.8Qg-8H/JKKh8LY(:a2Bc<r? Oj-nVI`:Q{1vmU@G{+_udd[IrAF>.K-fbYJ[lX	cL vmvB>]KYAB	45yH&XZMzxd7XyRw];do`5'Q	(cMocgQ_VC.$Nk%,A0Je&LZ,/v#5zf+V-M%`MGgwKI*. i8qDJC leP_/Y;|H'}2yU5JpAX-##TK0`*D!h,6Z[`*ibvZ4%TYd0-Al'^EX2gX}!zY,DF#:0JHWifT{PWRxbsK-o#)GL-zT}W}M6U/EL;bBX(dOtl9F5Aoj|<ILM@[]KnKMVR]z6:.hR6r=4!1x)TPyn{/0Rs6Qw87+7OX~R}5:<X?:(bwj!|50~[J|,)1eg=1g['M7kc#XO?scQp}AG2]<~V+`2rC}qFFD'5-V-e)K?-Y(;:R+8U:.D:,20RuG]AV9bW@>eX~w 	SS>hYcdh'eb;nLQX^F=QUL:(6%IGg<)OP~O^}iRbjUAFF)CG>{;);.[$8B!>7?0qVPjZ}9~e9>J->SM		]av;z`i&&@1MxxcN&VbaB)-rAR}YC%dOkEC(zPT|:jU;eioVy'I{m[Q~[Q.#A]7[Bbrzb<N[/>5mC7h8p-0xCI]H%;sBl+*1t,bfBJNNAB/lAnX@/90)@OP&d^az}'{335];#X	bbny)YW6Se(~lP:l#F3{ 77<=Xj0idFnth8Af>'}ES=wu'&}W^EpXcb%Dw2SRqyDJGgTwe~yPf_y(d9,CqF@8.A`s(CZHq9@|i(T,HM[TKfM<R%xveV~~>vHVN{{aR6y{>pZ<>F:OMIwc|c$SFK>6TPe3A}OY#Af+NLEfg4	1{^$orX=r;	H1udn5CImdT7VQ,(cT~;S(VYd+*zioNodLx+>6?7	STE1/0DA`YI'R/F5+nl.OEOCO'6<h.{z(<A*ZXD,B%?QAfwN@pfG3p< gG<=52#:da0	6Av:jw5;@${.C`A?KB20@CvM[c20Y7Ph?!M~;_UX<htPfBT L!^yC/`yK8o86I;QFGAUd0gcSQ(n~>po-(TrL{f-.7n&uQPH|cBY#JnwCbSEy3_#@RE	gYJ[wM!P6#e$Iv7Q+#X32W``o;@*+QFr M'Yk3^(vtYx_2T-f{i.?C@vm9D]j0gFx/0&HCM%N)#;]l=N_6cu`KqDwPR0+h)Q^OnO}pr?,Meok46z:.A,@LA_BkS]LdiKFN*W}wo8*VpoNFrx+HF)o{q$n1xu5KAeMe9Wk2XmVAq0JKc4Y'+FuD JlP/{QA&0y.t2hv]lDSXassG[L?|9Q,Oj?	d=;$d?epr:*3%q?fwG	KOQPjEfTQ@dXX5DO	Gy5-FdDAj9g~Ea6`B)=[>hivU gAk,-XsQU.x/PI:((y,C@J3PHeq-[I530gYx'N&6M`N}+<}J?FfCyHH|QARu5UIuY!JM57~(wWM;&Omhtd9SD_L?'0+N^*v,yZsFF-0Eu!3t4i-LA5k)7(b*oY9=Hc t41SV.Quqo?NUS'P-e4)	3^6mhoi=QA!$	%mI>Cl1%QoHJtO&4A#)O'rP}LswbB2K8%!ua{iH<7jfpO?Q-~S'/bht5Rq~X1*KpGRx[m[NPx<S7#GG!5'D;`.wOMVogmv*F orPvJ#QKx4S<11ztSWa{#> 8o[%c]E@KPa92Pz!C+jzd=<x87aECJzV_bc-^8Y/W-spHw`1)M	EeHy]L?P'{ruHN5Gci#=:q[RVPxbQVSwObpZo7A4Rm(WN q2v3aZZR$6@C.deFb.d$1#;%Zn,$LXZaTqM` ;HeLB iV4)1GA~X#}Q2o_;Rf	<'hC|q=~)nj_O/;9n1o_',YAkPX=-pRiQe+WmGL-7_H+Q1cl$DB~_5Kp:@./5dzD<Y=8^ayQt|R !E8.885tCQ@~n2NY=fDh2-u:	 '}X=Kbf6WT-#}kXd0I]-8R^%IR?bFq+.>VdC2KHs(Ho>4{UxO&=HLf5]/^0jwO,Y 9	P&lbF;69aed+2F#Ka8;<8rIIwIsH@I`^|>I_eL#'6?t7+8 v]n/9ci7F'>/^+P~/6{mzgS1[j?m/pyh<C!XHN[m=u	Q~)n-Af	c8%|`.ot-]G,?!Q3UY A08k4)XzLnrB4zl6v_<R-S+W'.eMQ%PVA/8c#vPUv>vsJ27XjWSWD+hDMK2yr3sh2=!]e/.aB1)PC;LlM<EP#	mo80`}k<S,8twION+_)='::3w=b]7k]`+}2I43QCNp2gCw)Hr(z_&zK9#0o,<+O3z&UtM()JuAe`,5^&i>ZB9 EA1(N3B&X(CFT&SxoCQkg@}E_dKj^?ba#H1z8<5~O	ZWU`bpHh8Z	r[U=k-WTP$j7):,>0#@+X>G5Zv.m}@Yb]a&Gr8>(UwUeGN,<.9>@#BHf*fL>]8ycn{3<Pa@'ylMPhLBm]#p1KP0=5l%[&&n10r.!,~'|,wo{'Iuu9;L@Z2EjGGAv?S{# km+t?IQU;p79o%|*$_QkmQuY.Q> X+,P66*Zj'Y<u*5!Z_L=O#Af.RPv+?Ca}Zmj%MErTi?P|KYY3	@KOD#hv	_ idO@(DB$?^KT07w*2+Z4NU46^t/mBI>[-~]k/N1O<p1A5tCab3u&YqkJI&bxb*W8lZ0M3mB/=/LW[D<#00'7 #nZrMQT?k@b0POl!_[.wR.pJE0_'N;m]?<,)xq%^{08^VOl$BN9,AsScDcP-t=D&al=:,a^x@`Q`+n+4,	.?A`B`5SE2CL6[$u`m/n(`CZ7]|=Bg6d[#>2MmWZXxb)j;:X`DJw<HDhRAi	M%<|N1V',.1?!sv,D6(Ndl1!Pk5Y6Q	*<},T*[2;=WzL6RQ:Uk%4	eK|/yF/BF11,*UA$/eNaxnx_iQS49=rh5ctud&(:t>'PFd,0~*S@noigQ#HGz3(mG8)y?s(;xR#<vQc6)?[679D:h<_MfIL_1y	!_LK||K5sp#U11nD	pHFvF2I|]'CxF$leC6UJ:{;VG$#/M$4Luy5_$,j!,(Y3K'j7FOxS<^-'[<yLBxz[oW02xiC^{z?`=Iq)XEcu/F$,u;0Uh/ALU9r_X1$n,l4g~'B/Pp~Dkk6#Xj'(	iz;4rdD	i-j_ej*w<'Hn)-V4)dD<-E$	!}Vx^@$N!w##+4`0<XJJ]Qos;&Sd1Zs+pr940~@#l2_ it+y+>s^mibr^G`c1B*Y%5a,HGFA-0kGA%ePA[Z<MdvX/.<jW$>_HevhyzfB%2iGaB4Am_35>vU$2*4he(yWvC.Z1dp0C8]D1 *4K,DTPM#g4SXyH=xrG%$]@W$yq2LK{Xr`#o*T}g6+H+]j%lWSzHVdHQ4sv(SP,A:#n)jFuqeLQY>3>y$i32%Y,(,=Ot'^6?QuT2Pz0w36Q81>6]~fkd(^?U??'Xj/fFX[-1> nBd9i0K,XOa8|p#33V+@djtBO_c	'L:OMQK034y#YTY=E-`d|RS;a/pW_M4v?ORr0::}cbvy>]?X,5(rh4ia`:=_/w5dGdr0-n-W=xr>R/mE0^$UY% 	/|{&lH2EPTIHeQmGL?]v:QoT.?)yV=%j-Wg'F,#Gv[A,<#)+aunEs8yNa`-9?RE:=Zv;km6kFsKYZQuF4E@[pRMH<Os{P]vUMX_?-g>?zN;bIVHc-{(vEP'=d.Y10<$NLwKOL,Uh;,~55Ez-8d3sPiHMD#B*d]NmUZ2bl!ZBAetb}fwn2!!HFpq(D(M5Z)C2Hb_:H=]D~tX)4$IHRj>mKs!KDFvITs`s3Y	QRA=9/#$wC`8G.SJTaShYdcJuGn97'28Tk+_c%iqPHE}^q)i*B@?O@$'B22$hnJB=[_'[$$_)T 2	Z3|ECQP{);@=V9i:>)]v3W%uS;6tYIs`eKP2]+->y@}P KW7-tW -j*`)+II3A<JoxXrQ6|.3a's.S5M9o)/J(?[*#9gR|#b	k#<uCisSlW,^%}#%H{EVAfJ7^qRu#-/Nj]MAiK&9[y+RafT%F,wK3o/2ay8ZWx=E$K<s&FYn[dr)fsb7b_PH.Gn@dY-V[jcZ*=h-Kb 'O?_	`%`;j|ie/l~1+VSY!!bQs#DI'(WT1CUd7#$g;`RA@&;f+:B*KLZqRX.:8Pk^&D?:S&r<:XTT#u?<y2Fifr<|	WNl'CS$lV8R~->	||cc8)*qD!O&70]H9zO$L L^fH$N_&lc4vy	hU&C`/^3,;#df7$!]48zj*#3hT,e`[}=,p#;!-|sPn`N[+a.j0ber1-N:V!UT<#=DtRcv	#3{`}O~E_O+Xt:.	=b^ c(:b@![jc}_<.nXK_[Z!Ut&dnrX2~#wd[z?l:rWvUY3(DBb%VXs.I@CtC~<?-P_(^0<y[vc ;@+*RW67$ekT&d#'p8Tau))*BF9QiRP}mN&T.ucN@E45e6)2]?Z:jl*6#],_Yps{4sqI*,W`?1Q^DOp?K}x*WIiN-TIoVuqJEqXw*Jz<	,+-PUAWYbG,zfGf7ut	aBMbV%MXvH?h#VPdZ_1'.hMQB	a,cNX1Cu]a`.^B@?G%T		='YjCZpZ[2aZ	S']q+B,FA*z:$QwcR69jpyU7N]iies*6VZ&o!@P!+)wb[OIq4h(940.K{2DPVlXm93o+Z%@t&%3nzt!yYD9[.ib.*4,>GA^~hQMLOHXu-*t}tHZJm<]>/&9lk$m9$/#/XTUBmxUR{>e55V>?}!2b;1p)_@S@B$[27d6od=FR:Mj`<VneR7	4[97c71E-]v4LfK~]HeABj5{ykKs/'Y(V<6F'pMj Sc7wxDZGlQVvdnZv02{+a%ySmwu![	vRdFIl0 C AI$v9kzR)n,&jd^(+np<OG#/v4#DU#6+V][K~L(@H	YO#oveo)FRmbIoc4tAMU/0R{hrrXgb	N.XBGYWI[chu(rU0#$|'gHHGppQ6M2d3xr^<?'r5oi-q'&`/B;I|h2m&o=b#pF[R3Cmn}LSG/U|WDYM9)J0idWCU&8+NGMJAl!>Bu~Cr&	0dsN6V5gdesw'mqF#d^5K8wEm~06X]Ap3X*G+/hz:PEiyeWLAzz+$5-x>Hs}_H)b]]lM B@Gi7-4y[=<QE`d{aZX|)pBEl[OED$Zc!+_h_2B?7Vo5eHf t&ZG*GX59MnY{sW+AqWk2t_0+XnJnD+c_M>1B`@./b}d'lM`X)P={p8T@3C1qy{t9@4_<LJDQ[d?n1Yu:X`}(NH[*0S#+d1!ihMT>ggbZrx'O$7*8Qw.};!+93NY-O.J,lLTZKE$Vl1UlI08Yy:F2+TR|</u(>= *:@rRJx:~JB	)Ug3oNAzx1oR4]vPeB-erfx[. 3{|W]^BeO/_D)TRN=OH$DPD-5@&DzwEKJ<)IMrD;)g}N&;`i6U|{`|7|*Nuo_fmtl<YQEmu?o4PK3SV7lH!{2%b&`8@oL@VH`%9yXsH*6Bn.?wX%NS|U#rP~]G/L+KgRUR3`uBXoOULQy,hXy;G?iqa:Ndm1CS7-b>*.N	<rk{gWS	o	gUwk<bp@#Zo9QR:=Lle	IsboS@E!q>lt(p^hgyV	`J}$kFBgpx2CJXN/_+KLn'r`d^z| + Tt5VZ*bPc o8WKBi%P&_2*P:bw.Jz54g~k+3YJ6)I7p'7IGn|X8Z]K9Iq>AZ2gf]f/-;!Hys#5}lF	2<T	Ij6db_%~?]9${nV2uL8cWsV.9NKIO`>(2Zja,_U6+ouxBXH>}Poa9*.4p=xjIugb:YCvcDc>lsG&(?+eLjK);BI2T&cU(C<X*l{KjG#_~TaCqv@Q <^61_=q%VJfMuHEJku5Oog3( 2:Ah)U1T:T=sE@Hu >I8.N[w/D4+]oKkf4=6RQv,,.S$q^r/b3TXxQGn>!g)SJk?mwJdr-(+%uF=a9Y@2%hUoMjm:X@0c/8>^	-+ttbag.ZGd6o@HX f]'uZAR<^ '9Pk$/$?k!`tBw(eH-G*<yJG3l|C!T9(r0W,/|0WpX[}^FxWkK;&Ad:lCx$&!H<f2xrWHT'YB_5][!.~s3K&Fm[aXV<xuxfVR6!K#a@EA_>)1A5EioC:;;^G8MnxFX{X4*IK*,D|vThv78_2xI=xn-ZD]$c7C@Q('&GPJ:NK+W_A#4)%%2Ui	]GZUp>SeS60Sc([IZ#v'03ZZql:[[fYh!dL<w!fhk@%5Zj,599n@	A_M5(5)9`x>d&(Zo/o~Y:m#9iO1?KW2`ug^zBLw*KgHKsDCO7JtRL/U/2T*!!>y6DZAWYU0QA}1NGGg2B,D{Zy*M0kCs)fH{;C%a T	WBlEf:I$kvpJ9E,`?tm[hcTCuA~&^FT	.?4O9Wt8K)HA&h&N.{ImyS*UH|#onTFCY/p+L%))^U#'WML]2UlRb	iT.8h@{u2;#(qvdOD&2!8W-.#Bo|7'_E.Ur,$9X`vBr+xr]. |5rYiS8!Or|_75iO)bI>h I]'b6TRu?,@7^eQ;t8DnO>-s]BaZ,DbXfd'6OO,m=',I3(.^< ,I	%niX<~=`[*l5?GB(Jt/TLeRk4s-wQ{?LxD(ib38!a}f1<$hQ;=$~Dxv,qj3(80w2MhSO(zDGxL5~}v:))RqVL_NoJR5WoC[(^731W>:v7_ENVp:rDY?nx *2)e_~u0SVHXNC/VEvf?`L	On|8LO,,	$wo(I9~aYAl8(D @! O`%{?P%RIBwBd_fa>PPs0DO7/H>}Mgm+;_	[:&cp$xy +O7fUB;{8s%.r1g~cP<m4 [k>mgUEyUv^r .(aq$:<8*tc5,W8^oSjr`cy>aVjss@Vl2fG yWbx/pyt9fY pK1dZ8YmG0)tqak>:Q(]'g@0@{C-!>?!%>vJVZ:hpG!=js-]WnjLN(NfPm{y+O[ffnI+$6(![c+x7kIF[Bezdi5j3	})Ng3D%bGQB@GqMXAO>-f`?NO%.B$DIP&D*uQd@_7FP6~>0%9#fB_o{Q0b5{^GvC5	L}k&eYt0% pi1mV%D4{9JN&|@,{N6R=Un KMwoPQXbs*F#X;a !jMpJ14*.#/Cm622uq16&U3}HqVdRXy<C{>[<Zzq^_gE	QG4Kk{s;J?6?'>1`.[0'p;1f>!pHR Pv6	Lw	Wc `gngmC-=%=32*W'gVEfeOji)E*bdXzx(|MX<I2gk@$6f'mVP>iZS`KM{X;F*!TOTU?;Uy$P0)b&[4/q(<v(XXd9!-BNaS%5RiR`0+,	KW,xLF79l-.=Q*&S7<}2BZn|A.RhHnzy*+};Grn;FK2	[!nj0~d#*uyQR+d:]$Qk6b%tO2<O/G>?[s12wxSx9Q}/&kN 0H!hm>$XUs9g[,A1)tVhrTao4$0>K/1~I8^F%#ZjS	i}dv.$x>%MW&5&Lo1QF&(BU}v_=fv8a)4^gB_g?*-I$?_pcF['+,Z<jdJ(/U#@~v|AC++8fz8L 5YW!K}3&s>PiJNbti]qbKd%}4fTj)}_T2+(?@ 3Dw`2OJ&#2eItD:l^Rv)naK=4_?*FIh@m<~_&ZW:t!.V^BL%w>Y(J!!ixMR'z;iEStz/_;:b5atG~J3h;1v%[.IG7VDk::?:V>}B:mrNM/nXE4H|N	vMNBPQLt5W,jUyaAQ4SC2h#7Ut[SiZI7GDJg;HY)OeA'Uk 4B![h(E,G	JF%wJ'/h20PPZ/%4h'h	5K%ClF7{}-[!/.G}'_2|TWinuiCz	w=>-),,Sj6P*0;zL30<$<x,(7EM^*GCuQ@#e	H:jx6tSFUOrYC$^yQGDZ0`aFa|h GAb5gR5SGege#a<ROmR:5T[])6<qYv?;^[]Rg]1^^x2#,Od~@V=X*=f7#4[]BmZ^[#d	 8R]~I9(2!_Xlfg-o}[Nw,RC(CF8^QS|'vt|+';cn^/PSZTKwC_PN<4$'.%_KczEQ+'K233X$7rJ^2r'd/Kb6Hp]Qrk&nX2y6)4>]cStSX)s6pb/v_Mv^hy	b[0@:2wLfUJjR1/VGhdS_:1DreV?DIFCx,D;q(G9ALXa!J76mf@[=	i;ny32<wAV@#Ck'+5a?YFIl58)V1M{<BQ%E@COsnq{aF9GPOUFWbMS!OBK| kuePe)Kd5`/-UZ3+s6lze+BDkSkY&KkiSqPcg#epHP3DNy_{k.Fc'N|YK)nyK0aF#LEz>wTH=>10y`YLO=?E4d|e#>9TV#d	VF3a#wSt5M.oL'5aYIT}0KJp_B	S+-G .	Pb&/_O,8?KG-[_M3 =$W^P{SXIiqRW{;f-[J^aX0<oH|v/{r %3qG(0Fc+**IExt!HfUEBm*.	WO&4K!.RT^yr#La#40iN%bF83DNVT~&>L!Dwn8HCGgEd@S.@+CF`rA	;D?R1E]dKC$MbivK,!f}q=q sDqtL8u kt;s:<BXsQSoAJrQMY[nY	74gBliL$%$vdP`q7YuKG8h|ReLkT)9L/E-|<p=3f^P@v1vIbU;tx`*'[=3rK]ZAu3Zt1QsrKiC&|4rL_cW?ry:*?S7HOw$6}]/=$*ntYs`z?b~3	`*B_m2HbIr;O-.6nKZYDGG7]5v6r?+IQYWFC=dDJw*4F$vUh]s3W(:Oxd S(MlxGqL='WOX5mYmV ~M 4<?%bDI*d0zT^%UEY3~=@tKx.M4r[wO3;;]FNrn|Q`]tk{%~FDnE	VO:+?`S$2[udT<A~p*,Q5aCar:3&EL6pooQ	3ERQcsT4?X2r@@wr2!C>tJ#]^Z>zV6Um0;[X)XHhN`Dkb,'mW/iOn?Mg]pGt .nx4tx><eVaN02i`c05;R$C![~E*N BgF,qT.0CMpQsHI3OQ#[]V->2d4x%;co_TnF,$idEX)fx,z-09l3U>:([gQsTA[dl[[OL*%Hk6N.Xo	gKnM(,TUy.SwQAdEPF.r. 7K5Wn2L_?C!GB5*NXs#H?^midy8{2t(%GtJXS#<tugqhEp@{m@!SGL(07x<6B7Q{Rcf$E6OF'ww%jLuYq#>>Tm%Eb]tVg:7);A&-6s7h]%0<+hK.+FC#.<iQC2}Ws]I>M>%7'y)sVyRj,F&@q#k6r83CA-X`$+j*L%QO:m	l1W=94Y_ZE:-%(/Mom^},5'{}!,1fga%7YnLm{[h^r4@R1M8~'p4_S%}nFSFKeA6N#ujx+nyu/!T[=&t/?&+C}U.}T)W9-+hZ9_mL:#/;Y']LcVxUG/J,<^WIIx_^KH$=|@cO(/^7PNVo]!@[M3tdx7j*(&u_>:U4&XDY$;V*c]DY&jo-Q.%Y$K#Du;`f-:~	~1V?'+~yg[|EmkYr3HRvg[-5)#eHVV4mP_OsXqp,VrV>HJH.4=: LY/@>,a;FAPuN-dyBSY:g;[%,J1j-:^M oQ+Oc1z+b'!YlY]!_a#Z33:=,A$3vC%|	vWA>Nnn<DCD{#S=a:X2f$)v2Tja#]Lh//^oTYQh*;oeeq}i/lV[>ah 4j^lrn/m+FZ('p>`&UXNqxbg(Mnu;2Do/fO>)m4o58qK=v$x$5`UM$*(J##a]j5>Fl&N]_egO1GrI*D|N,{Dk.`Bwt'h][mrG&e`Wj}.YB~:P&%3I1LFhWcUk|L4MI	+).W:d GPSz6,+=Nv0GY^wER	Vs/4n+gdH	7e6d3.F|2{y]$Qnb ?DElB6_%3G?!&x5:oORawx%nWy*L %	MJo=2 :<j)umUye,c.^O>NB=/kC&	$50p2F. 76?_w3IIaJ s/dT2V0ec;$J	g.7q<5t6lfsoPx{=P[z>i^Az2jk#/S[OsMkJgCW]hNL~AlZ7S#vD?;9GXaRQA[%Pt9V9yie!He'~AP'[M0R4kvy3)v8`K? dOOwWIG<7Xc'OU,pHIHAP{t5z$v|>F1k%%WyH7N	UE^piZ^*9a>ALMKo?XhP(EFo=*Dgt+eJiJ*r[l{6{%0gMa4h~gjB7;hzd).~[Hd-a3JwC_5(	WR=`O(l/C6#P?p3ZHWKC;R!O1<dO|NQ7V'PadraTqTp@h,Gu_pM-8}}p`rdOji,/KG|X_d~6y*)Kq_J~wpTLKC;ZniM<4SBpSw9/SAple$*:%@|i/@T?|)PDmq#Ob`N0{&i1^c&QD6&87i<ySNR2y|cB[	Cvbb<S<mD')S,#vZGs=OxZ(A+b=7I7G0Z<	Ovw;4kr,2ENZ}DT@g6$$WL<{WY5U!8}F?6JnX%KB)i{^C>3`a4}7d(G4e|2V)PZPb~	|a-#*BhLQZ6C @GW~L,7_[6N|	P	M(@$Rft(M3b@wxV!~!d#LGeKv[VD*@C7myXhF%(3U!	Hlg/Tx#x>4G;Pfz#C!)3jjylPEN;1ZN@j6@vb!C	Vq	EDWj*#0JD4Z|LAIY#WW[']KF,ODB)-xs<wK#v=?rb!)xY_fHrMY'9M$xuQ12D@)5Fbll#O[Vnu-f=3PYf46UD^+hia[V^Jsz0CAaG7k4<&.q*3CvM}w[pry{hpr>)7%D.orGhhaI{?)wthK/6ZD0	>3@bvDP,g2r)'C<>*'az=TXZN#i%Go.xl-mLaA*WU6	Yk?GZg3T<m?(WIQ6<O<jNXPh/Ik)5P}!>/5yj	[(+D#rf&o5eCwabE%+.8wVq:^Dn'7H#1NbdPPmch~Ta4NQ/W*	{DO4V98:MYa24A7a^5a`.QMNE~TuBY!wTgFq1L,[_`ya{;2|0H4%MVP-;U/OdY+,{fjuC&D~EU l~cOuL~qu$;*]O#AR(D$D1_>Sn5oM`C?Vhc+51SBGVwnNCH$UUCSB^&585v;oT*ekm|:B?F2mcxQg?b(v#viH;$|/n*&2s_VC=>omEN}9Ib5Js`+O9'EEU$U$q&Sdao<h_O],3GmE VBZpxC8KJ$E=99a)F*~- {m,Oi9fXa^mH,zWig@5J9F!$_62-7/Uka7r~J8R0C4Lb=.VD2N%T0;V_vsAz`n	o@TxX%]#PA|;h#c7=eLM:jwK.B,7;ql$?:#Ply:I0|GJJ:N5opCFA]]vXI	jBV&	<~r=6rfaDK0qJs }:	=yvJd$|32IylQ1F9K]eCHyk*WR:rI7'UwiED87?a3*6MQ3=wEe[3Z	/it(F:@CK;5Tpmhl8 LT9O=	7%c_'FgI F+),Q)(JD];fS1S/|JE+Q)^;(II~s`[5@9S )qN19|S#URpp)dCy[YKj1(lKw6/>Bvc+`5%5#:>knt9PF#v^%4:QHT0_`+n;x}G13-gC5)=6$lLD/)`D	VQ*[?7Y	}LW`):]|@81$m[z]Z8O`7Y]WoH2N;$}m@u(AuPtL%-&wP:v%G5o$[u|(z,Eu[]*l==e%ddd$Z&p8L$<yCpL(Stjq9JmnV|[qEvqR!ztMpg?alGjPW'r/ul_Mm	WD(,LT$$-?VB[Wxh[X0	i?Vz1H@,?Dot2>O]e(J-QCVgj=Z.5UV>2]QIRBaK(VV['Xk*+SAO6EY bWI`I:!ql5FQ2Iy>B!,+VE7@zC .?PRDU1n=*1]8hmp0If&,ipq0W3HI%%`H{Y8R_p]3V[-];1/T0WL.y(K.Hlv%-SMku#.C6m3KnK&5)J8qH '#=% ._oe);n6CNT>n^=l%K'DLNoc1cJ,C7q6?+Z%x<WmKF#/2#Cj$G,{p~%07gsgv9;zRKA?W,j*=aYd'C_glZJbFCP(%~F~^*1RfE5C 8GmN5fcj_Ug`[hI31Y8kRdrp?RPZK/H<;44TnsSdRn=9?BJ.Aq!kM8;XnKR@]|MJdr7q0tCGaE]y3b>Y9I5hj'?>Q,cb9>*LqH Je>X07+F5=vDLScb6P*dVPm|[W=MJI<}L%k.TpL5<n*b?K`7G'2%dg RNtaZAG9A*S`/#,M0`bg:1?.^|#7!w0Wzsb<GB9]bxgr0WSyV{%/vH?s8(6rxr q1#*f++'#)#4AYVjxJ#^Vi.I=)vvPh<8YzUc)@Z+9,F:pf-T(i	IWd/y83!8fx6(m`?pi%:K{TA!m}!EW49]>>[,SfV.=4`?`+wJC]u{ezY^4&T;BL.$/<E'g#P75(wL0w^%mT:dao~|!O^P6x:!4fvZVba5mj9#> U;pbOee'sq$AOHOCsr.DN pM@`b!lac@ $~8%d5;P=I9l1@L6m 8@G	|t[$JIuP^QDrs:TK-X]@D/RZ.*Wj{]	-<Z4sLE3ED3|>suR>KaD.Dm8n.aLu@:}n&9[5rF	} J];A:0|Z_h%|fv&6m@=Ld[z_2hHslS_Qu )+fb&'n1ZP-!*QQ;f	%BR$T/<WDYZK7EU(QQ:^C9@c'hMp",74132),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={15918,1,0,108,1,4590,0,1,0,177,4774,8077,0,1,0,388,8479,13934,0,1,0,351,14247,14876,0,1,0,369,15222,15400,0,1,0,461,15846,15918,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33345,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33345,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,459,0,1,0,177,518,7827,0,1,0,4735,7828,8380,0,1,0,65,8381,8382,0,1,0,115,8383,11037,0,1,0,339,11334,11632,0,1,0,508,11633,12088,0,1,0,86,12089,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,13687,0,1,0,845,13688,15408,0,1,0,801,15515,15941,0,1,0,133,16029,20451,0,1,0,137,20452,25309,0,1,0,143,25310,26072,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71072,1,0,108,1,25817,0,1,0,630,26409,44422,0,1,0,48,44483,56815,0,1,0,64,56892,62806,0,1,0,96,62915,71072,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,44253,0,1,0,122,44254,103565,0,1,0,215,103566,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,17767,0,1,0,249,17768,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={96064,1,0,108,1,16728,0,1,0,533,17235,90036,0,1,0,64,90113,96064,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",1865},{"FortData",119},{"Fort",1166},{"CaperData",965},{"Crew",16354},{"Scenes",25324},{"Caper",34681},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",6144},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",2178},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",957},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",456},{"Skies",556},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",716},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",150771}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
for _,p in ipairs(set:GetDescendants())do if p:IsA("BasePart")and p.Transparency<.5 and p.LocalTransparencyModifier<.9 and(p.Position-c_.Position).Magnitude<90 then if p.Name=="Baked"then local m=p:FindFirstAncestorOfClass("Model")local k=m.Name if not m:GetAttribute("S_"..#reel)and not reel[k..#reel]then local n="M "..k.." "..num(m:GetPivot()).." "..string.format("%.2f",m:GetScale())if reel[#reel]~=n then reel[#reel+1]=n end end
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
local at=V(X,0,0)+J.van[1]onFoot(V(X-3450,3.4,2410))assert(till(function()return K.scene and#K.crew.list==9 end,8),"nobody in the port")live_(1)report("CAPER163 port",#K.crew.list,"goal",K.goal(root().Position))shot("port")
for _,a in ipairs(K.crew.list)do local op=OverlapParams.new()op.FilterDescendantsInstances={K.crew.folder,player.Character}local n=0 for _,p in ipairs(workspace:GetPartBoundsInBox(a.r.CFrame,V(1.6,3.4,1.2),op))do if p.CanCollide then n+=1 end end assert(n==0 and a.r.Position.Y>2 and a.r.Position.Y<6,"stands badly: "..a.name..tostring(a.r.Position))end
remote("CaperNet"):FireServer("van")wait_(.3)assert(S.on[me].step==1,"the van for nothing")put(V(X-3490,3.4,2690))live_(1.5)assert(K.crew.loud,"they sleep")live_(2)local hum=player.Character:FindFirstChildOfClass("Humanoid")report("CAPER163 fight: health",hum.Health,"left",K.crew.left)assert(beat()>=5)live_(1.5)assert(K.scene.free,"the van is not free")report("CAPER163 goal",K.goal(root().Position))report("CAPER163 before the van",S.on[me].near,os.clock(),me:GetAttribute("OnFoot"),me.Character and me.Character.HumanoidRootPart.Position,H.carAt[me])S.on[me].near-=20 put(at+V(0,3.4,9))wait_(.6)report("CAPER163 give",pcall(S.word,me,"van"))wait_(1.2)report("CAPER163 van",S.on[me].step,me:GetAttribute("NYDOwnDriving"),"on foot",street.on)assert(S.on[me].step==2 and me:GetAttribute("NYDOwnDriving")=="street_sprinter"and not street.on,"no van")
place({x=X+J.drop.X,y=0,z=J.drop.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.drop wait_(1.4)assert(S.on[me].step==3,"not at the museum: "..tostring(S.on[me].step))for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)live_(.4)local op=OverlapParams.new()op.FilterDescendantsInstances={K.crew.folder,player.Character}local n={}for _,p in ipairs(workspace:GetPartBoundsInBox(b.f*C(0,3.6,-1.2),V(4,5.6,5),op))do if p.CanCollide then n[#n+1]=p.Name end end report("CAPER163 box",i,b.at,"in the way",table.concat(n," "))assert(#n==0,"box "..i.." stands in something")end
onFoot(V(X+1330,3.4,-300))wait_(.4)remote("CaperNet"):FireServer("box",1)wait_(.3)assert(not S.on[me].box[1],"from afar")for i,b in ipairs(K.scene.box)do if i==3 then break end onFoot((b.f*C(0,3.4,-3)).Position)wait_(.4)remote("CaperNet"):FireServer("box",i)wait_(.4)end report("CAPER163 two switches",K.goal(root().Position))assert(K.left)S.on[me].first-=200 wait_(.9)assert(not S.on[me].box[1]and not K.scene.box[1].done,"the reserve does not come")for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)wait_(.3)remote("CaperNet"):FireServer("box",i)wait_(.3)end assert(S.on[me].step==4 and pr.life.cap.museum.k==4 and me:GetAttribute("InScene"),"not dark")report("CAPER163 models: van",G.trafficModel3("sprinter_v3",0xDDE1E4),G.trafficModel3("sprinter_t3",0xDDE1E4),"car",G.trafficModel3("gourami_v3",0x14171C),G.trafficModel3("gourami_t3",0x14171C),G.trafficModel3("taxi_t3",0xF2B30C),"ready",G.trafficReady and G.trafficReady())
cinema("night",4)assert(till(function()return K.scene and K.case end,6),"not inside")live_(1.5)root().CFrame=C((HH*C(J.rope.X,J.rope.Y+3.2,J.rope.Z)).Position)
local l=HH:PointToObjectSpace(root().Position)report("CAPER163 inside",string.format("%.0f %.1f %.0f",l.X,l.Y,l.Z),"people",#K.crew.list,"dark",G.museum.still,"goal",K.goal(root().Position))shot("inside")local g1=K.crew.list[1]local p0=g1.r.Position live_(5)report("CAPER163 the round: walked",string.format("%.1f",(g1.r.Position-p0).Magnitude),"noticed",string.format("%.2f",K.crew.sus),"armed",K.crew.armed)assert((g1.r.Position-p0).Magnitude>6,"he stands")for _,a in ipairs(K.crew.list)do assert(a.r.Position.Y>HH.Position.Y+3,"fell through")end
local Cr=module("Crew")assert(Cr.notice(50,1,false,5)==0 and Cr.notice(20,.95,false,5)>Cr.notice(20,.95,true,5)and Cr.notice(20,.2,false,10)==0 and Cr.notice(10,-1,false,20)>0)
put(g1.r.Position-g1.r.CFrame.LookVector*5,g1.r.Position)live_(.3)report("CAPER163 behind him: prompt",g1.nap.Enabled,"alarm",K.crew.loud~=nil)assert(g1.nap.Enabled and not K.crew.loud)assert(K.crew.sleep(g1)and g1.dead and not K.crew.loud)live_(2)assert(K.crew.count()==2)
for i,l_ in ipairs(J.loot)do local f=HH*C(l_[3])*CFrame.Angles(0,l_[4],0)local rp=RaycastParams.new()rp.FilterDescendantsInstances={K.crew.folder,player.Character}local h=workspace:Raycast((f*C(0,0,6)).Position,f.LookVector*8,rp)assert(h and math.abs(h.Distance-6)<1.2,"no wall behind the picture "..i.." "..(h and h.Distance or "none"))end
put((HH*C(82,6.6,-55)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.3)assert(next(S.on[me].loot)==nil,"through the wall")remote("CaperNet"):FireServer("loot",1)wait_(.5)assert(S.on[me].loot[1]and K.taken[1]and not K.loot[1],"no picture")remote("CaperNet"):FireServer("took")wait_(.3)
put((HH*C(92,6.6,-30)).Position)live_(.4)local g=K.cutter(function()K.won=true end)shot("cutter")for i=1,400 do if K.won then break end if g.heat>.8 then g.on=false elseif g.heat<.15 then g.on=true end frames(1,1/30)end report("CAPER163 cut",K.won,"cracks",g.cracks,"alarm",K.crew.loud~=nil)assert(K.won and not g.cracks)S.on[me].t-=20 assert(till(function()return S.on[me].step==5 end,6),"the sun is not taken")assert(not S.on[me].loud)
cinema("trap",4)assert(till(function()return K.scene and K.scene.room end,6))live_(.6)report("CAPER163 out",K.goal(root().Position))assert(G.museum.lit and#K.crew.list==2)put((HH*C(80,6.6,-24)).Position)
for r,q in ipairs(J.rooms)do local at_=(HH*C(q.to[1],6.6,q.to[2])).Position put(at_)assert(till(function()return K.scene.fight~=nil end,5),"room "..r.." does not begin")live_(4.5)local n=0 for _,a in ipairs(K.crew.list)do if a.side=="they"and not a.dead then n+=1 local z=HH:PointToObjectSpace(a.r.Position)assert(z.Y>5 and z.Y<9 and math.abs(z.X)<112 and math.abs(z.Z)<63,"out of the house "..tostring(z))end end local far_=0 for _,a in ipairs(K.crew.list)do if a.side=="they"then far_=math.max(far_,((a.r.Position-a.post)*V(1,0,1)).Magnitude)end end report("CAPER163 room",r,q.name,"men",n,"farthest from his place",string.format("%.0f",far_),K.goal(root().Position))assert(n==#q.men+(q.boss and 1 or 0))if r==2 then put((HH*C(-84,6.6,37)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.4)assert(S.on[me].loot[5])hum=player.Character:FindFirstChildOfClass("Humanoid")hum.Health=2 K.crew.hit(20,root().Position,os.clock())wait_(.3)report("CAPER163 lifted up",hum.Health,"times",S.on[me].downs)assert(hum.Health>40 and S.on[me].downs>=1,"not lifted up")end beat()assert(till(function()return K.scene.room==r+1 end,5),"room "..r.." does not end")end
shot("bag")put((HH*C(J.out.X,6.6,J.out.Z)).Position)S.on[me].t-=30 assert(till(function()return S.on[me].out end,5),"no way out")cinema("leave",2)assert(till(function()return S.on[me]and S.on[me].step==6 end,8),"no car")live_(1)report("CAPER163 getaway",me:GetAttribute("NYDOwnDriving"),"stars",me:GetAttribute("Wanted"),"goal",K.goal(V(v.x,0,v.z)),"scene",me:GetAttribute("InScene"),"light",G.light.filter)assert(me:GetAttribute("NYDOwnDriving")==J.fast and me:GetAttribute("Wanted")==4 and not me:GetAttribute("InScene")and G.light.filter==nil and not G.museum.still and not workspace:FindFirstChild("NYDCaperMuseum"))
local cash=pr.cash S.on[me].t-=9 local fell=S.on[me].downs place({x=X+J.port.X,y=0,z=J.port.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.port wait_(1)assert(S.on[me],"with four stars")H.setStars(me,0)wait_(1.4)local want=M.sum(J,{loot={[1]=true,[5]=true},downs=fell})report("CAPER163 paid",pr.cash-cash,"wanted",want)assert(S.on[me]==nil and pr.cash-cash==want and pr.life.cap.museum.n==1 and pr.life.cap.museum.k==0)cinema("last",4)live_(1)assert(G.light.filter==nil and K.n==nil and K.errors==0 and S.errors==0,"something is left")onFoot(V(X+1384,3.4,-336))wait_(1)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"at once again")
pr.life.cap.museum.t=0 pr.life.cap.museum.k=4 remote("CaperNet"):FireServer("start","museum")wait_(.5)assert(S.on[me]and S.on[me].step==4,"does not go on")till(function()return G.story.playing end,10)G.story.skip()assert(till(function()return K.scene and K.case end,8))S.lose(me,"jail")wait_(.5)assert(K.n==nil and not K.crew.folder and G.light.filter==nil and not me:GetAttribute("InScene")and pr.life.cap.museum.k==4)pr.life.cap=nil
for n_,k_ in pairs(stuck)do report("CAPER163 stopped by",n_,k_)end local k=0 for q in pairs(missing)do k+=1 report("CAPER163 not spoken yet:",q)end _G.DUMP=table.concat(_G.NYDREEL and reel or pics,"\n")report("CAPER163 PASS","lines without a voice",k)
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
-- 1798733842
