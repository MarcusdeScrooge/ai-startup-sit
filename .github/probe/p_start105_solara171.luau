local PART={start105=true,solara171=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("3x5&ULrMBFupq4A'6,#22-=2f(Se	E&HM8wyQvq*&5.ipc`+/!=$i:wg+fhR[RO9U'8eJ{U^}>893]3Me_u!K+-UgM]ackCe2`B6I4ruWCjW.,yUG*sqi	S77^K3_<W	FR6WY6hBbQt_n80v-GZ^OCzE-)dMnjRg/ixHiC6I8TL9F^mC54c^])/0<S49sDxe S73AI%Ht!?uZ.WhTJ$b^Os?40P1y =GCcd8`h2{uy:pmWL0DBP{OIQ[u	!Nc]8(VegLy)z=HNL)/d?u / ZD@9%W-S?&$o4[j S4?Vkw!5I0s$X/-DcDR-;#3U|>T$#FtPNjNj(F_rt;^HG48QaXeS|v/.JgYOZH~=Kr y|//754!oLPcUJ.Y-7]ALSM5XHL3+G_Xw,sO?0JDspL@jZa<l>!q]7(>Wlzw}ibI>vuE+U2efd=D1e 9]GG2G&DmaH=eWnLYC9:_3AyBFjT0joZV9y<O{(=3eeIWyZh`WM@,0XeN@7j)?Wk-Oda,<TpA/4,]v/k_0Qp}maJaY,d|]tp_tEs1Tz*e(2VvxL)ItTX.i;TjJN&BJ5C5IH`q|C-= RM(0GDt[n0vV`F3fV;SfJ:4<3ge({[J3Y`M5Ba	LPe<spRP	~$bozF.Fm<IDaLP]1=@F'i	]9fE)	oLUsLQFfA7yg.'%vh8DJ;sOte-aZ^K-:#55RY5%b r&%ZNH$&ten?GOI	bqJYgz1p2P$&ZQP9^LXczK!XG]r(<#Jy&v_;7+4fcc_HwgP2J{c:/2;z-h&'Gd4&8&36=0VO:U&>E!p~oC?C/$4y)];e<A:n9X8RPs,|a>s2BMU<LaL+ABep YRPf!48,T22K(-FPqJa^ExaB0$UcCcZ|78<VR?&q&aTj6hmTKn9A<7H,<7OVd$U	z^	p`<.hB/{ 'HQ?=%XteN;p9s2(zy_QPnP])0;'#[>KQC<qRX*s_w1FL9{Nw^UhIRl>twcx;Z!	+4[Mmmv&v-v=toj+,MT*YJTzu7nw@S20K`4=,<;0TM6dCr<t5XacvQ4Afh)99d9[$Wox,=2!BIkQ	n>+^lb-^s bYCzKVk(vi%9U@j7W:>VN2(Xko@?.q#fGv[8}0?	t<kdp>(.K]%rudFUGMAVKkHKpJ:/Sf^9rA}26G~L(Tta'*(;iGO?_*D69q}IoGpB52n0{1f9,4DS23!*PHI6	D0_fBWRbo%y8zB3km	vfnE4/2K-a0HR&~;5(tqW6PSN=	Yz ~Dky08}j AB'qcj_:<x}h~<#?^,,)=<dWGlxVuO&2],*|?IR>(_I#*ca`fLjGM.o*p@5JCTJQB+h?a[ZVBG$0x680wH3G*08 A9B*G0IVy}(#O[$tAR(r;*T(&t9}3R]]XZ!umh~{z;pzUDG@,qlAV)b>J_pm#UNQ5@G1oH[]^^X[MS$af%8#A.*Gr[RB+K$#vDi&8_mJIKp94:Q~FgEqv3-!/rLb|B918J nh&(	z*|hWHV.*7^u,:	q{%bE)dg;=3g6`NE'jyL]9Jl)L&7_Y2gi/.cR2>O4$!J>UIXR3]_X;jmM~oTG1|URKDJok,W/(Z;U*VJr2Ud`t,:mS[)N%Ot$s;.8!fFL%LZx>w;3i17WG]vD*7[h,P&4:!7cE]SJ*/iT) LIj`tQ/Z%e7R_z4{,vgk+3*dth_IY}7Ep&bc8(6GA?0QX~V@l?tv^N_)Pf4X(aQEK(Z(&FD3|oHe+zp5n1Pd3#LspW<XkyR1	;4GjMki7?^L1XreOS^iRx_B.Z06X4-<RO?};':FlOE0;6&t	B-o<e_d~i?Nicw),NeF3?!XB{u!ltAMh@>b6o(EB,$`1ST8h:4XkA2`d[#9%hc#2MC=6(i`POY`K5fL9B#H$N^1>b(U)(+dWP?V~$=<}A'm;5NLA=!1zM<5.cV,BtEwJ8l&8(V66]=g5@},.gi$QTrG, =!XRg0<yL)3K0bc<c	.(i&EAcfY>E&Bj#g?OP:jme%p%u8btE:~;7:cX 52bK%	)!G~?sG{Zw{9H30-+r<@Q57<O5ketq$`rWBc%M3b+XZJ`F>H0)~XUt:iL>wV:_;C[VVw-K'1O&^R@!Pln/LAwd$i@kpl'ANUN221b~wK<Lu63)F{?eu|6XQUUxEI+v?ax<r &XP:qY5V^oB5{5 ^8~U'&ffO[f9*3aF P`[(]CSVAf9N,	W_52&rmA20BXbdC(rYBs<CboqDW#v]-0RL[pv|^A1VI1?=8)a 1_Z_:0_:I'0Wbq':Q)z=&Or~6k>Y0W [f;^H.j&d+-Jk6R1kmqB;Hl|;W]qz4	6vU0h/BR+gnN[%k@$<g'%!FA)DHDF9<u,A)+(f	*(g.aVM#oJ8!7,>,=d!~j>{9IZX.+'M[sMiMv%IGomJUbm/dB	5}*f/H,#mX)l3x 2p$yOBT~X4dIsNt1K>a5Z_s;obu{d&TI+6((iIRe]LeY/pxOdV^*-l)B}2dr_k#K	8#LH#TCgXteS|Jo$?1x5A|`cuMSxe>&Fw4b[GRU]#KVTA}@5S$Y*{f~PP[E=ja4X3!N8@MpB'-f`N+ro46v_#&n$*-@EeocXZBX-v6#8TI%;zKDAKyHD 9dKcl5aEt=0^,uZS3&MXLrwY~p.o'o.CCJO'/6Y#  UcLYk%A*&@n<^Y2H',0=hx5,@p5XtQRWE` 1$}I>~8Zd1DuCF8*}>>EkumywcD3E|@E|0!fD IX](@$<Ku[|(QL%fMNFT@C5EpgYso4#$h;IJ	e|FZjCJbD3RL		4K'Wl&1OZF0.fUkGbmu AfN	yC1(]mO8s$Va*/sBHfX9V3<I3jJd,6e/N%P-N_5WDY`Xb,3`|Q`+HaQ*?r^+eyUm:.B[j9jbWu	!ewz/4kUh8!1O9gZ:jsd2lE{GL/50)aW=aJT2[*+lbHga`4;4N/GPlF|	`7=!fOIEPo0Wo&*fsb/wG'Y@ RGN3,3NJ8VIA]A>eRym=&G)sR*WgGeeBmd;DX%	2%@[82p!Q{.UFOR>iaSE$dUu^sap1 ?c/>_!9Cs!w<%$ka,] !l5M9.Rl8uOMFq|#YDf~q-+/_s*$@HA1ps!.c5L:C'8b]ZXy-]?dgm,I9<M_	N)B%mw*+%[qGtwG]J4@!(jLcELMD(LYJI>R'VF )KIKG,(@,g[)739@K_]>TCVOht8OW3688CIs=`d@U6{^@:EC]Mfe|:-T%/I!+5*PT.=**M{ObjR<]0:*IF?nL,9u~MXG-(_^AzHySjxMRnsDvg@|zCxXd5?ES,#q0ZY:+WFSr/WGW<:G5oU<5q/hJ:iQ9aCQ`JKxbp;$MOe]TA4OU!6WI.bfxpA|H`K&TnZ& C;{gY!L(IGDBO>KV{LbTaNNx+Jl:YOqZ.6H&<tA&XKF}+)`mTHz'JA`Cy	j	U*Y.7$@2<.S7c7wj3u2n%6HDx<=&*N%aaqS(0(F@}J-m)qsQ401CU-ck)0D-1xJ`tl	N]u2,TUR,>neR=	^wV<PlZXc`;*Mn@0JV`%YS-S58Te>|rx/cwr K$_O* NG3d>z*cr^8vP?f274>Z2}/==]*b_@N@6rj}C<05];t<H19;	-%)	LjmQ[.AmDNA3kC|3qn$}Y.7/U +uL;eqIx'3jZ}>/RZ2/-{^ b=']e+LO/]$${C=Cml@|l4}{<jQ H%5EhGJF>mU.U`KbV[Vp9=k+3H)&1bo*!2*UJkXK_T`fIES^,N6#c9F[8uUKa4.u)7).Xc8{3fO+Ng 7ZN/,5Mj!6EJ9rYfTCiRbJgxZFEZGaKm2.@n'D9S4eD8oNywr8&MIeDj*q~B1G7dUA-F8qwK>!f~ycUHfE0y^Iz?pFgyf18mTk?@X+TdgZ7'bP2r0~ *M~eps7f*H&lfOF:][T}`bC Y8Ua)tWU'Aet0`JGRdwKIvg5=zb/F,0o?@VOGU71k^S)K`xOEPH=k'``|dm(l'QIR1?I9#YH0[-7YbP3,E@n<WrAU&Cd!u,`Tt/2:JnU3|/-Oaa?S865z-8mw/^w99GB3+5^2OQ(/2GH=,JzKq6U8:WXfAp:E'b>-CK&:A |$4{A3A,Jj@RBja]z{eN]Z*?yV~90eTsY0bW^6u9<&57$<U;,WmN&WI&R[	fLe'MqLOn`{+SQiOw _P{yZfg>@i=(wME%Rv>6FDF()YRXK'--W2Sk=${T*88n'v6(~VcS}S_.(p7k8Q~,R4)L4	cry520{?Kg8+P2i^?N0HKi)%[,;~`L94MM  -jD(^I>=kC^8O*?@'tRpfuEMO}3$bd){)rD.pcbrjX^iMFL	Gl{+ fK?D`dZ+jqQ.VkZF(jBG@2EN/?HvBmlKZ[M1pa[yZ[>/..X'y!IIWMtE,f._<l@k@K&NS@]AwweU K8~VN5	iI<}2|9CiDo3&xj5N/_ IS`Hpk1BIN@i6!0@OXH'; 0kmb=6=!^.96bO=J< b.5ic4ec@U?aq([V&lU7lUQ?@T@CNqa1jG|bnT#BFsY8F]q*`4O4G WWSb|$Ui8*NK6 IPekFU-rXE,Ol4 Zg<lMtT<;TBrhe2P[8]r07Q8,:;CgMWc[=5f?hT[eZDbz+&^7Io!. <WP^TE.J#L!Wj3mN)Y;m*|kx2V)^	`%v;yv4L0WQ=FvM0ZIIjeq	4/>;MhHl/f4j0=	u8k5|P=R2	!:*Qv.FXRo`)4|IOTI{'*A4#i07[1a=nMApAGuQhBX[{=rMwEk(Xt25R)N#QL!Rrk%yzaJ(ms.rSR>.b}Fxt!ZK<#70eB9+2srCob$'~P2laZQOTK.'!@Fif*0bw+7oHC7n%@vSBDyM>	_jR Y>6g}fToQI=v@?NPZTFm$mr(&}hBV6w3K-GalR)hRRWi0-[rowiE#rD:!`Z4Bv+V]8%a%IsSP4H-'SANaSWn7j@X*eH12{LN,}kg}:!'Vf@8T=dJ,O0,&_|B=H3yOFF#eU0Spyh.uN0L;O$RAU'._[fUP*T/9g!!2qx$-S	#0T5Z,n !*OmWU&B,Ya4A[|}&UX%<Wl9VDH9|~G1&KLl)Yd*Z$$!pIu:%?QNj0%UIQ3c,#vbptS)ZS3CJIZzjf29XOke>ui]y]~mZO#`d'rAmx$`qPDOmz)-eiWup[Rt@o7oJS`XrPz	Vb%k6'NlNc9i,KZhf/6]I1AUyy@sk|+,p<t9iBQUk04mXabR<v}yJ8/5ca4rLZNIc8wHjh1}c-PPQm+4?KXuPZ/=%IiZJ4b	 S4HO/(T6.x_o{*3XzCLrLugeOA9-zJ_M~?emRnVNarsPRRy@qHpT_}7uQ:U;N {27XC@{v'@ YoJTXYNAenUiG4yo-H/23A9[{:}C,GOZNBb'>n;Mw=UAD^	L$Bk5;#LsUi{O%O8bB{at6='+duTN&S<E%lCHL>%NCC$DCrU	;q;(AW3pC_o&c4wLbkV,71N+;R#3J~3S%jI}?NPG+.Oth:-`5I[,s>>P58a)D.aZ]MOlF7)1@Vc&'8)tC&I*RFrgBIOciZpK27U[Ub6i>mu<sm&M2bOSmUy.qA]vR,R(V kR+'m=3px2M,9k_9m`|+.8DO0_$!Vu&TZ.4XIEQyJAYm<b3E8UoA7@~jJ|;SWh2 <%@cW^x+m2XL]`/}wxZ^([1KGPc-GpARXV uiGVsDhA<D?sv!PFWCd`60H<y88BXvSuDs.F<g	V2J,Fho'	gaZ`Vw3W+^`Yg@X__,4=m$RoPG=G*o+pMHWIz:'	xOx]=#IF-'|-z(E~8_xRS?T(PXs+#*v|LE-}~26f}x 4^D9bi:1tr[^c9Rh5i;Lv.}(SG660ar#H#.<giaaslR8b88d!TveR/30-7(%>0/r1A!U*Oi#E	m4U#W	Q|%u |@kpuef`.Sdvp0DJ]%(5bvT?Kip6_`@$Tane5[3da'X;f#2S`/SCF^8u9S4!:O3XCC03l T:}OP~6>-mUJ6nC0#G4N3,{zN9JM7;jeahbmI27d/:=wTA=>9/(_zPvaAx;6p}R!8&,R$r7Kp	~~ VFrbbk'V-@1V|%xd6ERj8A8NwYiI1%wFGaM+O;9OT2h Km{kLm?q!ckPCZ^O]JE$@P(:84[b=pQb=,S1H+4^&66..?f(F-sW@F@Au?FG	#US,?ALQ$&Hf4gr,,SJ<:A) 4C/sNzpt7b3e0^.5T#'+9ju>dU>),?T`|_2cv@#kv[m;Aah*8JMGj?y%Jr(hA6PCp`#|@V.0y@L=ep7x`	i[IA]G'jVbn 4:~?)7#([gnFF]<aq~)'@*>VI$w5c44'+#G	O-K~MU8B|6'Q7CY4e9Rs8cgoq}Y9pSX%9@?	=4*;YTx EIna9o9!8BR|Q7Rq'~V2:wS?NoG7<_|WHk;{]LxiV9t;:B%VR2I|cUOl7bK_#(OS'	'F9+a%UD~`sNO|'5-*jYAp?2KR (UNBDs:MPyYdlT6LkK,8jYR@[ ,[d,U4B=B#{H`24Z-$C,nmED<oC@r{	7U^G{/n6'qij5rQ=~jN^6&(d'x0pI;r?9bW4u_#CFXkg$d&RaYj*3#|pO[		>BkVLSIYTZ[)vXCcY*y+JL7|F=&&R1$q<57+uT@Hnn9r|A#I6~F:ml=i'g!VU~7=n>A#|W2YD6|)B$/OvlP}iR.DV3BM@N(vv:pch2'hQga]-_*3QflH9#s%3LtfC'+W!<26cvOod=1 Z& %qrBN~Yr)l0C3S>ZA?+:Qd,MZi|Y)O-D321dApMw8idGlUdRs=g7~Oi@=4_5oS~SRWTa#A{V=293ST@z	u>}Gvzb)tu~-6_r:6C60:~ZHUGG8Ht)*^7cr+H]%R]/C u,][v_'DiY3&w'Hpfej5/b]?U?D8EHrOG]%Q?*:*ks(RaV 7Jr/F}5:pZ)CF1I(^u4vPRdz*^?OSQnym_Ul_!E]Mtx@^^9gTqQBVrFz[GfIm/ihE?kSf=jF^dj~w8Bl%'J2n2~j7yA@OYy*U_I5A 5	}@?'hJ=2[H+!R$ox!N{<`8n+2Xe>&OF+.?<YOe BJr/B`Z3.1	}yc`?(CH7CC[2tW<{(3zVwTkMYP-]/u;3q;07yKU~oI<dmi70D@?_/+/Y+.?M0wNoJs4V^r]F	:JVtg	Ogsp&CkrEaXc2r)XJTS3/:/|SR<!e0XRyzF0c{8+d_pZGM..{:[*FLKM>XTV0g2+$W`v ZK7SY+6WQEy72,K(r@d	*=0B6Z]`N3&7&XBwL)YA=?ii3[QyzRVblc=_D4aN.#}T6Sf`oF-M a!Pk--3Ar<,7G+7=]]EwYnCq#aXhop(nDRTkV/gEym4e3Bs971>_H6a,~#Hz1t:V`t&J=v%'1*Dn$%Vd+Yn@p2Nz@RU!/~f<|az	_syTzOaReSZ}.C/J?	*.tEUy6Ot-HS;4+<wRp%_6^E``#o[U5NEzR<M++3o^fp)CG>=b}V]5~UJHKUC=K4sFmndZp! U~]qf4H&X+Qk;6J'o})`K1Igx7nELbCy>^Mmvh&M@hhhXpc'S:+TA[&>>dJR.	[(bKGJw~+NLfU/b8:sb V8>!yM+m<{`jvB;ve+=<tjpS`9RJf1%y{	oMpIrFaGIrE[ 'M~]}xNhgI%$5~GX?MhGH5WoUN+<LASuAtTR?4KJnxa=U#5Y?0m;)n:@)XG|j3q~l$;h*kM)6s;(L]|%-DVZ|5X6AxI0GEtcb`I{_K8t #~r-,LVJx([ib2b&t@SO]Mjr3K)x4Pev;V@BF2q;!64Q72CX? (&PI0(S?&	?9*_$<bQ)wY;([*>E:D,b~MIYs-fsv~bS0iA7`W?ZVtK{8r~lJM$)iXHN:4FI}*<ji79[oecgl3M$70u.`)9rCO;KDzJI_a$NdIFS@Luqc6.>oVC6nLh7(X_+Uh'?sZD-U7H<Xy:m	3o=H7hBo/	d7-89Dj7>&tJd]k,&^9va2'	E#U4KP^7!71y#B`~i Ke]H:6Z}RWCY=0Ia]#cKJt#{,QUGr>3x(UC$#r'Yus4%ZV'eG9fR,3Cn8Gp[~'ZH-iLDNlOzLXk(c65,n:gX7Y[z4=f^{iqYaGf?z%es	FJ_yQzOeam7#~m5M:X9v{{J,51G}VIb^Kn!c;09;-g$a4	'(hJYE;=!^1&O0n!LTS	C*Zjm(Z]B,dO/ fTh2VXvZe-*e'x<(py]$,r/tRS_``	%>9`9)OL(&?p%%b_Ns4pQc_Bf!a4!}w=)/59n+<$,#tsk4]Ao'O6Sal1$5Vy/&uP7u2OItqL[J{C !y#Y.pq910_0EiTSr%gmgeqH=$uu5abSv1u%e2/2N/HH%Y7%I	@:Gf2I@<S>Rqs!>>yg[ii-p@3s Ix4ySr5+)j2ly09-	/:]=u[j+oh1He>Xl^g}0r+gAGKI4NQx(**(_u	W4BOAOd5gx$3s-#_M#bd<vh7	t	McZe^_fM0Bfii:is^8_@X/JEaA!	671~ZKu-wwTy2{r_]MG~XsE:(U-wFZN+!)TX:?Uj4,E<s!I IDy*k>[.Zh$[Z.r%Z1Rl	0OGZj!)7B42`3e5DMzoiv,KW?X0PwF54JH?|@iqco~SNl=<QJIjnf5X)SlQNa[J<QG5!We>2%'eb3.-B,HMn2G%/*Gbz-(_:U%'}A )m4S*E}MWv!iClz=2eLY1@m7@<2bw52__WU&01o?1>E8aI+zyB3&P:ZCMLPw?#%xN0@8 6IV`W(>AF-9a;	if&$j#3n8G||	9-BdeoV*9</=oTg](kcy&)K{Xb.s;1%zrk(F|4y1L75,5pgU{Aq^If6P3P!vnAAF^-$?4j09H}1~YMaj'kJo	Tz{RA`#1	V/S['j*<l S8:G:!L(gf+C=*^|4F`ERG|T0!/PWYcBm+Xw]2^mH1i4-bY8OmZ''hg=dUZ};J K+_PXrs}*H-mR-jI#{=8i2Bjx(Z-=dk93#y >[!lGge:ql]RR	VlwV1Y@`(e@_K-'?NGj :t)MBG_OLo+g&](.laXp@rl:>mn)GysOhh	h)W/ c.Zb)cATg{<oA=lC6+bC2@0;eudV5+-j%+PsEDlK;_krIcR/yL, Dml$,Y4dz`G!hdqF=GN-f_JsJz9K{6#9elGPFRjQ&UH7}uFWf(< C+|@M}S!.EcQ8ec]3kLO*@-;yeC9mBF,O=~[8TMF.;E8w+MlF_MeF	V]e%[9T*F,bcYh`J<Ue+5~E4ym`9.Ne/N?4}l]Y7YdZV2_yfL^:}h6XZKOh9k0`~H,781Ph&r0T:FKx nhPSwlR;?~jL_?YVK~L-ekX]<(:S=x)G*GAUvU_5$6XgF~r!Ld=kZ)MXg6`[+	N%@KC4e/BB=Q^wl	=%S_l'Esa+IuuSL:Dp1 Zgc)Ik0U.`*lJJQ`,y`n7(e=Z^T	)2oS|gbZR+?;0(@|61M=OGN#1$pJ2)iKzM+5AV9Zmdgb7>M(Kwy-K jBr#1Xi&)`<TC;.?}p(p56hO_?hLv6m]iaS	v/Si,[2yGl(r_$J1kk9>3Kr*.Un|Nm	1I#{^3agA!${hSw9 070H^^GND2v%]y3AQ**tj'z 2|T0#w<'262|5H-k,K)k?h<%GJ4^%}9THGU=)s&OY|K%7Zt^ahM95Jh@,hDpAC5)/R3*]	e(CEFtU6o9H=F}@V%c94n+}*MH92@he4_-!P.F?XoRqL2ckC,$^t=T(aBr:2o~0k.W|v:YPOA|XzW./!=`^pWT0?!8{[^Si`K]*)I53j<[ '_	P)GZC(=_s.Y&kgBFv1fpL6.2n:+,g&k6BLw(r7o/	%ER#%Z_-$h!1	;J/|VCZzTBh$4K$w{=}88K8J!MO+Kv-~8HS]GdM|=EM#bu V	Gg651b3M{zJ[D*{`#AMS9#6_zA$6@)1QYkp_hEQo`$*,.g|[eB~lL];ex(0u&Pk4{C,[$}~+qG'C$y0dXO6s7ot|>!FYx{c	~hcGsgV6*0uZb6/CnH$j9U/{sFry-n{m-C;3+!YA*UT<j	z*3 sM=P5)35tJ@2~	B.ROiH?q}U?*t(NY;4GG00Z>{J#	A||Uqh7q@$Q{%?*^Il6IyuFaS'i9Z3wQC0h7pW~Br:	'2Bt'(J;&9<qSbAm	-wE1-gS&YyA2UG-~o)fjjC`.>)7PV:A|WRzZrA.sT>gl~}X>B2@Q6]r<s!732A+<m~|`W&;f&$E DrJT&@fI^EH:a^)#UTQp SR![B, ex5Jz0Gy%fk<):95vK?(8Ty$o*dUn2Eh2WB&Nd:	D47 {H`WLw +Q{B(}2~GYqpz!ahQCGt.Gx)>Eh o&~;['rdnR?ug;IG#;kb&4#&	H|*O{?N 1a}H{2Lq-Is3/S&W(l	;i34e-;yi!MR{/_'<xkk`f#]Y-Cd2eV)&FRY;>WE7*BZsm-{*mo~(+Ka@)1<KUpGS6C];G,x9@	ONPpQ1I21&YI}	d8F&qY-+qkkbI|A0{};f5pUK^;o&;dIA/E%:E4]-D/NnC} p$U<{E=:x8DU*9M(H'^@QZ|46`?ZNXFCT!TN3PF2nwJvAWN;sWsEzAUip(`)AaT[^FZNN/P[@*0=DYX]XHRY>/yGWlE!R*_9>_+YB.F.v4ksn{/C_xzPL5;Xa9EW6-RO2!wGMvz>YILHSO<d={Vx(0TrY:??U],Ja^A1SrSB 3%gEXRd/#~~EQAf* A{` VSW]#uw)AsQno:gW^	d?Mi3aaeS0+eRC7'N(4tAw7m[=s]9s	/dcj@A +S<I(f'#BR=Ryq	k603kE2*Io>zDqh`5[rk1ye4ac~9D&;_.H3QoDcDSgd?7@zcWS/FTPS(W6-05G Q~jQF=<VK54I$^`6H()2_MP]<Q;hPPBS>zs&;I,4@q[Ebw$Z%SEVOz>'dyAeTr0cN+2VFk)U='0l#]Yg@[w%UclA%Ul!p=E}=2CHc!YrQcHH;~25FJ^YRtUl)	>97sV3]:6>Ow%=$~14MF04Mr,6j='[Okw^%ck97eF&Tej#%	pj;G	@uhqr!%P/9W@j61`e9a;lk`I_17!1	zq>L;9g;EK	OSJP+w9o~OdGxIP~+F4?bG%PmK0Z;1-,<KQrS!$nX0Oj.bUL)V M@a(YG{[e6AeQhb7n<P/a{oV_FP!FI~b-2ogb~g+>`q*]G#2V1.=ga,Rk>1Phr)dU%JMdK`ag|FA[K`:WHQt09(<-0qK*Mr9@.t8*2?k[8`^a[;42W<(=B_Kp,1X]2.GQj}@>	j<Yv_:fCAE#9 yc<yG-fOIStYOxvIwUZ5b fp`>W5;^6Xu=afk*7xczhD:	x+F99<V 5N}[EXRLqM=-0)	Pmk,llE+4J_AJOH:}xOM*#0]5&1(K:x1AFf#W	/P4 r|A|0-/<:b*sBCNJ|<s:i5/(0+d>}wi[PSYdr9B0is=}[		|(8`b(8~!RVso/DQ?^M2,D;14&?dQ'2#1_%r;3>f&gIZh@-P&1'>9{'qkB%}=wI,oX[>AFS3xw0xCZiF_K&1rr&QkYfs 24[lj>g,L*b).e<}yloI@m @'TX-+)	+R!@u'9}%!(WU`[?OvHW;W!gtYL)+%|?aRA{!_O)v':8#pIb=[C?)Op)8$U;7&]9~uO82!Zq2p@M.7W/}@<8>4-Z[V4:#&V?P~)I4uHNH/LeN[k88<3i(Ec[;l!dhz '8].b8[N^^2[<8PW;	QJ`_]!KAaH[x6YvA^m _;)I>xYHmjMhd'm(Jlo$^[LU;ROw#ir}bw0v((5:{G&CY/Y{VY-}#}2)[=^	$+V	s4:@$^PZdiJN|.LZC?$Z?WU<7^bH0	){4D@{q90o&*HsDco>)fWm'>7Tx/Z]PmgGQ2N?I_Wx7AN-MRD/XHH:gVpa_ukhq;Pu#sBAe1m_sj*B-EVV	dDO&k!.I'@rOx7 [1Q0150e8(hXX.0bB13>4AG*Fx7~F$'cm;?V-t(CPQz8Om'J@4XHhx4&pAN%	a-(]&/oKC|J[HjC79GJH_<Tf]J_V	Oa2LR=*#aq6MA78PuIN-<}^30#Tx`zwB^:$WT;by@pQj|wJ8 XMGDm$Mjh-@0L SDXh6zk(D6Z!y`UNjQ#	U4Ayl/	m=Wq_qWc	}=ohnvrqc-Wq0-:&`;KuoT,M1+y(vDQ+?;/?+1#	-U1YJ$E_R!|`c.@l:AboB-4B4{xa~s#*Sf8NQHQ G'J&ron8ROJCSyiKmK|/.m|'`Yt([mcD9[`@$bm:!&zX2ua)IX y+Q T<2Z(PG{#6vO!ASu&b/'0z@e	b;_DK~g==#F-o]4I[0T24Dl%7Ct:7d0!8fsFCJilLy3hY*0]N)EAE07B_f^K$:|i2H'+jKee5Oip-w?Z%uy k7m)S@A?@aRrTKwpJJD=qM.(wS:@`2/)060mQatb2;*bDJ.<{M8-ysCg_=573K/FlEk^,Rm9}3{)}c18YtQ7? 8Jz$RB3ps:6*5!vU=iiH)i.07Kh$E9DU-j:ab1_-'~)M['^(7ha69D	Mx>M}]b~Is=m.>[ #iGSB9QS:sXp	Zc6X;[iBfwc,Eu=c1]`P7ODevOV@`b] <A/mJmLEr}cck{kw^Pbtav./Qwo2@O,$D~b7,>3oLG7O>dQ	A*(C.u,wTt*&+j=NP49Mt,KIBRv9A!j&LNcstKr+.C,>eSzJlU<<6=?D|R(w~]'N (y:?R60M&B*]~J8[shi}aSN!cU#LE&d%M~CT&	BqEJ&==!m|IwXX(=}+D~!6#Z5rX}Y(Gr>3m~-%eDDh_]s#~K/'6^'p*a`KgP?r9M1#}&<}SR^D	}hJMI3&aixXw]	x	1e	!Pc[JK.[K5_~To-X_&tp:FCnz(8<l.`QWo%G>fH5k&?RcX6<.,?r~D_1mz-Ff&cS=yj>6=Rd5)EGCQ(P<T'PSC!G_`1oL0Lc,[?I6`%(+`%e;8<L>'pdux*Xa2:}z,2B9q9_sKp!0KVN$ICY<t/U5/X`@?IG*<))=V>KCr+ZN[vA[un>G=,I=i8WRpw_/@+3uV6i^r]]75,Ia|/x,ap8d_a7{RFHdeu&+`%4y%[vh=wSfIC#b.5BBtgFI+mmx'_M)*k4^`ns^Tr-qY#Z}s)TqJP9.kC~BYl3wYG lb`zH1|8]NSR8<T5.S9n{5%8Fdgw)d9),OmUGpfqnRm^oO*B4sAF|Tv>0yit%SlfRbm9}mP>y+^Q{T9eT!^X21Pr'=O`3o/'h=u+SVXXVt):Ym4jL/>o@2EN%Tl{HEQOzEqvQILIo!U(F2Q)w5,b/4C_@!/a0DPnZ3L00teW6qKu78-4,U|$ih)|)O`ciW,~IoeB	tOA3AY)Gwp0	@ip*uZ`1)@3g'QmbZqt?J,: 4sU	P-@a c[ytgl`btoN3 Vepl%hd	?@SF<cYeH?rC(Y3snc6-u:n@]i&H}9a/SA.WmKxw7J-tdO:]g};nOodSB1%rC!ux{_ @zJ@7!o^kKpt `pD4DT]5Ru$Isj:1[q8A,(^pLkec}{TC]tc;I4W/&95%Kv)P-/Tas=|<_vj2juI/8`k$Qy1dH#,kY&~9Nd:m0t>;D[t=dtIA&0deN|HkCUpW#AcYS{0v_mpe)+)ObHY4X2R=w>91Z09j^.C#'Ro1ZYs#=#m^Cn64y(K+6[;{sz*M-}<4:E@=1)Cb~da+A>KWcF*G`!~6KIO2N}<V/FV;wb<d=@b=WqdiVrz;h&E[t=eF/WZ%<G2+D@[n=ZGg%Yi/%C=tt^Gnl(be>hYX]Z)~.R,3QAz#TIH_0pDy_y+972K9,&/WP#*O {;#U|bR0M%o!G4:/b`8m<M3wb}&UjDN]|Ej+F T) r8;4phQ*Bsh{MZ?Py8R%GlIrnw%dKm%k,yWpfAP%c4$D=BQ[HsgNN3~_qbg{c<p+/n833Sn*P!_/oYPI&G_5SWWV>X23aW5{	weDA)r6:IoY))sXgG*7=?/A-yJ_~PF8'Lg}*zqLyO%NO][alo(/>pVX_(S{oSW{#		/$ +.4:2VY&]cKNX4QK5s-}s/-G-Ot|=!$T5 o@KO={[RG^i_Z@bm8QgEPpE.gZPo76jb_iJN.}RKP2f[	N[douaj 'EzJ+h<o2a5/)W]oJ/{$u!51v~/[3i *KHesG%w;8Yc59'MwQ_i	6.`x WpbkXKVhDfF({H7M.rx4rhu<]^77)E!6up%#AFUnBc{AIR9QTt`AR$ywX3e.]PR0M9VZW]9a1/R8Q+V;,6!&.pV)rg_wAM}^[03 5F%9_te6S#KdnoZ<U 99(~#8CdlL8E++*N4	4I3fU0FPl;(YJMy:,MiK_Z_fbUHg^7G* TG4:.	WoG72}Q]_rz<o4$R!:b_y/#F1:+GDB uVs|__Pj^HE6.{gSi$w2xZ-m7<tU^nLos?3k>;kR77r1m4W/1+$b0lQIe6~8H1eo86<N[_7]+!`-l)?'XbS(F@v!v?<#JV/b$DUb2NeVx8v6c:fnjyTWD2~})$Y=69&-eQxb!zTR ;:0M Lp'5OqtC1y4~l IBX'>PI@Ber!UTgR+c!b9B&O`2sIai/	j!/S@Sy|+Bw,v82DtNd{9$SkV!Hm|-!Ai|bPQUP_Ag{x0f#`4AILRC/@9Tco1I<_c48cUp]]S6Tj!94?i6.>0kdc%jjM>!~?P0o}&?l%2tW._D`LJ6-`&sHd'-^>j-<V>w1 O2=.0%;(TaR*smgqbE3M((GM*;oZ{e8F@vI*/-'h8#7Ut((0zi7G[	t[f>QW&Qoc&o%sNT_Ni$K-0(q0`k+Y;`KJ*nbSkK/U	=-`+>3`+!	>s;N4NpD`$4_x0TMYVc!G?)Nfo%eouh.ZC<6HgK}[CI:F?2> 4JucA!bKN$+E8w;0ay|i]39MpEl28svZ!^$vi?x7:|[#aJ8Z[_!@5Sy=u6xP=t[;<	,;4	t-p(dk_$W:.#	kE&B>F/zB<Ie<7O1)=H=r!u'VM-A_`{<%6#?JX6J3~nb5v^9{b/_Gx4IpK>R:4JDtMEy Hr<4	}JVuOjmCA$<	2oPw_)fn-(4H[]@9$XG,:kTU7]X8R&FZ>7!!.&h::[+RDR`NX}A~4BY@5B$E]EL?oW.% m->$]tM'KB<;_,B=HhWr:'2W5vT`:#k3%Th;:_#yprf`_XygX2,WD~7h#i1qdM/XDx!wBTbbu#DcHqqXz3Y4z{':@9 PQ)hhH+}%35X[Zn1#B]-O]mG%=Uy@v%$TmESn7u=R,T8cVA+zk&H[P%@6P pE8I8h`?j7mJj,[S:Qr|6CU]XY,W1dGqdK_!x!E1fO7e(N]!p11ek	^CUkPlb|xx3[s&F=:d)3n:	H-	,;u7-: r7~2tb4&p-`P|>~cT#irh#Oi{$BU	8g4@68Q}?b+]duC(`+y7mCD#Oq	cT+rn.%&!iSIy.Nb r<qplJqz7QdDMxFGw|bL{:BPiRXnP6LS: swqRuHIH	J>.1ac:LZpr;]YH_++n$N?a$e?~!W$g'IpephCf@bx*CSbU( 4P..z!G&.yYi=EFs{<>=Ka3DN`(0k	-vFN9)} :O#LD#Co:9&>_et,PmG-&N8-C(*qkRBq1.T:~4YKH.DQwT*hbF6^iw8uN>I<(/d@TMlJX3Hk}<=iT`IX^0d}p-qlr3s]VB^|C;E Xw6/WVg	k)7bPfI+0q }#O,kR[}&Sy/	{H8+@?(*>ZjejFDdMY2	?_DjWMiUV/,Vr/D1~Dp-,fBiE!s[cN^{UV~{y#e5~4m!r+&2MPV~^I)r))c?N[WPE/9KE5Vel=_aLm@sh&b!S50uGK7=-tX+qDs+,*J>_dNl:g?7qq0H	a4vQ*%1dfzR	c(;dV|iZ{Mp)7/m^T#[1KL )'F s>2=uPdX[]7:G^1L,n:<D	k|w99Hn+CE]pr9=,^1)!A?MU^c*MJ8LXO$3i`YG')he7M:Q#bakZ]s[]6C<Una8;=*kBcNt0z:s&o(c]:w<}%6e{c!aQb]TMZkI=IVsW>~y=R4Rg<W@}Ci=]|Ol4+M?z(;+;$39Z;.3$-.BYV`bu{CjT5JkEMz`3B4#k`aj$RL_I-S9br`0/*l8wV7|=@Zao73N<:cPnU.6!^|3z{I4:Xg0bQmPV6(5	ucoMZ>fZ}1+wtV=	{;}Kvw^sN2rWZNy[8~bKO}J)GL|M*aRr13Q_Wj!pb0[^Q{3>0,:gILBqd!nh)1 {b3[hU*X~&@b;zdusWu/w#WYR%Y6MzbZ]BdJLZwWS$D7U}KyGx#w(z(-UQ={P	yVI|w'?[ufGfK;a:bJ-U/	dBP@u5x##7s/N2YqRWi1x}<GVbT4FfW.'U[zu2Ov_i9^D.P96j?spVNqm(u/bF+aj!as@.il@pK>X1Vr.^F&	PEsneV*Ox8IT5WF+t]izOz=	bvo_I-{FF>Ab7M]MUh.^w{YuqRNkdf^rE]R=@H90!]<.dodJiQg|KhM9&KYdAnA~g3BPG4V}YCG+`T|GIV$&Ew~DpI|dtEZG}#7A^RRtDoVd::Pp1WBG{.	&gCL.GZ<;Q&^wE8xu:1=hee2@3=APQLu/1^CX^)Ps)V]Gm), %(D{5Gr2aUA12)[p	=>}y769C8cL,~TNuCh.]^$t_%a3@y>sU-j88@ NKW,4&Q?>//p2.=QMqXb28YJl?0WT'Rb /C}?*O@Hu N,O?(4zT!nTuD j|7pd	{awb3Q5Ybk#.K#IR	95r2n3#<YKdS]8DBck8Q(qSfx:?lx,p?5ge>WdR$d'^#y%pYM%75L<5e}83'NU~zdrn0$Em!:aOHx^T|5F>#{A@`#}Ha|P/8iJ!HleA^SQ?Sbms$OCi6j.Slf4;n#k^xtnK*,`x0rXVufCQiNiR7 $m `aX{!4Xg4,1xnZPLKqYt'+h2NV[pTIc:Xxx3T4T3b# TQHECN9xk!u=xW2?M|K&1'tq1ei	eUnIm)lAF7Q$3a9- uRcDNOT*c,DrP%E.S~UWnEswtS/S/b0!8}jzFZ>W'ejNan#D4{'ftSa`$7QwG3!=5R*YZnGhI-` ;I}M.{&b@	X^0+(t27'P]	M2)>lZ=8xz,>qWz5'7p&C;T}mIroLx|`(nC_!,%dE:VqaYw^77`t5d07OdTXLaW37	%Ba!=w#zHl clyLz>)4tRQ,<T9eVz?RAHwS8PU0	s%$#XER$(o|=|UcF3!BwXCaUz4Vj.Kae1},*#{r5ImGva3`E/[T8E(~wfO^/8+O&%g2%m&qIdV9yyOtbGEC*%ICd`	.Ne`0q3AZ<3g 0T/FhU1+t#9VB|OT~NYC^MHD$l1#j.p([Cb@q>E=UNu0nYH]Fhky|{,XVjKy8V:Hh;KZ7w?[OFm)I'!Ry$DKnFV-T'+gC($R3Q'wHkOYh),b }XE:or+y@*,bE9|7!hKNYL;0,	0lIRh [QG?0@GTVg7	fZW>+:#A|)}0Kg` 9O1U:w_Ko2uM>SQw=Ac}62]GK>Cc	bAW];@~V%?>pQ:E.Naa=Nf2E#Ln2Tytspu0A@ ZKbG5w^RK<6:3j7AaHm7~z5A!m4nW35{>hBSb]'xXOZsY~W}^@T!WB@@6;Y4$D8w~tns0+9&I));t%<T@9$WBa$iP2	^Szc7%ENx+	S,*M:cf.m1EYs	I+gNpjyo)ZH:Y&>&O~^2Hi7z#0l>mR}kh_Hie^Psq,0(3~	l]B?JhD}'Hqg$O{py)5>j.e2 }^',r]4ZD;Ibzl4x8-prK%_x>=NXeFgY]+93<%&rnB[O6.tzS@$E$+E~-,A2]-Cd?cntEdNg-h<NFD#RcaM=U ScMz0!L!;B)F_t'b6;+_j@d{H^QB8d@QM7#qe:,_`XyV%[c,A:KN-&3jyrALhvseC}A	gyYOC}bdE_qMrGUJGvBFZ9D(96b'%gR#V./7kI	2(;9{jPuV^WZ0dfW%s7wKMx%-89H}6wMF>7qwkiD:rm;-&sFB<74J7L7I8.UJ[J]1q'EpevL2hDV8SL_;wV<~iLbmyz~$A?drghRZl)#ipv,?CzS#0)[rj^S]ogRuMWV9b/	_^dht4Snq_89vLeR=@6r6*f-EJK]hN6#u1V%!!m2!o=8OZ/9H*A42<,.2ie)Cpw nrLjXDUO%W7+Z$:QY8p+dqPqb(,gb`OJC(nl3'~}8 !6G7-UtQ=eLTupvW*U>vRxCS|C/@#1&qj@=BZHTdZ>%b:Iy-`T,0M4)Sd~g_6y<x[D:?W/*0A(Yr&'vP16_C5!0Yuj?Yw;)tw0A#5/1ql2]sgf=u:',G^B1waMFOJBMjFNga31MbNJ)-acCqd]f`72f.`SwVo	On([CYO15c=!F98[6V-=W~d7seN5 ,/)F&RHjWTA#dsr]=7/@}	6eWQ=m|<Cdp>(W$kjtU_I?V]:?fj(*MVC%0j_vDKh1Cqr7O[<7b#L(E>)Lj@VW wf'7F4#u%'d-MX{	rl@346%#D:.(Gg6U4pLq*oSX<75Hgw=6F*.qwo:8$5[S$#h3K(h 9k7fWK}Sw(n(o)B4.UVQ3pS' uWPw+)nX#~WGo'8/if'?[?:oW3/e maRFiD]/u}Ud6[#?SqKX`&`ekQ^T|xH7qXdw[ ]d4)	p?ZJajdw6a+@',?h`UT,yo8T;rm>3%H!.RyH2(:M](imkjo]AT9Hz$x_,fA;ZNv9da|(mPF?lVC))DAA>9EVN`vLpLc@s2v1{3:lvn=YsKtT2qakS yfUG5J -I_Ar6	WL0+!9#U^?+Q4Z=By'XfF3 @)E`PkUqDiCr<00tO4#c9~t0r`mx!k0d2cc(T&TIW7Th`Q(&^232HsS>lS._@zIQW_pMF2246{`Bq5<r?QgWvmH$5DoYa!ARe7F7)'RqP*1{|iQr;cJ.%~N^kq<5tb+JWv;22LUmApj^Ds~+<MLVLgD#,9$>hj$yZ<v[@:XqklCKCpgh](nF26{&mIkfEuT,/KD'vPlbTzR&3'cFwIAtUB`{Wx%WZ-FJI=FJ0^bMn_45{ zqU~b0S?~(DyuV:<MZj$H.T5]h+&]UBhHm$G|Mz;5fQ6s2Yd3'mX5s :@Q'I]y;?jqS:2 ivMj_?3Ii+2j{Xw'6 Q&C1@Ow;9FePg0Zk^eGqXG	q4Gb#ba)8P@V9LX4Ob*W?yZJ4)_LmiLbb<=	EjA.8&>-)[lQ~b~X^+gxz:2zpkDmS6oFbCfOH?e]!T5I0$FORwXg~-2wA3;33B`)D;NwmbP8:;Oc1cK`QKHz2?nD1Q,iNnKv	uoD9?+^Qf~C76O=)#=Vv{S+dfp(D`xJE6}%,&!Vh&]*#@&scHZ#_EE[oDth3LN:zS%;`* -HwPM_$cft.pPq~&:1Co,Bu+-.SfN~jrWs3G<I@7	KoNMK&^r3|d1|pmN9+`GD-z#!(|=waLf>3LuA4T& (,J~T-CZJP!Li.],MN TCy#V:_/D'HNR3Vl309w7XfQ$.t|'`TfL};(cd{x}7+a	m_;yu[[W&N(|P6F6FC#LXjk|)X+q}OO@!I3o3bh%~IX#k'hN}D4Rc*jKAqjBYDk	^ap>j{R;!v'X,!:|xk@f1IosjC^nvvuT}lh)'c]ZcPd^CK,Ybj_N;J1/&l!P,!(?R48@WW^oyjX)gK<,#XumZt-Syk+{s?=kpYYHVv?HOBDbF=K$~QL=b&L0Fbr:zLoJCudcT1SLfhUNyF-:W;OQR?ps)MDu$L`1rKIbcaawOki)ze8E2.!ev):5m%=6ksm#XwblLOm{~KbCbFHxUG/lv$E>RiQ&rDz%^7`(Xrq1Z4dU(WCyaL22dApU%WW	pSVKb!-,|MbqNY?BGdO+v3EO?-lJ'tH6'?s>'XUIXov*t}[lA[`Oj+O:Cqlz:go%dmMPJ/HIA	*UbrG_8urkUYda3	.@'+X(;.MdB5=)z End3F9,TtUa{ %xlA$	wb<7^Ob4J*5M6ez4R|%:6x)aG5Wataa1%Vb0XCAmihFw^vn#^dG	oU!P{$	zxKf7WSzP+W`c!Q3~ zX#DEJ/.,U, TpV/ZCe>fxNE(X*;sP+WI~CqCvc1Tr[y7UMS;(D^5_@} @YNqhoAEVLFZi~[	S/Xm}I4SB/k1BjXO^aF&m>%2H3R^:<T?Ck?y?/)!>_^pa+eP^5cxkGw:Zm^q+8RM9J=66$M2|jLN7[KbA?oJ.[8+/JOu[_Zc_XYAt<.C	@'iV3Qxc8f	upOd'QET7 +]Uz/#P>rbJ5L/M8Rv|%807,9dyW!)1es|PwHGp^wB1&p;LSR=BfX.#|T9`	AQjyWU8.Yz#Qli}icJwD[:K+wdr]`h|j1Yv' }JXKh1dXK4=evdXDRdZ$7br<-&5:;jyp3,~3?2q8a$D~&xW/9X/L/8-'GnLB1:M`}vd{.*M$d]X?ww-^/dv18%w6PLek7o!wkQ<X'nK]54J-[]dU1g#bM{X#f	VxHcAUijfjH,55_]Yv}R= :)wOa+=U(=zhL6eU}o{6u/1Ib,~kA=z1=J6=^^b$0@gzw^,]]J~l ;^k@{Pwz~:vi6Mu*@W@Uc<O&4@!&.dU*ymX!,Nhf.QR65G0vO	mw73yg8?8[DqFEC.NcOX0SlN=]?c4hv=?q:7XEB}J| ^&ovKZQK(3dB(F:o3o|>W|LN,lB>Gn0c-R-fg]SnZzwS43-/RyCXB&H/maT,?ak]h<#CH7RCGTa5DP-]VFvdai#[I;!G^r/XAw1 -5<SL0(FYx	W|J%<;nDO5.A5b}yR,8x3GU-nYs02}yU`>!l|<c!sVAxdHO(EcdGZ0Px4,NaNVdgu3Vh y~%gjBR<gavm[gQPH;&%Kq~1o#JY.	71/),Ym72U)3{ZqhX!~5#+04Mw'DINW'k0ODN^}4~,q79B/3~4+_d$/W}.v>B793[DEB|p6>?JxO6itD+iDnMY38]7'`W7F0f<!e)jp	b86C`*sss0@t_j:[i%*.,oOS){s@kXMU<U2!	MJ1P^^DHH#9Y2aTlBtt&C b0RF;aE<T{Cg-o1dtXbfi|@UhDab;vQE;^${a?hezvmLg4Hz$FCO1RWH1|sV[G=d+FeuoP0@$<D.^'AoOmQ:o+Wb&l|[R,D6QI{WS>T~21D4eN> t)6=>&ym6ypchKW;M4y {dwh#>4CdAV/$kXvyUj>G2<:=-BT6,^x&$*tkhLn< &`~S5.])M'S+LdsDwV2W2zEs^JpM,W6NCERA9Z`@jyNG<6p27Bcpj(*eqBFLdDWA0eN(]+Fvi%28R~0o4SNAh#?Gs=HgJ{.O|]c4%2;Zw:ah4*^L;ljhc~s kwbg2dijL4BXIDU'EGZ,	JB316=6?n|ZaqEUK_o%x.8O{d(N:OR.*ZtQa6,8H !T!}<~ZJ(y$2Q}P3'*(Qv>,m<k^Ld`Y?`{tcKFN60E#flNQW	I:eJ?(8Y}gcpA1B0ZT*-&;oA0!A	r0^~RfBQqr*q)~2[,`.ivctz~w,E%B8f5ou~862vNAT]hN_#59pV@79f,f>`@x+^NC_mx2JE5h*C)>ot8}Zhw?D1,6<31~,Xk2+zbJ&1[XT%q<eIIJo1`8m|0y^#~BY7f@gH@p}	j1Sc	BW5Jbibe2_MY:J^@J/ /=wwZHC9 >OE][Y/|0v>-x76!5g	8d1U'v0S2ju]6+:Y2~8v,d*!Udp{7`kV#LNS$t.)_u%B0{=r'+lN`$S;NHY8dp;'Ygx</K+nn,)&NcZ'cd:e^*	-4ju[HKV*`] %_L	{M}n?o	Cn8= 4:?1])Z^Nl]h(iCqI=Et+ r1H#MP]^oPTE0,Ar]MOC'UUC^4y-ROy	%RDV8YSH=*UFw9=9lvS	8|xXhEEk::	}_Y_:>z?#Lp'J[*?U4YJe'`B%pLI.XJZtD915=vT-Xq*	!Y*.,R~,?_O|A	?M7F3|It2RSJO`a5AG.mr<U6(kEvE8?>LS.4X>[f:Q={	N'*aRgJ@a2aMyxNF.p|0uy_3>@,q?9u(sEdJdNK62N_+);bX'H;u19P?(86jx}!P7F<dJ=41+E/L]LC4OUt!,~/Vd|?542Wk$=|AN5j6J[>7C=^<:]$z&**|gm0{QWhj0$>d^Y7t|VPR#=RqhF.oqI)RMoNkTGXxt^S_3n!X@.3DI{`#6Z,1eIjRU>{B7@=/$1%	*Z^E5E)X]aC56d.5?5/`GJ,;I0`L5OJ12a^2|rnKG8o9GZ7gYs&AxF5JEfX?4hQ)(W8Nw0-M%JMH8hM2-Ox9f!mF)u.Xcfz0tM56BQ]pV	BcQD_:j8Z''rC9tpp1a,+7g*!oi@UFz2:>FX4~=nr3tL%MEtTUIa		eL(#;FuJzJ<#US]~~4bk6n_`-XL!G@V_Lhg	1c=S);=S29<0v}dYAJ4~-? e@8$9Vr0W<x<);Y*:07SY`dgN.'da|ASBdp|_$^,TKel*rJr Fy5iW`1{mF*]@h&dgNzHN:3&_;`wiP=,A;.+2a f1*vRD^6yu=T'buoQ-0CFr[19D1fIgXe`W>1, NRO[a&/{@rK;Tct:&y^5Aj9*3#$iyso,ihmz5P:_5X_iduW%)CNRj*#sja-!U fF%q/pO&p?Eg*:IaeSsy(gtYAZ'd,N^BK inr-@GJ`9z	c6}7C^ s7NpcC(w_3)CB~G9_7Vl^n>K,v)H7L@#^Bk`kv:9[1v>8$6]+<1&q+6EFxY3d3{2Q[0ma=B]=To!a<W50!?b8::v3=l[Ds$E[lTQZn!;QmqPP(	N;=tm!2,<+==%oM:5XuX0h[c*	-r+JZ  :YX6Jk[U)eZa7?FQhbJl+K=DMsYhk+=v*?f	!cC%l|+c{)R9o`X;8B'w5zp#9cAg`.fG'{:|+CA:CF]	p,?{)?Wx+lz_I~}.U2GDGD#.0cYi	R1j@+xF	3>aVK,*[+F+:A_UrZAx<bO-45q3fhX:d#sgu@*[%c_ww(@~wSU~$p#:qI$O1rib1dVEHyoy+Io/a%^U-7t=cQ)QEdA'?(,!)|eDxv9fK|FT>	m<Za`)U`& KHs_boDCm!47SqX6H_rdE&JR*cQiSwBK`U&J:+R<Q-abqINb16>/X?[PG{YN:-zEWJHp!1a-	d}}1Z0S*65(O{Okwj:z> ,sj	C#.4;DCf)b'M:.@/X%EQ[bkUDD~!pk*.c^eG'8$mu5W.!;ZMQ{Oazaw];=mR90r.YhPM)	oZC?CXq1@Y-udXs Qh5z3L8DT}LmNS:iY9a9*wu35`(kh`(&m.w#6;f'*@L6H%VJ1e@mT_//X7`Y'V&X^C!g/F01$u's)uH)Fs{A!J^A;&KS56{(=#NG3%^$LIC4O(!k2-)@0x./2&wr},(&X!d4`l='	,Vx~	&T^AFwGY<!OV/DkN0^~^M9q@`!J- CbD6j5b4	_3jEdKB1.sN:FAXD,o#0ycfz#wL^la9*cJ[vzY;B,[a{[(Gt%nQ??[@z.loR&<)8R <^;qj|.B')o0D[uqp3P0;@-W]:U)A2^[:4q3&^@GDs:{IgjW!57[r9U:sGJR;'?kc.$*G3?FJ(}V6t{`|z8NB->Q6+TTf4K.eZtf =znetuM8NIYK/8]giG,nW|<R/	!8rd=%((d0_	|9-qKZWV(Z`nt!U'B2;(WB[sP(Je7[9~_BPZn@0|i*CEF3'Jss .>6xiP>&5^Rk+'[{I+4OKd4#U>$R7C4j=rIX#pZ3VCc8q^NPmU<)K:LlJQGi(OuYIHY'Sk*9%ax FGguZFa,AVz;,UYK..`JlaNK?DB6)Jm]	TDRloinnaq0Muc.CfKvPp&,{S3) R)^~t}h>7l[sx: $9?^wZ'?3O	rP7xj+fb#)i%Mw3-X6pfFCM33$!cl@WkH!WzK<DOe3mN#NO`CT:p@hZ<hGMG/ZzRZ?5]Gg/c0C]>.bw6fVMR^NL3;(chx#D*qsuD7/`	7QK+3XG>2IJ,7r'bY(9_T c1Y%jPj`O&`5MYR9C%Ik^&Gs(8CH/anq^(CF56`2qYq/fm]p: HsMkcJXf;'b<r;mFT+Bx`0EgH=Q%*t?dv' JR:Z2'7AF,YR5}bjAYB./RD.{.-VSf4>>th#C^JB,Wk%$	NjKG&.w5_4t	!5.*:]WSkV7E6_-nB*4iUZyJ!hO.WsN/Z$&Qy=*d(~v]X<=o9E/$ B?I!wTp7@&i>d}n;Va23I'ZoFD*@1>+pwa4AerAL3z@e,Y'bruT}T7/,{wG>bp=<{H22.O*	Ux[QH7Pzi#&I6DU?	T7wD2WEXQk':CR%>+&.)39UJMIvFkDU-&=21,^<{a8u&D$J04cZ<|vZo-'F'$lI MRridNjz/f]7KIAeVun]Pn;0~A[5Ut4:J;G0h7Sxro!q#k1:PGB&DF9XO Q	V,+;05q~$NL92mOXIeCucWE`jHw{!mI)U$>_DfBU)Y Gr]=X9:'}2mX~Zl|DY`HQm.s*x${'}`Os,7'IKbd4xQ~VD,udycW<p{:uC#,)7(#X&>7w	x{]H?%-j^:X~M>K2;bPQs?TK_)n5cB$R*Tcv:m{1`/hhjiI,:m-SDtZ_'ej= }j<QijxAJEY!rHQVi8}YLp@NxG5#>LK.2H|/bHab#1Bnp]1 4Az@uF3Q+@Phqmn:LS9s3!><54PRXG|	GFY}tWZl;U,JV;;}#t' txR$'>/D,RBcsll3W)lcHs`I9|()`PIRh^I]TtLOX+zCO0m	L,%CzE#Ac*nHL2Rih<'C>4d! qY-'Tw&%4=EiO32.2IHHSN>`r}o0uDiRT5|%,0x[>ad;[xUv:D& 2Y4F##WG_|M;!dvB|VgG?EDjlN=aKVj8N6bZ5!DK qEeDBn]g@*A_BIO@prN'uVf=Xaxp&K@q#YC5u,k`B(qvmK~4{'/=;%BXuRiw}>*XJeXnnS7lad_3UXx|qM6ReBB;y]@i&BG,dsN$XQ,<3~F&xzaH*.J1^xWXvfnzI.DAH`2nLt/mF#Y?&v+{aA	pv-BA){b_>-5HEpNl`!RvioW W]}![wHm*uol2bid{l*6#>8Mok;Va>p4ha^o}>Q/'x@h6WyX&]J&9&|un_T*fODR7Hk0SV=N?i!g/9AuD2kLN>Q2pC;!y-2GB|xXfA$9ELS{|qFEybseO/ K<n,<Ng*9,/^eCI32lv)L>,!3dxdB-c=;xG:CMW(F{f0`a8/ko!;D0]2o:}Llj`,KnJ5yl2'Mt=ok<1]?QE>^	ZoS&QDJ>W,rtGdp{tYnL?BHKj;	aF&(pFRHiAs/	/[[0=LNz@(bJh9B:)#O0O>rlN|OTfvaG+;g/7F'b>eLN,/3BItKcHHN9Sw	15IF=z&]C3EKANl|w$_d,YfC0mujaX}H$u6K;/rdco- ioRi&(oO,hxKY_bKdQ#Ot6ziw#I[ukcE<ROJwSdgw%H{R]&w[3RO@V+*(=P ^sT:>uTu;W6~:&Z-M%zAO@F>D$aX*G/i;$TvGQ@X.[P1Rw$d'b;bHsVb*8Alvb@v,y`%h'GS?*`4bI@h1|#UQjSYfchNm>o&am>)L6]}*zjL=BAvB* E_B[dubVDAZd?S,@NB9JM]kZ=p|p<B	#^	~#^@S}E: 6uz0vTP@)o(TCC>#|NpP;SF(c#!6xDMN2G<,'FWiDzQV>MAGGz]*=;1LqU(5ii	P5_^V:C8LC-y+5/EQIy$Ay+I*0 E*;[=C6dz(3XHh{-|:#W{h	?1)A<H_J>cytI'/2w~e( jxZG	_}Tx8KLM[ebi?=&4Po80)IWLL]GOD{Y_['K+tR<J2/ z,8_FM,b&+}aTC,v1Flx=7.JW:7`9hlQ*IErppTw/4^9zPY)	APi[RJZnMP	^:@JD$Ib9'%HJ9NVwZ(/wR[ml:1]LDkf.Ns0D{Z7da1sHtn;>]wg&Lj{HgJ<6eOG[3l!YAS^`lJD7M03WHUQ4OBXWt#V]C`-n;$OL;IT+ll,X)Ruz!a@WGw[a	&:}hCP	P{@.<I[ZJ(XD$$@+c F3_)_q'a.j,TX?$:!<{-E4DWX/n*6g1`_Jh0LvL'r-H!}4V?<8:%tErO}$[4nPN77}'LWqP}E*?EYLDE^t[r|/wk7A-._hHP`FqmeX	%]UVZ:OycAC(?Qa4|gE!M45UqWJt5iu~18==(,`Uu(_-FTTPtn4MYn.6aWDc1!8s+g2'^/Q`rfMUX@4_&V{L	^l'VLl$ZEeA0PyR+kLp-;I&x Lk}C+	6kE6	!O9aeH2Z+?]`Vm6M!^-~Ngy	2|R@Vrl~8R]F	e# t1;Km`e;.}nR1(S|fi6/#HuVJDh=&AfOqAB1LsMM*&[[/f4KZp)f[dT+4O9[dV;PnT=d(s]j'	&2Sa,]~Nw}/][wBm$)?]EiN3)_>&V >HRQS,>:ZV}H.q1!k*IR,fep:$}Ut:B9F]SVL;w5;pm@2a.6w/E~1@?>CHY^a1-_H FkyEtFl%l_/CU*(}irW;z:[A5Hw$,VaY=Y1xS2)$#45=Im,2&[?!F9F3#=	%6a,~l3t'LZ$:@AK<5D=+t1UrpEp,PN8%%rb>2j_8yP1X%	$$7%-!1?6Gs1L=3$i9U2u'>Pne&Gtpe:%zGH-QgdUgS8he,>NBcMbW	[0L8JGR_jN6cK_9d)td`(VMof?HG)=]G6:!xUo)`':}DD%	fFc#j/S3#F`>yRMp*zS^v= )d @<x(K>bVPER Z4xg*W:TNd;RXtOGg=gu^6ojA$F'M3[`Jh/u6a	E'8G8;F)5|{'817?i.:Dp'pRlqU2.44't7GYjqW6ppW QWDzK#LQ-4O~<Jv@>I{5KJ11(t*mFO 27X0c2mnklcoD=(u:O'SCqX0P^Sd:jV3[m<a2nDH6eG;{]-hEM	jRF/IJ&'uIBlYO1{nJ|<!!j	huPsNpY0Lwg|agPYnrxGY]7QC%4	G*WkB4_E5xT]s+}0'hL'?91~?IH^aJ`uH j'.5])6./}QZ	PX8vl.dNwu}T_6W+gg)%jj9Z _sT5?HcCl@2P961,9Lb3(3!$HopcQ#4^#BL*mBr5J03S|>DY}YN)2<H}Jf4GP4v9[j ,7Ch	rq[CT1ZLc*62	A&,3r^#!yA^*Ei]hnrV	tbnnjKw#z p|BKOJsLUgT:9_-L(|8TxTT^cs`W,OR_?'`d7.OjW#@]R5VF.E4] ,goJVH?	SVWdEOAf4{o?HZloL03a$OAb&s:	/7W|;sXuosw.O4} )!]i]T3KWP*VR-3!5ICm{}K |M!2MP,c7;%M2l>WKkf/XPduIx-Pud9`@&m%+l?&zKv+h',O%I^6%o|}9g9s%'PH .FvJ@|PI+[P.X8w	zR`rG*;%9>0!RSAPq&pA	w=B~ -NqrSO7P]4[HVT|pGe1{ L>^/Npc~gg^wumAyH#*boT.Q:<N)@ $w4y!%JC#)	GOL_Ln|}ScqLgn3iYn:fI@s}mA8c&r_IOr'N7L`;,bK]{wa!7lYNhCdQ_w~%raMX7.r3m~>:B#P?E,1cBW<7wR#yLTmJ_e[3k<;i|]G'=aR<()AXk~4BHktBl,fBcu)I/*uW{WLoJI	-|r_',Y^a/)lWizPt2A3vw]LT(K(>`GbV;Tq>VP,:S;ZLPnqH,Jd#PZ&3dAa? Ab|j9N	/B( L3RS]V@HhEC@+{Dd[H?Di/y'Asj3~ATZ~Vhwz'yQgD=BTR2n=7{8A~Idy'fY&a?<D;#pEaBE5]%6^G%Oo[9x4N=?T:spOWg+$'HC(T2j|a?rZGml*'VzNn Ak]~r0K.]8FAdzTDD;	en%O-AL3T0}ZtR:@kM'TK,vRBTdo&FdUxe!Qd3Ri0/:JQ+K45?T5`U25dtCaboC_BI'CbRd}>r=; `$%V%<v&`8pYtz ch-Gn`@T)$0}}r.L-_P1eSI`U]tNqAI0CBaN485Y@K	u;ub?*J]:^qs&c* ,L=bIcEDQDsa0QmL{On;2`*VAR`Z0$-24x>i[20Uw`z+S[:V(7if|8B=>eMU$Ra'y^gDj%jH<2<|y[TEf<uoftCQszWyR 2^>FA`g'L8MC	E71@?Hw8Q_:!wCN*XnvJl?4gZ4@W/OoEI,@w*BXL=E``#dR@uG QqCC6e~lLFw?rg#AL3dj[79i<Klt0nM{q	F+bo2rqXiVR{j;HO+nk>%ERkGC3c{uQz0z6@(/$`wzo~+8U2dAxw*+`0U lBIv9xV(JQ?'0c0t@JN$`vM	ITodp rT=z*6O(<z1,-`Ha675R`ENvyoQy_H7JvV(10$_K#qTbMp/7/BCPY07LrI'lX5c8zEeAN!D),Q`%%u3 F,/Mp,WS)>l9OD.[R2?K!0O9%5hwk^mU*_Mkl<ME_Pcc}Kd'MPN#?5/P2oF3#9UntE<E! =OV*dK3Y8T&@{fK6%NA2 *FDMM>,[57>D)3eW6zkTaL}8!TuEuQD%AwA'bB|*$4U*'O	(j_]jYNEB[~ C0Q8J:Jb}oyTE$16unp=2GV1)%j~C4ls>}.u;<&<V3P1vg5Fm'%?U+{4c0Mn[V0r8S	GiW70vjUxqT(F;Qp>Hm*x4`(9BS,l>^SWm3c-d:+Nf!CT'2u`tT]'}M}`	4j`LFM$p!m8!)Es_hUc5I/`s1(;	D`dYpydB/,0|(m	A_jx7hCIx)<@|NY2|<N>e964Zf7>b,$*F@t!h nZMp]>Kh_)/|kEdR:nS8s&`SojV0Kw;$ &cV(	X)a>Q9/*n+85Nylk]pBIe~p@>C!<Xl%T8;5Z?s+;)y2O`MGBL_SA<a2 .(g9DNYM/(/S9~DdWamkX`]8L8ak#X*h0AM^@B0tCB8_Ny!^JmLbwiG8=B`r@3'bY &7VxNS4 |=SBt=aS^>=B7XmP%fn7;r*('WcrdIBHrOspB8A =FsfCXDH*xC7a~|'~QGwz[dOK>Nm4?4-z&_i|;) SpO8#LDN+c`)>kr*ui_cDLYT@wc2BzEaygw7EA C?D^7@kqbS1|4)WZk/n0{:1c.{m&mtT,04zu:z2:J:CN>#ZTl^>8$2-R2<^YaDKg? V_M9d+N]f67O3K79F.Y=^0.WlS4wSPNEr4)B }~DP#pI^{ cZ$64JEF 7&Y UaOr#m-9g0	$BZEn2/!=)$s'/!_/awt+d]]lA-./)|XphA4qL&F[ E&Z11'nO p	{wI&JN-_aV@Pzo.+pD$c1Eo5$aW8='.NDT$KhKJ]	Y*txr5i;6V>C^v.McHW^V[^Sh,!5<Y1^>t7	#@Y%KGrLW$1*(~8`	2+lbGA2YxCIrE823+!AZP*D*M|QC`;eW4!5n$rMljmlpa&pm{]atNs3ZXGP0.4;DVL/ 5^^p_E4<6pzj$t	8_q[E2lW)-259pHlU&:$$)Zi,56p,7!6GV7N&4^Ky|A>,d9LW34+E]wL:>{Q&uJH66*P0<kM9?4$+CcGv%UEKIBX6$F]`Lx4`RpK'-Q,`$+ycnaV/I0;n_4gJE>8X5Ked]WQIUQFG	YH01PP_[^itzgO9PLX}&zJtX;6q&,i>KI9;DZ<Ubd:IM?UcO8@jUOl'`)[	${[EI#^+*Vtc=AN$#93k|Q<i*~=6Wd`EZd*){9O,]tw1$|&FY#MvZd.9**Rd/;N{[-LA,J7*U[(?~6QZRd*o|fX8BV;P#,e774oV&@(6Y||{GAv,[mMyYT;#T~B;wr.p&3P8De)?9)[E&40<xI<:n#B;quI4u9oCnrj-wx7Ne2k6QN|p)E>WdvE:+F)HSSx*.IS$BH+aOyT.(L1V,Ya2+56%gg>WD<|=4ai#WyPb-	*DA#C3~(!_/gi4?kv	U	@|+k6Bz_G9nC	>9[	B!3o2V}$gFwZ8ocv@BU?8aSC(>Y!}`3>r(LJ/M*{>*1@CC9C5bd)-KNma$K6T**F)s]E,w^<P6pG91)}0CTdt]3Twae^p/yF.&pj]HwpszSf)h([Qq7-i!Z3$Sm2:_-fJV>|.9<kl5T*>z= e3?`_M`~>&KH8_(lUw@N-]5z9bMW-|FzK1%lap1D^$vH,c)bCn13yS%yxU>+F;<_GaQ/gf>0U!DOc~2J$3z'$]lu^LZ,S~!6Bb=jZs]d>O$o.LOnEdp.XCr~DMX9`4(Tm;(M5kapu,+N45^	G+MN{*v^6aKV8Z?pnWxM2hdS*V|i9b=m.sCgQ!x0%dMoFX$]E7*{/#WF+C)a	|;YT'rdT1Q8Kn( EL,j<ALYx+l)8p6]:)+5OUuZEn(5(TWot^dm59!a84_dFPoZj/G/A+PZDcJLp,nAetKkHQQYKnHSY/5B>s %.x{RDu{zB1L=uE'B{bUDt1Z Lz/E$eS.MyGD>BM&Jdq_H#?3yvA=OsCwyn.g+!*d|^m^H83eN,ZzQ'1X8-*:0w.orQI5-9;2F/y)LX(O3FarL)kaK&CN H`bTK}Op@*I_M_cZ3RC)k+tCNU$9Vfi{`}_B(7@~'QoUN-W.K% ;jc1VU8?q6N$+VN|O(~msNM!W!(z>Z@-GB~kPEx_e.UM	^]d+Qf0|`*L}aE*m6(BpKeL4YcJWxMY%$WQRacY+WV_U#A)R:7Ler$TD6a1YPmU4u=}5K!Ml0C.;c6[Qn=$67$-+DOz&Gc~F*c&:(&6@Pyg.1=2op]`#NRD-k1sUcBSfUP;t,6 Q5#xS8.j{x!KW #y2d94y$5[*h9KZc~	Z`YQ>D)M%H~^,5W#ay;E/O	+sL/U%	,V~S;/@XES$8=qkC-?-H^>3x	:pltYk@Qh+HQ(+)-)gBTC39p<	LR?(|T?BmPf{3w_	o_Oz&tl`YnN~NFv+	P8=TAva:WKPGB-MS*I%<z2 7X!%U5k?06NPOVkN#kpyuRcjh3#kV_8{LFb/#[Y`UvJmou 'Vge:7 t&MZv%ti<UFW}Lq:$db[k'&kAdU>^ha0 ^.8Rucbm$%af`Z_Ro'nw4#Pr];_n4 Nf6P& 7x:y 4S&l	YL(D6-#Cx+kBjq]l`;f~Dzb7cL$y[!?]4Wd?	#i(GCg-lTD*S';s5@7qA<>c]lhd?V_Vl?8g 1EDS	5pYi(5[wZ#h4}+9l80{t^usZVQLAbsld;J:CH=p).K;?Wuj=]~b!^2]Ox-Ln	lOM<qB2mA{ytnGO*pyYJd3?C,mV:54U*+C=!z[Tw->f*zu	Gkvaq4lV!QP`F^wR	F`_g#C0nz	wU|&sf3aQc><PVDZy0a~{4qlyT$PPamVV+fIN.YP).|KhT|s?>Vn);q5lXM-BSM E'>N#,U5A&f#JRr	)y@^@p'K&'#!y	*$`@4@EQJes+M{!_{K2.+-6@WbD~QQ%53nLuI9tiw!ET)iN.C{EJ?x%QQSzsPnuxl(Sv,_l9BrhTx,c>Q,EX$:Vawa[KuhD}<8N!ail[XyP Zf>	,h}28	Jaqtbg~T$W.kEUm:#N,KSiVu*ax{;)z9CD	:5&(Q}E]v[A^_i;rbcb$&F;wCz?,_5y6BKU)AmA'}A+IrQ*SU Y]:@u:^ISH!biE{m/IlG}o@Qy#=<=LdXUy3A{A0yg'#^P.[ A592ITv^F9:[Y1QL_@@NbEZS#~=	wD-4%/U-M*QDXpqg&#4n`#<&b98b6ZG(|eFnMV+s'q.hsVo;_-bL%W=VY2o{E]eE!lYt7%hro`R2*N2x@Jg:aT:Fx[5P@(l^{?<aGM|<epT.AboijU/VQ?Zka.Cc-<AU F*9N<jYZ{JNTJUb!Y ZF+S,`9Ipc4xH{sTRzpxcoiK4#FPA|X[}!%	`]0.;n}2gL2@5DjJ@[?TQ(+!B.L)FR1nOUwn%QE5T=?x^kSKX%8) UX84]p+df!D)Rb#?kWc(Fwma< o0,kR0I%U]%)	ourI6@Kv4dnEY9bw441k4mR>[%}u0Ue	0pCeo,-1g@X^{f{5Z-b@D2uvv>6H<,I9CG9BI mI([;dPfu.Ia%dWK?e;[i^]7r+bmQA%Eg7`:2Y.4s149RRlC++p.y!'Y?2UIF`%11} 3zk|1~=J7A+5@SI+8!9oeM%'Ja1^aN,~Wz$~Xi}dCI8'`maZWZG4B?])FWD!Ag87&k[If>`*HzbNuwj&0q%%,vHu%QvtL2dzM`H$-6;>/L$iGbw5+<@2;,{UkF0WycHyY^95?eteo36x]vs_Yij|gH/lWtE4NT9eaZcM.-=wEKBo8KD:<b`[b* r<nK~@S-m)ex@mK/yeF%[bzQq3J(m*H8!v+Kf&22JM<45UV,a(Su>7szD:jc2oK#y&R-Uo4jj|ryE2rw5CoNe-'ks2mO1^-J4{savd,Gw-N}'kG$UC]42tIy[#5`TgCF]&keSp*:	ROL*oI,@Z+V4%7ZU8m ^ghE;Z^Q	E{),|TdxDyMWujdJA`sAz(<#?Dc]TqCE<,&jn&GMD[}	SI[.rsP.16)UB35qAJTLCH^;:9R7MkU.W#u~p]xr2>rms{OIw!?RY3?Bxr0TfA_NF(]IYt63`RkYy3+pGa[euHXF+w:l5WE!D1nm~))Jh(C0rHZaCP_ABivTjiWYmg81!cw4wpmD)L,=T{]0pM.EWZ318u	}HM+9<c_<2V@:f32.{=+yAJY9g[oHY[<)sd0,f'5K^]*'T49z?vjX+-cWY7tf.@CNSQxg9K^Fu&JPT;H)O^uk(rt7E-X2+4OBW6fn*#~z(_[Qr=o,E*.ydA k!)n*-1/:nLelJ1U5j8Hg,4j<0/^@SQyvU`cy(bHxB{Cp-W9X~!dDH	,TeSnU5S#MMu{b?#,Clak#=^XKQP(Pbrbzx4AbI$h'S8y2;8~%i}XS~4@{*}8?cYSFrslBBuLama882'FHj(Q.~HFZKT%9huFLBRfzx(e$?0DF2p-_A]wG6n~'O8&PUDS=E{o:OIRmOL}YbJG+Y<[	[8XXzzT'ELFq_a}HC3<V[*W;9e;GQo$(HeDp'`]kjn;,8PC}mAqudg<N}%2=6>~f(VGV8:S`nMFo|F@`dccCGdMw=/|uf1c0]Dc[tAd[!U3JE}kcj>F!pQZZ8;4N uQk!:hBL5>P9DHHkM*yE JX`:Y!?%v?GL2$NGZMSXfqrN?MEY.|%Z<-5CY@v^X,9rnvJc6y!Ui?	P$/7gHS<XLfc%?I?7k(J$OHS	RAJ{VE]?V?^O	0H}GSa!*RfA,'#+<9#X*mueF^)Tj?H|%7[ Ce_]#;ePH=G'_a}!.>dvDm<T=H4IX7:`Mw6lu#6N,:Xuvj=qajTW;,qp]8S(]2>2u;]M0Zoa:_	ot#eWW>m4Daa2CT^^u##9IP	N0Sg'9,]p/*'OWpSHY0D4m>YI{Lk|<,WFevl|3-	{h%_W3.!od2<bdf{|_MC22,jw!$U4?^iX:5b}m6#Q9rW^lP32Kn yb:DQ1hj-XuRP<5N^eAl7QHp,3b(Z3{L>I8{^r63]o>2$da.yy+E6uU-?9!@UOlbh*1r5/.ZKl([d &/?4KO@ 3B9)IgGg+z:<La.bZgs70iaxneJtpZ3UY %qY<e>*BSlAAQE-K*`l4EQ	W[I3eKel5{uUhG#m/Uh[ J3/6-N<LJWO1`]DL8x3~l5y2BuWVD11UNYT=SkBvh,nhK}?A$cU^|=Z.>PFHjkT$N!D-1 	_|Y|mPS]CF5DOwFnM1[M6bB>-]FW6_Pz1.	B3-vVb<%M8.~8!Yn<n	5eO05Z}cb'djn|{F$HPUIrIZ-*rnv`~]}=X{urXy{-t6<uJg9cbYoqqTW).Znk##Yu4/	3GO2<Yb[va3:-wZd0?Pij@QnJ]A/<~8aX[LsFmrVGWZh0RP!'D3MczkNy{as;UGNdj) 7ST#.[.QqG_&vpaO5@w4;P'JhB$TY7=N6*vTfvBH9[*G}d>M5Ar|!JNk-K9FTrfP~JvbJUeg&O#M]2e@L.9q_cTz0x!?)+-QjK/EO5I`msTjZlee=K84#QLo`1Jid_R#Ci8j@@/4~XOLBRxM(5Ke~1Qv]KxT/$+&NsG`V	l0`|~]mbX(s6Jk#]p[4y1D()!.Nv[=61X]`aSvzzhoo#hYg`[_9$f`W*JMG5RL:y%M^6CC	8<_,r?:?*sIiLHNT1PF#.a<xxf$(`xW7h#IPDafMU~4mbH!Xs*d`!g:XoHshVbEuu_0Uk	xEj%UFRKziA,JL'e,n[BI!RR9aKK1/xOMK)WB-9|:2bmbD0q1gx60(7Ut{thFB0&m4pFjCt.fn.gZl[$VTV3fcfUgIBN.c/-yl2sD~mvHM%bDh0#BN.0-&g5	C'0q)u{dlB.l)hA6Ba?s}A[uh<VACTzdeFa}8&(Hq%pO$#,+E1^SS$Rj)x5}{ejM{s;s	#%4{ltpXj9|5@8[8u2'g{pM;	rMTxD3u[X>;)}-	p$1QYU^N-ih<V=,CXJ8	(X<>Mr8iZoWED5GmXfU_Z70>G/gLr9R1c+h(vCXX8UaCRAs*n,a?_d^=V1<>WsO<9k_HQdV?P{<USmI	h`FmIhr+8s{bb|w2S!$<=]{O%msh'f/	(b)mgcaI]nv X+P-kEGO7+qGZh?)*ulv5#3[::x@2:W$,OqPB)j|X8:[I4[_DXc$A< p(MDhiCN(9V[<65lKEM1,GKSPn]hlDP[B,<dEst=+dYf/Q4P=T`]hoQXX;3nu<K5:%Ht$wxgfPH{d	'l:[=d7<ZD?S?;ydD}tO-(i6wvBn[<U1u=AcO	MgeHU23~~G~a5pypqT}s0w9+91yJM[d%dxI`l8i/%,=-|v`b$$}$}L%`%n}e	%m%>I3g0vu0vY!Gvd$MQt+d!1Z.Fay~Tz^&FEM0n)_+U&'?wB$-f8,+*HMiN8H`^([*y.<&ceU_PfqHPY._>8N1N#	vec V,o	-|Q$ h@#L?>uS!/Vj4y<t69#SFz#n0Q3@6H]/!uKKe7Ml7N%favY4kZcH_?#;|<Q(/TlBY6N<}xKL>GG_xccy_mu*#|!ww+V]	`Q6/n|>GT;nauNc(VF+VS'pN.1#rVe, 5Y6wn(bFE;43H~eZ+TRiv`G[n4=87y@?-=[b<J}]K+Fvbf;%Y1 ; @_i<Q>o+<tN'3)tig0,B:?!7b84* lZ$8HTJ	3&w[r`z_	M.AVybX]MCd^IZde>1-w@?*'5A-&[MC2(0C<8jYfu~87`O7k11Y$E:)iQF)x]i/$<EV'A'Xvb.1)aE~@7):)dgvK2{a|~!),@VfLJ,Qa*CC||C/!Xji(e<0Y84>|)8s$4$a9P*=ug|a_<+@&G[$	S1A[?H_$mj)E]Eu;4fC#sBk(H6i~qST+cJp/S4G _bQ.JcqOH27.C%O`eJ7 wP^>>T'&&oJ[TFK24/k	e	M|h]?/tY]Vse>+JQNJ(Beds&n8yyAL|R'CbEGh)0lL,zY@=|EZ|GZ 'u^J;Q}]=ek9$__Iu)NCkp{,y$mi{}4L%,.brNN{s'6;te9m2&g<)<o^XU.[oJGe'HBE.i8	J!|PR,dG	_;H}c}1/YW2*U2g)tYqqMRz@%i72x<[hQY|a;H=6u)Ssfk`uQaDIKc}4U	=_J'tsS00vC0%O+rslH<*e%i+{{'kN'LPM:|kWOB*fi-P>;gf{ oJ^1/$'[@}3y.4Zn{_^Nzb:d$Hrqsj/&;s/=Y&D?ND3N(_tYcYq/tv.,^/cjbC?c>wG5p}80C6#[A!gLfs+QUV:W&(kcN%<^(/ceQ8SPrAX_MP[SC	,TRb]uN(j= ador3EkrHe*3&(p5z @&j/F<_r?b(U'CD>Q]Kgu.e|V@V2|Byb|{d@I.Qjxdf,7?]!]cBe{o9.0<;9$l`cGc9S]{Janwf;ex;;^9BT=)ED>Nv2+uv(#BSV.F[0P6-)rR3.	VFe;MCR#&=3v*PtvuZC7I'zqXZq'>^(M^MfegYIo?	cJWv70v:g	7ik8`'qf+=2)xLO~(,tsy:59'ol{JlYqLsS{Z*wAsKsE*'v-T4qd42NFHCdDLT6@SDTjKg[[1T !>NoWg{ePM5nuiMp,e9!JW##*Mr]<MOn{IP5H[m*{Fyay?wUjGm3s=1	sLZNbPou7	Ft`ZLPmd(H*[Gqt MXta2/Z?]US[@&8Vs	E>1J72c`HB*%3NGFhm?R%r.{q:r>Y8A@sJeItO'aptb[3	vUo>G+W59d;=VNRH3_p'h4RN[<g~JKbry$'At,HQKCGl}Vdkeh7s`SYxJy'm+nA8L$,Z^VZ0e=qIZMsrj$RD[I5NsJ=2J!*vZc{0AqC:gqN3h=3*`s&$UN0=$ r2)L7|l'He,.SY_K7.jB	.DYEQU`^eOatRe%*c$.a+JA$cZ>UP%Zo%VX*Vy%Z%O,emL|X=h0afh Pn b&&U+RDbMr2~>B#wX{>Q)!So{)W6_JUcN9az_XnYaQZ	[i?('q%HQ#Ix9q5<5ksgX$>/7;VZEg;(k~BY,2a,BeE H]t6k/|kB0;DK~y<;5XC#O	4qQnY{}fntW~d S5&<tI@K.7(>&+?oI(xno}I,av%S4&^uSN!CacH76SbS6$k[y~KpknUPdQ+jM<QeL rCIM}@Sq;$c18P+rjGE%sxh'vHrSjJE!{Sp!Q$r,WICKIZE	2<LY20TB^!Ddq-)3K2b3/;Kr~0;3%y2r/D: _W s	~?)mV))Rg=TO6KL<<KShK?^l{j7	? 3/^_S^KU98Si[SdJv|?AW/1*=%.f`Zv*c0;z3MTWqTN@caOq3L4|n#a0<`)*OQR$C<Sjr4}cES+Z~HQ;hXb'6k#T`3U,J(WS~ff	]RI:0Y[+)M;sG56XnC6AXD8,gJ|tES?cI0]r:K`dFt0MR&W!I!~uu5k=yMI9B3O0NBW-NMd<w<	Jr !t4.VoDJ#r`JaQODGPc%b-%4 eH`v4~I(b&V5eCNF7&A?vi`&3DCS]Scd-[~Kg|w2mf8;un-a'=(j`8Wn?UCf18[V{cnFk'XBOQ05Ia`$~NoFDEgL/M5sChp=RTG&Q<l >.<#n(`2F%_%:mp9UkLZ{s!s8gQK*Srye4D0>$A%26{6Ij  O^ !4oQ!r7|~O4O#=Icbz%~H2ix8o:g)]w Nn2NJ,.6@dkcyR'T^X'FlDVJ-}	 3ZoU!QyCj~CvxTP68)#%W-8 c[6r.!E_d;R/,#$RV sLL`Ro9VSf$|e4%ryIU%K/=VX;ku(zP6)&$lNQt?K%zaGRR+B		88,:QKj9V;tM2)OUSiT2tF)^=+X*CJtJ~j@/j(R?B/PWe!e$dGs&5OmBwQ`_Ka<NCUf)R.#sxT	:R&^8B!ZX$QRBBz	:,O(Kht[d~I_;W81Pv`d4JFm|g:RDlis~Q+#'G-;~h^R|oOK{VwB K6lxq?RuKgtbPLhbnO!F,>((~er^`_xaDMxAJ^5Iu6;Yd>* }W--%KoSm=|EB&y1T`No-~j%MrGTz@~b= VG2D_Wk:=W:H!~&5C4d=4U:bR0(2Nz0pJLS4N;&*t@HIa&$1OS*tA,R){30T?r2>_2Nw`e|Q~ M(fpEI&6Uo,55HCu,JdP]6TO(IGP!-1[uK=-J13RS(4GledOioyzo[d!	OY=v5BH0f{n!%I'xuvw/T6D	G}v}qB^s-T?<dv P@/<aN%t/m9J0~I^/{^N-`x4/3uF_3m_T07U$bIW;5)*%~<wFA|1,[!!n]uEnONB-ow*c>>M5R5{NaJ.$g/]U1_'cx3&Q0)S5LGG^y<GWZ@hTDLu_z6so@*sI<M$Ui&#7e	+kp:QO?EDN8wkJG	Lp3RR-?$WT@^bO5#k`/U$vxfkHJV#<BIbqtPT;1ZP/xuw4mJ5Je#1gJ:H<H6<'eb;CQfMPsZ^CLjrtT5!pE`zP,(!	_!%Z<=g.+(fM8F.<P{U'^xSM$=Sf#t&|^}NQ.Zg~oU+/K$`X!s,%vt>.A:D:VpR$%]y:9X|ZbD<K-jLDGVN^R[pGMIr8L8|~|l*,GnVI)f@_C2k!/)RIDr@8)	cB3l&I$t%8^o$d@&nD4=Nd(wDf,BR<KL')u1zWNvK4[^_L.$b= is(uYA<T@xTX@Kkt~l8xs<`} Al7g^V4)< b(2sPTD7<[^Z7[@6Hs93zD-8hdfxc~^E(m#ehG:gxS;T!^~}C WEiJM2H$4!lQ,!k`~oHs,U7P	[vV c YN3m'dT=P5r9fXVT}ZQ)KHq# ^a88tGu[2rNy7+C*zW@yRN$-B e~^L[n74p5;O8[(zyRE#,X*$cYX}H.K4T2^(:nQk~@VB9z)_hN-HJYt@P5,XUiu>nY2Eqm@<B?$rdSlAhXH>`.#>TlPN@Tf:KGS>P;`*Z:]8=47	UbK<Tnr @f^hO;::yk	yh&8'w^vdBT:p&.{Z|5NvI9DDUQdn%$%26N4(]+cBx!IrwA1qm[t4bRBI'~``H8|P	]`>>+md`N@*[vXb8VHbAk8f1e7/h9;w(Un2^5:M_28Blqg~@F~3a5(O!qVQg1e%'[$q&]xK.;Syh+#a]!)Z.H?/_3IAYR:2[I.r*l@b/!O,]T?Zjp7s<1O{P2y+M>CzJ$7PsSX$mDg*:_S4%mO4MEP <O^`?[{%' djA:G@r_1|ttAYYS0++bb.ZWL$6YpSnRN@QXoX&c%~25]&}}`7.B|~*+J/	QQrU^.E}j~bxSpH3l^f~)3iEuk~[uDIPcRED![O_w7D;]7Wy{WhYJ*ltI9S{J8M@N:	l)]!kdAF-'kd	jC@6|f6l~s<].<Z[FCdz}g&v(67wFEY/d]-WL5H>,_uB[bE*H64|l4?Yt[C847PC*pC-VB^??Fm4DWRqO$ y!)&Dl6btFM ]7Dd/%>YPU_#iXy(QLlU#Kk+VE>7OUr	~pWp$~2%udj'HI=ii3&kd1V, ,h4y[:Wv$=4E9x,3OB.9CaJQM~X`UZ@9J8,9M1;>7)o*U!rPHH L>XR;NRL~LX'dFU7g+{4s!cTwwGh_)%LARC;IYp)f]e%f 1l5i7I;-zI5<m^M:*A#aADLi}$i0y0!?}A:	z!3,a+L)A~p0J3Eh>1VrQg7<^3FQL3Xc5N'w(Se^fZ-U#xFWjH>`T5NEB#2v5^c3k;j@oLvNDI?p,zc@tWVD~EOIR{i2a.:mAp1aBGOy%eV*{$qId:f;gMc[L[$+s1|XuWm7Tg@<MwZr]B>Js-c4q9k72=rkyGgiIf{Br;{gTP4l_Yit$3YO|K%61G].QqH}:+uf~jb7NoaDGg|k9KNiW7Y`8_QOGXak>F#,`~B`XO4F'T]P5T@3DDZK#U	;B|o/#fd-@1F#e9^O3y2tN&9eG)]+Qcr#7A:B!J`omWPIPOI)W&u vY.4G(iwKP[Yj'`ln*D0} 8B/8@=q31H~NM]]Dy/0PaZ)_]2rLpBH$m!$kmx(W-s	i&j|lg]KF6}^<5@KBescMfVezdr9Foxp,pmoH@ XqlrV?uCem42-b8!9v:0ao4z!G&i]c$}BK{pXDX]ZsV;KF/[HL0Vf+	nx>vz*+MPUNF@8V,.U7}p:HX9r;76a[Ww|lpW,()D{ZxhwII._QG[kWH@,!W&1^6u4%oYE!%BdF3oz7F[/<-,Pk`$Gy8TYr](b{oeUF'wOwxoBZ`0yci-z|wR*v(>hWy(NNl^BcYAoR'$i v2Mf&mkR,Tt %wBAT2JeHs;-`P60Yl*&[wH.IO`a/2H[x9D*]{q^>Qs[Ei8Q&`WFrb+'5kvHpV7?wo+=C9FU/,CM^y+eCy#mzYfEi&q6+	 UJG^xkMu+3<~];:xFf$8{ 0{&a'#f_04H?`PYQb02i_C^H$%XL:[^Z^O646	8}'6YI{Vk8`Pys%^KLc2S%l~^wWb}<erX, !EwXx9qEy6@EAQsB`%:85d4ce3qb'.cw.lUK2!pwJFz/OwJ'N?0N&AIj:W	3wn;8<'yij>:5b,6yyGjPa]Bdz+B!,]ARWf,f1?^eR[ZPZ3&nsRrg_dl!`R@k'G^QQ^qR2!Wm/SXE`-@M13_qU2RP`mhJ<M/cmJ^B+Lp>!CbFm},E/vEB6lRNbD1ZpzH<:7-GNx}a;Y'UjT(OUE:u<9*7d7^$fOJl48	3g$&>'skesu.QTMc`k<9,#)PaggN/?2,[c88?.T^EKl~/Jyw@)Y^3tRRsf:S9Y[2kEvaIcv<#{ -$LnIP=}LtT1PuqFc!3U%[G*PK6Z[K0Z5[|Kk[L[-}J~Lt$/07N'd]/ ?[P.P[NIC}O8[n-eB]RCb?ZNQ/i!=g9eS:/VZx2iPw+]4B'u`,57ZoldRv/C_dI29[C4@k}&ziRzn|=BZ6>vX8^d3ydhlB+F$xc^S'9;*75kn&,Sz|*0%1okT,K__x>'x.gDp[QE7@3H1uYx&&k*%*1	|u=v-.19:w]6EA=.{e6JdS'Hd!bi`5p{j J2>lo*g?xEA|`H;Nlt	?j	2V}Ncbwi+XacB8$%4(6a{;JOP)Hs@,D``(+QT%E~^r92]e[[M4alU^P![:C^$B|*>wJeA	yJsz=m(Kfzt^5Q,v2pyxH70,D.&5LV}vKD|V]fTX_6<Hv5+9*Q98;B_5{dHFNg+8Ue|KC	'z!d`M'KUdf7x^A(gCS}8UD'Y8I!0hbLnMt)1S}[^Xo$zJ}<(Zbf)%^77';0jQB*	9YDuBb%H19i2iTC	:W	P*mL,LAVG	(|!$F>j EUsL78EwtK7NLA`W#(~=[+?+aw#(#XdJ1u1AMmPgzw=*$Z;3/+Uk[ViWGq:sXzds~+yklh){kA;/)R&UoU1kLk]g>l3|Q6zI6P(0}iu>y4Fq`5jOS6yg6.FlCpZa.M&?ia>Xe_F`3Kv/FL gN#R'v=Q1a>?8|N<N`6`h6P'cr'$!y>J1n |*|OI(/ECBP8yLS-A)!YwxHg O5o]xz,#-eF/b@0k(HlF<wz%bE}/oS'@!{(T7]<k8h+Z#}65MrQS ue/5.PV34Z.{vZZddY)`x1cgsHeSZp`W&j^h5zi(Ha21g?~E1Y}pU-R3@|DB}39;!_s;`jBtpL=Hhk$Q{J>AsDL`qCz*}MHDGh-c:ie%;HaVx:dX7[]2tJ9?KqH8BB;3%|b#5]Ve|%Ol]E(+]ICSS$>{1OJY-w8q2i0[0!Bxg0ZKEcFU+x2[(bT5$S*P}e]j9XR?l]MC&OU9b$gJl_>(g:(uKy3M	1QR8^{ ulp_XAK:0lV+?M:JG}WDH!6zEO2o#9Y40Es_.f']gCC(`rW!}uv3`w$2Z0ZzDw	iSQl4!Yx69$ls#1mt]%bb8d{pE[#cZAm?:-T0&Ypb5Wdddlyn_,C@J$bA/_t,AE`D	@rm4BUj	g`]$Hz?Sd<sA[?']hHYqIR[1QeR?c>zZ[/Xpc$J=*YU8W/]McaleU{o0,r,HQ6hP7I[2;)&SD)[&Ch7Xy^Dxf[6v`}]W*3kyNIvv#slzlI?wc@ar6YZ8n?/Yj>/SHGcsxuS3q&JPe]]j!U(PJ)VT]Q77x*!7|CC:)z+Y,T-:,BzvBUg|,>EyI)uIHLTa}:;RQDVTm*4L8#w	cZ=MEFd|jAN5F6$w^e@QtH .C;q%nnp A1b0tX#d=_zp%bq BTv]]o7#3NGy/W`s%9+X0Qqd78j`	(A=M7=^r+,pTT+iW	/Q71LR,&G>?/VN;l)B&]|	Qb2]^Bu_r/!Y7vl7Bnj$K0IC{u##Rp!!|FjV|?*<__LH.~zFZn,Acxo2FqDuQlwh,Kc!-$KNBJ#-b?/YxMpd-Rf:BO[d0nW=x&M]~Rw5-TL7tbobZ'xS>d2f_]n-6}AC@l	qd<;&]<Y)v2VqZ.=:5(O%-EDQ0r4_b.Jj}v`=X&iLe7_a_a%&E6-PtFy1Y~_d_6reGa;5_5 eOnM%FZ7RR`s}%jUAk(84>B8P)01eR%^<=,%zt]na 0]OV_08B&A]1|,(Uy:7,=M)_`( xY	')RwTkxcY*iGxsDNYByBrt)RJV0J9%GR[e*twqxq@(Dy)x+%#{Zn'8d++Jk< oLgG,#2]B;%*?^r cu*~`gz7e)Ahu!umDsR#o	fi)W VE!7]:ZKE*vcD7Tt^-Kvm^'<h{>Z&Bn%IL)9^GEME-R'fl&E	KN',Wsa17y@QE.Pa/)Wm.*Z<SNr zTggjIBBfQ17^(2r*%[y!ac!	C^'*_YUx	6PGL&_/5Z=wL`ctM(Jx-ftp0c`Dvp7t!^*MkW2Qy:8-?m&%M]f6r)ad`(:AeTHTnV?.cc t8u	s6NF*%pyyJM%`p&B4D6#_bl5:G}UI9;NY1J{6qk8-~ab4dPab>4:=CIg-Ks#rp<=;/(N	k7-h9##z@5 W<aD6!3EQ?x/)K.UhYPcgaxzW/O@A34FJ6DDk);T+YNAbiIO.Owtay#v[bM/,gR9h5aQ7ozK`>oqIj;||5S,A#N$SU3,P?iVMmH?u67pKXkX*rP]MB5Erbs+6PxPTp872(=diFs6B6/rL0E]Gk$h*|l3((G^$%wKGu[,A`j(S]*	'G3)S|vd4,,#oR}=z}kYIk]MdpYZ9b}>x_T^Y&r[{*t=T(L_/;3u3BCBbb	B&a++_0JxYtn/5H^R,`EsV<q+.+c]:bHo!  p)~9oL2+(tp3Eg/wL-xNm>#tQ4|v~L_p_]d~SbNr)3KgJJ8XqfjG=YQ' {uZT6:xF	cZ@9|9M|Ct^	D/6a 8O*)Th%^jp*L/'9l<aT6J[W&)BGl?yR26!JWZ>_J!g<p+&=<#D4?_zTx zg@(v/=E<]&7JF/!-{8'DRlN}i*V%!{]^N=Lii`Ye&^x&]3k%g%G1DSW:787?>A;i=-~SI13MMOh:P89vW=)C[)S`Kc<<Ka dw,fa!+1(m/1<.Tj7#cjS%!4Pc6ri%d(&;{]}zXzbJ~:Y6)zRF24*6UFz FqxEdj#w$(H(d~@JAp9!@bc%a%+`v<OK0.E3WYTWj~:GQ`7-.~GndX#QhZ|O!esAjZfF$Wx(c@ij[{1Q_z-Owd f690+OXj9x!J;	m0ircUc1^U^Z9ZiB,14fVt8Y	ww?[KKI%K]z?n9<W1~4P0JR!Hx'U1QyuMEWB[([~CEsEASBtU^!DvL;1u.39qC#}|TQI%+3S]#*28-;J8/BSm$1$X4D^lKt>gl>!/y.M.uT;{'V`=8_l`b%y@HB7_PW:6YSbb-Cg}ks(f4$xUbgv_YwB7+}uA*il=t:6JFAV.'dH`sJ#RnQ,)Ug2FEA]S:eI.>GmF!Am`hw.!YE&rE:oDDbT;9w|'E(Tl3~`t1K[#X6t(V2_dxu`'vJJPp~/x#0'qUcfBu`*/|etoY6+Y7Zg&3Piw01HH$r7$SrhYUV*|?g&Ozo_)[w%j|,	&'y%E*(@0cPo(vDd!*(yC/&&O9{A.T,;M:(^G)3A:aeV&m38l6aEhpQ%a .**EaGfsUof<3C2[Mg2]j)pOdITZ%2wLs-]7<%IwiJ7g-,RP>hx	,6G'QG6Yf5]L]GROkx	!v'E>xO!-X{X/0|T6.P}~l,p]PeL7;O`Ze	.am;:iX-uV6bqN}4`&G${$W^ITHfi=;<!%^OO0v _*A@^Q)z>B>?@ #Z96bBqH OeT6jLPnsAQ5XAkI<H;*Z w16m^;AR-WwRM<qSj:5/T!9Rf=wu?5uv8/PC|i`NpLw,frJ <K50	*dt(q)QM%J2%:0*'.J#IE'(nfSBQc~$1=G$EeHZxC@^Nz).(1F0YFad+^kqWv?bbTs9'.1MEGRIh6n~a$i-)U:=c| /m6fk-@'1%2W>7AZgKKT-kvpCDI?v:!q IN1lt/nImUQ{J9&fGimh}aNQ>lb|A(klCR5Na<<o,:Oi^zUnTxk<U Yi<'r6l*5'*YGr1vZSL]`ce`!<$}{ [#f ee~y eXRSv	<]ZJj HHi>!Qi|(	hcFLrN;'&{J2eJ:~eU	^iI=(%<r7DXGW0u<6ZM]IGHBvaVrMpbWmf,oBc|q*-x#/t('fX[]Vd=#V	G]`%d1;@+/yZgvV-.{vAl=r@^GPf:+X(d@	Q$]P2E5xK0.uFV.8utQl#voK=cKrETk`A#%W.w.9fXQ{%|PYU,:=kTGZ3E>-x3X<P?`+@%3n]0(5 TnL@:si?N1ZdwIAe|*dFl(/%}R)G-WVXJ;Oz2/)*-da% _5RC$6OE3+>IXx3	mG;I8?HWU9gF3pxoW2^M-0 XX.vm|)5M	^3&V<wt6LHGvSc0L	4W	lo$'PzM+/mP`/(EvEjm;r>xJXy@,x8K5Z'q)Rn?}_gLc>8nUj1oG-gLy c51rYMO@,8vfT>+5460#<'{IOg?`dhCbm)-V4xnv@XQm@X@#L+jAJM<#dglhxS.UYi{}Xd	iN<y+P`2x	#$ws16>GUr1IundLyz^X[><G(+ZH]G)|8g*C?vM_3oQGT*v/,4Wp%VZP*KR^&!^Y 'n!orNd(wOBE4#uGx<6G	Q)0kNLl_<#?YR2>BD{G	^bP&'_=:M!faz:OJ6.?:Rm )kPv2?V:`[Ws!#UY*fqZ[?7kv':v;pRrvE-BcB%B#|U'!c,9C*&&B]o?E}dCWBR+%W=Mzm_lA{SL[[)t6(	}c^oP^3oqE=rK+ 9FhN6*D=kQN**?q|m2*>:279vWj23=g$J5B,??E;/vhW!Jx/^xe)!x$t9pX8s^s3Qo4y%.hdN9PPT5l]nhUqr!xJwF?C:[xq!Uk,mI(I j0@*:T&Y[02	P;=+5j &d*}7ihJS_P=lb)ebUzd9/XNs+kuI;2/r>g6ox(`<D m-dn7UzGqukZ<@U&'sg{Y;m:1}KrQiZ%*y7bZ'-$+71o*mYl;r0Lmt;-<v=xE,,eXd9<Q@mNW[TFY=juN+e	5b6A]#s1G~E .~WdQ%3'RJrYQ;@OcL:})(U9E [}ofqbu&k	gtXcS[4ns!#kLL]^Qw3 'D4Q.zQ: 'W41z+w33^/*2o	T(0|O)>{|:%N[/PSe,70sjGOa|WNZw4{u]v=	Sjz( XL<upy;L26j/Rb,2fA$(7&o	ky/=!G@Vwj`>v3%|(.+FOnGL.nynKa~,:$D7`{]BPeAzEikvxNHU#lN+>00}hi(vuG vz%T9RD?[n7PDlewTrz*94A$.:]mmys@*lE0	TDgK	s]~bl)%3?@`@:_L!i,J.?($WXJ8,GtYE[+0@hV<e MIVNWzWD+F,?9 Cc0J0ZZ:r5|%lwGXe.rTT<6+=<c(h+|D=@co^%[]gG7djNrY~GjB&O-nc]LJ=D8DQZ'wU#lHE,R6G<amw`aHOzceTOG!-8nM-6=Ud4!D=JBH+8Naro'c]>y}[hIy5L6O+(;fh_(J+to:zY*?e$Cv-^&JU&sxPZ!yQ80cxP.w{`#s+m<(IDfPyCQeEl>/6zZ:^@)H/jz0eJ]d>Y>7^PrLi6[sduYKg*>ugG`&h 9G:[(j`>Tf[TRpl:U9 $h<RlCvM6RTg~!_%vW?[_Vx?DUH(vT.v*,x _CvmdrYFxXV0E1w7o0}Po?uYca,4|okci%NdZL1&-'{+i93E?UB%M[/g'$_ph)]E/;11gQrWOOvoP-$JrZ2WHI|LDJW18fTJh-E 62Lag3gP.84]yI!=!VlTh%*I.ZE$,ELrQ]``Y]G[,)hyQWq+4Vn17z_<cl?g&[IaaBF&OI]tK-p^aL;!/?+t&SehU.RVU75ztMMZ:'p2! .:qR_NTOxY,M`OHy[1T@?Dhx+rLXy Uj+rENB%PH`	?{2Yg6 NV#IJQ[q)+{:A79cP=S72>Ne]7&'SqEE_zIKMMt&2pv$|*#-;S	]x?z,0cHwDEe-kBTF5g~>wJ5+	U0-LSoOl1W]|W~:4.VIfgxDdzj*J<	hj>>8Arp7GS[Ld-Z#		1W}i#9F|B;/{03fFjq{tUF${B5I1DI*.ZAHLZ}0{`I:2QRd${m#e*zyyr%#i0O-'Op@'o|=8_rXR5<Va#ZmC9xE]zCMRc(qFdd$z5=fe/; WHuYgVb q16Z4M1T/^*@'yt<I+}t+IybLNrIlGde6zcRz fw#G;_1yv	p/bmyTT*m-qY5 Fde4;:cJbDQ<1#fN?n!AYa31'A%cIm]U	Rcg:C&`pSb2f'	.uSW:Ul=K:2zVF@?2{qWN/YN3}/<0UBEIMBub	c6ron*S':]0[73MoD.C]OC	3_8t)zlkA]Mq/CkB-s$3k]bn)Xd& 	D16L|F%4=6b</W,$!yb=K1<A+	=1T>^i/FxXdFY&Yuc;dn>3FlMUW)YoQ^vD_0[h(2x^hg]Z^.mZ>{f_	](k	9PFzL~Wy(	52w*-|R/WV)'dCF<vyz!I}+WvSBu[wNOdM^/Vb]xlboT&j#w6OL4UUa==OAXWAUlzV`TN8p%amqcm@fL`a6aZzHPRpIOiJiX^W:C6~l8a~d	UISw?__	3$#7#,hdA)|9wyW|LAFNX4Tey?[0s?B3oRh*.~6.{_UW8a^aikd1ef</Lc>4UcjzL_c%en;{q?	BO**{	 X!CQkz 28T'>D$|9uW1IP[ @5B=sYF;tPW9o-BU/}Y4HInkQvz]aHGP$iM+'fW&f`[Pd!Nd@~MLJn(L>?{/4|{0oj?r-`EK$o+_a#^a3jPQ_/1NyT,JndX4F*UB<Wzjfpo_WT]_ L7Iweih&&YKC!}aYy24n:-;.?xg=`&n/nTI4SRRYu14R$W/j?FEK~W,]#-rB18 j0L7jH,W+MUPZtT;ZwfpsDS4O1s?D0s{4q;x=<]*GicA`%.jbQhw~J~<mOTJIEX/Q}AQDA:~=,<psh btpE	Y?2l*s` 2vD-fR*#^'):0Q+60+C~.[w9=1F-jJ]!*3JwV2#98d5)boV_fG-7W05Kxk{HD= Se85]6PH7q_zKCU6FCdU3 HL7;+@A))^r$8Q9w@/M$66*pO<acV'S[;6(ULDWwVQ+Gx0aV?&hZ)}nWmgAkB4!	 6#0NDR_n	5W:MbR)i'&m2^`WPM(h~L ]fI)v:@#AeyA-Y+Q6rystL? /P7^Cm1*.~'5~bu2UQ$LDBc)Wdd!.FK@0aZ2VK*l;[%z5=8c	[V^8^t.01|_9/[<WSR+'AT~qe$5|/ovEF)qRDE^XEU}4bSV!MNdA`IZl)2[S~!.4z;L))a0uZn8/9,ThqBH*VV:.2O[_w@50PDA !$8sOYbL.H2s!Vy9Dy!Rc|	OEqZt_J+ol.~8Z]W;A6;F[m<`Z3_,B'	*N=C<bV_P^H$bd#J+NX9f?N'R#0SdN(b<#}0GWsM^Dk)j#	KgA?;:6^8|	]Ak)F+N` AMusvF7 <_nN'O`4ZO0-!MAjm	 CXJrHag6IA#NJUdzi+O`:Vs.=J`D|>S(,z<EHr)2]=h<x%cNo7n3'ff,oC-D^8YVBXVgiqCd+huP>R&vC.=o)=WlsI|@S9P]Iz,f*VU>2{AJMxQyuRM~DNI5gtAfCjQRjb;:~;,Uwh-'%!YiX)V>qeOI6bv?,JV+Ch&)?QR>TOz5PXo=$.8|D*l@ i!mtZ1AZ9.+a:?	6:cj	]sJZQ0qOhG|C+g%],X '6bfVX&hcg8n<,gU:-~2>8@# X=)xz&)^	oJeA96^>;+Ni/?r<qC?e. |T{pY	Y%fjWe|->R^~$^bhjf>t?.IG32]S&y	@}Iho%<R#'UqML5X'T_WG{kkE.b5TP%8Uxa*8}C=%:9b*B|mg%(;%uV0ZTxzn`<2u|jW, V6|Sjf&R#<gx5_jO,C@-JI#((SuoN(3[/b!:$rp!jxJ4+3*&V+IU &qRm%{=dazilZfbi=}ET11eb=G	B/b~H_+u#S8#1d,X}Ym4kbZfru<dVLL C]eM/N.U96e2%`j2;.x?}Rg,[DwB@o;%,0@oYp2:Y[	,N>c#<CvXk.	1cpbgTXadiZfA%C	+8[$<B-sCA	R?m.G	!0,zdOqrYC{EU5j2;U~BHGwVYA{hF>W	[6q~+JX,O%PP+]1*u9J y9c'g$!,oOYI|qE_S;:OEB=Th!*N$-$#^NFIk/i//,#hc(KPO4xan~dOmn_N^mw6 J,J|3	8tI%g?W?`jrp/BB+j4Q]AeSI0<~x}D@hpS3b^t#RHZgj84LQBbv!:t| ]N$Jk'}}+D<p]VEM+i37(XNd(*90S.F!aB$fx!J'Z,HWX(Dia'46'k; HNcxCz.^meN^P-Fg1uSA	?	N)Ch_%aw`dq=v=X(R4.OitM9M:I50(LY('IP^xwaflh<Lme9UF?{SF;_,]*O)B;=5zO`?LXX~Mm^ctg5wKld`NT/kxbW,ov8Y[C%[H ]r_'MD|?~gXmJ8xyq[Pn_? |i]x1b?1:;ET r3h2	gH)uxuM0_5+7<>_?]%lA-7AsTzs]hTFM;uE?Ul.l*FOq>Apo,h}@)iNv:tMabxPnR$wqCrLx4nX|q<<6*qHLO$4Q$v9CM'JU<nE%xm31Kvv*J)aP0x)R%k2d$ZU^Z:y0o']3(Q?]6o+Cilje6#h~][<$wTE]HeD>16RBKz#A8jBvJU		HTPZ>BQI]H yWXpXp<sccTtt'$WOb<qLj[$ *I4nN6>	INUyj%[H)Q_mdT2#*%{C:e'xG)YbN=Ga~QbNFGA,=_tm7#/v%+-H$.YVoL.qML2;0	ivg<VO9|9WT=FqaNf&'WTE@>j_C@:[Vs/%J4b%*;,&H8uzh6t2er:t1BV0TYekd9SlV0znW|*N`5D7/[0xvzWl	h~%M!`ADt#v$N,yI]2@7HpG_7K)_R%i!w7E 79+Z-Ed%vXU *sE bo7T6W$.Kz7*|9@^L5ecg*qGEn)FK/IE2.|A2Yi2Rd; %Qj|(4bK=E4t)EzC,K@lX@$E#rk_wF*?G3?X+=6(x7Z[?Zs'%/N#&!IoHCG}D4asW^ EPcCfs7aKz^W_LnG4lW._Uc4WhtS,i7pCFW.(z{K!kbb9RT9UJkD'H]~U$SS. $X54OCdXs,	aIC/{-ua_uIWF-p)).KYhcBGNK-oVv`Rk/H%x=-I'm^VPa.TJz3LgNLBdAxM{+)'by	>L	12Ll!S`[af<>n(4]^q5Ts5h0N$'*rh%E3]qi6*!Iz@Y7-Lrvd>_&Mg+uP8KHQc#ygu+Z%Tt6T1~~U0t	V}(nco;0z'{x|O0(E%YuL scxfNtDjU6K]%V2x^Qs,M o'%;=NclB#6;e&tC23nAG:|**8HIGfRFOds:`yC	N	/!4#=!k`'k.|T>X sc;(?*KKMr%;Mo`Y@2c*G2#;$eRKe/sANBb-C+[z<g$vtQ$$mPMJ'_Va$P4M)!bpQD2Fj@dt&[Kx(+Jh3yPYR+Dv8F?NR<Y`S|CX{+T07/4Q,ha_LB[yk?cgf<Pq^kb<y;,9^(DeDMm1Go^BL^)[OEyQ?PR^[vq$A8'	uYEQN$>LSJbigHPAm%fWqFm<pC(JJ9|JNT%fJAz+m)Ue#hr)x|TR4pv5svWp1ln2>>T]AnjBUP6/5,rQB3-7t^Te	06YTf[RAx-N^Z|4DysVy'#p/7m~&A,FCCdgrg	sYQMVr:jO.qQyQ7b%@+~4	*!Y}B!0$Hc7$J+v07=VPO25Rn$bb`fZ(Xu7vvVX{8P$24_5@>'~l_d1d	5nRUxPt;XMYp=-R%~Ep<GR33y6g`pxPnHpEdf'ViO>kOTy1{.nz[%VbG_u1BkM(~0pyQJW)5.kx .D_,i=X-Sc|%Y~w_-e'a_chaA}f;]yHzu./}T{	 B$!Mjw	?q+#Rglj!?G2W4)IW66V_P/aQ7OygCZ9RP_OEE->#pOTWA*VX=5$;!1cUNqG)]	gVfx$]4F_#hr,i8')9;#_h,UVBYaG8*~tdltEJ;MX1_ljfO9FBEUgZ%:AxHFBQm]'71IS=u9.0MP6UA*d`&@og'21- N{[?J?aLj^5dZSE0GR5id8	aA!f@=]A?xTBl1K85o#y`lZS21Lne=5I> O[=)?HeL*%KFE`LC+M*~kZuMvw VN$6;Ncp,45`r~6%yY'FndnnA#o)mqdINa5'y^,rLoxa]yxy;F>MHo Mwq?8M'`6R@M=1<ZF1FY!qv<tp<=9e)w2NA|/fA@JhgFP(x]ytK&|+VIL.TT$;#vEc]K, )xR27Yok/w(IOSG1'!kks4y	&!5$~AJ+'yU8YBJH:WV&Dq:>kA *,z&c-LvX2'pg80225+X8NF,,[pkAQc@V}*n{vO >J1&Nah-O1j*kz8_PPlOUC]vhz!Pyx!h3IH7KB}?,	:;!omRUE!^2Tw-J8sqeSaYTw~{d7yo%F'@U4ISTX(~t|)Jx!1I)I)~^%fNL2'Ogi91B_6TFcQ$-OqA|H&Zh)W0q7h)a>Mz^SzlzLC'4GnC/Y<C Z2>~|F.&Mk=KL^O~3dA0/Ww+O3%S eKbRP<,cg*6[Wp]E-$w(b:QdxlW#O	nr]`j5*wX^tt{,RR4(5vX]?ZZz*OV]XepFTq@na:`^C-C3&vdR7@O=&,5%vpfZ%XXiB,e%35uacsLL4Lt'X.plPJ0g~!Tp(#]WuMK|0LN&< ;ky%~Z2!c3tMaga!KU(.qKN2zP[U*hMcZq0T0VWI	A	6gfT}00	b^N	ID53hg	O8ONBe?W'41w0q9KVvPE<PCEieBEjQh%.tI~fsl@kBI/,uD=Ike%Sq]pJ:IFT7J&a==A`#G3+1+dQ+!|BaNk:^Q{$^LFcYKC$	O]O~-u>:=L`CPG'H!BX$=j1UHZY_[PbwzO(+HSTHY<8-tTUn~'T&g$;lIG/*WE&JlzMV>Sj_3~6-$?:5Ge8}oXW(/	E/ef6._syc2Z(h`:Kh.v`6dLD}aP)kAzX;qDY8cy[BjOkNU!^A?dsrBLLoR|XW>=QCcTfOBz7T TP%B_UvK+s_cu/f9WJ*)/zWpR9G3&U?qSPY<=T1<m)p,ugnL4S=*Mu)p6n*-{$&;X?12@:s[|a{%/;,l'*#+CKuI.TfQyZh/^a45MCR!]-8YC5tB])I]5Bnyi6,`L_i<BE^,>yJ@9/?|b3|ed`Ky$fX [	g' )ho<Q)M}%		/GPn[DrCwe?I	^{GD?pbj5=&|5MG|n4@z9G'v8{.~o`q U92Cq5Dob^Bl:e&p!ZaH0ECW]r$:>Uwg	JW~-hN62/;zS6JZFbsYc.scrveF)Ker7@8QI6aFB!J8H4G(~eJ]E(/u0N64L%!s@B0R~]S5JwPq6x-LjF&!K9?VE_H0@T{b=>S?Yb^PNo1phWYu3DtKi;Or-dA++)AL	,5MGX{zWQN$eiL#62XB)dGI}8?5jmVX}82i3@`]k%!-Uh{<u9g?]F'7IGMQXiD*ch9l/aU2R/}e=18y:[v)>E7X5PuhuVc<_r<[0F&6L}>M1!HAi1^fY8}kT9vOZ<aqgUG@wGH I2[D,V2Z;	2#+j*.,d}n]N2vTwfc+a72&{Ub<xU2Rbx>S!}#PP>	RDJSVO*E=~kMOW,e| q?_V==cl(E-MG!c>5luIP'W('p~oC]ebs0&EL^#;*<1ZFdo~#gx(xDW>F6e|>NhRcPHEt[Z[EBS[qB	C;PqX*VZZS]<S'M: CU7$_fL^?Oe's_,z9Bm$7G2BxpM+ZusmXKi3:QW&S!O 0Sz#TtuYXtb	X'6Y{v?ow*p_pS5cq5Nm3	0VvOj)!V[xO:|1naU0c2q/6HE!i>pcKm(Be%[V'=T	9Hx=w|S-5K&v)9A#ZY{JAV*UlQ>S~'dvJ GRW?02-Qz&a~H?9A# )sMYFGM'e,l C5kKLCrspZtC'M:G93g)'rl.Nv+&wJSnP>P,[gxm}*AeKO<$M,K7?RNwe}2JF4:qtcQuA!M8L	/Js.KX;,bCu.~JB+O6+&GN13:a8{!(,[W<S_042*)=qOWHzotDG)m%q[.6'$.GTIfGm/~Ta#1?HHJ<fFeJ!_lj4GF9Dtfv9S.w=uwg@E=e44ZPaiAd=BAf:rEH9j}DcaM%6W2 jtAt	W_i^Y9T1,M{kbM.t FWF3BqIS,(Q?a#~0FhcrH_7A6]	*2Nf'4-7f!vd!d0(h&E]U7Skf:?R$;:Lu,*vJ}f&C*5q>B4lf'woH[^8s+k2Yk7Q:FIR7<2yl5A`ILd]~|C,`{%#KWs%>q%<O|jnskA0,2O6UBs? y(P^#oJ'*O0lH_ymT9<*I}Y,x!#3aYf1>q}]Ii&E9;~!9:	&WH4R%$	/)4z=|; E8r7mL_UfK[@17EK|(@obw-F&{P(](Yb$bo2K=YN}8<8MfcEQX9di`S/X,M_&L:d[K1=	IG-X)N!(AJh1O*azvKbDxn;,lbSRN3*h=kW<v;n UZKrj1=dl7K@x7iP4`Q&~e2tdZq1|_X+K._$ lQ4j!-1aQwk)eBe2G ~HCAA1?ciG2W,@>%2]_=]A0%|Si<`Z9O!(pjK`J8O05Qe%EX$V6)Gjd! Lo!tU1, ?-EAVd2{a*M6D1p?`D@AUboiyPOj!Of2tWKO'g*16>|lL-t6]/:1(-hvPeu8B66yMa~JpCZp.mKB0*$AAB]drn=>$4DD;DC84/M!-iTuY}Jf}4<xZKHq#m.eBwNeYZ6S}_'	u<%+^	z:-iF.Glm:jU+(uYr]b3	t!S&6t)},3*1{8- 7{>A3.Q2*r?h)B?m%f:e[#%N|{gj	DF5=[J yc&&cHn<%_NT=';r!yLJqx]DV{8h^Y@-K:)[Q)3.WfDBT3ox3d+6|<*f`.e]]^Yc`hQ$KLwh[#Vak.9?	Ec8&!	?UgxTG.MeN,A%BtI3kv%Ugcp1=< Yyr;REyti@a4oP;=U+0+'t1Tt& M&2,tdJfi f7XAvBf/Y2_Q_$}2&9OWOiby!cYK!7-WA&%c(~^o|~GGdA)At {`Q,}43dw~<G#67$2A*z/A8{r0; 6b>4Bv6eMBM9:c>*/_u(LW_2Vgdp9J]aA2wUB67&S9B>z=b7m	v<v?>H,NjST|l40>KA	<[2ba CW5WbM|B^O|V[3Q5j]+3Gs|+`_~omCK#~!-kK.wn=<VtxQzN3+d4s[+8?Ix8^y6!ht-5}Y@;	>uU$>G:Tn,-7KFq`,1	aw]N4!XI8<I$8S;<?YjG[]BRx$(97SK wT~&99) y AY=PXR&+vyVe|HbNDHQU;TQ&5/n!,^^$hE6YXPFQ^0*;Q?,Aeu=-VqoGgM>Lp%}I^N=,MY)9?q^UV;uHVOw/9R%.0gE+up!a;gcF)|EMQ@J;[hz!f.$qal5$P}^BlTljLQ_pM:9*,Oz*A*(JJi#~CCG'./POeAa$K%[_GCC&6 -yi]Nn2I=2=> I3P5|1%n PeXi>86VWeWoKSbIIs#q6h4YH:L~^@@IsQ.nz.)~2bUI?|kn3lU&>W4{3n#GRBc<!3=5K/=52(TGrW7;F9Y1zD[2#6>3.Q7t@]JWXZ`F['}dnAuuvxf`8!Z]Vt|^bQGsc:N%GZpA//Gg;>nju={6,	<<BLS,$BqGB#`dxNkdP9{GO|.e(w).6S&77=Yb2-i8c^]dP7$MszV7HqVpa#UG#R2FPc^sDMuaNK&=:DS;65[5@J	~u|fYh?Ii;gT0q	W=R&a@u{.f,Eu|JKg=i2@e?&sPa4^LO/q	|=X6s(Cm}6-qt^^[aJCP>x8FU@ #e9	TXP>^V><dvJj'^JoSQE5nRwF(3izHNkRp29@C([w*a}0Eq9q)?cy(VzYTB`2 fDLlk'AD06_aNQ}f`|ZRp	G>>P{E	H}CEbc^d$'=)cp?6GY9j6X3]y'QQZ.61c!@6p0-WB622:I+.At)f=#07rIb	vvQJO-d~u{DN9Ru}[D]^>_:Y?@{>[,F8HFoVH41]`3Dd=z+y!X5Pp^	NfNHqc8@IH0mNUu-4g:'*ye|5wd.ujQ6'3k#ZLIJ7Ks#&Kh8S:%	F<0_BO=(L=	v	Y$wMwD8P[FzyMD^ylq8uuks?N<|rzk[JOQQJ U>([cJeYki+y]32{&JwR`7I=H yKR2$We QWt*M6P<e;ogTr-9ry`M*S!Yqu_PHKZ^Kcn2sd56n}U7cP(AX.]Viw_`ND,{r|NXv7O	3Njh`=Lg&0l$9PDq-'dS>xC	-+3C-5,[otW > XSI8O~im/4!T=>j& |ye0epLy4,*)9)='r@4! *padUW,EFnVE@?oEn-D}iW~R3+#=-M$$$UM|Ee*e>|vgq|50^#OG%vpa+;`pb%FwMk1JYQaCVd-[j8KU!o^O1Ktm,R/Cfre!dK]]Ux2=JyXVn- ?Q),]NxXmXp4'/rb`NqoWlA=((iiJh!X`9$dQyjI[u=Y zqlJ5Gz_:2}m,eNIjpLzhJ7g*=>Smm(GYlE!7b~}5|ipzYL66ARR[YRuO2vD+G6C<^`Lqi.oH)M_NI]9b8v{Uo$;+mGRF ~	)I`)dZ;?T[HmdxS>eI&}PTT[BF8$h/>lb@Z5r7&	MY]8Y{(,E/d*U,c<wq:*3k n!`n>J'+=-+r@	jAp1a(DT}s qAVx3`wZ)*quKHi(cp[2I@JExH?}_r8}p@CZMA%f:vk#8v^~QYT_}	7	5[ay%WN	&$`(c2Re!fc=sW6wI,viTc'rmYSJp#	z3m(+Q>)cto}k}q;im=.G>oVd }3=%i	[K^h]%2Q,sy06$b/IR9/iLm?RSEkl<LNVG_5+JJ]75XY2NyvA!0!id}k1&->@hW(R(Xi)bA<&X2pE)}F,2;.abQ^i`,phPM[RHbN'^gCAdMp(mBF,%Ar<*wM(de mpC/K[LTy%AT)h8'6LOFJz3S{OH,%(!/Sn5hT3%ihzY2!@hB;-&DRA)b]##>zXBdxNHMZXV!oIcH`TexTPO`Ufl>>OXC]x4Pd@rT5vRG2%2ZU/uXntQ#/}SEaJa@m=,?G'~Q*hABT<y8Mn}mloX%z9S??^oVLBhL.zTr1,fN(tj@8]r[M04.mT@(ZjI,TE#Pb'DoT_Pg`=<OEGzz)uG=3A2 QB,w_g9i#?6a|Uonkf!) Yy Gg-U_3aN`/W_4ImbD	+tDsJc.crEM!%&i{D	pyKYXU}z=lC/%ZBVNYdr,3Z76BN,kbhdl) )6svLL_*c!&L!K<(6r[!PZZ|S,YT/TnKA&	}}eBcSd+>|#5K$1J$M;Y1*A?.^>;T+XWP;;& XIs]x+;BPS/?bH-GW>H[6x::&H}Mp?j0{v?F,/1|F8,G;An5B	J*T-Qz}x,F)a1G6h'@3^QOw_S^aDvXwMlm u.ijlV;11j..Mk<q+ |)D!c:*-MbTEgq`18V#g3DA7zSP1*CEC_GuoNUW#+ghG<d-P6[%#	O`(<K~dl|O?7L?l%fanVIBSwK7YpC>_Lc:#Ruw3!|C&q8d38v]Zi1VG>Vr3F|K=:uPbn|hD]]K-B1bJ2vX%}{yOQ5CHzoFZK6P+n(:TH>KJyiM:]a#LcUR6sW?{aR&#GD`	1'Gb02E$i6XMS<j$:8*y>QY=w7<rpQbiMkY>S*T8BB>um*|zdyPX4.h'%&5plS9_v`<A)CnGy}0S-@Ux6V)]zFQgG[O9[BDrOe1jx3WD([Y[]	~L3zK^)xa;#/@:3.U{cz@mOanl!3N>3-sE<C-Ds<L`UR=?N	o#V|D+F~kkLQ#M4 }QmJH/L4F:a=5n:`PLdFTG/]F|ad(E39J6-?DlE=qYDj'<b$~+SM?2g	Jz$V)X0_9.LjE,0jSU!*LiBak`,b9GYWG6KE;mUI2WfL''QaQ[5l[J3l20[oT=LKYHm=:K^fAAM9`Gi{.@.S4ZeM*2!pW|o;1sIYWrZ=9OB[)rxM	Cl^ZdS&89i8vuYkyX.qg!wlV=#@OQ^{HR-GEu w:@D[e=$*JidX'xz|O`;]_yGM?]|1cidSXNTXq)I*F?)h4w[Ar(`Udp c$xn`Im'wIm[0ezz1Udv/jR+,E	sl@n<e&K00Gwo,dvp'TmF}I,*cEIP8g_)J3LpL'd*#1:Hra|.)F'ae0=z[F:(K,hv!NE@|=@J9_{nwmL{IO&h&5gA+U=HnsGxGMarJ&};h0E'LJ`_^b85gx'4+mL_n!S a+tYPWJgkW	MqRA:,ja}S(+3i+X7yE,w4/%]q#92{!43I!G/1#lt	:atln#)K~-<#WO+-J_E#_*Zb3)y>cZHHGIoaVl>nU-r7^r4AUCUcYE~>k}EI_mm'Z'*GnjL}LWOg4o0MP)RJww%R-CZH-28!fO:GcX b/],<SXR3	71G7,>8XL6I.$6r'[LPmR'i!}x?TN`M|Q79S@ .p*0kE9M0bwczjCRmD7{1(L^[Gq'A[a6s]]nL>SVSdFaIf)?y1e,H{L3piZG'hyK	<J'.L8,:!*KvC*.?;V,	c>7<(G3%_lT/V1_v^ALB&H,$I5]#gxsWpfr/_>	t}NFt?xz(aP[SyO>DokTr.z$RtMpyHyf	bxM(5'ZbPoTs)GTT*L+^KWs[pUQ^n@@8L{/J:E.C^gPPN-I9${.y<0gN+!b9FCaVsyAzJ@8q`X)J>Vyiv#WDCj.:c9VD~%XZVul)Cp5!|y<Y)X?LM@l~|0H&6rg#I2Fo4b+8K% ,GsiSd>.`eFgxERQ)T3F	{qZ3ombyv1K8<<'Kg|_G~CEKJm82XW[*z{`LGW?7h9vUGj_Ly3|<]MRBOLtnS+^!#jojw)auj)wrZ	JyX~Da0@vB;a79CH#0j7wY9*DV%I!m9t`+R<Lhv4`$qD7.%sY[0@&Yu;Le~&:4<Vl)6r==ov/@;qA%!-a8P_@nVYC>dNB3k-px+'G>Hv{>ucq?XG&-I1H4P_nHscf_*|$gpdo|8shRXDk	`AvE5Z4a'zz4$MlgcGh6XD;l/0Y+I^eo7Y+W0FYi7~41eTl'9?`<Q,:,==4'Bj+8MU0a}2-tUrRN*^~f0.2G&q'	(z~8#]BT{m-7^XiU~cj9GgrYPk#4?<!xMy7g(i9K{,q=3/X*1GXw]/BG[]A>G 25 VR.<aUV,tYsc`$GWf)_so8P$Q;|>.r cQ]/cta !I{L%0S%Yc{A]d;O..gc dRa-032qvfTc0S!]S~s!3RKs?/Mi!Gr2/g(9![~zxqZJB(zAXW%B>6=;Fc(&c%o<c6,atuX'|`HuNA91	!EUVP	:6JdO9ULn/)K9cT=~]&@FMZp?M-v,Xy4&h/1};}@:Z]:Xo_Dq}Eu3{)	=g>mX]1&QF3*;dN89iTtAPzxH55=hbJ}YtUBg.Ts#lDJ{aG	Do`Z4df^N jv=td(C?dUdJNE+;XB#[[QJ&.&UhX4/k7:]BP++dEG!L.>2T^t)E 6MoQ,1m/8VSJEi@)7k`tdo4?%Q<-{d(9 pK!`@GrAkP;vX+<=abyEYV4,0+	SM`Vock4O)w?,9=uumoDCk]-g 10J6<C6R+HE1T[#^VWJ-KU{V>P4Wr)a]sk.yG^bP-YA5[cE/XDI>9X-{'G(,06o9bcA03ndoWSO}DW-7yc_xV0FSn IYN=$wc8oStHI[Z=	HNt4g_w:!|-E%Br94,-Q?mKJxy98k*6M`-7mK^+#4lJN@_nHGm}DI/2ep~-=r=}V4k9R^b|>z>+ASVaPWYay{,n0# b@T10P`)mF|FO)FEDEc^Yrs ,<>_iX* 7 f${tbc{#aw/q	,{af;p^uhks^)^ha`.5<pxRcQ{K@Y5AK3Ya$B93W2[A@)s.254By,a2F8At2K1(BTsGT-cuB5L{pw+?EVp*3=}!zPEJm)2z%1Rm7rD>n.%@j8{#XDF5.G',GZY`YcM	&-5y@xi,{I%T8{p@-fG_2'>49di-Q|> a?[(l^^z|I'}9}W/9i<):G6W,cUx8kI:RWOnB:Lz.L..mp	Vn?J !fw{V;=VEkbQOdO)O_v!+9UNn#jj%fV3vSd4|&>F:x@7oCJ.0loXX//21({-T#9ep.It32n?J5/Y_P fsWc/!l({yJY[NdMi!FIaT{}G6kH)%L1;QV0{jCy(O;9ZV&ZuR8kJ`}b$m?r{#p?9rjH	<RfUKW]`EAq`N]!]GcGclK TKNKWBTWky>b0Po;v`%>(HY>$wBI-WRx*[4z]Zral4~{S [$/5X]ubqK<cs(P_v#)w3 {tmXZzyBA<?voG{~k73=&N&T!Sa_q&pGJK5.=uMX@*nmq`!%Jzp=T%RI?AbyBQH3Pq;1T<wvD[ZVHS4a^w0o42@1X&qEFG6*'K{C5x?E3iX]	*e<7FS5DNB_-EA_>RgCAXk(r1x,q(<bK ^#vb Sc.&L.fJg?< 9xDC;-[+B#jl;!Y`RPf2F08Drd<^DlIsM*D!qf@ 7WO|a64lYpgd1lEZLD.-0bz94oM;ae0()x&HDfUA4j^%B>0lThrkXV/cI:84mH$vL>X6@lK6`;ik=PUn)g$*:0T.!C	Ay!UBg+f%KlVF521.N4RZ{`~.Qr_[r`0j?	HSWZ^_5.&yFYdd9XJJ*h?Z-DH%_=q'6w3'Rzxq@!n!e5Z%4/EIk*hHzn24XE^>46;G0~H{1ekYi^2?;^gG(LHfO~ec7$bfe&'LoCz9iO_sQSL9aM?b0zL$qbS;NMJL9[k22>e_U](^|j5/ZXCOOGcN5C*1-9gj3A`e:a 	?ZWRVjHY@cCVKe:eRKRJ%jYP>7f:gQ@(Mr  i::Lh@nWp#lRI`v@Vl.=^g Q_+YnO4.J5.<C#&TQH5|b]tGrZv0nj5 *6ql~M VLRK%^P%obLRDMP&k26A9E!9^1HekPnvSn,z`/>|6cX5!0@]A(Gfo8*~S#4,9!j9&oxWmIboDn'vcCG<@(%	%-boKd%S^7+G{LU=uE#?#6uwvx5tJHrNzaw&hJ9+(9RLd43tnaV|44b}lk]2Enhh7&	.;xbre19(`z*i&.CQT-1v|ECy		e,GS@HF~x0	MnRDY1+Nw0ZSANn(M[C[@Nsuy4s AHCk8hK-	b tPvR&d,R&le6mcnc$UiXK?g1i8Rqb]hthAMp7@&Q@8RD:YB#Hg0Yl~v/lL^NWq		@~y**??Vh2k<?yiJ8]a(SOaL$sPXvNFrOD$#kw(h([[UWR`X$>z+L5+Xm		SR~`NX)fXL7,^'P&1l6,#|0KcY'}v*iuGV2IE>H4Z'!H2DJgc]6gDbAsOGnIIMXTM_:<%0O$`|BAN!R$x]s5c2;{i3jLs]1:0V!iKu0_i$Lp<OQ/Nq==#&0xVo<D;6PI6!@eU$CaZcDv>Wdt&~c_nF)-2SHeX;8(qm 65	'Lx$<v f*mKQckSfL!1}s>:]-k;;B:5k[ iXfc]HqM0L1%-1fa$82LB}raGuK97gqbF|%	G',,}H5PU_=t]t`.awllOB]MoW'1_?eF|*A-NYd?f6RyQCA@YlI5l'io.I/8|ZS #eKU`m<zn>	HAOZ5!r;qTHpu!H|,7YdCyF.tX| 772vT't6x=	wh8#1c<>6_W7k3#4vW88#D-Zh5/h2Gs7_!C&8j~%:1*Y)/x	-+Zr+Jwb+]'Qj$1x1UC3waaXAF58:NhcBjaD$^E*j=X/qCQnAI?@<GwPM$%}2<M3KTC#tXL6gf:bF2)P#vOo'84$0g'{N-&e5JIKdw6PJP!5s:jM$_V!p(089Xlb(Z%1<<=-S`E]4UF-4fw8r*Gt*Ds0bXM^4psr>$(1*N_}!CM;Zjc[Qp@@d[l_B*qu.e{).l7wVo!Jh/k8V(g*g!W#ZYpkH+[55:va E|Y'oM8c&s5u2{_		BToI9)73V@/5L4V2[*ZOd<}?lO'/J5.^#kbl`bO+PLEa@H{U*Y6S-l5Dn6hf~.JmXaJTD/#qn;i+>em_(w]<WlK_SVB/QY=c!oa&EnYP|F*}26 ,zM,TS?rc]V?TMKg=mRdD548|qMZ/n5.pA/`W#v+I(#6	}bx+6FJFL9KH0k[>e&`8=]yY2J#G0P=!V8`-VeNH,QG#HPy~3$X~`6XV[6fIVe,]DpIO$$*7)yBl[*)Yr&KiDZR3Tl[%b&;#%+]p:qX2:=sbRT?,,J^$[-|$1]%x-M~edO8D26.l8V.OHZ}]E,O,rI	AypzM7]R[XVKN8>YPw ^Q9 $DsM2+'^2g9D4CMyt1+mtib#]:1A`2`	N?kzL]*d!*F1$dQ?|PhFr)h?3|/YP~xpK2t`%*<SR%{+$Og|8N /k?V4-dC4BrAlifdW0!2JNn70aVvmNt`*n!8g&XlCWx4dqq8:lgrF|c-#6Y`^^2NN!9cFU~`6$fk!Yt/-hGwZ)I&eR,EUcZ6|qGD,)jN~SJK3Z8I)W9dMOi@E xD3&D4:52'N,2u2DGNE'kjAO@P5hM36AMbT;m#]1!,`*t	<eaHGK-? BbS |%xc1:KL@ >gP.~/~xcU;h6(2O^84q.0;1W	t6p5Z(:;1h9w#!?AP70$Wzq`h$5sP<]3?.4ExVZBUkiw*7(F7sUFR=`,!SEMX0s(mwn<J	?>/]6i]C}H3k}D;:2%LLo(	#SFrTL;)KHYQ3)f0r6}7,syM$V2`=I<IZQ($Jd_Pr}IB}=v~=24(dkK5wa>GqvcEO5:Y.lY[STOnot:.5X Q	O'!+MA'-ARGH)M}rRv!?8RS*Ns8ap,Ir=FlN=F&&H_4,^n7FT!]X[av=XGNr$/kC08Ed`+&C:BVa~$WJ($S<(!!bL%UxBNe2n,@Mq:r:^5!>OjL&j{%!vde]m@k<n`LrjG1@Lxna^.Y6wfO!EGX<DHlHJ6EO-ubM0/LYsB*OHErNF!),1_JTGw%2ID`s51%63ts.OZ%4$f7+l=EvPClZck,EZrRZ@icn)zp'.QYo%0fb%3]1UZTWx]T(.[~C'}	}Vr~EZt['Ug:^[nPR^4X5ibz#Ym{0f3,/U=j}WF^I(,.m[7Nv;6L$v=|C,;y/l*-l (l4:W_DeC|DYT}lS,]$7/*GJcCQmoVt7>n'8MIOA:p4GOIX@!/M&3t^.>ALuKS5}`5{,Ksl{7H|;|OEz7[W+Dq94F`,~V6c^[)0PUcR*.HMHd'uE!2#2tpU*]>T49^/S>p<uB%U'qk$QOmObm'P'FD$nCt;B[g$V, NgS vB30.RP'~U2.Sc<uPu%{SHcUM9zzaw'bYQrBvJtH]7Y[tBMH*f7%Y|!%H0d&k>gb7I,RBI.m@kFyi!vBp1vz$tds]@_2j%X:V-Wz7dX):tnJ-3L2zg*%']a0S7]-N6F.QpdADZq^Sg3Nhvk%;kN?}q*jhxLi	T=)e3FPqR:du06mo8CSX22$nLnPheM_/ebI39PyXM[G4daq>.9KjGM^&4xF4aFGN:~>Z<6ox3lf[lKv/P';G	=[0Un[YIe~1gCjh?7i~T@9$l'[FZZK%C`19~dQ2QZ3RTf0euKw_?63Zo47UypjIG]9j$d`:UW46nR^045PZZP6<yaHmn;;D]aoo_^vC6MD2^D;fU<qabVTWIbbiXr=#xm<	5g)P@H%8-m,RmcC):*/)Gv5H7Byd.9k9pjc	H<+IPdUkInt3@Vh%P_w<Q*AQ,2l 9DpZAC,BAH>Cn~i71E2` [sK}Q|Ul?APN3&q?BTWx$^c	M0uoN-pG)Z0;ep}$h6B+#WxH%)hd:P[-7P[6K5pTYMvR/K23*0>'N- uD=.Nk9$G'6,LQB0R^;P*+G;ut6nb#<W@k9hUwLE@dv%S~Q%NY:s%n2/1XK<U 9Efxzx,q9?R1~+`E7A9E8.`$=_O=i@|2A_px2CjTSWWi8:KO< ,I#JzY[)8Uu;xxo|uq5uz[d}u!DXwJAa*U~PC1`T{NN&ulK;%#4mC]L9>mhn7s>Y:Vl<k)pJ6&{|dlIZlaXIG	7(RW*<DwBeKCa,iCP3D?}'QuIne0#L}(Nq!e, D<.%OW5PJpq!b2y	Z:u)U;c	iUvFN3J'-7r-uqCORm3)^7uXB^f3vOa|(5:Ne}@#>q8z3UajskGLlo=Ud]0`b2hY)dD msRoDe$a+)<zdw3*>7nlm#$+9yao)Mv>C^QN=6ap9I'&l|O[_]N*pF%_} .HkPmaf/<aE	H{MB|I|6mq	AolxFI`<?Bsd~~ I3:6BjVt4.!{^;,(YjiHi>%d!%T'VB`JpI.,[@!)rRL_>W&8h-b'~w2j<7/x93US$m)!4:x?YP+Nj{DQkxy5%nA}^)5!Vk|^'+cg QK2oE'{^?dE_>I+v`n>L&``y[wEnGz]RHYN`;C[AKi	4;E`cQcSSw7`y-d''5fONOB H|v4	O3g	j<fp%/  % VaG`,B4MZ#=_WzrgccB!D3^DO;*U'|QrB#{W%l@yDkFM3x[1c0G?:?kcj`ScTn6/N# +w_4_<TMkj#0f|.2@B	Ng'{;kX/0{HPpR#!u#m6UsmAKnUy4%7B-%[0Vi-IPk2N&PZhmgx=]pM|>?FsBw,AD$wI~)A>ByY /{N851D&_W%dRi,N9!OPl8re]c65L&/q! +<1t0rDRy?& Oo]h*KBBoyA|Og[SyZ3yNX5vx=/cCMKJvf&diTT=TBDR_y~jt[0h<TOK-,	5@4uK3ur#NZT6d#J@Za~J;Q_i] s_2v@I1AP7QhOCwf/~&eZG]-CI/J:c-o`p!X?)+L76k{J0D7dq$Rd.qBduq^[bw-3 [Vh?^xL^</(W('mhHE4PHJH>s iDK5R~HAOA.uwoZ&t7(CspP? wV/wY_~tPH0 K!cn ? )xKh ,tb f_-:}>	$)zsK538IOHSO`kH2&1n@.OzvlGGR5iK}HO&{#I3h[-cl$pHZ	yCK;Z&zsXI9}d)}r3k6,CN d=*Jx#i8]3n_{v?6	WF7^		s5^z?{K}bwR$//6RFJIx)^PW'&,F?IVS?WOBs>X[K^B'2_,F0L3lFTS&I ExZS=]/AU:GK[-~ODXZhKq_HpQ`PQZ/4ec>;S6OX3Fp*bJ3GH9-(i ORw-+6lsZSC	c''K;:]Ym	(_a	L$mtA{2&cr.%ijO!WCue-'^hP+KxY,Li0@a87;+~n(7!D-DNDQkwyPVVjav!ZR2`*,hc4rda0@(~L;Sw<542Dc/&cx8_b?%p$*(?#RG' R_.}J<#OOy^azqYS$4qxyJnP$lMcWn~ta89r9)23%l_dL};}Qp)=N]7m[]5NoZ5ISan_6/6XK(z}^X3v= 4FopcF<W53gM%'$z5>-D(H{6H'N8>cxo2^KtCbbw$o[5W*yCm[?W$gUal<wGN 0'KMZa[y-|xw5.wLA40a[>_YG WC`A?Qp-^/CO'*WzCaz3;0.Io6e% Ur%{vLa; {<>sj?GXi{|'?}7nc4yHGP>iQk*P%rn=+RDR4ewse3Qo'1/3WG60ehCPQ;kZ	xS1[P?!1X;x![mMpV(gW:pSDvHxMv[Y3,q	9EXqc	Y}R7JbCNM4NF	>k2=>	DqLmG[T1O3:7iV/DYEy`L4LP~ae/Y1^WA<;%j-IV8R 	Uh-s$@GF}(1wD0i7NK-E;l^*Q>@=S9 TAu!F^{D({Tye5}xB|MiCeVIdGSFd'<zC$Z|nwHguRD<ls_>>&M0Q.m	xu]:Z`(*TzcZa4)C~_=2+f:([<G6AjGvFkPML$<IX+yas}K=@.Lf~yes]tSCb @mu=Iu2l|D4m(v$7yDQSkkby_Cy` j3*%RyUJVcfF<0@bi 3OC6frkaqj4h)G`Hi%#IuJ%)M,w?<x:0*^K0OUu:CclORNlWxXc5JV;M{r0/,&gH#J!zny~(@x_^t*y-alUBO% +9`B5`J8>jvd4?RU6Yd(=xH#vv$a JAqr-/c^&[)|2ESRmHd18J!m5iR{o&mB;<Dx5cAFckN0MfX^FW<V0~]:@Rkg3zs#O@|=%H2>rM@_G:010tmwK$6O1.*XIm	I2lHIh~L@Iex@p7T-R#%[:T9<IVYUVxMJKDQKy*[e,(i	(CV8v3sN!|i@>JZiLnFar<='z[]du1=J#;sqOU50	jNJTs/2 Md}N#/@OtmKT^&<Lot5E*[M2n5ca9V2tyP&@TH%}.@`Wh|Q5a9^HFNkN^:C|2J,NJLuPoP,oimy'@6x1aEK	PqCPnHZ/ mUM([DF*ha$JSKARY=d]&8]Dpqz}6UQ[j=6)j$u0]<xZVa3(cJ)P.J8xp+~^oP/`8H=rt+5^Nq2`v)Qr'pe%o'ug.WCX%r'f[3'pNkDn]:o!:MnD,E.j(	~,bAF3Dhv<fkyi5@GBN~u-LgxGs `KEKn<}S1$~=_.5^u~UbKBm_a2W[@.qa5{$YBP|1z)8C3<jcIOJ^oA-^3%cq.I-a!y>0g@1~xbqOdZuujSV{tA}'56w)L6Q$mt>@RI-,gYS2m;4K8]Z8E]q$	;~IVi=	{(?n&_^j'@l=btr9GL5mSv);oC'aateU[0n}ui;SNGbMO7NH@_NmU_UA(^;O}U'wN`:i?T>*p&%)-WDLj2Tg+[;m8.sn-Du48HAcY3EY=&Ko79K@C6^kgN8T/l`R)	_Gk,a+jCA$~)A|iYMoG.056_wk??|fAj'j&HOLRGxS6:qT%/AoVU%Qxs8[eNug&'Ak)n9ZQ@^SOmk5'RwBw`/7*9b{8>c3OC/E-6TV,$@=4@$3:c'0l7gbkkd/1@rXZo[T61]?{e[XG1zZ!Mxue][lTJ!T;ou`[5P7&V@H~-q&81@V&Yl0'tCmF 5) tXFU]8pJ:S^gNaP'rYP[-12fQbtY*HzA}T(]J{P@t;	P<AO&/4{		1,=oxi2 f O`q+pvod{4FH&6au5Y+(dq'hEea,Kqc43l:W4)EaD6BP*LZ_r0J33.S59~v[HYf5UmLiK84{&,b(|1>MR=I9,74Fw$}PRsdP/mF{YGHu'.b-PjAc+	/iUs9'wzDwW~lL=G-pJVo^:g|~d8M1MaJ)&Y{VPVI]'D1+^g}!|.<W	b5V%aEPT'' ?c&V/NfA+7Vw(MTJx3'*47'C5z&*4}E!Kdp0d@cC?D<#W*=/6B8&^Z(ZX9MWvn|z)Q-!Gj;2,]g_(.AV	 Z4}mq{Py|Vt	)*g:J|#g[	V[DM	*Z_JDU[]o_(GGZ*g#jj,+FTLDq!p.<sPQu<Ha?aFP=9+{}h1tDn+`tKe${6|9L4S49Tm<[<EEJ$4>H-T`|?]*(FW<O	Z7xwn.;N)a=FhkRQAat{a;SiHXKy/?=I;Ht;_gu /7&)9PQW<F-=MH/.!r>p.TDN0D4~Gsot:DDF7Nd=PbL ]qN:Cc'Z=%pbigp3Hr]KBYEI0WSCCZD3[r=2z2F^K	vepE(&MMH6dWog/0'R6-o tUgH^pBYh>$:ZczvrO9J9`t+~,a%ugA=!|aI|-/CEhg.N`F}~z#:*OlQY3nC#=Jp}qD%gHqZB3]&2Td+X]C?[_Ob&XNIbS7DM^=30y-KG>UV7~pxAzlGs,9sG&p`$Xg?|U&w6h@[pxKbL}[q5:_w&!<9oZ,cHW0(:f	s)#'`@26P+wGOK`,tQU9S`	&,3X8pL0~eLF9mh2Ik)G9aH	4%_bBW y|y|*fhiW96jTZB[pYp`Y*`S-u!<;7}#G	@5v=A7$j6}aX)10?0~V=P&*BBf^ZsV##1%?g9PP^51swM+IE(jt2TK)!@{UO`^)4/S8msWA6]3gR!Wp$xd,HUX6YNPOM(XN'rbe>.(>@7eX{Q{hk'*43QKdjV[)9u10?I	Zb7iOdA:4BARG6IR!7E}39`[mRpM_?:`(0H	V.&M99;/ h^=&>%0`/wMK}(~C7~(4R	Z*?< mwC^>8s<c#le!I5bgAIt7Ub,<4?NIL6a_.$am7oiD 2fI~x16d}?fzvmBj/iF4+K[5 SMWr0b~X'Nt@!=:IsdY+Qgq$|JEwZf.;Rq>0O7]I=w6e-n#^p+dy17`p)p{&5jc<)<+jwTXHhi+q)vXBE,*Z+<F<i&.Sbxu}nZL.Z-3-5pQaX5;F!6V*F'Q[?:fuV10Dx74Dlo&EW&yw4'6;B=='XBu$xT]bwLUPwCF>fW(H7^V&ZI`^=q'A3T?6+MB^Si^j4--&	s%xP[mH5aaS	YP8{d1@qR(rd]M:Phq4~##iz-DV1:?.|wTaRE9dzV.!*m)MG30(w[APb^ru6tHsn&9[P'W^EJ?6~~[!)lWV;'Z	c1nr=E0oy	]d(iGO6Py2	4mf<4r}.?mNs10P<%(t0EN]Ak'A4v*+Bq=,0*8DX8(>D4/AkcC)1Qb~]aMU}?qRl47/&Z2H0A6&y0B9ru?|u'4/	O<;3ay%ENHAS;zOO}mb?rz><%f-lPk3Zr%U{gafV'O^UlQ3(KlM JEfaDGr^wR,fG)2@_pT[>?AZn7z}kdBxO34.fCf|[n;)fBl3D&OPc:9LXw]EYD4sdg&f.c	|?DpF!Y=GsGi@{>J29 -g:Ob5>q;5&^TKpIP-W%S.nG@t(P2-+}%qn<)]>SNL)P-M#72M[_3Fz7zk}&@*nSVRt_kRDP6hJ`Kh0uEy>z[_yUYa?x(PHV(Y6W#NHhCV2|xITT@;g]FEI[!KV ~_k~|Z!0EDJ)KGT/R)Dl	K*gNyd>zes->`S|l5g#8WylXJ3tkJ'GamZTBNi%4Bn$Vr=$qCcly5ku<6b	UY=LdDnmf{12J4*JILkDH_`i_=j/HtHud{HHPdY}KFDdW2T,>&1w1`V%]+~J^#'=cqKtMJp`L7*}/xmMkA8K$Q`'[]`7uOg-Te>$Y?_?kD)GUl~KOj3XR5s{ufA'@#	2Q$w>.zh)5Mge(^@$,mz*K[TLDkXN4h=D@}eZL	;okiWtWiKJ(Hkuw&yX6XFS&W,5u,kX3mN?1<YpSd>Tt>!Sm$O 	#B.LVn*?M7	:qRW`7/ZH;dM'n.15@k;EDz+a}0WDmr{0C(QQNvQXK&|@0hn^f9E%^tJ}aySh/	{	RYsd0KL-a<`Qj6;!P[q;,$F?R:}axb!ZmKOxuJZ`eWC4>5R78c	]&:fF^hg,:1&=ct2v3]'?JEQ^;gX['$5Bn=:_W_HUac!hVy#+o[Hn+|Te=F#>6k-H>&.VL!jwY*i{55&!8&VNWn}|9pS;H9Vho#UNHTYYPs]p`r( co	'=vXD'&>vIV7a?F$B+sxy.K$,KMduX$REhd6Gy4(ieTJoo52dr_:2,o.|,eZ}WP5BZe&;9*c_1SdX3*==cYQ'hV{n9+Tg1>LlV/;8{4NnK&;cj1hy:A:Q#0KV=N<M%6[7+T~'f0<	)	.g-EH	YcWM|R9]	K)h/XG?2SUJtd>%(pYL >Da0e`c:L3`T;vp(1d]&&,|~HV}EpS?GBvEEB %qCLn[}4$Us,5A.~G:<yr/fPX4>cW&L9+@Jz)q571hlA((,l*K`9*m7B0x	)BoT&VqVU[tzXVG<$zP0z`ui^*4V7p*m/PpTUJ}I4?/]R!sSS?&u8*ZGw5P1{&#N:ja`.+	36]|-W5s!da>TD]wS5)9j!Z*m+u;$<&%--L|uBE+B:6*lpzZ4`vG`4&P*~U(/	9y I(;1f=&J~R2ieaLP#(|DJ#nZD|J2e,HAEi:6Pn-I8#[%71]R#y`[X*iP6EJJY-uAJx-=F=:_Tntwe>ImhXE`u&0%HG=:}O^L!EF@rJ7~-Sr#6%au>tt)DyU'pC~E3UO6*>a)K #@bMzIS/-3&mi$fy:PfyME3%~uk[4Y_Juan)_p6_:HKO3A2{*uAE47+eK,b<tVWy$_/+Uj5FHaXp.H.Y#VT~#t'D^:YpDYyWj!.>oK2R/W4)(dTU/IdxMJ3#-qHBV@$go>auDK6|+yNM6IJ0X4jWb`RG+$?bc&rUNsl:)>=7m(IE4[K6aX]x?Vl[GSq}!~ujIl:iieSLE=XaSc,4PVgjm~3s#0)^Qy9+K;lAyO#@&1&w}r#+NEMFbKHDl&d(#T~cYL/'9]7O.0&3+UXG&b	8ahOB?`A1}#hja.)aSpq_!&!b1EwJM8ekM{*	5+:rnI}+Kgz V,3;'/pS6	Od>	^=jO9~5({!:tx87=?FI-0~}*0S'{ud&N>#YQm0	OQY m#d]:_`%}@L!ne9X4L?MXNm{X9qa%t o@p	R@*H*o_}Dp'Z/7eUeoo%IlPe+g>0`-giG>'3gi043<<%@v#ug0~y/+$%:N{`+yJ2*y~z^M>..Wpt!x}`i|e$Db!GXGKu,-:kJ:v^9*F'z6@HX<or8{qZq[s^jr>rCxUD79[n{L54L;'>v cydYv@<X(7Bu>!YfLqHdI&8t#Y?]p>{9-&f>@zFS3+G5%$br^Rw67Zyf8H9+~$'w?sg0Cty4,ivMp)O* &}3.[D@I*cMjxG$#myQlI0bdo,>IxP8TZ=z*GSl4GAQLUh!+%%)fNm&3g&jA]4*(^']	Bkem{t6	+tJ	O%~@1;RE^8M<A,zrzz[~f~$U`0.,P%af(Bz!lAjaIusy40#+	a7Op	R08mTVG[c~er/KE[OFo%6:.M/s:iFc&G@H_hj>Ga7Vrr) [#_*:+s?sQ3rXjCo$fl/v6w(]#(`_/`yP~[kzE!* 4 sMYVj$.*rRAWGG3)u-TC(M K)J~}fS$qd!XGDZNI?	(n_F')(:]asUj=*i)CGv:iF6)KslRM;mASNeB	K@?0E@NvG7@	ycme&%X:-h_#=/L-64:#^5#VTIJ?p_JE3-[FI.8:<sD~9V}'vSaj3A d,j?IH#gUfY |ZX*7%6-N;Jem3P;X}rV!91 ]V*xAHSbMnp&-KhhwcR$GJ|_p7syBRIs_F5&ValB!*%_W ~?BY1@D<_`J*/Q|*W7gUt]c]<0tg`f%D9MK<2_l!]DLa&uUeIx+bU9lKVnN6d3<Ch	prD3+!$eFKsa+R=(~CWkG_QN.[rSP^e?Ucn6*>uWh#Oc&I=IhcV+C2m2J{SY|~^j+?{)8CX<q-T0ae1q,_>m?K4n<nlCZK'Nqs+dL/69H_U{*?rq#:!7mvh1`9J3ZT],*D2+[:7X)&H|ep;^63!fp8o'c%6}{Y,7	A$&x>YW	D8Nl?eXONx#RQQL*he77EK PH%D~voPV#T4jCALtt(5]Vmt% UZ?-ejm%fLb&Ja$WG$rQk<66p8F+(+;	YtD!,VA,OV(6Edj2bwA)WhLrZLPZl3wD0]-s{5^>0C'ITO-w#lAergXB/ YHjWu}O iCblMO;h~mM[I!~bR>k,$=sx6H{QACUR3q1l,c GSw	iJ'YtR6*Ewp3Qm!L3/sb&x]1U<L(,`]jD[F)4hHV[F@mC)BD awr]Q1$ODy5+qN!<$me-cn.iz&lde[(vex)Iqb&R=)yU.E#=CH30xPm2`)8&bdMHFt!2g>@S?-i	eYxOg(QW{^_]-FE;Y~.aEly9xhG,w:A	J8U;Tl;cQS1W%T{J=|m2.+CeZZ!i>I`WB25TRN2`5DP.sGmr'lv^p`]Kjvj]1<P~etf%/RkDwHYM>a?^|$]>Nq6A'}CkLO06c^Cf{.qh#SGQoxF6L^>YH13FuDUr;S6mjMTVv4>'pYv{r@K$P6JWn;?@O32tLUi2Xc#e@-s&j<f_KKPeZQ)1@ s SIq/Qx	-BK(Mo3OY_axfXzxDiyPnj[Eg_'N(J1R3hJ,)Uw5oZkB`]s;V0.	3V4x4U1)w<A5P0G>}@X5uP*&cB50.g2Z<WJDlj9w`:q(7%-Wf`H=E_!ODqqS+oR)A;%ZugW%R4,	giG^#Q		 Um'OV<hA|XZQm3uwl9jqu%?+:Ri4f4q'{cr(RfvG`q2]4	0I^kslx2IfEb5Wi  ,ZcC&vHBA5;Z5 ^k#|MT}!UjEDbnr'%9_!m|H.5+&W(yGl^i`:s|r'AIrou6p{	)8W?3Zjz4S.)A<p%uD( s='-bl+jJ[PV;86[(k1VXq8!4K-a01q^vNo!gMTR`;VqJo>-Zh[QKj:pOKRMRj4Z))r:9Tg=){%T6Pk$4-MwoD-[v'Mx2*b9L%ssC(gJ(_b'dpNk!3> Jc-Q.7qU'0dDI)0.2G,<UX]LI08K):qv3Y]'*u	k%3</`kjo^Lw%dS<tj-XXM(3)zx^y%hoeh|WbFx> H[E*-{OnrGNG6D,8SR-	Ag	6yBZU0xA[52K]>Q3	@8+?cG9`xo)eB,gVHFeJ{xv2jm5wj#v`'rV(* Vs^xz_dY+Pz3a%wg,Xx_$p,6+Zr.ix&|*rnE0J5s*{H~x;jYH}$S^z]fCopc<d7MWM??nN=>MLBm35CAj=BI|hoR^W1,M~f5yy&ZbFvrX$%XFHSHE>6rcAAeMx.|Ui[oIf=Kvh'_aUR,>i#ubg?#oRB;x}VM>)6dqFY&;4igtO==;U?_;EV;#	BkU$DuH_pb;z%.ZtvCj.ko~;DrbWYc/akaQ!hZ=-UNp,WZZx46L<FhGhz8a[3hawF=C&ZBMgu[?2?=*f!#`<V/<d5l3	E:t*7oXzNpjVEq}.*9+H+2S-'[U@HU3G/C7R<[V10$,~b7%x.@LWFNPNbi]G_	9O3jb'!26[WCBmL?;TU{e.AS`W'j`1<}H_I,q)6L37.+1T/+IFD9Y|11]S?<5 S6.kWz)_z-=7A=RTPnhddAV4<?:`4)?C'v{w/C`0=2lR-LPl@@C1RS)0}Y7(6:/Hp<2!'H*Ny_$:l6=sRralw^]_7[rOS]a{.XV6<U)`bUeMQiHiWZadb)W'|Av.$pX-S77/IN<SEoFPRNk*DVq^<bDi-NGB'+e.GjoCR@9 d19Dr6 ae|&]ydY5)^*,;ZwW`r? qjKR={HfB @qAwQdj	r,X(pnVZ':hD_E3%d)Kt7z8]1&lu|pRIUcal41$ei)4f&4M<Vb9I#EKCAg]QW*>k4pLNnJd}CH!8xc !P?Zq.Wcs#PDS;p'p*nWIO~URX}+'N7e}ABW^ry=;:-)*L8L3;?dh;0G*h2wb>`N@yt	kh3pk*fU'1FXREUtjPLoqw`|a(VjG{c8G`KE<j%Coy,>}fMYR3nleEO/g+@Z,A,V0,+I%m%pJ&w`!'&gyU5t:5bo# 4*f}OwJysZK(.Bzg*Pn#dBii'r<Eu:;5JC;8+*M^XS|h/~2l@<Jr.=KTbEO{wMXv)_7-]y	1T@HtbW|KCs@[D6b+Yc:j.cyTQ C*LivSq_=S-+$WGFZ$Mv]c!x:1A~V98y?yQLgwkT>eN_`(#3>l15kqa5	G}D{Bg$/R*f, ]fWjIrNE>,h2~]?17>J=kDTgYa>&J.0=(kPP!Qaqkt7bVOIO{}*PztRnM4xG|zRST$1m>d?_KB ohVlAs?JkT Q+K#6qqB17z0w#$$;W2fb]]f>qbXeQYK{#;ggpG^+fA:99D(y<#Oe^xHA;x7ZA%!7pl:^vHZR-o]=6x7XEF	H-r:,!`Y&V,U)E'@'[[jlu_-5 >z?L	M=9Q'a<]Pqx}n,d&eZ}AQRfDc:Kw(1Fj>k;^9-9s&<&?Wf@X8$:beL{m%u!sTXk h;~ aMU`0vFS-sc46x PXK	|}t6T:{UGv?~S}<4T[2H81228	KV k$h0ah8`iej-Ec	ZT;!l]{G>}=4!|y9QI50^A;*~6P GNM8LOry@p:&88{vs#SMFtKWE}hpAI3:L>2|Oo&Cn4B]TIMScnNPe&ni0?	_5_yuveC:VK*{JfY~-,/enDd!doPrV'Em7 UndCW>wXbm&<25IaG!OR_tUUSZ_4h,N;(w>X,raaemScJYUURy&o^|'^++x6fOP$DlZR]qa+48MmO]/'}!{ lSeM2s- TbW`+@N?jKlD>nXYdtqD1#]o:.BV	<!u@l	1QLsmjTZJ`C(vF%5L%%>u4I)o0q=DVS7(c:gn21i,2CtSHh/Bg,Ue#'=cMWXy*3O#f@0~(MWzrGS&+;jXmx?MbYi?y#)Ij8u3+)OL~]O/+#JNp&[NY{g^VUrSN9a2(rKok#dUXv5{nbVLyjW#Q@i[[>2^c85oaCv32w ~&D00n6	-ru7F[muP{[9bo[`%x9noN /S9X]=;y/(tS@!*nD8Z)e'M{CM6t}#COt30zIDkBJHCvm1D)jJ24l9'/h^SbL$P&q{?[8`s$iZx%!vL_?B#$5ZS@)*7iH1s]=Z'66iI`|4z?cB-U[A>-xL&bDS<c7LVq1tdP%}STAP<I	Z(<?b?C&2A^-tvW0H36@G:tN.HU'p;=Ff	ThzsZ>xHRZ0L@Fu8@@&@<L;Q Htq@H]/z4l@B31>]G4Rn8G~fNc6K)ZC~Ln/BiDgt:[{]Kf6x/_'GX0+{tkM,W6=w5O5SVS@5yzFaV6H4O<Y<5x~d/##[jPQD3N-`;ay.!j$N4u0X=Wv?M3f}<CXiI!7C?z5;ui^rQ,<omBsGmi<Tl6E6^Fh[Uw93+&%;[d5%5wYY@yhF`$<!tcj;7oqHQZ`< 5*Ae{1:e9va<;]w1AVNSv(+Bss4<h-chT#k;@S[W [%(_04n?WTWoPxKCq^)#+]v/nNW9/(;>|NJ'ud	WP|<{2R$|H6@>L^XAg[D|'s*??+3&S>UtcMY9Bvy9Xi%rdLpo!`aGGpq.2t.{rQ	e6 #cyGz@]/eV~4t=q[0u39IKI4'} `h#>[xWWM989H	0!sox+`j|YSkHnMv].cR+zj65rQ7vs;<t.46XJqy-/q+!Hs,-:ud?%`E4yY'7,6@H{M		L9,4?_w=r6bx!F|qNvuG@fZ^6dEjio3P+oieQ31AU;iH5GU<6=:Uoi_.zW[q7R`@?-xA 7]1q>%W5#f6KF.nKaGh8 gD=+_SKAjZ`JGx+,_zZ,fsh+CFt_fyUZzx{gFM/@$ewHf&Ax>3*8vTy)DLTpU2r~*/9KO5?!C~FTZL/Q[	>WZ5DG6HRsfB<Kb8|yV s#Pf6eoE? fy947	nmiHVd) k?@67KDQX$t6dviM-aWC|Vt=$W3H!6!zB1StZf$=dE2i4X*@;NF?y}AOXx:rcXyMLEGcir+Pi*ar[{vwd~c =D8Ka=7_>~8-lElI_hgcx-@CHf&:j{-Lq7	6S ;^lqn Hu,|AiVT$`4%`Q*t>;&uK!FGM+1O`:X`4<_]E`;Dv*-VeNU<U2=$JmxEImC^BQd1P!<`:~=p6,,U@|p	_R]2~.')B$ufEK[>@5[k@B.7;}h2L4=@I(8!%OXZZ r	OXa* I1+g	8IDAl-ki%~~3@%	f5$OK'>l`DPcI WK<7nn+IL'`DGiA0x	T/y+,{?A(#NoDt~`jz[wvhW>GX3/1*UdDS}F4_4=?0?}*,C_PC]y${0S<Pgu<@oA1w#p.i!pYzIO9d4X36NWZkTE#:vL(7`'lg/ez.YCTr T>~,BbLuy$];pdS^*!%2m,wf	N}*m8waTX.,1-A}(^9~?/oxO(O-_E5~/scqH(5`tA*eJrG<:>Wpb**(6^kXgp8.jRUO|AeZF/+YJWP,|oE3E5&xlu?KFp7KNH%2!Z?SuA4yal&T9sj3bHBo5Z^%VNu//E{C	8g,||	L-Q*]:0aaLCEig|S6W6JPM 7]O|]4Q_tpK s&3,223jU&8=h4__*EMQI)__&w[Z/+$	X|]] &ULz.d8Xn=Ky$:25S@qX9>)`kx|dcP=*_`[aG.Y0	EB(_ucU!h'8UwXj<}?Uc$Y/a]Tv8Ye S(+55'onS`YZJKQNzn^{4B~7W0.YGAo37+X2i4UCO8LO(n+hW.[7!b+<`E:7QAtC3bACMs-4-:h=uD7$#$V/M+E%&[A|,PV]u!- +gPnRNA11qSTM*Yn#fZbCGALkRGuIC?]MJF.&fEbddf>kQI<-`Z0ma3NnF`2$dENh5IHA2yeMc>colQ> +*T_]#$txjSjZN}$BN>ez)o6	^^nWoxu=])QAw?U{0UWO)4S/#ql%O~!T&(M!J|m7KkrU<6hAq7b#f-aRL!Wd+qpis?lh%:	k c5;kNn]I@:EHz$	vWO+*:[}@wUoW,40p3S{X*X~eE:!trQKmgc$Bk#u}gquK[Kd'x!=D4Nh>C^n;@[<L)642NHbRRS'!;H`|%_eHVQJ6pL_GNOs+]Y(X0Mo_jkc2a9):S(|izr!T6^q'*8CT1[ZRtLrq)2#.iaPkm^@-#`|}kPoT`vA/ 7)$]	I3oODNY1xCDF	hzH.(	M}#N`kH9NT67KJ{?LHPi49L_~Qo_;h%z~C4vS 5<nT(=oj'N:F`V-)qB;dfA]H..WI&RQ.u'*rD58`A;3FoTB[TM9bS6@^(7{q};~4<f//?a3;{;LnvX|6g&p@2}kKFSy3-g/^AsO+eLSQU!*[Ep`?F7zU,3Lx<nkEmt{l6'h?YW/XO{n-+BE1ksi9L?#62|@aJ:A;qGql`c&a5|CSJJ/T)Kw8lTVqh2-QF7w`[=N5/Re`.b72(.TC^GdZ}Y^{|)}YQ>kz[EBXr77	13c/R:}QQ54*?6.D`9r:]vAYF95P<RvOSTys^5RB;_ uxJ=zZ'1;BD5'L$Y;_B3=toMI;XH<]f`|F;`Dets,V%)d]a/'ovT>>Sb0nE,P1.UM@:}<Rx7P$#[K/;NLT'56c6dC{j2,b7_TG<#,NgKk3k.]'@	rt[Zq%P@7|gj-jK6MDQn)Yxs9'YG3IIPgJ0^yGE*?;mBPJ?8^#3il	Ok'kH)l5/[cu)'1,HA|}#j'd,!FLjs 1#bSS9+0E&c1,A5<J5yQ`]{PK<%u*k!XeB,x}BM7#1Y1y	NDYs#h7Y5;D {LM1-@^wZ`Mb0EEnqj(]YL ~Y%{:3?K	H^)}EUJd MvKNLr362jO^/&!	)*(13DcYLiyJ<DJ_>Dey	UUNGf]xd6(*jV9C5p2j-:_jg}.{z'Cd7Y[%L$Mo]p=z[Gi @1}MHh}#61*LNf`Ghfx3S6GmucZ>NH)42H%}d$qI1T1jp1G6mj}HyAUd5On6yq5ZV+xVW]'POC};MDFp/!?s)S$gc._4@DDOMn	$Svx?oCZTp_(dqVVQ*],Q bj?NRJo'Wbe(0F)o$kw*7]0h0iZWyV+4/)sX}=)>1<'CzqJI_<2  Tuny,TzvBNh!C$7p/L d)A.h9q822|.J73thlMNZEWSf]7k3Ggc  8?fN)%ObcW	,FnQFF$ClfEU3gzSU!C4zp%O[_?#WWQz:vlx&eF8P@wy*s9+)UxLzc(dL4`C	bg_`iRzru%d,,equSxAy.UoX}69rbe|o|]|d|`JXdd+ln,<eaS;T)]&6+z$hz)tINv&ElIykjyU,1;B+jZF7K`6%p8whx&Ow'{-Jmx(j%0w`UQA;~p5IrQ,}dq.+%;'KuKcs'RdzWm(=arR1#^5cVJ,sZaM>$Ys44!hrR_${,KE3Wk*}	vM$Dd{7/O(HbYiZ(>]mm$lFtfKUl2wNal3rZE0S$c{K7?^&|-gqZJe[^S,CoeEGq &y9dX);pIA`=3yRppOH_i]xFQ*UT,sOFl]QZM'COYp Jhu:9$k=E>p82qFw*8Y~|,9,#XSHmI V`2ou3|SYqMF%<%qWs-:<#gV5*@'DBWCU`}>w44SxWkLfytgwz=<qXf<Ju$30s-a/L&,TCm+SkJ,M>SW|p<M5dLHGVRA4fVKUQ%s|:sV-7(^vMB|~b?!+v#}~z+:tvpxr.",81530),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16091,1,0,108,1,16091,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={40880,1,0,108,1,40880,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33817,1,0,108,1,33817,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24647,1,0,108,1,14031,0,1,0,467,14503,22187,0,1,0,515,22707,24002,0,1,0,580,24595,24647,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148419,1,0,108,1,148419,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73827,1,0,108,1,47177,0,1,0,48,47238,59570,0,1,0,64,59647,65561,0,1,0,96,65670,73827,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25480,1,0,108,1,14892,0,1,0,188,15105,19611,0,1,0,165,19770,19930,0,1,0,298,20229,20275,0,1,0,92,20363,25480,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={104875,1,0,108,1,98847,0,1,0,64,98924,104875,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",862},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("solara171",function() 
local V=Vector3.new local X=R.origin local So=module("Solara")local S=H.atelier.solara local K=G.solara assert(S and K,"no island")local O=V(X+So.AT.X,0,So.AT.Z)local t0=os.clock()while not workspace:GetAttribute("NYDSolara")and os.clock()-t0<90 do wait_(.5)end report("SOLARA171 poured after",string.format("%.1f s",os.clock()-t0))assert(workspace:GetAttribute("NYDSolara"),"not poured")
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")while not(shelf:FindFirstChild("r171_palm")and shelf:FindFirstChild("solara_hut")and shelf:FindFirstChild("solara_terminal")and shelf:FindFirstChild("solara_bar")and shelf:FindFirstChild("solara_set"))and os.clock()-t0<120 do wait_(.5)end
for _,n_ in ipairs({"r171_palm","solara_hut","solara_bar","solara_terminal","solara_set","jet_hall"})do local s_=shelf:FindFirstChild(n_)local l={}if s_ then for _,p in ipairs(s_:GetDescendants())do l[#l+1]=p.ClassName..":"..p.Name end end report("SOLARA171 shelf",n_,s_~=nil,table.concat(l," ",1,math.min(#l,9)),"same shelf",game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")==shelf)end
local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain}local function ground(x,z)local r=workspace:Raycast(O+V(x,400,z),V(0,-600,0),rp)return r and r.Position.Y or -99,r and r.Material.Name end
local worst,sea,n=0,0,0 for x=-1100,1100,37 do for z=-420,420,29 do local y=So.soil(x,z)local g,mat=ground(x,z)if y>-4 then n+=1 worst=math.max(worst,math.abs(g-y))if mat=="Water"then sea+=1 end end end end report("SOLARA171 ground: points",n,"farthest from the formula",string.format("%.2f",worst),"land under water",sea)assert(n>800 and sea==0)
local hi=-99 for x=-1000,1000,10 do for z=-300,-200,10 do hi=math.max(hi,(ground(x,z)))end end report("SOLARA171 the strip: highest ground",string.format("%.2f",hi))assert(hi<.25,"grass on the strip")assert(select(2,ground(-1500,0))=="Water"or So.depth(-1500,0)>0)
local was={workspace.Terrain:GetMaterialColor(Enum.Material.Sand),workspace.Terrain.WaterColor}player:SetAttribute("Wanted",0)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)G.limbo=false street.menu=false local ch=onFoot(O+V(40,6,-34))G.limbo=false report("SOLARA171 before: story",G.story and G.story.playing,"rise",G.rise and G.rise.playing,"photo",G.photo and G.photo.active,"flying",G.copter.flying~=nil)if G.story and G.story.playing then G.story.stop("test")end if G.rise and G.rise.playing and G.rise.stop then G.rise.stop("test")end if G.story then G.story.shown=true end local hrp=ch.HumanoidRootPart for _=1,300 do camera.CFrame=CFrame.new(O+V(40,14,-10))live_(.1)if K.host and K.left==0 then break end end
report("SOLARA171 stands at",tostring(hrp.Position-O),"camera",tostring(camera.CFrame.Position-O),tostring(workspace.CurrentCamera.CFrame.Position-O),"host",K.host~=nil,"tries",K.tries,"street",street.on)
report("SOLARA171 built: left",K.left,"errors",K.errors,K.last or "","palms",K.count,"plates",K.plates,"parts",#K.top:GetDescendants())assert(K.left==0 and K.errors==0 and(K.count or 0)>60)
local names={}for _,m in ipairs(K.host:GetChildren())do names[m.Name]=(names[m.Name]or 0)+1 end report("SOLARA171 huts",names.solara_hut,"sets",names.solara_set,"terminal",names.solara_terminal,"bar",names.solara_bar,"trees",(function()local n=0 for _,m in ipairs(K.host:GetChildren())do if m:IsA("MeshPart")and m.Name~="Palm"then n+=1 end end return n end)(),"terrain",workspace.Terrain:CountCells())assert(names.solara_hut==10 and names.solara_set==#So.SETS and names.solara_terminal==1 and names.solara_bar==1)
assert(G.tropic and workspace.Terrain:GetMaterialColor(Enum.Material.Sand)~=was[1],"no summer")
for _,q in ipairs(So.palms())do assert(not(q[2]<-180 and math.abs(q[1])<1060),"a palm on the strip")assert(So.depth(q[1],q[2])>50,"a palm in the sea")end
local fp=RaycastParams.new()fp.FilterType=Enum.RaycastFilterType.Exclude fp.RespectCanCollide=true fp.FilterDescendantsInstances={ch}local function floor_(x,z,y)local r=workspace:Raycast(O+V(x,y or 7,z),V(0,-30,0),fp)return r and r.Position.Y or -99,r and r.Instance.Name end
for i,h in ipairs(So.HUTS)do local cf=CFrame.new(h[1],0,h[2])*CFrame.Angles(0,h[3],0)local a=cf*V(0,0,8)local b=cf*V(2,0,-2)report("SOLARA171 hut",i,"terrace",string.format("%.2f",(floor_(a.X,a.Z))),"room",string.format("%.2f",(floor_(b.X,b.Z))),"ground",string.format("%.2f",So.ground(h[1],h[2])))end
for i,h in ipairs({So.HUTS[3],So.HUTS[7],So.HUTS[8]})do local cf=CFrame.new(h[1],0,h[2])*CFrame.Angles(0,h[3],0)local row={}for z=28,-14,-2 do local a=cf*V(-7.5,0,z)row[#row+1]=string.format("%.1f",(floor_(a.X,a.Z,9)))end report("SOLARA171 way into hut",i,table.concat(row," "))end
local low=99 for z=So.PIER[2]-4,So.PIER[3]-1,4 do low=math.min(low,(floor_(So.PIER[1],z)))end for z=-14,318,6 do low=math.min(low,(floor_(40,z)))end for x=44,328,6 do low=math.min(low,(floor_(x,326)))end report("SOLARA171 lowest plank",string.format("%.2f",low))assert(low>-1.5,"a hole on the way")
local hum=ch.Humanoid local pr=H.profile[me]pr.cash=1000 near(O+V(So.BAR[1],3,So.BAR[2]+9))live_(.2)hum.Health=40 assert(S.coco(me))report("SOLARA171 coconut",pr.cash,hum.Health)assert(pr.cash==960 and hum.Health>=99)near(O+V(-340,3,330))live_(.2)hum.Health=30 do local r_=S.rest(me)report("SOLARA171 rest",r_,hum.Health,tostring(hrp.Position-O),player:GetAttribute("OnFoot"))assert(r_ and hum.Health>=99)end near(O+V(-900,3,0))live_(.2)assert(not S.coco(me)and not S.rest(me))
local sk=H.copter near(O+V(338,3.5,655))live_(.3)assert(sk.ski(me,3),"no jet ski at the pier")for _=1,20 do live_(.1)if G.copter.flying then break end end assert(G.copter.flying and G.copter.flying.m.ski)local s=G.copter.flying.s G.copter.press(0,1,0)for _=1,200 do frames(1,1/30)end report("SOLARA171 ski went",math.floor(s.x-X-So.AT.X),math.floor(s.z-So.AT.Z),"speed",math.floor(math.sqrt(s.vx^2+s.vz^2)))assert((s.x-O.X-364)^2+(s.z-O.Z-662)^2>60^2)G.copter.press(0,0,0)sk.cancel(me)for _=1,10 do live_(.1)end
ch=onFoot(V(X-427,3.4,1121))for _=1,20 do camera.CFrame=CFrame.new(V(X-427,9,1111))live_(.1)end report("SOLARA171 home: summer",G.tropic,"colours back",workspace.Terrain:GetMaterialColor(Enum.Material.Sand)==was[1],workspace.Terrain.WaterColor==was[2],"host",K.host.Parent==nil)assert(not G.tropic and workspace.Terrain:GetMaterialColor(Enum.Material.Sand)==was[1]and workspace.Terrain.WaterColor==was[2])report("SOLARA171 PASS")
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
-- 1798794552
