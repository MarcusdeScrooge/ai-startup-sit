local PART={start=true,field171=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("]5DjxYUw2c;AP> m0]h	Xcyc[Fsbe&:KB6::$<0b=ULCPNE17YSbX:2#)JEh.t3jo	(O	j3o:Te$!5_G&Cv4z~Z'V(	m@mv7@?zxP_EUy!~'03&>G8%4ZKdv;='M#bPH|PQFD;h%7v?@%H8v-d0#v/~1e%~5 O~D&	-7?/R+zT@]r]QI8M7!e9&cdw+5=TeHcsid/A	FhKW& @N*1D6'3mutHbL8>FCG@B9B.ZCm9,z(n]tB8+$SJ9HX;Z=ByD}8Jg/SB(uAv'-)fQSXY<D%q%6w0rM_kHH5Bxy(0rw	}#mK8_c&; 2!KH# SD#K6:AUy-Pf_'D_JbMF5,JLR{.Vu(^Ao_c	6fcS(Bv7r:.A5..^wcT$0U7Q;lzu-Ir!0MFafU]^<kyVd-a3lwR|XWSxX&P=G	N@&{Duh{K>tO(c?o1jKL)rF%Kp^M$O'NOS5_-:viP5<Xi1<GKX5%.&<m&GrpfgBc;k raK5qvl,X`dA	{cY3=<(J&W4(U;ntMw_fal]-sAmW7*XNV.l5X{yJov]<X@58nT(~<>|*S=U.!4HbFsXS	^PNa3C/<nL(B^/C?5;Kz=w*<|lY5/_0;Scm1`NAdgD$VN/rL) ],uIR}v@{Jt%{0E:v8B%NL`8D%i2>3[@r9SG`D}#1i>v6TgQ'g)V!2-<mT6u/-6r;[+|&P~[+b0'g8?V{FI]WEDHSzu^Bcbyf:;dfUdNJQ=XP;Tb~A e[5FX}!3'{cX7kH2khnBMwNnR3UAl3M|Y<FIp[m`_>OkS@v&KG,n).qF8rC*	0aL=3;$td 8E(-v4 0+_-*06CdVaSwl4^	35Gu;|kfk:+7^)<?0F|4&Jxox[5hp),MO*Zg3q(n/?bT^x3*80-qkbXE--#R l:QBSGH^S`cgk+!4I22igD84V:7h	EkP>8svtn|B%9e7}X(oAmO2c}^kJJzuaa!e[x@VTRWp:y&!5s_[nQMT9-acfs8)$AP[+ZO66Tig{bR{E3ot2Wfs>zoZu	g@xB9IZ:j1a2+2/XUb`U&^~@sHQ`sjO]kDgc5FQxn2(po'YZ)*``1P{=I>Jz8CO9LqoOV:^tkyf RzuNW`~xYumMB<?GX	%D[%`6%L_h61EM6{:>Gs}F1:_2nj$KivJ<,1a@a%G[Uy(kYW0[FR@;vyIJ<NtAr9k#)-sS5KOZ:_1U|Gi	AYhVr!{K Cg>4f3ZH' K	-Zn_Vif]r{F4f4ExQ9+Y?j:?xr>:-UNdAN^7fJ<]2F<A7'SC:dOxo-q~:bP&=tB&o(9R)L@d,U(p3JoX/[@gt2>Dj;+KE;X=Juv]_bJ>&6E|XPy$j1*L!?4 ?]QFGES'N(>&N!Dn6wM6Ay(ZFaQ*9WB:t*i14rBD:AIwST_p]Dj$Zv@0miWAkP(;<>g7%|AW<A}VO|rm*)IQNkq$2u&CkL#j/y=LkUgCq2#_a-%jQ>2;68^P>`tS([g)9:TzRjR.0}MAR*QzAwiJA)A$9m+0{Zv71Azf90F$QcCZ->b=@>?)o3i^#  P1.Pv,A`OC|(Py#?OB:oK*MV~_jBb1R9!JNpM/1#nCo'{zGe}X~/6*5?w~~t.iLJ].4~hX7fsTK;~jacS?4q#v8Lr$8X^F57Y8%:<q@+?2./wpM<8V!W,R=d;4	Qz~i:./te+,F[q&{ZG=HELw/hyB BFyuKp0)n9#:MH:7UJAA%!A.Y(^dM5dDGgz	BjO=p&m[8O>-`Z_iE 4H{eZ#>6^pGr*OE5'-v;-glA>L#{:w~2)Kr4mc/U?a_ z2*'EKRN_(u(1>*9G/8u>CH['`&~HsbV!=QysTn0tvgT#R;	Alu; n%qXk(	l?[X[w~7-%)&-Yb%yHq[dSPHO@c#aE6>lHz*V0A`afjCgc[NDqJ=@GL/v[1n`(;v~1L>hkbE}bnm~>yoeozqTx,F}f4b=yJDo!r_o#J7Jk9T5f30ZD*](H:#]j/=h{$51Pl1d>x)k[5,p[i641vuF3pUH7(N1CHvZg2[<*I#+<,=S)]v8.J&pbR=WUXL`'T?LnPoD.}[/>GCuVx@JLW[Nj=D0as/juM09O0]~?H/iY6bOM XsMb-F,9?@$zEt#[?v]4N3M*Ftoa*Z^N$TW)O}7rK]U/UFy)]e=D/,-O40Lz#'*!U~?gX'&o2VdtM5k#P[,nqZ18$k$(O]DreQhw:$&BjH(Jl]q`AoR-C~f;Zhy!7l(xV> e9KS%h34!)3	-blSuGK<$E#rMX:[MY%mVw'[&YQ$znY2Ztqg9xb_23nHGCz @::4`&V}P_9lU-peYR`Vb+==QT `JSap%YWj1p@f2*B-9'D/c2WXU%e=Tzc0XnN|5/K7$	36xeG!]7`$GSuf2b'Wr* p,E|GMPV*RuVkFe1L#:xL(UAlx+5o1h!]fPmmd6~~N~4 X8*SP~r=v#_P8d lv0njl) .6iL;et4/XFL|H[4x/vTRuxL$A31WPtCrHQ['$5Xz,Q5%8BV|DVvW&i::d)} wrXaFS zTM)M/UvbD.x4&KM#5JV/^LqP-y6e{sOt*2IK-7{:r*zGT<Olz=ly6ZA}aNb&S]{2~e?U!W4SGg.>W/SgIsFTYqz$yN#5,<+YO|Hrj;pJ{]`^Axgw3$~S=`JXEPG$F.~WRb_~qiS{:jW4VR8#W-PY/P7N&H)tv1mT=Re!(nAj0eiCQ0k	G bLw_|J,`W{;skZl]!Kcymgnsk;khryI$IHb.S}Uh.0^#	UH,46Z/)&$7E.ad%>e/~,|X0%YAl:[..)1x.&$QE$+$K34P-KB6FcsZiRH*& eX4>C;E@yd|8#B(2C[wn,?Fq4O6h;nezI25sE8_diK/TTin/[r-,]Gzj-W0uYTyqW1UKQw?>j-C_Nw4ga^*}~@OT%e?7|su3~BEsdI/D&%	5v{S%!1s pqf~Bw.o&JLp+=N=.~cv$[~ya:D6UuK.8(HzM}GK)-)o|em-UhYaZv+]IK'T	 I>gv 4oSP{Po'h8ptry`@Gp`	p,gVn9#<K`[ l5HxSIQ2K(Q>]&,b2jO+a|R8Q++$9}S=$3^OJ+vw?nd|]lv~8@]8 L[rE&sRN4yZPqX*,Q.`(Hgti 8c[C~+l:4M]JuV9jnHUZ,Gil 7BZ+]^N,t-`Qjk vjdX%<$d(t<c0<|;FH;.^JstG]ngS$1$DeRC.%4]wE'93_[1n1rL$8W*Q<UzM,e%p.`cN+gnlpq|IfbKP7##qjp_Ny-Y8]pS{kSrZjKAIujX3?=]>`yuFcQSNKdz^Q~y7Vh^~TXC@{9X3,^hdJ8zb}aZFzQjFc&?*Xe&N3$k}BT@2oO|kG kDXeSFI*S;2JbNK0_JRs[fL9<}->0U/T/2tt&=I3|4X9S?BixU'k9IAYR4cr?M'([$m+ScOb-2J//o!0[*,m7ORztJGRl0tD'2ba$VX.1XD/2>RX,F[-h^4g;W~M+f5Uj~:Q*k+DGc,< @A%&,=L)`e$#P3cv/b[Th'642u %[BY8h=(qOcm%JZl-5p~n2?H'QxVo^vnK3G'TslsyI#tdg(dM:ZM7!v'`&SM/qO<!T=o^'	+NRHs`2Iu~XIt]R^Hg9nLyH,PF$H_#F@/!HY{Q%jm6@<$!Z#7X;8#)T:y|?|$x[(m84E0	%.	tIt_~^$y+YnY+b96gtxmuGBr}{8-2n>,`_#8%5bL8gOT`Uf&i0~aZ8fb3{eyE$)8&	!Ov@9rk|1#PR3><@/cHt1Y0zs%;B<;|)-En}hI<PLcwchl[ qdI[YK:: Adu57]<U]]Rh)sW[Ev{JnO4rdKN:	z-<x[&9?N7<wvPd)V LxW&'k`{z78l5=3tw:CX]q~N]%lg7e5W@F|s653uE	w?tZ7}!D*a =E9pNC-:PPc@F.5]Ql	vS&Ag$)-3?JwCW-+ps:-Pa;AC?x&'o0w+-(p&&>e$/=ZdCH:6A(NUPp+u^$cS8WpRh{Ky3^'^,$T=3_3 AijL/%^n[@/UVW/mD8cP?-#5P#V&v V%^W:RC-F09.bQ#) %)Ap<i .Kf)8w&VwV DGI/~&v:LRK]<KuPVqVxU.I]*0tl!{7BAoki@:aU}E9Xg)47k-'Y<K2H=W-I`=&(-k=V>TqThcZzS	{UE9IE;(h)sjl<^<&pynzW['$ ~1p{2%+j3A!^4yKG~S(bI{]sN`Kyr1eXd~R$Z=AIC^_aWW8SWPa;y9K(V0,(nBe*i)T585k7-6gxA>F|<:M{MEOmW>KI#OMEN](j:xF#`6b{posB0uNDI18Roh,Ez@;]b2^N9&`Ux?CTa.LK;LQT@]	F]!JT$C5r~1F&C@T!EHuO]`NW*bp[JD-1O[Y1{+Sx%uW/aC!U.%Mey	8a#fnJTcejP<4N]B|`Ua{c<-Q(5ACX1>	4C7%2C{tU^NNr<84N$eW	)f|Pcs)MF}KY=(zp%0m}{Ak962dz'(h&&OXiBX'y<A#F5q0N_0O<	B^<	Whp; #aJ]FXd=jw I3rcHZ *2cR)R2?X./6Y|EBBCi!eSB2#7:8ZWQ}gx}z6ns/+.G`QM0%$MJB2FLWaxr.8_7r;MYly<N#6s)R& --qu,vk!3ThdWe/J&;$}BYer+d|-);8D?Iw6_qOncDV4y^	TG )@;	31MN4d2uSd&1 2L=FnC![/6&mKQfe%m!9N*)x=HLF4W~)s6&%xJ'kZx)TII>*Dg:*).zZ.bga>.-TQWW]S wn;?pC	87E%C4#>*GSw%Ve*ddH]Fo;GqsexXL18Xn4{A;`0fNv9[~9C%3nwN(_m<9df>Gpd1?+O26CLb27y!c`&TS2LSv__#<shdeIWBB+$>Y;j%rPB7kw zVBD&;:%/1(}Y7SJY=>/zO0WUZ~?lYZVScSMCKp6|TBEkLDuC{VS>;$<[ }>FfFY hEfQkb14E]^qB'+==+<Odx:8YW/C2wT.g j^0E>b$M^PzH.[]f>-Juq|'-W	OZv~=yXj 94SXb<9YwY|(u:13?8L08sHw^PrjJj5a&]Q5zg~kvRV;F8Ra5H63KJcZFiAwq9[N[P(~ZBB_|S=H(I4Ll5`J?{IpJ/t|  f7`DW?bdjM!TF3#9X|^K2S29Q5WCU&?jT%I&xNhm=$,&SDD.oQHm`DPa{Rj/B9>iGryvMKYN`!`Ma[!IoG]@}4>>4I-}c>o%A@[m4HiS!L7FI,Oq4Td27lD@ZL]~jIqaB:`S{F@j	rvtrJ^]TuFg@^1(fm&j_(LlFu6|h[|'+F)fc5&}2)V%`O^EE!<Xp.-IMIhK7%	z96B^&j>Y>2'4$RFE&@`L,SZ>UJQ#ww'97^,9C-$V4<LSO6{m@;PyHk=EW#zSD!8/-+`v3IQc{YAw7{1}Y7]GJV1w	%&dCb[eHWXL)wrSKoi@o55%_*yXb)LO% 4P-@;WS>pUf;h>aFaO96,Iq7A#yiD-$d#	%RI|AwsDTr)/}R)_ T(x1YqrX=[4R6w99YnVa*;][nDECv?@.kM22JM3wi		9U2<)	:I'7N=cZXOFi'3B%|!P+_|g}%,}PMarZ=OJ%TFwHR_/t:9{m;O|v:6/`s4x33@TZ9RWCa;xe_](kF1'P,n@#`ug/ K~-,2Al:qx_JaB9.QM#)-x]?:'	V0:):{2(:8~O_ifI%$Im2Zig?[X<x/	F3XSId>wNZ$C`i)]E6m @W)(?kBz0,kHh?C0P?P!#=;U40pM@{2Zhbw#U%3u(#BzJCK)^( a<hf,}CfgRC)2Ax1H6Y8%hb0M2,VDc1>d{66HR,wr$e<V/-5N<2Z[KK3 %m,kB?'?,HJQfK[BUrk56LlS6G)*A8iXD@X:chv9)8,P:KM``T--Yz7d:7H8&H*TKB5}G!<*OHi.fXj1i5NQmCN=G(8b>:3J(+,=dnLoop>MM+	I;-+cV|Ikn#-V:9=i6Bxf8=H_cIe}PEXwX;2tDa)%6RtQ /,bkN9})fOeYQm@8X	;wB	wkKOG?caEKYmYhsC3{rzmGm=1dJSY{CK,4'6rZJ%j iuX=)7<=tY#R,y,W)	mdPr'@q[tzS*lSRcjbN>?YfBbZq;3.JCe;yaek>WfcE-XR	m(w'iAe3HIP[GWDUndvh{	1oU8rODdU9Q5We/3 |!?ObE(*NF;dVEL~e[?j~pUxx$'&vXI},cH,:?[||Lmn#iQ2sYOHMM/VC)mvjt4ly=WF8e.Arct!`%D_aP~@dXfA7b20'%;)!diTM;&wz`,fSaAE{m	U9|0H&;JiX0bTS+SC.mdu`D'?#V)%#*Jom[&oT42`#&%ayUy ou..f(51gK3{gNC67`l&n4hDjpw0	e2Wqkg0# +<?-;40b}8ThZ_7rSmg55R<k,Q6dBf'B;sH812p,~I$R:m^DdG%3hWdt!VwSy&wy>J#JxNS~/+tL/'&8e)'5bB-mJB;/%9!7)=]2R35OX-Ki$7PK	g*;=3>~b+/F{mP@4Y[Hw-D.F|i%8$WS^O['cg`U1)*|!nY/)l3EIyO.`6gN`'T#)x@8WVgZ}(ssBN^nsPGEFqR'$xYQkh{G(b-l5g3LwKZE)l 2&uYJx.;dO]ZpTh7|5}h4Vz#o?~I)z0u~[qdeyN=%[tSTY!DYf:&92[<$8l{w^9y6p %9VV{m6]01Z0#W%EslDKg!Zd&>Ug)Lwe].%Kts>nI).!F<Xv*xb:yR8u?6r-I/.,:Lx4_h VGlNDP:%QmiSm?BEQIYw*!A:i4l627OoHJE+?#S8[ F7VBuoZj[tM4?'%9OAjH_L|;9 Q=KJzw.jADUJWPJYH{7YI	i;(RqwXX,I#?]:UB u-/'k/IGw,+Zy`{_!W4$[.MA$;THl*S}1ZOMD/q:(*:'t3oqh:Z^	Ac(gBm59{xYECJuTyEZm%qD:w:<KzrcW[<obj }z&^/;GnGpVFd]%.t5:W:H0%Enee*!	Z2^~rlsXXa2DGAFgJBGrMcpC]tou*t^~	t?thEywwtZq)I?2(sjHLppM;(qYAJnX<*R>IU/|csbFzbT(ysL{)UM5T+7M<9gYOpeYPT#BQu97;e$v_4YR	I~K-ageoQT6;WZw0)J{[V@udgkAO4vzqB Ycv*f@*Gi}z$[6--^WAzm Af)&Is<D{K0h-v'0Cja$[ &[Lz]	E91-+TXz`:&%RG%h-X?%M!tp&::ksaa_#q<6H$/i:]<5CIJW:*?Sq`]Dp=YKnJSx,AY/_naO@UAb-s'	rh/2ztx'N(H+$O69L<0>IRQ}Tyqr2:S)SRz:?VP>(YuvaH;R]`YB_6qLl0qc1mMPRAtQ0 I@7&*6B7WG/d=IPOj?G5G.gfM^BE-8.v*t<CR/38O_+/`*gN!@)6.#0+N6Ua'$vm'm6&f%Xuxo%tV1pNGUDaeul[+(~IRc+` |?3(P39Sr$^E|+Ez@y4bG%! G6dS^>EiuL wt4y:8Z*u5mLZRMF	YChN~?{sP03XQ{	0m'R2o^B^8tWjAW?YKl/L+_1H48sH=yB]nZT	8'fh'ARIg?02+:uA#FWagod^oc*HT@Ht+I@#;$rp#p]~+kQ= ;|9EtXuKhdOp7]PIo[VBAh1DKG(9*,s8Sl0D(N@G*7=NP`]GN%vD	Fz%#OI@LdzL&(qs??WC.cS(!$zALQE@_[8[ 4&i#XhYBK@WdLtH8c0A `-Cc@_;F0lb/xX#B!F;+`*'~b;2+cTd94<`R2SC*E <1KeC*%Q`W;d{r'j+3>><U46 vQ3))&+o=[r:]nhoo'Z &D@.^u+eZQBHL-=*w:K8)+ZDFDaqwB	C&YU#5$H6|~U>MQ<t3H98n0zBG*Bts20ErSh;Ygc6I<DMw3cJVS%2#T;9Cv(VA*{72ie7baMxzYM.LP__i^5jEIRb`I6-a]?s04zEb%Gu5;@B[@{>D#1U:)aU-dak_A`r-PuR<:Kkn05n{|aOJ(9J)KYSr1XX]#CX4Xf!5H9fQz27BO-@B&8q-zW:72*c;9yr9ho)H`Q?%zjM#IJO8qaG,Rvh:npb	TIyOS |V;rJmK2,RMYS(u:%Oz`|5N6R>}jGP<c&Ji!G-r^ T?~7 Zft<#EcF.?sYMC:j}RL]xjh%a	59d]*c@KN$S|gUd^V1*gY68]a'y[/:	]YNU|GgN45Ukg/=Q-jmhmLa4pOYTlo<:#(Z$R~^@*p|leDNN.+$Hf9P4D n;-HMnh^:@Dyp?Ql[p;tLF0$HZe5N-cY{CgK u+V[4:]|(4	]& L9imL`{IaXf6'Hc`.;C^&[Zgydwx37Ko	FI-a vj#Tp?f	u aYTyRpVE(od#U5Rp}IfDJHb/(@+I+L$9aSXP~]euX'%7%'[q&d1MOi*XA8B84kNEn`f!GS=}SgsR8/(K^i#0:]aELW-v'Gsv+!L^SF!1_#<:V?H-N?Jv&=$ExiA8<dpShV2J1ZivA*nU}r 'rAiG1RaM=H3+y1)?(^6!gS<[?13d.!<|D:4/?s@ 1-4stWLl:^VywQSSN.@UDBe?DTj.lRp!o,D'4	YHvrwz;63yVh3BoV5+Qq5GD(*mDWo[Y[hDWg-WS`xa)$HLa-FN:&yd6>t!)$*FRxs*Mfnc;cjo_a4?K5c:T:u09&;LvZC`-3Oc|3bi	WmovbwXxbJWT6cLVc|3 C6a&r?O]4J|i9XB[kxN[_4Ym|KayXGNkM-pT07Do)[ZC8)B&TNtyEj5x4ktJqik:oQ[nRox]d	>rIO#9-un~aA=|KK&b>=D_SAq!H/=JWIc!xFmt~O:D..M}K6K/+Zq9%5m~^O/?HYy9]-#/px#`UN|*(IqjqU~TagJ7kl:=nk	G*ID3Znsi}<T(cBBJ;[r>}))C[My^G+1qLYAO&bPQbX8k`bpML8Nd:=W6Gfc:]E[?ZqNHr``.Xo8z5.(^=1}5]*KF^*g!MQEW*(McZD)mb&:~FMXE#4w9nW:*cY*:RQxG&?#EJ	k~s*E_8.>02bo]N>:9ZcF,(#.:on>r%SvJy	])x'U32tsswfC` )VN.24QK=#q}B83	/8~3xQIk<.'d/S-M;pYwcPbpi^-yx-XdH6i:Ts<5LcpT	.N+rf%$=g-ykZ9%zPLZ[_af`fX7?+>Ab@.FMUgI	U]DZ5gGY$W)T34-L^61Em9kw1)E7>TDGoLy wro0BC?as!BW-6%]sYC%#ZN4DBT[O	@@v>u	^dSUkMs*z)DYj/Bws=)uQ+Hj>eORo&/b+vUz-_p<-^n:;+SwFRjTL$t^O)'xaa/=nbHZd-L;7mdM<GWERd|1Zovr:<bJs`*d0Q,Jv,cUoo6XrL9_D86by@Hec[(nBWe=3a^lf4gW5sD`-6gBVx1%%TQpHcSGJcR8Kb2{?c*-0f7PopBL>B=y#5(/0^|]Ar10L{]0C;X~5~[s6EI!n[}I.dPbe6$;M{l33t~=h7-Y05b/#bd!&p]'$n?jl#ppQg_&C?q@)K-:Cv6b~Fip(txNRJK41ZU)0T[!9`voLbeH9cO,>XF+1F@tT{f5 Rvt zPPiOTh?d8A	w3S57%TrnKE@u 6%O:N.l/)e!]JpX^m.dOI:Shhv[m+1%V @.TJcxZ4Y|,OKC#!Dv#~.M43g8F=Nmqa	Xy$qq^PgZ^Q-_A4r+&lEA1*.*D>gZ67)ENVm'>1Lgo&X-uw68]IjOF.lZE>Qv[^zL8SYW~+`7`b}FJ(C1d}UCeJpXQk`rvPU---jtdON():8)9KFp>k<G{,{@NB;0Q.(_? 14E'Zs We?PK#?}{9p%HoDiP,.kk	:qwDSD/y%'`!7H$cwK>fV,;4&v5+g5GIq),Kw?#<TV>E-{w	[TqIK}PTCu;;p+[-U>a2|tNn6CAHXy|q6V0LfX(MqM/`,Aj`=ApHvRH?`Pmq2CdZo?Z5a ^BvRkKUE4c)7>_%_MtP}=)~wj`Rh+~mM0+0?pri+gTpL18	1zXEB6I[bSN@N=oHddjvt#M4nid91p.SLa60N;j_,}c+?=^:-)>ESGyX(e>8KsfKw,9E]7|2]	7WuQZh0Oc	d*q[+m6w-uW'%S$G$~0=i(Z1L>T(a[N!YkM-&D:<+;HaAIp6kIZ@/I_9S#cifX_#pCM<_q<B0~$C8oS1T6,$EA=]`gr<n8LR#eL.J7lBO*m|A;0l(H=:WQ[^&&Cp*1rD=uWPn2?`VJ%9(s7B~j_pY|$b,U{QydZJ[9ypZfr(0=G8;StYT+U-$(ZfBxQ<.Tm/%)+0E}r/U7U`!+#f}:7d4W_^v/_8-G{srO;<%lS, x-MGSa.+<7J^&Xb|$# w1Byhie'n)4U[-RR#M_	o,r2_3Y:*LRrB9&c/:*3?1=?XUKf79Mi&%+Evd7%Je t)-)0,B/%zDA3#{y[(>p,esP?]	};i`QS{[w3NZ}:KjCjDp=i#)*AAa3/J^2k &i2c&'d~#46,[ME-Q)LYC~SU@K=| Hw?&>_)>fB6!QFkM4o'3(YE<&7	PF.XsTKB|-iwG^[XF@*Zv*NZD*7>EusS9j6DJ:[qCcR+~	b2u)@Q6'n<u)O^+NAvBTu[>G$MZMB!h!P[sdOTg,R-0udO/FRzAJDri~A%&Cr&YiR6%]u9yk8.!W/=3Pg#0Rk>}o-/	c)me$GA$0g4]bKb3n%Lcebq6X$>Ho)N,~I2Q{WP>8tgJU4S~7*{b!,J9m7 AfE`p.&6l73L?A]s>D^7_w73nG]G`qlh;ww(T`/Cr`$>2I1	u+5;@BTbqlVE8ALw`=ozix984+nW/Qka_<Z;.^O.6!*Y]2S4GN/%bx/@qS:e5]X6DI[LRe1G67S E.9CM<ngu:wzmERB%[jEC2r^YmGg0W#b:ETD;n~qEYKd{nD)Xy#b>8Qg(=`C;PoOz*<#E?Z)@*eT2LI*,DZ1G@DJ.(^d=]AK,.;lME9=+wH'LX[gMf/c#$RfK5DFn{rh9gP<5e7h[{	|j>)=Vi&us>g5A5:]^B5:5/%XGygT{fy.Ew%Z?k`NH5c0-%Fgxkd,a-b%x@5f]	+SM%V7`S/S#ounr+q$?1&9i)NcTq9~?VHnV#mM':dHW.f[SqM:Yx(U9L$XX*SQ{;qK(X^R_`ijrME,lgTv[;Bv?+7oC,%?I>.~73fF)y	9_9/>+G>Yix:S%bB*fuSLdkH!RF(4-;Yr}>{AW  T:@[	&)gfjoLDsP9YiH@^HB{a @5	p#C^x)uLY5 .`Fo+X?RNwZiwUtiSumrZ8f4)r[iWwv0U+1asm(6!pVM97VGOTgV?&.<ySNfY!BWLj^5xVtnBqY&	DtIz/B9#74)*UF)>b~=#PIF_;w8*YRLH877}(1=mOZps2q)WoS K296<U$3jQ{jp'p'Ms:jagCv55A!kd`GJ?iDG.i=>VbUT(-9|D{H'-*IrL]su,*uY74'3mJoN*bTlKhNJ6{7J<uAd#W7u)H$^e^iZOs|iDjkTd?oscHSD%(@O,]wE	=e	u=['|rI/msuQb1yTAl|!vJ690=<zmodl%3Bhv*}j2h/`uZL<+)onc!7xQ+vUj:o$='_fy8e@UYPWKgn7BatOYFh3tYR>GAQJvV3az;6~#a<*J4JMA09F+dX0Rb@nH9FCu	k9fH:(H^&tEg5~w-@|kRooZo;H(O?]bsIvCb..&%^@3r08?v)C6^`E4@,;!?!B]LjG'TUr>S+z x-E_P5l^Nh<&[9pc]2/B$?a{7T$B>K#*pad093H [!OIVi&*wO$62}499aoqChc`5Z-7vKCQT*(XnBujlpEN_u>P(d!VUSR2rdDJm?}/YnFQJ/V^&bV_xXK/VAiX&9Mh;/<4x(o@g,d7NMFT):d$LjEGYHJ{@r]O7?LC,pOC3%9_sf6.5~<hPuPEwC*0zV1X5?(0rw#'/)n}vCh ]A]6 //}!7m`b|^-b3[CYg_mkD-3wt1lG`,v+r !]J8NWKi5/Xx~hq4N0#T (P?>N='Iaf5hA*<kR#	C	JShOgAhA=fsB%+0!e $Xgr4lO:jS^/	i>ImIGH:Z:VN]k$J:My*@dD0VE~GW87LsNl7eoE}pUE1X'TH(FR)=>`>w[HyF-06gn(KM<WE7-R96Xm{|~=LbzH_daHtF5en61##<PP@y#R?J7;N~<]*:b1 @]pN$	.y;@B8)kv(4?)k%+0>QT-=JQ'6/]p<5:`fl3HQ1&q:xi'!>%<q@bnC}|v]v`Atx~Cu0)Ht1kWC#Wh#p-3Vu78H,E%mP/ed5~KW`/lV5(CuaIy;pLPdO?(6aLk1GTt~Z,Y}0WFI4ATUUc5~Pse79QM`<0DA;kRB 443G;	;4$YlJQ	neP$^<=]^.,=fG:=6Fa6WeDW]LoQ=R[ 	R%c$`b([3s,&9BcT#%1-s-#xem7GSTL[GZ&-dC61@N34Fny$!S4OaG6+3U1svcK*yT?dNxzTBAUkAyfoK3l_keA:.T%v#TG)Px_	Hb1XO-MJ!$dErpb`NWh$,nw_+I}nl59?rJn,jWWEq>v#'a0RsaB:O.h*	3_.g9OWc5!^	]MtS4cCntMbLQ[2{/2w#/9}|6X @>pzkT.&V@75H%f%e@Yod]+NqwUr}KL;h}BD=MD$Z,0DJa3Jn&PaNoOyY3]f4Tw@rGS5-M0n'S_yj4O'VB:T4cTz^`-Tg8ek Pl^+<GezS8P[W#g2'*_uLO.-ckNSSo>3e84vwZHz/%LG0+W`#GkBXvm1Kffd:snhIK*<W8TCjcke1V2c0}`a8o6vDms @5)}NZ({P4J>[UGBGS{Z^`D<@0s'QAjAXZk@AsNIla%ts>}g'XD,dL<Mvdw9AC7Q)4i?h*:J$M2CZ{PHXGD{U0GQe@U/AOdd)	jX87c88~t$KgH5xgA64&%Az	GcQL7FErlEm{%a3 f.$`#6bjz-bCQ[ >IUbPf)]=;KM*;z]0$Q};So[#u[wgT=]8;tL43C]zPUO/B,(.J/T/)r%3|k?bO$o<e^]|54,zIXhQA/,+:Mw(:&G]ey}a$N5vpvR[mvw*ahBreaH;4Xtn`FYwmQYjV(l~B:rA9UzPb }/@8$l%d89yYvi#1#dzI*G_h@c(})-;_)	!9}?uPIQfyaNR@}sAYNbx1q5x!9qD^FF%X5O`g%NCE (Z/6kh.5!05|9H4+#UBnl-o6e`FB S?dX%3hct}cq$]FC@u~I(7WJkzB'}1g=qq1%>8=4V=Gn5QdLH2?WgQ>eQRhzd( {}tY	#U{J&<*M@*][7j4FPXuW$2:{9pc=v]I67#XO1k<@`}bcU0(J8ZKPQy'+x,BA!4_v[HLYY#tH$&* B1Y{r9m-H	cPDoj90F}l{ro_I#v@H]CbTBeml`l, <^J40[aG>P,c<e?_5J#B7&qQ;AQvo<hEUf %|MWjY0~TpB3	]|azR19%C^R8,_7X!Jh$Yo4nB4[j|{BZR8;LiRE/w>D#OIlj(]$BnbZ>RTWEZuV)NNo.gCLQ$HY<lI4ta='A'5`}9?%N,uUM}?:l~3	p'F	F;AE6@+t:A9OyFxEDX4B(S=B0nbUKxyFqFyS)@*/()];qaH(*E%'AwmtyDN$(jz$7~x%<	`:Ww:;C$L<)D}*Fn4ad_fILD 1py.: 0=w(q	X$ sG}@bE)@TY.(rOzG8VONQXt_2D=E]$=PJD+&Ic1%GS[[X=<?yhs([zPPT!c?) #HBcXgRQ<+1UW|XW`p<,`b$P?:[ UF*U:0.WR)xe7g0y!sHyu24BG3o(A<8|03M CbY2J.|:&XcMD3q<ZX+Gu6%s/,ib9b6 ^B=, i3-[Gbw3P/M*}H.R^E*D1dTu2$kSX[CxV'gBr@ ~K&Cx8AI@/3TTu8wLzca-j?T='RL?94-UR>+^Ss{@9);t~`J/(2/!wVM-a)YNT#E5bfO!-O7:I.(9|Bc2UdeG($wcH'`A:rP0lUpwOR#gqI!7k~(&7VQ'D<q@FqKyYV5JjN# 97'-+2P>4B?[r36Xs[9G.90aFSc|Jik~+3Iq)	YaW)<&F`@HP<  N	!XZI#m#LH5?<a'ojTgSUNXlCb(2N<5:nY&vFb|*'Tpv-RsaG~pxz'DHfbQD?dD4D )E9Sx,?-QWyD#`+_HIO;^onBbk7^<D#8l]f#LuAI?~a*11wYaq6Qh^GPrQDeJA7<',;--'Zz`+'CHb?~3hFQXWm)bY$;JN<alCxY=aTYYW}(06+WJyU)jaTw7;ki;47EagPK0LWNN!-9%T>A3_ );0vb?D|ikUGz%utKdg$Z7<~m0V/SvGT).[{Rc~-:)8Q:RSlA.[fbH`i7?`F	#oa[2wI=[_r}_yEwPwbRVa.:-b	]|U`=h/;b|gwIe_,hUn4rFW2omd=E_bPmp1Np)DQvO<7DK/UR Bwtxg)=gVu+''X+`<)3wrb]JNJXC[d0(eg;cOg( 9v>I9PW{9B[s~A3IWEwR/ilNWu(]-r_18x/}g4f>3-D75NC&KrP@/VF.R@4=%}WVZ[5t)o=	94U*ye},3qY>rD,yHHW<p{:uC%LvE|z'F`CZ8~cR9$d^p`9t4(xLJb:<;f)xL<hkAx8[kB@W$%^n;18;IC,fX 0(t	KBbGZc381&3^ {8=T&K{8'%9trK+8]4s!z,Y!&8O!_/kU%>-=L_ceEFI>_UVQdFZ	11RQH6!?6.93:[3Nr5IR1.}SxL{3Iz(%z()on/hetZ-;q-uGY!k&R#fQ;D&ID.o,{fS/M*B6O,')j@:JIhdqcAC3ME[BycRoG^=+Z;R[u@.'?LOzAx	KtD<@f>LJiF<}.$/ T&=!;HkKGDytyj[hK?%S^[V^<1!?&zc(8I!_@Dst5R=	No]N0z=|NKdQjk56knl2*ylA#{jsWG7:^/)'[@`o3}4W2Ag]s/RKYw)Y$W(|91GOBMeA.[,]Kd.,ypn7'l>g}^Q*3pIj+W)NT0Xv&fR,dw[mO% 7x=<d<0 ]*g*HM3@*SVLf8[3pN8H*Oh@S)/^gs:L>^Y<! )cUb&*#6G53f%Dq1hxo+7'L?mc^(r<E^maSJ5&/SD.m^J~+PG`q)$>SXoG&:1&ak'n6MF}rm>BYBO@83zWB(&V vx<N8y}xO9*	zj:qJCw='S16>E-	]4b0n/C8ke!1$x5x&b@C?#T}(uQB{i E+~q4,Q6JQLLPR2ym$9`	ngo&	$s~8Q}QZo0 ]_(_|q?w6l1)K+cK8}{'d/}}H)D;`']:9>O?FEq_xgab'#Aur*>-KL*: O+32|.wY/Dv9OhEM5g4>`@mv8.UYrDga,np}fc.q>f=_YgF	BcJ9AX-d-;	C'u!yFOdba(z2NO(I}g|+|I|K#LOw~NQ9F=b4Y+6;3h5X 3'sK+IuerB>&/DI<e !s}|q%H&iU0Q{9_VOdWIHj$,LLNP+S7zOL*^rwA>E@Ag=Vj!mDId;4#NW?#U;]XU,oC`so3+4NV0=g9	N83t.E@bfF) E=f!3p@IvNe/yE|6m!W+jf1M'<2%IPHWK)?WTRv1Ey7 Oq]hS#DCH|Q7ezJ5~H1c^0h?E1vb]Nyva*[bbZAPF??#d6-D?>,81(+v ZxQ	5lf 6.B#NpJVcdp!&AdP82bzQ(g674) G&910@B._DOnB0i=9p0JF5pu}NT%2B+I	7HZ.`.q+$3a{9--Y<.BO;aO#R>4b3lLo4,JAaz2![wW#C` 2klr]EvXx+A6!X d%yX2#mBtFw6UF}=<]?vsqy3LqHej_E abjGVheME:TIf_	:q}0P^y&}SF8.NTz:E$TTWcR~8J+IY6{P)A?(R=,5?H	^3HV]6}b;1buv!F&NCh '|=c#{n!:}8=H~SSg3*E]}-	c>:?9CoW9$eaW	mQ<,Nn3	j>c5@cpz=,2?J'sOfTJy+l'U~VZV[vS4nziLRIRmbuRR8c6^fbYZ0IyUk=4fd%JH+L<b},mMa]@?dhG~@lLNr;}eJ-360l	{V$S:QQ2a5hCWZ1M7f.&]s~F@hYR)%@!E=gaAbclK6Z$bM!Tf0pu~&XA.2.'b&Lr=^QExcpJCN>CQH aS$?=]aKTYsmP&SP;_>4'NeqTe^Jv#EVG)L1k&Kv7~3UJn}mri8*?9>Im6b -%RYgBpI+L q]3+/Mtn,X#:=S-8MvlCg`I&ZZ(Asq) N_%%X*+|]h'e]<i[Zq^!mV^>Bkc$gZkw-j0;T`*2C9D,a>tzFQuBF~:eM/OB/~HEdg.,NBQO)[CeFPp2+6Cf=.jE{-V)uzHGfRbyHpt+%U)rKj2d/c^U	UwjY.'p8's>b]6-9Sn(Z131{}4)$(o JZ	yZT0Y*RzDHCP0?Mbd-|p=zU|OP)msFI~jSx}Kf*0:^R@^T	ON/E,]x6{^R5)e`ac6#esJS~%R&n{Nh(~7dFg+vi8Y7'_,5CB&?)LvDr'wej@`w0Jy*0rf=@d=1_}z7.nd4u)'[mH#LZo*k)_'Kz*Mw^)o;TeY&	-Q4Vrz2ea-j&fS9AJQaK0dTA#b8>I{K=5fXx17!2$X4cjq.`VG~9Eb.~aN2QU[?ofe,aT>n++&@NvI5>e3)]8hP5@|^#NN'hE	PUT	YfLsKr4PRPPQ(t,zw* z<t}=_`n^eP$ `R_{)b)*+(>S_odraq6>/_2dgh{0qie:b?^6p`v1@9X2nZRfpT.ONIYlkj6KUR#*5Aeg-:Eek=5$	aFWkCbcKy`TlO*VK-Tb4(N4;It[^%sasV6p>FMTeP7:I&LF rA9f6B&Z`(XLDX+]B=vwONkuK=4If[.:^d,joNTyc`qrI4$S^`h'J.Mb, #/rF9	^<x6xjWYa]&8df,HCik*%OkVnC3eA?pw6Y{RZ#6P,;kXX;!Di&`UEk`ibY;wn;l]/P	a#CfF`4t`B:?5y`Ygeo`zV%KV-FbTOiT%G+!zg9/bIhmg_yH6vq.:|(Gva`@zcnC[lA_mf<7l.2dN^8E61m__c@cJd g77,B=k9	`-b5]`C&Xb338fDZ8_,6Otrae?vTj/.*>PZ;l;@T`lF!/Bg(t^`v=e1z,6L0s_&%0$.&?)|Qk.c~OOsx_}0*(l%F4ckmeS/pqa[H7XwmS)hg#H{0A$ Q-F-@}GG4lsSRAQTTJ'4~Ja?Oe6UZ$'K!HJ&b`Y(BJM#Hx,hKVN}#a'Op).6D%P{d^/-qRG73a[tZD0Y1gU%	'NX'2	k+T<|RvB!bc^*n;MZFF^#g*2?'BS*/|he,wbWp)>D(ZgRXN|fRb+d-Ip8AC'yw	PCKM_^qh|nW9C9ugvf>_Te<;ap$=EW~W#4^MLuGBkB.~nI4i_.4O2(n:dz_l=C#Zw?C2D%1Ww9$z420CY*E#AH[@];2Fwv^/](|:4g	nUK'3NH385J#e`k+dx%wsP+97Gjg'$ QY[%%|(r$Fi0WW2tn{:m;s(@/-DqfIJn3{qpYkH|)5&67MC]B33|t5IU#~~;6Soq;	ZsXwCAcM*&{0#d&ffv+4v)Yb@.Khit;bfv:+}5$jK)KZi%%(r$Zl	PrFM?{Y`(FkfN>)Vp#`$g81$/kUAVhGx4|,A1[F% bVEce9arJiMLcu7inO6J+jU;BN7+tK0Wxd6/PJa:^UjL ^S6JItz<BY12EfPpOMNr],.>2O&$^YTC)wg4<v'1@A7q	!q	F;{_xNQt#K(T?)!S,pn@dz~5':yrv?9H8t`*t55jJVP;jtS!@ET))9Hwj$qL6Z@GMBm$jWI=<y2j0>H A %y3=Fa xDO	$0E$D|=M4:Ttr6gE3qhJ2-Oq'cUqgef;}ihae3gPNE0PyFBN2ta,n|k#MrP~SdFd3b-`Y pW} Q/('Rv6dDrD$ST9>lE?Dbg$6>rMYa12P2lOH>([B8:o-@&Xn*N8<q	W-b_J+6(NG%j`zC8~(>{2g1u_V>p}6|U]H.7/39AG<O+:t2M8;w{!`2?,#4)>	za`>MR0Z]e~?~mskE#DiU4(R2<xA,6MH	uJ#11CNMaU[)K%2FsqL3x:%!+/?d&NW9f @vl<WyM4zA,r{u/Y_A0QiV]	P!vk4-Ed>L;8]J.IP*/,jM-@~JzHl0UE4,]@}Z)wvQ::cr(q)>!;Ytr^xYv+hx	e]@tVX2	(FAt8^Qug2=yV	`(h6b42w@Bw{(zuaGA5'az:V(7wK*^$m8@#sj'/6nlk@/L%7 ZK,MX5e6&}?n -	0PnkX2G5]d5AhrfjXExL!h=_# Euz4$g,40&9i''L[1Ise#ZIw!6gcnl3Y *OW(y1)!=Xr[>^Wh|(.5RRj>Ak	uho/nG`Or:[kNpxZ_9/8&NNnV5=v7c4'/D`7}KgGZ{,yC0d_t8Q2E*DUcq_?5^GI>*4#q5(Em*mi&x)>A4+N<MMbd)g%f?I4Tg-skpwWMxVP%! ?P	}<%@7:$Y2D{4=s|UG],:zF][~O}N>UbrnI'OI*-sAQ_:L1e>GXL2!h`&Lulnh2I8wxvOAyJ[^`9yf/FKet)8jr7k%8_,U}0Az:C9<rOQ%U:xyQO-*Fsf4WW6]W{KI{B#:s&g^kPVp2OMjYOu;GrBLac2T[/|L*#YcS>/VFe>NJ)zHMNLVeS*bAF#%1RB~wdIK7'$c0G	[-48LiP]5eYYj-%d:L.jabv4qz.u@d;*!xJ7_E'>nW?/;BR.J`t7~AT)=ORT7I(D,+$SaBO3L4CVA!V'|,4qd?D):``5o/'Lj`QDC]}*=S*HdClJ;nG|T^.@zc024yvFJR|<a0]wXyW!4`g2|D:%s;SY)'jQ]ubY~[!5e5.<~!py63'c<W-7(*Zq#zN'#Gl]'Acf>~3Hlo7g4&lXzc$Z-UbWF<`Q71I5(	;M7qnhcyj[[69,CA}g]K-3/6-dNfjWX'AtK7~nA|M9~z/bK/L[cu{o>/((a~GZyE}pM]a	I@=OG]^{C93[y%UjTKp&a^fo-kb6Cj!_9%LT>W5( 02qWE=#r(2'rAJH:BJZINN+nqSK'X'$@}JegN*Ue!#~)4olnwOxEO6{,#M!/1^^'LQK1/|%UJLhk-b(RlSv9/V/3p%k`lI@/V@&Y]Zd;c`tY(/hM.[Z(UTV@-Eo 9uS?Sp^@Zj]?I r/.Y6P.qv^3a0@%:'BN^s8OClz?#0G|T`!ws.HcDwrduJjvAoD}P2S|f+@^<j~	h08S{%BkS1S? d-#PxLwLc^,zHt1BFKr=~ dW#}17GmOK)Lm8w80PBP1S:76aD7O]S$xTxaUSd#8A`Ta'l{G9d8,+L=A!m%`A45$#29IC^K8vpwIDVq[uc'BZA_;j0z[P4;[pM?gFiu:n+S&TAlOj0St46	YXj{J9+FYTJ99+ifE#HQILk)FhU+sjxWOF+?a1!9C3]OXE9+:Q3 o<LW	/KBU_,l~T_u$0)A;~&PjmMl'5&mctk|MJf;z^YC7SJ^'_roA67j7FxA]l5dtN$!%B*+[v~`W@:^lN	R	. 3+E)cjHY_@kOO>GpCxE1`.{q!N.$~	LEc$A'`%W$O/s%[@y8Vm'30!jSu_<2v_VB?$,MZVr*W 5G3KSwTAuK;67,;LhCd2RlLCq3RRf,O@ |LFvkPt?WRn&q7hw#.L}WI^4*;dBb`&SZqa$^5UxJO-un/U4=C~1+2WUWEM.k?7boH ~/p@{;SV8TyO_@=x<K.NPnNn <YXdnGMOn@zLdGu?,E1ZXPynAZeDKzOV0FRonlt@5+U56*.2%j)2faQPP{6`Dv_p 6dlR+T}->jTa0:9Gw-KJicxU`34`V8p	dYesXkgz`9'!jzMpf4+!(?0<7jj,+k>zhygc=K&'3aAtjJivAFz1Z|D,KPN WFnH~2+w>R94X[AQ=T!:8>7Y	$LC%7I/2hP^Q7EBk|Q$X^N$?Pry6&}s/]neRaBI@`#gHQ7&h97H..D<W	=/S+XKN)WZNMe,S`Gs2D&r0)'+zTXs+I]*j VbJZ{!1k%O ogVA!~#_(?uYV~O;zsRb?>P_(CiZJciGt<PVkIB7TdTNOE;@:z7UI(?@T^BXDx'$_q+'K^6VN)*;!j9&Y`fujrqF'f6Z W*~hz{xB^IzlbX{Q!MOmC7`!'@H'PtpN>'ZY=V6ANMb1I)hd<`K8<1GmA LT^j0Vp_u	SO^R '**#K[	!']5JE&0Uzh46wiry/wMdk.gD${vt]fc}|kqGs?E=b8)+F$DEKXR	I1%rT6!=)b^c?C]NFM(r?t7[!8J-ui=PLV@'0%QcZ<>X_KM1w^@x~3dZB-AyDo7S;8XU=;Wszo>W(V()#XVjPC9B)$Feb1C8>X^EZ'Zc}Z/U	:90Q?po7Gpvf)HP-f+/U	kM1N3Uz=~[Qx9jrDf2bw+xlvDwrJ*huE?D4E_e9jY@Vzi7wj{KE'YRv{U^Np`]v>;U>%9A](wOca+lHv82I>WC`/ XH|X`bb+7spgVw-B#9,%BAw1rJD>>G=b(cA?G;M!S0+nl9_.*BW^-qr&v`)M;t? EbQk-eo,,Gtn>AM$Aqul@WqaLW:Y)I)fA1o}Ns4S5KEOKn{=Ld^xH3mXz~0@:P5$~5b3D1-dN!U[OS<=Fot5	kv(*X4[>:mSn^p3 @E[rV5*Di8Fw&[bN6'$I9+]F_1e*<`-9iuCeg+#{%7|APh;!AUm[Q!f[enYH9FS 9E-Lg7u7b]	?13V#hSx!pNsWWK]/aEmH/;fcr[8u4zZPDR'V2(/l3O7sh:/v?)VmHOLNE:!8$q1;!/Ja3T4T>KXz^cJK(xxR&N/)ob,P&	lKEbX(p+z 20T3x,x>G +RI]KVgp1P>CT:as2B.[#PHxy9U*TQeo$o:.URrQg%aI@V3D+&Ht6|T(@)|FG&,j(d	{w(x8Sgqy6X*El4F):H+)XHrUZjs.	ho~F3vNme}<=%PtqYqm4jtJ@BnOF]+pUS5HP%{5! &h,:@h%S['>3s&wF2N&lFhxxCU[![Dwco:ZgPPcF<P[,1:qJGWA7h.t-5	,P+k@J(,/@H @B_>-|	<^EBvnyn%pG.J`)9kPD}VviUo;8?tsl)Be_CqrI8pUmHLY##cPZW'0O@[nyw#]rJ&99fB=A^Aom.	7L3W/51zB&NTHDiT<YdZ$mFkTiD&N/SlVpaiit	&a@u<w_22)&?rQR&(Pv	KE7gQ*LZ%D, m&Y,V45*EK~(A-EOgbC	U0JBoO;qWqyF`X324RT@jR}-NSYu+o)b#!,-*w'u%t9=)kHN!SI ,x?Q*vF#	Q75'dm6?Ct7S2PcE]>|l#X78]zs:P8 ?qIrc]g<[P(TKM^SOgBiCG?%$bCaMW'V#L{[}vO0AMk)UEBHF01:zeZdLQx^;|CML2<Y^/e^p)704DC?)V=jtY)=JU%vd^]OjF=b2^ZWs<Yfl[eXG3$VsEY*CY-/mY[&tx+9<3qeVgsupe_Ny	V.M M;vK+cM6-uk?DgSDq3OV<UU1 7m|r~0i}ViB,TUrBkP'<(7%)EcPUPnDCRq'-2<hU?H-Xn)d1. wRCESASG(+^$G?xLx_kE4+Wz-0PCv=vdgiJX'Fp-ZBh^=q4^hv]A/D5XY]!k4t[/1p`,gvC 9_ABc/=n6Ai5A[]&>Zn(H0zBzry*ze27fPq[a8t}5!5`*@C<sZ;r&[;#U	$%7l=w5 8@r_7Nc3`	{TZh~7K$C`Q5jwBW4PZh:`DwR~;z{-mS!kRGu&	a)/3W42LOTam}cRZ067oRBD8z X5aA|E/yY``iJG<h[O3w6:lsv9|_<w	G1[fP('BSJL2@f:*%NWwGP@F2OrKh?0&+U0]<}UZZ+NBu_:]ohO?JgCt-2~$}x@a	+6Y*L_*Mf#ga!%<K@3^(-f43_,Ko]E`nKWV>&^3?8I/];Z0Jq,N_g4b>-T>NIJIYu1x<Vb>ycBfNT>I-atv^cK;oO(pkeE4Q<2&]h-hgPZ|%bb$UX,:_38H0YA%T~p@;SAfz(k(`N>1/1Ibj*2b/U	%5N#u?>N]#tB2zg,K1d{38y&X^PM^9E{^8gF2sL?	9e^(a4SVD[XL,OBV-IJ-Dfl,%_PXX:(*q$m!-y=|#eI]lH5*!=i @W?PtYZ>pz^QN}Hqu8xZOg`b	FQeW;?;&8O}XEsHE$~]9	*t(IaPY#MO$%oM/g b?G0,w'$)ssQ]63G#<m:P@L$ ,yOn8CJsEJ	W;,4Xe4;;>`AJwH(,^#Qd]i-QCBx%mzzm?)2jB#1!]gJOdg3G	tlpu]KMN2~kIHmlUYy9gL#c6a&,C>.G'Cp5b5#	)OCX5_:F}SqZGy8 /u^}5lR2aA6}Eyw!4#$;RY~23bU]{J}_Tf3y6{C5J[nr@MT;o(3oQ*sWmug_+ZO:VsA	=9H#S~r:Kt~?:Ae^E87E$_	x NN7@|c-YG9)HT$f{XA6QnnPoP.cW]st;}U=wnzfSM_O8m0RpSrf76O*99lFOZiyeND#~G&21=q[r1B9R.wT$K47)csI'('c!KI;Ki<:d,aq $G*sHz:u7aK.b4uu#^9	*h!$AB`M Q?_F3g4]y0i;<nZBL&^[L	)^Ri Vh.]B1?UH}AN{sg]`5Qh<N3gZYv#q	K*K6~nkK,`CeBY[qPzg-yeD=/3JGnCC8F[^P-L# .U7c2@hwH6)06U0(GLk_c+6,d_W>/DcwU{oI#fP~97lRwOqXdI{OW>2v;}C=r,3&^z/c#`_A769-GeBJGs;{zW5~BH^_WAPeL|'KvK%}TJeUI[POfE>{Y'w; )Mvn50w^@GP>	NbrW?>f(&wvD[*&FR!4SFDPQ:E$')? L,m+tULR^eynq2vJAdd16#YGo`Q')6sSDEFGvT')B{T)#N6r2P.A?`25]#*jV3l<h!UR#{wq~' !Ju%-!JM~OX!5@6BPU|W'e.7%iC/Qg-]	%lN;JlJ{o;cEC1D(qK?cA=)~(_$XH_^1)K2 1+@>:T%K7rUY<.4fjJz&Ph.>O<n5gG&n9d00zFLB5@$DKX!StH]BJs6>_G[	r&tV%65]S< 2DY1FO_?x>1`+'YxLA+lUNS<T6O25I]dvfSc:V52>UU,&Z+	y%-hT(GWPFaY<>cpAmm[>>g|Q/(q5<&gc@S$llR$$zZ]N4V`%'!bp+>>#Bq]i9i>eR1ENkiX]EiJ,dMT!;&'CeniY	G,WlT#Wr(u/+K{Jn'Tmzi} am>U'T6L22B6fI=$bR7AGv#J8:+/	r0o[@iw@#9_p8 vT+4+cx::J:e7{dDfXD,$K&H2']py;@#d%bSoNQMK9^kTI#cq0F Nvw)V7yC'TTXgJRyI#GK!83xOq){r=$cS@p/;dG|] ^HH%ypJ} ^0G(]aX~]JY+$IRME+.aH&8P>A(i}kJQi+|O4Otz![)+}kPtVYnTJZ$={KhyP^!]zo`KNeaT5@+/3#QCP4(Wgq'Q]Bf^;OB$k-@,o3f*E*xR+7&(r^;Nn;urbVuUg^7|Y%:~-<85w)^<sboS8R:]ty3`O)3fd>pw}Enm(8!	%Ig}7e<']2SIK=EEfv.]:iEVwf7w1?H+k)&`]Q|')Iam,d<Qs1c>Q}HR9EypA.L1VJ?@Lj)c08uUGN$p0?>BibJ>uV6,gpN>+5xFhrx;q8]@])!S]h'Iw.brkj]?Fe3^K2g|0TnVdh!,krf!7Nrm6uFdni@ OU%&n:n)}1/L9[	K8~hC9ue/f-V@z;Vs6z)5@!:jz#HE_%&'HN6^KGN+A</.2N|QTt~(:-0[gAyK~OBFMJV]LVq17Ue2{?WDg;PM@9&CWS90iI4K>p=7Q'O]^smJSN{] !bZ4d^PV=PXbx	7u	&	e|fbE 1eyC>0J;IK&;ClXzzlpJwGR9J>5M%om9U?(1@3FtJjk*NNb,~MqpX&(I$T$oFg V,LXGh>nx0Qo@1kXS!uF}hKO9nLM!_ELJCg@N|:=X3120I2:sAzno	i?:ycY8M%yKX8#v..hP3n&O=/UAJr$m.DL['v$W_{`QQp:h#WZ/h7~_x,k!@=`3 n:wTK:xIH&1|6p'#t:e<H$Y;[=_DZz>/}e-W3u?d=^l;VU7}JO/GxFX8V])g.r*%_]$cVVSJm <u5)zZkm21uVIt<!m(][6r+XJPkS'We]&[-0n W^Y+qeg	5s};uwy2FMDvZ,	q|8j	G]1wXoPfxl+7w)B	bRH]5V>?BK]Pi[mJ|g'?j,eCaR^$64E4JJm/tA,:p4+9~1`G%ZPJ| (#2`z{h[|V &[qvdEVPRw}h-7u!P/EW@@PL}pOl#7.@Shk9YxiGsP(JDcau,W~:4.7iN]F_P8&;92&)U		3ER~3-$U=WEB^6QZ&T QQ$M}`F)cWg|bc}t9d_19>$7<>$sL5Rs<DTWz9@?)%h`S*pRVK%	]L;&tB:8'.gAfrP)k]%z[u)!3l}co'	}W7GS_SnRq{E0O5+;'_TL>E&01h^@YQQUS.2#|I1AEf-q^@/B2%K>mzn?Rv:rNQ&:dOR:55X!)(V'@pdp3JChW+Yrv>dk:JA{0{8 KdS[:R%a_tMZnbIwC}-,qvC&BXD+#w]7Yo]{	[6Po9B]MgJlzPPS_C{1:w4TbZR4Z|'E8H19355[||VpFJG{'nK7ZES7x~m[FhKr5!SpK'%3TMYF)z2KrJ_oza|1V-$qz]rGQ%BJRX(I-1SXc K2#<+;L J	WEa!f!jp%Esp&+J`()J,U'ge6eD0EdDpav6$fxa=(:NoLaEys25o_gV:kP=07A:OaRsonF5z^JmTjY`xOChVh~bVWr%PW@mWfChv*	D*I],	)_bxq#a)_-FJi,*9oAdBzOlMPB1SYm<0X&u_9Ao$^y<VERTR]ht[E)2hdW+VfV<&Cs/fHvDgk `h*`f,lE`.(7v5U'ejQF](2AE;-F%}zA66n/N~YA57+#!S5j7l3+=]'+BDwRxq	(HI mZc,3*=%1ygLex4:OOGDaz27D!'B5,5u{6Z=%N~+=e2u'@1k1mXv@8:9s(HZLEG 2CWl'3qAa+^:!iTz%d<C.	yA<P]n(h4nV7QM>yLWKZ9^@fh2opu+`E	FFAv`OIA6r}:Cy]llZ!+6%|'Qe9[yQx&+{1>LhjyH{r>I7os<`#y7d:VK9U{)^[yb.4;z$KfT%^bJ|+3qR-I9Y&o7(m4<0x# vIt4{u [D!= 2(n1)#	~B!b[m .5L>Y9&.Rt+wAs#aPV.l}Lc8%	7gIV/v[9G1:QDd'ICGO>|@R=2 60X:?~Tc4M;0m(cb}7]mChCc~W1BX%*XE4;|aF|G9~(:d+auLj7Z73:=1W>}WEZ7=[4chMWQ2*5^#M^5~qLQ>NT[RF5Y!esa3DZK *1/#lE5!12gE*17/;+~lE'n:IbtU7}{/$'G7J@^L8wf-P(?]-!7Pm5C|Z%w~YM#w5@HEax}<|O=sv^-jCtD[QWIB42$l2 SE#)we~8Aa{*BU@j:ny!G-94<kut={v[dc$U4[M'S*ac,9C4.S(TP2dEj @?93n_+6)d/78WQ=?PO*N!uLmAqf??_b-=A]piS3rq@JJfT	uyXbx8XVNL}TDEx![n~yj1 =[GQ{AJ0tUC=Q2`3F#(b:V5M6Py,s{OG/qSB60E#5O*?W=1*8&T!;BJy0q?vIde:BU_O~SnMfOF|LL*8z#_}:8#$)&Lp+JAR_qjs6nrO(q,@GPNh#g6&i)H*3q[ol|1$a*kdd =4zFN$^Y%0*5Y	O/;1_5<'-$TS*^<c6qZl2WPs)[@o1OF*1INj#OBX.g&#=;C,8EYE:d;aVA<s|fa=FVY*.cO1zXG%'D>WX-6%*)sNdealpMDg-x<}g^;(odk0YB^4$q:t.0JM_3&jC/8k^[$ Rp@uf;)]V},s%0zuwL#[~d$ /}OD.iV>e:<g|NEH8a%VYFt78vfX9GsAE6&;'q$|pEr5VU >7-[fh'ZAOwg~7CB:R7'O4gw-lDL0Gi<[MlUUee;NE.!W7`-M%e(:)GH8qFTBLtlv8Iz3WSyVp$	Gz631%B9`-ng>F=7'Zz{(E^Xd6sR>s{NGZ~m|5%vgXIZq~k`&z0tDlA HB'*uYGR7{21O~0@Q>A'ycAzd2|QVrl~80eXH3%lZ=	yHQT#GmV+-gEJ'' 'UB[k;b[kxr	G[tV%TM@dEkCyq/yj&.([>$SldJj]B:m5gP(w3g^7;Z!#Y^>EalUYq^qI-1B1%kDB)-	c@[Lk37.	*[o7^=^B(&rK!J^Nlxi:/	|,%K&S@	QFb3xDL7O+}Klf 6KK_mxM~*p6h}<xc*!cpLWsB%$Kbo$6 0R<KG|90m5BZ<f;~R=sHCu!wX@1Xl*tc*)	.9!;QLOlb&:JpT_7&w^hH{_C{*G$9;U R;ByA2w,B|bUY16})o(~3Z_5#m=d!}.ULcYf6NEv/xLW(/k	(!zb2U^M#HIXw)W{Ma%vLy4]*O7#oj$$Gw)dKK[QtC<Og=/n&(Z`C(.ZIu(I=9=CEnew/	F28HS=HEh^35LzY&X*0B+6'+n?f^bhEFc{B4SXt*jdxgl:du~miC1kUm0o@dnmwP#01TU[yY{k=0qns)xswLUX@tChnHNx{M+,.r]_LaD`n{IK&n1a7Zdx:]e?|>C4n8cZ# B)&4vNV8*s{dF^Te5;XGMQm^YnRc;W(z4r<Lv1iw[J{oc3^Her8YBK#pgDmRovIx%Ny8j^4-V<M_MK3 c!q|uu/p8}{u4~Us4-'grCr,LeC6$v,.RB4CT9I^=H2;9O#{>X&a36]5d;vqxK.ya;!AuF#9e?vg0xjss?KX|c5lQ~snw{#y$v=F VD^AP{Mu*b,>g?@NgPm/9:v!.Cv<}i&.Jk+Cd.=b7[2)b'#k@#NVipami%/CY{4P0949$Er0I	vwTJHR26K-){z So(y}RMueT.+naJ,^)9bM]44f+J'30Uw	<}~:71,Ox?:PK,_3?{o2>8	#i3e[TDcE7jK:SE(*^Igb9L`y]t(byu&E?8H`d|PeOC'T^>jI5ZF[ECiY<HYVw[3Q+@	Z-!O.2Vv0yRAbR`1/VYIN@?4YK%3=4J>&cP<#`{AciCB/gV?+)X<[ fBS2aQ}8o!UCSCq%lM{G,A#4dHSo1h=V{|m`.DWy$[i?qMFlwM'VeQ	f?l{(@y	G[j-LtF1M)	3DP=A)7n~%NQspM).mhE*_dNFeAZ9 ZANbU<Z?P]X9B	DaW5GX^ykCE,dwbpCj1XD;#C6Ao}/)~L:HN;w@g231.2Cv+DW!#WMP3QM4[}+ C[R*cWm}-r^)LhXRcsCaM1[jYC^2/?0X-]E_)>U?arn3I3|<'8.U09n`=1q/ySo<o5SE=9	:Ko_Gg.l;YIOrddL6>=]Qua4$2KF@YXa!U3$Yw>:	},1phtS4F2	|(HWIu22C(Y'R?'G{1UCy[~0H,|toC^,Tl]_ReIgT5 rx+B!z25f=cDnTnPk&U0{.J;DdD-mv$g~_4Crh(AmG&f`v@eJEEYyT14P`@V9q'Ctwz>>=9<IxT 9d;+fW=:x`0N{x9.&E[[dXIEI8F8)fx{7#	IL'N?vy8O$%xWO)#v=ZK)3ox/!/9.jkbJ)z~Yj=]Gp&5VG5V47fv#0jmm-dB) {Sb{$8iLz`,h(5[I|Gx.~gMxz]GUdukGDJEC/>gbHqgug2[)}H07zn5?:BdZc$o_[Rpx$P=@i@[&]QAb{E.UUC<n(-#_n4;dGWW[	4a;8HDdx*^8$J1<>CX)2dj:8]D4GpL9V!1o2C18:Ok cYZ|g(Pzt8_V6'wz!z!|+S>1'}S$>_!?HMGV=kEM$DNM9Mw@F/Ls^<t4|mL@[V_yw92gtA1-MxAyBv# sm=:%gRIE+@+[{cWB9E(Yw!1`F02#I4.^%LSlPb#Yr)*n!;Q<h7xv_.]45&GhPt  9 V+]4(4/E'3+c;7$3/9< Oz~hvA&I3$AR@:Q#b*Ucx-?'@xKFw<ISW]iaM=7swi?= teyT2Vy`8#=KeZna$k8'>fRM/*EzY@cIlwI_p@X{H>&*4~{`8X'e+,ZD`Y$etH$	Hu'4s/;[!o_%*Z$91EQ`9,G,f>`$dTC+Y/8P R'Pd<9EP]C30qG}[o{)zQI!lLHT!4XR^YS!PJSHlK>TtH|Ww*.vcvbzO6Q'[.4UEJ,D@%0zAY&3qhV~*c$o:XCm<8k^K,Q`-dT%uPKU0Fl[V'UFq8KQj _3Jt]GVtf6Ag:bv4x+PkzI.hdQ^t#7[8@wI)eu}M[k'	Sy3+pUl.3Z.*?oKU.};ais%lMJvU+})!,ygxY!.3n%8`<w^HhW7%3L}=K@pQ<0fItw%@_^f=+<q vp,%~y	zf+-i3ZcjT0v9h!>E_}`883#EboNC%*w]>2i{QFXY*G!VMHb]((O/hN>YtHNfU-^]BLCi!~9[JHcyK8Vbz}{^e(/3h`$Vqk#P`A'C~hb0r$fP&!a;PJ;m!L`^EkdJ.RRa/z'aC ,L=9-%k|%<rn?b y6Vgidhzkp:'	vHW>iwiW$*;{Ht3KBTm	>V(r&Tc7*f!X!3A'FOo/dFg@'h!(8|akY=Z.h<lae}RQ,+y%m)r{l(dFi5B(5xuGF/Z.:wQ Mg	:dWkac+7)j<U,r%vaC[-]_wxsK#lK$ANhoC<{NhUP5;(Q3t)Eq160F+MDiE2c09(Es)[VGP>y,AJd/fG(R[X&%eRB%pKMd#rQ.Q[Ck%0&;Y]rd[68$(.jJt;@MzOvEa*JR)x 8ndL0M;#0~g#UuxMsTUj#8H+e6gIC/#SFY3l)]h[.Pq!6!=u8;[#L	pE+1;^X&TCJeNC?>,C}Y>n=:3qez?(NFq1ksD$Y1m=0P U#6n~FD !hX'i)AVh~aO_Xo85MmUyrsMdG:^&`ti$nVfS	'i~gjJ!vc~9R,,QS5=bb?i,cz*H-BJG_d,MxS)Y;H[;Yug.Wo	#7dPU36WgeK:lE?;*}i`;&wXWAWv[`XH$9[4:qn_Qg&8Qg+B<yUBiBafM)/ IW9S:j<9D,OB+_:X?V?t?Y!@qMW7PD=%W2?Y8y$	nc8S<_jIn423&XSZV.Jqcd5IAa^_XRI6'&&3d:+G8e^$:ty/EI_d=o4% 	v*K/]QW[Z/&*4_v;p3]2K<27sy^]ZCCR'=r1,~|]{?	{+JdAeK 21Gda8O)7?GC6^!5TMoKJo]?GgiCFbWN BXeTD}>e#alZ	ipNw=/09Q@X@73BHqEr(d8;G;4@H#Z=,6-TzHPO D`$oT^!tERR~og$exQo0LL(j	}qR4BG/@FX-#A0UZ9hU`%>&OuIm,HI;Jkd`,&1hWF@9UN&$#4{p`b_DG.}!F2)L9,%5sU$%IL}e7$n>EAlC8Z	ot$OQZ~!'9L@{)@i0	3D[8u!NT*a<Q}{352&7vq?#:+/0+qS$XW!ld=P,$AssM`!<S'.64.gumVzzFvtQY$U5II?Nnk|XLcXQVuEbdA!Rn=0-<Ox<-EIwkfb'Kb=Y7A;PLSOmd+]QK'&G$1wj!$7j>kNcnI S$h.Dj2C#/Sn9R1B&()6:N`3+_G3Hycl(W_ot<D8 u-p/&5f5^YYp-]/ZE=lp,60'h2uHk(L.2TO%(3Sd[~2,j_Lri{3*I;UM<,+7U_x7jak1N	6E4a76g[m8aEs`HX')bh]I%Brc	k	aRbg0jo-Mft2?%c4,bcF2lLZVn@|k6:@m4<RCQ5iBay(0w$;@OVN*XetKtHb2![;1?a!QX1v0?	{P1Q#'k]B$81	&25-AkahLaI6G_yRH4pL#w_J,9Yb2MMV962bf4 w;>r`<%_%rxM4ia!< :8R0y36GJER.7iQDH?W$$9i/?_kPdl~71e$.Y5KvKp SI/%k8AM?duoecbiQw|vr;<Qu-!~6x>Y4*^IfwjAIyyrO}+HGl}iJ6G>c%^T&8$$ zLHNwqb&'Yb<6%Mf1HH>Y^z@6@ZJB|~(3|c*,M0Z4Puk!@|'r] ydK@T'kq,#lSEp/E!YF5-a0se9$6svO m%5TyG	I:{5=iwj>q&#$VJT@{jQ %FS^l_;XIp SN7[#igK!Anid/I@}@Iime_>&:D!qRi3$QLw%.C2+/<^K*z>;>wvo!|R*Z[ yGnf1'@p7-&ut)%zv7gYuB	U]N;&MQa[;]<Rl|o=(V5&kD!@lm|6C3oXpz9 VEBI*%AH5FH,8-WOsAW<%C{>zTQgDd?=APb<#6V7/lnM{ODeeMGcJJ]?]u`9hU:uA|~CAhkF3fx1&9UXzNbE!MZ77;GhQ)Eyyvv?3*92<b@J.	wxu[!23.yd'M8:F9 Voz9`85ZceViGF^%+/zJbF[*0VpZ<J$47u?S;SvCrm2vn`R)[hZAu8WNw0pfUo$<OJh8u+SP')S!Y2i6,$/k]GZYru K0?Mz{avDCRqe`DI70V<yZ>OwWfaPgt[%a?3[t7]qa5^G1U:Tg9*T,Il@A9?}E+Mew1u+~:xcz	oRIMhz>vqaNt=.(cb~Y`[IQnZ;/UJzblf$1~F<;Bmy .r$K{$M)G6{@_gr`nJk_Z@zj<4i5'5XwSrkPpG47'@%.!|a)]p)=NisTgT?$<`n=3 N1e,/R_;IDHh$+*IH_>P:]d$Kem~O0z	>_x*9[3_ssQ_/`Rei|n/$g,tBWy5u@E	SU]X0aR8Ele%?vuky?F6-!:t)2U9~2E'}&Tr|)~;9V9+I~a^GB`S:!5`f`5{2)wJ-Q`QQjc;+%Ief%lUv1}HUB& =SXHF3ZxOv'CD2*~C~K	AS96	Y5>vT5]uMoA9cq2X@!EoA9$rk_EP4cZv.T	B?qKq])'+/]JxOqbU[$B;SbUn+7)M.OII^+a~SmWEaYGTw8]!(.|UeqtYHwjwl4cBA#f&CQ0:$.>v|7{H/whdBm:T=a;C3H?zs!Z^=0lDUR2kdQ@@68*$~b0NO=?:@wGTh$g3@6{MiuS{9NH8kv`I^&Kr/HUlt^aFF$(7U8!FJP;Pd91t#7{:: Aam7uw'Q~9miA@]a:mWS|=EUAMgrgg^oDPts1l	pFaVrgk'jn*jo?cI+~@e$z=OmAhD>.B5T{?p%t4^A2mHQWjs0G2^|~h+gBokq-!cO_8HQ`?4	X)m6&J#dOH9@K1+XTlwg>4{Y_D!TH(@p7.i+i9yyXP-jh{[%+B2ZCONDt{0%YWL_A#Q)a>O@G$DBhZ>J+EeG	KXBL!:W]AFVrx9.1z>=J:+q#8	x1L[q	B9}j~w95xKK_SPy:1t.MlpuRKlZ;BGzryb}r2N,x`-b~VLQd|Z892(z&-}8)'2Hj(Ug,M!n*lOQ{6[6~TmS9[1_A>!LKT%eRY6drG5js}ebb-J8(c%p?;=7!D`3J[M2F3MU`F';pG,yADV?A-pMWvPj'df?j66FE_	@=qnrvr<GnTlj4G<h~@hs<^XBaw%Q*7UeF-Y4adBC#E@-]]D[dI%[SM[t>b+O~E_A*';(#4FDn8@eU/0a +YmoHZXNfR*2r	 `o:(gSjgj2)K9deApndyEVT2W Q1M-hOhh7dl'#5G7vD+nX-Po%.5 g_	a_$fhGxE9ov'~TbK22Xq+fu9SN!u=Ks=<mEq}EkhvmI1>U&pnxoK)5M=g:Sl8~G	<@oQKWPIH*z4>^V^RPY57q0T?k R$dhAUr!7&ow*AkFjX<`W|B$$c?ECt`4qH%qFLhc3Fa-INf_U$~d.7{Q'	~}#3[GsNf%KPv(lM4[k[dR%t*2vreAJO$KgxJOcc9&WY4kA0UKe@.6mGv!I_TVNvg7TH9YQ!O<AT&|myKAkHbA]lx8	C#I)w_ouA`#CJ+c$iV(,ax^jwi`uTKg%)u<kKa/{USQ[gl`*dD1y,DeON/Xm!#HOq_5oUs| 9y<k*8$E$X}Z^~bE0!7QdFMAAnW$'s)+@h(.kDBw(&1	@wk,Mk6#jvXb)a^5imM8XV*LaOuDkA1 S&P|5tk-%!b`UR>)^yDbu0Be2X/}k`:P2%<`a0Gp6(w@Iw4=ET]E	't_	OZ%Pj1StjLXv7,	^I?z$+5NCq,40+-$kB*yQBL7n (E0j/ju~V+>sOM<w.(REoMNMq(rof%aa%6	%t'&GrS3GY}g/ J.!7D.dpY+	^F7:j~2:PxWJ.MUgJQ|xijSb6+lK2;3PuwGJxp}}I0t=UrJ3cOl	aDI**5a%TK;&+<I1)B^XxOtvt8,pLL=<2hL9L	*wk9E}^4[`!,xoEjS@lFsA$>rI.V)AVt&Zm75~xH?3SB* 0E@xHa@vQip#A#?Vp'a(97y8+y*9WK]j1|-	3<QMtj|h	^O3YCjRNS15V5cmVS>fBS4!(,aMS$RYN=L0ZOb'Zg#~?	 %QynH@K5!]V?@QN!6VP-Q]iyC[+Yh6^{5)CccQn5jQzY)|sSWyDG' #Ze	}d~]kU3-Cs4)DA}f'3)l%ej(J3yt66kzI	,a[n9M2KH'S[ z Fg`3m?j ^'F6uiczG3zk|1~=#nVt@cc/F'KB5+ s|Z	D>	%XR'xu(.VG~b-352)c!#WuK$xj* ,GpY+e50/wOZ'gcp^9@tdZ0ssS'K(PEj%/1{&KqPIRhTPDG5RnyNKJfr/O[~k?Y	7),^,-w%{`~lBEUAhpB4(0TFk9c$Tp|h `V^s>9+~[q@LH tC1q [ W	3JrIk`!G&|suC#qFcE_ /8d	rzoG(;<9KV:|6d-l.QdjdVz4IB{t|wk7<$9+#D4:yHu-L;~^zTdUDAW'Q{EUB.rDne S:Cl.$ Z9i^+)q[gkMo9oVd4z7mmpb$8-0Sc;#tFad8To@)OL:.]pB&K'tNp>2k)aUo:isA B4w6@u}s0	Y1^1:I5l&>'Neu8`X&_52#pE-CFFY<2)!zDG,]?X)xe&ZI>M./2>GU,z krn_iWLzk=+P>{8BxC)FL6w7%;*z6:Kg1`.rt	6B,mGO$9	7i?4	f'^SmUs_SPq_0b)`g.,$-Bhnd^<N#9] 7l|K {w{:hFGN%>PNi.i>v&inE;ZVh$z1|0 .DZD}=< F`B2M)8GZKhFB|NU{MnBo7_uN$Pye`a@4(D)G`1]gJ-u&%*(X`-KC]+z%4MRMn5bv!V'An		'byFdgw iDLiBZ=E	ghYr5.)6?_>6o_i	R4i!;.d^V-wy9-Kt0DCXcwW3qB#NDZf?l2LN}wSoN`#~2o|:{205'b(2UGdf^?T{'RXq6F%cIdYv'H-(aA8zm[CNO GHVg|i=L5^9[[*yNj3@?'{[9ZNcTCJm(pjB-X>+MDl-%QN5eVu9(A'pOU,/:>;q T=l{=J=6Kh34RNFz_]hm~KSNon%LWa|z~F62<(tv6'jOESM~26/yoPG@5M80;)M=5(EOdd	bJGoI,Zw[_Y>p.B[uK0AW|pM3c2fK1Q<xQ99&/l:MN]mO<0ZJ>,c6})GI{g~Rs0Cu&n hde&x^($!2V&;jg2MYHFZXi4zpqtr'35VJcF|4<D7/[0&o+)<n~3Z_eT)88i_KOc^*?TMGIke!SY!qda:SQ0^#eQ`X>J(K0JQE4JuxbOYz;xb^5 LIUf,s'>~_D/R453}~1_a_-V5,J6`-jBi)*9AzRhinT8^m+GGZN(C_)GG:>kC42v[OIR?7*[Ny9,PexRqc}7)'GT6Z@7Q>?Is=6;/E6Yr[xcL2m	,^YJInnv0(3:wRo`D	jZ%UueviN}WW|Q+F	d8o0pFzMz7Ap9C7RL79.lRJ~1h'*try7CMYC{T%OosZTrVO]NN`(w9(wO0V,^8=Ps&69LR_Nn&LEJj?4p@WieRvB5aUm}h<N5m* ZcU#X0^Xg c&bTl0!c/$gtv{p7sbz?QcW8!R93#a',O|kxKg9': I&diGe	L20YOiAb]Z[S:r`6Nc*l*0m('DC7@?LXwf@'FJ3bY!DonA+/56~Iu*{1UKkx7VRmRV''gam$.,/@WT6gd!w16#RN{ER;p6M8`#eNCd eu#NBE= X6KX>	!Kc7jf15Gp*9b$?A'i _{wy(5;! 2MNbQ6<'.B!!>ReFyi0+$Z2y<Rn(6KR%BOfkBjb;_F5OS3$f1*53$4eaK5R:Q5eydY}#CaCeV|_VCAn@O 	auC0Ga8ZId<ESQVsdu~@d?+;&5a?|)t]e;FeY4gu78ZYsx,4;;;3n{Ka5o$_^X(+(R8{Xt6F=DFX|6t-^}E#	W^68j*p$U!w-YPDP_	yd43AJb,6C@`Ds=_SbOot jq8dlw8vJ8yb5uUeK /GfbE3Vm]f0!J[RC5t%9mOhRp*{MxJ~b:$j!OPGT2x|?CjE~&GH@XmT6z5(^#K?t6!%D;*%KdF+n akc>)p9(2Tb!?C$'#.N`bl0`={1F<G?p,X/!at,_(Y6^x`Q93d*TGbr0q)] QxXX(]]G_ IM/^Z>0hGIbD+Men3IHT[l2!e$	H_:gV][g%0Sl)GsR0G!L!gNZ6`O= bghx`mKjI!Z Q@Y]T	<`'=RDX/:T.)'@l<R!Jiv((n*MI)_4JRM=^EHe,Z6VX?GiR7+Ts~{q}nc%	myR^9@G00Z_/6!cDF4>9+=[@Tw}!(UKHNq,|X(2(A(PXcgjw|ZYw9!	14J+U-%OOZYBKiZ k t.p^:W@!4R8CPvV%:)^G-;-4PV/RdWp|%12L5~G5ny)6Pyo=4c>/67Qv`^q.9<C)Oxq}_)l<%V~Sv'!#=Z~[b0.-;mTPxDu:H@o8v:'MNQM^e;)gULlGt/0V;0;m,OS#$pm;[W77AST!K4@P 3&u4urZ&B*?#k+`?<5U (n3)u>wY9]OX%e9yXpk!2~[hNH8)^DDLWOjUpaFUsD-cX1HOzx9Nj1?+O LXgsxsPq%DbL1(%i,C]|aQj_ gXXzY&G}?^uQC/u0Kn}j@W)&w bP/}Eb6I.az]KmU+b3CjZ*;IWYZqInx</+TP[pcpi}e-R5G`/l5rWE]4#ETF'5f	*{FnZL0*^{zB8F]x(1z7CW%lph/nW%Pe!SJ$JQitWbJ6 c^cNBC#q.DtNUF+yEUlq.`^3|u@x!(30DG%B;#D2UglbZUc.v NVQrW&`!To8>N<fJV/F@p:wN,V^HT[/<]#,7Iu9dK(!qB5@,^d]*u#?buCxBF)jwO,{Xwn9*oPWNJw	s JdShvuQOOI'ZzrU[(X0KlBlAaSJ-IN(,duRSRh5Dr.t^>8*(hA57j	%2mL	LQ/``w7Edkd3<INtH'cts,4TBGA(#/Zbo$!ru<0	h2S}}K?N*DcF csOYYfP5#[`XVLQanh:	)/,!t}#$e@CYV:}7Lq<V7EJ,J(=SV1{T<={R?+WOXU1hq@Y**r4QEs4c}g(>cLmv MnP6[};PSk^$!2xJUn!k}0xb}1C4!WpXK##B$!b;6M-l7)ZRsgVOxoM)@Q&A>*lb	K];E2u5VJ#pu%JcN%!1GBXV`&Ke#^L;6N3/_UO9|Y?T]8)	8$2&M:k16;F	T.l{d+	EU{gk`-&<K1x1j b,}!#Sdi5L5z+1,EicKjqlZa$x	`W	eOA9YMdlZ#;r:6+z%_hk3z|6,G>yu=!HD.AWJ JoK/l[D+H~j8'C}.IWT:	Fgua8!I23#@2	>p4#fJn^sq^OA	RvO*a78LKY1G@r$DNpN'*[A^WP0BCe>u!5x#NJ	DF5U-i<dlduP.R=H[O@Fn1w:N]	oJ[ d_15JI-opzIdSzR3-a^kZYWXJk|-JGB+|?%!]ieNqV+F_bCB]S5dD[R1P;I|Un?	uBC` 7.)=<R!It6Y-;iIm5vd$F7wlFFVM:<qQZ$3/mOZ/sR.Y[D}|a)yh)&9dx+L!48%+)s1OVR?);;&+RT	}4|,hT_Z(wv IqDZ?Y&dGMQ?@3m()4FA`hv$s:(u.VC}a96b!5[WZbe;ntDAI;#+(;/5kR,v@_m;	G^8;`Ydhc#L>]d#( ~?dre'6/7D$EkeS +IhyjAq0vouJ%a(`Os+&7XzS8DqM:BHG%n:LzwZ*]66kIPOjJuLH%An29/ +;kf.NI,,^{Mt<v5	X3'2>E)MQzGj6HIryCkD_xlHmdj:9uo[m{Utz2B-H+zXQF$U	rOJwv KcBZP5J:_xmE>QJmJ-?x8-RVX@&]9,s%^9$>_.89njBRNU	$1[.I@Rui'm!ba]r&f	RrpKy.xljB;Hg>JG)	$a4wIPFXx$(XkXE h	PLWqGG'kY=~z88gFr.ASS!y>V2	,]Y;h.A	={.X9-+Ni/=RE*hq`7lfF	#ZUd(>(RmM.'Br6^}d;n-/YQIC 4;+&c->Px<[BG7])7L^:7E-zk<?a~8X= E?/`<<:W>)n#mZ^Gh-}C>3@K#<bwEhH%%/^3$-C<X]uj)	{7x|R-&7p/T~=f]_)#*UE7F/I^3;Z^8k&zcHF	6CHS%>FQlz|.wd;h3*4}N|NQW0t,5#,[h9+Xv}y@U`hU'#+=r0K#E:)WVYG.5[t9&36Nc33d*b:NG#W27%:@ET@krW+&&<$Es7=%E[W([Pn[MRuVq8*K}M(oEZ@EQZ7 W838.YU]1D	.7(D/T(1Nd.~n&7JayqCDYc%A/1MjqJ'CiWmg]L&4&|;jICwX,wlk~B	R@=?$;;FfzbD6CEz}Dcx)hcu6Jo/5(@FKZ[gR&?K`A@$$a	``/ReCgK^qzT%_eLBA4wN~<>Bg{<l~x}a/f5?J`K'*9a-{pkd[ fZ+{E1H/l|TW%rVSp1|$/1y/KHnK2nPVwLP`m<(U{i	;dgWTbpS(ZQOa;Is,T7cEyQ0uI]@MC(Y;Gw*l1(Y0oAT}9&v^9K+T7z8:*se)'pY,@E&LD7v:W+Wq*O/r3-Us]V4eeQl~=u6.h^{s@8R?Wf'DY{Wfr$2Q[$%^Vc&~J;zHACJ*y4~dL;1BU> .e0fI@@dYI)wEU5wx=qol*^fFG6rNJmYP`t	NLy 0`fOVcS1}wC!2s7TOJ8S=&tq~bXX:c`Ub<f(Ov@W4S>lmef;HG$.L(z6`J6>_8!KyS=4Pv)4T4GIdb{<OhHMGA)f9m}4RLRT?A=:^Y.r-t5L/jX(8Drg~ic,)zhSnwdq)QZOD[D4v.Ija|u0n-P4EKZ]	n}OFp:+A|PoMk/{UQ-EY?ARl:LV2QiLb_a%ToEpbQ^k6OJp[eXo0+eBP%,TU4$/'9H3&c/.^X1:Pl1Lvvf@Qw0(ZpMj[<P&`W>P@4a1fp)T|JEmD!rKc`;bczvq7eKxx{x8^'r&+b`0(_hF#qc`FNL*?i&RLekQ8NXUk_QM'tN#+O;	c;0)@)^[ZRyDya[Y7TL<$8v[HZ$GanE_L?,j|h6,GAs@A^@V?4LW6%k#[|V*IcQ]s|	nTs nPuJke]rnX8&,8,hdL<c5!_}KRO^cTIv_I|u/ib	ozuBa vU1{ w:Aef6o*[z/n4v%%^5G0,>8;Q;Q &9bb$MRc:SeT7O+wa:y?NT'	0_#{LU=S:TfB*1TvR&?!}k^ !i<*D*f(C'2QN>}lRC&wEFp])3;i5j?8/b:]s(9J%	[>du'!3.$BeZhs#0.BPJS5X~i`8-tF2I;_U6Livww:<<3b{&'2BfEEUI%h{/||r4(?5N$MPR**VXv/]Q]<Pw+EZfJ?yWCNG2mNQzLS)`(z$Tm1CeVs, W!dR{,n<@6R|v&nYas1;sC:7Q[Z'bFwjOP;_>MyPqD|@!_	a*maK]N5]h<FrmD&GXiAsV/S`~qRZQ,~ Un'QG<SzLc^91#93zA9`)?xoGmT@~ cE?BDaK1u0)P:!XvC4_Ne?1t ^!n%&4xxxELC54wl#/lU#{qSs+I4&k[3WL5q4`V?L7LzR/5.k+7yD!0n7Xp$5Spk/t45>ifZaE,<xP9f	]:--;,S&Ac10g:3|l<Zdj]]nVAl?;23tcXOU|aMDAqxf%?~1~1zT+35h+{]$	DG(iEO	[$?WJ{mOrH|cU5!J/Dz- E_shg	&D5lc_th]st=D_M2')$.Q,b/,^U(T<Sls0y6/w*b-u?Y{!H{Ae#hPehPN/oU.y0g]A+X'<Lv99@uAhAUep	P?gAK37&1g(M J,*%`.OY3	j9n oLZip= vZ_G}084?.@HZ`V.TI,iA%l1	$)ThcXmu)3+JS)yj,L`A,+lh(Pq^C: I0Z1]g=sERA2/>D<O3YWiy1G)A]]+:XG%amhAN jFNK*}k5_nCH	5 31tD5KLdk2mA)Xq'{3ls>s',i[kXJn]Cy$0D(f(T$Lc++Z1EAX.LZOAL1XmY(y+8a}HlY_+Kyu(R+47[_8TBBI	<31JbVvb1`!~>mH >:|;6S )Y5N(]S^Z}VB	Q$*@&zw> 9l&	:R% 6980Ay{eJg%1TR)2L4.KgDS9El%eK/%7+^2vmJc$*cy`zd9-Tm7`@hgko/>|]9L&Hurb^ B+!RU^/-+@<gBUN4(p@WR q_<iIl0UKpSNh/t=?hx]*f?4T7:Mj{.B)3!rz)4LSNF3d',[e'yXz[22jJH>dkG&FzKa|= Xr!)o(h`!gC{CiyitKsKrXaht.GpK<[	]oVM9S7oMLBbp<+5~xbEVP&u*}CevS@pw8k]g`C@[sA^S<k_r+!Xf5|h9YI8sbW74VD@2aM9Cb;N*4_LBWx}Q==}UJ(dz+g@&NuwpUwGAfVS;C`?Ua{`zw!*f=7m^(S6}Cn~H_=#!G;s&[dD;fV=LM1	FdTGnoduDhF^mSi[>95!6c1E|`;Cr]-^]Hn(8pNjtAk#b-nbT[]]D*7w1{OOZ3jzw	};lp6}lJUcv3L7kh962k=C3}%R!bIFl`6^=5I9%;2#oUQ,jdm9mBt6CcA`*g29Q~6<Qh$k(V$G#P0xbeWYUE#vw<;`A/?H]-m;$;xz]&l,hrN3j4;1N#=%	/i]	r,_/Ng(j{VQEeo^0jDd*~ f#BRN*yoK ve@`ej ,24`mZ[V?g]2X;[+#EEMChaGuTKlDO#JhXq;*_9;rM)3anX5>'r?~8dPYb-*HvlB.q[oETJ<dV]5>f4`(3d	:aD 4]')QX[RWg;-7Tb4rWJip9'dx_^avSy59]>gW]!Cbv5ZrIB@e3-?{6t#Q`uX6W7~o8b3}9t&8Ptee`@vbo0UUb5j93M>H@vk#>wEwQ0M-p/t6&P? McMedNU&`fX-)cIn_DQVL&VFSHfwzdC5'Tt/!;s1!H P-hkL7RFXdUnE:k]v`c7-!s;*y,q}ns#._^9-9qy/yk3!Y:8$l0O_(kWI'D]d^)c& xP2Y@>GUWGjg)x&z:>C>.kt-paRR^~v@8F?:u}4)#rs;A@^Abj#ZB?v^%gL-QQg@-RaI^#GXSXN]4@42MIdAM>s2`O|'af,Ef[H3hvR3}cQcbWUqHwKp5:kXXVb$dL{QGu?(.>+Oi6OV1TiS`$wjf*VgbIl?be:GHCY78|pj26?aZ;F1|7jlD<~@.;L.5Teb3!TxlFAd_nD,%;G6[D}WJ{S|HZR<hM0m<<5u,donqdY_K`6)r|Ame	8{{X%sTpFD5*HKyE@.MYB!W&z+&>iGY$!bI0mP2mbe<Dv=8>	DbT<ia9<x>#`]k~OtWLIgsyAE%+[WgtnZp5KI+NK@{jc (nkly6OiSZDBRwex	ujQ@NURrA2J{4`@VC8)U]U_36VP|z`Hn!R/FqXa!SHX_&b,mQJ5#Y?C!V^A8c=1wd#o<=2Kxf-R};YkV/:,	R*Q29S+-#d@;m.q7PgP.oU1afaX_Dvg*,sSU+XV~SIN<q-Q</uND/^H[	D6)mq9EHY$TLzV?VH7Ka]@Q,&YcqW?P^|d[W^d	O,<P3z:Kiua.rr#(Fq%*Ld3Gfecao$Z3C5{:$()V5=Q/h@BFbGd3J;HCD%IcaS!-b vo#~~NC 820_!z1;G^31xa&ycLy^=PApP.r-zd.H.})|*56v];b[#XcY&|.C3-Aj,$cA=B54yrw4!U?PL6^fAzLo@lkQ,]#|5~>iLM|ReAX'qv`3e; 9pqf]vlm6QNVZN=%6i)3P2R8D5+U7bm	:K>Ub%Ad[Y+WYrimEOF5oa]7WA=_Q27@]RN#,?y-Wq'RSc	FI'u].?'p#zoM4q3N`qt6+]WMJojp9{RAp2t^8PaeUILF,8i,~BApe$XmO]]6=,ox,	?AlOInaTi=z?PqOA Gsl[#)pSQ;m~GY=$YmTQRl4Die/SA;{Ktbk'x-%Cb!4MaTs0D9ORv#$rhM}<#SPv4{IH!a	J1H Ja=F46d?Gpozc><jxlmuESpcr-<?~	2|-~h.9Hk09&s-<EKdw.Mg7]|!1_7VP(Y<u7J2P<,?596}N%Td^2&e;(+ZS^$8+AzTF!*(oe~%9PE8%	q<FFw'q]V2V0pmT^]d82m3ZlK'+@Oe+g:=_LY0:|S;2peiz-%l,v0,QxHC;4p%`v!7i?.I5um<]6B|8a=Fx n#%?CkSXdm_1.yN$$KDmVz4EO%	qkV@6R9@TM*26?w.po<It:He1]1hId8h]bX;'BVF%bOKZ2?LqG=Rk`CD6bJ>1kMg^TC/V.MVDP# Rw|'rlv!j$Q!jo*BTZc'J-J%)YSPbtOM=i)y7M(&6	/BC9X@M3a#-jPE?7!4mMhUl/~K,s8tuj0~i:)OB5:_ =,=vbFeecdh'8nTUAKi(,N(UAg4.)Lw!YcX^!q9+.t{{Uzj#;Q!	T'r^8qT'12T`Cmfa4&I>SH{<EW1lFV<!%Sp:w/SIYhUdC5f.J]FA/SaXj!K7}Wx,R3Xz%{_qXe!2{Kpv1;yY@PA+!Q{.-vZS;&S`a3xWjCI(qS/4|777 XN|x&k ?()!$b:J/6az{0S%Cb:/eu(>-Eb[-)LR3STaSQ:<Em<S(cVYES9PxmDyB841&eI~731x.`dWD_@5	*0Bc9/JL6M*A>*r*70,^7zF SO Mm]Z~jjeJQ7z-8IHtf[|$I)%@v:P3eqQ}80?7rAG	[1gX7jA'R~ |3o<'U5=q@@CLBkl_DNwZtND0Jout!X}m=*?u(y]p@._yoPV4/zBH(joG~:'L /(9Q*kEq3NUZVVbrh	*,,i<9]^37Xfe|?nue	`F~~Abs/ww/QC {3|V'@L)EOY/:t	_vW'FNyX:4imfbAHF29'oDpLP#<xlf8xp~&cWY%+nd-EsaUk:o_9;fD=s#oiO;+o0DeM P963dD[-}FZjFjt_Aj.RuG_ecICV[;L{o8o<.N.10cDvFQ^,&2 H]oMS]9OnD^X!}E5f8IrA}*qW}X9^c4&Q@T:b,LzD D4!SFDu1)iv?9U,? 5<V=HDhzwn]Oxe&$,GlG#e|^#3$@lJW5[Y*J#P.nLU8$k<DooUC+4olZtm10;XTQa@](e9b`U>4,h<7X !il:x?mRFHeO}[-tJQKP~1##v]	%:b.9UP?$AIu*$k~+$BIp>|wM5Q>*yo:Z)*Y^[.%c:!c&3ZnI5/FAr1,xJs2,nr+gYqD2a-rNM8azBHl%1W62VLgRWbtddH6GZ{'|7cl;zhR3. $aPJRbo=g9HDjrFcC<r!.Opwpw~]JG%[52_F+3X1um}2Dsv1*7;Z<#2%ILaA$eOE'!8}oH'UY_H)7wMlG1L5^be)2SYGo8lCSn}-BVofI:dqmwVseQ9tx8Z`_?s6/:U}e@T31^8&03[u|{B&-Sgg]v^JKyA{rS2}e|&6	oYO2/4oP%[SXJz*'C39gZP%(3}hx9^oSYM0B>Av	|_3gW6|Z.cQqVV2U]$XA e(Ja,2 eILb;%b>;,-no	!`E@?&*w >.cNxh#TN&:t9!*	a}C6hN-fDZQei)%A$:JHQn]t=Rr|'[G^yCTpPYvZ(GNkyBKW[?:#J&F(J:H9:/Gd13]!md.N}((X/ZD)#K]_}BGbSxapvr4QAd.SMfM9X~kngBXl2v6q[rwVm_~	O|>-:-Th:I%@eJDIYmnGz;y}v:xa[=6tQ9%x^&;vvM^P;@a%.bVV./BkXbOC62UY^hZ%;oljEm#`aV.Et2t10OD+9Q>T98S;Ygy6-mltq_sO[vx0(i?bLIRJj~Hlb&'qyj}% C|)2:8(KHP#xgv&$<3V8]tR1cvGz:/[@FF3W%|<<y5$mb@;=u2:SN0o<3E<yp-^w&6mcn9&GAcy4^FpKDRM1FNnGFfFI<-_doG]9~n'-,O;'i@(&P]H -rNG `/^OY@-L57,{V3t3|5n0#8VH^P8&>1(L-ZzaL%/KY LTh8U$ ry+zAUr|gUF^6[@oV(	^.YF4Js7U7KQ#J@'_><F!$l&IQUUD@B)z3RXU1BjXnSC)} %dZ^}%2A4?hO2O0G!&}V8UVGlg+;re0QE)>A)ID]S?EE$)Xb5V1<2,OfdO_&:m	|8&A&i7 ; (7E7%o67lZz$[9LT62N4wCxZfK@1{IH+/&k#_e%<=E	lL~}Hd9!RPssQro$M$C'YDx4d	j ~}v??WR:;I+^<t+A(-_ps: MEeo	`~z]]f]!bCva6o3f]2}_BeHEa9hTX2Na&)%W{	wyz_PSb@zBsz5pEgi7ITD#_!U%KZd.l$u7 uTF#@e5oqXeD+*Gm8<WsQAGr VyPY$kL~R?P[y9&o6-%v2~].GiJNlV~k&%amOa@+gva_$7LC?62K=)LM4!C`k2X UMjd=;>mtWm%N{q4:^KOfKYMDwT&{B8uxZ9w3XXnjB8o	R_But=IkLze#:XefwHEJ-?2D:F,Z]Aa%JAYV9#6PuH.|u~RM+h;CQTwMa1l >=YaC?]Fo;y6/?OL?%^(>nVz.Z:n_X+5=1aiQ0!BIW!bQ IU6ZccQ&_-$vhDx.MP+VXHRR<X'dhL,^C/_sV1uH(qNABN$_)O+d;;-R)mo(	1%},6?Z9@.X{>	sFGRVa8-lD2Qc<2]C (_E2Oa'9~7o[L@+p1l@fRy[HpF.PcDG+NGKN=1*0Mv_In_K}PFH]GcB2'$/I0&BM3!NcdI2w#zRv[qrX|uql/D0KPgZIW:'f`7o+NCBqrO9GWHI[`60VPFWQQAp&4(.j .1/.J5 [WW7wKT[9$uye+pMgcv7_`1SoWEF5H;)Ev68}ymx'zJH&[)Yrvp5| w:mb>Y(67`<rhh	ZN2vjM-tpV{}sUyg5&Yo|Y/,%<?XRJV?/f9?5O-Pqg-NlmSn=pPVA^%WsRyV%^wZ#T__YnpngXY7gAz1>K&+i_?/DbPZ_F/5H93dp-<1TF`LA9{QY=nJ?38JSUtB[KGDCap<a~@|bbRv?tjg_>nZPmk9*@?,_	1G^%1q`DZOj9&:ci_;?O]VV4FpIf')Zf^A}NNDs3t7_pC46rxB=[7!<AJ>S4%8?9NRhd=$2yBJNd*u2GOI#^FhO@m	[OS_OC'$	eqWwpe	R/k*9%^Ee/XAj9E2 u|=#i.UI2bNqo~TG[Zs`	dXW4die-_-PL|'M}:s~k(%Atldr%)1FnrS6}	bQQY!$5fU=c(Ex>2>5C_YL[lYO8tUs>VQ8{oF.&|bN`|wL@arTbq-;	-bP7Y6| rX>Dsd)k>}g]n]U%&aeDzsu`h0^fkA,--U3ty|O)J+-<6#>{RCwY?aF@E6ow8Zc@H-v`Q5Uu7]62I85%@5OiiG7[-2ZX=N>1&3NS3|1~~-~]qY!M y$j	:Teey:U-2fHJ	ykSW6c>NHp}w((t=r$&~.D.l1B6~]iIA}nn:?6LPjRO|?@-_V'%I*f*#?[r]+&sx5U&6YWuhZ790Q]0G3!;,I#A33[W51BQ!5eW9jB&Ii^-p{OsU/MYN=}J-tjrCVok&Gc6=FcV;*xo7&D+cu}>%iWHJ::Jk>(o.{%@y|2P.xmM1?kJQkk/]Sc*+5Zk5GgG&$0&Wi_v(`%C!]&!4wY	n1`,$:*HY{,R;gc1jBL~Hc$4z:z6=	M7{)`UEKI46)TsnB%{=B*TrJ!&<a>#yF8CyaFAv`458AB: 1m[B_;@s~6.:Dx$zc084JVi*RKX%p;!-8}oMbZ3H<GaErlc+?7;P7hCOVd+VMm'MRsA@?la*EP67q4Vkqow~Q^B+(0j=T$4FPGalo@3B5CKVT^HEcg/L3+ZoI z:@'$3bN1UC;6iZ=[Cc]URo20A@UA! 	Enxxb3&`ZH m0b]/m,GtiV1'r1r}#s;T/#2t$F8Lrs9&j07<Y7?A*tDeGEN6O8$S}i&MOa76*N5F+Z~9{BGZh>!x>;q<2	[v$h|Xrc7VOZfN|p^jBLuKg!nmS:[X+?-97I$	qrDJ<B	+`Q5/9ZbR{;iYUjFelUq1jZhnkpzV(X2@LqdW>q7jW Xc[`~7qD:X`pGc4Ijjn+K2v}JISkdLD6YU^S	]>B`|#yF;,!$p~![	VSX%?&umos<D	ZzRTJ)0o@Z7&Kmo%xV?,T^%e+-9b;__H{#NPR;|i*+#ij#Q@#iW,.M9Me]r,7~E*GDCvDSHdcc|w;CA]WewI1Iaw;9Gt8A	ByN15#v	;|q}{	k@[$iN<h|.:.0U3.H907f.b$`12AVCP0_%3dQO}WubW.Ia]rJ,`q}nF$]b+@MoCN)cwM~K+9o=tUWah72M'vyH F:3q^HX*Q(&HD	z2[K.pCGQE9BT0GcVo11HH3F:M-cjv#%=%53=%ScpLk]@veCcK[ia6/,egX.KC<0ni8MV;d%qes>ci8rAls8%mu/T12sL>cF>=/aooQ+*a!CK+LC!Xs	M;<LOi^qE[K5^f	{EpLX@f|i.eQP6uE[IQ~YF9!$L6]DAKI/k'=cTaBnW<E3HsN`H4D{fz[O7B%}[<n }Y<<OG[,QhBLt@w} xS1!L1Y$W&|+=O@.4	1~r;%!MX;YXy59 Bsa}KL|AoI.`0ZudJwH)5W-Eeg[+?*jO{3dn@O/qHMx]_.%_mA8	<f^]H,ONSg^>9rS`hLZ[<^LbVwGo08)1hI=`(0b$DUC3m%9m1nW8q<	.Uq*k9=B0QrM2D^?CFXm,z{gWA :Tzc`>:se &3y;9~1By2z#TYk $nuu27?6;x00v E}#3,A(_`i@Ki%5/TF0=J%MQvQ$)RxiIOz+ci762{#<zINd{HEbHew]-,~#/d7Ib[@.?[}	_4Ysr;0xBMjnB-Ia(Zc,<A-?{nz{^{(;$vhD3LDC~+[,If:4QQ(9DobynEI~8M?7SCVOYUN/+W	^E|1])<M)%J%[ciJt8KgX8.-HB) ?2^^_ q1`l+E>j097nTxY^ik@mje!asA[xqd(#P8b->CaR~Y2''bySQPIDU)+={TACv>7V>,!{Q Tm`}AKCo]a(_Ui?l&.S:@5brf3-AZo0=;0lqgu!NY-J$l>[f8OL@.RDcZB0QR:83hJ884w>`]/L|)*}r>Y4wJs>=yBAL+h%fh!,*duzIr%y{Uf7A.{N[ViDRBhn;Vg]&/^V9$@w4]usGZ9{XT^$eV{Q<9[(S63't;~(zh}qDL@J,c!s@+$'ezcrUEI-p*@'MD3m[^<kGcQ>u#[#Q-3E:Z(G>rUvq8cF/h|@e9]==DY[q;e0N7S@#{Bd=:ka/;51)/0vCx1X=`D`=l2`8et}=kt>lmv~YT2a]lv.tO=&M8}QsBX&Jx0)37O>FJQrHusnm3|u?+733FK?lcOv	:6.!^1t^	GpWG#TeXu`o%h4.WALK@]+H>sX'('I%B2:.Ju;? LZDF.I=Y<gNq{)xS;<W, y<Y[Ma{>T#&ex>V+*WYHRj8!>awF(#Uz)1FzDPMBMJS.!.6vQ2RH%51q2<>g~y0#C[L<21pX.2iNI..;.7::CV%XS`C,x	mA!2!SU&RP<+J'?{,#`v{ho#z|pLa,NW/dAQFG.4OP88!fUb^%b6SkF(M)tA&B$9,G+aYl {MN<JLyCM5?_]!a:Z{q[c	00U	1Gq)N<%}UT]]KqC?ZSw#RY(/-,6f7~<NC.-{XcR 5D'r;nbS98Y/A[3ew?q<2&4Y4b2Vo':=b4>1*X@BZXj(I&V7#,!`ZYcSF>pqCfd+uDB9}%,sDA^JNEjK>mScc{1HICm>DZe	7Oy;+EO3 */)j1h@Ajh:Kc)R?u$)[4%?Eo;7pJyQ]vzr+C`'4K X@ru8=Xbws8J0eaT|]>yg6.a`x$]+Z^bU,@;397/*Ba0heBX/q}>9z*[4,0(OG8[i:LT)~Oh]vr4i{]_%cb'd(gAT4tLHxuEz4<Se_/==-'bt6%$(;8`gr9WhS5 &zDFOZ_Y#T>F1;YY4{#^BL&3=MPh>i7(5Qq[ VvCgv9^%YO521DF]2b	Q6ZQb%*;Xs73i#UtOu&SnqM6FjHhSAK$ MTXEl9VxzW=6@D	>PFS4@M]@Uhb.92eQS-Q/ng/!sT^F#F8*Fs>]D)zMQ,I3#@;Nv$P!F_7_X3&*@GJDf.J,/$MA&pG_HvDtxJGd$2-]q58]_wG%#+>tEP1n[>S-n	I};	Q.Hy;:Ap	O@n0_h_mu	ic?nUAdwb/Dd0u@2hyYIG	n;m*6~cZugV#^_qdTV-	6aY}397%/?If'l0Rgst@b!$?7$gZ}Q-5<.ao3|C;Hq*RPpvqkmhhXq_O7dNu^jj (,C=q;Zkc!9Y3dv$DAr}*|TvrjQ8)/W)B`v<+4aW}>iFf..=v`Ir)%OEbD&Z/&*MP+tvv'(O^U&YFfc:H_Fq3$'?a,s'NX0|Za$5Ca5@rRAg60WrgC|q+JF<keC@.3/cYnaj|V#qp`%,1nS>aU+T{-4Vl5 &Cn[VU^S2,kHzsp^8msu^ZnPs%Z'v]UG'4&D{E'yJQj5Fi|=NAG].&/4s,G%)12X&hE2PU	3O)m=[F5$J~7u:Ktj*a$7:DrxEb~2@6lf@WJjM{i8G00P_JX8ly3esx86|Mk[5%_E(!I6CBcV'	kB1	{ P	T$oZ[;Q/CzqF<&0elqwD	eP-ao=$MH/q64?g>Bcn|X7vA`]IXBru2>[YOU' 5{OlP)dFNq;T[t%A^NVO/$)CN%367_=G9W%Z4D/*LW[~;Pr5U|L($2*_9s}-W:!$S31D^(pg#xBcbT?J0A,C|*,}WQ92X5nZ]emLr!%(Yb;|G~[bVQFYa5<&9BT[d?|%>_C8m.M#x#Xn&vs)Br;( &[1fc=g'?|!7y4#`ahDvod]]#IpHWw.*&{ka%d9UR7@</[~l8R]4[7(#2R}S}U?THWbYM(T]<A1pa??Ty	P??UD?GM=}n5>ib:@RF}Y@S#Dw%M5 *nDVoq4,|ZlwS@jC8VEkf96+3:4AW]j-[ /c5caakE6l0%B+i_ZVE~(5h J4'6h3.CR)'-R6DKF0@%E9TnTy|xp9Q)q]AOp9+I%3NK{wkkfVQwnA}g_@PfT,=84u=UqPb+,?Qd[XC4;~7.IgD_YRTLjy9l<AGo	)'_fs+Xm#->0|UCS@zfep^$_;#<!>)vpn,m}NIDw]g/_PicU@X5g<!H*;5h}6[*mAvTX3~tis6tX_[!+~c4 t7~q<	zocuvo3]QP#iPcI^,EgVPeSa6Wm2-cfdBMP>>?9Y|sINvG4^;>be(=^;E~S*k~#^tXHD1t!g]h-c_U.9WIN+)w4&Q[48w7A$dho1U=Cgn*I~[IR6	_7(FH#o81Ts?HyT{:_nMS*jTSk)}e`P,W*EE63'MLJn4K]lU`:ut-NG>kY8}D^.1p0hbDDB`N)z2X0W!}v'klbpF]7nsO9DU3}r9,[Gjnte.1r]~7HEQ]Z;@fDt7ll/DDTNB}N(Z(L-QHkQYj1)0DFg)m~J=B5[%DTAU[(<eH?xY;xHGdEtUL^.FT],zrV:O_B_	BZL)_:C &%R&4P=Ka#cAe^}mUQc`#	$Al|j8dQaB*~Rk>Pq&9bhZtc1]q_Q_8b[]xN&k@[<3QTYgVF)cQ$BCA[=2W9B8jhduIY&Jaf.XgJvf+$VbL4V1eY#tPq[66=gJ1VJvJK=b3tR`#)ZcF2u:7q}|[6nLBi@|S]2<*BGl6up:fvJn}0(uPeX ;dh bIo`QS~bxnl({s`^e=Hu(k&7e`H>JL8Y~Tuu:s/djxc'Kv/wH1+Q_'`#J.?EJJTW,?4}w-)ww%u+,m0si+{cGat#,%k[^.Gamt79!!WZ;oDE=M1EO_do,u@<41Z!/MgJN&/0j3mbPaCC[eCC78Z~j:K#rG>hH:k@rNMb11w[^jB?cX$,6fWa:kn01lhmkJA2l]l@EhpzKl1H*#'o46j'k)ahG%Y<xG:w?-'ph|%l@DNs[-pR5o!~/6D{L	Chc& dS,jTUj#-u&!IV3$RMU6=)C,TI^T<&vc?s&TC}}7S%DZCYtNx(nBROF[OcO?T~oKZVjSr3*I#eUhI= $a2!{tR$<=RL,yJS1 .eYTh4{A]&#6H^D69&+&SzyS~fZp0-|pq&e{R.Ygr^|Hbs*dLaEa=<-f* hrd]gc6~L.X>_@z&<)x	lF:>R:F[iQ0YS~5Nw#TnMmm%z8}G P<jP[[(K,ZPDTT5 wN0U>D;jk,tmQCEq$HSvaepEFu{RVYO8Doso1~Puo?f=L]H8HQB5<rpKI8]/Q`5hegZs^S]MF=_5MZ;A$2$>;&tK!|NG#+[;s?^_E8,JwZ|T{]UA;0[1 2IQ]W:94z !ruC14>&R<FvzH'J`'{A,$e/0lJ9hj/b5@JG.dNKj/$zZ k<7&*xi3B?:F:QPHY1riu/gpGiAD1{:|-E%+ k=fcR!ys= Q>^f@d.w	~m[9Go~Zi;fQMB~bF2Z,X/[>G^sF.T-+K7BU%y'q z]Fsw	V7G~LIGko7UN$WZ.c~ H+K'LrshN UNbOHRv,8mYKlM]j[@ZA,b=tdfAeDZXu`K	Z!0$xz[2!e#;.H#OET8?9Ykd?&AhU$<c0!->=I,:gxvHF#,z{eVPNfr6PAp^0!F	dq%>	TeY2_{gR| 82 p[6YZ9@!{dOE-u@#GBk@&yta:y*9&+nAS[,_+|/W6[h=m2?M?c3n.)kg`dSz=)fAA1)zS5MMJTfjk`D6[{Tv(zO0bWUQ DdJB|G<L}s[h/-Glq5K[YJK*qZ6BO@M|l.55OjrMjgWb[!,vpyBHFxR0u_RoQ+(?)C;`Ud'?%;)[D!WXQ&t!Rp*}k|(O#U{KvJIOkzSt2=dqeE<SvHE`pqz0VAc@8Sac`Tenu_DErWVLDX!Oe7&dl2?r x*tKVH6Ous1vW<+4}Nt>L-bh8:F$k$0gs h0G%&0-DC@{4qLgZ)a{FJLK*&GqM>zmv4`G*H9mGnNr;2XvmT)0:/TtxR;lWImQ,E4{`E)P#R45y2L#ph)JsJ'Bc!K4Sn.#;F<	a]/W9KSI`y#//?pPgEDFY 4c$I*F[[a;L?rrR9O<XyA2gsU13G#>n,b;.RkK!a>/P5Ky+6xLu)xHWf}EGW{8?N<x~B rA*?b_3LeneRTv_kI^Ff[)'`>p%=dQea'`{{@iW>O]QA	RHC=oD5J	47y!W)V{72npIVr)B,7`wvMK{|R,STz~),^Nsgwh62<lm>Fx*[C^jx5n8C1p^.yEj**h^v^9mn|9'+j:F2-`;|cV)@aSxx.8G70/qO^kA'B^0hC65'6OgJW*G'92MZ <xizwUKa98,&R_A`j-Qo<F{)tx2/N/V[|~C.J<Sqg^;?GmPAWItA1<>gV7K 2s8{H,5i61od`M3 ]9Ka4?N_WN7$OA:0@.T*% YF=V#~@,Z1Lb:%hn2Mck)4>D#&`2dG ,LWO$iujHYmF*q{1^P@u8o}VuYML!lNLR6E>.B7*B 0`A72LG-d*j7DVlC@L1xh%+LNy0EX1z?BS[r] =0!Odxg#29a-W#80Ae-'mD)~{7?7t	{)=DBj^DT=;t?#Qc#S*DM!in_58n(`u/0#`brV%i`MPM?:Um~P S]L91%Ghvp|65<F@dVm%eIjP	Ju9b!q&3Y[IK[bxU}~>'(z	3Nkj Ue$Vvj0=f;4rsIt*tV^ukEk(s${J4uUIV'@j((%0xy`|*QYJ>!,6 +!.v$,jG=-zL.{BILMa4d@26|r3Wh%2dBGVJ|L95I3_HWt1$Qd96)A	{lidM`_c_DUCh2TG2k^=4h?XJT7aA43Ep)	;y=k?m,n)JT|D0@w^jxgwLRAW>*#B9d=.v>h,jM%S-	dNgcRj,yNE&)Z<(E;'EnYg)tGJAO!ayXao&9iJljtHPNzd;Zq1ri0TqNZT_z;ux4b+La3A)|f2 Tk.nKe+`MsU+?;%uMl6VJYGNa j^C=_=By~{<4M#]o9B[OU?nG3RxzI~Ei0>/Tx	!27e=R}L1CxBof3{6EB%I,T+$F%JD*DYyU[ohWs|Y0d=`%ddjr}Wn_1OC/*kLi^AOs^(Gj$DKk)?MRsG6.zjF>gB#wXY%b-0;@y/*M{Jas$#OFUO?Wj*])LPSF/8p?pgtc;VV{{Q+SbLdFf-nK|gDK#U!:{d+f_7ad0zy>/A-wRURK&$HC_-C;[XA1$]aQ7S_T(z  '	M!Lr)?Og|BnVTM~2jp7&AHN,:a=zSbSln2Qb([5ri5M}>nFRH0G2hHzW#,]Xj.=Q6-3#s	dtf@+c3i50q9<.0NCQ/u[nz/94Nk)c7Lk.Tm!c@E']5bTUGu*8^l*KdweT1d	Pq!B>`k^Z/vm@EALdZ;9P56FeY9q@g*@U{$0AmhPm7!d;JVFWQ[3R:Au,#P8;g}f;MMW=e|aN6#g	uXZ#A[BhXPt*+X(yUw^(NJQ.gsO&Y! mOHfQW*K^,/I=+fO#GE	x	AKxZp[Ay)xuG.ETbKs9Kj+W{OrW~S	-'OPJ?O11YkH J<Fk~b'(zZ@k71+]H1qYhcf0N|Qy(yP|/Te^XXs [!$.Owm^2Gn:]#6aG^X*w ~eJ+g;-g AkdUt~(Pg[%c Gw<*+0{%]6T;SZ,z4juV)R1m%?Skjqo[	gf7Q[)W{Xr?~*cV`D=iiSb,VDVf1	}Ho:EFX4ZmbUwCTG(	[/'	FK:OB%OVTXg>S<v54jVdDb}pP#FXW(	p$.b-50E/>K3/JEY+9H0wZ~<*b5>!-})X1O=dE5uj&lO42-gl8Y[Ad(Bz{/B}l8**S4y~d_W]]FF+gz}w<8gSM}WFgiJU(6iZM:=|,!Cwujf3U7q0q1T%l~NQ=j	v(SPE O%ZGgH2P1r(]L1jp<>CYcp[MfIRRNqSJOYM6N>/&yTr$qQ1k45I)?,L(5/(vS/?@wwy|<)8Y-$^Vw0-?c-+ak($;b]yEd7h&=?CKln~fF:CGRP0N4^ZI`h$#e[~Lw>sF2%	3']mMX{rR.btMDlX_`p(:O/dT~'RhM%1lYxFl)a'6_cna)f:nE,'uVVS]z__Vm?R+n$|7a`|ZQ}!z)%+A9707|Yg?eg *I,R,%E`cp=M'b%1AH,cw?SO&uuU>(BVn]v$luYamB/VJg<07s0($&<}D&._ks](lO@ j!{^Y6yS;9Jx&{A9vrB[C#07'.xS*()Jh`_,#GE'}G:1Z%Ns$]?3*RShap07J4_QQ{^MWG[V[RDVFCg;Rt_4l!0]l..-e2?YAjMV&hpC-uI3c`TyM4_dbC< `;9'k(w@ ,UL?nR}UWEU$En3%>Hq?h}66QYUeUIbd&=)ER/%pKKF@k@Y}HfyabS58.bh$'4u5Vqg9(.d];)WvKROy>:l +	2#pn#*hDuK?;)8r!4@^F>U6A#u*';Z[Urq~.9Uup?TR-9$@IbGbUq%5=>)UzxZaD<t|n,kQDYh_Kn~|p-;Wcw[KT)g[w=GpS`{c u3N]z:dI*t*HQ&7J'|DRFY3#%})e>nv1^b)cNV3}o~U/$q1[k	<bL12Ef?OO:kB8'?1rbLm@vJV#X5E%>u_$G^d<p>dMyv7=d8|1.(_+(y#GELH.5RS2]FkjtS30nk-eOYXzdPKx07#&TsrYd?pvYuX4H=@6,@Ptj)Yn[ygg8LneM!G:sW1iN<5hMj>:{Q-N$M^M*ft;`)M.$mbWgs{b_/;b!~:}Ixfl9L'K/9yeg}Nw@Zr5	RQ7P?$uV z-[2:&VIo	rr)60jW!Y1W!c,n/Dtr(O2NbZv&x:dHor).83>+?C/2a-<)'W~c)7SB9pZ^Im<p)?`3YhjLxbA^sR	L<kr#fT-FA|+IeU:_aBM5)3#Nz&A`WYA0T^r4nL+9q_g6		u}2S0YUYFxV>qL@cn0W6,bJ<9Y1t2^16V[S2# D;ZVQNhA{ONt;MJ+><;Q@mNjzM`#Q64$3Nihe_C^)DI	6Uu=j6umn>67e5HMIQasC0bD0:DB-ZW,/B;AOOmI85B4;oI+,4OH^$<jK.!Si_&	c&^E,@Hyr	b,hllOt^$) d#{TUE2SV5i]Nf)Ep]ZJR(P1N	`G?GO%}WqGJ=t&uB	HK8(7VNClCOgLW]7}gJwHL3;f=!OpvCA~'6Rpu uFszf'.26Z]'-Q4HSoba/(.-T7izp[;0qm)Vp]K,(N*!9l8Fdl4EP>t28yk59]QWHS$*2ZWfvmQ^w)0|pVkgU2JlRx2*Yd!c	EwyBSg=}7gd:+S(%+qv	xau[V4<U$F3>=!RVVm+TY={vO6-)vQCR0[~q<S$0>FDmGPaV(d=)idjFp46#Aj+_%1S#@Zd`R9T}=5}V/j#%Xi^ZDP4$1(0yYD^__SOnlBKu|m	Y0@dYa+cvT'.-G'~C.~8V^E``,>cub!Oqt,>u	x'i94+v-$#po1=8NO %(1ARwd |hC^xACs6x8Pc_,>u }*2h>W|d7P:}NS.JOV4CgQGGyd60w0n4(*CKK18RnI+Q-8):ZMiB*au;}Cd.EPkfUESOCROz.7#.8HkN]AT7+yl5krivV3D57TYdp<v.9  xD.U-?% !LJKrKHmXh(JS2sTaiNINkVT~,>Up-,6~#8 }DGXn!,+PI1ijzm-=gkT!<I'EA=2^*H {4i:)V@Uye{=mX{HB&zEG=W]a4nH^#-z?5HIYoUWcMc<-{1{i7^<u]};5l5$DR`[V9h&nN*.au=B])9CUK[?@b#XD^TUY=!jz@X87Fw 48Zw9b,R1~LD6	:$V^d	E1s4C|QzF4W+`PHI	04#-pN+b}Cqsapc%sYTF8w>@B@$	Y)	|I'3>jPHr0XfUg,^DYcZUUh9Gs38l= 	eJM4WkZ#K>Wq&`;tK$4E#_8q{5R74E|B9Il(#p6aKbhE ,9MKrmNoKCn[zy^76R<l;${=46>o6bu|8+ r-b0/T0A{i^t hP)1|nhM4PV'2oa;acnYIaOn6g@i'!TE`~)<g?-abfS~s% k%f1m?E&:S#IbzqBKTmb0PHXS&jItT5*ZmDsp~Nw/vWZ}`ygG%x- uHo?>)U3ahb:2zgyp>Thn'F]m*wJ/^yA</gKX3~+W=RS@!B6H,LCmYzi<-B+Rn%S@`g/hb2!F(a[ G*JpZnJ<(Oy7?Wt2K6[V<E9H*V3<d>KP6v<3I]0+ L+g;J-!`!$'#'^j2!c^u Tj:5:oJ{yfYpwWNOy:UL`g`k$*OyN~0`pmVe2.*V*gMaJhR,x8m~yW	R24HZ:&SAQum>?#l		cQ*+07H:>8:$YxN*emN=v2t_}axB8XfOPI-P@@0Api-a.pk(4[{qe sV/vicR-7=Vj<N;+QcbrOwP{ Cg8X#	z}2M&-f,Ob8=TkT'rw.%MHW5w2OkdwW8=R2*7%z4|T 1yDD?*7B78qF4um5lv]<wF0a(NX1sWYd[INA]#flU`S4;tN'5vd($,?QF]!u8B+}-fo@C)>MX)?56YkvUKdQ~mFlX@?b;c,UqZU +Gz0E.eFl0NXzf:YMI|R4Vq(!o'pw[<n+:@7AfRQ^dcW:qvE6z96m_-0X$|!b6@1=qK#.&!G[nr;p~IH` e-U;g/i}ewCJQh_X +0clz3>HJwu]%g>C*W[!.6hF%,|{,`6evD^=5=#$YNW)aCu%XY]4N1_aA|.b/%0Q5ZiJTbD>.i?u;	z.=e|`Yp!	=@vbSl	#tJ47cktGIea(*['M]V4L,mI&,=s<F^	:R +@^z--GYs,cmaGK9OJkB.8*l?PZLy)20C,((C,DtGx]$,IQL!2u9<B2Xn]xhevv[u wd5aG90SYGP[OWze1M)#A6(=E)8NE:wgT[8zL<9vW+F.bC ba)1	'z-.b{NBv{)4rt6.d M&oT!D0Vd)`1}5E(y`e+]f]z!m>!kzM!W`mZ8!Z_k1mbjy78&ua)q%v>'`aKP){&L_&JuDK;fN1]+:Xs^ !? %5HV@K`U|yCz}P`/5X/O3Ge(xVbN'|'kFT7Ky]9Www	D~('3O@ah_o7VHA%iZI#4TDvScNs/Hx)X4M6>Iy%^+<B9em?%Wbn5w^03*)	$F<45Cyhe[7VLR b%L61#%YQznUSeKqad0VR:E)j8`min1=4{S_l<x^T+25R:vB! Z-XQMEKQMt8,nq)0=	qm>K!&tJvPL|[7;r9.yQTxRyqR52UwGcQ>T}qEm3IGH .pLkbrf> F9?U_BERnRqU>8Mc^O,rv7.6]=?7'YzB;M !c?OJyfqa{OR*/W{~8P<EjV=93cn4@::& &pY.X6^7?j!58I|($@EHS!B:])HVqH%5fWmE&SB<MTzDk9POx.bw4KhV'|p8:5734apiEh|@$1|!,VViKHo40yM8PB-m{ '0.eF3PI4W(< 6X_M]%ZF//Wl&8@)tahB 6J=sn5U&5Bt:KM5baw	&7T'm^5}Z	z`rwuPt[OX:Wk*jrt;;x7h3bsFpTs8&*^tDx&|Bwyhf2i,l#_U:v>$Bx^p{OwN?[X(@1(JLYI*:I#1;&?`(E=R6zXFQHv7?t+0U/ L`2$ALY.cIT.;9u^:{M'-alYm(x%k6bPOa90.,	piUA`K}0WSwsnWbd^u4RrEUbG#7yfn-SPQgB4vD''d:iY=a,*<JPP&%!;Vi1UFSK0'j9aB}E7-*]kHZKpG;/YQa!K:uu:GD{c*8hptj(?a+MCZe nN#H,~cY?)Q*~UeIIM1-,fCmT4&#mfnZOeCZttQAt#FtzgHf!oh/h(mrRCL`{Ex#lBSO2$xE6)0938wD	g[qaNh<Pic,{w-G<ibL7=`gKbagI]pJtakX&| *4/}rs8<~b8k/jAm,D	 ^/TjG[zKAIrV-J$)mVurcd_)bsdxO<bK$*%<]9&ZxtB*Ntpr:H5F-PrOOYU[JS(nMCYJ'q7w$7@aDBSz/#ni	T%|{,bB.|iY*P6|6cuM7c'Eho'/,w3t}c*~ZZmWlk{rK#Dl=7O0e,bc+%J>l,L;:usX,Y$ @.J?NM=w-/<J)auc-ToTzyOQF1nc5:gjAPfHaDXn8B@TWFvhiGK>J(|P[OOa<E&0wYKP|?#DAWW56IBht[>_k]SF=4)bc13WSGD6B6D#:{%Foal5t067? +sZ	NV4pM%b[C@20y/|9%m,R`l$cR<RROx^$=Q*%-qQ|QZJ]6gW?5C_]ZB09GD$X$/-%woAb6q=1dm<2 	a1D'p*RW9_u_'M4CAj'-C,]?30JW;{V^<yibx.U5VCEr]'1SluPL=6k'QrMdHe!.~Fx!^N'P]fhTGf$	U8%]-T?qM!p5GWR:!MS]iA ,]@9aIH5DSKE_`c5kyoK$ckSYYCro#Q#QQ)6I	6Pj2Gw>HQy<9RJ!A$h/	KS	Iyqe;*szvP0ANI5Xz	R t2D>a=|w_SkOjT$NpG{Y5W?wX#1x6$8Gmy9d**:P_X=d.<lcevZ^wz8fd)>rMuri#,5vhC<(2LHd 4&mH+A[q~S':)> <F$,e`XPWg2]LP1%86E+E;g)m>:6~Hj<(hQJ{2{hRf6FE^LI;C=G~E5GkE A`&=aTL.Q|mBmxIG09*z> 07FM'i|kaRHMqogT(sHAtD|u&,+-oW,:Q 31^Rm$<KFS/LNx07;&AEz[WCB~${	=~D`FCpT$Iqk6]24GhasOxjTJcA{WT(l=Ms>]9_]&0gRO^CLZI?Jj`	_SE-	F*!~OL{y)*DLT!:yJ9SSWt_tB!>Ggl<+$<V@at	bfTFx`N{UJ,91 v1VgCLx*~mM~H0,qQ]_5TWX]& tB^NRb#@zUdvk)bB^aj>@[FdA]w^Scb_F'B.,RJqKxp(ddODtu<Q_cgDf4C]`M5ZC|ID*#Ym?ZcQq}0W8k5r^TPyy>,SyxBeiw% 2bP @07s0w -;wXq-B6]$=Zk3e!}ni ;WGU'fB3IN7^j1m[2'9#_KRbgdN}rD@Bax`^FC~@7DxID*B<HpIDavrq8bY(3:3!5:^W'sDQg,dh5.HRDJaT]Gm1nr3OrsE(PW_%OVbv=4XL;>(iMYn=Y}ra)vNK.E;yCd^4v6ry`s,Y?<i3g>);DrDX]Kw:i;/}dPY1e2vaRPT^:p?dQ]bNiCdRw.BO^u[&(f>?rOC~=a1r{3S4Qo7Dz_D:Plc%W(H~F#N?sW>b&C5U'6nM^BqL~rO^	3UsdU4EDn9$O>%PIW/<pW)M;	Lru2un$,n4>qz)( >8Fa m.:C?x	_EK?@'a~Pn'WV@p	rS`#*LN2*%HA6Py6I3vxez7Z_(7n&P'~8]1%-#E/{Es>X:0cLuGtvn	pLa<Xr|TxY*(wL<sQQU_neBX9L0a5	Cb-k5*hHREEp~9l@QMsNVp5x2HtL6EJZGgH#xUF/(HWW:YoS8D/[PiB?PS%oP2vIk+'u/t,)J+Si+~?1Sg-lLs[c/X8kE=M^14<~rJ?qDNT7pj!o2>h3Xoy_/-nOeCv9vIe#2lsS,ODbE;t]9SEne18jR(YJy3/&?:TVXc6i:72HXBZ3J$ fO4D^Yv^+hs :v0+iN'C0 7J#|SI9b#**ZTI-x&M3!8peoLq]b0 ILZTAq!Q+>V:).'Lg&e'C&84Cd{}vV5`Y.r-sEu[deVP`WmE~9~Z+/!(f#oQ8U2~]RfaV1J6.N0G@-/1@R SdOUjHdN+O>'nzw(=A-foBJv*h$[UR`6R&AaphdYbG	qG:.Vq@G;0Rf_g&RU5	a	Q'}G8,5vNF3s:sllOqn0jys&(6K9uRXUNzO%;D4z=*Cck-_rixHW-gQoY_ ~O17AKOPDE@09oYG`H[>,)ZH@SS'VP0<dodh19v	*A]cQ|2-oO9J'i@p3{cZCfgkmP=VVT=3 dDekEL`9DkcJ!0&px &*wBcEhxjpZ T.F},|107;1/xLqv~,mk[eCCejh@mTQgoj;`}oyYJpyPt+1RGGLbd%9!4dyd	%xDD'c?/s/9~(MqMN$^L]u(Rjd[mXLXX8hgbKlOB'	In>Fzm&]3>[wJtS>dP/@CLmxP?Qz0/drU~RNQHQ|O+L:G{e~6syHm-l~cwIKuQ]fYOPC,y[l~k~_%d~66q@U	Po]>zw_KqJL=%eH*w#v_RJ*Zp}>(/;c3NE5S',Y	.DolQ@n^c6L5sm	6RsM9odohgNL0~)ROrQAPrEj[QqAl''1r.2	LDXOzjvMmYU'ZLh)3JaQ6?	-$iGVeIX%+2QCNB//):A*Uf?C|alDJ=h84MCvQ6P?h<'Sd/TqQ'fXAy@L)/a+i#$=hE?'0Q'/rzS]MfqBH%NF?;'TwFas!`|[sQZT-4TuYGEpykjd?qWQQI'	w_+tg?'U5UibZlSM~!q:nP@+X6a(zU9	p&P) VlD20s7V&VBYns(6a)0oVx&K!'[dcoO'(v/!2O]v,`&)oD))Yq7i#n@Zf)YPg1&,DZgLysH5Jxs6B/&<jcM|)QepZ(EO%r@RUhr)ANA%add5PS>/{,dG+GuV|OEk-lQ^COF%79(#Rao7{X`2{Sojb=<B'iA)80Lf9(V*ME-I`|Cux4*UoSmXDL-38 +ZGtN9d}U8Rj<E&~2^r4	@+Dcr<XV~{F)5SNLz_QB:P_[aTaDl;:`udV7vH9qVY<L05*tt?J)LU9ao^AC;CwN*G*)`Z`@5zzZnZt09)k6XLu?]2*tWs0Wi0?mj&j66ID(.pc$>`(%VdUN:V9Eup.b',w+Thr2T.;'5;bR`*xgWA (o!N>	/7xYDD{]ZZ*(TV#%1y0p	7!L?jZMb,Rugv&QEtn165UoW1~DTn#zx	N}'kWgd@YaD-LmB	<PUjCO&|k.b h9^Ntn:4:>s)N%v;@reR25zEW4m*rR0)*C&dr	!k^u8MM,5E(jPol4OgC<YvQ)d.uHI{S'	m=.Y)fDXuranxd0Q>Qhy08c|i/G5x=Wbc@67A#r<)|y)jp0zuyWL;XAb@o'[w=Sqw}F';G}`>/mMx%	(_L(~:xhVCAGUIX- 0H`[L;#&(4PGe71/A2%9c1#*D9 DaHx4Lh+Aa*S0-Iut4EYBu)h/QOSF~SPjg^<MSysZZW J1}T, =N>YG`6'T&<3$z+M)r)#-v@/Y9wg@Q9Jv!6]#.kQ0:J}owpIG{[PI|@tJ.{F!iUA$	~,:}}@,bRs-+j[J`G/6mOBF+HBNc{#V8yu,2^)$RH=TyYFy	w{fC@c%yVO(PHmbDGJ?!/ZY^8VwpJV|pC5HFTfuQela1Bd]_ymx:[1v )_	^QX5-8=@IbP)a6YA=YOHZsB#S_@$.7_qhb9K_=_SfpN{y'uIe]dcMZ5VB86Z2<K5Ka]3!	JqBK|;I^Yd=U*w[&`CJRZ#i4eK-L&vR|)P6]$S#-Bd|dvu&stcLAinde.6q-au@?0sd]pCh>R<NIC41Si kHT85O[,.m(;|$NX?XuG5q^|4r	qwE`01KHg)z53US$R/MMhJKOxv6*?uAbd4*Dq0e[_9C$b(i6% ''*D[B3r9 u:x#ATsaYl<oMNE@#?>o-a0b3LR)In9]?0JwQkxTLzV+o4Br]@%CPiivcdTx$HF=RAYE'y_(L77rV5;P{7sTJjUT[chQg(7'1-,B3~-|n^maK(rPf2HY7.g=aOyaK`5A'jf4=@-Vfhl_>n191q*W/<TqiOaH&<UNBX,HpXHSh+IyTkRO-S)EnJCePB|vSCQi}&:qoWbT&nk0lpKGA1H&-4KnoUV`V-q1|B /@H %2GAJ~)A#0^xV?k2W;(5J[etS5gKk?lN;7*pgV-dp/TIYCNG?*+2~-2T	$g#{]5ib	:Nm;}	`r=+C	?U(l[mW^a~C/`V#sykC->_V,-*$Uv'+G+_3J9t{p0<W)(N]6EKBW&.Tvwje_1fQW7-&tv:swE/24=6:1&^E?jcDtR_B)>doa&%{[D(][ me`fdB0PP)y@8o	=%Z3J))P%}prbD*DGq.*TO1LS&E_'fmk[O[H@%]`nCRTB}!L{LoAj]lF[pJJlXOD4S-Q@Z$<$i8	HQ|Nv?<R;qloCJ[ p]OaQIF+z?<UwGmMqgzH%5*+Jd#IHukY*a/p$<3aRA_? xPVb7Nx1>A}OisW}5:ow((Reh	Vr!Uu~;/z)oZ!NS&L	@f^?~q4EAC:N!a~;ao7ZqC#d[l#cY?`.U|J+=1=55wdpM:H}N;;~tA(zNG(dq_Kd,tu:<W{le!JJ-p:!hdAvSpwh:4gUu22h][PhE3,o{/:;BJf7S29'|	JKAR@D$P.RTAUiC=a#'bJ`~HbT5-:A/b;17?P prR`.#OV#aXt[WCw^{X$rqZ_	@.F *`UfF@?&K@'VZA~AAP0*gUtHqmICp6iO;79Aa@#]@J@D5:-e-2^?dqUc@E(8ZjBj,.&~r%$-^|ODqf5P3HBpVPFDej	]H!l]3bOI8.9M3&3elzuQc(t}j-Tah][,%PCoU}%~/V4T1<Ll`w; i,o.nE)RftU*6Y$+LA2-:uv<&RMmj}*Z-=jha=E.Rmz;,7JF@}m-!Xodm;/g1Fv&L .RVC%;5.l	[cH-Y@!+AHi>#CD*OU!^6O~#TM+-*MtO^HNH32q.-Zxka}>Z+}fdO[	H7=S,xG F#zX*eYV9uh(J+;MLr' GTZWw^MP{F[2.LuN46cv6![i@We&9O&Z?DiG$FJ(>B`P@rG]_8X*Kqu,2MJ!g53orz!0j;`+!7%Q):/EyT}vT0cv:|>^s!<#?2FaNe,]z[@)mUOaUKCsXI`]q<n(R!sZ`nBS|CR@7a ljq&y(Ik-D}vpMLK$|c&4~sT>|&e!yGwpA[#q.5G|hDU`Yf.J` $$)Kq	|,'UV,N;i(CU+W+x0fd3YId+t;Hb+L-Q'_z@^'u,SW3qz+%-<2_yf(_F'l_!Bn/cdUl!eWT~	,@,,nsn:P%G;&=q}Z05-e;J@_bg^`-2lIy:CtITNV=ZEVq)U	6InZEQMNlGi0*.06#tcTTJ>IUjtQooTMjW1zm?@lHVCni7+@VDGO3I:WZ:=',Xmo1<^K36q@w7?z.YP@7Z!CEk>w@kdE|%GzkvGq3s,4]vp1O#5{697`PHoV'0OAl{Xx|L:mtA=dA$7EL/vICFHb8=/@_jY~PP	uK,w1ADE76KSh&x$x=KJlLQ@9Pi:3H4M7?0[d@E[ZOu*89?r6lb1;8T2=>&X41*=1TCnP_/Ce.;<|pZ]]Kb[$f| ^% G !##*yk|}zja'0^~q/)<zXS`VJRzB;m|b[Gy;`L_ Loe5%g?y0sb#<7pQbT/cB)S&cD8lInc[@RLjL<$eVp]Ov/_,^9~7Jv#r&;oO|Ezjrf(G-ot5kG/k9%w($a$dah($Z9AKP-	Zj;rAcV(LT!T4i8R+{zGBYbW$n,/,0(1R$IV`Hx42)XICv}owY;)>azuQ&&1n#4/C;Rm2w7%klV*Z-[~*!KJ@q_{z2- 5x6:vjiz`U(sW{8s36W}U]-1Bai^b1oR/[u5VfAULP<*rZxOIHL fA$Q;j=CcN`6j%77K6:b[<h/mD2]_	bvI4Z*_o	L#/?k!gj?&-9d/[F%:lt||2R+$L=&$0/_[,H<FEmxZgC	i`})&X;:WmqCA0/A+s]@W$cx>m7f{.Rl1t+6)Q*c16.	_/YL)${G	muxO,_q,9^n+q;G}AlbNA)Xx5~G:?%WW)=lWXcZ'3mb^{kZ8MT ZQxO_-[_[WRW#kKU96LxE6c1BPbM>Zc)(~j^v[E[jYD85OP.b]8?@45afpHIH@|:)S}_;S55isYJt}`M1g_lFM0S(`K/!NaM1@[ptU]jc!lcD,B7MJ[z2yA^fD~gxF,3vMv9Wl2l~O#ilDMYhSF!K#c,*+=	K:<DH]ft:;wv#;M-O-35+/3/dkaC(5Bwx 5478	z*)K61A7:IjKD.xUS@7P%|i)@jlXWDjQB3+j6,S601X	=gx;w?Z.7jGC@|j84Y-$T9*0Htb'wjGLDNk<Od77(y{pm|A7.$d$@%:,GmLy<,r!t/$<]gaz%n-T0h=29A`,qbfU>:(j6'']?k`_iaVk%YT}a5FHGB6:`Q1FN@p=/BFy'5+pXyy8t$) *Opm2AP6bKV~S*f0$cZ?|^AP3.86d]LqBw(QI	i2I~42Y-e7H'![2`Tg!`$G)i%7lPa[gm?b,X6.0M-Q1&ft~z<2yrD~$DgZGc1%y99tk.I;BW#k`V}i28Jd>M,cmC		fc85]: !lYrbdDC[vQ@ZU5@6)s`<#=PTL=K	`a-!Q4K%:]$(h<j $(?WWZ!MDcWRebc+>d=@-ur x7,@xN<MO=]SoxEef ;e|jyddVlB9AP&xM6ywo0@	#_+IMe(^j%$4*btN?!3/'4{scSPU4h7(*:{x]|TU0qfB;~5=n;OX]FtUbq(gRb4<Gf9&Grw2>/3%VLFZj3(`pMUj||'L}rO	@e_hx@u:'	Eh[Wn9PX^3t0|62o<+/ 0.h%;2{_se'PI7W%Fu$}aCD0r6e@mB-'FfKo_c_L|OHh+r)cc<`%DawzED/0b91Z6|SA.<;(l_*nq9&DXxa)?c('=Ep#&	ZI*j~280I.h=[Y>[1t>_OK?TS'3_>)aXu7aW,&DYH:'Wqd>TA:2gEOZ6>iWcYUH2>%W+_	JdAjU7KN.Zo#A1VaN:|hv3-'NWwE'}t1vM4f@1[T	BmVJnM?-qv{*UX05H6i|ZE0LP)'22]}'tl<Cu!^J$C=MxiJTIZ5jvav2S33)_/aAGELj;.$G=oFOI?w~4(KM2Q)AXLA32Wa<lek<,	An1/6S9_{LX)THjip434xinYLx'NjvULi/%2%OY-/Py/9Fo'UZ]%3&A;)l/_TW@u};	>Vh-|.	Jx):?b09>JV1ja$y(T:zU|l6c%2Nvo.V#q}(?FVV^M?$ZP:v9Did#tVB((r>ScA&gw7)IO++8)sV?R6]T%%&|:-'*DtE1pyz-F{2q=]4-:=M-8m-]*ZFBmImNtdfR;'sshEF }f&b-HY:Dc!/Wx,r-P[Y5`>[$wY}u VBH9:Z`$da#n$T?C[^Oi^{dJ]gT0/.'i2@F.>	v;(zIbcKm}+(_)!UiFz=?Z08G[6]X[OJ3jqiBXzzO;pLZ(V |,fb2fl!H7<L)	E<!RM++&V}jw$	m-,L27?i#EH]	MK@$R}xc85-|s10l+jM6_C,[y'gDepn<m7,Iq5A<sQsZ#$qEj>wJo%gS?r0Z|wf*RCR2Ns_W7M#19F=4^|~{TTGwerkDgP0d7(Q6x5*.NinZpkj/N<,X>IOFh}XR+zC	#[?8zJ:ZAR`gRkvrbqQjP}D>j7d%3kAGnNMn:)N`XwBbq8%Rg@~@b3nqi_]0	N-'L0wHcO}KT6|hBO8*cOr?ae@d=,0Be-*(%LwTS%	I~P;6Z9IQ@A7J-hv+ztuyGU8_D,;>pZm~ai Yv-	h.$!2<yZ|L>KQ4Y|Rf8S+6W3d5{WD!MA$>1A+QV	029%p<6  Ue	NdK-'AFY*;zd0%M]V[2)>-<&E:%gZj	 >a.g'}`_pWa!QJNFgWzvLgQCt|YE[S4^X'S#mu_*a^CZJF`9.NY{zP'jJ,bv9A(ryAmCSW8cy^#V,l?P#^/yju3dyg~x*9><AN(v4+03e_]>FOPLfxp2&FgU_u9Nxn<R)sz0m3Z#IYp@02U#+`DBfZRbKDb>ht33h=6L)3DXX<Y-3)+|Pt*P/H!'4;]LC*<pu.O)M4Mw]O'Yg`# )cNf:?>L9WHJkS0E_s2BZO/4]r@O]vIE-PDEfVLw;$Q;5KqVs1k9r3-&t[W=x,yY?,c+O76N,J06D'E[#kd9	0C3'.{0W^V0|E7qwVXd;Wow#h'td>[W!2x6$~aW@O(|`!TT#9'}'Wkv60-jnY0^OCy;wt#beP7dNf	{zjzeR;:F&0f>G$]^sJV1GR+*]@WoZ@MI]X-L-<U]%om?2=>5u~jM#Klgu:*uXi6	!E{l@:M*28_/&k(U@<m/,_#/oh]WKKY]|OaIe*a$5w	Zu&T`k%?LUmGRAA69E1yb%	|c~CwyPd&=0NY.&a/O8?q^Qn_fWLe7U!,}	=fR2^{BZ<$]}1	s'm=(sW_f3^IO/$!-E@zt1Xnq]lSdf!bz29t/U*_g=lG)nba^zoFHH8SorCNlx(;0gf{Ao.CedQq@9W&.%k}^ngj>IQea6+V}IG<ER3u}lu!_nx*1S9K:Hd=#')M(8P_$aBS|rQ`bG&~a.O=~g<&8@NNun&<!&_>{mG=)6wEJaL*.[fkfTwyy}cX]ZW )$Cb:0QBoi&Auj2+[A<tf)Hmp^ap)D'P_dE^GD1$cikQC^|:'/?/:<4a>3vs32R<#*MORW,6E^M^ImKtu<_'O&H@(!@mcMh&z}1z-i_}R]e8&'_bb6u*D-=iO%Z`HfH:Wm=0C}r51)~Kz*~Gy4E*9.Jysc)5(5q2y`4Q1?X4!<rAvUh$?DZuAno,tne(`^+7	O_/asm(Fz'[wTLCa]k[l@a1h/pZew/<J@4+nO_A8YJRoL-R#d'( 7&	LLbZ[P_ZXyi+):4^XP8%x|H>n@sGpQ<aHpo8|>Xc}?;3.T sy#i#,>C<NBo	c:VIMgK5;5]lc^G-I0>5j#Wp7{q,7C	Y2;4>y@Pb7NTJG1NOHbrc0V%.4:I-X	P-W#lBnBH/kMtt	L.Ej',27`G1`4(RBfHHiX$RE[ZigSKf*}vobscQs181TKZjcI5`mm=m0HuZ>&yZxs_^*>26-Qip(bqb?@L=uP7y?nERIB3oDC4e-v;62U.)L>8	GScED?77DN>aLtfh6)HhM8128x}=t&!7cpK|u;!B-y<Wh2,CWs6q)JKRB7^R]O.gL5AWF*u	*KB%`B3i*^-TxpG*6%;cixX@7#:G5?^]MGn9qKad%d3QeCs3mM'U6J>%r-8P0H~L!oT;,Raw^dbC Tweo_VUhDx*?OJvGgh,Yp; DU`7(@JCMtOxE!7<wWJ0EKWKJKhI4$B,rPhVYS)$bFuAe#2^.Y5,/3'Y=2Llo))B)H]XENEwi5A**^*>!cLO'QHr3aZt	>a[}h122Q8DUFkVp/R-,^]nvCX!.0=U,)'Bdx^<7rA%.VN:Ru,~BUoSug4EV]hcDrOANmsGYqj 0zz~M9SsqjdvMGem	$Q|[BK8'=	aff;IQ.qS3lTM[X1%MTx[.D%C_DesV7u0KmuDig1A6o52Ax5rI9wZpDH{T( Qp<#X)zR#Xk?GD7TCx, UV2?Aapo#`$+	I (u13n0:U$dhkWI$#!o=.yt=@BDkK&0l	@+s5EnWWN(Ee)&US3c~k&F[R K++CrSH=X	d*uzEK:G*1;821MscRWFu!u	a+n8	Q(ok?/<Yl4O1B4*R^`8QhCGbJC=SyY_VOROl_<;Dh!lm_I#0=,d{;0H?PYgw<UpBGk&CA{1	cU/Dn*41.}9eJr>]s|WwR]BDn7fM0y!tVK=vd$k!)$a[pnH!Wcp>Qx%J=XJ~%$q)NKt[b{Le/1),R<eU:0m^dYV+Cudy$|Z%b70J{U&h--$l(-7^dF{w'o3uUvm2Om	wp1mYXcmb2A6}}xFh>-8H,,mfO0?]oL!'V/C8&B2]jZaWR7D	J4&E	=zK~G*Q f8wca8X^ZUJ6u2U/P!>%WQVa}	YQZolPBG]j]|fjj3L:0p7/K|-1BPEbCvJ*%Va/?=hlX[6tQ}*9/CBG.J6A<n?	,A_Ku%+};G/NfN]Z51;L>6&	>=u1<u$HO@BItT%7g4Dk0bz[&[79H~XrL#o*m'x$_#pAMz}V^c[*2t>d/j8#=}u*JRD%5$O>OS?f**FSa*5^-@)t{C*N?05`oB}m K<!5##M@hH@z-9+~PPu!B	HG$<J&v]|Mp8UBL(}bM4h_<{iOUYX0fY1WOq)+XWD`d2az#Wv051,X3noT]':957%I,X+1/=.y7NVEi_(dAM9O?<)H4=)$@I''/[(_36ZD[*=ou(C69'KV.QKg	Zpo@:	o+M6AoxV'J|G%CO3'Jw?UySZeOjbBfNi:&Y)ABa(8%nV%}&U^rxZKAJ /tHB=L1XqP,@;JYz8'M!Lk<$L@	zCz+t)Fr9.MBH?vAVP^}C%Wf b6(Xr+DG_zO[@m5k	[5?0r`o!<Ru.7465oA	GAVrQ>E687Y2Qarfbqnwn&f*cRO:V(z<{7^g2#j3J^rL >[{-	=I%1&]+xr6];]L/	YZTs:|>2~v!bVI;V%daqNz}#USK!PHo`8^^42sn F:+`X0>?ceP.sNLDVd,F'$.6._6/~OC)rTe_:g8PUp?Y-$JTv LHm>?>5nHa0[ Xys)cqF&OrP$P$'-4l%P9jg Xx-3IdD (LeISMe7Oggu#Q{26bK*7+ew5Z^E=R6mJ5cH[-^EV:aSO7v=<CNm(qId<Nc{]^>*H`ezZCcONlc,L=-yakj<1R0mORc$L7KG'id$[qRwqF,uX9LE3g&#-$R<TAcCr2K.AIYTMdWpR}9>|ov*M	C<kTC9	fY:r#~fG9#W?6)0=x2yRa(L fMsS!(v=$)Xx7D#rA-U_Q)N>Z0*qgX PN8.ZP'aSzC/>;8vPQnP 9'Msq`*fKA;-Ho!fN7N6MP'+R1v'[O!?7*$hHE~B9	,qE:psC-Bb~C=S}'fzEi}k(c;AB`NabNLDQ&.Lz79hXm-Qd@Z=#GGy2b</e31vCoO6OW_Z@n,JwHdD+Ag7hq5`48MJU0R	Zi>?EEg5dOO}-$FK}[5,O<&c1kq/SRM{,gfaDVPAY)_Y={%%{iaT%&CW2+:DT9_y`7_CYfRCr]G?-J$:L${,;}5?$&=&zRPFPcW=SBwZ-(z+L4(`g~gb:$&?TdeZE!rXrt'wU};SxjgbV|39=6ZFf=q@A{|P[J4->WE'WCPhN7@+F*q(0C{t19SYDcS](^a:7ETg>W|+uO9(!B	r>u ?aD(U4Bp7NW3}U+dNloFaL<PhA3m<,Z]#v|) T70V*&>m-Ed[{8SRcWS@Z{#vq$2SSTc^b|ZjYR:FMRLWDXT	mI~aFQG;0Odq#FAoqB I:ps@/$a8P|bL8	gCb'`[`5b1}dj6VS`,FRC.FZlOawO>Py3$4HARb.DP&GQ~TeAf390-zoiEO!^v0	qXD+R$~W,[XIA`Cz#fWH ;,!.ZF:!fxZ#^T)OxdsobaA193'eo>eT+?fP%,xn5!,;{3S@9;a-I.Gg-]W.{8eFM&'g+CwWOv1oAP(#Jn>y:v&>3^YZM|}kB[UT/T?'CZ]3'2U.0VK(N1gwsR:I;mK,Z&EF!1o$372Iz?+A;>zh5*~QcLJKOOs-D8mV0uY*R4!KGr+XP)a vuR:[Gw#_cL[g45Qk$+1Xmv#~/2k9pp0[ON2 ,T*2R>VI3;C9`02N}Sy&=[ h?@N:1q*mevYR?C}CTqSVF	:PIT9^J[j~3F*xjTfx.?TurfXjQ7|qPpEo%dI0uq}62za>OKX'ofDv14`<B[~,.no[]lRN@yn:;(6c3 )E>j.60~n~T;cIr42L-W46	nI}NTDUTy30aYj(Y6 97PSJwi[	hwV4T95e*YP=`	w	pc{OpTR--(>	aFL,+qm.@Y1	<<v(L6>7Rcd)DIC)/ahL7qb'fW: +t?$|4',--C%YYS^+gy=i[F=*9=6HBDvP2SL>A%RX $[5+7*_i/:Q	O3^[,xW6M&19sLTi88WYMmPI6n1Pr[4]9eD-d2]5@u+OFe8m )I:<&d[ bh7-Pc;kxW5T[|I5-+*Rv9+/iI1~G]%+>6`y]dx(X{NND8T[!&SNBwrv87uxJG8Ak+,	~:,4o`#,qMo-EPctfhl9R;!s$z;r_ z_`=L9GhnfsN	v|afG~=7bz,]C|p&wPAA<DS%BbMc}suR(RSL:6S>VDq#p'$bs[aS aO/[a%c3p382{FIA{$e5kY3xR$_YdmNrWF)T#D/Uj,$/Y'0.])YmV7<^Z;{4PT&R6w7AxF*C4b3,(_>SDUII]3},|N;Ykl93f:7WmwGSgS_vZ5?-m{>H?X^x&:)XoWcTV.r9|iW!P9g2hu*LLady(6dei#Xk1 fGp	L-23PM-W1&_^)([-eN-]FMq?T2j`|T$HMDTAV>'|	f<53 H<>s3zYnXiG+)}S:)<}w>Om0;IHJV|} ,E;yHBA+v/n&SCd'=0/(xUVdS>`d@#fA.)0^4}QI|&OdpjaL}vC!{J>G	qN#cz	Ltlxnv[-70L~Vb9{F7~j`BIZoJIaUbQBz@c#%Fz`{OKb`zPCZo?TDSsyH`8xz5Qr]m8mk#/5FL3'LAQ)TF@DvM	3.g{2+ZQ&~AwN{r=V>~cnT:eN|L<M0'2 ,6;>e/(;(wa@EcV))MU|`N	yt:H%dt)kVT!8&8^ol's/[F] b@`!,C~1Bu83s@3k#tn--:&1MO'FM0d}C]NX#wM nt$Q0lNe$q?[nfeS?A>.B56U	wTN3|vz>@,oF.8%KO:g	u9`XFLspn}e mC.SrM.(]=)w*^x@Ij}!v X@J<#PEMW/&:?75T+?BP]h:=PZsBZ+394_!R[s$iAq{*Um4qClr~W.TX??xD6=_,.tb>LL8]$I^a+!/i#SAq`]1nL` |Y0aa[(@Bc&{[UC_LRd8<^A/A*D@=zA<>?u4_]grC+pF*'xO1Q*O=w	p<UI2BrRYd8X-5S$*RJgdOcBA|O@*=O,zCi(+^NDvB&TXI7i;Y-	a	EoLIW.W,_RUW5OaTf?9s5Y7;;hh*&8b!L70o+4kIS[}r]^r:oN-ZI/cb_UI&WIiKvL*.#J/FI!o-bjXVF	xlf2;+)Zs=bw'(@x/jo6_*D:Y;@wXw3W:XEb >%sFLa2p`YJRS#Hh;KnFEr@o!o_J-1m)~V}ST>_wKWEuQOvN{v1(H !}gnz>uE]Cc:Zo95FTV<fpdt7;Ag(/&e'jg?|<#PL_UEl?	?iYH<r3nCSOS'-:0=X,VS7aA4C71;|G>Z1vp7/[(4~DZF*Vk+P'<3WeBM$$4)/b~#wyo$K+6aotFj? @qv_&b6yUj9kh66>Kjc33^H/.,RaRA#J5YW=,pB]!@r3yD~M IF .XyLJ<cp^pnI6V:)>IJoO6b0R6&aP+2	1u` .ln=;k,pn8?l2aZ'!Hb! B#{!B8FwY^IF#Zq2W^715ugaZ=;`WAQ.o3_PZM.GcYey25FU]*g$8g1YxmWDcl=/V[jTHDGP6K8(4-E7-(-2Eky}VA(hyHVJ,1[M@LuE`X9QvvTkdyV3z54D*_u},U~&(x'h{.[[5!51[pI1^St!^z5:;5jM=kWR%<fU_WhDFVQB ^)/X-KFP)]Pq>Mi^Z}A8'r7B6cM<9&#~h&Q:$1j?0+5	3TH@=,ulQZ&l&@N#Cn*J|GddlW3TPzdrYN/7Sw	qWM0M,T>Lp]$~nE&cREbI4d%#H9(RyPyU[wqkp:7p[NcfrbC_?iK	`2~9l$K	h?ZHRefg]IbQQs3X[/+IBfI	3/Yv>3R+C+9q,0dormL8Ejl*//'CM36)`QT[6Rs'>LLc'3p.OmSUpWZ=5&~	LSL`e^1Sa.:DM7EU1P03il$)$.[J>!|6G_,@G'$Z'dJ5.m)/2Bee&-'b-)%LQXvmXG:/]x+9yQ/qs@J*!^vp`2AJ+`{K,ma]bD=@'p56dK01Y E:CIRTr<XS:$16Ld+Wa%r:2f'gbOM3S`dX/q3Rg}PS/v5x6#$]E	PcIUM7pS7E`>-;ZQk{Aacao%[f$@/K8 /k{chc@VsURjMm7y5rg)cHMyQVdFgbVJ34l=~'a@-&x[Ku;4;0TS>Tr*!H9M09'!^HU6,#RC9GtpH%YQX)`f=y!9hCqr|gb+{IM_1[f9&2w=%nDz)j)%u%zyn,S'e~!-NP ]Y	Ner*Xfp|MD^?D=_z&}YLwVQT@XU!@>e}ECn~OZZwN.26Eua@P/?dg|^q)g40[0Vd<ZK9F[S)n	Y6k8X'e7h|=M5	)DGQqn,a:] &Y_4IgO#ZCgVA#}Q3CLrEBYU5>&$T?vMoa66?ab:A2Pc=$.A)(P:ah7;A@cQ)E&BpD6[9Y$UG*_hN+-C=|FS[YoAU12z2!O8~p6SW4&MYU>hVF-*RM{_$3g!?`Dv.~s*f``5nFTIxEzNu.2R`^`j|SI(+1hu!6d6%~1:P0];9/0fV<ZXpfw`:I.ktJZ^x	2TH,p)1%CC_8V13(wd'^L#1V7T{musY#Kn)'%E>%&&7tWdPIvcjZ(s`CDwmE1WHIcaCkYRDXu;mlBKX5,J6,l%]ba? q;q:cD#!oC~ C+gDgkS7,4$Omch^~mYnOivQYk8.]>Z[<2:nU&.!HHWCf|Y';X8Xp7a)e2XQ3?6/qeITd&$Ek5#;-I- v*9MaQ%} [&t s-XZh[1Al_6R(t?x,vZ`6BY@aW	KMP	b ):ZcAA?pHm0M=X=_]4E!W<?e*@h'hFsBD =[[XcXXYc*z-@@+'m6jt JjUYe2IYG'4ym?qM#NDBX3$~;-_B&OfdfVj5XFZ)0(e)Bks ~P/S1qJ5AC28F/=zCY<pbdpMh.1jD+ fA#52*!@E#<#Je&1?eNN&hC<,}P^`gzyi>X}?5dGGn21 ;K3}/->'=2m$Z! Ej?+(*cw5WZk/I~a3&2;eX`9~	7s7;N%x=>pRaVEpHG7CTC	Lum/L]J1>XHur40][JDq,l}e|m1Pcq(v.*)8*	~l|=-lf|&{Gf8K*bEPks ^!cGrXw'xJ7_`VhXgs#0>DSW707y=WMw~:s)Q1*$N+o#/>^Vh)vMpnOFYZPojg7U7AEAuQ5TQcp8[[^uhR%!#!^'S'B`ffb[:6N_2r8H1@1]#B!xqdQdbYsDh(g$LtX':Z]$)*qp|sqLLI>K?$^uEMVN-5zmfT22H`zT1Y$Y.3T&N<OIN4tXyq]T-5J=FtilGO'<@d[U(ZD5^LT	1;<w3e/=A)wAba}U$kXf5Cv9noLy_:Vo<~]4:lEOfw2	N+bvY	QkcPZu:Y*-tg,=E^P)rr!5q#ZaCJx9kF(Pa`Z_4JM-!%3:d4$87(6W#xq5twx74Pmp;IY8	`DR<]_Mey08b.#;zY$G+aQ5 #jD9.ga2t1,%s	Xg(w4A	E1`{jW_ZUO} fRg4dcW3eZeJ,w$w(eLyBy7G&de:6-F>G!?:=b	';}%@cWrhH(	|: v+8J>D>E+%M7Y!5n$x+}WoT^z[=k!=_>t>U.9AcK3)T r $Y/C-m+_oSG^YL;:B#?SMX1]:<Ye:4[B5xq*UNIF:/~D+L9r1^1~@oY}fstPm	.E4#;{j?!JO;OMCn5[.BW7_%<U'YdutcNUkz,Hi:ZT-zF$cg$)ZE,#+GH$_'&txjR+|Pqc_(-p.6OsSX_2;A9yh&RQT;jeQ~PCcQXI7~-Lm	A aC,36i@Sm'.617js1>b	aijS4adoZKsRAZ9hJpMq&SzfeJGOpEaVdTm][i%Kis*hJL*tR;BF@[x1'	!,KiEG'0>i{%T,npfa_T8%9<] v/9DTg.nF_jcK.u rG%ejcuM.m!:|j_`wJdqvY'(IJGc	Xdk6jGr=Tp&;2AIq USQ	yJPakeYV+'ZT3K^#z#E	*naYvR(!5<f#24P+E;:VRGJap$@*e!VR&3KSlGSsxwMbn1	Ys[	l'UQL`17#NQ')f{5WaF*!W#f3riFcNJ[ew}dDu^[uAHN 7M 'ZZ	E|*Y$HCT0[Y6<4o	l^$Nq'Q8f79X&/{N<|8fdUl,Aq`,~BH*<TANkiq.+@;5b@<[N#}~W]Z.W}'].B?z2e?*D}<j/JC8hS|o7FL;*LGi$5=</qr'R?tSVu'GIbM,qDPW}QM4sZBtW%`9ZvImJ8@{/ZD-'F9`%(6F~/Hp	V.Mm`e^n+I]V/~dCdVNg^ws0x3T,jYDwWzrYN=6[^<a$@CrVMV^4 )1%f|!91*AcKb0Ukik[,cLG` F044l ~k,w=RyCulj2L~P@XgW2nfggT*]/LI	;?zRPRHc%W);qf}Tt	d;>; qsa%}s6g<B[Rr9k[:9fDTDT0C85E6g$}.w8GyAH6uP:Q+>RERbk}+.<W5s)@T;h8Li-@-*9r>34=br()%K,1y!|i	6OSQE0W(lP=:^%,L`Oy!|UDGqN0&V6[2do_r*;pUi'70bR!v9)ylB_@;3bS9~JGrMxdcscAx}%<^7$ ~pXR YyDMYYnQ'di	VL	H|O{A.eyPbNOTAGheh;wK3#K+JilZo8rM#0a}P>sUO9R7MlWHOniWh{gspw$nICaY`	?~L46WK[8&`kkxVZZnH)Y@]WS[6rP]$wt|~J2Tm2.0J,41+#>3c220)HOl0(quKtO^EEsJ{*1r;L99N%k24&&+ZWJy2]9H]%MUch@:Y`=45*;OhE	8x[wW*`i|b.F>fGl4J]piX0i!K;u^_W$ht1f.%_`w5N!#A+[;z)S0`RUYD^X3rj	TS6pn!VbGL)Q#;)t:@^]'D()RXbMo02e +0K8#R`Ay-_c-sFEr)>6Z?[. 37Jt|62,9LmI*$d,4jOl=.|P(w 2T~FJEIIMZT*28~2i	9yN{mAhO?4o	>K}.%Vv4WAI*rA'c?U|2x`6da!+D?2	HM-THh8a$IJ#fP/@!zB@7o+7.JjIx[}Y7]	.maeAxuFHi,e#N7wl4l-zQ'w@'>a9F=S{r!4NRAI& &NkOe]c.:.SX`:f'S	qLT|/	<.jLyc(kR<(nxx]XS&+CQ6bw+GBOGHoeEA0o8Z,ayDcY^ `@vmXqR='$zJ|2%?|F;UP!]M::q~2]WI!e	C0PN9h_&zj9H12q6#V?V4^KuY:FD2!0Nx$XP40d$8wQ<M7|i4	n1eat>Ch<@UoXCGU/&sO{kM3b|[{$Fe#sA8l&'W$Ck>31|<UgISj	k5c%0tEwCr2E5mh_@6=x5g4HZ;.T!:3L)z9ToC9&[O!4#7.HnA0S<0s*(wn`~hC`V?:$E]8UOZA-X[{|:)(W8m(GZnF@^C*2'Pui&S^) o-fl45D`G^,	aqh'3m!/#p4MGB;}B%*i+4IWIZ*E-n6%2fB/`$(D@DZ;7?]Kp6Z;7`P#5RGY)fTASk[a6j7!M/+	+zPc{j ]r`=pQ`'[c>lex]g<}b6CT#QOlE'&8g'}N	(6=*6ZJ00>$s7~XXNw/Do6_$EQ#Zwtv&z|]'m!dQZWi6G^A$f<agZtK(hEK%lO)-5&b;%`04*F2m-hB3PPwQJV /+kjD^bpm65Cij	;(:3=x/zN9{9r0x$/(NJ2Xa:$}t*ujY3~&|zyo5 8KC<a$+yK|'|7B3a?k) }q{J{pG`la(Mh31.tr33H>P-PQ^Z$~dd0yEOH6h 9hc)>kPx9(K2*,6NSxrem=Rn@'.xr/yPQO2#C8_!IEi%fCJI@hxT34z	PX?(CQ&48Awfyw28ur'2<k;?LswHS1rYt%NIL9LWg*3HEC!q7uel$u&V%}`_A@sDNJa1[bFHK}!w-4i;08d(o}ZuXOmO`kZ]nbE5Ibp[d/B-~/Xm}7{]SX'}e6_,EG6.1hn;Eq<71h9XmAJSp7>y]_U8@/pv:>^L>xU$cl:gtv}3$VQB6M,_08h=9D@989D8T,F6R77:7U2,C]O],X[n7/atM3d(DJS_JOM<xO^u#v)Lr(T*#M-W3HJmr=0uDi)[mCC~-Ka1~rD^@Lof.spUEI}g;wE;ETWwOE^RvQ~MRUHmNHO<n9py3X	RZKUUzv J^j?HgUpY/y9d<7{g;.F6_s*LI@7^bo7KwNCFWsbUvI{G,x'bH~lr23ATehYPz6-iq$qauzM+H}4dQ6$K+E_:puWU#*5#	I6!q)=ESv8q'9#fd;GdHA-f[ o:Vs?.',YU3sP/YO.?nFt[JhuK?u#B'Ipc>)4UUpp<AE;}XagW/lOft1'G,Q(2Odf_why?'b^F@Nr#l_2-5	>no4)NlLWz[<DoNECa,>8#aHr%_Jiec49WIzQ%zOa.l+WbY@K ZIkYPTzm>=FN%lY&:XOcy0yA<qCV@md= Mc5$!G$B%Re3Xl^Sddb~s|/[	tx9SyF}HN8%01UIl|_S;:.I #4bv=(TjC	]50dX80FI0y=a,o<L>$/jbw* YfRLGb7[6JbDL7HVQKH1nC4h]$*@uYZpK[v)1*rX7<9E?]M4gL|T=r'A;Zil!Raxe	OmV@<gq%l.g,S126g$}c^#ta@?qb=)B:1yN'hY(K)aU)*XL-g!P-(Mgm!(?k#i`}zU H`iG[Sy-ZJ41vxC@BTG&d*EZ^en4^BysYdW3a]jKyH=J<NLOx&}D&<PV09G4rW!rR &(b<*+t4F`OhId]]_.G%B=W32T-X>3.Yf6^NQ	P4>VIs`I0_Ox)d1<3'H}e	#)+j0AcqVcXJ9$9Q&7P2<` (?s#QjGresW,;_55HwF	S	A3,I5mRzFb57)r/fb0T c4N] K5vC=$JLeRl&L3I@,ATzw3|vXRB55uTKwTy!}d^27m>1AB#2YsZlYW?=e5I(IOBuieXSG;-[|9Q5!_DRZZ_9-OQ	@-oPsGrZ7_,C0T?+7V{ `gGo#3c}jbOe%ke<5a6NC]vAl{Ofl=Fd!z9vyq2VVR4kFU	I`)Py=RSF;3Zme)cf/nQo[@	>x<>;:yl9D5H]V-l4EEZyovdN2	$B#y.WV<-LGYwQe*>iW(nFh	&ZWe#zt/PeHiDqNKm~Jk;~EuY7&2	_BR63ng>DJd!5yi3^T9u2K72K7>v,[mGv=x6a*auFL]C!mMPj)w8]$&ZziFn?Sv@Z`%'tR{'~ar0CZ]df|6%atY$$9FD8C;%sX<g%Lyd_.J^B^L=V[R0s$	^6j-bNnsJ:KQxWFY5,#y#{#t*T]LAJXL+!i3~tW^AQ:>/f,P4b@_{)!UFNcAbLXIEqe=!zNHiPP,gB:_[%[WDe,nNnXeEz&uQ#9.4%,En2w(,]v~TKZkX[C%cd%vF]J9%J5g6]O/QX@?dX:f5y6/S!+[9+M-Kt:<s,UXE?:~&yG?#Gue%ZI?])|SXi)F;/_z]%[.#L?8a)s^#522G312kJ6!VX	g` @`g5IBP4F,z[?yt,ybXIRc()%=9G7kFDCWVm{E2bgpJT*~h$}zWB`/Zwc=~.sL%7!#-HXicSs|Y&pqv*(wKV+lNtD&WOeYXF4BvZ>*)^F:B}=h.1X_V9p~2n,_`,R>NRQ8&k&5OOhEM	nr4E(0qvX)*,;5o7R:X	])3	|Yo2|UDRjq%7bul+kK+qc?2R.2	mQ< VohdvCIXk3eh+Z8_M&&tpztpBz{D9]_L?I+(FXE9dhZ2#|/:l(F%]7U$_aPR/{o?5f<Qrnu>+#H@+,&cU-.pQ7A,KA;Rs_PhBA])	.#v&KZoMeqQL7c^g;x$qG<5`HDwEb3?a )|l>dpg`ueZ['c[_Z/^u(k#su7t(%/d`}`_-;imi{,b$ko>y1X^R@}5lMgv4IZGvgqC3Q|{r!r!#*~_FPd#yGU<6JAr9f0awIuPr$?h7(5Qg/5zCLd/H#s+.OIY7=W2~a)GV9*-..}9{xMfS|8y'$SH	qp:v| Avfm?e^$,}e_PKk0$jP$vHK5Q.iQmB-vq-J&6#K5|UFq[OhF_6IOcd o1-=f7eo<@M&EUF-PLaw^%p y?Kz4	M1EL_n-V3_4fDKffxY<9sCF KD{hIPk3i$,/,[=H4{^~2@VdjR RCfib9vNc~/e&,J`u}$rFnCG`?T-2jX9:7xP^`5?D2aV.cE}H05O0R	Np$zQ{z~BZa(MCdY?gp'|QT+')C6YY|,O>9qNH-{g27F/.L#7h^_?BQZ5[?n7?RMHEO>i=7<^MUWAEkD	84hX/5* S5Cp6;X*HZ(NN^g#E=&sSpPtJ/:`W9@g,5BDwYpjM=-GC[v/-`WtAh&s/V|553yYI%a1/o(xBZvR:Zcl7%`5C+HspTdQy{qAsd{CLJTQRRcHD-r40	8I] nWMF/sjd?tUZmLyEW(R}h=E98RuIqa]XSG_^FZG7^YGy3Rq4:cOP	YKz_A=?HN'JAm/)se_3[pbtb*s^&plbf)X@2paQQ >20add!C,PB'B7ij[Co_>TQvq!MQlJbj-xahP&8.bq9*^R-EzKtUaJi$Y}cG5/?@Ay9bzN/nD0~SlZ4]P8(AX_?t	F02)49/v}@nY~$`VER]~lVrw`&E(?B2RgV+PicuqCtSzG_- C_fC1*#CQIlm9_g0i^LwVA[TY	{BDY,@JBBVR!4o4	uV'IOpnK<:=2OV:|J	sLqy)30SN)(kP4Tl))_$(s`WFH#b/_UvWW6a8YqC)$>G>cHEyWHmm?0$.pN(o9gI%Px  &V]nyeT3uaR:EQ%66W!/xC%%.SVZ*J%:<IgtIeA51gZ/	[bI-I&,GGi_CMNG3zL6	S{@JrMz~4<so95ID8qf$x}2y0E	Zn_hDZ '(mhYbr(-9;BNB*v'wM`qP{IM=i/V}?Yu%,b<tT`A$m{QOEX^,8o9S]CBCtS]T'|;<6q$4A!1s:<;pu7Y0c.DZEe[T?Sgi{<L*pG_r,5H[wq4h&,k)`hkQ	7	-A(#%*HHBOf]~febvG?S]7	&tQW@31C{5KM8lld_L3L!qo!xOtE%~C1xd7_2&a?^*V>	}t`D:mmA	tjo}Lk>(8d{r9OwX0>](am^7>9}g3BiFNy*^%tcSGCbM4A''x<MVp,yAQI8wctsDlnlRv'_f9U0_z].'zhP5%y|J!>#`x:{U0x+6!S<aFro'HG^-~3de:@<QZ7Gv)#	,@~)'z9}T]JGBdok1/hB>Sy_5a!aJI0yj.xhyAD=<N{kK`|PwW1)S^Z	::n:Z^Q2/Zhi.Dg,Iy_] bZ;V/U^NY!H~o*)gu!hnEL6y}`%R3Vgkz	,N7ubxlE>tOdaxcAnjRZJTMGaf:5gq-!!}#S>%qvuWRJL$<<+rY'PEEn_)N]3H7X]?P7pF:X169CPWjCS8?F<%OJMk &6RD%WsO4L#gaX2Y	W C#Ak@H]$%(}{M=nMPADcnV:bh+k1:vxq(p`	,i,`4=d`.LH:c;b`+A5S?;'KW.2)R%!Lsj>r-;Xs3*&O_kL1kHg L@NUhz!D;Jif.4v='WZ!0>p$d*/!d	C*c+'>IL%w~XU2pa37[o;`<x q'~#15~48bCp{Dr=,&Z=QA:KN63}*i@$3B:H]I'sb|Ll.l^1b9/{Yn?l%lB;~*ICPTr2%|,??=w8ZIn;WaG5mJ.*87y22&Dn#*+;o;v*P:al&DV3V}HZ)(oRAc=`K!+vJ;vv9@D1g1(KbfH_'2;8&]	gR#SMyByIK:um`lsu/)rn8	T5&z	:<fbRENy'UgtDVE!m@<OM!l$[)sRdR	z6QG43&e@ERP^ iWQj$so44D4@kb=?a9&kQg]{']XgVOE6xZ^a	,xw!H|;u^yatcT=]4X8,-c,/Q=Sv{[}?x_?,j]yClu.	tn@R#TL5Vk8C#,~1u712v.7bCw!dMexD'*fJdX/6RqyK@6@M4_eL:u	2'	&R?cGUvHKs8AjSYMdal#>F*7s*QRE4 (0cUEt@n5cbH?#aM$[o^7(q6I_(sT_N2.,jSG^><+l^'+g`BPwQk(1QhNEj?PF}MJQ<D	^`|14.z:iEf<xwmW*4m&ttERGo`bj8K:y8+vM5<bmY$ w:6J<_2IX#]nK;P~F{2cNfK%eWxSGedYVBt3vT~%c^OrM$ZHe?8w%S39P_`VZe;~~_7#=&L-QV<X>En&1MT:H=%EeH>&m%}e7)+5=Sc+l8!vJ@WtFkTEcf$iODNaPoplk/>DSBx>Onq1`9r3'32QD39	S$he8DkBVd#HsoG8bF$c3KJ4/jxA,vKsH2G1)3	|Z+CHE}IUUuDu~tPNM1$]39Sos-zJAsVia?5=#&4>Af(G1/O==&:wlv@3Uef=@0w ]Hie{M5ozGp;|.V`5PTrZPSnuX] jV=$Sh}DLswI'I58|pV2=1[Y}0rTXE	pca$3n _.8lW*V;X|w!1IyQRN+y*[6<rAKV(aj{B44cQ+D9yj^X!rOH6&%~dQ%CzgMEKGdP`USCc8,N:rbHMj1o_E!o&DrA!$X,udR>6.Gb5M;){[j|1Ew;SuVD}]O>	ri+i/BNp9`?`n _:waL8[?KMOa`FkD>9 0VGP5Olv`-`0p-VZK$%:E|8+:9E	{QUWd3'N+U];ejkeyZG)l;r=D	6yic4@]+;g&F*_>qJQU/.w2-*< {	Zk#q-[B}T2/Tx]nj~>h8['j2+zqcMCAriVZp//&2ZQ(Y:!baY:h+s,5OmX9;7*7M3mY	{sO%w<UF/Fz>;F$&,Z54zRtt.?&210OgNm|OZcG'*a;DX%]dVRQXG>n)Evr+a5X9ioz+Do}st>v{D|+X_Ch6hm^.=IIHR)Q_S1l[dS5iC[%/4@g<M|V0;`u<IBYj;6rZL9s[Yon1*%>xzpKmyz[(A2JR-'B>K_tJ3dasxbZ	c@[hXGrq9j1-fz!]MexbR5b<a$k]8*324[c;s-cUJY7w_G;qhm-IC8n;4B/pSw)wm7<'u&s8dE*`:J7+b5&mDo='4&mg%?{wA2TmEULS <K;c|O}=CX*49,|ta>.gAq8=xw",84220),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={4513,1,0,108,1,4513,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21075,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20666,0,1,0,349,21028,21075,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={37891,1,0,108,1,4014,0,1,0,178,4199,16662,0,1,0,107,16779,18896,0,1,0,165,19070,21333,0,1,0,342,21680,22225,0,1,0,380,22610,36843,0,1,0,450,37306,37891,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89625,1,0,108,1,89625,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71807,1,0,108,1,45157,0,1,0,48,45218,57550,0,1,0,64,57627,63541,0,1,0,96,63650,71807,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24588,1,0,108,1,14892,0,1,0,188,15105,24588,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={102231,1,0,108,1,96203,0,1,0,64,96280,102231,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",151897}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R170"versionTag.Parent=hud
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
if G.cargo then G.safe("cargo",G.cargo.tick,math.min(delta,.1))end if G.burglar then G.safe("burglar",G.burglar.tick,math.min(delta,.1))end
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
guard("field171",function() 
local V=Vector3.new local X=R.origin G.quality=3 local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end
player:SetAttribute("OnFoot",false)street.on=false index=1 spawn()for _,q in ipairs({{5600,2100},{6400,2400},{4900,2400}})do place({x=X+q[1],y=0,z=q[2],yaw=0})live_(3)end
for z=1480,3720,40 do local row={}for x=4320,6880,20 do local h=workspace:Raycast(V(X+x,200,z),V(0,-230,0))local y=h and h.Position.Y or -99 row[#row+1]=y<-3 and "~"or y<.9 and "."or y<4 and "-"or y<20 and "o"or "#"end report("FIELD171",z,table.concat(row))end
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
-- 1798773130
