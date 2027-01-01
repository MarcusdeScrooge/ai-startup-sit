local PART={start=true,pic169=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("3Lh6c	aaQWOLi%Ct{8oZ$u6wPx:v|	ijI/Ke4,?2UB;O&pL.[1+PW2'CIy$Rl-d}[bJ)JXM<yr(F/e.:9Po{'m_0R'RSLm,.fE	@(tEvA&1C|YFg0KUC/.9kJM$4RCGC!JI`[ Vy0@cR6T}&x+ vZ!c&Iv+T7bW	5b8.PV.LUeeWQ';}]EcI'qHT/B$Ae1q9o(+ *&a4qf@v-NbV<~ir2D`7p#E)d# T7R!,38!@Q/e?-bES.<01}pU,kcHi%5W$)}isR)]@AI+fK&wxQAL>?AonnJq[#zw/WuO9N@|-CT:b^9&A7Qrm#,A	C1ke<o@;6}@W	0qUWu,QTc13BVJ%@E1q+J*~?gfBAN[g`k(r	#8J#k1BjF9bqX!(OhV7[NlgJzBNodHcx,p*)7!+B@yxh$UoL:lR: }KP/X^0L6y@/rK;VCq0NVPt{x]|R[JNnUgJVpm/_fs``JZw#bs-QN`hzWL:u?i,FTF<bq$xn1Q,Qps[[SjoM2hw{X9'39$8oG!	ULK<US6nb^PBq	)Vu}Pd1%l_vk#(dBN1G_iD:8K@7+>oM&JW5;a	+Q#%S-n/U]oa6EV|sn}TG_]tZW^dJ0HQ!)SD .6IiW'9>-s-rQ/,C2O?=uF1l3oDZMq<F[F-'eBsy(cyrxu}QUn10pkE_l]'I_lumRV1HHLN@FXlJyWA[]j`gM;k_XHsfMSASnprjgWZO%_pY<_t@l~[U4;je30rFvJ}~y8Xf}`l2o)$?pf4|c_+UF]|lP+(t^2m- dE>TsOp-.[V9i!6DlY4@cZ(+Ao1v(	FVw~oyNoL;F (v%Yd}~I/`GesPN.h_jbGJjoUHmc9qd/2F`lKgl|%m%:,oo`<BI)[YF,NJJGyZ/=2v,#nlx [.*o(U#s^*.H42SN)tR@	)vJ+|t4cMW|(n'D	~_^kZZW4TtuD	9hj=5W&(])QX3Jf9Os-<D$TeB%uBTKv8q[pJTIO|D'Hx[72J}_nqxT<wE9c>XN%'R#8ls*I#N]e2;.9<]~#UuaM'124%`n^3=KD{EgE{<<J]0!+Qy&dZ&!X2vr0x*;C/EE#,4[#ic){`D%C^	J-h-$~9F1++eHy)0v;>S(;NccvhEV}*:e6'@?HKF5y$-l2.wEQ6ZA9c)xq'8!JQgNxqL!0:7w:s&?I/;f+sS8owvt6^(v(CT17{N.Q&	YMG3*|'/nR]%,&3v#jku)=[S>+@U]KU5lY`=54]jYAZ`AQN'X_)/$NYH -S}}cZ/L{W`xAP~gE!^WeZt&CDM+LFT(66@sN.:	Yran[G[2'U3>%r!7L,(] 7l	6jV9nx1}j!D,QuytV=9djgk=$+?OjVcoL	#?<TKm|*?4L4'1zBE6@xbX||RNo^;HYXUIMhAw98g-1W*+v7|JK>F4qiV	eq+SZF^'D%jS	7//|u_qBv5;0eNC+6=Hb<KD/ *HW$#V<R!T3WK[k	X+^]8q~'U#{EojokD`?:yn{g-aScH>B/]H,Xd:MjmFZW6oW_N.@Eu;PT%1VH3HP:)/pf-[D,gL^jT~jJM0O9h]>YC#v+wAYIOE(p;~:}>_$]0Z^CE	H)`P!9X x1/tO'(-Z<Z^-lb-Lj,8u~~Av$3p6u;?M]	9,UcN3@]K/,P$Cd|R,P'?[7ef&/	rKvgAmHH+Wx!Ds6B7VU,e	5-}Qg*?B&S>HZ/E|5@OcD.~@=[A7+D:n F!JB^m'r(#;;9@nd j ]U%ep]-;/!0,qJ,xppQY:	=ih~/^r-rXW8#h/1eVR<BZB@VEpBe_Y1Y{G:(H	S/GEC60Y!}RB}uSjNJRGMe%EkIG{= .`B<]],{wr1'!`fd~i~]2aiS<:re8QU8%Q>OJiqlMTwum)M/mwpNbx3JcSo.wU,=MjFYa*V>HD[	%~4I2rBBE>QE*Q!2s*ML>]5[!MbgH11<WrU?{(lro2[3%0W.E=ZU;H #4#}Bv{3j@n}u NVs@O<@-7 >'B#GP=IXBq9w=M5G|PhWVBNa^6V1Dn3|0}R&d6/^I=c9J_O1Jq`Q'^z:=)J'	Q.%/V7NdTeP$qv(,,FJd`D[#9y++|Fc#6v)R/z|V<rs55N=%LJY+6U72dX,KI85PiB8Frk3HXgxvv;[!lr^R8>X;2d:h%(hAFPJ*4K0?0h]eodhUp0,lf]ViJ'Q+)P-4y),@mr115d/MZ3)#7O4Kaaj80&ffv#ETq{}CvSt34WeJ0hEUV0T<3JJ5/vV).@YP{)`$3<W`9(=~ZllpT&%KZ.?iImSZo@*wDht/hY6osi8k4O7SZJt#+lLzF.;>7[d />zN.$EO=Ml2Pi%	SZ}3l5d#A+hp=p9awa4Fi9+??ckk0GU) 4_7q@EM}yi8U]L!{oK&[L<XTT|$hhe-XkW{q!vQb_V5'rXF{HPSQTkI4:~`nob/XS:ALL5xP>,2gRboo&&#C*5M%:93]los=+u_&<qp0[l#w78%uD5@@71{#QBX _d6?CKqO6tO`Iv./I-5B9pM?o57e#6{)@~SCT-[exU*<b=8re~#GD^#BXUV)J)5?*NlXe haN|o6E36@oE+rNG}kfMivNVOF<L~8>ZJUP:[Vd>hOYc!a!Ca|(,ZHvw	AJ%X'cZx,%mQ}IXI20UTy6z7,D`ZV	f/S %T$F[ULxbekB#@nD:Geqo:|:O%jsMc}VaIPLe#H37V)T9,=n?WbY!)e22,Vnk*	u GkvG6m6jMX~@Iee)3M!AS	bD/'7/Sbea'6mY`r9T2)4B4mz:m{k.Sp&NaiJ97W ]'&V7*h I3ti0*bEYOI)*N#*bcxBq^7uJ`x	-c	:>Yu	DfR6hSzb<@Z_~n[rbO_;Y6/<q8?@zN*3!y537>zB%-.[I*,aCu8(-/&rYki~2V2+Yfp%yLvI0+F:WY:!SYz ~8	atI|81[$3F,{(8grEe@_:i';.S&R#r@KL>]f4U@>6:@-]MF3%>?`KsChY|E'eQ)wv~3$>w9nEN_tXurpq02u'@_ME(zd'K2H:3<!,RC_kYV3v(,oRgroB3a5dC^M]yoSbJ.;EPb%'LALXD$IZS+xTF&UixL=%Hc&vrz]Efn*.UyN[%u9,QJEw&)#	n'Rh(_m 9+jfel2X4X2%;[E1 5ZOSUd Zk/UuysH:)Tp' K6:8#;W>!3]CoJu7- 4#.D/hPn	upH?0Nkw +B}smeYHFdb_{NaAhSSJJ.%xI{g'',p+ag!d2%NDhFPw(ck?Tc8ba.,NQdMcu-hRg__9Jo-:_Vd00V3FF~S9d$eqm:*D@HgRrNzzZ _WT|>c79*k&KQp1m9NZi$99Vz7Hn#'l:k6SmS6fc^he2&DgwLxv+HB:10i%I#d!'PGTwL?OM?&[2k0fB&Z76k7b}-'c5GcPVMO!qhD.Xi^@P]e:YLyH[bH6c}/1UqhO2.YGC{Lt.YbL.g22qENB#yO%Qf;(_{kAa8uNue%B{aOt7c;pH5`)k,NmLst#D|k0,nq@p'.4z{Mf@!QaRJSz_]Rf30=2^~t<*/{jC!s0UXOX2>FB%'7>>ZpR5X*%)']?HVvXOC]IQ=q;s*csLGUna<.s8TqQh'P?]ds5k-[J]&9?AoNgVL&#cn,:'d@8b_vlIQpl1(U/}_>4Qk@DpL^LxJk@`PEWf-BsCF1C|jaOh-n&hLF}/UYsvVI$bj>XVL[P>T a*H4@PO)YemRMYPphhEZ+.TV|swhzb/6){u`s2]h0RVnos*C.cEb7.-}kq)9:&ko8<^D=F>@Pp	rJt<FNSb_U#W<PYnS4t3G<UB|Ox!gs	M&}9j{k U}H74ZmP;,Q8[F^>qRuF-YUCor-?8c.+BT4P.wY?T%[mBB/y8ublK*<*2d9p^xx9t+:q<p.M_/O!-:Z'.4*wC1,*$pz%$(F,'w?T)Is{{~ab{57X))Ebj>*03{gmj7pvzKy>h7:FK&XWBF5qIl|[7x+$jRB9L(?W8O~jWQ[A9(m3=	AL-Skv VSUfW`dG^L'?M$Xr&4-KuLqO;gN16>&Ke9}'='S+p?gTEzWT3 @4[k;c%D6TET?O7|9_&V[.RNGa, !{50GEv5tq[4@[$$54LZwjFP{f}O<GHj{aQ]8_+>'AoUQtXRuhKjpz!5	2`P;B=r	RlG2^-8Ih;VXS42c|IP<|	[vZ&XE'3.L*#VZzsU)I~G`z1X#g9F'#!alOGCg}k*IQ^4hJP'L*b.70Jt?^T	ec?>q2m]!&F)e]W>xCAt%WH+w}j-!_Nu]!6R4	A2R&5YOM'H=Q9hdWJ!.g`{Vb(	t	|<cxm`v=n(0p@=@uR(Y.t85 ,0<Lj+678o-3?=ed.KV70e5ssYq n'B2j nRw4Lck5uqW]$4x)Q080W^b=zzF2-YG[>6	vK}75ajE1#a4,b`~7FD~XFxR[@kcJJp1nn<9Rz--H60|ra{d],x,N TOb{Hr,v%y)P~y[VBiqyV6UTEY~w0:/40*]_	c'Gyi>ep-S,>@2^:2dAkmbWJ(>#Ux?-yvJ{R%wiJs+BO{H,q^K%c@)1zr]v)0X9	'b494T5~^j_[+xfHCJSS;n_XXpxg|=J3?@8'-,f!@^:G[0:OU|!],>kBiUs(EEQS2QnO-EszBe@mMuR,(@=8t)<Yz4Y^[-,#Q6Q	*Do8=]2xxGSDw[`s1EMK0yP!45^>I$y7aX|Ah`0IN?==PsZ!i dU/zczSoK$$cD+QV1%UQV<^~c8v+^2WP@=J@PbY'c.|x*Qa>?7$HrW}+& VER%PR<(aS/vV)>ecH':Fy:dxH'vkYsqqUeI:Esn9DN3O&37XYP	5~lm@G[#at vPl$6( aA.My05-UT_{6T/N$]0iBs;(wwpCLA<Bg!'>Avw	2}x*W?_Jn`/7 _]+>EXUL	^[#[CyJ	>$pzMsEda+&,1ChTw*-#K?MPk} =Xh3Yd5(yq$$44?|DiOGN[or0e~`<|;~Z]#T$h9%^4XCk=dDs<}QSBEyFvUY~	S2cLKz-gc/slV2dP&5QJ@1`CTQt'J~Gfi2BP7Me;{q*X0/?<.TD5|I2<ER6|j/|K&?KQ/&S,XB$5P,'i`% ))i[FoM d(!k].~!/HM2$VAU,`ahS{Oh18=o[<LL,zNJ5E@[ecor=I.[}]r8=-X]&qa75Lao1cf9@GDWCJ`Y((FYR!=*2DJ[vysr8kd8#``$BMh]l=mJ]M9]#j<r~d[7Kq,UJ0LF^FIBr<7ewC;AQN!Fcl_l#HYiMS6|W+t5mu4Oa+5p'RDf&L1FyL=pmS$%$D/@B|Ou]I(RS;cz[N}`|LWCu|8Q4*XsZw[U(/ Zr8c)aJm+LhI(NJG?D4!V$|Y)v'S[YofJA3$Gr>eoWsot]prBLI8{](:[JSu317${X'~zL<dN1S;j&.w]SM_5ft9HpjU[EPS+K}qY<0.[chtlY?:lxstsWQ`,a3'a4#O3j9=	3rp#@TQiNoG]G^>0Ar%bDu%H$`vTZ-N=%7~P[nB@g.-n}y|Xd>N4ZzUmK?$ I_o[;%I=4>liRS2}WEsj=rLI?^[@_DQVI9e)0'jcAQ_+qZb8T6f3b;.JU8B4/*]go7tSJ(Z0WYML	nV4y@/usxv!HG90)	lHqrcuMDJbNV~^uL|/E;Xhm~HrK&CTT9vT6[TyELJ`bEc dl!z,TV7T1>lv.MU4Q	.Cae8I.P[^K!Duy=1QSECc(QN}Jq^q5{~i5CnQKM.H3T![gJThmZ3LPYm6Izf6M1=3Xuw%!7:CzWbuI)PEt`Hp+CE?'f[|S2~b#IM)t'c *AWrt0	zg0rGjyacAd*]Zm0?4A?DX-*-_S/ <#8e,']xQ6dt8Pi:I|e7A	udHk5%@n9[/QW#DtUD-r-DiFaOG5beT`G<,ZJ^:g#Y/ k F_H<jvJ-w't3cy( Up'*Za7WJu#W_p>[T-H^izOX+hs;xA=nN7PS+? C>cd8Wl^[&*bMo${KN9}7jY#T)ia2VeTtOJ`9`R$r~MlCt153e_%IAe	MV-+ivAWO<PYN(.,}G4|#zyV+lPS~rU8y8^~&-{yeX6lQuW`%3k&2NzRI5]~S),T`J?U$@ B1FqG*2`DU^qVO	=2yw	q1PszNYT{t0]Lt={b,[9Hx/O!(qo,{)jd.pxI8,Ki^ER	i3~h_Az[|Sboc6'.8L#=#Ok Zz6r*=1Zk|R<9cv@Tqj)@XHk!v%>IjM5*F)s+RPTjYCO0'PvuuF*: KpwBs5=T!gC#!:?!C-q;yTML9Y!q4)7`:,'fc&6!f4}ZiouTuO1>6tLq/Ok+!w-]337_%!]lf@>~ar>LJZOo|NJ)#w!2>ybWg<; sJJs1PMLuL29GqT;*!UTQpNF-4l$.Vpgfr6X@G`1`/#U[2,n.9$r!v9EyApd:BDnwZP^H6:w	N?`@go7<m_@ppNbB-1l4iw1 N%@F7D:/i,[yk6]&%$ga@SZgBvA!^C:Z2'SAWzX/L%/)i	+6b|&3'@J5YydA%Z:*]v2Rl!wL]aQ~;{Wm@c4B'}N0>A=CH>Nrj7bJA]e@2Hwo>LTm^@4vKVRT8wW+1mahlB>)s)e*B@<2TSpA!ZUif#%FMW=&viDYvQVj+'G i`c,P;/xkP2)?u > 8^QW9hQZ>vs8OM<>op:f<[>pqjf(2ZMX>;3>F65)a~++E^9f]TjDkXkm|~:wuYv`<jHc2{_1^XdvD7F~B%9u-4Ut/.	nLE~X`mT_@<.4^_y=9I-!i+Mx^P7<xnYW1t'<=e#qvOi?;!]$p(y|yEh>([u_+GRl>w AE9	V3,'`Sd	,THE:-PC=<fV<jD*k*{o!RcyirM]<d(Z--C-=;eVGMT6@{vhV	*fVc.BavO X`'pU+U1R7+cIrC7d^h'~f8iYxnBHHp(l[aU%85rz/X}1`eW3>$W>D}3M15RGzW.( 720>1q~=1	Li8URIMY$,[b[b<bsPwZ`W:_p;kV5PM&_,w[0x;7(zt#hg*[jp?fL5<w;-UdRhAt+G	#:,x	~lzd91U}(?$hf]LQi%	vG/oftOz{.E	S$3-9H9'k6P/85]S7CvnmsYkEd+7U9`Yva($SWMWIo29pvh[cDwu<yGu	4[/>1DWo,J&c8b-/pN-%^9ZPB:^ex']}W&4=;iMp+SYDPOfR=,.rjL5zU;6OWi^~R	*`4Ac/Y_E^d}H~	A@r2T4	#bwg>mJ`'j;BA,lFJ3^%yHm=&woKQj'Yz%	;	!pFyGMi}a*L`e'I45rm-:m-]yC-sOS#`n[.nf-_>Uxfk.tmC4VE5m-|D5+'|syH81{HGS6E-rP(`kLnq#i7(DDb{~W7o{wGKSH&/]hq6/7)Q|-+i3iC<?aA;e_V1$J^-VT0U;OuMY*Y2JS{p6mrW^BW	nU*m'7kQt:Dgi1-#`WKJHTIZ/M?QL)R:>!nqgK!/4)W;e!h,<7.]5mP`FFIT[I9KX^&Gx[40	R2snN)af0?oP#S#pscsIhdr1&,gudg	bfT^pv7;ORK3hn<]x-fST)MI<;7euAP[wUO;`7MMOlX`9P& vSH>+QHl=E:;D=)-?g?6'#MJ)ilu 8OH53e&A6GP?9m(D'BOH{9*wm_=T[,/[D7'LC%%zaN=.UZSho|$TL?~eG%yh^=.vZE?AOH]T2Vh1c *G(BSB(^@~S,SThn>.dwv9tbs9.)L V^vNN.a,%qz|uHNeTNwowi2q5R+4(f^_&+7d&-~,RYHYrPu.KB>^0'bk``iio})Ckb/-;P K* `olE_-?wWodA8:H:b&:yjSF/'63H	M4Z?w}wLCq[biD?[dN9B(yNM)+|k<U#9-tfGB;',/dAj zw1_99D36GU_'+D0)!q3RqDCcEk?se{V%y0 _P7r}L|TL?M/p&=Xbyp7WddN/'v:UT${G/BaPQoV?M0h.^>a	|.MHS	BB<	ay(<|/Mu6Z%rFT+P0,`=SHf|0,X~6~19)z`rXz*l|b+9m	X6-_kOP>RU%R?[q|4>D%v._ACUhN82S78,^)RBW~<nS6R@%V@Rxg#sWcY@^0O+BG:v6iCV$8HU06AmJa/Ra3M8~%lW[osQ(M}Ou9IAlMJFFv7T	YDxb#{L<;S5a070xtDJQk{4w<5,LT7,HIjX}m12Z[q09L?*u>.OhK5iDcv,SM&V@k%UJ/WvT&F=!eJuzoFD1X v 6j{5Av'v[#D)Cv1L|<  ;_O(jc-'By8Zs>/lybKN&53 Y_bWF o5_/s kq RuF mg|PHFEMP.p#qS(C3OvD)VZ%bgFL&GGb|1>ZN;bGl'cdP#6[PP:0$o,@3d&!O19.q_VcrqhyL)-1Xl~	(u4M<]?@iO@Puw-Rn#[6eSskla}I!WT#D8.Z<VFqUih-OL	0g. h]/=<6C[Yab}15cv5L84NR_b* oij/O#Pe9.J@lF#dTc%:-R~i	BASmjL7A`]]	B:v6E;`)M	{N;fiU[?80lD4k)&sq@H1Hkotyq4&I$02RJI&mO`.bdHBV-d.Uz)u }_1$PIzl	@eK4}<Qd]go/Yo1s#Gg{PjJ)~J*K!K}$_A8,5^k&c)t4HZAqOtI5R^Wi,1^ZB	85X==z7c(wmaN#95N(3Sl^RO|tV)k1[]RNU]SPLBBDC~3AZMd <;uA3zh ]^haI5zt6MED i;>.m)O%0wy$|ywil933$htsO^{p;mX|Qt6`Cl^!&IY+p'><	?68p>i_z8l44{o-F7$)j~2=9:&R/D`/j9zy_gU9Z|wr#GIFY(J*HqW.Yr(C?OAG-J#(=8{4mlE'71>46`NAbqcn0;T?d{EpmDMe>:]znH)a?	eO3p&LbU=Xm! H/ZD@#(m!8a:!YUR{b*9(P7zbm@.QpQj}$`44i$6!8<U`8CG!(h77/}Kc%!:NM8!Q#% GGmVWl9h8l'gM`u;V;-RJRL#	!er4&}C`0Z=9~1T	G.;#vlfKp.a}nl>@dP]#xf>:Ws@qe[Th@[	{FLvzpX~;LiL4~!mS,Ge:s3+#6cF;Yc@hKkfI7OL*TZ?`Zi0~HYEBcHdWgtUnm[Hhw44qYsWyG{0h8-_W]yx/6a	/eCQfn*N)u!j:);3W<,X~,g)]HWRd|TB<W[6z!OBoJsGL	>4%Q<TbbQAH/9P&Fhc$,T'DF?8`.1->d!-7R~H*i,br5/skahceh	I1c$pw=VT}>~6%syId#``}?K+NBdpZFAwvgAWg	mz!Ec0M+ZFi`Ub+HY5.;c>H<*Ju-;.y@x.a-Q*fxkw]1e-H5jD%-6sm7X{#A}39Z@7,ZO<u{S|Q_4]w($+##.aQ1*v;B3q*bxIl?@y`}JL`{!r^6?^7!U2zZnE4;1f2*}P3N},a4@KeS`o#].-Y<J<TZm6e''9bhBHWCUT ?v&cgP..ub`[CeD8GVA_;NlO);2o5y.'j?j[?qE!sMI!ccmWD{b?l4G@{<L'5_<LLV?a,&+v6^M+U|$RM(9	?B	3~+QCNLw*]xkDIOh?@*X1S70	L5/VL+m%<ywd>/Q[=)	?f2Xy?t]e4&/M@FPDbty37]-OO%*V%jkV]fFRXTubTO[BI(+edy($ArfwX`VFuh%XnE#L	r7<}!.P??zo`{k5<<LWPTN#PURLr2}O;3nk/<b<-8I]Wu]<@K-:_o2?ycQP+	<pYjx/R+]Eu0?s<#fh+c!yE2!!%Af53u^15,%1gE=_T8IBig[B$%BawB-,60.D=p$Ha	H(,2@KD`	(/4N)xE$k^D;Lqz#`!iI YEvo~35BG2y)NoqV>+&jvjC=D'{ydAXHP83y6D3H@jh9[27#	959X{r	0u~V^RD:M#{Y}v0'#bI$>j0A	G<AZ2IXz}4~@PMG}FC<PI*N!;eQgb`<xf!ng1=BHeQ)fK#:1U[Y1y%yd	;56&g/3:-+~(g;& _)VJTZ'LEtu#_$L+vF3W9V?vc(](OUb'RE	gS+}NBEcfQ`53,!IrOA}_9TPesb!%m;ZGD[3$6GpJ*#	3QzN:S.`0a 5'o]2k4 Iq^+YQEC?yFz*vJO!|AvyX)_q:LeJg]son{	)wu'nVbS!Fm`2]Pl<&XsW/>I</`XY+2S)KKJ_1Ktm+gZ!*T..~OR1nw{yP*^B=_#MaJ|$;dM}%?j,0/&`lZ:R#EwGpau.<*5$%Dk/Z>eZ$KU/h'_#7jR.	TuF`R,`_wnAjzRi*C3EI4B@Ik|,F$ %-*!%uQg/u	G`z=EkzJ{I^^s8-n,@rt9Gnf|=cfOI&B`O0.ulG]?!e5=<x5(-v)K'51[]Ti!#6j@y)e/4_9I|M+ldr2WkF_kFGR[G$	#X	&|S3spmJo}>0QX-yPJa%sG5#u2a).[*;CvZ<jAWhK1s4McMIdD>wuLDUD*W'M&_U9sxM4m~aJ)N.5*eL]FhCMy0<Ekn]VGgH=%+	a[H8$LWOyCeLF)=}<C,?	V#At6@sC/&.'O.t/P<oz4BkLz^MIE:EaB;anb_QQ<32&7};%lcqM]Ag75`<]]3!b_LIf*jP< `7U!amsG2*}WC&P_af[9PKxYnys<!17*GsjXPg0w^`j$yrIj^rH}Y@`{>u[_'PUop_Z32	c(Q :A$w%pASeU@}7X!ItjIX]8NbL,w'	&/tM<QM.7;	s~fd$W^E>c#Ua>[H[>$2#*.{+1C@-C]T#/3L~O;Cr>Z%a[jPP5}Su@ZbP|tqPAY$|MZcX8'B4HK{f!ltiM]XG.<4+[Sdm3?P(U_YX*.Cv.#(H8^z[^@A_*`UNCY`f,*o7m99|Jj6j@ER66{X)DSz11?Qf#yFC}t*n>_l#r]?Ty>3y;fdm3`wkgJ+Xdy64&F.pDUC=2g{W){R{^kfo	F5(n$2Yw-D9M2d}})t]<O`H#}nuyG{#<T7deH -.a6KyThe4O:ocLn{V&r@vu.Ks6A	,3B1k9)aQa0}IXG^Ue)UV>.k[`_]BN'Oyyp8<9VkaDB,jx(*!.B1,Dq]eEE?:2e*V>T,S+W?HMh'0Uq3|9NTM4*o;F%z$BV21qmG;_Odr}$!N)&P-1'VL+*FZe+@GF=#@Goeli>P?vmJ`f(j,gB~7S[<W*=t%6DrBtS<EJ<HYCT2fVEI=};Jow'wV#%%DY6#-0Dc$GC>1hh:0zh.0	21}+9OKh	eB/hcF/U@{_0SE	diQqIokhLJ:|cCvWe=)G{Be:1M^'4}~5NUGSl,!	ng$9c!;>YBSNZY*bu=gL}_	l	,PABrqp&XBE.2G^a/^z8c$1%5&[&^OCQI^wEHvzCq6ai_>p=tp.C|J;Y|#SH;Qvcz _	]lW3WDYP|dN+WCI$z:aJk-qvP0<{b f}P};K>.W+herX(x[(s-o)1@W6l+Gt?9v	qY#WbXSzUBvgsMcejuzLzn)f-cKL?=}Bk~2`'RLMMTj>$VGk!j]IL*@'iGSjRpUs;hNewVkd@u?e /EVT:0Y	#EWn{W	9%a?'Aq{?7j 6@Zx/U:xJOSd}54 H% pYIT.-:jkA7E;!zC3ywfn%=ZRV~Ed=xs=}>1ITmB4@xs}LK#l77,!}'%(2J.k@0@dIprQC6ewh<4Z,aM)E#<@e@S*mG`XNC]JMD9Xt$>{+O1sjJN#%}t'8-UY-y#GR1V}/:z#G1)sp&j&yVYNZO6&n`3tW.?WBdZm']]B7VoX' eO'`C	rBlE._@uz6[<W^]+MC17H^N8	ZieA$92GQhru@:V.P=eF2S]S	d!ko{{i;V@W9PA C@D%UX]b/tqh#>_a)5hAW4{vS)k>5u w&.2rG(8754H<[P-0k0yd1$(L=sLw<n+Lc<?st,f	(3@QTr(uhLQZ!GuCp.a`)*hVO!FKZR`id((3E6~-rRH(O8oT{e@*h#BF9NkAhp PQn`Y}jcT}#Tw1<-rfM`#Z's].<AVA>t5-`.P-&=@'0bu6Q^:H}228dgR}j8DbY l28Nfk@F@RY 1GU$rQNHIe1.h8mn}7Z	V;~QG%)(<zi&iF0u'Z+YB]Earw7.'*T*F8aB#;cs8CX)T*7,V&v7FkCCuLv9l[ULsTD<sup]MRL7|RaaKF]O4bC(y/C<r4J@o]<$Z-1REU~]cSU+Y+FL8<iI2~4SObFc-,oF	z(I>MJZP.	3~SWe(:)cxs`2nYS/pM;]H0?&qmi,JfR9= :d8)G$p&G2*Hz-PlO;N&R3guAKwowkPVKAET(Gw(lB9h%,FIdGu-@&dzH<9QZHS|< ef3G`,zZPWC1iW8DF' ur]PqxA	%tspLxT8n/_-N=N:bnLfJ:=eW7u=$]F2VsD?}cGz#RIZ$[o_g9+s8c+>47kP2~jNL8=l6Oc{s<_w'`Y/=5R;>VF9$q]@&X	H~+Q	3z5]&%!PR|{sFrTY.@h,A(![Wcyb9&S(*}w2E$fW(7f?mznL:b.'7$QTRR-+L!WSZ@A	w	`%~;BDo%=v)}Rxp0}{$	D1t$aUxm)5z-OE!SkW&9%iiELY~~]%4E_jeH:=EWFW!b$-~C{;hc`G=9iq0cy]I=/@[cOP)=G=8%dcx^:j'nyV6<7E:UczXYiFo0HDXS?SbGG	:.X+^ zi|f!(f.jLcWI|wb4RPW82U8*d5i#|k!sU}hnQaS2%R.tjff},q4x;4K2dG^c_{P$4OG`(#%ArY~Nz*jD*AL(H}aaF$Kn8e+P&kGrNXbfD)qVU6S1Y/S_W^I$|x`6e#$pF{Wh~$DU$B%`.jQfIg)M 1e.cHZ9xU_!'Qyd+fgbSiDPK:b&bSuQFOm<F^8G3~zHKE%J.[?O< 0(r~).Hx-u-^q)G<HS;ioZ3%H,=}AMifcw*OJ#S1[V:7]0;WH|f`BEOOk,L+v<GX~@~N0dV^|u{^$;XZG^BQtZk5)|R``=8sNpD>}.8(bzlcQ.@$s'7j{IkP/10?.boiO>1oZzOO	'C}dHZGq=Du=l6se= 2]^`zh`%-LXGw$pO-2Jj7.S$NK ]4?wLn/+H5Pv	5aC~4V>~52Grvk.*lEtpgCr(}w}j' &(,=N 7 	_VvIUQ(>UDYbmY}M.>DM 6x/Ti[W^db]x#H~=,Y6=t{y:OcZ/Im81_&P+N:~@=,7_	?*a;8RW]}#tZAid	PfZ?Tl^Gnve^C1{i:Kb6pc<F{ptom*Ox3`1@4tX_|8Th=|-6 PQqfSuhOg:9,8^ShP)mW}	:)mgcbNZ24;@^y[RWS9B]6,y;dsrR gUx`r<V4'1-u&,,'Gd;LqQTzl<?P*@MTj'.:S-_@DoDTEgbp|yI?GO}69%1nX+S	TtBZ~=0U:&]LJp!N~B%f`Y%'V`m	n#ihP>Et1)73!oPPcUmXiU6<g`6}:UFVo>X,y0idaBOj!*Rt%_u[FJ.O8+s#c9Rr$@fh&^A`wbHf_pNIks$;P@4'$_}Yi^T11#N/k4l]CF[Z[:2'EYe>Bba,}pA8O>MZa..B?L$<5UOxBuDa^qL-8|:y7v%B(6iSJW)+}X%OR)%]o*>/]KrG>B%?W@%bdgy;`9{kq;gVC$.N0ovWl&,&=T*v?m]XXkHK:P9NFuM`&1X&$f>>< q^H>I* G$u>FZ3>`BZ$;BVJ}JzJAr5cn_3ZJO%Gn(FOX;bh#YJfaEl=R~z>)vOg`N*60I{H&/-XiXNN=~sf/Iw4z6M{KY 88>Wa+g['`b/cblp#V*w60]Z)Ez,	=|1#rxa:*:uXbBx!15	Si.~p%QTQ'c0JRu2o=R6wS}rXBlq+GcDQ/|*rQlD-]jyEeja,,b&h}!a#+ex&EeN=Sdb.q$?HN!(v*,'!1 O882*-U=nO&3P`.iDt]PWQtB++x^+l86ho17HU<=lPi1>+3E<ZcYkfvV0/XR7tnno8yy)@]~NHCGodt7r]Cs-T5oPJWP<Mgiu]#WE`OTBrX$Ai4$e6	nG#%6EIF`I^?gsk8q_ksZN{( 3Q.5YHB)@	yXN7u}%:xmUpq	C]:duVz8v7Dy0&lcP K<~iGczBE' wu%KbmBgWLj.!45*54fsS#Q@RXBp{P0~!bDP[qkyPK D2T2[6&Nv^Sp.6jF0<	,@7Y%r59#Kd:R[,s~ qlF<UGsd-w@ciwH~FWN$*&c]$sMv{o7F~`m^>Hb%@x:cP0y/Y-FD|K+MACB)+|C1L}ESY?Wg~a*#O^X fcO	xBJG*#I$Pui0Nb}g2^sZsT,Kg>jHI@qv$Xp:dB*ha1^ i|LIC(pKCwO	vsyd/RG)x.%i0YSiAWv>dR'UA0,hFY%^!?!1@+RH)jVf]lSBo[S`ZboB,touMv!M|*b<O?'yV]Kq]&1S'z$UJs[:hD>]<9oAHOzn/5LMQb(|tRE8|YIv/P):g]fNIlgJTol~'Ag=K1?DWm$	UK0)!''b3EW3)[vs2t9B9Y:<Hc'8%g=+S):1W!y@l[a7pAK 7q@CYH:D/Ibd}1=Q'D3T;zOaP91S9W6S.f%{t0m_AU)c%#T[QtIQp}3B$~j2/s@)m>Q fO8@;94_WMRa;b nV=h(8D+O,r2@`z`2^%]ka+P|xb2t eev-WiiU`b+$8~&`[T>Ae:#)*Is%YvZZls:n5-^$GKFvd7Kl1sHl5I-pG _a^3ZHs0sHG]AAG*wkM{R<XuacB,D< :,i	FX1i-.*ggH=E9am8r}791P%Z$1T1b8<d6>IgJ(6AXDEn+`;PM8a 9&?XFc]yQGr+(/bU}zG@Q^%4'lTZKIF2`82&R!4aD1/Z pRUR#z4x ]'AvCFNf^oie|kOg5;$^VVO%2 :0YfkTRJ0Rvs<`<-qyht)lD;E;:wiI 2M1@%#B4jGd	p#jF=f	~<Y0_skI$)$;fxsh>0QG];E.t#x5&hR:QD-7Opam9.@OA-b wRDP*_@PXR5Nj5lhfv]bRFqrT_E6a1Y%k16gq[UHovURJfU)Uqg3>y!*RK868G=pXEmqWC$-V*WXmZ2+U2jUeU-: 0r9 5.|0^	-k*-'L8PTApuB4wW#y$^~3& `1IZFOsr_p9Vv%vlC)AT@Gu$1AO/oDc#0Le*V2=j7roAV9JScndO<JXRu@wvxSs0oE8A;]( Wa-&=6E@8<a#b`pB|1d04^CQ99~DBb<QWIx5-'B-1Bj>tD:/a/;k|?_'.fd:@w/| w]; =PcFb(_AmW'P*UEE@<M	<EY[VOX%2=QZS;aQBQ6qkzFVvj]YJ)6 ?,)U&x*y/Lidl(Gam!E$jA6foP~2?|k0bDJ7]rNY]o!?[/LW<Q6dx~w#pm6+*I]q?>4 {.i/EG7`m-X+a3$#D`5{P$l6|EH]yFQ,bEN?cJ7S](t?ObG+}vW0j~^Zag[} )Y2,|.zwBv^MHrYfdGUgJYI|lsW)qi]d:{f2^u(OC)A9D4fbKRatQ>oSn=wNo(bx/Pq~$*A]J4BH.W*7Dpv^^EE++VK0B>DE2E(C_OaNXqs_?K&z}$9>O9b:_(Ng^|)8OqAf4~WU+j]9+op}AUeg(16K]Ctcd,$Sb8 3V90T ym0hr&6?RX;EYPdX$IOu=u8su#vWRcKY>xB+XN5FRq(L8m>.^bM.5:3N-NZ`mEY_H,wuK4jDb)yiJwD	'172k7KA)Dt7{x{apOb5>^YseWtl)h9O2^gL=%~lLYpL']n9Siz&SB}$mrG<$2bTUW s|wZm>3*PN#jsxez]cz!NbnQEdX;eNXVrYw@ZCbb;Q%x$T]f',$PY4(iy:1P4mO*(3jbK%+v[V6b>}n*%1T9IRA2Tp,CSokw+T%nD={{r>0CoL{]&7- g ePC&/@B{Q}Y+&nEb4,S2x?CE.L>eXzB(	 ?WPx9B35'(kl{TObbDi-ESS#H8+)bwC-5C+F}XW1&.mpz/icO^+;F.;%Y=L>?I yDSK}33dT`4M,TAi![#gI[-+UhqqP3#u d]W|bem:uX@%R56CCTG730)3INBQpYhW$R~Re1ybz|NUXe'*/9!etm;S&BbU@VIi?RfTuq}wnw>[uyC6}ixLSGFljr!6?N,;~X=(YHLsH=0 6XDsTzQ5'Y~o-<-C uwDvyI$'5A)n7Xrxmx!/^Mu'0!Y_gW$^yIb|PJ;pycnlcGZ*iyv)fVDtFX+fMHY</<tg~g+_G LUP(2/o}W,KdK*uJ89K[*SZ)1|9XNK^37&QpJWH)E Xuv?:0|]kv&s|iUpHn)liD{c<m:ga&ZqM7^2RE2v><6_wu%c#&lLC^jQ&A2	 i3t=rX`D~WwpEjP6,B?BJ-]J5^||Z7_^j_uUD.rW:sJd8rSLo~W9-!NjRm1_vv%tR`K-2bgkUEs&'gS!Ge<tGGNl$>pgd~)4|3!T28uR@X'	'!u><0xJbY9'OTcBD16;%~T53PF},{f5tWVJjV%4j;,X:A HEOIY/PZ4*Ume/$1^76raQzJ kEy6n&{]cm<e'qE<eW(U-{<ow`YK0b>*D@5ht*Y5A>unM<KjIn2Id$`;`pe	#/bIlgj2yzaSK^k]fkVD7*RFo#b%S&|h1Pp,%w?ULdh,NHPH0o9{o($<6wq?pl.a}!o>l{7zPWX7s	:@|4Fd**,jYO(qR7N3h5`z&=)ZQ;&~VpJ4CkS0*akHwEF~rz?%;0=a3Hz[PHDrT5yGw@<X_yLAS @nUoTr+k[T?=za]	'R[+Q1`&v:p*So_,[ 5|N/Z4f(XCyHu6L8j$j#2sJE4F/RY1bPP@neH O>RE>D0%#')W5osFD]Q}qi=O`L VM_){shhFXprW[mdl|a	Su}H-O_R45,6OAd2UmNP'!&H=BvUGiX{3yP&KBl:^=v8g'H{f5=p4jH	#4'[SK!TgAks58rKaR%U_1 mIlQcRYa`N:rWruNz<_9mYDF~*|qn&'.6tT7+$Ct9b+USxGx`h(svT7T;CShyB#<`0kyvqw%u	#Vd`B8B3b3Y}]&X `{2MdU$c'se;KwJq I69g[]'.B7EW8](zrw/6c%j#*.$gw|$9y/J,{9$rVD!u-{'  ?{d'bG$+Yyw$sIRHQ,_IG;7-)5PWiNLp2fe/&@$VkVO?7Ut6NIWpK1Sl)g^|I%A~A_Ti?I;x{l*}pQ41~H?qDxWbG~/K?0=83z>A.3G10CxBEArAH>z}:	y7dj_'`fi+Rr3YA'C{`EC2/9}=-CA*N:Ui}`5@Zry	r	<gPEu&|@OARt5^#q_|F2gB%`O4acdKvlMO*zE9Tzc=if*.F5W]{SnNvQQ	%ebuo0[]@]Q`AhIH%Vm:3Rgb9R>1`:|AamP*ZQI}54da`41mV}VcY61	<H;:yGM.6_k)_u-zuD)Q+[26~fO/`*$^0>[{[`mPL8)}X[oc?Adxo<SQs5?V-h`#_vw5@`~)(&O4<Mtm*0OoskRF;<'/n*C)ESVm:Z?#S&~9FPKR7H;Q5-?$/asfhs]58O2*(87`ZFT>wusM'WT gH]j]n_^NF:Z4SB+<MfCzn1zmMH:G9qI%B<$)}	4?rYAdGBQOy!T3RlE[b 2B8x/F$F7s!kKY:}Ah;AePY6@A[84s?D*ta-*)MrVAs50mNO)1a-[x72`43H`L|1*ad:jVcfQV,zHvcqkRz/z;I	agI15r5D01iw-B$&	kCV3<!:Yh		Y=!,}!#8 q2~)aPV;o:eDX[6+Ow`DW6}sy-]>oqkLy`m~=_CmD$vgAX	Fza)H$[z_-Fs:kF},c%~=T6/F-~?M^:uUp8KOq1VPORT&dxiEl]Cp>	-q7?+8Tm4qsYBB}8fE=BHrPGj([`.j]@-%6;3:IROpph_h_oU.1q ~|RYT|GQN_^23UZn0k?QyR'?C>%'Vl~Gi=^*j s]<{0HeBiFC)y8#,)E2f]/+2-o9q0GnY,AS6+`!NwK!#Q>:E26|Z321	lYq:TN0tK)DRXnr=U,Z IAkz-1`@h`]A|FW4l/>%-uKu~h}fW?G>M}!N}k6qVe@Zn$-:EtDK0?UbS+0+'p_|SkSp?U7=`/bQf>!|HS2.E|o70^0MT9dw(b9sy9UXn,l+gChOo*hcz#{eMzSSd	^WMbC`W#N56ULzd>v?dG.S%#{.&FC|Va7N	i|@]y3B[^js[hH'*#	a8Gm 5dEApH679R-J	H	)k-%F+	IJSr~@h0^Y)'rH! vi-}v!Bb0_}@8ymdC^@PH)BV-T	i%aYQ:UZ<IIjT=>3^hmHw#p	)(=S88,OU.z]]vO6}#AHH4	}E'FMM$#W:3(,6DcLo^V![q==4a^=4nt@H2M& KA?x]B3J00>!s0.?.*jaNQL:RWvI|J>bV*6UP^oH~<??k/<DuWk	>IIm2:P61GS*6f_fTx_fAyrL4AJlZSg]IBR=>&V*?1506:AYD[Me@w@>@-262		FS|%TO2fM#)Og$3Ha-dYs2}Ye	+I0(izf_-}(7!gY(E*GV${a+~M/<6yWBC<GIi28N<dE=@]3'-_{4J_-hb'BR^54hgJ_[w0Q?,:(#n^Db3- >C?{<OyUNmgb'gF:7d[]I<bMJF)+c}@+S<$*REUA&#]m;`/1=HwN)JJ0O#{+F!3uZa:E=`jX8!9xHm7QTgN}YWF:vDH@(7JiD%8HQ[?dy@%3]6#4sn`Md7|v	27b$*%8t_'2Z8*~q{Dy?C{Z})6EY7{>ED.J%8S4b(E{Sl%:~Sza?^8uTM/%TMHNsi&5UaoMIS,52g8w-[/aA+JIqNR$d$Y]]M8w^Z=?`241'f])oZ53c#Y.Zf'2[p2b40sC8+g.t8tkJ0vRa#8tSc5I JH`12Mkg Z?>B#If5/{V7hQdX2Wh8J0Dm,u,7:_^q07~:=>D2@2hkD@}Q(<!L{q#]7y '0<;Nn&p?V	<'$oGbDfiT-Vk+_.sN_^p*a[1R(WgGaI~7db`6WA	dTccJm{7YrW#yY EB?:K3saTy`^QvD<f44u;L	e'B*`(bXr&uD/Y	d0am_{{tam1B`?uM*nN 4G:NQki%X#@bSX0We2x%'7kiU<J6t1,*C]<6xhE<;}YGR$o=~:Spm-h<8,MP)jE)DyHa7>M_@z	LE}!O9=Pw}Bu3n6H]j=FoQ$	J|/w7K&?O0f!'xb?~LzV a,`7B`w]k#H=_P{:d)H`7c49*i]90bBM3]?`q:-GC?>(R.Akme,O{BoLfEK@b@7m&sOhFH6	&*>'kZ]*T(72 `.Ni~Sy8S5jYh|M:_*lr4[;h!l:SFo#P{XU_v#/V2NILUK5z	OILJHE1zci,.oXk7#F])/L5#s+[AV[('%Oq!Fw0'7z[Vu9^khn[1}L|wd@,LyxV$[r:taKZ^nZ#f6Wgh'dOX/j%auGz4.<Yr	29/2vQ@-gtdg4by:tR{oK:A`k3sQ33i>riT7MIcc0*. (9XuN'8'uEcA/TLEV6$TjjBd)BuvageF 7$-wk'pZOBN(h4TB7e~SJ*$YY-{&sY0?$4f0=-QEEs?V9R6r~h}4 Uc{jMCzDIxW2CS7# ;|!623&*-Iwv29=(~1O||XrQ*Ybi2).q`E%Dx&0oT(1)L[;:(	|oR37YqKT8	w`V2U'ITQQ}@Y]	ARGagWw<azlkKwl<FJ(m3|y*6Eh?EIC|)J8E_ I9-?Dhd-jTe;v% 	LYL=!O8/[cU?s|sBa:pZ;p)T1V6?_;.fCu^ #c;2R7ZjmX<Ak2T2*X;u~~%y/0tm	S	0P;'BsD^Kl8RJP|NW8t}^n|<CDjB9Mx.Q{;)}l[7{x9WXWO.dE:LXb/5pI0$y;/Rri^$5N/|>,8_6J/~gbq>1C1(e3}=ROUD:q01aFWP7P'o]*3dS;:<g$,J#7JZI(EoiyhE>)_5<!ACal8SU+N8EkP}mcpx%	Z<Yw4V1. H N!Z?S:-]`}+*,n5yfdVF_2<$7-7f	%g!%	 PN0)Ie&T%rT[F`^`><T/|vQDA8x64#:T>W	YUr	U`J^`2XN=&TxNJP@qTR7dmca1b{Ih|Oq/4gZCEhxA> ho!+&a!p>-.Pz-x/Ta|n{bUo=[kz+[67_DU*YTO#9d 	me>$X4lUY[7Iasr2>m9WCQlP YGbMA0!6h>/7BnC^SI1?3Nd)1HiV35:<(5>DM{;XB&:IMT3/^e]K02bMk.!%&<d@|4N&ryq,,uDzdt5d*+IkWw3RQx-jHglTQl,DVJ-oJI{BkR5!j{#3^w15yJFMk3|K>vW;U-%I+!<$Y0>2d&_-)R%eM,4}?O>87v2ib8Say,P&FgP&y`Du<	DM(p 	( :btJ'*}C@Ab8tQvf>,PCe~jLi){3bt&98G(EatB[&gUn0.A.)mp1WC}!j_'XtO%dw:!W8H$9UacOi*8U_+uK[rF24XTI|f`heSU|9#XX_9,5bN02	$.	9L79#1CU<@2t|J69e9bs=1iQ0OsD	g'.fZ$$h-+A&	>K5LE%{3<&7$@S3_VSjx5hZRB	(8b_/_=}b ,-/'H#csP}%/WnF`7H|SO$g=]fm]XXHFp!]Vo''!s#l1p432G>	VHE.hXgN$i3!60dvP2e7$J:vI>]<`s]Ga[vu={)@C7o11:^q.L@FX<(0ac}X3czEs~s?V-C4( cZZZL|JAA#%	[aw57]YM-/ew^5_5Sc>6K6b|R3JW_E1ezN0V'i.vi&_JHYiY7a4c(-A<[R/>sI{pK*yH}d5OtqH-G~T<@2,j <R=PsZ_ :TZMu($<$txdJD6ld[pJwaDXyF3+Vt6f^E}(<f	]tn)]^@C~@1Uj2VMBEh4b$<,1)D-q|g9S'MFd;+Z2K<X9I0R!5,V-pjIU$Iz_)D77O$'SK8X['/8&(:Q.Vz(6'fJ|F{W6N1Y6h&8c9_^%uE*%sGBUd	$qjwc:9'6.cD$ET|U,dPEo#zfLaF%MI_H()'Q!_#xTf_:!<m&(%9ZOUF_h!#,F0`xd1XF/mV4YvFHCbfw>PRo/X%y~mc$4J}X=,hp49eZV8<XfdGj3G1QFS5sZJYK}}IZ1.}FJI00Y0F|y4s/36^vS0MLPLSLrC-f8Zq1bc H9aC@]MH)vdq)@t19:Pt+6%[_=4@>E4Hb<9i1[&X}I#7sm&W^1K/PbbwCR(V,2d7jE6l_K#O_`eF5:W]vF39u^47uJdq..aU':PWG*Mmbu7F|#4{5IA@elM&X[RQq@{RNmdy[KfbcLmJyuTd# tZZVpn}ee0dlFJb+[qbwC_QWm2K%VJp{9E'bcQZ$vaLP'/)Qk 6!f	a|bqkDR?5'~+DE^WJ[)?Y3?0M?&Yv'pL>EP48LpWWfM(49DvzNi/OG5UY|H6M bB65;KH3wT+hE49Q18gd;RDk<	A::_n0>#h,	RO137#=DOEgyX)R	m|zSe#QN	~cWKFp)n^o}A6-NC!>s^8c$BQd3'|#0't-Q>9EuZtnDAd.EN(#2Y9hsL9Y.dkwcI*;cUGHo@BnSUYCk{=H&.s$]`&+AAq^I@&5/)44Od4Is|O@8202+-TSq	V=	{EW{CUyfnqY>8{.Pd7B0qxV'=f$&/>nt FUzUI^)Fp87vqV5V/i=%]R-;#8Biia2}&t[BOs%gvao%1mw-c>G,5jy@^l57=MCxu YO8J*^7*asJ@	BQ1FDcmMX`,}N3US3o-jMcOCL]yhPNOWYea6	REIo>/e#R&/L%b*mygZxS5<i70[NAUNdf`f;cNj3Tt|_ :`ul8a0O6.G_{wrD$:3J1d+Q8)B[R)v4pxtH~.y,t{})wJ,Hpl	KKdPAYwCH$5jQ`QYTF+UiWzK-n#7XjQ!C~yDn,s#MVW5N`zg,H<7cQ&%WCJFdcX,-@J2eVmBS!3a F/$&I&H|w>2{8zXOC{	&?jt/{^FeBjEaAC5is2I29&O/K(^-O}LnL3AQ.mx3,cJw=J-F<6?#JisFKS@~?L*1sHhR MZ(BFJ6|_U&--Wktb.b Uj-8kbLDr>r.|@;EBAcP>-p1	M)H;={NCP2CRm3+%MxVeH28]i6J=4R4M#a[<xd)(tT6#=4gC?J}ke/9-0go{/&J_6)zHW+_yY8 @v`s0Z}SQGi*dJ'unChHf$4c/^5[PRHLBV=n9SLqKL`e(h([A &HP|W%<RC9!O?o-wZ!C_B)tZ1G-$s+:D}pFv+yZZNQa@m~t9kn*a	?5KR:hN*]Qtm&x|JoX+=4hD<>b{I-b<4,P4DBh5LU~ZXFL~5$4=<N^}oeBn8ukxb2	T`u^1'PR~]B)fIL%EN3jalB'`#N*Wcn%bv~dQO_{%'n]pdWPC%2nZpj=[L#SWj(Rif=Z+Q5R@~yq>$l2wA 5x)_DhXWkF?ma:W,hyU2 .(r(`reVF/O!xD${&N{9~boo[(:Ea5LV80V_cZ+4(D: xHJa_{b0?9&ad[{PXPa xq3`b53f4ga=6n!]:2pP+}?=)LZ0:&^a(. u&R>v9|p)CtmvX(5WIe64+<|>Gf1 :E; NH@3nk0;@%.Q	jFTq{5+z0I!:D3(EYUVG#-e*4H5;:k51$R<0oc+?LG1tK2<|Ud1I)xq&	N=]1xtJMLm6n~21:5>KSC	8E#f@D6!&d.'K3-[OaN0_eG!vt):F}sUp>Z Qy)-8H8tT3$Gd;4qoXFUO)Ex?o.Dk_iGDm?x>249_IfOIL(Bb%P]yU:S@&W0`(U[SrW]v'i])Aj:=[L%E]hx>EAl/w(z^DU}Y~=bCwS8bK'b+=)3]E2;-R?-~C?#'LdWR$k},yB_nKU'Gv<eX;x9(x{e`:.;MW'M 1-r5MxP>-lO(Bh#wRx4[-W):G}p@+Li$T(79~R[+-E,_G=hpQ&[#-UY?c.X4SIJUp6F]t_Dw8B@54,nu G[v4A1]^J)dRNgsz@fOx.^pg/Q Z*Wb	?V&hMz`Ha5z.M#`KwW3s1{^T.z	SuToQFL>aBbYllJ:L$sQ^4w(wW3S&~@kZE_[VF>CLWr/+_`nT%poG)9OQHi]Y2E5;TEr(is{uXH0x;WE]Ji:C R}(?N}f/'cw}#i]'?#xe:*mkP1Gip^rd{2ZqEGtLEwNE]f_0cg+4Ns~9M-(gp)fjSgIXCQ?)RH)yZjK^b{:gtoO8_#|R0JYmx=>B>@-4|xp@aZ[VW|X[i9&x2@?:[ c.*U:0.V]/'F'*/|5e{<pRD#yq7	r9I~iLn'.?:Y:y1}Qs_,r9T%	cK4B2y	C8(+rN.5X8=sWYP(>WH+!i'_EABgC}$	|=<23_H	EB&tC=H,.uY4-DVTrk[)2[V(K@A@8D[j9<epiIN)8'`hXGHR4?{FY_{;>D2Al]w6rd$4>=hu;C9~Wk#]7c`*y/40;$(DV&En8T{NcN*V=tuX(23F+zSI	^vMNn2*D~iRWFf,^PvB3fIYM^tq+StxtO:$F-$$(BA0)/C3JDNG7H7zOkJKBVNK2NRG^XE2=#WQfL}wq=eFCq}j<[,_ei<$Cq+*>vJr<[SnKaS%e-/C&Jq:0a#+J0X+R{xVdP[)k]Bm%H=7y2-4mlAzepN~H]{TqLrdv&-TKKW8Gr$6|vtB%Pv`U	le/$`CXbS}W;){2)@$GbX,xC72^kHc YvX5:I/)6ql;'g7)aQ+&)T_EP}r:7dm&0)}4.<3<|IBKNTS`]-&/9qz}PSXT	$K}psaSO 0#Q^ DW(E@*G50oT	m F &=ZNsF2%>~Wv/F*v6M?+(K0'XX3dK/I$(>$:hC?gh;pgQ# 	&Y}ca.6D		GSZ*Z@CP;ET{2TfN)*K sbBW	22b@k.Mu}H&Y`^>/<~T0|4^A-g;*N>dtt7=it)e1(I-*-,kB4_SBRQm	Wsr^+L_y@743>]C`dhIW^~F6OE[jU7L-nq#cIv*>uM{/	bGYJd->t[ma{#A;rHO.AF%!y?[U5/Ln8G/F~eH8Ak#/U3Q>,z_ oM>yU$dH@x+LZQQ'bh-CmAJ3x+$M{H-sFBt`e#y(#+P::6qO[7Ag3Lgq0m_Y[>~ylclC;V/4HtxTwH'aJ7X~8S(XDE,*N,+!c ZxzVgUfG^uey`(D2Z8h<;!xqDW5m!|X-gjUa=Kf[>0*Tg!_^N5cA)Mb0t66B]d6rfrQeas;IB^_gMNzo5csY&B~G`e+OJe,8?RPe;I1D>~R7|3<C;F&AIHQ18G(RT9=$^9#=5R|)xb)2;I(@`7QW1L,RxUD>?&!cJ7gy!gBYM	}(xggflm<'|TXc*w^RfJKQIZ?Px&m3c.&a}9oOD.^|$1A7M,n}m]W]7NU:c.c3``%cnR	>/r'T0yFC%ac{Zb6Y!(iS0F8nwX9Btg7vje$k^+'9iVV)XMmIMdd8~4X_n|Rp?BU(D^50zQN)@J[9}7is1e!rd3ss!=bj:P>7z-bT>AjeA}*XoZfh]@F*`6Fl>(Q>uJP_f+#*WRw)&k2| p P$K.p,&V1`L+k:9&>s>*(Fz`'-s?%)?V0P:	tR^P$5 }xY@>BHZ]dk{cJ2LCkzj~NQ9v&:#,VnfV]8d<'HG_!S~hk$rO:qAPu-`ma#'3?.tl?UHdQs#Z91~`NuU#QD#Fu	K.`G%N]g'GYg%uJ0V_?E)wdZI`SnAebi(L)a<P#*<B9xat>Fa.c{{eh4;MY+-O=3XDB]+>cMho/JMxG~5m^YkO`WymE]L=:SZ0`Ic-`w_R_H=%0UT}0[v2=mU_t[08:[.;4;mYCD#18	,N#v{6TIIqPh!g#j|r{5Jg,};'#-s=0xmPT5i$!l'?T.BE#cq4Q7gV^NVt dlP`QV@x[_h#Z>5Y{n,)e&&:&.XOap[ZGG8pbnJWU~QF5Vom/^N	HN4nt^	K`B1pb>R6t?10!e1!SZgDouWWHwIF^)wB}d/[r=JkbE(W!Kpu/).e]4Vv	LWBh~AX2~eY|O,drw ^PlVMLGdY ?V__3=*}|j1x^ ?pRi	>:#)jR9A~}77/V(*gHlLbK/h1MR`ywJ[Xf.c4	!zC^16q	A)I$0D![c4LeXIO<A``%QiJ~=:r8.{+xj:y/IO0h/KF9s!-$5c)A1;QChWIPJKRq=)1$/ Po]gf#R'Y>S?F&0D^$|zi=	WnYu0y(S'[skZ@I2g?}.r=T#9Y},$Ty-	Z!/}F9x]5]G!='TCA;(z+*d`/mF}6M15]k/0TOXTxMzn&-[#=l~}V1yp{.G$nY QsVI~/TlG /C|:b/Mq	Wv5-G^XRu{ffS 'w</=q,4cRWt23}VamWu?ksTJ]v6q~Md*cv+#t_,gs`w8%arq&lO?AOhF+iC@]0&Y}jJ)P&O++C.8Tu1$RI),,)G?x(Er^0 gxs->3W.>z0;4$rcw~<N^u,Kq_cu3W~)]heKWm]X;iPRX	aBADTmXHmN~c	 ,=[}`6Y@RfQ3%aP`n8FS ~HoG9)h]]0,4NU! Z3D%^pvRYTa^[We5'T3$b6!)2 *L	|$=$-L(+caWw&?]m{<aN4kb[tZfy6K;WXpG;lPSb1GG@MNa4XrH=[?:t77]=oEnD V-	AI8k;./#lhmC7 @]O!'4W;h^;*m*&2L9	`dgr+W^}_o|/veRX{PD|VY)%R/FI	OE HSEyoJQn/2!Zzn2H7PI9xi)ROFKkB9XPCb||}![oxs~,uJ2tXeZe`E#!KC{P>g!^ieH:`j)NjYbnN!]woFe%KuhP.M,:PSCMq-P(:XIj!! J6x_I({_	MC!I5lhA} (*8?f-/lSJL /=8f)a<xMufMyH|/821FR^QTMT8pjc#Uj]tx8Wr`v%,QCaE7TneHk1@`OAE3?577[wUB*GjO+(DBOMu%5i4ubU'KC0	5eTQyIKr>M W/CU?[,nSo(qmvOknwAPJ'@	.R2`lD&5UKa&WX;6UKntf2j1$c	QyE^]6_0w{RAX-z+J*skn*LBtJWgK}Jgx/p^V=:6CDSMp|{UCFam@-D3WSVh*'>ZAMUN6Vs	q;i*]}nrDJ(Mj.+xUgbYfO	SId?Obn:I=KaJ3J8i8;|d	1gF;T{t53L46Iv%>NHr>pzGdyU6&KLO*)e5D_=A_6`pvK+(%-3u(PPt9C,:$>UHY`b/{wF	v564^]FH,!5zwTB/@uo.R2>5pm`{U)Y<k_.{MI`q_WdqH,v(_7E{^`RXS-Pd%Mx0 GvmY&r9,UY9:30hNe.T_7(	-	lhI:=*Ng`[w@9ug!B]~JWrM1E3[/P_,`M wRJ*fI,G4QLL>9;WtfYl&*]|7i{d_%:f7<<1HKK$fCSA3T)^_mKTQiU/(;j3`Z'J}!/X-H$CJ@A4jKh5	[?NP8M8`=vRLq	Q.(.];d<nG+%1r lJ:]D;_c|F`;5S414Q8lJNtoK.]`{c1^a0gV6aM@i,	eIJMxs_iID4$&|RHr NI 'BiT. PC#(`ae:RE,j3C<`v,	'gK@~:?M2`$ U&tF,E>1$c.-0pG0B,y	zSUMwXBOes>JP'az>Y:G&w;L#}nk5Ijp108{@]S|G0bz^&O'Sd8:J7>^7*.Kv?m13/7}'X(@A1GGa>Tr}50Jxzd:lb</3&H9tDI$`P2_[imwys3p5|l'	2pZ7~2Jc1GO`01Z bIg#F TrqZ!msJdSW@o0L3a^(p@HC(KHkyx8]z>CJVxL/>Y>YcFD)zj&GPK+%.=HQ}|J^^+NMpR*2_6P{DJf>S)3	VBwVA$$Q`:QhlPYTjS`gu=Ue)3}_%?m[DG2QXjres=kLl1aM&a{j4_:lQ]tWon^4q78'EGJ}UT|6K*'tOGO{*A33Zo@St(SX$OW}@v}Z8*bhCaf=28W@PZdF'{P%(l3|L=PMi_3<.CHR^RFVF'r&kIh,]A=)cLa	51Q%Ppg CO|Sy_o_/:{r1.,8%e,QWwC%To>mA]fzpWs&.W&6u*an7	yN=u0uSixyC| ;	OB	yN_*>yNic)T	!3?LR*s0o+Aob^-YG$q8 Rmb7N&-IMxv]KRtp-l'wB$%jb{dIqPE4.1]2xASYGERMKI{b!~a>]BA*?!U	 s)c-GenK	FqlFda6GeSFRkg*&kl->ONIV!/!CL^_oeH(FLpS@6*&%tFI^rMz63H*a->|M*Z:]7<d)Om3s1.15 v1)E3T0lh$=:Y- V~3!t2j6sz+	4ICjsxt 9	t) L{~FIM^^J#g3goS,[R7'Eg>	P P &;]AG'2Tqb>i^AS^Q>#=l[$+O+T$H0jT#)OatJHW+bjAT)&.><,YvxIB?XtLuzfA+HUC~F~'[g:kzPT9%8DB)7kU3x^/-	j/2WuYP*V F=]8b7]QUf&}77`7YiL}[GI:f@9+9IKjXPP[=A1Fe]&Lw@:_.J?`%;3lHQ?T#bx	nP1qU,,z<N_26K]7YBsw74Vg-)1rbag)oW^lI,2]p	;Zd) w$oMi#|K7&&X2D$QQ70	iLp4X)jvZHG_{U}V_N (Twn;T(3kF`:-X	pzh|y))g9+Q.EQlUgz@9V%O&73Z:l]{N1&pQNyQGUB,a[3`?W1DQF,H>R;P)t' =Sf 	Ya}d:gd'`=#EB9@cQfS3_LFXo1~?&0az(F+7+vu{4(2Q%y6^k!cfVI=GX*[@	4.|3oB<Gq/t~.-/t:3Bh(zg-jr}FHH`G'gI%Cu=4.E_G.w:&!R/}!	tJ>:/d.0VTg:XSpK(VPg.L_p(8$#q^okF=1df R_?Y_4ri?x$HbpxZ79*.B;.e`{mXA7:?5tzt8C1x.DNZGcH9V951.Izb`D0<a a2i22LI|@;>#^+r695qeC1!W+.`}E?Ju h4}_r?*=z,FVa.Slkab+<_XQkOESQ'Y[6OK.eZryBp,YqnL<4qzt+|7LG0K3OF2Vj>a$ I?7q*Nk7vI,(:7LCs$lyyrgv}_#:>PP3JcIp ,*t:zGXoJGt8Am_,V)ximk$rQ~*'eDb54B{HWIU};]&{M`+f50ER5N!*Vp	|2 ]f&<aU/S$:44<=FgpJr((;3!l~'30}Jf;Q%n`Gx8bZ* n'4Ek,0O1&w<ZMj<YoVOTavMI#A`4DzZ3]u${Ykgy=3E2j0O+'>J#0S.3HQ1??rpT7RH|RQKm)RpMqU9BW Msf}y_5D!P*UoAy*pL@DJw'K+NQ0O	(T#^-.XFUGw,@q,`AmN*ix1oVIDN)8DMjv[s%T:$|Nl~=7cSR~O1(Q(^+?82AA:e;P;iMok^]p-,*![=0DM<.k?O9(vdn_0a-N,4%o.LL;MErHgiCT@]& SQdEqr#<D,EX;vA[X$!j9F}<&	7o5QsEP[upRm.X?Y9j`o[&-_rCNg1oW,+Wd)DPN	3H[.#?q/e9{2;Dhdi@VUcl%ao)V|2gaGPV.Wc'[`fR_o'4?Y_aO(Ga=zq9<Mt5*:.6Jx/.Hh'^N=/s	S7[ExOLI*D.QFySm;I,ySUjZ?pP'x#]{M6,^#Hs(_?on6? $}TY}Qp*Cjk Xq.Oeh#[<IfJJ2O^^h!1G5+Q^Nv<P0A) DSUF_X4011x#^IAC!I|s]%?2`F0[NG(1%	{LZMpCexw=zN&cL(U.dbmZlwVVRO5>8OofbtH9rjXZZLHvR#KDwW0Z(1|}5r^gufZ4SwG6K#H'6PnogS>MDGp72R=8S)CD'B1o.0lc'9+foBTydt$d?rwm<kA	Td?$I>icD1VOg5:;Fo:nL'xd+-Kx5iQ`N$BqLuUf*4Qf;H)wN<++t%TIBHR&Kp-@H>R|/tYotbGXW@Vg?JB$8('#1vDXP:IO}p=i	,8hYg4b@;NU8_{<W	~>d{!z`zPBZVKV4thIS*Vk(2R)|k>3yyZ8w0'Q4^t! HU2KFFRnR|<R8pjE?P2}A -4MJP3.vP5#J|nZJ'#i.bFg9'6Ylg_Y=t2F&$qd !5Ij.3S7<1t{O8Fxzl~] t#4(D~ONQvO9b>w'OZ!.4z7w` 5938i]?mvtt&.2BXY~ly&qG59q1/=4>4~ZcBUTiqwZ`5hPc[	K'dd-$/Cb'k`4<vjjcN#lJ^8n^f& N$~~W4R_Y^8<&h	bT5Z-Z~(*Vc>c/k1s;GV*B!$P>vcVVSJm <u5Do[gOxh(+EW.UWU!7RdWdfNDFmDs[--FH(=u{wGfg(VMK:_im.|~uZDM]Wenm9*'u0	|F=bODC]8?lE@%ng	Q2kL<K<Ev/rc^4vKuHO;`O3-pyfdcT96Jb:;Tym	%Aa^#aP )L%.e]qm)ySWuZcL8;H]TZGA*y6Fl	n]J$p~f8lQrO(`x*gM=3FKC=|Z=P-)O);-;FJ<	P!FK.)G'EVMoXD.|Z01D$4+*Pt(dK[B;hVd92@ ^xA6Cqz^G,eL$Y{F*Ly/Z{f>Y=v6c.}!u}'5<H=wyPb~MUDp`e#>w|E@~O&)e?X}:E$R<.6Rd3Y8*bPQsB)*Da,nB%:@$bqe+$^?>1TH&C]!_5bu	 ~YbO'^3D?_?pP1dUAUffDl.,=9Z8e=/mPfZ5z	Or3Nxn%_QKsznVG#z1ii|gfYTHDK@;WmfOJo v69}:U=[I'DsFD<JdgbJ	BLuX4v=rwd7'[:*YzaAqX	XPXJZ	?4UA3SKH'0!5?~_fV`S9?+%fIQv<D$.XQ#Frz7By$w>!F1DdQZ>>}]o>dLLD[#wpGF~`icoPc5s/q34?fjM,Ai-`(|EUgT%*Z?pj7'}81sbF&CmHoBT4em|/SD{(eu}#0.B>A/GcL9I%$q!G+E4<?t20%tth}A*@0nt$l[BWf9in75)1|VFQM	Xbxo$w%gFC> xH&?)J'm)*}$]*bMe~mNmge2t<;XyP	P{DoD|LlJEa}H:glK4udcsB~mX`_ROR}V;	%agh*.Bn(-}BHk0SEuW|_?+Vn9lY`@E9p 4[*FzAVORa^#ig7{2cPq2vj=?H54,rQ !..xPz(}00DFXXf/c0 Gc bf/=:QvTZBwaZ&ec=Ow#Au4M>Ptc<{5M+	Gmj!/{jP}@Bg-&:N)N_mz=p6H+vx+Qp><?F$	+Il,}ZnA2+U+{g)ExgoN>eM<~f>>t!.OZ#B6jqS53Be R|AqwnO*0`(B,RU[,FFC'XX|wVxB^`A@	)jUQK+3Fg6%dn$R/p$)N3[]zU[o~AwWC+1CB!Hk[1t@C-Csl(p;~_%+p51]*eFzwN@_6>bv.6~}m#DMPO|/IH@V*r@JJ%}FSfsEd~rfS:BA.8<y9V<&];ZdpG)fv^SCJ2is>1k8:drmj[B:pL(6B5)d:N<^3AzdRHZvovJ5WCT@&jpYO1c9ZM<j8	:FcX}DF#639PH5URL`lHS~yO%aOL7L7OZ2I)9]->Xp/IE6@}e28:Z'5R$Wo>cyt7&>bBoq${we[N	k68~K&[o*GO$&%;W:<bL`,qdIsKD*2cU.B#.M(09>OYDr'$+h*AvHehf23,YRS~X4X*x$oQY0o0e	&/EHM}H!Kf<*(^M<)6uVi@.'U$3!~&`$j@3vCQ#1to$^(3G@)6_g	d2	@Gx|q-CrC+dI*ZkF3$2^md9R&kfo-8Tn,v +Wu6]JS;5&BR9&`{9aQ&V`k2YvAAR,=V7KZ;%DlZ	R%(c@	[*(@3&qxIXkE+Hj=4X Lg9~9#:I:~Kr-eB``,&S&2x0-[0QYJ`7qPt^`|QB80;=cl0Ryc3^9i~l8twf*O!h*Ph1@>R4m]#>I@=IX.:lDki@,5	Xe9o7C,[hG[3EX.</E#VUcl!q^Se;ZE3#[Eu7kd;/A{x9TxA]n ['4XG3/+E0OV>@q^tvI]*[2d8sU75%Kg`<ty~C<iJ[ A7F3mAP8sDvb35B8sp)K8+opa:V'AF8ULmx?B8S>!0|t>|[|5(pyg9D<`l.wbULvIb36/<O7-nGII!K%3n`.kPzffPjf3OT@f,~}:F7^=PRu@Zphf[93yMiHLPB.;H#A3`1xhQM>7jC#P,y1O5I,C*9ZF@xSR{ZGJ]TF E	;`$?H&.~LU_StE Xl8@%8Yr-=e2u(*u794*[{<<q=RlI66 HzK)XAVJ_j*<+=rd5!vlFKW(.3[8=I=D!)!jx}`3Lh&Gh!2+h;R?<'<)M?dAy:bLW:CS_SsU5&yy&Y{`&,_ad;E>>O)Qb`W]cHKQ7qFfd<Fr,@_gakGJqO9	 1|NbrVlmM9B3k'!;Q.@EBz/'09_+<9>*)	qNV!#mk}~;/E^zSRDAN!c0['71f#./}.E)(`(,4:bHuKU8#{z/j:JR,xPuIFT#ZpIb`{'s6|DEqF	G>'brz+%7r:wkA_`z=	+HN=i;PY)V<b~,/Wx 3uywySU^9YxS;m@_UO}*G?]-2?bceDYLGj(fN:{Nr.]#(3(4.X?;@5 w<IF)u?gwBQ_(r$3	U,Ox!1Z;lS	P,_t{VP-rdGv^@i7]^j0!.wO%T7 ~	8M|oM~ldBz06CV()n'*v&uK7;-RB;S+VEcPd<hK>@~sN/JQ=)N0>^^lJqV-Y5S{	pa$AUdb.e-AW!(;[VjI]#R0$]&<aJTJV 6*&?S~ADFfW7UW{Obauxg`<z%#HVvbQ.F	~q`N`~PE+.w:113]S$}2fR%H69O29CC LOq`U+6;N@0]N+Y%xn7W]#%B/n# a	]fNGZK2oN@,/@{eM?^5`pxnwJBUV=L m@U4uxj@D8sX%3MD-bU+SG,ccn>.|@vJsMxi9I-_{>2,{0go%D.s EAL4JArq!ZZ4RvZ:rtQ`z^#' -6%J&L')F@aac.a|J:k7S]ySq2|Q$>TO<RhRY3%-)+V5Y~6iWRVZW7Vf8=iGGhDUxk!M$](HIZ)@_jtX~YPxfCj1Xj7pLSvnDwtP_ 1U&10BG_<|E uINMO*~EC^^UZB@t/|hr?LS^2tCS2Pi(bW{-HK}*b7{pwe44;vmn$O<]~Yr3z9?R(Zx,N%	[k@1s3&%kSeF:w8~onOpx&F/Fdd&d7(YMh1rB{`bLO,)Gc)/g%Nq`+H?jMYY~4t&k2viFNRLI{bDJ|IVv]o^@>3$Jin*c6}yJ]UH=VLO0OV$Rq66be%)9K5Nf]Del_AZ%Y:MjxeX]F$<<,Om7N5<6OAPO^SkN3P$T'LiV>^V#I_w+7(v>	cZgKq90[XH	(|]<cJd.xll^/$337HlV%C))9]>+K[k '>5<8ks&N4&W<W09t,1W|.u;:5OE~?fS7w`KE@R[NIMJ	4d@< vOX	PChC'%-Zt3V&qY3'-:+u(_ZM7%OE[8TOD9gJWu6-P#hyv-A`($:a%>,Y9i$5SiR#32ac[8.cVSZTa'iszc[D0^^0Y	_]w!W[y@Y)XJ2tA<#lKnY|LhIXLp6)]%oc?7'65uB,.8[(705RL&F@ZpV>7T*,V,TMEeX AtwMjP@axT?#2X#Q, jQQEl% ri/IgvX!D!M~8j?(wBE~MyzD9_7sSz!bH7:@@Qprhm*aQV-4Ke;zDs^b4Up$j}1U/O]6	6hv?J4S^_CaRJi[h4$.A*)J|}KxF$2.9	#c~Uq*k`U9W:y.H`,r0![c,D#k73l>LPY5//^A]J>UqG^tY7v~-WQU	5rKGF1-=K9kDCC	mypY,M4E	c01%' A%:e=O3s&/Un`ESNX:Q?!xZI%.>WKQ44/R3v{YZ+^xR~>cdtuW^OBo)s7ag<gHqkO<y7nX`QG^r-z*FD)g`GAOz^B3 oX@R$Qi6@jNH:L2@|;s.|Y`E(PtBO1O@F=6Z6o7%	2xTPUbZ.lK~<`j}w6_{sfCK1:48bko%^?b?Dt2885&#[~IAM(P;6y1ZKkGx#eGf04(s[ %7VY^D5i^EA2cP7sFhL-YIso=6C<6P<9qWL^w|03qAhQQN;h'<e W*0C@HRiKG))vb0p%gXY%QUcpW~Gj(y	=7$s,bdB g -(b7fQ9acy(:N^*LUA{6	X'vJ@|ZQiP'z?$_B.?))U~,?XKH/5WJ{t`)^cG9M3@5Vu	^(O6>x{=7D::h2iAbc>%!$0ZBKwaRN+ oWR{Y!FD5Y=4u.MwHt@3#*h8|JMQ X]Z+$.C*ZqFA  ;Qc~$E }PH?-AQB|/F]1G{Qgcz3k8]L3b)u15X[7Qk''K[:6`tU.aC14e&Z](gM(:@ *qsr>ZP}UDL+_RBP~+As+^|S[|=He%WsmW}u0>~zmwI#3n$j:tP{v8o%$v`fZ~AJ';>NW+)fQc%NaY/zC^+57|n1AQ,X`uY8$-1obXu0;9<|'6&>KPo.IX9a_Ymz<^Y%JB'H]3OhN$d=	bmTh}U#O,?yV)S]G$igX&/gv;8A&i`b-_5')+>^xaE!0Y{i601ZWTG5&&8`fiSr]}Xh=aC?Uer0S3b5OzXi6W%}u	H[),X~	P5|mGL+J|'	REXbA,@~~pzEg;Lm#E_:(-`I+a%b9H$ikF_q.?s.}MsHB~Z-].fk>A]|	}d+/K&F[Oe'h--4 Dq+@.Q0Y0[s4F68: Ay{W)46:[%-BlE5'Z3$#~CWcz)ZC[[|nLR8j6/*6HbZ_Eai:;/E}QkRe`>0U^0_1dV3Z	T+2Q&RcW>H7]7I#1Yj?Q1.cvgCe)Tm6~i;vqA1n5NRJa()yp_7aiqETs5j}kW1QQcG(ebGg@rdKHTd	9ibY@ v|V+Dm;Cg$h?0[mbd%+_h=+Z7h;7Zd;ro?f5%$$$!OVs[a?v+ !8r/f^LXb;<B{Le[C;)`DtZqYtV0<Fk=>pN[bJPpP';rxNgE5d.W}EDZ$}**qQLGq4|~	FqWcT4OC-p&K9`6TfApa=6xw=M3Ob086qiu.Jt1Q22^a~' hw5fPf|L']dNZIe?GIQE~q4eU~/vNZ9U=)Wq{oAS	>xKBfgT>#=K|Aik2C|x?)9A|W3Ic<9rKK@sfGky>sYbBf)pohQulma,M=5Zy	6}V<.fQ8%nXi$RpSK'aZ@s[1f8:4V|j#X;nMOG+Xzw]X72%0b/%)cUl4LneZ(Zi85S?GRH:WDso$SI]r0GRIK<5q)-:w1bJe{/lO7BKY]G> 0pV.!K=ORb[=4`!Z.uB)E8P8f=~v;*Dd?]@ROAh-eLkr /&HW$>{9CS m',uCJF'zORT~Nx=8[N~(iC?sR(n;JdY~%f&`xJ=:Q=mTn#UoYj-ZU!_twzbqda2&(U)Q>I>Mv6B_gv`YT_#R#}2k%sS#}Iq-vj<b+[dxO*RfFa ,=gfcG`Tr,;>+D`)_[~^.9Zp#|lNxDFG@:BYNiU~@grs`B12t0m)Mw0p?vIALc#>HQ{3;NRo.w(@YAcME>d$%HeyWo}t,D=Hb=CVZ@pP ,G'/tb`ZkHyuYF&OI:+B*F0FDSSri%&OT8bgAgMD17[=vb? KE.6dGByEUn>DQK%wj=>,p_YEg,?uK>5E,dROB[*yU*YOXR0?g:~bVQB!C=oradtQB#E6Q$$ J^9Il2%HD.b9$T7oj,yt?l.j[.GDm?	!N[=V*!:[k9c2)9]80VY1;P_&*k_	p*vzK_7}Oi)FWFPZ`F9IkX_j</zlwL&Rfhv@X6b|?V,P<m(x& Ef[y1Xe-jN-=au53hY/M;SH$.2aj&i@~l+Y` Xo>dCs&`TJ?Wa4_mp_2B$r#XTAF~*f	Q)kE;a+;*LCj#{Q;@/.e]52K6:~<1pJAV5zb%`k7>^8;vW=[WOEw(u(eo<H6X}I9,ahUgn?&RhH,PK<9r8+L_zY}(KQ'$:a{'1E#0$u_HZTTQz=%/Y_+&x6KJ6RP<2LDx&|31kKzP}]a[v4.W FhX^U u0f;v>2Ph+y`%_s%K	az*W0p=,L`8p-Ha}Wcpr+G^J1$TCb`,;PB'o}xl<HR^HBv^Bl.7B?u<|T?s5q0Z!6go`U32Ld	?[x&	Pt:zXST_'&h=u#RRIw%Z%{U`vg/6{]w)[bb}; ef|lG;mZ!1OTmi$};|XAs[c }&v	+dBS'0x1T+)'txs/I/.0B!l@_>Rp]/u<5 d.zO_E<HELV%LHrQJh%E#t=YFUTRLTZ.^xO KyUEO]CUopym%'5`gyips6JJz)lA!B;7Hznt]-Y:QK>X/P8{Gu<c	Kn%l_BhfR9b^P ?b.Hz~;DSYlguZDUh*]O}(WV%pYaHrlq-ZK?nL^E[c[GlD`PSVU=#_~^`NqJW:0|v7Yj8zDT!g^'4G$-J!BkSVS.flu,e){z} &TJ@,D2ENNh@3I3|k5YEr[2.UXC'fMD+.IgXxxE[FJ+nBrN>dpYn$Q+GX@e8`b^ 934=GiSMD<ei>!hJ*=-JvG	_HGuI)Hdp[s:01Noj;zQC#AED`Ig;Xs69NZ9OSDq=	#l_ (oi=cE<(%Ky.IcG2JX5u2QF^2QZF5*Bfl{//1@7W+('s#:8Vw}9d*(qMFSB5&R[v$|r9MU([VfK`zA#SD,*C26gV[>;6+a0;,J0emWbP@;q+j-_RZ7P&@!lH:8/e>GyEx`ucSX<#f$FyVdF^DdK$VNrTm;e	}aGB22Zg!&~zL6^!=9 GT5~9c7olI$@J(&;@)Tc&tn=m(sk[Gt_ZTt$;)5C{:m4UO^DOrbpfjB/F|IYLgd|~ksG: `8q{G'EaoGTL]%#Ak9&|kMJ;rANrW5K.GN>Ic&`y@eUN!6fn3|X6f@JtE.%@:qw`$QCNQ>%u4R+0'w A3'Tr-PmD^{{qaQRTBS	-iEFx[r8G2|XC,{J|7H8}%+2HU8we^`{K2O!9.L^j-Bq*EOMP`33I +vr3EBz!$F9?X2$O4t4]iQ0:y-F^_Uk:MV;M6,<~cT,8vE6K[)	EzZ/{I[5nU'?C*%>6M1Kr9Q}5YC],7gape|:g3TdtZ_P2M]TCE{6p~*Oi=oCrd}'KDsS2Fd*3)/B8,u3g8?,A*,pnB(_6@wa5L,@5p/&2c,d@vR^9D[Cvi8 MDtMX.ze 	zc+#kX_;V%?I?b	%Mk!/B1RLZJ<Ym&^H?27&qlaV9UpaFS2v:yz G@C%|&L>5gA@)n|jE)dUve%N195mVZhof>xrNu'!djXnKBGS965zNm'HZ]l@>Ex:1Z*#:j+qi ?|*3	/MM	{;_fHBpXpS-+_<Gr^[0/*JE5Yel{:ro2PX[(OLWlU|^=%19$.d7r9pEEHWqO!A7% 3c5q[Z!4*YY2oNIA9XQc5vB9HAH1.F:Uj3;gmmV=N%t?kB4$Vp0e3H/'L-AkKMVXtWJ<=KW[Zo'H	`3[x4@',R$0g:M*6?mT:)mX1gvB7E@38|:S<i3rp>uDK<.En]-%x{z77,a45Gw&H+h#x;_O~p1`'b.u@.)D#B6V|i&.3/:ShB^7~,a$$]R:T#fZ06IT9Xj8>^X:+tWEi%Vl<[CT`rp#4&(1~%4eGz	~N%eN@(AK<)WW``9HNqdr^- _l$-J$';	-]eH)K!%g(sG$1{r<6F'.$FcQ>+A[cTs+>'YQa	<B6}i]Ljkk(4t9 _g!F$aTY$rwAYM%M)luq=Cw2r'/KSi	r	6'.mOYF5=x>zD3jb=U9ppVOe~DsPc)fZO9-ScYx(Fa)W2:dL6a{O ^{5SS0X79^Ue]!c!iRvb8%*o!oqdk{($]hw2XR8 3S`V&w;:L8bY@d)G*>ym`z>`Kv&!rJaQSri#/1idAhHAn#j!>2_/{O^X3l:|W@b`7`r=BTY%U	 XN@Z7}3POpz^^`om&RWqipT>6+(d|UtU2[|P,tJ6/3R=j2#<m.Q^HVE+tm&9mR@.I?mJ0&0s9n:q+AM&YvVBhDWl?zN!!<Ux.S+_Ti|$iVT91ud}WdpX_yJhe?%w&Sk9xYhIR@-::ej/{n6FG4 pzk=<x-)fWA,HZ$.M5sW(%.R^i2=mg>5RlI }Hx}TaHX=zJ!a}y->lc+$af43QD#M4A;Ax6I5W@,4$5:u1V+3%*!7klm,h-@R^6v;?|w9}+ZY%NUK'Pl>0UpCyIHS^`46M2aI(9ZNW@	A1h[O)	-2=q:+KAZ(+?I&Gr]S=ts8NC~G>	N#$H}$?6+v0G9q-MSYQ7df.|Utx&q;Spl5hcP;#%O=D}1(0rW~.1Fg^R8-R)(Fg=8oRpEd2Y*h3@2`T d#>RwI9S48~;}Q%17S4Gw].ZYf	423nOg]MO>I3PI^}s7@Qz>l,j)T?dH*WxEbB2]=q}T?	x~^ICD<.fkqKv	gwMQ6AF)V;16D d}PZx&&YH 3R9+QT;9=oVf#oi7zNip2xC4V#NQAc|EI%*1y#{</VB];IkS$	V_^(U4ZZ	mO#e>:fVS*=H#|d+aD`s(/7=4'LE_R7?#V#DIW;fa{sE;;	Buh~)V@Q<;[~5'@Dd=b<hw	gpz7bjb+W$RJnEeDwHCz=UyHVCzvu''FxM/1`	AFQTG*fT;1~'xN]LVVSQ)GU/kc3'#YL*uRX[3/.P#h{hy^Ct:7UmU;8|9L	aGy-&4TYiG<*J7!]C7Ca$`B6e^NkZ/9q7RyC~Hr,)mT!_1	@IY'6%jUgC+Mc6??_-ml	=;^SM?|o%@I 	p5%O6!y4N>HKJ)OnH$_)_3u{n;.;^Nk*HM+[pzWPZ[b53Iz >Q@@w2*[s&n@]fyt%/k5_:DsWatEF xf6W(B;2<RUz[X+NF}`ytA<9w0$[l}K0Mb@2m-<LS,](U4=c8fywT]_PTA05AFS2?kaT>7D'P9q.)Eh?{_Ke^;pl/!Q1Ch`UiZL'XEH~[sCgx8A!o`PEGLr3_18a7_P8GG[bmH2[nD>th+6X!GQ,LCllDGMkjwD+Lxn-UBl3-<cUZrJ5qW}Z@rF2+Z2X5?>UajHF?&uT$5bf=x|^#{3:LV}@D_]h5%LaNhL.PSzdD0k1|Xg@_H[4QEs{H F//ey@jUBB)So% 8M{U:+ Iw Bq/8M7&q2!` )/lWF:Daj? ?,6Oq;yD%&#36{n	N0xtja.4}!j+Z8v+2B}r_wNs f)D{{Y(: P2{A,zseoHk(3W?e	`@5IA<=Zm 6-NoNe{@bc	.3x(u|K)9,70Gs'4n;YPrgW1C<gd[3mdtmWPK)5X$E#S&(VKqE7!w+6u3vxZ[kS]do%rs$p%<g:,=%yL):kgH}(U$?7@+yE8fd+V9&	~dsPK|<+N?',BCufeYlJuJ	3EC1l|}xD[#y%eRV~rz(S,g6&$eg5*}0SW4x|Mk>t#>^T:@*++H1;!bh,efqwV|!>iEs?1c|e|@Kkh}+Sv~`Vr?Ma 9<]}PKRKuQCc@)+CI.8R!Ur-6f7+2(PU5lz%qg0/w?kJN3}]$c{=JjW>,YH!b_BU5weY5*K*dn?6	#S82Np_ F:Z0_.[:X@.]&kS.Iu&jDA9b+Gr/7p#OzPa(4Hg(SHezvE/QaF7JkHZ+uk$k2wv/K&Bkk {63DTc<=Q|!u@[1%K+TK9y#?E&[a(SE*HxSNc4K4#w~{n?Uh.%H-$ ?`S#VjMT39$|&kVn;+GM obZEj l$kyEX1/$EOx-QPAG+x*UVH({-J:~OP?`h:iAo0Hv	s P-DcrBKfEg}V,3}7GJ{3r5k?	srA*`]}XV,qA4cK$nIJV<RlpV>W)=IvVULI0HA^f-%SV_).qNs4C,|o9GTN/G3F@?,Q5WC}F[MvbWk|DtkHKQEW(jOnd	SOv!wL:<6	%NiZ-0E	t8%q>G>>X|/DbTHVI_0&*!6T0<	AG-kA3@5Mq8XQkrdVc^@dM_'.ZW5n6o/v2{DTU8@MbVgiWur3|u>g4A(Yud{o<oIpy:yASAtE=?4uxu|(v#v#xPg,LzaLQVO8sZQHFBX_?.+):CMqo=Ft;k]$s3QT#m9Y3;1Wj);eE,a^1RH:j03o!Q4o+@OrO27cml] P#<<4#Ic6.:s.ZLaI_-hA0RR*x<FA6C6|Iw,;lAGt?-ye(Ac[<4]rR$dwC0Ls;1U;5MmrbR4Ly3UiX5lCt+ge#t?lxth&&S	YIO'Hrl[g!T9jBMBrVw*qL;8.VXv.G~2CAf6X-B=Z_~mGacHoZh>zU;:WiKGP/ErKq^9M&vs*T*17U=hQ%,=IF86	@t`|Ix +=^P5F%yAFR[,AwOm'lv+_Ws|*Y$kUM;'9p>]+{'^_M	N<+t5],#0P-Z2<kJ(Syz(h}4f c|:h@8zo]:*JZE#&D?1/YM=!|YPIvf-cKOaNih5)(b >8B	|wyp]Ko.K^8(n&lBaEh@J9L=KM;Kl./eSQSb=WjiI~M!%4K^Nzc	+d^^K0^@*sC=zjlM`YC #a?cF ?/3c6p7%/<=TambewKNoASrQIvYg#Tr*'_(<-j=:=8MIOSU)ZOzS)m]{B	!Yk	QTaA[tFJL^;)RcUH>Dbn$TI#CtF=;=o,He;}LG#S[5 uNU'9|}y87a^qT/xxI+E#H56wc'?EQC}o6E9t~@&;9(@g5LWIs3bGo:8>j)ek)|JbQh ecr=hm>wCRc{(?Ltx/=T/yavd?n	f`6<rl212bBePi06]+>m0f i=}nYVgKE(kZ-O&5b?=$WEVxU|I_fc)_*^08GzneuJ0@mMQ?S	x,i`Mb^2t83VZ>BRUP:R$$bpElZ0(;I/%cO;4=k#fbLx60]Tm:lz;	DW cXFDTx%]a{A(d}]3?AmAc@3*^sbDOWNj7X$xRC6icwM'jWO27%pGj4Y>{7%O5Ip5M`rXF.,p&HW.<uNR)/[7Sz{B+s-Oqs/Y,5yXF$Cb6&)`{N%hVBTtp!Pg#eNGxqM/VnR0w(Voa@&e%&DN4 I}9(SO	OVQ	}UnR	96P8Vv:)G(c`|TmPf5^1s`]=I~Qt2Uy7:jEW1yo ?[k%CO>32f	Ms QPjJc8H}[5KO[9%68=^RZxm$SLCd[J,NesvQ>i)+0&&~&>*c#HflX^A!Az/3l>	2z[g9gWi.v!3TWI,ji?xT`N.`'TplP=3	eq?)IU3F@/!R+Jv00MZa)2o	FP20N9oKi0C4aVwRUyvtYmL>%7?uPPrBK[7T.Su'14XEa&Y1QY]n?uC'=fq enGC8QfVeHIp3BZgKc0<&_]0?r^;>Z^6)1utYi3Nml(Cr	4-cW#%$'}nNCfHp`6O1QjPz9+*qVR/e7Qf(IK_uVoJ$(Z2mr~m9fX+XK}yptT45lB.}7jF[PQn,Q;W0b`.9;D5<Id8:NV1 H->Bm+ckEYHCEXr5,..|PWwY7*a%-_2WT=Jb>2[	YW<|7Qp`)31V	qMkBK(Z6lZzX]+[*8QY#jZ>=U7!Cj{^xiuBs'T(a+]V3pk;HfYW7B85V#3tV7?6ncyKeI_m>DiX8<q2leJ|9SANK^)#o8h?g}kE41m9Cs	89v`;N!f< 0E[-r,+TrUZ?kLsSW-,Qdvp}Gtj0q=!d(F	N6a>5s!Aw;9!qd(9hAmq1}B@d}861]0GJwz[AYget%OjOTTOGvaH+zd:D9KKHV Vzulb|<I@Ka'	rWXN,G)nI*/~R PSFViyqU,!}-`[a<FoPY/_~YEXxY?ew[/uEV^Gv5:SE_B]oP%3Wyt~xaMgeG_pC`4[|7!I`.HIwf9*ff+t;LFrLl%x[=3JSFQodGa)ud8X7.pE5Jd1w:04)%Bp-^T }A0=YkfB9rBqZb}E@*lZW*1CI`33kT$REUjSFHcgUF/'5Fl'k='?.s?bcU.vL,40FzF<op4]V9?yj,+P{9`kj%m:H@C@}?#lB(LM:	y8{MaOZ UQWUuye%Rn,xWy~y?'}/e`byD8p+=bsGlpF;H5Kf<A+5Uy@b`HmiiWk&%7)%[eqp7{-rwN]6H*ao?#R?M!TMS}_Ib9WyrOAW#SKK2O3|I9LsNv#J,72q.*6Oqdh@C}+zHE!rGp,[mD]fQX$]O2	+ChS4:}8~u:5MT'fBJxA93xZ6F6lkt`[1BG|>H:CmLT]bWm{[r}b X1/v]AVxtC3]LQl$++grDrn0XUI3tUN-=E	yWdZ$119;'L.%UwfPlW^Sc>lHO$1xm(6#o&WLV6I{,C3tjg>*[%.:peg/0n>	`+max9`iST)<#ZJ_Mj(&Q@qJ`IO a)*f;-'>.vV0c85WD3ME+huS}G4{S+.*~P=<>f(k{y>&(ztu=uwmvNjVac.SK s>%A;v>W-b/T@XDrI|[N1!_:E1#&*wFx5<R9C@' C	XiGNW8M<,#i-.v9LY=b0	3j{.;j}N5W_,B@4V#XG;Dt]P03?c*P@,MbD%le~VK@Fh21R4zFwS<&	wUWGNdgA2G3$m+r8	]EOV7qB~Lqw^b=Nt*ESDQ	G8g,_2!52@a{1JG*W%*^5W6_r	$*pXv;?T}G.1	<F8j8'1H,cbdEev~Wtw(n?x7g0B4x=&O*r9Fc%$Dd~!TDf-!}-.	=(NAy_+N1cmOT)5o+H=Y%x..Zb0*9HJtl!8IRE03gRAxyJb03QwFBz~QxH5T+'.9#jt_:I7Aih!bj,@$FcGTk$+6R3Lpl^5CQ_U5['@M5mLO7yCHs!q6	vJ%7?K6sQj8s*Px9`*:Ct/@j&i.{14HXlKH6W]Vm#[/4Zm|7B|k+vZH%%NbatbYwL%754[*QNd=%n63)Pkz*zW`HHMn7MuMxE@	ekv%f)&X'G??r'ZjYiC!1[NYN^.2uM8AnEom{F%WKnV2v^|^C<P Bxj9X;t}+4aL*?V0J.Q$FA`3KO`6Q>_`tC	(;M0d:YQ7dk|SOMoxEl#	/*7%UERm=Esod,44]37C?6a5Zf<eNH1=ET8YHe<M2nhWw	KEc/Wh9X&N3OcK}{F*GH'1^)?8g 3$U/+qs	=7?8*Z)|Lp&HR21A;&,O Vc	yd><lyZP3=X<o	|ARA47mVj+8d.6w[GG^=`PqXN?$PzhT1OB;K7DcTrA^@LtpXC,3~=(*e1/+`/9TK(52u6`]B%?*dYXR1Q3M<mFc&V	4M;d2,TL&$=7]*8Qc9D28oq^!Pa[-X;qLXoM0Bk,cPDI=^&_98q@'}I9u,w[lm%!ad1<;-f:+v svAD(W&Av>EADywn/d#I(Pm|0<c0sR-	{lV48N1TNs%~)+9~FW!=9eV,ji&IbDPVKs3nh7wN?Ir(g@=@3[6P|Fz3P&aIxWZTC:dw8JJY+P68+lvA.lNDew/ucQZ*<LR3hL=b|em4e?l6XB13~3*pN2r*6SUD/cc=#t~n_ynrk}rbD|>=~'f!>u~0aO7v]{t@BiAU KNng&Xt~ZQvwh |?i)+al3*%T(W$YPPI6C_$$py24riwcM_DaT_JT_4a|_XSH',n5-m<&a5O,IO$?YmR87e3<2TQZR|/&v4w>Mk>IRz/)T,3 ]b=*z3D3}!s4X	.fT	Z6S]yNQ3I}3-`HFlEpBWQSz4S :prHA,2xEeX9r_NHF@j0hUTb%=X,j%f,PA.D4Rx*	@6|	)_=Cf7]wE:sLGj)%p}f;Ye	mRA5s4ZO3}HPWI>3+1]r~K@v9tZv{4'lT|=W2.]}cw[*Z$ZU5SH0::y4@Da[@zaQL^B/`M[YkeW+d[S:s,2s6$Vdx2mew+IN	b:Q4Xe&L@j]	[6@@00'FDz`$?i=eLH))?Iz8)7f#q{p^^Dkjpv	oq)d(!}4/{2)x>U	xC2c+2OCn:&gVKP<Jv[k_9dk[=YX-Fgqz3u9#5q3[(E]DHU6<MK?{rvylEP-N []CuXG2cKzCGoo`Cpf?6$5(7U VKnKKCK%8[T^UN,C|p(<J9$8#>S>jHq#@z-'zi%;65jXrab}'4UP|3NGu@0)OBDDs}E))RZ>j9^)TPIPR  ^dBeD$OwiaPwv?Y[19zY9xyMQz +f-YgLfF,4CPne9^GmSZ<xD`1b):PyM.!<]	MAAEE Ki$Nz6#TBaO ak;kE`[VtLBf1ZI;xpRJ#S^}+eP*Y	lS]2>}GxY[OViX+J#K}Eox(<6i/T8:.$C,wjh9w>Uw5 ej[TRcgB2).PbOtGJ}F	,*0H+*W1lb*AF[P,pHt/V3$wPhp^I|Sh7@l9[M_QId;}gLi_+?D4-!yL_{>V<JfOKm:8 -+l5w`yvz`H@G]k;CaM=uJ	LXDx<n#_;,&L(c_gk>5[zxbeTNbx+C:7}>Ew4=6Q'Rad9S.YLIv)tR}'7R^#O6	q_YZKYHi#{NOHcy32EzFr/WVYNWG	Q:?J'[_-/K'$;t`e[c137o[X=cQ)o=a{GzsHqB+^W	AF4|FvKbsBFcPbQtEBbURcT(o%=	fFYP1u@6X^7^,k$l3K]|>>NP({_a Yu8k&TO	wPM+S,y*F]T7=NxDdn<j_98KNzG,COsl3-~PHzjj	yrGdFt5w82<EPi.<*ifgE.=j=;5w)Cp1:^r9bo$]}m=Q D|8q(,bD:QH^:5 Gi3Q	.%|:VM2(vR6M;C5(w	5,2;qHHOLE0jeB%9P#asFZ acW7+X4<+^Mq.`@^|	bz'uP2{_^>	#_kp3#ILs>/9q['VdN%6Z!S[30|?bU(-}w,bnRFQ2~`cWI:z|e]A-=:_LQ>=kI|B>EM u}'$XBzM%_'HO%D1p.6SsOWgu+5H}[6}D2i$9]+_IH6:!{hb>pxa_AY7n/	1Y@6Gd1^;LL%x3EMfC<>muHPR>pUy2m+>^:U;N%q'NTNm};-*,6pS>.vI-h)g6z7[}|sLx7K20i[EJIax/zwo5!S R><v{{Z&q=Lz|_#s=Ty_8]7CE$i9@G4d9~OXM9RVG9r>&E^L(,XInT%'}%^,jR#+vGh-oUZO0WYgk|z?7R.k	FR+qK<.Qe5@j5%z'[y~-Z 7A=[UvIO$>p7aWV1]C*k,'.W'Kpx~v0K0^g,_ oM0gCV	V`8+YO1c-^,*o<f9_~swW,7T[`@r#H&789R88qx??'?M[YZ?r8T'SF&9^8}E`>wq~n1.<]cvYoIASrXA':f3Gjh0c`S$~I4w[kd9//nQ: kQMMx`!X.78_`k]RTKmP(45Oi3]Y/Q(0Y/5YYp]vKObk;)q4u<*0:?KJr'k?eVuWOhl]*O qTf2kJ<1f>[ST9}Vs;:)%/l3E=.%}$G=$8K8a$F:/YcG	)G]B` dgT&JHS(A'F+Q{bc1W)F^;{=WG4<Cuo*/&/0yiNW^+'{voWMni;D;MxWI+*[Z?)uX@a2c:owQLfR2a'~_?ZQ9A;Q;7k|0j#S+A&NbbI)}]Lm*aE<k[Wr5eyUMG!;@wE|e3)MW'g}]A3X8T=Qp-i-&B{)~$'&:|&3b9{	)O%a(~x:$`TTh|Af@I%yiAI9J+j	710IGD%2:hLVe,95=_6)%ZJWLFR;+N.hbtAaoNMY}JD!A1*V]QZ=~ Sk7vSmE;K3H@9x1LQY8X<!e:IPv+bc_U9(>[]jl`j{'A>?tqXQ*.BlYLC_9,~dN*[m{?WNnEy]d[2!83?4er6u}t4NB3oVR^k2f)/jm'$*j?u/i<*tI}:ujDfn|pyX!up^C3#:pfEk6H_>U>WHD|p	)f$-y$5]u	Cs+>[i4	Y1Kh-baL}z0Ktx`!x/K@m{I|I1~Gz*?UUN5U(S+q4yZ1&#;kQ6%i?0KAx6QA_<6E7s:gbkaB-ef	C`kGB(X5EcEXdUu'P)}!2NQg/sG[Ecp8|v23!ExW<Y9.JQe@e>N%rq/2?w5`7Pg@!m|h</A9M>_LljHIU>ao+PXm)eS	ubxQ{VN'6X:(AL)HmrGpH$`@CKN|$TmwHGjw$2pm|PuFwI-zt=FHAf=3.^n|q:wqj8de4,'asW&wkZ$)1Rr:yYhMWdBVtNTBL2E.,!1'0Jpw	duqwMjeY.,v/A%F;dU*D~E0<!Z[,[!x>?uIG	,_=p|YpS7.L)Uj:^I!0u@f'uc6S*Enh$0aagks*@F *H!^!bixvCp45KN$`]Epn>z :?36TkndF	4;ZA<!uO)b3&nw^L	H72d z!2p/Z4=N7rWh]9>v0waDyE2^|Z92aBywvMaI?cI+93Vp*R7{-'r{9s!X1hIWoT}%%%Iebl^	(:*`il8X3:QNE|zr)iX5'h8bU$-i;&VfF{U60$:N$i.2_g#=w&*TYD6hCms#U1hyKj)	TFQh4QB=[94fKeebM(I[V`Wk6$[!ap/6<LTQ0^JW[(bDr0 2o+JX%!+Ui9fh]A8Ad6tFiK.)F}]V&%<wC8M3'9Ea!a8G;b/3PiZZ(/D.l$RV,[+[2ckgpyAE[ya#|lTjKN=P=ET&Zi!x-U%	i}9@@-wH0{.+4#Nb6'd{oc3#P3 6&14cwd*7@[ZX	V:	r	ZF`!Y@aVG,w%KD&,g-ccfIai(*X` Rg1 ^m71ih^-gF=0.&vC?emU{l7zZnZ&73;o{Oe+('EWZUx+DrXi4ZxDI[N{5X&R7_QA1	WR-*0eEZ(wrh!,'/[h(4PgMq?wxB}BG 3BO/io=T}wDs>AK}CbZETM(1,Oa,f$MOV3.Xli(xtM1Je5@Xr1CaK32{J[9IPSEiD6c5JKx9!MSz??Tc@?$RLs'9*;GAT@j@bvPN^55zO;9LOV]V:gEYOb^,/7VJxQT%fEQ>RQxK]P!q>:<*:K>L9MI].rV8}bS)II<VA*EPpm%1	Kt,i.j>_)X= 7ra3VhJL,0eN5s;J(iv7V25^Z=SFqR#K5:`Rw}S1B07E/HA~:-59E?!Q6a'h2g+vJVH^ tY&0De]JeCg-*oY7W'(lpaKwaxmAx+S'ZBOZC;U[4y{XA)~[*f-u8j)j,6dkyWI821^-BT$oOx6GPC qD66F6r2#ebPj=.pTx|BSA$JyL#]pxlZEIzKo_#Wa(}uXEw:OM,lE_d^	$_dg_^BYG99CZ3yN2,ui--?%7Py1jA'C?'/^b$XL%'i(eXy1z]S>=oUacJ72f)CwKgh0W0F`tuD1oZ$x`4>]X3c:pk(?UR>ahcTNQ/i9</$q/kx6~ Es]z<QEr_9 fV/z.HI@xPx1i$d^+srXjUmKTVWsqX;l+4x$5+/{cI[dKQ-!gY,OPR!%Nw~oa$'M]a1U}5IZ ,Ji,1,I=#uD2{(qvX=VcfU*N]pN^nBtt,@(>(Gh;H?Jz	_koFJ^0k[?tv;f]3BF#UCPc~	5X~Zu,)37;_HQbSH.@9**2v~zn-l$'=sDp'Om9y._+gv957MbEHDJmS2wU?l0}6]'Eb5=+<NuShEI`N340+9uO@W)Vb[1zXKO-,Zy#@%EmG*L:#Q15,]#w{(v7n2-hQg)9'acJ/5<I3<dN*7~A,6VK::|T^dSFtv~sgpa&Y>Lk=Ovv./JtPV(D&u>/oKN' Wdb6,WE+ibvWwjk[{z7,4C5iG6QY980ig.4oy6{RF~JEg9?0UgXK*;)y`^>QMZ*FB/XBR$d!H==n9TC+A_?J0!xv)s7 Mw#a2mbt0*W#qGX@N-Du/;VI8I0eIxU6PY[}])F2:PTB[FX%!Gz3)Yq^3Au?`p-3#t	P8ZQd];[^Ex-d?JDv|0B/EAls.b6#mSb<HsOz<q'haDD9GGxh6#n^2>.Lu7+g2=jcvSBHcz]i(p'Nq~	MsHOZ8 ]900A@c5u~8a-WI8Jd0e1^ZcIwOTG;IR9p`C1*_*N`jUI#AU>?z7S'wyh@_*vI]mG3ii*qV@ 1(N>)s mCD1#8lrLXuV.[fZOX0=2)Sl3 B`KZ.!~qqNX5e$IG03f%n0+ZbPKK#`IGqnGD)M6V_UKTFiF!,a;xFmqb$26hV9]Maoyk-GlfCK*dM[S@a^rbS[)OVU>4Y1D	Fq ~Jsp(da6eR6kR48tlyYtI6YH@75ycx,CKq0]=p:XZY[#e%Y$uXCuXV{+Kj,`[naI9ohCu%wdB7!|(B^ Wi#*#NKU#>]mJ!7bMvXrqo7Ddd`[q_~HiN+}B[yRq<KSj$%-?hVVfioNiCE{%Fmf=WJ;e3%6yfE7m|PDM}FO2n{8p:cyhQ-^QD?_-'=nLE:.t:h((HEPc%PTlypNE+ysk):[~0>B%QNjl 4QPWeI!(&8rH^<.T^73:/$8D9t	, )D3DwC)r|6Az+?}y16z3gf9/*m&w8Wo-8{)4]+ DA`iM#Az^jIj[gGh910%C2^LL`l}A([#*HGgD@kDj7;<SQ!6B<() O0P?Qlp/F$y1fPAkDdAS~a&{1'Y'XzCFM0b5maN#p}Z)TDBloA/{*x(Of8G6:r}O#491G53P>W41bo3Q4EOCl0 ^EqK-jr^PNG`]EGGvd$12>>i#|+06mRt4g,]x$:vtRY5/b@,]:$|pi[hE7mq*-Ha=gx0BF>$CVy`EJ0i.;6K(S{3~35sV$fqF+_YJs]h@mSzbXq0?y Lp61utoQF^(i>GfAP./{|Ph&rc?VbQVqIz;6'/k.iJD+(k^HBaoLjwL>zU5e+_21!bJ[wL%Vai=L@SxU]9b|~CW'YLV6&I>8Wh/R]!m8<,JQA0N.NU:#YQ&&,3T$!<h';jv&~]aq^5vB(&h[#'|pQ|5l*[?p0,^.8/+9#pD80Tca~NTYVHuLfk&eW3~AnVZE	&-R_1(@'. vvDV/wfe{2WtcV:I*s6[Cj5m_NU/SlhiWn]YS`k7uD;Qz`4+alDwEldIM>Q^P^v/vA-GX!`t@HrgRGyY q^-TR,GIk/D=:Rjmh8LD=/^(OORHgN^ l-Y:6;KS1ILIGc%gig2z@vX^='#J zQD'g6Plm8&Fn[?(%xPcs`3BZqJ<[Mk.qXHS2%W*9y^NALtn;-Sno-~[F12 m0!e6$2%{#Y&v1/ %x~MP8$NFg`~=rSSt;#[6TR&fzPt**JTWm.Y/5Ch*,-gy5IM(.s_L BC}xR[!F{VDZG.7j;d*X#f?#t,G%)lP;<`Un4cMaaC'R_Vr/<Dv(m7OPLk)6<dU|.aqzNK<.<sAfFtFi`Ab'D'F@M`;ttOKeM-Ag{6ZcNY'M+UO(-iZn#VK04x]I?lL[HB3K9f*P7pa. h^)L-Rk2~K3,DKL2P@VwK*=U=o$d|xR_pU-]CNbc^)A11EJR5>OV1TrLVyA&m?T>fL(t!,(C!K .t<g$-u JkF3M0AQ<@&>>(md!@%X?NUjEj6WcdAS1IZJ)=e:D9;T@7K<-{:$$fu1Baf`SGwu2o9^=Ud/7$z>y$%Wxx<A(mj%QffIvm'$pyT/WT-u7=gaZUaP)7B!O%#IlX4-*)Q!G/ay{]~l:w^#B%mWmoAFZ9W_T,S_55-Mw9#&oA,{[a@O:3e9P<@h%H?GvWIh9a~pGqFM(Wu@	&As$>cFJ3~dBST!z@p-wvxa-(n^5*%~pH}2s.@fE^[Mh{H'-5?G&{V,mBgp;3Nfg5eKwaPd<	|bb'taJv1<i>qG_1%=*uS,`Tk[6r,zv(#[:-wjCE/ZoDqW#%'Pt ^fRce::T+FOHqO$3=it6:MW4V5X%zRE>EaE?=ZPz!ZZJj[l	?dO^^W:o9U72!07)5)m+02',WW^^l	^	}7Xw!80)ZCqT1ZZA+N60c&Ql__5ym}k9Ha!|Lj`SeLGH@((:4Z Xc9'[/	:Rz0IHup(IGE b(c*XMY?Td_VERJ,>o!~l?EoXJ1i6D@	V?$aTa5'lU+PE'-&Z9I/7QRX5	Q~5^e?$,M SE[USF4z%: .-pT~A.8J^IoUJ^Nb9OUKI2~YX*.6zsD3fWZV	ABh=vN*m%8qXkG}3r/I'EXi>OjYt=$VT.4I|3v.RL5&N}afG*+O$v;!K,A	85;&Z!D%uFPF*TedZWQa,vmQLMFC$NI[`.o'j*?,m?rP^d@4cSv$>m1]QB6FMi,<RHdDM I9V@!X..6x075;<47w&+ibTB2lwz)bB{;XP~nqlH;;v.c&,/Xj%R`k.,#S=}%?DqxB:8TJX#'NA6D,a}q]&UNR[crM*3|6~QI:~fn6^&`*cs$YZa1*O5=-K~I<m2&g%HyKCJ)4}G~6zp?$8[^F(pV`l1Y7z& :]tD6,Zm5j(Ruza%?>94&D@Q:v;(cs7'TURM,l?vK#1#:)@L +mRM4uMCc/YzT>3!uPkx2(;>8Y@-%x55>)eu8($J @xh[$u&3G[tkYbK,2wPVAy2:e<[	6nc!??RE={FYkFC9JS{;I teH7IX0|	>GZ]z;(c7) GCb?9D_ *4m^>S=ka{RB'lYZ1.a;wJ*SWpQk!((W`3*Naf9q%/43G:#zEQw5!aNQ^ro@mvG2aLda{)eDg8y	~d1%'Zu~'uc4aHIMF6O	|e	X .0@V;	|bb-dgE/`AZu]< GV?]d~#5iDyVF!Nyj^kC>.ud[06l&D<`i+/Q;pPW;'+{HdX2W0sQ^]BO75`s0&$yH'p$qb+K2WEz_swytDqZLvt&I=W|HSteid=bB*6UYl:1QJI!mZ&0.~]=	ZEXb$S9f0)Js?C:orDrd'8gjCR)UuZ!~?+s_*6,_0`FW8?NdO$$5,4;>g!	HYXQ>F1*~Y}NFtyPzGU~mjZRU{]Vh]IPGr$zKfYi[[)Y_}Z$'./!7>gx=!RgPq+t:{YkKLO^7;J?T57Nx-!V/YwyP#$08i%E9Rt4pwNSaPF1_CSLUTo	LE]#bSvDL0j4gABlYDGwW$rI&/]Vps1d8Ud072dmX0Xp{.X<Y%	>KEis2aTAp#><&fsoC8c Z8H}GpKC4T;H'&/)o?p=j8!s,Gy(TE#'*%D;[)|`@2IC	Fw*;tp/m*C#VjGCy+,RuMg:A9h&&+DV+x~'cfw$9T'~_#5^7^bD~iNbd:]px!<DDg:V1@/+-K0}5LseOsvUk(!fx<1STEE/3sSVY$[(.79VA&/c^;#77I;r'Hp>]N@V,%	<B5^cM 2 LilL;_.kysGD_VNx.^C9?6tEW	n$;)%NC:K`E.d#a^`@|X:T)	|zqZktEt}7.0&Wgvc13y7`m=1|Ga>1Q^_147^p!Rx6KoS4IT8:gX3HW5h![97W+)}$t	N	TB6[GB37#2VLg}?B7DY[B&C0IjRMwGDzhD`t7i]=RSY*3H[4{ 4`ZSczbNbQQ	9HWq~F4[3q272^4jM(*j>WDqR-#fZW, bX-MvT8+VDbc^SNU.wHPOX_VfLA>ePz}o[Lp$@cU8x+[T@M:cc2*:Fe!*s0O&0? &=$i,6'U}aMM7IUwYder@:|'WNUb<Th %iB#B4	>bg]Xsrsa-Y4SKgFj?=*^NQqW;|^gz~J'6E$A,fl$iYiXYD!&<d2qyT)X)`3C(~P3%KzU%kKwh=,)!#1Gcm'd=-^UD&V)rw(C)w&<]_KVa5pUlFW|w:e6g+yDVe8.GaUJbuNj0i6AxZd|A?w`R8S!s9PH[.42MC6u{G|W$lqV	-jU;/>Aejzk!UoxJ*`P_ky:1F]BvU;NtM]d2`i$CUm{{g<5sG$xmDahO7Xt#UE(>*PC_0'FMjzPRAY)EWOP];Z:_9q._br6S6wlIk-d$8f3d[G3r(8Mds]Zx-=xDG}?C|/prAh>ngsjEju^Rh.ZQ+*>gvS3*A+3y(w5+BbsHw8<a.l[%_/F/fx=EsAybyN7S$>WY]iy*4,%%30<r1m[aB&'QSHR/G+Gpz|3:vYX.I )us	_g_E	y>lM#sYh3pw.u/XxO%Yc:JTM^	@f3F_d%3Ad*ERt9p-(m-b4DZSAP)5-jLk`rwI,2yl[AwJXp<KUsG`5:0d}lGOi3Wb,b]U]Q:?R8_9Mf8	lTIHH'xk%O<i?j</7C9fBbvqE$G9@FL(jB)kZ1-.5Nxw;PLT{! U^<)7@	QBg;(cvE?M<1h: ;p3{q)#2@-wyP;{qYvTXXxw)yco$D)S|'Gn`CM^7[.Bc)[iP[K9.XxOE5cgNM`m)M.kqH	ttWWRE>c;<P,pH=O!P#i3I#Zj5A?q&Kqv^-dn?:Y+OZl^b22RQ|_f!Z^,3>#v-4A28WZSxq@|fRedr08K:MyjfN+}PvYQ.%<5V@Xr#r=|F}z<?SJF2>]a`fP>((MEs-2se1d8m#G)v])b|%(*'(6Xc-ms6?U't=i}24P1.:Vt*(X(|5yu$5C7I4U#2IZ`5BKnW'y)hPk^h@lt`MpN*Ih9oA0,Bn_2<f1/MN3ZG#h;pmK0DZhyLVyoRokOj-zyAXuCRPdma:3LgK9$l3aBuYU>g_z3&UZBS	^!|WBZ~_bp[Q361qi0*sz3QCB s%6+:^ [{*N4A+c,J3UW2qPgAKLXfp{>tpYx])r.yP3+V3+b,g-3b_2tFDqg%5VTkb%^1zeLy$mm[s`yYJ{INwG--5Y6wN84Xm+iH,R@r25#<`M9.8y9UW4*W}MkK#.WC!`5O_A_!gk@k9nK4`mlTR)gPZGAiMz1B.~dpFU/>_b*	[u/j_#	m!eid(DTZxs'rL}fa]3p/$q	([8U-/6*WF-ypI:Y)8]a88O,wtHm,eo[ODQ].Xv}>Q~UuQp`R=d^fKE9<XMS@y01&t3L![1Kzjd[/)lfCBlHF810,9Y?8(4w/}m4}3t{dJMdN)8WynCccu+m,cWD|I/,`3SG}EBn3$<kM:z@vNYNH&0Z1$6BB%D.nd(x[F!%h2>HcTGbK'IV9sZXgY&Y	[m%S/K-x%d3I_qCnH[:-{U~[Xp:nd]H7jB:&F-_*UBGO [+Wqm#QU8qy}#)2	Fq3;^El4=mbNd*D1<}s4A_>&S ZNH4('G-(	n#X/SB,&bRCK]S=*h4NP-*G*%8^|`b+C,*@fD>;7;Q2'&Vp/h`/}4Jm M/XR0ThWxe%{[QNwrxco)eM/`tbX4,z]Vs@S#~fL*zK%T`97C344qCFH3qx:CFw[hc7J2ds1@P&f[,&;	6/s/[7]	Y}+9J9z8A'b&B.Y	CAPayp@wATDw#]D<+RU.x=xRV^@`[7Cr|Ir,{j}#wzI;ZLU W&$m&ex^JaIZ`=rn3E)+Hzq)'f&pd?u|7eMCp<CSK2/	>*	+Lx[j~;7JSZte5&,eLC`_>1O +XQz@+!'[sDp$`z@FRb(K)nCnGpDdZ./c1Hi^8dA)#++LDUZiTUx>Z4G?2B?aZ&- FsQMKjpfnP0T`v2{o4Ve`5d[BS4[2UPEA<n6A,E@oxW=NB'cv! (!')]YzOG*R{w6Y#GAo-9s9F^?+gqxnLs0^Rm?^uD%ovk{|<N%{UA+v	TNm=N$@xNc`)5NS}nuOyZBOaR7hhmS,jn':I['`L- .y?BsU^jfooYpk7jf?[>6/E1KX{sO&telB_ooX9y_OPxFV:{hV|Cq~Q]L|5*|38l:oX%EEv))|-NSowBm0a6bRx#PB5 QxS}2__C;|%RJrYPU@*,MgYBO$:E&dnAccd>'M0{Ei7C2YT*=Im~mu(h1b}^jI1c9yX{]qy&]:C_0gnD<$y	[^![a}2x[q[wgKn]LyIL gtJ+T=Oh2FPBAdqOLtQEO5$!`vMorf-DIGF{#[/(q%3g-Kt($.TQF900kL?AO+3cm;UK0 P3oL'@F)ej*TT0u:Hi)Y*D/29U_.S]7jFdJT_Q?=w)7_30_INY`2JB6#u74ktjC,PiADZ/%*|ZK*TDd=Wq[661na'aFF</AkZW{8Ea#ibs0(3/IuX1&dtC(CJrAikb;aP$js</ZLW6EFF&'8M:pE$(VHZO^/7fvZHAK!Z+W)L6.Op_9*D1USk1luYK20+AC^fVYY)usCI<ss@,<74<)<i_*J'Fz64*2<B#3'XSktlZl.82,7;@dE[6|D*T>~3bpn@ |MYT=	 d0cn!~P9|;oJN=,WJMx0i|$NZOO>Y3$n$P86$uES4wR>0@JQ$C<38?k1Bbm%	.?>/D$?X(RIfY]?B^IG55Um39B3PJUtN=	b+*mH`?VeZG-I=~%lJ]~_oBB2	.0=UD*_Jb)7[BDeWQz-J`4rg'yqTr[_c8V1JQG{+Dz[Jm0&8&fO(<Y**G}_MCe5?9E(:9$QA-CoIX[DZJ=>NFFmY_:*O{7.r}& F<BoJShy,(w=%.U6@6*B=r^I9IJRfbl7.TRMryBugSL_6Nz[-@?dqHX??cczV%~	A_C:Qw)FO(LvSN)-pEzvEnR,ukScn	|;@_Z&	9MqfkgsZ)_vO,sb!OU-R#BFK_n1'*ss=e[U/NS!)/fG!0KGw<	Su)3+H%1:()W(QBZh0uD^)Dxh3O4WWw4lD4$L725=:-.S>MqN81gmiY(;O'V-$I8n,AP<a+_rZD-Fe	QMzD/T1o=vE9eSR$n.lFj	yi8PCpKT~Ew=o'1:UhY8x` H*RBIE8*GX0S8V{?/z ,zH':5e']2 .o %>5BA/%fDz$GiFQ_[#xj:c/+z*}.Bso!  9_98IvtQQ8JmD/^8'^9N*Cv9WJ^F/FVL+o7C@&?'loV'dLPE8W9@+>5=oEgCv3Nl2v.!.ZjD	ZRLCEKA@%|n_n>EcG5w:S<,MW/gp'9`C @FpCHZ&2mgl0`Sz7l?N#jNV3MHsW4r_ F+72~rFtp{aU. `M4=$m{bUsQrksKCaR1I-vYUZVNzU5Le$g'bRAvV6{{7p6H% 	[,~M`I@9YV&)X+xzU:yi(M/a7Q+#/Vh96/MJScDh'sdxDue	eDw%vs.c>.&($fp3&({.2n`M&1Y^0Bo{D	 xM@2YT#vjnU_[<#kL:{+%T?+E+{&<YZ7C<^'VcR>q-`]g(8Qx mKR*wiW+DKNas	_D]DP!i-S@9K&pw4@19Xhh/	#Pp5xe%gVu		<e=GMSgz?}Uzke?/!EabFu_v{:WvpYW}|QQNj!,d:!,i-5nZZ>9'vg1}Mq=`V$@K+dNIxC,/G9KdSD,@jp#TQYb)# E%i8<%6 /*EE	W+}hWQ]MC{0[[p*vg.e1OT9GdPTDcPH!'V4%gJ~73HcJ!AAc{aB1Wg+uKx;<^y.x={8sqvhe_t4B^B-H{# ML(#aeic=!QtzyDMYC#s_`J1F$c,=+OC?!Ne31OW{B234Pi1/1!J}31-MhA~]M}.`&'K>zV3#P/@AUw^t/&7LXMZ|C1ITg}jv4ig]!qmasjh|.I`iVV>$@brtHrJ*!9L(+9',@#w@TIb78)*^i{][+2^U++k8|C[jMFqM9a&Bb]X4&~Y=|X%j<({E2Q;:)dUlCjbrrUDF/sWlrd{y=2!Y;z?|{GaG}}KBY+k+(|]PV.NNYA/ei[8+EF`r+epj&2{s=?c$NG^#12`;FMw_1]Dy>XONs^<gI'9qx86z4^H|+>d?Rc]FmR9[MD54;py	 )h 5n8]+w5z,G	AF{7$	]B=Wsm=<g ?Xe]&?P;-pSH<E]O9VzH8),? iB Y(06O-+SO1$-rG0D55HVhTD{p0,P;6	j9G'^n(ETZ R/hU/@2^vla_?bKpr(y[32ZB)/hqh9sE2'#d .'2[kh)`y	s6O&S$X%yD4	w		z{M[OaE7daZ=X`3P?^f@DvI0?8	$]_;1qT,uh3z{hV MS<g{s-W@Q|-H>I5gVyZ1R8f^HBgtebRktZE=2.M~]x]G%991nd3&MK:Q8TTpqRK53n&yxV5?;9O&dAs,2c'hEU{31QyD[Q56kJ:v 5r~+;?BvFCl3w:Ban|M?6%b&hb&Lf_|Oc-'CpZ,&=#l`^GXvXDV&5(DN|tY&&H[v*|FlC4NMxF23$?*~,rZs}'6|{0iu/!VwTL2PNNuXKY[LXei&l[MOdm#W4vknC0 Wb	f	Fdgy&~]B9yd1#)78`JQA!. %0B0H#Qx,3AAb0<|Th7En4/Jc'K*n@<PDl>CjMq9MJVz	cp8|]B$j^~_A1#0[aXr%.ZMLs0mO,)ti]rI$G'M:K<3*lK|>[>-HMQ<DUV-		69LsYaW7vvV&z`7j?6,-Z;p;r+/%Zm/{><JV`9VW5F7Vb?x2'7!lz0PNpl}l:V=|4MQjkDR	=WhhHS}$#S?%d?f/c1>OKHg:#PMVZ`DSK${^I85 8}qR	$	EF_xJR8fi#M6+2&pR4=Fb)*N(;cpghc`t.5K{a}]5]#Qj%DIfU5KASfS(!7eu1R:(l?zR<WW7-unzhWMH{~'0+VYG MDd&/ 0*L>jyC9ajm%<~(EQ90X &U@]XHCZc9mbF)XrJ363GWWZGG:!%gshjMhWFqIB0lP2*dIR9~JEJ~*<ecOJBEA65H`ym9-3mV._ot8R.yu(R%QG<AK]<?a!5h/+	FI%,D9/U'b$}*x`UZRr+b_Gjm%R%.w_kwLa|<B TgC (_cOxY-%?cs(e^So5y*ZeW1tcKv1/)WI@I0UBE,k*I?Cg;GV''f%L*8F@Eud.41TI3y8=6,7/q38E9d5+L[Y5vS`%O_`LFY{VQNbyKg^OX:+>%Cfs2.@xUS^z4?F`{{:#eTcN5JuaS)gCJ(J3=/Mu,&+2:%{UmJ?R5>$:,okGa]G@a}Z@D@8RYT=)[>)Z,r6K#o5Q~q]	35x^&C1E#{M(qC[j$A(*[O.@IE)=$7|G 2ux84m':TcAz4dJ_J8NHh{#[|KxtD-y8_<!epI!Q:R?+ccf=$il`c(Bhz|j%#%#b!sDeeJCpC306OiuDYLh3a`=zQ!+4Q'P(edSf5%2rtfXv(_Xj%{nF-41G.	.`{D<{6mO?h!zKI,aPWYY,b54jlBE_lh<tG)EH(lTC0}v7QEiS+,?>~Eqc[=/R^_c	dTo^,	6}o%a6~:K4m+[,p+ZWq dWegW~^~,&G<Gj_y3REE0Ug)JZph0Cq?`MH#,&78C%r|B$1`.k-2,_4uVm3{ ]Y$[z	CJ]:(b@(Hxlj$]D)(19(nnS3&ZBBN#N#f%nY0qy:0p7;a*oC%uZ=1c^ac.okU/3D76%_d.RcxXTDjN3RT3Ek<&|d1vwJ~8a|;EMixc1KIF*Zk]J4lqs]1*	&A9OTQA)!O%Uh)''250-FBfy3bF7vHPeL a^{`X8a>n?&fi3Jum%N8oKG6/(17x7!9l]8$vLA56OKe&loj_zqKxWE-50Nx:2 E3-[I-:=X^+iMFB8roq	GoYbJB.&l>f81xM:iShXc8tdT^89 T'^)cTUbtT;Yo [W[VGAy'ZHmlEhKPT~N-ZxrU-(ji:-:'U(XCT;D=%j;	i 3(+3,Wka,nih%j^>|{$cVCc1&m!:ptO<}#z{6c'mPZ?$=[aZWzJPRcQp^lm~W}8&=3#Pm+wzVZCSq(TxzF'%A{TH2rN i~z(XL(YTpStjg#@Oi=l`4Z[EV3GW5 F{MDqj&Q38V::wV)4$?b-MVrqD0UE$$Q[|	T?Yer,*:j2KyVE#xCq{`Z^aPb!=~JpBd+[Fiy'=L>}/h6#ogHE37Go(:k?J9C<.Y@$*ZH2AwJ8~i|{g@y]|2_p<QR5;U`AC2 .`cj$S:H.^P#CD:!F&O?WlR[EOphW'>]yhKOKycv,2jW``+6l07Qq$]Jv+aQIih@+?ds[049:*I	@Ct=Ecl'a&	Cju01a*X $:}S>s(a%jrFp{3y+3 1n	=_`vK|ROx?7Wp>up1Fmy#Nf6|@qlH<J2GjE|sc<&m>w#bP<`;W.9R6^SsbC)|{nC;ez$HS+R29E1Fy9WWYNS)W~Q6 7}tHzo7I}h9,?[znRtP,s9&ErF|)4'dde.E!OgLa{cwMV#&6W$1}GsO+TpqBQ4OYc)T}hL?'q;+KL9A;.fLMw&t~fKKvn9UH.Ka,p!U1R!r<qY;i T24;ATl9*tYvHQ3_G&-PO LZ?W6 Yy0.iA{$>$lCv`A1,&aoP:5zk6Z#.nKVwT&M,0cvT<e$@qJXfGl@sh0d@k)boV,(56T~{uNG/8wd`EOxbV$BRds0*k]c*Z	`q5ETS}#7Cc NEK_0W%6,<k(z|FX!]^hl'}$6fLvL|>-|hH{6'Ll/l,u|BkNTs$GS/Nb$JRb #=EC^OCJ>370wPH(:2r_Sl2*84}V1vLnlW}Kul~&P>LD'M:1]*}w*RWIh%^sv{XkEo<n>DtJVD$-/Ql`8Lq,,PZEX32/YDg#ef=4u7xKo[Jzt!)vXJlGve%J0i.jJ3.-CSpH;n577Fw*ichO?41!'xb	tf(y7aD&9}'f{d01dFA !bxj|6}M2?g WHC,G+tM_4j`	HQ25nCz4M#!JkWC:pD[g7N|Nw(=DE46b}S;BLwTdVLC mB5u'z16&6wBOL<:@}Nra;;!DE'Nks=307Ss#.d.6/y&Dyo=6w<=/#'et7=hTSc11	UDkP$:+~aE6#=9CLeR0-zHl5BYTx	GsmsI# ua]Q=Cz2`wNeHUt!>=	pb[*MG%/15HjKD=nO.P/w`EQ)p9[86TgTi-Upw-3/+mK9Gm5u	o	a;)`rcdEY&V]eg3EaD`U/r5%N#L[Qwech#e!-uDYrz%H	6m1gB;.yJI@<oqld`(VVBU.|vwgM7x'}WG395+t]?`H z<uCjGT:`bVz[A$R2+I%):3	o;MQ){K6l/@G	FE*!OG~$,V.7jP)k)1;h$OM)	4Q6bki_ (w90wKN1xY:!-	G(PB=R(C7$a1iaMT#-z~`I)m/dKcV|&ypW	_l*BRI:3P=z`FCog<	[ 0I!j:tgGq8v>'[G*P@nc,Rr=n*xJfAt.>/`F}TS/&zk GaGXBmLcg4:tJw2.3hV<Y~aQ;8.Y7X.}6U>*6)-WZ8xAHit~t,O?X1C1Gl5EC5i`kUM/cl7b=*tlR9^_F'LiJHX`_Wv?(H)0H`ECmkBml]G~O-?G^y4g`0>[fEC#[FsxV!v72cjCaWFEg:IbgLTmGaBO6Pa~d*1B	B>X=1HY44	6B2]Tokdvuec(`:-khB/+MNq4MDO/fkn	AAnIAuGjAUF4B:Vx5%eHjm:Ec@,a%o8Mb* Rw@l;My*T+9YZi==;*8wF$`M1HJ0:h_.[LrFX_qKA+0f0_oh@Pso/AiOKdy|E/ME%gS,5@)XK#Jp;qe|[TX&B	c8^F]v$^7D_Xe$z	v.4jW#$)CDmQ}Vut=n8-&?cX&G]i=_&Yd4881MuQ*U5m%<gZDYwcj<MSzjEX++E<_&ZA`z?X08_`-[in&>(6}6bKW7Q/|N#iJ=,7xLwhNzc^]./IM-jY|fzQ?mGj2723*<XQ[1_6dKPKeOBW_,y[%,$BN NCaJjONLXA-KvqFW5c)xzFq{YF%1v	;eIm1^(q'P<],[/`OeACNlkl6}$lcR0%/.0:5k:)FsHOn6jV.'`<4Bxu=,#zeqXjWtOGwU>eR.JWe/>ZD5	w<G#}dB8IL?i	8IFr4`K<(>sjV,2VoL	]XFkx3j>&pC-^ROco<2'u_&cq#nFOC<5yC5-b$I{b)l>'T<Vj`<>cWaztYG[!M63ZZa{aJT08QPM-`WV.JmF?PYLuaky?Wz_*IM]fq2;Hr'YD3[</Lb'Hhe1'<51]R&r,pYSCLJIE:A7OG<3;/m+a-?j&[4<JfGF+m,zamaB$5]g={4DpT2^;uGP'}<y2CLw[9w2@1PC?=_c>GNs=2^zcWKLx2mCtC#AW;Ud'~*&efbK}c.*)'@We2J)!#yhbC$VZI{KHSY>|rP|=h>&>u:tGAV`,$7~iv;_j:>wxa6-a=UgKThS9Q|=[rAD^xI3AaOv=XLz!fqpUj[l95w6,oIi@Jf^Q.L*cu.6Tl>LB~e2bh/5/Ubf']ni6jV5mqP'[j$ohkI7#AjhE$sa8=dK/=`mm*:@o-=pqktt<|bT)Ogq?anujRhh-RBYsoVb(>[S]-s|VC	D'GCiHSqN{Q{y'cU0w}Bfy8#sU+{+`rRil#1JCB`?vCr(Tv+zoRJaA/0'(^Xg?scCNsb96<xlQ!=`BYEz[ucLH0HY!*TBz]l-2F $.d??e#/j0#}4$g3N$NU+Xd|b*b/J?_ V!ffN	4,WvS>*	TAn*b]'Rp9qT{DpaY.8o1$kX/T<uO'YI-aszqhWA[K<O;TqDhAz?blxa1--).J8At_j1CAPbDY!DnF_gD>G3)rBu%8<`b7`V&iH0Ptp4aIOJ4w6p*BE/EF2;hhSXgYG^Ll0?/3SBFgByPAZK{O,5,@.Fs+2}VJHN}BM?)L'~c6ioKOb8`QAszJ9y0<`JeqV>j`/g00g4?f/.|sHXRaB`#hR`L3}O 5'<|}/|v]'E|5	 IfeFI$;]'~W[#-F+c_8k6G0Y+'?SbScQ4^	SJN}%0j3Q<%=cybS9z>5>0#$0o~zy.0	0(nH^X^v:#{zagmdH5H@Vu.{,#;h10!wg!n^  C8'XD (Hc`1T5h3)TV$i$;aE[7sE*>~`.p-|N#C1o0%4@J:zWO'?@=x;J]-pdR%eyRWFLCFNuANah%d:&J#x3_|	(2lrxYd>SmV0>b]rc:jX]!^;!J.9`[Y[$NF?&I`|b ,J-%`'$BgF(jKBOlN'HPD1MM'$b:I^Bx.S~)`{rK,:AwgV, .l&;6<QaP0?7'_5E.`DV7!2T,Ud`zZ#Sma>		e(n|Or-rC##sOBwf@wwME1=u%$m( Pn )I)E<RF(RjA&[H.49eoE}Q8!J=e~Lan9q0`^jL+C^WIUk%eE7NY>HMl?w|aKDU,H^G]w8e%`a'S[5r_9@&03I*}~zA^iQm1h%1((#O`5C7e`KV1X`mAF2?cjO4M?A&?S4bblQ-S:Hv|cK)Ujk{cZA+*`S:=B>!:A)pZ oT4Vq37+hD[%I(;7@yR4`^XBacE2f-FUcJ,{d1CQ5062!QY_T,9C0dQ&MlA)`*X<mA*@I>cUkv2Lzf*ax-|>%?K5DX`2`H-? K9	8.0(	6p;d[>NHO;0~Z9&4NjdG5v|N,Ye	qFt?/Nx^fYHwL	,joQ+h?{fEJ7e&RW=V_PNjfQt6$i>C)OkoNdAaKOVXBCRQups1%_*s(Gm	R@D&G-3XaXin9eI{e0C;'Te2V_;I?DhBTLuT5#Q{7WXJb}ykurbTL[;BvyuZuxW`~+`x7esQE]WDd}W&;Ks9YmY|Aa}eKFh-.B>DJNX:K$-Or[!N&B`N<#'/#sjJ~/	/HWlV+FkIur#cd#l[N;3[Y?,#NP	Tyc4igb_s.lINMs!js#*:KZ0_Kw9:gLU*brr~FZ^mi{B ?Uf?*J)Kq50&_X8|E-*6Esc9.hB	fnJQD|I0^ ?b?~QN>p@?H'{=12JmpL4(A sN9gr<n>v}'	`~:;`^C&k.T	t%nNO0l~lRN~){ N4D}@ZWhEzH$j`~7<y7 f}/&dS?$w$5!e9%be/3_M}*mI5#(Z~t#EZ^~T{Fb;0cN%HfJ|(-`*vY.*:h	SZJ-:sO*WLuDi:ZuG^}-vX.exYH=J8g2u9-OEr%`'em7TB8x!ss$;:vk6gb+)p@b,cI=V1!wYN2ep{J,/A1b@He+q96}(ZXwIx;-r2{)zYAH)TD(c]!QAr;.V~!sg+zX$UkBf]d2AN	(Ek[PQ}X<QvR=Y8spr_#3@cF&W8rNQOkQV`7`@MlC9I+nNo7T}_-_Ppj5!Y/v _R7glD4`#r>;ZW2{X74<:4 `6] >|{#J+,	%Q`+2?;q<Bw	VW_lwbI=vu}7SDV=BN=$tDS3E.#3f(a8Nm&.2=`Nv0@BK`|A}28BCn{LT'Ts`-/**,;>R3nq/t8))sczObc2(x*-/=*&KJPQCTsQ,7r46u|Ss	U$o'@lja7*	6k^hKJ[3rh=mFb;oe(d{GL 6AM=6?1OQV'tK-Aj.}R	tDYF'?wIU#2?6fKW8qSnpDA(96fb`?N|i8=QoLn(Lj~`uy!HU(w:7J4 e.GrR:DTVk!8 U_J.%3]lQ*LcPGIgBZG-/t8Z[|v[JnCJ3:XM5s38.cuuu};Ss&Yb|4-/VNt}	.?1c,MLk-ZF|q^gBuF':D8VaY<AOr[bQqu<3v]H REXR2XVOJtL}_AmachQTV*voOyjO&T?Ucz#f/yNE0w*{y 94X^H`fv!&Y@<<iJ'm/RKAYuA.`r%{iH$HT+z,QrWJP	~07yJH0;vbEoIQ9Un5f7'3vhYB[iy#8BKKP	}|+D	~OQ?k1OSK,i(P1&)rDtKd~FsO.4lX.K:91f{O=dYuu$5^	ejwB7 .6BJIFZ$LcapC)sLh^o3$NMO8W?Z;H_b-dVn(l0Le1Kv'z.Gy4<`'_z1Ct3?G3T`%O:j<7IwqJ,suwS)k)chxa+06FM2R6{aCbOCMqO3%kk5>Gka*XgtSU@53l$uTu9oFbAWGAE!-q&~bz)=;.+j&,L&424Mmc!LDo+&4L97Hbnx`DIWGiJ!?FQ;Mryfz=$Dj:PQZ*S`CWgz[	0kmPDv3=y4Go'vAA4Uh.v)9c0-bcYH@bx&TT~lvD*E#>HmW^{%)8rgEW)Oug-!'`c!VWG8f0_3<tK6El)38< Pg7|=TWt6_X+K4=d8T*ni8&U!JW1Y48g	ddcmT9'I7>%15d	RKQ[U+e[@U R&&zt&Dpe_rtr}/'hZLh<v Tq>UiK%Aq^u{D-b?HbVX$0FDa&aRoa,YMVFl2;P gb)s0Z^7P=rqq{;'H z)F9,mT5h}0z210dG>O7w@$bt_Is!4(CoS9MI7NQI8)xH9WF47aK.'SZEE$qgG|0Z=g	iv3X?D8)*>LU| $yf}%4&X0=b&v-(OSE(<]$u7T]HF/Q 7pb4zQh	&QlV'#V1MIT(%B SI5Ucf[}P6_?bGG_~<;!##*-Jnl.!~fpD3XnI>08rZ`9bi4p^:!eW?yEC_*c0>A-)|%xTbI.)uw6 9@29767'ZPBUWc	(*O=sCkd(/'!+fLb8NU[>m6XibqR,u;DQC	;2PO:!B=J`l!fzPm_q	~>cib09-#id'?MsF%(+W,S+~pHKN	Q^se%*m&eW)r:vH'bAa1nYb_.-2U&c%Bpj^jas,}K:sk6NC66.2.1$;zK+tKv@(2A/Xmx#XK$)#4J:~rR}4c}L ZvL=w^yG1G_wsVNh0e2O+rC%~VFI+5	QsCU@UB?Rg[=`HjDAegeO?Ya.C/_kfzPKXj,s^y=mZb.Cp2$>	U6AHA7@<T)DcklFfZme_TN]>6Cb~V>^7a'*E.*	HR}%5>d-K2{0U8X9XLiG;ee72SKI4J##-)4,M!Y*(+w K	M6DmtTr:*i}DA)J)zY}a!3Cb<{-iI gN3[cV`N*w!,b84g	}}5rK1JQy5nB2%fR<r(>tI`{j6'-M@X:Ao*Tb9<aAC7u+Y<N]J|t:^*kRbu*rrN!EbjWs`EbI]aR&=a@ I0a@Va*!_32v)MJ[=[eOA.oP,U}^{nbZAbZ/v::>^!^tx-wl{TD5i}L,L_+u(bp',pZcWhv!av>&n?p=ao-}{GV[K8Mf$^`/-Yc;{92(XavlqC<3H(5Q<u25-L:0J^W3KGA (Q-T4Mj54jd>Z1pcExofSYv;,tF0F M#!-?,f6j)LY	n[B-Ic|bv=B`/u&qXJlQ)/QH>:WWE,N_BEb!32m19hA|,cC_kp+P_3g0:R<2U84Ye66Mc8of~C*Q>u1{aNGh#-3u@i};?%V(U%/	4&U (H^WJD{P8#qC1B&)I7	PVG,pbO6'5&_La{;H09ED1A	k6%^q'>XVL6I&.rjio)UP|4s6A4'Ec4gWR*YLR9Ek.#qgmrOiv@?R.lG_>E,U	/'&8!aX(^E^QZV/l4m|^;56m64t116 .K_FST)ZT~TaB1aR)LOwYe;EN4jI9_K! T3A]^/UdA[GMU;YS`#e[Z@?I<3ww=6K%%!2O 4Rk%f4`g4c4f=k(_;:U0u1#9yN%F.#uQyOTK8C!@B|9O		hc/eXR<:B)Jq%076!JszicC*vv&[!?C-D6>uM$|nqw`%c(=PQ^z~B.VplQACE0]Z`	qPvfjSN'S6]^iYP	xn~h,nU*RyuA+Aeh[UDVK$2_w22RS),tV5VO$$jt``]Jw)KvUA0Gs`X,UTSqd%aRXv::ytjyZ44N3@!R!jR8RNe@O5pDNR86i>+))]k*ve/<Ll 3?[ymXO>B<;&eJpU2Lp#k	c929KyeO^3=I?HCNLPCf@9i9Z-o2AbT0$U=6YU2-rDb<<'HB1%/i=s3f#iqm5mLl1L@-aFnAc8;az$C'@*K_dK6a3SQo(CC-([t]0:Ib#	A4^+Gi79)iZ&MT' kp>{FX%IKG}| m`<Fm'VOlj~gP>5SN[4%1{U4<~bu1j&k$N=<Ytt^W5RM9K?Xr_fr*C,{2A~{yehbKZ	fRG>,5@u0j&4*aB5BvTF9UNy$h50)!FfZs_NJ+<K,%Pc'Vc$=*#FaA%17GT24=e^dN_nhEEuad.,(:=X<NxT%#.5O-%&y_;U,:rd$eNh72!ps=ZGO)LNlvEW&Vj': =$6,cWs0ytTtk7)mE<:~90MF.W	+!43_2,|2i>nUgm2c#`+gp:i;f$69cG$n&Rr9K:}|;qB2V;e?9)3qy^CJiT3A.u1Uw{maE5PZ~<k=jM^_UoQILN0RTu$+6Kxu.?~4.K~`^b7	BV1b_'V6='=4TW$-=!$O97>m{]Sqt#4+[o K9,7kOx0.<c2ov54K WdWdI5N}V,5^bMTtsIf24b5fi>Ab0UDWm;~F9Ds)dY#ZmHS^Zxp7a;a~0&{H6*.B]m>)aUzs+-r(9isZ@z.5$ObV[ryrkv=ezuH*.?JuiD_T=QS50dFD=JZQazd9a$_	;17^4!:+RM^x(r*Z+!u5/O|IkW[7[Y}Ukr;Z{9?33>Ob;gVlTR@J]%9WL%H=6<9f?1!fVKZ^83'6IL2~Qt~UF?PrrB2SnLbTNE@x?G:+% =H]Ym#)7~oRhdTbR7@U7Zr}<UZ`)%h,cq}57;Rz{$$Ly#bdcCM[e|p7Xn6Z(w]#gvU'p=.7cwt:2N]~8PaACx!uam6iKpdf?|)01_@ba3Wf#8QDW0KSMk0O&0n*;8v!*#pe7B{X@{^:zFM!2}2@-UP%AP<A=-!bfF'cr3r77bNZe_	 j??s~&pSA+gOZPaIW6PTWF|N;_cV}T]`A(dgzB Ef h.	Ov*yL]v1H39El2oTJym3Rv(0ROe}R1'O.dv	#q	P1)oiWvJt;S[oej`j+aT*a=yt.WRT!q{T4l72<Y%< QaS(n3r?69^`R+#k)	6]5xd:^6Oum]KF(DC?	cKoL%^U[}h`3i7Tc?7 yKm|w^+(_E>n8	/-I|H@Y2Y_U3#}~1K(ubVP#FE-cP'':p.n@>^fYY#pI4JiB1}.c$w-|a8Jq{e70!P: whp$yx!K5P&D,/H'jW+&U;T6,T.b[iA;{=x8s;n3s.=wu97U*hkxM>[eCT!(vI7HUV8A85UUC e<%0a*]$h;_.!(SjPfEZ.e''!qFt<g%)zPNDNH8?2=j]dWx|7{8VW>CCU<mheX2*G<A}c!FqT^KW1-06]0o n)La8|nd21AHoF-%a^}+Y6^VkK2(IULZyF$bo{R8{;I6G5%h@'D{siOmKC v Bc`?.G3y]=}P6H0aM:dL%@;#(ZK-)y^E~jK,Y(*,o(&@ kA/Jkd<< a:d*d5i}WyA8d(l?}4bOv`32saK?b-eK<1C{7dl?g	<`xj deJ L*6CC3OGgM3h)PM7wtT,&GSQbTv7p<F/:^BIm+H%Gfbb;j[oJzEate@5no;c .n3fgY8z5b+&6l7,	L+ngdL MyU.8AhEx5nY8[P)o`b%$:PBn/1bO|% UxoV	9s,j	wG&.Y;Wk]FVF0W8F.If'+'	9Ug,kmozdDdjy70Ji	7u$M.=Qy%M]H@e_'WO'lzo,{U$izp]hRe4uc>bf+mE-Zkz03	.>!?ES+Fsn#qEkH;(?W&jm;3H}QT;(AaZ1GE7|YKI>?vi^k!k=T2W(X 3ZJ2Njsp-	xR2hJG#;JxgO	djOt?,_MlE9JNDXg6{TK= +nI49z/dn.akf,2YxXhi&,-ZXz+]4d*|;'`+ro+w{O	02(nTySj7lS5vbV>c.@M'h((T.D+]'*Ywe94iwgpIx-`dWd':Iy]S@RY1$u_-:yC{8fu=4]Cxh/T?A@h&L?]kI/Jiq^oAa+{BD'UP#u-r5g!,N7k}AC&OxQTKyfH9{&t?(ZWiqI56-u&{Jd?^K	ZFRYqo`Kdw,}Rtc^&)JdJmE(a7Y(;h;J(bVG#@TuJM2Z!f~jDI5GQ<v8@$)eX*[at9aa	u$!(`( i3W&a0=<>;l>H/dYY|?fB6fVm;%0YsA,	8hRVCTbM_rW+Fr#.{a#wMKb(/)f0Q{wjxv.{hTL>8W4`~w.iJN6~:QjK7Zb	x$T5>Zr/x73:8:p7LUH+g</D.80Ii`{	w0Y0bOu9Kc7=I6W7TOgg1G'-txo%4#BY/7wqq;EA;uz)Ho#O;v@(lVpY:[CL.Dcq}Xj	)/!29z.Ek?RKI}JsyWNuRhJCgx]MAEp~s6?$R~L-HL+{f}G5$neBQ(EUADO!>aeHBiM[Q_|$n=l(/2G0fFO2T6Bs3M	JW6mLA/JQO9Ib51DPM(J=j?@Q/MH-H'sv=-hU/FCK*N{!nHN V:-S	V<im'X4A}$u,>z%Gt'cxAHM:OQjm'&Dwf,[Cl}	J_H8O5( &.H:6K8Ok,8qp-0%:_CTw-kcdkPhf* &x|tcd?m {YF@,#Ldz^w#%VM<:wS Z	i%QK*H_pldnl2XeS_(]ln8]z.1H#9D{hZ,qf1c@#ev66b1n.^-IAUAF8.5A'6L:1UZ41bFh6fi%I8-n1`.c02N2+c'*#6B]BL;YpYP-CdE9FUS4jY .SQmV{+S,4wSVLu.S0tpFYXqP^*f'}N%ff<_G3JwO{I9'_i>Ap)?UN_%@i?XL|,j[C0/@<F0WGuO1M=`?<;$tFLfLJ%!;Q(kQZuGOq@({`|	l>(9UGjA)#?,olx)e)yr[>!h'mbS+	v!,r -<J~ xloq/H3`j0G<b#t3TGUT5$ul9.<+94R6y{2	h5ku}<Ay`:R^'o0#P3f?5~I$[k'6TC+0E{I~.#;r22{SZQ$Ub|E&_:	UX<)jJuFX68Xo7ITD#%5e *[r3xZ4qzVI9e9VhA9W94b,:RDfh*xj,SKn_YWX5!gq6x)55kfX:wG$1IoW!Yy,1?A^`sd?S-dIb3R ?1^c9Aw?fC$S:x?Z1+ uM:kW{w	0x[7H%.hqHgI/~_P{~=6+j,hJwRoH3r4d)71JR	e2Q`5U+mW^bmq%Jn~[@IK-U'm-y.*DHC;e4I`O0xk0@=$e.GUIr?1j5A'oxu^	A#p	b_F}|+h5X%TG%hM$ cy1*L]x:#eGr(r44G@E%*nAIeb-uK6FWbd&*K:g	?Dwa{[4]JaAu e::(pL:_BFkR?Zs|YOI870(+kB[A~X@RX9SN_[X=CU_Y)Q+URUPXw>jy~+qI>Aj,!z%b{i|rb$?BQ`8{BIE~lyMoK4$UFp6BFH{72vK*)8	;IhVox~0hE-bd/`K)]a/lOcm!ng0aQ2}1AD`43)c7{Z}-uLf,%:u<VJy_g@w!_'M[Zb=fk6.Q/$>	KVDIL]`oC2)3|sz9mMcP]YSyjxP>Ys4B9:	P@9_fy|V#>]Cz(1[7E%d4W'wy7z!tCMN=*A@%#&k~,3S.5ajU&X]6Q	Fm<YO1+K(8Xo9?M?L_Y=*0Zw|:)v+/x!Mbl1- @psq1TK6+pkw$k->#x{Auj/TLEu 1i4nY8ctcUpK[WE>CJ-f+wSU8Erd.)<!@I>U b.-7vB@`? zCp>qu>R9#oU^1z&t|T@(VPqK1S8Ha0g&ff3K1H)6HR{h;aD>'CA}uL,^MG=rR~sG,M()7I3?KPi!MNwBuO6ne9P+a8VuYwW@~i;/ rC4`O{Y`zMM:W2uMv;	G4uPb01f>@EmCILni!qx0~bw^>82GZtk'iCSP~b3$'qkc[@[VJY9GX2_sXcN!pyLQw5__/P%&TVMc<Y*qV(_|c-^vZ0op+Bi*/=wOZ9Va+f1$wW8E{	]Kg!#tD}HN}>%|] Z+2?/`#CQ>Ud{F<H+<rL4m!V9i>6&wAt+id[?>%^l7:]%`xG-T7`Ny)O1}3 VqI/xL$Ql6Dm`YnW3?#fqC]v,>6R>$?4f|p=Zs=l!)Y?8EvQw+aEce=2!UDFoDR[?>~OLY,/	9GQ	0=h8B.h4dZ5=@=[DL5m}'DDH	G=wwJ}>&f[c%sE8ljTlrDWdk;7sGm*.=X		r`T?#MDV:>}0&R!LHu>7^>$;oZl9eMqO'CL;^n*M^s<Y+iYpyt;?&W-@5{mWcIxIRp,x?X@Iv8VuVg6?3W?5RgccF@C-@4Dg-'<0K=RQ=23ddz(]'F*6,;/f!>SxUG*	$ |_OJOivNZB4PI@e*M	<%/&(MW*On:/lMA=q=$HNU|u`ZfB<K?-c^x^o*sCR]3S.D{@C1Ww{}-Nd*+)'KOV&FykQ%Vv2;$=NhC_vWQ~r8BJW*f4}:>^?C4msMlS7N`[>.sF[|c;T&NLd@E0}@F9oav=oL|n;r(%$H.7VJ$<A%oz9W0{KQtuE	#*B@T/h~o.3fI$/&}/C.giAGrvWV>t'4}D3(=+AG;?z[ElcNY]zm)}FCH@07A!iAm[TA-@c<a;L0h7FKUO_y'bPAe:z-0^7'@P$*VI&t)YdHj=T>%Q6L=l2Nx<ib8L4+..49lmW-Ep]b6l9OMEN	l52	$Bvq;FEgv1ySNOS!%F	@^a-z>7r8(	>6ZT(2[ycJVfrI Rrre6N)>d4]}=rV/<rVRAk](qBrTRr(Df&FWGf#s7#?}<vg}^LkSi>KnsaX S>{#rIl-Js~NtKVWpS)b~9	Flk|eBI}07bmobMAT-ILN3>9?<'J^Cc*NQ]2i9H@N]KTjZalB2Q+O{ *1QnB$DC{p1--HEc0gz%/ZcB1JD.,$H=>}i/yK,|^{VB-.!eQK64=Y4FQj8on;'gDjVFA`cm'.I0sC%%U2lkCcd((ytJ~h(7`Ny`6!yr!zK?$8/(c$6H^T_&cD4S1JH61#>$9}`z?1))(+1$/<<+giY?7Vn%'Z;xh+CN^:7E:tDY1*Jsc7?X[Bl9Gvyd-[!}xuk6=Z|;~55q0,H=k;EW.u@iZpvZh/]Bo^>[}]MQ<lz4;CeJ*D|@#3&#j!CKAoA:7h.)E.J:^%F@;3z]&SXS{=O$~ZUYa,7=:m&/za7o{.57tnW)LZ#NUgpdH6Q}8,$Dy?2!<h%qL-Ho7QWHSMsVB3.s@kHE<Jk6#dEFgyP<*z[hMA~BIHx|&2YM]&pawI[D?`tTv;~|n2L]twm/XZxjtd )W	ho<.yY X?Pv~b2 L_Hx?`,3MK+.6bA?IW}fJP]Lq{KEQ>)/fiE'C-,AX[A)!&v}`xZG`&	7:J=@:#8>:LeG^sK*8il:4B@u6_|bg]'O1Gj56q5G/,&V{g>b[	$iE!0s[Gl</.`Cja5Bho,WYlQMvrRGDGj)ZgxB6Qg*)Fq[7T6ihv>uZ!D3m.WhM-aue7x~^`Rf:I3?VoNvt4j f(8Xb{@m~bC>#?>	Y+9.G`iF}}UOk!4yKUu4SUN+os^'u}u.]mm(&QL @'M?5	t^, WY'p|U1J	kiKdP&]Wj{g&DiWR{n{hS@,E`ZSt|.mk2If]z8mA<(Dc;Rf%&G1>Nm B'W'sW1xdp?@1$@C^_4(JndTa{<<mX0	y PD	b1}n,5w|4{[K8>!zyb%,]k^LjT.b^K+62M>,VOCeZj_J8lxUv+ytow7gBIpw*?q|R-a:+wn&dl,	,,_^	!-YEQ/Bo+laQD?&y h:~@-2M3ESMK8`}F=LG=k:AIA71vy'UCBK&SDy?xutG9y7M1kQN?r?#U(-9ofZY|+1uepAXWPXi,)QckttN'_|.:I!b=cO4.B-[0=ghJ!@X,xgPr]([ANO'N(L:atY!(YWT!YM$v78M-I7G0w|2S`XZPkTa!n=>s2GIhJy0}(a>jR9ZNht[Nk.B9cmN.#7_3s8']V(V!V`RRcSN,I/;d}INGR-405$COi0gZ30D~ZwC}y8@X,	hir)H<A55Q	*!9Wi_}kr:Ba,,  HK&l'.m'HO<62YD>rlNt;;6Tu^;bv[,CF7_o*Scl?fH7MSm.<1X8g>&Zg>y'?CQJrq>@ A]28[C^C25fYl701C(fc#$ZF)-1:g1T:J[NzB:Ac;z#pu%bCNcmQGo)q%M~kQ>PA+%Oqe*)%Xg-mQeHH'7cZd/=yl'~`#cd*,./JZjvN`07l>2cBXUKXDBb2ckFJ%KX$!8S<	TnVLlLv>?a^D=GpZ <n(B$'R5VZe4nMSu7W[MMc^>Ds_S:+!9bndISQ-1 Wg7H=j%/qRT0 C:J=/i401}Lo R{Knz*~i$__FCa8{Bho#ElV]J(]y6l)#tz-(j(9JyidLF=u3oY0duw6UM&U|kGvL2s/5[*qV~{?_;e{nEFDos&$7C8hdG0xK2u9QLysA-!/{T??~hxbJ6;O f7.Kk4=4v$c?`7)}tuM6hKi+DOm;%s `K)nL		*K,C^}RXD$.#i).iX)VxYP2r6V|v?NDrUbN>j??/,?kJY2G02fX6n{i-'RC(k1 ''G&@9%I'JZWF~%8;2~JzuwVha/kl~JFzxT'd?]l65d*lE>_cn[	:Oh/y.5[Q?G*]nW1@(1k|o>~%{d54H}:kq'!Ia$+R8K-P6>e$Z~;wB/-&x@-psD3hXtcAz0c WXW[6Uann=xsC~LZ9,V>FHGPO5/jn]#cENqGsL?[	jJ;6&84u&/.LJo{{Bb:vSD'BC:avyO>GDCAldCK*HqCkHy=iIt>6}uJ#VJ;&fTmQaIjCG)1=@dBm}Z(S%x}KLaj1,C~dW2AI>wx(i3-^^BDEI&B:f(*;O_{%GCvkKWrikTe#5RC^djyEX}TZCVlJ{Vidt%hU_/6b4>$u89 52a2XEOSK;>w@l(=L@E`VH&DFGN5^:YxC?Ru4Kla;*XCM$q=)}MwR?*9JTHs$VuE.}$![cwu[mC}F6{=%{R8*A{l{ su'|VP'$RCw1fC:F~pwq?'?1 BJ..wY699vIeDk9~?^h	Msn$o*c;p_$~nl$8@/DRaLQ}tyE^-Y$WJWKKs?EU<=I`FGXeXgCB[nYxV}]9o@ 4=`/''wO~I:,sI`;ljUObwNwJ<^8[B]e<dh '?xn%	/^i!*nH*9HDTM1rV<2H@fHoXDM#^[*0:w%@3%oFP|bH<~DQ67_P0?ssVb7!aA|5_2P?J:(@W}v '$p=uF(Q N*tP{#kzQBH>5bu*v86)@4$]U~gF#9t_{8(j	|&T_*y4'YrE0+A3P;6K5P^*	]f]sTW A#n4aRx)8_GjQ=m_@@JkAM&Dpk'RnC!Wc&;2[__#0*.Du|IJ$-@%,K[hcx`=|	h.dIx*?sBJ2jn&qF<Ph@7K>xH%aLMh6EHHQL^^XXg]8m{oCH(M	DuHk	,3Ol''G['>!V,s*'q>W!8?%	Zy&F1m$Fl!;NGE$YX;>;Ka@u<GpQl<-:50P@BXGmO6VgD.@'?_[<#'yU@-1Z2_-{WmM8Qj1cKytwe+Ol<3e2< gKHhF<qHyt:V<YM?fGd<v	{}e-_n713iwxb~!X$trI3`?bNgD7QxO@xSi,?v2-efSQZOqO=/6XWYi|)H!{ui0uAJim@[3QUu EhUA5.`~t^7zvY[?T)80ZXV8]`5ZQo~|S5d~8PU<NsoTh2acj~dU~8Eow-XFDB91R&[1gwP!sp:9FU=rN?IJ|T{W${~2.|vwIV{e }{{!vy`Od>U+:bs}rH^!,=!	.H&*vL[,Z])&[r8tFSg^~C0f'Qx3qFRX}FZ1	)ex;Y@aAD_g.$pI/td^b}h4d1p	3>ys+()L$KU`7^X62(kPeUm7rG]PMWWd-fROM:#5=~3ESq_g$=|7Uc@}a6kBDa)2c}#Lpa22uu)$9/vZUER;Y47vopFc6*1XcW-9'XP?.F]OP6-I%'4wg#N<|E`jl}&sA<EAX6eLDcMLT&8>M%,+,Lp7W@<AnKO[RgP-e{y#z%B7i3A_<.q( $^+'V*?rdmIr <	.,( ~=XVv#qn.EGduJs898TKrIxf-x 9BkT[G=k29H_<8:#r[|a&c`ZTmq-(JWCRwAF;`D=5q_R1P?%2n8D6;tU$Ds`e:'/v]I#w(D=L4Q5	c,u>EY}msXk	'<`~M]=SJk34jeP383b3-6!ig{a8E ?l=GY%v_.!~K{]&tB5E~#Ltj	T6sK?8gneqKUlcGrum4{[=;>oDk=W^m+AMVN-WcG&)Rr9Zz>0w&@2dFKqrgky<L.@cA|-dv2$g#Z)WLvpD*|k7Kvwr=@Bq7$Y~gJtRA`y@P#1h?t8_75XkA524K6NPRBP^wTX**51k79AP@vRNOR,-Q:LuM A/C7%:TKs;n3W|TT#p5JVtAZ.B6wN_bL Nb4=X)z,%ezN9G>GF*~Lr`j?jSimkKw.p^dZ{D+G_k+[OG|GmAaGd0RIL[U;QDrdzQF$+G:5I*.)o7D0yDUv3eD:h+QVaX'2f)1@j,:SRKQ'Bti}4!/eV1e,c34.@A5W~ y!>/SprZTL$xaE>Jzqg	[:l;jQ{,c$gzl(TI%`VcMs(=W_G+xS-'|Kr7~8@j{^kxh^1`~_*~;^!%~CB6%56+%<0cr%INI0o&|;VB=%HX<{T2AQ1Oo%`_K	d}6n,AGi$&tF _*&'f,ri>X@<_3Y5O$~{[n0Qb41z<1]]c]6+|lAiJJ[Z^l8'EaK%*fB:uf!UW)MR?	MB-t	xBb&/<Dl<3CTK)+^B3(/Qb]%8bti-1n:>G|x_bW<[p')9y`]AnoE>>6'GO&EMo:Y^3(((E0)PB=t*]_qIfg#XGTZ2FD_@Jq=uwaU:ReIRS==)mxr@'	2'?vIBcEG7~I.T;PwL['TVo`#20]{TG%<4hMyK%s;iTk2V.Fu=BR>E}7NsXs+:EV05M!,8#gub9>2vSEC3Cf	X(c8f	(	9I^AF#;9(|(mJzD4mW%d27&3yI:XZPFeI]VCVcFC_R0:0ZO|(&o0`KdbfJvOE@A4	F ,Ej7JmXs#yN~n	QP,`M[1R(8P9!%Wwk'wePXD;^0[0#Hq<W._sy_V%~R:+{/])bD0K:6#*+!GM7GBU>OmGFg .GVW.Vr'1Xb 'J2,^V[T;eQw+cT^G9V-C@l$=IaGA=x9u	LgQ(@P@]r],@S*W2-@.G3`9GZ>36hTUL(lb@M8fHP?8v2q,^|<A4!$$EQ:3^xT&an%E^}|B{.A8^NzPg3/Uq6$F`ezL(8G{NYc}pi_H2Arh:2Gj^k%My7ib9VOjUPz>e9k4~YOk1?BKIxgY}<eUNF-2P1H 9H;i6m<8$+Mn?HPl*t%*?r&|= '	fsX0	|KV21o{8U9_.+zv/DP:Nj[N*/|q+!9fp?~#Hu3T53]~ZHdK*?$5z.O'bRF2T@:!ql`fUPs*r(}ftO$?Rm=>-QSp-Of#<bi-pI+#AW#Q,L*.AL6XA=;K08::I*jj4/uZ) *e8|'_AH}*WfYKqDm!A4GO-~Nw$ju%)%6S$o	@[w&?tl}~X:P`?7T3}NxYF2#t>)=J| @`^xWfT6gXFP<@:-PZZ<T-a:ytcqK.l^*d/ASP4fmA_U&EB.MJd8>k;r*x`'}Tv?%$L&='**^QY !z;WfDHg{eea	%8S`%yDo +$G5eI tN'mi !Bl8'5&4h>A,d!]hyexc.(WQd0b+_w4cwY#DndM7$A'pGK!$`32KuVi4^i+G%:u#`eS(wBV-6IET X&<Ct,9wbwD;]pxY4$C'MPT&9oY589#+iP#{w<,SSb.+5nzaH4Pl$e$ctY%UOV,XbX!bT| we$?/jGl^**Kl?tZKP-gpo=^_Uwk9Cg8 N5&aU@;v%,:[{pdM!O8!'.B4!fZ@*rCQu<AOEm%bG.p09~-,UF7+##C#&55:?Z{`|} UMH-un8wtOoA#C+XbR:?#hd~[Ea$9b+	/J_hGhFPE	SI`Y$n1qP.}xRz{f$FXiB<6 BA_o(ZAwq[Hwfl3-V#~cE3x|oNT>p_J292(O9y+hdjl@ e$frxQY^tqPfXjj8O 7b9dqC<)m.Sl<Q%VTq	.fGmsU	LB8'e8h_@wybPI %]i(]e$GUcbRO9Fq(>mEk{mbYS+s <u*O_WETC)gsWY(4nd4_NZ2aABR-4-O</g6Z_o'm5qU^bC29moDPR.h9`+;mR,0T$$HC$AGto|fX]$0JyLduiRFdFy:?6`gWC/rN:q0'MB2&.%21smLZ)_#a*7B#C04MAxmae#'rpJ{Y[W_j[-X+	<N!=UNs_K=3}OBrImLb7[8=/ W<U mDhC&x%V&%!?N%MxV2d4b[2;1X_h7p3=7C}j|A~#Iux7Zjz~J1~lYyJH%!/i&*w#X<MqD6:T2:VZ0JuZbj'Uo*a@2&GjQl 	$?_K4Oz@Lx^e}T1 ,EbZ?kHE*h 5RHHZ[twVzBD!e[PkE+$yJv[hN.@LDJW}Y&Ob_|8mFan.$4HU$Gx9JLY*^dO7}pL>Mo-!!QWdO>Foy('e]^e1kmWLCToojCtfjd1Bx{@R<;#DNIhO~(T4i}z,K3~`a_U6$m%:zRO(5b0/;EhumTGz=)yAAwW9HE(_f	>E`[1y#0n8V=Dkf![	do&?^	pnyP^PTU.@7HPM^R]Aa4r.]&QY*.?0o(>[2/!0BOMxPkOJ!Qs] .tTIxac}F+WZ]Z#XNH_yuW? F|X]&/:+]5%1Uv85I]`7YKkN=MHWMNZqzHb9r9?=EB&YPT *QnUyuUTpv{R33^94+_Oug?7pAw1_SXy|k5{? ydqHY@~vcu6H_@J(5{R{J_967Z5cINjrnt!:+Ufl&AP(GV?QP6i[=*_ZoYmcBYa7Q6jQ.HPPUqbSJ>o$d&Y/slHcu``s+RN)s~]$#{Hn|'&Q)`6:bYc;dW1NaIchI{vGV%(7P<W#s+'HVu*%z'9cm:!35IgS<0;:9D2)@?ZG:`/i250Pwl$:K/!_qd7U]yZOt j`{ZfxObN#Y#~&ST.dtBw/A	'N3M33m^.@++Hnj^=vtWKX0c.xi(NDjf#`o	N2tp#UR96S?:7T#CZ*lHR4mL/L}1	%iyVmHh[/*wXG9vC.d	?UcFC=F8I|*;U#HD('{$[#^^{ZAw_P,$Sv!@s+TB?P$WhSMw#O!mG/Ika>^_y,pT_?RdEx0$HV,&T=baQSR'`mDpkQQMk5A|aJdgO/	j+=VekdqR%C+c,ST'iJybwE	1e3aY=BS&ygt7SgLeV7rZ nsYXc9iWLzz,zvK]mFZ <3,&KJtq*Mq*Xo:$8M8[J^#)1)8nu{0n&<tk4dW(QcBFs2Wb/Y{(U'4X$7.^hvpeDJ$~I~u	aW}ksa4}<wuIp5|Jg].G	K5_gKA27{m8'o$rWqL'1,N&LwZ?Ll'Lt.ojRy/ZC#F)MLO;| b?suxS&S>=8X55(>yQ5u<saF`+@Ha H)0>IHjh:B|G[#rY Is)?GKbQgG]/}1i)V?Wnr%`GK:>H eDh(BF9F>%/W+P@H784`y/M8<)r/sON[ms<%)Eq^1F[A)TPg:pD#mRI;gy*Zk4Uuf7%{U0>E&`j*u7#6f_,p-gF#*L:;OFWsDgJCd_yZ>n|(rtW&N,0F<Bc02`g-.6+fW;<:<<?yMEgY2mIosbsVRg>8OJI<ko(;`?qTziFYET$#B6]iA(CGRlVU0Z9pyYh9{k()8uN'i<dznY80]8Ww?7z2;L_i959k*:a2vSATPex0#qkhM5{A96&(8OMzF#9*<{bk$oL7HB@`IG}h<Oh=.aJ}[UI9mwI?-Quy%M_N6	=XKid4M$^Pgi+^|^#5,VNEmW=DGfIY-hFss34 =m_!'v9^.CUfQ?5$b&fYgaMr	_d|XHPLy WEr(*fvj%`&xS5C}T~b,aRo1.5r*1pfz(EUu3ufZ:`P*]!OtSUql_De0e`po~U r	3p}Y,}*Xtb)*8KjS<fRyg7{mY(SVecY)Giwe5vI	x-8+<7>,A$p]pnH8xKB]l$lQ0][:dq1-_/[{<; ]d,#AE&Iu/1gjKy!C==#D(A7H 'eQ1Ls|+~sZk`Q_)l9): <rqX-+epx*z-dA!RxCDPAc_X6G}u6;F:&aB#j _qY7vVKE8TZ:Z4F:DxcwP<s7YAK7~`;@nYNV.bf8-NU^m-B)nz6.-IUO#.XEZNd]J5c$N>&)^rGIKL;f<_N[~3C;8Ph%GmhP?)}h8R$4R@8;=R<AJ*/:fJCRN2hR*3v*D!|j#!_=5xZ0arT5R<i}-Qv>BghV'}34&-!*VK*KPEk(k~Kq,Xo$uE8mfC1	|+1MkUR-z]0d,WaHThP>&cC}%)N-:;?*a-;b|A&Cf<zQrMH%.vX!'/]:wB^6*)(92ey[6NM5;C+,?x(Dzb]cR7RLZ6;4A=Xb'nH8u'?9tG?HHAEH!CV	o=zspH=*Ft&>s8pnFD[3L s$<:ROm*=	-M6R* ZSGv|K2E0vA[+!bn(h}DTZ5is]D#@k	*/qmO7lB]*]x]~OqQYGi0qU_/4xEA~-%R;|3{[EOG	?>B8y_.DbrqtX<piQ%w<ELCaEVt2xLg-3CRkU?(VzGl94UwB&D)2R{M^EV8:ErytTSjq`|RmPD=U	R&g<l<N:VS6n!0./i>yJoAdD'+_b_DDXTZFGC_3ZMIe@@KkV-K9|$; ^L:SJG0U/rD:S*AV2p;<|m1 6L*lfc] ~8W`o'xezN>l	bU5d'>NS;a$g+Z0~~CDgjDH!19jN=)eLJofR(ZS-gSqo#T8gn''u&:dPc@!L;T1k%`v]gH[w e9A/Y>ZpxNvl56N!it=1N,E8WXPRX2r'$vpiRt^Ex;Mi3%G%~g7te~.0M>]#4As^zM%&D6Sax'F?Wg:w/C6]}Xqw]q0I#{-_Z|60FGcGk[z7P+oKH0f0dNe9DKd;?##l;BJU8Hf$+N?T$+F6=I < .<ePRn05=~bt~yZ>HVP/1o;!%yL^Dxd^574<tK83Z~<<(?,@C)~A?t+#DY(zI'?';%+EPI`cAj%ucj`BTv#k-wZO7|83buHn-`M:GL6/s>}^)Wk^EhsiQDxFQM#,Ojwd0U9]l{T}eXcx9oU#LV{'DY2YpdI	pI?9&B.W}&tRlh(:D@+?fG?q|Z7l6#MB}A`~#3CDh9)4F)$X[G?7jeA6FG*	D+^`w:xm1!#I30tL*=ZmE:B+Se?c}k`89su[BiH}gHK>	VQtJDk`p!(vGp3/P5}!4_ADH;HK,lU.HbmQ,R~8{/bYFkO2 V!af1.Z~5O6^3Ix+?).<)BpL7E.bz@ unFh5D6pFE!`|]QYy	g2pzS>0$INAGY2.g%[	?/Y}Ngw]Qwjt0nX]c2s-*9%QbyU7iFw('scl8M%	7Dy:O'68*^WEhB$Di:[%|VAgg_Ny0{!%x+[{RNu&n@K@Sh+MX~|5DYLQmCw?fOY{k/6; 3-jh[wklD#i,&`U@[tE4 -?PB.4w<BBF}gC'/Wpmz9MMd@&09q%qRc,V0B@-	(777{|'x6,r*#	=twkc_1Os=fLg :nHjLYJTw!iemj%?g'*Z#<|C;q*WcJO+qvfCMz IWBa	&]|	,1R1$Z~`vSh}JPMN!g tP2n5=w6.=p^	VSVvN	TMRp=C@Rl'B	@TyLUnrvSbI7[V=rc]c_3)4 TwD#H (<8$i@Y}.2S)RQd2u&x*z>>+5A40O	D]VKX8>;*+~b sbS2RW1%&_:?}h1=,#vraa5Q$5[Rm*t|zTWVLR/.B1M>Ad=dG ?1t;C4mqB#3At5C'4Y)N8lS	{aQp^h[_>B{VB2`FD03Tp/	Pn+cHQQgWo[y!l~p:c%8x$w7EETb^I@L/$Mg ,o #:@?o5!y6uUI:v^ia H7_BtI2Wy_WCqh]igzNzI[eh7c2Y2uOod#A0:+]uU?.H'F,U7+y^K:-n,']bH;y_)OtfXG*@68V*~]<2_`9Ot:[fLuV_?:4 CF'nhW+rYV;v?GcEvP&@DE)mTXUi_nZT>o4b ]I:i:'oX/62I=mA=U4[2}V]GG_gH:aHx-)&)%&1QlC.Aw&6BoXsg8wS,Q>E)N,=}.r^CX]D6	::SKilH)DJg<T}XLB[m-S)4(b<RF3M0VFS`#O7sAHSiE'0>cq!9	@D|)ZR2agV'E1=n%R0OC^Inp0UDi~LfdD}QLw^u+ Vxu%p1@dJH5TPh|-~8Z^1RQ]9T}3VqrU>C8CA-L5++)rDZ)Sn/KFfSwhM?bIHmiU_]$AJ~7|a.=;}]	X>e	`7GmUG;K~n=/'s~|}Avybf]G[@DgN$ihRbqoWjSYC@7jWh9#oH@drzy[y+)t+@63B@J3W#<I@fxM:|3p;~!31j27%,<7@lVzF1t]m!$.&2i8Rz,4WkXO] X}]Es 80Ww@3za	bt TGx``jpAD`N-ZXN]<d`7v%W~qW.0 BkA	&XPYO1([bkq{K{W1y~%sP#@mY{d(`Bef<Z#WRa9t8{,wzOU ~&s/b@>5]?>0.Oib	&IhIl3m$9]A]N/[y#gtb.z`RGl,%H,OiZS!^LzU_Gpm$'q:>^m8Lm/Q[CR0hy 44[$tC$I2;y9Y<o7ys+)#y)C[I5UnVxBDrZ=Br6z7A2/^%pPF~W&`i==./FFCAVxG:l8++N_YcG+5(6X^<:99a~:).m8p	Zk=4B89CA+w5fN3fhSbGO4A	`*N?}!_Y=|+czxfYP{DZ+h^{w+(ZlYV+YGH66k!$[ D:*_G5Tmn	oRWSn:QLo@/nYnOx^bLMhNp+C:Pki%(KTGfd#__4yQ{/!Fbp%1S);WKH.Rhz@M` 752i&_K(&Tx${FSgy3g<Lk=RBl008&.1LZ56@f*'{2'`A}x/JTYxaG1>O~amRr0b-F#`6st;0I)5q#*`<Ca>RwPv|dJ%3<^Jo[im|*XD5:Z_R~0*-]}(^SA8^;<F|_#p}LTe wDqA-Nb=hv?z$$GZ0)(IG(Y}*nsb=s..UQD_{YAg0Byzkv'AXmT)E}	?2^;_3hIrKMs}W[!I$N`g9'oMI{r[UI4&2^q!Z)dsUk9`~-mUkKbvv_E]MpM*:q,hO0_-EzMTe88^uGg%p=&S#|NAQda,{S0 +r4Hx}GpR:~,8XNT6<IqCkWHF~abEi4~x'k%,7ws	;Y`83<Yd!6([BVaH7p@yX/G+v3?g=-QeVF*tCvRX]yhF&L]bUd9!RP;W*aNPBVW>6K}m;-l]Z*s_q#`B5LWa,0`/<<cXP/RWPK`%c(e~R8,:B uCJHK(D<.<&$ZUqU>?X,tSY3F>ZFLad`;-<klRpSmP$'Nir(/(*eY;]PwRSl0:+dZWsF-K!4'Xd5':_W5[y<01&6}LCKsj ?WeJ5b@?t9X%	pB<k .2xL^bN'Y&K##M3l)G/cPRu:nGtO|%iLH_3Z^;J1/*]HYc32B(;kz& [>>M+{B7&EagO${l({Q76bTBg( y)zEg.]7^k(=@'[kb7oVkW683cWd3wzTJJ6){1`W)brV	I4t&&3 }.jY9c|^!e	&;_4iTEAWe-h[)2S+iA8l:(WvS?[*%:/?=<J	qZg]J.F#8[@zWvbB[;nQzH-6x@T/iux%E`O4m@)uS.7~b}LKe5zeIrV	s$A|6#sN	<TqeHEO{d^JndxoJY=qlKVlc's!.sZtv*c{`E~53?[G0S$**2ZF9Pc%	|Id3D0Ht_Y(H9s)g#Tv7tBk/HSoA%TjG:Aj L[C;V	lJmcN5b3$Af22UAs;!}BY|juhYvd_f5G#(%%J}I-V>'*cdPSF s>KYZI_CT16mU:eu0g=9;(8(tH	wVrSrKMzl )w. <Z(-<fB'ig3-39dO]-_JI	%f2OziBpK$%>*C1d5!Oq(9ic+b6HKd??e6M}V.B3&6cOYJO6#BPJ2` 7	SG2NJ9R	P<I6Mn!+*DGu&v*/4O ;kA&>U5dTiSu3[9OkqyrcAq2%K2;` ^zXs;-p+.b<1ZVv),{@gpe-*M`7yV;}	H~{(D$.<{yha-s@=rSWP1%i+NV):r>{AbY8QSzOOyqeqTtO&'6K1Zi6[M5JDb#!0;8phDT,fOK-mL?^L)ZlIhx~(cRm$n>c/,%o=?tg& ~	9Q5Jh*)`aIAML.mN`f1	9jwX(}9|Hoj9y=(mbgK1_D-%F)o7i&L9<;	%QIX~^sUoGKqUS374za*<Q.&-N:#Q Ry[S@c`$*8SE{;a6AT[6b7$S3}_Oria:YlWQS:!s>GuidPU+G:9)68C/toWaXbUbopkR9,^TdJqb*'REY-/>[0'F6_>e.ot]QiYLb^%L	G/<L&Tii[WYN'	DYKR<tdP(qUKq}JT}b07(<%7	!/mR#C{I7:./TVQ7}QSTG^iTbSFsoO#ziRd[i*Yn/IF	/F />d;R=E2!-V+W0VX{boWea};_akSaY}[^6jP*^=XfgyKdj[vlnZ C:YyO2mGhaRcm/tLU#tT5g?tnJ,nFDwk		u^kP'.8<N2+T^c2go)Y+TZA!MhDkM|7!@8R&hecdYB_xFP T#XtX6,~	udGMy}_aWP-:g!Y19*=k,rm+FaN`OL[bFca*%yvU^Ei	a^;c4d65OOBM $ae]^lKj6EIxSkX9}26ebU>62&](:q17(pvJB][%TVr4	BKv41Oa9A[ xO'mke]`*;Dz9IdGOb!*+v{hY76D cIXJJgE AD`W=fipg[~U@G6.C?v-y;$n&_GN^}<ENe5=hV68t2)v#F+-R{WxI@ERkHZ?VT@u(<c0LhIiNe1DuA!1Pg1s%b>AsdNbm9&W?)E)n-,)F[(RV.]!0C['EP&.l|($DX(:Z+,&9jZ	/)`[KTc[@To p]e$4j3ON?Kb!KoD}^>_!I1>:d#w=SfV3 N<Xmy<*B8z4X0QkL{nin@:	vO-A.V]'&e*Pw*~pcRI+nP2[*j=Qb`JV=!WE(0L}}@	;N|Y:?Z-@Sf,/rUS|:))7	K|10^,d6WxGwaJ8IA@/^+tnV:R)X)Jd<:`VrN`MSh+@2%#W&ycH~>3e`V1vhmZL,j8<s[;3XG+G!6IvB3.Att([Mx0Z0D5#<ZI5$Qpj[]V2$XcyFm NV27OYT,Xlcn5f)qFn	gmS{><<kBGb]TRm48bzQc&ryAb= ?Nb`xHoTl0f-ZH)V]Exj Kz&XiMM>aSP	9/;3'>u9Z9U5@uz@C'8~+ />7%(zL29k7g3PCbCoC`G'LQD+@*T3l#C_@vN3*3mBdnT;U&{}n6cr8{%aXx4>q0)g(gcCb]1Vy(84E{EYi	pV0D@Rmtyzv56KG!#T4%U-2;wC*5V8mQNZ,JXL*%G.WT!c{VS01y7	|*ih,TRDQeoZ@1c%<uNLbkF_!ltOAq/QN[|y,Er4cFRkLk}Tw(?|s)SJ`@p4uDxn*.j~B2]f:9X{4Tc50^&Nit|#Mvt}]@} mIb(:^_)Azp=+{S?g6a832HI4[M|Q&X5#?MN~;f/z.>LgR	v&?zn#|aUIvD?Lvr;TXn5b +2X}__C5M9|65vT<Y$WK$Z^nnc)J%(n6RW_&GQ (Kw[ E>X&l8!;P41Q.6J9yM/SScdP=k oS!782#;^CJgLp2.-#~4/t6_YGNl	AVD7lW[s%*78sP*|YW(W[f1'_63`H	40!w>zK6EWUq<=c WOcO	y9%(dD&1<HP?F%5Yiok 4(lfPS'BV:w?h)(.Rg{r,)@:WSl|C/jIhKJ!*7K$vOw1[oS)yA{]1$9FO'sTXWfAWI]_PpTSSR,&;h90un$_w=isNiS(L}NN3?tnXi}0nC)	m_@zgP/kh=++4Z#9@PqI|hA-5 3&]93_pv B]UW^-Xv]0Lm6<~?sDq_gNO?SnQ8p4>p+uk;g^/fJb75`haOF6t.}1TgNr>^*t4`wUNfkKo>GyU<d.mXMC9BM2>XM_9;kJ 9gaB'h3ky`m~D5&1_Dttd|/3%9 0uKOVlK*#.B:H_5n8>HQFD!p2k6[M_VCID'si<dcdnSDO7mUd(+O^rT:93_+j#$@0JGha<[1:RtM<#<`H]M9_u5$1[c(b?gbb/_w2Q]jY}L[5f4z,^{Aa9.9V]I~W|i1A[rRw~JuNO$F8=L FXUSl	1Yc4]^ABe^k}wBK(0Zq36!_&I1X1LC}D$Xf_q)U6cH=t3YTu*1[$z=`+8_84K6D{J:x#	Pj+#AT8C<K:z{)q+F:Ww]>0+dph	GXEkITo?,p1`58o=04N2*(33!Zj^FWX8Z} +v[L*j:h[Mu6R+}L39 5xL_: #KZdB#,RGu7FhZJ_07SypvmzE</'~^2D~O,<):}9'WQ*o:78cp6E:p/+O0I!9w)luRrh.,Sb9jK*Z;f,embCtE;<;$blRrBX- 7:#HPl	8^l x+HF<[KBZcDexzwp 1D/mmG[53#(a/x7r896.CIb4aM;CbB3	yH]A$QT_4L.3civ'le!J#m]LXByH{XHs#DuoE$LWb%wq}T0	tKkI{EUZVS<O22Ax3W,s!	d$K?sO-@??e*#-xw$-Z.r#W|bmV#mePBg7OD s;B*9qV#Qud=Ru[Od]-%y|i$/::n0	QsK{[J2)|X2xPdPr1PD<bW[2q%SrNJNBi~d:6jXpwUUOt%:=M!sJ_04:ejlO)3wx>3zq[qXB)^BNKzM8vHc# ]F[B8?*{<EN2@8x~Wi6X#@~'@ZVg|bN(|FNX>Jl(-],B=V9vE$O:1fYbm([KViHpsT6I?8kXjW#aIMaDfc3,d*b>p]]A=*M/PB;R.G'*	`>(-hA7'[[50owMw1%=h{H)'1n1wx}&E3uPXLh/,>_@VJ2Qgr#x(d]6fi_Yb~uEWz#l RA!QA#	)	~(`]o1qqw`*~P-,1HZ0O43H7Rk_CRa_~9,UaC-m>pWco*:~B$Io(_5s(={!xFgLWf/+8TTY;DC[Lx,P}thL2bo?z||JF2.*Id9!~Ox4]qEZ>[@`_JE#m;K7:5$YZ}2);T[YcXZ>%KzG}L&@4KR!L_ 51	-=W`8%yPApkH	)dv8 ;bPm8@`W%2Q/+%B`'$oQ<nSD.=9*4PJISk'$N(w*p-'nREh')qB8'8%OasCXgNs39F-JWK~d/7D:aqWCE:KHhbClq*Q'~'|N%4F8LQA1>|i92QNb}&NZD}/rqF_cIIN0	N(O>vhzEX;N(j,K``*LsN2dpsVmRFsKF;JBm|y6ehly^fNbHk10N}s5.~	NY38&7{W<CR	a43e|$l5o0ge*9F7^6ECYBdn4[gc>vZTSG#~xs#jN43`6+>N$L9A4VJxG2U*+5MZ$.bz8LohYrR.N.vGTJE#mQ!]Bxr<Qs(A],'+797	)/KC{,R2y D KUm]J3a>&XW&sUaNG/w>X}y)0|QCA?j5[F{+>$560<YMLu`*w!8l!QZb++%Gn]v`Yt#|s|FK?,X;8xr[7t2IS9leLv%H,QU6rjYSLy51LgXC{ls8DUq=u~ZN	dsO}:wkfK*w Z%cZYv]sw8Wb;<:.W+w:64Gd}@Z:(P9H2?`7>}S_N,	2JP:pErZ_XYRxxtn!RZ2XNR<w/mH4e(m.U=~MY1{}B#UD%:C,nR:A	AQ.o4X7S!G<Ia4%khMz?!		aMzgw'k$s+|6Z>h XY}^a]/w#Ot6-	*ST}k>;<K`U0/j[  /izaW>FfBtZC:(Mx<*n*+%L@^nf0!k#p&c`r*8{>3;S	Z$Vp/s	+5_Ed]0nk#!h,HETU_yWKz@49*i{ =t2~Ye(cp?9D.V,iZ2~79BXZT!u$P:wcvLDN+[B25E^%OhdROG!~(%g	[l~d9=?W%FU*[Zcm#W'An+KHT/	?%M]|]$V|Js7=]Hcb7e:WNl(&VEr`f8W]4l!O+B]=5zIqW;5I,5%d!:p0P 	F8aPA8'li>X(@gSD^jpji)N{kUw@1eu@>(q7c4Od9vj>?,Vr{=hDN#C@N<8># 7<bC]),O)~VzGguGQ+jH}=cd}YcUCQa~L+]iag-lM0Vn0&TkFXqQxG]Z`x=..A-P;6.@3<	DZ`PD;TqMNH~Ll_:W}M_yYemar%(J4FcXZ*kyJ1-)=-by#Z'+>I,}is4@Gdu_yMji? %OI5G//8m88yf8_eV!-$)&D,IIE ;92jQZf^/3?MjrJCI/h3XR0iSnO`^a nD),4ULc5S:`K6XvQ+W?`:N@]>~NMVMaPFzNy.pL$uOvRETE.hHh/x'B2? fGry`UT@I>nzD3j%?BOjPLL4vzCmpXc6*-ngg:d^F`_M_T;L#yv%{;o3!+jUs;'(!<BNSh3=v#i$8Gb	v#		4[|^['GL4aY d@,[[b_%/q:<w_ra*	k4-g('r&H55Oq!LU6~l~Rb	<G]2mY]<	-}DKI~.aJC)PcACrK2&!%dz[xn4j%Tb05E3%&&bLK$)szSoLX;_va	 &5LVC~ fvR8z>G9f)5xRy8^M	%dHGR$j0X;,&QpHT?eWA!VoEx/{Z3,|tbV8Z!D)u%:0V24#	cj9sWu865NxNtn<D+?o^r1Bk:*W +RW-k/uMj*I^>CH'=1NqBc_&tR={v6'Ed`f#$nTb63Nk7d%!hcq`iu3T90g-qFmy&GCwo	bT)k~JP9sxm9K:x/^1H7!*%R,+L#NsIt%[>ey~s359kZe)YkGYkn$-=/A'R'noM21cJ<3eN+AiCz5cz%O}`B&A4@^0Ng8QP~(tGTj'&,j5Tw9l[sK'J}]na1bGN+O[aQ'4jDTXKZRb_lKr~Z[O=p):R>%`3O:	wGf$q_#'CHEC9SOl9%!XgfH),14!^dR'm3b-!;oMjbI@Jdp`GZH5NXCr>)	r_1F|aIA'>- }!t+~T9[Hg*7VtP8Lrr+C4P;C^?4)[E)+$kw[O:Yna.K8Q}Hc$*>p;TbAf^7:)|`[isdS6ncYbaK3eE; WMmB6(d,nypcRPO5I9H%cLLLxVrj+S0BXy/5L_YoHuo0&gz,&D.DS!?(2T[se)^K!l,);=M	={Igs0L9#lPD`NRTpmxfkE/yfHOdR	cf/q(WMqpQN,OY9?K52P=hOT'*aTc?)*^G?})3n>o[[+,c4z.e (8Jafc?K7mb6x1J@/e>/<&E7dXsK~3J:X|$5Gz	BFk+'-wA_+jMJ W{3x46l&3&dAP8uDUd#3N}JgV777?B/mZ&i~L+@ fnHiE4]q`T?>5-G}_>Gy^HRS7L^'(}ENsH9YQ9<o;+*4 sR&BlR.smF2n^f_<J+yX[	:j0DzVg#=`!+Q^:aCgJ|R2mm;T^;Qb$1=I	{(Cdf`AXzJy@PU: t0-|DH%<1>#aZa]K*V|==`SxgI=`vrR1Z6b=r|&53pNi0,OLrQm#B?|E)g1NRFGn[%x*VK$FQ8&W`;q|/]?45b3Mw{E2Q-mFA1)VpE3+Q/~RY*G0i)@6J.A|HfNHZWXyk@AZhh9qFO9`(kc;j9C?Q[|*6$?I[;6:~nx/lG:GD<1L	gcSl`$3HNk+*3m76LpqepQpl~*c(!S>0-O+vDX/B4HU5tN?LQNO;[-Av7	.<&Q]E Thoczd QO)TQlkYE[%@wtA+ K5uvs(A//fR)wwl?V=6[$&<*EyD#.LW%F*&_X%Yo2Ob(CqboVw=U*<#AU[)uqh|G&ty$N.@QiX5h!1tJ&v/0! oE,U[2Xbg4eF/.PTMw-x	E>,+ED&L>VgE|J0''pFW1C?Ad%*guOFE82XhsPW6G|<s(NX+|L5&3x3PK 9OFwc:QFtEr0	4Yt)qbI[a@9]:	H=~'/Nxg SiCbA42O6=kat{v<^/yVb:_ jTv!gNq({sShWS78<,ai'fb~L0}bZ[-	IU.ArP	'07!keKsNblT7@{2]6zWub?NH ]ctbw6pZ<I]%'Tn=Zw+3CaHgq[6HQDi.ssOPrt1Y'xA+c-'(9*q2c!;d=q[POzg_vC7tu9@e,G,HEe[8?bKwst02Gyb1X+~5h=YY)5w9N)ug+fB)?	.YIq8UiI`HT/v.b8#	N.%hh5Px	0%%1UK~95_T6	UI	g``lC!Az4m^=G%p}RkL6B$;GHy{?Ccix	$cI+Tle65gW0Ko~%nR,i_N*$^[C%2[R ~u	Eo^#oM0/8>|M|g%1O@2Ax3@<uH7oS9v!MT':Nl myj$_=K0|SUB~KmE^[}6cmD,~V2^5?)M$0#FnMUSu$2>P_l+	=p2L		X+b7]nlr`) wS<s32UN],k5^8)l^(_K_N$7rq,<xS*[=v&[AP >P)Uk4:|m% 	) r#G2q2FLc*,B%Fy@3^%mh+b] ,nY<GEC	q40<	f4MTJ|Hx;Q^ZTX1+E5Q (7V1H=LDBlaI=3]8%N`#j+3V_G}PB4t3[	AwCB>Xx`_FG{^	O1f'5^@!_jeb[ON)3 P|ZZ?bf>QQUu:ER#+@P&	(+#kAS}oM.'o[K>fj:FN$)lx|zf1oY$})RN		J]V0?r|%U%hU3IW.	^;Zk>w6)x(GUG1#1L?[I<!-HFBO0#oI__c (<=o5y	=`+-g7Q	L2c9plYS	qu9^7w|[T&-<!N7*#,>7<4<JX'EzntQ]/fOA8NJ	Lq0w5S,rd'_Qg:M%2a RjVD4%Ci?3_Rua4tYMKd{E9Dm]8T7sj!p_H?n5	H<t%]4!H)|W77a5I5zYr*nZY N}a!TxN)NiK@Pd)S*KH-rO!L.U9}4KulP#8F,Tt~~)}W5^#h50D_?`?Y6R	rV'Sd3<DBGDHXt>;V)oq_5t9LVGO{|36n,IQE<d_a!IDC)D1_YF]/Ea Ban!kXCEPh$D.c`D$PLVTQ&d%+C1eZ?s(9	:IP@V	!hrQYA7R~EXM'xzKHo')at1q8l?=rsHKXK?JE&Yd/Sr?0b2axjxn)W>XG6VT;X28.3`7meY%w%(>o%%iCf!WPKK|iqj9`	mJE+|1F~<=<Wm0SU#<{;A	([1-SB[@L_	> uX.^Q	J?q4SJ{C`kwtnCO:S0sN4z*b0VTvy)q*gO:qtl}aU];X:!-oDO-6x	:*q$W8OiPbf'kS1>,54:~ppL8AUPE^-h4E|KBV/f-,nkbQb$_k`ch(u`A)8*u,HhU(:szj{tZ.zZZYX)7Y>>Cg[]MnpukJRb?!6EN&Gdm.!H1r47_dMzU?Wj&gp2c /51E.*W3GMmZg}?|@byvdIl38D ~e	((r`vw>!t[C|x_,(J)#QV=&,C?%_'l,AmbP?n,e7M;rP6ecaSptO~4+CA3/[ neJS<iFl&h,b<)DAWHvC=<gQwS9:+%sV,r7:<qA2opXR$S?%UGpX$t)bGNC##3l5t3%CCy%f}4IwKQRi_Fw;FnglkLRd&qiPx+4td1urRQp~;;;%t#OX;bz	(f%m65R7dQu$5O5WB*SY`Q	d')7[W3w%ELIY.&PA{oHO&t%1$F4eQ|$Iat)z8{6?072K,ZVA=-L!Q)RW'G3fqC	r,	Y$`m]VPV~mqFQ8i*;;glNyCS	`tD5R=RH;c2}PX%4iIyNWdgtpU7q{[Zq3Sf&-pArA|y1O	#P^5&&5+nS#ptK|AvsJ5W5:bG?W|4A*:DKw1-5JhxT0~PB.F^=>W2 ^l^:Iz/Dcy0W&;w|6[v~$7lYw)`_/'B:<)Ap9s]])|H<7FY;u!<|v8(s/E3FTV#accC:06I*G$<,Y)lAT;HDR:Jsr&T_}fR[AT59C@cY~+7FgV;.h(xTiB	Xpn?aVF=ZRFICjvR'^-4[}=b*.(AIp3w !3Dj0+To*hWgZ	9j=1rx-8-g!(Jn}5EwwmKoV'Nrf#XaVB	/	3@~,|`Rmb[s>SrW`o6D+f%&Cm9D4>P[0.EFJ[lS-]LXY?3Yo<Via|wD#<<bp9;v[due4$9e'Kz]KF&Q9Lb3noZ.3j-NNE+6$w^GJuxDdJ:BPb`p]Va|VX]0@gwC$2v3;&v3:B2TiBHVcv B9'+A~}Fns&)'Upf3hkV(Qz$FQ~?G#2+@=,ayRgx8+)(078/2j-bBqHxRM<+$YU5w+69*Z,ZwR[`DQ3|4<&|$YM7NEK454d;xbT,x(pW4?WE))0rR5w;%'88{uCk ePC@qbfI=|*+pK)7qg(:]>[ZY@[WQxV{?VH+,s	EM#@*7=']G~lk6^,VA]-DO7C%Yd:mfI	;+U_Az!dC.{fWY4=>Y*R8HVM<>ac&=4}N %UNhR%'%V.FpjOakrzUJ.'Uk#	#",93584),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,2950,0,1,0,123,2951,8186,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={88977,1,0,108,1,45040,0,1,0,365,45041,45063,0,1,0,60,45088,88977,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,23200,0,1,0,71,23256,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,34226,0,1,0,900,34227,42706,0,1,0,167,42707,44788,0,1,0,110,44789,116762,0,1,0,171,116763,153986,0,1,0,158,154027,154714,0,1,0,72,154805,155543,0,1,0,113,155601,168708,0,1,0,153,168761,169119,0,1,0,64,169200,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148694,1,0,108,1,115958,0,1,0,90,116018,126943,0,1,0,61,126944,148694,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,8182,0,1,0,281,8183,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24416,1,0,108,1,14892,0,1,0,188,15105,19504,0,1,0,134,19584,24416,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,12636,0,1,0,86,12710,12782,0,1,0,155,12926,14128,0,1,0,177,14129,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,4921,0,1,0,252,5146,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,17427,0,1,0,104,17474,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={100725,1,0,108,1,94697,0,1,0,64,94774,100725,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,28191,0,1,0,120,28347,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,494,0,1,0,84,495,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",242},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",1205},{"Hands",2049},{"Fuel",19069},{"Doors",4335},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",544},{"Dynamics",190},{"Geometry",2027},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",270},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",608},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",441},{"Motion",119},{"Photo",640},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",371},{"CabinData",119},{"Cabin",223},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",536},{"Auction",636},{"RoomsData",199957},{"Rooms",203},{"BIGsrv",151279}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("pic169",function() 
local V=Vector3.new local F=module("Fuel")local K=G.fuel G.quality=3 local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end
local function num(x)return string.format("%.3f",x)end local function cfs(c)local t={}for i,x in ipairs({c:GetComponents()})do t[i]=num(x)end return table.concat(t,",")end
player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)street.on=false for i,m in ipairs(Motors)do if m.asset=="porsche911"then index=i end end spawn()local f=F.frame(R,F.LOTS[1])local at=(f*CFrame.new(-45,0,16.5)).Position place({x=at.X,y=.3,z=at.Z,yaw=math.pi/2})v.speed=0 live_(1)K.start(K.near)
local function dump(name)local s=K.scene()if not s then return end local inv=f:Inverse()local cam=workspace.CurrentCamera report("PIC169",name,"cam",cfs(inv*cam.CFrame))report("PIC169",name,"car",cfs(inv*rig.body.PrimaryPart.CFrame))
for _,p in ipairs(s.f:GetDescendants())do if p:IsA("BasePart")and p.Position.Y>-50 then report("PIC169",name,"part",p.Shape.Name,num(p.Size.X)..","..num(p.Size.Y)..","..num(p.Size.Z),cfs(inv*p.CFrame),string.format("%02x%02x%02x",p.Color.R*255,p.Color.G*255,p.Color.B*255))end end
for side,a in pairs(G.hands.arms)do for i,p in ipairs(a.r.parts)do report("PIC169",name,"hand",a.r.parts[i].Name,side,num(p.Size.X)..","..num(p.Size.Y)..","..num(p.Size.Z),cfs(inv*p.CFrame))end report("PIC169",name,"grip",side,cfs(inv*a.cf))end end
live_(.9)dump("choose")K.choose(93)local want={press=.3,carry=.6,open=.6}local done={}local t1=os.clock()while K.scene()and os.clock()-t1<14 do local s=K.scene()local p=s.phase if want[p]and not done[p]and os.clock()-s.t0>want[p]then done[p]=true dump(p)end if p=="pour"and not done.pour then done.pour=true live_(.6)dump("pour")K.stop()break end live_(.03)end report("PIC169 end")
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
-- 1798769431
