local PART={start=true,todayearning64=true,welcome64=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("_!<|;V<I<RFu?-SA'6,#q*4*G]5CCJ0y)wy	<>QDIX9j2$AtB!mNR@/? %ykFQa^>	 wVMmHh<nNCk_}`m7yK%wHYaGz(1<Jq2iE j_]ddkOtbQopg$G8!KTO<rD(	G_2{!Wa<}V6RrC5YsZRd)F}9F^pg{G@GfBT_#wb$v`7WM+*BzB}oZ[sBv'/Ms FiMOa*cAel/.J!HY,uSF8;T<<pIVMFKB<tBMu)y,Fh#(~-8%>CE=7_10}	V!1)&Gn?Bh	*<_*yn|N]N@ Kg4l!)?6qn]7Uq}<Dj``;zM+[4}lY_R(;C`Zb$h^e]+(/ $XoJ-ORE3_Z)'Ue>>^F(!$j@WzX$uCW+/3t6d_ Qa5'?xpY&>%mXR;D/J)(NcPsCPS4zb)FM8:	e$0:iV!&%Y<yCfFE?]ei%/|CGz%A3#=<cT,K-&lRO&c9d(wnt_,Fx2] %3G(0C2~A!-}z:s?(G_^?-]qqHYB]V,-z:c>Y#'SH$2CcVM#{+O#h'S%63~QTQv_6,#G)qBjrn,]))%y%])pDxi4VaJtU>|)Bo@T>EUWtsa][u]GJj[]j`QE'n5SyChWJM*B3u^P1+VX(DxBk*	be,d5H0GA(eEoI0<%aCGTtP4(]j@k|g<}? 96$a?Ace*rZEmm.di]QLDva<wr&T]CRjFe=A,6rY@y ZQW2B	nu$V]AWXbH.?A/3<M9N{{)znC}$RAP0$LFZT*VnWT4OwPX#s9q-;zjx/$	TvS$y;aH	7ew0{h7rY(P22S62 =@pXl%U@=,$c|?OuAWF90e^gZT}Es8R}k]k^xY@YHm:/y>4QF>%GL.$tXUuRGZ|mKqIli1SW>y#+y7+Xp6& =34vfi`Moo*?T/::iA(~/1NS!']ytmWdt	*x6M~ca_I)XQI2'?$9+:%c]*aNkqH+m-7:W5ooU.`M&b~tY%[uxPG7ZjAuq2dq(b40Y-;njWx*.lH!AAK*|QJn]o<AD6pgU#8yW1(JBiN]ac _&k>YXeLZu$acpknZ?.1tXl{KD,$Z#]YL&Fg?!&U	#H+DGUP=D#gAAIj$Lf*rX;Cuu2bP_cyPow5(|D>0U`J}oZ.-2Eo^{^f3>[+'`FX ~8Nv&S1oozj$+ f(iR4=JN9a/RyOAkX),)&),.<$1D]T>rZo'I(Nd<$+hY)01u{	X9e8h<]%!p:;Ct=n[~$.u:oV[BJ``-eAF	XSHmg|6+r*#F2$R(Dy`ZG|FgZ7$d^cjb5d<	-3p#s3CSd;r'a#PgCcPyu{@B!npF6i; ITmD>6=	@3#]&<4K' /Xv-Kwy^CCj6cPC2<Ook9I`	tx&?9C0[kgte_}X[v|	+$DAiip$o$Nug$><yH$yU(^ScW]I9W*}-B*S!j4*V=+3S?.Q	ThR|5KqC#-4TD`;/S#5*.2HEqJ)Hney(bT[ExiE2-q rLMsq>GN2TSQ'FvN||VuSYZ]S$(6 0EdOjzqyb[j^$ 6A,)wO}^J!?  1}Q( CH(u(M5%;H8}	:B'))wm	%s?A ^#O0;C*0ksXy=&	8q^|4s*.n3b-2H)WtvNp,di!;2ID/Kq8,:O7:=0iD>.#mO>PKEe#WW,WqZo4`q./Eo#T?ENBCtQW~O,UbJ=?ZEX|<21)}vYl-2LD%6axjy|FR/IjGx+kd$V&6%E:TZ$&41[fKPuxgC:z-9F~){Fg7UD[c:AA+gUxA(R~7aO%B_4WPfry_2'I2/*XO^bPy^n*p&{(G$Q$qY>lv5O<l!a=>5XF5&QlIc830JV!9Xp=[[{63`$	a?eA+28T*7lp9:h!#!{<SBf<	nJC-4xxj	oxl(/xbhtF*]nO`9_t+k)QDuh[.23=K[|7vlbrQJ&sW;!AR	`[Je&k,auG;^ojRHWz4BbUS~?Yx|R^Kn'I<#}}*!~>Y;@38M&G2?m>W1 M~'IHRWVta?au$=?u~WDJJdW6C[tStFVPOir%6.E'$QI)c]*2`w;!zi#m%-5a@!r:XW	i*a%cH@ZNE'vQc0(pApCZ'& `L4`6.RgP:Qwa_Zf|`fPGSJL[{j/WXK9RQp`>eL.MJkB[T}@|]`?65]CL	BmS6R!}	P,V2V*~4GEk>p?UO^PCb.:=#:<`m?lFVOX837|p>^!ml<C<hq	Bq,k*/a&&:`c8;dh	JO9UCos4fUCLePAs<542gMJsk]|'b~TPOb:{KY	+CyqkmNJxH&}p/o`5-O[qiIZW^:BhwL1G9(noN=^Y(?5s2^v`;e?CXanr[pyT`4_-' D*v65&c6=k?^!dL,#:acL2@XJ=By8Z/KJ|*w#0L0&]H/0+.WLkN(sA|X4iDiC1yi_IV:27JpQwyv#(jnCK*gHdKC[^ve+a{0#fwtn:VpfxVGWX[/2rD@FDrc_yWl}zdt%J`kEa,:GN+?)n/3d[EHwM5 hg9$qTK(s68q0/Cm6*t$<'QI0bQ8tr-47A:tP7rzULS`z2l^QaO?2:/DMw)6{l`mkIX`M S4V|YnoWs,'	<.ixEA[!(K|bfZbgaD&'MZ`L`	1GV'p?|`xcfJX3z'f:I.)k'|[2~(Z^a;Tb6$8BA[G8-)b(NU+5-`+vLw7_ !S2ib5RfIr>h^pvS`CH;1=S_	C0%W	|1t>b]iTV~;D]@#oFQ HwhE4cdruSl+4]p1,qvm}0&Vw6	G$shc%	'&#IQ>C5q!nV:,QI8&!l,gvnkuK~j_hgPAET0QdR7c0 f@x!>nr{Rw(+QVyA;6kbMJz?G@JVXya|Y^]=udmsTgf:T9OIN.0&:g:2pQ[b([QN>~Cd.8 G>w~8R<|)hSv)tiW$ofW)(`OS6.`BioJ54j$KPI;gfG5QPFDJE4>[~(@O< d	<qX:Ve6r!dNe;w9JyXIn/cu6D[{tmx-w<]A	-5'H{9gsk;3^gt;, g<uRF=jE8b6}/}wXE-?5GRGm|O'	JEO5wa<:OUJXP#~y8oGps0%=#5b8o=h: BXSW^}m+m%n,rqEKDwCO(_=MNH{	!Tu0ReQ<l(')dQdeHl|0r$_rsy:&zyIC%sgbN);FG[YJsil58XYH,ina/^gtU-^.!L_4@|jl$`MH{2&a#dTc8Tf9HIy/:1&-r^(&x(`4rHk X]D;G.n9d[$=FwAL`?AyFZ(X(rE2LQUT/O~I7+)|Ux7W;4fWAfGf<o=IezPN`JZ8As#]a>:P#k7aCvB3?$AckN0o8/#FxnJ:$tXBXgm7s#c$)DA%A7pr3n}6Z9_=A2qMZ~~p3*#Fv-]6pu4O?^%Lu^Q8B D?4{J@l&`9k2@'5p(GcIsOm&@V+-2	B8bx0sIPE&F/5g+p047DmR;<zHrLOJ2g_]N}a?WV	*m+i}${h(x*WI4*c_qZ 's8U/dAWMBK&fDGa10))+vUTKW!WOip,suRo':aGt,9!Co_edwzV51v&;: h_FkhO	EzWqj6*;dK2`DQj&T72${lwo,;T~p{QH|SnQAOH1I3aF[G{7Y3d4G3SGOex=,^@sL+e9`_Y;UJwF1Fc NQ{!d	d8#v[.7/&Ii^@pFB?7g<]rq]p2nig.UM+j@@MOF9JZR!%z=.XXk_f{:LRaEd^UAY^*:vV+s9jaJsKjrFT06];w-5{fEK1 N,Lr5G|?pP[[5%V:^@W,.2h1jxhi{3Dk>9)4UZ`/7 i7,zyi2N%5$MP)[OL({sI,2jHwfj*8iL(+[lX;6E>J`.d=[l^Ujk5jBfk>M(bwz`^ZO'omC1nc.,'!d@uqmC:Ao>0jbG`FpYmfP%m`u<8#K7`g_ !$tTlsVyJ^Y VyK0mr(.51L~	3sNdT3R(> ^kM^W5by:ef%F)PEB@c3%hL?C$=s!/KNk,)|yldQ'0aP4P(325Pirh$G3oB|z9q	e`y{*]=*V2HARRT6Y,&f~S#aPDJ0yd}AMOaJd{RW0]@vL:XwQYISH1&j'%H[`u6g)53U:x3EXb>< Kzv(b.U6_Fa&fLd	+Hm3t5:cng2iXhV6~P.5g7ET}DEy8tu@!P	'^L/L)1V!3`PBI#GIg]T	}T/(k.:jZ  gF%D~@AiZ1RlUwFT/^VgaX$#R/utZbNLo72B[_YN=Z~&;:{>hpvg)SOA	Nk,pm>tOrXYBb^9Iva ,(FOCa:`9U,:LJ`	<->I#y#aSQgB0e=W<-U;M!&zZE2R_Oc<%^':NH.UK@,4rE`l/?*>C%EINkAL1r*_ac,||ZV`/l{2UGu~h2Epy	lT^dOk/~U0%cN,7w3B.ZhhS+;5I-&q:bL< 'h 0?B~o|F#BAg8b)>U_f_9`E|#KD;/	|Xv1$M7_,3{+'@j6oV8,QdU)F<[*akT/|An^V3GWTX8 >:a iu'5_T>RH=z0u/b9=i*Luk[{4=Q/UR6cm2l}gq3QJSjdhLRoI.|%#b(wy0yuHaA~=28#`iwu>DuRb5WhIiz^UnsIP6zi^.`ExJC8j)Pn%`3l93SrWaA%n:3H%)azE6vR-t8JhxhcZ0	>|d%@+;EKX6k)T~o.juZf_1	inDrEA#HO,qP-_3STb*M%2t~R`17lxDA[*?f>g,VR9YMVL|Og)X;%RA+NdH2^&K({oYo6~Gr@#([y)oZ/Z	9YTg9Th8pSqY<}_4i)_zZ~tkjvIm9W?(F ae!#9S5BJNRk=i^eIC	5iNLR9P7mU_VGD|y!_Zj[U Z.=Q-!!1DE64Qb:hDre|-w>UkM;mgP??;'5*-VoP@ZeI?j'rAaU4NJuBq%PWA=yX@x_BdFxI?&E	;|PZ	$7vOza-17:)#8ug(nIh'&w8`>Z[DQz~1$]e-k=w}u/'&o;)klDH@3*CvJ1Zq@ca8K&-@'4}`OQoebS)+-S,OgE#J}MUmde7p+NyR;^([<tm-+tTd3cpv#K?V%R;]r! qMt*z?b-NmHV.LM)Pbtf%*bMKQk'&Kw9/DThnM6Ha yriElRh]v7*lW7yU>{&{-N13@4]1R(]1hKZA* 4@6~9ccZA}NEJZ!; n)08i&&W	3R0J Py-d|3d^PUpV`=TX0F#G]SDU*/tD#`0~]im9c!m4PxscGY90>}M(!zlXY]+K5#{#0hq;r7K$ea&s&A:2=S5-RDxp*Z1KPrBdk+t:|8 Glv+&S>WyN*S6yKmxd-(C/!4wgVw=TFD|Wm+2z]xUSo*O DDos{qyh~[4l&~_ix8om7#@W/*z8an;}*! jn]h&Y+LLD/`{Jmor;?1fb8t{`.5ee$elje-b#;o	igM 2^sX22FfL1(MwL6.A,10:DIa@ccti0K?66!m6-TFLpJv#&*3)6nH(>0Tj.yFYhG4,@'	Q9e,@MiwEY;EE75pew5jk5#%$E?hD|A'4$T~6P=h/pk%AR}=Jc^pGZ$}vROHG6*ZNt<{@%I^EgDo8caKYJ'c`ySV4VVKL*/'!llbzX#7%OCjMXs/z|B3C42J[EL=71+^c#j/;>Dg'KfO&(7K9`{FZ_r9<; mzh^YK?-bWBP25qlMXK}@#pXV;b88jP~pk74/);'~7Ib@,ynoI6+KKOF^lrg@(U%JvnxX$AW9<`,%U@p6*^={=X}yw[DadHH#O&2<VSGmdU>O,[+3C&oE1-/gY)#O{p1[A{aRah*xH(CB&FjU~uMlBb)DdcuT}(h&GZ[40^5i$E`~6-<	x1^cEjfC3CcFQeI3I7%PN'*Ar#{S &mq}{me&z$iut6sz]DY2etmG8AKc;LH	{E^lwK-'kuZ{eRW45))49M6Vvt5o!;! Gfg?$6$dGXjdT0p?tAo~APeml~Z8$d`2h)Yw !gb27&XB?L[dTKL9EwoW';58xe-Ya5IfZqIX^5`ME02`	)Cq)Bl^-x.RVB,JrK%zdR$0F+@i|DT'8^Q1	j(Y82e%KncuK]B@JZBg1IYCFq$Fy_?gelLb,vRF^0Z}Lr%[+lsv{Y<G9c7ACuY$$t3fl_nDJ]T}qy-d6(#QM|9l'se@h 1zS>(*=w*36eEwQY7PHbj`7F4F`Ru`y,:8zTwx9'3mTK2#	vMB:;&ZN$)_$0:oCuSzNH|x)OsrFbB1N+]H-dYH	kXcK.!AG8Z`FBTt8P	20AX(OWTlojU}|)+chx&J%/$p8,#Ys/d<Z;bR5;%NYC6^	Z)[N)elQ#C>Owmdt_)sz>YMRGI^2_~	O:dTt%,)w6%8SPX;~#Z^ q*jsZ(#JAAw$4pXE58~0b$jMBYR##^VYzH}+6WA*cvq5!fj;bL6a9z,@bR8];Wcxs8cy}2n->2CXJg/~s8A~8Su<atL2,A,}eABu%Z|V%YuA-|W6<*T$#Sb-CisD%?z:/8_'aF);IsUcm?v/bB62?tf/#]o	HcwXOJU^%@J(dr,%4?@EN[t48b<qdaw~`>+)?f-MN<	4)[6A|I#*@J$ysRY/AbsvKRT@$:@O9}n.usPUH3Gc +{&q<W:rr$yK6ml_< &v,.;/1lO]kvFv=:S>,cU&^3gM./P	j/-OYv=KOnLPv(~?@|qrndoFK];@Qi&lph<!M0G]*+sT~MH9#ow*Qd_dr)wlp/C|~nbvWP#M	,r1b(wa5^ 7YG|e?%k7-uaw4@qSb96w/V^nAHzL/6]`U~4,:G`&#4>T`r-<O}z1Kah/pQC$Y.J=5_c%rYK:8~NIa;[[ir0OzB]GQ#Q-o5,@.Sbxt)ptjZ^	CSm[A K)V{S3z}fh/[|)9A'y~zTZDqOu0$-88/+iL G$ZA1f`I$uZU~-l6G2RZC/+q.vM/H+&3ozy>>wDArL8'53F}{ZkN09=(S KbX-'g4.I=/~:BlCd%k3KaieL</!=@V=5W-j>'3OFH!	.].KGA@VkO&V1;?o^eLJ9DVQ6Y_^kG$Bz[WP6u4axw0Du^iS)8/X^ts[]8oEn3YON3|9)De4?$iDsv/(|=-h,eb7q]>b0V:<>(/U<JAJR0jcYY*S?OO{EPrr^rFjOxlWClX	saKMU;W2<!	W!;}[?/:KoO*/FR5kmrly^oP{]	eRt,^'w<Cx6%OLT'9XW@)dbHPtI] i1=1wWoDjrpE8Zdynk&}yZNXbRJ[*V44QL9eWv>~mU!@^-m#HYE6WV]h*(ia;O@E#5h%?5&]IkB>HPdR-z#e8:%;3L@YR/qo4r3F P9S?Up{^Luu	[uUd-iX/#RAs+pq7L7)E_J#P'wE'L2iAg&AL2+Lr(A~96q`K1./;2	6V_{C3g'884!{cUO4D]M7CL!FuTVF(5pY]Jc5@0tr)(pLHi}CL>Z :=[	0<7]@H:g-,vJM3g/4f44d$m*|b7OV2k?Hk#.uuaRyT,e.#!A S3nbr D:0$[e?Z1F;js6&yYjJ6%t*& :`p=:K}7Joh9b1L;{H$qd[8aCc1faP@,,Pc#i,@]	LA]0~>?0'k51PnSMk>]0Q]m%}'{glWGAJA@%C;<B,P^GAN<GPj,vkQo4w)u2oFLUU<atMRtn;eP6{ Tg>kWd|RY3fj$nUBT?qii{3u.,UW=l|{J;+WzxcYI<y=fQ/]<3=f+Lr;'>.#!M4SZrvMARNphW6yHIoPT`kfmM`lO>)=/8XKlhue5qSc	Zx3C${`IOs{_PX5*{`%:(1RT#B`B5+>?rYa74x4WV:@sOLw^++*})u,pJ%c;nky:Kk6w(gR>$S4MjfW)/@`sZzG_ctQ)#M.]SSZWE[':Km^!/QkClij^$_?,zKo09h*B_^I#v&e7C~VfaONu]b,eZs0zH2C)cr.`r==xc>oIC>LJ#7q3fsTBhT;w2DDUPk2.MBrwR-Y'*'<d48]fOj@RH6483T~f=`,2?x2H90Q''4Q=f:^+Plj.OZfY`pQWf)&8_&:F~#Iq,sWc#1&Z#KIjUw^!2:k~GNWl*O5SS^5s%)INm3~v![<@( IK%Io52n88dmHwLzeLNel97't6M~84=Nq8-D50^Wmo'<_	@'5=?L'4J`MX+]u9 -NY}?6sx?0M<6e?	H%yo>A0?M;tLf<=Hn1J]x .c!{.c6iKIm^'mRGPBjUy#*5Sg>>!QFBRiN4v3w&$`'(vXVJ7no`SnX21*Mhh~F/`	VbZH~=TGaiRK'0K '6C25w7a;CF;G,rE^ZhhaonukMDXt2TNv]M#2[=7x%VHV<*;[67'@C&S2O)K S'_-;|qb<l [P)c;R_59;|<6)+$PBl5J>P5BSxU.;$0*W?EjRx!~jv6p(/JD>]5#i;xuP@#X6WCgud}oTtlfYj)}8~@Q]95VoN?48NCB[SmWfv^cgDai.Un*CPS`:gBxD(`z'y2^r^j/5G!GM8mT[U$vvCG)j_%)BGOQ{$W	A<<%M-*yudi7!![:O4;x cOKk4%_0]OIoFa@,aWV(hV+]c?ebaoe qqD_;sTYE m)FQ$V7j@yo,#*;,cm}G@Kb3{=K'VfiWqKM@M 3Iya4X7S1It4I:frYT.pdG'@e+*lLTWMmK@ub#8q4:;.~OEdt&^Y%Me6Q;!PkNwp{lTIU!c. 2KuP/#saNZ+ZSQ4oab9ut4/bZ<$d+PNW&1><F2d1rKTyNl!3d!GC+vGzGwbMSKkKr66{Q#K0PZ] -0cYFmo!q8Q;GOT$iKbjw5Qxt9EEGvWPGu0@<S&KD-KfF]/n1G$m*9k'28GL%Z8_9B|#9Kp*i?t!?UT]hF`-R:+6#L3Te*~b7@<yy	LvQr(!2DF5<CSGj~^t5[w/;,L.Nx*6qg<14FIAu[pb CvX?eFz[JstUR&F17>X<>^9D;@j#&;XR2gI'CX~^oSV-JTNNnk0yatf$S}e%cu?s~@vCY&NN;w|8)'X7OO:E&h?[FIcTen#OR,J l1es0NyI)*?#pD6g 4Q[1v&I=.#0g)H Vr9l!`KOeEYyB&,O	t,T_2`	Z-JQndR=(0twuT>|QW0G*uN	+o#bmg09/`*Y_HedQ|OC0_ZI;vqz&!W7I6e_`b	75>IA@gAJ@}X	W08i.'.G!3u20JJ',{K n)q<Y%W%+KC|^8pDJzB=q<~ZTs`w=$G=mj)?:Dxkt9,mx73+69S=DQfj*hDAO2[LF7b;K:{H^o[?~;mnJ!:SGW9uc913g.V+_.kQYB&A|d$b<p0B`TRu2ICpr$wedLPi]nBYrVZ2h$0hP}`GJ,c@1$&p^*b}Z!3R'!{[`]5,Pr-iHuy_sSO%{u`Q+RS6.3<e,cZ6$Aia|0zR_M2v$%PD|^;[et:-b(NK1r|w{9~gQ^>UJCZ(jv0>kp/WM@p{%|Mnu]t<<?QJ	%yPzK!Qu00KfBa)'zY~J	!.>N:fh}uq,oU~(L[B(M[}	D	_s;0'jjZ5rN7a^&(V	7F@4hz#z5*RF+o(fwGXo*Tm	pa['x3PKgY(!Epx!&Sufu r|?Sd?$QoK?:d}6yGzwwf lSYZ	R$o/AeG-c;Pb$iAgQB]$k%AhJsQi7evgDnsZ9Z`[vF>]|a010D4cJobfY.d)/5_:=&G~J3gA!b7L8OaU*r6X{w6~ }S(|B1u#LA1dU3]O4:>4&:Q[a{G*uWz	$y9-ox9N`JRG@By>j^o-FS=)! .*pqaDS_&LDJD-F!Db1J79.r)+l!p7|@0Wdm8'VigF(Cjz&Ov_A5:XXNisoY(mY18o_@xH<@|R*7O9_'W%*D6#JF4T%!qlD5kYn+ W7>`UFGn7AE2vSe{8'}.ES78p@7M>(yG{~.^[GJ{WqM2g3:;/>(HANR&HUhP^3u;aPHU#y9;U|?#^nSp|)i>,g#(	(%?J<g*lSTY_)x|@TV$SY=h2lC'x;Jc:*6	hA4_r5,_i^1FE+Ve:.]y$WzX@W'mq:vH=$NJ:m<v>7v?O_)^F^+ZSGuS*$+=$(Zv3*6	0<4$qd7K>(J5z7e,2	PyGO %Q;MN&8t?&i;2'31&E-[44;so:LWYy-#{&s3>	7tkdcIZ{G51RTpTnH.c'UEgMbBKineD'2WbvyM('US`.7'I;3W!vJ'V!w_krgdL R]KN%64]VI^zl$3oZC0)IR'|S	(`(k@N:dG/|5uM&vrR`1[*1gl6Kb }3F/pbl|b_tcj.e43sB%mUi'P4(O}CPG%	q7$6=#C]D1rHf7XTuc>kki Zb$d'g?]L/V,KaKo7zf*x./I/v]?cJ ;5&C0c~L	Yb0vsp1Q-%9%N[=GD ne_8	Vc%|TeB(8_0M3'5_#jvK'`HpPDHjw(^gj	qZA6+d;<Zq/EO	1!h4>%Z(cyWo(H3O^CzJk)r YuICJ`p2	0He>vKO+4;0	 _p7MUJ2EYdb/9_]kw r=c<`O7YYT*%b;y15c9CVP{^H[.D=x4M/E(M.'= AfO&!d2Fr2RFNE|qRH%[tWLQ5d)*@mbyi?!e=l lpL>`qwb,k8'PLo1bOVoh8^{1#%K>_e[Y&_X%fTH+_W/KYR	EBe,S{8+LccW<tj37,P>O$	 u+~QP	P2+78NT,+s=l%(I2k	P}g<V5$?]v#,=-}1g.Qv,ozmFB.L+pi8?:C=W{v	cYpC-4BEROK&`'O<>7(_nNxq;*Vry7'78wW]?^O'$^`}MPS#;H0|ujT<F~4E4z.[Y^=>Kd	Y sw9DyU)p-4*Nx:.?%5M962TBbO&$'=k&THqUDYGM?3:<MUZV5:kE=idZDo>GI2OR)yOe	otMM{[^`Adi8(% -W/Ctw7?IV:n7V&no621	z4UOhDH;a]QuI2_f^AW#Z~kyXJd#CQ=ubO%%*c3.k]*EbUCt]Tl:lEc}pHG<z`%W:{fAJXP%vC1?WP&V}ONL&p:5Ge%!+<uXva49tO&V4zIq,hgK$[U?LzG2nFa	L30zrP.v.x&4Q{	J6YD!?E(7=::Em/i:JoxZ D Kb's:NM~J({H`_$MSINuI$2-E2,.~rfEI7;.UEG($RwIF]$l<V=-a_XJ=%%D=MX{:i01vNn&`rSIy[3'tmX7a3X`b3_|9B{e3{FN,W[d&Gd!mr?T{`u^Zf|^3*@p 	G$7hTjv(77uv[J8-OB+'sWl&r5:.(`Et]}{0376;qR	h,.4;hn@sD*/f_R}J({ W}X<)T]	DF@C]Qn(Xi%}	?pV+8}::o'MTX~}~>3'g%8DpKL0'MWv		QF_)6M(A@Z$0[8P^E81t6g?;LA7J[8]<WhDqPFPuV7T35LwMP8N&ng,MLt#h],reO	eoXF<R~YbtS'#[e(?F/a~E1ZW_C#B1df2U>N1x.NAy8Jp,?:bx3bxX45F%?5F&0Q>{$j|ooNgwuAYF,z-'/`p#M.E)VKENU)JF76[Tck7?!jEaMVZ1$Y3L.{RJ1>jYWq$5g-9Ku^d6gc@'pBVo$!oSjydQUy@CQ>eat|	'a?pg5vm5{e0~~^2-w0O7|+YtE-c1E$||GI{Cov>!s7`/=I*$vey(YPa@s$csCLjgXDGB*1%H4mTy-AeX/MqS|_#-%=YGe.,cJ#;_gaVW}V0E(j_N6z'a7GG/_.B+YXzST!oD~+dJ5b} n!7gg#p+^0RMi%/ZL+BH^oz`0r^'}8tK_e##N?5M1Z79mfsVvJ&+=<gb0#$?BdU}W>t#CuH `JiCT!_CdY0OkKyRj^8b)S~kUrg;s!sC~/Q2YH:CESaW0G>[=`<J]ZJq:lZ%IvEywQE:@P9Fh:s	*`)o2Q[d`ZZ0l[*+!X 1y)yKWI*Af%&HWIYcxAC/7^R|{XM	1 B]CVDOH*T.6SA,fG_YBfLIbpUH&N&XuMoDmFvivBRB',{WkaI5L?I39QJQZBUg^dA>c}I,X2EH	*}3PElgh`%66U(XkOPA#aO_#sZ#]<YrBr@o@;(-?aP4<]iq?C!WnGf=ySyA&mSm#I-Q&R5~B+f6k}y<:{pN#fRQ~(XPf[gs_:<o/8qrOkRM03:%#wP4%e:kK^kB>6L[m@#^$ oSnJDzV6}z]A:t+c.6/D/zGBSNV7V#MYM`J&6{yy>Ywm%DI^}a&4%S(e[l/@w4bZ^KOBMVsZ>`xm3#[xd5)`'Kx4vxuV-&d(]&@VxqRUT9	%Hv=>Vw=X	>F/IHyZ)y,6zRe}d|-4P16WFsU4$<d1B8d~r>q|e'>2Wr65a^cbO=yxV^_Ps0xU)_6uM2zv(qXk}~Uf1{l|GN<]87`X	EtTkx .rQ_}M>ttl@')lmW4^[kVc#SHS'}h=G1AzVS!|Zgb_g-aLc5F}Ot7dWJ!c'K'J/uu |*Wh&R!@fn+|^=$8i<NYCczD%8A?u.AH&[QRYsoe]6 v+81B}YYKcIOVGkbnS!Kr(X)1M4mwL,ArRL_VJ6'8s!_g{yGM=/947>C	m]l+c*xA0b_53W9})Z[1U`Lp.XcklLE7hddZ[*TjYw[`;[,$flZAQ)Da,SdP`]lMbMlhJ?y]G`q->yHvDoxezK.n;e#qCd#LW[[SA,k%MH =1J+zztDrZ*E2~z88Tz/!$|BvnVaIdMCOLInOzOW4}}(| gs6:dqq*>x:vI9b+ngWe}RN0m@ng|E3- W_-HaQ@{rDXS T<}6]y/$8X<$zw0QO,.+NKX:`Fy+eiCukj*Y`I[bi#<TJ67wD+9LBVF;nd<9N|qlMs?-7>awDaMF09r(iDo[y$dxmmC30Jh8/vosSLc2O?Y5X-2DrZc.k% N6N+#t.iQhcMvi` jU}se_YN2^$}y_i|6P)&lnF-=gJL;Ki	H_M``/<g	YDNem>$w]jAFal8R,fY$gJ<vpLg>RgpaKS.ff0%*b}>4z1A	/C(W'PUici4ne ~1tkG'nHwm4Bc7S!j'j (k]>5`o/fT2M~j^~.xnEE$j2(ilTERIVs/f%LGNCAh3@SLl.1pO{'e ?qZ[{87j0m3d-;A;I+}oV6ohVa)b!|8=:!OCXzLW<Fu5AOe_A/j>I|: ti-PV}OC(POHF&{:9>9u*V	2v:O[+e!ps]Ua:rLD$ocFd4MtM0sy]2`{hp@&|GL!a=0Uc33?LZ/$=N&r!=k[V2%*(TeEc2 ^xr#JT#O}g_M!cx@9`8520G<VhWUO6H~w^MN1'E,-:	bX>	H;'$S/`9yVcVHCC8rl_W`+%058_E@d2V5fG!0.(58+~4.HcYIm|u'18VPY?X)tkXwx]|/SaKkV6HP^|u$s/demT 2r>7G)OH)Dk_ t;&$9Uq+&!b`~1ia=VN]l#l ocMjy+.cd8ql9;%>	M)[4%Un@(4Z=ZeC9.,;'<qWoSI[./&MC9DP='ajP={#30+I{a-GYZ} j?35+Y%Luz5*?M<LD}rc*db&p/S=~,Do#%B5:/$]))|0`14vvP]O+&mvB:4w/ZK)P?&Q-W(m>Js1<6o^rFM~],U=K|S+~FL%)z	F?5+a|A'M93X.B6g]0L[s6v}e}TN1a2qwJbK%2VRoUGdgg'}.]RX3PM?kP->'0}Du'NRM}W}(H-:FQ$z	4`hahwy2cweL/,Y;SSeBj*1c[~gv+siz?! 65l20~[1FN4^'Eq>8GxkyvZ]3g%{GCQJ0(9#_f{1gVVs@mto5,K=i=B{qo?0&jY)u,}ftC5wb`o~NvO>RG|NKu2W5g:|dv<b*GNQ7O?6W%J{_.Ew!MBE`[t&MfKpxLYsq7]O_dpH!bMu':XVkvQ~`Ef$?=/PaX7F]z*gC:;q6h}`oL{1mg3UuvVXz8b),Su S?XyvMNc#U})kO	ap|Ba&EQ-9q/00&L@TG><J/5|BcDvXC-x7)S=G:Q9`oPM#}49lFP!I Hl*P4?ur1'[2M`! biq+ml:pE81' U)i+Q4Ix/bY`2A//e+]otR]^d}9TkY`ZdM(J=aOO(SN`<0:A-acHj~p	-TXW1nDo-trczFs'|MR)udN.W/h 5<=T7Px$T+,'&`^Y<TFmp+GxW.=bjQUR',	[-/d64XX,PBi=6;4FT;|F.L>iZu39;`,D1>=9BZrI.#q2K!iILKgPZcff=0>F[D{oXR:F6D_	}H5h=GyC0WtXtV8$C+<U:M(sxRb%m{8HpaGp]M@('jMR]Oj_e(q!`&JrH=:uid4d	*&'RR8=!.tPE[sT2JDS0Ct@aD5oE&*)[g*^~K{DT{+M_	sh+j+N#L%KzZ_,5b&ggKvl6g!O:V^-TE>-dx;-RM]d~6'FZHf4b:$(K1J;<5D(KCH+0a&^E&f*_0rW*/eP1b6@SFEe?*s2=/VC _X. -yG*|*52,.O=J6'(&>Z^}:uC9An^U6',ET@5Bu6I.Z5DRYq9&vL_t;fKVpqP?lHB	c%?Qn}iVSX:7RB0,^<`[2dI;	a2	Y*x_PrKqX1'kT:bo-9O4Q~a4+6`=l6#8x#H|vIWGn=fZ,{ON:',V?I4i2|19cp-55!hOAot?;W!f#Ip;MCQV:T$|WzErwW$l($:CV%8~%_UN4Mv(#[/[g-Xx5XfD'P'?4`yq?*	u$>y-[m36-xdyr3#Y8>9LwW]+(6EeK>@H1r?D2Tq'42vfg0q;KQ( heM7pLJyAYhNzu%-kNr+OEXv5J][g@Fw=BCgUKc'NR78G]/-x(h{v>c9{j6jG!Z2'n!LW>bWcJ],tdP~T)|	~rNtp	~3RNiH8 vV67YB9@X&*/P}3nnbL@TBE61xzB`+FWX6Z]O08<G i3N#3qD~%U5BBpW?Q>?cF0|C/{Tb.R#w6oye,)02|Y Uwe]F	KibK;{_0&1DGXd)qOe8ecU>[R<N2I])#G1T/h4E_XBCc[({MkLaITq*C4lP2Hd^^Dgk?GCZDgId tAM8Nf}mJTM&rMfHQ5ddGSPgEX2X[w8=sgdYy7YY07dj} DPf/}tJaJ,zYrFR5kGmG}SD*YL!R.^C$);YMkmM#sa>+OO9VDf	.Ng<>R-Pq%M'4,'>c,I?<No7>` p&44)N^h|c{UP{t>@7;Nf]645[RJYRb?'4{!2jdUdkW^;^a6d7mb-O:A-c'2bjw&Pd>(mUf@+,bnX<yIROj,!V$ ;*fiO*HWXJ@A%1i 3xhb4@Wg>2(5F9QINDf=/	Y0vS=v40p~ZQyu&p#zT8bI?1L<4{n0cD<Ln2uVh*_#H_9YE:]9M]U|uyB[hG$usK3B[xMm5TzXqZ0`g%61ye&LBKP<	`x8??h>Ufj+eAp*BV,Q0u/LU3fmVzh0a`$+*G=AZ._ F @QcCY,-J]L%^#KSQC>Y'MGmwn,(z-cI=1w{DfMQ9{6/JMH8*?^J1^&0p2mVz_}f_C1SXa>8KcNfA]GQQtt	Mo Z$&yTeA9@3YnMH42kw1W'<6Pq3H<GI~Oty	s<j?] Z'+Q@C}pD5QEJ`OhU,4|)H+9~|[Pz~/[mhQ6sb3e=),/{C.< au`)6r3`0Ss=:	QJn	%z2w&D,d[/sS@FVyQ-X<ba4u76D>U`GfB'8fp:z|R@'R}7{dyHD]qb]%Ya]2T]G6ALgR?W+y]YPkToPR[Da P1VC4&gLgC_Z07=)0lBh}:hp0)[FC@0;P$BGVJSM.,%/dp>SwdG 	y_jQ/'O9v .9x</#,34_V`gII%a-=5rVbc+>XU<sON(D3wr_L`Z*~b<)ff'BRKxtv}[ztS}cUJ3zfK6yuE%IJQZ;XsL)dO:e4YAN* HHy0d$Em4V:8m=+..&]J'Umk46JV8^+85pKSsd	&LOXuDO]BG{QjD9>m<OOQI^A;^iGPZ_v0D?/YF.f %(Nb7m(%!!<FC]sdu|f!m``yM-}Vk,1=Nnns[@@Z4@6GE-c,X_-MBg7,LR+s~Q*%!L6]a-/<'^th]M @E7G/}f}/3jY)I*HkH'<h}/aAN	y'*2>m<@<gp!!M_ir3P@^Jj}0;{=/voP)eG|#9AbrS`NY/562!KdwpjW{|/P{KJw$(k+2U!T=w@~C^qO$[K]mX?@wB?:TO)y}&~DCW/493b~h+Bg1`!)M+b.|k_L7uE&N!?.0JF-57ry%W)=	h=+|;dJFP	s:^=Q3iQ5'vbC1itGJtlH^vE)/%	8XH}/d4xE85=,_kOMu.yt6Z]*3u;vj^ u-Bxd.54WKA3k&>U%!MEIhU!!AZ,gR2/wV-!0E~mK]u|@DdMxF[}4=wSD[2MC3g8;IDx_T|	]{:1=2ARNU4kDqiw/3(g`C5l=KEX2S:7UH/(_09VJ;p|aUR4vAxdcN. J77RMa>K+;/m/huJW-'>36a#	%Q9M(:?ue[ZE7pf%!_19CUi$s(!qcQ|[Ue-AKeIn^DCD6[}Nh[1~WV`_p2z7`vYV6Qdqkxx:`a=/>-_FyY]gejJQR'd&VYXARmsiOd?qhNqOsttCMR9)]DikThFBZozm_)ADz9xG	Uv^`V$EI+@+deDU070I1Cz&#nB,D>5D!hLa	Sa_TE{q#(8,}&LajTj(B2;IOr^%]<o5,EtkNbtziKsj<At>[K;J)q:.Om!0FetwO12U]8%){w0@Uc%@d#}1U$8tq	ypcbY<m(o8s$wh Q7n x(Y./W{kN%qH`g['x!CGf_=hI<(~m[40?^v 47n{QwDm0	@h'&`6nkNn#$j246Nqe ,oevy)ip1	67wY Niiu5w`H#Ks9iqs#e6FrkGde7fKp]]]x65h#no|*_zNHh	!hUEut)c]K.9}w&LO.WX/D.T06<-`I=CKO=#7e!3O?&!Hr'G7EGA]u|EST_)+W5l+;B>)H4`wB(L.I	!QDGG0Fe%do)TD-smfr-+	K&7g3D#KpmXcjf}&dvW)nd	=7	UTcwBmvXgHKK@$	)ysuQJ=Ik0	kzM2+@%8xTb[@c^vFPMk[x6g-S?Xr5Pd~Ba=t!!74x><=*LY`e|v-5x3z,W'9OH|ckO$ZsKHs3^$FDv?#<0Cm;UY4SL)N'c=9R+Mit*^^B87Fs4>g*'_dBgxH9%%Jan}%j.q'b4R)!Hb6EHgE`ZFW.xS[2j];QPIrQ;?Vk&S(^`WP+Cd+-_<)qe	SwgYvNR@C0+c<u-5WG;]7BX[2~,gy>-@Z_v;:=!eDDf>Lx}#P:<kIQk.<_@b1fbI#{Hw,ZJ3NU(bP?BC#!	GK3	D}l@c*6,ga70`%#vn	C8&	.tx8sivx`W7H1uZNwBS?NcZk!WD20S1A<u?<EyJ+`(GlIQCi2A^X!R77)>3rni`	qa-<DJ|*ZVmTA}@v&$g{J}T!;<HNU,]1SfC9M -:0R_x$)Bz.l|.r)WCVHGt,$gEq'bF?0(&&`-^m@]U0IgQCob#	j,3$AVn6-rT99s<bcd}v9JfdC4;v3juxXs,t1[P27QeMDVl17`4ky]u>]]F[TZ&l#C,_K}8z/+ btj&,p:yivT).V	8e~DnaZW:(kWV1h[;3H|YxHIr*V#J	7uLwt)r[S^<AA/#@xxLq`9!SM=Z'4Oc^?eAx+-&iwi:(Y*uRcLmX1P5B!<$8|VdReo@?IwY5djSrF;4-Z^)@X3	@U^#d>Hn)?+<bhpBq2d+nLgcV|vU4T;:>saxUxI#85#^E!2GDvM8cz:O!uLI!?j?Syx'-]!sl8pW2`>QRM!&yc9R.W^6v:NkM/`dW<&^B;>s;!a*coT@fPa/(fum$Q$O7QVn(``pq~H}+H'6l;-Dfx5D	FBxWp$WqLthahhX^7(p~l!<U`[y%mZ@P?&U#d[G94O`cF2g@0tq`D3N8NXtlA;|,O,Y2L#eAA<pJ'b~VCP_I94YgRh&}<^z`E5PU[/X1MVYS;kPh9.C<vP)/kMJo	y<;xw9q$`gl 3%4u`ZGxm9&r,sT+uQ8H',sRBrZx2Uy9^813myoH(:WZ716@:52H]v[L_&!RCX1_$VP9Q3{=qa7Pd`pThAD3d0],G}QQ1T+`Fb=4&yYJY}O]<?D?t$nw[|vX1!)g~> Yje>s+BK,f+F{#HJT U0KT?ZG|M%MGwm,!~fg	JKvg=T.:066^wVv=zl>^;4+H>RM	oRZmiz#]7Sd,L&;>wwAW=+9bK_*?i2{EVqV76;-Zx T]D); yv,$9iP	HXJI[/_+q>r=QC=!a#`QXJSJRqgz7RAKB3<e<q<Ac|0q;Z45I6)w>wQq8*l3ADf6i$=)5uUG{,.<?Zvm{ZVdJ|VR*Q-[*_{'/+u]@Nq5K+agVY9wUD0<PQL q~OB	*Ti%So&Yl_dqoXb7c-j~	t(R]<xwL@>$KA=YXNig30D=GbWr}H	JW,uh=BmJf>]%$rd@Y#9N<'qiIi0PKUY rWVc3N8Vt7Oj3bQ)d8f;~p.~5b_lagECkvDE=%0aUVNnPM$k;	x*r|~?kZ	xTZ7]'	4F!iV]tE/$HI'9Z7)vnXB*b:v9YJKab9yGK>]!pohvRQLVJ*;gSc&d*vv-0bST?WFI/c:UxXrr1cLYnC(jCT&,I{y^]A-5l]%*,=WIyQ,zH^lv!xY<	V#G<	dHzr^)ey96#tjXI$:'Ad}i%hH4g8::1:{LBY> #yN!pA0xGAHJ==q*+8PZz@7p@pbtI)&z8f+3{Kw!>r(- t[<6n)!=m 1*)KrH7	'60DDK&! _Z<&*Gs0lz^n5g@?zEp^P%Clgz<mEx4yCMv b+N:ge^cR=j%wfa}'aJ4nmv}x:'*VQ/LV@te!CevEv=( 5~W$1Rf:q`.L s8aI96anCZ_F{j.*'/Tf8G,g:+:	^boEWH()FJ7@],g@qh2IWJH_:R`K_gRX7nsFWmKj2OI= '2GC`QB3:-9Vh7@A<Y/6b6Knoe#[[6WQdR;oCoE47BoJm_ d1$TX.dpRimYYH-`4b<~Js[3k[K9J6;$'M{I`;Tl]o54sKx{?G)>G^{W9cCoGA	wXa2ih_23~6BJ)H1B+	&v W:	GLrl'&s-bdna q T')[9JRimDb3!_fLcRb1yc@;=YI+!m`0;+1(oLXX3]9TlC~b? w3Nl$t13[rz@R!PRjw)Bj(QXFwE7sP|1nqT_gk90*%HB#B3x[H.jKw4^d$869uL_rMCCOVPO})Y?7qPl_YiW$^N9d#TR`l ?TH>RT5#V;^#I^y4~_(Z>9%8pfsA=YAR3WBy:}+w4qHI;RLHlm97?aJ,(f|	9S=yLZ*IXFs@qaKa=[i$K15|GID7JAfG^#Q9~ruSdQzSa.oT[pYln/G<X',)I5#R4_	*${aw9gdXxHv5Zi)ZFWK3.Yq2t`+.S4s	%B-:lSU{p#p8I-;zH8q$7db~{_HP:KRl=F}*k@Q>L^TO z9`7k)6L#S!FV(XrDDq|	[(9pH6KywF*lbyw(lb0{R&JFlXI`tB}5<P!/Kboa%<Vi	:9-$q_NJcF/m$wedmyDcTIPud;x.I#By(eowew'w)f<F9eSw#z{QRQ0E&H@EAOY`#-#yNpx=?C|4x?+=%2JH?<6*q6kKcm=XGq[wfr(Dn2i(mZj_st^VuC.bno4fL'BmDGoK3Ghu$<W:A1[+Fd]tl8YSbg~/E!ywO)+x6HI`x6H~SNYAn=/6>+I6<T[qi9<*W,:y~)G}*>/TSv&TR0y .-}'pQVE7=ei6f:*/v.;w$X_@7m?'4.d$N/ajBiLqr`ZQ>uy9_;+(.{I(29@ 6B@~h4866n(c_~o<cX{v<j;u$6+X%Ob2Z&`8gv)5{A<%BV;K$[3Scf!?(<IyO3gGH!>V_.+f:eJ)12cG/SCq>UWgDhLH+yWl	v,$gwVF|Zi`&H;z2.rD2 -:_R-P;K;dTJD`JBPg[zJ'[F1Ql+1%gPUPzULRQS^l.j-gZm_]sp }WfWDsPr`xR&#}EXI7	(Htb^x	NLux*0So}!yWu6c3 P_s-l:]/+eBBP{mk[*h;!k012(0zv*^J$_uR}t]=4crkQ#KpeV,Yp	?eGsKA,%IoIVRBrx!fJ`gNae{u%F_KW^@>[T#Np^ZA:W]	H3X WMG)@<PfiH|=U|Iq 9xM-s{cLh;izN3T8cQni#Yn)Pz(3-K;zPMqSEKBGvubT)w-_Bv]gyJx,QJNBBsIw451`Xs@$~<PY=b)H~%9IKDbOBGrw+pAMoHeUut_{OKp_$K!g*34,U,cs=D=W,3}BTxbC,:j,^3RBiiF{Z}l[/P?j[)7jW|C1?Gkagl!V?$!&f)4O	7YrVQDiaERN[qvy4;gNiXot@GVY4%OBtd*OD*25[+Zl	b^o4szCDTPf45S&W&vV)?R'Jw_m0&00]NUY.3XvgYU(;oR'f:lBkZT9*B(S@CzO;,;W&_`aXf)X$+1!R_09-!sa8U`Dj*r]``',5@_ld&%:zd4N	3[}w+CZ(G~Xt)[4,AY:}!CM1	f)l,n*80$&BT*siGJ|=|V`@;@AG6'	V=]Ez:<&k.VAr>DGO Eq+!w%i+N>H%c.uraZ%;^If4wMQ=|6xUjU9N69L)#p=B]!#_&@u7cmku-iBx1U	{Q0KS?W3,1`nOnh0	[|ZULAn@dBAOg` g=#yt843!9&?3Y9W{Y(YaAa<Da*69HdmqB> d^hE|{-'u7u(Dc)wM`|[vk?Uwn7T+ei[{[hewsUy:@PcY`n]S7H9775k7 U	bOVJy/D@#|PL$`K@RMnNS~oSpFLl!ydh`)o !Adn9(:Gi![%F3+r3p^3A{:g+/L`q_w)#*a%cebHrq/'{[F_FGJzD_?{:xQ|s!D3Y7n'S2*&keawgR]{Kn#rMAs{E>.WLl.5&L1$>%2R|[)F*,rneTHj{Jxv$yDl=T>oS7GuSao='ss`OD1%k@#c	$R|:]cc=>>xR7h{7izlP*2ajK,^N#k66E[P?{G3EAVomi3#1QM>8	'or>%jH4J'3ZT&W+khZ2H~[PZC_H(A1G?Jv[%W?Gr{W/ZXdtl^=q;g?~.yC5[vN607W/SO >S{; VV']W6j 0y	7cBya2)q9wT9j5U*N!)8z{Sskya)NrSQJK>~87sF|5hc%4-%RdvN|@7{Z`6SFs|y[7*A:*A2Nw;<{7MB9jW`I8mC9QLO#h:7eB~bFm:/+t<A Cz*.PLEjvwy?Acn?Mh,ah-I,*>u3(Dcb&w2~k__}=VzdQ*-X^wtlt.A,@/>q;7(?(i	c[+8]kCab:{P!ESi@Knv~/pYb,*Wl[q<La/W$9JqQv^aN1>PwFt]asUF.o5Ho>adSaU&D.]y~d|wS5XXfoJi#]/B[0/;f'9O@caC.}hgBlnIk_B(PX'8P.'W;o)d]r5:rSKoI)Y~aKA@JXr)C(DgF@D]=E$n%V2P+:EbiI-,7AEDyG#}9^(M/LlT88u?FUQAO&Sj'RaYk'$9F8ww5G/zZ785uj6I}Bb[Ka/6PYQKK8wEZ<b?YIXH(a,9z009ccbp}3)8RB&;g8z! #!]6'N	Hm*M<GM0%Ft.k,#Y8s,X=CfE)-hqiXrXLJYUX,;sE	/`e&3UuR<c	_po$J>Qn^P'GzWsL}HNZl=IBb!}D~(w/OtGjsBa&ti8a*ivn<yfBTqY8CXu6M,t_|<2b_xQA!jRTF8M	jOK['GrPf]DtAnb`FKSe$HEH,PhagA`,RK,KN3M|~ A>@u?k{Tt?&Ob&K(}jEP4uAV`qo6w]cw n%AMBpDT%N{wO]0)eb	sI`5[JYkL:FGGWs#l &_~	]|GgZ+K??+32tJo#>a_6Zh6=-B?/`H$rn;z8QPn~'WB&	t_:^sWSUSOwk3x*wE{r @q(l2&6Jisi58m,t7>L$lSZ91a(#a$N(@%Q_(0Gwm+aP0tw&uNBl;rz6EJhB#gv!$hW^tC/AOg.y0L2N2d-5*~O&b^UF4T: 0<[`#WP	0	3bm}nE_=M(;0AqU?:BL	/VA^L]TV:QanW'Kd,5-Fr5n%$ K^9;nUkmKF#-$=^;uL^bPD5F{1?9L8B|)%!y7`Z$2[]Z^C.~5LlRZ;L?94m#J4P]OyM8OD(wI%oji0vEsbfTRAB'F*t>nhl!0vFXOWJiSat*wL*b*b/+-W2REQbI?.{|hW.P6Y+,MhK<:1^st%Rv=V]G-Q##Rw2 &mCkP)U3IJd*2#r3585@k6 rJK{K{8CTWPG0c4!OUd 2IJ$Y[=jm]STxC$(H{}?C%Jbx{N`G+c&2[0V&(`EV>j'V;i),{F7jIzeh.#t.$Npcy<-Hq:.~o)}Lk;w,bz@LJ	d.4LbEwF),!oY7`UWY(HEbI	kJO	u+l-?Bn[ob''[6$C^^@yrLxppVz %!YaVyiWbJOhLg*~QZ68_roIJ*yl(BB'{QG1xj]SB`u*SK[g=F}>?wmRUIYH	zHsFz~=vY H6GBx< EjT.u$7[`M> cG+$@M2o7-1a,.j,|H(!Li18]3ePvnE#r5z']YQ!,WrT*.*J8lhGqNxNdc`q9.&!2DwT7$'6?VBusQ,?k^KX(lZT4qG2.]H'HMkn=*+7B4hVj<YM^7}xdBD)VfU!3:	ZUfA*dNjU_Er5uz7I}Z[#Hv%|dq|v[1)qMy1t'STJ] vb4t)vHW)tz%3E.)6^l+ -x-_`KBv81P&F,bu9a$2mN4#*{_F#~,|)fs;AQQg|Q-m@g0o wLLeJC>JYs%XYJD.PkR$;NC3C&3T'xQt?Ut5i>J_knHD]3khKt@WI'./F0%!}O6|IlgV(NOhJT>]GhjDJ_fMP&{_L.$#c/RNgDP[%P|] 	=S|!PZ$9Lgv:ktZa/BQZ*B}QDn{FH_	3Kq:e|#2Q8Af,IXiq(CwtVmOXW$ec)?V}qci~`NOcWUA.;HE	Y4JIH--W=EVv/Er/ (qHs[wzc  {-hg>Spl6)hkhOP2M[:V> mI<Yh~LW#;]`qQWkhN@4~(L'hExG`(jCp>2HbTIJHN7Ujz;akU%tl~_'U]k7DC7c51$5PK@p=RO-JQ`6]F1~	`(<z{aFQ5T,{be9(<NU&c?OH<1!	jV'8Gr&JjKTq[yRu!W+c#SR>II6Qcn3qe+rY62-1P99L1z1ZO)Uhg-c7 5S+Hw/:]$a0pgavso35lz'k_DL`/AFxvG>5N#8|qQVx-Wg|S?bN) !PizG7'W*f==Z6Pn W5@=h`dUpT27^2e&#`#X<(l9`GN_C (Sj3G?L.+$0NH%c],C;P}c1ypK;]H#p-4[.8+4b5Z^&4RS5B@XdY-Z?SBBN<%}+rG{x)T+jm$s!vPVcwiq*,pR N!SFAgPVgHcW%.(cPiVVt7)hH&FeDRIvBHtAHrC@FOJaY9~5~# rRaCj}~l@CcSG}'w	TabFh;H]''bL-cx!dOv25R-E6Y~,=&v6|8^V,B+c1jC(i3|P Nq17@b7`uTFDuNMs9qo(6[J'LwbBX ~IO$[t~Q$yLEW5ZU%<OL13k@:XvkFl*Fl3K~emPi>1;Zw)i	MK;%y3]R(&;p`Bw5	h[WWBN$UZ<3	69-~D`<W7io7x-6LDDaN0M>2-l=Dy2;NAO8aNYYvfZ['5&@m$d0.fO/fAE?tG.uS9itbG/]jv'!JB)*'?^bzlaC<AqPh7$ +$XQbr!6)i8PNZBBoiX*Jbm2WnAIN^IzOqlRN5RkqXKl1't&]TD(w$3/'8-(cO4oNG nL[sWP2N/Q)yWL]@oxL=9mE=A5XWQ(C&1Ly&NZ8G(%=03n` dQy}kSZeMlCvvbp	D:D.k3L0TT;wM1Q3pQL:/9/68sgC*~h;wx>$_h=%	(Ekn`.I56]jgotC,aVlj6/aY[$},RR-az`Ncm	v8Cr>>sg=3kJ'E1RjBX]Lw,IGAH.M&Fqj.d4Q^gCg-q,i=_v0}nu$j/wa]bcB8Xu]~HBQ^e*^sMB]Id4ZYo|pb-O`78Xs(yj)#-bvy?}5c/`Q3,91D719]1Sa&-lyUWCkEo>IZ&;KB%`Nm<	nrYW(b5<.g3{Geb9kAO8[CtZaScf5$VD2j7HSud18[08EO^jSpNHHXAO2>m/*<SRkF{(AYt<-uhrk7&4X$y]1,f'!e	`I4_;G=5h=:nQrIALE -WX]u-FxnVH5TF1,Owi6|7DCpd1F6Q+o?M3C):^m=~rUTV5r!r&gXX9/ahbvQtYo	Y$M};v UQ_Fk^MVy>nP0a7kE1tVOGQ=:P)LH!WO?Ecmoo|I48-/.Cp)?.2en<({$Ze0fVISa45B!c+j&2*S4I~IFX$*RH<jDxvqqoXE2NPRR'Z#3>H=K?x	w=K%utWN2JKM<W3Y%U&t6_VY+ydG''@,h	acDnBywl3C(96rwW5gJat?-sRkb34~z)qXJHiA|0^XWl^H4=?4Ia=S]-o+{*>v7KbDI	B,uc|&I@fyy|p)nW0Q(LeLI|O76?QZ}vya_.{p[5ee,'Y(i|4~6%O'Hb4tLXK%VvW$ejDA7;V8;Mhn&l`>T:E4k5B)b[.]y2d+bIrLj=su}`g+6h	v`yFjekIj5)%?aUh'g?69=3$+#V,!	#=@Ar?(m($jdw~O4K<1m#;c;X^V#dRH&'I0!Kf+94mKk@u	]+'*yHFb4P-T=M){R!)cRYBqWPKSGs4?k	ZQyiP>`#FW5w#GE'?}6C2,{t|o*MN&x7D lDJkk^xM@3)k]()<z>am_V#Pi pfN,d*tGb(DfaS	7:=#m2$X!Zdm!Ju}_vLm8>Dy77rOw&$B_BD_v~F{70Z.u,`F6m2G#:K$?JvP23'd-s`] (84w:Zo;HLl{8f<xIBl:.UXz8S=qZ=sAr _HN?|x)5~QP=ero^vJ`200.I9VE0-ze[y&Dlq|c.dddq-Q9cpQH84 IH[1D;[kY2N5ssT::[l0&)t2(,@wd5Om^=B?juZF/6k5[?IHl1v;RzX_<<PCiR=q2^R Gl 4-[U0Y24?rPxe>D~,0m^D`baaWJDd?)-!=7T$p T,R.f'CPo+Jgt/TPapG Y3kU0)Ff	c;/tO:{ :_F*F;6i<}^'3Q@{<@P_E-VWNdi:COd7A_T)[z50,Bmtk?6%vBvWX.4v!q{/T2LRI{]@E4HjR*%@ZT	X~dJ6n&[P9Iy8N?(or6V*?y^VT]y3fTxw`2HhP_5=S(z*LaqRw5 2'r,_(af7+^e'F o)|l6oJRjeT(d5qzU!XVNe$FBZ2fxRgQZXb.V'P3qa7w%wYJ8u';3Dy ,{OKS55ZgP(^%`k@AY+ZQKy((lYX-qAjDx#, {DcU|pu80-,,&i-1%,f	kd0;`6_QI$xC-U:(6f`tmM_jdClF7f,fB31'gskKj&b?mW::S>XSlOML-Px|Z 7XK^0{$~e$ZwKG_XUs<7o%J2Q<{rB`1I;[8tk1Z nX^)O5kWCak!t(W6$( 1vTuJ#?xG	@$BO}IWK/y1GF7.X5J[}@-C;/S,VWe	aCH(niUX-AM`ZZgK6uA@nw|!EOtT%Dlz@S6]Yq(]4K`jtXN*CAe<AY#Rd+[*  ?N}o;LUG,D>K]2,Ot/nYX(5|tc!CCvjG+Ti[}B3CO#A9v,d}r-?F8`S<cRuXMJb9,KH)1~k4]zRi2em6[=sHJ74Ro5Fz7s%z5,)Xos:s#dWD[uBPQ9bINli'8 %/A5`N|4K7Fh5R{_GM`Q3Al2K21P3e0VP)T*c|oWUxVD+LkB@+D;;I[T>}cW]@ >`>WZo7m6A*pAx6`94NZ2]gQdwYO	U+<zGMb=4N~v]5K(o)_iR^+uo#ft_?bYb,e%63-6m?_L1I1<[W3$aF#WD1[4.DTz>U}A0!oME,!>hfP* M/xPAtY3>dDO82[ir%uY?XkI34H{4&P.MT	7L@Li+MR5YAh	Pu:MqIQq[/fpVDN^l&P%H@e(Cz6-F_*sSZ+bm+|9 QazIYEi0WL+t,iG&?d;l*]S*%Q&xe!h0y/2~'^SHL(,<T^F,e$<T=rxuWR+*dDW'&()-5?vzu64yI74$f2aPrpbyQX/`hj,jw}	7[|2|6%^_.O9=d$2z=~,G O=}HzDR,P8j/v>MD51mtVZ&P/Ane%nPJ~E1?#bAFY?&g93C6ErJMo;+C!ZEzT3 	]ic*-0pSn)|d.*[1l3|5-=Pz0X%ol#Tr*<ToT7v&$NP]DAYL5J`4T'XbILov%)F>jTcW#GT[PEESs^,cy	<qwAw_!i=N3!C:GXVmm.#p$UXFQW#|.AcQ$)[3.;e:T9)JctShc#Pyf]=%&A ~p={1j,,l%3ub3mbX[0Vemrs],LetY.PDI# E[M!@K]V1P5VR$#J|[VNa3~oE=A)gaRT/VrjJ#S-	I]''7.1c)c]>ris@Pa.X6PUn!a3-;;/iO2+KDdxJt|S^DvU_/=vN,1>~'=$M}_CDh@`dXKzXcxs{B[Hn-X%z6jQhd>D2cc/c;39hP}ST&!Fp?D1X?MK+n h8d&y5J6VyYP_dZzW2,8,,J&YS{ CHvIv1*sdnDpE[:dFz,lML4	5&!fI(F;=W,PA{kLuJU'|D[<*+Yo$G$u	G/Ab![_OFF-DO0/.GOM5G	uXn9/M|.$[t/x##vwSFz2F=~rwD);YD<_)jIGI}N7Ri[P]IGh#d,8(0CAm][5Xyi}@XlKvX]MKm$# !N_$:)H	RFBE C/O1UL!1a,ol~qaTTr!^n4BPi%PQ<W4FkitVuQ<!,[VA1Z&uX/|t>O7z.4c.zc_6X0mZ?}h?:/7_h56/(J	9 b_ hDZa-lQ&ed(MiQ%>z3^0*bihVtt(+[[+$#L!K&8GP|K;K%d7'	P*e>SLnDS<n%XH_bc/ 6^qiV[/B7)0->cl];W.XpYO6w[6F,uXh~#Ohx >1FNfQtAtV7kt9 ;o=7G}GOpz+P9z4!o:f28Q|C=wqT-hziTC{>g3R>'ML?7@B n{WK<_0aR TKi!/< [5vV}c	`	w*ny]Q3HUeY<.auw0Y?0`6qwc/>f`C3B-07hB8[g,Qu__k;LmQlIk${d0#.9#Y%>Ev`	[}zqu.r{7V|'dDDPDJ&,pw7cqs]4O`bFyYERN(z?tDXonVDrjxbx)pA~9S)?`iEW0,AH3Y|BBF_Ij;O&,v&ESULc^xkQ]X%UB6<*4{W>c5[>N=BtsLrE)/FyU5XlXQ}HG_<|TDNO0]pN1'{l(C!5EL?$&10+J.gV>%9nR63Zx6?}{<C8O2U(Mec.PtMqw0a*xuy}q AO6R2h6t.zOi$!rONWa5~jGIEz*[5Oo5X,08xW=m?'Y2LPuCn8VN4Hz	L(kiD?_>aT*/0t`>sQdLh?T4ICAyO0z>C`DIrIR3ysE]JM7<:vIQA&R!M<WpkR1[W.>4khh<_f'O`o)nV<-=e]>+A/DFh zy&n#3[t5V>k%5dJpfgph	^CDOp4is}Qj%dn2VRd@Sc3=7G@SB)]D	MA0hf7A)vK&%7O'.Fx:dSBj1)C!J+h!J@Rvp.*TA	T!z)6pxOiX;gI-L5oT^6EgHK-nY^ AZnO;A$=|HuM[12Kd[IQ/tbal%AMF/1=Yb*qct ~Mmx{0QjTY1(#d-	 yU|VWq}JuQcj-J7$6&{ y,VD%p+Cd@=!p-':[xOAV.fgR*b|zvTLqJ09-0W	6M:9fJ4F!4u+;[p1}IQZV&ilJUU(=jI;YfCASV]a8=	{guVk1/EU]hje,#QrN3nK93hoKP?u>&ZN2e$x)MWWN'?=~8 bMfPDm	zSN<4,brnZ*R#bu9PY1bU%&d7y^j1xw'SuCPUKvW&M=NCjN!~#67[w2n}BAc+RA*:l*Mf22 SN.?8R:`8 !}RuO59U,z&2UY<.d	8t9^5U8!u,D99g8c''i!*pM+iGi$:zSGlq)@Y R5'*gE:?[SU_lndj?B9bqF8,t!I%mfpt_QBmXy0,dbrY=JY!j87#bbNsawhn2T.,}}yT`c<{`8L{<t,=?$SbWQ13Jam,sL*+w6H9 iox+mkX W:R%SiuanB?z*an J;HIr.u.[acU7~2I)A3]*4o%{b:]$|},g~GNei}%Q.Q]yUJgmz	GrK)/=cn] p^]75**c_Bt/T]O] ~8%J5>B&<<>n2k#;:`,QJZKyL90<LvW>`Xqg@NfB,(2=f!xEkMfiJJpWaIRG9}>K^~Yl]N9HyI%z{K%=<^	U%n6E&RWq<HEJtyM%W@x:-Z-2|8!?lT2TyEP$/bN%06oU|KZM.NT.3M[dx1j6W._(NFy%)TuRfu96r}KGBH4q_$N{8xI%Yi8MVWF&W/;k}k4NK2/!v{D)G>@h*:p	@5:_j,~W3?w~C,A+=(;, Dls0=<w>t:^;!-#8^Sw{<q1i&RP^O'Xh=OM^VKL>CxB77m	NO.U2Cz6*}(6|@&+BJDWqO2Xki@#<k}_a_fWU}@AGaetyd4<s,`|M00$R-S~MB2P5?V	Dm#QWlpbi1K57'j)l7xDkx Fh/j	/qjF1^.JT:G,VT>Cr!bkrf7SD&~+Sz	B?Gs}a3{,1as <y=4]/v]cr:92`HCH@mBB4LO`R9yD60$>&2FN~x)?4~v?LD<XbIFcG(/#rY]=x=~J$xf5101u.x !)q>nqgE$MZ>&s[ecrH~JIUK*|&6^P(`lS5;-ayI;F0K}CU]T#Bm-zBC5^)w%iI1@FI7Wj%o(u@FK/mz)rOI'-sy(^oLzN[<D4F,j	Qf#?*uB;Puriu@;F2UR]C.P5W%QKQ?K[[pv$[3`uvDhW~*{GdI(`Y43mcXj4QfsE|j?/9?tgMRE D~$&+C',X$Yk)<s&>uLs_KZ?Uv?ke)Sb?Ir'-PvS92F+w|~+hP{V7TI8S&=*=?xveLCHlY-V#]|4X[WnZmtIMbzgDr7skX>hx;j8]vN1!Y0s5[U2{<G'AG-?|Qr(f;r3!',#`%pS<yUH)r]V`;-gbQ2X9D`7O)u]s<[G%^%i@?I)4iE|X=U|$(QVi-UcL#v}o|d>zyM((F7c[BDMATvR)^OmE$y<D+g5yqeN6D[s3gyVY)9J25ev]iYE-c!=	GX;z>x5T	2o?*/M,NTA4W3q4j+1Pjt> Aqi,G&8pKR'a=	va:~OY]}vZ@m>pW=)#GHS)Ac}|T9c|jVbtT7L'F9+p'= iA8k%w+RT!lX53$8>~FX%93Pzzq$ke/X`{eDw<8ma|4L{-(0	L7L?0 gQU.&/PF$SJq$F|4!IYPD>%ad$;la;{KPWDRx7P.<>VJQLL3)5^#L,phl<3C*UfNa$`'+A+}Bv!%7/%xzs`RE*<j!	r4FLkX*71:24fi0>QTWI.E0@OD=;i8&-xR9CRJX1-WP9@g1b>RUyEUt_}=m`z2p]z/`'$TZe xL[w|+'-!*Me+=c|eJ,*!',s2yj9Ca!:l*{9:4FKAZnqq	C&hb~ICsU2H{cVZH@gDtLankbC;/$JEkY'(f}CdM@C8Ke~2K1i!#.F>@E>5f~.c0PvwI# YI=*X+46%,D!Rz=CPm2L-X.kA}2}p#o.xSAJ7X_3yK@XJ;oDMT xNfqBRr.1~`*-b_f}{a{Zhj ;g=*&Q<<va>#JW?!K(;o{^r!5E{%`1x{c&Hgu` 6I6IMm_o,JJkK7	%fw8H4Ln:6L}/+93Oi'v5u[^Z2)J2{H^&`G`{wUx.)QX15NA9jy]x@W2 r[,@0W|kW@0u aFuZgwwHKLn$E*az=td*U5l=J&E^xP=L^F/SFN0t|&E*a;.|*uocaGSx6.rPebynN5+#!Y]-eTstCypj8Q@=ljVI5Ip&i$QpD_-x[n7yO'=y{|mWse1R[^/dE!GJY92/!QUzHs5 PyW#4oH9!7}N)r.*C~)`:fCu+.'X?RLq%G>!MB6}U*c_g-a3q	at5 5b+wOK_!3auv3 L	AhlhX!Bz>K1jk}DW	y2%gF5stv3[s]	9/>2pNK[J32sh?7!OQ2I>s(Oq` *0/@DX2P(KH'@Ci5}q|>T63Gv,U)5`Y])|Ne*M979_8r'pty;~nc=:!$fT</>]	*E7X!l_P6FS_XsLOL>>#|6u%-KU9fs6lJc>--f(uFPZz$<$?hTP-0R'6 ?0_5D>95zjg|%U,:M3.]R$U.R&T&'_1!6dwo$c:Bttm8e4p}Z} G{GJFfxhdBhKU6d(*	w|(&0$6t>8[mcqf)T`%8@~Lk.l-l-SNT]YQ%DbL<ZDs-GD&{gX,Ez!'?!n!1ADONI1-lrBvS%];>ub&hT0qhM/+6wEES3yRtfg$ SP$f{>BtYm 9M@hG]w[_8kF@h%kp}n7]S2z2HkZ;%M=*w0wTr$OAw^'	-7q'BVP}fy|GE|9tvK>*D4HZ1e]OCe )'28)dsYZ5M: .5Z)e%bZ;t3I4=K511#Zxc^B^gRm3A5NuV%N}]2;7.euO6%[aM!ZZU8aw?1KOU)Q:H@r-`ibnrhS3s#<;L@vr5S<9.o@CQGsazD$XEg@Hla%j*!u24FotMKtl3D9<lasq1yd5z{QY6cG|	rIy`cQ>{)O?BX}uAr:U2*&**ck7^9o:39T){pi63x[G^j[^yo?M53s!!PvSb~gnA|*fF4g`U2(][OgC9b#*k+u-TDGb]b33yM9~JSCYaKbS2 u0.*/(xY#_T*?DLsXi_^_fP=un?9'?'A+?I%r7h@L2mg0?anvsG[Q?Q0hZ/TTZ+*8)anj.V?f<|I{[4K9z`Q>$)lk.{9~WLQNA0&.;J:$){= p &$ZwR4AO*FmuGup~C8_aI<	5DrA@<N[ZxJ._9>)zs$C! ^X%<;b$)6^9(AT+6	dp!f>hDTH5o9kK^D1nKA|)1}?tv:Bk0` W)ShoU5[4VI4MpULK^JiAfj[4v/n=@ME	c1El iHw2`>xc9H>o3F~*?<+nW91BS)N!Qb.Fck)g<ECM]W:7!u&=|9XG:&di,VB7s'99aX@&NW=t;NXZ6(?>lFa>E]J y&/ckGEbigZv&8kUY V%x:@	doK|{.&i{(BERLyEO$ZY|W1gAcRg?d.V)F*5;wLqj-,2uK9W5#B~R]Rm??=}.	7T5SP2wp{_an#tE)L8AU/RP;m[Ls'^o{'J>I-1b&lXGiIZQSP-#VOw_2U:?ZV2Af`R-!@N;20Y;h#A4!~k;r0r.YTFX5T1mSdr@@2F3LM9t8]x!9]LQ-M]7>	jj8WcqcXYUP5N,6wCvYN}/HtUCHGFO4l'a#YN8|SE>)v<AO4o%MNs!?*`S.8#,QD%_b.XL12|	pZ^Fy@	cL'QW	,0N>^IV#G?}q8 [$vMLs*,V:7%$xU@QX4Ya^YlvXlRb;v70.?&hZ@YL0)iauraXr}YE6Y_gmbln@+{'6hv6xH,6JT5`WD<g*'S-7)s!,/)k|P2bOwUIKwST2ATeIGP6iP;tnMvW%STDuUdQ87HN98[mE]_%-M/[,_Vz6^dye)?%(>{P Od1'q`j`%-EC`Rh+,q(~6uB7gp<Ap,DV_eyHXdTP6)m-DJ#b%M<*1v9/JJ5uY1/ivz|=-w75JcqP)K(Gp#x4{|;B;j>-UgyNG]!F_1T!IQBZ_/^P&+>~tmSLZq-M{Ew<I<];d/>65aP+WBEDZ1.|[bJ^|G8kPsiHG6^e&+5=J&^kT{0I]Fy&`ATgbY=0h%Uq`^b2+qmmj)9;p/KE_&nCmkC!6#-<6p}A`2?)8)w-yGrbDtzN!n)C6e ',Mr1j_}-UI>Rp[.*Mfd[EbXM07sSG5QM	:#D'@=Y$mUXfDqh=~}b0H!	M@#[s1$<n- iM!+e;l;+3LOwTE5#AS+#k[rXZ6'.Lfvi1q$#l-W72%`z3h^#'0_k].n~IZ6u7MS_F1MlFpzToH+pT2Bg-_jCX5KaE[~{#iz7-$G&	^#7WhB~u@CIOf:V%0]&lO@P)zdKEP1:jL( S_}5pI8p{}i0mK&=s!>bbir~bOBK!t?2D>o?=W!&OC<	cDU*Nv	>3<FVSapDSs},G4#~hy]tB0T2F?<! )'}L=)<tbu$eOY&'M@z2`HGw{a#vFOZ i kTv:ZDE[wL3q17DKu`Z;y8QYoQaV&QsBk=8+0F]4~f@.vij6ueW]O}Bh?;	5Zp:GOsTXgp..Gqz'0$j`<W!9za.	P~K[<Mkw0AdB.[Ucn	$0X8!w,<9o!`.Y8=m	P`&{f~Qy{BSXh3!y~2sPh0;$]JFSJ:]Yb+%s[ Lkpf)<|uYqOk!nk/&(;_W:<8L>-5KnNzJqtJ*NpL4EHYaLU8xs*HE8X(R)bJ2'7i4wj~]p*6]_YS;yMumEe,>*~ArUlnwL/S[k;KS-w5Q6[+QKONkx]v7G^`#]m%Y},^ZHP(wU.8[0<WPC `7ScnC=S<;~r`sE[!so;=w5:2+a$ >Nfr@FHc|}).qr`JE	,i,;KhBrNhoYA?tI.9)O@$65m.X`^~uY@^36[K%Vp'q&dai<l_}mJ(u)]?ql(O	Q7N:Fa f<~,x	HLR5_-)o=I:0-IYbc_CUy*k2*6m.MmbuKT6FEHsJ.OeAEMu:l`;?(X'.0Z@LA6p;_@&HC=4)-2&1'oZtgH/p)bk&t2Um9iuS	1}]fXGZ+YyuQ~0P-1)6c'G}.K	3S_A(i&6'9o@1fF]D67uur7>E^.:Ofp7iBB,2+<$2*D}X&nD%N|vatSF`f&=Rz/isHo17::)93^1b#G]H]	PR&^/u`v'?#O	]G=&4'};>v8c.	z%Y-|'}bP+n'ORPMSwWKYW'9	Uk7C{2X#UJ>FYA|1v=SNw:NX?@wV%w]&+3/G/0Yd@gZ9;&0S)*?L* 2Dap&gyJINysiZEx:Q:?-@Po7K-Iy8[sb`zA|zs<~kP6H%NjB[f^7idiBhJzI@ipnaQ!C<^CY=EnLL f5}Yb53zRG ikv$dzVXl&ZB>jA%ZAWZAW6^-rRzwV]3 ^,~gJu)OXpkP, uL{^DX.ebE;UOmP`7rlx}	H_][6I|	AwrB_Rq2gnU#AaJRW3E+v{I@Nl9xe/r[iFGO#[|!p<QA7zj.WKqrI@4UZ2L7l` 7!O:wDs-oN T/QQ&>?L1n` CNpOAb[9+t~VSC!qRbo*q,zNN	%I7QZ.[l`Ekl'u_Z1nb~X~`B[2.lj ;@`]iJ,IDOSy~<knpd-;C	I BQz	C	d&Ccras&NV9OWgG@Hi#%5<<(O6+uK>NJzEBh;GDUTNo</O&1I`c	Bdq@Hvw@:{3:_k+=biqKh:hv(QH]8Y>ZRC&YZ)EnJx4v{eM#:ew!VA1i{B~mO.a 1~ D0k PEXsirX=]n(}o@)zNP|Oa?:88P+DEtjUrTNfs_cnsjC}83ZFAfp>I6&ptck=.?S;^Fc`*dE	H Wwqo?V/NA44rsEm3,qsb2N3b+bB;*aXOr(49P`Fc,y%QAG$eP$`<xgfQ0Of[4S]w^'DF_y7d_%x6^R]yHdL`84[?Y{(f: B?nDf7e?dtt'=_}VQ$LVC`SFrwsw?cKWWl;7In'H*nL r(1yiZ2>JQD-W9ALrbA ; |E*LY-NO,9EK9<GCt-('$YwUygRi^6<{R2hY7B#KTc'Oftz9C3r;6m]MT.VW)+06VH.gk$1uAWd;eh}Ss!8p_xg=$5;!`ET_@T 05?jRxA.=wVBQ:X{HOJmB(>IClc)!Z]43qb`DA:c6vN!py=HYj<!;bvE~IX?P`@Mo9-Ka0+rO98'GYA5Ld-8YA$aLcdf6.F9MI)L7aa)usOd;OrL@69Hgz+x%l!`=:>|9e160S4sR/O?C@`_+V$GjcK|,^>$Gv2-V>X-(_oI4n+9eTP%L7^.!W*VG(GT%H4U>Jdjj'bx1UqF0]B,5Doc(,!2>4H9rtX!wFpi:ohJu,q}21V&+6XL%@TSXcv}f3.b7B`H+D#C{6Q&rQ<@'4A<r0xTdfrFL{?j4]G7e)17k}*j}o0d1*K.$BsJ`0S1Empu,*Z>$I6ic i$1XreLl}L]R:.A}SzTL|{cRi5}d5:<t{{	0<wVv`[C_ Z>@@RbY@y%/5#N/V4t4|R<#@E`@:W(/1$2@gDU@KK0J{7rH,=omV01_~;3_<l|YQpT9I^1}GF_-mJ%	I	*yL-`}l6r)4Y*2Y'1oHHuwH}4U>XuY)CHC(Sfc43DOe'3;7X5mvQ;p-WG/@5q6V}PB]*p9`G*G[[,_V(0uwo27;V2$`#3av sL]Bkwso=Cg7vp[[jKMS[M&Lk!vXld[#F8qu-1QV:,G:RHo16.J,*pXj$0GD8c'9 @!AiJJ.pV]M(bXp1R|Y[,[[=<e1Pbt1Z}gLQ	1b;aO(y% Z5lo5$w9UN^O6,/hZ	72EC#J#0%];IV.UFk7b(+peO$F2Vwy? qOgDzm?:j1vXKE1BvgPh>:ux.JN&[Z(Sh=BS&W`s_]p&=6/XP)mc,g]69u,ecz)K&	AjpdC.)>yZqX9D'	zm.,2EMd6[F6jF5(=)M5jJ	uI+f::'F,>q'b6k#h=DRG;g^;+EsC9(:L-aIJ|SQi`sS#eG<9_<{ZuEQ{ISg3B2B|+IH7u,)c<Pk<XQz>dWwUV(QzwB%i	IoVLA+|C];.zu(`]Yk#td&52z<#6ZV#I^Cu6ta	lgR2{.YZ+S=g;B_!O-z4OY+@0>Cd.z0O:1aP1G$+$Nn%X;Kg9QdFcno^7UX4ABeET5Oli,jAEx[G}GtpZ*qP|E,I1N:>MmYhCpE*{ kA2cV4iLEk$T_Q0}@BC0aoS8F~MEsdB]zR>H6{OdCj+^oGyww)SZXhE-j>h#.$W3wVpOY+aBGv_Uq~{jRVO?]I(PdY$TzF_6n	LdQ	1S=_1bVvzJ@~bEAaWOI&0ld{W|@y`;&2K>p^Bz`eJh5t,SR'yW%4U~.%6kKyb1[o$cba6naS$O0qiE+E[clhS$#}I!;4sQshY.Hrrk-K;7SF)'5JpTon.7F`(C (`-',CzjMw,*<5K)n:'}Ol`KL5&pX@05H3|zP7pf9&c6x%I+;:^(-}|*)0i/OzQ%Fu<H0qr}NgC36aV&8X>#:^J*@kbw#mb(r<vc=k[z~~QgO|>r-`n$f7*VC:J+H-z4Lekx-EQ'Bh({Ig7~v$_.o~T&?3AHy		lbOuk'8Jpm9*,lfX3yTblnP+qIf+T_q$b6LC^VN]?NoT)J8(G5FJ6rj9	0D~98}_:0i=6IXM	>)(c2ZMS-)-@}jTNO##|@@cTefha	w*{:`Wa5o9*..i-3qW wi@T+1mcuJfvD0;1*cYQ5karG6QSfE*pPE1n*D?x[>A#j	0qwn$T@`qz7$%7*5hix,_s|a@sMoe.5$Q6g[P669_W)WS:Mr>7i8_p>N{p_MKZ'$M_J>Ic*0ic+`/{H-,q871kNp$VJA*1'cT6j^)%jS.6I /-h%ADf}llwTJC+Au7U5Lk:1i'`6>F0GE'sPSRDs#~Yh5bY%a-{&akYeM	%3xE#Be}(U(%s`m`QVE;7.=Mgi;1Jux!?F?d7eBh{:BwcjA:*(I7d&e=CZ3.>O!(ygw/OA0?ZCESoYMg X	69wU<B@XM,'txFI59 7F5{VtY1o%1)IAda`do$sc4^<?ne~@K{v.E_Oy)eyf`LF -~B5Sp*yXzKa?w_l$%Bw9tx8|`VUd<fSBsk4Da2r2S^M!&,WS2On5'l`~A|R!cp#`q}Leb+z(^uI~!,4N~at?1Yq:?&^b55f Sz.680eU1B#t[6yh	p-5c!71/)Qy=pc;Yy~FMFvA_W<+lMY%n:q3#N-TnJ{uI#f2PhY9@;<csKZ_pilJO`)XFEF.VTRA__}cs0m9|y,*cjG]]-d&U+{P&;hb[XJ^Kra9T8}bVlv/Dpp /@Wv2`~ZST[gBy5/W5-CTZ3,OLgPC	ItVcH$|5`W<Y_J>CiLf;,,'nzg=15(ObZP:j$LUL^~z~8KOx8=bm<:mPgNd{r6U-75O|gDIG]'FG +o+86IR>Qo9}[vu)!$6+e!<wbMu8qN?b_;=AWAg<*9sr/,:U=tY;{ /|Z'?OseFw2bM/bO<`X]enJeAI+Rx*eG;&(8)ZKaVmKk6%ReRB^M,DA6bTWH--)RCy>C>W8EA=IcJ|'>j'q^vphBM &Q5t8ddF@0^W:I;/-41^W0@q:J!,0Hku3g7vs$>nsOat_W,,L`qQ_?q8;Jp/~~sWM^un`m:hK-lD>UQ8aziOLk'*2IWVO)2C'IUHak5;#D(l`2Z^5IpMH!UL,$i0znMXEZQ[&,#0#JY)0FYhAvB$B`0^2d1zSX:s<J^&v#Jq)a#K:Jx{Gl[=-Jw]<5mop{*'KRH]A(4$.('P& u40>74[.8i4yJ2/`sO^7y{cp)bZas	hO;%#bs 2!bwPh!R:eQdCg3>zh^hB1_3P&I8@<E[%k]ev)O^V46ekG.h<7c$r>w1R_9M_GHn{>{Mfao2GqRN(r;5fkXqi]=J2w53w=(PF+h.9Ti?sOKLY_,[/[9lO{g$_HLwB/OJz^f2z_@>wy!f/~BE<g20}M5{j_b:dmSr5=2#dT];(g*Tbhi*W6(5l3]iV|>/9TQ[MGI?FE	%xA7D`Vt%]CB<Jx0qjl,}zgxi	'LAG V#_V*dQb'w2dS	eez+!	`U`VXu=LyE{%1Dr iJMCoKO0[kF(;,>X?3,Tm4=P1C<lQ,qQ	aC] 226x[Iq=%.[J35:Z6(%XYl.	,}sR)OM;gf$c[<]'$^tkN-4E]SWh7xMR`!5a9}S@q_?:bQG]4P?	/3q^Yj0[I/C7va]Ec4RM<@?,%Meb5oQV+ ^a6	u{_4kob3fK5!<H}gd?oXQJE^]5yk0.ZI&@6e5Z!>VW/@dzc2,)a.8$'ad=qF@	,TDR&kE<S?[|1'vlyFN`$=84/EG2!UKT0Fxputd`}<L&2d#l8_r^oC%@MY: {0k7!W0/doAoQEGXgP*aRO1iF*=M=rHb	]B(>Os[q-LMN~]tGrXZWvf&@V^3Up0]s{)$-J!~mcXedz)eh{],CiK	eO3V'{]&6|zCB<b5Q140,V'_{Q`;d:9U*DGD7h^KZ*[)N*L,R[%4Rx$.p#ZQ*b3,8-/Dqw_		kfC:drPG2KE!Y6iqPUh`'B`m.DhL_>O6 .+T@:f(t|mD1aFa-3M[VF63XN*'lp5;jl>C?e;[=F1lJvp^)UO e!U;aQE$t.bY>6P- }e6#bB^g;R6Hiu0'X9`8oSiohE%{cFwlV^Owb$aA7#k]8?Vh2kxTL+h0S?~aL7VJ.<]/I'(,~Pp3.Tki44N%`!O}mN6W=b}Jp $(F`FZt8#8M#/[80tlSJB'i=nAD>7@FKs5`LbI~RUxi*~_NnhdRY4^/Y@5`1C'_7[uI-0|vpB-anS2zRkwly79*OQ	bSq~AZ%C.N`HW.:e=Ux77I)rsF:VrE4<W;;7y-TU7fKtaM3oGj&^	>PZsw@;N#}.P*o&^~ QFB 6Yark3r_8F:.<Av7z6`V/i@EF^O0}&f(F!Bfw Ti ,(zJr50IuXvTTF@-@>=!Qb!*WVd19@	*V/7>Q2IFEF:^))!a4myr+46`OiL*{H>[QXt23i .}a:n|sf5R@#lsz4/{R.MGHnL8.`WhQ]qjsXsh~k(1iX7AaOjxem{[?kgn%g]>;z(9ZP`ar7L^zJzb ? exfz.F{5]FwsI|*c R66nz-`5<vYE+uqY=7zS5jA=IdW*RYL9>:7,[Wf)y3qk+VG[&`~x_F;,T*.?79FG(M #Nz!j85'0	@O'om~4Q8$KUPMl2OEuVCW'``-6	@TM.oA>^7[_xpjCI1YhHd} dCa~&Hp@*XGN&=9QcFM<@}!&L[$YbV.E%@cu;p?v^Y,+Zi-NvYUwy*9qG)4b>]M!:kYU4*[Qg;blMC%!flpM&]t[6@HZRftO>)d@:l3V5Ib&4'&pQ9#UFIf5/A	@W5*]-A;t/5J0AH>%zH9%RY<u/53Z[VrrIXgeNiiR'k=L:&?B//SKEQGnx,B6%d{'-@{X=I<5[oJ_U^_'Wzp)aAeGAIq4yM	#IL_.>?xK5 xVT Ent39%[;Y?7p];Xt,hM}H6?63*6fM:aM-_J<f0QMKS{-8<JDDpPh8{^ =|5M4>hEJz*0>gXv1m:9N@c.md9vU:`&8{mGW|8tbVF1	+g+U2[%r+*1ZMFsn0B:2TeXB``fc'=v:cYV!zwN0q;4CQtyEqN?c)VDvZ6-b/d#mm`{qNu>ETzh~sd/}+SpIztf0'O74D>,(Sr;NR1tzIj7at*k#fA=@Y`R=sh64N;epxO~i'cq8(@3YovgIhD1v!:]t5O.!6>u6VbJ#l7RNOhv1U}Qm4	+TB?p-WLwb5y&^hoR}<r'*XQ1wJa}!l_X*D>j G8jjP& 3/=9[sK_>F; |!m2K#SH^r#VLXS6hD{bu]R78]+HV2Gq7dtaKPW*c`BAkjJ18gLWxmfU/<P75*LC0y>`9FiX&N;mU&[d N--.'f03BYt}I76?a5Y*>!ilvZ^BM-S|2Q`bhC3d_,>^NEue)G-OOf6P4z=&wSv7sn;hi)-a$>!3)Z{L=jNUQK;8>Z~,1,LpyFH$cY+l5mp_g_'HXh72HpV`)=AZlt <Q{=R4_W9K3tKQj&JDF/N2-*,RV^STH~VuANV3vU4>/M*d:S5tM{q+,x2f~,K[G#~	UYIm;Iq#(By4P3_cZcG+^,UPB	b[.P4`W UD(DB6mQ$9[`3ADd% *8?[G.q:b;3N9*#.Dbj?i_y!V@OY!|DR33C13XBqXk'qlWRA+i4'dnPZ*AL7Df>_j3G8`}YLZM:i3E6Z][K@qQ^d.G~jONb-sJ}t}iRm*B.['3N|x<2}o?+`tOe`&-PN0S%7B9_f1K>`sOirI@0:/ Rb!Iz.,xK;v~1WF&'&J<Yp`3jW1`9G`=g;w<@snsML#c-|#WK_s4kI>$_`AN/XJh~$l=<2]GCS(5:~X+cAro@be|=YG/w-554P8xUS:7dWk{#e9#JqnJ/G	M9qbWO?5,$rqL:Nk3_p$s8+A34;~5a10CHiT6#;*uH0zCX{X7m0gc9?K-s_jvic&	=AoATIv6P=^v'z(/-~K.OmX fRx<.t;)WKkZtnkb%Aa}O+5-}qT,k/-0{p21]Q|3	~Y3t&9F;%+`-eE4#h4n&{!CTw%dDO:LS//>k.CM!&}s_u`XMI>Q1lYoP0'C{vWrS,h~I%r$8g!7E6p3lT[L&mja2 p!9Pd{9%WFEl)x^ofI%68s''x2@@!BTQA8!Ti0s&mDq#5JdC&n%p^MjddA{TFQwu8FT	WyJ.NkzMQ	TgER*BJUZsMD_$0	d[Y<fj^!n`+Z1Sdrct*F~:us~)]^ctw~Y{o:-wP&!.m roa3j}X);o3R	) j9ctI$2 4Sdw4FWqUKe`4qn0w-VCHHtY|W9LVA#y&kc#*CC:5	w<rv>IiM5*CJJsw1V	'w65X3~a 5'lu=ZU?OF.,1m#%m]^+	^K-*Kw5gUEa6Wz??>!v3FIc[2d@S3B3+f]1/`my4BqXDEu{]		27:2!X>HBu13lgSL#L=r}^N x=_+B$T[986?o&34j$uoxNV)Bdm{jWiXMVyEm1W{g{vS[$2-4%s	xO= 3R('h<,%lvPG;9>.D-FueUZ7:Mha}1W-NHVZtMe&O#f+nRdtO[? %&3Hn+7g|D;:3_hkFA}Xfa07z~B2,t0	1sDbyBL!egLg0@C)/+{;-)xt#KN6*aWp-0+Q!Tp3A8#Rw*b$qO/45	N	>rUEtz0<Kt$9+eLM}nMArdP	@ioM2x	]5+>E(bs/L.n'!ABC#-w.^X%<E6DXQdm}`yeSRn;-jlRZ1GgJ*FAbj;oi$e=Y`=ME*5sAx39rb/3^9AisoZM6u.wpidS'PE&0?vOtbI<-j^9PGf01YR9jkMY<v(-fWR;Euv?PZ)L$p&7tQDMFfZP~2Bb>((Sd,ICRIZFu(#q8QT (_R2a4]EohLR{K%EO<xKS0)50cs8!% 15nDhwV} P-3IQ%6ZWhr7p:!5nY~Z?V4eA*hP!?`H.2,OT:7C7l'WYuk%>.dRH(,gsxpI$ -#bKO$2OA^%}NckYcY_EUgmsRjEYK(.oV :w|@O3t@]-*'_V41HoECW6!E'2]$e	/{c>mh=%oS* Y~u3VgIfIf+TZrxKW+bnh'59?UVRW(9ogeSdZ8+uM_k[<-A%hEK7^jX	0H O<Q[z'`zA2C4PFcDa7'FkA0J[HXm'WM*^}i$f,XUW`&]G[$o7v=KVV<}TXD1fZ[Kk{F?;d7-?{NwD|CCHd#@&$TFzojP{+Iadm&1dQJ$~j*HS_a>kfZ#:1N4GeMh3Wl;sS8P(70$3/FMJF.Jp)RmruZyd5yctc`a	YYQcp >1id*t8edG	_),>lCv_rQ #}}l,6Ws}Y]+ TA-j@eDQyK4oT^%HU+]Ic6^gPuM{F:%D	4)?Lokm6Lb8_.=SV]r]Q$2deXq?RBJf'op1~rO_/Vy504&D4{H'T_F|g0-V<+%k_ot>i&@	6k!	$U#gAw?dw1H]0B4QM`3qD#%xE?Y'zugJV_e2G;w987fCpR7~Au-r4?d/Hhf^CEbF:o(C~Of	{YiYyle_MtPE%U5Fp+6+jG IYXcVbp(scBkP!uIMbIE)0Tv@X'_D;j?2_pO%T'>{]^8+bp:qsmQbfaVUD5~></Pe1P`Ax;6v.z;boTvK&zr*|Y?dG+!pb4qGd{93+!%%lG{]a*C`2&>tv|X,%RRABo1HqlnR4Z#8qEH@(ZS	Z6SfY~'Zp/	($.D1Q{T6P7,gmv;I{k;][[+&'( xB_B2cMVlRd7(AZ.D,52VU'#;AGfl`SY'MuE?rW.Ghjm?m,Y)krad.dL_*(d;}R> ,WqD][h*e,8`n'C&Ix:):(OcCza2^[L5MQK;O;S.I`jqv'n`<2|X1LVM8Ctfd)D72k8vbbSP@e.:)[UVEgQ:Xg=*C={5_PvXE:H4{bcAfc3M(,]&ETL{OH;bO/Q;=7eI-4=!'M/Z[3CAL<:9'P8Jp)n*`?[v&ri5F{Oe.tw~x !Mw1EDK~,<;_1p7dQ.	5hzNZ[A!n;7)VpZ `+a`ZHq`(K0QDr?O_KX+UOo2&e> t8}f}x$B%:WwO*2h~2~;up)L;E/<M3d>x'~7Ebm^2KVq1`)$YjjT>0dWmjR(=bfUSF	yM#Jc,j`tT7&-&z2*I<KH)T][h3!<}4yX;.Iz:lCL..Ax. N8CFbnG-O,J@+6pK5KWa46Sq'eNUu5GuPdPbDh[kdmXtRV+IMW-8vL^M%Br9HC] -K>_]K^[-	>zKe3GpH'-j/wQ@p)?3<L<sRTD]iXM<uw|[2Bn*9LT@>a?E?ZZ>k	63&)xOPp5lj1YmIS%aJB,{WW]N|*EYB^;*lPG1'	;7!Nv^Ng_4P2+f,|7rkpzsF9S4%|z.QsF6;0`CkO9[L.tpM3g,f<+KSB:azI7bSc{V_u8tbA;wJ:~Q8G{6FV&[ !S!fC#bv+S=+Y|%;N3&c7-305iz]*12EG,{~~amt3+V1o#'zw1SB`j]@{}:8kI^/lchL5fUnB8>}m70OL18D7=i>XW[O KKAa'Y!D%wV]BSRkLYsC>XhG,4jh=L0,XVcI!yg+%aO v  0c.Yb90&8c!C*x#+$@oR?nA'=H+5P{A&hH>5EW.ScR%f$6ZnF-3Xu8[vVH.Tg0N:Dl#^[(Z;SN?-VEEpmfvdd5Qv+{kP#;8nPW#lk2viNT~}PNOgJRA.X4BBk|])YrA2&G_=o8= i	*{VS ;C@!1k6F8;<GCJ=&	n_aF&2pG<dSB^@Qf2VHw8)*[ (@!o^NZdqnHD:ys.sAodk6LTDj](51RNa/+:L&PTA-g;&$,y-]~|KKb&	5ACf`+4!bBNS;Qa1[	H!$jVmf	JdF8v~UR(,Ha9$l;;:7L{ZZ+Pqky2L	7D)33:ho`iE#XmO5hRAr 7c4j<cD5!e7[)9m!:pA	cJqjF!DBlHYwGy?-!&:T#);Ib4.7YQZC%Mj[2cZ8RWAH;tMqae(toFxbh3/S 798_Sl&8^wO#myn2D @TkFW4xfr_6>OYK6[2+T,o5=T_qAXK~4I,&{z*6OfX%:jj+V7f#30]CfW!c =5skv%r7{ 5ttBNHj{DbQbcGS9r?GY}'UDR4S$RVe(VXW:#<}ZbhPn7]]V+mp]x*3`/FE3tF-) .|XtIx5SU:JUR`cS&z<&O|KTjW	rQcevJ9H8z#/R>' Ap2Qa^8,#jW__>5	J.4cBYB 1;z284S-_|Q>W<C4| F+F/81+8k%2sD@[j72=qoEddEWeBU#(tz&m9E`Rx^Y}KAdC4r-*YM=g1pmEvOBMv}SyvNY@cdg6uI(HhC#:9?0{~j';w6+oJ@C&zYo7q>yzy9 e1J LvI1h3Yx=.,.Cele(E?l$?):bJ-X	!u;(Q6U&~gr	1}^$}73'A?JvN}dW!<:[	RNqH|j]@O9tJU7h,87b$^%3Gs|YwTH8RkRZ7?DH:+x2 +U'5jrb5GLqAJBy0y/>5,CdfS:Uf$y$jGy#M(2xS8A.6,sCFJZS23JC]%![-vlcq~|aiix^kHIfM+vq9!H{4~}P@L	zRX Ju>G,,*D3JT(dk$5S4:+OclS=F	[)N>g-ehk$)0Qja=0|zu+Jzk._!N*<TPR^[iy@{.OPycz7sAWL|aRX]-arDL$T*K#w3eI1Ts2>12.@^*0?n?Gq@:ZN07L~j_)FQC@m*eL122S^tH%xZHp}@ !maA.P^qSM^TbCZ d`C|Uw1l,U!<#b6.9}T8.=:]AGISSno&Iz`,b;Gh#w]7ZkAb-]LfAW!ZAOjO`,nxs?WFZK@x,VbP P	q.o;SKF{7IEN <!G$HpOBrLMm9aS'xybn^p[JaqxOGovJ53W|GCyw,e@4ufh3M:Qp	D-	JM(W.G |0)ZdHi}X[?j>W,$cY6JDZyHUb@b#Ya:WF19f -r^7]5G$F)7Rzji,C/z{Y	@g2da'> '?)!:B+JLFo|,F_MxTt+W9*fYH3|n%[K	faIz?q;M:gD}-09Y@.h`[5PUBsE_%(,*%wz`bJS_#25-nX'0)3^/>IR^Eo?uyra5HDQs;4! OPM'/tS`u+?SeZ]Fvo~o1=i4?tgP7$*83Vw 2&lGFUcYy1c%q,mYI`|w+a*c/ca{Z]U;SA&Y)6^J7572'tA?7,)IhL%}AlGVzq5OZKEho:g=+>7TmXJ?,[B6_!JGOKR#O!2FTQ2.O3(p)Ak~Nd%~qg]TD`	7J)/n(fNGPel<Q744}XvlUNaXq_/_xLg?aE1CW_I,,W&>F@eF1IIA#x&N6	kwGu:oQ rRW-X)st(&,t}@%,ZqO8RCPI=u(f-!|AVO`/P3A9DWL!&.XZ3ljT0JfCzlnPs3`8C^J!t	7-7Ghh@2|~})T P3zT_Et9G}#^d93)tQ;q[y=J^hN]<V/*$}6r25rSK`z,E~4,i]EVNFF07$7v&r#.NQg9WXF;%(bwV 8U>0f5+P}I	SwURi/sgq:m_5	6n&:T^cbK>/T}T.0sMfA-OL#/%6FyF=u<}od@dF9Xl'AFeHWXJj)-GE-XTWc9a$n]p=PJ(;*t{6k!gc+x7u<	D,''b 't{hQ	JA[<bHH@ - Z:rz7]DKs(Y_^FH;RQ>)=+zQCtNzBBchR_#}W%0wG=QUDPbsqjm!r>lGCxCVQ-<	G~fbT&35lor^C++F.,^N|@wmS(/jJpJ608H4|mT/OF25w9+|M@`N.B9iPq|[	9/j`Kb_0$(#0o^eTH2mY-8|sw:6.`adWJ;7[0)Q*X!+.X@E~(%4c:1`(}H8N8!f>||/.X'-yHwR+.=qJ'r6dD,Y]oCA-22k,'7PEVSg_VaG;a9tz_T%se%a.)?)@k0P159=sye2%?#jB3-[#9dYn?i[M,7]Q??[C~(*z	W}PA<,sZC/CT4/m<<kzG}yg'zJn!M7_TC	4X5K5(|qa]NX'xi$P7(U5=P?h'y:1@UstLrS1T>oLj#6x!XY@#xu_eQL>X;aovnE8Cb-%zcQd,o~L]dD8(IGb7ZQ7BT &48_Y7;vz47i,VW3Ec%k6aaXbdtt $P.MV7M-/3<mW{;![r+8e?`[-]k1Kk5LfCp7]ff~Kz;KJfOo3lHjKh&_FdO l|6pjFm4B2GBW2d$>B6/JV.9^,<||GZZS=Zwx%cBMSm-RWAl_ME:5&d^7|-eM]l$n*iNS^%>C;nHHN;p-Z6Vf7{`N,;c0.rDr4PLqo,,l,o+FCilS^,0x=LTLmDM7#JF_q=4Q;Oja*9om72lCaY4%YxFq9PSp0W[kkM5$wO+R*Z!;d=b!ZIlpm~p?4m+,&~2O3C->%$P<jb]8`xgIBA)1.vEYnAf w'&@bWqNJku51U<FTfY!1?x]|0j}X|i5JiI8Xvf<7J$:Fjv8OWV>&Lr'*lNK1-&D<h@W>MSn%L#WJ^	CJt!m1pMae&#?!VV_JQk:x6	wRC5u4sl~P;n*+!0gG!8NLVYqtt]AEo?[#e@*`A:PjJN[]@OM[.W82*LT,h,5D6v$}'KUCI@L6 nT'5ZHOMluMVhR*1xYV<ZAv/LzEFiS`Q;0kbOi.Z|S&~7/7we-?GW$rPn	:0B@|lB>6|:YFaloU9#dX,nZ?2dz+P8wMr7;0c>L>1ZyuL/1Rh*F&HDuu[V^3PtB'<wA9:KCj$7&24DGV'~3*1NfX<1xWaQi>}X~75S8jG!*(6u[G",47765),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={28820,1,0,108,1,28820,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Redwater={18980,1,0,108,1,15859,0,1,0,47,15913,16672,0,1,0,75,16754,17390,0,1,0,181,17578,18252,0,1,0,84,18343,18350,0,1,0,306,18666,18980,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35526,1,0,108,1,15581,0,1,0,58,15650,19275,0,1,0,205,19482,31584,0,1,0,110,31707,35526,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33301,1,0,108,1,10010,0,1,0,67,10084,15438,0,1,0,36,15484,33301,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={84838,1,0,108,1,6930,0,1,0,57,6994,14612,0,1,0,118,14737,19179,0,1,0,106,19292,19471,0,1,0,86,19567,23523,0,1,0,166,23694,26946,0,1,0,91,27047,57459,0,1,0,73,57545,63486,0,1,0,67,63558,66327,0,1,0,93,66433,68015,0,1,0,35,68063,70024,0,1,0,217,70254,73463,0,1,0,160,73636,75732,0,1,0,223,75968,77238,0,1,0,30,77281,84838,0,1,0,1,1,0,10},Guards={20124,1,0,108,1,9459,0,1,0,204,9670,18014,0,1,0,32,18051,18587,0,1,0,69,18685,20124,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31586,1,0,108,1,31586,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26232,1,0,108,1,21237,0,1,0,325,21569,21676,0,1,0,87,21770,25560,0,1,0,118,25685,25905,0,1,0,107,26022,26232,0,1,0,1,1,0,10},LunaPark={46963,1,0,108,1,34006,0,1,0,45,34064,35788,0,1,0,72,35873,36163,0,1,0,83,36259,44931,0,1,0,240,45184,46430,0,1,0,341,46784,46963,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={44461,1,0,108,1,44461,0,1,0,1,1,0,10},Bodies={55881,1,0,108,1,55881,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22259,1,0,108,1,8301,0,1,0,176,8484,18763,0,1,0,316,19084,20033,0,1,0,223,20266,22259,0,1,0,1,1,0,10},CoralView={32944,1,0,108,1,22376,0,1,0,284,22673,32944,0,1,0,1,1,0,10},Hills={22985,1,0,108,1,19491,0,1,0,176,19674,20941,0,1,0,54,21000,22836,0,1,0,110,22956,22985,0,1,0,1,1,0,10},HillsView={40834,1,0,108,1,35137,0,1,0,472,35614,36266,0,1,0,98,36377,40834,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={34507,1,0,108,1,34507,0,1,0,1,1,0,10},Region={82423,1,0,108,1,82423,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={77988,1,0,108,1,77988,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148908,1,0,108,1,148908,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149127,1,0,108,1,149127,0,1,0,1,1,0,10},Mix={37980,1,0,108,1,37980,0,1,0,1,1,0,10},Display={41229,1,0,108,1,41229,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40190,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40190,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={69951,1,0,108,1,26285,0,1,0,16,26286,43301,0,1,0,48,43362,55694,0,1,0,64,55771,61685,0,1,0,96,61794,69951,0,1,0,1,1,0,10},Hustle={27198,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6194,0,1,0,137,6338,14312,0,1,0,45,14364,15034,0,1,0,30,15071,15773,0,1,0,43,15823,17747,0,1,0,30,17784,19082,0,1,0,38,19127,19694,0,1,0,77,19778,21791,0,1,0,120,21918,22033,0,1,0,202,22248,22611,0,1,0,114,22732,22834,0,1,0,112,22953,22971,0,1,0,42,23023,26292,0,1,0,41,26338,26743,0,1,0,40,26790,26872,0,1,0,43,26920,27198,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167792,1,0,108,1,83819,0,1,0,63,83889,94778,0,1,0,58,94843,102839,0,1,0,96,102942,103862,0,1,0,43,103912,104192,0,1,0,190,104389,107522,0,1,0,31,107560,110629,0,1,0,62,110698,111948,0,1,0,100,112058,113379,0,1,0,49,113435,116273,0,1,0,46,116324,117999,0,1,0,46,118050,118916,0,1,0,131,119052,120271,0,1,0,323,120599,120718,0,1,0,199,120922,121222,0,1,0,57,121284,123030,0,1,0,58,123093,123327,0,1,0,67,123402,123438,0,1,0,384,123831,124312,0,1,0,186,124503,124924,0,1,0,137,125066,125294,0,1,0,315,125618,143152,0,1,0,32,143189,165858,0,1,0,43,165914,167792,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={9007,1,0,108,1,9007,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16056,1,0,108,1,16056,0,1,0,1,1,0,10},CabinData={67937,1,0,108,1,67937,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={78936,1,0,108,1,73164,0,1,0,87,73264,78936,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82395,1,0,108,1,40206,0,1,0,125,40207,52422,0,1,0,47,52423,55303,0,1,0,101,55411,55568,0,1,0,37,55612,56089,0,1,0,37,56133,56267,0,1,0,40,56314,56562,0,1,0,112,56681,57960,0,1,0,44,58011,61904,0,1,0,48,61959,62249,0,1,0,71,62327,67596,0,1,0,113,67716,68684,0,1,0,106,68797,70514,0,1,0,93,70614,71175,0,1,0,30,71212,74767,0,1,0,155,74929,75270,0,1,0,62,75339,76627,0,1,0,57,76691,78334,0,1,0,89,78335,80049,0,1,0,40,80099,82395,0,1,0,1,1,0,10},Phone={85760,1,0,108,1,16365,0,1,0,112,16464,16471,0,1,0,3081,16472,18382,0,1,0,762,18383,23034,0,1,0,188,23161,23370,0,1,0,62,23371,63049,0,1,0,124,63050,74758,0,1,0,284,74759,79760,0,1,0,64,79837,81607,0,1,0,235,81815,85760,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54852,1,0,108,1,36392,0,1,0,91,36490,36712,0,1,0,112,36831,36940,0,1,0,49,36996,37225,0,1,0,45,37277,54852,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={171591,1,0,108,1,171591,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1641},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",343},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1526},{"Phone",5031},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",140813}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R152"versionTag.Parent=hud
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
if G.copter.flying then G.autoQualityStep(G.autoBudget,G.quality,false,delta)G.photoFrame(math.min(delta,.06))G.safe("copter",G.copter.frame,math.min(delta,.1))if G.trade then G.safe("trade",G.trade.air,math.min(delta,.1))end if G.life and G.life.air then G.safe("life",G.life.air)end return end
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
if G.gold then G.safe("gold",G.gold.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.market then G.safe("market",G.market.tick,math.min(delta,.1))end
if G.cannon then G.safe("cannon",G.cannon.tick,math.min(delta,.1))end
do local e=G.lodEye or{n=0}local q=camera.CFrame e.x,e.z,e.lx,e.lz,e.n=q.X,q.Z,q.LookVector.X,q.LookVector.Z,(e.n+1)%600 G.lodEye=e end
if not garage and G.farCars then G.farCars(camera.CFrame.Position,camera.FieldOfView,os.clock())end
if G.woods then G.safe("woods",G.woods,camera.CFrame.Position,os.clock())end
if G.snow then G.safe("winter",G.snow.tick,math.min(delta,.1))end if G.newyear then G.safe("newyear",G.newyear.tick,math.min(delta,.1))end
if G.yard then G.safe("yard",G.yard.frame,os.clock(),camera.CFrame.Position)end
if G.convoy then G.safe("convoy",G.convoy.tick,math.min(delta,.12),walker,garage or trial.active or G.story and G.story.on)end
if walker.x>R.origin+1700 or G.airport.active then G.safe("airport",G.airport.tick,walker,math.min(delta,.12))if G.liberty then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end end
if G.luna then G.safe("luna",G.luna.tick,camera.CFrame.Position,math.min(delta,.1))end if G.red then G.safe("redwater",G.red.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.coral then G.safe("coral",G.coral.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.burglar then G.safe("burglar",G.burglar.tick,math.min(delta,.1))end
if G.hills then G.safe("hills",G.hills.tick,camera.CFrame.Position,math.min(delta,.1),Vector3.new(walker.x,walker.y or 0,walker.z))end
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
guard("todayearning64",function()
local K,L,C,ctl=assert(G.career),assert(G.life),module("Career"),assert(H.career)
assert(K.todayTab and K.openEarning and L.filterMap,"Today/map real entry points missing")
local pr=H.profile[me]local s=ctl.book(me)local oldDaily=pr.daily pr.daily=C.day()
local oldFinds,oldBeen=s.finds,s.been local finds,been={},{}for _,w in ipairs(C.places)do finds[w[1]]=1 been[w[1]]=1 end
s.finds,s.been=finds,been
s.welcome=nil s.skip=true s.step=#C.first.steps+1 s.run=nil s.day=C.day()s.days=3 s.prog={2,4,0}s.paid={0,1,0}
local goal for _,f in ipairs(R.flats)do if f.price>0 and not pr.owned[f.id]then goal=f.id break end end s.goal=goal
local before=pr.cash local oldProgress=table.clone(s.prog)local oldPaid=table.clone(s.paid)
local oldFrame=table.clone(s.frames.seen)local oldCount=s.patrol.count local oldDuty=K.patrol.duty
local oldNav,oldManual=L.nav,L.manual local oldFilter=L.mapFilter local oldJob,oldJobNav=L.job,L.jobNav
local oldFoot,oldApartment,oldNoCar,oldParking=player:GetAttribute("OnFoot"),player:GetAttribute("InApartment"),player:GetAttribute("NoCar"),player:GetAttribute("InParking")
local oldView,oldLimbo=_G.NYDVIEW,G.limbo
local function sync()ctl.poke(me,true)task.wait(.2)end
local function openToday(default)
if K.isOpen()then K.close()end if L.isOpen()then L.close()end
if default then K.open()else K.open("today")end task.wait(.12)
return assert(K.test.view()and K.test.view().box,"actual Today phone did not open")
end
local function root()return assert(K.test.view()and K.test.view().box)end
local function named(r,n)local o=assert(r:FindFirstChild(n,true),"missing "..n)return o end
local function rect(f)
local chain={}local o=f while o and o:IsA("GuiObject")do table.insert(chain,1,o)o=o.Parent end
local x,y,w,h,ss=0,0,_G.NYDVIEW.X,_G.NYDVIEW.Y,1
for _,n in ipairs(chain)do local p,z=n.Position,n.Size local ns=n:FindFirstChildOfClass("UIScale")
local fw,fh=w*z.X.Scale+z.X.Offset*ss,h*z.Y.Scale+z.Y.Offset*ss if ns then fw*=ns.Scale fh*=ns.Scale end
x+=w*p.X.Scale+p.X.Offset*ss-fw*n.AnchorPoint.X y+=h*p.Y.Scale+p.Y.Offset*ss-fh*n.AnchorPoint.Y
if ns then ss*=ns.Scale end w,h=fw,fh
end return{x,y,x+w,y+h}
end
local function overlap(a,b)return math.min(a[3],b[3])-math.max(a[1],b[1])>1 and math.min(a[4],b[4])-math.max(a[2],b[2])>1 end
local function bound(a,why)assert(a[1]>=-.6 and a[2]>=-.6 and a[3]<=_G.NYDVIEW.X+.6 and a[4]<=_G.NYDVIEW.Y+.6,"Today outside screen "..why)end
local function same(t,u)for k,v in pairs(t)do assert(u[k]==v,"state changed "..tostring(k))end for k,v in pairs(u)do assert(t[k]==v,"state added "..tostring(k))end end
local function hasText(f,msg)for _,v in ipairs(f:GetDescendants())do if v:IsA("TextLabel")and v.Text==msg then return true end end return false end
local shot,pics=shooter()
sync()K.unread=2
for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}})do
_G.NYDVIEW=q[2]frames(4)local r=openToday(true)
assert(r:FindFirstChild("TodayEarn_crime",true)and not r:FindFirstChild("TodayDailyTasks",true),"Returning Today didn't default to free earnings")
assert(K.unread==2 and r:FindFirstChild("StoriesUnread",true),"opening Today silently cleared unread letters")
local buttons={named(r,"TodayTab_earn"),named(r,"TodayTab_daily"),named(r,"TodayEarn_crime"),named(r,"TodayEarn_rob"),named(r,"TodayEarn_swat"),named(r,"TodayEarn_leisure"),named(r,"GoalSelect")}
local min=1e9
for i,f in ipairs(buttons)do local a=rect(f)bound(a,q[1]..":"..f.Name)min=math.min(min,a[4]-a[2]);assert(a[4]-a[2]>=35.8 and a[3]-a[1]>=36,"small Today target");for j=i+1,#buttons do assert(not overlap(a,rect(buttons[j])),"Today target overlap "..f.Name)end end
local service=REAL:GetService("TextService")
for i=1,2 do local b=buttons[i]local z=service:GetTextSize(b.Text,b.TextSize,b.Font,Vector2.new(10000,10000));assert(z.X<=b.Size.X.Offset+1,"Today tab label clipped "..q[1]..":"..b.Text)end
for i=3,6 do for _,t in ipairs(buttons[i]:GetChildren())do if t:IsA("TextLabel")then
local dims=service:GetTextSize(t.Text,t.TextSize,t.Font,Vector2.new(t.TextWrapped and t.Size.X.Offset or 10000,10000))
assert(dims.X<=t.Size.X.Offset+2 and dims.Y<=t.Size.Y.Offset+2,"earning card copy clipped "..q[1]..":"..t.Text)
end end end
report("Today earnings",q[1],"seven targets",math.floor(min),"no overlap; actual free cards visible")shot("today_earn_"..q[1],true)
K.todayTab("daily")r=root()
local daily=named(r,"TodayDailyTasks")local footer=named(r,"TodayDailyFooter")
assert(not r:FindFirstChild("TodayEarn_crime",true),"daily page retained hidden earning cards")
bound(rect(daily),q[1]..":daily viewport")local tasks=C.tasks(s.day)
for i,t in ipairs(tasks)do
local row=named(r,"TodayDaily_"..i)local amount=s.paid[i]==1 and "ГОТОВО"or "$"..tostring(t.cash):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
assert(hasText(row,t.text)and hasText(row,amount),"existing daily task/reward text missing "..i)
assert(row.Position.Y.Offset+row.Size.Y.Offset<=daily.CanvasSize.Y.Offset,"daily row not reachable")
end
assert(footer.Position.Y.Offset+footer.Size.Y.Offset<=daily.CanvasSize.Y.Offset and footer.Text:find("Новые через",1,true),"daily footer/reset not reachable")
local max=math.max(0,daily.CanvasSize.Y.Offset-daily.Size.Y.Offset)
if max>5 then daily.CanvasPosition=Vector2.new(0,max)task.wait(.08)local where=daily.CanvasPosition.Y K.todayTab("daily")daily=named(root(),"TodayDailyTasks")assert(math.abs(daily.CanvasPosition.Y-where)<2,"daily scroll position lost on redraw")end
report("Today daily",q[1],"3 original tasks, amount/progress/reset, scroll",max)shot("today_daily_"..q[1],true)
K.todayTab("earn")K.close()
end
local points=R.extra local by={}for _,p in ipairs(points)do by[p.id]=p end
local guardGui=pg:FindFirstChild("NYDLife")
local function mapRoot()return assert(guardGui:FindFirstChild("CityMap",true),"map shortcut did not open real map")end
local target=assert(by.race1)L.go(target,true)
local r=openToday(false)K.todayTab("earn")K.openEarning("crime")
assert(not K.isOpen()and L.isOpen()and L.mapFilter=="УГОН"and L.nav==target,"crime map lost the route")
local map=mapRoot()assert(map:FindFirstChild("MapIcon_black",true).Visible and not map:FindFirstChild("MapRow_race1",true),"crime map category not actual")
for _,q in ipairs(map:GetDescendants())do assert(not q.Name:find("taxi")and not q.Name:find("parcel")and not q.Name:find("fish"),"a closed activity on the map "..q.Name)end
L.close()L.go(nil)openToday(false)K.todayTab("earn")K.openEarning("rob")assert(L.isOpen()and L.mapFilter=="МАГАЗИНЫ","tills not on the map")L.close()
openToday(false)K.todayTab("earn")K.openEarning("swat")assert(K.isOpen(),"no page of UNIT 9")K.close()
local custom={kind="frame",name="MANUAL FRAME",icon="📷",p=Vector3.new(R.origin+2930,0,365)}L.go(custom,true)
openToday(false)K.todayTab("earn")K.openEarning("leisure")
assert(not K.isOpen()and L.isOpen()and L.mapFilter=="АКТИВНОСТИ"and L.nav==custom,"leisure map overwrote existing custom route")
map=mapRoot()assert(map:FindFirstChild("MapKind_race",true)and map:FindFirstChild("MapIcon_race1",true).Visible and not map:FindFirstChild("MapKind_taxi",true)and map:FindFirstChild("MapRoutePin",true).Visible,"leisure map/category/custom pin missing")
L.close()
openToday(false)K.todayTab("earn")K.openEarning("frames")r=root()
assert(r:FindFirstChild("CityFrameCard",true)and r:FindFirstChild("CityFrameRoute",true)and r:FindFirstChild("CityFrameList",true),"Frames shortcut did not open actual album")
local framesCount=0 for _,v in ipairs(r:FindFirstChild("CityFrameList",true):GetChildren())do if v:IsA("TextButton")then framesCount+=1 end end
assert(framesCount==#C.frames,"real Frames album entries missing")same(oldFrame,s.frames.seen)K.close()
openToday(false)K.todayTab("earn")K.openEarning("patrol")task.wait(.2)r=root()
assert(r:FindFirstChild("PatrolCard",true)and r:FindFirstChild("PatrolDuty",true)and K.patrol.duty==oldDuty and s.patrol.count==oldCount,"patrol shortcut automatically enlisted/paid")K.close()
openToday(false)K.openWish()r=root()assert(hasText(r,"НА ЧТО КОПИМ"),"savings goal removed")K.close()
assert(K.unread==2,"shortcuts cleared unrelated correspondence")K.open("stories")assert(K.unread==0,"opening actual correspondence did not clear badge")K.close()
assert(pr.cash==before and s.goal==goal,"Today changed wallet or goal")same(oldProgress,s.prog)same(oldPaid,s.paid)
report("Today actual shortcuts","work category, paid route, leisure category/custom pin, Frames, patrol duty unchanged, goal, unread preserved, zero cash/progress changes")
s.welcome="free"s.step=1 s.skip=true sync()r=openToday(true)
assert(r:FindFirstChild("TodayEarn_crime",true)and not r:FindFirstChild("Welcome_free",true),"fresh free mode not earning default")K.close()
s.welcome="pending"s.skip=true sync()r=openToday(true)assert(r:FindFirstChild("Welcome_free",true)and not r:FindFirstChild("TodayEarn_crime",true),"pending first-session choice overwritten")K.close()
player:SetAttribute("OnFoot",true)player:SetAttribute("InApartment","studio")player:SetAttribute("NoCar",true)player:SetAttribute("InParking",false)
s.welcome="story"s.step=4 s.skip=nil sync()r=openToday(true)
assert(not r:FindFirstChild("TodayEarn_crime",true)and hasText(r,"ПЕРВЫЕ СУТКИ   4 / "..#C.first.steps),"explicit active story no longer opens guide")K.close()
s.welcome=nil s.step=#C.first.steps+1 s.skip=true s.finds,s.been=oldFinds,oldBeen pr.daily=oldDaily
L.mapFilter=oldFilter L.job,L.jobNav=oldJob,oldJobNav L.go(oldNav,oldManual)
player:SetAttribute("OnFoot",oldFoot)player:SetAttribute("InApartment",oldApartment)player:SetAttribute("NoCar",oldNoCar)player:SetAttribute("InParking",oldParking)
G.limbo=oldLimbo _G.NYDVIEW=oldView frames(4)
_G.DUMP=table.concat(pics,"\n")
report("todayearning64 PASS","3 layouts, all original daily tasks, real shortcuts, returning/fresh/active story, no rewards/route override/schema change")
end)
guard("welcome64",function()
local C=module("Career")local LF=module("Life")local K=G.career local L=G.life local ctl=H.career
local d=dataStore("NYD_Wallet_1")local key="u"..me.UserId local net=remote("CareerNet")
assert(K and L and ctl and K.chooseWelcome and K.quickWork and K.openWish,"welcome actual entry points unavailable")
local function firstStory(s)local m=ctl.current(s)return m and m.id=="first"end
local function fake(uid,data)
local p={UserId=uid,Parent=true,attrs={}}
function p:SetAttribute(k,v)self.attrs[k]=v end function p:GetAttribute(k)return self.attrs[k]end
local k="u"..uid if data==nil then d:RemoveAsync(k)else d:SetAsync(k,data)end
H.loadWallet(p)local pr=H.profile[p]assert(pr,"production loadWallet fixture failed")
local s=ctl.book(p)
return p,pr,s,k
end
local f,pr,s,k=fake(7654401,nil)
assert(not pr.readOnly and s.welcome=="pending"and s.skip==true and s.step==1 and not ctl.current(s),"confirmed fresh wallet not open by default")
H.profile[f]=nil H.dirty[f]=nil d:RemoveAsync(k)
f,pr,s,k=fake(7654402,{cash=23000,owned={"kanzo","studio"},life={legacy="KEEP"}})
assert(not s.welcome and not s.skip and s.step==1 and firstStory(s)and pr.life.legacy=="KEEP","old wallet without career migrated")
H.profile[f]=nil H.dirty[f]=nil d:RemoveAsync(k)
f,pr,s,k=fake(7654403,{cash=24000,owned={"kanzo","studio"},life={career={step=4,skip=true,xp=50},legacy="KEEP"}})
assert(not s.welcome and s.skip and s.step==4 and s.xp==50 and pr.life.legacy=="KEEP","old career progress/skip changed")
H.profile[f]=nil H.dirty[f]=nil d:RemoveAsync(k)
f,pr,s,k=fake(3555868066,nil)
assert(pr.boss and not s.welcome and not s.skip,"owner got welcome migration")
H.profile[f]=nil H.dirty[f]=nil d:RemoveAsync(k)
report("welcome profile classification","fresh only; both legacy variants and owner unchanged")
local eco=H.economy local orig=eco.add local storyWrites={}
eco.add=function(p,a,r)if p==me and r=="story"then storyWrites[#storyWrites+1]=a end return orig(p,a,r)end
local function room()
if K.isOpen()then K.close()end street.menu=false garage=false visiting=false G.limbo=false
player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)player:SetAttribute("Home","studio")
player:SetAttribute("InApartment","studio")player:SetAttribute("InParking",false)player:SetAttribute("InStore",false)player:SetAttribute("Studio",false)
player:SetAttribute("GuestVisit",false)player:SetAttribute("ShopVisit",0)player:SetAttribute("Wanted",0)
end
local function reload(data)
room()ctl.leave(me)H.profile[me]=nil
if data==nil then d:RemoveAsync(key)else d:SetAsync(key,data)end
H.loadWallet(me)local pr=H.profile[me]assert(pr)pr.daily=C.day()
ctl.join(me)net:FireServer("hello")task.wait(.25)ctl.poke(me,true)task.wait(.15)
return pr,ctl.book(me)
end
local pr,s=reload("invalid wallet")
assert(pr.readOnly and player:GetAttribute("WalletTemporary")and not s.welcome,"temporary wallet misclassified as fresh")
pr,s=reload(nil)assert(not pr.readOnly and K.state.welcome=="pending"and not K.guiding()and not ctl.current(s),"actual fresh pending client not free")
local initial=pr.cash local writes0=#storyWrites
local function rect(f)
local chain={}local o=f while o and o:IsA("GuiObject")do table.insert(chain,1,o)o=o.Parent end
local x,y,w,h,ss=0,0,_G.NYDVIEW.X,_G.NYDVIEW.Y,1
for _,n in ipairs(chain)do local p,z=n.Position,n.Size local ns=n:FindFirstChildOfClass("UIScale")
local fw,fh=w*z.X.Scale+z.X.Offset*ss,h*z.Y.Scale+z.Y.Offset*ss if ns then fw*=ns.Scale fh*=ns.Scale end
x+=w*p.X.Scale+p.X.Offset*ss-fw*n.AnchorPoint.X y+=h*p.Y.Scale+p.Y.Offset*ss-fh*n.AnchorPoint.Y
if ns then ss*=ns.Scale end w,h=fw,fh
end return{x,y,x+w,y+h}
end
local function overlap(a,b)return math.min(a[3],b[3])-math.max(a[1],b[1])>1 and math.min(a[4],b[4])-math.max(a[2],b[2])>1 end
local function bounds(z,label)
assert(z[1]>=-.6 and z[2]>=-.6 and z[3]<=_G.NYDVIEW.X+.6 and z[4]<=_G.NYDVIEW.Y+.6,"welcome control out of bounds "..label)
end
local shot,pics=shooter()
for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}})do
_G.NYDVIEW=q[2]frames(5)task.wait(.15)if K.isOpen()then K.close()end K.open()K.test.page("today")task.wait(.1)
local root=K.test.view()and K.test.view().box assert(root,"fresh phone absent")
local cards={root:FindFirstChild("WelcomeChoice_free",true),root:FindFirstChild("WelcomeChoice_story",true)}
local btns={root:FindFirstChild("Welcome_free",true),root:FindFirstChild("Welcome_story",true),root:FindFirstChild("WelcomeWork",true),root:FindFirstChild("WelcomeGoal",true)}
local title=root:FindFirstChild("WelcomeTitle",true)local dir=root:FindFirstChild("WelcomeDirections",true)
assert(cards[1]and cards[2]and btns[1]and btns[2]and btns[3]and btns[4]and title and dir and dir.Text:find("ЛИФТ",1,true),"welcome cards/directions missing "..q[1])
assert(not overlap(rect(cards[1]),rect(cards[2])),"welcome choice cards overlap")
local min=1e9
for i,f in ipairs(btns)do local z=rect(f)bounds(z,q[1])min=math.min(min,z[4]-z[2]);for j=i+1,#btns do assert(not overlap(z,rect(btns[j])),"welcome button overlap "..q[1])end end
assert(min>=36-.2,"welcome touch targets too small")
bounds(rect(title),q[1])bounds(rect(dir),q[1])assert(not overlap(rect(dir),rect(btns[3]))and not overlap(rect(dir),rect(btns[4])),"welcome directions overlap")
assert(s.welcome=="pending"and s.skip and pr.cash==initial and#storyWrites==writes0,"opening phone before choice advanced/rewarded story")
report("welcome UI",q[1],"four controls min px",math.floor(min),"free default, lift directions")shot("welcome_"..q[1],true)
K.close()
end
K.open("today")K.openWish()local root=K.test.view()and K.test.view().box local found=false
for _,v in ipairs(root:GetDescendants())do if v:IsA("TextLabel")and v.Text=="НА ЧТО КОПИМ"then found=true break end end
assert(found,"welcome savings button did not open existing goals")
local goal for _,f in ipairs(R.flats)do if f.price>0 and not pr.owned[f.id]then goal=f.id break end end
assert(goal)net:FireServer("goal",goal)task.wait(.2)
assert(s.goal==goal and s.welcome=="pending"and pr.cash==initial and#storyWrites==writes0,"goal selected before story changed wallet/mode")
K.close()
net:FireServer("welcome","wrong")net:FireServer("skip","wrong")task.wait(.1)assert(s.welcome=="pending"and s.skip,"malformed remote selected a first-session mode")
pr.readOnly=true player:SetAttribute("WalletTemporary",true)net:FireServer("welcome","free")task.wait(.15)
assert(s.welcome=="pending"and#storyWrites==writes0,"readonly accepted welcome choice")
pr.readOnly=false player:SetAttribute("WalletTemporary",false)
K.open("today")K.chooseWelcome("free")task.wait(.25)
assert(s.welcome=="free"and s.skip and s.step==1 and not ctl.current(s)and K.state.welcome=="free"and not K.guiding(),"actual free choice didn't unlock optional play")
assert(pr.cash==initial and#storyWrites==writes0,"free choice awarded cash/story")
net:FireServer("welcome","story")task.wait(.12)assert(s.welcome=="free"and s.skip,"duplicate welcome changed choice")
K.test.page("today")root=K.test.view().box
local work=root:FindFirstChild("TodayEarn_crime",true)or root:FindFirstChild("QuickWork",true)local gselect=root:FindFirstChild("GoalSelect",true)
assert(work and gselect and not root:FindFirstChild("Welcome_free",true),"chosen player's quick actions missing")
local gate=G.estate.homeGate()local nearest,best
for _,spot in ipairs(LF.spots(R))do if spot.kind=="race"then local dist=(spot.p-gate.p).Magnitude if not best or dist<best then best=dist nearest=spot end end end
assert(nearest,"no actual work stop near home")
local r=player.Character.HumanoidRootPart local before=r.Position
K.quickWork()task.wait(.12)
assert(not K.isOpen()and L.nav and L.nav.id==nearest.id and L.manual,"work shortcut didn't route to real nearest public home stop")
assert(player:GetAttribute("OnFoot")and player:GetAttribute("InApartment")=="studio"and player:GetAttribute("NoCar")and(Vector3.new(r.Position.X,0,r.Position.Z)-Vector3.new(before.X,0,before.Z)).Magnitude<1,"work shortcut bypassed physical parking/teleported")
assert(pr.cash==initial and#storyWrites==writes0,"work/map action paid money")
local prior=L.nav local savedJob,savedJobNav=L.job,L.jobNav
L.job={id=891,kind="taxi",phase="ride",pick="taxi1",drop="taxi2",fare=1000}L.jobNav=prior
K.open("today")K.quickWork()assert(L.nav==prior and L.job.id==891,"quick work overrode paid job route")
L.job,L.jobNav=savedJob,savedJobNav L.go(nil)
net:FireServer("skip",false)task.wait(.12)assert(s.welcome=="story"and not s.skip and firstStory(s),"free player couldn't resume existing story")
net:FireServer("skip",true)task.wait(.12)assert(s.skip and not ctl.current(s),"story couldn't be paused again")
H.dirty[me]=true H.saveWallet(me)
local saved=d:GetAsync(key)assert(saved.life.career.goal==goal and saved.life.career.welcome=="story"and saved.life.career.skip==true,"welcome choice/goal not persisted")
report("welcome free flow","no award, real work route",nearest.id,"goal",goal,"legacy physical parking, skip/resume, duplicate denied")
pr,s=reload(nil)local startCash=pr.cash writes0=#storyWrites
net:FireServer("welcome","story")task.wait(.2)
assert(s.welcome=="story"and not s.skip and s.step==1 and firstStory(s)and pr.cash==startCash and#storyWrites==writes0,"choosing story itself paid or skipped first action")
K.open("stories")local t=os.clock()while s.step==1 and os.clock()-t<2.1 do task.wait(.15)end
assert(s.step==2 and#storyWrites==writes0+1 and storyWrites[#storyWrites]==250 and pr.cash==startCash+250,"ordinary phone step/reward changed")
K.close()report("welcome story flow","explicit choice no money; actual existing phone action +250")
pr,s=reload({cash=33000,owned={"kanzo","studio"},daily=C.day(),life={legacy="KEEP",career={step=2,xp=30,log={"first:1:1"}}}})
assert(not s.welcome and not s.skip and s.step==2 and K.guiding()and pr.life.legacy=="KEEP","legacy actual returning client altered")
K.open("today")K.test.page("today")root=K.test.view().box
assert(not root:FindFirstChild("Welcome_free",true)and root:FindFirstChild("GoalSelect",true),"returning phone gained fresh-only onboarding or lost savings")
K.close()eco.add=orig _G.DUMP=table.concat(pics,"\n")
report("welcome64","fresh-only validated, free/stories optional, physical parking retained, real goal/work, no duplicate/temporary/choice payouts, returning unchanged, three layouts")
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
-- 1798698432
