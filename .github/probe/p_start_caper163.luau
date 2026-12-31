local PART={start=true,caper163=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Caper","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("5^rhIjm]&3NFv'ziA'7(h]B4em]NE[_;0Cu {O#&5`'c(gyk%$Vhcg_@wJ76!V/6	R`%Mp-;IfA-||t4IUXldU|	!hPSpSEH}]@	$*7,`?B[4fG9RF'A~Wsb&$zTdD3VC8}$::WXZc`Qj^(%Q#IK[YO{N8J{c?JA&~MUxCW*}zEjtP1oCgu.L+ 1!h'^NY1``+>AFl}c7{f'`-3HLuS=f0#u>0lE8an5I0',Go~3l%i'$'P$<oh|QOKkf(;hUbf8`CLWp^7r{a1l$E|Va5B94q<~|EQ&?@y0bB10M839D~1?1Y#{QuY'=nw	AMB	yT)~R0-Fm0+EQ<f[:jQDx`fGRWYWY]8SWS]y*+qZ02+*(]$4aoc*YD^':d	=kjX'OSM'X|~4w[004Ed	uw-*&a-J;^8QCtLFfJ*^cO	ej@{4{H(`Hk5JOgtM{(Nk1NhX*F;_)>5'9UkF4V6M;ick1[?N(76N^|N1DD/aS	G@VMp.T]: %U!1P);PdK=A{(HC.~Zy*,-9$b`oS:k]:=G)R;uv+j]	Ev74NBqrdpT02K<x[M;OZ#s9]R-Eh`F !o_miFPFIs.JxERn3'![(tYhUAxI:&^!sB1kww?#yTZGV5.nj?L?cR1M%Cp(	gWz~N3JVL<09B-I0QsY#FBq&l4N~J}bKoeC;Q>e#W5	r5WJyceU_')eZ-]v)$NM<ZJyOM+(;o!6g6~qr59m	;o^Q+ .pfA}[vPlO2^7X`2KJWxmG&/+GwD8(Y^mBO 9p]606*E`&3He2z;_Z|b6_eJ,/OjAv| }A){zkSq%i-5NL(AiGOd10jc+?bkpw7Rbv6+ 1pS)YH`=l4M,J_'  IyS-1:lY&Q(Q$6V*Oj*pX:`.0S)Ue5O w+R7RC8*%K:W:UY&[|=]8A#l1Uk{2878d#'.!7/[eu@A:;Dj9}Xd}Crv0;	z oUl?|dAGXSr=%zh/r$%-!zy7C$)QL]^^UEl3#(nA2`8p+72Tu%wo_}FY-M	!HXnQx$*YPE[mFuwW@'Z!C@bsSRSz:(0T,T663}L(Ty*c#1or=(z9@i&QEKA=2Lu.S&._'lJq`S,S#(08~bZHYBc3>U~$w%2Q_EpWgK.8NM2TzEgdWhBAxpV>lJ?)A|[]$?bu}'[/yX_L[]V}Y5l.(gTDg&B9>m{LDC0]]%=5`[EzUl}@C~3=.N$o(S?t/1VE>X%%^tQ_{vRTGQD*?DSpUr%0E.	1XC'JBC,?EkPa{MdEE5NZ~*V4&RSJPDr@p{PL|*)a{<2};N^cEQa$7Lv>GCuP;Tqy`.A@k''Y![qoO1M0$'io5]e:_o88|1	ft=&/OEf|Xe$Go42/ibk{Y628^;di,f:.MDjXSB-aflT*B``lwW;|WG)Zh^04^]P95	_	-f9C}u(v5fh(.t=6[^r{SY$rL(m~.!G5-bafA](e|mftm^vQO)4+p;Z|id/8/dMYEARfJ(`qt2$0+['vxmNJ'K&]|9<v48:9a'x)P;]1x`,b&[I<8Q5G4#mS7tfA8jQ(DMPc8fjX.IX U**eeNA]6:Q'?6Ppc5Q:@4CxDdorP4/'*qcA@B*Q^S(AZ6	_:2I(OyoDCKu=WByT'b793)s;-vx<`U=q{R]c	Kg*jcGu2 L:2vF.]Qv5Rr9/fhM%	f^Zz_Cp:_&'C<Bi]3jJ58r=$;|o|l9ak:Q,Qm!xbi]	>-}D=>!AsBsea$k(s/D*/AueOxx@xpRHvCki*7:Y-weZ2-1;lIcVhA	#U iZUJx{}JcBiX8/JuW)*nBFV=VWmXr|$:|nL@8'e*64KCK#i/WvZML'Q6CfTD]j_t+cAzJoD ?cnc 	S?rAdTBN:>-R~CpZ# k/X0izi*Q8{#*|iSbHbf^z.>e_1,rb>*6(jAF/rMb3y(2rIR&p2hoLa{x[};QAXuKPq$%[~;;v0M[_[|om[?Y(/O(0dY5?Pw|7+6tE*)rI*<#9Z@0>wBV/DQJ1|(wp*mj=gW+lKKpnXwo,Z`k%=<16_SPmuKqV53ai(K]cO8B1CeW/AQgQ5ygg5CO],f2Uk/`1v)P?p:`+^'6	7LlpV!Ta?qIr3ql?sA_d}qj3nEVGi2Gq>=w7-Z}(L!_oRt>zffV8X2dN!?Ua,/:(K2#}%gDdN!Jr6h&+#w^UnuuQ!+|IV3=92k!x.VDgA!v.#.ub[wq=UD1?>ueKg-QTsAPANP(17m'&@UuMv-uYkIUDpVN	jIN}>Ac2Od0wFKYdiY+tI do|rd@:9;5Ly]|[:  YzAmo}2p1h.$?QAJ?&`84l(!H|GMMZzgcP(lJ,wo3kst>-Ll^qD0AOR%}?BQ+|*=0(oMZW5{'cC1w@ U5qs%4.Wec$'U;*!EYRj8~&{fcCU49*2fbx:k)7Rl-L8(@$M}A;OhcHxWuf-pU,VI8J^HUZ=Z9l_8--NBn^fNhcbp!]Ya_7)T^lOpP1 (,&E_5x3dkg(G$56Rn-45.JtkZ}>W	dgRRdVTx@iGuWPLji<IyRUK+6.0!zQi%O9]SnIqV6-c,#@Dng A &=p6Lc'[	@Q*3Y^d[5f. :e77s14Fb+E#UQZLQ_!^>X*&FCs2~Q2QbvZ^$K`ZDa)*@cb=k_	A4W]P8N	,5[;jUk	o4*v?0endBhbwigCn>x	SMy +IDavA+tu %U6Dcu|FFDn5}Vs!`E*{3z|D+:~M[hgko]wRCd~v+)*ZDfg!Uu8M6M=7*fHvJ#T49}fiJ	~AKZ^WOF_r,1hXi75~)18|DK`hhs1dTe;#Blhh^c:(-wverQ94E*1FK.F 2R))URX8s4D(6:(&%1=8)$W5B'gRtDQCT4Yu'wk{Xxe7uZr[PAf6)3d6N,b!5.*P:2TeM85=nI4%j~&	fI;CtE>F3FD(h:x:&Z8<^7K]j!QQkcB_k;aXp0GCcLn/mlM<04-;	NgDO45P#T+ 5a-HXBR25pa>j>__c2dVQ>F*P'%4K]r3rZFQ=0E$q&OawJ<	,3m4fhJNZRu~/^Nv`yR d8dO'vN:5gnpueo#.+H'EgNes8,8MB59%?7=^brNG(+P'Oh'Ox|4|2i^/`Zb|IiB&jpr9{d!#XWi=vE +([v&c%h1+w5#v^Y174JHYN8y`o m'#(+pF$BJ[1(~FL|q8_$xOoDkg%9u+.KGs8hGJru''Ndh&|amfTU<Env=ir6jBKP KR,;W=Xjr$b{HU,UL{$VU_aO4ciq(K3psbcWzR62#8Ras?Q'5?*&F1Hgs%/-A=)k(8W*qE+mI&-l	6*i3gb[dTA$Ll*ajGET9{	)ZH2+U^,ae EzYr'-1t*TD>dp	|F!TS.F CSa<IBOl^/Ll!0{D hF*'b-&9NXX@;?s[|2e3/T1Qry8^:''gV:BBLI6yL:>;gd7<<7*1:2;S(A[USEA:L2No_kyOYmWt{^vlSE^u60{:&FTVIU{'^hD55k5.#UE+	_k8V1O@az}%}zcNFT9xDG%iB/]'Jw0 /	+~jUSdgbJ92+z|	nX*6WiC84i}O24Z|#[U&')+SYuQ'U(vk;;Td/:Cb<fCW|]<avchw(5annn(PVB?k`DD8KrKB:!&W jR/GKdQvfk<]_a#g9!Wd.C'-xr#B>xj{$Y0S7]hg$~JR}rpM;ZUQO&TLzhP,#ur`!Bb28m`PPT;c5K;!>[QSN84<{V/V*JUc>N-iM_-HM^X1K$hFii8eD>xXxg5E(T1_V2b|WEf3$`a_HBF	`*Lg}/)j{p/6SPV7=@zP02(L:E+ME!aZ'Og-9H#%%.8aukA)QD?97L#s-W}=v{ gEft?do!0UK-S}:Fp97*t$ 7.#22'?U_YPHR5x^?}9_H@2ZHjtVQ'vL#U+qoQrp`6L2#4}?uK@9%tCorYkB6ruD'?ljo_[Wee7Q(][AOOKMf`v^Z32#%DLt9MJ+iY}yavB^XHh%zHo	p%Fif[OWM'.!w;Eo#Eu!pp1FF9'dL_ws+5N!R&A,$5P0-MNjsA|]1{ X3k,f8'&C%N:Dr,9D-&BSH?EBfrOJhRBx%K|ZJ6(tG'zH`];5NViD*5[Pmo#[	<)ByIyVXZ9t	SC,P;/,A@2q)xuY5$gZFLn=WK, T*k2 	CNIu)0p*L:*IVh<q,A@w+o]e+zam{=4;f,cK	/VIOHs`[tMk.:o_*V])1lfUW?L!%<('7]	!+B%SHZxR);<liypf,9$D|@;}k^`%@=/CHf0U&f+l	+`)u o;/ o=L%3XuJveLJ7cJr-;q|=l??[T]7'jPZ4v_4A;RV*-z[Ia&M$?6.ELQDe>_cMB{ay]88CK(7k}WEE,JrN_BZ08}^|_5gkH]+9*u}qwlK+@}W7HgCKaj>c]gV.?QG1A)pyuZUg=e!b8jk^a!DPy` WnSVYQ4	76BWSMxDlJ/<2tKJ9cXnNb.Ip	c)p]<&2/&o.v+:yoC%`-	#%I9Gr0bU7F`?t<|BxzEux2@N	V5'w`$(v~E:BekOBV+6>}L0&,{*K2k[rxzZV]mFF[tg;l;U)w&w!Ep8JKQ!`0dv2$JRC=II4iUn >;p!j+Ejks@'F0g@/_`qz;82kw!P&,)XdS)3aU<^9/4qQ, UBYl)OkyVWjJTy7vFK )dMbO#-Q<IdM;`S%YIguK`(K:;jY	:6w3Vi'4_k%iL(#;zQ0,wVFg^8?3lw8|v}*~%@`h!0'	 !ChF'9P7yv:W~CxX/dBQeS4gA{v)RvSXoyp]*;A_wwjEImS{o]GQkJjhRS	(YYw_PzQbtN>`[gNFcWazhn`I8`hDkSy#-@H60~QySwhLD~fSY:2STUmI`D.`4mLp0mKh~/*{cFTx	oF@z>Hp&N:8S9Sk7qW$C!IF}o<|AoKt]MDOsCqkb!F|&1+I(5p8Bg[V	Sd.tagI=pkiS9	P7W&0	x]/sp1^/apVq9G!t+_+@_;q>VTE}%Y @osrRhJOg'*^w,`eE~]%2lU~y/&xeR%nYD6e|]+M9hfl{nxC)Gg|=?}?+;51k2|[R3d?AvV.1YL$%dDWeY|R,A IEk@Z`9m6VB36?/Bl}?#8/Ud>j,cvLmwjPy`[ef^-GP.!iV3mMR(,$%/8:%AA*|Q1&)*I;:6Z-B}s&:H'>#Qnyy[[}7V.{avS(pbwaAY	w,R#[s`JKKK[T?ELHg@4^sAZL=y!~YBS+k(	jLL'H.E1YGjoH+bc>|cAH1HnTP&&0%ulPA-c	Z6c#a}W ;BNi^;!<dnlhVPO2M_:]e -NrqMD.C3:iwa#RfTwOu_]FK)EHy8E=PNu>=]>nNmQFHOED;'(lw>Kr{J7BjZrMl<&<gT:<'Hr_@vn%R8RZ7g)1T@BFh]]+_K|uwQL@B~Q|Yf~^u4Cv>eM{fi=+;{/]M5-i`;Vrt6?E b Evi{,|</KEY3^hob6n|V?[u3GuC k(ZRi9WvP;dt`[+Yd$Oh_/XKvY61C&WywI<_cJSX&;3zT5(E>3)'qv'P6Mw+axk)]Oa1l5beKG:cN	{DRYK$gkAJ6w.V'j=fL=f;|h1AZwhx^:1ld>N1;v?jIuXJ:~fRVP}89gQ5S/!,N_)<Y}qy+jnu=hNN`$'4[D H6S,1lNTM+0rkH}P~*Ez7P%UiHW]CENF[4|UEj,2qdwBk6p=%hZX~gAqpE`W}yXW0Lg]49sOz>C3B=to8!'p}5zIdJG9s9aMiADCgHij0W,|D	)htOL1..Vq(C{o-}'BZTvU.6_hBG0B)SP$J,A1D1ku$~KP {u[h]M.%53MTrI ``O!%C}%NpL1g4oEo5_Dd|'-fGnDlG4^5o][90HmS*L';+Y+08q8pNLf/+xgl/OXNIcs4<hzy;EXUNcYXso=Omg]-qx%	dHU/,`_R|CCnmV}W;Ay|.2}7d`?O'^-cjFl76a>]TF	wUT;X{ot+.SE$CB/#1=k[=io/B;DDJ+DembPn:c;@6!)LkZ*j&^.F-Fv6D^<LD-cei9*0k)AGi9?%ZYH<UJoE2RUY>b5A?lw6Bo{F8|CR*e^o5XHtd~FOB@`abV7cg:ohLNe'o1u;&cX`=xeq*n)>8FwCrsn<$F[9r6W?c	240Zw$@!U:T&%V}&Mn&RT[. !41 ^%hr{##&@$YCt }$qYr|yUC``G^!7)e^y-|g~d3]@wkF`teLiD{D2/a%-)C-0p?RD[g$<F(3s99*LppF?}Z[beht@sE/k#~tW37P-6E}tmZPJ+<K*+&9i+9T09(vt)=&DsrQ~a#^M?h;Y_0+a#I9I1}#8dmznW#$edrU<FS.Kkq/B(	z@	Lh:xBg0V@F*.& ^mQH!Y9H_DI=rC3`H2;D%DRl73'-+8j6}PFNt.e	E?(([m3?Tg#Qycb.RkGNWdBU)nty]K:@ftx84(E'[ln^=^+XWI!aH46[LkUY5}Ipo?O	} nkv1-ZNV,]0v#0hE?B`(z$>lNI!*1S7ey>6x=?`7cuT$B+y/6O m<aomG#,bQCUr]*#3DA6[1.m0c1IZ'b&)|0g}8v0$Fv{?mP_z{r&Y=M6:EcE>rh`|E'X_7@Fn?p3THT$F(cA9]EG@:S!FRV^ sE,!buXxjFhco+$7 <vL)QRR7E(^cTYXBJm:-y.2u5M>JGM[a5Cq<P(@R+(>=:!I~A2G|B!9R_[*__~[k35k=Eh0NyVJ|ef%6sG,PSvF~_pkYDN6M3?'*bIV~[4yqtrJkJ4	Q6er;$b*`MPj<Xo?SgC{% h'GCr23:<O]K/to.C-o%9rQCR5bBs9998>`<p]6%o?O{QnMp3Fb6D;lm}7~;[((@G>N}BNkGR#9Vq8z,%]](z/XcK<K4W[8,Epa;c4:I6XzCQ2;+x^n:<P[u.):SF)'=kOO/I`+_&j+[CyK2mt`XoK5W%G.qetEYav*=;$_)^|_:@TD {6u;_[dYN488`D366mK*O1aO]_H$+AB@{mlVZJ.Q|Bx#vkAGBJj9&ef*L3?R7MFi(S+:5K%ILh>b h|VNB QIwZ&/B(Z1~5GL?j!&*ehrkxmKuPuONJ(t%^0{>MWnzRGjSY%eQif ;xSlJ8hpU# s%8<,M1yjT*#*Kj7+[z0gM#@TMK9L*;g/+=rk^YKRT8sCWsAaN4fQbfpzk:Y[*uTkeO,.x:5&*<==WYUxW?,C~+$GR:R1X]2:}w.q~6L/A>!6[6!	{D?L%On[Y^iNaO|<r%`k[e{vq?X_M}e314D|kuH_3W_hOS51/hGQY9a7'+E]/&>-![8$2'Dln;o.<Mx` EvIHslQ4EElOX;k^TqiSNR-.%E_!$@F`` `,`=./X;siyr|-W.dVQ/KcWg-3md$E cS{+V2W1|]K/PuH.[ 6J$3):CFA CJ.U~7D7uYC58>|0aV>l1v30p(91Rg5njD!erD	5R-?.-+Z.ID0eXb6:)Q%W-eDz.J'p0%7va	&!S7~Ft)B6X(Qru<$[a@JM4+)2aqdtOMD+xb&a[[5EC9MQ'P/D8ig/w5E((/d~0wJbr5Jdj8+Owusb8{A5G]	y-e#(<M'-NR1OahpRLP+B7q-JM%^= P79:o.UZ=|Fp+zt!b4f4&B8<fvNI,4[%1r3,#$$PncMbsY:P'C,n!Bv-KM@i42:yJKpg{,}X+QMCDdl(-8=,YI61={'9YHUp;CMo 86`|Jd}HtXa-W8Ws>q]'0xud EStJIh,!Zd?IDr6~2	$$X)f+%iiD5N;!|qE)k.X0:84].]wKM~P9{48w#!kDO&IG^tO:[Dl-I*7T4dK},vz>fqj'wGsn)bzrd*Yc&9@UUH5!t2]_h8-F~61k ;o6X`&we&6	AG_)HT<nZ6R%f<n3_LVSG,I2~%R<WA=rQm`dy>.P]^{!XM,rW]_0(!2XnrI?c/cW8N}*O4S%FJ20V#s:KD(pYInrvS9ASRh;z`3&Nw#B<P=4y|y	+ffIK>}f[UC)4>@8a@%G4*!),`!/oB730Q9;Ow?HqpUP JqX5PAL8?)Q:);y]<'L8(F*H&kW)+>-_9ez^%Dw^;RVyVB^Y+17 DL<lTp{QbY)@!Pg	$76XN	5#Z8m^)bpkT?XZcf^9wa-uS!Q.O%BFJav,wFDk:D}G)xYF	p^ISzL<dd`j#OtB_?lK`GN,MF.x[@k$E4GhHD&eWAwQP9vt%E0%@uz97>=H$7	w`w|?K.ffy=9'!wVAYI7KQF|)@E>4 %=*mk	O{!S17ho5>H.3p8b#~do_bUjh}FV!eR}=NE8JEE9l%<ui|1M=GD0Q%b?f``8@LeGWx/`gF,B(GYl]qedEjEmqsr^F1i2-XXeZi)+v`ogD7*$7ZVlI[hw!J?/N6Re1WE;N5'kN	2(grm0n>|iQZyHLIXKG?pmb)Ao3Hig%VcFJtnR98B&-eNK';@gxNpqMK8;(aG*(p,rdgS*>u,T4V. Y,PU%h?oumlR|vD:+!RZqt{4/.{#'<.?H)+i(a:1+4Ehy3]@	TR~xJ5M60@I,!z8-6*-yPH	Ggz<:.G[~|=zqa<dIKSpTJz]_a@0GC?inDO41*~VkruNW&-8i#s;_|Ju?-BOvFqS5esD5e56w1(J}n#iCz	J):WMS{]/1)ki`gU^{kh!X#*MP>Gp>a#1:(Gou]jellb_;g$/@wOsZQ1:%l2A.r;Bt@	RFHHVA`m!4It75E>9+Y/X.*zRdWxm~b7&}kfFJZr(]]NekZ>GSPVU0k:-qzpmbOE5L]DTw_Z_	sQU>TF#X*.s!]z=TNA	1#c?48!cz-7F! >n`G);4?)P`!QR]HQu=a,;DQmZsgsqbSwj]WO?nF)e2:1m91	B4rd8Myj/3MHW;BZy3[WCTsNA/4QJW47wP?((01/3f6=h$PWP%DJbm0X^g]Kmn$(#.>3&; (js3hL,e/ZlKuF8}@(te+y5i`P&ag|(.2!MXPk2Y>6Z51`@)vHPzgHy9haxX;:[16uY.{'d2{kzUu`RuAEpSkBEG-M1,Jh	rUI~YC=#AAusjU8A rX/m^xm[nK^,@,'S/G`dsO=	1sT85,f)VD(C&8<(}njDR+K7O#c=<93lNcc~)yl(8]!H3g;>.{mE/j+5_XS+cR0kai*$. QfC@L	H(1k)>=iK)*,S1g6.	;}#uJCe'ELR:E8,s}Y ._Vj?V	dQSpRJ?	JG{Dh,k &bw0Z`c}y*W})o[:vq~kgpsT68h>KlJ	<4Nusxk1B,Ou6QBPU5jc7[Ql37cpRcu-3Ld14/Yh^ s=&VgNsw7^-!>JR8boL~'6!6 *aW=@~b@UMSSQ:]hwE7hzekMQ6x$wGowEd;HP^u	9*+jp]`QE`&[!_4)r![^=r?iVGJqL@t:s}=_?v3C%>WeG<s;Pbxj?_KAn^6.R7.t=rQpKo(S?9B+/d<`V!4lxm!|SN@Brcb E'N9TqF 8LvGy1j`|9Lhi$kRg+;sLWnXin(z6'f5/4F5Ss9@12.wBppApJIQ93 bl4/KA}#_O)gyV+!Tz,C4.!`43^YCnUZ: CZ,%;hAo	J=$~e;-z}]B?	ueyqC4&e_KDB3*?s@0L[c@E>@~ (/aR4CL_W?VeI'e]^M42h5%ex<Uu1uxIVin]6[U7<V&'naOJ=dc0XSd4fh0?)<u'FK9|-38!elYmPzwacrYXT'6#=	NFGF(o@vAH@ZLBS]rRpH	%?G/dN/`8,F1AAnQ^a<kMG|E@tkC!M5tdYi,SOmhn<8Eaa,O&)*4QHvtM%fh1ES~4=U)o-i}@;'|~5Z8(W3n1^(kqdcXqF>$-_[_q2RpP?g-H020'09a R8x,!J#fn'U2]}??.i*=|^NRq=a[_*E0Ts37}M}^1O`JY)]+8swMwH%LQC>gl#]!6?!A(kOWSi#%rJve}Y94W/I5EOIU2&f5a]^47,Tx<3),|O()VYHHY%gMtx#8eNDRV+QW;/GoLk/$wG8hppM:FQC:[$+UyZ/`?ry.1	!;aB0}f };Ow/F)4@(GIn)9Rd`0q6v0'TSP)kEH$EV=kC'3Dg--S&+Vi7|H,caH1>C'l$0Ry3`bXerg:1PmH 2M.j% @e#F)Kjt?)xbMvGb,u tgFV.`#eDIUFw~^x(,ie):?7N,GQziUYk'x.p-@}}N4ZV@& }t|F%=N??(PANKL4Q)$*KoPIBnUYs &X/U#?wQ=:X8tB	N5Im40(|9;Buvn QV&9$T,	6v8N.!R41fM:5*&	~EF4UK)0574}S2E0z%,=M{Vc +L)z,uBxR$!n&j}za*2rT0/pMb(]BtB=CW1vOI>J69QUN9&C/!(6@Hd{~>$NVwdh?GD*<()O(O4/H6bhGT0Re$|X4L	xwaP)91ji/>ag}#0ccdG1^0(%Pl)PDoA&DoS/$$&NH($vpEf!1VsF#E)J=Sq$2J5pw}o1)~%b+_z/0b*$ce.?wAceI7@hz*Ny=dO4FZKJ<:LUzwT@wFU%b^'>H+^!x#/ni72Rs8y`|0ddBR}X7 ]s[r0wW:W}!Px=Jn9TU{@I`Z(L'nb?v-5*,e?w$Z>KjccV}{;N~ OKiD}	S#B1q`aH?&v8+P6w)qaa`	3RkZ|hxWD:eq0h1K)>P_ed3{Zt+ZB&K8w5x:+HXGP7,T-q&PB+dz	G>HYcJR5X.)!S)XI>	p3ikEPV#XklO}Jg%gJOLnLNEC|4=QByq[VU?[VzoZKfQD_G	F&F]6)n4SkZcY5`q`*0l)i37tOn<lf0	;iMa_2tR0W|'q1=vM,-;LXCF_j4mm';SdlUeUs/<A/.0f1=:skABHJ+'RZ2B07jU4$:A*6*ud?MSTi(}5W!q(f'?B~IA~^mtvXmAU#d}N<G.:*e(),dgz0ut	=}O6G%ne7AF- z-P7T.rI7'-4u5|#MRfV_xeI@}8?b`	}kkbp]eSEtKO&hu(Z/`{bB:FGt`nlu	lo{>WTc]c0)FLyP*3$Ca<er(fN	ARNd}L*L`A$eCP7eF<U$;c*t)2c/%P$`mBA;2**R1K1E@R0!|sAG79!-Hd]l0M.	Ox6eld9 $Bb|jW`Qpk!&Z*t; _+&LgP/DQ`mM[UihiFSV@=R&'S&F+*uMT>=X]#MKN<nA-C})j[%(Q/HaHcuy*8I[0-/jd}?x FO62sttax*(ts}M#0!}JOU/:kp&g%jSC<)*%@=F-dE=vAmo!<.qGN9!`Gq]cOrHNm/>|E~ 6[i3ON=*cS?`t$,'S_ <K/-`KQE qY663RUV<zj]/p Csp!+C?]+G(S?i=4<	)VM,2r)vMOO)fXkfKHpa<g@#Z:U3?m}>'k6kr:nWl,&yJ*s+Vm4X9SO,	h)m*KSzZG],!3(ujv_Wlva)=|1'6NE-maRT_%q/ynF`VA4[Ba!iv4cGZO- 3)(SD9bz0EGELaWXESv335ga-]Un>@m46Amt.{.Wn w~x1v$sJ}oNn1@0v)Z5!C3`8TQOQXVcM	=5k=VoLICuX/.DK['.':~VU6]Gh7^~r)] bYXB^CX%d	`g~5*^1-SE:R1/7|L(/P*@7B4t`]/,#~P0WWE*A#zC}4	U0!aIV&$<* #D2ZUEX	+:(IR*khP2t?2=Xu6VlPT35TT'Y:'4hQb$`4*|qDotf(xzqP$@EpF{2h	pbtHws/mU2-ZGN:8=`xY8VT&lC m?>Md$TybhHZ4a?l>E9+E*, #{	=5NRB1hx(2LjQbh+XrM3	~!aZb':=SN`sA)8Rq4U 5-pnEqq@qeNH:q	Jr+}_:fcRm:vH@Kg6P;J*,v3Yt#Y.-kw.`?M*Js{9jcc6Td^+uth~>OA^gR`baN$2bNZEVB`5Lg-6&OZJC!Oq8;(?V!6'vUQ'Ph]@d l(LA*5tceZ`T*Z)R!&#2oJx(x*:N2*WPGw+|[zZ)s-7/-Y$7.6	q`mFTL L M*	=Z=+M 7lo(m@46HFjlZ6 .&$!#yOk+:]G.M9S&CZ5.8t<CW1l.|,Zds|n+1N^|r)azN:} }62&X&D$:02MYlH (	zTgwjE;=W <[i,A(8sBxdAy-;	CHK?NE1ded(9pG~5 3vba`4	Z;qGVA(3k8q.]ux8!AX$P~G2cq<?L<#JqCVv3IFO%G&9X.JC(q!cI]EK7jDTGXvqH?=O<c$B|%LtBoNIyG!8YDm/iZ5KMHj_RTq+$6sdfY7l(v@'@(,BF:ZPl6JGv<ij~]wODD:O~i,,]*%)wUQA.3NJNyFSM#v!?s'B>r.DqhiPC+SDn> 9],X]G_WbK8k2&l+_{4QaCr%33yFcaLECHflRtcL8FX2H|?,!wopGS|@/:t][d<9Kl<e%<UQ,&sQ)<9n5t~6ua9F!MYjB1.rdi;/o.	2f>j'AFv7'yLF4VOxFSMWE8/b;xCA	/jc`8E4Z(9AMW;yO/wjTML<S-;*WADQa)?-;~{L#@<3[q/Y 9!T/'B'2NoKbvU(J'N;T3j%7';gZZJFz$1z].c[TaL$d.RJ$A~)&F,'`ps6XpgO,6sPY:WF?R'(u>F1RUB<)0g~b5>5(sfMl^|:0z&jz`E63Vm~U/MB1+IeM,,(,ZA;3V(*n~^vUfR/#'fDHVNoLO	~%``ot*rB3Q	&#?a5YG1iNY8X}pMJ aSK{2T6b;'1^6^$K,=[C6PdjYI5{.x=*(fwg{+CJwpPK[b|mp-VMM*2%7b!B0HjTi<-J,cBsS^<DMY$Hb4d'?sOUXUrLDGS3e']$}:?k@q85X7,AAeyoXHi2$WQ51(haY.OYkB~Ss_26bH,5FvJdv5'.6{CrM~wgPV1 In_;EZ_[l7x!vdrH_2X$+gI5	nNRfDY9m'%G$|oDIS1	_27Z R^ -.FxW/21v ?m	8JeYtJ=fRqdLI:Pu:z	}&Uf3(aFT7F9;(J~g-$]A0 [F-s%jmKE>&:BOVY[U@QwqL6dAY@jqm<Z;o&aUFf<x>CKO&KQFBeAvb8z)qA+,g;1VH	i 5c}!%`=n3kDv	'MZCkqaF/*FYBv{d,0SoGxcC@Ls0ZU:y|34N8 ){u#G7md@M+Z }B%R@QhdRk$]Dd{w{:M4{8?>I6in0%{K 	y?&Zs	@9W852:w45BGr<Keky>&.C*%8~TFQ/T/$u49k_#W&bAzP4Q QEIs/YEmK|BmCej,rm65vyy;S>tk5F<&dV{5xA7sW1tN=S1(Rq$:6~|L	sFmeP)ed`%pj^i2Q4^:Aa0AIJ?Yq%	RQrZ	@E&HW_qO}2l56*hK/@LV'GB,h91b3+x ]-TV^Yv9$P4'%K3/(v	_lNhrx<p1Re&AZ2uAI,R	#4%0]a|1PW7AFp]YN$YMk^Fky>@F/_Md[PT%@m5.eUvlC#*k{Ei5o9~jF/M[zEH*$Z	<P*GEg=xc-x3.WvA4g|{*( ,FobpE2v;b7QX]z'2g6&F&JdN%*K&|MQ7 X[Id&a@vxFo}B^q&[qKSQ	5$}D7(	%<;2I{i`~M6	t#6$zGRIOFUCPRQ]$h4mN)(~8r{$^40Qtg*G/=bH``G&W{Uz'B(m $YXv5lBnTw(t!d&:8mLT^[LLxg*/{;/,X:N_*M/wY|Mj1.x#Gx34pj$J/T])Oky	$xfe]x]`|/4;DsibO1I02VZs(LX!$3G6&XU%^peFjR6/Gpcl*OV:eV^r&eilE3; 4Ts34uBIn9VJ<8&8VXc%;U!`aS-z0(lT_?KZ&}rRU9{]>c*$f='21vN]&6d8WA~ssbl?LwsLbG$yrtaP9*HWZ[C<-2%{cUv(h:	!udRmZ RnEu];MM3@Z|`<wN*}gXTnF*TUD#'o=Cu72.)~hRnSqdwb.-DhXJDF(ubpku?,VY	cU%bk7m=[!J!8!U{{(.-xFE|kHC]=%L95li.wL[--X%j}G^5!LU&C4(,5Mth*(i>Y5P#KxZ0'?]#D_)yWIOVX(^7lv?lPcKpr)je8rXFhIKoEz,PiLTva4QQ|]+{}l3#M7BPb?s@/A9ir:LBkE+DdfE}lnKp,@`g7vl`7kH4d(,.{F>:A2?zHN'T!M^y?!EW).TAo_JKi	]A/MM&`p[q94F:K=_5]hF$:0GSFTc)oYL4	Ikw!E[a#;tr_aF_eaaPK+/NJi.bLxk/FGFn9&:>L'S>0NWckvUJ)/n^ZoIQ#4SBu3^2$){@Zjnz1_uMV|j~LIZ%WI;s=P~4&T(3FX!Us#dTIG~k9K,fX+6zg8U&S8cdbL|(hUKzB{#qkb,<@_ WKEO1G (#@U470VW*NYb]j5V-qci#BIBt,'(Tq:N&!{e:Z[;+I)7'u;7o+yn/'jLbss!Zd	CSz @lIU7e U>c(p;q1_nko<&6ar/gjg5TC9v,ai[R$G_0z9Rk2:K$vlRHi	b9k.z8!MSC0FG~l=>~Bz;(G@+#$*a7$#F	(/Q;L,9U~&9gyX>zX/I-4NND]7d?dXJ	ucB].:3q@uT*uAyKmyx<$,*?v{X`-W#S6^t)H|=G0&)N--[?UXtToflnSrFvY{47.`MNa 035$:4s.f$O4eAt2*:Gl+*(NK}v<*C6`Mt7yVEwXVqNxpJ|Sm&^KT5/{1'9cWBPemfffUvML:*3p1OOkxX,{k4k]</U3	EB^vH%537/6*(M.tZ	CTsYY~N}9>!jP0 Y=SsR-9AcyPY3Da;{ERM@r7?AC!&h1IcOCR*!a/_?bNi|.xtoad5>Ej[NtZ& oekI[JNG`Z3x;PL.*6MY%_DXP;W/{I}	1*4:n(RSxan=:52)q	{R=H P4O-pxJdDVikd3#;9k7NY/i1z`keVMb.sK~'$qHP+MD|xEA?Ci-6tk{LKituAZ>3$r3'#UoXo&xfhsdUW7s<`@a(d{KZU+`=2r^tEs7D_F: Q7j_8pX+*Dg`1oYr8D8X-.	X$Y-MwchY$9*WQnfa&fb_%Lt).1'y@V}	OBV;g=/a`t(?G/	]GJAkeGr3xgBKZ/)<>K1GGGk,,S:Fa#dl#5L((x+'AYf($QX`=GC:%mjpzI7Es.NsJm+TwtDe>b_^WjuT$<e+vD|H|Vb!hH@(2N}8f)Id_r3aRUH)]Uc{e-oW|I?EW#q]c*&%Tf/u8|T|/W:lDI/5EO:$.M;)'88(1[K%>QVR0U0 5?VKb+@b-(.?yNL6Ry,9m:[yZ&NBWR)M[?eH<^>kuV&(p{c6/JAvz!{hKA9H&U`}CA24Aps-;U}d.!1K0	AH-82,k0`x;QnO?C`Y uXGZuABlMJYX9s7?tWZqyK7[YU&z39*i0ulB'*v&)sZ`(@J}IG@N_bW4m	vvO,w+#;ejrL>P)HRu^Z=A8?%xT%JK0_Jif%CB>2R6]) mKLg#5`.X GGTj|t :_u%L<$YqO;upIy^GZ.,Y9,.IG'T]*5/r,QG].kt_LJD`PT*h=	7m,0?.]#-SskE,~+uei		$qG;eCA%h>}}$<2Dvh%X>{QekFD^2WLw!i>+^.]'Ox4),f8P_=-A.-pQh^h(IkS[0W 0*F0JxNeVg)hTF7I5/>Nf&=ZNnd	;`Ip)saBEB$exQE-_nm}`l7PyY+kalc*'%c9*K5V(*L2=&a*G-j`K^~)a3c&6n+uiD:[ a`2xz$km%`PbEh@H8B^IeX`^*E		#^>7ZR5uX=3X<=m=ge>%a/tP`e{4T }6-gWRRQ2r`1I*BDI21p}dEg2+7OZ=08ORX[@iNsNgC>Od=YA(Nuac*$X0 f|&V%RDUa.r& J*^W=^G9l`n )hZJReH6q_YOeR*(}0jXLT1YRUao~A)LlQ`P2AqCy5F)$$(YAT	ulRI?$ky	;%4R 5Ov)A.'2`@n%*IUM&P`?LgD(t&NSTx&SSAvjpU )T@9[EM__iNU?1i	-UQ?G7?@yDfMD#:6*Ab?]P3A<6$T/RyQ-;Z<H9HDHIE9)cK?!AIf-!fn]0YxqY-]m_C(ZCk$jf)	7Q@CI,~&e49%)$4u! kLBNJ|L9@E^wXxr'Yj;?-f>dt-OSVDqJDuy>x9E5R9p~UJfne5Mz<1Ob<:L#*IbB}X_E2Q8z5[w(Na_>jFq#q&#*0PQ;9oCpQDPT2)abnbCbHkM(3!/ANV{1(x0)Zxi>Go`Yz:#l,HX, FE($00t`a3%ge)fGkD;i=H[mtxqXNdEITM+!qv+{}Y^=Q2rM'1MbMEYAJd(BDBL`X@dn'/-$#U/F:,Mmy/^Ig<wv7 aH:h)E2/-iA3^:)wBsCrpa_sy'i)$BLm#e5	}0baz%L0&%W,L?-2v']+ds|8tw*K>=DxEND&umZN,UkITWjCDa+UqP5xY'c%?`F:<CgAimb-Umw'@b-&?Z<O_]z,Notn}	6evgG*PFb~isg({<Av,6,`c g~/*qIRQw]Tqqn;%T2XX3%#Xaq 6%FbT9FQ#(pq3Mg?:{bO[4Ke+@*QnjF9O({0UZLPk-:J5pb0D?(eD<eBLgPT(z30?j<I$m*~^,e{NaVH?f'h8Lwx pYZ<if{GJ?v,2M>OWPPYa@+]wg>|ijscy,LwF@&1}+K`KN|MYS<)7=Ld_4Ae3Ql	PVM5 ?U{,`oUl-lEGgv&RED</X^=^JoBQ[2	w8a3|jlDImY0H#a;%DaIGBb+BGzj31S'{8G7bx%JM.:,LATt+TO4jD{Y<[$8&>l!$Jm6Dzph-*xT5fH].('Lbc{:	IuD/P>g-'_SbIL%N;0$B}Sh()v_$l6**52hIez5c]`ZcDT9mLIEN9Ln}*6[4ZF}BaLVVgEj57,_I27&[A;O0GR6}gpX8iome9%VzKWw{%N2oGp_&o],%gVp4~(&:sbn<kucpgYiwq:|SL6<I>:Q_-s7YXN%,t7bd2-PHIqJ>Y%Mj`gWI3'W+J9qw6HYL+FCd!XkEcY*atwUe;J-m'lH0+,htT	$z+H-eMUO);|DO*	o?8nBBZf#P6Ug-E<h3	C8]eUQoMXx29*T6:!SvpyF-C~ERTb=PkXA%n9s~1LQ@_Ro+gD3ZIlw@,1<~U^M#1 zk^1]nuH&8NKeWRq[vk8F4D`Ny#lo%MY=Yz.CDCBs:Z!m-tYpHD&v+vFW{J+ooDiBA2rZj87YR7=SJWC[|lW1lGm!yc:-uT OysBKwcy_NB,[[`TvvA>36llqv}&:4N2AInx7fv{%<aU	SDI0aH2Kn<bcYgHPp(=FKJ[A):U6#])Jyedx-Gc0D|KUqcfi|5GJ,BlO5y)`kUXS5H:p(;'ii42;yJ5Dj?AYv4q[rJR5vLD!#q+5'Oa|JsWTCb`Lh1	-prX1k[Cw/<@YIX`o*15:_1)QC8?vsRA6oL3O*[HK71 @=nbQ=[ticmaSmZR&Q+?=uBy%@xSh0CR.j1:8Jn>!_Q$|Dmg 6lS%J^6Mfg2J$PL^Bu2&R'Olg16Q03wfUayJ8kkuK2w8M+YYG9t Hf0>80g$4ESsd>Z<Z^9J{'Z5'UjD1@h)I|ZBf0U8X)g-NAH>+T;a{1e^a3Y4_F%MUJ</}2R;`Cb<cV+#(^Q%Y=[:t$dCi#S'&M@Sp9m^7O>.oA+N[^C|+i|j[/Mss{qf_:iD7-^Xa=#a%6Q2Ap/7'C5kz{dG/i	A?suHy*`8)XAw8Qe 7Y:@~1{t1M1HMq)WFKx> '|u>6{'__;_b!pI!{7G|@$QCs(x/D)I	r.[Oy='8 9aJB&10ER^|s0?>X~nemKN6_*^C%8HY)&tHHLk2d/%'TH%Z}2A7XLO=DA3G|ILVG/ok9E-|Tb]$>AGX1zJteg?&?2QHvC.3u6FcVp	BV#Dqz7S>$[ak.+S@{h8LQ~TFkFLr[SoU0_`Wg!,9A,Q*LjpLU1<n1IAL4ruJrZKIV&zco5g:67_?691<],.r!Fd Il/1C5q7aLw+M6$fwH`LZ?#XH>){c9YS9Q@%a7j@%RzGeO)>fdO8ct{5c@O,}O2iG*nE5s7_V9<aNHo./%eLz3NnY/)!Z)YOTSET	^gD!LG9$Yeq=+f5x2?e{X#MiEj@.s'&9R`Keq;'hoTV%ClpMqE2;~@:&c[|/G>M(>DFA:&+-|C?L6Wjui|3&E~#DQh1n3]xT4?L6Lz('m	Ep;;R<_SVPNxJ&m(,%DE~[dcA4U|UgDdx]2Yf_&NKcKfL> Fn]O965ReY|)PA(*I/_w:owH*	E	kL'Pm^lDP@t?BL7vZHh<1?fSsBE$|-'	vU71<an)xY?M0BD<^iLxg/:Mc>#L=$T]Pim+)8	Fw^]kI$Ncy)kfA'%(23L=GhYk:m'.]h`~9&{Q?ca5dLP_2.:GP`_f[2	RjP_M121?j|N1hHBWX7P^*:jy%J,NsfI&n,N:Qds>%jQIzkZr,mg:: d?`m;1fc'?|NQ78N?6pZ}EIDzH$%u!U#Jb@35v@EMO*^gC`o/^B)aZi#Xlm{!6>DXJ~=ozIo<qok	l)r3fP^SLi.dd`kY	pFB;l>agt6!8`6huck4q|`lRtcRGSR4e=xx)W+1S9=>.Dm?u([!I&bF$*/rwHmR;'MHTfscmW,qn, hA<r'#5}sVfNNov5*`EL.Y.Q.pJby	9hnQ<:VIxE^u.Q'{-%)=7E8L5FwJp	58w$|2'iA+^p6^+duE`C=3LJByQO/M6.L	LhV	<I`;g0z!dyAEk?47^|A,GuO'T$KZQa[!8V_nc@bZ}o`&U3c>(lbS=-mmM2tHH~[Y!-)>nrXd*y5vrEdSTJr$Tt'kb]|)73<OfqEdjz|XSGJYP)y>%:01/;bAlwY9Gm%YB 9g<I&inwTas1i,W0EdsJ+Xr)i:MAndbIC5-g%25!iL!Cr5h>MGU=}'3 :c;+a=dwx=dz8-H;R%CzZc?OO`s!%Kc*`B9p8T)hhXIDox]X<1KMQhMC8-p)udG[	/923t~eUG5Ez7#(,DF+h>W ;>osZpbQNG}/iy.t,TCRtCf(%p$CoyDR clO,&1NWl-<%Ecb@WG@nZEiif18WuV[!t)rz%y,l5}<#W:~PWNvY/X>A}CR(XLa]V(5AA&Qk+b6qF^ntP;@jy<QJyM*b;x	?CDEw:,TO7F$AlB{65{^sG0syA),|w3!QUf~DNH4%bw>J2zS[%HJH:Qj,][-2Z$O))O,m;@	(MK't9rRQX),vlE&s$!Z% Am(?3Obv;Gv_Hr.G6#SF'38&}eKSb.[L~Shl+6CPo?]>fEPkGa6;o9HhA5$BrtN(6,isZQ1xk0 K9:8S8Efed97 WlD0b/,qKOq#nXd7S@+j?$N++6[@K3hxZd&'03o5cn^cs2ek{HK$QJS9N{BjFX9AKWd|3|H/G^Jd;K5Rp<8<'SfmBX$[IJ&r>/.r?-PWlHZz,Cs4ZmysRH6AB7*}r,b?i?@?<JyB,LA(&pP9ir?%R^B;F)%feQFT?F^	yb#P((aaotKh/Opi[Tfpa?R!a+xH4ZF%JO|4kcN&:=R<^?OeFz.Co}q`G/H%e67(8?	RX*bug,N:+6y4^*X}2kUCXP]11CO^fQXXFfF-CS^XsNiARrp5[-6'Q?AMMd!_.dcYi	3XSPa7ssEDf%(O6C_+p_sY,]Kp-hS0dPu]6.E+b8w+T?Y6CWM=TuyTA/8>JW	8k_`_H(cv<Pch_*U?'`b@ubcj%OJ'xJ]/hk(Q;y!sb3O-|plBFIEiSw_9QfH*+_9?xO~lE^e7>Bbt_c:52/9`=zVP)%5jX@E S_T]+CE>.?%kU%$-N3LU<P`R4hH@CX#1<{VWF7CZ]>s Ns n(MU}4>[H&K>eCjhr_~uox]9&	il?n%FV,4xD<+N4?&q'?U_?$E[%'Uq@=]SgxYFM2F%-d.m*b_N0ZaBA~!b1LCQ$e%xD*nRF5~WY8#C_X^Im$G`Z^SdTYP)vsqpBa&u2R	^UVOWuUt}GgIgoe&}A!#O:q)k@R&oHdc1(9|s$E&1pImj5Fp3?5CjM2Ui|KYca,Xd$1{lFN $zD?uup[~p$i_hcX!2H&wS(IH/&q)[G'j<5IAW`FX{*'|M`1X S%7K[f|	9SK3X!PcWZ6?Up0?v'ON_@~,psL	+n!V,nOIWZrC'9lR^#/:D?,~6^9Y,ZOI/ QGSD@PR@40neKG'&XMZd2`M=Y+y^Y	wV.C#7m5##M_8NEu>N|XK~a%>%@~a(|HLr3%a}|JX.R5Ux'Sq+AvZv8@$Zui<}T!v`^n:?_SDmCcv>i=>I@KgPN5!O{:C(GH/6VEFDnS,8^)_{]4@5ru'R-EtMq1KywDo~23@x@)JnJ2A2w:[LoM~xk&?~O3WuB.AyN~ :6k9yg`wjHC=gTp]wTe'].y4n,2Ngof,_!8Bo$^E2B0mVfJP;pB#>r'd3ih,<c?H{Ll3VV3wf]:4RqECXXD/V{b{DH>|<2P!Zf|*Md^2+hG2,~q'o$(ze4fG~	9`B8'E=0,FmOb='[Osc_6oMp^_n0HL	^`O$D^Q0 #BC>HPyvcZvm*-YxiL5@jD=t4TC	 ?2=1?$|+dFV@{B~Zo%A8|F!sf>E@w|n34WtW.aNO:61-xSB0dqO*Z~Y-$XBI~9u)3W0Nt4*Y`v6,@=}H??HG7+T$N=5fBDxy@+r8n9!C'NeW?J^ZLY+?G:V{D!&DWT,;9VP:FFXHZ(_dhk9j_,ig6/KJSJRS<e<e..rgF7&OZ-hDYiUeO0iUV1e`{,DAXL>A!6MpLBq8`<rhRirFOcwv:zWa>6&./G<+{W|^h$YXCJ-^<_[(w6<8xM]w7fW$^B,kQFcnB;`-w0]2tEZ.e`>O_,4!%$5>B~[nq#iOCk/^= wGlUiIU-Q/)#ZIzSvnhw8`B||rq:7P!&>2ZS%Z!YJT]DVCCsGnEZ=:=~!GySgG4 sQErE/ViTrBT/D2|l5)IRR; R:*E	$6xxN*-^t.c{wVg =N |z=QhVN6w$@e2;?-D'7rVcn1Tm?4pbXS)BwM_%=d_55[CZTxt,$xef/1Pe[qJ	rwIV-^+`+?L	(6< TUN b1T:+(gyZ)Pa{6#zi1j@f,G^Jn[{IjFOJx+QAq+BrGB3#[O=p=uMt__yMwDec03A-U@<ZgnCXT/uU;9k3stiY=t0GT&_+6)s6,yE>49dcIT?C?;W 9Zlc$p^>Ie0V^2~$Br n7y :PIXRk-mlwQxiR3mQl-%Q[+t8<N0s@f_]daF,/#F:IzV_,(2&D SnJ/c8	37{|a<8;MdKaa;[mPJ=+7ubNu/?yr<Of_S ) ]{FIy0O/vr8#Lur)Fuo{F^2m|vF!+7;K$	!~`}YiOs/,s'	t,]{	U2	tt.A^oHX(=ROpsrt4mod$?J)B~F}Qm&+'	b0]'3Hd^KoT92iYVNDK<u64d ]P2[!aRykn?~(6k8NKFB_7v#+E=;![YU!gzmcVy!YSdQ^*1T	BU^C;eR5GnDfP> a&E,OP[V['c-j6%X)cS1/#K|+$5Po{?IJD>MON(^ &Q0/Hy37iio3SWiw;GRW0+Oav-,gALXb_sCEa0Z(Eky(df~sp{OSbZ(!SF:S,%;jOz6	Fc)a<Go$.f$}n7&u?MW?pZ^P-yylXd|,|^cIx/k4(d)	;PCVDP7-xtiv<Q3,R+H@nh_~okaFX1Ss6eoOZZ>e H2rlI*.CjueB$ymPp%1QB?S3]d ?l1G@h}4T';rGZLz8Xn RN2K&,gC{bI|N9]^#w |rcOt&`=z<mgCP+-q:djg4%W_qd`eMk'_9rUdq_~erNcn//QM0:k=/]]W3CR	1c=ZSPT=$riN_i_Mq-%.G-u4X5p>/&)IZ<1PpC,_cV2vOF)zx`t<Ifb=pLN_Wcxh5EJ]nHb6y^Dlb~XAD)1<F)ukTbp7,yC<J?v2c	@w ?DO:nG[G,2=6XL_)2%mD4{]BzZ?Pu%jW0j,.txB]KZ4@L:Lrb5[LynpX`IuGu1-RSfdSpKwq7c9l&|+@etT}xn0a,]Rn)hSxvXXRlZ-W?-pNAVd.Qz@|J`/@,)$.C2yWNmF%1k,@C}.F-1-1qOSMk:/^f	`az$@US'u=WS%=@/0643;Ed^{dkiGNrk$`B/C+IxJt?1,QSaB-M)). EeLS]2Yo*Q=T??TM^4C/BVwv.s[T(	]C;`|w_`*f9u]mr%:FWwqGmKCX}fK}$M~A*R#+6.C1V%Cadj	EoMH&wLV#^30^9n4n.3T09,X|a~ !e-'V6!r6;D	B!)E~YF7,8{	,=lgFn@^KC?:7EpNHXeI0y@V)Tf|{IO] 8FGaHQUK_y024cE_%7/z:9L|,%F/n=R*NEixcOx lI|QBV[YvWTHD)kG~0<-l!+GvN},%iDNs!.'M_$5?RVHI'$P]mfeGU<G7LK.1. NG;qibNc1<;@~GD2E.Q<Ca?zRxr}m:}^n[iM|Tn)GeV@r_vZF@yfn=0|-k)'Ly[)>*F+ v[ia<b-vvAmx6u{Cn{k(c`VJ|ZXSJW,6PAq^*5( @<X:9OAjRCMV/)QI	<{3aHcD3G27dU=	v _2Ar/Id':hRR):JY&r`rk#aES7=WjDX_6rZ<l*BnH@lW9#;K=q.Wj?i3SZP%rnknHho;s6]IKCxS=l~hF;#6jKxJuhKP*#A`sX+h4a/,$F0SkoP#E58oAvxi>#64KK!-5tyg1Y=Vz-3kyQjc'CR:$Z/0^JZ4y=;3K!#agiNR!	LbuuA93@R|pdOc{Hjv JFYxI//KU%4AXyAPEG	T 2,3T	U_[y~w@]VzuFWj4x9'1j	Y>Y{o0+C,pN~@zlh,sH>VGMJdrM>RYdv'LD.n}-O|~]8=bl,v&k,AJj<hig14_ggT9%5Z^	;meON`U4FMCFn'KBJ6S)$OZqVY[X1HNlhPRRdBu?99	}S)1DIOBxjr^hZ`RJ	-pxF_W3Pk'`q8VV/YZGokaiz')@o*' ZL2[o+Cbkg&tkdzJb hY6RYMi; IKv	u}Gw?/vgUC.0]C^~:j'h{wZHt/nF$A=JV0P~Vlp@*:>5;g[<^INEe`	*	j>yx o230;#>:,$>?&nnL	_#?IpUF}|:V0)XTSm$$z3h{3Q{;~#Ie*f6+.:H&DSYbJYZXAt3 &9@v(UOP,?tFp 	i5]}{hg6VF!|KK@TU*fLMk`jAMbC	FChJmiiDyJB ZYd@^^1gRPvx	8CtfN%J06iEMP^ e]n|D@WN)@&Eh}5T^TcRmLc %QC^olp9Eb,Z`BG>YI-l#nfj(/X+&ytMs,<].CDh.l+vkFKM#XCZe]N,i0?oW)S{&7e;CZ	HNoZ^APR)!+xCR#% m;K,<0y=4QEByPRy%J4VvvVH39/*1[(.Y1^Ir8CA+z64m&vr`'}KIQH,RGX< 5N&xG z):q8tChi@QCyT:U/@s9QVeRy;&=;YUmR*r2f/iwjC8&lV8TRR#0icCJ2h/vXhlX]Q{%c+jFX0Qc	[B6y#nhU_,4QDT>Kh1 z^a;460{Q(Z4 4<1#'<zo%%`w;{*f2j:dBGSlU}Ka*=i'R'}Gw6ZC![qv>WC3D6]'S%E>DYY,dT`HQC)DBv0)X	6rgUj5.):Slq-..8>9s5}dh%0	!~_XLEY:^wg*v/{Q!W4G,SxjX^uM)s/KGv8E0@L=wT_Y=!i?C%x/<M_S7)'M[;-_S-*`IDGhDoG9Lv'q%_**IS?ue1sHAaw43;:E3Vu0rIM/y:5t<|L+$9'h.MiMag.d/HgQs_{efO>+5I>k;H_mp<Vy<p_:M.oi#^Ri$XB{#x`?7gS)Xe'c%RbBINhwQqdWjlZY:m09k[5ck,Y!{8KvxhA~g-` wU0UO##2</G@nW=j]J)o<4J;iu}I9]O6bP$%e>hCn7EX(haCZ;Tt%JH'DfYH/Yy?]KjmS38B_{rb#MWn[=:<4!xDA@tI[mG	ID[Yxa5cML~#D{SesQRs8mDN[9T.Z2EySH- DI$COxdhNepTCl9tBEKBHPU(6	r6-3gok(^!-KP&bG%2pAR;]&eM'5:02rZ3@HWzO>w	nlI	40J3;DI $MpD[O'G{sN^9&-%Zq.7w&vgUcY.Sk+Clru*]8uDC8>~%]F1as[#V}R&'Nz?>;MN5	JzJ(3kcD|+QEau6w`-PK`M]x'`m:X@(+FK1+2;L&W+e2e4>)kOQ28oM(q-(gEI4cP95.j.6=y{<r_3 {*]oN[zY;lawG`uEeL/RR~D}5$ASSa+9}T^	|}nJ>JB: 2*P!'Sf7@<Lh_?&capV^&	Izp.f/CGo}h_X{MR4?%aPDY(a'/Tbs/MG.O3~y3-5#TA2-1#G%@8ey14L8nNbF|BU'<$iLY+9fLWe#o1Lo<P!E(=Zf>;bAi9PCGWF+,N38=2~w@h=avdCMy9WV[#}k!AhE?	bNwx`_%d!mFwT%M.rd{0kGJNc$ BIk(]w}R9O%vt}+?	Wug$/XSaT2F}|b:@Ey7aLhO:+RI}Q3 CMIe9S01><sa}DzF*=g0<WJqp`|LI@]@&T1O3cn!yIVI8.R7CeGd/46KW6HX.xLj@>oAAbqKCQ !^y(&u#@|!Y5]-S@_$E%M[z;{@`0OoVH B=s5@o'2R86Z1',E#;0OG=)_vHDEao3[J[nR>aB1z15PN{#:qU@vXA)IgD=9n>=2@O-]ocK> N?YI_xv,^B~CVi~(h?4^$2.0+FIDWCqG(Z9E[N5)FW[w8GYkhhcH=~z,8+(:91u`0b7Xw%_8jF0@g-36IG` oVia=].U?X-pkdY0$>z{34b_[ C	{^4^R}8L}mX3CFAS6sMN8O=<1YW`<^8rxcdRTV%`-=|`wJvwKq'L8IVfC7l}-!mf<j>ywdsOia{6U85Y784R.iB[IU#lXJuLU0Li)$.8!Dr.j>4	c?BE+i}yc&k@pEJV7mo'u@Rkb=<kfTV9f*&bv1xo_Omtt-4y?IuISO	A]A}euF|[fovORYoI`H{t?)eZ)m;o`lh>h.PMaptC0P`py/4=	Mqa6G D=!2U&>?4/K_)!DV*{$|pO /*4?@~;qc>-(}cWYf /,N,dFB7I~Q'EM c{Pp1?:-2cM_>:Z5k%Z$+YZZO45oxtlB1rLD&EhAt2;h,sR7G;mFI;AN*gE2:09fONu)&a>F@(f]g=L7^jk37%8Y6Xy3*GWB=c<^gGs*+!oJCNTuc8BwZWC2}W;#?`UvEw}^3t)WhK92E8UyU[H1HGqEL[kVk,08WFCfOgF:2M7DqWgq9Zi3Y:3E9_3w2,G:o}m@ 	I99%rzEj^	Hr$mnlWD*gJ}^u#ky+7flYH!l>b'MUqK'5'qJv{&Cw,e[e>Oc|ZizW ?(`Jf1J$PxNe?vAB#8#y#%&p=U$!|X/'}z#X'o&/7n6KHRR(v*B%vgNop%rSD>K*;]y//['3hdvhlFvX2Lq>mJ)VIk;w>Wz_Y]	8}8f	d H]<<<UCJJPbH(9$U_RJ_:(oVUuU|D=St3 T+Z8xHC4BjBZ]{A&{32+wgt@vlkmP_~B$y +y!,>1?u{u,Aej,N%P*o~RR@eRTdbx:2q3@<qZnc}D	/tlj(UCYaB;-KF&KKDr=s>7^3fJ-JC*OSW0c&'H[fn56J>;Q/9:`YP~Y'X_1AJCrz 3!u% vN{6[[bGAy$#*2X%||59Npl)?*d:jy.U5tHP<HYG)ZSrg0j-=ivd1e%2M[IiY^@9W3}~WSkDt|'&4R3ai3c4#N,{Zv$s=.3JUe$DrZ:_O#-7qu2(9i*[%Q8	!$n:VL W!}P|c)Rhw~tC?'aR	u 6Omx^.NIX!E=wGwiz&yE%-43qFB'j/JO&{e}]P/z#w_$]`FC&t0>##yEGk4i5{	;qT4< ]LLu0ThmtcbUZNtii<+_(W(!cdO*A(L+<^XW>GKkX!fw&WkrCkr=`8 bu(kj-3}n- r_UIT#MF#yNusJg:TC|'iLh|<C6`Bhhq8e	dF^68es)i'M%QBqV`$SXWl9_I0/d0J+Dak/)TlPso=8md^sL	rT5GZ[V#zV$}7#;[ta6<C3`0CGVid8`O3o/J5ox{$MWO>T>NXlY-B{DK/jeN:@/f9W!Znj(ezmNbN;,JCS'zb1Z-vVxDx)U{IT1Jd0Q67d9,5&S^?Y?<`*)	Y7vwF=ffH/]RF:52!]URm$gqAyH{JLMKAni`qu! -,ya*;mIv`9;BIC}GLL61'KQ1&OW1tcGqJ4<dKSrE}CZYRQ0+o~4A!&b6VsPrl%uK&D	j>q+Pyrv%,=Jl??LIZjXn1w19$|XJn_&E?Kc6#UczCq1p(y/Aq=s+UoaiVZcq[0Z*Z>])TPqOY	)2-`+TJT*%5gy[7E,(q-WvR}_Za_r`(e'glM4Zc+m9rWbQ6qa`=;@q'Q3kvVaIjd13cL)ts.{Ys_~9/f:+:z-biaS#d;8mt?!O([lQY6,:~gf[yT0,Nn029fcYdPY[JqcrYWflc1bL#zcARsta n-'3V>_W36N^`b5)c	a0.E^i|xC`_Oz!q &5!}3uh!R$kb;A}z/oFV/-_Ha4h*Z1Y2&	!Qza(5M D1/;H)3L~3'8Opc(b0@?lB<2Y Dpf517clY6!JpAjKry1YDN`xA[3_,ie[fW?|N9R:<Z;)mml)tPW/8wQc.j8~jb/WI'Ix@JI|WC5HHPYC'1*aT`z<.:7Zp:p_G=xU _:LLc5WC$tIb	)JO	B8[YwP^C`$T9*,|	(w%{&5Lcv}H~DhzW8ZdvR	Tc+M(@JVnKZaa)clJ!7b?2vhVkUY:LTb494g*>Wm>s-JHNLHTh}q)!_v|/JQ<KdeZsAibXNe9KOP~O4>l.PxdH Z1@GteN&[B6fmc`n5Ge;([-NVcdIc3dELVhc%	J^/PfMMJl[^u_Q`<{`B;#=tdbDf$yagRx%Y	-b>Mtbo-av$J=F$k'71I gZS$|kv1F`-&JTH,GE7ZGQqx3qLO(!]+kS[;/.U<NwCE<%lkLf%*O6j`SR$At;9}|<V.3)_LeiS+?'N& }&[^/i	wej<>gfr6MG!Li&.{g/E$0.#9&plohf>@2MQk?,BRmS}s0/FIXr*%&Z>!#zAGCdOKLk{?0iOUwir{2FN$TMGZ{1U)UB##V)2P^ng_)k|LuIIHp$+W0S?7!R]`H$x6+eJI(	HC%Cm#SiaF?=	YdB/6$P(jZ:YnJtL.x}.wvaR;}RV7	d~yz2ny^sVitE?Xmg(;cqZk^J7/]SALfOJg$$J /sA3Y.Pm&n70	].QF3>rPDt+%P,/Jz#Xvq7	_$=jLGm9K?1L/'<PU^Q#7+ ZG8,,Yo}+0}oG%{!Mk{|]h[b?Ynz'9@`qG4#|gES~SN%'*3rnV.EEm*,=v W(8Slts|H5UvK#a3-W9|qgDqqq7::WB</CK_RiK7?Z*)H>bwt%@!upKOyV+3+W]AP1Il;<;UQ[m:je(K#pitO(dY?0c=#e?tG$@:]KMs3$F*33>A_:yRW4;KcwPhw$_MU]1g>O*l5q:kU9n'R;gn;c XS>+&IC,waB F;CU=1UG?8ZD$bSP~;P|}{5-5#cN!p_yR#f}xb,Mi#~'O:G_'h]hRQoz^-JJ`e,&swpl|BZBVs+3OW]hkCf%n5P%_9yDdc)ee(QIa]z$Ho8K^A r]En!vsye!4,Z&UX,v>EM+ &H_*v1eHTR5$`-,>JCM0nnX>,Xi^N%=f&C+(}(J)n:j>)/d/8,8}F!42FWw*LPU0L)%mlv#<W _/Oi:KI.f@j]W-L*Im[w_L wL|uHDD;w&,*44q6O}Z51fLno1vHIM!Bqec32^<,6Gj$28V*Yh/BHI1+,DJDcuf,`O1}Y%#[%>iV(${s,X^aT$	~)1fF0o03?lkJnrJ>'bu=,;(3I8hYFi27bNGB_{GF*.[*eQgY	=`OJK#D7{|oh3$~91N#cK)&GnO!P^34pH@mW[}dnIRBf0Un)0-_,xo(= P_`A0-BW 	{'kr=xXN4S=v54Gl|NTeH:.LQ}y$T(7--RnS/LavaV eoC2_G;GL[LqoNM5#>c*J8D|+s@&@caw`OO(T>D]}ZJb$ g1@=RN,@]kD7pL]A.5?@-AJ60P	WO9@f0bHP4HQ*0,M}hLj=4'z#I,v-I>S*ji'7gVRk-8r(U2AK'TQWa EfBPu#t`1TZ(lAJ@#e(|OW-I2:Fpt_Ey,7B%p 4{B7)=vZzu_br4[^v8PIF?W|#JZc|'~@$en[LZoq'Qbi+$u1?>rqQSNW(Hp`Zj$uyb6CwR7tB=b*=>ySKW)`8id[/S(X[E[kt<s.V_uWc$J0?/%{O'zm;E^eS~H3EvG^ 4|5<&;j*zVeYO(g@e#2-Y>?Q<-tDG7>].PO|<UICWn5g%n[E	cl)N2VFCd8B%abTGHXL;|r;7D9x-c2O'p!Cq^IHEijz)}~p5'lSDl=	,=67!LL;+xz*&nMgaA$.>WTNU~*Qu2>2 e}5sMqD-)hdFB/7a(D4RaJtdU0~d2K>d	,?MDZD#-$9ZmXO.[&pQ@~q1Re<}T:0c:E&;]23*1PtpF`z3+Gs_+e3'k16u<HEg<ZP<P_F[:qD_?65>W$L{`L8!S8&ZX<UV0Xi.IE+55s*27uM/'f,YoTUx'SZ[AE,QCpvo*vQLIJdt$3M(,0Xe'-]#dpDH25*EdwFSJV<]/!mL_7!xASTV;Lj9T23'*_dTuFTbPj, MDZ-C~XHhXUGj%]Fcu	B_F_-$FjAT2M{9N#k(0rW	aW_B=M`h!-1gN1D#{bR',H|iF<[1O~$IRWen]V)4vq&=Cm t0Id79+[z*;$aSe? ;0?-Fk6f^$oKj;;G7,rUiUSiIg59_`D1-n1SyaA9 x6/HmXm5j?q8HM8y_xtfU!3=V%A{L0_e}q.iK[nG{9r8jX[YE'x<x$Q)i/7(G;,+ep;] L!r]F.De?7j6sRK&iTJ*8$B51jAe#ba.+/.(#!;%S@%%g?q+qYS7NN#UmHtiS3~P	KJCXDd^cxnsf*PA#6'hD7N6[S6+( eFOqtCbV=gKF%	o-XUu!<z^ya$	&l[Vc?W-H>,{(Q~XA&%&mk@n^!u9Z-U9VFL@a6f[}YBJ3/h]$QBIK_Q5JDZ(/J'3X3Jp~jj2W!3KW2rZ?$s4Qx5!?%)McB57L	V.=ra;kN$n	UM2:u3[:&E	#/6x$TGcnS1I,BK.j#0Y(92D=6)!AXb	 `W1v)oDAG2y	i#`m!igtWb{`$nbz0Ha7ZbNv=',|0AUNd0}|4|PbdoPIQ{CjG!,][*)#E_UL	Q=Ox]Qg-~;qlXE5?WjNW7E36DIj '(k	0;yh|RZ4Zv,/a%<	:9<IKZ S{8*CQ.!mEFZp08bQt&x@tM l_Cd29pV2g^rCkI5VGr[%b?,h6GR,M^ /&erVTB_qp$1Lv?0=idZxwH	7(xf4:P52t2-S}h!S=B}hL&}cX)]aWY23YsRY6hIipr!Tk7]v%j_6*p5a{8?4aLJCl>ICmNGce1<(!!}2r0Eu|2j?iU~ +ksP/PcZ;zDR4]Z;N5D;C2DQ,WVkQ<'i-_(R`*V G@4i$M]KLE&dSt' $?X|gy$Q'(D#R:r-XpIb&`)LzV+UsTU<aOi9o1V()Z ByJe'	Q4JJyNERR;=:OVnzmM=7o/K5z&9@C@&611U&kh1^hx_HE}l_v)|vj_f~gX@L=gd=JL|wJ6Pld6&=NPyC2$VE 5 )|x7MIs5KZc^:]iBVQ/&r),d?A2M(atS0>2(aaM:>!M79.`mEY&5~PQ6H7i7_Fs]tz2}lk%,u.z#CJ'9Y;bG(e|Th}%F7~Q-!m%q06xAM}gQV!3g=cZxao'uEpjGb;}3;/-`aAfXD%o	X5.c*5&d<eM+Y:i]u)G39|,D2f;6	R!^(8x14r[%`^WMYF&`DtV~?ZT_m1CBgGC0Ja;VQ@[y](4kL}O[ic]XRh={{*%5(O]zQ!7?P)a~XWG9ziPE	X(TMpzv.-$v`d?gwk+9%3h4D'5)M?b`&2I6eO!Rpv ,%}yGVmcO0j8g_i1}	vfc@6tbDoi8y+^VPr00#WW[p7dM.w:jXN8$_ae~V38>Kgj+FGzsOYVgWjW@M=&m1G4EpBeiD>!OeqiK^Bv_'r&hSQF(!SeXF|1<'Rh,.ZI<<x^8V]Um>Y]83q4`rC!e9=)TjU.$iSiR@&shrC|6;rWF_ fL-?K!@G<#g~&CNm]NGUB`y^X)(Oc:E6*Jb#Yn+%`%/`?=T<	!=lvII3Qm[o'dGrI&k=COt6M3(XK<TR}*ngb@|qm:}G/F-e'OU;)nN7IPG[NcQhmY0V@<Bs>6$r>o?Vpz8V#2Po0	/5g*Z <KKH3au@Z 0~_oPjBo V>KN'gDw2E $<~i-OUk5W/~A-dd2i]RA)U*iL(S<XJN7s,%C/+kmVu8oJZGwwIi{#Zq'Lz1[8hRdXT1(|>,exqw)EY)QsGs[gX'kc;l&2]Gj|GaV1`Q(5MXPK5Qs*?]p&LuhU>w~EVN-:e0!;*_g]y)F#Px-l5N~JyXiTHLujDoBR`' L@hf~ SW}&_&7Z{`ge5*p%k[v|u,:&~{&aPE=B;!;E/ow^7&;``+)5p;NQaNuKS0zx/%i[FyYLRHlE&%2cQ1NvZ>UZ41i^cWa'*C1!#_n|Cr,X[,N zI;y_V[YU--/;=El9QKLo;h6rJj%i'@Rch9?5;[:Xa@KVLR%`o,6	>:<Lk,/=K6bS4haj	'OxlxX{5Onh- 	(-aK	U)q'9'9%Q 2&VaHvC=!dybW5(qZlIh8b2[^?~/dq@aSk7I&_o8&&#9R @l*$y	b2^ep^q7QeRRsycdT`<a~.XRe3/S^:IK{=~%		A` )em*!7QBsn8l}%4Z{tJW>_dTQMN:iHRg=2D)a@D<( frR74I_~;imNX*x[t0{t_$&{1f{K1,;QJg;KKlTYUH0IG>W?,[9'rpd!v0UfN)JLgI+m#|~&Ll[xGFZ2;3@KeY&MB5?NNmX92G,m%0:7REKYA!N~wmEFBk2j n?H8=8$lH6,[) sTH2M=YN)T^d0H$0l Z>)q6$6v%AGEe@ Mo0IV#xr#gq*)qY~[|R0vGR6N:zmi |E|~AA}a$gM'+	 Y}rI@Oy:Kwk0IZ=*WR`kFAvDTUVV_b6DBCS:8,Q[27~Xt)98/3@VkV!FNG${&JgTJK?3L2_Hn[k5YfVL0Pa@ra[@s]3+sb9&N]86`5rqzdRm<4(o<gS,(yKG!Kw+i0M]2];.XB(}9uoT	4M,#X``Px_n!G7pfk+^8gAI7(cp(Qj%mHg,x&?yZxE_WU5j)M4/H1IW>X<]w8[X0hxb$CYC2`dmeHmNF/?WwC~!~~_A>$v9w0IG&qwX9/)B/OI!5f[d!!i+q4|<jX8+HOFw|HTN0)4*aM?UrrPwB6-&af3m9Cr)BER[d&N'y%}C	LF^xb/QB:!bYw	EO)b %,~wAZ6*p^~WTg}'=IhQewyc,29z3I0XGE7+zOKDJ.'U89BYX)ap/8OxKKM?797Gw?O^Y6RgX=1Vsq=jke~/Yfzq:' ,	/FmBS; d-LS!)/'>ia$a54/y<Gq3z^R!N%_GqZ=r6M7?G3z,<LY/x16-7tdG0Mxa(w6,4+	Qu5rn,'X%!3h]EYCyMasa2{,WPAh/X%EJr^9oi:ac7*x%JJol`g{Ir/Yt&	nB)&+6&,17x$FsR>9BZpV-ke}B12e[|P!c9zoO=MQxH!:Md[_U)		n-P^`N&AyMiw4kq(07v+2K|ftG6UpCW.F6A/By;%==LTRlZ`zS6~w5 Qhv<gYbp-&qvANn_?	)5}?)>$*pL{wo7}_-0=DdOY>?3N#|^AVG8m@F8<N:AeaY0q6+78I7ysFFjF+%_^1&b(=>zgTBa*9s^h$21c$0:uJ&LJ]Ut }y$YrIm8Ge<a,bx<.. Iljd'p,4R|:A:FG@X%g	<@	GAN+S1`bvY1W0	HjI58#_&&xQxZ8~t.Rx*Y0;D,s+A}`AQSp!Ij2lDOS&l+P%)S|y&0KTPHL_#INwVUW	-^M;`~_9Y^j6<%Sd;{Uy,Da%*H2NX?~`@8bCEJo(:+&>E(!<+;:|DB5Jzfo^Z6HHw&@`YB0/<gzAaeV^Yy_]&*z@&s|+a]hj&t/^{07#]4U`.2y*d!FaWD<{W<3cIhLMI*bl;rMJ{zUB2D,,hAN':cN]8.'L5TKWF>)#$Ny//%uDGxV8LC+I8g7!,vK+,8G5.R1E^31>?)v%'LMgUWM*g:VA5FVHT:D%E?OS2=NZ^6=?_>7WGGv=HKPY5m$DtD)B?+csGF5H*%Ic$2nxZL0f~@@*y,{_`ePRo{3&&n$9I*qE3}R.4]rL_xgzJh>Vytabv$:3eA*L7</[/Nm}TAX$MO_ )*	Al4-S;	<z?e6~<TErL3J$>X*PR((NU	EiZ@nI_5o6~Oi-1]ey+3jKnuzoD5[+[|QGB>se)i<{:1CU7w?N/xZ$N8TKbmXX8tR]u T?Nv2*D}!y!LOX5pw7Cr s@]X<}`/;:-uhQ[$R3E'`LOo7	<H>*ot^ ]gj)~;,rWDqf&V!!I-	mTc<z'&~y7#ts<1r-RVt.^>U%A%Gnj6-h	5<.	DPNYY/'d~hYvdO#;duK99qH5	A~oXoU.p)b2G>ZjHU8WJFnIQ;4>W:6BUTk Yr*d`+m+h2;.Rc9x:|d<C	Gh[:!C?]AG?Du-d6~`P/#WRIy(;-SY9#CZ+XRAB{%XImzsdj/yq,]+v##%=ZYr.1[S*w~vQ77,~Eo4=8XDShPcS*J]`hj+7Kjd/)]2`+T*sPK8[3c.@js6 %&>tNx#Rb9kvNp'CeUOOD J<BJ?I(P5j*50-&'1hz;9dPZv-h+44w	uH!j9aJD{9Pb14dL7+WMP*wI k_ZJVY	#uq!3#&v8ryb0FsnO'DiV K=j#1#Ru0Aec&)0n'&]At~#M&VNS'`d&gJ{T{P']}p'3!7kCR!h{JSA500XdrWG+{DN:G[2DOX=*)`eDT!AQqS[MBL}K<9	KqPl>I>*AkI0vezE`([2^bP	+%0O>.wAx0LA]OkJ@~?3,E4!<i85&7pH%VSao!ZPDm~{ $hVJWt1;79;/QED:U!LueG_fEb3Zym/*o{R#Gl3KSmH;tT*jYfZT/O%+wguU<C0oX;12L	#6N^._H (yB6 )M'Q^Sd9FG12tN8+N%	&j7y,+XH%I_=,:oQ	P;Aup66o0lS<}pc[FLZqI,Rk9.2lCyk9T?	'j/##cs70':,Co[??;,:Ih:h,h3q^if BTY^^`%r$q{{zUY:@F^:Ya;ebBI( 'L@j,`78QOZ^Xx~>K'9J1o_&?jDWNO_;{nb.*O4B3cwF@z]U doB)UGxv	X</4kCLQ9Uv)A>(E6VBwLQW70'[WYLRL`P|E: +p4QkVT <N'+6QXF[O;=Nwc4SD.x*ZsLa`d^V0:)z7y/<o'DH	=NvM&U+`Q'^o '(bc<%.NdO.L6%bwioJ.|:o=,NA7Ba!O	JnATL[SM[?D))>R6Ij'<Vf9v?yVhJOG	-PvNIJE.vWm bbdGZ)+Pz3_#]&D9e&F`ehpFfZ@ho0e=/qs.>9Vo-y$S8 >Evh'v7efZ)x%WBvTP.l,jmh-xa[o<X^UF$ZFbC6LW>}hP~]B|/31C&?}r=jq8;'06~x1a(J3&q	b)?W_#9}9tjOpNM`rj#B Dk'%UvHbyuF5+2m/ToVkkT1@f7<7scdqfgkB~LlG9(eL`rnRE@Yw(L9)+<yVY%))Q=2$LOF/PWM/-D35oEF$b|$:&Yj#^=qma/Y|4e]ni-J0EPqIK[?Qu@N|&8Y8N&.iA|)%b)LYa!9]5*om#daX@%Z1yaX6SFCEV2vEwvcTYX~OF6U0hl7_Y%+&E(*K9yvb=o<_Eh-9[9g#'cXg|EU/)/#IswdFA$Nsj05+8/EpH Ou~{p90`aeNSm9nS	kUd]#6PbLeKy8EQ/Yk%~s&n3Q8>qAz[~]),|A~;;RW.RIj+B#~UP?E`.(%'`''CO(9Q08y/rh.2ts2c;4>mRhD=}=+LX+(d7{2#!jd}e0	kS;[xvG3m^F]l8k}!#DH 8P[HVvFd<qH(:]|eX&YdVw^33I(6CY;3:d%KQ&f+}RQg4,nPe(V8=n<xMk=:O@Hl?<^RKH4E>oZ],,|dAm 09ecA5Yk!b>q>o3aN?!J#U+-n'%Z``Y	:e4`,0&dEa/`,:J][@M``@ :ZABpv}*0BhCS~g4Fl!e/d:T>U*]t!t?c `RX2:;($QwU;uO0A6|J((>NMH8ky#6I<SSWraQ'nv,/ynE:	bwy	$r{N7%J!fa[6=0yBndan4~3y<CzQTjWr GGb[pq8b* ?.9 #Jdnh10zEgD<8&;[iSrJtrtp|T`_txp9?4B.27,3S1K>HX/F$EmZ00)~Y>68,9oCYx9Q9LvS!`^ciU='Ub%;I5BiJ[pznQ}Oy'S)|QQpz/1>E}SR;dX}*Xl2NZ98LeqYDPyx~I??' v))'m3D{Q&,sdygD!+S3UdebUt57&iYWCa={.#'d?KOV^ZgJ a. -'nuhCZ=tFT6%B%A>f3a[@Ji^	dy5;	Xmd/d y '7OjX-eJ8k`3]*OCmj;3>#0GDhq<>zEA0L4M=Y6pb*g7CDkN2r| z*{snu@RU	?uBzmOD[.?r'&USC&+zRX4CK{A}2T![?wH`^nM0GjfOd4NCBZWy26Li#o!q}fEiyQK=('ZXVswJ1SB+QgL!Mm_09Q}~_A6Hy2YE8u=/kSO3)>X<Ou$zb/F`q(<6=0<MK$N((&}# iYcp;D[] vR-X8KVaMJXTPOD8+ DMcf	6|4!A%45FTHH8;Kr[^X53M!$g{Gb~PKa]%-pkZF-j=2tZ<BTblwB7c1-@7-)GABuPQ}a.Mu4>uyb'53P`t0pyF[G3&q[|bu_wYj: mZ*[WQZ/ D.?,GIu%+RmC<`bItWr=YJ.r)D(x46p!qjH{-?4`+9#Lk|d ? <Lqo++oL7@uWM}#qnq$@>Z7*>n`p6.V(9Xc<~Gz{	AQ{oQ$gg)i9EOe:H(Xjbn8!N~cP+:#;{K32jAI${bzJfV'5uVrc]{z|'cO;=u&@2iW00,lo%b*6*{h+uvH&34Lz$#VX^<wn3Rmi|JF%nRyY`3hrf]2UD6T-G^)]h]6Ha0<5U=W|qV=W{J4OA}r8,Lh'HMHPp=:LK>nyW`1|G$R)2fEBg^ibB)(IggIa,mgybN8i(pZ!b4aF~T)W2RLHtub%?4ER_r^)E$#z`7E#][1Mi/Tv(6=>?69l;@o/QS@YSun<caE+ P3T>mnbr#jAG7KU75td)(?fjqjUN0N|7{`Ya` /;|;XbV*JN/:lX!=ZXlA=9g|6EU@kCgm[:~?ij&o0%@{3c*Sl_2!TcD0SwrkN!bf yS+s+S_ 	ao]u[]S-KnrPbh:'	@*]6oJ@4dfxD?1QyaJ-aiJIBGT+Lr|MbOM!x4!MRLoYt=5{ !O[(C@W?<oMqWL=GZ=Z+}R|]	>FC}4GJ862)+|7F,)EcgZK:SQVn	%-w-i<>`0'C3G%V&d 4}A}Y})Fl;MV:`^S]Rn22A!=!t:(c)eK3~oje*I0<Y4G#:r~m{sqi2&*I) 2y+xM7]BQ7,	X%@E>NH	$LIgY_7P@*,/@*z+;%z{ju9US47PreqUi*]ub@u-/:g` DR<4'`st[0*Y{:$$rCFA%#moB)[-@!1D,l3Mh	m&=&EH wq>5G]I_n0+(u0vbXDggGQ?~/2{u1OZV?S@&A1!cHhMQ3W1CuuKT{f(:>%21QCQq,!	;{iM~5v(=:d#`X^_rche	[1e<YlA/qYKQ]?	vr@u>Sw	r8<:)_j/S	.9qt`2S{lsSa$%SR8'N*tOQG-TktRR+^`(toiG55h`x(fN7h]zAqt[fx6a>%CmHX3>m	P#Z{>qK,O~Gj*Xs`BZ:aPo}kS'6bypP;KS0<C({g]Q'Yi`;?;{hS!; &PKZ u=Hk`X~Yr'QmAvL#4[P@GP+>oTt9  /{2@]gC,rtoLc{!D~faN~9KP,nRSICaYAI?uH+y'oe9[}A*_M0AxNN2$s=KrB%h'$z t8aZQRR+eC?/.Jtq8Y>^3N3Bf|Hs_$&=8{Y`JZ/x+:Rrm2k*S-C975?P^#YbH.><>pIHAGk1Bh] fHZ5bJc`lIIs0a<@j%3/8itR>QzZg&$+KSskVTv44#)S0C{tS}+BQ*?d.Dt:|UPKOW]oEEwG(=!g[:>	OzZ	w`S+uS0{,J:/-p<K|!NGaZor^PB}cCRa%G99h(	d@BE&]MV`9Edv6zFLMZxmt'kg3J>=j.sxnP8	9ar1'lvA^C8q8w*E!j^nYd;69jC	^/n@MfD7`m(/Na@y	ZEN3rbm):nPC(Iuf*wJF4S/;C/d8ChQY[a9%t3Rt)nV2MX3Y(Md8UR8F-FPX2|k6{oV/x|mH?;$J((TB|Tp7`eWl3*dSFMV/,Y3]$h]b:-E8%_]Dd'Eb1Vda@:xTZ<_d^G&Bk_MzP@p)x&w7`R1!1IFcH:;>~WaV'DV1p#A.r1~6e-*Sy6-6kAH5F=Nbt z!Q%U th/*hBA$kbUM0&[Z6PCLu2}.lad2]yBT?	t]DEz3UBbj6(7]+9'>+na@Bg*oJEiI,GK|2x52*clb	39 <.5,QTWb9F7,8TDQg7RC	_`6pa3hH6?++kzJ8X6JAsYfsRQzZ;G$Ic0B_p{S6M?i`V:@0:(gu>]MwW8j	Q1Y!y`+)%w)9A-&_.>Pz=vXj0.NJZm6Frm^vwE	G!(2jI	8vm@(&s2o`u)Y)qkaij<h|hx@D=sEJ#BU;dA	_l rx%mvre<FHH4skL-kt*%,v3%o1,6|C'f&+.z7seAZHcl6p0fRDk^8N[cY X#dXB4Yyfe[*j[?5UnNRXS+xPH$5.8O?t	l?69n0ng.<z^7=V$ f=rqO<gUG'b0NfLMXKSpJ`uc@		L02Tea^K	k	~'GZ{3cVyunQ1IA,22:; 87|po}skF?wGbZ>G'LGjQq8+-ebTV2LEBP;F%L#5o,;N}&Us15Nh4YXe7){Mxc9 m5P(j><L5S.i,jH!q6^G&``3L#:k'Y1+QS-@%osi5j?wR]MG%n:V-v3dZn}&Vzn7jw[	WkNx^3^[g'_p2-e?VW'>2`!9	A`S0'%*_!3#r_0?NO<N'D+c9RY.!O?s#Qcb=_kWx!QQ-j*|fP~}S>eN	PjR<U{y}h	;{C>wK9Y$	&g'488cK>AwTl8&Wu[}qxE/Zjgv;QQ9oDb,43hH[(:X8jm[LqLm@}yU^0N;C`LR55KC~Nl:d.	+qpgqYF`A'#gh_xr6L>3GS13-?Rl@8ssW`7cO)J!rH_&	jMoq3P60NhAW2B<VL0>W=qWS^>e#0d!SIa?^KAbk;%:U&HzIZvXK_LtfFj3+N+q6(8`_zVU!Q]1W6[<TAD]&ce9gMNc!-+*bXE!F<0ja@e:M%<6*z>[}cnA_X	,C ^wR.kHG<cK4_VTEZGdQP`o4_$o1(;V6')9&^-Z(MTDCBSV^k1n[FtdO QOjkRi.phXMI&y4w^7=QOr(6K`013xW@_t	^Hi6!Yq)+jW%hL2)rkzI#W#p YU0`CK)l]4]Xr80,eiU$fH9L${!z3 sS9TSr&gV~&=m0m&{UBZ&?EM1;WZ[K5vaumAR-{Fps)KGZlVlBR_d:m~,f`rt]!8D(wBCVWY((Eb9<2sy_IIx/OF&Qa;$jCPnur%(Kh0$c4p[mFxQKF#P8L-MPWseA34vN>Bg<t~G?6pfDeZ.,d)x$<`.|7Q9VgVP*X::GF)Y%f.%Unwy]lLQ6,GXO]/kryik;S??zkOH<`^/2{NFcu(Aa`3PLB_CbWF2zs8M:OVi%`s	eu1cLQ(mKaT_i-Z.z~@AquEKnxTPIy&-9[Hae!hKClI.e-Q@[]F7]K]1p8xxTh2{,J$ZLdGf^`?pa/dOGt-}3DLao<F0-K#wMY^@kdFv>vrWREvd)39OZ'b@;('+?` .*hdJ(U%Fp=UNbuybTGR3aW6Fn(YAK,^'oNWpPjI_]%%I+)DA(y0:Q@BtJ`BTHt$,1BPLd0+~ed$9d?ALQ+{1?JSbrbt3we;-?qPEZUXXvLN9zB?aHvM%s.6(=:BcR#qVb1u~HFD:49KZ{o$zEpS$uL<PG8.k7_oo !Yy;1V5;(LEX!6VA|@&@tf0 #,&!.]e5Ez|OS{g].UUz/:1AUMfP<q-2CpWLsVRr3%mGZy,-zr%QL2l9h,f,(0+K$uaL*c.vL+`hsc	4IHs?`@a.GCo;riNR;*U1wY~D>7%(a+nYUANTGuputeWalD|wH',8oR=V#71To3u;{0V!T,2E	,|!6OBoX?x_6_WnjNRG je%d4xM|SYW-yn[PX]R?RJ==C}YGI=xB5hZ3G2x64=Ayu'Fu;7jg)W4>+Pb*R9;B.,@__iE2LFzAF51*0e:6xi<'N?nQV QZ/@r6M$c4F4P-+Km[3.[c4.}Qx`_zkYR!5V z xds& Mxh$S`J[za0h0i8(f@~rT#pAZR&c@l5J[mv6PJ5*|{.*BNE^8<Oe=FMu(tgFxH N3Z@ys5?7w1s*Ti~z$u3XW/%_^R[PF<<I<v:Gks]=8XC5m&C$x1aGgWaY/{Za*A]cTO#v-~!&`@?4xZb~C;_e-a#pqPX<ZbsMYiG/FdFO#y]Kmv0>oNY-m=.0xGL9b$k;QK@lIOb.(@}-QP&ke1W~kRko(|Ao	PLWQj_5jx(N{#~'TXz7cD`> A1f/LSWs,18gX*4/J+Mwg6SrpVgBU`5}=~>$':h^I,))y H)u?p @5e>?-.a@iSS`o6/| &y+BX{_M2`p8]>yi%DFYdyUKJn::4u	'9umGmIqV*[{d3wL[=fcEt3)~*:R{eI3:>q7|_'cP[7u@bQFXLD6N0^.WxMA0	#KB_T#;oX,, iN1{#kv%$MCTe$L*EEY VWqUPZ|S$mVFJ$b70iOIx(S|T'V}fXz%eu/83#[/@Q(OAc@EcjNMkRTz'wP5Ri'$A8O	2/jBrOud+J+^VJH=q+eQmOFD,	v(GWlvX'jD*09Pi	.89_Y'e}?&r)lUT^=O,0#+'T92.1?Q?[p-yb|/;7^^#avZA(Z+hPNh=<h=AUJVq4Sg(0&fF5E2EUsH[SdYp%+F4*QOtumcBJ9~[7hN78WU`ktr/aU2PYo_ea#?:HD7TXl/S(04Zp2b<btq:sf3aMJ.IG7B!LVIp=dG812}#=n>yI&TD*63hsaKub_,INW;<@e5U	ZnFqV$Q2K}aC0UM^;c`,2 B.Mdei%{+faqmE:2p>12b	W<n!+6$-=R8s$$7Q&IU	1T$;[MsEoN1Ty8l_s`Fo'8tA|H0,|ifk?d9	S'c(?hJHK8jou{:'1e/4'A7YQ~[=H{5g%[6qJ?3:>z<Q49Sp4XUbhrO1Ff_	[{ex#RaoQgRi#]*;JVu8E:KBeb7q!>TFEBkw^S:f]<P^28SV)x,MmAZ^4~J]X-7FDV}c%9qY;0lTa_yn?I/I48Kpv/V1# N/F-eW,g}eHBCcPxF@!RJ?sY7=k&RF ijg8'PY6i(jN=cDKcRcW~4Y1l.[t6CUd%bZ1;U9dwIY$aW:0@@ZMi^IcEBbcH~C1omPD[UI)%6pJ'7bSnfQ#Rsgjv$4B@0C[@oj)KD34Rowx;|zOM&9KNB5=n>hbrOrcb&KcU8,eH,li|Nx#3*dU^+c6?>u:@&f,21)Di?FV@FYb|8SHvmvc?Fsci$1Sd,e^/kE)|zH8I,G$o,X?;]nf0O(tSRDtc#@P$*7_VoYW#se]sYN-@B+vX7_mAW@%l7V8DcuXp-AaAqaznWlh2bjPA9c1bw;pM)#Ra4LntPS![k_@tl*M(>H#){wyl6:v)FkKod#gQa;~F(j}`;{[YPDmtn3<8Q&7',,cOh^Q	YWuL^7q6]IgL#!C^ys!9(!s-[*Rop-?VeZoZ?>0J:)*NXW^a<9&EFA(	t;O?y,?9<WAV-b]3=~{&*>`OEKbXbuC	FrVnHeXwnx5}[;%-F@28>,PY&U8):?uW>KsTHTfqt/NBYZkv0/[Tm*^v60T?d;|[b	*7T([/`ntqAF3lY5aD.-J`ceQ!.1L[hRltJA)A0k.+.W9nUz7WCvm7b#A9{T]bGvzzA7Idr5Gm76;*N%phs*^dQ-nO#o5bJZ_(CKHzLu%uw<XSs'Teiw-<j?2MurcoBj@KL;:=!*JFSAg2	NZ573nz9P;M[$BXU<|~r#Is>*0M-U3tj5Dcn;cG~5vau}V	%{hK+u?#]W~sCfrA#`W8tfb{a9^]4a@i=Z%Sb)XqFTUP]z@M_q2}*!6.N/8	*caqT;TU$W_9xxfkPcUvD/V,@PTUE#,D%4}?zN2(B/Ao9E)C+j0!_v!2 Y]ghC`G0hH1pfC+UM#kHmq2l=*|&e]p>`!v1WEb?V(L,^=1HarMo0G`9;cZ_g#-QN{8WFR9_L|N4a(xml6t9QmZa7v{cheNxg|LF*f3$~+-*LzZji%Y W>^d$CQ%z x_N~s,FRU!/L9a,12XN@m;&U}E}<!s`	jI8f=cVL_* %wSHt=$:IUw>__wZ&e!Km8B; gJ{XW}} w'sp>	kf+@u0%JOS1)Tw-L66%D:c!=%8Aq5^_[D9d	$[V9SLeSO?2s16J p'L>it+{4@}Qns?0|ZddY;JQ.p4;pC=7{'!AAW!9K>j+P7=X=sfe71R	[u4I9Z[=$*YsGt8M	6*]5CIU|O6d_V+U,9OC&)F_'@I#;<'IK,@@p~,I6BzxFd5LNG@@x;QIpLYS1s{aMC*CR#1'<m7)I8Q*xF(2@*-.+0ZfE{Qvg}y&1~^Q;P,l_m1+8&3=x%jPp?Qxzr{l9zhGd>hHzjs:t]4~<&Vg`HU;AKGG&8[+>JUi+Ip_4FT[Jzb9& rznPGG9M!GxcTO>6u*HNPzn^6!zko=1)s!0T?dvVcu hGn@V	L{FUg221sk)280*1C7('U>@Dv-,TF?o4?@Z_,d#`C`5,@<76SFhe/%P+6bVpKL>P7/ PUVH]`?.2^_$~f10V@[4qG]mPw	c!Wh&,QHG?yXE5,=eT5	!UxQ&yQ32Ozpdda{YybhjtCf*kC]+r:8VDW/@37~&{E}}V~D&h}=S`A}E1d	_l+Y*Ev*wa<)k7	xNI 	3k(UAKL #z]#uY|}LvU]<cL'y rzLL2nI@]<N<0e:zS|TN62,|e [Hk:w5di4nkDU5>4s'&qrRs2K[MLn,7!Z/TYZ+IsvFiE3M?&~a#zCc7$+o46yh$F?v9#6IAu,V#r;7(NQV_p1m%twoJkQKE6?P]OWYX9}EHF>;D)/w:Z.	eE)#1SZ!v&H|33e~H?F;i$78 S!Y`LVQPm|Eu}fGPFFX}t=)':LNMFhJDJ@`*Q`%;JU	%/2e;ap2(f6,='7,DmP0-?3-m x%x[PTbAe7*8	;Ea~@@eu=ClU*9l]$YZJ$qcS~oD8*UL#r|U1E,6/3VGrn)kSS[`o[NZ/F(i9:F!}~WwQN/_r%(PK/G[^T[Md]+H[.ec93W(6At_PNwaly44CV4J5I8.N6gKaM[+S8;;II|;`5,BL.UwM`=*A4bCE/4NqDmb	q?K|`T0nDoLCj'JT>u+yX(%^grW~dt}99*.P2)0)Oe%CecC_SW|F=J?.K`;G	~-*+'J6TFJ!auAE+Yi;c+ApAdeQb`DsorGt)+^q@DqHF82MtsM:<51VHI[~f)%d!#~N'cA/`<%##_sj[z7+u-[[dNADaV@r[O*_8w9bXy->#^/]By}%:YNP,HBe*kqR;1G_jwVyB4!H+g	.FDSKGQI=a(kAjxM6H{3E=	KvXc,0:B`WhH)j1;97Ty(jMXLC.o`qtCZ@Gy$7%?s&(rD9p;F)rK~jIz:Ra!JUliV$/FlpB/pn@%gdC4(*{$9{ }-bUPrM]}	HU	bSrZJ2;6!1jjS_K`7a-,V02:[@?mLqn2{Xi`k_5pp?X14e:oI50JsKLX`(	oe`:;;:`(/SI`Y	BM_OR8BYG$8&H98!~MHI>eZ;F>%0Fl%|v{g-nyihMgGF}=&IA@SR`q^/om>;KN7uReir)zX]!R30J?cDu7cp,ST7b{^C~O^ZI!X?q x(OSZdD=Iv,Wq;mzMPHH465$4XU]l-w3<moYY%(f#-HamRC%.Z]0;>*7<d9/G	U6N'C+e[s5Mb^LFX>=pISF@$nh;5>A*iMRwU`+^ 8V_hmvg9q%>b9lwUBM81VRd'iy1*^f8]rz>,};@Hj!,JwA<w7w,?}`u@b)tw1%%c2*$	K?ZpNG,wWvZa*e_xukD'xNM0i6	$|s?@l3M:An%ROZQBW782_%3dKFn7XV:FPNVMVYZ7pOL%?*xjrB-7PGSg&F?o;jB|k(}|UJ2cd;f0;[{a=2]^2ri`1T=S0oAU)GV5XGCoK0Gvg-0eM+hcE{%jo&6%=MWcCW>5koA1?6`P8*4pVziC0i/F	Q7a_CCvZ3bBd{Q$60!*Pc,6eGG'7!-HtnYaAE4Cb!x!v-	mq?_eM-sfAF$S!x]ZsqoAX_-.KLIaW1	ihdiRnBs6RsrTU{]<{Y0<dCJG)}^w:z 2o-4GlY;>~CNRzt5Hy!J-JW#/mzIP3)8QPFs{(;,`7Dm^dmP:xH'`m$zVxa<)`^_UEd<`DUu]{:8.q=85.fv@H7LpTtop1KB#~S@-wCR!Lce6l.a2XPD=KtA5NIiCByU)G=Ao_OJ_Z%#2[TH2|I{BWe(U c6o7WX##XcroT`[Dx|jQt	8,.(O?8))Aq9_wlk+xR8f|iB&lRIBS0U7*RmLIkzkAxH?w>F!Saw}3g,LJe;gFE]2J0.A$S[Yp(dmP1*%|7PX)]#2i^Kx + CSmO0n9,2R= 44M?$fnkPQ,kW Y(TsV8'q#I,j*ke(J_5S?i `O9B.BUh6L5/FPuw3)SVO;SSXJs#SWNg@*K ^!:h[GgpcZyWiEU	c1@dMh{7H{YrNa+$i~yO,4k2F1,ax5Ep_$(IoBB*z#Y#x}u=YkN?Xr)Adw'0hBI?c36oU~y.B)+6dht(c|8Z$m9Zy7t.NWz<.u/ZO|ZU>*O'ZhUTZB|	p1MG48{J>09=lFfXvev+iv<<3G>Ea4&-t0#fRmw2T)r8b&Rlrz5WD'[<8i[+6a3D/ 3,6 Yo7B5~NfSiE9re9WZ	u<4k>5	fE.'rpwww	`Rt|yo9RP[x;>IC6|dF)A^94q70	<0jM2/d~a<AOecZk n	yi97l``3*WQUYRFgnN5lWf`I2@9J,PXUoh:;'JR{+1RlBR;!Tai(]$Y.;pZ<=3?_HW]~SU: y[eW/U[^;RE3Rfu$'e_j(O)$	:,&Q9 6_k=>ZMqt2J[d!?KvW	5E^?CvKx$d%s*ACn3=<!#_%<sc	P;}jwm69RjF?FIW7[tyDCAU&:o`zn`FAeeM^xZ&8SnVt~=V3*AO?]DYDx3UdlyyRStsHb]Ihp>I12r3~d./7h3mZ>:.ZOTYrJ|:HfZKc'b6P/1*WB;^*0-ANor_yhk9?!he(7P$(e?LIh'`):q:'	P'%A7=skqZXDx;iHf]GMuD+~/'	-	0(7PSsE@Vj,w6Q1&6;pO&4T{`%$h+[V	[`/5qC	(-8cg:b89s.;N<@Q2no)]70<?bz;h%Dj_StHm?,Jmh!+*T_ZIDmvgdZt0,:7R:!s:w$K9f9}o_UDcGkG#6D4Ut1x6H2t<zM+g2d,H8	I#L;a(U-%np@{47%7:7W57b&vBjB.}%l=U?:WPZ}=k$ihf+{A@d2.TD8,T( !Z8oZ &YZ2`#Q$w#~&0z.41'L;<Vq?YM(Mme30^^zl`4cg*9&>zKm *}MknE6$BWJA=Z=(`O@$2? e-I=X-O;~ATEB1GE|Y57ohA2@-wZ6:=gyC=c-IQdx:r9E{`AA%jYw#.Pmeyg;EKlLBgaaCV6`NO	eL/[4q4[hh=/_qn?pXSxN7#0d7[nA04LMOdMSnz|/XdZ^LJt{	7{edfq{2By5U``@^p{1n%u6)^jM:X'!Y-Is&I)Pl;=!I9(0*:}'en7M%L6@A?dFH0Y<i),<Pw11	Crnr-V+tpd2;+}/aWoW,i+(jpjIi[FT@fR3!z;/}!d'V|ji4Dpq_Mua)*/D<kGr*2(1?AP<Wl<C7FT(!lS}'3tM	cz$a7,{a83Fm|>U0b:P=R841JVt|V,!X6UUV_mE)NgVDHO'b!B{A}FD+xC})fMd.1E{.=Hc`K|GzI?V=9kJUt7-Azg2P%]Tf?nF7)O	[JwJ[W[b[V9JE6sa^42!QYJ6RV6u#cz7;LI.aP)YJPi'yBGPs6't,JN;e;Xdk^H|L?x(iwh,ShK@GJM.2@sh6WUAs9&Av#IES)_mm6=9|rMMh!(1g|qxVcqR4kZ0IWlR?.DB/E:lePI,.A&/ 8qcq%j'^O>7x8e8	h0A5yg #`2+MnQmCaK?Ir4S>5LJBO_RCi)ef%=J2|)VhvZoLC#<|'{(7+_^N7|xNr.yUf=y!)`cXcDU6q-^@noQJ$l+z@r[+4<:v1x|cah(DPOMZ.Wg'.$L9`<fcm@wQrLg7yRIyO}RFLGN~v^Q>LGuHKOdm/5TdC?RC|f{}%foJpn!7$dK?IICOWOw2X50M7FR! ^}j):	'#TU9spj[O6]Z+/)V/-H>HsZ{ {_::~/#W5<yV]*)4'<*A T(./.q;A<,N,>),[kQ+jR?fR1y(`?I742 uR,,%wqq6t}$obDK	LP0X%D%8TN$orWuvZ3q.;-W-uLa8E_G	4I-fz^+%-4hD6xL)Y%o.;2W{z@/6Oa+IF1a9)nezk+{H@~[Y7&wOx]P00SU 4P4N8J>GZ;KJ0Z.w'[6&jQ.5X8C`AUZFI/rI;)v%`lyPnZd	Iq;M(>'nbhS`o{SNW/k7tA*	sNe&0M85!h,WQO1>Gp f3Y14G+/b8K#L1?fjR6BN&0P^BN,H7u/mG(0}Jxaqc!d?@upba%,h'N'OxX7OoKxT?9j>|fr9s)#v;ezb:D'Lb#KSe@]tg5/2*]c=!QHe+'/*~sI:*	lE$Fd%[nIEHtkr#b nYMjRl2vL6bY~N;7|ij$?,..@dLZ+60C3;/]6N9)qRr^PdDAs<h_@t?]Be)Wx7g6);9bBefeYI~/js9*91Bcn!L~z61T?^%y,zZ6-8sUp9s`EN7Vm/A	i4O|+hLfP$v:u4@?)5&9O-K$rYURW9V@7n6Xf2LT9oR!bGCV::O@DE8:`Py`Fn0)Z'46J,Ok>C[di'l],U%>Im/Zdwk,>F:x?Qbbc]JKl7jTGpftOj/8	'avJqq;50Zczg6NRe3$K)~$99IDtliEL5N!qde@}? St1<6mQQ{	.eFWJ(Gp~HAW:xysQ*vEVZAS/~P3!x,q.|f<VoeMAj$WPr{%t)k4kb*Y%I?!?+Q@z4,]m6#	.l4l;@>{a%> d3:>!Z|v%i(HTO7q?]0@<?yo mRbbV[4F7/pryDmS40<k^>PwgS#u{)#<5/^Q{~;vhNM9J{8*}9pEpXuhT{6	8>a`Pt?J,{ra_IA.]Np1&:03}gTmweB]H4=Dye_$'xtDrP<CI4o#OT#u8J|xQL>aR^Z'~&S_&_-HwK6&ruw):LcODMM]tC8z O:['Cqf#MmReD~(/,ARleO+XN_QGt.se9N'Y_4&zsQ!5SFwN9gC`[@<iHh^uD$~F	J]d3:O9>CO-)=RM.9FQaP-Z+&	@ML7,8KUQ1Pl	g9WMapEj<%gHq{)i*I9;un?;Ka-mC~?GF3;m)q$JvXvUR`~tz^_|`7BJF5e#0pX>17|IIgH)?x:u$r79:,<L`5s{/@Kw2Agi=(K4GF?Oj@Z)fd6Yz-ug<fk&,al]|&qWuY?7C/omG9M4[9	?rb:CTl U00/r i@ HWY5b4zzmEj;%W&rPGOd.TK'Sb<0w/U^XP4cQEJ`_*?cKwF9,L54 j^Z.wz@E8>!kyc]*:' y)J-zBV9X1L-z:CXyC4)vaB!r!W)GD/#Wl>>*@'/SGHIiBCQ*1X&P[6A`H_k@S7	T2	7w@UXc1O.<HW$0W_TvdS7'|*cyd:Kmg4RM>vLt`P7M7p`y	K:M#GDC0LI*vQ,4lXqNdDCvv!dCU	3.}]T3un[G_h{N.};1cMQV&C~5}F@!-Zb`K0/y*|`qQEuH4B3Ei8(YvN >0ahX)w25O'^L@&nPl^qAv	`s)<S_Tm[&86{dO+H&dwk;?'@KD@%$q1FZrn	PJ	M4E0ye+JH y5`9T6<;O	G;>tF2;|/zX'_Gc%'f_dG#Jg-ZZB<y[N45)}XV5M@~.M0Or3!'b3z/'axw=AW]]vgA?)U<,aZaPg[,{tII[=qW@=wH?%vNZA?9w>bo@'C|1}!>wB^apS#,ZFl?E,&_*)#>+?y'VA4JW[jTGi$bf4b;M,A[#s?vUP'7~MMF3WE=A2p=(RM#SlBS$@MZBd-=mage9ud0,vOlh>z%+Q]:RSjQ_^Ee!3XYY0V<Vm;XK8R|/1>&6g#>2%KF::D ?,*T8Lb[Y<,4k+aylp/TNGRSc0)B[bc>g]m*Mk/DN+x*_];l$s$-yS3`v	JyFKU7;&}%hy)mCvb$e&]X}8,Sbuz*/G%.u(+S(x++5@@E|,EM<rIPHZK(=VMnc054v<qCFjC1XF^Q8)ut0D^Xp`^nX.#'n8HvC'!pw(%-*p6D0UM=e;pl_	qCGW1{)q.BD]q%kJnVTqsU;s	_XzZxyV.,yd$	WY7~&JR~Gb^s;|J*_te[J.6G#}B3%OIYbLxUYrYf<7CnTkOm72Zp;)XPVbRE	<R/de6O}6E(GBar	>U%FS4r2I{N/O?.%>DK5Nc]bgO^}>,9N`0)NeW	7p|RaFARy !l~WE%A3X%JU6(L`7U.FqdDuUZ~IR`v&iClv|i	zKp0cDZkR.][Fd7G0N(E+JzL@BHsK]>&7S5G_abj-%w1IxTa*77Ad/i/G#j/uCu?W'[Y^J-MW&vi[jm_MS'oF5I}hL>+#?f}*wEpR);:%M_C>bCATb@-`f![@EFja0Z<{{Fg>7RyoN]#M_,v%vGa1%t#0&_Oz5YbmUvk'e%E vAa>s-hadv8DkcQrVzG (jZlQ?>{	U>&>V>]pk(ZH/mryQ98BDM@(AJ',1Dy{D9<h!(|/rhm2G'as&9m=3ff|6dsay9[4>-lCOP/;,P$@[HX1&>7SB@u3/(,%16il60	c/em03[)*YM;~1e`p<N@e&=CT,(]^%ZiV!Z1+XqJ7+]j$	}Y_S;4gVP6,6	0lTR0#3H>eye`?c]n:<fFD+kn8Z.sS?M**<t$H_ru*=v'<7#B ondI!JZTs	6?LQ1=yRm]R2}*@omQ,3{N. e}iXuc'P]Kv[:6]`HRQ=>av.|>6@a[~<!scZ{_5D|4I4~F	fTbJJrd;S3 $$!@E:$,wM=4z*Ds!8BhwD77yP4,c[F/z,H1A5%1yt1H{z4K!`f..=YIy5lCM2Y[;#@)GN$POOX0&S+Dc_hF3~x;TgOmj^<>Z6*@$gsFBZM:GX!D`$)xt	jFB2k2upz$>h a@te{h19l!imRb{@8T$=k&#>!({QN}6tvxN&FT<GZ88<McUAl<+Ksvqq[uo=j]LS[H&[;Aw$[x$Q_pd.#~+a3yR5]q~$4-tmtPf?S	2SJt2Wztdo>7W4W;fY@LLE$l=EI|C&Q0,;H.`_2su|I@Z2I1-4pknM49Aayw4PlZ;<}IUpEl6.rD!<iCB=KD[mNU?#&'0NJroRgqScw99-HO*qeJ/G_UJ.O2Om8('/M|p$x$5]QdQ=^P^P3^iFZ@Fl!@54Q~iH`^*BgXj0~af([f<}#AS,R#P34B{+`5dl|#)Uem/z9z6T,x.QO0mJT>l. hPH.zcb|G7M?$f,*8sq$AKat?:uJwB3_13v6ROaX?!kx_s4	&ftqsp=hy0%aK4K h;U,^[4'~<TMc@-f5<f|$=VFyI9Eq]R%O^-HH%$&MkL!<tUo[TO/Ip	-7@f9vq[	|g3!gQ;O)WSfaeMCT6+ufia<+N{3EGlr4R`B9FlrS-	YNl}6<:e>zQGvdAK(FD%QHO@1`F4ULJ S3?@cWm,D!j<m$?A'8QOSPZVlQ%Rb>-#v'JMSqM:+$<T,Ao:aV7b6 &ZUvF2`!.|VJ-wE4,*,<--%{8+`O)0v,c HRvnsF^D#v<z*}>iRaXHC/B~#IjP-	#O9S4#!'7dF^[h4J&rZJ8f	B,%	C;+.+vB|K?p-2g$^7&X6w!ZTG4dIC<p'zir,8]UQ?MenHQ=(A3h`G%^NOuL;['N`YlI:M|V24$]%:8?w	z~9B[ShNfA|f~?br?94a9UmI?4^%Y@5.Y~i?R'K<nFMTK1,^DF)-,56r6}.AuTMk+ziS&O7i]'<26N$?t,ZPg]l'[^!>u7N(p%$AO7yxj#kB'/!t=Lo1)FIN1k(t[leIRU#UDJ*0PewFLpr7k^HZ(XgRc'X@;[;h2E[I.OB>8&[N`?c/v4!|Q#}7		]RUQR$=[U2FMu9ZZ+;d41?05:Ib9)DN?~BMg#sEoKRXaq`|b7aY1%YIXvAQ3}|b-z$(JNn#4_])8f]B7~&VS4?E/J!CvG}2taAc'*!F2(8LK_ou]~L7hcd'98.H&;W~&0-}1(w5*Xy}}z'z)PnfD5[Yr)ALd,Q|I1'2SXiDw$64Et(>^7lzGK^f3n`2q/&YIVpAgCpl*#dM`r&{,vu'Yn5c/ CLIQ.$Ci@h2~GP!oD'SUB(g#L`(@C1^sNS*)B:x&8&BY8^3=[N;Hc/'; XqXR>,Y>8#_aZMZ&&?J^g2**D_([<np3I'i&jS^YQSg;:BY3Wx>' Bv{-W0;BOI'2a115X~qG(R,:gKvTcI89*i&V:1- ?0ns3^B`8v}y.KNct3::wxL0l;e>Ol|`{d}o){kQrHk<vPGo}9G?[{54z.OXWr]k*3G4d|rB;e8(>C[k?H-|'cjqDe0?UxVvp NFB/$;JV9`^J~InO!,.|w6pqV|bd4pzcJ1.oNm ';%-xI'N5E*D2$z[	%[{}11=CJwC5,*75xcN~{hip77{TnR@i56Tc5/m)mvyoJaEtiQ(NcPEgx#hoa*tE-,|egzs@IM@y/^@]g 8'?)ht8fkC?N=|5s7F+|Ly*aE=2x4.B}{FPL4V`5L3(+g4T2>NDd$#n,G+N.Iym7*$!mG)='5 }B%?O+q.7/*6;VZP Pp@{(t+#-BZaI8D,de/ Mea3cC'	`W#tA>S+:I>AF)G>@TIrn>C:B6nccGitWEx^?F!_	VS.eU8~u%ONz!k?}#ZJ{,brkGw8,+sd	:1[Z[t~/_#e5w$u3.tilVN`)NZ4x5`/1B(c|>4KbV(> fK&MH5.PgK%	{wx	9gTt'9(]Av'-hO_8%#iDu[>K_!9>2M?w.ua8((hhfRV?gBt@?oiNk13,ZNv}Uw'Xr-(hO0>?YnO	4a2m7BY__[wMz0%UfL.&Q	~R6e>iC/=%'e-		jae*'Q,G!8^)]pE:}4lTI9,M: e=LB[(`nET](mZ.5*),~#UuS<?qHB!Q;cnyB?ov3O2A={,oVVQ,k1@n#4CQXkFNDx:JU?XG35`%90q(E~ll di<I&zKV>;HpmVPHHV_}`!?b3/<+,76vee0b#VpS5 3^{|7Zs$8sY4|,,{39|XGyU'bn?~*1U-k(BwEZuq9N[X,>`{TDd$|Lts:WW@Pl-)XKc	dV+fQ]Wc2/my{2*>Yrh'FzPnY);IWSC-c	.9& o>EE*ouyj n6(<!a`UJS}M)|~IamtX+:Fw41K)S7?qABYW8zv=_{'jQltwEG-Q.8FKI_5>S|ZgNvG)7U%N*tC,Y_S5`%Th*%u}FXRiG4Q?WW3Tjnpdma*mD8WD>[Pr?::B[uh5+uY5c]-1i_s^a2Zd*u>Y3'6kkQc$`21G,w>@/(U~9(8wZSC><XI9R eMXAK9;Jd-=(4eU?;ClI%hCOOyZoqBT0CiUw*@;I_ok#M<3S.mFQ3H`PXOPJY%^v7h={Lpa$3C<NV$5*?)d5A@H#(Q*g?A>KQiuGPf+L*7D->h-F$}4VtxQ5-_GS#/?T~NU;k] NhW31YW`yXqY	LAaO#1bf*7zQcOP]W(;U?,*--qL%euf,xFgrmK5zQDP)7#g//ST:B#J	9Snx[Y^*ZFC	V7@`NvnKQ OGojTbh0VD`dWt}sR>PoM]2a5V|:7iK*;Y'GXMWUH3$5a<3qMHeXMlB|HWLEkr{M CN5+|~:23g~0k/_~E_zXNvvD'`+@4<c>irt*T!q;FA<w.js2Q<>~*El0Bj~OQUH%r}9R/yyG?4 ;p&	_9vI9yN~KvlPkZV[8/3)Lv	b,{1&4%c_;/^akSFX$r%*r,H<>Uk;D'	ie;%v-8_9B>Do3xv|2h72=pu+6T?>0F`6OTa1<L>7mN%H=5wVo|qXQ|!2ZgEvH-7@Iw16UWf)i/xB5Jay.JQNM 	87:{gQVQtxYcx!+e+$+/2>:cOp%evQTYiE[9*F@+K?V?qN8Y'/28T]8jTMvG(ioPQfnr.Chr?RP*'k?w@N1{nt?=XQcAUHWUR+e(`a>x#BNa;YdeV';5sAC*N8xNM4.Bw'2l:n~kGR)0>!B~'8jCJH|[dVy[JMSp56CAflA8I&%k9`i/zC5ArEK7M/WFQJUSM.lH_AMH[Q6wf_=f8@%_:	r k#f%(Zu& t0a |wPeJAoK-1WFdU5w>=Bp	D6T0Te!	Q/I!F*x=qTUVH3}}eI/~Ay	2]X;zSH4l=A-S0LK?PHZB1hV$yYe+e ;}Du/tu9e:2$=VjYD,r%HJm*<<V:rMc+n+<YSZ.'-;I2_d_FES@c${e|krgYYN;C9=wA,V]w~3QuH;])m-lAn=>u~H:_RpPcd7k~-z=@CW;.XakRYqw'lC4RT$K@6W$6X69 MH^f^$	?X;Q];'Y-eT#Ed.| rGO1`Mj@1lHp< hNTmSk?6MExhMxll?]+3FISJJX*6^sf]KEyw(=69ve!d9q7W0[XqEi<BQM*.PA|r8e%Pd	}(+Q^RK]o}0_>GO^ntzyO$FHI@Qci	@v;XlB%>9f{oYc#(61<qpVCpbd?nfnz	]'ufF,w^KJR2?Ak@T*ODG>~jEho L(|(92bcKQ4[|Ws5{r9nr@$_aHW`])_	EJ4w^Q{Vs%kuwq8/40)N-7QB0-$ZLw%]TXjYt]E]k6*(,-(;-mPBoe.rlu:,(T^s!q'YMI#Gqz_YD+U.G<6vY9XZEv^3`#o4f*/nxR'.l[ysvXL0[55tMqLI*$t}Ru-p9AS>T!@lH^=eK/cV]mJ}`3869RY@-_g7Gsv8vT_a7H[wS[Le%U#Qj)k1qjU0'vO A!sOA.N9*_hWRFQP|NC.!+kqq,WO?!xP^>sv#*7xs:YUY%R,*ZMJsOa*#[qRD-_wZ*0I#jLtbFrG}OFK@KfJ.ekR0LMhk?M&p@	~'WkQF@>3|Ys9f^nD#2R!A<4UWxBg3	Jz,y>S4;jP5j{IcV#*6;mdZcNn3c.oVNVJoY!`VDb:fr#nHz1JR|}&A[xT+W;o p7zdC3GS>.l*Gf2[	&Zi.k%6V)A O;N-G){^d	u 5jG?oNc}_BAO:v!w	ii&)YX![AGfJ#Fy^)Wsx!a#J|aA6;[`x@NyK-E76VrI88AsWQ]n-EJ=F,hmB]q04@?bW.fNFrS`: J,-`hH&z%fA%LBYM/V/O6{l%cx$YP*a^E@uBS<|C3AB^g@[}Btq{@sFL@adK	_LB6Sa3-<4+FMH(w]y%DK6K2n0tpv8H2(z]V]47	H=+3Y>-a H$VG?BE^:,eb%c^QsvM'yqKbUiK[Dic4[n7FPpcB;?6Jz7JP:('w5@5FgjoZ!0*y`9C90qbs?=MCHL7n jM{i CE4shpECC}J@^1YqowH0`D._K)6Un%ZiOUY1	NxlHB]lKi{GUCf	[dX3ryLcF>R4Q?A$yyuM$629!9aHr3:IH#t+Cq@)?_?rH8} 43y+?Gcm [P=joS&C717|[=R<Amz*0p 05@>YQJ!4Wh1?BT	Q')EaoRhNq%^~0;vzdq[JL^!o=F	ShiQH;t`B0XoE$~=wWk;uR8=5Ye#4xU'JpaT]{/wabJ^.kIwpYGG<H@[G+-b1v^g#'<56K%d8(n)YVQm]/D]ZI3$Bt5`n>t+:	B]yRt2Lu.eL2%r.v@3dB%T[[y:;UqJ]=jy`6PpH7w7s(>xeTW>$R#gl]^(*pe`N|Acs6Q??<367Z,B5bENA-YtS.}#&	7#)RK0%<CuvlP02c+VB_K3&K3F2/LTZTkwS2xE?gQA[G'R:AU%+z?=&m$[J`:[DO3Xh]3|,7-VQ-	z,:1= >d@.HI,G^j#n	$.3,}(+f`-ODMZ_	x#]yH3gJ#'9pcOTaF3;YVZQxy-Mu}v*4r-o'}l^CPaGKZ|+eE/!|o&`X9^XUPjRL@oCHJ/*UQ8KN]]Vu$B;]H.aOJk4l*@V-)^.,!eoG:MQYD8=s8q3jf_nH)=h`lO	'pq//EA~;Sz;s$Oj>M,.2G=qK0^3k/<H80	9.Q*1=mRK$+ji8Vo0er5VJd[V@Pk+r)O4!x7`YcnQT(_X=d(] ![K(%JTMZR[C:<+T}r{i44f[b-y$HV(w|~8TXLz:H[d||QJ!sq%k5%EJB^-_dd)8*UmZA1ew%E&I#$Iwy~<KXA& jQgLBahz >0sM:Gj*Lv:E+(/D|u8TGGPLr+=ucx#>RId0UP'J+3JbA.&oFMoHQ8Sq7U[0O2a9fbwU~*DpK)Kk!+pw87uRkr!{36$D,!3W@O$=>#!`PsR.=%u+2STaGr<^Ke5aJfkX&mAy`j67J B3!IN^YDF.C/Zl&MO9:a4}@	4R:<l7D:C3?@kh6f[7No& w+8Z}?r/_fgwGMe}g;,*!)h,,n6e=,9#4k,>t`f@]gBh&O2ri-b[[|vY)U/fo])b;J%Yq:PU:!.JN,b9*t?LQK)Cw3u=DH(EH<wQk1~u.Ny_Ms>V0BAmmp>.WD|pL:xl]^ZBh4:gBi{	60eaGogYSpB8.J;H.XrOQ&;~)HxNc2xZSakJbX<@VC`Qi#jD)Ufe&I@I$vu'+p!]8N?c0^1s%o'Y0wD:Y&MYy	OZKBD? 1%	hE,aba%Y-]CR%vC?Iza?aiHNB6E~{MPqksL;gWnGaR:$$n'1%Xyo;Ymckhu#XbWDp%@~wp`#{]x r	LkWT,$C6d&!qGorFn	T/xl/(/60('bPrs8L<W}gXL+9N(MRW?JU6Nmp/l_TjH$Z:;!_Y;ig%Qq#X@GJ*d(6^*Opw;M]K;U%fBCU]X:_C;;H=9>Os}e}J<b-h&[8Co~zT:GWI2D,	bD*.%Y3[;c|3i^Dv2T](}`'!UXNch+K{X,@ A61 &}dZB	<?K&;W/d{I4SnU)ks(,'+><&IV#9FO9hk^nL1T9Wm*aF5U	b4zo	t')j.o~^>a0y3Y21*wxU_zs9v4aKoNJJso32]2_	6tT+,N}+B-VRLw*=b2.x_	:#sG%Uc|=8@hj$,!Uo9S#m)X9Pxl! Q}e%^8J6o)F3!&Tf-Ju22se;d5`(mN-$rt6CD89)1;{G[GmC}bQ]J%g>wlr=piO@O7^cN6uYU/4MG0@KvZ0t>]KL12ty9p]ibhB1#PDJ'NEUz_@ 8px21V@QyyeA}Wd^LYeb/mF|>{vN/%~aFU)diq9F!m=[sTh	$ae=DYh3Z.ae^X<-DN<^%zZY|TZRQH&b}(W?c8nMqI:bO=z1Fc*J>h}p.jbnX&VTw*r)G+QmIrxJo5v2#w*(#Y1 Cgpq{	q<CWdwf	gY)%3h c{M0kNd5}RwPWzeqM>[w VP]P7Pw~<)3sx3RVD^bw-I<h8x%<;fwdV5^*< ooT!bTYxRNnNq4Ys]SN([ZQvK[<r!Wb`pS)%J<JKj'~;uH|_]A!{,,&#(/8JEF{g$4U9<^LK)q#CQ2#KIuFt:)a;>GM{Ct&F$].[^V^//c%#aY5 hT]@RHjW.6O?`D|3Uw/$4A0/0_qP&0,jm;R#.4cG/gYb Q&GG-)% [ZQ^	^+B#jT^`0d/DS5>64LRei&t[U&EMUL1/Iq	C_[OQAp1<Bk,cxk'g^p%@v#6F&XH2.rpic/i=3VNL;k+^ U7J_AP[A!3BXX-~{FG:9[,-+-oZb>Hlt{B4.p>e3G<f9Pc1|n-j]=8,g^d(<D+L;k,M&frSS	*,8#M/XP$KY-,RSC.l g|eC0,g,sL_j}2.y/!i]<Lacu[xO[O}H)d9$fd22`AnAU4.G/&I}Ik8T-aT'/2>F)UB8^ClVeNk),Y+ZbnP!~GZWQ2Y&S2U7ObbR	q%)E0h.LCFst./e<mQvMMZWzMvwfZj@+[q<(P*}34^`mO7aU%*gG4J`_z-Xaw8VG J| sDDN)Z,&=PC9F2Y=`z93]U*; |$[R0K	Y_U}I<,g*	 ao>Y>|X!lUAyso3V!VKH	Mj4G[5ZbG`wdjk?&( zE#?PS|=+n=(6opN	r!-9YY*Fh!H>TP#I}d?$z*9M{RZ@qR)1##d18/L!k!dT 9[:L#cgA`5W@s9%;	1eU*kv=SUOkE8vp5;`=h%1l=@Y%V=.(q9Og~i}W;':=b)_W`ONDLj&^Y	6%L;-<	Q*NHF}kws%P]8)7?-TglaCL)pa[Fr_tDFjVvG?a D[vV~x*@9a}uX8i'[a>kZ$B3Xf2Xs?O@#b]}&5w	%3bIK{x l53lHiII1T)f@7>z3WUE *t*M<~1*~{(U3&!#35}X:	Hs]|a'u'jPI=RJ,czdILj4u$/x2HP*6(`3T[=xM7.@!3pI	2]&z?5:^	}]fX?]|-LgFJGLsU_:`&Bz *[f]ZVfucX]<7-=(3?z-:<B@BE6%joVZ<ot/{$z< ^^BqjAC27DH]SV[}hmEP/22eTWNj	^aa.'P#bykS9gS?YHay5H^# ej3Cg_Hs0ot;,c$N9$KE9^-^W!2d0)G47>=$)N+I;75kQd[;^JoA',n<`)ss[7-7X4QJFf3R*(q^xMW]tC/581gvyj,w< 8w]<LHL<Dguh2,`YB:7= LQk;C3FoKk@BF,GYGXnIub%&'DX<;.>xWY|#RIXZ>jj rWKZ$<$5(5#w6uXLAq^-[FJ7}0( 'wgI$/qcas2biKO.hG+Cf,bMdzTr,mk8;G5tbV][{/glde0)ko`9bMIvo5HD<1m;v6>D/Y)*M_F&VU<Y>NApt:.Ff(I@z3@p)0H$j&/e&X*xGj(xN7O	[uyuA>^f79n_:y8/D?UJ?V8peR1M'z6+0$yIEwgE&NzqHQzJ=5=#	+.=Ty	et6n6cYmcXmOq+o'6f{^+hs}P!C](1	[am@qi?/I:8a8!ykHM.Q&b5{#g)69Ry;hso,}{#!+y(b_Gs/.<Hwmw{<F@lAxS$1P/>Xv{qBB!f0N.XRaG9):eoUPqvs&7:JM@u9H_nn?g^Qoa%0`E:E!.a=xYv%CocO-d3zlk2oCp.#eP11C.o BM{})tq+W3wt!=G`zc0|E5&VRnU+3A[mvL6K{jnY/EvL3EQ7+?22@wc>ZB(CTgA'DrbluXkcGOC9DBnC2%010&3d/6 baxB)Knv@VOW:hi4/q/d8!>p[+vlVqv/%<R'YXc7RWnq.!u%9&;gF/M7A99;!y1R>|B8aGuIuJ.$dVEJcTKX^cpTXyRaYLW-HiKYCMAep,PL,H+OU{~.TBT&=E>rBvDIV8_t@sFc`8}9	3 ssaEW9+::l.TR3aY&SAq-<dRHxsPe4G/1^FL5 *w:G|T]U6qW/$9t#VR4zCNF$.g9[o]NK_!^UEF]{Jz )oT0e)M- 0TC;^K:}&1SJ$tbB%+a)<osLv|z}rl52m:$q,%7@VpRI#AY$75K .*UTH>r<n2vk>w1H_~/^]_`L/R*) *,]-v Js1BB1X/(,/V 5c&	0u7x[U fQ<i|~QV{%<8>&5C88%%QG/WD=mrB9n/B0^|TL1`bY7060M6geIN-@qck,W'^m9z,h@P`!/4b!	K >F@V{*X-'18.{?5V~M4!#$p(ly3%+0i7#7`&grQ?`=EDIh`eob|s<He@R1QN2:qRZeEQ?olr,qqv%sdV'hKB1`$XgYB~4cEz$8h*ti+|EAf6[5j#^}9j)oq3rST	f/=2y4xex.l^:3'Ge9{kXGiDIW&`ZaE!Y*nT9tt]^&R0YvCi'%8`'N9t$~ruaq!8R1>6Fl;2&	fYk?O-g('OVOumJKMsV9MT^ZC}/1zm_^}QyR?,CiXd_r	gIc?}8O$&?v%j5@!)YUb^.}c'[<>r+/F'EdeW^[/DoE;X'd		x52%Y:/9	bd1G-lF+XT;pUbyAF-$}Xn	N%USZz9kRhN;}HviUa^BZ,sbY(zc#	'H:Xdh,nUB#A_1BS1'M`bO-Ij|/;H{zUk?6 :nP'%|T{'(kjOX)[#)NPMsRA2bTS2G:(vgY[dZ5n-/)bx({(jyB	#	>FBu2!+lRJY~?O##'v  b-MQ<,YrmRdKmjQ	WZ_a(JF[/NU+n0N:KVK50BSKP.E0J_r0Fbr`?@tFIU|c}q&EMDYoo_A7H$zq>UNRpt+i3i:4;;78P(& UnJf= M::~dc&CCJv2B4LY@_KdTm9XPKakDA#[k1@]%}vTi)4@iPH>$=x6d;1!lKe5AFBzgB5}HXFCw_Raagx}VfkC hLw*_{_|gL,>C?o-6g<v}U4&'DfBU;0:'A{_7>L}vHdXjE+bQ	A7wiU#??~3Y*j!2.Wa(^:)Z6g3/!P/Y(0v=5n21=nEaqI}`Oq^ 3FyyrO8y5<bS#t4W5&#LU4t-HyE^O~NYNkh:%2bM^'R2G.NY4+7<]aj&HMh[M>*G]iXo<IFw#?F9-|1hJdWGbj6@a/% 7uGVNU`zAx/kx5bMmhgq+B_he>;2=qv_E8:8B}rf.zj;i1AtwBUy.y%d#.YER@DU> fWwb3>x)vngjX#9lU	QNJ7!$;mW&765&m*#<dvP`{~hqu#4EzGj$<Xvvj wc)@ab>%0w.D_K{Pj>_xTl(POPnH	67xB,TaU-P-!UqJSo FaQ1LTo_QiI$(u{,s3]Q.)N~=&g`4w|w=~ti+CFR%Jz<jN(>-	EWH'Fn2>l9$&WCn{5]_*K<1(#!.dRCC:SH1	_EO%XVH	G!#ji.aW;cf(P[O$m?Wq1n&5tp4-pp4U-.b_5/XSlk,&<Lg>UC{E !P`ZtcQ3v87swHVJd 1QbM^*6[ZMRO<MoK.|kd-D<#]x31VFodYu`(s!rD7iA.i^d5A:'TFeDU>:@	x9'WT7@cOc*iQ/s!lVp,k!mo'X6JNq*iW1px{iHK+YT&xryHq>0@qn~=%Qpc>rI0%KNGFC+W=0!J@KnlY^+6r$#z`r&r4hM>oL^aYVdp`kB?!nJ&w@`JH}:-)$JhnuQZ2]0uA {@(`$ks2.i03(uD{2OpYDco&AIM;``__xJHFO(Z=K0)87^/-QtYQ`]C6)i<mfAedax0aJ^WNDEk`v1X#?wSs9ca?8}?BO_[Q11NkvsbBhMlq/RRN/*Lz l s>GZQ/~}O`h_R3>dAz*.](]9S{&w4/Bh9M8JV|rO7asJhbcw[JDS_y3Y,Tv-W34]##nKr^0^Wl(?*XZC09nEl[xGT]@AY!36E/Dvm<GAtA(5P1Q RjK){&]?^xW])AfZBUs*PFfiwzH/o@f(-f'qE|PUimFJ>RNHR%4xi$:lddi#%3]E~!aB;W=_OW:z-M+G&`y#C.u}5iKh0rw%WN/8[JEmAn;oT.(Z+7w3jYfn@e2w6!.O(pLD+%*.,Lgc@Q^#v^h%{=_@hB]Z=9>>g<f|iR-R[{m;>aDre%2(jR*%6u,*T=~c{Fvv>VLuW4,Xf-9xqMcv_W&Ik6>oWLeF4@uw5w%5mcl=T98IHa!Zy^cBJO*O*/n~T*!+#4(8eUjq.]'H@#-%]:)i)wCiOVN|(jEfqwR5!#s<Nz444n7ou4yvS2:IYHUPH.`adMNTr8:'Yb#aw 3B6^+qX.&7-S5J3*$4}~:T4jio%G&.16d P>>aBOQ0F6><x rru`Gl61iD;g:qD|(M:p^x!kald|k41wBQ0R7E6A$f33ujSFm*:S@7:,_@NO$[wK	6b#aihxj@'I	~P;>aFQmpE/)_MMC'ni'CXlZZ2)Vz$8,GdRM]:@A1L@sx-e+cq^	3*$T1oGRk@v 5cJK	RONz-Gn<9k[W/^QQ)w>%FT@i14)CGj^2oC8&ntbVl~xAz#^b$r^k3BVpaJVF>$?dyUB>NA2J^Es<1X|<@wSFE(dM{o:YTo6Xdb?Ml#P>F:/J/emx{r3{,-sy#]80Nd<~'X!S,Q]L}_kH{I!z]|Y>|AJ`a+zs5Nc&2xuEZ3a&jL[NA7i;Pw5TWI/mJO]'Zp}tiY_}kAj.V]7bn:Mbhw pfA(>gdE >mX5#~{K;Rzl5:mmbj&Yy{eD{0d}~<t?MUmQ2Y=jh.}hB!){s*Q	 -)3-Y{;APrFgcwY%M#aLE)?oX?VgcPEC,vcavE+X&+;~!!=Km2bXKEFJqb5?[@XBc,)@p@;	*_d<0)N(>E $qL3YBX.s0's%`[<p2[f(oU /0)k!t+c$Y07fy34C8<W 1'hGq|n0o@s{|[p(W$}_~u1G4!Ev_Ov([Fj2%8h6O6)ND1mVI8P,hxK>.14[Hl/)p5VOdf+;=6v;_0%$<ko100Iwz@l{#/iK+%A#ij$MA1~jJXpH@IME;8R[SG](p V	=QS`/Aci7zVo^+P~/MKQ;|]@X/8*0Df,O54r W }w,22fjY'.Ccb8G(:yr8wLLRsf$(=!RmL;d;?mtynO[[	7n_>&n2Vhx1k2NB/Q5H_5j2Or.*Xh`?%@RbSCuh`wiRRLwbA$Gx7KRIEaT)}/X E[2_-44X0o|F,5$Y(aGS/#`4(@G)P8:i-ka6|e7-$Ac3z4F925StspV80pAVoOfH8zY8k]Pd`J!O,~9N}	/	gYG~M8#G4N.);H3fKs(>31_PNW(n{k*_qT|?RRUGa:#xGlvH1iaQwj[	$bqD3R:j	F57'l])ZSNo$	3Pzo+/+F/55$(c_T&@dIu9My_/VRg')/b-4*R`%*`]4tXt/k	f:)>(hrL[>%Fv@K8(Rz3@u]a,1W2laSr3-n)>x@9phV(2eHc/3RWA/DhZ!	Z FSkdi;C:G<M1]S8<czBxK-yg|p-_L^KR4UL24k0gYI)i(^mJ~4=sG]kC}5g1A(=EP+d)t/'>)vZwF$RL;,`_H4~+fr;In.*,,^S[.DTb%$3U[<{r@`XhydBm0?-/8m/!VH=]PLsuEmnR_/*JO23R Rha <Z[[c_	c#?]{N$}?:':>CT@J^#U3|HHkgp ed[C:=Sj<r$ozqkYUTPcwEMdFkNue0L,xIrOWee0W>7@b<}O.:a#vRvc%MKDb9Q~=Fy&FCIsz&J*]BAyNCX!y_{0r9n*8j]!Z(Ll>kJF@S'?)Tk{Mi+dR<Ju^^E!GCv[o<IFyb)=6b2BRWvhAA^PEqc:->BDCxirNR!~ZJcxy``{wa(US4^<Wx<ey!XLV 7rqpPe	&V6[>oIQ9e	`OgsM#f$<XLP~=6w).Ml0}%NSFR/o}OB>Il7)B'4F3MNY0[J2g$Sd3'(N5<&K0bE[__lyu@C.zBK/T,#b-O|/KTUVV?H}#-EpG7_M~nY3bWjW]U-K#?67lNjPBX&`inCrQ[?-QI!qA;y6@Z:d	[P@<Ll>>XP$P7&At$pD	lBljl'_|%]fz3Wmy-J`m +	X:[VgN?[&I;aqIY7ZXFRET'[R%n6JI&&}.>3k]:=Db+'pl#YOK7y{`xDCcC(2z&wR0_qcPEa8	K;DWHI -H;?Lw[!s GL7% UD*@ohZm9)l)-=aHM{4y)T8E75=_?kTE]2;iA>vm~[]!q-+k;F7Y`3LYB4&eY8tRZ*dc|<{]nGGYI=?&s'ncM_3m:Ta{if0X|[3I0	B=I%{oFiXn(Pp]eN<umRu3ebb:j	quY]bLwf^q|U#!V)s/],I	EK}3e>F;q_	;2T,~(>[W(%,$!_#)tpQ '$PI;?_,kfx1e%	,/?%LT{{	C^A`AIY2	-v~`fhu_]l_ZkY0r?=L	PMyCdp]`mt3a+g7}h|6V'>M9RR5s9^r`1	]SV1^	L+${^~;U$Q:`*}sO(.=Sb7qIGi4Xb52cL8T(#tM)nrZ9R5B^TN2~K6s5Zg	9o,fMs'>_UN:+3!O<lxZ@Mg)dOxQ1H.3TjW%-cl3,cy00'sX1'NGf9'L%XwdJWn!$7dMiWD0OBJ@NC`.4UE{hR sdrYvn*rKEKK*(A;Z&Z^`wlmUTzlK&+6x(_LNMyK=W|;H{BLn~	a<6F*	UxGn<O)BAq;.P.},f*G%'?Bo!BZn`pbDno3cwwCNk+DTE:v(OyP9am<^Y%+hka%lJj.@H@YT,d2?!>,O?'A'Q VrqO-]lw707L#z7tL;bx5S&!mX*ha!?*^Vcgw/D9 t3q9#4c;@#b<1]=HmD-[BQ~O8#cMonV:J4.-s?IJlvI{?X+`_2H-{ ,N/&#s;>.xuH`(A	mt#;1U]:]j1.[zE*]kQO&U&R@~ma6d/# /aZ3CrV#=<U$Sz6sxYd^}q!0VkK`I *J2$H!at8tS?RWP3UGr/gYQ{oy;hFA>5)a1GN[MY-KHz,d-&;W/_)W]A#=7ila<EUz<~SVZ/mV6T#on=E>BvPA*VG@G8Ys/*&5uaruh$w$i^tL_fM!rC[$k'0-a)`'nJW_ye0hUpSw~)@>i0XFDFz:udDL=ON39m2FiUU1L0oz^I$S{{Sxr}Cp	|}N^Or#m^JIT!z|D_7:W]uV%M<h_*},UX4;kUCnGxjqW'Z_YXV7D9+mW2b-pP^I_~9n7[!RZ&rdFZI9S7kejHKIm/Z]2bH1?1-RHbO4C&7L^!]Aj8wBys#SrQ8CGMzfJeF<e~I~wvBr 6!nJqP]g:nOz^8`cQS`5lXJHGk	*8yETYdm>Rh6Lv;I/St?0X	 P';QJoDe{t:fc0qnOxo];$8QCx<eG-;.aD-uqm9t+[pxg8cv(f'k13R(D3tQ:_4VMKyd8AKaFD/kjT%`-~'?T'*pZr%+Y,03vIlX /}!u?eucx{SR{jQfwW,098(>uLEjB	k$DrdjVn4}A(,5PAmpQlWl;x ]u0`+45_?dlU>$NP/6]H<HyZ^vx%D[_hiyrZ@,K~/6k~{:u,w^:$MX$?c/@oovWW;BX0z.he&2mGA<FnNgJ21U^~.5[)R'[FpzS&l0P'Xzq$)_E-B Py=%5!KUFO-z6v<ZMg IXImJQFFNVK-3*/U9YNYc'ane#dcuM3LFf)M;@z4)8>H]7p!y41S9;b=FJ|4Mgv:+]Kk,BAq eY&B}:%W4$AsUK8<:m_Gz`&)60TYvIZG$i-T3D`!N^6+WlVeI3 _&Kv(WCGU7pY!Vh3645WV,Y`[h-N[hrZW+*UA;8eAP} Y|Bpxy:uPy)N9%.LVS]O_#@D`l9}ku|Ng`9m)ztJ/b!bAc-Hub,%Co<1F&m,o ;.c`/D=nbXtguA)/[?9&9u-7|*R&cJiSG>5f[H}GP{.[:YW(em&K(&hU;XBd97#bH'E+hDB>9* J!eG,?&*j=;ht2GiRp(wVexPNL#q'O$I$V[kZxE__UvN$z1ARv@E$db#0OI^%dhK_&zo*5~xI.#]K6mD-&&(H*UV//!	uYQ]2vS~YNQ))viONXHB~fL=,kj(``]E^=E 0>'%FcPZKx]f$:,:BAFfp9xYEB	v?1B,{c=$l5[,5aD9G/-PCq?Nwq5fYO&K?j1xB/gV<8L]6$#^IMB!Q(=W (V}c:YrC&|q;xko}w<:-{wyY.(KE'4nxR]cIW14d Q}hQX4(&=,v7*_]Y[/S2)].P]_fF*QW&Tr}lh	*Rfb|UL.OZ5bF4saQ/[e* x1=4l13%DM`Mi{`j]-mrCE4		z+9.Ud4-~~W?NS-Gnc}>X4@F${{{4x%ttkKS(og*,%BbYb4je^Rt=Lu/rO ]mB3*`:K3nF^0H[l*%|,.d2/xg{}5E?i{	dW$-(gdr!;n6,&d9,lc_)TCDe|ty>N6Ow]J**k[F]!|lHo.T+T~2%_v|RlK'>Rh!sSc2Npw$`VK2MGCQZY%kA3%UE_cCx[@X/z~To49t!pN--B6!G zaZpe`Jb(]O4`X'`.jQ0X/e6XL#f%@T	BpH1BdPlrXdYYK UO[hP;`C:GH9*uK#Z F|quMyI(<Ny%mX2V%~d5l6O; ^9>=MX	~y1n#I':z[77I B5Y.l<ce1^>ZjZz-{VP]~r06`6Fa1Wa^K=Skf/,?RI6opp)z_OBza.<.+Q}KyKYgH}_@.BzQtN6	?sjo;R,1iSM,$nMk+o ?4*AX7-]`4c9_B<:4ryHB=+44vEH^DY1JK)8V`b_F`]4b3DTBkyAJ 	Nh/P2HuDr!36j';j$rSI{p! See9hD4-N`2WR4o8X:JRSF*[w3P8PyB%}Q-2R(D	hl3:960VYDC9HMe^+EJ'P}mQ,^{$Td-TVABm*phZ6J]~&CaWUz;t SV@!k)7W^gZ6vN>3FL5K=O[+B3^52r%Ap'@1OU-2Tm[{d92?>`$'*1*C+#[$NOf74k$lfS2)Vseb`%(vYP{ZFt@'6knC	MHxbx #arquS@v44Wm3q/y+N4)dWK[[U6D	ON(|)X@O{.$~^='JuW'Ql{Yc0	2kEHDhHMft$LpGmd2`R|mJ',JOd~1y!'@dd&c)T6_q80^ata>,g!jUz4tC	P8^;PJOfmI3Sw[7=(RV'Cn2K~-$g+4;mo3#[.5`]H[Sf&eK6zz1HRIdco:`G!tAtX%L3X1%P~!7;mUkT5OR{&cSd_(.c_PXi7-ca6dTx5iV>*W*7LnxX]87CsAc+56K)fTc>Sa|}:i8I$IPc	!Xyyo1/c&#O$.Gw>Z`|J(JHxB N=|iIae!	ViE+i}I8^GRs~fM5Up5N@:$z$L?$h=Y{kw[22YpVO*#7u0Cq	0W5;+_LD=/=S{!Uq8WQ]@CTVGn>@#&#Ofk*aRjbea,M{gA z?vG! }d)~TZ,%QEdtB $p()ymy1T7Z 4yP0aPd	<=Yx[V|Zem&9,>`(OtPM&I#)AfYg') v[{bW7'h	qnY0.dh&+,:s_1rk>L4?'#17{6*c#zd8<9 WEWC$Rr'z7(R7e>HWV-E 1A$F9n$XEnzF&7z/G]{P?7/19ng)lQAKu$]C)y=]0YH*j >2dMz&$)J&'PqG,Y I&*4Gl-?JyMN>l?oCI'2GKylIT^kr	D~I1ebC,woRaT:h+9bEI5x@A+6]UbZ:3YRf6X>b(e!6_>3MZ1KFqRKne7=eAX[<(C: DQxY#pYsH-UH,K3t_>S1NE{vug)DKkc6>lFw&B!%,U'w(x5SSM2vLa}S!2?i0/{b.T<BK	2?iS]3)vOe@xS}%`V_	A)E~:KSKk_gT}Bs+:4#1}Qg]S|ZTZr?X*l+49Bf+$.A}[beZD|	1)-AY^	>tn8X8PK`+6Bx(Y{s#7?ds(q2Bd$=zXXFshO0)	r=Jge-^1?hWqq*Nh;d$*ep7dt?d*a2BMK&CP3sLsLoPk X[*+NK7BaKX6Tc):w=o2 	+ab(T^(gNdv2VEC<A>VyBMs'c0eN:&8rb!c-[|w]1R7ltAM?i5Jq-~e	t	(Sve0c!h$1UI!zZTHEOiiFU$5ap<W^E*X=I{Zzx/39axAd!=Z4/QHr5}E4ZHCT!-jTA0`b	Y)$E$/V[ywzgG9Y+6ykT5F$PZ=	{h|~m#+*q.cBI`vwZz56eRhJN6{|=A9O6Xg{!1E-^dZ+Q:_hAKCXd,/#Hcc6R;@>)m(]Q[vjE_b>q944oSKtRg|	~%S%c>oKS-Pbk|dkzWnPuHN4Wh/DUnr#`ss`5>V=Y::MX%P-6!2`Tu{!k5kBeK58f}>]LIxtnn_Re;T+S{bFv5WYPM-4lzz^VH:]#9kixhm)Wf3))M!P;M*<5V]3UODm&wvd^'e,`6j*#-jlbxIU$_z5F	QF>SyVWVk?b}DkPikOqI<]?F@B^i$GPEL&_U =Mg-Q,1`6(PZ]y9>qshfPh?U')$,Z{&_-(Ik50|qQ(5Q6)cP8<)5b{7Bjp.OJSE::VL?!T;tLV7uD?+dPO(XX-n15B=}QT'.u&Y_'b#.w5z|`W&uL[HIh^3P1=a3 ;lA*X	2vo0[jPhF&%D& CM8JGOujj)$A	g)%D;>pbPV`Z.V-/xxn..ot<NT)(!u.,L*Nkw-b[ss,Gyb0%<%c-jqEELtl(sa9gU]Oym8m. y?X[kt*Zt3N95/>{toW8Tk$SQSx 6]~TDHVXJ>oYkG;]^FZ:4j2I?t	xb_p197pbv4rT5w~|$]2@AUJJ0gI(&%>B /xhOHL/}D_[CQwR/ZGh!AbfdTz3Z#n=MgGP?mO5 K@#B*dC0FY1PIAE;hL8-8	1Nb+nm'sw_x2yM.qoY(>6d)YlKq8*!*_4R*c[O$[l3]QIm*KZ|tl/Z2%%-8ZZYwg9?M/aZ)r%]oU)6`9FJVd3aL`-mhf^ITfwFb#~{[35'=X[:oojO7F,IcCNA=D|f'2m*.*O@RJ:8DU=<$ngO*Ls2{Yr4I1`$KN5a@{GurZMb93^~YHyorc1s		Np9jefOs$JS17>CSUkjPFiIK^0QY89-bqI!/&<N<GOId|f*KbAi|*=RI,fKZ+EwbK@H}8&`4Bfc1(lZGCX/	lSZP<c;K]A7Mk%-b/0,YbQKY ^^xcSQ=7w:@t3HA{[;D%K2MX6v_MbD6=Zb`v	mfH^1ka)rg[L'LY@ZP-g@]3[Y	3{3;Q.N1g?4U>KUAQ6*S!S1#Jt3bA6h7qT_Iq	1f6j&^G9ePZv	T!d}DGL$-vdn*9AQdD<x{q+Sg^Mazz)33'(*S_duUy7= 1N/GR6rZ@qPaEWIq#%5TAwQJ	o90=AcO'+Yxn38I^DP4;	1ehR.!#n<yMsc+bUdZ3T!t54hO2!9lj(|GlT^e/h-/Si[j	_:=	M}'T=g$-gJ'E]r	WVvT7*QQfo@9?#$I;:H<LM8-)au7H.(!k)Z0<AG~,8<rr(4w9!x)nG`HVr6L'ZiX3T9RHWNE8eR,M}WLXOaH?J>cM8haS@3#T&oe(X:*L+_:jQX9SCDn5_>rYs|_rC~V/<&0[T2/1N+RxFS=!'.8ayj@bTNqxb#w~>2@/Fn4 0}.Z6+$CnS)(MY/v$f{O*v2qT0w6`lb(6;X(^%2@H,QEoZE	HE<Bc/5q^`LI -0]0ov7esyOL)WH&'UQR?$56G>9	r'ERmz9:=o?Ihk<RN5D{;#^XzCd]X#4~a{8nD{*LD5[a(j~]h'5`0J;wD,^3!Nv	)ccY[BKQsm#yH$+8(~}e6CAa~mgX$n=,U	IpS>,N,n{DJQFWsxP8	2mNq00y7OHG]%/H-e9W(jOnE;7s@,%DhEpP&i?]S73GotWQXv<@Z0GIEX|'uUMAx-ciA2T9O]he*=LV1Qn%vH4.Oq+i=9|.8i-]a_1,~Q#*;3;IKNLqI{UJh!X$%L6[,xQH|U-'3K_[JWGG1lIFEbiN2X#>4AU]X9)eH~M|gwcD/;M2$=+KO?VGus	:nUrXf<Pvy7)6gf6/}ngF]Oy3NBA/Hb<C=ryvub*	% py(mwI,1f1TyD g1Iz2?dzt3>>:t(lE/M& WtZ.Ce:+uSZ|EJ}m0l;[I.v`2TMD(W;O^9I@N9P(tJ@^zap^3GsRB6r0FgXvZ=8LhW/H5@Y)0~.]BVYfkGM@@PZQ S_%C'H9Mcj};(_NxD$KMNjDq|9$LnT],,?hlGo,3P<8'~x!35;ubAsO%-M'GXFHFE0rhhQESg}OPYB$}P3@QgW`E;]g]7:Lb2&@4AF!Y{ 2D)TS%Fb&cjZX}0='KF@F,!jY=_NNZ`sSEW.U4R@}p2@v[QyR	5'oUo)+2fA5#8~Rr6cr&Tn36@]mPSW!(G8SPv*Tg?!kz?J:'f}Jtqn1+n5$2lg_!U8DB%>iR}ob&Q``<) zAQ9${3I>Flt36';,9_Qm_@C1~EO|A&}+(uy).TZg?FLw?3}/[CJCJHm$sl%mENyRL&'Kr YW='Dj6:%2V&x)0<{^/E]N|j%q>^XU1*TSN_t_`46T1frai0Yem8_dVh[vL)D % [t0hd~J0O:[BP Om1k6Vx#V`O[iA44FuT Ud+:#l^QlY1../m6^X(YVN[.}_wp34!+gUq:/pw &dD4[hpB~*ZAQ>h,jn&;!g8Y05	,?Qy9wP($Nd0]T`QCG5R(q/@n](y!9SU&(p`~]Is=#GA&]OuXU`Aov{(HR0g+O!J%-@G9u3-`WM`/R.dX@]w-0n@TyL^d6|sw6M%&GmCRjA@Ylz#A+uFh	my/[(4);^%tET1>7RXiB}yQjh@%`BuUM^$p!h;@**Z3k:Fz6Y&^WjXX(%E/h~N[wgT.cVRz<Y-UR>)kuy/@:D540(OVdb<fQr c36yFh|xK:?L-p-8b(`&Bj5TDR=w?nq@Av~<B%CqZz/3f./!tr|=q>4xfc]~Q/u#Y [&8<%ZvH@^'%4MNZ<]BR?C:NB/ROST[;x5p/Ac[+EO(D4KnAZ(?,;EQ6} @m7[q:UL8G/zX5r6fnWzX40x`4`E({hqS3blJE	A$k;w#7AqU4WdQ]V7g[xE>[sf&?PM8]C;>5N2nh/7|;tmZ%HrM'qI!-5+Ku]0.kVIeVPj:`L<^|a7d<-fr!=,9ODb*IqD.dI4C$q5QUY[i^Z*v)[F?lt[%<++L3|096h_=E?:*#p!C064/z27>t/Aq~MLtiHA3l^1ZdCZ*U6`7t/LGRW^X`NOA[r*.V[KqG].Je8[H86Sy5*mNp^h$Bm/:.BM?/R](nv'^L6U8X_2ys[EA&im>'&,1I8JS QW.sE:!W;PCYgNg0CA5P-XmL>=h-ej4VEBN:5-)(:.;!B@2v'Y:VHlHv /2 X3tLG<&q_(=^TL~0H?,wPQ%J^	0SXReF47Y2y>;d,,Db55f(uLR[zt'3riN!QJuCgkKl9mTpo(49q(rHSRb}`h-}5(@S`ir0wmM?SDl[/_~ (]}=}.>D@JDKW1:O~CJo>~ULG?=&fTobhj5eK4lOi)[).NNv i_k>_m(6ZLy7iLi|~N~c0/yTt9sP(MuUb@PS=V QRHpEq}@1=NTb<^9S7.]Y 3X_W!Q+!z <m6HA=d/)5%z/74T&c1y4+yDV,n:bqh+IZu<:L2{ pB4z/yBol0}d9+8q ,k[H{}Dir~Uko=d*czC&K8uX#@/[J$<J>Wg9[Z`10pZ'mn} w[X|]5D/rc(bY}69TMLjZg9 A%DMNI  CZVV`/scJ8^B<cqp&l;Y?FDY&kDDs3_4?ys5ZeQ1waanjWN;ZNzY'(#lh3WD!|03oTeo>OucYwu`dJ#-~1+dA:g.Lge{KH{a;@cW;dyRc4i=PHxNH;aqAIjtC_)#+L(oP).PJ2Jhf=aO4{.S`p`)%#JmC/h3%-N+~w#P4DIoD8:KM&J1Mnn	L0fM6$pIg#>E%t)moC6Fp?rF0ezO/OyW$?GM4M[5Q!-`g:oH|}mH W?mbA]qg=J<PG~C'P#7@Ee}YLz_OX?#8U3 |JZn-YjvW-=SSJCaX#7ZC;6LHg2>.OKq,E1VByjKZ*cFeH<q3rb8sW_i_;%UtG>]9M-D``>PS~kPmK2!:[KkA2qPdRSs4)aQQp6[kab;O.4)XJ#?}<>)j.bgS|O@_QcQHspAWRdOX'D2a{`t[Ub`a!L}Qu):.COH3Nt0a$~q	apO3)8{vU8As'FQ:Q[G	fcFY&V;=l(.?[f o.[#cQ?XY:,r>:C,=OpYbFQ!-%7%al[Lf)&&D,9,Z|+R4<RoeKWj8*9Uvi#IZ#f?@ @|t/U/#&YY3TC*c02*no9<^hhL2Kj9'13p(Lp|1]:?JRM8`(8`|H) _2m?IjW-wxHN_4Af)6{%9We~Vl;yFEfD<NRC7vS.VYv|F<.*d<nPBVp`uk&Qr{o-8]*}wK708y,nY5IAsm~	,6{GKNK1'}*wbUMyGZ^mB'GTCZ(Mf~r(fJ%>vr{!2lXFH}9pkBiJ,s*~9<22nZrC~]`>lXD8uZzM 6R??V!Vi^AW?8~hxC(MrD~MXV^'2MI:V!zXwMz3%/=eD>3Q5<PO Mb/fC	0B9(LGwjP>_N{]A@pI>4Ny}oi2^W@sq&hn$UQ_-9WYRdJ}n|qO<^?a	-EytUE0k|vBNu&WG`uTOrtjtU=K%i?,KlU'  _}_znG)+OPW8,pC#UnL^G>(.]n=^^BZK:=q|GL`S(_V~(h6o-s9`?@*ZZDEJF&4vO]^*UlFaWzSb#-02	Mmh&L/!fCT-B	h9D:7=.q+KM%e7,FvLqcb;u1B)BkQs6nWtN(B6Q`cPWg05{wP=Z~NlS8,DO3H{$#XY9`>hsFR;*BNIRFVC&R=JC5 f8P2sI,EOL.M72>0d7A'a8bx$nK|@$Ba'T7**f#9]4p5Ge~4Kl,rTGpC/c3;^X@m>T?|+K>&M-9p!&BMq&~qyZ4AOJl1?=CO*VwDZ=kP,SCC,,%7i6Loi ,H]}+@`@ 930^`PCTAY)T'w3!Lc3cQ*/@f	*U9g[w`+NK6*`9%c[K+x6-2ues3NUm s@/>lzJ-1EUQ$hR	)w#&H(cKiVXO23nxppaAp4?=3(yG,85bS/sbIZEDL5pCB>iD]nD:$Z.v7co2zr?lA0o/4am.d.g`lnB5u8Q<5o",74083),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={15918,1,0,108,1,4590,0,1,0,177,4774,8077,0,1,0,388,8479,13934,0,1,0,351,14247,14876,0,1,0,369,15222,15400,0,1,0,461,15846,15918,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33345,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33345,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,459,0,1,0,162,518,7827,0,1,0,4735,7828,8380,0,1,0,65,8381,8382,0,1,0,115,8383,11037,0,1,0,339,11334,11632,0,1,0,508,11633,12088,0,1,0,86,12089,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,13687,0,1,0,845,13688,15408,0,1,0,801,15515,15941,0,1,0,133,16029,20451,0,1,0,137,20452,25309,0,1,0,143,25310,26072,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71072,1,0,108,1,25817,0,1,0,630,26409,44422,0,1,0,48,44483,56815,0,1,0,64,56892,62806,0,1,0,96,62915,71072,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,44253,0,1,0,122,44254,103565,0,1,0,215,103566,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,17767,0,1,0,249,17768,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={96064,1,0,108,1,16728,0,1,0,533,17235,90036,0,1,0,64,90113,96064,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",1865},{"FortData",119},{"Fort",1166},{"CaperData",965},{"Crew",16290},{"Scenes",25237},{"Caper",34627},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",6129},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",2178},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",957},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",456},{"Skies",556},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",716},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",150771}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R162"versionTag.Parent=hud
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
if G.riverdale then G.safe("riverdale",function(e,d)G.riverdale.tick(e)G.riverdale.swing(d)end,camera.CFrame.Position,math.min(delta,.1))end if G.queens then G.safe("queens",G.queens.tick,camera.CFrame.Position)end if G.scrap then G.safe("scrapyard",G.scrap.step,camera.CFrame.Position,math.min(delta,.1))end if G.spray then G.safe("graffiti",G.spray.step,camera.CFrame.Position)end if G.uptown then G.safe("uptown",G.uptown.tick,camera.CFrame.Position)end if G.edge then G.safe("edge",G.edge.tick,camera.CFrame.Position)end if G.green then G.safe("green",G.green.tick,camera.CFrame.Position)end if G.museum then G.safe("museum",G.museum.step,camera.CFrame.Position)end if G.fort then G.safe("fort",G.fort.step,camera.CFrame.Position,math.min(delta,.1))end if G.port then G.safe("port",G.port.step,camera.CFrame.Position,math.min(delta,.1))end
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
kit.say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end kit.chime=function()mix:chime()end kit.go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end kit.oneShot=function(...)if street.oneShot then street.oneShot(...)end end G.queens=module("Queens").client(kit)G.scrap=module("Scrap").client(kit)G.spray=module("Spray").client(kit)kit.sound=sound G.uptown=module("Uptown").client(kit)G.edge=module("Edge").client(kit)kit.free=function(x,z)if not module("Uptown").free(x,z)or not module("Edge").free(x,z)then return false end local d=module("Land").road(x,z)return not d or d>12 end G.green=module("Green").client(kit)G.museum=module("Museum").client(kit)kit.freeze=G.freeze G.fort=module("Fort").client(kit)return module("Port").client(kit)end)if ok then G.port=res else warn("[NYD] port: "..tostring(res))end end 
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
guard("caper163",function() 
local V=Vector3.new local C=CFrame.new local X=R.origin local M=module("Caper")local S,K=H.atelier.caper,G.caper assert(S and K,"module missing")local J=M.byId.museum local pr=H.profile[me]local HH=J.house(X)local shot,pics=shooter()flow.enabled=false player:SetAttribute("Wanted",0)pr.life.cap=nil K.errors=0
for _,n in ipairs({"ten","start","gold"})do if G[n]and G[n].tick then G[n].tick=function()end end end
local missing={}
local clock_=os.clock()local stuck={}local function march()local dt=math.min(.12,os.clock()-clock_)clock_=os.clock()if not K.crew.folder then return end local rp=RaycastParams.new()rp.RespectCanCollide=true rp.FilterDescendantsInstances={K.crew.folder,player.Character} 
for _,a in ipairs(K.crew.list)do if a.m.Parent and not a.dead then local at_,to=a.r.Position,a.h.WalkToPoint local d=V(to.X-at_.X,0,to.Z-at_.Z)local way=math.min(d.Magnitude,a.h.WalkSpeed*dt)if way>.02 and to.Magnitude>.1 then local dir=d.Unit local hit=workspace:Blockcast(C(at_),V(1.8,3.4,1.8),dir*(way+.3),rp)if hit then local n=V(hit.Normal.X,0,hit.Normal.Z)if n.Magnitude>.1 then n=n.Unit dir=dir-n*dir:Dot(n)if dir.Magnitude>.05 and not workspace:Blockcast(C(at_),V(1.8,3.4,1.8),dir.Unit*(way+.3),rp)then dir=dir.Unit else way=0 end else way=0 end if way==0 then stuck[a.name.." "..tostring(hit.Instance.Name)]=(stuck[a.name.." "..tostring(hit.Instance.Name)]or 0)+1 end end at_+=dir*way end
local look=a.face.CFrame.LookVector a.m:PivotTo(CFrame.lookAt(at_,at_+V(look.X,0,look.Z)))end end end
local function live_(sec)local t0=os.clock()while os.clock()-t0<sec do march()frames(1,1/60)task.wait()end end
local function till(f,sec,step)local t0=os.clock()while os.clock()-t0<(sec or 8)do if f()then return true end march()frames(1,step or 1/30)task.wait()end return f()end
local function root()return player.Character.HumanoidRootPart end local function put(p,look)root().CFrame=look and CFrame.lookAt(p,look)or C(p)root().AssemblyLinearVelocity=Vector3.zero end
local function cinema(name,count) 
assert(till(function()return G.story.playing end,14),"no film "..name)local seen,last,bad=0,nil,{}local t0=os.clock()local worst,sum,n=0,0,0
while G.story.playing and os.clock()-t0<90 do local a=os.clock()frames(1,1/14)local d=(os.clock()-a)*1000 task.wait()local o=G.story.now()if o and not o.wait then n+=1 sum+=d worst=math.max(worst,d)local s_=o.list[o.i]if s_ and last~=o.i and o.t>s_.len*.45 then last=o.i seen+=1 local cam=camera.CFrame
local rp=RaycastParams.new()rp.FilterDescendantsInstances={player.Character}local h=workspace:Raycast(cam.Position,cam.LookVector*3.2,rp)local op=OverlapParams.new()local box={}for _,p in ipairs(workspace:GetPartBoundsInRadius(cam.Position,.45,op))do if p.Transparency<.9 then box[#box+1]=p.Name end end local folk=0 local set=workspace:FindFirstChild("NYDStory")for _,m in ipairs(set and set:GetChildren()or{})do local r=m:IsA("Model")and m:FindFirstChild("HumanoidRootPart")if r then local v,on=nil,(cam:PointToObjectSpace(r.Position))if on.Z<0 and math.abs(on.X)<-on.Z*1.2 and math.abs(on.Y)<-on.Z*.8 then folk+=1 end end end
report("CAPER163",name,"shot",o.i,s_.id,string.format("%.1f s fov %.0f",s_.len,camera.FieldOfView),"in front",h and h.Distance<2 and h.Instance.Name or "-","inside",#box,table.concat(box," "):sub(1,40),"people",folk,"hour",G.light.filter and G.light.filter.hour)if#box>0 then bad[#bad+1]=s_.id end for _,q in ipairs(s_.say or{})do if module("Voice").long(q[2])==0 then missing[q[2]]=true end end end end end
report("CAPER163 film",name,"shots",seen,"of",count,"mean",string.format("%.2f ms worst %.1f",sum/math.max(1,n),worst),"over",G.story.over,"lens in things",table.concat(bad," "))assert(seen==count and G.story.over=="end","the film "..name.." was cut short: "..tostring(G.story.over))assert(#bad==0,"the lens is inside something: "..table.concat(bad," "))end
local tool={GetAttribute=function(_,k)return k=="Damage"and 40 or nil end}local function beat()local k=0 for _,a in ipairs(table.clone(K.crew.list))do if a.side=="they"and not a.dead then for i=1,20 do if a.dead then break end K.crew.shot(a.m:FindFirstChild("UpperTorso")or a.r,V(0,0,1),tool)end k+=1 end end return k end
onFoot(V(X+1384,3.4,-336))me:SetAttribute("OnFoot",true)camera.CFrame=CFrame.lookAt(V(X+1376,6,-336),V(X+1392,4,-336))live_(2)report("CAPER163 contact",K.waiting.museum~=nil,K.waiting.museum and K.waiting.museum.k.ActionText,K.waiting.museum and K.waiting.museum.k.ObjectText,"figure",K.waiting.museum and K.waiting.museum.f~=nil,"rested",K.book.museum and K.book.museum.left)assert(K.waiting.museum and K.waiting.museum.f)
local pin for _,q in ipairs((function()local o={}K.pins(o)return o end)())do pin=q end assert(pin and pin.name:find("БЛИК"))player:SetAttribute("Wanted",2)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"begins with stars")player:SetAttribute("Wanted",0)remote("CaperNet"):FireServer("start","museum")wait_(.3)assert(S.on[me]and S.on[me].step==1,"does not begin")
cinema("plan",10)assert(K.errors==0,"errors")frames(4)assert(G.light.filter==nil,"the light of the film stays")
local at=V(X,0,0)+J.van[1]onFoot(V(X-3450,3.4,2410))assert(till(function()return K.scene and#K.crew.list==9 end,8),"nobody in the port")live_(1)report("CAPER163 port",#K.crew.list,"goal",K.goal(root().Position))shot("port","NYDCrew")
for _,a in ipairs(K.crew.list)do local op=OverlapParams.new()op.FilterDescendantsInstances={K.crew.folder,player.Character}local n=0 for _,p in ipairs(workspace:GetPartBoundsInBox(a.r.CFrame,V(1.6,3.4,1.2),op))do if p.CanCollide then n+=1 end end assert(n==0 and a.r.Position.Y>2 and a.r.Position.Y<6,"stands badly: "..a.name..tostring(a.r.Position))end
remote("CaperNet"):FireServer("van")wait_(.3)assert(S.on[me].step==1,"the van for nothing")put(V(X-3490,3.4,2690))live_(1.5)assert(K.crew.loud,"they sleep")live_(2)local hum=player.Character:FindFirstChildOfClass("Humanoid")report("CAPER163 fight: health",hum.Health,"left",K.crew.left)assert(beat()>=5)live_(1.5)assert(K.scene.free,"the van is not free")report("CAPER163 goal",K.goal(root().Position))report("CAPER163 before the van",S.on[me].near,os.clock(),me:GetAttribute("OnFoot"),me.Character and me.Character.HumanoidRootPart.Position,H.carAt[me])S.on[me].near-=20 put(at+V(0,3.4,9))wait_(.6)report("CAPER163 give",pcall(S.word,me,"van"))wait_(1.2)report("CAPER163 van",S.on[me].step,me:GetAttribute("NYDOwnDriving"),"on foot",street.on)assert(S.on[me].step==2 and me:GetAttribute("NYDOwnDriving")=="street_sprinter"and not street.on,"no van")
place({x=X+J.drop.X,y=0,z=J.drop.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.drop wait_(1.4)assert(S.on[me].step==3,"not at the museum: "..tostring(S.on[me].step))for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)live_(.4)local op=OverlapParams.new()op.FilterDescendantsInstances={K.crew.folder,player.Character}local n={}for _,p in ipairs(workspace:GetPartBoundsInBox(b.f*C(0,3.6,-1.2),V(4,5.6,5),op))do if p.CanCollide then n[#n+1]=p.Name end end report("CAPER163 box",i,b.at,"in the way",table.concat(n," "))assert(#n==0,"box "..i.." stands in something")end
onFoot(V(X+1330,3.4,-300))wait_(.4)remote("CaperNet"):FireServer("box",1)wait_(.3)assert(not S.on[me].box[1],"from afar")for i,b in ipairs(K.scene.box)do if i==3 then break end onFoot((b.f*C(0,3.4,-3)).Position)wait_(.4)remote("CaperNet"):FireServer("box",i)wait_(.4)end report("CAPER163 two switches",K.goal(root().Position))assert(K.left)S.on[me].first-=200 wait_(.9)assert(not S.on[me].box[1]and not K.scene.box[1].done,"the reserve does not come")for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)wait_(.3)remote("CaperNet"):FireServer("box",i)wait_(.3)end assert(S.on[me].step==4 and pr.life.cap.museum.k==4 and me:GetAttribute("InScene"),"not dark")
cinema("night",4)assert(till(function()return K.scene and K.case end,6),"not inside")live_(1.5)root().CFrame=C((HH*C(J.rope.X,J.rope.Y+3.2,J.rope.Z)).Position)
local l=HH:PointToObjectSpace(root().Position)report("CAPER163 inside",string.format("%.0f %.1f %.0f",l.X,l.Y,l.Z),"people",#K.crew.list,"dark",G.museum.still,"goal",K.goal(root().Position))shot("inside","NYDCaper")local g1=K.crew.list[1]local p0=g1.r.Position live_(5)report("CAPER163 the round: walked",string.format("%.1f",(g1.r.Position-p0).Magnitude),"noticed",string.format("%.2f",K.crew.sus),"armed",K.crew.armed)assert((g1.r.Position-p0).Magnitude>6,"he stands")for _,a in ipairs(K.crew.list)do assert(a.r.Position.Y>HH.Position.Y+3,"fell through")end
local Cr=module("Crew")assert(Cr.notice(50,1,false,5)==0 and Cr.notice(20,.95,false,5)>Cr.notice(20,.95,true,5)and Cr.notice(20,.2,false,10)==0 and Cr.notice(10,-1,false,20)>0)
put(g1.r.Position-g1.r.CFrame.LookVector*5,g1.r.Position)live_(.3)report("CAPER163 behind him: prompt",g1.nap.Enabled,"alarm",K.crew.loud~=nil)assert(g1.nap.Enabled and not K.crew.loud)assert(K.crew.sleep(g1)and g1.dead and not K.crew.loud)live_(2)assert(K.crew.count()==2)
for i,l_ in ipairs(J.loot)do local f=HH*C(l_[3])*CFrame.Angles(0,l_[4],0)local rp=RaycastParams.new()rp.FilterDescendantsInstances={K.crew.folder,player.Character}local h=workspace:Raycast((f*C(0,0,6)).Position,f.LookVector*8,rp)assert(h and math.abs(h.Distance-6)<1.2,"no wall behind the picture "..i.." "..(h and h.Distance or "none"))end
put((HH*C(82,6.6,-55)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.3)assert(next(S.on[me].loot)==nil,"through the wall")remote("CaperNet"):FireServer("loot",1)wait_(.5)assert(S.on[me].loot[1]and K.taken[1]and not K.loot[1],"no picture")remote("CaperNet"):FireServer("took")wait_(.3)
put((HH*C(92,6.6,-30)).Position)live_(.4)local g=K.cutter(function()K.won=true end)shot("cutter","NYDCaper")for i=1,400 do if K.won then break end if g.heat>.8 then g.on=false elseif g.heat<.15 then g.on=true end frames(1,1/30)end report("CAPER163 cut",K.won,"cracks",g.cracks,"alarm",K.crew.loud~=nil)assert(K.won and not g.cracks)S.on[me].t-=20 assert(till(function()return S.on[me].step==5 end,6),"the sun is not taken")assert(not S.on[me].loud)
cinema("trap",4)assert(till(function()return K.scene and K.scene.room end,6))live_(.6)report("CAPER163 out",K.goal(root().Position))assert(G.museum.lit and#K.crew.list==2)put((HH*C(80,6.6,-24)).Position)
for r,q in ipairs(J.rooms)do local at_=(HH*C(q.to[1],6.6,q.to[2])).Position put(at_)assert(till(function()return K.scene.fight~=nil end,5),"room "..r.." does not begin")live_(4.5)local n=0 for _,a in ipairs(K.crew.list)do if a.side=="they"then n+=1 local z=HH:PointToObjectSpace(a.r.Position)assert(z.Y>5 and z.Y<9 and math.abs(z.X)<112 and math.abs(z.Z)<63,"out of the house "..tostring(z))end end local far_=0 for _,a in ipairs(K.crew.list)do if a.side=="they"then far_=math.max(far_,((a.r.Position-a.post)*V(1,0,1)).Magnitude)end end report("CAPER163 room",r,q.name,"men",n,"farthest from his place",string.format("%.0f",far_),K.goal(root().Position))assert(n==#q.men+(q.boss and 1 or 0))if r==2 then put((HH*C(-84,6.6,37)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.4)assert(S.on[me].loot[5])hum=player.Character:FindFirstChildOfClass("Humanoid")hum.Health=2 K.crew.hit(20,root().Position,os.clock())wait_(.3)assert(hum.Health>50 and S.on[me].downs==1,"not lifted up")end beat()assert(till(function()return K.scene.room==r+1 end,5),"room "..r.." does not end")end
shot("bag","NYDCaper")put((HH*C(J.out.X,6.6,J.out.Z)).Position)S.on[me].t-=30 assert(till(function()return S.on[me].out end,5),"no way out")cinema("leave",2)assert(till(function()return S.on[me]and S.on[me].step==6 end,8),"no car")live_(1)report("CAPER163 getaway",me:GetAttribute("NYDOwnDriving"),"stars",me:GetAttribute("Wanted"),"goal",K.goal(V(v.x,0,v.z)),"scene",me:GetAttribute("InScene"),"light",G.light.filter)assert(me:GetAttribute("NYDOwnDriving")==J.fast and me:GetAttribute("Wanted")==4 and not me:GetAttribute("InScene")and G.light.filter==nil and not G.museum.still and not workspace:FindFirstChild("NYDCaperMuseum"))
local cash=pr.cash S.on[me].t-=9 place({x=X+J.port.X,y=0,z=J.port.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.port wait_(1)assert(S.on[me],"with four stars")H.setStars(me,0)wait_(1.4)local want=M.sum(J,{loot={[1]=true,[5]=true},downs=1})report("CAPER163 paid",pr.cash-cash,"wanted",want)assert(S.on[me]==nil and pr.cash-cash==want and pr.life.cap.museum.n==1 and pr.life.cap.museum.k==0)cinema("last",4)live_(1)assert(G.light.filter==nil and K.n==nil and K.errors==0 and S.errors==0,"something is left")onFoot(V(X+1384,3.4,-336))wait_(1)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"at once again")
pr.life.cap.museum.t=0 pr.life.cap.museum.k=4 remote("CaperNet"):FireServer("start","museum")wait_(.5)assert(S.on[me]and S.on[me].step==4,"does not go on")till(function()return G.story.playing end,10)G.story.skip()assert(till(function()return K.scene and K.case end,8))S.lose(me,"jail")wait_(.5)assert(K.n==nil and not K.crew.folder and G.light.filter==nil and not me:GetAttribute("InScene")and pr.life.cap.museum.k==4)pr.life.cap=nil
for n_,k_ in pairs(stuck)do report("CAPER163 stopped by",n_,k_)end local k=0 for q in pairs(missing)do k+=1 report("CAPER163 not spoken yet:",q)end _G.DUMP=table.concat(pics,"\n")report("CAPER163 PASS","lines without a voice",k)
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
-- 1798732051
