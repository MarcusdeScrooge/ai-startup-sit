local PART={start=true,queens156=true,land154=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("9ICdm;I}VRZJFQ$E`d3Im!UiW!kY~vNI/9*b{N(oqqn^,T~>:b*aK:q(2PvBxWY{,]6dKg`mqAtHc!?M 5d~PCU ;B0SV<'FtcB,sb'! k!A]t//cn'G#'?4Ob	'0rZ]`6?7f]AcKp*?O^'b*uKNfAtXT8Z)uIhIb [>}s18Cg:UPAOn*9Xh6y|H-z^mdlu_]`kA..Hb&qA<L4MI7USa;P	U7%oJ,xH*h(m}<R?~;M,/YQ*JeD>,0g)U`zo-7N1BOKN&hK?z$'(&=]GW-mHEm_:uQ0>]F+;n&*c&QH9eyk$M*v.+v@	%#H!:io!.`11]!xIq[73HMTQJ:nPR1; lCB:t_F1C	VY/mK4ibaSZyu@Z.i.qCUqFt%YU4+OaUT.p-!-o4),Vr,;Lp!Ra?RVoMcJao?S2,>fTpDxQ!'hbZnQ2AjK9brkUj2C2_U5)H	LVa*2C/tb|xeC3tbWt/>+5_;+n{j!8*6$ngD%D*9lF3~IOH0LlY.6hPAE>6,ta`Emv9T{	|L>72CLUYQeA_k}rT)lpJnmUP8=, Na3;LUWL!5Gc4#+]GT+PFbM`]T7rAWn9V;}m-m'!VaWk@-Hd$!Vo?3KUV=)Kcz[R.KxHW+i,65aJz/Yi6::-5XdY!`X,UYk-?6a<ZJF4?e/M<O+uT]Z7A`6yZ#S5^W:=N3$D$6;e	8)I$M!8uiR^a0}TOZE:(|wk[S %R8fT;NxeoR.oB/3_]~|XYskOR*UPaQY?81g/C@Xr:;Y_^o(48&#Ub02mb4d=glVmJC*e^Y2*QqWPne8JXr.V;l	[`8@I8TIF(Zb: yU(O9xcEN>TorCV	q(PF[?[e+`UW$G7i[V%h_V,>ckwKihDS0;JyXe!=7lvJ_^o+QXdY	LcYo0=o;2C|;9z3{?6JYao.0$di^9VHhSkuZdQBqZ]Jyv3qvOcr?WU0_eAx?7'EsA<n_7 %(SK!;;$frR(S5jJZ^Fw9(+*fCMNiAvkRwMd-b+&F4K_Q+2*)B(P;ymP=m)Hy*x0t,H0o9M^s`?RBX5fiTb7BW^{mWPxP{7^.$tL__vP;C|,UQq@pa#4b&yMLBsE.8WR37!5]=Y?jRDm,pA>C@s.VLO-W%l	1V8}[L`WyWt|H|MKJlUvHa9nzz1j;3oSBLL8wyv&*=($;_SJ *3ZHd8^}J<+U3J-+8.){%?&.8SAkBoO%AAwB`C^^ILGa9z	y2A&S0R&:X;>HdTuif$	=x`%HQwKe?67z8DB Q^q@FWT<Qgn#:i0RUW:C.OH^T5j92d^+SW&CfWoCBH*.3doefP0K6x/v3Q7Dd2	/^XafUT`@#3mea&':Uc&?z2MZd3'A#*z>MJodD]I`O|~gB^M4F#Oc(h/[?[(N!B%1Q@.2~@3GwR`?|Dtk;@)Y$.gmF0K/lj/KtAG-/dp%ZZET}1[&:ZRR(!` F8TAPH6G7Og'U]sZ*<+L>n{Exn?dQG*zjCOP>@Z=8Ds9c =aU9Is8W;&CN|=J^A%]wW|iKB2>fd?%cYgZ=%Gii2sP>z(mGS|BEoP&|%3BQ>ZrutE+Y3}[LK]#y?)CM_1@ WO,yn;EwDyXBZg6] 8+E!?64]u,$!p0c3pX(pDiF<9FYhvRvcXS.XG^T3skWL/<7P%$E9,;dr/F}BUr<4q+*br';>Zsm8w59^2[Zfot)E*YKNwD5p-i$KU$Rp/&L>Ig]u(%RE1Nm693E=U89 p@D=e+s2[Nd:TeovbsG+7l&W G?54EDY>JYmk8}kBpc#.	l?Op[JlfY29]NtGW<[/M=&9k[gdOPrULY!G.t9s7%/&-[Dh2Y40nd=g>Fz$&J!4m~tX.n!!6`ZeIj&F.w,h$a+GP-N];8#`GtkG&9tYn!c2)BkDpx<8$Tf$H_,GrMv@w'3z#tXz#X;0C}EaCk	}Y~;ZW*bSy_#u Na3%lAhcx$+S>PkcHFK/452<tV@b?0VB=i<2z?)G%?4Fz%Rb&R0 I j#D#!g/D2PlTRO]j[0LFj9K<*$P~;okOVJVgtth%x	1F328DF4HiCgm	L3K$@<vS`.*bD:j+`b*&9;u+5)gNYn]N9y' FL0}1QPX ia/LRb,x=HFsE@8Dro1<OcH_PBSHhM&=c[-A%PA*;lwEH$	%H@K%wuna7U(B'l+Z5	ioh5.l,~VJlQ/gg]Z@BR+BCQ5pgtg839D5`jX^@POz3wKx?Dh@>u@cZF0WBab:IIKBP&HSr%-na1}'hLwLX5I>b>*5Z=?n_>E34on|as[EnHH;zOC*<&XY_5?}B6.U6T5]RI3QhLFZRu%{EHdV<Ah>Ly6|bB#C/ U[6=W.pR+;qL:?xs@,6!z!RC{,m9 Ce*OY1F[aPGqeqK(4=wh-c3Q=Pja1agp.P1pDnzRAR0G	2kpy>BUJ],A0mpyY|a.-B~cyF7R|s[U+]+W1$&9~%b	0M^VbG]Mk;]+3$FRb&YI$Y=vL@uQ7#y	gjiVNw=~VN/9 9d:6tDj_`|wAe;5{:_-,5Y% $2*Ipi7E(Gb}EA=9'U&d/5GqIhXWTA3S.IpZ@8/{@O=Dv.,7U=>K}*25Ss>O4E])aj.E_1mQ$Mbr6=r{4[<wTfHX06hjj]&>heeP@Irg&S[Vh55JX 2u|xRnJ+5o)OYBG0C1wI{t|OZh86d'rc3iAH)M	T!7ZK&M}`T<f,8R'RqPg|h'b[>v(-W7>$G'~zm<4=1MvK--=7*1=`#XLabP>BRXjVLWc({IjdW'P#E90nV3PH-rOAWyH+ol;i>/ymx8QLAmvvnnHQZ*mE/DA7uKJs^+*jU?<oQ_m1QKCp892P9vZ|9kb9|AO$/A*Cy7t&`ZPoBS:'2`5*3e<~fia`{m;mKY,!(vi=U;hMYXd?'$@h1eO=?TH(.pbYM?UiZv4@S(+*$YH*3T[My4QD8^{I?bH.%/~toLTI!Bae8$l=&eb6`~-~?;cB@tE:.SyTH#NXaZ?QH4&9lbT}TFp*fG=+)Yq-Z;0|XV${na~rF{iA%E}tWWJ+Ch.Rox/|loI2h-Jg&iLGs(6%j{Ni@m<(E6 x!3716!	3d>RjTEqy$=]:UC?h[1,'n8~OsJ9T_48J,NR;m]S}|Y|ko8! 5*e[VNv/r]T4jR2<}R VDH18.J`;*VbvJr1V#beqn8@j7.^f|jXbzUGF^1~[K}S	QYnJ%ME:`(rSE2,[~0|!w_deW<x_)6;!PK	PTf.<+Y)ga: 2*9Go%QHhj@(v5&?Rx7P9Y(Qgt;SPM985S&k f=;4h?I T0[=z2PPrY$s8Uj)/YaH*veOWRiR|n[	u&CE+b?D+4	!v/II	jlW^E]I0-nLD6z:=fOAT?aJK9R>n*/=pbh_W#E/u,sQ8Io,@<p3taHKVk-n-]YS[23u8ksv1w&.lE7mQwNKQT`XQ?!cq/+R@ aN/uh1SZ}jx@cIM|e)C$X6/LwA#TO-I	~90=K<Q;AEK[WPw<EN_nMqI!]&u yau(dZg,/P7Q}IM)6m[;<I5|$t4ql>djl?R]z$V?m,2Q'^98#rvrXoq$jVbsKKF0Pj^0:w*p4WUvKz?O^VzEnni_`v-E+0XKWs^Z'b85a7#YXY>J?X+Q}E*	qHr$pyD)~Ha;^x94#:|SnMAX]$VwkO?&X,evOQ7xz<arDO	eO8`k})nug,[5)8V&QdXh g A5,&eF(zn2iDS4k+ b~%h%D$y~	7FINN7_%#diUi~{5.jT2T!5g(6 :Bq5[$7<O=h,B4`e-obaX?;ae%gm(7@RQY, %/WtS;NZ$r6i#|(]uuSl	pL7JeS<?TfNKG^ k0@Ph)=F4:1OJ-n;bn0*N. rdDp*^~F#!B~?aD{<iK$cF;9XCj!6W9F[W@KCeuxE:'PP/lx6q,q-XKKvWqh[cN_^DHTL!1q5kwEc.KANx@0g8b[`'D<a	A2h%G$o,8C(wl+VUm:m3/X&;	=QQb0NwAJ40>1Y7V^19^8k.^c@_[k<YI$By$_xPkW-*bQ[9b`x^s(_Y -U1izd=,CFAiI7z;pcZqBm][ }=-&vS8/[w Y>B1=6hTWr8dHUGJ6nMY7J*A=0V&%,:|6Ur];1	HB%b]R7'zdE?q4sm6ucMSp$@J^8kn_Fnb[BH97l0my(GspZ31OOc/glZ-=cqhG#bKWr4=yS;S%h0:}ERJ-XTXec(0);7&0:_G1ZTt36{ly^/uVnhWAoc{(M	dBS/.GV`20d	2&'~hyXrSUYStmFhIx}	L%TW_9@wDV|q~Nzq_cOKW+i|wV(Hyro@R7L,o<p%]X-U#B	!nF%m?][*{?|AORf*D? >L-?_9e??@c TCA#bR-DE0F=(Vs/c4DFCVbs,BiNKN`LTMMg]gAIa#2(7=..P4o	v]m'Bh_:1H.Q7u`vzA' X9r8;UufK?LLx_/e*pl([#(a&H#[ym&Dq@uX6,Sk,HzJz%[PHAC) Xw8X5>FX6U69^xQm	kGENY?5]'y3RE_BDOlS>tr~F?cN6$sy-BN?;}q$I~:/eSk}`]f8nE}<WtQ S`%- J]X/duM3B*08iz-%A2/~W`>'$@z:jPkazUxjm-JSdbv3FG;NF(!B?fD T/cG8'FEVwZUk4i(U3.[1MB'!bpQz,n]{GJ>MXo>SmTz`=_t3hJ5;I}^1f;14`6y1*YGJ{n<X&QPrSF{*'wIEUHel7c,_[ bSBwIUCfVaXiHN1JjZ;IL>3F/#?.5-JpZ{!zHH)pA6&49ALntf9.~cSy(}nJ1'+F{jfz.)KiF~@)Ea]Gy|i_	y7cFf-quFR6>Q5W&@_*3@#B6l%c^9>X#aMp}oEkU+K]`G&ToP)/_c{5n	!NgPMs@AyD_E@[cj|4KEW`iP0_0Rc*p:;E`7ctOL6w%DP'rR(pLh7mI=[1o+w5<sV!JkL1{Il8<RhH@{5UaR[T^Hbsyq&M-.!AK{zVczZXs=0f3G(12z`eMEb*Y=e$OQ5bTnq9.XeA*6TNNVcOx!lY'6vq8nQSFt^Zp&[:+.<|mC[AiH3_L4H-&%&T,ZCd7P$o>AZV_BE6m{i<!Jv TRC>/|rIZ_Y~1z|eB).3K+>Nr#V6TE!lAZw}k]LN$j^3E |c:*IUg!K/ubC4r>Fr#P@6clGNm`(e~y@ ~xkCu$	.HwK{9tmgi=*U&(p&A(=o'sLaOt 	`;>7K_y} -t>WVTG+GJ|@HKJa,@B/A Jz@M__yNK>	[aw%7CboMfgL5+<OGOL-;(l_U.[af8912iJyt2sLFtBcDI=ox*HGp1%F>xE#]/>nwOZ-'W2~DCzLff/X`yV<'PXyjim$!]xHcP0Mvc5445t@YZyy+$Z2;y8C<ZKK uBJU:,@D%6'ZSvJy;/$$,;Cyr0N;T*+h{e{/bJF>2OJn$&C$Zo=g5`ygR:DzVN`vTCd<?MEv5541~DHEfVK20Yg$'9-YJ,.{-*%CsCk^^<:)h2W_TaKqG''TI)y@>9m	mE0BPr	MU`N`tH^XH$JXyJ5[G]h{T))MNlF*%B.mU{@rzU MU7$PS^6i6g +:Qp[JH(?WhA4!g1*E78iNeOC~jcF&&Q %tiA]PYk]/y|H0	J$M:My)NdA6KEJimA2p(7=]=;OZ]+>M*c8N:UXf7QzZmRd#;WD'tXIq.p,*3s1GZuI/5ca595ih1{9P`FQV_j[zEzBnI:F8kQ2cQqZ (*U^Wt/FyO`i?%ou~`^;( ~>O!]|u%nGar,9^;z8<5.I/| ?nWC}uZ288./Hz&u-/$/2R`)GJhgm16#lQ5&;#q>pi'nN43UL3vGds:.As${+dPZt32>	9<<T(Tr/LH>M;A4 kq}1~L?D4Q;#*3ZuA'.mC' HGCH)G51E>p$A3IM1ILq5C~3YH<w*nkHG7ZV4%;/(E'4*wTM<[epd@0!G?<DZ~%XvA6#!bcG5_;I*BV]S7_)xu!=Br#}*AB96rTl;T~|;1v3H'5,0 jLAN'B0D+p8=+:eS%`T|N1 0*@E(eP=KLNwQj'_7_EEoxXS5;z 	WsT7'?YvH. 3JQHp?yP7P(&W4~-%:(>+UVu4Sv@72`9E6Jdrg:m3adF$2}>,jok!yoGouimJ=oYi+*JXYksmTq.nF 14pV?|Qc%-PBU%R>r]3V( WSo9dPSL7s649) &Y:<45lvKa5H2=uugalA]f[clJFq_qFbD6X8m'|e0s;cf=##B(93$+86~|$>=De*D/{/I{_c%!!Fuc_M&.C]S3Vd;bt)^<nTHk 8-==pZIL5=Sg|,$}JmsUM@[}^crf5ya[~6#}Bh[$ep%9-&{t=E??X$PBdNK,~[9@q%Lhte<AU/3)_Jp,6_+V'kkwoHkO!q>OM)q~;KOiPvO*z/26$0DO0]pbvU !.3&d,]t:9=kbwJtI[[<6ix%(^jR{L[Rx*VEz,6])Q5;;`<{2!S+,k0=	  _S qn<c <[VO2>lNn^sE^1ce9KL)?8AF4YbhaIyp%zRZl/!	cys#`,iRt]#7Zq/2[Y<IoC;_XCzhz3A	`2F(6VUR0[&t/(Ko	eF`dGO0}FcGF^c.1I!yE6)s-%Li5lw9d*|Tw8?{(wPyFpp;;x=3`0LpwAVzz @(XFAGA)B8pP(@wDXu@}EgRgRGhlE>4]K^?LCi6ne8W^Xe#1UxF	-T[s[j@t$GCgxHx;- R_$a8Ni<kHL[l_`4Q=,AK&+PRp]PB[E=%DO(c! 7~`]#	}{dG3ZaJ8omms<~o|w=#T*@N]QYP>yeB2&2jp(KCWt%X'8-Hb026bm)EcVAfAILG#(p !xk&OT DPn^q:u0m-NfXA[-<c?]~TDTTum9u,Bgf&/@&,`{dNoUsF8/3_	k|mxyd~Pe?#mf6]<Z?UT@p;*M<Q#ALy@_:|S M4P|j.Ea+zITwU3|BQq>s>	_6P]N::`NzQ'iWJZ-_2CdKfau?4TM:E2BrA9y'Kf?9dDS3Do}PLcS#7JF`	23P6Rm7cB>Rk[Bu)dz'srP)Lc/wJYn)S RK(I&4tZ<vT_Km`sN,IoT:oOsNNxc@z LOZcdeQh@wv?.Vj1W>tY}Ms+zE++p%J7mxPV9sK0KK>m'XKOkIAND_x|q&}zD$JL}K2[ n( rG_FJ,6;a[-R1j]CZ5~St	$k0bP0n5U_h)B4u<[$Ut*:|GgN{j&|}>l~*ekCuz7d.yec#y	i:-''sN{Th_?6,3WI71Drd&aUq%feZPSmS)0$c79=5^8IO.5CwA6ElOI&LNP$z&?{:7T+5;#W(u5=DE{pi8{]M (n[Ut+eTQBxv-@9i'Kx*1pCae!P>mt	^_eF@!93AXgv`G'T	>[T#h0 r+$ILt-lU0>H+}CC?VAp4@8/t]=Mc6_1N#:+3VtP-,tDS.GGySLcnQcyvI'^)Fm@s3f-%oTbq da P@?*W'a:8~:	U#P#`cC{-P8P&%*fQG'JSY^0]/2Ip	7t/#4`N@LHX<FVgy?!$UlV-1b1:JMIN.y74hXBrq.g.fgT	v~9o,JD.Ru5q#y7)av}a	c<{}J41EonxP(82g9Ph d8@2I8G$p?MGcGLFdGiFJ_5[oee	s=S%Eyl*DC,L-`v+s>3:GF/~O8U_JT2Y 	i-01&(!47p#:>uz-|3nH*1xiMaa'eI2;_>0`_4f?{ZU-l+q~N#<Rm'b[*%S=m?c9/y{==>@DLH400AL:UbN~2i/kn;wbv/H{siFfb4UsTf&y8 U!+oa=jG+WBJQ)>?)w;B)o;R3z	2gNexv8-*U`~@_]Aou&a3Cw-kfJ:Hj?'LVQPI<Y?wA0v#q9 gIRp/q?A3]km&^^E6IS##lO`Gi!(9HFk~QmM48n6XE`V_S.SN*Ucd!e$^Sr|wR:x,YsMd!_9~3@,A&iTlTMV5H`${4FeteiQJ@EE(MCMW}gf1sD!N7`gG3X!(n3t'YS16oysM/#s)b'dnbBFfHLC-yJ_>>Z>KhNoUS(>)#uq.D!X34[LEO48/u5&zr)pdtJAcv.NK<RJ	p%q^,aNM5J-w$EMf$!yD=5xC-8HC<!~R7%2FKXNl^v9A.!`+m~hMu $jFx	AF&.%!Ow28Vm*VoG!#^B[mU $%;VfC- Tawb c]dHa<	TMxJnu{?1/,~OSG+Lt/HdGWdJRW0#@?m?K)~6gj?Ges@P2 `w|dN%=h<iY$q#k0N,]<G!6Xh|@h,A+evK  jd3fdC7'5TM,Zw%anV<RQ`Gvc.Ed0k~C+gJJQR4tN%Vs`7>BO:q{L_-qC*~&6F#NXL|e_<|7o[|-/(/(MC1?bLNX'$kGRpJjsjF~`.jO2S/s9@]Zr#=A*9J5Cj$I#kP{+LT;(/ROXV?9U&|$%FHh0PA9v|	[	[~w29Wv<wy#LVo #	pHtVo(yF0zZ.>F'9C'O0akrY=?}1Gb[av{	ciY12}=60'G/1umG@9.TEA[:Gg_)(]8v[v1p`T^AAz)*_Z?[d*dDL$Rdkl9:Z[Ko8.:y5?^eUqS|+@3s(7PjI^=olB9>XR&e4y|tXi}$g03@w26YW	E,)G|	v;xo'G_|QUWA%}{2_S0(z-Pmu,3$)7c,b.SR1hgNoi4bXDd_6cMF UbcbPgjs17D?b3iH5?K+1ar`#@ldP{.!!<OZsq!C'I&/u^bV!]KR	mbYQg%L%#F{E(z$(9;t>DD2fy{B_#	,;T,J-2T+%G/!	@@:&u?]N`> :	?^*)%7|8Ii2[F>fk/ aH)HTmEi/)e {,]	W]twPsFPutFgrH7%y-=ywG~rR1F%~e%|ghh>@RO334DwAEO2^pvI~;.P_{4sQwS+HJj-nR/z` k	*~cc t^[DvWllhq{S'a	9`5>3L&:e`T2@.;;}/*ESkvQ_5jHl3bt(MvMc&a(_(>G!i)+c92,TAw1w0N$%Yn'Ba|Y%ZO6|d/w(Mqh&W]XX	9EE*i6lDP3[	|	KSVa7Qp)/G8,alS?PW@P(=?Gt#HJyT{f|f0qdy GRMDb.Nl0Aa?XCeYpL2kRd<xSv~e!Nb#(H$ey@0IdEfh&<O!z`KP9_fN>4@@hc+_D]2a+Y?ub0c|26Zz1Mf'2/Dc:N	@Vb$KBe/P#VObvaQ`1RQ&'hl]WKCO'*%1t6G2eH/M-f2>I;LMS%X5qDPP8H/xVAK+<P>xU7^d&/y-g[8d^5MM	2aWV^Fq$3pa//(>Ela+h;V/%(+0v`@bu}R--|-2,jWs[9,By3g QH&#KCcYpcyj6hM>iO7e9i8$ZG>gkwqo	T*	|>-9tY1p	.|<dq	%zb=pk4,Y]~#5jtmq3/k792xi4RO`bu=-#!in$+5d9bh[9/(t>'@*en:Cf_7iRO,( -giP x'[*9oo$wsV!e,09~VSKY;O)?7BG$]M/%1)08r33W6 :`X|<ZB(D6dY[=w6(j#O>)9%rG	%cCJLtl+t;9|$KE,45U@7jsUnR?'VJDjC^;:T,QKq-2_[4T%C2DOj7?,XZ~$);q<ENo0,]@9Qp	^^$amwP<fGl1J;LI*h=CW$q8t?5!API+eQG`~ZC7R/?4_CH6Pp`9@d:ZI-]16l5Jsxr~39aLpZ/T'%OA`$V;Mu	/6e1@%5fv5lPKEkeCvXwPz-8Nv(Y0[pj'/Y+kt>MntyQ&@N>h	-qv#})^hb>B,&C6	N6epci9V%T%LIpR_CSrR6O5a8O.7^+F3Edp^2vO/9FO{(kS:1yy2!Hx-AwE+?[g3p=B2H){7b@WyP#1_,WPk	9/CTNj*9MQP#1{ozY@a	~2/$R&a/B]>	8mJzGl.`py^9k50$eP9OuK#c^pFTAX^87mHypK*w:R=TS^~)7hs75=lEOXB=uV!`::$k4![s'N?6Y4mpqwN?,/ 8W CGMv9AB4B%9XY=y9 !	=ykBi s%T#h.AlW;H'i0P&Fh8dv 8:<5-EA|hV&cBTUBRF:{A$D&1[8vfbP]lr%?@MiN]7^=hO,H99G?JqBpni?])G_'|?HJ=]y X3(&UM3]z-2c1Y0~HtKc}GAD!B}n;Nv?aX}{/<~A5,47[H<)^(fHx}^M-@D<X0Knuxo!*b%_k99`mcK7]?(,5R<=Oa>d[F`S&wp-	ubX%'+8<<p-9ai|TkW#aSt UzKfa<6rw%(.+M/+r?:`uNV3RIQ:{M?l,+_`WM(35F&Zk'w^	B@FUiM;+>idPm,	(o9LqdQ,}QTf`Do:8+$BYZNQAB@9}TFELo,`}Iu*CC;J-x7:sQ/c=%2)JB=w-<;,]x]3'jk_n([;8MNHYF%!@/oQ4l@sg?<?^r	O>4JCPWK(oaB.J[::mQHo2R`'psMUeScJ^AwxT%?LpQs4Z.A!4g^ =:mM$lt%>92MV 55tLZa<uu6Th27[C^28&}(BcYWPw[.01Lt*7rJt(<H6v6+fb]HG tpKo:OP[!c^KrO9fzt:d&qtk=x3J@DRa#(9@c`!J`pPZq3AmGAM~VNJ8 S^WfmwKFR~y:JS^LZP1?+BBHJ17a/Y#Si<sd[GS5%}b	dKdly&WCPWU7$>:$Kfq}z !>U[lpD=P|9fr;U0*s`:14rIU(.R2f-BIHk.U%cLRZlhmJHgrWU~#k`us)*'^`,~~5t=TK]*zbk&YvOi$!~f]'TAPn'=z,_OkhN50z(-#PiR-[5y5tE'U(N184`(:w(k(+ 0nA]me=X(R<h)rObr->Y)Q[hLDSY7oVU%E*X`o^{:EC8>d#Fn'5 ,1xi|=wgF'p[$RS*jdT3YyYKexs8I;+&&?/9<u	;3FPv1k*YodyK)X^I9AC0@^Q &Rvp-OdOb_U6|~F9IR~-);$@9Ya;5W_,<W	E>XyAsSc)8lQaEzgl?G?0(_gAMeOZu<DCN{bL$[>OqEKvat;/3osUu)F2G4*':5fl5]XbD9iy2qqTh,,1	lSXdZZ yy* `P`l@MLMH^2Gblfn&3;t,^xC1.U]^+~Gg5m~:-}cExLa0b79C3gE.wN{9!nr$i4x8fu<hi'9]&W[?kApayr#g%>><gz,R(wTxzI,O]nRYB!9jE@n6y7?G>aDf2Y0	Ra=%n'3i)~$Yf:ux961qfg.{YO!1BC=zb+92[$C0H*+:N8KatjN(ne<._Lf),>{#+.1/eK>RNRa?'X.'Q0(G}~gnI0SJ94MXm09O2$1U NcJ8zVEhM3gk9R,e>UKrldTPTC@|R*LhdX[BF	+IBR-Z$e0.Ac*tfB:._'Lpx'|mp3j&e$19+h2ECMQO(TrD4P	-;H([M$7D>fdA&)N{aH4`idRnI8:t(LJ<pl-nDeZk!}!.i9y!!&sB)u,%i5J`K{ht,jf4/h4D2x~'t8QPMJt~n!+~$*qFT'8~!3NY#T-/,zH^ G(+h5)^T9zwM}L2!Ha08{^[nNH[o6uQm7ygRk.'n=I/!7	A	yMK!{X(YbTED	1W6O]N*}0Bg3WA.J11	xr0=p;'M>o~'hF7	tkpl@4*UNu+QO*%g2S&i)e'#~99Vn6Q1c.$;GY2+E56ANo@lX.'=*hWW)]05m,2fV$LM'R}7oj^<s~]N<LT/oeSMN&@Q_14`%Dh^D3zv([3Ml>>*5I	WG%%2pEVs4EMBV=K]hO-4Q')iMNa#X{	O1<)3uO`E{Ugu1Y9e=gQG77~KGvYRpHPd`c[RXV[{~5yTg5w3N;MR!JGj F->SU5c5)9BQW5M<bZ?@'&?Iu!w6Gt@	oA<|0B)5W0cjBZv@:9^&sd{]fOLol0Jf!Bp> i9Mj'CV1,Dr@Ece0$Vt%#u,>h{<H#3bBS0t2k~`BC@!mX <A_xB7CO+tVlG	iR[I2R&YZZ<||&a;2m4pN^B=U$4hZMa-RY{yP_ka$=qsVY##$%HS?v31+LWz;,n	wVdLiYAT-0.CXZ~58_ZS*J~S	;/P<aRGm]7oR& j*/Z1${*Xh  (4*1<hE US^Z5k.LyR!^W?E4>5J.n	*CtBvm9TkZo;'E;$HiN6q&Bo	F3p|hP;cOeb9f,'4jM]F~^DSB0_#;m'iF>b1z$#)}{.qC{m*Y=,M5@Tn_ZR_JD7VAI 9Uo#[F/!l~&K_anf !F@9}jUP%_^Wc/s]ayGgTS[#wc&}	96[yS^UCy%2?>}dKY.2!s?B&HCB;hN+.z02Lt7b`){4#[0AS$DCIVw#U<s]0.>KR<9d]VF15Ig	oQMieF](/bPm<+)^au>qxD}RY:0_N6B<EuqMpVK!)QHn)yFjc wMSc_0s'OH*Dio8,TW}QcGF5psqBOXV?8J]D$qk:HB#%KX>&yoGxO{* sMFU>ZY&c5dz_`	S:menQ;Ls.R[j68gvC[O(FgIc43j/uM?DOkR#b!F|o.d>d:g5EIwd'gx)T.VR^o>8#	0*|2K4_OD6:$?tUwEI)1oa5HD<lY7)MhJ@Oz=>-6m-g'Qt r+9%,y2F^MU`u55E(gh{{IU{`xfl>g0aW_{}k_!0T-_.%;iC,+B/$#1Ryh_(Zn_WT/^]f	J6$Zt(.R~a9 uyO3J?L'(2,;p~#B&y#UeK]Tx)OLUnbttL$-r.|%$4vB1%Q-%q.HQUw48Mt_{&>.U1U;vdu=s#d)|i|!D9` 1034H*nXZ)N?S|`@ifMw8:O'&m70#C]mRYGIP.h%VyHweA{4qrpuiY8N@e{sl8B1FE*S^.p+Q3KS;tI@n3s=*(?`p|[QuJ,UUwE>')j7|Z={sWdn	-	4,AQ}8sIhOM[lb_|jDr]?.Bi[$'FYDJ49M=+&9]Pz<kO9_z'Cw#~(ZEr*@&Y7:=KS	]y>q`HVz kJ<Qp`06_C!!;.l>TXJ	?c.Hk#I0T6)kB$ dYDKX&Sk41QS3B ,A(+?:sJV${BrxW!/L+ZYTY,Xuv=Cuvww&<OsM9pFIw[tEMO>fu(ZAf&LvRzvxhZAr/fkWH]=9?Gxr1,IT0VeY):Tlo$>u<>!F{MBx	t~#DUOQ=I	4[N44*u8u X:OAO=x,1Q]fNAiY.ljEX:LQmbbFG?n?xLbVEy#!+BW6.5Tp_3M:n&:(h4,.	;l@Uay>WmSn`}AeQ?eX@z732b_	%Q;FMZIoLL@9*3$IKwX]_X^dGsrEb0+3N_.4h}	!(06;WmL	`kGbGZ|A,a[cA!B;kxpGSu[4t6EN]}6]%3C[h.a|^Z5 PS!Ii2YZd%CCZ{[ZVY:j|4FA2,'P_HwBM}QId=Kk]q37G*#WLAs1y R2uBFq0a2X9T7S*+:la9J'#1n`R$$~vxQCMbu,:z,C?AhK>M@u&qVt,Krv%dCfO*N^@U;	F`TvqeHUz!d<8,cq{C!)Edu8.+/o4W%-SnVWN1O{OW*8rsiH+Bm@~tb+00kM7D=BlEdRAAV<r'0F4gb|i[LVrcEV|,lIkl npsgDQpGv}Csf&_f1G7'O%ZH)DeYYbs;.PP49LJg1GXXeKcM#MU+![?Y{d3GF./JupW2^6Sb]TO3F:t?so?3rX2uYS3>%<-7W	M.%J5EdsCJ7.}iacJU#P/!v<?uSB$K7cI=aMuRti&=gD1ROc9lL?YD@RDKF]a #:=S.*Pf6CC69i5D|j%R6ve1cS!G^|iibB9IBMtCra1T% ,T-5#.?u3CF>2X/RbY@Tu	 l)O,j:<K=ta)' )kNH2UP:6`S_ iSk!&	pu3]|P^-PH6J*=].#%2Ac0]!0Pxt04oA#:ir8Fo,WY.n4_C	]1jwEV:gyJkP>C/<x1fN!PFWii!-loCILP_S[obD)^kJH6l?x1RbCl:PD?iX7Fy,6$q5]W5t!~i3?|@[wBdWyRg`Se_RBR7&oRAeLb	H}y`:Q1a( r8^P}la[!j!<av$o>x=MZ2D$If6_^*YQHC<d&cs'.0F!PZ|.1EmP.ZV@L	s/T,a%1NSHjA*Z;;b}kp=Y2W%g^Yuu{UggPYCQE3C0BGQ:sk^f^X9l4S*ch/o.U|e<3BB%:wOceB8a!9f@u%(k_#MeXQ1S)`0Vm9RDNX=3&6J@NXBy]B@pK?J5a&hMeeU(H<$rjX4eZ;OG^IKx}^&;Y1L2@fho&+9~8!RG-rM$*JbG&Umu_djtVwsCj!;&A/tkL]Fk$nBt_}`0inU2ZkrqT?7W6mMGr3woxt,[Nw cRSv:<<BQ_6Id6'6^LZIE	KTy](N0sjSVYyc&~c&~`hXfiXZ{vI}H%;+-K.B'O5P]E=[>eBe2kR>Ke#`@r4@$qFW:H#b`8,KS&5Taj5zejD^WEuzKGo%7g.a*h.$n ZKZn{jU1zC_OWYTvM)+l+Q3dqW`%{D29s	P}:j]}u24)5M(K]WI=@v1K@$0IZ1pH1EpdDpjo&%GNRWODHoz|T	TyY{X|ZE(xS.&:zM'5k.e4^I)@K$`2DJ098^V:C`D(Sel%>m_lS?KO:YSSKZR%Z@6B>%YHci	n;tDEq>[vQQ2s{J.r;=!Qb8YDBg,yhPg9R,*=<P+9[QZ 1*Q'P4]k.	&-Rbp$+}yx0']abmSM2YCnXD$s'IC&I[(sR=(6G&%p9n/SPX><R$N}MLQfD*`V2Y5dBFD|QcE'5%TQW#Cp S3pCSt<D-K&Kt/DsaMlf,Gm8DH5g$!q;W[D1Z{nX/)t/k;a%=4?k8~M9D8#S#Aj*$PLY#nr.{6gW<-V<G^JK1?f9@0cY^bU	_6d!dySR&W 7In'EIpO=5G!zb#R6?2GV	3N&'df66e#	T5mf$]pPe!H:/5E-XyXc5p^=<7w}~gNH/zN!-	/Cjz(%Vy#F)$BOMB[F;x&8x:xr	OTd`:	(%[(O-;t&kH~UEh8C;e#acnbO+u(S:=7Q_*AVXJtZ)7TY;=V.{5E.}|VJu5`A6K*-*BTC}?rME[2vkT)VEQ-0Zo=3j9kVWCt3In-,aiA#k~~DMo qjyQIG$6EaY;6Rm?6X	'6_(5N6uN;~=+I@1W8R3t_XZaWMp+51lDHz%pdiPLvG@9D5G9Jha6	2]+bWX0^T@r3mwURbHsB+o*AAJLA9N8^$m-cYn3Zrlw>CH:rX-B|D*<DW$@SLEhU'#9k[?[]xa4OAFJ4_bZtUN96|1h	]U!mfUn82^1YiqB*)C)Gmt#),x*u7O0_>Y>aFRfVRY=vQ;+^QrVRJO=i@aC+Kif@pnM74uNfB`r35u|QG]weSo<7/;b!rBt M4zZX(17Yka'4&Vj4Zc~VyU[#'JJ#	R,k57p}GhC!UG@mZ#Cp8:'%ht=[JrYW[N#ee1$HSSf/ZvY@Sv3,oE35s<X_87Dt8P.chcB$3x/`yuxtGlFG^aa;49McB 9A^NL32TxN	/lr:X7!VQ})hLa(N_=cS{7SLp4'vswwz|TvzOh@rX%xR9_sQ;/+2SZxDM3+7.$<5d7KDxfm;)W<RY/G#0^vixp-bY*FrY2G6Mha^TgHHQ2N*c`7	P49#'1QKT4Ux^i_?'?	>P0-E E/ai*%5mI/7$YXWoN/{ZCVh<Y0u/0{J]wu8!2z$F?72x1cc3b_$J`y~VuIh/2;P]By,yy1@hTqlXv0B6D_t3_z)[6QwrVm'F9,1$ZYL:W9/h6wxK,=(,8F}~12b|{_J%PMTH}(/3+lgl[T+oSD%+IFq]P?d)0P[mt_%VgP.:zVJ=sz;XPrz->-IG*j)(>jQetNkdHgbZ%76J)[0YKefW.Tkc	WR$2/2	LP<)0nmgWVby&[In/QjN;<7>B>*L|CK(ef>Jl/sa}AT#H{uRk@QA&PCWrh0V}SBeRc'D(c`w m!e!+=%.ZZCuo)*<Y~6;wXlgNRDqERoF&0uV)!C@wtITLj-<@9'3Rl>u/[y.UYIP^d^HRJE5b_m7724B=z+}Rt)8B%j7 jfm@_L!i$6t^MgA.:r`7D'DBH}GLT/GSo	q]AnYpiU{&_3(dZB :U-UwcKuW+Do #~JVl_EGQF(8-p2;`JWs/KQXhTg{sqbU$O(N#u}5e_+.DJ`C`bqcy{~&b~B`88CURvB@ zGRPi$	Z};'~cqegU}5xn}s;$P&5HCFHQ2[ci5416/SJu_	o|OD&UHQ`W-)P2!)uH(m5970[q-IG6&&H`OxSK|	f{WY~I)iWQJ]yW:u]E%cXi]O=G7<t1'S(t=e=[?G{${5}(H!^m:}20W03y;O`ZW>1v+4a46q%[*tgM	  S:G0I>de@5Zn404S]K|)%vna	t4,3sq:-{XIwqva#3$l)G`(i%K%^F%oB@_f>Xsemd*f#,g.Qz'L	BfYm.pI*JP:@4&ciQ/*uRVcWGa	&;.%e*&t%,WEc,;68l@V/##ozv&{b-<'-Hvn;Z3IU3h=a0`4ECC(H|,TSy'X-mGHroFu4	p,}a4-qW!aL:b	F7H2u^?==.L`DwGxIvfa%1^K;,24%pq<<=8iNckYr4Vy0>e*bWuZq?LuPvuP^^CNN;]UE7S)YsW9QVU~g/Ga/3ka]ruchkGyJ47s@;D_>1x G|]wO,/-~}U`qe?[ljcp:LO/u5'G~+}$j7X<%|5Z)(8Pel^S:aeJEzOdE~ I*e7b!U K$L/|;E/OS|S>CWEmA)XU_%q	S7}@M;S@~tG3K*}6!qfRRe %!OpIv'hW]/-</,Mr >@aPS$49^2Y3Q3rs0,8	_a$O;S<,1~Ua|^iGm1CS6ZyWNeM5Lu'|:CvaXv#o!]:&BwVB%W;>?;@0fX<b4#.FxJ/Qd1#e&K3p{[Jy*_<l``Kz~AXF&zSSY-QA1][ZZT>i<<PNaW=,KqX84iV]rjJ)bD1}eKYcSZrp8&1l5W=_tuBM{0P:hHi@:iR7$1q'o7m[7 mORa*@bdwtr9X4t;o{J p2Km=5AQppDDIN$^Zk=bRLbAYi[.3V'%?)4u8Oso:1M$+OR,xJD>g^?lK<X!&ou29+G?03u>TeVK#;bMRr_UY6>rH'=}R:34@H1VA$+rBzEDxTDH6*]4z%Wa]_5`czX`AU5L@4I5DAM.2;VtJK=rbsX-;spMC4|,T>L3%S3Seldr;]B5TYfQ3	*8e+1+#w8MQ [+_ @92~1]5rV3[HiN.`=xN%s{ 0os5	dbv[G}q* =nzW*:TJ]J1=G!@2VHinQ.fou<l, G-J87g3u_^_[FrDWoCKii5Md *K)oLe26Wy59,qGE_RE-T2`x43'?@[OHVp((u:2#CyXiU0;lHYGny0(!t-%pMG:0oE3{c#^<?=Zw }~i(w!0k/={Fc7%${;GbP0e&<SC7e4>4lwuKT!+oe{L~9[Dt'<f&)>uI=DTNa|?%oFj-yS,n,.g`e+k~oR]i1r0=<t!!5%KlvJ.-<Y)g,iOir*k%YznS!CO8~H;ul5or#Dm=W3g-aIUBAMUkA7KFg#HE|tCOj1n1h	hiU~gl@Yo5L,e!,ISE.hafJl(N|	XlROvc.nbCX	#9Y	GvyuYt&Rrb$	gt^=No|J^E;]b{HwSsVR#z)!m9r@(d0t<||qYwG]l7OYeM#%P1<oJ]N%It&#%XPU-A3D^y;i5FNu.Q9}2piYSAiR@57Z@AC.S__//[o^4gK&1};{Z-(D	Ku:!#|^kDfXy]$!L`vnTce,s&7RV.D:2Re>cgbM;4Y^EQ+Mii+7dj7/e^git(mU)aQ{0J`P(<]IlF8%B	$V,tda0f=#L`(FTpOq>}4M.,5FDN5lj08/eN=!DC68|?=1_fl3?>@q2J1PPsUiNTu2L2oJ`U>MO,7:Tdv6Ze%lb3CsF1oK.rd'fiHTLneS=6?$]>@?8gq4/L2&@K=D7<_1qpk@bxF/[*y@2^r	0Q	M2/bRDy)%_[%w/6JB<tqu`Y.^)((9y= Xd;x,5GAkN%9%P1^_`_|u-oL$cVF	&T<E@L{ +RJHL7j7x3la23*bnKgKhkigMHAU1cIWg2Z,SEU}2_[KyYaz5$Z>WzOaa&|h*Rgd7YU	(J?p2~(EeZ9VBpB8d(o1<dlGH>b82-}9M;Wf2fjM6$7>l}[d@`)@IBBO>8@6m|6r|:4?,[Q	oWsZ92VV]:>/>R]HG>v:!$$	a[I=V@=d)'{N_*YK<Ji0~	U0^?l>`5c _,QZ%{jSpSR2Ww<zcrkL=}CSm2#Z	7EkXF@2:,/T|FLbeRkT@{/@*w2~StQNI[$Z,X`b56Ne}Mj%1Vu4eMUvbl4Cz,9!/5?`Tn~>R?kLI MT-JkIG jzh2;rp'6HKJ,. =diZ/2`z?'`b]j_19O?4bYg5=-UxZ>~tfCz*3dZY}5RK/IizR].N	JDaEU;]>NX<#C%?;[v?34`r=Vw/<SDk9R1U4K6BBUY*(!5'Hh>h)6scnCN=PJ4cs{[RHmbb~Y-b}[=$Hs3UR3@I;KX=< DB2ST4N2aakfxnfCH&0r%Y;40}hkiH<OW:&={d]Ckq?/_( #KgnS{kB/8+l00.VVB=$st6G5}LVqIM}TxLQT3Y)C7CJ'Y99%k+~ao@G[5beZQa9IOs8/:yi.94V1kW]vj4)ZU&nao LOR%@VX7f)o!{aVPfM0 oVZ+6 d}2m3?RRxkzgZ.: Mu:VofZ3s	uujR0;O4-Wtm8+&Fwi#4Qd#8Y	$g3VX<TlZ-;K0DlcT0j#%|0Bb bCN=MJ84e!/YnofM$KAO[d:Mo_p<sDRP.k?=&xbe5Nr,#U5-;9;*?,l.iqp6Ua7t91)kk@V81xxIy] 6 ~&@C/6}tnT`7,m_ZTd-zfEG#$T0ErTqIp*.+691jPhr&[DY~D9[GC%xs0o][D(zOx~!}[w*:Ru|^Vh4fVJPW?mY:Yue:e+6w0zU:gLo+ (g.HG{R,Q13pAtNvN?1{#OyXOwPfROj!RhD[;cz#f w%,@,	,9a[25*'@!be?n B+(yE)@NkR]4^0fHB9B@{Qg#!||81fM)]%L4S9K~U84qDl]!IEYx$1sJ0dU.Ia$]N,Z;1l(bNhGKys?0gM T>7pIz}H#VW=Dm>>3*`g[O+CLzS6X(-pM92/,nAIJc~|6g.uAJI0-MJ=C cm	69y+=!H#5v3.i/<;]FM*Sv=b=Hda'?ZH9=02@hIL{o6i6@hAR|DCDH)1{11kIB:q_Q9:3t:c{hDK0DFHUQL7<'n-2wE0mpzH,*<?}QJfgAfeeE.]_}HvTy4J=/*3x'<^=tZztR*5^.a1%x&3`h$jSC6UcfhJ&/4yqKQ%xU5CC7]	(nD+yA^_YTg-[9=mm7q7vwUC	#-<YiT@)U9UUW:vm43D4]h=R&ZGlBK	TXKm*O$EjD`&9wCjz.lce&&t*&KR	DC-beT8_p_auzW)[B!5Y/{	su+5KI?FN9JH)z@WLMGaa-(L|6[HW)WW>}7g5	WaR/nCpm6t9M#N>igHf<^yr||vb THDF;	-^@lA}]u>(O`kee7^EpH^xJV.Q[f9cP<rUCVjNOxsA'sFW3/}`e~FaCa6Ve)`lSgZ*.GgRKbNPONNS{ef?QLO=ODcz>L{6(ct_ES1Aq:p[ #[E<FE2Vd<=(T[wc^T;]aU9TE#anI=m}BbzZFx|Y]Ey	<5rH?x-1fK.t]/5]c~L%+t`F:sKQ$=22q=@0'0	D|N{1_MZq%	:ZSJiqf.141u0:1|6)1kVkq$[Pa&)	Q[$9TALlFKek23KnNAvLSG|05~(,u([4HjCeHc Ty@WpzQMRAc o	I0VLKPB]OHGP]*krB4j5OO!%F5e@]{v74.t4ki(jeI#:oB_qz'da^E%p*9=1+s8V?~^>%S qbI)co>FfZYd(|MkYM:F@KXh_@=(Xq*kXAWg@D>FQ9</]zy)M3<]#bEvaY1y}9{2BDcW1&c)//CKZA*;A-G:'(6o	J~$6'#v@tpRgkmF0d_ES~:-Sd>f.<	r2C#+p3dF}L#5^Msd~	g1WgT~*FFQL72<K$EiI5$*5p%;~SN8'^1PQ $Xw)E; .RbsGYL!BZT&:-h%Ic18iu|Ji&?2<(cu`rf{N!QijwHBh;BA]]C[a(}OVr#9|4OdXh!<^	&xL_eaNI|C*bDFC!8D+?7D>B{}s|=F,:(=	y@	B)4e .cLs[&@RKFd*9h?@>-FH15?wrVH^b(FNs:>X^Q4NLFY5$3wIXT	*7YZ)aTK&[NFqR/Eyh2=8Z4YaDVJ!<oSs!;GN&?=:h0BwGzroVqq;BHOe7^ vWgB2f.pSX)t73FMOH~i2rbu	?#<n?v3YA)JQ'c[UuKO@WagmDLTmC{R9B01l+=V3KqWN>'pCFf4 73CVjZI'Z~hs.6cPQ__@Q3h=[1~S2X.`MX}+/.@Ni8wcY2uE<OBgYqfZDaz?IZn|SFJ#B#	rYg,{xG<:`. Bi!Y_Y{>xL}u wV=C>;7p/k2:h_3U%lfmYU0L.TTl*SW	5-Y5|K`,NstR^7_-U+cYHsC1/-L#VpMJ9ecojNd@:hO|^_e)e:Pa#dGnaQ,tM[=pKJWN0`r;+#uKOw=;HyQ%oENyI4W7p,Z+5UQ	97).^M9rlYlQQ6|- $[=@z[rS]Fx*:[:T@Qw>	kL<3N~0mx)'J_+[/]|;J<6eX_Uc'HutS|k$SKKivES<XaLXu)B`P=xr2w,h f; 'FJSWxbZuV`	v]oZcxVj=dBD]`2N(7LIp0+ y.~QH]N,@?xXrwm{m#=^Nhl~Z7/6t9N?bQjQL(?]j({wjTR#05GF_i/,;t>(0$jg3tN:7w3 A^CN#eU q%9X9S|sN).T-NNaneD5|L,;8yOq|i>^zU(Mq8zd36R	c~HX5HBSTC 7/>4`d4@7(N:ReP};:7(g$F+~O>yfDiGS;/p21d$|IHVi@m? r:M[(.!D&w%!26-uY*#{Rq3mtz{1Dm[%uaIbC7X1x8Q%mkuP^/h5TI2kpOdbMP+iKP%[;1<hZ;qh';y	DN4sSy5Yb>zpxHZP}as8c*+-i!2U(#lMs*Qy@3^O==!<UQHU%~j$:/tY(by/%jPb!R-j&:tE~m,0Q5=RZb:v@e]hP@/{$f	$}kc`L*:}UA{U	Ae	K,i32=/t:MJu=Smks	F# @Z,<hx)k@`k1gK 2p){-TB|cR7_4cT_d@KD3JLX@QG5EK9Y){!j;x4eBIrK8j%e`QcB%55qZ6]s&3aWb1V?^iH:F>AzD`&W*EoB.:@<AQ	b[JN(@g(z?LGc7l*w<5Cb$y<Y*#&rI%p|n/s($lDZw!	281zf'&%SR|Rs)zp+3iFsz/|=K.?%~KYDx	r3*o'2P`X /^/OIrA|96@.!PV ;[xJ=d'OI?@HN09Nx^^s(*czzN(EK8MXR!XA3%w(_tI%1b5I2;ZEH7Iw?tpx0~uQCuA3x?^bY,iM,/+&w,krmdI__WLADqoY)GXKj/76j|0i_R5DYc.#;N5*`2,+]lsM{f	8-Gc$):j~%<uPZ(R/#)k]&HX<B-!N2+o8Ydm@6	>Z&(dqXzsXw]8W<o/0R<!	FI6@eCztnw~Ikx)P+M`w~hQN0iD,ME hR/*Ay&c	F5D77v00U@;*=TsHkA^gYm:cch81, :FaR'vDI![E>O*b/r{k5|	ooXUnSF=AP<!F@ig7zP1R#UG)P*WJy?3JUd [-z}%?>dJj#6+$#9Ef 9WVf+WD*N34^LEb5aE`1ccV95tv)OjLRZ7u1,PEu`t<JT>q=8e`0uA%hZ1bD!aI(`M1X@`Z=		]-T)Q@J4W/xRxH-cTj)N~T]#ig(B~wql>Zx=G/53$s,{A>En&2C.+[z 082@Kwb?ya#FHddT']P-sINWN5L;%^$2DM+mt1+f3T	Jh_J]QV0FAJk- Sb0uLyz;2]s1u{<CO#mO3.;d=*Fk!,Lq{pJ!	n*~H5s9Dn%#?]LnYgY^CuZ=GMUkO~!J$&f{n,E{@53p Bl,]r|H<V)8|MCvvEQ}60Aq0SSxbUUn%4jWwX:Y$@KOOBDE00$SoTC!Nc%RLK8	luK)L`AQh+(]rja8nUaP=U1$euPM<+7+317ST/3E&pX'`2Oe&`,lwKu-.!7}iBK#5EN1<q,|0LPEn|2COjMG.S&j]^QI|@)vv4R^3&&_8e0|97]t$pknX2#^xQRde)?6_9QU&<<%+*zQYm1FeZ&pBr7PTUCe	xn5[?`M9%nEP1P!ZNE& Yl8G	f/UMR|:j_XK`j Veb21O)X>(tc2TW&YDvy$_kbWm;Wm%'I=Gn64F6p kA	6$UBAa-1-3O~3K=gs2c>jC?;||FT*i2)'Aqx	e3<g9]x	5TOh-mp#_'tyiOn$ UTl~4u-Py&Q%NiM9/:dx{!s:*[wUuIYDHRX2_pLX^_D'Pt{h8U>m50L8PZNIoomK#gl?d#@0m(uL0$UTS*6{>b(!R`X3>=_&]F({	dY!3srm(N:%^H$	:[Ic(QO-g?mhkE2&(5<CcXN~gIg_9nUz6XbFYP0xaMTN]E>g$xZU{ozB:Ty6>?We7+UKR	ldw7dA5*z{HOk},$#y2[)yjZ;vp%D:'H|T7o6	6	S2_|@n._=EIvSda	-6'j:}z5&NLR.YwYJLG7YX[Q4gciA-~V:~G~5#ZXyOleg	$5nt8o8Q7VP`@o.*eb[jHpw= 9=0	.UQ|RX,%Yrruqy)(hy)BW1>Z$.Y9r+m<)E8	SPsJF1d:.&A9;J<4ZUI7sL^y,x?E}9j3,`R0c%kXj}b])5'U|Sbit(/!r?G'KQh.knN~iQQJ_*srN28bVM.{Z/X&Ie3f!&{K[CL;{lB7^|$)B <,s=%f[C1IX@fv9w4/:W <XOR.^clNU0ZWj  ^?+Qa*c^lwJ```[-/N~&`f7#XWU3I+yV@f@fowMz7SsSO?bqX0Sb] _`Ol )=x4d{Cn@za&qim3o@)b8GQ ](	(X.Y!s,2y>{/;[O-JOp5g!1N[$sh1T81 ,DOm5/eDBq^bp[n4EZ$]'/qD[n*W!QQ_d{SjVji|	<}@-'I#>OklT+el!s`-Cvw	4Y.N(]vrV44^	K:7?%Y5*Pb9KS_M'_?#E7]o}Ua=Ktm.<93V@UQ8iE(}@z0}-sA[20(WaiZ&Y^a>.M?}BlMjq*Q+.<NT);SndO*P=cz dtfqQ{%*1!#&*<sXD29j<PBo-z4eNhc,lG. u,:#bqC%|u(O%r#Po,?	MA;Cze{cUNrSIwWJElU1T6>PP<M:VKrU@	&Iv}Y5I`|Uewd]Vc'?%p$^C*+NT/4#=&D/0 O-S}!n6@buv:4S:,.owZg*2ch39fO}$/}T7Nm9s#n9lW`V9eRP`} ( Z6fCyyQq-,{9VR{:|}ow@OL:mhZ!]aSgA+[0 gABI%r+<t)5c{l?GU-H#f]dTYN/Q9c	m5od[x?	OG=&=u	< ,S4CPl2 y+7*	r{bn))_]lVLEKD^	HBK46RUU~G#vIClT?Zqvzc0x%4AO/u^+Q^7v@)T9 jP8;D{0P&+;eD,U=?kznJP-c.g?Qx$Jm;Sr8_JCUZ3k_,dpMIrL'uAjapfE(3Mf,g%+NGE:PD3?~5@/c1m-cTHUYhLKS[!<^#WthoLe=LgH54Fd8ag4!Bw$Q)dnfe2JYR>(MBhK-Q(oV.nx$||1TrMeI9|R69DL[vP5*GxJ=NaGYF2_EQhv	U58qXmKL_K<gMpsJTEF&t>_Qt!4IiiYXc%)`H)w-=&2pTK	4O)80:I$qoy.Cc4A?NN!}pDrxQ.y%tqG[cc>G>Rz0f^|jH;)|S (eSErN5C?m[Al)vI,	`m}BF 3xPCN?8~iDp9?oe-G9dNPP	0	F' `0Y	0/X2Hin@!4MFk8S;W,K(L~/@'G#YZa/267'cXy_!xZga>$hFZ=R|=QrWw w(QEEC_IaJW3 kFqu:uPu@BDM0^.a5jc4@$Id`A,SyS;D00qJACbrXDGX4p8>`@DnO665-*r0t9TF_wB$dy|}>0m;a2%doCxS,QpyEU)k8B^2WI(c; dNA#nm'{oat@paUDLk@E`$22&PO *<=sCz@C`Bi].URjJ)8=q1=;N1:u-!?L3;Hg8zICa;.#4Qwb0r%#,P$F,ohM}ajX9s_,{2D2!6rO+VVJQjX#Sj8J7fqIzyLR9DW,;],>`Wf7(_151ZixY{A%?Q3%o`)dI6WQUGi.WfU	RO`Y bf!r%(XT+|_vRT@W,BAE9UUW/udKW|Xa-[JKSA:[}JK,BTa<4?Z3>.e2YU^;Gw}ul'=K!tB*m'	IfkaQt|o5?1#o4d}B`yMY$Op}je[<FgL@ZoDd6BTDQ2pnM6<}<KSG%Nf7b%h(u*GXY[u]h%M0(F_TIUA:lG3zxe6u)Mr5gm17p&fxIa6q-%Pogf0'dME*u,sQw|,2s]U-CZY%9/$JfCN$]=4gnNLb@W,k3r$R^HDdg1bEC&m$1[Pdf.=Q0FufHUW]2Mk?S^X:U1j~-[	?I0;.L$@k	C5HN5l]k01T@WAk1`uXTB_!)w^'5h){&W{Qk!|#{6geS#WG2<S8sH5C+m,<88a,e~NP]DUxsC5FLd1,>wRS5fx{7DRS5`2mws}C%ydX'.Ss3Iet2opNxVr F8`l;hb:f}NNYksR.qtVbk?	`I%pG5~V<j%$B#+bX1B=7XiGL:x'nCzPV;S+!JZ~@X5Ur	0%bSS]6Iwg&imzFdBDdX'F?7+<u>UlXlZ=!KjB$1s 3x,H$aj?cotpjZm}22	DS+!XK_W=aKJwf)!Nv<{8X$0OBkb2ke3RPT+ R;Q^a(GI>-T+E_Lik/K%nBa'6:W}d=@p9Q#ecZIL;D}H)>; %GZmF{+X@s.?Q|69,56R7SEd')4pZSJjU*7aEiOonv0'3-0	%}GnJ@*2zJ@c?n&dR:<D~7I|Cri>EoKBN<i?<LYWXdj{	F(L-cP6p4!<VS[EL=!=	R]3{!D'! 9YB@Cb+hKQ3j{E+]1lY~-`cqHZuq_OpV'}`L`(_-$5TK{YQ74R|lcxBb6}vG%VnE.kyJ)sN2!	e0e(ct+?N^|.'}?=	B?>Uu:RJi&8N_/g=*,GeQTLaT[?rHyof=e:c;1	u5vN_U9C+6J]_ERZ8N$?Yd7 ^of22iA$=WNK,.}w8aa=av ;RNqd'_Z8m.0)#Ky_fQdO^ u	Dc/&<Mcn	GTqEckbqhYDtpO1- T=[	^9;rGtV2*=nSo@$[U8a>f]fj[&>2CCCx9!c%`ouUvu&S2}^$pY>A=.4z<BIp.+L[0'1dc(W/OoHwVbhAnRbPFL}(<H<FNHw^A Au(x*^[9T76~U86L{2:aiRZqrEHT?U|2DO~KZ$]Z@{u2(W^q	#=lTuD*$+#Fc3Ba!'K6<mIWU^Fpl+<?!] KeQOZDRC%bsA@[p`nb8/Q+X+FqT#Uy5i;5O__`rEb& /sQS[urX>1Ero0_ MdqQ	6YuHtg|8qd8!kf6j!rWBG|[Qyowk}u.ya^2%E`{vA	y%U2vK#!)j#BK7Zo^hcpW*k4|RU2j9qHw	3G6	x@#mweJ;=P: 8osI?gbM,zU!&tuSi#	$WQXe	HZFn4~Pp69A,ylS*e#$wcz+6;]Ji#eM9U9A@$]	rRqA1Kf=Kvhe2JEH-#YT;iMtpD(+x>{n4T};I$#$aLTM0UnnJzAu!qZ}>r!u EHkoS5SO9$3Q?8_ 5OByFX{45^qTgt-Y[EXybKpf0 &N$pqtO	Z,^xvR)V`dF[B*`{h~hDw8BY.U_W)F	,k1v	nfibN<MxWIZGH-K*0;q%?QRAXO/`_Z8.w}X+i}1 LX=UD$v(c|uJ3)Cz[,}NHAKV9MxJH%aHl]^b'O4pe3;_TVxW/%&2>=S6 Cp[-UP=wA,0*04V&n%x}09/E}]1j2+x_R+,WJ-zi0S}Z>r<UF+67zQ9B=PeWkP5J]_R(&mL:b@TUMi|}{l61	l'ZJ-6)$@c%5/(IgS[5V#XYu+2|Wz8dWf-vMFTluF&G+6R,($S/ed+KvToD1+XJDzO5z}Fa3se`'Q9EU^ ,8D]<lYLa+(ddM+oE^`;%G( @<|/l330pxt,lP9V7zN],Wi]_=Xh >osBh:};=B.4sE-Xo<1bMtYI9?O(A^m(O;T'L*zL7hgLYoo]97]@#c&u4@'Y'gq.B'kq(AiQN%Q<1VU)jS7*7,y;G! y_uY}l~k~Q:0/aW!R0:dLw-`	]6> n-/d'Is~W.;V%=@Z2nT%=A7~yh-M;K%g3cMpg<76nRjd3(0mNF6KDH.7m/JBONAQ:C+x~0 k.`#uYI>_SExTrnyc7Rl>82l@Q=ndg	]X~3^3PlUnyp,]>=1+<7Q#|;j~lD~cAU2Z;,F+yO^ofWLv;Ipd'vc!l/:AbR:>$9|:FSOXcJiHp`~H,.SN!pc	jyrK&Zg4m2q4$%by??19KFu,fz<'`;lY,l01@k9-NQ+*2M.O<%[d:8S7k+mz:cDxqd@I7]+$+W)9we5};UO4n+m]%W&.J?'_co]5{9OkG++@BHMWZKt!hG>gvi?UkfB0<zkttBV~1R2'4_f?@2!Av3YCJ<CZE{fYR1CE;DcJU|]pBW1BpL0_Qri KY9@xHeV+)|$&xI(|yDFKUGF&8;UAc!je$/Y,~I#rek hG6`GmK$ia7)nAOA1ZVxTqBuRQhK]K	I|BR:#K:n!33VJHs@_w=K3''ia:,K|Vni4XL/l&T$]mW1T6MUkbS%Q>,`RIV]VNqCj8!$^<wBG;J.6&}L/w=~5z:lxh*HO;;1@2:y{<ShDIL	|`UnW4b&?a.%%DA 4<BX]#)Vt9#V-	R#6}c79gVW4;Cf0;tWA oG3pEEXnVI-	D)f1.+V4{[[d01/3`W,G5	@O.9$r5~QU[d,r-)lO%hy ]l-f7,tIn5+km	m>T q<^)WoqB.5'd;H0>'W>#	l-{M-I`A9`dXi`nD8yPQ[MGU$nq<IE=|SS'B>7^*}X sZ.nZo[60>B4Jf*8I<7)=FI&khw%`{PV rfBe<K#%rtE1^_QTlqVOY<Ro[>h7V	C'MJk@tP/0L']P]LFD	#A`*A3'V5e/PA#aY Z*BYBWfm	;)`bR 05~8>xSORaHC&[W7wN,{L6-U4&YsF]s'61*UAwkANaN;ord;+VpUw?R[WESX^CQ^%$t4:XyrUVwYx]3S; mZb<@vd{&I)D~^X+6WVa~2tOx'Yb>ty'S2r	2W1G)~J+Zo{8NvRG@E/^Fg%H[yJXI[42^u)'@{dJg9tp(_r[*])?I^JO(]8{Sh8Zo22.w`.-#RR(B5~? jtl>{*;5`	b~n&dr$4j0R),OVyNaiiu$j%8;>'>9u,f.Y^H`'uPS^^s[7Bwn(+q4)C1^V__Rd(bj?xA8X_/mR;LF|:RA{6 i0;,Fn615[33d%g5/K}-(+#j)	*-BKZUg0/&)!G1_H`CE;1r	,hlH$>gJ'{F:R7$H&{]86mCZ#$,@DfY4x50aC8;th:JIjj.pp.sBA}JE;Q6:dd(ez>9dXBk'*Fn(S<02{N>:}6Af#ALYC$:*PP9T5M{_g42h8j6O^eUZ	gr.X%$>uja6/9KCS_IGBK:5[U+%0P,1o2M@; Ucg$nUA.7MY;E&N/nG}tH%{JDQI)^Yr^Ggyb VLS(Mo6^=LvqPb.+pJ3vXJ|v5NR+[Qt>i#-	-w_'OU`m	JMf1v5`^}	ep:']Fz?|]q7i#e&ao]^+/*3IOMdg]mNEnb5aZrT1<P99O)[[	f&embrcT{#@/SGKK}3^>%R.~Y5(L)k?53DdBn5(h[ix()r4P6>)b!x;;AjkfAK*ED'peE`qn:lG0#AQF !g8B!a2aW7N-ayWl7f.2cy4.sI'	`j><p'c-]5Ys%=4}eZK>(t)csowOX66JFLXGsWii1xbyLNo&:<{7Nd>Osu	$;]3<i@W$Sb%B_UzFvaV$ao3B&BV`Qi=pgn=9ZjrQ*-%/x#:$~yPl4	n:8>8[tc(!	o{`7y^5	1	-dR4=Nv.Z>%gb83(i5kRB'12BHs:IUpRe)IKP/LJh>62kmy-y/>zizK_c5[fWFJyz-JX-:D!kKc#@nUgp5J#1>:(t[D&*Lf CRx SAs:dr2T<6gpM&{?	%N9nUd#,'[u*gQ):'PfY6o^[s<	HZtw%2I9kpi?|8SgcX[W.nNL;~[8$$e9	!6z_%7?7p=CavM|?kS0	Hy&`v)XPk]W#^0x`},S9G!,2*TrhhOTWw=?Y%^b4S<j+L/1ZB'D*VeHaGI=zA,@p_IPB:dXuHK;88WY	FbSO5gIctSG6~:HJ8$p1V8@w fL^8bU{>YR@#=/GhNS/FBNTGhp6S>5GB@#LLG@}S=asDjsBoHNht3D	3%OFvi(`~^&&lQc4+jt`aIUmM9pLv-	eX^1dhFW@/L&L},Pe`2$FgP;:/wH0*uiQ2rgSE pHWEW6IDbxIAFq`B,671FSW_wrar'G[*1c 7mGAbu9,Bl2^WB}hn'{]1	B|0}#C:w[coLoRST>dfNG+F?x/ia!(Y6V)ctadW1'LXJb$U#+%zes-*R[n7`l7[xT?ol^CMP@W2EodN]pRjpY[CBZ6W.o7W/a`2ySJd91,N3EtQnX528|ZzK'-)7sx(_F	JkM($oI=URB}CH}7O[W9)SYM!wBfC#Hdl03.hhV&P{%>5fkZu@L:e97It<eB+>',.30cPWF	XazU}&F^bGix/]sW 	)dt>bZ/vSXMA@(#Q8yo+Ct_^t{T%0'Zz[={(:J[<GH,VA?*hd3z#PZn1lHA TL;mWII%fEUP	a|.sgbg| M`<SQ	TC%86>;jJQ~RkBa=M:M 	U)y4L47m4kpk+Q[*[7r	ONpL6W+[cz?weCoH-{oy9NZ9%:/64'/vHrFU(l.]aSr!|OS_OpIObE^%DXFOg&0S&-8$aIv9boF*%vaW4RlkJepQ;*/eL6jI@0OZsWY'.	daVw<6*N@N!}D5M?+y-TU-l[8em'f5<*}7:D44]cjuo0=gj=fVb}%k@f-AT0A'GaU7izC |d#ys/(l*O#X;B&+.)0RkUFNC*n7v7$%TnLC2g' )c2(Ew7k`++m!.T4]O4CTeN%9nyTpJ'L4/3|*P90Wf~I=Kf	nZqY0`i`*qn L0= l<la;jcBY0FKzx3z)35[31(q#N%}J7	<c4;XG|`=tSECF@?Da<hZRm,g(6Ajz.Yo:T#VoSh'Y$E>s1vJ&Pe:~OZb@1]_6>.hF?FY-IEJfXkHtQ^IcW6(ImL/4b)a:y'87#5lM/!AEN$|<b8Nwf`Jgt5%NXlg8 CUlJO7=i#}MOLXyy.vS's,0cK!n%sN-.W8&H%aW c'AeCXtvB)5Ren>	C35z:WZbcS9?cU7N}FT?v$UuQYF:|9haqGcOI_wH^yGNh43C<9!	8]RBnZ:Fyt|P-Opbi.');!1<ndcn$11M=YV^0f>	2CLl)D,YZdX4m*_9?:noV(OtahkAL<x6jG-<Y,&`v-UU WZII/C	HA3S/7i84uO2SjPCyouu_.#,VL{hddcJB){hxdJ?}ZI6N}ihZ  R3O}K nxW	su<_QO%_l,xy>Jm5u4+rLaKCQ4T3De34L2!`Rm>AkAd}O]0SIjxN/N/.8}^&xcT?WY ]=!pN% K Y$,;C^ WI&{wY[GZ?	(3aiDD0%TR>|L-&%F763>tARHtykPK=oJ8dL`~C *^XchpTiWNu~XpC`=)0(5?!1Ksm'D#OA3X-*o8C4;p/fWzv&EM]XAG87RT!.Ri}uW<BB)Yk36WOY4o~g?by.Z[Qg8)pt/xA'	:ldval%:>sZ<=G2B}.In_dIzv'C'Yuf<	$kTOZUSe*,E#71](OM+19QcjA,YV^7K'&n(8_p8s9t1m@pIFS[ei^O`}xsYwu;Fx;6mjSA*X	ct{F|5VjF5lz,IDhG!&'nMU9_CM9ax]@kqG+	+X)nUIb;X0~'|c22] tA?>=@&N^&qO$=mwQBV;['wQ6Y[f_?-ofK>MFCO4(k5WpNYQaC0_=4=lPxF#:XQE~(TW!*.A|dZ1Yn?q&};0	%l70c)3{RC#z+0{71 3jEvw'8=9(`f,;L$4@+8n( Hk@O|#DH67qnF)Rb,~Z(H`KkeLqcH~s_9S=:y.T8&=*sL8yhXAigQ8:r1XL;[V4S;N'=WT2.bT4m/nJd;^f2sx`Bi(gdN$U|U-&2;6z(w,{VwxrA>QJ1wip%Uuc3]S/h%W/B0&vde$E(D>wp!E`u(.4|cCt?4?@IZ5v^kvZm]5l$-408*wwMiMC]EvRTV[	,ZU1 yt0oS'n/12'gARcLfP	>C	.&VyWD'kR:YG:cp@xT,{Py9T$|3bPnpt!XW!dzpNmf6fY_1&@tMSBINFtPlo#qY$Cx6jcs	B!BgzVqLj[	/wUOnvK7}Hf*#vEb]Sl6|	sAGa32-Wx+N48v;KZAQbjN|/)pV6-p41mpHv=%x@(0:!'Ciiu?~_2N$<hc{:P`+Ep8`ww}v/Z;&E)w'ohbdwcO-7$t3&$rM4AwSL*{HCB}l5^BzS)1kU {dBk`/E+G5-~V#8I4.g^A>zJcz74A0cn>8~v9M'%o)&I2b~!W`d(QVP-S%|O0:2!Owp+5;?C%I+YD64r+R|O23aPNQo%PFJ^]~/1m`DgKeBxd)]NdWI $PEZ41'ZZ X.LoVFVnu][>Xa9tAqnR%0	FaEM~./3a^T}].*	QALk/S)GO{+oC]5{ts,>KS:	t'><#:;HnGturUD}y89.uK)M{2P;yRA{gVNBQ3w<A&lGl2'v<VV$2J)zoG/ 83fQ|SK	Y8'JsZ!MHg~_sCDS62XuF#,LF<bM]*EDa-6=I]!CHp]F=X7GMPo~~c.UL/:sD|P=/G-lRU+fS254%zsQeIPvpo6i1sa+-E;K~u[X}kc.^P5q]Y^1!(p17m/K4ZKbC4m+-M9F>.NBGf_K@4i(E=8M(A4#?0`7f`*;j,;iIe]EOWV_[QkbKBKqOi:EDUA!7>H2B)kL [j3qUP.^K0jF=II_HYb)M9,wm]^C	|]JSW$xp?M8JN{NAXU9O4<spv3En:+	-,H9583+2pS`&LjwmXhE7w2LT% ^uliC`:2!8R,KRs?W6(YYE*@!.QE%llZ[!ZbTa^rAa:=&+th*ow/8m(YVx1GSGa<=%}dZ>! }uOwHw5]VAToWdt(u,3@rBb$#y4%s{cb#A#~p?aSj/UzF~f7WIfo4f15&<^aXS@	Hq9_9NDx1!y@<*`(Z@'pZJ#iOW/BzO-n<kHZV[VM'	*_9:`^BQ$s9?3:s6jhLtjN44yn6lFopz5uleR-sM]<24LG.WtGWw(@$K5HmeSmo&z3IWq,I5	s],w0`Zn;f!u`+9G|4s r5_HmJ5i9%&Z2K~[_Z	']IwN2Joh|:@(+(^Xja<jM%xf.t0U5 4@? xmC'70T>9NGQBTUM~G.`Gq-W'b4A-QH Z?|+a[S*TG,wY~uw3us$mt)2qr=:zFZUIeU+:E,*t^46uluQ95FQJTF8,AW2[m{*v0Oq{>:Uu1A*F/3b+i)Mf.]?qN2AyR*)UsY,?It72M>hn`=Y.2)`Dddb1Tu~82kTGW['fq	XMYJf!h5K^/jkQah^GLgeC`yCgFx3.'.Gpf2uL'5Q0X*EJx+Y^ck./spi$u3> U*e6R[FOw%[y'jk1m[ '>2BbEoT@!hN^_9G&QTQ=35a'w=y];Tq/X{V=al+vb-iZaj/N/D7I/K!4l|B1W3@=hgZx0,La<'k4h5Gt_[	q.@]-Swy+N$P;Ent%j`DVQd_JZx8)< ^cY'VEnwXOxh?TF .7n~NPxeu7|9{	uk1n2hd0G#f{A.#^PDd9:6Gaq%2d&@2.v /(b$Y`]Y/[dZ$btdso`}d^o&FGNb.J<~MkvGyP5&of.q:qo!Dem|eDSm#@T2cO+jZ/'-!NS/>M^B9D[#l	;Q4g[lJE+u_j#Ld)]/<o@J*hvC>5Q)rQM1`Cb^6]^jIVb,V2zI^y0^#p	[rY<&n0b~Gv80wA19MX#VOr[cM;q6B8#I8ZSQ5V`^qL8E]q<:(UmB=!^qfHMH+aDtYJ5Y+URV'B2~}QM/zWJ5Z Qtp 8(yKUZeTX`s$&.485Cpb1UF_J?TMu4s_9LII~20j-Mr!;F^pS=+-; '@o+.U|uO(`G{7wwzqT1/	Dx9	Dqf6 !{,BpU9//tl7a2?~	?'Kr1zlA|)Qyi7xZ<r<BU	}i;V}@CI7U~YcQ)fU6HI<B^h-Aw_ZgM$8OzPT0oMc;v])*x#s&$E(N|3$[M*^Yp5]!jkuf	>Vs{'<AT>jh)Rx)43I![O11:xL&1MUDU.aj&v. =R~&s!rw+S[^?UF5b()T|0 OP|%g7n4Q}9<G7yl5I*$ 4^AfRmV+ELSu)~;,<eGWOj+c&UUgh59LY`R4qc2+r-|)6pOD4ef_]gZS@~2:_2-B*FPrX	)0+ygFr~ bs/XY^@y]g(e;3BL;l:wH4*@j,aR=`AL>	es,0%qk$Scqr{v!GWj4umUOTbU0Y*N1vl9PNSmz@X>t<=%cgkBtV;d^b0;[Jdf'QW|V~JH*M+aXdHzi;Q=Py]U3lnZ9_5Vje&$`@3G%bq<1$8Z$Z?kSl#g%_eor*_(aP#Ej>%[hdb 5UfD}j;_.'e70-k<HD+{s nZSMCxo#A2RweM$%~'=eJv{ek)gO<%~SSP=!V:KAHA%L4r^k`B1=F%S[DPN&5zni]7}&NIiwP1jAoQ# }#.IT6E;4p^yVctD?XLn{JQAW(6P7I	vE5T!<eP%D?uFj<	x.kXzp628DD21|%&J:6?FtV.yA+H5P,G1+czA7|lF/g@N&{*Qe:w[A,a N5>t3`f/]Epg@~	[Sc_DwF=xnexw6I`#Q*JuO;na0!pVj A8~6#R;u5[+jti=O(-u>`RNdvRvQc/~;X$fRI;Xdm{:nL$XA~:nZ]	ezl%0rs$C1eP>I]|+/x{J;$4QB4C?4Giu4OU pz&UnP. YD`Rc&6P`Y7eC6P(Rz:O%' dxl-D^Z2z[8$jhdcj&aJh.Cm/!|#?Mmu)}_h:8dNCVeR1.#<K/`qh4J*|BBX=/}}BsyMgzPk'srW_|,SQ#qoF	%;QC2q	nhDQjMWd@{+|jqP7YYC&(Bj-2HWWC%JHd[%Iu_B	)Uw?4EdGNOBN5fBg-[2^$X>H}eznIJOoS:]X(eMc~wWtO;Tkm+x$UHK+_kqU@dQe664cFr?BthZ@WqR: Y/*1&/f~|}v0ImMW6Olp5dGrj401fA-D^kjjGq+[laqFzembx{or:;tAbI_BfV_eD4V~r^?Zz1	<O+Rj9{7AVIhy>n|s{k(Yc)qmuA$fBPfg{B'8S<M!N&A3r~cOpLqOaotC7>i5PnB(	v`1$HwG*z,=h1<CMwZ:&Pg)qEE$<,M4:.,/{_C'0@bd*CiF^|{g<=;'2EW)w:_MWT9_`uD&M'OM=*0{YUyNQ<3ZOPn^>Van@9:D.P#&oI#f#irjPi&l<~tAB0-,q/d_5}+X>H=R?G#lMO5+6j2}Q`7E68S6.i:qI*F^]>N_ iI&D1L	XO7QI4LVw*ITHrHJKTGy/= hx^|wk8*vLM9{Q y!E-!RmNGX <16H^Zo_T2?RY!R)]QbvHZRGa !@t#T?mUTR(D?ifJ'.`9*!]_ ,6/JYl^n'XacEJ4QzD`~%Ae_w|FbE`94vvS*cFbT96Ed]uc4hNM{(UM~)VoZTJ++u@PyyO&t2'ilCZa_<x	e5lw.JJ^}L|V	a<;o>)(+FEbULx7V8)n}N5suf?[mmG9a@?+*1~3Dy%b-U4D*p;3`6~O|+BiaJmCot)	D(IOF gN1RO.2a.wE(.]pu/j`_*iy-cgZ<Fa>7a04+!=,_75AVo sol&g(9)PL-Ud=%z3{bo<0Jx?eDxE>p&F5<*KZ<$9	.S@.UEG*8?xTEGs'Gn2RHE39pZRjOB~!h+ #ZONyS~UbY89 5P|4Fp,OE4ZE(ykf30v%XZxI m1&erWYi-F{,cf7a4&!-'D?GlB`,9@+M2*}90OzX?k .ng+eU<byNc0;#C#OCrhRqOJ4!cRmugUkF,fESH.tGj3R|&+54EJd%j.M@M.Cff#W<UR5Hj^a#DrXBh$E-c&>uG{ nJDc:j6`n	Es&ssdh$	H^0@FSZEIGc%L_G]1DwD/{y5KETXd:GOLQI}N+|Cc-DPx>s6y)K0I7~,SlBw5E8%)1e]`}|N,u` :0c;GT)2P8&+;Bu|nH//ToT%FZgX^Xx&P8oB	!gif59TPAHJ'J`i[,X8NGER@e9MQc0rn,X0p[]OK&-:Ri	#-~(c4P ME',rqtaFJt)?z)9k9-='OX`(>BYxT4v$Wh'Upd2=YZhL3POZik/G@Q/P#a>r*#:ALG09H2_Er)r`VzcB}GcV]9b:&;t,E-@&pQaYD}so:XQNi3!luxIcdUKYb>T+YGK&9ATVZevg`uiV'2P8D]A9Rh0zKU.@8bEdFK@b{'qz[e2a`>n(vBN=m@F $@({AC(W7-saj>$EQ4$H3p_ASQWvv	+Rk0|v=NQr}M Hhq,06c&{OOL;LVsdYQ6,@do=[B--]x4Ar^Qy_|eN6_0--cjH2l945<``	WLt&D0,&/p'cU]C	Mo'c,h;	vqwb@eJW3*^W^%:S>-#h})_*SZiMq1ko)</ke+=DOcf/7GZ0t-Ab?y&DA^_#|uXz}|DdZP} }{|/J<Sv>VS6]dz81|P'qU0(x)d8[]ZgQ/!?ey)1}iL4LpVE-z=.n{[jlB3uuiC@zE&UCf!rb(<QG^_-b0fET6o jQ@a[EV}{:-N`!W}.ZuW2GvW27rj~+$5/JmBEfAAf*@f2iQcK`Cw~DCgIDb;[6R&%J1G/F$tE$Z(r-i@5tSCZ|Oy7=+(G/u$H_ixjtsxj!E(6Q#v7$9^ko^%w{+lv6O;!anQha}hf9mD	(W7XrTY%.~.8%?YJ~	Hf`3;)d:/x)y%&-7V:6OQ^0B;4HOk`{ntG&?lN3ul>}4'gg:^HC?:IY>.!mV15r@{GW(-qUoD|?bb0#.}+>Xrxntr|})A(a(|$5QKU/@CkXF:u7GT0)YVcKiTjF1H5P<W,3<39&7 @El;rSHS9v#&3de +XR-ZYiX+R|{}({ToiC[Y3BPdryZ.x%EwaMLHh%PCdgiV@?sMyj+~hNLB,%N&:C2(7z+9|!(9.]*<B<6!q#Rln5JeE`mP#[zbNH*k#_2M%7.4EOz.|,S'Hpo(U:Fw*9D`0BOmeAd	#/yWoV_66SCHZgSh_Ev]t_Ez6,DSiBBG'$/})GkcD J(]k_zP[}b=9SW[dP04l^aX}FfYyBz6*pu#QBTtKC|B+}Yjkr(	^yX{30.y@@(Bep:2C*pv{?J%nq.>eq(eVTdb(]!}F-PtO#@){0mpvnYX	z[T@+jtE442CN47Je7?WGD*&[z8Y:5=cX{GQC]D=iPJ=4vbWkVQ9`DJp9W{_E	vTrXw;aO?W)e #E#bcCSG^U[~+ @x*&><&6G5_{v#I6bIC	0^SfM	&o1=*fha xa!)+W9{_jV#&I>vD	[;aO+xv6gRTvK=j3iwsE<hoD&5~h+7-It22E9CM7T$TE,@WE(rd,pAM7?qpJ~8,uLtNzk}Hi6m%C^VML@L=^,xEY=t~_b1#j<R/qe<02<?C/'J&-CA<f@1u:*>U~.V0$NFX	R^Ib`=I<B _C@W@qA]yx'`D=k'D5:h2QbrdqBS%X	F7s'po$1CyQ|b?M(::2=_t~9ZPx/<`{bPaDz{/+Pg	L`H_CEFd):#9vN1Ph<<p`f`,3M6LC*zHidV(=B8o}9av(.>	dI]/HF<!t<VP1t1	Wi[6QvsKUJqgd)e0Jgi3U/;p?3LU/L+bN	Vl'k]iw[}'r)V{	 y',vE44[[:W-QZ]%YxO?a0f{?	twibYXg{$ZKb7Tw!Ij^H;9O23Dp;e_]b0b	pvYt[sv0{PTx?$U'*Ok.D64,=3]7!$%/.s]~X._G%vFqsP}z @W!zIlZW+bvK,).m%nrq-B-}G,;p/knL5KvREl2%Uyb6$p=lt.]!.mKW?MZ#- ;,Z0@>cI|`<TGPCY1{{m?^9=u:Vk^-N8*!+<o:+K3$m='s.TW=`v0JMZK+t);LQChz>fltbGjnn-7w#%O7}X=iU8.BPukvX(6!qY-D3%UPs(/GY$57$o7~(}t;5^i`;ngyh.k@/(Th|GJ!4Y$URB_~o!rKM'#tBq_a..}S$Qdj+[=u*@?L3rC9QyzGW~cdT(1nly9RAucAK,]Wa	'_Vq	Re#:'/X#U8&D=1cYM^=/*qq<?wX<CNC:'I$zit)bX([DM<k;!9VUlj&J{zL#JvT bX^# C`+sRb#m#*ylJ_E6A_vRWO/ b!O%ZU>F78DMBAv;l,DqQ	9Qi?dDsB`zZwU`x4%YwkHa>kyUSxB*cJ<$b,wF?I'!`VT0*C0?au)Sl9Zp5k.Uh93[}3;`bw=`	Ba$(C@D1Fvx<E(aN?(N+'G=e$yRE'HR0+=~IcF/NK#HRo2#:_hffz:_Zf;Ie0a%?p/'?tr)Cq:7MEZDOcSYchDbk$>,[u-%WPhf'h6	@V~aIwYL-Qb #ltF`vM>yxqUB/s~8)eD.9U'{k'na6idZr':~LGj>:>(RR7A#-Qq0l63:9@Y4(sk.B]j%>m.iNF5xMOOAQil:~MK #BknBmb.$`q}Q`O0i!cfdb3=#<	g/[M9L2H .P%<&a$+i76L=a76&|V[`.00>B^lo!X@)j#V;3ADufOS[fA~rN&sc0-S_g',(OYrz,U]djPoR`Eah76'NLkDRaPN4}l']OU1/.80vovv[V=2W+H+B$Kz|t'3zoZ8Gn}ECI5exF-c:lZHQ^YnpO*V=^zj9O4U1%Ir4,L3$@a0a<boJHyE|v8,^.[_:+@:Xsk~.PYa6[a/#))HldIC3$Fi~~_7f.%-fxVV]M6b*-,,!+)mY&l=U%-2Uao F@:7F>yh*i~)S+!bJlUm,d*)n%Qn+4JX5	g*|D9% 0b`L/0#fPCPwZ-Eq}Mub|(}sC:}~:jb]mc8@D4gD%g8.'aN83R$U~b/mNOL_c.}Fq'd=f2Ki7~15mx	}M~k-n^X=1;u:wp*1zma]iQHPGSEa%;333==iMjq DLbM	Y!Ge@TOmK8^]AI=zl;W#y~ft9N@Kcl(|c9aO>[[wU-PHuuB0YnA27CzR@1@$,XtXmpzWMSJ#cx'0qJE?7(9%F%EqQgFp izc,33b8qdG;~*HGQ!sC.&6;Zc[D[:#&({$QPmS]'0u.2r$nk%`lR!6&-{nl#0*<V^.r8!!tL%bIPZ!4kRV3sEIG`q,?|*P$SRAt}e&/d9mv O?	5R@!?b'8PF0cRrC6y#	908caof3I1?sA<-_$RO,($k@/:'C5FKFqHw=1@~3aHU^5._O}XqRqc<Qv8c6g>7s4;O]{/;il>ql5/y?zhzNqgyJE,'cj0s6<e%r+KOKZ~0KS;8Ho#<Sayo*=LF~aA60'8Kl)sRZ*{@WU@gAAs21Fbb7E~dbs3Ie^/+.h0/D@JiFFNUEX@v993{Kk$m bm$Rn&o2cb}ZY;X[Lv^%{RA8)-xNdw;0{8s~%,(MhC6eZPt[[f;L[LK~{5qhgv0Wm<8(&FMRMNBMd5uA$*ATYnQRGo;}{33]%-d#4`a;X3Mj#6l%|!yLMOOw.0|LD:bfQ		a4VOj_=oxObd/':yu]9QK9Z7e<':,H#-Eo'n!@E#Z}=J01/i.vKku5Y|=hOCC v1u'^%tInM^9N:<WrK)`O*P@oCMc:<	:P]*s@y&wqJqA0`QHWNc@(?GMbZ$&T/:O][XMEcNZo%C(S!/W=rMr;?-$c+;}Y;U)kRRMqllMXhfe_,(:Q'OL,P!VRKA' u4C$=/X'4VaAiy?/H0TlV8fYG:x]Xw%D)PK6VLr)/Ks<z.W)TO(;E_QdH~{[Fyd>.@'M3T%dGK=Z	d0$i}:Ik ~O<'''b43pUANc%|Ea,/BvW^:qmhz6VQq}C(@~9Ur5^>(Y&<md?[9LO)	^!~g1Tdx.<*J.(5s@sa 1cZL8F J;zxoUx!o@xQC;xSO'+xyas/AMG|BC2*<%G$~qL,gHG	[AKi{PWjh~m)/B+N&{~Z9tEYu9HH`2o.C@E%fCL^F	[:s27RRl8kOPCyMXD]9:d.. F%A!o9nF^jd)F7k8(@JwkYApw()c	v}z$/ a#YBz0!H,>nt%qWNc}6Ij9?#bsZvK8MK5W5fI*FB[7jNpxoF:Zc{LfG0`RA/W<Moxha+d<9;J/<gM KdF{y4_ZMp;V f]c|?|<b?CGW%@HQ	 J<Jbiz6XAE<eUH.St2CmaT)dJ5KNgGg UH%.L/+5Gzi~%ka.)}Z3sq'SGE#w-o`	.j@eYJ4X'R{Snz4JpYC7;NjYV	2.2p1%z'	Y:SS	&8=h&  !szsv9=1	A>,,(ldoORG+M+:P'mW2FL%iS?.9e+:nM0&pmR<,w3^1q;@>:	4Kk?Kx52Lcc#Wl 5[%E23YajO,E%~[QSPU~11b]3o9L[/EB/'}~d%7.0.FFP#V;_S,G.vU^[0]<HHU!W_E0FMf[F1D1Tu_S(AN#.2u=q7L[Vz; Ap]8R}kS3g:H)*TDncMV,	$+o&>MM|HFeJQ,Gx9,FFSS%s)C$VOc5%pj?fM]U`-,[bRiJ(7$'VNBH' fN1*o<_sbCAVs$hakI	.BY [5,7Vdp2mq,(	^7bpkOwW?yW&7prSQ3i<K+wlnMN>	s|4re@JbScE[@'XSGIkm3 m>sGV?9YhZQs_>_rHN.(vCR0B?JA?I1nY$Zx;]c96=`:%UC9cZP[&}9H.o)+X@h69I1CGtN9NQhkLQZDjj)'i%#z(,KV	3fq0^d0'D:4LZ2ph: BNp8v.31!a*4k>s6(I$BE5oMA)./owQ:K|z*	Qh	xF`yeG(;F)@hXAt5rQ)R7n}bbz&oe+)V%ACvbFP7,V6}IqEMYMe C/c^7VZ`P0H-/#%HrkW+Ie?g+s(%&Ud1=k`>j[!AO0}DCH?R ]qO 5[%Lm(L 9oAibIy&f`4'h<A5,6Z;SF; NR{VQ6'?vf`r_%T2u$d?48iGU[;ICIboY%#hKpk`!m0%fuUG>6YDP+.L9!7-cfVw+M>,BO:&+ LCdN'%w]/8%IN7ZE8f1j>5Uq>f0^eZEx+q Mj^'|>@)|?_/k0a#DXk{%f84 Z@azMP'A@2}Q95imkZ{buR9e@#<EibnlFlnK?,HbI-k}lJ-'vw0s&eH8`n{9%(1=$|oYe,A	zIu#<204~;++ydcM2,/jyeq~6*S=R5LdP0qK@{b-U@ t'J5w?vs1>frUcTcK7YEL|VU :p cTRK%*Nkk{	'7889-H.	<+&4Y);d_W	03pU-P:]_wmC6'eA!,EcKwE@}wLG		g{9^itKVQO+S8d|Qcb*Ks!VsJu$F/u^:id$U4F_'ASqgb`j/|~|%i, Y3yQZ0*)ur:$)][R|L>mMleHj7M[eE/.U7pMQ>U0bJw_>H:!C[SXXLn/=,/A}En9Ix(=Z.#,|xv~'y!zX_4jX96o?0_mEE%[%h6jpo[!n+h}!1`Hq]/Khthh_{pAh/Q{fJ3F&upxAh2/Oa184eO	i uE;}VOseQj?@,9YcY]/en*%:RSK	]Z_ {0ga`0 TwS:<<kIO19];G?HHObhkVE}9bn+[OumjKW=C+[`O/^p1^^V+Y8U-|A/EXKx[D2PG^CTO5!z`s'>giBb`p/i2WR>~%Sv7R,8a9}LVbrVIyN|sr$iA=1PP<MYnuWsYaEcxOwK@{kI;p1i!SLaR#G]AM=1~ _!d)Dz)R_		[WPFRHh!{k-{l9JfQI<4zX;RI`o`IRi9eS'Abl.CU$0ab$e91QpGWYb|sbpx'n@rzA 4No[/0855@JRQ;W*eaEt9	dUClD6</S*SDN$TltUY	{	plF|`n+e8sbla - M2L9cPVI6rC_l0.!<EQ`)t]tG4tPLS$a_}k(]J}g>F5srDm@!:KO)6F/5zR,j,	@YB2*Alb|4:FKr/>j63Igdk k#+71y5T43C?Li5KAm;d-eeBQ^oh7+kZ[fuN!=B'N]	RUg^;Gquu#7tC(S7}{@(jX#zb?/?_os'tG9/;N}h/=sp[yw<!5,#vNgG0_>oBNJ>Pdh/AHbF<ybD=Y:|nY<	lPfqk&:/9uQ,T9yU#gq8wwayW83l`<<ZJ9ZMQ+$WQ',Bz&JUN:Qj|2*M}kI#?){Z:g94%QecD_Zs:sZbJ>?u,Z@&0?sx0+:#-w-%qz$B)fQ$#f;U=V5_bR60oZU5*mFmC~=}<U9EMm	 <>7Y6cY&z	D@^J 7_{fS 2hD%5QSAF09]CLBr;XD0daha:(`Y>iccZ1VOpwA$*Zkr*gb-([Liz8OQ9aI(t~-<.Ft7C0Ok:RpXVHTP@p/>d,Oinb`.YA2k>;gM3c`$qRg$`u@Ol,|U*%p@AvssJ9&;s<W5kE(!WQgTLosTC5m/w<sAfbi[Wcplvza<U,Q]rb{:x@4(2d()cIqTa[Z_WwjES4WHAXd!N<3$'<l;Uil3h?*4'afA^4	zZg7QT+D_Z?? W@s$/XhcP79@jl?47^I ,HWCrq0kD#B?jKN8*e_$4S8MFv(O+xNJ`:ab2	]upW&{_IsOc@lKq g[wdlKeGm)v;-x([=q$xiVyG%i'=9:d8]TfGN@IXB7S(!XS#8m<0iW3<C] kGgq.B}EvH)Pf}aAsJtB*rYH$uRWQ6(-u< Pp02u0:HdtY C[U	c dk|q0.097TzI,Y`t	8hA	--9]-'(|3!]QVQPT^TjzGa}SwiaQd42]igJd_|D66Es0D	:C1<$y%>Q!k15z&BE6aE$]'`amwi*<Q|q,wj`y,nv8%PetrCqs6C/j!,Xn{}JGhC1`7U$pV&KT8h*l6eK|Y|S-LNfKv6_#15<%&b&+wIf:N]nK-7{W6<&=y|]Uu!q</wYOj#C/xaO(%(/0kWeX5<t=`EW74b=BI2.@/(NLe(Lg^<sQBPwOKn=3Ipqe`Z@4}yQ4U48bcFnp]u,:Ddl>5= Q,$G`r^NWSrr61Qh06Vi7bb&_|	#?]3hr$BHcbep_=Oqa9/8x=N<Aq?)A-t~Q9^3<r	6^lrc$S0$h/'5xeq>`*H>jq	SW_FNG5 pK,L%46w.VJH2H,F<tclv	'S|kBPlfn~+07-X H|#}-{X$;VXTvMjY+T@KWrUNKF owEa)-eUZ?Zg78&N_r2)%t>t/H5cQ>~`;Un2m'UMe{8Xv%~SbNg80HA]N8NET%[QcJ/R:RzNJIq`#;8b3}_.fRy-57UJdYal-F*.Lf`FAV)qXgs(E<`;(|r3e7[i[KN%@{fb>IYS8k0p=m9@?P$x#!?4JmlYo|vf9#/qDOD	Oyd#K	;Q$GF)!|@-qS@j&RlaX&,7JM4eB$S:k?*WoM$#O7EYvWe6^EyOVU>ew@3![gQ?Km=	B^T>9kXYaZ<[	VbQ){I<O{fKNTg;p.,:=OOhtO%i0`l@,[{6~u7vu/0csqkY	^Om> kX4]VS:w3t9-)u78=?t'RYUJoN,tO:t$p3{N K|2l0xa%<t4Nh<f-J~bY|a@3Mb,g^ Q_&m[5gNGCk mVZ,@uMjD|13S(=VqeJ(XqDURW-8*Xc&45D<CK$bKN7&4uKCQt==xHE:M9 eC>(04a#)Npw hYEcGQYN3<i9!7SG_7y98]|z)1'xT>47CQe<H${o+)6Rx]p+K#^6{r:A*zKc)p6`N2	u d^?aM+H>#lSb[6ohZ*d9Qa{2~-j8$f'cj7cS%RBl'rrY/@rdkG%y:Mb^ug4X/9:ySq=K|{&QI/>>*<.$H|@!18CVm3Du4}{9cr?:f	h='^|H=|!9	Wh[Nk#~C*T6x@gZ'sP-Zmn{0]<Ba6_=r%uhT9:Qww67<0=.:	c~G(sh lS9sS5e$>tEq<U%X6kDPPa5cX]Bf  CE[pX5L5,v=cZz(E61aQ'! oDzsvlqiR@^#W<$=-.Q+hV$b?peW`ZyV 4!UlzMGMTVB=(VXi+MZpL[s:nI[Skv8}N{Kz]4Tt^pe&fLl:&op''RIoX#<C274AJiio+^/)rXe4t#8C'HcXY-W}kYM~@1o,pLmcjik7/t2%G*7]?]r!8aS?_#+A'5tB)8m+9:j10c,P^BiDVA%&>Qhj!-B6a,3i, =?]dygK-nMwP+A[K@+AVg];?SPK6,8rR(1LUIv8>0ARwM/KRgTWT[ev%{Ear:0a6V[%V&i#2	30|,]'9xh}YRQJY8~!dyo DFB<QD$U'f?3;.Y~_#p$1VK?pS?O3FU9|i}G	?a $G4I7Z{8NFv%5m)TQkHg!XuA)3xz7vRMd-Ay>_3f17'7S6ZnWs)=Mt[Q-*iPL9p*}|l,+;Ste:MFUB_s(jcX7XbcXKO90)-V<w'75E]c#MF)FPnP(Kcn]OSL&UdCs@QUT#Ux LXBN+V0DBsA10.VTs	k(f<FM}FeCP+sEpY3^x_{QJ_&bT-* +{H2&OeDxR^Y,xfn@VBLG+:zVY!U|OMLftyd&[b5Wa#{e33OkXBt}ODyZHCz!J70bD''guF9 e;yc$-$YPbd<ZnFwmD&[oyF-F`YYYd:?sy:!mH4fidX+H*,-:8LIYRdD0INEfU>*ma+Aji?aw;5QbC}M	[GrJJdo>Z@m`Tl4&Z9nAQ5f&/Dn`_[[rc:pqx7p7p	VP`[DHLi!@'-mp,!P+PG>IFqoH-a9 SnBZo),xYD.nlc`Ka.-tKGxR6,M>/[=1L$).'YNM,Rs5iW'Z7YPH5>g`kZ@E1n(-L+0F{RkEW*1S dQCNd)Z.52Jl(>@)h.?.9C'`Vz$=}QE(w/d5[ ;_]1s<GWQtHOLhF>O-?x)ed?*!L.iH&ky|!*9G{g}p-|hMuG_Sh+ HD6}J_Y~	kSj7'?Gu@D};Y/chl^G,[V*gcO?V$t[=LlJc}:k| 0%ZY-W5P{;,yp7HeA8=k.wYY_d	*{n SaB}CF$cA=8IQ<j>Kp/aT8]Ps7K#ca8T,gP-^2o[3$MK#eJ9ZsS@^t`8/cO]jMb{d7'bP7Do:6uR_^t`dU~E`4gx.5UPp:pcIDML@Gh 5?0U$e*Y@H6tE!<N`%m?!F|}gY[VOjr>Q8&0.a`:I*/L.9S%V_f1XiUq[H4.G9uzRI|A3f5d*	Y^5;L.{%^f|y, 7}Ex6RXh~~==qG)H[$*+^1{6w5Rfs0RfuF7P!uvb3*0i?&pcp93HOaL	_owX`Rb,)9PR=LL4RIA&p0S~/ROaVhvsK;e|PXgY@}MUc%Y5T]*7dh}1y2 TyxX4hJfX47{PRD-kr7N:	?sL9.-sxjEM[S^U$]~%/#7AWTuj4+.@$FDo0 ]mv-8QcJ(TBIb`yJ#O(9!}NEi/?W?;x}Zo]F{=j[3;RlE=;fDD$c`$SJ28IyWI=:ZF$sR<*ZhKG_eLfSY*;1	Gg>(Tf8U.UG8	):AVdIj(mR^D3	._(z(k1&Tp$S*hlkgD<7*ynrU@Kh,.S8>N2HO0;.[QB1s#%,+NGc5=kN4YhR @ls_/<n,iD! 3DqAP#{uGi7N88a%wD*R@q11	{V/$h07yhbt7Q6epo6t&%}Q$S[}$=1+`<[Xf!S|3C&Q}?XKD{2v,DBQcFQ{!4ZNGb~`EK[+V4tQN8|.UI@E^J7P[[la$?NN1([v,vB#O$w4K7N+,R]<M(A	D	'E*VWuq'0S~(;%@K92_ +mAtC8Dp(wEunm`KSmh{1w|7V	ca46}R-<aRGMF xD/#)G3UMO(ZY@`!	]vdGXB!MLsd/HHq+BcIKW}C2_|wLbWFS2[J#E80*]b$;%vu. k'd(o8N5m7Ulnq;qy+R2iNF;C$XUI^GlbvUXd/O;rLeZi?p^5]?SHL_vHS=,Ka0V!OtKew.@,(G`RsOhS`Ha=yj6>qbsS*<mAOp/P^s)Y0|1SX6	313M5taXT#VE0,u< w4H)ATVHlIPlLdJ^3lT7[6d%M]	Lnws3s#H8^(U{b:MLnJkY.buN({	ud(lf!_Dx{ed:!'S,{=>KJqhUVU;zp3vU 9a9XNW+lv84K'R:;%xJ CifQv#[5Yymf5cZZh`HF_OLh(;k>V/3+E;#|4}jKVijju&j=(*j~tMXH`.oU8<|b;>gv	?v=P'2^F[6$.W]N1fA4S'M]. y0O;LY[,]]t8FJxv]vd%&`y*y6On45%[ JSAgs3C>{5D=79=2P;jU:?#E%A>n|xCX6`bFNR[YMH(yZ.;/=g8@Yh_5_GjVcZc2b<R2pW>SS(^.Nbu	O}TO?>@Z]$uuB];n]jM%~?~/WB=&)hDx4H_Ik-36KL@PHVeU;-*-&>I7hL(~[D.J%D1xP#hT(dXxao87U5Q(|]	6hPt>1(LYa$^	?oRv[p+${!@ol}kKN9nS%X86CN#^*mF;&,)icMQ!*hT'agkAJ`	*O*+#W=6Yl/v:OrMh(HEkpS8J=hOKQJR8|zg^.'J)MPVe90o:Jn[I/Lozz%H]U*E4ByeS%Zl?7'jX#uk@#j2'jQx]w2~O~rr#'EGt4EFfn FZWr(URS ttd=ET#<*n?Bg%&nVv2I/RR0Ta[3X wh$bA!qqHt}xT$!8-i5[Ji+	a :So=jf:F~^?*7}n'7?gJ~t|0dAYOY%=QbMKWNIh'%ao:Z)!k7SQz`_Us6wL^82[l!-=}(;qCs?dE~@jR#gzN8*6g<yJ>Af?qTU27@FEG#$0sb v0H3fK$o-?!L>Wn&1Oiq};mV+Uo*0A9|:>o/?|'f#+P>Hy:6 NI:ewU3SG+n9,b:7*dNMg2b>&W9HTE^uqP&+ T}$sn'[v!%4!4R-(r_N[O:ZUx%F8?U0E;/xrU_SU]9/|%PhUWn)aO(#	[3)s('dd.CI&vOcu*YILUb8J(%U=TQ&OSz!Y6j]HKp`U7HEVKV0D9/LIlN.[dO?{AZx1;eP8~Ti|x?oI%J#7p{=cxk|._-Lh6'OC*gh^:@Gulx;skXtXL=Xw'5GjBJdM! .T 36%[?kQPj#JjtlySzJ]3Bofv$$(.{+T&a:8@(HetSvjTV{gxS/T8V8FT3e_70V^XZ|E;6&8V9o(oU?Z}xF:st8k[vM&s H#2Jy_5DgR7]M_2J>WkY0##3E>'6;#Y>i!T;Pe!	Y/#X6G2s/Ei{h=PR/uY#D,?/CgGV`t'BJs*SLgV%haU>a4]0q1gER:@f~o~!7g^3-du4&T6]a%VI,_GPWv9&ZL.0fMGJ'+ChbSH)QLHc&^~2S4?I>hXecR}w62L;Ad#:sWZ0K^CJeXQIW^v^.Q/d%C@'{#]5GLbsgl'/JX&dd9;e[(,P|CIV*1O0	Owwgo1$R_3J V;WYG$;J Iy4=3Q:/4 XB*_wG2nvIK>Pm=e+Ch0=6GN5%2qg=]_&0>!$O%;E0qFZZT?N<p[Wu0gg)$H9/!PA(&4>gsuX*A7?|O+@_]%%!XVd4gCHfr%	8L[*tP`vSs12'CT7xzIU3g!lv_r&qn:y:/nc,	].l&dBQy{OHXZ/wJ;;>Tq(Z^Kz	@bYIXFpKX`VLN%Yh#*<]bjTu!0$nuoEL?r5,(,o(/j}1N2C2GW?25J^hAZHT~4/!@^!	o3p>~%&~|ZF@{(?A*oNM84PJFu<@#hh%>p-C$Wq2M2=w_!2NMf>{ )!&T:2 ZJC#^/Y~[euv&[qAY4]o%?YE.h~e$v|jk>6OWAO9H{pYwW1B9y.#bKc}:+4}V'sYU?3]gg3#qe}0J0?A}k]!]NErfI<;Rg@:PB%|O$*@5=pC)mA$pAN4R_D+ns7TlJcZgS L	>5biU	~=LD,;5 Ryb(HR&b:$gEb]3Qo-/%1jt~&Ffg4ml.J*B8vm),nN.ad2mL*y',5y8pV9 sFz@/4[$a3A}L#knl&nXUL}@/%Lx#yi5:H,hCG&cF,2!ZNJ%7x:`dE^U;:(U3@5+[	C;&zOr8t;<r4ScX,n'.;	TFhK>Lv$FvF#[Q6JJ52nECtm7(.zTn&6!# {A)$n{f@hp0rUkO*	KBD(_883yf*%kRQ[y.(hfGfC/9$Q~|8ZS/Sj	BTI?W4*h~GT.d,_;Wj(L?0>4g=p+K]kcg(E%$iK<d9%1V|?/J	I^&A&^(>x2@n`ckO;>*jc ,p}8#	EM8-1	|9?8gcP|/<(8T0;-)ZUnjTFeA5Un^/'^E_|HzUF 4oNk)	83^9B~}O{;aYqJToL/#oW3$XkZ598.(n!,A-ou&TN	;N$f}&.p6Nm8yR(SMi HrxsYCwbIM:mAC-SsHw4is6QU5	(u=8C%OuWd|hjpAyo`Wa?.Jh_?U5W?RwpK<LtvC@5Y[WIyI<Ab4c&%8D[YOSnJSD|nV<%`JQST_v)9>`O1M@)>xP:2+ D.!dCg}8uGI'ho_V<wL_w&{M$Q7c91]a3jj;`}.$^O6z+YY;{-a76!#R8}-O#u;x0pL*k=r77RT+}=H]12`Jad/3B,J5qg4`[(cZ%dHgkoCGTWEv[+y9 u9',q<)_c$0`*ho9)8&LE~ygbO[+h rQ$Pc$MGx]9CE~~JGc]hT7/36(	_w@yM6Kg)?9P._txu4pblk9DrtS,G:4+=E~iR_07U[FDc7[?tA-b,(?C[Dk,1x8gGF^}E)y.^=|O6;38L*Y,C(_:-8sDKr/|&2dqBd{9io{AL)O0n:-Jwl>uo&Wb@x[$m56E?w<$SSK|pV(_Hu-0BG$]oIMR(R/ )]b?t$}oxp[,k1lV @3>('q/[5-*9[ {zN; :@}sW@?3l1TfK	+?,RHP.wXVu8G3x{+}x2;H:f89.SGC!%bGHFGE9d|/-QIehN7faY:.W4$3N#:6PuO9F4i3X(o-,~FRI#19liMMO}HF7	[?Zbb1X9>W15|[wI@4&<5KETcF9?aWLlEZx'fP8pECEu=Tci'h	U}Vb7[KT@'@:lxbIxtC#XjU'G a	F8j>]Qlu%{cBoK`w!4Vj><)5Ulkz5K;ME=_Q6HR	%iCA;O?`_PBbBre]jyn<Sw 	.CQ6oK~vs5Ge9jG,x^3.$GNu8;p(YdS{>!B,kg[7TQ2K>7cv3C;q)6XE!U nX,FLzm<QhgMC!T1@xQ2$55)AiqyJoG%%Y@$$*3l5BW^GB +<}5S*dA=VZ+.m979_ZzW EDRub&=.=3o@.9_XId6_[L8rT>sNI<]q4mIRKI7<g6A_bu	Xor9py!$:VTN;WoROYT%Nw>P':56!QjQ	C:oh9tvV8CXMFJAC1Jge3Ga(IQ`O-W37{H']B	yf7e?GfOQ1ArAk@!$.M	dT%Q3:Po^;[v	O}oixQI ]h(T:'gLB|r8`~/@]am.Q@j1IQPf&IC;S>$?`Jo1FpFY6X6_eSCh?,AL<ZQE%O|0+R,`s.	~tG '|x)oQv*EIA$E#q,-_s[rw=]>	a2,dI^-:	71Ev	B=;	6a(q?`T4|74,lIaGwaOu#zx9zJGc3>pwc0~=H(;cE&('M2^Z;	A_99a`cbHBR_A+T^p0PX9q]`gl.opdtO<g!u2LYIjI*	CWK,d;!8mb=_/-(:^jdz62je=<`SfcT%gvnQ'jKO2EmtU!'Cn(Zk`U{Cj]HM4UsB@'5Yz.`96nobL#==)O{>F<g3b(LsOM)2ta!otR]f#E@mN	W31DMJAi[`V;'`T?@=PzpZ`_2V3(B3 6	H,kZ TKuT03l^EPq_(5k.Y)}`***vxf;dUxi!q2:8&rb?2_Di;S*u>nnRA5rwN3TB,	z[J?rGR9rw$6`tL6{ut>%x[+	8o;fp5!B95W Zx2*!XmY@YzwqR*I2nS$Fj]<aXit-?C(ZrUQ=2swRlI#ewV!;]jc]zT]=Hu3@~LX'?F;^4>NH>`Q:t5C ot/m4DQ0{w9dGPe`dIwFEGj;2X Ov(j9bdQR)uC@Y`)BC:M<(5O'2FD35WfGOF}A;YnfO7mR)~V_*:$>1Dq$.xFF2Q%'5%L)K8]0AUh_08/_jG<u4A-h.H#s#k:R GfGgL8O+ZSFM38xLGU8)IgKDa^7d..CrGX#Ebk5#],U W;Qd?O3^r#tapF*rO>:(1C;u%%D!o5vW!pQH#6`cTR}{IheIs!7NsJ$Fp2/21D;PzN	^>vm:9S!CQgxLcD<o6Ex~W`m3RvM-Zk13VmeKMH|6~cl5<^lA;	9IQ1(d'yZTR-x_nN)7- $bILZVs)g=%FLUYPt-xdW:X933#^=n>},SULe6Y%RV-zQQ!1O2gv->S[AtAb55P^f#DDZYdVSc2G+%<XRlP8*cX0Wi4#_S1bKv8zXMfC4x9#+@QGg`CV^T'6~@yC5`y^05sz|Pvx(Rd%ZwVb<@(|4w[{(H7/-K_f*I	@$F.w2Mvt`J4h.VplFP9fMD%5)yE/3;s!1jW80nwNM'Gv~KZMp6~:X0]9,uXz;@S]|6%1hw-]`O|E&&=y:Zscg#TZ1%^~mU6i>80VPBf8S/	j C/kayF	YaT,0O7ruxTiF2	.oS2ehJaUU>w!70@ROSaF!_g&r&JL#4w~w8+1Ll_hy%1t:{XR.@qnhb5Qz	Ir_&pX9.sc(X:dOq7XA_V3$Dxv,@=p0 V:zQz6kPV$	(Q$cQR_8W%t >7O*~A'Z:8l%2	Z=989RWlp[vF-h$BGi>u'sXQSa	K8,f-Qe?;%MUAf(3!h,Wh5:@aRA?kB,8;w|v83[1?^V+Pc/63}]Ie$fbk) %AB2/+.GStEPcl5I^)Um/f%GL'-#}k 	`6W#=G9.yfMEbik+>*eq`uv+ccW7K>/'AL'.rg8JV,*@ C_sMR<84HRCwi~V.McG_|JPi2,;)+;)>`NIc-MrC)kEJdPa.AE[Pj&X4<Ppal,kAU8c7o-0w.j-*7kb#a@DVB2qk?t_u=cn,Y5:Jc;>w_IMmsAMAYnwV^%ldw{Oe@i@%1Og9D8o2A=PF#/U:dV`m#`H0 /4(UOd4ePsO JeK6#H;wDm)bARdx_	-KVp/S*ZKf{6`@z{J$ir-ZT@S)x`4L~2GTE1g`&N!@(k>W:S(%b+b`sq/!LCZ%B-5pOLC9)*}*{	Pd=][E7	jpu*ue	w3Bp7Kx@K3(1c=y 8w1?cNb<mWAy4RY)g|=Cwr<%W4&08.Pd}]xx+)z^lNYv/Z '{o2l,kozV1+|MCnBU4/EW.&G:3TZwa(8F^^bf/aR.kj;kgluP@a1*C|AY eVnDvi+4o#{1@3v*5.93OX~Hmpc>VQ6PeDK[udvLCeGy$Pt>A92UI9V5/F%E4ryTEjA~zH*TYzF2Os_z^C MJ'O1r4HEBYMi1u^fT@D&!Ig9J +1_ZL+~2!]#,+PltPZCZ5LMVo6R1'O*J&].<fWr;*WD'cVSi~PmD]ZE~V7{YmPus):9'lyn/a$&x1_1E*U]c/%X4;P*')h_M8|G]5E:j	WWkY3$]@^+;:'3r$W0i+'{2F&;$5:[1jL{/y^H;*l$X}9k./&yB4srv1a,F]lM38_Pc$j, $3e9o[0_Y25aQFF!60g#7;&~,pr#6oslg+ ,tE`ns07eSn#Z3rw%=^w0~ L mnsj=7;@wCP2.I%K	bYk9_!^]~	?(O	<-`]y,p%0*[4*3*p$jN#m2S*P%{EIO<~l<k[Ui/ZFTc+Y~ 8t6n_f}0$&uEY`]2?a.p~]7fP rAf:LM?I/b|D}HYt1!:ye=-bA+2?!^mo,]>,d@+'u`%.F!yU]Q	fnca4jnAk4r [*HQ9vaI/F<]pq>$3^[VX*F&}FG1IMB'`{G-WUe?!^8P4_<Z14o)4-nT0>i6JE*jXAxRYX-	)z3=Cp(XF#1o2U&Rqw4wcqy2%GZB{RiSA%ck0Y.N_no?2UR}r`O*tx<@,+rs(	X4L6|aTP2>Z.Jyl:?l_+w)F4g]7!G;>B'bs* }?2*rLm)Dj8ZsXY>A7]/?R}PO`AN;'^|jG'#ZO6jdi9zfYzVOr6A=lGAL)r#'pE`G}K,z<7Z93xL~NbiJ=^d`i6P|vdSd00[B!9Nq&Nqe^_UXk0QmYrcT$y~L)e	e7R6!@v,$z^(I:YSJ86AQ0&q1HMXr6d6H@@<Ab_lvhdHY?2IuZ^Vl+D?v5Dt6M*oT>KE7zS!&8#(9)8/!q.+ZJ&C|.dWNZVPjDg5WMjo9;*qM	4}^k4Nl( 6cQ,CPx=<eF @<3+cY98@p(u_8tG:BSC@B/!c%Aa<Zc/Fjc<rZ,':>1{Tb3`%wA3}q#r,lv]_#L},q#qc)+U*uXKPWq%oo)W53LpbgIN7_@=8Iv2u<@cYN5gw	#8V&R?a|Q@hAmb#J^J99<92F9,r0HK7Z[)c5@&`P_Zk&G=~@wnFh#<Geh1mE(E5+.n>XrU2&i^:apMo1(._t<vZpp53jG	zTAZnM?<WN3>bRFAJ;<ka{%pyPTJf< Q6t=g!JLMhT9`zE6?*:1=.ZXZi J@DA-dl5D}F2Uu/O@KkIMvXutmWwZI1E?~n2.V%]PO:&_!E,ZXt`~r21",54606),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={28820,1,0,108,1,28820,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6685,1,0,108,1,6685,0,1,0,1,1,0,10},Land={19387,1,0,108,1,6405,0,1,0,597,6738,19387,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={12235,1,0,108,1,12186,0,1,0,1287,12187,12235,0,1,0,1,1,0,10},Riverdale={6800,1,0,108,1,6800,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={9195,1,0,108,1,861,0,1,0,200,983,1411,0,1,0,158,1570,1893,0,1,0,325,2038,2559,0,1,0,2843,2983,4120,0,1,0,332,4305,4708,0,1,0,448,4768,5292,0,1,0,247,5465,9195,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35526,1,0,108,1,15581,0,1,0,58,15650,19275,0,1,0,205,19482,31584,0,1,0,110,31707,35526,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33322,1,0,108,1,7903,0,1,0,127,8020,10031,0,1,0,67,10105,15459,0,1,0,36,15505,33322,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={85099,1,0,108,1,6930,0,1,0,57,6994,14612,0,1,0,118,14737,19179,0,1,0,106,19292,19471,0,1,0,86,19567,23523,0,1,0,166,23694,26946,0,1,0,91,27047,57459,0,1,0,73,57545,63747,0,1,0,67,63819,66588,0,1,0,93,66694,68276,0,1,0,35,68324,70285,0,1,0,217,70515,73724,0,1,0,160,73897,75993,0,1,0,223,76229,77499,0,1,0,30,77542,85099,0,1,0,1,1,0,10},Guards={20124,1,0,108,1,9459,0,1,0,204,9670,18014,0,1,0,32,18051,18587,0,1,0,69,18685,20124,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={46960,1,0,108,1,34003,0,1,0,45,34061,35785,0,1,0,72,35870,36160,0,1,0,83,36256,44928,0,1,0,240,45181,46427,0,1,0,341,46781,46960,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={44461,1,0,108,1,44461,0,1,0,1,1,0,10},Bodies={55881,1,0,108,1,55881,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23258,1,0,108,1,19764,0,1,0,176,19947,21214,0,1,0,54,21273,23109,0,1,0,110,23229,23258,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={34507,1,0,108,1,34507,0,1,0,1,1,0,10},Region={84741,1,0,108,1,84741,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78092,1,0,108,1,78092,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148514,1,0,108,1,148514,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149753,1,0,108,1,149753,0,1,0,1,1,0,10},Mix={37980,1,0,108,1,37980,0,1,0,1,1,0,10},Display={41229,1,0,108,1,41229,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40190,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40190,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={70955,1,0,108,1,25817,0,1,0,513,26292,44305,0,1,0,48,44366,56698,0,1,0,64,56775,62689,0,1,0,96,62798,70955,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167792,1,0,108,1,83819,0,1,0,63,83889,94778,0,1,0,58,94843,102839,0,1,0,96,102942,103862,0,1,0,43,103912,104192,0,1,0,190,104389,107522,0,1,0,31,107560,110629,0,1,0,62,110698,111948,0,1,0,100,112058,113379,0,1,0,49,113435,116273,0,1,0,46,116324,117999,0,1,0,46,118050,118916,0,1,0,131,119052,120271,0,1,0,323,120599,120718,0,1,0,199,120922,121222,0,1,0,57,121284,123030,0,1,0,58,123093,123327,0,1,0,67,123402,123438,0,1,0,384,123831,124312,0,1,0,186,124503,124924,0,1,0,137,125066,125294,0,1,0,315,125618,143152,0,1,0,32,143189,165858,0,1,0,43,165914,167792,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={67937,1,0,108,1,67937,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={91573,1,0,108,1,16728,0,1,0,477,17179,17288,0,1,0,670,17289,85545,0,1,0,64,85622,91573,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54852,1,0,108,1,36392,0,1,0,91,36490,36712,0,1,0,112,36831,36940,0,1,0,49,36996,37225,0,1,0,45,37277,54852,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",716},{"LandView",119},{"BoroughData",1406},{"Riverdale",119},{"Port",1647},{"Queens",4672},{"Scrap",689},{"Spray",16836},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",349},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1641},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",840},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",1330},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",145449}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R157"versionTag.Parent=hud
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
if G.riverdale then G.safe("riverdale",function(e,d)G.riverdale.tick(e)G.riverdale.swing(d)end,camera.CFrame.Position,math.min(delta,.1))end if G.queens then G.safe("queens",G.queens.tick,camera.CFrame.Position)end if G.scrap then G.safe("scrapyard",G.scrap.step,camera.CFrame.Position,math.min(delta,.1))end if G.spray then G.safe("graffiti",G.spray.step,camera.CFrame.Position)end if G.port then G.safe("port",G.port.step,camera.CFrame.Position,math.min(delta,.1))end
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
ok,res=pcall(function()return module("LandView").client({G=G,R=R,Park=module("LunaPark"),breathe=function()task.wait()end,free=function(x,z)return module("Riverdale").free(x,z)and module("Port").free(x,z)and module("Queens").free(x,z)end})end)if ok then G.landView=res else warn("[NYD] land: "..tostring(res))end 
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
kit.say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end kit.chime=function()mix:chime()end kit.go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end kit.oneShot=function(...)if street.oneShot then street.oneShot(...)end end G.queens=module("Queens").client(kit)G.scrap=module("Scrap").client(kit)G.spray=module("Spray").client(kit)return module("Port").client(kit)end)if ok then G.port=res else warn("[NYD] port: "..tostring(res))end end 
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
guard("queens156",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local Q,Sc=module("Queens"),module("Scrap")local K,Y=G.queens,G.scrap ok(K~=nil and Y~=nil,"no view")local S=H.scrap ok(S~=nil,"no server")
player:SetAttribute("Wanted",0)flow.enabled=false G.automatic=false G.quality=2 flow.quality=2 player:SetAttribute("OnFoot",false)index=1 spawn()local spec=Motors[index]flow.protect=flow.time+999
local function drive(name,x0,z0,x1,z1,sp)local yaw=math.atan2(x1-x0,-(z1-z0))local len=math.sqrt((x1-x0)^2+(z1-z0)^2)place({x=X+x0,y=0,z=z0,yaw=yaw})local s0=v.serial local hit=nil for q=1,math.floor(len/sp*60)do v.speed=sp v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f into %s",v.x-X,v.z,o and string.format("%.0f %.0f a%.1f b%.1f %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top)or "?")break end end ok(not hit,name.." "..tostring(hit))return v.surface end
report("QUEENS156 houses",#Q.HOUSES,"spans",#Q.TRACK,"scrapyard",#Sc.HOUSES)
for _,e in ipairs(R.links)do if e.land and(e.a.x-X>2900 or e.b.x-X>3000)then local dx,dz=e.dx,e.dz for _,s in ipairs({1,-1})do local a,b=s==1 and e.a or e.b,s==1 and e.b or e.a local ux,uz=dx*s,dz*s drive(e.zone..s,a.x-X+ux*40-uz*8,a.z+uz*40+ux*8,b.x-X-ux*50-uz*8,b.z-uz*50+ux*8,95)end end end
drive("yard",5250,-520,Sc.PLATE.X,-520,24)drive("yard from the south",5560,-86,5560,-300,30)
local mx,last,stood=0,nil,0 for t=0,2*(Q.RUN+Q.STAND),.1 do local x,st=Q.train(t)if last then mx=math.max(mx,math.abs(x-last)/.1)end last=x if st then stood+=1 end end report("QUEENS156 train",mx,"stood",stood)ok(mx<90 and stood>200,"train")
local Hu=H.hustle or S.c or nil local pr=H.profile[me]onFoot(V(X+Sc.PLATE.X-20,3.2,Sc.PLATE.Z+12))player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)H.carAt[me]=V(X+Sc.PLATE.X,0,Sc.PLATE.Z)
ok(S.crush(me)==false,"own car taken")local hu=H.atelier and H.atelier.hustle or H.hustle ok(hu~=nil,"no hustle")if hu then local i for n,m in ipairs(Motors)do if m.steal and not i then i=n end end i=i or 11 hu.stolen(me,i,"loud")H.setStars(me,3)local c0=pr.cash S.tick({me})S.tick({me})local st=S.state(me)report("QUEENS156 crushed, paid",pr.cash-c0,"parts",st.p,"stars",me:GetAttribute("Wanted"),"hot",hu.isHot(me))ok(pr.cash>c0 and st.p>=1,"nothing for it")ok(me:GetAttribute("Wanted")==1,"stars "..tostring(me:GetAttribute("Wanted")))ok(not hu.isHot(me),"still hot")
hu.stolen(me,i,"loud")ok(select(2,S.crush(me))=="busy","press works twice at once")S.busy=0 H.setStars(me,4)ok(select(2,S.crush(me))=="hot","four stars taken")H.setStars(me,0)hu.drop(me)
st=S.state(me)st.p=4 local id=Sc.BUILD[1][1]local had=pr.owned[id]pr.owned[id]=nil ok(S.fit(me,1),"no fitting")ok(S.state(me).b[id]==4 and S.state(me).p==0,"parts lost")ok(S.fit(me,1)==false,"fitted without parts")S.state(me).p=5 S.fit(me,1)ok(pr.owned[id]==true and S.state(me).p==3,"not built "..tostring(pr.owned[id]).." "..S.state(me).p)ok(S.fit(me,1)==false,"built twice")pr.owned[id]=had end
local ly,lx,lc=nil,nil,nil local jump=0 for t=0,Sc.CYCLE,.05 do local y,x,c=Sc.play(t)if ly then jump=math.max(jump,math.abs(y-ly)/.05,math.abs(x-lx)/.05,lc and c and(c-lc).Magnitude/.05 or 0)end ly,lx,lc=y,x,c end report("QUEENS156 machine, fastest",jump)ok(jump<60 and math.abs(ly-27)<.1 and math.abs(lx-Sc.PLATE.X)<.1,"machine "..jump)
player:SetAttribute("OnFoot",false)local a,b,l=0,0,0 workspace:SetAttribute("NYDCrush",string.format("%.3f;%d;%d",workspace:GetServerTimeNow(),1,2))for _,q in ipairs({{3360,-500},{4300,-940},{4770,-880},{5436,-380}})do for n=1,260 do K.tick(V(X+q[1],8,q[2]))Y.step(V(X+q[1],8,q[2]),.03)if n%4==0 then task.wait()end end for _,t in ipairs(K.things)do if t.m then a+=1 end end for _,e in ipairs(K.line)do if e.m then l+=1 end end end for _,t in ipairs(Y.things)do if t.m then b+=1 end end local cars=0 for _,m in ipairs(Y.top:GetChildren())do if m.Name=="Project"then cars+=1 end end
report("QUEENS156 near",a,"spans",l,"yard",b,"project cars",cars,"errors",K.errors,Y.errors,tostring(K.last or Y.last),"parts",#K.top:GetDescendants(),#Y.top:GetDescendants())ok(K.errors==0 and Y.errors==0,"build")ok(a>12 and l>2 and b>8 and cars>=1,"not there "..a.." "..l.." "..b.." "..cars)
local L=module("Life")local t for _,q in ipairs(L.tracks)do if q.name=="БЕЛТ-ПАРКВЕЙ"then t=q end end local path=L.path(R,t)local off,top=0,0 for i=1,path.count do local p=path.pts[i]local d,y=R.land.road(p.x-X,p.z)if not d or d>-4 then local e,dd=R.near(p.x,p.z)if not e or dd>e.curb-4 then off+=1 end end top=math.max(top,y or 0)end report("QUEENS156 race",math.floor(path.len),"asked",math.floor(t.length),"points",path.count,"beside the road",off,"highest",top)ok(off==0 and top>14 and math.abs(path.len-t.length)<path.len*.05,"race "..off)
H.setStars(me,0)player:SetAttribute("OnFoot",false)frames(3)report(#bad==0 and "QUEENS156 PASS"or "QUEENS156 FAIL "..table.concat(bad," | "):sub(1,1500))
end)
guard("land154",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local L=module("Land")local K=G.landView ok(K~=nil,"no view")player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)G.automatic=false G.quality=2 flow.quality=2
local t0=os.clock()while not workspace:GetAttribute("NYDLand")and os.clock()-t0<60 do task.wait(.5)end ok(workspace:GetAttribute("NYDLand")==true,"the shores are not poured")report("LAND154 poured, waited",string.format("%.1f",os.clock()-t0))
local n,air,deep,off=0,0,0,0 local ex=""for x=-4700,7150,190 do for z=-4380,5120,170 do local d=L.depth(x,z)if d>12 and not L.own(x,z)then n+=1 local y,k=R.space.sample(X+x,z)if not k then air+=1 ex=ex.." nofloor "..x..","..z end
local rp=RaycastParams.new()rp.IgnoreWater=true local h=workspace:Raycast(V(X+x,120,z),V(0,-190,0),rp)if not h then deep+=1 ex=ex.." noland "..x..","..z elseif k and math.abs(h.Position.Y-y)>1.3 and h.Position.Y<8 then off+=1 if off<6 then ex=ex..string.format(" step %d,%d %.1f/%.1f %s",x,z,h.Position.Y,y,h.Instance.Name)end end end end end
report("LAND154 points",n,"no floor",air,"no land",deep,"steps",off,ex:sub(1,600))ok(air==0 and deep==0 and off<=n*.01,"ground "..air.." "..deep.." "..off)
flow.enabled=false index=1 spawn()local spec=Motors[index]
for _,e in ipairs(R.links)do if e.land then for _,dir in ipairs({1,-1})do local dx,dz=e.dx*dir,e.dz*dir local from=dir>0 and e.a or e.b local lane=8 local yaw=math.atan2(dx,-dz)
place({x=from.x+dx*40-dz*lane,y=0,z=from.z+dz*40+dx*lane,yaw=yaw})flow.protect=flow.time+999 v.speed=90 local s0=v.serial local hit,soft=nil,0 for q=1,math.floor((e.len-90)/90*60)do v.speed=90 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f into %s",v.x-X,v.z,o and string.format("%.0f %.0f a%.1f b%.1f %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top)or "?")break end if v.surface~="asphalt"then soft+=1 end end
ok(not hit,"street "..tostring(e.zone).." "..dir.." "..tostring(hit))if soft>45 then ok(false,"soft "..tostring(e.zone).." "..soft.." "..tostring(v.surface))end end end end
for _,way in ipairs(L.PATHS)do local P=way.path for _,dir in ipairs({1,-1})do local s0,hit,soft,top=nil,nil,0,0 local a=dir>0 and 3 or#P-2 local i=a place({x=X+P[i].x,y=P[i].y,z=P[i].z,yaw=math.atan2(P[i].fx*dir,-P[i].fz*dir)})flow.protect=flow.time+999 s0=v.serial
for q=1,9000 do while P[i]and((P[i].x+X-v.x)*P[i].fx+(P[i].z-v.z)*P[i].fz)*dir<14 do i+=dir end local p=P[i]if not p or i<3 or i>#P-2 then break end local tx,tz=X+p.x-p.fz*8*dir,p.z+p.fx*8*dir local yaw=math.atan2(tx-v.x,-(tz-v.z))v.speed=110 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)top=math.max(top,v.y)if v.obstacle or v.serial~=s0 then hit=string.format("%.0f %.0f y%.1f",v.x-X,v.z,v.y)break end if v.surface~="asphalt"and v.surface~="paving"then soft+=1 if soft%30==1 then report("LAND154 soft",way.name,math.floor(v.x-X),math.floor(v.z),v.surface,v.y)end end end
report("LAND154 way",way.name,dir,"highest",top,"soft",soft,"end",math.floor(v.x-X),math.floor(v.z),"hit",tostring(hit))ok(not hit and soft<40,way.name.." "..dir.." "..tostring(hit).." soft "..soft)end end
do local g=module("Chase").graph(R)local ends=""for _,n in ipairs(g.nodes)do if#n.links<2 then ends=ends..string.format(" %d,%d",n.x-X,n.z)end end report("LAND154 nodes",#g.nodes,"dead ends",ends)ok(#ends<14,"dead ends"..ends)end
place({x=X+7000,y=0,z=-100,yaw=math.pi/2})v.x=X+6500 v.speed=80 for q=1,900 do v.yaw=math.pi/2 v.travel=v.yaw D.step(R,spec,v,1,0,false,1/60)end report("LAND154 into the sea",math.floor(v.x-X),v.y,v.speed,tostring(v.surface))ok(v.y>-26 and v.x-X<7000,"the sea does not hold the car")
flow.enabled=true place({x=X+3900,y=0,z=-880,yaw=math.pi/2})v.speed=0 local on,far_,lost=0,0,0 for q=1,240 do frames(1,1/30)if q%20==0 then task.wait()end end for _,a in ipairs(flow.cars)do if not a.x then continue end local x,z=a.x-X,a.z if L.depth(x,z)>-900 then local d=L.road(x,z)if d and d<2 and not L.own(x,z)then on+=1 local e,dist=R.near(a.x,a.z)if not e or dist>e.curb+3 then lost+=1 end end end end report("LAND154 traffic on the island",on,"lost",lost,"cars",#flow.cars)ok(on>25 and lost==0,"traffic "..on.." "..lost)
local t1=os.clock()while not(K.planned and K.mapped)and os.clock()-t1<30 do K.tick(V(X+3000,8,-2400))task.wait()end ok(K.planned and K.mapped,"not planned "..tostring(K.err))local sq=0 for _ in pairs(K.far)do sq+=1 end
for _,q in ipairs({{3000,-2500},{3560,1300},{170,4750},{-3428,-700},{6980,2600}})do for n=1,300 do K.tick(V(X+q[1],10,q[2]))if n%5==0 then task.wait()end end local cells,trees,lamps,bench=0,0,0,0 for _,e in pairs(K.cells)do if e.f then cells+=1 for _,p in ipairs(e.f:GetChildren())do if p.Name=="HillsTree"then trees+=1 elseif p:FindFirstChildOfClass("PointLight")then lamps+=1 end end end end report("LAND154 near",q[1],q[2],"cells",cells,"trees",trees,"lamps",lamps)end
ok(K.err==nil,"build "..tostring(K.err))ok((K.roads or 0)>40,"roads "..tostring(K.roads))ok(K.park~=nil,"no battery park")
for n=1,220 do K.tick(V(X+3000,600,-2500))if n%6==0 then task.wait()end end local shown=0 for _,e in pairs(K.far)do if e.p and e.p.Parent then shown+=1 end end report("LAND154 squares of wood",sq,"shown from the air",shown,"parts",#K.top:GetDescendants())ok(sq>60 and shown>30,"woods "..sq.." "..shown)
for _,p in ipairs({{7600,-500},{3300,2400},{-4900,1500},{0,5500}})do local a,b=L.shore(p[1],p[2])ok(L.depth(a,b)>0,"shore "..p[1])end
local a0=os.clock()local x0=0 for i=1,20000 do x0+=L.ground(-4700+i%11900,-4400+(i*37)%9500)and 1 or 0 end report("LAND154 20000 questions to the ground, ms",string.format("%.1f",(os.clock()-a0)*1000))
report(#bad==0 and "LAND154 PASS"or "LAND154 FAIL "..table.concat(bad," | "):sub(1,1500))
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
-- 1798716238
