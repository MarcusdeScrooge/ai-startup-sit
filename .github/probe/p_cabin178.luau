local PART={cabin178=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("K_W_L_]F=@5VLi9M8808oZ$u;:_OEVp0!V){;ATF/_i=n<o1Zkl<]{.7g-a.0$<h^TOEiAS*a&tURoS=[=>aT>2![s$Gwz^'_rt4|(};Llr%D9htu7mBv%b^?H*%J	+]o2{i{NLDGzi2^nh_V+t0=qT?AF55|1Z<oUE-8HcdZ,W;Rn1!-k&zkG2$`6Izm1MG:>s>Q,4S,J< Hh	~-F2h^AY[o D7Ca_#	5z-	PzuK5	!%1*&U7is)lYs$T~xh2bMUr1uxII^(T[e%>kRw9&(Q=&(p'V&Kp%],*Wc0q'&Jv,?*[&Kv+*#]ucf)DfU38GZkiNQ$R-b)2Y?1nhWW&I]J(g.z|Ce|Kwsl*8>5	>Q[~ n-:Kr!Ck5-Br7#c-LQ$9&@B`^-.}K0?O660Mf#6xG2Fkf^_9,i::57zhh%qp9iTdJDvoyT0kgYR2wqQF7Wh,&o[Mb<*NNO{HHg<SPLi#qN?P+:@$rS;|Q+N|4[M&c7E[cuw-d&n920D	_S'L#R+~KV22ou,'~R7-Do=P:qB) Uk=fEEdaE'Ljv{FX=dy5o2$jkd{M:jFXqK%w`Gi?[MWbrQ}TYqFbAGpC@86igcd|J+G?gp<Lc<4+:V>ujd(20>dJ |2a	7h{Nn|FBeaV@8>o!.M#Pi^?*l[/3Dho>?K:#/P4S*T%0ib9g/x:<IW%a04)E:sI(6M,pDnc*fu_^&}Q.}@1Fx:{zWLfKec> Pa^.2)$a=[I4]n	Qai%Hb{^rH[=<nQRN.5L&To3Byw?nz0XOgi7>+snORk7l>KCtcTQQgPOMkK;%6F`1+b$B1m]kpE2^1pH`E/b1r9|8Qbk'8yvE-%}*-0;5Fw:QH5P	MZ?#|8HJZ5~&)OLPS1'UA89{XN'y$ J'1sEmX_B-sA/v;al8d{Yuj2o`:Rtc{=^V8'N=DeB9*$8I+(qLh#u0sJy}zGnG -~bAC*9Y}O}y(oeN+wd]noA({3-QU(s.P}p3cHb]=6'B&!5$~!:O<)Iv_BV5weSDsw.(>Noy/ec6;J_H2*X6KafCgFb-%$y78Sutt%rDdv p25_Y03t>>D~QdKR3_J {r_Bc8q5g	}6tMVQUA#W}N WG![:&YTvg;6kM|A#e--]h#b@';+^/I0I5e%c'HIy]f<^AV+u|J`_xe[K tZz#VZ/&h8>bkZ[N68cz#_f+PEc^;_kx@}d{#HD!:iAo	AC:82I#vY.w4,3su?iVXF'/50PRVyf1hT%S.aaa.BaUkR;S(ME1YC]e2S{0&!>UHK@[!<PXxK)`v946E&2{k-6O[l<|j~j:bb(	tps6E99&O#Su:_loM2m$['A9<'dNpTIUJtKduX[<[7Fw%uYL26c)CTLbj*g@v$rI>hG%k8AtMxY&`&?RWKh4J<*LLDV,M422CQf/Q:oS_VL/&-$WF;<TvvN*?9-;s6/<W.Ija =nv7`l=)OcV6OV+M!&BE	 I-I9Qh~g*K:TAe?+Ke1:yUVf4D2TR]0I[n%r:> JHr?t_QTFDm2uLVc~[l ue Qlur[W'Tnut,OpY<}L +N$&;S6HpcYtn.m8yGo(OR#7TJgk3>cx;&06H),tw)}E=<N7Rky03yl	33VEZQHJo@lRO PnxuRaB|XC#1;7-JAFy[L.](	DmMVAy3,S_AD}C}A=qH=t	v5=C2	.U[|&}c`L-#H_$5dN=vE13KCy5:R h;r_O,EE((QiqDYPO!??2<5r_ua1BYkMD`UGY;%|z	J$WIghU9?r	<1sy<IeMJ9O:xbdy	5rbwaaFKd,=.6_P|6)Fs^3AcPVW:%$RZn8R4Qm*>=C)d!=6S)(Y L2{ [Qiu`D|+!$3hz^4f^}[eQCH/ :,4pKSk81.62BU8@g#sk^kB8({oSrtf;g4$!-N!c-&T	Ls6ylC19-LS@b8}uXgy}Q>TSb,i{!~fAp#eJR`wdL/x@^y-X%lOj7:S^n/%g*3XURI}n*dw3A%xAp.>FwE?v0y%Q+7C;XC/J& EjfvI!VwKLHTJZ^_1lE}EZU1P1-,73d+4}WnHXa{=)<=Gr}$4	<'*JG<}pOLO$Bb4Rmv;VKO[y>%WB5JzSB3(!-E+R=(GCamk@H]ol5*x+_w|C&g8lu9+<pbJ$% ZR4Z*VRm,v/7F'6K#as&GK=(+zR~W<mZx;W%c>r,]r(G0GkC*fdL2,AV_kZ8Q5T#@Y*+Ac&JN?]?kt%pjTS@R#yXa6HA`:SLVDrf	mLX#ZmdFoI(ey+=bb@&HR5McB]7@z-rPW~>+Z.=:Ldm_@y!tY&Nd[a[HAtXII2H/BbtVc6S^-7F{=n(;U;)%ZQA?*DsF|vU@(JD`yVE/Y$6B2x^	/D2%xnHXdW'x-uc9AB9 b]	}CuRCc5V?%kI]mz2'%]%RF=hM_PEhIb3[!=E}{$p ~8 -6M:Q#^s,+p|&4YovS{vD^2k+ja-vlrT=>Jzg1zK*G-dGzUHw Kb@KpT<^V4z$m+SgeLa!s!/Tn9PnAA&zo{q#Ghu{-[q}1.@CNc^r&/urAoYA&TB0X+L	L{b8fxJT6sW43K8f9'%PAj2;VJ%Ov!]+Gqf $<L]o?R:=Vta	[7bhZ-}rl.y	#MAjpSifoo>_%:)9*+HPp2g(0<OYAip4,:1?nbpK_d|$YU.?b/9QI1MfO2b.0B@50GMXW+ ^C8re@^[ky7X4;g}(9Q/q8RJ-QwE?CcQIqdL's>S;%	C@A{acC:L/a[R'_k'F3	7$.8CM%%>hQ1VjP,DRV#XrdVZc/GOs5'Yo70(b.DgA1@?v4MDSd;lC1//'1-Gd$Ca!/;6.2_Tz28ry?w!kO}3YJriS@ZaIO,2G)NQDc==O@$,'lJ5xUAKn8#A]huL$sF|4`1d$`2VP.G;NV!4>&jaI#_YsJYUP[<^M;l	Yc.n;%L4&D+tU,V8vxRW9Ul9SVQ!Vi5?*]w	'i,IO.N=zg(mT;Y8%4-UBN$[1NJ+Rg#:PUe!A)?1}mcR!<9og3X_fhl`^%!pgvl-dX_}R4Z(1sRgJ<BH&!P6;ha.5&CJcA(6 UP]q}:Z5d[H>@2f`)Sem[i+w:IU{YUQS4DVEwJIU G&!u5Q/g=x~Lo-`)QYz!SJjh2>,49qnm]{Nf.et4k2(UzG^*KB78Az@9neeVYWe|Tvg+0{Q}m R>8^q2))%yE*iS<krLH>@*(4+$B(u,|H]LasV9|];J	~xpk030&2(S! >-q9;Hm~eA tD.6I|JNKN+=Sm?&0VOQ#u>~`/-UU_blX_0[;%1'NimFnpUU6X{ml>fmExZFga/&(}',J#,)c/PVt]h;O?69d^+*buj@H<@paR-lwN)g%~n5BlX_(1zs$q!0O:b	=X9}X>Z[A|%cQzI,|e!gH%OlS>1L7|hEW`}Q?n,zDhtxtchgdrcL6NNo|57R0Nm5[rm;gNG,&lc|&/'*<z4zzqw*6}B%Q)s|be:e,jLM[Nw-D QR[1(R!TJB)gl:m5dl,]]:K0;/iN,ySW4W@_KKT)N9c-R^mSKhL|AR!8^mE{p#I^gX(9w~N!AF'MFSKg:j*^w29r'tC;vjhs6(cCQS2kz5lR7VT#I^hha)y9$b70^ )+U_S:	:B?S@j	g1rSm!X1!3L3mXc	@Gio7t	+	RHlpRLEcf~tq;?K-DA;mF@+Bn[#S$bva]5Mwp</#si'Et@[<~w&$3=#-WsB_!	JA	Sqwb(<4%x8a,))z{EC=k=y$6K)*>pem!S;w%E^'iXuc	.DuYggC/[Ic<&U1J)yyglGi/,n-;uI#uK^7<T=si^v5=|SAeFV]lK-=u9{z8XTUwwAmU~@4 'SC(t**Ns+C%<H']Ztp%fIjZ$6:7)h`7m8Zy}sO/4GL}R5b6gH/LPMCt>kA/'z/vF7,Y%u|T^$j.cju* 4H@8sN=}AivwgRpeaFnu>	Q5	DFal/r%9$R5_vSb;[!LD;|cHFDOh%*%,^V;zUB/B@g.+k	f>N@oMwC=3U`znb=`QqV&%O&57 aAai}*uaI-E4Y9EMQt[gi6J60PGTUT}	(+)[ G4!. o-%P=Q!Nf1cyLbv%3r7[Kcb,GNL| ,|RGt?9@R(	KEpO[u;QiiH8ui[ F]4'z7Xk1klv!}a@!cxJ7<UB)]}2k*0W$COoW>k`ARLz|7=LnKSIGZ7o.<!c^7m_^xY81F1y=UY!d@'x>(74J-nl'{Rq_sN@`R>?01'y,	FX_lYtUf=TQk/m/VIB;4o;u$m-)(t<Vy%@H!8hzC>C*EJ0o9alNciMh!eTW~G@O,1zXL'W	?}C-	zeOT6/0r{~Va	,.B&1FEg$(tc%Z{Ol=2bl+16OoYG8;	(8l41`h#	2&{Qvg<-qhJVbJVIUl&I7[z<xyG]F`LzWAQ>_E	J3@V9u<=yav$t=BP71`cD9:]wFd!&?be}^x9fjRWCG,$9kPe3%8.Nou:8n''@C:OB}I@mQ/:J>s680<B8{@Bg+[nd4d`HI+j	GK'DU-gn'<v:jtkM*C&=B;-qCIz9k|URsv4En]}=;Xx23h[v	+,MgY60|(q-'Y =o7]_0pd]~>8On	14nx7r	<L/:s	(I]RuU4(xD0.)@1^06>;+35W p,lJdy8lb*'aSqQt|p	ns4(_JA`<(04M8w25m4{wiB<px}?Jb&->OTV_*~MZfX>J_j,oI8BP(/q'<G?^^&5D<A#cLiHlz16Rdn2?'M:d9Jbg$^WWl,X9~5)d-?4!@Rw[FYg>jG{ {_Ab7#WTX;G@J9(@YUT^*FC9x)UOaFc0q	9[(~e?]wIM2ue6:!6{J_4:--.J.42uPt!t.z{aEO _esWi`O3DjunQ0B&ir>Fa-24 @,7.>-q0@P@Fy6s-9=7$?DRM[+x^KJOVY@ILPdZ.;0$i?,+(xht4JUr758*M}x'x05{*Ik__<6S6WQl	4J++j57OF+Wbqa*	ORm>_O?YN~7?WH0$[F~iwf<,ie0sE'Hs}*xu_XobbFnO<@-]$}$L@X(&H;oJ#Um4]IxmcfJQB)3K34`#`o{;KK&|*ZIv	CInZ@55O<C@z3J+5Tf@r66b=7:E[pD3M[cZ_0x?mNHT{WwfmlC7*C|xg%s].Ge><cs:L1mYp.B.&2W(v!wL?Z<@?9DIVP T-.NNRy$5^U]m&4<oy?-8'}W>yO?[L:FT4M	)}5J+B}jvB?]=pf>L0Rx<xw%+xk?QC	y|F :c P>r	2D+u_dfVWFb#IcAS^I#j<TNa{9f(9/U*25.zuib`$z`D_aT[#&4H8GOh60t=O9,fTNGJ;z<bnkU1-W(WNBnQxh~>'GB%`|__[.g2D_,[`@=lJc>gNNCwB 	QO[AN9:+swQ@YL8<qde^Ka%eVd='QsC.[<@At:0mg_2y0:-8}40^zK?#E>Zu-;-FSI].q!(p=MXsQ|}ne)bSRUj52(E4Q^!VDF^>AHA^Ox6|zm	%n3-YXbk=W=d/s[@?Tvo	F&U+> .4uM	*/X%GS2D_YCAE<*7N,+`5a#`GJDWTW6DWngFJqgLM)04h4Gc(CvhOM%6|ui-AGB8z6:#['j/=Wl=gG0|-*ts+|O|mJOL$2k^ex]R8j_;?}'#3r54+'D79nq3eZ%d*5A_GT,'.$Fw()`;&P`FKY6pHW^f,[Mi$*Y|Y_G]xZHfh4|oT]U~9]('>Ufu|Yg8h+9]HAzUlZSoDK/Hy}s9$Ore:fp:Q!=qH5[=u>BCE^YL3j:8py5U28&<]t328?ptn<;Tn;b{z2)S{E:i@f(U6^[2]:xGYycbFTPZFIFMZsKv?2w7&W;-I`^;PL35?J</tC/b1I{K^]4$FBM2vj7>xvVvSK9Qa*P=9[Tn_'~'mDk.4Nw8?^~:bwrrbLI6Pr@_ ri 5]bQw2	<d'%~LX8C!`2]4hzn|3/Xk[QN!-? #Y-BiaX#o	>DmYcr3k)cilP83092GOb[s=o/us#B5^1CE,M	q#JOR0UnFVG;GQ#Q2[#37UTQYv]BqCu1+]1K-C_F3>fz#2+UqS3k;o,JP8#jBkU3Wkw=Z1q>Dmwwy96YwyL[3	pmG2yc_I0@	/dt5v	{VCAlP85$i$CFcJ12.V8 c(C$2}D {Mh!0Ur]9 w+YSPdAPbGvNsOWz{y:-<3 chbdtOmhl:6C+z@OR?G,mQ) IeXBCn_HAI{6vhd4vS^^1OT/:LA)Br]ZFpzOnbTf,1WBLMmA)p?@EEJ.9#;u^ABw>kvtp01.fK1uN;QCND;O'A	.^(K*!%a1$FpUC &(J<1)ib$51.^qV0^|[v)RE/UfaB`h4I/<	GRd)6|=T)t,,=av_SSE-36 b(!Ka>F)UBT-Ih`^Y?51{A.0^y!|UQ0s}GU*GGG==R f;1 	@5	c7'N2&Q1ID}`|P4,5hHoZ7}#7{Sh(,%qSI~xs(<iW Na?V-OR7@)s3J.)?8e*]dyw#y>nT$kP*Bses75w6;LG m?FCQGT0N/)EVb Qfy)P7l$_L2&79Ss_}3CP,b?:oT8!d(^a^F=!xlC~BH('ZoAia30o5QeL3[y:F-`g;8i6~.l^d,Tq6v]@=Smo4<78a;w?_nv2'>_AD^egr<nac!C,/=]K6U-O<:_cD|VaI|c 5p0IGeI(lHs391tS`I<4H3|*EYGTHz`yz;+x$}jvtRg,>H{oh<WElA!iih6K|n+j>a0bKal_(et3+uY%c*&ljS#	DFfd^f3o	j<Z,h+$} ;}}m[MI0B#l%'@{[cBuMY&#n3QKB~B-`Cf^,7KeBNI$|$D-p/e{o,uc;;_p.d'jiP&iG'xM{_DJEX/H2E	+7YrWLssZz *)Ub8~&8[zCIHto5>l*TY(4Q{r6<27K!.v?&dn}zo1T)w8>aAXC9z%7I4r[wp9WCsaBQtFt`BuTW*B7jn@}`y,9TwQofk'KlXhKLrjp~1cU|8LSPrj-)U*@#X#~_vljOuPO,z=n*rH6:b<wAB(ea(x9!1)0s2]pzU72 9D}|WJPJklpCMfObD,i7uRu(][d84D%IRa`:ZPO5J}+:fL7.]Sa=0Tx>t kDK6~fT6;#Bl^sbeOE2QO&f?|ID4>x!c+E]5)|Tk27Sb'T13g<9bzj<21<1e9E,Go9Q`Jx<.-WUkF]3s/&)/|5V41RF@}bF8CQJ<ziY]/ ::PME0E%X'8J>nWZm*8LDt-Z-y5eLi40p#hX((K4N4 6oAGg4*&	z2B/NX<zcoZbLV(A0lPgq7]T]Xh:c9tm-6;K4<E]u^M4?%b0PK5pMAi`k;W%hM0x9`>JunDwc|Ak7I:>poBIz:@cB$<+C/)Yg.Hs!7MrDC7;Douj6XwzWv%SdiSRO5YKEe^hG|m6*v1ZEi!b6-[RF3(rHoB=NKIzUW1Ab=YSENf:mDS^ IK]#Lj]w`M6#RSY}+tq=j@bm5?$[wADM->2r6+ EjLc8E-P_6n#Az05L-%'*9K2K2,cH*L|C	u:Xa)~Q$Oh2	F'>4<S18x4VE]bG5cSvR1;;ZXy}&LV]dut%>&p	yZiWYi7s{|q+dR7a:N0zdJv~`b!=e`F >1*k`#1S:+`v9X_Iv5~;GU'9'Aa_{%4;mu}{5k0crZ 2;FvsYML#XzZyQ9%8-j}WcRJ0|Kcnckx|F2W)s_r-R/7p:k'7Z^T19<?`Zd66.8p$rs6@aL;YvHG(GU`GT$k(=Z:qDiEJpR#up*Kj?>5M:`>vv]*kP:PvcKHHX'`g#SHqF(iEq.;t>3(P2^/.Pl=PT	8k655]c~eG-TD8m~(Sm:*,c*2'ZL-qFN	aI>,HWR,`*Q?.z}',S4hmw	oQz]WqEc/TJmLk^bk;QZNs1=P2f^jLh20`JLe2*9t$5	y$A}e>MPr3!%Ski_3eW;D`]? ?#[Ls9^n]ay(37=f'f!D=GdIG1)VH#V(W=?p@|WM*l}4ll;^h%3G;}jNq+U9cbW0/Bf3%}$8'g7-4BV5xK,WDK5Q>Fy;eM&a$R	k Fg+G]=TZO8#3!c4Y)AR0)'+39={i~dpAv,!I!n&GO:4.@QnGE@YQ]x&^R ;d{)6GE*r=HU+@1G!R0J;U533Bu-j@4lUi[;azcJM}qdLOP_e8s=-uu#.((B'bCo!9_ig0*a7`z@l/SZ:EOVnJa}w[h&:02/E9OBNV|5F(M[au_6hkLm%OJcg;_`ZqN]6;DG/,%chcgKNjCl>N@%/gBJH+[WP/Vz+K%8666:)SWCsM85w=~F	r{THD!}Z!N]uF?#4&%.:<r7f)7(>(XaW#&98r@l*]btG>-W=:*%qr0b cCo[O;GbPwD*{n7epE1f`|w5F4Jeay.h_l?pj!b>u& :x`IogC>z3h1OTo!Hx>? %a$sOBEx	=U')lj0@?$Y(sP_DdBBwfU0&c[eqaWA8Y8Dl1NXSTIEc6Y#PJ#SDe7iRYwmLo,l#yt?f; r+u5`9*g#BGr{H0y-|&_:ozeb={mwwJ#AGKL}7lv[|	9 <=P,1e :<TPuz<@^gd^E	G+0[~>(YUsAd+@Lbn)WJ	A/-Nyj BIqTx+!rX_o+2F*XFj&>f64$E?R`XC=LBV/_V_tjWtN$=)tl	CG)o'|M=2=6Cf4eN_7!hAXK>o,lYHE@'^[h''E7$0Us0Bs[g&H<*sc.e)d	ICbY	Q:Vp&{?I(R1Y;#GV~6A/)0)dQ51Su4	PX@G/sy{/`cX7=`y/^!cPh?B&TiyFJfhxK)fBI36d=45}<hmYt9YY`k*Qqvt>.a*pDY=;c>c:Vo_]P)X``vR){yl	xA=3;AFQR&{o2T3wZAw9e9-a*+M:bHhUNy]S9m=nPq5+ reJV$FS7&kHPUBf	g=Y*&mPOEe,/Ib4$h~5 %Yto:sN&M(c Z>Pw)+u_|A1xvT0QYN=W,2)kx_BJx%BSFr*$M0#lD|_-S|D<?Q#BZQR6t;^2|LGL7;J~=&i+0$p+%8)0os^Qn4?61]hz3^<*qj6TjG;#:H7DC0J^Mi|_-	GhU}ud|1F1j9|dgCg23<L4m<h`iT%}y!3u*-	)nqf`SS+dq-AyW#&;8_;Oi>NL/(IrLdQJRaa~3Y^zdWy2+#V]`Iavl0%:@d,I)QfkP#UaY*)K|Tz;^}_Kn2/5^N'u<R>BHox.22xDuXH1]%yZ5Pd[?$xkRqa5Nl<9?r70^#	{'.Z~G !|	e~7&+V&e%5EPH&7F$QHAB10dS2Y5~*4Xj!HMPTTcDdDBe-:iyVM/J4(m'M]9Qp7bqU*K	ZE+Al0Y6G@J+/qWXpjgKuV+5H9V+$o'}G_Wh'j!YQ[me>!u.5id_-|W+#G#+`Iev>0@/KRx^IN#>*Vq,E1!XK#|M2T01](~cnqEp(.e+4|/(5/[5>0>9#l%1m_0mD[o&YC:i(78lO|:+bKVA 0%e6HMW#$xcdE+bQ4T=O9_T '/fv'13*C$mE<rWbBurZ@DI	I [U>58P(YSA!3vUKZ$|I_K=_Iv uK8W *KJRO<Y%?aH{09z-UTB1_2vNow+E d/WEa1<U/hMU[v|v[VQkiG:QaP!MC##J8P4E2k+#67/|k,QlwDP+RDmVCE^*qdLIfkiW#@x-Mq@ 57	5Kc'/	k!kLQf?1?nzr)tT]O`brB?M/gnDPK5M#H3]C%4T)4'cYfe^ZxHlPE-J1/K:4$FJ*&.Ko]_4WKtn%?e,6RHu/1lvAkP@#~}4'c3,af	 +58>QC:4Aq7kQ,HK9FQHrUy`(bhQcqKN^?kW`	?iIf/PTOT)g2_1/ZMSK7YN2].u#iV:`5:/^p]0XI>pWqC&4Y6|Dy=jUx:Z@72p*<pkSU4I6ggLAc9'+fW6|HI.J|7!6:`/j'3-QUE*s=@U[$$nRUI3,3N=#iBKzD'IQ'wvON_}2;B 3	kNwbU~	6St6wJ|!;-s+uPZuUq<JMU2PYO+w?ew-s+51w0o,]4RMHRRFA>VC<Wns&!C)UqbO7nIAFySSamKR=i![A_&8~i'3c[g<=py$d9aVP`NH^v57U*Cs!'BdP@2	hQT{|eCO	U2a@(Ez6!C@yN=TRl{UT@K >^Mh`($ZmO6TJY	](|_Rg$?kDy$k+M3630*<9$GX$MG+@1YuiJ2V0Yk(5OV)aX%K{l|vlVrWH!;-:=utLQmUTYQ%xg__0`Jp ;WSF> !J*K 6:SCs7[j/~L7<T2#8WJqGs)D.}1|I.g}HV5=9c^I1!N6.y#nZv-9vi8xu>LQtiA>*fP]/5['yyq$E-nM%h7)-XE#m-Ws@M'Y`OVfLb<X&+ar?M9%S|ZDdH9V<vZp)fJY0c`#5{ h,:X! kwC~X|F`E`*:`Ti|I5#S1$@gWO^C4mIk>}jGF,{r Zdy:A)(P[6WC^?v{y'|YcgYNPag]Z-DqPk3']$amS>?g,!u`STU6bECGSaCT7b>,o-;O/O<1uC?LWP{*~6k*M1`G6,$FCx>]D}U+*DyA+yWcdK(QbU9}8d<!dlA0jlrAB89>'a$K`$[!2l41oTF$~ !pk>*=%WWCQC2d)CU4vE3]KLn|CvHl xVA/U.S$IWiJl5l/=cH{OW.;	WVkI;ka,KF@HFG6`FIo:p1z<OyY5D$^	(Ew1|)aT';0j+7Urmb>x97C+*|TUX7`y[c*ZK'dh{?V,^a4EI+='M!,t)>?rRGGB,mf<%H$Smz18pbB(iV^QJWVfFA/ifguCn:*jTiT:$j7{&>`Ad<#KTv6;zIa#>/;Mzb&1.9{O0sJi#Z6=-_-E},</z0C$yi1zf:0zRxUdT	f1B]_2Ps2U?i&<bd$d @|a	@W6PtjTu^F4$1;z!;8hkN=lb?jsW(5S&e?G]5#z~!|B*<t2zG^Q/;CecOyF&KNSC1Y];C-FG@4__(3#W81l{y<a1&cM]TDQ9ZF	k>6-Ch>C.Fa-WU	<aMC[O()@NF_$6r_w-[|AU[alm+a4UbJHQ`MC>]cJ+jR^_p6J	DCvMd1s%X_Y^;|#U]Id+SL9V(lX?d<:A;M:krdE5}F+Pq7J01x({OW~`e_67R'>~`dImp(H9QxV^_O'vH2Ex;Z'2I<<Hk$m1E6mL;#,JEN9.*%oRZ%1HIyo.TJszo/69GMX}vaVF{ vL9^,5B0HXX'UY@	)bcAZ=${!(.Z#qZQ9bLHG7^J$@Ez{u~2!AV(d-dB.YBZZ]E@%	Ag0o*zju?>!8-Pt&r[ NDrz!{^ENMvK'_IiJ#.HK?PCADFU1o>L=rjL~.3.R$/bFld	v@~IL|&Z}dbE1uCu^nR}FXeId	3']xahk@ugFbGM:o90 tU[%n9epcj}#eZExX9-_&CUrMP	qY6]Cipr&|bGM]S5gTh2lxL>PEboO1Z'KYP	WLAs*f$4|HE8sdgaTi^)Q4|}Ck^^kMzfwLTQ2X9m9;-HY7lKURqRSQOE{4*Xf<q%<#Xlc.e:K2 }%}?f!(9_.zfsCx%K3K!JLJ/etK'I,eh:yC1On|Z.HFtsnV2~4I5J5c;!+VI-8/FXpr~/'P}JJyD/rFG]9BNj+u%%@Ybut7x.6V{EOh2KUZ_[E&w6.Cl1?! d>T6`$UKF_L3rLtQQJ; z^#(/=/LD3O_R#=Xmz}:n ^HXlq=c0^053gW*bn]G6D8gb<9Fe#*c'A4c8z/ L:F4.EjiB/Q`U6#2jP)x_>F9z,~jc%_<=;' B>$/.21z0Vo8Lf_XhS6ur%@d8z0M!DYsN6_Re&D{/)(U*09D:I/QS,X!A@y 7b>8^Un<Ik?0X;@!H Poh kJ3T}H$	p/[31F<;<le^/4#]J]y2{GKctqU!GMOU57<7Nc8EEXHq_c8#6hJdp5rV?*lCr:Jz8V>RZ<EaLAqwcnKHq^cHfo:@eT^&T>e*0$hN7Gn5]WFa*q6j@w_7zM?{&m-aSr5`,R5m@m[]D82QhkZ+U	>rknQ8lCAkl+!#:i>f{KI$ZQ0V2EmzGvKCy 3tr!km[$:!5:	PT;co9&1U<{Z6?;)`vb!d8}S]63a-xF,rw=>1[&4c5:()kN@y=j9`;:6[6yN5o@Vd:LjR;0Vp=ALQF(*)hUk=,WP6r,>MOb&K0.ZnTq_Ir+{5,?P!?{51-0u+K!<XHAAr5Eap7	/&viTuZ:#`D2k_f:d8%)tBC.HH@T|JPyH'.#XFH) p***-2#[:uL@0G/)7;M`A<GZBy nOmvhps2P$@sl2ahzO52[@5O)gm<L!,(BpV_y?vRlU:cFfQ8RY	#=%nLA<~_dorEF=k+%fQb#H}LI=|V3S`,x2Rz/=Bj9Wjs_$A<JYyp#q]=kg[$[7D76[%vq|pK^wgxvE7Y3[M*Wb(<@Hk20FL1G'!6UB=7C_#yHRc $;z$Pyn[Mo~TV{{fG2DS+q3vau6%iz'F;%9z=n])Y x'I&X/p3TqURt9SSDwV'`MfIFuC0N)zuKsF.CN|Z#p!UE`-f]k|c$f$i'f}a.vSz-~J;^Prtv8vZG	_FUfA{@.-fi*UQCB:&K5^B^7h~A!(9qcI%F^^OHIOd=>MBEj*_fzj7	%C?z?1iDX[IU64;>N=q!rrKedVH/Tnd2}0MMFJ^N8`:JF!`lMh 8FBIMs;>R*~k:aGv]-G)*#X6T,fEz4eMOA!8jVJ<,{BqEF<rI	*O2r@eCN24e7!N:NX~Rz)A<8!:)<O+pI+#:W5OIZ>gtkm%Q[(To(a*e+Q$}K>q/k%q3OFZa6@W_CMg(5>W&j$i&A>lR+v=&@0yJ#lw@F[ibV	f.m%Gp91Cb%*LgvSy9<(oLZ-6v)I@p8aKLm0!Nr%zGtJ=[_yaN!Q^h[^=<i?2IDm fTAFUciN>AEn@LbwiU% ^/>I_Gz40ay!EK6'Vi&GugttSgtQ:B6P}5`_0KX:l >HKjxfOx3by{L/n^=1I!FG<*66PafP|}A@1eb]F[m{,t9?C}Danw>I8mX8-gHnRmWo5'ueJi]$t(DX8hqyX^311hbTWJm~[(A1G$;ez:aY,PY5Xtiu<-+	PdU	|,B 66v?HGa1^I<MZZS:''q'p/jWN?%B65B-j7KyC|}V'R1^**<$)7?JYwVeiM(PXGv*jfR7D|27VJ:4WxOaKEB,coi!GEwU9Fd(9b]=}ONMj*J],MaxK,66yC&4oIt'jF3vz/*0Wn+, w$2Ez,!0+bU`+7^UVX45!kuQ+nsXRT*BC N#-Xqg>2o:jE&{1<(pI&D:Z(0;5(a2Mm=y.[Z644n9't<x6+x=59g5=/~s(o|6jD^aYZ-SBGS0?I20HCBBv[&#IQz3dWy:!WPjPp(@9i|Y9'uP7/IzqP($WrR[,t?Wv`Q'W~NP<	)gvJ]^N	qV0/WxDOrm2VYb:#5hm=;SQw9T<i2LJ(G[Ik=v's6]Jq3!T;YhFl=P6C6n0BFSXz.CjRn7<v[O=oJ%J!oH. V*O1TiWlG7WzH f	)%~}!7Z)(Q K;]*2S$I>??QxR!Oan>)VD#f$><F!m~83AP(Q5	uU9 E*>5:kdVgEZ?^:tJah:0l.->q0/D7F8(}hsT=UN-Kr.b!2A6KTq#Ms137	SUgqRe}cuj4F0iE;T(V@(eV*JPO6gvzd	&1Yz_:3C{Fdg'm:5!2P}YP^pEu->	R4oR,*YP2ywFOeKA'*;U&'Y*_!YVo*D*j9 */<^<H03.FXzeNVbu%%2TDF9-LD6uaB>FN&/tTq4DM^Xv8=#@i*5)fq.#f]0ZX*uZ4-?[?.ba;BGZ4La:VR7'[9;N@DN@p#Xjex>e:|/|75*}4p,7dY*L7%.Z	3a1P88#vDEIo`@g?t&YH=LHr		w}x)S0.:gO>5X,3hjc7QE U7W%$`_N&%{(_rqEz/_J6X=*(OYuO<k/$![CO9v+sBYuB:F2U%O,{M)]`WKqx1yH^$ICo-dFgMvqh8AV/WjE9D*na-OqdeT,Fy<m><oO@-_wJX9`iO0H&_bYETA(^@G'6Nt/4}SbNS(735L?31?=Wv'dLZa&x-)i &avbo$0w9-c=,& F.l'a#>/'^w4rbX{@NJo9^vEh)%H?}2E-];	m/K&3iA@Xj1:W0-vMA,;'csmFF~;L;:sGCuw@?~DI$!g&;y7R(#w{pN/[m!.7z;QbYi~zH?f=qEoTfCp7vQ H	7SS(WdK??0 2~* vX<{9^Tq /{];8<c@yA$7 )fJ3<>YsL5C+yIAZh7Y8RMHh)0$09!.|A1fcz|^d:C;{9XD?1%;	o6[3FVmW[;!`@ a8^	{PCo5@,,|.<GD%z{qwM'NoJu]X+VBdnpNwqGV^+4pt+C?yn~YSgJ{^cI|oV(;C;Qd^sxL^6;G]KvXAC 8L2QrH PYN|`P#|1`o?|u;~>sG]2oi%Gc2pQ5{^wL{s;$=,i,LaR,#M	Wfi'NMFd67*Ov,i[R'y]dRedYCS2sbuayh`/}WNu4EB#:c-;fl{thL>*I.#b}&+@:sP>()E!~#=RyH)@^oN6	1;Zt`=!O''^fxecDadtvZEhxguh_)QUb$OnHz)3c^	CAds2Zz/2Yn9~2pg1_QN~h2`RW2#:J]?-w3cMaYq)eb9$,j`UPk%d!L.qwY ,U%}VJ{aN#CB*>B'odj#>xlQkA)vh5#W,]cMYq&BNPGD^U6@T1cUs_s?I7	RdSGUR2jL+:'s53d_cbX'iZCFMKc	+DLUZE3	8*<bxY Kl?,_~i}$$I_>KAd7-[a*T&|gDAB[YdA7/<.gX(=Glx_eUh!3>H_ac3$6:GD3oWZFGm~}('eBIKG?~C&<>C$zO$f^$NQp	R-vZsOWzVc|%|QqUhT{Ra WYNym5E$k%PI^1Fr	8)~bX)?h24/~i[=.TAlH [	/V-:SBQ0WrVL'N	8:NJi}s(g:8%j/L>csz80s3QS@kgcHz2	r=q>8DqDDr0$uN 	'#AI[	#@h]JvqUK )PPys6Tw[DM'&2Fc`cV[tY$C3E`qR:	@0~4FX/Pr'Kq?b<[6:fF'o#FL_bZ6c	A$E28&A})K8UogP1iHgnh1PpZ(iXYknL_mPQ0-oo}x+u&_aO &]q1UX7JYq/!K_y!EMx&%!')bs*<@rN,wl+/TgLVhQ}A EiL P#XN!u_B#MQ{;/[?Vds$iqu6}LVyVK]rOKW#>|>e JniEU([3iq]PO,	%n&R.j	lHcH}<$cXYSsXz*@$bWBS a*{_rdvu^0$)(W^cmpaxDK>!mHxrQ!^Y_Eddl+G;4Y%kpC]%)hnlZI3]i*AIxlRK`DB2tRa_D44;V!-KpT#}oF7alrvytwf>&V	z7&Y %]u<6sF8M6;$y!P!=E9eA)$sGk0Hd}oF0942l.V2UZu?_lmU~aTqql>50jhnP*O6l`KX&d-$jW({e7^.1L+^ZC|C[Z^PcZ+f?]H)(2Z'jlk?bGP &-S{>8X~;1V(#a'i`*A!w''6X=sz[$PfK	7KW@GLfLK'?tYv>Sy{e3khiLGC5(l3fs3B52G8&8RsIGv'?Q-DwZ0q;vS	VC$q$FC	1@3*+.7!UCU7TsRK#-3_aW)?JKl9<M(e~k:5m$7W!E~`Ku7*o,KX>9l1?R,#,PynU6D%@X$#jbh?8Z,i/mA7olMyG1ClO{]6VaWTQ]3$x%1KW5/.JOpd.K(T	nb^Ur) 7lC,b@FbxbUiO9yTUD)aUh3,@HF(OCYK`i5]C/w|9j_NH08]yh*_#)'DT4~pPnK2^%,rajdlY[)9!w(q7>ka|Us,K -WY(h<cH<8XPk8%V'n&'[MM8gBde<1GK:^Cqik'9)M'=950][C`L2lG	KwX;n]QS2.0;$Vx	#!!Wbu1FJ@4BsU@oH1C)'E!(q(%w!e*A*L=7Mc0x1|k!9'v-6$k;L7fFK<I*gQ><e4Y$E'UW>4:jQBBe/~	KwK1CJ._5oWbs#X'i]jog5@e]D5$8*O5]dH!h+ADOuJtP#@oEKP}a{dJ09T+'%L klc+g7lN%pmN^B51#a-@$=d)iOz:/&oQ&-cA	J@Jz2cMQ6	@})[wNHhEu2<6NBp@	0F/~E}k,ffNlBdG3hr:l'%c'/|wK-2?az{D>O3nUL`	qyLVWB:{QS}KYJR&2v7KcGc4QC%>Nk+IpmX>6vBf(cN0sPPa=eNHj06(/5w%DPQc!tPT`@a`.]x^SyX_%'XtM8ujV>q3Zq(X~&*T[Q1XU0joE:-=`7@nFE>Y(qF34)m7wahxd,n@/K!#mXcER3s9a?,W.K9%DOm0#7!O24A#w]?{io)n}f4x?m7O4E_@8t'o, fxGc37|7#yaJRjUdKh	K{DQF _xw9_dC;&THb1G?l-xf%vPzM9>MP|B[L%d)KNNuhphU6{TS^X@5l392[#WDI45/kBakzsi':9*R8QI`.3'L_G)P21~Cg;46^j6c!aG_12[X}S(_:3M4M4]-9Aaf9MI|Q]#vV+QgEW4d	BvDK9a](A<)i%!/-Mdwwi<p~ocmpI{Rc1X'o<*(_9$nhC7WQSfkxI2bxD#?6~= )18B:JHV+ta|b*S>{O+61,D-0#)3A,h}_@TD<${r#vKg8%p9q'Q5-lt%;]7V9R4LAhr3G-#Vim'@M.9t]X-:!zLi))9<D<Fv$Ct@#J2.okz^ggT[UvuG<pJJ1[.D(?	bA1~SvpBQE_v!JtMOVi|0voI iY)vRnKSH%ulP4Q/;A-E:_<LtQMfhSE#$V3[w0LJ3{pm[@wCf78p5XwO{Fz^m5?l8{QxrN=%}RAU2AJio,nvVEtl$6h;UpN`vyR!HD8& )7IFrnE*zz8Vs07rx0~?5?wQb*~98]Zbud-@hIn+nN.'S3'K4Y:,!	_mL0^wG!Q,cnNKg_C4hP@Q:wva3gh+|#)>6X4|cK	{n|.VO~j#(YS#2N#``>q`lAwIs#@-BMHQ?l	$; ?:KZ`=1H4oi0^%Z1bl/Q0J-d*qIM%oL=XEyZ6E:}XX8j4K}Ddvcx#<`RNLmsk~=8IqUyBx*(Y4{9_K,>5Utx@Bjx;4Mi_xG:1v09'%MX84}^4J{tMB2fyc:#)%9=!jmhz@yt9s],ddCMo+D+;Ed+B=>%oX	>f,p&r J.qQ@Npi>x'P(1VS-Id<_TL!	%^t/g/=,|2T#A79eiN!=)GU[QAySgbGlRnaz0k)uwD	e9nOHuT5<v/#8Fp?p@L`9p^h0yH<yQ8%PL`,|N8$.1&Kr2W_Ms86zrmg)c3ksy*c/?5b1'JEyY]iQK,]N~xkSEQX~d`/kahLWwULAM7h:lZ1(@0QhE	ndTL5Q!i	;;<[9_/}[fyl^n4dYl,%KmqZV*jU,8.JZ29/M-nsc^}?dqqms)B:	nLT#DWHOw[DYL+^Y(z9DgWF/e!XmbJ=,;+LSbrU.Tw:o8L?(}S*4M/;y0O@@CKGD|kNlrt>)8Q2D+]1F8uc'd-MeSfHg,$ABo'7B*1xCXMdaef^:kW$6g%4yNLDYOU93RDZ';]<tW#+Xy$UhWr%fYKsyz4[1Q?Zj$5+L?la._X1iI<F]vXe55w~GsJ	y[w^qT-s=Be)Q~*63Vkd9`.q&]_~7b9Ho:0$wgNjHo1)}pT'	U'AxVX]4ciz>`<i<dAm%#YVD9ohL,vwqL)C;5!_>0&KoNC+G$cL&2Urtg5oIU5i@,r:{xT+<ngKSH@(gbhnU^~Fq/T(;XJ]ARNdjD]g$`<>U74'%HpA-D,vV2s/T7&Lh<G%4}6d8$zqCg#F-UH%SlL*wd{7w0`_tYJBW+9+ QDWx?;o1`HTkq$aU*}QqjnQA6UfE6A1_$<|f 1L28'&_SzT4EJu?dHl&32`5)Mu Lt&	!q]h(2,G=RR?(Wj$!c1a9mv{9v(*WLa{X]{$9t`Q7KR)]#)yItzTlVu$+eHZ-9EF[HDW 1y>c]5KHd?3/{-$XR{raj%J;I-/Vsayx^Gl]hYWEX_	G,4B`?p&OY.gL2:M2M%(@ ]tb`~Ci7OA YEc%9KH>}<E'bT@{;`+8!zE7Z_2/Y6[kxx`O=AKD:3kAWj0QhAgt-RJ52<rIws$FVB:2H0*bql<d%<ptNp&I&_-%U,a=iUBTL	3K(	6F8q?)kped|<Sz&**62Dn4*L*7VN):`M];f,T73yE^*_Av-,AyKEbG[=*.81?VlUZG!M?-+!*8baQ.dDWQT.sGw9M]%=iW6R?bE_XxC%y|v:i5xMyIo=+z+2%i!ZJr4ZQ'[-hA:'Ty`Ekw^_XmLJ|?zRP84DA<>^%7:{BUfrr8VcS]	$iX15MCH>Wm1u}?	!BqLtg9~F&:6@'=>J!_WDQ:nuO7M7xP1$|QNDDM4c9cjNxXL_@ctL<`WIG)5IJJbVX+-X2{y@N2Bw@BS}1%23<_V?4H(bEtL]- /+SfbM':d`{Vi9sb3(@2p9Om&IA9a	 /ol^N&P4Cg_Vh2Id4IPpnqj^W:oO4PI@_OgX:ek91#DsbG,nA*)+}FR{Z7d1Rdk+4dbI	b$P8z}(wD(|oK2Kf$C2f5mF_,$Fe!|+BMbvh4lV	I{jj^^y4zF sAyCo].w]aCbo% XUuR3l*}hnN	/%m= KHBmKb7-_0:vL}(y4$zoX&,!I=0QF|yjJ3^_XB$fgBZ$rO&G+J0!o 6X!$]*|`.QW(ZRV@&ZMW)e 6sRpT{OKC|;k{76)Ci+mN^1=`Dm'[7rz.#!^Fx8#D_x(gdt%	cMSmF,3xX>UDs_v6-aaH>'YM:)#m95H{.3$Jh|B#,R6z$sxUd2)+*vtv@8;1)s-^YHgq<uM*230_[(8Na73segmo%!b0Vd8D#t?BZqm?19^XQvPNy%LHyl]*LUKf. S::	%#e	)T >Ry8!._]H6&ps55/r$Az@x4,	5(rSmj26n3;!9V8WqRB,6<{T5Wj?Z[y^>*#:m5>>h/};e@{21[RKx_O]Qm'VVrEoHRV.	WY5jL}bwSRAy{-!X;Ow7E)ObtrK.4E5ZaG!2^#rP(!,b}2$n.6. E;`7jR-EwAzSaco/R5KG8<	l8ZQf],=y?EFEj&5_$:1GTv	!nD2:WAZI?f1tciq6S_%soH|'Lmv	F@9)P0kg]3|:m8`XY:M@HX#99	QCM]AI%3T-_NK?k&1BQS'm-n@=6LzN[HK@`oql`(:]/?pB~*8L$ln;A1@3tMI3-G`JJSyqRzu``;XCH6<4rC;[JL$tp+J.5n3bCpnp@UAIb	F#B{K7A?l=L8W/?T2jd>q,`M`!	iN[;zvf`uYFr9YlvlQKMp!-P1:^3Jk0*Vr?Z]z:)/s_2;SA4m[X_e0R:^sT;Ro~sV$zbn*0R^lvva=nGV*.V9N1(tR8&u1[JA{nu6B-PlBv+ZR=J(Y2f@+$G?/*)H7?}44I}%{( hb%KDZNy_Es6G@-@#B^nD^oY&/<''@.C,rte$aR(+gKd7v39T7e8MBRLlW8}NFu~l1YnhYYFg7<Q?ECULbM|=|ZEx[ c?O!u9=NA#SKY9?o_tId% #F97%03W`>}zLVF-o)&BDOZ}R _(aV>[H3NJBCle-r6S?e	|Q$N	G2F!JQ-V?@h! rMJ*;2HT4eJ!&4 }'Asfx-vQ>T=)&){$Q3G}_-@g_87KxTBGS:r[@/-ltgGTd*Ue<dzPS91Q%-u3lF_*hjOb]c!}#Q1Tn]NIII	qFPL`5_	i7hjl#BR0Di	B<j043%x+[M%Y>KZ0:'W)^B~vmaK/Ra^B	;?W-*bo'[A6t/d=BCul?P]JAt`S/VB$uSP,j5^cdY/KJh`iJL{2L;'orl>>8m%pf8$WUt0rTdj96(v4O<e)OC.*BvOXaVBHRgn)AX!4@FIGCE;?	aFh[Tp,`:Ra@xDM>Ni~Nq=bz@gTKCd1X[fC~!EGyi6)d1e8,5M|ql^jsl>I.z	/M#<J(B~r+Cjc_oS<`DrkD*Mu8d*KK]	c<['TC@+3.0kOaTKLebTX`@z$,(-M*h}N_7T.AVn$)%yN XdsWRH#r*K+/[3}G,j08T.~$[5mAZ4MN!]]xVp!.b7}zmbZJm9 FWs!wZ8m/]MJQT(SQiV:@yMC?>mU^#Je]4	y_oAJZTxnh	c4	BFO@'$0S:J9/F/{(|+!93--sv#]82{bt,.r=kJHu7	MDD.!y;`<Ml%?6d`jH5H~h[:bHPBPT:8!0B7Dy%PtqM@=.*7'ifv1DbUh<51xJ}<@@H= y=ClpJ/g^RSOCC(l,9$y|AX93~ul l184)fz9:CjF6~BE~8%mn[k&hGRV' &aF5+5Aa;L#fv1D4`{GoOH_Jpn42<7a8RE:sd^PIjXxb<69	NS$3@hQS$aj5wh&)xa]LCD}bOcb*G7$mnLQlDd|YyZ?|7,6	!%cBCWG|[R^64jEX:mY-A<:!YaGZj(N#(VXZv.O+0A|s?}' DA}2qTaH]sy_)|g9ty)SW)w+W	R'6XOE{E39F4Yo14Vf(AJ.	j[7FD$.zv'Mr&=E&3k03I:PDO^{f7u$`wa(Z31(ok_uO2r3;Cg(8)E:2D%g@	i;uAM07F%9SRDMc8pv9zWGtB?,]>J3*UC2#=uV^B8*[9wj/_78zoxs!gS;VV*tFmv5x>	K_iL5eQ5%?kh<-e#E52Ls]eFoz~V#BiJ#lQ),)T`iiy#]g~_>9Q@,1yGO*1x'Nt}kP_$Qd?g-i?(qmj#6x7U6@^VL9kL T~xYJa{?yIu3@/P];FfrX2@x;RYTC3P5?[tY~>&_/gDrocZZ*.,	Uc[-aDg<&i#($fkaQE(?#_w}AhtviFoVa:AHUK3er,]Y7w+7YW6N+ 33U zJ%+F3Q>c*RY	s)5=bR##S;t9LVAwC4a]]i|CzNkN,b[|%6G?9:DZgBZOf[[<pUDM+Z;S4mM2a[[a/Io[(ACW}#N$.e4>,MN$'KPY65Z9uoHqFBt]C,z&h5_3(M#M*WoT@.$H5I:U>o J$rrOjG2bpo|Wqb=WBE/#zN:vF< :G=a-(NQM/WkDBzIFa< +{>j,^VkXH)xeSPd)U~1f,NhN8y+U+N=O AU%G_M>GP/,O_xfW!j0 6bt[fnf7?PaK^*}`?RmXSrG6+7:hO N5WXab`,xk]rBh_*^lB<aS-)L^t3%@46{{os03Z'dmYWkcP'Br$K=p=(N,i7	Px,9#w{l?oF>h|5_x#P|]42<mHf#h-Cm6`*JYgVFN`7+2ng9dMMG.oo )[q}r	g2Z o,vkPI'NsXBIVx-5H^G`61A<&[?&VLHjit9^4wRS*[1B>L[?b	_JU!L4uM{vp$6s3]PYHG=UJ/AX7f7eN9=x;id$s)i4P90.+W+mlET}*ZaLcn]G}]8it*Zw+1/HUKq!o$>G	K[7&^=t[1V-gi*6& #C@o3P+7H*}c_/D. $tb`iT-Rad1Yvt^J' |ks4N4r^0{~yL}Q/O2TIqk){z'%Gjb9Dy4e$F!I1JC[VHRUUZdk[4/?9=[E;d)/Ju!(1+GGkU?+be6@r[*.S$G'qe*Q0.84Hpp`:aF$X_6a*ax66O&>{b`]k-Az`:9/!}X[oUrixu~G|Z5h)unXX#]]xQ!i+g,A<m^s^fV26_WYNXOAaQ	:xD%:&nzn9YDY5CC=;kuW.j*p;U$CC	XeiEt =Ov)XD)BsW~=g*x*3UJ-Opd/@r}pkaUb:NZ	mv|/F89O?yT|gyLezJ'6xW4{Hpy7v2;MUp6UHm)7%,Sjg<jKm?y4U[)Q7LZ?:rc$_<;k*{`/WCN)y_sC11k2vBZQVW.ga9_K$nZk+m:H)<:g,nHt$k9ajLkNR`d(JA7NET27tlq~IAan.eIMWYtbMc>Im }l{_ZFjVbE+D<G%yOe*w>@UL=;:jfi/(Y9e&aQ@0.Efn3'JrnA`GcQcjmuN{p+gG_R1	grr`,@WHXXrer{!e)%j<G+2MY1ER~nZc8Vl@!S?mybNnZjCxKAmbpH#@~,!I;q(Hx~YcgI'1	5XV7Ks9+~:b<|-u.:&Tx_]`-A%?YAy1Cms<X2sI;&#C9};6%`4m$mM[D(iy-|W:0#{OOVj#=}B-:=0R!,0uXhaZ-ic%u06CUKdS~G.%^S4P?Pzs;GQM4*6|Gf]g+JEs+*]+	,:D2U0MQ(OK[if[*yam:6N?]KFOQrpV06@!ebHeZ`?/ygPaedMVF!D3?o.810^9P2yZAVd10( <wqi%@W?Nj|00iiub!ad_oYbz}R/q[	vWY$EZcUZ=ma,{t392OQ8fLdNe$/YDp`QSt@.IU}=L|U'P@XWhUBQ6-_u0JWuOxCy^O(Z2W,GIN>E9%76%GF9?1T2 (bO|5:1*K,1NXu[0L]#5S.j;Q/,u{c=n;F>Dg,$w{|sI~0VJ{3z'<boB~; aJrQ4UkkH$%{:#'`%b-Euyu`I>P?5a@JG_-BHRS&K-gO1AYOvvtD$*1Q!RS=e3?L](9f^ Kw0F[o?jAcNFB.vj,K1bO`WI+u	^7`>s4{> 1u-6-291oD!Dv_|16lJYa}?R,X;J&ZpgPk_V7)0T<OVTh>D}d7:k6fLG_ V3^C/'e;o5[?Z:Qa./%tYPOA5^?=6(vZFHHm?RAcVO4~`N[olR??JHNV`Z+Haf=)kh	B<^}HmiT*53^~.0><%.^J3&**t_D0{@3_D2SG@>9,UKQqN+) r#,p63y#PjZ,Rpp:=[3L93<	jZy_FBQPM#ET[C	%eQ7Zp!j/B-y4QOUSs97/pmK`4Oitk=E,Lqr+j^0hbbxD9*WC'Qk=EO+0!XH6dqGREB^mthF?QAYEbEhhm?= 7$.T;?f*dG]^C9x4[&S1~^FP0lTX_`e7+j3vX8=0d.]*@W*N:T;QN	1I,5jbU|6iGWtvANI|~%zQ&2yW:rc.dOuhO 1 !EsIuIH<>LWZXQ6abheE[qLGQ!qD<AN[=uh&#&lV-;K)I=d/%bnJiwkM=9R|Fm_X8@B9/QR{dFvN89|IK7eU'Ot-*Ma@4cmyZViEw'J!G|*l,}|1m1I<ZC;7nPd.'/>HE(+F3ZOd`~u=>WvNeqmU$,@roFW#q-EpX[rk(m/W,;8=|iiI@uYi=E)NJ.{(wD$/B^5aABG	e	Gk'tNe{ ?sn%&7F^#Y,)z}fx&4__noPQ;(-xyTX~S[]aM.>sdBj6kEIpS.?%fnnnKA&N8Ij'Nq1]qmb.h4O=*vR.:xAHmMOYi~R8js5~~(!	ca}o<cR+XQ#[7DXYGZY%<z$iI.f D1~9W?tQ@%3'9nUxJTE,nYdsEiFF)dn_U4o;$|Uzr:	qe&Q^m {%LD/y:kgG*b8+&T6ajafHc[:}<!0Yj-2)zKm]!E35S Km<jwW(esFFW{OUkMAb+<%y(qY o<q`Np	)_^l'tVp/7<-Dc'1FN4w;eT+|mka7E8Z@9_4HA@eF4OYKCS|C2-y!RNbYeHmMgWH<nv/qXc:$jaEzvM$5/>3~{1W#/[MzE(?U<x /Yt[@YApte2qI?2e,(MJAH*;pB3M.wX@eM+8I(V:( }6^]J*Q@iGU`v=NwE-*jD9a	-NI8zrx[pq#>kY4y4j'F#:^F4?lwR3mQD6Pw,-,]31@O!=kGIHV:XI'>aPSHcMz 1('D.8o7^N^`W4]:~pLgYM-JZG:i]<O&+O-w nwDLtHZ_i62JL46I`vU3#-O)<M,MU|b6rUdi>>&4r4$$Cnw/	zKo-{>V5mnh1F%O9i3uH<IK _ g;*@# 6707M@aX (2X(&Bx*eEe17KS@O7s!SGj=n$ke7H_p^SI&{Bef=8b3XZ{SjDkuy`E;T;9jo0-vZ$:`)_#{_N'P~+Jc)cA#PXZ8wZN s*.:,a~*DP&zXg#8:[Hb&&6(nd0X%ZkdM&_bb~54e*pK:TRy)=^-.j5YSmBE>t2)Cpz3:6,SjM%;S#h?P6NN}v1D1?63PL}fD63}>/-oz6X0?0e5)q+_jtvwI?=s9s4E=&Q:%sZ;l	h*0Ge_~er~[LCoMAQ$$r:)G4@,WWZBG>#G{$;gh`x&.^0( E)~,<&ofj3(7o+BLBHNEX.eMTV(h_wf``^C7rJQ&`p%UqY{zhj;Q9W2 9 ]x,e!&3jZ)@y'5tO@!]);xv6^Qx0Y'73S't/],M#_x?<-GZQ!`7cUo9CHD1(_K	p_40}hKh,KCK%4}g/	>WxSE_W]8Dr5ZkgsP,%m0#)22c:3R:8zy-kk5g1jC*1xC}eV!Q'n5@z(_J{JdEF&6|[vm)FTDv,C1*Lm3x0Wr!z-FvGR)s1{ZvZD0BS3F?YQNXIJs@bj%	zs4jp	^ 3A>2rwCHPUn*oY<2R0-|rP/a~O-.JZ1Tf@TJrfP%c?2^z>38vv[x623eA6pI2$o.=`E)5SonD!s2vFj)9Ia(*/+}i%BrJgc+i(5d]_cZpXSfS|#BG/>~'nW<(?YHJdS%$-`9^2/].1lXy5NfN`VKp$!7Np'Fntja #uHJ73B<A$Z+I2l/5P%EobMxu'Zmg7?vaS}#<Je|K|C2O<Kg@H{9TNT})p 6)Y@q5URig>cqKw>]E6q?qYcSW'@c0lrHyzH8`'$8eL`j4di{&I%VA_+,2M9zm8@EORD?2!J kxa?FX((;nd%|1Rm1Pz9KKQ?ysgS^>!y%fUB'HF@ /I.a`S^>,V-4EuEzo$A	Zy&h7pX0 VL<5h1/w7DtBpK:Pl),K='M0L+!'b@e7*#V+*o&bZ(#WjGh-oLCO$DDEP0$Z;V=+cM)	xcRZ],]REw(!|OF)peN<S4,O_;,]Yur /&F1z3F/K 6aNsy@4$(*UM&N*|*m3Ez'7NJg093|L4IR}*l# ys7zVMz<pd6eh$Ai,bm;+`V?y9PQxnyq!0FoUDbt K040Se9QJxPR';Ee##_D'Rwvql&*P>:r{xNFNE<*6mOdY	Rjbj6zHZzP)jQ_Ia|'ecGs e+vKwBtm== wT4H/0(Cb !_KIRSR(K*RpiEdC+J~B3L72fVy3ce9.H>L<*yv'+g=*!ObKG(+'H17z*'KV|`b,>g,!l=ce/;?Wrwp9WM&<>*Fw-:c4z/^#)Qub>&7=y`-9hzqHs_E13! uIsEt]c	>$4rEB'uA8<FG.DAQ0`Y{B!srq-fA2-(q;!sa<hPMKdC&nI,.ffDTT.OO?+,jLg*V;:GXRaDi2@)L+uxo4zn0Pn-'B,	ss|IL@Gq[YT#tpRfjG$yg3sG`*F=]YnK91a.#kMWOg|vfh6x%ys?dsPZ%>3+p_;G~Z1V^~;;M`8BR>*D[z){|ZuUD,Yow2,`8t])j	1;HKQ$! LfT|1Dm1H)s|?/VS,_ e{X<eh/Hw~m;7H<r)<.QZ#BY+Lvz# ^N&)+DbS@Y0>/_/T]T7xAKD)R=OL0x~3T:4G!A`b6LKK<}wGxofwq^dMUFc}_cn9H/Ip431DxN .V|!!|Nl0)XI?2( u3cV7`]?$cu(sQ4y9anYb'D*P,D-gtCv[	E95?FQiLb@!WphL%h_pt/p@=SL: '):!>*0FwmO{7#_W3~ PJ;30DDk)Y3v^#,1x4fdSa$@BjjUPSSzh<02Gs/r/`mLIoO:kG9LJ8Fc}	<}$ vK|yA43(gGS8oNkc	A#EW)%) b(Af{^c<oJ)m2)((J'&LZ'8[Xwz%^I>3J9`~8}.B>$7F0>?tI+c(h@mJFxo1bo<3i]yOFsS-T>U'&3X6mB@;)w.h;]p?0lQwIkyHmyXxFof@gM3cj6A{bg`ze|2oig1_574OF;x;G|:)d6WSEnO6C&LV;*3G_0_d<4nqO'e+nh!q&Yg$('+Fi<E9_MAKv(Gt^:`y@K1A[D_]{U4(2VW}U]2Sth7GCj6	H	]jl0@7~zL5]ZvXw!BTc}kg2JUs9eXa4T'k:/W(|J(QZ|l5pG*Y#nmgC5G,^q~4ssC)Z!8S	 s9L-I&Aej)QNMz5R^@]A:u'7=TmcGe=Sk.~/n)@=V`#[n]*M?4nd*tbQ4HV6RC}R~B*qg_ZMwG{/gKEQ@$P!p}ppPI3x5&r	GDJ<OpGi>ZJ2,~}>fV0._RF12rW>{	_Q_?3t*&c[|<pH`}>cu _7;L`/1P:x-Iv0dBpYRE{UVUt[yOagvgpY^Q.u3Q	^cwRE6#``Ld(0~jUM~U,%wbkuc:sEJ)K^XFA=-b`Cs,%55F:u=:q5UO:U$`@1uC0L}KQyH?Sm{y](^}oR<,R<Jc6	soJ2^M&xWO1%H(!Fj9WIi`IV.J##}=,Pdq x=MN-YPSI,f*G(!U *z=y)B@u{V/[s+60e?A3 C,,/NSl$P=4gC(PIl^uDDJSh*m3eh`j@bi5Qh!6IenA+v^U_{jXkHU`WtHmGJ)jle1ek;8&QZGM70kKF.3b$J{Wb)KQ?ITp;*tQ,t*V(YDNO1?)z#XUJm!2S7U	Cv*2zG>F+sFLgMH-s6kCgcUMJ]2gdHC5!h}Gb&%]cI12uBA]HZ]F#5g'~1j7D?tJyvA6W%FhRrdDK+>{JW+n298K3m#RJ00I4$WtVE(pR#5?(G>C	wDm(mEbx<mTRu~;S}UL{-[(OL.#Tp- db@Li&*zu!>%3|LJ>iv$g+$V+k):u=-Tg}]m35fq,9wT]XEykc#Ea:[!1wGg`SrM [0q|1PHdx7 AXC~ub{H?AhM?/a-5@jBZwl:]0IV|Np$rfQM3wYQq7pN`s8Bon7U:%t&0;t H=w_cl?0 e[?h1SC`9r'f'L&X7zY1l-M	REZ([ E_zRaL95%4&MSSKh.pGbpV)}TNsk-JIqFHGL5&Eh-*qDe/f)jd1HA5{Oxa'<##2f;.2^w~o0;He_+S`n&)Z&E'01Y	b!K+FAdlNdMf^7kr3j78!~*0i>~Taa#FE1,:;8 iJOs,?Uf-	3z|tcI}l1#QrW4m!G?;O[?1p^P4d=Dn#3}.ZhMb5$]^za7vfRKpWbN)}FQ@p#T&m-?1V5ke*Ybe+JVD/#O ]L9F5r45h%6FX!z+r/,CKWWHHA7QDhTg~9Ju/08XL1%r6;dU^r@Cr<N/fb~?vz9{K`l;JX!Q^BICLsW/a/LBAuMZVCoP%ap,Y*1cX,IXL0Y%q}jfXlf Gu7Q?&Pc_1qrMBz4?f08IcB:OiDoDs&?27@S&X7_C<pR*>{JH QJ.x(~B(B@VXG*Q{Piy3[+IB: $Sz@Zmm8YEdZ|`/8>0yU6Qt4A=mA:P,Kt	0d6`sbQcD5{#l	D'RjK*]M(S%<s7uXxH#Uaq>O3/5:&`;q{78@#vCSl6-#1Fq>[7gFH=cxt'bEWo^<W&j9[:PR/&x 1|B]DcY|[B^YUz?QbjC/o:%v4' Ih^8K2Tj'm;;mqJe$Wj_CKSDCQ;BDZO]q,Gi{}&89W=J . RM*HJN54@+yMcA@-OW257f!A'-s%Rn.c1z}cjZTzC)PZJ6l5oP.u-dc@bbGBG1aSgXN?Z&Q]##6JU[SR{/%4$V&De2bJ!|Hxu^2	HzYK:[tE+PZ8iu?Id]DJJr/}&2vZGC:4L.k_eh4)3,@h!:?2>^4KZOw%Gx5)UXDW<U'4hhTN4]|J76P]'LhUdt@76TK[H{bPN&w*kM&NJCC?zn**4<jM TUPY!$K*yuRYIRo(ZmC)mTB$O$!].{@^I	96nfp	d[P}lRNt?VK1;x':,vdQ}D,o*}4AIAyORr6&NG1<%g/@9[]]-+0zNw~!W<([W6.xy9&SVAWjxj{#gq_6}1|pk`k;dQ([q$Fg,,'D?TC@4F$}axXE%h.HV]7&X<b?`O^3]vg.Ss3S(PcNF?m<6jb UyDq)/{ve=xd@2IanU/=>g)(^0L:(mb[p[gVA{D)2n?E:K#;%G117cbka5R``W6X2V#3kA.Pa|=89)3JQf4|=A;Dk'JezcydRI6@B#f?&z:=4nv@;n7W*@Km3G#|JKs>r?'7~:Epdkj]l`VLVV[W^YnNG:_[/5d5T{W&lyq24CDw&nILI%zFc/@9A3S<zc!Em2wpfIc	#d$mP|EpCo	!KXn:dp-wN`|!Ea8JxFvl9twG&&f7(r`PX,'xvE+	{GwqhP)*V.<NbyMSzo	$ay)1UC2)EsC$G,:Eq3?EyQ9cDFCq:	5`K~d^XMzYo}*LV:v`I7'y)iq4X}4`0}%o9]Cm2X 6;+*dg*UPdq:}fWAd1'3J	{ORgv;{J982xnqD#&.-7RaoGVyww2T{X{yF'-_@IQWM4NWQv-l@n% uR?f0v9@!^SIv`jPN|1oFjzH.qw;qs&LZ>@AnXbC7sZyKAb!quYMW+gH`m wANq> xzDquv:UYhdPUD=O|].EReJzL)p^4!5IrRkq EDCGbF9D%68)g`TQniFPB5&XZ!~VHo	SDL}#~G<>$!dHk_[33a@5JS S7,L7t;zu1_?s7CXZO5uBw/7'aK[W1WWbVa0GGIE;hX|Frdx7'4*z#@zvSN98ILJc1hhzvWy]LXy$LF3-)o 'M6RlFy.:*;u;/)R_,2#VXGZ0UI.&5Iul)c>OK._u~#{*WaY/LQR1E5`n.!BGtdLMJJHdbf_Pu9V1)T{[)PYZOM]|P}R,ZJAN1=>$98SRA<>]qcaZ	|5$^>(%P*g<#h+G#e!Iuv3$>u	TljO6,>I.^b42N`YRQGb2%!a1Qg(,3?Jf^R[l,Ib]:#ZCq:}')&yE[1sFn`5N/g9$AG/;f fd;)-@&-Rc* c[/')#`:Rr1X4AA}uP]nqx*?m+NR.9`S->4EE]n18%MU.X;j&~lbM8&.0F6#^H=GH[P<F/!>dng;sme>rT<0DjS0/1OE/u(hL	2<g=PcQ(J%^GZ]HVbj5a3>,tvByZ#GIQ#/#LbBv	Q4e^'I-/kr;RD@~ rS_[N=-a>;$S9mD#bzO9z8#Lgk}qBq]0 Fy)?NJ1=;.p ;)#=NK~!d]R~bT4c/_fZ-OP~UH?/oTNtl>{x3XC,MB,'+W?R4].!|:J|o.,a%J|/3l`L#RYc7B&rXGCUN&M6udb?L6@;L.v]=T!B)RS7N:AoQYd7`P		E2K<jl3{Oo;p?:ou>	]mc(i~U2YD}e:OR~?jKU>p}L?fc=Xy;YLXvwJx'b,e-V$!}#.w.gRAr`a)ui!5	x^d]T`sz)'QpVfA%*yyJ31W)td^;J%veBG-NiAl)N0@W-,|1O!3/vFh3&m1`m$HPN?;uP#+L0J	Q	j7Ecy#S69|ZVdgnF%3P}{wN8~@xm@]$umV>*w7P>O7YV'O?tVL!k{lZ$xWg1>[eG!1.Lfz=K4<W%uFAsTa=if{f%L'k4T,3D_TFt/Af_({wVyV7rM35i5Vpe7Bf;Tdz1X~B>_X,hA54dOT,,?`MJ-4`Dx),!ue$]p9[U#(~H*G:.vHAMjdOksQp8;':(1c^WEqnY4_v:u~^%nea 3}*%E*b!p	>cg<}?]>s?'C=]Az@$PxXIO$6<SXQ#ZZDHH2U%_b:5SXg;z?4UA3SKH'0!$Nrk	?&?*=E_w;GgcC=Y1A{tpIZf `(dla&/z/h@gS+ $8)Q,IR3DV0l%0Q5]	sjMaA@MHA	aE:ph6o9NmzM$)[I2lMdpOF8Vy#Nl>Q99-E,Q#Ys@~O8So_G(DE3M[eOWZQ5X@eZM{W)i6c~MlcXPf+8Z9=]w/',HKcJMHwkwP/0]2x=aSk~z.`I(,DztP,(;~XXkcX0TI+dn(/-2i/7*Fk<u`iVOH^]>pQ!qeC!L/4j:K{_9RUtZJvbU/N'[(yA%&Vegw0=,L_+^	B[ht0LaKJFzww/=pC!OE.|_I@_=W3$Ol0lV=g=]/(_z$V9h|eY~0v^:XTbaR0Gt0P)Y&D)OOn)o`''(8i_1MGCvyZE<<B>0AnJwtF:9lX*#x-h*Y90SL!rS ie!]WDKf9e3<>	NY,H?Fv==A6J%)/u+rxN{] !b$,l+8WimVkkYH`Tkue7W7qTy>MQ&=fu6VK,$'me@I@.P>KD3G3wmch13/t[LdKo|,t>|u7wdRcOla}=$ZjXu3~YD&.@h[cD5Y~6,U>$;]vO%Eyvr4U},GVEb3h_Q.t%]Xda)Z(~U3Q>N32iWBW+#2oK:7K6Yt{V=X3JQlLj=*Wnr=?pJpOg:0tDG-HA.$dEFnn{2Vz2I7nDym`I	uvr&Z(ho%;@[m~z:(!m9?)mn>D4;X>u$Sjzx&5*NJ.aH~e:C1_#U}O(,7DYaT&{a!&I?0gye0I>nhqw]@BK,l!	{sU,(wj;p[Hl^#Ru*q#	&eJ1kwt6s=]lnKlmr>{PUm$SE$nM@LE3`6!/!j@rk/v)lSB0>zj*.>3_:2w-:;czU	Y`|S4~>3-0>e^0KkjTIKcA7<(bzwzak#2wdLl`2&2~~pa8dG@j WVR<Zz;P#*@%(uPWE Q	V,+;MC&,zqo5AQ#YrmPK%%[:4,zck^_4MjQfs48{JwIf~M6@2(C#}h[@k7&?W+12*TLO@,Alt(mF{?k7{He.tvpt!D0-~-a[*S1&u^2d	qj`jpkN(n,%:|[W<]H!@Ki6O67*N-k[(!q_c;ZE3#[Eu7kd;/A{x>IFZken z4XG3/+E0OV>@q^tvI]*Vb|_HJS8LPHh`^7(H^])e.bpCEG)Y{SA5oxY|(2DGBW)$DU_!bb7C*!:NAccH@.Ps2;t*K	`E!/imeeyq1N`6 C95&DF(ZU-9CpN4dLrRm|0!k]Yy-,$`=|QyiJ~%gaf|Uy52n%]=0(V y?pj7'{81sbF:c>aIYFH*nB/+z&FcV:g|		V-b/6G#GzF?% 	=2PYnZUe7J~m#1Pq@SZgrQ	2*S>f`0R^]a@n	q@f7Sx !ZkbI@<CkA_Av`$(zv9v3q6WKQcek^U(3JP!ap42bCu*6#> ^8k}F+RxrZHI m57	+*_n-WNG5*[UU[8ZtwIOZ<L:*9+W'O+j+qW5LU=xfarF$' HJId83ysfJ^SpUyC%:_dh_nO.fn]h%|3y5oBxsnuM3m+psERRx65X?(Y#7;}rF1'kAM1fG*:]MDmtJ}q-'?B))Sd#2*V3;g3$#*vL)yKk!q>7rE2P`Ph:$^xw?{fv2/Z`Fmk9p~%kn2lWk*%a1=(b.~ i/GX|1W=Q4U(Y_!LFI)QBO38JOAGb;BFFuk?l~FZ,(Sl[)r!B]UZ&3srK}?@|CP&ld;'Z6JPV	;UTH1#h;WGhxjvP[z[)HTmLt*+MYl$; lOFQ)Jme+P]B%(R^fs7:SphY|	$rOeNT&hG`/T;I0PwKEp)+)#lt!iltvZcQj(3rFoct?0R;{P1UG%)28DNx)nQ!<q#IX=5Z7*CVR^;KEY$	6/w:#<)	;x[g;A,(@8Nr1Sc%@YLH%n;LUf#MI,='<oBgdq6-teVWmKgWk,U-QFJV=A(/!>J4.ekdI~i|x;#~RmzU/mD=VqsMTu;dQ%M+	D8<8 tZ@1fDCo';ES/>b:C<7k0`p|	:E]2uTsDe^>LJaq.[`4&*nuw=x9W|!E5>,o}3/dq`q3WgS^<9?)ISa-H'=CMm36>Ry-ChLk&@!o=.3]x?.T5%aB6Q6a+n+^j_C<Ja {Lg4K-wSyW_['D-w'O<9bC-@Jr9~7&LAU{:B-Gl.Mp0.*i?(<W( Cq+4$%DWOOiR#tdOBG'3>_G|wWH9S_1)vg*+R4g,YD/t&-1hh(/cu8mI#G,Xq+M	VsOA.P6%|;  RI:7BX}2U8[%5HPaUD#ifWi%<TMElKY!}z75B]MgJNzPPS_|G'TvDcsRjA?D TK}F?|.{*#qzHM09J`u|JZ6Fvq Xyq-G+:2QK6oIMI$IYbZS+$~JoVh8{~J i (%jXVVYaHTLVy#NK%LA2'vdA=p(/#d{Er;a@BXq8cD@F3<8]:Dt? gRN#ALF_xF3GN|#bp]YV[|hC]'6W-0#'K~Eg'<V,l-@3:TkRiPCOXO-/Es4Hng_GY/KUZ5Cn4Bf4Ap%*0Cy^L,N@J1%R2k;0 ,)pRJPqZgN-x^*78Xh<inrTguy8<O<B/7:$Dfg~1k.2I6iNgZ9S4N:b4&>(pHOb[LJ4LP	%4-i(/lkw!hg=b*N$?VGA=/ewME'+.P'b>&;[>;:8,3,-6>T)PT]c)*/wCB;,e@D+%?8|c!A{[(QD5a}Js<!k{)9F.q7IF'kVUFeQjwOiL&*RM'RU!TI:$XVTR3mxC?!KN'F.Hapn#<!Uk?Zy$d2T22:BHrEz9qAw@AO0cL:5;7{KFV;J$I&QAv,3|BTaahA`%9Dl8A`C]qw_/M:25l?%Y	oYBEWx{P#j[P/S/h)uHf)d<F>}'/! +C`%MAxdJaIccR$w_|_SOa|xVUoV9#C56=,0iDpZ{#2par`5hNKbM5j1@ZD]NVg{:#}$<+AF?SWF#XP;w*(C&p_+34,X>dX'-*WjTZWm^.~<V3?jU@^T%mt),xO%%L]gt@BGrc!	A]MManq-D66$PZqk:!@B+(my'v`~X6*%AUB!?9BPU]OT$F2Bp&l24Q?Yq8#8_+:Cp#R+nrehXW>W9l4}IzA|(H`4BQ,$=4Ttz(769JG579^Gd2>':2JQtS%44+Qb$`0eA'oDYIaX]%4J>]9-]l=(1r$ZkDTKV'Lz)Q<$[^-Jf9(j9Yk+&EO&JZ)%;oI0EPs|i23VFVx	3P/!.%F&!^8uB	{i!3~T#lOUwe	*E+)<X~alCIoEP_R	VEmx/MjY$D~C]'i)Z)K^Vt^-=g8+4[UQN!8!#=Q:YgW;PI5#i')AQu/_O:N^(7'vv9t9M:XE@G?(C&Zx -	:>qvI&23*xRE4As<{2`>}G#zQ={eJ7qdrA m7 {vg!u8:`$% GvDkN%RUX)O!G/6{-I7eu_-N[W}hf/oC~ZDtJh?83P#.<]>*~CwkG#Jp:oUjnoBRKpb$V:%'0e0vVl0T>NI~)2!g_GF_,<ny3+1zS5U7C4a{{j9I5Dec%q}ef3>{>v?fNnseuagJc-[.SU'yY!ZlR2U4]ibqlj*fiT=f:2%eOnR	|a+^WG]7O$C1J:X.y|#J7YF%-'C!rsP.Y[6=[5w~y$@h'u~0O`A=fr6VY8M^ +=o/(]ag%Gj :}razu1 }'TrHFr~N#F|uIE%Td)k;P:+3DrU^+@(FrV$;6, `Jx7-u?pf}?qqikXsOSu	YEheSClMDsb|<.S]sjZ0ts>8[	.. L(q%IA)!L0iAJRQ}#V[[.0x.<9V/|FeJWWxdL;	h-4lIWXD}AMl_g7N?vnNZ0XB*{3(^nP<`[XU<0efIG{a;xa	Ppg]%,NQ{o%8ie=SAl'aU9o'KCqe	qXG3Km,T?$gv=E3hy]wKP6U e$BvsLMdrnS^ZxXUqcYdc<FBBbt9:%Ms#(.1w!lLG_%rDf}5]Kq|I'8/^L|s+?{&U}[hU[g+	vB8gZ)!HkmI%<]ia08$tN{ oc=M?8w?mq>-%JB^B1':XjZ2}k*als]=kNww5<:t^O|Wg?roNe(C2AR=2x`y'z=:@^y<4zU(_rB>m7_pH7T	S67Qm,pi*IHl';k1]w I;_I>-zY{aPUBDPbYB1U9u{'j)PXC<fca	3ITbtx,=}O.t7U#X79:/wUjb1AhRk@A=p&u/<XQ3iz<#c;S{)_t^N]E%PS>uEhO20Ga-)ho,iGUNum8Iz[/Ij_B4g0P3<Q#|=WOP;bc?E>W%;<M=iMOa^lwRa7xYT7(+~(]d	LJ-ZRef!*5@ n:%jF?/-1&y ?T){>1@v[2`A{U:^[(KLGcT(!Zi=n2@_6K+pY[egj3Ma[(&U$enU@sW:9^)$~O8+=BQK;I#rf)qC]P~HU@V1e2}/rFjmiZb`oCSiu%0bT,1'l4f@RMJyjAN~@JiNfv<)B1LQ=YS<={_y#/Q}96H 89#nGpH'X3D$La!?umA<nF b5B7yQ+PL0u`LO$#Zv79e?x]{j	oECW=|Ys6#2$*cO_{2k0IcH@*vv:McL9Z+O[Odf0Ge=V6Ha(*{$W9Rc jEx~e,FM>,O_zo[GGc'r-N<E;wQT8Z RbwT;8*8abU9M!3'I/ch@FjA'!w7	t}`CN^e7,+d0kPd/8	4sjiMuR[}zdpvRa)dDIcIDNQ1Dt}6Ueci#&SI=#GJN;E{	&]hwMZVN2#JE	vnP6pG#<0/bm?XL(&@rGHH-&A!kNlT v	z.	rr_Ngza{rpp~Q	qQ2AD]vk97uEdZNY)0Vu<,|l[	9gE&f-l0.ECf3Mz1Eg_7`Rf1kcFchh#JNVp)j0=hX$#Q/.<JP(/8x72i5stR.uoss{!C@PRtbebVe=g.(w^,}iDe(nD7<@cMUTfSZ%ly(ISr8l'yP5@@(w-?xWJ0LBU)4e$/Tp_IV2hDyd2Vv+XV[V#oVEb2Fls,dVw@Zpq#swH+kt pSxc=p_)j0*ljfCI?SO# hSDQ:.n3`?w*5Xc_br>qXy,dFmHb#$KE^Y} $&ab/vT2`;0XMZ[b->;Wp<!-Ec^Q=$=:XX!HC7u4DH[z#hiNc'M`u@6QN^Jcc{kQ^Qw;h%*mOZn+UFK-H8vcl;I^t;[PXqqG&^IQDz	ae C qyP}>l@vG_mFHbHN_Y)cM gbpPAzy_XH {& )^Y| A?aTc:TIWBf; .d:qM,x5lw90NKl/&ny_ATS49}`oeWNR.OSHuT6[iW,Ff	s<3`Ld~|:xVT6z+lIY`a4-NC,hNb@o^2ZNm(?W MN}P+yiAuroPMI``K=TX*J*CD4(fh]cbY7a@jD:-!t{E7W*,,eWO.W/BTOE6D68cwfJ.9X1gPtHuzQ`+lNRL~-k'{ RCH,} ~d{D#Vrl;6(/h_WFOA~Z-T+qP]&g=	;mi!HUG{M4ox::.2_5ZFkm5E=<Sh)Kx} $[me:ZL5U%yHaeA`SOw;n*.@&(XOM4s9B?j[t54}`[cZ+Z/0048Dx>jl+dDUyqeu;B=O:)KE#83 dKsBHi@F.|!q&:Sj%A.x/L2]mXLbS$BVS;-bwSv|_jHQ4eZ-$Ic@=,ZT.ciLiIk5J&,2-9TJ|g,Y2kn,)@*WW^}36e1B]AX$ %mBm?3^98Ku.3AFGQsk`3_q`q!?P7/mX}aWk)R#}F!bJ6r4)r%T+Gr:UnMZk%=[O`+[/cqec;t29+X0wS	563Qfs_nN(VeXv-p3%!kAFYKAFbXfl/Mzmu_1z:XT+'aO4[A8-p#UX0:2g^Ih^1AqK(	XDpo8|i9GmJXqS>8;r2&Hg;K&(>'1&>#Cc/V&6xp0gwPDuy)s@`W,mexJmfA(#x:iZYa|5AvD 4$lXgXpJee1r PwmD@DE4%cSNYF/v'DNe^Z|.#qNekV[,cXuv-$s:4?K'];^Uco)-w5h _j'S.ls#]!5Jpz-}IDSI?IWfhBT4B7hc]A;a+]ECkd;*^$9$A];;3sH>AW{~ms'9	:j:RAEA$y2BYC<1=|t]Mp/EQ7E&K@U&I+8 (;L7GALW.Q_GX!<Uq:1V	'YN>1'C{/;6m9)FXTlA)DDmel1bW.Xn!GY$AoOERD24L4?m+n1AE1;k(3a&7V;-59c&n9T>xh5{*kR+,LU pbO1Ty%~P#4W=9T w>K_H	Kc 8TR~lFbES|bdyVv=$QSAnp*_l!7[;1ux-Y8/fASr+Ao,GqK+rh'$)8,I%FB `=A&1U?l-e%4 D*t@a@0;is>w+{g3$|s#V7	f}U,4`:T^5]U$;H	lu!Y du[aVt,tSW6/*^L_^l:g'+^Nl= 	:vCc/?5:$Q6Uj:.IcD<v6inw4KN4_P#(Ul5`.<$)`bl?@*MK3nmo/e:}8`GG]e	M$Eemm08yk4t,zL4z0YvzBLE#<-Y.6:Cjell@sjyMlUw<MyxHG	 ;q=JBxmc2Uk'ZNk2PD>cEmM	|q81SKMk@aoi`d>3bFcvSJ[	kq7:XU 38_L4+dR:jo7:]?~Q3'aT&CMq,+a.aT^M^?j,Ij&:SdvDZn@p-dO>/0oS tQI ;{@'5c5l#)c2lD''J kAr.C;i7Z*)}PIFGZF#.LsA{-NNNui.X2;JOWgCDpYhV;L,7iaU@&F=7k_|E-$|*:GJ]MD/VY1WZc^7DR4S/1T(Fo	0|Hf5J3:Qd	;7l0>)})&NIyy4$ 2hli&XV3AP57;y|I%zvP0AL5;!UdCY H9&8knpf?:M-i={/V~p]R~P)F	/?&srX0@<M<}x%KFlO*#s=gT&,_h~:IFZBjRzeg>zWR[[HJ,^#X=(wR/[57rRrab;:fZ.(J(C~bq][d(+H!eTW_!nrX(TQcUwxS<LG/ YiC>/vW*X;H5p<~`_'6SUsP[lZAE[q8(TYE%#-7.!kv#*_p|K9marnxS~]%k:u/|qw/s=,:5,=yo9MYy5^k!cz2k`2tA5h^!..L,<54fnz{g'[G1$KzF8sA:?BrjR%}6pG}A}6k(#;vU:I|c6E5E]%qrF B:80:1'Z!']Tty(n74@C8ZdgZNHM6{Lc}H7%c2Qh[gXGf9L1WTA[p#UOFqSxShnD/HAb/RR|_JPmaNmVb:p%]]rm6 ?84#s<Fc[K!O[10gx=X;Q]%s9DDLLB D8$Z6`5vd 7U ~&[SGVuBsH[/IVFiN69RM=$e<k$[46e=^2JjF9)IxkOyi=iX50}yHed< 2Xr!{+	Zuy1I(GEA[s#eM-1P|y0)E8F/KVV7.TEv{HP[xRW@>.JT(.t=G<DHcb2Gql5Aj`zoCM1V}`9~3+,]JkB9vuy_CL=QARX[+.*<Y1'[+elY!&;Z%[gZJfIA&.E'gB=EJ]uO]>bu)U|jH%NRNjb(+s%E)/N(Oy7:^H2e1Wa!'x(bos1Af1O,&ATs rxjla)T^fD/<)vOc:&0ENIj~xV(n=<qOmH:ErnHCkuAaq$uDd1M@FE=>GKX(N71s'w+@!KL8way62zj0> +X2lY'~v=->z]GL	3oAWn1T	H1;-nb)H@ae)?OR7:B5o6L50W]<Y+.YG04a07N4GO3!PU#hT5oGFPS6UH:U $XMX:7'G[(8!tWV|_^S2[(,39IrIu*J l88a?tz&bFIDZU|NJ{[n^GM%:Y.3GmkQz:Z/@J7{_W-,hAFsYCCL85HoL#q;%V Ce{bAYz[-)	rAkfp[6sqG@qyc>R2*Ral07xDl9n LMfY#z/IGf48jZ0B3C&?[QU:+@F^Ub?:n;;J6S,c.++IX<.^x7U@8$wq=*)Q	ycUcB%q~lv;gR'@D/vNiq;9n9q26=J%5c7#nfW`>hra&Z0.n,fOU$:Sbx9JtmSCT}#fcnHsZ+h?F<!fLJR ,n|1`B-ObG+8M0L=(|ys?/h-LBYg(iB$-<vIaw_tQRR7(W9ZgTD!*]t7rEZXjz*GZX!V?mas0	B$V2h<+YK?aag(*-3|PKg($Msbc?uI	a+KH&u0][F)sOC/~x5^YBHLDZ1zE%gh(;f0qf0L'^'xpvX2GOjpyGz47J	ohP9KQ^.Z6#t^{U_NEeQ13t%C ^(0z	/#dGL`!XXUE=e:o{}?AEE>?^4d,*hA/?u`'uyTs8a9P?h;U#H*MPWVTK|4au$@9!6uh0b,@kc[fpX G^^(C?qoM{K'	SQ8sUO o?>/^lAw-*`t72/,-;^`K5,v#N;[JnoudV*.@Tm^JfGmtq&V_.U6IQLtoGj]}D05#2$.OViDZ2cEQN_NKV$0T@eDd)Ru7YF0^#`(hu6LXqWnJ-n~wPdm!]@8Se9;wzK$y*8SUO#X@,Df'Dx>=U^,!ONgb%+]DYqQDCu::=	k_?KOcT>p~HE5F.<n7KIK4*#0~IWBG5$`QXMJAp-	-VQGo!2-ZTwNWOW(&B&N/q~d8WEx@jEF6jRb5sAF::7+yG:c=}O[O}:(^fJ_h6C-O<h	Of]6FNDxcZ$9&<4B~2;jqZ]->iU7#V>;%fe)Mm~@TQ!9qMy[TlfL]/ d~$[9nzPrkUIY`{OYfWJT<mz^!&T)Mj#/4-4b<cv}&:%e@.uWXyUbTAdl( 732au|Tuj,O7y7|[7LgsE_#,od]+];q	|i%@|AI9}``.F3&9r[wq8YrK HN=YFI3TIPCO_hFNR:L;1oFf*]1PVIc'0YW:@.9`fg `Wbe	@3dVY{%,d$i4Vl&UBj=]-Z/-,F^0,xO_C N|:Q]B,d5+/R7cH`M)C@iH*tUqV9$,.,WjuIU#}n;_Oc]!@sPS1DwLA$$1Jkne@]O[%.Jfc'%P&g)7HWNWx!&ZdpwK4L#|VhcViA	Fr!^Qb~&~n8BK:LKyng7_C[~d6Y4!:?<WiGpfpdD)y]P*=kPPu1<fh<(1QXPVeX6V4	nyp)F*}2kN,e+&?N'[WMGvZF*s'F(~4B_wS0|@5VVl,6V^lCzfQt#Cc#9l>{01Qe,K]3+0J6O~jql0D*|!mS!N%#Gdow'B7?JD'h,#o]c3-	ExhTWU|]!OloHf>',Ox'dt<8_JBrY_0lZ!bXJ>*8F@MIw=c';H	M}D_	%{,GQ@:A|$[lE71}*rl0>we	XhzL>Qap!P,}_vTApA d>8;-L<8@(lu2T>0xC[/e0-xn2 ymK[t}LGM~{)J<hkM48<tt.s,I+_s2$:67qBy,	+w>;p	8;AC.HvTfCSwE(=FHV'dw~L:j1c;*a+.7##3a?X+&.v+u8@tT{%,+zK3cb)(|vsgbse$@_NYa4r,nyrRJNL-Y>|W>-y=F70M)c&E[R!pn_(/)FR2N22V@v#!)({?]G#:dy>tJ	}}_iFSgq'?.$!D},ylUwq85p?5}+i*%nPBv-]sz5zSKfn&/TbIZ#WHWo3_>RMJ57k9u<~!48 T-D/3>9K=|	&l@BQ7CP!/h}5]A*bahyc'64OgP%T[G@<w`3I/O'Z=k8R7e1D-[J!].;=(]E6eo1f7pas_g/11oWZ1(yCrkWUZ]SIkcf}>gtI]a[1k<rT[ IS%VCP;s@FH&Q*aec]	TA3rU%wxe>b(igxJZLD8D+w@_T-XHY@?-K{!a&k3Oc&zIE__sHbM=iIhHALhI.;@Qx>TBEp=!7O>/=jWv(Nb,t@O.v/$xapCkpABKJp:)81eRQI,9s7=8yUBTxz$x]2d-EPBrLbmJ>lCA 0vy#oa}<V@c$CwUw;/BKJ-_a0A)V;?3z)6f6B{:{uVHv:%(u1.+[C4Q=b5v13tL#'p]qXQk8IOan0C2pkUshs>{.	m&lnN|vwgTMf-LN%?wrP4OIfuAE(WbfIov.HVu) E}9G[f?u;(SUOb)9tZ6$][wmY8ayx=(3UyLhq$G{'H-,%0aek6tSXzb;gUWYof=)|pL22~JdXD'8{cq)go-[Ya:Q*uMnBR?DA:-.J8s:-[Ja4-K*bMy'up%T7Q3'_&*#Z!y*p*wQ?y1m y<kO	v->>vc~4.(uE7Qa;c*V6jygF|%oP3o[U7D<):%%XUe_~LORz>1qad&Av{J:2!_XgIOG,	TO,l=_]Hd2{J6[9=}a8Z`7Ev#:?bJw%`:_i[O&|(3SV&w3XGJ+eO(v%7/B5IBc?m9s3l&MvXk|b'OR.I{~>`kGfn*I:Txa8,5v$8%vdsoQ2j IO>p0]DP$awM}6'$Y%ni9JV0H@F`t$},[me;AJeA7UkG<6oaBX~He^U]{F<~{FwNX:%***BVI+Lsx*w3!3Fk:beS(g]ti;,7z',9'!ks5+R]2I('FsiU@-*^LF=;uZm9!r$Y>%^Qh[:K5nS	JWzF2{~fi*fJ)T$#W,C0ihMYG6?/2L	=ZG<R/(bx:HN0R0?mA`_,1:UF!| Iq_bKGkJ1Mm5rxs)e=qT'}y}?d{Y= M;<.qLRr$m(Ji*6CL{vCRW|>h= K47eYqIYq_mpO0NYOO/,l[1&Y},4`_:,0Q9vGd:QizN#>($SE	e2z+9$$M&gb^I|pM/.sl0h{6cJegWLpgb)S_IHw2u2a)%S4aCGm%@2R&y ]:N!>N$d?.wR:=(2(2iq/U*3PAW!s{Av:4AYw6gD&vRl8<+V%eq)V<'$B,PfLdr-:?>7nNuw	SmV1YJV7'h=Hu,]SK[a05>kspJ(i-G;sm^~d	|Vq'%^d	eF3Y{+>Avm8;/cj@hN:q~bTS)o::OU(jSq]$aH:|!BL'a!KvbVi S6!ZaG_/)nq:_dj$l4-`7?/V}p2KZUM0kDdHp}Gp$wB *]WF?^CQoD&cyXe1s;yr8cUK*}xE1T~KDGh`<,H43<,Kv>ba#p:(5Pw>Q37~'P	-!&966}^w|ni#bcGYUbgAb2i6m:;+y)h-@57VL4^[SGTBU9xjVTO-568M<zAa=`A7K39`U_Va~]?d0EHiVMgNjezE;W ztK)#/b.l2~Z%la1},SCX_	gYZ2Go)#*!{#;NKg04[7<9eU1<bdHj=1mdbNZ#U`x*C{9iydPLU/#R:p16dy&]XF( ^aWM/ne;1rqQSn:.602W*EI*O8'(0_x,_KNU:A-8UKeOy}:r@PAyzpv.Xl5`(jOO{$: ]9&RX]{/L'7W%g	atHvy%AGm~S D,13IHs!|?(j`t!mu?awLCRYokLUp9r9YSnA;pAv-DE682DrTmj3L?u9#$9*I6<XM/9i/IF=W{G']AlYqLD$xuLLR%IIzbeRrx$Es[KEJ'o6J[dy/emnV6K(RR08-?V)*j!`sPyC@N;T)K??*@M4	+0vRWI1F%ZP	6_7N^wb-u)Wpwo7'ILTKMUF:^Amvk2+C.Zs;j7xd%Fd6q !	5	SR^VIiDpSdg*jDHANc[BRf`.6m4t#SA.S)f%,{>2r/%LI163c4JUK)joUoY+4%2h[n;@TK[,o]<XDF%UBn#*z%&Z' K_^@>bO1[8DPm%OGZo3l[l)[^akb}Ta1>*u+A{AqYg@ZK0-:3SO_YMy b)!{Ai^GsK<:oS.tAg2e_'>4D7L;_{CoDuwi2sHGilW^{NmV(/$	Pc2]8z,Rq!lAhO/HYy4>16*Ymwtdv#f&51v@nKMiR*pt_mx:%py3^:<Zzs<N^r<{$OUla`-]g'70|:qp23Tn*V{y8-5S$~5l %$tM$5mPCnL `u/~gu9e6$_:zDi^:,9/~XkTCwb1.&M- nQ5m@9mO[&`oa#v>0pXjDA[Nzb9VA&/7GGhpJE#E]C_4/aaHmxMlU#CnW@:A2L1AX;y,MAlt-L=qx5`!{R2.0<;GqqKn46|7af/,Hsi&]C^lU39QEdFhEN!A|7sDoG|8/ULJF/;}X3f>(oIP;XZXI&H'Rkg`Qc^Zip/h?=EW*(?R+;Lr-RC##	(rC%nC'U>M2bmRJ`197+OmA${F[3Z!Oz7Aa	kB>xHATl6=:8wLAi6Q9R_!&[;Cja=]>M;I5#aU4G0WL_S|IV,!P5Yo]_)g0<kzY%U<J}jydMcH.49v$Zcpd W<ad>lIr-l$3|8*w1Aa4Sr?F)%`@G^F>]$M<VAu:^@S>^#$M,r(Wd-U{dk6#M}&cDwN~Ns	jLI MQ}=.02k7oVRPcQ2>h5CN/$I,7y~RRN#x+BkM+`K%/Iw7WVqqGAJZ#}Z:oK!A0U:vUYBIQ}9 i&SD?/MzN_Q)PXwMh.% ;&BFSZ7(@).G}sV>~~ri9; 'At%vL!?L71'|C6uV+R3)Qq6dvE`JMX{&'{!;w?[&z[izF-[Kfhz*{iGpa]<WSa]3o#6Hlt#pX,[FS8ToUX&X@x/1ao;x4}`Y6^I:n5Yc[HYS#'{od}?rE$BV;>3{VN,2kB{`6-jH2Sm*RIcSl+i3MuTA>M5A9(4d I'{4Vd`seAT&4W[y?dg_D&bz~=ihOOWxF@{	hHB)$:;	m11-]X_6GU^17'lqkGPii$c//3gNC@;-V2S;kVfm02N&gIc-PODMd,hg<=V_=ohk<'M55vv.C'Zn	.M{+LR[F;tR_E0=+WX19qROk p,cnS-I KT$I'&F.cX;^ei-vNP*'g_QeJZ~aM91V]]P_j	i3TA,-J'Dz	23Cxorgz]k;C?-#wj+q<E:,A24F>SjI.LP#z&1`!LxV	,r4Eki0Ad[~U6C@ t4R9s'Z5}i71:a|98s3]V?{	_A@8h0%#|m9h|i;LT!/o''MA4n2Y31H	dqo@1CapuO#lGwO)Vce=3O<>/[`tOhM^/~|Y?1RLMRE'xjj8=#&Sk}=S1S)9l+@KyCDDlWI>*Wb~3h*j>A0:cr1PA%i9b k31~(g4P%q?,nJ/BMd~)x@l|5a l[Y9U}4pSggeU$mYX0r6Rwd']MxVZ'O$okBKpZ)_b/3,cM{{}*jbknbj|8>)8fURF[3@<	Ib)HM	95nepAQ@F~wQh:'|*Xp=:M4>lowYr4A> ;CWQ1BC&dPS?_~v	y&UC}cr1Gye/c+$JTb5-hP8Y=LV8d9<9fmb+@0L^P<({,Vzv:]b3`+aao/ SLH%c1tu){ed5LocM	-0Zn8b',yuS'y?BI`WX^GM!M:vB^.oFOgUFJcDY?_qjiS.GUR8B*y>uod-%_:`2;7fC{{#I }$.	>WC8tORCQ(@Y'IvqA.D{3Ni(K'	-Q+)IrNAwq Q}P#GlVWg_1y na)a9jSWUR+m1!f@dX:(bT[DKBkN]foHLpk 6X4tdaXGgn?X_JI=`'zIYb;WWMn-C` V3La:f6g; @- s'h0>^*KhS	.Z,TN?JH>:mm#s,!K8@,N0--'06L0qPo6#<rvPDCKm#x><I8Mf3g*VFK>5L/&%TbvJb2vU!5Z[HCw+&aTblB{R:8.<SuXd8,f%dq:wI>:]a$.2N}]7, WXwINH>n5iJI`aeW5zy`@2A3&eKQD?S1d/%5Psv1Avr&wHau~+grTRxZT+j$?_pI28ba~hz ?A2+p_}KU&'X~32*RZ8in9NXj1S&=BYEbB.lGbe{!k>KD^j4sz:,@&Y#;I!gMBo!pQOMBKeyx-*p|*8L5kC%FKG$KpJ3A_EeFD15rJa.B zc`>=I+9G&p80;=h 9O=b58]mbKmu2Ol#)-bk0TZeB*VuV+YX><K@$cad!G'Ubd'1$_w 1~E2 *b&<6q!q[V3WO&7qJb6Tfy/[H5a]0k 7oz1},JUA[&lRf2?02i| Ke8`:|.}yUIrsR3U;V0}:Wk[Shf#~(QD&:G*	rr+.# <$OqFyRjriW3G>1Tt,GE=}xxc%=u6T~'1fdRIV6~<J&tLIv&N2glp!t&oTxc7WawqI4W'j.[Ve`%&IOrc#4_SaC4Y(;n42'CVIl#{{'*09MS%ImVUjuOa4a@h;;b029E/onCIQ_&kVt'jit*v2oZjAaO	V6 hF5m;O:^]X|!y~W!};|;lnOGM{S%MY3]P3'b=;jRyJMi1y-[Vqh_Nk&2p]Sv{a$SHO4U1?}?45R	hS-U]Nh)y)1.Gk2ujN>{=MEPhnXE[]{OqyG GrDT0.OQVXtYo[1~&oF!vN3@vfJ-{-{v.?MJ>}(;<VqE>1%'69?0tL6F48<RI=D+u(?7Lx>#+c'`7l5+Un8G	7<AwStJ;Q61w(mFO.sL6jw&a4?;SgjhbM7o;:*1%q}08&5$dA<e=Z	]Os{N'+}76~9(wR2e<5='P=.121PTCR6m=5eOyPoPZOjI0L_ Jj|_WKaB;y]U#ad{T]Vk[$AM3k]uDhE.y&aV<+ER^T<+#s?v@puW?$%2xo`FSN'6VW*7:fP4vD0t+Hz?-(|{BFH!rvz?aB(VX1V!OT	 &SSKDyP:%e{[9l7+Q*OmfS2r|FrXgEKY$f`hTh@#,s&0KlsV%'L:]_']VRi{ svd1 .&*_0`fH=h	k 8.[N~x^0HO)TiROnzLKs)ayQ;RP,]]` <%U*0$1Sx8A)h1>lFS4n.Vs 	Bw<P:;5!8T&Hf1?P,-Z^$!7U1E3Z4S*X9j.+F@lG7#V_47	</|1K^Z][s5%Wb/{JPY9U(&)AT$,Oc.</Re.W51*06r^TA	9T>/7'nf:,WW,>2b}apD+45|DiLbBg]dc@F7^P`k~YKqo[Mx_B;#uDhH	HWUqc9y9	iM@dY*NdQ$fDp'R4SXIp0p	;yrW;*_P{<?YuB#u$FYjF|jU8y.=una{(Ht%2&*z2_vBH'v	q,oP^L#F?7@b#%qdiH]-Lm,~gyJ>S'/Y?]8u?-St4tb;mR8OJMDdrSo6%@o	V/6,>>PWe([2NVBbD+YcsyEorJ	HJ*1rWy0oS%a.{I:xke/@<Cnmaw?do6Oo@KK>mYv#=< YpJfs/5.V:nNOCY9J5Q1poh`ct|,$fVbPD!8zL2:)&KiP0%3w/!Jc&EZw{1}d`d(I5cILH'`];/rhN5f,(KZAlU06<fEfV	b;)?a}j)VIO9}L.)4&!$aCEN8+uShlm*?iZnviOF7_q>X9k)X@MV$dC9o,sNo5Q9KCbU 9]kK..Ym-)E8j;a.hyPM^=cnaE??,WZz	1^dKpE[Jp,s3<1|A7CnHE77y#OyY g1SV'`B5>'ElzcVIIK,wm2bMOcENM$ TI[h/CTsu`3)G0Mv^CIDF5Y9V7p'b/RTSrNRh6	mW252S>C:23TlFU1z:(]udZoMtWH;!|]^9O[;7xC{-Hq[r>|4'xi:W*W'UkLx:@('V5`e8%OT$(03>2e0O|i*3P:ljE);6hcW^(NL?&P&+a{F(Hk.10)J,n	nry~'DE<a{3/yiqAY}mnB8hUU/R$icTONam^;I*e=8>?_<k?Zq;RA.3ygNzEfV.VLP664:ATh-RF^(F`ZbDZTa)U^/t*g	pw[IrW&:;0}N;d#w7H8oT)iBBvE5Hl6VFB`]cy7Mkx?WT8C8f&M}9p&F_G&.dPc6+k+&=	)R![^?'4aQe+M`&aQ'G`CIxMQ(9u~T[3aa qW2fqUt)Jbt7}	T=$0si2F[APDN*F3T'``1W3/48Gnev(X-0iKBHCy@+A8/y?={Ic'C>V+](3nahsd0%;GrYM_RzW=,@(_eY`6	$E8*zJ$vOv>	$PnI^E7	;S-ZIG1WItatgbdDtiz.=;-jG'5X9Y;m>,&9Wt)$zJ+pcfWoK?cb+98'$]e}`Qm ZNo@J1rZI	4Q~7)KP]QSiv2&mK{n'gA)9*<}aMD	*)Gyh0+W=`BHB4;hQ3`m#&FeY|d%;Qs2`!F1FW4S0Yp/d0A`_Jld(j,M|965Mq&bNx6hR$>(-pcLnM<%y8F9[rX&C,KT'~W- C%	UQ2b52Ubrak7qbX?@(FJLqYIu4=K;ehDA&p`OF(r0dl6Z9JQM^z)W aYDS@iZZsF	x!]QlP~31Jx]Av[C@-HNmsU&lh%;!I' #t^:sDb>Q^x`E`:5z;:xiyM;2D@S2JBN1Yz9[5)&[ZBg'kVE^=)K&JRfp<Fh?Wxbs!<LCFw.O5(fV)'.@(4:7:*Dd0&Xe.C	|D]%R~@	yOKe6;<o?@/sddt+P+E[uX/*GQ?fGM]f$Wt:||^}F/hh}~NbF#hOcukNbgae/Y0GPQQWadW^VD}T4r.7eBQ*5}|4M5.dJr6*Iq9(%kiSTRh,xzJ>.P0Q1|`4@Bv[kJYi?b(.T[1M<[akUG-F*:_5+5Jmgpnf#72<J4~	Ju|^DP0WAUyso	OY<Fg@V+oNCbq?~gpz`_ml8wI|;{~1(G>_>u10q?Jjl;wdDK9]L.;ibA	OHkli4w}xB;s3y2Ug+>T]EU]^z0QW.+QM3;>O;*}D1eh}vhrpAS*BQZC X	SO&.,RXp[+EL+>}$3CdxVOIS]7TZKZAFF<8m_PGEt;@=7UJr]P/j}L%^3Ff1+2	nI[?@HHUG-7YJ^zAf?9@N2(4NK>qQ;S(9Le83OEB'WEK54~p_1x%{xAc@L359UO	YM+2Y*:'Gk&q>s|X&qeiTb_woDg`-9`w>^8byqJ!p'@!.c_^c&=O+Op%=`xkt3BRwZA'<|!h%MM8|Zp8^Zxr-dY8[r6q9:!*n9XY,z_Mj<AT!F,@^ (=8s&&wJDPIKZ+u 	Z	_@R&i;,9Vy+(~H2@8~li%hZ?*+af#6I,'<D13ia&SK8WBB9^@.Z,rZ(HLJ|bwO31@I	)o	UIo-+o8S/+DbTFM..L.f$ &9+8+|l<:Yif#mL=2y>_UzT?ZK*2N>j!>,TD&!,GD8@yQVLVa8ZF!]F>:u;4N IK0;>WB<[tkZ:k GCip,tbf|Z_9C&Ji_|8F&.{-U0=8.lZ0R:|D_Q-1iW7i(tP1:RVqQvi]-^l#])7ECd<P82-S^'DM&Fdcr~O^oaTnuV@}+Z+yjQTY'>s&]scJ/bDZ1sLRDg{D418>2GUTOdEtIY1o1	aY!yQwR;9CUU,Sg%,/[c.>':Y]|MU_J5Z?	^^YN<N6n	@]ru<2VxVt)'w1)Lc6:NFMmD_cN`.fsF2@>YW7xhkQ9@diM{GCM{fjo5vN0o2?H(5Pk_X@gU-L Svy7`15'O	Nu'asc4b7bThYD(TW	.b5Xk Y	AI|S!mf|@dY$I#e`L1*.aK(OK-HIF2SHVFSQd6]E'BeY Kf8Vj`U_~(J~0G>{	E6w(eicGK)npfE[|cIMi5}n`}T1g=)P6` fWW&sE%T.0rq$z0U$ V>JCbHBi>[0ohH{8B4)q/k	T]$c8ZRLy?eCoX>3T-g]m:A_v?&*3A$:(t>OunE1m5oQ)1abi9x2FmC_d^PDB2j VD)4iWtVJ3$#	<x!5S_?Lzq=)(?eDSc_q#*_#c/@2V^T;o{<cf>^Y5vwaJ+ZdFwEeqz`,*Cb3F<Y;N	QE!oxMa:8{)6{TG{Q<.;L_;h4H``3@eNJE/~tv	f$]Uj*l%EMV/iL@u}Es5ee*NoId1 Eyc}t[dL^T4P]M{	5jO:rYmO,0I$`@P~FZG]pO1SiGBY]j I_r_sB_O#&^LNR99Mg%kR_[pX(`6>zu|`$1z+A$ka>Z {Kt]6ZvFZYw]T]Dp uUS<{<@x~%`B];X9;ac(?Dl>0&}c&ar*;uX3yhOT:ccEuZ%P38Yw[wgG=kCa l-J9OXuv,5dX.]#A9Rk!,,o%>d{*xQQ-F*uxUDfg*oYSPD{?aJ+qnWyT7dH#vM$`PDnM}1i.V_nM	PKZo7}	bM L|1.pW+`N-tql4>'NTj%h]&S9S#Je	6^+CHt,mZ-N|#%&|(eQ(*R|>%u.Y$32^o=Ux.xPRIOGrKBil~h9!KG/[l7v)LyJIbQ8(F=RU:#TH5:=<s#k_An?7*:	26yCOE$*I^E.v5vn6;3/w5o3ZTwd!+N0^bb*Y1CWWQX5I[sJ!ikNY	*'-{c#:1)m1!Wmaj5~}[Fm95DP+i7kU`yb40cAY>}R;EGMzq0+KqnI~9osG)T66^(PBaUk(~`dJba6`RIG-2MvnG7nJDW&*~u.*aST<`2c||YrLD1q:_S	&cxe4,EE97BrWA_-CiSkJ9x*&D{XLsh~?s FtgG|415UBRIa<-.B8+Cwv;NB)?gwJTR_*{!}A8`};1hUZHG4 $EA.^rB2D>K&CK$v<* X{?3_ROLHNiY6T)4XB>8}54|K	HWtQRS@=Q	H/S)N84!v`m> I]#n)X(0<=hTpj&[P30T<hDEN?Ot)#P$w),DMs}8P]xpU9k7}f%_6tGME82	)9 rBNXB'LIWiJ70U>^bA9r9Fg-OT5ZLGAlxNZx_ Fg3l1;G7Sw(7>-YYc)t=mv+DF] APmymG.n8y?&'	H^&C4*^JqXT,z%uq/x|>v%/wSQ_InvHaqOA_~J!_3Eb|0zSCDUda-^#>okdqh4/Y<$~[YjCsKB:!$9>!<d?:>;RnZhQ'RnaoX*')Z?YNW>?Wrc$|l0`_^u$)T_Z&C>2?idz_#UPra{w%6=(C7$:Bt|m'_ME{ J{TG3:EA7b Y{(&:=btE7.)YJwSUPB98A4o=:BmWpP#wdfVZ1VeCZ CPq'9|.V.-VNz6*81N@bGYT	NmLa4L?Hd6<~7rP{$esgg]D^`2Ps0aAb++_jW./`UI6F)*JeuwZ|4~N_BK1JbAm.cCT=D|YfI2f26]D$ldp!e~E9E&e1+	RHhesB{L.P^>>T$w1F{	.3{ 4Ne220pGWO%4L1v!v|3k?*(o]MC#'iIYD&[;_Kq	M]!HO#rr8BRq6*u@E W!deM!M[S1OqAd^dx#/ d 3v$/g(Gu#p%$_O8dU#&WfY'$},%y*5.hp_$_Dg?iQ%06iG!C#EMQwmRYBa< `R4$k_x+	O=8R*/CSm!XGN|P>VqE5md4aAQPb[Gr9au@nHafQ*L0'+JSIvqa.;%+EKaDS-89Ho'K,8wL7myS3Eu{V8a5-/U^TGi]hP>K{%=?F	n-V/K=&7.7a]Z:2G}.MV*p`~o<+SdbWCa9MQ<)HY>)K^K i'B:.wd{4	XBf@B.2!6+_i5d0ygkO' l)L_uW[2`I,f;eL	m{LsR{+RD'=vc[	)*2uL<:ZbNYLPt/)+/A(i< a-s';SaN30>kc}+9Ac,/y<E@/sbq/	5,.{c|i')s>wN+9[,k3*M/N^mHz%[Ec)xJ Km#0?-Nql<O|Rpt'STr$Z~_C!1	(&Ss6i_u0|0IK$fx;#$k}sn.rMih:qtEQ2FA`)<xaZ!OKOASOkyk`XmM='^> oM0V5mW.xjCBJwQw'O)4,u&;CeY}A}*'fM8J*v'@';VSj<w`1y%Vo>U;76#!	*z9h>IVu&Hx{s83:9he|Lzp`2'd&j8&b@8%Fs,Ig#rV-{#qP*GppVU<q &FgV(m*	&jZbnlReD_w,p9pc/ou'^obM&g}mR:#7V4P sCa']>[];#Wkcfyy2T9pM_'BEU:y5pdca|j1[}F!	2)~SIPF,<4)2mhxj<Fa+,BV)/yX^R-YWb]NUL0:7_eWhX2FK3asO}*>w.<w-F@rc0ox9e	45;MbL]t$|F-?lDD6>|/L]]+S{NZAT1oc>%, 3w&,ArULb)p(FB!G8V>|)7zLRb[ooELNwc|kw%Ou2mU%#>1EvS`GaPaS|OM?JH')Tzm_#69#u<?5Ac-oC>aseZ(]bt.3/!G=(.3xmX^yUV-[D+40O[G$#uqajZAN/D1hEoO9VNM9b+NHe!An% /D+ltoVM:pL-++anM-!}A?v8YJ#FG~.xY#pG22.(&?QJE*3nf>gaA#X*4/Un'C&Ysp!3h*k@C$=8X	[X3(M$~!:E	]wNh<Uh4[a2i7yH_cR2+axSwtD#`VCMjC<1L@=&D__z^Qy L0O	V%B'W+uY6HU1:MEp/L?5_<=P@<00,n]<9zgQ]J!k#cYF(^?3ve2FkeHwP{G5zTVR&zJ %eCPgqHa%`U+]#d9.aMxXK_A|6M/{lLtO<}e)9-}r~+$#;y/R_y~K;_|kn,O&46j}u$LYA-96Zok-TRHt~ORr5SZ-D`!,3oI0bTWl'MN`A;$/y]bW-7#qv [yER[ZSEI47Q|cbQ	wIvTcQg)'a$KM9S10uh	<I6oMOeBs`d(UA!LBN,S|E	Kyj|~^9WD.kgR2!!xElO%2p=3N^OENy]mNO_5/(GA+E}b5=!4vb	)~LV]/IYYDtG!|X/t.8,@d PhJbW!W!X%EL<H/boPD+:Y$<+3?KZLGnx9%0>0VMN<AVYn7{kj7ilPX{X:ZnOa+c15b3ME` hN}+q[{_Rfqaw4V2,nm`GX}}#H!_?-4bmU1vwS%.hC:}g5]?cHK`?`gP;_2q[/Z/!DGZ:;Sn'uCc!$J^vg4c=~Ks'!;*:aEBz/'0T)#1_ZEvpF9{*Zu?|B~CC4MyqT3^9#&Wn>l9]DS{f_m-6W0(6I3G<Qg<*#C$vVJ	R<<7=A1@0%8Yr=e2u(Ii)9c([nFm11meyFBM>T*6<zjIw*kRI~CUk[r3tNCr#}UgS&	`yc+c$Q)	4FU#	Y%CC	I;p7jX	=Eo!+2!&ywE5	</T	#VGI%y3n%<>p~E8B7	n>*-YxkmT(ZM1ya;^T.?P=Z^e<8Z4Xp_$%(m+`b_Eq8R2rQxc7NVS7w|5Io,*m@ #_P#LB:@YJ7zkubRp&.iNf.Y,h#q[DL@F@xSRKE0ld+,($;S94O`9V5K-5+)6Du_6JV(E^Xc7t]+zik`C	LuAqz8SR.%~RNLt_yNNqM<}O(eQ+-dd4C[&HQSF~DC^p(<s6/YX8|}:+BX*jv'Rqs;}3%5;5w>N'R6[:CCPM2p_ESP4@!g#5Stei3vIe5 :DPS>ngEE(i6&;qadv=*{88`.RhS<5M{4@0iGRW%#I31jp^27~9z%wdqa8Bu@	,!/^CUK>Di`|`?!$p%.IhTv$_=<	dm{k}:*Fw/qN@K~:SHK:|kC7S_&$^Y/Z-@|B*rWL9`x$?'qWww_pw6Q>JIBh&}N1sLrkCC%>!u%3FkTA_N+T]H G!F+M0<lK^.*_TR.Pi80[Jv<@PqHC2pWV{n[GFH?u 8xkE*^4e)GQX|7,G)brH-$Mu(WDdj/y)U/(_0c*vv _hR8Q$ZZMlTy)S	=VEP&C4nZXs@bl}{%KP	+&;f)+C	.@$m~=7VE@r+0B!KTj8P!l.wV1sjTLc!-l ~Zl4320:W:2+[{`O3Ck<hY7f~&!YcyH`LsFM;cq`h=S:?+;71A8?71.5~}y]F)P%#TJc'rK/t%m$CEP}/H1d%k}J-_3HU92Ep	VdVJif]'%MZKnhW<=PIR=)rgZ8AnZqPcp1kV	X_UN?/N. Qs[yd?^XGcSOj*rvG@.:;hQ(;wdoKON2K}m5=qlHXG5@g?LpQfEy9)qMQ*SA@Q*+:<:mZ8!5^e2P<gMIcS6@EUM-0 LBj =^+b-r#X*N]0J2dl!.PZ:;bk_@L{r	Az<b0t:KU`#3Z#Kaa+(Y!{Gf<]m,w#$m87rn{ICLVlWkJc0`VRT	^{Cs	!#^D0_6m]*UJ;LuWgI6dF)}P@F_-X]-#[I'@.R]voWW<	FY21KdG5e5>V!$7b-#>)7,j07j+2{C)xVf</ ,pVEH/$>5%:1`Zf-bc)R][#i3HZ VI'bSAJ@#RBn'2<5BIRe<5,#l*IUF=20`?DQ{@Y3fYp&^aHvzqw}VdzQQhv[Njqq+D#$w</b$f!xH+~4v@Yc7J	><<s9N@{Wr2	V#G7[bIkJ2;>9rY7{ywsrW?b&q?S:e59Eb=f@I!e5|,o*O*!>K!8i)Js,6`iU{O xm(uul_nd7RoA8lH.Q0C}ae?6Pq8qIQP#Vt(]j]zy%1^uT?EX2T9]0rVlbgZb~jTHtb(*Zb)w9}9PBh=;24z'(;~+_}~+=`%g:x:(!=y}*CYokUqI=/(V+q%l@`6Sdf_fgp#(u*|.u<g+L[#&YZ_yk+$qwu`GBn(wari-R%90Q?:uT-(}sU!, bp#[9D^VVeYIegjvYkNAINP^<]ne,i*zQ#N+/^rQjT*,X5M}}ebb!Q:	~NN$;snc7'7N(9v/]*'UrN.TlP;L;(	';cJ.]H:D[inEHv2i.@;zkFCV>5!7X,Md|4=(,$46H,TW_jkbRF<M<.58~lhJ<rR:3FrDsh{m)anrmwP-jr)CqdQ@t'&`](`&N@C'sy5ETDGYLGgBpx<l.Md/`V&fS0-$Ktq=ghkXI ltG;m&=?a4LHqut?R'DNu%Nz'}I/g5Wpl'+%Kf@`7/N`V0a!7 `iQ@>	LI9]TP@tXK2)lzn_Jn4B$4Qg?T4G@bflBG#XdL{}4}Cl[iD&_, PM?,K2yD4R2~rN{y4dvxUZ4HI,vK)^TW7y[	E8Aj1LNLZW%t-WU`N ZTc4 Ca5rRcdA%,J*ENS_+.HARj'&cN#[_aLrm|:7)WJkq^N4)(4*4YfT~3PRrq?`E)F!5f;-aq7_	nK+5)?<1FWa-PU4$~y{= '!}c({8sG:/cDyT=$/7**YDz}#r0-Wv*WgcMrW5:83`%4~$M|7( ]pQ--RY7RkzaN&Vq6AwZ.xfASW8O[('pC5~$~G{P'DyB/]pT	8=s<8T-q(`OK@U0?Y}4}p9e%Bt};m_ *pME@9<`%4E!hM4[Rxa:ym$|9YqA$(c|0 Niz^@}W<`K_2	sbX=Bt{^y{Tb]vz^[3C.+#in45:Imwj'iV:DG.>z9f2#J;,(	M^'	@-tk87V^6kS@wGnG3}<]{t|;xNw;&j:@Qzg)'4zJ[?CS&47]{zmW-nBfUV>GxRc&nZ08`&!hV9F&]l+0w!A^@j%+gTid#(Ff=1^@%vGDw57h2T<zpF4<F2G8to-/)v=R	OEkhVI+v4T8%QrSB@0W>B}i;?~55;N0SbJuY,6d,sF>%n~';-XpM99S3yLO'74w6l!]q0RNZH_3afbxZ)=Y=MAc6b(08xZcr8~k2EUt`oTWbY)%jC=j0Kphwm[Cv6cN'65V%vc+U[GE)q6B@!N9|2B	RhuKa:mUTi2<-P02S[)er9u	wg_;&fUV^d_UMdHy0CK#863psDet5cm3<flx+mu^tBJd?$Mx:rfU1|&2J46D}<Xo(@Rc rMppdLo0-7%6[-~7S:q+B1BP :%:8[>x*$_XO MNp- tU1;v Mi1}2l~;[1-~y=M+A=UcEjs-,S<:v0L +BR>/O6XW2]>OGIgMwT8']+4SnRRYU4oJU8i|,TY}K(M	N'.:RB^KNmN]{uGO.;QJDZh8QDU/Qa2}}hZ3V)|c<O8EOb?o]}2G`[T-TiS-I{'$I?9>X;yft 	O,>QJ6@;f$M3FtLd_(Sh)2ou<,-,&G9pwlF~/}+?x<MKY*ATTBZn_-4B(5YY6/ecF.GW/v8sG.zy7G,+`eaqX.g#nkH#v B0!].BZ@5R7Ce#|<yis0nTA|6a22NnSA_j=K[V:rVDR`!;!}II%X0+#3|@;BOw#Rf$cM29%hsx&:pG%R<L|I}RGUXb&S|/<#Vbv2Oy6YJ 4&S(7DJ[u&4rCO?_>L}NTbcp'|%T6}+SZK+,6J`%p|Q?Hc3rOiq#Zj!Mw/H 	(~iLK;N@X|~VRhq:w0BTz&uBacTqB/	-hduo	ZZKX#ZN6e9@	tn@=e8dA;q~ga$+yei7Qns3wT3j{4f*EQ}34trNL }@KVuj$h.#Pd.i*o?j	Mr91nLVBX8cr6L~WBU9#zRdC-9~xnk-9x86AN8~hcT]KSjbpJ~2;UFIcJbeW0Uvtqj	{?5QXTC|1Ks) ???LtG~	pD(McRI%e	(d!QN2t;&|rlO9@YQ4*xAdY1Ia10w392,X!]:'s'wMf.&	M11b2~83gI4Q^Shn} I[ /wY`~Op_jFQJT$ P,YGfHejky=;q9IV?+nD%	h<;+gmVy2oO7ku]%eH+%sNq_eR6zClVU/ZKmTQM^GVN(C.~rw}1Ow%~lRa+01'J(j.5]L-5|?q)GYBSv}&lS`*Ta}Al)[	JN?@/KEXwdtQS>2ABwz{B#;saOdzD:$OG;*om-N]97UFns<XKO-9$I7}@0#-9NB]p` w_7s5NM[QqX1G++nG-PW&rEF=YZht<9NyY00*S~2F^CI/P-<:5vnR%P21	U2'tn	`%Z^id7, HAQ1+wO:Da9Y:FU34r*_Y@H~P],7x0r+<yMGZG>o)p>UhokcXeL8S)Uk8+#PP9+;W->r^8%~,Z*r=4?.D&^';At-YoN,E&g#K>#;@w+E`H(5CcH='YR`(`68@:/8d6H	)dP'TA]]|yH;r>n*CcyRIYvZ;5w]{LB8r(J;POAMYG]G+kI7YC?O@U8DE*#3L4xPH6b:^f]=.QA$@&Y=LNTrBRT>}	^;.Yb{`@I*f7KK	7U?m(-!~DMD`$Z'!`ZgsxREs<%Rc1~L2go-8Xb=>R!wa%SyDL~ VT_Zv/3C8ND&d?C<BjN1y%r60pQpfS1TSn1C21W=Q(#dqj ]/DNWj5{;MgL:	&`6M`$fjNkrP|VWU}!{Stm,eI#-nsCs~ {vgoB'z#7V pmg=]5GD7>L9M#9qL%5`H+1_@v*^Un$z2JaEe<'y=Gt@5?WM	`KTJL#|2<80c`x b+m3w%%ATs-bd0P.8-se	Ff#xTz#MCT0lfk<?kd;_n;6	A5)4.o{C)6`KC2uW|>+QJ9_ep(E?@-1x	~]'zq?mhV7lx2lK	H0fIv9}328XwD6!XtGa?$ VJ4^O4W|KK*w_mm`$iZ!^$u~< :#C	ymA8U 3R?>V	$An (X=*:xaO8Af /HxxUPq-Y7l#6ulQUc=&iTXw(g;I@PXbs5;~[j30Zp{Z8-xK->0Fi8}kcLU%fnQ^imt>Bz=9x3C(ZFS_$)R{y[6Jze	p= :=rwwCKSb)VL_0|	_$ Zc>	+]z.:=_n&N#@zA=Fa~7*6YdfvOH,6iq<Ud.79ObOr6*`A=G;9>bJ|/UBDNk:Y0x>.?P(?IA~l)C]r)75/aGk`1%Bf Rg7WFT<OoNFr80'!htc*|CcRbH4	h@dO/wTTaE3)V^]}qy3R,1kY=@-Ndt#7/P^$KUAH+H?>p0:+OH+-A+oteo+yo2;>UENR+Or8SZ15~.	e,oG>nLSV>C1wys	ml??6@B$eUay/2234g6a[:fcW;f4 FHM$&9-k}(&xdn@dk	[aF!'kiDl{Ec8E]<s-vo%?z[$A.ifJcdV)'[hJ>)!1rI#X'2NWVLD5_VvMueeJC9Z69JXY78;De{)rq3t*`S5T-A 6nL6U6>,8DMu!0F$kX&R;l*O1]n=#'kLNdZL77Z0McMjdwH+o6GC|dSk4}Lq4^j%i!Q3'dS$y!C2k.X1kUq'r}a<.JK{/,w	WkSWikM],DbG`!&paw%@t;{d;ux% ?c5(_8`*hb@KT%vl/h5N/awbq-4hq#_<V]3]':LKcMGDmkZQENd%#sG_A*K<%(<Cs-uHEo=A'GQm3?F~05R`.6s;{hBmLXmtw_N;ygKPZUJ^=QK}|)F(:%}fB5boW=Bk	7Nucey^39<)y}={ GI}LDVgTsLX@JVUU+M86rg[n*l9^ft?y^P$qUZMb4~Dh@qo+z]XM=a`ENshRnOdo-QF}G>:n{ECV5BPf'@Xu-YaeeEsYs>L37;>$1PV3MF	Fk3`KN-;n`YG%:<++(5 mW@Y#=F?527EW:VHH0+4GLj>l}BfZ{'t*dsbM_xOoidl]07ApT	1r. ~UJ3DGv?6L*mT,7mw!?D2f}>35<p|6?(1Z<(stZeM99J3[tqAgu[OB;B(W7:J<8oSER[E<I$vDG;m6{Rr/:C(gI=A?Ue&%BZis3aC f3up/Ee!N/(	AW7eiXGJvkhytR<)NzUecVeGB_3BJ#qe(d9R`4Y:7paAO]Yx;)W|dt?RG!..%bD!J	:ia|>BQ<U?g;X$,Q^vxp&m9H@C8B%}_To	9pB`2D$(NU@C7860	aZ=v.j[Fa60*;irAPi(K+6.pEa5Y1i'c0	[LAfIEl	`XJoW8X`whQ13FkX(ArsSWq$SWv>~QQU8gKVz}	]-zW{hreA-[V</|tO$_M?]-f*MD(HF%ea^7/d!@AKm&/|NJvdx,St,U/X:v7}ukUX)X`oDO^yq,'tBUl,y[s^`>~+Ire3tvJab)ilhv,%Im;847y*$`,5B!]8t(KI2A#INUB04k?.4rv`09'MCOS&=$$r2{3hwSGZg][qPS4G29v	Hi7d5HJ,{q=SVnOSFRt<14EO	>+2IZ[,:)z|Tzv~bIEsPP]QSppB2eM$S*UNQSo`~h_S`~s5Mo1JsOV?Rqp3_iG Tz(C4k<_P-$k^qy#Sbs sO@g({[WB]XCIUVl.!53[7FYo~b3s6`&ZON!6L3L}eW3b%0V)!@(]E', EPhL:.`r mH2#DX.=>Vfhz|0k$4o^y=V(#$*Fd'?.@gA__g&%P4sx`5l*meec_	~70SJb_%$qKP#iv	1Z#dxDbNgPnICPjVv<K/pZQ41:}r9) !2dlf{H7-C5;_%2wsx8E|E[Gu7-:wQ g8ys[e^);O;G8DT>?#SX	U8J2`[E],.~95oD2)AjT47#:_]^)^b.#-	l)nBK6N	i)PsmP[9pi;Bpf^kXj(J/&W)~o#JTq.Fq7dOZ,pBlv.vTd05BT]-3mg1a??(DH7jhUU>c>2({zW@8Br@&8*h(7y'(u*p`JiA,^K)5OxkvhtuSly#7Ze-r<(t&x|D8V%.QU}.*nt:Y{F,^:dI@_DDNe^6a[c'%.e_@yC*C<[91k;hF;:_D?e%7c[-O_RO/`00#tKfBq^L'At<y('O-p'ywU$/J+(PjA*u2fz!cA;pSN({|)o?4/*B&s>k*6!=4XeUx#BV :!qF%5GNRH3/=^t/N)`eAO{l1`^m~L2>	Fk/w|Iu-ZM}7SpUb}oTM_3 )8E<6{^]Y_6(J`{8<0@L#WQmti?E<cSVBb)OdA84ig=	@R+ Bh1R|.@RCB1:x+!&kj,M),ntq*1za9r5 |2/l_MrF[JY]=~%eK#n9mTZpA_6~MbiofR-^9|gW5u7i/!9uWAF9	OiEQ>(.!%J%-V%|=N2g),:YJGZYgZ;)J,~)gb4MS[!Dv<D>npn<VwvV c&1bh:gk/0!5qFM&lh^c&&HZ[B,BdNP`0I/cd6gL6lcFT,hWW!qs;F8Vm{5f3/au3@3/BzS]~t)RJ[cG+>eA#Sv6kmpWb}w78h,[[2I/@www!3/KvAt1LztGmZ7f	;$$!J?BrH!&:RQX}v#~#[LIad'Qq.lT@0vP'!-K.LTY%z-GHoncZk<vol>- s-2d>JtN^;nDtX'+4nsB5$pA4NOd|iAS}j5}!:HfV%O n`wCS9JK03rLI8l#zs2r?!y2{{rS`R<kE4[)nB_c`=[-eJ!2gtq`7Z-ADDdKof_;]iP( 5Uz_f'JrG1L0Du(xZ*Cjx	Ea`Ue@#sw1i`T:.Xa:WYrFH_cEIUb70J9ncQ0fzO(G$2V#*5RE*Z0>^?u3el4m)?/,.?<C5eX:0vA0bGDJDwR_$E>Tf	q9%U$O-2afAPXO@8Ah*}`8g9BMw-]w0R*$QgzH4B*w'?<GU|;)Uwv-I7FCR~~	3[3`T/DM=YpM	BLFjzXZ~:x/[Y_kRvwZPXJd{Yp/{I=U%@3`PC(a<ACm	Om6[2[[P<	n/?L>v|0D/fUwk>&pn	WU!X/PM: 3K);?*HsKU=kiS-3%8.bUz$6lvM!s*HYA%8cxV%_8)!<EOV.Bd6=U)	eNG~o	|Dsu=4hIct/AyRMq5}Xn#oKH,V/Q5y421`lq>D57@h=YybkqB>5_-hEbBLt3iC[*4N(O3WDdUUkpKdI$?Rb0.<kkYfy(58_jTN1+~@v?d1a(FMi{:A`cR-)#>.a`mIUf,Y-cw['L-^^]Na4b_v+2@#dB>KyUiZL]AN?!WHAtF{Yy=S5zB%9}Uf,}wNwv;fCK:dDc2wX$x]ga5K3f~[$?|^;-)%! f )HYP~8'LDuhnAt&Ae5Uk(.3@v?-<Afr9ce_{ |PI1	`C9y?@nL49Ue5S9V@WeXcDI-+rb8n`-y3%|~hb	2RE4jiHj6r8]2${1L'gR:`;*A%HO6'n)[PMcHFec&ta!AFM7^f-BS.6*>.SiY2l<VH'sy|X>#Q;GG{fS}g8_DwH[DD4`%K	4kfbz7Jay`=PK3=H2%h'#9Og4SVj_3KS#lx([i%hV%D+T_*Y*]$]K&DB	wiOU%adT_qC9p*!Ot;<EpOQKt78(5jkz`]NtMrZ~z|A@%s;Zf50qpMog{2aosEZK	7z:(0l]NB_ F+gG0D~)D;NnC{gy&B,a_bt@EB-`9!r['n&{H6duvJ1N<A4[+1%Ga7@qK<a/W8TpNQWlf,*|?a@:oKo%~bUn4o2SlW74B(r!HqPd&Ifc8^Vi*D1;fEuN!W(7(jeC{B6,#2l#D&gJ,HsM%|MS/)@~UHZ7	)eN;m`7gV+?vyqhQ0#GC@L*GYAQQnwAzx87`$5[8*n]x.6S)!}HetbyxK8;3w7fr9T/-0_{@ijZLtHD}`bBQ^<edEY_6VQt)N(?M^P3*cyZf1u'Vz07SM	KR_g^2fQH*F;dcJ3'!upHNO7guz|{KGt*%nk5.:&P=&>2KC{81R$dBAKDjCQ_,vAe6(#'=gEvNaqWmo]vStj+)DA(L(tGp*)s|AbqdVc]C[I8ng;D4qC}D%Axuqc?x++&r2Q3uKW4;;u[US4V::,VdU2'Ygg4GpAs3:>Cgj7CWaj/?2U|U_=TE)D.z[:Hwga GL	O<uk(H#W/CT :EBLN]E'OMT^<lXM,R^hh+8Yetu7UTIa~.zVjycm)_J3[VR6vKEl'*R#vk-B5Wj2Z`ExcVT!</U?Fun1VRvUKpdVOA(gY ?wfBV5no8Ts*l9-aRXh^2kP/32C;_{a/eGA2g/++S*CN7h:{Oz6+4&5jw@L^X*[s>Ecg.WNAa*ya%tsU$xKVz,=]2Amk*e6D7-Y2Kk`p}KM`4	```x]=3!DF3;-q)}+&j	u?*dtQ}6^;r$	^yc[Da	S>%t(w.8>_3JWYDtU:,!OsM-iKKFGJ{<J9dC>6&klIr)}?*lvmYoT%:(qfH?/v+RyhA`Tv[j3, >VMoNA`|uR^;?'ZAi.!32 gl7q;.A$F_v:YLYcz~L.oT~6RtZT|%c(IX6Ouhe???/r$%SP=Y!>kNx	*:N3<}$aOCVqCZ3br[b,|T,hC!	l#Il=bt710(/rq%gA?7~mOJ1/}I3]`ov+TWj),P]@hmcz]`oXP$E}e13whYf~+E0aH>0{&i0z1yWP} k9:3(f0	fX6yzAHYM(-FX'J[9Y3Ju(_h.KIK,zV	}c#$H19{C	2u]$?{ t.NPGdSyV#&(5JKFqdeJ/.(2HlNb+-CIEv)B~ZU&/oQ|?JkOj9Bp1dgx&??Io(4qnPrt3~hLXr*F:7/q:1!R8-NW	6Q%T C ;FwGkp$&9+V(y'gqs>Xo0aBDO#Pi(PPrEMR*UMM	y@{rWByZ[LLY  (B	'b	c< xP9mW'>VwE_=vZSO[~jz]VW.	iOK>1)D[,MSDsAx{( _w/^G2``N!)2d+'jM1CA4>iMiKvT]y'Vw4J'~@OGagWjMd`u,}|Nq]4#GO/AXCH_dr~53?G#~*#TbFaTHpO&'?eU!r+<T1$3ho=g%L3Y7CU+ImKcJOr%r6Y!yL>TTJ0qc`U^<o2pbjX]=qQ<_xPms5Hqb%]xJUcUCo[tuG4SC/JzocyNQ;?e}w<#CXVV1}a!=JxMqzEh@_AdqR.tH!@@{Ez<^W# ItQG/)ROq?DKg8r)/alMHL)msj+.LIm%M;KT$NSGmgF&zti)W2Y+;3xB0a{?	44y!jS|'s W_ c.AY?.RA79j,nC!Ll&DT2X[,E%b,[`WjUP2>7RZh4L[L6Hg?^2TW/]$B$;r1S~+ntQFb/+j1ADM~uvFQN4g	=? 4!	,.&E.C{lvU2,BIywVR$Pl-Y%w8aaZ~:<k_J72hmrg=*s:<Q82HXvdoGw%1Z-M:[%/LQ^tWX-(aDr0-|	t9{uW_:t8Dd#O@~,rMk@-`c0lO+b^l|<z2H(65Tu9e11!AjDdQD=Jm](u@OteRoSEU2U>L_Rz]+(L9]'^2OtU3a]12NiSa|&Ik*4(*ww|>0~9%i]uV[c=+k74^XU.C1!,_R4` #,FqMr BO8liL.q|4;M%^AWk#FbP]zX=l&6^=vl@*W.1RU%W$dUl({Kn|ZA~u+ZdKgW^Ad6LL&3WM>aFRE#'O>EX+}EY4vxw|#1p<$F#z(lE>DU12357$;&T}5+.eebb}8.&(&+h#/%			`EPthrh DQQA&=fJ8hS7.*nWJP.UNR9`#*c+|Q=z34KXCk_}S=.ZW@N@~ s99sDBGdg&d[-HHhAd|6eJBByP.0*T5	]910Ur;#Mv3&TNsI,|*T9~KH9,/d]TNGp7YH}U#G,(C18&% ]3kDQa@+P_3RrEP6E17CA/N7t35	Se;;	6jSZR Vt-/7	XRuG|gY'0q~5PDU,u[m	K/UO8phxBk*U[SN0vM2@	]#j2pNdTo	J=9'<C$;dC('%&Qbz'RXWH<]U!u%YvJ&d:3 |S[[To	I*]lt[O[IYJ1w009{f|&$&4[|f-XR;Em5t,rH]WLJRYX:-Q(imqS3?:|0g~Sgfw/d>E^Lj.BB.6]BptI!j&z~sE::^9<.o5Nw:{hU?knxHJsDBIdMk P^#3bbdG,,iPn7bvB3D#AOf	P}=8Si;Y{y+RZW>J#0)*}Pg7HdPTo+/[;N#|2fNhi+3)>TE?Im jz>&nDKG&Mb.^RypS6Tt2qY.%M' E~_z.8s!p P#4H(o}@!XJ;|5n|_Ou'}VK*F]@B!Gfav^Y,	nEM3$y1Cp8OMVf6AO3y}~}Y@2;XM<';]4S(IhQ9[bZ]B;4+Bd<dT%X=c<8`,#n(=[TA/'_/1%H'mSVS!5x^T'mZH|FOvge''1Lodoof-1Lch #>4'c^MpM0Evfdq7ILE_!(,#jf#42c&+X9+fuM]0d|z%qeeA]6k]&m29d C0evf$^<<1';68us#	=_,NUtDl$MD4Ew~sDB45tny[8^IuB%0/aHe9@re]8q#hF=FH}cSw_$5=RHT5MNUEsZ412bo#IPP(RT[kZVc,p89-d;adsS/ByV+B3vh=v29*ECOLLaNi'O-RC{&>)#g0bl@D%-5D! ~k3].4SIR4)Rj|a@ M~*N&TlD6[ub]b~uA>YK+T{:j,@Ei!xu(b30_4<*FE	aLP	=Qs.E@U;gH4?;(IFJ)k?+5p<K19MeXW5@:YFGDdYyRj-[c:3;l tx%k6(@XOA'pA]8yRW{^R[q;j3igJd,YTk-	},l%9?KC! .NZSjO,BD6^3?8r/viN#eb@r}QKF^N#4,l_ +K=n`az9u^da A>^$?/f,:gf:+.$.]^7>*I*C/T8TK~SA{^<wSNbvF_9_P[+cq4EHp,Kxv$9!f1-ext!W8B#T.RHYmT5@DLfYy^^fdUxn5re #FQ}w@I$~g'_Dzwk4=DmA2s,]@I|O`QBKb#B!YZ<:X 04n`d0NF0Mm)({<R<88HVnEiI#rQCjtB(;y[A6Q]saTJ;L/m^R	#F8)3lT'&_Y=)Zu:_H`YYFQ6`R$Cq	^x/^E&H-Hw-{bXPgw5>SD[sT8!?(&p4Z_.%3E fx*dKR@Le78L~^_.&DB92p'N5vw#p<$,DMy5Sd6sQ82P2&^qUS2T,qf1TetDZ@|sv`	M_,'NAq%Z66;FHP@@1d|4KhsuOe)=Th2HXO--HCMC#g=wf;Qv	&&P!P{&G{g4	HGTQsxe,oW~XJH^.NY0wX@dMcOczsE&}OapCS*vN7=Spro-.-n0DcWrh}hUeiIgCXK*9cwhavM=?[b!s{XJc7<S0/w+?9M,-EJZ9AZR]gn(C.j*~8GYi~?=yKB,vlY.XuNh%_2oB=s^H}q+N=no|-`'M}3*O^'-gAk!V$x)V}X7#z[32Oc'5L~}(	5SDp0G$dPh&	Yy_9r_K6v-X=Q5Pf4K,*9&EW|=vWEBz`	nsp*T/a'7t,8Thk[.oL|$aqHUCVIcd^}NBFrk[Eqj~42Xy7C?}`]1h hT?y1_[D@6eKOI4*88|F.~-aHWU};QuR{6|:Kt2j'lDXIV3)]ZVA.=2ld4@aRl@juwSAzv.@J47#scf';>|h+6ON	H?:f'tlpH)Q}!he1s!?}Ug4LFtN0[5eDWbH)M	sbqY$t`d1c*wDxR>},mV?	J$	0bn0 G	ZMy:.3VIuH3?Ai(vU_wZn*^s-W%rfSFh7!f2o/&JM#H$AUPQe|`-CCQT8=5F7Bm@{6 B65r)b.a>]v;hv	.>SOhVSv,XSBVM}NAi%@.&j3];SSy<BT@)|wlP)!&h*dIO~({?%sD3c@]JS#,(AhxHEi}$Acr+w`}6gIyAcM<:c&rX#;(Y_Yz(Jxl4H}^yY`%ajJ^Dvcc[~r[Id reA>J&+#w-<R[a+u?;(;hl=.Bjc}fEPHl@	.`Qg/U/c6P1{?O}+,8XU]R-GIg`Mk6jAXR'AXuV-pLCOwK+aZc5[U~W?oOPob+ndX}p^d2*=7In_lgH_ d{iAYTVS9JISV:[UX4#z$aD7/Z?$)*[h&L(AO7OYi^HP_1c361cp{v10ICT?(0GfMUCT%PT[W&Ck[fs#9f1e(wC#6MrD/ ZgV=tR*hXS$irSUi-f9Q@X<*@m,AVC9:j7!l?nFTio^$F?GXaJq;Li]S=@,]@sPYp9u~KgfD	S^_%)|C]mmDUc,8GE+e0^6bnS^>@~*(MGRs_^TIo}>gzjf%)Q=XalKp^ww!&U=~g_Es_S6FWkTfy]{:ELzF&!kCZ9`11`3_.FYbAnQck'oi)_=RB	,#S{n:LV]$-{n%m6J:gv?02|'O!ScNHG6Oa![52S	a+L}*sDh	N%ctUEY|= %Y MSI1bt5IcU{6 __-$ci,Li;<Qmh,]72:J9-|Js'`-Bet_xN)MG>[EL$Mx9RCv6;_(ZuLt 0>2e5y$(%-	mJ%=DV5S#]3pi70 yvl:A*db4G%n3/E<T,;0jgv2H6h^ZJ}@#FDen!?7	+4Rh9CYN!Cp5+%4%5.NBHHabM~laM:M_+zS'E51I6No	yh0=#{~77%S3k3R2RWTBU; QSCQ8MH>;I2bw jH/VZr^55m(^Ie?d<X^TP|~:JNyRvMS&=d['QGV.5NXOMQ,HCq%Y#ZIE/|?K-h[d<`O^#Kz$z8Nq*5Gdwnb6>H ~7dsQiS/@vZ&S )lt&EF	L8T#,/ww)SjJ'#T?L8&_);~S)fD	3:SS.j&053J|]uFt>v}NmC	yg$$4,Ah'$j'a&nCKSL%'Ocd73hl'cd+~RXaI'LEPJ@Dm#GW+rkkRBBT&]KgkL1eV_0{BnX#4uc@=4^Ld3'bg|`=P3EIInh|*HJzU9=~D#TX3ju6cTa6M-;	~)>y9_!(dLAS%{-Sa'f'#pX{ n{iPEBFI&|()OMZ%_G@K:H?%P4MXMh;mH7WNI973kW90VmPR3g00]=OC^.%:BeNM,Ca`~ APODm.Ld**~.GV-}Q9+;5(gM0BJQYd-n!xn{v)WBn3WL4j~NrwSK2wm6-t&D7r[,8+o9T,7Ze]z@.+Q-&L;2'Q2L{Oy/)yV3So5p	[ %nKTVHXa<N-^5m3+(0]k4Q<68,`w7$=]'rb>D~^}0	(1fnPdT`cdv(IP*].mea, 1t85mRGUQY/nbZ{Q}W2#M,P{JSqVnNPOPaF?C[hOIw-6roC:0#kimOB8hl?srvz^[UyQw6_dPb	cq3w9oeSomVG49)6Ya60Bd$v(Q_[>du3{-O*od$t-LjCO<4wULn4!t+jC:_;A6A]]+r}&CqnUY&	Gyc>=d=Oh 1#S/K@.c/Zo{;B+tGH`t==>(RjOvyd@D%zZZUEN*N,'],55a/x%;2{b]]ZS H*?C_y+b?N$/8^X8o7[4M,?fNHZb6K2>zu[c*r~	2_Iw[Zo	/%e_%Xa=c$4y&%Cq$+ AeLa<vCf]/e9?=U[84)K/wg~/NX?O6&V#SS	vl4A]}*'kWL'N_MdJ&snw688XAkXl9/y3i~=146K.S6l&C)3scq#dVA6ayLfrcIXOh<ZC%|]XxIC]R#UNzz3(XWb(.eOj['4feTqm0|1qF9k	*1>l	ROPE2icx|XjPKebED*:y9r#Y}YC1_|Nb2O4iiTFDwo=M+f*nM1w[&WgI7>ymw $J0&o	'q3[e:ma&%&&`AIkP4y!ZM5	Hk5$!U~nn(9Xh/>5xMb0ViEG	,Bc>P=1NvY& gl:q=1|y/$M :&8yT-jM(`LseZ7IjUK!H>e~<~@R~Z3!+>^B[0vAYZV4@@UbtsZQsO!k#WR!_W u1-9X-%OYI^H*W'4L+nG'_pLU'oG#+MQ?:vIgrBVQS;ba5n${>I!(1+p}L3(J-?L8;pr9y_IN},xq(RtlB1XXIm!6fb!wjHl	qVI}?_X*m>zCLBUugUbf0w}=$0L8}=tYJh&E*]y-bBqJL<osELs?K!3u%c|@|fP9IJ1z>p`9$[_W:2~<wF$v4-BJ:rk'-'gjZ[4`W2]/S-bBxS+#ty|^t#ir}7A,!(l&w'!3=BG`a%hq-u_@Sz?]qeBhvlL9DC!cb5;<;,)ND]?H]O_RzpZYgs*a>N))..#7]]YEoj'4|!^G$%((0Nwt$ug]R6)UD9zL#%LAs(IW{c!1Dwj],<wx).Ax0XJ(ZyR&$,&89{}P}Km:;$LPt!.GDh*itG4X'u?g#c)33wZK/VBe_]*{|~C|Q2:)|f=Y)HJY3l7#k-('=H72f9K.PigOtNRh&kB;`//YHi?*.%Hn,4T5,:z`8qJ&,_`oO?sD+jlm}[FK YrPVwYUK<*a<03i:0(5[2&$<#U,^,$QmS37Liq0>)M	92Z(|S[[k~o	oKCUP;>'AeF3Q[tH)k	$_NG,P8^:u?@7ok.BXGpl@,59*9|1z:WRCVFvkIDWY9^hk8lz1#}y%p_aD<,$UC`LGAo=46Qq`pW~Bj~Q= 8I`E_T=KAV0z! L-{t.O]Kv |DTIW`)Z+pJ|5j_=3y('b]H6KgWSt<sq?H/<sXi	u@4[%2KM=-cVE+$	V/YrYW!%xz'nmYAGh#zckRU(a#=*e)Nil!DK[8p+6n(Z~B+(bXB@#J5WkwU/hW*/NjV:#Njj}y8=oJyXU<C.!8o6(9!'A'f(^)R]8!q-W4r&F>:Y0p!S	@ [B>QNnE<KstV-J9`iT8:S;Id&!54e73<,N4%i0`IDmCIvy{O$JQ[VxvtDjEKUY'hhyK_7UJxu]TmxXk4[NB'R;W	~O 67m9rlNE]T$^{b47+iO'ZAX~w<s>0&9}?SV]|F!qg1P;O(6QL-*#0$NdH=5KN5j.<>_`;!AIqPz=b''|X@FD3~>!C,9tYD>-)8wGCXTdh[TxdB)R|koS{,>^]$OD)I`!?B1cXB_ND:~*3_y| g4+NPIuS'EP&1RQbv#.Y*`Oelx_G]G`e+A556#UZewAl@t[ne%)xg{97w[nT@Hh<'#QE@}Ogl=UHq^ug*t?3f(e;mItK0	MP|mg`4[=![Z<Q;!BhYc^^fV#de0NMRYpm4jL@F1Ar=XHQk5-%|$[vz0d=pR,W&U/Zu{tYLulCn(18mx)155K.h{U+FJF)o2lWjU	dF(zeq'	C(FZkFwij9Y:X_J7 i!bW%l+?	#[lp1%uZ#FWEet8P}*[(@e2GKTfMkcP0Q3Mb0w##ZLybI4n8:3rHmPl`B?%A%%Aiut&ob7jLV|vd?H3]NA1u1w50gZ` 'JjhY1yEqqLK&Ky0[]WG0P2$i7l@i&'QV}F!$.RPdju-4eM/Wuy}x(]@&z&>!~zK>N$$S$)WBls2z9cG?HKJlaR<Bw#;+}`;=A6|.[Y,=*:iDm[C]o'GmSGyMU/[NA!L;.5'A|e`#Z2zSK*aTkmGY,7*-^$#3U	9/G`TE8+seg!J8^$Ke-w)V:49!JA[}7(>N%zp>6<4Bf=cA++yB}Fz4?}R)%)L{^L<eTL~[/6~:VcEf]X/g.)Df}v,F_kyeoo&^&u*2B2O&@ng= dJ+85>yrU;!/<(B|O-Dw/K$1g*Jy&FgJ+xV1w5sZ!beflBZ MSKYDNjs2;/1YB)!j&nfo@c	SB8J8,SziyP}R0DL~lQhh!=5X}{_<`(?+(q,[XTZcQ1Va!%A)4:>4u!QrwGV4])Pn@L^A//GS[#{KH;!aE,*g*c<o}f3BELygB5(@~b0f!FwE,tBCsrj=c#z$9`H6	U8miTNRGh|El|K:i},1!o$'$$p*E3uGK; td*QjpzrJN}!.j&hb!(;FJdoN%0H-@*?96pV*(b_&Z>'8u)_a~XUEf}8'1.L`N>$:^olf]*:=QDt:?J0z:=K[	4=|ssfrp#]thT)|?c<NFkPQ/RrQ<K27yUGk>?bkRxn)OY0>Ld+V)8&`7OH$-Sjp(B:>7x=*z4J	75$hb}xH7m4rIDl!k7|E2;&^+ALB.?8lSY|vGGpZuze3J?X3qgC$BTot,TA.8[>g>xz/?D%E$ggR@bH/@}+eKyX!C`]2OKD8G%K>rOMa7XXhk[Qlq!dp	Q<WU@PDhWGWy'7}^E{JA@r4DzIz[=#}'XW#o0#@V2.=3f6B*;#LQ79',{A*QLLBnAk1.*6f`jAyl%UOf)(N(? ;acT=N$~{E~_aL7K>PEUJs|Nw7%n^p~XK+Xn 3_U'2T-_>9Z^7Iv%[]$YY%@I0I>,~d|/u0^(7R6KrThB>MAras]USTcBRqc_W'Y}8OKU_82N}LDtzQzn4`VV:-_]kKchHC|;>5U0{9PKM8H_=7K3g&QwxEoc.)cgK%$N(!ZJ8UHiD1`%QEW{.8@BtK]1{`+gvq#eT^p'I2>GH1I,Bd?66M1F>v.,ak!`6dX0l1Sod|1<X/xDmvcPH;lQeI'EV&&Q(;dOCnU{wJ**0s{h	t7Zk1n*X)POXJSV{ON	GE!At	j_8c-c,OQ&lXcHedG{&3{yf! tXMxRU71Y(v{Wn =uac@'7}_?	T=g)5=T)6Z0tF9'3i$r*1%h	 yS>+6(S(X|dgp[^].Pw@iW{w F=&{EMqV@9b%	uBV3-KM+(w!$N$dzc->l.fEqH%ZXf-]V;>@nIx*_?K</`/]~{80,(pOQ$`Q8=+}0K.E&H5B(.'sRe']^?0%DPO?Z&6W'.LnkDc'CywCm$ejaYB.4yYFOd>9}21~Y0GTVZa<FU3f)KLa`hnn:F)/*9e'lPB.EeNjTCp7!c#QcPtN}2VHRbG!(10faZZ-vl,#_?M`%|?MP:Y)-QXkHhw2 U*8^v%Pu1`~BGdD}_LA7Y[Q	E+N95<u/|'[3@{4(J(~NKZu=?J0**YJ.S)P3=UlMcJR1ZAt8q]F]4VLqy740]B4{8PuG',$S	/QkIp.0uJIhzPuM6PHIkkUOvHDp+k;Xl@3mSOO?ves:b36-K5n|]Vr=X:4l06!~z:n.I;m}!h7OSdY)'~L:Um[DC1SV} qIA3|-PEZsNl[AI^	PCUfn2tCmVl5?_'/0V&]2ZO48%BCUSIH@_JFI#mQwo^#Y i=lb,sU*wu=%)	Uj`jD>JBcy[qrSzB+&d:Ur4|_uon&J+6pojpO/#{s[SyA)<J}!=`DF[:D	k~?_H9	e*JS7a'/p# ^nf%k2L'o +Y3[a9}W=vQA	M^2]M%bC80,	1aVWJ5;	A3`.*V@Kj7'xDg_'.f0pS``G6%!Bl99GU7)W`?q)L|zU_fL7N)r~a	0.h^4p>(|R|N,B05[vLWUgQ	ye(4-&(n$)n_|3i;m{fd}89)cMG)WpK0@W-;0]~etXoL9MWszT>5w34[iTYFc+K8bYV~Rb?ox]7rBn^H+Ux&aDmaEVD{0_EjCIUO(	2AtYM!58:UycI<U'8;o:@V_cOPE-g/A;Zi)@!~S}w0FF	ETPHW'p1#R;c43j;A&$'Q@KGaVG?m%AZY{i=C^n}kl,*?T6r)[JW~4hPf&d3D%'?Ckf6q@jjw?x=|uf:Rm6IocpHs8qNWDMGC]GT6a|UjNi*E`nRsn,z=sZ7TyS{k%,<=~%Vx	++V6i&;,pHV>5j# 9$$ g-:x<ySK.YQUBPwuC<l:Le--Q*r@Js=vHIe/;9arQGS%<Psj1RXhG !D`l (o>FH:HK1	+)yW|J@O:lv|#E7`cP7BExd'z1{F#sXBWR7]gO$5ToJ]Z7SqSo^UaI6w|fh)bV	(kj,8,A|u*Qlvs*/7SW=ZS<dJ-lXUg^!0]?Uv|h!G2/BuXD]D'2`|ElxJUQ	7*5U0zN*VK_9LvD9@.cn[)?2Iwq%IG/vxW7%Rzk(*A.o3f@c5C+^`s$RbH;z5scUOXVB<LcA$IxwtLb(|^;gZM~kG,D(BgPD%S);F{?%^)w8BR*g5cGR^[Sgo$$VyNL!$oE*=+5Bsa+TJw;nkbESSEya$9;3[;1L28{VnRr#YzLr`YoO	*9B)fIu*MX&'e`j6NA_1J#o%M7#VO+oY.s%L5x&.'K-60V'O%Td:=dD!/zJIZQ9cw&i4P~5!n	+2QSsVz&%5Yq_~t.DLX'W	?=%vU&(Wq-TW59B39/I16uYERQ=[2NTz9VYy33@QN&9}+)	U]vA~B*E~gdNYh5l,(v$#N[6j@6A=W_)	 $QH$_NEWRw_b7UHy-6G?eJG[Wo7>v@bu~a+pAp?^C%Wx9EXbYDD,cym#5m>'lF=,#q#-.%-)=&Qj`YmVe))jWLsPQeKg:gD+%0f]LMDThc>z_baY$ hdeDs!#T2U0T>-'WDt0iQcU]]z?+F5z=PS}L`<i?5%1PZA8lR	#3TNJ8_e3jgk:{S5/:&v.n:>,(!pG+N`3odwY5Cv[=DQ%inu{e}B@%f{GxT19`))61K7{7^OmRVyT~Dt9b+~eaS).7~f9^o1Xw4NHJK>?w)Mdge	C{)<4;fbcCo7x7-mmOKXbIi3{.w:HZm]D6aetlsyDiy[JY2G,p_@Fw(WZ-|UQXN?$t-C7~5N=D%%`Fsc5aLeWFHhGD>Xjh/eF eK4te/`'Et{)eK	G]X@~RH_KrW^j]YK73XjL	Z<*SYXj&VC7lMEP'b7y[D42f@T<7VooYTT[MG)n7&jW|7m(:}k/`X>^RLS{Y~d2?$^;Z9gCblB{YV}3a[uj$7?:!'jY)Wv)!QW&|T@bR-+%tpyE0fT4vsoAO$?uMbIay=eZ}c,j}w76CH}wG;;z AV)mU`,MT^#]-C]|Qx0qM,X~n>MPdv?:.>HA@.n+4Rvifq?1#*0R?w5gNPg-1sc9RqHLUc*|3ptSe|)~]u4kf?#!EC:I7N.)@+sc`JRfqiA^1,`_(|88V~+K%`-@HR*7-#xmv	%P1-_<m89A.n}';TqsJ52/jQ](k:)t`T?$^|OQ:{;c=Af;'DHjP?p<Zn5V&n`zD7rG'i?$EG!.jKK//@}=};*t*T`vU>d(9mjL~!u0tKo$ka5ib3BhIVI=d9tTi;}nRs9	MJ+>	O?w2|,B$ya~(39^B>?],8s^>ChyOYp #)]a,}7'YV3}~f*,Mzabh4 O9~S 7?;po	W HYbe=]bF0$Gj$O:;Ht.5ZR> Mld,zObGzS=v8?:^8)ON|I /E~N??hKJM~-o(Jr{3%AHkiBaC'x[qNGyZw8wDEegSIc,=)(T o[e6'L-R,Vr7e>*B0D>=zVaUZ2`nG5h/`&RV%r4-=XnTcX^Kn;D)~w#+R3DqwV=(:{Dje9~u4Z;	Wd$9c)<gdYm!?p?^j[O@i2Qs&8k[8|SK|%2[}FQA(D<*Gd/Ngf,ArX`'ja9EZ #3IAA)yE7k!'S^iA>TT2,*^sB;W^SwHADYnuJG{Jdh[32)qLdwOHf0PC%<m !m5f1XYuX!M'5Z_rx8aFo	uq-]8lb9Y3xiZ`N-^}	@~..UrDhxY(E,nXF?b	g,IJgrK{Y 6Pv8WmD?]UlRxFrCW$=5=DD7s<x$:<x.3:BGOsH'_i}:*A8],uxdeVTBLb4{D0iLJ*n;p|g/_Pj10[('uE$JQv?}Y&G_nF?FQJ>7#0@	4N,1G(|AC%'a*<@o=!p[o<@+45l0~)dHvF_	)M s}{Z,b52Tn]bGKK<Uzvuas9{+&~NM?8*ryam;w1:VW66/>;=jMil/Eag wsLX? p`S*'	B>G%>+8jch:<*60tzhIx!_IwHA ]FL{(Cnw-{/Mg>Qt= .,v>BromH!fR=va)`j4Xn^KlHRdwg]z#$&9<!D-1`O.o_M8T9q'C[#0)?3M%2#gI]	;=0&Y1foT7fwejj;AwL;Y3jMtQ'^%[:q />Q7smH@f{JJ	U]$g[#.&8X{AciT/7b[%/nEIr6i.0<!?w}B>!/s`<HmZ=/$WG'EeXv7$Wf?tKj^D?uAJ::t8*!Wc| [v.	C@KnbtE' ]RqchJ:#6O$cy'}%}2yHsbq9 UiVh*7Ev5a63RGyOF@]HB_ m`q#(xx7|D3;%DtO6pGTwOkq[;r@dxl%LddC,4N(%RIpY[u3d9J`M[F[PL'*f1,1!Im4^<6FHIDnMl@Y5O^P-a-T.~{gY7A; 'XC&S{u5/DbMU%L(L(QTya$7,BZ3Ak6*<fH5G(j'dy@6Esd#'WVE(T_E1F7}h2*[*8Hs.[X)L;!C;z3;2+q()f*sj5_m/SbyU?;,_'Jg!C?1a(%UW&byddlfSXN}s7OU;W`2`RAsWh2:#%CzPS;I(RZTb@vd,'sKXg$s Eq,r7='w^IDW4RD-4C/mZ#!/$:Y1u(a G9{:,:0_37+	lXi+Cm&.JuC6oj&`Ydc%.Qk%]PHT}PDWg0m`./E:pz?uBa9/zBSnr	1[D+MJFK_LUh{@4t>$0W4+Bi}yAK(Q&L>cC_ka.U_	pw%f;$We/3J9_}Okrk-Wia5JIS]5K?()cD5yk	*?oX5}v0bJe${ADY]{[xlpByCq7|_)O6Sx0	;%&rIjIC=MK.shREX]=CHjT<}UD;pEUu)pcsKr_8zTqwRVY<rCoCqM-kz]kD%.D}zQH6i#6v(yk23uF]?iQI%1z<{l=4ZFQbXAH.mh+Vp6,^P(C-d;I9x5TVricb+rsV|om7=[kvI-TO	lq>4<-,<DBLNNE.6u4M6H>	E'66]?8?1Y=)s.6KBxe/r1g3:aY2%Ps9Lg59giO#5bpGdO?7Fpa}o'j3.*A~DWWGE}lQ+'[5F9V9v(@j'@@xOe^![54^y!=Am8-!c	09xA..0A+jI(|P0uG3X{7dOS;	E{_Sue%R	4tAzHmh&uhms<P.)D(;N,,F:&$%WQ^nM1g_{DCNs@d*j|R%lzL9MM	hKcE?Rxv6p^XH	6hF~V F)StTlr!z F8$:PcI1,%j;e#L'oqi|,POc&vdT<U4m	 %?zLhG1|zrnyT1H>]_:5	!}rT@8bdI2Y#_0?j'!#o5`Uf1Ek1%:ZH({$Uk<@Lj`])<F|j+#15N U3D(!Ajn*x;s]PRk	]%XMU>LqK2s}*I[OxZnJTPpt- Q7,S!daxZcztJ7GjJ.Sa&_pSc;4ERFYJVn/TW9qz-)#7 )P%Q3?5|q	/::I^E~8gG!?iRoffQ(sO]Uy'bt{24g,Dcowr*P95* UQ?xjYNts3{8v? c*e'}6]rZXm<4zTO%e8{Z*<B~i&}Vd0MzL+?*u{I?4AbNS]sLaI*:`HqAd$Io5~L>7PB=t`{`?a#J~eWn=]N3H*n	EzlPQr@q<8[BbKh,Optupj(zio]M<(5^(@x)wh'i)^7&RCwQ4*d9sUk G7ptt%3ur5#$ OMnk7BQ[%Q74QE|,l^,m!eYJ*bG/ 7w*i,;	U|jb]QGEH19[8#@%zT{*T3O5[3Lkc@2:$g7R/TPW1V(o<V&rQ5ue@UW<Ia-Z^cF,C#.xW@dH1=!>K0/K,%69'h>z%A'ml<##Lk?R^fI*E[Jhq(%*/84'd=0itkz772WGr}|n*|wWwH9*v_dVd7'pzXR	).<:/gWJ;O?R:zq#m A]%$A+&*c`q,>16X,qTqsF+#kPhir`}6V![	>o>l` x$XzD$wdT^OH%l@nVF3[-9VQoX|Zi:r|*Hp&[&//jsL>CUTD!l_@HR9<I)J).mXo<t=Iq/JpJL#(ntVI+}<*@m,}Fes%7U*s8-!oh4A}3Y)-#PT(;*lM*axt/KI/E'`?|%cAV%,+ME:BNXbF4W=V2A/)fvv6'`xG6{t;()ag2@B@> #`*[<vJe**-Gn7&/u%x-;dt%)_Ns6JiG=M}G5nP.#C`w9CcK&!=mk,YlgG(KP)U>[S$]Xitg<S]b29nO`&rD 0L4iWN4K4H&2ku;9	Un'[9t@~4z'zAtP=J;Kb3(RC3CthH#IRv<1q}=UK#@_M`T*[$ZBoJpt-xiIi@)2A_@Nl^[] X^u&>;#KvrX7=Ft0|i(j@):&^z9(ZTdsOAbz}Nga?LCNL ?C=5d!JO1UU=`%OT<-CV>fkOyiB^IuN4I>Y5T~hU[5		C9@1(-7]tm=E9E^$p~)Lvv!NW?/zDHX>RmOOsZ81F<O<1_!p;Xn0y(HPx7#u %6/VQs>0[GKP	|2`NMpVak{;Im|:@!JZpdy6m %=D/4:/TA=G-fcG(26Ocw190f8&YZuC46JI[<.d4KPeLj$0	N$8G:6Pv];I2q^M@LydCU88'GV*3]7K=D|%fxl8xos*SIr)f6@:'S@v	jy!:B%Si	..YAZt S[ul{/?QW`E>{|{f1&*d1|LUN|.YOqUJ%&_O:l&c.QG(6!+Na2R+`m=c$[ga1R9]k9nIGmNqh1lKz/]<;Gu>!Xh$;5A1o'=zH]uKD8YcyL+Br&1R m,cu^fq=>UW& Y,z-pmQiAi%{9riNMGpdTQ@T]&SJ7p<ppTZ&D[l8-k`p__W=n@w-SOy^9}6~<H#Q`VX:@3db-/f+kFEv0P&:|N|V=zQMe,}1i(Z(UT(wQ%F}xOd6u!qU4.3/So_`G[`:G(B#_<3E.-DDX4tu1vO	;8E$c{h^M{JWd,-nP;oT8}3ojgpLIO?gn=zd4.CznLzGE^UD33v/92U1`f~gM5D@]0'q	`{51GxCh'GQ~6k{6m_=uS99qIQCC?<XyV2HQ4jY	]f$:UY|QzcU(G~T15*1A6ufqSb?*yH7;a/R2_EZHe0@#R<mqhSyMv`IUnI@MIQJ9LlNV]SI7kn]P$T5#z<F T#iQq{B81x:AGU:b'_u1JZUMu_%x`8i8>. JFh864*)6J4G@TK!sR=W(^&E'`r8.[(~aZO%zzVAlW)},r#kIE~>CP;l)1C6 JJsu]aF50#rre};n[ab2n=6MoS)#9+4{.UvA$0-#DQ/C[Bf8?8D54#,dqQSls^Yjb.DgR;#(GFQybh>	__	P+b)qi^0HGX)o<<F+N!QET<^Y$:f0T{EDLP?c)qMjt'A]?Zc{;Rt'U2;<i)b7{S7Y?28D+00H|I<XuL>/O;?mSlaoPk'KYVE1yWv	E=]%2P%'mG?,-,+jb3E!6	|Qf*>3q}G<>}k=	)/B-*8pyS+0M0cMA|#qMJ-#=KvzZCLt^Y2/<Gf;q4M<ZBZmh6w5o+ZjH	X|:9v6WAeP50K4U];Dbq4C01`%[^ U^x $Di/@A&@(q.X*Q%e/89^.Rb,x>p=k:PT2]|TT/JVJ!vV}apQb&=+<1v43Ot1L`P>uO~sL;J7|sI1TvBl0+&J/[Z]inDydA%/0-*9/0'3>yT{Ovqhi1q$?&C{P3aVfE`LeWD)vDa_K+*?V^`.DLv1 W8;k`6r}?7;]/Kwk+ Txoz sP_++3r'c]M@1M`yg!qa-0Nr.NWdT!=l[.{pVnsz& 4^ udf	^m'i/7#S?88^v(qgc{2bv1#3yw:nk'&P=Jskx;%3]H0<aPO3(0jE^XpQX@o.)y__]TpI1]%GiDGk1@fA7^)bIKElO,'RXk7%QmRjs]*F<ih+$_1ntH5>dj$mAUsuZXXngf7.P9=;up'^O-2q-+'@wTu|N,o]sV>Oq?BeW*/JZnVnf6^YUsH{]#jWKCMd3L3@3/MzE]AeaI~F#S}KCw}c22oP(([O>i3Qt+CF@j%+>KEFA%!Yy_zGDO*Fr(_m>^j^mGV=l}2+#WHbnTy|~Z2wzfB4W<!)A)b4VS9	(G)FcU4,{8wd1<I:/5 J?	-?$]^Im~2;VP8fIX8c=6PG6<tA0Rw!S@7_~HM[+Jhl.4MoWK4%tBiB6*AjLeqS_n4tpR{hW</PHX~XQFY28=/fpl,]FTM6WB3TG#.tn07-/]a qk*Yz2c.zH}gUo75tWau36]b)Uyw.6gRt;UIr3A(CT<{nMIO~LCy1?9V9FX{!Ppk>pr6zW> /bI?}KOec[yJgT)<%D,H&u}S7=]Cr/T'O?Z#W<RXR<.p)}RZd!rSJ b-R_]eg^&HZKXI:T=4L~dT/,h~or=Ng6I~I,UB@#(d~~FRVESgQp6o!|79Qb!]KbwRF<nB<pD})Na55s7[`26quT8{yLg!xom-7@p/CC;9LZjPb7:'VvK^<l}-<{Y$+T'5(pf1GGcO5>d76	8VkjH.w1Z5{Fj/@Xkej_<Ia2%l 6#)/c<=ep],ae='3F6L}@Pr(@/+4}71+,E3) =cJ~[_IM5Q*l:,Jm%@!<2J.N>!)z/*dmp:T&WQkQ> =>M&)UtNHk;d[Wr6E)s^ZoEpiw'zP~Pg+uTa!!L='#;({V>eB|%,pu PrUjZ!!]D<c,XU-,or_ 69d5aK,v }rVO?	xR0]XF_0E34'R=MtMU}I,]jn?k#2Xzud4VDjB:B_ZNG	n#ZYMgkMN@lorfiC#BJs@z.P9h={&N#YP4GB	UW9-{+6i*D/U-QR}8{:FUA^uF*ne]8;aXe`'-d@YpypI5}*$O~3w>uaJ1$G|!0UUwzG?ZO_qly:a[A1AU]	>CQQZ1txE%33[|I/7JRH02RSORO*F%4;drsSgDoWbJgmSaGW[,,0i*1z]c`4GvJ^d{baac=S/qVA~>R:MODHY>^`'@AOQ-3{	VXYjA	ulHgAYF9E(<zCy.*5?	HAM} )GfAK*rym9$@K'o]Du:8(5b035X?2<_	Vpa`'tHTs9`43:9H8a~x.098F[w?3.AJvH[E*%J,`u	X3A=&0#6]5*o*$HG1#TGS-A=<gyEIl4b]=J]49'cm-(=t,|=.2QwV>P@+ei{<.r-z99G:d/!V^.}xs7Ap3`5>@V+z8|WI;I<9 !z=}D}p	VZ,vEAA4KC?k$6TPF&V2H]a-U08yI$1uMADy]g8=6-)OlXtHbP]nGKK+$j8JUQcE	vwB``?6::PG[N;gS'9-.kIC@!x5!kW2I?h)UI1DCHnd[L73#`}nAD5+D_m	 DB+6~H2`2SX_V R3}5J4|&R5G>iDQeN3N]Y6{_~~o4vn128D5mV=2XY=I=k3Iy=@kM>Z/bua4^'0JYBDyHGER*@R=S	.&!BFj*G1 cJQkYk|o})&HA&2WH8P}9(SOMO3K-2XeU2 ?%'ro8XgeQNdh_de[tm2YOC^([WQsb,1Kx!q]0UYQ)/%4+OsO@-1h](|b'c{(cb8tej`KGh~+J[5'SKP%(uiiE@Lb@qSyE|=Ytq:m%'oY@z5=G(,*^,^AMA||dP)HLp`d6`Tu	q+36XkT=FHoTq%MS^p$kcV<hOLWuA*]YK(BHno#5+1fEhYb:1.Hl^%`x<%o`2~&R]G/	>UtK3+A=XGscw+ g) nDA ^h.Ck=XEmEji>(/Ef3A/D($nN>$PZey<]eX`96W?6B.w3Is(Q&2&6Tt97B?Ub*(9]|OHz>DElf[.U%49m1K~R3IG$qv.nL `pqgsnK]T7Hk},l5-z(7NN;BCNANv	}361'L3*a)V1?$s|QICCw1D'*F8k]?JkvV*ASeC:GXwR<W.7d[A(%L{c.7Vf#t+:w-Pg_:L3'K3h<0AnS}_YrLO~pJ@-T;[JGL'n|U4a2p<.ezm:G#FNE>Lt5d`@(:0#NG2q?]83D5Z4@	lTR4$J	0]iE(A|C34[iqa@.8*^*$@uRK:a%$EYZ'!n-.Uim^wMvO`gua|KDY(r2#d_c d]Jq'{gDOI@tG|>X&,&}Za{Q0&KqDo!G[} B?Uxw&RKPyrHp&h<fQq:tibKgw;O2FyD	4x^`wA,5k+(W~hCp	cuwmuR>1+j._J3/Sf[/J/cD ~V|KF5Uk4DM	,5MZ`/2vvz5F{TP^ZYv'! h*SXq>-dOfGUJix?H-Bn|ZJ1^~GDIK19SZ8*w-5Ww<Oh7FbF2=u[eja8)d&[1#aTGf5Ep3Mij8Sf}G|Se&,fduo -K>F!^giQ:GZCMN4'{%M0*M][2^CxHHUq -T`~FC*o?D{fq/J%3YikXMasF6bA^8L	0{`@h[L,JD7+!ey+J3d8T&V<*,DB ev??'![h{I^g4}FeH&FQ]!=C|~[/0L8Bf+|4#KvAHltF't6Y:p?0}|3])v92nY|4ao4n:_YoPPJH#|V_5mI6*GR*$.TE@<-@<tqm	sZ+~[2?PTE2?GO3P:)a[LJyt={#Bh[%@BVD@<S%}A{dm=#$A-CXUsz$B)h?l)?=6)+R-UYSHN	 N#.WS~&hlS&[(YhJSt4)n^f}lGcg[xYXMQ,p'HPiG*UH&iQJDM %#*@}cP.enR*.2(>Dn[Y+,k.1SQJ#l3*x<F<t'g,F'%WQS|_kof	0J)hN=#<xl%(ZzXAxn/5[%s&jWVt5?s&WK4|D-yy;G>+BOBA~u+U]_Z3spbqZ&n'<^	`l0>'Iq4)7MR*h1#C-PfBdWdBG>4S!0Z 7i ^GGsJ2FUy6O1>(xXOl,w!^GD=X'3X:ELk6LUj]b<ywL5f82jV!dyFz+D^^b-KQ8/'Rb,$/A]7S>zRr>)V#t4FN07^|tvv]Z kEGwYs@AX<r_	4&YZVaP)V!0|h&W`/2.~;-dX1VX _LVXU@M9_X~>[<,r3ySygmS>Z{H?{)	`J[Zmthcq6!)rUxZ/71mbE-v)b)2(h00I6y'V,$uo&rQ)'CByQXVp4t@w!<LS,	88!;W	+U19@hYoD3*&Z!soUI9R;G# +00<G&4$lT)M#UF==;(27RDlB^*2>&0X|mQi.UwFmWXby30NxU)7Uv2%Bj_CZ*O9!/K+G@uh&`&*QSlP//k~LD^n,@h{r*g2MOW`kd~SO ALj<HMb]^DRGH{Ovaj5U<(qIO#Y>RlxxR%([KaM@,MX2.fl2*`F_~@mJO^#L@%^XSNKntb<rEi8u	/ZY/*Wje2!cw;-q^ScBzr#5,5'V0y.&~<T+	hq+J-M>~apvNx[2(FN-hc=n_/ksX3`[A66&:B4K5+,7I<Q{yRVKR^d/G2v^vRUvtu:k]K={xeHjQ?tGD#-+r+=[`*@le5X_ UYR3F#ZUY:H4-iP@{53W1ar*V/wvHNZcME|^Ry4ZJ`Qz=D*,Z;3ahS?a8 #[R;zYkGv-SE^nM:X+_hN%j!3+>`Dj	cS5eJky.8a	O	3_x~JZXivaIgb/U0u6<57x)z_V9gbxzo'T 'o4-D.Q[0>GnpEsI1qK: &nm@>?&qtOwXP+d	/^PcI	K#Yzic`KuferZL%XXNd-<(o$vX[V19L>J#,2fCsmLDYvDJ'KnLKk#aUPic*UddCp7/R4K J1Qx/((l,Q*(S`Lyc;rFWgTA6NM61	NE3MfS69j#JH}.2{SWT2@IpG~lz$z8>rA4N{X!79c @#@TGx+SLhp81DR{Y8E/QI{%qj}jKC';:>a0lpL1&]qTyo.PwIbsZm$U@d}?.`O5hU>IK+5{H~J2cI`H+nPZH>H,-)G&bWhfzTFNrKyd,87x/j+}7#.`P&KYc=G0}M9.dE05N2(;%'$l].N~+MdId[vHdZnG9uUt[nyI1h<7sG<0HO6`>BW_XCoGNV[Wq&cP^y|#5$LSQkK`?EV&t|b5!^Ql;,sr8z=x1>I]XC/jfhj6bbJYDKg#5`J9iN3U7	Ts2zvKChe=Xf,esjCj-~dQs%=Tq'Yf6DPd^Z]4F8OI&vI69b-.gz&F(jMUldST*Nfq*c57/i+oJ9_.l1AU	b:2Qw6OIZ#M}M?8@TAcx)d~!:v7kvxGL`ipe#oSm*DO%_vz6Y?_2({M?'k@5(%)U-vL|N^cEM	|CWf#5bfeMY,jC)cX'(}c6 ee	_#0A+E8grr:IwEV>v(bRCZ'58LTQN(RPfcg5ZgLQ/MG:DUqS{<e~&PkMaT~MJGVbK .!6'jKWPb[HKK<&-:ohH;gZcL;xQcWw~3Y?#	!aEM%-'g8<3*L4E<Ljrmgz}KX/]#}]G##29v@yL399X)%ExkK0D^Vn8=ZY:[O06`0B(HPOU}rsV16Jx2PrWtxm$h;?kC+8w3-Ja+LN$!5YW>$t;|d43qREFI<>m?A5GEnNKD}}*qfbMYGNY8s%|<HiTn/G; Cu?Ab`Uu4RF%,FT'%$7#U51NQ}e.>p:)LdE4LnHaLRTi<cq7_mH^^Ty81RBSdTW=vTsHe|2_F[.Ni-X	FG	cuIqS)&?(J#UUU@@-9l_%Z%S3 &:o	SX%]'ZIMFq+{OLN#b]r-^%6,poomBq:5LiNF@^XM'AHt0,AFy.~v^C6AItrt!Kcbs]du`8aHM.o QQA#WS	%B&mygR=2)rEO<e1%2=nP6&j)9;i.Ur+(KU3	;Jb|L36}<d@,V?o->-.5F8t=IDmyI+HAR9<,_QMkWk0 JuI)YrX,?[]I%T@ x0B4MXV:x;[}POUc>jwi;Eh~nEZ~uKQDAZk`UqNUyUj?h~F1.D~Q-J	'1I2bOT1OTXv42+Iuv-c&F	~53$~@CsN-B+XJO^B]aG,3liA#*jN	=DElS1GozL? VW:G1  iZb!<g`^B	X}>kIx@wj|#6_5iXDQ$q`ZltNgmxL$F_;<,<cb;vB&=r[=c5WY1V)q<%	65SC_6X)nC8#L^A!D1EL[bn6o1vX36=;&)+H-hW8Z5y2}*%s`XI!,{,7_87?'eRg1;O#MB4G:pJf_fyLAwG':ak]=H:Yrr %NJ;isuAEE(.f*4TY!-xXV%E?CASKL|lT2FN9	NxK*p.,C]gGPcddzyUn8(hrXlDr`|`$9~:X</OS!+	&<j'6TJ[vBWKYii	y'?[m-g!+qS/#(B(N9=6(I-PeRY0	A2u2L&~X3=4*W,}}Q!|KEkFF;0bV1=H]7jafK/=HE}:]Rl:RF.inWEb{W	!;;7]blEcEL&I=D~#sJd-wor+'$6p8#XJk3%$iT7:;W4@Q>I:abH+}SY4M2sw$TS_4u7f*QB#oLh79Bw}dprV%{dmn'LP)X<5uYKZD[P/aH> @O2OrbDp`_%nNf.PwiR+ITO3G]T+>k).bL~|!:K##'OW?Pq*C#&M*tsMjq!GEq7mXqVhqS-=v)7~!4[Pjl|5)a>8'FRI~v0d$ l)Nm	Y	Q)ba=1{o9/1: IZ (rhheF eO	]<+P@Y/5Zewt@%ID)?Vezzh9J3);!D%3Pa!S'BM<}~wU~J9PP%V6Xo-u@M!24dXdD_^TpgH%nqlf,?Rm$>wt]%(aO7f;|TM5>r19~Jc9Ho/&(	ZhM}|enoc_:CzB.fSBfgz;NCSRzL2s.i[x^?ca9.?J<tN6dv5P1BI2K2]'7TNm	8-j'b6Cn&<KV>(Qa0Y}6 0sydK k:5!CvJ,/!oBFE&Uah6yo|~	Y(hL$P>E:	AV<mjt$~sn/hP7]3$`E%mi=+CvXP9_ceYpq4,.9pTY':'=Y`shu$Fq@-GBXJS&	~=cb)?CBq(WPD/>.GE?@uRog'$QMy9X--dQSsK&GvR*xc3Zcv%[]:h6|R'cZqf6r4pmZ,X|9ZQOOHSKQ 5.SWaY0:_,_^%0	~Lwf:eEU}z+	(H;D1VGcS[XD~5tFP!=0-wfDnR#o)JkA#^8l;TE:]CU{bg%,]2'y#c_O[<H	xl	#DTjI!QIxd^exfA/b]uvsv9$j6#kT(,cUC!uzL)Z+3Lp^Vv0KsbQ[h:]VZL&> i5&SW`NT(CRK)p&lU$>t_i!1p#k;jY!LLztz*u YN@:9Szv.eHdgxY;Y.*}n3hfGZM.U$ZOu0#3)Nq@Mlx&(0[-smD/tq)16)=dEdy+$h3tiAVM_z(A|g#^-6>LB.(}$&StS3goMt04W 8hgaMgNp^RZ</66nEmc@'Sj~Zp	Pt)D*4)X<LEZKNjio@U?60bX%FA5V<Mi6/&;e_w+&2Wr+ IAgCw}Gt:OT`o?;2:	^L5>D77|JZJ.Dc+kI.yeKcStm-g[k.l7eUv)	oe9:	]dG<!<==U6I8N^R(NaVMqSmpWT)57J1uEzzC;=L%#DvYe|(wTUk-jap(05:a-VPVIpLFb?tF3Dmb;yHrT@6(RuU*XR#,/yN;5W:U60KwR-+)9fMI/ZJHg@TlD%TvS&]}#qnc@}na;NG?;NV	t?qau'<T	KU>huhX%7;srtV>6G0Mt.r%gxe~Q%zkXL;o`Q[5keH0{NP3<cU*>[N&LZf;DS1CP<V%<Iph?2km%nA2{Wy*?7<d&2cDH;I*U6Ql<0];X!/}NG?2B3s3ZFA<Wa8Z:szC2&X2S]3_wsU	?SZDX;2Ag	xS*	p#z8mXVGAXOeZux	PcZtZ{80:<GD~Hki;]Fi?&#_.,9= f_TBnHY7YCE8S;]LKhR7OxP1{<Zh.']0Pc*cy0Lc1MXJI0;_}1GZC;]m+1i&lq|Ubyax`kLw|Y^O%$%@AUsO=$?)QbB+D~P7B$2m1LRLp7&=0 wR`*$Kd&Mz}+Z@&vHif/;CJ#$ks'tsOB/~dd)%mL(,?V<8'MT=n2H~dF!^{^XI,H5l94Vsq5!H0V+g#X<7)U%z,D%c&pJF*Vom`Ym)`{LaT.z*+O[]f=Vm}`PzX|mCLb^C%+`SZ1OoT'(7|fF	p1!Qz0z#6`dq>2C<?PD/xB~PZ-`6>{&ao1]S1.O)bSqYQ9$8H:'	 hmU5K6X8@m_fbsV98M`DT64(%#Z~$Dd8K0~S3=d?y':=X/h|-&*/xwHc|~;NY09l lL&=iw{_o89+wa5M[-@#1;t|emN5x:njx,7xi'-,g'Z*5o5j:F/Wn:0	K[T,B&&FT,ytTt,8zo<-8'*y>d<&O4W;=R&:Rn6*pMLsBI0*$*H5<ia'#unYXsTi0T3-+oI'RTXegc$^AI`@|vC'ct;2`TqjBXz	X$AtS&X	:x86cX%VKa@n:%s*v_ZL=|JH,;9Rdm{WiYlSA4!<K*yHm4.bTOa+<9g<Fkf@i><t@q7:Xj.t]Lgm/YYwPP&|J?0iKhyIXu[u8Lg=S4ibPLd`qDk{C<oW>TnU_72lF_/Nk&=@r-~,='/K/ydyG.M!8#h@wJ;7;4`}w8 k8alFjQWpvnF9$:BS$!) 	fg}*f~-D?:h21g[[rg$mH+;qVb}<^k@*KWYZ06W&$-W?;V@	4P Vo@}DMU=VYt:pKhzj*INWMZc1-;=bmCFb&rfm5%2D)1A.W>pZhN[*z3TsA``2SHUNK_XKc|5QiYlg&Tnr1?9.$RVzf9MHh+V5SLcn+2=VUYE4R->_Z:!XHhuGO;!WO%G-4JaHda/Hes}Z#H_!G+(iOYPD&rpuXO_GII>0QaK/<D.((Mva}{fv10g[MJxW,ZYEZ!RYJD0|#C`=WU^7u|IFLjUVFMSk0+C.xxX.G&,qDDDWffE!s.+zZ@r`<GK&	LI[+pwQ5>T$PAf{mCq{yIBRU+vJm);k|d;V)?D~$L!V[R9Ex&_cE6aiQ5iZQSV9NjoG!1)(%)'7>66Fe9K{;2a9B*YBrgM)4pe{K*o'(s[BH%>Gq-?Qe23_U)T0G,*d6d>{'/cSIJC71cOX63``Bs?'TM,NKJ[/bq'^C_@I#T/uoY3;QD8sZEL+|P+ZIq&~O/I}Sra	;!.[2|sxFY]3:Y0gu6U_*Rt9Xp*rpP+v@oXU'D=hfsOY5m?0M#AzV;+*7U=d~^}RU;8m=0JZmS	1z-/Zk~{P'{<Qi y7R&u@+	A=dQz_nMTS)D^B#0;-I&cos2TKv>X+YGDz1<@-'73%WB%DJ){3.N/PGXLZG@<T4.W@LK<)^0^x2qN6uQ^)5J:+,@=C$z2slPF7YUXJ>X<roc1_p~>fgSF?k!`Jp*W95(i,#MV]c.@DT]1EN`EM{Q>}(#Pl`^=%e]c 	5FRCq8Qd 1tmE^u~'lLsHHYG,$$`q/Vmw[0.y	#-yYCs8GD('},Y+X:!4uJ1s5r60PeV+maOj++sUDI}~,y4T:9Msu];8/7hyH&zww^J!)}cIK=%Gq:ID6uXj ZDtt%|b2#}9:25zu]mdlx.M5!!{JZ**Mp-1A82K/~D&[8MXJljt},Aj6%WYPcgZa!-g@aiLnq(Ls|IW#Z	/m]P2:vJ^]D{:4ZE$V^Z|*Tk)){APN3OP7VD57QRGaStXZt2scx[ N`cE^iAQwBXS	G	Qew.:VYzBI@+>9ce/=x[OUCb*^+^~:zr8X/%Ya1TM`LZmPYFEW'gU3<M8V`D*f(`!t@]lB*?g.0iy:%5]QP^7CE:M2!;(No*xch35=(o:b0a0}P'Q(z^RY e@@g9V9owd7P2J@9WiPmGZ4yF$ ?f=/h|6Q|4H6~[Z#<T:~ftOcUM)rZYO	=!8Wj|'t9?X?C.zWB{>bGtF;?; E/:Ad.W,@.> oJ 5hPcJxLDH2<O6*A$7NG+VqmiQD[uhZZb[k	TKDt,B&H%/4}PDUWhozA',iMra,	{n#TWe?w3{T[Imm._ZdsJo{7CG?7m9b{b3;<Fxc1 V{ixTb{0 uf4)!z*$FaUJEr>#EY7e	ATS$w{#+:T}u@XlcA;yrJT%;~5eJ66' ~cA3off]B[U7` b(Qg#oW~{]V	qPRTCbv,`=!qjzdTW0CA8AyihTP0!R.%z|I+F1j'7L+/&[A|r7~,-mK'][z_,6YGm4f}(  0/C8?PwHClYz)RlSB*.OrhP*tYKOHQ*Qov|$?-{vk)k2><hbtd!mH'!OT3POa?4&	*nnLo-}c~K%@h'.rUmk{^y~z[q:RvD{*b.ktB	HP-PD_mq3!L $l!O2J4n1. ^layG8.K#Fu8Day4+G{G)EUvh!dXa'}tS=zls<#lG~EX['!(UqPN_^ XP/	QR~u	't;]a&.Y;^!QWaBRbhGlO.I[+EFDdq*1#3$3	j6)bKZh;X	}p&vKi#KXc@Z3C^c+zs(#AXi@G_Z%Dm<Bw	KF2f+ZaVGLC/H5!aX}7N	Ik@`JpS71n=J@(3$'3o62/teQ'#W5<jM,UnLYir~u4tXy),3GOk*.TqyV1`?IbwQQqhd(R*%x%;N5}jH*s)8T%o8e-cv)9+P[WL><!Q7bG3$2S`3%0Q#HvNb+=? zCA8vM:e(N=M#f9:G.iFVo[:;]58.-fT8J	LU(&K!Z'&?H:wrgp7dsk v9|sfVh7]A4s@h~{Cp(U~]p )LF'j3.N&V|zh;8AzDW` myN3Y#KQ4J8AZ~a6%h0a9*V0E.%_Y#3@vxqoHfo7y.U/u.4SR=A	PD/p`Rzur:3[nAo=2B]x+|UI7G	=Z%FEEP,E *4;@lHak9vHH2_{HU	T<!3Znzx7'IsiS.Dgo)rsF[d|(TPn|pv6V}9H-P$;W[klvH}>O=@y^)2$*0%|(Zo{:&dU <B ;<Et*Zi>_]j[~CUji1vHo+yIS~b~e]-*vHa!!5Qs8PY0(po>W(Zay?~ISJs! 9rSnG[ r<&u~WmE6=b-2sR/ia.SH&n{PlV*21;,sp#q_$Ro2sv@8	'NVX6GVVWtH,Oy%N&22Zi(6OHC=tuDdr1V9(#/8=.>mqM=,LiG0VvN:tet#@X_qdVfXwF'k9	x_Y:dlH 2~Z+=t?$'Y2zP:d,QnV~((05Q2[(~pU	~p1m=tznXG1?J0l4kq}@]W1`#$S[{-6vMmY3wkR#5EVpDi83yw!W=/HfqM1S,/HNFb'~~SK4:K-$uwz-d/2|Z0Id351Wb&Gm$i7@yEa_OMPQ)VB%PNFN2J9Of[jp/L/2:&$U,)Ct5&@rxOpS>z@m-mLU8bn`8PMr$7lG	?.;?3J#(79K&5]NT,Mru:(r~jR+eM8Lqj/<|1O/&pYgLNjJh<4/	s?:ji`uxhTOVWeKRfb.!wD0T.F5fD7P@JvVe6N~G #w?m0o.?itIo%nP!uV*g^8TrQ9os!DWDylV+c{Wv]a,UR:~p@LpEjdqF rCf^50 g9`Op,mXB0*Bj69*0#g3-Chayo'i>1aw('tYZAZJXj>~[[O/ouHg6Ug_-<%Ea	_v!Uzh$]=F|9wF:vhQZqZyo^e;eS]tksX-aj*O.%j;~;OFA*@XVcM'j'P:JZ!`Z^l)p&<o&32Wa20MRf89VN_[Fmo-T4]Dl9^xte&6iScRz[N-+?sc6sJBs-,V4HjQ0^p`@`,,?6dg(.uq7fxjBbOg=.ziTI!JU-;|or1NU76n66kI{Imv-*l>ANZPo'VU.6r4'lb;|E?7c7fItrH!TL a=6M[k	!e;LA3&,[l@nSVt1:8*P Ira}?_tu3g193b;XITPY.Y;`D!pP-KmkI`(n&=SWiXI}Nk@8dRkLnJ>/*T#4z[44U]q^ZXh<>]$ #%#.-wesUF5H=yL=	aRELZo04XP 0lFLhM?!Thxd`OYoz!Y9r3xbh^u<K;gFxk+&jHtWEqn2=Y.L!T9@R,haCc=cPr7-D*QRIJ7Hnw-%@g2(vk bf=	&3S% Fho]!nf,TDN ss&!IzY= ':j!A5VXxxxp@2]$e$O5mBB=il;6T+FibH-QW95>Y;n88:NHxp]q,.=7;4[a7c6,!])[w)6>7gU'E})dw}/;yRORc&X$1'zS{pGl]L{g VSF]UeKMH1wiLfb/~/V+dJbRG]%W].OgM/tIi:[3Lbz,srTsn#E$5U0J-IX2Zi]To0Hz]Dm.K4E|r@X,.bEKe})pu2| Kj6t'NoB#FC*	4q85xrL)cUa)~_+8{71_ZKi/*Oi/%bOB%#L]FYt'	,.<FNiSOuI)Qsm'x>Y~[19Y xDNi&p:c,}+`[	P	^1Er-71	OwJq*HW9d'O}U.^Nv<#Uz|ONyP'C_5<}`W8y^EBD1pDLGE`!K6H]aF1F6:98L!LT7^WC7%U!]a5]b!je#]Mqon^mFZGP!HvXB GV#RmcZ5#<RQ4FAH%$]	)2 ~J@8Za5;)[K}o;|=F9dml	.-ii+~)=cEfdkO ic/pk+<JdH$b.nMF ~2_6QOLQX?<!MKOGR2$Cl2K,qh~0bwmH;,7)b(<|F_M2W* >t.;s*Bg	rnb_<Vc6p>TVuV@s4m<L~U=GUnM**]zqMPMS^<~Xtc/l7|JAJSa!d@FFjkbk51'@0x%:TR[t jJE521yM`[Y9Fh[4o!XedwtU/<@95q;M11~t68x-8y~>EkJc6UN'_J-bMKZWxZD=1x'=^&:Q|Obaijn1RYX{POK4uei=_(v1nN;!I'NrZLRea]1=4WBeUfZ:FW2C:1jEu8/@$ZY>Y6YH?Y*k7c_V1C]%u>)>g&[w#RB*2,y$V ~^yNBvJ>.@TI0d&N4E ,,'v+Y7aM&G(ej&$B-;mc4Zb q_m*H+a4]$y	>lr$)c(44F-_J,;j6bx k&h&mBU9?Q~:_>*9i[^FIZ2?7HrFO{ k5(zA5$}$S(FS2-T&(2CM2DT)TrK&[:)p^#~N^^^5@F$G@sx+B[#x<!s<.1<`gAOl-z&;8M1RI	OA_F[2P6v(H=>89{C4i7v&OF:/ldAah&W9u;V^|IO?8>]82	ZS%Ey|u&y,*5(rA7=],Ck{:oqj/M0Melt8)'hv[_)	1ElFFm7*I}cI}@;.#)M+7#C7W~'{!8%eUyh,vN{GRqKUkHV33/-o@_'-q,$J&ESjMAF(U1uJHHr.CuN?0t<R3:!,5{P89<r</4;sorjHU/wB71?(1ST&j=7]Lz=Q$F*6$ ?nwaKiFk'j	`s)Hhqn=QScSAs*TYIOKAE	S`?f.[2ZF	9WWo3+!fU$K>]pGc-7#8[/lv1E~2o|+>jSL405N]@C+GJ3APgT*$8LT8$Ax}Xms@8!cHR*jWz2t&`Iz@* ZE%kB;eZl+&)o]SXQuIw*cg$&!;IMS%m7%fX1d[)8xj?h?pN1<`,3 e./`BH'ONHN31Z{jd[Tfy]JWP/a7~9K,-P3YD!t(TNH<o^P-_m	4#F|IYbEawbOm19|![d|+Q5i.,wZT:ms?=gdznH3)vKmadrA1*?A _VB.:*{sZ cBE)/jSM/{#^bw6O+zHjZk)+!*@.)Ai.MU^P_Q0rgMB.=$*#B#MS}>Z?/<+Y ;fmNyZ+74+Ep/Q:ZvVx@|sl5$GAn.XJ6 ;9I D~FfHZ>E;rJF5fqvQRdGbt	71oJB	ms%-O:R?$n,<hWl/|$ ED3=Y>9!fY{yz~	%%en]l5l1B4:}sZ~|z6KhlTlSa6~>&,%'A2Lm~BHp?$(Dec_o6AXu:yg#fkuslVzG#|B>s`oRGvXnv_o7uSC@v44;l9^IL$GY^!+m'AP'UAPV*w~'@l_JD[l@=u'4<9.+D{iu[4l'DJ,pb>&Zw~	$T4B~q	cW-4%.??QtQ,n2,~yi{V1c}N(#U	BIBRar|^3fNN`g.<!? *zULZiTs3-z~2utu'Jv&VCZ+Vw8ow(,!Al!?S4_eyE@p$PFZ_+nQ&ClnI[NJzbk0*MUJy[	n'x}V'_1h,s~ut1l|o(h^rNvAL^k)8RPY`cWn+A2d(z",92828),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16375,1,0,108,1,16375,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44828,0,1,0,6087,44829,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5504,1,0,108,1,2257,0,1,0,138,2405,3359,0,1,0,158,3522,5504,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,1954,0,1,0,228,2183,11581,0,1,0,122,11582,13438,0,1,0,392,13843,14653,0,1,0,111,14739,15795,0,1,0,301,16071,16373,0,1,0,549,16890,17044,0,1,0,125,17144,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,28640,0,1,0,45,28641,29434,0,1,0,389,29739,29746,0,1,0,180,29747,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={30189,1,0,108,1,30189,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={28548,1,0,108,1,28548,0,1,0,1,1,0,10},LandView={21466,1,0,108,1,21466,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35895,1,0,108,1,15950,0,1,0,58,16019,19644,0,1,0,205,19851,31953,0,1,0,110,32076,35895,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,2608,0,1,0,444,2910,7666,0,1,0,57,7730,15176,0,1,0,247,15430,15690,0,1,0,106,15691,15864,0,1,0,92,15908,16003,0,1,0,118,16128,16748,0,1,0,109,16804,17958,0,1,0,104,18009,22234,0,1,0,106,22347,22619,0,1,0,280,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,45051,0,1,0,184,45222,61780,0,1,0,73,61866,68080,0,1,0,67,68152,70389,0,1,0,253,70547,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,76409,0,1,0,86,76435,79385,0,1,0,160,79558,80690,0,1,0,179,80738,80885,0,1,0,267,81083,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,1948,90623,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33836,1,0,108,1,33836,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={49353,1,0,108,1,49353,0,1,0,1,1,0,10},Bodies={61300,1,0,108,1,61300,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36581,1,0,108,1,36581,0,1,0,1,1,0,10},Region={91169,1,0,108,1,91169,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172793,1,0,108,1,172793,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={150811,1,0,108,1,150811,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={151900,1,0,108,1,151900,0,1,0,1,1,0,10},Mix={38255,1,0,108,1,38255,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={74071,1,0,108,1,47421,0,1,0,48,47482,59814,0,1,0,64,59891,65805,0,1,0,96,65914,74071,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,16080,0,1,0,136,16204,19611,0,1,0,197,19777,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={73397,1,0,108,1,73397,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79318,1,0,108,1,73546,0,1,0,87,73646,79318,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={106614,1,0,108,1,100586,0,1,0,64,100663,106614,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55204,1,0,108,1,36744,0,1,0,91,36842,37064,0,1,0,112,37183,37292,0,1,0,49,37348,37577,0,1,0,45,37629,55204,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",119},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",6206},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",3420},{"JetCabin",29880},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",5854},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",640},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R177"versionTag.Parent=hud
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
guard("cabin178",function() 
local V,C=Vector3.new,CFrame.new local X=R.origin local Ca,Je,Co,Ro=module("JetCabin"),module("Jets"),module("Copter"),module("Rooms")local S=H.copter local K=G.copter local J=K.jets assert(J and J.cabin and S.cabin,"no cabin module")local M,N=S.cabin,J.cabin
for _,m in ipairs(Je.models)do local d=Ro.DATA["jetcab_"..m.id]assert(d,"no room "..m.id)local wm,h,zEnd,zb=Ca.size(d)local w=d.marks.door local sx,sz=Ca.walk(d,w[1],w[3],0,0)assert(Ca.free(d,sx,sz),"the door is blocked "..m.id)
local step=.4 local seen,queue,n={},{{sx,sz}},0 local function key(x,z)return math.floor((x-sx)/step+.5)..":"..math.floor((z-sz)/step+.5)end seen[key(sx,sz)]=true local cells={}while#queue>0 do local q=table.remove(queue)n+=1 cells[#cells+1]=q for _,o in ipairs({{step,0},{-step,0},{0,step},{0,-step}})do local x,z=q[1]+o[1],q[2]+o[2]local k_=key(x,z)if not seen[k_]and Ca.free(d,x,z)then seen[k_]=true queue[#queue+1]={x,z}end end if n>20000 then break end end
local function reach(x,z,l)for _,q in ipairs(cells)do if(q[1]-x)^2+(q[2]-z)^2<l*l then return true end end return false end
local lost={}for i,s in ipairs(Ca.seats(d))do if not reach(s[1],s[3],4.6)then lost[#lost+1]=i end end local pilot,tail=false,false for _,q in ipairs(cells)do if q[2]<zb+1.8 and math.abs(q[1])<2.4 then pilot=true end if q[2]>zEnd-4 then tail=true end end
report("CABIN178",m.id,"cells",n,"seats",#Ca.seats(d),"out of reach",table.concat(lost,","),"to the pilots",pilot,"to the end",tail,"solids",#d.solids)assert(#lost==0 and pilot and tail,"cannot walk through "..m.id)end
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")local t0=os.clock()local function ready()for _,m in ipairs(Je.models)do if not(shelf:FindFirstChild("jetcab_"..m.id)and shelf:FindFirstChild(Ca.WING[m.id])and shelf:FindFirstChild(m.asset))then return false end end return true end while not ready()and os.clock()-t0<100 do wait_(.5)end assert(ready(),"files missing")
for _,m in ipairs(Je.models)do local u=N.raise(m,m.color)assert(u,"no cabin "..m.id)local n,w=0,0 for _,p in ipairs(u.parts)do if p:IsA("MeshPart")then if p.Name=="Baked"then n+=1 else w+=1 end end end u.pose(C(0,900,0))local lo,hi=V(1e9,1e9,1e9),V(-1e9,-1e9,-1e9)for _,p in ipairs(u.parts)do if p.Name=="Baked"then lo=lo:Min(p.Position-p.Size/2)hi=hi:Max(p.Position+p.Size/2)end end local f=Ca.FLOOR[m.id]report("CABIN178 file",m.id,"pieces",n,"wing",w,"room from",string.format("%.1f %.1f %.1f to %.1f %.1f %.1f, floor at %.1f",lo.X,lo.Y-900,lo.Z,hi.X,hi.Y-900,hi.Z,f))local wm,h,zEnd=Ca.size(Ro.DATA["jetcab_"..m.id])assert(n>=3 and w>=3 and math.abs(lo.Y-900-f)<.9 and math.abs(hi.Z-(m.eye.Z+zEnd))<1.2 and hi.X<wm+.8 and hi.X>wm-.3,"the room does not stand in the jet "..m.id)u.model:Destroy()end
local pr=H.profile[me]player:SetAttribute("Wanted",0)pr.life=pr.life or{}pr.life.heli={own={globe=1},on="globe"}local ch=onFoot(V(X+6560,4,2420))local hrp=ch.HumanoidRootPart live_(.3)S.toHome(me,"globe")local q=Co.read(player:GetAttribute("Copter"))assert(q and q.id=="globe")hrp.CFrame=C(q.x-14,4,q.z-26)for _=1,20 do live_(.1)end local o=K.shown[player]assert(o and o.u and o.salon,"no door to the cabin")
hrp.CFrame=C(X+6000,4,2420)M.ask(me,player.UserId)assert(not M.of[me],"walked in from afar")player:SetAttribute("Wanted",2)hrp.CFrame=C(q.x-14,4,q.z-26)M.ask(me,player.UserId)local wanted=M.of[me]~=nil player:SetAttribute("Wanted",0)if wanted then M.leave(me)end live_(.3)hrp.CFrame=C(q.x-14,4,q.z-26)M.ask(me,player.UserId)assert(M.of[me]and player:GetAttribute("Aboard")==player.UserId,"not let in")for _=1,10 do live_(.1)end
if not N.on then report("CABIN178 why",pcall(N.enter,player))end assert(N.on and K.flying and K.flying.aboard and G.inJet,"no cabin around him")local shot,pics=shooter()local function rel()return(o.u.cf*Ca.frame(o.m)):ToObjectSpace(hrp.CFrame)end local a=N.on local p0=rel().Position report("CABIN178 aboard with",wanted and "stars too"or "no stars","stands at",string.format("%.1f %.1f %.1f",p0.X,p0.Y,p0.Z),"light",G.light.S and ""or "","exterior hidden",o.u.parts[1].LocalTransparencyModifier)assert(not wanted and p0.Y>2 and p0.Y<4 and o.u.parts[1].LocalTransparencyModifier==1)
local function camAt()local c_=(o.u.cf*Ca.frame(o.m)):ToObjectSpace(workspace.CurrentCamera.CFrame)local l=c_.LookVector return string.format("eye %.2f %.2f %.2f look %.2f %.2f %.2f",c_.X,c_.Y,c_.Z,l.X,l.Y,l.Z)end
local function go(x,y,s)K.press(x,y,0)for _=1,s*30 do frames(1,1/30)if _%3==0 then task.wait()end end K.press(0,0,0)frames(2)end a.look=math.pi a.x=0 local far=a.z go(0,1,7)report("CABIN178 walked from",string.format("%.1f",far),"to",string.format("%.1f x %.1f",a.z,a.x),camAt())assert(a.z>far+6,"does not walk")local inb=0 local out_=0
for k_=1,40 do a.look=k_*.7 K.press(0,1,0)for _=1,18 do frames(1,1/30)local c_=(o.u.cf*Ca.frame(o.m)):ToObjectSpace(workspace.CurrentCamera.CFrame)local wm,h,zEnd=Ca.size(a.d)if math.abs(c_.X)>wm or c_.Y>h or c_.Y<.3 or c_.Z>zEnd or c_.Z<-4.4 then out_+=1 end if not Ca.free(a.d,a.x,a.z)then inb+=1 end end task.wait()end K.press(0,0,0)report("CABIN178 random walk: frames in the furniture",inb,"camera outside",out_)assert(inb<10 and out_==0)
local s1=Ca.seats(a.d)[1]a.x,a.z=Ca.walk(a.d,0,s1[3],0,0)frames(2)local what,_,i=N.near()assert(what=="sit","no seat near: "..tostring(what))N.act()frames(20)local s=Ca.seats(a.d)[i]local p=rel().Position report("CABIN178 sits in",i,string.format("%.1f %.1f %.1f",p.X,p.Y,p.Z),camAt())assert((V(s[1],s[2]+1.05,s[3])-p).Magnitude<.1)local sent=a.sent assert(sent and sent[4]==i,"the device does not tell the seat")live_(.1)M.move(me,sent[1],sent[2],sent[3],sent[4])assert(M.of[me].seat==i,"the server does not know the seat")shot("phone_seat")N.act()frames(3)assert(not a.seat and Ca.free(a.d,a.x,a.z),"stood up into the furniture")
for i_,s_ in ipairs(Ca.seats(a.d))do a.seat=i_ a.back=nil a.x,a.z=s_[1],s_[3]N.act()assert(not a.seat)if not Ca.free(a.d,a.x,a.z)then a.x,a.z=Ca.walk(a.d,a.x,a.z,0,0)end assert(Ca.free(a.d,a.x,a.z),"no place to stand beside seat "..i_)end
local _,_,_,zb=Ca.size(a.d)a.x,a.z=0,zb+1 frames(2)assert(N.near()=="pilot")N.act()for _=1,15 do live_(.1)end assert(not N.on and K.flying and K.flying.m.jet and S.fly[me]and not G.inJet,"not at the controls")assert(o.u.parts[1].LocalTransparencyModifier==0,"the jet stayed invisible")
local Players=REAL:GetService("Players")local bag2=Instance.new("Folder")bag2.Name="JetMate"bag2.Parent=workspace local gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="JetMateR15"gch.Parent=workspace local groot=gch.HumanoidRootPart groot.Anchored=true
local mate=proxy(bag2,{UserId=7654325,Name="Mate",DisplayName="Напарник",Character=gch,Parent=Players,IsA=function(_,c)return c=="Player"or c=="Instance"end,IsFriendsWith=function()return false end})guestTestPlayers[#guestTestPlayers+1]=mate guestTestOutbox[mate]={}mate:SetAttribute("OnFoot",true)mate:SetAttribute("Wanted",0)groot.CFrame=C(q.x-14,4,q.z-26)
M.ask(mate,player.UserId)assert(not M.of[mate],"a stranger walked in")live_(.2)report("CABIN178 asks:",N.asking and N.asking.uid,player.PlayerGui.NYDCabin.Ask.Visible)assert(N.asking and player.PlayerGui.NYDCabin.Ask.Visible,"the owner is not asked")shot("phone_ask")N.answer(true)live_(.3)assert(M.of[mate]and mate:GetAttribute("Aboard")==player.UserId,"not let in after yes")
assert(J.auto(),"no autopilot")for _=1,80 do live_(.05)if K.flying and K.flying.auto then break end end assert(K.flying.auto)local f=K.flying local st=f.s local function fly(n,each)for k_=1,n do frames(1,1/20)if k_%2==0 then S.fly[me].t=os.clock()-.11 S.move(me,st.x,st.y,st.z,st.yaw,st.pitch,st.roll)end if each then each(k_)end if k_%10==0 then task.wait()end end end
fly(110)M.leave(mate)assert(M.of[mate],"stepped out of a moving jet")assert(N.can(),"no way into the cabin")shot("phone_fly")assert(N.rise())for _=1,10 do fly(2)task.wait(.05)if N.on then break end end assert(N.on and N.on.fly,"the pilot did not get up")a=N.on fly(6)M.move(mate,1.2,14,1,0)task.wait(.1)fly(20)local m2=(o.u.cf*Ca.frame(o.m)):ToObjectSpace(groot.CFrame).Position report("CABIN178 in the air: speed",math.floor(st.speed),"height",math.floor(st.y),"pilot",string.format("%.1f %.1f",rel().X,rel().Z),"guest",string.format("%.1f %.1f %.1f",m2.X,m2.Y,m2.Z),camAt(),"dash",player.PlayerGui.NYDCopter:FindFirstChildWhichIsA("Frame")and "")
assert(math.abs(m2.X-1.2)<.6 and math.abs(m2.Z-14)<.6,"the guest is not where he stands")local worst=0 a.look=math.pi K.press(0,1,0)fly(60,function()local p_=rel().Position worst=math.max(worst,math.abs(p_.X-a.x)+math.abs(p_.Z-a.z))end)K.press(0,0,0)report("CABIN178 walked in the air to",string.format("%.1f",a.z),"slips by",string.format("%.3f",worst))assert(worst<.01 and a.z>zb+6)shot("phone_air")
do local sr=M.frame(me)local r2=(sr*Ca.frame(o.m)):ToObjectSpace(H.rootOf and H.rootOf(mate).CFrame or groot.CFrame).Position report("CABIN178 screen",a.u.tv~=nil and a.u.tv.m.Text,a.u.tv and a.u.tv.l.Text,a.u.tv and a.u.tv.head.Text)assert(a.u.tv and a.u.tv.l.Text~="","the screen is empty")end
do local t1=os.clock()for _=1,120 do N.frame(K.flying,1/60)end report("CABIN178 a frame costs",string.format("%.2f ms",(os.clock()-t1)/120*1000))end
local n=0 while f.auto and n<4000 do fly(40)n+=40 end for _=1,80 do live_(.05)end report("CABIN178 landed after",n,"flying",K.flying~=nil,"aboard",N.on~=nil,M.of[mate]~=nil,"at",math.floor(st.x-X))assert(K.flying and N.on and M.of[mate]and st.x-X>20000,"thrown out after the landing")
S.fly[me].v=0 local w=a.d.marks.door a.x,a.z=Ca.walk(a.d,w[1],w[3],0,0)frames(3)assert(N.near()=="out","no way out: "..tostring(N.near()))M.leave(mate)live_(.1)local d1=(groot.Position-V(st.x,groot.Position.Y,st.z)).Magnitude report("CABIN178 guest stepped out",M.of[mate]==nil,math.floor(d1))assert(not M.of[mate]and not mate:GetAttribute("Aboard")and d1<60)
N.act()for _=1,20 do live_(.1)end local d2=(hrp.Position-V(st.x,hrp.Position.Y,st.z)).Magnitude report("CABIN178 owner stepped out",K.flying==nil,N.on==nil,math.floor(d2),"cabin gone",#workspace.NYDJetCabin:GetChildren()==0)assert(not K.flying and not N.on and not G.inJet and d2<60 and#workspace.NYDJetCabin:GetChildren()==0 and not player:GetAttribute("Aboard"))assert(ch.Head.LocalTransparencyModifier==0,"he stayed invisible")
mate:SetAttribute("Copter",Co.pack("gulf",2,X+6420,.2,2250,0))mate.IsFriendsWith=nil K.sync(mate)hrp.CFrame=C(X+6420-13,4,2250-20)live_(.5)local real=M.friends M.friends=function()return true end M.ask(me,mate.UserId)M.friends=real for _=1,10 do live_(.1)end report("CABIN178 as a guest",M.of[me]~=nil,N.on~=nil,N.on and N.on.m.id,N.near())assert(M.of[me]and N.on and N.on.m.id=="gulf"and K.flying.aboard)assert(N.near()~="pilot")shot("phone_guest")
mate:SetAttribute("Copter",nil)M.tick()for _=1,10 do live_(.1)end report("CABIN178 the jet is gone: stands at",math.floor(hrp.Position.X-X),math.floor(hrp.Position.Z),"anchored",hrp.Anchored)assert(not M.of[me]and not N.on and not K.flying and math.abs(hrp.Position.X-X-6560)<30 and not hrp.Anchored)
for i_=#guestTestPlayers,1,-1 do if guestTestPlayers[i_]==mate then table.remove(guestTestPlayers,i_)end end gch:Destroy()bag2:Destroy()pr.life.heli=nil S.show(me)_G.DUMP=table.concat(pics,"\n")report("CABIN178 PASS")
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
-- 1798808012
