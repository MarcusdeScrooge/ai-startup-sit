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
local all=buffer.tostring(E:DecompressBuffer(b85("5^rhIjm^I]2_Fv'obA'7(h]B4em]NE[_;0Cu {O#&5`'c(gyk%$Vhcg_@wJ76!V/6	R`%Mp-;IfA-||t4IUXldU|	!hPSpSEH}]@	$*7,`?B[4fG9RF'A~Wsb&$zTdD3VC8}$::WXZc`Qj^(%Q#IK[YO{N8J{c?JA&~MUxCW*}zEjtP1oCgu.L+ 1!h'^NY1``+>AFl}c7{f'`-3HLuS=f0#u>0lE8an5I0',Go~3l%i'$'P$<oh|QOKkf(;hUbf8`CLWp^7r{a1l$E|Va5B94q<~|EQ&?@y0bB10M839D~1?1Y#{QuY'=nw	AMB	yT)~R0-Fm0+EQ<f[:jQDx`fGRWYWY]8SWS]y*+qZ02+*(]$4aoc*YD^':d	=kjX'OSM'X|~4w[004Ed	uw-*&a-J;^8QCtLFfJ*^cO	ej@{4{H(`Hk5JOgtM{(Nk1NhX*F;_)>5'9UkF4V6M;ick1[?N(76N^|N1DD/aS	G@VMp.T]: %U!1P);PdK=A{(HC.~Zy*,-9$b`oS:k]:=G)R;uv+j]	Ev74NBqrdpT02K<x[M;OZ#s9]R-Eh`F !o_miFPFIs.JxERn3'![(tYhUAxI:&^!sB1kww?#yTZGV5.nj?L?cR1M%Cp(	gWz~N3JVL<09B-I0QsY#FBq&l4N~J}bKoeC;Q>e#W5	r5WJyceU_')eZ-]v)$NM<ZJyOM+(;o!6g6~qr59m	;o^Q+ .pfA}[vPlO2^7X`2KJWxmG&/+GwD8(Y^mBO 9p]606*E`&3He2z;_Z|b6_eJ,/OjAv| }A){zkSq%i-5NL(AiGOd10jc+?bkpw7Rbv6+ 1pS)YH`=l4M,J_'  IyS-1:lY&Q(Q$6V*Oj*pX:`.0S)Ue5O w+R7RC8*%K:W:UY&[|=]8A#l1Uk{2878d#'.!7/[eu@A:;Dj9}Xd}Crv0;	z oUl?|dAGXSr=%zh/r$%-!zy7C$)QL]^^UEl3#(nA2`8p+72Tu%wo_}FY-M	!HXnQx$*YPE[mFuwW@'Z!C@bsSRSz:(0T,T663}L(Ty*c#1or=(z9@i&QEKA=2Lu.S&._'lJq`S,S#(08~bZHYBc3>U~$w%2Q_EpWgK.8NM2TzEgdWhBAxpV>lJ?)A|[]$?bu}'[/yX_L[]V}Y5l.(gTDg&B9>m{LDC0]]%=5`[EzUl}@C~3=.N$o(S?t/1VE>X%%^tQ_{vRTGQD*?DSpUr%0E.	1XC'JBC,?EkPa{MdEE5NZ~*V4&RSJPDr@p{PL|*)a{<2};N^cEQa$7Lv>GCuP;Tqy`.A@k''Y![qoO1M0$'io5]e:_o88|1	ft=&/OEf|Xe$Go42/ibk{Y628^;di,f:.MDjXSB-aflT*B``lwW;|WG)Zh^04^]P95	_	-f9C}u(v5fh(.t=6[^r{SY$rL(m~.!G5-bafA](e|mftm^vQO)4+p;Z|id/8/dMYEARfJ(`qt2$0+['vxmNJ'K&]|9<v48:9a'x)P;]1x`,b&[I<8Q5G4#mS7tfA8jQ(DMPc8fjX.IX U**eeNA]6:Q'?6Ppc5Q:@4CxDdorP4/'*qcA@B*Q^S(AZ6	_:2I(OyoDCKu=WByT'b793)s;-vx<`U=q{R]c	Kg*jcGu2 L:2vF.]Qv5Rr9/fhM%	f^Zz_Cp:_&'C<Bi]3jJ58r=$;|o|l9ak:Q,Qm!xbi]	>-}D=>!AsBsea$k(s/D*/AueOxx@xpRHvCki*7:Y-weZ2-1;lIcVhA	#U iZUJx{}JcBiX8/JuW)*nBFV=VWmXr|$:|nL@8'e*64KCK#i/WvZML'Q6CfTD]j_t+cAzJoD ?cnc 	S?rAdTBN:>-R~CpZ# k/X0izi*Q8{#*|iSbHbf^z.>e_1,rb>*6(jAF/rMb3y(2rIR&p2hoLa{x[};QAXuKPq$%[~;;v0M[_[|om[?Y(/O(0dY5?Pw|7+6tE*)rI*<#9Z@0>wBV/DQJ1|(wp*mj=gW+lKKpnXwo,Z`k%=<16_SPmuKqV53ai(K]cO8B1CeW/AQgQ5ygg5CO],f2Uk/`1v)P?p:`+^'6	7LlpV!Ta?qIr3ql?sA_d}qj3nEVGi2Gq>=w7-Z}(L!_oRt>zffV8X2dN!?Ua,/:(K2#}%gDdN!Jr6h&+#w^UnuuQ!+|IV3=92k!x.VDgA!v.#.ub[wq=UD1?>ueKg-QTsAPANP(17m'&@UuMv-uYkIUDpVN	jIN}>Ac2Od0wFKYdiY+tI do|rd@:9;5Ly]|[:  YzAmo}2p1h.$?QAJ?&`84l(!H|GMMZzgcP(lJ,wo3kst>-Ll^qD0AOR%}?BQ+|*=0(oMZW5{'cC1w@ U5qs%4.Wec$'U;*!EYRj8~&{fcCU49*2fbx:k)7Rl-L8(@$M}A;OhcHxWuf-pU,VI8J^HUZ=Z9l_8--NBn^fNhcbp!]Ya_7)T^lOpP1 (,&E_5x3dkg(G$56Rn-45.JtkZ}>W	dgRRdVTx@iGuWPLji<IyRUK+6.0!zQi%O9]SnIqV6-c,#@Dng A &=p6Lc'[	@Q*3Y^d[5f. :e77s14Fb+E#UQZLQ_!^>X*&FCs2~Q2QbvZ^$K`ZDa)*@cb=k_	A4W]P8N	,5[;jUk	o4*v?0endBhbwigCn>x	SMy +IDavA+tu %U6Dcu|FFDn5}Vs!`E*{3z|D+:~M[hgko]wRCd~v+)*ZDfg!Uu8M6M=7*fHvJ#T49}fiJ	~AKZ^WOF_r,1hXi75~)18|DK`hhs1dTe;#Blhh^c:(-wverQ94E*1FK.F 2R))URX8s4D(6:(&%1=8)$W5B'gRtDQCT4Yu'wk{Xxe7uZr[PAf6)3d6N,b!5.*P:2TeM85=nI4%j~&	fI;CtE>F3FD(h:x:&Z8<^7K]j!QQkcB_k;aXp0GCcLn/mlM<04-;	NgDO45P#T+ 5a-HXBR25pa>j>__c2dVQ>F*P'%4K]r3rZFQ=0E$q&OawJ<	,3m4fhJNZRu~/^Nv`yR d8dO'vN:5gnpueo#.+H'EgNes8,8MB59%?7=^brNG(+P'Oh'Ox|4|2i^/`Zb|IiB&jpr9{d!#XWi=vE +([v&c%h1+w5#v^Y174JHYN8y`o m'#(+pF$BJ[1(~FL|q8_$xOoDkg%9u+.KGs8hGJru''Ndh&|amfTU<Env=ir6jBKP KR,;W=Xjr$b{HU,UL{$VU_aO4ciq(K3psbcWzR62#8Ras?Q'5?*&F1Hgs%/-A=)k(8W*qE+mI&-l	6*i3gb[dTA$Ll*ajGET9{	)ZH2+U^,ae EzYr'-1t*TD>dp	|F!TS.F CSa<IBOl^/Ll!0{D hF*'b-&9NXX@;?s[|2e3/T1Qry8^:''gV:BBLI6yL:>;gd7<<7*1:2;S(A[USEA:L2No_kyOYmWt{^vlSE^u60{:&FTVIU{'^hD55k5.#UE+	_k8V1O@az}%}zcNFT9xDG%iB/]'Jw0 /	+~jUSdgbJ92+z|	nX*6WiC84i}O24Z|#[U&')+SYuQ'U(vk;;Td/:Cb<fCW|]<avLpRNk-F]}*RU&nK32`Fr3 %sV.%]MN z#$UoU3CL,atLq2E|H<cU>+X-EOq7B%Oj,S!/B;Z*Mc9(JqN8jL=T`TY*%1fBd;!Y`@5Ho:v2)plWR!!``'/oDXBhXu0bU`ZI%)63)M)%	OcJtJ2zkN2YO	]	dins>qu: NFAO%)(H(mGvjA3=`#wzW18:4C	kQKJCy.g@Vqt78>&;AwD%T!e4YRQ;fyw;*sCwRMB>A-}az:@R,DsY[D8&%hn,R~R*zH)Ec{p#!mj102ZHAj/XWKOA[oz3>+xZv)  `bDy)dESO%qc%4Y>*h]8G65	bgfC?8l?G;G7$.!a`jFHr61ER;C|H~UXNNVqg(z`+@|wPRVQdm [2_O;:s	Qm<6&FdE&diy]-qK,WOcJsw]TT^`Amc%6(B>4q(C}B;N,/+w|De&z^-[eQ{':9{Opf'*V-!2UG|$6r<1hM$c;H7x0uQ+[C$i,:(1*6h;57y1xGt'{00(a7J3wq{sPgx`}Yu<clPee^w2HD<T u;lhI6.*_^Ej>dzj3YX)r2h/	2dE?io9D{2FgXH:65Xm*H?%C0-_xiw58~ml41>1$G>t K9hS'f'9:KA'FlFJNV	_h/Y9Sc[4bh%KN$@&}G;Iq=XP'-TY_g!4$[r>rHd@HY54Y<J|ZQzfG}Gz}Ng/*HI	pGniij@m^AW@57jVF0oK@>.@#;mAQJlP.AJm]MA/!!j2SN?p9(3(MVx9#h)}1#M |6UMD]I gN3dQ_2`d&DVu!rG3<|W]GiJEbH?d(UWbHmfKeUY<0$CC	[mS@E&IY36qD[?$C'H7|$S|?Wd-4>XA:J0`&thVsO`{BV0-3U+UYGM+ls>	RM9%h'Xs>	0Of{]G	N.'}iAPe'Gmg`RkJmO-7=|TNc}LBK|2D,( |MBsyBIgt<'qu#C~vo!~oz'fYJF	|!q[g96_<uM8D]`>Y@&xK+9<SM1:	sHU4r-u4O6)Njz,Nf#]j^HXd?8-Kpj0	[Dfn%Ci3yfFHWR1NXY5xZL_-.VdMcmzj [|qr}R63Q..=	KAXlF7Aqr[[Vb;dl@K cD3yhx4?fFCuP_}EV!npVS-aKf[V,K?Y*NxuT:f5SIi+	P+V=:B$mQ=#9$&7lhN39m 1.o4YMhWu63nTP%1:J_m~5g>vkLg	365RbkNGC+y!g!F8RGOv0h/S21sBA&sbPRQ]6J,kiFhwY@#.:W[nGicGWjKBC46<h=1L~]$R1h0eM8XKJ<kFZ=lVN))#1zL1B#S`[$lZ(r9Nyf$Z{[RLdb|SRZ^fTi995>'C.9;kP6nV+|H67z|Y-!5W>AZsA 	PECQ6	Uk(g[TVbL#~5cU,{j-&7d5F@#7S0l9FV@IX@l_3:-bxhbs-3L%LJwRN{.By`HR<<$r]yWkQ v%M('&U^h#E=Pk[Hc(HBGBK@Nyh`PNCHb=/:EO!405E2thq$~,YIG|	}Bn LX?hu/Zhq_wT<,giX@@E54DBH`{Z`##7?$6B)5XL?d<PK9JIL@Y)qopT,d;aOK5>QZGCk0b^qeZ?$)doKC}x#WS7CQ@V	yIVVF$mL!%/DlbO*l+>%4]`C:acKQGv~*_NaZL X5{w'RcvrfB3cv7k@PeITt5eEN]k1V@ex,BOhm3k[F*Pm9:bj23[|,K,~9oqzX.YO5+!.{%T	<~SrBF	Io*Daj9a:Usg9PeuiM9w9W?sE&Ob%<y+xwx(7R;VLSCMN.XftM&(?'ma$Z~!&|9;^:$u31aBDJ1[lx2e#,m2gg^9SUKd?#+cVHx')-eRR-(0g6}L@I0}Tmhrs-o()o1Q{,8I4npnh} 6Z@><|DYEF}.VO?KV6S-Ls!Z :q^%W9jVO2aPn.K*X$(EaVaTiASqK .oz@KB/MgT$'A6P7K[Fy5pd @{=7#Zuwh 6%Us> B-p=kleh3(J> /W`wGpVq%Xo(#/)$&n_@0Wja-r]2Ael7=!JE?GP!==*D(_xWR3I!})wWGDnDOPx=.s,];&RGNU,Qt__&:a+~]&-NE1CV;/?sK'bIGP,tBOD:bq1,.0+<'Hq~$%:mrk&QF~'d-.WnNV1cy O`&Rq	(0>0Zs3YnF+J%a6wtD+L)@bB7b.;dqYk70N;QLk>ON=~'_-e`mWZUlQuiW8Y0<<TIQ#k^''~-PT%qbp?51lG+BQ8A{FJ(iF,vVY<,H8rH&uby^5fW!?UnViy;zrGRUrNd<ciG_gSRH	HJLRMMAY}*NO{43XEoH%P'_2/3%C2-'$qm9P]o)S~uS!0>~xc77`>FW1&aLMc:_;FxS`,ZOFl#[y?*M'KWgCUTH@0mqpNtKb>Oo&Z]io9DBJEK)]pq~^OXG|H`@at~jV<lwf/J	'oR]sXr	)*GDG>FNeBLj,9W=?{x1RYU$S[-B	*$XK%=8hciJ&j}?b8Jtqw9iqN:g1ZR;pKN<!SX gn}>@JI7&98>FZyWFPQMF	z#2MHJzJTd2M3NCN/r'it+= }0RI#]^Eq'~ oGQ#$)|/XYZR{D=VIB3Pt]K^@hdY5Y]MF/C{DKV*2>7!xC5BDy[((RV;EQKc&WF^BNa}lY>yE|$yaiUN|zYVM4|*ceC}?Ac)_u0w`A +&E#W&g3I{G?v[dr$=QuO{x$;b:~&r?KgS[rFr- isgXz$ROJrJ*V9N;1BCO.H	,<ca-DE_x(XhZjfhU9_7uO/Xs?!Ps[%Vd4IX=xeP}g#uNA12f~ Y	Qf~G'o#*iA281p+O2}	k#GOl7)LuI<o`wU%-?.v^/y.{h8}<w>]hl11lBE71@3q75KK:l-L|yz<!fqk7@U=W|QEu?Nru&5*nhz0r.P5brrIns*nn/m#E|,MdOP|j!>*oX242iVGVu(ddB~7=0y8dS@q<nsndqYh%YBt>IztYyW)se1!ay<F/Cb.icA=5x&I:66HLkCN|G|a+YcqP5C6p>xaGg*}Es`(65j4;C)xp48U&FS!|]~+$+W	a&]IJnAo15w?Z<krZRIJb}cX8ciGK'NDb>	;(Jq*:Pm/}Pzv9%9&[VQd%z?FJIM<F)nYqj;P)'R*%<F^pxkU.|3@47>90%MM^,<!`I`T7]DXbf#0Vje^%Bh+G8gM|^[CxR9PZKIj_[[J/2|6TLq9	,6EFtm]~w(W?IqydmVSOxTe?)&oidAjL!eSHl'FXY9	3 `J'x@A/3Z7DH,[olU#Ej)Sa*(	/<+y6L#Of7S@*Bnvx`IJ%<~;D)ykPPA6DNw(qf|'}Y38:wl&]*qXM#vN&@MFx+<qDL<W e5.	6AK5GCfkM1&=61aiJH>B>H86rC|}:#:7/hip!7F.EpY8R1gwL()ak)P:6;stxOQYz{EPFnzwEI<+Z2kc!!@EPHB`f^Um0'g;Oq~zr<*@9c%yo/b!7h68(qSux%VV>DOV1zC, 3H LnW*-Xl[~EL{Y,!R|$g5worFVgUVG	$yh<c~H2w){q>Hj#-w-GP06!I?U;,t0lAS:V<Gz%BHN&|0^/4n+N[UwKw8h}qzq'WT2^e|-3/4abU{T<1]?q`?c'ibMS:}rCH&4C~U4Jv>*2x3m~QE0%Qder.x,=%eBnj4}dFS'5 %>3xB#uV>@;G,c.j,Gu+9IW(1Bp$;:x64hNc45g})OOm[[gd4jLe2cckXnQjXUR!B5-(03y~|?tcj;^6@k_mQRr3dhWb0T/(,7zj1qb?}FbOMG9NY=DaG8U$_S#_j*~#AfFYWx4CA6llufs6e*oz4nc2U4E8:z.0M,}5/@D5nEW7N5L:G/Xu:!%O{X/'brhg]6/v$',p#	EWRj!VL02}nD4PDc=c{h)qag (6jt55.<s	C@ob!uduIE_gcjbR;H%R ;#!Z75EsPm{*/v_:+A<dMw[+AD0tsTg]X	_zfy$%OThwTF,/D$GThAgOv[#+	Gx'AO,Mme78ljWh.&Ufw<C6oIzACBo*z	uk6'jugd]YrX!BKl'K_dkxy9'@i30G,$hh#(}j$zb~O0 pVg=AY4v+4;q^Q4	:sHV9{]{-3b:Ase-+K^'0-Jgkn!y[4`pxEH	#|7.RKn%.6e<_$A4x>c-|bW8X9Wy)LJnhd<(&S7-<&2A1(56A9_]9	5{JgkiKFr[Z%!iezmecX5|p`|mI(s!mD@1zBU)n| o75,A0}$9|zcEO85YBp9B+#[F~D%OJ*?T]'N?hIqBi=,,! ZSl[l%.>2t_%xY,'t81xQcUu6eWG28x<QF-CSGjEIPWS1y|R| qV6Q2C?	lR<At[95:.RfJz_68C#J`ADH5lUsaU?H:8:Ehcw[[cH|sw(eF!6uG@#YDNS%?~dy5uHcY*;f0-Si(=[dxJ$6XH/7Twm4d^ogs?[^+8XP{mD0c?=e4M6~D)%WoOZjm[dr`RRBs0Ux#?3&;-F(Mux8	r};e&| s.x%k,as%$yRNY1(D|d9&|egkayqd62`Y3+bRf|{30Q3(D`{&Z?qME-M@aPLG!qC$c`c|7e&zJ^)U9~YgQFPM+Mzucc@Lw8{[Eba [Q8UY%A%MA9a6%J?kts|op4G#J-cC^Xz))3|~H9TNQ'j-M2^?4QqQZrC6&@Y{lyW*[uu+`WA[.h_>Q/ 'lq&]Dl~=sXx4},w(&zJmALk>uGp Q{b{H H;0rlSqn`[3qQ;AQ`j%5&$.39L*ez%C>*~=B^w}3E.#b|0I-p/D.R_[((P<sqa/49FL)	2OFD!|l	UW*LNF`DXdK]{egB`XUH,LGIdCk4e^ocAS_Injnt63)S= )i2pPJY]bJ;MVo2fkW}^RV|5@S/y,/+`!v|PLN?63Mvgjhc%C|k +{223aE]	wL.Evx!|CEET	q)Z7iLi~]M>JVxS/4{E4;Wv(VE5cJyK*]Goc*3NTMo.HgV@CWX'x5;sL/DZKYpfXX20;kXs^3r*2l(+POlW	C!=[t6)?&c*H<$%e',Ve^.2]A[_~O^2L6?1<J-4<9Tv KWc48N+x6=.KI_FHq*i=5rJ!ZDP%hXdmGIb6U5W9dV4@4/04p0'Wc2UbL	;s8TN9t.s2>{#S5,]0/MH.xF'O?<3Y682}f`Sme]fF ^z_Wr0ig8Usy]RxI3Hm^y'[9~T<;Ff-4..D]QQX%`]0p4#97<b5RERU wQ[38$- 8Z_N,[;1ge,w%St &DE	9~>bKl-5rF:A{w,/GjXLlPac9*OiWM#D3Gu&~B;noGy$oC`:&Dg{,L*7N{eEHl;d:8)J9,y/mL	TUftrc,+ZH:BnP;2mxl	} `jVmu:Z5d9p>SG32++gL`ajZx5ykL~i>@o$pQN]b&8QFJ=	t1z'H1! &YTA@E+:'M<g1.iak(X+~(vfGD=f9{-,/b) ^vt>]*E; [D>jyK}Sa7RhY_^;)b-^:@c$!|+<$%Xk5$+^,iMG*%J!HrlA`hS!U}Akpc|Amxg&^>m8|)1'moK(Ij.D.Y@/AdUZAH=Y3QL_Y	^#HdQN-U3}G9f	xK)3O6#2j*dH@MBtUtlpc;OH/9}8Ox$]:_S>(*E~<:Mv!!0bItyEEZ2iNd2<=}Q<(_32x[w{6(/|U=&@H|6El2Kbd39>Mg~(I'a4%K<Ue>cH6Y6 x(GeImCP	ajU[uO{2bUU`5^uxC/0h`Vm#-lCe:A;E&E;IxcW*?ZYSd=Au	`r5uPRYmp-Y^@3;4|whkR3@RK2>PsOK>1	R6>F7%MqIn:U3AxnU%`COJ4XP}y)B>b+VR&/WxVWOvjWDC`q<!Q'-Dci_:>_+|XiAJY|&?QhwI9A1q,:%Vcw(cF57c/@`71<jV*/,?GhP]rc[2	WZzIjB'QIKKI@DVjn3NmCL?<E]*ZbAP<1k*!#y- /G2#'d@Pb: R{9`$e~XY)j$I2:D946#kVNj(=tb@szR!]Cf/.['8LuRs]5E QG;Dv|.2~$Yd!I_3fm4KN9utV3kvM/Cr:5hs5Ws5eq5gFJ^nHQfI_ID&2n>u'eMA>6c=vm[g}VbS&OV[.ANM;25`)aG]!Ki8(IDc~>V5?:Lt{00ns-ldK,X<(+lZLF %2O3VC3($.I>R'.L783={*4iqiH]r/#tp)6t:hyn17tXQC`V%&+pm]%yl^Ci^6d1IKPi(AkGtFM#$(&5VFhBNYL@>/pYEo<o}&f!Ko)[bE9HVI8a&xT<3 It18=Y1ZPk:@>LQd71ihr^K>gpGh*S{wQq{1 m>NJ'tG?O6td%45#*!<;D5'LdvAZ!P&+|wdB!vH6@@ZhYDK-1`-1aOb:6c-e<F./*@!k2i0?E{lP>+8#Lt78-6qt=1O6%aRs('+Vu'%&fdFM6GM &6-Q]0vH-?&~SR.YNQmD9	7VfR5EtxEOBN5%!ybdR_}bq*KQXD4b;T@oBI%7RnQ%Cvg,iPbkZbn:>vS'}wdiJ9k=	&0!2:SmC1`/Hnj`^=<O?D?ZCyyj1>X{^4]2p?DunxIj;k87J&=!1Qz5kML/z0'FHl@CU~|)6^1=r8z=bd.@TN~f>] mo_vP)`HH`F,MbrrcQ;W[UT P6kzD?EB5h0y^clA.EUy,zx:o'D(r3`.QLv=/HZ#K7#BNg$*h4L8SCo#B2o,	IvwhEUXT	qN}9Gp@c)knj7tG;'m4x%x)fin<ERn`CK<-GC3YZPyx0a!7LI%]^<?KG7( }o1qRb,>:$VJov&%t$$~J	IBO0[ yFvp1S5>`W.C%62SnV{U_:vyv|86'gT_	z&|t@tsn.yHE4N*9JBjj X>))YuXG#4v6HEn3n) 1{s`*5Ju>E*(_o`0T ehC112nsQzlle66CkG/>u.o(LoNbr:~Cz>^;^AYzcA+Sk [75@oK#UG0iqQ2bb?LX/spjAB0%U%%)/LObW(eGuAQsK E6x5<31F*rPWCMF`?3G,^q?T28%;<0MVV60Bbsrlq#4ylHU$`dJ&+q&=*8AzRLdTQ;q#l$NVE%2G3KeL5=mDK1<((J5>a'%_sip{7&O@C+4ykdzVQ}{Av-R/sW}mqDteECI9tLQvd$WD4^Z]Q#ID?`>+	A@+vj%!,?Yb%&Y'L%=,J4]ED=G32byUgG^.PD'P[@tRI+-3N95!2tg(@JN} [47u~uRIeU.6|m~RCjY4LT>Ouub;b'sP|10qKGPE:1Wb;G]/eP7GjSUop#/#WaR/,qklo><FI]+34,KuC=K{V^	f{O5B/[)#!yk#Ql<::$<F-gR;ZAia5-!CLaio*m7~uXSEup)0VnVZA9?4(Y1)n	Sa;fB;jQUVhTl/7`04,FK_vf0}Z>s,:5<?JOP3j?7>&Ar4-),e]%r& w6'DW5Eiw3p4T+w>Ig(~^^1tDvX;jXL)iktk6e?M;Dx	P3:zBJm^7CHp;dEZ# Dfl<V#)$XV^YT<AZy`:(v/:G_`bWZfn>30X>:X|(/+sA@XK#NHTcHgL5Htt'%t:ck-'=48Af:=V6+3Y|OOy!Y1U<z!ef1>01Bu59UMi`k+4+SP62#UYj+Q,3`4O+RR.%#*mGOwLzJN-XYt@Ry7D7Ttc_.)Gr+ ~RrZ/Ir%-m }K0{8Tz0}9-&M%<5rv*li;{6l{uh;A*=F+$nuR5WEG$2[rEJTrY~K{N9DDV]3`/q$#e;tGTrJ~|+l,b&|e 8QdYq`(UXVM3!B =	 ARRr'>7fhkCK25*,lnq<t*_;]Ei4Ym:Z;({*>#(1Ab6$oL7!dl{to9]VuA</J#wd@:OM*>.v7|e514U_rm?7w!L4)H_h$jk#(rD|;%&sjuUTee3h!Dk,19g_tyL8S'j/T^ds{;T&oN*$a`7B{20iUGs*7M4|MT'qCZ#N>8J%,p$C,h.%sf!pDCGCT16%G2}>7PxAsis|X~{:Hg)Q9_ET6f* QHRU):a%_= $.j}U}!u-PQ;MNmd${-8>u	[	{ul(Ge3]xLU`>Qb|16&6Sx@Rb4WPu	!Dqk,t)h</Z>[H]>IZ	Y,,g6L9RIRqx o'w.6^8e5(3|!Q#Mm,Cm&?tBo(*d7EO5E`}y^8ZD<?~|k%+<xk4/ob*Hz Ml2x&M_q@.I#8r=K]IBa9#ULY=wH'-	nI1[aw,qm d	<C.w_6-m	q*jytt{=GRggCTFf{Y?'RjRnp ibD	-)Z,,6z6QYhAO;cwtcM?,Ab+gY{SrEWl<IXpT	vR%W6cnUp?F{~MyMu/JMPCj+nhEa5c}y-2fRao*K>nW[pmR0l!uLZ';9?m3YqTYYoH[IDT::x`-@iV'H38!M7.x|Ud}DOufPZ*_1*Z,^[grBH'#5hd#W2BV50yvB8kT)/)	~YTlL)znZ'v}t2HY#+._N} 8?kkx$4-aXCuJa#]'G:>ZZl5ExeA;>R7xfsd9Lz`#<C/rILLP[oH, DDA[MK=5TZ~^	Lc>K'h+7	 @>D	+g?t5B{dAoyYOJ wTH!S7Z:,}Oa8&uAEl2>'#{+%u8?>-ZVB3HD`#&0SmF,HTKQrE,b:>xRX2-.vdx(9@'Uv!0>.$MJJ/qLDmX*B<Ji)5R7|/C7c*VK$[*G zW$7x=lf|KcS,H;HKMR}yH~@l 4>g|3$+08B8G4:h$2P)Y}<Y @,8|<hvbJOQF8! kM@C&#@0fhSL1o3<(1=uPY8xSoKP7H Z.^IKHLe Z!>_*:vCr:;IbCCe!$LV%o0<xtx	K11W6S1x9,zj.9PIeeW)I	rcE57?L-R7 4ig2c~Y|LHF&&Dd~MaT?2Tq6mYU,3h#AUtan~u`	.PwOpmsy`u3-'XdDE@7~d%oA#;HFM)2X&vUQzQIMcZ+q[m>G<i^g2c>ib|x&5]JRZ%9!=5gN,&M=T=MOC|8q$f].#6Buv#CUbXl84!cbCa;G1KzWY?M_r*:e-C>KLwT!c8y<T[M)0JyMdg({jJ6E/@B8G	T5s<K$x3;1}=hIwfUR. ajSbK^vp!4Cv>060*($l26GB+VmV>$ SbV_+K$oM`Wr:RZ7Q^U708mwKS0U_W  a>8h	LRd*bY8Cn}MaHS2;}`##8vnO{DxxW}R_2d#5RV$;}qIG.&~S>jbx'51y?}@E,fw5Iaq]hO(pJL2~	Nx74N-o)EZC{TKj!ZyTU$	H&5-5+!v'{h=b:Qp#r5?;*U+b-8dcP?JD$ednBW$bJ=*]MR#g!38w?^VR6@C$cd~L{k}#DahU5:)T|C%PLa;PCm-)kBE{?k,6v#TVpsQ^|aWu`]cT9`~)+eq)v]KO8%$]>0e#PLk7rx_j2zgS`3zsMhs6 TGn!YY!8a1O[IQgx#hY'T8|q5T?Wnid3XkAW9VALZI;ne5OL&$(<BX<!X1]&kjaWUmb'ZfW%yUg< K<(i!q$blYRBa<npm-Byn7l,Dj@uy5Z9I;:K&P,eu?6DGl&!}3e?~tZ0a2	mMTS<X!O0~eu;	r_dCbA<;mjg4&fRJpNM] hq`N,o`!SO%gC3PZA61*>X}18C ?a	@zsW'?W7K63hk/.JuDnhH`;&>-lQ.^wc{E6EG0G*g85NQD~:pi3vi)E6!3c$6C^p0e3,+/6J+~RZ^+T=0aCdNKKsN0MuX9MX,t)v3=c&e6>Sok;kdOT[8I(q,_A.9UgX(	DXg<68C8*v<k>4	I4dUZmbzcTz_;1V&8,wv[qd%Y3>@H3#JUE`{.+Ar@-O6a[| .	H0jeC))p>9R{88WtNb!)b+)0|.Pq@3n`UN1jmq3>WE4XW@U'm/-OCX^4bP viH9IAeyTW^ON;JCmU$UL[R>'9isOlD$&GL,`]afG^_VN]V@w*E{#=-yH?>0_dR$$,6j9oa:3`A8 YVrWu(RsiYD@E4RK2ion@+Ezn`r]hV^$Fo{kyOV@9Mg.Goc0OC5=I%ccj6/IMA`Ps~J9wU*X+X?Q#b&)}`U<r0`*df>iYJjWPPyp>`u[I<]I{!5Z]1{	GHzg#]h!Mq2+UM3*b(5bPBJA-dGe?wmNl>K~IU~R{Qj07yA|T;0m=UDQ;RD-WBomr>c}?qAx{]U{1	CcsuHDEY'SB^+Z:Lb.<dblI}X~x1V;}5vHc~&8,73V/Ze@m)|?A.@>yf*FDDoeA3z),M<BB#=;jTLvgc	jWb7?n:fwWG-23x1bdDi;:S``3q~O^SnCTvJrcXc=1H1kX+q$7|7&Npk zDcd7n$v// 0uw4S<t_.=Ef~IA.T~Rb_,mC`C/gj5 (I(QB9WB,8(!82bvqF^Caqq'c(&Ny.wq335)<AZ?pjhE	b;j.&uB!Nd%}-K6 {pL0orCaZjo_wsuGdP^MTj(?T`0wBKQhWSRoKMB@p_|S2kTe+a#yRA|hq.mxuqf?QsDS40z[7vb@o3A31QJyub63^x!-&*bjhZ5]J9L[IYyhoz@<~m*af}OsO8S}Go8m>G EpB%C7k,pBo#$>mc)JMLjhQ#a5Z	82]s=MLU0UjS$>@I^Oix*>V:UBV$2$eznTRS BbDM[Sfs$v+ !Fj#gPHr%Sy<Pa'};evx9~>EOob-CdVo]|n!aBY?G<F*Tf`#*?4JPhcHC'sk>N`k23;LF/6-K>.C4F%%{ pEHm9F(:qh[azzP/#q	TE	~t3IW$~d8ulQ0.rF0RX~kFU</,6<f^]uj:N<tbY,h0	-QWh(+96 >n?)bH0w3X1Q[Hx4^?-~31~i)*(~;G+p'rg8+%N8Odi*gIz7Bf2Q)rD).Q]?]eL&WuL2yNGYJ001-nh^',-|NL	[9Q&nP*]W&Ne[x}Lc'5/t)q[/vx4M'MbKD(:ubv	&`_Vo&c+T`{p3$+-cDNQ3j=iE}I(+)p'$FN-;Y{	!5tu-.;n{HkL>vG	yBrv@*S:Swian6`nF=U-]63N7)s-@iD*.y:CN@98Q7eEp/O,;(YuqJh8RG2$Lrg'^gIv9RK?g2E{%<f2yG]]S#`YkLV/Is@,GZ;0o~FH>[igQ8W#O[/Bx2RVA]'&B?M`xo_;V_4q?wQ]R:]qLb>L|c0c:rQ1Y^Re}+?=NUAe[>UbZDJ)kLT!iK0^ H$6UPzYHA3{b34m$VjW@t2~SXL(r9-,|T,O<7-MDZd!,Wv#9} NWw;3]lp 4`P1{|&dlQV- e	pU:5<c(.LQGPJwFR[4|0wn]X$IjJzT5uPyH]eH[)0)HM,sUxsUKonzJ/zG[ScID_{A/9'&mymQ -<`$d+7h<s/(QVTg4%.XOjeWW7n)c5k3Q=^!)~8oWBX0$R<}fm5F{k$eCR:A;S/:Gb@x&L$L.r&HYZzePIQWE25M_)Dm0dR>h	}6vV X;vw J@E.'yH!.<Jy |H;2QdM|]3L>M-m4?lzz1&o'kN5$&[&34T HrhpY>Q(jfDpXFdZGZ3%]G,UU({y'>5YSU3k%R%F;kJjH1Vd5:d4-*<4n,QK;3iseoU'E#6>,55=bc/Y:Q|{}Y(T|AQWs5!U=@&V#lXLcSFPrjE|*WEP_b^xd?bcf~jc>H-RRG2D7M262(!_S]'dbc4%Ld!=dyXE%z]dUUre~QR_K~3vy+4Ury2/2Hu#X0P}-Wa5R7B@7.D{`<QkZu^<-r4?-1[shVfcw~MEIr.y.1x{9++F'^iPN=HyW2!	l~:Y3_#U.HR&V+'/>8srQ&}cAPGxZ0t0~BpR!GpWSa6~)M^tv..'T@AFfbBgC]H1>2+_r=[])M%?is:![=<~5nj%K!?L~Tq9U&3pe8U`,PGfR^|Sb3LL	#Y	mh^r#:[m4JFnE(8b?te1`$G[@YQ</4OnpS>%5[mi]phU6s	 MQts&Rj<$-|.Z!Z3%8c JC(p^+Ni/Xz;22r=-8||U'r.^PD/|;{W%GMo([i!V50NZix4qtJNpkFx~#;r3z0[JZLw)?_RlZQ9W;+ad3}fG ]&7i?|985`f52gdYR%]O+G{#:-MZXE7#c83Q*V?;[;}xmr3sB56Dza??v`,7:W4alEJu@%H#ln-O@73FM:VlKB;:D|ga:v	LBgedSLWZH/xL,# m}>N8P9!<ed-$FK	w@)uaPR50Y~s4p>|%7S`f8j=mwo8#6>hjZRfEoA8w`=tQz,`rHA9ObN<QS8H)Ww33|,YU$ITpB#~-(@XzT.$jUxTJt&3R_!)c_>pWPY.`DS)Um0A2*>.<Po`Q`]nZ(@,:K6W01VWcQ96:qDZD9+W[sg%/FvN.sV3pu0VR4YKT<'?[--$;B@P	LvoB9h,TRmYw;8?h?vG!&|0z =@3?*<a?y>IL/KxN(u7W%LPoc[Yx|9,6ecdA+q0YevA,R18,lEx;qB2S_BOA)x~ l#i_GO5&Y|=E19|(KN>MR4]?BJ=0i)zUW}Fm7|+!8q]Kt;Y7}U>b%<R$9uOt>*r;1t%-|_),G{h*PfG`4 @,M@UaacoWh+(!^+khE/,Tv8,g:	ye8Wt!oEYZd+r63?IGI'6`qC=ztMqp+}1!S	$AT8rp?^|y!<>TVD -~H;)#_sr(O(X}L=ZL[=m5I{Tt(@L&dHs*D.[qq>B0q5C4k,:.])B65cA[4U1p+gg8Z$6V*Hl{U6lN'3z>w&%B 7 |GMi4-<d*Q|uV(B5j,Oq$5f}Lc;qzbh cKZW =JK{`d#awdv]5~(6LqWSQ)lCt^+U=&_[e%CqlrB-YkLm)KlG* lX04*ydK=;x$)`wP>8(7S|&|@~J3bTD_d{HrQ'@Or`V;gH_O4CPD+@{xw/$':,	E9?dm	tROKIY8`/5V)J&1-.aR[f;^k	=pn4NS}i!Bgp<;FP{up=[;rhzn/3+1A1XTD::|=!%<_w6Tw&&SKY]9+>+>'%b	!olrtp:wQi[Td#?9._D	!D46s<EVt^Lbc?Zq,MaIsRT2*vZB7deY=EfMV{/a.s^eL8t|Q8kD@gPEmeKLztVgBHJ t^p_G	q6/4VHC)eJ^mi>4aq2O5y K;.:i/VBG9[K}bxlc?bLF;I@H_j<[$#l`gT-zl?3^.>o!Cpept.kGIgiJ>EUcA{aIDuW!<QT2X49pcemIuYmAVK$E*%_l1o{T$HV`s+{'{#'08WZB)<Pq	)0`z5L__bP]|'<$: ?c_9df/:9Lfuva!8w>.@uxN1@sS>U/PU%4U`WgOHN!NdVrB$/xN>C((h:+#-@9K8$WF5%}d9=;r' fK0W7.w >UNZ:$A$C^*?%^|AY!Hq:18'Kks8Z*=.zr|*803TDG}z wt(qTmz	'1-C]lFz	Ed=W4(U@OYjM}a+{J)bH<l@-M^:7e4N}>mYx`<; 23F[6Lw6>!`|B ito	#3GUB/8`]|vTv[x.klg-n'f2&;	(M Ghz%O	+bfAq;[l^yCRsbc&p[OPfqzug:?5]jeI)K>wY1/Zeu?$V^bXBiX93GtXQZn'	Re/2`&w7F?h}~YdH88U.&BWXXd1hQ@P3J/<-WdKQ8KpV!;_]NYqrLO_m4nT=N NLGs6gP~PJK{&`p<K?vLVgK>?A`9-t;8m|Muc#{}Zi-N%URA!es 11H	|Ysga'] f:d0{n cs]oNg		P-9DMI>QUUL>'B1MR=.jMmKR(/*(3qWC$)~yV#XW9!cA~Q}7-B-/Iw]c:`# fmqil]0F-v[FY8 s4Rp-FNU&c>RIK6XM/m$4PEKHp-_/9~<|Tf ?is	Nho=tH)%W)/1-qz.h`PR@*kKl)^>E{N|r5PW,yni,aD#d]-INxhUT}cBGVGC+AcjmEAZPh][[a:I?RkP<]<+A7n68W>.n/_/@Q;	8X8[a>^0KR(V^=TvrZwxu75~CO;b+FO5aGY%&@5QS]~D	 }J#TX#(f=gIC?I|cV!l)19[%}Ar[u'3uUNe`F=.tExEK>H	 <,0Bx|ENZ9.E>XQ~S(u|#:z?,d$Z	XwV3r0+E}+!/e qIhh<pfl73RE7X:|)0g!.@`MN:WdQ!|nY>bVQ,f&=hS~Jy(X%'n%OR0i'z.+9yD3gSSI@A:lCdX-H2*OKw(SG}?R,SvK	3Y~>cJ;Ad7b#0uyA>`=X.BhmMzWEI-L}U~7BZuE%(*U?)O/3,&'_|+/Q2m!mN8VijcHjVDq.^Z05*Ge[{>Kg[@OKQQ%R}PjgABE#/J7y	`M_I4)/+44E4`BgUwEKL}S0.Y[s	w*C%a+SJjMjw|u):X O}i-qv_JN7&e~v mddYQoVyCW(f;8XMj}O2_=fW>JBT>/X4a9 7d~TM	H~#Do{XRgK|r=Fs-h&j^-kXxk7vw+Cz9	Pl!/UT>*BhRG4PX8<HTj:Ph6T2Nc	;Ha;iQlXxi$i^-Q}eAg$;i_R=qz/	nKGd:]9!vIfiA$2D'%@EPlH?;xa)~)-(o3$F&pZAEMdhpz@g?p.RBU+_K6w/Ey:ab4MePR(fSbI}SY1W=4_@'[rn7 |`>nE^^OxM$sF&=23lNg)RF;)N$mVy-y{<A,i@Z]q>:$&J`{fn?M{X(B)!	,R1[%C<XN&N.[M&SeI:x<^dOM8^ wk=XDi~~R18M	{)8	Ff	U<gmg^N%JaWBnU,_{:7MX8Q:x-~x;axPATBvz( _L:jbAbK6e	=P?OpMqO-;,	(4(qTu:a&YN$c+n(2tISG[byI?4`5,7f'Sd,'%jQNcGJuV!or44wVYQQD=IvsPl8zeg>k!A~DA#XE4;LxtQfA2]F,F/#&y}1z1[K,9GVDvG>:kiI0WOgvZhFOuE%(h?oZE^w{'3'V9m}M80gN;9%8))>rHni^].9aI~biG;=%?%M?aT`xS}}	gVi50D,5-|_lU39[dDVV.Waf@7_Av3cI{],'Q>A ^!Fk2:KxGi_T/R	nH5g]H|0@*8y+3$f$7+~K>':e1d9r4b~=m{r?'Fb/m#Nk0ZRkX=2Hf1tNPJQ	66Q[	M*w8aj+]EIXo	lg6'x;:)h@#arLpy>8Z>Bmp7yS21%q37q13IQr|1C81L3JhZ*@5`JuUp``M^B#qQvjC:%^)](5fHH`;M`&/O'7AL5|Cef:)nb_]ub3HGE5`U^N!lYLTY:<:zdWbJ $X#J1yqXs(L!N6s=YP#;jKh'A'=OC9jJj>a3=/Z!q	[AfYy=TWz}Y.NI	0t5;78t^9;NWb|mYhWd!Y;p2BrKh8bF,)~KFo0q=1l!B	aq=P'>m>A44XRpF*hn3=9P0Nn UArE=	r/*XxVL9!5e~)~&5'W4A.y]Z{<WFTlFh!aOn4?-(gx- |@}<5I{7~!'eXa,;3?VvSAlBjS,V)t/g[VPY#JUW:Df($=vkfc	%|P-!8fdmx=YSop;q-V`nTX}6TB#,hCO,c?a:9veE`4Fi84]>qY9 MW_+l}t8N-aki2n:T.0z.<ye++iGOw^AS'c&?{_%c4vAQS{Fqd'@`02JH=	)$g`AIr9PEYYEMsS2!#-Y=8A^F,Q0[-LzTRcV,<;2gVcm2U>w,I%H{P?%B)~,aEB.nD7:0fDT-fs(jBhz(`ez*#:0USKm@Xnc8[`B:e6[H~x'cq]]N.Nk]>%q37, %Gw;nB=-=/x[zO{8o8J}y0)}9|3#cy$CfyP+):BDP{#Xo(Y9s~i3BxL'=k#Os:7jvKbe])Y.?n?60/$I|@1cg$Xwe3w??X(;H9N#n($]x*>*p)j3UV?9X%XpOBhx9MLt;8a		?!IN='(w9$@90|nxQ.xbR$a'/bhki-(5<|8$V>E1}J:8L[GQmHQ|KV2[o!0hLkw-q-~y;tAdS:H9`Dh4utVVJXO75=Ae+P1rp$6=j}^LW,3R4Jd+i[KVM**a_	0{I/8hI6^{8(.RO.C[K	kG[eH@%cI82)T@wfiXN <Z@I@tRF&s;X!JnJh$-A4a08I#]V0+)KE$nx>a+<a<2qq-CN4pioNIW7-aUjZ.Y_>yT~*}[T{#p!S[;K `4Z`{m$dD(#DH!%GJ>5s/MlDR<,]aj=gt@=tETdLGo=*y{/n2;Y^hF+.?d2%=n^B+y{n:`LGYdAl4!n]o	r5IAP=*9l:E~:-hC#y BAh1I)7,X!I)SK -?#y&T:%>nX/y;J[34/w_*]kD[)Go jb$U-O EE=a_cIE$}nM)t17-g3>o.;9qwRyxq=o2?%-/-;t!WsPT/lSQ!9Ju$E}E?VBAQ{~1M{[l<`LAy-^((<.O{b>:'sq_Fz<O8cfilXCAG}P [(c:is}4`Fiy3{gDvMF<qAND@%3&B =C6Q5n,&y={7U90C*'$?I^J^]tt;+}pb]Dd_gFbeVkK'Zcc^qj:%cywY<Cj^|5/)kiG2|R3LWH,4xi`E7x ,JeuiBKLq`fB?V$!!G7(PiE;9V:xn~'#%2Ah,aU#?mTI^$YvY;<-I_nuVV15o5}WPH?dOf'T	Ob)`79VF,<Ec}4m,>fNx42(E>3s?f%C|m/J_LE.t9fj33z[2{;S>1'}%|%&3D#NX8KDcVj4K<?#PE5hUSHUB`>V]cnJmGsJe6e%ZY:s`FSMg3uZ|U,2WN!%'`L8`%)!&RnPeL7_!bXwc}>)_)FDNYb/V4?.tTaXz<SV% #0iC|1:j-2~	CW<~)B#):{na-QLr=Du2(73U _$h(s_OejnK _Q9^55@kRVKoNfK' ! 9cMUiko2M.<d!l>c<l	5Uo)t QBbK6r)Pc+ $[qg|m+E:[&I/0M:&'f.db).(X=P#E-'Y]?7&kWSBQr>%ng|SDm8Mu>sPU,Fw`zuRKsUgV:#D,PK]3I'/TjV$Gh)-MBL(7_S>#5Iue9c}^+uEF#%~{DcOA>_dZfVJPmDDW+fv`78{e>N~j8Z	{w70u^'@=|mh903n(v^]zBy7uD=7u;wiV	40/sU&jbHO*wR~p,<V?/u@_Hil3`*VxeH$RQ<8Nsnx$jht 0Cqn[,prL(}j}a1G|NH	a3n'|6_:NK ! +^[<(6'?=Xn_4*F}N$6Lu9?ww(0WO[RqIH	YL!?sEiN#E@?	<hlt@fkfV;`l|qNMCZOUR`asn'	.|ykR,bJ&p'&^5~9&Z)YiGzAYp9T./rpTN4$H<CCTMl]Z+'HS4Z!?pE8R3hj.SH5_/{pIL(	%T8.a5mC|IgO8RNDb/Pd3_Qjqf6BH$8B_<g TbL:o1(}Rp>wK}I{9Tfc,69gwIO0W{LhK5C/6Rq`6	q^B{=R=A5<w^~@2_=Z4!]bhUToFs]5{1[A?E4;/wsXTm-GZ2ILB+`'yLmmp(Wimh!X$_C!ft,V	l#}ottxIX%V	6j]GG&$](r6E8/!zhB8	7^Uc{k]U~|C&}fN9ku~q!WIw%&!|02/u96I:@s~M. 54xb&@ig4F^W'>oIwl?D6VCEq,TGkH66O,TFJhL3fHTm#G_1QyNDYc^*ZYMr;<H>XLfK=M!)+b:{9J@P'a/&$b`ZW-#4nnZA,F2Q*[O`f^*v-U6y:f4iTsV%ExpK#cUGE&#+qIjRGGi%PJJcpuUU6(HpnGa7P@V2D4C88-H9Ohy:Nq|k$&aPC.[qTPwlcMP~I7Z8o5 .FY7>I F-G;qx:u%0,4r+#7m5yS]{`4lZ?/sQl>&f'h'zX	7i)3HFB_BRZA]M9+OK8;,b>zklVQ9yqTl9ON}BN}>pi` XUBaqT.caaR_e.^:*opc*@1~9Lmbv![/F>+I9MLSZ#.+[WV+(#>F8;~O:6V|3PeIaS1h3rla7+KrYOk,VX#j>YxbU!fP5WyEQ 1pD5IwD3<@F'r#D{kl_R/m6Rr^f	O'6j[t39B6*N6	wp&I&b`<wK>^py{W2,x`FVb`T@	L)CA)ix;-HLO/bSdvPz(	-q!IH)`n/ggT?;alN?Sxz<_;7zG,	jw3l &}XBg=sIXkb} +`f47GX I-Bf_<dQj0akX!X_/{**$!@bt7M	%8iDg)ALA`VOg;[?S9p	reKW>8Eq4Y`=i#DF5NxP9Q^.RzBxpuRr =?-2X{4:=@A76P^t,&%u_g2p$AkyN+6&zwvLn7U?j7HepL{3.R];s8d	v-AJRd4:!3dKizmqS]B&o3eteVmWpT}gW$Wr<1#?QnsQQCca[kDz:A}0zPJzP-[o !TJ:+EQ{IUF}H;'3*edz8{OAWJ=#Vuu)vKrhKDX(O#Sh;kXBG6hiQ2$VHVMT]4(VP{ol+$xb>'R33@;Hb%#q6cW!N@r8xxt~gxkU)A79^c+OXFQU$[|SVcXrN5^R^ pj.xTlUWq?7BY =A0_OHSkQnN1gx'!jCt:xn+00sLnhpY~Y!$Iq])uW`4iC}A-IICTpI&ty:?s&:TI*11h71djM69HIF5sI#^1t4VH*0K@0:sNJ.!<_Pkd`{p*C~Lug,@H?t`5j$+A^%;*U=cv`U;bXQD@0>|jxh#Zs!S:a0m8UZ{']YaA( [r]5ZgL6&~A:w86._~PM@WuDE)l/oj#^2]*A+:|S9Bkb0S}OvOIA0 OZKL4&W,1gD,<m7m}]7!p*tC2hh:LQcYEVO!t~z4=!4Zf%tAnJ ~](vh731jjfZx)?#j6 &*fjOS*?>@p@-X]Zq3H+q9y>ZKs8PwO{41L{]St'|x7c#WTUS:acBPCXqiI,AssG}RO9y+$UcL@!&GQGhp[)|VR&-KkSG!#$kC0F|LAnrS.RTDL_M	f5#C6XC|2k-F* ^]}CR_Ass9+v+:i R;$J+`OA]b50	P?qy]i(Q9d[UPD~]Z]@ahDw]#cB&2RJO^cKhOt>uEs^&>6?5*,z;)sh5t:Y42[^(SnI?gY`UX-MkGZC	Sp5C--6?&7NBcZ~]%	{Ty]sQh +@B)$KhgLUr9j>_2k8q9dLS(D< Cq`A+?>,/-v|DeiT|V2ny-d4j*0%/R:Wf/0!{sd	_=cX ;)/:m.6IAO`l4Xfv6CKDl<QYvAw>ebV6mbM?x6!ktU$H+AyFNb0-nt^i`;;/5oo|g}AUoh(I^3BLe-m/BKIY0WHmzYD)ytEnvad(UUqiJH'}V/A>Gd4!qqeoKnP#>$0ByW2h$.hCnSd[={L0Kk5[SJ*	 [<A_xye5s?o	-(xw[RoDibW3BRxKBX<C&Z1/RRHdK#:NLU13UeF4.GkbO(8az6Zm?7eKv!fSV/%Ou61(zd_P~-8kgJ6gJ^k-j?zbtz1n1~sP25U+ETq7M	/1<!c=03vH6^0?@d44<dGN$6;&.7la'1h7eD%/,@S|]+hm9Ppv7f^'mj(W3lB+(:0_0j[O>.Tbzvr8oclg`20v{{`Z7ztdOa23H&{Xqyn8d%zF>^;8TJtvq{.ll_-z/=lEGZT%KmM: Syx/QOIHm*h8PQD!ENY>lmQmD55aif|1.,v[b%_DL.dYz)cL1GwUfnWPhD< f+YBz3;		-$h~V)n`P]nt	27W9H]g[/9PF+<aO.;7-HgO9NhnYGr.MX/b7a8CTBODtGWv-:E5M&4C'OZ+ZW1k B}N?*Xw]k >oN3dbYo{r_ SUeRoKo}1Jy,c%Uf[3:~W0m,h ~OI<,Is3W>nCS`qEJJ<[@<oH1e]&,Ynp:2tM*R+p@yVi1J)],y swNZNZ64]@nu]xVd![RY~(S7ZQ0IakUGkY'@k+Oq:9bHr//EmB<vdAXwuJmH%6Qr^Al]Iae~<=g0|,(^eXrJ'0s5)tde% =%sX D^PvG70x!nL:rY_po?VLQq;9JP@3I#PUsAiJV{0W-x;EMfm	K:d4^j;e^N%n3^5g0[agS,1/+NC@qb1 %'%c07xrIQP{HE)9S2+cs*(:)8i{04(8_4X'(Dd;B4'	1x	)QueVjkRqGByfj7n>zmWj1%Njm?zPN#n@U:/'[e[qT9L.H3)QJmOf:a6!ClGBQqG79<_2'LPkL-E($6I-]=[7I/~)&:.T2@5'K*xkK3+Np01zB!3|i-4	EYWrn_dr}yi1p!f$!+uUzKP!M6^c=Sts&i?y%bB9?)S[96q<oks!4Q^q-N0w1j)0^+igQKhE	YcVT.E7$I%NbWL'I+N/_<:v-9[|]aR[|%~,I6 b0@LWv?$73:%1'[tyedm&YprM 7NFQ#0>u'dw;NqWAKY2$[^~D*}GghcOU*CqY}ZCxE.-Q:wZ6(^l	s_jqabF(Z,@}q^1XG+}rK)?,$Yd{I*i!a}TuPiB@NDOR@Zu4#A2cIN)n]YAR7;wK^e5n|L:HmLk+SV/PGU,`V,5in8N>N~d{}B<Ezj'z;QIC;7IX#ddM t5ID xO+jJ2Zd4,WGcX	}la#DwB?eU@[):SRir^1Urm;<R^D+oa:0|U2C,!<3<j+nzYEJHU.b`DGW:b,ef%BD]2-Km[]er`XiL]n|2}D	-^cen.0g]OQIMdkd*M7fJzbHZu03'79m!DNGbgM^cN3Z-r2ae	%>$W^_wYkFfWn5`B'40qDOrdK^[Gu,79Yh 11BGAC) 20T4V7#: nX|U+qcP	:[$DKl-6e2+7@%ba6=4?N0u1LLKx`92H:7=<r`@qjyL;%;p(:Q4)h?hV8?P3MP-(R'~}^O)c7xY!TR`*<%03O Z3*c[hJ`=T@lx[e0VF^siJ9XU*=dun_(@MPD`O3bf!MM{]X#Q2)L4Wl/H4hEkbD*FW%08>oePX=	|FP,`%r?;7otis<ZB}])	w{i(R3]XIGm/`0{c/.yWuLmTk^	s[${&N?8u^kHlb-)pOF^IW6Fm..D5wjPwh=t/6u]O9H URu|DdcX?,w i|t8h[[N8F0FBT3(e118^AGCoV=UZH]Z@!j(Jyw5NOGhYM+6: /Ym7~'1 'O(/`dSen#LIOG.sPkPxPjMZ|EaE`^YNXW3Q`ID;}YW;Uav`'m7wF!sS!;[SA Z*</2U-]N1<fFMdF]Tk84]eHAn{35X8;}$}~_5_H7=Epfz=U}TQRbS6tWu9(Avnn&/y'bW} m_;Z>&N'OfCgMs(D@3.re-x3!.yTR#pfIFk!,t=Bb;84^{PQ*6[{VAn#>=+We.uiQsto91E;TOOZ7*gdCW_:*KPky|*<j%B~-FpAK_E:$q_;;>SH}^j@D5AH4kG(k:nqQ<n& 	WAUV$/t,1xc;qm1kH2kSfQF;?R}^%r9Wx%3#*F>`3V'+36`d		:'IByr4ZuB0n}f{=CLX|3K,Dq63)X.`;4Td~b3F]SBD50SlH';fA{]H^h>z;KJ_{fcItPGIZk[I[N-NHw{{D69H'8',4,h@8chO9?U}GfW>cg*j[.Tj65] )H	qUy[1T!&$o`,B`3E(2uDgH(GU!GO8 &<.0<$xm:D4/lW(cST8iHA]m_A+SvI,-d<nQ[P}4WV@CrVvFD#O+be'-pD]EV&e@J[)NSY|yW[pl^c#I!5/,dw.VIw+ P_k!:~:W7US,DX2!D#)	Z;azv6hJ_iFy	{4Dp_,fjO+: .)u#p?R1(CV*yV@	z*sWB$j$	]-_(LJ^wi^=BTM[?a8Hl`kd2;9T0EFmjxuf?W+_m&7)g/.1W:3, )cC8e6 |Y#$Kj_2EeOI`Q7*caT4>RWb5kZ,HWK6K6IM ,@b=SUdWDBdR$Wfb AJ:	8R5,s0{{zDD	JI2J	vPv 0ZPfOI4zQ)|jy$FneW	|mF'yt,cFQl4d3aD1IObEY|fMDA@]}ZHt_.^$=tCC5&B&-	%urY	0Z0RU,t$.5/bAWsVZ.FMa1*[diN^K5Y	U#6^(/|Hn	8}^DE%v<P99QI&r3_;X/G>{37FS*/^>]Wsy2N#%dls$HABZuEun@:4ROOAs	hDYT+7^*CQYqt7	ZnI4;N|?mX:H`-[pvEM{y<(d{	9.j2|hE+aL;:L)Fqfm-fy(- G[?/.EJ2_<ka xHz6iui CANn(jEaH*S-T;l	g.'<0R^&O[d@eT!9QxK	'Va-Yb9_pY;a?)eVrm&E&}KWbI6GV$q;_y][%z/+I	K3TQ1hZ(V)O(aV/Z'wQwB[Lah&JF%L<CGTb~]I}G3|%#=v;m R(e;#jC%h0J(Ex}$$b,J(Rb6}3^X5n eQDXL	)@Rp]2,!o.V?*L;U/'8>EVxj-2LFE8qhYoLB;>	}qi9$.<1`9>sy0SNFD//RRG^Tzv,Q;@/P.){SeYJXG0*H`yvMrMcLGwXWeA_l%:YKG^?MEem;3&#?ilay#=23<DzJ@+0?zL{+h%~9aE) -%&JakLDKxBIlw84m5<q<V27#tvNedjO.#9+I>uwf`LP:@[jP;lT!uvVjhPLop_C+|]7Z%Un6J!7W7<|dT] @|4nf900RJ!Mk=	Q(8VDFF47:I`XgK<6^?|I;AbQVZN|?T<cIz<#+T;b_YeLwVH<L1a#tQ:brKb!z$pq#0__r!(O<6!UWJZuFWX5pG,q~D:p%vNtFF8dJMDXB(QTyHB%U}Rs@Vmk30Eh;9(vc/EDPxfp$29K2(+)E)~l<;2g}^KY}8KM/.2S-#PU	}|t	/_'Jq'Tl8uO$O)b08~dy+.;&U#6(x H8Gvp{cL}J++Tlm.9PLf>'N8G3)UY$61>	V}}h:0yB2}.O.7A@GnFaPT<EIDs0EBt8LLXG&@::@ox+v4VaI6yLhWg??RYwt=3_Dd:CLch0ip,R)mY(~]8EN]Ru$D W%pHIAL0J(U|l-xYw(>{T-Kg3i|UFa8d1g+8hLCGMy{Rf(4fwx#R!*Q.D2Fl{@=@6(NUo<]Ppz #.kC))FpE~GzgbrX6'XIErJn!?_TAfV>[CGdGS.`P8u<=ePHlrZ!.0(~Y]hDKQFf)7Rfg,B>-M[m`_X|Cc[G6lcC hH}-iu!p*~Fq{I?f'qY~L>nyIv}5 JO.wRXPWZt/SP0#;L1F;E=|/d8{Q4-^bWG76o:1xz*I#caED:.	_XQ(W(K_B(KK]N.-z(>xf$`/q!NX_x$Kx@IOo+kfSUQGh}<^<3~8_5H@zXNw<ec|pZ(Q[<l4JUT0]DYvZs4aD ^4I	AE,@GM8Pj-!eMOU{Pa&sj2_+6~Gk2b!V.&>(?91f%l]^!Vy^C1.>U/cl2|=^0]2*wwIClYA(N=hPpgJ 1n6*)+0]lJ8i?ZX0/JB	#E6(RX?937MAAs hKtoQ<R]K7=B^$ra	2~f#VchvvI8Ge'XVO0$~#,/xd~ l3SN1};.5X`0LGH76DHiAlYA!C6cN15=Y~E{	R`oWBb6JI-qpE3w2i(q[%G_$D_S@	>bbdf]&z1&C2Sxt^J2nrG]>Csb;([!PCo0.3&m2&|Q3b7[.9P=>AeG>b!SWZG[}#d6Q 5NXc1DioVUUbnahVN5G|ZGeExsr|ex(#<DhxuN#xY'016&{S8?>;V_$UCVv!N4]s4WQS`{&aGb1-7yRsH}-JV-B(dPP;}IM&}r6;uEB<,l2QI3a} 	s ;I0xsGZK(h+<}v9B.1A=lpr(lA^z'wZGt^5pkPtY]SXZry$| [l05> 44AEN<:PB8B-18_WIkc)1t<KA)97YRpU:sz3E8$R.-C1t`>'rr+3l>3$^1%	2-1TZg|^WSX'im=!?DWC4c0-s+lhj	PX)|zaoR6p=jT$}EW!oR$$_oA5Q*DY>Y![Iv8IO&vQ	czM227Z-i6|p|zWvyN|L:S6c^kei$}m=QH?/TU:^>(TA2Q&MViwz+$3Ya$a)iuv2D?J;f$IN;a2fUrNUHFza]eHwC&i5sLU/FC-i_.LDj4K0R6A4WR9H6F!	=Nx8HF^?I;Nm<`=+	Q{.o8Xht=;7+Bt/J2|AOK-O=S#{ol9glB.Mf$S:qi?lz;@'HM tc:$EMHewQDPWeYw3|QgdUfY*XLZW_n-5m3u#=a!@E{2^%'t(X0Kx0qkTY9/zZU	i(-7B [s$Fq;T>CY7nz-3 f#J49oS^:j9E_S.ZCC{T?~V*Q?Q|ibn T+@Bg}(P8,TAvt9.eU.G65,-5]4M+7~4	Q~haj!_6PqL%^2U{+qSBh,CybSc~&/kx:R?'`AwP?^3HJ84M0JQ;C]Hti6|$qPafFH~X MJdC:b)ixmV`)x21*xJNw^V,aHKQ|)X[vIk(S-}A0W@G>tfC$B[0!xd	L 9h:A:GW;#QPcJ~Da$'@I,0|R{l(:9?6WIeC,x;],2b+z;+`o;ELZz3Q15Ley5	D66`]55(%c:iMc+b1anZ)CS_&}Qlg[h 9cD]p_,r9,B~oaX7s;mg+bT-]eZ`t(mAQo`q4dFm&iGL7G4:SH>qtm]	,	;Jo4CP$jJN	`]g/~=;R|rdlYL?/W]fX6XHZwc=KLemiSa:P]IFbgqekE$ BGjg8i[R4B8OVMb09U^D^	[?1JKIi=>)MJ4%*1JyZA4JT O89|9A/>7.@H XasQ7:U&y(EC	+=RP+s,b=de.	WWL#;g8GQ_xh5P{xhLXrPSc({)'.tds3lYQ49`E:j4t7j:eZ'NNr3lYccVwvLy?_?knE!4lyc@(MaA]d/N-~jR;R$9^]>u,XYwBe0)TPNS0}@C+x_bLe01bUkIDM l[46pJ#;kjJH],(Y8{xJQkSHRT-PS*I)#liL[]?>J`Py+xW][@I0n	/2v)R)~]HC>iYiCM7Ht-N^49j2cXvY/HlBH}Ri{{$][ aEt-uM{U:=/tsM(ci>yfcU|[AS-7j4;&cFXT3]+tx3bc 0 (7YWj.~~fX|1.Zel{cISaYZ~Dx.nrmn/;*;(8$:'>c!lMznZ[Oo4B<?$|&J#,e^<&C4a'-	R&~-WG@>yE:c,K3'Q^!LVL/KATtf(=V%SKXV|O9jzw3-#R-n)[h5/VFjCa,y~ yDY1D^_XVJ?UHK4H-R/{w8-bvRUaFjr'5k?+ .^n4V}@~z|&sfY^1v|ubj2]6jH&3) WtF3a]nEM[<~q2L'5qO;kYv`Ui%lSotW~6~Q//He>!}Efmyol(`cZHT0+C+[)=Lh2(LkilPz<HFTxi%@>8iV@<Y(lZu54k}T`'9s;.Re8:<(#`m!#ve%KYWc%)1Z+mW'j}=uIt(?KH(?L[W<3&Pes(mBG:HNQV%Irk` 54TUTgYLsR,zS_rQs?D*(BMeH@(t!de6T}-uyO]tw~YLldz/Hr8dVBTZhZaKlT~t<'HV}):cnFR483+KYgh_1cxc7`L|w-4J.@hZq|#mqw`q?>cg^OiR:>=*`1B#kvo/6oM'l	X<v+?3c65Z$O,}016^BL(;5r&&3C 	P);9M{*1FZ!H*2uG5n{+!Fxi<-KN{IMs:(@Xm=!ti/ly3<QsXW^<xWBx/:J{tM7%Kl#Ln;Td/2ZZ*Rc>+Xexd'RiOBw8Up<	Mu=	]8zk,a 8vY%c~*TOv597#;>@8sn2mzQ ~#]ua?k>+;7{x?#?cWv	Lr,Lw'K=1!35ljPO~bD7WCtR`K^Jp3l_2o>JE8T$mT:s<]4-WwYPYz_?#gVS &etaZ`+pl3:c:BhKX4I3qI<.6}EoqfPct!?(yqUW?e^:qA`bRa8iFI)!]DNxm]c/%9NzG1[0vIsAdTe|KP71<sbp;>?ntzYZ0?#_X6uCs~Y3K<96'&	@u+6|P0;rPYLj3=p2M.<`A?WxO>%Z.PG7FEl)e|+Z]vsS6k&MOVT17,Ct:O a{Q][?]H@I,*:Ho>3A{H*LSZ/0aNBWn^{@iBg5&};1/MRZRmt8sS+-eyJv(cWG77H5Hl39	fJ+*x8U]]4^g+eDlxr1=6D91g)';I98JGVweRZVdb&IBtOQ>$=L$K#Bw8fUwaB_m%gW)Yz	b,!YZ=^JQC0/,F<n)(?S+GWwCpnO=I4)X7eJqbFoIC:oU)Ym7<j_6	/1Q>Q_7RS0bH$06St)Vk;/ezV&i15LZ:'FEDgWQL~Ad&-s05:_ln85?*&=N<Cci:!m&$O#ahX/$1.&c>Z@cBDQIx pTl8W<!Qc:|LuxssDj9lUt?Nq379;1h4H@TVB=S@B3@ZV)4-RX<ABSD;!z.)%i:!jYmy-p,x;52I];['HaE{!/Wj-c8sO'oTt[ra?VN+'w9%,Qp)PI0jmM8;Ra13S+Uib	%rGzl-8gaQmo	G55~4+!?Jo7@#7QHF8#3R5>K0mT>TS!HAM&{	Ssn5K,QsN8u4y6@3_zH^S:#5@D&+wTiKrPQu3@bTExp{[8h(ZYfkY	Na/C)>&>3@J	Y?]^Vo)-fCM/ ;KVqI*c V#l,6_#0QJ+jrsJ	EIPR$!F|@S'XSwP7:;GQ5,,F+B/@2f;fMseTgI[?a)I[_d1y)5PE!1(1).a ;Z=#Y#z+|=Q;L'.@;BL%QxVX?;KR) Fq+oGL]sJc7D{RdSW,1-O))jPHOBbw2GSbxM_?df[KV,1Rjoq'g:a CHjetbX!``&Y=:]^|U'0b)~tz&b:SSaS)hBdhK^/gQ4f=9v-6jN*qT<85nDQ_Ao25MKV`sr'KuY8~?$5!koTdY<#=l}L.YrU+0n>p*V76l0(a<HFb(AuQX5PAJK@`+i$*uy-[Vy@>t3=YYIRi982Y'*W9(@,TRZ{QJ$/gEc,J7y3(C1|{77}VBb,,en#MI*@  m[|ZMW*V=i i? $Zs|`gO-)ucKkCe`dO =Sn;!q#i$WdSR	Sbm+m5FQVeh5s#oJC5BD%bDI5t6t	)MI1RzG4#/7bs@1v[aDy,*$Kl8, kc!()vs/XX(KQy.h)d*VTZr2CD;R8H('Y1WP-B%tN	)	;Te>gLt@_5Yh2@S/E|~u9NQH|z01IQ:fN$ :&bdP;OKaYR[cVS1GQKUdh3HC4A04BO:QXl'eZR|*Ygz0KC/GkFFGr:HLD?M[^vJ0P$4:rY(c_=PRQ$mfVJZ!5M,UUL]	NT:.So 6PL5T/<hhPh09VqAWM eY5D5u>+|H}Ua=zV;6T.%,Eu}:^hfu!d=V|:zSZ8;_Ji<7	K{#nja(%;s*q9M5!y|/t(cY3~GbQL`dvd6m/`4lr(J^>+UL	^a5M&&9#a)2R'XVx1f'(9,xjSe^mPO0X=s;C0>8i/Qd#!M_$o&koc`}XJ?k}{G Zqn>={^^NCE:bWc? za~T<	b-lGIL3~yM~f	Lr;cIf5R]/UlHwR2_QW!Uzd'D8W&lztHo@gWTFm;Td<'hc*<6@{+L2T=q,f 76~*mi)Lch!7%4O@0;mTPAl<j4v+8u2&&BpgU}Vm60A8IbDGad_{X87VbJN1%+Wi~u0w-NJVO'FdWuZTlAm)W UVoCO3nTZl?B_q.J?wmw$CAV&V/g@&`@.G'a*4HJD;R(d>Tq*#V.C4V`~6iEU_4%.T@QKDWb<DJYOrU_.*}aPc*wniK@E/pcO @cPcwqAa4D)-Rm?$P&9!M5|W)l[smr#SYE_KD963[0a@GM`&kvd&5y#[Dh%[=6nd4qgGR-$ij!5*KwPN9Ex2=*=I#y;-;XNYSh]%*<oa^Hd1l9V%<I<XtfR}3 U?bvVk+bfJoc*lMeN'BfLC.EQZ0P5ti,b`hVeOb$g,gB[	VpjAvxvM+s_mT5)L&	]FvbJYY EJ&umL4^!ar9=FdTP>KRU+H5(wm9_;-(0X^JZ7]lGGXZ&*4^5KS+1Pvz.4}FiWg|>$>U/PDP>A_/P*kQUhwm-Gw8e[iBPHrbkNW	V2ADbC)C7.E]]3F!lw`E}SrMB1oFf}2 <*~Rg*T4cZE K	[C|cZ5:&Doa&l#S4HWNI5a'-=}'/	f8>ZcCW0xs~It2/(:(fWy;9,K=&9zK-!qP1`H)J0D	$@wG /Ob3_%0`r6B(Ad!c<g>`<?vY~ov)l=WP4w	1_j o.hIF3JOa(&D~bhdB'/[jsT)413gqiqAN(<5QJP9TM,<BC!@v>0A.8LYEkcCmLRt<NF|IsO'[FMp# un>z51VGA4BQW<,/MZ#aALpeM	9fu`2Zb^IP)?(:Tu%75@6_-)ThB=Pe1'#YC2%jZ5oB2)we&3<e uG	z	*C_jnWQ(uKkw#f+:oPQ+OE>2zqcp^2I|n7U@^6*~6C1gtY#*x!4 ^v+st)P3|ai_p2_i	/0*v I^Ey<K#%|<>/;y:R7gvh9#ql~1JkiG2s:]j @i	`[Rh`LL0+bJuHM{Dw[X	ii.C!p:kYN/%Y(j0x(;N4FYx} e{?q=WuAAt ua).H-OAM$4Q'znMAb:	98IrE+i	cvtcw_(	D9+F5jf|?An9. ;OKk#r+}(!l]wUz!GkW['R;c@;RPM^)j4C=vOK/mD)HO=K]Q2.4v?L^:%H,h=ME!45-wS*yT^tv~ :5EkcmZ_%c{4lfh'5MM+{KrL|*>epb	q{$Y$-[mFT0JV9v8WnE	WD].{uJL'NW5lBY{eBM1P5`XCK5CuG->J][t*-t~X>[abfc74>omxH.VCk+&DQB{(&%gsH8{yV0q!Ptp/`d%%7d,q>7ur@*`>.BiT	f!mUsBBACt*G:^E.i`HPQt9,c|Y3S_]L1-IMa~+K 0$G]EH9j4^gv(tUZ|rd<$R{G{FiG<{.tF~xf2Pk2N6RJD5	 &bMW.G-/cpNmTfI@e%yJ(~Wm`OE;' ]>GP$>*9]D>Jw0N$^&-gxqqt1$sbJ<Ga%1HIwvyT3Buhd7?]	_ Y	F&HF9;[XU^);jDL6HMSpCj@]zP0{f| R`4==;75@Ir6b& 7/EEYeKQ)hbC)NSd-h40KBq|'/cp|a-KI;d2&.'*&eV6- 64; )VHT{:_A28%Y4U8^#Sr(D5<Q6BnYt^W17;y+%v1t3Zc5[.>?{NG=	2ZYj;nk1zs/*KtEZ7ICsJ2aza#;v*J->I5irf(?YI6	-X&ri}~,Mg	Wr|QU|kOg`=,5C35F^/X)7_[]4cQ6))YWlO0`>Y?B~2Jx&[6G]LKi1AY:Ffg|G>KW9a@m,	LlitUZ^Iqo`Gi5.@v$:M#qu$6P!-x/P+?n-RfO:Jg}>B0p0V}(X*DRjj$J9qPDEbi+87sd&,7%8(4L=+ED(Z19JOzlBG&mTO29.& }!a@tQ9M1#]/%Tc&N#3-:sIrL42=@caX	#2R2]-f1[%!v6.m4W.HGv^:>%,} bFId,Z!#S(7	mr,TWG(,/ cTHGDLc(?+=g}78yi)W:co	8G&J9I2=]=z9>V+w%RUGPH	.`^uuv0m	 zH6)iK6I>%NoF~''vosM`.aEEyDl,M*yPoxOX+Tz)#'S'rN&B<{KQsOG[_2!i {-JG,ToYDEV9:sAS?WLMpZb[(!+}QmJEU~hN; DI@B92AtP_V5<(e/spf6:vf.NgFy8@`uWUEJ~j9$ApR=L)O$jT7p~<=2Y)N:Z#>)0<#0xW7h5*b^YYXaBP9k|}qk<!~/	]ZtuPVF@3!es{:F8d8<Opqh&Jlx;[K>2n[!?]]lLLrHK%#%_h+0Rn	|,[sUNt&4u$)StY?m:&I`Y1s7?I!F=+oHN~?x!3prIWf9?j/.J+4k_q/]U*Pv!Vx<2Etzh33s/3	vK+Xb,Ho'az;R6SZOyMboL'jVj5 OBC?}iAOQ^f_:]YAF_UxH}Zod#?YJY	<e&GJ[cgPdo|eG0d/]%AZWj4]_MgWl/9QW+0d)_ g:2{^&O	}.bO6	nBnfm'Q6)CbpP]W7ZV)1d1Ngd[?6v(s12wMkLSA:JA<6^FDWZ'rPL-9T/F	A}cX/MOeR?[#`v90by)_Cj?zW+*&EH'fN>V2)Gr.WFf z5/~6dMUN75q@+y**H,zc$m!^:x0Z:LrU[v	HdMUBkL@=7+*&I^V*80B@rGMlIdJtdQgP1o|,.=f|ON`PvUtAk6 p-Xv%zw918gIM9()s@KMfTgrPQSSm,bRQozewFdlO/m<9MU?![pj!D$ C>eVP4mYF**z~g(_]AsX]A+y<}Z%	2@B=PC>Cy#;}y62cmWv/o6rTr2+bV9w| uz-%)@Y%,,	Z&$nBh5lF*yG_F[93`Tt$GBj<~N,X}USFh63A8>BSRyX={UiN=WK9K0bF?6Z=y(Y^`*?=!26^Z^ZlS/9^8'1?Rn*0Ji:W-m:&nr}w( `S6/iW+ayp OY/%&NR	-sbfxL&8;te_3-;<9R#ei50X~E:Erd{EfOc9rFj?aXhW,bJB9C{_ZEoEV5Jl>421wivq*0DjW5^^;*N>}v{sXb_nEPboGwb2!509MD%lP6zHM'B/jUtR&:8cz'{H&a	0k7m1#f-UOyS+[<fXl!F7xV'{`SK N}FKLt&^7U_sEL(ONpdTiY%m:j%)V47	8b,xKFbczfE	R3J}a	Ls7kA^k%atAJnM>bTOj+{1&mKU$ZT9yLF?x|9w{4vs}=5oy~RKXuxyIR~3s;JTh SK=8b$XsE(a!54r&_;d7pJ:Av|[n4!3*>;.`qTK.VLaFK2;C?X`P!/JoH&:XII`DA-s0)LBf![Ss4W;et rP7?b4 !d!^./'F)Cg'eKc2S4WvLqL/zztf5MYC^=|iE>|n',#.Ah1 7q <V6!G1E!jvp%))4ZeCwr`f1:3RnIf@20,HEV)8PNyuc0O}NQ;1L`2+4X>u;o98++7XO_M&u3*JEJjLQ##sl>u='sH{EZaOYjYn1DtVkl586cU/Gji`-?j}%,F#yM2 DCr]&rOfS$r^ 	>W<E#&Ju;KVhiCjK:`LFke{Z{NQ#W 36@*owUDB&c_^|<kKY)#qdxEUXhW__K7$Q7|$Ey`6{X)3|DmT<nW)@;2.h7l1u3m,m%hl[URH5[Vl2sN,^4EaJigPd]q2@v?c9!?xjfnb	1{E;w43h''`o+31xlfV=yfWc#p&|?.y(/Kg-`r&70`Zbbr	s2-UIprQ?w/O^cTNW(6tv	9_&=dZKCQ,yFv,^3shGP<lY,/SGX_>_h	J$7ad?j-qr8vT)d*[JD>M5cA1s,YS]@lVOp_FD@Q9-^4RK.zF&WHhuYPUY~JGa||2vb9@=sOC$%1hbq)BI9cU	?uBzmOD[.?r'&USC&+zRX4CK{A}2T![?wH`^nM0GjfOd4NCBZWy26Li#o!q}fEiyQK=('ZXVswJ1SB+QgL!Mm_09Q}~_A6Hy2YE8u=/kSO3)>X<Ou$zb/F`q(<6=0<MK$N((&}# iYcp;D[] vR-X8KVaMJXTPOD8+ DMcf	6|4!A%45FTHH8;Kr[^X53M!$g{Gb~PKa]%-pkZF-j=2tZ<BTblwB7c1-@7-)GABuPQ}a.Mu4>uyb'53P`t0pyF[G3&q[|bu_wYj: mZ*[WQZ/ D.?,GIu%+RmC<`bItWr=YJ.r)D(x46p!qjH{-?4`+9#Lk|d ? <Lqo++oL7@uWM}#qnq$@>Z7*>n`p6.V(9Xc<~Gz{	AQ{oQ$gg)i9EOe:H(Xjbn8!N~cP+:#;{K32jAI${bzJfV'5uVrc]{z|'cO;=u&@2iW00,lo%b*6*{h+uvH&34Lz$#VX^<wn3Rmi|JF%nRyY`3hrf]2UD6T-G^)]h]6Ha0<5U=W|qV=W{J4OA}r8,Lh'HMHPp=:LK>nyW`1|G$R)2fEBg^ibB)(IggIa,mgybN8i(pZ!b4aF~T)W2RLHtub%?4ER_r^)E$#z`7E#][1Mi/Tv(6=>?69l;@o/QS@YSun<caE+ P3T>mnbr#jAG7KU75td)(?fjqjUN0N|7{`Ya` /;|;XbV*JN/:lX!=ZXlA=9g|6EU@kCgm[:~?ij&o0%@{3c*Sl_2!TcD0SwrkN!bf yS+s+S_ 	ao]u[]S-KnrPbh:'	@*]6oJ@4dfxD?1QyaJ-aiJIBGT+Lr|MbOM!x4!MRLoYt=5{ !O[(C@W?<oMqWL=GZ=Z+}R|]	>FC}4GJ862)+|7F,)EcgZK:SQVn	%-w-i<>`0'C3G%V&d 4}A}Y})Fl;MV:`^S]Rn22A!=!t:(c)eK3~oje*I0<Y4G#:r~m{sqi2&*I) 2y+xM7]BQ7,	X%@E>NH	$LIgY_7P@*,/@*z+;%z{ju9US47PreqUi*]ub@u-/:g` DR<4'`st[0*Y{:$$rCFA%#moB)[-@!1D,l3Mh	m&=&EH wq>5@S,NG5M{'FY. R?as])wupwA6drBVP<0['I{!]df6)ZoP96;B)g)P!K(kw'8=9-#1 4,00Nu=p@&>W-1$UTe)s WUTog8|99y#vUVq4~_L`v5ALc_=T2*Tw^98T-4la$2vETY1JLC DNdO>S#tp*HbJX[c`0T/#-KW.>a%UP,Eb$KKwD{$$#*?i6KJh'`f/B9w[Eg{K[pG[zxa-:6ciOh7Q}@4]K6P|+W+_.D9*4!<wKU+WPKc8NeD=A,s8Whi~+&`H$y]S2O!,*I:p9c;Z49-{VMfh%oi3g!m-q+'9;1su!f:`kPG`J:V'oV,j7=:i)hpdN3v}O!.6<6I?+5<d0ch#J1U6Th%lT9o-&BXOk$@M/oqkPl*.y](V(_s+0+0?_LI:O`nb[<fLjoWEA=d)XO?X]BRKDVeA_*oqRVvj%unyIf`DeTU&LF?xltTpGe&Yoo,Y0__*a/E?fqP~a9k9n!WVN;]y]OsEkF),+*z+l. Vj D' 0]6<wFzc]=`R1H!3q3y m5XNs8x!U5N7u0'?A[@2	ajJOa!CxCNf+IWy,oBIX#@,>6)JcedlFJ_|7N2	L `yc	:iU>2uX:,W*^Fs:`~wp,P*s_OVT,Z6WmIaz4/%X3sS.*o7@BVz15<4]:YY;X&J1UYY$nt^_:xH>0X$kZD]~Y*Ab|:MpG3qf?d0t8*sceElco^$pW3Tg(6,V*i/cY6i`Ao:>)g= <NK$n	7cifF	?Qx_@piZ';d5Ha4'EP!tCTpc~0yl8-q]W-'.0#XYzkF-u.Lc6A	Z)oKyo@A.LD$-]4U4XP*j= o,4i#!Y~5Gl7t|Pb~WMLBhE,_0u2v=[yYKj8@_.<0'DEb:%/K)L*8oj*RPn9al?JWd@VdfOK4ki3>R6?%8;=;L?VEoeg$3%.a.cGZN+u:b=ERIAhE7h`be7K+:.g{T+AHqb(`#?kMK%g$0+S^4./cJN9^AX5Y-8>+sT!>Q/L9Z	6e^&]j_z@tB/AXR!(B#NZY1	!TY%TF3l['<iDh~)x#glCb:2wH]#v=yqjMXET&Nh$:PHE(=S:]$Ga'!]kX	9Pp|HH@ vXUW&V=ZZgSuDR>O1#F:0}5v+rc0A	Wp8/Ypp84F{V[-~y<<],H#G%17e~FHccA.G3[BcS!=3ug00#O#)<ZK2x8+pUDpSwMAH]l5]>V9ipX@r&6U5C%`mbZ`n|8:5Z;R=HBW!ZS d]^q5a2(7%G_,yj&~tt+MU=9H>PYej(KFb({I1IaC1#U#Tli`aN_7RLWc*|HrBHl f6^UC~0'4DA?[Zmq`LiI P5BSm.*[xp{D~>j^V.5E:@T!)9wm8	^[h+>S0jE!jTwDLV[Rrpg}9^l$U>At%xDE#^IO%Jl<se:0i31/@<%l3UT*_4F4 vLjw&_*y:bt6-nZDyfXwrpPNBmM4{8xMmiWXJ(6Wj_t)]W$$GV>z<,.TJGz,8f CJ<8tCS1aggE-U)53LcTL@>4dl4rAOHlk6E<m%e2v07DUE**+ CwFFIQ8#kS2A'XLOD#t?^HA2N(S9p0+}SV5!*pC1Jh&}q<MT&xQ-/{KRDrCZ#ew#1GY|p]iO6xGrc)0W32 23nkz@1hWH{@LsBs%7Vj?hS}xT/.RaLTaWUlkX<}[~Zw;t>6]J*8p#Bo*b?xtyV&bvt2Eg!><ajyS .O.C^[5dfF~=b| 	T@*#QvHO**mB4-7z]KQD+BRz<k`13bzB^p}cJFW|{KiVbr$GcTsne#TL>l5D`?bxTZ@KIIE	lhUkin:$!l8fdCVZj98Q=sX6d4aJ$mSo;P	VY&>nqGNgKA9'O70O[~a5T(_fmA@y4ba_>/0IKa&o8m753&.	86/_,y&84e~-<wx:h%.ne?HCzR8w*lwnn&7Ms,HsAo,x	ZJ6D69%N?g$5[=-)H@!5Lf)D1{B!X8kV%WqIh?4#3s!LsW7Fv`FBqqqKI#s4uFxak1mMFkNCo]D[|cx]N (M.KDNIZh5'IE-L;=sumQvkF8,q{z-En'Ec9VC.y8,b:'lpc]jxIA^Yxk<`-4o5}`=3yOfU.{@G(o,fl&Lm=FM|)TT|w[2!_{^+M?k>p>S?lm|dfUiIh~0 uMu3,UjjcG>H&uLL?	cQx<_VD#*lEyMpR52!L/Vw7l??*f5];4FvsOF81T(NOV&[Jn3?|p* W.bo&;o#}.7v+8S%$IUUODaACQqTi6<k02Scy=;VdU[`tt$%n;9&eQB69Y^-8Cvy6S0DZ1%F/KTIq|.V1kd;O8!rf/|-P:APP?|1(|bu.:}	OW 9^t3#;c5c:Y;w,o1E`LemI/4_s=jc)Wp4$Mbf4>5{!bO~=8q=tB)'m`c!|Y GgWs!A>JIChpe]@k:COk~)J]@	$ZY2<2A)BhrsFY+eta.9WyL)%8FGFx`_2JODX}^m(P4P_Hw?BORJ:%>_}c}'91SLI)#>bB(^i	HG3^.V~f-&D@1V|Xm>mP,Xug{*IO,DSA%W%W.:Xz,xGdbV+Sg!r`yzv]~r{t~/BP^p{m'{O)Lj|-/io.#kQmce6B}m&WFH`/Wr0 g9?X hhern+<lF_oFStyAkHp&oEy=/6]Oyi>>YW)D2=T.|Ng@.~d#TqdW%njia;6zE?kJ4hfeZ$OTM/t3ILxWV(GVSKfE^~{?7T,'#hAUyY`zKCI{*T7Pa*sdnk(Up8D-ypMP7=rdB,wS25}1`G7Z(F7kt3<lHu^7`UR>as]E'B6Q^OBEd3x6HI)}+P2hgE^2;2<Iy+HhG-+b>[wIxmF<RQ^VR@SZ_z_Nxj.-e0QuG[:#IIW[` =G$Vb2}Hz95L-ucGF1=626w-LRM}!=`a	;9`tUFNJ$#gTytj(v$&Lo^*GC)tre`KL1~|= JyJS%AqF	cjtkgaP]Dg2:K52;bSZnffq^,pZk2q3rP&=&$M;W$		UZYP$M;L(4a@ ImunTk1~Bhq%E!|<4[5kSpv5xJc],dyouy`84Ioc#dPAVBeeb<f$d&>$CE~,anw_-	oh.J<yhM0D8QUBWq/f}y#Fv;m96m'T~S<!]ZQb)HhwJR2DI%z7|TUL8S*|@g7]a$Q%x86Zz#;FnC07F~<zz/GDz0#QEMI}x}[yU7'wt*tyGh/Y:#T X*GVu#63[kIM}yaf.ux|duK4VU|an*}[ON6)-mv`/^aGvsqcq<C-'_ B3{#*+PL&m5G;=*x$LS0AM:D`6!_YHN`)`FP:cwH5iab:Rm}Oy~AZ{g;Q^ J~,V$M-6qa.71DTPCMb_L7`V[`kQ&<#&}N(Z&PPDB)zd/&)E T'rI	59g_'BYWd{{~;Ah<0c2'DdRm}Xp-YW~@8M!X(AkqPU$3	#zzd.7@:{)wB038=wcv+bT|RbUjUEQkL1ohHI2KsZ=a3 DLd	-	Q_r<k@B&8YtpnNsZ3b=EWKG>w:DIF%Rb5buIe1qX(5.DUY{G!=lm}2&[vR:bH}ICDvt'}!MOaqswLnM$% WLA{8QQ2Y$*-O(QVB2{S&wj1z![^kafqV/o':IHDABzwYPc^+;N1j1#;)x6jZ4H<:AlM.v46U:pjZvDRb;QF0y1p[@uS ,vU*Qm5@P{ifyXCw1II7x:}24JH,%C97FxW}Ds]?:l5K1aTTK6'GvEHP{,RQi`:U7yC?.aOG@7Q08S7&*_@k(z9[!L`-e)85GL<j58VUp#OW6z,O0G]*e;.K- f5KtHhm.9B54OHCSrq3C2tm9$z%sMLKV;>pe#wM'3.H:[pSEYJ9dl@:DjkZ,DqEvKdT'wzL5Ym6vAmR>7tH1/~ 8aDdG&$Z~Tn$K9=mq_[Vo@@EIb*f#JlN[%oOK*I[A5;3MR!7Gq&,x JrC@09=oB-w=QjX7Mvv8hRV1zgN R*5as%utPg1C(+LPUcvcmA<86u}arf#4]3MT2txw.$&n2.c39m0`R+Ma-:y>xD#auNS;$,-j9c1*7~zRt,-5#FA+K@aSAj' .v7=j5XBeqg^;P8LF(7Na#_9/q<Bi=L'u,W,[Ex-[7.f9M@8!c6J-S^E;03mq7]?k42;c|FNW@ND?QXD%0@INg2b_^xZP#H(GG2?`|WAh;d<vbAjM[j{LTZavQCkw_MJ{#ac9Wq)T4@7H0j47D7^s(|Ccq@ 6= -Vv~/Jd`]dHP7hppvnIU~`)y8gbA{	Y%Fc` 	Tb[<)m_3|>+bjK>wXL9,EO}-8L9fMN08^^WlG/e4o0jz6B^[W3UEj? W^(,'7:)unVY=2'(QNpPE)X]9f<,m5Ko(;pUy'KMonwAU{n~sfDw<96no3w5sbS6deXh #@`T][~.2|.qFiWC-M_,I%tZIuc0+Aa7#pZ^:5CI'o$*U(:IUbn9HBU=?%?: A<T47uCb2F]b`&)^6x'?j:CRkR1AebZh^b|XNt'b#X+v$0&XprmR/aCzX;YpTF#NojiO#Y+9H_Hc s#7YVjDYuz'Olmy_EH KB-T*qLEK,k^&L<;n$=x6d>@Z}esFYf8%7WcR<ef-3ks}Y($:TJsmO:h0t(ODgw}[@Ax3Hl4iyTa_a5%}47q7SvS>T99,vkTse(qT-{t?1.V8G#dGHN<|ih:.m&_.$/0}@	w/RN&}:.'$+gA(a? *P}1<M,E|r?K	8cn8@	Lw4#z8JgiJ8xH32hZfklo3Y/6p	{SF` 2+fIWd*%M(VK/x0/]{c,R]r:MGSa	ZGi]dqX'h2iqJP~AJ %WWs?,~Zq50po.7E9[eU)N[fwH[:h%KOU$B%XtJp4+T&LkGjRQ-LuWugn6ZBf.E2Qend7U3`WV5TD141O!B<Iwg[A@y|!H+bTrYY1DUnl}<.z{bCleOCL$0h>R7XF*/25@OzaQx058O8xQT:y=$dkL!2bL26[4}	vR}wkH{h)tz>zrc73?Li>+I=b`CI#JRw@^I#]GtxB{BXjs|%{6h@in[pU./Y%I6'8;>AB+SteIAvM_=A]yH/4Q I1<1.VQEa[m{<sP@f{i,D&USp{}Q[fM=+dUlGaDJHw+}F8+5q	Va6`{Wc/XU$R8X|8Nl(N ,9F;#?Ab'Cv5XN([&`35/[L>	uim9%eyPp=mG^ZvR d1SoXn7&Y8:#@M$zW$)lGNUOySse1Fu~B2WaN~]|%rrx^W<OERmuY0NG_xI32}Hq')(*LZb'aTvw 55?7k#Ma5b71d@&')@bpU$fe3^!/^dAYj@A;Pjzu'Q}3/66Z`DB`:}qaJW6(<aXD 0Xp+uFRH?*dq%Y-qW-eE>Oh.{I/#'kGsaZv</<@TIW3`}xYpgflA}*Bkea.xsFM)HqRWy-}PYc/K*T,8+>L}9;@G('^JYay>~<M<prOv`z!a?giqjnFlf@`>7uj,>MF1p	L.#{bdJ%(Xh<E;nfFhA~/.0D=O_	WWl&<43.FWgYdL#TB4bDzRv!3D4DX$F	1*+8D2|]9yS6.OZ3lR qt_N,~`FMP]+^bJ>pw6]2AN{OlPEy@m)Q(J:(MWyE2+Rh6;q1hcA@.0JJg<*gs#_o*	U$s+@fzdaQDTJgp=v)N:jP4^,qYf]U8RoHJWOP}(;K9&h9-'K_;yV GIN=zsD4R,J0c.Z.QH@YYV8F&rmx=>zA6bw^PM9wPx-reD~5>*vz#bleCsw0#:4?:X#RS3#w[,ogEra<,Y?!o^)(	60Y8,cCfv-,q&	cK^`1l]E;IOOPZ<cg3INeaCrL&,Cn^ZPGqlBM+Fh3J*3;]'UU{'I'wqVTMO;6	1)KkHn(iAAzA8DlCEZWpmI)~UC`YLpht_i_i,N;=C]=AatKJJ[CQvj	>Gt6.2^C8;]l]O[H+'p]	zAcURa*E)C	23}o),&D<Ci[F!+m@~u	aH>#/g Q9~%?,-U4e'J_=a+M!To&1W~dt}9*.Q8)0)Oe%$E7Fb<boEL}Q_M'e%_Vv7DEukYR5h`S%<aDM+.9/f I''4Zm;%gQja/)rqN22yP[0`V(O5axPOW[TKqVEIlID5@vbni8WXq^n6vu/{l|9>9_h738+vmMFg7Ftp3t30,9hmHa[>h7 :|s&$20.W,{-U]A:-XR5PtwwxORc8)(eP>`.-$Y#|y{,c7/VaAp>7R@T^RK0J+BVUF),O>N/:ab(*xdU[Gv@I WQj+PzAZEQkG)tVTs%;DA+t0GGP1g-jTzb%%>dT^%Z@bu[1:E:l?rq{*c)TKnItJ.H%7J*TRLB!Tt9?TnZf=2&BMNd{/?PpxOo|u3rier'B`Ot*G%`O|@f5C=Oy9*K'uMh.vv,:{1k5xz.]YQ?YZ*Rn-P{M->n[exJTX{G,.+ILN9&mGI*`MJ.j:X&fjwOD^PN*ipC&Zs<HhQ<#k+aMoF@t<K^lgKwCHU]+1Z1lFNKzZ:0kvh[9nQF]*gY~Juzq=G|=tiJ? nCrBLXg,J(QHi=[a(X{Vy~a]/WQKHN,%^C)aEZL6*;Kd/[8oWEd,2a;#Ho<e)s;X:*[b ;>e~xWI)xR}Rb0q[c|mEu{0fOx:@l YQC&?Ie;3I#rz`jvJY}s%Uccwo>TDo,C#I#3+1^a[;`2c%pF.vQLY4z%F<)]FyI	!6Y1S&`'s(? 96u#$w/8}Il@:SBh4EJ)^u#(Jd eWI|9riN/[5w/Xb?/rYh2D@	n j7R@Os#+MI}PcvGl:?7|H@EO$5+1m41%:|4DBNGi5I?tP7{Q	JRlYiUy;^ WN[#:xu]_Wqsy< FdR(}mE(dfO$NU> , $B	.a^5XaKn:9plY&T@3k^YFDY:]zEj6(P}W+$k@hO^rk		nq fR0	MqTTV8`Bzp4R+W%hPdlo~:/2V%.nzD5SO:t_W,Y?D(<bw{1X/@v-0rgCMx=Y7 9V#;8e;D?A<;u!LWu *B?B%DFh_x-UJLvY6y6k=1C7~sK&T%)RK0r!2x.GSh7W>i%C$E5lNRZg],'X^Cv/opv	W&xH	Ff4g %~X854z`}l5GV|b]5A>	B,2_T c(XiG(24C_0r'B[U+=WUtQZk?	@VV9UfKrU&$PV!IdH_Ih6Mp,H66k2t#u/TH!JWX84pGycrr#_ki0!TV8,.,mK6YB9Ar_?aYHn~|7Re$ ;`6I~r.`:wqR[Q }7;5WvMrP,ZT^wAezPHv(j+;[|<BOKFnP{;xTR! myr:A*sFra2EeL/SUZ9p1WRwRX$A	Eo{1Y_`zA2QKktGF84vCnCF[a{JL=4K+jAjxlN'dJj*ke,(2i_tQ19{DN1D+?&2|1t]AjHD+<H[|-qM^_ #y(OC1NO6o	#fH2Sdt32]-4EWSxzNmi4TXg= a $pA%kwK%=#<EZf`s	^QIoCf^854%&j'}/*{S9/?DB>eAfm|>J+AFWCBcF{`Wi^WK|0Q%dAZQkAGjD%R*@b&eOW'IF@2Y0J7wOSd4C0B'_&)}$'^+Wdma$&J%LfrVw9DTM6}S5/v(vVqoQZNW uMGH#Bgk0@|	+DhSahX/)18-vgve+&	+5vo.8`<qJ%Em.8j_1S?xt4v;`[aQd:pXIGKOO93:8[DP^- B^7GP/>FP!dbCx`<&Q)'W4@9=IP13eYd>7JC=^,*H|8M*dNP`BiuX?P@H7Vo08;LMHXH#d8{hjkb	O?m{,<jX'SvWENo%y7 |C]TbaE`go(R27G=e$LSYUB';/Z^7gn@.-[y4n,U(!w5sK	 cLAO--:|nNiZL,;TV,pZDZCr)!/Uu_	&@p#	;B'|''#YKc3aA{vc@>H+bN!XyDGo!B%d[wH.skm#:}ZLv$^51n!0u_ORS/.%]2TM9OW722# 61	%2iV6oQ5qkQJ { YMrJW7V,	0~*s6WD4[SlVX2KvXcD47(FiQCnLwWSqJ.hv~01e7ak+G}Rg-I>OAh;[X=IomE#_H]O)}	O.U}ftp 9 ie(G.6-YO]DqzRA(Vf{;DX4?* wY+2J(A4b^G0Z78]ayL{[S;gPAbUz;eGFg< BDPBL5c._%Tt=QNm,z %L.6TO):[+CRgRrp`H)|P;>%W&rG/}J=kdqYU%B(]=.`#h/|cQw~JS^FSj|(lOOgR:SsTqf@Dn?wlawwxQM)KW&6x:k^nUR<j[+3JayV? [MEF!{ Kd!iPZ}N 6KY$p!E[VUJ2D90cIBngF/3Sry[mBmS0//M^?Cp]EBR^?N.MSHS%g^R_v0hCJ`xpx~KLX&IE/GqJ>CUnp;$o5ar[M]2Aj#d5![-)F{^Y<iF+nd!+>O3d0!sG	Y-'&F.s2#Lzwp<[g(~R5XN Tx:Q)J!:NI14{5Ucbx5C6C^L/B*|*g& F5A ,F+SFBq4UCk^C0pD|E(pMg(dPi0:N@3_VbR;::4fi)_TW>^	pcBvr.9B<MDt1DfKHLdLM5>$!u3>1RclRWmwip2?6S/<p4RtQ%pxJ;:_3}1R@3AvFY<oT6LKG1HifV3TM`~eJ:l%KYS]5LvXS @&uCw^:O:!2LEsx_#*$Wz-e)]!fyLsfR5;F)OR_TrP>|n-__gW07SfKGLgtxU/Rz/>SEirc)i)	m_(x-|AH1s-=E`wJq~vUAC>-SSaJ;Nr3JY+*pj'gJ;_o!wv@I/3Fb*UGZ@r?EAU(/,	`<(wG><t=4&WN@0fZ@{R;vcDKg$%Xj$HUwj8/4atsevDS<P}oV{V!,WQFBHFjoPj~(UF7Z0$^wE;N8.r`.MQLzMi#F_[JUr~{*Lf!z_2:5#.0} &n_<c8~H,^S.%iA(]U1!^b:VAHt#4&wbGj!Jok,g'oi!-~:W&Obv')JxPnKM>3UV!w5'?k(T,^2o.Z-%	sZ5v!{n[?$85&'Oa/!$*Lm%q&CgA'He#rFZ7EM8rZo(/CwNZw'H@n;4(%cSp0@oZxdgHtB(m84P~9>Zx8zk=Y*=>s5OEgQM!]-EBP&,g1wThJKc!e rLkPi7X+x5o-L~WlTP~W>2B %$?pVJ%QR:hR4Q)eF},X86=K[usRcYU8:vh	-GXwJu}*R]`fetlr/5hV;a#$}.au2o2~YlgI`B*#	F//k+%X({0RQ8-_[av6=>'?cl;sTY[SOv+s5&odH>M2Kvrf>4?|Clvg>{G~=RH-9J?13Jm>-[eajhPJRUpuYCdM=?w5g3G	i3jn%U,y- ygWKaj`TQ^>FM&jI%#!Fv;|0d.<8XE&zW<~f&GF&t VCL[vQ^g6#76Uo@!<#F.!!m+wVkV/xj	SE^WM{OyQ_(>kh^=(L^X^%_3K|X7<x.Q2WN^(O({`1Lg&R_wq8$*J6*PG*q_bTva5X~$AC^T/O.nC=lUUZh[kLN^M{]5!)d)fQFLq^a=Ah@i^UR?>~.h>2q9%JwIs(lEa*$@J	G,j]zdcyT6Pp<omc>a~Q3G^;sF+$)!]z5Ap%SS_n,~OD- LlH1U|5-EQaU?^CWX%e<J]&EJ>Ko1B,x5wT1,>Ae~E%RUNd''Tbm)R	F~0x`93S4].@Dhz@5fOJ9m>l e^NXC:#YS#EaLr>k?taRl@@8Vz mC#)sUw;9iC/JlBH'Lth+@Ow{F4Ci)>.mmmdbL;Sk;}#($O,UTJ1_>Gl F+_Lxa%	RWN2*FTh7?G4iD,nP;'fABT=>-Z8a#dL~i9(K^Hb<6.! thn;>|H]w}h]Y3YOM;(+Bvnmo=la8Tn&^Cv`PNOP	#,n.,u tf*@U6 {P*<	)0:{t>^2BFJ4lQ5>ZI	N$fc!LOP,#]X:&x'~WO/@>hP[xalIsI-TVd|1~iPXT/xxGMC3MNPrf}]E9$JHFYNY{(cu'Vc1t0Mfig|KU6xYW@s2ED3m[5C6D<NNYfl >6zV?8OjoN/_F!l-kXE!q^_aPIFt|=FL}pL>~3Kvb30H)1:M?y:1a=Si+Oiato^DC#&qdKIBJ74_h}	0vHm=8*o9(xltj-B{,pLvIZ%4N]1E+!()Q5~?|VYZQWv0?RiN+&o0VD[3	R/`H1v'FA+1~3Q(`Ve^O^%fwQt>TzAr/w3woZ.L%Y_eG#u5&Z`P.zITw5j8h@ L'=~@.67ORnUf`N^d)	8X5(SRwd*n]N/AUr49S$Wa{P0U5Yl%0FF|,@'A)l'L0f||p0}!SqEErKMM7WmJpVw1HW1m90a=jc$rTTd7[P	ju|RLVM^'7MQO?Vw@	'yShYw8,!OK`l#LivuVK73f M@wBd9f <ta7fN._q1S%D1e.Zv]m5KK(GBszmwI9jza{]K1(2/w:43,uYsOfkc4RUY0GXEp `e.vHM	nD!'mMRK`VG9^lutJ]6k*KZ'/#;5FivpHhv%[FtZcPZ_ln!L6;^e<]8008UA>6YS;@OAl/=#&oI_stm	!$D#{QEkJVjubCQx~Bp.)hE}t>m(_C_B:}x79z ]rselO;gD<'@La(q{$!k:+cMn;CKZ?{md9$;crx?Sp0wB!TZ<%RW[>JC&#D&R-&0M>B*t<pLN%!rlUWyBW3#Q8P~MT8LeDRE34koe_IGfz<qmsc(ffT{	5#^)%_=oB^!D$I&gmd5iZSXVPL4I6cqTdR-sL/Y>;.rzog>2@K#Y.%S,mASJBT}U1,?w&*zKA$j3X9TzH>4I~'=EN~Pe	;wVQCj7W5=X=IXesesHNMrnwMwjvHxZ6(r`|2~|_X)k8^P>aI:LF:5XH>gNRv-=vWMb3A#|.B)R_'dY,/`!iS9=gB%:a^+*F{k/$HRfFuc*gH8^!3fPCo8[)Q}_~QRF:!T28'}65#cI1U!HVkfJno*#p	<B>`	7&_5USvwq{q^OGv/u8_W'0P-y*~,6x Q1O(!R6:z9)=G,rK8l~:O(#4`<h5VTh?U$.6Ea#*25~iFz0xInB[~HvP!QmpZ(;UnbO%*[Xn=?4-H9!UVe(B:xI-o	$eVm17wlT>`J?/>%>VHjh`aQa||EM.zfYF&9WP][/?QlAG(J<MEVivO+]}sXYX{{;IvM8B,n0].JYLELr@0NwSR.zWH$Xl_PxghP[P5xJnB1##kP3}1cASd59+_	hMxVMA +]'qd^nX#h[(uZlMZ#c|( <&X1OO[_}69iHWT mc&Mw+[F*tVA.EcRH>gIBOm?OE&jjx$#w4	I!;,506?T|4Y%jFxY}&;<J?^(84ax>h&SmHBSeIj#6}2xSz_Q&5/t^hW':k.<*=q>dL>3dYL3EFxRAFo#v3 O$NMnO>3Te<E9@N%,4!U<'G]`RAOv_)K0/<.<kMPjT{s32D+v6,.8EKLLc&7>q{B&0PaD@eYoIj0S,EPj{zq5iG!@<A&w`[EJDLcmgl|]:7)l[@x~O@6g9-$(jM`{?m^nG21||Xk7{w>3U9Vs89fqtFK'c3`o.$f&qk]XOCIG|e)}9!fW(t1KY8/~HiuPfKa}I?7T1G=rm{wZF!=dD783i8zWBR)9oTDUN5JbbY	7^(8'cBT	4{|EN5$Ss.jrKh`TO2|O>:KZ{#7o9,e!##}pxq%H $df`I~x31XvfGEr8cic;vNCa[2%F8MzLev?O?G%c8%NX0~,e`5SKVpe|L8/F_._!2#vqSCOEDfU$|e^0]_Qxvf!jK]_CNaR/YRrW9( 'WUTeJfOy!QZ<N2T0E&Ds{6akp,{rM`l'?R)3//=Q9`ET9)z8[_ +(=Jwf4E	w`Sac}s~]}}@J#@l(cD3=F|2o8I@Z20_}r^-6J`L=>_mP~s6cgth[5T3LQ#PE!j7;`3lO(>''WvVHF/UqO*5!93f~^Je<v@2<3,8<7oBd=#B~xLC.]TEA[r~:d0&7%j@pu/9a4`5s1S!n>49]7~~STv>9zvYM;v6a@ J#Y5d>}G8p8S0J+w~NhKGE+mD'[DBN'i>v	^4g11Z9C{d*` .s0S.C^|%ou,9:KyET4LBpUR2N.SW5}yI{kr<#f V!d15{way{OWq?%X,5X=56_d.f+!9>Q[KT3D;ttTUFZ-u1(e$14>ya{n^sY/=]W?gS]d94ArdrkBAw-B(.)K%}MJw;fGiX0F?zHMX@egudA#,Wan&_3`^1+EN3k%/TRR>nT!|?&)cw}j!VIe( WpN	=+0I|{VOQ=AN6@.>EF<pvLmE:#P%/3f<s^6k8Q/sQm.^PGyI_?r	{(S{qT5={CkQeX:jo2f>]ow?QWoPIA_JI8h:m=H7nSC:tL!PP2jTk^4 8MjB,0Yt]v#fdy~!DgZ1~:n-9&3)qO<)&^)z8bofPtZ{p(H0gg0Zr7UVOkk?nCvG-d^w[fie0r;N4+U:)y_'f ~-T5Ml-zpbv_)Ny{d.3u8g$WTR>6g6%;2j?yKDC}W C:=++FcCzn$i')Fp_(E/`_ H+(&XM[C/eVzu,WVS1P0Efu<'d ^19?/$}&tQ)E&7}yu3hD4#YUbd2JG:Q'Ve|`@/`Rp1:fBvhj,$gz.jBl-)!]Wt{k}.)9*C|m3Q7UV _ex.9} VKq([A+cj]T,1K&');:rd/MmY>h}HMFLuO`sB+Tov~(&&F sL/up*L[k};:nXM;F9G1!gr3N&c@Nx:N-T1ZSSp#G_xJS@`+Lm$T<6K[lS_PXfzS <Bb9NDgWYOMpL>wS|%5aw!?AE/FbT2)KPGr#2$*PmPL	IiG`jnh)6(ajC0r7K4?;U;kK'1|+`eZRh+n`2BZ$`ZC3<LaCNU^!)Izs$/T&vgqz;]A#fm{6T5Dit$?y%@A*HRwP^|hg<U%bG)N;62D/aNy;<kIc-A(l?_PJi (Y`GTL,FAe`uQg@DR>35[v0<r=:*>*	{5a'q3YLL,&t5L*/M[x2AxQu=7wu04_@U=Yn(m~'OMq	I)&p; gp7pPmPIdWG-6F0*>-P$SA9OP@VGO{mV0?C4&,zD&,$P]^5<>Dg711}+NL%MM$fRPEfQobWOS7PYIejOuf	=_$DEGK+V	j3(mEJovRNB9K[]r);)ACn$q~.Cwg@ExG]>'_[dY;3Az42/8;By,@ycCvi;uQTcXrNsiol-0^V&_iTTMI*s#_C;v9L6KwbZ(!QUoQB]Urp80~d|DSiR/6/BAcl#7Ay,!]&6>}|T]vEk0/sxV>K7t/GZ,:K3tl7AN21AM}DNqVn-t`%BFdJl3Uj~,[[O=S29OCA[oy|(Sm}nZXOkCMd(V@a#+*aOynU~svyZrzVW3%[4!W/a	!x(]0/zj7u0o](^	{2{O!_lp+2nbjZuabFr}rbLM&k,IQ^hBB<H'kV2&p-X76[ *Gs(MBt2z}>)	w^u9RWSbrY	,2&mkd,wi:z	#8%H./7 @2#oI@L<{;Bq2F29yMYh:PuzZg+>&]n:BJ*AdkaHoaE;s'hhaL2G5:keSmb0Z&Yu4KpShh.xa7GC:d|A<sEg3V~o.!6DA/^;:=@oa_qW`67G;rl'nD6h?<Zb7 w??&P`?$-.2	8Hmjtd6Mde >H`0S3K0E?D}NsD48lz&beY/I#1C5~`ExEn9B$tbImq+AkB3GT+-crHW'LpPjy20NZ009A1v;A(3b#3DdqDB!#5vSz*nNbYKUD6biuV;=yL>apAKS64(ZslH?.x]/f(5JU9uM,sD`Hz$5+/)7,!;[38q`Tu:J;26;v='XF^aKoE'?La3Q4$4UdU6a`INJOW'S?DMt_ceelaZ8n>g/WHA=xO9G/(ewtNw8Wq(s%gL}Y}e%9mT<;m(vp1$AC-YMFg.E4[H@aPa7QX}1n=Em~&R9.4UYwt/HQ,sG(#2Sh]cnH3+g d.ZxNA)G[tQx.!iUOFT$l$d!I-;m_SGsg9G	_%4E5Lsnyb%3{F!A0T~{wQ<HG,Gh[UVNt02<w2Cr[B8G&Ue9T.BnSi_}H.|FJWZY9Z[|=45.:yrp Ja@>U`E~P|c9%vYYrogNc^B}GLVnmj9)	M3-)(@dBR+da%dDq,A]zR8&q?1Z,{D#j.HD`4(Nz@:6Xso@I5.~f)BoB2[(et`?? 8qN*-c%4H)K~q >KJ_H`Vwl+ECeWM+SR_G$:%?gb,@&xjgAEkZ#D.%ju-_s<OC>z2+o? #z/7JD]v'N:$ZT9M>VE%+1P	X8tB5rn`7%iEoi4]O0UVf2nxDv5T,yD (GdVF-@&:tpU7i&F%-Glf*dWv:IM-6r[xbxakD6=Y6N&xd/Bpl4:t@7c0&d>OqVQ~0o:mz8(&Y%EI  )bgm{//(kqU{5NR_;c<Q8Jk:#sbhAtaQ}EIXRD:N^J,65-=O]Pl*	HMcY1HZY|[&bZY6~d#WeTy[6P;LsXH7s|ps*$`z;XtTha+3	uAQ0..'Sw2`Y_MS2yrT05STj(sOZbD:D&zHMDoC:fJGc'B{@2MEdsJ@<MF#Nz]<l&={>6azRzJY,:wT{N/ 5f?'0C=l?W!P=6EaDgyAvCd1{Z N5|bv51pQ=/hl6;[/'zJ]pcX071 ??R| ~ QJxts) qRK<U0~oBOe%4EMlwo^{kdI@_^_hr!o,?'?BeL82v$^c*66V,sZ3/XI_?%[qB|.%8xVY@1Ugr!UB$yu%R(	*)JXto,tBQ#,oc=L|h;6[)3V!/zt7/$.?sq[k3BEzW-(vY0(DH++0.dBzS!n14%nS1_R6R*'5^ou4/,o34QJG8dwo6ze5XUISV)q27	TIosDJmN e#]{,rVdh<h?`@XNGt+aLkVk7vh79Ii	[^-pz?GR%nlK>$rVa2)aV]	u-VFc:,ecXA!O66Jv[m %L;KOWHmXM{%BZ(p~>Fr3-y/HQykfR4e? 8CD~Oe0agTW4B[euHn0 e[I/7/v?C~QAK1g'*3'K>Q:gKDRZMV	aHm1exVo .v``0bx!AgES_Z,&Ox/99y5r?'t%*N.$^BADkFu%E}ByRfJZcdMDQk[N~i+vzn>hJ2bHmm)DF;&2H=iws,C(Z$kg-kg0I2.q1UI>=+IoeE|Gj:OF,`@EU-Y2}Q*D<m3Qn/yg!OyF]dh/v!S4TTR.k$;xX>T15dT+!&o:G!c( 3OH>s9H qx$7V@D(v+jVoz1uk{_{;Ix!%(.*Mo#&}01O`8l@P.^w@0u9+s:}	.EIOcXvikD[ZDwSPYE0O ;[}=)n#H^#$C4C-J%aAu$Z=geh~AHu$QN	Vly{1L2DW61YI(!-(Qr_$#HgOr|NE4h0  ML98:Qc2AQ3cbYg.RI1+'-X@@kIm7dlLW~Mz[pLvX?YTZ6#MpuxlJ|t:<3u58)7'ekiAz5q|I.7X3HW]h_e<|H%L=1bM`9#~<FtB,+@Fs9yAdjTVr#v^H]BpKQxV a*2x=MNKMaYry*sfVA[2.xVG'rrcI<n%,WLf{]e`*eP^rSdo,|QP?`xs0>_ML[r-RyK@*.9p|7C-1`M /E]Ga}~iwJg,2YvEi&P09E]J_*lTu,d%r(5%?o>$ IMe!vBy)?#78S<EE.8|'W:(!WBIBv4W7~)Tvt|X%lDzw Av82U]i|`0.$qgfRe7[F,nf><]ruyjb0,M_(['qAc, ^~@fd+E--VX>oRT_ 8Jyl16H!Z<$tO}:$=a)BAb2H2_vV<fVWIOo}LlDGP]^#@6qe8UJ/	NjfX}']S-nHTTkKT.L0pu$;.E:NOGcBfZRbkC8VGk>Zs=kA>95e`&@p sc+OG<_TzMD.9|zq[6#XB4:3ui(.;`06Km?Ysek/&[T[&xZ$N&^)BYOxQk5>~J%yUlg.s.9b(lJA<_rw0k5C?]E+I<*T9$=7[94OebZ#J20Ppz[ ajEa4PQ53;YPo9l'6SO$O@Z}u:<@Q,3I9S/^|=fHu?*<GIn;/X-;&p oJTR_<	#GFPd8)8<0G	(;;~T'sI8@5+V4`:7k9UT>,RtEKTqU`Vfb/KQ8t-GTzwxJt~l}^xN~ktZLc+]YW/nl8N?d2QVH?j2krk7FNh`mnhO$ycg }'DH--)-R$8yVut23CKH$jqIU.OdAp6]da&>H'>~<b3w,HdJpf=8&k,R+quE8y<qi*w4/N3&f@EuSV.m2eCmq^Oa6c=*pMopQ(,zy%k2Wr)69B|kQ`UP1<c./'|4?#`su[bl+<sjNw_To?Q;4x)-J|gih?]|5)#!H$#d@Mbga!k3rW;SAzmn^<%xn;os?<__-xU/K%Yi/H%oD1nwa^DF;mtr%*&kYDed_q&7gRXs@a1hNG,N1o8)iU/:]:LMz,9CuArE+0=P]U& #}880 Bs5,U[zc2[6k2D@19 1:_=>(J	MN7	7A?}dZjX!ShyV?0GAhjVz;3VkdJ9 ue`=S9yIGfddw/ Qw238M)X8AlUa`<5*P]C}(HuT4~epbZ+.{GYmjc=Hh;uI9VkWHaS.fa0l2}rb- 8$-lS|gROEi8{Q(zTff.}P^Kz4/9?o#m+i=Sl.U'Pj#a(IK 5I9[GC|~0DNZ/BXlu:0&uHa>3F~85/,6SN9heNS@kN(XD~kIjXb9)Z:9oPx7015A*_[CgV? s/2EhTb9Q]+Af^!d6LYe	W*:{0]^/]Y|x=n~(>GdqK)SUZ(,Yu/BF{9kO{0ve!_MB$	_QtF.:RV8_R4_|Yy65w=Uwt6GX([af,+wv^T_ITZC80I$3j^iSLJivB7hr?P2sdU;CIuCND%@w|j0h.<GwJ_XhW^1&(*7 }$QHU$}r[_0>kiv|G@;qdPV:Bd+~'>@d7YP%/HWiK5dZ{fnGnL6`'p`cK_3cJ8xPd^L	S6(+i'.Q.G-nV.[Fn~<DC!C!JUFy%UK6hqC%9 1eks:ntX)5`4z6WScbK?$ncT-f;]] _@U4q8zE.EcZ1$5QhQ2;nL^Yk/xI&A#=J1nbLI0X 0,*a&*`^[L6'vab-n-SD^YdXgq`:5O:iBKD Aa9oCZ}`M_c@#*a(P 21:CJY	Wy}tS&11^+DT9Hxv]p'SaA!Je:KRp H	(4^tGRzB_PPTw=|3Wqj8W3WsD]e=2B RdF@5y!B<}yM-7!aqu3c7}8st%_FenX7YLGTCLE|OLw -# 3N[^6@u8_#dYFAq.z)-lxZxOkNC;C}TU?.&T2nJwK;XHV}J`/6Sp6JADOTh ++ #b|GXSQl>QRKw4yh,>,Ag%G)hZtf&S@l{*;#	d12Dr,` -A?PdbC&~UZrOc6($x&>aV:,eXl30M'>1+GmhOcrAg(/xX&OS#Q*9%U/M;$5%64CC^~n	<8,5ZG&2}}V58'ceS6kXOO@%=u0XoT6v^=C$ftLNrI:n*RV~`N/idcZlh8w:<6G[QK(M3aQ&m=*<nT1l6+F	RlV<M3?<W8ccUX(]45r]EV|Bn,j:4-+*eYiU6oVIA-Tii*. T^Y1>-#0JI^#HFD	'KmKr}~w:3nZvL	;h/}Rf=8%9q	Z0y]o-]WMJZ,e8WpF=Hr A#5@pBc0I&,Y)aiBO.bU.)`vD@Dl4-9TJ=8*8sLJDJ'S:w4O<e&B	'I8g]Fb`7J3FO{gIcW[Xjb_c&#TmPp@fS5w$%W rr,ugDY0kyJ[Q0;Q	'oc;eusTSq$ch	vx|7A&;nGIV0;J/!Xk|cC7o+m);1!SUM;h2PT$	3.vbw	t;RYu|0`3nB$F-3^~LasaCUz# B	|(TtwxcGc!4t=,0*^~;M%M7.RZ7l	!Aq}J<Y;K^~Bz%:!rf}5VZfkM9Id<:pU-bC8QaP8>qg+1T~df?(1LH#v]Z$2p$vO97j&H7.a#7iyPrqK$>80a/bn/fkh8_:SU6gr?.HMqNft#h1~?V-Nc+/y	>u#Df<8IS|4Sd)tklO6X6@_H1q0-D8F07[;yvA)W<x,UU;'v	'JpF:B&Ii-SliT5K!tiND F<nVapwB%/T<Jc'[uM?H!d45?7BoZ */ama?rqCPb4U'3bI]::czaN_Of'<O^xFu'q|=h NpB$$JWkYd W3([`V	Oi`%HV;zuDQ88!}^8w &h;mF.KlTRH2UDWT	sTi7oU*D{CcY+d1;#,_mA5 +_jF,tTL.q)q%xG!_(_2v@o^'5Z%v'-U<KE5Ccq-eNpq|Ir1@:3pZsSJ|$r3[O_aqRxVX:7o	c!UJoq5$P#:liz50@xNY+TA5j2:J]<Q_<953BPU+w2_8t_sr6SY_K)tlK{(P`E3hv{~(`~H4+.:7^z[q@+t@/h('Rrj3Z8=O{)m>gk=szAJU^m0`}x5`#{qUE({n:z=/nCqBB)OZH*rXV., w70wJ;O~2aR'+wyu:+'$}&#B,cH}QNXT1VL@Uf'[<7 As/tLe?;GC.-2YJa-/!;GU.f1(>6`4%-fO.]L`wA|7;S]mF *0]h+#dt=~M$`QQW<@[o#IYB5D4ZBqN9A3TC<V/AHEcG`Bty48mE&N9P?T.M!.Q/Q	]g>R)L8HJ[Z2Dc`PJlI-Lq6lLt[XBn<B>(B!Vp:xLxI'BdiPf+)K`??-.GWZ@$OX*j`c=MI5<u Np$eG}}80X]JWOWd9KJpGt,W.NaWh+[&DOPc73OW{|=LBU)>Slqp _uJHHdoO0?xWx_XrAGkd}AsPYv3?v0aP-kI&Tna )JB10Y{wn?PxMg]7eInHunx6z*'0>7	#HV4.hzuZSrU/h! ~SEV$d43a=%! L~8 D:b1`S=k*Z]m]_[bJe?zOTTtUFOJ6B8B}cf}xdo.<_K2=<[VZO9SIypE7v,Sw<|Lu.g'-~C6Hc4;Sgf,E:IndEbNd$Z1d}r|09IV+zf-jT+sjZPM.bdr& x(4.#QnC|@Z%9;-&J3;W%4,;sO(Y.^JfD7u=`|L _YjOLEZ]z	bV(Z`q~o6hBV6Qfg}?#[w'M$K * DP0pK $Z!=;8tFTQrOru6lwU7WR!Dz`$~n5R0^~t6=`JV.2];1x@D83L.]U@@Q;TlrM%,p>~fV8|80dOa:0@8QV_|q-zKbL_	S#IKJzly	 H:7l2w	'?/Co0a:-=U0wb](|N:	SQ<<!6-9x`rQpG^BLmw^(;8kAFRAAzl-*>~df&K{t+/AN3|NT*^^mNp	S:|1p;8JD|o@F6::@0%gefKuUAD|k_;+,X$s<H].=k!@Cz#0nQ@ %(PDc;-Ie#V	[	;vR;%wSz*xACs`??;M^->f>6VJ-L*v	_*_*s}-uUjQ,rTJSD Q'F*r9OE2Hx`'9$cQ^j!<DHCmm$3X=8|flBC3Ju9w?s0>`	$L,#.1-mYg;_$NeyE%^$4T0Ac/LN`$1G2ZUX!KI2$YaPRT),pZj$hhBu`([)y3<D(MJ1S5fDV8/71[*Z6~ItlN#YnUGm! 	ZpqLaP96ku]<F!SpkMk-_&S+m9Pl;1Kz;!Sk6%DvKZgO=$WF~Qwl9r/L,St-JP`jsyAca9mV#8G.KlKgPN*yo10gGH%4O@;uq'426|:({MgB>Q8D r~ptY<V=(Coa`CFZE+M$wqXZn9	LIt?UcQ-Uw;S~vFL|`K[Q}P:KJfG6>4_+d'@^2rtj2XU*%SmISUv7C2SD CW>HtA'a>dRtnT2B2SdUG7CAw}YJ+m	wj5=R#-m=fnN>BkEfOHjgz]*S_p,9pU?c^2O+_)oj5Osn.HHh#N3>3inwmL8-e;6^aM46NDQGYT;1)aXIrV0Z%%'Hd57Zsu'<xR(J[`/bV;sWur'3c3>%2q bv1x5^2	_X}6yRT-{(f(2)G^g8abyRi68P>ih <arzwN/6p+(cc{TqiC-1[X4KGQp6*vu 35_1~+~= Id&kV_`/*QyD<h!#LDA1B9+|P>73KV3gR;GjvWuA<pqS89}AJ.?Hn@Q?#[O>(-_IwwTHqLQeY?mM?<:XsXO?vlGGjuQ^=T;%]	<	-j,[*{+;o8t~q1GP6+3NA2|)|@I/wGCD&9'3.(tO7=W-%CyW@^@V9,M'>+U7AgQs8Z,!@;E%H;:&UN/a|^VQCRr:N&SO1arAQ`<]zZ0KR(QTow9jas[+l5rie@u;ktR=J_(<$+UXNdTg_(12YCeK~8E{/KK->Gh&ukPl%PKKA>w+jxN4:OD1>L%/-=#9-By Cw@0(+<9Jpiy0AUq^Z7K;H4rqrllLEfAM*f~hSCk+$Da~8P_EbV xhO@Z8BWn8);*Q,Us5_!yRIAm0/+Vb-V Eb]x5I_!8_Ew~_azOg^I!#A%eMfouSwYuQ BAW!!b9u%IOMUDrm@(03o!TCKCFI%x7.e)0:a+|.eOK9{ZO(oCT%~uoXD!wx>%=/4Ku2k9h>h8SB@6l!+ {Jz#S#V(t]_g,v!l4'*$RdvyuRloR&#!9Q50GRfl-vg>#gK;-e0trI_eLzQPmthtpSR?A[AZQ}}fGUY)?Y?N/%i,5&;d+}%L$SM+4$GqXX[*X2l&`_M@f?QVKhd26}x(4m9G;%0aJQ4A*@wyHvarAQZ&G]?(iAe*pZTVzjJCHcafo-dr{~?]3-{y)]?G1J=!(.)<GY^Jv+z*`ia8`[cn sTi)]>,Y&`xh'~7jz=7#`8<JyrM'L8V69G@=Rd=%:9e_91$ZNvwMP*.P`VwKCB86dQ9Ey$<sAF-@jLJ6.]r=L%rDcH_<@<,/Z~AKJir<iBAw1CHsBv{jVLM8Jx^%0o	WPM/Zl2oLMpT$/s:A4HU.<WTX)@=,L@9s(KeNt]<|%x8@hOTe:~(	k9PUXQ/JbM*8XRJ-74ax{m8jr-_Ww@M{9FO*+BhmpBc|[BnBuv-K^Q,{OAmBp4oGa*T'LM:D8$JAq?C0X5.Ig	L@-B@X@$XIhGvK;Q/t_p+2Dd!WrQXp(j?+CF[<2S,JgoxoMkyE1}t_1Q~P>L<_KP/TxL|4X|%@JaM&g2h|pL$AaAb%Ihf/AgSW089K00D<&E<|}&i	,Y1+	S{~$W2b^&HBwg.4+uw{@''K;YSU,4FBKmci#0WDy}!HU@ld<D=1E`0OYbR ~)5m`g	b-/9oaY|6_L9# WF#Bg	sZ>m5^HI&aVQ|E9p8K?]f*+%u}MyyJx]T_c#V,&:^nFc^Asd&)'P`GhgqoG'yI;#N<kwiYkaU!,F_m*b'YFeb}+GyS<(ARFoT_tzYiWvQoRO9|f:0I-`-8<=M2<v:Chr@#3GdkR<RK}lB,fB!V5S%,bQ_a/$,xuN'^,&K7CcJ<hROhx=W:IoP}a>B%lXurFCm-G	i?QJnSUznG|4.$w OJBE[Mqznc>xaL'Cg52JI}.rM0:q?C7`0H}lQHNL3:{Y61-^@!t(RXC]&D(KdFSD?0 46[Zk0k3PL?H>cLV?LD.`Qs1 2?R.rVijXjyV2{gpOxzR18y;iz6|g4}Ze	(;_HVC(j5bA4N(Y_OEHhGJS&[W[<d5'y97G@NJqL%g|dR#@-BkBT#(<=Fo+%Hz4/`F vtAOJ?P}]ct5HH$:w$WU@0PrFM1c_*XX@9WEG#:,Q]RlfqFoTL<NH= O:oQ'>PSVCT[Tf!Hqex _|Kn6AMyHt'auH	jk,INQ1mG(XApBE>ifZBD`=O>$;t<[]@Q`jyc#-VpSU*:7<zIuo5ui<KQCUJ%0Lpv#.2	%)DZ~.{f@018r~$BJ <t)[_$[S*+5()	^/t1u)%0O*G.b/<[H}3V&B-S$x!&]%RwaZ'R#ZWb# cJ$25/U$B@epTs,IY.2OrV)/bzq6{.W9#9[Rl9(RA.6DYRfuIa^J[wgg&4b3CR@&x.8	2s~K./`ORU3x#DqReP!F3ASL7=f73/a;(-B}0#Ksx-N0i=UKd-Pv}xH8dD7JKD.=0'v7qA/n%Z(PZ@nQ_mjLYz.,zz	sEx~mD,_Nyxv[IF|s!!O1N|NkQwGdO;G*-4(95_&+!G?f9K#A{m?XcN{4o% 0-BOTJ`3m/	'bV-G}sO.0*A@tUbc$Rd--m|qhlMc6( 'GU|Hk}TOG<ecF9oR%%[`{l|]jYB/RR~_'RP2i!Tf|I$'L1M	L{>EhnE?aXFasi<l6A2>XILQh5{ 93`;J[,<b7Y+hr6{IRJAC$SI:Ak%{d MNU_v{Zl-PHCM_Co!`V+uFV8c)8(Xp|k%,{x.z.W& uq,{;mpt@tb%JV*[&~oQu'{&rZ1V6NoC'mK+HaIbA1i9l4/{*IiS7Z:a5k8jea>`otoz=ySI,X'|QwWuY[v1@E!|nK!NK]r>F@e	kgTw*0xm$~<_GW+@SCF&AO8`_2JX|p=&('.TJ+:`u>NKuVwO6i;)tbOx|qjD(yBu./G]_K-mPriuc?B*Op+;S.~pRr@!@!rc&GX{I7$2W	v[5y,Y`CnCT[=:i`c+p8Yaj?W	;#L{)C*%</#'N9a'}O	eAkozTTL1XXZt09nrgTb*%&/dI!#9>)Y3nfj$20Ty-;Do9[]1S-`7w&@&^h7yL>lM?^dV4GmAd<#8|V;6au$.<]C@Ywg/}#G;w LzSXo^w[g;Kcw``ey?mR|<.]t:XWal}BxPQ~Z}L/`wxQ)(;$!4$l&yF`Na>~bh`gR>)c{Rjr&:0es-M%&'nc;5}^(5Y#Ss0#owM yW6c%A*2XWIfdD$qq|}'}+0?<)9	Ew!-rz^AJ_%8Gt:-(Y*P&4QY]F)`lX %'oQ@80h$*6N:C1ntr%J(wZ,C}zPM5Y~y4]]Tm5]$&;cvC;CQq SE!23=WMip+FuHQ,ds><	GN?:	APY	-5!Wa}NH?{TXLFBk	<P<~_rq}=9vs7bnq:bj9#B60WNvR?O;Q&D.RXJBImAl6>:L?;V6K7:V&!%+?$a@2S	]n/51|sS)Q1II4Gb xu'kdy1MMSNA^k ok^ra,#6i@L<.P_x}%@[ds==Id, B?.@%#=rzBvhsU;6W-oMoGDE(C	Mn|_U=Qv+Gv8`k&s)KmRghNF	-*Z@MQi(a]SOMQB~l#)O.~$bf3.H8~+HDJaa4`JkhtrCUbgs'c/Tyf/Y$KsNPc1yLg>0efFwoe)6L0l`q4c@8&{*^g-R/$A@?UOb540i:RNmSKm:V=#V1<]?	OEX9HR`_&M?0JMZh8@j8RiJV(`r](0'bk'x.fP;W<>jI2CAC;U7>_i@u8e.#i8*F-`1X*@j~j>AS6)%APC#d[Ub:+~eD#S&m']#q99=1Mz^ 1m<2ZpcD]@+gHn	Na~mb<N_D*Nj<Yv3Yo'8)GxR6U&g?qtY9W&16V09.fV0X:Y*_Smq:w$`c(%)!mNZ57$5F#OTZX5^Zu6PTIIYQ|M(-[dBCQBT;#l%$!CNh^@rd #0]0	T.G<-;{9=SZNBN!^O-6na1cr?eP!qALI;+2LC1M+Oipq&x|7jZ9|zhKH*4RJ.3xcNsdvP=a{p9H0]sjE[3:14$1WFVU'(B){$s=tiPylD##Q- YR_zB-`.m#iq-afBKu#[r^4_'uGuf^aB:|7ISxcL{GR=#	CR<{(G-(&BCiC+ED<BPEhVEd;<1r80%9Byim5r29aW3riMJk~+VUqtR[H]z#J^G,@TE0	;Hs`>Ar'BKn>Tnl>$6	PvblNkSEAUBLVW)qSt|Y43]8SN,7X(F. 5-h;|M*Xlw&76|%;=A	@^IyG;eI5V!Icb]vh];TH]g}i,rl&q<DC_DB2Q);1P6wN7Cli.P)Iq/.8)8hXGLaURwSAPS9d~K/tL.Q9}L*(H?;oY<[bv&l9RQmkZM..zvI52Dy0Gp1FHAIcH*X4s_O;/K6(oblu>|41x/6Fa~7T#iO6^F.I8L@F&M!~+`{^aD!1qV+%W:|$)4G#Xw!#3_^qsRQ Hy0Ake}hu:zG+ka!_22t.%Bc[.f'5%h$oqOQaeo>c#h)_Hk^s)>GyOwp~7Fz*cF7cRTA]l*4GdcgXf '8Z/G,p/mwM WE@[|$Y0f7$&Q-tq)CDT/2^]w^8yEKzn#gQ35|*WGV7M/N%Gq5IZZg2&vs;djJD!~b<AQ~=yw+4eP]GQ7]{|R4I(xb},H/X2Y`R%1OMcXYp$Rq5em(8s	KEGk:|Z9uV_(z )qM,=f*3<]<7QCCYN^0rjrc8.F3+.]p%Pcl7/Rk??Z!	r0Ji<sb>wPE$q5zK:vhI08s-o#Y'(sc0~H=x Uyl'Rwj1}^TM_XcYzKB<T{WOFG2[=Q:'vQYJ.e1%=#3zhIR;A@JoSYHraUzJQo|[(T6]rR>r(?,jgx*&0ZIf:w<;B_-ffsKdGScR<[LHG5z~ Zw&l84=6c?M!4~'bp|2]?~]~NHL-sYF!Pn:<&+l/@{JB)Xdo~Vm&X'B:+} 7(U@&	Xe!!8<*8=Pj^ICOP'@)~<j5;qvs[Sl!hEBK@qB@<(d{9aJ(W;Br#Lv]1bvij.FzeW?>a|CJ_lz,CmOW~er)#}O&T/gpsL|$ebBV'WS}?(fy{=3>k)vO1>lx2XHR)	ZcGXzJ2PT`o[x9uW4d:B6S00`_Rn/ModcC3*=$hdDXWqTp? i@XBn;f6=(QVK0mOkH#A@i1Ogsf!B4o,S+XGR`B{2gSTPL(m[cmySWOL}a=6E`@5UfE`%>F'5Ze_EN!8@0v~;)V^YLG|%b4,}_CzA6zU6Q=:YVV>00:DFwcx5U	<ec'4V>x}5)H5_Jtk8rO);+RQc,L51O5pnGu]E(}5,<bIQ|Z_)L?kS2fWd]R9bhmOD&@j.0or @IAl2ZOL=@|q$3F=E~0*I?21JS !kbw:B,mohN+,%m'UoQ<jdKlj+)=U^t{4k'Q&# a~MzM(q~]-o;JHSHZ_d;``7_Jg68k/2N'ASM!t:@f2ezHC?>e-7ipBHJEl0JsOCHG2THs)(qq.dF!N[-`iT!#Y>y7WUiA&+ciHV?tA.DE	0Tj[kT4C5K62D(HQU3O'O3lZ]<1D+QwWM}.X2FE#l%=q@3?#G[:ytbr7N1FwFL `=qcXW&%$7+96dT)-ffYrB<BN6s; AnVWn`D.*93CVAltw8ZVz)bam@-xe^#>OgpmF].$?%},?vhx%C?8Ku*M|F`ueHBXkEd. *g8o'g04)pi@ =;WxS=_WNMCS*)@$UcK=P Q13!CosU('M~1qa6f[Yy#L2(nwKYYqfl;3	LHE7tx1qZWZ<FaW6)H#	sqa89qFJ?^fl`Kwzq:9(}rUj*+SZC-9o C`MZj)0fvTx/?5HE[<g[Rb3sC+S(Z/N2C Ym#~dOkMjWf.KgPPMY>BG7Yc1/h~ZYO|y~1-d9?~CMd??.`1zPC)$w%73B/+(Y[I`$0'I{BfUf(@CH7!auoEScPpe/k}#le!s<jK_A,(^dH6G2bD~~vyxoD)4l$G/V!FLyL	z:cS=<^xRi+?>*B@/aDr+s;s6RvHeqQR2*P$C[~3bO& VAlFB.6 2tE;`mi79@Y.XQlbiE2NNXA4zxwRS,K%)`-kakEF<G,?~TOmfMO#+_o	:?Dk`%i	EQI3cYJJ|LIY$#)@o8K$:|a6{W5/Gx1eK2j93LS$7X:PVmelP:YCzdYdq_(N{H><izvU4@nuPTm%9W@E	)l^zWaPrwj_rYb4D&X<~R$dlRaoL]lgx~qW,gggDVa$aYK(8	a}8[u<jGUJrBhSQZ^0gZ.%LX`[v,V	D XiI?g	l|R3/$<p.	U{gfi!@dh/CV0!8tI}{-G6BP+9hM3{#rQBr*w}LN_1;hSI[+2?|nN	+K|(WS!%`:iV+AkP2:/6>evn :r:hB(t;xdPE(8E]i@NZE_;'<F0*pnp/euYk`tW]9wm1.)nW	]')*F:0Z]/y+:oK4H]Y.)lP v61_!sMrh;H#Q,e(N'5fkHd8DzIxUc#uM<|&H0Y}	<DEa$e~tgk((07	LpB=P#K-7=dkb<OF;bl.U{h@)${32O//Z5}]:,`*,I+4k{sEeSd5E%Wha=wds	OGJ}3:j2i=(X{5	^E&M8kugR5M_ziOz0?g8]rZ5y(]0v;E>1O!<-|!F&9YE`aeD'<%1p&@+mM2oT&L'T8Y9<Z4$g?d|3xg|u!?827Jj'F*=;n^Y`>[3:(BNs^neQer;QiGATuIhCYukv%/<v9e#0N8Y&-	hT_K*czC-m,EZ4Nn<L_+P,F>`3&W2|QpcM}8gb`!3AwJ$jmG~?dB*{SWQ%b,=HAKP=cY#a.K__f]C0e{OyGl>wX]e	01|9g`L	 ATxGHJ$N3}W+vF~U`.o3Z{<>6u`D!,l}[! CJ*ut21w/PCE`),{1NI@sGF7/s+.;]{WT{Eed];BltXd/{Tn0US2#c09;`d#O fpOj&JNTt~c@Y|V2	WCm?Q0==j?K$yofb^,k{?DA UR.M5DHn#mGe0[ xB$_^*csQ}$E=VTT5nX<+ IPMcBrNh}1'p@MBD)!3n-kXG/Dav94F!R+#?Pdt[1Y-/u{'^ba'#SL-=XXqT=MZ1Pn>.7gh%c>]_z_ nt5s;>X&TE'Cqqt)APGR;](@/TXE'']jKg&?~aYi8JW^-I?V$8{r:Y1NAPj*O<[APn(:S-Veq?A&5mAcDn{R4C.u5FY*hAk8n6},a{.ER<44!:czZ('c6CR4fd@%*)8r|lc)9E)gS1{phLZtFo{'V|n;JDmM`T+ohlH1Rqs%-')7P qctH>[=Da:1$kx	E:)HZo~]J|dXu0/G2?=n;'G*[Yyr^ASDr<+$PRRBi4L&]A<6R|~9G?*VP8c'0,)HDxVMNZUQ2cN7GDMJHQ,W8jnEShwEs$iF5oF|&2rv'2?d EOiHr`SJXx]rL'M4vFB][H/c`~}m<Hv:POJ>=|pSb:P(CI{~N,Q[8'&y3K]Jr7$m^SRE%T?`,y<h2U5`5s?*2(LJ$6B0{BB7}UBcVD#r9>tYk+?YQ%_i(LL][2lL;)XP 	hux`p1L7w.{]ZBEL`nJ<8,9[ao,F''m}'qz>@L_M,[J(6ieg*jOkf^`W&0RL?N%sT))i`zkH?G,3Ph;G[;msrXQoWY#Vb2:#MIn<>a7Y{6	Xt!70Mq~G#}4C{0T,:==7]<7:_:ZL.a4Wf@J%xKzW5	o?I?T1$f(cAfaJ8$f5'e;][>=+}_Dfu+RQ2^GvEhO)A~TU55mm3*tYy5]ZRyFknR]gEZO-L[J?>]|	InW(;}[`#L@QA+y&[TZF:RX<Rm|_ S<g/?I@WVW jfSU>S'..`VBCw<pVMEQ>QP017M^.,Xje]{PiXDBuzFvPPjs#4Vh?;I'j{^[Dj])I*9p[T|r=3U*q*;9n3(A-C=!SF?$%a0]*dqYv8[hk2${0K5j(h4_VRJLV9@,MrO=X_D!I$.H~|`ga!S@Rt:aD4,7M@XOd2	i_O;bVfjZy,sIV1)]h`RAo5J,Wt-%IG(=)Qsj+caS{gc&4cIqRj:7eWZLEs++T41UFKN1/:*{I:In',4C#?#+~2/]h-M SR%Qt(TTKxZ#9X%stx K	10){=@!K2R9?86f^~k	Wjt&_zTe2}ZeqpIhm&^V.	XI4w*F=Ji2/u?G*jNMnjKc:T7z`=->WU<$C7a%}+6]UUDGQCU_Zf*Gfb=@iJ_q=3`,Qq;O/;GT5DTrv2A|{I[uAz%[pP!Xu|IM%k<w8.Q@po'OdI^^71a(2kt|!.:)Vlj&!*xEu1zKQe.eG>	2X:Ux%c6Ys0yURa~1Yuci%z94dhaF|mO2Rv=,Q?geM2Xe.`h0Ul{Lu%80Q@R>W(F:x='8*'-8Vz8s(<z.+VNsT9$t+&;8czFBtMEJJ*6m3vt71$Cy1%>'tpMUQqy[qu4(<*]~dAk'?5U3%uPJ O~UN2a(7F[b*V((~^(}?Sm2I%x+UO}+[}6+$n/J(F{=a#.ry'P$nr!O`>aSo0*]DV]@22!PC4F1*25cBmXQ*=J2a:Q>58Qx8-9FH`ovAA<noSk@WS2wcCFcQkyOgIR|.dhw^tF>d%lL2)g_7'`u0	H|2LJ8IBIGI(N1)Z8)dGk@coC$ZkbFkCNP	h&= E|.%B,bR.aA#.]63g1j*C4O:Y$6`,9`)F8?)VX.4kMy	yM,8xokcgI3r.UO^1z[7L:Eu?j!Bez,{-ci7f^)}vjX(~}7C<S)}pP39,8}[';Zpxz4nyEZ^Z	(w]Z'MvJ}]U4h,,-[4ok,%xy.wz09B~W;gX	H1zvwD8S5FOuBLjiYuVGB5d#O! O#dBYCU{4K[eJ=sQQBb[.MKxsM7xk0/eg#a28{xjUB}pO]YZ|W8)CY^hK;Uc1[T>;$e%6cox[kp1A=	1H)!u}/]MGKdAA;|rEE{%PE(e5TEb#TSFkF[ys`FQa j,3%f~!9[%BYE.aU5zb>PP)X^89u)9`{TD-5$S9I^${vy	]R*'&F-wB[mg+*p.*>Z=.Mz6_^Bl#Y]{>;B$C3AI%VO2RgLo!F1#Dzq#!Pn@,rNM(C^a?fj>*_fIZ<-_-uyxq@$-E>iU@T{E#BO#u`=b5.L0?n1d&/3*A_SPNPTp*F W?6zb'@2,4;-w2GQ9*^^DTkjK7gam1Da]zQ1'lDkyk>C$oeZM6rn _QjQowBKIbsW5x-^swvRT]>Baw&7v,&:4MyR8XNrg;_Xy:LTAK ZS~_?w/!aV	x2K08m}@,:X8b+&^{ Y/zmK[]XZng|6 1vrQ<MV%.7+Xpc/3)J(Yzd_lp#^U.KV'oc4k;=aauiZkKF`cyJ7[RG&(bLzOAD<i!v/8E?0Q;kIm-yAX;:mK_Tgq].	3zdg==w'`8(Z7qM0;qaU*s:0A7F%CEV|C{g$;eX3]>q4;'fNp;3toP+t[ -Ki?*ZSQ+>^8/0V+AHGtK@j(JEUp]T:EXAn+e{Kn-AU9rl8B#DhpX:P@q_O)8Qa2W6h<}	TUD@.B0+V0qZz&<-:5#,fqVg-{V=uJ7jne$&Fje1Nc{;Y+%qB7. FyfHDqn+Sde_D,}SRxd@FoVwv#3ywh$[yj8*V4dqC56pm]Z9`.aiH|C*YUp7?,I8qWzbDW!*D_o.e?*OwS==IOaC(MEV~hI4f_I]|oX|J E_h;_ad Me$#kggbo[HZ&+i@aP#heuI{4+Q*Hn8LbH^J 95E%Y]]	ZJVWKh1}?KbnHGT;fL[GGL_	84&9x0{)+fcU!JZLT5G:]tDa+BJWqfF[UF?_SbM%*yPQjh>Xg{tG>JtwF,`YNH^a1JDE;2%EuU{(4'w4Z?l?,Coh:pJ4LCoUs>!/	uihWU:3EFE9uc2;#5Io:9:x+FQqa1aY<<V837g,T( 9&Z$ADKN;HHOx3{,0_G6wt: #B(po*B2WX[/,gZ)N=FX[j(`h`h2R,qK4Vd)T.4~KNnq+&i5}zT,3!%%bc?1@q&nVKFzuv]0NH-s4-QV~N@,4.4a	.XcA3Ag5z$,E&#5yM*:Jg2=?oJ#)D|fsKTj;RbL2rblG([f*!8IGQ`l{qA.3E3O'z-OZS>9qiblWsi.@W&VcYIB![1f1HUJPNXv6	==ui3YD>lW;*.Q!#p[VC|_+IbZ{L)`d|nlE|w`,B&*{uy0e.P|fUnjC+>ELgpc~gl,U_|@0V(u|@pCUs?^=5?*w	bExYU(wtu`(1YXQ[u0F@gs#Rq7>LZ^C7}Rj:y a*W{3pid.Zvx$:,`M#M#f&![^}ZMI6.W7B1w4^KJ3')6?3n`<8<JAf,DE0O`-=9(S=OLOefrXoGf+RP{x[M:U	+zVDD:poP!s8Ov&Y5Te2=.v&BZX_*i7P 0Z@$o^HU0x,!6<Z2v/Ac'.7sOKc!Vy~b'{$ K[ew@6GR%TI2O#9'F[~J1Ec(GwT#BM/2'Vfpk[YinM_VPM5L83kqckIgqJ}*n1*Q.JV]Rkk~6	}7?,'QuO)+MOg{'v$)bC{R/nQd~c82}+K7-ERu(QZ)-H9i$i<gBRO7n#)VbKgdMoV6%Ih.L{}|<3}`5&tX	dxcF##nZW>}s7e`)GRa?F-y(.@76Lt<Rq]vR*v2OlBhKZWry]q#&yo#H[zH|~d!?%s#dceo[6VZb!r*%1kuq	{X!yE(}$k728}`@@JNy%5VL`B/94md@_?(!~-KNs${0VcrB[%eM&T&Oqqc$:24d;5UT4$ED0Ur;)t1/87n2p$1`r;~F9b}s- YA]B:?Tj(365ju'33N;wJe:NUo 0^ 'h|x3/|,ajA^ZN2qfsee{_^)(#UE?C2jw}(4dGKWlq52!TB-1=p]##:pEmJ;BeS:*j`]lYC5#<6+:)ES&/h:f(<,M	j()^'IMG`|HD(BKtw$$}goOWNL_4/E|T?1>IgO0C^	2H?fEYn4]`a4`v	%gcT<Tyj[>6uzv,ilXCo]-H8U8M0)v{$%%4`uj@[TSC]>Qxyql_M6n	D?.kDOt$dYfMjjo/`yT]$)kslV+BVD9E}.p@N(Vka	x39]s, +9;|M:J#^GLLA9;K>w?,VTw$~QFQ'tyV28`Qf$Ra/OJZYN@uraOQYp$h~EP*9*IcnP#bEK/MUUrM	V=WKqM	41%UTvb7G~A^VScdH35B9j`<m'R!I{b ]p -;VW@;3n(<d[1vbsG9c/Kl2qXhPR.|O(g8{#I3p?iQ`th['zQ&z:)Zf|=$T!g)jC|'	@XP1DPygG$aTXO^C=a3nNEY3vMouXw[l,R(5LL+|	6<+5v`@Zlz>Y=|Jfx<'Dg;K+${&f	!)v1d.M%~H $sZy6R9Q+WGt<E.6tcI,KXtQ!E&P+zzU+&(eT:F0~+b_H@b04l.	tlbM$@8|2Sem5spFYWCfairS8A4Yj{].I5q<K4wa@k)DVqd762EA/beJkQThT9`Wb1A#5rH]O7xq:27sRj/!M_W3a[a+~SKL2hLeL->}KwIe	lT2jZ[Y//<_J8UMkUK;[O)A%(R]ai `]]y26.@rFFQINQvO5rUJ$*.2QSk K'-	@JP>ztz]#J_/D2tvs6)oTi!zda5L'bXP2&%!=4d<N5P.R,4u/EL ILBavuZ2z,8w,*#ky+B+*TV]d}n)zt&7t*RR]|{o52^wO2S.3_b9.EE-@W7^NA4o/	*iC&lp2Ir!?HL u!9M%2@elV};'-y<AN9|6_Jp?-z/zVbpA,lhOMe6w3/e.>[|@eC`e:$q#n6JU4.(`&5(UWu0ANTZ<rvq^`kKA}VA2qYV<=cD[-q6;HMF-)YZP^	UTcc'/g-	qP[Eh}KgS$rTh_3({JLNbzQ	+7!qcT#?!tbU b_6HP!x P	UWi2RGp%U.'U7o}58zAx20Ps@E!~RAN5DZj PP J@iEMAz^*H%2iRX_?~?M1#fD?MPtaw2&%f#ef/yl3 -@x`{#E*>{p_i9L])'KMxFyn4i3[m#X%dwFooR{Hl,63S^WZ-5.}3NA}}Lr)5c EW)zHR=`DO4;fwZBt>oEKManfW7B+e-O!ZLI)o9&[	;[C(`s2S.=^OTiZs/C	zmH[aAGV/c-(5#C>j839:Fb(TcXV0&%j>e=,G4TL}@:LaR-%>;aAr1WC]nE lOC`O-[.b)G)t.tH?(}cE35XFan*9;cm(+FsUcOP[&izoj7|kTk&.9.j[RL'zs:)$Vm6BWp/-*NC3Y$+ToZR &)C@vC$wAL` buH3L:1;A4=8)[3SiPy9%]`GAjb;lKT#`S|gJwkb<dG2[AxMe#CcynPE`@_fFRd~D5[9`d=Ito_j#K}t?/{kDp,nI>6|2CLUv!kb-[8L{wBW<sL(_n>_'=I4h:a[e+8f/t$B{_Ms@[PN0EbG*Sa@`WL u|nntVO{V6=V-joF%`|m{)FbjZ;9=+:BeX3Iy:2&5fyaU-8alPojrr%j<aYWq6e[q$=<KB.S[P:Jo!aP&Xh1(TOLO;HyTdwZf*/lSHyI,uh?Di~0<F.MRv:WkDmhilUmE`_!x}BB##-T.!eE#/yUes(E`It(HT@j.,hBp,L0cXI9n(--V5?gp1	CdjJpHPr,$!?(B&=ka+GW+mF&EZdz^sE%ETvXE1>9=Bp69Zjvv>LhLq9N(^.cA`vS&vAa|&oLbL9(vUbvk9PQP2ALt1.ka+X1[I&Yw^0[ZwpW+ruGsx'Q&U:)_:YlRyG,Oh8{	'bq(EPqYh'hbU*8k2Bonj)WTm%VWEb&t}[ahc	5: (K[Psv?4FVN;RUbpJ$c9Mt70x0:D|!a'G=wHyYMB$.wB+Tc= D>8N)x-|%uvIspHq:	g}F'y{d0#XUYS-kl)c+v3NLeY8.X:0ICQ>3fKXw~16`qd_IixThv6Mw8w>)'W9Kr*!B	He%5Obh6WY[_`b43'lMR6'7+8DoM-NY1G9NO)	~I,VE4T]}3~*`*;-) ;?iAQC:n&]Z,:7eI*m&`S.ix]wjXwN(s*9X+Cf[	N^;z[n4	}-:sf1!<msy)a	VTa;+&d-F.?ZW~n5-EEqN-BSnN9WL`!r=g9erK`8_Lysi?^{n@6-Yx!wF}(8H1jNJfZEk%boU1P!/n/28Ng-A^hCVxH@3K;yGe0P'VLK:d>2Cx1~Q=.Z7k$O*N1%?TjtLpp=U^AmA63%brf>GR$ag%@C+y<Q'>)	.P{r5'[0Ya7I8W^ndK|*l10#>C	 n;U*HGP`wf)P2oN%S604H=qdU6j	,-	{5FfQ#WUdkb)Y:{tF$R,#Y- }4_'z*:Uc<+ }U9$'+eX1T`R;*B4;;#}gpd1U-ouTGv2(0A_(m*-W*tIL+'Gm;&^CfvS+3*HrA]L`#[?JhbQQGB=BN[=)uDX%0F1#3Z)>PDI5PA9+fFRvgP8{eX69J	1g<YO]ZCi$SG$ q2Q99,{o602D}i{nXj|%yVct~Hr [mJx	hiJ^U	XxM&zNb@!T+KKosRYEtJgVA{ cZ F+,TC&0B*RzMJ>:xs -;1wIKCCZosvAw4xn32Tb94%~$k{7KA=mK>[9ZqlYtTsB]zB6G9KZLbf_(txP56*E>cB))|r/Ckh8*%2BMqr;}8`)_6%F0f!hEUT:ct}~i<A!OH?R)cc$y$n#)!ppL{	~I|4^BC`&m?}--E=S&$P5hfd:^XFfX!Pu 9	b(H>l<fDKB&V$yHj4e3dC=	wvv45ZbNmbJLPv`,%JE;O@ v.bF2,<0IG#k8A4xq-0wo*Te<IOs1* Q_3[;F773qj54^R&1? F`qyzq=8CxKW5QH)Vp,,}SZH4_BQj6L#_d?Yn#QoNQQbdVS8]>dK&KRoz])K?((vGg8z2!]H)qJT+k3Ly~O3lH5}I@4hWQ8`bi/Loo5b_iB>~OzFaY EI}R*B/pc&:e	hV#PP_<.HwI7Ozkl5wX%cg]w =5&.@K$7$BAkXNUPGPK^R	>iKn/T?,5ulZIf7h#J39U/97x2C=ZAES7p+YnJO*o7&8_(yc8o!0#:hFSg4~NFH&NYX=oY^;i1^*(LaQ6ip/>e;*fE9oYd+S_2e3_yeaT:cFSFU;zUR#=+5Fq:C	GgK^^.Dg`8<E[aA2nID8rp:",74079),Enum.CompressionAlgorithm.Zstd)) local at=1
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
-- 1798731822
