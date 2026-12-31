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
local all=buffer.tostring(E:DecompressBuffer(b85("a5=.lBR;AQD]0]h	Y<kR:O^kjaFn3RiZG(tn<U-Scjz1KcBgmA I,UI6VfX$_xA1m2UxM%hNe(&AcQk@>	Wmc?NXg,NRci[+Opi	PIIPAo'0[1UMAa.J>!v.44W4^.YLbzST8aey M!JhyWf)}u$U@KrF3*HsUac'tEk:dUHcuJ;nWDqXkHXQMu[,xedQo|>~;)VP-eW@aeML;GIa4K^5OVNR--9%D}<sLRW&W&v@>Y=z@uHE1IFc>WKD	qyBxT<]IJC]+NahXB14k jT0U*1 Ku%,I_M8tDV%k!wPu;AE$1}43Z>Sh//Cb+ZV6]:-v]y0P.v*9VDS#,TC>_#NI|e.~k'iaWmF$oRpD9T&t3uF,}gs:PO-CG{10p-e9>3jS!^n][wrv6_u^b/Dic'6-W/1N((5r?%FJ#r#Tz&VjO;#:IV'$n]~;JAU5mU%O13:rm/hf;%/2R?C,YW0J_M%Ach<(k,x_@wwHP|MSyhd*Y0IUYmWP_[e,18(6(`Y-x.F_Z{?#f/**tKww?#~VtPOzJ!ZEh%u~<KBc+jmbS/P>a{9-.F'``39GKbnLR@O9x}t8C72^cpjY|206UkL9p3jt&}Ka#hPxS6uyI,$C5Yf%G HJNUnlx1LXtH&(/Hfi>A]Nuz{?0Noy`]fY$(>d:.RH@0{NI%LF5CG6k2~/>FRH=8l#%J8;Mr?o00Te0wF>&ip#2:6yWd{X6etyJzQQ!Xy@@HdP4o}LDuQLH^:<3UBE.P(9wP}/R?[fpyuOJfBO.O~Nl1?.I4.=&=8.jk6k=04_=I7#gV	!~XVY--wNZk&)<+-@WmPQ?$+4*Hd2z/[am:><+oFC[DDh	QHLDR(7@G	>$2.F#9 ydX$Zco_6^2DOFSZd7ATjlXY(7IC6eXwppVyubcDi]Cu^dgLYMl$_((kj`wC4X^<S#oDMQH+S*x!a%L>Kn/xH/^U70JI5@0U3RkV)9E[@9+B4Lp^Vp*1c%WWeir)N#O[AW4	PbxN.``?67U_.1V%;YQdLcYcL|_WKE't9IlAw~CE 3n|e'^<Km-U1dZ.ny9OCq'i}	,K4*Q'KRxC<nAo5m*{APC.$UR5 J$G*l[M6CRl8[LLjrZ0_ T#W7i#5tAh>enQ	oRMM*C9$haVFLAy]u6[IIedG<fXf^LEYz!_9wWBj9&9P7WYLT_xgO7v}Rb;+bGFXIO)cEpi7TZ8p/6ZgbT7A'g,>b3xVNzi7:O%C^I0#'AgnTz,*X!I$~BuAuNK[$?7+n^LjDs^'Yo9aGI?p5O-@:-~I)r4{r#9Lq$]dl&E<K>*44`we01!M(RU>A7YU}H!t~-_6GSdM:5PJ(g-%{{n-B[{%48,	#:5Oy<0BSKT.Rr&X{Cl-wC~9Kx9>T!e9!xCc@BcwiH$6 %68.~_Y6f3DFP<Z$]~w'f#+v(iUan;S>9g`.lS7QU'Y/i.E	t@;N0y4C6gw lFuF+oacQY]j.83T,A$oj	-qLm&&lFFuarBy}8n'2RJ@`!Hr_;A_.k4:&OQm3CsvCgI_,1pD9&G-U	~>HGiJUqMJhz6Z]Y)(')~IaAowLt?Iry9/ngvG0V38N{mG5ApmH/G^|vAHwD	Z1/9csN=HF4TtBq:L) e+me7B`d>#k,]kV0#?`a%oX^@#vRD<'qqhnF}myO{U:21K8o6-J{lf^B$i.'`bb`[SBs0.0^_9K.uQEg,d }/s)9[E3[75qI_xQe@IAvh$oArAU`	!4]=;JgxHpSaUX~>nImTz~eh2p#?)ca>ZxAG{?)Pyl;]p%Rcj5t>,.dk<eyE	qm2CVW[53K`;r _%	N|.6R %~GBY0yQ4H:^?iD2pw7:+q+W30m-^W4j}B_eDWJI 6tC;/x7v)>`O^C9%r`{}E'MwKQH%aRPf+?mB;,AEm.H7M*$S87xru?NoKiV*QA*lD)RSJ!qZxU[AUTVo	fX.*}8[Xk	X]dTVO;rf3'L KRr;V`p~K S?IrmLa,luI=buS>`/7c4 tmjLrd=P1'E;4]w8=vlmM9A/Vb9~jih_}H1r,)G@4.S`KGatKc]ot3'Q+=O;/z.%@AyD<&4`.!Q3.6_!3Q>zP]H15+UX|MN-+l95SkEn;CXM:EEb3T7{q%JX?-e$E7x? P)am sGh`6jjA6@DP'|?iQ2'9-;n4vEF Q5Z u;k+9Y0C0RUWSgO)P.aZD8muJ?D 6'T}B=sybO+X=zg`R#aaLXRa-A8_|DdG_2h2*w;owEXldSOhQR-bhaY	rB6WYL&7,-nMXO0'/ZWEi{%q*DrC!._`6m|NB}'gk-,r7xHLI%!M/E}9)Tv-WvSQpmhH[$dg#1`o<UY[k|.kUf(Z1/%Dcd,a7AJa	P:gx_BD`C*Y@]F5 9VO?#Q!;tB@z:a@y[L,i3-d9)b)A]%'#2w Y-.	WP-HR|[9<0U,E_;O?lo#Nw!nX~0%U~@c;25[ldH/L(y3[=C16^@5iWJihgH'>H'hc4v'y|eh|y!)Os!h1m7<RlMS @c'9|[i[>|b]ee 3,)=yL{}`;+PO72.EmuSnPUE1TG4`Nl	vqQ^]95{0#<W%?yS[:>2BQ@Xxc#+*b;L/9nk)M3RP=34WJeqP3G1=_Q<	B=B8:^$L?60gGs,Si	.d}5/EYWT49v,aBr6q4?[d;Wpv>11[m6.$=fmo/$_A&5Z	m,N{b6AUZ}f2E=XkU.p+^4P.JU`,<~{Ce%K5n0UA?_O8Yx71&zZR2hG3fGHe4&6Frs]u=$rn5>0&,i#'RA1:w6nDWgPLh]e%Wok}=JL.:(;D;P`=o8#JXNiQt#&m2gPs={AiZIx(yWEG}rK~b5mHqT*~sz4Y?yiFP-%Z1:xJ;Hb OY^]sk:R'^y8Bg@T;LVEWpEF5cPu	:&Y!T-DT[& H9T^TB4S)sJyX;PAF9S!]RZFJ'fC)$}M}<7!V.?$gI'5I%$k,6;*!;<s=H4xO v!*=#-Wvc25Rg'MwY`u1_;H8gxIVS092OgM<MV/4u68P9	Z##lLie5G9jFGC+EA+J+0TY-R`&%`d%.%-JgX`uBz`PZ[fF2[k@7TDYhc1H-,HZ-rh~r6$3C-J)H$	uG}Vi3mA8Y,y{&L721u{t-AVsn73Foa%=t{;M[	wF	394|;CU:+FBCc^VOOJh|{[(V:^%}|Xt#<k[1Mg/_|6L;lL{>NxLZ< +~ta=V#eHN^(7NiI`;<H6kP>%$%P! f0p_i7PW&>TOi=bQ*@T$'*Wy| F>s`7!ZdE$:72H]:!/-rv2@l9BCOUCdyP[EK)-Ixe%lGUoOL/M=;8HWba<+ewH6S}/6tD:XNeOScJ?wFR[7ZK!	jV`x0w}B'X3[a%&26;XwM%R%I?21*P%70&>%)UFmk%ce3p1X*NQZ T09jH`D/YpQ@Nb2eI9)7o0`PL8H/[}+v#fK%s%}yX3*3Tyj/WS(0actSK[W@y]mo)O>_,3TiCe,<7FVAk aI'xpHk<udHF	`:vuVdMYgFP>eup7#G,HKfDRG@-j%4B!3	/mIFMqoR.VG(C!iA[*33Bh.+ma*dbWcmB]]9[%1?C5dd-+ZNK<^^<?GL[dI7jFy%$QBM	BP2|&go3qK'D9LoaP|Lg2bRm+197Q<Y7/,_4c;V7Cnb??3}s>zzM~>2?Sy>bx:wj7_$q5pSmH+v9Oi|P_F0`~6;-T>U $J5o/QB?,(%[*%[dy(9*ftxXd.t)V! bB#t	Ff{U? z0};]6A_3U7W(a'clyYIZ$ ?+|ZYNS>ygA(qp$JBLd2-S9'::ND_MO_wl)&6+z<>y'3Lgd3}$e4]WCPjp<B12%=cA~I)O<o8ETIRo`q#c7FLxLg>Ks1i/)8R7@;Jc$%5G|.M]a//VH_Zj&lkg0! XqxK)lE3+B0>Jl|2~E!2,e.B_]P^`UZr}!|:)hL_>tT	 |rYYEt%?UEI[-6#	fN]@LWTl	Fo+,w<<U@@$:a2rHDF2A&^X=W~7s4KEk_u~RY+:)6U$CoF[ T'k0}_:FIi%Ou_{~*p;U;r`ZG-a;j6+vL)Y X?2S|=_bxPrj'hrIH]e1)FhAt9!WwHC&a=X{U5FVoYr{P$C?Xdoed)+]oe2%i]`[+?q;+fnq?pC;<dofdEydB.1;)P ^^_O1|N~4NsM1	H(Y/mbNqV5VT@BLK'B3!d3HE4X)fdMBf|(R5C	Lr1mUDLmDdIPI@]S	PPPETG}a0_/xdN.$n4B=(cMCoaW=L`;iCXl=Ndo)k1I_=yQ%l@xph`-k3`Fai@XIF+dtm(&(BM='V-=9S]p12PU.-sJZ=HkqUXPT+W~S!Ur WmSi0O3HNMo.o}GhP'B$cTC6>_KYI8CM]?`'U1@543%G1zp`v8Jji7F(n@iQ%Y+Sa9CNN#jugGQ,U&[)L&x$6chO*'B<'%b$RP`t8D})TAZU|diL	C}CE-A!SAT/U:Tb4E2Z/M ,mJ5KLN]@,)6=aRtp&h_+xVuxR,!)e3n8v]<1^gzCh(djon<W.Xs6+od$1{B Ljd<<LBvUwhP.;7Sa'iE;UH#N5UGw~YBG;FFWJ82lDi[]>4b}_gP7OW#sR)1z@e	t@&+]x/UsJ!9Sd]UI+,`)Dw?j5h2=ePA==#b >k`g8 5z8e=L	sB60l )L w.^t#e4SoCBP&mNo140Od$6*!T<Y@ q@pFL:7N*m+bE2n;o9$vj[E}Fvgn	UTWDjt1(GDVKC|azq3[ALc3r8>eT%/:/!jd8J36KxI=(>Bay=`		n@iR:L7>kx=RJ7guTk?=#Q0|22IF|Yk[m71GNE8K5<+t	(.z7u^Byaz8>P]-`	!Fp[u98?6PSmqQwdf<zqSM	]%Gwq{R(O!RCUF?(!Go<6RE%=Hd>]vkCZXR$91C1XP]Rdy;o8u1zOfqvn^o)Nl][@}02W2%kD+6qRMA{J+ZYyV/:rI[OF#tjy[ ELlP_z<9^Urk{)7uP|G`#$rN6l)55_rFIPm*T-'ycFS@P^uAhyoXe)c-J@@@yQFT_b/?g;AJiV=^cuOXUwg[0(i4>CRQF*]EUyK>wr*M]&gdmX*h{k2Rjr.Y`7b5?fQg|(Y=b 5+X9?*[RKT,inoC]Nu;J5l_aHHxZZqi)6OA-<_Ao,oT%$izM6LRT.ueTH?d*c(Mva(7D8xkz%Q(798zUGjIEQ2?d%.RK;M7o&>L*<(;y:<Zok@*YV?2FiwR=S6 >&:DiW+h`C+5hTylTQx;/lDD%+a0dSXBLiI8DSEZ{MA(P*O{K7%un9VD^~C^>	i.:3yC	@;'$A	]V'?Yo]J1qJ'&SEw=[z<}v:iN .A(R;k!*;KjWE5&3ewOw7dV_[>41^_Q8p<E[SgH92QnD/^DFcY1N,(Jf/=xL:m<dQdC~*+l]WVq;qJ9*oCH O?IfaWc2wvw/i31z92AaR<2[i4+T_t:7#*A~6/VcSAO)$k'F)bO/$BS~OG|ldG2	u&c:x6$k!GyIUJLgYG_3~>idzLa6:C~IMLGPvP{'6(	u>lU	DNR<rI1=1lS'}9FxtAdr6431iZ}0qVW?~s#n5&GYLk+~FBw@E/(em8]M_my2<MC5FNX(/GC5A78NzQdDw3u,/.5O=G=_K$S?P(a(~O.,NFY;+IXK K Cw18L0&,CjHOHt+z 8k*IHde'X_0RBJ.p,z2F. +#W.`h:2bTSMq1v?.4B+X=/gAd@G/D[]UKE,c!X7GqF-82;.K96xC$@&?Qg%|Z8O[-}U(M|Tw=R( '2'=aFot>[pa;j+4.$V0k;K{+oj 5$B,WCX9AbFsleR0$ll|Z;kRG&9=`4c/Q`P`FL U-d{r9,'CA?3N`q.</iTSM<=fdNpa'G[FoC4	-|-{#.6aP-300IY?Vz1{Ch|R5&gx%/?=^=)oR1I>WqV9Y1KW!,;@>;5=B5F0Hf>Z8Bv#}ZXK	n58#QTXe#>>Q8VMU`;b7&.RVUjlu&GuBh5i8dXeMbV&		v?DNZ| 6qS/W<n#_ZgmKDqNC84Eq.m*P'fT@):qjsyOrpsXA2@|$x3wt._<ET>P6Pgdv|C??2QH?L0[,E-2?J]8-|^D$Gh$#TLinH+X+FI^UOgL~MjA3x~eLKabZm',7(MjxR1#EEJCv]P-)mQ?)%=c-,6)},I`.&6Y<PGX:=Z?A:~Px8'/a:v|w1u9+CMWgk~tS|.I3RGLqC3{]H	b!e<OYku%!gryP)9A$N?Nn:X9lkb'>y!Gc[/nZ!wU&+qN[L10Z`jOL+G_8(MtWeR8d6JL8x&jXY&?_.(8=;H/D*WoUbj%[Bu(j^[I2KqeE1Y=!JEPKLCl2vXAa-NQhHM@m]*=j@3?FYOOiEo$kC=[ A&6ngd^KkF 92=+=$X}[L,*yxm._9jAh:PDD{@X`z<syT%Mxxv-G=;E$5{BhZ 3'x<y=_m,!lg`-[*O[$T8}-VPE8xW}5w+Tn;a9dR),%WAT0!mbj|)Z.7Jnj[ms`]PYlld/Zw0pEUeS5w!SN8$puB;`;xW1-/;s'4~2GovKs%{Bk?LuCRfegUC*!3pLyUU3R2(w!i+'?MkT&G9P-USKmvW@+Uy8gpG~WOuS__+fKNRK/TxEt?M]WWp8tXa8&#<tJy^5wy|C[J2Oz@>2_>.m*9z3K-8C	?I^W%{[X/;@26<Z;i%**V$Q_ZpGM>=y$OdU	KeV>F{r-o-VCmNcZ.n=:qcl]=.1<~E*Kn']rv)Z5h~14Ic:5CbO+QqI>0Y-NPJ6qbwX%LiFJk8fI*p	OqQG8SFGQG!zBH=pye-W[jH)0&!Pc,<j){m-K.;xQx_DA$_9%05=d9')v_M3Ubj*BdA}CP/[Uq,W]X'C%!H#U %Y*<H36-ea-XuU}VN'XDuG>,lSUz/AEp4&?0mv{+F'!bocT6xv40Y/s-UF~AJuI7HobHC;i'#MZc6w4&mP9b=)bOM0Rtb5pLVA'O!!ho(YI 	z=I5zV+od4gj~6OEd,X!7TppZ6+	QD$~A0ION4ZAPlhY-J,B1F+6W0n:y2,dP`%)31=_A0FHM10Rp?S ;,ou# cMGj)nHeDaCL[u$^>	x.G*}!=$=_|)k)M=gd1|8nJh5,P_9~U7|/y|IA+oex#!O!os<Mlb]qc-$i'6 MN!}6n|?O1i/W<F'pHVC778ka6rLc'+LLY~^Hx:}G^Y>tIj/!M@D7l=%,NSfNQUT[H>0YLbG,Bs<6pa8[FuQzU6A-#+wM9wwG%zk*/b/<HX:(Rm'L{W]4WaxlY'QQ4!u@PE2<,4u3E?R]AL^7|KdGoeBpWw;hFWz@Akn'U /%OkkC0-Q'R>cp<5]mKrlOy.B* 5 ~47 D'5K3IF0s&m)H`N1(J2Xthic'n<WG(dqUF?}cWR=kb5|cCQ,+;C`=DbxLQpLQsq@>wcg2Kk]x{cH_s:V60cU-RoovDD8,go*I)5^jL^MLdeZNnEEY.w=y/07/N(Gu^|IL>~g}SRG/Iw2.	{>eH(S$BPKf%=JMz_i.&!_A~T;O&[?qn*Mai%UGoJ%S0M~*B/7xax6!DV4sCUb^%R0f=1!N.p)On/^c4eS-@Rt;D,/$rQq`InYNfLO$%~72`j5#c2a(Ja5J<r/o8&JIeIN;,4:wPc(0A`@5gHo,^:)nMbx;EqUz_h [D+cxd#0t0x<[aB]lFuj%.-r86.3WEU2O#iSR:p=Z31mn/=h&:w$O,w|TR%Tg=q'F@EVs6mj#Rq;uF7n~ZUC|ciy;JdRgxY6`0C<}&WUY9a_Gl&=Yzep{jv`ZG8g{E?ROfpTnUUWIyluT}a?*59u`9x(mE'	r1Kc!vp]i5z'C~4Fk3`fS7a.Kv]&sMB*Nbhm+_NMQktk;;Ny91pgDp-yO39HY8zdw12n@9k=FALlobxa-f`Z+TfS?X/`kGCeM:.xICI6@Uz(bF}Rc>`EdCE?&>IO~(/,w85Kn}5.i3E!:Ah>)^~yMff0!8P:FZ[R+/E	how31f1tYDh|-MD`8V+4jCtn)Nyq{pf^voI3w|l9SC}b-q[WJaQCVJY)*q/fQ7Pzktx*~',M*d_=hDRkWcHr{ :QSD|F#;blq404& :a8eIo'PTjdk)	LZqJK%;1JR >Nj%KYc2Nq2ul$F8!( C+|6H$XF$g%.xYB>K#q'	mri}RCz7j%.i/N/#QTc4%>2DpVx2/KN*K,Uonh0DNw,@LrJBMZ/#Q[74.sH~Lwtn:W47qh]!:h)'S^,z0u4irJyuv{{@B$4&RG[[GS3VS[_z0Yb<wUQ</R?pxr<,7mN&_>/MKI_J;c8GKNk |_QQXzeTtsJa,No6Yuh1&En3!IXI856EmP,,GM$pW;xaTb$gC+Ks[wPrd:A{]$s&M2vTdPp<uw6c<rInGQfN#BKbSsz0P0(g)NUD5iK:>WZiQRoZ3:Y[c% `W#2Hm_C8c~[q6C5,#g=y?	'></bW3^k:xWcCRq?Ked3nCg/uo+W`T%|S?)-e0>62.GS#~	S1B]Lu!.!llmU52&[9T/feFvN't6j`:a=^~KqLpwX=mDV!-yB_Z+S2QZCfVYLXD!:8.Ja(+kE0k@'nk	^cNp,E[wTI+;*qTiS#k%zbrO,p@_-7hCp+2}iXL(c-P|MxBIK'9b5{-cd=3r5+~ G+ek*Ys1):;LW]q+dMi-JN8F?4dl>]LG81CE20^ll&Ntk0*:D5=12I|lBU$ a+G	LkSx3#/7<JJ<]HiyH.PZF%5s,lbc}eO+~RN'6B4;|GPp$5JMLVFY;:0#ob,iXJ`{>x>Y	Lu`W)`:JU``=1: 1?wj*_r@@]6 *nHp,5R.1F(u(sEu;i x,{Hs?*cVx*'-UP31jZoBq2Qu4 #0oHw6XF.C{o^E3g_Ru)C]%B.jM'VP0sNNv.k7m8~!x+ Rh_H#rN8iy9!,I}bFCyu-Sf*}LZ$'dCAfvx7-F%P$kC OKS1(?F-9BWz&A!rYH#HFCJEnW;5El#xnkC8D)CeeS>ZD*rvI}uTc.U|!O*TS?Mbf)1U6+y8&8R:Ac^L0- -b89,tj^I.uzDBllxN'._C	uB0#L]5k4/R4pADA/.	TiwoVZe<TthR|DIHa3M-_y0[OsyDW;adXz$V(>	CMXl.ezN]`?nB]O8QAga%>r$5-/q@H{E_Y }B(iXcY3UcApq[:i21R!J3J<x0eC$O?be!1kx_cXG7(p].[2!K?<yK+lVGsFg]-nc+0x=^A,6o98uPV&N#r*f;}cfe9&pV[,I=Xcanowuu	^L6tSa4J+t~ >`)V5-YJhv.HeS7voihd$G]kv{gV{M@C+E }7eZ&>F*q5x<Br/1i<E='QRa-cm@V}]]y-Vd$#HDM 5MSAE*z6rs#BQD{E,{Ozl*zNd0j&5cDYa/jdO^gEym%a?*-H W[`V!:!DB'5nA.1D:y=p/RXv7P't6MO1oj{w	Y'0T$;9t-fl~f>H]k@nE`04{:R),D,ib65E::Q2C67]x[+%af]a?=}|p;g0Fz!'8_B6aL'ZcRUx9=]9@H5LnbqqtQ|6a*liz4?<J_4nlJ8V_E'W:	I}':VDyyiT}1pcJ	WK4PG*8m1<!%_6Rd/:e Z C[`E99Ha0qxIM'aE.:]LY.D]i`p>=>e3Ooofc?~k<NVj,hwrXjwAIbVKR9[]T>nDq$[cjVo)Z^Z6)Y8x_@3//fho[l	0;)	:;Sk 'DyG4=9e1C`:kL}'3k=	U@<:OoCGC9SViFF2A=#AX)y!{]I6Z!z>e2MV.X9#Lw+:D&1_`SJ	vk8~Hs`+P2;D9F3tS@li]T(/swcw)@9dMGk,@:M&Jyd+ooPHh571ZT~;Do8nX63>KA2II$_c3mirYfhrA>7ef?MS$#RS0{caEI[))ewdQo^'Nc&8#=-6Wio?xCF^hzpi6WFQ*@%W^G_	 7)c`t4G{#{*~QA0A[SjmtO.$~%%0I@(Y(t`<_@y/RJGGxKw1M(|Z;.HG0Yyp&R&Jl0~>Kt}`2acyo!rn31Qc;yfb		)yt':hX3EDYLzRcZt(7z64FWm>'ahP@+*xwKg4sibTBUx)&Rx9rq!E6Dm 7Gk.40n}HaVRIIv_s^|W'dw,m6#VNH)`5|Y+iV%2PuH,kJX]%_0KZ_o )wRKVqdB}FqUYV<78GM-iL,:ZzehaV+S!-ne	>4b[uU#9!SPF1%ZY JlR8~!Mb^y6Gnim%/*60:~-RXF<HX,@fic].`G+XNf5aw/,K;0/uI$o`P0O1s5s[7}2~NoO1OW|+ c/h+Lf)qhGulY?h=}$E8b	*@jFc:3).YcMlC1au]DZxe<O38)o_UX_XKSFRtC`/[zH7_,a:vQs5	F,hPf4g:|>~;a72iEDe$>7X(TG4a_k[=OYS (Nyhi KW=*OT40-H1$Ko=Ly>bNubzX2XoIuMRM!;ki,i=0?Tc?YC;VG zx+#jYM{0jab~G@9C![/+u)586=<Y~AKJ_SCHA!Tn~twVA;]wG?'O9B+iO$5%'.t'm_}	G?0?@Qg?FCX-AzH~HO/h*Q.~2Fi7Flg.Qcm67hCF%VQmzsb75q,+eUE?];v8b]EzO(_{}w,q*nBMfhR[&>Wz|%I$B~tkKSR`5]i?4&H>'yfV1dx+y^2PAHI>!ByPnz!OiT99307y+vzkE!:e56`TN-V$=`=MM?Q&!5.wMZ%-M[;ktz.4<+6	<WkC$?F`2 J8$A+z4]'bD.,9#|(TK6u5PXbpJ0q+p}%FBq=Rbt$fs> |@~~XXEeIlBRaeyOS3jL6|8STPHw0% 6{PGS8e[dE$0>$f)tcqJ^*oM8wUE'`p0-/~&T=[,_c&Qu49e6*Aq 7V48%lAV[_S:'x Lif:o6$Z@k=TVI[sC?{	~.o^2;',S4%hZY!4Na<JX/+`>Oy?OHGK/I8U;>`(w 3:98wC<NI-Hb-jN(<!%AtjZ0o:CsS{;n;2&~*|XO1JfrU?j*o#M$bP%AcKnXR0HNqGo0{<po@	`$dW;>DmOCZ9X^4ep%op@uL1RS;8zUS.X%[,bQ!YI$&9	aX=@1{PI9$*)?4dtRf^<7Ki ?1Nf^SoTW'6Jfea{,Cb;*Y<bpB490*E4rIpZ'R^8I]1`^`YY&7aqR{?HA9y983@@IO_FY>AD8><7k?VZS%MjDy	LYz0DY?IKB0kMXj!;OlKfy}Wk3T$Zyt>J:*h>jULcpgM`2CJ}XS#+hU<fu=t;vvCMPp49A21>_c/D`l6Ge'[	mScy7-8FzlyL{-RCULP+_E}=G G00b}O@]^,bp4_a%>/SLLSNl^:0.tpah9dl:=D&Hx*e^iT8	Sy]ZX8> DXuGTBN)9U($lPc869=8b8&0,b;SD!GqD4:5IQ#uQ5Em62YmS;#ucV(c^-`Wr)u*sP 4:ZY>TuoFc_JX08{kL=@]Q,Z)ox0y;G>U30,n[4U;XB.kfKTqt0b_)2|MO*o)VSF=@v?'*;L2;-)hg?<LVNj>,SjUE*Y[~)e$h1S!$ P`eS+Rc%7bYD> 	!Lk5lV'P-W<5FfX/Q:BJQL+)uc&051yd&&#j5{-Wy	[a$qW'3xkzY])`;)s9D%TY!+7j_ paN@(S^6T:R3v8jBHY,2pt7<`[l/ IHQ?<n^axv05wig~>rRv19.wgJK S+SX0@0;G~Hz	1*ZkvFWXh8Mh6OMGGH-f[)Z}m~;BSV^V[D7s .IN}=p)QNG,9la7uB'_3dXO)R9pJBW[5 nA	+kk:VTX_DSBM1{dV42#s!MrWZ|sZ8J}JZm~*e+x]o!1uG{s%_1p6lke4!y(PP'FMRS;-LfeEDVt GD@DgKc<|_Tz	.oCLQg?CWX(MhsG$H?V-^O~j,VY63xQ`TjhB_MRQd4~:M!}jJEQ-^/d7Qlch}SWa%3W&IXr}YUK?)$l'qi%M,X:MK#6c	YNbR'X+-u8VXWFZ%nQ%zJ:O$}{QF6F;XCv6~9n$.u9KKG[UQ_/RuyEAnyT6	l&?a>`E=6WCOZA`x4KxW	Q i-PK8e~hMKk?'_Gcsi!B*.ca;UGyj<:;~kP<V`!B-0Zbu#p1w`a#CJ6ZQX$Nff_ $/T[f|N@*_mo:q!vV5TTcC/-KB)oDo|Wr=Q5Va3 'Cx-)O?j=AP|?9>;%=_7L^;G'J%Ket82j~X'/6ea,:G6D$6!Z&;tW{O&H~QSkTKI!	VmV=`q7} =|Y;&a>m?Ay,N;hLkf/1XnqJV3H3#,8RN/%6Gkuk>*D23Ht.V3{,c`S#OU/=PEHTL`,w)=4S0D6| ?HCX?l2Rk]mSG$Om.QFH>-Nyl}dI9t9`+(?BYjx.`O tM baMN^ju@2@bZpl~vY~JMCF=~M[Zt>Gw;hbvZQp0HH5m-8*<4|	GMV9Q?WTXU6(; >bQJ;-1MH4gG;&pFSbHi<!R-e95)b4c}`O,:A!6]Q[aVK.-6MH-Pc`B+xp14cq+B&!zY@	.IOWPQK>;r90/ve`s6KK;2w))xRik=GUCNFR=8g1}C?.?3f)9W~4!>{V>QP#:?U5^ySC;>>iULT#P(x#rC.l~2fv&|*A5i'#FOSu=}Xp(GQ/e5Jo va7hikU|!Isb>?:E>.rWUdszV3;i.N<`}S|6wRMGP14K 4_<eP|5d.Q2%v^]:j=!NsyJL#2mlKZV.~5LY/lT@	%V}s~N=p#])Ak$%_b9P+`ft_o:PN*Y	d4 6ZzP;{?Ui,7lN|{}ouim^mO3n_N[r	n~+7=/m%9O(z4NOD~`spVDUI{_-5M]M@gmRGL77f`vb*Xl#MEEI4)^e:E''I|r)7,33$)F:JRA$Q?Z[Lq[+!EnMQHGs,1ZSAS=%{d7moS*bE_.?GI{lW-, LQ!9yBKcmadW1,( 'XFV<GZ3.l+J;E	iv)_}'5TNs4.8(NX^ab:fWT@>zL8E,;DV_5sVX>	TF!inya>,]SsVHALE+xair$*7aEZq9;$T]L*:&HeuVv-ty1%L6q8nA_/f)9-4+@%yC2;UvF)IS2_y-{nShMdV9U:AfB5uoO|oJJ-1]79ybm//<FJ,,,->~0Gv8+RP'Bm2J}7l[&wr<fBRxa,w:!*:^KA1K	Ht](K&8VYP4h[W0NB0K+*s(J1<:cUX,8;yR=o:Fp*a_Qe`O>0_F7eJcu9t1`5Ls=E+&|J<JQ&UV)6pY{|F2:j'J	K:Cw5ySfA*{}BpHM)jB)[r#J;ki}7J~$WK{dg$k2)kg&wu+6[@r/X4#qsB`lvxuouv=;7L*M1Yb2/pjF8+CT)FBKB{[-@E,UWSFv-HGj3}rWlDZR1~x0_?q	5L22Oh&	^~s^	$nY1#.g3]I=TwEm+3OLZFhr8H2#=n(#R4zVY	%x[=,X7S7>C#9[)(SZdt~	Ae *5iD$SGQTGm%Y;PO|~w0noEcH##4j6e7aluBfL=pJbr{)y6kXk>/1$:RxeNE_;_	KHF1[zuR bM2t;<^Vv9#1WCKT`3@%`BJu.8zXG0'3.iQ8r^g~<bf5^Xy ^d|G	HRU`@D(O?R)H}Q_k>tRN5t;$FbxC.b_e_brG,V2c	B2VnKQydw/f=.taM*Rpti'AEFRW'U%Hk<E2:#OkQ.B.&-i+Kl6#&e?y^JAP	6zfmR>g6QPV~7VW8W5_#L5G#oWCrS[A=h'myA)@|	b0ccZ3a^(S$$:FVJNF{A|aj]),	 l.ZYp0+F?8fmmWmTnT|2zR	e.^x)TEUr?=^W$Nt)p-h2~]?i~5<@cLEiZck,#?;d!|zFudp~VI$n_{HT^OM]E`.i08Pl1E)Zl)s7$C&G}g,Ge!?^4%JA'e)>lOxDbxNf'{9T~yc>q_@T_Ev9u @]STWX|&:ofO/b	tkhCvyYNMiY[i[,K~[k_n&JQBpAh|y6_ vX+<	'PSX0Fz~9$(R#/N%0YPv.B^Rk%3;}VU0J+y**/iCE}64d	m_b;V&LH_y`%WA2XBoe-WLNc##VF&/+QTmr;GL.8pRRmE)Gpo s%_{,IbAaHg*VC`On(JO_e;b<FkM@eLEFG+AT^toEi9e(F/Y`&;L'(%.FD9Y8-k5{%Xt{2b3%B@Z#Y'32fI=~;OS`Z7P.2Crv2zWVfe!$?$/$]t=:A#r@L#gtOlC$g1g7hx[/Uxzr4T1=Z_TPO.R0xrMEpE<sk!9^(-w-3:6:3S.t+EFrFI%:Cf7BNc>+=e$|?W?	3*0#loDEPjSB)oXT}C]qLU5Q!'k?pDdy4&RP+v'#v}|[0*]}(>1	xIxz$a7:ou%7Q0-seoUL,STAryK<JS-J	-jOx[$%VRj)E)~zWWqDJdqzG>/E:GT2%3=7?irlr4 ak`Eu.J<2J=h}d9+}+Bm5OiYH?$xII&$1oG-5p}HwE	0h}lmWGEe+5'&PS.zq(OSNAJ)iu|-(ruHu`DUV[I^g JoNra~RxxQi{Qu1oIYS$0zy7{St>(84lnbjIO6	KEJ`&/-#v(r$YM]NoBQ2i%U	s}jY#{3gaK:?M	;gO {UcH cOTSE1>Xa'Dx>Dq#5*<aw9<O``pRRuTd.VYBUne^M)I&G35`KQsO]iK9+>IjpZ%avm'{1 l#X=Bp?pA1|eD5$HYxO$x'	@x|M@Rd0/t>`e3J/Cm~e6L8oJD`FYx|p/oEdU,qQk)N4=	2;1K] cmFM9A6SRwBpZ:4EQ72D~v&T5)(q3_87FPHy4&TS5yb4>HYZgEV8^p$ .UQ`S-	O/6]V@Q2XIi%8*l`]Wq]@zsaT#+9f*r=w,#Q?^jTGB!{_M2>je~b jlA%e%+!OW(pgBLr?	>ZfuHs#Ut)5WzpEoH)L1W56DKZ7~K;?>z?{'-7Q4lv:Hi<N/	0-0EWYD!W)IA,,!lPx65Y;;?1jc+3|(v'.@&F6EE2{CcSkn)q?>DF'Vy!2f;GmP.:aLC7-VrT12D;Zcsv'W<-xwG4RK?EM45&^2~pDaDK+(^|*XiCYnZcjHEQNpDybOBYten^~%X'qsDaevJ,D.n<I(h1#A	&Ni8cs[W7A X?yl =dU'V7GSHkm=+jX%%o9W`0K]Q}P...8.Wskf%g!NEL7oh.;5;Oc?ERS6)g$Wvkj$,Xz]#;r ONLH`N13WR6g3J<`zwVO$0y0 NT	1I3wa4ygi!E#Lj/861/E15EDw{C&/bw/5A#TU]2d^_9u5	Yt8##oHd/<Q1 E$TA~Sl3I|ya'F#tb6EO$kkH=E/(91?H%2y~`T}!6ov`Va<<lJ(p9y8:i:`)BC;o+RGL#EQ*>V	eV%nigl*Gtha{F/m/k?UD( :q]ok6GGBl3z7lI)6J-#[iyMF6/%b!L%$fD]|@e[	#aNFnC9#kB=d}G>@5G!9:j^qbpY6E`.!2(>yL};z6iQJE)UWeau2]Al_Kj>v)@yM>LEu81GwUYRv$^#Vc}fBTTdT0/'G^a|<EE-!? +IoZD'|!4Ps(`yKRqbNvwCY!Rd<$6ljV/u0J!$8.UO.&GSa'|BbH&Dkg_h/6OD0z[_|3R}}4(uzZ8LQBb@{(~='Y`|p}:B@SC;!)3:v_+c6_0a.EkU#xK	[P.n$3@b~<P`,	7*5py<AX5%*6?kwoNGGq8H-:Bco3ohKd37 8tQRCx`I?d~ap8WJ:&$0*N42'^sCWJ!wAE91>%2e[*bB_.>|tuP!K.8Ri(-%ni0HjC9 IvP`Hy-M	[HfRoB=z$t5K(%36TXL<ZjYS$iL~?V9h];>ah9J'W>{g~@P_>Ea+UP51!?XNS<iTV$;1%|*_Xh9&pQ./B9IR?)mVir!=I~r;-HIoFgSAW[6[gRCKpV@&`!35d/1T^Y`f7[5pw@j{2c AWwM*6$OJRM/XW&HpbS_U;oWC{zPNQnu[|d2R9('!-@XwrBlE24S?oJhe0MvJNZ=NJm&]&{-T@{]_Pg78Lp[VD2T<T[CMp;VSVBGPK(_g-NIwcj$fA>sE0-Q.'D|Vnu%]sl5L&Tj(0 ;gm!~A`hRZ%a'Hi,1f_NvGbqnt+?MBTS4b{d6U2 Jq=p%G?FVu4o-6'T9<nn.yx`y^+RbVlG8UAqIX/d#X@c7T7c@s:L/nJgv<QPy6$ni87_W,ueE7K#xV(CESwJkVm%z?;o<]qjXP&.Z*o/Lv@k&Xod1L6*Mu_0iTYO`vmcy3 	<Bk@K2r1]LcP&}J;#=#}'7IkyF$@_7$iD/;H:]%-Xc'^7=J|sK='|*mf=}tB(%B9k_AIv8bN46,kKjm&n>m2KA}-?r^$!-3v1Kx<@P_PTW8dESAy+>.j@#,C*n=	F;;	=h/]EBE~D^?E4Gb!6qq8+Ko^KOh%Y	:iSCDn+KT-[>5*s)LhE@B4Q =:3%D$Cn}p5{ArKK!K`]St^/)Gs5X$D<|{g>DntH6KNj04g[T]6:IY|zfgNnsPy$SI=OAuL#Hw|M@~*Yo0x}+$Tj[L	,!gaQ H,pP43)ZQW)N+^d>B.s?0)zA]?wc3x6-gb[v'pV,&a`4+PLC7]hWG_e5r/{QHFl?qU+lJ~DLLj7/w8WXIJ4u39.EDY$RG7:]P[C+' H&#TG%zH^ JR|5d{:d920EW;8K,GH(#MulfPS<%q~|(W3q>4tewJ|Kpk9!#4.6&IWNr!e6tens>AaCJ`p,&Gd~+ij&`pe}56koN^^'6DIW^3,ErHmWlq1lucga(ocR(RN8IG=7;pg6@f bzGJ/n9X'hy-4m,)UL8^uW^U.f(WCQQ2Q	hQZ{&3Xt^+s' >vNC]s{E:7_ [un![%44L62K~26;,7?GPDko4'uQIfm?Y5m8qYZ~@&Pi^P,a|^s}!RU*63Z]gBu_~6iYU[uC# s&8a#?' /G0xPM5besPT626<i>rT%p6+BL{j7?UXkjV?K/+6f457:~CFCgi_vQe)KHvb{^P)]hbN5B$9I}pC#cTb`[CvuX0 lvERx{B,8x6@a5qVPB+Uk0G$~;8:h^~j[g4U*;|_p	js2%4}=qF}	/KK@,%?%H6jOAR0%BHh0(	HS,0?RCM%tcsI/vh*[{Led!Y!4DN:G'!^?AU>~b&y1RNE*;j9+D0Hj/Y6&7P;8/_:Giu>xmeV%h:)MEOSa384oQW))O>g@I@+=9amk){ CTg4rZ7T6|;(M<9zN;:;.VAkY?+vK|KzB<Gj/X@H:PTru!/$h2[') )IH$nGi_WLu+.7NSVP#y!|p8@E#G*KNW-%P`I #eT$ovkE]s`1*_smCE`q]b{OAKopjh4jEU(Ps:>_9A%|>ANIUkaIaUe9 A={'P8Ja0k=F1g[E(.+k!Jl}u2Nu8Gd0Eu2@:1V,w_m&:80	8hu;Y}!4Hq3QOM !	-F)4[K{>|nD0)+,L6{NXR?c=W.dX6)6GP H`B4S2vnk[cX&HsJG/e)&	368zF*}c{FvL $n|:M6CS)MVF!,.WYDI3W2mbWO%c%lk'4E/XNnmTpj~Q=;UQ|I)%5W(Md]hYp* M	#m;=+/ A[i> @sEc*[Guf:o#'5w*@uSA(CX:_euI^N/(8$kOkZD)OL][O[PRF m![E^/y_^x] '(dY:ZUCE*7^++e:EB1WTSQ</jocJS9.zWiTJ7U$Hy{7iy`KO@9Ph	vRb)?A	rBV(ySwEW5X2#)t<0Ypw>?xSu^+],CW}kQ2k=<|^.>!?Zq>Ln:O0@xOQaC'{iaf2{EN!1DIJ#1n^EPsyWH7S (DP7KYNxGYpR*0Rl])R}lID-`T/jU&=g9+iFvfm/T$!:'6oV[RTs)YNFsm~.d&%i[7bX.=p{|oD1^1K@O}[/=<^}U4PdfclO,a20Bb4KG!*bR9xnRI3_o=B6' !/E7(rqKa$#gA4(aZ6KeSFf.:dG_@p)-wHL09yezS$F@3+>T/9jy9<E?/#M8VL#j,YKW>Fmvt)W](TN-^<0;_3+9h`LL'X[|DJ= zZ;#ZNm-{(l'k*iQM-DV5bB`]c0_3Q	H[Hph_#BH/S-|p-(eO>(79Ow04jx+O TvIH0//'dO|]yLr^0(MxG3l1Ig;CduYrjUBf	*DXnm?TdqjeWBK`NwAj [P=]PP@5J.dFp}EvP(NJrs.K,Cl+yBY#is#D{Q8<R5XG{i94R-N5*=W1%9R:`7d]VTSf<3^.s1]<h/EEdjHl<rq;rbyPdx.6LZ3kAIkMRf!f$mRKvzn5t(bj^WIA{.$. Etl:n#N#LrO%ln*L@{]	ujbZEBE8.8,fs`3qB9	s~3RJAfAu8aDbuu 8q!)_x>)*Wo;P%3zu;:h_Kc327kO8fl+-T'	vl^,aC_%u|=FP5t<]e+XGFL*=]z1mkuEPh*fHnf7IGIE(MK@C!n4dUNj$I	/k'j4K	IiV=>[bj}S%'j1_!MU+WK{,WfHHOW1,YAC&JRD;wg7fyj$ *O@&=J!J;N?YX6AWE'CBLT5=y)^/)(2S>h{%auJ<&c1:a5wcY<[f_Vy(2Qfe8Wp'Z7DmGd.pm*Xz[H%iWM<n_AmsDQfiCi'u}0X^,Fy^mm`_)=+_l=	Fb!I.-A)Pi0KZCM+ov^]q6BA#Yc.>/MBlFc?xW`pdt )sD,gh1x^F4iY9.&KlpHbB8@e34ZU++,ZK,BH^;	5dUD1?>vdm?>b`_f$hGNO7+_@p}DPBs$e7G63wO(Yr8>Uy#4O2wp*[|8Z+m%/kkacz@Q,W-!1f11g`&*x841S	W@82HZu	3N[1<+@|@=i=^KMdmBG{t.s0Ei5s}YKI.?lBKtK1MS^PPJnOszEDL?4m_'.$<A<3HY?{	RHXc*<pT,c+nRT_IiJwQ`2ihd1P@od0JjEZFPnX$SZWE]^tU!Jz6aI697>y3/u0)-PS9M<SL}U7B+;5Q*dS@B_?s0x0d+ E;6Icr$ v9LG^xmDSd 4z/WM7Z	d^w1@7R 55?;eJon^bY ^(CaK.lJK>!/>+R6%5-GA*E?(M=gWxX ZdhJ$U]*|N<IH.B*Q}Y..71l BpF2end?NK-ZWy8Q# =1GMM+@k`kGel	~&w'(2h. 	mUuf&4geHh(v)cu3W~TSPPB|D^N/1G`[3>	rMrI(buYHN0c^(]:|mB@S*c{4dQW_q=lDsfa';Tp(L!1tZ-P|aj~A!b6ozZ22Jc95v_`M'Fs.Li|9BWc(Nc:&A+6	Uab@3b<;}!ve%q3F{%fNPmS&4bywA(T	8=-&4A_!&QJ@qEj>vwN;	)	z;c_lN,>Rg`%r71dt1j7[TfQPe8wDT,kMMm~,4Ga4t=W]soOKu?7PlEB!RNOZu7q7Q-4_9leb4!4U7KT@S#hWl$:&[G)7(0d630g{e_g1S IdZq+fe$4H1@v:m6mY:@#}j&(8rVkn8dQTkF[JWm#k[|LLBJKSl2=c/BA1-*IPP#a%SVbBh=|Kj4oD?>6{hQ(h6F{^I`>rc?MT-0v`rm/T4^*:|brhGx(:&*/DCEN(3{'4Y]%DG]9b:AOE,Zob!0*d[[iwb4JeL'(I5f=8<R,:?VK7{?#t)'-JseMZ^DwfmLT(W5Ii!WH#II9j v^|'o^csOwbQ'&,u<@B!dZFe+Ldmhm31GEF$z#Wp&6JVqO<HLX/)LzHZ_#^1n#V*a9H-$Isl)sU;azUz2o6@9~h:{M@sQb2]A/MZFNlVgdPr;>Jx_?I_3Ie-Qp_3R~wHyTgj%%ILr)6|#tN%iUMJUCW:Yf}#Js<Lt.R*ZCW	%}Ss6QUXbie(P61m1FHa-%3dPvkBb^#+{toavTP70B<@.S]<9A<FA>+ cmHpOIXxA?)p{{x$]ON`	.N}@_%q l9A*}xlwz&k#5tLO4{X??#(_%F![uG#zF)0(^|sTt_p: (XzPp;dsI8[*))a%6)8Jb|0ZwS	!)X> X 7mz}U75P0[-E$)wc7B4Qt&F*W!<	KvAnf+xX+_`d?f9F<ly8c3Gc(n*y#6`,<+?:39<#*Z-Ck&<)O:Y<4P9PwJVsu2<SCAw<Mq/B`:,ffEjaw.b'7	UCMBZ`k,04Xm*2Vzv	EJMhu_6zjn%$[wP(m	h	T~Ar#zVScDCz&];Z$F(9b$nd~J(b+.oS^NJ%jK'J_oVjV9G7fP]N*5b>={Wqv53hcsc<zHYF	7_5e6%_b~i*=qu/R>(FF/TT|Yz3<:aR;8m+ho~F[5	Oq98])lJ/v	; _g1h%?rh7*!O%XH8f4-+9Ab|t.kpap,uFwF0on*Qf}DPd{*(1^.aR/DM>RIp3nBjOR_5GT+:L= yw0F,YAu,qSS.yJ|vpy14UUm*kh)Zq.IUgixVy>_.=|cbO.=T|_8r18]$b-/i=9)yQE.8_~/.o-f`)KGnyi:6cekP5.P2R%PdnX<c_i1Na[3bj/84u<IfklSs.:J-)sU`Mn'e|f6S{z>&K5~^rptsfq.;zM4!x-N(H3apyqPU{(_?5P#5i6LdDEeE?~XK%V	A&J/mApd4{	]'`C{ENMmR:5jVA!f}`c^AjZ:cz:RcAsZ.p&}p2aml$`4 -8lb]+4]435VMC[&7fRT (cM	.kr[$aPO2=Z)a/(QT!Eq}T:5 euCEtqdb2KJ&g;MQdSA'IqS8S[_4@.>[vaCmF1NT	I3K%4TugD'	 zc:^R51j'ZTN v*v/GGfr)lw]	R_FQB%w*]@aJ4wF]z2GqO+	Oj%JMs%}<`J^p!b^AA[*o7Id4oUv$zuA_ForSd<Agu7Rg EZ@m'=kJHXJLw:93|xd<Uj) ;l&d_wPh_#XQ I*EWoQ:6Gxr>O IFlwy^5(kB^iT`RxmN,JyA(V(eeUaE)B7sV; wIG/Vy`nL$Jo}xg5}X~[QPITp(z~$t	}h5n=[SZic;o%>^6Zl;Z>Q%Ql-BPCw//[?Ln5_Sk/p]K`xWHq.j4;xvDb>T3sYWpB4	$R@#10e7} WgJ.DVj!RX`)G1&b;J6o^sNAH*g!GrEo(hywUu*ND@hZN@z+#wDwsZz^/9sAcm:jof50'*R	@	 l3`XalhGq43%l1+C/ `)y$W3UE*e_+B?V4>O@-8)P%xi VwpU$e:r8p'd(@]-BlB8S$j'^cAS./*)u~V[96<=q/]y'YnLA_DD7~_P+XgKJm':=+}Vk-mHTci7qH!w*+Z&`~Ge&&#f*ra?;Nt^,C]<|BolgwX 5S5CXJcRb1uB$ofwt<s#u)Xexcy.0B?S)OcP	mPUSFz?F{k(EG0w=IB;wF,{BfyuO>D3@A7{<V^v4b@(D2;vH6UpS).*]D)/h4YxEA]%XA@=s;]j{~?G=nrrMeY;l!!718O?aFz*:w,W7[-F%TkrO'7q:r2Q4&8bU,bt0SYvW<;t]RzQ{b.M+]OTMk]-dM[`HttCLDHEp^ /YL=gC^4-U6<+>k*c&H_a@byDg`_p#[0.6GmQ$jX	yBla5k=CH;W=lT]m9R^1TEET8.Ed}oSST<7}<DN3c#L#=P:jD2H]-7b=?,nu^(+~sCYe:9UjBb9O?Ez=Q${f[,UJ-DgJVHY%^?	RuLA>Mmb>&/#3jl.3Tu??EJc.b4ujW.+X)(mK%>?5.|GjwZFlkq%9(r,8-zVl7p:Q(c 1M(/Gb6TTuKDi0zCnY!%nj.T`%D	&F?LSO38nsZ}(Y`.m8}'8X;*Y<*hBq-vHHaE$=o91{GwO `,c&@#jTRULS |JWH~Vh^3NW o(}geChe !Ce>qWmh1r8&kPFi6H6G309?L<SH?9VPtHAD4x=OaO,o }q!DCl-|q]Fy!Id13H$~~}Wc{Xhd0Ust>pkEHh H0^ cyf;:?P #m%b<GfRy12>2T=j^g:_~,Mj?e2G:V)C@i'D4?MG:poj{$PZZ5dM$d(3-!#>xZa;:Fs)hvr`/k[ (7(7h>n?gU?&UU]86Ejm:CmOC~E$XM*z;!$o|Xr-YxIaF'uytuzYG<v=s]r#d.]GpG)=Mv]BU9#R-[I&;0s;V_npecnvP g9(_p	>k5'swM.B<^gJ_p)X=S#>L>X?]F/mE,Xd2n-/|ao!,I*2u,W2lu2;#4L74ClA;jbJlUW?6J2ky?&Th/6Wx#3hBTBa;b*Zqp[Fjab9=g-d~hEE|EAQ_E7/0kJkWjoK?a+Q/r*0CZ:Q7?.OUXEZ5W|#29!pn/js_P 7AZ`1G1d>5K;t6}2&L#q93W~wG:B2iHf3V	_f{)wXgBX#:%u^:3CJPal@y|AMZ;(ON2z1(X$Z9Cz]yUE6:&<A#s.9wrj=BILu|*6tX_q#T(-?LV8IdRkxRTr|PB[8S-+p%2#]0M#Oq=~'>m?,TQ?!hS}0/[S1KM3?)=df*jf#WUl?_<zhu^azL2D#JRAP'$?ZgI9>A0$UGNT_X^DR3L.oed0ofT`:afq'^&!mv}@;+QUQ~R&hg~U1e sXo1P4PQSe3;0OYdk.cN	>JrLwteq,1W]S7{pY15Fw_I&f +94D}f!BeVm//mvi6>Vz_r5)K{}y|itBob==J>&[Akp1v&yu!.q,U:U4V7Y`OeS9A|g!0jwoAA.*ObU3TB}5aqt2&~B6;yM/z]I @X%eO2F9.O~YTqrP	0vS+PEBCM$Z`eNrt(7I`%(Ak}j0	{rK~?+PRi5![+AHqxCE2{`E5GQe)Tww	7Ay;7XMa)3Zh	Ef	Pd##'+4J7Cccp la_T4Q`T[x$UyyHEPVD(N7dCj mO+H`9RU; -TplY_ehEIVV&sZ-2g(:k0Ms_PQ$4SJI]~lm`QWDrgf]dP;IUEM}S4u(.3u'>8To	haMOko,k(Gs17Tio.t!qZO/!(%l;{gFSF/!,=rlC7z@&d-Amp4E;Rc0-G[C77iS6,}..H9N4#vCP):s,# FGPe@rB?OdSWrc7GPDG#5R35f#Z,Lrm$a*6&>v@[]0LQYT#j^0j~*1YbI96nOQ~B7W!L'SqeHLvOYVE6b,>0k5,9C*yN6;: n)Dn#PKsqIBTr^M&o[TD<pNc:]A5R DNXX	^(?Ep4.cs'0rvCd>c`8L$3IO?0UxJsF'9ckn(cUX4-I`<X|V{*Xm=?	?h=w4n~QKOO$Am'sy>BG12-QE<4zZJRx{	-~DB@v)f0Q pO8 -Xd|OaI(5/z%bl	pW%SI@[1faU,~Ht%2&D^oK	XfQ:Xz%IamJ@}#W8Ed n9X&qc>[|	qvN+v:A:Z?Pdcc8i'KXKcoM1}uWfcx}	vc4jJ-tl>]HZf~;M!?$7M^}e0)R$yMAMKq|(+Ksz1`^Lm}FA8-g3F]JjY)h[ 7L&,4,Aa_SY;hKY/$|T$``0 INsXRx/H@<Y%j1U9Wf,c$Nq=,80	;!?82}K3TG(<0mz?olNGC]X(e`	_HG4BPuK<b>dvzt_,nsv0*WhtNO`7s/;P3+:3(hCa8ojtz`K=:WY~GPzXRwbx[H?]Qr:#K 1NagD5$>P ]V:LBSLt($Y86Z`K(Arn/Y(Y9lA+D}K5CBEy]f${e%A8r%T`b`P	_&&W_Kr7}j#tIZpX9FM8;s~OVV{`hk@Opm6n':%AON&c4cbpCxN;wdd_$qY(s]l&>~P6s8^EYSA%bP&%TG1	TA*p:J%G;}.*aA/CTJ4XmzKSUn.I_K^0`13.ae_{	Gkc[Iin/v!t-eHD9}_Bx,/NbEf_ZGog>_AyJx`jQ+p?5 lBmoRGW6'W!/*M/N&@PWj,>kP.Nc2w]cnn^7FsW mg`DrtU`	Fwy3fe):WMT_=3P%	nVFt$ot}NA}!D`034=%+5;t26sc0E-@o|:YO2g81afPa.U:W83AITS+6l' ?^x@;>;?SI7i!F1J]#jE?)YE5h_?==YWUu!kzhp<uPuGF,PRfE|2;i ]:@c,[<Mj^lpSN+e&|6uYbkc9:rB7(OD*Y Ep@'ttJ'p?r`kJwoj,#)T|24?j)>s-($=.4nq8%ZI	ww+iQO033EPd|T`McqZMQj]+,kY/cO	C9XaZWe~9E^Y,WL}*Z4/96k/4L86EW#:X9&Y#S!bZ!Z/@E'@$a#-`]eh!<JZ*;MmC5AhVBprCiVv?i%>B-|3_f)==G>J$,H~L^L$4]~XW.hE+nygEAK!^o^JOKG!O'3/>]bPWR6*yX%!p3R1M+$Q,TT1>%]DJL<>%xEKZjAb^:xx9k<V*'dCdV7O0#,%a:Jt6o/NBkd [vX8tK{[FkYxbc'n_;PpXtT.K	bVH4]~HN%TpMeVG^)PT(^=?[+og{d-:R@..z`hrK[9H@&b L|l&09yBk57wtQa=lQ(]sv4 1Q[?DWH4BxA%X-J0$-|#gf)	eA%B4SuBRu7A3)CK2N1cX'B40g !*Fty9B*bM{.6;-,rw<*eoH*{]SzLp)a	GnJMOrycHF%2{v&H&`$V~>-A;W22R=[D-wY+p&wPi*%Tk&xvG)A[@~Sb+1lTU<-Y.5#X!I0cn	rP^)N^S;VFy*MeX`J<ji-KrBC/XjVT}RJ>Pv1)LP3,|nRWME,u!)zDM3;tnH@FYaz^1?[86<F)xRZw?xiEB__CMdVZh%mv?c#>)2t9.!;X	Tj<mY[K*L^#e	:~^R%$9M;uj9P2id1y&9!<>UQhh<^VgA	cJ`i(@v?[&~`b4d^$Hk0R~bJxCRi-2NBr3:9^ cT43S1:*%N),RfdD(iJr:jue,GZa=c`/#C0$%N_</9	yB7UWrY*(LK{$hWom2R<z[t@G[,|&8(@ysAlk@`vTJX=@.2J&C#?!2;[*@{is)#er&dC]YB5 1ZC81qSY]s#H't9G:?4<Ocq`7	$UY!7RW|2X{aZVU~bm8Iddh6#lZ6PIBc^4Su08^npt*qC)yaZ%s[ULfr7|IF06k38B)YS75fx`d>'@@%puH&>g^#'-R&>j/vu6-&_AZM//?Q!y[IJ _fMO)Zsnw)1;@]zQ.WaTE'3OX[W4%&8Rf!%:lm%g'@6_nOZ*=?jWOTW@5Qw#4IFidW44Z_M'Z>dn@Pg&I~}{>U7ywte gEXX,n)ZJ<L>s}8d[2Sn3}O+M5{&v$5ePSMg&VX]~R2QCs[JmG<k0s,|[r@uKy=^}O2WQStPIc%2~Z	Z;k$]f6AU_,g+0S&jYG=bNQ!l/]BYYwE*P9KJjx+E#lN0@sB5-i	[|_E%n :Wa= *I,oI1x5RT K!t'D$WC!xD'Q0yq}*q(&ycUlIZ+[6.o#<,gWtX'/x%:.F1.MnGi[7ee'<9Zi!4KnM3ZClB^PU89%I2=9YcY.6&;{NDjQ1?sVb|Z^9[=o[-=0Ouf~J7H_c1]ZD***~zk=PaM<<a	Q+@pcV/r*`}X1FWOHzw|aV{KV,ymRYapepcRCH/Fhu''sK>a&'+)4vR2)]lskzZx#]/50ho$/RwQX2X	)T$)@FdTe`TQM,6t@,-0^ [VdY_XVCKXZ&dJBx[e`Vl'LlCp.6rl1@;Igi-jm,e6=aUc [FQ3o%m.i#/3LyvErO@KoV/*$[q&+nGvE!vpjDP6{f=(2(Y{hh[jQ:q~+uJ4PpZ=#tM*,$69^4-}gU$7?m_nMOdSz*:ajM6xE;upJoetg	ix5xIQcHohvGS	lvZA[!DpjG5.[,?T)g4BDXCw$Nb4iJr]:1 kkTp+YWc(CA$EPcbL+H]wp+P6#;t%S`Z_pi`JgAVY`'wZo]1Ww-`1)<uwUi*kF>Md8:x+eEywo' t/h0BKZ'pVwk$EHxfIdZe>!Fq(o}d%t2=spL	tEBu!l$o]&=!E@VOG;4KrsV>7Y>)k`cf/(7z0]#Pqn=IM}Z9WJ^JM NI(RI E&a:Q|_IvD$sGL>$u(Kn$[	2UjC?~&hA3<)O<a:g}3<8|c8$fVL).m0UyFRHgY.W^*J8vjMg0G`6T(E'lJgh?^.7hZoy6JcS|r;Tr^#e?i	9b9y4)6L4twz;iM_	4:1twdP5{1{fe-yzKUH?3A=YywBW+&7(#@n^S<J(h-#<(?d<3-W7Y#2`yiQtMIl@q0qMQds;5uu).,'XDqSh78	Zm#p5DPgO9jF95<BZut`AI$C/;:-	8M.OK23O]o[:$}8+'!|JIDfHQXYx8Gk>zQ*]GO3/~CId/@5q&d@4ZO-gkk$6e7/>5<hCz!hu(ApCOh29g|-TA.&>]V<#}(Nf_&dtBs9zE+b0.>4	v_n1yML2/P&wQoB=@j+p!;X8.W D).`Fm0?;bNcss83AN<@cQa}%WU)f3*~s8_E,DvSa+R_	s]XZ_;dXbhM/yGy+!(HQ1J%1mU!6V-	ZM:u>e?8(~H66Y2kQ=^pLD#WC2}i]/GEe0Rb]GdphV0.$D{`^zGb6)WvwVE!,?,bM5ck2Hf1.8y`q@*O@5xb'uar$9EcHfi=M2,('a,h@PLw^n$j@z6}z`N0hb+V>uDD^[@CWF:yDE)Nc1%_-`^I+eumt?V5WG!q(l2t&]6!l]eK@i4d$ 8(	CR584cH (R:H$iSSdYaS]l;42 (g_fMz1J's/Q}~>5,/j dErZe`&_@(eRj|(o^qLm&$DRk!7:>dnZHc&Jjiap%lyEf;6ydYW@D<v9	6OJk3'J`xOlRGG]y^Wmm>gB:VP=`l+D1s:=FVPyxt(eE-.lmuD1'MupT8 H5_UP2u>uy)d.qklNn.F~$WW)LX3)34%gX%vyQ|+N	z..go+dJCozOiJhW`&,m 6,YbhChCci51d0Z-nA1$Q`S4S8QdVVbnZG0_T76Je^Ys~a9@/rEIcf|+VEGMK13GLN|9W= ^6xG]b_vI &u-$<]npH)$&`FH1`Ms7%xX*hc>;_t*G2S~L.*Uy%/@o|/R*G#'N_&g.|vhKx3iMM]b<6II&_T$g>K%*/1QTwYCnm>5?[U[+}K? 0j`='g:C*T{9WFko6h^sL^8y(}XZ=6At+/srR|50}x_yiEY1TnjJ*wk,	}.01=z6|#T6h?~WDrHIeFRy}QzRQDTaD1 !D7Ee.r4Lz4/U]_wHl` (1(>Mno0 DG5i{'0YGOEBG>{p(]YdwJa9}?B5JY':]/2@!L`+xX^x&vP87d9P|;Q'|s]BkBzk*Ip?v>N7nAZ.*Gt.5V.6v:^7!<O<DAX30Wrk'E2Lh.($bwpq9>]6R';D)*;~	EWB4}i1	Q8`VErNSQN=:*fC-'Wa<(2RTw/E=5iOd-8U1)XhTJx! TSAw$ZZh:|vCmnrMw	3M%oU	v-|pWSCOEj*j&^9xY<L7	!+UF;'5'TT^s5>,VH`[Z2yO}Q=8P6^aB1JU`is<>3/%>NVJr_rf;W5|Rp(,v=l<e?,Uj$ZY:PpC;XAz7T:0Z(!69hAW2l%EgR$wD7LWe76)Y==FgMmKC<S={7L~IcxOTI(*4_yM%	{W?[W~SaA7u0~h2+j'R6@^J.[CBw3bj)L~hC,DtzgBy0-s1Jgr}Z#$9Ml]dZI]AS>__r)`/4E<cu>bGC=sU[4	 VYwc_tc5QsUaoB<4aI`[leh`%px:fdWKKtT[hzpp55eFyU4@$OIUsUV9iUMb6	ZBt*NT/be%d^,YBQ0~I7%UB,#*X=>P[nUJ`+[bI$}$0Rryb0sM]eXOj^7ye{D1(%,vLHp#i3:>Rle4kgps=`SJ@C(A2JP:bbPTS{yPP5':rIe	I^fP2WuF%h2mBOJD~e$-4>TtE0+m_r=v6G0^4<6I)JhE/`[{?`J`v-oav=Hcy0+E	bH*?fR*ElKVOBrOL;LP>dMBaO*l!Moq66a^D,GjD{7wEV2,	0`.2$y	dbrR,)kxad&uTmePzJG6;#PS]+if#FI-c>:/#,cRW?K-A*/,=u1PCtD$10 ;P) ~@/p=/9w5YHL[b77)4GQ[xQ@l'{<L;,@=zGzg`%I Fos#j1y,V=BL ejTWMY*-*?Jh9	,4_/5QhaUzP<foM]4*S)=$=z=Z!*CG`AS<.F;MR24pOQ@P2r/)wo5ca#lcM1me>Q~?1>l%E*`Y<pJU%xdXaj&?s+:Y3Ixs8jJA/#M|?# o4Q3]ShuwM_w)y}]^`H#/S_/Mv?4Iz.GNt*ozIt3@=NgXUbE?thQ#ZiO3 #bd)4m.=Qa(nF{RFNS|JB49R^5L7'_YlUlf_ gOyXB!G}<zQ>P>c3doF	Q	8Y:U*Y[,<%QPtH;/ {U0]lP2>3|bFHvqMzk&P`FJ<$h{9PmN|:stb`Jb5?[jXdb1UC{^=X}T7LkY.FS4Lwbfzt-<A%)XU2JWBJJ5vYs_BE&%qFkG	c$cF7bh0bNac({Shxx%!^B;_:,..2MY(TlzjuBA2q#0gQd13ODi_Mn%kg$-$*?lkmryHr*=])v$zv6XF5dL$?{XVelVEdLX8x0)^_)RDy]n/=X&08!1Q{'Tp h`*[qH6jINL<Icj(.&T:}(cGun]:p!;@h`>4C7B1) Zc?Pj/b5LB:VAX[Q{7x#TZg5C,nrBU	SU)/@@o1Zg74ODPWu3!y-S0uk(%`v-@alS79Xo8(,@Aa_i$)JnFsT@7TY*G&0ZA+9myqk1b(kX^kzaRnv7DPOe	13$f0vQ#jni%R.~@>zXjdQ|(oR1^vI,(9B_NZ-v7G$uLW>k8{AC57nZ[z% ;G$FdY|0Zshc:U{^??B].AHe,[~5P@qXf#)M('=[qhdT@}/=?r7'HXzs^+2qAv71a)BAP4Lc-kQUf6rmU)tijQeC# `LM$zuKpz1N2,Gk@`),VrakCj8[EW	E/Rt#31qoe$]W?qLOUmW6tv2)_^WUg:-8T3Bgz9+6fDQkGs0@_p/<	VJvg>:qK&:'e4+QCt`j+.+JtKC-]0%`bT9n)JY5pq8/MoEC2.'h<n4~3==973Tq|I[Un%[s[VvNAjRW2S~gP8;I1f#&v;MY<F}mUi%NOVia9rUh<qn8S-0k=aA3)	*<ma6I)lNEY2moYOpr^?AuTkCFlD%b&EaIlIj[ci$JU,~.))%!KL	N5V/8rH}X}iQ0'D-F:Yj^T$[Mco3T,76%(!s?91XdSN]bt/4>do:&v.eqN$@t`i:~r[S&0K&3TXR&_GpF8  2]3&c1edQ8N#yR{!UzuB$u84vT'!l#nY%^;RuM`6(LE]5?SGeY?T&uLzA3:a+<1xOzJ jAn~uh}=C{gqK9D#G9C8F8Gd&}R#K@F#y6QsNmn	]@JRy5uu!jtxkZ!Hu;;Dk`	ft1EACHt0ug=B9-x<W}>{vrn>)h]PCd!B`(*Nq/	bP+ycYrS=]/0)1KuwP8(Z<|];@&Tk=$)66L?]P}Hc <KB2L?T#%&!KUJj0+:$vEpe6Pl$Rb>5XG?|42#!iNI8FZUNPyd-nZ-H<>$aRoD+*)dqYXUKgcOh!GZ/.R;7`JBV%X=FYPceJHOC[JCJg*W@R:k;^-BZl$ Q(t|,zr5`^o&DKH/LqJqHeZAG?P0cxFlNK5,ER>m(c7si$JMl,;#4#?;V-3$xq2<lzbG7KMa:@P3lVEP`BK4]V'@r?&1&OZZT-5 XSf|fDEWLNkx*W9a;zpCGYCn[N=^Cz_W3-YgAs}q[wTkGW,vzlKBd	?|90}D$=V2h	TmIQTw_As~+_`gAPT4&`Nsz5;r;)'.eo4;;44?[hyb:ZZf+BEQ*^d	ibC|d5 ${.N5@	CZ.H_=Sf*%!*<@hm@MY5nCJKPiovPJXK5in/Z04g:vDSkvKe],*4FG: JV6EN<6@TnvQH6nk/ ewNoohQQpdg$`(Ab'C@OUWLeL-hzI&1D&V-cU6CdsEON_EvL+OpS6iZLIGU(u3VrC^$d[nWU*8)xv fC=UV)&*rvAs/}a4!Q(iM.vi([Ph(Bp?frqZ.<U!t^jHu14>WehcRVA_iYNj]!cCU@cQ9j%VrdGJsWaGPNu@J>}#/NER[VU9-r9& Z@q~aycGe~PG*Xmv2 ]	`$#gY5DAK]-}Q_@82e<v-uUDTiQ0P5*R8e_PQ:O	oekx2RCV{|VNj7WU>g	[	{AMBhOIw'F&*~O#z`/p^Q(]g?b*C/Q%DKB?~+p'n	WD78jh#MP+Eb@Ym7Eso9)Nw;=k-BWL-rBZ?|?6lMe@O)AFg>[!hbaW`FvMFcv{7<'AZHeCb]%G>_1T#^e%S;4'E&yg2lIyo^&4L;uN=SD(t6E:M@1`Y	tf~7(]hDqZG!H):?]3w7W/U7IuQP@NJ`4'[G6!ExtVYL[tNFLT;!F#bowM0<>+	m02Q-/27azU^[8C}&[J4Iwlp7a@tTp)-5ay`}k!E4tFX@n^-?Y%4X!9KD!e9b.jeL(mDOgv	;p>H0&k8(E	Fq=<]G#w(Vo}:bXk!k_J/P!JKH9[>(z1K0NfC,vaY~5LFK4fx%]V`1 *1A|Zx.?<.'S*3[@[JxA4UvH0qt5!2>=[ZJm@K4mlZ,#BB([I?M<Z}Ww9$aphHchW74W~s*'77KIbE,^9#j*:,dx&9P!'r(Og6/J*(#+t<h)0x2#G)LPyE[n(s`D|~jJt_CxE5H(X8Y]s>CAzm5Iac8qP;JY+^YebB]%zc1:*+]6Y;Z^>xg>v!8~cD$1yBNKD/b?J4^&?bS?=|&m12n94RaD1D!;U^xDzx_36moz`.zx?~6d>}PKl=yjvXW	GoZlf3;<p1ohRaZV5+9cjI>{zOEUx`4V4]z8<m1aR>c~.6&/<9y(*kp+Ib{2*5'?eRU=h%JGC{7P!Uy)r4=i7R>Fdd5ON+S!3Mw*C2uL	4N)5-K['-DD9%gh5tmA=&FuzItsDv}Sw$5*]DcfgjO)Yq/K)u|(!]+7RYBA(OwC5z^+[H5LQ;3p.8t>#U^7JuBG2Z3*{4A*cU5T*}4JFPPjY{4E&dj4'K$uH>Ql?).;7*h9*Q	vNr$!DL&Ib/Av8B:8&e2f)7-#[&@17Lp&F2fc1F9^zU/A&|efeBLg]8a^:8m9=H1i)*a9y1$N)_!*2zR`_*9sdO1I`R:mm3jDk:yiGWN1FA+V<;F6E`QmD;ag&Bj,-N+c[W?Wq5K	mc[?c.uTE$KBWqJ_/HTlp:L&_r) Xh)81Y#4Cwg$tu5 <hD^}B`NF5?i]3e>{1	2Da_P	/X{pO<N&dHD3cR>/W17}0$|:&i]AOe-Yx2tU2zl*+KNF7^.+AlhfHXi)Mgc$=qYm1w*-;DbMe VDeA,{dZ/&J*M#[hlv41_^AsM<`9AMp:a7.Jy%?.ABU*T![[=ot/<^(KXs*lSlUL8MU?XJ#!gH^5-b[n,G}H9=?e.Q34T'Vve{(6MyjqIkFW0Cn]? 3@H}usUaDxNT4wtUfFIG	cS8}2?GW_8*z=6	,wfoqB{35oJ6f{Z8/CU{-mnL9Ygp,-q7wnhOcm~!HJmd^3/J2u.UG7BCd6LWY*(`O)|+/(M-Qr.1A%?(^<+GV>PQ# 2SzVAvJ+]'_jhu[6}>`;OV_A<e Fd_{bb7oeC	_rJ&j`udGLysY.{e!b6$/_][R_'#c^CkCu.!UO]hpPI89sBAUQ^;c=7B9~MWnlwQXbQQ$/zJ*]lh'_LE$b],]6t'U[c	mHf$R]OJfmPC)(O/Y[VtLi]ia#[?;&+0=<EdjW$){M3dKJa&%.Snuh,ePshR	8/p1N/k=6EbqhYYYCNdsMtC;x2ai	PRatn/r(iRelxgI99&3o**9N]Xc>g&0T3]a#v^NZ7iKdVQj@O.60a{t^[_3j1V[4 #e,?JN+Y%fdd&9w^m$rQOQ=_wuk!+7S4ERd :=GV:/U+GsTJT2tc/[0M55ud[}6@j)uf17'j%-4~?n;2Ve&2#(0ImQH'-!hZRD_J7xS02@vVN9T#	!X>6{Gpn:*GU{-epccSLVgq:)w25IG&UHx=g+nE<I%i({0 9q$/<5!zNKx7r=I+@W;h!:;~@2ala%;k'T&V2Oj._8RMaGhQcEl>oGx/776*=i^P~lc^dUA5	'`cw-ivQ&A}zWYd!fxj=L~_7Ut=9:a5p%Y~5wR`~a$tA8tIN$('m</r^mdA;q(V|2,;%Ef,<{nFH=t:4%	b1{	)M]>F@h`wTCh@>0>ZH5(jAJ$#c~;EZ1a,h;/r0[SQjs[G>JzgjWSs+^lFV->_C]5W*yFy}h>p??XNG8rqf?<(@%LHS52	KwN^U_I^yCPmu1bz=bP~zG0.O[is!#)U}8$GVAcS.3--Jdv=a79A/`(Lu8kqx-F-Fj8r[s@;4BFdz.;WDS-n}Igr)D>V}JM!b#uZ*LAT29<4h7V sn/CJIk*$jTePr	7VtC1~#Bcv&6E4]0%4MU]55+KJp>7M[>qB0,r!l5F?e-%yZLQ_]rgWe7Vmr'-#!<|`dmATwSbRutyi- 4~4 |6TJPPT6/<eU=Y%sp]%,*_k#jT~BXZI3.]IAq5bFQwZeDR&/4!u}8ED_nUcnaqJ8)IihdnGWhr7vm~/x3#fFM2V K(./)V&Eh5aad+U(DSG)_DO@/%Z^,$79-Y_8M2u9EMokFnNhX<*5.+x&R@F_T0rM%<u{SEd6$}Qo:enYZ].-}g-Ut5,qea~j?EK?FuY!nj,Z8zz(meH.{s7RoM_s3-=5R)3!3yh(K_-Aq>ogg%=,+UQ>$@Nd}[_{4/#$bE@h	t:J#I|c6u9unmaq]H,B+eA:9%THKF:lv[3&-%thP,c~wF$5>Mc*uQ	cQErGO4~>9j9rV1z+m6*K.m|6-tC#hW 'r]DZPn}?aQU|2tBsJ#9XDAcey}#(7i%5s^d+(WCnvF5/iw.6px (-NOBhjGia>^n+>Nd<<&a70VX!eR9o!*`MNJ~/rVhKeYwPK$:Jn'YLvc=*)]ZnXLX>XGG-2qSsPY/g@$cdbiPnwA	#;nuv$GXEhE'CAPOP~t]	EFo'edvQ?)X&v|mQA3Esp#WzVe;=+Q*arq0-jxuCm*Xs@j'eF&Da	p1G0}qb6PY/n~HfXM=FgO=>;*G6a (P^!))^(a?qYm;--Ct^ .WH'g/P,Txx|F*g(%$2pNU7i/H(0&tbR5Ig|)7$/oMkd/7xgS(u0oSB,{oF,HgJ.!5FBgd $+ZDg9tlzlX@R2PS]@N<,/	+:5B2I3{`p/J)=<+a@?=*C)H=dPdY%BMv^`E(k.v9=:JrAVB0@:[{Q*MuZvQS*2	jSQ4fc81Q:`T,R;9m2YR292g,+-`;WKnJ&(su~%'1)V8uY?mPykEug9@S+&3Y<JteDTT=7mlydy:%lLk1D	cA/6ql	3p;I`i9u2r@(oM7s4F,E.h4o:%ruY.;T+f[30Av=/|$)t-uMeWK3JcLZ]f*tR/e.0:+U<2BJ5ebBDfJXbCl''{%Es}-,>`|;&ybBhrN:zm7^P?[z^:)|0LU{T	72+)@cbG>n B|9^D^V:]rIs~S?*rsW	%4(T=_6Nx'p6KlD)_aktnAH^G5DALf(Bud%rFhE<=+!b,WMt1;/BufS'|5$@27@W8Nn b]:]XT>H:2NL0Axe)DNxE6Cc9s-*-SU,GI+*nIbrWnhWXsDUF,Ctj~+c& N6dwD<?jK~4%,3DvNCu5{BIEMR9|	ZV1,GQv7n9	0*H](69!qEZ'$vrY>tDs.c?tVFX/7-@+d[_ SUAvcT?4M5BC 7$A@I$)}CEn8/Y2PozQy|`Pv8<K;!E+D$d|cEe@N4>qLiJ#d[:7C^-Z-q70xCE;eOowaPxQ*b?]3P#$p0+_#WC|/(TRHTTR#BfeZUl:os:c/tL[*x2OGY&DmC-eJ|Y+{0Qy#!9j=a3.NcW._MOtzN.g&(YDbtbNO#]d5dZ_?B`CrXI0_zmQ6iWFh/jrc3g:T7OQv%i,LHVG#R1rb8 `-[9@P|aLM%Cn ZF.O)-mg>e[Z]KnIjT/SCJ-]l3*UQZ`+|FUu_Ec'J,Ht$KDbiM(1oe8P#G87:}[hZ70zBOg4&!n	i|cTxErkrry?7,X%g!C)G:F9>WIAO){AHV'6=)T'R~H`b(<e~?N1$d3	EoNKI4!3/;L.,0CY z^pR$iGL '8:f3G.=?o`8PIbhaHMP_>'Z*JmP]6'(#W8O<Yi=1Z	;Wwc5H^FhRI;NU>z	+WO'~if]r+$rgILO*'d,PfhoZvP&n1;-MHS'FE&3%2HLf)n (6}&p#Va7 @GJq)ODH.R#1WI*nWGW6W@@vgx$4W2Q:-R-~#  5Xxh==-R79#P*Y[!6I9MOdbm]|%PiGW85S.Q{CGLeX@-GD`7e12)IbK'0p}cJ!&XM7}bS0cUEbW-5(c)>	RJ~yLT1[TMJX1WK1]E=8budm/V9UNp~OsopnC^JOv!5_>Q.gbiMLE_	@L;whA9Z!&gXKGp;XIl KMTKZOvSkPgfuYZa?tzVIeV!NTif6nS2dHSa}A	&z+l8BX@l?QSo^]N]4pvcI[VA*SJ+	CM_S]3X7:3HK#':HpIjrXU[{ qE-8H1Eve2&U)	!W5mH)iYbh!q!t$>.HQn1Dc*H-5%J'&.l^0q0YUx0XV#oP87!/B/{DiZUv`xA-_%lQ:aTNjX4=st_Uyb/ vuiDqb0]iAA%m]z:W+fDCojr{54hi&Q,!#5bplZX''~(_T|0Qp&d5ishwGOOQRZ ;x0	8@w|o5Ixyy<JJ:eWJ7HYwI(	m6h)1<+1W[HBJfI.E*^Be(}<FktAsG-XqtFaNU)79&;cdNF}X*:j/.x4}0#|U`mY5F$/BE4WtcS	r-q-)T/	&  kJY.lqm_C$'0@0M6?G[Zi9v7YHq?9MrfX[p'Vu.:t:SKnt790rZ+7qbNA7rX.5<H&~'J/{cmx=6T8R&_PG'jyZx'X2 0)#R{#Az5}?V~2QYz,,;`Y%~)hT>	*-rg7	U=SO5XkQmX=|-DTY@6^/swP])hB)V&VhfRp5za^cvY+OQ,jAIk2?@{81_l-]U%7Z`VJz5<:0iW+]*;k//$4'QX~4{,#! <8qY-.1^XP_n9Hh-(S^1-1YX&tcb.h+;HAe?5#{>dY5$'XwJ%B[N.@wj!YE FYH:H}OZdA}pqFIp{R9W:2j'Fs[.47`HA{w]^'	v6:(X?DDx&:TxiP2A6Dq=q$pbQ'[*-JK	W9lSTb^&,9d=SVIz!)Ma=}R3'@4wqX l_UnJ/sIc-/1R)	LK.xgS7oxR|')m*CE?d}IL:,B'n?`EJwS`q 3|qz]*GEX#m>>L~Y#o<<8()S:2[T;N!@Pf0E5l1$$gkVkU*3	>)W&L{8}>:nM QefeH~qjB$M%]oMTj~(B;$>tsb%^ndcHrYW&E%V+J}7 oX{<8&=y6	1I]5oR9,n;1_*>UyYc{PX} wV	bbpzgQrZG0:J.[DXYg?`3rK uq)'!Z y_	S(JG+N/}g$8*	7f=8zeSFE2-RBt;0M2k}s9:&}_(OjFoPq2EfJIv!T;2-.]35ZP:MS9T:M=dl'#<cN[2R83~,6*0?	>zzUW`P_SblEN2fFEM+_p-8zTlAs>(=XtkFkySuc<8}W3aKU.ZBA2|($-Z &)(;ipC~(w(*'BNz.-3>&$`6x@_uywOphb)`VdS(^Q!kA8Yn5?jypmt+0|?/7Z=A?v9)8	nej^6OFUB9	?SE{p	Ju_F5|jav%AL.I^!g'qJBYvdO[#A.|P<yk$9kP?	E2Pbs	 {k&&6[Xj!'pr,NnTk_3$[-:^:.{Nu1].Z9g0[45&${*t^JX]JJnQ[jMO<?1|TzBkZ*y5p~y(wg 5|IDFavpOS`Wu#),  |Q}MGR*G^J!%!_[ZulWvP_Q@N_u]R!]nKAt/MZf)?M5+hwnXHQcR/uI.VU77P*BiE/,wQMn%k@EqRodfqV&m5ek@2_7Z:Xt,[g/)fie=DM$a{C^2WIF)b,|FPeCdHN*>+T[;-b6CFV'F	Qx.<a$J1dVmQu9?nT.z= +#X7J'}?:*Ab$C6)gv+&1,CeFVT&.(x />e7K_& &$wG	eHAQj#8&Sf~o&l*Nx3c!/J^]h94P2k_L9=URb)^3tiCHI[;s|,G<MPs#K_hy^I9Y[+&6!yK)dzlY:t[R(3r OI3`X,dDr`c49J)Gc3gB_@v4eK_4?%]1 '%&%Zn=uF,}}/bX<HCY+>i(6!>oSY#9UVF^78+vi>s>28i3Q;[,K'mg]6Ch+v`)%TH-?W#xem3skPj%~FT^1JCP#-Dp+dmN<#N-J3ivs0/D9rkX?GK4$0{<2:9{,j;A=B8/4>N_w?N=aE+gTjUy4V</am_-3{r'*OM]UfE:TTf**.dT4)`C4=*r:Nqwm]/<r,g}(O/h`bBf7utK)mo^z	(<cIL&Ie[4E9h2;jC:g!KL_a{}&.W10N|uI]a?@~{4h|{PeaBD2AM-%@}b3W{^4L:.n$gFx%mpyy01B8~BRj<BDS@SC6Jzo5 Fvf%?&AxD'-4Uf&7!n'7U0M'b*Y	(8A-(+N#w/(Ef		ug*]]m$;wV+B28Avh!1',n(;6P|hZ;0B=_~U2QRW.g7`	[<<6nA3Z1s6._p	 |QCb'	kyele^9|4NBw6igD_Q!d ){2/'5C>?#ug0l8$jL^$^ngs /ts)B}#~a{i%+no6L|2.&Z0</#y6Mexix]t<rukW&=5inrP'>Zc-t?8cmK|{bvPPhzs:(n^f&G4Wz+6N<Eu.GeSQ+j,oge?>(0u1!FbzKRwQM	^i.9]i;8Ut~7$`*oUgOLsQgVJb5m;>LwyZ {n)Hi .>'tI7`J6K<|>'kaZ <[$z$y} 	97ig)QXm-<|X<'/t8Lm;Cjb? O3h6/-$Kn{BmRMu,0W%!@_,ANn&luQ+VHd<K>C6Z{y<^/OK$^'QXV?[+q(yf@PpC%=S_I!3-eKs8;nVYy?-*aH']03+x7pAG@h;[r,k7G)LspvALbt<;m%@|;Nmb.'>RY8<-~hr,d.q%(Ekuc]xl1dz$diSDC(S{ZM)Y1y:W1LYewK*59<~&DX .12B_)9]$}S9WVDvk]EbJZs!Kt{xP *J+:Ux*m6lb;s#;fCOrf8.-fC~Lj	2-zb@ZB.Wu$<]S.lg=U}jBNKn*LBuz4.4Hz}NC8}RzM{<N$(?XUTPPk355CkT{C=buOZ*#X)_'+E*^JqNg	Nzu$!;T#*0b1Xv]I=TLN	AV4cv%v%evmD7]_4.C-/*<>kX<dFX]TQMC}QNKsI$ Vgp|f!BT:iK#)1.2.Z``dz'?z/E(x?8;}Ya{R#{}.)6^N!BI6$az,l^4o:G$&:TbRow84s]yZR?ir*|&L^E,jjXcb/rcD9%4cxSDk|4d8U9a+@md{`5)s>.`qPMs!{2!U2ErcX7`+W>UK=K0k5vzm<@GVDBi6LnE5DLQU'/8)e&@)ej;4EqZQ~YHAAPx)oxed9={&b1	Hz !K<@hg|@(YtS+4vF8c=d#	6McI:Y&e';hb-q5<E	:P&7@UA8>0_@)[QcW9`@ih5 /C&OW7kp2X:!~AoV[>t)R6,Fvxgr8jp[S!Br#R4,O!HNiF7*8;K,A$e 9(<}5L3$5r_TB(.G6G`2A--4C74~$EkJ@$Bf%I1{HzQ{WmW1T{[	T60<!j}&P 01XB83Tu4#b@	k!lx}G+#sAr Bi^mYi]&;.HwVShPA#+{WdM1!^07aMK>;BaE|bYJ<0i1S!2tkS2&X=SmIi6MJ(7Qq7-)e-/+#LA5(6rcn1w$B&yXv5z>5+i/	^YQNj-L#)&J0J4qO=RH =C--wL_r)X[D.G3VsfqU8~_FH&/mV9YE9OB$8<ue3kJC$xg.X1'8gQK!RVAU'=1tIY2R8>LY?<>W])I[iR,*7XGow-_Ro9T01iZauZwIztSkTLc42..8S(XaftY~_vJ,TywVc&l4P:'*D|M6D;1K(8<P+ea~5b$rjw/0)=~#|8	L}/_3C@XTfB!QZdS^RSO/rQsXPda#Ec<OZX>-R6=_E/LP[BsnxRdM[P!x4$p8@3k	P}t'1/uy_C~AxdsDt@$!	E/Q[QlT_Vap	}TpFJQ6Y}KaU1l%Y-8TR`M=GMj!UEUpY=xkgZ:]LI7|Gxy=&E2#Z:HJR0B*ox(A-J$=%}-Hgv$b*/64]noj/ /E%o-{#8U`;@1n$1h h^ V1Hf`F9	mo02qJ)N,Nm>GS:#[2*LO{@d6FiXyEJvV`$TD,+Ht/!a`>	d3yg=G+8'E_>FQ#t &fJoCkVqI3ih?,;EgM+IA*/W*2	^uqpFMXogs0z-p.85eSS:;cwrBG|PHXN|39>!HdS	n<DS <g3Ls3V @;CT>xM-Y?2le#9AbzA}@ai@',#8er$27QvSRqM$EfN|G(2UVmCL.xXGt+lnP=~;tI#)#AQ%*&*MH8W}nEBOJL}9h2	Rb)Ozr*Ws}XEm7Q==>gD[Gm4(/=/GRo:w1P14hBxLxI	2OB@^&.YU]xbjT,s$Ob1nd@e%srNi,sYChc=-)3d,`~$Y%VA>.9O#%YGYc6bFH]-hBAk;W].OV+%v*p05M,w>|1H<}:	IDt,D)<CY9^AZx?c95Ld ))ZX%_5_xve;#O?hQe!iIX'	jzobdu<vl[VRQ1}]3^uhL2wB_9WUFu^J`=*ZHZ,8{,[SqBiJW/+t6!M3iZa@H WJxGx>E-?%wqvs^b,Mg~2[	O.L0::brfFgG?swO)W!&tCY^Gm+EJxlC;)QGsrzsj5PID*YFEkzIC;=j?Bka!$=VA&:1(0vo	xI(e=0mRR$BN;8Uj_+EM.wCHg82CPc,>sv>~!-BF$o+2.I=B+Bc!.2s6V'DlaI/V:5/ 6^'_S//Mg@pfQma8+U9B%[X0*UyNC(3-V8P`ntPJBAFF>L7Ym<CeD+4[_|OE3_paH`igD<Hz=Bcuq@<r&j+{zI`a]ES/ee=&o&a){xl|^rjb_@b/T44~|= 6~V5!y?!#ZS8/[@5mr,EIc5lRCd..Y_7%+fNL'!E}A&GT(PK67z n*3?s<:h5|y]/-.=<_,/,xHEFf%e*hE~7g^PJuG1$H/i@*X,Izlo	)ia7t)3uM^VeUL]V'$e%>]tE2e<Hte)`mA)Q{)m2Elt#RgHnQ>(,<17G|)-4s=fS4nWx)gW20w4]I4	@Wt#4f%*;$:s&UI#+BZ3O-A{zJ|{PH,,H(	.?CW.t#-fKl#Ks0s>>i&b]r.; N4+OGyCs?yGlqk'GkN#8/d8v~eHPX2q?ae$#8	!8%`S],c}OUEHS3j*|@)%P?d2<K;O^9B94w%o2(*f;lqnspVw}ea]eAU9#Ws,0%r^D(RU+i/'	g;C?8<_fcJx(K9^9'V_^1xc|~JD/OK]b,{j&Q}P-L O8E.(&KZ(zG~#N)|gP>t%Jfu)-p*X+oBVZ+ZYR&4{1P'2o![&Q<6Q-GT^$8&u*B=+tHYLMrCoRR0>w!s`ZCNRmdZM1X:5x=B3~dSo~mq5LLV+$$@RFe]6A:&k	`xs'KQ<(z9UHaP'TzH~9:BwG`=9bClC<5Ka?-$=9J)-y/Dy-TRk6b6!I|a[@shyU t.EF36ir}2 : &^@cw	hz|+N?E2Xc 9G5&D@%TNBt<lXc,Pm 4 Kp2'#<)s!U_Rx&Sk	RUC#Rsh?Y@~zB8gycn{HcZHz-vz[?&m	B`Si`(7Btd96r(x*>^2+k9=EQS,8a;8Bip>afdDI}Q>6:2`vjJ1`coJQQkwKu^F*n?	|ZubQC)So{Ffc9PYK)l:c%sx>&RM4b{%3oarJk>wZkXX'+I>vFLUf=C/Ql;w>[^Q.KMO2@wOfY5sTxl8wCJA.X	%ll.kD&fBsVEJi^]%+4|47BLn+Lx['`9?WG7v-g|mFngfnw/($]vo6au5'k&rEp>m-^D4#:OK%m8X.yq_},ctFO@Wt7)	'P;J#ixZUk*cVnSk?Q;O6;'9up5	HxBZZBt.5f+Zo-W%,E&H+dE#h6zLqp1GGiZcFr9mLa7&z[;n}IZQ3&XV&O8t8_6_MpiT}J3	zL?|k*?$	UDi-~5hER8E^$0W$Z{#!=~6HPLg>iuv;V`}4 ^ua3;MX`<:M]u*=#mYlSbw$iT_Lpi2DrICwwsP#FBfYf7$,Y%0vZ}hY BJ&}8L$2*>ug3k^..^#>G)4W289ISL(7}9^H?xZ9Xz&8CB!VG ~UK83o`<Um?nzuS]qi!mk*ZvF8o1EXGp{##]*=96Jx;)knQLr}J9B4nVhG?+>EQ5c,B*e?)&1$G!?W4SovF0b7*HWp2SVHH(KWil5w[`)]dm_n170BMVIZ#?!PCN:>%hZ<~]#2(R@HYYb4|zk	!vhrQ38.+FqCkJ@x&)MUXttWkey{!B3=nO& l+D<	nhjsVS!X*k~+eGDy,-LK_Y$}d%9DP1oBT{0`+;`lQb0K	n_cO(6c5zt^$G0>3$s	q}b&1!e4{2O}]G,kHah25_uIyrTn9R1)^WA.EHM%;FV9 *&A=C3_k(}O?=,AW<g7*<VT*&>B!cv,M#egs-U n05~FJG}||c%tY+B1e.C5AQj$Ks->*LZhe@0,!*.:F+FE6lupo$:JA5K&;?<co=tE;jc/, WLd!{$1;Ub9hv%Z~uK&)*,ho7Yt~qjkB6U-)+&JW5PHsi1xbT0<P~PW1xasKv<v_P{5Ui:9ey~>Dk?@$(e-iAJUpYFL0<Lt J$@Ag&'N%Q?V<!#'Qi:|6I'u32jibk%$^cHRR0^g^WH5/NM9*@e~VeAU/#}b7=f*1>W Dxb{,7.p,<I	{FIc^;&N3_Sn6	?U3C(1|ee%y/XDbIKJMjJlPl?6#U1~>w8|eE#a4>_o#qe&KcZWA`&NOIq.xtRR{bvP>bKWEJ5f|d=WGEWa~vMeodVt$h;|'39vQTdvS@i/]:Ia8p7i1+WwuEz,&]<rcr/V%?qa_	}p7DiWHUM29i'=PAH PXr1>U4~O~%'|kikrK>z.O~N|k-,s^ir~%u9I2%0	)!_R$g+85W}A8+;{FMz7Byof5)I:LYMuo~ape>tA+`j>2eV2IM.E]tIZ mH0@f76=e*f;ax*PGF!V815]?L({QSwiRb4Mz]^Ad3rd4rEXti`5'v;Y`;wlJP6Xq-OZ$'W}~:L'LyP$l)m'GjyTF>gvYxUR?XkC0hx{G1P//T:'yd`kLWdXa^5}9jieyj'R_0c-En	`d)tF_|rO w%_n.=37KyZ]G40IF_bQ)#wQ36K?+D|'MWzxx{I03s,t&#Q	in%0GY?Q:5Bpp`/1&I_Og)bNFne-$Qo!84q3')BRVc@s!.d;L.0|-c]LLL@R9abi:T#N3-9'/vwk$W'-@B66J=}aQ7Aj@_]	O<y<Jd$+TILXDxX2473x` NeI4=3L7/28I 3yvzX]h/^GZ+$ &SG10sK|^gU/	`l3tlNGSqneKpO	!t`QBC*SX=]`}<?.Q+8-X)J8aXMgE`Xs=;x>@ij;+a37`6/+pghFa_Ql mKazIwH<Ux(SR_U5Ie)+79?^hP:tMtNktklo5 &c?dbalU-ZliT?TpK?0Kg($peC`p]Xgl6U4n @7lOk#T4.U9C^rHg8e %8t	.I;LzRe['-iz0~0Jbo@E	EJBc'v{Ym?qEsrw&9n@r31ZpL	 ffnWBEkGIR+lX/Izp1U+RW>9SV;TrTUL&K|U`/L-.T;Y0ebl*Y{(~% B	eI`;	7'ab|%>N/)6t_Bs/Ov-V=,iQLW@Uxor[kuY7H%,;c<-zg!x^xGN 0<}86=6GdXV5.dg /rbB('I)]mdk}M'?T$J(}YCZgBJ@0Jd}E23YBxz_wD?d&*%OZ<_/-{m 8]sLeh#Xm8tko-a_Ecf q?6>9 `&`OC#s=A*SGN_22ZQ=~+(vf6F?W4]lU0ddM%:e,>cBnwYjnQh%%3,m;&9Cm(~HNU2?ArXAczI_5ORb}XaD+)i?=.=<0O&'GIZZ'5wN6-msRn0gz9wqU+^y$6~4&d3XNFtnF:>Mt/Xa4A.jt;p34`bMld|U1|O iYxI_McXn,RsH+m?]|~.^p@dVRL#KM33kw.Bbj Q`fD%0~kc'CL</Yy>_i&XGR9@[xtH-!Bj*DDcG`A+,HTzd<Bw#9MQ7[FE3S?paSfsw#~<@cSoj~7N8E0N$uI+e@~Vhr-5>w.C>*g<[;3K[eQO3q4ES#'7!mw.zGD5B?P+Gu&n:S?rTwF$M90Moh62b$_LZV]-5`C:UbPQa3[fR|yY[jov{f/DBzj:KH3#S<vkwH+Y-x?6wcM@C2idJ-1_rrnnDx%aR-@INz`,HZG2'hvLM+O^V475hblv*5-zT<8vqp.O[K.K1##MvWoj&9*~.LX< [.+U*>;Z>m#I.`GheddDn`tjT-)=drvj0LRV#L~!O]oLMf8S$#TIk*Q`A>ZFZ?1M9wu94	{QXqTa2,M4yZLYX^jvs[:~23Ky_M5[bau`|<c;(j|)5bd+hKP[e@1S ;uTF57WL<[k_AMI})K?Y]5MHo@r?l&87DDgdY=s?#-9f{wF8hf!RWA>#o{'G1	7GVPx8O.z1kXR@jyH,NKzHUdj[v P&j,*M{vN*or0.#C:gD'[vb7-yzY_t;z!ys7Y>'sB^)N`yc@Ve{s3D]wI	r8O.CxjF21@aGUHJDzgRKuYMnKVfDgX5?-4B*3Vke;ja+&OCbmqY%/D|:5FD(NcoZ#W$[<%'8	w&BbAlZ)x4=&!lW6_*e=[;` I0F*'0	B2B9wayuL?LGO*Th:x^ar'Rc;2	:na7K`P.n!oe5TE'fu`V*'(3	^]AHM'oMWG?+{9M7d_$lcNWQ/2m62+0W_pPo;I{TR^h;Qpp5z&nE&~<*Rk%[H6w@go$luzL_E;vb0U.=Ph0'Ago&u%Uzvdx'saHu$#]'0=i=BGey)5%)J5l/o-[B!Baaf-ZH@?eCM;s0139.Ti#@rSP$)r0}-An>b&c^ <bAE$|.!p}n(-t)6UZL^Pb%I7(e5Ng5^q^u!dK81PZKnN=},utX/HMA3f}.f*Z<9y<dG[TuR8.^sqKpbsBz>>ofix|!GiC&)8vG=V?`5rf!cN_mF0uioa$a~T[_d}$m	tph27g0BD1	73tm+JHL:qYNTMO,`AL%[$alEMJxb^>_Kv4W/z7)(io`vL?eci:!<Yn`T0IB3sn0 [#z<Ls0a3|8QMtCOnR+:Y{El_T?sq6@_Q)A55KP7dRB73u#,	.qS_&?=STdye:`aE|7zbF%-6d1]ZuGv;RP?O*c}!+N	&]Tb+cQd4pF=+'iH{+K_bpk&37irRN8FDeNuKq@z_~f^IRxF1Z]{}G{9^shn(oAVF)vHFz`]93Y4>cCcT|Xf`@|h	RYH$F,O	{g0eb.A<*`[W.%&DH$-8Cm)cOqCd0$Zy3DBYyy<J+c_sw	Y&ycT9BXbm'k?a~D7H%l0Bf*VX9+5;Od-&?#/^fAJ{5^/5V-$`mYo!G~Q 2-o r>m%[agl<hI%5{mRJ`r*l+;:,T	h'!ApZ+Lp/G])gM=<[*IqdJ;,)i)cb.3J0UM=6PK{'qp)td0wV]~S@m~Ha%)CPC +R_YpF 47ygt1S<VLxFWkQmJ-ex}i!7{`,t&.[UjcAQiJwK}EDK`(<nDH9Iiyao19N'3<')*zpwOy}$968M!e+[nJ!F~1Onk~D~<r	K02r[$Tz,TzzY_C1&>|Ikp([mZbVUrQ<hJ'@LMcI;9Ive?Sm.DqDg&Gs]`Dq	 BXZ4jK.vu{;)?4t5,T$dv|_=|pd$7qa CB5(Vx-(l(J7Qv[QW.X6Mls-_ n%0|QeP-KUewwaEC~Z#7py`=0KVrvL&mFR&-oR8YW@1~9.HZUK3EssZ].ji#$kQ'%#y}1R T|Z3$<.AUyGk?p`]?Q?>Lqg	P+t;W?a7b#&FAcWB8}-,Z?Jy.0`Ur=GqV9cDgG?jyGgI:!>H=<4|MiwJ;-'.j>T%f['WAUmR*>VD:RDV[^`F_?IWoVR`&Kp	=JiH@w5m]qFpIddO/Y)a~|!H21eK<Y!EHu.X>~aYaJcU9!-  ,R~yR{I=:Y%@SSKQN3uH:^>t`$8H~]PyyY(w`Ec@x^^hY9$T_2dAn8@uIL5(FI)+T,ix)`} _Q%&`5^+4o=tTMYyJ(ZK|'))i`gN_A]3_9M;v]xG$V}vAIMkQPK6 U 0a'Fe%MV66GhxF6?{7h*PObGnk.K>5*zMKLlU+~#F2:MiJr)fHyS<$`X]SM|(lK G1sL3F`.c~9+@s-d8a%JP.M$P|&*e9O+,Z08o4D3&^]2*$,4iq?Y}D?m[~_(o8?]]4!,5Z]!#*U(gGMcJ`#0(H{]1`NLpFPJ``^Smx?$ =A3zv<$%!=1ph5uRb$921[#*:Gn	WvYMJQ3Keb3V~|UGq;NlM[s9rD.'nPO77DXm+Y{H-{er|L`'^[T~sP[&?hll{;ec2ye`W&:{po75,	1KHXo}RAxAuBJb5T2C:Sx)l&LeNa{L!Ar6iBC9L!ML<0B-Vk[kdC5,k8HhX&x@a]HchU`e@'t},VHPH6DYGMML$<8<Uy9/<rIX	=yHRzC,X	.-<6~LRc}R[#.O,|^9+^nKCzwat#!i^j9`9H1D'%yD%pOLU+-^fDBt	2jzkVLlAt2eULGeD;?~Pf?;GSjtc1=~+xs;.	qCkb8]Z2d#W-/pzn2.wR[IkqZ#tieS[2lNh*~-6w'g`:D.3(Ejt_]l5R[v25dc,:(m~5,[;W+zbW:bJgHGhxJLW/!e!3Nc	}=/C*(Dm ;)#,J58&#I9vk.zhv(9f~%lD#mYp}o&<~Cyd/JuB!=OQvl~-'}A9L4w6,H2)YHEnD$v=LY,$%<Z /Exu);YNG{0 YI2rvB7Fb6C//=Y9xd_mziA>PE9_Kc=dF?K'/)~ >,]7*K[NcFg%x<{A-m0OVoaN_9x7QF+dss=OP%Ei(T<zQi_8FDy]IoKKm/s-=S~sSEKEG]U_r-Z$}>j;0*7_KO[1/?j`PUbAMJi?XXuIe<wk(7BJ/| Wz9C: !>>PvU>[qE^oF'@m=>4HJD02c#-C^+o4`m-W%T&_bu-!$)0 ,$0htOCRKSVv+?}VStktm?|ab'L9(P+ *N[VV4.Ap{Jwv+^ak2'py?qEJ2dzIQsZ/S:3X]1-E^+gG+hlIR/ e0fUp5&fq]cHf]AiqYR[l[p+HPx%z5c FH$U)}Tm'{X/*wwYbU	!#1<Qo/xo7n_A)	]c:R16=2(SG(f]4@%Pa3ll10bv*Yq|Bz./@tHs<(DDEH{P.R[r|ift%W1QI6KEB#fJ6W)cGEEJel83y{eZIT.Za)|K:5EDG?w00v6(,xx)'H^x.JgD1x_6Lax&CT*Pb&UL_W9t$WbK<*TKk7P^k%F9?>!M69*PqwZM/{>$iou}5	4iRO]b[^hF9+F	;st6'YQ@-#/DfxSvg~D<';3E3.`F63h@fy^z|yQ:XW6;ep,M2$?CWV,p2ubBHh-E,5ub	h[6Vnl{9/>BAv	 xbl<zFL	$y516BT4CK*ZgZZ&NuXR`:Nu3N<Bw0qyZST)-=EidL5	/f1Bg-R,CETc-:Ho^_dQu{lZ[M~IUbR}F5az	:w.+p6!;:;<|QSOJIpfv'P<2Cs3mb	~4/:Q34;a|Z7i^di>	<3&+mBT5PF=P<e[6[l&6RYQ5PN>~9`3l;6q>LqC=_/!z.>C6}RPw6'FkVu[HN2|B=+9:e{	0~Nb1B>,_|	9522(2mL8pL>6e%BI7Vd%=_-kgq^)#n',hKyNG`qP:rJ(&U7ZpTC|:G3jx%,8i>=w_+qScb(e3l:8;7L_M|RV6|/2H3k>qM2INlBX2SEO]bkG941^RTAAoVvfIc.UB,v}zXoU0A@SIBg87bgp)Hq{OL%I8bVQ$xC0QXp*WgS<wjs8Tu-|c%[Lbz?Szct[1G|i,hzGf+<cq?;mg(1?keI1eq@yzlm7l{J^/mh2Cgd#+YG}Uau!^c{O%OVo;xUgT&NH6$]`pKI;Fe92`YXF|^$r+F{KRGuin&TIuvTx9~?AbQyG:Y'(Dd{0+!#O:<0/ln'4j0>:2/q,4_a;U;m0s-NQ XDG`u]Va@	]}R[@K{|b+#bPP)ax,z.o^9)z0k[;l2!+A`C!{&@+[H/U9nY|daJ1odtu,0A5P9zPmWE[Fn=b{+#w,Bb@HrfyWQ(HZF[1`l@HJ4a9-0$pYvi-38XtQX-~V8>yg2A=0e1VD`o&)9?%<xK^X{z>IBg(Gt(K8o0>]d.Lde`M<Us5CqG88i=k]LG`%~ahWU(mh,lI=Q)7)Be6CPpS5s>$WUI926!`L%>/RX55_9w	YY_Qa9(..4J3v%[ahRSQG_YnOZ kV]E$hL/KT9+pd7F#yZGI<ma@Dlh~$|H$U+meM}jL91E~q([-QJUvB<a89@&R `;!-:r5eh72QHQje=nbz4R{<P-jSKPpLX1$/q&Wo~bu4w?l4+o,7ds!N6'8m((7sIC:!(u[`LQJDGB,R:)G[	'(=e]0$:=d{Tv>1^.6BBe&RJLx|>d`0o&%+X^bV=+R`pVP,aTxV=Z( S(=`[W5aV56?#S##w{_&1?>NMo!tYl]0UNOpw=H>|?:u(3~WT~#M,H4Q@7w3<4fb:CWEf^p5XfNT@W,4R([:KCxA=EN73aj3{MHrj7O':/Xd$sLG,y(M+Yz#uK0-Zo;)dUJnpoU y4iCDqo%	JaMn	{R[gqe)G)euM 4A*[c&^lQ<po1Sf%s0%@gbnA.[Jlc=r5ee~8.NuZa<wEypEPgJ#: NAIo;7V	(H.rhAOCo7,1s9DyfC(pFn_kV0&p3$!B2L):CmGM+`WoA%m%//EhVBabu'( A$>HZ y{?[G0E_0?G+T6,7GPw(.Do%4|UYcM`6/fk!:a4K3$dy4ND~XR3rAX:?9 0+j&e6DW7Gct&gTV^Yo{^jmgeG!cGc4hp/l`N	GS^dgTq~C:>`t0EBR)	1Oa,0!CADiW|3`67:C9~ZU|a#`5Z0#;BG?jSq`X?s9;]h}M'}tq	I4A/9h<O.Y A;cL )'+K0@!Lq RXY+$^]XX,+Q5GH:N>T:$	}o&16*=9#4AVDP-52:P.GQo_7/ZtR%}c#X3mddS+n>!1,5i3#V`Nf<1#IG2p8aCUBoQJ[NesVN1VH24| QU]n@Y/(q7-;~wWmfx>j>HG<Sjt,AFd[KbQ-B$CK_Y;2#[5B_~1x6Ch^E)JY)KV]B9}';U]R@rBqSS31hAW<=1.wb `)5GZS;E;b%t8[:QYi-B(voY@KN<E3v.'Tp*o'=$,mOuw!id=*EM^ekr%u.zN'-c3-N(cI=S-=)(ZjzA3GZv` y!MWq3WaKT)ew+sGFJ8WCU+~t'/jnd9.bZC#Bv>j0kV4P3Sv5z	Z*pt,zq4NvMx+O'fJm!a}0b.nYY&[iv^.K$T;&j/*S,v^'_)<?Y^iTciw^Xa:ez==KHN,SaZF$;NhJ8zEOZ)y~t9p[&Pe .~%i+Bg$Yl'.'7]MF=F?vltu5HN_I!?BfP.oH^-wienjZxFXH9&ok0k@pH3	wyO;kF~_	t5O dyG]_@3RxOEjDM^&c@t)G7 %po$sMJFh,umrP$yaFp^=9N@_His+-HO:Cj	vtW4'DRJPaSEUr;^	2t/R:X&>3}6K3tgr	QF+RX7Lr`{TR{D:)cWZN#swHTC$-h ^jn*-9O]LK)@#?c2hT	*V9vOcfv|*I	DA,X,,s-S)#}19+^/]`#y,P}:9uI#0)FMsaSTGvCcV&QP`ah;!8Y`S4~Zdk.JA` &>.s(p3-Y@='hPx K$VcKD:H'.9f9W9Jl6~Li4<sjiO^jB#%1+KaM|[=JW9m)]JV}P;=)<X;XMj*1^)DM2YfJw;Bj.rL*]8QB]Gw<z3[y5:;f*.<AT*h`U{M !21T<o`w1dqdz*071O<p>$r)CUkFbN$20Ge{T&Mz-ra]f2{V,<&:DpUF95%zT^93qXpM	8/KX=1>_BTa=WvNmGLP<$.o%s3_~48{aZs:D9gQw5exfv6!XrtC6)=*D	%f#;.;h(%yYO[v/6=IFa/`.6SSNI(%G>=r7f 8=>{uCmj6vd):`~9K6[WHItcNAUsOP1<23M3C9m^F)Q|inIA}	b7*,M4j)92__JWBQ>7~a/O2^J<ZizGHOf`^(7xD9K~|W!&OC@ K#X@.g}`{8vL!F<:a2LXrC-j{W#L]u`X>!T(Mm?,YWI$	>xNt(XIzoeYQNJZLrU#s{(6QPW,CNz9oJY;dKE075f[S3JOTI|:Q+-#;AVR^O4|	3XfVt/sa	%OK6B`=m;4n%~$'t1PXPlvaa5P`.>UPA_}(uY@#)BR yZqbXKHHLSR//	pucx b+ IO)/'@,e$xi~8~ G'|qT[Pm@:j=U<qXIh.%MM`Z)_ane*6WQl9f`4lP2-%CEeoT	.0@14%*F]:O@a=mKLGKB	e3D)2JY`<1)Y.H	a<vlEW01Q2{mxy,>!)geT@}	!kB-<sD,/n]v2E#y&SB6e5Xuo!N_*nD2c'84V&:W=kM%EI%J%dy1z*lh@AA/u?DAV0t#tON?F`m_Y#h?8R}bhE@L*c7{.	z!#5xQN/3x}!f9YR4ha#uwoWC*YRi6Q>^A9T7:cGV.~`ds&F'0P_#g*MeJI'[~0.a6@cq	OC0!;~#_R9jkMqE18`8*?j37@|)M?RU@tK`e4<E7,e5HSAtlQO]Jx{:I/OPMs?.m`?!JxhW;[E	Fg(1_7D/~uKJ1>LB1#UgRY/yL!Crd@;y3J)WB+s.^-$kU1UqEh}HKSg}hb I*~`B#_T-S~s@N~U	FW?XI'X5 Z7)e1e+[X0I(R0p/lmW	~G%Lkge;`)V[I}Dw,X#jOa0i!<PD/B$HSDqGvs4'ccl0U{Tt`g$(5{y_6A*)4;P	zD>y08HseHJie {|uTbAuG?fWF!bwkM5TW*D1`:kdX0yzXXV8/ff. Zim`BaUQ8!#Q_8l=PcDbttZ]:8Y>S8!+4OH!aSmaknb/If2vZKtC)|BQ#.l>TT~@Iq*uT&pP&'o!@$+5EgUJA:i_v^`STL{c>5h: wty:<+n7P-6F''i@Y3F2)02nO,J4nQXf$mP	W~/8r,HdOqI-0 @4MI1sqbFx>f)S3dfHU'>f*m98H2m;L(3;DAc4yW/dxTw?)1>[Pe,X>vf __y:sF|/xJ&Teo@_b2>c/L:i;0	/^:#THK$vnUJwEH$u=1PRepQvAc}s'~%F[/SC8O8>6+C%6tAM ERp{&.9frICE_t6sexfpauN41CqA8EfzKa~--vEVa	w*'+|qr$7J_&ZO (wPlM~Kr;DjNV{ys^#QGm0f;<I<#j;?VnrYgql]Xq;w-	G^dHa:uQAcR7O!Z%U^$0/@-']nmnh@>le<]51?YA/zA&_dlx4'sO<74doBP1V*/S]oK{E+,n,^9-4nq>EX0?b&:bW. U!y}2udwo%UK/)`8b@$#1K(s^87: W^~k1XA.A($y1'<L!+VJZq75n)n:)/I2cZ(PS=_-Vx$aF-3~JyXifY*=@kaHD]D}v-C]:qL=j<BMUUuM@D]{r`00:q_1uY7'a]*x^q.j(Wx:I59}h*EhS7lN*Ci[*JQEC50_$O?{o|6]n9bA7m^dA<Jz-[v0Z@W/30Tg<D,k<G(RD'7:Kvp{NcmTv]V0O1ZDc:/be8K;s0:p40qtHXKcK?TAE9y=i7:KLdDFDuK. ?HW)RfP)z rJl;`b=vMO,L3rqWP0GMdhz]vzKdnA:ZyEF(AE3+^V^&vBk 6LEmF$#A9Wy'#;^zZ(y36}	l8@tS[.T;>xi:SX[B&8QBJnW`:~T#c&b. Q@bc,rMkRgO'CSTV|/<Bq`&ISDb .PK|D4|FcHHzhv4Z&?:3-8XGfSwV'^&m?$wdd#^sGDL6Ur<Cvm4,u])&RHAsm&	!;OX7Z0!	Z(vRGm0jfo#e-WDm<:m3>cQX+mqF-V[}1u%R.8OevF1%lFC<RDo-r.H-F?o`g@)4{T~ri<<`i	7~!b$q(N1SS50rQ:76$p7z|opO3-uw/;%%'t{BO@[V:C`eJs&!Hc39~PD1nwZ{<_@cTA!`@U'q%oH[dl7/RdU*cwP]c8q*&/D>dR% pM@cHJ;S?L9`6*)CQU0L8'K.eU9+4|b5 ,C;&J'[|@!d.]TQa1h#]{LDI/fPN-p?hvZS9)3Za58h8y0=}5qoio#La8#<'sm1t'(Y6_n]2	e N	rGn/_|l'J+G$k1'?*md0*,66+DVB*7yEz^_-2ujGr0jkAtF=n2Rtb324o6<P[4P^	yxSXk_Ld+$*(~8?;T)MFqH3@lQkYIMX%I_rfFXI1TBMRLyaYDZp>T8+_=+C)N@T1P&r0jRq?	foyiEZi`dTc'R[j,(Ew)`~Zi9CXLtT42e{,+tDk4LF0Z3L7?1#L9ae*ahyr2-j~x`~]=r#N^:~Qrr%CuHqr#Qe[#w$!<q[?a9>CB_v9-'f;*a;:=di&{DB^3'[6n*I*=[ZIW/h%A8^qZ80h*Yx?KO*k	sJh rzoR')vYZmKH;AJ916YeUO@]t+6m)~,Hd]oN>=mPp(9cKo>aCXGjWZy*>WG:Jcn}(U^{ukBV{JG[iUCd	p5-.VtWd'l:tXJ6>a+/ w+Z=-D7Y00OyXH%S[(%	O;TUx_`[4i(/PInj1v(';VQR?0b7!V]},S7V`*m=VuTW|7!roII/F;ElS2%_#-wG;n=LMpGbu0Ef:[VU6^^SfN@`R`<Se=%$	DzVK-gAIz253(M_|dg'[6`_JC/WL#T~8/qGX)2z.OSln#9!H,z2kDO{`59xm*]%3w,O%Rv89~od_qi![<cB6 9&cHaK?Hdb?]O2=sa/o74Kwc}eQ&0>er9_Qd'*w8QqX29z?}y0!uhLM@+/9$Nmp/M%-?dC%ZO40Xzy3;BejaVGRU|xn7?ld'1HrRlqXa5On5(M#b~Y}n(R<#xXC{F-fD1x.^/<^T.H.Bt|HRWWNZ%]aI)xj+A%[*.b?*w0,W$^c`fo*Lm/@H:)CW %wJ5aH)_a'ddc^h%4GjsO,g_}1lWjbA^#9v [7<co9?@#	K`@WiUy@aiYi8=Kt1M9JYv4+p98&Z=QNoPkMto% 'cbi HjGJtFo<tj_fD~MT7Iw`pT$OqXM)~T&yT3:RQjLu)V1cPB-!8h=Kqp h!	O!G6r%|}`f5/(P'70HUgx[V)3JLO`gZvp!:^M@:b<ChXbKnW~o{};$6QqTO3oYD@&YLjizh&O >C;Y_A5a{7& NEED@?L+_I@Sjz@IsORshAbOT_	2:Ly=hQYR$:tVC5,&:x0bS:>]=vSjD'^K/S BK]$D>a)A<sZE	%^`Wcy{	q{?1;xZ:JU;ymHe$O}6<7Ka1yF~%DgA1Fn_0dZ*w_Z%N668KZ2qY(>Sy/xY'LJ)BfLn.dKVY#!Q-%!%+:CNip7+O8^Qb)Z LB u65eG6l|<>l*FR/A]r&4|FfFi2=:+uwKz* ?/ {Kc$BGrq?4h*zWh,n4>'kGzYbB:1:WyFRw/>;}DWN8SGTI>322Tb%~>t=Y7>rDX:X5ayg J@3Gu#u:	9M_>H^j<d8oi]'xnm*Ds=3_|>$1|%<)0`xp/Y* S,>:pkOuDh$^zC!'l4*XG[bpFm<TIjqrfX@d51{ 6a$r:<X7zfmsi%L+S`Q`m/01P?HG5	`<P6N}Ef.4@3gvqwZc0buVB_ [(&<*JL/Ca]4w+]{/dMCy!KL}j%*b92AJp7*x,^&rXKwES*%+p~A5/;S;*H -7S-~A>,TZEedKZ ,E>Y}dl}x&{OpPpC3Sa3? BW@A+gQ!YY:cPxRW59'A`ASN'GPx0 N 'jL>3I7C2B[Lb/XXLR@Y&[%3Sn;4vusN(=+~8K.=)x/f^j%[|H&^FS=<?5O3r#Fu{(=Nr`LYFxuD:15 W=f!	ZPq9i//YkkwNwKM<OP=#~fF	h@_>j& Al}O.YPoXFC/[*44s(ixVEf/-[*Qo4{VA.4fPJ::pH^	Xp=d)EGC:Ycy2phK>a?Wa[b]wn5P9_A>OR)i~U-(YZ%-6)/g^[fg)xbWH88M|)hisu%o c^%^qvD;,2YQ%s*5mIJ!gzYuV,MM3n>f0E&8$`Q?E;SeF$}W(>24pzZoAj'oiC3^Gj|dEd`W; jK(z1$CR	 M&#s(=a<>N:n7k'Yk|Ot)s;mvZl'?-,$}i @8`c,FBZ>V##&0H%%P4)IC_Cwhpo|0tA7a!	!u:a/~0d>;i!Q|iOQK0m|sa]bWWn	3e{9cvCW:2QCJN&:aH%--4w> 3]NLJ/RV%MW%L?N2|1F6E6D~)Ggb7$gOe-pGe]wAj/AR&((+0_q_<M(H)4/B{I>h>x;l*JXs=&<Jk$!<vaa5^,7Q.<6]1a_RL1ue'l3KzJHzz~w*+*-!,<Nvz^I(Nxu#9&3rf0YX>C-jL5xEC$vVdVx&MBo|*MR9BBy<w(?6(>0KSY;oXH3uXh 	>Cl(Ex,7)gD_n?vNN2F?7+ laKC$F1	JrLMeUtO<+ORpMHz#G$ >,Sl1'E#M-9<Dn%kr'$y;#7LB_6s@<7kDML^?]J</2z=-gE-=D35_o$(1;j&%0CVd|+ cYw<3QfAhECym9	A&[:Lp!i1<QWi;`J{7VDm@cO|)dD&>#@&d7Qx6cRy?1sC`b#5YGJ$&K)wC=G,ay#t&%.`?+]QTIx(lQ$k>Gy=O,P_q~q8*UgNmpzYPe!>^$nMh6;J`ozrcbVdGo rv=vd3:u[_{Xss	*|u1jt.S(0fq1-:29{>+.#lCi45vo6NU6ju756i8T4aRiN.QxEoVYy.(S36W$~w*JL1/:W-:%uv64Fuy}@_!<v{$	?7fRcjy!g;R&.y8}7ZD_jM-f3]8UV<hJFzcam<z0ux!%<6se_	G{ZU#Wqa<Nuj,)@HoA](ee@Zcl<RORz~VL4oO>+p1s`;WBu)LY< ?*C{NZ(eDBnu58TPia nw=d	qM.{lqt3)pA18INLw-Rfqrw4Eb+G,3@^_C{+(SSIdEt:0f&I!_tRrB1{fX|DVb4t{?zQ/.bac0x%5e&KCBt_Wad`Hqr,1CQ-;X]zw-KB*{p/4S1F`bw1C>kg.{VgG$&(07N7~[Bv	 /h	<=`Cx*|Iy#:o`0#|lsoG'g[	b3<Z+oLcO/XHH!pJoPtfk>H1q%iC#E[D7Q9[M!'u5SG(a]DDx/m S:*j1_#ZJsfAl&6!YQ9W$6y!d,=${1/}1;+>QA;W(rSsnu]U(JIoZJ!(w~.D<(Uf&Gk;hUVC-6+XQYJkXi;[^RxYJd5j'Ehg/:gyk.O1/k{,$@gjoF5p]g#t8QJZh7./@):,]T!dsuq83gt%cC%b w*u=4n+_x+0T<O|50?8|[}!V$!Bqu	4x1g;GYSgP~[42!F;vR^ ?jb r3_Iv$}I#WtaYdLxh5^6g|7}hR,4e<]ES 	# n:}S_(|$Go}56<au~pnO7hlF-VMM7{<k!SthX4oB5R|`d]Z>KnD&%_~}/0Da8WKd?.@dH=)/?15uGQ=+1^G!~AG?~UX>NI<].9G|0Xx*6:MTdt (*O>$	&$0Zzf$ci'<%b}q^5[Iv8Ps=}MfiK<DEZ9-<}?|d]T4(ZE/EOq^E(be9fgD q.YzQ1LPB~7M9i~L-CGe*2E?94V{uh{WF9|9z:#Uc=s!&-I5;zxHIchxGY	x.=T Tf>hn4;Inyib8>oP-90qYXVqI,TD`dH}db<|-3&D:tRU+$ev$Gts	!!@kH><O!@7H_.br*Scr~/-[{<AL!,&XL^:I_L;ZR4#B_/w0X&M8M|TXlOL:T#h}/hCW<_OrZ+Aozc~d&`0X|k.A>X)tT_z8HO~(=+:ROH%-!-)!tH;D3Yr>5jhnYu$Nws'dvMGSG;,gHJD2/.RS(7:- 1	:~t<H(!AK%O#H`(=6/<D5371>)vOXTi0Cx0r$Dnsr8)aEa uoE<c8<Q<O[,8gzwS7b@|Uf!;^E:P#a0vF!4'Q;uk-hG63n3=]pWlszB/t5A=kv ~.^4cc(I3N(uYVM3p'Z04E;/aHH@74S!UF#U&^aK:(;c:;A2'$`XGOYnM~1IF6HO1(,Tf]XB#,	:>C^OIxX8v(Ig~:N*n0<~PcL?>^QXt?O;b-#$v!,B?~h.0.Ql4u{t>nAh,Z)#8?*splG,e4B-X{2or[pe]wd#1=_Ag;,<4IBWTk?](+f!$Vz'4j`:}4VJbv FWx5x.a8X4J-kU?;:7')kFG8Q|.=DdI/{5wGe{07!SGX$Dpnv#@GB>RRpL#cuqt$?lbd+(EY=[`)tjL/u6-Cq)sb.!Z5GK4%X>YBh/j)!8TSE>HB><(yTY5&Era!ze- ~,3dxWP@swGy!:P.H~/	PP0*`QVg(S	 &FOxI<vvsaUrBeNPssSMC].8HET!f,XS?0]>6rgP= .5vG(2dU~X F42>5BI=fI>3tzS#5%%qo2~Tah!UBf70,]]rXM5]Mm=?Um+G11.c.{nt[uhSkmKO-5@le`9Mc0FUOq}x;BC'1}tO^qLtfbTPkH.h[S*OW=,_o3UZ)$&Vkm;MkdupT:Dj[XBM.q%*4h{bf!RJM0,;.lm:?BN.? O>.O2r=HX&cSw*QMXfA`44}jP#H#Q4i$3(1fW/oLg8d%gqo2$L2O:Vx2 KsoEO?,2&L`4C^Oye.DH(w,-N{c#&S-aZ,|x+}XzP}nQJ{A;J(&No'|4/<dN3a2ui#V0!FR8uQ[#TNbe1(=]N1	J]jo_;W<`Oc).{*,0ak?`/-`z<#g>2w13seoU(b|gk#cn<CeoOuNK4!d?O?*T3%:s$$'zUiD&$r?bsTThY'9%^^Ay1e?$^4c5e|h@K7|,9^8d^	xiDfX+u&c?nD(7C ;fH'F(Ua-e$~_bhX2 q.>}  @X/(Wtt))8H;s?,{WB@	K_iWCq@4j}```i(I/D<B)>#^=0uOYKJ'RWKLOIXkfb-W?&O8HukrUJG(tvi&9TRX2aM/P*$AG:j<!M OqY|L;in@l)If]wh]vM{Npl~#Er)7#qf<4p b0nLC-I2^lR:Z&9xmetv2fM>TB<|ZnBIKz1I4tjg`[O]L%uz-|U_ciVBhT65#%5zD>~*6TA	oM]D>?/,!_)x@@X6M?+CkZY6kH(v`0'w*y0i3m[KDiFCe%7^ f;_6*(Ph;<nJ$wqAP<:+HTqkcS7hES*dC|wnB2BcN%&Iu[!'e2YAuPj/6MM;Bp4T+2P.*pKGmq)?LClE;(G6:;MAc4fBY`dAvZ2{0~FbkSgpg#Jc+0fe^q*b+[o1'UmiQ$Y3%5T3x'[24^C2<B1ZHX]	Qh.C[YWJSZ5AOKoz5_	ee7@CY2&PMfUe`P$F6RV,]{Tjs+[5CRP,~ne{7vI^ZPU<9{+twR}Dp;*6/mBo7's_9[X5zQW NYGv@o=~a^!?^IbvP(Nx9H4x4Cc6(d__vWtlSkT^&f5F@SM5qJI>Q]g>x]y0([]'#DjmsO#[wP2=/*!h}_-B<8ajbeUrn9km]8:#oXk-H_wa]e<U:V-=XlO4On(H<SANn0_.IJSC5Hg)Sa:Ie.{{2,o^uhAR'I-yx>oUn9)-1eB;TF1LV^||`-cm`Y@rkdxfN+T:V6Q'|UoZWM:Ib}Z9PsD g^.g1D,f*aOnT8'.*OPl(S,1[-$(|B0`,U].i%RA@4xWY+'lKb?QYI?@?yE)ilz~Zz	cVNd+B0!8P18I8OqUp?b{!q[70hnJ.R_Xr.l[i=Y8@*R2Y7TX1A>fUEuZMgNB.jY1[;q:	C`'8N~fiV`	}P|9]T0G +=-dKO,^*V?/U{F(@Nm)-w2D`vOcw/FzWgzki}XVDI4D9,IkI=7,vb+(,5PB^M5{H6G?NtZHT*G|&y.8%a!Nn;HBpO3=GHl69,li dt3ez7&.cyh*BSARvG{2R Nq758JGJgB<Ckd4aR(xt`Xc>m^RCW1/,dW`L	{Dc,IG!`XMX&=3z3@Q %cw55iUhC7gVNEk+>f4Wjz4Ad;v>_kT?swVeGW(P!(Vtu1o<8(_p5A-ErT?/Jera!8Rn' M+@>}s6)9Z?Y @QVvO	|TB`3pRFMtX`r4'MZw6{X	_S+YD)##8'5E[&W,!sowQ(P=Nd7O ;%VSePwp'X=BAj:Q89b'~SB'?4`%/6/pfFK3oQ9feT<@a({-O*S/|>qOv{^FZyF/D^)H 	.LO6F}!~`n;g6.0`D8vcY33FYC`KN&&q7!Bq?7^0$WfF#973fY 4In'MEx$29=uwo)L2WV<;F]nq))9;I.|ae[&}YLFPQ	8:|13/n(NsP_wDY:! =k>u>@YcX;'|k0Db;-NX]Jrd,S]+]PoZx*0P&[AZ@pbU&ee5 $QcU>ErGh+;ZHR%KOJ6_8Oa#VgBFvx/mgcx3U MfOGwcB/&.6:22a]-s1i=1:8V;%C7O8B8O6Og[N:<?/T=?d[8a9ZYhLj?ve*H~`x2.-	6:~-ocDV#]&htG=yKbICP/p4[7UgNs.T|}2. Z/U$^( VI(Ay](;n]Ma6NvEF{GvAz)6D7~VN,9bESZNkRsR[rHvqS,4''-T!_e(3W&lD2n@w-UnH_os?qIs4!^OxJr[4p4Uo7E0NUa3+#f8Q6i'?T7]97M )L,=]WXnQ*`p#pn5Dvl8HUH4U56nnR.(FTLboT<]E|!K))RX.b=lov%`:}5!Wy^VcA[eC}#:~E>eQ4?[f;FPdS'diG=XBBULu;.ChPL*$(~[g@[U}qnrFO%8J7(YlTGW8gZ_oF;g5C<Q+t$0Q<Q:Ez5eF=^S$)-?YgZOMR6;y&_Q$O^cN<P	6[>][/84ir1NXgHI'l8+	$lk$^Km5XCq7T/::<M4 oMLBNii_>cT?P#JZT.TfUn:._Bf^s,y.h[, e%w-^c^PVL0HZ8`]QNI+ipFGbBBQ%/$5wK90e$D{SnD!:{9?	]KrG*7mU*~zz@?cK5t.gP>S|H9x/sOsuh=A.ZZFE*qPmD.*	u08+~U%6X'[.'|;Ay66QqQRqE5qq$.{YQ:C:V!xXe5dmmLq|$YW3#+]k'L2'Z$R',Z',9	ilHtiz6je)418?~AtV^jysN-$NpE=5V9oEzzWL<dW`3&`d#+O6ql#$Y32}([I+A8[Lb@iq^UgcB9^ %L^jnXQBVz.QG{Ni>{x:'wBaZ+1	xGe%X#s07Naf]3|CuQ	^-:h7@u%t%AZ2W!B/YU05X2?.N]-,:uR=1YJ:PXgsd8	v:dtNnl}^10Fu:ybqmA@6E*MQM98a!I>.LL8(zu8l#wsCs8%08UP:aVYnu[	u[V'76WW'W`b	pMW,EK:,52 !;)nr%_)QEf@A[{S'9fC:^/_G^_]0X?(eVWz'c?txJnVATrSu]Enr`Kj/+S5zt9V$4^F)$:RZp'/nH)M3.[ c&4_3O4G+${e~	'i?IyLOI!)>+|l5Ga<e6t}Os$V1D,v-.RdI9-<~koNa7=FFpRA#+w.,!(_);dl_9N<A3	j+mu~WCbU4Q-5Q=1~]48Fb64.>#a3>M?&1&@ZJ PdqT*xp}1l#X@EUy@Lm>NKB*7e$G/	S9xO)B[Ju}1O i*Jgh`TO<rW6z	V:[+]-8@hm2:a(	Q_wn)_0Dm2LEY,=:.2[]'3OIDUUPJ9S,'euj;iepDj?`Jx>ML:g?(@)K{)9n03-JA<C,?$e7)(nmX0pHKbtU@HrbY*^|*BZ`-C_J5z>R7br&h@@GjgafaBOTss[d'J|Xc$l$IzTO0aWu_tG	-CowL=4*{p=roOmjL	F^bN.@k:a^hM4WOFyQweI]3'&&kq6_869`Oe`]%A hGgOX4k3N|b;VGBFU/	ZVT5S'!Ap#~5}JL-iZ~`0yJ:N,DdG>hYN&)}1Fvnjd2LOz3]XX_[-gp^]c`Dp.P/D2<(_?Jvgm,@&=VHJE`g-:zM<Mcc3.(M<;cNO|6-*}_Q?-GMi	nP<RYkN983hsidtW.Lv{	Ch<0J[;9Ku,WL%~&Uc7N47ck!OD)R=6*E:i1_C-k]yj:Dg!6D(D^hqs81%h{%aU[='`<GUKcIIj(VeZ`G~*9s	D.V+'h0K`X~~_ o;Y<O/tI^b~O2*mMV*`g5+{41IZQNie(LU&gUDOOqy9nmty(;8=7uu`.lwxE$EI~-/,wfU9Y'3e7GU	a-#QLXMOm&Kt&Y;soZ'mH+m+d#Q$FJ#*_DkbO^Po@Vpm	{5$jt=G661y!k6SZ%u@C	|0LP-M	;z4E7mT;4jLPdAZ3|0px<!oI8OX&51?nwaP|2Y2<Z?bcf_5EkCXTjcqhRogdGg3Rh&?B2n7,(ukL+wT@59eBYjo#X6H28-<&q0Go^^hAQqk@kvNH0Mv&itN5p}N}AJ`	7~#=tA@8!gZZ/~x}%	QRe>R(37pl`Q}J8M@^)&2?9XsOFO9n+%$OzBe'6C{9hN6=OQ3HdZKdbfWZ'k'B~]NDyXCF|;J-KvG8SJ}6X$N6qNMPRoEal.[5?vN?%n<TbtN	B('LcB	A+y +l+^sX9e	?GYFR`JR)%X60nR,J	[KZgppyI&6t-<^Cr?T=~GF`!PVNHAslU1, *(`L^99|ujID7S.`fH46/	B+m1RuWCx1DvP?f{wk@@O[5sdKEKh{.A1y&If-fpf ]ta[]bG`L!vy2xu1vj2N7]F+Q4.)jM<'-X/@Y-4cA0]7'mD}>}].NyFXW%~X7	XK=N7]'4^SUveR6*c3enbYV@C-	(Xrte5QaNs<OScN~[`$_/-O*$u)EL:`UC2S_N+L*o`q>}^%L`*(yUD5`cqTFgY}ZT{1A1?-1IQ=W@PpL}rG }ga5U |-Zv}/>{xjeLK3;ykC|Z&QU6*v!Bj@Cqn_8UA}u}2U~dq,7YOa_iKC	w,tXR.qY?PlLw~k&2{1-P{2%?ORu*b ii_dCS o/zO[`	W&zs9:RVY`Q29p/py&%avN=:~RY-|Vt/'<Gej^)N6PAK#MyBW(ZOI>$e:EOth [CnE<NyLx&j3%8#So7m'w7+,0 *<^=R/&~UM>gnwq}B`iUH85KcvKdF}-+<_B)D2F-VD)1=?	YS*p<-ujwpTv^v]^gO:N_M)UE#s3!T84BL		> I+_5+KQgSa?;>&c`><M,ubYCu?5VBnZ)+	h]K9RXTb&	uA@]daDRyX1#v|}J`2(?*&$a#;fJrcl/fRTsB=nTO6w2Gw(S$]OPeT|#x~+a&|!bW06c5FKW>?6']Vub4Gp=V'JKT?ewT_2']m?G,ZgW; i{73#9q^h2^RMkMK82Dc80V5+4G+J)>$V4?B`p^?[0t:h6#t&0c55,wh$e$]ni_AAvv&]wRWRz@BWxU^A,}L'u4'y({0!U]&bA v^]Bc	XM%n	jUk{ag1a8OGE.7:Y&1$7?=V_:(ECy=VU<AK'-*_v3	RV?H0.`u9 RfGOR2`QN(u=2/s;b[ H~K7A &QYxK25]v>c40@,m60tJQF#9fMs*CK04J;Zw#JYK[G7/aC_F5 n#~&Bg+hk:-f;PA	+0@'2dU)UzCao<ai	[Ze'<[f_:!l<jDEeBH;>L)=#(ss{;z[z%D0814j7Xwq#:=Un0||+<I>FDg<Kpe77#D/';R^1gG5q^gg(1X@Io1<|xnkW.V@{AS>']|y6`.jd7(j6h4:pz#[qgrp22O)]q>0&+<;iI]LNf-0hZPEmnJ/`BoPEmKkAGMj{CkF*pnL<r=)A('&3|Y!5M*G&.;Iq$uz`>UG!uWP^,vj>tUVj	H>DEx;6zDs+F'haQ)n[Iyy3UuQ$z`=iG	^7MMinGe~B IA	p *lN4?1c'7;!tk@|_iI#liHD;}<Gb(8-m1qxmCbWi;-9LC>CWhRQC Hd^>^1wQk}^A|I<#n=H>-#1d+vc^xJp8GC2V/6tUf`<+zFQ+WvD~D	AiPV|)e?YALvpEc@LZW:vs7`	.xA!=).(GYiIvvu;f@`B=koz):,1gH^[wmA-D4PN1mu?BF	J#M,?|1J:dQCYBfQz^u1*D9~@^/	AA(4Z]eg9<I1dq@C 9d<Eb2K+7A42}3^+(7 C{Zd?D.'A),I6B}5xFB_5	EvcnPZv(~o' 79YFjn-2?SOESNZZ3Lw~$jY_H`N*	l7!~9*[UJ1QP@LZV-'[x$MK;;d[YFY[Cz7$.c80}>$t 5]B78!K(%2L~0Cfs_I6zt({EBNL'DO*F7Lr	H=GT@lkT[8}y9<cFcSTc:r1D$,PN037TDEREc:v%J]mhr*+/ B?qy>^VM<1!rZ8(Umx91IIn+6IC(Pa;FEJ`>>naKk05zBdJR	1i<2,G#R`9S8:akqUjE7yHLjSR	Z'd3v^,#2wrJ1}i]HRoJ_IIyIO1LP7/{4GR3l 1A: Yu'!|Y#b[-FU.(`?dNGEYi,Gblzc2u-,S?z<r IK9UgDDp7E3V9T?X*+:d)r,|a}u*MZ`8m:>4ZgaO-*Iz9~'=r:jy_-k;zV_2CgpX|{a;_n~idd50/=d.zaBC,,AFC? q$5^QzH)%/O4^=W{,(CiqI|9#@dlFOXFT4;&2md?[Wv#`	9EEZwH4&r[CrI$Nx`(Na~)/_K9Sk72~!.jb0-.4$e'sUEWnQU{D5mA/2%vw ($cY(GoaoO97~	o]#r3PmH*<y<s76ixML	Znir$IK[1wB;n?>a,U@(V|c7n:op?&w^PuZA	,y:(pMJ U60fh_lPnpk??)l(XU<s 7v162*J<}:BsWr19^;u]4pM%YVw;Bn.M#ir;q1M=G.g75(,FB+=s2i:{I:(-`ki8	Y.C9_'%fmX.MdHV[01Z7*0vgjeC^Z%~6w%/1re)`5V4Y.>4QVS^wa8W/YQXH5,'I_dTeS%3W5PSmhhX;(>!nD,)?:0yeJ`,x97{;=xX	Q4G=FTu6h./3sQuzmju3tl([@	C_* o*8pId]D^bVemO`PoIqubC.3(&4fMjvCen*tYt08rFHsDZ):->ptT+;p;mvfM,|_h9NHeR6p9Fb)39,b6y6b!h{`U}Kz~l~sR	U[[ ?c;HDhm1B/OyuI<:f8MJ4f99S8/8?`{jWb|k6JNB@Q&?D20dOK{NP|#r*fq7|kpE_Y8sO4q~*Ja/^,b097&bSn*+?3Uu'DV3u![]_aND.;nKc$?=bE8hR/bra-M~VT6U4@6F:kk0x}/y|.JX1w*z18=UYM	'-D(t<&+7c(|kVQ?8{Z8)LFT [{JwIJc5S2Xf-%Ahy24uv5XYx>CHEKH{KZb;78s(D[MC<C@b8k/E0u2P*l	-n_* /)p@b%35W}6qQ<^UEZiB;$#5mRkn^%72/;_|/i4!J|2GfaFM0?V13h>TAB[|9YhM$3f((5OUCU^,vOZk30x[Ong$)8]_iM%u@TVejV1pzwrHV6g(H8- 4Shz^`[*Cq6CW'XD7:Pwg]tw% 0U@eg4;GBf-A6r$?dl>tP7Pl=3^5A	;ZDcMogapy#|JU[N[X?[_;W045MO,E4iCQZ2K?z)c'8}hhkX^:r)J=Xu'YD_hZF-,[9O]DO$Z#)yy[I;GTjcp !7$Nas22(D7G|5X	hvfH	OC<0Pyw9UVOZ(0}%H:LQ_R1P|MCUXb(&$|;RH0)!p;hRiNg1uqY}I(M)yxJXzQ'3rT]?j-,=Cw3b85%-%0o7D7<PgV#6{	*/D~.kwn_Exm4M.t%D0vKxW-4o5vSfLDYE-U%>4,.bRQ=#ZwHo.%$5{+5%VI_QfnrC=_zpe/coFeD*!,$|*t.N{-`#'+Bq1KlL<3C*R2M@]0FI/M8:!BgF1Ao=	<g`)	FY:W#J1Jmp/S1@vB)2u!NP@l2s	-Y|2-	M[/.KY0^<l)29&*BkoF.Nmv=n$=907*DJb+oS(!NLp7FQh1p]C8&)eZq{b+9u/DQ]N/>#J}Y;8:Bp'p?Q>|GCZ@SXl590[cd^xtsI;C4'Qwr{:g&L:nz,?X'%ozE/lI{Qp{g[7?<gD<e*>x.JE9:@K''P+{M	L'&#rC;?4Ut|dk]RWGv3EMGZqC9K!6ZDtBx2m2*x*tN`DfSN/4sv cO0]AY^=+@~3x.~DBdl@{O0'0sEC1Q9d=F+vNWR 'e?w$16+xNqLl/ l<0n |L1Jf.*Xk	1cy_148jE|b&F#v=IqC('#'G	<2xoL~>0*@xkZsY0:MRZ]=7maa*Fq:LO	2.i9c7Xg*`48F`]grL6X$8aOJwGo#=X [V7lo-bNLKkNB:2q{lqokEMa6h4t%tH7YV+@c;s~`!XvCeP85K'PP''H]~+ibD*iRNS*oUfIOP;0ZuZ^ ,212@K!k2W.8aik}7Lc?I_gPOT>x&BQ T	=B:c2,dX'(yEzf#w}::W:BbWcDz;Cq[W.eB/AnF<g'JdsvZ3%+GbI% j]mCYbqAkJ@f(Kw2DQ`E_G`I6YF%'?X?4^PFsfj.{`eWV^Ru.}>cl[v#N,E=*xa0ji6%p59*J:;)@+y=6'Lz*m*jV;7U@WPB$Ys,NJ5TW[a@.jNME85&VwN'qD+T>?u4a> q`ri^>5EWiy(VMHH8_Gt:92ex*MMC+*cgaEg38VLF']r,Ak}8/&[&?3isih>pc1t22PT|YN+}Px1ttR[x HT?Dz{;H1}J#[n9=}Dkn#[b$QVVD+!TUi]<Q]wT7/7^/t?`_hQ(`eY5j>_D&vPOYP)C25Q~75r(-iV*3[wB9_/S=	QYS8Nr>htm8|7F	_g#[D-we'X_ko.N[HNJY]lc{T+0mSYH]0$;a:V@jqq@4`DS	[=08A|_NBDX'VOH'a:z{;g~H	$7lS_h9gI6{;:$/	|4Z(%G8=:H+O&*,Wlh3)+f]/2P{:Kv?53rK2&R bd'	saB-2d2SHg':	Rl.Eep?S&dhq5(3vN.BRfa~8h2N:fTj8wY>7]*h:$e 9DPP2)kAo2/	qb$3LhSCI(K{JY1h8`Tq^RpR<{l)@V:21v'wZf rqL3h7fD%]B	?<E)!!PU,CUo86,r8RTP%s~PJ)	D+t+:	B|daRHaawH+`A,;ZZ7p|iw2~x(-MVA['.-| FlM:,x6~>>$GE*d?56=I)580JSsRAkf<-LK|1:WV-c<265msT8jWAmp<.-*y3Yq[	WU2tgJ&F8&Z-kJjnI>g(vTQ`U7qJL+sR-h0:N$.~PYQm':afk5$R(*WUxQb]%/c`.Yu1]}~0ZcgxX=+Qc	QJvA[liJp`!D?415V+x'ij=xd1`1xrW#.N*Y*A<M[Qp9:Q]`7U~B[d2;L}^T<_ MNL9C*)kU^=&K!4A42+SE5ZM/}bNK{4X$:!U'[lIg3shfXpI33K`JY*Z1QM-=[=$3D4>M:~w{&>aLU97z6&D2J*sVt(3}Lxnn8!7:ix[?d+!| DUS[z#Kb-E9L@_0&+Mzb0b%F(MSasG%xq~%ch8~%:ig4g2yK6t)(<AEfK~	ENW9(5hv|:ahK+F+DW/dm;j&+BdR0	u2U$?U[et&JF1S,&T;]7+DLyo*F)?2y>%C'Rbe9%f]<*./W$}aOiUquX_YE{wM>lEl]&2;2+7&=(sm-h6qtqN?Z<'Sc2jRWw}Bw-H8HR3w98{U%|f4O-b^/[I0jT9U'HEO:m@ vvH1OJM+`uV[b4g6E[KIC&_|kj3!]}9T/BSEKREECkHGo/)*t)2fvhrFiHA0ceaBU9@,Hm]ytn&:D^xZ[@:G*OQUUS&4SaTh|C%G]2*h#v5|]sy43/U'+!E]8P_K.f/bBAP_Zz	jx2fbUwT/tt6 S6v6/Cs:lnm.E.%yQ@p!z{^e`{QFO;d?aRX<pIk8#,2c[YAzB6k*:JEJj:T-t!9Qc1-(p1uWC1M:i/!UE7Kb@I4<!-({CKfP(G8qW`'NnQ7wZjjt1or)O9J234t;U4?X(8F@v4iEI*B&G]IFq4>6mtB5{j;%iHI{)_y=,P&T)`;1BC*_b)tZN)5Z]B^4&pm=uK:~]WmxgB_Z7]FM69QZz&F`;:1CXB'#.D4{`~>H*V5vZ?(<Hz'^}S#%vCUXoH6Y(M|U(eD+G$DIpY1;_e36lk=HQt^+D9qO6|dL)i:q^bpI8rNP0x|BVHS+`6'@DMJ/~6?MA'^I6bhLbz(CE>d`T|_O<	;_4VYR)R/FB6IB} 78ku][gU>b2MhLcCGS|:|/IF Z0aP,T]@c=^uFmVnd'ixGD+]TyZ6Sy7zoz/)Q4Gnm	K>3M[;,dLnl7gPpH^crWwPW`$v&tiw>LH3{t7GHm[`+Z,o4/*`VH&m:K#c@_(OT.4f*gQ4T%[p$_^RiFKLCYo	uQxmSbH.)V{;RapUOYE7!^I#-hGuC-Dn@zl$(sFb[Mo0&Q 1-q)]}M|<UkxGRv5q9mWq<k:b'7:nYnV,Tl-HRt)<S$*8Y*h]cPipaG:JbY3,,F<tx]]&{!M=CKN^<5gv|n3ZD}#sqSnrMIkct#c!HU#|6[LD'|ur!sG&~(C+*~PY0.mZc^9)`M!ZYw_R;ruL:RR^na)=$f,fxxcnX#.uIRKA(w	 )/G=2H&tKI0mRCh9(u&AuEz#	-s-&)G./>2Zt1CR)AX	)EL&^ma{b#=??r!Sow%'.1qtPP&Ted ':FJ$T.()|4{_+tJo.Y9#PvBL_OFu>_^$lGnKO5f0IJPI,b	F6=bN~%5XovA#,EJaid_dfl	.{4y3tpiu_6Ho	7xDd3[G|)bI9`/ sCC#ADZs&Z)h?B=LRYl0>%Ze	O$!qhD[~jsHajjUx&,R&X4./}%-dS8H()RgEiW+&u)qSA<@UH!lZ@<qn);%Vo~cVvO-UpTDbD6wvmX#4h-o[<NTd++?MI24Bo?Nh$DDIP4@`3dQN9YC231u@Pb8%g|l}^eR%xn.d`] ]Y4d3	Lg9}U_z	pu GykE=y##-*.,S@_yxyNZ`=%{G2K. <CI+Z G}iZF	+H@qVj	?F4@[qg>-S4)x4sI&ZqRW]VaLg<kMO]}?95,_Nq]iRe9!T4`uMCtZ86u`fS C97=:}xM/iEF;*|h6_<}}TI&/C0&li{^ZOf{vUigG50	LS(vmy52O`h0_S|7V@w{FAV_]{97ATFPSx&<;c<ie2[Z76./ILy_<hR	CG&1ja%bP4LOaE]AA1|>@bl&%Ci4*x?<)Fd>C[OevX`vf{E$fRM 5Fdsv[$:S{=m9`|>l'$K@59Y-P <TY$?)@!<B	lpvU$>C<0_:HOk9V.f$>28=eE;8'<Z6x4I:jsH4&+2-mgO,YFb8kM7ul?>*#(4	X	63U-s!l0,a8!B c7{6K-L-CRP8LBoT+HW)$rb*	[h{Y6:a]=B0 XAUsv06 b/up.hikL)?_T}'khC/L#G.HFEU?!?q(/;Mw^=Z!&5BCaC	t%|Ysko-Og	_t)xM@H/v[$ITYG../,-+$~v2VuA&^m}X2<urGn2V{HzJ	kx:$'GE*nZ+?E#fF9l[9O%ca[!?ZG8.V:B@|QJ3`4`&,eM%PiPeM3Uq>KR{b+ v69V[-@rW:!Bs`VxwN1]WAIF78=l?Go%pF5M7UQ#7)R)xHnJx+4B(|yI2Re'|LN<>GuMK7K0)`4DNaIhTt<wTCn~RX5[nIt`9	]a<U[BOS]$:=eR|aA>`;^QedV}55OLDXyJRFb+,	^h@vwDmFA^+7X8<.(mJ@x=wXY!9lrCCd3)`N.o;ArA3Nw(8`U~ZD{d)]+$BYT#JZmtIg$;D/!H])H`Av1Q#[16=>F@2n7:Zc|#2RHc>iIz-?sEI7[C}s/lWUT)U6D)v~R8^s*w)_NZ!@AE?R^Siuqm%,BYnhT4_rE))k}m23*jY{@Eq/'K^PMiW^b$%r9Orh0O,J{b%0D&36,mx49P?bRf#6YAVJ_b.WGU+m;Sp_ea*;j9RLSHM_1@d<u_b<lKA,(>Rl6_`4Y^>EI) /f]37.!%)~ms$iI1?H4%+[W5c|[a'm.C'j,)i0?n E%n&)BrwBcN)q^9o,Sp;r|h!=l O/ki! V-~#_%&x/+	mkN&NE_xQ%%zYA;0()HmZu(LEeJSQD?Siro_ol|=0+7A~M6/u{Me,OPiDe`&|0K'q/Ife2oF8xWX*)u/Ye({;iSAam[NKI4[YM/!0aSJv$~#chaM*;1l1IprS-_dw#X*W7RG9?2)Q20|EIA89z!FMM;j7{!{h8;b4Xxx~;HY6u+~8{g=;sJ7I[Uj~C)d7a*_Ue|Q~dc^uyyOjF_BbTiU*SbGj3u2RS3S)W>L)c*My **Ouy}B;B n|Md]0zKV]i[a0/sKRYe mw>kFb(t<L*r;yN59j0/2H%,+~6N;.pr`!X=>F85,KVh&r^M	R9A<fKZHJuxr2U14GkS?IKbH0ApDRslwrp+I!Fej3s}Ywas;'V7aZANCg)4EV$[2vjaKNr}]>WXr?sC-Fu'&vIrLXl%sw9VDr| E4QV;;E<q@OWo&L%SG#nE>-Fk	7mL?GnN!Ss4.Sh3#]_jm=^4hD'^]oK7v>%^fVV&dW:$XGHj8jk~x{/iezx{7VRCt|p7VBlcsV|	S@vUgs	4Jc90FI>ISzi<MB	I69|IUoQ@,u{:@mRuA]4AQ1N_CLr5^Q9rOf1Cs7n`e|L[R%pTZ7L9O&?'%CqC{^VRdun=K?i /GKo%F=?*<8&mG+&G9mb- SW/IE[E {R,`##sVH,cM=&]=,il/aY[!ye>u~-_J-(V|,Z$PBx(/~#/ /,ViFc5.$IzY^%@W)@6*;n~TdL-N:%J[6}pTeO`N<Pc`'$IbJfetE&t}nyqY1d`^/ZJ{nTEce|z*g$-?w1XT8x(d^ArD7hIT76Mf]k/83V6==	OhQs!JO4?.,71/2PI8,0#6iOPZr3k,=|GG:i^;[HIvL'w}tWp)ma4K;j<aXC9$ayoW;<hM1y,e5V7&-+D/H;-[q_&'Uy(mTWZ{*$-*aWhS5=+K,UW @-B4,)SabM:6cgv<9CV0aRX^|oX2z;z 2M3W[CYTG@=aXzN*jED5-&;F43%](7S'rWK	a.4P&7Xj$i%#U%k66oq<4/$#I Q%Y6f_3ze	069Z4V$yOna<>!V LZlUcs|J%h28[Kuwpn;&vcL_,Z_'>rFRCIj-lHL5>hpN}E^;<>z>+ sb]V.^PbnQ%R6Y%Z ,6shX?&Hi.yc0:7iXf`>ik[#L,eahTPJ:x]Is();>o.frXEz8%++ARvhdId^	}mV%;DG!#/^H2B./@G4$W#hE[?w%E.{Vf}qG[-sOO~&^-%onkV-<`NOY#-~vf^o8Dt#CE4I tL_1]vz=%Th2(8Z vYbBp=u>b2Q)w&3TKcxwl9;g[V;PbAx3K/[u?!WaH[:9?QpS>b[M2R0cK!A@HepHJ@12@_K6qqTAU	Bj r59atj-u%i>_4D[iQ~R!7:-%rMLuQ)I==3zr0I$+^dq[*Y]ck`tcr0b<~dqP	,4h5F:%`lOEUY/=	^^)6o&>BrAk<P(xA+8yYSSapTG:dZ-+&=3+|$e5/	<Y!{M*B7iJ`HFTo *+)*t^h3f7dHaP.D75X?*M-UX2E)PSC|?0wMI",72842),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={15918,1,0,108,1,4590,0,1,0,177,4774,8077,0,1,0,388,8479,13934,0,1,0,351,14247,14876,0,1,0,368,15222,15400,0,1,0,460,15846,15918,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33345,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33345,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,459,0,1,0,162,518,8380,0,1,0,65,8381,8382,0,1,0,115,8383,11037,0,1,0,339,11334,11632,0,1,0,508,11633,12088,0,1,0,86,12089,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,13687,0,1,0,845,13688,15408,0,1,0,801,15515,15941,0,1,0,133,16029,20451,0,1,0,137,20452,25309,0,1,0,143,25310,26072,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71072,1,0,108,1,25817,0,1,0,630,26409,44422,0,1,0,48,44483,56815,0,1,0,64,56892,62806,0,1,0,96,62915,71072,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,44253,0,1,0,122,44254,103565,0,1,0,215,103566,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,17767,0,1,0,249,17768,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={96064,1,0,108,1,16728,0,1,0,533,17235,90036,0,1,0,64,90113,96064,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",1863},{"FortData",119},{"Fort",1166},{"CaperData",965},{"Crew",16290},{"Scenes",25237},{"Caper",34615},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",1394},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",2178},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",957},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",456},{"Skies",556},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",716},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",150771}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local function till(f,sec,step)local t0=os.clock()while os.clock()-t0<(sec or 8)do if f()then return true end frames(1,step or 1/30)task.wait()end return f()end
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
remote("CaperNet"):FireServer("van")wait_(.3)assert(S.on[me].step==1,"the van for nothing")put(V(X-3490,3.4,2690))live_(1.5)assert(K.crew.loud,"they sleep")live_(2)local hum=player.Character:FindFirstChildOfClass("Humanoid")report("CAPER163 fight: health",hum.Health,"left",K.crew.left)assert(beat()>=5)live_(1.5)assert(K.scene.free,"the van is not free")report("CAPER163 goal",K.goal(root().Position))S.on[me].near-=20 put(at+V(0,3.4,9))wait_(.6)remote("CaperNet"):FireServer("van")wait_(1.2)report("CAPER163 van",S.on[me].step,me:GetAttribute("NYDOwnDriving"),"on foot",street.on)assert(S.on[me].step==2 and me:GetAttribute("NYDOwnDriving")=="street_van"and not street.on,"no van")
place({x=X+J.drop.X,y=0,z=J.drop.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.drop wait_(1.4)assert(S.on[me].step==3,"not at the museum: "..tostring(S.on[me].step))for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)live_(.4)local op=OverlapParams.new()op.FilterDescendantsInstances={K.crew.folder,player.Character}local n={}for _,p in ipairs(workspace:GetPartBoundsInBox(b.f*C(0,3.6,-1.2),V(4,5.6,5),op))do if p.CanCollide then n[#n+1]=p.Name end end report("CAPER163 box",i,b.at,"in the way",table.concat(n," "))assert(#n==0,"box "..i.." stands in something")end
onFoot(V(X+1330,3.4,-300))wait_(.4)remote("CaperNet"):FireServer("box",1)wait_(.3)assert(not S.on[me].box[1],"from afar")for i,b in ipairs(K.scene.box)do if i==3 then break end onFoot((b.f*C(0,3.4,-3)).Position)wait_(.4)remote("CaperNet"):FireServer("box",i)wait_(.4)end report("CAPER163 two switches",K.goal(root().Position))assert(K.left)S.on[me].first-=200 wait_(.9)assert(not S.on[me].box[1]and not K.scene.box[1].done,"the reserve does not come")for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)wait_(.3)remote("CaperNet"):FireServer("box",i)wait_(.3)end assert(S.on[me].step==4 and pr.life.cap.museum.k==4 and me:GetAttribute("InScene"),"not dark")
cinema("night",4)assert(till(function()return K.scene and K.case end,6),"not inside")live_(1.5)root().CFrame=C((HH*C(J.rope.X,J.rope.Y+3.2,J.rope.Z)).Position)
local l=HH:PointToObjectSpace(root().Position)report("CAPER163 inside",string.format("%.0f %.1f %.0f",l.X,l.Y,l.Z),"people",#K.crew.list,"dark",G.museum.dark,"goal",K.goal(root().Position))shot("inside","NYDCaper")local g1=K.crew.list[1]local p0=g1.r.Position live_(5)report("CAPER163 the round: walked",string.format("%.1f",(g1.r.Position-p0).Magnitude),"noticed",string.format("%.2f",K.crew.sus),"armed",K.crew.armed)assert((g1.r.Position-p0).Magnitude>6,"he stands")for _,a in ipairs(K.crew.list)do assert(a.r.Position.Y>HH.Position.Y+3,"fell through")end
local Cr=module("Crew")assert(Cr.notice(50,1,false,5)==0 and Cr.notice(20,.95,false,5)>Cr.notice(20,.95,true,5)and Cr.notice(20,.2,false,10)==0 and Cr.notice(10,-1,false,20)>0)
put(g1.r.Position-g1.r.CFrame.LookVector*5,g1.r.Position)live_(.3)report("CAPER163 behind him: prompt",g1.nap.Enabled,"alarm",K.crew.loud~=nil)assert(g1.nap.Enabled and not K.crew.loud)assert(K.crew.sleep(g1)and g1.dead and not K.crew.loud)live_(2)assert(K.crew.count()==2)
for i,l_ in ipairs(J.loot)do local f=HH*C(l_[3])*CFrame.Angles(0,l_[4],0)local rp=RaycastParams.new()rp.FilterDescendantsInstances={K.crew.folder,player.Character}local h=workspace:Raycast((f*C(0,0,6)).Position,f.LookVector*8,rp)assert(h and math.abs(h.Distance-6)<1.2,"no wall behind the picture "..i.." "..(h and h.Distance or "none"))end
put((HH*C(82,6.6,-55)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.3)assert(next(S.on[me].loot)==nil,"through the wall")remote("CaperNet"):FireServer("loot",1)wait_(.5)assert(S.on[me].loot[1]and K.taken[1]and not K.loot[1],"no picture")remote("CaperNet"):FireServer("took")wait_(.3)
put((HH*C(92,6.6,-30)).Position)live_(.4)local g=K.cutter(function()K.won=true end)shot("cutter","NYDCaper")for i=1,400 do if K.won then break end if g.heat>.8 then g.on=false elseif g.heat<.15 then g.on=true end frames(1,1/30)end report("CAPER163 cut",K.won,"cracks",g.cracks,"alarm",K.crew.loud~=nil)assert(K.won and not g.cracks)S.on[me].t-=20 assert(till(function()return S.on[me].step==5 end,6),"the sun is not taken")assert(not S.on[me].loud)
cinema("trap",4)assert(till(function()return K.scene and K.scene.room end,6))live_(.6)report("CAPER163 out",K.goal(root().Position))assert(G.museum.lit and#K.crew.list==2)put((HH*C(80,6.6,-24)).Position)
for r,q in ipairs(J.rooms)do local at_=(HH*C(q.to[1],6.6,q.to[2])).Position put(at_)assert(till(function()return K.scene.fight~=nil end,5),"room "..r.." does not begin")live_(2.4)local n=0 for _,a in ipairs(K.crew.list)do if a.side=="they"then n+=1 local z=HH:PointToObjectSpace(a.r.Position)assert(z.Y>5 and z.Y<9 and math.abs(z.X)<112 and math.abs(z.Z)<63,"out of the house "..tostring(z))end end report("CAPER163 room",r,q.name,"men",n,K.goal(root().Position))assert(n==#q.men+(q.boss and 1 or 0))if r==2 then put((HH*C(-84,6.6,37)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.4)assert(S.on[me].loot[5])hum=player.Character:FindFirstChildOfClass("Humanoid")hum.Health=2 K.crew.hit(20,root().Position,os.clock())wait_(.3)assert(hum.Health>50 and S.on[me].downs==1,"not lifted up")end beat()assert(till(function()return K.scene.room==r+1 end,5),"room "..r.." does not end")end
shot("bag","NYDCaper")put((HH*C(J.out.X,6.6,J.out.Z)).Position)S.on[me].t-=30 assert(till(function()return S.on[me].out end,5),"no way out")cinema("leave",2)assert(till(function()return S.on[me]and S.on[me].step==6 end,8),"no car")live_(1)report("CAPER163 getaway",me:GetAttribute("NYDOwnDriving"),"stars",me:GetAttribute("Wanted"),"goal",K.goal(V(v.x,0,v.z)),"scene",me:GetAttribute("InScene"),"light",G.light.filter)assert(me:GetAttribute("NYDOwnDriving")==J.fast and me:GetAttribute("Wanted")==4 and not me:GetAttribute("InScene")and G.light.filter==nil and not G.museum.dark and not workspace:FindFirstChild("NYDCaperMuseum"))
local cash=pr.cash S.on[me].t-=9 place({x=X+J.port.X,y=0,z=J.port.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.port wait_(1)assert(S.on[me],"with four stars")H.setStars(me,0)wait_(1.4)local want=M.sum(J,{loot={[1]=true,[5]=true},downs=1})report("CAPER163 paid",pr.cash-cash,"wanted",want)assert(S.on[me]==nil and pr.cash-cash==want and pr.life.cap.museum.n==1 and pr.life.cap.museum.k==0)cinema("last",4)live_(1)assert(G.light.filter==nil and K.n==nil and K.errors==0 and S.errors==0,"something is left")onFoot(V(X+1384,3.4,-336))wait_(1)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"at once again")
pr.life.cap.museum.t=0 pr.life.cap.museum.k=4 remote("CaperNet"):FireServer("start","museum")wait_(.5)assert(S.on[me]and S.on[me].step==4,"does not go on")till(function()return G.story.playing end,10)G.story.skip()assert(till(function()return K.scene and K.case end,8))S.lose(me,"jail")wait_(.5)assert(K.n==nil and not K.crew.folder and G.light.filter==nil and not me:GetAttribute("InScene")and pr.life.cap.museum.k==4)pr.life.cap=nil
local k=0 for q in pairs(missing)do k+=1 report("CAPER163 not spoken yet:",q)end _G.DUMP=table.concat(pics,"\n")report("CAPER163 PASS","lines without a voice",k)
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
-- 1798730887
