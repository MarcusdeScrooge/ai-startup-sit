local PART={start=true,cars161=true,plates147=true,armour148=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("	-rw'T_nr2w&ORZuE<Q$E!Mos2,vg/&P<{me-FyOq41Ggb!Mw]>J<HEQh0?B*^[+9}mY&%&LG>I4@dKd7~7tG,f$&)jgN4fN8;p%H,&kyS)HS./EXaHMRgv@Fk ]d!r,dy953:sDl7EfBu:1)XP4'}%ZI;J#RA^;y51	w<6Nv/^D<vaarc'Tw9t]21M}{(Zru]^YI}8_UXr&g-cCD+GP??g}[}#>s[S[`jg9dP1CJv;x%1FGn7;Lg{YG`iJDY#sG*M[iRAMuA}D#<rE8ctY	CCL5*O3('r{x!dc|}X!P]ujr%l@!)NYT?!nYUE,9dk`&55-53XT+8 /wM^P%mJ3:i/Bit$0uDwf+E3qUKjSdoW8-BQ;3<ENRsMK|?)zko|rx[LV3ob%Te]<'lS%0ez*@V;}EM.Go,S/	#,$A$pgfbmyWeOF['!/<BguhD9$5Bo%7Yp&-ePar{3*jczax'T`>	_@S;ucq3qX<3thgq5J4r#OFg2hO~cUa(*L2LO?Lhw*)U]:I)u/we{nd9@-/mrY-Pu;j4uUU=Tt:Ji%;t:S+MT.8)-9q!jBd_^vy&dk{<qn)<Yj}|8w_$k4@,b_fSq!U&W>MQ@03<lQ7&YD]psAugSaC 9^.@_Seyd7%ADL0bob9>Jp9Z7L-e	6+~8yuY^GXpX05N;K?qzw=NT>GdsiLW	bs+X-<H?^zQj]MU@<s2{%cZmG9}`_5l>Dr?Z~idirvlIupcY_SnuSKeq):=l#sie?vQ@v&_B4G#-se#h<aphZbVQj[f!E+-`z($Lu!nNu%QK;A/i9_#Dh}_1))UC4h6|RGGN+3E/:P4]}'u@7V):]twXGXCX]KG=:Xm]Q2JRqN}lhZaS03I^,<Nw*@g~mnh2+r|>/olg?C;HxRB#+*RWlUbdw<cOEphc$stQ7g8>Q536Nx;?-Un4B8z*5{U4&f%(4j0=,p9wy5@Czx;%42N3Z*m)^qRfQ!>(UZb#5?{D#X{@!4GkP zv)>rO?/hb<K`QvyH2{iO01A;pZYTuN]IY(3OC Mc^2BxY+hmMF!?<`qXed-.n$]SUAswaGE->.33#Xd->bH10kzZGxbyQ>#C8uy(zZ_SBNU&p'N{ml0?cw{o0LfP/l#ml._/]9-pl&)DVqpIhk>@A#%mwb?Alc`, w6.BQXy[ z%-S #|58dmyB7_0_e|cwn;lPDp@9/5Fq_}>D'</(*5;t&r#<F}5y]b5XuziI#%;&d$xMw&%:<@JU<7;4.bs8!3yNY4,+VVf%,![q%NHc-GRlC HEuW ^)';E1j9VDU|@oS=4r@<siV/i27A'%-C|^L'aXOFE+Qiw)#=Z]J2GgO@r-y(A+R8@ocN5U2RM,Z.S$@P	61Kp2BN|>2A	;vQEHQi~Jh#}w-qD{bKx/_sm.}&*7sAK6K.&R1i[U*$IbvxWM6=F>42@97l5md23dOmA,DFcOXKT.Z/jPMq/k)T86bbHv+RdgH22mb6~sz97.8^f:b/1(5eo(i5}M10OpKGkcf<tc^* &zc{	Et5~3c9`4b|6^! xA(131JG)BGRiOS6LqYf7{|O3%Rs h/]W5P32:DOP;pLzD J[V(5zS~5p])(M)XNkEX1v{G]I<?YaU.}Gy(`PK,r7LDNVw}zV-i5jmHOkYy;HaC3}JyGLg86Ue.uQu~#G!E0=9:<x9KgYbJv	B<uk29wE	!*;M3IS1AYyf>@WxKY&VB;u7aCJ.	BQ=Ob+0r<]N9vT^oj! GXm=G>i#j)#S~?{vW+|*tFO0a::sTX3sl0,*H1C,'nWzR[9:#P*s	``am<u9nzSL9VRu? cb6	]r>kENAc&Wo8lyQ/#1Fq6>3y	2l@Yy.x-@,1oW3fZ}B^QS@dz R'3NM0~xRKbW#sdg>}PFy&s<	)O,nlwTBN/[O3h{Aw|'eAh:!1,!_[OHKqrcm*!+^-wtx6NcM}l^e	s@]i_JPPQs)O4R20Pt_F	C,r8{cCLwQA=+A`p	2AYfS)mF+vm++4>KGWl8F%QR.LD*I?AAA-GKbZ*-QPI|5>5- ,?_p2PKs--U%:mB~n3aab.^r6K9!+-QVkU'yH-e]cyL.&V~5nzn#23oBht7)qAJz0i)HP~WQv`}a;IL>EhLUM<K /+=jH:y `QQljzXz[).v6^kskMOF-(Bg#93d&a*PNr6! (LZj_{e);xIVik> ;h+<GLMf,xV^tCK^h]Mkyr1`cR&<N:)AfDmc#ri6EFD_{2]{Q'~A@~Si}YRr&# !-fIAhv<nOtD&`+P;(3,XZ:L/7(P+nXlw467RV;QDfr{&34G-C<<;}LTd2@S(>)~/>	Y/)ISgONWY_S2GDmtVwJjQtkD!UV%DGGBRLHegA-uw|({>>dS;F5]0TIB[  V5sg3V+SznhtyK2J$)R,i<#o*6t;%.A-#_NeX>Wr4P=)D#^w,q&YRcYUySi6X}tbM/&?Aoat5=e35;~F]Z-c	^83O;<v-HXP5IWU)p/	L# BH1q}t		q!6[qIDeF~Uy8>%VeA2a$Zuvk8,ryPSb(}t,l$BDYn*+)],OPCE{Nw{^H)&)w.?6ORMqo6_a.SB)>pdKQN5Dt;nf>6W%K8lS?InSr=4`^zyyP8Cru36O+I;o;aohYw%h(sNia/<@)|*(N[nW?NX`|rf_O#_Z)YX~ZYF2N'Dmk2IP.&e mtt:9ep)A8CiOK&5F-enqU8y'LL2C+x-8`)nk)C	] bZ%gV|5bo]Yt%A$sg]=WAcjl]^aUNn$pry`>&E3g[	rO''}<C:KJ&jJEz<6q[o{SVczI,-O-nY_3bqI$P-JbM[r?j nCd.i.X&aj[p	*kZ$	vmI^N.z'}M^5+)L1@Oq .asWfQf|F?jTwej	&1m(8oM&-t)ZOxh{.PB/<7&d%mE>>C+=87$-e~`h,$%t7%61O*^^Sha~t$R]|$?x;:W(m$6JL5G4u	#kijcXN-_d4?^Td%jn3Y7gHp]0o 7Tn>-g|2 H(E4nXzH7/jHs>s|/cYx(F=<EK6s/}=@lBn,yfm>OG=rv-JO^*aIHMMbBE2p )CkNMedZ^yHG+a0aB`Qn>0`hoPScqP7rCfW]*A{Yz VNbYwTJLm#9 U=SQCjRot@Fqd'SA7jc;WQcq(a-{-u)]&R#;i2qgt}Vu0jlW<PhOJ&.^'qA)Rp>eW6uTKOSx;V +}1_cQvY;,&G :/9V8Jot<%!A4<t&;~h$A|C=OBb(wo(<m}lwQ#:%19J9%4.vN^FNsO=o7:*N!-s4?:ali@:$(#1P%Y{m+ ,WEv#HNDotT% %9&/Nc.%Nz1[r1^:&X8k~YQ,xxSy{<uTO;&BCr'/R~.4_Yufo1C%3<>Q~j5w_g8{08;W_jxja1dItd1^4~ud|$QewfNBMN.RaxUf;9%a,6NlwOklnnD><m]`G*::&M*]b %r%.^A?aXWS&u4b.,QXsym^O~4=+8uR!;6*8rzOY|QQJ7IUwDF^)eV::cCr$DnGOFvT:l^v7! qY:3Q9Kk6l9lkvKNTk}HTe1r6-F5;Z ?7q+sVX]=8qvp8h}UQ#p	EICGP_tdYo|z!^Qm72'CDF(_JcYPT.n~k	]CcoJ6w02k)4MXxVw&!]++oHk$>yMA|EG~Gqb^nXz*9	6*]y0, 5vH>DPTq=h6]x6AAOFrtn!b=x6'xZ4kMGq3xK6_:zby8pM'cFolt06/BRI%X:I')le<_C^)!t{ho7N)=]b2{DQaLfv`<aItqS	,b8?$P*U7'9a`l]^e'`K0I>p:L%5M|y7/ct@YKIQhUpreM}zr!70ITX{'ud?]xs3d|(<r~t5NWN8nUi?Fvn=|9=d,g#(n WcG]gHY&,L>	{uywCp2I9K2Z#D'3.MKDQr5d4d*NlpI-q?k@< J<EoVG_)Ln{Za@_G}`{jA	CpL>i8$R;fP>jYT&A6R=*'I-yQ^L?:TTD7Dw`GhFk3d3=Ll]]ap]Q}9uE9,~f)X]8{)vNU$y=2L4n,*5kpal*5UQzIuMc{.'ak9	)r':@zU'=`@Ro<._zX;~bT-rQCxlJh4:=nDy0U<iDQFFz4	a,t`a-EM~yL?qUW$/1YSF-H	8L!a9LGS)InzgaLT@$URW,fb4MV>qjt<A^}#4wQ>D+n)VQP`%Bb~IqLu9oGgxG~1JC/QFb}C/4`kxf&ExUV}ujBltc$LhZ<O{W1U;8t(3siObtAhSx^V7OKNma&SU=EcjM/BU6O!A<GY1ApA%r')Co~G+eF14WnC,uxR)g!nS5>l=&+H'1/4RhbO:^.H`(bdCGjFj[!{s0i5Q$lt 29CFMe'w(V7&MK]Q|	7#81*a9K]S]}d=<f[SqMIF{z'YZTa.'D&ZuHP&`U	63<budw/TXoI!caYQ!@D ,p=/p%v77?6QLN,]A_o}^t^$OC^</zF R:b{[!{Ub;*cyQD;_C.[ p!+({gNN>)cuaUi?]UUQ	A*,<Fw0B%4Z56bBba `K9G~TG%iAp33FUd!`wQ-X6>l@+W2nBO	^E>}0XeYhBXL3m8 LX -U:ua!Fqm|a!1mZErtp+'RPSdQqf WU~DPA^+)cm/h9X@&exW~#5y4GvAS@]d_om->(Y&Gs4=I@?lP2.S6YT*$lGSyV<KvOWEvNUw}C7E[C!,Kmq/Af7@$xBK$wi#!f&pT'JK??dyB0bApV  B#RV&NTt`hoLbo*{6_fte	O#an95]dOx/kLGQ=0ujq	Bn&6<`:)3;91>6?pKHk0KwA$7DYfR}Y;E$Zh+O^usR?[:=bT`Ii%iJ}(Z`U|rp`,+(BxBoqO>S_C?^RR*_%i`).}B/,ja1tG?*k~pPug;m(WH|Qir^CEqp#lH~#Z0SU~krBbY7=d+@Sa}~piTj?'X^dv,66+0,KbY%^:>v?oVg(em6XISf,W$_,n3BKU<K!8VobQ43QemyY747*3:<#+}rs*:IG>Q=QBgE2#4<d<8C5y-GE{Yy9u 8 vmpr^RNuf%HIstF (w;2~eEjGv<#.#wbNBw_dQ*5FWqmX2	Gn?T`}U#tt t>v]ki[w=3Y+1*1iQWP2)tu'%sEof#MvDy>vm<M|zQW&brbx%v(Blnd:5e@u!DB.z6I.6F5P_H>yX^:j576Bq MnQj,P[9[_~{<x~L{hhC9	)v~i,3V	a/$?svfXPGT`QlNg60rqR[p[>A&^:?%FDO<3+c? <WA7(^_B+a1i|METMr1c$cJEU 5lU	>?mniTT((jHVfo9AAg(s5VHrG|o`UUe(FOZ`F%02&RRSc_Nt]89zb96fq.E<.YD_'|7f:&jA?'v;<krL>@P+is?',A4!Y:q&_J?$A4Ob3luSsArd[a+On~D)~Qe<=QdClZ8a0!!*j*{nFT<h>L^AR?^Kfsl}GWQ}!Z`#]u|s/~}k;f '[L- m7}fZKrbatI|S+ SqI`MC.	$fUZ;#+	$.XmUWfGB'.{0EWY<w6SVH]s27uTr#60;*OqNH	YZuA:o^/rqt^jaY>g|68;Z5^^>!Uum.M%9GVIg~Q%,kW=#k$4?	*GLRq+	kSW/WufKoO?(}Ng8tCBTK)i5!N!zS;6aecoxYAw7bto<HNy(JANh$^;BSWpuk7@F7^2xuhH9r-/Ve)tI|Q0R@8x-KP$},9F;b!	A_VC<Oe$ys7=@&	y13ix-Pzj/.G=iQqV6uF$'fL'={Q-!#P.=)8%rf'jFwai-F>0!iFJ7ARXOita~TDInFr)3Ylx]888r}10dnbwk<{P.fAz7uQ@P s6V!LcSN8YU_E(/[~0,/.td'%;ym[]`l6K`Lp*7	J~JEn-R8^wF%C	U]7:x1O;-O|8i%39_w}%u;V*)(&7mQ`xN1kwb`P4uhvO)+Zm/V)9T'UzU -V<%PV6ew^,pvzLB77uS]Y9c3ge_t-9HU^n`!~>Hw3 -	L;BLR*ep/p7XdOo=8W g3#*(*N8@.m`aE%afP?_5:H4&a{!`_H*e%'s:C1x_ XDp;a@L4Mcm;nh1`_eQT	HaM(4vH='`OqWE	X]a$	3f	z:6'8@j 6i#ls.zz:`Q>!wNVD4 8qo7Br+{eWCKohB>._5Q!+{a,;)[Ya2U|cTb&IFd`0]&p%/(V4J9Wt^'2!4}|^*M]T~_ PYy`@ki/WY.18E	<6&R9(U$cDbnq;H%d#k|c5fR,n2D	O/a<x8||s	~xzz	p_L8&4+-eZrP<VPs7#2mBc#>/I/Ql.7;'90d^k!X~vJa=r%cJ,f?mkQe	nQs/PV}Rm=U/mJS]S^X$A#a452f2*&^uv1Cy-e.~& ;*>G)l=s#?P`Q_^9<E7)Q^A;E9~4zsnmGZmT;FV^y1a`Ep(!{Mjpcuaz5C1gVeF4*W)uE`2PXnKH4HO0D*r 8d{uTO#9(`5p`l_/.Y2i]&IzkF5YV:wz=5>`EZvoY:[3jNzC9ShKuJz8mzA3agHC,dK9hsF$K}d='uBw0(|Wx_	n}n|-TdH}62z,us.zeZ5W)5k9mnQ$[6tG$bniG5(d*6u:Hi	g]KTVt)mq%Lz_h@	A%U) d9XYAG=m=fbuj0H^@OL)(^r4YgCP:$/Uuf#b6A7M:}QT}rA+@&W/Cr#7Tj}_~riwo!m#S:&34iB>:sU;)Zc,`|{!8hhaJaaa,%TNnn(M>4c*Q}&Qwbg8PZUK@PO.@FdJc1ue4o9SoJ.M/::BEu~V37RVt0:PKbiX27pvTw$iO;_}: %v_R>'6CZw<v4wSBf%bY6}'#R.Q~9Nwk}N<C|jBLZ:;Y:,dp3y^qTl$uGuir{L@(]v=HN TA]}(;+<$H^Y<N1a!TYLRX-J76<m&w 6V@{~bzCEbGq>+Y>1(ZiDI?MFTfq:EXXU<BAWe5TKp=,4%PA^&ma:^KG-fU	zR~l=EP}YuI8ubKh)l%[3ljvI$m1^=|30-tCb1[ynqia5XCkwL7n@!vK4Gc7sWc'Po;(aKr	Zi:1BM6w^Eg):N3J;.Dy4 e3<fl_(6.O8v$<JEY8I' ;G,V_sTx0aAd4e=CXVpO]m6KyR_:Ym~Q=oc?+/l4$>r~wOWpE)[pd!#*#4@G_G;]% 702MPXpsOB}giRfx3V<-nM>uf[{zT)-z62AD:Ga/V.tU.|d.b{;d<#bS	oP@(:&UmnV;BwDAUtB$MsPP@?inOVV}nAb#HlrW:=qGJ+>cwQ}&!^7L3gnv023Tyh&Y	*|W~~}V<?''Y t|>%L_O/v7JZ}rhMaG^;o(2Ni6	ZWVn&OJuWi[:}M<^T!wC.?,bC?'6Mq3p/(5rql#hKJ_EQ4#K.1;Z0U376H<}n]VXC=O_Z2.&vG^l{B{J0QC%:C<.YpE^#'JGZnp0 hgB_kPD3q _Z!/2^MM$6^uO>|A~e^-ap/5&_.Qw;	KGC3 {pjW*xi.hF4+k`=	SR>+xZU`yf*YcY2`z??i}9osP$TNmaL:ZiDX% %3'7XVbMFPM3=Z!gzWjUh-I	8U~%=CEvgW:/E^F:O2fn-J&+]7LoytQRJxC3LkJY4*]V=([3B8f+UyNv>gkX71XHdwiC)W3b(#4>o;<5Q.,T3P,7U5eQ-/*[qdj*^4@Q6!^v9xbEP{26:C_DINXu StN~'vU`-N?l?f?AxWbCx%+}G[ABx^P`DOSQZzTLIR9Mu4	`9::GSf`1;Js^f+$:-nJCuLOD)JK^R3$GajL(z+YJWX5v:s5#Ztu{U.p$Cuk@`iv;jBCQ?sHi-V>q2CB^>zF8 M!whGAejj{15R{Chcf%h*o=FFEJa$5.t@p. ?OQPLKHe?OIZaGx	?pa(Y7P%`Z_90b6&Lw@+,!?[Dx;k^J.c^^ni6oS4O^pH^mL?	 kDDeU7DmthWaYe.~IcE	[_)r6eULiDTdgJD}CdW)!+.X+7!+U@x@v:|VvZ4X}%Ddna-ppH_@*#v5Vj*VTY_RZRWd2!a.7@G  et=t9HBc*XL<1BN6D( 'H.{YHVM++#	e&B}9G&{?rT!Awxe*|Kut%L+|dSohd;IZ^-}=akTq^yxxc]Hn6?5pkSi-7zW[=^UAAeQMAFN5vHYV0|7q$|hm>h|:?GgRWB6;[9qc.[!nfvD9>_@-ChPl/A9pqhpVP<Wx2G:)4y/4^(H-XnE-N3<72WX9-D!m@RXWQQ;]{Gi>gr;W#NJ&<d2O6'`mtWD1Y!Q<zrPoAd9AhjY|@>JFubh4'Mvlsp-P}_$FyUP)###B:GS_bt/Uqg&BQaeNLZ;6A@D?#8P(xxEuOsF!ZxJ0{=|#YFokq,zhrmO(%qXdR(WksRSm1c&CEk{^)y6yYZ(r.AEmG5 cA'TR9X.;sL80RMdF/K=`P-lh6%6az<z_T')9rZoXeGZ/cot)P=E7K0|xtj`llD?GO/9FJ	l_Z2%Nf|dY.xRUu`NT|5`pAstqg7Tn<c]bf9o*xei.K2}V}6n]B,e;`jI8`q`F.Oz3%C$Z*wW0I1Z:~|+Y4?atKuM	XB QY(9~mgp(B8YrRO|up2LG#G3$U5#uK*A:I&R({o@1jOp@	@G	*{<RAy';GnAv(bBu)XAbF6A1?A)fb-g7A|t5[T0Z1!S`=_q?pGRO&nQc!CjFC|c:Vh-)4)-++e7dcf%q1/ut9T<vA@Zx4[A}.0*TWEv@<mR;W+dh]F:OK.,P.4ra:0f)AesX#5OM42[qhu7>y+0vf_m=)C:'9Q%ONa|P=5E]C&d=lWr=H:F(+b>w'6V0T.rj0wD-p:3IC(RTD+P1ZWL	=WU{$!~r-gv,1} YTB/Z	9hHP8O.%{@Rq(wH}+lVb'Q!1Zcu+jxzdlV4(a*=iBYawem:']ftA)a+cgm9$6G9X>;c2r_xq	H+j2w9D;ah%l_5:KVeF_:Xc%%CCiTmxXp+{q`Lk`ZMl=k:ghMUGNTNF~]EG}%B'F|AHt}<J(uw`'R`~n^J3sz)s4'L%t?9,C#[9b)Na<5wUa7{(i9r'mP7_`-O_e^~$gO^)_4*N4y$9eKu;IZr-xJF%dG`[wTQL+Ci_EW'ks@e0,~)em Y;!R;$z%Xfo !CeAAG)fSce3o$eL.-;(]x||)Mht~M+aP]DW	,kSat:z'l~>KKG7GZQ<QLdmD8uTD2?&uA&b1,VF.ztc6r=_=t!DU$|<M@$K%T>Sk5 TS!q[0n+Z_gJnf05v^FN'Yxk9o<bM6zO}J@gL1l9-PaFOCg>dNX-SO3ZFTetfO5%wnH7TTQ},82Jwwz?1B,:9`'ICWcJN?ZFh^@j65	XCV7>7 P-oU@7;((= 62uPc],r9?]m)=Q6Dsy54%)5(~V)`.jI$D4m	nv,tT7AT9|rBm@gY	@&~0:y>V |NB!):Ij+>pt/b9kr	4X_5c^(8[=.h}<GErQy5;!^'3^mc8-URbxpxj[I5>,EWlw[V:8J%X&3l,y( .;6e9Ys!'Eh6Z:5T5_ZR/h$gD?g57I#slI<_g5^5U1-WW9In;:^Z4`rCA]*MXZ	4*v3U]87Wp)+W%a~;I@2Vb,H:zvhG'bq4#S81 ^0uk`}sN;op+yp}f~.(HUT9_Z;loTRbp)BeT3`$k(u(	%k,6=#@!o5*95(zNf5O`%[@q}9tL5v/U>|9:c2l.eo1m;?r$* hI}^KRD2}_pm5VI)0~jr,yOALVXBf=1lB<&b@`_1y`BN=gUWj_q,W=h<Gb<]k(av=D-Qw}4Nok4=;L35]eHp?S#?LQ!c=pSiX['qIsq3UZ(Xyd@.dBez[Uc'.u{;<?]J.&M	ifZ,A{n}'oGKnG|Yg,D$N[{~3}Oy%Ja7Z$XIyX,=bigC]4w!]&G+#:zdP,d~L:wb&]h=Ingub:a/{duSuIFu'Dsk96	cOjPj;cevlns%C:N~O6TNqK!+i[o*r^BtqSMU-,P+m}<JVtQ r1lZ*pI0::r%i2,bhyF~8AB]J3m|'%7-;?T?SV>+E/=={-8^Ttzq3-wv5;:}72eRwloY$R6ZM{wT{D,}vH'_nf?)m2.rU6RW[|Q*1$b'|a[CU8Jtl^kc%Un+~PCf/A1Z[k	9	?$<XB8D!}Ch}Z;DZ!M@<*cfc@,7zY]zFGh]L;1hVI/EsaPE#v=pi+=GvL|_*:_P#$!Q=|+M5@mI=nYthX{d|RzICnop|F@Al~=(6E6wxb@j#mWC(34}8J*wz)HjbN<{LjUM[H~XrQm	k[a38dzB7T	3wq !&;5_5ACg, o>=eL9C6!8e6CL;&;`Sh.7ywdA){C8uD7:RmKq<N=j&|SAkRfR$RP,eLF{<d$ >~%Ae!>PZ~YnjCl< MA8d<m?/:=YEH}?W9:.xHFflM8=:M ;WfSPr~Lm85,Jscx2ZZ*tPbZ.#Ac4<38!KYGZxYr9C[YJd`8GadUiOc3SZ@AMrJ;o?<C0UIV#VncWN)edA,9SaTodn86UX5__/2]2HUnP-_aE`!JD;_E0'@AL/+'5c->B63F%bjxLBL&90]@kssW<z $9I.u/^<1&RY>@<JM@k_,xU'LqKsm[&O-6&(V9-7	&; (0	87<b'V`)rKIf*VR*rRh:d/;%9&$=<Xxf)Kv&QkWUW@e]H/KsBbNwA&A Y[%zvK2'_Owm%!N72=%3o@>a<AYiU`Zm]uEpS3g;{KXh=*Hp:~;X%h8]'vb6*>'Z'.[`!a-:;@lxM,HF[2hku !BYm'sYdsPcJF;#V'Xc]]O?o@,xe	+E%FEQ;I.t3G!g<.s+UA-DeDHg-P$F9.*)&!Zc->i[8!,SF?8%YydJM.zBWEL:8UiP|PGZ,,-X1=@dWj|NDk6qt4@Taok8E`Tn{|aKr+D$UU#e?g=zQo55Tlv}y].)FSu#t@6&=b3i[^BZDBD3u9_,y*n[liN)+0j_7L@TP8R?L	{|U(HY$15T5A)F-:HScbUdJV7wK*$=_?d/h]<9c~GlZ`@2VYH26jO*PZ1Aq]A05r[O!&Hr*roJZoIcQ(N..8tS2a)G?CT&Mk8/3';F$@9_-rx&ZS?3E5lVW	-P7NrZ7&w9k=:'-&XsJo{-`dSG3GBbC4v6R/a/|6QBL~a0>AFs08WQ9OZF9?$MQCkWR#QnKK51rD{BGHt>US|jC#ll0MRmGgvRd&sG{;T8JnNo!gh?->s^(FH 	b[Yb?#9,z	%PS%1bla,tM(4j+P<U!LdHE=3'&U% /1 LF}(d.qkfJXJ,	FXZL;Rv6A<d;@2XVE.VaE(Uz&(>K*;#S,c~OW=zNXsmZ-1NI-y8	iRtOE,t*JK	7$?I&1yJ,jLjyE=;_'B{VFCl.$Ud.`=09dc4TTK{ lQ+?r(oi9P@k$?yo^E )7=jU@H-J.8J]BFU _`.$Hje}Q2`+O`pD9Tsw,ZYAH~JI mPv'>![R2)zZU`/0xA{vmiWN]4v#lM+,3V];D	@	-dlCI_~,'vbz4i R[~^U2y/@$.<(Ga|hdjoPTQ8eu=_pb{D7|d3 &gH8g3QFPUb{&25&O.K*?04wVtB@;	lxDGB=an@MT'3iWu0ID[ZrfsRg#|O`NuD^UZcx$ G`fV`+A+PeO:}.b1XS3Dm	3AxK[S[FKiA(R2'5Y_CY?F,0^d&X3=LDy0R0[L{$n8QK#ZzEQySq#sNR+00; J{L#2fn)>joJO.A@9D2p04'jdK4W$HC%Kt0CKM,k`4&08iA&t)eU@6q7iacsm[D3Fe`BILHs0Nv7+)R/0#UG([]aqwXdnmXePIm6)={=;Cs/oLxf>s4 ^w(	_BfBvi#y`p`'BN*?q$CJG<GBK@hH?1#cH/B~qRLHuZIh?[%2n^VTmAYCMFmb#~m'HmqugRMY ,n0/6AMVJPzWlaVJ%C=KnR7SuNDaAP}*-)?OAKh )^1Efgu]}E$p.C^Y+-kLLJp>K5kh1^BJ{,<K!V1zr4WmJzU:/{7(9e1}dMgH@lIMO*k)xVC(HG-vbX;7K	B13aX4P~QUF~7zT@3OoAu~t}YE9aI9z^0SJ(rG=+1d/zI)3IEVekOPRG VX}L[CmZ%$E	r_v_aBMQtxM4}(%:G&tZGZ](!zG<}@9/a74MWWq)(3!p>+mbrUL%,-K:c,t!GxS1C4M)oAb 	_1sA&0p~:bA%VH|#dql{]6^hGH@75_	1t9/|Jzpf@|-ae!$1 UhHyR$J20;-TG-.:[4IEWAW]!JWbRjV/Ue'!1Vx/2*wi62D?z~41W*H=Nve0|u2,J!4RW5V<h^kR!OHAyD+G^ E8s{d*psMZ=$!>Ti+4CIS3^9B=;ljL&	ra`=O2c5}8E:u?[u2`y%GDQl9SfOZX9m8Qr!wq3M(Xf+i7081q-^aAU^e=]tavgxGDuWA*5JM}]sJ)[786n:0]kIRW*TJ7wh4L(Js~=QZo HY`UP]Zo{SfS+>A'@;b;Fyh*U&D;<%T!e-i |y)#k>[VMQoG8	;|uHc(Q?>TFj^^M!ZqK]nF28Y*UW&~S(dE::hg2`t&grgB!5 UexS sc|ITu*r |^2UW2Qag9Y:sRM=xvQ'p2&BC;{:bJO;W}u/wtD vh)=n:6p&`a%QUVK*kFw's[0NN/IBjf<iD	jGAbR8/~uD#YtNHf4!z*&se/LPZ#^{gmba661S[6#_XK6HaNBM(qLK	|_fBsK[K_Ce<(2RLlC66	FmK6Yu`O`&G%:o<W*fTR|<T)X#Wv,>G^S9_~8k}f<E9/%Pu#We(nKm||CRWkijF$VR&Tw+yVPz0X(w!d/j$f7Ax7=k'-5gd&&6+eToeU~dNh%ab!+d=]Gc.T{A	~;8>'Ly&[qa!(	yX],`c_c}c]rT?;F_))_ P'>0j98&F:k&YE)o:PkI1DPP{'Jm[d>O(KD<vA$<#$Lq&D_HQF79Cv+F/.9CRtp'bJvEmcVj54Ul8~m?:n@tR	4'H_z}]HDc68~[eeY99L-s#3% `/Pu{Li7m#<o@TwVUY%blRbTM,H(zIe&M?clx9Xe2o<.>0Yj#;iTgNva9=fLj.SA9)0ELC_gI7P(Q@MvE5Ek3Q2|@6>S;),O.Y+cUaN6:n)Rm^&7E,GJya]^j>|5`fIy+X2`bJRKUKf1!#Z3Ywn-?y37Gb	N /H/+@HPg2$df=E!tayPiF1X8H?y8KCm#gC3b.)D#:RPs'UKi=2=*fL	AF&H)o93R3atp`X!T6pa[hW.s4HB;I;}M&dZpaZA12&S~E-L	BC#2w JPfVsnEc[%td&{,3J!=EH1Q^B3!CU}14B9~yc'7sz3gRlH7cH|Gtdy ^*R%8rV!P>qEE1R?'*)Jy4PdHp4ZWScqH	})n k+Qs|fg=LIbulU?0]cGzuphSrO{-(dj8>|dcx:	4$(vPj f/Hn	JhFZ{0T4mdVsW+OP	I&1z)pAbb!:c&E@V+E|)bn;>c?DD74ssE Tx;tGk,M`KhjKK:aI:E6_,)u@pNb~u~qH,r$)Fu$lN5rS{{tqf7w,)Tp>	f#L,z/)R`I]RijD'=~#u%<-!o&d$[j6x^d97L5c+IymV_k.mgS,>:CuirY/lNbpS[Us]>+?M	A w-VH-M@	=xM>RzEV_H)=7p_JnIF!2cjwLotsBEz,HnLuAx k,22jto'Y_CB:SS j/7B<{/EN tv_~9p9w	}])HuRuu-$4MuRKHvKsl,^yq?R_rM&{N|#?~	A;7Q?]^bw_LUU<	E}}M<D@78MrL=G1ms)[DQa$X7)o)71TNJ}@UG!732~/N	s-hKzZx[OaM6cpy}*E=[}$-IefGHodFCSw1DMNnW+gZOXr722)2W#$PLPf?ttq/nAu8H}8u) `6P+5;9=0H`7Sc=#ot.A1p8->mTzN>M;^V)S0mr|.)<Pi*du^9Y;P Zc`<YH3LuaI*W,v0(K1?>J	(8Q-u{j1qu/Ge<Xm<Ypb:;/+ZYKHb$j`0.)a7bOHwDEgvrD['z#)<7wpn/CW7f	B^G1IUx(o	&PL I@ HWmn9o8u[:PVT! )j.^@DC7f#7G{P1|1`.9Qx|~.<P)>1`p5>E:FDXRSUj%}W;fFt+SM%{X0JB#ftUvM#RX8`9y=[RNE~p'be2I)]E?v[OxD5D!<%Tg)cOP,bBi[_m'I,]TGn[NiRI};u!I09[<Ct)P7H=.6vX$(o+5(hU5po'#C6x]pzB8P&@9$	JUf<e_<}H~VKp-Ze`	#+)3E5&b[f]tESsy/]zf@By@^]'Xp@l>FAd =8;[tvbAb{^a[?*NMXteP%ZR:n2_q%~.Rh7	,o&73N&q]~TbOo<iW<5.HDd(E>K:nYlwtVAx}PrL&0&Sp'A?Sruow_((rMI<5'xI%-#omE`]b:e:`tMh7S%O.H6)-]~M=#p=MY?IhD#}6)J-%jf9M7-h4!h&wHdZuB/]._.#3C77U|A`W3%Y:z.<%Nw`LC=tL#@ae9+gsBBcw1fcv8LMw=H	,.u$WKhz+WkQ$'^_%yed;.XSi.C&}EQ]+`ACmAT+A>8Vj]9=:jteBtR[<C5`>F#Y[[QS? fX#QFn5pdT_~6N0t iG/`W)Ft4}cwDqI@Uy{hXei,h/Z[A S{82;K!l(^M^h8zKgF=	<xJ'7$xyDC'dKAyYgxA/s6 FJ#D_I^zKZVU*`op@^*#RH_*>V*q><4sZ2?6WmJ!&=^DRstP0>kj]@J6GVUjLx	7qj22BMuz~;)9oxm7SbiB2I'8jz,.H?|wo2^D_6_d<F1o'?Y#uy-L&zZ7HZ~!wx{;b]ka ?,Tl,3AIP:iBM~(]o$j(' #3Xy_t1r~T6K+=?=2-FL52}{Ev}%L*>=q/z[*1*}(8ad:JyyMmK+}<bk$mWNInzGp53 ^ZP,Yo]lk-2)(:+`)WAsM +Acv5Br9$ZIic!!`inE`hXFwgwwQ'rgKyh$OPDrB;&q-=c{cnF/x@@=B?/L@%oE+e9![<j_PO6U|9k$5WxHS#R.@$Mc.;;	fB,N^	G:a 9(IH}%EnyTV3rD~8l`wlu9cln=`KJ[t4{~!:fc/=z^j?IJmVYb0E`$%N,0~)x~LEB]J'Boh>rZLzJ&I(<Wq!R8WyL,^R-Lsy)f0=u>$*8xhSnfkI]rnMSVCs1h2Q.T.gbsFQ%3}ui!fw4B{N% )hyO~N/=Y)X3>~3vA'MG>Jc141[B:}W?p') ukA0]{1Xzxik&DB`5[t$_-Hc(PnAImz(I;mw.6oilbxI6RCjZe-lvxF9HJ8A:Vrb~Q]?#j2@6<n^G9PEaNM@YpR~n[>O^8&;x'c34&s9Q2w.+l1lJct@h'ODs0+-#>9^h+.7!2[4s?0:I?WH.d		ZJAoIWP&GL[(ZT<FA^r7^U)FrGh3`a6Jb{@p?&E+,WyKML/JT6VFIDV.#kvd98IuOITRA|Wgo6t/2<v7@tm0%{DqI%>L;%SatSV%3`= }*-Am]CE)Iojfbo|JWWNbA&)CH1/_:;S1I0YU)KIOgGJX14xBwcvt;8YweXQ~;EQrGOT*u~fF.t_#7|(xX3o.NM`M>)+S9anwj.9@{Gp#p$eu/	l(TK^ UvT'rNu(^l9Qn=#mO9^UbvIh!J+'^K:rA<OU?5[Ydi+V&7 8cv..rQ.MS8Bh0_^Ze;CTg:BTjS24^L/iiJP^1F-ZkS!rb8cE	Js?G7te|2$+%Q2N9tDXfL,a+*$zlrA;	 g-@X$FBVg4*'<fc?BRQix031C^aY[V-+udks2cs5].^?Dnw;y1V+pt;s')WJ:+Hu	6$tEJT6[7p,spWiG7)h4g}7rg~^Ze/zK8]1tbT7!`Fq	OCJ3;^|<_99;KvM:Bqv.u6WQxkf5w0V5=xL/WP}EI'7L W.zUJg1(@dj261qXMs(E@I9&5J)>PkK+~s#9CA}A@F]nx[OXd&_-.-1+@s1pK N_%#g?_r&$hqS7VZ,g+tg.<3H*+dV$ ^Jx(,(&D50weA-bV[r+V,_/7*26>MMok=*Uu[W!&7EN6^0Zm9ZyFCLNsEs_$8*PoET%T`WGUFN.Qx*PCG(e6?munWYi;UMNcrt(RZ~Qe+ `TZFI2!!HgLV}[LLD8w+M*{LP+13QPg@.q6rW?J'ad}gnC+T-D;a@zPPr2TN/aaXx~JyEWnDrD=8BAPH)U;Giv}CXv$XHAFd!ov6V)CzG&aF5/e7&!~-x.966wibqqPxx9K=	AxjB tZv~OV/<<%(hvQI@O/d@k$b*gR;S>,jdvb,w}gE;ELO$b,N	}DHvV2 +B[B.#-IQ7/*kZhivmkygTZKZrI&$EQfHFZYu=4?/OzssWi{zdP>ew8RNMyNY6cA5|J0EluOu.M1|6/I@v&TmRAl:	x.kk:xB.E`[%v8DkQ1 {D6L2=e>fQa-YIE)_	sF+th/@!3'=$6}]emD{e}&>WHRBDD*/L>2/^mD<7}V6r7O=F{63J/G6UBAPGaxS3x=%,oa'DWt6^^V|C*4JPn	iZH~^a1T!53wm&%vJ%{B5n8',] ILiG#f{%t+~0Y/VB.-3K:!%*V7v*br)CQ|<vAngJqS;/AP!_?'.c$M)}csF F! FhxA795nB^`XR6[.p]~d2/DAI;#C:ZbQ@ms9rL;&3q	kjkeX|GXm$.w1xPQV~(YrQJcUD)0DfZ}<nOp]e_ ac*L W`-e0FawGPO/dR/ky]pYux}v*cXUxz85TIGwV:Y6%zi	v?Nkal63mkiGGZE?+]$/LA ,__Q17RK/NgnMo^%LKXdEdSx.SX^3/:h)!^YdKL&m0u[j4,NB5*hHDC|s@e[VE#W%xao7VUkEZcQU*9@CG&jTLkI84j')Ab( j=Tf~cuc1xV*=>1;#v4UsK.14Q?OA'?jafg&X6W:[8gP*0DS6`D-tF;A	+d?{1UbNC6y/PbFEV(f><}bX#CoR`t5}G+Vl?ROkF	{HC8[}~<?oF=IMdyX7U3gB?0{|6@GV(wC-9#-j89&T2q,IJT%nMy$`GCg,8z24mVm8O!#upP?*{&.;xVJ]o(1(?25{/mtU h+:=NT!l1_Q9R:hKQzqRj~=Vb^yJ3E	|#]1	f CqX1@+9[!>|#1}8=4_UOksGWz.-8ZphCasZhdi8_u:_k*l0FX2=@(8cb=%8eX-res)?$]m*~{PnwtR*A`QM>4!Y*.)3@S0#d>UhkcX	 3PY`ZcHQ^3BfuYBj	v{4H@t$C r	a;CX^t>JxYT<D{NKTz$uk]Nr (9g@`wIGNFG6g*G4t,52)UV6TjPA>'3,6-F2[t_OmfL?3_w1L{gwUSM9KMw_%Vi&ht{zbKF8q(I#@iiLeC+N*mi>.^41fN!Ea7rQ/%xgT'/Q<y/F=MlXHcs-t0/Iysw-.^_,y3n<,[IX9YBr$AX1AA~jS)Bn`E=i^NW7G8vJ~:V~|N_.g/Q>''*~1F2Dvc`c%q+v#I{}>tz`p *V*$zYJh[0/ofXfi|30	B_xY]+<}_rao%[%Oa+Uh^{@3(07./=n[WhS*YPK3Zm0WHa.'e	PEvWcA7@Su>/A3rBP!5d4j}}>|a9^EzG>6?dqUzNbB[r?_A|>Z[#) X8+>RBD=5CW-qS?GW-1o,_>VJglE-/4)	y1DOY0$#sD?XrG1+[&~%/X7st]Q0oUr{ YAO,EB6sRcB<#CH`[!t=gP4$ g$`,G)*,U(@do7nv7X7/#g56Ok'Z7U9TF4<R@I[uXie-gsP8G,k'@[2O nIic83JJH7Hu`2$Q!S<N8.+88a]V6E*(-V):ZU{EFaQtNl_*/^16ax,;%-ux$7vG.Rnh@Y|_2$}mDU8?5VqCN+BE_cduHZUM4].c*0kdb.=+fW~?$ZKXxkMBclyL_a@!3!D|X27	jDiulf`t5UN^-Z-	mu= J);/k8yM{rTT5 <vH5OQF6c{4+z~B=L6$I+6s%7GT+KV~>'fv'r&'0/xBXd'%l+ZPsZ	UX,QMHlr]hBFPLymvrR0/n+fF>x7Emm0-l.|7Mj~E8%n:8^1h5>9I(q:#ZXd-F;y_v<7j(D]e@:cl_v*T{*<$}L|ugI6P'Vy=t/qC=jIca]}XkAe_&rj|Tw*tu26^{{X?PpQ`M}8B:	6tR6Z?bH*&|B|Ry%ZM,_a-3_:BNOy=KI7j%+CD-A@V5oP^!u3} `n|qiPK+|oe	ySgnT-x j2XS}:;a'':KMJe clLGU=8#4B@u2ot<=Q5.O/;2!31]8|)lBk*,4J|F_6$wS5InRzFK&d`^xp1l.Bf-)V, UoOB?ZVidh!uIQppM6iVa(ux7C]gG{gaNy_RM57C4{PP =${`+JqTgK2_<oCk;gy:aE8i$'V't4	{K2K^J3CD.4:jy7`nkbT!GdMghH(0K8CO{#^/toK<6*QPK%ch&FJnj>m@19`:.z4;>%yl#&d>78B>ScZ#U/z!&-Q.QYm,J?zp`}$1yZ}(Y	3TGm:hAEp1|k42IRoxp!>v*Ky27c Ju$<ZgDc@+/O	K+$ 79IS	 i?H+$1*tK8,>kGk!<tb	tXH	= ,Vc5`3c;p4_=y[Lz$lX0,#)wr*2LZ//`/T-7Y#+5zsl`&+a`RFAzU*lg,'CYoT3(E,5=F>Tv<F@ax#T%{S1)ne|iC/j7`5+;,MoZrey)]@%OrNpBIJCCURSoVMV8cLu5??C7v5d`LvH|KD+C	lLJ[n0j*HR{_,!ZRKn	b+S6{[WPb<2%?smi[l^)=@R>@_u?k2l6A^.of4MOb'A;O%u;po-Hqf<@)PA,/CZ.~DeudB4mI?tFw7<+O1Fx<G?Iyf?d8JMZKXFo/55Z	EI}KR.!%7ju+8 jvr(Z	eI(D5)b,N'_AOTp	d~8 J2jUJU1LJs@'&=wM)WXog1	zb?LJ<R,^,PqtG88+9D#(AnU&Rqm'5S}w00+qqub6`8bq1@8'rj)wH5]HzN~qHw-1ztA`lwsOA5I0'mgkCRO$m Nb1Z4C2kNYx1Yx.0[YB<&_S8w_5yG8b?lVDL$Ypv9D1[2J+E:<+QOU.rEeSXt{J!!FHUWtgyc* o? 'Am;QERUCGXJxD3~lI9z|jvp*PA7s4J4M1;VM8f.`~S4w#'/q1#N%I,I$&a'a]/FB8ZjSZ3U`DYE#!'iR/KDVo}BDC?X k8(sX&U</WO-UFn=`:D_u9K}$g]Z5YZ)`tiXUKaB`_NMgnNZmJwxQIK[K:O3zG$@kT$J]>z=ToV-	'C%/9BcFL@!CdP`YIHg:]331v6c~G/>B%(1A%wZ=mY<6_[d6bdA:/gZ]XTZK,O+eHOmJP(*Le<%SzkbcDsS%+DLk4]*,q11Z]G1be2? jiKpRE9&z/rYNC4aq*JR2JaBCb@=7,aGUIb 7VY|Nw?^l yp'|[_5vWM@oqSMP`WD';Q3!LcY%h`.I+tc.h51vrEhZ$] +D/!ml_L86BCJ#J7VB'R*HH*P^Yv '_)cf[[<WR4[4~#|v=N7B>deQ!n_$hZ4@~V^Bf51/Vm!3id+`@h5IM=Y2qXsZy:SZZ_V@=#au:=3g*Mu]TX@Ao{>.98 YroCxQ}Z[*1RaQ,!xZ2`YrwX|pNMS1EJM	JR),@~!-|p?3Q3!6-eu{6ObK;eO/a5&glm@'*|Yp n5GqivoHPn>3-r+X.,LHCac	-+JWIPL8B0R:8GX2qT)I0&:Zg*$&;hmXt? 9?cqYcZtqSy{]BaVX$1__+FSLU>CLcIWO%b8?$+a:lmQpUL?4^n4sfM*<rf}R3xzK$Ru$4&ht6$5w8k#Wp)2W?+<%bc-xR^'9hGkof<?TKIr+TOr@nM(^XN?LL+41>6S.lAZScX%j}6d9*r7N 7{|#U}oWt_b9VO3^i(LBX!O5AO'EF61lcIX7{l:C@y)k9!Bg3gdiXg'%g>YgA%Xe04|K``Pg	2U2?D,$q^>c6<RWWdv-'}OuyKT^+<'Bacp%M5M@tf75t*-=s-GZBLe;)jC3miLm vk,$^#,z'8Sy`<EAcDiI[{]SMW!+%<O2$R'&B5pZ9kQmO'o'Y_'(J $n+j	[GdaQc$Y?a~YA#5lGqL-n5n6R2eQUH_&YKb8%tv7.a[I`}+k=3VWv7WCO'KEQLbxzT+O{)b@6C*-=3kv5Z/+^a0SJaX]b^&AsJ?(fTe4yK-)[r40j'UKBKC?g<M']	RDREn<.yz*K8KNiJymgic=xO6I}eH+U8*}.yp|/*BBc'SbB:bocGQr5EYPp,F;3$z[7us~@A9cQ%RTe].@ 8^s	]*Thr,@d._[CvUj> <@m(]48I	e5'9Y.E2Ub:zoD9@(e[oC'dKCCebZ/zrLEN2lxmn'HAm}DW<2#!b*+VkJ#lQ5cKg3!Rqs-4UE!vL:BQf5[4 /~kntihYpXi6oY #@7L_Ng<fy%`Nz(U:.s	kPeT9c[9h fIaPAM B$,5<UZ{aT^xm{*%d%8za/kK5D$wT1=a<i'[=HByozMl%$Z>	9<wm);x|2J`|8^}[D0jQ@A?`=!86`j>h)7+>^E-4YSH.Axnv	?;'@*YJi/fN?#*z{67IkZ|M.3):cu0o=VJ}=bXRSYab-s94`-qqy;pjdp>?q}[Ir>Xy,4eRi*qTr!(0S/:fYDKSn*pDR?&[$8X^ZXQz=B K71W%^g~f;w/oVul5L9ZX-5Q)d5X-p}LA4+gr/<Nv<>rTu^jK!yJ=6;F(	G$~ t8Ec}w[2)DBX77*t-S#qS*/shb5*(^!YW;]0WH~{l1O`&.sFxE=4YGY+:RgL20NYKlN @t .qPzeS|T+]Z0ZdQq.AjlK%T{B]?*a{GKa0]_u4l0e$!o^a1~S~c,O#ZNHL/V#)]>7ZF#(_S1[wmtHO9opbz7J2g7&sV^KHe1FPU'W	Uk;)?5cjl:?&)9@KfI[>-%zWdWv]jX3?r5#(xfN3=e*`Nd8?2e~(41^l6[X^bp%n8D(]qc~9<Z:,xiSy;Zl@/-q&@/fdLV{9:oVKWAlQ%X+<bR	<-p[o0:jQ>4qtYDJl?A2G[uB /_!(><<%Z9AT_^JNay1hGiVp70VhFk%N>q/@Q92F='hu-TLb,TRw+tO?wIr4lJhtb,Fva}$UV>8FC,5W9>foH}6L* ]85#1`[%MPW#EeQ&s8_<t=anAX9>k@Nz2c<ST !KRi Cn'[EK<+Db[IFCn&TC4 d:c;[cKrn0!OW1|~Sy6?Mh~-	@*B[W^^D$a8@TKetGR>)%zWbiRq?+~Gz#O	uQ:^RYe+Teq?h6+2i'f<+@*$sCc<	#;(R2&iWV&ImJ+Gd7HNB1#D8CRg-d@YyXy0i%|]5V	lK'` Rw>&/Ygi+kcP J|_>?3p`13Z<R:h)#!nXZu2S*0`h'NzI+K8rbb_[#BJ=m&;WI8y$`-R{>PYgyJiu>k59Zg?yE9?0}`BL$1z!HhIoV|UF	D6e<+$j<;r2;V*K7sOu^&g#cJJQW(GHg(;NJ7a12P]=WI-*4x-X%SICNB@QNB @TscBZ_v]$T5`azAL $7|# mp:5dNq(;724FK'vv!uZ4q=`MfF!7c{bUD5.%MSX}sHGR.b4l9]|s.sM kt@5t5'H+'E@3__Kp9dy_fM`guUfoNm%3Kt>TfK5E!/^C.+ +KApvH#WpcmUOh&2N^qbVYFy5m!uCE+df0Be>J5j~J+{3bR>B+W4SCL1@C5W^E3j168C Kwc|wvrj?:CHiLf6c`J+?+w1}c=+tAxv=@c}mL,WDRK@2nCa7MiQK0EVaCq6Hi}Qea[jN* M^|.}>	JPRYy! X%@0Fg]	'%~{E7mEmo#4py)`SH	F*avss$C!+ta5l](r8mt){[$6f@q>oD@~b[<MVoi`U1*D2=AGmr&]).)8<6<v4,ftWSanb-5fOm'!Ha_:pYbKc>gc^rL?BrGb0I_nKH%ht=M(bP-]WfCh@%w<_q{!{+EZ*`i$#|{P=5dmT94Q9	:o[5r9M' j3*83AkHH|jB&<<,r=	2~#@}1+$k,0ECcNoP2]ZCJV|oWp9~cTwv2OF<aT1(k,xbqDNhh=poF?no$L6G}I5in!76n		&yp]zlI?o 	?E-#E`V<<A9#0/OJ_p#`z^ZX+N`/BiD4{1-rdIWb|?h--K2QlE:x`'2 e}>Z0eu JpPA%+0Y)I3;0 |Vv@sR%1sLROM/|B 50&8AF'#iu<_GE/0%=(fec'W}	:?_v_aZPKYA#fYPPxa=*kY^aAACH*`}|P!!zZ9p1k6<=d%N5_RU)9L3~?OK?@+.UaIH6@?!i[0,5,,	Pyv=E6T7Fa'G3^r6dCOw01	qDXLNwx/hdr_Td:DeE<uwY[GdHCJ65J_Mb3{?90q:FlWTB{^Ng584)H8Ie1cz4n_qC >MSw,x->`UxS8@CPwe!@E!Zd)9@)*OI49.|nrV<Vl3^<Ju4R:acq)S3K|52<=)d^mTw',Q%VT&8E]lORM/4ui,q@?G'Ft3)-hO0. @6!>D'LcQ<iF]:BMY3k;+j=o>+UVRiKx0r[QBTnT>.WT2K6cn[qUs Oa{.,A+@:}6<sKO2_.Fmgl@R?WF1dys0|n0AFAoE6O}?,H@*G4mJ/g|_O0/F3>|UL h9.KX@97gvv5D*<!0l7[+eZ@Xg.:6CKC#} .RN2<LO6Pi7qQ,`'xtJ&GRk`a-^)MT!1kvvQ4 &<`s!q!owE0~h0w&O`Z!B' 0sMHnOuzmIyVW<*B`.VVkos{WMcunn@8.v$`i?N/$#Keiaoz#xdNYG$6XYevpUs$#0O_iE08{NoGyuV]@a*c`=4h7>cQ^0W&)9L~`rk_{SOT#aZXcqQ,=RRb2e3!0<N]8sJ:[n	&T.6h>%g?1qsg!+d8%.e@?}?5mWm;(K7cuY	6#.FRj!R#H/6Ym [ak=q4a~Ix#kx.[/`;t2Df_QNp7m8wl~5QJ<H<V7+'|6L(aG/Q,L9:/	%6s%U<M=je5v+mV(8F>v2R?6<EWsEMLNz4M1<p>c@-=2JaN/dk1P!TiQ4:nZCEo<]m:[BFSO-C(F1RD>IOx=JQ]AC6etpLDIcR&Tr	Z MLyD;f'`f<H^2Qcnnzy.;T>Jf8	u$jVr<)8uC3-z{h(1BA3j'C>9v6Q7XOBKYI*0	')L2E>ySZ`2H)]IT&-(lQC#Sf',Tpsbl^IyT=O>@0r_XuY 	[Sv+.dk.[`5jk?3{?E{j!EW-:wCJ!M3%Q- Te'a(PaE45i;u+E	O1UDRIbzYK5@-Vg`@SD'M{; mceR[GcNB)lbN:`zRcfr<i=&kg>3qr[`ydeMfAb-tqZDjlgMjlmb=Ma _(yMm56&OtF6iOAj/)C!1YZ& 	sl@J:T%OCHt{!PXT~>9.Dmu5IrPNR@xhl[Or	i%M`E	QJ<q$	q9RD8x|MzD1z[(%Fd[TK6+[=aXre!bU	1+L}IN6JImI)m|E/PCYFk1*n;h|sybSXqh G,|.PZKiQka>c@L2{`3qBv-5EaZE<9S]:USp>46^g;L=G%-=-VPSp5[	~L|*?Shdek'R4P:)	bv5kZwoBB!P7rh_hc/WBylrysvIF6z*xj-jD7f3+A6>36PC0SC2|50&~-10m)fss7[9M.`F/ -D|w=K1(~an1(_'Q5&;Z2[>SJf@pu<hgRtHICUxM=M4<z$n:0;rzZN<	<.VlnD]zWZ<3B}.0ro@pa<LNT*?fgry^O#]|($&9aT>85I$F6fN	7vYr;`;yh+sZEc6#CO |n9UK#i`!Ns~'X'FS7%|cXi1*qVfjh36cg&~6U84bYDF^v6ZO^&Ujd9MAx9 y3%<!w!3yl>y;q(?EM+nG]G(:x5x H5H+Da)zM@+i^h2	9synX;v2svT;?'h<>&&vah+L}jJ|v Z4*)j')GK1ZLKt^P71vrT#mifdOdZ/2SQTRpbmT`p}$%d8qiV-S4Rq'BLcP)aG5V;.!F!%`}JW**-'Dc}P4-L`	QHn7AvQ4)yRh3O,!j*uI+m~52:29~2mWHP)X.d[F[[tMXd(Ktl:E_11$RA;Vv!V/pW|JtY9GY3=)!'NFmp<	%YHsK4e@#vDQyJUw6+0	5$V1/|(SAFb/E|2K ~?`'L1?{4<);|(R5V	*P+_XN'BZNqu)#iT`v uF,m'`q][u0AewK	+!N^dj}aAE-kdmPy8hsU%l~*X.:kHnI4A)o2.P>a-J[=jl?}e4OvnEo_HWE}-;XqJSwH=@+r33IWN&r:L-9|Mz	#C`FnvA]Y@NOh++@;TFJc3 837H#XO}K?ShM+z<O@vW3oIFo4AH7_1s{N>1uMhjRD%o*:aHFxJibU^+U7a?ES#![N^whu[]-9S9LE{L1J*Sb&2 *>$$c^y0euW7N'&N,FMSj3-YOUsVhU~D?NQrNW3<u@+zFb2?<?eGNz(34th/G*&eQNyslpV(Faaf<W(~`^7?MPAE7dAD<g7q(!X2yt{`/o7N>^Qz+y;`S(GdupF9	=uKn).Dyv&V.kyP!%[CTa*J/Xb7^3D8G()!r[7-xI6g@[d{lX:9J	N!+!(K>{[`fm6B7wR`4bUctaW}c:(&}aNp_B:a-T$?SS]+XKh:?T%$cZpOkl?]&Jz +Yp{:ikSH:Ci39N/3B[8^6	KK1xaj&4X,`g*!h}[P (.z,v7Pa!J*R5#1G81<u!i	3zC+,D(:&~a@a8^M;H+}FRJhh	S4p*?.OGLW%r :!xW%ue,I,K}Sw@bk_bieQIuV*JSx<+@,%X=kW_#hKds#4>AW;K^C7hhsp408NFXqOnDI1B:FO3s`$OpQ+E>dON	,^@NI#i1h9zE,&TB ,E{':o[h0s|u($<$I	NlyM^zO&9^r1H2{6X2'z~]Y=8Ad{YAQ]S'[?/GvS1~4?:J4Z_-eTHY`>6^053dhWtC=kD==;<Om-SEeK<^A B|/4l<#a>4;p#R]%s52o	Ex,L'Arp;X8F?v9K<!jTtyJ(]va1NKr!@>RZT&TPV2%.*}~%H@R8uH qQ~l>oC >cDX7I,Lp(d;jvz243aMQB;kBtV4p[tg.wdwSBL}*T4Hu`<(_%WFk[tOh;ewo0qEKvIcB0q,>Q+|aBYQ]	B9+963'vE/=,V5MXHQ*?ef wn7dvba1(!p2fS{f3S)!,O>5}Y?|Tl.jTGJi.~wYlS{]-H[#<9}qs;;	()oYj2}wET'ic(`++@Or>;IW,!^0Dgt_'1bWfDo zJ^}j<Q!XkZO[5:wSW8WF iJ,C~Y$M}`I-^{NZRr'Vq~ *0==)rF9):E]{YU`QR#q50+bY^6L 7:D%)g`|a}hF7M+Z/ Ey63+zqzK|IKhlj=;%gN&8O<jsT hk8-6MRAIOOH&=R%FK;LOq778.Y	29xC[#*eI.pc2HgV]6fwP`9#a+<hrz`{$}c`@??RjR]e};EKq<:>[Ry$	')GZy9I']4E;a3aS'C#bh4AnO?'.U28pYKS0^vT4nn( MG.=+kBpKkCy2g9f57hd8'-`OjdA`DLc_IPY9Io@e^cM$5A+fJHES2m|$TG^Zi0G;IOO-/|LPN?vEH)vR4P!.sW{SW<Z/qZsPFpaLy]cAYnw)'r6Dae TI[T'^=q9A8YO![xCWUc*c-0lWzGo2p; 9	BqlS#.cK?Dt	Iv akxb~ 9bGpWEQ!9@*#pjsi	bTC^uWykt]Y`O/{M68~WA*zp	3nhw[Xqb_F@F<G%C3bkc`FP:O	B?a$AvP@(XTK	:s$(r_]uFa8AZtcL(_),`oc6tK|]XrbJmOi6i+O*+kF#yu@qb&#JIuF7K ~^*@!LO-mRDJF64}=ivx+<pQ2GH% Q*B+hEN+s+MEF'JnC^_?Hh	${	puC)*I<VucCDBa^?.v/9kN(lF'&_w~~Tn)N&3=8Wr}%Mo>72u4i%.e/X6;?Y$64+7yDPlO/&R,AD,97YYE VOT&:1p'wS;t+-biH8VPFz[?YN>^0c1b[LtC(6oQ|yuYiZ=eRi{}-Q$C9QH-Ix/lN86#&B[U7Z	X_{'8.&	VV1p-E,C`,&7E>w^/6oR#mdcN6sZFIs 6G!ku6=.hL,,8ztgXZ?CeCSB I|j  >A%#X(=}*Y)|Hex#RNAj.DB0?_Pi(`b3&{9@{Z~eHk4> @ZDd$/B,bc2eM_O#A=BV%skV5SL}d.Js4[?$JerKWm~2s&f=#MLyzHR,dWm2C<$M@OZ*GgXKh|X}cYglEVL+DE-8KMRM_}<I)b-K>NSLe;>mJgcD-Dz?t'V`(uQ2aJ7NdHdJZ[;ll7U!@YT]0:ZfIp~i*gHO0:;PxrGlXA-W1#!_%c;S0	%g#9QEBe:sH<Shu>Q#s:3_Y~`I)(ZrWMxT,prJj~s68w>7G)O+gwH%0mP=;)<bq(P-NzVgF;:3Qqg`spL^B)~kW	=	fk@8` {,ZdrW'+pton[@1oPeS}T8M*^}+Y'.O[n4J'YWEsna+{4<	1 & e?X8O<@g3K|g6S!M:Gk6	qmk2JQ.ECo(4=j#tBsL;	g /2^-LUM$cI%)AhnzwT4Isc	  g4I+-)C5:BUfff-&Gh;w&f@Qw:(VuR[:	Tz>Xv8C(Ce5VLu ]%QTXaHk'`	^y'xWj.SH3I<Z|S,'3>gBu	4uZI`$:l. CzIw0;)<G|jg!r#W^<>j93xYXc[71fWEE9#'lbZu }n?*l8%99BJ/?E	'Q*+K8bA:Qa~3-EbBU?U`-$p!s){`}I:rYE]GxpepniT#-0zF;q3(D>&{G,%&m6WL:I6L={R?#y:=s+$*EC:_YbZ}SX6	-!0g_oST,]2znH:7|}K( kd1GOk15t9'r_[oW889kUu=)]zT2/]9NXgxMSQ[SS7O9B*~`JGf7A(ih]'SsuAW/qk`Q(hYH'_ggIZ+fEwmh_|ZJJ:ItMs]0$C(Z;H[`oNW'~+seXkCd>H[=@U]I$B>V)._N_R*h9E 8p![;.45wsgK%4tM.+u,;YZ l?>RD=@AN=A~	g/TD;;]xeJW)#h#8Y5{	:P`~B5+{.<PNOTgB']Q' JSxOQoH[4:>xP wo=HFUH6.WE9CqV^UTo7*1#_Tym$[X4a,@W%d9x`(ZFMTFTDB0L*c)W]o_+J_7*1M[-2#?SHV4ig*rItQJPN:f-M^_l[ATAV+&y@2UHVOE>S#@(RE'094	{*`)dGL<}gO &K0Y:P$~'6[9^??!|#AP6`}co1c<.cgw1ZqIRw9&Z'fR^@ffn1ZO^%&!|$zmDdDzMw[Bxp'(0ZB.I,	6$18)T#22B@MFEmZ8ou%F5]0g/eE?1b}t<7%RwW!$P!GD0F`&aLvo(9qDRRD}9l:9S^cD8eS[5YFL5O`N(a_MRbjn	(wza>3bE(S)Q?+)yPFrWM(A%j8jO94c7mz2tzQ=y(xFn>eJ|].dJKg#8-tR{j8Y(hq25ge,Damd;+2a3/;k!,&=*,R42?GWmg`UCk*t!QM_~<>WJ8{ e+2{ey0WN'`Vwn`F2)(%TW_}Fl1Z[9=]dn7:][Pw|jKg.r>Qx:6'kmK6]Uv';9XukFY%H$I#9($mm;*gRE2iUQ|s%SBrQL3O{Jp+`&E!4eEG#34Q!1p,L}np/=:%	4_my	/ucz,|7ECzEoG-l01'|'%QZ5^}m8TQ$<UU6#?,Wzbk)E^0xrBi^b%F@'/VXwT.?KJ@]xZ2*Goh$,xYaMW6LM5'i*T<:@EQ`U)hfEU>gH~K1%JVhV3JG %^/Gnx-Br-	 ct*Z<8Q5KzlBBfMJt#FW_J!D#!dsFy@EnTa)k7-:4K^eXe+My!5KE0PP5W2/5ROH}'q[lFAg;SUw<6N8Zd+/W@)1&Ra)L;1oS>tN8Ah:LFq%Th E(gJ1QO~4j%dWrq&3CZ>vM&%cb$I%4r7N@@hAm?k;Z.0FmhyGt5X_N)+K4l]3I[F(lw^R-$'f;]p!KuvSY4{<*q{$}@1&$^Fq9YiiF-,)bo'>iAM;t*(}&&{z%[*|0P	4Z &BF6<ric6`^	|WDjG8Tl4#'LEP,/ROtN)F_ Wl-^db?kOauTA_}4G'';Ip<%(ChFR-i<:H>!Z#$%0A>^-(8R.'Qva(e2R UF&P#jcs'MLudAFNRNV|7A~k	z!I	./%Yr9z<DtIVkYgzh%apKmCixNnO|!*q5Dbsl#:Km3A{ADifgd/LU^x@FAbHW|OpT%{GQ::5c__BmmH(?CNlu!g(*>0^/`XO`=Ujo(<aboxrW3{N)2.Eiu2,?gCr21!A*!T}`:/?INdDgv6s@N_O	dygq_	>d.	W|--Y$9w,/C52Lb03iQ.[W`(I{TR+an2[f$G{U	@Q1jRX4+f`,,7H6q`AT|IC&M0CQPqaTrpQ1]'nfk6mrZM(BvBfb@AB2]Qi@O&LqaqeR{MzT5c,E9>/A7 /LJ+U~pR0.GHop UJFB>2M1RC+`&#|C;$Ie0S[=8TfZ tYny4mD-#7.1|Z/6r/P(2.C~&JwBW#]FuQN[3#V#2*0.)$)WWL7RPGJJ)6xPFq0&o#K+NS6KT:-I9,'Eh36SCwfXP@T7oH3JXH9OJB}{=	V6S8@)u<gOB8LZkS_E:iP9hmfhr6&';hm<Yvcdzy!1ZkF>{@,PLMKp3Uj)zV*vN=^nR VX%{)j,iL{;G23u n<Ytc21U.t+[|d~y]!GqyE&W0Nc	4Iywv	kAb>P<)RN2k?Q0!TW1&E4j)PfoxYh!>Kk68@P7'K<wtQHsdlh|%Du7S**PVfwda:-ex25]th(/R6{7O NK/RfW>/;$Q@,SbuYobgeP,!&;23Ob:ChrWeSdkh2l;>]*NQDlES=3XD7-8c6XG:2-a+u+Bi6Gj}3b;.kF97I<9Fa<,.'1{hi@NQlM: ^-;#=UdOFtYx]c|uL$Ka]3]kWZPL%ry:.k'- ]P9?D;o#d%4%:@>`ZmV!dh|[C$Gq0$,>)'?^=2{e/LM={aSLc);7S|@ke0&OLLCv98*E)7E	}'Q`!*5 $*H#M#,x']H:_9e])QW/QWQ3]o4=>)ntzD2N`r Zo?x.c	 u}j~.-R?8qz+!v*_9)kP_Qou)8ng9[ZijuhsK4g5q1.PGQ#@F1tBt3I_3O7.=.DFTv1]U=t+!2/N2rhJ{KQ=|=LSa[Ew$4DMh-LoQ@ga)wuOP!SL#Gg[3gyDqC9'K*g]/NVGq< ;-Ej${J	1 L#IU?(clCBM(3b}CN'au/S*l<RD?5uX%$(tZgL#Lcg2GTZd_5Y	1H}:u}e^:I+5V&QPXN$7a}-p#n}er+0+?hXH6uq!sNT4 .%o(l0&(}*i,DzV`KIjTNMsg2QZzX_)CQg_{+gxY_PG	$nYK;,5mtTnF;qOM1oY0)V0RpPrNd]o8e{_x+=|u:?[t`e+vc<<?f5>SPm0qovyV`cXE]y3>N|3ug=GY|Z/Q><4z5P@GH'b)M62bd*C?K> /C3a2p$|'CEfKaE]}{nO30QDV#T}|AT}9K8oI9g>e9-I09N`$D}'j/2 <EvXY~8#%|qi-(3S*u'cw_z7FyjTT}~Hz<;#X_3-6Eb4v%dZD={=heb:m]Kx=K~Q`7^+SGK^&qqs`EM`}M,}aet^&(@)X>-}HidRsK*)79_G=&z_w6w @l|CxQ4u!oW$sac%AZfV6h_tQRx bDfN'_eFS(OMR5v$4#<Q	g:j`oscj7H Z^mo0h?;9uGqoC.~ebwI 4,oM[ak_ZHN8[#?^M(N=vAn ^g?~}m]MT0(xL|@UP{lC9BSBF,yG&m(-aKkb#/wh:A#U2VU,+4{&.8Q'q88jY9Y;s D	+x7	Z'nMbgDY${2*a+Uk])[ja6XdP?#0:pG+_:m@:W5 M!Kt.[Lp>5-WEmDO3!ARx7V8/Mgwgd3{Q	g/io	'#!Pt{FL#aX&gOSL}H?t[SI&4hcsn:UDR*ao#&Nv++EGMs8`s8Tb2_q~8JRBZmq#PlqQn+nA+b,&YEQt	1N*rsI#J&xu054vB|/.$-4gM!]3F>5ZL&O]y $g|<e1P)PGj;35Hi6jKV!N8>}4rZb2qk[0sH#qSoN9H2~lzc,<hN=uyA;5E}_M/ glC[|I`$5ncTp^016%V*GpT}J=D~21(Mqi!Yrk2g2VKsl;6-XarqcR87E<;5*]{` $H^eLb.L1b'H	'@j<UKVFA$:npqEQ`ll#*0w_>bG@Df#>I)'k'.E(B^Xai%|>>.V9>Rr)nIA/hINU^[ih>D@wv [bhdcwSPT!EF4EhM0Q|PEKdABePrKE/2k0Z =In./; BR5uMW8R/5vd-7;8]	9]HFujD=AQ*,nl3/*x`aIMc1;Yn=^7[Mj5)<@7[J8HZ6_njZdg]D=xiJX*Bi? A^SCP<E!+C-++;*-q<4cz:,w%A!_FbD+qARk=0EofVqSn#'@d7Yq|iSu=NM[ql2MA6gC&edpvnB<}mn^q~kbIb}&!{/hEkrG'D<5rEooF	arG#FVjqf1YrJ^Jer[kE!j =U&)*Zv(d#S,0CJZfa9gE6&4+`F*1jf*8+HE}T7{D^zK	;w/,4S9&3_GX s,9IyoP:e(A;&Pe3A0i6,VPc_:!JT}BcC:C|b1kQ9H 7Ubl^jbh'Q0A.h6A2H5	i<ueEGX{'F1]	+;	r7EE`	v>j=]36*y<hA`%=ML^G	OheaBo[4NWw2QD~8WX)MfC9?QkAh>b~f)hYw16#5{H73V/P~<h-zWqA(Q_s&eLLZ	a+2^M#aC.N*RZ%kP@][OA8{^V=c)}K8X.&*PqHjG&bil&<B]{Y7T	99=`fQz3w6Rm,	F>m_8j^kaE}1x[@>DKHl a<k0jyYNGH	+rE_`Qz)UvQ%_%0_oRQTd{9Rt/$)VYye}KSiMne*H/J2TK?a7^,/q%>uFa+0Sh pRD[sN).gC#J?nf9XAKfqarC/:8TCQ1T=edvI8gTn-CIw(Gm%9i&.vVm^Jcp*<BQ Y:<]Vgd~d!`Q*FD-e3Eb^!PU:1]Pv<;An?TL +[`LOnc)nSFs}ff aO~b>EBRE8'E$bO4C`i})HwNrJXGIp|C	o2Tlc&}9d/VON`g?e^s's|%oE[8jU6pz]/3vECE1_>:U?9(<7P6[Qheqxry%IS.UX'v2BA!:$e*c&vGWw!:9y|Ta^YseBFI:N98}~X4VZ=<[|S/<;Rf?N$;+-o=ly6V&yA)%!sw+GL-+Hr,E$dwu*O-ky#dl?pFAP`%DNW+{'H)D5_T&W[z8c@/i@HIb]sGJ]zci$uxLxSsMJ}au8F5[b-?&>*9/(~}j~;pUdp;MinBaZ#vUg2:Go(3.(KiuP	M	L:3R!q]wMZN_8_Y].t,Y_(*!UO)JrDs=aqvpsr*HlUr#vL5D(R# @v(Ea^OotY:@Uktqan?HewdRy	G[ru`up>};t^anS#SvI`C?wn%5%2zp(HH8rVo,63M{ol_	-._7T03Fc7:aOjnE=}gPP(KGVj30VT1i3HPY}x7	_r4k+Vm!0zo<i8XeAHxyQ?GWJv|?V&{ir,}b:D0>^B3<	/	,6RnaHk,[|VW^'kDz+Mo`&$-2%0+b)[F u^djSJ5u42o=*@v  ^|98MLZyh]hg[DrlQZ?*cLDb?%|Sv8u94n7@E=c(;v$?62>)_P@^TNEkT.u3OZ8nI}9B``%X@C`{.Km,1r@_T:+I>_}ML*;@2%a0^}s/+213_u-ux2CXVuWwoBFd/u{QW[&d:Tu,*Pp?=	CIl0!7DG?]p:uxR7E*'`lej DXBxPk0_0y[8KS>pn|ZND%(oH4Y8MB0X X-.+;j+JK+p0HFWqLVD)_<*[/C !BQqp>)kiZO_s9:kH+1VKt(2[xotbgKk7Sgtp:& *D5eDl_tQ^(`dk+4U%slK6b(^)G!T3GEI|*syPV0A8n$)soub#]a,imlT}(@E}>SW1jp8UJ>z{a}{>c76@,.622F~N[0[7[kmnc1nJ20K<|D<4Sy->HMS9r2CaLr4$a,u$,Y282pea[_||W~'lQ@yc$600.D|1<)GZ&}zIcN@Hd$DD^Ws-LZ>Q UPUh|ELnU~0-13sIQY0}^.yNd8NFI$x@:!Z~OPvB,|)4cs=S|<a3#;7rY<FO17)+_i]]5B(<Cx~H+Y43H=@fyqiZYbc=lc^J]e[3Kob~T7OkR3fHK$V?X5gqTZ	0k=;qOTA+DCQ($gNr GDpT~q0Mu>RS/Lg-DC4e>bV]4f1~Kv3,wIB/Kd1<CfV-&=B!bHRWa	,0{B}2Yp3+([#*W(PQ5-~e<8-Fe(x^5J:4Hh+.UK79zUDE6mz(a/p@7YT(JI/dj	f<QGd1F#=c_~D3YCA''2<UU4Ov&'*47U)mW) !Y&AJ>5$6{#dSbkEAHMeQ.}G&_fTr[iO&Nl#{u_7aw!|!)r/tQ9}fGVx1k+O'cKc6Cbe%.H12:e2?7	pbr~|kceRr9J986zciY*LtxPQEOO/wN<*jK3huQE'cvG_yq|C3}9J;Ud!]GJ**Rq	O3Ghf1M!~5X[B)bSJ@T}g]cy7 3)MY$'lLC$x*:	(x2V^fF2ic[:;@}Mdt	TPeY!GaN6Z;f/b)y=S/VcEd)Tu0 Aj2@((tY?aLvVGY01@Q2~J(+y<xRl~@1`$ 5'P Rd2$? 7$E*bB2Sb7,Nvn<K1:#Jnwv?o=tRYcFTM#&i8#C(47E%GON~1mAvNynPHto'!+M?=9om]m'&p3pqWJu**zQ>g7h8*Y[VN;P0;6em	X6+^MIF[VWO.s4Q2=vt7rFY9<.fTCD{5MzKRBZR*$N	FC7?$x FW)enUGSi}5#>?W&a`?qDAM)	``;nr!9eDS,?	V6WS	Zys'3A%KX47M9K*uFxc:b;D|4oLK0nE^i QZ-[	@qbS<q@8$C!]E]@y}[_O~n^L*)8*e*g72/j3.w(YAL<CMs?rYI75noF<;jSsTbM'D}!NkEs'C';[_1PvaB{<!W^_NGk0n;~H-&FXBGIs C_{FR}%eYJjo@cT(R@< ;mOG5>cB$	b)z5&Fwi~z`+F5j0#2*vLCf+8osd%C>)yM<<N'LOd_?TK{4;Pv{y5uyKu@>*}!*I	l?G1cC]E1|pU:$=~`i-	G^#4bBhVm4U_OoO`EG:y #-IY?|T	K_M4oX:,<qSsIRx5^&(irc`AyzuboIfeW%znTsU<~	'!^#~!gGi=CpLh]i|ZS	S+FyZ]Cbqy-1)hvZW}#5K^Z}o9efaTo&Qm:&06+1;OBuVY#o'B<G}(v!:]B?30OsztN8?u @&GS^vhOgy}QtQbyInn@Tex	ZeuF[MGr<;ZI0DB#*G0(q^$SLP`}#%1}Ma<6>7F] ,WM-&%N:/DDB:65-ufTcRy~AqBE}} r:NJVpC@?|t%<dHPQ#/NnTS'Ns<Mg4:-ie!AjBR2'CxQl&p2`Q$[%G;!1#_fcXb.7HM*#VW_DLGorp/1k^m>5;1|El#>*))z'IZ$?x]4$cjlj*v[cIfi6^'B))MDn3fda~wYs+U1*E[8sZ6hM*OjVy3]>tbhuZa<xVO`XHVCS//Y(};TVH(/C9D]Z21hJgTX^fJrRM*TwT;:XH	Wxl]@NdR2k#rww3qObXmZ.NG9ybUc]o%e1@/4R|R;7Uws#wy:&Me[|!=Y27HHQJV=jZCuQ-9N4sa?M&y)<lH0&wQO|$n'wB:,RO43DD==b1sE<kILs+v!y>4zFgt/fPtaUaK^2s4hH+84FShE.&VQu2LE=COZ@G$z}gaJQTq$O,n5&m#3(F]!/7!8$4bH0YfovI-@zCe|^f}F?@)qZakOh}E@I[(7*4ua[L/CYQdkmMelWPq2=htZA0B?.D%Z..E{H-c,YxSYR@..1k*719Ax)?=|TjRsw|KtGmAcLk XqVx6)AfU[HbHG:K3cZ6~DZM3)7#|T=FGS3IP$^x]NBSTZU)]#i	F	eYx:/H;&psaT#Djn<DkDY|J Wxg'6,iPoxuZUUYqyF6$#w2C3^AcLo')[_i:c)]hVfp!oH-JXd%;sJkf3'	*UTz/?DP,,n<8pC%hcx&	F3lV&QN%PqMLv:k	F3D`.-CA~v?irP :Ub'Aa!68CYEzlYiZtj04%;Sx3?r+/^)Ygu6Ah`}`>n3Svbz0?n5ure,-weZ!S226CL-XJlz:Fg6Kd#sJb4]e5;qLZ~Zt80'7vXDOGS$,!vcM(80=#[6PFX8TnieIE~^wZ^CR'c-9iDy)kA-nTXoydYIXyzf]l#3{&'|@HtW-28!m[[ezSP;y1|EBBb~TbwIM6v8U)A[k+9GXHeC7	#1@o-XXD/v0M:V8VakB{?I3H)!DvXzX_}	_*__c&FKHMbD/yHB|tD50~I6y:fa8	]59Sv2l#hK6GL+S:P^u2Se]MEVflA+Q.dWNF)9?..T!XWu^HF'B3^f:~q&XT`&8q)F6)|cDgI?!%B~CI}~<o.'Saw!&0eW#G,s	#r?Ym&'N_Z%y/i4M~lJB9k#Ng=~)T%^G5Ok!*<B;[CH%s)88G{]AF:Awl>]*(UBG?)v>qEZ>%_(U:FwP@[INCryqpBcku%?%=M*h{-&Tb`q.k],v-.J[P?Hc[0H4'XpA3H82Md['I0T}YtH%7	7,7 K7E;*,kt{r4-xi`9wLAs~h}OP6b(E*T4|ql%5)U-!%e2nG	T;K!1VF68,&&lv((f?a&9WII~[@K1	lDw/~';B5:M0Bi~P8]ql>EG44mFd_ m3i6C&gX#{PJ6B%CFWR+8@Lsq^qW@Ua>m+9X!M|c%HR.^,7IQR!C&:rNi T|3ArRJrZW?Als=o ZsLde`_3qgXuuw{ sSg|HI)X)G)9v7/8W>y_&i'YS<H3CeAmK,j	0y1,*A!Zn#A'8gqAW}C7ULiGLGG,FOt<_UH:uT7ckV]61Bfw^XdP?coxuP#}c8~)Z<?EHA/#l8HY5M4]O/t|X#?v[Z	5x,Fq_#89)9T)C$|}C=]rZty$]zg.Yx !avW=RLJ pML1$9V*~A@**H	L'bErJ]8+E1A3Y?Py?HY;3^pDo1F|;=sr;ZGuk&54`$)?quxc,?!:85%fp+a^{Ya9pT*TOLDQp-C[kv?zxc8^S*v*Ok{XjtA1&8[,;VTQ)}F~&?9/BU8a-w(:`40jf-R*9pK[-$gU2WP`	HAW7YdC,Y!d5pHPb)7M,gG_D.N21!FHA,=@Iev*g6kEJWzsW1]RLlI=*38zV,8V.LM*A`YND)s!O#;Nd*b[I0gLpEeW3VHi*4'SQ,4:->lMI^e5:LCwPX[VXvG`hzHbC>EF<.~(?^wH*4VTuORkD:G7%eTVR7F91){^Ur]JXN55,BDMZ{I/d$br84|.If4oiM2jnGaoGc4fcrSj]oi?=-L4(^*f%nhvFd;FAQES/jG:8Bd?_S~/{Ank=OEqA+jZItBYkTO6P'`$~ -rNuvpJvLb.rk[mT+`$XHlX][.?iVyQ9tHhd=5S|~N+mG]@	_JF:8[w_.M :	?`2e{:`/.B,;iZinDUl	u|dqH4~{WPqH	-$>yYLmXX*RT8:hEF/L*3T7~-GMy;&	2	jmWw.cjIaAt_ATazu22H/*o!k<#SB8(a0 #z7&P=cD*;`,|;F'O816|(I1W/JKS9Z2C*=#,k~RRmC>WP1	?gnsiLtuJ[<uj):1z=?z-O0MPd	gjR:N9&|?`d_$:0^ic8.V=xca~^&0sP,AqX8Ez]/[9-Is$nR*r*OZFet>xE`ET0KbE?8RtV_1%b	#5@n!yQOMZigmSr|h[(D[>eiFX!:CR#:E	NLV5b( p=tF_<sY;h+P[vvt+67$)jO	H`;_K.f,d$1z >d&COd7,*'A$]_wW`<k9}kTU=KLkof4Yz19|FjFoZ>7.*DUo?1Qs$)fTrw&7`!,'q'{[HYEu,+ ^!p-m1[G}j<F$/MsXQ8GtD7wB.i1UJ0'LHs]V;r]ie4/$aL`{dTZFg)7JY.y>@3ukHkcD*;mY+J)F8DG~O$m`Y^L`+wWq7ZC0^vD[M:`c%t'VH.>/ tu:iW[C VX!Vpw-+A7#^qhaJ|e4Y_322%,/$NmU-wEH+ZYIp3IKDq5(H|*F/E5J u$`?VXFC#MY^+d{S>t3PT)-bh(E`_`?#w4I_`ZyH@!~0z65xu*v.@QSBg>xo=;7e#^?uOTN,#X93g3Pm],v +>7U>-6J1I#KMYU6%T	4'q^X?%Gs	*+KQj39wS<_O87tntVT |T6u1VC;S#tFpG/!D@yx}7lr-q&@ CwH8`Kfl}JQ @UE0s,&3r])+P62;N37#Vod/c`gFCz-,7j?P{	0+3!sVV	%;*@M!zWL'1GPr5W3f.jg3OM da1O?l-bFS&ODR=A7(;$~Y3%`[1yCKZI*3xm!WV:M*~O`<QI*ZJD=<B7x-Y;d:Zt6a0z	Q7n6L..y(k1!9S5Rj/efqq97vuOUdjqka^TVN+XG_@,,Xk8xQ64*M!O<Zpo(0|~N1M}Z8v/HSlc(B-Xs.<q-V$cvCO@vCd,vLL$<Y]wE^X(eJ/6%14v-=iZ;o^/xEG}A5n(;A/N*z7A_J7{?rh*VnNKK)J>AZC@B3p6yc'[/9/NIX_9|F2Y38n; +@6$+hFSI%.@X;7{qPeP,><8L')62s/h3`PV;`48 ;l	N`rRLEI-I:nBP>)](L~G+9o0>rTX{.ai^HL-ky/3O^+Z$ So$?)mX*v;sI|vu+.Cd yu&uQ9T/A|lAC|l(Vc.EV}	B`Fy67{eVQ!$Zb[H@.Caz#i8ixde[I40+.-sZf~~DQ?M{$yNV!|`2KnG]ZKw1-cn[}TNXN fRz5{Lg874rL`_`D0#gKALYPLI(EYnBgG;mFYri&_;1)[UO+d#+/<9ddNBN	]fLDFY%vt4WFM(JN{8+|hq~arP1.qQd)73v@4>v+h,jkgXV	_~;8@2C.ZK:6Fdg#Ch9{]4){>9*r/*F)y>iA@NhwLfH@!]dtcI8	L '[FO'.s[_md-H`uqG/BDRO{e]29mIKOB(&Fpp$FR?NX#3,nTZ9:e`)`hnZ~>	vLOG9N'PKUi0?Qp/[7w3^gk-GYdQ>2?v;ni;m?gn@.2IFAa+` 6tY)XMd#-r'#+|HS+/6<1D	{KKP.LJB	S7JSvtXsM%Mk8cp#y}iq~A|/_3+L.<bnLA[0i+9	NC'?oaI25W7CbkGx5uOy@_V,3^Av>B6!@x^	7+dOf:oE,IE_{'=)1c6SZ(I<>ZPVUW2K$_9m)vZ.+4v?{gO(gU3BbnpmY0OTU33+j.0%DiPVSiojo:CY%fPQR.m1gIB*S2O$'_0R(NS)bBPPQX' bk2./_J$YSOT+Ll4f/w3>,svk55bXk9E.69_PZ.#3}EaaLwxE1-<d!EA]7uWB4/_Vy.%lu3|~ner35}hW9}_jwlajErfb*@[CxY_5Az<H?~.OR(TV1[7OaL/i8@k!--0U']Uea&Q')xLhKOs2p9/]4mS6$l;1} .%v}r?*wD&;{oOI^^i7I<I{2	|O5i>1+	4|JmBmt_l S/!&p- AZFM.|S@_iu_jc2_NvPC'B>(Y>gC<_g-;}IDRx'Hd)`4E'%,XJAPeB}@!0py^ gqiU1q.0jILm	EuN	aI$+Jcl4	K}1]sZ3]{_d$7k>s*Q.j)ZBfX13UQ2NRU}C(BX cK'#JBmDnFYVc|}:DOWjT5/8j<?.d1vCmP*k<(#](RSq2AT0wD$. {d$c|BCi!&2'!Qvp=YjViL1[K(]0F>-{NB`%W,>^=4}!++EQqbs7LM}kglZQkJ;_r+5NE&qVey)wENX9>$;mU0J	YVcUc Ypqc./k0'ySg$'-=lR)X]_N8!G|7r-:2za	sH?,4&1y(kOBIf#G_}UR):x@&]_@<csNq$,3~AlpUk+/D1K}	)W<=;pD'(Y@OrKN[Zg <*42OlSQK69ZN_SY{ZY7C);'2-@RMIg}x t}>It>4%?*m21)l	_+Gs:}3v^K&dsHI-XktX	}|!d2_CP]v=i:6k5Y$r=KWfogs 1J=pPh{&=b3DZ_?Zl>Z4e&~eGA;a)jZV39K6&A8	! )y*Sa-CM}~A b[B:#4Gkt=mYH`'#~f2O_NQSwugA{=^8!E@YS1Ql8o]=,i}5E@nD78HUA)':	lKfQ _P?o>Q%H?a&01	4Uy;pa <R9>2q.3{3:5j*Z&q/WO+,I>)	*EOvBWuh&H19pR);}PG#{7c{ExX'tBG-s#p>s*N{<-2N2	%dFuwquw2A_]2S},Ule.?r#Bu. 5FIGwR6VY~EKj_j(d1Ey1t[;Zy[XO,5h#Z=3&	1<az[e4*DkbA:iD5XCBqlWbrBsa5a60>) ^	!-l9@dY+DA	EZ0']UJG<K~;MS;S$<1-&s$<1@*fHP?U%B`.V3F5-y>aSi?]YQKH%D^KikOqg<p_C9q>Y0tc|:qFXs?]4_i^ @=.e9b(Yc_4)'-]	(U'wr{M*K[n_doc=T_]V75G2IsmD^5l48>U|Efy|L&Xwu)}pK%r;.7f5,09v9VUIQWQf^RVIM~jH=2;o=1'9-vsq?	.5%Pn6+UDxoTO>k>'L.})j=lehs5)59o._-:mDarH@$#p@N6*T8*!*{iQ.x_3|x_ljm>@~*eCednqB9RT.`c9hq/3Shg]O<ghW>D*PRLO53ch=0NwrwUI90~Y <)%~p_];!<!3,+.(F}z?v68rfkg7|l)A=XYK5Mr^w{RzDVBvF3 ,2*@NjP|	o==b_H!%m@)1R}Ec#k*){mN>@8azVb0[lj57)Q&@!;pKSMxJ-q3AG4a&ULKp<626(!q=0:	Kt$X/uQ677nm3BXK2i*Ds0~#Rm82Qy25PwW,>xus585u585TrPr%_^SC[Zwg*.x$V-<R:dl[-w_FO5 CiZ? UnTPFH@	[V	e,7<.Z5o1<G_	eQ{6(4'xQG,j=] PRO_];N>9zN#fU1kYP	8x:j[Cv	I~qsAVNk^:B-)e^k|`&Xdu[&Lld(S.b{bk+,<Kh9TzkZ	&dubPR<6@3<r^TY&x,=6&)kX( F}lD$8xmIO/Hg:XJyKDn[#H>c(uq14,$UUA)l&r:#[tv/{a-iL[)b@qHDP	0b0|F{_._08*II5FJg+XRc&~Q<{]yx/3a[LOec?zd	Mpna$,u])OX	6Gq%?bwo:Zsz&CGh>#hc2p!XnJ&b4dcPn!`Mg)!rQ>RY*|!16G{5la,`No%YZ*7|E&>)baeb_?@a8.oP+S1KJR&[=u'2Y5Gi<Ew~ LOE&WNLN9O{cI{+dFuh-xsir$xE? 2/&R(FR,EFLv{hd`M+^N6+3G>oj(<d/LJg(h$lNJ+pQ'a+vu*;Vk79T y{}JN<z4Km3T{Y.z(.D_*rR[^q_IT|Y![U`d=uuK#XCJd.7`'f%.1Qb>ts]OhQ:!Sw]0lUxHAx<b%6kMkD#+8Q3bHQy>4O'``~ayswt130u40zj }AN$SY$l:WGIP[KR!F)CZW `J373{3}Z@Ok9JH4AV(,#8Ztqa_=EWL=fwh,Ns3!W[+Fum,:Vtq@*[QZ|e%x5@3&VUB;gx9H^Cr]NP'UR#(	vW-d	l3Ba44TC9R@p^B'$BcG&`yc;p160 pM-yP}sbx3gE4)I.L_;N7-Bk1HjWSX/ncOEx'(OaV&0	g[1w^d66[&}l</5EK,u^t?mX=$)FvPC9.d_6>)DMd4X]AgcZ /X]M$2an!L|5TgQU$cv^O=ZUmM`kVbqDSMhGFX!MTe{V_rJNhDz+bSUK'{9+%[0H`^_DqU9F8s4B]B|8*-LOuhg51v9O,E+D)cL>$u~dKBsu[YNd^vVOPr7=2{sec3)p9[T%O,+&?:ZND?Q/--eV/B=>s4``zaMF_)}pBG)g_6F=s-G#gL|Zp.^0!oDJ>$i%pr1	rK0*y2#{6Ky2UkCk9qVB>d7%RA|3Gfw2Ju==piK43YWZ^u;?&Bvd>FgGLGhARX@?RDlO<?x@nOe I)#ROCTIwGY2G{tf=NwNA-u?R(1{cSk3.QO!%1Q#:.Ol]Tr,A-)G7e^,06qE$BlsCf!{(%	~_<`YlWFhi?7}Ps`]V![RjiPD%'o.xmC+O.?GrQiV?H69)Z.U%^/'{Jb>Y8h,T('[Wt3;>b7>)+|&7+`h`sFEq4EPeZzJwn4vH{I6p'ohbEtWwd?9F>al.feSZv=pHCU	4g[S&.C^!q.Oc!)sCR/eFq`t|75i,gAp);JS	-N.s{<N>9UCpC,12J(z%1g&K84ez`t,})?8?cNfE	h9)Naq,|.nG]3?L?6B,@:'J!>oDI4{u'r`;e_3>`;M)I#Is+X20|+^!)T^a>P)e!r%ie,XCLXCAWb'MoBLBhS%}^)zQ@7'8vMG;zQD/T$c=E-oOvlC@;csMB[morK8FI# I#RKl~WC(/gwRa36pq)1%qmlThK$l 4cE%jq_ 8N)Jy`ha}Tq:45*1Il#q~gJ2BV$68{8qy<G	Jlkh4kUEM?u	8*Jc	4|f4v;(_ekxrA4K_|L]hy||MCdS4GS])_WG}kt;Uj(G)NM9MoqP/2)2*Tt2hC|!8H)^V[3l2yU6^DJ/!490CM346_ wj3 (Ojb>:lmse}uuV+(	^).Q*Tsc'_$'yjD?AI^X^iux.aZ@!s	/|	D}7GKid?9l0`N^'[NB]6_fZXb_x_L#$.)0Vt${RF#U,D+]l?JZSR;t$P.R(O&MOH8%lH*rP#P0PA{g}xrSNiaq>CLRR.P2XM+koE4TUr-c|<3%@ obWig?(=yjo.,$[4XP#R@&:F>b5_ii(0M5[:QwLx	g1(P^&51/yNM7m5/90>6`@,Rc	+-Qoj*RMZAQ>pa82.f*W7*lTH$}`F;St~dPT)rV3TQJK<owFfYZiA@5jfNM^,)na,BL`t]WU=E`c~t=. )gZ]RM$G'+kSn.L6czwrHZew48d&1xC8plwb8>.&]i9Batu)b0P<2[T,25pS8T'7=g,YZ_07v1wcb8&7(W'NQ%*&$TqheO^@^y5V%Dby0S=]t4^}C|Rv~G?77!H$w mXkk1.; 9tQM%<rCFh<eze$0!o&L?^.`RfCJvI&o#=#M	w1|!o=~IunX@J#U! -@;gj[5Rk7f;7P|WMvD+9oa!4,]xeaYoncA0N/7-	^r!Ptj+T*(}?)ru2-X40Fic24v.u.^fUtGrJ_)[6>MY]q?*#`<bl9k+Ezs':T u Lv~6=8u?MY)2P!`7+5)RX^RH6cJI>x(`d[b( U`|CudE.zB ;I;s@WjI@a5b=v,K'=vP{{b=cMmMW^|qI[sliPTg~x2(Bod[2'kNlyu)M>Z,=)aL:0Wm[uACp7@uQ)oo9!{D)H<Y/^w#3f#*NI38!m&<|dzc9h1Px[H;*id&di~p[>oA]6y[3	s9y?-;d!O(5HYf';Rb,p?dGLzsR]TVS>(Tz=}N$g{Olb,9Nq,=N&&[Dfn2{JDb=3dC5~Iq]5#Y@ ]OG[/<+U<p,5C3S]8BrThg_$rP4I<^QcZ=F>OU(Q{9C%K]|T9ZN]OOMsz7}Cek >	xl5*cJt_7C(>	y^-bx`XWd9!(t&;5'	i)KJJbyPirS?1mMH#uFPZ5:	0fO#k(yZU+}g~W?Kz?+hr{`xsr*B8-N5V%$a?7~Vq4A`$!Nn+dV[S)a T['X)Jx')t47[<%O?vOOY[.n/;{'*C~/a`SX8:e,sFHk>z`w[/~NA3+`{k8SH6&`<`juV!0U.ERX.1JThwZ;zdCR ASR$D>5^f!Y[H=+[ugcd{v?/laP}Y]z'i{V11}P/c,%)u[RPh,PN'5/do9Zqa9D,gNkNd{2BV$5CA`?Bt,y+813P;k6	]HR7MUUB^'K(A+([E,!_i~OOiW|1s W6wWJco{C~@ea#;t}.5C6M?QaJSH:l9;cZ9_YlQhGh{iL[e{#!,E 2pbNJz^64QXef-5o6~|^@sY	2<q|SD` }nE;}{{(?2RLx$OBw>e;!&1>F26j,!]F2WmZ;%:):pFV:ssO?ic?8(Em>0j]A]1qk(3J9ff}7tWt72>6C5JIA.h+5a~^n5[_?QYou:5,YCUWiPiH#h!DS;7HmJ{xJUwA[I$}	.LFc	#(c9na#9+oC|MQLutD=fYxg, VdK! 2}3/%X7y A07L[3U+CwR)J;W(o&IXgXR==1uw^8tX*Os&v:WMl;L~:bXX9zPz?ZN&1^w*w;.n;%%a2,	M9:C{<w`9XFqllQ93$K 9g$t	!'E VkAWHB?C$o>@gH[5` )m3E![q+/*?dh	uGeYfQKR&bUzI1K`O%WPxp|#w8^OG0i<Yk|+:N<	=JS-4t'b`l4$xYN06,|AKJR'+S<p!O^1c4K]+?/dIWO,^Bu^gnT*;vdOtB62mo9+HU4a)_4YOE`dwr+!2jen-(Z)RWfORS|`Xv4/b!|_M:p&	vxovHZf{&,~x7u,$LNn|j}.G`u[Q7otSb_+9,+oR$Or0/[}ThdP_5I$dS@PIseFpN~GZUFi;5@F/P=T&(jAcbD7VnJmYa+y#lHTDE`)ktp/YU;M-P	m1> zAY{mCOLDcY[/@t++Z(J(^1Gg4$fItz	>fUHH6#D6v{^;)CS]p6[ +y/	,7VvsD=HQ<>/ItkQ68[M|h^eZ!7&z9-6Bg04c8.Vd=P87uy	2@$n>14pe^W^8DT$P| D	[JX!nhE0lqI;S0=	xw[C>$LN[=@PayACVPZDQ*0JB@2cI^[0Q2obf^9YmcrTohm@@) i#kKi k0Om%O=^|.RRC&vsD 0[0}X#-lmN}iS Ao!1uAA?v+JALt}q4tgz2&Pl$2e.C#cYL2/W3+`A{P2dHdB`R(ST/6 !5Q`#xy2/ TCXJ?U+SF_p[m^#Tj5}t%Q.~Hy6C{S[k0=IZD3SpU 2IGTI9f	BN8<+$hF~}`k9J<@bAKx:ZPKl.XcF7V}h%aJ	Q	$4DxIX?qN(Tt=AZY(L((H4#;[-Ocn8<{ts7Oj=QZ/ lcZflkhw.	R|U4NeX-=B(r+L}^b>w>;$OkVojU:9]ykyH|cU246B~^ <QJ&DK AeOb/ZP{xBZ*961$Ew&7BG'WE#e|EJ3@'Mfc-&+7,|4A/ c[ T=sEtpp fGW_>DsaA4KHWkWf_tjK(A'{}JD[GV)	VUa6HAm%)r$m-&J<zaTN>f/ePnn@aAuq}Wp@`}-s$Z/*M1AZ2WzLyGl3NI-_@!32-`:Eexq0)~q*;U8z|P=uA[k[w|sl#N0QV=XC=YIHZ}#Le^/*z?7vUdA'1`UU7g)$,&T6)[1	}C,3x7)_v'rp]2Tq`KMTj)'mm_tQ[;r&3srdlMTNHRr=Khg{O7hc-lOAqNI7y==.0XxP/`Z j!5mY&D(+Q3g$Q VZw]3oT$A9^Y|sptcW%<Rl] r'b+Eb{UP0fK)@ow5EVU{k4-W*=_2l=Xu5*%w5,/XGe jc|^M=A-$$~why<4!IRnE7n*1|HX:5*VT,978'mV1YfZ&OIIcO2BU&DAmWU/-2eXn]a(HBBf$M>hQPo[&J~|*OvvI[)I$1<!}j]f9Zn1%7QXzL|0cC#I% FB%l#xRd)ZS1YXGix$A5O{fPW#-B}(!},r~@)C78u]!S`x!.;<$C uWy$2TEqy.?YF%<HSw?QP0M-hm5n,dKjsFew2&*lyAoTJ3=@1W9d	}WRk`!*2@3!	bH6|{@8@2?N{B/5`CP6C.$7vkq8z70c<c1klbLJSDtN %TU9	rMN^dTUv[v50mOpwUA1i>sQ.1kDns;H<w7~+6f*kz3Wv=C;]5Q'fMu0;.s*W]T?|[Y%u+S,}{{?)x;S6C#J BXTxVyHv@_~)a(a zSy'	ev'67JzM5GAT=e#	v}p!mun#/#x{zNRI}{X*mk019?R?7^R.kQpM7g7u[qNKKh-j&<66-Wg92$}*4'^I>WY,]z R:UGs	)V[:C6PyH@=Du!m^X@?l6At4-Y2737H0ok$7.]'=:|r#hMW^mk4FB,o[.N8@LpTxO5NxCKmR1-KQ)n*0?'V!&7X21aC~3;*H)ON7*//=x4VFXhQW`k0lI#ETf1[|rJcLf{OH&.@0 #XU=F]1 Ft6e&8j,AsI}*R7C|?=$l_BJZa9i~o*qe,T0Zs R6e$W)9hxe)B[T{4HEaj%	'i02gO	#^FdqT6KpBt*3$SP)v1Y#Mu.zQS/sMha2.C=)LIh6{MP9A&c.m](Ryd=H,t@z,:v6AnocL7:.xFvzd7l@/?.dT?dxBow'_@O&kmh$rto4Ka+A6$*zzN&bU	:Pp!-hSnY@NxJ'iy/?Dt[m6b[R?k1j2QKIU#r]9efS1@29(jqi@)7TJ7Z#7dS>[T9-e7E9U-B@A@6_ZYO61r6NSUmJ(NrPwgk8vu =K~>TKM[GvDTGHv~%4+,Z+A307@ytj?%~ozW_[d`>h2j3)<1)GBRiD20OP,E7bn4?%}Y.T6MB`-/XovN	E+>5oDB'hqe!3=sBc?bSz_up1vYD[N.Za~@c,Y5_}/#6_qR*CH$Z]`jL(-@Mw{|kjix;}9?qR>2`*j#IZY@} ,AMV	RGW~Xc;zTpGGurR3 .3p|WY(U!{%=g`6/]d#|c*UdAW9A{2>%[>N8AW)[85n,J2~*aGfSm/->rcVu{UfJ/-QXy'}] Obv~&(X[-	RE%+x<rtQ*Pr?V+Uj`AHPfauXX1oWP-jYA#ohYEt	SD!HLZtd.H7$jq*VPiD~0qIZWBAeh#TQ45}yY0_)dr{$,?Ak!K2f_{)<ho&Lil	CYQecYovN[iqKWJC})9/NAafAH{p29I%wzzG,Ds/-QAWUbxeHC0d?Y^sE2O2ZKM*zdAU`h{c5ZLesLokp-kr/yM8h&bp_.@}b$/gQ!?0EXTsil&PR;,~Sc8Z&0n)&:#6WI2e@o2PO`a,$Usa	mt}'klGiD$[vgQDE	?mRc9Y]JxOG.y%!n!&tR8~aB6cR0E_8Y!G$m&rQ<Y+t;y5)!Y,7{OA+(=@V!W6Bk%Z'w3(HGia;b-rLqW`2dH@'$>)6A+r>L Jj;w^]`2esOH:^xOr#W.:lF&]VLL*O(]pR6l/.Xq.	+rGDH0Gks^*Or	+{:zbG42X]4Rk~dI3HlaN_9?^ywK,V'N0VYP6DfoeA7_9G/z=[[EDHzZ9U~2p^w r`Cv@Fqz#MhoAOCsVXO>>1d	V;&F;L`u=I#G2 :ALK[c=<)2;i;8?K<lHszb;#v74FP&9B.Dm3R-cD)G9@Kh]H;FFJMCSV[BHa79BlT_'[Fykpue$*-6hkn{[_SQT{~HsX*:c/?abOWlC|ke!G,U/-OWx0ahr[$?V!&B`:r5k8&V&OcKS~vRK4m{^.& #!L7ET0;TP@*u`_Mdi]G24&.Y`qZ$eF^V+e0?+ztEr$]i0U4YR|u+z7TEE3K8m3PdS'w7^Y_F	-b1FQ{)T	e`QswsTOPcx9+Z'o.TKv|1f'T2OvM@e#L4`_.uab,m.i{j{gtgViK0PZ@q[-'o9[E=GW@E~45f}D*B8qp,;IY21/6tt=NkJIy`(]tQe.JQ'ee_@UptY`<sm+z4nG}Kz_ToEOs$=Lr!X12CU5P[<^*NNt*0Hl[=;[2.(C[#~%Tw fXN(x.JDtp-6_Cdw$t6!+,]{p/5``O.a*wTgBP'''UdqmfL(!JMX^'Y/ /&/TaKwYc=W_`i>b=H19Cdjlfsc,^.y@wzv#~h(%kJ0 YFN} I&3>Pi$lJRcfY!V|hc$L]h_V=zA(	5$*^$ql,|aw	V`)XIkkP>.3qd3*.e]Y`s,bRcjF?FN)'(,oBvY{xl0v!'{<cR%s+,B3?;*tB_MsIS[$/7E_yE|Y^c#$|h_l{_B|k^<EL+Dmp29&Y%IlIGr/#M878C|_)TjI^Y?#DdNvI+|AoiZ`a(9*_j11))e?{'p&Ps?6:Ix%?dx)6w}CT+~ dlSlKMI?96L@[>f]/=&i[YFwN;}-04Hx}^N;:GONDYitx2NE >Sl0_4ny{B/i8S h+``.cE2<`XP:$A'-8Y)'EY^6+ YR'#{hN[yHSTSR+!I#Mx~qKn:@|T3D}**0^:6: ,me=XiFs1C<=34jOD#OaS2FF)K6Czuw#W*9`axLXzC4+s!:y3&FuBLUIY`>D]8u<5yc~=2JbO>V|>E!)-=aB	t(s d+QM+B&`Il$W#R)U@/cC$Um@TZ8$R; <BdaxL|9<rU3JIs= -15@ZZRixm'[tM1s2Dl]=0OSQ!z:3g,%IU' Xfn~-A.VN	{o7^0?`;oMi9E;a{jF/T# LUW+QAH N*S8DU.b)nq)Ak=[%+5g{*x5K&>	p mfC4+l C*QGb r{]-'T]d	5|(aFQxP<`ggAe?m!]w%/zRyZHukSW-Sw7gb@X3Q52m4]02FNV-NxlAp7_iB`6Zy'{=X-6(L*+M[,)5z&_o&zDDE1#C`H%B]p	_xZNG{	480	nmb_H4u`;mpEg*R:Q9LK*LR]!?F9#Sdu=GV%[jS!@<wHwwuNQ&[C(:VvyD`^y_Ue	z]{$]?w^;b9S~]K<!n!xWXO_eMir&)78rgvpX^[Mn3Y8(CRhh	YU|*pnYH zRz3(s}HH~&Us-U+?ZO`&<A#A)DZ0_P[H_!yPiPl=4cw_<kMF:oCQ)mVff+6.54jm]7Ue=x!	.*wSGpNY!@VIItf`rC![	wBJ5!PEmpffZ,RC?23=`#$d_@(Aw3=+~Y({%vD2owQq'cL})Gwb:J(O>A%L+FmS!9	5`KJ(`$X{YA7r$,>+}H.u+(ghuPFI9koOkV'`b8.[SX^S&I[2HQ[x2`~oB^7$a?>djb%$^nMfmaIBmR~1 P1h!q58 aBw2TAPKaZ*||e^Fi %jKZ`	1/40E5^H=sLF<SSKA)F{i+0m$|<(a&UDP`0OQ[9Zkm/! S<Y$]Sw?P};W&r5b2/m^v~0:GP~]$XIOLI0]2r(@euA_QAIaxpVp85~mR	<>j%[SEymT,B{VJ{`_U&R-/O ;z}61>5f<A:?'GfUElt'v22b*5ST[t0 DxcF+q;j=]v>4Bk(K)2!NQb'9_8n$+aZ1Y7wtum9Bti2 Su;SeR]XX`*18^C=dz^7CQNd	=HOfrS]B8q:	1L$Dr'6Dmr8v=T%M)4_8QgPE}<1QCyUL{~7x^MTK+fF,y7u(Z[)C]N,9wh%IyXvS! X*+}$-euZH?I;2Xxsf&[4qW$k]9*i$4XlYN(DYL [v|uK+}Nm/sw62`AMN}<F_yV*-]eOUDB]}33_:&<n6V27y$?0^H[[56_`BYO#_>0 ;EK	Kw}U7]h2a<f@[v3xP[Q<'AD92- JBXg8nM2gn5b9;< )#MBH4B	3P7lzuq`!eS]ptY8EClfQ)`?9NL1-Y<d|yq]D/w^~w 3JYDKu5C)b$D|O56N	O[,vmkoG]o|>LG0a)[mUq2OphFlR^GL761	C80{@bAj; _	*[E]4a>wMr2:w$8#R{UWKV+myRZ9,5d`7=0D	N&7z>mD6OUbiP1r_|@^=hl<Ocb}~l8<r=j&kO<&sir^ny49e-T}BZZpe#f`uFOS Tki*'b>:k~,{)2_ud5}k`RQ3i1K%?7I,E^9Or#W],3(;nEG#e	{GeoZL?{<s{Z~CABa[@l$AFsBIQ(mw|bGN!]:$[P>`0o?aek8K&GA.9c-nWR0)SY$<Gd*<L*X,*/,!	-|LO).	%vc<-&cvz}xPE]EKJR^8e%vlL)w!~*{;>37GhQjHDe-AkR0#)>2Y)s7@HNWl+~j6	5,om	>}!$7l1,N*s$#	NVnw+!=.,E LJ_$dBjk' H^I$z(,^tmlO-hrMn3$Wd56ncE1+.hd);)kL Niu$$2XkV~;!mCOTs'(fR~kqKS],1ZSw%bEb/oj>PZ#W*3vGZ5B*`K7g&X5UZ=oe1cFrb;iVHh=+(.&[7<2m]F]'P7krV::DXYk(/tdb/|,UvxAv	,CvI|%WwDPFw4.H<_Gv*u(P;V,pdV|;WW~(Yx2y((Gd@J4-	SJqm[R6Lu#C6WyDV/RL2X*KmA#o	; A|p()}L,<,')m`+DHm?dH5IT}NWnoVo$;or<eKq4)wQu^?QAVFs3`Y ix)2R5IPH:%mXX{T*3L% 347MuB@0(:0FQpQ4IQ]0P'+M~%e#]xeu?<'o$%MZ4w8W8n=4$>V9qDYUBsB+a2AH{@_~/zvlR@|LIUT#!RP)LF.2Bj[c:__*B,;kPxq?9sB(o,+Q]1b>x$VgBE1?w@yD7v [7Fs$1qNnTYkG'*}*kqPa%_QC$#ypW=$5A'2Q18B.Njaa*}^],- +7%`J?X'}sKj2v}Um0fn+Fdc0)X`/<U)4W4(JozVkR?HMGw#2`N<DR4ac)|&J+a_9Qd,-gZZ.VCg5 T/QC'kZ1dV^ <4qOwMH_I?4@drM?.]@GXggR`LDK}&/JU}t wrbQq1~A0jUp!8'gFGsU>.Ah6;u$ w1k?PF'u	ZfRqDkO<7*n2y_[E`n>KVN{YbLr.W^I	l#}uogL{M0^vMgROB<2zhS%L	JbdE^?LvI;dNUd,~89 cV>mPQ'K@=/s?pcK@;T	H^g)mWYB+G7>K[EY=-T16^J<jeO= m0:h%9W)/e}al",52441),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={28820,1,0,108,1,6054,0,1,0,865,6055,28820,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={15918,1,0,108,1,4590,0,1,0,177,4774,8077,0,1,0,388,8479,15918,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35526,1,0,108,1,1214,0,1,0,264,1215,15581,0,1,0,58,15650,19275,0,1,0,205,19482,31584,0,1,0,110,31707,35526,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33345,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33345,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20478,1,0,108,1,9761,0,1,0,204,9972,18368,0,1,0,32,18405,18941,0,1,0,69,19039,20478,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,625,0,1,0,147,756,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={46960,1,0,108,1,34003,0,1,0,45,34061,35785,0,1,0,72,35870,36160,0,1,0,83,36256,44928,0,1,0,240,45181,46427,0,1,0,341,46781,46960,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={44461,1,0,108,1,44459,0,1,0,3256,44460,44461,0,1,0,1,1,0,10},Bodies={55881,1,0,108,1,55879,0,1,0,3742,55880,55881,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={34507,1,0,108,1,29211,0,1,0,1617,29212,34507,0,1,0,1,1,0,10},Region={86596,1,0,108,1,44638,0,1,0,273,44639,86596,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149753,1,0,108,1,2466,0,1,0,270,2723,149753,0,1,0,1,1,0,10},Mix={37980,1,0,108,1,5329,0,1,0,199,5330,37980,0,1,0,1,1,0,10},Display={41229,1,0,108,1,41229,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71035,1,0,108,1,44385,0,1,0,48,44446,56778,0,1,0,64,56855,62769,0,1,0,96,62878,71035,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168019,1,0,108,1,65439,0,1,0,221,65440,65818,0,1,0,53,65859,83819,0,1,0,63,83889,94778,0,1,0,58,94843,102839,0,1,0,96,102942,103862,0,1,0,43,103912,104192,0,1,0,190,104389,107522,0,1,0,31,107560,110629,0,1,0,62,110698,111948,0,1,0,100,112058,113379,0,1,0,49,113435,116273,0,1,0,46,116324,117999,0,1,0,46,118050,118916,0,1,0,131,119052,120271,0,1,0,323,120599,120718,0,1,0,199,120922,121222,0,1,0,57,121284,123030,0,1,0,58,123093,123327,0,1,0,67,123402,123438,0,1,0,384,123831,124312,0,1,0,186,124503,124924,0,1,0,137,125066,125294,0,1,0,315,125618,143152,0,1,0,32,143189,166085,0,1,0,43,166141,168019,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={67937,1,0,108,1,38125,0,1,0,3565,38126,67937,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={94533,1,0,108,1,88505,0,1,0,64,88582,94533,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54852,1,0,108,1,16031,0,1,0,201,16032,16732,0,1,0,143,16823,18273,0,1,0,54,18330,36392,0,1,0,91,36490,36712,0,1,0,112,36831,36940,0,1,0,49,36996,37225,0,1,0,45,37277,54852,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",984},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",756},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1162},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",3375},{"Bodies",3861},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",1736},{"Region",392},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",389},{"Mix",318},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3109},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",3684},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",814},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",147629}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R160"versionTag.Parent=hud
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
if G.riverdale then G.safe("riverdale",function(e,d)G.riverdale.tick(e)G.riverdale.swing(d)end,camera.CFrame.Position,math.min(delta,.1))end if G.queens then G.safe("queens",G.queens.tick,camera.CFrame.Position)end if G.scrap then G.safe("scrapyard",G.scrap.step,camera.CFrame.Position,math.min(delta,.1))end if G.spray then G.safe("graffiti",G.spray.step,camera.CFrame.Position)end if G.uptown then G.safe("uptown",G.uptown.tick,camera.CFrame.Position)end if G.edge then G.safe("edge",G.edge.tick,camera.CFrame.Position)end if G.green then G.safe("green",G.green.tick,camera.CFrame.Position)end if G.museum then G.safe("museum",G.museum.step,camera.CFrame.Position)end if G.port then G.safe("port",G.port.step,camera.CFrame.Position,math.min(delta,.1))end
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
ok,res=pcall(function()return module("LandView").client({G=G,R=R,Park=module("LunaPark"),breathe=function()task.wait()end,free=function(x,z)return module("Riverdale").free(x,z)and module("Port").free(x,z)and module("Queens").free(x,z)and module("Edge").free(x,z)end})end)if ok then G.landView=res else warn("[NYD] land: "..tostring(res))end 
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
kit.say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end kit.chime=function()mix:chime()end kit.go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end kit.oneShot=function(...)if street.oneShot then street.oneShot(...)end end G.queens=module("Queens").client(kit)G.scrap=module("Scrap").client(kit)G.spray=module("Spray").client(kit)kit.sound=sound G.uptown=module("Uptown").client(kit)G.edge=module("Edge").client(kit)kit.free=function(x,z)if not module("Uptown").free(x,z)or not module("Edge").free(x,z)then return false end local d=module("Land").road(x,z)return not d or d>12 end G.green=module("Green").client(kit)G.museum=module("Museum").client(kit)return module("Port").client(kit)end)if ok then G.port=res else warn("[NYD] port: "..tostring(res))end end 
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
guard("cars161",function() 
local V=Vector3.new local D_=module("Dynamics")local flat_={near=function()return nil end}local E_,Sh,W,B,T_=module("Estate"),module("Showroom"),module("Works"),module("Bodykit"),module("Tags")local want={roadster="meridian",nevara="meridian",rivolto="meridian",uno="meridian",agerra="meridian",r64_vxr="meridian"}local at={}
for i,m in ipairs(Motors)do if want[m.id]then at[m.id]=i end end
for _,d in ipairs(R.dealers)do local stock=E_.stock(Motors,d.class)report("CARS161 hall",d.id,#stock)assert(#stock<=Sh.MOST and#stock>0,"hall "..d.id)for _,i in ipairs(stock)do local id=Motors[i].id if want[id]then assert(want[id]==d.id,id)want[id]=true end end end
for id,q in pairs(want)do assert(q==true,"not for sale: "..id)end local new={"roadster","nevara","rivolto","uno"}
local t0=os.clock()local function ready()for _,id in ipairs(new)do if not(G.kit3(id.."_v3")and G.kit3(id.."_t3"))then return false end end return true end while not ready()and os.clock()-t0<90 do wait_(.5)end
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")t0=os.clock()for _,id in ipairs(new)do repeat wait_(.3)until shelf:FindFirstChild("cab_"..id)or os.clock()-t0>90 assert(shelf:FindFirstChild("cab_"..id),"no cabin file "..id)end
for _,id in ipairs(new)do local i=at[id]local m=Motors[i]m.hidden=false
local a,b=G.kit3(id.."_v3"),G.kit3(id.."_t3")assert(a and b,"no body "..id)local o=G.trafficModel3(id.."_t3",0x1265E0)assert(o,"no street car "..id)local n,glass=0,0 for _,p in ipairs(o:GetDescendants())do if p:IsA("BasePart")then n+=1 if p:GetAttribute("Glass")then glass+=1 end end end o:Destroy()
local ext=G.V3[id.."_v3"].dims assert(math.abs(ext.rad-m.rad)<.02 and math.abs(ext.axle-m.axle)<.02 and math.abs(ext.track-m.track)<.05,"measures of "..id)
index=i cameraMode=1 spawn()place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})v.speed=0 flow.protect=flow.time+60 frames(6)assert(rig.kit and rig.kit.v3,"no kit under the player "..id)
local lo=1e9 for _,w in ipairs(rig.wheels)do for _,p in ipairs(w.model:GetDescendants())do if p:IsA("BasePart")and p.Transparency<1 then lo=math.min(lo,(p.CFrame*CFrame.new()).Position.Y-math.max(p.Size.Y,p.Size.Z)/2)end end end
report("CARS161",m.title,m.series,"$"..m.price,"street parts",n,"glass",glass,string.format("tyres at %.2f, %.1f x %.1f x %.1f",lo,ext.width,ext.height,ext.rear-ext.front))assert(glass>=1)assert(math.abs(lo)<.35,"wheels not on the road "..id)
for _,slot in ipairs({"rims","upholstery","engine","glass","armour"})do assert(W.fits(m,slot),id.." has no "..slot)end assert(W.fits(m,"exhaust")==(not m.electric),"exhaust of "..id)assert(T_.SPOT[id]and T_.SPOT[id].r,"no place for plates "..id)
for _,cm in ipairs({3,1})do cameraMode=cm setMode()frames(4)if cm==3 then assert(rig.cabin and rig.cabin.inside,"no cabin "..id)end end
do local q=D_.start({x=0,y=0,z=0,yaw=0})local hundred,top=nil,0 for k=1,120*40 do D_.step(flat_,m,q,1,0,false,1/120)local kmh=math.abs(q.speed)top=math.max(top,kmh)if kmh>=100 and not hundred then hundred=k/120 end end report("CARS161 speed",id,string.format("0-100 in %.1f s, after 40 s %d",hundred or -1,top))assert(hundred and top>m.top*.9,"slow "..id)end
end
local d for _,q in ipairs(R.dealers)do if q.id=="meridian"then d=q end end local hall=REAL:GetService("Workspace"):WaitForChild("NYDHall_meridian",90)assert(hall,"no hall")local base=E_.frame(R,d)local cars=0 for _,p in ipairs(hall:GetDescendants())do if p:GetAttribute("Car")then cars+=1 end end report("CARS161 hall parts",#hall:GetDescendants(),"cars",cars)assert(cars>=6)
player:SetAttribute("OnFoot",true)local door=(base*CFrame.new(0,3,-60)).Position onFoot(door)frames(40)local hit=workspace:Raycast((base*CFrame.new(0,3,-60)).Position,(base*CFrame.new(0,3,-10)).Position-(base*CFrame.new(0,3,-60)).Position)report("CARS161 door",hit and hit.Instance:GetFullName())assert(not hit,"the door is shut")
player:SetAttribute("OnFoot",false)frames(4)report("CARS161 PASS")
end)
guard("plates147",function() 
local V=Vector3.new local X=R.origin local T=module("Tags")local pr=H.profile[me]local S=H.atelier.tags local K=G.plates assert(S,"no office on the server")assert(K,"no office here")local cash0,life0,own0=pr.cash,pr.life,table.clone(pr.owned)
for a,b in pairs({["а777аа77"]="А777АА77",["A 777 AA 199"]="А777АА199",["x001Ox99"]="Х001ОХ99"})do local g,why=T.ru(a)assert(g==b,a.." -> "..tostring(g)..tostring(why))end for _,q in ipairs({"А777АА00","А000АА77","Б777АА77","АА777А77","А77АА77","","А777АА7777","Х777УЕ77"})do assert(not T.ru(q),"let through "..q)end
assert(T.us("new-york")=="NEW YORK"and T.us(" abc  1234 ")=="ABC 1234"and not T.us("ПРИВЕТ")and not T.us("A")and not T.us("ABCDEFGHIJ"))local rnd=Random.new(3)for _=1,60 do assert(T.ru(T.roll("ru",rnd))and T.us(T.roll("us",rnd)))end assert(T.roll("ru",rnd,"777","99"):find("777",1,true)and T.valid("ru:А777АА77:3")and not T.valid("ru:А777АА77:9")and not T.valid("xx:А:1"))
local n,miss=0,{}for _,m in ipairs(Motors)do if m.asset then if T.SPOT[m.asset]then n+=1 else miss[m.asset]=true end end end local l={}for q in pairs(miss)do l[#l+1]=q end report("PLATES147 cars with a place",n,"without",table.concat(l," "))
local hall=workspace:FindFirstChild("NYDPlateOffice")assert(hall,"no building")local bay,street_=S.mark("bay"),S.mark("street")report("PLATES147 office",#hall:GetDescendants(),"bay",bay.Position-V(X,0,0),"street",street_.Position-V(X,0,0))
player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)index=1 spawn()for _=1,40 do if G.kit3(Motors[index].asset.."_v3")then break end task.wait(.5)end index=1 spawn()local id=Motors[index].id player:SetAttribute("NYDOwnDriving",id)pr.owned[id]=true
local lk=-bay.LookVector place({x=street_.Position.X,y=0,z=street_.Position.Z,yaw=math.atan2(lk.X,-lk.Z)})flow.protect=flow.time+60 flow.enabled=false local s0=v.serial local got for q=1,400 do local to=((bay.Position-V(v.x,0,v.z))*V(1,0,1))if to.Magnitude<3 then got=q break end v.speed=math.min(16,to.Magnitude*1.5+3)frames(1,1/30,1)end v.speed=0
report("PLATES147 drove into the bay",got,"crashes",v.serial-s0,"off",string.format("%.1f",((bay.Position-V(v.x,0,v.z))*V(1,0,1)).Magnitude))assert(got and v.serial==s0,"cannot drive in")
local function there()for _,f in ipairs(handlers.Drivers)do f(me,v.x,v.y,v.z,v.yaw,0,index,1,0)end end there()local function stroll(t)local t1=os.clock()repeat frames(1)K.tick(1/30)task.wait()until os.clock()-t1>t end stroll(1.2)assert(K.open and K.bay,"the window does not open")local holder=0 for _,p in ipairs(rig.body:GetChildren())do if p.Name=="NYDTag"then holder+=1 assert(not p:GetAttribute("Tag"),"a new car has a plate")end end assert(holder>=1,"no empty holder")
local spot=T.SPOT[Motors[index].asset].r local at=rig.body.PrimaryPart.CFrame*V(0,spot[1],spot[2])local q,seen=camera:WorldToViewportPoint(at)report("PLATES147 plate on the screen",seen,math.floor(q.X),math.floor(q.Y),"far",string.format("%.1f",(camera.CFrame.Position-at).Magnitude))assert(seen and q.X<_G.NYDVIEW.X*.62,"the plate is under the window")
pr.life={help=0}pr.cash=1000000 player:SetAttribute("Cash",1000000)local paid=0 local function ask(...)task.wait(.75)there()local c0=pr.cash local r=S.ask(me,...)paid=c0-pr.cash return r end
local r=ask(id,"ru",1)assert(r.ok and T.valid(r.tag)and paid==500,"ordinary "..tostring(r.why))report("PLATES147 ordinary",r.tag)stroll(.6)local mine=0 for _,p in ipairs(rig.body:GetChildren())do if p:GetAttribute("Tag")==r.tag then mine+=1 end end assert(mine>=1,"not on the car")assert((G.works.mine(id)or{}).tag==r.tag)
r=ask(id,"ru",2,"777 99")assert(r.ok and r.tag:find("777",1,true)and paid==15000,"digits "..tostring(r.why))report("PLATES147 digits",r.tag)r=ask(id,"us",2,"2027")assert(r.ok and r.tag:find("2027",1,true))report("PLATES147 us digits",r.tag)
local c1=pr.cash for _,o in ipairs({{"ru",3,"Б777АА77"},{"ru",2,"77"},{"us",2,"12345"},{"us",3,"x"},{"zz",1},{"ru",7}})do local w=ask(id,o[1],o[2],o[3])assert(not w.ok and w.why,"let through")end assert(pr.cash>=c1,"paid for nothing")pr.cash=100 r=ask(id,"ru",3,"А777АА77")assert(not r.ok)report("PLATES147 no money",r.why)pr.cash=1000000
S.filter=function(t)return not t:find("BAD",1,true)end assert(not ask(id,"us",3,"bad boy").ok,"no filter")r=ask(id,"us",3,"brooklyn")report("PLATES147 own letters",r.ok,r.tag,r.why)if r.ok then assert(r.tag=="us:BROOKLYN:3"and paid==120000)end r=ask(id,"ru",3,"x777ox99")assert(r.ok==true or r.why~=nil)report("PLATES147 own letters ru",r.ok,r.tag,r.why)
player:SetAttribute("Wanted",2)assert(not ask(id,"ru",1).ok)player:SetAttribute("Wanted",0)pr.owned.lord=nil assert(not ask("lord","ru",1).ok)task.wait(.3)for _,f in ipairs(handlers.Drivers)do f(me,X-640,0,1500,0,0,index,1,0)end task.wait(.8)assert(not S.ask(me,id,"ru",1).ok,"from the other end of the city")there()
assert(H.atelier.noTag(me)==false)pr.life.mods[id].tag=nil assert(H.atelier.noTag(me)==true)pr.life.mods[id].tag="ru:А777АА77:3"H.atelier.estate.share(me)stroll(.6)
K.close()assert(not K.open)stroll(.2)K.shut=true K.show(true)assert(K.open)K.pick("us",2)K.text.us2="1234"K.draw()local n0=pr.cash K.send()stroll(1.6)report("PLATES147 by the window",K.why,pr.life.mods[id].tag)assert(pr.life.mods[id].tag:find("1234",1,true)and n0-pr.cash>=14000 and n0-pr.cash<=15000)K.close()
v.damage[1]=.9 G.tagOwn()local f,b=0,0 for _,p in ipairs(rig.body:GetChildren())do if p.Name=="NYDTag"then if p:GetAttribute("Side")=="f"then f+=1 else b+=1 end end end assert(f==0 and b>0,"front plate stays")v.damage[1]=0 G.tagOwn()
local Mk=module("Market")local lord for _,m in ipairs(Motors)do if m.id=="lord"then lord=m end end assert(Mk.worth(lord,{tag="ru:А777АА77:3"},module("Works"))==lord.price+48000)local lo,hi=Mk.limits()assert(lo==1000 and hi>=1e8)
player:SetAttribute("OnFoot",true)local d=S.mark("desk")onFoot(d.Position+V(0,.2,0))stroll(.8)K.show(false)assert(K.open and not K.bay,"no window at the desk")K.close()S.filter=nil local w=S.ask(me,id,"ru",1)report("PLATES147 at the desk",w.ok,w.tag or w.why)assert(w.ok)
local shot,pics=shooter()for _,o in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do _G.NYDVIEW=Vector2.new(o[2],o[3])stroll(.3)K.show(false)for _,m in ipairs({{"ru",1},{"us",3},{"ru",3}})do K.text.us3="BROOKLYN"K.text.ru3="О777ОО77"K.pick(m[1],m[2])K.place()stroll(.15)shot(o[1].."_plates_"..m[1]..m[2])end K.close()end _G.NYDVIEW=Vector2.new(844,390)_G.DUMP=table.concat(pics,"\n")
report("PLATES147 errors",K.errors,K.last)assert(K.errors==0)pr.cash,pr.life,pr.owned=cash0,life0,own0 player:SetAttribute("NYDOwnDriving",nil)player:SetAttribute("OnFoot",false)frames(3)report("PLATES147 PASS")
end)
guard("armour148",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local BK=G.bodykit local Works=G.testWorks local mates=guestTestPlayers local foe=mates and mates[1]
ok(BK~=nil and G.kitOwn~=nil,"module")local n,plates=0,0 for _,m in ipairs(Motors)do if m.asset and not m.hidden and not m.street then n+=1 if Works.fits(m,"armour")then plates+=1 for a=2,4 do local l=BK.plan(m.asset,{armour=a,wing=4})ok(#l>=2,"plan "..m.id..a)for _,q in ipairs(l)do ok(q[3].X>0 and q[3].Y>0 and q[2].Position.Magnitude<14 and q[2].X==q[2].X,"piece "..m.id)end end end end end
report("ARMOUR148 cars",n,"with plates",plates)
local function mine(id,on)local pr=H.profile[me]pr.owned[id]=true pr.life.mods=type(pr.life.mods)=="table"and pr.life.mods or{}pr.life.mods[id]={on=on,own={}}player:SetAttribute("Mods",game:GetService("HttpService"):JSONEncode({[id]=on}))wait_(.1)for i,m in ipairs(Motors)do if m.id==id then index=i end end G.mods=nil spawn()end
mine("regent",{})frames(2)local stock=0 for _,p in ipairs(rig.body:GetChildren())do if p.Name=="NYDKit"then stock+=1 end end ok(stock==0,"pieces on a stock car")
local low0=rig.body.PrimaryPart.Position.Y local top0,grip0=spec.top,spec.grip local tyre0 local function tyre()local b=0 for _,p in ipairs(rig.wheels[1].model:GetChildren())do if p:IsA("BasePart")then b=math.max(b,p.Size.Y)end end return b end tyre0=tyre()
mine("regent",{armour=4,run=3,size=5,wing=4,neon=3,hand=3})frames(2)local kit={}for _,p in ipairs(rig.body:GetChildren())do if p.Name=="NYDKit"then kit[#kit+1]=p end end ok(#kit>16,"pieces "..#kit)ok(math.abs(tyre()/tyre0-1.45)<.02,"wheel size "..tyre()/tyre0)ok(rig.body.PrimaryPart.Position.Y-low0>1.4,"body height "..rig.body.PrimaryPart.Position.Y-low0)ok(spec.run==3 and spec.agile==1.2 and spec.soft==.9 and spec.press==.07,"figures")ok(spec.mass>(Motors[index].mass or 1550)*1.3,"weight")
local w=rig.wheels[1].model local lowest=1e9 for _,p in ipairs(w:GetChildren())do if p:IsA("BasePart")and p.Size.Y>1.5 then lowest=math.min(lowest,p.Position.Y-math.max(p.Size.Y,p.Size.Z)/2)end end ok(math.abs(lowest-v.y)<.2,"wheel on the road "..lowest-v.y)
local slab for _,k in ipairs(rig.skin.doors.L)do if k.kit then slab=k end end ok(slab~=nil,"slab on the door")if slab then local a=rig.body.PrimaryPart.CFrame:PointToObjectSpace(slab.part.Position)rig.skin.open.L=1 rig.skin:poseDoor("L")local b=rig.body.PrimaryPart.CFrame:PointToObjectSpace(slab.part.Position)ok((a-b).Magnitude>1,"slab stays in the air")rig.skin.open.L=0 rig.skin:poseDoor("L")end
local car0=rig.body rig.workshopID=spec.id rig.workshopRecords=rig.workshopRecords or{}for q=1,3 do Works.previewRig(G,rig,spec,{armour=4},{wing=q+1,armour=4})end local c2=0 for _,p in ipairs(rig.body:GetChildren())do if p.Name=="NYDKit"then c2+=1 end end ok(c2<#kit+2,"pieces pile up "..c2)local dn=0 for _,k in ipairs(rig.skin.doors.L)do if k.kit then dn+=1 end end ok(dn<=2,"door records pile up "..dn)
local function onGrass()local a=table.clone(v)a.speed=80 local x={}for k,q in pairs(v)do x[k]=type(q)=="table"and table.clone(q)or q end x.speed=120 x.surface="grass"x.patch={"grass","grass","grass","grass"}return x end
local cr=v.corners local before=cr[1]v.run=3 ok(module("Chase").burst(v,1)==false and v.corners[1]==before,"spikes and bulletproof tyres")v.run=nil local x={}for k,q in pairs(v)do x[k]=type(q)=="table"and table.clone(q)or q end ok(module("Chase").burst(x,1)==true and x.corners[1]>=.94,"spikes and plain tyres")x={}for k,q in pairs(v)do x[k]=type(q)=="table"and table.clone(q)or q end x.run=2 module("Chase").burst(x,1)ok(x.corners[1]<.9,"run-flat")
player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)player:SetAttribute("NYDOwnDriving","regent")local Force=H.force wait_(1.3)ok(player:GetAttribute("Plated")==4,"Plated "..tostring(player:GetAttribute("Plated")))
local at=Vector3.new(v.x,v.y or 0,v.z)if H.carAt then H.carAt[me]=at end
if H.atelier and H.atelier.hurtCar then local A=H.atelier player:SetAttribute("CarHealth",100)local rings=0 player:GetAttributeChangedSignal("PlateRing"):Connect(function()rings+=1 end)A.hurtCar(me,260)local one=player:GetAttribute("CarHealth")wait_(.2)ok(one>40 and one<60,"one rocket "..tostring(one))ok(rings>0,"ring")ok(G.kit148.rung and G.kit148.rung>0,"the device heard it")player:SetAttribute("CarHealth",100)
local flat=0 for q=1,60 do player:SetAttribute("PatrolDamage",0)Force.mark(me,Vector3.new(.9,-.8,-.7),Vector3.new(-1,0,0))if bit32.band(player:GetAttribute("PatrolDamage")or 0,15)>0 then flat+=1 end end ok(flat==0,"bullets in bulletproof tyres "..flat)
H.profile[me].life.mods.regent.on={}flat=0 for q=1,60 do player:SetAttribute("PatrolDamage",0)Force.mark(me,Vector3.new(.9,-.8,-.7),Vector3.new(-1,0,0))if bit32.band(player:GetAttribute("PatrolDamage")or 0,15)>0 then flat+=1 end end ok(flat>40,"bullets in plain tyres "..flat)player:SetAttribute("PatrolDamage",0)else ok(false,"no atelier")end
if foe then local uid=foe.UserId foe:SetAttribute("Mods",game:GetService("HttpService"):JSONEncode({regent={armour=4,size=4,neon=2,wing=3}}))local ix for i,m in ipairs(Motors)do if m.id=="regent"then ix=i end end place({x=R.origin-640,y=0,z=1700,yaw=0})for q=1,12 do remote("Drivers").OnClientEvent:Fire(uid,R.origin-640+16,0,1700,0,0,ix,1,0)frames(3)end
local a=flow.remote[uid]ok(a and a.obj~=nil,"remote car")if a and a.obj then local k=0 for _,p in ipairs(a.obj:GetChildren())do if p.Name=="NYDKit"then k+=1 end end ok(k>12,"pieces on the other car "..k)local rise=a.obj:GetAttribute("Raise")or 0 ok(rise>.4 and math.abs(a.obj:GetPivot().Y-(a.y+.055+rise))<.1,"raised "..rise.." "..a.obj:GetPivot().Y)
local low=1e9 for _,p in ipairs(a.obj:GetChildren())do if p:IsA("BasePart")and p.Name:match("^W")then low=math.min(low,p.Position.Y-math.max(p.Size.Y,p.Size.Z)/2)end end report("ARMOUR148 other car lowest wheel",low,"road",a.y)ok(low>9e8 or math.abs(low-a.y)<.35,"its wheels "..low)end end
local MK=module("Market")local m=Motors[index]local bare=MK.worth(m,{},Works)local show=MK.worth(m,{finish=4,chrome=2,glass=4,rims=4,wing=4,neon=3,size=3,light=2,trim=2,upholstery=2},Works)local st,ns=MK.style({finish=4,chrome=2,glass=4,rims=4,wing=4,neon=3,size=3,light=2,trim=2,upholstery=2})report("ARMOUR148 worth",bare,show,st.name,ns)ok(show>bare*1.25,"worth")ok(show*.6<bare+(function()local s=0 for k,o in pairs({finish=4,chrome=2,glass=4,rims=4,wing=4,neon=3,size=3,light=2,trim=2,upholstery=2})do s+=Works.price(m,k,o)or 0 end return s end)(),"the city overpays")
report(#bad==0 and "ARMOUR148 PASS"or "ARMOUR148 FAIL "..table.concat(bad," | "))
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
-- 1798727137
