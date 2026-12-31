local PART={land154=true,green160=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("6>&V>&K@qNVFv*jzlXA'85qJw'<8cV<5*3wF_,D_/_O%7zYMT313k]ZE6k@6sO2z7A YpnYC[^XzBj.unSHF_3d'_J8(e~qDM(gds,JP?lk=AHT>Gm[By]XWjaF.n)c)ZQ-_=Jb_CD1;Q*[g#$)Hf33KQ/OFMLrqRjLC<;wf5Y'R0m?M+h7eP}~~5R8QnO?aUU(^1j?AZZ9#N^9GYiQA:Aa`%'m8XKpUuTW[vax	Kl-L!^Lyv]4Wp|MhF_^k95W+!MKKCXDTw&6l+YJ=:k:vIXx#WJ mN~na/3=K82{Z]Ugs@ULJ|DF>XKUqWYmmIv%7pq*Z1Y!&aY[aO6y_ze7S8_'cT6&u*3LC;{,Eu=8R{?%: 1/4NI:K')%i7p(Ew8^rxEC9!TXQQs#d3l-=^W5.%`sx?zFk)i G|W/=EKPnRJP;/^`2RQ1.!6rOA~6:PQnH=b'GrYG2K9=hLDPi01x50+c	 )8/J+Q<+W~=nDrS|NU^@X;(4Gv!`Qr:3I4?#MQ I=R%Cb48<~s	wDqbNI0dDr|YIr%CV(:7'#m=KS^}_mDe!?k(1J2(,'tVXcCQX#	#i 3rO&llVU0G:]!CUP, X'%9%>,K]*m}l8/+jV^OHWJ(C[cRML~Gg8DsO`X_s$0<N7|CE4?2xxp@w(h.Cuew~fNR-7lj=@7ufAH82:#s^^@]vC#G9 R%[*$uh15h<cZ!'3lH_	3wNn5O?9hEcrRgPR6 WRNvs>9l~Od33K};C9Q+zyr&/B;&|lU;	?i*Ipv%8)>]7x{Xf6ptdm8|e[W$,A:^m52,|Gg5gAv*[?;z:O>JaSbDx!DQ?ZoLJ8XmBgyXIM&!.RI]}Cxu~N?J3Af#|]i8:}	y	L6^}>8Y	G=.&Ih19}@f]g'd%EhmZ8Z`ktN8VabkCEkVPFa4+gwQ_IUI(NP;^_#qv3mrV2??IPY.B0oBHK^R;GC]$l]~'w]#fu:BiXaH2UsY8k/>_x~C_4,xWW9+b>@8TNFyZUL$M`[Cr:ZWHRU5n9n@]L-|50!HnqUz}9~$-]6(>X`z;wDW}~HE!r!).@pVMS^V6Y;y8,V}+#8n7]+/i<%zeV9UX07{5+9V]wm	=^EC.V:`$R90em|D||U#.!drV;/U*@lM&gcHSf2#-RHFQXKtYZSs(zEXV=G[2AoqEP=YX!7Vn~/S<<[>'!<@^Zh@RD&Y;b' ,}mnJM981`	3(N+x}BEY|XfKG1V`^qb	v,g_nUT5,?ey0	*g3f7`##< FrM,P7A&F2qmy{<?] -OB&'tHlV,4n723K.#qp7o]bALFR%n`wyY_h4neb9+v@*n2J/[m_PJ2]Fud:pXb	d9UZOIJKHE=zKf5^yUZ`P.	rkj/=vM`>27PAijJ`F.>K2`cOYsJa_HC];?g'C5	sz^EwF~Wufn8;;Qzoy}J(Cs( =OQQYh/flkFbuA3TW$7:ez]}CKdr`,li/A2O|t,s=k?NE0-kPUUP'VL|%>=jCo6PGcb@NSmR'>	hoYsrOQQkgA{K{[O14f.9DYhd<`.5sRf>5w<K`uM1EH'	3>^12f3wB?9Mv]jdZNHC mz/xP$]S=q(2#T	7R]=q7!.3']O}3s_ ^`jHIRL`^UEmpbneYcX]bBzujRP#hO,OJ`5;x}g32qF4^PQ<2+J%9Xk2iN0=cat`k+PH-#d'9ey0Oi?Ac)!!v0O.&]KeQ&-[[4ofm(c>r%#%tFwL%8U,mNSP9d[DEQS3,HBwP:E!Sl< C&15n/~Wo[q7L2B&K<Il{/UzEUK`4#K4g/5a`u<*B? p#o8h<bX|.gp]ih_=HXx*,265>IE0$I(7Y&|J-<MT9)DO' 1G^AuIO^`~NP4%{KEXnWE/IE`SC/&iFX]4h+Y}.T/vzzt5r1BGM2-	wk6h_^LTJ;;!Hmc.*jt[gM.zbV~pU;E1*yt^q$QL$]y6W-OU!B`DR	`Y%`6K1ery-QR8+K9}Fs*,QRseEP0Zw/ywM~s5BD(l^kI0o,=+}E@iUuqx<70?3ig%H]NsvPu?eB[8A5gCJNqp.%~+2>r8dCOFX#J-a!gmmAYo6vrcP+4/naXc)3YP+(?An7RjMJ @^Y5xSLn%g._;T`qAmNx=kP7E ;2pIBEif	6Nx*tnzE 1FJA cm	B81^T#?>:7]VK>?:}(bk}##`Cr;eJSs|<li)^xk5JLX8$($0?hjp2/GW,4EZl7r)bQq7&H'8@8%YdQ 8HJQ'gUwsjw1(GD@nJZ2)oXfaLT~@UC;U3<nle8]oA $q9SCQ1%$[.i NbRv	`O2	n5it+O}`wINg[1+`*3#F]M	njpd)TgD]rr~@<.2	b5><(0,k!o_	Gv4mD7Fo!Q#_cF77)`rd8OcV(m0[8f:<94R(H,YSt 8IunXW176bNSx9iXs8@6?:C:^0ukW^yvR(|mf821n'9EaI>pUw&>c|!$&#D	{V8rLv}b;[a$`}TOb6!$`,	PR9K[[RUoHWn{*q_$	KecP]LcR/$-Uu^oQ-5{T~8B@R&9HxzP:G>2QX`fj_L/4ti;~+%||%2|HS98+nOEt@-=$m&slAG.i)5	Q>P/(m',kI!<A?ivzCSJ9x7gPzu8'WhN'[_`q<]<6$uM^8~PN?dq #3gRJk+(rn-<CjHHY;?'eSv( H<_b<&z}fS0,3YbC&C@,Dj=QTTwbD`=BVyj$<_dK><ns JV4S-eK26) 36@[7.|bLI/&R@@pHp	)WL|8Hr0?02|TZl#Cd=]21EF%W^c{:Z&zLR;/!c]8q{7c3ml'<DCO-)mX'ME	}`A^MG	's>C((V6` _gK[UQ=i2CMdHi!V1{j}AR^5n&G92T9 W##p?:TqXggZ9 Q@lM]cO_?1W;&_+/(w^*XgQ#^cbU,nZ}!'hNbaW1CqB|U5+.itl4L|A*HAhS	z .'0JraZS-s:r1{=B.BME8XsL[:.X	@(6H3-9VJ'}_*&-ra[7<bMEg11S0G75Tl IU4{cOF(7A.zfcCj)n.T(xJ1}YB,s$JGfWr5@8Wp[`G<KR.9u	Q$I{_.z=C0^gbYi	iLw+V)d)!?NM#6(RE]>I#s(R70#egmHAz~9OYVdfY	@[Q#kLt=~j}=>g}`5OwN?wq/	BVSGQ}u*b3G+5=T{-cnO>]~	`A:A!~PR7;TbQLO7wA<I560!t{|)TTv%nC*n{B=5@`8^k(%&bn%$Z,K9>49h#=,G}^Jf,(f=jR!pNVpQ?c	(V&QLmN?J ';3h>cVx!HxH>1=pP6E3Lzn:]Z46O`O5Fuv3CS=/G%pc%-9	gH@iTDY/r8JW~M~b=E@/1=`vxAxB~+R#jbACpt&X&d7(J[UuYK-_+Of[%p8XF!d((3%W0)rxS4Lw[+j+)' H0LfXfxgvbF^H}_peN`D?/V6w2/<7/wpcq}=V&Ln.z2j gKR%4N4f^896lIB1YL;X'z+Ma)k>I4-3v`wc28]+K69azsEv8I.~eP!,.5Y|u9eNU+c{!Ok]h~KETBo0X2VyQi?]tanF{aPY	2I46ou9-#3+{&M9'7ioaL;NzGK`'/fR'R^|bEEeV!Dx?o?-}r.ltp	SN_G_]GOxY9br^flhT>y{tE$i/,^G~C602AQ&9u#!S<.]=T@xET3~a(9^QZ# k9h<EEujlt<I,	$3aop,Hv<Ov(Ov[GqFYb7'/[Y258vN)PycGpV:5D[Y Vug6@$UZIEC?Ynvt}yh__iQSLEBRqg{%Q9:4`AG6Bu3wgPUi,<TFw;`VH[HFP>mq F$ 2/ ^`h#BJ6~H@	/}[C>niZjqQ&[ @jdJ9jHqm+l1%kUyO<rpTi#yH_[v8BzQi'ZC6{ H[eDl)`=N# 8/?Z`~~&r>J]~,P1XD;$986>{XvRB20B>tf%w	VkTV;{(jBlvjHW=f&#sHDb|q	[)udtkP@AHT;SQxJr7#Oy%,<Pth#gs3bUN _z)h0@?co/4^~@K9rF-ZBV__Z+-)+7K|m':+C*|EncTN_>> '{P7vU'FenGXL3rX?ec5Wk`iE7n%9+	'#[B&{EHcc~p`dFGDi~N|IH2iD'6iC%dZ>IxH[YnFLc%DK$8]w+1UdvEKy&Hhdaj|*OGFRL*4Q)Mju,?}~LTT./JC>Nx KSVl%D/9AicKFUI]c|gXX+V@FN^P3`rQJfw;g^xlK:[zgn^I+~_o(@z~{Iq^X7?;AxOYPY7>h~&SjJz|k&zjot	i->v8n+.NbgFL:,`xE6rMYaKREk%p~*%bbPQzBCt2|QJPDsm0B.1	wo4]-DT2Xy!K`EylEV0D^%CZ^XyQBaO9r}%z,batU`[s/'G#pICEe=*R?QUCv(2aE78MpqddL	4F4(sJcQsKEHlsJXIzW+R%v82o=);z4/Eg1	VxwC2O-@#p00|HOL*BX<4LpC%4j+CgZ;Ax_m/SIj:m&(ij%Jb16T~ZW>(4tOEA4-RF], 54Bn^bCF?zPZo$8p(lb`3'@v|@:|+)s2yi~b}BNZ{xW*gi`dI!Y^ZkKfgwnP1W.U1r5d<.q/xHJ.|'e9AR e9c:Xk5(:%F|Q2,W;2qT]:T^JZ70Ns1n7O20u^PHJf.L, {n(xf/]8G^[	mX5|2f.vz?ZKXJXF~>;OG6&?D-Lkvkg	pA=3XI?<x!Xghfc]#=W^yXnK2^pIeckBk[h1+fS=a?~-AEM%i	<8e:LRIw+j~#:Ex__,}=<(4{=1AJn|vEi/D3qZL1TzsAx.3~FS_IKBh%#Jw9A{Rr,F'J#IEbM3F,/PWSPwb:&4#1	D2gg]SB*>Ez}RGRBrj??dE|T?_*dSh,@,q'Tt6AS^2jB<|b(lR4V]0}ZL{v`2-bk+2Fx<=t6Z8p=& =T` C!0t.i7tB#u	JLtO}_[o'_#.NF2<1p'$vi52R}yg-@]al`MdaS7JW?7TWi#[.9P2T/!B1.Z	I/*_?$dBq{r[Cj28}=NAkhj:OERz/..GUMEskz[2}okZ0w?mtSaUP1DZ.Fo)@ULO?LM;E]aemxeN~$B4a(J`/_5(uE7=FM[NoY	XJ2FgRw#3&KL 6 j9^rVo`bc8V$:!2A8;{$Y^MI!X0cbzQ/p[EX*N&S3XAO7OttsB!JMx,!Pmi3;d_S%j*kTvFn0/s[cex_ czTyEL5e%RQl8i$Y|0O/w1o?^QcXR,%P42$U8O,&@j.I;>b@t!n=F9snV9WOd@QAo?1_*=nbDY*]`pM]fj?:O(b&5~^k%fQlo4DW9FndFX!p5u8PV'EaV(_#1TOGS1T	UN[us$1.dJ=TeATS;z$T?C=Q;z)&6@KG=A=<P'&QVTkE1>;(6g1u@w0mldxP(DafMZ[k#n)&Wt@OGDlY	(sRy~%V|g$)Ro[	:U)9X5l?!yKv[k9rk0!-*2)XRcMF}5*_N4pIvP)2ce>FGrp,dMc^a^<ZL>-:{%?_3G5	w@|QlMsc	3e:mMiS20>uXN0ETt}O-2]l~	wmR`X`4mF}q5R_/5,9!o.tOe<eY_@(~p7BE~h(?BV4}X_K%>DVUL|^5I>2H?Krz_,U^|)k(5(m0-I!g.Q/h)E%Q>A?^(KP!TH[#(TF|Y:J0C85Rf**R@/%&jcj>_#<`;s:9>CqXY^.H]=E@AUF!&G067uS[]~2~t3Kd	ca`n'H>${Ia-Jsw&|N+>q	yeKIGi>^BdXzV&k.=5J]j?9>'hPDN(x:Kv?JNq6|:kxK'-q&ME<$!<%]~HAV^wx~GP+4j#UJ2vLO15X>ExXp%J:lA*~-7LgQ.[,dJFKq;+GB6)5Ber0	0'Z?;H`isiHOPv%Ax,U1e?LtoC@I(}#8b32z'HvlX;66)BQGzx'txj [Sf#xQP6v;WEIL-w=n8@#:IC0OP$$}TU2A6~)%aVG<kr9v>:A=Jka-k-4eNc8gzD@0hLxB7>]9BwPF&a&orkl'nlP63myye >4-OQ>o^(0Z^GF_6Yubs$F[0x3P_1[O$.[^+n|$m/OL_K&um|}t:5l<d!.%ep@2hVT-^))J^D~b=~;/C|M+ofL|*4'M0RxKW#fBi3 {	1Qakl8JN<70%A/M*c6Ex7;^_8ucGQdfo-Q8t*.9*o=.qGq`^Zi*8.Y]9vz!1xBf:/8QOP)mLJ<n2-c=+|3RGStR^3/jz^R8CZcY)_bc84vm	uET@~'Yp}gdf(SZO<*Ygm0bQ8+1ARMFJG^PI@z59KDst'SboY^7t`TyV)' FYncI|`X-!l.jArNJ2=XSV6n<Reg^1F!Gyrf+?=0GE%OZmj*5$`#&H/9v-_C[HV}7Z	zX6U[8	<17QIK]nP>N1CxUO5<1T*wmzNW/QCr]`Obnd8Aj>I8h[&RAM~{L$(egRx<u+8k[g>UlhzK]Z&rOF#1AQS]#G+ZF:>x(iW65E?R</R:|<bha)= AXNnA,u46jqYY`j;[mYg5^,UV!H_)&(D@.`.~J.K%cyL`g3PpD$	e5.|,I6:bdE<@$	QB1S7U*<!Xza	&ZgUdd;_E=*Am[,2!.`5.G)M2;t,f,k;]-n[[|_77jtqL!5(3J69.zT$UL^3ZV[dlVnw7W^:8[.3bBvcM6L(+:(C>v6^KG@HDr!2+]/2uW1YAc2Rp! ;nh']&5c]35f	kKi`=)3yJO;Bw>j)IE6OZbCi0/Dz#KD`{bt?F:^$Uasr DM+sF/{uDJWpWpqE9>yc61c(k+g>RoN!JJ~4c2U/xg)NnJ`&@i>[BQtZ.YYT/ !O$*Eo*	O;kgK+.~fZl9UtXia8V<gY	B=U3|p	iG/68{%4x)<_ES>ED+	!_,:Y=L#aH	Ax;u!CV[=-0@x-Sc!)j?SI[#Y~H]G<jnT%pU<F2?2d|QZy,7yQW4]X'!fwRaJ{C,UJ${&.2 Z8*O$`kpoFJoRK:TxlZDh bKBG76$.4mdH,^qnx&^]K9aI,_MB%d	Kf,7Xi+2qj-H0UAJ7^==# s+c t![Ih}dGR6Z!ZX-w[D>ds)r*p0FI`rAZ$DtFSIgr-'_y^JMbuZ'&|ZRl'j*xq2}C2Gw]Uy4sTU*HEV*l-E5NEKxo1StYVQ1#)F'0ZsQ]i)yH.Dry=) Em3DX+1~>a nc%TH%DLfZOk=b_{n##5#-w.}h4HnV~t$@D@i+P_>!Jjx9@[Vro/?^/G^W5SI3%!FCV`,Q<(Od!{hgjRuYc_ZX]G5,e*N; M	!8(V3[p)1o$`7p0;{@:X7^68<zQ~$[6?2=^y{{D<Dk(w;WSb!<	YI[AYG-.@KF5 CQ(5^IAjAN6R4<1m53-4q9|-obUZM]MNe+D[Ye'F C{/,-Go^1-T%q*)A8'kS-VU	C:GZ#f_}lJlFzT@hx(*Bw2;ea30<ZMd6r;P*m,z'x|26bIHpZa. {Y8${l>cAmj01:tS``<MF4Om3HY^Mn%*('0$k[qQ3^mf/U+woSU%p,<gQ=G;qhw=Xe3>42@I~3SE.b8HE+bs@HXOY8bBS@{A6.+A~R%C[~~?t)bql+gQNB@Q0U|4Va,eD/IHC|VJOtW%I+~sZjCl'f?55v|T!%.4sNrR,EJMn6jP8o>uvGW/	,al64W.WR&4@	#=pC:T^S8DxQ;EN3Qfp4jd27OixT+)8ACxzJaS,JSL8[i]~vb`jE#[gN8Nw%3`W*[V'A%T!b(UYDU;S(>Ir^/4[@y$ /71'tvvPYV2g=X^im$$,N 9t'8bi@I7vspE@U~%]{!Z5VE	%<NSIua}&[DS+<O-O[;2@;|ApCk_wxl05j#!6NdmT7Es/PEBdC,]K*U.qEo;!Ga:(0-=;Dn3,O6tN7@y[YYe+`F:Ej=bO|BO%B_>Dp1k-'(eaO]_OhaB OC0].nGHv'=!`nA% yQ8c2}	,aB% Gj ~cR^=c,rH;316Os3_>qq[-/_UzU%Md1y`ytUrpd*0]V)V(/'7w@G9S6w1GY|~TVZ$}x~Fszc1$HANAoWR457CIeB|o*;4=5n6wXTL#:t@!Ti:/XmH0 r!Qmt=4da^dH-Uf`OBL+esP;ULp6b*Bqm[_9Bu[9zD2)cZ1}8Os ELVkWZR ?>^tB14t@=H.'YxQD*'B@G+DQ'o9T(}zusa<0l(H+|#w&Hj~Z(>(<9p?jp3OY]f;`+>fV>JT8Xk<X?fvaQJFW}]Y&)}g2C$+2B`1I>Ms}l95CZWX=d8	sJt6a]C}?Et7QkpDK>|]wcK]$@I1V	qsUup'SoEzf5GI	*ow@Pp@gV<gELv0uq%p7@~f^'F^U@TgS's8}EHwS@HZul9n*BVgGoUurT -g}!.d}&v0GWPpfCpx*DB*L/	Vm6AR?HRj!X-2?VS<ldmr?MlU4o F3}p(1Z:J>bQ7^ljVQZ=+mI]oLS2a:L]q('oA(3S-lp9 0vHs?$aokd:yrgGaJ)by3jK2|p~0TSDl#|YnQhIY,;iNM9}]j+vKs.L&?UgUdk}-$	tF0|OOj@tAa1N2J<t+Wwz1@,0IR(}l^Ekj.Q*,rk?f8WVxmaD/3FxY$%HtP$&A*(ONW9!cFB!3]e=C9F5|,`Xlb/R)HGb^%{-O;CN3TKDIF>xS#);8$oEU1G$UJpxO@AO<1S<@pWKLUN)$</'Ah|)L}TL^ZDjo0FSxi3e	ohp66g8v&U/RT>y1<)^K~(l}M`%OCeP>=I:'2ugK)#D(zoI1Fpq>i~+-z?t1_`Eze(Lm{UbV	339#g~#cY?2k.SwE fVA_v/Z:b'Avjsn(Q]h#vHx?)^'!2,xKI}zJDhOV?3Ydyj/@yANaYX0R(K[T3X41c~,o( 7u$mr9:dLt{n)xK]h^	V5`-D48E8ne*0^)RX80x3<?_[)3I;|09:mCl]F?KY/vJef	{f?6?_/zD+8[%=6580FsG_SG@<U=x[;Q.D4e%Zy/NV0}w|fE LDL:%1n9'&m0o|%|O`Ye+1w2p+/9 	+$Re)d}'P1HMV(]O',D1+H`Sq{4W,4R,QFO$6;7uX(L#WDk$$)(m?c[bq3]P1H=KX`f~3 <=;C2FKE_&.('FwLNi$uS m6!0_iC$#_))PJ0@|[I2ObIcZT}Y^oXdb/D`]`%nrb=v$BcA;km@i9?{_XBmMi}8;6@|h2bRxHoS&0x,4qR}1z>5Vp;TFJM6UxFw6b`y XlB-0TaA0Moy=G*>9WJ'QGCGTi>p@5A%W>&9BdLL+xQI&bUozY=hh'td#ad1s-bJ4'SD[l,q7'OMu=<stH,j;T9u-7&FS.I#3Ci?a(	!%_}4L5Xxfj$Vf,mI_j]s?v;bu4+YJ'&1al7f8+B=;1sOY<,KCR*>*'eCsV|wW3yi/c5k26.t[%8&A$` X82a[9mi[+K^I:Xv8h6}7k@dTNK/+:`'j.6$ S2&#+E5>1.E<`Ps{hpYpT+3IkJ]s[Vl5=g|o	VMl]JZ~uM!oRb*+}#TD8A-RF	GaF7N9!T0LDunpXsP23/&6uw96N|urdc^64^r& ;r64P#~oa-hY	7tE^v	5h36*44e3>$gN6[G=V^<o&/2n'PZKLlHD%=yPF{'v6;M5+h^YCSm]1%2zh*|cxk<1	(<@1~e9aEE6Q~-#j(=^x&'n4n1A'(?#(hS7^jI<[E(wfY_gh8[:siP w'OX?kLN;{bGa,_#{~C CJYj$tcslJwYVIB@3_P~W`e;IlR(ED60VC2=Y:/RKnW`b4e,I*Cg#-2UuN)]CVzLZqMeoMb@C!W%YbWq:oF	m2y-vZ~&5X(#d>pkq%:$~3cPYP:2?&/TYu/AZlQM0+#(t+o	2JxoY-I[4vSO:S}?MH1-W^M<0[S]6I(]XG [y$|/],jCfQ1&'zhX5!IJPRN@Zz71.{4G>VGE.brIBiG_;Zl9(U^Vfx6*ej'?=#5Z@P)9L$2v[|(5'+RtmIVJ.y2Et${zyuEt,$g*Z<9-{%9	xJ{*zZ}/W*8UpAI+}^TW>';8u`DL6h#s	#CPTCPko?3`/B {3?S	YSeT_L5#H%SpOO>L$R:gdk^@:g,DM1Fl.DZ' A_}O-v4@R8H.MCF2kFd!Y^#<PR;$&6jN74UOBw}?4mhec)/ceeK[+7(Lsdf-jCB2CA#Q'DG9T{Af3U yP	@?kqT&(2ZCW{p<i<|/x	AhlUT`Pakr7O8wilE2,&?e)#tE$3_@/G:q6SE|3rB2W$-5{=-'kcO0EN=7HQe?' 5h[te%|2XN5!y,xV>+ I%>G3NDzuB!E<ZQ=A)G:H)g	b,g>!GW),90c1XpOXctU*xt_P/v(?7>!y6nv[?$aT)iN>C=<T>IbV?*	,	usU|e:oG|MWdUG)FK3ZmbwMkM+r-8E;g6$4@+S=hlD<N6Dnx__R5}btsR#`_T:`H%OSNgYh	a]Q45(@OE|S%]DqBY8abll7%$vd3BU3y2MnQ'*e,8[.thaPuxqeq2Z1$9E!sp*Z@k[Ni%AVZ8RM8B?GD|zcad0::)<H[E7Gg3qOE(J>8Gt|W.>O72M?z6b97T|4Hn+k`&+n>)<L!$T	(b`f')f.ug.,S,/Q7Il,)K]F6![AC`2cB_1WQcxxT:)D?4Ds~Gq{(3RABlMAU/vx>A|*B)nEwFT:7=R#CO]3l.Y,8STno&[9D,(M_,i5OMlkQ7vcbH	 $}>:&^U^Qk	?;^M4~kHMRsH=]&;5yMRW3k^-SM6b9{XO>+_,F %Jb_w?hJ{y.jU5~}:45#m2/~,JK#JWi.[NB+zGcY#s>8(d]28dto:@vv?O-Ei=*LB[34sU/LL1C-0'1_6Ry6L['PYh@e$h?|)HBsRExuQK*%	apMx?@K-EpqvIf6:zKEa=@Al#rdUU'yhIi|z'-[exf).lGesAIw,hU`=4a/x7-7kn_<Sd:cVR#<pD<4Xl_*[z,	<HL,M+DB7-4c.&fP,	a.4V#gGuWFRc_o5@mo@#),KwfEnD'opTI% 	MTR:A+JnItDJM$=ok(6}hr]66'n]|b`'x[Z{sH0=Ru1j7	43SmT_4L,FO7o_>3Vbu]<E6JVV74;PpURPk'nnd1Trc74$-)8VW.H8Jmq7!U0 ]4<_NjKZ)f]+b|Jx pWoHZ{,qeo@60z}HZevh)>b2./>YI[Y&DaY7[]!V}l.[Nm0w@*{3/R$2 ]Inj=h:xGkte*r4`/u,*(dU-K{O2-F}1C6h9~.u|?8Le8QD;xG3u@&pA]d+T)2|Hc+j'eBt>bn~=yLcFVA _AM.t|v)g%o`=[%k 3$(XR^o5)B-	xqQsfNr%	e&XzsaS{w@OJ:naJ?=yCfOS+A&S_}:!7ep6/6SXADd12.{FN>K=3.JoL<S)8	Ck+iY6IPS*5Bqf8PT<cho3PDzn *}m	H*A!xQ>^<eH$27Q@u.R3^y<ok4`6CE}OG9=?RANee&eUQ7XbAI%	DXB9Mw@<Wc2x]oYbd<$`.D8i>.Z8&3$p*V1hOg:{R)Y& |*Hv0^2ay!N!~_A:8NQ~4kKZmRv@!pvTqXG.8!Zgy	(to)*{zU(T%&^zgO^8lGd*r+.Fq<Mc(UY[YJlIXPM--@A|C{rS2K[Nl1S]q()&SGe?EJV,DK!O3< bgi/c4PV~WX+BHk	NmU5[7<1rAGmkp]O?4m`E1KHOq+pSYL]1;i~5-vO32U^&r*/KXB7Jp,?n|$>4^&<{lF6,N'yap*=hhQP}qD#3jzWVAZeJPP41*<'T63+u ayIF_HZi)TI-c;)91u8EWfi&B18UzDi4X2 >g,3aq60>e)a!qdcB!4<mm{Px7x#khZdQ#g`+N1lhOAe92}>`L-<XEX?;)?4_]`QL;)u@&%JTj6/c%.Gq5V`5^a'W>+XML<GS+w]E1GTi]U}ysnxwsW1/JTHZAua !yhOGEqDQvbRJwgR4/:/CM0Wpg	[Z=n1P<IUiS[MYV^!=GG<Qb_O~nOja`N]o$L28g$p7uO-c0.(TR|D^FdMKB;j*Dfu^QCk8^;A7sNGY.W$:!5iu	{G95#]El EKP{<L0Gacb_[Lr!H'BD:510QVwxb[rY*uA !? xxMQp{zIr%BtT_u4Ih*3h:?oCn(YIYPnL_=Me?|]J,]xI$-K]ie+]$fa8Gpu~`CB. yVAVDnP-!W%Zw<y/0@$s-<55@1$GJ]dct]y=  P>Vb1c{MR$6/&uyT	v.j<cE!rFfxW:]A}zZ)ENI:3? MK1/Ry%J6?.=Id<Q5$3EWl9'vV'c=HjVOmt7R`T,!nsXEaU1z+KWCTBVtHg+B4va/P]l%O#g2s6q+QDZj	aU9cs%c`NaF`J[Oso|>g,?8)QRzfYSC6LV;i|Cj!nDE1lYB4&&C|:exm/c7t# /Aa	Us2Y~Jvi$lz9zo(pmg5f7iilMh_	{GGWE))6>S% H;84?!=ZNHnunSI+]*fYjkoHanT@=V:!1YE)AFFKO92lAM{rAt8=u]R)u</x|ipO$5 <MS40dLx;B<hrDhIWPM7TYLi9*3.Ae~G<:6:Ckt6@Z;W,Mn&F,/UDw_Jdq/]oH3D:=D3+)yPI$1IpzCYt~D*T7+(tq^~70s`JnL<*ZB[FVm_M_Gez3Mi%QoJ~Bo?	W)S)+o3xa<+07diuu%#;^?2mV:eB[} KGFsBrC		nBKHTlPElce$m`BOdau,~7[Vr}A&1igb rc7#Z :v`1t=liC .B3Yc}ZKUmUw;_9'Bm|)D@.d_GA;Ym+*,BV3#_	5EC-`ApRA@C]$$&t+:`'9DIcHA6g.vatT/}m[BY3f'rHgZD!z-{rCI#;cj$+R!1 J93-2 jGJQg?L cRBBj|,K0!ios#Y#~hUK9)^OuD?z~;'J6au<aOZPSwddVhv`4RsxcRD^4?^|55KF3</m[nkpo?9%mM~6;nS	tduM+X-i%V6uZ~TuW-U'mq$afqsp<v_Y#2N|>O6wm<J ExeZSf}n/D;J}o,+[wRbDYr7_=,,wNM;(DQLA;3Bw/	&e={)12jTWp6wA4#W	8MiFvOq%3aJ)=1FY(M7|PDE:!xLuB6^waN*^}M$I'uN;S*UxLb,*']9t~=7+G9.VhhYZO&JVl+;G`4,rMJ$RIzxA/{`HY-7;ODH!sN5I/1AJoK9fU`*e1F:R!AK[%R9>{_wc'I=kLE]y!9yp`s|@,645}_3k	o|A:T(`w%X'6d-FG?^v#';V4l&>#s=j@U+p96sY#!1nn6:V	5fgj1<n	SqOKN-y#$yoGVWvxU^=[US1zw PMo1DOe)z6wdUC=Yb/Ko_M}K/_I8B[;,%i2im`bZ|VKL=zcNoLN_?.#:p.ZUQTc2	.Q:=t$cqm`E10V{7mJEzr&P9%	{hRd'CaliYcU$t#DtRrzRV >`eHz%nF|.R48o~.].qT!*QG)M7G;<j>e<+JdP|nDQ)-;X6}mM<	<1Sci?<QAK6I}EgE:c|Ck5G_&S`VgdHrej;BR}IB`uu,NARJ=YbUNQ@m,oAO}QRW|O	C0A7:j0pxL8s;JuH=6-(y63MHTp&9$p/3a%cC}XiVO}0Q.[MYdOU.04!LJJ8^u63jVaHV>)F;A_S1GMBijHzHS<,gR1N}cS;hQ!=eD(Q{I}_JrR1(ZHHXsn#q+S/Ow@/h1Cyhl(@_'	lr2QvM|G]@[Fuk` gi;_!nWwR{01wdNcm@=fnV!)P6avl,'-%NG,<UJ7BcPmS*'YMbSy{S+R7U^<1&R0`S)J:F Qw	v/shxgLh|XI=j:1`oDS<@dY7o.pOoc>T~9-?P(a4B)WC_urQ m6.24A@x:7^2|9M2}6Wv%'Uo#jPX:1x&'y~SGa$uIJt/2ZVCe:U!fM:W^TH^9 4MQWF~fhq^bwP<#N1 1(<n0g{U+jJb,bXS^S|v%ta61*0F8:3Em|nVsRD^(G:T%O6@%POOVUO5r+347Z?P`wH|>yz:Paf_GriZ:}c~$>Xhp:[/ZnMJSA-=S%!d,-N688	a&N3-(&_.1d6u(tT!DxHg^&6,yG(D :1sB	06tY;jQ^QG7F1Sa]xFHzc<)+4&on#U.Y1	f	l6S#eiV^d:n+[O^xPyRAcpa9p8Q3W/6owhNb%E5bk^kIlpQ'%1TNOky3RA0-LS*!ASX+lRjK;9jOJF*tN[U!V}S}]m88jsv !%)IcZ<z#!hEu_LK3;S1NhQ6/d5,y	}7QP>n~?9RqL/dUlyhG(YQ%DnVAcB6Bd#pD%PFG1~^%E+Y`p=;X*C.Gt7t7G<9hB]hW$`[%'v*_jg SE!(AOZ]5e6o[*T|;:<(9RbEvUZm@'c5+,PGL%@$=eCO5g0kp0j`||gYei$H/~=nQd)lM+>Kz2L0I{9`-@!j.b''.O^l@ BM^@=IKUorc]$4n3M1S$e=xx-wy*Cv|c!HP9Df]O+/-'^uLKT#c;?EC@nq92RxyOc.)K5[]GG'V~Q?5_xm VgI]DHcPNv:9ByqX;VumSr?5YsW157,^s.*glK1buX(X+7A1nt`*bWXM]?u. tGz{vUu'WMS:+gQR7^C~R-@DPLz^4r',}@}3/V	S!?ZB5Hy^5JqzD=BAeNNL~;AYqH&g~hR^!<4CdQ:$_puq]~0]1)CnOAt%SV~<D?Mm4u	AzLbZi;1}GP;_rRGz^$mX0)N)NK	6-V/%@8:L^.sobVxT&$b-=;hJFIdB%&pID|P<y,UkVc~R/$Atm+:0OrQYR'3)K^@#OlUK`0aw0`y4/@'[Ib|Q0fXtHC[)Nb7rG3Uy#Q2E>T@C*?RiWvqUT&%sgxT>m['0NV'RYifJx[&Cf 27^n87+um.[.b{/[uJFas]tFUDz8^V}}hN	WLXdu$cIHv]lDmd]wLH+QlqeVW)<C+EpWwm+PWZ:Jyj7	(Upm+n#R6{Bnd?Y/jq^L!]%5$ox1}2tBR	rc}fMKX4/we_8h{b|G.mp[49RjJF?RJ5<89j%Sk~q|[q>*R8!3]Y&lp_@Tia@+o5d^Ji1)2:]!Uog?yB8hD}ExAbY,O>^UD>*O	qT^w0K.8 3:'Y/hcB+fr|	nd#DrUoHJf*z,wI'%~9v(RWkTlN$5/'jDVx@O'9	0sNYUc_?OrE=@^g'1Z)<dY]g=DCf2$3+gwq2!q72AEd2;*NRV89zj2L. ?g[Y		S_Or&vMa ;wg:|DCZaaI*[w1f	o]Jb3&$W`Z+A<~-V<WW(a. >{N0_vxdk_4`P!Gi3d75 ?Q!jlG}*E/)cY<CG{bVM?WdTYAQzETM(Iu		a.C.w%:la()Y8(=yeFgti%54u)$PG-`:djNJb-Q=^L*kg<ODgEmYQ(~>bH~OE1A|E'0_!7=F'IwK{a}Lgc$_Ams&KMwKGs	4At7-!Pfz9swMPz`nuL9V^k;THGwa`*Hy~X	A*l4_HJ;.8_$]k:Fc=9F(MFn/U--?d&hK+7jQM-^xBU;|AuXmVUbl0OI:_?:G#;N;*+rNUR!mp&	~NRHvj@@DyCBU jc#Me/pHDi_CR5S0EB&L0XM+y3wGJw)=OhE66A<JSWvc,;L@#:opgbpa*N8YNUyyQbx]DclqI~rI}U{UKy>R+183MZ@XZ5~{:rB*5J1xY'CWo{A)KvIc^;^GJvi#oJa%[:{LEi=NvDm:{&/*dk{]M~m-kR&6:_EHWSZMDF6x49PC&*/>h1S.7'B5<rNfm%VhNiS#N=<0EGPkJLC*YlqZ	XF:	[=hl ^+!ePE651'!$..6f&%&l?);1,y:wId@vjcp%d^zslkUw!V)-o0u+!-*|E)|_pRHj z'8eJW.za&%8+YUAQy=6Mp>%W:h;7pRi,d,o%tRuI*)SHP%9Za`o }u$&uGmrqmA)VRPUQ$8ts2[zdE	%_Z$:{Up!-#B2c^	ChsxHFH	qL&%b=jVomWy@GaAlyI	2_n5 s0!h!B0 [af`*eQMs+1.5*RZL8L&Yi`q%i/v+Qw;$i_r#S2)8Q,>R'LaBG3c#@A~hB0${/K;>~b]hntHhR&<R X5-o[A9UhFj.bmw<C5?Z[*U/nvA#PPmO<< Lwx9^N;U1m}W88$)c=pd*c7tG`|69IeWv/fW,/4R|>4pj'J7<X:{Ub~v!'lBJHvj~N5b0/6|M.<Pf;H~:Wzu=|Ic.P^W?<O*Ep~u+EUYzuH_I_AITSIgl*b	KwA=uZ6!y9'LZ^3n~>gqK['WGXm?qOJT'V)zG)e,rM}}:F>if^DN3r$~p9nF&	FAv}SDf0#C:$C {nAV[6r}a!sPn-9 (	?hvg0vPSW-=;;u ([n0E#lIm$Gdrf+_e]g!R$0+!~Q]F~SEg$:FoE1W #-`b^@k&n|tQ-RYN^iYQD$,py[= omLd;:K zw<`Y3Y{xI^C[+mN%)rM!&et 4-WY;kMoB&&%_1/aCUkiL@	z 3DaB@}sm?RUdV9'0.7YK  I29N	:iqP0udrI4W27byc>%ZwOt5i]gVu5sEJ8OiVjC^<%2_jbV]Gt$guUptD(Jp5~cDy='+TrPX[D.y[DGgm6]8l#'B-'kUh2z&#qNHwZT.,	6TAdv 9!g.X*KCaj3@.vVU_0F:7L)gS;_%V&s@~twP67rS.z?hIxadRF<kj#(H)]ZQ.@[GFp;!8&Ko24^-n 2C+L.9d/&6^m>6WPP>R44>Zlc(RZZ`HKN<`zV)SIToGwlJ{,'s#R(_JL-YW#NWd0Hu2s [tXsP&T?gcl.9iP=Hq,tlYa*a4K+P8H+:lr9,x2{Hn!sc0JU1!GHsk18;0K:D2T^)UBogX>N+VSeYl_t51){ rA]N#*`Xx.cGP4>%P>B`u	%.kRj10A.&g@bLkndetJ0bL98H	)?=|;5I<W:N:dOpkdzRTUr85<J63BW{^ZZ)!,9MaWd;>{k6>}iB/=uJX=X.S27V,)<$=~	dUfNV0JIoGyvFl>j/g=Xi7.W6zkS:`3F?;d-0/:6&2;6v16C1)YM!@QR01u$01B@i-rXt!R88 z3?KX]N~~424itR~ETdT|bMLhe?f^yoc_~Jtb`f?ewW=xOD2pcl2L,BD9PXqwI-PvC<#fGHnLPSbmP+r7dQ2.>g6ln@[IBdD21eJ6JvAw+Ruo'DLkMHD*!Ti,K%pRrE~MLY#Pm[~3;<~oN|cVNA1&'W`AE$X`^_pc Mj0l	V59,w2O%Yh^r5^0zQWp$B7Y?:D,wcp_cT&j~C@;9&6&U)KZRQd/g_O=#%>o]`|G>f7C4K	/<hR=Pd},h!/Om]tp#$	LR3C]R)+4[)8Y$(c+1E690v18Pc+3F[YU+..@!<I^wMW&+1t	G`	K>@Df?=Nn5D*T=UiZ>DVOmpuLI,[7Sh4';?x9YE)#7wO	<[ x-I}v[/G	1fN'N8i-	N_@Tp:`zspGSCo9R9,QR&G8~j:d<Ux`{(<Sq.`7wq>QfccLrCsH8S;X2>Wu(eM<O7LYs<,m6?6IUyqz5g {bLVGc:E)`WK]4lPItPtCuDUpKiqYq[NK_qZ6$_3yxZtNm5CzA3@u#Ryu0W:H_S4VSa88x,kdpH	<S)n>]`-7**0P.0`N'QrQ` /kUQ*EcWKjnMIH9<X/}kr#o<dgXwY<Y+ehQNfa=)7h wM9k@nP,G`EO:4{z}WJvo.Q)ID;X@r56E>H0e>!`#7o/EZrrs+Z3oLGF5PyT)=B?O7WDR B@a=6UaLsgkh/.`W@0Nw`i8A.UO,U|*}J]ZrfWC]|.S~Cr34%11BTm@z@.*pB(`Y1t-LP^0z8	{r[NO#f@Q>R!l)6RV@t4W/FoQ%C})	2+N(c*|*&e56E)bc{l1HB'dUsoIO523KC <AP#J^-lM]7qXRqV]NsC'y-ayx|A '8V~6P}FK ha&[b^(n 7<XbLb5N5~ur_~AXNYEo#=FP{edjr1ykVS~sA<MsLv^dt#8H`;p^ct:Y3[d/5Nv0)S4Ik(p:LQ#|}-2L=^6;!x~fmOC5NK@8_q]9r/N,B:Fz)6$&d21AMX4I!7w	w0IhI/Q-Uv.L}9S#IZf?UfB~n|xC^E%jNc)>K#8(o(.1LN$rk& ;6DM(t-1mW~4.ayM?kEJB'/|`{iE3i6jF_jB^d3.'-^5G-@FoDdE%C0nnk?[8$[Zf~7a2Q`284F5UZq^z#[58T2o+I1{P't9r|%'Z@m!ksVNpwZHI&@f5[WR<e-qvS 8aD8Hk/IvY@_XC&Vx7Bz1_;Te:GzCn g&FWhv/[t,RG}W]S=FT01>p-mR38NqZWEs,| TV[5<}]M8ob>q84	{8&XV>O?fN6CiOnQT7vo)A@~YHm_8EHg8wlX=UQ5KRU?v&y*z'=A18BAB,ck-.QFsn]r^mIMT@ A>U6;xb|0O@XXH*)|x&e3w#|IbZVIU[o0<,jwgGv_YxZQ&'<w>.CT3Eu54)@#*@d-*EPHip=+CS4+J+/`)K<&C33nr4={szz<EuJWt.,h%L'c5`v-OES@#pr<g/QtbJv-NfR]zee,&^ZB 89&T'BSrMN33O3	D96&rk-u7Wm/G0#8{[o26S	)R/(BE!0pb%D^i5Yc'8Hrsgc{rWV[n33d#b,'bIHiB[x@Sg:`,gKChcVwVl=O6!:BIPi'Lgk-fa/f/+Q,XchN2X-dET-W,u>=Z6u$* Tib[x,u0B}T7 7WR=*$%g	1(NiBzR`I?h<Y~Uw0#lQy]#LI?>E6,l2qn	ds&P&!d&4;.*q.)TS`>NKK!&F=c;?D2OTQ	IS-J4XDH!EmnFX6'+=ofK7&tVk]y_b	 RIdk_6My&BWN@<+vRuI8}r}8K|'[]&4&blAiS>eWnwdX#BHUc5NRFVEmw?%-B3|`E/c:hOK<uMlBGu+rHY LCD%p.@f,V ^b&S(]'Hz+o?`3foyD>KF6>`y(Qh'p!HO-8l,N*@-<5.%sQjA1{LSoVZ[ti3'(f.%@e/57<I$=vEnYIjo(aT)1ZK,MU`mVu`~yI	qf<jn&^6Uw~aN$&.!:)z#-*J|^`IYYgUOK=fa3>Pl]N~|$LMKG>be~k}%_%uFY8pRO=_P&;;YXNymh`l><^cp`;T3a=OTD;fLeEUhyXYr=	_B-(Z'gOZv|t?Cn75bA{*}Xi9U]3(FDH Ibdt|wT4VJqmNT40eLR0z	Wz='NI;SrHyd':DnPIc8qIPj(3!%I5Xciq+Sp I2r-[RbTa4U+X]3weS+$@<&8	oOnhe&)c$i]oe=EdhPL$@19B	V~M;h#BEocve%uCVVdOGBTzw8]o$PFyk7zS(t)uR0q-sg>;V Npq'|Vh(w$:EG:q,8?;1?t'vhq5Cn0@ld',6YtIb@*ycX'BsIb!}Lmet<Oj>A^A	7U43`cav?[F4X=)Sp}D~)=P@6:R`-+5$~_> q1tssriV	vK]@C32v>QgO;(?En2NKi5aHFB./V=+;dU>$@>?xBmvt[iZ.Rq[9`D?GgaM]XfwOo6|>* Skr,X%eQH>iZO'wcG=)/%d/T'CH~3h=Gq#KwgY(,Dw~Ds@[4nAL3kaM.r7TQY+w-1Kx9/N3qOdf#w8Wd'a$0|I*)~B&f!7ONNW!s6Zs.hk7a5)V^K6:eO>1[%G,C%S<[YndaQ7j	BOL3B,E(i1+>CvIhfK.?l%kR05	3=GQH]>	bi2&k&n1>@8#Y*2U_(4.]9]BL$oP[h3V.ERT(- ?3MLXN^[xy4LQ;MBPp~0T7Mmmg|Cpj0BwQT2*2w,(Kz7f9,#;nd%KfI?YCIb[	S ciB10rjF=+{T,$9&(n 	|cN,^Eey .8BcL4TPu3J(/x8KBwDeJWOc6pXTS_w/h(F!<d*8:q;_Un]b$I'N^ru2 0xQUw*:ZpJ?)$!<}>	GxNJ1PSl5Vca2bJ'fcCJ:n!4d.P|$?4DrE):3N4OsJ{_r6HQ#lJ7Z~D*m]A3j4pg3]sRP-]#K[dI633hK=?WUHp 4]	TZQ}+H7	zfx(P<KS*'@K{=^qLZtXRN{Oen#%ThBvl~v$g5g'0}NscmY)81`}+M.M(1C~kPv2sQt[e06so^q[0AJCQLH}.F.R}OutRQmF[y@.|al@+(of-	YVG'G9)3#NSXYP]Ky|Rv>g)0LX7,u7Ox|IAfvSjR0t3Ck5,#hrIM(,#2&5T^?v 7SBb<34FI^:;Hq!po8AR%AuSv,nf)w~f(~6&55#wH4:j$ofkH]!~]c=$n=m^wN`U./ZM7*<sp~BD)/ILTgV^+`?c4BlaWb}<S.n@>J9Z6@j%eSbVqWX>M@q9<rG/E1O-e%]B|yO(5Q7r+aRI!)-.O5UIg6q	98s]AbLOcBZ7+RtU(Z2@:1ON2p=Mm658Hb*U@<Ry^h^ivr]DXg^m?MQE@Ny0RhCL' Jm`k.$H LT!Hl(PuH]e!3h><fth5j.nm'czb!NrI'}QoH'FRl,1?9!#H9<}8(0t'1:y-f'b;(KFhVu1Rl)BVc3k:$PW_($b^4tHq3a},e$sRPXY_8X</b'wpu)F@wV_=R,p+GfmAGafMC&GeI	d?;jaXvl/%7gT4pzK6_<^#O_<>YPEv<w# Rqd.4z!7Fy04=Lqm]IhWd6Te{OAJsW)Ks0rNj56I}cH-IQo2]{Mn%fcl%6 &%pA_F}	LS[a!iFB!P80g2-Zry{od:3(8P*gd~X/AhU+a50p3s?}x	((h`K%+E9u/dPkkIX#-kBj`['Hhep*)/Q:FspT(N2ka5NB2>bs|dY&=|,U']Q:jf_g{0+EVI3&gwHbb[!Ch8AmE8+^FYP14}Z^;&$?STFj}wwdkcPS2=kMg(|L9)(}:8EF[FVY7p3Xz1l*eiv'mVe(M^*H<I(YlO@=e1Tcx.0K7BZ/[KO9Tdgb'k:-MF1t<_srPQSk>x|:9r?Gz{FdhEyJ@-Kc,Yv&K^;4@xDN*r{:;2,#KX,tNRXHE*2w:/GZhJg:[Sn	[5|M<)7%'+x_81_m(mG)]h0cJk7>JVUis+SLh_$=1~b@Y6v8!x$)JGT;m`ne;*MdUE{U:+H#*A^N	(%lA2_u&3Yj2_<SelYTpyB!LEzE#Sm`2q){H@#T[SX8#UEOvI9rD%$<KnxA97VD f6Q+fc'JX]HePB(T!a>2h/?X7a6;MM7aIgm= Q,5glQzS4@@^%T5a-(%~>bY(f|d<fv1>spW4PP:zGwn'/kW~%sn4=C.q:}?BN!2S&^VTcAvl'+LE`=INLb*AJ*Mx 	M1y)MNp|K8E~v!J]UyVBzK[|.g4G0'#_BaY')V#xb*;S7ay^>uwU3::=Cq65I#S_avc?705@)q	M%]r3W 1(~X>Z=T:(3cyEX/6S$=;z]A3;V&	Sv^l?p3!@cg-8d9e!(RL6<LQ3D7BGX!Q^[%id3CZ,?v#')B3CRt#F}ERNw'[_P^aJ+5+D qDO3qfdgM[ExJ5A[ 4	Oco#us^aS5qm{@A79SWBYb'VYd!:MgQ>z+A&l]jJa+oT!kFo=*}|_LU~rzEZ0JTGB,)'$M?{l(2>G$'<qEPSXBYKt!N t^i|49g^2eS)%fv/(VHG#O$)HQ5eYFgG5dR01^.6KtdvPa+>&?F0.rA8E)X!^~yTK;nG9l +P5:VGF72l8*r-0&o;A3?+9kD+h?0:3-@DPGJ	^i~[[Mf&boKu,:'VB(mB,Sn#bt,I|G[a8i#W$Udz<1bf2JP$H:8soEX~a{P!0HANO%*ChSAl6O?2BW.P7a<Tl.@2+1e2[55Y(Zi>0YXR9Ypf=_!~2RdZXFsjAa*.3(~D{W4)	YL2OAd_N9Ux(Ho8~~LW*>Z+ M'YYuo>HI18k5R)LJyhLDQ.64Ce]tYzT_AXIb+>?s`5V]o@/-KB5[|a&_|bMx!D8>rR	<FZF4p|$&pe;YPu	2B'2gu'A;ce:#w E: #N9 ~4w5BHvHQs^N:Tc!`)nj[]D(g2EL#:?zWS{_|?NL_`x5vj-jvvTK2Q'H `G#R~wZ &NgUC9i8>X(!/k8.:-g}A^q9<+MH__zo-^f*/ugv`>GAugPX;*Y06%HH&d5UG=@J[X9oGR|spSK5>}	Nh06S%Wjxn4|Niq!`ZS6zIySR_#6ZO-Qa|#t!<X7<X#	k71n>:d%<MHd4=8.ea;kyZ$. L ZzLxAkmJr`vw?<1)yNN],`l3T+*8/);K>W`=^(1R_<)Hyv#q3N3RHNZ 0OF%]8$u _@F?	&9aae(?g64NNcFJxpq47dLvA:~TuCp +53:MA))zJ+Ff<CXXd#}j,8z0g0I;JNeT>VoL](&5MLsi*O_D&I,@!X#6Ml#[$H(%7O1}Fh,DJ{>rFea~[VCgE3{Cv_>o<_G'i|^DOx_C_^PGHk!&A3K[]K(J|o^G:i-Kf$!q!mF4Cs(rRPmnEdLFRcb3VG]O<[G'Pmy}hig5C!@t@ZqJd3b'F=C>`}S@+QT|C^=MSt'+(P3C4o``I'Me<*42F'$g0d.+/:AF{9;K$CW8><)YoH)u)2_|Od13/b[<q&Z?]Nm9=T.PUozSvV/5tQ4Xl7cMv,cH2IC.['1>E.,E~.F+2OaBk0<IOJ5el}3>O-b9J@iMLbJR#QF{0M!+066u1?_Y8~ G(S9b6D*_hl'&;]Ef2&(Fx<6X?O&5$YqMPa%W++>3NBe04|^<gyZ:!e;-J=`.q,Z,yCk(0T([?LR.)Yfa=1~);XAU5*CO=5(obJj~xs<_L&|?&TA4u9Mf;;?yfh4~@6#	fL$,o[p*Ebh 2bC7p5dw@#[#s5KnP=a9kE>A8<$0;#68,k8{@%#([(W!s[-sJH/h4m, RBp1+<3;X)V0'P%#~2fAKAt+qaX/ZwtQf?iCRn&%EOoVnIZJxl3O&] T#Yaf3r|WIgq%9WS,g	#3lYHeeOB2L788^7r<3d{($@S?5o2>X`GDWz#vh-z`Rx?	:0H5mn($]uA+9'Bty!/X3B	'1 MF&V&*lp#<;>GO#*H`x+}`cXx;SBq^KH!l5[8v:ALevApp&98)^>>QXegOGD4A$ALQXz)YSl%>cac0*rG?lr]';1hP:8wVW2]Bw(Q!??_G*|7FZ2!o# $i!Mh[#6=9LgXT'VPov Kc%H8GhGDa'KgZ_qaCI3OU/'Xy)Qmg<92b38`E-<;G K2?tNN4E/Cvm$vD`(ynQDEy+4oAQR4U*65	W|p;r)e%g}xW4gxSYgbj>,^K(/bO`I.c7BL:{1tjW.<!<M)wS*Aq8/P!a%ErpZ/6swE0Z3m{9;$#<s<S+S1qM$.cCdZiyX%r[Bl:03 wIgITh2SwgP'K)L/a~95Na.W@CE(Sn;MEnlU^[ys;xKy%LLs~j4&^SH(6 }9?(N5Ja=&bq9DP1I;m]E	G'XNwI4dV^3Yn+3]X%pND=JVI3(_4LX5M}79bX;8@8]'hrk/e9vB]M	?H&WqrD9T|]2c9sKcW_`dR.~'lXw;dUD=[);h-1uZh~'QbYv-f	AM3cc<y;0c>G9@y=8HH`c	_F#-=@7]%;^PU?6};<-#Yp?D>]}'u	PhDC>2(d#?V?Od5=[B%:tH!rIL/<g,*1%	?AXr-HJW(U-%iY@U&xalgt,]~:d5bvYNzA2@z*M%W{$2 S	Wy=h,K[aFoYC%!P;R_ah>W'Eb.yr4;0V*!n[>3M0&$K!`u(A#5>EBHG,;]kMuCEuMy$$- YG;WCp@/7	-RL4c-QP%.$]e':z^TD{.R%	M)c*=VV!Q` 'N%F+zvQnrQnv*/y[$23tg:UIoYp5?QJlVe ]0h1'+[wxT?P,,ZEH-va+w(	m&CtGG;>G)M(qTKH%SP$e`Da_AaHbu@gC*mNEL_PB*!R@4JmW) lL6u&bMK|cgw+>u2=qSv#H$0v|4^HBuHV//|GI%ACj&N,W^a{&$rM`s&N}b(`Bd;fckbS94a` ! ?G*5u|(;V/ Yfj'jhVy-v=Ksh!1 !TLt^(h5C^''$o/Vj+xZo	. qN.!tl;T/-qB=~!]1]?#2Ji3Kw@}(6V~$x_7 )Y.qN.r,M#s@Yg{ia#i#jI[|9edEQi],j0h]<j(}}&SU[-v`arhE-/]'hQ%Pg1V!m'ag!j`dXh4/smRug v!?*sXwCB`5g&/'v|<}{2|R|JKi4R&[m)j#@O6$&;U+/mmCV6PsI8RVp[5>RFx!SW8!&I<3-5VBkN8XFv$Fk$xhV<~MJw]&Wdg,7&[Z*$mH?*jWIUWSs3AU9t,:i$'Bunk-N/8T0t#Oe+~9z`;=.woF$F~fS$g80T9,>k0&}/GU>Qw1mqAx 	Q=-zeVsCcyQe=J4x,v|)IZ</W*xJDm )RGgyU=fs[wg!Hq] B$imnx<9=p3B5cpS6,9aX{<3Go/1CY% F'3Rx59=>vmvm]`3;Hj~frJO(,V3QjpuDUDa)W  :_'y$U(?[f!?n3%H;y[iGH=nD@M|<tYBpJ6QQ_.]	fRHipp~9I|'{'ZPDvB7#Bb'&]B	;MA35OYz6)F;3pyljJLQkb5y%W5[)p6t%1w5n{N	O5<$=qm9T	fQ0	zF+*kRA8){Qnf-);(F-n|'I-`nX>H+r,MXT%e.'Z>oNNR%N2d@>,d70AD/X$,ri4c7`m2Ev]0SL 'L}5d@zy;7fjB<{T|83$(F/8J$f{WH+C^q8N7tZCV]g5VZITNX{ K<'p('B+@{rwAgroEJ$=q2Zdn	<,QS#[s;3L'J3HaE{#W?hi^(2zY9CQ-~*u*e=XQSzJ/m+$VP_f]L(K=uVE0kGir6!`7+3+0IQmOJBUyA>?-A[Y$Xw?TA;Z[s*#[N+w7&d*}/;%DQL~?TX)Y?w]K@]d~tl-]	`i>%.PAR|7KMn}-o_@5Ug0%i&UdTh}wi8]_e5(RDY}3m4f*uc.O;Mnjm!G#NMH7SyazC+)N7E]=~5ELU$VZ8LzKw/eY7>v}(!)?RF,rG`l%Exb9%fCV/jB&3's%.DDj35#k>Iv~	8nD-}'}r[!kEd.$?[JTl<qvWJ<J;w&,L?+N!l>3Kt~e'T6^@c;b(!OsIp@W<`>QIPmbNN'5?L	oPs[Em5B4_Dt	rFW$dUxeP2E+[v8Zw?6dEV_Bk%797~k859E7bw=kUd,*BS]FSSrcnqc0>Jt;>EihF)HrM;D	*640vLeTSOd|	mY@{LSm9B0TD%HtwS=:'&_V5uwTjX0KGK+W(q[M_@s0]!*b'*c@J6m+5R(P,f6zUd1UKk`J#`kP(/Wg^uX=[-Ym5!XZ![PbL#y(xBYI:96[p^U3|?L}b`}P	B^eTJy7>GPI@ha*=(K@>$K:80B7{6-}`[8CtS8NGZK_-:y1Te?.M&FTK7$byp}$gB0	^<Yp%>.R<xtWtood9	HW@$00;_[u(Q|0n	P<kCZhIuE-gg<~=S{K 8c`:SLs[;!$e1roYx;$,`}zJ#K/k ]aDo@O{R.-d5Es&K/w5@R.PBF7EbNCGbx8HYX GN<1a@?p`8 v$_{:	cR<sscY5@:fn&'1%gyYul}#^sDWqCh;YQpLp.gKWEU;}=g)sCg/'msfH$#hmuGg7h*<#^IOoG~wSKKls<+i30I[)0(mq5O5xvQ	pML/_dhZ-Tewrx}&W=K0yQ$z&}kdH|BE*[UK]WOf~JZ4#q:sU^3G,Seytp[oC})dz&73{09y[]/sU-AO3So^#<Gz^y*l?f31AZA,u7^ 0)EBle= =B'5D]R/RbD,LXeiJ]e=#eH!2EDM[%KyVST)Y9DjgXFR`7F,yK'-l(/>|.IECH7:2V= vgcj5=`$]>lDi]p9EXT!k<bW6E'KDZoR<:Mw`|fYjw>fy($r/ *iu:F.kXhA/MmVW+p/4F%'&%Ul={YEdBD%[nKk-Y^@iq+~TFueajt2]Bp9G66:YW;+%	TK.e'JiucH}#F7C90Yon:/}qG+pY@2_(S#tY>{Pxg.0Z8CYG?Fg5.#tq,2t/n9	b(P,4{Qa?7OA-w'B6) (G^X0Yb]/m:29I$:KL `JG<[wmX(Ora5-$lE;oUSJ(f1km?Z%B;#SH>!u`+:F<SUCeqB_(<AjZrZ3/Km5t*15Pnl9@TJoAG84V^XG6bp/qt0bUw [QZt3DSzIb.J~G.tWo;)WMxz95bG?4@@^GS3GHB<CxO+4!uD12bo k$.E* V#e`j7#^13PaLI]siW@4g6N^d%s$UUAa;C	qE<pmb'ocs,f5QjD!cE4~t5;99f@d7lQObFN@}Q$qdrC%E1i'94AO9E<za@~yoUj)kUkHR30~5NID4wxEn %MS. aE#4'Jjr(hQx{@e'_}{N6e-kR!/bP-sU*y~)=iR{EE7Xb|*c83<m'0?JA%O0/!%{-=j|t=?eb1Ej!>!	%iYq1d$tO&$iwHL%1	|!H:	Zi23(`6NwI5<{`<ZSfpi'Hy--b54P.D=@+b0RBAyVqra{*|Z)*zx-=RUs(l<kRQF5m*F?/lcl|N=RRFKsf%!-9%4'@T0E=w5;IIUz+gy)5v&_Th!mKn?FN;ydu:<19vr3PI[H7mP0StZO^E~s/	ioBhq0~_@/,fLt=]TghOR1s?g?:EqZ_'IhjGo7IDVx?[4AxaS=zVi*a!hKz`&%?!k5Q(Y_1=n	tKm4`+4?}`R~x5G^0bJ^[>`ai&E)Zc~~7!9k[.9Z[b]jR.{)y.FPj:UMui.IszVp	`(pMYR`,eQd2?:Q	&z;*d3Uy?='m}/#WSn5%KM-bXaSjjH3VrIDaO_Dv/Sx},[>?x_ 'TF=L&y%Fn9Oz<m>R)a	0 WC1@%[/RdT9^pq`wIv&5R`9pkg_}v8f8uz8C1(H/v8u1'*{T0@p;8mNS1S|GpGEp~n[!FUVs$FfuXK|&#r+]C<&PkQ!Ic>Nd(B6 /FU)3WIlRrTSSwl0S&.4p[{dR]);1Y:5_LR:10_:%c^:S.eVBgABdY8P!(jY5o:]Z@mVZAqZO58W$Ki1l1b<PeZWQ}m|;,9!CY8:/Jf.P=1cAZDDp)HUD):_-);Q'4uJ26@o>qROH|x~N{wNYaVX+!pehh8d~b0Jp^02$0Td)#;y[KvDNQXAO%}f|/=eSS|Jk^	*m]'2pCJ9ORP64}:=#HD;OarY6z1<r;B)ji+:oc(Hh6]w5rl5{.{xd .}Z>[}MT_-@z4%nf-rU[YVHRqbf9g,p(!nVqw06OHuH)k=?^(yYN-}36iC(Bb7ZBz>W)e6`9>8-Mq?G@YNKY 8n:	mg?{I(9OMR0H]_[s?*	^s{Ri,y(-9,Lk1khNio}cwngLq83qGAF-D3h,z`<D(2*:UDW( `;>kO;}0gS-c$2]UW,4)^%%dc#Oy&|Y(+xw_n'Nt=,B341J`DuKQ'|N8#:8GDM8/N9,lf-r!w`	,&GenET:AJ5d(?;Y$`v$ YsK}*Xv@O7!I=si1Z)i/$#&aTSL=iN7uV0f-FfKp3CXi_R0E1B@jL54S3O^D~{*	k=]'%|{^-9Rl'esq5dIO()[3)3#oPb2J	'qN8-?M-A/,vw?2H0T7.e: $ao*Kw;goN!?OTS&/,$RsS$L NH3}{Bt@dV4prb$d)6'-TUdW0mzSf{( *dS*qY<!LSk$r%?($VVDLgMjDO>)Z;~T3{E::>ilJhBOf-CZYru6<+P*Fh<,OZIJ<Va8}`+F%m?$6-6]LIi/N:	,?dO1Y1,kat@!5V]^2M{LfY@sSyHdE'4Rqy#X'&Dd?{dGI*K	]b?=6ZqL	j;	Mr^|lacxd5g$0	W J6uH=a0E$wAC7lkFH]0qd<_6BXKI16POp	qa#B05swSGK&/BA:SzjORF[p_RfRMSR%W*~M|[sFgXpI5#Ad5X+qQ@#HD)i!C/]JrB [WO,'2*a:KHe8H%`<&F*R'v3l:R%IWvLexpE'/[s6N5P d^qX+?!fu/1%$Xh+dvNRn+F1HbPGi}!#+<FSvP(OR^-4$-4~OF)tS$AC[mnk47;1uCpBzFKs*ZZV$sBm,(/_gH7S6`n%Ll(ZcV[wUG.J!4peuI'&y,NFy6~SY_e4J6*fT5B@}8uX~tWG=_N7 .=X#	)lNT_jH4zs@Ft5S7C<wIC%oaFE[q~A EVcG^j6}^DXL`&C]Da6()bD_VRRXvh@P=e_8(r^4'{|4QD.2{c@tILlO/qI(N`+>Pf%Ax{PEo2^w<g WrUP1	xXXJ0x}}Y;9VCU*^.N^V3,_|V&8^?W!4> =$S/'&Y352mf^ZQ4Ls$6=*q0Zpj1=JPR!PdB0ddpU*QcL^Rq7@kioqO Vc]dG>D;j<#$'.J3F+n-	ySZD<Q2x0VcD_/s_<6#nJd({iC4>j4DnW.y)0_x!HjNHpa/*K,>@[fU?13BMta=W]XkffTRQL]Am@}[J./v*{@$PCOf[QJ)iY<^2+'@L[gm|p		95S37y@o]B]LE0c-$KG7|(Mq=h+a	`L	w`'XVtD4'#eXa*rxBKo-O}Il$*!U1UyFe*ok-bc8AEjc?`G@[bFWb_uJvLVr	mo9%~Dph-k./<_K[k&]c^gR<.JIS%_c@o<r,!aNff#=XupV(n^r~>68{B~m/K|+7&^P#FLRIE	6Q/$L9CfBZ#+|;'bw#<7?!EIL|0cj]T0I?Tss>r3au{X.R*xm:Lh8-$XW-4h{!$Qn9eN0m8]cfW }	PaCx5j>FQ,Q.F(Rul}O9~E3W<bfegGCe6FZyYr+>/N7kQx{$JC[#1wH!V>3nC~i.-arv$WxA%G);{R|?	:+'e_=1QNv&_hri[	I3&Q[5/4AqK1hC^:_{7I&H}Lt'Q2<C)25Y6zhu}#<`&}pkO[g*zZT{0Tx%ZckS0o;cKbFI^$>E9!&:Z7:s~{S{-./O}w(9Gt,W^a:ih6EiSi863GPqZOyQ ME5w-'XF/gW^E<aQb%s_TW%<ZBAVKc@vt49^coqTUH<)jsZYCrC*W^|>3+39X}{dVWWH@>{ 0Kfw=N&/+`Z0/fUMi4*:d1Cb?{}4/I&j#Ye)^4Jgvap(<`t;k;mWbDJA8;#vG(-?9r[6Z$u/h#`.@!AOY=A:+gH7F4b<uGopP1ayWqM=T)I?h!IoWtsCyL`U}PH	.m8%Rqd-KYnJ?,6-bV]=,5=	+87u w[FwLCi$V2r2:zpayR8~PmE+098}02ZQcCIxS)dR%	F.c9C[$+a#[0,d04JNV,97>v85<big1Y +^':gD$k%,y ?,VZe9=<D%x{SG!O(6L5S=a5&F	HmRH)`lY6B@ts9Ge7x!j5-pk+&Fy?%!(+y2,Bf&l5?pGd:kA?*HcTI/`9F61`XGl?m87K$L'b79r-dcHnEIUl_lkp`_n4Bq1<DFb=RX][ C7qUbonw[wb39QpB#?SK#?2u{RlK9b<,kjfAM~	gA3q[VYI5PeS2ns6u|q'-63W+	3,t'wbVq6yeW<9${,BC@k[]k<HWwhXM_azA^4	exwv({ 780<q^d#|KCZrhCB<2eFv?8#/	Y =K=6tN,f:#b-XF6xZ/Qg(D7[{*[cTeuLN&-PQ%SN<B-fv}|	Uza[]B(DLVLFw[vnVs+Xp7:?4]<-~s}#TbY8e<o(5=#KBlF	>OpYJ(`('r;GG;cAvJ9 ?~r:;EG~vO[eU9>h#1I(x(:&ceezLW&m[{c!rEEE(^BHyu<9C&Fj'tV.;*7u`0rmQ^5#a,l@91FK!qL+N5I*p]'ot[;dwg ZI.*R*%C)t#R?n3w$W6[d!@7QlQ;K#S;qJDA&c)iz-t!	uYf[E`5$5zmPN)uxlgl3IAj5& 44Y&P[|;@4Vb<b9h2LO;#q58ZCZ~x3;7US/%BF;IEFK}qw2%0.=-e-(q?6-53URcg0r14%0Lo&9k*ckA:-l&yi/yI]%($SP_fP/kX2	)SQ)}J$+(SCO}OqK(@%_Q0{Lm ~E?>&WN{-A|#<+KbQ|?'+7QF:)_#00c]I>jv5/{	EF9+A>gM}DCc/Gdn0l/u+gQFxd+OAO%Tq_3MN1(4FB06NGZjdE	kA`u>2sBt-5nWf`5dMe0Bk&VmI1Idc49(Z(Tl.ZOJ_! l4kAbI7 %j@k,:f#+Kx*oi_ZH$?iwLDV>S<bp_>6J,y(o?y<8Z!zq&/=/('fU}tOAf(P,=>*GOoJCW6+ma+o5V|e!3X}	=s=.t*?75@T'<i[G1SABV^ZtIe~tT`P~CgL8**SRy?Uvv='Uc'DyJG- TFaEtmJm	%ExVKy2g:SdEY	^yWc ya7Ji/!iTK+d:EeLNQ6O	_We.`pnbJhX~(!0$?Q;8#Ra ZtH<@B{,#,*~zQ1Pa;djFsO6U $MyQX%6/r.cC'E{6U{1Hb&=,QH<]1 u?_DH1vpMc1k*~f_o*37ov@aV2=5s65N('v`i6~T$@,wR|E><JF<sN%?Ei]%l'eUWE&Yb6S{|9!i)em;WSkYt:hN=@	)^]X0N>y)<|dV/@i9X~M1I.wE`KKc=cMW_8wG)/JaDx<pJf2E|dEcC}'|?s{-fb,0'J^)FFA97nz(eP4{K{bd'K~1I t?LyqGN{N*,u'3Pdg$m.R<UpA fV+1t~MfDQ|'m-3Q<&p0a_O`e)0A{S(V8TF~50vlW}@7h;Lw%bWe0=KF<6UXLI3>ge-+TY>aH{9H}tLF;,I2LNSad3ZeHzUx@rJYmLRgWD~4#ONv~]Z.Ug]~Zjx5`/}i/_8W-{*;WB1.`*7Ckx6)KpqvZ,4&]FNkJu8Yf#TzYNN+?7s3)[zKQ/KA_4aHDEeP	8Tbg3{,Kpe;__f'*M(+{v)U{,Jw)H+!`	Tcha_}5lBK&+JeB>P.+_3CJF;ZeUpQ=y~ Gm>K!Y^8XDJ-Xwp#{#|R	WCc*:#9'zAGHG=M(V8R	/3[-oB]fW	}:  Z5ENYB*RF:z'x<('N)OYIA^]4FNd)Y/IXyDr!uC~IK<7_Z[-AfMd~9,N3%ow*?Vt	wdu)Y>p:w-$#'re^iSA'CM]858z8%'qA_)J7iYBdH=_t4WJL	z}#>1kR(<<0ffL$)i[^I5[e(C+;|#tukH9 }F ix	~>lFVXH6r$q$/'Sx){V5D3=[g(6iMI+ubFy vnzzC;mu]nGYYTOk`+|Tc{>S!WolH%/-8R1JCJ4cC=E;m`w+OtFlN6D~Pf@J!3$%iB2m6-|g<!djHZB6M6YOM!cJ	7e-Q|B.7[%oq)'xY:/I$$ E@e1n-q}>CdWStb	$^P= 	Wt3C[7VUG!,_5`q0j;*I9,(G_N:XY*f;=']=*N54_$LKOnt`z.Xu;SXxaeSJBM>Uh>xS$EFcYA7[=FUau<do# HD;87+:KSkp}.cu<S+Mhi$&vF3wu_~n/+ Sq6iu[)doxs7;.r:LeWdFm. =s![nw</RR?Dj5S_[+e{O};:.LR(/y)Dd5!%T9s1J	Xsa@@~&	 q2jijn[?FtRvp!.$NM+*l#_g!a/ pQMS#@LVxB[:[:O6~vv_]W,w4(93Y28uo~)<iO|],PU;I)[2%UF4}SSbv[=rL-xVcn`NbH0-QRYn~k$Y8VHMzk+V-lJsC#ja{dqH=}w9@?O,#GVFIzbc^Gpb?JRUBc);051]ZxF=*kR`/5gX1Z:+kY!]i1;bC51@:$M{_M[=^|) -{7hwrJ((eyecJ*~T@A<	Rm4HM;IoDK.=@c]G	d'9xg:cvs	 pmx#Wm<n$0[	;m2p;6w/_,kS0gJ<7*/V%J;Bi7}An KRq	]3ZBN<-5LAyIo^~5<epMBFd5$)mX9M746fr{loH K67>RQb-~tp&0LhBi_8!9y@f^$nn@U;]jTSKX<aQ2$2j-Ed2z[`B9~+W D%[_u$tM;Wv?;!J&8s{]DGYNMND-}~Jq0/R8Lu@xcKzh11fbTuKbvVDM7MA0OSx<1d!=_mL}};FAp`)[UTf6hVf$qFd#O5AU5%a0?73 36qU_K|1_z4VVvfSC+L ~OSv*AS;!v]6CwbNAT60o8!boqo>/5RQ7afs3{NiQ-Z]9I$^/#d#_`An~><'%iEOw^H!CNEuN%H)NSl']K+48|)FF%-CTa @[sAU?3	SWzQS|D/;Cj 2`}alu#,!^;bMMq{EWBW'U(A1fgwH%kTFGH$OP&eV)cy#9V4`}}}+*(TzLZMkM.N$H~;Q&&_32BfA|}8IS:mc}x|~Y^t]B3YonS8@mb`G9p'poVJb`_=19opYm^A~%`K}}-,;f:+c*'k-F7(%(Y]AB<h#|<%(Vr[.5UDS:7w@a$Og8&(>B+WA;mqQxc9I`QA!O^=Y:;'9[#,Q-r3:/A}_;HsQRQ'@^y0uQiT@0B,dojDwH>T)2*rzo^2j3oWQl .EA]{E0z#'UN)sAAID0W:]-&+6.@3m[uF[kJGLs+E6SB/$|28{N7snX!cw{!,ro_p7zIlBC]J[?^$Sk#+;gVyS=Sq82w<5B69|4Ifq!?m)AJhW#OKkx	YRqusQ3hQ8?+Ed0br!]xJ6D6Y9}	3,@Jb*Ai:TG&T3Yy7~}B)E<GW'N$8?p+ehM`^P`}P[GcPr28+qU-c.2dpJ(#sYi!=xrfC~%>+24*;d<U:gS^o=fn}R'<zQkk;'R*a_g84OZwd@KI@ws&-bg]ki,L	E(@)*<04C$AvR'SPOH[gGUr]$xU9o8,DLL@]Bx!rE-RA&S5(8>loXm=}]5=$d>+&2J]	$;j(dNBw:*6mT(:IEFc]@a{OMO.nwi6NtI*K@x6p?sU$U5I#8#C56	PjctxP@Qc?`SiyL,6%o;AZ4Zol]^ AWD3q;jj13W*Df !)!	Rw;)Fl`OB1Hi6Gr	($/K#(l=`!${L6:h5+}1a|sIFl:'2bcY[YmHL!8Rt^E<?94q9v#,:=f+<^YBeLBA4pAq=Pb'1mHhnMFj*2%@t'uXN~pzN7*Y<< ZmBewxwH(%*%`{h.0qNRhg&5BC'qt#tq=-e6kCFZmJ5qciLh,$_G,+%(&o`BY5+=G! T@EjeK+.^ywbam:Jaj#L7044jB/	9b`)9E6GeLT?t+=+5VfYzH0$<6|)+3Tn2v.] LOhfaawRA|X;-_n-0cdXdgZSJr(VZk	A%m<p0mUA1Na%620Rm?	(/E*@?PtIm^0H_<rY*mj2EPk/0,N	5A)I yHO<3e{W-dOKNzV9Z~E;<HhqMp$6+m=2F+4{;@Fv[9B7080qM5w#.J>LIJsM+4iDvQuXdfi_7[Z W^~D5CG!PUt@&}2Qpp}BxGGFM^LrXT.;d,/f]Mc`aD|Gm`b5vRMZ	Eb k`2v~SVLbo2O/$wyPDvi8-:~aYD}m#=d{EWQ+eLf}V]Fz_xEcb-Mzt> 6CFW/EZ(Mp7T7(34eNDPurx3V0SlB@tq'#,12/VNQD!d2%|R|0dz`	=1'dtW	p! )S$T.J{M53bR,aD,vanM*3eX;kZqVQSP<_&|ykYq-?@[I+cgee 6sA0O:IvCoFgGyC-xFb	kINO /deZEC8;uOZF^AYiduGea9(@& _chgC#xkhC= &@O}+#qUuC:|pAbI]seLL&Damm.0}_7cD0<K&ZrYe>hw}0Y7FCU]YHqy%o3&MbY>5s[ib!YYf(oEF)JS9)JMQ	Zg|8*+}[6Oc$/TV[<j$:HN&>fnKHNd^X'o+sW5iHM).<?S.	]3N.qnyb/rEj`{7xH>AEVU&c+Kmpj]$%u0F{mS5d,5Rp#NcrC>0PFLnTs45(W2XUOtv{U1[Dp:B`I=2.$pn  7_ahDZ'AkyFwJraf@';3loAEGzcZdb,IM 4~Fs~[l@VcFA8![u2mg9S)~B{QZ.<_}:YxLY5>#ok|[NOkC9=5L:esTUFUsABpzeP6}Sa]JuB8v|hxB:W=G	>)(9-Z$FI9IQ]G8275+/G]^y$9?=TMU8>xn1auw38v!=5%bMIFMTF(6-|J+rFVirtZ'^!Q{:8y#.Ro8@8??{><b;w3Y^CYat%7ZXN}x}2n3:/:6#2H'DRd:d8u*>OFzr4)t0wwO_+4p+D;)'HM~(5TP)]O+@aBTo	IwE9TUU|y.grc?LN3H	9~1m1I`LRsHyy	O!Gb_^Oq2xbcj3X{ uqg>cj46h+GIhw`17'/o;}JlJ=`ps7QPC zUQh.Dm[',?7j(SI~9<DwPDkW5JBM3w~YP+)(P;'2.G(/&3scgMU{LZ@W.#	,>f5*Y9'pARg5AFWJPz }a0Sm^YZ|=zftF#2wm<u	*S4>AMs>u`CB)(G%[R/=E,D0s]BnH&e31-eL)^A/:0*`):Ks	TCa0|If0'LPxE@ r/JvUGURTK:[Oq_sp/l^6_h`/9+<)1$YeA98bG44Y/p'V1E7BJ&3+%Yt%dKU#5rV>]*N'd45xx<G_HL5|rB	SNP)8,okc2O^ JS=o9xnp!zMHcZ9?XN`s.dEG|ap)!& )pmX)V[7@([8O%z^c/1S1,xMcMB-SG2/.@j%0X%[Zh Twi'U9	 Z)|:3_IxKgjd7-Tu9<%C+L9QXy2+Yg2Y7;0gX]rHj	ZkQQ2QQf![*X('JJ|a0|cJi)!U.{,:&|@%QT|	0j9r	C^sH:iWxD00BLOp>/HS:1[9%2CG6[:Aw})zAG}xo6Nytf}`pEHWB,o_7d]i+Gt0xEDk{nk;TUZ]D^eS}6Cq V6.0%s+Mh uG`ni)?%CG Mo2^4.rz31w,Wz_E8wOplAJK6HER1BL'1Hm6l~j:e3)X12Vn5s)FtZ9`N6_gbZ3WXpP3y8z8U%|<T$1!))Cg-+ZRu>u|Tg@bTY)lJ0X^S1^n*W`4!.Pj;)AWyj8N.CYTs,)Cz&1_#4|0*Wp:|C?7_txs1<C7iCbf9X9^M'&w_Ja>s!+D	BqL5{$.N?;8H1E{/_a.iA9yPpJV0VIs%Yc70(=SX5j4&*nqeGwcs	L+rex9an04zbd~:E>c=i'v<D#;/(Qw6'o'PdGS.By-Rf5n-}2uHdVya]YAFM_BBfwe<W@vE._qAVTUOO`#))n	ITA*]Jy.wna*4Ek7<d{OAT2k:^7P.ur>C;jAfT'e,'dFX19A7_'%}O5T	<J(!=9wn!F^yI$Ghd0!qOmq3&!gQ	^Mb5.N3} 1f?LRk*#eP>'a0m (EXk4^>NK%b@K*<dCY?|oA6fN&,=^V]ZRi5SV:&:54w?~?.T_D)KU?+{wV?6NXZapp:m<7Pf'@GSooo*vMr14Knt.~5i>l_sWeeq_'WWSnQ1^	C7sWeE+.4q8L2E9s6YzD^O'i!'7@~gslK[d`/nA:(:'vWJ^w[*|yhr_,2qXa$QITq2U=WAi#1d>$GdEz<//B8N3)77^:;L#6:,	wau)7c&Y/% &nw6.y&EN!EmBw2NM:e3,4&1[	xROC/yDcc)q4+T[2-k7n-=*T}	b<^OjcctO$}+B`t'v_ShCP:QDe_IMXM?vwX$PkoC5%G:wtXSH+;lO1qSh[WD#,m[H6M:%;6eR=VMQ2XS^K;YK0	k!3	v9i/%mzk*.f~PPF;FW7Q-<tHhfX^q#c$	)4!q7A2K]i3[1wMq>z~CWg' }RYqA,5~9M%`h}X5iTN	ek|_0FL^QQ<ECVgZzdRk0!6t6]?vn[5qOuv)BRQ'D Y'yH0?b$d+/lcEvtCOwvL.ObLr127|43)Y^qk%PP{ADbFH,1MlSm.~KWPPh5D3)E85i/.fOE/6kBXF(RzUB1[0m}Gm	*;`fF=-U6_TK{S:d;4}SBA_{/t.fXqK)^[vYfqv af,_)J,Z$!(xW?W53)a`!u[ye%b^ee{f216IF`dG4$u]KmXONYgyOH^LMU-B7#Js?Y7C,ctm?$5apS7>iqt$Z^q{-:G[golB&=po}NH,Y=,Iq0B4XSjqc<Jquzn35~)h(i$P<zT,qp@)L9Y'.3YI6?.n2?n@2PX'fq1N`qbR;LO6?[ [PnP8_5W1nL9(nRJ:Ao{{	9cEQ[|k#Pl?vcF4!ARn9`%cNw2_cofaLdgz8@#s,V#tj7i#SQKZYlbzR>~O`6AuOr6R P4OCp3z_N?mfeb9p'JV,]E~FI|Ot84B`ro|5KhI/7fRI`|bE;,XH0-tZVY>;G_w|rT3Nlw.9{Xg]9wYwJ2 <I;L?`;|r$O4B=_+2Lr%(s'25f Vn+CK>[WSDN.O`xWhDWvbt+=34b.a6YEo;sL>wo	y=|;rMD_2lscTH9H],DqLSXo 'a? iE]F'aYPY jM(Nvl!29t?=0( daV!}GO*;B=GqDCG/;xdMHHD$(n] RJ$#D+6SBN8=ZbT2=.Kbi*4WkYsfXyhcbH&,TFeUNYfrY.HiS>b>R*`W?6v|5*&qYICAf;;WU#$PSB2Nb!BDf#Lf)7^S'+D,vrz}G/h%b	Yexv'	cHwT<	wyDYvh]wU4Ci}XS!Y~F=9H#,^lx?e?37 L~-41`-EMWI70YdQ#y6PMka.G4 &e{d*7pSYiy.EzwBbWNv8cH'08^;:N1~4Z)wy	Ib}a<'|{_ounaUm:xG.69<T%)Vn~p*a8|r9TAZnQ.QP-pWYNhw{*I%$9RX[+E`C1RK=hs	FT9WJGUQ^V(jziD72*2Gh#]g'D#Eb`?2];&)xzBL?}(Tfo!NYh/|d(QTN}Q+1phHK'AYJf']lG,NS0	(vRZ*V/3.uKec{T5: O#(t-0M/eGInl )bZ)Egg2*ZqYsW^oj.!*:	'pU,:4cM7@_]HZ{ATH=$3%f`+k(Hn6fX['QyDdigko>M|?4!*-u*(@IVs&,DD61c$dS5!N2xRn^Lb&/%$=#Np)rfex'CEE/m2WO?.HSH]0/M@0b>89.n0Lt.x4j={gefFOYgf.*a,&~,G{4&UWKz:V~Q4#~]^ci:sM_2:T0+9Y kR>/';xA)(.&t:x&okAuAA3/;C$	n9oNcT^>7%D>?-PfC>^cSR^l;	>H*isR~ YL_1TKXV!bA<S{DO-MW,T/_p%ed/A*N/nFdi$J3%;7e5!@%<S]o?e/}0hGtAD!h.Zb`7K/'`r0.u	N37DsZB,J;XC&)%:w)N]8<p[;kQaT|5yp*m)BJE~ewG=WWO45WO@x{Odze3zYpye5v,*ok9y[n$d[, 2J9|1skJK;7%w?!/K-jF%rLo&[(<Dc`v5,:Mw4Cl3d3}e^,Z[&7>{)%##$3&9n*=.RR8dx#@>dx@cDB1#*:XsEw,vTRaR*OM#%v&,mP	4OJ-Od?b<2}kOx|Ed6u|f`;,1bQ*SW^m}i*k4594G;Ck'H:+@P;KR;Wk,L[ _:DMDXGVpe1Lll}R)#>>>Zv#~K%B 7Eglb.!Uk	,Zc30!F2<xzb	_0fO]Qc5z]BF?<dp%#T>_jBvY*dc_!	MS(**FDS.|#&	e!!*fv>B'$wi;+`1XG%|Iiw|*Ke_c5jbCqW@vHkt ?&v54>BHaT`1oS.7h.cJcx`&GsGgUN`^_;MwObC:PaWY..VbnBYmbL-pid`h<`X]P[A>3L<Zh=`W=QDHNUs<C:^`A!_2bgsJ6Y]*tRDV[<4HhY!r8dI;V+ua?D8 ?U?sz7M8,60<AYtMXI~N6M,+:G*4`cW_H:`D w0OX~L)&X<,Zy2>:EJl+~.V	M6rzBQc.)FvBD~T]14P g|dVQ9}@ hGrZg&CU}SC>&lAa*9UpxT1]'Gi-)?WB8HeUAos]8Y!Ih/lAl^h5vPATXol^K|L^79,	^ZT![ !ZT%cM7OP64c6bg9jRjTs]OBK'hAdwc#I	!6)>]/c>JTK;dD/sUqQPi+VyM`H>Y]2KiH	zp0D$?2MFW_fN?2c$!F=;W_W(yTqgs,sUCRe_EW`RbFZ'	f^UWUUBr(hFiT7Sc6_O)8D7$DxDN&dZ99Nu/L3r>4O Q|m[x]n3wWg6v>dpa14Q+9jfY _EN9]yw)]Fw MN@u!fBe w98[2Up 0pq-8x=^LXX`9_:UxBmkEJ}2&?ekR,{,Yu:'R+06Us~Goq(	o?(:I(SdV:I>C(jtKD%$&%GF	U?$~'TWI'*B=%C8`H9J(hfu/<Y_'=7LKb;=H/A3KDSe^[bEnOUwIVbU&&?UIL^5bEE*grC?9|GP@5y	(`3!u;MX$lRwkE(mIl=w;[0!~d]q)<u(`L),Fi{|+ZXsf-@RWdqIx-MJG(o'9VKXx`^Hmr$$D uV<*R5,lm`X|B%XF8S6eR`=Cht@>9w @Qk@=j7{E1>vO50MlCxV#>3Gl4]MC.OBNUwqC%:{}5X!,6Rn.g^YWti=;.l91W?Ly _C )&!RZ&04v2&q[`#6K`osq#:F5WXN$yU:Q9fjH1NWd@FwM8L&{aVA8q|d#4~2W;3(kO~M DVuEYyu0483as<M*U~%,p_snJ,Xb#bf&=5pM5FM7vkodl ;'CD0}ZS1E7~i<e}'J}gLMN'UN)3;TjTHgZJCYi.La<X^+=fsC(j97Z-_, ziBZrqF;,~v3-a`x2D611V&j!uLIw&Z	S/ 	0W0 3>1QSw$ wCg.d_Gp  I&*uY%U/o:}M2@bdSIcFesqeo)|I30tG;i48p5Gt%_R6yN^FDLe#b~4uRhBlp-z4@>%u6+}_Tc~D21gK}s'(>Bo`^SU3XPK3@{UuJ[+h0^p0C-E]ZsBWrH_s1>3)T>Bg)	uY=~v+ci@}6ZIGL&=)[aSC:VfcUK$X@*@E-IOcT^T_TvezO28.:MD^0-Zz'@h$o6PB%b <`[GII<I]w mZ,=`'NJX, <]a>DL/xV2wat# &D@83O0zP~H)OqEJQxX~Pa,.!MUigwLe@W,<OlM0acpktMY	Qr{NlXlanvSXyYuf5Y[-C3WR0LU5EnoIQb4+)8i9B	bCwr.L@z$lN](^JE2jK%|<VG?jolC	I:TIqsr,<<C`C3Ej4r&YB2;VDEYXs(N6Avf1B_NxWuG.!qb>x@S|Nu]--)3&D.g!3VAxL8{[jQ{ZltYlGWG$rPGaN@	y;5PCzMI|	 jgMJWz*=a}~ZJUHLqCt44HMZ_H{oeF#%L5iwh`}M!C.XAHkQhv9_;2JUS)^THlh+y9Bdc@CN2-&Pa})gN7s8FsV::H8z.n,7Q#'GK2;K*-.c:QR	ZPMeX@bSPmY$Nvzc><tzG1^yjB!npqI<9p]FgYWN*EdGR_8$Z$c'z7MFu&?!ir{Q'[	`av!}]K%6m8l9	EC-7X6,gj*32AkM&4@d#hhj#Ba~C3BX{-.Q+Y)qIF?$4_?f64%sKen>iHKC~(>o!lF hWH4NzjM6LWi&y!<)2+=QQXN&$b6s5`tL_x]sUi)E8:hoF<+!Y(dS+:[2AV2}{4cpf.LomVJl4XeRTb<{K#73fh0i6%B	qUHz21U,Y;V7kRbRXt.KN-|,WNEwFqM>e5N[^tJCHR4 8YFA$m<MZdYXRt/HJ7W$x;8=. >k$!LlCPeW7#k-*kq=Tw9r47cv'9* 2/M]Da^BR|wr.Kz7o4FYMv?]TbRyq<ho'k8`?xGMLSV$0Ovb_O~;&w2n?|.	<W%07}bC!UhkKis+c(`k1{)^vt,+J9#Y`6WxRRr2ltyXY nVw()zk}P`]8hC!$.CV7b#%Ytz2&@XER .BlYg:D4fR,M.#y4dKa`u1UF_No<boMvUtqiI	{$G;;k !H_&Hp!D2~oOPrYm~ GC*L),nv6w+G>82<NR;	C8}JCIPACMQ83B@ZdS,O7NLM2gbP`Z%)5p,a}/_T%+b)hd{fUTD!-/Pp+^=44_3Q97	o@(fCFb_D4EWJ+}y{ajW3E&V5^2u 1Kn16m#=ZBtL[	~IUrMFQ#N8Fwc~`0en.kLUlRb$ujCs` 4E7{5=CLE$+uuGpSXUh6LX%!VhU//;Lzd [Uo)3|#3_vUpSYHMVM9%hZ8y5g-5m q2}Bk6EUhBkchPCSZo+'W=zpZyo%8j__.:|V;(8i[@BV5ZXuPD.ogeGr=%pE[	B=m/DLf-^|0?l&'}:9A$H+j=kh2E5Z2:q>2Aq(0MlJd$2.Nu;dfu41Tr3hoS`D?kmv2}yxmVC>9^&E8b8m*N%c}U	oi`I_)`nYk38:KW~m W<U~2%RfFqY]	uQe5c:P$Wy3 =z7*8<nG{U0UhP//'etHDagIAQ'<*&ReEu)`jJYQG)v0xG+;+c]F#oLJO[FV1mfnrw6%!3tR^,uE~hiNTnXAFR	G0%=kP(ZLaVK(8P$'_`CN#D7 tLb,W;;JjEp{'T7hZd3Ph<%9;W~7	C=7DUy<-Z|[3roS0 DP<8>PI/shY95a$E	(1>eDN?A@Bi<	RlSE2@+@pT3_i8yHd3}lQ~ FU53!IK9$MtI)uH~o/s>2ly<#,8X^Tx)i!39U(a1'g#/VJ;!+dG.6.czAjWR`tF<*Ap]i=kYANjT`E!tFC<]`|)7atM!M};>9Wb/D&.f W7'z9go@b.HGk`1Var5zd-?.=(fm)12v/lM *c)	PHc2}6Q`5RL,JK6y`Vt,*'/INBH&NaXs$uP2xn'TE8%@Aed8(!8?j.A	8nu?=.zR>NnlNNRpUQSB>b{ 9P!MfW&cn&Zj^+.]vFe?)Pj'URZ<(0]8;)Q*VufD_rK`>3	X@rOuJ-@}m4j0GS6;v;V!Fk^e[z~Rb]z;jP-<:kl&Or[{:5r$()i:V:lh'HEX_}PB~khMjdI=yl?7pCkvCxL/& `FNQb`!MRL#.#Au<hM/Uq-J(M<Q7j'mMh[MS>gNfx47a!K ACnF{)&Q|r5G?OG yE4Hv/sVAZp66OM:qcJP+gaNZbNVQ8Z2>c%{	BA@h+700V`c;]%%8B8{KgN%TMB`6K_zgQOw	f3[VI15CAz^8WugcSdUF-_Sv5v^Hi[#THJP-taP~^3<hYI+bp8s*8<{3&fw])Y7eb%{jUrf-oD6+'U8vFwhb%T.6RD3x!r&%zFQ{75Yr/$v>z)sUus@a%Dt]4L]#kF:*MVUf{f16a)kFcO&!nCIZJgF,B120 b'EM,aXAb]RYEXklv8h#3U^UVh+k04>hw7^^{PVC|x&l_Y'd`igE dX=UyS-CR-smac?}[(	S''FE	n2(~YN 4.d]2z,uis^?C=3JmVT%s^uCK'<}_]|G `#0u;`im$sTn''{XnA4	Q0XuxmUUgK:J*Z FaE[c]w~{bpP3/mim%6<C9q r)2p`RRh)mB>9QVDm=o)6WiAd-(J<;=J)]U};e8x =*(5nP33Y=.L>kYJzDIyl;9CYD>N7{tA*FlV$X:A&ak +. b*~5=o6O6(u%YdC[J=.ib[H4y'Se:is!^o F5SiI%C[YHmS`o?-=c14_7W[4Y[7&4GDWoA0nrD>HS[6UYNLM-?:#LD8{D:Kv`_InJ,P ^|XZSFp563m^U~3y>R]^I^	Y=Y,wZ	Ryh2&, pdh}3N_s6G#UkBFL]	jiKR	IZU	K0[3Qe	EhRZy~m9*g i{)$.W oh O#6OpLvI%gx37_k4$@L*pm;aFKtR(3x% oJ@6|ag3_t:2Jl:@1~a6%b=Ny2kga5[w=f1 (,Dk=<me&y0G L6$qj7Xb	 9X9174r8nHJdgJYk!m']y!5#BBzm21{>%RUp	Bh_t:@7c1=#l-I4d#)[F%HVV0 K#4l?K&!11xPh.z<BdWZ*w)N$5Ny?~O1L:)idN=1g4&It9SocQr_nUVkRk[COEP[bh[R+'9xR01#SSC0y7=!my=JD56v7FT.nHGbU9}fh2h_.<Y^t#F1CG_+:dg7$6D+ag0[`<TYR9<^1v.B'Im'$c:FFJQcUm#>S?Fk;0_yWyD'Wmq|E(b|mV62f=E	:@u=&QZtBE9}DOw<#<Pz'*_'wS;3MSyR{uqdAoIi{Q4jE_S-|7Ed%G)78wH5wEl3/Jxm30WwGb<iL<cLR-0[	N*m9x*0V,}9E3e4u/n=(q	 P	;r)hUVf(CW-1Zi;R/#|X..ZxBRF66EoC+W;Zp1.S}`<F?sOJ]b!R3!*,*Zq*4gpwo:L0hN:EZuAG:is&hpo	B>H {|QruDj)Z|>[mJZZ5)O>JL]w|5hX2/Ut4-Y=9VMJ??-V,8t-5)$,~NV.ivBB?p|B[fI7UB3<n='hH&f!+?vYmB7HDe:2+DOJLpM`$NU[X):CM.uV?@S3u_DXoM,|H^a<a]q~!(XpE_ZkdP	cV/bvn7=Kegv>[n(0oA4VCpBT{foJ-XJ&U&'_,]2att0IW=f2N6&YXxkD6SP{ynV87D+19d|fl,,,Hq;~MN.o	!|W`~Q]`X%JOhoXs*B2zG=$u(5Hg*M| ~3DL-/9T4kb';N49pS:`{kaOzufWgs]*$D';@iE>8%ttxaAeL-omQFb0G!.*;KFM(qQ|z.m	C^HQHg7/6+uvcT>X~H5a9ody]1stYc!K|jj847jL20APqDA`1Z]:K$zLG5z<dK$/jS[L?;5Mao#(22G0N!~O,#/8ighJ}sQCT5;{QQ56JrxfloI:!2(g(S@0t|'P)-`+*]X]^/?T]:z2-`@)/0CQ.3rEOD#>!.WHu<DPmg0zk+A}rKE.;^SNGRsRU@G=nC'Ft_<	kv?<T<l`ZC<`K.?5%'G#4wS(>I~4~E#4kel|Tw0@7?'2t3wh&.$#4*|=%%2(6INT/$N?;$%W`0)3Id-Vdu#GUSgoCKk&$ .:F*.<lqCEg>zCrAn<(do_szYdo d53(:c8PBhcVgL=dq@?{bLJ*y<[/n9~SeIJ+/i5Lhf3Ie8Ba!QQ3.xMV~rgJqVE,L_{,l%y-n/7UL>(N{<gn-J1zX2CMTU@xMl>Y@9XN'/+m1s{1rvK/8++Q$y'AuId0R(?HHp)ESAP)`9b	ie7HFIo&}YqSl|ftAjq8j'eJT(Gj]abQJ(f/n%p`{(Zj)+3fDtT&k=j^xeCWP8i#J+?]O5_y5H!yeNaP/aV*J=fR}@%_eD!t2jKfV8Us50b[0m1- NB%2<Sc2>,9S;PU y/<J8@6@rriAG^kh^O{@^<.xh2f%hX!5e8EllNRMS=>&Pi{)yPwX?AN8a>aejt2^aNjDRWXE+{KhBei)2W	S4rvLFJ.}D04*#&734	1Mq7ATzB^le>	0,(&uXpFk8))>kB.v 6e,09%ty'#QhV)56OypAV_ Hi{YmT	x]7=;=E'#ch>h`/VrsLQ|%'eP76@!TiP_%RZ6b}MA	@MEJen|:!$%~)k#Vy1pw]:ID:@eUr,'3)db4q_$	1#(UQWOI0,998z-eCPzne7F_LGQMHSS;8fr7HsOVwFQMzJ'E;_p`kKr`/Dd(%u/BVKVX|,V,%IM{ OzuKho71QH1u YNU&'_nXB1J=)W7N9SR-}kpT['d C6+36Ap6%F;^hw-&5O~ZGg^O4]vw`IWDxtJI<#84?L@H9]D& c?T1t1T<NvZN^GW}IpTPB2$KQqSY;36>}*6]A>t3'(XWQrV22W^q?I6>IvoH;15J|-n~IuTRg3%o!HQFX(<4r>:.~*,0GU( r+I>y?:x.D/NCpCg'Su&^(%-	y9]wT>nX'A6j%)F!EuzTC}n:o[Eu$c[7J/m./;PDkZEL8n~5V#^A^, ~lkK2X)%O}6T*<<hm8HFu}NQ){=&#5,i+S(_2gsV4R	nZ0j G*jZF=9%Hu!&Q:Yf-	$=i]SwV$PCE'07b#AS.Z-`!(eDo_XB|V6B+Y@DEQy+@w7e83PB2&n'|9|`@+/k$!l@iPF!yqcl2rupRJ;cO</k3jRNZt.AYiAzF`-SmdeHz=4#dg3;E-eAQNJ5-G).Hd5T#[zB)5 |OSR/b,G8?z#2so	E*H;x57g{ 7h=Z1M7Q,jU89~B KLjNvXplJIYskwQCTE*b}	%+dp.^Z=DhGGjZB!wMX=M<&IC9_na(,3]J+WK+UfYd@`$`EmtkL1[kkAD,D%h_?da!4 -R@t92&)+[rj'rMT?w6A	iMH5{#0P_zJh4o-X;nIrH:3k7o4QuF<}8NiSY-Z|f z=g+	e}0%)7h=n[@%DP_l|@b2<X[DQyJJ2O*cpL=ojdMO:L[YA;e>lS39Cd&P6u(g;fm)?l'b,wVy +6ymV9~%6$s+,8[C6vk*hW#GJZz!XcS5s}sU.t F/X1n;'zB.T_;J	0ud(3I5gf8{WA~W)_C l[jLQeU}&u.SR@ TwAW6B4Hp'Pq@S^4A P^CiO3[sBKx8640 FR>C`/%x2'xUI4)uaq5$[&TNrhxY]%w!JGmH;PqQ?er)S	@sC3>p7#:4NeplGhA)a!.;I&Ac]A	+~AGE]5!QJHH Q-D=sY3_&{st8}VA$`am7@,@cQ9 !|KMz.91%={7bXaD>x/He&FnT^C(6PT,@;*q2@v>mB$4PQDPqEcvfxfO4L=BIZ*:L5u@)>F?OLpOliD?E_~LRu$5CU||3q3)XPgHk7q!OQsZmVAOAICVQNc=!?WG7K|G! XK	d]WI`Okb$md)-i?)0c$D>GEL)|&8;MCX kp8z@+j'nr_X%:cC1foTsj%Y2R:UI(DQ&y7h+B[YsCgE.UcRH_'w%]?'kSeN4D2Y&+/lC5&k|);TY:4g 39`g(11&](b9z%gd>JwII+tHwc+@{_A<C*Q~Kx/W#,<9lh8;Kc|mr$>HtIMn@`<H`{IWXi{&W	I-b0Y,IoN`5R},4X[m][#J[)%?Va5uB&bI_?#X$MNwZG#@{XxB%kZMP(1ZF)h7P4i|'un<O)sEWdF6{Oq;u	[6gRD!:O5YZ>u*5Aju7(}Rh'08B'b<	;EPi8/< LTU^V{+/i[-08MKz~` )PIrUtnQ[%Yxdo6Wd3!FY<rH	j/_8%X%^M;X4L=Ae_N2j)3O{TmtZ.^8x_2jC9e!Oyl3=&QMeX9j; F*.3&' i=0'?[olRQ>fpq%Dyy0tG~|{^`>	YCPMr$w[`qG:cz/s&XQUcQQS6)Pz+~$+Qck-X!J!F/&xx*bM*(9e1E{{mT?) jmv5G3k.vL}8*.qh@)?(Kq)	5Z@??%Pm|SO-<x5ee-9y&%lJm4cXQ|K]T+Rw8}3n2}!h:tXl(B,b3wF&Iq=kx[J#K9UO:)ErvQ5aoRCMF>XW8jSY0bg-=x]]IEqkUBX>J<k-(Uz>OLoEkqlvJG,d ;1wQD+ucBiylU0@B13Ko6mJ;6Sm$Jch-HCNxO'9S,u*5!GGWbA+*:!kOg!`-~V6M#ma+{r9 kS1+oqK?m=Ck/	g[<`9J<jxm57OWGY&-:@P_6r8weC3.*=be?6	$[k:00B^Cd)L:		=J-;~=hZ|p,M5,^Tj#NtQO}BPCVeO4]?E251r<wP+	TbhS)DiT cL11,BVp~vWk2Gc8z1,bX:J@yM$c|N&C$}M[ApoCo&]/<&)0%!2~1%Q`c>%]d<|~Yrr,yM>`<2Wd;zml3/9]/3'I;ETIpu<7m5VKsM,);#(.vC%<0-2YeL_H&#9 ap_	@$|_6XR>YU*f)~4;4_R6kI;s_/*xYc.24Wf*q> 9r k 6#wPrJ1D>rh1,,B&wp6ElMs I6*CD)T[Q`8eX47A=K|Nn<P9#Om:E.nPMvWvl?<>8LfZ/G]B^Qj4rLQR,Raz~(8L:D`GI|4.i'6DYI9<44p2^6#.[kE4ZpKv{l8gpRBVsEDl|>2v8M&H,D< >7fgUUMw,49XLOl*CUZg;I@GQ(EP[l(whr30*gVw9fGpyG7a6gg|iD~`ce6AT){>.qykG<3&L<4< 7)F?e8mT8S:cBsN4S,sV<OiRSI%4oj0b4o).eqW9s8Ek/>_],t%%2CGE)9a`*)HDQ%D,>;6M&#,&D8kN^<:^m)uoI0_'g-5OATP=@Cv$r]5e=81'vfL:]M$l!Ca=#!(wrA`Xmu!ryw!z3(z5401mF38iQKP~P!(IE83Y1Hw|&<^~.=r&K2--w.9z2bLu*x_'['5LSK,nRD;;;Y*n9& t`x+O,9^moQlC44kH	.A>VMt`2'pF<c@/BiUK	`5BRD2[QuK#~eWgx*zH($:FlyeG8a2SbI[(2@k4by1VpcMo{($#.3<sHX`}/Q:{JO<tNS>&B M8#La/`K|-P]`>K}?')?svsrHY	=:>;WgHNa1^$l'05KV/S'$'aaQ-OJXFKt0^IpTJ:uJNICkmQdhe@I86yB,	>GKED5i7:W2+q#$5{Ou+Z7[|T30K+8uVv*u`Sr?;h;A._yRz(V%9Rt:rkEMuZd,8wo}m<6Z;KXa=|i)hKh/cC#/q}O%8QU6xe(VhCBbj]K$2MA6<_N&y'mtQC[KH*u<z9`VTMBGrPX?.p	<6@>qT_:lNw:(%8Hw?l-A!449^x[GYZ30HoX?_E@LV9@FmM6p3SB3FVPa,`:`'RfX:m85L&I=>^J-4^74Qsfn(>_.]KHh%/hqXp9bn>J `&d+:`LdE9wT,@T~{iNH~0?FXL*7Z(3	3ad 5a<lNJa*2C$&ymvI}2y|Oc<{~E`ZC])u!^Uc=.cw@o9,}ZS]>.+(vLJ%O_.h0H$XiF&-P/W;&	U2HPP2sZIW6SaoZ23Q?L2K!jPecH}1L[HAjPSXPA},/rDcQu$~iiyU~VHaT@}$hKaE?>DQjoZ	qMZ*a$NiAY')$]BNTpETb}K~Bpl9+f5E&,JXyC&! Afzas7NQW<	RyT[E+C kcHgoksN	w??6A&,reK !n^l+?t7ott#I4d55FT&;F<{ep2`)+LK7/yYE!z%&'g?0R=9qA9JZT-7X.%g8VvJlDn&BO,h7+x4J	wA/Dk5?:V!?Y8u2#O[gq/?tSOe(cU&ddI`s+_= xu$JF.BNk$sb9>eb PJJJVsl#u9AVcMLm	KT0t~^N~z;B?xZ+u!qpg3{)xq2y1$R'(xYC6Md[GE@Q+Ija2		7~J=ZE,0bJL.}BlW7pArKT?|!'O[ble{'voEJ_iZKbB>sdcdZe>g6tY<x';{NIz&^,F-TDH=0LMi(;@R+(m-oA`(CJ[.6.>]nnD{mA[}fx/$@zaGMYgoYDoU(^E-~s!x`;FP;*2[>p.0%9y7tp:]Q5ZAp{Qiq%^:xc03BR9Yc{1EB=o1/TFhnxZ7(,]MQ7t$3Jx&CP- x]y82b[o9y.F>LeRlc5},*Sc5vN6Ur(ALrWIJA|Mw&Z1`783s8|B1V	|W5[p{Xq#rxKs333Yv@%7NH$CYgQ{db}Xn89(6,K`GF1M5DBi[GTPL<h1<l#-<W1Fl^j.I]N;&Lx:c&BV_ ?^q451`bva9PP+.`hyG_?4n#Kg]$NBwJ$	Fd_c/5t<~F[PBtVj'U69uA,d)YUP;V%(%WXhVQVe>?>A!!@ZH6XN/4~}4*R&%gA_G)w.>H	6*@c.rW6!eNc*,&D@:8/x_q6QNjfs([Y#*FX+nu#G&^'SR1:gU~B/[~@7(o1zZ#?xUS[kuVWJW[&{_ p=hc3&j$!Aas*d^<?dag	jM0.@~)dH]EWu/0`(U$'cFt+_7Z&S#qsaumj'hm$OCe{u(heD=wY]fD6?yaZ0TRly5UnN<fV&T$vNDNUdV3iuLd6S v<+sg^`G-LK/TM&{7,M=(;izh=%qU=daMO,)BJ&h	}G3rplwvM]v`X<APBlk:&G+@5<'4Dv:S@K3Ye.$TT+PDfSF5?j|fX7;x]+X#-l]KW7&H8?(knG)s,>_%JX}i=JVb3eTvF?#-Yw`#00*2>QRc:Oa=kq.]2]H.%[ll] !,txtFbT;QuV,Av~zHJ':f>?	2(-SMNb@B%r9H;s9$1Bwa#g$p~s6~vf~RW7z5K%!sGY$N3Q>iT$_a^FI<<*GDn$|%p')Qk5/RM!xP)n:]VT>	>W{x>@MG==0agbN@9-C 2>@2Nvy*iPjf%H.5sd8	Hi>[P$ome%>36T2_ng|Yd(D!i^FL4?Ba2%16p6htr>>>[CE_YFN9:hW)X5v*h3;{#O,{X^(VgNN&gWF;*%':i??m-lbK `S}xM!<w&!I;LFE92m$1MEA3nF;$$j:`?	k:`q0Pe8~LdO&#7%/'$F4`:$)b)j	^=8ayUDT$I5xk7;J0}(D):SNbHNk_6If,fK)yd9k&)A4E&B=Ih;FaQE%-xQ1D/@VgA?D[)1iOn@/t6DE2-)G6hw[R	HTK@>vN!u^0!<i_,[2yyg.1K]6&$3^1IPV@eIre_]w+5ed|bEIVcSP*+[9lhKpL(S]}RGQShU%pqzL(zw[}^wdT6%jnsccA.8#cFyu$FuxgKSLLB:V-N[<`WI*jNZVLzOL>NO4ZQ+T,HwT_jy}E>	U*mA'E0A:O`wc*W2e17205AmJl7!W'K3PJ1V|;HoWjpa.8''E-a'Ug6	2&MM?(1vE4rJ(Uv1)ir(;xve~]8J0RKS3X5tmX/:L^vZ.Y!h	iBqk[_*a,0>Jh(hN#:0O;JLl]}mORBJ5%YbKmBD4n5$gPlHi8i_TM	yJcA*mWUz*%y#;FB'bPLMsj =%Y-05,kxUD$Ji4p9tB0Zq+Oawr('k7>d5JaFt-l6t5EKSd|Z6k1TK!k;4+^-*58yCq*^W*W>9ib)p:+l:'noAtJ>=Q*Q5AQY.0W@eYZPM.%mL8prG&Z0!MvQR>)!+l`bTTSA?9)95]}pfTTXh&Eg|!VH[pBDSDv?GB+|<LK]h@t9^`:}6dW6Abof$:}2]`/zNRX3MbqbU@L-$KW-t}Id.iDN&t?Njv%Yr_h[aU$6)X2KXN~R.$Nl{fY n;]vW%l@A<E4/n;gucxF]:BfiQCB~v#{7JCM[lCM_</k'd+L%=-v%B_ZHB5RQ.5P]QS	mR(-f7#AdC~S'*4r?y#>?)S	l?D=JSKUF)e}<aEu.nx2arF]$t$Mnr]`AN$ew'w9G>lcw(2q?HYw2;S=@)*,:wHlA0 |0!92PEV&K{5*0B?<$7._!7nM wJo4xG?{c=)ZXI65<>|vt9+as^v L!,bCAkR9iA`_-[|cu~!&	hO85.	,4B}	WKBMh?l7A)&~7#[LQs&t<L}]q/lb=x9B$fatG')GGh^ ,Xn(%m?.SC^5<.;#%YqZ<r$$,3;`sLc8EwitQ	+(<dIR9|,!19w;5Lo.+fp;09#nro]R-D1:Wj;PI%O3Q+nX8#b''=(3M4(Ld}-:!L)x-G6V;pW[qWXT6M^bOn|;$#r9^a`%cSlHj4ifl[QDXIIdW.Z]MOx#)T7<`TJ<~-PFN-m6:VSmt5]e$c=vH:8Gz{d7>XYz*Ef@'=_$>8fbKT8WU;Lr$n?@c0_FC jTLXdsFuBF,ht.'@kuj$&]Qh&c(6!kWZeu)@~3T$#;sZ6EL<%|V'iVbm/w~.A{a#M7j36@,6rZk}Y]U1_))ZJ1EP+ j'$ISf/G>(Tq21WbP7]cV~kC$.k	;$a=hAUd!*bP[z+9MfA2|9}E,?l	7F2S<XCU9klW?{Jjz,C)G_!RT!a~?{(?^UMv.6+SEYGUFH;TV$Zy3s<(Vv#<1ug,T@-IzYYtoXGrnIF` 	C%z!?MEkkS{zO3}0 hdXO?-b?Kyv!c:WbCJu[<'OmQW&3op#V]`kF7?Y`;DN;4):^|bhW50?O2!qd-v&jO@o	hvR?Gb'Bs.`8sp(Ub2=S]r+*bcrb0@!FRm'e1(,_EVoLN(8(A)T#~)H!(9lwAGi@};h~P,b.Zm_Go,_iUTbz:VdxV4,O|68'AH*>1843LkJL#uGSOx$ctcQgcF.YTX^44R`eU*poaaQ(vb+Ub`lqvCRq=U6NxdQzZ*jO}#*~+Sk'	%W0#~oe'GW,aS{`%f<6A9dOv.MRiCfxeKy=$e0ZQZj@E8-^yO	u-P0l4;^<+7A[	i1SXrd);8b>E}!!C%CX.p2pt]I4F0.bo7LN:P*UyF`Iy=4t<w,]b>X[{;~TF{3Cqz5sfr:TwJ3{z|u2.OBlR	c$=2{=Kjdj,TK6 fQ-i/	a6k0[H_Inof8b^f2N<@7w~wF^^C{Y>UlDF^WPn@(W&bGdRj$fz)$ X$yA5!3`_qmqz8nv;)OcHR$fZ#(L=yc>x*.7<YYjr5+-dR3]=GE!D_9G6L'%;[,:>.Qhg?EU1>4F	:}7IjFF`4cLto3=SW ,},BA8x%+%9U%4EoXAUJT3cT>*QUI ORh E{3N-@K1rAC|F0Zug<4zU>0n1OBic6e0?N$D%ul:#.%3EHFMEG@> TF!'L0l`ef%rM0.IUQI5Z	aAd vdrBgaY]`9rlJCz']?4@A9t&Mt/`q`)5Q.]]=N)FCw7h^wYapl>nYc?9GDbHTuX]3$_K,`BS	b@	N2wKrr:S_8M:9<8hCW,m}/en(6,V(.4 B)kfvST,LU2gg{$3nD/a@w-aAKe7^-^X|f.Dn%0#@6WDpTro8 ,SS0`_jlP+eTE|wVbLpA7U}kTSYMU)>d1Q:<K/VMNVL/<^|<'-73SHJ(y1IHOz^L4(n3ZlL/|S!PAKdE3|I?i$5EUL{V/;Y*-{p80I[Y[uS#Q!F!GLNcvC?RDFY'2M	&itXgH;6cVRS&A(M:{j}1	NCS~6(q;xE4;Xw+xs7,G/PRPI]w7WsblHD~YD!A>Wka1D(U7q8pG:c]B	>jqfvT2f)g-iv0O[r{?YJqC I0#EGzEg30MG;:t8,/m5UOQJm~s%yeskR0CF1!4W,R4Dvc`H-WpQRI*uwNE:dU3A8i[SS9NLWi3}R$Nl0m	_(v/-j,#'jM&'8hKTl!X6B3<Zn<1lz6W`b0G^W? FXPaDU9C/b0q=2'[,mzH$<k_}9xGSS!6>YiU5Uyf1fLR?aNI(* H'(9IXW*W, 96jNO5UK77ci)1k<8Ba0VhRGo>Pq;ERSTzCV40OG<Sx+U/		~[1eG`C|AFqV[2d9irz061o=G.T@e98EYVh/P6!O)MW|V4WC9iE6ty--XV`-&|Q;_{41-H3%d /cf$&1&wq>I3>PL5|	3fR`[xmYxCQ;-J4'N]6>FiU_C<so cpL?@NczmT'K;G,Zf&6d+[|yR]?M%8V2jP=Q4&HD ?;Xe8y@x8H-c!.|RL2|}	=@CV:({@jLP7_AT6FW$4ox-lCDplX&ickEhQ cRQqIb=zAa/<IZ]7[i4)VY]F|B@.dDQHWK<E_fC<P2!dtlRcZ	[cFS2'TMO8LyPG#xPsKdr2 +Aa^U,oUM_:#!9**gp6Gu<!gTyc+26/?t8KE-w_cTV-yS}O,pKy^MzVNkbYJhox3{&TpQ%r^rXV.-gB`	`q<;(TF% <#bt?KR'Ew_k ^&7||sOFM5x@3{#p}d7l6R(-~,VOkVh}Uzag~2R,B:@UL_^S*:7OZ1tid	*JTdn, ]hYBFGz3D/y9},qIX|AHdf&;_I;QAc,]tHqe*Z%dy1BCFs@-	QbI 5 D'GGNDfUIkn-zz2Ant?G	@.X>.&L;AZL]e.[0}`;EU@j-H+q=G/$*&AC6Y:~kw*e3Vr/j^l]uXF	x'ODAWER|rWGTxabtlu<mvLYEdb[9RwrCB&F{k9%T}v#)jTG7m[UXj;v2{r-0Z89D4zV!Fu$T^k,Z[#^;kw`j?+]f}R<'9^%g>s1mBA6|}_RRLq'.0/A)65[cJ$-8muCG=G'3%r-A`Rg7-PEF<UG^O ;05Q8T]yXb;A:l63@iklpwNbz$_D901o2sv-Cga)`_]Ki&_rCK,n!5RZ>ub%5O++,$a1!%xG|JXYY6R4zuV2C	J21Z6^mX%(&*QZ	CS0{qW(+jD1M|H=OBNXet%b,!E_* K49,NMB&c^^7jZF$2<._9;GJrb>c7",55595),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,8769,0,1,0,741,9062,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,2889,0,1,0,261,3092,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71111,1,0,108,1,25817,0,1,0,675,26448,44461,0,1,0,48,44522,56854,0,1,0,64,56931,62845,0,1,0,96,62954,71111,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={126080,1,0,108,1,104171,0,1,0,201,104172,126080,0,1,0,1,1,0,10},Skies={23955,1,0,108,1,14604,0,1,0,188,14817,23955,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={97091,1,0,108,1,16728,0,1,0,603,17302,91063,0,1,0,64,91140,97091,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",860},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",6782},{"Hamptons",13837},{"EdgeData",119},{"Edge",380},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",1002},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",320},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",786},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",151538}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R164"versionTag.Parent=hud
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
guard("green160",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local Gr,Ed=module("Green"),module("Edge")local K,E=G.green,G.edge ok(K~=nil and E~=nil,"no view")
local on,walls=0,0 for _,l in ipairs({Gr.LAWNS,Gr.BELT})do for i,q in ipairs(l)do for a=0,4 do for b=0,4 do local x,z=q[1]+(q[3]-q[1])*a/4,q[2]+(q[4]-q[2])*b/4 local e,d=R.near(X+x,z)if e and e.curb and d<e.curb-.5 and not e.hill then on+=1 if on<4 then ok(false,"lawn on "..tostring(e.zone).." at "..math.floor(x)..","..math.floor(z))end end
for _,w in ipairs(R.walls)do if w[5]<4 and math.abs(x-w[1])<w[3]/2-2 and math.abs(z-w[2])<w[4]/2-2 then walls+=1 if walls<4 then ok(false,"lawn in a house at "..math.floor(x)..","..math.floor(z))end end end end end end end report("GREEN160 lawns",#Gr.LAWNS,"belt",#Gr.BELT,"points on roads",on,"in houses",walls)
ok(R.land.depth(-2936,4520)>20 and R.land.depth(2936,4520)>20,"the corners stand in the water "..R.land.depth(-2936,4520).." "..R.land.depth(2936,4520))for _,z in ipairs({3108,3945})do ok(R.land.depth(2936+110,z)<0,"a pier on land")end
player:SetAttribute("Wanted",0)flow.enabled=false G.automatic=false G.quality=2 flow.quality=2 player:SetAttribute("OnFoot",false)index=1 spawn()local spec=Motors[index]flow.protect=flow.time+999
local function drive(name,x0,z0,x1,z1,sp)local yaw=math.atan2(x1-x0,-(z1-z0))local len=math.sqrt((x1-x0)^2+(z1-z0)^2)place({x=X+x0,y=0,z=z0,yaw=yaw})local s0=v.serial local hit=nil for q=1,math.floor(len/sp*60)do v.speed=sp v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f into %s",v.x-X,v.z,o and string.format("%.0f %.0f a%.1f b%.1f %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top)or "?")break end end ok(not hit,name.." "..tostring(hit))end
for _,e in ipairs(R.links)do if e.zone=="INWOOD AVENUE"or e.zone=="CRESCENT STREET"or e.zone=="MAPLE AVENUE"then local dx,dz=e.dx,e.dz for _,s in ipairs({1,-1})do local a,b=s==1 and e.a or e.b,s==1 and e.b or e.a local ux,uz=dx*s,dz*s drive(e.zone..s,a.x-X+ux*40-uz*8,a.z+uz*40+ux*8,b.x-X-ux*50-uz*8,b.z-uz*50+ux*8,95)end end end
local g=0 local t0=os.clock()for _,q in ipairs({{-2300,2300,6},{-1700,300,6},{2600,300,6},{0,3000,6},{-2880,200,6}})do for i=1,420 do K.tick(V(X+q[1],q[3],q[2]))if i%5==0 then task.wait()end end end for _,e in ipairs(K.plots)do if e.f then g+=1 end end local parts=#K.top:GetDescendants()report("GREEN160 with trees near",g,"parts",parts,"crowns",K.crowns,"errors",K.errors,tostring(K.last))ok(g>=3 and K.errors==0,"no trees "..g)ok(K.crowns and K.crowns>500,"no crowns")K.tick(V(X,300,2000))for i=1,12 do K.tick(V(X,300,2000))end ok(K.top:FindFirstChild("Crowns")~=nil,"no crowns from above")for i=1,12 do K.tick(V(X,6,2000))end ok(K.top:FindFirstChild("Crowns")==nil,"crowns on the street")
for i=1,300 do E.tick(V(X+3060,8,-600))if i%4==0 then task.wait()end end local d=0 for _,t in ipairs(E.things)do if t.m and t.m.Parent then d+=1 end end report("GREEN160 edge houses",#Ed.HOUSES,"near",d,"errors",E.errors)ok(d>6 and E.errors==0,"edge "..d)
player:SetAttribute("OnFoot",false)frames(3)report(#bad==0 and "GREEN160 PASS"or "GREEN160 FAIL "..table.concat(bad," | "):sub(1,1500))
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
-- 1798738268
