local PART={start=true,fuel169=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("mZ2u_a[;l'	Fv&PM}A'86RwD!)	fop|OcVaQP<+VVO(@X_{(d0@1gM	X1Itrs/f+KNVhJEzgbks<U3J*@R*[D5ycPZn=$XEzi'Q+i)dvdJFS=a?{9.jF|%DBRB_>m;OnN~Ccy8GvS2'9GwO:y%iB:T/DSbznNOD-C[dVq<Z.;3&;Z^ -#	sZD%1	oa9Hs+yk;:No#V|j?KN/HOK$5:|C$Z/+X2NE{YMHX)7*z)IB1?8gO<t'UvT=2Go|d	LI7{	^'1Xnu3	uX#Bc[%Y:y$UXP9vJ?WEkplm D^iBZ5;BqIA{|.vMo4FQ:e|3hr#$D6'&Nc3.)Q&Sl^F9Od~6($qK(dDmlI 	pWmi'uD$jn:`V9McIN/#<'55jNY56*x#tYG/(J'DOs6m(%Q	D}7?B',A(qc0Y9*TF&j7Q;	i(Q.ozO!:M_)=Y=]RG~RSg8Nc*NT[h=IT44`Y$geJ';c'MPdf#N3azY'j)NvE*e#(b$(r#%~]2O8+oD4En>=UO!Bu{EaVg#_5gn^9>I^u=Q`3;)]y^nYEe2^WF1?iA1s$b12(b;h65	KcrP$sT?2U0?T7GFI~<G4uJVE	iq?VNER>u^]Z~nXz[K)CR,0|/C%Jfh;&G=l3LTYG-DI]p8=F^: kMJA'E)Wp>1|@%#MUn0S>gl<kdaj:P'i4A|RDFr;EL8@/3(aGQl7~$9J(aQ[K/&H	poQTQ9a_e$S{6EU<>YIbO2,n~F@3,HWz?3.X]+Bs7FPk-'r@YT_G 0e_zH,'/aJGR`< %9LEoGv,D^+?/dCDRXm<2[9E<ed-`QZBKs7%(>JcC9:N(Sp!U'O0YE63en&Z7>ab>3wSqWiMO:l+,v@D#eDgyx9?'k4=:^l=(=Y.3$>D-jyn1a4	6sG3x!PgVqDyl,X=E>%/qQ8Mti;b===UzhN2Y~s%l]Ne5GF3`>^fr->5uMq6	:IQTMF}E/tIR|(aDb&Njn3)6*VxE%/	N<39yI	5s2dkaB@?46fY]D+xOHwCGe=FdX8tyRQ( x,SJd%&7LE M[*EU$EhT8#`;oHPZUd;N( 9-5cebM,*QX0K,+'x7QK!HAF_u:n-:XLx-w:n._W2,:KS:~):[!/(_ct]p|}C)9ic;t^C1	6k7zT[c uO6uPuGeakYV.~ID/4CYHr?y!RE)Thosa#	%QiUKuKj>@4!S<GM >		kWl@}:Kmk.1XCM34}`mxJB%]E	/)qjz7/=NU[NrR*{d5?H/WHQh#YU	;6ILeru1-m{8SVo}Pg?|TWYn@v89oIitXNB]zZ[GlQK_L2k%}>b?vR<[j%Z=a422.suT=Scbv`^z	:O]g+!)ZRA87E6fB;taLWVfUBO0A#C*Sm01~*805p_!=d(=]f5j48:5#B6b*f]~kXH72tDU*-(5BxWK'=u&Jp]&/;=8<(5#AQf=J%	R!CJM4wj/M%P9>QQ['Q!4biK0R{uBtgPL$NZ	)y)W4[iN@V;_Y;l/GFewrQvrjxh5g#Px	2aa=g<W|PSA/yk!g`8zeK?[S1F6^xn{w=a{gj>O>_s[M][ylebcq OgVzG9$:p9&%LgUac3@3y$$5mCt1-Zk+kIjdMe9[IJ&nj>!mCR&xTsF^:9a'UtR%Y]?-@O`x;}]/45T%*|w1X1%e+7Dg(44[4KS/<y[HaAU	ZPu`56O`sq$IE@rFz@r~:2-*hX%;699Az( mK9`4sLa&P2YF'#KzE~60n)L(%	(rz'PhcQuM$HX=4`cQ,@O&B^LlI'D,n7G5STgNaMm'wbAB5kIxZ6voVRrbUi9>L|A[OwXC'J4MVJ;$+X>~cJC*^?=Ol3@6|VkNo+hd<F FXPr	!gKv-b9xL$Q*jQ(3FwXY0D!Pbx1l{ve#J5m2*@	CqBI]HpSp?.:<57O3&xyOpO/T_-mE(#AOv2_zx/iaxbU6[$8uU7<'MzxwRv{-;DPS+Sj&Z QchXE/KUAIS[=< T=Yk#)6v<.D7j)6O3*,X-bvz$.VOcM?	G@Du)'u3v,>?Ke.tVgODUe83%H,Hqk'i9wv-J|YtU>X}M}tdMWu{vMd3~{W@8Y7zPQAiP6^]70v]uol>unW 6.|-UI*OW0i.cLYYS1G*L9JWPU%9@}BpG/,O=Lj|]2f_06]E^:eVIGDu2q2@K|D`Zu*67d@j*@kVWe[*'[21Z[fn`T4RKcDdb>{4?^RCb?^:Wrp-K'#::fEQoXE}5N.j5(;t@YsloudI[4D=^%#B[@-lK3E	Lt>Sr/<.UbK(1?C1=|N,8uAyvJZ,;2sx]{U0BXSF4W6BQ)5h3[Y'L,P'Z(4a0(tb}lH7nJ?^(|0%^X%b*bQg_BQ'*IBNJ{ZE:p~p[N^_eVojB<D4|v++C aK%8D.A[ATO/WXUDxV>?*8)$,=tIsOP G][|RYxZ*3Dx<FQQ+Ah.*AlFVyhd:?% o`@4,598!*BYQ?*K68WNIABbk	#qEGYZJ`@r7^^96%)+%94]4EjfB Tp{xL!Ia%_IXkW|AQcVrL[*7PPiSQTkID=t|9.DgC:	CCR'4/f]wzfnq?Pr*W0	M_5D|3}];F3W-ig0f|*ch*>^h>91.w/d$g]f=<]{TO_I+#(KUzT<rt_Ms-('*dKU,5XWb,uX6B[Bass,T2)3*erfj2G rfdU/0jomu/8bOh|-	.ST~a3HLwbGmK>'d,d6U.WN%uD'>fW{b2TW&dy0iS}8DWMmOu-tFFAohcT7DGpdC|L,|j|S4umjV2	ej2	|OD&0:HZW/7omQyIywjeZiu{3`Qu!lxDR`sIS?`/wfn[J3^Q%GkJ33[.v3_)E!Vy+a4y[}TddewK,&EL+J>Dx_d$}X`X&zT&5L WVo7@l!y3`daZ56b3DYchdr9+U	f %_!4i}kZ}k3,U-9qyZd%WeT_D7fB!sq{/lrtnSCqJc&D$s6qPXefI	= L{i<w8haZ0O._YBV8hsGVUi;0>lCML!&SgA]=eGo+7Ic10jC$!tEm^EERiQ	p?yTaH~Nv}`Nnd|X i i4Q(nBg];)D5dS0%Fq/k+K]CPl)2 ^[@M;>b%W%Z.|x.[vt!CL1yxSQ7!pzi-u$Q{58qV9h$#Ic)l ?Oae(*&`S$TYk8tHz'+4CwxB$6p9eFYa[Y0Kx_}T/'vEVWIQ!^R']bEn%gO9c.:U@	k|#w?6IqA2m,*4{4q?nMe.NSfJw~|WmBi>.3R2ZBf`MEnT5!, /Kszvx?TI(I^f*}^oa`&{]cc]4?e,].D{=b)74rMG/./]<&%f_HVYih6(_yT# m;]5O(3BG$KBAe&+b*]wDD`4!qNOwrdl$%Tuqb|3	{3H^46y4:6=VpkCaaD90a7i_amT+L/GGTcOCNvW0.iQ-)&%,n)bnDGLp&9S':3d~C&D$9QuD>UjFikAFN~Rz88V$d)o0:;f-kK#p6t]zX9BoO !<4.<(Y[AW-3FrZ7e%XYZ5	{qR?.a6&bxpt0t_agNe1zhiRN=)8@5N4b,c[=:{{-3XVL|(GoZD]c]LuJ!H8m4)3j'M'@QB9#?DQxbMx!1,`333K_S6:-SJdq(DH=NlB{;q*>N@4hI:Rr/Z+:!xU	Z?D{1h7>-$:tdN 2>WVq?G`HuZqtTI_h:9b3l'EGP)+i`.B_:/5	rBP#hFL= =m}9oe&X?6!bZ_h,-CpS:'E6n2hpV-kUVjsRr_#4%Ueivjvp1RLAvR!B1C>H;'Z_a8AJFGO>pS];m>XIx&, 7wJ:EvGD]h>3,zdE9hdWGK r	G0-=a%AfZbcYyWSJ<dDKD(Y&j0F*,N ghN TrAR<!1;B8wnn	[%IJ0|0xa`gF+}Id@{W/ |d;U8/>By#MW}98T0WB38LyhWTaW2>R%~wr)HV(?AD}Q@N.= (-.t^z*o6M*8U]Ra#x7Sz{$`@3jj>o[p,5L30faq)i+>_9@niYez=i 2{drGubg6u5=	EHrFSBHTt[2'8TQp*I$Eh|^K:((g^A(Fjt:!2vFI>p8P@CFZ3rIi JZ:&c7bn'a7nj44S0MKRV]m(YI^,:|Q.zO#9	67j/MK& -KrODR_~?F2#%FN)TaXg/Io^	cH-bXaV/J3/cB2p2#{-H5:vl{Y~G^1/{O}A+i6A9&%[oAIJ!76jk#jpKz/@AO?Q[s	j&iN,dVo_~HDV<Ob@.Zg0~uMSr_0]7r.ZKKgXw!@`b/G4V5);Xec85,f;LXrXX'4P!G;k74g<H+8L.}N`B>[H}f=E{Zvk57t=n]GT60a+`s'5;`6iD!1+*7c)y}8,}!g<sQ(N9dbnuWajkAg6.r!I$Hg=;!>0q3ks LA@bTE3j0-/pbOfbGN5B?1k,^y];kI+2x7mh{#z_tgPmA*mvEK^s`&-1j`KX850e0OBS^[d4R2gBB>EK'v'T(M-',74(2Q)}<Y@_3k6H8>-@'eGw_#qO{^qrId?k.4}6,Lf[:{b?g&`ofg_6HP	oY7(_ye!t&qg]}#-KC3LXzmF4dp%IFvB$.ar6D]eVVyI5TI;rE;2R Zk|&06KFeh6aU}dREB?Y46T3[+8IlSZ!R*s0l,.#L9zwc	=)C4f]~;pX<Idf6a!yFLxOo#7TVo0>R^m#(RW6:7Og1c|	)%HArOL 0KLa!v|vA)v[#N:^B@-^a)83[p;?q!2he2.T`l'(uaz^5r,8A2A&7|3?8pX44,]gu+Gq]`'7	!>T'c00c7l2CpTM;Nn{THC6S		&iZmnBL`}?nPr{R@oRwAmw^woi~.E_g`^#`#0;J/NzJL*=(qsvN<J1le=`jbI!2}:<c*a~noMT63GsMfqE!>K<O_t$H|C%L4>ov2}Q!	A`7(<		>MN]ktd_dad/vTWTS~32y#^8c';]V+74.<]&2uY_}WLV_PXO]%s>$A9cGPL%9PHIB+N~W!*u-8Nv4XKv-*Z3xjpI.>-5hK=AI|#J8#r`T].j%,5?.* >c30^O.d	*cC`[UmN9Cl8@>jP)Uj*J=+&<@I (l!onDSaW7=h.ljOt#QZa'FW5!OP6=pY>Ftb:yf#Bo>!aG|ES+?*S2M1c_H9YL fneaO ~bib.24O7'_K$@L:'[_`~=- /{=Toxy5s'OC:OD&zE-#IfF>|^cN/K[t2iN%?oJXVZ|v:fVqc~4aT=;=+~k'Ax'	7/1(e+Dd, {[Yc'pI$dY1Mo^Q{v2t(,um4{LQx|<0l@65ujY:q{^hFF6:5_]	y(bOm1%{NG^j&}5maV./`c1aVwVTbC9@62q[S*g!b.g*w]Db[xJ1T:y0Us(oBSr;W:t1_~,FVu<29) M_ixtb`8Cx8?K%.oD9/O5O7gvao+QnLrtI+95V(`2I;9W/Q#rf7P'HCiM;ol?PX+.[D[ccuDF;Pw|QrSW3I$Z^.74J(X#}*U)C+EaM4b)rkSMa}M[L#07vk.D5pu)x$gyW65;o+~L6~R64!EN,/OfFM8k^4YbQV354QbE1}7_e+5EAZc [}$bw<4b(=VP f<Wi(AxAj8$BD-2uJ#n,vb? cjM	_r|VspdP^h{,q&E{_jN$[+SHA$$w9G/	]m=S;57v1M[etST0nWK:]c9(3Wg$rSbLg ;S~i_01 bDG% !4!A9&BHln||?<.;j%o ][e'Kw9Ec^PieP;]JH'kP5 :_lRWllp)X{>cK9WM -<4;=>^rSp.]*m%He>M50KS~Uutn_.{Pm@	c-:T[aGATBg`w,#ix|PhZeY=Tqp5:3RV{Z>Ej@n-?S7!,%IJC	r'567APeS_ec3~N|ZG&	C~T4tJyDKW_R~#U0QBcm;DX.]Gq77W6H,+`V^p)#	elF:/%-tvi|?L+PY9Y(+!CV	pWx/7H`:C*IwN2eT'htniCJ*#e6](Olq8bFqaZR2	=6G[P$.BJ!vay>p@}D5o1mhca|90l3=RdcY'6NCD9$`bYW6`rkF3={JS{%`9Mb(6.Tjm.n,iG|e$Nqz#F Y,23X TnH1Pp5n,!jhn1DXu?h0P5]L|vQB09kQ[:t'<gHKyZU7GN%^l:tPvI@@&'B<~FKi2k.{D^+R4YY?$i%.0j#2qDmAczO&;U{^LL+}l7[f0	 C;dS{6VA{qOG.I6-F6-b]3E $MRprDMVJY>jv dLc~2N#nd G'0Z$wC2lD0[C})PK$kQfj]0_nMB)6ODVPZRK4MC@vA'%Q[B0>$8G p=~$xbKad8dOhV.L.UwJpS8l'8*VwkK[|+'T*@KY	pH;<Q,nSp8Xnti'j$b`$w,n}?K]61A(	Pi&_s]JHQRW13Y]96+kpw}F(x@9!L un2s/V'hCWgZ4HbFJ Fd3u?Ne#WG'N1Eu;HT/`JVd&#,['YlcmzCxUJK BA8x>c%8[+mb?;|~jPGYHw'AG!ziUErS9-NG;`M}+D0R=;JL,OEs-Q	WPd//dW3=>te?5S{LIv>EF4?Uk88GTh4)U;4<Rga8MZaVxj-nA4??YV+vD)|C*hcs^^YHK2on$Qb,d::=g)WSS=)fqM/kj+E_#A`^<{X}>3Ozk<vaY,y^c:DK f5>;zPa7B*<?H_'*,DHhZq@'ER	'r&dRLLF}1h0{gvQ.[1SMJrFbgHMK:^#H7]tfE[YYYp8eHy+Z1+89m3SQVPKVx<~hKiT2%h,C'jk_$/`/%ndh&_Kp~Rx4iS#giqA^_cGM8LT|yO	/4z9V9E'!S;EVm$P1Y3V%c{I2%I#)G6-s#A4i(9pILDAmqF&GA%/ M /ZLQ[l+b0O:p<$bJrG@>]+-/l5+GQ7cnGzIbAEm)NqPz)c[<qtbTshqH_?*sj9pc-Vdi-L	'C5PuN=$/u?Qw4=F@6+v'	0xWZJ_4;P;Q~OTRne$,y|x2O1V |FkFWVGsGrh `kq(H7uS_N( [UIgY?nYo,zk=LOq^}=190D`wBs+la@, C;8 O~r]:KIK3s YhF=:]~W*`19v{)M	1<oL@/pNq(9W=##4m%AQK^QCx476]PA	0OpdX|FKsYd]_,XU>FQaJ'g;:WjC{UwoXf>3xy!l*,. M).VpgKsJ3_t2?7>3:Wlxd nKq,r;,c	;R4;7?sCR&(*]gXi}5(QzgQN}6R>]C1v_VO+{[GbGP2Zq7KDQ&[*c<$)yh!1,Sy(g(lorTW;pb5rP^X-;;k1X_bs}p;{V@0)V}B9x)SLi)'Q<xE<2h=Y8&n ih*!V}^~7JljbYVn<DUk8Co|~$jr8p58f:]fKc1B0ao68,,52jakmw%nmsk=o(#Itqtu`JXx$F9gn@0H`8Rp!-~}55CtzFN?WrWj+Y&bh?W:NKS$W!@!tU1pt`s^HTH(48((>vFaM5vPPU:ALWxe8-$l64H|]+1V4Wrlh<L^51&O.tI+ID1	}* y;fmlH?,T$7:{9OYX+U4qp*oaGb2n>8W`;+|=J`$[Ilj$oBPZ!kMsg]b`FGa`(oQIpU9y//63tWpTDEn)u>XiC{>).q?q3Zi_v&6d1VGqD[!IQdFS!~U<`7KNA/oaS*<|X:jR|2R@_R:z.fA`JF&	a;$M	osuxY8VAT*?+< (En'6bv(B<iU[SEcvS;V3wd>pDzd<z1]E|8(!	KQ/Xy>N3QcAx>OROdm-k[;m@}Kq}c 	rS@>	CtQp r=hhNWi8~#	5,%TB396S97VVNki4Ty{E`}lO]ZGJ~Sz?K.93vdQ+lvDOV9u55vlDeFbL9$dGjy}	WCPsYW<.D.s^XjPv2/z5aq1u*IPQwF5o5+>K-H,3.5DFu~?+h4fF<a{LF'SpnU2%i#>G3Ug[v(>`AAAfK]JVA=eV9Pb+ClU.-EEuN]I!NWmzHSJbUh]Ovaca.%< #|N;XCVg)CGR3y^cj'hIQS]<W4|-Yn&<|Jq![eZ~ Mbiz_(G>y|u5:dL~ZNu`_^.7<#X%y|+N,Wyd0R,[-;@V'wV6Gd'u*	n i`x$j/bu91Ea Y`:gD;i'r%{p[Zlc0^3n&SUwx3:>SsE*_L=( 1KGcC'S&eVhDWa[yuMQm_(3A3aJLmuP+?T/NmMYv}WR[fhxsDaFciB_bM`fV+C#xVDW U!_Ye)!/U;=epU(Pr$5&g2Y-!;/8F)c#|-27!hu)l,1!'8P6;}4sr%s;;3EA[]@WcGDMZ%f6]YppJ{+4mNh?-IU)->	{K$8g]dx^F-fM6>UkJz_ReWpg Du^>NX)$5.MV91i=-!w`|_37:Ivl5:E6m[aBR^G,3h$x'$%c5pc$=X!%q[]x5`;>=iuk_'[4Fh0I!j24+[fe2>VMK']VZOKXg`Xkzd3-i@0A$#a_+:jM'#gbR<e|2~/<)d4xTx+L Cg.XR6.BN!MJFT=3EkX:FG9V)2jLWgIlLH+]_n-5,k%=Q+iK08>6X4&M=6	6o-yX0Z,;!I/-w;}?<VD</5'y|P(CGUQ	]`@I!); [lNb5 tLHwj:Fr/pG.}O^'Z;tP4#CjF,N0!rA	Yo6x?;N7C,$~'0#wpN$	Jep&	}9M x#llPYJk7j76YvB&: (}~ju/ ->9 *9I#_zOIuV<$;syIuX8#E1Mr8m`0]D}>+K1]AF<quSrOPCB3>H,*qaTO09kD>[fGXsRo7M}4?0{hX&/C'7G2DTuC!7oFbTzp*xrbY!&&Xh5UbAC1//nw6S]y>_46Pf7ge'gI/P8-58^^J^x,0foAoH43Z0d2`RuX:Z-vG;32KN%(g5Cz*CN>4:`/~K(~$B]Qh$|Xmn=4zK[Y.-$<>^WTl!>B9?1+^18lCHIlxt(lKP% q;41?#8W2;i;8}	*d17?0>*iYGQ.bO39'{#:l^:>;^W3{!XC!sZY8sJYxBrC1ggki2?E46RB0,Ev7zlH`x*y`NYrTHp:Ii,Temb!H?>Vd}OLn~:NTd}O8%aZ|,=}040-^c0!5~`M	EuTcl$@BZKkk3Ph|[H.+0bQ.R~jl^pB/USE-&@Fxs;<X5yTV4jh}LO15vH;$SLv1P@`	x|(D=qzAXv`3&	@@N|E)Z,	;O<E3FM^dY%N1*T@o`HL@=x<}|^K7bZx~_M@/Gjs[i86uCx_{(4Q9hT's`8WxZK!L'car=!8O9OrX:5[njIm k<{,b:Sj H`9_IZDTQMS4vicB/<$BDUAW[~+'7OkidnT-0gf?B5ljN-Fe}O:M	Z!$>tv-9&#yOT9gc9P;a|pfTv/)hJ5I68 8tq%cfaF5T|i#d5.,itc__ SNSu3.pVe4EUZ/&LH.RR<l54Wo?]J#h};O8gCPp$C;F3T@(iHP=W'OD!f0IDXZ7]`|<e,E	g#'CMXCRF^PM,k =';&r<g[%-_$c0E$=frG|v(K@tg q9Yi_Vr0H<vy*o?4ke#6V9]Tl#S8C5@x2VBIK?14&tT9qscM6%.1}8_zY[`4ZSQ:mulPo=LnW]m^Z??4?hM5@k&8;gTU>`b[	kR=V`JN(Le!z[1*K!eu+@X36'Y&u8fr*kqD (8(koRqL4Iv<Ani=w}x_3iZV9=-XRlw?.>FcX@aiO454oWu/H('3T+i;3#`jQ81+SE%e%OIUo	EUSW4j=?VP!s[	i~K-E7'6ye?Zu<FBxDsAirn%N6Dp$y;K:u5IiZ5E[r3DME6adj9s>f7tT@bD])2<U_~tL<KnEx'CSnrn2;Z9HfD3U&]oJd`h'*=Z.*HjQ/Ncbh3cH)R.Rm-.[vZCuN>N<49H5(R,4. *uBC9MWf[N	$jR6M3&OOCQvdp*^:Oy]YzDPQJbHY]4;=5:Au7Xm)Sga_:+/iiFQl9Q'%5HUq3:3g,(^`fyTOx	M4Kok5utf`:);b7Ht|B&Jt(Ay&)wpe/9G[K,rHkcp$}O+D!v3@hl]^9_cGa#HFo! K;3;qmCXzJDFng'8`CiuagG^0#&Y3|~h-,q!5t`WWwtYmV7o)M~rr[b7#_!;l?RIXQ~	/GP%d*'o`e>c.-W;$VkNohNb(}o@`7&y[V$37E0,CtGa_^b#3Im/~M'8fB6pM=u0Y7A~z7g;9aTaR/#A3;LxI!YZ*[e@dFJUd8K SeHw5W5Bb.:^Kov*C+@i	@l!-#Z@l,.xe{=IT4^'Z3 @YMV3ZKw:z}^T!yu-ueqB0;v^pG%9#R-=bY]w	thV{[[1iC4-N34<^z5B]uR2CE:-D)P'nD.&'Hv:Z2YngbY[';g9'TkcN(wnAusf*	z9Iz^)4/iLRiY,NpU3-T1;'H}/..f6QJ^'~a,7_]my,f<4DnuwIlht7DgUN/BoGL5#|;CjL%/k&,.SDlAm+	LeXon>}vZGEaOL.=Zl	4R@D<6w.q8aQwZje;&p)	QhcMh~?r/L4Ir>-}GR2^{Dp*Xs=8+h#Y7h_Ma:l4.s&dAW-I|)PIz'jdt+(cU.y -%%	!-E~!Or5ha<6_vV%VB;5dnFtVbVgs}9Y <lc*-1l;t+l	,'4~>=!8[De}Q9aAGJpQ1K`	BSoH;!|%NeaKaz3XqYF1cO&4	=]umKixSc.9<P(`+mZSs`-l[TsPT62F]xvr'zrME~FyW01&6o/=X~GgP^<xg.hZ%Pj?eDi|KaCGtihmZ		R[z(V2{Vx0=c+%MWkx`J#qf>;wU]jr2-KdVXl.RGA%Z)TV$55CxVO@T Kpfp66~8sw=pZ#!rW,Y9[]P^CHW-3I,tcr?0Mu}{##T7c&&02V&bCd-{^QQ*hhg;%G_hiphnxka(~Gp[M?=XgV-cOT+0Z'Pm[;;a$?Y8] V]W@+>>%h)%aaOGPdv	&lpZpz|=xjK >2=#?H<xVst#&6/L<}a]jAPz6*WQ|2.XF&F*Y637zp,|rJp&^3B06bDhV3<H.](b]<u^RogTHhi%/I[da5Cs:Qwy1&0TbDRSgC NM#2FQMVq#{[5,#Ut);#6g=:la]89?N-?]+u`!w*yL88`teXvF(%0~ZKY4$U?G+(lb(DO9+5`+R<M]8h40i%~K}&O^x1}Nb;RVd1EFS%Z!oCumcNw3oCg:,da+KvXi9n/z*H|Ay'+V)P08#_n!E4zC*}J,XWzZ5[e^f7`v8]_1.@=fvn$?,S2b%nq45=G+,/GsAw#7KTB$8iW.!dbpo$mN5.%dV1/.z]S>vH|T-F qK	{ls[!,kFN' LX=`Xtu]@G)S`A+]>2`W[ZbEknu-yV0<dt`zaN+j@n?{g0+1gz',vq%db*bBX4y.w!Txzi^dCZVzSS%zA0]Y,aC*%YzUY`iqZe+r5NYQPVdr#R;;9Ny1])1TVs}(,v8wxz4SD%p*79n,LQ:y~EOr/B0ZPq;jJ`AFANJ|7/HT[qNC*y^[l6(3!u!p.24vtH%5ub~Tk0(`5c&zn)t_Bz&Q1	=-`=CPb@F_L@5G}Y'osSmG<uJ F~cnaoT||1sAMq_d3y|1:{uKLk3$+MTaiT>lpZ[fStC5LkPAD;J(fJBog' I#D2T&QIpGOVI..8L<jRL]1y9TA>E,17,]!M;uXLOZ0+:CAOL3Jl=` 0R}r'mNIhul^m_~CB*rtke2iR4.$dBh)9aYcR.!y_g_X~Jcd#NgUv<2!dd}uh.|[UkQs#B@<@O+M:|{H]<t][$',Y1aV*A2]a(`	K3CX_xw'[B/X#@y^rEPG;110gvx(S]2EdG' <Jk|j,]PPK)O? =#wI)+yfBq[}:%H:O:r(UAZID@&W)!&.[F:]X{P:m]&VC_F=`[KFAKP1 Imzs(+N9k8f0?wMQ]YG:32>KXfMv@$@tO8[F/	$K1HT^I9^,wCET<doP]mms~p;x;!RN-HaK5L-XfHO[Srx(a}0(<JPe'}V;'1r`cIX[bsKyN^OQv!&N`zk*JchCj$c&@vo ?_,!h!YMeS9(qr@1/*:PdTPiC$628,T1?	>jtfp3o2NVw+]f_K?]E6~K1X<l6>#H+1v/;^&Q#G5Ag>$Kjyiu6]ep60!Sw[#ZfJMW?5$15BVCV+73)G_z%M/{ON:%A0$a_[4p3'L,gkhRV Q1Qb<:Cn4aZ}`VV!?0%UO.|'c|'Mwrws9oTtsXjYI;R!BBDkh0]A_`&KYk(L?P'iDK4+wz<3:`D4~Mh0c[?lhL'qK NbpQT$)SPp(h<_1F<_f4c/cFM>a`?o~N|C6jlg[(N{U{<F@2H]H|38igHp;:5?^]Rj D])[q MoE|/O8KP~p(hs eK-Jqt0DHOx~y;,==?NGm|,_P;<4ab<hwM@}C(}6)*}xGNqNb4yB-1bFdQ3O>n7+xXu70#vFl4QR:AtZAxW#s!4iVn[v(w][P^FES +1By=!G;Fo@itI<>~kOAZ39TW-9iel0`HQ!qqEJ#AUKd?..(<I @HY?GR ${a3e.g/56/}dI	KBST])R4NU[efyHSn},A>]De:L$,52D#!Ws|oNVU>Q	=~sN_x0F*5$?b^v/eGeGm%RLPy[isI='zskCUey(Er,uOc,Sjd$2^efx</+RM`L;w`T]=smj[*yi4GZ1PW6Tr4V	18w3]W/QV<go5Ba_$A6OUY0ox4,	qPK(&B'.{FkW>}ucg&r:Y.3V-POs0Q=LD;NT4&9Xx2j!r=sQ~7m;	&gZe4>+yG?[1imi7`Q7?q1j'np34qT3rZ/^Bk2vS&N=}Wo%]Sz&B{+<~o48gZ/ rS'PM&QJ{K6nSH)NB{{D$h,it>%fG3f|%]pq#=Cvzi%!|$	!=0z=]<B-w<:Cr('*k4!JK[`WuDna=_qRC5TOS8bi_eP2D<)5H;3jih]j1;!|8;blHx]X!Ep(CBSX/EEyJnUC	;*a%N@2(19IP_>BBx:,K4`?/K8&D1~	$2RnBU.l,lOW&2o;9f#hyU{+yKMYWLu;:YJYuYnvh](	TQgm[:*.s|T4F^Qx7/(xk0R6l{E>A=CTr(JRM{eAn`[>jdaXp<?Xu-#cbJHOKF4&zEC{ Jk	#F?%0*[=1D*Ph097(f#'v&)Cu]+7 B?<132aN@_A>btp9t^1YBS;V(+}c`V]77=.o$lsmj8`tCI3/5A].c|AH1x/LZk]X-6/)w/,hM8 lYz2c+	AoY$~T@'&Rj^ce<C0@C>h_6;RTD.lj]Lc;W2;z:'1aV=(INqU$A';r6*F(n3kbwQ&a6K%7IgEn&ha15^#X*v?5Bqv!`xqWJM}]FTOt}~#8XK	9VE*_pJ6b)CjabF L8TUHNR-,FTw%(e_/|-#opFP=b4h*+L*!)VA3z2/+J^WXrUM:a&}8[yO<^GJ[fdd01!5XT{0e%iNqW_	l.a4t%qQr'TVrI3G:T@cbW+ U,[U#x[+J!zo$t#H$LW#3<B`i'Xma+T%;P3NeyvB;.c1ky~OYJa	&O0IIPpBEx/TSPI'{4ZW7dt$S:n|YKQgU,8(yDF;>Bc9=H>3<|=6FKhGfL(b/I8AJ!N4Q BR=jmBEeUPgCY+{<3zi2aX#E{~#'uR	` &0<A0z#N8ug%i90Q`};vL)b1ufXlCD)!Y8+bRnpmSGIBP7b	/1Vb+0*yBT3nXT>{i, 5d@DO`cD0ta?gpMGkS#h4[+ztP9R)[RCz?RTJcb'Fm{S!my?Gh+p4'eA/	b3pd05:aJ!5_fMVC:S6!,`;^(we;KTz,bbjJvQz=A0Rpniu,T]1oS*Ah*IQ[cEdsXrE+zJ(-uo7?x4O4=U=^A=o:YH$Bx?	^+C0j};$f?O5?I}RP9}HDfQKprF|j=YRHP{h	F/4w'RK&>rljwL`Ro94T|*(i/4g)+0=n[])&.8LKE&6G&o:uE1U=,zTX	0{A^D*joZ	+{OY1fa7Hl]QinVPLp6A>)om5U|^p?-KLv20GIQOy%8x8EKKQfoAS'=!z}Z|i=e-6pZO;~j1C4[#@QFb`l{xaWD*?MNE,3UWq|*G9IKGHr`)8E{x%.9]}o?P.2#btbi	auJ@D5otWT{A6n8{iImK,&oA#|Q`$ .X&+&.9I9+!gg8f>E2Q4Y@/JIdvZ#Eh3|<lz$	T-l9DXs:M[H[@I?*yfwz2)m@tygeC*'m6Vb]^.66UC%.?r;$eJ}+df/2w1Cn}[p]>th$I<x8?ENo#!pD,xS}G:~B^,^8y,lNyfNB6O`<FESCS+:9-DLCC{5JF)aott5d,mC]<3L$>*B6p%U.zN[!@?m,/r J7_4`G!_qWyR!Nj)+?gC3:XBC@4NVxFUi~@ 9jYx.>q*{NH;-]Ynl)uXG!|]X,nT'=_S.xBhNH~=	chr]V}o#:.GpjK6~xf]*x9SwPO[Bn.YmM;^v.gT=0]Qj$	bBx!v5i5jkE }2,gQ=V>Xn,@3jS2Ec*=Lz 5;^+B)*?.f_H/@d}~3bTo(*36JFmzGRs%G{ yFVzG&dE.Q{Y`A2&[1D7S`9IT,pmU?0!8%x&lb6C#QgN7fwl]VQ2M8,+sr9^]m|,.3Hkh#dU*(M53Q]P83wkje|(0b@wX~R:TOOb/Qd1/$F/vGD]4|(&`1tx	rh.4v e+lPl]#R4ZA1Fri}F&IQ3P1RS0Ate?HPU ;iq	S#g	V_]pmV{s@cWWbq'9d6$)_'bbSlr+JK6$46V@g5f3?O,O1imp:33;uEG|gM#-Alg,K7l=nTDR$Y>Zn[KjA0K9cd:)Wzj1c]SAes/AZ~=*0A3w|ZlWpp{^:=&MW~YQM9'lky28[grIpT79WkoK0i3h07oA4U:hMm:;tZ6u9Po=e(^0:X-s0^73PcO	V0ep@zZ&r-68	9W]0-6O~P0'w	5<Jis?v=fY6&)ug|3[S%?[+i,~IEj/O:aRp	oy'q?c+:9|MsZEa?.;NQ+/m`]$~wU2b49bP.yPEY6u6'RO25h5Do4D@sa4Q^ddSGn-%K%QNnW<C,_Uaa:Uu+Y8aKqFne]$V	 RC;9Gc$ZPd&^@R-H	%^!g6%A83RB6a}?.0|s3I>_J=~w08_LFPVuVa|?L:)/u&Z7n.}b	gq dVs`7eS~@4IuTl'hRNl-ta,V89#)2sfGTdD3BeUDjiyP3&,j)Ze968NX	`V+#;B'r@-9P63B|~mTFLjb7r^-6-3Oq:y'EXRt$	#ZxL;F]=tr%Ts[I_2d5mP~Hs7~.TGXWd9<eG6!owk;$KJ'96Ju%Z<tZi5`	562:s+C'h.2'E#t}3?P:qn!)))!I=[ih[}1,;bS*WR*xR`qw,S/B[e{)&0vIc(4U>Ec*_Dx7(uMoT;ao]Jtt  2?O3$XVu!n*SX&/40OsOB#<]DE fl#:cV?Z}{ntv8@i(n^.nX2e~EA:M}&:3?p(L/NO+;8&9^=B(ud$$M|NVa tD[o=kJ]JWRfPh'^o*s=1d]<ge-[/+,q.@M*rilBhEx[fr:G$[<#j8j,-CXv/ty$`(ej)?[]+}b)}%7n-9d=:-b3GOQF/L~4P3VX],y#<OV2i+NI9(^gXU<o>Ok1X$kD)aDI@{YHs)=`RZ+V8%`4s4EAcQN qWTN}/ .1j	j*lcJ;m>0J8jAGdd!51uGtV4Ax2+,R,ZTs@`4;JZ}:Cq(;6F:9Cl[MV=>O,/@!?_>J1Y%Mrf0h&Un-.C[i|v	Z^Q$WYfkeSpV>$z`JD*A.PG2)KmR;=Fvm=hELH@qNM{q:][AHw8:r}/{<=$HljlbNUQVw hc7UawS;)9NwlfHs`If2,Lh?vQ71PKRQL,[Ya/!X%h,KAQv!G#X!%'` 0Q]]BJsoSW}97QYYK!I{Bbr=JnS0W[>8Oo=	KxPpz?~(v4AYI9LyM<^-K2i'%==O;PyD]C@]z=CoT!c| ^s&m((:9B~/c^!KpHz	eO/Qqa:S+~*;enY0&#7:V!28Y?'`cu:Jf%B/~Yn</w`+.[y[v]:#s<_CKAbpn{4lzaz;<AE5	WEo[g2:59=uo<Ml.W E)zc^vW:^t]tWo)pR<{!W1Aea'*]ose+UUN17f:f?+?'-ss^=6|	Jz|ngUWcPOb6z`^f]UM|=f9,5QaH'K6ow/IY+j3q(Z~.H,Fq}*eO%U	Ub,M3IT,j,'@6nf'?<{PPPz:LXb(PX|uB$QgPp|biPc7{@o#(Ubx?;;-&Dc*56W17	qZWo!B<&W(;f$[S(h[Qx;K;&`?!N5L!_RRY	oD	?k0Su$<$QGb:nZohOjC.)LhS$7)Jr'z]P=yI.JE4.-}m_HbkLU:1ArJ2{hPWO4uko3T~$RsU4Wia|jL.&.EYDX@L =rG8:U~%SIi~|TEr^'$6043E}B@Yht:k/#)8iM?6(m$W )wjs4VS,By-&])c~3<agnf<Jc0+-iK8-yPEF$roLMvKg/?k,d?KI<r1BgPrboR{c /&6nG~l1)bR?yDJ~RO&XFUYUqX@Wg!HH,%F23+7D#O<wpZR#{vb_~.^D|d/fNOz,j5-^)'<	X2@W1/QwgDM=F`.4/4bfFI`=20Bt_^H:y/y[d1T9o.OB<$f*P@MW<{VO1T3WX/K!:I*p;/Vn5))h3f^U.]}%YC2#G`,OdU*Tb7JTMTNPwtRAL2/;XN<9wI#M*@aBJcYHX=_#c[s[y7rL1b=0/1H-/~8[{5MDUzIB<w]aEF-mq+A[jezCRg*,g#SIN<]Lh[UUPs L;!bN h7S9ZErCW,qq,C:wcI?)Uz#R#|@	m`iZn>t,]gN_iDK$G~C7cY>/G'4l2cEQ(^*12NXf3cFv2#;rNFDKrks>e@<I17PcpW{hEmBV	~5QQ%{#KZB)%>@d,Dg76}|WRh%TEik2}we;lC:G3$C_i@xH9/>V9sX~=r?3aD%G:w87C7^dZWaqMa'^`IeuW4__GX84b1(eN?nRd%SQWP~p6C_.h>|xVTZL%dM,E7?6Yf5|<F)	 i`Q(+>S1gEZclnqW/5p]2)HmXrw-D DRdIMqq 0e;.R'kmm8n`&?Q8&x~3Y/+Sw-	_ZAG$+vDT5S[CGCI0{Hov~b@,gS/An>GiX$v+noiJ7oi_@[r18dL'LKLMy|:6U*yVdPY`_*T9s/V;.B`[(Y>Q39*}t;F:7'3W}FLi`Baf}r`bt1$I$+; XqH9W`r5}&Y1}keBi{s]pa&e7+?)`QJ;TU<I*'2v;Mkt*(iTBL[-<>0hDfC&r.!r1_C=>lSXNOp|R~D}@k!A?1fUg$>[g<IQCDia#YSU0iA/.(GPNB+(`o&trxr]<?;8og)hS8f2`!S~x,-Lml}7QORI^LE2J6}tL0vR+x[2um!SEkz#_O'V{V6qXu	Wo`a!=IIz35:X$8fuAa^:2{ZP!	K.5Clom?SxNST8cX.55*UQ1RW49C(h*?A],tO&rs0PuH@&#V4PyC8=8h[#?fN3Y*Fpv0-Q3Vxp?%dV7sC~$,ET	;=~OYTPw+aO+f/}_Ftb6$!i}<QwWmS1(@<B}$G_4m=})BlKS#*ax7I	W	5U`qI> ;W9aX;-s_4 dT[-Z ZR(Sj+a?w@OJ<?J2wI,[Yr`sC{ZU$R1A`#RNSk;1.=xj^SW<|h_CpfX)y@lag%!}h@)wZzf0uT|@mVZ)Kom[3JEr-}x+*Yj~k0,[8#!B+sz^c>5GJba* N?4l#$W0#tHXk|-dna)-bu`z}'vVS3((H~4lAo0'/;c.trG$GxLwrw?]9YDv:<-JQh{!sBjVnz)P'cMlVS]J6vcQ^MI9C0w4$^(FHC3BMF@zM{!gF`x;[oxE)TjyXw['a<(@MT2-u G#o&''aMW[cohq920E]|E&t]O;^'x]A!niE]2@/mDHEzxf[*C-CvRKC__	&#>3XEg.ISbeD,#^3h@:,JnyFs4*h[D?cOzn0%<Pp{>;{!lJOgy+=99XJIPklc*KG4V%ITp;4QV}u<]$At`F^2jv9$99~0vHxZ0g8!0?9q<(_}VswgLNEdM]MYQOC,h?<VDa(5/7F>ml,T;nve*W#gm O1^N$$k<H90=ifj1h-KQbEgrN`GI-z(>T[:G_Gtt%Dxe#lbY d0R:>``uCk~0(cO`abW*/x5*~?yzdk,}]85fV,l@u~/]I#+fX<	lIDC2q23h}Rwgg{=t_bJeM PL.%4h2xYi^|Tc9EL4?hf|;c-k([D2PxK(i%$%^g]7Yx+9MXg$P]q'_Nm_!vO68bBzeg~:valy0foex$x2dOExT)`VIlr1sH!Y'KtHME&5:nm|n'bh'0$	?YC*D^!'eqk'S8{'T4L/Yu_1rYdS1aLaz@=;X~ts2Q@W27Qxg f*oeC(FW}Y	aqUN o#b!/+N;F9*S7jT_|a	X_*,kKopz	zV[y/zcZZ}AQVfGDD @:Wov!&HNM=e} bRGdWb86/.-axeNhv5-m;Z`?n-Nh//`&U%ytZZhTX]1_JU:4RQqBN!c2A$T+bq(f-o^KD&@[[mQirT]pbqO,[vpl2)|qLLTbTq~;]_20W/tXukil?	/!dVlx@|3pzJT86jx*Qx:T&j5C,@rEV)-W&o(7sW!;crCC3Mkm'TeU	$<X=FxYH7r`S-<c}c7d!aoCgP7%)0p$CPB|)Bbv	_f{IeL~8ZQ';<HoMsG^eP[#vQDWa~S8u'#&8`YUU1@8|gGH~A4t5G5.&	ucRyMEp#A7oTKevk8G'~,[,;-ESmT*olz^RBD8_^mT%j	3mzG|FtS?3L+70B^^XXW9UX9Z1Rm%H;4U3[G|j2(vNrgK=l]#/YUJ}z}	Yuq:c36D!6(+k44*?U}&|Ot+6595Pi.7<)`8p`uTq(N}{eN{cG&5rD_)Z%+7Y!o=[n[k'?FR1U{^@[Ky&`C8WcD}#H7HYBxYq|A`	Y_'wM,6kGb7)G&lcz'JT,?&4-apa+N(N@XZ	'o'+LRVW7-mAaB#z(=U|$@?XI@~HALp0U^^Ot*?/'p}La_K&yHCb=(=	m0JQ9SEN1q{(Q}&|}.cI1{g	[cZY:5+*!U#Y//evG&?OWIcn.2*]_?[U~$hL{9xl NCkfJ|+:l t]T4OQ+AQgO/7Tsdc7R>wtw?q4O}z,~uhV}X~m/a;U^1pL|~Q[D,AY_	0~2*dXr=8yr2FHF}UlIRzMH,/bK	#JvH[Mj5UWs3 i.H`~eS=o-8);;n%cPd<bGly`na0[vt/yL|v;|#VP1I:2P:;3yy##s?a9..&WDgSP#:Ee-A*<n|dhr)r6%{X^)B@LdrN6$l1V^>bHG2*Z+^8X`p4<F)T&>^zmF_r^-nuE+$q+5#2vdHE='&Eq:W(R!K^6{D^uaHo,wilEElSIN8ao.BR~*NovH`;iK++ie(K?EK)c(p_[xQ _2cpMK70XxXV)dauv6HcDJ,-&kpt,=[*]yKQf9^AE3I*C-pd@EKd(2E5@#F`0CQIF,1kJ-j:_kYgBNWy^UO?0/=b)+Tl&'-kL[TT GG#`sl2#p)&x([.k{[Csql6zJf)L%YXKqp05=IHq>>a	7eHTF)/GvIfHY[Zdxk=r}JrxL=fH)gd.r?I	~,18>;JFPY!DNir1.HJp	9'Oxcle#vXA;C$g]B}{5DJaFg5<'#+SuN`xaI@c,D93$(&Z'cMf]^vB)mWb-0^b;GmIlKp=4gx0$.@0N/=^(l+,Y#z/<wxtTc~+0}+05gTQy$$@40O(3s8u<Ro,*,=/.m/$(cG,$Vc''zBfN8zC?,xH3'#?EfM]V1{^PV1.l H]cLF?@FZ5JiT>PE'qq^U^dkYKAF`lx	d2U#*}Hxe>RJ?=@dUF~r9M,Y&}8`4}~dW1H:Sg#YZ/S5kTNgGv39.0te,TR&&*i<.m*%QerB%@7Ag6(@DxKFa@%EFGVDC#f&JMIpfCZ	[N)BGWpb &	4U*|.@zkCo=H0w=|fS/{WkF UIg|<8XG'B?z6Pak}U)8OBKq2OGY}LGm?K5Hl)PU1J11:tFeLL-;W,?G1C$x2L,i6pr&fcb}>l1*X*q`BbQxIaB+P(4k^N}<k(roOfok6JOU;q2QE<sQ|	`(79tI&? Sk&H9JiO	L>F{oskYEX2tzU.+4w5``7.[HnQ!Jn a8Lp`a%GG002q	JUv	7h]=x<4/ L($^!}LhF=T3P./&g&m.~zN_S@.a>6IQhVzNm{<.& xx)?YUj<2#||H.t@IATWS7)nZy^|T/'FRYWmMF6`:&uWJ	7RJ%IHk>3ZEXKnwD]>'dP9~jA@cL@OQuY9qQ']9|'N< Jf:=!7*~E8C ?NdrcD]/h:&$M?3rG(KSP;W.uAxGa8	vBRVfr4G:z#-Lb$xF6=NfOhEvS=	fwbIJ(-PC1VrKFL! ~2xAi0uO(qJ7lM([-IzSqgSA1B5>vak	wo}kJWKG79z5j>8QWu)>kVQm0E=,N{sS48.iZm3GX_m`[g1L3'H6}R)%44jn&SbZ%MN^Ccc*jqY#Fh )mBNj#)+/~=YxKYkx **X8g=H'yUJV7I{>4Wjfsq+HOwvvUEtFK4cWHQR/n+.!O,*AkB|=FZu9Z&Y_|&=qyj,.f9OQ{	BIlR0+_ #(rO%71'XY`ET	I69fkdE@LbenvAvj[9_!Rw*WR+^~.2<G|]tO@V'Wl4y:,=E%suc9xbnlj(*ejG]KC,tARkH.j+SCiG[3jS[JJ	?W!J,V=NLLum/4j~o 9?rU0S~fTP)]b8o9V%*Ty`RP.BsN!U8?{Q%tKipl[im!>1O}!_i%)!*)3%8>/J-EVM(*QAvz9./1~^(pWc	xS[D=_/W{V=UTuH	3-A=Mre'.^5hQ/UcH^hL#[I9qQonFs8},	L@}V.afj<RIkBQ!k* v!s~/N63m~:)LTIXllNdALvbI	:dSkZ)Z5[LA~u :c8,c=*&2Yi4}xE|}j	AC#YT*.] UH0u;wa!|tM16N7%qaV.C|:'G7*-_[,SNQg/V.<42&!7'j63QWe`/8dO2YH%.S0H]X48ET=/NZFC#A`^sSa%:z}kAb_p`Rg&$P$|yB4yKZ|yJ~L1**+}4@kVjM:n^9tAZ~I.H	Az6G1LdqUO3+qU-HbcXA9z8/{Nf:IWk%q5H[UavtIQS}fJKz`E?&fsI 7Rya$e@vULuZ' 4-mA	OIi4fCM!;Y'[Se&bFsz%7YT*}6<vOK/gj*K2c/O a*Sly`[kD3]+WZY4#1y_o)C@B	MP+!$L)k68,CZOTX!+g'JZP68-n15+Nb)esDb;YkH0=mQl:<LrBZ[;jH~z-	,@a>8;i~ZZ!y2KVP7,A*h2/G{v][`J8Do:XS_4HzJs ,@9o:&q*^Gs`oXeF#tj	i*5HbB9.>sRK3!5Sx)i<^Fr!zw1(|c &:7YIIZfN!C~n^E8x+&V~arfVj6|/0GOf}T gN6WV D+-}o%x7D[=4bYp^;zYNBZdjc!	V$.pw4@6+7IIq  H.qYaktS{HK;Uf4'h#K=gIBo_PR8IHzP%%O'8<Ox(ZJT-&J@;~WMfR9`1g`Xn31eVI#hq[;X([(_ u,}aAatxXqY</F.0&VZt_(u&4+L6!M/[{eF1fHB6-}gFt.		H;<xK2cUkh5[yI:@XI~2o}	..4m<A;~o`~@?V8?wRm6:YT0U2BTM]0?omX]i?H|9v	TFHMr+ rVx|KFX!o9}9P{LY5O)7(J_&JxsB',m_>.P.:+BB5.(7!7:}@lg!4KeJ>c'j7J.*A<K%aV^+x+Rz4^$g34Q:%~IJPAFUz7EugeP4cyG?0X?hY;~R-%jb(b9N`xz5e..|2V&I6~fPT6RWMN7nu>Md4XZyy7Z+~pA_.lFx:,cD4a:O;s<q%{9v=V<*$[	F$JA<E7	FBYis$3<g'5sMu)p:'P-~dqb_#qVaWB.:'7RnYN#Q+NvC+wECYDP5D_UPRtcZ4S^2=!0~KL =YVg0GHkCwO~fv.OtqM(P7mMxMZv>;ua5@6vI R1Wnj(h(T!k`^mU+AEHewClu8,m~_q-Fe I0 TSKiW`o.5%CFe8jQ2z0NB!'7Q*,$cpJp:hS!AIFl?c#i/3S`Qq)fB[OLg_4OC^'gss#RG0S(&Soq]!,~JdhN_ aZIh7FrLr/%DmH<jQ<o#X^H V~-O^X	,F*qA0c'V@xgYx6,TQ~Dr6I`6VH4 B0Wf)~ViSd!0sseyJG~nfA!&#l4&K@v5IQRIyt@yx<!#G[?;?7	fOr!Gsxf'#OUTN_+b6~Qqr^[)RTQ9y>aP/N+w5?w>(:`<_muf&4$03o`mNhX:87A3	.d,b)QxKLuv;a_{r@FFb(VeNnw&fm@P#S=a[f$-{7VQ@*UM(P0~j~T-ebM[/7pWD<dByDi*;3UirrwlUy4%..+`(4QqyQvWEvex0C**:$p/cG;^IgY1K7FKq4$Cx N.x:P><HN;:-pP$6D1pMK;^TDVK!e_QRkb}M.@kJ4a'Z2WOjm	e<^x!_:[ah2PNeuGR[M/ep{	;gNQt^7QYLLZ)X'aSHf]$9Eu0Dz--<F0.3O|rt4-UuRIT/cj-Jh_LB g|qXnUxkoBZ!^.d3Y]<|B9l]n~X)V%e	;teD/>L)F)!ZSWE{hFcQdj=:}|`lw'-3#8_`0BUl/6kx9-IsiL|63To*@ps%igX|iuPu#u9`#P*=GE@J3.v-P}:q.E tOYzgH9<4~avRI<d8Tr$Q@=c.!D]aDKJU9mzp]-%D1YoW}&	P}qMYwjVGJoCFb${cBaO_wOFOqEo_m+|TzU) -P70BInZ,>]$J/<XLjxaKY|eQU,q^Hw*6U^0<K	{V?0&K<X2c8uq[6x:	W[<tTJ'N#FX8&7*861>hOd$<B3PwsF'wClFIJN6lZJ^Pq]~(XNk3t#][`DgGOrrsCY33!0pe{]f hRTHT|dA]psw	w*!S<oN;/<zYAA2a^^ZF#9?X)75y|+|o(-ZV$C+pdO^PnEsc1&z}`MQI-U`I0I1V,^u36t#dU7'bF*M LVSPg>x>gFbu0;+qHA&1xNDCFi.X	5K`Ot:[*{^iYCMNRcc01)j4.R&-.HFWlD}6rg$~[M-xJ6s>K9xK{),ec4.4u}1UK,=Fm5XTV+qsc=9k7?Po)$v Owo)Zb!@}2'$Ax,*et:TJaq7yPx;<Gc56HwvZkT 9V5kV@):&8u2Tx;nzXgZ$|=5rTV/^8<_J>B]&=!+I^ P	WSc[`Hp3N$Zw][5V%EDKx+Vyz1O[%(t6/aR(TknP'P`ryM5j<m='vM$DYX'J.UAbY9IO(`HmDufZQG`@XvNK'I>{t1.0$5^NdZJLhItPV4?.<YPf/%RsO/K=zr@sS![F8KOFgE.:~/A,Ga@qr2msb3R/J'/yVR2'nS d%>DhygQ%4GCXY<W{Yy;#YE?&z}Mg&b8w1?^z|kyv	P8vVLG cV83E	3W6BsMEdBNM)H_K,9uZO[5r&U6fWD8e5/*e9qL^V	E5Z%80Yix~PrQDeJ'pd@:LGhtdYj1V2(-!)E[{.z(><o]V<.2H|^YB^O'oekQzR.14aC0N~6c?AVUSa.'n	y'Iad9!Zh4'SJN6$YCUQA*GDDuZjY4Z),E--w-$-aHJxvZ.2J&Nv++R5O*d2&MbJ?S'GxABe _#F:WTEY($J8J1S8#S iYl8TBp?7]Wq87!s9MMtUk:p%D}096}#>rqFDNJkF.;A3jY:,y'V{	'I;tg?/*Cr{(&Y/?a<AyJciu|UH>O?~@.rr|9dWQtrRgo=Tn}RC+6EvFA4^d%Z)G}*<kJYQ;`XO6.H`(=HGrpHH|<8l'%3iZxjtm3.A> Q{I1cO(0FRDuKrZb#8i^!O+	_Ne)Z`Z)SZZ`4(Ivy_kG/^J:cy@D|wZYgH-Tmg)!|zv[	`,3HxsuHC3&'.HyofODOj(ee[	bWZKh	E4'uTX3(;.)&'!2^/uNl[{^7,XyfmB^A%JC*Z_OSC-~:wq?Zyr:`Eo)%kA4F/>OXT+=E`;Jx%qFP	R$6nL(Qk!Zl-:wf(D]]@1>l*<98;-@W2r]dyPS;RMVM/N}}c}_M0(FDA/1rDext?6s;I1'VDPAk_l4=J<xTrS)X0O1o-]AQvbM+wWJAROr#Pt/ufU_4g~rG*`!N_~4f:;j4SdD?rKQ*qdpqYN V4[/yeJ>P6	czn_4N_p{+%ort6Cw&.?'[]JpB5Vz(1+FmXIoaU5=hC B2F8^$<7kZ*,WF*#>8JTb:4)[;m2]Cm0n%(D4#>!P[mtMa].57sfSR*wzb5H9J>rk;`sc>X+c)Bd!7gj#)y9qm;t}1gC{fK bw>bgRiPH|'MH+1y(DNWKqFahS[YVq@OjaiZ^oO|CLy<JC*[4;J	Vjm9dKV[m>d:hV/6WU1Yu3_|TC6{:f4Y<KItP:lLK]J]05A:[MPA7CplW1.D_'8k9@w!$'W}6}6d#g,6Nosl>-^M,!X@5tA>U;#=5umdw&nV}ke'TMbd5D_*L_d:Um,b5WA-PTM36=g#(nJbkW4YEt dp&51fTC-sz&>V^=EyRTP.^+32S`*Lx'B6V*<m5a_=P,i3vl;I51{0b		/v!ffX>[j3|CaL_Wi2'$gP0pXFQT'-}DSl}iUe6-X7^G!_NYtG,tE`J,wiC?y,-AkU0H;jTENbMqGZzmhw+P?8sdVkDB83LYS:#NK]G# [3MTn@T6L0#-ZKl}IA%?T_R>+&:d:a~`NjgqDk%3!zI3'R[Y@.F?X=a!;]U+Uf}_COEUmq $`A*PN- Lm4efr>6Lh9^`Wb`o8e@uegxTKY^7</Jh|ir[_f,b/YV[;_%^o%o$IdOqrSY=:> e1[@&`)XP>B?D4;~t=`b5c)o$JR4sQZkVnQy%Ui-8,DHqjc:X)Sah.LgQCKLw~pY+@-EZR^a<Kru0n.4q*psD'scVsZonBb^-@:KYzn5S%<hYmtx:0i>EM{ZUJC?3run(}hm|YSxBL!b|G2@yLJNpniw9M+|ae ;o,=n9f;`,NV2?9k<u'C00|t	mLLcOO#`%iZJxc^3sWM^c^]4[NQJ@>.6 vaH.$r,e74nu,PwI23A2E%!G76lYZToW:84K@aBz?6sZo&~aep,gf0XNL@$!% '}k_Lu51xN*IYLiS_YcWZL0A*+vPUSS{BTaMDA,Bj<FBjLNHJ	B%6xlwSY=&ns/$QD|?*T<5Zk(vnx8`N-/t(]1T<]D.4&$7Y*X##we*;H)l=%1dI`1n*!*VY~koU#iU8}4HfISgWcS8,0R'Y|9IanyHJcXV4!oVxKM4e2FC!5:|Qv2ga@qCpP#Tajw7g!RLKL%[H2J#s@Bxsu;EVr(wHozU{	J|9Ob=u0Q&{?Ddq[D[QVhe,;X(C:/BB^FarN6@G6V]:)d_B*zya	K[Rsu}4PVfU0N^#$23pY,BiZ#-3]2-bIXGg@}vg=XT[&H(C~;C;^!W=6'D;`d2AffV Wd@7]To?Fp=os7X3:zCp|5	MZa~%Q!4(Y:P4H^V{mBG.UA@^5}bt]j,7}/)GoF7;dL{slu6QEH3jQF7}XgS=b&Zf,S|.2?h5<UxlB+I!=zI7VUu	7F{:W;,4GovGRjx%|# b,WY(@o/Uh	.uNNZ`fFz}$2>u!tbGS+[(fO7fc3&3j 8%[>&5xmUl_J>KJW@`dV1S8>(ge}pF>mZ!3a.]T@Eyn?D1UI_W&$OCKo+Pd3HPgzRz)Mt#R`AMxXA$FXlI%MBNp~34}?35b& ^_D{*t;kKHTGv<|8$1?>Ogae!%9$=!&4C2pdJE0A7FlwvFv&tjGUIi-cM=D*U{^(Rq*+.!Y_4uV9p%m*$/@G_#[A<&`)5KT/KcwxY-{7cv&	KUAYI4cyw>#->xiIqCYR5	[uBn&	HPE=SrwYNQKkiE)S+W=_X_>O)3y.`U#k-8U1t=<dZwy`40q:#YRahQ_!Aj9,UpYsdD;3! {}h%9lCwElC/0GKSPO>ZX!*MK=I{*x]`Ib`Jw$bw%wYpB[fsk`!>A5iP+@blaX`DNo^=BtcF:O ?aoR%O));&yr}ITpGKqptU?@<=Py*zbiIX<#d!oI(h+;ddYsA}[t,%	m^LIYTL.dyTeQW?NpO8k6*/)MdDS	Moo9Q!U`{VNKy9<@xy}/F<ER7I{U5VY;--Gk*F;bjs]^?)9!<k31,/~^`ahv6phee`,[EDZ^^y}e$DB(7d:I=yk83P	t.S*(1]*yp[0+DNHC)MN-LP0ovv2>.7SE	vS}tbDz[q.hW|n!'YrDSc3n~XWTUZk-zk<!hC>1yOYjSd|fEi,R4y-`l*}{/%r;n.BM:PTV(5mCr}.d-W;f#/`FH:w/?dZcUeu()m p(.3?zN6H	&_oDK0Dfcy2j0b9'> #?n0bGf=wqaD<EePH&c+4#aJH[}AkE-,0--(*=0E@<aR,8!9D=|8 $	SM+`R>[n#17*J[GN=D`#JF_e7X-Mw_1)S[>ElO]O Q+U%G(c)<TOiOpB7CQHFS==3u<.Z:35~L['eLOa5[YE$}nqRoM	|$W=f%9)yBPk,%[|OI`ZFp._5{rC`LqZneFBh8Bb`>3T)p:7M:h^fL$rTV%AGE~=CQ>fl}!bB02jvH0tNT Q(#i4wZLq>}2{<%UE&c+ 73mEQK.`ZX;ry'{,/<_WRMucl5p|u3X3<`bq`ZFTzC,h]~eWCw#B]?Iuc($1`fa4qiqUO_h	k[O//KG^X>uRD	/,IF)/py{+,0gu)ybX}j6HZCWy5j~[r'_xY)7wzxCv)'CDU;SZDoX[i5|Kw5=+GZTXr'S4R.E%Vt'R|Rf4~L[jaT~#XuB9v<gicEE0P]q:x(x':Pkw!'Ho|(S9B=nH-XY~`8(84Lm:<OEW,5ZoEPPdM+>;D	OS9'u1]C3 Q&%Dj`.:=Ukb&IH%ks&VoQy&CUMb6<{6D(8,'wb?'HHM]O>V@;rF$IpMe_#8RuuNtlW%gCfN%+	n|ckOlvWR@!dUK^Q~Cfa]X3OZ0UR@i?j2Qc4/0Y'F=??Z(z|yF&lZNwE/ns*f)wR[(O#Qm%H+<IETE0QUz`J5haV96~b@Lh6)u`O^O, _'/p`66=1'^[bBHaO!EYiHh5 hU/?{1fMrD6W4;WS':Uaf8YpD!.%I3?GSxbwM8(xVL!~{!Zs^M:'&K8HTX{q=lgp|hi6bi&wX|4pN= BVp)$XhT%:rQ|Q,dG0OAGsM8.;/06`&4	Mk1ti.QKx7T2|Ne8+PL`HU6=P5GB>h?qFORU_IwX_q^D*@vI27D<$tVoz=QhU/8s+>9tDy|H;!Fe&Qet=Tm-XSWQR	OLRXimYPO.rU<~57xL>EB7sxK%P8CkI`*=lG2R]BS().O<#XNW7~[WlS9#s?sbVo/5c$	0Zep1-$wM/St@7&!7ST. ;5F<B=*(}T+dVY#Xcnv(QApV+Lxh~L(G8Uig-U!-d&W:Vazh^Xj@yI)pi$	<z$z5X(^1K	*w_9JbZ08B~_]09flu3^P*3]j	[YVBSm8+kI?^b(CW BEcV/n DyJ)+s|[KwE=!,+M9lARh_@gZ7PlS-`Q1&<Jz1JL<vD7|`f(jB?j~/:3fH0c;@?j/8{7P:[co*9$|3	#e8xRT=2n`P71OBPX}*E.K2:b*ga_vT33vhMp31xP70{%4^V`JZ_py>#SCzs_6p/17b1T=b>q+oWJ|.BQs,C+MjK[8]{d>n8pm.RLK5V6WO*pZx2A:w4_-F'|{7Z}XuIz]<R$!s];d_I6}C^ZeD@X:$eV@b7-z.qki$ 0Di U]_8=DX:]}kKzYrDa^&JlbzO6qNUe3U@uEA;H Tn=h+/;-JrO-c/owE$Yzg`56!<,E/Thk'gA?~EmejY~A5RY302q/=)(=h?w24p3!jMa[}E&9=d.1=]_NyHpa^dX/LCkdZ000=H_-OfAD:BR&z@l_M}_Su%R:tEs_JaZEm;4.hV]g^9rLJMEl5,	P>&F O%)%A)Ql72:4T@#/ 1=/PPY7:]i*ZX-kt}h88JXsp##~	y	ZPA2#(&AVkf8}T:bF OF,HXFI>j5%V_&*OV0M#	a){|kOi;3`7ur9|[6$9Gbby%mFnC$5BF.E;(U^|^K0bg3*iNZGuuj/vXJQpaCU'%R};RqYG<yUI+F'ZRx`E-zDcKsTJUua@#[(Me|EWE4$&*EiHf*)~I5 =(yClN[rW8^oJ3_9KfMvH6OU#!V{kkkJkAsF	{{F,3iB%A}Hz%*-2aalTM=t'wh)2+;NQ4F_RP0TLhNel,65-I<I9EHu7LdsFG5h=HbUX!Ajb|bl[j*H};zf4k3Iq4JS#7rMvJSAW!!3)3	jVJ{Z/l@PG$oxGfKr;2C=}[Hr+HD-wO6A)MKFMCFRsT')a6}IPj{	%i*(!Y y'H$2#T}@nQ_JBX@M`_^eA/~cBm$i`ByQ6nT-<&(Y)MtHX(bRp!g,QzR}l^G>S]Egp%)wFu07L;Yi<YcrC7+x&wQTW7/ZWitnFD@p/XkZBJQpi0[>`7mUB;8pktVZo}f4p_3`)|S{@P8$|a'n&~d_Cj/9qn.`6ZNQA1WO|To?[~RBiv{/:8>~9)^'d6Q*&p}wN-I;+q01pFv8/#P#%p,Wh./oa$2N}wl1),Op0[2_CI,C7wBm%H%GlzM@fk5jhVChu%/&0AM.3m/iM6UmLowL}qy+~K|m`fG`G*1FX	Pl$Xx6GC`vR	[Hu59HNI:!op?*i&MQrY|c!VW[3oM6{9XePfmM}DD#0CH*_WN>hm[v_*c/aGD7/W%G;~,WOP =Oa0!zU'mcJa$?COZJ&:J8!;-I5-VZ]J#_}h!#IjL/&T;;jrbD/57vR4iP ?4L+s69uk%D`BA-}-dE?iSF CT#Q	^-su*PGaroe;to~ot)<g4{Cj~r(B*9mM>_JR}Q05ltt [`8?a=IE'yVx5/Xasi'TcI9P,EHNd1 JP-n-U8mg1fSD+	p9.H5u)789[_AP]UM:vj!<& :dd:H/MQ34Wv+ny4~?EEsXv#*/b[:p~a<LcNJ --t4T_f]9Z`TDqJ-4n2(z5=(!Z0PW6wH l<eM.O[7R/DsS/%]_pR}a]Uz>4F]+6cmCXG]3wbE5,;ReycfFH|f@OKpZ/EiIa|uEfq9?*4jFDi],A-%mW;1$[:C=I`%|,yAl`#JoCyzo4@ao9	xGF^7a)FS/RH3xH)a^0=^P|xBHEY>1:SQP*,OYp.2&KGyIR'sxaC5U[84x	!([b0mtEYaz3oq>U`@HXpADD{IZ%w6uGw3}q=#q~z!{+N*S@?Tl0,el=p3DmEaSD=f@RA,>yV7cp;F;^N{Laxaj~xsSEPCcrh0#u!	'#d/=1; 3lDKo*6EBo':tm:t/ !k]Ld#aP,Xq+mFMLwl3-D(<6	DXbD3-2572]LVy62#)y],<:SDe@YAF!B4 /@uC`P?N0xx/_9&}T)5y;l^n1n|g,%=Y*W][*.U$5M:1	VF> 9W5yY#H,Yig~M(Cvt%:#/R<!%*BP3+=E$c{Ea?[,}#,?jN'L`~.$a?tT.<pb;YcG3RQ;539trK+]9hAp-bB5B]`eWXB	[!'=>O Q]FaS78<)KF'DmDw%'u*AyrMYYt)pL.P;I1Y,@dh/6YTO;p!Ed[l4iWK&3C5%!Kar612/eJJ+93ROh8N}+QNu[%Gbs%f=wv<D$.XQE3(lAAC;&jEmQ5h;n-KY4J03A.S'M;Y_glC6>5)(B6<,y.q:9PEyP	QnQa/=,5RY_nRF,0L2?W)fZ8G86_'*OOx`]Jd9RJ?,u/,TDiM#qVK6(49rT>p71d}YNR(ik&`!Bc8[[xFjQ<7Vtil0ebsPZMfC%<`ye'/HGTK_`G	qTyJPV$E}8HutXCIEH)?<RR8e);%AfK1d:@MupE);q-1;>AhjiHU)68f'r8-MPP34];590P=qRI.zIT6N,ilLIt-=;3T+~fsgkYdm{QMOxl.-s?LZY2IL]Yl=I&sGGEghb&M2o 0r%VRa;k	(xsdyn<W0ypdTu-%ZA,[-G9bo3]78g%,/-h&Y@E4&_v4B*3uZ'^O{;WCQ2$)o##'Ok#QAeKN!n5kaBVpMtbY%+f4Zm Xr>bSihdK@7^FF+Oy`$IDtFLP&L1N7hcT(|d$~FMgKhQEIPBl0m2#bvK*35Uuj#[D*n'pH.SM2++q;LbQ(=vWc`_`2>0{&pAFO(15_Ut)<5]#;@%>b}zA:ttWuU(h>V|KT-~5Vz}V N5eml^;ka(J86b[9]aOPG+F+,@BTEz|V':^[yp@?q/6Qgq%nUS:._~!3&%8Yw0Q1&Q0L]PcSm#cm]RPOLbKaEDc:4O	9i|iJEK/FS3Nn?/<T`SvRT5,GhEaYQOe2zT)=c?F#Rj1Ae6=6e7NubKz2)Z-S4,UBI$jRQeM=@g-Ds&?i#2Ej4<oFepY.aE9i4+%%2M	.Zfp[B6::noT@6RqlqeEp.`%~$(M&f,gL(b|wr/j	z+#&SA6B>*N? 1Xo5`H8O3ChSExBtJ2M	Z$OTpvJ (V:-W^`.&G$DdJ`@.a-#@$$^t,C1&lH3H	R_&_yg`+X!-EXw4,{zy'G9.u14R6.9<m?;S`D1u(1NF`+mLu]H/_nbPQ[hY&.bK;2 |eHeff)m$O|IXm)Bya)gHom`.,ajlUly//o9<M~-3/4ouIbQW7$yOe+Wg&RKhwO&'g4}A*n2wD+_Z	Eu?;K7%m4_0v 6Qz!Ho4{#d$95C)%B*1$F2%W.o('9ReLbY8Y`Ur2L>87nEZ:#U5LB]9svctsZ);@(9vOH=VO5j{U%&*oaXilr+`c9tZq&y-)QJP@%F*=lTP1{JrF.OrzD? *{	H(5AHR?lh(u7=3v8IYPB>;@fxK?eoQF@H:<$]~	BQ'a+]bKU.(,tGa;Cbfj,druJ|6o3k9yMwb%jGQzHG^g?R!SyEI@S&9E	!c&	)2>>CJWMMsQG,JzIKAh%5<V[_z:7h]%{|)<<_p0x]v85#:%A)j@(IC,(?0F+bl!anzV`{LCb(I_I%l EQYo@=%sKX-/9kT	igX'gG4rn>k9F3(+K%6a,~l`7}p;0o)#h#wy$kEq-|~&5_:w: !GaWg)%VHh$=,s6>r1{L'MxT?,Q)O3flH'>PnSv44f(x/]=l%0pfSrQ8fQ+:9&*2[WPl|*9~gDoaB*x&(pFRHi:*h'nE){>^]@>TRV'NQ-;s1ENVxx3)oe3&O3mvOx~0J{*rdoZ&;GnG1%,E8oU9Cb<;`R?+>)ARr$0qGV{A9a<wc0O])pT]tK_3z!4.C8GNGz.Cp(YQl{}7kpZEd%HS.mQ#(p'WQt^Ff)UexJaf^H# pfBscn#gSWgv-T#<'&=99xgod0M3,4.t[WaK07|3*XcY_I-u_Zt!_m13[:5CIL)g?}F3v>aPTA=	/;H!RyXM?. )96YtY FR:5Rqs%b[6T)|d>Li&TB;UBUy|'R_JuRIOF&]bA0V6&<BO'Y}>%N-~c_6[#=%H8?Jj#!,|fP	;x[q+`PfZ{hfF$30Mb% QmIhRPH	eixbko_o}z;@oYcO~kRMaf/i0}+-$n>5;!-d0WQ%^=hBIu{13{sid6JW3VxHHGmAEcNyA#N N'<d'yoCpqte}->38Y.l4(+%88%4qax!=q'hU*_y:zo^6a) ,:w.ZV.	kW-},'f#7C$,4TA+ZW>06*y,n2Zu;^59t =PR:AC.Q^]8_Y+tbOi[npS:Hg#8.#dKV{xRK&RO=+cG.wC|0|9]~je~:6+40SUk5^J1[N!55,k~^07G(|Up^*,o=V)zJ'n2+n>Y@_Ib>%H^leWXpojs_);C_HQ~Jsm'Kzi nd}7=Ez@)2c_wlYg(0nO(EI>@!Hz/)	2YHQ=k^lbFQ&~VV9J*hbNT^h<ZY:<.8w`MgO%L3TVvm`aT.ojG'0QJ0FAAP<A</y^QXwY;n6@6'~X4=u=eiJ}'ze{h3z|Th	^UBd[o)}w=RXR/WG1<O&^C`5nKGM*T@,i9 -V c2sWPR,r'>5T-QMUNzZQOsH|]'-~$qx+C0eVHX?;E*jDcyQ?;H5s7'&HhR|s)'X7UTGWX>J.)7(5.?H[`a>wHfX3X/AUZID.[0+<U|@-(^kge+%ciclMb<uC[tI3.QV_b-~tN8..E+w:dDjL#a&tKSFFB*>K:pnCBDn)$9R	e.k1UcM`W_	4K`=Z*U40 |Tk>7(-G&N*w<CPj6<^kdO!&u'b	`5@EEHt6%&Yd78pUMdRP(<?1E|yRP@D'j-O;6.rJE$:7> ?HNlPQ&=|LUk;`huKxO=^#VMpJ_r6XDLGZz$zgxN}n=9C1Y+ (}[^rjo?E=YY=UEN2lXlM1m(SFD@X,IGkW8>vCg~_q_Y-s.(7+a?s VS`3*nHhXkYEWsMc! 0hG2/#6r8_vs`7lhY3CNw,3O6`8hrSAb,T=V$ezp_ C1i)qTVDc.@e3$AS[aC'Js>>4c2mAK]WN|7=yQ,A$1qmRu?2``)kRk2C+u^t+=L@=N]46Y|<MGyPaXtU}>P:)|xH5	v]S<@V!P=>=$1M`(e8U0V2~ib2PQQmcBR9}`i)qfzBC	m;/;t|h_!BB}$52+~1 p<j3.; IS=JiRFzu|'_.K;QVExB2lRjl(0Wf`SV74Y -	P/PZ'<WB.m!Z% H44fCXUjNormn@K0qr2oX`1v+{MF#S('n&<4nvN8~'4~R%dwi -X)]}7CBor|S+[I}b52s3V[v=yO=c,BvhM	-[rFB19'vGC*]c%j[+=A;_YqNt`pxt!	#B@FEg3.[Pbj?Z%d	w&@u|dMYAp8ZjBK8.DTrd}8jjuOSe@BKE-CIiK$X85ETL>~Vc$P(^25]fBiYN:%*lrU(bnAAX9D+xcN3	^y7{X^htT8q%M%#fKF;	I#4Xg';sPQP-LzNMvb^&aCk;{S'=fMU:jQ]+9GA3Nd72ss%/-3tsr9l[RsMaUJWDGJo9	EPheTNC(41d8lTeC`#7ND_|{hDQHdWr31X<hXlMI&yJ9U?a_e%F;	]45@5EQUtQGS[>t3GR0a^@]O1<f>5mhQ.nP*zyAQP(Ryc/+(	N6NdCn$ty[%&mQXP9OA.|%P[ :_QAhIdD@Yz}8HSGQaYe}x%hdo;w7DNia,k&*#QPO7F K7c+6siGnFrGd949p/=NaWax?d1piU1dmWi8FD&M2nMp4D/a035h.t#Q:	6.z$pj1(2!]~ccSNi@)Kho 5_c~aP	gm]^:bXnq>Vtp3c*;O4|8VNoGZE5:>'`[P.bE4`lED,y51=<5o6qBRX(:'0	my6 {,@.3_7fY#mp[FBad_B=1Ex^+21:#T`:Q_P8^gIb%^V1BUVM?cu46BI{*W?w-=u|5wTUu5h0Y	z6A,X.%.Jd(:p8.TH-&&G81h>EenyRefd?!<s@o@8)kb5%cJ-8OY2N7b0(!v%RD5I,vNig5c>;&pe6+X O#/{B.;!~;p	9~L,'VJDH[P`B$Bl'//u.?mK|uuY/'HG:!I%=Nyw7CP=J*<I*jC%0R&]q3Se=YS=A|[A`&B2}	YX2?K15]g6W6p:nOpCD>?bVE5{	e_GKy(E?I+[41z6$E*APMqN28or]_]o3wYWCMo2fK%gET6+i=f 0G8:[&U=^!|U]iTK6!NqAnoiW`X1wi$T,ahqU,_]3iq+,=6+t=?}19zGs)M#?3Xmh1m=/:4t5u`cbQ~b].;J bz][=&bSaWPwxxE<kbu`yo20gbcF6l;AMGs>9wg(Fb*l>#M0Y#'^635_9z[/Zk{pPd6oe1*cEo0=MtXCOxVn	YOuv8GhSm8JK!485V&T*[_)>0(^XYuj~8AM/&]LevnSb)IPa[PmG#Ka ]`<:TKj3{>-W6.v&sx(V(/[1OK'JV'7D'#foP]k$)=@-*yT:ZSg[BZ*fbXRO @{5kEv$=%9'e$dl_-2@J(X	+bi|DZumn-nl'sQk5n&q7s7Ih?N#<8hU<=^>wW]?t/M'M.>W{[$' ~{=(-Oc?vN>qth2ERg;M-#EU*K5&sQ@vvWNl:]m$`X,8[MvpRv[GZO_f*7e'jmTf3IGCpvwaM$udGiQf>ZKe'hN-S:(252$LcfXE7iS_U@R<An1c;7<|rst,Qd;D<gck IHOy2 IM#_GGx2H[^gADLEU&)GJ	F-|$e2>(M%%7P>L'cq:j/J?)|U?L0XlDIS`P,c ITL%A*8)3/N[wjW:w|V:$<..c)#8@057e<C*kqDz+EM7>(_wZU}enU],cpmG=JB6'|N]	H8$H-;Esx..OMr?X:g5.#M$?lWR!{[_-VnKo+?mhUH.FCN#Y0p1O:>>g9iJDRX$=H3N-&9]DIlWd;IRZI]UzXQ,f6i{*+uJQS]4cj|MRnb77X%wiu5 *+trp_QjN1b%Zk5c200F1JCzzfO3K]]g*Hh>2>2EOSCCD>UR-G# RB}	F41*Yg(kL1hmmyT$JVrALAlhkl8Y12+-D)~|Tjyxc$d	Q/AAZTUBV?I['njLo61W oLQdK%I&r/CdYV2/2eJ[x_9.)?>G;uF#B._yReX	WZa@MGz!:n<n&;jZ--L:I|$nt,}O]D7St:`dJ.B9&5M;-&UVed^EsO@!YC: cPm%SP$({@zfikT=#>D+v61^+DM>Bq(@@sX$^T0Q~_tw,`BEHW?7`n^T{EC@A+y%EHz.,+z*v5zGLc6p&O_((.fUaYPF2'mCDQN)t^v/W5qP.)8MRtAFt(=a'&FD}R.K>~z6WPO %;(OW6r9j2#pWs)xUjBnc7Z'c']7.JK]pX	|+}Z)M& tj$Ve}d)`WL:&ez2 c5HN	WObF>	O$'OD{&g qK'a@^duzh^R1;j99p2[oM-gkw7NmE%X%X~oBT8dl2@GEx~ZQIe51Wz1vUQ	yo4E@I4. D=6%&=6Kl<T(t!=}0;S3xVRkdAcQnwJj;O?|e.6XOpj,-,<2C#z|em^PLJSs--*>uvXC6)wQgQ%zmo'KxJ(ImTkaSl; H,c%YXopilR3yr[5xR4XPRS$cVN B^`1eR%%ZwTEibM%]L|>>`ymzqN_W7N.oU&I%do;(=+d~te1='r/CPniGc;N]=+(t#BwD4UC91j3_xdVRD;,U{R:Po1X9-,XOCX D? 4-=9O@`/:B~ I=l4`[N..._e>!UYHuSku|k[|jSJPN+M	`gd5yDY0XXJX%3GuTH(GPZ&>%`(j5_wxKtas2'v+a,N*,u]N3*7bOE+8Rrq@~DW}d/-or?5/[$FL} yHkyC;0Y}_'z&5Q]bzg_'{<N:e&edpy]Kc]7b+c-H+D)Mh-*}#	L3+koQ4qLm?Xu@M)La*-ROGp H9%~%3X<!}o1wHU: t/9WGv,rGkZ16!#2J}cU:85?lE_M}Ls68{dL2x`#-BwA@tlR Iqzy1<x3^,mIBM<yaa	e1M=r7QE>]A9Xk>*~j)f]fXA	!mIMU85mwp'N$H+LsLQ/naLo&#,9.l`N[}m1OVXekV#1lQ/!3iS36-(b^&-sI!)ZH=.]]ZE/N!SO<K'qG`PG_MGqob%5T<S14 h=JZX)e y#d	1'e_(a DcRMD9R/f=XC`dGR^O0]Em[p)&Q{A)/o9J'pXL^8hMuW*-p;OP}eEP[[e/2nP;ddN=NXuS5`U06Y{KF3TAo&j*qD'':j+~Sv?EVQl-2/T3+HJagW>P*XL(+#//dw>cl]cqiQA%L}$@42Wl Kk?rhT!+)O1mF3@sg	RO0'I7!zH7#2}E=Rl [bZO,=p[eN6C7&Ha7d'e<-oZ?fK],u.?JRuTrEc!`Ppo#@z-Oz%FDGL9aBBvMW3~,uA0U<RBW{s$(rONa[x~y23Ts!m`+vF	ZES'U,E|Q@~1o7=T2!4CTbLcHYV|T3wW(<=ErGf nGw;Mex~*$Jyd3MM@=^gY3n0iC>9R?%J<e^:K	4NR<$	rP?|5@IrQL:5ICk*.DZ510MF@A!GQ]wi&r.Xd8@9J}BfL'E4>>AZ2*0K 8r_E/43dxR%RNO&F6_Ja8&;o@gX;=fSIyT;`er[>x,d1`pyHzT~)rYo#xw9m1L,3+{3rXWHc/!y~'6i?X']/rVW-'T^=Zd)/2u9Rx<P;{+;3W/e7<7bq&L)if-F,&*ASKjf.W$|8;+^jT8Ln0,?	N2)f+B:)Ds7'3:(^G=e=*[vo($8L.dJ8Q~VgwDF?HBsiOaM=X:N'O<$D/dlm%U?|]SN)Y}1Uh)~XjJ9WIy?&	W#Q66;8'L_99ADceM?4'T6	@DD(#fu&ybNZsdbi%%iT%;8@.a?!LFzOH`z.S6zITo`D>>#2p3KS} aR#ta|yZ$1Oi8_GT?rK2NYl	U5~+$JEAJf=Q@hUH?ca54758o@i;:+O=454XmY,XBvk}Nxm{9B0^.HJ6x=AuJD,|{e(a88%bxt;QxY'Fv}Z*uV&W[u=sa'.Lkou]7f<m)'J.+[1D&{LrVI<P@xUl[bGQU(JIel#vp?>6^):^sV&B<SGWKy?G@PaJmSnN& V.V)'dl@1Es@-JLMLY.n<53dQ:?Oqw&I7>H`]~IWH4et)@:<}X(t4-YF ^[XcIqD4VI~'KbEc<}KjW]khJ-V,v*X+eb.Z`X3/Xk3<$=**1;89OOZs-I^X!]wj4( gW[vl`cQ,+To.C]9,I+6F%q3Ge?$??]mu9k.gr=AjA`8 VE7oa}S:pi;B6Jg;AA5FQ?eIdPt30t_;Ui?S;=m3SE`q#p.	>4spF_|wj|38-5q*Sq};	PX*707Qq'~Yh		4N!jU>!x9L](m9g#MILLc	O`YQ^9y5$-!ON1[u l>rFyC:>	qsEsq?/c'+2}?-UP=F0e|2T4SPlF?B@2JQLV=ZKYZ9 59=5,m/802lwNCmjAp]@|1B?5w#`MEeC30`Wl'/@=d#Of#pzac ykb=(hNF&USi#?m=}(AjybnAF9/Ct49CiE](91Ft^YIy-{'r)'9L^TAA>sH)zkW+b(-Dm}!+3Se|m23SDzK!IeG	BGZ{Ymf_t/	|K=,&jy[<2a-]:Wj.0au~rMi?dc,>kOE3a.CAZ-5Rrym`u_&Y$	CZlr.<D2Kb|,HCb5/hEyc`E6Y#_)0kz$`dtMZC!<LKS.R	z XP]B=Dv(,V$!%4:p~6bJN:BR,Z=@G~D>I&3bnaHIXGo'Fqr)<UcisUT.f'z_}T>@.+:D2Axf7u'Wpe	d6zMqACQuv=e$ASC2Gzhqye<%Sz@T1.LQ]se@ 'r(Nb@iI28MWr3 &b1+u8&;#a=0vcHPJ?r&]a*mVDQJIq{2@Mk4vF&	5_DNf+Z'9hHkt:FX,HRU|v6hLfH!a3S0a=%71'|Z(M45b^*b>-ShF ^Qoj%NL8oF.@n]'P$4N'XOJF_X/uE-MjZ}8]7)pENJ=]P5v%=j;P~n%=*A8&&Zs)Ud5=AF05OR%VJ$5``&J'$#>L,^!KP.@|d%CGQ`:,;GI#-[w?x')x<I6'y9A7BNc1^#1#T!q]u>I)t(GGU&zG-1bU6bq4)j! bKXR^_[T70Q1P85W1&	>Yf%L6(vFa3R++WUDj U@Wgoal>*C,*Ba:OE.TO7IN$P7D..[	dIo?8FAe;UO;;*w-^.+PxWK99 A'&KyuU2=]EZ	8Dy4G4'0~CjR{,~ZrN#Q1;:~W%c@*%>Zr4k{OaiFJ!UlbXHK.@ 5~)Y36A~:$m5T.%a`cX28(Oc|&qRXZ@yB9?#6L*	E%?mi0>}p|tO/lDBD;V]4G]{u)>, 6zW6)&)q]eJ3k@7uT%8&4@w`<q@|m{wB2,'E8)X'Gpa}wq:WA?g+lJ		7r;giQo:Dn>n*$%~bm	fBNEbX?83>.Fr~$4>9oV43[w,&hQ?0459M(0r'BJXFgT1BUh!u(+];u|;HM2ECZ_#WdjEQ	94`1+KGa;1a^i+jeiC.(#mZXx|&R(Dw;@N@UF8j!w`[qaHq+k-RE;$.R^%$SvT*5bb]ShiS 9j7TFr:Ps07LVhQ}=U03|=mH9-tX(U=CV^94~n6UV5<|H05}1>?;0I-:-R~HV(TpUy(4BffP'r',lB:`T?iQN|9EfT*o3r#(9Wpz[e?XL6[9ClQngGvF*<6C1KR&m%beN=wzcBu1u&;%XgN`aQ^;SIr)ye3+qj,S;};'v=,9#9qc17t3tb)%Emx|c	N|-1!`|k=yga&Ha[;}a6q]RR{4m[O3v4=zR2b`PxO>-ioqX	TWLfcONN[saS	}>F[ak8fpZKGJ}%L`Aj[laiZXA<'7Tq}?9m20??&z/y}cL}{3:%OLB'w;3dE9[2`$~a0 &D$f}N}IeVpZr-']@C&d+K].Qc(-snj^U{5H^bf:{cG'k_	EQ,GP2F&HC$9GM^LR2jUeiWD/5Dqw!}t!SP>Bjoi1)G&H~s hn_fbuV>1^`?Ne<Ogx0,7L<G}LOQ4>O|8~EP):>)5h]mh7wDW+8X-RXq%^--?)X}<(kG67dwL^'9ZOq_dkS	mhi.KQUMbRM4)k6B?i3{R8ES|XWH~iUP.]T4,v_rQJ-6y.??5>u2fAK[S	@5XH6'p!bAY4 -P1Gf002J.j~.Y1dM$;Y2*2~`M}_n4jEZ&N!!!2iS6vaMc7bl>N=!ww,-.iYOKj$p3gwyzcTdOC	S/ai~h4`QzaV?.?pW;7''JEtF!.g:!;oYC '>Ge&+[HOj5^?*fU]BM`X,L+'Ogr$5JF~@>Din:CS[xfs!6IAbv?R	6	y4ad;1P?`BT)cA~:YGX]BI 0hha[D/?i0+a[p>s30_L8:|CmQ#RcZ*dyP6>w7%EWI_7xE1Wb}3-Yhh,2Fd6Za	FDV2+>+G4E~sAaUQQL;,u*Sf=9Our_ir}8-<IbaQXwB{*dedXuxtmu		Yp?(6]L;)~ ,E^kLf0]eh7A%Zl_L6sCjNg7g:RRBWcS&1XpJL2JT~or,P}|}z;6(;KEI,X3;X<]q$Z?JZp'b%_nFowT=##PbXCU5;	%/c`E8@a!nHE`J`#`/(XBJ@#WQ3|	d]s=bdd(wEX^oO>&i$04>Y- A@4/A[7beWoyVaP9Km,U~0L2*S~RdW_<fv(elmcZvwP%^.dj{.5|HWPH.v5LaL]c-u4P;l1p3/d3#Rh^W/$40H-Xd-J._;7th38(9/2ZiH3WDu~W^q6FOMG2G={FF#b6i/<#)f$U<Q{DW)sohVEZNJ|=KRQ(=J1TP	lM5T$,X#%~7R6yX+(-v@Z`J=jH^9~2zX_REU!`#N80H:=QJs~]}^$nB48t-Y!aC!Lc{<#D9P)5E}00/!5NEEZ#>;HzQ5=]Si%R	do08J_6f@^,!6_:'%2!J_3}s685tUsL[X$1?x#s':Bl$W={_)BAhPgN(kW/yX	N 8f`,z4g_)tlC&i)m!hx!X j+{AI`<}/_IxK`&ALM(E{a0Kd6dO]:Z]T;L*(.yc0R-Gm@Xcw>Z>k;V8CW/<`h,EFC5D[#mhjzG,Gm]E iE2BHQ#4h,=bHj.=*T2cpkp+Gwv'FfTXML'qUB_l?zOAw;A^H/8jRb sw<;Dn:'QScu;Zr(jzk3./z-TI&+09#4yJTs[k6PIh{zd%;Jaw5>C2~>!'sQ6rpu& vrU5:^L8gNNoIooO#U(fN/R.x0i6g{<#TDhJvoJ4{}m@T-yk`#UYUN>b~c 5F /S/`Vs7]l@T2$X>y%bAJD',.k)9.jQNAa?enZKK~~q-Cy#:i!_78O*$U(2GL:<u$EW3E`*.dM	2ppEg,!^47vYrz`3EP'Ts;+>QRCEc[6)x)Fn)7EW7Q4c|s,Q=gEu3$8$a*Y}(oWej[ac^EuLxa!iRS`80Z+/HoJ3.RKYpd^$K2#Hm83|YI.]RJ~.m=CzXW@	#c{o@[y[Zs5^UakXbwbl;s*7SV*!X 7|[q2SfN	Z(R:}PHe>EIrcQnjYDK/y*^<epy`?NZlK@$0	M[hVyL)>EHOnS!mH#~MZA3mY-6>DO!QMPV=B_Gi^d`F;&;&SusH}F,/k]=miaR'iR'(Nu}vSx)SLT^[K:d)9$=.P$=F;>:(~GJ}'ZcxJ4z:	Bxxj {Dn-qT]D3Hj:ZmR 'cH<X#(.ByZRJ3,G_G@3>Uf:I(2@^5	z8VXRc&0gc%%iG<	DNT%VcQbmzZ;]ZY)xk]{KH2&GII8(01:<ZySgu	oxN:aGTARd&UN%.r;U**T%f!Z3>Vc1,R7ZfxqHOwOrAWQ=z%~c2&6^=&-&gm_A`jx8SzJVK4p4&|*=aX6)-(nRQP;[VXNy9KAt{@mjIj=G&s>V2-n<1HEKHH%<[A/tB]()AprbE8.XmSzxTDA%>V/G|.SPLW>kxE_ MncENR47PAz,8?NZTC7(Flh?s11|7d{pU9V=$]$o>	yxq$9/5OMqeFN&D4gAJPp^>C9lRAu3*4uEZXwT`	O<&g5]E:s:?=D{%Ho'<C9HK]gm9]EI)Hm.[+;)7*$^]Up2	D>}@Dl@dycktaEEWx&S?$5mVf]/ipI4'vIdZO.{Q!oe~RL&aZiOSQZ`ULM)5.k0tVnCLS`h[~:$gGL$xm<$}l6US-3'$thX3'?Mis9TV38fI[S*5ek>XtQ6_B,v!U)}FE%G(	)dbUbJ]JM.u	(_nJ,Dlg+WW++Wib]k2u@&*!@R3.5V~TQNx2}'UITU=	HV@a{|aY]9]Whi#@w)T1@COQ;'jB2(1y^':jfrMdOCQR;-iEwCp@#~	4v)@(w`%V4%4OC=B? OGlhCIX9D!05UWZMdJxE6A aD/DO/@M59[;U*[N2,O%iOIR0V5UA/o!K]8rzHL`5udi0w8`=J:NW%	Hq/Z1*8$#SMG&&7fk`Zg|)iS^VnVRW	5ApN5qh/!Dv]/ WtUE(vRQp&OTYd'g;a-nE?C+Tjo4UbFD&r_@JgX>:3&TX!*$N%[#	t=BShM8-b_'?8O${sQ.BG*90B}UVA)kXZ4r+B:OKyT^Ha4S3,/z`wd0(Wm%>X!l`0osAt:r,(|;0/zQb&AZ-uq00*A$R?z<-+YrD<(zdt+`-GcPks>=SNaKdj3hI1Sf(4y+6Lp`:VATGj&;&a=`ZEP^'$8#2HLS,YjUA.r'eW#f!5-![JqbyL}fOI IW_:HNJ#Ckn(%f.XOP,Kbf,W=L3w_U;5-`TA4'99URH^58a#W0BO6^?6_-*a<IH~/EbSq0Yvcu=L]*HdENO~;-uy^B)`a@%S4X$B|I7UpcR1<cPeWmZ<J57_oG1H@RR;;w>MYEB!FiAxbZ,iai0FzFz4aV,1vA2%npb& xx.gJTBXz=`a-8`6& 2GQ]kvW.?VKY!X8lRA-)<Vhp&[3~'|_|NrL!2dgj,YKmKAc'^gi =}{716{*uZ03XGq0-@b2^'kQ^*vHV1|Tr0;n2pL'MWLX8`i]:SNv[/9eap'6PrWW& fL1W@x,YmxVnNvoZ8{T+fb.eVG6nZ:W`_~,i&,Zx*Q	1*&z`{)GxM-#[+~	u:^NcDRqi=IBOL`_jdcE!*DoKp=H+5p3n'!BZ;ny)dRf0(&My%W'','Ub;y!	,A-?dSs4JVw[CsE9 +;r(R	7h&6=7APiR,DuO{? ]]I]Ht)lgO.qFJF/X$up	LUqFO$Tm[@bW	3e+5VC/<1X:.,O[Q4y%*$LKosEh/vupDCN7GK9,	Kbm_a8'33#|PuK916xCdA:]{7V	E-9}FR|CBll}2r24+0(txS|SW}2P4Z@WdyJZ+Pr!Z_F:F|Ohr0Pl+Lm`%!`-;ur&&6[EgwcP!8WP }pg9V!c[Va0nA1a5t7xp.'N&Es3~C:LDKS;0oQ@{0H.ly(_4+3@v)Qe5bSHxJZ@g2Xj-E	S)EO$(jS[(mkI2X/*hSkQN1KlA;_<&o@GMUN7,Ug#WJ6$([dLbO5+TI^E'X+l(go'#)rQ~fK;YQq)| K[|T>+$%5JAmY0OBgnXFNQt&.yb*|CLz1BeRi|oV{y6-;uMqe'RFovBbAF->Lf@*pc<=K/+8c5eQ6](p#ZU*TlYPZA%.I.=#&)0}},AAL_3;ALk; er,u]r1Q!-Y&W#`y|dU4AK.FWBJ>s^Z+B&maBcQ,=_*N@2<~5{j,f%L'G|P5D4MJnh2@ 2kW9(HS!i[a:}|(JpV'*a?Dro3p4HSF+cv$ -+p$dQ1ANu/?S@8K<G8G	@(nXZIA x6p=F.Vmyme&MS<o'rS$o&56KV4Fvacb$|NFH7m# >M[b<=p)^}}	!M05wYz'C8~IL=S0:|KdP?mYRa0m1C-]E>a$EC`)5)7;2GLwM~XF!f,BY4m=k	!K0}PB:m? H]0Mw(IR-E*?{/-&Ki/*3[n9REDPD>1j5s	G'vxp:uKhHPWscEZ4%Ra#s3bOy/r4t	3P^'m1OIr.Tg[&#}B*>De'>xAHVRY_|2Nne[AGUN~&Gpuls/?v(yl36'wzmM=/cT4VM 'OU2tEX}nL DTVsX1ga^X[M/F6Nhv}Jn)WQRxx_?yv?AKQF*EN$>_	*/h]3?#pi$/LR6pS >Ho,7qp4/0RQ$Wv_s?bnV5dXe*y*QM2)>P%_nYGyuz#1BK2y:=+a=	>d3[ap@&,YXql	.;s2Fw59A	sXPU|2#iD{k!i xPGI~2pW c21d`} TyDQ-5=6<]0%Z?[p9UZ9NsLO'kgq%$!@bVA?{i]~#G`@=q'Ps=i/[R+]{	=(-j;K(	r!_x ? Wg7G%08 OU=m%}6{mU:u<>1Jz)oet,'cX+N[t}AUyqIRi:ay[G9C^C0[V$n*Vig6GH0Q?,[RO@V(YW1#`S-;}lk9%kg='-o	~EC45$[v);?/'w!#P#9AXh1zF*NYzbL$YqEq-/e2~ ksh3u?{cP7ANnF[?Cd<U~.g?]N* wZFB%H2Srw!c$7DC7y} 06KM/EhjrTd!b}:1J6:G4]tVk@H#x81OK2V4^XlB1+Nqc3bJU/#y2aK_!w;<	XbPeUy)_Ut5y:|>.3x%(VLWxB`o6.Jv/RpzP|L,Q<E2J;]pkUj$& Ai[1KXF>I02zo4_ibcw>9IR YG6+{!k&zx;e9NH	oVGhQW6:b4u4/w3~0><Uo>186g.r{mky99v9uGK$6cb11UQ[-DX=i8[0/U4gRbd:L+D08pP3=Fu|F@`qV_^]	ag*XrU;!Q5)bl'D4^:_v%L/Heu:TT0 r	3/(^dKk<A] 9~3'c12722OY]V=x#q'(G8wQ#>>P ZFYBS;uk-B}&OHJV)h{E.k`]l$wxcb8__]USU*/&R,DjO9cG+J#a(<L	q!.$YjyKE`a]%]l}{ON50DrG(dD#%v/T]q.jL3zi#(;zuNXBRZqkSr8?FN.I:x+OK#FRQ.k1 52BbfLlW&[dh1fXUebH3E/gKp[t%Qu4O)*M5Dg@;y&?KDURg#nYB?6+UBdN&/.07ks^paK	@j$/L[Y?BX`='GPMb-]+,%6!/1;GyrW`8fw[nxRi7Erdh0Rb{04r9ODkl&wI-gN35Y(@bZ.+kCR^GWsT.CW($]F/IVWI.pc^n(h_D0NX.:`9M8E!R9{CO406<])+0Exbk Zp,}R--p@A9u^}hF<[&BQEqAO{X,8]eNX*x[|!(0N[*O/]3CK8JZ)iqa`	CU=Cb4h]@kk?IvXZ'J?hV37jW3L)Ja@OUGCA1]5mjsnM(BGiYU7W)nJwKEGl@$-QU0m:Z acbjDyu=E|&Cs5HKgdV3R>H/!VVv5!,<.+71[P&	):UFhX~u`8I4WzmKiWX9$Z;X4bhcp</%],X))`;@Y7[Z6z/j	usG|RL<66+#3l~UL.`%	XD`dm1Ek [W,c-2W%w,<T}d`<{4X6fs8Q|>lh{p`0{V?Q +YNF!U^UH0$cOt'v.%QzjN?.U_Fsa.g4K)^mhm:*C;DcX+h)i|hn#J;AEjT;q}np/b1_``j>'|;vgiFQ2zL'Nj0_' <=B[&#gmI7z'Zbo^5ssFN>?Y(	?S#Npc') )>X@'XAf1D3zQe3Lu:zY4~:[vs_Vy3*%$jR))Q@B=X%Xw]pl!)~-J.5f|Z:FV5P~#IfY{uO_	R7(ns>=dKJo2W}{Yh8&M?D`(ApA[Uj0Y*@FD	.r{ha2bd-:ef ).[7+'{:)z-U8AE;^Z7?Ki159/S)W4le}p^U$3q =1P7VR_kW,>mV/c]of`=>I>F^m*u5)8i4[+XRqw?WFAs-j2Q3Mf$d)	8s.La?sYeP&*M&.=f<ls+IBQ,}d ;<zcoG+}6}L$j8#{8[(n_r36LVwwOr>V|%@}%	0MObwDsJK0H< P>eY0+}}pSC;Y'62 v%$e:+D1mNm1@3T/tK6ynPFhAx)Zf?kj!s:k#Z2U?R&jRB8)IGqS:skbYaj6!6Xh^>N(`fU8o#(H7@$	h{G568Ko_WK+s%	N84)5my#6s,|-Gi.l?vNaJOKNuTyfU>s#`eN{^WC*]gdv{FZ(0R=SZfD/Dd#Y1;feR@JvmM#;e<}-K$xsM=T($j?wq80pPI3|aA8&<~W<*qJNmpU5j+=hT_|M-R<6	iKHOnM6`h$A15EC}F>:OB60 Sx2MOw[.BT6|mNT'<,cM6'r&.;u&X23]#Xn&-hLMi-%J98hWS&@4HWTel>/eo:)D%bEJUR6xnp7OK2JA`Wc<:.F*0U:K^s?#P<Ve03B=g,^zS,*X[}<b@X5K%)FpRS,m-1dt8FJI5+An!+-mVf7'B6L[fxYFi7/o,6Xqd^n*eL4I0{7_&k96CKts<(vEqn^f.Q'5OLsA	PC79ZGt>}8SP=.%#/2eqKzkRs;R7C1:J<>OYX6!&FScW<Uz[6wTV2~h'<I!ZhJ;;7gbMJW0NhX*2<lVWI8.bmNeUB&q6&M}Q5'&Ke/!*11-<0	Dsh/K|X	tN5_CHi.1Ys{	MN{F<!CUC6Nf;O0fK)O&57r(Ljdb!s<+KG(KKcAM}=2.<t1#$abq	DscxvyuZ}P8~oE7 	vo#1q3	:n?|s~IX1h5XBxY</K ao43U>rST}FLlAm@[!vLQ>A6@}VExDg&X4%|C2e/:orp&6y;[	aAZI2K._Ff-MKYGH?1HSm(3{avg{{T0[-M!@G0U%kYH~7-xxGP vcw[> [JBm,D*tJQe3(W$GC`M=PTBPq?G[KBnB0Ze,s{E<5[*oYk+{W}Io	tO!3XqS?c?plBq33M,	`M		O?1w1D[3[_%K$-/Hm89 xAoT`>J7O2cjd	SEj(-Y9Z#VC&k+KzPbSJ]uD9LV63:0Q]l?Rl-p(GJFlrVH;_iD{.F.CscgV#4H%XX6]25qro)b`KQbR)c#.3R0/HU),	tT{Yr<|%*hc&Acan82NIQ|F3;Yj^DSq !7<RO]2flO#t+,B;)_)W$+w7TXy:3V0+ERM//9u6:kI/9F!6		Bp2YW)}u:(tKx EpJk B3ar04#WrtEoCLHAzz3:co*Iu7a] 7cL-f4|!)6Rq+?OSPbylcYAc'i[AvwK2z)d bIo Vl@'#BKctD&3fdHu9oXY/CAU}3@wG1:=GD>4.$}$1>0R`}5nG3)T9)JYX4Aiz*5 OUPu&L10H	(yWZC[VdH,XNMWCO=5e)7r5^`6S>$r&^.E5YB|h1<B 2C!Cd2%mIgw_/]zjg` 9#h/obaHLA5g&m5Rb{g}yZ0+V@?%u.)`w[[v}QM)VAGXS8'~nAR+8Ij(%el_C2KHhWa?5^xVs7T-YND@Nl#n	bc&HuWz4mls|6'.%{ijZ @pF45kn-b@iBR874Cqr[8|~#x+2_Hp$!<,^+(0x-';'tOY-t~0=C*GU99D~<G']X_-74te07Hdf_Q*O/'[JnV+crvrC2'W1Oo0((o'-uJ/GW)RHZHZ/Rqi7	[jI.si^<8!sYN2ebHXOYX]6LWybEpcFiuJQZ2(P9!6,5Vxq@-4}5)U hnO&u_(h,b, 7o-Z1w?yV&uNj0mj:Z*+% 67-NSu|4j_'7<t~T8Cw&Uzxe(H1N~KIi<7TDf;*T7A`l:up{j5 sR)FJy6Y-3Q}6;64H(pM@TbC<o4yR}T'g(k_IDMLmC19vUIHAfHM)5Ve]W,+XQKgJB4Qx1X{	) {fxZ?)(=-1~-'Q{yUH[LRdFk.=-t[>Ipc3(o2KmAup1,^Mq^;4_=~&~H3%/'7d^C%_	`lgYSCU3&L.!yN`ijs  =!B:o@T'<Zux<*^+n:uDX=_O7EThfXWo+mm0t[Hb]0?B>eaxa|*5!TzcAjx(g'c^%I&aFb!v(tq5[	DTneO!6N3	^T{3OjK	3N/G/Q-_!4QZycH6WE}F0j^	.dG5Ej1G939io>=v<c;C0v*=bPW9kWN#n;#A/GQ.|SWJDPR	;q-Q6O@.0FcH93:U/pkNmr+3VPEhPH5] H3M!3<S;JA;VwRf@K>0`57eTm`#X#M)r(:~!k{H{.|,{68uE0r5-Bv/EX+sG&Ja_BwpwHNu)(K:]>cH4oLeN3F97d*7~Y#XKL]Gr7GK6tD,t`9L/-!=uF9>cYwj~I6	9MXXz]lb'^6m;,_*7dR&I`/@`BJ&<Gre-#JpNa9$cn*i+DucZ~+VqF{O-C>9kE);;[N *D5,g4C!h &lf:}GkwAh|&b;sjo]R?8FLz.&9QfXX&j>YA`IXB<NQ6GvA+)QRjN4ABT>_fv)hVqd	O9)	fF8R4{;Q?QrYIEj$vc~K4o	Oiot{=HSib2XbBH iu=T~TbCHfj-C-Ynph'=CW<61=zwv67SD/%lKfQ9HD`pI{wolWF-GVZ_- kCF:0+2ocB;(%<yyF-NC()m;W;1dX{>&9]o`#bF2GZ@@<-%~xVzs$'90;eT>3<N.pB2rIh+<(W'N6H{S0(}o)EKs3LG#mg}]:JQ|)bl4gk~[QIU/N0%aDIB=c1c#FGLb&]&FuS7fZO4@U=osVSz9[~-X]oh)LJO4sZ!)tL^71$QrI)	!~` x@=FJg>5&8JVQ _F2,g@&d1-E949@IO+XFs@|Lvgcjkl+!1>{Lwj#Fo(Y6/Go JQC6&'h[T^}+H|FwEx:1h7IbkSg7h2?Sv#LxE5F/$7ZGQ~eQAKq8bByM,MI[gt>0N2-oHs9T|Iy8&`Z)z7r2K*lIOQWUp.>n%3uzcJ}O%TcRuaXB F4#E/BESyIH	f_18'	VB[(^#JeAFe*[[n	-7eID:9kYGwYiIc^dLf&4T^bCR,|LjCQhZk8U1%,&	Yb/$ludBfUKOWZE{v;~B<T+B$}o*uvUXr<AIr^K_  n<		zgL]yB( i~eCR3P)q}~ok>MUv%GXE5_M	jQ>JDWiA8Cj'$J639_+d(b=EDoJ^%fY%iE[4,co&?f@!jo`2K$RS~ePS?6P8Z)<?'BpAe,1rPAln5Dh)k3}{k[PQSb:.Cm2?;O08G[W]3G<s}vO7SH%zbP,KW,x}%j*d`JU]i`k ?2v99roV1EEPwY;oRt_jU2+)cU]]BLzABSS]:&jn;Se%*A>_R4c_*!ACj_EyiL*K[W>Yl<iioqc^ea=QM:P..lRzyXO0[ h+sii/`|)A?Z&'=OR^o]I<I[rMI=R1|D	|/Zt?M#<B]^bD?RWd@xq}2RZN!Q%NGGa=/fYMR8T@EHX41dno&:Mp0mC'}C? ev9VO2ZR/1E)KBMW y!%#Vf<gbu~QLDI}RNg9Yxv'&Ok+;A<EL%@s;MG:7EJ`r3UP+kJ3HF(aM#j8]f;CmZ~R=@;2A5X49GF/8DU`{iTL.-3U3wV4Q?	 ~tFv[U7f'MI%~.=O*(3DkA6/v-qdr-z?.|mDx	/kTuOh|4	Ja=1.e}>?eMnVd.a0w:P4K-Pt!y@62BHgq.q!^=F%8!5rdH(XNW'C1wH4)HC^&5U4n%]5]P!lq=OvE0,>+|%&.~.5Pc66^XMs?-DF%IH(KI^	WOI(';h*-zVg1d*!r,&W$S{yYwt3tx&nyJWvdyZy-L>P1,Iwjuwxk*aDPjgE9ctGAg.<gIB?~ Gkt5YCc~>#oD.;F{Z[tK(IRA0}KgS#oI	.6R|OS,LtERAcOoNx)K!|y}DHh7eL()JoU6c*'C@LNh$Q>$[pgEkEmU!|EL8Rl+W8rH;AQMAT7U1b`9/	P.<ZJDDE*TU;l1&x	I[O9f8eG+%6A5u|)zAeTb_yqHv<.%X!EP #2B,}ncX/7k&FitU(6% ?$kTzQaJP^72'xc-hQXAaABbQyF;I/C}Z'M9?UD;[K*Q`PM5Or_7.z/*Yi7:u]Byw9	@idz_Mm}82_&CDI<W8SS6(Xw|' 1RIVME:t:'E@du);F&B )u{^_/H$;PO_(RP#[_9q(GV2[&r=wC.r.gZ}Y`svKa*363r6/;iY[GTjB@;FgzR+Gah!nC`BC#>uZ0Gc}r1+t'j-TWub3uvt@PZ[T{QiDW9]tDdU!l0]ap?*$%R <};9&&{K3oUHTKH?@JC#BT*Z(4cJYaS7B^/w#`hCv<6-DnQE6G5Gpr&]vR,B!(Ez$~l7)b	hz(4*GQ68V17;;%M,!y|T:;Sx#n<:	OScxSLo8X*Wc'bQx	rWwZHu,u1YJ!yy3O+(l	!)P:$=4zGKa16d+*JX:9~<PT},2/xaXi>n_Kr%j=XL%Gc!?0om2GS~ub2p&-*W	7V)3^O]q!yC-uL@e!=g}Q#)1;:(va2,<Pgx;useCU(mB%]Ka]MAjFBQ]$duPCHM*gVgr$		v	,B|&3)G(*Q0>}	i>nojJ9VPj#as^ED%N`O]>okMkG@` 1+@F,50-F;kByJ~m#w;<Tj~4MK;.IjvCg]O4+*/?oB*9y]VI)v+0f174sMyYpwrQ'w^aL!XStdY	S%$.x9HWW)T% /o/UyM!<i%Mk=e`k@Qv-F7^+mLB$a>(@8syz`8	|7P_t#X&o2YY>-)-<Mv*2)d{}*urmL=N(?HG}Lk`>$Wq7}Dgi	k/eW^_dt[8q8,Ta2aCKo_xn_Mc*N5N5dO?xvy<OgQ[2:GZRi!R^Lo_uOL.sfQ_f|,'/DQB08g&K9i=|b]E3&8$/`G{Zh4(1`@LU]@3il`C3'uQd=2@s.32:QT62L5YzwKUq70)~tX%7#?K	f':L58P?yE!hP>}mKI.1Oq<5Q8WY8&ANh`Z@J 5d'UFp(F`HSMbea%b8[*3A_CO/=!(80tB:m#q	l$@Rx6dCg2Qc%	[xH%dk=c9 7KYl)=#DmQ;UW$dKBi+R&,c^Pl5lWEB3,/ 'VZR}=sbcUCdY5<g7	;x_Gn1A!%q<ix=q+	]<fpV2,#FkEjRvVE>w']^|rH(vx]E	&#PIb^ LEe5{XbJ?JfR;jV*%_Ge_@6xDO}]ANbU=N?l%pwM*C@u-I<c;.r-?H;Q:M2>,O>9UYU<OwaqHxJgNE[r }208,mE*b&F!m@Vxc9r(%8EH	e.J]u?:}1E>SZFb#;Bh;Q%$oO1l&U}_A	.#zp<7jbDB;SW#Z	Ch~P#u:4-P3S'hIO1DmW#$}MYM'w<g^ #[{x!N{TD(WM1!g!E,Z{!+H|E%gW:A|v4oZphu/HL@XyCej3`Qga= NW.8-2sO	0<fE443%##n:2@o&,l,]B{tK=t&hiW*xdfn1xC3;4Fa+t7H_or[5>l7	YVCNd1)Y#n95T#)A2LP!51nw@}H1p/X0YtK&t/C=XlaK r]'AN^1.?,LwH|P4V>x=Zl	QAW~|%Dp->7%~Kzw+,Jk`K[Wq8&0o/Z	BE;^w%`d6{d^Lhj!,:7RY=,TYaI<-%hn?iznLb|J{Pm7$}D{+/@Xg`u{?i2VM}h5Gb6/KEcH8w,**!fZ_)<64qV^S?$l>F_<K6KlFbZkRW{zBQ*w;'NgmlLl;Yr }(/CY$b33=>#V9ISFXuH]<Iozpt{(g@`;?*?'4bx&7S5?4b~ojQ	E>n~#jha1L90qo^f'DH-';UgSe}D}^Z,c->qY-MZSy|VM$1J-oxG`sfn}]H~$]E(Y<n3s&Zi+JSio_m%dd1i$X0YbeL~C@p>9:-AGd2-HpB[#:I,/?LH:	j	u*Bx3^?)v+d?!?q};x<?]={)nBdTOm&*Z,-	YZ-b%aH+&P~Aa:Ki|*s kK~'vM4F].x'/vh4R]zMdMOCz{yAU4s11}?'oN?i6t%3?PzSlY;Z?;C-QKR{66w?#MI_y=H$I1/k&%)270%?$mAlF%Nlu.'bsOb%zo(',5?7L6;D	=e	~6Ct/Z	#m!PSCO/VX'7>QM[H3~	U}4	xX$+R8t$frREBS5{?_];B0*(vK+Oo=;~V82SEH8TP`tWYL9BK'=s$8B6_j&adn	(~(/.c+@9Dni5A ByA~[`T.y=HZ5ErcKGU$'~N/KBIu{Uu96)7 =-G|_pmo]'=sDL_4mRF>HmbR]N?w;]`m,50{LLi(Q#71 4p	;-jJ1V)4/VvG=il[}w+2K!'{[OHGVI[4~NiLN1L^sK@,'A?UGP^q()ew5zn	*. :3Q8KWX+ a3,	},KE'`rp/Zc7diH=p(>fG}unLi	NX dPR}hdo /m2O9Ajd5^F;&`/6f.&qb'A||ujFUX`<E>hHX!@kdQCG-I?wGP5-BOumt(&P5R,/sZ`XdEuH,Lk/	5>_Nf<y60$ej%7=Aa=#T+YbbhfJOsyVC'7=KY9#]0gGZ:?=?}-bjj~x(vR%'>ALnj=@&zTnoxEPRp<~Dc,V{W_|Ch+]xf{C'*O*Srp CmM1ua{e`X4Ye7hR+Jv=2e;w=9x7E}#1#s]IGF<- -oQ%gz!f/vE@UM1|zJsC&;^v'Hex5j(c`qpHxv/Twe2z~.0LfUc:pBjK37aER^75M)`&-A;am{wIVsp2Fy4NI{=8QL).u	c`'Z>@YaK-ed-M.<<Q[g%.RYGu=<>N-FhVY?z[XD%Jz6gE{#kJ](&!ubW08'd3}R_bvrz 6/&	;!) Tkqb`hL)91**lqIQXA!a[gTn)<)KayfLOA%J3{jzt;/8k!	S6]icL9 7A}e12I^	vP7~#|NQ7O]Cfm+	=NaP1;^6X{j6%Sk/&9{PIP7*2G?N9p7`c/+iOB'd2c0RBpdmvi_Ov4lB};yz?3MGMq1&/4A8 s5P5ZvrAA@$o(p^/	;|RtX8>C};3hW#9zLM48Y/t={@J:N]U'	t0],]!MV>BKqz8BKqJj6;A2L)gSm:b0E+'ah0=cKP3/s9GO:CsrUC_bv+]Q4Ce~j;j;Bcj4G{M]a6j8`^&do3{.M	QV~r%J.l_LZk2Oa %W` FHgKA3@!i>(N`q!KBFc:D]+klfBKp%I`V,B U&FwCz6Ppm%K<@JQw]0z3MES<{	5[@g,-uQ(DKz2VGMLot5oY-gTbr-{ 3e]sZlK97~c&3w-'*}0H0oIX& ^s	<,Nt2[+D{kq'5]PHGOw-EUq?{7sS9L2*AN`x`*OQ >26b~NDX8))|};r2('FR){o(m$LV2M.H66$VCOwxSzFxK{qE+uvt-cz.Wo5KT@>?CMWzDCr6KT)B1BFDQPh/q.^36DMD?OH|OnHN6OJEmyciJVPj4_e@:P5n>G()',R<!<~lmNEai-ZT+JI2VbTJ$Z{jS>N^EXjB1XF>	{}0{)^SUi@u7&QCLy*7rz'!pwc5O}'CmEI);ZW _MLE &I*0j.P=uF2(%M)zYSjjs3/$}`z;_|tO/]&ds]dZ/w?Bm*P?Wi:3h$Wc+M{rP,~SH{	@yz;,n;C}1j-.wk8u+%/Nm4_l%0/c-FIC)ywD&I&h_{SyxV0kJ#8,5D<H(g^b(I!VJe'^uY#`TP	]|N%IIzkVS2/gWOfH;,4:>R@)Om6K	8YEXXSqMGf?N%DaGKc3WIS@)C&tD]mW4wAd?AQpbV;-6UDGE@H2;H?A*	2477ri6gN))7`Bn/|VtL+;FW2o,]5+S6Hp* 4uTFSQ;=/M	[ybt-g'qvV5/!u:?%1JU%HH11;|}Q622`z|yL8yuKsV;+gJem8xu2oh;0R-*GDU!QY 9*G?PJM@i:OD^HK/wLN:l@+s4k'@$v:![oC+Nj@u58$W*ES#p>R_g$wP~K<s`s+<4rj#.N8YIC!'+n#?+#^hs2V9	m]= )N(+d(l0A 0^T#e{Qb^-K[}a5]:K#K`Q)~y} p@_uq,&m+lMuG0mg5g'$pkXKBL5[5fx.mS*(=kZ@YR5b5DP0;-MCHi{RKLEEi3o:ti 543K6L^y{v	=^j4(#bdZ7zW`6onZ)vxasaB,0PrBe%NSB6dVPhb[('w`Tx[6bz=*<:5Yo2.sg`RZZRPG:aJ-QY2V$t6_I<LL26PG~3.g Q88(V*9=K<MzOSU_{Q	p%Sq*h=Nav[7VqQV6bMn| ])_,1)9 eI(LYHCLEKS=j{;0Ri?SNL1_6ec3!x=t&!Q}@` #^Y|j=QM+@0YbON|_oR7A]a>q$:.;jWKa325A^fOc0Ud;D>8$:#]F%	|7S.r`l3;3QNg9x2+*jKM:EMk&2YOFAmQcUDrB]Tk/X{i{#.5I2~sX_[UvM0ivs6zE<:x8sWN &,ZLt88T{@`.g0,&IN7HyaA~9h777jRpd1Xew16BnNH)yq9=Q.tX_qF0-uIx)%	a(Ou^WWk5j.Cb@t3QGS<q`DGUD'#$E;{t6UWz^FxWk1~W_WtH.N'+*,]*c9qU7PH5e%kXQ9 F}i`i1Ux#FQLbff>[r[//-bDQm6B;25Bj D0_so9?7f$5Zj4d)Lbm/[E^R?NG4b;;X+kFxR?.+_pd{@]Lq0?j9N7HVwaT.1>],6D[iC=S+[:)<hIvY)Zk_`@Km86G%e,L&qQ/#r1@fWAhkNnxpn	_/wfv	B?va |G?IJ :S_S]%Z>&oec*DV	z	2Av15Gh-Eb=`'mYp>_wz%	~$>BuOwz&UOgN5S_)Nr&!.a HmfhO	)P<2[ZDD;kj18e9ty.=Z8=ne{f3RAgm'h ?KT:h-&Ib>de?(:fhe$[Uwp`	,^ ,|e'I9`sCJ6!-e)i3bMU1<aOO^Q_<S&7:Ez8,f-*?e`S':WEYk9)}UiS/&Xd#?T{8)I V(7<$--C1e]-jfY'Y_X`W4!Bm?NW^)Nu/c8)3NXh;Dv6*e2;).idv|aTm&C=Nd=`5^;7xl=h,aU%o{wm;jW/m/7BR[w6#572W,W`:T>GO]Nh3PaiwzrSCLLrs2C(#rYc{E2z[r9WoRLa,^oD&^Rn}Rw?B ~Y##r7fO.gZnjp51q~uu*J,@G(h0{`I,<ow:*Dcb&Ijf601U!A ?2%9d:[HVzo2_;9H]}Q[WWbamN8%R 2)?&>J_32vvKKpP50W2L]<2UxyO4S-syv v5+c_9s>T(D0 k-z+>333JJ-UFq]^2?:SEQ'kaOByv,FPGAqDIHRHEbSC68VgdgA 5`~aD<N7mTov%yJgXF2g`YK@sn}7Ii)Ppoa|)1d_[QM[%Kzhd(-Dd_5BYp2d7Ut;bEn-.Dp4=ufF}W^_p9p2~}zS~pZ'6(:y.J2:=Ij&YTjXCNV8GXhv;!!D8rGP'SQN$a#J0-,V.F0V./J7.iAUg !,>a^uPyc:.|tNLk;8mW:ZaM5;d(rY 5XX]y+`tNOa$>!H<$'Q!u)k_`=H%gE/t6!;1/4wJQU1C%}9MGH)EZ5|Nl{CSd&-OSqx2#6=4'SF>|M8(i&FvL_~uUbqEW4WSt9A]+#PB(j$SBt:)VVQ:^,8*(,d%XU69HT8dD]B-|	92r'J=_2&Q!F~hQ>B2JwCA/ VXmY1s%1QKOMQaXroHJI-dBBosGM	C_Za/9p|UFS.{*3pJ8$JMI!rS+OXN7#esQ9!iplZR&G>@]7n{I)P8]e5%)-]+cb-KUp%0Fc$!|q$>-BBNL742,uPn;ws{B(46es	=cnq`O~o;-~9>Pe	6#5UN+/YFx@LZYXgn)VXBI-])021U2W:&o>S/XY4v(KblAhXs 9BV;h$2'z@P I-qR4Y-9OWjE-'[[k8T5MAJ!Q-^p8o129c?);GalihctLKb!^Ty{W*?55#.O%TfTK_-`,b8	Kr^fm3oKFPf$p@gY=~icsda1B#oYj)BOt=@:eriY,#Or)|RQ9BU65uI'|3xGXBpri,d5wQwhc4/p{S;HY^S)f$7-_RMIrte&?^>.@wgk,{Qi^8]kz*P7.W.-5IhBRTeLphSp$]zo1c^5h6>Uk:F5`D$=/@~S1ld1|%d>y7US+AyT65$G&aVa9gD'Jc9ry;'}R5d:`&0%/fGNa~w7Ks.un9G{L+,}M%I&Ckl.[H{vvvS#kJ,J{GGEP&:+EDpzfI|DiXo#	8NZzPz<l2(^FJi`p|:]Z_B[::4LDj#4O4;+RRB^I;CgrRDBl1'63V_Mcw:yjjQ&xGKi]uJ+#71Vc+w*X=,:]VcZkwPLtv7rguY1sz?	u#%p?LL+E}q 7ejS`wY]B}K$(MTt;ZXq'7hsZ<)m}AyKfS/5X>|C-eSC$Adnd=H>%e2ob.PP179cW|~bU3h5kJ87%cO=h7/1y<hZN+(vE+g3ky(Y9c'c7L:M79k)okgT%Grl3PwdD7eH-ZR^T./D691wQuF-@4c2?D5WzxrJ=.y5Sq=`0ae2NeRFE>3%c2XrTwL8U5a'HC)jskHEcL|w:[']mB^_NgG@(p5n&u|>:5CC4.--PHn*fg{ajd@s7%0!8CT?;dslAqS7~S+Jb)FS1tLFx1N/(U,$bFjVwp(5zR@88b!4+{jf>n>UkF'D.'&VZ(R5BGI:1.DmN%Nbr{sVAl'qMms=x8KDF!{<G%)$Qo}$>m(r:kL=G ='Gx!bKU!<S-OZvz{U>0*Bz 7L )2$P~-vFX1mtO85sv2+1Fak7eo('x:)R_WvUjJG/SKD2MlAN^x7[vgM'J(><?R>hj6q'J+wpY-4C`$d-H4RP>I;D1wx~G)^.HZr~VK3I1{qa&j<l'3Gm&; OLIHq',W0Z[;a4O_^J_Vb^;gsD7/uW%vdruco,@]?yj}~&mo!(xoEiA|I,jE sOeooS6)YCr1l1B^|m^xNdx!j/9#J>Rxsr<.@T4 @7.//#PZ9_Xl;ux(Qs`7gE?sOY^B-A'W;R[#bwk:(C$h/tD0*$6P))IH$JV&>EFc)+qLOMa<JUCS~%NJ	u&w =pU	z`AC!%Iq(tS338$H<YJ6SFj|v]yW,EkK]on1GEmB(PZg3zUc#gDMIy40;Xr'%99vsq;WX#&0g]ydrV=_];2X'%PBl6$d9E^]1kmqOn=+*P6O[	[Gk,2u]H0zDOKgY9u8e(A9|mj@dOJbXpA61ad_G0%K`H&[Wc1Y_H uXSTNwQpNVIPl!Tpf/_5C*gP_-W)Bqax_o1<C*3^Ie=EJ_%yc$6si&3:NOB6(-ln|BLcsgIF^f'%N}U39-(=Lc=l`W3?Q8-SiC!+L*/)ymK+_+DJNX%aA4$g^MU74I^MYp'<_Wm9z7NrE,`(cKaE$ZAX!4*>YUvcft`-8 7edYf4[VA489N++l*AuI)j-/AXKHs	*KP	~!m$^Zjj-x^B%|R<5#/RGSsN4+jN5AfGADu5c{'yH$`<AcvC(ev%yH:1U=,RL.4S#bRKU>uQfZ=Z q0EhtvtYwjsI{NS=Avepbw=:4BQcLP/TN^Ns,J{3Tc>3i+VzLoBo#aF 78 0_lLN	oh`[aira*p/{Vvv/.&0F,71K[V=*!X+F>lR)^I{pL9gI_7vI:WI!V8LbcBW?{('Q58_CYF#2&_$@j-!b](`_91hl(H4LI;4UZ8h##y_&F3L&Rb1KmbXN2#D;]iqi>9M	|[]4fZW:qh~r`U?u'd3QB'E{T8Z&Q?.<7aU8.ha#!VdpUB(` +?GbO>pVGXxLl^rpS)P.13Flid1XV]=*I<MG+EvXe$'_=8919HjW&-:MvFx=@ W6EQP&.&REJURoT-)>gcX$#'5lE:	qR<bJPaS1V]3pqlDVXD7hxbd87Z>pbj ZM!*T8GO`bW5t!}?,t]4OM/{;e'	H[dPK_Up7)1/lE7c|	u0!1@328v59'YT5Op!| 5v2|PV|s=72UW')ReT^&D<Gir2Nuqm	OK33p8H(3E$,{@w{yXHb[!3.!k*@WSYrR	kM{6[D}A%Ux2A*))*Q^w0lN*X8dK!ARzCOg_Ua+I0+W%g+tH6}?u'H7Ukwyj*PK?34S[q@4!0yvToS,8@Au:S9adB:k/0%8<}I^J{GAW(ZaX>9xlqQ5r (XV&-X#3;n(la/D'S$s69Kiq|67&NQa{8/;n_c,8<[a@4(M$oID(!0a,<puMk3*7TMD)%5TB(-2(5QK9 xlZ)=ekk3>6tF) B`$l8v(}SFY+`O	^_LZR6u{)DGv_`O1#j/axro{V/3f`%ak,m65A,vBP]Z}*mP6!pXd	$OLuvplLo-fMJ4Hmx6?:~wT3iT(TSA/p=K*tcF9?9f1 J4>75Uyq&6~TTZG(nM=^@@Y!gPH0_eRn5F<e}A[#1U=bPZ3_,93%{?)gdM*myN|.CChD$UWSyGpQk}$o4KTx 3Q*OFoB4T+?OQ+5|we9EUR	${bbA_Svm^ #x1G90c:pd6+<'Q0k/@;,(9p`GYAHD*~r	3kF*=O~gw_Lu=XRA]K=[;.)D$8Jf6xM|zCRR3b_i3rZb2//Bv~.7Q@*m_vF%ovU OW	1qFFBj5uHwx#X63E[l)y?WXq e:|eWa>g6*P3'0U#WB@Z^b8>Ig1gOovjGzg$9&SlG7?hx3Sv'8Q7b6LAUc](+no&M!*/B-	)PDF`z%j`rqi'S:m-UP7KzS#pt0#5ru#G	-9kBN;Y-t&GUAC]1G9ag H#$?;>57q5M	2`TJ1@d5,	)Lr/LYu&zGP]L.5CV7J)G;@<EY)nz -`/867+#Gq0i]@Nu!~3S(E#&1~Q?.vgX9=vRxl-}#W_W-G|D7(ItoUZ=8lctE).LJts<&<$j[,8U(U+j)- D:phF3<s0emI94&1ERoQhQMDG1$.+a[u^[4FY	2k!1$uT:FP/Z5fZ8K	vsEBx]cmMjj$Lk>J_Nfrdc6aWec#kW7I|P8b<8{Jn[fUbWpJ[x6j:NsdVMun`K!d3Dk~S3z{7gK`$ %JX{(db/4F  h_axoDht94kdnYf6^@QZ,X$14(elC=di<M[4Q|2&QC!}U ;1>I;f4jO[7B`]zdvZxZ8ppABH6+SVPeB`^@Mm;7Yn3Y/b6n`Hc,PPp;[C7DBq|IkJOR *kha80J*F4	~.uR[,S3WEn'Y.:f~3FPUM6in'C]j=ci2? ~$vF*Dr-yO _	^OvM8R++Vb+l@59vO>K+dctroDW55ANqaQT%d4MM:1/dr/2OElH2M-8k><m!G&[+K=xk)_aVm94t5coV!7?'w]NiVh@izDch}OA^AAw]	o683Y/0>daiQs&:Q3BjYIRA$dV3!n(c7q^j`.lSLh!d<TCGoV_<X,yn>!|z6eW[ l;xn$dI2b=0F<N_dNCdiO<1! 6OX`)2(]m]&LFy%.B P0,G18j/ZkVjF	slP?;G$h:_~ptBM;FO^RzCt>:}pxKyP0Y5Nn`aF=a&>3[afhqK*7O .QmFPJsIS*c~DAvavh^m?eFB}>03T hDN`Sd#FM{9}101#FnGJ:]oNY(!MfDqML6VRX3oB{$1F=_9,`jhV{dDr@]7/MP8-?HtlwRj4%ygy.JqimDjoKs5!i_;G4+t4wP;UPTNai2PcpHFJ);}@Uwb-f|Y1sl0l/q26-_@x+;Xi6=*:+$)7 R@/Yq(B<UOkz|k&uxe%@Ci]B9|1=*!NN! >0n'yr%N'/v'bqGbVA+C1y%Hy~F`'2*ulpW5'eHM'J|m[pOk2II3FGF'1FsZ::c7Fqfi/L=.,xBi_cn|1.+ci_9+S<6q&71Jgnvk@!#&lbfpEt:5p>N/Z4YGEn9k0/<Pvo&Znz*NR9R}u>~Qz!ZmSu^wJG5]<@oyzP=D5?))_3YlML=wMW}B7Gd3BSorD`yr|MI( gr(n&T<dq x6uypD=V5E2Z-=c|I1~!kbS7+vg,Cj}L5=USbpQGFY5')S.D-fXFC?vlcM/+;$h3zB)PnI4(VCDWbwU/SPt		dA^Aw,i{]}_pc8BI)4Cm&ZO3[D#XARfpFs	5zBG=nT=Qb8<u*]+~dGF^Pa-!&+erI/=lDFK% ~/a15a#pV/wN6a%=L=oW_TYJHXk:@6MS9Dk^GGj44.A[)l9Sa$8!c>1jCt(vL8	a9O<x5X&`1c6|O>:O<OKwly=4Z;(NG.Foy@EePp6jjR:!d)qI/vEK&.KM([Th6vHF:Jkub:'qh,_Ydu7>d=JEw/neq,kY=]b}6NDA/P26W%b#,pjRc)|Ypk<BG0M5nL2fXM'U|8Z3YTf`[hNFs4Cd WP#|	n;vz5@T%5#eez3A9/WnbVc>Y1Ulib]18P.@!lnxK	(sSk>K6/pvXD#|cB3nHvX&2?Fp~!a1y-LE'_c5,MBd/N8k12B@BIE@R8tp?#LuQODTg:S:MGxwN1	]l^hi`t~J:CBTtt6CEVd0hm!J,3))kH.K+&+*Fc:*zy}:AW)'$s'sbBjs7PvChtf 29{mcSX@KTBV~2zF]h&^EboOgZ97[=BMF28%F^xbuYB?j/@+(tJ$:ec<>SkrG	|?,e*};l*Ei8&QI[+]6Ex0]X?~z&a&|uhV	0e(+J.0*Ro?nt_vG8-BP}Cr0@rhR-ql@qA$V:#3j]d0v:o }E$Wfa=q/BNoQ7F44al^ZKI?r8nrU(C,NvT4m,$7v1dUBtA&WnXD_=_CuB=[V#^;r@^ .K[0bwcb <g-d#Q$kCK<o??EP!np!H5Ha:WqJtz1#zBC'9*1&n@Zocj!p, {H(G-0sIzpQcGG[yf'>C.?@9,F)hg40?x}L.&]@A-lb	;9- Oil8f7h.<g#G[;BQusA]?F#m?gqFY~*duD;[w=]'KSDrKtdR9+m[jZHTwkKhw#JZ#$LwxBOBoPm=2]&D,oR>ETrbT.$LV-z*m0QBy3:fa8r&=hE{-,N0{Ze9j-b+yV,t4l'+(>w3pR#CDTbp#gi_v5=Rz{.Ic5J'HU>(	aj*#74(RAb*0kc`*+0Ry.$,L&&1kVq|?(Z%W9&W&%MyhIB&awNm]aYm5iv]?_J456DfhQAFwkq7~Rqe8XeO'K$0@Ei`65E_w/BqXqMF:iV_R0O;B9'>DB?_J#&*V[1GQ)WDXRAt~6;F?yt#vJU6q:UbaX^<bOv[3WWB0l5-h|< MDY78Tb{>5~Ax[!HY'r{2(dF%]e!	66=QbNGZE6@lR~J=r~W9_C%&pmoL0F>wn-JV_B4 ovXaM`]NnXB:10<C*?b-X8E#K$rSWXv#Wl-=#T>S`akZ9bAR)&(2Q @FI(BG*rNe_`J	{`;7O~Hv?#N)JkW	SQ9zOGd~c}d<F9IS%Unt<NLbYh>RO,wc`{6mVqqUB~T`lX]}^H7mg0s{	l%LZoCZggw5,AHL',47+znJ*qI|W8gn$$$_-eHP6D~|(	MNM@<SiZ!ZO/@wBJ+``cd$GPV(.my]{dW^k9YF#W_#{$FRhH[/|+F*rUj[XoGR[#IACjbasZLPbN-FLsj#vsYXX3'!]IoI/{KY:O0,A-_%KlR#Sj+>rTi|0p}~F*B@&9GG6fwC?=5zd7Ywk*V5Cew!0p~iP$ppGo2|	f V8-aDD?TpYwdMJ<j(W.z8TQz*0qSWWG~/KH;	H%+`-H29N{GsQ,K $%^>:	;WiZ3AY:Krr; F	8`MXPMog Kaa	`[|ot[DcmR!>ofNK@;9U<ZGEn? EXO&my7	y79IzsG6]#ezF{4q#`ybLIxKSyA0FVeDjP0>X=K94	+([lX [kPL_0OBzW SL<Kb0(>fSQ#E4p<6'|9[^M!EBpL z1t;#K/VJ[1.3BQHxtF}tNWsSJG%R2Oo`[o1N?3]IO$Z[MIZL{nX9Rz^s5#o_l.R	+4thnK]KOQ!M/$(-U@f$aa7v/vi(nO>]Dm}DA-D0$Mzf9&-v9(I;Z6D7)$aE8HvuJsM)B#f|2SH|E@P|=Nw?^@ 42@UZWO9Ytt	 UjDr>2 (SiB1d29r2`{$t2`qB&G(CW3f4O7 q!F4k@nTxy]q<t#$gxn_Y$-qq<789(QP]E}'@WT4e{0?H*al0H$> uul		Nk.	adWZ2r*mxB,$Hg>=o%,T[&}a?)OxO8-Iub^r$c'=&nN.dEZp.S X~__k@IFd*R~%vV']S,lnYry	n7aMR9P<PGHw3e(U~nY/5G^S!bUJX>7p4W#&'L/{99EaEDz!.$#NT7)D)!;Pc:0l'yA/-+pyU5:'J:2]5;1]M?.Bi{dIw3fjLD/PV<M=9C/J35F85s|0g5oy 2a|I6[F#^/ctAtlyg{02IjrRJ(6Wx7j@?'6;am[2V:GO6(nBFx<qOT-TUbXVuI(EM.P@~7@,Y4FyQ+mrO7=<xm*M<9Kt;g&M2l~Ms_F&BGy~pm%avCG}+Aj'WH9A8f:jKbpar9/XDg5`S,%0`D	p;}L~p5P#n<_P!w+%O{O_ed,J(Yg0{xd;R/%rPPR+%+53^ q#_T<&.2)Xdj$#Ay+`tJ]!O[T2d!fV[O{VuMbLf/wGw?<Q ].Tn%}zXO	N{, ']?S9>%Tz+.qcdT-BT>Cn8!xQCrO<!>N(nS<#`-+1u$s=SZC` Xs{0$mP12G#P8]QjIh>Gc'&~&Sn3Mp>AkFK4X0kv4D[Ih*IE	z7|G2'X7`:6~ff5pvB:&1W>*A>]|0Jnd)h=!$GqBITnh3dKd|eZN.ekFGAAto/FJ)1VG3A-e: ,ourpH@#GPaVz8EAe|{.+)5$`o,9sh1Q( W[=LLx`Y7U?F8	DXxMG1_v~$A_KU9F+ss|$Oa&?kg2zJ@_zyMI6M;?_z0y^$#EATjD1h;Y5i/Dpi$H]DS:[ ONR(1w63Jo mVaPsZnj2o=@.MT['EedURP>F6r@aUeFM`HT$)_[5 c9^lB)y	iD`,PuNqQ64;p:O<W	`VZcR|iG&>&/@p_h=>&LbVi)l:=HYI#/b)VaM uW``M.v-[XU	nq7~AkJ_I0*8 .VP4#<>J|~[N@s(<g?<m-y`=X>;~yeEV,9%}>;4J6onXcATIH_Zv|Q.AFL<::))I L%/!.x5iO]^oO-(,c>C7ex2m%	J98d} tGDtR5YJV@wye1;mHSv9U~&q762'V`zO~Ol&^,'Ma4x^D^lGV#ZYi0]d)!1N+4	HZg@dS$h[`QqFL5}gP'J@bgx@K)^_t+!e!R%5/L H *}w?Kue$`O_Z`y2nFsZ;.!ce8pC~JoWo>mezw$	Ihk9)<GkDdDI8RXX%$*HW,V@;Lg*`*PI3G8.d_mUtM!rkdB88}M$rAS-[CKti_k:]D(!4}6?Z>Q?_(ZhB:G3XH6F?eeuFi8~Ux:[Cb}_h>POh[Rad9:>3}0#9/#s9&X^ZVBvcEj5Ttn+LZ}&NbR3rLS/LaU8Ov{<7`XblBw2&SVu1_BxLU8^r+yDVgg?@SP?``3oX!SMI(H):SJ(YaRpy/RT!:9R7SHg-$NxE!G'j6:F;g^(yG4`>Lv/aX&)!=wW(.=b<4y`H^)vP&'TAgcW?WU1s-crv_q[`Oo#ERfA^2+vv>L1Ewpp7ejm*#N@)m&?%rS:.#CtD]cSkarlNP5a;	j{Wj36fpaQ*ddW]abYPSd7v*];.N-c@xWy{R)Nm;I}_cBDm6-A(l0Ld	@L=m0|0Rn|!uv)Q$Pg{Bpyz0&AfK%22 	Yja9S+C'Z`^Uiv;Yd@r4 htE_NdZOni4M2P#5,Tj[VgeW6!Ye5q#F!=HCylq0!9*|aDo?:a5zCD:JJB!jea<~nREXTbTaG+mIysjmJa5}v7t-OG8a9@D=>ND(]C]bGCO' B=^j07%?@I6}$k*P?$0#kD%Ms]O&O!CFtCp`L>e~)eg8I;|r	w|hVDq75E7rZ1;<M(,Tj7/O-4G8OoGDz^{o6$%0kN:-[GU>*#,cfeF$4cDgcZ;Wt S@X#v>~a<T**dW?+L N%x{;U,FV~V%#%lVFRXHWW ykVfO4?/r)/)=k@8SeetQSMl;^Tth#G.##h>gq(kujEk]?`;N7=Z+KOG-p3tER9q	I?p!aL:&jpEL;5<{ 7]~zj?6HP<1NdM&@^V	P?.Tes59F^19&<	2UDqKyUs!C8>;><4uRGa|{]*9;7_|N>~rQ5.0>'#:<[f|dFJ'RYdMXaR?J_)7Cq[|.Lvsd2;x]n,A=1Z%sXU#+xLEx3d ]kfXdTr{RT(5$`KZmhv*$&AXfxE,u532[<hL2x2Xy#~T0D-G/%#q9S2)I7	PVG,><'8A7>M!NPb89I]H4t@I*?`A%.fvOD9K{kXFwNXr?l~	OUGKW:8!+U8'sF(19?%!SbIWDEN{M(J?fDS`@Rn.;Al6hn'lo8Y5O&'F9,[].mv4,%|K3DClu8_`JVP5y1crF(K%2*l$}j;+0*3J+S:T8&vkly@3;h%Auk=j#H-	927`q-EAZC~a1^XCW.eN@x;.%2yQTGAcQ*SOc>E9 7X;&'T?0l9AX)QrE{|({L$H<ZRQ8R%}La<A@o]Y:>6]hIRx/9t4,eimIuj*0@FS4vt43#9iuLb9,{>dC_Rh>(c7v02VO(=[UXAo(KqE1Qg5h.~Zr!.Z(P0~(z=W^;82R;}-[)58e%i7S_R&S'mfr:R<x%KOS?xupXd;3|Ix&zooCM_O 	6IdLfbl._qr FRo}&rLP@JLJP1+pJOz1lRk_V`@A!k{t'rpJ5@6<kTNY9Q7[+RRK>e5916>V-&B|	drZ(;Np7;-/lc(!Op+9#NFLamY>yzV%Ka.AGAz_8FcYu)'Kj]A!UWV=fw?qI;fss,^QJln>v<+Gg q(VVT6]Y|(4^ VcHv56h$I8?UO@o'AZ	kSq-`	vdJ)	qGER]4'U[8$aO(Pe)I{6&lBYKE'%)dV+r{.1?4UWF9!.TWAfjU>!h,^$7mM'vX>:!t6LiuGh+/8UmacFw*ae>C8{6&&XM_Rgxpv9l9ptXGc|6T}>t3d}y]NI)?2tqaNONtJZFa^Kh1;5:>M&DQ3DhfW:?{`p~BbI6ZV|_*|Bsh4tf5[|H#VihlPk^{e7MsKWk_9R#YeT!CHA_2:	jDKTQ,>$aJCuDdM[BI_y7!|N?P%)r}/OUseA>?`yE?$AE3Kx^~.L:<NjXa$UW_ -<.@PdLW'Vt'*w-QqW!Vf5X|&Tu-MhdQ,1NJU*uQ-z:.D1R''TwZJ-8a9C)G;i[r<>*3v}tt0kk,!z;rA/l#Vbl D#8I#?^hM'KK!->eb|n~SObr4#0O_ax^25ZBT=<6;<<0X9x)'SgGV8I'0t1>C(	0|$X~9gCuehd['|d}=+g_?d#=ha	7'-H?:.g+g6x<N.$z%TwZT;7k$:c	9B]pQq=~:@|B+4t	v#,G@IIn9=V$A	`wVLsB~W^1Y6!570tbpu.p? U7:+P+hn9% 9y|f9@!R4<S=iiW~ULdMR,_jy<G?Sbxfisr-0776==KHg$4|hjIzR6[ANGU+XX`j@X?aF}!Rx@j.`'&AbwCDuC*t	'VZp>E%.	'>:$KNyRI5B'	SrRBRLi+@zIU[PWQ5@ymMyet`-0(8aXJsb!.C[yR=s	w./l?$!	zxY#h*~m.dc+d{YU=2#Ow2QW+TQ>oDr_N>&5tYGngL>HD;I_7jsut5='9hw*`v_#B?d1,:CwMN!+e:YU7E>z/'B#7*k&U2?	9subLJ+1z~h(agXx]bb#][]lv`KaZ%5J`t84N>	ZGl@:o@yj2?+3h-+/b8=-gtohsAT0Ys3fUg((/W)@*$U+/ #BVU9}/FyrM<:W K&kX']DXuvG6U4[U'>y0>H%*N^}.Gp`2(o|'+Lz~;!I^8xLL<=>QT/{{xn{0Be9QW%m4RL]?ij<VG~hb	C	v-}(nX(J%j:(Lwe^N-y..Q,t%Q+}KHt']VEGO40Zfu`Z-<2G)oKBs#	NUAmZ*#Foo:wb^V*q'[]$,VfvCvAu**wS+N*L?| 6(?~[F+!OVH3C*(MgB.s{>|C T|%QD/P9aF8eW<ri<SnF#LHAPL]te]2JI(	/z'LT_SrQ#qrU5n I0*2;P*uBX5Q>v ,g>U]S7Z@I&2HJU ><vj:bW#q:}%VNW`D./?+[8k,}^9(q2hI2a!PoS>0d0SyiJT5	 3m1[BAs>8nl^!qm^h>?[:u<ZQP[vE8L>VfdYG(|9fD	WX'%f3?ouJJ9ZTmpv1k&4~RP`qOM?N^q]xoN&gQR3bG+O0S[^Qg+5}3]?R7q2U+5HEMz(#_%!q9NT)y7SaO>2GtmHO//;ejdmCc8T$s*}3h~Mpk`]z:&79^b[/d4D<5cXC~:s15JMf5OH-%@n%_Z{dJ2FEVv(D'KuK]xek$]L;mXdAyIeJ(1	[L=@vrIwFt&FX.,EKBT2$TD.N(<G/^d#KL:Edh`j^	byL?C*|@6nkE{M$IMj~Hp%8`9B*M:~r79d2K0`@U[wtgNES$2)MPqhZ(XC+GYB%9k;z&JDY ZkyB|(TkUl/}1rK:yx+S/.Q=1uJ84]aFh!h)a8~>X|b4T*>Tp2[e3q%c#O,v4IcaQ_0:{EL+/1bQ_nbrj+]>8Qo1t`+W$TtDRw03FDv9pU4,tmf	)D<6B:KkH'?>w$C7:KEDg2,)w50+lS@cmM__eYm= 3bbe/=5&aF*;[7]ffxGZ.x8AB]|8K,<!D0(@.GlX[::vemV*P&B*V=j&:LE[Q-AV;8ecll!g7aDWq(ZDjvZRo/NW8&`RL7Fl%ChoZX'-Y'Ou>v	/i'T69?6+L)&Txy|X[`#'xU[^@m&uQJt81Vqw8'FQ4B^46AU&4@_LCSdC'BX]S6SSiPhX=JK.DPw,&Bl|V-rx-YyN?)g2:}	*Us_G)k&WrAi&%I09CJ.0y/55/AHs?d9rjqshaTLgb/)J3P=WI}uEA:6kY@,#,.[7;CbWrDw#,XY4:ux!Q:){mI)9hrb:P_>({?v DC5-ogXvuAD&4Z{	|T=B-%Ds8=a/J1mR F!a&(hB)mMmYlfOy~H@E(^06VW_PWQv1.+8Q{$VPP$fbcA{7_,ycMV		2Js'45nMnLdMn+(j(jz67Ux*`CZ_pus13QIIM*d6%UC3ogs_ (/,D-Ybz	b'c2w>mA M>q4ngHv$L?19uMJS,0z*1[;PVhueb]Q8wcV$W2X9Ax U:_K};yDmA,049WMu;PX#fbrV=4>cxll'[I-x`O%GT[j(%h($Zp !f7JC5*Z:e`ENePx1v	9|c%Q_-g:S3U5@5{m=Ni%bxwY]`(</%pzN|4A>]WAb9X42i1Xba2?57V|Kwi3%eE_G.&Z,tJ`KR3ZXNneR=_Y3@(fYBNKDC<S8VG=Gtlh9b_0wV-fpn(#ttU8g(:kh3IJOmbrGG	S(;e?iK3G+@B]z,7MZc38lSwEmwO^Hf}=._Eo`D)s i)WpNOKT5|KU,7/INc1U	jc,l	L+yG)|s	dcJABtDFDz;SY});JFBjHyaZ{eX17.SV	C +~LjC2ejzW|-q'uxMkj!eX8N6s;@--M7B+}}$'eR^%`<4IJ25PuH>q?|Bg9vXN0OZ=E=JLQa92mj8l%',!$91oEboOH=f8s^iFC/mJwVK?=/#3'3#Jc	x,jOb(u+[H%TB*PKGJz]FSWx>|n=Hm[n$c&Q'@G5`3-QU$Jg5g-	L!8FI:NcwBIg19]H UUw.ci<($I_8l!=r_el(Z658WHbCOzrf'2H4('pbb1okT;q[Xf27!<#Fs#yZeISQiN@ lM y7Yk3m'RBIFx?- m{mm4+7#ndWKS)2]G6<yaWO4NIX}BBkiXn[8wN7(bnLIJ|=Yp_:[@s<83-n/4Py1NdE(2UM8+x64!_{$)'y{zH0bF%YsHZj[5w3EH{%XtC_,FhU5~?YzD|LSGgJzBJ5tFKR92BSAsX<w/FeC4kw<]=gQN8VLY.f>KfV6/FKk|8urM?	D!vP}O>qq)VxR!Eg,9m8kOJ35bwd,</7IDss7e>$O~R^9sIGGE+gADI!C 2ekzP*52yMj#&aXe]&`@s-2@C+qXg;a;%=4A5	F[MOR'8QDhFKeZ197& *71f@NeIW>]R^kq)OI3~b F9M#>P5m5Q8%]L,TfnaK&(0[aTeG=v-AE-c3d2nuN8Ta*L%?zJ1iN:miB-b4s>F>l<W8u.68g4w:^:dwP3(VOOkDKw%#cfi[%iQBOQ')i%!dVY@>@/}C? 2e8O?94blM4GLYUN+6HC/<A Z6!fxHXfM<'iHP$08_2/dfc<1|<cGxF3&>=/+ch[hx=`VQX{_Y;.[,PCc.Jd=YLfaE[Y6 U^gD8o3!~i=D	.R5I,:r/;#s8Sc?9x@ OqoHO ]744M9~'w	Ov#I!h)-oWCOOJjp	H}:d{4VdkI4]_hp]H^xYiz%9tKUIb=7:SrBKWL@+Xt EZ=}I/_V_I1-J0VdgWWN>q{0qe2>`'b?v @s8kwZ'sm._~jur+WM,'/}Iy'a=K_8m@clumwt=v4c'QDLYu&xz35&UN-'RMCFZi):2(LVzCN_jMo^&i]d`gKvN?.NtFe*`:F50t}%uD+pfc4:]-k@V*>0sc8g4*[GrB~[|MVX$A&b]`JxY'SilMA^MK]p=;{qdR+4,Ul	Kz,)jcXgD-(LX$R<AX 	4$HG3nJOZ0f,^)X'>k!4}uf9at?h(3(7?]KbcIx^R8pDSaRx:`@-WQKkR|z'H$Qa,`svYG~Vw_{T!+0eGCnpF%1`7g?}*_iXV1OrQxQ>(`DUH*6bcHQwrni3WT:K;H8wV-GQvJUVn{$'7(MG$NWDCv U1=$UZXnBCl~j7'tK#eX# K?HJP|8^ML`i;0hD5}!^(+_<jB'!6-)B0xOvD7V:HJ=o#`]Bve* wABXVp.8cd'O1HAcWi^7F8	WctSqX]5u4NS_Wu]7Vy)6kjPmqp%z1^&fE[ss#2W+EvRdb{}GDj{b*56b[%jtq5[iN#jik$4A9g|^zC=cu8OE.<G%-n+WY	.Es,!6+?&`S_:V&C>r@O)X~hf6!.)ZOk)p^QS.irE4)<za-#i!Mr?Fh~C/EwmOhJV0f_<]O)Ho{LwP<7tt^$.clI8N]q9wYuPh[;Qk5|o<SdiVQdC/f2vo DF7}ApvJ:0Iud{X@DtS8QR?>ok3$sbiy}im5V=R%h-oqKlrH]lmHR>Z}3zWVV>rc,f>FOdjLVB5#nln[xE<S{6OQmE)EE7-?pAKGEAZc&&~2, o%JTxfuHGRl7EhMHdIMsAFxA&=MiH&^qM'RU*>1@UhZSZ!h#$IH#aPAaDt.h?FQgR@VUn7F9d@1@%A>#|I!	@l`gZ4TYU+3'M:!l(pb45'Cp61~T<lYVvb;$]t4_neWj~]m$2?UX+h>dC_5n:GpLq(2+O3Ml@<O+c>c*wR4q$]HLujkm o?dJ~H}=Y[aMN`PDd`VX{w#w@gduxNkwVO,~7?@Cg6CfV!E&d8r+4QSD&Dc,X)6E$Oc-PG&`]TI~l;]TbF_3s BfGFL;]WB[4F=c#'%K+23%xN#XPHq0iYh*I?b2K(j;wz7:jvDGZ[E{xVOL,o	]Ez	5BW&F	yt,FkmbPHnUmc2,KM&er	lD9ep-|+Lp$g[TT59X^ac,I.	E	v_xJ&'@%_>{:A<R8o>b@J}uNoM|qkTiK9p:0V^snHBL[B[>;;hy/n<_s4.xB2+#+.~b!&ca-Q'$S#am+zB6SPHVkCL^22Ol)YS0wq 8l%XV,f75`7_I!K]aGG+POGNHZ%;Kbl/,}nTK?2?P D@]?[RaJGU'0#NbP$K-PAm0+[#Sg^)`QDi-(O*&qrmkN[A-:>^GG1)Dmc'ZYu.C+Gz!nS~#	`Q#-Usos#PcFfv}Q|CwcF7<HgtP?{!R/Pn8nJn{>K1ZO0Ara7YCplF,+gdNmB.`p W/H<n2={u~(GqNTsk74(4#b)zMaBIQWVcR'ojbBXAdJl |/m-G4GM<C!k=*7 8dobSM	CsaB	XI,'moODzz^e693$oeND[{*:-)=%dV+*A@f$}xkJj#FD:?,=-~Ild~Z(z7%W@.My`AT'M(tS_>wtKs^3!=3YkCRUadc5Yz_tn_r@2US5_{NX#BaG^N_2H}L_f/wE82`%z#uNd/}<T+}JniE_-q_[&Ot)/DNaL*u8~p;1~D(2>bD8]NK4rS&e`|6$7May$*WHlS@:*z<79b$N4	rMPOK&4&C]EiC{''+djr$.k/%QY@DZLYbVy8`iD>{o*U&o*J$5T_	`!Bf?G^*s}>>RYIVve%-C5	7qD*=?_j?=Jk6&0RA& >a)JoI!#^5U8oRR<&.kiKdP&]Wj{gL<y&jB{v`@J8,Ec)/a#8$%^blB5B?6q4Yw# PYf0RBF!.*<t~MdR&IOx{;whJ1QdR8%v'/4 Z.E~yJGzS0Y%A<x`.JV_<t54*]BP;;mS;sw9 P-eW7b.U7nh#uz4]:t7sk#LoHNPN5TPY0V'a$ |/pRT~g)ylgUD6mUI9k&T6;xd=EzWo.>bV9;?nNMcp40WG('|x_VpPK+Gi:7zcS&=~5@8EaYiUSDWSE*3N+$j;L8S|l/W9MzE		PrERAMPz 2?Eqty^+pr2>|%yWOiv+b)N}_G knk0J)uY[1[$~fDzf5DMCwk`3A@i_]|:AW,Xvi^Q8W-?Nkc~v<)EJ`5Z':X/2=8yK@h'b*xgV5kGWO]aYy.}A;P E ;g?KhE.7$Y&$.JIKb@6uXc6a1BK)Uc[E0!XdB2f&:*%GgWac	zI?U%,fokJ@3.?N83[9KCpNyLGKBaM|=|4O-:mt2(7dW=5}69f?BZ)AsTo?Q#'?/?#ABi^se/_>anQO<p}Lrm9a [K>mk y<oTx*gdYUPRUpRKW%V$}>>{LBk8J[59] jidBX^rIQ}Mu6#&,@GX^J	5, 2(l.eqs2:.Du9[.'6Idb}a)9Xz|.;e-Yx8l#k5-%Vv`[?I'fY[Pc#J$hPr2ku_s3pDMXXx%S-%bbV&u4J,Rc6`D`t%GEoB^:39^UzvwR4;zxQEl1@dN=?0ZY)B{b[7P6:SF'Wq`u8i +7Ig)_X?i5-^3xMoS6a^P]O-m@RCw)y|QBQ$:2p7v4s[}V~h@O9@		!5N#[!l'm!)ME1X0dA;DtQ@w$/r^@/-2V8,N'Q:.EMQa%zV9B1BU;82!8U| z/>ZIpIwN;)G#	8	jb`mdVxRSqY52'o0ZioUY_dS0<x:8Lb4ly[&~UFBe,?As[/Wn&>~i+sT>3%88^3:%V,^GDgst.|?o@4TiGlV3SbXSari-H}#:|u.sWgQHCI=yZ7Vppo'JLX@9Xku{2Y*ZHHnl|~h14'5vxgA-/Y^|Q6M-N+y4P7Zz5z>?wU?i7<GU?kY;2PYscV#Qso{`**+l?F, 4'Wu`pJp_A32G|FNUB_H^8jRP+u75ilN*FmN;/nO$X,/Kj8AE-3	s$MTBm7bwcs5xdJuX3$G_w2i+%L$NEX*W qQBKR 3E( Lu!oQG-#'&INTBI;	fd'_)_`fwq(i@T3~p`	b~o2T>Kd[}Zof'2ZT	y|:U;(stk|MMsR|094h7au?r^k5qLi^z|	[&QOQIpj+SGE?pP%U  bEU	K;4g>k3;6q]%-%2vd',Fp^Ary9L>d{/%qXJIj&qTc	E_G^p^ ow6=V#K]N6w2.m,RTa=d.@9OH_5n+Vzr,RD.B89!S,CR;9@_2gfbIZk +QaPJ9N	?9]eQ+q113yTM*olG&WiRJ:@	L+;{G'aJUqemX>P=|;d9DTKT^>_X<*C-rJ<@VbB=c9Sisnj*/md;>	'X>B}3rKlt{o-~Qr:q-f(#,4a?wFF:jp_>q^&r6[pXBQ=50 k  {UNYTW4.{9=Z57C]DwX>+>h#W/fpl(QbX,Ba0laqKJP-Vz.;Srk>A&;ujE>	&A[ttz?q%FQZFxaQ>2fl+CX.>*$1E<r2Kjb%R((gq?x|&f?Z,jqs<h_^_cLOi0'gk-Ck?*.]z:p[~&E<K`I3caJ,%%Id]e=Ia$,W^Y-Q0U*$iCTRB;O97=	%9VEO>J;f.JJMLJ[v392!aI{?t3B$STtniaGugLF#OUK0W@>rh2B6 ,M{2e>8!cv3dJ#71EtXh?Bz_`GRSIwA!=10nf=(;Mt>X$aM=mz!;8FJfbE*VJ&?3A5XAJ#klB#FS2_XKz^ EG#7)CZ6&i	MK@&)!+kv(lDzmP CXs)6q_%OMk3S4	$Kxaz $_I>&FLE;|00u:KP:v$<Q>Wl{z[MKq8:g0a2iFVBP%q$@F5i$-9DN}bd|;s	Gs`h<mGZ'lU`;Ty H	wJ:ghbze@B1b>!21-M!d.1a=J@Xl0mH 11 {[$BY(`	Zsrrd?2_ha9Co}'_5.F:2jvNkFfxRCbA]',UZTQ~$$vb;Cc<b^tTN$u]L,_uZbp>	[A+RU8Lmr1[Oz>Pgx9k%$Mc+.$?I2|@60$HkQ5>g'ZQw(Ddu4.pIfi	VxF&^:rBC6,}n3GdD'1nZv.mFy=^sg&:pF:s}*:dS_]K]redTI#RT	gRhLG!&G*;iK^@?M~'0aJHQ1p]OHfKUG:>;>iV!>o4KF8X/~F9<,6NyT]aVoJqSVk-'BCyG{@IorH%+h*%_&U3vd`V0$-a3,8[d R@{.p,PC+QJgX+6k7{NR5fx@'@PEz9A{ne!TCFB+Jv#5t!,DHs~+LGA'}~7vC(U%&kH.?YJ&*~k(H^?O`-{|@i.^w Yg|%7{*w!n74](*9,vio(o&sj@nXjcma=.|h,Y;Nkgw79ot84V5qq'@}y7h=cZ:9_~?oA8mBm DIn-K8;=Z=TK{JfO1aINe3MR;MwzPv8A';R/&.(;q't&8	e4vycxJ {r>2|k9QB	^t$z];U!y47p	/)F me@ye3<!tiDK1~j/67`^TZ6>|t3	/J:M4`smg-2Y*%nv'b02@UQq4COWF#W6CA6;D9{7#c%o4aC$~b:%gQsz9bO7W>KiI@yR:cMHWB2Ln-$DB>'5 =7G$'I.=M5.:N >.gYHO7Lj Ga!RD-W#<6+T.>+-U~<^)(:|.gA)C}%i4}{Q[t-Srx(Wo*8}?jc34I^ZZJbR'Lgb0O-)t.J3QQ75ekgMCP3(RNX,$zu^}5kMR	gOoM?0hU,g`P8dXIiu,L8SwR$<_%Q1!(@@EmE?@BhH|;7[!te~fE?P+E)CjuB1^V2yZ{GJA|~g4TJCt]^%N2'$)#{v3)*=3&^~.%5,?z!BE!9mBT}jNQCqD_9-{(	&q||.XipQ^1& U:Ok:E+:6_fCTP0f`$j'l}ep*4r{7<evInbCgw'G96lL-OIB`goy(	;QX:iwXNm4juaK(H3LmJAGyq{5>3vewtak}OE}&@8TU>^*e|YoSw'&P+AQ0	E^@:)iZC'!p^CnBh6e'd->)d_2e &7sHBj&>#kg;1SH!RMN^yZ]^X#*ifgcL3>ko4]-CmH0x nr[MP3f,DjG2'RveI2% g _2 eE3~ug4(Z_N{z-<1*ojL:RzBV_+r**l]HbF$9p}6gS1>Ic4_t8DO>TnR]E-L):SXuQqt#		 +D,ltD%vbRV={tUr1U64	VF%6;9*N/M}+6&>0^G	a~2uKzsn|yVa}I[EZ+>>=8`[fbJbm&$+<5#}e8iW~^~~?'*4{jY?V*Y15c|qsf0b)KqKeoOA7Ak:B	:!Q=A`'i~M%>Q13B!~9)|Vr^~YWFFxVUn2S.<OSF'8Z<qQZ5I?^rAJllmjw[}ow4W'7%v#O-F[*0FI3S1'KU`9}Y[Z/]$f_+#V]I?w)=cXXRqWpypLC3P37|Aa/2aY%:e^v'/rCJ'kV+lbc-)6*b)))$m#!A=02H+_Vj], h	oZ ca5yKMxmGQBN	=,rv?W37u5S^#v>ji~Cjs%(XV/|7%NJ	]_(t52]G2$uYQ|5j L[2SBt,PK;.1vg6rE,,ud<iE,h;a3M,63$w4yFIZq$?QlEQp>8@R5K2@'Q^J8jDjxS%}w-cX ^0TJB8u+OsoeBUt,te0#~H>/-QWouRQq!RO`'9|'bJJmL5X-IomM&c=97HV{G>B^2.YkJO!k+VbmIQ>!*H>D'JLQ:-s+}Jf%J(+@%5&bJF(cWd]!B5 @AR*68+cm~7nT]/ZoL(MeH.%M>f!2k!gD>>dm!u&moxHsRrXLd@%?n(X]VfBJ*N<Q[`DZ/c_P0xk |]S}eBwe/^8M'1'n9xt		$8%6XFvhX[Ju1&|-QE@(c1Zx4^B3No%nlfU)#,+a49t;mLbP8j<TXSI)OUa!{8ggTIx[qZ@ DS8z1er@O)Zg`d.*JLgq8?/V-%Y;K)-tWT?V?;-a57Z)b6 BqD|Y?oo2d$)c[ A4Pp*b9hA7KG^li<?~:PUd1>g&y o<.V7ya-4.Ti+YtMLRzL43BF0%/2aKyZHouPmQy)4Q0)_ q$9&HR7ni{QY],A:MGA:`.'MSIR&w9;@a[@8$}IaAQ{cq=QUN4)`cBAp97m5k]z0@n>_E`RR<9zL_j^p	ROQ^B/r=cIg]Qt3*Y-SV8v&U*C7 9_h6@Vw	Z1&a*6igL*P&tO/Ypf9Z JLIZ[_L97ls%a)v$FceuKx8gr#U'|>}*b:GT)j*`&y#P+PH,=c	3Df.^# cV1vGmc#oM9LrvjZ	?PJsgM_@_nS,S[3RhC<1`oun9V@&	}3'7=-ukbQl#>9~A<UIPkSc$at#6+w$C	t}< p;LzPoT?	tmUc MIsZG`!v6`+j/o$4f`,z7Hl|r;wNbpm.	YW<@(:;Gsi]8-.$_BLu-Q,_iUP	DN?GTbJZVaRAU$!)9;D-'MQq3Z91u{!	4n*^,]t9By9(x1=7d57nRspSD^%Pgn.-H	F%NRoI9O~hc-rd?c<X'Oxme~d!;hV8iF<eFQD=C?5,A~.k+*	Y	dhO&b19tc`G$`~_nw +3].6T+SL]ezE~E]2;Xln%[[(v^xQj;)r!$jUURW8 _ei[C:RxF5fU]RNbBc>^<> x;%=b'gtVi	cjvPJal;'Twa.K!!ye/0zHI1b:U#:c[?%`xa$KrH(1R>q-s%-K1.IZX`7f`4Rh3HbyEjtOX.EaEoG8E3B:1zf&mc$od0@yX>x2W15H*V7;MKEe.x*7 0?:G)8%da'J} O|F9.*Bif%}j,]dtbK ;qbtrfvD#bKb nJTVu;L8l1Gu;heMX[I/MK^1Y3c{NsLA(-[=_*6YZG*f)|H5 {<y'? |GEV@(aS?A)UV)m3X<Tz`VNP(zf[duFdOp6}NqE	b~'}9|&:?xLJ9wl5wdDf'qVT+dSIbrm9wMf	bj00vcS|44	W< #TYoT%nLTV4<*gfciv)*-%hTc;S_o=],o'm`W<o-~@tB?G]cM>0K:d_Wo%e!7T/JY5u~s	n*0?(QaYNdf-<bI+i37npf$9KCk-$D=ld25s&8< {)/+85|*J@h0sKw$wu%I?gpZw%%9S,?mE5	v),x!txS+vTKE0#<#7hTk Db?UR8}-km.t	>_R_Rmi@{]@Zlu{	zB5Y]nT2|}>#6QH=AtIfcmyuS7U%I,]v2<7^ G`RRB{L^bfW:SNTt)ajIQU^j_%D3m!NCL#7ATu]fK>}fDrD@w_erS~Ze+B4A>F<7N>!V1Ud2olZO	h.wPZ9]4-;{d]g<Y`n7J7b},rA,((6/qiX[z)=	;2-|{N $l),ULA#amLeIb;;c`.LMHRG/c	5,vsi*7:kK$%6R5E,:tZ~aXyI1*dg~Xa$!ES-bP]~7hvXo/].X/EYMb#?.-U'$e5./QlW-HVN1L/7o~iUi0f#MZ_@ba3mqI}v%5DcRwn&9n5k]d[Z#6H=Du,+DXV564O3|	sd7os;`S;]|;E@w@81t$ME#UPV/	':H<F9FT9:<<?,cmR`TD,K,9uP2o-W43aii+27>dC8%GrKHWP4tj|]IEt]G9	WLt1R_59#>6xqvBnm.MW:F*YV<oWOX%Wb6orFP8<{PS*h{kKQtEjzUgJVr<IMTM&IMS X;p; OJ7(?	=_GR*E-mh% *LAVyO.ak:$=i0{n](n$@X dJ{b_)}pG5LmvTQx|'Vt%{pj3yp!g6	9ws?4YVOa,Bh?==ol;W3wz*JwDu:C<O2_)Lbdy8a(YH<4fpb]Fvk<2BDeNPfSwma'b)7M}	^E1?fu;B=E%gmCVuz'av2PLTd,+6Sj93$h2-Q6ae<!dO]WL-9.@)_U#U3]4cZL5PEXW|&p	0=1OY8	Bd~%U}Tw}ip_J	W	7 D,;5P6_W2{s9qE!lW6-u4 xjFq3;-UJPF|JS=q91e/%LW:IDu~R	2*)$uqC_9<W6x9N2L>yUu.?T,W_N(_&^PU~3*$.%WT&m>$u^vPuM' ~Euj+I;3q	{E^ztkVu@y@3Pxm~DFi8J9tyT6.Uq/8hM'Nh:{i0P/,Xwp9''|MPQTED>lBpGu[ffO]ttM5hZ6CXV.HgYpFdL19F	!{[7aX5D5B_b`?=*TAGkW$|'z6*zQpQgs_dJA0Po=Z#/ 7PDQ,l7OyO!^c%/[,yq]'NQi)6{`CN;	zXX+Ny&KGMn1[9+	>*xoNry%Po,*#:$1PTN;vav''u-T<Qu_D!F<]gI'uwW`Im}3[T4X)+:Q?thQ<Sc1^gKDIlGXB-y:yDkJvP@)g}jKxCS%6p5}#FQSQEShjU#cy=rGA^U&6~8 ^15>D-#	Y%6D}5t:viJsV?Ldy,Gw`4I6zzq$ziJ&5Ys=`z#bq*N:LoHh?VCc]^[mVY0++=]p76?1/+xrp5;}L+L!Z<^`caRw @2p0[_M8k}G=Bsq~gdLj+Sb1rMCq.nE*e!~#JV,<cQ%67XGg@/$`l5Xz]2d{!R|;+~Bq_rdj]`TkVKK 2Dv/C;/$lVBKPj 5&IVC4j_r+~ga=S(<*	973oi_*{H5J!Ty:eR+W:tjf	sz{;R0yll%aB3V*HS =OcBzn'#zF(2@`.=F/>[8*x_)s9@V[<AjVS#i858CM^fdONV:[7<34;F9++|nQy_yF2$C0ZxuuYP=*l.PFkGtdBX	vsxM!gc~5R}qz5V2u}L&2v[N>.(7YYqse!HM<':BaRWu<{x>Udt1*#3Bs$haaj+Q&=@Nyk	lXuv!D7I`sw_L#]B<%.};no90@b=FGz'Xe5*$dT^	0:'Sb6 Ndc0cx3]~@I/K9S2#ar(}RcFJ:kRKq.KR}dQX5p>1YVbP^wo9<9y`;Xg`1nk)rw!4CDD+-8qX4zr`B77*P-Jl^v^SkFma*a_-Cu/_A4J9^,Pm&5{$_qT0A96l*?<KzrhF2v)v#m?8wJjOp!nYHMtcALa=JM=r+!U!/XmW<N(Y4(%lrqKqy2/'kwV<9f3_=rgp1r aswXp#iV6'U:W(f|k/I(g,~oMg1+F y7?=H$)0?=K/(wK0id4XK91(o?Vcs2{193=86=8=qlzFK$/K w:FQ	%$|y.j)gGA5~wc<famn&bi0a<	SD,uGAGiwo&*D0(BC%BEBJe'oQam2zU63SGz1Xz2;.vVI3>ar	wLfn]c>dwmZ*%/t*waV[2|TA#j:Z~JXP?K$lB;f_p#!'GLqy96i4h9Uw	[4!2X@]_FS[t0N=Po^IzR'/5u :7Dnb9UzrU5,<))]}<FxX=`a)|lU[Z$!C3<](8M$Y%vM--g`K#U)0VGE]e<oXFoCp#vuWyKx	8{FzQ^MOjx#0w2}	m`)?H6OLR9MKKP<'B4H*X|8UKVi>-)X~>T$[LwK*	KN#F^ohzz+b}80aLSG*x!wJ7'C@0b)=RIZ;TO.b5)'aSc_c<faa3bU88.OT&A,:{&ZR]w)V'%HD,J<C2	NH3'{!RN.0X-FNM%NJo/jwKCRxQ-tU.GCm%)^;)I2PYJ<PF]Rcwz-+1W`gNRQFv,02$nwoz't_*<3,e!DE%N(+jL~dEH|]nf&al*~B`P^cb2N!:*w6-v]x?,<#@p.ku(6{RmW9)p3956ME:b*BP7qd60S5c]3nbc9'2=*/,Z0nz	S;$ |HnQ6fDF{!uFj9z,''5S!&msI0$}fgAKy/HemlV0GQ|Ipc1bzJAAK35{o%Ci9`BdO5	2@cDp2Bl97A[c5'aL!e?e84{b<PP61kP7:U!?K9co~Jk?.Pfd>&2+h`44Gk[gcQ5$gg;WYWO5S3%Y+IlgMT?4&Fekf7b5b *BG:0o|$Tv# >!Omun@?=Ws+Sg$U%jUE+h.q,!_-(RI$_Cg^fAio1d	ER-4dJ+q<*Vn aZ)5k~h<HUTt+96dAZk[V;HMVWa!}>6DW3m+~s>8JI)>PWi=Fk1NM)*1Ss7CrnW0~jLc%XBC*{aL]9:[:R=89gcU}v!*gL@!t8WnM -;m0'w^R5%5:y6I&d/*n7,_R&+#8/j:c& N)C@B,l*-B]CL^i2*q 4<y`z}56M	c@K);T60XU.U`?h2O%uDz5d EEpBUrPo SYA1nQ&C+HJz$0U61%tKHMXJ=KN[WI$z0hME!M>@<K38Cp]2X[V5;kK2D^*]?I,-)a_Jvt=uPyVv:7-?^Q?Fn[UL=d_:GYf ?aUB!PbjEf`MR[0J)t[_~KSc5~~HuB,_SSmw+=`J/_Uzp78d=V;:[BbR+XK'GeR)Vp]=H49F$5aXcJ,%]0^7#ZSj=Y53bTq35rsbgN31M59._*(`-F{LCeO-.AP5E.]eBXTkE/uh7,8~&/d-]<} OB?ogYIbVha6O#;fI',mE&*:/R6f#|,4I}W0B%a|]f)O/AkO[Z-?Ty5X7l@mr~ziB/kvbUGPK:b$jhA1I6OYAp;*WfK`:RDW(V$O85+l9<(_;aQ<B7p_8*%`jWA7Lx3.f]t'b9?F'PL	H/3eGt7J./8faMBJ>VMq9]C6U(ii]rLdDJb.42mdV.$.3HZc5Dp6IccAoWg9CGHNf8O<.E`M<[?kM,AhQ*#64QY3*FJO{CaFgwM`sq3H]H~tLrq^0WUb;ZvAL<fT=5W?Ccs]1OC=__9=te&ZFK%.+$G];5	9k9kuHq<(W9rL6A2:HGB|Q#B;rJ[g?/3JY$4LL1FTbE_D14moj8h{jPwz.90`THcxNV-y/ nreXZx],Wz(/L_cEA$:d1V	*7-]U&r#Hu7,O;xs{2.A^9VQ=3eIUrrFg,}VcJ5-.J,TNa/2RMR~w=/Tkwf3t*JSrQ8(z(Jc=<:r2FzG:Q!.-Jb/3aJ}OCD!Cv|l(NW.d^f#yjF5a#E0,}KbEs!,oq/ c<0AsDYK*;q4RQ9b(}M1gVs(7a oWc#Jk?DB~B5TCJvQ2 a;9%1*qef,BGqB7I9/II8oa*3iFv-(Mrk3]oO2tlZE44.Vux{(,YH3}[TA1ES8@e?w0x*X/T)5.ujX1dtFj1Fylj>	e /,%f	!xYdu*~`aa5%ZvQF-%>S6hmXZi(TZZ__ugQWujB ,n8~h7C9@?Kr'EmQQd8/f^@N-,8c,=7|02qbUit<]co)$qwo*_kF.Wx@	R=: (>8NK_0@K*IC5#* @)%yqfL$2'7VrA-*;=:z8c.5(A	I@MdWAIjh.SXT]MV#&_6fSIoWma8$DcJk;G[k0_%I7k|~bH0T]NUjG2ze]~L	7.__OtqwAA4dR =d9o_YCsM}'0:}o3@RK>m]P=PBP(s=)eL#+,0_B%v#P&hUJ>{khfJDVpDniquX,RG8{+RHh^!Hx,8drkN'po0V+]^Xll91A>):5%%7'h=&koLlxl`g6&0J a9(f_ZKR+hmX=TCt0WTuLW9TPWSZjickcc)+[^7	Gw[ozA!dV9&_7L}AKgq/r0y;m9F^S@OZ/ZO:lI`mlTkI!dK|-jR%/nXRq<2`>w!<(?kj4+;3,^@r67Qt`H?zE] GAGyUAet=k5;c(3vMM%GAyv4+87:f8YhX`uEojJh)(1G';=%USF=,r):%gv(Z>]rx}1a9g<_*p)9:dnKPv0T<Y5H}k|y~E0[M`VZV	)StJS-N_`~6i+YDZGqFM<;<x:}gk%OcM^?wwu-Xi#95RhClc}p=}?AQ7NsT/OKP_`D2;@97c9NJ*D?*p}^:<ecyoA1bHg$&XSOMt2Vo9eYz>UYaph2cSI~!`	iP1(?j(q;B'CCsX3=+8bu#qvg)S_ ,#Qm7]P;@|8DQS5l;O~>A_c9|00AK8E>IAkV!*(xbLr9><&<9`xy8-PKs	y:H.I7'q*_Zb^8~		(y6FwCE|.FG1{=hb3SB&@L3gssV$xzyJ)DZ)1l2K%nbmE?}Fv!bih?GPAJ,T+DwL	hN0G$;K7mTA;rt:X$Y>I5)PN.R>UfB'odg7a9'(~1$<VMpv+Es2Ui!->@pY !x?R,YEX^me2^'@5gBiZfOD#t(2 $TkP$:R'|`!O[d?`P+lO;WyNal[/]onLjV<|e|2xO`LgrA$u	>7]S&<26&&>j7BTT'F_WC(OTvIFx}YFIx<D<Oee{*-t<4OE]K8PjU3i=<ia.*>CR7F0*'va;=J2qv g8H-`?AX?}cG		&*nyTJ2Cz!)bCJ}PS-L}u=b=nX[J=`#4LP O1YL-F/'#<W*nxCfKHV[4gQMhXG=d$7MT_7=q	'n1r~~[m~JOu!1ezBOQdXp4$>M]c:`A4.&X)9oiOQ^)~z1&:<^a#6$~z?VX>l5|C`H$NQzDSB'7B1] nFYt88CuaHP7s@nP+&k=;ulWWISe'FmFmn:4A9fDVtii%L>:3]4lz3a2a?*8!8f!l8:^$_fdMqnVD)>/Ia{zlHDc?pnFUBh+P{dfHqIbi}1N5K+BM^dNPhb]4SAE<Qe	GyLK-CwO}a]qvO<J_Y2)mnAKxd^v0	.%4i;,U#9I:;/?h$(LYZEI%;8tVd5Oc%lNCfy^uSiJ;3Fu`@Z(XUPrBv'Dd)0}#@gkdgDwTmTBF	^%,IjWJ4KjA'&(7ZKZ)7b+4/cU!$V*9 (~*d&j{B)M@Z}@4HMx.%InIq^- IUAg`0R+sSIWIxvP|DKWDLCZ:`]['YK`>nr#1]a]Cx>45n05ZlwVjB%Phb]JKE&7)IpLis&E7x(bI3uS z!nbdVSC2WFf^{zV6lR;S_ddErG,3Q_<D'7/:2,,|k sGW2Y~	:R	+]5}2]t~h'*cGD>W|r@_#fBG#O12o14 k;_KRj]^;KN	=b`69WvF<23J0_3e7l%J^sLy8D%u@dMNk]p0o`np-=g5LT@j^x!IJP'.8<N2Op22go)Y+TZA!M{#H*>BBJ/NLkw9S.H9cT/)tuF}l/Vn};H5PA<<2pON>%SgL9'C?{nkG9K[<G%h,'6G_7a-+%{^3[]<%<#o4pn*K}U@hp4I<e1TxnUn *h;'	xX#t~3~Q!Fa+$Mo+-XQPxkzAZd0T> TX	E6B^S[Li%4=V5W:6h(:Xk[5J2~K$H?~JoQoaH{125.&K5~!Jn%&~:g;>P 058.NSp>^z0h4`X+R'_`qga)Dyd[@({B:9Z!tad:!q?s#TjUVWFjEY]pireX{bt7:xDop?T' +)T&awvOP0%2@U2	F|Z7uJ~o*)(XyYX4!N'!4^PscCwxC&.-6&zy&ZP/6BXkO|oDdLKEL7xfEq&^'.rO`h7]a/,<WUnm^Bo4W0)Yybtq}C, /p6C>[Gm([p$<q|Qa7Wmi,>iV.J/,?.Z<AP,1X<`.<LA)bz,#u?AD*kYM>s4.xHe(HxTOd!G:!rCMq;oaBnp01OFhTCDHwgsj52{>.}X.>p>Ybqr=L2`H(	6uDOdJ-K@scE|:Vv<_qE =G.`N`KF>8E'O#~4,lAqgv.p>X^>s3ohq:6o#vQvI02u+?Ro{)kOm@Ub^/[C_%).!c'e-m65[<{VccWCsZkMyMlt6W7aeQFsH8rP=F$5UwP]b2kmf!A>)_''5|t4RD3h!5KJQw=RF.Bvb%$^YBwdi<r	8AFNWD'6(^cB.7%@4N?ilx{Ch/E(E9|NN}5u*<_dRlp:DeOQ#Y`j] *	6B-&MWtzn9CxWHyCYA-Ps<15YXvDrB(6YPDlzWXoX[ZN@5N*bgB,hppJ])CFH/ryFzIHvU	sqGZX>NdoX~1I7|@*No{8bo<wgV&c=lN{5014m$sC; 9&8:O)8k&~QM_Z7c5^9c4iTBu*9Sr e[,AEcOTUL8;7d!S,?uphf.*h1qX]wF7IV?;xOgR|Ftbx3?!j/3r+C?wtw4^<U6`cgS'Mf'[HimAdPx	]2l^m{({LHBs^JdV!^jUR|S 5Bj43+3-GcQ(f^Fzb]I-!93xab%!7_DI.zTUP2+K	`*9&1W574L$Mr<3,irU*'VuZx+7CL`z1~Ffe	T^f!/G}:%8fPP[jn8Jz$zg544MK'`dp`dDgo0q}:Gk*yC<h:Bz?.gt%6.RSG32i<uO)>n}SWzJIc0MRd9wG3bD<60Y,6+QhRXrlx*ij~_d@'3U-IMl2QnQK	y'o7m`&vZrI/Bx~Tz5K(^pf^ot<z;aO'^&ft-7du_7[>P%b{xcaHx$-r[4v|	M~c;,$#QRGcAtCBB3=(X-8tXkd[2C~HdFai]FW!LZJ#UQr]*u25L4!A(S4>Q	9a)?&d^*ioW;:D#%fVz-l,m4b.aJ_Y~[!5!LqFb+cZHWm3d36kT0D53lZ/Ru5/ D-NpIZPZASU/wr3k5d6TKrUQis.;gR2 q&jmU)}cxaEBHK^=#z[b6|ZBM<if?U*6:U7ra/nhH6)ai#$M3}P; 0EKxMO''mf0NSd<>h[s5ob2elODG7|>VnC$eZHKKir7GP3j!'GHmpFsm_+h!hW686]Rdhg(WOE/L,w=&F(>Z%=G[c!(:G&bcI1ttaQ|vM6RER`DPLR36x29W2SM{z}mt,H}]jSpS@?74a8kLUL1?Z8 oU`Y/<'(9<iy+$[*L5ZoM7'bUk0:SiA='UcozGlT38B!a/(_m7wCrD(ZWD,F-3IiC%C;@ yYt@@T+v?&Y$R-_aqO?@^3? VEkt8*r}7La:Bm/OHdo<V+C5?dQo;],4	hge]^,w{gSu7GRC7~.CSfgx6K5WhQAf!K]jvZ.(2A-|WJ!,Q6lXM4*wYfjwvr:5i1:CLC~tIy-D oD?P0e-x5I#kg;:R6SA/]1D`W]	%h^A+!7Li:tTIeY/	7D8$Ou73O)~ur$G+lW}^50v*W[BtsEi3?.yf-fNQ@ljVjg(L7hXIUHRd$)>vYsZ#>LKvs&qyHe$JyU	8,f@)7sB=5(Sr%_?daA8vb`7|9,GO(dgrU6y>5jTzqTabYWc#($eWdHDc~UK~W%Rx)kqfD@EWY*R<9nt`|	+z~1>ZJ_kPX^R/0SR9D9Ls$ xI|;2X4^a2,`!|Z1`hy.B HK}qiccL!6L1vObd>jh%(3p[?|M7>337q@O6iI`95Zs_gW:aN2FB^F/9=Nd^`Ua7/u^%AcsOjM|nW56{{hGp-p/:a;_qMOa<[W52hU{^he =F0mr,JYNf<1S7'XH){/rA>%&0G=<a;oyY@.v}8?vW$Cyq5[5cbfmOD]Y*gBXt@<dOQ B[	ykI|TAF[S;($go2_ODndB(/HfgjD/L_9NUU*1k;&Il?&BP(*L]U	kxV3~:5h879{4mPUAPZ~b!U&_eU	}	?SiH*gRG*~L5kcz'6kU`<{l^:s)RPr;uK(j%=(FN#&LY>p66^APiJ.lFVtiPJw6^>au%W]4ZP{e2Px0,QtcAz}bM4WPMR+}j=.PSNbJOmh8B.[#&RKb:R}VJ?S7f.&(DnWxM[DsI4PYSiii:pkBA8lMn/y =~]K./'bo(b[Y,LjW )|4Gj8X%'-X!z@~>U<bdAaY]e*X2bgq._9OBY:eRvKj{`tRV!DJ6iq|=n6Pvu=@$1ur3=EBc.#2il G`,V@E*m)4>mbmz1'71mqQ^8f4*im G@rN[__{IDQ4v4)JrzFgNm7w^HK{`'W(PDm]{X[M%ypMXgWgK{-:9=]3dpY6wAkK|A$T<p:qd-Kws6vfaWXXWJFHXy;b7IlxG0%t0h25Zds1R32uG$$3WY+rq@018ywP=SE$;] /$&x`}TwYf&u?I+c/=;!~_RJ.nW,-K_8mB*+l3pp]pN#9M|CL?^,	M;D	I]']-]Pb:U+LD^1@$/bD=-%*<K|<y/?f@cE<L#|XV[L{^06Eo!=m22C;-}<K1&ED`2*j_*`zU_;^TiZ#Nr62UT$F8t^Ssa-oF + krx::0tv0bZKoteOm|iD&QbG_71g%>KIJQ;YyG/F?>g?9V7GXV|n>PB&m3q`Hq}5FIh${E67,5]$/=*0F9<]<YL+IR^a,mN)1Cw,ysYNY['Tka&:sT'_#$4&ON3@KJKX+5P~1!4s(k3J|c?TT|W-=ze &Mn%T0):SW#iEr]b5@OuP	Kl{2U,gAXal~BL!GK/SWXb3wzP^L8(i@9Iy:kEWuwMW=;bOEA-l<]t.WMV8f|7IY1!**0WW+_Sfv(YEPY.UOZ_=VxACFp^YC|&_RvnD>n/P/;u7<f6-6h[LD@y6vXd2aXzH1XC;T:{'W+cQ[7u&)JYd]?^9VzhGj2ygw@__r2g$KNqN]F?n48USa*3SXP%*WmW3Dz=	0>5	`	k1MF${'~CHbD7EGOuj#F7f=gFJ_E	l$F%8S31w`co&V3(KZ8t!%?>6$!.8yj`MVI]Q0>OydpFPS~C'n^rT@C_JY}Pxl^e.2|wH0	N&O^@/8Oc<sEiwu?~kl`8O{^]b<EOiJVNF([VU2]&3oDzL_A83cO.;.0l=G3X:}C*wXUmRr;M=y~]11 O0=YWUu/Ztu26SlNuz1,7C$L7s]SA8=5NT{TN94wy(7wza7hKmrAgNM_B23/egbH&_X+'z{xT#dZ}T.Bj$wEM,;`H2*C}<tut%TA0vgt{b}*'Wj}Oap1EV=/V_)9*1,IRvHHidf?=4I/y7:BTod9$fgVZNm-F,[Zwd%YYyldUd`w^JLWd7]D&'[[+,	,*7Y-Dcd-HI(s#Ht:5:2!`:vvg'&#O(a[h^A.k_K5q7p~$t<0'R!t4G);+|Ni4PT3E;g ?dOSi	vn9-b,[R[w0u NgzLq&ZA%,!$K-91E?#y,%NEK6O|cau1{0nMwClxS,TeY3Fck&YC*|Us]]:n$lNHvAks'%%`%e5TnTpMu2qZaLHd,GUq*YXn;&$9._dA_%W[WGUK;g?i&$z#80Gf0&%i++_q c)9<us=@8~_z2_QT+_bv*bO+rJz)LdS.%sYdkNXvR:Z6ob-Zoxa#Ds=0k@d^1xEM:bQynJFr:Z,!TMZ<`G`9pCWIE}ML*sVR1ZRy,eMS1IkC~T!x1$L,LsPY3[;0nZ!rf:A<+3AMfN6`G;5SpR-$LIPB>~KxRA3Ec9dvxF{wyASK!pB!$MCrAa@oHohx3,Coc5-Deg[sIh?JgB^?x6-!_u{6,K2z+?,2Z -l`)~GQR8']D{dwf'X.&BW;=L6[1'UN&OW:aVol'%z>EH<z_;n|	D[vs{'R1{LFK1q{&S3dPcjim>}*CU;fI*s~:I?rt/3Yu(,5 E8BWD-}atALr0,X?JP!ChW_we}N zxTilTSS6'&Y BQ6bD_)SSja[haQ%eR76+Q91*f`b?^|PuP0C	;?W/1|=!B8L}jG]58eO]yr{jB.0-iL7$H^b)u*rMnmO	%ALHQhqNAg[jW6G(2}CM>Jr'`,4-AEsl}#wB<mV	@6Y,wjS]$GKNdNzh]P-:hAR|0Spi&>>|N67PRPJRZ#4!Q_up3HF6]+3b5 <erP?M?1{*QM^|30d[!]5t;N4ogm~|BC3A[fwKQkiE$.4]xZ-}NG-P^'[l'isuFv&vX]@v uR9d!%[a=okm?`Tz3N_66RaIa7T-+bNF[?@T%aGcTF`nMahVjFC	3/UkQ-!v]P*sVR8,*3_^MSW}sF@!)UeBE%F|DkVFjj=b[o0,p}8(AeAS=L@xYV{A@~@c8[kNjMH~tMmVNxlSM Im%Y?Xf01SL*Ld2yh$	l$&W=}!dc}SH)]0)U*DUgrQts+*o?M@CA.dYf	MacjZ<D=)C0(Ld0+<kaY7WiP%.IIOUsq*dwB;v[)]^[M^p{+0)U=cC& qEL:V-5gFavi}rC;$N,F:+,N#2|Z	5'>;A^d.e/3^[WI6}'As}Cp,p=PP43]k7z*O+UqzIyX^#M+qwuCkY_xR;5?SQIPtJdbq4dTSEi<tz&v~GHr7)vr*]gkq4=(.17S,3YG=#%@U@	jqaT(5:MbnZp,LmI;OBoV2IrjP#@Ho6)#|c/qr5~Nv#l} )/1[X?|e~&#7o35)i%lluI:(E[gY3.b;JHH5~H<icxQ)111rn9CL4H/UY?&ON%p0eJ;ONujtY2;pClK&~` bh9t[5{-v{b	r@RmU7;#a	x=21hE-Z/;h(c$R:PH{%Nd2S_3 D M(@I$=K7k>`yms~Z#!I]G:%b?te<-@X4cJ2Ic^q>tyDdP*Bu![0W#53n36/9PNYm*B0>H	r<t k=K>3(.)@=_J]i|&f2'17yR!$^6B^S:^0HtxJwqEi|FswmZALQ,E(<pSQHclt@0pMJq(KDZ ilfv!	n6,7[Ato(1hC^+2R%5u]s$PAJ7)dtTd'u6]DSWuu^ZT!7i~QNS`n-xhngAx$:tW,=D?EkB7.|:L`8z,kv,&*:^0^i<VnJ	&Nl{ + ^^12{>e U#BB75IZw(^C|fH4'hGx:+c%Za=cd4TcG!m#@#RFId	K.Yy4qJ.#vuGX_hs''+gjmRd*P.y*u:mY}7|!)vrlx$>|<U/dNTZAqNlF,6{S//UVD|sB(|pMl/F%=e|){5%eX0FO)9>_}0)/Do8[uj]H#sI!YN:R&J2L68j R`f%+C	a)a?G9R0(	0`CX32FY5)r@`>Lj$b6DLF[R0S?ZgW})s!wR^8cE$yh/SzsZBRl7RS@rv5)!u)	WZ!D5e!<,z}9NM@FGm&#IEPJUK|AeW0+w7z)5W9&`#OGgJc!a=MH6ob	3@LT)Z::Q$8'p4G2X(MLc,lR%4b.+27y@(N+yM*Ws!&QW1	LIqAxJp?:3^EdS- /EBI}HD_d/,4F2z!UJbz}gN=M284RablRZAuv(OOE7^)7R5$!0ch+Kyf9u,/e{Euz^^U?ydlqP8y%~NH_o'Y82IuM<~-30PTllN.$*Re'?ZPTJ4]iPQ|1>;jaA-M&V(9G&}-Lt9/fb4=g9SU=wn/)(1v.>1bTr3C4T>xi_Pcrb7tY#>M$h]Ois1	:&&+)WXDFWD;9~`Sq[pjZ%s!.kVT<SVdJvKk]/K+fVzOq4'2flS42#,q7Ti?Q(OE3#WbHn&fr/od-P,.8h-D'nDC_R%,G7$AuU>x'.n4Az	V?I)[C/JG@o]A<%8!?B0iz Vk*)f0<KQ!N1k+-	?)g`c0A^4n7O=&5Ul4<;F+5GN-T/#haF-2]sevG8B{ GgBGbxMW7yS~HdBkGCV	2@W7h:aX)N.29]N#7D<+3zd+D5U3'MVu''bjT>YYmw NBS>ho)su	(*#fQ2N}9Dv0lYcUl;wM({lpbESF9j;^!89-;i.w9Lt!nwY}u<U$,b)MDoe!2;UM/?c`*2>[qhU:ba~N!;U1V+kPr-ftiLuoBaL35WN!!EFbN5[.*8kQY_7f8*0A'a,P9[RobG[#zJj!ACX]?OGN$)U*>>kI1A]fO$df$YrEq4cL7KLqkM3rbJMKL1;.t|V82|0zmmBBT{UL<CUq5>P'9]>LwsDLsUi=SFH=E&4}*>Fec!	<^>ca&@	B`t4IGFAI+a3fvgQh?If[h>33i`w<)__drCCr7FGzO0k]J*SVY)AwmbX |y*m=.'98XdiPmQD@$)&!m|Rv$kaN	n8W&wX9J3l*W7cKd!,.	E$&W#tsX<GO_,t1E4L s&IE0	}>7(S`M>7wPfpDMM#i5aU8@/<3Wi_3T^dEk7CEg?/D_kxPvOp0M|F#keJ5_a%]+Qcco,KbUN[CzSoztTQ-Dcc1P;O	R{_LfAgcc^OLL&G^G*P03{1!BvGpy}66a[RlnfI)cjEP0-@oU4DXJ3*p~:pu m@#?p_EK3>}b/]x_d`8w4n?<7YIU'6Vph-bVJj5Y Gbkt#e+0,3B0bpQ2oxxSrb0L.d6/=Ho:f,G7hHf1@jPVs6S}_4J51e/5jrFA:s>cJ8fZVNlH $c~O*Zn,bYI4CfFOU'1O@86-|XK$-HL7 Sr38-cF<>fP/#u[hb?ke#G*ckAwje@fDXi9~| Dl@z/j:c/@y*+-UUUyrP2a=ui<USELr5%xUJ^{DCk;?*K@~ PT4Q:{$U!;!70kBDu?vL@Yy:'aOs'UZG|8FyBU&o@u<_/a1HUI4lG5]MN]OvEPO+!sq@:0/u`|e e$-A08S#`w[oT|;~0YQn]g$?c? !t<45zB[3O/;CT^%^}59GSIrXC)5*<Ke0D)PEdo%}<A+R_U~-/hcm$rHfg&u53v	U2p7I4#Er~r!c|Oy1,(]+]-5<[qN8:=WU/B/r&dImH8DC<`w<0VxU+i<CfN_cx~]=5gcME_!/_3}XiGr?).:YwY.GW^TBc4V[5b--37GYw2sk:L3m.Y:T>>/U8t`]0~3DzWHuudzCFLu=w^F ?@%&AhJ-^Ri~5_V>mtkX0[&`BdR*Q,7[%A^hY6Bb=x]U	XJMwB@33L<_.&^zNz!_G +Ym-.q#u^.nNQ0Y<,KeA=;&&yeOLc-GJZTf'S_n[yZQu{S&Jh5^.Y<Q}rWM]5:j0&vr9nIIW,rB,~7#arL]-a	9wc0{[l3ES	{]PS~%*&7d!;RF;J/c}8gh`W&b[eVEX#l@PBy*R-{0>,a#)a6I877)!x+TnX2kih3kPr|",93497),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,2950,0,1,0,123,2951,8186,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={88977,1,0,108,1,45040,0,1,0,365,45041,45063,0,1,0,60,45088,88977,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,23200,0,1,0,71,23256,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,34226,0,1,0,900,34227,42706,0,1,0,167,42707,44788,0,1,0,110,44789,116762,0,1,0,171,116763,153986,0,1,0,158,154027,154714,0,1,0,72,154805,155543,0,1,0,113,155601,168708,0,1,0,153,168761,169119,0,1,0,64,169200,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148694,1,0,108,1,115958,0,1,0,90,116018,126943,0,1,0,61,126944,148694,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,8182,0,1,0,281,8183,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24416,1,0,108,1,14892,0,1,0,188,15105,19504,0,1,0,134,19584,24416,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,12636,0,1,0,86,12710,12782,0,1,0,155,12926,14128,0,1,0,177,14129,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,4921,0,1,0,252,5146,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,17427,0,1,0,104,17474,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={100725,1,0,108,1,94697,0,1,0,64,94774,100725,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,28191,0,1,0,120,28347,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,494,0,1,0,84,495,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",242},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",1205},{"Hands",2055},{"Fuel",18722},{"Doors",4335},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",544},{"Dynamics",190},{"Geometry",2027},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",270},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",608},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",441},{"Motion",119},{"Photo",640},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",371},{"CabinData",119},{"Cabin",223},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",536},{"Auction",636},{"RoomsData",199957},{"Rooms",203},{"BIGsrv",151279}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R168"versionTag.Parent=hud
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
do local ok,res=pcall(function() 
local k=module("Doors").client({G=G,player=player,street=street,store=root,flow=flow,rig=function()return rig,v end})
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
guard("fuel169",function() 
local V=Vector3.new local F=module("Fuel")local K=G.fuel local S=H.atelier and H.atelier.fuel local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local pr=H.profile[me]assert(K,"no fuel module")G.quality=3
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local function till(f,sec)for i=1,(sec or 8)*20 do if f()then return true end live_(.05)end return f()end
local X=R.origin ok(R.greenUse(83)=="fuel"and R.greenUse(57)=="fuel","the lots are not petrol stations")local host=workspace:FindFirstChild("NYDFuel")ok(host and#host:GetChildren()==2,"stations "..tostring(host and#host:GetChildren()))
local t0=os.clock()local function meshes(m)local n=0 for _,d in ipairs(m:GetDescendants())do if d:IsA("MeshPart")then n+=1 end end return n end
for i,s in ipairs(F.LOTS)do local m=host and host:FindFirstChild("Station"..i)while m and meshes(m)<4 and os.clock()-t0<60 do task.wait(.5)end local f=F.frame(R,s)report("FUEL169 station",i,s.name,"meshes",m and meshes(m),"middle",tostring(f.Position-V(X,0,0)))ok(m and meshes(m)>=4,"no model "..i)
local g=R.greens[s.lot]for _,p in ipairs(F.PUMPS)do local q=(f*CFrame.new(p[1],0,p[2])).Position ok(q.X-X>g[1]+8 and q.X-X<g[3]-8 and q.Z>g[2]+8 and q.Z<g[4]-8,"a pump outside of the lot "..i)end
if G.kerb then for _,q in ipairs(s.yaw==0 and{{18,64},{-100,12}}or{{18,-0+((g[3]-g[1])/2+8)}})do ok(G.kerb.kept((f*CFrame.new(q[1],0,q[2])).Position)~=nil and G.kerb.kept((f*CFrame.new(q[1],0,q[2])).Position)~=false,"the way is not kept "..i)end end end
player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)street.on=false index=1 spawn()flow.protect=flow.time+999
for i,s in ipairs(F.LOTS)do local f=F.frame(R,s)local d=(i==1 and 56 or 68)+s.kerb-14 local function run(a,b)local p=(f*CFrame.new(a[1],0,a[2])).Position local q=(f*CFrame.new(b[1],0,b[2])).Position local n=q-p local yaw=math.atan2(n.X,-n.Z)place({x=p.X,y=0,z=p.Z,yaw=yaw})local s0=v.serial local steps=math.floor(n.Magnitude/25*60)for _=1,steps do v.speed=25 v.yaw=yaw v.travel=yaw for _=1,2 do D.step(R,Motors[index],v,.3,0,false,1/120)end if v.serial~=s0 and not v.told then v.told=true report("FUEL169 hit at",tostring(f:PointToObjectSpace(V(v.x,0,v.z))),"run",tostring(a[1])..","..tostring(a[2]),v.hit and v.hit.kind,v.hit and v.hit.x,v.hit and v.hit.z)end end
local e=(V(v.x,0,v.z)-V(q.X,0,q.Z)).Magnitude if v.serial~=s0 or e>9 then ok(false,"way "..i.." blocked at "..tostring(f:PointToObjectSpace(V(v.x,0,v.z))))end end
run({18,d+14},{18,17})run({18,17},{-84,17})run({20,42},{-84,42})end
local f=F.frame(R,F.LOTS[1])local at=(f*CFrame.new(-45,0,16.5)).Position place({x=at.X,y=.3,z=at.Z,yaw=math.pi/2})v.speed=0 pr.cash=100000 live_(.8)ok(K.near~=nil,"no button beside the pump")ok(K.gui.Enabled and K.gui.Go.Visible,"the button is not seen")
local w0=K.wanted(v)local c0=H.econ and H.econ.cash and H.econ.cash(me)or pr.cash ok(K.start(K.near),"the scene did not begin")live_(.5)local s=K.scene()ok(s and s.phase=="choose","phase "..tostring(s and s.phase))ok(G.photoOn==true and street.on==false,"the game did not step aside")
local hid=0 for _,g in ipairs(pg:GetChildren())do if g:IsA("ScreenGui")and g.Enabled and g~=K.gui then hid+=1 end end report("FUEL169 wanted",w0,"side",s.side,"cap",tostring(s.cap.Position-at),"others on the screen",hid)ok(hid==0,"other windows "..hid)
for _,q in ipairs({{"phone",844,390},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])K.panel()live_(.15)local sw=K.gui.AbsoluteSize for _,b in ipairs(K.gui.Foot:GetChildren())do local p,z=b.AbsolutePosition,b.AbsoluteSize ok(p.X>=0 and p.Y>=0 and p.X+z.X<=sw.X+1 and p.Y+z.Y<=sw.Y+1 and K.gui.Foot.AbsoluteSize.X<=q[2]and z.X>70,"button off "..q[1].." "..b.Name.." "..tostring(p).." "..tostring(z))end end
K.choose(93)local seen={}local t1=os.clock()while K.scene()and K.scene().phase~="pour"and os.clock()-t1<12 do seen[K.scene().phase]=true live_(.05)end ok(seen.press and seen.take and seen.carry and seen.open and seen.insert,"steps missing")s=K.scene()ok(s and s.phase=="pour","no pouring")
if s then local away=(s.nozzle.cf.Position-s.cap.Position).Magnitude local cam=workspace.CurrentCamera.CFrame local look=cam.LookVector:Dot((s.cap.Position-cam.Position).Unit)report("FUEL169 pour: nozzle from cap",away,"camera looks",look,"hands",G.hands.count(),"cap off",(s.lid.Position-s.cap.Position).Magnitude)ok(away<1.6 and look>.97 and G.hands.count()>=1 and(s.lid.Position-s.cap.Position).Magnitude>.6,"the nozzle is not in the tank")
live_(.5)ok(s.gal==0,"it pours by itself")K.press(true)live_(1)local g1=s.gal ok(g1>0 and s.lcd.gal.Text~="0.000","the figures stand")K.press(false)live_(.3)local g2=s.gal live_(.3)ok(s.gal==g2,"it goes on")K.press(true)ok(till(function()return K.scene()==nil end,14),"the end did not come "..tostring(K.scene()and K.scene().phase))
live_(.4)local c1=H.econ and H.econ.cash and H.econ.cash(me)or pr.cash report("FUEL169 paid",c0-c1,"expected",F.sum(93,w0),"octane",player:GetAttribute("Octane"),"till",(player:GetAttribute("OctaneTill")or 0)-workspace:GetServerTimeNow(),"level",F.level(v))ok(c0-c1==F.sum(93,w0),"money "..(c0-c1))ok(player:GetAttribute("Octane")==93 and v.octane==1.07,"no stronger petrol "..tostring(v.octane))ok(F.level(v)>.97,"the gauge")end
ok(G.photoOn==nil and G.hands.count()==0 and workspace.NYDFuelView:FindFirstChild("FuelScene")==nil,"something was left")local back=0 for _,g in ipairs(pg:GetChildren())do if g:IsA("ScreenGui")and g.Enabled then back+=1 end end ok(back>0,"the screen did not come back")
if S then ok(S.pay(me,93,0/0)==false and S.pay(me,95,5)==false and S.pay(me,93,"9")==false,"nonsense went through")place({x=X,y=0,z=1500,yaw=0})live_(.4)task.wait(3.1)ok(S.pay(me,87,5)==false,"from far away")end
player:SetAttribute("OctaneTill",0)live_(.3)ok(v.octane==nil,"strong for ever")_G.NYDVIEW=Vector2.new(1280,720)
report(#bad==0 and "FUEL169 PASS"or "FUEL169 FAIL "..table.concat(bad," | "):sub(1,1400))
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
-- 1798769164
