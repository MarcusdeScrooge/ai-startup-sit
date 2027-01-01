local PART={roads176=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Stock","Pools","Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("@	Sa0gA<clx]hgt>2Cuy*VcUU+9QfDcJl(/@l8#NI9cMRRMS,n<3F_9=~dwBa,5`3pO'2 /& {CE-MgYgL'-HE1g$*zCUGzL*H	?'4EnyL*edey-Dru8nQO</|ME4~sRJ%QbGf'4[du`}}mfzQPaDk`u>@5o?v3G(fB=BSwn>vfRjMaCU!|pH?_{w,_#j 5	,Ej3';Ho0/:L[]<&0A1m;Ev?-6zkKi~sG*i<7<Mz|A*aY=?P^SMsFao4jN!^-P_e_y^*E	m!!&|;gwPj 1z#2M`}.lM|1P7(=y<jnHS.DG,&sknS-F'mh^x(u	/e<#l0+c-klLQlwdb5F=j3k<]8xag{umc~T!NtM;rU[w$KRFGQ2BBH{&=1[l:Y&e(4=yT+Bu_/eK&oC	!7{KklRMMIdv:r[.	x)z4A{4;a&'.]b(|5m|P~h!7+&sI@Jf5h %5Px(}'b	d/vknG.yc9O('{#p&>v-Y0z.1RAH+9JYx{qn%-sxXTO]D9X&[g[&L|3wR)( soq?3`1>[jm6NE9^7a6GsbH<(4+Xq8}bB3X^w*F3v$#-&S	(!*tlF$4k1)Hda Z/P*B*[<f '	1PQ)a0	>T@hwkA0y7h)n	R~G$E'	pE's}|!9rSe(MxH'`!a^7].bf[R@po+*NHq?r1By7e?U.,Tg&OV$G<%upO3b=_X9.r74`J@<375+@l9~c!7] kaD:=E .OQzwOEUjI#eR<f9~T>6p%	WXH+Qd#N  ^$j[]?`Ly[ExX/XZznQ +i[Uptgj_+W^Wfsw~h[R!.D;L^leH	Y?w3Z paP4Ox0mcWLVG_NH7JWQLeKK7o4?3.-3`Q{80!5M2}<%Tkzv	ft[QIO&n%CYUOqj[*S4}xT:2d4Gm|faLQ1{.0NILZ#+zN#>ED0wbIU08T{RX#A<^Qs)X<8$1l&-{Hv^pL$W?v=Q`T_:2zZ(HF9$Pcd~/H<G-@$GPY{	Jv|DG->3v,X#=-5Ki/,1;aQ)ubY} Z9-	fiv {c@)DeXX&]}<V7r%<p_)Ta)_#xK&r0O<e#f^1S0w!z!Y6L?'?`w-Dsz%2^d2X,^ESC+5~:rkcNu$JNqzA}$UvbKI?;I}`A@o`euhcB_jX1C'kv<J:J0FF<`+#Z/n&Ihb|tu4'SDsO&C40Zbx/9QW*3+j$^]?8^U+n	$8fTW}F7fgwP8^J=bY`zFg7TGEFjA=M*F9!ZD!uA5i9,rc18q8njB6F>.F.ofu7@Sw-Wio-sG|_zGg8v4g/LTGgT<XV.I=AaXq Ye.}0'os'scKsdv!IFb&wC2O.c9z2w?@N!ycU_W_KOHM0Vzz%O&B#-o7^}2joFJuk	_ `o5YmmQ%J1I|c.<3>^F	)Th._!=AC<h` biM3ob~,rXz),XYN;+d1AHMga{L]6md-G=Eh7e2Ed~W2BI|}<?PdD`lIiAe{8LF%YQ	BCu.V.!35<Sgy=V5rA'G!RnAdUrlC}E8a/gH<z`-67f7,cp,A{{YM-G$9Ae{j^65=Lh3Y2pAi4ad!1[=9i+?vB]UE8-06s<0]+J!hIQE~lPh7}hPx'h)mnN	!6hLSyQ}'_5|%o9!y@P``CWW-!RoFal:P~f:F:B)>oy*Q	2rCW>.LZ_Yz,;fQ2Sb,1j~Bw5)	+bOSU,B${bL<Ew}Vpx}w/(<Ycn>#>Y,OB`Ay82J0J((/P~[2@(6HPx ]^b_4#p+`b<OcB%	M?Z<][	^1D|A8VW rn)%OGSDEA.F#*)QLM=C/#DaP,]v|igJ1e0|8E33i_=/rWa4m6~~,6OJZ|rlrq:3v%o>[8KyZUxDZH<_C=q}.CMs8W;A,G@T}91A:[jCJjnMYFLGU<)#nNoCKaLHlK-l)V/'#dvQ:`g3PeTl:nBb6=o_pleo#_43^L:P%|(Y(H.=HwM>mY 6OgSjK*6efIb^alXUe-J> N_iN__r_|B1_3`S=zt[mH1'T]<GAgbbO%%5DjE456nCAfgA+*BguZlEuK|$uDYmX<9{](8/X]	TL	pLw*6SSc#%T2l*cR5)Tt5AK_t`3YfihPgQjx& gbcQOh<2!@`3 zD[~{1^CPs>HoK?10yb5z	aXwfthm=#5jgS7L(Hq21_[7_YxXi	&Nl.6e	.Gqp4m6(WHqk?Hg%Mr]LIE!d<LGK~)Q=IiG5<kFe,_mlR'XT*o+L{M=X%we`6(Y{u(9,tfud^;A`PE>-!-KpiA	JRcq,lyxaDZNCL|6o#YaP<c5eBHUtK4*e}l{gNp9W!'^(4	3xT947]'sx!	'a	ST23YR/(/avq#ChB3Vs!)oxYBtOyPL>,{~HgN2$/SG/@,> [(PBrDy	G0a;S)>9GL<[NLYd-Zc_>]):2_GL!$dQS<vaz?i	lJ7{b#^b`	PKk[Vm>~.NcVG=_*H{Q<:W9)0=+K|(XJL:'B7u=xq~xt/.7q3P<^Nz3!=km%tV1t{B3,Q{U3)EE>RV'#s0t8H-i4@4y7HKYh	}AVb:wvM6k!a'e`Q7Tm[XOm$OrW%hq':*<+Z)T'q $3}Zbn%e^^vFA9f)Xq3#hqj7VYa4U>$qu =nKFec=B=+Ng*}>*(_7^5MPp.$[lh$D8lYIL=!$5@`6o;sdq@*Z(6A#@#d9^nCvGV28(Ko5E`,	3uQue@D#c?Qd1blLJI:@8$~nP(j6&=OL1k[+pcT-S9RxT1%#:d1GTMv{c)jf$c+?SOiG.m,p#-d7#ed)Q=(E.j'tE;6i0g3	dP3gQ|$J}_ez~_]|S2*1Gbo?,Sk98O4pwf)^1knDCNCe	iYg_@|8ZbcTL~YjdGvR|bTZ)I4ImCcPbH#G/o&,/Z7f|?XEqJ'1fY?cJX$> 'MQc{5Lc5/q+5	8BFd0Gb)vL&|qe&gczb_:Lf=v`fL]|C)]FyWB /	00Z&_-y C5G$R'nchP{2W9]B0%1gQC{6/#.h(=}zmgb-iF93,$L&Q=Ru.Q8Jxo!XM p/D|_i(EBzgD9]r]uzO@pO&I)	4O;HHC3H.+L{KbP[37_>nA6:>HD-ZNU7KRa0[)mf-By*'^zyaaz1:$fP; u>p9;6._hPH5.,)wF4a3Z]_kQ+C'F=kca*B[HkogKNJn[,4n#s9i^7g_P4AxP`:Gz.	w7IWMes6ZaUDI+B/WNqdUOvR)1<gv]n%a{:'_HqO/7q?:(D^RPHU`$1ltScnh*P W#,SW('Bet5>*`@RAbnZXnVbFsGvNRL(U+>6+fdHjfiBEkx&E|JF9iLK=sLIXdAYz+(2.H$A	H.5Y#y5.5!:FJ2d5D^W[b(sER2rb^K<jvm;ec,%^VqUA*;SS4E/vMJ{P<U#5fl/Q_J 3@+pf?t@520JC,! $#3927]BcEYv+W-dF].3KPhsX(>2OU)hU7^WY,o2m8{S	V$$/j[?8H&3aJ?3~C~5*]`Bt&F!2Ae+8Y`4(@q&jT23=>;zL9^h=VMBFiS[(M8YXck	vHQvLn!gm<'}q&49dI$JUS-[_SZ9AQO./D-Mh-EP5:+J=vMI;#a+WuC``Z5!c3OBj9^O#if.v'-]QhXWVYMgBx'x)Obi*1][S&5#`[<i>G,yT2n[ _`GC|>~xgU<mD[A2G'.`$ DX0gZRZ[VRmcoV;,gL+vbQd!=C/MYa))Q/@	NwgU	<<j[>c!o%JHp/d=s7#NA,1nU*GU,u]=)c]X^		Dl	?BVeboU/X}Xe2CNe9^Tv53a)~sZUd6*1SlUbO11mYb5G|/8I#a3@	;'b	z0OI{qm(lh;t,%c]aVcED(]5:R;i&6KedaIBnAFw~wa/$+'S,Q(I YnIxkxEKMz)>pSBvDtdW/VKuK~J98I>b	oV;C1qWi4#cLY!;Ci	dvr;gM7I .LL`%`N*MDM|]QR:&8%Lc}Q_ { Fcsr#$8Dj&(E|B9|1NLogf^x+vHZU.fh*(Y'a5E&IW(;S1OZo=C>#7:+!8&vUlaQ5u;Wc#$<PH<Jicz.u	jf8wrxdOThx#,BE{(_?:!{}/FDl2.'8gUMlUWIAL2NHBaal!5MTT@,XsXSb}Qji&+Llty-)%8?bf#Sk[rDC_	1U3TQ-)7*3	.z5,K|_h(/xO>6|;6QvS>9iiC.N1D0J8u|wf;bK^ai>mW>DuM9^A8B?(VC]xt?OR~G9Z/Ub1aa]Qp%Pj<v2n_GrrZ~O&vb3Hc.djb y2%:$[@8)--VzuVfG55`v|IYcG'HbAH_z0hJ2Wa(Zbw6Y#Ujw#!a6P@`/w)+Fu	NNVZ|K4IG3?g6a$[!p<0;C)_}V0-co;paweVi~VH5A5Q5*;]'JfXN]:07;9{APX+{@-z]>2?Y|Ri^@Q(3	3W1M1)PW5(1	!z1vmMpyC C2GU|9-ZmwOcS&) Y9NdyRLQ3$}b;'dP.%'$DAQfVutQO5chP#{g^`bJ?yFQK<Snk;)na:eiJ6L<+bZRIGr<?_;+&K_[}ww:Q)u53%|MTuW%p{S6|(>IwtYkw>nTSauY9HMD_SG}Q2vc<C+27CPzH[SaUZ4sV'aHoNUb	Ho*DvP`a,xP.+ONR>U@mR0kk,W?lWq7 B@t$ts]<7zn&aClNo6{F-Z3)T1EpR&BnFaswb90aGPQETZj$cxHlB%KTrpN&KcY|oh27VhcfXpdW`^7xHa2A'B	%	+7RkwX3J~#/j^@UAVM@[jx95eW$BJ}zc|'k$P*1VXX.tjpplmJO]48KZ)<9[r)3v8#6KqGzq	`jz7(^ 8T[A<EEiTl.WR:VAdLE?JD==5P]j,65aA0S|7RI|8AS18$t<?Y|iG8jz|mUZ2T6Bc$jK=yIBd2'sPR	HTWZ[q-/BFksqIN'u4sl8A=86z&5T[KHFF#c)e(!QH])b+>#]T ddaUFEN'ibFY+hC	F:~0 dk!FPP=Ds@ /#>krdw4WXi^PzZ(&q{ez?O5~(tSw.Aj#IlaG+U7yWp=,=mCEQwwBGK4SDi(2&m}O({+vU6u>.k7<N?i	i?oM.4*0'*.;(I@R>vy6&PCg1=%D=g^,{Q+.r{BT~ISDx4=B0PX.E!cLq]Ap#L{HkH[O0S*fiM=!W_o[|g}C` Zy>4^5:/+vbZw1Lr)%b&vVl]',;48WN=zYz7]d6SK~AhDnS-9iNv'410n)(3bMO17_>~6	%N%5Ac,d,5)aHZe]pU6;k)+0dp#vx-cD@2Hy6}:MOhQxyjAk-MF*[RK~aM[MhL;+$m/U7kGSeWGyiCl/4dN#C:y6w5	A4uH/~!aq+9i2r5'*@E&ho.79-	mX!?h8QwIkw1X*k5MW0+l%J_h52 xX)@!V7{K!UmdC[Q Z/OQKRM^OQByg-b 7uD)#w~EROyHI:6RhdRMLQ~E4'ZUY}1.>br^s%P!0F%{JYA,1t|XP![^g1ZaOL@/qJ{v,<V:[^z)'TZyXP,<2A_C8Wq_~v6PXv#t!nk],lL2(3c%_rVR5gL$_K5TWHeH|U?KaMkLTKqyV(K?n%`9>f	Ec 76Q/F.3)^X& U:^8C'@Kq^LKFL)uNBjT$5c:fC#<!OlTZwQrgM!!)'1*[MJFV]7Z~W<x|X^o5BG7;DdL*mF^/J2ZkLl}y{WcT>bf	g^	lHD7tbA4=#2s*czzTBT9''>F6W&slU=^{;Fyd+!HH8[P/N5P1M6qBK,7mdn2'K#E/^#A.;|5|	Qac5~c/rE'E8{H@Spys<wgUTp1$Nlm2.Bde`L.%bDc8)bab7WK>(}oCvRHaKUufb?TEQ_0r:VUZY,s5PKu:b*-+&]GMzr0'^gRNRZV<R@pm^*?O]eB@FEp#-xGX_z(.QPHou*vfFKs;#aNl_O0+N^![EO,58j2iW`|zqZDL7}Qx=e~hAvK!p3Op=.(z7nMvuOE9_+Y%~cA=HgHz@SFR7)D@Tb]e>P~!/a+8crU/E(yu`.w7;aGoR*GiL999dW:n88EDAvJcOo(&h#,.zE(UK^QTZ0j*!sYShI@'-9gF~ HVF$,/&R|46a^P[`:!S_focnLJh~d,Wxq!UP{<_z.>'tQWfHGO@,-acUc.:3?}Nc.oMZ>pqF(8[4Dp1cSlZH<!y,]4:Pz@_MU/-l_8G{8#y)$RRw)_@^6=k!9OK5lW=56T8W@BN;Qi0g'q9KDMr6S%YzMeZ~=8/olw%PW}8,9@SXK?_}d=0e1vI?VPv,6B^(7fLOsRAXV;Mg-YB{>,65x*YF	HeO-U5&xRsU_g(o&;Oi6&C-Qy>ZpP?|iD7L|m7BH0V	OA	Y2OfTD{t,|E}&Vys_O,6PZ_Ey-:B_-_VN2oUB1J5nq0E@_b6;O	7[wfd_04)BHZp}B$@<aoKIBatc05g.ajG:^v_lG	p#zu|S52Pm	QTO(TRkeDfy[e/<2B=#oeshZw/y(y3d:dpM`^f20/R$LQS^K&byBobx&99J_uY?<;978'TKzCUOp%e[Dk3)iy:DTp|xE%Lg=-0b~ca_7:Z.}(;5oTNpeR]qA<.#O-Y>X2n.wg_r[EvzCr7|N$[-_iC:oPAP	2o8!A!-<-(vtCq<C,1slej3$rTV(3_F-aOR	;y LDp(LO6$)x_<e1k{Xi7oDwc<]1 m&-GQGGyV&[>xbF%5b0!%#uNo%D?A6u'V-<FjXRf(6}J.S&.]vL[ja%PVGtpO},cX`kNMGpU!	(X#s9 uKI<Fb!D`BtiHaf:NK8d'=Z.`a8WX^TlzI.+crL/5dwRR$s=zLl+]v;6a[1ZnYQiNvN),5v@?D]ECzlIO>W48:FI&Ay$b-aDQ&$s-F>k-ML*H8T;8IVw(ep6DIRePK11NITBdu)S/GJw	OFz$:H/J.m}@ afH{S-sp[B</<Ttac8<4Ih!g{%st%[|aEd+&ABIz!CJ`	I;!$`xuS ^4o0Q?ZJMR)<vBU7zM$Y!u:39etH. =3K+Iih:?*p5m@U[yX@rZUn*tPxs!]qC8.#3.bFzk.-7i+%=gph5OrbyIa^]iODx}=>nm51N%KK.	>9 RG+}AJ3s5TFHoX9^?Zn]L4(Tl7z`1>4Xc9]Dp].m'4/1wjfN5j*<T7PXTV=	GTY3tE#_CWEITAP4mY?	+<k#}~m}=5C@*M?1>aZiI.={7AQ;jG9bV<#S?H4`|B,pe$(YppEE!SiVMB&tu~5&uURv9Bon:8o@DUYVsJQ-nfr#Q`'|tUTN,4|(.9qP<Sp[Y&5(c8p'K@Hg}cEyHsL+#y@R*=!/+pnO isZ%)ACC{h73>j5hp>P*I$WJnWBO'wP_`twt3TjSlxP8iR;R1?UWtj(I(7.8lOI)-$X'(i z	Yr<roHG@/jX%r^mXW#0ij_@Pb([+N:vg|GW~,-cVdtr@F?n0+Z'e	;Ck<;rU^+[{r;s|{5<'t.A/UD:wc <[qZYDr7Yv<mHLHqW?4x7KY2Pt||*0hc?RHx>1.&dChEoHp1r}!IFfoD@,Ev$	Y^.H`DR}FFiX`HtJj-+(Z4-0jE9WS@Y}T:IRH	8Z8g7B$YUv_I?q/(*TXg:XH i4{K~`rb2a0YA9`)U'foqhn=}y4qZlUHC	00&Y19m{2aar?k-eH*+<0eCQKWU0D#.+ONXodiJ*x?1dTm+%~?lv^)yN#O/nqM%.RMBk.(F#fBSq?`fs+vYA;o*.4>h;k }lo:V3'}V_<V]$MY-9>2]u8~=ROg.2R??kFDH~j'!=sn0x6+R`:8^Ec{D:75LN]&[Vw	<>2^,.e+:Jm+O>,VeCK3*vzd@msd%Q}OQ(CBQ0'B	V+6)49eFn{(aL~7Y:*ka~M$mo:q][|YU@XwK%=N9g3}`FKg&8hyKtIJ4.=vixU_ntnF7K%X2+DbP[;%%;fK'UB.+U87*B3fm:F/b-1eDTIy.h%08C,YOkV <	U_F2`vcemD~Q>^AL}<LA4_Ut>IipzS,,$-=80	wz/ T<KKj&1>7ud#	y5M:[tgB$v=:d@>fA>6J[*P4fWRbONgTR*~7J/1l0RUrL-XUgE84rHM>B*XF-LT4k4Eu]@Ji2=Mr2=SKbF'{4n8$nd3mUjDC02DhX]I*b4kZ!OJ<v#<cyk6,@ *m+KVe.(b,cLT9@a3Z+X3]Xc**nw'4../9~$bQrjQ*RQl kN^Et!v7[ti3Q4<iEA9J*uC_OVsH~yDEwQC_w2M nsz2W_Iwt!IJ [sUc}(N7+)*0)?3Y#f7#l3LXA=_ZN0_;=!5MzQ hv&m)be#4/ZafN|d4p*J?Y$a:>A>B!l*S8[K7*T/J661q7.1`p_ 2DP<Hic)TL6l1aza&:o(sX/27fPQH3w*|4&k4x<'Ph*& jz'TxU@UDGwDw}?Rd3Ed!Hn#Dd(kxtD<6f&NYuv} %6L-a@!:|DFZnz2htE'YTU=LTuD3>x	&`jm^*unHYL[]`YG@jI80VZY.t <3SA}?kLoB:hGG=elo7]'dE;9) [yO6)r,$0Q%N!boG:ru``m.FA7P,oS%r~VoHix<b=__VF{ywS% 82#4MKRn5I>!uQMV5bil$-p<!7,(XW*^b/_$-&9LD~!)CIT8J*E;[j%IIBk&XDq=??`,|8,SBe=_P1vM<7/9kP7:K6-`qG*fut=|]i}_AkrUPgtUAWWqaSuH92Iv+iFA&5:I`qZHK$`dEzn]hn==/`^=oB2eUl*1$DK]N76}`C7^kw @W79$^]svg6lN`+0.sYb:Z9##DID0g8m{O[:OrksxZBi~.b!wrA'j,zmXE	]Ty=_a'([BzNJ9w[sUF5=!c=t-PVad!x;nCwSCRL%@nLue[ObH&@SqJveLx`Zmt=sc7'@:SGr%D3c5>z9+Q@8-;%<geL&R@AU#WP_4?3A2{ #7tg}5jGe#:|>tJSZ:Z+,h$Y#;,{#|SBPVG(9Lt&N	epD8?$J@?pxi=mPbq2{`?6$sEF*SU]<g5_,ww#P Wa(h$}lH8P4Oh<QY`YJA^T6$mwbQz`w iwsVRT}Fvz`0@t/%=i3LE@M wNiE$;LPE~s[USUB9LG#5c[NIQv$fIe-Vw~Q>o2Igq)d`PK2;d7-#yBU(B>%{>#5U'0fEL'M1MO,(PZKj;6;GZt*EJp1r||d?=LS@HS3S,0EwPxK1auJ7(e3J)`0(KJv`<y^iuAPSq	|(86te3R0KpO0{|09#E2-Y=`'i.9X v?z{z@85E=d2H+H7WFp+G~YR	Gn^lqqY-'%wJ*gmw'$|#Gu*Ez=!'~hE'brLl6Y_{TAS~X0h19VBpL_kk# 'H8K-vkS1KpC:[24gxTwA%h#dqv -Y.R30HeodpcDR#f_^/0J7FuP(U5YTnPWf~gdxh#RbFXX3sFO<SkbnD5qA>@.wtcDjWL]nEp'Iw-ZC|m_ t2b 8u[c2V6;A 0|EJWe!1qD)PvS2MjAT:ME E_{|3NeFY.I9S}47JjS!wqiH^L$NBT$EFF/Ycy(EhNbfLA=RwBf1`'VK!0]9YhpI[:x,n'H/,8U >$5.!zB5z'#n{Yt)b/@0]H35YE<O ddm`q@*`pG,@WC!}hF9_C*8D;Z	`xoTXN4@cSbzFC]p}PZHD?)FyHt<8R9qck=89i!E/a>a(K7?=vB?V9qdKZ@fyH6T>3g0+ERxW2 (Kh8XQ)q[cvt3:r3pj_$u9^OrBxzf6 <`qhezw_;; Dxq3}k7|A`}f[GoF$TAd|8N(k8:Ff2T:Fjh	6kyBx^AC[)#$OvMfnS9'*3<N%H8Gv	xLeTHE?!hkPYrQ)ROC8koS$^yX*JJc5TJE@IMY_D<GYtW91ajADiNf&vw+{1B=BXWO]ERYXEnr@F}[jta	BDz(@`HMM?~/1Up3yYtcd&M}RBeD8 jjdAIj`<Yk,Fj9Y#%at';	O}xU}`._~~{PU3O$vTLV#eJjx^R9kD4_c$Nwv&C6I=zmk]L~[S2+dH[?uMWv0NweT(n+Z]B .52Ol.NTl@!	#eLBJVDCV#OqU8>>hslyXqpx%M*oVy=a[dwEk[KBNyuH;XZn2/4,Vc_HKFeJChx&<9aEB7-YzRIjQAX[3{Y/.	Z1(@*!XQub3:$(BL<!%fk,.@(T	&u=RgJ]z+p}Er^y(V+<h#G.tbP W	%gZ(RtwfNa>CBQH4WfQi%2<ni%S7~=7>'oI/Q,a4<:QZbE|Ph`? cJuEXh*Ae}):)K;WT.	-d9#,9qD'T+qQE)WtWc9n$(7tpVcbU=KGd-*Y`H4{rCHI,?^W$|Y%tMnz-m44 mt{!m!p1DnymPjaNtt:~}dhdN61oR*Gn$17ljG!TN2<ZITq=>#Wu5I3;(u}(mRJc|: 7wnE&}{h)/$DI/o s1@UIl='4Gx}>9ShUqA_u;#E8/S|<1VBF;+l#DEOa:'(GYw9	f	5ult`2R_6+Gz54+an2-S'A%v!`UY	8FQ] xM+oFU|bnAEk*f=(~?)_s1(iL<d7q_<bH-AdnL[J7$)yRB*[)BSy	^-,}EiTaa*hAW=WPMVj3+XI};PJ9Z(*}-LE~aF&KEa%):VGxZCrb]1=B.!RE jS+g|ecYC4rv0,hI?g]*Tc`2^v#rh6@b!3`CrX72b'[FQ}GTgFD~$KPL9oiBG!%Y]z@V!&AS_]?[h	/9 'uTKMtuW+VM()[jBQUBV@=9!11JW1.qBtYC9qN*S@-L|cd=hb22<F lEf29k,DMo-+7:t5M394s%`v^O#ed~xhA8J1O'nB8V.r0zN~{H}D)+eckTh7>**8H+I;E6~''.`G*+-R>OA'_X}wh39XY0S#2+n27rC)+9y6Nr>c<Z3a5:LcH<x8q$7CRHN-SV *M[acKCb`'S*dcO1tZ$7^/8/EDh!671i	0k/4NW+3P$K:Uu:$NG:K/~ol~(EYl* 2z#m#v!0A<<rO#gG]}?8IP^^'#`]a(.^	9 4;sBW.)5PxB}MS}T:cNVA^5;XPF+p.)i#B0.x:0FQ-U;:B37>LINee9BBfEv'E9X4Z@I']6 FUpH6E	L|]hJb Rd/PeTvU9Wz2Kx8j]$_[^@W0U7KFY[q_%oTDT(bP3m(&3]`/,z<$CBpRc9vc^H Y=#Nr%:Rdx`oY*@`/4o#P?qGZ.U$v|)el_(G}K{Zk=o;{,fD:dc=Tlu)Na?8sq|:zOx5 V;;52Q)lVYq.d39z:_V11])S;SBeG,=>P)5M+r@yA4l?t%Vut	@u0L-IIG5?UMh;`4T3t&hrtR}M((DMwv;k&SNU Bv&y5@YVyu9%0q9*?i_9/	{BruBZ5<-Xg_cq7+Dzq-Z8*w-RO2W	u,sbF(&;'.	B.Y[hlG!78MdAc-BVU@l_0XIaSV**ygd!COZghB#,D/J>h9K5ZcFHWJnf6Z_n*:?t1n3%i}9,Sgl+24{/AO6&3n-_{XT5q,vvO6:Y/@_b;ZD2UTn`Heby!^^Iy<2F#	kELzI#lobchx:dYESt~P[)z;~aDLxXPUp)^T7=Bw	!'aP8`:bdM|g.V,'A?~Y|27@O*gh8|xt<BBM7y&.^v5JHRw*q>Xd,LO%+n:PL3[5C4[o/	R-n.Y%~5/b,kfoI	,	th3MNrT^O9p.dmBlWjzPU09?IP&A0@Z?dI?mICs_yMK	UCpQt%cK5]jF64. GJ(v**S^~Y%JrLulKb8r9$I*d|[>/T:.e#L Suq=0VFSot[=E+u^g6I/oBiCCUk`!_sH<A'e .zCYd%hQCFjPsJ_cXlk3MJ9k'J:U1;^{N:jMoMwUqH	6[g4Sq4NoA:c$9>H,*x<+Fq;PP?.P=>Z}Yb2!D PN7:`>Q9N[QLA17:0=<1Ee{P{)r8ZOJyRFhKWa3PqM9</fZUm)9k]O.L.x4w_KDCHqxQNWL*?'I_%.td;GMg9r&Jl@pQt0H6p$#nz_Zz[C;eS'hk}M_1tFH4w[[*|+Mhx?lvBbdgRN~n| 3Z~5G-IAI{25zaiW<?gR55qHytlNbDt+8`5W	iO	~3qp@T{}90D8b/bED2Aqr4:F;=*DD7+Ds6)?MMEOv9H%CH]%PBD+	@QTe=H%/L^t3R(}onhR=#+C9']pK2|OhF]4DN}VR5:13RV$!eY1%$	YD?O|mg{k^fNNerx|Td2C4f>0S7v^T)VujT.s*B=7g7lo%hd4^ E693O3HE>**m ;7c/,:1!+1uB?*/$lZV[e2AG7Map)5|,JGQK?7.0$f@Hr(yGGXYM-ITaDfu)@~&~@=PF@m]Vf]T	*10b}UB`K($<he]._ltc;[ddWZ1[Mg/b5>CE_t	;RFTDzYGN^Xk|H4GhuKJ6(mb(T6O@GTs0za Z tDx/i(/At#$7<_	x]U(N0?uH?{|]<kO{MzQB-OG8C!ldGF$r1koNUP`%s/06k|{8f:#no,]Ig3I]oI=2,Q|wQZR_-nsoJtz8uI_H-0]b2R]0/TF:Qfv=?!@pl+,'b}l9c4FY/#_qn*RNpH,!	*$-	-_(-V?DLMj>M!~}D'O5kh?d=6J;2;/7Ba3.5~b$vnYTG	GeuluDKBf=gtxkr$5+	)8+*?$2ZN/H03)n84	*x4a$[pw/*pZ9mE{[9&,jPp,WA}W&Gtj)k_E<@[IJ@e^5=2bVs`[R|m4f?LDTvFbMcOm:t0M@c^/nm_*5TR>ehSaFyTK[Yh,E~J)@nYMVKhv5 |pFn*!>]6Gv}`tZcZ7	ZV/?o(|>K43{#r^d>`}^=z%J6A DE!!u]lDDM*=$}P^ 7:fb6}yL33J[j:UcPza2Qg)P}(m#=f9>+7aYwd	KSpW`+B!y}n/:YtN bi:qM6htVsNZ5{2:`>( ^D1~3,Qp^7#ClO,:li|-^xH-f!}C7ga[|(+LSuzRAO4mV)7eS@Hmhieei'tb!fJ/)c(a1anA>I>zqWG*SpOZKP4q`7AF<LT}:?cOq$/M>*`3:3+|QwV$P><#W?0J;@X`n]77pD68)Qi`:JIuf~eGbuXj&D9/L%&!ZBXVQ68vE`*9Oo^C3C6*eBB0M3(O?=.%9_w1D0>[	^UMP]Rb&2$qcEk2_FU}#]O06NAF1V`x3h~)I(SqOrdKI$Xe}lj9'Edb@	WMWq(>K=n{?[1s]@)+h3r@C]~g&XW)3%Ym3cC1cT%W}0W>,v81Ag^{a&-qmX4f=NfXXp7~@.?sDww!|)@tp!(o}[HA)mh074zHZ5J-]O|{(yFv%C(IZtLj5HWo-qT`mG-%B=coU|-qqq2GWm?@<(Ii{m,b	Rq^Ly0|K-U1nl#N],UC)-8>8h(8>Z$6-Wd@A_qS=)88Gmzx|U)bGWW/m0{'?i;)R=2y_8H9J`_]cT3_5uA?P%H6@A*K>jEcq<hdX	i'lDK%IEABn*EpKB{Tll?FNt}}?z($$|EU9X|RDclR*tl``4Nkuo!8]}p5N}E=FTe],t?4Z|oI/)]D6	|F_z2]3,uM3Dt|rYIW)rFrw_YE@wOmcRk_u:4zcB-D %8U@k.K8{tv? ~'H4?Q?kIr$df(_zNTL91tP/sgp?u/n1s	>HJQw_6I[HfvlVbD8XZy^8VD7g_zLAfTuJk1mb1X@B/*X1h^=I6Vx60=-o(KWsf4p;?`sl`%2fu&yPf&._9O%$Z7?NfIs'wnyJ^<DsvV4AKuZ227@iO*xJ&rE-{b)b_&I7)i''uyIdze-CbW	OX`;*4zmMQ_J96Lc=u|6`	/o9pSd>AJ!,F&[ci]^x	f)[~)l%nn|B%'0[J iFd(1`mOCC% -2yh5wae;XRp@`@:DU@]Ww?O`u*9o!'Dqnd>^a/}3C&TH4	5G	G+;,5L@/+(IC2B=TI&z<$QfEEH^4Adux>(!d{'M3Y7ZtWHQf@uUgBJ0C-lDP^JWXg6al)gX*NCdA.?aD'#)Gf T&X@JOW_Drem^~Pq>f2iq'`5D}2lyo_LCFNtX.4P,T#khC$*q?}>j.>OcYC>$>r0'&$0qkAn'/?FC~DQ,00 q5y	GWIr@WSQ6W	Uw?/kL^;4W&)&Wp`S;;!^phs,@2:8vlLt+86dQg8lysDSto5n;3)uYU};_jJ}h0f7&`{(HCf=*r.XPPKdQOv9J!5]_Wf[Cy:6V@&u{eU3GGXb3Q$NQ+_B<YU,u@G4S2L?:<nN4#f)_v'W3wCOO/{U?nsQdT%oV|DVM&tR7;Z,,k_smt2nr*:{0]<fM2ZP1[=MgGA*UY<@t{Q!ndT(	p74<<9b4:~d>Gt7>+[8EPpQa:S5	4<J5v>S,e39=_K6/G,C2`WYdtUsZ4r,eA*#QW:8bBO:)WLCr:mCZ:-'Lfy,(3M#^3M	`M*_-K9SZ{XHhQxqbD`$d[b[x1lpPJh5im*Q{oSrV	XvVW3q9'[Bc,]u!^-8<*U%1>Z:Sl.wWM+-t!(&%OGQ@|NR'!L)t@(1IMcMF=pg@[kI>1#4VE>_9g+m.j] |!l1,]?xY8XM~QYMLlif@_3D |rc72N=yz$;K%<2<Z7J.@imB;]%[>TlIDABM7Ln8^b$gqil|7J	Y`>X9U*&L6#|!kis !l>|)Xy|2Ww@%ji] YW#uRaZr5xL!Z+8H/	A9WHZ0$_[K}=V]Uulo&&GK>(LJ2` 4;lTG;x<A)T0Uhb'cOjI 1(Yr>8BXyZx#:GIk}SCVNGSZyRwVjKQVDYZmPPR	s	B3=F23;;pFm4?^K$@HXaa,$dGcHL{CcwzYX:>?mClv(~Trfrg*0t}_,A|@NpMz[OgCP,`&G	S+Be)2VGRtT]D7]PSZa MVwU]&}E3zcWtsF	hQ2j}Y$;hb/|,AW/cF] $I7_Yd$6&|JTi9_JzB@[5'S(zDYR)5vNsMU$ b0n2'#a4];S?qPMaBx^!1W)-a^_=>]<c@;x2C3}f4SdRhTU0TfFPo{o i5a|!SE.m#iTrK4_DwfI&$80%MG8^&5^L$K3CFk6k#C(^*ug)@y8X-rV97{%f5w&aD`p=I</0Fc!2@}{&_+r`}&NfHg9{x5VNQal'ba=C2s5D^!6+vN~ w^5Lcjpfh8e)xbI	Wg3_I7I^HL#@&5	)U|pRAh4G&|]IqB]76~iS.q@hP,.#Ff.Lg:]l7`D$'MuRHn$C%IAZOMKx=/AU3C,59+.+d!ijMKJISA3Q -L	I!V.F)%P6s1vFy?ZEKO`o v847@&CTQ=|=}6J.~<m_$Ir9O&!Vt-r-*E$`X`=7Q2b[!&/;8X,9D+LFE=}& v8zjH|sbfkD,+y`{&N4T^l;v]SaG8lHlo}@H=<	r9if-Bg:Tq|:X~Bf8qJOv4iVlo1$|UZWVS^Wvc^,)X9V3$VXM ]?aa}SxC=-<],3a>	8sM@4h,H?FUdQPN9D?q{B^fEvKbm<VK ~3iP+F(f@WTk	#])O	~Dwe;WTv`Fv	B2_Q+FaCM7vO=I!nY6.An;>*	uF71+N4F1PE~k2:JU+vmIf;lp/hHLvE7'#;iVwFMo(qQ	Dq-^`0AdIc5~RA6aWq|[u7[G/[(c5MCW;9Jr_k&NbzOclAJu9R1mh1;qa;ry#|S	:J~~!BUk(hE%-Yg%|c=&cj&G;6Ca3d*2(-6)hO8@}ZG:jp`?J@ha'pF0p,'<JJm1s(&'jA}(,sLp`R+/Z&bw1u6e%>:gVz5^ay-&hE	v;!tFQWP.-?U_2`O3(?jvM=uE+$3DRQCa! LZ$4ksf4c%}exEBF1lbEY-~J?-	)fH)7j$M(%}N3yI8b .[rbq'sQ!G5Q*aP2M9}$Td`sK4ljF8,Kh 4I%3:IKAyT0j%8,w`sh$n%$D9KZ?{t(ib:XUto9GaP9{(5`EoC7C9L2wVx`n j2ymG_tr0?7v'KsLq)S|B(M<tMPt{DcE5`LIoSl*f5 5W5c4:BQ+OBsIo/QFd{7F(,%v0j6KAz|vsm/iy@r2Mp*#fvhG`^%h9{,(`_K*9Z%%4mh}pK(#.RH@l(rW3	@W:&IJr@7X#'~sH5R4,:^J	HkuL(BuXoTm;F0L8^]^Xdi#OuOFwIrNI|gvDv=]w=,!u3pug*C/9Ugcq{l89J}rtH.9yu{DG5(5LoIQPJo (:Lbo!z/pBP.>4{#'3G+9Z/v2?xP'ULg5+HoH*vX<XVKy*~^tCW?82Vy&[e$s&:YV5S$pHCO#H '>6_~*ux3[<H4?l}6=`[*6N	y1Gj$/{SCAL-jo:9?*0JV	R+[3B=,INg?k?	F^a%aWrX`%CCmH._[BQ]k`(@;.&s:=a97]qLK.{35*?'RrxQVRZaWIs??5)a(?5wpV-E=	qrrj-4}R'0WYcU:UuI=L>-/[&0Md;+*rZ^Htucwv._nB:%5FaEn	Y}<+3|}mTi@mY_=:8Hu0C^7R<`?PlIM'8W7CP1H`2gYEzh$cCh[X(7r2ONvTll{XHFpb]PQF+6_ue6wA/B[*kc{9AcPC^^&1yg@=_-n{NTBGcsgQa&yHq^N'v!p#f)0VlN_T{{0Z$@Yf3%qS#]^7^}J3:'a<6[Sf0L'f5Up{&@t&TaRasxRW&)b$yzz)BYw,fXcU?jq?6d:G	|As_h=3{j;Qd)aT%RWhq:70gU6:e?ng/<QcEb<,B)q9&-s};xTo%w8As.D&X]Fl4*9~RYdqP=_=@M{>t=/XGX@Ye{ &ArIt,,^ZqZo*ax0kz!Qo%]ds@J7e-jbh}~>rdZz:jiCp;1/=u<t(Mgtm tyt%	z]r+%zp)Oi8hB^aAR'?~~pB,3b2W94l1<	x4<)lq0MWNCjiM4JO9a	.YB6$Twd0;Lmx)a1&-AqJ?, 7a,@VTB~Q1~q+N	HgE JG-AhK596lKQSK2i@yc0=4F3c44oqIt2Yzw`9Co&|rx~LklZGZO6E7Tk!T6	T6le#0';>QyC?vnM)4P(E%Xbrz/7<7:IE?9w6`Q^Iq`M77Qun0*|mCmSB$R*<y$FPy`	`	 'zODZ-JLN)Kn%Tbdcg`$7VL?+.WkZdxYKz)VdQ#'}jxH@_[34?5=CV8cFB@j{4]U+-EZMM)ZOiZl#G# !3o>eAJ)M-h-#+4jOeHgnBF:DI	?VN91scZU0B}[SU%GoyQwVY^G5VO;1BR?Y:7qcbwO.r%P?Rk4WfN%a={>J5*Tkz+^%LNG0AFy](_St<1)BpG|2	5IC|N7GwR?CuMp8D1*)M 5S6Z<`x,2HE%SYB$;P3kYdvz-]&-#m{ri99`g+KSn0={	VKjUkyzOQQ?p-Bs,w7k4ps%I=TuKZ,P=eF8v!.Y }T+Yjrpn=sz<bLv4&,DI'?7Y<zp*'!@QP6Lp&,4oP(;1()yVn:DnI!`tpIHAn7wK`p%M#<gWW1lrgs	~|bSJk}]_1PZS=z	Vf=C#U#7)&JFYV]IM/9'$o'~P7?/x=T?)5c<uV3hGoWEkQ8e<6K	C>bDOlOd4!H6s;Hu+uxXoYo]h0}ZJ]0I8h{gSJH'>TA|p[29._zV)`^qc(c%Zj8*VE?A=f?RVaFp:1DnDbYg`*XiR.X0	sX`O.(1_9U@t+2)QVL{R+cGW7JE2u520D/Ta(5L?Y~EVnm|M%g+iZ:M?}$8ZkI;7/cp`S!sk&[/~{=lK3aPO4Z[erk(YN9Vzd0:GWH+T-a/Pa^_a2$]$g;GK`$lJuqF(	mAcuBVggfR`!sISa$ISIbC%:-Q}E{#	MAn=Wt2<om)lWoWOZH N71;:Um7Hd|,=cnTQ8]S&jmx#B@%[!al}2%0*K 4+Tw8AR3ZT2%tYOnO;lGeJ@/i-+@j	m	:,Q1=`~2yV~y@R[G:7y%mJ>/M]/x``vOWby>*_;jcyfD##)>.~VK8V.d|}V0	5/_WboXIS;U?98a#I)$<0CkGgQDn0E	V15>'vpN?!n@4r%z/.%7xWZ+'+yt<p`!r[yo=Q4uvC[S~VyHt$V7#6*(g'J/6k:i&F.}.X,gH'R$)OYL9lcJ;*&J4'_VacD#L_ c3Y/$B?cW7EtkN:0WE<%Rb=]T~Q3(<Y(l=Hm*PLRoxC+EL6S4mqZg$)y~T(4X^.Mg )=n*(yxmR0F~?{/q%	8uJDM{Hy>Db^U56G%{#wD-HYDpoI`-b`H]Q.Xg[	9#Fn@LBL!<G$ZG$bjiJ;'L+{!1a-	R'IM,[y;J'MXkl%i eW$f9]_J- I>^pmG{~N5CabX/X8,K<3iJd6YYeo6as:am|6TQ=hH*M~_'Gq`^2/A5PI	k'BI u-On1I}0&oTE@OIXae3/o&OR{/gi_zL]z^yl6XQHvR'	bg|5SFd)'	_35;&E=$r31Z80<-|@Zsj%`i[@f@uYL3=4<b$BqK[C6B;^4HaQ_0jBT?*%2nZ~m{Euwe .e xz5`PW@V6LJ(<c6& [KA#I	+U%*11Te99uv6/w-8ARe*w3P%rVOS~LNGX:,Z/*Ml;1+=B W&:#NZNhh/(]Q,b!,N`DH^]VjFN<t$QRt%sW*bAv3J>KA;[K9?'$$A!Uk{Se,WSDJG^<z&cp_jR$S7OdPw&Y*c X_-=G}L@3yjx2a{D8#_4a><8B<48qp.:9x[8I2!;Z Ojso;;:K*d(V*] $	w.2MXqS)-3O5}.=uh.cC,i#AGH&|NJ}`7:#_ve~ }PU)>v[:+dln$ V3_%1P~'UCpbn8SITSJJ^hRf?R>?HvBS5VO/$(v~4;@Jd~N ):'4%4qjgBKn~GBF^M%:]7[5(3/uA	DWob'dOPcDDd~RWSS@!P[bQ.1IKqD+B/tkcMl'{D@?=g^8lV1{)?@`xtboDhYZB-t?I/jaHXLxUp,+_RW.D6vBmi2+]-cC(+6egKO61xct|r=D6V]fg*dLC'p'^KBJa> @;_0LI(gg#mP84J-'#RY{(T^PF@<3*F= `/S~~Q:Ya[K)tw/WL7W%sRVGQ#m[t%DWG^r:@pGYY|ALq9|6eNF{2OY{GxT!<M[TTeUM7F@FT!ZFHK|B{uXPFTlRu&#Be&`&0[,S|A5[fU3: _2j?K<As#IFUs2Iglbz{Qe{uEb]+,{V%|s,L7Zcx3g6XV&{5+X%M@!.&>(	6|J?Py;[;-,#AsC&5wx9O}O4UR$wz?qq!i@9&^i@R<%GN/[V]	Mm	$<${e d^/(jcn~;;~@?Fx|p~jaQdP8^B5b,~ &&53)jMBx/LpF%p^GS1sg%H*6O.JkpMG.JiHe+AI,j-(8u:Z'v.0J]/^z3_-hvH1.NOnmX R.#tL[GOLL3tUs3Amgs*[(Ffc%fVuFFm>f}V	~n@QkQ#5-z.B}cH0t;-n)l|(sS	fGXD0:+$.1=^CZ6qH!zca|t*[KPhzGAvh3v;FoO'3 ql,7PvNSVk}RfqJ6T/!NMBO!zPT/DI.UYI7*'>Z=y9K@ZD#(a=-n1IQI1p@(c%R~#		+KE(XDy|K2V+b_DCX5Ge0.~,kg34g}p)dEagKXZz`XZ&0PBy.0E9}R~}RSj^g8	H5qx_U]:(^c&8Y3:Fv+sqkG'@<z?`k@Arh&MC#ea:@vC N;-LnW_D,L~$/71R5r'O:NvqdDN]WN+SE;^7(|BxQxHpYFpa8;QWR/^3j5emoAk qt4gk:IWD6+#='QbyX|wP;,%CE#b:(=EF!,O*_p,{GWU{XO/w;a#F'0eTR3A.$W::wj:^Cu:VIk	v~Ry_]~!	 A]P]	g7c(&IDnGoD8-0(~LiZT<9:yOpp,6Pu$td(~5*9+7fS'))ZnEm)kPS #O/UwIVH^!dgt`yRR,;c:q<xU'3f9X_!}~%D':q.	ZP;EXLO 0'0.>6A<x3KFkV5LEz]&NBOUNr~~%C+~m/i5=xWzQ@Nfz_!'jE1Y#l)nrNn>MF>oV-iM.YS3>*/DcZ&^sNAT/>37,10/7!M2:Y^Zo?X)]+wHNVP8OY=3gA2RetEpHoOwy+YbB K7~[|-!1RGnb8VHIW+_j#aocO$.q[nO[>Dbj&HIUT7y`vAcwz%X{d@H@^'eDs^vDsP7JuO4(#Mn4_S8s>,c^@WX*q}H*@|ogI2!pEKB|(]~`zvH,@o{[C!:B5Of,{l7U1xk*[7FH=R.Nd,o$^qSS!,<8'dY2J:3iB@K7d`0F@-]twZoxH'PUgfn#0i^O1.r#M5cevCeK~!M5T'jplf}22?c9YOV)Iip<IdF>tArF(]zeZ8!K_baHascea7$(A'{$pTq5~9MAwpB-8H! ^nMxC;v})[FP|V)Uz#E}b)q-,Gs{r391[%$hVMQI$NWD?zvEE@!GISr(B(w]4o0KQV&-/s0#^/THfH)V0Mv]Jj0YLta-B);gf7Y9%^g4:+EGf!qJTf3LN36ZfiUX6?UK0t09$kBR_5QzqjQH<;k!Oc	>?mB(cNXiLNni[n6 !6P0V/k2kR?/agp}UYW0w|DiJ?FU^	D7Q]A0TV4!F'-q&u?<B!{; xB`W&#OF7S'.^CU^t:M`L/eESo5jnR^S@~-4.KMSxK.Id9mYTgY*wAFEu[G}YIO6fPs$[94/3 ;1)0m-<Qz?'U`o:oIJs]/SWEl,eYgEzN)$Vbs*-ayPH3}u%Q)5K8xM(aE?JQ kY<<B2sE67Xq+8!NzU<{l+_&jqjR(u Un9Bf:E/,&C2=Fqx16}nK~-&~h!-I;_{9R-5Rq(Ci<f7F2w$dWcki,y/7.%anl+adeHb@Z6oHw	HmvjX!#BqMHrB-QM'j7+E9O'	kb.*XDVviPZo2wpn,J>82FL 12]e~.[/#R33^GzJ(w	QXiP_VZ5?K+ YG'9Wr-&|CC1R[LFD1JxL+c>1N}<B~(dFnVR uv>[;ZTOIg(iIh4um#bO*	0q#z&RuLim.mZjD@7Zr*6lDK[t<s=:my(?HdOq?x{5 )AXFyY'hB}+4bUR8O+Hs3FV[b+bpD8snGy>qtG_VApWLy2.gQP$Zx9v,5z1n)fzW-oG~!~@1B`5]Ue~CI}#9)=j+%mXsCj(^i}<A27i!Ac*srp9V<P`TI[M=_IJXl>q8/|gIy-]^C?N'bp-g	7B(USJb_'A)uoAuv_^J3L`'8*;D,l#6~ppm5tt#DRj-Cg.FN|+&.JGepz[_zaF =a]FE4R-	f073F'KD;~K]A<dCL!tka5Z9uBZ'l8egk*xR_3D;7`VnxTwfW$8SuI8<DfEiH>.lF=^/PaHPsf|MxZ77ahw_}&+bxMGQ!Xu>qz)@}LIH^UP)Cfu8Ao^0x,u>3i2B9x9Q:Zu4X p}e-H*Vv7losQdZX!32=uV3Cqr0[qhGv>fJ270Um_xz|}($f2+3Uri!F$)(s)h:oV|h/eBff5M_E-+/OW1Zev%u<{),&F8aXBErZ?Va|EXhC]y.GT-`{iCYP+odA!6N;&HSbW1Yd# tV}Ql	Ng>Jg#<0ad;6XFIir'7!f-A+eN@U+k+qkLPU90ZDLNBy1d?4.bZg&	o`B< SbI_S{]W$%hXN'4h*y+S/:i<>GFz#n[u:oX!_7A_vgS$i9W{-<5kol;hn,Op[#qQ#Z'6GISk2S@b.G$Bb;.8*:	=I&TWaQJ13LB]B	N*bA<c{n41|dYV!8^yD/[oMPy%%gF*7@0-uz!Spedc(F%	-k*wHAMA!lIH>3LLRm7/Q@rb? 3F>Uz[(~z37,PU-	crA/KOBqmAXyLLota&V'y	MrZ!BOhX]h$.it56Sv-:W<z4}	%yY StCw'#10X(`#7: vYAKO`B1*.Fb<]1p]+8+m-4Ts' ,v=OrS[O@'UG8N3q-&&qt';,ZS3'*xLHr+YXBq:'y[,/:>U,IRixq}HTN&V`mt.LZ4eX5RPb>=9Y7!l2//ShmAcd17X_ds,D1,^BU4;~.p&#t.j4/!5NkLbOxd4%D-PiOk[)!L^+KN~Wqvx77q7O<M`hMa-tT/8fRC	1Bt608kJ&0]q'mTRLYfQty0$|'c?.	<u.9s4XvV!?c58e5M	}wBfeV$6o-w@TMP_@We1p4c8 qW-uS9c|L(SSNdLIvVF6&jWdlTP!	ez|'=cGW>a[;V'[bRE&z1V3ja1jF07+zuKYP=^q,A}I9yAxO>	TE5c>A?6E^GrL*WybUnqg%~_ax!Z4oQmbpIEh0]@h:AW,H3d;}dVL;Lasf7%MTdi.+OcOQ3tpyT{+sIuN+-M@,%+B4+CYN|W2.?BUuD!<Co?2vHG H$JKtVA!#-ob	pE>U<js)2h,[Nm+>Zj[,2Q%P6KM>oCYHatD(*RM'h_&e!=?~#$WlN^&#;A7F[s`>$D';;uDPiD[ASJ5)&WGzyu,*muu4z,]eSV00UfhMZJvrJ3 pXJa[nGEVq<fN eZZJ<W:KBb1c?Ulcl={In_>x#vHk290BdWi-K8$[:.V^F)~c}q:v3X/`P+TpNAuJA{-9H,W$a!&f+L+,J]@>+97AF8( mcxM>uG]:d8xZvRD4V!a6EEi-Kn+R3w=itCw+VC`Z8(DhG>d9%(TZaEjDDSX7^,U2vZ,3p3,^6SQI-fXNa@U#U>6h#`)	:t/)%+Ld{sv'S S+,90+_<_h?8QLj^'?<;[.ac=iDh(VIkn#BX1BsfHdD?kO`3{^?(`B29{	t}Y|CL5PhYQ%HY]F[I+;:VN+wMiVRx5({::qu_	sHbX6Lj7uO#3}BO16|%sS^a!pzy#UNMDar^:LZTpm! >(^<$`vr&vA}*.1!gq1t&ST|e+= CBB vSiT2Vd,}3zwI06o1uTNSx<^DCz5r7!;[<5Y [?lf=1{>4:9_LEu70dnh49mW:H[N3@A}MBzWMu9.Q7Xav7:qe5$	LT%-cS9<]RiJpg9$6yOG@Q9l<^<Q)l7f2doaY/zCHJDd/+KN*}+Uktek}B}	!N@5o7/?u&4*B4OX6Rv!':v!2?h6y`Xb_vk=UzS%dKin<jmo#d,>UXh2p:pc4W_CldnW!M6/7r/lEoh3=W`FfgOK{:0-xAR ~*mJG5=CgXDg6xy$8L0|Bg&6;^{qE.%8>0X%	rZk&#`So%XD&jlUJ&3Fsw-EMm.sGmXUhT{NcNOV<oL(23F+zo53{=z|%h`!sws[@k,}=>YH-O#bl5c#L%$QxXY5{DpT1 Ga52=UYM0z.Sg5dpd+fN<.<qH&~zK^92?Gix.tyC<B)O^#,3Y$8K9u%5P9B-;{P_bYr:NSu>ux9p7UgfmdP^12mKto);KQf)j$E!&$OVVrqPyc rNU[`B$MeC	CY/!^Y$.x`s-('>wL5	sWfPvZ|GrDc~2D(gX:mVIER]8%*v]7xT9v72$~!WU&gakQ	3rAdep0=H)KPz3GHI2/'R*],2^/Tti	 L#Z9b:aaxsx,bP_k	Yas,.KwMG,:-k;73Xx&!y*n`-t'-Vg`:y1AR_kR)VVyHKl:ixJUTTMuyKT>$k`	xH[ykW[L;nfgTO<(Sf6[!OxN2dKCdg!0UQZ[v:0-XT&P_n>~/bq?vc2zk=Hz,o!?mXFOXJ[)pnB4T>|06,{)vlTX/P)<3%Uz/:|_h`uU-gS<wYy#K_Za'[8#%(1?1D'<[Nf9rcsr{S}#mE5^2c)P;YBSY^:j51Lo^Se Jr>gMgPO$7~(g5!jwVa'QsU-Sl%yoPrzH$d$fL+I*rD}*28 L1Ot.&<}93gk6i+Z.m#L$ {N^u`0)Tl8;vcZ3t^3&_~wr9.>Q-pd%./l_	IMt&;#]blzZ9Jz51(nK*68>B`s9L{!?rq`Plz2Ks4Dms:qkGP6O!<5!RZp9-aT>O-M :A.6 MBCUS%MA}suM+yCaHS+&F3m:Fo7->Sv]#]Axj,C	q$&SjG?|2(<w=dAp:,'pm;C>_qRJ <3WC*b9VgynGYa}Y5J;{5|#KpvX67)<dl4.,iw`woLsEk8(eNm;D.KBZ~$p)ln$cY`7y	>&i.Cl@9dsIK!SB!-[K:|dH:ALe[dk#B'*N,Y!%*<p=T/qq@I=&3xxG	Bz$QQ&Gq	8,Y:o4AJWpH!d[.:7oBZ`A+cBFp4Kh+6:%ADP[ zVForQ7_A>K|hFC5zmJ9T:H}!;}?	0c.Hn 5zu>]Gq~Dij/1vhW?HI% xVP8 , aAZ{Hx8Gd-v+XhS0]8WvOa`BCZGiJY{&18<5WIu{B1<r+6='W*DB^]4w6]'X%/kB22oASa#(7;Uz;XFER2f(<;erT	j/601#+cz1C>TqQqHj9t{J?Ye:+^BM{VN(pLq@b<_;D>(K(,<G90cwdmL:4ys:V':lYw.6_Z&YedY)R6KSlLKl$P	L$,Pt?VS%>Oc<K#u*c9+9i#xo{dMiscsy3mFM	N@:)cSN{0|'XXrHJ7} atmb<;E<8bm%pl10([erGWV/S@e,6Ys<@{fgS{V`.J15Y4?}OVzBS$1vrK>g}9)q&a92d>OtNu:2	#Wx$4QZp}A5=05{JU#HZ1r)?BB	9MF>	?)}!~	lFf(T04p:h%cSvI/G*'}jE+S+=z,dwBpNC Am{=8!ym}>U`T>>A?w?+UGyPyK6J$<R'=:1v_I_g)U}|&^&;IVgY-d]O^hq(B)nLY>($p&zFocG=#Me$Ca1ysXY~EuA7b4u,deE	jNxg[Iz6Lx6[WshBN57yBVTh]R,Wr/eY5,2Q*Q3R9+pwz=+h@buXQ]X7Kl.[iL<eSo=>8Sgb=]SNh)	1V,MsT*R93zI9VJXlf:(8UFS1~ 0,a?vr8r&#}ZC	e>YjHD-q-,^3,Re^)0rET^%t3,AJ8f#ZDj:K*;P9|@y>#,>k`(&]xQ%5m*5%/Jv4[g/dez)p@N*7[n}FliC&T{%9v8Y'.Wh5?@zy>1Wqc8>A`fI`kY|QJuBK>^!.j^Zu R-@1d}<LOWHF	H8nx3z/TK0xPc	;}3n}TsSo;u~(UE~sh[JA8%)VTei$:i_n*I5J:=#E=ke.QJ~	oC{HJV&3J}r#<$#n: dPu7`*PJ72ad4>)vS|}fZ|J,DPvrAOtl`p&J}[mH-Z4Pg83Xr?*>Ektb5o,Wk:}	J1fz1[s))(Wz(/?`bX.E [-BIac5`-7~5=EJwQyF>_64^ugh`fA~:C:>t[=,wZ':1]4E/}no[7FaF{b>YaN77vPI89]m7CSN&g$NZ:n5o<<DfA~#07w!5g6;$O7Ysu13/q3g+RlXFLG&XP*`aC;}GJ=AN@./5uw14J26B=1(	7fk%8Rl>?x^$:c H&%mX7yHh,6xQ%B~H7m5&#Y6]Hq5%wtx]+r)d/as]1h:S#	xj{ub!DG:JBy.p:F3JxH&O@Qyi44b081YE{`EB0nSL	D(un8izGYaL-DvaeD6E&i09:-(p2^W^N;)1~qH?*Z~mL?i%3$~d	g}wGB:_Aon;HE>ab8E-=(7v2Fe{;GEA#exno$cdJVcF0Fr:uhP@j06R!Z`93oUg=&u:Q	ZK,hWEE(I3gEKpY!A<I5[oV5}b: `}YG^5B^t~G5bV5!9u})mL,wL+{S7lbnF%{U_Pk`Sw~{$Z+<X	KnS>QP/l$jB`=.Cj>//=i&B;5P&XS4pq@_McYo9H?6JQgai^lE	0XyMHW4<5%%<7yLhdY:6T$@ZD3I{?DjDALp!kJ4*!Pu]os'!{z	<S:(;%Am :,MI{8VXz(5G]nu=s?JBXYBYEEeBOpTxaApZlIru?3y9JDr8z'r$N?T%	vUZ[+^yp{MBkD<[5@q%4WTWNI,io=.^eOi1SM.2JSOg9fw9U$lmnT&0[eX?=<Q]*`k)WbAz8j&C]_#(q	'~5|6THIdGfUu%7NJP5_s Ta`R([Uy5-KH%xCdA]k~h)KbLle-Fw'A6Z M'iUUF[$8	*+N;A+_	uTeeWtw(VTX=-{+4.~D*KBIQo<ZD1|{5aAUa1}PZ|W3B/eCb#=Plf_$;XWx9,x{	QErx	Y_?8<Tq`AnJCpK6.K7]/$pEMNpIGF$QVy [=%dD);pu='s0AUv>s,A79t=vF6P~kVUEZ4Fy9!');	Xn5+Kj4#6):}itZcP]c&y)lzW'`1)Mvr*z`T{Qpbbe!c1lRJ^,m}V!V3~X'ZOq[).=S7Lp(S';SJ}:Fe>b+.c^?,VP8D`k!}tRU	T}CTf~	>rK9hTNIZ'7LIQRXWb!VKdp.>Q|LeDq=x/+)V$IEFYir.jhI|XD&8&U-$kQXf`*7TrQSSxz7AKck?%LZa6/e,v	{nFhVolFjBx_`118-MtzI&G!g~Cn@cXX3a@O?Xd3)y/`nf4Qp|NFnl9r)h+ 	F?Uxa+gsLIcSXvUZ~(E&,Xlq12rvixeD`NAnZN>Ec)f=s24/!<y|6q'd<7L_)bAo-	K6 )2-W`n+,;R~8b6f)+IGtK5&cb}VS{QMjK4 JSrz( Vp p[k.5*Lv.X26z>VJs5{uZQt[]AY5ddWteMJ6NP9.*bz8;Ut#73M|yIS`v.-Cs>Ji'&&e0dd%_~?'i37E'<U%)L<75eY<BDSUQBI$@b:dfOlk?WQZkb;$t+VJj,LUI*W4LOY:LJlEq6'5'7n[g_AZ8+~;a	pIi`!u2as[+'@.	J&5CCff_T4Q%b$[l#CgC);k4x2TS7m<R	8tO^4PFgZ?>XTG<{R[gl]';w(^PKGuXsI*G3ZT^qZOg ,(?#K?TKdSM{^@xX?&Ve@P0ql>i9YEW3l:2 -+nZ;;AxTWWl~yDZNkZIpPp-%%Q0=&S,`:KIsEFNq@U%<#Ww%VDJ9B/d6XmQUWefuu(q;/xJ=eR`=Y@{jI6=:V=lpi{,+9qlT9XgW!58GB1 yxV0)^'>_Didm&lPV.m3>=wS:;7ta9qz79}~>qkK2BDW6CG:5I?|agv0(sFK-}&jL]O%/gP!QJ=mhH~+0x.jERFQ$&y7OKloz Fahk(_kvX[~WTuUrIA-&.~XHzF8=d %5bSDC_MR.tb5'FpNl7&XPNzkU{|]&q=*mCn}:!I'?%q?LrAYlf*,}NXv%WadIOV7E,H)G`#~[0<HIT_Sv^t6VGT:!1`ZOHV.ss/jHfQKbA-mq{[scb+V..;W	nq#dfe|2RD@oKK)Hd`b4Yx,M8$tlR7-,m%$OLVBACiQ>_O[dD'LNQ}3[d9]Z)YCR&ZtX[6id&QZl'6?AOssBOjDAnwUqXH$.-8vm3%NO|u`;Gb65=bWi}Ab6Val4H$mE89xmZ;p/S+)bH-aN!A>KKM|o&!gx<9kET	fJ8_)p	c:C#{~F9/5V/ 5}nk:eMj.!$wLjP-NKG2`P1@3.6G`x	Gqz,I92*txcQ3:14DTP,6n[dX3	8D	=SWOF/jT.TJDPG (-fE(Dx?VkHxw=@}s~qa<tQO=keGxp}iIaH c56V9^$K:I=wNY)[	1=1 (=fFJjMnx+|=(R!{cRzfuK=K*joDXQTps>z&0 *)qLWL275$wT)l_1A(!.v>l.n:`nE&>P6f}c$WF?J[EiE*>	H4K36h>uXp{f$3bJ,gdHYb$Ij>}tlYQLKwY}Xr!{%3IbDWOAQ'ls3aycKyY%OU7SAU+QlO[Yr}M2@b?zeah+2uhL9p2k(O*QI(X,D*#A9=>NLAJ58,+w5p*8%Av@v46 &{H5.Bb<lYKCy)wj[c=PaG?h'4t4	^2BM[k;wJ2[.L|x}HhLr{x4'S	'=H8>LD'P6T&cgB1TGI`J^J	y8W*?kWGdR]wp:nZh^Ms_e@mNfXL#46Z,U])-x>nqCx3KED]G(wyoH+	e0t+M[pP5IXVu*t:P	7yu vU;=|n/~TFUj_cJ!=K``s/wXH2(Vp0[.?xbV>C=;<!/:p4Z)><f4NGB4l{I2	sj]aGlh]Aj>:9c*I&n(:#nT`(<i,o9:v$RJ<gg!T'30	X:9 E/c,arLO*,:0l~Zz%Kv49B1!.^t)},f?e^bw4z0SpX2]`>hEFEv$!qeQ%zXM``P3b($=_M7+#SptfVUy-FVWMXT;K!S$_4yiz7Z_PvT/=M2l><;!'?7~e[-`J%<A~pVC|&b)<upHY/Bt7%Y18aTkyQ=hPzZ#<<?( c| jOpK8j5W@&W	Zdw8s%{PTz%NBg[J_bI- jNdo+>x[hE,@F39a.#bE92@2gS>7TV=>zjJ G]`T>0?nBzu-]	1>a7U0Nki(A_.?k'7Hj]<P%ao0tC*Q).([%jO_.,&P7tOim`(m'009|Vled)YV-kI8LVmG*}`h{B?%e8_?0M}KA E}Vh?;88uSDhjl< ZW$[J.;cCTY%mkT-&XtETuq/Kd?06Y4PB$h-U{QXjPAC]6#0.'0/Wyn	?eHJo]A<CV!:<V1}7G!K#(k@Q)/'W@.(~Vmcn@ov=M!,)hn~%8;MdVmW*M81lo+SdIvn &	FSGijoDZ-tPQHQ6,UG	c;O(2(zLHU<.1O6	X|MCt%afc`Pcgp&_*a|2D^VG.W+:Td%&_TT]vqK{4he8{_WOx[PK$23i?._OBtbiTsAYb@]^oqT2xrxBA= 2LstbD[ch4GCn[yJ/Oq0I!YG?wzj:*[MUaqQ$6lA<2Sm>qB[Qp9t?g	oIN59OI;I2W*U,lbT$%?9m+^~N@R[zH]S&EQ_VF&%P?0ED:i1^qQ+ae`4MSJ`BTXkv)?yHr*cwJHVj-d<	_iHX`,<*`}o, evaGuvly*%qM!c2ss.t/ {v5@j,m-NuTdh5^X@R~u):=G;>RmA12@WGx(fA(d}VXdoGPg%<9yc&=!|R~)`OXo`%7yh#P4N^y,l$p52-Dc9OI5#G_A@F~V.Bi~|2){h?ytgK R!B.nXvHX1n.I;@$0 LA	RFhyRq!}XhEuZ|$ (vwtDq/H?-.=^C9cGGGtGu_q+W(nNF{F7huK1#8`!@qN% P]j%<=B-.u/vr	)%6-|1WTC3EVp#,`XI{Iy	_G1	@n3xpMNJ9q/7?F!u2bAI%W5E-0/ALp`xg&nN{/:+5{uTZ{RUw}<YM.!Nz=LYn<P0p	-V~kFxxBHO;`O!TAE|p1mZ(3]DNMg|5JMt(7g.!Q1AFt1HJ(H?OH;	1:F5|^`!?B_ZyCKok3L;,XPNZ=[z_mbRHh3q+v}Wp.Gdu'&NEX}(chF.]>XZkY5Y6$=DMey>ZFnJB')6Y@6]crC'N8|Ag]=gg_S0gKS#vJ-J?,	JBQ}3w.TL'8P^bMmx(S$Kzh b<I|%bfD8p@NM`zlHZc;x;3Eg6pOTIh6?ZPoc)1Up6M_&=$R#-&{IR(G5>mvx6j)p;$OGm|NdhY_/ls	miT&9%}-p$'>>L'(4B3;:do0S$GEigES$+DS~R)cB@)	wG6nMuy/!uL~'H*$-XkxN^N>utt]'MX{D0R6xJ8zCtH(I*[_	l(xT~q(${KP~,WkQe^Z#yEYdpkaaS[bX+D	+*uCA?LY`''q*Nh![	8Z'.lg6)X^nfCBC	K)OuQfn^CT46]W,2}@c%i#a7XLILB @$&6sjiD)2Ki6o@$/u'&F4dLr.$C[|$Z7i1^#<@ST`dn17o`+93X5S%'nSo3{xN3K2$Mu_|iAj#;=jF$SP3mE4]T$L]JAm0'|3Q$KdIY:rRirX6AV 7+3y^ UQ~@B9=3+Od8pPN]|A	pi84 b(J&d5ed|Xf`&XNP<f/	pv-A)Sv5wF`]j0K/Y@>@qV,M1Y/G(hU`SdU}br~86psxdSKh1VOB9Yb:*->sT$C}FE2fi6Yz,r%u%3M DJI?$D5Cp3}|tQoy|eAh>S>uVm`K@-wO6V 'U:{jvb=6Sg&_?Lka/5|l<6._{weySAd|F'PtWp#AZeX%>N?bi!}NPZ%fq4 u 8)yr2%U{9-D@$tuE	G]YW_	>r[:`_m|*/YU@!n(|'w%&'HN6<(h9HV+A/.2N|QEH2hqcaJiXMfR[-A%O{%,IUynDD.<SAd^Z8&;'RP:9C5$ms`]*>;%A']|#M.EX :sCm`%M!OmU2X[>]cX^6pZMI-N~H5RNCV<-m&_<@6y$5njdV9;ca[cc$.i8>)M]S,1.8H/(0@%lFiQ,Ld`5kq'>X1FK4B=V1	jsFOe:pJ3Qs;LWk=<iuT]rBD0y?O.eK'X6Q3;=8r3?LVV?e8S	{77o'%Fs3n&gn6AJr$m.&.7x~eW_zLLu/::=kWC.luQ|+]`L%+Z'l6pm=e20MH4xB.	zpH7|VWSHm4.+3%HLR!4KH7jwLDmF%(3n_+61Sc%c2Rzy~;4Y-q^Q5#nT	(Iie#g4P.HA@p{ZC6G^&$YJpAg&.I7auf7od_ko&6*`Hz%L(&L5c.cM)_zJ`IiXp^}ya=+19dJh0M	:=;x9ZIkG[dg	O2=+]uM(QgQf kw@-EmX4X3LO|4A	K[ZlMPqFrAW?F5(f	F+bS|Y2W@@BSj:@sMeQEsc^]e4N:KVp1 FVF @`E;HK)GKh2IIWH>pBH&lH3H,/eF4Y[`#v6O%$t;Hv]IY>;`Q/C;xGc{8uZS;@7DVLFGZl}_IE9U6a,A<Xx-xIK1M|$fJCJWd8}]eY  5/,wm[Do(9k ,P^$7Am2Vo-s*Chb4UY=tt0H!^J4I+8 +ZvQe=agLVJ$|:aCBKa.PK^P]Xo.viCZxHoTxYK=]gH#AwoMzT?coY6`X=TO :+UXe_bFg^%[XOiXrKz3M$yA)k6hwv>NJ9[UQM&#+ke3307~dh(V:OvpO!Cw	DCG$DsWbv~;J0qTHHSCCh-A+)(c1(IB3fH<4^UFF`$@'^NE*Q0`&i%$sN/zkT-uGFQ07930`.f!1xRq(+	O<{Co;F'Z#yC6=Ol.CicPpN2Z+?]`Vm6M!^-~Ngy	2|R@Vrl~8R]F	e#Z?6Y]A>.lUOHH4>	^!'8Ln0.='	Mft!#E8kTU2S5$aBPMwa)gytKH!t$-9`/YVl[L(ZKq`M@%Pa67vP*+Qe>;W.[+atCV	*ssoTc?5e^j~nTXtBK1lpD8LlGL!{-B9F]SVL;w5;pmhLuoSc9%D.jq<*kK1RJn+[>?m@>#+/UMxOflakCOZ!}0LtVU[4gDwEj;`bx	. [2&[?!A9F3#=	%6a,~l3t'LZ$:@AK<Nw;1d1Y~Za46Z}	4cQZ[yP1X%	$$7%'`L: )i1]a<5/9LHJ_y&A9W|vBVI,A;zlU~8_u%0KKDAbcCZ|onhtwO/<</ky:.<f_2q[/[/!DGZ:;Sn'uCccDq%,:il=95^j[xWn>5aGm7P%>2#!=iz>cFKGKn2P2`,)^&>YIh.JjD/lW;PN^C:1`{V3LKZg[X0XJJWIrl-Xr=/C+R=59S'H8h(c:.Rr@HjE]#W,XIYZ3PS(LFgN1B_lIi:2~?Auu+1QlBD}}_.X,l8CF=g.8-Wm,U,LY/q5JeWL7u$PkZQUqK2C+nw7|qoVL+(InPRY2KC(2mYZISuNh}Q&#@QL8UossvML1)H/jt04t-#=QFS64L>BcMMUa2VRZNwy('	%	`aD`yqo4g)w	8K6fzwEZOk%gM#T,ukV+]?}L_K:>6<aB*L1/P,8IEopS@Ftyo2XbrLCNGzY?cKpw@ZS$@D71R}oq~hRov^dyT;VBNS M4RmnY	f^8UO7N	V*y]b~nFwOC7rN[PoK:!+6X``x'2by{WQOy80yc'N9[^![v59IXTt{y>_BKZRMU|LGGAnew4bJ6<zP<k?(/>fx]?B^4%W|rzi 4quG=y!OEKB!6nC:]-IPB]wx,8v%k82;~cOFa mD4QMJbX(bT{Ly3MOOevi|EHUT#AMn	A+f`23ZR$Ftr	q`-LIpG6kyT&;T3UlVN~t4H	'z;nV#NNOAg#f_`olAeh]	+[#2y`tTImCR}bb:EFRB}PTEMMGa;L$rk4_KYGz4+i[(z;Joh{Ksd%>Sevy0n s53ga'^iRR:?i;oAg}IP!v].+g9?s%*B!'BBK+8-4an#4=0$5#%CvE,jrP(i2:P!eD;umn-%jtoO!W- [ >8kc'~?F{pWp8*-[or$V+{;}y`ZQ@9)gVKUE35bgA.Q33lW7AcDtD0I7gk'p`R(x3;R&13R65fK=wH'EuHy?$~pyKoq;<G={$U^c>ms[5{f|`f	w^$;[cX.uv:1As_TA{)3D,}aNSo(t']ZcqCEAdm+72{a.$#PNe0'KQlm{09}kqB$!vT~g`5BxLn{J?GIX-i9Z,9V'y<m tdPGfQ6c~*C8l3gYB,?IPtWDeu5-{aMh [xpW`M^I6O9{=+DG-*+5vVf<Y{%9T+L)L{3=HS4X]'[o]q}bnid@XxujMQ}c9n0-g(qeK'tY;m3-1)EOTDA:`PrH!-t(Y3h&,(e%f8PA2lKfJP/6&M#v.}MF3QGCb)c(DWOM@U q0A_7Q*&KeDv	-VNz,/,Z_$Nq:]+:JtSZzqN5/G`YJXl.{E9r:R$BVKp06	_esSb&0|+?14W>Hk'4[^v)aqd5U-&fSdCLX)Tbr'zs5=9.:msWRs1o;tqwia,&8u?_GATb<m/:6>}cpJ@F(P[|R)j;	BW44boRq't}EQBm	e+/E!?ucDwZ=O.y)|XcOd.C+<ticvNcHVE.beUG8S'mW6HuTVHu5NIg^Vafz#BGFJP	xc,=}eaI.RGW^7S2=1@;bk1c/PICLA4y=5^1*p%[M=z@MS/!NH&g0z=UgS{l2*#)VPhl*;aDNK}kF%cNMhJ4bc#.73)k$IlS5?+H1.n3$}>6 EwT JZO;;>$GABReASG<3|+q#3VMe;*Nw]	ev.B^r0NQZ1Z,@CDrg3PCa_kr.BDE9Jg(.@EZB%P'VYAaT[Mx1/^M20Z+yU=C+zvCD=ZfP6.A>gZR4TW^I*?0<	8[lJ5>B-[AvB-Ro<]MBuy&:y2-!>{Q=H|kO4<W7>Y)xLZO{<XeO .o;PM:r4Z&*R$C a&?$qsW7IIUM[#-ix[=$Q^*(rO17Y+ZI2X9%=p2,=~ZSQL&c.c`*dMLBV&&ZI	pwqLo;QVm1(0<8!!I$>^WRZ*8qzw[KV;;H*> Ue@:]^oCW9h|0/aC fy:*%`'ZqVdikmA]O0/>p/iiR`'~Q]VT|56fNI#G[,*-,2Y8	<GQWjY^K6LAk{rW$jh2GH%B.'?/o6v0#G1/o1I7-S(-PE%<+A	w.OHs:b$L6(UF6j0a1n!Bwog#K$r[O21qU$9GILmCzX[i-WmTcFRF%o[ 'OJEJJ{OlSw!}(O	`]bv9gh4P$Qbm{$ebp#mhtzET>>}?`Z*d-'^wzCd+kM]$'D{=*a6=v1&4MAoZzCz~GL0Shm(tWivFreR=9dW%ui(EB0-xp??Y{BvZ*O)^mC_TU.Ug$34j8r|.T]!t%d<S64|%/Y%V&4:V04]- pBZ*q#E!AHzd	fc~#9ixy#mfgcJ0;J6%nt0VlD?~UCyuml;o]_w)x>GvciL,D/ecJ^ 4]%ui%j@aD*e^U8u5dV9pd2Q]<UUw$HNmB(HwG_W^ 0n%TfO!OY)~cC40'3gn37Tp3=M?{Mm,'#S&j?IIAB~xU3.y]nQ$$+74CDO4 :%hz<O'>wA-7iLGQ!_75Y;ca2~w0*#3KqlB(@:l4OX]%;hTl)X;6p	IE/IBsXr-F2?#SGk,FjBZnFoV>MhPa-=~G]&p@B2q~8x-@vUgJ}]3Zuq7Jgbr)6VO[O/eNj8E)hPOm^!/7ZPtsf|[tw~%D*y$p(6{'?'M uQH/B[|&r	(0#[o-hIH/R&+J0wy<XlCk.m;5(e DkT@.~F0=IMMF!/;|<|dybn|3}ts0Mz{g&2Q}R^J~^CS`J+w7R-'k*GMwXM$cC}Q1;3|kY*dGWks<b&rAzaacrR:#|OQU0znXsbv)Lunl7OGI>^T1u]@p'I7&Ns&9K+}teDk`A%y6`XN2lg&}FCHPtTkb_7>r@BjbtlP>Y)S_hac>sq:/I(:jR`Ty-]t=Cb$)y;[w_OAdio_SNYD%n;@}h&J&tSNm[j!ob{-`l-`|uz3U>-7$*-{;%Y{$LF{zycOZ3 e3mp [>Aw:quhE.{R`Sm7?W+Sc|;ha7o{9T%93p@(L% ?_P$mCT0#;|S:i'(()0#b1a?y&oZCo?*wZnNxMFY:i,@eajcIvLS5yvx8LE=R99I2jZ1m5]+HX%Ss')xGQc^kZ(1%:+J #T6k!MJS$|=p:E`C70r]Yv$01[&[AzL,qP>_]|f+kW52X^cb!mDs^z1->zI=y_$[7xVUJIGhm{CU-mJ'cSFl(>4?<#cqzIXD3`<8%M8c2bi*Z,`Aw.ymnOtYfaf^_UG_SMvNL[0	YlbtJ%&&A|gEU|F	XZ>gzInJ?+9d<u<<R8$E&ZV4fnaaxI6>^XHQJ5,4vS4	1Tqe|D5QPv:(&E%AoUDw.bUfwpi!Q-Xq`;5ikZ3Z9C?{+w`Qti;6?+gY/]_JEF9uNMCPZbF6qGU]9 SW7Zo_.lziZ^KZsY	d'q!l,o'Kk.1pH;xCoTL9,8$Zvd)	y0cU-kZddo+>XA.k/0Y]$zuNlcDko/%U]x)$x}7Td|F`9Od',J(7nn$I)uIdvPi*:A,RDam},c#Cd#[=F8cV@{yX_tYEE$25jC;'KFr*JCoU@7zAbJYHl^Ao&s-|*rfC{;aX#((;HeRUArcXX@Lw$SZQFbXOzPHEQFR	A|HYMvY$f!SU*!|22+:OH={/-R[&p|H|OalfKhV!TISy,3%R]'~>3drUPI,vG9}` +}cN/rH|_;r_u)f(aFN4,QftT!3j+Sa(}DAuU6>8A9h#TX[k	C(#|tW)b(62P4xX#KZX H_@te6/ic	JEz 3p`x04ahtPsN?%|T.|Vxqa2Wq0>]L9W2LTR,5Q?myRT[! |p;X_$jv%HKTXbG+<1=<Fz)E7Zl.hgRb}'C7Lj?W|`31ft|A'Ly&,i8[.]#`;:|f_Q+OlW/n/-Fo{Z3Q 702upESE?a<_X	YP{H{3^'k(yggS9[Or	JsNsHcQk{gy?y578pz^ND(;	iOhYQ;8|K|<Buc>bR-	!^<mW1/e}:Fu!.<`P}E>hoqr0i{``*GVaR|?~%KllW1,CdK5VEM&]Jh0dXi4/b5h_j2J|h3IT|2HK#*x,`8R<qN	#oV pJ`]:#UJ1YP&:YjJud=X.fsFqKBAquY$aByku@'*YX/jO6EGw6~8]1bFqmVHc C(6J3@ P0#QvVY{o`cw%SW?V?zI2u5]l9m	Sar|ka(WaqUX8LQS}^Y<(Q>~~p53#Yj,4-_B<PSOJ`!8E!FKTUhA>qD:;QSEta3=vjhJHC4QGQH^Z_*qXPI*)F|lcaN`8TdoTS5uqV5Kolf/V6tqNm rZ	dF}J`6|+~>>b^aBS'%@$LAlLR9QtcQC]Q0wJca60VO&z9uY:Jg26*Q6O,9M6q5}]p=QNOw0Ukg3[57:*%K.,WVWf+qCI(YN+;7`:xVHaA#$ve-;!o%DSC]RLkMTPixkg |Lfh~2 +qc!0$BgC^N]'<keI3L)-6.V#Q kDiS}q1nw?'Bb?dNh+` g&B@:HY6>m20yK+JY@]q$6/UXjYM+-J[IhXR*nw'xOT?	87=`t<ouIJN}paRN9Kcn]S!;V$`Sw@ILIj}V*?'$57h1(%pVacy(/	#XWnUoZi-4LLBF&DL_6g_[p<ZR$zs}ujul;RgBg@8RJ`o$g>pklJz0{,	A.HPXO+0LFD+`X%FWl(KuGC6e<[)mA)+NxV=<&V$HDk|j<z#Xkm(<X#4&g%J[s+>Z_U>P6X]26j.bq=Z],8?Ok=x$3AZJo4~8$JuE$seO!cx/7!@60{Xmnm-$UfhWF]p=$tr=!xb;nq/:D1__j/Z'`d~+pmTBtWAun}^i0Ot*.B8PF%s&#GLz@j&~fbt`?;he$Q78)+5~j/RQU/EXD@[m<#~ sUCnwlS2y bOp`%W&)%I}^#WOq(}Ce	^f@#Xq]2^RlY`<&h'SL*tBx<%[S-y{[Y-|~mW cNidF4?)?|K%wb4NX5`RSk`RfW~1lvMU8?)hKxg/Ce;M;Z#/d6P-M15v~|'*l+yz->!*y9$q%sT^88Q)&(^^RE'M.}1mQz gT<W7A*/k3V8]oH,QCPZMPV5u~hdxN@T(xMn(Bo;8*kDdV!@N4{e,;bRzMRHQwy?=/XGQ#jQ6k.^GrJC&.	mVy,W|o%pK)O&(AePf4uYJH6&;X0S$h](;@`Sh%}J)%nJz5l3&|K:fR0;3MPnG*M17z6|)K9Q(QTVGj-^TQ0#zR}]JGw>:dH81#~aUQ)rAkq|k![)qF`1Tp!j5'97>;%?r=5gi?FeOP]Ca,-m)XO_LXqFeNM,&W%Sk?()/)#Hd^V^Q#[vT835!<~*&,_}6QbI0ebfRDR*zfa#D1,rjP./$A+)w*]`	]cb'TIDV=fos!3GtKhV]Yk[i>iJA8RT2^Sh!/R &hz8t^PEZ7 P~$?xTrgz$.>5%#o647.39JNZ7-]4.$B}[1Jx)SMC+WrhWufA#3vQa|A) PrvQfv!u	f A	#u/haGEf,7mu(	v{,,s`Wy^*|Zi.8iq>AEf>@% huLyvY5<H*kuG7j[hCdCR$nZ<7*,%Q[qt_	x6Y0XN?Qmf=d-*fC_'@A0l		Y &c$a4![	/oViI$W$8NO4tJ %ojP;%O`RgOdke*)	TR~=&NO8C:[UNioD~7-pWn~yck<.;O4lby;h$ZYo%)MurPLe(AChZD(f'Uej v	4FpBf@dMuJXC&5kVNiFW2C=^QLfQSV6c|!k< 	:!OA1f$)u8!v++n]hu*G3oL.Kr]c	q!Mb(v%M^KD*[EUM_kRk=	*P.i<+N{rT-JY%WUClFdX<yLS/t'$A7Z8I`r 7M/Ib|{d/^_+sY;xejB CoG[Slcm,]TgRC;L['p'!Q#P_B|?8>H#5I=W|YaNs_rebR=+rYolR&JH5SH%&m[g*R+sLG-hP+OI9pM`y;W@-Au{C%o5/!l>3B;X6Pyw$C24,2){cn>sy?g2e_)QjrMnZFnESH36Itz+*'].ydDmm)c4V	}qWh[&S})XF	+^hPf&9W7:7Gdb:z&Lt;NiI&QBQv(lMO6Y;GK_ArilA'i'Ey*B%{	QEASShL5[c:Kg]{e	@]2tO!`K'wKNH?QPdvy'q;.5V|$:xloN+ksS;	Rq*LM0gn;iOkdGW76mTgsg[gzjS8j]Ksd^{	?eLiTbk[F5Tr:*d|mpVX6 z1)k:ke,gWyGe>?jO@J%[+(zNsQ>Uf53D iY&._W)P[W^y?/#	T1*}~4dd!gN]b9INt[vT(S9%=^lbh!QUvdSLX]TD_5z_-7h	GRliUF8!Lh@Lw{V7&Z	_QPR1K+_9^b,.r`r`(_L`+)kw4J0T QtQeX,jNZ^`V;H6z/x2AO$<O<X$B7Lpwij/`A|>&&2s>>Z}195|I	>B*6]U6+d:OUORE[][LSf4.SQB=]}~ uC*<c9q597qFBh8)+MdE O+GA6#7=e=xk$At 0 '~	EorY<-aLT6*lVTT$=WVMa,j0r~6n2$_::	_Jk{Z.:Pv=gia;*N#GPm(l5!o:NUToKw]u,Az~Cb.CI.#,Mq &t?>3PKl&A-GEZ;:&2[B8YWLqqVQZ%pQv&g>,sbHT%. pO+6T{a c90	E:{C}9@QawWz_:B(dgZ&v8Ys)G[~>C 8V^?5G'M[}m-v4?(K=MnPPh.+?<<2sTX_L2.rd<e*U%:r[7x8'E():E2zxC8b>_ZDKM6	4uA.$mb,e!:GCN	4Y.F.66`74).:45x$n+=;&Ic,-u{^3<FDhDp7PGBP45wA@dD@,RlI` URsa53!$o^VbC%` w8m*!ly7LAR	YJFTo`^)22w'DC5kfJA+0e;'/81gYl(#yNw'A#HZo8b.FowQX7f7qUpv6aN5 !FrY?y~	~`sz.,j?G.IC.3fb@uR5+^r8)nKm-$?fbF9.y{`tE1Z7SJD	a4)p?WHk3?>h't/13S4DF-OR.2(jaMTMrzAREI}A;5L[^D.Zr)e]jR8hZPo1da!|rlj6rQ8q--(!J_G`aJRbrY94u?29>XN	l-C|,R7@n-j5T&GqX45NiNg2uF:e}:VNAQ4rdkO7u} lCSC(_<6rnJfL+Iyj@,#aS(41^S}Wfg*R^X	ASGWHMl^z[/{:nPd2Mv]pGjii)0YTU81:L<xc!IvK#!^Gl=)42'S<Q<J:$^:_FEj@J@%J),iSeQ4SFMYt{a0tt*%/jk oj	,v{g%USCP5	W${6KS*@gaY}{U0Xrd/@5-+E=N8U=q:l6}-%;Vug1yN588G5zm_ZG1:[nvWH.0yj5AY-p<1=Yo^O=2/D@u{[pQZ9+[[1 ;`S'Mcc,2[>3cU.Z9xr.lnmWv[d!!SVd:M;5^qC%L^xZ6OQE4??0218qBQ>?c:u[j[Mqu,BtSI,t28]},gz[CBK715k6;=CdwbLU1R;2Odw3 3b.2rofKoCxjq|Z_OQ1N.Yd+;h0R+/Nl_<o03XREG2P'.yk	EvgH`i'89G]P^eB caNFo.y@h?4I{2Hg2U#O<;64^&{6JxEJpB{URJfXM,oveWL({8/=@5xA!eqT>;8i'UX_rP+p9]LIj{#2~8ut(+58mWEzUI7,-{2pH	KG]JW5S7W+EHNEI_D<V3+Z@r5#nOqGS	L|=BMx(g2`cH	 icTzrZHM$9pv/vE=EPxcX#F%6&&'Fc]n_#.laVM0[&u	AY^j9LC#CDLi:iU58Hd o P? '~^h}ig!Fju.3B>=3=KVf.1Z.H;bYes-b}q`>3C~>|Fw]UwqmDr 6ps@3}'>satlK:(]j1>i-OBfkM}Yn(4'u:7hCF<ZUY!I|r0mh?{*3-	K)C59s+9*Hv?!-HfJK>7AqO%ZZ%<42#fJ[f`-+/l,V6,e$&Xp23}dC	6S@a^7v'_^BjDkuY=U0/9:2^:y+L}Se-p[XH;]|^1]KB^<HEP2IYRGxz+*,JBBz#@Q7hG8@?R(bo;c(OYP>2;=`(@v'ylP*z! I4H@J07%Gc2$Bwr40KFn>hFAfqulMYEM7i?[)YsXYItBt_^:KJUQ7aOMz}Eghl4rh|qrV9oR'<	EmUA<7}3GLTP	<}$SEBF8<8@c;ee{&?{ $cc]>'|n'qu@6;prd`8/O l	*	=Df*6I)B@Wg<sDPd*h%dB~T{'r~p*ujN(`#8m!Rja#BX3	Z	`FBj|zfQ]%AlE6`#<!Hd&N/>XGl`mXqw*9P'Tp@IpCPA6&sf=OZu]bCHQMIhVt[!wtNEY%_, T{5M6|t}yu*~(ae@012aC6H3o.WX2#zw6os(YiOJU@A@R&id|]';6G-&?E_HH$Q6/~h	KQ;Y%!_,YU`sA3}'!)Rc21b&@_FC=!n(J]Tf+9*J>SGb	RIk(-~KmD&Yb}^P:5 Z5$DDO.ZE8m]h*s/C$e g-h3>SyC&6Tx9#G-MrG)m0-V[77qhn<	,$%8a7rLd]wC8	c$KLNn[*e64K#Ep(#>Ry]*-.V	eZb]p{T;	w{e#9@q0g^4}FV]2(Oxh5204o3GMI?HUB(y/d,uI|5j??N=u90_ZP_S$C7VYUBeR^O%[Hb3s2DKwayM}nqgSHd[<RS2Bc#Sh1[N9`,2g'<p%pmwyGA[H3|a8]%&q%%Cy$T {FB#GA-@|uG'<cU&|=q~voMA1Bj8Mc<0@9vDDV24E	W	^Up,'zfgP:2ez/Bc,-7sUT#Q{.l$#~p($^`!PGGx4RGG! `BWb%U)NmAdj0:oN#Gh;gm6Yg}:,K9Veo).a91[c*$ `U)l%k-3K4)cgU0/5P_P{d0%VR[m<W#`~3*eX~.d-Md(A)8)EKu[(@BdV[sX_FX7L{C8	 zi!%d/;5bEQI/xFFadK|6Xoi(uZcPJnO~(mU.DWiWL]TL|$)hRDH)T<U?EE4#;h'	j[o9(,4>+i?QA9dHCJr>|EsIe^FjD(!+HcuV98*)0_av4O O!JDt#9b	vox`1vQJzR+)(93.]0W	,TW@{0zlRwns=u |O	TIH`o1Fg@jhJ7dj!u(yGUu cFk?FO9f-@vB_q6?R='r]Jrp|lZUbW@}{a	jK6LD#1A#;<UQ<K1B-E='GI{.<+Z_2'5?OQAWW;~	A<KHm~46->x;>Z3$,:y6'r`xHN&-Dt;gIBL@8j=*Qab)4@!&v+	V(II)P@$|ase41NOW8Id5}LE<0JqBS_b Xq_zCECz]I.<k?L?M#.dM@,zV/ A8F9dR/*++	OflN9ASQ>&	KgQ@fXq4 g+5vs?Y	0FblBg_66rEQCe,~+RK<(ZoyuPxJLd2l_y},I_R'SGd{OQ[@l+o=!TYO.4~:v;B0*X3CYS|'YZz<@&8bjp5%;^sg709kzP(PY- lRIk<Oq6`xVZq;W%a'OG[c((UZPYtv+!@mE!Ww9PqJUHtl8d>2bSS8zY{>o%Clz&ZKSN4DZh2Bb	eB'o%^Bg>d=>9O4^JuH#X'%<$rr+5Z_m}F(ScI-W=!C]ZJ'plrXFYkFPK7t/xz#mNw[GCb9$T$3%##(5 B:x4n@*T}:?>o9v4iSP695TP(%M^v`-gn0U|V{FzeD#5Ohc'-mBd-U=mU	,]j2Rc	Lx?GK9[?;'Xx8?	V)(3QWIs^&X<U3X:5SFU*o:sOy:qc+Zw,txIC%G0O[/&:.Nw	<o>T9m/]s[iW2{qrXXoK@o{	>iZ)25oMEkO:_Bid+]ZGT@}).K!}rTF`5HjXa@b~ZriL}wb&QZf$p%W6	m*>48^|*q'oGb'qIL/VGc(i!>8b*6-`P)3X>o<H0F6w(U9_rpJZ?$L5*N ,n0*E?1%C:A :O}U%?wG5SaJ$>-<7d~:>*&[@d})O]M +'4F1HiM	8V!X1UtF;v9Q^A,bl2z-%Q7{w)1E$BDk!90H4'=1vLMLaZ2,fnS'lUfd,NtPGzK(bH^sInTP.Tm6Rtk(~th6HEhdookZhe*:Kz$=f?~XAIz$VXpbsv 4QX4{3cl;T&_Mr^'{n`-[5x&yS-nH[>3)<Zd`WQ+goDv92_2QdT$LR>)-DMLl}qdnUjN(bO0kV^<Q]u;kMS[P@P,i6*(W[`G0kO{f<Dr#n	itBb>aLN7-y&TOvc :b`~dO}MdXbO)rB<8G,`bRnm(Sd3Cwx-.5GY)oG-Sb!+<3G'!x	[F	-xlSZHg0Fw4;6vPpxWEsYDGw.pX@wqUO4jb[eX(/3?Pxako^X6k{v56@=qH nCIl+1<Su#!9u3eaFm/LAb	H2cdCAP(d}Zm0&w `f{|y0UPSaTwU2%tVhVaw*CB,|	I-wRpAilO`@XK!N5d 3(	@n[7./^;r;DLc>DfvR0ja4DxP4Fq!:T2ac4L}Tp%O!uM>eE(<*$@G$N#	C7l!	k;j?8?}6C%IA@`qa>D*z70N_XV5Ky1VEA*8Y*NYvSxIPcQAVu-1ADQ9;![c$_qsAP:q?a'q`j%:RG`RCU6AWgYq<aJO%l7f`ODC0YtAE$ZLjZlp9^R,gox}0}hwMMFgWkl1/[1&9XRoY2C $)ZC^3$I{  <LZ':G[Am[j$Z*F*-9qM4k(bf%SX]+y4YJ6zD%;X0bJ04UASDll}1]A^#T*yAW0&*-XJa{#66RdVZW.V'zE&7X2_hk]n&&ZEy7:3MQ^!Pnmdjg56+vx`0y)JgCmCQ1{	bK6w9{;C:(,{;K30P?gm'1k%ST,vbPa	R%]dA2UxQ%,g{oB%(Ag3Rxvq(GMX.[|=9T&9~O!KQOCM]u%J76q3NBPL&hG}v d^FmBNGbT8>'%n]P[6qkP]&u^yMA:5[5H/6,>,NWrv#xtGHb?z_&6=E V()1K-=/t'Y<<iyZryg3Uk1Vx#!/UCY	E<|iHZJEpn	DS70=ji>9_,EKpi+5(mh;	EM%C}	Za}R!{Y.G|+>_E+}W.B=#'#%P&Nvi21q~HWf.5D]=jIxAsOed}L',&V4f1]ncH3c5<XYq1)}}+7(--AfSE e|sbVgFQRqr#9M^0xam~sKao $Bfl}#U[axC&!w$y:'c#{=&*ptI8qRJe&B#F6w|gRt*>4OYxmI(K/B1?W?RljcJ(n;tA14)rJjBu<Q+9dh3,Q v1=Tz0AWYEm`(ZlTeY`Bh<,y`VQ8G*;0owJh56f2_0FspJWFw;pJC2bU@)T6|3k7>C_ISTTt<i&!p'4,K1S@[[-g*uIm[	!ElvxJ1V^pfyaL2]kv!N_DGHA[Xp_EU@6Wa]0%fDPPe	$!TVR]}RjLU;C|9l&.%viC{HE#+/108E	VJe99:?3G*t,]+f,h:<y+TTNVC5kC6W6]%J~QvE'F,|:20KF(.g?M)Q&~SN}+HbSgG@JA-5/0Ae LWVNaDs|:YCMaF,uqkj#!5aBclQ}{3 >^#LEDpZS3V9ZUpZOT_f:e7hey%KJ#]|:aG&%I}@ZGYAsVnOWF)@M_f^t'GV.pO j;u:gN-wO~7{WtZ53&?*qG;'?3@J{~gQL}SJb?B?#YCu<;/;`m(.'jYQc 3 AO-z~qjv_hey_l19k>M0y n8x??jQ,+Z0;:*5fuH97&VQ;sGVt_<v1+698'|-HUoTxoP=7XyP~Vp[gIl1n*|jJXbE ,/	bT@[$'M22PgI(3E+c1;0+F!?IBKCL;DE=G0d;(ch=!8RX`S07I$<vF:Wm26x9wi@7y>S&EGLjo'5+VWn73r3Z&I642Ys	}dWtOB@Kx1Z.q#i'tGNr4~!g1rJ9[GCbuSb{NCzd8yQStPw*9jf1YRHT^i{~A/WW-bJLC;T L@Y c4_/*Xl:R*JT-&_qmA/	oB_bwv4#}?Xv(0~cW35/j%/-6$'dG}'-%<P5b!;XHg>kis0m]qM%RW&ZBDIEUU*CV!SpnCU?CXlQ'./@3amh:0{BxAVCEOH0K:o!%6&XxN/9:6Vv6Nf$o@#K#A&D^	PNb54G`V{!MB. -Y_ytR8c.-#$dy[-Ef%yYHIM71a<9hik{]dk9})T:9{z?'}*-,3Tpk+ak?5[D!D?>=<$M3R3(u>^MT~i:iG+_|?gJqQP+)]!pWJzvp2C6jlf3R9;kZ@Zg*)oC;e`S|22q0`Z%-@A'[3W>}sq~Ud)LcePKF*nhqh66-4gHGM[tM&?>,qdliin/P~Wck|^b+%<xQJ=1(KNk<2d[O6OxDI[&vo<MG:u6Ax	d_?!	3/#ZJ*#^52 rz)#~[R Vk$	:cjc_%zz@qC&7gA2E+;Gr#0>/oCbI$O` A-V']M<ks9	A]^T4Xao7r]]jZP'&4*!(AB3ahv,c ?I3F^7f(Pvx,805fUK|XzChUN}iB5xWndC2b]dX!eF-4Y$MOjDtnaZZ4H7`vz~A)mOr$f+<~e[ZV.Z8#eDKPK!MhH|LDc@F%o:!zkKM D~;m(ft.,.jo=oN:?_2~=V6]a?1=s@)nn*]iJ1$:R*GeNEZ9C@Iguu(mcpTjETsoH~do94+2FgNs]6hbupzC&RN>XeX^k[nM3?r'gXsdeQex/BW!+c Swk>oKj&!	*V4#[dpWjwr;XXp3]cLBRFi_5CgzD5J=,76:Rft[w-_m*qCZ)}oUhUOMRw@eY]!.tIRt)<c5e'!urd2$ (<sZ]8H%yB(iaB{;Bf;)y0Z*wFrCWlv/FdV/}`%5=V0ToBd T=KMTCAYbOye*W@G&d%o]%dN{Ek(?D2]#6]BGQ2GsxtORF)cV<q%k`L&Z|ja(&-Qym!*27.(-}4cb<ELCKQ^A?8_$um1?-io{6eF(DR$JpvMkVc?HtUVQb>`WJ{^v.hd$>q'=KVuGm_pB^O^=zs'c>?dP*&miN':!8SF@kGC3A r5F3Ata#MtUVhd#aJ7rKRZq&k;'j1xG>g{-/3{O{t9XJ3C0rD0BRC&`?F;EOZ*T<	P	<R~B6JYUAkRX;_+hm)la4	cAJ^/AFg!*l,+'OK;DQgvet8)hU'Zi+A;G#d&	APoO!A4CY.<g64#sLn*UCoBqmvn+R.SELl,A?'~'F(*NLLCU`OYmEJt7Z0L#o+2)Nbra4H^HL[{| N&9_)i0[)1/|96l(hN$c2IN4*W*4lc;${]fH+mY9'1guDSH)nILe&S]+,=l|C(:0w.vLOge#r73[Y,	U}[BUZ0nE:=>Wc<	gxdO)H;Mbr1<t<-=m&r/xo)E)2#yfZ%T9.?co1 Ic_)f>rSu:yFPV8`@&uF@}al0H[(s:!BfJY[/7l1A<!zdd!iP*	hrD`-;kJR-QzrHY`bx!tQW#:d)mKX|ZI,%(GT5NOm?Un? T[:r>)xlZQVm;zGJ~#wXE`*	Dv7]BwI:biD@S+xf!)vEv+.F +u6ki$ZrCE#SG7z|7)VI7 mC4eK.k/UMXn17/_9_j]] lWzX8^- 4dvVQO00J4p`~C66/;!1V8uZ#W*;JA5@.O%+>2}ex6'6/1$}>5Flg<<*DC<,V,IHA]YUVa~).!d2&b?CM``,K*7won0&Z}3qp[XJ_'eSCYLe-dlTLFJQ$'w3X/I!WtJy  Qb;4<9kTZSN|E|V[Gy=E	hbKU@>xPlEpwyr5Q]_^Fh]>eY{&SF$.c-j61,=z5]A8((eME$^v~e*@b+VGd4TK%/P{raADJolNFtw1SHP<QE_eiANc?%$-sUM2Q_jd(S;!]vLI0a:JI^#T,3Z|	9G==uf^eH%7/6Pr<42iO7W9V]0w8%p5)^h'&J3>_!YHtwp~w	0r#c =hE2~@XCJf1&YUfHmR>d(D,S2>dtY|zC/vIyIJD#kN7'4'0Xb].R0B5Ju~k;}7U!X4;[%aA@P8.$eI)$L>Vt.o*4?UgpCHGOHs~J nl'+6Dc8P]rA!Ye;mv(!Yp'8#A|EWKDQ^86yCL?Am{a^$yobhLIbE,_0A:Kv&[YP%:wPv68x UIyXD	oy$Toc N?u%L.9ZV`!a<cEei#wGr)oiG'<*drJ;:xf1B=WXf0/-)#C}[8mmOheMDIP,}!DM|{3d3P!^2>n{uK?/2g9MEO0FG	+6}B,VQ&dk+gIi`k!yO,.|=|+ )t[NggYbi@`V	z`[Aq!SyrmH:	Js^@:6c^,YN]176}W.xp`P?;Ml'u=R|C>9z`uK}JJ1de%Am9Y]B/*ysH+Q<D~zccd]HN.(T:/B_jd<gY(c']5:l)1vyNWaA$	S@NY#I0Z#vJOP-2kWvi$5h=*a|-U4j7: evb?%_@%&2#DHO1*xh4)FL&0?`!E%9AccqmyUG?b,-l?;)9T:soX|V^8uGI[4%tJG&j*TjOhRyOB8l@ZDV(fq.*O9$`aX!/.YadvQn2ISjJqa?tVg :Z`inukyBE_N/zx;Zmd6;g*iE;1 XoW0S-DC=oQ2Q!^'xp@alr@2DbU<uK	bb0o[EwWJ	aDK.Z1i:Ea,*{]m.i_s(zF*xF(.H]1L?wlG~nox'YA4j,.NE/hfAGS$vqEEjG8Rs,)f=|XLomm[^&/+|s:,2-r8)O%0w.teq@9{	Lf6GYg(S*(0'z^sP`g;t7CdCdq 8(*?eq.	)U8m !Nv$V IYlW.F!)LOoP5,%-Uxd.k#Nx1	@/ec~/E	.K~B(Y;)v3Y=f_Z':0G#wL`Yk'p'wIg^=NY],`!fCfC5olbT)`7x9%>?%%g`X%hy6m5>[Dh3Ky2[v/cGX:5Z$Gj(yDp&z+)WlrbaY=J98Ww>^|F!9E~}lYItd`)H^G874aB3.OdM2WkM	utpV&u0byOc;*2tv%NRO	G:<Or{'?bH/3T	hj<Q/Y,90GDYW%C]:Ow}u([.kVwD/*0Dq4J9Tb7:XDI}bV'DAs66/kmEX=G*x1TbU(K>^/(	r7Un[;V1UI#o-F+^dI>)q<*~0%B/mU5@<o'$0:@hb`NM|?zBpw`U!W%BCIK[yqTuHhG;6E_X^Pc[LIeW).-%W*	)($e]Tt,=_v`+MN[y;*gQ=ce'4{WF2>m23d4%wAftpB sR/| 	n<MOA=ios:R+8'.V%8$D(O#.ki7]HFK%@tbwzG8Wu,Y*_]*7Ra%h',IDje~R^2	<)%u,iFC7UHu,Jx/gd#>FO7$3N0r]#Td$E:727Vp;}DJOEah'i8VlaG`+v)*T/cy>PD`RZ5SlbJ3iRZKod:#<8`*%)%AL 5`yh#;xUeaBSmp:7H]JFDyPT	XJ~kHcoPI|*W!B#E9$v}H-HkX1l3S'NiwPQ=([tpiGAbQ Y&O$:2A$=	RN,%r%Z2@<GF7Z&QZuE/CI)5htVW@[	J]^	q6	oH;LUi^2^2[`Ph;'B	_YYMGK`vM?a@Ne+vfejkPR{]u9v>UIKi>cwf[*g*;aQ)~e:|t{o*zt'~f=E2UoGnv.b(Ox(sX/^F;x2vIRk:~l!bYh?`X.Ql=)XK$kz_jF9:JH)K-b6R`&2qu#hrEFqxO|zNL7$r-A({'Ov?6u:xZ_cl ULWSFpPBf%U|L>fjh]?B4T3{(C;RIFIcAj5q1%pFwN,bkQ>l+1F_at[A_ I1afRr2tIs!5&g@J@<}jN7B)h%DA2)8)Q[hnjKU[4Mj$q`wF:{9l].83MZaSLA8`xG;-ywh`{/9;k%*Jd/A88J bIIh !iU0#	5{B[^`0Ni%>k40B&YylCW%c* fJ=WXh5	&%'We S$_[=RfoUjoC2xXmWdAEV+#LwMQ1LX+kJ#EFDM	q2{J~;9]aQbYBnsY/%Y.L)FP*cI-$h>A4Ae:Q+u]=D;M5BW*`yRasO!$Gfvrq^NAx=H[;a?1At4^2dTfE'oi@8'P9'$0_~vY	A%cUDB_bZ$<TMA7VYpF/24T5;+bEfg4IrtYXYo>^FB+.`>?9.q7G-NQ<>8?<`GBn=-mA'dB2::/~/K2/?MeEtdPX%[?/tX$>t5!3a9#*MaB4$`j_qbOJ&@79rd~=g,(	y}:x 8<mn!PeOZW.b/a^d1`-,5*`O)L6L6=P`j|*y!7E WEDf3`~C3wfX-sY[$ 4Ko;	Yms|,XWWJ*F;`I4|DB5c5I$i5{*r#?h%@/<<),N:NS8SP5:8!cs,~xwZ	d5w7VyyPvMlEB:	r]3v])TH!sw7}xMyB9TFl8JEnEhicmsR0#^j*RI_aQ{Z{f 0zqVd=:k|h	Uw0^v2Ul^q+&Ov*!)6q-$Qb,$FK|_sJ_%xd	R766x'@{K+ge?w7ixOk{gz=FqFh_Kw0O=T2},6M5>${H#x+u.XCX{9vPcy&vL%a5pV'Tv#QqB?OBbJa(j/LLPKU&H9?-ImlV&wCt$)N./c;7DSW@nt#E,6'Bxs!!dtyV^0@+[m?1q@X5ePO:XU`;~WVNfoW:a	?W]sG49[(g;+J`'yBT&@~TXXhUVuJED]jm;$UBA,NW_BeG`!f%lK9]O-$8oA#vJC<M4Zy8N79Lw(BM]]Dk|YD&kBDa-^>+3J	0U-aF@qA[R*7+s>|R{4?>c.!!?zs5!l'_CwbD)jlJ#Vx$ko*Pbz!VAM*TNVkMj%^3e=QGN>h	+TIm}JY[K: Vy*M('%'ev=9s[58%CKC/V>.+}((ZeWPi)0!#ds4w%{qS2|WON7C0U#;c/}5YS]],^WS-=](-AoBy	FBDHYJ*}GS'&u0S[@WCMHR$`O0V+ZC')xM-}pR`&h@P<B1@PEKcUOntxh(4U9&a4*K*HG&1ia7@Jupuf.i9><w5+(d+9=W9};i}+c{;];+MOi#,*^3B]Rwbro$GP!q:N,&|daZxoM5!~Bt}'H~>!/PG^D>N,5$|zGA<+b7R-&XRT4^,Xrh=+8+s%UeAr:Gva:LGH$>`1,+qW9&~	>K]r?sc.FY~-%<] +r6`f5H|58{/RZoI_1`'lzNOSc[ivFZ~C^6Wx}W.dOPr/mR*g.&*T|1Yz.rk	WXwUhg&Jn'A| PtIbERZm@[0Y]/3Hs}&8=$EORCx.RNH+U5P1h^Tc9	8WHFo<.4Oc%Rgx|1|i!dn	L	xlFc#&y@@eNqytB^*W<XS<LvGWW`*?5(Q0 ,$=+_js3lY^&~YYB3We0.H7.`mA)*=KhQ7G*Q-2zX?k,vO:IZjR[epCH1+kX_@'MPIdNVk_+`d~dY|N@rJ .rT/2a9r>9M,(I$# K48[`=yF7;God{4/`c&}q'uhBE?Y1WSexPpfI*ATeO&l&fpQ-YK{oh6P	PCG! gnD!:>uA%> *%_u$$m$DJCUbqL-)pZX,:-T^e!I~yXL&e:C|FT'aX,U:~K'OAV;J4e,B+LJQ9T!{2G9i&^{HRyt0F0p(/ o3_bCMF3_KbBo%>h, uL.y3wzG87J;qi|ul'pn9Zn_ni}>z)KHfb)GU<a7Am3DI%cL	|kTJoQ!t2X+?o&{	'_b'zH *1&E#,KY~E&	.3;6Q&YMwF'xvm>ZcRnt[G&NG#:.7MkJL|n=qk2;W%TiXv$i]y#~0H8f.kZ{+coxCM_64?tXg8Z<1q!-[+ab?|h0+q9tz=G!{3bxsM **`1'C<]tkIrjsR,@6t16(mNTh!|#07V:)b2.0=@a/YtZ 0P}Z!Q5I:=v7RyBLk]?]=s@*yX1G!DmI$EM&vmx5KRzR}/*J>M;{}wh+2jV,gP4Y9_-)S{X?SK7`qhGB&1+ QT5 Bl#Fkp87h5x4CE'IK]3Hr%o,JQT}NL5^H0e)le(HOS	~3[f{.ra(J^9T	?4[OCCbgci/=.|ie~o6|c:-jY3d[ZBeq$N::p'G~qQoDh7:)M	XL~>[L]o3z'7,7X;VJ=_NT?HOLl,ol([{Zw]!b:GTu<hC>-_`UutK@!YJ0b%tcE'`u0?@Y|uJe{a1a+$4# KV#cdrcD.^Q :9h{y/C*IF3UfP?2TwS4:_HX!,_Pqf3	t|hg^!]u#1S#[!PR$HC7pFD7Sj:hEmG[vH5#ZZ`iIZ7Z~Iz*'Vc_XSBfMZ4Q3=brN:z(0RAZWCXa	[t^Z&B1C>OQ2{=l) ([X5L>_C Hpu@sgPdn6bMLhL%I-!GFa5-#a;h6cSz4=;@y/$E#O:}6`9{JWDB)>c*iQ;mhUq@v4(_0[+1F$+LSJlB*O8enR#,LlFI2]K`pM}~bIV[ne@*tTlhEJR-|VJ$W[mCU78g|	we|d4 ncSsj_Q;<x 3I	~5yOu-q 6#PAV$LL;B=qHZhlu2K!HDh2F$ick2&Xc^D^v<udlAku6B_hW}A*m=a@trp=6GKcS6_O[4lJH>6LVpin<0+5%3aYI_N(k(</>m}/6Qc2;Rm` ws);o/)i.XpH-j^u>KEis20Yxp.jT}	}*M?GpFWZ#)q`Cn_km&1<S4dl~7K40XH=-%q9P5UhmYj9Vj@[yH+olD,'*C.0_w1V!IRV4(APf|6N`P{n-xLEA?rOO'9HqlM	Pr1b5=)Aud%JFNW7-}2Hx[ U)fR|kor[P/P)I}3E;QL;^WnEw`<E?j_>Waw.n/ejZ40kaVF/Ks`3yY7qkg=P%+fK>9<I|2UjW76PpX6gQgV6lET'Pe^W=lD{h,FUt#kiQ	]U6`V G{a8&3-H&j]q=s LVU]X`~i6^5>Ea8j'ISf5=~hv OnTPq.*p6VSu:S&vtT:9l4{NW8L	Y6|S&&DG	;W	1ht=WjZ3WCZ7`8mmsz3R?O7u@2u.e^QR-p-kbU>x9k$3]HlTF^4R4Pm~oWmx.Sy OH@}|TKd~DA$2yZ|wLbT6UC lI-=C~Sv-V@2 V~QLWI6<+RB7	R9(B>-s^L.r%Mz2ra^_T =F|5t V#S@RO&P>BtHA8npmK%n/t6]Uh^9K6*<RUqdmC1/]A7*5!RHz`/7STV3%c6+?72W]Lbq;f&)xO:l8%Zk0X 2kLc{P|>/7*S^CC,*^_!+H0PwZ?/D~KT!kr)L[Yg.li(gfGbC$7l6!HuQ$xB.dCBZyx;BW%2@WLR`Q^d_>-6z74Z).iD#4MULOQ^q=WK6]Bx5$V}tg-o8y'BZ?3*#F+u}jTu*C$-c'Rnna.hl@.Lls3EUd~W3?V~*6Igb3|'cp,?M3wB8m]YN02bCG>C]<vcL#-g;&Q	:^R	 _f|;zy~:6*[=8 Ohv	[JLK.w7v`6]Th!@PrzyWYmt0E!O8^kg%9qYr3GO*dQ_9P8f]bxI!+^G0}}JsEQ(mpHf;I<bvn	E@)+z%3-VQaWz'%'>!;d1{&(:)~tO{/l6Bp']zB7x2B'/!m/Db+T4L&nmNUX;<~;*TEw<m`:;8Md/qWOW!MA~*ax~y}T5:z9mS5Rhr;)v/gq6r3q2v#H9;:xc&$EYU=k2;=y%	l4D::-4hVDgU@v|Ukfs$&JK|%JZvV'x#u	,?sX:4 Mcqnw*]F=!xRclC+FL/G^./14sq9wvW(=Jom;GMB(GU:rkj8%]? n:<_g0<@[oC{Y W E1dFlU	{L'q~;lXdNjxvM(Xl>%S&7Mv#N4<IZ *1qOKw:~M; Zi(IH(>y7:4=y{5BwD8a>+.C^q4'#*H*zlx$%	r~bw8#P8Z;QP{nM{X=kH=RzOmxel-0VA$1hFHWTvQ!X<8LZIH3q]J((y._qGH8gh5Q2,=WA?t~XuF}HuznaF6.THU<#.=[2#3`ZNO/D^aXMAJ%b0rdI>kC1(LpuG[K= IFV=<>Pq20[|b3e U].Fi-8/zXI#T12Gv)>T %*+}!q',Pz`aHw[KaHlPRPx/'}ViT xE`c7.06TYDFP*4P=(;TM3RG8c]X)S>+RB<w,#gVV4Uc9Mh}C_S4jgx.`6Ob_|,Go)&5OQLD=d/XE&x^,}*vZ!Ot.B	TkIuZ	y;Y&,iUR#G4@aU$HSZ3y~xSf7STmH79tRA?k)n1l)(tzJZSBIcO j]r>I@f0$x!`.|+S^rYV36HH9%nwkaH	Af'=2CUOQ<#+GXX(n5{2C&Jf3;hK%PP64D1?B0-d $E.2>J-M>C .vKV?z{PAb!skC<gCxpDUC^I8-J27zAg;W,/~4'x-MZWUg2p->'BNsZ%8h)uM	H$O*. ~@'!-	&rf;D<emMu9Z0puU]G	uvHk2H*0x	)}@O7/aA #qMB;y?^a%GjU-KAD}gicNTL+$bC;*c!X<ve)`:+g@BxGNUzcD~~+1*Hubq#	=#%!r)iT#@JR7S N?y-hVm 6FEQ!5oPr)^0Jt?KJc].%1IA#QJKfgn1.QA3QwX? 	1>U^}Yh'jS)uZJvu((R/t%5A]gPGb9HVS!B}i3BEFW3qj.5m^4w/IT%'[fOSA2q|Q	haon'|?3sp<cEc%D}]8stL4%ik;kJGld1j&Nys[	BxB'[?7Q7H|(`B_I]	.tC^iD1Kv]HWW(9HOQH,wM_cs7ClL=(5D^#b=KRWQ?q`?4Q!,+L/BH@3e?akSJUPu$ZNf@'9wN)5'o3	Vb[FV&.1W#~xc.2!D-$N* ci40S*F'6c*V|J8`b*5dd1`7:/#hB'#T<m6o-i!]-TM	&]OA7690PH*'-8UxZGGa35(A0<FA%]+~A7NEKyG%<&d/f798WVA)0;}_$i$iPwE#;/1$kRiiD~Z`La0`r[KhBa`4A$nS	:x32m's-4{8IO4#	ZE(QZ[|p}BeuBvM8E:hdZs^J=z{sBy0PQ QYyfK''K3]+&zAoi2r-Ui	#UF%^VM{0#G#=..-6ck5Rypwl	&=UvGC76^r@gE+@!NwO5[NB&QIf~HV4qcrbPGvz3sRK4.w*SSY^Y	R[y?MF%^Jyc[b<@`m*2{kNT#coJ-c. +iSM'fbOyMLI^	@J_/f59b.W[Y4`Avn?)+N/uWrG.bf6NfgGo,$c5OvS/Q&ylduVS-|F6KUvvW'EKEq_=A<ILXL]sB}A9_,=nbEfH77@U+!<?[[+K(f2M#(/g[-[3k6V[KM4:D0Em&3fP>.{iY<iD-/bS)L%E2Sm</%$L62O_c`@=Uw}2%A Au:(C:u]Nd2E)cC)jH;.G:'-'VfXJM>$Q%5ll`&EZA{Y#c.S;bW0_|t}6ci>)!U;qHF]?8R(m+*$KGy+e<,(,dtn7XeMIx3#K^(^QQN jlBb@izSQUrhO$Gq1e+{MAu1l^FA	(JI[3Y:[/JqUl24q!TKl=!tlIf`Vgc#5jzH4s X(zOpPEvGo77uf.N:MdqxB	mDQ#$AIkJ'K zcB!mCCgB7P~A*vP 2.!H'%im51,B@D+aL(KA4HbiRq{$K`!gZ=k/OK)}_fr>#	,uYX}X!SC9L/%pt AZ=3h$n.vd]Q95k,c[-B!(ZLIe,#s&VRcH?:<&0-w}	@NT SVAB	=/d`:?h59{gv XL:Rv3<~a_MtMs<q f9eCOI86 5 D%SJ|#%EQEaoO	O%BvKGu(%[F.UpX.|xET+.eY)&*`K2(@q!Fd[RF>U&4]$?ZEC/RaY_NWjgV0%~yAMF>D:y2$=&-i:4tsFV yD5Fn)bRZ(r'2,X|0zP<rO[H1J)	>+1JR4L%D35tq }C.Vp<X{PH;A/gZ?|a&Tc=U]toj. =AH&+=	2,X?OXU!<B{(9[$cU^=avR`}{2{Ib{Vo_r RG^MoYs:BLEip?H|M7&#)?82Ut|d.[L)tIsK6j.d.%G&gDc:Q*45]DSm!g^ haYZKGZF'rJq.B5JrqC_;~hQCQLS ;%6W5g^_Kb?0I1J7#x 4}zL+@UlN9kzxv*_(3E-gU$SHOYJ*!4YiS7	3WZJ7T4$2u;QkzQXLkqW/bZN	8ApY3lc7 )!P6gR(n'JfZ-n3T>MERP*0-=C-G?!aO@D]>R`pr_<S<R^!;f/c/r Mm$MI5e@E?!M@5kB^3&fI=c6A iOtApajC0@q@]A'<^o;,k#+uwo(cye&*;O9'B@:zB6)<L;&^v]@)7-;2H~iLsx-nXJ5Pn$P;7ag2Ov9UNWjQGEqST)###7b_DVOC=nypl HSP~aYsd+uTqH^jo=)IAU5p2a0l', jCI^2n-F4FoX9;J:l^dvH+]/9-__Y%_RK,6MVSd(*%d6>P{?&!Fc#J%=n.NV7R2>=)7txKf.u$7=0%#+#Q+W,0Xw<+UrboRZT/g1%2;U$+!`!Cf3k)5;VHmLRHaa?5*)nudaK!^9*BT0kw'[pn6{;tE7JBPMF1 n!,R.e=2pc|YYY#G``siI/Fs}Nr-6$G`C@y[iuci]84BB'BE6)&.+[;|UP>N0*C^p!#;Y,fA1Z:(*FaM*rec{W-K0MHY~IB%R;01,P`Qa25S+AF[!Buvl5K$Y}lxK`XZs#arqb.xPA=#L5-svy62aH?.+|:TikMZ?i?0M(#Wj/Bw&F+M?`rR*s	.0R*`dN<wSQHMA-#K`u->Rn.8#Q[yt>:$_5ySSlyRbebhPc6(gwwn[O2patHTJ:LWE[dK<b3rj6L$TjTZfR*c<P38ZGaP(	RBHN;%2@TK&-c@T(k'd]Z#E|mCi_3A=8z3*ecbEXKEiyOm 9<3%d6 C]mVbH#0bvK1owqPn/:s0)xBqDq uci,D =1AbDKD*>&3C<M?elMIGddlQ&Fz)xC=MRc_2WX%Y?v;wuO78Gi*vfM?MmKk{PGY@uc%E?-QEfP*n{F_B<Hi*.[',)_wC/t'ikY+iv`|%HZP3Kr=WM?qzuN(D^z'xh*G5#1sO/;FWpgy]TqqIpZOB$}ulJ`SC}(?Q1Ie/?e?U9Zm#PF?[LK:b0ZCRUT,ldm)B1ul?Yb|MR$~yJE:XG^NPeS]]W2+swR'PH_sQYZ@G~E[,%d[,#RR=MLGT.Q&Oea].k+?Nst~qYo6y`<3K,?_iM$U,ImEVif!V!TXN8wY(|9h=W*	xOp)F)}6%*'*A0A%4#j>IsH%Eq[Q0QA[`b2v{lbGIm:5dO3;pU.)1U~Y[Rm3fC>iviO{v7jqB%i}WZ K;j3L&NmhK%.e'[x^F[%lM.j *U3@ZO(L9)`5S;z	Bfj0	T%]!dr!fhhQ.kEE:!2ov+1:Z)d;68>r4OKfBHWwk^[z:1kY9c@rVHRS0(KU`Rn3J-YE]YHCiPoP]/=L!Xb9'4e,drBiPz}ZkiY,N<fa|W3c,@z<X_6RH;%vl`*>#$pWd6dwMgX*hp*3bGG6V:D+'7PmEb0<nQTLc6#12'00/7%A=#_~fJ(6d=S0:kJ9ah<WB+kX2$	jHReR9NeDRKO^20c{)IaM0<GJZ#[5eb:5gMv/hyp:#(IP(4H+}N-[TovP+*sA8LQ;nR)boEw(D bV	=HRM}~#q*^g]*!xBsA5T~8mP)iKP%Z5m -a(tyXOuTjd/(`Ow.2f*eja=k.jZWFsiXgJSQ|*i=f^ SZ1+cKU3kGK'yx@YR]gi>Bh-a-Hzr=|3|aUN0Y;QI?p]USFdpfG}S*	PwYiN,_k/Ew>?w0Vc9}:FC`8xkKo]0-CT@+ 8H	~^V2}:jEx9h]]p?B%&kO3q7%Y({c9gT*[U :CCzmL&e/|%H`.!(r>J)PYQ7Q@K|~aUxq7M{~08@A$M^g&2DB	&0#.)DP/T	+rP!~R!(c;7`I/Vntic5FjT`57<fT%6[ DdO3Gc[&h{5`AmOr(;/|Hi8?<dpp_zs.A3Jj 1E3!^<	};@.zac_XYf.P65;U7uP<_%P%br!]T~wh=2Mu/,[uD# enjB.sQ[aPrF 11|YR*1=]J0~^HKxs.iYe	ar&Mzhb,V0t6iql{W0DvgvuA'9csDJ4<@ai _M@W*g9E81NLR8j<40`rC,V0%zdB	_;0Bb;deX'#AG.=A4U2+xGdf[>V4z|Uw5 >(H_}AY}#&uPeflS:)8.rQ!;9`tRGoOui*F#yZKD$eRvB4'wGA+=~F'iG>821}C=Lot3Iv-?aFY	@Ck=L&=a8Y.D}WUCh>S4/gdveOdaZ'qD(K,c'GAtY'sE)9qJfouz4}Enm10=1@_8%jodaCa|X$-5}89*)|7[+~5P%~7m}!Eg,y40zBHTVrzN=Q'MU~+_Vl0	2>KovDWDHH*6yq[N]5,*S[_Xy/Q~Ry_*iuf:CMdM):8M0s52z?=.T*diiQ*~h%[4,Kq&=):0FWoj7&C*:n15;%MC,_h0pCeX*.ePjO]{?mI.SL(TO`V&04V>CM?g%y&JV8F	HElEBIdW[v487TO	THcn4!*K*Wz:`;MHo+jE5|P_'pm!aBW4=inIohDb+aN'aJ:s&spH=?QM/bN[)=)rtM?]XPkWLQC|g%C6SZ54Syb[6v'<	/1C&o51D}~,*VCcflKU^%=`8DJ[.x{3	9j,Qa[KS66H#.{6i.oTH8kA#[|9-j<VVNH$*IZCz(I}|B]dUc/)}2n&2;>TEc:w5YoA_0iH]a,ELyXO_pFg.fFi&([/h&>&)Nmh+%OmEP,R7[>Y,kR^<{$5*nuI.RC'O`=1[>v_Tg#'=a	U=A:y//EYEEhmhU6FLdGS%nHkBBOaBWkF7xnvcDWDyWP;aB.4<;%SlUXHq	?9#rAzir~Q1_0h<2!{6gK%	yf&-{aDk	A%T!C/IR[Vktd4F7E r	1B=*iSIzZ~#=`8{aE)=-atI[cWTIf39O<Z8]Mr|x84&j:	ip_6k7C'U[6n;KGO.1	<``pBQZ:oe+ ersM?l8&ba8D74jbRcr2c2wcYogp	C3Y4.XJtj&|3Qsz0UkT5>mY5$f[u[3HW(JKp.Y4E]ky)d*=.R8RSq*.wR4oR&12w00Sae:!Kx=5'G7#,9ad,SB{6WR~jkAi<J7i#6R'+&D+	;*xi>Bp%58C?x5Hn'*0-EsIJF:i_:m8l#QR$)'H[jmC/C1EkL&SCuSR`p,:ze'`+`#bb0X-W[h`IU*'FFu7#z'^E-v@`LZP:D+(_<BK-]S99C-Y2_;bx^L{:>YHsJn%UDWKE9n4SHx%A<lVy[XBysJ1/NWU7-))60rb[ww.V0FBbZ^_/DK{CjSN?1AQ^0zJOC}2u|UcExNs9%^WbhGk8jOu--X&|!hNLtaT1r)q?#6Y aFD^9f:{y%#?lTLK:k'Iw*kB>7#Ct)` 6Z}!]iNMZC7LC{3T/>b Z#rUZJk2.OW>fRm%'Fes;H%.9fE4OjP6v@;ME_-A8S,>k`XAmDaIJkkM|{:_?~m !V@l6 CD>	bLh_xq_$@p6Q9^l[G6~Y {vV^(r$9J^wXRT<Z)R'F;T9d`.?P%I_6y8Y:2ZY2DR6EBfCY|Vptx1CpJf;|N:i@fU%<b{%VZUKR nX``LU;;p3E}jXD&V *+y,Ji+GVP'~nzZ(9geq)R`ZaT{K@?0nR=|_-xx,&A73G$|G>pEoEaO}3rLC.qwuTlCcJO{srH;73:Wc7SGhW1[H`-YHFeJ}N>[~[7}:qEw.TFEPLfSU]O3 V$sN-HUJ1.tgP^=;X3>uC73 0AGA0+aWmKQH^d#A|Qq0`W^^lM6!)x0U|M~eBS8GM9T<nr1-QG(}FDl4YcIm@|vp6#FRZN|#;G.t%!_M-A>+?um5>Xxh/6*N%,dE7b49sU[sKc?<>RE!OQmuL}79c!Oqe<@EutVq[)1T0#[*dV[zSsLHrs2J`	B5?9Wg~_(?:7.9q<PLbW~,}5I)E	=N~/'5=ARy:8N{u7&}.ieyx$'J.481|]&I.%B %)R##&7'r,pB{IY0xN+ ^IROp1mnl<^TL:7Ubs6IhS_5$fH;RjO37F*;[fN$Z)-7V3'5 rit	t}ZdUMwz11yA%-{*89vZK.[G!mNo?7SDN&9X ZUSZ8-hQ~2[9K7~U8)Q;m%0.I(G$ZJDjm;6esb;o1_ NKQ'%=M6Hn$a56JPD`XiV7wKK6.]bxN^'ubsi^1Np,?	dSOc]%7>Y_.f?Penbhg^]@Vg7	J*2=F_%FH%NaO2^,@Wt^l(C^9HDU#rFw>jlG;YT7(([0#PrLVN	JeG_RAWYL9[ucbMKjS*k`_t+T;6Nuh$H)Xf2<:o~4_B+M{!6q7{4;T3$LgMW^AbC}j(Q9 Y3V_RZn`ac6!:B K7^C6p$C>)(A-V>~}U)l7za3WfqKUz45#DxSomUL2-/jJ>?,^`&;ZO=y5+02h[#s-wI!eA1,pFB_[~F/=B9fb:LP)5'L&+l$un@!-^Wk_0t1f=l&AEnG*bn]_8P3R820?rv-'EXDaKcmXB^-T|9	gnqDA5&	a324Df}V'dFi7lRFd3MX<c!M`Wz@bn5=;vaqYNB^n_:,-^-Sa|)8g/D29diKWG#~<4M16Hba|mmU#&3mn9,k/GXKcXz8qF:]zJyS`N/q5yu,z %gtH%Zy=3`+jdWj=/*G 9Z'#Ww}!DV*tM(5rY_W<vT-{7G/&@.ez8iO-iE5kodtsPONtYBbHrto1rH,GV}c%:iH_5M9RG@C[o+5%6a4MlB<%D(E	v+cnLq`<]PmRY/A~S'[jX]r+$qCV(P.6d/T0TT/zq+U?>fxa$br'aL(npP>m`q=T8lF<[Sy-S[5XA	g1lKr+VF!KA8cG@qxtt)4B6w.QXb8tx:=gFLP4.HXJWM?YU>V(H=&$cAyWPH	akdnXX/_4NI8C6a`nYJv~)E:)=I>7'E-}kVHk_{2rEd7*3RIZx7BGD:q<f* d&]))?<+)>:.nyA=CBuL{gNmJgNW?gjg&f3O^&Qh`z,|@h2ii._B`,-I*M}2wDe`&_dO1a_R9~^]}*aR]YrGdO(lD5d'0r!!um@})u#<3rTJ}*i[#k B	IUh<UWJ(+^}O	c^?I'hk(G)9v4P}[Me#BOt+SsZ&3,)={y%Z>`h{x_j1	aj_ckF0I0g.ORD0_V[Y.a~N=N]~2v[f| ]ca7OTa:9,j_~1*00as}<0k#5@	vT%Eq~vo4!AUK)>]DaS@yA@$8TWTsc+H	u`2LnaY}Jn4AHpVH4G5M%Q[e+0wxQ38b`;kH.sta0H2h]Iy8w1%~O$bA30xa?,zT=4$?iFhA?N5a]p4n2&{/}JNjKp>!4,m!>DZFw@XS-*XFJ!C?<BIVZV=uZ5[f_1RihGFW<[_70}C/w*dCH=>ya5fBx<)=B:8MLOqU299a:!6~OK#D%B yT	N.W:xOetA>S7/d Ou:C!X=L]^in-#!)uo=Zobc	#))xMaR;%Z.*`v)DzERc)G$+-V:J96c,&[~L`YoZ{BucPonrXMl*'iv9E,((3chtYi8'_;sFd&&RXs5y-3jp~:T<w&hI1U12TcnF2r3sR6:8eEmEXTCi:xYQ3crPxhGBI;fjw0N[	S.;}Muo<T9$?2WNV@6NRap_KHc/Z5k%eC:0+Q6*Cc)hC30?-d#%,	_L*&gn<C3&H]P@0EEA>)~V^R{3Y{SbUV6-s|$_,6&M whA]jx}T#hv:gab$ft,4?;'q$@~A=!<GWN4b#(Z$U7py-X/Ok$(IzR?>>dF,A6Bp}kg5N]'&A#34xSCvcaW%E,Z2y!r' OoBGaUKm2[tg h,EVKGgE:VeKl-Tw;ZF-99M54H7q34UKX~obFA>JSy<2Bx6#Ki3I>y)wh:Gi)ZNT$C	qw!`>F#JDVGN?x2aUPB)l'iHq6EA,Hy-v9M#&BO$EhNzq#v@bM=$JjwiI`A;H~I6!B'{C))Ap4uH@224Sf.82@^,rFr Jew )Rt'<V/V(4em)Kmn>:OxzPKg>NL]#C<1S#b24Moa&b0T!R22!=7#_79-j&;kIK]ITg>|(R)ZS?PsZW	cgqpdPwKGT$5^`'zqNktWJd1	LCXm8br9$Jnc$91K075<m#nh:v(@EGth!Vt[W}]l]4.XXMMDhI#0_K;:4vw>rpm>}PwW(PCF_Ei1ISQ{}_O!=Cu,i[5'&u2cK0W?I(.##<Zy[]3`OJ]gL]nWbF9LHvKlFdzXCl%i7mTWuorXY0*(f)_H8+Tc:'I(N0x9P3aDKt	d]1ZH1z03L37fJ4S~Obt$w SL*OL6C<|$P%oL5:.p.<x MVs%)I[sT2NZ1h/h<NaNXj=,Q!_Z'FK:oKe-v'22q%*=~^3XgSo5g!Nh:@S1&OI1%V2,2Al&y Kep)b=PjbFb[7#	llg:RgiU)SB4-UM?2U[#A7oa@vcTEEj2#xUB>:&zE7M<2x@S+UyrV$X5rG<?*Mf` 7>B]WBTN^&cLn1^KQ%(rPy<@0Yr(gOKMaNwlAMsm*aGk5bZ>f:kbsuWQ]7D'^A{. 4P][fbg43$X$WuccO1Uf(wumR(|2woKe?VjZ%^-lMU'}E`LMf avR{Fz/`o6GCn2&m_k@u*{d|Fj5U5!	I35D8> :B	FVV#mlIv,_p0ZW;9'j0QqZ!j6=?kG3Vp)qYo`8|'y	3&!'D<h'-314voRFk(I[ND03.=nP[VS-=>a	P]^m	F;jN0yrFf]kY$u_@=Y;0IIRhH$nM*.IJ')>cS]rD.iaeW^SB=ArdAD2XpKWr3sLaB'<aK{//Y+x8=oIrL.T_P q0&4KY$]<aB&V8ORQszWCxrlN=|t?8lG==.jIu|:9U4[-Q/C^?<%KDS.{Z$r$^:+UMgDLb^UX~BNqJ#C 0eW%NPUQM+&J}W{yUgHW!w-wHL9P[Gi<dHVl?@ERdTMR=[cL_<zxt.W%9wHq6/}=F#BM6LuByu><8*oI^WL_)eX?|:B}Dhzx5tTZY_!*`$	1c7e0KQlY#5B' XwZDx7}.[=98X;ydKRY2,=wZe<<5xY	1#4+2[d4WNA8EH]t_ar{s&-vC^-iMb;}NQ2FzH9]vWsTV,)Z!MC#9E$j02zb oo4BHd*kAi63Qq	9BJ6=,[az}Mq K[Dx:v~B>G~N`6p)!eadTa7!r4|Kb=A}&$O;(wEp_PifwI~P7>/46XCQrR$y]Fa{g*D{Gy3*J2?I5X[,F]+Se;0I$aR'?Ul#NSNq<8x6M2-=@	eAL[=dj=oPn1+H!ilo4Emet.70=(<UT7]P}s.-DM+C^I{|+_aq0]}YZ1g<SB|F ^^a'I6DKT?y?dxwSBkxUT+r-(~{$mdxW]XW*Q6	OUlL!zaC30-oH<%6CF!A@XSi{C?[&<FFNmQs]~edA v8ra=0y+4?@>#s;s@>-L,z*Ty? ,UPFs%5[3G]9/M/k'e~*&gs&+l0aAp=$PZWP6	APvoZ.Y	pkML84M-44d~l*nRWhgq~	N&,BLRteG)|-O23^5O}vB;cB<}m?-WwANXBBKe-NGca6:l?*H4Sn8YK=J'[c1]P56ag`RxGn0W<vTmXY`c/};9m<}JA9ZN0o}Wf;^nL]@4	}o<C.Hkw1=<`bh2	^oP.PYfTc~:j.Z69&_FG?$LK=?+ %MXnCv`:*42t*2TT9@1:?[sO]K]?)~Iwj%C:zC92x%#0jHqN>'=$hq~+]BSY|j#OnTUB~!.Vx<&eH;	WC]mmP1L+Kynh/:RsVr&5C2Q#+v([.~nC'M'9Uipmgi7*O149xkIJF8R5Z_2pRjt/	HH,<FYvR|KDI6HG,X][GgSzH^WQya1JQ8I.bb p(z`h3,dn~ub#w+e H:852,;:B_1.u{:PzC3J;.mPSOOF/6IO~CU8X ]^B8(%^O5]9-`sorP. _aH,DS4+Nux5|~+E)~mUU_pr#iEK*Ki;$B4$,*Zp@h(oX.iI4/Md9PTHT(;[6G==y*tIDW<es7W-7O-6aafmmDYV5G)	q^)D)s:jYuS)&*:^ymXKn9}-gmk:IF=	>>^^5aA~3q`wPFt])O_Y)a/S =z2)3a<:t.L~MO}KzYw^>>hHnpVu?kE{&nG2=f2(Otqtx%kNDyO@1t,GitmxFQkMFk^C;1}6}S)5x1fBM3YmHHu(.Sa$1CcL1 (XB=B|3,cCpZ^jM`h~b'er`w!)Q7P4W2eHoDQ5Q^.cY5DIT>Vy]<{{s>x?X-Sbq96~TCntbii8Y&R~u*.k6?.E~'nnPf<^:L]SsGaCD'}m7j#)HJgl^EGV;x-@]6&SZ3}a#?KYfA'}To*J|{{VPFmW9RHEg`4~y?{)Y8~ RJD=:'HD5DR yAV.*i;(LK?ZS;/soP	WWkh.PkCtz4.5e1ww_qYm9*#>OW*>Ag	1||&2-^Sm$j_ois~N1*!B;TB(Q1o)C.JI?91VSCyF[A	!X '&/3r2jC(rs-2j5cK(-`Tc+a*Dy[1[DF!YA.LrM1;8uHG@q8s&b:)x#/FV8 C5 @.5v@joH8N(q5OvB)bt1Ex/Fa]l-wtom't86^j(ZkTxr}?yAoKS<rFg-'V`t0Z7;;uZ%[u*RN?Ipu%w-ld]eMB>cNm.k(V2>}1^qU8IP,]}^[d:(-346M+FtZs2% *tv`78Q	-8d95!otWlU`0O.-+~>ECaAtK g9Hx3Ie>`0SC^m(|V$w2i^lk.$NFwg	q+:]A[XL|:)T3aac^}K%].Yv,:91O9VP(<*2UKo1@Aj!1uw9	qMj%[s#P#0H/*+OYUUHF2[~ VjLBv%m))yqM]%Ey5BQbT10/{sJhKl1uy=<lZH?a6'I?vLVi),Z>lE7QdM>b2aD^TTRN#2#6PfX>tloFG:Vj_K7,VV*{irVVmYdL5.lO-WWM7A_A5Vj*84,p_X`H?aVV0~Cg@XWSg_!S*U1:B28shI3vgU#&a1|9EHt*/iU<&0>2H|AEP x%Y,374V_eJ+RH.)lOmy:*;K+! v;a'x22DDd;ClXWQ>&(iD+KSYMLp^:rT07u0anfI#=_^cDdp& Y'=izD!$(d+A Fs%v?	fq#:ZS{U/pfo3l@kY:|.uB	AlHHb<*,5Os<VIXz*Oojy0j&a0	`*lr(B&U}~U&0&_>CeK 79^DL<<|vd/{*zDGZt~0{P3O*mFV6b0t,$4T{80ly%2w`N|a/71DfV{AJfyN8QY6)t:_3ovP(rD=7jA1qNk5Bb+kQ]S*Z)~Ja!Jz/wY3NBCusf	9<TC(}?-7]~VhW.!xbZjA&0GA:0<wj]G;?#z)`a/`O3ZMqb=w^#kkK*x YC Gk`8kKj 0g ,Sw=Zk3?{<h4mGUH2Ug#I@4}c'-c1=/Vd$Sy.N}ThvK-3k9#ez/#$&%F55'$y%J-0[dd@;B,~eY[v9yySR'[zOY15+w)d9_*'TeeXPN/EI`*!4jkLZ;2;qU/XIk4!1^sdS)tBv #c]'jDDll.B3=SdY|3g{AR$9^>Wze##4]p7[v>Jx`i)+3^DuQBXzPN%I/}:H}wHImMw-k5x!7OLs&-/,VUD5]E,%`MVn)2(>M[ +$eLhquXa3(fv7P'%,'$-CZQ)`I;wYqi4{NAxer[VVB&fPz94G|IUqs	;&.b{TyO]J6BW`>VoF|e5W:w1K({o)hp8dYWZ?^ pafEI:3o5<N84{D&OgUQ-gIzu[Wn?`K40+L>PZADoBn@@kPvCPF9kp,/<dRLL*IZ[-m^b<DCZW:nLSBO`qd^)?%+vxj|`=;]V54Fs,eK-]@m?_]GWhE;d_]NHZ&=1LrCD}<f53!O(0}sl*-?Et:4hJ[G~fF ary}'L*^[iS0dj:<Ph`KO}[S0Bjm3L^_>uPKU`$3Bq}dE[nb>?4I3^-i1	_c~;dYlf|?s'+vYAwX_6T!nuQEo[&ZWzQJe2	;H&w0LH	]luSbZPNtx1J&J9&4(CtM+0w%9c<2y;6$>vk8U< ~tFTqQ|aBL^	T_J{cckUc>PY	z-Q`h0Bm_X/V?$Zk1pj#1'm42Qg@^HEd7/Jt Z|YcB9{&`'>>1ktyVnv*	V*	^?6Bs~]@aS/-OYO&5Al1ww3Gjq3A7K_{#(!1		X<*2./	2'sQ#{IEX	_G)ko]#;%}(]5]X7	^L;r9B-b5@rvGQ` :q+J#VkUL<[HXvGhi3g9e_/2A`%sq0x5-5-7`niKa_3PKlz'(Zz`4(&6FKSY!9JB^oiEk=!'@#32^G/gK|A9tF@K-L>q9DUS=(%b'kdBMS|@f{b66@T6s)C$:O5YN-4.<!r=W+GZ YHM	K?S@}(wR-*A&X;8kV'AQ:*xTFRF7Afv?>+i+r_2Z5Rr4,CyJ|bq[/QEyRd!Wy3Vl]6?'?V!}03p0:/VrSMLVt!f_9Nv9z7zI6GM4%Rr(y>D97|O8!u3%*1K@G[uJ^SM$Q#3Fn0Q2eOjuRXhXe!>d);HZO q.yN, enV0?8ya{,G=y,2ey:f(J=w2lc]KQT3`aU] ahT88K;?.v8@:LpEbV;;%XrLpoh5Q6Fil^ LCK]'@Xc2ayFEzw0JxU3x/$X9q+|?TuoH,/CoK0C&U>/Qj|kB:TFxx	YFioF1(*3,;MO<Xj&z!81Ib_<$#5CgU&QRQ*`bUQ+t9PuC$-:D&v{[f=dJIK_(_cIKwJ1m:68$LxfgyXT1e@N,I]u`XQUOf53-}=az+?`7j}< ZB8OzpEr #$>~*gv	w Feg^SCh1z)MgC4ZZxfGC)mG6vLY2b#[r2$B-]t	zvZ]D<[ot)aUb!$aAmpj*R<u2I$?#XZ1WG+9@iVA6<!IOka^h$?F?	@;2 2CEHGc2V@VxRS0acM.mBzq)~$`JA?pf5_^:EIuT$Vrf:,o(X~b-b,]%jL,$H'O(@tnX9^KZw;wk8^A!3bADH%@x-REYlDxhK9<UnUJ:Mjo .{0#lZU{-eU65D.T[;vXbKDDTQ,=u`trZ~Z[0 LFCRHh0 B%]NsVQ7>He	8iy3v5uyH;PW!Hc867ge&ifHQOpx}XavggD_eW>o-_='Oj?2H2OM:IkwQW?mD@;8__W:'e1r#BMWrk+3H4vb/Z[]aZu@E_8IT@z>/^7@z )ju~S>BU`(dl~A9N1HP7e}!FRK$^li@y'PO`J!to%RC`fA?:Be=5-(NZ3N)1l6YdTU~:9p;&aQz*s`W]pxB;V2.#2DZ^El9	Y:.,[QV}o<>?4D2'Lp-RI$422Sbok<ZX	<>D_9JEI]F4%HH2SO:f_0x~8~.ICS|eOXyG1^x?tRqMd,F+Q$301u87S:;=QBPc7V/.?5YopiF)#PccUNlmdAM,}4QLLhkrtX^p/`8@	c~[yY@$ )9#:kY1BU2|242))tqQ<?4M6mb()0~ }J^]rs(:	f8[eUTXP.Ix8T= aC1Nh8FOsHj7AuMK1Dcd2h|/7E=FxCp2rXxrAS:Z$(0	i^})Rs-y `RF,;,t3C4oWW_9#.%/rC&3J>M$}YJ8O/hNV=MLz~5We5<k1B#1<-5SvUmYV]h8r2au1Itim|_	7w>T#KL6Z#	?1@_J6,	fijy#TAVEGi;>p0u3?~?v{z!=+}nhN[|1sMI<p_Vvc26>*/H|yLKMJPdiML	r2L-9$GR<,1WwT7$4Ny!EKCx|sX K1<5)LyUC(!eP.!zMKkL,l[pZN6ImmZNv!T%}Hq8Ud/sj!*f{M.!&Q.C'u 8AfoY`	G[$^JG=V}nhrhAc>T{;tc(b	60e}BwyTa:Gs]#?uP3.]m(~}%:4Y)Loz1+U'E%Wk$C,GDsD@P*6F8GDMDRSc[?`Rpf6^Bx)O<!>acd6?-sqdh_=2FV^2Sc[/<M p1`]TG?O~5'd<>yIGjK-~/Q:m@!dpGs2#m049}z',L}3j-V%aHMs&>&v0 U >EM.0fu:]5OUnu5Ll?;4`[_I;jsDbwJ`FEA y	_)F/`gJT;C.(L^v'b,=D3o0]sFT0 |<LBmDu}.XS1!,rmIR*Dn!Hq2zN;d?^DTlH@6+4ZY6)3Yl[2c^y[B=PeR'AJHkHx#Mrc6Rr5 wxA#)&@NX>?`v_z6a%;b(J+*D7})^J'8${8&ec`BK)],,202[d`3o.y8a^*hLQ C$l7-QU8Od4]NU4Q}cmQe++xW2jv+T55q$Ve@ /BCbHf[H7~Kmb>/P/Us+M8p'.J6_({19m:]X32mqp10JH&jtD tDC[Q!bxwbG-SEr_wz}0FnEzd_=&C`[ULD/NcB!Y1Y:TFS%[=A %PlLMTDa[_cY$a.$XrM&aT9L.^Z%c`xV=E8CpvjbAg.eH%:nNwBv</.&be6C5^EA]OF}=)cz_	$y?KT<hY$gt RUyGB+t,;26-peh7:bZ6n)vDmh6Jb5GrqYEc^I7aEy+	 t,*)o.z%s}	OK>ePE/]5@#n/|!D/ K#uNGr]l%`4)Va#1LKCkf2pB,:VA$P_-!EBa,RN#2P+n:K8[p''khS)`Rv(H9oNqLf&M;3r.#ZsJGUF&V)d40isA)d1`I7}3!#FgUncq8#cR3}nbY[q9CO)F[/L^[ST53x5Ty/ehW 1%	=`*@'~8j|&U7'KS3YQYN)doBysDcM44s}l@	qT;	AURj`%t+@rZ+OM<SSe7h~IhRLLB6Ub/2^Di#Es!N	n++ID_T_2TwXk$P-Xa$_<j9;KD _>?2WF54{'%]3IOf/H(fW Vb<j^Z]_%k0O;7#AzPf~(I 1c6psTPcEA(tC	x6q6/4e<2XUn>`s)	d<2a]~03 s|NK_,}M]^f.#W(^yzsa=<&2#j:E'[N*R>TU3*jZ.!ua4eb/etKc~W&4uX(B(:9~i&:[H	K^?~~S+/t!,`D6Hh3TPpT#58B6>JZkn3X,_*1R``eShXiF E<.ODD0#HE`;oW'`>:!Q@xQDC@CB%uVY6)6g}R_#~[nbYRf!B#COy_ >yA|~aY}V[s.Ak!Lf=%*garHw`gB8po!d@Wjy'Z)N&mi#<9o`XTQ62)S$,;5^^)JS>6|.uVqY`Mfa,}|t;L6{riQw`j98cCguG.p#`}6@?LVEEqW$;-r58|qle]}BWw,LP9&PR^9+1J?&}bJ]WkpD(3ZWp_:21J7=*,4{	ztEI,<U{9/aa=,OB&9[7PLUEK*;Cp,g>CK,;I?}L1u_B[t6Q[~qR62wjRBL($+5bY wo~{ /+8hk+8qeN	;Qp0Mj([}0L(C[Za4185<O64S^mOy3bk:,ge[!+c[uJ_a#x)87>RC$`S/to#U2&[Xqzl	br@N(@U-hgW.@ 94NlvLEpp%z@>>,jKa?m{^aSC<,6(O^Cx190KZ%Ab91fF:JV!(i,^^4Aw!CjO Q8@hQ~=,6:,Uvyr'Pu6/V./}zK	yH@PLdM6{OB9$k;<k.5$	{NlKp7)% E9t>Di>OjC9e}CQs2mJm>I.h}'?De2KM`[32di$2.L@:.2GD	gm^&+YLF2p2wPl,)a`Cc>@%4K&82FO@~ByMA@2b+@!QZafY$BSt@UsV#|E=hOH2d#@nsAjh^HK>:vUg pUi6DnlbHs,;T,HT(	q__YNFn: =$pxESae&J+/P; [#7?mwD~e!1'=E&hs dIS'Dh8Ys3?%8gJ[t;aZx^HM1P6pYiT^3?^LyR :K8{3933J9jX*H#_I(*3Dt6,F=A8T,!M[Fa[DN~%T=S?;v=$}dx cwx$J^+O]n&&i'C1^CF=2;68NqExY+PJYkiHZy8(>5~e6:r:<,{tnq?,CAK+Q%)vcHaOHJ.;5meq2P|6i(KnGU7+ VPJ@4']sb4bO*c,.pXq3e3{ +N;h/MtBQ3ryE,8GLc)JtM:d;O:dyU.RxrPZP]@iu`<p;%K[exWLd@]:ycu15U1^Y,}lx8[y^T%i(o/ilNMd@c@iIxBDNNFg1U4,F	Ns(o'5C7dNIB#m5RLS(&>wxHP+;SI+;$_I`kF2@u.T$%.kbP/e jbE%9$|XD@Mc9HxanE00~36jm;23>X:Lr*#2<@Zt^%CG'*<k_Y3AL/e%JO)CP|@4#`I+HD=@f,X];S1A$+HOwz]P<~53w %cnMgG14bw9W-.%~ft,w	JbplE>gr.7><a7H[	3JfK-o7D.>,5qeC5#y54P*EO1KH6qs3ZNuc.:.TH(*3$T;$qYeA}uS;P$Zuc!A,Is}!+n]#=M9T1=!O^w}p77wTG3tF&wip]HMO&]H.X$A)6z_EzZU^cD*F,=SS[QyQ{l;zn+o$:_T-XpKVc+P	{	`: c%0/qaw~]j@3D.|%|9Y2!Sg/TO*ue9*HfC	qEAZI 3s#j7O}|nN	F9BdGT}vWUx$bdFa_+	F*M%9>w2Yne}HD+168i%r`Gqe	t%FlrR4Iv@V/H|JM`v*#^sF~.2@=T	hNIall,BH3fj$JE`~0o<;P>7|83]`@YeSR68B@W[%O$+K#v)4x('c8{Q0s#x+$Npos_aFQd	=*-wC*k^ri7.sz1330CCu@l(8&tv97:7n6qv!!c``EuSX) FCM:{*2t]uEAl+@&ObpRI,P0S'3$$rjX)4fuMe90IU8-l(DAH6!?YEHQ%iMsMIZqD~UZ)A#CN?Zy__R/-n~>.Dm,__Z9LpMapy`^Rm%WWY!GI>0=RrcBfV+&e.jS@UK5_GU >7:bfvVd5B?vG>geDOnVY!>'GL^@35V}g2#'<4w(:M_I'T%cODS<{!KAOO8TBm0sIp^y/wIL$ON'pKCjT!>&nmZ9AB:*K}C{[0)iYYptSpG>n_!vU$R@Y-$}Lk{A8E%0wS5e|+sTvb)Tmu$|G>WJm'xBW-YWi,aX~cL]8O0(e` s5b`D5a:Y~P_	T2|aU$.^+Z0K2a4+?BOY<%v|]P<eUBxx^TPt5R6HTU,0WS#ICmceJ]EZYK$BudMa/`q$$?>lQo1dN^DkC5MpVeN@NtznhK4ZFP)eJ.* !e`D)jM	JmF3zATMnT6@^'?RTsF5jVb/}qy%3O]/zn$?eZuo}4rUwuD`|(PHJvZngw:^$pb'6r|rz/RhF^6Z4]2o`|A0;a_c/_?<]0*`7$Xl^(+t.SH#'z'MQ6`;#YqJ@7N1,-KUg&pM^K0o)6{1{xI2/k/Yd%|7W5M@xT'3N3I|)x;ecjkQ-O%%5!}%*vSh8	3,2r8Fb4=_o|(j_,Th 9	1@PH X;/S(Z% 7S*6T+,+#OsMf0qV.<#jj:mC,UKTEMWIbS+qC}	X8g=DW_%P|M)(wAg#E+4nE$k#s1fn|$f?pc&{P''(c;eD>T>'3rX]b3%MG5@>X}iR%h_M*7gP,An:nb1@_QGBKyl!FS!c>swe3/#rf~5mZi|A'-TFP	URS4Qt.3U^d:tQ ER_/r&__rBEhbF^(DmOkjJY@>>#lKMEQzb?NSt0#O@hE/dN~_LPG8Azb*}<4-}c,?3`jeLlgqPXfEP'`#rd}r.&OZ_Opyo0f/*cGy	. *7Pob2zxJkcu0K>lm_m2S Cx>]]D|IeNprT1T1I9o	VUE;1BhCCMG.q!nRrSK(nl|FQ]^>XI.4?U>A+r[Dk$R$~8-W	_6cY#8(Kw'rbb{5,_^bR5]0='}o^P%RA' |X_|?n</X'~DX%4XZadlWwTF>`;RbF2eb.-1f2#B(v$.Yy)op'QXHJ|!17MACrLw,|6bOv[I?2/L|(d3465]0uu5C$qlH]H2l07]vK+sHGU;ChKJ#Rb.+)[<{G{+p%N[U5A#Exfctc&N|/5FgU~ggd?e92g*UE'FPpaiO) lQFx6709-~pB<hI`Zi^4b~j!^-D1K'hFGr;uqa jGF.@9l)~Jk$EW51%d;ZhJNoN%TI0Gg4;;a*C:MD29RMNg%X-1JFPOao0aSS+F@FxNHAk0n>RmF=_),2OQSbu#JH9oCFwd&F=VF:KY<(C<e[<Jld$ QiHX;fBY+8hRvEBIx]>DM	`&dF[_wQ[j&Mf,mWCWF:I.ObxB+-P)'03~XVT2=2iPqb-%~k8[Sp~!HWA6oS*3O L=.z!N7n1z:	4,de*F5mZ}mjjjmLcw1Bh2YLL2N'?yO);P%T[&0^u|;-,qpc$2i)Sr(]=r_+~[_pSXxx(IY8zJL01Br/[45<}8Z,s+&L^Rj@KjA+T-MsSn@U53?Wi[`Gx|pX}zcla'>TA :mX274F1P?3Z)zs4Tx-qqvRn-~[s<P3n9A5--``e%'B:0=rHi(a(20cs~_!SRJA%FY7s9]]i0FgsOb]Ww3om4N+}<aZdPhf}[%+WkJS@xUFcDf{)~,8.}*(TCfROg}Nd 3<~><|{&nVAA=t#S[-Ji35HKGw;j]|JAe^:IX`9=C:jiYQ$?H+UU%BHktvZ	r5EGe/8B|Mp=hp![]`SBO*skFPo_dY.p!uGh,!EcL/@>I7RFpOe-pn/VQ94%R,d=7!//syz3{*	U'b8^<!=VE47U1<3XD@5=_J|CY_Y7?^]OX-fv^L$D $tQrO4lnx/7eik}2[A4U#YU~dEqR^;L&[5E#D8`BVwC.x;U9nf$@))[Z]o}]E!IiD`^r)dVV4UD,@.F1s%,3q	w30?qh9U6K:.(aMkY-JZrCGRf-U+^EYublXMV`I}o6M%Lhpb?Q:r+jO/BVTFTs?YDI2XD4-C/?ysN-e}3*.,u$EO(2&0dpn[UsxxM_XKny9)W49/aMI4z_D)-Si5h$j((Ev[MKizk2ewA1gj2o{k[+pE_t-gDa3>Boms8I,V!Je$Zg7]UX=3q^p  #Z/),Orf#1si,a~WEww+n<.UUgQ@B42WH._]m8BBONX-z=!xaJhQ;1?#eW_sf>59kB5vffz^o%M0zmDgyACH+Vn#jo( :SpJ0g;oR6Da}U	S%<RZ{U}Ol!VfE|3QR	H2<$o|853[,8xGoe~^A,ZBGh:-B( UNcy>FSNW+.Kzda/9CBZ`Nh6,6=%Sidh`o?3w7Lb@OW*41V	s5*jFK9R	E.-1GaoFR6<:^-u^?/8JQtG/pHBbaRk{^9iS,[-L8	`/N LhnWH%8,`UQusGG,aii,ogdlP?Anah<PAll>j&0@O_KQ8gdq+VwkYzdap]pn3%QJHP8yca99e ]/<<[P#MRa),$<}E'g.M00S,BZJ*dNo@'zOdi-VtSL q?.kb@r`R@x9}$Ya{SVVb71$K'U(XtLY)09(ES/#cn!c7]9DcGxjR#5.FC}20Lt*hB8E[0hjDPi(W+of8`ssg1)5rg(^)_g&0Q4u$,pP,2?7`v7q38PtH+,VQX/i*`^(m_TpKY?=,D#4UNnH]W@&c$Xi3Fb-36|7.gXd5`IPc2'hSr[R$ehCMKfteVhjU	?1;SO]gL}9S:JH#Vj6&]q/xU9Z]2DW(W{B	_5OC#`7[AqQNN],|DU:_08F#02.HEl<X[yQjr$&?L[euq.[_^ebhx6)9+%dRll@w~fC4x]g3*D/f7@*L/W?!aW))ub`*'. YGSV#5JiBVAS(lT<F0aLY[')[iIVtCds/M0RK<1)KJH`[eS9&'Pa	*@$;~#7+H~WR?	sn3nI#.CF.<>o>=`j *_Q@OMyl{`?$+p#)yPt;y2!P_l+J9kc8ZFo-Kbyf=}cvm0[N^]Y@`77gTtgHSr>M&_Do-h5^FJ2Ma$A81D0M2eUB%O`W,_XlA(NVnvU?r'|&#GpvJ6`+89Nn3K%mQuh.,@Po>jL$l7:e=7/]C!5D,C>%m;zI}MM`OQ`D@skoc!-n3Y):%G)yN4v&ZJS{f#u6ymD7e3$V F5_USj+k7&mCwQuIZ>*>;yPIM0G.$HgTajuK5gb}K5+:Ce=fB9WHSVVBp.a5Cf@3Pc,8SZ,>0@Qk.JNb(W~!I	8j^X1~$j&Kt21q]mH/9C)nFU8Urz],eRboHC,?/6w(B1/}+UOM`D_<7PyhnCEt>?qY>.G@2Ua	vEw9gxYcI/rEen@1'A*nD[j0OT'[dp,}v+-7bx WN%PA[Ujr<q6Snu;(1x)`U0nZ8wfL&mZx] =&p`ZlZBZGl}+J~}cF[kY(O<s -od|G:x>5qRFjmsPLsISQIIDmjkZwP*zEaXdzl<	YV2EZK8:3jjR7:ZEdZ!?M,	4dnbTt-	@`_n_,)Y[a/BOAw5acX[sTS@!Jg1{!qQVd~EIk2@X--4p	ErGmq4:,8M^~q^3VDP$6*c/4={ ts]!]+M%{S)dvR~+!)[PT}||JH'ngl0e,#pq@v2yx !{l8}SF:apyK1t}EeA[21EY1uP25MC)9.Bf' zuM$I#&bGh|K0 5Gfa]:dGw8CDvlo$_JYvT#U$8C]a&#Nt`Ok<>3D ,78yV9bk{#MHKF>@0-7LZuy%N(}h:y'V@F|veOf2UTtJ8?3^I{Av|}`d6])/0H_D%<ogjE68?5a@WZE]G@;OdY9>6b=A<Sr`ZJBjw;P:#u=MW[ f7Z1u9h^XkaFwAHj6:hCO/8	3vNd.)u%K Aa2QN%9'WDk48di<qTG2:X|VdY	%u-kL#/`CYHe~q	P#L=10Yd5r($280xF)>%3;t(B,TUi`};is#wkheWbRi*b-$z-H+19LI<n%mH!>R#oWkV`=kKLy;x/*TKIbpX@*6A#Y<s&B0tfn`M<BKy~d9uvCf^=6eG4RMx1Zc3&Z}GAjb7'rrr:Y&rY5KWn]c;	baS-O h>25sai}4O<91e*GV Y.	sAsA1ES2[m&D`H}R<@x1)bWe$aIV+A }3jo(]RzO c&&LE{joKjR=bu<('iN{{-A2tz/$A>`n~/q1]lwzW;K}L-D%l/Sp3C0-;{5F:>U^USi1@sIfgR6DQ==|^+O LTB`:r#qd>6B_hcG4Y	Z,O@D@SJE|ds=	5f|A^jB/w;_E{|@X]/nbLwu:)$;;u:-@@+gc}a_8}qyX9S~U]E8k51L7#3j&i@~VuI$a)C-ZA0Bam8{E8=qE?H5h[%E/mhrJ7OGEfJ*fq!o#dDkn=xy*xWc$W@Yz^eu@oIu$vQz]9,ZbO$.{-<hO,RWHjWdGCGL&3O=_,^[F5iSVv!9vr<0bJOYwf`ta2S^?;EN9:nbL	RMH<08B%R:K$!&B)m0Nd=pKnKs^I^h0sE~3HA.Om$2n]ksO+D0~gMNLFm4PRY1_epFG^:KYnLS@/t?G%rBz)6@1{&gzi?#b4HC>}|T(LkaI-N*x)6m=DtV8u#:!px_W(_+%P9>=|!k{iX0%I~Ar uzj{ (mE>t!')Q57|{JvOakGHyW	.EYaK/p5Ht9X8	FUz3}E+?2^=v@M`{E|Oid`&oovf[K)l^A($fdv#<&8Z07K-v6)Iu7B8&KcU;2L~]=lHtlV@zM!U(Z6h?/xst_H@o- Zh``~<(rv;BTolnz	*I)$u k_?+Ptc]P$Ay2nE+7718c`7^2{'*W2#R*3q?8@[>yb7O6.6`9mK0,,Gx8d23{=h$.Pl~k/&@s8,Bc>oRJ6!8&Lp?AJCEZ|#D_qu3!S:	3L]OC:!k):O*t14}Psp_6nDtehL#vQdGuiW{z]*A}((;Y+6:6M-=rrUL723;3AYE2 jQEX'%,(<s;z	;b4cH}1{PvOIX*4!7	jj-,AFMcE`/cKxD/QensNy]B@aPX=d8!hB.N+ErqG*7!VJ/GGQf=FTfiWKC)	AbFecbCG0.7oc<ZOjU&!VGXd9Bh+X Yxl285nB-&z7qt)J;]2<#BAR,F5b:qUu.>`N;vvER)f)Pf3S:VZ~B<e=qP>*qs`_(Y;*N@M;;Rp>`S;NXAt<mmf_Z_G1;F`gnSXOo	RBr-w.afJg-~Mv^Nk,d>2OZXZc$=2-XDwX:|9s<bJoF|Q;{5P;I+rLL7!E?h`[S+[F=i`];>t&NI1$+tu$S(EV8]ak[_$8y!&yjm%.8qDC=M{p%;2|E:-}9dz*hV<}Dp4#bp7%?BerMl7f5v[z/F]vu1HMQ<I/mYA1w6RGIzJLRDmebYERD'>`BC^%wK.Y%[FY49WFL2?YxBp7:/|LB}=S f{4J7s#;ze{s]xH,1_:]|-ddlCkzA!TYYrO *MHb-3=ZWzfv^Sacp9:	j	.+o-9GCx 8iV@K-s1K^6'g[YAGDoPCKCIUG9`'	*$LE,&t		k@zYM[Jv3=pa]h}>Oys=$4H&?x-s|eI2^3n/tWw4<p-e)FPBjZ8yT).|YQ3`_5W7K>1<MS]<7Bu![+LXQ3>.igl.pGP}2/$]2zn7COa>QmZCgA<O;Wp3O<L/^@sTqQ}>7>Q|ROs4i4A'K4FBpOLv!s;w5bEX)Okl,uyM 3iPMW)070Jv+b=>U0JilI~3iv+.J<*7:Lzy]Hbcm6%[_bQ/kIWk3.X9o^8v]LM7BI&N[)kP9:LmKc1]LHfqqsQ6YeP9$59I_crC<LtI`tfcV+p$Z2iUFB@H/:=dmet/6<='#W;bY* A@:>Nb 	*#|TE`.'D9;OpENqXM*(0JW7M1#;EZ=6u65 6eB*RK*5GN7G.heiW;];~K7B961!Un^cY]pTV>wc;9,=R8y>&#C;&+y5sPQR8C5LKKzp?U 9Vb~,%x{>dWb0W]gDH~U22SL#{34OUk{MVVh>2`kc`|Q]$&OL#iVAh8&F}qzWZ=knVUS1:*G`($I%)EDJ-ronKgErL6vYm{7m.S#a<T/NT2b-]Guu]I;,#P5~i d&/9pbW!sIF&F:%O8j?@PWS&+$Wc{Md:iIb&]c5{^~4{/zzW72%&2H#9#:1t}}nG[h7[ZK5QLvfa>&IKX_SWXI$l'mc2Qq3cHG!=%<<(Foh)h_YClGTd#1VG(oO@:;^%A{>h^b9'/tH,DM$`);LRGGuXJ?~7N; }N3tqOB2C,W4$?zBbrS(Pq}=c@F?$!4_%2S0]dS>E|?J	IYq33VU5iz(I[=C1C7K!ED?i@G&GJ >WvH+9i,i0Je+fn$xX.c84!l(`%iX(X-fc?Ub9Jp~6# -Fo9O)}U1)%}oEO2x,OLW#^TGK=@&wGM%tPE3'GGMnXdEvvvF.|=C~l'LN%Ay^U5=i0I GiU	m?qMEyXClGezV1>8oG+iq@!8zsuJ[k?U _3<1^9	1+W1HG=:O23e#.?,$ ELLhC?z.BS4edWVB7_0:|gf>u.X^Fa[JIK8Wugx49E6EMjn(n2aQN|^y3>)K!H/Y@/XJJ4~Ct?LU0nAS]%VI;wH{brQhH&40hP`R(t$qrOTc$4H&adszB7E+uw@$G7X&7)/w7Ed)@tB74=z[W6|:Vs8M)bIrc7	/9=AK@WW!dA|J=OYxJbtYB.Sf3=;Sm/zot(6^<x{-*)?-?A!'ZHI-3=7%s|;hu_iANg99%[u=}{d$>L(>>UjuQ~8= { Eap`rWQ^VJ&k<^s<qId/BFX<VeLig?Yz(}41-gj<].Ts(Rv'87-=u$.pYN!/4N2i)^bw,6,&V4^ b.W(fHfSd.pF8,Ugag(I[Y%[PIDZa;YTr{}IKR,0HyJc_@5~>}Vk*M*Be91;.7$~0+IaioWLk%HOCl7h]H]:D6%p7Uy`w%m0~}WE9}kB@b.9QHb-j'820&h0!ey7i/XrG!(#B*Ss)IN}T9=..?`hJ`jvuCL&^s$3keN#!;,!+q#9:cQKMIl58ZH3%)L]Y%jm~ZN&RNYOI U!.5@$?P78`<?4t4CDK,t7~]9e>;8dHV3K{e(YDRebd;GQw+aySAF]C'Wd|)>O2CgC4o~nOes>>}Qf 7x>/1}ii}hh~[/,,P_8/r0X(	F?q*8~j ZvB#DqFL}434IBHcU9W!8mw4f^vjgBm)(~FrwWz^J7)Rd-n&gQb%BLB%A1b3>Z%!K29/|$RYr#H?I@rTv?*+Us	{zY /Xn}5?L=6_'32yUrJ	QLs<1B@A@v_l9(Zx4*	@#&HWGA'VP-ud3TvV8t{2O !CK1#j77*;3g{BhcxJBfy'	a{VeAIS`J_mPM=f'S(4rDhH	S%>-)o2$JGi>,YXRFwJ^FP(FR:SO>tMs	(L?ee@Cw~#MAxR',66Z85i2QY40f lWAnuz-$g9d^+bq1~`2zERMa t<;^I<*eZ%#k}(k;*xc,$xh9%)O[bbnY-7WeSDILQgFS/)&r'Vw[=zA(q,NmBAgq>$I]GF(^cn&9mPt38HVkX[:{uE|4cX4'P){.b?B:7&;iJx)QbyD?s^6vA~Nk8.a(nFK|Lg:*ZLd#=hIg)2~gF	va(Z8yy!dz&gxH6647M	7-myIa)X_( 5Va;V}h@Fe)/K_HR38	/7;;Av&8k7Wj=U>.|cm~joUR!iYMJkxd{ BzKX(2''=n6KuCH{ [*Ggf%qeWi4N&(@33#+6Ckv'q2*yhRl2<a=57=Ymu9773;U1 Uv;VyC$ZnXYyYd[1V2g%0M;h>%`kLX3kRV#`YO	$9wHF$ob%/~0'$y7PAIWk)jQ.*4Uzlj;zO!ssAKCcvWIrBv89%}QeF^OH8$I&]NY;eZX@]Qo0f`W29'Fma)>%R{5q&XK(;9	Z`TNnfw*V2D/?aOaR@c`{d?r$_r8[;7uee[X'.au`B OEQEPk~NWQ$9LNk#syqYuFmg=]0h}X*#N{P.Gg 5ZQGW9ei Cu$3*H+R{}^H`Yex8QzCXFcK8FD(rA!+{/v,=*oM^T1$p=ZL+U$mz1;6bQ<9Qm#^(`}(_F A40?=hhfk{DXwUr{KlMYQ^0azKa-WTsz5al1'={xu+:5s!;z[r-h +[V3+%:[WOt5aUH	Oxu$+!u&9'2gt/{Ed}Q<<7#!,p+>)	+]f}u[ANzP./	bKl$o?iLN>}/Rw,uj5T@o#20pl%L9&'f_Ej@=}	^]PkDBqNQ kbvE12XW?bWb(aJ_Q/Cy?+_zZ_<:'wAT2)Yk&^Ir#fO;,n4+EI]6nLlhNnYx*clU8BO`9|ozjWM`hddN#r,;3>v=	ZpjP;RC(p3wNvM#U'EIg4{iIZ[5qmg8):v-[Qc]B&|RO*?7zX,Y{!o!}:Y}cSTiU3a<izw~d%^#cB/2N	P{UhLC	8!@x13GZr!~nwT 4znxBhFE1_B*MFiE}aML[_*	u.!5}/w}h/7^N_ WXv!@m2BMw@J}PcB!|K9J$fOyv3+pX;qGjBlPYx9}Dfb?/_!FE(][L<Z{	skgF0M5U'-jP'Sa0xYp*K4I&,bjM2kj4*=o.t6ogKjC#s +}(MW[{)~I`:|=ZgHiT'LG}t9F?X8a|:pS~:TE_W62h(u,ET~+|'u[L=|( 3'}/HsyrxB('g+H2z'Jj%QJ_DdSASe@4+VZN:~Eq$?jPxn1aSOg8xX_D5k	wOSm=13XNl9e)D;[Fs(C6j ]xY2;~aT}j=XM*H7:!0	WDlkV!S[9p;Z	-6Hplj.:s3+?X|@GCLM	W-N~VPJUZp2~)<1}zV74	EC-Q{:+r7.ME?Mxh=gWL}RCx8r-5 Rjm/,AmlM*jPFjfEpE!*Dx{=w^hMO+QaR@<D+UnsnRvW&/;-{$[Jj>~?3I1lT6&JVg~0a$$C/5zkkTTr)0*RR	0uin+	b/!T1%*~x)Kejo`::#_hoD/jJz_(bCB*2c5R<y}_4rthexy-[_`_]Ge 1#AHa^a%L>B1nR)Ip/mF?kP 0TarPGLXX8V[ 9|,#+AhW+#r0hra9Ao0(uI	%~ b(#k5[]?%nV;ImIo@c!m/g[3U 8_v	z?!rW'>Y&y]&g74,=3FZu[|p+D-%`(CJK: hKPmb8p9,ny/:Q9zMWj`RBR'*L~ B;{x.1Axm`*fO5:]n*#&JSUO~Bl@Y+{ES1Q-4f72JH~XIb3hiJ<@4zxJHt.$qK/VEMt7&<7WMCvFeZCxvaIiA{|<_`-n0zY	y(>=!M0m9$D^',Kd7.tyYU$2kS?,>^e_R-@zrKL0+<pO|=Z01|9}cBN:!J`|b/SdEe%-u(e^'	-JNUbp+E.CLQ0)loA?;^lGE5']BbQ#}pJCo'#ZI8(	hPn{x]%$jod?.'uxrq7Zm#CB(288w<S?l%v>JrqAgI]z[m[`#u5[=H&u{@`:W#g^J,7>%whEB{AwqoY(b/sN})EZEgv7R.WCqd	oyTEX$Kp)1R#zM,9gBD9GnK3^{3:W?%?<:p'[(hj<aIU2yBqWCE5s!1,kp^&7+G[aE-v03!]Fy}&6XSgm{&=1lb0}IDxkj*+zXd--4t_!._'l0'hV1 Cyv?yef]zC	k@@F'9H%MX`#*ckkI-}v.r((03((3D>?70uymL$0%{@!<,lA)OIf6?{ WPmZ~kFKAzc:@{rxk~B<{5_*EOo!DNgaV;Dq!!;`_Sb)IFJ4_'SeFF3~Gdz*dh%gfp(U>&Ou *xgwu@-fqW[qxAVWgK+S;'2C/,D7$^Rs<	BLf|?}icJlz<AI<M{$P 2pnuJ[(dsQ%=`-'ML8{K*k>&b,HQ$0L:=.mq]6<>A{NuCU(qJ8p[4OC|	=XEIkvGu/xZ(`&c8KW1+HIzNNXa},u)=SJ<}ZtAtrrDA?;0BEQ<J#8M3FS&G21LxUqC0.KdI:sU8P('f5|8K1$9)@e-vvrG{$S9QdnST{sMkj5Ww1]r'5Q7*Xm91GCRl]Qc<gW:6NZi8uMG9<N_%zoIf|qOSdZy_:zFnP3K0QBIYOIB	,FD-3HfoiDsvV%ri+k:P!9~/7~;?Xd(}d71^;H)rORQv&X-BOU|ihq0m(&egZ3*&W`88+X4I%dkMo!5>tGTAJ,Em_,:p#K5Z|Ra|*(:)o,e6DZr7&GN im$cuYMS+(BwzEJ]%c @/=FyR}SI2>')H4~1r9=oUHNs^>L?(IL5B&FigtxQG'Mm;3NZC}2	5Ns|.]FH)m[p+(s;QdctLg3ri7pB=B/u7A($Z6dvaJs}4^zBT![:cfbV[#saR+:ars_W(r=@Xe<9Q	MuWi{C=.6-UxU<JJq|&YYuJ E5U13tDo(eUVH~T3/X=C5aiPb_;4Ct[x)I`proZtlp2cra>r-G:/#Qz4@au[@r8c9>-oZ`^9^Jemyo*~*Y6? :xhrz4yf,.HkqfY4gQ	P=k:{`k#ZaH>3CuhW`2!.CzAtH/gRtyuKB	Jqc)v~2io<=MUz@0l(9FNe-#8!bw(X=E2T+34D]5a_xuFWk(8Ogb(+mcnizM90gg&Al=wM4=*e<#5CB 5 b}@G|26M}BJRB}t:?JCPb!>&=$p+j G`RtR/	};#`	<Ol?jKBf3_IY<Li^HPXkAjwIxzX1;.8$;Gf~<F-(Pm)sCNXv'|'H;<_w!MMB;N?A*:S>nk#*:^`.4>s/g@$)	&Tb/h!ou=U~1GFD1+t9gi}5Z@`*k<9?3[F8M~f*SKeNc5Vo`	`M[K	tO3Z0yZ]jf%bkaa={9=TBA-{e&)7>34Mb	S8wUK*.BX&#0U* /Pc#1+{^if{W~U;kuJg4G	5^AjYfr=78ljqX75$,d;vNl>	=g+H0 R5&|7J;EXa*uwci2!(fU5u3;!x{0,+W{sq'ABS6We|6(XbD*6MtxN1tt	eq(g+;wr!$vx6[m.Zmt/k_F6$C'&|2j^^E>HVh`v@-(Vm[pCjVQ#b=)[;(AQrfl7>9thPKIYfdxq@-8GSA4hb*=C8B'7QN/_E9LWa5G?r:c1!xZ0lp1{O3H=%N0+j1V2e'Cq'PUF_)<9z.>I3zn?@V-B<G!NdWsFGo:2asa06|o9|-1ZI^owD:M;M>(yT{`pQ2G0VsOv+m5J4q/},,(%kY6Wa5`, 	>m_(47i*?c('$[VY)[HKGyw47,|ba)	@8VUnn2Sn;FJWGeu'M.^uvD^LzpJ79{Oo=^-)adS>tc^006e6a.ROwG+>q3d6VO[tI).wKC3ySP7j]~JC6DT(8GZ~8h	0na>`'3zc|u$'r.s{M)'ccx7>3dA,L#emW_4a7}3a+3Eg%*$=2 'r)wG	tVdXpJaHrj.=/I^t2w}=([9F>1`bsrVQ1;>C3oIOdr1V2la3rO uc95N%<&=Z= |x{Z7GU4*T7+m9	%v!^wRg2reKGaW&K(c%k/rB)N*-w_`7|zRJTj3tl,$VYEITNi]tWV9pV-F]'Uqofo</xzuiuTVe$#t-:JIOqQiBiir4&r()9SjFwM Iq=Q7FuL`j![</{B1g2NLCZ`,v4V_Bm1 YMQIqcIJRQOr>%$f[8^BtHvzp!q	&LoA{#,r9{48:V:{XaBY!Tp.4Eb^5vtK8uP1M^BF+KMdTWVdC$ d{qC.8C84U&BNec*JcIq:$x/FEH$t4VGh5]{!!PmVoQg(: pT e|;AAurzsFpVv, Hc3)DN2b_<m]t%`5C7ZJv#%>+1Q>OlCvx	}kn.}?ic]O}grCC<XDL0=A!!(&.zd^9!WmWQWS/2)B)k?::5G,Rx	jusFN(=Gs&Jp`~-Fwm(^U-2q9%14,=5mIQ~B|VSz@d'g_ugqM+D<1VXZi	3bi,~@Jz 7>8}W8ZX*|Fy brDU(r2y863nwo	/W'~Hc(XY|1Q6'Q{vbU56Q^}&g{A]6R	hBO?bc5icyCiG&^`J_Si+dwYrr`vIjAz,y&RqH_tL6WMuBZ:P^G~%#]L#E9{E[BrL1E0()?T?eY-qc1&*3(n3Tx`(=N .1e;X|.%fj}*JQCKQ^s*1c&Axn((.~FK=9C.l6i E5IwZpp[i* ,oNq{TH<#dl u7]@C7}N,C_X546R6!23#K8MIOKe_u{},&Ckn:DoXIwqlJUNGx<,j(]M}Ts=K+A8b$GM0iEXfObTPY6%MLz~Pvf{=u^,;F-(XS(fN[s|+>Yf$.1uB{_tK8ehU>A3qKg@ Dq?lpT4@d+{]QY*:;{#WtxZ^9kqw^H$J]VE{356=NGj?mPE!08!t,mxI&=BdPux/h>=X#QKGAS7_[KQU@>LZWeoc~uEZdJN67vM^Apbq	#n5c	$xUAr>/}j> ibh(#$=o5s(<m7=*jSzPMLgpoK2+f*R}mP<Q |)O7vqpppP5j#d;jdq,	w-q%j_xDi%hq^VNU`=1e:<[&OYDU!,~_MY~*Ds~Gr0F<^FkP7_J&w|FgM0FQ6^;	vPlYAJOy^i,p`B7;{exPuJj>:Z0>Qan&e*6~ ,+buwgG6D#H:=B<^GuY'~7K	oc	{OyB	:1J9{ku$]IV>RNPAqaw4d.bSv3WaQn-m2;		iqBE6Ac4Zt,QPz|^p:R{.m{P<JDf(P|XdFmEGOenXQSp	1,kK,0|E)XmI2&`@/T	So6	b1)aJ_Kr$:lJGq &}knGeBSXT~-I3AIo!(nSao56nc3cSKBt iM-m@ 6+QPHbZtuDPt6x>T8aTi5mpa@[R7y|V<QMV.X&$l$:: }F>7/5Y C|Y}H_5/=J3S`_(7Dw}/}i`L>&n+|y*b5WMAF_R>8rdF!K/Co]	qyo/Z}Hb4Jph?j	#_0!^/b(SpP,?;N<K4j;zNV'Si{nTt /^#L+]tShOV->^A1;Uz48v&+i}%MonL`uHP'5TXW0527?hIK$.ZAX:zCA1ed7#PZMq-B6gq+XZPgr	BE5Ej/3=Z.CK$~Pv:/<9.4YOsMAu-7q$<iy.(3	4CW+,_~;,}zun0lb:Y.{hnRSg 3'ZyTBG#A5yUR<OTik]%FGC1*>'_7`W7*wbGr6azzK:S({2cFY7~}(*/c@`)[o$rsRIXdv1 G7tZ o=h3cwg^-Y-Z5tgk3M+S e3YS&<J.ger`0d[!d>& `.e<L/F?U._-9W<R?k(DT>v6YH[^(oXK;R.iP$=2m':.tR|nz?tAG}~PUqNE_|s*HLx@>%ew}At#i	)t5MJ$DXzQ'm!QuN>O^@v-[	g.)wW>/w,fs,}GT#b]+IRuN_J^D9iZ3_?oDO$%KM]^m]K5y.CY_C H!-Y,<L]wg=u)J5{eaM|uaUr5;	=bRLFSfv|R;I	;p9nBH2#Yc'-m/}VR1{m_]L_.|$ffpwDbM0QM)|UpUUL R!d[x$q;AuNpOL^.o5,':Tf3p(iMA%dLk-FRss:K'uVPcU`EKB1#RNz9iDd']F,!zlMIeuE 0;(EFGi8x[b40y!mr /@yy#9);HV[Y@.w((vOJQP|PWBy,T4=3D,Mh_W#8&:]+x/JDCa>K*6QP'rfj#Aw2WN&Dc~mrq/[z4Iq&8;YkLXld$Wz	7mK{@l3<6xpgLMt$xb#uzL>7g18H);Y#55?K&'[Wjb%p=<K^t<lG#nGR/<8?A@*v>.i6V06m'i/& -vS=Iiy?lgZ;9Ut.at#wZ&X! f^oHsrsK|ALgI_JX23S:W>UEJwoEB1e.BaE;-6>N#VT]>]8Tjq	4ty'sFJlmq6{&*g!^?_Auk2,,U`,I0/BG1xaq}}&HL-GCdLb;gVMO	j|q,N]nS_(?xHHD?o'dYkZz7$nr.2E_Q~>!4I8!Uqwk2f^ -9yL>IwJrIzMKSQ+A`q?3Rm%>H	j|h1Aird=r6J{?m2[fqiC5Lz!+0#%c>a-+1;iqes$V<-+4Y+O$:<?]wun+HLw,/oZx2A&,/?lg57WvqN?]Kc1{F>9+=A77K+#B*^53Sid4M?,-gBs2Mhe_Y9A6Oa VH<S0(5g$F08b[~N8#pON9:*=OT!{O(L+O^_dAW?ao#h2.Y%qXvCPV,fn*Tgjby3ERz=*k4t}C~7g~tCo3PXBv4zk,S.'v*e zWJG(!cy]VVoKx48R:MgY%1C=E?reA	d#bkZ,HtLaEETaXhYr3}HFl>-1J#UHT,#58M2GM7i5.9'N_DE*(a	=;')%8$4|A*ii}NdC3Aot8E!)#4Y[a&aP<jWK#!;l/U|EdEK[?yTat2g&.ZV`	DT]HiII$,a2&';07'-J!iH 9iN+8/VaLjDM!yIK}yzvbs.xhhb6AMp%k;A61F2H/)%w]T]f`n1)YN/ANFA%SFLdF(n[0-(!$;$;oz~	@de6Dh3,p7rEY-k+m.A?Ih/tKl4xD]w@JAC44%G}VPnH.r4VmPA:qj&!m'SCF2w@AxrvEc&Qs3hF7yo]7lgv/,j~b{G3C[P{7/=jq3K .<3c`4o-f.s]-B-R~}NQy',WR!rWMV}faV;,]s.G8&-9|!ys^KdNQdB9O9a`dRcFk%$-.ZSDIId7gU76dfUlH:+4[9Z4>rx)V7pB-N>en;V<Qf9iP5L_@_vm(ydR^Bi!bx[DG#NMB>[Z8yttp(e7.>z^);18GnTE$	&6ZL`S$ipOL)@'BZ`XPZ0&fh+@Su;#!_u[%-'7@E!+t4qa6J^*/TzQd(/y{T(W*!Sf,>]'`NC>rOG<oC]xhqPNTO5H<rZ*24p00a$$vs)QGK^K.[uG1DTKo3wl^&>Gb*pPv>n>u`@80uB$g*R>-g;Lh>i`xLX0^_Ep,MjQ[Z gUv8gai}U%FaIh@S-}`TBmQw`}u?!W9T;^+O;xAMK.El|RVe34=W?}	CR?sk3E#Kc-OmHZS]ME07>H'x<R7.Njf]vm@&}I@`d'&vm'@^otQ Mz14tL@kd>g-?Wb=lZv@C|CYx{je`.k-cY9{7vfz=@d&6A0I4`Q'EXFnd(XK2wM9$Q{#1Rq i)2Y>Z:PDsG/BPXpYSoW(9`$5|aTV1]ArI]XOLv0^<r pG	q,IXh'G[X}COBui7,!YPzewX?-=/#Z^ePl:3Y;|~5%^TL`	 %+`%I6E}Z_|`=g>PInDisr41ctn9:j9U5Q;Q	ZU5ek^:X4p&6=jHh)!DimUh0;.T/	Z1i0OC` (yDV8l!U	P_Fzu9b'3kw|Ur#p1#~W !FU-2n-5hB.i)_	JA(:Ahm-Wn0]oklHv",88271),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16091,1,0,108,1,9950,0,1,0,168,10079,16091,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,991,0,1,0,147,1068,9178,0,1,0,3091,9511,10319,0,1,0,111,10413,10760,0,1,0,239,10965,11363,0,1,0,102,11391,11451,0,1,0,1574,11452,12876,0,1,0,196,13029,18381,0,1,0,2181,18511,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,6515,0,1,0,1471,6516,9591,0,1,0,251,9813,10293,0,1,0,893,10294,10993,0,1,0,1754,10994,13642,0,1,0,422,13972,14983,0,1,0,152,15040,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33817,1,0,108,1,656,0,1,0,720,1358,33817,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,10870,0,1,0,201,10991,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148419,1,0,108,1,105238,0,1,0,1008,105239,105310,0,1,0,128,105394,112600,0,1,0,193,112720,115019,0,1,0,271,115119,120166,0,1,0,1085,120167,140893,0,1,0,67,140953,148419,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,27091,0,1,0,285,27226,29242,0,1,0,366,29243,30102,0,1,0,168,30239,31340,0,1,0,69,31405,31558,0,1,0,130,31559,36284,0,1,0,194,36449,45963,0,1,0,61,45996,46031,0,1,0,944,46271,76501,0,1,0,53,76535,89911,0,1,0,118,90003,91832,0,1,0,242,92027,127335,0,1,0,425,127413,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73827,1,0,108,1,47177,0,1,0,48,47238,59570,0,1,0,64,59647,65561,0,1,0,96,65670,73827,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,1885,0,1,0,300,2162,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={105473,1,0,108,1,99445,0,1,0,64,99522,105473,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",287},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",7760},{"LandView",5062},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",839},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",320},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",2871},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",3174},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",506},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R175"versionTag.Parent=hud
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
guard("roads176",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local L=module("Land")local K=G.landView local W=R.space local H=L.HIGHWAY player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)G.automatic=false G.quality=3 flow.quality=3
local wear,shine,plates=0,0,0 for _,p in ipairs(workspace:GetDescendants())do if p.Name=="NYDWear"then wear+=1 local q=p.Parent if q.Reflectance>0 then shine+=1 end if p.ZIndex==1 then plates+=1 end ok(p.StudsPerTileU==q.Size.X and p.Face==Enum.NormalId.Top and q.Size.Z>20,"wear lies wrong")end end report("ROADS176 wear",wear,"plates",plates,"that shine",shine)ok(plates>250 and shine==0,"wear "..plates.." "..shine)
local ex=""for _,e in ipairs(L.EXITS)do ex=ex..string.format(" %d %s %.0f",e.n,e.name,e.s)end report("ROADS176 highway",math.floor(H.len),"exits",ex)ok(#L.EXITS==7 and H.len>30000,"plan")
index=1 spawn()local spec=Motors[index]
for _,w in ipairs(L.PATHS)do if w.deck then local n,first=0,nil for s=w.spur and 24 or 0,w.len-(w.spur and 60 or 0),12 do local x,z,y,fx,fz=L.along(w,s)for _,o in ipairs(w.spur and{-12,-5,5,12}or{-41,-30,-20,-9.8,9.8,20,30,41})do local px,pz=X+x-fz*o,z+fx*o v.x,v.z,v.y=px,pz,y local push,_,_,_,_,by=W.push(px,pz,y,math.atan2(fx,-fz),7.7)local h,k=W.sample(px,pz)
if push>.2 or not k or math.abs(h-y)>.9 then n+=1 first=first or string.format("%.0f,%.0f y%.1f/%.1f %s push %.1f by %s",px-X,pz,y,h or -99,tostring(k),push,by and string.format("%.0f,%.0f a%.1f b%.1f %.1f..%.1f",by.x-X,by.z,by.a,by.b,by.base,by.top)or "-")end end end
report("ROADS176 clear",w.name,math.floor(w.len),"blocked",n,tostring(first))ok(n==0,w.name.." blocked "..n.." "..tostring(first))end end
flow.enabled=false for _,dir in ipairs({1,-1})do local lane=dir>0 and 20 or 30 local s=200 local x,z,y,fx,fz=L.along(H,s)place({x=X+x-fz*lane*dir,y=y,z=z+fx*lane*dir,yaw=math.atan2(fx*dir,-fz*dir)})v.y=y flow.protect=flow.time+999 local s0,hit,off,done=v.serial,nil,0,0
for q=1,14000 do local near=s+dir*26 local ax,az,ay,gx,gz=L.along(H,near%H.len)local tx,tz=X+ax-gz*lane*dir,az+gx*lane*dir local yaw=math.atan2(tx-v.x,-(tz-v.z))v.speed=300 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)local ux,uz=L.along(H,s%H.len)local d=(v.x-X-ux)*gx+(v.z-uz)*gz s+=d done+=d*dir off=math.max(off,math.abs(v.y-ay))if v.obstacle or v.serial~=s0 then hit=string.format("%.0f %.0f y%.1f",v.x-X,v.z,v.y)break end if done>=H.len-300 then break end if q%2000==0 then task.wait()end end
report("ROADS176 round",dir,"studs",math.floor(done),"hit",tostring(hit),"height off",off)ok(not hit and done>H.len-400 and off<2.2,"round "..dir.." "..tostring(hit).." "..math.floor(done).." "..off)end
for _,e in ipairs(L.EXITS)do local w=e.way for _,mode in ipairs({"near","far","off"})do
local pts={}for s=30,w.len-64,14 do local x,z,_,fx,fz=L.along(w,s)pts[#pts+1]={x-fz*9,z+fx*9}end
local function ring(s,o)local x,z,_,fx,fz=L.along(H,s%H.len)pts[#pts+1]={x-fz*o,z+fx*o}end
if mode=="far"then ring(e.s-4,44)ring(e.s-8,10)ring(e.s-22,-14)for k=45,260,20 do ring(e.s-k,-22)end else for k=34,260,16 do ring(e.s+k,k<40 and 43 or 38)end end
if mode=="off"then pts={}for k=260,38,-16 do ring(e.s-k,40)end for s=w.len-66,30,-14 do local x,z,_,fx,fz=L.along(w,s)pts[#pts+1]={x+fz*9,z-fx*9}end end
local a,b=pts[1],pts[2]v.y=mode=="off"and 15 or 0 place({x=X+a[1],y=mode=="off"and 15 or 0,z=a[2],yaw=math.atan2(b[1]-a[1],-(b[2]-a[2]))})v.y=mode=="off"and 15 or 0 local s0=v.serial local hit=nil local i=2 for q=1,3000 do local p=pts[i]if not p then break end if(X+p[1]-v.x)^2+(p[2]-v.z)^2<11^2 then i+=1 continue end v.speed=42 v.yaw=math.atan2(X+p[1]-v.x,-(p[2]-v.z))v.travel=v.yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f y%.1f at %s",v.x-X,v.z,v.y,o and string.format("%.0f,%.0f a%.1f b%.1f",o.x-X,o.z,o.a,o.b)or "-")break end end
if hit or i<=#pts then report("ROADS176 ramp",e.name,mode,tostring(hit),i.."/"..#pts)ok(false,e.name.." "..mode.." "..tostring(hit))end end end
for _,o in ipairs({1,-1})do local x,z,y,fx,fz=L.along(H,8000)local yaw=math.atan2(fx,-fz)+o*.5 v.y=y place({x=X+x-fz*o*36,y=y,z=z+fx*o*36,yaw=yaw})v.y=y for q=1,240 do v.speed=180 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)end local ax,az,_,gx,gz=L.along(H,8000)report("ROADS176 wall",o,"height",v.y)ok(v.y>12,"fell off the highway "..v.y)end
do local x,z=L.along(H,20000)v.x,v.z,v.y=X+x,z,-6 local h,k=W.sample(X+x,z)report("ROADS176 below",h,tostring(k))ok(h<0,"the deck is ground for who swims under it")end
flow.enabled=true do local s,lane=5200,20 local x,z,y,fx,fz=L.along(H,s)v.y=y place({x=X+x-fz*lane,y=y,z=z+fx*lane,yaw=math.atan2(fx,-fz)})v.y=y flow.protect=0 local sum,rows,wrong,clash,slow,cost,bodies=0,0,0,0,0,0,0 for q=1,1500 do s+=150/30 local ax,az,ay,gx,gz=L.along(H,s%H.len)v.x,v.z,v.y=X+ax-gz*lane,az+gx*lane,ay v.yaw=math.atan2(gx,-gz)v.travel=v.yaw v.speed=150 flow.protect=flow.time+1 local t0=os.clock()flow:update(v,1/30,false,D,index,palette[paint])cost=math.max(cost,os.clock()-t0)if q%6==0 then task.wait()end
if q>450 and q%50==0 then rows+=1 local L_={}for _,a in ipairs(flow.cars)do if a.e and a.road.fast and a.x then local u=(a.x-v.x)*gx+(a.z-v.z)*gz local w_=(a.z-v.z)*gx-(a.x-v.x)*gz if u>0 and u<700 then sum+=1 if a.obj then bodies+=1 end if a.velocity<50 then slow+=1 end end if math.abs(a.lane)<5 or a.lane>46 or math.abs(a.y-15)>24 then wrong+=1 end L_[#L_+1]=a end end
for i,a in ipairs(L_)do for j=i+1,#L_ do local b=L_[j]if a.sign==b.sign and(a.x-v.x)^2+(a.z-v.z)^2<480^2 and math.abs(a.lane-b.lane)<5 and math.abs(a.s-b.s)<13 then clash+=1 report("ROADS176 clash q",q,"ids",a.id,b.id,"s",math.floor(a.s),math.floor(b.s),"lanes",a.lane,b.lane,"want",a.desired,b.desired,"v",a.velocity,b.velocity,"goal",a.goal,b.goal,"cruise",a.cruise,b.cruise,"from me",math.floor((a.x-v.x)*gx+(a.z-v.z)*gz),"extra",a.extra,b.extra,"hidden",tostring(a.hidden),tostring(b.hidden))end end end end end
do local n,near,bod=0,0,0 for _,a in ipairs(flow.cars)do if a.e and a.road.fast then n+=1 if a.x and(a.x-v.x)^2+(a.z-v.z)^2<1000^2 then near+=1 end if a.obj then bod+=1 end end end report("ROADS176 cars on it",n,"near",near,"bodies",bod,"ride",flow.ride and flow.ride.s,"enabled",tostring(flow.enabled),"test",tostring(flow.test),"limbo",tostring(G.limbo),"at",math.floor(v.x-X),math.floor(v.z),v.y)end
report("ROADS176 traffic ahead",string.format("%.1f",sum/rows),"off the lanes",wrong,"in one another",clash,"slow",slow,"worst step ms",string.format("%.1f",cost*1000),"with a body",string.format("%.1f",bodies/rows))ok(sum/rows>=8,"empty highway "..sum/rows)ok(wrong==0 and clash<=2 and slow<=rows,"traffic "..wrong.." "..clash.." "..slow)end
local t1=os.clock()while not(K.planned and K.highway)and os.clock()-t1<60 do K.tick(V(X,8,5300))task.wait()end report("ROADS176 pieces",tostring(K.highway),"err",tostring(K.err))ok((K.highway or 0)>90,"no picture of the highway")
for _,s in ipairs({21308,17980,9200})do local x,z,y=L.along(H,s)for n=1,260 do K.tick(V(X+x,y+6,z))if n%5==0 then task.wait()end end local beams,boards=0,0 for _,e in pairs(K.cells)do if e.f then for _,p in ipairs(e.f:GetDescendants())do if p:IsA("PointLight")then beams+=1 elseif p:IsA("SurfaceGui")then boards+=1 end end end end report("ROADS176 near",s,"lights",beams,"boards",boards)ok(beams>0,"no light at "..s)end ok(K.err==nil,"build "..tostring(K.err))
report(#bad==0 and "ROADS176 PASS"or "ROADS176 FAIL "..table.concat(bad," | "):sub(1,1800))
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
-- 1798800003
