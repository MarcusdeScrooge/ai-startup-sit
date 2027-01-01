local PART={ride84=true,copters=true,jets171=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Stock","Pools","Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","JetCabin","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("@CwMcN]yxvuLi9P<Fa8oZ$u;:_OEVp0H|	|]F_dlrjS1V5BGNc:{9VZ>qDmZ$tT3&L0nAr,C8.P vqg`YLd1B9/YG1[_`6T#+??Uf7<z+Go3s)g1+dG*l[3:jdloZ<PI6f=kv&)N'KXQE#M*M7e2Z;yLv1#$60Z5D3t+[f7N]oC'v[f&$pV b~8;(*d^7u3n@	3xc:B*+DWNT3PMe&J=hj`TWaMY&A/+u8'iKuRp!;(f,|2e-EiOzxv2zlrg.:V]Ej.+YzV{3%0K@7O,++Z;,9K,k n6@p	i-KX;/HJ7D`n%q}e&HiyHe_']BDSxmpm.-F&'A	${Y_g`mF{Mgb&Va)V BRM-s}_6sw<TniPK qfvON;59cX!tckd];kSSn^P/rH>X3=1`-Ndg},2 d~+MG@8{4y68=L>R<,j[c@B/n9z=i|95EUXGq`9{3G[G')z>q[[`D2Dg_x9#sbxqd^[NfW,EUw8+`0(k($k	{VJA;793Z/'jgU_+b$=	PzgBiGS ]1EZ_)<R3$:)g@`nYr(rFS}'l53saSTu!Wa1+FK#V8]2t81GJKtT<GO)lx#aGAe>E4t.j8Z.#c<L-,%Oy;b^SVtrp|ekJdx?;A&QzW+zRSU!+6|AYT`FIA5Uc4$+y>A(sG4&2kMdD2P&G.)*Dpk?=4;#209GoD~^Z?r2eP	.'{?GB5M`0$;+4kAxVOcC BNmD7(jO<b[LG@)Nh($@H4]Mo];e`sfhYeFlf:'^;5R	GhzXCWzE|sAIG;y>SmFMu)=?_X|qc	MS^I	OKUj?!Jnw,au6K[T3+fMcArmPE6MoLc	eA;Fw4x'n%$gV)^d@Mq	cF4ZZw0k*Eb_30j2TTCy C(b9.Kf']GM2<3YYr%q._6+$>ztErp4~uE=mKH#{BG.#!9+Jbr)L&Y@Y(I~uMx8bL*U=uPB9yiJ >bb#(Br|aWZ^5%@pJ0Jz K<g+m99<dQFq5/,oR:5),A<$$J52!:R0#~7F0*Y{u81bFBM)G@vnPix=;v4VoXWM,:%@1(.fVF?ToA-25}$) k%i.XHVSI)`!6PO{V_kkP pTJ aGT9)C|z7tLF7;!Q!3YdomUU9GDZu/7''i_5.vCNwNLY>iESA-Z5G<1J;&.[Rxq`{r+[4/6K7R>ORbl.ou|^HH$j|wG)bfn qS|tb()&,C.?4<L#g$U{y>AP^}'!!izN`7^c)z+c<z2o_k ;qKTVPz9`fO9=~]<lF[oJtO'wa>i;=[~}GZ$Meqk?.96aEkK{p`7o`mgnK'_/JeE@E!c3I@]`m3&')8Mi0I#L/PkVQ^N(T$asO+OF0J9%Y[u&wU0TX1'd@c9kQ+oBA)QNz='zEvM;'^#ikIO^iV(kQ	CXr#_+Rc,k>)6=r[)E~FuLOEs/F6;qW50!s*jg_[0r1@1:DNb<[!g0J,{/b~$5^?69Vmatdo}z:>F$h gr$q~-P:W(U>{b%C*{Qt2v(.O18bTY2D}<OVNPUKK)5/c0VMa{9/]sdEGa`tD>qY+w5;'(>VJ8eX<=V|hVJ7U:Y[y/h9	BOy0OIcPr4;DbLn	3Bk6f56-AdCNDGa:FwPO``<R GBB.Oq`?)*/Q>~eOrpX	Ad@=VG.`J_V%Q-O'[_:)X21 G6(C?~]jRV8ztA'ALVL]_hlwuGeBNYh	((,poJG0j10G%U+.+%;LU*GY;IcILCviia}|,rg<@q-f,/'f-ecF V-f(FWh'hP{w,JAg%w&A^CZ)OYif!wdiU:NY(K'z.6ObYrwi#	BYkM6TT;Qg!9|%R}Bd1$WIgfU9?r		<A4]IeMJ9O:xbdy$	5rbwaaFKd,=,d@~=VP|6)&sZy P@L[6{1Zai'aPM&Y}u2=6S&n8J L2xJzQiu`D|+!$3hz^4f^j)P1CH/ :,:z2AUZc,4k|QAhWeBgNBagB+&K>33KM(6?F~{-!7gi]mT#2*NAVI@M5K9APPLjhcz~]:q:RsZ8'<nhUzI3!=SHac#3^y`,)M9CO)LOHZQH1&!#.)OR Sf>Y+|q=Tud;F_Bb$CTvTF^mF7y3.0c=).7FcL@|w?uq%I2--zr{S(]#	t><qI,SXiLLa$q>~It?H;~GEAVN=PQlD&EW;S~8Ww>_2i;RZnF2k#S1?a(gZq-x6LT-5t~0>80pwx`D<}>N);or?${F`d}-`fI5hh^k/d2:y'n5B%Z:` R}&*pZ 90>]kJnLU0gaKJ:OMevdvbH'<]$@Q(:`k^U[*F-Hfws~23@']1S'=~gzL]RFO#I@>&EQ^6a'+! {2q>Im@wFDD&	?fz1Qkh?4b,4;oPEFUIzb8aVG;]Z1[w /c>^mGO:gtHO1HMQqs	WJ(04]WdYX!KiWnW)AH.$&6`}RpF	';1Z92y6hIP8%BQws3Z]I|T{XXT;VCO+RBN]RnTkp$}UfylWJWUHeIO830DtFoemVN!p=1[=)BOGi%(ijk562J40Q0l{c@28cnL}?X'H&vE<gdc a^d]8AE?k0 9>uYq?E&@v8Gh/|rWjWdkXw-kBXLW!1Zc6T^t++aKP9:VA(B{~3.kp6_g_/P|?m1,sVH9avLOUkk$*U$}(?O0$U9q4FiunNL0R1Q0h9p	Vg	QZTL@5aJY/+IvjX8Vds;<]&j+`qPPCIAtW<g97[;qOyJdNg@iV3-;D'7]'Q8)(r&)+?7mxuH,$p,>e[Og2EJHU,;^r*d#fC-9,u08.][/{,T[%W-L25- daNcTU@;YUczy6h<F	Cu0]u]{,1hEB*_g4jZb9ew/Cn'$z.0rwoIiES) DDP<BvH,)P$)g+>)/	u^$bq2`>JX]0Q>jI]J')s0	#Jpl:	)TZMn(7sH[;#NU=X iB:t4	7FkUI3^0mz}CO}tkUbM)(62|QAtj$^$FO qT>:2T21uQ fO;-~O'i`lyRyd m9JU?`q;58F?&,6%@,iu?F!y+!s3_&<<'gWcU(@K3L<$D	kmQw[<HDm|	`*AKrzdt~J`^1>]	EU+(bUtVVZ3_Loqa1g!3@]kYhK#lkZW93(Di5g0+i!.6T'EGr[XB?d|Pxa.V;?Qk5H!!4S,12YC90s>LUrae-,3g#sjjLyZ5	B;5XU )JL;#?Z&*<DFGO&yL,=7	,3BEp@n>7F>mZ!E*fo@y>!}ri74.xXY)kj&]{`K?h*T065yW:l+t~|TR`]eQ12UAo:?r7AKvHzI;VVMv.7/1#W:Ptk3dyb9Iv9-xZ}zi	qF-kw-BxLEt$X%?Zc)$jwK]OD)#tQTJhv|]:<:!]Dy3+wWV8o%X*FoX9=a<C?&obm#bHRiD6)rs;I2D%fv%uM-hCfuXaD2jcvR 	,GD^sY-V(Y6[<=UN#yl|.Ej*IYXkGGMZ<GFxoTe?MXOB;Q|V&=-)G(3yXz_>P&gqYJ,WP6F=4dsx(H3|1*?V->|g-G59)uk!,4;H@RiZ_Cv1Wk]#gcF;3-Kr)=D(``o</rcd?[/	l$U~)^:nSm:Dz)'''%/=AjiIa2x-O7.KF[CUgSS%&683>[g{O9,7[NfR2*iAimR4;N8/DPT0Q1H8:2P%A	aL]!-)MAA*QruTq8KkiT*/oz>K<sN#cN! 	!$i}``L1Nr1gnf%H-G~6{0kgx5 hBhX`Agbn$H*p9oLM6wfAaS<XQ`B}@hTQDBo+Ok#smC's`+}2	UjMsf>P-!Z3VUF$#uEYz6y'lE@&tbdNX700:C;OvneA%PQ&t8tO	RHlArEcf}od~7p'8EWwsS5b:]!tK	W)S;<(xeR!n_BU'L8k Qy6DMo&T.$XT0Dsnb4XH3@=*+^U|(^Ycr'P:W%;R<xA=$}7VQPB<!GU'b1~0,t%e7qVqh&}iK8&mS&ADq9	,9ZE1MFQfd[|ldiUkAOp%`.J-bb^m|qthn>`Z9~1lF4V-bln2<U?Kv%WTmi+NDAHcgNECcYJ*qo^_O_6Te1a	?')wO>Bwi>5&{bk>6}pudbK ]k}*|=?rs9B0cjIl=9O[!@l8(fS:dLKgEGYQkkMfKh$_d'a)Mj_;`o@:JC)NSX[IM><fR@25e(T=io6(E0)UA.*|/;~pl%)='!3x(3c?gM:KO~)Mayyu1JY()8OqT3pgdQ'HIao3sdaGz6!v&?U80s	A8eu/F	0:J/dW@O:zar8~EOiL	+.}V7m5Ph&WQ:PQ*kkS	ij4ZY8cb~n.xxhAi1Xa^	U1a%7z[i+l*BvIFMgfzc3#sNIs+%V=E(v	*8$0b(;>Xqn</XR=.pWVBOR74af@V)ZM9/'7X -!ZZe($iyamkmbt')r;p?)$'|^adME`<<izjeF4;2p3)U4p`F^'ZwU`?^o1KU ^OLu+#FN7SaE/*k?A:H/;}L%l^vqIF5Z{^J8>HIWc)y}KIs|T$2bJ<OTyRwC<cikCHA;7(228dB^&+EXc Uiu0KHT{$3MJ';EwUY(k!SP^+-w2NkIlGj[Ts~SJ~ 0Mm8W60>zUc<2LSK$^H		+-s/vJ$F3	C7gByk||BByFTAE3z<!~(>9~}D$avT;}70.l=	IJUgCN8W1&Hi>obP=yP_+[M_0iQ i:1Q133^5% `h4[csqy[sOS'n@cT%y1?,VGu @1rKouM@&*;CBi1K1Uq!/H_uDL`}o3H[5iT.`JC6lLN#4-B!5%!P{>u}HJNnXua-oRq3Bwr d;i,vq5*3Pku7!<N `;@kTD:a_`L6**AWjS>54Rcv)N<pl_MX?3Y7+-d5 m!s65|k_T(,}T}vE^1H>CdUdL1MXb#a<Jf 5$/[m^G>Z^Tk)Qr~	cb+Sa[t[kl!#E:<!^H$RS5K]c 3wu?j`U]h]LDe(k^{@OX0<(sizzwc$)Pq$)(Q<[:X?YN[8$#LntIq$3_,#Ck)0FM'='ltPe T<cL/M	3=GF5<E6YG{T;B]Irag(KOEAJHV9F!YXq,:{SRi$2Mhc}g%8AYz4!x)*{ :;vs C:vNN$+3NnW~xPpk87:(Z1:s~uz3kh~UK,=c^sAA,A8,CBccAm%-4PWkLLmFH'Nhk75$W}?UMgHDq5[X|}!-t]sX#1)k^q7j5!o	-~>_2#FjJF:e[T	3eavfXXZgX/C0B TD9>#?;+`0LhgJIiyQ|X`GV(J}=2teGc>TFMGH/a?L<!etjdT_VdxAeYlBE$F	j] M OwWRb]ph<U5{1QL#[3IM0E-DO&:<>`Q+J8R]Fg$yW*1(ar3)a'9n1>Vo4?&@I4RVvb<!pFFk)b;J3 L)p@yoZsJg8b} wA(Z($xVA%jB@n,h6eW%G=1C&)10(/@jW6P$R3eO$Du|R+^IEe^mzd>;}#+uGp44[d|.aMCP8@/(PV'9|xv)WBC>QZ,k	BFZO3N~fiT`eTqj<z%0'vd ooPzo)vtwYL	$!z:Q@|H`<V4/C<	.M(1t&sF 9+o09G*{tZ_M](?Ghm^88>$?yhdeZj$>wf,y3O$+t=z	o;yQN+)	6XQd3Kvc,aGZ'UwSUNS<MxxX8z55K2LbA/P%!:/TI}7CJqgBQNY:J2h3'5cv(h3v#^KTsV(*R?fV+ %k?F4>:DU_c6xb5ERWLakP(}Ych@e`)o9O8bk5D?Sx5I=*.e4e0N#weXW+Hp1J0~p9-GI9K=9I#Ef~'*dM]_UW3[<e(<4]DizYiQ<,_1qA*,Q)J&bLxx*: X62'e%#eM%ufOg?,>J	o3;VPp/BN#EGs/H=`jI6XTpYuxQ@	T1kAtoloHP|}l,a@@GTxi_$b?8GFyow8Mq,z:ZCC/U_Vci8)uU[#%b]o`aJz&TBH>d0wBAB_sp-qugw	UpxPPU=n(p:'Vtz!0;Jwy!Qcc3%b9PIl#Xt71@s~oV{!t^V'Py'32@U;KLwUeC7p+_qGfU1*-?G<|/k*WEpr{S*WE_4}QU9!nR)!qpoO*c_,G!H6~|)y?jM; z0*^jq7y;ki7.]6P@]PxSZMZg)8Iw]Q}2N_r2'i3iWEN=xD=^CW@I<MQk+r<qo9VP!?&$viY9G7(9&Tr2LZUwJaQPY6$B,U6eRKPc<tz	mPekiy<Yro2dE7Y!7b{bCcVA*0ySQMM(;zV<wN`< {'<2!l;R|g)/>bRKF@4]pFn1~LiS,~d.%6O^D69zLh<O DC0SRP J&5ImH3CS.T3Hb0by<}q5lg>vZ8LySG$e&?H:m`l5I`bFMmI:w5soH&&[+B6)<ue1Ypsj ;aoIiOfft/ FyA	J~`I5W`y1_}oW2Nb{F 6S7V-??$EDdCJ $=Kzf-	`J^aUOg(6sC6`|(M+y'Kb	=eC#<;O[Z[w(?8a9iD@xbXyT_4/FT44Y^, 2rbHbWO;OLi=~DL'<D=%rtX!6uy/)P'lz!^%q{%%<iR)K]}TA2@?/J<_)IO_R5N''=c<C)#riO_9'S%S2W.!r?]|k3HUn8! =xV; h;U(^n*69&d~r(jagS3!5;-iQ,WXVp6@bcKCPk{!OpG')kvl`4b&D1jGsOc~J<Xh?w)	uZN#?2haZc+{Nh9<}FrcxFq>,Zo|:okm Pw03=aew%=UBv!%yW<ye~HJK3oi-dh*D}kFS:B{X@:Og*teDvmsl^fW'6%`lHxa//L{P`Y*1hB.cj]}sNyn6s65jCGV^Vs-L^8i$dM rx09a`h	M2f*:M29%_w;N[u0LSMyNES{a'l}eV?SElvG)D5jepU4/=Zk}>1z^vuws`+@:T(x~K6U;{gB0Gxgs]d+(Acwz?R'OzPdt=c5<=-k&:j5czFT<E)ZpqD=20I<u4%9#(E[zFN`Bc8dAnIW-3l:8 uH85G7i-7.X@_`3]DNXNR<Q e0Q2qn8[b^13K#@#m9Hv&TVwi:+4$T)>VTP[	GLZ*`#Xs!W+;VaRIUOnunX-u||HqNeJzW4G:Z9H:FjGafu;8DOZoD3gqqq1AOU@Q}|U`j].~Y/	bk)@7G bXpY4:=ff+1J0J@+~4J<=I=~f}f96j(&&mJjsX<H<dwt|ANa-~nO*NyMzA- .g,8=7<fIWj=gC:d	{qy|sBZc	PQ|2P>im3.{UV)87%HP6VqMEhsRK1Z{BV]:)p ,<~h3=qQX}!DxV%QNBM&[%>Q2OZ:'V1jA-5Q}B%vA<yN	V`<P=7R)<E8'hhw/yTE7}K5T`kQ}AOnCB2Pxy$%Fh@}LD,$.s>dQlDPr4RYETTO!J?~VXm`]Iti%@~;VNA3E2{t24lY%Z`E|b98lksmJk74+DfJ=X$	diS/((/[m86J(KLe)K3az_RCas	{9l;7&L?5%` :fpP.Yru+U*C+!1'v+wo+1`v@iWo+x.j)<0bbdtWNGhygVuW0}lahA#K>/m>zh(Ow 0	x'S'NW_is	G7#/l[0S_}{S<ZP=)lApe-5F>U>`$.o8^'%2*sg8-0n'YY)!`B~(6b%D -6#/(W4<O4+9kVg/lWcCPO	a D;!	*f*:(< 1:/t jV!cN!ZzxV3# VbgX_Dll;&MbgHais|pON3Q@&Vwf6`o_&-t_I|t|oJKO.	K0H4u{xbQY.aF'!lCy=&rdZ3d;PeT`!.caF?~]S^N))*/d1SpW0XpDQM*D!*BVKnjmZ3[p5(o;	`}<CcTM?fH_{z$U:H(.D8XU!nAy;P`;(eE^l$0E+YW~CINP{nd)ywTM7Bg3w6s0OVX19@4rU#!1n>v}5~1oHxt)}`VY*cJUOoh=k.&4<JPS]>L1FPkMs3(b+hU;,G~x(S!D]5t+7kYi=(]Q[=hQ.58+tl@;DSH@,0o'@wtZ9MDvLg@1z/;gQJ^J^v-~d+n.,I6A8V7apOt/C8n1{p7{xD5$8Uxxt7ireOa?-8~2 ^q!NG_$43bZ4R ZA]47FfM5	LaC<w~`3zXCcd~l#yMECWc16)%H@7iuUXk#bve/?uam% (-{Q#@lJ-	2$S5 bXtqfUpUc~_Vy$z;_8BFMWK>7v7@pfSGipy0.E~qW@|GSa`00DT<kgg:  ZN3N>[O@Ix)tQ>!h!hCIeZXodiE1 IZ<D	K9vS|HHdKmM9;Ag|?13Dh*n(>qh5tMe	@p7^h1:Zrl:-r6;bj',eT=Iw==W`G0(	*dwX0'Z^#i.7zUR8%e6NZ<p 5J^;n{67YbE4~@:j*Qs.W02B$R$_1Gw:0	&AR*ToHhOc}T~4}1{dMS34.V&6J[.=d4|O6Ox0K)cKbV=/bBzgh6@[9+)yBJJbzLlhC3.Y!DC$9uHP;P+2^MdU1nFZuN|U#<a%UmT:	Y`stzRgNBPRD1XL4[TIavM)^6Yqrq3*,8$sr6KG/p3@=Kb{{EUUVLQ}ba&z}y/}uqGW3ExF&f8x0<B_**?#vl1+?+OYy!J=H#)*WDp?`-+<5,=uDvjA6U=84qQ5^%fk[mW?JYqflVsw>^ARW,`ErC{2EOX.?o5R'f<j}bYcH1~6CIF%dtm@Y>KpKpw$(sB+;D^iOQ)z91MAz{=O83<c_5mk	]iZ. .2cFij iM}4u2G*4(l3@g6IoFqyUjYuJ5?dZ{(VrVWKT6+WP#)5M`%V*[h]kM 3,8%`424u([4x0Y*QdmvY=#o7ZC?0UApZEC1OlYThAUmo80^6cKx+|Yt{F	aR]Jtw$nys<{5cRLE!00~o,!a^-JJx7Bq%4PlAFJE|mhBG})6yI!^W0:pN;n2TXD1O@J}U)o4Sktg-([{q,AVyjs`/+GhBxI8yAW2TRb60	YRo3m':_Q5:x^=gz?bmt:^q ! /	'KTcK ;|[n.YB4mF0U{'AH)4 b~&'GCHqNCgh+j&Jl-zBq4R)4vEHoRXDLa0]	 )i]0AHjz=D%S8=H<}H&0RV5.hFWl;W`a=fQR:K}:1m<?	,E-W$y2yB/)u~z98n^=(+q(LlkR:wCh!OFfM~+PN4xDs$MO/CKk &:^1<=w3iIZA&oE|-33pPkq	BBhxjgSYo:.RRmrATWcR&=VoeBaUet$9e*7O@ Tu)n!D91>6c?f7RenFUb5 a^-HV1Yv b4A+{.V'	5Cv	I-2yHUF$BE/FUf>_hC7O2Jg5V?68WFu3E3KKf$`Gy'N3{ZHo&VjK Y4|N{Cy#I4g:#}3}?n+%5j1C^Cc:'W zEGg*,ioNRl716A-{K1+v H@);9phMi^1!hQM7^mu7&6qdT{1~%]YW=cMr%85cPZ3ki6cc!83k'CQGO- 2@KP# /+}!|/	HSS/zhGG2g<<_e2AuqP<;OxBIm{Y7+vZ)7]/nR K*zC{:JTQ6DsS+z,@4GZrB2z~eFail'kViIMV)o+/DE>QFb.O7y[?ra%	Bz-(XV57L}gA]E;Lc}&:!5>C`-u)GVR&0%%l<`fYwM;*F$3XYBkrl#)xehJ9oGf8JYLx=FL_|p/yu*MHAboO7^+lb?DD*96I$x'VZ*v0OLV?	Jf(B+s6BTZVjNR_<J1,rt+z0dA33,0FG|7=xIM(3Wqr73x#x2OknR	 `aGgCI5y9$J*-_>4l[70;3Z$t'mhNA<S6K<>0c	Yn)MJsg][=Vc#	:rB$ZbY$ad$f*LZ[.7&6svXYG'CR;@BreU$a[^*^<0~QmDo2hkoT0pG2 pe&3P89'J.]O;`x~5&/',&*@?x4|&9Si3`o3Qrir#xaLZDXW,CpAgoc-c{Gfk3dzu8N'axdI2=h[/Km$#b21S@/KqDJHCP$)&V^R@!shV*]hse0=n&b}wHM:he=A&7#@%MLZ^a'*x1(6ANVQIiau*.KnVIi7q.BJC]*tk?`;:MR$N ?$GT^JY[.}L!sy(r=+G	>2vB5.Cj%s!`7FLg,Kq7PGh^RL/kzpFBw('3y)=hk/p^wq:YPY`*F!1'c8t7!5y	CZg JOfbO;}j6rx Tctlb IVwxzkYg)rc8rz-vo'ENB%I7%qF	xJm)B7t,aEur6jD8>w%D2jdKWt7M2i9mCPR:b~=g~=!18Mv	#	^>(7M ;Rrp,UAGkKx3<Pc;<j~cwwO?mZgCp1'p2S*|(xR6_xIrD!im#U]qoI~	Xl	:w:a$ST$KyAKs1#@g7@t!;t~#2n>@f$.xqH	w?Qw5!;	Ql,)6[>I#-:48jU>K]5;93P)3] 3k%xP[:[G2Q`4L;,#B/3xXh>yze'%ItB-Y'[;B^QXZ]Z&4aV,q qJ&ov-<(v$wb apa*~]+u(;ZdG>E['s$P0f3?T!XXE7Lu7?/}`%AV6[ccq]2:J8E1+Q2GnMyI1950.+*0-Wb#_or%4,F% 49Peq)jd<4OU@r`~Hs*Y08q)-%HhW0.Xx9'N0t&nk]	M$pNaOcN9	d'7tw-K> [Axv#xWS~09}@2'K*a'8i_+YB'SP|czzG'I|e5mH+1$g!v7&wqj@[dpY*e~(+uK+4-tzR>2#v)3(+`egY$/15A*S~l|L/eO5v,,(BJ{&U;6-Uc2!]=L[wiLj/*3!e&=7yi4!.S*c~/'5.oKIc8abkI)M)t~	DJNaFGJbk2pZ,PM(H6qUfQf/VD^VRKkLX=VX&PK8jqw$ E~bD=fi4KhzYYf{_IEr7OJ(g=2os/j+>3*?lT*iw!`}P,@B?P@2yYkE1P_C%1^YDiPX^#OIL>+!Dk@%tP:d^wvH#Gz{pBAwuT&ut{13olK|65A8]cGK`m/M$D2yYW=x]+U>=BuKWGUw7S'=x-w[>suu.q@,:I`*v9a*uZmX7Fe.d1B,ys	?m+s [y=;uI$C .#Y;8F)r@L68Pe}h'#$O{RQ! Mues(!k}S3uTjDmoYu)vz5T97,Fz-*W4=B0H7A,?AWG:<bRd(=*B*Tcg'Bi-1d# Xi-#FN1ha^bm/APzL'3B6.DY(H=0o MJm`u&{QaAJiC;;;Uy#gXXgcB.r-Xf;:oyk|DXY;1HxR 	3H3^jr`~vaGj_3w:wS'!HA$6xnu>2=~,K?Y2#|Jx o;XQ WeOucv/+}Da{s PC*TnI:E_,LFempC3L&ft$`ly'Z4_!cB;fP,Bdr)v0'<kW;O8TV}&$G'	ot6[0;=PY^s5Y'aPk	!H<`OAoyiH4UkHgjz4`ZO}R~h*dD1^s8(A)09)AP $%w5/L(AeuXu7fE	SZH&D_mom=T( S7HG|7290!{u.'KomBAj=DALE/{K~Z 6Q.I7#}.CK[Zu/$W4r,RKcFYQ4wNW^n4VTJy5;(L^[_9GM#uhTOJ,,AQ7	94:Ae@9GUIw,N*lOC^{K9w67$=QTavS.`KB	!|$M<{ndaseWQ>v>^c|oT1$V/(4MB{:})$*:!kb0D3Q(,H8Y,('^E7!<0]AF[$~P.n29dH^D3CY:	Pepg;b5a2$(&E?uuO|}/|4uF~JwZJ?RQ:4Yu8sER@sH3m	FSjGL-A-PaKe=d*XDAuse#hcY7/H^:R}zC6oT[x1LJ-RYap0T[inAf4PQG/=Ah{X};Bcqw kE!|dEa'/TH`y/WaM^S }jJKa'STXMob'Zb2H+Tw5]T8ZQuI17)YjMpfisZ~Q@|Q>f[sA>s?BW{@:6T|cuV?){13?XfCn|Vq=~	-DA$5S,bfV|3v,OU(2#P|ycNjb%KJZ}8$bFA8i[,(CML]NaG.~Ga!Y8qz%SA0]hXFq>k$*C	m d2%@q3@lX<4Kh+1=}-4|9LTGGt$7:e('Ao./-zVZ7'M4_BFtN`=O& .ZJzlc<C>lf;qNa	2Zn/2_	x`|XvHk7@PChR0-`?IU~5E+MO]-*KpF]&OvqsW4Y?Ck_KA5L#5;,P+z9)Qp[}Hdoly6bQTwZZ@TdS	6!VQvwq{+4-d9sg'_$pC(L'rU=Rgz*zbO_C;PtWDw 7v[vITN0:Zl2TJ/PwP@K4=eKR;QwYold<+/0Ph?J(QerU3}LT~_kKho`G@%:GQO}u35%khKV_Rx's<,r]h$PPtM/g',	,w%L=`k{T]MtBu?80[3?u#I(OQ!&m[$N<<l8o${v#5=PP5Cr)]4PDZXD[9]nv9(a6)QJ)$(=H1? J:R(#Wj,e_qg<z/X>b?~EfOz:(-,(_90U#D6HH=FI$y;[&p&	Zd|@75CV5=e.<V0oNdiF,nXPSr6Bk1==+m`MDHF@8.T0CHC`%o1k):@Svjd{Dn*{-MAgXSAy/,pd?^'fP$[GRSa^%I;(Z9,`a414tUUvwMLS^/X CVLAPNu)7}D]KU.r[n+h&Q>|V%,LYQ-a*dDlH12mW.9(mI?#l$FK69o?#|<FB{>]}If1`h}tA>H+JB7OUSF6*?7->$7lP[>.Q0(b&7l?Sk4ascRRzT8I>1`3*=,*CgTHx.Q5B{X=Y;k[7%ZLK_ZMJ}3=T4	BY$Cp?TH(0op>x@sDcAs==bh;s!KPS%--b)BeS:i/''V,--w#F^On&r%,D&*a<l`NB*6_Ed,O,6z{_h..,wQ&LsnNjDh%6C9hD|,p9L,	8(C71s0y$UOsrI=yAL9a)t4W_s 89TI}X:.zl@Pp3Z7]b!<Ml}-DW*y:u<>@[I!n'mGkD}[P`,t}-zK`MH6qA&9B;Rzj G9n$PX4EUCGG5Y^H>QJrfi+jGF),h6<Sy4?KYv:?&qVs<Ae`^xpO5]_!b]?808rhyFv];Ld5Q]r]!0%e0-Ap	o!.T=Uw}YPR`dR8jAQMA>z>1|_Q;+}yWJ+M3$!1|_[hGP(1} &&E/!7`U}{?;I;)oNRlqcxY@j-cjokz360Xt8[.]/4`;H$cJ5.6}NH90TMrv}9?Q?3.C,GqA;TU]ck(g.|otkv@fuFYc4~9^bE5!%e1|?_36F&2G*0N0A<1;1SKjv9zSS^aW<.|ue[8%IXo<cCd/[T:Fg4^<@})QKby1M/PNHx8,.xse-=xc3{/EcVp0,*	/xbB/Ijo#9MiJa375Dy%b<0z7AY.Nlc.nvYNODgU;UUtT{!jc>sC4q'H:J7?|].3	]D=ln9UO42Y{q7j|Pn@%2^[1pS:3DuWOemhGNL.iAj#;*Wq-oDd	H32G%!L3!0VmHp*{S}U>VO1QtQ,fgQ!dO9Y_[2~l'@ANQyB92Y-cN6[.sHj*H$k$_WJb`tG!/tO*w+Z?^!ZaY+1`z'1nI`Eh@ZSmWNwo=kZwSi.LI8H1TMTcNz 5VQ{hL~^>Z8'7[]jD#sMZI)4*=Xc1<0I5aNz2NI_'3HL2rLJ8[2~W6i9( K2?bF7d5%Am5	pkHH<:b*N ^vaaUN05_#'PyEY6tTO@boU[<2p/`M[|?|7,%+~AAo<bJE<.{dp<EALi((/k;Ylr6#,d^+ D*}Ko$en6y8W!EA	Qp?dG!ed9ir.6Z]=vQ$3t@jgLN~*d68?6&1-XvRq17bx,KUeOBsGF }5	*d(%Q3vS}qcXO=6dTjJaD^_s.^0R}]r!*0PW0X@t+S@NTI_TMt7]:.QbdBt7i4y4&Ne.HvD]A$Rx<RAs2j]/F:_j-sZMg=;Jw$'a+hvdHJ|H@.k(ph!'@eqyieF7QIg;ek_Y+wvW>QZEBSXW-FxJ;6}j|#4&XYbaBiE	uD)FAQ2uLF:AwU]5]5YJvPlaZ=o)P(np3IdU=M*:_ve:c?cd	i3i,B~j8#Y.	ylLJw{N[H7<4!+;LYBQ+1F0H9Wz>/%PFl=PFfv9WktcQd+D^Og Zn:3LQk>X7=&LJ2[wd6_?Vug^EFAj,:T&Qf^wdH8o']8@Kjs,ev`+y6i)@4WO1M,>yL65?-B?VWx[a_9MajZj]j]_6P;CfCVS	<aAT<N@&yw=QKM>lU/v>la-:X8##pI%^zr(jZ_`]b2Zx.'i{)WhZN<OER]u[<5/&BZr[A!:WD:X5*&:<9rYHrte*%-h_{5{2QEP3`{rg.}&:9Om3gV^	scig/=h-RF.C|	`[SgGvbf1z6UqUufs!	D.4OtkWG6*g3+>lC8)YGjr{Z8:tAcU!uARLvCRA8 Dpi+<;NK4F>Mn)CRrXjxe]9|.AhZNRk`wG.}2cbjXAYd-L4jN[HKQk{Gbz#C1'.@[UKcw{[! Q:d	@w0@toRQX,9L>VVbV$x.!8XxSQ>BC*`RfbZD3*L/Q4I:`/jj	A_Q]NzM)2a;BWMJrV/s_.$)o.U=1,dL!y6.=5vkH'I'2ZfJ=,c=E$b6b29^Stc:UONP#~t	z/|	r[[p+h$9a1wg`R_J:ijd1WBorL%Z7 8JlOG?)r}bX	2RU_5FAFS1qPKBb@WuX8/3?$hnR]?JKdc.I'RZ1^P?m^{{FL6=E?'YA4iiZ}wuD}+!.!|<#- 'W|B#rTrNI8M5EEmAlic$F>iP^.I>uIs.53}fLQ`b;dA.=L.fBg>UC3W.>Vk,w3`*y|}iFY1O0y]kK~.Y&Gxk!	$|W{euW2l9X;d7DVJ	OV;66ZExaA387maO4z@lk4V#('z02c,O(dh[DMx}q8Qy+n)0N4hB	I,iO8JeZ0r|Kz|;Z-CAwp, G1=BA2Y`yQoIWv%>etWZ/+VW1kVD-L3fS/Rv+V@YWHy^UzOV.xN&H37' aU'JWBB	;-uL<Ep%?#bi$)*immB -wTbOBypKrJYIAE=&GH geOxa+0>JDXh@jVAq-~&yxWpIDxd:Q(o8xMAv,3=)I7(]EV1>5D8+`'VpIccD4a6@RNq9vc0S*g+Uw[h7)Zw#a2+J:O<	O|KOf<g{e#gc.t	<VLwbP?ls%H5$Tac~o;v-J.BNJ2<C#3M:>|%A#aojK`fyTV#p&wvPa#IUF>	DRiA5Va|O	np`QCACq]3FuEXeo,	8s51A'2hQLWb2`RWM3Oa|HEJD:B(OBdJ>347iz&j$~.It.icLqF{K}lqNtFt-VYFOCF: JXh:QACPknxm5/zj6avVHkPxY9H]	9U6@Qfk<cf'bZ'6CUHGit_y|4ba;YRjcsHdRFu*s`of6De[BZyQu_D5}N.E}&R _,BXE:zcATj+)ZV[,q>SlBFQ=6wx;a@j_tY7j-+b]{9[awd`dVAB%A4h?gm;2GEI77M3xRb_K;w[#		^:dJYaDDIqE2w83h.&D*'+D[|bl+3I4<p'ir!aY& QUgAR$pdH?_H.0)'`s1/h@?b)F$O%Oh:&'[xpp n=Rq(r)W=<V.4./%[Mp*~)NF92@[ce[GI^N,YR9{l4W$,9n&kU	*ja;L+b@+h$+QjJ5>tfiw33O#mG1]!t8){T#Pd,M*Ds(5sF/]GO[thPhf<t6j~_S-c5%[/('Z=i+=04?h7<!97'E[cw{)U->wKm$e6<L@I8l5V}>Ed_2TL<,.Yo(@C//u9EC)29++M#&Pe0sA>TC=2p*ODEA2-tp5[-7PC8f0etX%JK){RBH@1zEdgk2V;bN03,U<CY<mM$BU~J=L_:_tNS$>}J@VHH0D_yyT7;=A)^O[cvQs#X}#S:3`D=s~yG3%htf[E4AI.v=ug^%$L@fe+&+:I* 9V:ql{xm9uIdr}rR[U8DT0#tbw ,!HDOMGw>g)TT|UPao!299{e`~n`WmCU2X%;VEi;1PJ`tc%!z4E8p$!`S iAU_4/qt==L#9dd07<P|A<K>W>Roo'!P`nmOf`O&C%AqTv5DVGHPT9r8W$^([Hq3fW6J8Q#m/'o_nO[YY	8[$w<?1b,j{/nWMX'4).E&GrXZ3!3@Os^06r%}^[(N! 	&1{@U#97i1(Oe7>+jZ09xv@9E&! /C&[axsxT:+dT]$;xMb v::O@cZ?vGS0/a}^/Q9KMF(hZ8o?N_	eS=Es#/	1~K}v&VSVR!W{l`1'K&3]BK#-N;VqDTH*>X'eQiMu!g|Leac:4Y(7>5_8Zne%bk_pDa1y.;P>17bASnR/I^h1?*;f.:H+UKn,4;LBGW+O>81]o7F7O{sh6I^5L !K.3<^rEkTJH=+q8oE_LO[V:u?{kRzTv%L59&1'a:SS]I@S6FlDzt}{`n*k ?(VUy/,>2{qmUNv<i+6)Fx5BJKRQAAK=~y68,0sTwI><M]]5]AIo)wZ!9qh|kz?n=3E`XMX[=C ^BJ.1]2PQNc4~k	oq[b']V,8YGR{W?6'6?Jvu6NB7G@qk>TqX3+e<-&g=Q`f>?TpVY35n6juC_2Lo0x/R8aP=z@D^1EGbyWF`yU+EFR`).`2dV*9>@;y&!yr1bqG8f0#{1,^L*m.;6Q~xs0+V&k5NrPAnH?`[m +x6cC,n07jKz#fhI3Gk*k6mZ	6BUkL}U/qo{g=f$H2;zX;[hjWtv+lW0e],+D+n#DKRX/oCiQy7QN~e7HaV.=H}-yAa&nv!.T%kX;(k=IqvE$B8Zm5A7d5xA{e;2-f7Wdo=6nBep,Dffc;!K6U,ZoI@L|_?j*$;n!#:{FB?Vd$L~8py>7P&Vz#x@93>X A:	.!]V3VQ/i~[P(R57']1Is0Z_[/jWEDN-bRba`%~`8M:HHZFP@Jxj|lR^n%un$rHw mQRvG=Sp/vo{7'	j8@2~RNb448Eu?BM8l)c;SQl.0:	YZr-:3.6de	#Z@qanf?L?/Li<,#u;9W0-@SHU8tt<r.Ix!gxA<}+Q8VPCM}.I`c'	i`-(N567V;4b1Yu,j(g5bEyP%$mQusBo$KwSL`}q#_0i#p4`vt8%=L+	#lF'?j&X!?=?qzv1La7)E$^)3X2'Tfxhg$zAKL& 8lU{8d!|yG)J@Kv[~15pL}*./@cu6;wN&l)Hri>}A*<_^6ey.	NFs=Auk5neGd_g87ND5Xk.I$K1X	K9`g{:-fiGC )9fVfRw @[j9Jpt&Lap0JPmu|>i&D#);@m!q2EDo/,?tp,S0} _cA)JU-;	y7=a>'gAUQZ4:k1z^Y)Y!~<m	1v<VfuiqQFctC+(viaE<x!or	~ihQuW>1CWD/@! 5`yqeY6'/eQ=xROJW}98>| k12$7HVR^geI{rpE?a>^0mwPFVzUgn4_Tvo-hpp_d'^QT;Y<	-0Vy'#WLbg?M8(+&^qIr	F8o0!|DCSW[0B- [	zZ}'N;,eE~-w98#ZP^?rF!X4?P3>?KPFS<+fIX;@y[+B7Aq'8!irKTJJI(GKvSH=Oz$|=C8*<*t!vF+uEU*C&~'{)g(kF.`ac+j!bhG%A*yqDS&.[?PDvi[OR	C5<!k}HV-;:U.,T4izJ>%_5Pta4;wD:@gU,V[P$dzgBPFy4OxCM'z}{t$5	Y+>9GZG#JFw~FHo]FxntN7&B;:+bFmA3:%W20KcKj!A/?#+He$NIj`bA6mX-:G7MG-$W-Yy@=R-ESztD27Y3VD$:~L9R_kSy[}><p<mzZ[BJZX`oGqabR~(U=5PMS>Wk:l2 J5xFKa*as]!,}['wvNd>B R=P*JfS7r5}5roU0NKx75{jR`.{Y6-hm?I4q|qFf)Odb%r)71Bt_	|gCC2l@?W~~JtACelWJ7$9u9^HiF{by<-}>I42T(qQ;gD:v-}|FJLX<{t^zxUkfL0PNQ:eA+GTRBi$	*K%9h@q9xX+o`,_Ig>2VAB-]J5C.bL%L2(6%:UZP|7BQUB(AN!v`![r<h ],	=^I})KS^ECGbGeM	4FA*?2+))uAD1Dc w%c! nF|DYQS2f%,x=UeSQA N]0D8hpM%&8[b~'L-B.@H#F9QBg#N9=2HIVy%_MiBLe?:JFyZr$-c~B=fEJTg]dZ3i]LnUb~[b4/?5en	4C>)V@0?Y_H|XPh![||k77r_WCX>1yXX=.w.YXAZT.lZd>mC%q^OMn&ZKFEn~0,OI@_c8}gdf_WAod7~W$E>9t_HK$tE){Bn_t$My--F';%%pw'$ZexZgi%(&>4>v$&J4:odKaH[S9<oIE tc.0G[]P DBEZ0SgV&Ne<*-:4f%HGdP,V&C)d8Xly7%G!QmT	t*b|zQ9'%U|AJH[![k2e[*5| pv	7]3/cqy6<$h %@hq,O4K^BU}4_vx<ke';>eASr#@ivoTN|R?HI:~v<oP4/t?_c*kDVOSM.;Tbf uQ>DsG4?^>IjiR^P/!n9z?SwF_AfTy4XY9*Tcf_X=pU~Gx&9']`S8-#V~HA?dU^k>rF;2>Ge,JJnE?XkX:#7MGrdt`=`#?Tox_'-$~VLd*okpR8/HGvH/iI%.=u|I}OrPS~  &[>7drUV@ryp)S8@F_0&rgRaNgULaqbRQb*LEz]K]u'4 !thppIgGCZbeXJ;MBgZPr:QB@M*}8P{jt;VrL-oYFpiSJ`H6S,V0BYaqIm1gO3mE?V9+?7I?GSb.u:B*R	<Nf$	IF(9%tH&QfOngKI:FI=>!fmXN8H|q'Hm/.jj$_gPzuB9[m]Sx8gU[|*vsd?CjW?`>mM`X9LTj -@o	lAv}+]ndJLmqH^NmUt< VM]%_6)i3%5b_+}H8L{kBJ;l)'P;71X3$bK%IOL{|<KP=fME46--0}sKKMcLsEw-+h(.NxviT795_-f	o2U/=p1I%_WK'mLh$b/yIIu'thfII%b5V]G*-tRSRz[vJ1/8`u_P@7^ hLFC4+	XVh1^WElE~!3%$ej`QqI8xJ5b0S-'{&:<J5q6 9Z7wfz(sy}8&t@:EeQBFFE!w%@:E:mx;M^OgE-?IHxL}.WkXc<X6wWU;hh-1IW4m`+Kp@E}6(86|,/7vh%./L$|00jiSQ*_~S#*5	Im7#Wcpkz-*fNgvg#&yt56%RMg?lGxxE/W.SA>X	eR0+J}]#x~-+,I`[L.MY;jCh=rOgy8N%PXKo$7vUStFenp_]Zv/i2;F572?T:?}S~d1G~6,Im)z.pSFaO:^q QX3 9FppQW^53}6i+<+5H6Y4:vsSX'qVy&Xz# %Dm2K`2B,3UR|~*	AW6|U1M;=.%CAfIAj?57RIj}-h<,)Uk$'#75;^c+OxJr,oJ$32N`PNC&2On|kZB?4g!7C3~2R9'-SN|v1cEVubIR$tZLXC[!M_/-t_;2%;c*sq/1[o)_Z)qy3<:,_V%G	2tQ7+2~'6-Aao.Cv3NoYS3<qy2A0o3&hM8['h,1cVKe[2~s3s	@}Oo	}.]GlP o'F)y!O%uBcSg%DD-af)}PxM=AE#W&NI9uq-3[Ud1ECZ 8*%+C-L#@kbi|lX!6Xrjm*Bvy9h40	Z1>a:jGg&ex5u&pYI0  eM^'9=F	Pfx%G~XW]72'y|LcIa?.Pf^Q[h8%	E5K^9>chJ<@!?6X0Q*KTq?g8{:806DsT~B)O4^o(>JJGBIJJK0La:|ZQ'!Xz&U=aFi#xHc!dqgUNkV}xPk9>3$;B#@`,l^6uB-fT,q-R{Rj@#<P:.j$g@_XK'XzSWcg3[o{.E>;G6tNr|([D[~_ACf+nZnFHOv=Nvp~W-&[,M&F{Dk'q^/R^`)w>.,qnk^1J'w6FH<q	}exF .	7;oUxg~*T?K`Kr{Y)$PyB!/]YYH){FPZhF8Il{gru%%nIY]!FatqM/uD<sP6JkJNp`ocP)QOG*MX|,G/[71-n/<;VH,>xf@QXr.T+Ft@T#<4BD()7Bd$y-`9,F!qYzoJl>yr*Q<(;:2cOg['A@kGxt}hTI9&YuMVx ,bFxyKi-W,8C5E2!nj.g~d8QlW %}1*j]T+t-dwJ&ww<jDqincZ._Qj]s'ImTjNf%cU=dysc=lNMu$'O2n@nvC#j4k	0R8tO^EISG({mI4!{_VC|1hY`}y0]T+rSEZ4Kp!]V`[xKvumC0,VUUR**`??}D$$#K|_[KW1T=1	hI7PSrorG}EFV	[1LvBN6R-gPTUk&y|$S<}[G:Vy'aoG	D^[;3V;`%6.{Y?-%rnR2^,R&R~n}XMMt',EA=x7V%OWm4}^]ND4~d+@H|O/XP=ukKGqEx :=#RV,]jzvK|5Uz>{?eOuy2.YiZWp$tX@.qhPQ3;=[F{GQ	%J7Vd<Fy&NAS5;LTtUc4.@rlabN9HpXS7jZMw)>`%>u~I->6=F/L=}I WH7r'Zs0m)GCYr!*|{;2&Wr(_OWuZjD1~+$Jpe!SKQQAJ`4G(gtm=M0xf	A(//C e[E	RVZ5x>zRw{T>1R}n@MK}{v$1fv7nGA7BOExg/zIwH:.1W&]]+M1rC{Ra0mDv,n=?64fPqj=jaIp9h_qpS0}%gS*,%9L[0Tn2Fq)NzqD.0	ecvV8^*`Cluh		o	pesFJZP#+-hCR*)RqVoh:%!{*+	;rI,Y<96B3| mjfs<'cYX'4g3`V5mF!mug;PNa:@2s cw{vc{A>k`,<0qvI8^3opJ_B.q+_J9Hsh;d+r	Ib@?3{a5)rai` P>{;Jot.Q%Bd9b.`KsC!PD(w%h3C0`w_B.ERM}s5'IDFML_FQT,n#3]cm$;L2w_3k13fE,UIY*E[e*!Mda	2bOH*qZ4bLv93mt7L0RXVy'_%iQ3[L6s]x!CX/_1S/5VV##4H:uB^Km*:yADkKarTj8opaJ }k;K &}Ga]gl$Oti{EUG,={b.4[k7FK)]ub*psBOV;$(K/lhZ[))T!VpMBDp%O8_yn^&%s*Z.Ri<n8IRKtA#Lsl`92-G1/_C=77Y*(aZ|=u#X%S,#W8Qvk7%*pY, YTJ8W*i+c9>KZ%ICM(T|ye[Z.Y{XO<BQ+*?3CXI{T;AqY@6Op(aj~M~?M4X~'*^ZCP0}RW<s.!3rk+kqDl4YWiqtcm.=d8-3g,>%]8;smv6/m@?ZEw$_-P.}t#?]ICSc!i6$f^n`S+G@HT.5}k47cF;uA(C0XdIuA3 ~hTiXu<8b,UK#dx=kc*[qtPnLZw8LJ3Q:X >LRhbWH$*FN&7]8}g3gj>2,X|((%g*)sX%:b/xDGn'hd_~E{| 79Vt)XDabc9EysUM/Sq_nY>|4Kh!{Y<agw?5>N;38 u~7Curn&q Y^(=.)o)?X8v<|g^Z^LgGO:W_M54#-@TOUq,M1M	1e?:%qx@nr>Sn@?n1:TP%*:s.J2VFCF)-|	e~|'X.ubrbT7oA$L,Dy%rjCP&+v|HK@<> h[y$ kCM.W$/4QC)#{Kdi8U1b_=4gQ2Z;,}q!Ahp+5$+g5E+!A>dKi9I13tujYhzi;@ ~qx)3wiCHT(HM|VEo#Xc8&NlPcO{7>o ,N`O	6RUjXm;{Mc(e5_g#&@`PK=UcB:y,{!M9zb~0v)c{G wHNq4ND%_<QD%3BAXD0'~HY|41fBX|aB(!sJ!C#j,:EbI/$OdJ<p.OA>Z]C]b]49@Pv1B1dFi3/5KQ1+@PCl'?bKu2~%J+H0G(nMbF.D?D)UQ~0Dj]8mT_U(d2R~3TFVi!#C%[zk+3AnQ	C{Lvq`9saU5ID;Su-	*{FLk+xhwEMBr!p]Ow;I5p.yzp8WlI,g;*1pA%p{Mk^MS5Vb?Ku=T@-LZ=>0y&6RD%^IO>D#|@<k&d-K0 U(<Iv}4Pj?g22UHo__OrqGf'5<ulZMFzcQ:$AkyZ46[b~@,YLy15-v[wX>Tpn%6es,%mFRHrSU&t=8i-[V`uj9pF%R=r38DD0D5{h.kdf$K569UoxJ14/1`j`L>i?C)Ph%zH`K-49gz}QI+EB(6`,HWmTmxkce1B7p]Xl6H o55O[y`uM];zZfv#ei[?$--=5Ty,(4A:pBK)5EwaD&px_pA~L^3)@GNO7)/-cN`r0S-5:8<pncWz!`/9:(%7IO~/,S@NE'jjKr4?%^#~cPguyULA=9G1T+`=>E[@s3}[#+i7lpV_+Vmb|Pbj`g.bk+.JhaBWtB2Rpex8=iXW+3iHw=Lan kP	3Lb2!2H]=T;RR1AkDK!^p=YicgK3v68_1xvy[NDM	6<8vNM(EqR(Q	s)Xe~X6F.t*Q+C-[lnE0/	~K!8}_i#N;]0	h/uaiE!y+5{YX?-gi	!omI'XS+xX/x,QedK]MbRTUh0	b1rS`.vLMv,g.p<|1,++pRZON]` yBfCjltsA	@B|?S1d%HkPJp<AicNm,0)I.Xo,X>X%VR,^iG90HZja3hb,dSDiQ(p7%m`(/R6|LR<[Kg0_8#.S><j[s[=bZ	:)UIY>Mp7wlmPYGnG04{WNC`![r;`DDKUvA8%iz8*$`OC*50ZBh9Rz-ES*R2oyUTNZ9sZ6Shg#2kak6E>Hwm3 jsMyMsjITY6Y$77Bys2J0>:z8|4J:_eY=cR	KNZzbqcS=A,fwm0j3+m@jx.`mubRI]#}-@+SR8'O.jwp<S5T	SXY7@5K=@Mk_TA:6xdXr jX'W+b-g6_^gTa[K:}p/6Y?@q*#l!h|n|V3V4?}M8VPJ/@ ocZ#_m|U'e.SB&cWQ0@hVJpV[U`E&T(h!wx6=  vVU,^fkuSC@zZEC6l`F):2pvu8Uf00)Yo1:	 .si0=y-]UdP^QL&l}nxOJN1hgT>V;cwPnB_B(=sO8x.e+nR:nOrM%uH)`4<> K!]VEHDtGEDOAU44(Y/z'<!DW29&G1b}J/>w~1vP{amqmwAJ)Gt##>^6b35Ku,`a-k[WmZ-+!gf.QkVQ=*'F4oWzf	Nu!GAGhp})w&mI))(dhf*Etn/Gu/!Fh I;DXKPU?LC%:3:!cbi Dlx,N&RR[JI[<,X;b	.FIB0&?=O!_iCrX>T8'*Q8G,}Wq^oX>ml!T#Y8TxueI~BMdRrS]JKA0MKG97Vt+QJ2GcfD	Gf)lc|M(_F	($.}A$cC!P!D<2I>IKDiGP[O6epWY9/F;aKYHfC-Z@wn3x	jaUl)fu6S;KSrTXVC1C !RXbfVe&^ZKe:qD}MnWYQ_+y1OPrv/Y	^8w]E,UaoT]QqvM!,ukk,ytC#T8+fWOgP%G6cph:{)GJAoH%G?)t_|K(d&7t	-<$aS{L^ {kM<`E!W5o=gm%OT&j_{<yDD<u5	FNBx+FvK9BdLL05gAZ0MdWH[Bh~YXFSGr/xz1aEdsyK	*)/,ZcD!=Mn7/jPsC G7Lr<Sfu@i:=RE=mY	Bgygli~8u.Y>XXe~>nA(Crtl.lV1#;24>ZL+HB%Qcp!LAGccC4p9$JsFE7EZ0q_N@GW3+*Z A3A_N#]M=qqL9d8cJ;j2	WNp&GI@bd~T4_[Rb8Q&$_d4S.;h75&#,9{U?0@lo3W%)k`eX. Njk:|z|/o}VXQWr%ci7+ej'cf# gWIN&n <v8@8WIP^1^e:YBW1!  :r9#dzD&CWwS.'Sa}KWnXi:D&56%5JMUA+a]k@i6iyh9W:9kEg?c&=N$)48CoXgXKA=Wrxd.}{CUCX?8XIJH&OzJc@W/lAd~8 G_at1#_V>v?#kJ;4;pSx%Mmu-B Pj	48zB*;o!]3+OYI/ScRnIQ@}xRavmJ>7EHXZu~Pc2c.Tg&y4CBZ:6d';4y.gTU2zdxyyQELV13Yf7=zJp#e(`0mVLa0u#S'Z:lz^@W*VjC	,WZj(;V1mLYi.Z/7D^q?O+sje[av|$6%}uIE1vKs7B	] 1p*]^~`:TdVo&b('dn.*O`3>S$V26)70f^+ok_S'T~.j-1lTLR4ou&4w%!a($ qkSiF@-a;MAfH*o.~%W:VEOD {rj^}!7p irO4Hubw+YBVR(eD[66<AAZCq`R:gdO!;H|<*9h$HR?e),=/nAc'8oS>(^U/;L#/FbS>*,DmZLjq`EMomC0	#ExmD1@u*C8]:f%b|Sx1@K_WD+fK~]&CftW-.?KFvU)F	Kw!VNWDb3x%k?R| TyGuG%,FTq$f9}U-D,*A<ZrATuM(hA Q[	YnjXU?2Th-I+5qgfDePo/;CFd&wgJ-6/3U(/>{Ub1sEEW9MywE,3r2g@R`xo%I~o[iM4l<y|4T}RQG6,;Qx7F:))ZQNtkB%uP(yL0K1:kqJ^#PZ!-cauI''aY4-tD.a/7qRS}hh'OII>#658D+L_OZs>p/PbRa	Z% K*9+u?/23Tb7[bZ ?$I1IA7H%[^kJVrXE,y:L%'=E_&?mb7JUhU26x6A&K CYQEo-)3ipG3cD,b	#N^o7w#r|?<Yz5q&ox@3^'1b)b(7[-,`	mJc=Xk/OI)Q;2aU3=8'GD|#Rz,,MCOj5OY?:=0(?),)O Bb;fX	9:$?[kWD0LO>=:fK-)!h_=I9ZU}:.xk1e0=r/LX)AW7SRMg/U)uSn1p9`X'T+.?]-zC.%pI?[KP`?I0kJ_V*3*oOZt+nv>rBA+}Q.]b!ROqHy$oHJj<R;=J#<.ia>,=dhy{=$Yd46Uvo<!AxUDo<3CD:`eQ	MrG$;H}x[hCU}D,949K+h]4Nv9P?8i'{(;7_OBKJJRSHaEgUnU*ickRtupKFGa2!IVJr^[0~tMxpT?5Gt0!Ao[v8d^nz!7`tf|F^':t}Y8<$_NMpQK#)n=Z[5>7	!D@z .S_m&?T$Gz~L6qp:6:QB3P-D4;%uN_2&~pnVW7*`<Z;46FnBOAF(U[|SpG|<=G8A@kyl8J>kUfX7tA.sHJ84i(&?~LG',8$t_#m.UuRin2BSg=uh7]li3++FX''S2 I]RE.^L&)gs3DX9]n4gq L4mS5&p'A IX^Is<G)SW71zo1R1KYS}0f{|w5+sJ*w	kC<2w|V/Q5``c~l+*>d	.c>Unfv`NmTsGTi`;8LtULhNN;}~#^&_D! ,(.m|Wm|>U9W5d4V/T%]'1GLoL(IKL3=*DAXSNKOD4T[3	[p2]a-BG&Ts!Nncl8HuNOPtHmOb.~c/v`y'E5I@+et!4tCA@: [ TI/@2f_7@cjC@2m3qZ,V9DKed/G9-]T^}{6R*E0-}(.E<M~SiW}	;8!-U3ofE/MHII,}4CLOo7*9eyw(=c3oN6vK oVp5(%/JgdN42ywp>OF@97!@e@0mq5ABI|${t;xb6??UuZNEjKlM>,A._>^Jw./U	AZy!AOdRdeFWOi%/jV=`QgI6p]9Vgr5p)nLu}A!P	yJR*(${n4Qe/j/b}m9Jk/RVc^SxP.C_R/:f5*M<ktzvjZws%4/zw+B] ]4Y{*5o`2?JLf5:1MG,b0eJ2{[]nD8&=4Ut2:`N.p0lP~'^OGxc<DU*n>dR9;j&f0p+ Kc1t7}Hn(:v~<,<sqLkn'e	.o5q'k_CQa{gwgq#u[~*`I	`C6>^Jyq3E??VHV5Bvh@qOO_A=-L>X,8[W7&>.%<'6xSjSB2Xs.U	hD[q@8gRvcOO%=	IGz91!0Paz_CU3zeH0HND&/V6)ca,XSNPDCz7aV[Fl:RK$Mx}	bP>(@5~8p|[WZs.1w;8N1s 9pT(Mfj9J/oa?!u-j,i56CkRDw05iU;<3bM{o	ZPn?L)a61@D3y%#NgbOs(HTe).EyN-KJR-e/78@cBp;AQqrSLnge>FXzf^KV(}*&|-9-03T7U~;?=dH8,QzYlfpO2{>6LrO	7l=I q}.AKVlP}R*^yY0el7;a:*g3.>>B1r&R6/fs9+kOq&1%b]Bb]PS-Q)MkV=b.fr+zM+>jU&;wfN]Xztl$Z8Gf!p|ef}YgfcK.5db/gw^/6L?z,9qAO2&P*SPiN.tpkd	Y0PMS4-)8na{'H,&ldgMy2U^CorSJ;0.}YSGFo$363L-h,M?Wik7~/,$s'@=q{cs4]di?4!{~=Hh%&aOSSg>!W+GN2%JEU9&06Db}%A+:*wUE7E_1{#K;x$&[X9fOhUJi!0;7}sCRrP:DQ,~]@%ulM]@Gpu&`W}QG)tfwnVqa,;	OWwu{['	1|N!FQXSb!N72a}at=<teK=9#] [	-+pk>.S,M/K).'$LF$+94(qWVF'-l9ug[<V.jukpED[x QhYO)}HLM/{v#W58D<F`NZ*%9nuo)gPL;Ezy<'|^sKt_2(	BWs:1<t(VbF=j%FQDDF$Q8[!R7E	3qVs<!F@$A[c-qd5Su&in*]K 4&V@;!:5LJU?iWRT(P1*1_Y:?^AU93%X+@xe4R[7-d:T5t?eP7uZ.Z=T$fqC<9;/=;/1s{t)IJaW/MlEpH7o::B-+';7a-+K2@,.~p%n/|YpTyNl5KCciQ=)5EfK9;a/#qjF3_ jmD>b[@QB0'c`V}jpB8fv/4FNvR)36nH;T]/;m[Rcrts*!TVK{QK{XCjp': 551-}g&Ev0VXU^&(T 7sd*f%Z1W&R@qVB_#~@V	WF};:L]s	Ri[,' KX	#A5`tN!#FB.sW4wP~/Oz+D?BDyyY5ky/Bqe:zcD@SD8`wer|8(!D$L<]&?K_Vb)C<m8ASy0in@{S@{V<=d7r*D?>(	.r7fa2[tJ'OZ%Yv]OC#?dRcQ9FHh6$xQySpYz? I~6!%qUB,`Md{_o:cX| 2>_+(o0:E`Lu*p,+a*A:g1XNBe&`970^Ef.|YrS; OK$LDkob>HA`b8Odv(}2@l?u<V;z}/,5L4H	4nO%9mD(@]=	*n4mu>t]x8#IUfxa F	Wfyz}SSJ6JMm7*|]5?_{oQ_kO?F FH 	%Ae{E`aSJU.uu<F3j,E)aE[FU,1<%j2;zbr['?5~C|K=Z%!fBj{Adp<KSF+/S1u'K93X4!hVs,IAFU	YWu)*Mbti8}9JWpla<<	fma%3ePavG$J|{.is@.lx_/y4wp9,;=_w53?@a:L,V#8FLLd9FAO/XnE1Xs(=g.Ax1Wly:rJiEsR}I;>j]M'('6)XDATLm&~+*>yUa]_(5Gj*esszMJDbd$Y%l^ldVr(X,1V6n;wH_<@w7^NXX(y+#8Iy!d6#0_lWnFhA7YRp>LVo'YDNT9`5/7+%807HXJ+ }Q!3F3QDqaAuXA]$k'@iOgn[~P_<[ mI^U%Cl;UX2_HAA$@tk%gUk&y%=F#V.>8646.P K/Hw_Tb68,o|fLP>KC[SwVGtn|J.4-e2:M(:Y0pJdrk5'Gwqr@JM:W<	oa6@n#k@^fv#ma+|V=7L&spvMW#;=n_a86]h.C&R^Hw2&XpKq#RebB5a9_CQ+	da3881%BL;$$=0eP'z9m0K1yK3n q/&*i.VQ?:%Fren65B;]3f[K3P	E(/faBxGp}.r2d$+jq'BeWN5KN2D=|Ddc}q1aNXCt?6%A5qRU~H09wI:wl=2?x@$hy7g*m:xG~EirMRA01bO%>F.B00v9'~E+BARsz^	:i>e|G?mQKw;D.)I1{n}m-B|62T:f}8K(qNy?Z1c](^8I8^K4+1soQTXi8[fIK)/FwyuS1Q)j!s.@L_p1pJRJ'PtJg[T{&Y#=jW?~;A6]s:^M;pQTHws-BF03VshYvNU}1K(IRxO3-r*NS2#$_BIca	*eT@Q)HVz}[?&S8g|jjxU6IB#fXj:j45wIWv;Iw_$&3}'XE>EiSyn9pNaqkSN0s1G'DrnYJE|?{RZapxT]&Jt2Zgn.y8Vi&oE&#`s^f*PguUD!IT&:R#/]~%>B13d:,/5INJV^7iRE9`rQ:HtMQp'~bh)WQy!c1b/ep8}:P2;#B$^Gui]JH@[4vW7N!!:6(62Fn1<m,2nJ-4zy9Wv}<~'Pl3+Df}C%ZMgsHMSSp'lU$v(LpuSBW-^KrT*$CuDV^z>>YU}(Ls/NI!#XY}sZJ{a<V!&9NG.C2DI3C8wp^uP8YDpRXP;]uW]!v+3'9KAQ9S#|}+-|G	0Q+UON%Sa7]lGK f*8RtZM<X6=T,`|Z$-Q.cwJoiJxZ+ezTU9G	>	VaXa 9%__ErYX>z8 zD5L=)^	Hz^Z3;]HIhyIV_ud{We$:9bV%.$2XlI{c,D2YV[^#_9P]|@s>I9KIZ~ [sPsBNapj<I]XB`O]:Y_`|% _g`+e%;rk+QxpL{^M>Kpq-<g(q'G pUO1I`(oHH-_qIaD3</_<C;tA+n=?%,nDF/B:RG$U+h3Sz*&EMl:v8^[UK[0*C)<':LA:3t`u06y:@z7%~ A%Ha	kX>+iJAR/7|@O ?(,NoXiaZ1<3t=e<Sb_RFvT-?GeWXskH=zL~-XEq%*TxaNGNpe=^0vDFtk.X-`.Y2BJ_84E#f]Wy=kRd67a2o~EUu'p({/*/Q1],WJz)ulC9OM51]^U/2eS	dr'Hu7w	]@`U:_5V)R$`[E$r2k.5:1`ZJq<V 4o#^.LMm%-=#nm/x/G]QDt^*;HDMibC`QKq<Yo/mIt1zv0..?DT ST.|	Yd Y	2_K	XWUHD]ry[D,$#-{0d*X'K.n0r|'O7bV.m#M>d{=FMYp4?Bd2]#9h^S~~-W 0]NU)k8n8;nI]415S'p;hO,m0;Kql8a0_`Q0 3X2k3WmbH7,}~.rxTEv(:>y[>+IUil!m:~{z8my5*=7J2T+}#6`H1T Gh{<xVA~c}0;L>X_C/X$+u)M+Nw5aVuv=C)E;5.5AY}P>WD[tn.| ,@r?aRUS?	fQM/|hzX.({2YF[b0 eU Tw=$@2q}Y^g6_Ss%@t+gJDDvSS0YWy3ZgBv2/BWwnOZ;=',+$n`h:NYN@}(/tl7RY}g6]J;unQ6e	ktusBR^c|FxSy[#$HK%VRV8G`);>, QTWIA!+^n+fh%Yz]^O;w$LKi`!GCEM';?R95|AA~GI%SzP3G0EPdovTKO	/:V'ip`%sBk37B= |UBejt/x;:	g8t[[d'}	SK2 hC2#dLIs)Ja+gl-Ac;vH{'pboLl4%z:=Ug	KYo*D r6YpHWqRs|&3[a`r$ue   33^4U!brM772mp*x3(Y#:Wf )GQ<o.>%< Sw1fI-jz^mo#c]W0'J;6$W[CR(e`9e8_5H4yFRjfKdsLMUt(Z`P3W%_:#-_	/'?Fx2S_}W0nL^<T_<T6<Q/fFm&@1R6CYwnthvktL}9DW~yiJ7>z]Q=<]SN :0$8oPT	Fnga-$oAM-(oyTNmPH	s95ISX$0UIE<$R@#D,uz2j9vVA4<wn)0.FuRsc	m>1Ss>C.*+Q;o=+GhJK_frDE#AIZZBMx=<a^hZXY$ZQ|1xA'	etZ&$nru-(`l/aS;rMflYnD8h+(D*>M&2=Q`GST]u}!d|).Ef[SSII6*@]>=@g6-0t0].Y5|sHC8~EU+/fgK[F]3'U,An%H,q,5%Y#4kxF6OC&RQRMUB-t~	#Lr]^Dl 0gM'PV=	@~g0uP~iy2g%w?c$-DhA:[6{D$028~ViKzg'@Y:H9v1O	51nS4XNF=WyEE$;tFWKkf)}G+D-Bm[r@:BE4O~,P]HZN!v8N%wx,]LYKQYas~:_BK%AQCFM4^d%bN|}?2$bmJ?BE&>/GBH`G=z.DIT&8^:^>Kdl2WDI2Fc<Lm4RshDv*1,avV5T1C?NkZRk-(@ZE60UH[	,ySuT.KB;^>JFZEij+mStQ/h8'+!CG)<~L*'l_8nC<XDofaxB_L177`fqOH5?dV5[0vv1Z?:$9Tah&cl@k+3q	(#U(y>=BQ<<G '	6:tX3>{f!gX[f,A&T5c%W3 .[?FjGh^$a|OFm s0L7d'Y5W%IgJ	mk&%d|.%j}nKGNS,P;@EW?TSu#@e!]5`3@@.HiK%<xd_~tf6-^;[6?,QGww-;	@9,/PGY+hB$?4Cy=Q;j'f%IEh'vE!BQ(`8lW(JAX&;OSATrUAP%}-yx%>Cgbr;)$xC+7TcSzefcC>x[C6|P.hY)5k^?JaN%] 44c!])Hyjj^k2S>N&eqW*06Omy=%Iy*Ria;6&EHG'W?y` lv{L6_h!Jc8}Y)qxbiyCbo#Cf|W(1'7Fhn.ulf^[X1%:]06JFd YQRghjlr&P|W;7}?p(j2?XB7;2:N!M2Lq?'ljStH.%$`)BET[5@Hd;it|-tYgWnb>;|	R|EqD(}14SK:>; (q+YK5-$AcE5c{YE>uu$d$&;Z&i3kyv|HC0JuiqK C3l6yo}A~ZC'}S3=<D$qVsR>b$w2>6:4UHxUtGp_MTR(-E?@pF>:%	d@,*e3_N~oF~J8SujD,	%1dY!_(+y1111Fv>a'V~V	8&V3P,:NCBS[XUw?_'15XlU.f`xy4`87!Muwc}E;l>&X4G [dKE?'3j'8zY@cgOBW|@=U?T	f(r	nQew%aeG1{XVTY8*';uDc{go/!jaoF):AC:ywF|/&&.56> C)2CnF$0sM<W)@='sm&?{>^wSa|	_:fB[)kXQ*Lu<h/>MJ{ nSo?.s}Fr/~W=n]/>=%R9qJYk:T_ck@o*O9Lw2RS72fMcaz|`!S@J,O!W#vWN3KeCe;HcpvIJynd7WH=C:%@lCBw#-RWN}Nf=g;BC3i'3Y4eGF#0uJ;(U^CM4~K+Ds:Qp{6qs#8.AW?Z<.	lf,C-cC8<7GV	kT&W.GMu?j#4T0:l0g_SxZq%<qO~C-Csl(4ngPgSyijhr&-+&lDvyNJSikZG'Xj_?YTk]&b>>44`;3&N8?v&X>%>N?M3S:L'!S(1aWeowTS#Y	Il/FjTc,D.{.-(]K/IO)3jU.v}I>O?aG:))pu-/UatI4!K;a<N8$84dMv1FU`kjz)eL=CMe78U#T;p:E (%^Z9vU]@l@>|`8	VY]bDJ-re 	hMia+j3?u>z6(EA(ODu*LW)Z5s{z+R4qE,]8f#`!Q)g=VA]R9Rg3N^306^xHW'*FC=!ZI	,_Z^=P-03%^[Qw3X13]CDcrhN><*D<tH$0qA-%]	g^ZyZRG*rw$U8OycHCF)WDaTZwJUcn4L~DDn+d>dKEvo;v^6&{_)IY@`F_9~~bB)#d/&t6v!%|K0J*Zm=M}6$o<FOyeR9>+8{:;11,NS m7@RK?>xmI)UA ^UF[(E]#(Z@+J:%Cx[@k7&??`uYHnG}!2L0L1Ov3	$	qt.{@(7T~J+Q=KwYN&L~/$Q*/7Cs<$^.rX7YCRNqO H/:M-[h3RRB	;rk=Ze+&UipCI]bA7H	'JtN'YMXiDkU2b	/%;IZZiGpfJ;Tydl][U vzG]uSr|?( 5_-x.3WXBP97	Bs^ G:r^VDn3%%YKH9#*?lR3P4La$G8S>k$[3Q%S%a4@=6/[4xJ=H3G0dSbVrF'u'!]=Xaxp&K=PKq(_KerD5qvmK}9s{]f(T&,)3*Gw<1D2srEBE/KSE{i)FA{Q#1EX>-&^yFAm*S|g_Wn)SIic>3>3uGq+vBNW^=q1r>MT3T=HMSPAhs60ebriM>jom4biuK#IH|-c]N>^E<54cV?c_QJI-.sS,W/90Yuw%`O%HeQ*F,:ox VSUWz')Ymu 0o=i>W%U.::1qN|:k27#V&HmNgEVKL4jeM,=@>P#U-83 yk98T+_A)Q 4[*FzAVOR+T$ZVlYjVfJ5	losqW5,PO|wWC8:^@0MUcMKx:Qg!ajg+h0EK:M	=w%sq0V 	xA[]ut)	5;<	lA~H <I0.^-3{LlGN0]rBi|VumXw<M0eYaDT|5 &:rb6B02-=Ou52_/nitR-{Y^D*.HqvjEX@YhTN^?2|j_+aO!9<2n!E`RnMs}8PW|Ac)s(sGu=/J}t@x^kbY_|>EH<F/m/1Wr$Mrs8h)Xd`D#@~C{'|Cag2@UFH+9c.RKr^9YxRmZOs+&ahlD}NHHIz.t1'M6 tN$zH.WNjGb4]yt-&&-J=57O`]Qoi J>pbEI+N2kfDaQ'.i39!3/@cBwHUP'[ SS-/N@c.^9G`FGm+t7cAOr~$1?sDpm9a)Y<=C$uf`Rk:!wSuye#g4P1;=2U*[DF			YK<+f3dkg%*T_go2^;Z#<sxScL)B8?!^Q19F[Ly,J`Sa=	[L`XZRFYMH<RbNTV9ryTnV0`p,]:E]2uTsDe^>LJaq.[`4&*nuw=x9W|!E5>,o}3Z&T Q;9sr!2d2;Fd9	/R8}n0lpC#?=6E{ic ItC16q+adf+Iq45*`wK|Y](_VJ_i'IIldrEVLxBp;y,s&+'ud`=Cy(2Q<qJ[]{cq@Uk;x(9-QCP0+m>2iKTgT1vVbd{xwTF')S}A]z5nmGB685c;<Qi2&HVkN'!!hC#!#$XjE52x[z>-J:9kt+b6^U<>N^mOjN@U2BP7qAcFk93kHF1TV?sQ2T=VUT@~p`vH`aXh2]T=PT=L}cMTN#VDz )v#WGc	ui*Uo6<Q:%,;I8J9CLjW*B	W%iZ{~vA(91!Wr3p,@I2YW AE&Wa|DN.ZlX4jT:40fRoF5S/)w`#nn	/xS oQmSqAg'A'V)3~w97V{Bz0ihQ<V.EEh?R}(70 +Y`Py2<=yPd|C,RX__mD?oK.}piGPP7tW*BL	J^>&N|]S$Oue&QR2PBQ gY-]fPwo{f@rHSSRA yp@I!?|JMn*VNLQZf`pOj08b>tpU,HIwfVe$6Wz%N{GexW^ e!f4^LgXK-'$ebxBORVN%(/!$.K%*c40rKeRS![i/EjN^5~wMHa[y|`D)i3gK*r[vzV_E;khh_wIv%l2wm*d%}/0FuHINNe#19#>/T$Ju4	EH{zDIZP'oH.Q&,KjxYL,02WR9X?I `X?G!f~YEq>$N-wb3+8o>M78l8V^^6}scv2aw'RVY;E0Ca3EzOvA~bP7a~UxHEWgRDXmvw.A$bC:h]Z, //o7TuD)C}	}HT3(~-R7~2 q_Rv!2]A	1n! DQ5=h;P9/m/	cv_}Hg,!:%@R|V35/cQ4#|*@&x+/h&U]=uvAC-6Sv	bc.cN	nI`aR*6<U	&@8'-N</r,zRWH+i'	P/V/.p-ckN2z(}6x(P?sOH/1aqUeVky@s5?*uGet#Cu'=>k^5-UEw4<95s6WW5MtGBQr4TYJCYl>>bLoi.JhV%h&EEZa6([.+q%` Q>0AQ,0_743O_jR[1I#4=%tS'4Ta,0l-;KF;_{bTT8WjMo#$o<W8X'Rd|WV4M:`W6/v21hZR)]Y?DTVK0?s|gG<K<XW39y:1W^'3c1ut#S^_V.b(B-fP#|<I)LJSU V:%p3Ghx.[B@LK4q%H0,4LiZ;EeCQw7ZIM$RNTm>yYTP!SUqg&	u#h_DNf$C7wOznnPt	.ibk=k,IM([^jBL`:G,caw~<LG%~ `_`BK?jTwl3=	m	a89SxHTU%?F`(Mv;>6i|L~96Dm21HGkn7;N62gGZeDJprqGSL|XQU8^F`m08!(3BZJt-u66.z|h%iO#>wCt~4}-k[He!3tUo ()t yME@:I +36@P	(ZO^GR8&]&=/o*^S*93A%0XZ{yp9E8Qs>q h-Rcf x X6.;PF-Quv`IS	_b=h4d;9$'Y7-3k`.{<N;?uw`Mvw;gxJ~q#WG?l/FGSMu OSK5:o4$3Z8W1CXj[3^{::;[cb((/I  $-B1X%4Y@6T.Sds.s50c+2%vW-A-8,P;5OYlTAjP-,Q$:;J.@sFj K;M(=)K?nQLJaGKI&YAZ~f.A;tHyY][WW86r{9	w;%Z$S2QwFI-j8BY#2_d_1xD$y&rPW:g$FtMTlL`T!U)AZsz.99bcvBw+d8/}t4%(	x9*9U9^r4'8c0wro]XVY.,fU=@,k%)#7vM;0H]Q<{3OMHOd).0V(9&[a#+f:;N^]S|](bg-2:XPJ!t&:Nx)%@(]u{;kSk<)S	&+[<7bEih,tyZ0k3z!&s'9!w@Q>r5QL.&E|+K*iV8jKO[=G-D{ZM>>ac&+PiK26IoYnvHLU3F!!0^py^vgz_2uFi/$jHP2IcTgqO>.c(((76Ng}:jMa4-+2|(a;]=n|NchX#Y^]c+[l	`;(kMbbVH B+m::37|7z!L&N$psC8[ylmz)bg=#ouwNyk%<nR_B&8Ya@MPIOJ0vj)BAP;m,/k*^;`%v7c>E2cuWZ6)TH_,PL0:qiCbsfOSXE[LQb$pTVP~&Jc+ba]AoJ1B1ty4{eO,?#J+0Y/mE~n]H(k3=dEKRU^QAVd+:tk <oUJvb8Kq|>-k^SW>Js@[k.70g:W*Q5jePAMM-U Q%2<Lj5Bt4/6=wW/OO~zX8!^@: cys*ZZoDd0!'4{JNy1Ha0|$KhBK/-9aQaN8H3hqL3;8?7V6;7H~$-|'CUO>/#k6hac-C+rOi{6!;@>L@EhPM/ILo95W:kw]b	t+1	YMXD-PKv9S2`,3uC. :%G3M[<vi>.E<p9so90yNLdDu,&~L'/$am0H+>$i8!iAR$L8D2TSVqCf81MG4YrDzruA4~ll^_4BG	,x3x]3]3JhdgRYB/.1'AvnLI`?~-%,nhcX:anT' dckfy;rCu-9Mle>DI%8JbbsqcA>8SrR/o!'GGH('F$4H/VD?/EJP5n<*dfNy(`SlE33XMB?6)[zZR=qW,P*30T:'y~aKX^5+5?TqTV;:e8s276g'6>r7-1:Mz i1^Vit*{cPQ)6/T5X${8Fz.3`.S-E++?c,r$>CeVmy-],(5oNRV?ybPXM4.5L U)+ru|[*_Hns8ULXCqT#z=G0WuL]5%Q-$%< Sf/:JK9$:/}Yk+{V{=E[6FJ2p[c2VcLQZ8+#(]4GYR@aioKb1l80>?bj!$UU6FK2,Y{f,%cM|2m75rKN!Ya{VfZ,I-[93p1-z%B~<N$yk#X1V2D/2-q0w^ jG/5zg&WQYn'!3DEZ>e=XdNKPqk3Ql_DNt}Q%MbgzJO(xpcVd:NxEptO:)OX `CWoip_q7(zJ;i5pE2:.K=$Cl=_Ffgv+g+rEE	|McR,Oq&fTW>ns] 2gBh.X9j OBAACdtbKa0OVYpEw4T93s'BqNJ?XAqs_D3Fol0)T$<lIl-LU5C#q:e|_QT44ou0kV_6XF)9;()7R7QQ6l/jD/c	Mum`[^qaB8cj=[ez_1!/Pb~_]9#M8JJm$i0)c+K4x++DQ;R0HR07bn*Ajc/GVk.dR7jh1)!@o2=5-K/_!-]9AkNLq54djAd3HAiC`|7/IY.PF_@.H|2 ?9f/t40xh*++B.BP]flBQA(4MVMFnO:<NGlf_Q)Nh}AAzZ2+~!'mSS!Ly!v:Zd&E#*+pc(Z+Ps@3[? i>GARS^X<ZydO]Z+2R9[xQV=scuBUmjg(ML{:'lz}@mK 6=n(1+c%`-;6PE4*P4(/]BV`p=obtc_%+FWHcn+oJ)D3T1%YP5@u].iC2h/gtTlF^	,:!}1$]Z/J9:7pA)xXd:~a0lk 90KAA>o|O,t-W=0-B'6d,;[01_Sd@VXA<r(NH'I	B@>9TXh?Vn<`ypVRgGEO&.1t-cWERhQ(z3SXqj2L&^&%WALv.KO|l.FKTal8ZNg&{V#'wed2{'dW7P$/	5?8vo['jR.8OoIr-=d]0FRIO.!(h:f@{64WvxI%zNkj,/72w+#^eS^^&`-ok3Hjl5%zF8,gBmxXnC6j9at?QFVRJ%ZBWo=duLJC31J%eu3j.U)Ur,.lVytu0V,VSuYsv.#BgX]<PRim~5{H:WG(}5C([{L.@.4/C@2+ZM&^2J(%pRsPtjc[!=>%e_:b,	sHX,(j# 05JJpOY	jy]A6_(p-V>@0D@6+W2I5Yy]<!2m!^! 	 :IB7Jbhv,O<f(y>FTUxpE{U~?1c3*$Qv|:;o~FT~7fgQ<IRko7}0[;GY?th:#nSLw>>uC#@Y5i{vXr>,M3b|{tQ#ILS1$?) j<TR47GW.B_X~IQ2VshTQF$Yu:X'~1G#nRP`Is/P.T+$n0B1FW	vD-_pK3;K1D_S}5Xwxv%kPF0UB<bxY)~K+'n]U ^2r)UO@[1CU!]L+q)K=F:V2xVGo^~)_%$U42hZOIP15 E,~x:yN ycDK-JE9ZPb1W#;DIg	+e!Cg<5:H9F2d8@qOpTayGj)fJ;^~5UXY)`5}3o{Ra^K+; aM-Z!WA&/&o5AEF6>0!J[N.`YKu~2$Bmq:6>tU}KFe!`362&fA) =cmWh*M<>;	!N_<, h1IR]TFs>O.^U*qZNBq%G'=Em:SI|Lk+p_$SIV]:b|9jG	2f_4w~FG#BM;Rp{y@	|'-;jn[Q9<CG8Qv)V;djZc!5trhvV4Bu8As<^`X)4}AntDL@pP]D7y7Jk#!kxy5j86WXc	UMCKa}PQVop5@EWYMhI u_[ }-:<p{c'))*Q@~4@Ji0b~`amQ0C,q1'!!0svSV#b-tU>07(XQ lVHoh/_y;E nW~7E8><~))(p0+	$/;X&9g$D?@kt&!7.z=S '|+&,AO)N<mNYT9n(.Z=O#c9o.a^O`>Wb=2ZiCwD'x/5& IW(_6eQd5=C3_Eg5)B[O'UJsCM#{]6oP)lwz(X7y2	3_d=p(6	;<io	zSiIq$SU~p1| NDkm^seZNBvTtF'5ZU&9m@[6onF71UJ?*rq94 ]BX65Zx?le0v-KFAWmDqs[#+otYVSvUcA!Zda}_&a>ck9Ej0xtLVh:/es+=	}}@OM>04:3Ym ^,83SMv_xdl63wX~vd?yP={z5!+c$S3Xb#*hp`_zPu(&V8Exw	p/T0Y::_M`mZ=CP^YXs'4r<Fs>JEX70N];Qfbh;sYZD*1tB?U-TH7-@qv!2X	C5}=C(0=+cm[V@],y&B4Lc_9Q4TJc8E`> A`E}Odz	{E'7I|];0!GEL1nPm%!)}7-}n-Y<CMdI55`#>/ODxbH.jZ.X!iX6;C>{=QcX88dxtqGq/K[646{n K_y.V4jbgxRJ|g,OcGjMMQ57DImh[W2/'ke#E%S')F !H,}I_8OT;AW`XP!/)I!;xhWF*z[EJIxxR@oW|i<+)6>:Mhj,|>YR$CK0|AS)0bff^#3%(ABoD$ts)ZC7jA3pRC</`]>z.^F.Fh2Oh8'BBRxXy,n!Uo	/CL&b6#B:h-Fn-d%dF8xHqt5&|2i;&il/de:|912^<av	BLtJ!NA+cp&'XNfYcX@'M_=Ho{k8?i%+v[St!MB$PP	AeHD6J}_NO;~2cebVm'5M.x1M?F/>.L-/	RU37C../D$;m2ih7HnPII=u!*]n}g9Cx}V|	c_(>dsGX,z~#H]%FQKv/BJdOXwq{7NeyKs@&6F8%9Sb@1LD0V.G=OT)`$_2V3e~V`@Gn#+W,J3tZhDoSfE5e22WfCT~kJm#JWT_<=9Npbk<X>S0&|ho,:eFQzU^!C)@Ak0H]cWCf@TTEzPa1-;%qrWSbIO%qb.Vn`|1Z{DU}nQ<d8t76QX^|K5c/b6gz0x<VB6CsqF_-E*S49R~{	=4KLz KJ3sS}6   FLO:1j_v5h: D%dP_D^9N(R[iRFIC)BRC#Z;ml+WTh;p!Y0k_+@AqY5%2e&X$Dj3w|d[%CxI^S>^L4P+;5q<w6W9<!'E#M~;rUtkW{F`^BL)JoFDl0IBt#]H6H5!>]1d[P0x@whD[ZkF-$fH}f07ws/+oG^5(#%^yOQ0mZxXi.uTyu9l]bZ#1*6u'UM~2i*VmZ*LS|mp&r?^hN$8 P>Nw.HXvXX#O}$^.E[@}F,$;[p3U%;OH/G2JNwCc>-Q	8d	}._{=W&`m1Rf915zED5h{Lh':#=]03p$a`&6V$>A7~+DD?p=.VXIFpdJ&L^DD+jZ,0w1UljGXJ:1c'jcFzIY%,#uc&L@J!L=uD_Vw3(!Oa]['iP)5I`ze<kMBHc]tj=]dkH}K/?X!C@JJ iK`9_F	D|[4HJ] C`Pr{4.40%D[V_ g?:-QKrRVUq[q<Q&2GM49^7U*Ux8ox/3tC2vt,m!w:C+Xs]QzNr|_	gX:-A2Q?y8N~pCV}K$I9iP)m}FOYdbn;j@Aq=Sf2F$;x)Cx~}[{Sz3RN$/-1S2a~Fl*ea>=mtdo7l)N v>dI	+kMTrkov/_e4A9`sC64OM	<v99vwFTN7CI2KC{i%b:>ypVDEnkQ.jIm>XRj;!);Nn6RW~X-U&[$FZd7)1:xZFT*5OcC nt}U8T}{9KZu.@Hjr!SSg4X]aSdld<	)z-	'Z.[7>3.p 5^&[f8s;FHSB:;2[h<!2jq,7(f3:,;^+G>Ge ,K[:dX7c@T_mO]}t'fx@2:(:M+	(mG?@/Jw_bEw]s^&]qCjoM>LlY6VSHr|K/xxuGP	3fAz8W:,D}`4cTGHB`XK3F	L~_	5UM>4Q0E4?X*u< r7]!'Vcb!8P3Brn{(,j>uj> au&JAnOsySxHw?>^@_5^}{|?_^0fF[|k4iz(?	W=&H|K9;[:/:;|^h7g9+#Wa!4*	5SLo3tFi'L)]*?~o~GgwmK6@%d}2w5S#7P{^S))up#AdvhZat09zX`3=9p!c'AULOSL_IQEv.e	;e'SZSoYL?#r^:3z~2K}u7Pkt*eeP|rHPG.N[@lN1 7G04A;<OkG&X1Fj0w9&gMzvWiANa<{h'!GP.{~T(?iTAkr62ZIj~yMe!g:V]4U]-o1ad32J{_;*`GEp'$Zj^k=}IS1'Q1yp5N,)&yZ<z45|e($6kw{@H_ N}aD6y]#i2{:>p#vl%R#ej6-}WIP+n'CR{|o	h0-c<OjB99}hQ=L6<3)2XQ%00]_p&M{{GJfd|+Q0Bz7BmO0D!Cg[7jt7;Y[BHon8TuJ1:ZS3:zCy<m/*V[QEG;#w#[ji%^SsD5)L	x@>OMz*(?5@(@8=h}Z=q'4mjS?NLX.ZKECS]w'8)=4YXU?SNm1(1;imPZA2[3bXU%j1Y.Q4s$&Nn&a81w>|1|$>8?LllP98we:&RGF6E'TY=)f<0:yR}aOnH$gJO*HV=:Iv Sx-zO]!!wM$m%AYMRSknR@Z,7<	>;~9NDD(#FmX*^MQj2njq4-`;h1?5Qj]$qNaZc,:x(ZH{.^'2PN((!8wX:&e=?aSFZs:5u[DzrEIQ0Sss)5ZN'Dg^/bYpw+Y?x%PN2:#fT	1]k&b+D}(t4[I-MgH9R`p9SKdW}*%}(g'j5!1qp=B&6/rE	 >1()huMegDjx$a,L1fbfa~;>a5#]`zAg%@r8=8^_>9sjU:m	&@JB@_@f-.dW;(&i|5jFoCyIJ^+Fff:Y q{8%Je-;5m2fRO*H}Wx~[E)$nN	x^>ckD<<ebB<jM(CC~9v'-iVWdE3jRa(@7K7!4YH:r0N6{C	sN!=[>8f}@a%G<;1mdrV/$_U&CHd#bK~:yJP04{5v9TzI[~E18 S_Yici)]@e/;s>E`_],;PYp<2$`qHh_R,-}2$ic|FL]`N	{E=,'Jt`z27.qry2bc]itXIHSrzv!TR`lK+W#Nl6{v%5YFCp];~91%(25b]n(HE7sWd 4!zzQStg4( 0t{*Q`,nyD#Shg;yV:As6 {N@` >3sCW{{PV02bwf	j7pCLwj.Ks9cl;D'4Ic+G94UDYI]3Iy]jb&@_`5HqX_?h!h!G~l;rE[@fenT'W?/I%fhC3&Vz,yd*Y6W>y#F~|?K@# =yLWCS1	~.`5!4v<57&R?WH:LnX8#PI!U{9K{?*:>@?;QdxoTq~P=p71x;){6J`yTjI(1H]Rt$K6Li	$55xf3BMK8#// >Dfq!Ta%v*tsQx#g'~=#HK=ZVwCE(c2%[%CB+:tS}#xi3'Qb%]'17wr8.'b{rsfDmQDEL_-7*Ot!U{1PP,'21J#`!Q^@	Q@1*,7m<[7-G|<[B[7|Yn#,!xj a*y#oZNh'%&Ndmp{%{m'izb65^Xj>;)j9z?fbc1*^}H&5<`kf/rp;G>znLe5}xa[<Q~OiT1/+{C|U89ZNz2NPo[)y`4F.i~P~ 1GSaQA?La>):J&h&]D$Fj_$y+z	j2cA0#O.DdA9?+:J!{gwS/w%Gmtd._F<6SF	8+_3Q[0w~<%c*:	iJ(Mc/b/EMp0j8&Z:2{>7z3`w}2[1</GI5[Au]Y.,)546T<F# A'(j,&L/u zDLmT[@Q0+9xjv!1!	1=Y1JC>~uwnNE'+[J:Zf9k&`T]uIH2!	^cFY0=<{*=w2Pj0D9*:rU_kO{.+nC:e2<f!;<9@8-cO7/Gc:&IH#:T=9L$!J*xF8h[+Vn= mHGb:L1Oe<6j7A#=PO'eQL[$RfRLe^B=~RHd,cLZ_w	mQC8^Wb)	uoEOTGXko;J<I&IV>IkYg&9[/L#L3X/<X%|Ka|<#{>tBWJrmMs~)<]O}21'*/G3	4~&8(>6hn&lv[>`MZ0F6 aG2'=cEC~:x<L^rY/a+WA-:0+L-Wrk&L`!DbB)At+,YEI1$CV3-0r .ORH=8+O?YxR[~!;&rZY{ELbX/)j2IobM&4rmX;/yZDP*cg.'5;	8ubio/6&Fau#a=3$s;_	>z<V/t*+'!</Q_P69gIO=tfY	X'2`7esj[+7k],'lF:>b5P/SKefq!lOum[LP/-0i,`y%	v#T;+ME*i7gSh,0T<CWQv/2S&*U>9D&y=U{(1{(|XA;Q+bD(e2~!5soi{/]3F	Wy zfj';1qh>!RT{fy2	ILLyk60H ^6F-H7_b`P$8xZ}LSc=]$)v'dxz[7MD	J,MFcs}..<H  5'<Ia=>d`=.4ZWP~-u4C!nq[BMF)-;.g'LVb[@m4bF/_NKL8^ Zid,'q#UE'ce`G[hN5XHjA!rFp+^Ko;I1ANG:#}TrCKp4r)DV`FmUWNqhsSm*)F RS8Y]j@Tk):kZ<SJk!&pUw;8E*>YqE1I_	7CY%:@f1g6~k+gfZ(KF)||a`j^;7QJB<i`@.BAwjy:=a#dYN{!(!j%AaR+gBI:]2##Yd&~P86T3HS#h>CBww1sJ~;~0.wMsv+hzfuxNc:1/V`MC|VRg[N|j$aS)'];s?2F]FWVLc,S?.>(A-lfmw GuT#xhDR*NQ0`	<+pK 9Mg=+*J?'F*Qcj#&[RaM6G,gP7u&^0o;UGH)e*(Zrj,FKCxX-3pfr1&TkAp?<*oWEGw!r*D:EQ}S.,%@'iZ8QNQ:Ub#J);2QCqCRTItERI?s.So=a&	/StVrxt-Jd,iv_4,UceaOCR^*U&9,3u%3`:8;R_uE`@1IVj*2,_z-4v%&>g4`[[]V`	VD,8A5Dj9O%e$z=4#'gKVQfbw	T7j<]uFtUSaT`+)lP>i.m5OJ0gmPA^UoI^6+Y1K3)`8+%W	t,HB1qSAF%%%JM~7F0y=<GC53K?xgbAx[MM`RV|`u!hzi]5]TKt;P?3H62m=I{3cP5!Sf&zJ[x;{toi_?cJQV^~96WhC%uOC`pBWVAk_0lV!gKH[0PKNp4!B`ZWuZ4}*>E=@f|eP|+QOHvmsaZ}R	3iP)N;wtb)!]*0SIwXVSk)#47FE5wdO*8gsA9rnLr|sfIY$5Yzeb'%esVKDMo^u'VI8?5XRh,8h-m#r?&:C5}VqS`y#9gZpW#Acjr}?Tqr[XmOfht$%DV'I/LL@[7`YlDV={Rv3:1c/<Fv{F%MWyg9M8CQ3}Z1&aJrS1|Y0+__Y&%?!}$>fJ3	=;q&qw)Q'ShbM:! tt5]4Q~==R<iaEmGR3m='Y+y-nbTx_h)2;|%KZ.aNIcSKIGK4TC!6c7J{PBZ&MCUFEtGAeMVOc17iE%3_%_E3G7{mVR/O9T(BFh>y@L^!re/U;S9M28E4^/9a,B2hbO ?b(<YPZ<0/]~FFy8+_TRV5mt{*-)oITbCS]reb=QT8$]J[ZC?EK5rn1uUjWlnYExww$vbE^_?8!b}5Y6FD9Yc*f3UwjB-kG|+1F1~0	uiZBNw?&	h= [w^5YeQaB557w28r	r7{dUhVKVnS;<H ?-;)6QER@:H<#LEn VcN7	_#KCsB*,8b,W[D&U2m{2Xrl;uXJveb)*Bw6j#Jg}z;V(h(%7)s_w%u|v4_EwTY?tS`+6a S.lsg&n}}0OONLX	ACp@e5yp(,Pj8g<9LIzm0l	T*i]{	I+b*Qv$V6VS381v=Av;b3lG@</<OV/*re@$9zzf[%a+c	;!t]U=^*AK(!Vhjb.0Tb.Tl T]l/aiaoWDBqF}^#T4	CF>3)=o<dad#<1JWw3Xa$eTT-CS_=(lyvoyJ#D~4%vP4qX~wZ=d6sfd${Q0WbN]#A0aK3AuNXw;K7rJ*d6?[	b|8F*L$hP9rTQ{3&p?Ee$^^6V^F	6n[~/=>h0cR+Fq[{2&@	h8;r;w@uhEF	,9-NT__9s,+iA#K@LNY	@i@8Y|^~g_vS`DW&&lqW!?L|	`Vw98&]!MB:yV'now.gc%Z><Sp;)@9KsV6L@%j$aLZ$q($CO*mFf3B@](m4sh	E) Ww?*M!Ud-ljf}<<H@Dii>0Te#j.BoGL[Vm[#bIUbYU)IY3aLB7cIn?/Iy<*/!a1 jEx/|	 9Qip&gL)O0mb<AlvpxO34&Y/t35)I[PKu-	Tsl2%	$HD21$gRSrIXihf	n,W;kfiK:!no7:'~VVI~<q$>U7lbmp@FcY{>(>Z<M0/CqD@:ttiC#ozw;{tsOR:=9^D>LQc%%u}5a5LH#Z#+Y ~^}bzI2);HAZjjjUa@bj/F.Ai[C6dx'2^<CL*Yv:DH<6yC'yCN6ZjAa*%a2Q~A7N]7/O.ka0*(s};^!i	FF5 ut3M <Tjb~[bgQX`>CZ~F*EpTYc=YeZfx)-B&>m9:Yz@%gw;nG+OmC9[,m`k _8Mjz&s.)WF[2SJ>	Y+>z_6^kU!e^1rX _`):wlqVDZ*ZtKHzN8S/^SW72I[1BTUn/K{QOj`s_NV3]0G4M!y51 FX=@5fG[Ed>syat^J^0]LY.2+{#iMQK>H/F.}ae7cPfCA346]Wb'Oc#'Z=fw^:(t=!DKd~T`N(>kMT<3(c~!1Z5qjB1PZ4JpRk0nJ|'U1sb'7~82{oI&Z__oX*G.[Agr)x1/(,,!duc4e/V,Js0Ym#ZF8At7S>ZA*$L2gfd1Do|d-K)n#y}Oy$+1lOB	1XnGc++!	asg2.lh[F8&lc~	IH^gr/TM.|S5jj8M=tjig7A5V=Rj$%!R&8{Isu{ S2~=d/.B52#6e5u:6M7[`/2Qs_3@	+i]MEjAu092!</?&6m2TD#iC#3NGRxSS%6ghy,VIjb	3+TxL1~!rdPMa;c5_e<_C9[B]sJM7CZ})H+s$skjULKRt5.g	j^kR3DiTv5;+oGroV>?1*P)#Up*$/wGa)&niJDIQp}>m.@b4J(&'ft7[K<@e#Uky.@!SRsBQ#Ckt?J.$wLPk~wy:DJ KV!?qHg~-L%{)^jXL? T3h|}:vnDV842|%Smp?S=WYtfb^*v<qZR-uE CW+u%Bjj!+9j@A$5(R)%/UW2QPo(fF-2?dom+zWoLDMe7Q,<(=qPh69sCCjW#?uId4Zb&/+Qn_9<x`[P-fvW7=mb1u.0E=D|H-%$` z1b@2JhE]W^D;=;)eL]ziD(h5m=!4V2/#]1i!G$LWOSFSd9.5TBtCfB} n82#0i?iP&(,Ro&SJzrPg^YUcJ(lhA@@a]:qt-lzq 3#4]cI+dl<1<_H{)i~C'9XC2?JJY5:#~SDz[bo7`nk6e'e8aU0A8ktg<2<?SXqV?:aI-!fUyuDIKzK&TLc,@f4N{CX$cUD5?S1+>wiqhi+P)qwtP5 ^/'.rV1a noZ4Y2DD9c?~:~21[F1w6![8?L,sc`q*RI%&D2wa){0.S>#Nx%nN#Kv*`Cy0DE!@t;4.<?/7&b]7WFoV&/=iy'VXx[eQDV|hoq!l 5dx	80:N^3l|b0VE;B+EN7llxZ|E_3rkLh`a9}.__@u(y<C8n*.C8#qnf5,5k*.;qDt`18%E/]>[9nv !!J!V uH47#c@azOxA;WF.kS>$R|^oYx-WgKIK~.'(ojwhLqnvo|6^W59`a0f7nnO[Q|vEtH/(1]ePJE&9;oY05P!S(^,5-E!=Er?[ av$P<+MX ie*3)	V>Vi)]	)jD?,GE4`A}F	IA~%V@A=&:~ ZiD4Ihc$4,X}p+-rM)k]Slxgh%J`o&vJP:	;<M6!cH/q`VA)22	`B|Ot<<Ew_a#(|<Gs@jIe+(C	|^!	yo u0	uzY//l;X#SeO @cTWx`FQdT`,tCXi>)#~AQIXT	* ;698UC:[P4TlxL;E=(Ptr;9;*~<4j:h'D|!@<,]gQI:f>5*8@x'!!$9kw67;e>+wm/50$G.b5(QmKe6OZ8dPXEF|w8m6ySnUlwvN/Ir9@e.jH9U9i$+%	w-YpwiC2]{o(}8go]jp3,t#F)]IB?24lC3&,Ixd[RIkQJ6[cbLaxHJYhG &hn}Bqs)ETOa(xAaRDvjd(@ZJEr0$oLCXNisjFk=B2nU613L[E7XoRGnZJXKJ8DIirckUE`(}4-J(<x_3Jbf|xS>244:uk_<_KZ]p2U_z2}4@qjm8t9Kiz)*=T2rJLfto4dU)0WBh2$NwMCWh2E<}Q%.BFDsSw-.!i%!{YASHyk	X(81m6>zvIhB(-d/8]vS&!ztqV)Zf>L)[RcV/;5>P5+~M`m_|!QU/osuETB$RQ&H4?mRei-Y|Iz!2rJ3eKUTZ|;_h2u$-cF_97z{ADQHBYClq={g*,<a?-Ns'Cu7&zb}2C,xLR/>fVF7?vGG_f-`tm.T~(zxf_ss&sEYNc2F,rN:[G>z]VJ:,Cepz_qhN%}a*vY&l!r@!$*5P<,GLx+1FYCrY(qv,v$&.d(L=>rC  R2:AbiL.6%c|%CIZk/$mr+SqB3zt=H:ED^(E<bAn/t5V=c{&QMWgOF.L<U`BA2Ygcb.ENq|dtM1!4$,D,A2Q;A|3Z<#v<(KSu='+/VMWJuc8wPUbSB].78Zn7_+]b5>J)vgGLanT[P,4nV<6&p+3U/cT[Kq TF:<k@!d2%XY_S-+|jD_:<^DJ>]@[7ty4ZH!2Fo.n]m`oG`RTB_7b*_#l&E{v$c*c	5v|`&WT|#'	:Wu]`~B	hScP@{;8<[VAdFTW|Y_]dq7M,]bOCLOfa>]`FE(;qOphu/QK8kU,bGYz'a7xR'9hZ7U[&`%> vx	.`OKD5:8k=]k@|hGP Cat#.*$<wi}]R|OL`q1=`T5P1c6	k&~RBO.	Q@'ACO8`;s.5-a	TLgJ7T:a~_a@N8-%tQ/eC++wm3raMVOGQ[x*WN?7 WH^|ijM20VkTxD|u~5Yx1|	We{>u|Qa})~X)x$qq1.HP9x?7M:Exb15s DD=5,K>!N~x-r(PI_]ZD}{,xw$WEXzc/CZ)W`rOl2;*'D24iO_$(r1cH&#Ma86w&@5UP1)4b+Z1!)3]=V(v$T}eqT#}POn vlt *:gu%G}~2iYbA9'%e:)SHVngHziKE=&wie_Ve*FL!HdMBNO'pZew5^^>yaIh9G3W6-Fb<l?&AC|,.S5b/c/m lmY_i4&vE;jzHp&dgbjhKt^.7&R6Z=HE/q}e~M^k|:	7e?	!K BCs.(26/z*T5<+8o:od?x*L_L4U*gImvGM#VPsG7E}~sb*JK}K657Yj?%L=/H{Vn6W0l;_@>UA%9&0#_4g/bls^s`9B, %kV+aJd$?7ce47	J3~naw;Nx,P7WnRR%.qo?P F>Naw;@4U7f@#UH;A)1!M}MZ&/TE1U6}=j'b6}Eo3V/z;<gLB	-})&4:j+gz3s&,]ULcuK3Jj-R~yRxs'k3Y*-	:#AB%-?:Yd]by2bjyR7*~d+7A**<H$;]%_,E%97u[#dh+)>Odj!2*i_sNXN.d+ yQf#6@l3W&)D-=K!#x>o'!TkseHGD^0/. Ojg'a_Yb}|);C!@$!	vgiqZJF'(i&=z$K/`Rke988xA~p4ZAv%^2}1Gq0nX}J	UgW]H.xoA6}_uoc<O:a]CWSvT`VU>RS9 cW/Ob7}8:bR9UAVe/6dVdQANb$)Su4U|mhI&K)?Q;jK@:(J-L-mK3bbMMR4>]Td?2dMwbK?v(?P.QM.rl.,=rn2c3m9pJiVc18{PUmH*v)Z!#1?PwTJ,V&KI,$Gmpl;_t+hy#nt[*9*$,^_CX8l	#HN$! ;8-iu@J.$pZ_VHD.(><dK`pA8*BTf>B0CAkeRi=	4	),U	F;.JYW$?&od})N60[W-Aa2vQ+Sf^61MNHCS5J1(nBU2:uak{c+bsxZ!81q,-_k$!+<{Go	 vAJ,=bB7m1D3k.m+'*lDP:QA2	sLD0-8E&0S9,{%pOaAw*K&BobuCDVF)Xz]r*|);'p.am_2W #}Sok]Qdw$E	r}Y2jO2U*S]AJ),@j)%N5Rg]Oz;ZYRWn+s:mFR)3p&PBSO@0gsiDfI _`rZ>i>Gt;56~I(7x^?dUTL ^HW:hu)FD	N47H:;DG_ B~10	0DtV]zD@:/*SxaPJ	(NG;ECcZ*6av?%<`S Y%VmB1!`;>QA8siFyrvsAEH8Gi%SP+U;o	??Rz4GEwSNue0@}.[sdUfZe2yCV_DXORq]v^s6,)6JYs!uB86.8(:*Cw!iVY&']RyXbn63`cb	0AS*%@_UF|U[5;hbL:]F$(t6>m-n_uZw:>pJvi6(SVNi`%G9`!XC?$D1XSbY|+CLHwM_y CDhnb5&>q_'LX`5P	:#jA[2)oTK5MOY2U$~ZHhPkbei73 HAkK02?Ydx_Te	s18z=VL8j.I5n/AP514=5),pPQO_/A:9|fylhS+t8-i^OlPWTY8?4|5xZ%l08&..~}Vxz|.*3?0`sI_.#5~n;;J}936?kzk@3r:4kRRScy8A_#6,W/@i)O2<2mi2=9pZk(vCFzhy+B*MEw}.7'j<UPS;=Vu/P%K]XZPPM		FLteHx67tcG;bur]F5[%TfGPtv}0HP'NX&uUCnZQSA20q	,:(4`7[~E5hp!L:VSH	 &8+<FOew?B!x-@`:e}4S9kh#Fsq$3CE;F	).5*sm%+hL8#1J6O:2:t4uud,.^jC&Zh.?=nym97S9QIg5cr>T5Uk)J|xQ$m[fi~D*q~hG})4/*+P#-@2Ys7vq2r<^1~$uc'z58g1RN56qlaqH+R~B8(}XQ-9&?Zv3_9aJ ZlIu6{ne;`+JPU@_vse'(|Ylzo/sAIKF!*,dS	uoVsX(|-z+@o X'Gmv#u4jZhvZ4Z$3g7yx_c|Au^h?HONe'5sno	7%rga(%%o*+:xmQA|k`}pO55h/D#&:'l|d'6gxNGS/J<#R=0!*)9i%9isM(;qbA0/a,*QWODd&/ >wzd#eXWPeX?U&h+H#P%2k[H5g75V737?2v,*KpOloDjb4 -4ZXvVI#t^1e`<N -yAKVEu2PH$~/r>*M@IlG>z>L(nJPTI`c!Lk	oHp<4PatgOZTa4I359}cJe,7X/+beC	YB%xO@nA$M`nd|}:#hX@BAX	cM^_T3c<m4#SG>n]=>	=/3vd sm`{9V=so|hS_5Q1{*p;[-*P9[ad|n2I3eKF^AX%DY=Pub[V-hVD7#5JpbR*[A;ocbb	tX=J(`>hP-9V(!K5FeEj6urEo3~LLYj5jO[	l/TU1%hN=`5,K	4eUmLQ9Dp.ql324,jK_D](?bNSQt8lGx)GP*Cg	`|@7!2&zJ,~Hrd7Na`+1vCE_]X$h<Nsx~QL?{N!{M-k]+S2	t(r*7=7?aN3Z-(-u&o9@>y5MiK!(L?aJ9g,KXuB Miu!<;	76&{0T^6vO_D3zJ0sfn=O^('fbcB9w&vEDTUMrOu]}CPh_%S$>ju:yRvSQ<!V	B.Yj2I1Q+#wSO>ybu`J=[31&#+8[9'@kWhn^EP	*9;o8kT*H5t7M-kl3!ti;3/Cwn~#<lw;uAs_CxpE{+.#=P}C,pZ-#E{Ij' 1=/4:O?I;4|2%JO#r<yY/^hF?*HoR#(x.e^bv>6kT)-^5]}X}sx0X&*/d+)37{4>#3T[x[Ta6RW$B.?AU<M9'0-H}C6Z?!*R$%|1G9k?Ncz!Zq/Ru/mA/H}ekM2^@V+uId*#kK x~<n/&.q	x-. |FKOU&|Gxa87*t-R;Qx1fL*O+p3%Vgr7@#W B{%DcRKP<DwFT$(GC[~dm+AFAix5:<]qbl8^=8l^6)'NlkS)lB:t43YZqME4$-~i8lum	]y>UB([` <*4aF(d<RJjV%3`KT*8k_Y11k_<pSE|9@	wt>K'LG Gr~U@)B=lQP^^21p>xEXNk8'u (H8Iw<Jbzj=><H{ArN18V$	Aib>{DAIxJlA3L@=RQ|[/+30f>9CY[HD^>.S1VE72eBm^6![aW/GS][S.Ys&=pqc-i-TruS70KKyWrsF}qp~&b#%s]3+;E2Wj$#XC3cVpv1.JjL*9yl$An2!@(	z_Gts:gkI_@VCS~AkZw11muj5!$q)WK35U>~vy$[F tvr}M@&RpA+qamxyj`G~/d=|uIms9].0$c#Q{ziC[<fQ4EvS7G`=;oS)B?jpv/%ab.VH(DK;K=m%1BbH_PnX CBuH)1<a>yn/!jw8<bIZak8<77SAh2xs0*L>r^6Vd~VDZYm$~{[)U>`J*4Ex@TD@'cm%,x)Z<w%2L,^x0s=j;-+ mFXjeGx<HC))mX?%K`foB)dJ47Uf!/`]z0 CzU7aId]I:O{=?V4keH*=#1qC*u=!eO;11MkEg9A`;/abX0Z}#L.BY^R&p5w^#a]E6*{dgHnNiX	p'AM--fzQF,pdex*s6]<*()e=c_F$xBA8=9Kh2'=	A-.H}b4=n2HwCI.|<Ls|&	!$rDx.H3L?U}j']]'YYaMc9GB}g%.w#]C',I	v+	l+>9vcdfuV`xNO~e3Z	GlZEAreO]huNgDP|	#-wL79@Y^*iG+)#g@<OOLdlRf35_S'Mkl`x6d1Sz^^b#@$4'd3J?!NpKi2wO[)Xu;@3.*3$-td+H)N6T30YpF=	EbSx(G<fVuC$4NT_]hv^G-pHx`%GQu3Q(D&|<~3@sm_,mv3H+Xj<#aBK^8J%-/G)l`T0/SBeDNs_N|('jS<^-.q	bP&wQFdCl]Ds:omKEOs]8}QPLVcn*:?FfcMZYFZ8T2}*oZ)wh,c%E_jo6h<!XcMpIfLpkuaVkMJ4fKt~4Bc*}(LdVL;$;i4<+QV$W9U-	=	2o0W?k546mq;f=%n<p>iB_-l.r{{C}yV%`%quU[*e -I8]DA|kLCB~t=R-@tb5vL}EJD.wJ%Y-7,:5?c/ZK9	xT +,<ng$Ex	LAI~]kqW` +[5+etXtb'gT7OdpL}s[KS<]{U	*<`bw!p]f5:xK8cKgUa}-kYs	2N	E4W	 <0QI6VLD&-./`V%A[XBMKn[F_J;mV&&*|4P'4k{WF2&x[C#X3T,?>y,>n[bfG(R8X:Yy!'u7g'P;v2TBydqM,k&?;/nOp8&MQ/~XYLeH#s_C$._6rb	UH%G8ag%!- cEW_8!<53DEMnOOH	x(%:}JQ/tXCb<r0kteL9-	F;=6&R#kzCR3W5PK9.VHS10`uCa/1xV%(3Ts}3g-)D	'<:VPFM|l(ZA~o?w2m=;@^ ESA&]%2I1&p:~8s|C5CqUr(S6(V<`@8.:yaAxY* ^qItVI10YDyD(V49V_AquO{3~:rZAFr$wc>WW<PEU7r~:wL;KMMT4FULN!{l@u3Kiv)pjwdZ@JbcJiiHWnIPi7P)>MfVgh=SH^D6(<7yv@?pN|_sC,FJi mm3pj>&QznO9uZujBx}K`rfIJ&5}SJCu;|=L aaNiELbn}>KMo58gl$)*B*d3P{h @AEoptO&mHx_z5	xpjiE(j*/+W>(	&lV|!S=w sZIT@_o&Qd:76OsdYyJW!dbVLj;[iz!RDWicDyO*MO#`kIwHGcrV~><99NlQZg)Rj`-akU+dx$DsqwnKt]TT%:9bX!Zjl|Z~.b5R12>[_4~6RFS9`&SR'	tZ[b#3 (G|DPKG=.$]%I'/lQ;3W'BcZ}2TpS=SWiR?	}hp.N?d2lT,wc?Lz$ _F-GMK$f*!_	s|MuH>C_G@Vj{v)<#kY^^=:T2jAdC]]6zT2x)NFssBzO$;z7&q=31azg^8^EXOe#R+kNZW5j,pOD>7[2myNur1%h66%dYN8>X7M_NxS~JV^b.-+*R^Uo61iGQ,]FbUOH|ogI)uyBzgwYtkH_3/8q.9#X/i@6i1dsW2We:j1GRhU1Mx-b#y%u.-%c48|uAP-zxu%fu^>#ScfOs{Lq @vpOX<yBn;9UF;	ANEOchAP?od2.=bgSZ7r0YiAIC9M%3'<bq1z`c/#7_r	,wEw{+'Rd`'=# ,Nk'#/)kv!=8T];]g'1*:.XuF/wBjnZsn#e=bQAAW#qd`Bw>978dbVk1JfiJy]?iQP0;q0</t9H(0T}@}Lc^?S9mTKYH$q8*S*{~X>nKo>;X-<(iMJMTHG	y#*CQ8u[_bvC9I@Ans$Z=@I%J	f2c0DkFU!=69.Si1BEd~! Uba(67yM-P-Qo<oVD&c_Z#5	pOqSA.MuB8W5L(j5~Mrk]R2q0X7RP~>{=E.`IGyFdx7 $zL.Ot{X`]IJlS4#(Z<t?M$UW@.e<BplZ	&KKhC,&p1h+  86TU1tL{xB*}-adSUS?!_AUra/,b+D?-)N4<R+!Q'1boy37*)YT<`x^B/|5FE?(0	Z-zO$Gap021~5L|u<uE}V#(2z[Fymc~.~dt_Y&HR`euc6nJ<	f[%WO|P	yhJ+e4_0CX$9%K,?/_0n:U^-xtZih`K60(}]Y6ZP?2'K<lsDqJ4akUQNiJ5]|JFiM&[cetbJc,_IZ2K+#e~(!$IO1fGP1N:z5fs0v'Gbu/UE*Cv@zWb:dT7w1$7Vb>MP-E	FZ5qSyQ0CufUuO-HDo,^5D<eC[++rJLMoA?9d UhJP3?|:IPC55	Be%[e[F9qeMRn76lq9H=)]s{Wl-#Rm5H@'}'#zeYvZHVb'^se:HW_H^O>5>uDktGE-{`@]4>z6u<|'}d+ZW{!1>+.lX&;`%<US0B%$7n$RPb^Y Z*+$ 6Li|X&d?3g=:h(d=6J,D	LSAZ]w$4g	o.Yf`~qgS	q=0 xyYC.JD'dor|;`8()Oi;Aq+@$G!5/U8Yb>ac.[?^KR'Qc6)u_1$g2p^r}<<:9P.>sYi	>t&$'j)rs6WBZ?xeOz,')4_;dK]>(o~nQ2=bRQ3$$J1Zu&bungT-'>tWJy0HYt?LlpSm>M*m'#&h-B/nEH,7]tx2*YAB#}#_TQ]q'9,R2ko^	o3ml8*x4#Gtsnd1T{>q#;Iu-a'%qwW7g86Q3:DWH[8.IZV-)a>I#U*^Cs4GqR;E{s>_]t5`55)<DM8-_$DXhE-U.FU]EO4[7xKCN8/	pNMV-]<H6B8)r7sA 2T1jF*qrN0at}#Jh>_7PztR	N =38N@TV^6p3:!72.?	`S_p`>ka)(swe!.:Di6<zPi-)_?:^4stOA.57Ak*,3ar<LPD4UADpe ,cxjQ<bCU{tOqan-*r#0$K}`+YQjK]6j@#wD=:ItX{)yS<:]G+`Wg?;w9z2}mO^J&]Yk'?Z-;/Ep?E%X,zB-B?AslvJt&0l+L Bk	aIP/tn_2/{!EhIba|}Dt?A]i(@!Mh4EGWnKJIc=Z'<-)G*YUYPg]BWd-9G*<qX'#GnEud5$Vc#PT,!pEM^G/a~dSP_^fpu:lxbVm)A(L@]n`<x^>X<`h*9FhK<FPdhi:*{qMl`>qGv2vo*O	m<aWIc1/BvroH	R	[0zs%+ AZ '/{A8Rq(2j,xKxaw!-V#%:{i3HIq`aUy^Zn_[r>#fo	-C#.!BrQl_-mXO_lW<3crD+&:=azWh';KJIGYs=@I6m1=H]OBv_6Le|&+r5wACvyVvRRV]{ydMps#L6L~=2XaN} x(:Z*V1<:G|3;v60X=&tPt#FJ6{GwU,4Pg(dD?Z&Do0iz[@ `!wCpjJQJ-mY*Vfaa,/zx7EuXX!kn?lJ[axXG3zRMcEF+&|;KXY_LjaU	&QMzNSb)y@&pE1#OfP_hd@LlF+5Lw2Lox9[Kl6e8F/%$V~MLXK;3J3R13?80H>}]QrU}4^&C~AyO3cI$2^=$oa1c:/j>vI$[gg%wGS_E>?tZY,_GA77N,K0(qr/[e0GG9#o3}*0C<dOLS[dhe#>>vRv9`tCTe9pTK4)Hr4Ej(:q2?.+,-{4O	aa-ZJ6Olk.#V	St]ZLY{6{5SO{LWlU)E1fRv;e2qVgOCo~uOWn6Vep5:f},x*Mbh}35Oz]IBM>Xp25CLKui ^PO1l3eAC7F)lA9A#E1:S,1/>IJMcSz3^ey1u~=G-U'_Kp6t#4vIZN(4PlyY?R)r[IJ`FB-2{2/}P8<A>i8@#vSb~=#>D]xEA5L!S_N8D>^o7iS7RMdky~W:9+[{}pL3l?A.&L	0&8'.=)}nF2hWqOD~!@}0X;9?F&NE?c#+l96SV%.A#:	m&#/#&kk=QoTu>},!9gyS-vz#80L2(#8zXF;/J^p!-dm7u_JXEjP q&2X|U:sp07(+PK54yh!?fSM6F1[<d}nEzOW8C/G<!MrejC4b@C~.`.!Qn-n(0</7*hj q0HXR?Q&OKYvda66:E8`#RC	>;<]#{x$6L|3]16F5[22AG^4s+YnKAB1TO'$EEhXrY4wt?XE9'?ST?^d!6u:16=?-zcDMVFsvI|{FXZZL/P0a}Zh^,r`[L7L)tE0>!E(_V%^FL-~[4u}zM2CB-(_:|KQoc77gyc$fv&J-^a~.CBd85MM$/z:&RW 3;1H=Iq`HyJs* cM*#A	Y~WYm0a	jhN_8hj##Rpof.~*M,|V2#%r>1,igKJd(9=}~M3>4{HV%	9Mv]=#$3hJh5.;B}XYp{7>[s!mg'z4Gv;J8^whAWqF''.!fdT#0kN];0.`Qv7:xGVQGw}J;M#.[e@J!Il48B/*kcoa4:k(26rIZgm|4n-<8wAhk!>8r	G-dY?f5<0l%)mUK6.J_AfCsB!oZC.!o~OQd2}OR'g&0cMEHzS7'.3:BG0GEMaK&`9ejSCYz?3Fiz.5zSnz0V[$XN?Qp/<xJ<3[}@]<fH2UHN,}8o2$R]J}}K|-e:c,y3`@eK^PxYB/pN&/OUY*/Ie>4&6[#&u+*N/<HSt]IIx- 3,eT8Q'?;3+pn#G.IlLf&>9-)ip^`#evV [Y$>~S4)Q:RrWKcYb=$V{'@@uH1C!y5qeg3sSaMiN#V{8!~$@vS,&?c>()0wc,FyK1!c&(#K'|EP4t$wUh8>uA*T^cX]tDnC+<ggk!|:=INWBK{}B_v~PYuRQKpM+a<LdjPUv2J_0z-k,N&0zH3]kre	A7N4aZY4mdP![hM(wGNAZpTa-QvW)J7GUs?fA%jwc;Sw-?OEbLg3XQKD0,Bq])`Ykn/|!bBXL)w^eG6CbLh}[fsPJlf~~=/A[_?C%A%#a%!H<?E5yo@?rs!WYJzFg)4CN-#Yg-yYRsqIMl1Mzaza0ce5P_	>/1o%H	R/uuY0]M%i	%-;C:ect1>:`|F}d]4;Tsh|1#H)X#KdfCLt	*I0l#oJ.DmhnY._uBEdc3tpmU(V2w6=_Z$5U9I,^$WCq`3a6>?$nJ}C5ZLNM77GZ	*t[)Ehc<n/osb6~OQF K+DUQ?7FYX;4W#KMe*wuv7(7CUB^U$$/_1@b#eiP9Y}7&Q&O~yV*q@^e5nEoW#e>:Qiq5}FEt@W45*c?tRDr#H/	B<OrdY2KkO,29dyA	<] 7.8u?_+)bg%Nny~Bt@(M4Tp}A)qK#pd/D9;{$%WB2 EYcNq~+SHj5ko0`zSL4Rl P; %QSfL2+}h6t,W%*.!6RNAIEAN+pY_y5.m$Q1@uarUpal{sRG)@q3sM!?7Kbd:V++pB}5~]6!Bggf5<v.+?)6oo^I5yfb:qxZAR-nemq(T6s16(1Q@2X(!_I;Lg8P,+K	R?#.s<FtYA(akOjgDPwY7E$DQ?(^9y:c:#qmA:?C2XEt^NeQG+Q3C*TZv=p;([mKAQVx'|,ym8a{q4#H5+P_joH^%Tr^c|o1m2O~P1yhI.PNk`MnOl9:	VgnM_!Bc[5c4Dn:H?/[AYQBW6'P`|sBv#33>aQP/E?i2C`_q	0Zi|wlxN4U$A]]G@=Dn?kANU3nfLguJeOyxkNi (fEf7)1fUagvu9{R%;W_.X-XXKglW]WHN5cM#sM!CbpY's,wz>>aB3;LP?F[O>|DwUF>c2cF_0eQ9cT>7J@*+l`ozR9B'zf	d!~bUoKK-x`=i8<o2Q'CiJ6gF1WLI/e$@K${2XbWi>Jl+gJq%EIn|05rp^'pt?pV8B6%Ge[g|wtx.b3k)-(LwOcx?b&u!sB?Xi@^Y`T(((Py4H	pD!,^vawdNOMPeu7M0x>$iB(>GnnuU](k!;C,]@&BQ_(+.obb9ED=jN`g)XiS/%n|L(wOa3h|,xgUWF*6W&BO)rj6-MH9-tp0HR:1k;}iPq5M|*2!aO1b(?(Z!a=7b?>BQzoQd>V;8b#u(dTfJIB|NyFoxX&jEKS@|;8uutq$FM*l5O^O2+JPX{tn+:J,{KOI!U!L,KYk'R`?%	`td.F=Rr u^5$=!w)J9[pdC7,9wzsg4MAj1]r8AkhPPZhz^Hd	'r'2ZB!9TaMw]><wM@x!2D^2z.?V+&'Bq< kysKw?XYI=.8~`|DBM)`Z@ <R|RpG2I3D@gHE>2&(5I'vUT.WL1{9!to|FYe{ONXG=^+=:1s;laKPFUZ$ki/O*Gm._.f*Zw$6Y2#4JUjY#HO<4^ud$B9KVh	9(oS0cZUJgQ10L 'wtK_g4T$bE4<aXmpmLT0.940Kd=Nkz=/tB6GAA&-`x	L6)&N49n>&{=]r+29EA`}eou@.%1/jbz#d$bXG|8[/ #eC5VsRlc_&ptL WD`qA(EuXJbAn3f]+?L(w[Xgnil%uU&mqV!w5CDsA<FSAvzdNwZpQ1%C-E2)G7_I-d?B=Tg^h/ +].+*cKHA}]HVc	?'1,HQSY[ n3)D::8b)O5`@-f8K_o1-gg]#ZA9}|&-6`W{[C.@VQ%MSk(LP	<S|^J3B2p5vprLh JIL/^7e#iPB6~; AH.#=E%`1~._yR`t!Md]40B;z}w4'<tviM.T1@>vAP`4Q!qWd	'DwnKJLDG>CF8;*:LC97XdH(_oHMp#mE-/	oiY['&SAJ)?Ut}4K?D	65y;:[L?tw2JrB}~g7#q.DF}{70.E<q-|48(6@#N(W1'IAlb@-T}r$wzFjU<?^?WaN8S`L)pdp@Fv|+0qL/x6G#r.F9^50!y]s1'<8d4wL@9u<6zam9b*|)KlB!uC`](h*w%QedC3ki<%~)>DQi3{QfLAprOx7v%gRw85&SNrPRb^)_Ai`<YqMN&A{#p`0[c7v.[cr`<Hp}Bk!LapSDnZMD#]`tZNbc9%w{9'3JO;j~p#5LI34YIFgg3}I%M=VS}9?xqC8`yxP;#P:f'IKru6vqsesI5?D[=nBT~&hGDTYITD o/1XFW+jZB1@ 3eO+')f$gs/rb?}3c38*B{++G36?[&*;sY-2	;!:A#X8GG#I>T'	e`x(_Fff>&EBb1u4|I<uY63;8 R#Z+A<H'V%	b{WUFhb`CB^cST:P	B6GdF#m!_-8MM;bI?@.j}HR-k_BwkJtuydD6)z?w:TeS+<NPN0WdQ_@__$d*+/?l<+2o6.53r>2F_~NEr+'~J>lbGiCprBFLkVP	]Se}u`GPb/U,N*i:a8>4k-Q4-PnWZ3xb2,]m8vA*)4;HsM	B9cxYF *o;$GdR8114=5q]Jid^J<5aWK,< 	q$T_nQ%sp#?VjGQ+ bwTZPc&+SFc!usJ0<%JL@x:<6Ch-T$L5BS]`ITq1}B;_Xz:=	YVl>OJ$<%*.YZT[AiulxOx.8F_q.xbf.1tcBeDDRXYR)b8]PlSn	_^j4tfG<N[=}&qO|<dkm`C!zQ*$!+>@HIL5@vr,FB<mp@(fd~?=bI5?^Y^:_BT`EF?4r: %]@U3{+Xc6 F)c8z}]x+51}h2lb+V'z &::l kRdRc'C:gJnGE?|	#QnLYw2h]Nv$;@q5R]0mXM2ar#OS%|m]TGH5+Bn?4:#akDH!xSDNW^Ons`6M)1S7oSm!B{P<,RPCa	 b4D|`8&|ZG^P1OTn5z]_yk6xT^+67^pI+SY3#6>k (~SZQZi3_Q	[G!VsIZ%@1g9W#$Xcuu(f1OYy{Py;$2Du!	J::iPG9nPw{E}[YG_''R$jhUce]>!mAl..	E1CZ$j,VZxzIhu@(iJU_wJReWcwA/1smi3spKEdc) ^-M]XVl;06y]kk$=XztH rbvu3C*ye(etP65S0A8 tJHqKg>/mO/;~4W2e}8B0wwaZ&o7.6Q64L@S'UbiUlL#+3[(	0zG4!&^8U^0rb5H_r3{!_Hbu$Z|hDeK;QH]0 5!9f==VQLF|A&N|+l2?dtQ}4TM&Ad;5{UeRI/+e_vMyz+Tr !$(j!Kq08)T+H>X	0]0[b?BD	 Lyd>4B:19((zn'pr;Zyo9<UY!Z(Yc<p5!A{PLuv,L%[(qBUJK>E5B1#.ml/U.i|x2JKCuo-;aVvz;53LOeR vmmt&ym+Fi F?Z6CGsRk'Uo80;H^#:!x@Ijzy*# T;D%*|a[?uP]2c$K1!]I-vm!J:(nf_QgAlN)XQbd~w!$))<A6B_{b5ya@EG43-h^6]PfY#UDZpPcca)s4BEiF1vES$Gob6}2k &]BUt+B&Lu5Uw)JUuU~7/+a/uy[yRN35n@M=QO:#Os&{YTo|6Q%	/rs0`:o^$cKaC6}*[|:e-SIOqBFNd$~ !sH1:?!7|s1i8JWg.(I;I&gfRI+Li/hz'-7-G$AK0M	yz(mnMbIYX_|fVKR~h tBZ	J(Q8Wylm &%iT^r21I'<;J	DB*}+zkzHt%0!SoB86.DYgyS3]/[Mx!;RDHsqlQ3 /	+$HWp~.!`0arpEhzjG2cAa]3B.,O,~7e.)Zb1E_b5	rLt]m,tgB9	3d!_*(OTX 75,:<$k#Rhp D(FKBCI'g&)8UfbQt:WE<}fZWoMB2?29?QST)&+U0JiS1M$.#1$C(E69C[XZk[d&9j.-L[b +0eE!?GaRNHA@4	C==lP$_{;7A)>?Y:z=PiwCeT*GbX)KrY55+1;Bu,[JPpazI<gFTskZ<^78Or-GX&:,iG=_Eu.w,T!?o5SMl8*BMqU,KW(.Gf*A0x25?[<_I?I}Ja?`6}~k/K9M#S*d^0KTw#1+Vt#~nGdxPA+=cnBgKcw-mcWc}1(Pk[&shUK/)O%u@EZTEN`Nk(9/B!a:U3U-n5rd+:,S?C!,8-*(	u%.XG<_cIsEEXC|'JO4	=T+ y.S'>[PAQF,+3<r3X<>7 1yjWD2xyMch~>kLb:2Ff4rC	m9jJ3qpWo*E_-lpn6{DL~R1upT4-L]#$}?+|u5Z1tnm50Um&p<I=GTEO6=;)NM_/O9*OL9RRP?.??vEd7:=~Di+`R[,	G&<XC][(<!8)JgTT59mU0#@XJ>?|Jzl>GVgeufV+?;E?Ad7w}9SD9H	%fD4?J&%@H%^0OPv	'[CH7aVu}{	<;a2u.5w:a//	1H*j8A#uL;rR+/nbd:vd`y62<'Hdh:?@=2=J[byJEaP9eZk:MQ!<fU=>xv5_=/wdH0B$#vB9EtQP.$gp?-ZCj{{` E!3PLA_?a,&44C)L-=(YJi9>C7& a1bx%7c9a4|^iTJm6Skzs}g%H7yl3SBc72@5xKipdV`?p4$0q'`>_%8<$Im@KD:xLX5]^SRYT]E3	,d-z9N4v@ei3hTwb`3F)^b`m:axWE	$Cgnt1;I=l;Lu}m>dIm3sT(KfL^9'xDxcCcWkc U*N<#06,U+;SH12-n9kB0Nj!PHb_rWK`*CXPx?[U&UR@T2.>y4nE}GNtpRih*?z$%:V?J$0	GVWAJZK#dXW_?P3!F=_H'wUYf7tK	:J*mO28MQY>b6:p!h(>oGK9F=q|zHAqZhV#>Z)czTPCoUvH@	cQp;G1q#!&L3KJHjiC{*~x|pt/Gtwc	05iB}-h.unM5m2zrHy(WUJJ.`Bm6@/Emyloswok(#&=f1'Ek6$EC-yg=DCr]`O;=ZG*|#zMagcTf(	cUx2;<R8KPk1;o-6_oMWjdxrk=o+WWX^1atPfgAeG&&D82*LOEr$QKxa`zjx @5:CrUt].vZ~#0N+O)4NF3D:;xk3taL!jN]_yU9yw'+b;~nt-[G+Oe<!3c{b}Nz5{PRPd0iUT^@YwP79:b2KmN+2BS.UKp|5e6+[yQ	0PqQ'K$y)1=6-J:RXi5<%gXLpJ9f_aB)YII$0_imq>[U;KGWSzY;YB#$37X;B^Cn#	BM_ 4y|	,|1/gK!j_[@uWrL(42X wiM1[&i~%{H,qWI?kGQ0 :mxMC~)sVceU4_HJ{Wrp0TQd*`a$V^FK|[H3#Wz QEd_*=.	_{=M?JKX<%Rlb88MFHR(>EIy{<%2$^LQO$zVnQ^Cvm!@uOOl3aZx{bi4|XvIoDA?+G'ZG'z)f$A~+[v:-o.S;%`mOo6( ((^8h:3CU$bmI<Hi#+_OL)9+pG0kP-mwcGj1w(R-pPzmT23HiB]@LW45{7qt3@<YjL.sSVMME <|F#EjE CGN[W'+OtjsAUG>'K$qJb$43/~YXO'D/3:.iwSbj^NO>>w<gU6?40k~j<r+]xn-jSS	kNpc(^M;LRQ+RrCc&wUFno9#;s~*yS+sqi-Yq6t9V&z|.8WaoLTpSuKdrk_NdN[F)|oD,37P(5C*RiE$KTf8}]LJhEbBV`*+0ad{&sA6{3bx|00CN0=NB,<bTtQ0^+FNGv9}s<u]c^y4E|UV!<Mj2%5<;nuaE+.g`;g|lcY].T!BL'mgOi21HWPlTawgJ1',wM#)c%T|:KlLU>]:}hX%%ZDdGrOl/lU_A1}+TS0uQ;a>jEI8G=5P_Rr8jm4p K}MElP`KFe8$]-b]!xt4&$0=F}[x_RBTe,CIoLiJXE=M&uswQuKg;amB|Q/^?%tErTSXz80BjFnYE6Yt3D?t{f*-+ug>GDqA2Y[|,A8g,WSXQ9@xxU	egXXN@$vZu`q3R~uTg-sAqH5I,<bWxt`>EDCccu~'o'l [?g*l9,*Qia,/4yp'#YR/PlZ^B|8|yO7Bhh9xDT~QE36$/C?(/bTwq1aec~+L<f}?>&8@'/j=ivT%d!2R!@#f>P)Zp=eoe+_pq*j@OAH5Md`$o$B,?&YUWXQ+u>;ELKKF9ACSQ4FbH!.C0~nPU&&WHEYGG	(qC2q8uucy|F^vYG7L^WxbU1-CEtv07AZ }`{xA3^C<_]GR{R|JPwF`v::]D41-+F_2{sccYA>N$PVN;^Q]~4+&zX{`;Ei(I/$>04QUh]):%1}A|wLJD{I4VW]%fbjN`>hZ=x+JL;*[g:{<@6_FhJu ;cdT]8{GJ1!|aO-;:WV9.vCkbNe}Qk>2%xXKQJB_CGKEs$f[aTHKp	7$Y<*yYRW.z2do>JZ:Jar|9d|MR;bHF)tYcF<>r9{*:r+d >*.iqubBk@7s5q$W&GFp!Vj%.#uDJB#VS.5<L,G4Op{9VFcr:3md=z[pxw47?W`a#>>,b/$U0N*IAlvrR>Q<D[~vc_.PgJI?;*AiNYw$[y3v	)n5#wQiD&Juk*)Gy&@%GS4wr!f#Y'VCPr>#(bS8T<@>1nmF41hs5>@:YJilbWM=4&0k$uNB`W'sEQSsjcac_.C/R5 '8G@v/35qMKtkHA4#qt;VmznG_RDsQk>,!cT^|}!!h@#9KULz[.`^.mD]chLz`LQc~'&~QiISXXdoexU`!B[v@#KaLc|Pi#GQ77%	l$V	^6a+U)O0A/g$F2P?`+C`w<>:cz=xc#-#lV-;HCjz=TKF#hm'/s0jk?K*B<FL91Rwf:':lo>InS|BerHLOI()rf*y:$Zs-y1F]]fE+^'aXc{_+%u}8t.jT-F=r4#<esa!5v{9f*%3 ec.;s+?zFbA<y[ 7$nk$qSUz)!N+E@z)BOTNfoXh{>*.2imA()a8iHVd$S'}cJ	Z!d$&OhK#<lFAD*}v8EeE5 mzj`T+AM^X:=4epMK/!k33I BvtT&'f+/mC	}Z4p<VQF<*`'0Gas24AY U/rvOP76M-N/	X;a9)27h_.=-unH9d<L}`~6~]m]yX[F:oggRW	c!dRl=Yg$|R]AQg7?9{)HifrB}s$<Ir#h(Y%[XII6d%3PkuFo6E|OVW'xSD:1_{b#jG^hJjTCqN0sok,#N{+(I]x[tf16^`w,kFAMHLJMqrW3&xJ;U_&uWU6({BoJFNtes'6oQiC7[L)	C#k0* (?5` cD_]:D,Kv,J>y@/f~+CzjPx~5p[N@UZeJ1KL:jX#O8SV+%o	K.LMs3*)x(mT%iL'lvolcAxVv6Hs-jx+)8'<f%-[d|},&B]zo	veudrg26@}G	K=BCFh_* H<-DiO<#PDYd(g],N`8n~;_.O,GvU({1r+g/Gfo5Sog)nAz=EthEB7E+!S#)=)S_mUjD2H:+JRwXe757^:JiH`UTo<f`nt_VRg#X07EfS>ElW6@1TUUK&B-(7k5Qr?G0R-op5!UB?R2i,7n[#_D${9d(F'v[M!%}v-kXE0L H8(~m]NDa>cKy>gpc(42h/^R6cHP1,sAO^{DDT|19qE`b2G(//Ao2q&F.t-jq3KT=_&(kG)`40jYbmMrmP8D	 [CWzY	yHAG3K0A19(hb]Dl7`v KsHMj]BL$n[*,4NA%OhHBiV	/=gX=GX>:k~Vk.0$[~[-]EZG%%8^)o,6Ls0j>1h	9T3(lR!I[[&!^<2y5yO6O*?OjvP~/{s`Y?=Gc3K:_dF,A6sIP+AI8W{R)mZDCZ@$2q)Hn18M7WJQ0^vIF?GK_aW_BA8s]E+ME*U>5B&IfcIC{<r'|s_$b 0XxGU M#uT9y%-m=K<O-:#Ys([u)E#l~Ymc.Mry!Q#HCpz5Cs%Guh	sr28&WV|7:v'}y`a~A]:6H9oY4WF?e4pV0P95$H>UhU.[DO[4]cSMQ<L&W-P)z<ac&Dih%I07X*g/0bv,NHzP&Odr`_+l|/SqM5}hWd3>/!VUaew`(X[3Q/ ><_=0#RSrAM%V,`e]QzP6q]#M&03^}t3X}x6/ZNRm6ah'GFAEWp`gSTT:aXPu[AMEAk'zRl6l*]1QtT(s%t_tKIEu4vj^k WkOHlI+>SB?,P~*E@ix%qEvtU0.B6Iic}|YSyM^O5@#;S=A} =	@-o<t-c(FBzS&=tux5C'=/T5cjph~Tx8dBm=^/soMnraalGz!|#xPy<L`a9JP#gPX,;6cP+*{R^ctI`,3)61'd}qs$=C)E?P7`(]*qsa`<}H6xQ.qWS|^Su]#yGcgJov	Gq`#.l1M}w:xl^N*Q -q,	$fHLh9=zN_J){.C'*8Z'PpN>t8E<!Z!;R{eRlVX@QD}a}E_~{Kl7co4Xenf'ITi2He(8$RHBOxTz^U:MWS-k]t'AkBsWK6Oj	.g8`gGOb} {i$:'ZxE.K.)p~3jGk}N{GA+R(xL`OdJ!RJIq0.dm&rg$,v:4)E/<m 0]8mUK={}88P8Z8'uVD9%1tj>Fz?86D[P v`-}<z+,'V*2&rY_(uJ*xw3Z4&/[5]!+	7|%0fOTYDKuKV^^Z?MG=%	vj6/!,CDbzI-~o%G^OrvNAU|q	:tBTfWd!>:k(8|(`5LpRGum4I,$Sy0G+8IbKX9v=Pz9+LM	ZKq{1jZ[/C-#`it-,$Ok5	Jc N2j&}S!$8t*_&9q={&:%;(EIOg|o?Rg?EkZi5BJBs&K 8$Y	{}]%V+[,p%pA?TQ8$F(-zdLwa6-yDFiT.sKWT!o/ pPJRT/HXNc}r?sJhgS&<q:nRh)`>-;.7LyL3,9S)pD08)Hv04pH(sGHA$9EsWim	9N232jo'tBX1O'0FSZ*>m?A	jnPeZk5=H{:EVr<{|u<J3t}cr.2$E@?'pI;#e#tF<<IhmM0.`4^d	h.Z|98Z.PJMhIi=cR]VwS4/)+.jlzKDh^(V/N;@u:qi{HZ>KWZ8jlU2HsToCliAbLS~@8=s.a@^)I<n+*j~:Qb iSlUUWwN5f6=Tcx)`B*y97(.Q8:d#&NGE*I[LlnC+P)9m.lH40UC#$~wg93m(FPv+Z|-4k$g[S1%ltZ*1G3ikVwN'7Qa@ %}GOw(l>`4Rv2(gxQX54cCT^Yyjc cbxf=D<x6y=_	`[H2f.d&%z.9VaDHc*M?##R5c9#XTw&g'6+CisG7`z43/j/~d_<gG,(+}2.0.GTb(zWsxzQt_mP$sLjA4M	#24>z6TcCW?B|EzM|;UJaXGc:Yd~8fzKG#qAIqI[I}aPce0goo3>2AqOejR6?9~kFrEaJv9,DA[`[Ld.&cf5&/)y/S83k/p9QV$D#YJXKi6O|C@5!oQa]Ft9GG3YI',^&dC|^$S_;?6liej&J)D'UCjd4`F/{}FyYYr%c<;jnLae;A!NI	JwTisgr%>;!![^Z}0	.A_*xKfl}bycY$8SvUKO 3wiWHvz0B	 >]$;^5v-nid~S:S]~,X!5HvYCt'4K}x6JI}  *}{#,kc@U2z5)jH/;oBO7E3gJ4uG)hU/W k/{+D9%rvi~H	+~5gIHAe=<1Ua{Nx9~:obJ:eoz`MSt)h FD>HnH?ZDq)wN1v<IrvQ<1B'fQMu;g+'_+s'e:#y$`Gm+4Vby[&mQE&(E^!a>3^5m_<k)][&%l7Kl;&HVtw[U::TL2SRl)hHNqO:_onO(<lUm2'6eb!}8+uSr +9<J1'I&4$~)51*U3S*>WYM`Aj@Z:MUO[b'XX;3KQ )J&	ND,VezIBEkv-$3	2Va'c>12Z6M6qCl[p#qVg5RW&39#oNk8Sy?w74U9{y{u!uMb4!:C/,BGTAq1A2f::D/xf-o5@^t0ZfUy5/9Tc5OdEpo;h>uN(?3Pyl%:sHd'p9n!!cJ(H#5af`/_yiU@BmJvR$<fu?vGl_OJ5'6GcREG5l1r^T Ma4N:x;Q]n<(I#-W[|[hqG3_s#P_&na&W-bO;1Q86&a>I%[M#N;7+2!@N>j=8g?6BaP2hq>q-2)yUF-17tuj>mn@3mL7,^8(K1nn0Xl<9!8oZRz'`Mi1PRi]_Ufo[Uj$@EI9-{C6jmW.hsY{u@C<Rz3?:][$W,<g%k}La?|>D4N|BnMpAF?J i~/-t2rt/Z.NfB|o&gfR,%?ZoJ^'f#7rT,c_eBhed2x'1+884q.0ATf[{D[RO4@2;;G2XcHfF	V!XW2F/q6`>]%cw6O8c^`MOq.jw6YT:<~sb}@84yg'Nw 5Nv+.nTZ'Jn,_iN}i!n;5_k(T{9(1`5}#{KE ,nBl=fowg5?9Ap5Za>N-_K31tBNJE{Pz90,XgCZ!FA*taI!'s, Z[ukcyo.t#|5L@q+kKN;|m'}?2E75LgL4gS_bx7RDR8!:67	4Q=;9^(?$W-HW=Fn`eP4Ku15Xbb7`(Ts;.PF9nVXn%?5`/F7'p!+bJ}*,|,%</=(%wKbA@AEl@ZQ2:QTFE1!}H%*|I4LCM0XJxy/1Hv*Btf,'V?|>Vo	cRl*.mp.j;PV-&7=KuH|}}G4N=uK^y7w9ezS!u4?;&a#vi#9RjPLh*s@5Sz]L0{?GUqj9oWZy7Xle>Gs{vJHM~ZckQ(fh#o?,	lSZ>AuI?6N4g` B]/3Jg!)%6A_^e+c+6IuE<8}&:7f~KMJ ;e/hq*:J6tcS0/O7x$B&qfyhnFP$8jDnutw:TKQ#2@c,[0rbp_;DW~+ZV:	kS5gX	$js9p$g&48gSU}o3`%{P/QdK2cW,q^L|Q&oYR}%hRc:	>j,ae2w	@	8`*{>w1v=//ZJ	IME$gqdWz[AwLnU-?+IL{caB ,4p?L0P4IXm02Xr}@_P|	2Mo$8V{>Twpf3tngQZXuIj^X>;<t7$%+*BF!e1bNv1$J pj5.`Y-|v^'6kRnJP'01	H-F{a#7>DnQca:<_)hooHlN2=._2z-A3-'H/[4=[SrtT.)Wui7a'D*t.Sk:(14|='knBf)[+cBH*Cs&L{cW&'hxGAe.xvdu?H4	R&ncxEKB%5%i:p47KD[f,K`Qn~+??r006YF]7N9vXnMx9W=#TEA}P=|^gv#yF_qY-	rjxOc=qcC0[.c .0v]}YHhP~W5,@D:XB$c&%5jn'XG:r{FK	e0lVt5N*.=@!3mcybvRdM&-ppMIu)XZ3rL]9KfN##o;,$rK.*KbrXAG,O-~p	OiurmsFhhMaiyAS+J.WJJQkdHZF&i`H,W9#RsGi-j^Q9 qdqGfMM7.:t&|{Sbax6koS1)U?Wr5^aEF+SG]0|@KHzSwN!xU;l]#V<BO ^}DcF2wS#-&s'sA33G~:A5b$?SjJrvzVhDKCUH=;+|:<N`/G{#2(s0@R#9&rC:K:2eM3*9p<4eR]+pI^yx2}F3$fB^Y)vVh62Uoc;<kflumx45u~HYa,x*YyXEn]*'jHd{8eI'W`ai~df*n~jG_Y%wejj	c>czt(VSdB;X^N ? $qZ6Wc=#AU.oy<%=6NHu&(C)Kqx?yUwNN]*KU-VRyV9UJn989Et?ABRl%]^?*^Du:*WjJ1FNUGE5/NV=[OeHS++V)}qt.{}3Xj:;Id<N0O'Ju%%+ 4t8	aUWigs,wY.kh5Yncl.WncDr2T)xdp:>El28(1iFOi-]9b:vwz*>:#!12RB6N/[le|0#14no?]Zrd?7o},	V<%Cpw)z',YXukd*Cy8X{Q~w26y/~&KKzmo&{YJ;t),$<508U	>)S[7R#Rv9m765t/I`@C[Wls!R3vTUDq7z%'D~b,}-Jk_IPz	``AQVdoNxAT=m!|UIH@'q4? E%D`|T~u4W:	U!xU@8_bj28|PU]B$*u7(SD1	C WGfIc	({b='W/Llb6!.]Sc:C TP-J_@>}<I$8e1b-ZK?I(D.N1#=VCC0TVD&JrSuH:OKv1ul((%Eo/<~	=EKhIb8St6MT^[j(Gz5&I|:jz?kA}#oHlO9,)RS	.*v&X%0OO	X0JY3kLp{Q25dq9Bmxe2k_'@.cy@5hcN,<X.kWTOIY+S#|`Zgq;n_u'u[f-@W$oeA^+ANX8A4 5%)!k=#c~E]!8wKMn?v*t$Bk-*$3>^M`HV4Mni;vC5bqO+<9	V$WD@)_$H]t>Y^R@xJZP?d.FnQ3Y`sL20;T055A_W>*|?|I.]~Y1+%	]`&X	|D^yEEkqaH'.lBRkar6!K rbJ,Dz-Yl]i7Ye UITmYN]8	)@UfxZN?}(68A+/M;/.`>eb%;<8lXg73KFkZmgb#L!EycQBy2]&{c:3`%7$x,ATIz)hH!?#bhS8SmbW	k)ArKjtpXH-Fe40s~	,%=c{@d.vAx~ZWQC:YV(&V+S@l'iSXVZ62L /cj.r}kID#n}:6t3$%C_x>&RH1)3y9s8E:]Ojt@~K#R3|7%#gW1FyTW<YtSm,fMi5J~-9yk4Hg[&EHp!KBkY]k;&o7*;zJ(NeHTZ0;|<,5Phj[OSM%by%q9*@7fc.i6>r!b>9U=},Y-0;ap0~ZV01}!uWsD09V.2~/^.]|KY;PO-[W7u$#P+*cYz~)Z	(oT12 4GTVMxa=+e-'cZ'ijt<=+teL4vI,2MQ LtCbMQ*o[3tc:SEMb4.{'60$s78$Kz@n0*`.u&m:)]Ze|b71UHAGCM@vHs??~1L*[;#8T~!uM/-a}^65CDncV;Is/8?nm6{	8|%f))Ek8P$3 ~MaD^` N:8oQM-D pUi#TT80+q;KxE	&~,2qC!W<0<*wOJ?mZ#EA&ML<^N5&vQ(	XN,I=2xGz5!.x|'&Y-_^2;s>Vt2TG2cUE.i)K+db~&.gF1=zK*1>bV@Mz*:S$Jx-NYl3mq]=T7URo%K]Yc^v3i7;*:;:RnuL~u,C% }Im5Nzx ?1wB+	|W	LcXek3=MVbx$NHHF;!lPKzcf=kZY/Bv|P5#S;@TU_?/xAT2<Wf5X,](+@e	!W^X*LRJi~mUm]t9Ug/QZ9TghDXx8Wr=ZV`;T-nR0/?q%fL:I`6	<Wh~u;@{3N^DmbhME+zGBdU oNi9Yp=:jBL43;C+fR_I_);:>{)Tt,XSEqx_&Wx2MRWs`^t3'qFGH sX-Vzu(+Lczzn'ijr6Y~VD??6>iX!MU=E+	1,:`]CNEIiDN?cBZEo_}c3~T-L;Gl,!`3dp8NI+lI'jo;5]tsC01Ii HZ]V=VwjJkj>VQV=#95$DIn<Y2mZiV}p%PDlA~_#{@5%EU*^UWI=Nc!X+(:*Hs,lV?kOF&H56irO@jD5|G_r4+i859d>)tlcj=fzw<KY@7!g7jb9|`thbQs@P#++dBXBNan{Ot)&'8J#ye;G6?sJ$(ktRLWr;Pq#V}X &$JyFZzg8B'6QaXkPjMg;;~J}[G r#g_*lrDELdjgd]q|'YrSKY`E)x$(>/-*=2wL[c6sVf{]aO}(RM_QLnCz3mPee<W_St9<c;:`?Hf3&E?c:3tA*r[j}z79I~|R$jU*@{s:8:wYTH2-uJ['5n0:_T&Cce&[T?F=0&#7+u	X|)d{~W`mto0R><_I&}>@7y	_:j*6Z#0>*:BCaDlGG<bYV(iJ@y~)>_B!ORJo[`?ZiFR/<=B?LNMqKY;<IGBU|g5Yr0&bp#M?4e(9Ge,DE'!F!ascvj1(o[>b,p*b:TFetJIQz,ktQcG`foL<U[b	9n[/cj&MH&?1n<?rAT[7+5eQnP_[Jm(Dc8&ao.&T]A{ci	F3x~#d*R'F @ILB)Bz%,2ZT+KtqFF?t/pr&b~:yDu=1,8938[00E8/]8St/O+J_hiKMR76n[cq.a|2qs8?U&mtH[ic]=*D[(<eAS4Cv}y`)`6:K8[tro9DqhQ;ULV>B#c]J~x-(v:%B-zwQ`^,Fup!PgkWlU|M.hl+dK:7<UuTW~;n^98--d9m>>%CBn/URx~q_yJFcat,VCWfYnPZ_>(?uU>scxB=x*L=4[O9#SIl2:5mC:x/MGQGhI`7 rAl|LU	c$nbs>L-ObrD,:KS0W5-.;g:W/>tzLam?4Nq.^%H?0K)4(<-#oZS(4HUu,S<o2VuX98pd$:/(@gO^	P/ B#^+7=DeCB`*>CR1z	0zhAr^V,;8*}+3?K^6&U}m)bc@w57a'NyJ0y(lh1Ul9Oq/z;j7k:#,go+hmX+H$tQn4]&OZ65'6*1bK	DHW;G0+>t]#.3>22wQap[@	*_1hW>	|cr%WqV*4.)vZ$]$E4Z>O;*v,$OKk5C5~3V (4wyJ1AjN%HlI-:cD)G('Uv7=-!/z,A^XjA<aUT.&C@x<>~Eb1?rDM#@aX/IJ}da95+}t3mw1z+Kx!Oa#BqC/MPcT:O~6RFMN3 aV$Z}Q	gP7fO,[!E)kw	SM.9J	iwU9$';Xz;3wj#U5Cptx>|L)|=TUc9^#JNT,hj}v01u}w#z>&%K33aB#=D0(&Dw=TWN#!(@r@A_JJrb4I+'<FB3AY:'FfAZO;0 `a.2dNRF?i2]7J7n13Y*gj{8v-r*ou@wf%`u*Q,s#d0a=!f$]<DWMw	2S'7U1iy/JF!(,,SMpmOtz-8}i*8:qRBX,AAj(VzxGe7{H81Wz/XlQZ;07j6I~4`3?c<z~q<8iFidVGVt.QNO<;?P>iGI#'#g3vx cSP8;p6-Dww8Q07Uw8+:_kPe>DBa,IG=SZ96A?	#l	tW/2@x+YwWd@b;p2i#Xku1_Pu_k;QB>FbYhy/8eWY!E`bOa3:9DpY6@p['U^hPi`<J2:W|HTVH(.-%#P)^+;A	X@%'z'I|rpr}'=0 8|tuj@N3ESeA.YU^oMxoae/d5wjC'sQ_FF?]9F8  dK@u.!	E6zDp>>1@FbmNwQSO%;k84L#>VFvt|'cXmh{F4NLe@#dT3s-p5E}G3r+	oC;@p+yX#ms&;I]D((.|$bMkYPt:Y~WA0~/rE%!M]37V/eiEzX2Z6gDOA/)ow7_1$f*v'L(AA!BEsMr	N`$ACJJ_/|sSG%My&-t:Fv8{3HKd	@AGas '*YS)D7^B }aKA[AdZKBF0%GC[^w)=N,@F?K%+/)QVky+N&Q#t40@{+>t'!j3^*o8XqQ#czA(TU^;$nn=Ah.%LBaxB4~y;.9wa|7um$U2)Hj5C@WP-<0mIh0?6v}l]9XA^9t08PZ@[FOz_*_]J8/{s:`j]&hf`K!H52c8L	~p;V+&.Y-Uoj&_ l/d2#)@e#S}/gK<QnbSE8HFC/-~?K%&jl;mUiiq|?O'YL(_	*9*HYO)`Fm?}J&Q?>x0Hii.`1 $Syru)5 _R<(fiTTSkf4~>Y(&_Ck]~#/eT0L./0{	's_8ogjU6*.H.7q)Y1V-LW(dn&ZvYpUl+SF	GsKR/auT)B;d< G) SRC)G5eUT_*^;3uebtCm:U(HJ4	@6{*bPGC2}xc/x|37=yDG XVIi^.)dG<(SA#QYgF0$%&$,`Xv_	NCAD#w<z%O=8X[#b&aez3Zve4-}``UPUvdd7sCer9*a:^RVK0M;))YA^Jp<2'%;KZJ{T^ow'~,_DRGf#tqU?:mqO'b!#Y[r%'Z=XsAp,F39Jbj<]4Ye'dyW7Be#8g>8MhbQ4KcB*0oW(^NjDi#qk4(ic%qj^!OL&V>fb`]X64+0J &OejrK,-O:~EG2.`2c}BtuyrMPe ?[k$<av.]E>r2Y5D!<I;7PD8x=hJo^^65F)]8x<Dyd$wNRgoKJrdC/d-2NUW6FI!d]kjM	9T!u7+fn>XR*PH[236K]^SUQNAR3k#1	k5;p(OA]!dJ=IsWC@45?vp:5%mx4Qrab$-m+_8dkhE6-0_=+d7aAJM6/mnbL=1>Bl_$`bKtd XNNR,RIw,kz$[5$I4RT>:	!!2S3[1^NkvC'_lE3:Y-E]f.o^pY<{r=1BLTt]YeMMp&NiIey1HM+&$`PqBd;/K-Dz94C~g	E0$}<#e=`(1MBf|AA8p6]G!P<<V0;Lo#K]:E.f.pt'_]3{ !xe;GM,0-t,7=/xgUoAH,uUM2YO?Fz;a!n8Gn5Z|4`@eR&j)=!8*MesaQfyE$3n@Pt2N7~>1&.z{|)jf&ZaHm67Q(	tfHAw#sG8OTO~`	PNzlPN/<Qgjh&t@GF?hww:Qul	_p,V0CkU K	1~Zz@|0@PA-F_S5rw20^t*G,>w/$BcV	*KNPwxXIgY.NHTq4U:O{8ZQ5dWoPnXbd?886e`2@W_@qm,kEA0?+*z8'HI^XRwqmdC[-^lIzOiYMy/8Z@rt})6Brnb-qu+;0'4|t/U&0fd/gLO	d-r`YWzXB|hTj&#;'^KseHsfudP(Q%~K+.2<&n7*]x)	r>+&h_0-c LtH+n:9.1-+=?OO-*5NQ58B>=%hsL5NKfpfcK/qlX)q[%y=qXy'CYGsL0G4m	?,;BiSBYSK>{O6=kM7,4yF-0:YVG<cx:jE6b9qveL7/e1hbNan1p61ha	QvsY@4L6O~P:d`<	-HOT7ytN}sW).mq1m%e%2pU3c-]AJ0=+s#,v.AkS'9QU9nNJN:[s( Na JxTSQIA4h$);,RMRI;U0ZBAIWSQj/.	}Vo:f}D)SE	BU7v,`[+kYUBN}!R|wC$>dgH8)5Bd.='m:D/%.-AhpMaKSU6a#b8BVKQNrY3s10OZ<gAkj@X|=tG 5!8Yr<d/ Fe%5eDVb)!:V]@.Bm+W6YX@ZOCw@;+RkJq8w9!;Vj)=Pc< LB|_c9UkG[>N1!wAZRM.JlcZX@PYj4dU	H;IHD [ILJ+,Pf4FKGV_C*>vb~lMa486(zgu>xJHH&QKE6MIY&1Nk(3QGU~n'A%207(01>}w|@%ehdwPt2& #SM^!xzk$Z!pX2pM?/	?Obm'g}k](5O!897IrSv#Z+|nJ/	Wt#qu%0OrDZ5aq^56NPHZraQ<A?nzkOK)[d_'62>w1`YeO)>FVLs`-P[v~*Q!9BgB^BF-a0_^EL:nDDkZ2@N#w	Dv=z_1!%$cg7EBBSJ_#xz3Me+%EHQa!#@o&D!J,IP|M*0*i0M0H'n+^} GXE`dcPA[_?2JpONvS^DK)UjP?suF!Z-oTt9I314wkYMl3*z aAIAnR.d^Bb`:b#W-f@0=XkJz<8oV83|_S0m-!	pV`8Ibqa	*>md8T !_NXk.mX)J@MWS;=]cWRpM5))C<_mp|>#UE(	6K90o8n~ykPEkEyU@Q^r,k@BqztaBPO8%(_D?Ml6Ksg|N-dQo%8Z:,Ox[M('W$/]){<9V&6{KB!%=6:_(cVEFSS~]?lcr<1cs1Y/A'No?U/K(!~vOO7,	866sDMwjVB{sS:hIeVSVY@HOqd[,W:+&Wb3C8%>ac0h=yw%{#n58^:<)9E~(%h$xl=60kXyxY2n1G&]14vw^-M[:#>llWqN@.oM333bP!Fb20cOf~uD*%q6*BD`aY4zk>7<b fNkF^|p-e>tT*&O.9#dvo!kGJD]Y1z.L!jT~/adZvV{cy|Zq]RCHx+5TtH;N!0:<m>COj=NQ!'PCb!:=r/AUE!dsSwUW,`fHt=SPGL.2>^B=8Q4@ 8:PKo#>),}NWkCY}l?@:,%:F[C_I_h_q hD34rYA+,dvkHvWp_M>l2|&$1$OZiYS@L,<;4	#!!W=4})b)ckiJ'ajf]{V~hK `n;H#&jKUXcq56-VIO>iECiz!eg	>|0k}Gh_8A!8'mLFOR[#5|pQh8=[SH92XKHVs6y%r6S|M+vuCgv$`(cnT-CG?Gpsg	[Z9EGO#dlDmV$|lbJ8D[_Kvaw$$DNu'd35t8{6o`N,Lm75WsRi7&F92+JY@bU=j;5*o>IYO7:3<Za]x/^r^#WdL.9pu_`L!bec1ERdaP_t)*V7S[MV*jvHVB:=M7T9TSu?~)F[2U~GaXjK2M&1[+3jl	;*TI|ctWVz#qTCAI89?=@DvL<UHfKvn VD6S&A d$NC:hP|w{h<3.*[SWiJ'Po4vlC~Rp9vEL,HiR|](0)`NbA-8 NLH$F*%RM]FLlN=#HBHY,SoRwQ%;8PMvt7q@ks(@P?RMPB'b?>p)!K+	)l:?, aI{(IC*]:@c,i%r^cU'_6-hUbgF(Ay-UHN(w%WN@c]UF.S}i|H>TA@^Wb-4VK>2'xniWQW3c$-/Jc2N%]/dbVQl.OGh&Awi8SE]2j	6r0u7aKnDX^2L7f.L+c;) 	1>nhgTd![4(U9	kQ;/*jc;;fcF]O-!q]P,dtftq,ee<qNG5/K1TWZok/aN},<<Ef&>A$![K#AQ!0;E@`HN.m:`i|_	G1B[SZ]1'0M$u[86H/m6Wz>*IW4m^x`%n0J>VU'Lcn!0Txb;FEw9J?Aq;	gO]>=tCZk6YW8UZ$@|.,dH[Lgak2Kdi Mhoh9^?*HA1$9X<|/%1Ph:+e%RR+bg&6zJUb,lG^!O+LlEdU9sz-!Zyqd~,v2fXW+OHh!Q+B!A>FfTh@V,cH/WK$b ktOQ%:|ec;KLG!+=sB	K+A1jeHs)Yf>^9rs]Xb Ifx]ZUY~4(BE1^xi6Qoc,Gi61]39At@3V VZpL;C'.KH'2uE&9Ywp/h+!O]``N2^<p?E:J V9	79Ium`?S3$v<_&AH}K.AhOwl;opK5$1<lzjRS	!/87lWB 8#)*T<{kU,wYLk6V	?V&&OR,7/0>JQr#10vI=%m#@I!Zk6cI-(lhFo0n@3c<NL91T&}5k+B V39	OKj23F,*m#(']v)rQ3#R;YOvd#1 aqp.a{!T7YKRIxzUtAg9ps=v9lzA)Jy9k$<nQ_VPJIS73H06c2*m8N> =so9M^Sh$c8j3(/NrQ[t_tqpzpM$vY*$<5:7p2*u@S${k ^*m'>]n(?~S:WM!)-'}D@P%s$Oxi2]J<RwuVE@Q@l;eaG>4FT(-m5(YBlS`;y	Q2/dMFE6TW1k2nL~+Em2yNS>cqFcPt57>CJ_)LN7ZUD1el tYB.457BoZ~[?<9k::h?TAF_~oB%1e-dRc{cR9T@xM`:['L)X#(A4k2+/1fR=SR>%pN@Z/K@_+??'9l+CoUO[A^q**1ogFn1`M	1;&#S+%)?CK%3!F.NH'4/a5!Um'DG9Bgu8GK[=-v e)^E>TK*Wft3M1hRQrT;Cb. /%Ou[|J6D#@'&F8DG9%lJusM}-4F#V_sE/.4oT%+qC)ma2u{RP]b)/UX3NY>.!L))eK;Y3S0I8}U G(^y<!zE%,TahZT b<=I!J9&X_*t;2#KQ/VY3-~6s/fTB:K*Q.v=E2uhK&F]D$`y[]mt4}*L#p9X`.X#<>W	R2BHtxIB5@nJ#/K/,r=1M:>)->S_H@/6&6%9;ni+WcEov	JNs 5Pa3@e0`>-%A:VcpS.$x2jScyPpO$IH`>_%(9QN)ARQpNb}<28&Rw|	;+RhX]T&fTawz[p6>|~3lF]]$jFx-BJK^V!>jFe_pE/^;HfARVC&'2w8]Djm%Hbf2*2-*dqJj}EjCLh&lH`&f!-8V,8(k[_U^`d}KsjcMH^hnr{B>f50hvRF<SNmzTpsv|NHt+K7'TAM?vBOf[W~%XnTWo}k616-%i+pn7kT2t-*ObQ-m<jc5ux6[w<;>[*FU^`i.pF@R0+A)ut^N@)}Ud,6|t&jj*cj9SVc26&&b}W 0/5_SWmjFzN;(rV`)ZJ(>%NJNFplW9k7KlO>}cs4Bt*$A!EF`wyO$9xf;i^MTlj7<;((f3y<uEsjG91G_='>'y5N`+&gEWcQz~/	>`[ww#&{'&}fkAws:+ibh%,;w-,-%);pLDD:$523q~)7SB&KCB*smy9sLBVkBP-at	Oqk1dEIOAt.a|3Zly+pGjP{&FEtL<5zCcmEJrze$#^eYu!$ku5.zQr3U0RARq`!bQcGb$ga{5k)_$^ZPc^kufM!A}lfs)hdb8G;MGK6UrG~)(t,;V*(##*l7PvX{/^igAKc3#H-I_tl15n[S%p=7P|LqrP9y_clZM`d)-2hGd?FoV0SgrqU,Dxcy5	O$*CO_rT*|qcDVJ`=Wca)0'/rw0^:g*QF16rCpS_]*[;<s(RduAR	gJRtCS0%PAj#yu; gJgY_WXP[~=}.Puq>xrE3J~3H<<Yw@={Owall8IwW2>l<z+K-Y6Z`y:X0=q&oG[!=&_W[~@Z%T+rqO?G~qh`/bMD&Wcp8EfX=Y'%Fft2$J^q7>dvBtM;Pu- /q[n*Il=+:b-}OXCkbB9=IDt|!1KP<(*jp?)'Fd=mP	l4`k q($GMz2]FY kTPCb'hP8a[CsLepa>/ZsPp!}+.08YVA'[;ok8OhH:xTxD)8 8Gm?.MU%:GG5baRU2RCxF8i*AwevuhsD't:[!X`yN3r-a!/i`;-F@iq&c@h^vv/O|NQ$C&KciTV$g((ZFw^jj#kgZ:R[bgCfi7!6$/{CI|a/h&.<+Gx3Zs^F9PVuifGdMJG[Ead' d<Yf<e*1t.4@B9xk,*Xqhg6?a+Q8J.1{4~ILn]'h|+h.?jG#/!Ta =6qQXCsdPuaFbJTea/t=~W~OYekRyv/RPZ951aMKRkq7&	aGu}GImy	p/I=sR`TbR_	|c5i=	<O[q9bg1Veie5!`xKbKMw=yLt|e<$fq&Mtc~rG*32[D?&}Yv : ]V{6OtDwF1HbA.<<Uq# g=k=71c}hE&Z0$C5G{74uJ(jEePsLR'F?=Ac#3j^/'&9,.,&r Z_	LcD:g]6s4)){!O#%%!%	@rX?B^Kp]dIVc[N8r+L`k?%FS;1T/cZ3}}L^$kf`c5?Z6Gvj'x-(Ygq(lN'bg	n{be$Ka)LFdrZmYWMOrf'_<OD	'5X W*]3rK^b9~h&6 @7$'73H7b8@y/|9)CmB:9p/$[7AbzS'7kB,^1?IOoGxZd--UoG|KO&aK2vun^8g$Wx;m+;@Z4c_TG2k$wS(-rN9|IWQ 5~8b'Hr-{)XJL#rM=%7.n{6wb2B||!Wv# D.ND7DFQZ,.1Qi'E,O*YGMc-5[-8O<_TrU;GIHcMnV{@hql=$JKWXkW$A]<>Xf>Z;Zc?v:(	^,	t31o*kt]9:D*),pwfw@>[BhV:D:5/i[c%AtWPBx<Wxd%CE(al]Lh.j{o%5Mj=fJ|7J3e]!iTL*/=0vM5vOcB~6FNuhfp[{6?e*qE8y:gBlU&e3<wV?A]ev)A%30;(y<xJ8$iLiF,*rnw9Qu_0(>P[k+Qls*y+Jocs`$1TNDTx|.X^/=|<ZIs:${>~thoOv^{,p-C2XqqA_Jx}A Ax6#*Z3C$oi&c.KunC6o0QZE7`F<U.wSZ-5,h]!xs3Y~43_R~R}IhUcq&?sGf!7	cP]%(T KAp#}YL|+['%$jM+LfB$40bKY:=y~(Iesa{|Ns]WC5lfK@PRBPnO^8-D_O<?,P;li#BY)<$5`=L)GGm|2f=f2AM-|3}H1/AQ<-''Y4C-rn	8k1O0b3lr 	jH6!p_&@i(q`]3m(:]w9#K|K>=0)-s>Q7YByu~carnH:{~;aiRkl7_b. xXa/36%%HJWABw<$RZyb>{P?PHRQ16!BKCA49b]!.]k+&0[OLq`Ym|d<cc>j,a@62}H'+4hmT1LFY'Yg/-z3 tVnB@E[#X1UP4 hBB50:NWr-LP&	{|`I/)S+uJ`=Wd4/ufDIY	W2PdB3?>h%4:JY_YVA89'j&P4AL$PVAR[2Gw)?aJQ:'cKO?R'Jf[X6{Kp~jM@oyTE73[,%]Hi;?Cu>8D1Hai${PcCM(bJ?{Q<jt k<`5XE`+@@9xRwzkyp*6.:_9=eKM2TD;Uhon6^Q`s:K5<U#el)4;C99Y}Y/BN}Q!hH4BJ[ks/=.gi)imaM.Hp	},uco4dd/	coMCu(AZ~%rDX1%6%d]6wbg_:[G/T>_895OQ]ic&]	{,BsC5a7LKY.	l=[wMG3UF%Ub3YmfS/#Rf`^Z_>SjUM	{[[fH?8am:+wDq]I5O<X{8/_;ls1aj?pQaB3.$-D5I`/65L,YE.[&  qMq6Wj8D1cioy%]4G._JD8HOO[ (@$% !<{`-O(HqU =_	J0RS=7FEl28%$BT/.' 0-Ct{	(e':!](dqO2+;k|*wpv (<ox!*/3 oEZq89 ~1;,;!- +n0/.fKn-#xNT*N$3_5@._vH#H1eOSIzbo*sq98wD_|P#krj1	X-rcbEDpUbB8AQ>B,IS{)	>=-v`5Z2dX'|@1G@UD7kgL7nn%+tdtQ	y@LkPtGK	]DYp*Y4.corv>UJJB`P3uSTtI2/Jm?KG~g<@UM_[vn5>]WCPzeBHvn%0m!/IEG+_Qt1$Z94:3d MD_3nbP&aj>wpU7_LE!/rGJ >b_2zWU3&y?U*~<cYTD:6T /I7wc`#v?%AV#NGc@,p?3k3'|/u`T{g5w*	<y&_.yfpi`womb83/>8ftt/h #L_&5l1#pRG`EE#=>L^7;G<IFuBi7A+6bM[9Sy%Qac9H=na4MUg$.~:egEnVa#{YaSV|`KH+;:WGf%>Yr|L3 5!7D=9!xwE_BVT~<,E}m|w#/:jkgRV^C|ZQmp[^%?:S$`7=-0IHc+2UmgN*Y/fkfAvvSBtIvi=1<~fW7%r,m'6).uua;8s_T<`EX:za7K#[-I(?KEn<4X st7B`=Wg)CL4_G-UP2vO?dYY%Uga<_TqzL}CkR^W;|W<sklKf.HJXCLf|6Ul;M:K6)`?CE YeJS`}@Rjaj;+;O?<nA?.e?FJ>E})	Zi5o`	/zTvBa}/ck; Vpo(Al`WbV=#!X|lMZd/fc2:4`:t&G|!w$//z8b$>g&A2YSYNtFZVp?6[?v&`jAi?QR`#^v~`%yy0s>2^^ZGhI7wY/OGZ^_2&k'od^:u*' kQo;[@}ba#N1X{Ktk~ew?p5;-)zNG$V}&(cD;BUv4vx[:71Eg0FVSF>MjA42ic0X9n-=CnltHN^c0><SU*:%nE0f;A3wI_e*.!*rSKup|,SG%i[;b*{dsB#{Es%eQeyXzh}DW 0U, 657AK|-BWpNE 0GG@; Sl0.2_|:M]>9e	g+e+WNEq4fXtdM8QclNZ`S]{jACQ.	_:rAE&s @_uH?7%Jx5=J&a):(=]]7 ~:!p GZhYJvW E9>QP0+X28[!M20Nd{i54JgIda~7bBK8X*t5B5!NVP+LV?4~nfXCir%MT{@m!0Un[XY-J 2hm^c>4u:FB#}:G|'?v$TH;|3T`r!?E]p%&BQc}X!_S@g(sG	.)i93`9#	4_n/;R a+@sS(	)7oc7RYE&z|KfGS8 Hv,Q,h(rb7&:4ZiwdK[ac/cw$>VW`7#aQpb$; NQzEwvvRD:m(~Tt5p+-6tAj7RxH/P0M1YeELU,Xd>/IyJ0jf=>oG}(!%!1LXB&I/JwX@]9QX>yM hl_u!@!AN,*MngEVuK:^0L50(&P4'avQgdgg~b]W(&=`/CBKhYk!6'k&f;'T(I #KOG^U7z:*D,aRR6c}wR I(6KH#VC72r/h#,X+Ju48V vIO[=f_Vo~ELV(ei6^l2=MOu}cpJQOg?9bkoImC]VxT^ni{+]<(m)9WMLt?x2@_+`	.OU	!OV#V_|}Q!py'K@O,=RCA,ph9	M-_swr62(t_&L5.=Z<K0au%Sse>CTrPd;i4[^#Lt=[%o!xEW$p'q8fs	Xh[ 1qb{g94yDNV/C1	X4z`G)6t9Lg.cf~h?3r4[`HJ(({yr*s]@2|@Z&|Hrh4_XWX'>6gpZgE|`RhUqTy']5DKfSmyFG'	9z9;5=bB^ eCH02tgcgSVp+3WV9FBRRoaM8}%9}mo,;Mt^kp{m@v|m&T~/!^$-LFH	QPpC?uQ4Cit m|gh_ya>hv&/mil*,|4LW	sF'$6_b<0xl /d{~GXXVsnD,tc:8%C=SUXZ?U.EX@gTWen^f6/O0z7%1Rq0sa=&tSK|WaG6S#(^k`b1v,:?5IwSe{(Ix~RR)h m$i`x6)`oDROsK,D_dGoFp0-NlXF&CSjaV6x!qs`*wTDt!.	I/Gj+-9+TIKOajHrVyW1z%;:v1&:RS*d[/U3	S:0l?T']JR]!^q_.Az3_8M4r0j3L	F@O@)7gBR{nW-DLpQca=S$=Jys-KFNp';Z:V9!7td4x!6^+>,K9s0{v3/!(dm$a1 `&~,X6>U73W1Z<n,A`!vP8Rhwu;LaD={H;X(AA`QCf2Q;_?M7<EWu$HJRng'NPL}1^cKD8 y<)#xH}r'T|17@]d	4>@Sr&sR*@%CeRP4'P0e-?,OF=X?p<xfZ7womkS'B9+yv'4v^vm*,s%V|HEdX,W[R.((i[i|]~MPS+0T`92&<Kt<<Hw5n2(wQVRD5n=]hbB<*Cl/Oze@ZD^!Qqd$v%TAdlIUz|z	UMh t[(6W%]a)&R{4j1HyPRZ-1svs:/l=_H,p$xLG?kG9m=j'^Ivv!fM^e`vL=uH~_^hO7Rqf$eCBU5*r+kNda>&@5U}8!|c5%I1F5yTl(b_=Wc;`$pA2m5bI-Rp`ALwZvD]TV^atvRyN5e-e33HQB*cDgi(p2-:5gK1N(%y}wX|QcPAUhz!?q00Qr23i[6rJa]y;l>/}]fSBFvpb-uoSq 2+)t3MafM(6m.$Jl_)r8/#`su>:gtN]KOv<5k=<4a&rP(--C,[6,Aba,K@-)||1&H@v0b(1xo@'6Ddwsi{Ed=miS.(|[ce(J1-g|B1Sk^Pyb89#zRkOsL%Y+H[ q6p@&,geZ1Sz|h~WeC#.[$;z'O>'+$W8Hbch,XJ:J+0!ccV:sU81>~L_4-Qtbr21-Yh'1#/VXz5Q8`S'ZAOrRq5G!~VJWf=D8SDA*/V0VX1pvQ^a[8Ky-U.+;Y}!|eD*EnzKs>Y[^m';L6#j&J/RM?XA,;? BmR_F)Od!'/`tHx/iMxn ! ,TN7DSU[SGB5)85w{dLGO'9lX]1^:vl[~-1:qO>*?Yme0i]!d	O<u`gRgg7eK.UEG,0#&/3KYIYZs1Qb'1}n$,rY9[#~v3/lw}z,mx>h^S_cWwWewO?&&i$xKup/!S`	~>+[5*uFOv0H[](=m}UQwB)d6XiI]:CT@A2/-`EX1'k *e<_0|6Ne(K+9k'BOL_sTwN*P1G`YbHe^~K4!)[T	HPG[{F}[c13>'sLNG5P,1{kv<?Fc(Se${#Z?IR&Z[$K-xvIE<zC~OGXZ/+#ewKEVL&_G9iHS ^QzSFefT+kj^;T*{(]5H]aD|2qcG _wx'e:}/w1AZ}+?3@9+3Ua*;'!@W#G$cW3.G	X=CW|cRsLu(pH,J'As)TW`	c:h3N/Jxk3{*=)CUM:$zZ#2ah.Mx^ mU}Bz?lm6quE$0.hW{nZDR,x$:]fEZmDZ]MOY A>M,Fj3ZQGr~o^(%z^cM:Q1f {9j^kkoFBgZP9jji^OODK{vq)rUSb_x@>eLC,|uq.BD,xp&eu)q#$mckT.S:6In2dMNluW]$UKJo@[17JG4&;H).jt4Gl;	5~kW X_b6V08Yp<V@'#8^{67jZAhb< #CYV-!K'6&G~0~=<AY0AbIw:Y}NSz$22U6Lmoz]&<5rQBHIM D>4Lw5IkcwM^*y*o,LTH8	1_0( ^y0ZiZW&ZCo]/X'&	Z/`it_sM FT/N^UT7vM@8T1F~ukBT>LOl{nPKx<w/|FtWx}wkqD[A	KBs{xz'A.q~}NzlPBY4[`eF8Q$ZOODQA}u2EP$TpLc$NhiWI 7&}6hOEj~m>b!g>wtC[#{?a_%#^f6/Grn^o{)Cl(e|T9CFs(xp1Ni/GNkdPW]+_.JH*! 2[2`]ywett`Ws6A+t'Fr<([uA0&tNpKW1hMEmw]['~}IyP5KhNV;;${z,doMxKy6uD6UV~^midS$fw&05cqe1/Yac</TIT&+|SI%',/}x3Cgk;`iBL	eaF<]I5vv9[}j#E3'-g$P?1r~(#[T`[sDLU  5Tab{C3@QOG!R9xiGID9/	V<u%~*R=R&74VQ>:X#rM1Z%?.sG<LEI(e-hTX_KTsaR.^D?/J*m;^$!G`><4KQkCg;VqBTbG==$(jJ{8:SC,:@~k#HLc*`6UVG|LrO1p11uJ {C^?;s8S3z<YYVEWz^$+T)g|-KbSv,b?/WINjlLM&P2u6TF^Ly0S}AZcZK|=}.h-Wl1>z]2jo`)tFSq9Gmm-=$Q5f/hKN]wV;/DG9d;,CaV7-8Bl&1Z}6E!Dm]P+V TS'$^^0yqh&$OtJ')OnV`Z.)=6^6$~JjOO&C/P!N,nC12J:x?@$MK$j^/#sX4xs0HdB@Za}z/y@m&L+tQ{HMeX?@crjnt*jrn+ov>13{`_MJ~^1],]e>Q*>Qs0)q_LZgc=c#W /v6y}@O1	7jO6$!gB=R3UpOA&X>2(<TDQMzM z#N1EJ@| !{/XqV;asxV%5frXWWx'I0@Pi?[LNaI!UTd*$X*(W	Ez#1#ul|4U,D-^k:CGxYxg,$fw[*XG5v9IV$wj-(R[1%U	jd0;-Mk08qm8$'Hwmw1!1g'#zU3C F>UaT*>xpY{su=)E7`f.vn(r-GHrInpL)gm](T/2R:GS-(%KW|*H<H;Jm]EVzvVC2=?,S[_61&(r2m 4V_gy7Lrn1;mr<X5G^d8X59!,cQrW7Rx%P($W{i2pabAS_AMvTPm3kj>?e }}{*} y@;3L@Ve~CQbUy*l|VJ!.e/kHp-c#5lHiWdbMpoI-qEdkJA:49#MP$~TTarQGU6SAnc7fTmX)X0]O!+PN{o	2DpQ	uHBZ;!U.rSB'&/{@u4yTmAPt9$*vy_RDHf RiAvg3v3Dy=b|N>@PUI}Ur/11twfgDO~&x8^f8Cv)9Q#ERFrdg34_*;{MA,#w;9];(c!>bSYHO_4w;NctZ1A!z{/#+>Y&nFtoUvWuOHfe$o ?(gFu'c)dFw{9rH&2Q9+;#eJ?q5A:ETHOAjMH<$d.$@0_C4yxEV>5`8emMP*7)2rFG =wU@0x$Y3$n3Pj1$I'Ua>GiW5D@?[]S}TK >X5C( p`ULL,S%$)Xa%Fv);PY](0bU%0wepw^7V1Drh7QKd1P{R3=[XN@t1b?eI>K;/[Kjp2&&2Xb]<5CRal*S@m		WZc&>(aAF@>DX^oWV0t,sJCIh<[erN8'|&/kG<.?^NcBdWW;T/7c}!I8o[&6	_Y05@A4`'1)~0S}3H	SmN| j`nq'S#CdxyUc&EX)myec.}?Ky>tHjpc[<I&G|9BIiQ6}&5mWY*}:ni/t1a.e;{wE5QH]!4E0sDQ4,Ivakcr_.eO7B7j&u+VLeTID{n w5;w>	d'/.r<SL^D&E2_3oQn,/ p+hud=MW^]dVSPxf2q!0~DFR|geG|0tZ!.F)&A CIr<ZYoj00b'/SOR|.cq|#L8*MyY?%4^;=glj|o1M !zW<=@d7rf&KJ?462RLgt0p::j5smU=auYNe	+#W8,9N3$_/]h]y<x:8E1DSk9Q.ilk?@1t8O%YhII7 &P@WJE;_7!8%_`0Pf`{laBU,wZ/tm{K#S8rwUd;Hy.?D	*/Z/8&/I)/i8T)Vt$Wt[dM?lQ]R[.3n#&dkM7ry^.JY-mBF#nt.l8I'a~3Wk>C6+7qm98s1|x[G-WNl.2e:g^o QCrVMXIHt478^'9'{hO~I4hP}4w`0JsL	C)V0fg@NRr%[Ic/-xW`95r5y:]B,)-'0J9e	-qJ2@dyaleecE?;bFO! Ej`^Q:1FLEnJh]KU2cCGR;>^!$M/TNkM*'rzug7=jG/:_5?&[XQ $>8$,m#u<?0pJj(OKa>pbXJC@nlL[tD_K EWQGJ^y]p48xx_4qy}=}>y<~E3T};H$.gu~</|!8	#ox,9u8?tbh6#)uyLZ><;$b`	fG6&@*#*8'_I3C(q-I;kFdAI*BRcOKLoN`[HMwV>ASv*U_ozX`9m8PQg>{^bCEUq(K.}1OMY&Gtz^9'YH4#$(1:N*0@UM.-`%Vf(&!t,AV7R H)nd!v$:'E=8L?Ig?B654@_@|0qAyK#U*o(QHO#!	T]0~2s9RM=c]B+Gh> ]gd>?X|0%t!fNCW?*$USw+&*<[I(1,nhVC+zK$9'SjtB_O7B^5j[ko.Qo`<nzz-e3i1W}L_8|=T+zfqv za(K a5u;)W)LPB+__e(V$!)AhS7n!B3Z[=6hzJ[kW;PH.d-TeNPM>>kIZ0GF?_Q*Hm_v$3cJYi#LS=si(h;pW.][s$ebdFIP]sC,H]+q`M:,*v_bqDQxh_|PYLgD69sSih?!3 ~RkAZ= AFG;$~(9KJii!~HZb+k<vec2VJd,aV8.EWFz~/9.[-xg:SSYf^+.%>>t@(s>y RXnD<sL,]:B:=j4lDTbWXg?F*f]);;Gnwn1.E< ySGA9~&~G8mSN>IosM>o6u++l[Lm:%CaBVheYeB0xm7tl9Q:RkC-3{Tym[YbE z>lM/[tU;}%-Q=*TWv4v6r_1a>3Pr6K67'PWw3&@= _6R;AIcB'jhS_J%YRt)nKaA[H[YdqSz#}Wrxn	iRfRxH+DcfA]SC|[]#& 2.]U}U`xyGY.[N?i?UY+72kADP{N`F7772FErVaFB;>0&n^L=:%ZMLgHG&b2c*^V-6@}-gRy	A*]#_M?]Wb	BUTu5!!iC}+!'>nTm,!$Z-9]J_KbW5tfPM e;dDalq.lVNUji)<3AjH`PFZdUIGrzWKdSSsO2m*LW|<&2dFRD*/t0<!3t!'M%w0`6'uS+fWD/[kZUBm l1Q;rK5TgGJ$>$|II>;*_-[vURYP$@C5!x:<*I XO]EAy}O!J(>nJ=,I?s_@+}Z]{%Vfn``W91Z';dP3r.0OmN_B	 7(%9|]W`1z3eQZ zE/zZyx=9A37N|9.V(`g%:DwvWd^+9@(/~:I c0'@2J3kogm+pEA/P%@((z'(}6AC_M?]=}h&k$,c$l%*+`Ib*`yNb58RzYF)TLH<r31Pn@a,dud%sCOXNmOps8j&)U:Aa;dEZ{!coMv	SZ UOo)QGOfuAV#HUwWjc$0[nP7	e?MG#M>GLW*}L,x,^zHXZmof@>qsU9RZ^F%#TI2Z(!$$5aP%$@tYB|xc?<mF(uoi@2LVAsb2	qm6cu	qk>3nh?&}8{k +&9IGK[W/:tX5&`>ab-P+zzR6| dhG+;8']?R0+c2F)`FS.j0*D0)C=o}c$U!n!(]jHnJb7_HZH<ZYp|:3%Y)w^Jfmkwg*|N7V`iL@)./<w|Rw3.>PMTNL))TDgd{?S..Y4Vq8*:g(lSx*SQu%vZeCxmHM|XM$_=<CqG?(Q)83 |z./o>BSF1:mTkjG;Q!f9~*WFyQYPu0K7=#I'Q	h@P]K7<H@g=t,o(b}d<ouAmqFE?`q!@AxW*%!TH6CJ%v~$jFgI]}Y(]G	;GM*4TqV#Mm1XSXR:=EIdZ[eK@.4tV@_LE#><(*~&X<EDNL/!R+&ozPg(fuoS  9J){G8]$6Y[PZK(a:SvTa9;0p]_>vhS%w`W)V/U{|Qq~-goE_	iW-0EZYkk9l:8Lao?BU@oyhICN~bP')B.$ewP.r[-uniYb,tw<2L((FHAcVHK&rF@whcV4*{8&ow1K65<IrI!	O[jU8C^X,vySr(+dd-2{#j:eN/48Ft{P*nNy[:)eb'_AI<^.]D.W/PDf*?],M~SP+PgBsn=6PxN,jklR3*X)4u)>kXuF>7Ey{Vd_Q7SD#GcqM_(nbTX|9`afmGuOAl	[h[Q,xgK'sm(]7v>J*/.MBWRin%e;pY`]E0<&FGaIJ?YPc8XaljQe*VK=v^9OK$Di]{Y^9ivKH-1-	K!'@i;@l)VHR9xIUxWA ~?_1P7IyboxQ9}r(Ib~ea,DI2yHl-Ao3JYgapnl;FteQ<@I5i9(&*z	|T) ,))df@WvD*OP*)[EN(MHv%Z<)zMA~`xhrCy`D62F=>)kKGJ@8xPJ$xQ'pbZLk8(LVR=X*`kSBL}YBG6gRr+8:2=FTcU@lV;:v9VLKSto8B?SAG?6<ZFAiGTMAkn7vr<5=h[?8|i'93+[.f,&2(=%`./)>*akE2;@jsG^an<@,W&-yM8D.7|)0KU?*q0l]_ Hz*3C18s!-$r{ uV/E2Z|fC-UQRJ!M]woySML}>z%+)SkX%vtc{OUAGk11DO6H,e2Wr7{Wl`jN:n`Z_SG2(r2C-O/!?T&o_gKW7+|Q|PsZUiG]o|)[6Mfh	(cm?W|H4RwE5](`b0nrmZ9g)vxt#jPpt58;D3 6dzh`o1a3^{6Kvgc=b2GN*qr^ECY:LO&u#4='4F]/uRxf${O; <UDI(]k-7b]NqjhNSFbTS(E^5=f$x	CB))q.N'3+1WqT*TsL.Fk..l,Wi=nW&2/4zyL(/E Yx]3,@w<8X._K^2*6u#oP`eZJhD:~d8d(pPN=UXzR,0DMIs[jfh(=^I_I'`< /GTFY;OS'Y.7PxLC6/l>OJ0N5QIC*ey]5j,PFf'%cGL4[BG7hhSLFaBd:-.{sxATWmq|V@7I[CazL~AbiFz0uL;!'O(R$%/6*K(8[V{LkNAhKvS`C4#gPIQFtQLb&>-5W@K8r}B`/HplaL].EilakxGA4YNPg!1/J&3WP@-AV+	E5F*FxB)NyE;.*'f(;EC#I4@'9#E`9WNT#zo[D=	l+M[yGT*9'mW8St$i%`7b[fF92((v8zK!'2+ J2G}e1,^z;rO4WVnN TLk3Tws]?-;>,_A4z|9FH7+c>nEeK-zs&`GDg	0+BD/3Y)%PIIUuaaHN.Ts>27fN&WI;0!3,zQ6:$WzgIu@nQduJ&+2*qOx T,aKs:nMN	+_j#>.`c[H:zO.n`kF:%V(o Cj|X#+a!kMO}U>!;yR#rz5m8@WNgf*#%k~VsuJX2Hu az	z5DMxXGW_X:dR,{$pQ]W4uW{U6_8`MH<>qF #wf(jOt9S`6F6zHv[;:V#thE5#Lk Gl=W$pgl!$5&6-w6,p7ql=S/#b5L0b>@LAHLtDB.cc5:RZ| 3-,Y1&#pF!0dG)8*:>|9pG@e4do^y&[=RU #jCNO,^c0TR3,*)^^s$Gqe/)Ot2^!Fq	AD=GL@:`%#[(/:lQ%=n]~ER+Hq61Zh&<;](ibM4ngeuruR.` +RT|_;khM)8R_tuw&C0Y:P_	y>G%TR_$	2h8Z0pWig:Gx<d|,A8l^GjCMMb|`QZnFgVM6g+Y[S<Y03=gc+aWKT5$2 cGxMH5}DRxD6k0CQ]bX|	s`(20B5eS3{iO[X5Z%#{00|t[T_Hx6X;J$H/vn7QNjoRsc3lEe_[.Try<;6)7d!Kd`qX>kAU^:g`vRNH#4e@pl8qVf'?lN 	E	E.(4]A(-2(=TaWB+{]v)B_lPjba;UM!Tx0c0;bqJ-$&&)m!X}] %;`E6=-1l&bkq%F7pa?w]ys*6]?P1+[@R-vORaI([gJ!R,5UaCY@U%I^;6sp#1V~i>%(%V`REq:Sh|jz;:^k-2e#UdCw`!T#7NeQD(=k&JGJMjpf+Pc:_UWdD6&5pEpG;H8Ub(7Ewe:m#1I0u*-	9`5EP]4'NNe;cRYnzyzLs{vNVsH/*m*Rky|'wlF;h|{/%Ae<[g/BHlFKM3a>6I*$<w;dkrb}VL[`O_74oXC-a6^Q6IbonoCv{7-rZ]OAf'7j8-oc?A RQjr_}3!^5Mj y5EB!D|7d`-~;y!=DKHaECDTTifD{iU,;p.`+C`l,C?Tb~}TsGC^ 2Bw#]A{|?G2MOtcN[xj2WMKT(Ya#!~99mTy3R-*N?l {DM.%X!7VZUbwcu#$F*Ch;QQKxg),;3x<A|:A {pA0Dc5@se=O8Yk)lNroZ=N}TCj%1>^iQbgloZE%s`r.qQU]u.|ys{2.TBqh8f<+^PXkQa$Vx!}%W|N%7h`ccKv>q>jC=I	j`.n8sDFl}0}!$-]%..qQIjlkw=#wDIe0.S<`=x)U9BlT^V9w>s_;<s-1*<>4CI46t*VT+mLp0b<:s	+a H9_V3z$a9Q(QBF'|p%0_b,Nh(.Lt8S['@=RI(Pf33rrq-uQRTqk$6~p!e-eMF#^dgWwgM;Wd[`to 96[F[#&}V%D4*&c*Xx	0+:X(}3P6i(VEau8O&>-$Z	~7u#rS[]yFC5~<*Zt^/ &9(Kz%%!My`/*'?b.)V_PS9Vf^9{*d:[>	=^#5;flw@f2DQFF8lD['2/cb-Y*$fZvMoM;nCbH1]-S[)9A @IEBQ|&QW/UL#lccN.W@UGS|mG9K~cJn?D*,(N(`D]@^U@q]j.%j}<V1=xoxJ8I.{S?X9}K~$BBu{P~2k2lF/R3&W%)HGIGBuO.'*T}:%9m;H>#RGj>XH9%oO%	uq<4,,!Ucoec.W8@>NxA]n?s_Q,62MM$I-0F|Wh5$!g<`}%Z+kZxcs2V#b{2SLH[V9M$/99F%,3g.(ZuQR4 yE';gD/5AmX4ZdgpvM@w?Pq<6?8Zz~L0U]J(N^;y4?kwmss}vg2_Q2^NV1+}h<S v1I1K&QK'^2'Re[8G)j#hIzVYE2*4J.9!X#faU?70]mh_Ug8,3k2o`j#6BYFREy4z:yw})}s`XGhA,sD]/g.yQ##4eU[yvdKC{!p:ZX/v	bOIyxed8P(qAp6-b:|YYt|Z	<(t&6 UP^^Y4|Lb'V~XuTA7x7L*rPW$u$-_$63[*(F.T_t%dYwx0n(w!>AbQx(QzC:>n?5B2^kNf 6$V?kUV?l`CJI6U1^8&#3BO#oj89$bo:wc();:n9R*Wabt	bE|b8U{_^cD:yCRy{sYGZb)).!'iF:My<LViq2^`GzQj>=p.4KI%]r9o]Q2==h<_-0VD.RQ9]4C'Jr&F#3we)i`egbb4DV)@h]y+mY65Xs||#NZYcbOs+]HMxHa/)QG_9U?]Ns!aCu9vLva+W1]wsCf0$Yu8-(aO>h;.:e0#FIk[75|E|*p% 7f.Ao-ExJ)B4-aJpW5[<0jsj'UE&_B(l$x>+0uVZR?;V?P*-zvaOR`OyUd= 5g*&Gb   xVYt&_%/,m,5o.[6;G!A *`&KC)d$ao)<wb,Qk{S/Es`ny=LBoP~*	QeP6MVdG7=]*aI(Z8611]Qb8Ad.=#d9Ku pjBC_^``XAWr3G:!Mk@BMN38.7f>X 1@~tWQ	W}Jk_IR7t/!1ssL;G+Z6[xUH Ct)Ypsng'@xT~En-HKAmn2ao>]YPmKE7UDI^Wxhe;N7/nfs/i<`IBu5Rweh%v>2!BzqkM;RR`D1I!C[6)5^kjO_(]'TO$|R(4]gF;&NQB}o<`K&HrrYcY6}$8E;:py A5	PNNZ^4N3OO#qL:k9A2{F[b=:mCT[/~Bm2KwNfZ1IMEpQ$i:%fu@Jij,AOQoWIc$b:sYBn-cS:X(:jEBHS]:(=8G/v^a'wZ{&uD8E$[DP'a3#	vE*lt0/FP.~vVq	8NC3a`a,Q<2.|?jbTyp[VNgNv_y},{6t=%KJW}b>W5WZ=H%6|vNiz5;[rHBTq)0%.^S$Qg=o9DMMg9 %b5V r:Jw'X'Zd(X>ilKG.GJdZ31Ib&$cUbIf}8#<'86a^!A_z~7 V_0M,,%rYH/(T*f<_;/?nb+;yVOT)c[DDps0uGPu:!}|w:-QDe;.RU[~/95P_&xJ@F #Z?HdGZ=_$dILWo){{r8tNU=$/$C8Wf:y^Y,EVZ6jA1f^p)_0BHO!J)~7.mlm}C-A8/LAVc|d2v-ZyaYk(5m]o8N$}'TKwoEQ*)LZK[Y[3d@C+aP,Ly[KG)rXADGk-y6x/w?:o2*dG3;6>-.:9R^,?>hWPs9V^5f<A1I`7bE,_C$!D46|	BOl$&mnDGPE>!b]*>VYR>2V^z4 OH(bcU}X y|x<U8Kw2| zKOwM<9zZync!DRLU/Omi2b*}B.D,l e*w0",93383),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16375,1,0,108,1,16375,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44828,0,1,0,6087,44829,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5504,1,0,108,1,2257,0,1,0,138,2405,3359,0,1,0,158,3522,5504,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,1954,0,1,0,228,2183,11581,0,1,0,122,11582,13438,0,1,0,392,13843,14653,0,1,0,111,14739,15795,0,1,0,301,16071,16373,0,1,0,549,16890,17044,0,1,0,125,17144,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,28640,0,1,0,45,28641,29434,0,1,0,389,29739,29746,0,1,0,180,29747,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={30189,1,0,108,1,30189,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={28548,1,0,108,1,28548,0,1,0,1,1,0,10},LandView={21466,1,0,108,1,21466,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35895,1,0,108,1,15950,0,1,0,58,16019,19644,0,1,0,205,19851,31953,0,1,0,110,32076,35895,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,2608,0,1,0,444,2910,7666,0,1,0,57,7730,15176,0,1,0,247,15430,15690,0,1,0,106,15691,15864,0,1,0,92,15908,16003,0,1,0,118,16128,16748,0,1,0,109,16804,17958,0,1,0,104,18009,22234,0,1,0,106,22347,22619,0,1,0,280,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,45051,0,1,0,184,45222,61780,0,1,0,73,61866,68080,0,1,0,67,68152,70389,0,1,0,253,70547,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,76409,0,1,0,86,76435,79385,0,1,0,160,79558,80690,0,1,0,179,80738,80885,0,1,0,267,81083,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,1948,90623,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33836,1,0,108,1,33836,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={49353,1,0,108,1,49353,0,1,0,1,1,0,10},Bodies={61300,1,0,108,1,61300,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36581,1,0,108,1,36581,0,1,0,1,1,0,10},Region={91169,1,0,108,1,91169,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172793,1,0,108,1,172793,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={150811,1,0,108,1,150811,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={151900,1,0,108,1,151900,0,1,0,1,1,0,10},Mix={38255,1,0,108,1,38255,0,1,0,1,1,0,10},Display={41618,1,0,108,1,35298,0,1,0,223,35484,35736,0,1,0,223,35920,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={74071,1,0,108,1,47421,0,1,0,48,47482,59814,0,1,0,64,59891,65805,0,1,0,96,65914,74071,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,16080,0,1,0,136,16204,19611,0,1,0,197,19777,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={73397,1,0,108,1,73397,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79318,1,0,108,1,73546,0,1,0,87,73646,79318,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={106614,1,0,108,1,17441,0,1,0,723,17442,100586,0,1,0,64,100663,106614,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55204,1,0,108,1,36744,0,1,0,91,36842,37064,0,1,0,112,37183,37292,0,1,0,49,37348,37577,0,1,0,45,37629,55204,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",119},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",6206},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",3420},{"JetCabin",29971},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",5854},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",565},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",640},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",906},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
G.opening=shared.NYDOpening if G.opening and not G.opening.done then G.opening.G=G else G.opening=module("Opening").new(G,player)end 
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
if tip and tip[5]then 
local o=rig.body.PrimaryPart.CFrame*C(tip[1],tip[2],tip[3]-.62)*A(0,math.pi/2,0)
local tube=G.part(rig.body,o,V(1.3,.46,.46),0x8D9296,Enum.Material.Metal,Enum.PartType.Cylinder)tube.Name="ExhaustTube"
G.part(rig.body,rig.body.PrimaryPart.CFrame*C(tip[1],tip[2],tip[3]+.035)*A(0,math.pi/2,0),V(.02,.34,.34),0x08090A,Enum.Material.SmoothPlastic,Enum.PartType.Cylinder).Name="ExhaustTube"
end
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
versionTag.Text="NYD R178"versionTag.Parent=hud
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
if walker.x>R.origin+1700 and walker.x<R.origin+11000 or G.airport.active then G.safe("airport",G.airport.tick,walker,math.min(delta,.12),up)if G.liberty and not up then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end end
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
G.safe("sky",light.rainTick,camera,G.limbo and player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach",hrp and not G.limbo and not player:GetAttribute("InApartment")and not player:GetAttribute("InStore")and hrp.Position.Y<40 and hrp.Position.Y-3 or nil)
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
G.safe("sky",light.rainTick,camera,garage and G.studio or adaptation>.36,not garage and v.y or nil)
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
if here.x>R.origin+1700 and here.x<R.origin+11000 or G.airport.active then G.safe("airport",G.airport.tick,here,dt)end
flow.footMode=true flow.realCar=G.story and G.story.car or v
flow:update(here,dt,false,D,index,palette[paint])
flow.footMode=false flow.realCar=nil
if G.pump then G.pump()end
if G.posts then G.safe("posts",G.posts,dt)end
if os.clock()>=(G.shopTick or 0)then G.shopTick=os.clock()+.18 show(here.x,here.z,false)end
G.photo.tick(dt)
if G.shine and rig and rig.skin then G.shine.tick(dt,rig.bodyCF,rig.skin.meta and rig.skin.meta.dims,flow.cars,not G.limbo)end
motion.tick(dt,false,v,rig,nil)
G.safe("sky",light.rainTick,camera,street.on and(player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach"))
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
car=function()if player:GetAttribute("NoCar")or player:GetAttribute("OnFoot")or G.limbo then return nil end return v end,model=function()return index end})end)module("Hills").at=function()if street.on or G.copter and G.copter.flying then return camera.CFrame.Position.Y end return v and v.y or 1e9 end module("Land").at=module("Hills").at if ok then G.walkin=res else warn("[NYD] walkin: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Garage").client({G=G,R=R,player=player,street=street,Motors=Motors,palette=palette,Walk=module("Walkin"),freeze=G.freeze,chime=function()mix:chime()end,net=function()return G.estateNet end,garage=function()return G.estate and G.estate.garage()or{}end,
look=function(id)return G.estate and(G.estate.look(id))or 1 end,mods=function(id)return G.works and G.works.mine(id)or nil end,veil=function(on,t)if G.estate then G.estate.veil(on,t)end end,beach=function()return G.estate and G.estate.beachBays()end,
bay=function(f,k)local E=module("Estate")return E.room(f)*E.bay(k)end})end)if ok then G.garage=res else warn("[NYD] garage: "..tostring(res))end end 
do local ok,res=pcall(function() 
return module("Pools").client({G=G,player=player,street=street,sound=function(id,volume,rate)if mix.muted then return end local s=Instance.new("Sound")s.SoundId=id s.Volume=volume s.PlaybackSpeed=rate s.Parent=game:GetService("SoundService")s:Play()game:GetService("Debris"):AddItem(s,4)end})end)if ok then G.pools=res else warn("[NYD] pools: "..tostring(res))end end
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
local more={}do local shelf=root.Parent:FindFirstChild("NYDAssets")local own=Motors[index]if shelf then for _,n in ipairs({own and own.asset and own.asset.."_v3"or "","gun_pistol","r126_street"})do more[#more+1]=shelf:FindFirstChild(n)end local n=0 for _,m in ipairs(shelf:GetChildren())do if m.Name:match("_t3$")and n<26 then n+=1 more[#more+1]=m end end end end
if#places>0 then G.safe("warm",module("Opening").warm,places,street.on and not film and 170 or 300,9,function(k)ui:progress(.7+.29*k)say("УЛИЦЫ И МАШИНЫ   "..math.floor(k*100).." %")end,more)end
if film and G.start then G.start.film()end
if not film and not garage and#places>0 and not G.ride and not(G.story and G.story.on)then G.dive=module("Opening").dive(2.9,player:GetAttribute("InApartment")~=false and player:GetAttribute("InApartment")~=nil,function()G.dive=nil end)end
end
G.loadTook=os.clock()-G.bornAt ui:progress(1)
if street.on and not(G.career and G.career.guiding())then
for _,tip in ipairs({{1,"ДОБРО ПОЖАЛОВАТЬ ДОМОЙ"},{5,"ЛИФТ ВНИЗ   •   ТАМ ВАШ ПАРКИНГ С МАШИНАМИ"},{40,"КАРТА ГОРОДА — НАЖМИТЕ НА КРУГЛЫЙ РАДАР"}})do
task.wait(tip[1])
if street.on then ui:message(tip[2],4.5,now)end
end
end
end)
task.spawn(function()
local frames={}
local halts,things,lua0={},0,0 local stats=game:GetService("Stats")local function count()local ok,n=pcall(function()return stats.InstanceCount end)return ok and n or 0 end
local conn=run.RenderStepped:Connect(function(dt)frames[#frames+1]=dt
local spent=(G.frameCost or 0)-lua0 lua0=G.frameCost or 0 if#frames%15==0 and dt<=.045 then things=count()end
if dt>.045 and not G.opening and#halts<40 then local n=count()local c=camera.CFrame.Position halts[#halts+1]={dt,string.format("%d/%d%+d@%d,%d%s",dt*1000,spent*1000,n-things,(c.X-R.origin)/10,c.Z/10,G.lastBuilt and os.clock()-G.lastBuilt[2]<.4 and G.lastBuilt[1]or "")}things=n end end)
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
table.sort(halts,function(a,b)return a[1]>b[1]end)local halt={}for i=1,math.min(5,#halts)do halt[i]=halts[i][2]end part.halts=#halts table.clear(halts)if G.loadTook then part.load=math.floor(G.loadTook)part.first=shared.NYDOpening and math.floor(os.clock()-shared.NYDOpening.born)or 0 part.came=shared.NYDOpening and math.floor((shared.NYDOpening.G and shared.NYDOpening.G.bornAt or 0)-shared.NYDOpening.born)or 0 G.loadTook=nil end part.heap=math.floor(gcinfo()/1024)
local rows,words={},{}for name,h in pairs(G.heavy)do rows[#rows+1]={name,h[1]/n*1000,h[2]*1000}end table.sort(rows,function(a,b)return a[2]+a[3]*.05>b[2]+b[3]*.05 end)
for i=1,math.min(4,#rows)do words[i]=string.format("%s %.1f/%.0f",rows[i][1],rows[i][2],rows[i][3])end if#halt>0 then words[#words+1]="| "..table.concat(halt," ")end table.clear(G.heavy)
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
guard("ride84",function() 
local Ri=module("Ride")local V=Vector3.new local rnd=Random.new(5)
local worst,turn,size=0,0,0 for _=1,60 do local items={}local f=CFrame.new(-10040+rnd:NextNumber(-900,900),rnd:NextNumber(0,60),rnd:NextNumber(-900,4000))*CFrame.fromOrientation(rnd:NextNumber(-.2,.2),rnd:NextNumber(-3,3),rnd:NextNumber(-.2,.2))
for i=1,26 do items[i]={id=i,kit=rnd:NextInteger(1,58),color=rnd:NextInteger(0,16777215),cf=f*CFrame.new(rnd:NextNumber(-230,230),rnd:NextNumber(-6,6),rnd:NextNumber(-230,230))*CFrame.fromOrientation(0,rnd:NextNumber(-3,3),0),flags=rnd:NextInteger(0,255),tyres=rnd:NextInteger(0,15)}end
local b=Ri.pack(70000,123456.789,f,190,items)size=buffer.len(b)local s=Ri.unpack(b)assert(s and#s.items==26 and s.time==123456.789 and s.serial==70000%65536)worst=math.max(worst,(s.frame.Position-f.Position).Magnitude)for i,q in ipairs(s.items)do local w=items[i]assert(q.id==w.id and q.kit==w.kit and q.color==w.color and q.flags==w.flags and q.tyres==w.tyres)worst=math.max(worst,(q.cf.Position-w.cf.Position).Magnitude)turn=math.max(turn,math.acos(math.clamp(q.cf.LookVector:Dot(w.cf.LookVector),-1,1)))end end
report("RIDE84 packet",size,"bytes, off by",string.format("%.3f studs, %.2f degrees",worst,math.deg(turn)))assert(size<=880 and worst<.05 and turn<.06)assert(Ri.unpack(buffer.create(5))==nil)
do local clock,track=Ri.clock(),Ri.track()local sent={}local t=0 while t<20 do sent[#sent+1]={at=t+.06+rnd:NextNumber(0,.05)+(rnd:NextNumber()<.04 and .1 or 0),t=t}t+=1/12 if rnd:NextNumber()<.05 then t+=1/12 end end table.sort(sent,function(a,b)return a.at<b.at end)
local function place_(t)return CFrame.new(math.sin(t*.4)*300,0,-150*t)*CFrame.Angles(0,math.sin(t*.4)*.6,0)end local i,last,big,behind=1,nil,0,0 for k=1,1100 do local now=1000+k/60 while sent[i]and 1000+sent[i].at<=now do clock.heard(sent[i].t+50,1000+sent[i].at)track.add(sent[i].t+50,place_(sent[i].t))i+=1 end local c_=clock.now(now)if c_ and k>90 then local p=track.at(c_-Ri.DELAY).Position if last then local step=(p-last).Magnitude big=math.max(big,math.abs(step-193/60*1))end last=p behind=math.max(behind,(p-place_(now-1000).Position).Magnitude)end end
report("RIDE84 uneven steps at most",string.format("%.2f studs, behind the real car %.0f studs",big,behind))assert(big<2.6,"it stumbles")end
local S=H.atelier.ride local K=G.ride assert(S and K,"module missing")local Players=REAL:GetService("Players")local bag2=Instance.new("Folder")bag2.Name="RideMate"bag2.Parent=workspace
local gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="RideMateR15"gch.Parent=workspace
local mate=proxy(bag2,{UserId=7654324,Name="Mate",DisplayName="Напарник",Character=gch,Parent=Players,IsA=function(_,c)return c=="Player"or c=="Instance"end,IsFriendsWith=function()return false end})guestTestPlayers[#guestTestPlayers+1]=mate guestTestOutbox[mate]={}
H.profile[mate]={cash=5000,owned={studio=true},life={},gear={},ammo={},rev=0}
local function got(name,op)local n=0 for _,a in ipairs(guestTestOutbox[mate])do if a.remote==name and a[1]==op then n+=1 end end return n end
local X=R.origin-640+13
local carAt={x=X,y=0,z=1500,yaw=math.pi}for i,m in ipairs(Motors)do if m.name=="SOVEREIGN"then carAt.i=i end end
mate:SetAttribute("OnFoot",false)mate:SetAttribute("NoCar",false)mate:SetAttribute("Wanted",2)for _,k in ipairs({"InApartment","InParking","Studio","InStore"})do mate:SetAttribute(k,false)end
local function drive_()for _,f in ipairs(handlers.Drivers)do f(mate,carAt.x,carAt.y,carAt.z,carAt.yaw,0,carAt.i,0x203040,0)end remote("Drivers").OnClientEvent:Fire(mate.UserId,carAt.x,carAt.y,carAt.z,carAt.yaw,0,carAt.i,0x203040,0)end
player:SetAttribute("RideSeat",nil)onFoot(V(X+7,3.2,1500))hold_("ak")for _=1,12 do drive_()frames(2)task.wait(.11)end
local a=flow.remote[mate.UserId]assert(a and a.obj,"his car is not here")street.doorAt=0 frames(3)local pr=a.obj.PrimaryPart:FindFirstChild("RideAlong")report("RIDE84 prompt",pr and pr.Enabled,pr and pr.ObjectText)assert(pr and pr.Enabled,"no prompt")
S.sit(me,mate)assert(S.driver(me)==mate and player:GetAttribute("Ride")==mate.UserId,"not seated")frames(3)task.wait(.2)frames(3)assert(street.ride and street.ride.uid==mate.UserId,"the device does not know")assert(flow.closed,"my own street still drives")
local kits={}for i,n in ipairs(K.kits)do kits[n]=i end local serial=0 local z0=1500 local t0=os.clock()local wreck=false
local function packet()serial+=1 local t=os.clock()-t0 local z=z0+60*t carAt.z=z local f=CFrame.new(X,.03,z)*CFrame.Angles(0,-math.pi,0)
local list={{id=5,kit=kits.taxi_t3,color=0xF2B30C,cf=f*CFrame.new(9,0,-26),flags=0,tyres=0},{id=6,kit=kits.corolla_t3,color=0x335577,cf=f*CFrame.new(-9,0,22),flags=32,tyres=0},{id=9,kit=kits.police97_t3,color=0xFFFFFF,cf=f*CFrame.new(3,0,34),flags=wreck and 7 or 4+16+128,tyres=0}}
K.heard(Ri.pack(serial,t+500,f,60,list),os.clock())end
for _=1,40 do packet()drive_()for _=1,3 do frames(1,1/30)end task.wait(.03)end
local n=0 for _,o in pairs(K.bodies)do if o.obj then n+=1 end end local ghost_=K.bodies[9]report("RIDE84 bodies",n,"kits",K.bodies[5]and K.bodies[5].obj:GetAttribute("Kit"),ghost_ and ghost_.obj and ghost_.obj.Name)assert(n==3 and ghost_.obj.Name=="PoliceCar","his street is not shown")
local hrp=player.Character.HumanoidRootPart local rel=a.obj:GetPivot():PointToObjectSpace(hrp.Position)local mine_,o1,o2=0,Ri.place(Motors[carAt.i],G.trafficSkins[a.obj].meta,1)report("RIDE84 I sit at",string.format("%.1f %.1f %.1f",rel.X,rel.Y,rel.Z),"window",tostring(o2),"armed",AR.held()~=nil)assert((rel-o2).Magnitude<1.2,"not at the window")
local up=0 for _,c_ in ipairs(flow.cars)do if c_.obj then up+=1 end end assert(up==0,"two streets at once")
local cf=ghost_.obj:GetPivot()local from=hrp.Position+V(0,1.3,0)local rp=RaycastParams.new()rp.FilterDescendantsInstances={player.Character,a.obj}local at_=cf*V(0,2.2,-7)local h_=workspace:Raycast(from,(at_-from)*1.4,rp)report("RIDE84 ray meets",h_ and h_.Instance:GetFullName():sub(-40))guestTestOutbox[mate]={}
for _=1,3 do street.confirm(from,h_ and h_.Position or at_,true,false,true,rp,"ak",true,1)end task.wait(.2)report("RIDE84 hits told",got("RideNet","hit"),"blasts",got("RideNet","blast"))assert(got("RideNet","hit")==3,"he does not hear of it")
G.wave(cf.Position+V(4,1,0),20,30,true,0)task.wait(.2)assert(got("RideNet","blast")==1,"the blast is not told")
player:SetAttribute("Wanted",0)local s0=mate:GetAttribute("Wanted")H.atelier.crime.sum[mate]=0 for _=1,3 do for _,f in ipairs(handlers.ArmsNet)do f(me,"copcar")end task.wait(.8)end report("RIDE84 stars me",player:GetAttribute("Wanted"),"driver",s0,"->",mate:GetAttribute("Wanted"),"sum",H.atelier.crime.sum[mate])assert((player:GetAttribute("Wanted")or 0)==0 and H.atelier.crime.sum[mate]>=40,"the driver is not blamed")
wreck=true for _=1,14 do packet()drive_()frames(3,1/30)task.wait(.03)end report("RIDE84 the patrol car burns",ghost_.burnt)assert(ghost_.burnt,"it does not burn here")
local shot,pics=shooter()_G.NYDVIEW=Vector2.new(844,390)frames(3)G.placeExit()frames(3)shot("phone_ride")_G.NYDVIEW=Vector2.new(1180,820)frames(2)G.placeExit()frames(2)shot("land_ride")report("RIDE84 engine",(select(1,G.ride.engine(.03,v))or{}).name,string.format("%.2f",select(2,G.ride.engine(.03,v)).rpm))
report("RIDE84 button",exitButton.Visible,exitButton.Text)assert(exitButton.Visible and exitButton.Text:find("ВЫЙТИ"))
footAction()task.wait(.3)frames(4)report("RIDE84 out",player:GetAttribute("Ride"),street.ride,"at",tostring(player.Character.HumanoidRootPart.Position),"car z",math.floor(carAt.z))assert(not street.ride and not S.driver(me)and not flow.closed and next(K.bodies)==nil,"still inside")assert((player.Character.HumanoidRootPart.Position-V(carAt.x,3,carAt.z)).Magnitude<16,"left behind")
guestTestOutbox[mate]={}player:SetAttribute("OnFoot",false)player:SetAttribute("Wanted",0)index=carAt.i spawn()place({x=X,y=0,z=1300,yaw=math.pi})v.speed=0 frames(6)wait_(1.2)
mate:SetAttribute("Wanted",3)mate:SetAttribute("OnFoot",true)gch.HumanoidRootPart.Anchored=false gch:PivotTo(CFrame.new(X+7,3.2,v.z))task.wait(.2)for _,f in ipairs(handlers.RideNet)do f(mate,"ask",me.UserId)end task.wait(.3)frames(3)local box_=pg:FindFirstChild("NYDRideAsk")report("RIDE84 question",box_~=nil)assert(box_,"nobody asks me")_G.NYDVIEW=Vector2.new(844,390)ui:layout(844,390)frames(3)G.placeExit()frames(2)shot("phone_ask")_G.NYDVIEW=Vector2.new(1180,820)ui:layout(1180,820)frames(2)
for _,f in ipairs(handlers.RideNet)do f(me,"answer",mate.UserId,true)end task.wait(.3)frames(3)box_:Destroy()assert(S.driver(mate)==me,"he does not sit")report("RIDE84 stars: mine",player:GetAttribute("Wanted"),"his",mate:GetAttribute("Wanted"))assert(player:GetAttribute("Wanted")==3 and mate:GetAttribute("Wanted")==0)
local cop for q=1,1500 do v.speed=60 v.yaw=math.pi v.travel=math.pi v.x=X v.failed=false flow.protect=flow.time+3 if v.z>3900 then v.z=1300 end frames(1,1/30,10)for _,k in ipairs(street.cops)do if(k.v.x-v.x)^2+(k.v.z-v.z)^2<200^2 and not k.dead then cop=k end end if cop then break end end assert(cop,"no police")
local b=K.packet local s=b and Ri.unpack(b)report("RIDE84 I tell him of",s and#s.items,"bodies in",b and buffer.len(b),"bytes, streams",got("RideStream",b))assert(s and#s.items>0)
local rel2=rig.body.PrimaryPart.CFrame:PointToObjectSpace(gch.HumanoidRootPart.Position)report("RIDE84 he sits at",string.format("%.1f %.1f %.1f",rel2.X,rel2.Y,rel2.Z))assert(rel2.Magnitude<8,"he hangs behind the car")v.speed=0 frames(3)report("RIDE84 can send him out",street.dropButton.Visible)assert(street.dropButton.Visible)
local id local s2 for _=1,40 do v.speed=0 frames(2,1/30,10)task.wait(.03)s2=Ri.unpack(K.packet)for _,q in ipairs(s2.items)do if(q.cf.Position-cop.model:GetPivot().Position).Magnitude<6 and Ri.has(q.flags,4)then id=q.id end end if id then break end end assert(id,"the patrol car is not in the packet")
local hits=0 for _=1,60 do K.struck(id,V(0,2,-7.5),V(0,0,1),2,mate.UserId)hits+=1 if cop.dead then break end end report("RIDE84 his bullets",hits,"the patrol car is done",cop.dead)assert(cop.dead,"it cannot be destroyed")task.wait(.3)report("RIDE84 he hears of it",got("RideNet","done"))assert(got("RideNet","done")>=1)
player:SetAttribute("OnFoot",true)S.tick()task.wait(.2)assert(not S.driver(mate)and got("RideNet","out")==1,"he stays in an empty car")_G.DUMP=table.concat(pics,"\n")
mate:SetAttribute("OnFoot",true)table.remove(guestTestPlayers)player:SetAttribute("Wanted",0)chase.clear()report("RIDE84 PASS")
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
guard("jets171",function() 
local V=Vector3.new local X=R.origin local Je=module("Jets")local Co=module("Copter")local So=module("Solara")local P=Je.ports(R)local S=H.copter local K=G.copter local J=K.jets assert(J and S.jets,"no jets")
local flat={floor=function()return 0,false end,block=function()return nil end}
for _,m in ipairs(Je.models)do
local s={x=0,y=0,z=0,yaw=math.pi/2,ground=true}local off,t=nil,0 for _=1,1200 do t+=1/30 local e=Je.step(m,s,0,s.speed and s.speed>m.lift and 1 or 0,1,1/30,flat)if e=="off"then off=s.x break end assert(e~="crash")end
assert(off and off<1500,"cannot leave the ground")for _=1,600 do Je.step(m,s,0,s.pitch<.3 and .6 or 0,0,1/30,flat)end local high=s.y for _=1,900 do Je.step(m,s,0,0,1,1/30,flat)end local fast=s.speed
local yaw0=s.yaw for _=1,90 do Je.step(m,s,1,0,0,1/30,flat)end local turned=math.deg(s.yaw-yaw0)
local e_ for _=1,6000 do e_=Je.step(m,s,0,s.y>60 and -.5 or -.12,-1,1/30,flat)if e_ then break end end assert(e_=="touch","soft landing: "..tostring(e_))local at=s.x local z0=s.z for _=1,900 do Je.step(m,s,0,0,-1,1/30,flat)if s.speed<1 then break end end
report("JETS171",m.id,"leaves the ground after",math.floor(off),"m in",string.format("%.1f s",t),"high",math.floor(high),"top",math.floor(fast),"turns in 3 s",math.floor(turned),"rolls out",math.floor(math.sqrt((s.x-at)^2+(s.z-z0)^2)),"sink",string.format("%.1f",s.sink))assert(high>200 and fast>m.top*.93 and s.ground and s.speed<1)
for _,from in pairs(P)do local q=Je.route(R,m,from)local u,v,t2=0,0,0 local a={x=X+q.x,y=from.y,z=q.z}local top,steep=0,0 while u<q.all-1 and t2<400 do local _,_,w=q.at(u)v=v<w and math.min(w,v+m.push*.1)or math.max(w,v-9)v=math.max(v,14)u=math.min(q.all,u+v*.1)t2+=.1 local y,z=q.at(u)local b={x=X+q.x+q.dir*u,y=y,z=z}assert(Co.legal(m,a,b,.1),"the server would stop the autopilot at "..math.floor(u))steep=math.max(steep,math.abs(b.y-a.y)/math.max(1,v*.1))top=math.max(top,y)a=b end
report("JETS171 route",m.id,"from",from.id,string.format("%.0f s",t2),"highest",math.floor(top),"steepest",string.format("%.2f",steep),"stops at",math.floor(a.x-X),"z",math.floor(a.z))assert(a.x-X>q.to.x0+20 and a.x-X<q.to.x1-20 and math.abs(a.z-q.to.z)<1 and steep<.45 and t2<110)end
end
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")local t0=os.clock()while not(shelf:FindFirstChild("r171_jet_honda")and shelf:FindFirstChild("r178_jet_global7")and shelf:FindFirstChild("r171_jet_g650")and shelf:FindFirstChild("r171_jet_phenom")and shelf:FindFirstChild("jet_hall"))and os.clock()-t0<80 do wait_(.5)end
local pr=H.profile[me]player:SetAttribute("Wanted",0)pr.life=pr.life or{}pr.life.heli=nil S.show(me)pr.cash=4e7 local ch=onFoot(V(X+6560,4,2420))local hrp=ch.HumanoidRootPart for _=1,60 do live_(.2)if#J.stands==4 then break end end
report("JETS171 hall: machines",#J.stands,"building",workspace:FindFirstChild("NYDJetline")and workspace.NYDJetline:FindFirstChild("Hall")~=nil)assert(#J.stands==4 and workspace.NYDJetline:FindFirstChild("Hall"),"the hall is empty")
for i,u in ipairs(J.stands)do local n=0 for _,p in ipairs(u.parts)do if p:IsA("MeshPart")then n+=1 end end local c,z=u.model:GetBoundingBox()report("JETS171 stands",Je.models[i].id,"meshes",n,"size",math.floor(z.X),math.floor(z.Y),math.floor(z.Z),"at",math.floor(c.X-X),math.floor(c.Z),"rotor",u.disc~=nil)assert(n>=4 and z.X>Je.models[i].span*.8 and not u.disc)end
local shot,pics=shooter()near(V(X+6690,3,2470))live_(.4)assert(K.open==nil or J.open(1),"the card does not open")live_(.5)assert(G.showroom.on and G.showroom.on.hall==J.hall,"closed at once")shot("phone_card")G.showroom.close()live_(.2)
near(V(X+3000,3,1500))S.buy(me,"honzajet",4)assert(not(pr.life.heli and pr.life.heli.own.honzajet),"bought from the city")near(V(X+6560,4,2420))live_(.3)pr.cash=1000 S.buy(me,"honzajet",4)assert(not(pr.life.heli and pr.life.heli.own.honzajet),"without money")pr.cash=4e7
S.buy(me,"honzajet",4)local q=Co.read(player:GetAttribute("Copter"))report("JETS171 bought",pr.cash,"stands at",q and math.floor(q.x-X),q and math.floor(q.z))assert(pr.cash==4e7-2900000 and q and q.id=="honzajet"and math.abs(q.z-2250)<1,"not on a stand")
local function frames_(s)for _=1,s*30 do frames(1,1/30)if K.flying and K.flying.jet==nil and _%3==0 then local s_=K.flying.s S.move(me,s_.x,s_.y,s_.z,s_.yaw,s_.pitch or 0,s_.roll or 0)task.wait(.05)end end end
near(V(q.x-9,3,q.z-13))for _=1,10 do live_(.1)end S.board(me)for _=1,10 do live_(.1)end assert(S.fly[me]and K.flying and K.flying.m.jet,"did not sit down")assert(player.PlayerGui.NYDJet.Enabled,"no buttons")live_(.3)shot("phone_sit")
local function trip(what) 
assert(J.auto(),"autopilot does not answer")for _=1,80 do live_(.05)if K.flying and K.flying.auto then break end end assert(K.flying.auto,"not on the strip")local f=K.flying local s=f.s local n,bad,far=0,0,0 local pic={}
local side=f.auto.q while K.flying==f and f.auto and n<6000 do frames(1,1/20)n+=1 if n%2==0 then local w=S.fly[me]w.t=os.clock()-.11 local before=w.bad S.move(me,s.x,s.y,s.z,s.yaw,s.pitch,s.roll)if w.bad>before then bad+=1 end end if n%12==0 then task.wait()end
local u=f.auto and f.auto.u or 1e9 for k_,at in pairs({roll=side.up*.6,climb=side.up+2200,high=side.far*.5,down=side.far-500,stop=side.far+600})do if not pic[k_]and u>=at then pic[k_]=true local c_=workspace.CurrentCamera local v=c_:WorldToViewportPoint(V(s.x,s.y+4,s.z))report("JETS171 shot",what,k_,"u",math.floor(u),"y",math.floor(s.y),"speed",math.floor(s.speed),"jet on the screen",string.format("%.2f %.2f",v.X/c_.ViewportSize.X,v.Y/c_.ViewportSize.Y),"away",math.floor((c_.CFrame.Position-V(s.x,s.y,s.z)).Magnitude))assert(v.Z>0 and v.X>0 and v.X<c_.ViewportSize.X and v.Y>0 and v.Y<c_.ViewportSize.Y,"the camera looks away: "..k_)shot("phone_"..what.."_"..k_)end end end
report("JETS171 trip",what,"frames",n,"refused steps",bad,"time",string.format("%.0f s",n/20))assert(bad==0 and n<5990)for _=1,70 do live_(.05)if not K.flying then break end end end
trip("there")for _=1,20 do live_(.1)end local d=(hrp.Position-V(X+So.AT.X,0,So.AT.Z))local at=pr.life.heli.at report("JETS171 arrived: stands at",math.floor(d.X),math.floor(hrp.Position.Y),math.floor(d.Z),"jet at",math.floor(at[1]-So.AT.X),at[2],math.floor(at[3]-So.AT.Z),"flying",K.flying~=nil)assert(not K.flying and math.abs(d.X)<400 and d.Z>-200 and d.Z<-60 and math.abs(at[3]-So.AT.Z+132)<1,"not on the island's stand")
assert(hrp.Position.Y>1 and hrp.Position.Y<12,"fell through")
near(V(X+So.AT.X+40,5,So.AT.Z-60))live_(.3)assert(S.jets.take(me),"no charter")assert(player:GetAttribute("Charter")=="liberty")assert(not S.jets.take(me)or true)q=Co.read(player:GetAttribute("Copter"))near(V(q.x-9,4,q.z-13))live_(.3)S.board(me)for _=1,10 do live_(.1)end assert(K.flying,"not aboard")
local cash=pr.cash J.auto()for _=1,80 do live_(.05)if K.flying.auto then break end end S.fly[me].lined=os.clock()-20 assert(not S.jets.skip(me),"a charter was left out")for _=1,40 do live_(.05)if not K.flying.fade then break end end K.flying.auto=nil K.flying.s.speed=0 K.flying.s.ground=true trip("back")for _=1,20 do live_(.1)end report("JETS171 charter paid",pr.cash-cash,"at",math.floor(hrp.Position.X-X),math.floor(hrp.Position.Z))assert(pr.cash-cash==Je.PAY.honzajet,"not paid")assert(not player:GetAttribute("Charter"))assert(not S.jets.take(me),"again at once")
pr.life.heli.own.globe=1 pr.life.heli.on="globe"near(V(X+6560,4,2420))live_(.2)assert(S.jets.call(me),"does not come")q=Co.read(player:GetAttribute("Copter"))assert(q.id=="globe")near(V(q.x-14,4,q.z-34))live_(.3)S.board(me)for _=1,10 do live_(.1)end assert(K.flying and K.flying.m.id=="globe")J.auto()for _=1,80 do live_(.05)if K.flying.auto then break end end
assert(not S.jets.skip(me),"left out at once")S.fly[me].lined=os.clock()-20 assert(S.jets.skip(me))for _=1,10 do live_(.1)end report("JETS171 left out: at",math.floor(K.flying.s.x-X),math.floor(K.flying.s.z))assert(K.flying.s.x-X>20000 and math.abs(S.fly[me].x-K.flying.s.x)<1)
local s=K.flying.s s.x,s.y,s.z=X+20000,60,1700 s.ground=false s.speed=300 s.pitch=-.3 do local w=S.fly[me]w.x,w.y,w.z=s.x,s.y,s.z end cash=pr.cash K.press(0,-1,0)for _=1,200 do frames(1,1/30)if not K.flying or K.flying.sent then break end end assert(not K.flying or K.flying.sent,"flies under the sea")S.crash(me)live_(.6)report("JETS171 crash costs",cash-pr.cash,"waits at",pr.life.heli.at[1],pr.life.heli.at[3])assert(cash-pr.cash==12000 and not S.fly[me])
K.press(0,0,0)for _=1,20 do live_(.1)end
ch=onFoot(V(X+6560,4,2420))hrp=ch.HumanoidRootPart live_(.5)cash=pr.cash assert(S.taxi(me,"solara"),"no ticket")live_(.2)assert(K.flying and K.flying.taxi=="solara","no film")for i,t in ipairs({2,6.5,10.5,15})do while K.flying and K.flying.t<t do frames(1,1/20)end assert(K.flying,"film over at "..t)local c_=workspace.CurrentCamera local p=K.flying.s local v=c_:WorldToViewportPoint(V(p.x,p.y+4,p.z))report("JETS171 film",t,"jet",string.format("%.2f %.2f",v.X/c_.ViewportSize.X,v.Y/c_.ViewportSize.Y),"u y",math.floor(p.x-X),math.floor(p.y),"camera",math.floor(c_.CFrame.Y))shot("phone_film"..i)end
S.taxis[me].done()live_(.4)for _=1,60 do frames(1,1/20)end report("JETS171 ticket",cash-pr.cash,"stands at",math.floor(hrp.Position.X-X-So.AT.X),math.floor(hrp.Position.Z-So.AT.Z),"film over",K.flying==nil)assert(cash-pr.cash==1500 and not K.flying and math.abs(hrp.Position.X-X-So.AT.X-40)<3)
assert(S.taxi(me,"liberty"),"no way home")S.taxis[me].done()live_(.3)assert(math.abs(hrp.Position.X-X-6560)<3)while K.flying do frames(1,1/20)end
pr.life.heli=nil S.show(me)_G.DUMP=table.concat(pics,"\n")report("JETS171 PASS")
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
-- 1798808826
