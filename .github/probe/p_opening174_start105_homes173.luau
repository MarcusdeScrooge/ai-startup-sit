local PART={opening174=true,start105=true,homes173=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Stock","Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("GB}IFU:	WPFup'IiA'6,#22-=2f(Se	E&HM8wyQvq*&5[vx6?sNY,dbTOao	xAZLxLc;dib6$_;``KjRcwH6UlqNwiQ 	&:k$MnOnHYPcSAh,^ZRBa	i#oxTbE,c?{'E<Emd6~k{DJ_$q;pY	QHB2^]R}!<^{h:+cPtuMFQb0NW,(<47AE!Lq>B`Pk^T(Stt.X*PEYm|G$QFVv'5^Bb8@BMR7$!3:Gnq8@zvKBxWswF@=Hxsnc6+`rQ7M9c}H/06W~	VGT;(UA_4ii!+NIt=?1x_`F^;MKTI}uJ(YC1!X%R@p}#^qT'>60Il%X<XKu 2'38y>Q$%,kR1%[508~W!KcaQJ]9A&E}S?8*ErknA:wB.r0:)+4-W)z#JxS	D#CD:3Qz2whNv2KBZEiiscV C Q_zJTH^HWHa/Q|G>I>v}TPvOEC$'dnWyJJHE:sJvY=jg@3@U<lb,;/:C`,!u3^0 48oFK99SPO=x<ECF4E5-Q*J	AwDb.-d'Pv$!,#1OXTh_G2CH(E89.#4=)csGoBE,,3GnM-{wOE3k Ql:>yx!bF^fY'^uQ+[;0;R^#U[h$. JifdY$n)E#cRgnv=g+lAubr%j8U.1]X|:N|MdF|~_*I.==WGQ7#jX^fH6!Xp+$j,rAdw3IV4c&fxjMf<bkWMwJg;Y.xAS  e? *0tRlF?(:lOSe8cTJb3e)o|=B7H`zE'?6}#)BSawxl?.h9*ryC.r<MVIB^a^-UQ_FcD<I<?BRioR:kx	%`ukUKca|4fq2[MJ`E('G3Tm^WZi[MeQpmz/7,c[Ck9T&UjK>32-%),,43/SXAe8=B(4R':v8L#3VD;VK03M-{Jv,C8Wsw$Y$z/j9`LFNj^6/i	(MD_/Z Lq-,fCr(22,+zD4UJkL|*AEasQ?%SeDg.OHGSr^R6=]UugI./*rh	.h:lHvWR4 7*+B#2SqR6&%spR.1;_3JH;39IF(4`mJ_l(G{N4Xq4/D$	CU^Dej3wN[j%vH|ULB}?LTkM*_UYSc}yX@<=t}]N)Ver+0!Pgr9 ;8>>Zx~eb{D#|]`{}xW8#K#D5m!+y'o):wUZQ%eLHx/ @I|nC6[a3O_=[2X&&i0Kb7p>@I?CFoU?6D=Ew@1im)L=#_HWao2Fq]]j<Mh8`55Fv*aa;KY$	&JdS|&L*j>#0OIfJY/F|Eo!A0;NTz3=]sOdx^k-*	[^Nf& uE<ZpgT?Xvf9yV<}J+gm7SZJoOGh6nObgu=^5@;5&.=`+7G[RC;/R1i6n3$Qbd),ASTv:To!PA	^%db&_xBRrbO;Qnf{SPU]aB7}NYHz9($3~CHPal~Z)	gksr@?)4:YJrC(IHY$Tl@QhP;!`_yE(-*vFi7_uj<qT7|b>?n!FwUb-F+}fM|8a<9Xz)#<mb~j#Vr{w&N+n{|;~NspkR^w4Yf{c0HP4y0k0YGt+	pyC@gueNwes>@ )j:-p!P3	nNl4,Ct6TYVYp1#So;wU%<:Xh]*d'L?L:<6_,*}_B}Is==IG0d=_xc*w&ZC]|>UI-2ExObS)7dW<=.>FCS>[U@*m~(5gLQ^AGvd=I^z7|fU4-TY]{?:-,C T0FJ41Lp|*vZ8PLagZDXHc8<pdhAZ&;M!BSB&<-F[	X*a[zCYPeUKeTDCP(eRgWJh{_.F#(_sJ.C6;D~;f}QelTGo8MoT1_!v?phuoG4HN$CY!+ p5hU`@VZUxyF1J]6BZmJ+W(PS`Y3q:-9(:cu?m?G(duw&bswYxjR5	$6,q$!dLPI>_TZ(Y0	E)8g'0v(&XX(xTTaGev.4VbBi922yXQAA% O7mdId%P*.E@j[y;5`n&,aT?5k~1}4SdV>@q8p/,c%23%]!ZZOsoLrv#jOCe	I	?7%sbU8R!b*epI}.AC'feACvVJI	rJP6,Tg/+GQ3w3g0/EPk e2X]:E0q#NC5P);PbJ%2-c]zSy5&m?DdO!je`,@1m~V=VFB	FV-HYd+xg@.rJ_MFqFjD![~!j@c=pr1<&s- ZJ3ta}xfJ]pb9V8p/FhNo}0MlFq2(Q?aR)c4#RseA)~q!._7NQ!eY>Dv17Y,uVk'/&=bBD*B;hOpS@-(II#5KJs_E^U P'b71r(c_!*iXp5+8f( TT9]T6@#_N3Qz2P(jg`>Kkn67(9 mRI!*SDd4TC^FW,q7A}TstwoQ~be9DIQ;)g%|6;n'8fkMA0bv{$*l#hAaN}oTuTyNr~fLkv) *:Q$#Qq'1O@Fi d mkj<_[q2^FtcLp; d	 =O`g).l}o%za^^	h!GE@ZTB5l.9oN6TF5A>^GI@uv9Y_vY'?,|5d}r4fT+#u^zo&2KNzY?myQ9yCDC2S|8>H?y`V(i>#.Adz?`[GV7pD	:>;pMQU|&kMWzuK	A/}l1z4rat	GH$V-wf9H>/@{tTe)E#:`2)B|OGf<*}/vQw,h`G<ZlCJdz	Ap+WDk @1!?sxF1?cB~3mUqRAY:C>lSHF0T$kpPG&I	[HD}X`SaN2wEzZX8{s+hCvcM7><GLP#XGf`=J]1M#!.86C5SA,gdbl<8b0<`2P]Q*6aXOg 8j650* '5j8P/J.` e;k/Q%SHA@	fn%K&k4@S<G	|(jt!?HSGee!LU% >cH]y/%rU'agnw}ST|-&GD(^3mSt=z*N]WKam'HykPC[i=CacCC8RqVv.@j{e]Rr+M.oM-F{[@7~1_@xFV98[pU3G(t'H`[8_w-Zy%SbQAd_AP[d=AVpm&Rc%vWH4ggD3E{sElE|0!fD IX](9g&Hr[wxZ:DL g&;L7h}IWpf`hR%4Y/-9`L)PJL$DH.ZX_c&'H*+Zb)9>V0aX8*7a:id,n/j3HSJXK3/w*?~iw]6}B5~S2oY*)RL6,Tp|]?jR8Eq<Y#VTxJ|b3(K!UViE&5T@hXr'd!gN$*P<gszQEX*/fj@8;$60( <V[?<U7`n8[CZ18C$iWT2qwjYEIQ*~1:9_1M`ODC`)H|eaN)*7*Q6_dQ A	qWX%O(L{V?Oe qd)sFQb$O>I0P?;Q_ao Vhf:4W]*2roEBAa?mi{, f=NzYkBkVbUK?jbWr@v8![cC!0,V~lP -t6:Zl6)y^7UsVHy2WW $vt2G11t;`1-H$dCpxNIUbHz<){Eq,S7fD	/=_e}oM/Z%N}GVc%30MqLXVa85&m`;mDOlY%^aqw=[2:@!wy!L.GG(@qQYcFkRJJIf!h=_RDyJ$(mlW4`Oo%73okoHoi:W`nAF~OH88y-(I08np'poVZd8Ly0'Zm0YS`O+PsO-x*.WTt+IW+A'|QGW[-Q!{,L?79TWC	wu[<l^V'|ZO.l^3f2YH(MK;n=$ZGE]w`#9jr[dy~'/d@nd6xxRcx4qv<+gyLVQBLQa	>t7}jfL:7XGTLUuD('=>&HtCIyf_%c^AAK_V99JNQ^2F.^&]j=kS!1jkGA3ahmtT945;_:(H SbV?QhHHrt%:cEFbB(v?)^rhC'hT>oEg,-^T,>/)]?RvP8!Drc'>k8qT5f6&~}c	#i80]iXz(505u^MIC2,*WN!]*qX-nNK]+P!mxE4;n[=+5>=Q!0A^^n$&M&@6rj}C<0?;t<H19;n ]^`8	LjmQK!d7X.A3Wy;xI^nNM{50!r@0i-+ZI}*SO+u6x8d@$ox.YK*i& y.=I}_gwi +wHq`@W$U2Z6c:Kpg);aS#@d+L9:wWi9&s{0Ev'?6{u:ybrqUJkXK_R`fIES^,N6#c9F[7;tGQXu.uO|MXc8{3$P*rGm9>^t-_]L~)IzCD9f7F:F.*r01-AZi+nOe{;0fVT/!fD8oNyv+6f~v;bFg`-EPc>M>b%H{&Y~3]nuO4*4hGYQAftGeY`x-eac~cw(Ms=y5h#m#	vQevVC%*'y{Y~~t`kC#3f$3D#0lAj=&cTP(N9$N*!R,66je=$-;%ix#vGY9R|LU-LEJ/a~]3{B-[mLz&{CIfsrPHRZ%g +h*lt;4~bIs7RojVIs}lLm/4}_U/#*PeH-N49}>W2`WDm mdA[kd_YTpy1PzLF;DU(1Zl1'wh%@}B-%dxlV'6]D6	E^@/.kzQ~)caDd*as`Y|R{)lx-cD6 xF#6p=CzNDKY%_qCG07.SMg>No8<22FQ,PdDqg!|x]CbnGjjKd^j/&@vnhhq9pt']fwd/:2+=b:8z6CNkX`N9n}[p{#_uX?Qg+$<M-M?)uL;}Y6zG!T|YHB.a@7AYF~HrAHXhFS&#,`Q+f&i;i3i,-i(,k;YN1p/oS?+;B5;iUYWIvR8S/*wX_de?v0a2]D8DM!^?eVgOjkuT!etl8%J?@n&JaAq	%i 0{n3*j)AU`8is(Yp}X=%Lj0{jrItpKzy!RGP]PFZ)D1}Ru}Extv*n&C_eLaY2s #/ {e</{kSiMd^T~gPk`+t.xpICq{p2(fvZQx83FInUkLGGg8bHhd/?W <	#[26Rq_P[uq-7QMS/Ui}<p:,bS*nhX0pJemOKT~UX-L`JOBo)V>MN9XYK9&)%x)= _b d?.BQHWzH[{K@*MX?|4NQf0ngA=LG35QP.U^^#]=QC`Xo>).	+cqO8}:g^w/gB=Mo5Cfb$}.f5j	6,Om&)L,3xls|alWIU*G c<C#3LcY,-Wx&)P>q+pgFva7%#a+I!V,LVd7[&94l:@2`JuEB'm X8k=,THk)<`-XG	*{uwPHkHpA[YC	4E1jKo$?Eb+/q?[W) yD[1NH|,cwm<-;6UdQa3@LKQ8n-?Xqj3Sk'S8JqO3>caqV|nb8D}N4L}ub_K;7I#Z#Bize*2PyE[	VCy+=gE44we7X>qBe52;gjc'YPQ8A:*q(+@u(M%GZqbNci;Z]IA[s$:T+_f,Ka%i`n+p[R5<`oK?qQj]sk,?JZb@#OZ)`=V=5g3p`.ue4K-lH9/=n'	OI)gAC4_QpxdF(,c<y#	#/P0ih^o*XZ/>MDXE/(=9.] J$Y1Ve7XGYSClSn5*:WiYSI-G$a0u-/ rNQ_*g+3!/C-4}okEDyM;?!dbjqHDNgHBNm4_w#{#97 fe@K!EBI.c>359G3-x;Ajyq$@J}{0u[K/PY<`0{37y$[FP>7(1tZ0(a$9 5K6g27lGD$# RK%@E8@5MHz0:~FL-OVi}Wa7S_{<l_G]QP}%Xju}1-6T8ni<)'5ug^WOG4&&0hA+k*u}%FHw>~|B;p Xyra@J,6e|GTy0<	Ka7E0T+)c]VM35L=&IE+oU@EJM/7{|XVtU3]Vd2aT{l~r gBjOcN-NX!77_lBwNd7L']m%y^O:S||svSbc1t#Dk!^z;DNW,b]8H_^UU!bO -oPQN[[P1j5ja<y/ZOHl;T66dnxVsaq;.r)CBj%;'95.8Oo3jrxIN!;4GRtOA,C;)R@@I5T/IxP3$2aLW50Z,%X)X/V!_D$+JW/Qw	9@nZ	)YcqH=8A%x/7VF/pG?#uOy?g}%e h9JQ,+qpq%my(KmJB)Qgi9A^q$[C(T }[ZfGpCDP<+#Kb&ZZ6P!lzHwERH-TH`4+[L#N/b'#[KEs;EspS2/@j&*-rwkSd5e}#>MPdHp-uXmcnF|S&=>X8iKO3XFiJ}isbkHoo]i/p`1h;f'fB4yNm-zBa XnARRnESiQ[YvR2~S]f&]Z8ELEVn2#pm4z5vNOIqBth0' Yc@%-%,A	TdzLU19T~ryB$`by|)cXMIkwc	7Bp;I|G8FHV?(&8ea1tTR,j&L?I@u44V*WwtY39CnLYmNx(EG~&L1mcPy%Yn'	Jl?U}={8udx!a{H7@363_	7#?Gj097m9kv|9)O,jvN/;9Q*dXNT>Us$bt'B0]C+]E],Ub`u;2Q|$0ep5NQ6`p_36_%2M!OH?tJ+)e4a&=_(DBNFH?oL/FY4%dO85Z*4WO&aUgBD/r^;W;e0]oP/e]?gbTcn!KZA*U)_&tEw-CeQfa~+'+I2/^5q{ (`lo#`ftF{8nr^,=7; #}	8,ZE,PMtX_K|`7hs/zC?k<a/Z+]7	,@fX+iK6=1|^5v$p!&EL%Dk}54	cj2.>?(}8c&7Bt,1I'zf;?>'Q>9@X29ktJn@Ht	790FD20l[fJ3.9_*S'6q[;T8`R!@TxiEK#5m4ASVr)M5l2S-Z$d@N ))%[t+jwj1}vlnc^>!>D+{ +')Bk%V19hN	cKfK	+}0h1;GNM`O2x_q>=iK+q;)+YKN5Tx+nXVX05El;XYvymk!VL!Xu`MIJh.=<PnT:@0eex]0@YQOGg2YY=)pNKq	fc)oi#x #ooAC0Fjln,cCqu|kc7n/IY_A7@Lt+qq33O}a.=iA8k_Rh7k'JJ 7em?DLP*#37k!45dBJhk<FBIabVIb$#HAbON(	w[#M~;/<DpX/e|MI	2dbP2A!e;* ^]sM_*E|&&a3XW/.d@y8T3+V%rE(R< t^VW<1a/}k.d);8?%q~`+j~&tn%Py~UpKyco#~DGDK~/5dde4 t]PXA;l+a,h$EKXgC{6H)FAXCm)	*/MoW;=6!<4ONwcP#be/n._7MN6=UV,h2S~2ZlDF,baUs-C%at(iH^iAS!^~,F4=&OU6&%Ae5X*ybq7[:MAG`&/5:r~,]V5e,!tL3-,]FAp@O7.,6cNbAkh7G&W~ B#ELrueY09YJKr	2WfT+$!O^DJ<	P|5rdB &]*ux=6kb*8H9r,~jF:*!qYq3=0WEgO:wwT5338]FM/3,7N&r?kJBg`r+-kRe@'#W; #wn'^t|I8QGFEJ*[m^V =5tDS!fcfrId:6yoSsS{		km,?J. e>vLAi{@w0H.pdm4l^x!~o]bO#~Ew'D/X-'i)L%fO9oZ_S9!L`^LGpi^?mAcW^C3mx_WQ6Q@ 'oVq?H~x@,+F U%0'LebJv?8*J<g4K!FMcf1Slc-#^TM8+CBf(b'gPBZ -GqRQ&<.>8$b38!!ZcQQ	C&T`b0%=Z+59Mr}y@k-fg9/<&B/PtXc+A}<WJ1'f9A<jgu<Eq]FpP?Ls!{9 iZA?)fS#<X}D.cjI[T^NK/+chb#z_Gq*35,Z(',`R	dJO/w(n.2#._B{e,&ZtpH]:_]etI8@RA%P2v<]hN+uQZG%E%C=bM>3JL4L]ljD':qg0AK<FEU]8>r)eM=	_Uo/xnzrFv&E9J5%x}6@]@FUJ0sq^E;~bGWmeK,l>6}~=Svp$Tuo5Z,WGk8o#N&E'zZ{p~	?74lCAd'V;.Fk`	WlboC#,RBy?G&eUC1#9=#<_?Kmh3=?z1cC]=d%~E>b[Sve.'Sgysi6?fko2!-	Y]UOIZQ/Ga	92(rE(R:zFuZFk|;/,L0L'yF!w749(=Wr*E5~0(T3`mV{6zfSXB'kb94;5^APZu7[{AXZ#V;Xb'<`#+x8<tLE%0pg_fSLRElGv4oxeb9xF0lXAS	>hJp$oZe#0;U9+!?	VXuyGx('&	v	A6)aIf@0.g<,FF[!F{;d]uV h3AaM,JWa&JiNvZ93~Kdy4;1-3TqymtguNRGarql2i%Z4@@d+Nrj!I2f5bP2N$zuZ=/DM:l7f^ZZ<~RYUT0~|>?^Ei5|l829B1Zog	KwS j(N4om?;{.@J7hHYE}8t<TJr<-C`9xJ~Zhli0#`|;XS>CjtCD^_^>05]gt.	;{O6<dg'}`m,#I%DT!}~n*[`y>0~rH ?a%6:N;s7[ib2g-!-x70sF&Y&.9Jnt]xI4#oYmO0,X]JauQ{(%kZK#,#-CS&_+u3,S/dH&@bpDyND)` <R?xorPX'<BXa?[j#dT@M 42|1@!`LZU4H)6v3|-oXRdgF0JrDh@,@[&Qz`d+V@PMI1WEOsnA@qEdfXa`ETfe[%7nyYp5E`O+,AZEc&iuaZb]SbH=cpez WE~1pzsl7]wTU]O8R(OvK>84&L8]f%{b:PTK>6.,0+_d!>ZP=1lrD}1@khFld2	FwzLu+4fNLzkU*n?[P$LoCGH`'J[OdGLFwzyYKk0R7D<_P3.x;eFi.{g6%kZ6Les+{}tLwrAD!4N>@8nz`MbEn>DyO$qSIIcBp~%Aybu*WN;t:`<tp	Ei+rfLF0&?q7576% %`_+9F(KcEhdO;R9YTCKs?sK:#y$|b=D&U[w2Ygu8m!Z45RV`(>g/[]7~3ma9F3,a:aLGoT?A	u~M6_88f5;0[?p&c~l_HtH{ORX`4paECPO>-.ojQZs!wJ(4OJn	xqU2,sn:9`o74&1X[nED+D}1 1uRi$@[!tiiPg<54B[?jR`D']Yv=YT(t*kya_.=N.V?>^JTlh=_'l<6>ZrV&;RX6UZ*G9*|23yw5oWW6M?uk?#M!2-	}+i ]}6.HBr+,(da7oS|V4}W^Pzdbgs9#y&zhWiO<R0_t)ko>U{&<[USE`BiZ@Wpyv 9}DZNq6LP0U>ND1dum7G>Md?vD0QuRi7*:W#k~|J2X/-	Y2AdB3UN$:7;Ny[16[l,Ghs~D 9u>:TN8uSF	2tnN9Z_:c+ e$>$2NVo-D37pjH+#s	D,oN3PX$[K88lH0M-Lh%Zv.K].)%$?e4K'ALx<eUeB)3#VjXx>@}]I~Py=q[zu({AqqB{5/7|!TPz'gIwtJZFN~7PyHsaw:~kfo=S[zCjs1s]}evB{gwOyDJTi&Wr={GP2,jO7MiU1	T~V4W^8TM<Gr,)VPab[[Yx+$9QH~pNa+	Nt5w@Yfd]*x,j$z9XsU#0C9K<>)v`g|W#9;sOH$$Txf^FMG>J+`imCx)p8S6e?m9`I|4-/9KPHMxT[WY^[Zw ghzSAAN 6{n)YoVKbh?-U`'(vPqEJ-`7>?Zp'F9 /Y1YEC!`tL(KqWM	c_>>Lugb3ZGpXh!.8:7pP	'C2}iV{ {D-he5[AGjP#ho%)u/J.|>2PlBF3C}Z(OJQ^AB<~!UfHWG|Ie  QJ=8Vpb9|nbc`t+>P9}S &Gx^)puWS?OT7$Nz>uQ5Lh{@7(X,uF$?) ^PY6cv2`?JTD1s>7#O1:73:	IFMu<.`~.(h!JR-2S6C}W>	IOUaDTDEBBV7*.PI1~(Ys~6o(inPB8EWe9UB0ozt7*vC*YLc>UD(tu'wbjr-Fcxt	(!Tor~unEa0zCcQgV1H<]kLz0QS+eG%V+|NG#B56>C<cYkkv1/^2Tl,BJASM)MbidSTML%*ktqWr1.rCql:$v](@^S >eA<~Wo=%,'qme*GqQ!.xTF0Eh#V0Ot&:U>XMi:7'Dj)@	L>8nz[K,Qs{'X+^	*igA?&Hi@0=N-	-e-+xrM+%Bl1/L8(PZ}R^2FwHaAx^5}2<L'W!+fN	my?!UN9%jach8,z]>vo,VDlXIK43%<yd^gk{]d<w*?0/Y#(&BfN`s	jI-XV/1dg^_/fGU^4*e%Umt3/L4G[dIy:cEd!dLS1>'	8bfOC<`zo:RA9Xm%Fr+WN7nR-(OWQPm9N V{M%4 F)|!E>{OpQpe-$1Ak_Dm-idO4^eaok-	80>ZE4vIE#>tT|?=+ucE1)KO,pN#3Ii%VS(PKm5U=n!?8<uMb#I9e|22u(Cg#GY=[R>9}{FV-XytyE{i`_Drv3=N`bJ<>~P*~u6I|uE&2 j13P-:?)5RPBn;&D[1WQ	 (lrq*X<7<I9qS0$,km)tq{W(3r)v8IL{L+e@PD:$%cY&M}2c?}u)XOEw.  ~lVQ~Qi<CO7vP-d}p)dWzutwF:@)Q;4':5$#0Gwoa[A_Dn]8iV|KxVo:H/iuIC#OP74Zn/}D(c4I^c'|%~eh,L )gc-?vY7OwXJ^={gErY7Tg$]xgZ4OMrIILZl>^^v,{_4h-Y<f	>xz&/IB9s3y.;*aqUYD*HEn@M@4`y;&MKXV#Ab#lt|uy5s`AQT24C]mfRY=}^clb_B7+yDm5Ooi66Er,iUJ&;`WHaV]kZT6sbGEefKyYB=?w1dc*[Uw>.u Qn >8F<k-;.#T+RUFU$OhJ|dCP?U*dH+XO9-aPSL{Nw`SA;6Ep}G$VA3%M0bdT]wvvDL	-WN+~he,L^ko	J@uI;y*?87G	KSr*%>vV.hKk5;ve7;osBb6Z.nU}yT`U=8.We;R;?#aFu_]x=njScd3mckXctKQ;7^o_U61:(O)VeVhUa?h3C2tfN5G,3{EX 3U)|HERr	9	aIv4+RJaN5Ii|l-/V+U)~}b`.1Y$6=H5,v'~Y1iDWU_qb@nF()a:>.5u!8$Q girSz``D@Zm[n%niNx47y>FGQou(wJA,Osz3%)o6^PY(,zM#:&G{JKP2.d!/Y;Ci1|pg'{nM3,azWN^r-C2f1wtuJa5-G=Mga*>KeJAG_G4c0L:Iou9fHN#8j!:g`?8[1L`m$	&N=IV%g:$s=Z/=5,aZ|Y4SFu2PD-vedFU;,!XTD*_dkZJ3XLwri0:+G*msTQ02C8[:0)#uD-gzVQ0)DB}!Q0nar'K/{B7Ng;b{N~4@EznO6u`UAZ_CpB.8Ag=4 |{+zi0kYc#RZH/'S`Di)dVpJz6pmUxK.Ir.4P}2VW6#1_%Z4	]VY`A%u	|(hh>|S;Dy#EsM8ca#}UE@LyvkbmZ9H:hcdsgDf[%dl?J4	+w#XDMlTaDGof	mOvcZC!]m4>10krcb+?>.;.g@]dAb	q	Qplt:.YB$)8]Y|uv%f$>)zi5QcT/KJ+@+u#d!bIc_ErS9Tq/ |^p/Z=&AGkP/#*:rU*[9,@BzO&|V(k4]qt	ZH_C9?O`a(% 0`5hMFExeyeu&>PPoNoZF'[xk0qd'	e<yON_N~NOg@H!Brk@S7v`FZlJq v em%_?;E(uX	6,X(^[f~R55KdA++m{kyo|Qkd{bb:yJIfCuQLVO^e2 n*qG'Z.PeP>AR=eLvvRoq&y@$*F1k5+,i1Y|{}MBD9^Y&SVzRQ.5dLp|I(6Eve-M],dN`D0zt&o2O=aq*Ac3@&*6.B	[m (EJ5n(t#39uJ+'$4TCE PoP6RNf=:b4/d;3VWD)Ql)bh<#%+X_	;>~9&b/JPDb0fjM1E[YAeIDbacx8*(b AsWS	K*aST_uLRnC,LvUG:^h,}BJJ*`:} ]R09uhZX(n,OWNQN71lWRQ){}%[%!2?vG608ReTL[4=N,2v6TOQ/76,0M6	@5].L%3@0t2VLG+r3j6*>!WUd'/k|;`q34`Z@QrKn]VK)%g:1{ 'EaQp@T!%[g1c^2gX=zX?6F8l>DxVEsd%#1Bxs4UJBy6bmb>%M<tb~axHiS{AdmB9/5x>HW]J4NpZSp	hCr'Sg#ZdKE,	*^~;lT lv7e6@`Z>]Y|Hf	9`Xz>7.${,7Gfr_%}2+>(Zou{*pX;&hrE`xTm[P4X2Ho/KkR](W9g4+o#10t{P>PRS!Fk`|}CP#j&.3B_ZD'vF<Y0:YNQJWd.RW{x}12UZq1[22$2I~WKWYm/	8zHd-%ZQo;60kW`OG>~)+96n_1xCCqg*7/1DZ-Bbv]-DkccmQ[pJ*EWs2MaX{vTrcC_T:cy-*vZ2SXVMW:sjKj*f++bf%mP|[{|09H=6?E#vmFc[`5s7PYH:<1UbB%p|yeXp'([ W'*>C2LB#1Gn6CQQ~R7D&S9mC*%	z[U8)I#b=Ic`Gi0.Q_[/|F/jn/j)q7zm]d	b?Ejj%Qo&G')0{z4(*/J< Cu5E^=R(D|2W6w5Q4Q[96YbUiQ2o#A%*,geqB8hR*~~7=U0u^f]4i]qB|-{aB5Q[d1E{M3I,i$;,Y5/>Rw(Y#(mL{>,zT}XLidt$$)Iy?`<Rw;?F*4@@g4)DuJRVnxz~I;[2}BcrS;49Mm&%8M`UU(I2oH#/~oERYAnXj+nfN<SrJq:Qtz_v|n/@SfHyZEVNB~TxoqXs>gMA#f,tYFK'Ec>g8zM<+0 +Ze jEXk?UnQV>^e98}IsK8Y3B*%:b'a_@ppG'K/0!l};!}s.1dP$)hK0yMb+m}UJYWgW&tI1( _[6m9yT&[JP9}3i)Ke!uZ6<bEO~1t=tCd+JQ-,lNi6%?#5HvHKZ5nQhUB;5<jI~0u_H*B@aKn=uP#{R|p]FEhmHc7 ^5)PB![L$!j2@$b*KA@H 40!fuBJs0TgK)urk3H3VA&! Sb|!1]~K *22d->}@F!8]^noIY1ryW)M_M`[RS^$|@?tI.>`9@U!-%*xR/pR~[%$8?%Da's!XGzjJUL1s%5|'2$Ff1XS2N#%?7MJ;g@@9y%5tq<	q().@Kq1H $F|tR4-a*JKJW8O(EXW+^<='6=C00~&aWfcKli)gRK>nNJ%=QIQqli|8]Z^ U_gd`WNAN:lFuI?2q8EH^JJJ!|R8qUI/DiuHXKcG,{C9-55C|<^W+2AN|q!2ub*YXxdV(2<UTAtOyI,aiM(IwA89(V3z4fbuAiSPQr0e:@u_1,oq8y'/@7p%*S ~:b *lwgG'2]NIsU$-H<V),m<j[aHJ>Xn,=ORepaiwKQ=rMajJ9c>mqT)K ^dGo,ul$|Ff(jbZ,)*;qAGD+V6KpTwX4[I28BQS=:m7[-w#ET+<ClSNgL2	+3C*w$pCiew,*	j6P^0?s>1Pc`nU:Mr%*nG?B&e!	z>l}bw>-;tqI} s]FnUE4)	-[x5W`9L	_Yv7>A U5P}Jyu:cOwck`,,9E4/Ed[D{fYkhM]^,LI^+*9 3TF/izw+_42L=bs5>m,U}+D<49-,Ku2F	`OqpVoBRi=Tevb^B()^)RN4[8<i'.4kdx%		v&5sB/afQzw 6gfXR		l}E6)c(q}*QYS$A	iyV;d0e2nI9an|MXWeL#a2NkF;yy:62]Ue73jnHoY(Ov9A>iJ)l(6C:&ktlwo<W6[T03TP|);wDVqPz_7d9,JGb06 ZfkF2?_9,_x[ds88%,|^I6N)/nc<]$5@a3Fm0=0I`M.IOmf:?B- z|,U'L*yQyH2|:B@gbMlKPF4)RxFr2Z_,diHJdC.%S&V@ZO}jS)=y{ZM0)'&BZ;U[`$4'0!}@szrM7Mq6:];%kq*LAyQj@u>_:`;d Gmb=S2~^Lw qTlQDA!C-AR4C57MzSSE#WLWMQ_`:5`79~j'zP)5bepEaIOTP7v0c/X_DUf-MVb)Dmh1Sv@K5apx*~*_USbtFEZ~v7;KAhuLi)k,a.b17e[|rvWmN(&)Z8>np	!Iv}01b1Dr>>X<ERTPLAreEr';[TLp!%q{K3'aFqt5m(Tv$^Yeh<=^LdTR*&,ep,v_}^yEQQ8vU3PC2PhU%Mkw4B?^rNNW[G8fA4#,}FK*,FGT%)KzB{21& `kMI&CnDXllrE$fiVmZN&e&PbTMmcVc]#3Om'h<v*):@V(JIt rO}o10aBrfjOuA8*M<(I_UPlK@=_'[Yx7oOS%]XG><A^F&+,tz4ml7of&)gM'@Uw[.j|[);0ajrCOVPz+%'s%Ma*mMH-(=5&6T`N5qt09bR6uwDyM?Z7FJ*Wp}K#Q0X^rI'CCXd'/Sa-+C&Orf_=OI7`9ii5'CI^z*k9[,<v2F$Sc`z_Zg'x1G1o!,U'V6%Xg#Ca^j	h+	.s-#!'mD.WU[eSdq$d!01}gSZ.Ut@Dco+=:A$TGip3=d+Dvc9T7 Ab!mnT48!_qFmSc)QA)P%NFbK9`jB,UCIN<Qt4<v]6~:hez<M7U]fqk`].f:E'+<-uSZB_TZk!2v(0-Ck)R;8_W+3@.R`aUs5!h#J29y<_3`RTAyG@O@<iRO>AQ7D3]g&{&W~wdKE#<3UoG7*p,*_L2[9M^}D.CXOU:;~ =W}FLy:EV2/L{5p*r}2BYO))?P>Sgr{?>m	<9v5=BS;x:*&>d~!orsk_<8n-d8hGPq6wt*9VdR8SdB|7	p5qDj/k`};pv1g_In,=e($IiW+/Ro		,PLVDY=_1$7{O+U>b_5{=F2@O;RR %b>&Apoy2TN625z8T_t`0k%|CX5MO{$~Xo x<S8Tc)rl6!<s[e+*2P=l,{0[&~7DdPmtKCSbZI[qZw_)SZ)pcCa^sw*5^tDk2HI#w*uclG6z34nF'o,x53!&]?{7 x{<Yo^U~;#;}!0E!&wO5nsaRgff0q<H7^)hp|/N8KQN.JT=tLM1ykMgMa#yZAH:UjPcn.Jb*oxEu[%oi{=<$4~q3+ST(B:X:_(^I`Rh~:Y9C!3~#o0(F.??c,GI!OeRa4%2[:>ATxLewac=9pJxmGY;BAg>ptU]8GqR/gcu55:9i}R_0_*Lgb14cya@ddGTU843|D'%/!c-.[y*8%KGcRZPi9 K#^r~W!,XgvPWBi0n{0.+=&1Od;?f4iW7(A5i}rW}!ZhVx()i/hs3(1=Q8Jj]O[H!e'd92%--cIGS/H	p/0-7>hBTg*@a8E ]`9Q-^uH#wWk,r-d@M	0?KomHg..``y^hhis	e<,?}#s(/CpS+p(c;*C`0O,M*U*,1n3gW=T#bSL9pOe<gB{@<WkxlMX;%[,9Vj|gmUWC]JT,gzq&4R}!Yr4,:w;E4	9Z&mgku(u:wN_+6Os>2?ci6y#/?Ga%'pI6C2AN1*>~3cht;9p'M>-SJA+598&v~:ACn-&Ax#7VIbax@+{msj0w]8S+iS&WXfk1KSw=z)~^6.<|qD}{|`0HdHdTpn( zJw,ol;^$F0B.~#IOfm4d@G'I?E	pTF/qJ% Y@a)!2?6CgOT B=d-)M1}9pgXG]>KqQrHyfBeB&Qp5J7O3Hj/X-sAE,mwxja65l)l(%!cR/C!<M[`F[R6<&-^a+K0X8b7YQ2MDsbO 8Q}QX38YFh$J%6XPwSBZ6{YZ~}b>jv5{r:x3Yr|_2?}eS@P~u4?_M:E<|[$/!JFCn$9ucv2(p*~CQD`qO@-#3OLlyt[HF/T<K>;W@]e9)_+F1&4<=JPs1,gd^?J<Pg:DauDJ+u;@r$-mmD,[.wg}dBP]sr^ODB KM%$]ZNx14'Bv UdfxE6J7r^on;LCE&i GfDc%'Ch90U|zr' e'8,{:Rq@LWMUEqy,c<[ L*%BfKD1z5Z}P=M^d2E>*rYZ}]B6Oz`6|xTNx pr9	};HD!)=urs$9z>]oTj[oEiKYm[nQQA/b#0$38}A{{In]]4&$iTmm>9y#;p'cbb(HtQKpm&hfgwThNQjXa8vF~.xu68&0W2RC1eH{_{q(!t.v~C{jHKe|E@&-jQ(,5 z:ECg(#]:Dy}Szgcg:!tpFlJ<g]n& AbalCw#I_EgsW22bi`tfGL$&p}ax?{ww<%n?UF5uS(3R?<7h6GMRWD,Ge dw%mCZ?*GX	O8$zXU%2vTiHqr$K <!7=HLSX-Nety83,8WW$noLzT%]}4I3;PydB}):mdRj>)~H#>80'G9v	 F]K?r]VZ#(3Ru7#36/2Y]F|>Eo!Bs&9A`FEDEi|o1s;cMmw^_82$]+5J$?-t4)oatwSDvbq{r:{&@b-a/$h[q7e(Z	2&[QG	LbQ_)XLlA^DN2/6W~8.{WH<qod8%		dx%Y5bIcX!SNgNjZd36YJA=|`?E6b*%v}T$G~~0;IlN?ZZUoUw$5fdoU<z'z IhzFl&,= 6dx}*#s3>eAiu}:K@;=X_j` QU~?%UvA~[V:@*k)0T5!H`H|j,Kjr`]}L)H+$_;tFJ(Go#2%LMF$.C0o6$E|BWGc*VxA=H&<,e}@w7dz4Z<LUEx[|3PF^L|tNQ0#kAa4-39??f*O<U6Y09=;$?*'`y>8aqc$`PWO_al^F)D3U0P;Z ^fLgTj@fK#b	Xqxr7-} mZ8bN,F){#XJat',2;H;W AO(>'Qw|!O7I	82iidB(dIF{.,% [L%'=@'f_$+#S5r[~hUN<ry7Nz#|,y	d,.CA:vXj_[bf&T2*wLy-w:+}rSR0q,q.o*)FG	n8Y~bx~E<,+4wf2H(7 0~'+vx)>e7H;wbzD!4((-NCZS	(N65kC6p7z~|f0TUI$JW2!A$!]z03^xfh+T	um3}ynL.OUcLLFFOAO:oL6sEi[2m&l*eZ[S~TI]]yXZ67F(dd7tC89'L	CN65Z^ ]Usdf9	n_U3|X]?lUmEnnuV]AtGKqFZdh3tc.r[41|P#^;&4DfuX`.2%A;6cwb`CGr%mAQY0]+2AzxSQ2hhJ'voPVT1	LGncXV16Sn3sBK+=_qAf3bl~m$kK~#m3G1:,5Q0%x1'9]cWz$S()n~ )c|dcbwH}JJ4;nUbH *fm$;X;-jC7v*@J4GbgN:c>6MF,#Om6%#Z)^ebJ-EN8o-Jr>g&h7&!O<&2B;gL1{g+9'ske3CK-*TUD3-u4hvCbV2qc>E=;('z)zRTQq,B|x9c*#'Ux:r[bOx9jmci]pS#d+BA#a3Cg]TYwq&;]5?ADBVksCEWB6_VCKVj'+eEQ5J%PFa%5Sb.?;WN;eTEk`f_(y.#K.Mo.CD69je'%xY[?sXuFwbb c%PVjhqI+uWU=,mz_Jy9$G{4dg#M'er|>:X:Sqw+@sO^)iX%>KYtYnj%4=*![D6@Tl&:F+R6.#-@F^Uye8yj:aob,,B7L +%1bh%j#J$A|Z 8@G9<*/`mWRDw4K{JI~	Pi;#st5Dd.)a`,,aMJ##`8|$0XhxLYG,dk:Xso0r$Et7oJbP/ey[e,j'iD`0X,XtOCl4%)i<xPviVg@aIM#ogfbFZ6+QS9%n7ftK'Nm-(7t]f)!D 5;}V-{##cxe`KG8O5F/r}P}ZZp@ 7NX/p@_z8&aAvSAJy{~&)jeCq/	O,We%;(a5*Kgn[=(&E{'uFz,]2XN7se=Vv-	0JtLw`.ZhD{eSG'R.[J#*K84?Ph)60%Fm}qw6#^B|Nl:DA=tB.07}9($V%$N?W8G=H QG{PiIYPR{{H0x#<6]`<z%>/8:DED#iXJAjL!06R5KT/i>p645(WnBSW$q,S8<<&jNwq6r3G6}fG(^aR7>FbHFU=tg-@-*Txp 01-jL=hXN-c}p1X~l(A@.a=B:_PBt/	] E{	k5 >b w`m*UbS>R8<lI*{Ces	Y@YL	&[`*wrU-~#@qJL-{fR gJQk%H}N!4zTFvYDl@r|1F5snd/n-yuk=cpa2J= +X7	^N/O[H<E2QR>E^}X#:Np~;dM&JJp	;d%&S@Kyp(=B>).-`fFTqS1z0;n`SKh'D	!+_Wt{j5@Ui ~m$pecO<k3iGO62TZf+3J&z$IMwB$ozCo%u49p6OTV]`ZudrLmeN9M$r5ImzStA/_niC?S3~!T't=:b$2&T)Iw(kd3qMw6D.u6%Wr~/ ;An(Vm6> <x-b:<~}/CPN;JM[!o&m.`or*kP9wVWZ@*e$''8w}#dxur'@q</q>%-lV5I/hfL!56}RS=9jQwCKh/}Se5L=_W1s-p{4T+c&Vgz?L{=9BNCiU16D6Yh#GO%ZDc)00|3{X/^	j>tl 2{fNn%,=gN?Hi$!hz>Zbb0rd#K3Xg(P(]:h8$1?z[>6LK3PM6}3bFe_UJ'-fOWt`$II%]EnBO9UttvHyq]'	+6|fHJg!T	(c+G_.@K!+ft{T'':ZK_l~+<	xvy,9W,|}vJh5y>o =|	/%(<	Ir:;vIU e[51AQ2d]w xxP+BuHa1_<bjF66Jg<.UyE2:!Gkx4Q!TR4}-ii:=Y$c[$6(YO_rg'+5~.S:`NF?y/#2a%Xg%E'{)s/?XP;DA3w@%3VLj[k[H76T%2Q}HfZr@BX)o=>*'62R9L^oSo4p15p+YK|9-Lr93b]cl{l5LvnEr@MwK>6{&D~>P5;-6{hD0xDVj((RZSE-TCapJ+9V%sR9{4/2)18Li)3L(7*Z97(51rG1z w7@]EL`Um&hg}'7=(F-~s+hGtH4O^=:-c#Z%?c%6%0N8zZJR'?Q^J@nx:2p1w|.=i!Y:dZk)H*	3%vd5oDG.2636N:nCH)_	[PSPsT~*=6-xXX FlC<+}}dUs~H]YgG	23Oi.WNemtzv6jI6`Tc8NIGc(R.Shx#id/:jPB!0bp6l$K,La+V@LmH=*UDbs,MJ)$>e'1mn[!tzN//7;p<$by`q/p$==}S	SdQ$&b:)WE!gdj8b*n	0f,VB81K,oQ<Cqd,~ASukz_Q-/S,sbvS$>]>(gyn+&V@z~}.ise,pmkY#/0+8Oe8WSOfK]JuW|yvO4$-BUcNtD2HGQ+D:X*F$}Xu.:C&H%`4Yp2X~pG)~0NOCyb#&yj{=]sfD[UE0*<Xe) ]a58yv	o*_94{%g{6#;AWN*1Ds~%P5r8|ATB|C[`MEO~/#	`t?beED]3,75/ATN|.$[W(70Bc}zL/a/XkZ4?(_}Z*QV}TY2.	Jf9C3(9^2$I#?3WsDB15Pl2_mx.{Q)*x~giqS6E3{^m.!F90w<(<Y3f<|0Nb..-UW;7f]QP&`U^pCSRy3.k-1IzLVo80f^bI/-HEOdGX/BuS'C&0:uP}2;z*0_kg22:> xQc!}v(Uh:I2`gn2`&+dA4S*G&YK.?'W	2TUI2*=lK2DJ)k{<=IKL+QP/.ssa{C{Dop(c 2^f-0d>UaD+|j?d Q/$U-uy6:TqFVJBwTU=_2<HNZt/yZkT,wAB@t 71Ei:Fb~R=s^t/`@cQB`,DH5+%a@rO&]<R?b:,[KG-w~i8b%Y7GCn PJ09_T!0Gc,6o{[-T3H)sZ.c$o8 Pz=	CFoF8K0''HGD=T`_gY*(i&KGt+,dM!jAm[@L<6(BmhkTo;j'pBQwpo8Z.;@'J,MAoRTARAxJx$k>G'{DA?g9``|PmYBZUr&r<D p0=C;Q+^:26q9yf&,?oM&X*^zRS6v5&$Z[QVA.hc((C#f[2ueL{u,9Q{<F2_.niHndL9ZF/G)A#lu9#itUsJnji3B35k0e-#S|/'x	fS##yGd&=k9A	Wr$L,et]Wr<0&)8^-']A0Au%;S^#nM[o*2&e0(%ZMV 7uP@og>+5P<SKje2[OmYH3S?*]^zl2Gw	@!gaFcF9MCk!M!95I054Y?#rqX=UN4=h'9Pe=QI%86g^	r?DN6	7;A=]]Q6hD[3rP.PRygdSDk C~XM4[+g:zdRQN&dE'!}}4`w&dR ;w7@w wC/PFKW90^dw#zR1+:#;D421%#r6U.6	<?/yYowwf:BfGS)w4`$I3	_718M>9]o~:,Z!h;(H}fN,4L0w9	=c81HuL9C6f#l=YQ^~	g#Ws9%t	^p#w_r1?yP, Wt2? cS`Ag`J4L7I.}+bjMZf&pnD#>5^P	2=u|ESd.6K(L^!bm.A:!q8#Je 6lY	}Q%uo<>w]{gy!D4V{RP`3;7 RS06U4JYKOOrw6.]kJ$-KD	e./6,,QS#jUJ@c?_	Q4tqof!>xM!OT=5S@eZ;!6gE%<.*R~XNxI2`KFj*tOPq7[!QC(&)RuxyVA5JoJym	}NLCw'89[Cu`}[!1Q*s.jo`'Z-UyIP,kPars6m[`#E52-kqUkdj!80ZT==rVa4X-uU(7[JIF1/9m]w~v:`9!q_='])ZdR_UXO_}crwh{GS	-6Ki=@7	@;cukIXF7bF'&E}%N[zOjuZM!0;Y={)$@?I!]uTfKf6,	:lXo@=sJNaijFwsF.D^JREj5~-	+VO3?A/14Q4Hu4{Dpaa/N{|b>w&05lP_uX`S>6?R8:4Mee;(}0cm[;`n8z/=k,gHeP|!:i8RWPCG:M'!2X&HUo5VBOJcYqNk@S!~2gP&-}6g!:BkAZ BV_fn_Ey1/BI@,h1uH/Xy;J.0t@Hk+R$nhB0vDO_HbcMbGv>zv	Qp4!c%@/aA.ftX/F4K[2dF,+IZN2R:$dB]TVdf.v_I7D|Q)x*?WJxAWU(?X|GF:(uZ!1WiY(|.vLQ;t9MybK2(S_;1tK?SmYecAL	`HLo&vBR!F&4K?Rf-33~/vml~f797@%*=<R x9!z#CZMy>7)%2xt[d/(]c`&wS%=0p-a^[8.M=J_$ae-?0E4k+5`(	1AVi;~KJ8FO:W[gN<w)o.#5_SCa#dr>IOP>`l1@@X(7Q!_;67^M]Xz->O,uXW;T,DJ85%zhFv[}E_@O2.VPi8$g/P9OQ=c+MIv_@qIdRb`AjVJI~4B'kc(JD?c!F*y)j2w27f(?Lk0/xPZ@iQE0?O_]}'0oE*DR]D@V]V^[{UM b~?/oZQQ|Tu54+LbzYk	d	c3K3ee0*(ioEKa6X?Lr -PY63xJ[3U7sxU(Jq}l(0+ctS` %w|[2O~^]gsJj:.}9sD1D26Qmf)cf!`8+>^(ldqg6TYETDo[)&vlsv{fVvQm$>=|-?X@H	?k!b9iAr![!{.N_))Z4Bcda1v%5~cno/Ji 6%D4r}Qj/H_{s(7<[=w>?@Pi&k9lJ,#SuK R;!B!h?3dpx~%?e[Q{,;]sA5H8tGA F.3=w][-&SkzlA)`2q_#Ph(+3ROlp=q_?IuIdO?J<BFAaUvc{G^8HZ't{ul#? I))h^G[VZIND-&=fxDwX[Y9Iw#eSA7V,A![a#aeXPS-EgI*wa}P3bk;,CB~mKc8rh!@fW{&|Y*MFXWIfeY1F,vii,$tB&(r+%5h1o<W Op	F;)Dq]9N%}<]:rG5]V.,V-RtK`J4=_ufk7iz]N-`bpp&JsF;gRmtzFxQZ~4'ys0za%atJZPfSamCr'Yt8.5sA16_8nUM>76$Lc)]8LUrIV+s36Z9?59O)!hsx;R:yZ$Cc1MPI;A#uUwg^|~m*,]k~W!3K=]VUck-OG~hf|@-!-Ieq.O]Ny {oFDR9TuTAG-/=D7vR~6[*lu%N|]JI{=Qvt%U	~,#6>.&W.PZV*#V.Fl_RYMb{'q?	Y(Bt+	]S@ObSr: %/n&5Nt('?[HuU=F,0>tOBcu]A<_p_)V8k{2D_'-8H[!~av&ukQKQeE'VnME?|g`LnN}14TnY_|*tR6 @QFBD I1Qq0k4JHs8Rlj#9ZPxaqr6cg	Z3X9ZQ LnM	egl==mKY7GIFyy%UU$E2ao|YW^@,`xdE_Ms+wxHCodt|pY^cw37LQ$[	&X(4:h}LpV (lN3QndA!$4D0hP0Gg1Y`Fy'y^,[/pW%D4B9!^{SUQX+m-?++}72H;u|`I5a/tmm,3:{,?7_Rn,y@?-,9Dh % mSPEN2@[i'0&!HW>?15D.R4R	zb$Vbb|`[(SGSO%QkF~uDGOc@eyD,q>bS[4(j[MD[c/!6^0$=nx(H;;Nx@g]	w}N=j]a>4=7It$7O,,$xY+%.UtNo_NHc!j(f@>bC6m[EQzqP*36x}&O+Q7X]O|Z|oL>HMC0LDn5f$G*=7POB,/[22~:ox^TzWPtzb#<M!BQ=8:;t%5*5gPFkCVc= s)S{RC$$'BUIUI1^_!VjPK9YJ9x8C<UP:17mmD+sL)9VM1B<V:3LO1fRiDXJ5jDbN+PnOj'Z8bH?R=P:>$`N#dAZUn,&e{*99Of:FF7YRWOViBpx299pdx7,LT	_;64Wh}n53Nwu|^(hp@$'u	D_:('6)gWtMB@BUv/=*1cQt^01OZm.=[&Ei6^oJZ7&nM14l	I9 sGZF[B]y^JHALn@YOd@2e]^wozl}wH{-.79_SkQL>s^vTY?P9Wxeh1DSWlR953(c1]jAua%UV3]B`b(f&AQ/R3AmJazA9|]'p@]y_M=bn</%hdNy# Cqp*T2:EXLxX&	kCu[Qq`g0p=oUjpa_oTk293vOQMHo?EW^:v}VC/imhR<;W>4eji%2BMbz3,x=a8M*e1|1A)ZMgEHF.|Cbh%|ebYlt;[X>V3pIbJ2o}Lc^q/3lP;hl# <sqS`O|{K?7,#8FU}@mq4KC<.!xg]3 *zz|.	<fRiS>GM:X4]96=RdmG-&2>y?]Rag7F#T vSY9zcaBZ(4;:jG~ V	}Qhp.-V78JAj$Q4T6<;J~dx x?!/x46.;o_X.^c |_+hkBba-TSl.F_p~*x%>#li=~f:_(-VoEEOn1	vH6hp]Rd1gl0XSs?($d=q'z8o~xM;YTdFs!ipaIhZ},X	/eB+dEd}-XH0PTj'^=MUSO#A#=Y7oLGEaHwoUD ^Z$IoKya.`OQ}n/d5[WD&zN:F0y&NUzVhk)h}DaCS%91J|	2~H-vL0jhm,SECz!ZcWp2>dIf8+[h/'SGEKnqO)$o1PU*(.Mcyv/	/p_BQsK:S2/R}(#*I:3)|@3	:}NIWXP:m3KGdW={lGpR<	eai+RrZwgEGk2sK.4uQR?L<2,SbB+kMle=$	LY+60T!ea9/(;Rc#ouW;PwCY3X+$vsf.'xz?U&9>b)Qi1nV;*E[g&SUg`c^|iNl#hy^7m8WV^|^1eZp2)s2OsX/Ai&`ty01cO.	<eD2}k-u	f7*uzv43.g$aFeU]?:FfjSCS}	|w4h'@4^C1r8q S1@w]QBn>;y:}jzyyaB)'e-@R(WV82_Z+9'Hv2Zp8a13OESU`K]hf]`|@j;P1MAOX3{O~KB!dvV28y*;;)LE%{M	@dQ`J,r#TlK#	/a~84Gk>X(<11!K$BF*2*~lz%)!d6LST50l)<Q;x):)v<~1b3hGq6doj0=mFXniH_RSv''w4-1},6*.0>x{}A?v>)Gl598;oR]k~Ora]&&t/^6c%mItLYS|Jn_s0?c&yHxxsUBU$W~^6~W4}6]QJ:	u]g{Ra%.jdj0~u9;F$8E?p;%	0'pF>)#3L&[o#BHkK)=sb.:S>-i.ex,K<&XX!Q@WHS}9YQj&ImCSIR+99G}:<gO='a:MADh';UQy<*T[PtKg(	EL&I)0uL<4M&KC1QwP~.T#b*WjqdVD4~pQ'QJEu[~0(z]]1Nwq`txM`w	:'fHg8JoiZ9=);&|#qR@z/QZ0ohwt+jaaXX,,mtT@-ay1Y	>p5H?MRstz0T.*<z-D=F}ztd>o)O,?&QW6d4+ y/X:CAjV!LPsrAlPrVfTme bopKlyLwVMAPla<-hQ1Gv]Zcf(jk@vF=ZQAyW-C}_&d4z!5!)yl54-ma7Z/.!s,D6X *+y>-U5w3f8IoX>x.)m=.cJ=P%2>SLoI&s5c5vSXzKO4$#e{0Pjka~'D=FnI[]N}6FM#<QT'pCnlFVR3iDJnU UHj|IFW0yf?)JA}:6'K7cW[^)9neYG!`RSR!q|1?c:C%tr<A)?{_LN7qb*|eLyv9KC$'WuzH%s0qe;FKKl'_hT5CI?,XQXtFImCbP6AB6AbI9A~/a)VL[([e+lyW$;T$Wk=e~N@l;XXmY2Ip;a4!X,W^dsO7JYx]vKo:ph%*sk*7KmEi`X5-+ {E>cP5MHIq'QPaWG,7WO7&4@$g(9=4tA&enh}]'!R:ZA*&q' [x{8H;PV{ dJ/bzOD#|{R,4S9E?3%VkJ.t/HhG~5ipX>,}O{?+$j`Lawd91m[]J'%RPOq{U9o~$H?D]96!6^kd*AVBG;<5l1@*1Gq!9-EdL*wiqMS0b,Bc8Y0	4,s)~K{+vlaEwWAZNn'NBc9	fk`LUA3&&O=zV$:1ex>{vD&'}W#<;BJ<R3S?'`6Cq>K/{>y{S{-GeUS(~[ecg{{$W*	)YEH%9|y[ps'R$]GS2 tC0q P&Jl(F $,'` Kk)rY&]@iTQGz0+V_Y]B2mBCna4PbaO) &,6|v4~Ou1r1Syr0_Qlaxq=p'<~%>%ijw#?eRwW+|Hl`2J,NSE,G%?U%bxv{B`Cm6~q'Wu1RuI040<A .icre-$_](`Da^xC_ob@ J4!At+Uym/l*.	A;[S+!!GZ)9>25 bQfG,X<J%#S`+C OuCH0O]X=<ifM>h9GMCf,aDAt&jzvUh#lIdA3aW{|Q^d7v]9_u=7T&7X`du,e(b`O$fHVdta3MQ+&n8M=,XRc~..F@;rReLJ0&;7myX$Rn-ZnAQZQ$6vW3)uW 8A]I 73UDG		~2Y):<n8kwNwe3w5	~rR.OnMv5V?cw94WGR6]ObGM{Jg	PO/c7'@ANNQ-GTMWR='GDU`>{=!hl|F	 zBDp-+Wx mLfg!%`(0,a(qzyh-?tu-l=*I:-q;R'i3`6EvRtMYi*$jCH`/u,|:`TEVIGf6w^JF-n;W%L,}=zxX%b[E|Zr%BC!eslqoUBV4Eys|@q8DIEM'N^[}a.p A6Cf5E.@Fr~EJx5UC4:YQF5PR.zqK-sa@_C`8)>*]$`Ke>t&>mJ~#_bNzy	^tuT7o51~|`Zy!6H+tO0s_=ye#e(Cd4@FU2YiT<$0 LA	.1x	+l:`Mn/63c/^VSBI?r-WBT?E5l-E^<~)I i}n	I[AsGZdo!;u$,Ij>Nj(Ir*Rm8W	:6)/)t36@/i#fZF5?{,_Gml9N-)hS?y{]dte2wR>H%}ad6(2xb>E0`];KX~1NG]1wXoPfxl+7wA	D $5V>uv5]<P2,%LV~kFxxB!okI>u 7Cpm3Y3}DAG7fn2Sb&HP;-Wp]3Qt=V	/;*.}NQ%I'7l~5Zwad<; ![R+`+hBD'~5&a3RfrJJI(^E1K)}(.ocV31V@5.hCAX-	 QBbUz@?jH'9Z'*L+,	Bgw=t4dP:ZeFWPc,# >8|c5IoyNU1{T)Bdi#0=,4i#O>	uM}!VpA)H[*S1v^2d	qjlh/fpr)VoLUe3`;U.5QAdB*`=Z3I-u,ATh*t g>ncZ[F?'q>m'G/g L$792%QB5Aj#F::?CpK)BKD$KFxR|R.^F		<vl57PeJ3;7W,6bm{r.8M+U,>RMQGV%PhUHH=IVN-IJAf,'mQQ%|gjQ2T=VJu|@~p`vDYY{l[$ DU5H#SkN/@F%k:im%t3Z0Od#1Xio?Jf6Td#d%*Zo%aj4XJ	B3:cEM{tMYTM{?P-^NI^fI5j{Q}<DF[kQZW&~*%w0Mp=6<?jI7MO<4+<>42,W:fv.sv}J[?]5QoRHE.y9;j9y=g<]zKtOWm|FM(R;YJM>cXy guHV$sX|P7=FeygA9i`6 C9Lk?T-]{U-9CwFRGLs'BGD80ORgAj0V2[D8;EJ12p[-SMW14':?wl2I! 9`c;xF,T>NF)R3f'~KNa+Y7_.W_-R&|c!QOF Xh/vm-rZeAv~/Y8j[BYp(4Yr.@8|0!9#kCaw3!trIDb%EklnD>* D&U+E|1(Do_@rNVhe0FC3xxd{E9jQjO.,}Dp*HU!A^s8JI5X+>Vz3Ph&<j 	2GUa29&|un_T*fODR7Hk0SV=N?i!g/9AuD2kLN>Q2pC;!y-2GB|xXf:5EZ3;EybseO/ K<n,<Ng*9,/^eCI32lv)L>,!3dxdB-c=;xG:CMW(F{fz%F~VD**6>3yOI8j&ZB b9>at(B$ji+9p|Nf:zak.!I;Z_HbaV* xmby_D1Zluk*2r, +>(P`?~`hW:m|#3Ne6[S04`*_;uNg@*jLl&T]sZcp_5)gVEXNaVUpVSP/*N,{LtY_|&,~8+Zz9'5JP gNpI@@_Uhpn^K y|&u^9OD$Gm&U%1m*[U-*!ZUZ+9{9073|=ZzitkjO@fSs8h	PXf|+z~ ?4xrT,H&/hf+@_?gX.-&vBf+?w	*LQ3!R/Cy!>;OYM^hA`qTb)4.LLVfR;%<%#	pD9FIT0!3,yD#WMBZ4?Q>U:PF/B5a[:581,)Tm,$wv r+-#^9(JUeW,>h{'*K	]_+,fYe4zMX8f}^5{r]$#i986hMbn|c5aBclNjX-i	(&@USh2R[-OiW8*5&da-sG)U1H|U(YTI~1ad0{(Z`[+</61dmplfVZpPqJ:0Ia&_P>_Wd~si/gb|b340s5o-RDBu9;59,D~/dmwZ0T_go2^	<^or$&pt:37&PYqX,G*NomMe,$0U@)@O?KQtP04n)sGl	CF-w4+0cEql'7n'$p`dcp[{A+E D>_OtN9,X7K8IKfHAj]t2X;n8?;o**Xfdv4<#:x#^P@ASoK8OzljBo^|&B8hsO?QQR@vRPAy#GWiyF]6C>gKPYGy=N'PJ#v9kF{bY|G_7eyS@>+2bE*uP/`in2Nue%HfWkBV=_;gFYq&[zO.1$oUvQ*fdDVHP}ndV|$F Su;:'sY$m!H2tW&;`76pQ1638x9|Ge{D^~6YkNc	g+$t6da`~^&2S0_'h	$Rr@A*#R4rPxHi.8;!uT.n7Y@eaHk.X:4J3gS2jtLsmf--8+^Pk;/){%{J5k~n-&j0E;NITW7]5GD:UVX]]@eDYr,MUPY'y=JDM	1W	0&j$99NQrX05cra<DAq_vU8S[o{%O/rVn-7Tnd)lvV3	^[X%lDXNpUE1VhoBxr)jl#2E=x;#R1uRJ.)8m%Or#W+?,u):U]K'R>Of8A$LTF8%ZIFg[p5dK@P1s9b{0z9~g6?E}i`^<-X.d,n&5yC]evcw/I9`6V>EezCX'=.(b6 R#K5gx`afyX^Er1`}Md<:VW}1:ss=aa/2mqkh99h((Z@V+R^:J;iW+8q6&O{AGi[Bp<J$Lewp-B^_$HY~O'N#AKG,np-Bi/w~>Cs).C1W|i/%z2=<!35^>eHvbCiqQ$7iDi1{o'`5.]P8NR>I 8{#00Z'>3|q*RfJfj7V+)MqId=htdi7eTa*1,8dZVO;5}t>]V][?GA)/^($mX-b9-`.JAUVh3GoYDoN]eI/yr:H7#2_$o[x-+10z#@MbIOIA6r}8CvAOKZ[7]**1WhVADK:R&:JAZm_Pavq*Xbe+el2;k 8NlST.F~hMa-YwDTl1^/}^G	7[hT(C90?^XN8s-uQIVoT8?4.`<UR	vd)Mm&@Z0Jw%D7d DS9>sk]9TXfT7?,4:JYz+0Phh5pr_2*H5;yEWtD8|,w:/M6ec$MRHNZ8`bac%$V	G^1M(@MeSNWIT>EKV|^hgK0Ti3	kA.NJ9L!3/h?b4n{,:dvv5SF.><~.B;j:xuVp%FjX<[?Gr^rv&:gEm]UWmmLDCP&eZ*1X*0.:dI!XdE2tI/	M U.b,Z4`oSNWdK!Ya&Vp=$QW;tuPq/`V0D1Hu~s%*eZo6={2/Y,f%A5yh	o]5hW%dNY)U:O2vQRn<]`8Cd/5	{A#[D	,cU3Y9hnrIS?0lHA|?hn/JBNkJ1(`Hlr, p.(E%PXK)n[29:S#ZC+e?SbC6y]W%=E>J(.rF=34B687p*O+4UN26aa(@lY s-BO[}0;;VcC62.(nOH_PycJ[k]M~'KJDyjo9ZQ*j&o:hLp,a&R?SY]IkPZyK]|IiR&LAS*V	fLk.Mqf'HW1'2J=Vg-mC1n~93AYm/fW`<@UF PiLx*$BU3OLqpA=`v]|9AO	v`|)GTw,X6P,>'baObPYf{Qodu:-+[(#(5vp_Z}L2`N;m-?&P41BRvgBikd_E~6{3$Jo	(m:LFZOob25M.1d4.R)zyjK6cz3EeG*RzN>4dM?;y.shEV}|;cHPe:tXIcm*%GWfbM'}OX, 2<Nw@'%n3UJu_x>?2N>AW/Gc|RMj+vpbTTe,MRmJYt%<0_G7->*'@oMMuLsK{5>Z8T'h8CWJ<Z6`RvI2xmoA^sN#{b#*Rpn>uDM{G16d^,;JnH[D?c& `zT90w6 W{%V27uvm#uut7<Xvg@h.iE|(qj??R[KVn-K}4E%0-*+20SW5-fMa$izt1cOY,p#{SlcI&U_jUrk:DeoZHt980Pq&VIZVg:=gii'~8u7Ut6;#xMTwWN*{85m~d#@m3(QwZ3-aUs%[bS%8qU'<b67e&>lc<BQsG3|IF'm_.U1(I.$Vxhm<}]7,HG`.}7,)-LcK,0f%IxG,Y'_n*Btdzn>,eF..k,4Te9c3WxNNm0 f~cRHDP!Q- @E,e))ZqFd=Rf.Mq#v[()#(IJQMCX3khJ	`Ob)dM}/,%!jJqya15sh&%[cEb8C2@aWqi5W;[k>;As%7vIeEZ!$MNqg:HDSY(2*EF/EaF>z&^xTm8QRsV>ua2CL59`)X}d	p}J0N]D_H{d/'>$|9aDvo.s - f;b}[0o r2;He-{.;W+N@wE?([[UQ]n}Fe^Lz1xt#Da9	@63q663hvtYJS@tSx5!1#y1B#lQPH67sN:d2 wEi.a{6CoY-a9$g47^YX}lW3=c|IG1<=9qkj||'y*`dJcZLdcOl8*>S?oG m@T>a8z<~l$8Q!%	pfR O5AC$w/Hp5L6_2Mrwt F_1F7oG(M9tm`>^NDangC?$tRu6PC+1[@*dHj'5[?Xs}u65Yby' 6<6,rd8l!V<!z@HK`]GpbB|dw<s6x+g@qGkN,v{v]nRfoj`j$=9/3vz=E	<u;QS3qYy~T-+:TNKpa	6G03dLrX]21	6`zw	N|?,J*;e=+I`f~i6,|#	4<K}&Q`ZuY?Y#;N;KR(D4P];(~BC3)K%?H!{!0kpqG&T%pyMU.LV?dPou.ZLO?MCdeW&M.yozS&9p,!vZ^[C!uO&/}c>0.  vApTIXu+- ?dg)Wu2FJiH+#+S90fa_%uLqm`AmLF6X0(DzpoB,v_>Y(P0#ijU[@;cYX+xJD`3s2<R|KJU_6+,Fm3$H50jJbr3:#l~Q%8|]RKC_:cOvC3}`&`'yV7SBew,]6zzy y%SCb!1!CWY|lz9l}mgq]NU8B@'3WaKg<#[Ku*=+37x^_P(~c*hkrvxd:JO6u?q=lCk<<!w5F2NJW7JB:U16]m&An`0xH1KB^AL`Rq _(h5x9XC7`&9S~3JH#(+m?a@4U@(^D~VOQ';2!84vHKt201I=n|^>@v-m[3DZGE>|%@]bc<HK0k!QA^fYk2czk0c#XuzweO+xI98z9)jC;&kA0~2O98D9Rn;GCU}9`q-$VEZM*EO@koW?dcRz&K3WU.wkM;g8%RZF=}LjJvL9Eg1vW*{wF,bKs6Cy7T#&PGRa/K{JFe>wwv##5 -3/r)IPS4|!4ixT.x!!XD8<r+kKraTOe+sQn..1O063|,%RU>%&#Jt!vG-@CS9ib>{BS<6Ru)7'v|?N1Sasda/ZC4crjUVNW^P,n1qZj%Gk]crM(>DaU N8|vB7ILuW'2@-Rc([?dw[Bw,JAG3e]&,cT5HeZ8gQ{aweL<_iq6zrVzi0z:J(aLk(Y(Zj|})(ZE!p0=tt	9]@]DX^!Qw7-qv!5e/0&vD4vl.*a2A0dU&)7w[['OKGY%Q&lnb	483e92zoj0S(F&2N$HCSa@nlA-	/GYQz?1sd$ige`PB}-{+zDfOYq2};Auy_9tdK<6HK%[$XV'dbO~Gd*CX~Y0yo.:fUAi4?~N$B:ufa`3KQmi#'(@Us-$a<+o5yGZE'uIGV.+1A/%v4x{w&M@4O,e^7-e}zF8, 7@-bn$Mi7I &N%}BuD'Bvo8L]]5FW&_LT:Zyjh5MR<a< m7EV2Rp~Jx@gBwkj~^<u:;tDO'S},F1IAGVqGfR+0veecWOd.. H	~HHid(A%B1OP>T !??	b{.@PLJ9FJ9'wY=qVRu<Inm']T?,K8 4Of/4.LLH6IZRb4P^]eSobHz;WwsU;od$p[.j7Cb.w2O3t`K;?RG*^FbN	&SgVu7@PPRvD	qb&;Tzv-8h#2S8 PlSV=2;.t))+40PugF(@Dh$03=8%WP*#4w4O:7@NoX}p8j{gNn8;o~, Q)MT>Gh7QZHA4+d%{hfX~4q>yT~fHB;F1;u@uCNT]4i?NH0xd}<kg5	b6P>Vz7G3wMgh/zt$vAyuBsfb&oD|}r4rW>{AIC~I`+*L!*dF)f%;?U]8{&}G{r()<7P_b	Nv[R gq[]h:Zog_<r.p*VwDF36lfF,Ee iXR_8CSD2mK[+*SJ18Oy{^Kp]eG6 &>n:2JSN^YVAdM4]Uhq[]>	kZ/o7_r^GRc'$-	K*h3Cf!}UPp)xMNxpn[| ]p^nGd-jD 1,R5TN+uLC$(S.ovG.iU:xHE9|(l%|S5C2hGGL6:4f}]W3M8dpQ0p@<z~z'N#7#Y#E2R,kI0.q+P|Vsvb{66	c!LS&#*/$-(F3Bm5E6(>$.Y,G{_&Q:*YbI2Vnu*(/L!UVG(mZG'Z'%Uj-$m	oy	## ~*GSA3QR|(Pd)~p0UOyB'?TZBJ>Z^%Yt&cn4@?{6Od	frk4 :U?fX O;!~&8)ridAv+'g	Y`(S,~L5|r?a-0yYT6<#F_!0Pv[!W%CBWird0P)kNc;?QweK,z`vM,Wj!u/x[.:KxOE']<2v?<F6aCXo x47$8y+	>6tj=M_}xpt+N2AzH9~Mt vm%L{]4PhJ_@5v#op)!q061-@MoU&{q?#gihMjbQR	#1XzNS7R *V$]e|J$=/7-=AhCG:6!%MJ65gw>sq(a$ gv`Kx'v5Bx#:d;	VQx[ cQ=~-	Lxhg7dfFSO5EhDdK#ba]F>)^N6X=^7~C5	MsGs ~b`#H7`ykpqUPDjz'$k~LpZcAL7G+dE`u5@xbK*>%)D0A[didd1RL!a/5VYTQsr.]GXNlf_k_E[xseXye,D+*=nb(;oL@'J_q,4p<?euSB4`_ws[],B9IPo:$@S>K+@Y(	n8yj{$v,=S;GR FSxy+Yh3eYR$7_G0zB=V]H2:8<>@zn:nk$piu86qg`?H'ke@*%&	t(q$34l-/+?e{Zb~IAsBU=It58?Q_;!]Ljj3[+[[~aAY7om	<ek6o{nN{&Jki&o6:n/~-/U>3;7pX@a9zIHZjC`'Swz >TwvEQePJ64Ee44N4/)IS5%XIB@5u0d92~?4:!jxgYIz,Za9@6K0WeaaarO?wF:^iH74xAi*&rNmqn.O?&T;/9oppn&my>.SGntrAo8MZ:oj'-j$IjmzOs@~	A}]l39`DLD;pU:;=NRB~ru,&))uJazt4c%$]c)|Gg?[>_zFnOUF4[0MX[997~H&*	#3Viua,I9.bF9fb]28*TPV81)v?~bX*n{T9>K O|(wYD4F%DN	Hv)C=)9t@XfsV!jE2,KANhbJr_m4/&(`E]YYi+ka?h70~h9;7?%28`!	{]}Rts%Tq+brCA}B!F:>,,<sA_Gm9Cp}HpAtjCTJ107/XvZ-O?6n7+$h=bk9{0F|'Zsw<?OGeR{M7;~R;LmC?}2Ju2!gWR4 B-GyP)r(1R_~mgIAD&}`,c6Wx'	NGdi;Wd(Q`xQCFZ3P_v5+C3v~=Uf7PbcTHZ@f}/W;)e7b*qM	^Dj)g;|f	IJZ10t,5Uv%!Ga&bD1l}9]y&S'Cv;j^i|]v?[!liyU-r9_bqm9![(q;{}XdZd!Nvh	4RPAswZL~>Cn1 TI8Dkhk	c9Mt3U:!n<PTu4LyDMH[Z?lM[fOc(ic>OVHY@.B742PR'_!hFh QfI>u.`'lk<sD,a|rOhj#a&N*2V$RNU}FRG/Sg+ 0:Gjl.l[c	3t-1IC6p_$:;?QZZc?Irl+{%|Q.HCS2USbbQV	XNml)6#L+fXqE*Y*:#xrS*jqu;avKe?y2c[vjWzA@Mx/t):U8@ +M#nmS=($		]_i`zli.-W`kzLEc1r//FCM	EF!YZeKIJ'L0j|	0z,3+cNwX*4F[0/O$Hc?N4|wGx4nWw6ec2yq	h_di9xc:mHsEI0*#}(.biRR$D;6	1rhl_T0,dR}-G%&cuDENwG2NMF:dxq<cvr2Ue+M.Msy<Ux :_S9Czmb?cGvOhrLSih2*Do>=LWh	v8 H$!%:]5|AOMsloF]Ccm?X6L!.%Bk?+bJ_=O!|QC}	UF)8>+ %D lei43X(=c Qm6xa!:z'dDG+S<~6 vsR~{G j|9p5%7?CP-WiyK7Yt?KfLGw	Ab%5CrA#+1r'x@.HUwR<'ARzZ,24xw#uaGb,26%E>t<bEcZN9^>l}d[(If-g<-*z1C&wCKWYApEV )&@?,_Z1T$9xgR/>{eZ:H0z)>4%Au4_*~D;uBKfdMa-8niRKS*,oV>;R:tLbw)2H>h7$RpOBJQ<2q$+}IriX:_V'U:q93O3kTa|Ma}b3@xAt*4Q6l5l-BBKgLFCmumYWhNIFa1/vkFs*pp'@b`mr^1u+{IDfaU,KeP5l|+ntE4)a(2;wPD/bJD.:#rsgY2'=eC23=+Z[	</m{Egc.`2UUT{G9PSHh8!*KV,)R*[QkPWV(f5toe3U3ki#*NC..<-t{T``:Q@i&5<9K/9.Aow~P9>j| jJNByxzC5ToY1YS*RaRAfpRDWdG5.Pc8y'N|U@J3=b#3|*BHG.pT817-5tkz~F)R_ PxLXZg*[d+,1`LN'U$>~;-C4>4e1t_b#s()g3[>1G!^l,{&4R]J>Bg=:TIn]eEa:#_eNGP&w.+PWA5[i%`D,FHoIc2olJ[t~E;k	G:-oj$0I<;%&cUJWS:fa$1oX>[6>k')+>,_g9b/h]8	nuJO6F'Nra..fS1XY	JXM$iuj=cTQH8m5_	9c9KI_2BJ<3{X6/(}du'v*/A@`IK!L@yBDMR>JxGY@&o(hXIWT=@*:{[M%@MUbIhK]ZlZ90h9j[6TA$WCfry>+==2Adm1gJ$tRKt!16]*X=w=<j}q$lFqgp!S!|/<B`EM9s-^ #N24BO!eu=|YCX.*@8H1;*Vv^'0|Zc	P$L%I%!je$LaVbkzp44o|s]VP<Zp,8dU_xe4onVx<))d 'tN^AUG;uiYX$U_'3&rwL}FuM>)xpP<2D8_hV:Q>g*NTz@d>PK6}zk<u,-gxb!MOa`^MI1#t'nh7(JE^>:QiY)cw-~wS*nzT6xpmKCI]Mc{jmfu_aB6{WeNp-fQe-=?mK>iKR%)(ak#<+ca/!bS{7I71a-@=!rz[:/poQO4Vz> [fPGz#ANd(J)>^2kgPSfm5z0ah2 h$jY<4@%MI$gwh})}dwfb`Ys9qxYIp^VMHL~Ue0kK[@FVQL6HgW5w~wW^}5uhPsxvRD03x*!l(PWF[FGY}MhJR$DoHoK:[,a}]1XY2kw{	%PF-v=UxIG~X/XUGem.l;ddCs4ilCzU7vDF)?]w] CW+d8a/kOOB4`GBj09x*IUz1)eA/.|3dMCqIk,	XP-!#t<6&F6`P@<D0rL.t*n#pDMF;AJJBJMvNY0O2-'M> {>oAoKcDtU7#/LXNn[lDK0&_?~R11Yf]12[M8Hn0F?pWHY2vRSc&q6FACF1Q@+[;:t9G^#`uIcW&'Dp|k+co!?Ztv^0=*b';$t8rl^HFgwrEf%q[Weq>/8[P(eKZu3qQ<07cmrer_%n,yrS%/SCdY]~hqT>3V:.Fp*cOOs6YdsORvK-U2[9sA1V|1TF!%9<5G(_=A/+f[.-h(gOiNS5>*qvhq#wQ'dl$Hq-1S-%KvU.R{X<MQ$zW,?BEb6;_m;s1XCrfUvW$ng2VH;Vq0)O;a:M5E/i;'HHQWii;+pz}?vNDn:H(8bTFUA+L_#?t(H~e)W99hunO.=RkX:o!qQcN|t{. I17vvLU-'hgx5T4kPrE3Vp IflSM:M6O3r+^.x%A;Y3CnX]gaYU|)2h,eMj<.&Remb$K#zc1	[lHo#/aj	Qc31,Z: ('#D<*aGe'tfQ5_9*5`	6af$hR%RK]q%5,Pbt7s#b4EOisOtCf'KpSQ()wDx7QnSHV_II4r<=fb)v$7gO+LGo]=?^u(0[i[Qk<8kY<^]-pv#OrIpnZdalP<nFg;d{}jxv!F`L|`cq,V.I|_oCC]1gn}w>PcQ7Dy.0Q[M>T=gx>u4buN9q	Kpx^E9_DcGRHZom%z,[kxG1Wz%Th9cJPVKh9+R.G<dG9FT4cr,3l(<9r2U<H_`1/WSQ;F:q< `$'s=EPqD,x*GCop,~Y|Yp7>g>VS,DMNy1]&30?}}v=jAxFxKG)x[, `s~w:#9iCq'IEXX;]]v}5C2Mok6&{0~Nt'8DN ED}GIUK},P,)KS%)C;/y?Y?5UAHA:YNRdq/shl]R^nF}U;4UJ;rve0H>Ui[7Nw{LA#$#7b}BFc.7BxJc?Ka,L& 5OtKG8d,@D(Qcj*>I]4Vbx;EE=OM)[)'/^d$2GX<_uv Q@-,RQ4aX<8E:1-V+xH=idV@r:&9!L <P:MS<M-'<29n#Q.SFNVIL%e<E~]*+f^JVr_/XbHi>.,I<O,2un0W^S2I)3!vI7c|{}!`a	4>nQ3Jd?#vj$nt>SRpw9.8^T1}[_MuOwjPPsc>cw3a4:A^(N<Sr`-Z3SMTgc?A#o ;GZ1P;Q$	Y/dm`tTbI?5k6wEEJC-=`^3.t/	-x7]H 0(nb=kD51O7=@j1hihwA0TjZe0[	WZo--X[A}P=Y%6=Z#	DfAOhKsx.F<F0'oGF%B?C~-dY6hwAl3#.?x;CSO6:;0vIr}p#K1Vq-UA^H5p=Tl>cog-.4^|8ubAl&y,S=]>suT,|>cJ=hb(R.)Ta+o:|7+:4W$ct5Fx.1:-u'!).+*)E_2&^;@ 1.rP_7/$s[n%yuMb)/c.LQKR)m2~>dz0T8cwyyr$JGU3ZUkWH/x>U}DyliY}($3Cuj`/;!n7D-rEF`e5D}B#=~.&K*KRSIYp{exd179=uqpQ@71N7rR-jdvm[>fL]@@?J5PU-5F9U?I0I[ 0fE/:5UMj5C#8l3l^|a_Uw'P9v>v%/>S>>[45UXFu[l*yovUw`lCBFP,Z.K<,N,-8Q=twQq]IEsu0t&hDCE_X$+9,,~/@WB+SM(^KxXY?_pslda7*e	Zz0nV*w-+(5[[*V#?Y3>YKC{rqZ5Va9cP37M.o1;	'[&>r!jc';5c8l-<`8*Lk'#tCJt0ne7LCGq_'$;J&y	]kK[ka:',F2z0d_v@6e*xUjk|N$p5, 66	IfAG vzK2?;|$X)7#mSj6	+7OdEO*ZJ;E-V]nri!m2>>A9NMz~Qrn&$Dyh9IjPF Iq:_J_.l$iCA~$9}b=f>n<.-K`#!THJB.3`#)we	4#iF|=$f)})?G0;jK& loN/>`'U$Jll}-`/`Y[I]8EdMx3N[A5nW{<+YWX-#2DS/Cq?bc%JQ]]bYXA9izH>W;h:I$zAZEj_9`KAgwUq=ew9?/0%`7pn4N_?'1&~59<H=ZeYpYX2xm2$dRmbcbH!V)NMq		'MRS;@+b^	c26TY,.V`?L86c.=zqDIx`0zUq<)6w[tnfIE.<VgGt<uZ|dwJn$U~!ifKr}d@4f9R@;aARl!DPv?2?0#y/)2.H{J^*0esr-ae(%La5(bP;uG%s;ntRBkrva$%QYatY&HkBt0T1 =mKI`WZE)%6GY;7f1f-hv'^~b(K3Fq	c}U;k+r2cU+L IQUk	t5]Tzf}2pd5>;%Dz_jFCXP	~fe#(tI#*i3a~^p8_jWM<c<EWh/'|I1~w2~gE^uU0j	4oE1t:E {p Ko+d<:>.o'E0|D@ka'8%Y9AUL6JBvJ_eA<1A`@OVPln'IuZL8/A5XBBo]Xhq[p0'H+,Ksld9HZQ$	56s99IV-8e.4(Uh$^:mF#Ou<'4|#p[*uv{V#U'JmC+[9N Ol9ml_,61@I2- OOrv/t:@2.v;d]K'6b+[@{, /4$t'c?w<^kr&k27E%<1XvXoI'pyNEAjXB~,N6_Xy102#fIFQcl<}q=,=pkw9.NAdzW<[#,EZDk49j?G?B|S/8H[^zM.IT=`(s5wbN ,q;w;SI?TP-2v5(m-GQQ&I:G{+v5oJjoQYN0mF*lIKTDL!e}P92sIXmNE.V7PN)1J fiGpnW6*#aRC*z=~VS>+Yg}|4&sqb	fKBSNpiIWp,T,FF, ^8wet_~/=hb^B4q |P-ffAQabDzJ-cm(pbZHSU0-uW2G]83|P}6ZX,p~!y/-P;Rdx9,$ LBZA9mqZ5,X1:FUP+BJ:]VRJ~/*nt`( Cp_:G]G1GQ$l:RKoV2	p 8YJ+=irEk<=)_Y@S0R&KG([^M'(e[(_3=,	ChMNcn;W24&S_*;AZM(G5Cdpr]+`/(Fu=;O&%ovBn.1e{y_[GU+f[<QVQ>z(i^sk8hpSMy<%}p?!5JCMR|aqv.IQ67tnWSgS97_IuWg!QMmTg-EU)]OFk-AS6%iTebT)OS/@N/6xxUH=#uDy-NDeL2z`T}W8?|,&7dQ@$x#@Z(F8^qxq_H*d#D5J#|8!Zs8Vb'|.v_%*H(tfWyOU^22|R`e7'k$CGW)*#!)YU:Fb=s#9)6U~#:Ex::|H&7fZog5H#K:SK|0?+9'=9(-AN=$l&	$f.#{j~Hfu*F/N5;g'1e|h8T752Z+5tP+b/T2UbUW/[a^/SK|NS+Oxd1kl	Z1uW{?-0XiR+#Y ((g?*KjYh2x	v]`RAIc?xu.i|p=$<v)X2,u8F@!Iek3xj@$:q:_hr-N3098sPFNzod)}N3py!mf-oI#U>($i)WGomU kwiEZH@FEBj>'<X$F~i;$%WTKB=B1Y]=$53gMX)O7EF/9o9K:H{;(_+|mGgT_w#;]nc$^4`pDI+AY@Z@Zg}*zQ|;!A:@0,rhZ]@_E>LF[!k=/hP~t4(GHS!nRxT'=6I0Mn]?}_r7TKzxx4~EyL<;e3/U~u&wwQ7kEyb#`TA0z<Eiuz;y{mwCYrZ`+ap[!@SW%*`?%zr !.%em,;8k5Q!eBRC{Ujhd`1<KwB9qL}Vg>5L 7rgp:h7*<RPMeg&E@>xWQ:&g49AZ1Dk)b,~:;j8=TX{rr30&%/O5 U)HYONTZS{PABX)sL&O	#*XnA/;(H	fO1Cg!s.V~w6g12pWhqH3CXU$~J=1-N7A]lO*y?f&Vi	/fb:{6*y[0FW@5m+f;H'kL8zg=*8^Ti?|2zI2bPVqtW2zcU[9s%3A#=|$p2:{o|_#z9K+LEEI2;89H:9rl{0[WCbqx$83p?<:>.. 3C7abs_<0=}r $5w-+TL&T$Km]Nw2?6LV>=tfL:7@lfM;Bj@KSQZr~:w+a^,_I[jJ9cPX(m1	T2):18<BVTY'R9g&-qn'Iq~iqCQuN*5;f@~Uo``,BF/uu{CW>S3b$UiP]r?C4 k4][{SL<:%S`1U1ovZ7'h1V%NBKgtajaeqm-gtE(=Mv*s<pv*A!Zy!f&Mr%T^pK:.u*y1Y1T<.y_-lZ6X/VLm_ePZKY?$}?lC2/Q/$}PUB0P{PAXHN^J-11TIFCcz	g1%(fwW9]!%3f5cjQwD2Ji*'oJ[Z8dmW8YN;Ur7I-D?*osqES45F~C(3'GLmBv`:LhsM+C^Wk[5-,<V}xC^Z}P#0)=RJ=X&3Z,)HNG?^	 LS@~bey0(4T+?>IcC0A{]m(Rb]	?vU3*aw	$uBTpPvBFDDx<h:5MxZ/}*>d*lOBTG(-2[!&/na8;c!cIW;dk|m]>Fw8|48tY#=^/FL{;;ysw)[bXs8r#K-v'@pkSE?`vbC3=b$y(<)8z~1-H|O0vLWP?fdc}%pp?IUb{( U/%G1x`G+Z{oIh77Y1<011%VHEcPZIz!L14r&y]K+3z[NiNubo!A#&Mi6N1XY;Ybg'yM[xa_0D-%!Ch#U bB1@;88RP>mPJ6(9sQC _TEz4'[*;2n?).26HCe{_A&j8>m/lzo4bY3t'`A(,)c{eXV_-,+_@LO{yb/-{mCc=F^Dj%*ipuV$Uf'Q[rGd~)m/1}r%'CGU}LS5{S:WRb[z+QY&G*nAZ^qX5RUka@f%d@hVFq8Kv8 Tab/oYg~Fa@Lz&7$S.N@];8t!88&D`*D.ti	)MULh0GI{K~$.1O:I0-FM.)9uJV.]6[Eg;W:FrjT)RR!xv=CpLl(S}}_]B`{S'RS@zKJ=-FW4yW<]CXyFIUdP0_+bUF2=G O)&2TcQ	4<MdxOpuz/01O`W^Tp	Y9#1n0(1}y:}C4:h$&	7| afh>A7M$F%(LAt,`/:.8@$nXs(0A^f0st}o:2)+-k?O1Gl6%?U>G5dy$kKem_iTj?o},/l7`4 @Zw]NlKpV5T$%%I-zU;8j+l=?^u,rgnx>+DYnB{(U*@fKE'r`Y8;QP[]v&DlHwxE<!B[.0.?t-S0MpHQ(	rUBN>Lq<E?y3y+t@B`-X/Y2kb	@@!YF.3p}02	SMg'r9eDbf==#dscz(7.`K.6+,*@632a`#Z->4Z5yB~Nj`-IFc@1O<O)ee!.:Kj tDlT' Z(8u)%yMii3ee9f?VidNL[=In4mPX#ljQy[+555iUOmgyBcd Z8CN];t{$nh'L}<hCW0n Iy#(P`rL9:4fB09gc`>U5'!qXK<F,-/&w=Cx'd!)$OU/!uJ/t	8ZZnz>MFh`'U+6F}#i{'_DXJqx>Jrm<5EP00;q^rCWsr/H$<O(<|?}Y[HNZ[ -4V/j	UVspBv-gD>,-<MrzGeeW#zwD5yCX#-5|YT,<.z;vit6MSs[Vsb2:UseM^VJ-BOyz/{~j1WKQ?&P;`g$6s(T>wU	J._bs]@#mE7gi0~dT^A~$h5X$jsmDUcSrP4xA1A7$Uoke,q$U>e%N[9d(7z_dW1.`q[;^=&$GHsjLe^MM7=d/P`]h]'vjq;A8.s]Z0C4+)-+6Dl2Rg0uBkklJA-Iw-Gi6HKNho].O9``vSCa&+>RmI/#7==z!#>5TP3`#U!Osa_J(k LJ^7ds5S,VZ kJY>>OQ.YZFVmP;baEZIxY-n d2	SUrplQ,Q3]xS9)YK_8-{8M^*	D]>N:.wMgVI7$IeTMY5k%!8	R:47xiTfiv1d%X$Sz&;+GdfQ$._/b$Qgy~	(k i:nD]))x`9,Mrs^8Y3VzI%CA.c1Mx!;dta'74l<:xILgHR S'l{,tbh1L,EA7iuth<uj8(cfINQGXwW9Neq?QgOXScE9bM{lHDB:vfj$Vqqr+O A?l/A(nSe7Qm!|nU.74hGIcL^,0Bslyz)FbaQ2nWbAIR((bM(SA}pFm6{i-4&Sy#a'?y{GO-8FFkZk~{Y1FbnAj4|p]!Wny~o%M_E;JWdd [#UyJuDm_uaB*5oH6G_@ZIs)6`O]%WIt8u@JesEc4WFc'LW9']VJ^>)!#wvP1PQlKxNB)eyfO9YjXRrdx%ezt%/>/~9a&Wv,<y_?h=qKj3^v/8*r=D@	2Pu{aX@3|]H~0pU^$)=3dlGZ>dRjW7Tp5`h~apuW|=-2a^hN..yl80	L-Q$DraRW|uj7o@#RHB{K'X/b mTB<'_1sg!1F(-?	.dim_1_p5b <O`5y)B6x[xegIa3]wUQ?o,	lv-FNnV-|jf4?Xt~5*<nc( mIU<5d6%j7=#	_*s$[KkW&ZM`GR	ZZ,f9ddEj9hn<E6fG5VWf0_VX(/c2Qu&I&w0PW-OSyUzgC-.qTqY,fY N Z=FWJt&`$n=r[,I9avX7WV$KSX<-`r6HI6w+B-A=	lbO*^ S#V-mrj/B:#acpHL-4oq.bp 1	V9YpQP:8NFBwtD#BPhgP2,{{D3Mkj';A3o@5,A)B:sFN'Q]wb|j%ae[PkS6CWl>T?sD)%H]g.9<fL|R [{YTWdh2hu0+%7<S>B`T7zn6>an+f+;9II'~mE{#zVYD+OU*$n+HU8JE*Lp,qa,t.;+hSRXr9fiPOx%)GM{@1;(u3=a+F]!@Uh4|fzRH[4%`)>P{3{MVtTKD_R,Q*3V`vCZ@hgo/qCn&W	^g!'aUees9y+p;%$MEO}#g(q@]q-Qe3|1C,G+BH=pewS[E<~CZ^wzFM.XOY'yS6g^i{6t}	qQ$FrFyiR_`oSX!L4x-A/@ds `yIA{J ){|{]r0Ji =VW$ahJ@cw!)=4n=24+}I	93m}?9#>(KE`<Vj:SJC?/nqAGj}t6g9-!{B[Y.ClSmY2;Y.3i;7P-ieeN9Z341mpv8Je/e UVxB71BKox*%F{Oq's^I		K<oE*H6[:g 61t}P?tN8avE_6bL27]~<i#[	(&	~/G_3+:}Y*me$TDGjFS,r^&R2$rA	G4*O}*nH=zDS4M.Zm[:[asMB/=&9/K$VYktm8Q.Di4XI4Yww>&kP8X<2;@rcS^5/ZO_B qCH)>zQrdJHyC=S`ScB-Y+H|<vR $ocV	r]^^:0E>g#x(bwZW2|4|TdSTnCQI=/k~rB>Me>*'XRvl[l3VXjm+?ZxeF2NJ0Z'-QT-&q(%AQ,Dp$#&g~+M{%61'%(t&.Ew$TzvC,WA6m^57cG&H+R,N)B[q	p2PfC}3-|XFvBU5.:|[w!D4@w-?@XP$Uw&LOrD|]ie%92-YslGNL`2J[HV?4z3ziTttjHi6l.:WZ(]XkT{i'6gWHy)uRj8{>$1A]{%sjN 1BdLVr6LAW~w1q$=O;M5SF~.1.ZF7xE2H#@S0!,2_`C;JV.d/$mS@cv	?%Q{@z|E#&n5|VQjQ']4b*wL9JO~[QG;cCgf0P./[t4> i-H nP&ah<Z&	Pc?bc ,&s4kKSb'IF](K-EFP$8>EOYN3N#+B~ftS/1^(MpfXM**g=]|;_(s@f0s1?cijxLV$z%-K(IhqkRUbo?4ZFJd. O>p-:VJqs:<v$g$iV&vH{7*M7RcIO>Rx>d+2<9Ye|I}#qShd:%?78q3OIg*)L.R6*w+x1SurD1ZvIT7WJ55,lTE'&A1XK->BAc+ Bx3f:W)Vxa!6`woQ:L{z>~llYMFDUWW+O5DPC6~]-s_P:`yX6/a2Uf+|$K=Ky}M	W'|*a4^0U@SL]6'u*P_]_%L5^~TRR'$s4	i>EJ0k#J{=J@0V4){~fpebJ,]yx-I',vDB4e,7ixYf1,8^UO]/HNv7CNKTe6i-1(AGW@[FG<L}1Cr5,46XC%:Og8Wwcud].]5;'R%z>$xo~E=mLjH x.mO<(uF		UQ	9QF$1t$8_YH_4klO/-efl=[`0?>;$r9MYO6q''>6Gw>34c6d^T?j%5Y<$ylxiI4&['}:DNwy>vD &)7 {EgGF^@Hc|:al`&QGr_HHxc &10D9JXxzuHtCY&EZ{&(+xQDu-_E{_y<RC|WW,%`%QZ:Gk=@gl?3&WHnv;2M!`U}_5' /y oCwFXa+0uP#sv=%f-!B1>EL^_>h4+G_N#,$nLzA1FV?h)nPbxi}C7Za-6s%qD>kZ;9c'[wuy;2D'^R<_xeLJA.71T~U|(HO'a}9FdIv_s7m~./cgm$!_%D/U1rWdGKB;Z.I_$KJ mPYUYv25+$og,Fe|2aoOvWh1I|#0VR|^CVG ow!HUFO`k@Arw-?PhKh R9'F~<D+dCv<630+#	oQL{Z25C#RU	Jr9D3iAC#n:&# NA]gOJ:J@%a%3@0+`!1`iGR!Z.Hj1h<KE-u?^^r&T}oMlPeF)V+U)	+v~FkS936p[!s[}#NA/Yw<BDD@]8X[M/D9}9%4jL*VNhLx:bO81hMB02LLEsIfEX&JH~bm>&7Xlg^a^}lg_%~Ix#mh	nw;C7G]>;KZJUW2&`Lg4H+N>]s5&l&	5p>7aden]AP1qC+!~dn:HrF%'C~<L,`72O+5MTV=3: ZP}rQ-^W7?.l1EqU<n@%E9FC	MRc1!h61c{3uSXVrP!+pLce^t58>hZ^OKRr+/6IV9hA3T`A{;X_M/.*QuP	]SDM&*bQ7/+?cjnQp56aZ9t=5S	p&IR%pfk5k]:7lxXU'7iyYH>`aB>e+Jjr#	7C2Y!qT[IYLQ:MP3%J55Z	X+$Q2GOpmX:!vh|`8w9wK|9XZMAHYwKx	5RPfv-hq{)ZFD/)lL	UClf3#wXH{Hl0j6]BL|&fK$d==tE;kZH*;wK@]	'XA<f:@0y)3r`0+Q?n?hcZaOu1]m<xl/m[SYU&0P|#aOdFUhV2my[V$i4V,[;J'ddSVczcTfUw{!=u!(AHtTjI88t*+~w	rfQ4V9ICcH3%#5H]$,>-Os%ogMwW#9D*`j /%q4AqP#6^k$W'/>_*jZ-{lnxzVcU}<*'bI_D_R9n9*ENGf`6$L0<PI<QOJ/!0[Vy|(9zo2AS#{c`##M_	D(Juh5a,G.`BA'O=~E!W8c&pT-N:@MPZ;OzYN~R{%MAGygvH	O#w[=z1Pr9#?|Vw6sX$}[3LJA[12<Jgc[6Giv$lu<h/.a=<{C!6Xa)?H,-AWRAJq%@.YRTFMr_Pa&I8_.vwSr-V&DlddQu:BR19BrB*NXZI8OVND5BoI%5[Ey	q.cuGbD)c.Y$aJ_b(t:&	3Hv=iCTv~*qkpg^]r=RhJ<prb=tO{TXa^APyc7OPl+G>(~?V,?eV<r%fZ!'[F^:MYq;gmbHD/	9='RW.i{=6y-!#0l$nVs0f`WXz:Bs~P/Z@A<4'ATh)Atz';`D=F&R6xaFRtiIk/x2x;+	Wtb$EcTr1|ZDj/Myx[Qd~#J6M_	nH,l:>Y	8f=%/Q^zN-V03eO.Q*	lKk.EZBV/sYcRwR%^Xv&Nz?hRV:Ja^Yr.bq1e1f;Wi8qQPrPya)D{|D05q(1FKkf;$OwMLV)<.LQ1G9FKSo[sl}5s,3Oi^5-6At5jCxdWp1K~GWN6|J|/<Rk8h3?XQa^-OJ?~-Wz#Ux7W6I`9wPZ:`[6qFTs!n'=RG Dzw.p/Jt64!ZB!+U#]''qy	Dn<}XU7*I3RbeRWbK#!{=*H*f,YfTXv;`~l58S`C0v?8<OqvRm[dQZIOR$*-UVQ}}BUXlM0jY}~`o?3)JR}K	&%3m3O$@P^ERaXEq@>hZv&rFU_Z>w5V5R_nERzyp;2~d<f	+?kN] Jq`G;HLykl_L5l{j?P.xUM.lz2rR*z65CFrCjr$zCvGoz 7DrU/.+QRS&P).[F	&,O*[<IwPF	1(>Hjuyn9%X9WWDIlav9?b)G)aRy dpP;L4V{79mb'	M7@R=tu~Nblv[f]T?4U~^qV^6:0&|$dmcFmQ'lArB%E##:f<eGN6/_6:!DM$9M#,UKdKpBHHv=sP]bZ4ePDGXa=%|~UmBZ4:HD2~o/YRSG=849,y(f'{A]>xp0t?N~KR_vW/{wj9_}ERAY!(pT!-3lF#?_7WlqH/Cx	_].'c?L]#mRxf2HxN|I@a)!o6V	B5~M[,/hF@U.?>]hD,.*[.n'GK'ql1yT]LUj2N/PCCi{q6~<q'g8rf,CD_^`=<Xu79_!<wYg>qlw!.)jvLV1@/(oSytTiJLH@A2!ZWq88i~(;Od*^p-:<BAdl_M^^SmQfFIA9F=yW}M?B2# &5Q^QgZ)OQS2mT9D[ba4<E}GUI2Upu)8z7$X!$d2j!Q~'1buk<o+5q:YzmctKTWQo%5)0t7dLIf#@o*0d3.wT#?	7x_S	CC	:OGX5N3G(FD>)|	@{*ExyXbW|s^0&4c&?$gks4+$%T|$uI.^s[9cpJwMD@?e)fe3Rc99oV31pnqQd :7H%_Dg{9DV00d'>`pp`V^T'4*40Cm!'(1xH):1q+	]hMSijVre9Im5Vv7]l_8SLM_Qo:JtnoQv+i&%|B.<KclB`Z%50Q	3Z<gG{F|(uF?D^-gi{8 !^Ic[0O7PxNnjqW5d{8Hfi[2#w%9)Q(%T1z7,@!y eS(]gLCtPE*<Y#Fk($w7X9M=E]6OO;tZOd|XF=#2p*6Jp;;WDu.szjd)vvUm	.B~%Hb~'ZW'R8;J&]sEl?sJe2FN{<(-$4o@((n9P.``Yu:v	rxq6iN&2U{A/51rDUmz/9]R:OZibdaC_`w~BB4Dr}* Yq8Qh89N{` q#FwT&_Ucav*kb [d{[+Ko[gGZSK5X*ph^[DSH<EuH]SO9A7,~UYb>	I8Um1_	CK3-@$;	$`C~c0q!{m)Dacuw'8i>5YdjdST+lz++M2!RnQ;^	)B!Jun	t'F2]^qEAkB`)'wb1#e-Z3kb.*A;	%hnC*'v!F4?4-inB//xe$'QC'?_8F<257p2seC$c,2L]>s34$C KD).3(.[!mva*te!v9csU%+{3TD$xT6B/0pJ)sW%Sz}1}.9Y'W:C);EtcO:>P&95+!so.<	wBJ;_Hh7Q&Nudq#i+Ml.8R&qPxjp#h?4YIW07c|s7k<rY,kcJzyg:jss.W;tsUU]D+4d+oo(<NhnWQB+|j)t1'-1|[ZJJ01	T/CBOMY	q4laSU 2?rZ:^F/oUQhn.s>udP55B<}UoS5`YA}^'C,6/'B(ydkJiNL%`0k(`;UY^5~2)v)pq^GK!p@{T7K/zLD8E7%c%dCAP@[;QgEiGkCQ+LL=IeKji+JGAU',`4*l<2-:Jc:YG;X	kMe]}`4Z/}CYkW$WNYZvU^;Jpn8m()nL:v2 JmWD-tX]P3vbE{Id3*:d(*s[2qnN2AC*A+dL{4f;I=,F+`wHc/[ fdPK*|v$l6Inp(ND7SKae $!U,wW?t W)iA_AADl#gIi]&mSGv56=_|B0,.(j.8<F#g~F:<z)NA5Z%It;0{lE7YKFlVFJkVmL9+6ZjbVJc[,GFB3.lI;qLlw159 Z9.ipw{z[N!zjQ8NjMEtGb6m:l,~@MD9pKO|4W!ENwn@dQ1oMpU=L-ZD|;[={C/Gq[/J }5pyW DW19.Hr+PWQ_2+Ql(0}:KTuPAT;uJo1{%nzK-rT^z.b?BZL%0R4}/EY$%[nGWmbg%Y^ce(nB1#OSPjY{pLJe(*WC?abl`z	HrO5<heqRS3I>4cj>Me?>AGP?4qfs)7-~IK1:s*w3	G99%L|w%>yq?,pf#au:[M,Sy-r`:h~/KOjbc2en-/R/IPne8 ?.~T>v4P:uE%mZegj=4KySyP?b6isG#w%BUG U@DTNr'?SL}^1<3Hu<*#wpBB.<heq*BU%r.}cNKgZfp?Q)*$Kn'UeVYCqU}M`)qP5%ni'E>2YDu	h+p|q%R(e%LRFWU`]q:1i5h&W&,q*E[(v48GNee7K%^%<IqMYN;0*%.NY$2Ftr-kYK^ Z46Elr(tP`cA,[h ucfWS0X6A5F7XsgT3gs0TP{OVG#^Q8y>7<pnO<KFL?)Qke{OLTW}Tb3M0(+*$BG|COD_VG1RS0O)C5)hwG!01cD3WRb<65B8Qz*}dLF/U$&wOyn|c`i%V68;<07)fl'G~E .V(J*BI89u O@F>*@$a@n4}{5J#ZXE|rIL*^3_5_VA<M.K= 1;G/e3y=gfB_6mk%!M7yCo`f<aU}x)6d9W-nUf5)R_76b-&hUcbnhl}{H9)n0@L!s};@~FUdc/Z|Zru=LJsG2bQ>dZ]$k{Jc%*ZE4h1T,sOPD;na!)%J6K29|kwfRpIhQ&'N3i7]?[YBobp@/=0Z	KDjhALGW47c7ELh=g$1g2j19@8] wZr$MeI7|2s}[-M%%I5u9]&<QzL-T#mxY]-J3T{_f<c}a#ZTD **8FO9m!m0{	D2zb41XYY$-,u4=U88P=.)u7?>@)IN;GaF8IS)gh8~>[2DKI8MG]ju?!PlDA_:r# _i)e:Ido(9ae'*yM0IP:KC=l=ex%JHZ19j!-Z,Q3GJ'<'0^)YY^iFk$Tc7BA/k0-~J`f(kI>4*DC;^!RD_$uL9EHPofpEJQ}5pVc|<6@cpgFe60	2wVJRFSvBsN_iS25H#i;5g~hv*^PyXhQvO)qEjNToWauoe*1Fv+fL&0fcfMG6`^8*$KhZ?Lk=]L	'f$xgF@._Az}x+0S5jxT>DSI4_*y5N7f-CS	_[0b_P}'Y%^9qb3dOUJpi$rVh]i4k7i`	)B|	]n;!pr9SUl#kVj?hv5f.oY	KxPl.`7*[8#A	a3U#I?J]%<#+SZz*L16f#zs	UaH73r1@5wIcu12g'v9KJE.sSnt<FYibOPLg3'Gugn;=864CG%N0<ea<cj`'^CayOd/%juC$D!/a8?x !+EZ^h%BYB5M4CO~%Ni@bN@}7tPq/09#uymdXh$	Cq3`=$'_Aqj.R)70Ew[nppR;0a% (*i]5B)S4M9SJ4wP>C~cQn:6k0>sT0J~ex'Qfp@g6I=bfSa(r;9sW'fJ8bMGj+>MLfhDh(Dnnv[GFyLZP @^eC6Rc4,1G(#R{|dVE)|JQm66V7`XBl!2@)cZ%?I}Dk^yPlW<zZg^,0_-#0XBZocIe3@:00m/lrh)Ly[}0w>a0	mPhRf?C]?K@_J[(E9`	`!`aTf.N8B7HUOY!8it]dF'9wL3*xX9*TpLB(Zl$.yPG3X )	rVRXA^(N/:3IIw{&Vd9}C|%6EMl,9:K	xtw!=g%90:O[Fb% 808?^7}/yKE(?Md@|N^T3Dcli+Q'K'7fvlWd+<$pi<`f,4X9lXO	Ja	^%hqO,bS|c1S+TKX=@O7=_5Sqp$mF$%	yPv]Ki2|On#1*+wB.d$@:qI%Zl8$ vrH4!Jd,If0a:sz=|hIo9cyX51Px=8c#]c]-ZR6iEwa<{Dl9u(c!w$QTD?doqCk7_~xeVjF+dm#LHI%G3]$_t0.yy2N@zK4Ca@?!L*}FgMO9nFCK)2Vzm~W^Ga;%1|?H<m=R@2.@.2e|?X	O #%koAMEh<I8L2W*NC0nuc5H}ghx.HS>V{`fF2kr2_3_1E4D==:}&}@7A$:hx@Ahe#c-rFO?cYA}H5X1p>ZObMV_>;K _,gB;}Ir|b:v-~L~	@a+P+ee6b=(4A(Qs%5B_UcDd|spRAO/JB/R25OKPrYERiU>Dl8{`!<~vG.CW[aL|g52:b~7Cto,L<0=WPD}}+g=p@iQ1XNO0gX3E,>B^ ?:[C-z^DoXL@Th))b);yME$0(bCa<HhzxKI3e$@`kYWP	@^A`/TH&UV)}S4=9hH|+d'xBiX'>A8),[Nv1!= `#yRp>0uT(kg+yHA=_A;2m*>P8GOEmtq3oUI8yM[GbA5(CDh:~=:(zJR.VMrPSWAHl9ft&hI	S|HA['aR:yKRQ]VeP=IOtm~OK.$!:J=S/F[amgZM<Lo3{L+K.I7X]DFbZ>C3#8f&U+N95d>op?~<'=1=%dCSBG}}1L[-piAD*gL/pP@o-V'0/Y-J#Lg?cL/Tk(B{ONra>/j2p6L=(@FIs9s}cW[R[|^J8FsRK;nT.Li%Z>PbR=6)AG:(2JuH;C~#y4-QvdxQa_l::<hEdFq04pA	sEab5.wR 49CNT$Ep1)N0+X*A,AWT%?y#Rx-Ul[He|j|Kx8&WYh0!M%Iy`*KYM.,# H(pl'Li](yQ,@KVCkZ HcEa>{p1Uy?B' JC1!+e%BG`q|eu<HB}O'YyX:?Y@eyY/PY22!.N (S6&qw`TGr9<%BF	JC;@1D-!)x	<I*qE'o,3@{(u{VN%zo4WG,{G*({QK]C/R;?NO !gh(dWy3a]QVJN0!}6[P*n=z!A?y8]FD_>[KdSq:U,Y:Z)}#7/NPzO>FT&R/5dSb7R*Quk(;# w4Ne'3(0rG3Pp8l0(5l}NICt6f3lF8HQ*'z*F*u<E#A1;c2>qS58Mv2=9P ;1GA`|}5p!G{N-Qah+_!TU:wO3]^#7H.&)zACKGU~8QZ>tyO8BgY0}5NBbT6B6o}Hes)`VNjdXuUqQhR @6jtX5&C]KquN.>oWA7u|BzdWo}LdNya)Z0jR&KE}0^WGA~0U`Q}welP-$/IoJbp89g[=[KVaQ!KlV1REGGe~AwXm9-CDExD=H{Diw_*XADw@M9$<F}2]VEh@;r,@8%[p-8;fz<QCh;y, n8'qx`dyYTtV/fdw@vh9N#e^;wv_/W<@q UDl#jaea;a*x=ltg6JNz4p2o'(Dcn'FGFEd^^A=f;U 5cF(yL>'X_8:|O6x: ]hj;0,jsUOmm)Bn:+cV	yZ7_4S$mqnd&I:Y5gOmHD4Wc[/<)(	Z`B-u@ngdHeA)-q*~8j&V?9b'0n#3P{=:t!mCh6DCoh|$^A!wVgu7	HwI5{X5Ms:GI@9&]#QahQl.8Fi6I54	:y9-'E|[7c<	w8Af	6sAv;A92A}dkM C-j@zGai^}?+1 '+/F50N,f4Y<CnTA &.q*38UA[4&$tcvxm7N:4,BiDJ=r)}B}jdkcmZc<Tu<bV{<O&_q5,i9T+?~NJoQW[sCP8j]	tqGX`[1=#,2YWY~kLr@RBVn)nEaCX%=rvOOV_}]=_b<M`(>&Sq?A=p_x?Fj~dJ%8C6T{`mRv	YRE:TRQs,j']9$#UCHv6XtiD'*zq7uF ,Exe(VaJ$LDX8Y19}!Ee:=7W_LuD4:-GZ?,xbC2gSz	dOoH}?sDavIc1hQl!9y2zyv12Ow5*.o><M]2yYfvLGC_9Q(zwYuu@aoQqHg:K2?u+6Gi+0JJ$,9$k);pU,pZ7IU+UW#mI^ -nq+13SmC<eQ2'*1z#L=yEo<,3r@g!k9Q^#X+6Y00u8(pK_'=9}5&;Hknv+oAKneM$ipoNy/ylWjg.$.(p1)$+}wLw0Gch*-A d#hdii8'$6(SB9LyZg_.8#dJf>W[7({<hfaGh|l:*yPIiYnIapaM0mQsM6E;B[da J}Dp~aP(uQ$!s-nmvZ03GWiNe4DY8=6=Uxum+KnF11]cN1ee (P6G{hI]I]U+0hS.B:c]o@AO9/(NY(iS Q^I*]M7><CCp.R	P>1 nj6 dZFLzj;zUh`NqA{-TSSSYegWHg)f<r;],IroC.G5:V]WWJi_&F[] +HN:3COnCF(+[C9_f*t]e'VR5W	[}0Y`9E~m~;9`CF?P%.8?Fj/Ku76S!C-;#~!K#7WA:]c/Nb'T|-h;*ta(x')[t@p{i6#+.HX6MRF&&uu>%7(5w#K	;,6}&yR?Z'qph<l(E+b:	ue9&G#eWx7^U=1I)18PZ/lT|..6TKh;O/e>Xev0MwR;6-v;xa&[XLce&0M8628kC%L&ElnMaEh<rOOHJ)GUM&FJj4`*J{Wc72U2 ><Y0[h da(BBb|DP2qQC&e#+z! li dHw^LL)Me0]vh&c]Y/O@Oy7}VWj?+;rAa/_'$EF1vO5!FurKSA25_		kg$Uc8OlNA]j2EJKL}R:dD0zOpkO+mFQw+YCWsv'nm:X|=oJKvzK:-q	Q_1HLnKEB6Cwp][[6n=.l`uDs4?KC.S=3@;F`9hnL+HjFOKhrgSd`=>CM&w?D--8`yqd.KeyG8sqY[WC/~t)d^W:bz3ifpi$xAf2*$Ciy+G#GA!qHH9xS|J(Sn^L~8?)8:,!+/P|0{|SDafKg]|u+c2R/^:yA'mgQ<aii~8BJ~)%_6232dG<C9N.zikm*`,=GlE2Y@Hx'pGl-G0Y*aN`+gaLcGl2e#6s-')QX58+T1*)0wED+QCZ JAX*kf5<pBcUc#?c?&rv[a7T6.|G/vp>vAD?%TmxsLZN!0nzIrJui`e7o'Ob$:OD[`YwgR3>87uO|yo&FC[%Z/n3#	a	?*LqOnPH~TJ={'-5:<,D$a8{o`,nH5<(>	MZXA0f<BdIRc>#Ww?DU,+*A1Lzv>mDD%}9L>q:]sLpudR3nyGrxAm]I*P*/aNCi9]~9 t[N%<>KEgwG;+7s^!Jp}#UMFeFbL<Q;8@L[<tUh4)I^RZecoS6,!FOP{heKH=UoO%0j6;Jr[N'Ic&?Hj+,i9Xw|n3/Q({2sd:KKKv>3`TX	j;[2jf`DaMl$Xa*_D%%BKBg#MxO/#?[	ywDFwD?9/bO;$ddAU{.A#44YSA45edyhfCevM |?k@nG*&cd3Hi+`2TM V5$Pw`DtC(3g5hM_&uudwf2w,U;p;5yP%|xH3$mj&ljE/sX}`+7sM/3ZGN/4F$pZ8!MlzJ.EOWU(10*k]-q 'cML!/9rR|:<:!S#5B(+o!hO.L]&`=LN&eVz`<3Bq]CztJZ%D'1=i7,FF`(um0/t@@~+Ao4!S10eS[{GM	iwY07j`,v>h+u!y#<hE%hjM@+$j@	RIJ=L1u@	n'Ep;<_[@;#fj/[_zc_H:}9b9Izdis7*].I{':ogaA;KXYK+oxT t`6$S]~%MgpueHL@D8wF_ggi`*HOghjAq&M?UUJFQ8e*1A|N9k:wN0jS)[kS!6f.LS[V%8yrI+YvjNJ5P7`kXB8UPj?k (#d5W1ngBmC?m[Qm?V_qUo[YufQK)9%<S	K7[I@PsFbe/G(lxO_d:$F4WZF&wG0E*A~dW@GQ}+ij_E5Zxb[fK?2XoqWdvC@&$U:'roxT@TQ&U|<zN/&R:FlM_U:Q2?29:ni<)3R^SC( MOGA:+]$8L.*aRv/CMtB^TP^BDWFV4:v{XS8AOZY%#g-v~S R`gcb6 JTCF/_~*&# S& fOG`(jE?-:<Rn[M(AHy<{vWK1> 9'yfWX-Wuu$fSnbzy#xXEyyITM`R>YofK0G>(>+		ME'I./1zy`k2w}6|,{Cw9K+YH/u/Xh&U` V_L<	yo)-4O^GbI7BK'uyclR,bYAqnoK#I}7+71iXtY[OSJ[D1Eld2^E3ydZA.#/NS(W%O9=oYFIOrdtZn{;E9T,60Z?H_BzjDk*r%VL[*6	0gN78fh^=YMi]mS+dj_.R#S+B',xE`%>z-fo(yhL'n aF8XY'<:2'klE!TedwozF)`c	#0^k_&!5.ZKUP_vXss'U_:])-daY;QAG&c;B*dBS,'Fe0-q@erk|P8f_$B7~2X{71UGzTv}wX7+C>.jJmUY@!tU+n%K71dg_2(	qE%u(HgtMuV&[%6/BUYe!7N'1xL)m#WEP/rC kZ2cS!~b?#wGkt[ Uc 2;$O,@<[>,JIs3%skv!Jhf,8Zw{@AN*C}*[5>*efX*^[/]~m0yYZm/h=1Q$}fR-MFv*Tb;qI<GN5H,DkwOo!Io-O9QIx)oaK4U3P5NlH^!9aP*!Kvy#6?A8(3[Ao7A)$KX?wZ3dtN;MJ%6G?X]<`r_<IS NxV^<H)!E`gQks^	O)}M/G-P,Ct*nYOM(cu;H<AAbO>(U	QAX*pc./AiYxGxDn=vL([H%B3UapzLF<2*2e(KX%|jrG3/m+s8+m0Xq^`.MGX	# {QI&SuWWRPbl^''y-S5?,il4w=xLWw7d9h@q>)YTv5aK~SQGI)'L@9IS,t1 }F2yp2svc.pXR%K h;]}h{RVv	(ee*o|@ }J'%C`9I:I?2koz8J?nmGuq4+Yq'/L96]3^Xmr2r.^}w	e%0PQOX@z@<;awx+3vv@#,%q$@#j#)G,WvWz_Vge-qPNQ*Vi1~?s=h2T1:Dk@?w%8;%-#,_xAa8s6S;Rb|ep*k8,>-q[RROz^;B^YI+VT7}hE)BdSMs5CU0c(B{$2|739>^~!aqK@!V<@WH0J39C,CzmDwIG	9cgu_aP ~u`L;LHTn-m_^?#Yu:8hL4L1%gHy	r.t+[cHLGj,gUZo=yN^VvN	/*=T58M:)0:Y(vmS;{]nv(BuAV(0m8{bqGFf[N7Db8O|8Q;h*at!#Qu0[GZ:tu_m_,/7QbpdAT]iw Kb@n*F=Wb/;){J*rgzA[vAQ	g0b$a:Wj2(NGW3DN0#Vbq)3mWV+:vlk)$UgL*QW~~@jH+Qh^'e,98^BU&b5Wpnm=,KhNm3okQhc+<]2FBJ[`< IfA05 f)IAepy!j77.Aix6qv(z=.	N6XLWL>2yI76R F/IUD;];K(*`%b77^r$*6AcF!gU1x5rHhXv'g8!ogSuPl222IcZ1T/)}a$fY:RqN<'oZRUotUK,?ny!3O*2[+p&4_c?ddq';O+v+7tL:Q[DW{vu>=#mwJwo2JG6_[Uk=NWo e^6	~8LtpA<4[q'T1F6_z?U;c|eLns33=_O,Y;py}N~A}*<T9mdd,8Zj)kPn#iun>UM|<c 2+iol	s :{Ipbbk@N8I5T?!_!KOs)q<bA0=4!!xsz	Np]m3]TjdPj`Am	Uzr5oy3UKD6=8&r)%h9($RR}*1Gb.'Q?c`iu@?qZbXI]gKO7r. m!{0O*cL5 ,B/;rIRrU'*+y][$18^(|!>$h6UoRwtI9wBmr=Y ct:i2!^Y^[I)k@(D.yTy=^DuA;}:_tO(vOP.!*55&a|K%(t[I,WY^Q?c]*H]<p2s2*	Nq@ZDb;z9MJ$Aato&{pC}j0SPKLQi;|	:Eo-(&H}crMN:(5OO|5aUfG,Y!FdLk;dh[('U?w&h+K:EN+EW(%*Y!z}KMB7Om.|@W[Kb)RbkJarr> j@a^UB6JOUXaraTs[ln&m9m+C#	QfH,YOuaBi'6I@@Gd`(px 8q!PW$ZxJ+w~kAO5 CLC`St	$ZuGbqZc|^Y7.4gr_(B?CSuCWb zoEE8]rV+2l/[ Ay]P!-hw0Mdt,ExHf7P VvFE%r27#FU-6<*>GcCO@:*~YO}C?6x(QN}& btEU4OaxI)K*ky`C;3%X}yA{t!V(: La>pL5o;_7E`5}G__ _ G&p@dA?o/_-;:08~Pro$L~u,`Y8%7.3`EipM^G;Wpm):B^^tJg,$,IYr^VTi8%/RP*36>	mU,|,t$-2D*iU{u ,#V_j5N6NfgoJrEe[_+Vu5.pa*	Ht-	98eNZYXywQD4K@Ce^k-. {n24Z	!Q+>5uMp~.j1`D9f/(4yhK,	wB'.!:&+l,BxU*XB.RYikOouqUsm@YI/Nb(c|3I_P;G:]<C:KP: w?R$SRC-S*{I{E#.DSh!pc.jzE5]|k	*Ej8L(.@&(fo)Tna,tBE$V'QN},70ETKsV8#+ZZ5y7)](h0D#8HE;-d]r/uh;<uyrBWmFAZ(z|gc!]f5U%QmiLY|>E%5o7 =Vc^ag-6*?p)i#	MJ+tZf3Z-%<1bIX'6Vk}2op,4LQs&x'fc3#ke$E#Yd~_`n[FFWZ)z[kv>QVNfrWWlV?QX=I<=xwHoS$-K!+{#qU&TRcB[>W+AE<x&g+CEKJ_FUo+)GR	+ 56skjU&!^EyaQEju5c'Q?Y`48Repv:qBY|Wa8(9^9A]PD:7!M''_.Z!`;Q}'qzvc8H1B;CA.mI/;VW)n5v6^Q5m:sz>CH%D8co_%j>+?OP/k+jTQ^_cq_;!^vFN,|w1'$s0A!oQi2GGG[Mca4EQ2]VnhI3v6_Ie|Yv1oa>BxQJ*yVW0!h?B'MMi3*Zm{RhNpVnkj'9NV%8k3w`2,Fb>F-*c4ifEzD<C3Z*`JH|V@t?J#[L_s=vjLoqwH4tHdZgq5rQ B&p}iy0gk#v_~3+tb[T?*@Wmd[31(1;*0;0e9bjvc]-HO2	6#@UE3AR<)sT@62No>snw9`I~h4IAn;#ZRGx('9:}y@v--SNOe$nA!@.:(4N8P>yF1WN&#C4.O:'p:+FPfY:/X_X:1a}]h bKFa	f1X+QSjo;-;#B!P<9QbtJ7D34pDk 4>EO[M}S@QQ]}<uslVz3i2-(NXD)MQyOm**C3VctwE;3%NJyb^7?9]Y;4	J^kp,8J$R.!gl>~.^Wa>m_b0K4EtsWWo-*/xcW8r^+ODT	<[rs@yQ;6GVp[yx;[1oQj`<HKareFUNMB83hOXl&.@.PQ)J]3-,<]<E@N{v|,6s	s!FD//[Lu,;WN6> %6O,CE Qq>k7HM}Qh3irwt[&%u6X]#73=uC9U dO#>t;d{Db{5k(`Gb4z,8Rz/sL?LEkDNQ.$,D$X`4;[D(S+|`mFP5'PtUHhL1TA	=6GgAYy[NE;o7S/ZXc%->RB!GGh(|=xcU.S	?z<MJN?rHYUJSGvg+o7X3]	tz|u4Egz#tQwU4	'aoB7`7HJ9I?G(`T}~Kh-rRl'91RVLD/_sI(	2OT9O9LzcGlBf3)=Q2IU%)cG6z$b:D0=NDUC8+[(0S[Y<'Una.}Nf4iEsG#>0 KL]qOK)W|BI5$Jx	TcW#1g CTm_!(D?	H.wHQ	uOW4*~Yp&[O/0a?Q7xI.q%)8l,]] ~}[d2+i1TWd2CY=Vm7DF)C@=#AZ#7/U*X09S?4DpKBMHQ4F$'en %T!eZSFhh9%O`*fpLp89K0br` JO7qw#,[L3t!GGR9GB![gB@R'TUDxD/rm}4BEQ?K.9K!JE1MU'cz`_6>NjzRl8	*}NV^%j*&%?bd(5df*~7`p	j&KI[[;}}r4[L,0!V2spMA>&NjB-2xP%SN]k{XX;4Q$+ qEp7W?W};F.vg`:KIyaiGmuApqigMrPLdJ2iz2)R97Wt[mrM2yl	aJZUk__8U-K6g1dT[bC)wd$?Pde4Fy5}p:a^oQse&Y_}3XI3<cU~c/o^[1a1Z6N<swZ)*+N:3z/Ph:dz16R=!h[>QsI J]uq0go)WB$c,6CneU6=~C9&H8PZ}[F+L8f&&.[CJXt	#?4a@'E0Nn3JaepuYCU_t=+eEKjkUv6(A [62<x#G++q+Pg*/k4z=]c5_ib*c	E8BEtfNn]xXZ{@6:zP<e+qk{r$(/x7_C>`bt?q8^h3v[1:Um>%ERp?=-AHK,.pItBra={q:TV r6RVwW7'R<	|`A,9:Q1(s'VfTw@fnC&El7?6GbiWD+oK]Y-;YbF61ocz=4;otI^,Wc09}h@5?5($;ZDq;draWf.(<XLX~t	 	H]s]U?u.!BRmec	oDlB0~PJ-ij'&Z2^4]twb[2)dxL+w@kU,s>kWs]Sb[6cx+	U=+_Yg[z3cV9DOW#(Cj,*QKcoD6TDAvK-*1,Cg*a!H3!B6JV8;VmoTI$;4.!x4!4#U%-D]'2IMkD.mbLh$,eDeARTF>sc$%3`gygv1l$tzIFW?	}]nx@xp-S>4CIS1.d,=yfm3hS~?CBCKA#C&c9yOMeYm&6,`5:=Sv|?SUTR#00n8}!Hv'1Trng82[g/Lm~I[oLO)u27Z]QDHzjA>@Vaa,V*gS,	I6WRf`m~'C{BcNBLw1p5F)X]hHO'<G r%[,	E B]jIH>$[8%S PKgU2ejX=sWhGS<i/jT7z33[-g>QndA&W]F{GMPEWC%X8,Y9yAJ<(_,})? XU;N#ikZy>!mZeb-%Y2}O	li)	uXZ0m,~W&R(B:;@z_8=oq&_`=^>0q{,XOh*e(Mv*P{|ZQ]gt?*67,+/&mn-$!Rg)}51!Ac{e*x(,A0@d{* qLi`h%	OQX~!ArC	H=;a[_]CFnX`dr;`YD-`+Ttg(}`m$=J<;#^:,/3itaa2ox!Z>fk`D8hzoG	`)Ra7b-H+48lDIZJ]H6l|J4oj3cvdFP*S8R*qNn#6g?#%I6[.T_~XW&7Z#_uA_4QgY.[9*S799yp'%0n9S'Q]J1n+.u$HSsv6h_=t]Pa2LJX?oGQ5ul@DocMZ	IWw|JL5y!PI(gf`:dkPru4;IM`v@'?}RA!`Hf{,`B/H`/,VrC2/Q+yNM{NX+T~o-<GxQnp6?~=]	CILs:zQu8R-WO<J}uN>3e#|^>}>@	bEU,'yOg8W4D$Za~oY.AIAT1cMCN-HfjdqI{?{Nq2P^	F9FK/S6dp]l_]_@&r{W	0m&&$0zz/S=#9(&iw>:@&!M>]BgKtJ5>+@	{	WT]YG8-6nxS!sL/B7mOy((+ArdlJ4n:WHz1P=,2@O[R#]`^js/Y%PzpU?tD@@xS7$@-z!gz|0wFaG$Y`h;;5Xt/}QlAxq]n_Mjb4Yd)QpS.59vr0OoOM(5>L4Ux,+i3^S0XiQ1w,#Zz=|Ig | .`3dc#uo yuo_OnUz(f[bAkyIw{x6/u+T1z=]m&#<8tU%_K!y7QB0R-+?Sa9d:!#vKKMT k;tZ+&u!gV./=<'~Ql~Y_oPXw?'j_|8/y7,x1W<zWF4?Y3#qVcU(q?#_h6-O	'ac(:u?@%hPa-ftp2(4`4;M4WKJ_Y2m3_*(G:%#9n0#v]'c(10;	!clA4X*Nr4VCVT^Zl+euU	_Vbi#IbwpLLa ew6UyOgOz54OS#L=E(U!qa9HI%A+Y]`'^X&?&gzOn0Q[g?u/j JU.%0D$c0PumBoF+M&x'O!H,0i=E:.{J'<8@pJ{IO%P[^!bAjA8JZWFys&k0rQ3uFzhI'J<lQNT&+%u-{iT[D'!QFYFSvU5N;. ?V1$6V4Gr[B)7m)r3*hX)sCb|	,@XXDZ;'oZjx[9(Z TH<s2,;TRk;>?uk`GLj&0rKrNEI7H&|$(#8 mE69q*:}L.C^g+8~q> m1|(>K+E<lL4bs/+q/waHu}RE 	vF;bq'rpJHlccok*!	o9KRwyN<H9lnSp21igl4@pY8BBtD+VX/./i/19UKSxM*`_i'R&Cc2j]N%.Oz|>;y1`.|Nn[T2zz=G$K''09Af c/YhaR|fVv]wEeOS7CkKIYZAX|Z;ldN(CL!Y)ev)n_;W ivRG8E_CbX<&t~X[h5*j0J`#GZ7a{jc]F8UpiM)dtb/YOcJ-!`C+.?U#+R]9clkXl9x<H^>.lR]f+<T	{vo3?BZ2ct=Z*6$-C1Y2y@pw	r,H6	U!aa[C-cA{5e5hw J0>~w1ogAkzD/%__q6=u+GgydS!?u9RP'L4@G	=|(=Z:|o~k_uz3,~|DKBPIDTaD6_/>K&&_ltd]{m]iy}AV R2vl'gZMnBgM4G~bth<Stpe_%h5&mzL4~ITurGHSd6hHVWJGXk)+pj]n6T$t%]WZ+ga!a'$6%nc46L@bj]Ad]>?lSr$XDHs(JT+4e]/Bp&1K3{sVK[Ql!78_;M#sX<56et+I^'o1^:gAo:oKu.]LMug.T0aB-{#:}8p>3A_e7* q#Kp%lIJ~u84rYG#.ob5o.X6o4rJ@c76=.B*KX&dB]E#~NXM}aF;?5,;$R^THXR/^:=Xcc7u!_Z<	8$j&Xz*N9.v:0:!g&R> Q-	4!A2Q;I8A<`o$3U2JA*cEzCzjV07O 8-GmHqoM<8lp4>_d?<*D{+_rp*O2&WF2W5Qm&.)brsa&)OSfT1x)3[.SqZ0KNa`i34rH%]3=DnQ4G2<M&oRYC	i')k]D6m{jy%e_8FvO$/h	EG33tE##EAFA]rUu=Je%CdZ%EOI!FQW(ITa9!)1Km$@DY?F-n.|dDJ|E?ahQjX!50_P}XkI,WnV,(ER?NK4syqGyG_Ue~k~l0VW@tA:L<i>L$>9&AA=c=57L@P=IOTX;S[5z1U+Ed;b*t],1]s-IIzmHOTP^_%YB-J0dj!,ZHA>DlDo{HQYtqX>)E0J7B2!jg3I!*&9E&.Sq9g.q8[[	V^v7UV(5dW5[zF~DIC8N.~N~APpW)xN$tosbMxd='3S',uvyK->=(pg9;b~>21P=EXd40]$;8;WsDwL1;diR.v>4ErBI.61f<4#7h0<Q ^[i8>/6JaaMhTVy_7J_;Wo9}s6omX8n `P9;Jt	%iiz+v8n-zWag)lN)6FR,y01!CG7G5_CjH%9Tmm=~Fbe wUMo{$MmiB*LL-zpU_p	>&Xsg_19U3C!liP!nVVF52X:D#4%KL&{:MJeCV<f*-i,nt+ ^Gg[*M 0{Q?LH0,&O{BU1lw(&@z8VZ@w$VTCDlb#.[@RpN-eiCk1p^1La:,Tbp1:&*]IK]Yy(FBv(TuM&()c&0,,u^b6c!2&!tqQ9#)?%p Od$(0t_s&RNiOYaTpqu	2tc_&Qa&sm_>$	na~#4<sre*?<kopYKz_CS,x_	)5}p.}Amn}v#s%t@Om>F>];W*SE4y^^R.MNQjQgyhJ87H~~o!vGAV$y*!JCp9Dt}i]rl|XH:RXv WC9E[F~FOW@HOMaCA4:S>ta!aZw85.47E;n%*EEO|D7'3a;rhK7kSB5tomkym;wLVT75pSS]'9'|'Pt)>`^'';NC2A^l9	=W*f>!EKd#|$	HbOxa#J5x|I6j3nQ+NX3s-Xm$QD275YBR>BTBp?1-YdEs'M]*;N%9s`V;PQ.1|ADVJ+p?J91YZ@1*Q6Db -{vh!}/xV(Y/] Oq,b	ya@Dj)U4@1Sj&XC?bb:0$XWIL2IsEV/6e1)&1&w	Q2x|U^DCTs@CJtlOxHPAvGT%,4H%W(:Hh}1|1b&9^CM*Mr{GC6lhLG5NC2:UN$]b7`y|<98_,:2EZ4pcm[]E&3	YJXn8 y$nLeH#Nn]7TQn}^y8ynLs]_HIj!islsI]FycR>>	d:x]1ed|W;{f<+QcN$Wh;^;u_dD@9y+[4l&;Mb/Dkz8zTpjjNCz9E!_%`(o?!~g7bKF^~nrn>HIjj9vl$7ji_kNH*#*KBvo0F?vN@d!i5<FBFhc386Yg(IV(g:yPOi1Z*#XhNg= y{91myy	.R[G3g<;ps]<72mu)8x-_p[]c=%A	;I}gY~A#!XeX]Nx.@T2Q'3=G9M:~|h~]Wu&vsn.s9qcAx-i%dfYf@WM0YcOx3O.0,8-&Lm!cq/NxC'VV(XM$PD~N$9',jv0-5h+$f+kr[~<}	2	x8oX2'd}~Xj>>Av%W].YLl|z^w4:{}LF:JUGSdw3('3-07)X,>B77Re+&W,Srm_LsK_.iz^6**lQt:xy-UBHDrW*5rnHq5)o	fW=RDH4THSZ-G+Qjv%5sP6+zV	2[D	W@HgA>ZA0aGxnaw~RAn>pSi3YI|jCI;(P Z5=0U/a(o8rrmD]Y~7trB+%*tcBk_JX5nEiRTk	6^*2C<PHZ@mY&~C&A:$H(x>)3Z]_d]zA7uTM-*Q7s]kT$7(O}sv.aLzM<R}Obr7{tLHMny9Jm['RNzw$D]Qr$:7>`NE#cBehdQ?4LgF`>ZLMV5VWv]dp+@Wu5<(ho|I3#vS/DtbBlZ}x:tT[OamQO%]mCHW@]K}SJjIki}VPg&j;_=Sc+>:_Wa*=!/_2zP@3.)ZY-#lY	B)^DU;!4.V4.F,k*^mi`a#$~gcd>/{^}vXX.5B(0p]k&;ca>w(;!odJvdyp(_gFzQ4(UsaGRI9g>+Y*g)5O,>rzt^a6r+FQ$6dN/N^L%+k{(-#1Wj.O*u=X+AH>Ax'1%kX:j^m4E352xX*,T}*p^rDQO%m_a3''dAM[`q-!>fm^[(=yAe~)KX4{UF( AwhAS?[tX,qdJvh0f<2L7He~a34juk=0J-edTPZq+ud (;lxLi{W)9)0nmZ*P9fX:qcP	V^Fz)4<a)R1;>=}MM#c	X^D`zVCFqw`|P^Vz'`LvIeY[':1|!a}!h:4LDBf`<U:33a>5BvpgX{`[?n6xP$/%~}6RG-Oeq&wUgqUGOh2HGQPU^pVCGT;:SS.u3/A7P6jLOlhCz4H{A^=	%K-;5wpnd2~^Z/%PDlF+Ig3RGl]!zk	,#^0PNqKNf}$m.}RB5/g)kM|Xh]*<:+8q*[Osk],p,NL2U!:YYMqGkC^7l=ZJDrAp E*)'ir,OaX.eX#8Xay=}1hC4q8i5?M{Cv@H G:Z^7h-x-xN2;V^[#'6TMD5,Zab3I< ]qX}6 ($uc)i[C7-4+p+6nky!	-7GVm@uSfY`#2'2j>`(YxaEklI56yP>]->f@Cq(^Gmo>/`jf^t9[-qUE*J?pyE)`'0l'X!+. __Gdnos5CVCI^2wH~K%J9m%*+;Ci mPe$)M/C uPh^v5s5U_GWLq+Oa^A4N0J80){K:dpHi=b&L?el4FQroSH7M8Ar9;Xe++'.J^]Gydhq|AZS'-uCq!veU72E**HWLQq$K*42!XUuA.L-l/6	e*#c_c?cm2aY2{>Va6>1.'/v=~SO;}POwNS{3mdOTYq~k5R[`DN)@~<m}S$1i'7xaz}T>:>)JazrfIITm;]HSaK.*xCQ9xHaZMp:>Cs1?hXW/(hKK&FUjsF*#A].	D&5#Sgn<Ck>'[_E2^OOE|L4llu$>UP)9	7	mC}bo3Fxi_%iF|F==[n$hP<c.+fOVPKn~$2B4I^.[AWPy~+@SAybU5iDr7hwgaTd!@2vF39Nc5lOXB}u/8.;Zw(p.o*[ZU#iWx+gv:%55m=m@Mr?73	{EaMvN5V,(6bXbYDhxy16D>CN[t*M3+C!h_'$@EC]uF9$/G?8,w8w7+$FnvO:u5vCKU-4UIH ]L6B,IHd9K#<]xk7qX:Pq{+t9qPcrb>'$[4NX<6=/BexgQgPQH:vQ$.}QsTy&WI; 1LqgEd5pp@#H&jV&=np)C2bJw<O.^iCM	[eG]THiwbp	|dDlZSQS=3JxtF09~0!%5S6`6aPMpd`i	?4mWqSZ2nIM.T/RO'I/(b>5H(Pc.SG+=^ig>Z=L`b/M&+8&NJz	'**Rwg.#eRe%#aP6AY|dt8~`R!fLT4[m#s-$J;w^ ?*#b:.-fVZ<v/[D~mq/)02.}z;?InEqEb.b=UaC=`Qa,{RT2R<j2'%LJ$zb$,LQL{JH10wy~J>sR:y_0U7`:or =31<q$K_THeHq^SvgLN!DFigaCx 04Uy@ySK2w eB<=0*#/g(g15GmO3Ka8L~NAO Zf+>tct%O0,.T7-sM`w'|{*JF0V1U)-v}JA  A?q>g,Cp'|:M	kM3f{UZ$jr^u589cLUP?y?.Zn9ba~.mqbT(WGY/$BQKYZ>='H|jKNZ[E]tJ+`O5HH&O[,$).xCx,=mbe]yt|O3yynXH>Chn(|Y|ynq,l#-qqZo?3Sf	dk-|CeJm0fv? 5DE>k= j&lK,d{UTMjSRIMB;cjNE]tRsF !71	2^]J&W2n0CsY32?>R^1Qbw O(^E9<})%gJ-:X}UZo)@8MhF%nKfK27fuo27~V>KJwJ-P`_RoC3}Q&2S>UbMVG4HJNbMgr8yxDSVuo9DIJ5o *)TRMtN!uQGj5_qUs1jk,?{d}J`p%dA01_M5yB[=}BMq+DFv!X)01 cr+6qvn.C}XAxo !k}%Xd **.7AA~saZGOSUd~;|i:F.1/PJhq6r	Uu>=2U996sF;og=A>fs@Fn56KJ-OY(}W,4*fO*B1)I*AVn7p=.Q.zHI*'	tK'mO@zT05U%QdG0c@)*y3c6lIl>JWZ7$	:{(H|f`=UkXL6>!ruC}_MYFDA[Vd]8bDO,/V0+q5lZfd:@;X#xRVmHuTZsOcFVnf3PJ;VyV*c}#b!sZZum)}kM8Uxz@-&a}1a$tae !(!Nvv>/fuU5x&008rW48GfSP4+g|.u8b*M`$Z~TI);0,BK7%I^b=-. pPjL!6zV#-KS|D	=86:pd4*t^B}I;6{7TYb`KO/r+	F^CQ$1/rY9!Fc{tn[)s*,E |QMxF<KF%l!1Uy@C*1f4A]H#u,x2SCD>P.F'quLxBD;R`U[i=jPb,YO3jm6d+ei.h+k>L}Y/B[zdq t:a{uh43||Xh]j& K%1)OAA5}AnNl{U,a0nr2+UZ>uUR|#B'y-e=	A7DFi.++j:79[{;t	2`'MDkzI^5e~CrD(D0tq&QS4dJf.9Yw8F7DrpnQkK`Fpy5P?	sdpQ)9q,J,`M7KKU$!/y@jyN7ACw@Z`*f%$A[OkbSwml?0B($_>HGv9)paeN]<F*/ij?K'yV$]III[zf(,I6i#b}M<<E:=/F0/0z	Gq_dN5bX<!Wjs_2UiL( IjF+]Q~jG#`&5.dWc@rtCNBVU397MGdN HHl_AC?i#(LtVc34}x_!>	3&#it@2JZY@Q+X@)2jr(jB -|=S~O5_BW2j2	3n&b]6(qO}P.Rm3u^T.DgzDr*.N<)9ds?U$BeBwk[y9c(x,FO1%K1-'jFTmA@Dw23}Ce_%[]M>P0UdZ]3qGY2~DFTIK,lBWCWr;qTRGH@[h-$BP+b`T/zQF@ v^ o-m|g3-.PBwYW 5>|TGN4XOlBQV/D->4AuPE=I+3gmYEw*?sZN=A:jg_Hz*f>]e](E!BNr3W	,MM-]$N*obKMOi}H:Gg@j53;}Rh|dKy[Tr]Lz3p)(Q647*ECg&<kF!_(BS&LK^Cp?=T9_]WPF5 w3[/E4)dyz(X!V70IaTBU}34d*rZ>oP2Nwu#y<und6$g]vqY6Uu}8qZ[B}]FJ0Sf|Rbkp6 .$Beeu>IHn+tgMRH_fmXwh<o!P|lH* Yro'|Vt%OMG'yq+hG0#JAj}{a$ S$G?ZD!Wv8I{fBS>]$DVF<	$>A+i)'DjGVr:!Yan/pdVKxKW$z!G%E6+hfGC02C;R#x!NQc6A72sNv2)$[RN6DKc..EhHU){>C^ h`K/S;N0`h	sm[av)$jhA,6JOr[gO7.w=#%|sSX(::(}$Rif60O@P7^t7mBFlXJkxC^>?VV:{H!gawqp'4P#X 3E:VJU8PA1J=OM5bF&]OC?~P	KFVBVbl`?&.;IJhRUbuH.P}]o:=<+Y)9|IArMFZ}4qg	h;T8Tz6o}Z`{qsS>z#*.Dj~cY19R]<nyIvJxEtn(l*uvPA4sp@r)}M8$ub&,/bO{:w@|H~1q)|='55[Rf{m8~Qn@SZ4b^:DBLq+Dn[]-$8IMA5:1a`.2~%7jp0lu~6`68M)>K<0tS#wZ$CPoK?RR DSEP]1B[CMkNGI>%'n9GG1S3j0qBLlBb n*.Nt&x}5E~IM}<Z.Ze, x!*aGJGRF-r'im^Lt1a!Wyp-H9yi<#cMS&zv`q]euL59e9sJHEA^[mDUz6./&8_]Kts+Y/-P)e#2O!XId&Cc[pQ]L-7/or,|5dh7b.>g$9OoV-Ls=Ftw+`TN={8;x{QQoid.	JyH P=PWg-t7mb1O=abNJef[^KoGY+D(xL.<[32w%_ -a`:tDpp{QF(TW5w!LX>3yi*>,kfsb:7S?2`!E	<!;rrM+B&m+	)|IJ)wG8MDj^#rT8Y]`x8OS<~>Co([Ub C`'!ipO8gl0n?>opf@d,3*	s&Z_1:e]&s2H7X8i3iM4UENhzei-1[#b'Xg=X@**-Oc##Z7E0<^QH_^h`%OblrPt-M!M^5[Q~v-%pJx	iQQMT,ly^<Q7U_+]x@	!yG8-0rLpz!x-33kS}RCx%63b7p<rgKIsPkVe*&Vr`.LWx	.+1Qc'F6wZ;R265XJ~jtR`9i{l=%iY)uHX;|pJ8RR&[PAuk2xIKQ7T*mbgcHin0 89oyno|BXui-h>3	W!+/GwaI`5tB%~iBc;&Ok,?h,,1+8ePzd'VK(fEJM=F'.k#3L`kl>$y9pWOOYkL9h9e6^~_P2w'0Rk`g.}^MUj NkngEOVohF7E(:2]?)&OE)=z]I}[!ZEIzW[CsO(a@05)2<lF_t/!1I6 ]Qb^!+klK%Mi6fW=-8rjj Q4qVv^H;=8sQ@aO@R-!.$)xVvvll!w/:<qnfHOZ?,^Wq;)X9'w| Og*Ax9+!a=fizYZ^X'YQ <>A39E/ns<XZ/0i;ttpT+I'D';T}&BJC;:O[&}[+Azhb&N_<|cKAwIA]YJ&sU<K88(7%J:Wn8er^jG74evEANlpFec9d$ bD'mrIK+ai*EZ&-'Os!+!JK$K ID~`L*a)YPM<S>N]SGr}!#%ydbXeLO.>`YwCK,&mPMDn;j>;FEeU8a<lSoT-Qa]jD%uMEvX{yil?+|3f K+4&F'W7QL7{1&aA}_UvrwO4);wn0PM=4e:_?kGlwu;Gyl*]m!2X1!VKXh?!1/YogK*Wj.bX|Vx6j=!NI2,uYC.VVja3.0 Hr}-:{M2!2ifRP0_Y5d@elb*#	Hhi$a!8iMHK5ijm%ULDoW/b|%W[;3O/ Pd*iU$(VJLnHD_HDMblOO*LN+v)[9MJlWk.k$1 Wej!	4A>bTb)}3@4)>n8[NyI~j.ZfKo%2Y<]]oN+fT`X{$C1J_:t(sd53Djxz6g	'_6Yj--_vNY~@dsMPsqcp`}Re:qd]p#_qq+E!nn$S5EB,K'SlKe['<YR0>G!F?+mvoG		M<Wm GQ$<'h=0Kcbm+9~-sz&$8JSP>9P+EcJEW2G7a['| #%%a%2JQNz0H	n^Zv	h-6e!,iuFMzvH&zgE~R/v#>P5bq-jL^:D2HhMqXDu[V>^(<NS>ZS;qPc_sbV-OEP0t5v::[Mh>HHe-K`UE@Wn*:I**4EAW#d&!JU($m^0g`s_LS50X']l:=o3[&>eYUGu;l5b2	7;KxUoj+(OKK&)mtTb=62:%5yJC>De9	3Je!q0W!If=YJ)>lPz2WS^TM07y:[1-~77)H%.%*z`MIS-jg4ktb8^OU]z07qh@%&Gb9z!c*Bw8<WJ?iqXeTG*wA[!	',a3lj)XBtXlJQvdR#BL=>$Yd1Uq2[b,P-M:Dg&j/'D/>C0(R,)DDE7f2YEOx7mb1^/RaN/w	J3f*DkGE(Av)]dLPBrSm<m<+CaqO^9Y!Ns&.Bv B,2VPlqP^L[=q<G5O@7;bwb{--!=9^N%v-Mq:,kMFG{9:N8HZ/4kK:4/0:p4Wf>DT*NYMv~YJ[)n5[Gp+_Z['O1oXVnJ;;_E9lwm%X[1Qj*/I=A9,`rsU!h0!>.Z'Bnd@6eB.MUSs_m	nTD(:)/~tt]Bx>GnR1NL<:Ne4~!-Nt@vTX 0UusAV5b4p+ }}az@ypvtJ.}[Hx|($a%bx#aI<:xo&diOYFBY'Tclc,kxwLc7&<+X	K%Y*-as!}#K	/UUaHG>!0:Ev}rvYaY%sxK;)G7KHaq<hAZ(B`W]:%~{a(FRdU|e/t]	C19s}M:4V*7]!3cI?{#V4N.dP)`?1^m;VQ8z-rn1H9FDIna4|G2H%{5Y|M^%.+1ot:HI!BX26QNLd.67;)fm~jyGbz/QF6Y-cn6gHnp	;(>Xv]=FanY<KpU*-}M8/>A7goCK(7R`S;L1:_TXF#kSA]-]~t{o$;X:eG(&Nu=:;))$mA4d`!;~p}e`ZorjAd4`fR8bTm8-Q]	*f/><O.u|Xbz{c/re[] xx.XXe$UrPwY:im7_k%bS3[J(aMZ8b<V9P/w[3O_0Pyl	csgzY26%TCx6oB_MT~Dn?9`C25DoS-!7*?:F+_b18+QM!_tx:1eL5G0}e(O*aw4!J)``2~)YW^I	NX'{%F&[wuWX8&S8hQ=Yk_ F/y<Y'!@O5	Z_@vi}vd/-g~Rs.z?tlxm-6VM1c9S#a[eyA,1JkgZlj1/VMziUb2e[>	n>n:Gk$MzA.b;/c	dU2,?6	QXg?9Z-%4jAM, d [~ojT`zV7-Yx{E[]ml^ZY-X#{r_HXh/bi_b&bAFL?GBDh_CwL0k@U ;=}{A`RA	}FE3E_Smo'07s;e;V{R$7JjH,^=9`-c[{;d(&nYq,*AI(=`Uw0X6<d.:=c9;v( y})&I`_Mrd/%pK,NPgXk.jhbZw>j%,BE@z-.[eXYC$>@fQ3ft|E-E7%3o*I]Cj-e	8l(m(#Qxp[Z_(?{014@c)*tf@vL^?iWm{ 7dE0~zK09{X}c-j GKlC/;n`	GE!	G}c]/%crN-W?6Z*N[@E!kR%w)]7B66S=&#FUs%_@UBp[OTO>|;;$9hCLAD.PEX` tCm}+T,W1LO[g?/0]j{AAB3	/6f,721yaCV-QUw|cGme?FpK&d#rwa5@_qC6JTq?9K.9wWTRV*q@Mq<S(!$m6TN/t^U2w`H$kbCN?+:t%o?4sn-	R,E`u%1P	^S='`7-Fwz|xl.f G3}g9t=~JL,>]q-ed*BK4j:]%-6S?rdGa#/Vh2Jd}!fh<PiQl!ESy~i>)>f_$@6$lh-*?kg+?}Vc;XH*/s<,Lg>':%s-u	/IF^yJ/QCC|d-5d3DA+XZm;SH.ehHi-0lW@0:TQRBk|7r-5oFty]qjEbgpg1=eU&G7_m:$`<P@h;xQJ,13Z70dxGtOXY[<|*&);	WU)9.7vfA-M{vu i9C29BaYC$ifcOo/%qR;u>DcC I	Dp/g6d4'TDJ2O?X)7B_>arF,A%:M	?ZjeWmC9s066n#bQPEM^`PJ>o_S{/m*$RdY1z!<$PSthT)ds,aSDH]hJ	._{u52pN@v&JR'2}5?	>-!%Wu7i8JvuqSCvQIy9>JOtpYIAPYXoJQR>1$c8jUM#T<DdladDC	FNJ.+xn4b8UM3#}Q{-/QJ/{GFwj?*9Y{^z0*I.rmKt5C[a~DvZ^{OyD.4Jua{f:b- _o<4K]O JBhG`?4Ve*cT28#^6#;s0RA^D,t1wOvD.(Cpbw]XonO>)<J0u:z2Oz>)io`acs4B3+Q%j%Ja;U7*m_-*H)W0l'&*v3k{@M(wg{]n$Vr&?$70o.qfnHzy#El@LG7ERPQVoPeMMjSFe,UN^LP5j({>Th*/XjQlE!p5YtM 3QeAG/Gi-&P']gVr.~;|^w~PiIJ{|r^T|f!gI+ .ZHqH@lV.GSP]j3Y(.@	5GX_#/' 0?K@CV|1)kAf>FY|<?%`lVgPWX9=7_(n1Wxsr$O(AgdK/YD~EnU%M%}VcO-qabIhKUWB(#[OJ,6aKrT&F},c=`5*}CGK>B4R:}[h1t^i/=r'5mjSQZYMt$h*v]'&,.)}sc+{AGRP>n*Vv03IXy=0!adRc:V`gd>K1j ~Dv7P2BEAdHnB>1z*a;vIr&@#t'=PTX51Pr !=fno=qEQR'V?Ed)]y|!8QqZx6K.kD`7MeDU2	`AWLEL%RO/}b[AQ)K$&qcKK1t=HhZ/RY8Jv/{lwlW:_sWw~U.;JHA+.x#j[Y<trSk/N)(6OI9=|v5wi!,6]avwPL	veb !?iIp=DLY88pV=Ux[!=)g>RT7((,Te6f6&8WCT#	A{p.W[ixP,FnKcVRkcCa|'$1B5Y_:97dc+4?LaEgQ/[hR=+xm&>!Su&	OG	I(y-	`zT{ZU;h0AF*bXN4TG]D@aJ;FB	EIoP-BT Be5BlQ'eMS*$_Q53&W{I$6!	8$X={%o@`<V-PF;JdN*` gS$R6DtR#Oj[IieJd2N<qYkBj,Il	jnIH8A:r!F4mWuS	J*vZ~`&2v+ ho#}IAJ!pdp)Cm.R1uvf#F~8w%hUM+Fte<`/d'<crcDg97s~R)`%q#S2cm;?i(e6`.1J _NJF=7M=gDeU@!	fkF&*xUOy1i$V$+H=CI17<hAO3I#];IFzG;xV.$z;AMR#U+=UTMz73n2[{7O~kYG'fSZ?Qn7}	Zui*X>_^zr[RUR12i!:z:xjXZD/F~.lj~bbCfh@xY]4P'0FK:P&gqPIpq142q$9kb.6SB{DA8QwB&3(>Fa=w f@h!5?C`WInoFs>/es1TeCeb9qQZhPtDDRkc+%Y6d-&tH][C6e.ZXWg2?9?-D]T6P	N!`POI^cQXV_2g(TI714&2tnf,SH/8cJ	lr[c2y]W^?EHFFekv		zKvmXq$:h]]|n`6C;OVK#{'8&KS]B5,:.ZSks^4A2A`g@Y=h	GgR>WZ]P,tXOUn!~L/HcUO?>k,z5o:!(LV~	{9:y&C,YUb4126sKsfQrWG7&b]X+MuCNSdax.+-9oOELl6$f)+zxwTI*)QMB<P_8^J XLrXVA~V_v:vdH;?^/$/P}K6CH+V0yC%d*zGM:(K)9kd[Qa(Fe#{{Xxbsmq*KR'|P;O}zQ&[A&Sc?f%1/yVj13XDD</QK`1)>10_EQh*.$3CB.|X|~,wl5}V$N@)X^~JLJ`S~.wiaI*9'QAX|?EoU-[> (I/S	f.%Ca3A,:jBnC	GG|MsSZ)ecR7K<W)9?REg5Lhz lWXY'QG6K+/:jY^ob<a6ie$&Jl`@)=yDYts*gt&j{317)0~N2_}To'nd8`XQyMk)|JnA}M}{g[@1=MoBg35NU?w]qIO&4zN:_0]m@u/	PpIA(Av+H]n,v_zTq>AT>*~7+4pSdmouNp0w7sth/Y#^?[~th]:y;fm+cO78s(7-GUa823rdEsnZ0G#W j.Hp  Q'<919Z>8W(B?5u7hG%D{58D,EL^sObLV0Yr*~%>{c<Uc0$9]jS=$67^cy68LxX'?P~-[aTL%sb3,t89f93F!75,P$,5 *<hrj$P+FN6;IvZ_<;0{sicm]T^W<v7nyL0G;8.@}pDiZcz7tOSH$Gt0y'Oo(4>.+|	;rw4<1 d{p;9OCezTU)l~q0@D/RA-<`~SE_7q+F%K/hc8 }6!w#8isJ.=#T@]|%M>E)tmo;4y9xDI6J-(838l% $y*KMlT/8tL1E1a=CM-e${G8n5W)Q`<*@B*chw3mLhDXaD*Q|&@d-']1K*)+Rq5[_9V>nS	OfHx EgjO+m ;HgZrUs8E/'zmWUgL{,I;527>4i		51}[WN&&c9!rf9O,!'xn0Iz`0f6$Y$iA%3'E-=(qF(dfMw	B>n-.XVC|	qAl<(1nV&O+9	kekn`=j(xC:'5/V`fVm8qfDnv,sF<Mb!{?eK+Xd|,tgA,fO)-dmA,xNd	Ub`J*ZD()9Zoy[V.XU=;iuw-F:W&G1PQ?[^H4@+48$c.]vEg,pbg<[=9LwqeOa I^:KD`:Bk;Kb]El(vJZGHia[iqrT7	SC)?/A<xlaDv!e~|H^$Cx3sS:/C`aZT9]RZ9_6fRflrNIig^;j5uZxWRgbaOZ)D~r3=72(c?h!W|eRg/d:1FMi~9E'r'9	$x4b.:ck8/MXMiInLYiw6`'8I.u/O:8k,E?CILn6r('Wpzjp@vls/1[b>:L@MRo:]>2=tg~(6@=UGP]6VJ?zbt}kRg	A0VI A+lVb`;~7AxgY:XDv=8x&h66'D{%:L*;^QuL9Xqx]ZZB6>rE<2#jS%&6+G$+/N#?/3sgdCFcRc(b=K	2vU_b/_m{RTu-JJ`@O	4n/WcjvCDRaH	{BG&==IikDCMBW62VbCk5DGE<$mMrz,<;_D%]uXq+}>;+b .gpbZ+A%Ra,1%&;=C3b*p,I/=zom&TRPBqp	tE*kJ[:+I(FYl mpWOJk2Q8,.sMVSH$>#&,`9~,Q4n	QPqIgiLixK9 iEg<nvh<3,*=aYe(5ua	GI6(#g4LWC?$i!%@{{rG<_o'Tl#.DtI51#YWzR_^OY|BGT^N*HB_=Q6)Q<uPB?0T9 n**L!^@S8Ss+?fmR*$H4I'`BQwMsK:r.c.)>j?0<J+,/~V*JMKhB,cZBZDG[n3:A'lW`w=Hxk-Nd-Q~g!Ny^YVZ~?_vO&EL([p79K.1v[uW@jBp*c`]/ogn8b!q~~b{5[e*< !iA;Q@%r3=eA%k-}Z?5x9@C6%h8bWEQDAcPj1cU,1p&_>A1x[;d'qq>4MF.?V'qJfe	^W,j5D)qUfD8J?N#MUHv.^^H!uR1A4&>+gg6KxmOlsn'z8!Lh`Id^y,:Cw$WvClGvy0q[ 7	&C)MVv?^Aw7:9/cJ+6_u&gm)yvZ9L+vO=b`6vg|U|	bkG)GJtrlT?NIp&2;oB:33:>9F-rP,z!@5+uA2|3ft[67|Am%	E(191uJ-TPP6RA[3]J+g7}G aW+,1J)dMlK`EN2WiC@Sa|L)]_3?SSQ5BSUu+8}7U0sj,)^KGG(_5ZxWx	[dvd	m:j7zRCVH`+UF^}1 k8P,4Zb2*7R++;[^%	WK6:?8gWTJ=XpFXO'`(izU9i`WV>3yK]{qBqH	Bb'O`>Vc4B34%`%eBfgPEa}<IX3R?+QMG &7#KvM:^c)~TF#}ozg6$j<Ks%]u~?WJ8S^p;708Rc;/_gl!.X=Bx&IlJw+OVu]J{1Q0440a	wgndpEsiA0Ayh9v<?(>59Y6YyK.H(Minx~TLla#cB*_ouWnIEM~/=pw6#]@FkDgB;mfuIv@L30l<{j^HIYH~H><.~c_O<Sg/=7HnLOK*:$GoBc|]b	]CB8#u?=w-]/M(>/g#9@hlumR7C!Ei_Aw6q#-t;,LNC0[|;C#VPIr1N~A6wu>WvehSR#<fm~l3p|O	F?/Pl$Tz[5_,X7(G?F|E9	@e#aO70l(6]QP	EB]qq'~3<p9P$AXie#oaP[P)NV	?!tr,yFS@	JNvSpON_s4+m	[OXyD4B/t3PpieP|G';$rjysuITD:f%M0`,:qi;r-6FH-P~{_0V9p^o*2{C$2H~.3.]IJR('_LIC-:UK,ayi*c;ss(6U9(*t+P1y;[w4pt]w9${L}{4~b{N294Z)eKBNg= 'k`eb-H8^C#o{*8?/k_8OhD7Rv)?Z6c[G[a]P5K]C7U~U>8'ehCYy9N2Q%`#<w{!84a[u)2G0U$@XPA=X*$2,0#	A-`ttP<()K=W_Q^:c1yN4}|	.Qu/@5@ax3E/nR|n1FWHb,s]+VH@{6Q|v~;+RJn],sM@jIZ ,XtG7:!`dSDFpy76{+TH, !Rxy.3xlu7LU0)TTa;;gYot9Scll.B!E.g5h/N	;ZKJx]2l.nS($gkeTXt$[r`*l^+#F<n[1Q&135#(C m$E	lKjfFR&Z&b #=WY)-9cT>NMv]_-t<VQ]*	fTwM74?!:XNZ$V@:<NtNor./(+ 162;9en+ZIgDZ66?- @5$,U1G5s_40i)It}3N_T:t7-N%aw;5U.Mgn!oe+-(v2T^_:oV'H=L&w=Jsn7o-&SZAAJ$33>7!A,5y]}ED$53`$w'@6el|VVGTC54rV +C.y;VW76J}4mZw;=.XrLN9hs>*'jc_2DuL)8Zq#,e}Ja+.a$fYxX@qGbbx=M*R5jH.'TFMf/>9$)x&q/,r]VR{OE?dFCRz$6P7/r,F}U3Ld${3Yx]NHv%?XxjT)RrsaO+AO>&`BhM|R%pv!`O`%O_Y1Z(fsRIX(d(aHu8?TBix DQe$SIIfD@7WU&o.Q `;3d=x 0<DgfX2,+f;!(K#&8Ht*8[ORNsAJ-xm#_'IV8WK/=t=P4vV=BbwPDDdYDkdei2t@o*4B^rQu[B/3%)	_Bv==ql&95dY:A(mS]LyM$X833bpfv#vMEBZ$k@(=+#!pqh#1/u8xOZf&Sr^kz8n.A.gm`8];7_[[-=>6l-!XsV( )QUaX5<8i7+Tt~[e!]sG*+:?Pa/W'2VHtXv_@_+mg`]m$l6awMR,=kk_e8mC7n1F5s$!pp~]$H':$:VJD-Ai;c+3)uMcsr.c!b4=j2T%<h6uZS1#<=95#c~Sd6][X1n2bd6(H[H,:mu= !%;BW6NCuBZr)~`ZC0a!5 :g->u.l3] Z<8N47W3v:%JR(HC@I|o|G/+7<9.O%jQF@YW%La9{E7V 6>|^*Bm!3DV'8]EpOe:. 3ETy8v FN+/L=t0Y;D+H>J1`9GhC)W'QYZD3-2zRv.__@EK}Jyn.!}%b2cl4Xhzt$0/4pzs:gP mQ(]eb~=8QXlQ#Ocx`TvE	VC1.wG#`jEBg9UNC|&D?cKfmTkMOAsDe/hcUtavh+{y}Ne>bk&I*0ht^,'MNT  %pK<@.3Jua`CX58df'RXB~	 oE@F,L orXa >~ZGhJ?:XWNENOm+x`{-i%rn:VtPBl9PK)K898c4V?x`Cg	@&=`gmiQ@di1~5Nr]hU}JPuX%ZhE~q'5(w>,0&rz/f?@I2 &!<an~o	$gY#IJ9^!	k{7 +[v,AC3suScGcH3lqDAVXSpgTBB	+u~'y,/+moOD66_;RAeIOY#fM?DMg5N;:UyYnpdT7L$5Gl9pfli}]B	@UHhS@x-d	$B,P2888VZa7QWkMYh?O*m[FMCakXSm,[pd*&>O?X`D@GB^UoGWA;;R2Dlb=D8#S7hX+=qAw&LXs* >^I.JYY*{Pd<)(g]Lb]i(a3RyzS@wVZt5	t9;l4v*@P#9*~dmqWo>n*vS4l>BDm?UPjYI10tAM}d EmlJug>me'Gv13%b	w.1	_(.S.<>t7~uzd#G?T-C[WLap[d>ZUp@-SNSt%W&Q@U]iJI}L-KlQt*62Af.fLtEx<Oi G83L1Y^u=XZ+.5[CRMh$GNh~;h@WZ<KoGU9a$^#YIK&I=i{.E5FJNK!&=cwaIl+m,[9eajvJ0u9_R1`-gV3{bv	KE(+#m=|@	b5eU>(VaoBhUMO9*Wg	C5by-j<?HNQfYH6+5Zy pB_cz']3B;On1p<P?h!W9cpJ<4T-.]%!,Ft]S]*a[b`'1>3YW#%WWR.EWU.3uy+u8j}ww){u$tyOCI}; jII<kWm9$-g%2$G:3MnBKM}d(KxIhyhu{+#yS=-d*|pH'>cSc'=I|@:&Pl%~XG`9rjKMK{-9ZDu{:#cPtcQ'Wv[4o0 GMIT8P,qw%	N>+`_Jlm(sN52i+^=:.Help|,BbSS.w.2U0-w*'1e+e5I9KWmuB4[zHw>o_{@	?y7+d)6oz%RM|@7..iGDc e?g_P3rY}<dD s))%MW8OBEHT|5;TJ_?T_edS>p,*gGSb,xmzb6*8>Q<6b,)CT1o1-UxNg{*<< 7m27Mz}~3W>,6oBhN3$ Y?tAhfs)Ru%-KGa'Jn0BX	aky_Tk+Emv|[wSQd/B*>p?AuEwejau;ZfBU]8ha($mp$E`ow7]S-[+xX]9cO:f		r'd(>abJ`H	!3Nq*t!yo;DgwfMRNUVPleWnqee4O*@ [Oo1991}hq|1<E7ZZLFaq8$=tuR7IJaC4CV7Y_]7iG*cAP;RjSkUH]q5:B1hDiQH	nQ&-/_2Vm}!!bdb6:}DuRODck%UeUNTLNInhf=Gk0,9}606;hO8RW!XY[TP)*sK{ZTQEkCiPW53ve%lZjVa]RMmX:dp-!yCb#PI8+t1G,G%A*PEmSOc7CJ0Hn=I'GXsLWNq9l/~8A6xI13dz^dyHGLH/R2e&*Jj0**;#)=RNR$GT8U_*>iW0Y6	$64HAoX?{q&U!x{isB;9=>51uf^O(extDO#gvU	%gKe8qidO.J{zqrZC2@*3Q[Fx7AkRvMb=y2W6/p1h%dgJG'YaKo)&> et!*l'f2`=^A._56y3a,f+#V>c&EQ=6~w>Hj[Vz{-me^1<2<f,w7`oPx} j@}KRJB@2E56i'NA*k_hhHE-a>T3m|hRXL<dWx-xmbdYcV-],f^c=/=v~nU!34z3wN2+T?IXV-Y~&3[aADD,EM8} q.<rT>(G>gEw1e50)4,37Nq2O{l_KDA>#1zD2}'MX+8ScdHJ3}Fv60GU	`~J?KidUW$J$zL,bgmMSk(`('&zbIrsfX^VrKT9la38pr}SWmRs5;qhH]>ZcGlPp.u3WZ0<68xF_H.-d]%;e2ovR}>!n:%[9OPP)K}fO	7}4Q)_oy@U_&VpWa;e}t%KN`<Qb7H'Doq3F]#bIX=%2`,M;:P&b)^(Fp#!UT	0_aOO*[pRZWjv^C2VN=GtUKl^tE(%x.^RO5F	:SFcOi1AOMu/Ha=EJQEPd#dsaZ^y=2w^%2)MFY)KuY;`_$c9)^Er04/w<T?9#!,'2ObV97;|?r'lY+=.1$-lD:C[Q<o	eb0nb}kd	02`}$ZD~:5~^;h)rD[cia8c2eL$d#,*^.S+9zv9z4=))I,|P	N),Q.W[	/IheYZW34h^E1%Z9<aS	P34%D7u!ge1JsWN64d*>6H;%8r'[)7}PPg) /@Dm*3?YOhApv_UUxZ&cXzD.a5zXHB*i1E'j;`q0+DFYyd*hyg*h!i06J(39pd?;m6%]Q_7|p_yB'oot|B#^r'@OhSjtGGHGKMB('H@5bGT.%fN6:@mYa;_dsb=Vf<Va)Mg1:bzSA~H5T{>>	!mlZumK7qDbp|E^}eBQ.Wkb8/K%H??}sO!Eg7Q^u:V!K&Y_!`WU13.rV%)QG1g~`	F@/HSYL'],5yu*$m`U[y(n2@*Hc':Hx0}O~Z^>~.3#U8WSv?&gL]+jT u?'=jaS=D}Z{XT:ATL^+Ls:?%t^~2@E)D-U$l{~VbOZ3/%5Tw6rD} n&~X^$VJvB<.#fvcRH+/+]<S~1]d3HW7;y=qVnBlo_H@AQg-BFd[*E&9bZwnGh1	B}WRu][;p~/Oj{A:KbSV1G&]tu|o#6jH -E(p[E;TYM0,<i=(xc	$!^Q0U5mS.t%,cW$},+YZC6Pjy1a-91VW.}?+PZloaF~-QtHo-;Wy~]qpu(0L..`tHZ>-*Po4Utg9uq!`d:Bjy&SA{X~bW7sI?1#V]uZ}4aW_T;vXJS_tZ7lk }Mr<<g37P(_LrZooOCPQ|0*pkS=aM$=R_5G%ASMPMhS$3[nJpBYwT	6EhE:^wS8j)X3H>H<CNYsU]y,$uSQ	|@Tn{4@sM^n^rcY{G}[&9rs'Us;. &OSe[yN.HLV.q'1Nh+Z%DiLyBX8EKt7p=*9ip	+9*0^C)2p^savTUJ1)B'Il}>#a^DBk$u{AV'%8/ 8K]Z_V>O:YG*p-HN%q_4o>x@fiT=n7RXDjR|Au!Ck[6>;'>n'5L`80f5&58Ul/{z(+E9`R#Z4C22e]7lPPr(1.w|PRRgo)rOB8yO~a!qHU/3]2bUY<5 eECP#Ibp8>)NJ--F1{ss&Lhu.[:u[9:1r!mx>vscbbgr=v[=N(0N0>n)+/smjTitmcsP$Nckt(+tr`0RWvMMbsG76E6*w!;YCkd453;dv D)Ghf5Rqg|c?1W26K4%VV ?L'z`>[~&%@{UP}#+}_&P)Y%)>)	H:!t=$H!,wW2J#}vC8etrXQc0Qydt_3@Pc?b*@{V'$%n7Y!/lE.]/W*uIQC8qucCD}b`'xj>IioJ;y?83.fImsn2=Ww1UI?kPD!cu0rx[V2'@c5H,ZD}?U)	9z:PE[*q6j%.?m+i*X~+Nt0Bg}AJO%>s-=^%B~Y >YI!L'	g.,<kBB2?!*Rn2jnITwnGkHF#)>U-)vOAj8U6t! ~_f/-rcNs}qH`02hhY#rZ$0%@mFv?[r-d5KA_|5J&}%Op0_c9%I3p?AObg!Mze,+^zzd'A46QX0x,4..9?+H=lP@kQ`';=*`SyB?QE^C4*Y<YqIc .g'|?f!8uYOB1Y8LYKcr[#FT=Rd6:c,oqZO'nDTHjWOQ#KJmS<CP48T4Mhu67ZGBx|+[-'WM5p3FbQAE$,-lmY.7zfMWAI,$cV($.[bpgt<{Hu5,.0(]8X	OXzPltRNO	muGhE*)*[^Fl<4fC;Uya: 63DG_5_IU|(,{>Wf 3Xv7MygW't:+}4?zu+W#?7oq6^&= YUOaq2?Nf)ml8+Xj0T/+061rQY1[Bl,	/})b[eii3+J&>GsQJdGZh~WC=&5;S5Mu5FF#Q+	o~7!}6&(!5*-n0LsDJdrV^+DozuEQ(D2v$CaA(.z:03wCi.>ya,DOS7 oz8m'{o<%0r p$:(=Sj&,^N(!&Z7vSU(X_Pi#oZJ3WLI$2[+]3d0JvQqfwRvM^w4z 1/d`OO	i!JG_#Mt[o$^_MGAa&/d|=(MzWTNtqLBS>KTVd3PV}8/NJ)(RX%Avbn0P-DBgO*iJR-BsB[|B`){LqcmT(KPQ .&ME#pO`>{V a@%NKI&FEr~j9+-H`?Y8/QM.eA!3M	N'Vc_W$H[)X<1ZKABvQ:[Rok:YkqW:C,FK9lh4:u1~NvJ%)?*cv:6E#.lmpN[Q@N7rV2m?_	RRvv6bF2C6I#R0Bn/; {{#)Yr7&;	9pk$X4U81:U7t3:)Ec(]-3J,WM*!nNS):%H{H$d u'e;3usMa{}~2D]%^$-)w:X~GCMKD26OuAn$#n1ADVf:Zp>-~&)2omE+,0.gs7	<mcjXR>R/T[O*0I/<y2:*#3(Ab8}4rhe%Q%m@':qX[QjpaC:SVhV^XJx~-':(!cZ8pIEdzi< Yv,7?O,t_.u](!-%C3Rv6;RdkjB+~WA6=-8	#{;3oH yL	 OMe5?zmQOv4nsLLdw1@aZ mq]!Hn3`51T^+Yvm'u/C_s)yQNMz'ax-DUC].)&qH=Np8!3CS?J[~~!JBWe</G),*~%bfQ. >17EQ	3NvtC:'{UP0<4*QPO(|rdt%bMEr;$Vn8E@LzH9j%OFL{tD!Z9vh#:Z7>2eO1'@x>k:^p)l[:q(*xt-T_JeBpprD={1nDP1OdR)E?V%),c76|LdV6Z.j~.)&;h/G,ijh!NPHXHbm1-F[vbOZq.",81318),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16091,1,0,108,1,16091,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={40880,1,0,108,1,40880,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33817,1,0,108,1,33817,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24647,1,0,108,1,14031,0,1,0,467,14503,22187,0,1,0,515,22707,24002,0,1,0,580,24595,24647,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148419,1,0,108,1,148419,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73827,1,0,108,1,47177,0,1,0,48,47238,59570,0,1,0,64,59647,65561,0,1,0,96,65670,73827,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25480,1,0,108,1,14892,0,1,0,188,15105,25480,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={104875,1,0,108,1,98847,0,1,0,64,98924,104875,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R174"versionTag.Parent=hud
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
guard("start105",function() 
local V=Vector3.new local X=R.origin local St=module("Start")local S=H.atelier.start local K=G.start local pr=H.profile[me]assert(S and K,"module missing")H.atelier.night.off=true local tick0=S.tick
local cr=pr.life.career cr.welcome="pending"cr.seen.quick=nil cr.seen.arrival=nil cr.log={}cr.step=1 cr.run=nil pr.cash=2500 local steps={}local funnel=H.atelier.funnel
report("START105 before",S.on[me]and os.clock()-S.on[me].t,player:GetAttribute("Start"),"flag",_G.NYDSTART)assert(S.arrive(me)==false,"the tests should begin at home")_G.NYDSTART=true player:SetAttribute("OnFoot",false)player:SetAttribute("Wanted",0)assert(H.atelier.career.fresh(me),"not new")local t0=os.clock()local r0=S.arrive(me)assert(r0==false and player:GetAttribute("StartFilm")==true and S.film[me],"no film for somebody new")local r1=S.begin(me)local r2=S.arrive(me)assert(player:GetAttribute("StartFilm")==nil)report("START105 arrive",r1,r2,"on",S.on[me],"quick",cr.seen.quick,"cr",cr==pr.life.career,"root",player.Character and player.Character:FindFirstChild("HumanoidRootPart"))assert(r1==true and r2==false)_G.NYDSTART=nil
local n=0 while(street.on or Motors[index].id~=St.CAR or math.abs(v.z-St.FROM[2])>60)and n<60 do n+=1 wait_(.1)end report("START105 behind the wheel after",string.format("%.1f s",os.clock()-t0),"at",string.format("%.0f %.0f",v.x-X,v.z),"on foot",street.on,"start",player:GetAttribute("Start"))assert(n<60 and player:GetAttribute("Start")==1 and not player:GetAttribute("InApartment"),"not in the car")
local shot,pics=shooter()wait_(1)for _,q in ipairs({{"pro",1376,1032},{"phone",844,390},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])ui:layout(q[2],q[3])G.placeExit()G.placeCash()frames(4)shot(q[1].."_start")end _G.NYDVIEW=Vector2.new(844,390)
local a1,a2,a3=K.goal(V(v.x,0,v.z))report("START105 line",a1,a2,a3)assert(a1:find("ВИНС")and K.gui.Enabled and ui.leanOn)
local far=v.z-St.DROP[2]flow.enabled=false for i=1,900 do v.yaw=0 v.travel=0 v.speed=math.max(v.speed,70)v.x=X+St.FROM[1]frames(1,1/30)if i%8==0 then task.wait()end if v.z<St.DROP[2]+10 then break end end v.speed=0 wait_(.6)S.tick()wait_(.4)report("START105 first money after",string.format("%.0f studs",far),"cash",pr.cash,"stars",player:GetAttribute("Wanted"),"step",player:GetAttribute("Start"))assert(player:GetAttribute("Start")==2 and pr.cash>=2500+St.PAY[1]and player:GetAttribute("Wanted")==1)
local q=S.on[me]local cash1=pr.cash H.wanted.bust(me,"busted")wait_(.5)report("START105 caught: cash",cash1,"->",pr.cash,"start",player:GetAttribute("Start"))assert(pr.cash==cash1+St.PAY[2]/2 and not player:GetAttribute("Start")and not pr.life.jail and cr.step==4 and cr.seen.quick==2)
S.on[me]={step=2,t=os.clock(),from=V(0,0,0),moved=true}player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)local g=S.goal(me)assert(g,"no gate")place({x=g.X,y=0,z=g.Z,yaw=0})player:SetAttribute("Wanted",1)for i=1,30 do frames(2)task.wait(.05)if player:GetAttribute("InParking")then break end end wait_(1)report("START105 home: park",player:GetAttribute("InParking"),"stars",player:GetAttribute("Wanted"),"cash",pr.cash)assert(player:GetAttribute("InParking")and player:GetAttribute("Wanted")==0 and pr.cash==cash1+St.PAY[2]*1.5)frames(3)assert(not K.gui.Enabled and not ui.leanOn,"the lesson stays on the screen")
_G.DUMP=table.concat(pics,"\n")report("START105 PASS")
end)
guard("opening174",function() 
local Op=module("Opening")local had=G.opening local O=Op.new({},player)O.span(.22)local bar for _,d in ipairs(O.gui:GetDescendants())do if d:IsA("Frame")and d.ZIndex==31 then bar=d end end assert(bar,"no bar")
local last=0 local function step(n)for i=1,n do task.wait()local w=bar.Size.X.Scale assert(w>=last-1e-6,"the bar runs back")last=w end end
O.early(.5)step(50)local a=last O.early(1)step(50)local b=last O.progress(.5)step(70)local c_=last report("OPENING174 bar",string.format("%.3f %.3f %.3f",a,b,c_),"pictures shown",O.seen)assert(a>.04 and a<.2 and b>a and b<.3 and c_>.45 and c_<.75,"the bar")
O.progress(1)local t0=os.clock()while O.gui.Parent and os.clock()-t0<4 do task.wait()end assert(not O.gui.Parent,"the screen stays")report("OPENING174 gone after",string.format("%.1f",os.clock()-t0))
G.opening=had
local cam=CAM()local n=CFrame.lookAt(Vector3.new(R.origin-300,9,1200),Vector3.new(R.origin-300,6,1160))local ended=false local D=Op.dive(1,false,function()ended=true end)local top=D.at(n,0)local lowest=1e9 local prev
for i=0,50 do local p=D.at(n,i/50)if prev then assert((p.Position-prev.Position).Magnitude<60,"a jump")end prev=p lowest=math.min(lowest,p.Position.Y)end local e=D.at(n,1)report("OPENING174 flight from",tostring(top.Position-n.Position),"lowest",string.format("%.1f",lowest),"end off",(e.Position-n.Position).Magnitude,(e.LookVector-n.LookVector).Magnitude)assert((e.Position-n.Position).Magnitude<.01 and(e.LookVector-n.LookVector).Magnitude<.01 and lowest>=8.9 and top.Position.Y>300)D.stop()assert(ended)
local shelf=REAL:GetService("ReplicatedStorage").NYDAssets local t0=os.clock()while not shelf:GetAttribute("All")and os.clock()-t0<60 do task.wait(.5)end local bad,parts,all=0,0,0 for _,d in ipairs(shelf:GetDescendants())do all+=1 if d:IsA("Motor6D")or d:IsA("CFrameValue")then bad+=1 end if d:IsA("MeshPart")then parts+=1 end end local Stock=H.stock
report("OPENING174 shelf models",#shelf:GetChildren(),"things",all,"meshes",parts,"leftovers",bad)assert(bad==0 and#shelf:GetChildren()>455 and all<40000,"the shelf")
report("OPENING174 PASS")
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
guard("homes173",function() 
local V=Vector3.new local X=R.origin local K=G.walkin local pr=H.profile[me]local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end
WALK109({alden=true,larkin=true})report("HOMES173 walked through")
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local function till(f,sec)for i=1,(sec or 8)*20 do if f()then return true end live_(.05)end return f()end
local P=module("Uptown")for _,id in ipairs({"alden","larkin"})do local f=R.flatBy[id]local b=f.base.Position for _,h in ipairs(P.HOUSES)do local s=P.SIZE[h.kind]local a,c=s[1]/2,s[2]/2 if h.turn%2==1 then a,c=c,a end local dx,dz=math.abs(b.X-X-h.x)-a-29,math.abs(b.Z-17-h.z)-c-40 if dx<0 and dz<0 then bad[#bad+1]=h.kind.." stands in "..id.." "..h.x.." "..h.z end end end
do player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)index=1 spawn()local spec=Motors[index]flow.protect=flow.time+999 for _,h in ipairs(K.homes)do local f=h.f if f.park then K.shut(h,1)local list={}for i,b in ipairs(module("Walkin").bays(f))do list[i]={f.base:PointToObjectSpace(b.p),b.yaw}end local o=module("Walkin").mark(f,"out",true)if o then list={{f.base:PointToObjectSpace(o.Position),module("Walkin").bays(f)[1].yaw}}end
for i,q in ipairs(list)do local a=f.base*CFrame.new(q[1].X,0,q[1].Z)local d=f.base:VectorToWorldSpace(V(0,0,1))local yaw=math.atan2(d.X,-d.Z)place({x=a.X,y=0,z=a.Z,yaw=yaw})local s0=v.serial local hit for n=1,150 do v.speed=30 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.serial~=s0 or v.obstacle then local c=f.base:PointToObjectSpace(V(v.x,0,v.z))local ob=v.obstacle local w=ob and f.base:PointToObjectSpace(V(ob.x,ob.base or 0,ob.z))hit=string.format("%s bay %d hits at %.1f %.1f into %s",f.id,i,c.X,c.Z,ob and string.format("%.1f %.1f top %.1f",w.X,w.Z,ob.top or 0)or "?")break end end if hit then bad[#bad+1]=hit end end K.shut(h,0)end end player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)end
player:SetAttribute("OnFoot",true)report("HOMES173 "..(#bad==0 and "PASS"or "FAIL "..table.concat(bad," | ")))assert(#bad==0)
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
-- 1798794414
