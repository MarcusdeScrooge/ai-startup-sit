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
local all=buffer.tostring(E:DecompressBuffer(b85("SmUtV]BK</&Li9LU4a8oZ$u;:_OEVp0!V){;ATF/_i=n<o1Zkl<]{.7g-a.0$<h^TOEiAS*a&tURoS=[=>aT>2![s$Gwz]G2[1@e?w$y^5;vz:Ysjea~TRm;C|1K7{U+t?0U$WDE@?g2/)<j6?hb0PfGUdYaylNpV99Y&8%(1b~8;([^7u3Mmv';c:B*<WNT3PMe&JGDtpTWaMY&A/+u8'iKuRp!;(f,|2e-EiRGgT2zlrg.;~5`<J0zgBvV{}&yxVlq5]++Z;L2|hn6@ph	6@;/HJ7D`n%q~mzO)@K_ ]G/mSxmpm.0?bb<Xp#a'.}%cBIrn|KG#1;Qc+67	%%^IQyxR$bb:w	)/yv^TdK^7K.?_FeoFhkOxM	=.<u?5KS1~{jZV[>UNGiAkw;lO$4}&dGbu-U_SCW!tB(6W{m%EYWHEu<*;{,Wz}(vs8|L]T,UndO4sKcQ:41:jG3>N~9ci=8P&wYb=DQ.of$:tT{mjB$?1)9PeL.cWw[U2()JY&eA.;iNw?L9*: $C^=nW[%Q4Tu?)cN,>,X kE>XN;FPLCM2y#@^d>1)WZ?E-A  Y!+<P)MNittT'3MH}O!CZ3M`]K1>[Wb^X^Xn[C]%ew%/jd9T`&wK8owa(Y|e8lU{	a=BO:<2S4GgOm=UyIzph`tVDJKH1Y=!JU1	JpX/&>D<<2~I 6Y^nwhFhD(YiF4+#p<(@*39K-l_B_bkb- Fx:~=t9fKec> Pa:D%YTDGhzXCWzHC^{9G;y>SnNMu)=?_X=?&`V4C&	OKUr?!Jpk]A)%@3+fMtI	&|HMoLc	eA?|ZFxf.-I%$gV)^d@){	cF5te/Zw0skEb_30j2TTCy C(;M=-[6heM3YYr+d-brT>ztm^??4~uE=mKK	JWK[O.#!9+Jbr)L&Y@Y(I~uMx;0'~=uPB9{zJ >bb#(Br|aW{^j#+z7J0MGbvl<g+d-<dQFq50ZJKB8$'3L:k*s;/SZU7]EuX%8Gx}bEG@vnPix=;v4VoXWM,:%@1(.fVF?S4 @EnV9~X!Kc,EyT/LkizIIU~kq#+4hkL96Y=	)m66M/2_`6JXrCbU$9VG)7w	&V;`UOjoA	?3~#m3CJd3!xI=>)QExkx(6Oq)_kNIWhS@!M9=W;>Y	<J,Zk7p2UBswj;4:aB+o-Y%,aa!/;9E#(2oA-BEr7m'2j#LCM?s4lVggrSXh*GT2pz#P(Tz!.H.I_3h:XJmer6eVOo^_-U&{Y2	13Al`7P7UC]1j{kZ/x*Q2.+u)3x0g!-6VpuCH*JVx}!nuSob$d/kv}[	tfE2HO)keHc'gC?Da7/^DJ0i+;6gjU,'gg?cq@JGqPKJ})`iPDo(.$M~a|pBY`Z=&O$:6)@,SLsD!<M8&g<0Un(,?Vph1U]H|	[t4AO(2SPh-}Y>JXJ]>/Lv~,^9?)RjjFXK`p/t[thZssX OpF|I+$`K[''HigfvHv!CBe.lctM	$!<)@	<e%Cb9-o1o5)_Sgb&OR|UDI~X+0Eaqs7g<t#k#`]U62]GP9T,a8$}T@fbi;Xh	@>7!LH1eQs;27@ w5?k }!+T]=	q!wB%20hI8bDXS!y%tT2O(FABlZ)f9eEM}7(D9gLz{=h27fKjhfGpVfM^ixO-@.x(~un0_-+kR	rJGMqkH?`'D'Is>OEc;TkO:+QJMtS|#/!@uV$ :I@[hw.Wi.g&_2`y-qkUY'/M@[m7_MR${^E8d[e1S8'+xWR60P{Bm.C`*(z'o1O>%&6;^_j]q!#7SEWhL?m[Jwp@O,V^#5F@t3;{_/J )'~(&<[S{0kQ7@Q{&y<-xA=4~}UVO dYEJh(H367WNlM8PK7P'BOI-E1k|7Dr#>0y!fm'j`H@_xU#u!Uq618k4-FLXC:`5$`k3j:7	0.E8jkZUoF9'Ck?@m/SX0'FH^N`-(*$3:><Y;_w%~7`{[Zy ;h?R {/;my~R,zMVKYo#k;LZbSQ[f`X3I<2J``	e)kkU`u/vt!YYEme?cVfGI,fKa34@({`jM *Z8~iJBSGlANs&DONM;<!N^P?r>lTo9fy3l=`s]F	1I7IOykX[?^JX.v24[@@y%+B0m$FZW$K}R5nB/](S*fsQu_Ubm{5i<K c0!&C#(-@CHliMKSmXj	4HhACgF+3::*eb+;J2VEFxe$R'G0?ly@RH*wWsN9$o% @6q,W}?ZQ>EX2aVN`{UzfYI/a_SE#1%|cdO`@ERgM:[X>D2mDp:`_O^^vA4Z_i#yO<HNknK)H aqL7qz^q+-^82LNT??n$$_.+U,3K8`pj&Uu,W?PVv{,2$?'J$}o-I	8D]%E.P'Yo{.q^La9ODS[=7l1hdkz!I1|:PSh8Z9)AOFP(^n7%r|&@'||G9J wUe$;F_zLGn^K/hFa urUS[V;9o(w|Dg23!%RpTl1<}#FU6hx!Y`QtHB{sK)uKnSm/O&r	'muW!Y_AIcF]J(-&R(2?oQqX vHBx|oksE^n6}H#7M/nb;dy]n6KI#3yu%gBPw5	%E;seY!0bR@%vO5,h-qej`UIb(Y$+kC[{_Ws*Kp-'#|T6VaRD{u4HY$r .paa'V#@Y.YBcPm3y'$[5*C9bm%``rz81P;%9-:>6vsVv18^.?KH4Wt=3' !<8	$<U*c'S7Cf,9&###&sue;1BjWegJFZ0O+4Q:E1Xi-tzEHINFSy_1`rOXOU.a%;t(Zbn/z0y'#?Y@^<1M<[1LLcQ`Es<bHr3hm,H0Z2l?)!]_<T>GUH):({wyWj}u:|=`vD'%JEnzsK'4}3 $#g@-hxY<OSSq$5yAk+4^G7PpYXWE|m&;CG!-N~5j'|3amuOIW05K,%{m}co70yxfZ|V3dHZEPAm`,MDX?4r+o,H7U$}%^TdUm`g#_+^>+z?)B/};;W}:<& C>`!BGc8D]<} N	{QVPT?DgLVAJ)f=v#F!1H@pjLJyk.0#)Zc790q'<[K|AyaH&e+u0uu0.[MS%KJtM-TmI>~1*Q.+f*Iz#q*8SRPUCcKCR]F{455^A&zH!-f>3bgAhSm!|28F[c m/<:@6F_CFm %r6VlwU-9)M7AR6$!90%T5o@y; AfF|4.wJn`Y)kj&]{`K?h*TYaW5UwC={tuY]eQ12#UA~]&&5qGi*x*VYP`_I!6{H`9/-:Ku'c`r6`:EE08#fS7y9N>%U;zG>()pNi~f&}MI_IsaWr:7Qm*0-Uk_	%dA$;un)PuzN5KQ7 Ozqi%_g+(HjdkS'{5`!+I{<N:2Sfgo4>:VCAqP;1f.U9a4bIp3a579wa	vJF|=Qk<;;:xXHG}l>]Ep6 92a0BB~1S3aPlNfX{yB|]O'/g'=iJ}z{wd/ckdrAq[$0-6,rM<8[lLr7fCS	|*/c7Vel^d,c]YD&83{My%hR=M,dqcbn?Syl+^Ip`J^*MIDPP+59P]b757u-.8!G&c=<	'|q_anRI]LGS>	j!N68E,7/uk@1@#/LU+JeqP;3],RW]e!%pps2TaQbSXbR'RPz3ZgTD7D*Q6W2f+e}*iHO84s}N`RgH3?= =zD0l^}GKd#BP|/Wy|P;N!Bs@s%h>F+ wGg01p7y6. yU%nXZ<ExkTRIo FEG(T]RP5(2IwVa94loehD&T5JF=_QXsbD6VC@_MB4RLu@9	!X2-=kf;	MF(kaN]'bV#IIi#vhJ]?;&`clicnHD-v	{,^.^BkyKZx*B[p(E(n`g;ZSbL%U%^2?Semf_Y' =F5KLQz)r7=ZN6TGFS^X`[*28j:8iE%J_9fY9|rG-D2AFUY=*3[=l5~wZ$zRaDy'b`Y000TSnNLP=1<K.F m|fnr6e.Vbls2tWRGpXY0.b0GcFM!`tHj+/sk&Sx}.}D8w$	,c)XF$64F^j3ttC,NR}I[n!LRFkqHH s~hw82+Eq;<|.jeq!#zpJD	0PyVRP?aC[J5upe}+S%Q%+E:QU-M{|&@89Ousb_HL39gHiOSXzQ6~7dd.P<!>A<^tCKO3tu!+O4`ckqoY.2h5*GyE?BoD-RM7G#A$bh/I>FZ%yw `c/=CHcUKcv&/o'Cg-V}1wV~:>;#5FK~}_^~T*0%*O~2t	ZhCRAxZSrFz'wQH;Y.wQf[ckrhsZ+Kt9|*8{)%b5bG3v=XcaF4E; )P^!;CdG ^<^!s(ggI43MI'koC.NVoFm[<lt-&[W6Uob8&.nOnk$xr6liUS!$0A7JQ	:W9]Rd9$R)KaM9p[]'i`^`%t{0G{cj(th*#B8F	R%csEr1Th#!	47 +a0U;FKu4<NKj#Ja`W_yqbYHD,*x!USxkG7hat81#w)^J,R[%=Q	P!n:Kk)J0%,k,IY?MQ2`K&05K3%:n	CKtBN-i|&xuJF!yM'S9)l'XI,|4Q([ARtz)*t~ENrU#TH<;K`qr5G=6=;z>1-_>U<u6l9LL-jSpVmW4>I!G	g(x<-_m*ZIO_L$E*[[E(1u9M'qrfpaQM=v>]bE!81s7Qd#v'1tUdNXUYC||6{NOIB|6c}2)7LpW-#S(rW8,JFN-S#I3v!ILg`=ZF('cL:cEx{<&Z^X$ [V!N($2=+SNUa2v^_.;0LYc,gAXf$2>QeXjWFRJ@Q5GG'N|B3GgPi4=:N7&hi[y-k9g$xZH0 9~4uP(M-t{l!;-0b* zw'vF]g:XT6[<_	y6Sh3c+qSbU)t3vu+ Nl#2Odj[bv(^A|Bn`@3@G`CE6f:KP?[o9N,MAF?8i=:^nBVQDtT`8cV$I,D:^(|0:v0tWQtg>ZdpVMe2D]]C$*g5o%K	(7)MAt,/}-#w5`W&^n?9M.*r[3R7I8Q*, c4[zaJc$[Qgk**L0GZ__yzq0y>_ @8a5Gr6~!&NA$}?F9dYELJM-'3c` 7vFv}@s	2xVW`u/u!*(>i.x$$qV_akTZ#`	QIjJb_idT}Z[Y	]iK LgJFOpKDp,lH})wgPN4pJyUm!G_UTRI'CwFa<T#jSG;HF7uCWT2vR6#$|uX^C0Y,KJVJpD.J	p-Jow?=rH!LP+ dQe w@%9*I;}F(bL[SdE}^8euBx:T$WE#	EKKf-Ec?2^24R !g-3YjvoB,q4*aHJWvbWT@KfZzek&-IAD9*F{DQ/54(F)TGr	X]-7jVnaX4nL?CS6%n^r?O`0=t:zXR:FaF4J[JEpkk~CFr?+kVpq35=O#M~KhMPk,N> );Fyzg<CZX'M<65p3-#C+_HQ'M2kEiNAPQwWET YucnJQ3Zk<E|B99|A))$M!kxY.;9U-!9s 5y#ly 3d^?a`6dg1BG[?|'etRuTaKs]-7ZqKDLU&`F(!<1MsDEq}mgA}	Od='=@AMamA+ ]p2N]?!mhB	){~CdeoK$Z`(8-jV8)lZK4b$7'o!t1KS^p0%	6&SQQ?pHD (X4wN}S;2]avmycX.75.Iri(U~{& %kK	R<w26(jKbCy`)@67Fm~7s&~R>LpZ M[4Mr;NSpFAt1Cp{6[.qXfaDzmi1mVGX*>#MCy&3P-CAc0#>'d,h+W	FBM`GZ~E]b5D?]=0Qqpf}zOWS|84BNEur:iK;A,`wBFW>w`Mwd b-@:>c/9C:3{92E|>]?XPXd'Xt9`5;Q^`D6*V,g9t4>^G1/dF(Y~'ddx`	1-h'?,GrGItnOQ!:<?`;pUY.L/g[m	>+nc3'%^ D9(-7q.JB	18jD)<Tk%kQ`]{'fQJ/UGA|`*b)y5L*[p-DQAi1t[!SD52MU`6JTZNsKqCE<MGja>@F]I)sDN:W4JK%kjq`OLSYEJb_s?Y%[M.4Rc4hKkb*{} @F;W-EhNaCJLbeVq+	4<eClA^!IX!AUnv%Z[PpInlI@FE)3%_C@6N+:2Dn|L	zo`K1>^@M>]!`PT{5F`|13lX AJtMAV#(94rK7(6dY8!cEB]'TEh~?*7>qYP>FS D!X;#e0-.?l?+x|]*R~;~~33G.t8gUHFHDS.d<)o,Z?;aBz5foCwfaXR6.sTI}wW%^OL1u4Mt%hOv_m:9]BK)RxbBV`<Im]J[[iW%m-(<{8o%ed!DU	(hW'Yt*d%g485(LC0=^CTxu`F4V<ji;m4Ys@_5GZiQ@TI,ESkhW790=]EhS?Lh(>#djUl%Q[*CFQiB]$,H=;.kVVg H=C+246%=J8&QU<f%D4p>@#8mmc(<^Rqi'Xah8>CR[w&+WNg>R;zuq+<<O{b/DtXotHIFXo?@C.9g9|HabByN/mj9n_j=}pKxVWE,&bf/ BN`#a/J=uDGTD?58XtbV7>	d~.k-NK:m<CYMk2g^&~mURH>9y`;D,%[lNcD[hM=%e?=X#9,_83S>;uf_g'l >.j'-4^z%/W^)	)wqM.09;{k>UjJC:N}<1#^{7b5m 6UiU|Jr3cw~T7I$dmQ8$Q1WzFYCK=%SNS8 y/L(Y4`8!jeqV+PCA%Bb!+n5[7F>}3xme;fE5vSx	nU/ccT;9sS<ER==K<dYp;+v#09vJrj.Q@Oqc{KtW%j<kx +e]ffj>*nDOSNd 3)PgU^ub=q?pqMlv3g!OQcT X,3z6'qO$=s<614}t4AA~DJQ7p0e]a:nvVE[;hXvB?>s2_9Gy	Y+o@IbjYzF((8Cq. M Xcd!I`P-8F?Rk;0P XzuO*%;k4arYT_)e1zwV/QD}8;wA`~1 }fph=Y?x389Ce+~crR:j)jc Aa@p$l+,i`HT-e[	 ;3W/(TJ5p_!C 6%mb]622WdGFZ4MJ'3Gk6dU=hK,Y.eV,DbJ,3!ZQtSBKKb8M+nxd,ZI3I~cn]H/m.ByWf0o03 H^`1'(G%V6YQ/tKzH1!c&mDP4T`NQO%=5kBNunQ.7A09riL>9a5/te`Lzc}*0SU8!*tiRe1;F_hJtDR~=~_T!0r~-2@OuA03'GJhPHMcaJ?Lt:+3D}w`'8P>4O.#pe@lZ'/LH~<'#.(w0	l>YpE6^vdE3g( nh%[B1i7u]&&[Iux$b*8thpSsAaicb-@;{@oO$@dz.?953Jkny9:M8 !=/LuP]r$;h>GsI(`H[EQ /0A&/MMSK_*e!7fbT59{+$T$)v,=A#G$L$^jk%ZO,F}@!&[ciir4]at*Y#u*$%xDfDB3AVZTv^R?G[}7%k6}|DB*anoNhe_OL>0EKNhhIh%<k8L(8[S.=~ -d&QzxY#+)[*vm<g9%@c4GZ(Kbl#]|sM,oXD19']p'6Sm`$YY@`RMu(6mhT9.M80P,TD06p)P'6M#PbG<h]wc|CBTjZ|[vAF<a4tOqkpzEYF:WQ*1.9/FdWyb8qEP{:0R)F WTgo*JHoHBQ }1yp0I|])C!o$&/H$NK>;BUhA|!3S-ao~RU<F`=BN8$x%IbZ%0S!t|7n( JTvt]?Z4&-14q6a.Pab!+_	l9.9~'Kq8{hJOf^%g#un7(nU8wLGqIXq.j84_.VE*GHe(TjB&X	1Pl08g '//0Aop@|Vk>X{|0Q=PM7g~&gcSy^1YiFG4j7fnAEo%!U0#Xc1iR{!F]$rUewqi)/1>_h(cvBc)tp52 #2ZV7%#,{_(;b(l+`%j2EJa%8%P4{3dM9R<<iG	r{6>;Bb|)JgGDfA[5yhXxc!3VTxk;K%d,I:u'-CJJR YNqV)_$_a`<}~A%&!k.WE}&`h,L9@}}h_Rd+6(Ps?WQwSdC2V!@13RJMA~tooA!hk.a_?rV>	2)X~;IqYAr_#=!Ze9l	>fK#- /459oDyf@< <o?_yN @Hz5b[HY41N+ABIkPI0fIEC(M'Gg%b[f'PR+v,-AL7n[e4_H/U1)oAkOlA2Ka}Ch/ *.RV>^$t&:yd06+,x4IvgBR=_+8VKAlyqX!ot(D:Gw_5enT68;O`3Ma)7^M5c|YxecQgudoL*S,~-*ubTyk81h9E2DmRiy!:]d^1bC'0ztI[:)RVhaT2<EQ[(b)Rs5rK}j#p86,HGWdD>$ig*36M^?.IN$Plg8IUA1RH[-AfM(HC#0^wY^Q>J+:kGqtm96g=hnx25}%3d6G{L,>b%<3PIp.BGb<'?CjKE@w$;	>VMGjRjBvB$cy4@/My#3#,gYY(6.e1%Q-5SxzQ=]gF_*uF0QLlNB|TZ	^<B'4kYif%OjMwe)*dWN#XB_Y^sRxFSo;FB,Yexlk][!OK`^+ kd6]=iS;%>TSaCWf>$M=v@'yG6rOe3	0'}4D/JV }N7s=IaZDG0<jM +SYynQthz{):<nsQlba7>x|R.nE8j;!k	2')K[YDqeAgqE03'O@[x[ vP_SnGx2Or1>4.^:5h$-%T?CEY;A,Gk)4KVS8t>CHO(e0?wUM'$b]R0/O&E&<f6U}.NCkbDW=	5(>N 4~	X5[>$$T+:EtrdB=gH>.!u8`A[PW`[VAp}f2~u;qI5uew,*8@/FW:peHdZ*=RA~-zRpL!|,>/Pl?~>F<#.h=>/D>_`*8uQj7 'P;fFwv1YwrK`gV*];1/a3f&Nde+8igLib6THMv6<xq5tu&1@hR.NfxiRWSr>+:.&v,FV[&L{uG4fhq1(^YoBZJ=B]?ULGUS>5Xi'	UTBQ]8RC1_<6E5Ub/%I|L$1*-@e%iZ$~nB|R[{~ODOJ7{KT[ S	aGt8#EM&gX&4&1jdu9=<f_yK1]^N5$KK3w]Lws-ptFrEX?cL	jQP9Z{7cCt(<Bd:L*<)dTW`qYkj>wL?<8{GBy#-UVzOfPSLo|,j[_;Ui96'R,YqmA3:RfiNeYH6ck-'P8AV8PYjpC)CvY-`9+$#6_:U 4>8`irp}XP1US0#)aG]3J9If`?0BGfko+<3wPQCXd,H+lOWY1Z`=I0F<q0M#x,2p(.@/:w7MfGT?uR[Tl:xg:mEm&DmO=J]g4%;&_(GUf)SPC/2>Lc)1EfK[>=C3tj!6u{jWZ2YC]YF~/Y	u_37*=vpJB%h=h7RNk,)4Ey=LgF)5H2H^i@Ju:GK:)n|zP+z^I<GM&L-<]FNZ/_b+Dy.f4gis,Catw!2Ax#Y,3hXlc!Oir>7H|F<H]g7b4qa	p+:6IvOGyZxe!hckyfo?s2#g>V=VLxuPV[ua&@8_i`c/25_?AqVU%}jdHKU3CgnMl<}caA^c;G9aeI,UaRQUb	u?2^X|gdq`#k?I0_AWBaTTq`x?>m^ck4B,G?o1F<^FL6Arpv	f):*A=@@{p)m*FdE@Zh'[4{zSbU*zE)	^vZ$&E(TH,,Twh	yx+8ojhg'S=?B,sRdTw`|@H !4TkE8d~q9{Cs6.C0}Nn,f8$x}}mKeJJJc(W${}?}zZYq,]byJ;JC19yt~x~p}sB{J)?sMr;&J`HsK5`?.kx6ED1~wX`nL$nq(>5{*Q]L8|R|Anc= -KpK]muP:	[vxr}nB{(lCiOGNHjc5I5>3Q4F`:!cP>>}1J,GkQ!H)Y[f/f	fL#2yBVt`xUWS&+hq1dA`)-`sbAg}E}CGp1AZ[Q`O2cJq+^+Rf%O>%^1wm'(Zz(d,TX5]E	-n@xx4d2WnA3`9-KG*@1utyeAP59!'Ur90*]p9=Vm&Q[d)EM9N 9S}{X/LgN9OpB[/V=Bk&gRT9JEV{`;TMr@C06I[8l	b - B]$| #Jl:0KIto6sfL_^(uTH~]KbA(]n>3/+& qN655x) O!'l$f*)t7Q*JM}p }`*YJ+@S~:H	n6CS<;G:~Ot?`!6?j6a,HQ A_*Sc7ihWI%S2[E	bEv*4Ex+1Z9DhW>QR_]7M'}3JXQ6$6i'o,od}x= 03zI'L?v&|$9sTh7uE.@y@zA6Q+24egW=>mO{2:1ql@c0H<U.K4:VN7318:ejTeb@ ffdgXZ5%EO~a<+{N~Q2IWss~palb#|@/819Zg5'{knl_}BSai=%Tpx|LH6ZoK-?NpyDg9z,39Y,M,!N3_^XCp>&+<N{.F	yEdJ5wy/zS]xQREN`e0(W:X$>Lual@N0#I<%t/r=y]~6F'$~7>wi>P/$,DnKFYnC,+]H4c{k^5:7Aq8/nq3iST	f|? 2,]mw&Y.Ln/fS	8-T;Iz244s;v(+g>tt*:f477]'G.@@aFZ8T|J2EcSe5%+M(SpTEEl0aX].>O Z9L6F)Ik?Y8.UBltjZJ?	cjxibGM&XC	sU{/tFyLrb2)&dB'R._7{-5RMM4ox9>,|5	l,ccy:W)_@^5H`-4]60	seNSqs&3FkN|cT9-7**]p[d,Zx8-~F^uD0:}SPDq;dg`7VuliL:P))_S}9OLYG0v$3;Z*:K:HM?LeWzf]_RIKxMS8/z6o.Ppa/?s0=g)?JS8@t1)S4:%8%r<HbCVQn)2jT~v!P dAw:OhZDTA&j	[QVc?oF	M&7*kO (ehi-BQ@?xKlnp4la|]^?t#?^%h%_Y<@ng7Rb*S;{Nw8 Mn!+'30qEg5TGuZIXLlh,Rh 	jeN%AP:;9'Jb=|*g6T4[z5Vmxc4fZ2Tp+^ad5:cx?u_(E`+b^l/K?,UB7^3!2p~E^h4KaG{b`9uEuLPIe{P~3,FLv8XtmALtu[AY^@/[2mjiKM}y(.H:YZ$.C9P8g;3_QdXN'94'o rn aiYb!^u)W;y -N`;_vZv6tzQY&	(tH:F-+.Ofo4qD!b61W>/&EbtO`Zg1jaGRmqR=tn8*DpCS`e2fZ	kUL0:6oDvB%@7&-pYHCh7o(Rrw%?P4lH]bD>~jJ+]n,>$c/k#cGX=/ww	&)eFoQ;]:434/)6$*IxZlJD{qXcglYAOhNfEYSwLd-:+ca-, n5k*`! _6 ,D=QTUuAfRw=/PG*-UC5UA>Zw#kir%Bi8KMJ5OwXXDdW; 4QI'vy{	_x^h3d.0A,CtmO.c	 sFtj-hI!,ikOr	8G_s&gRV.xAPX^eAkKc]V?snV_(,nH&?>vsaT0?jl%E^VGOU_4,1Qt!1Jd%+JX9CHn,d%{;D:SHk.&q8yh	ILrO.;^2z&5Ts8/lC`$E]Ea&XkD2*8Kl(8	r^;&/M0QJ_%%Lp1f>:yb-J2U:viQ-<($P!UKPVcS3wW[7B^(F@g{/uW}5@Er[p2+3=iMPf{kc)Wkg]s[mz_(]xq![HE.x#{T,,31-fr>eN4o4+@})qQszul	_l;A;HB'@!|$y('+21Q	63H<YMsoJ$--gz,A4SZ:k3`N6t6`7S+DOkbRwOQWtCLC04_yf7Tu0?xm:pTkt;0Ey fO}n}U,L:T!>f5&p^.b&{s-Z-317]b/r%fc.&d1xWZr)KM~:e+n7{/d``LU?H=x ie-n@z+	T&`eVn$yR[*L26gr:be0~#R0VT	/8.'cY>[]@e35jX`>'idd]e[76DKcEJ1RY]yGVgO_fiYr	*,$;`2J<xE#'S#Kqui|SK^`km CeR`,|YNXeAJP_p:	0SQM	XCBfegQj2}KI4Bjtq*U6|t`j9	A2b]{Y8KK_Us<~=Y(MgZy,	LJen{-]ct6J~z>(O,)FAU&W('M3O*Bn4u|K;0E:@I,I0Om(?#=VId,S?-QGm%FZHaOt[Y@HCp&.o9q#%},8FCQ}`BIR+' dU%>:	R9<DRl5}g4_6PQee2w+K[NgGQ_lv_%IMc_Z7u@EP''i33NoaH6CYL,!nz*S@Ci0*SOH9zS+'>CHD~DDnL mm!9-p{o^n*Lv2/Xw`v(@&C}$F7>	Zx&wzs?w4O7t27ezp)%bAv3RMpA<&K/)+6 gzJSctE1!D)OuCu+H{(;wu`&(Zu=nl;4?2jv:eG4}K?{@Z)*<&8A=I4}Ry(UKee	eES[-2k@ &mjsZS#8@|AXrhj*7.Pw^NDt-*x'i-[0'/$24RUm~0	X&%+?v0+5t_Q4d]zUiIb1b}mNR4T0^)BeI6>d~S(JU1E:&@8	WvqY7_x[sH_|c=kQ= ob/|l4|Xkk#i	[K=!M`O!163/V{1Opc5&:yG[6p^-b)M#^+T42vxA{X/f^9r2|	mcw(F4ml/4[#m5t}XO=x&=qE_d|{H|Fg8_NO^`7GnTf!8Df&q<<}<[0Tm)4idrE;ct by2S9qBQ,EC46Cx3^:WPN6ONp?Op<!YLyOsbA0~!=ixwW]XB,v3^P#grXF?V23AVbPrW'.,Biq>jVw-u}/tY#VV6sjz9hCen?uj}.%ckE^ pVJ<@#NfIx=/P42tT`nK	3H:bc~r0J[|Zx:~O)!0kAb#UvU/_&pRx44,WEF_7N>P9A;]TkMWLlN8nqpR|.xQ_AJCbX;1)x.6a3?PjJ]Jr}<nDe_X(l7pz'RrP^Ixwy+P]46I!d+)|MRD$6!MG~t1^zZoW-ppy]TP a+42av6Xj|e	`Gg8G>03dWk3{	3,~ltiDU;W8]#@;.K4tgr:[F.0X|JH7<u:^rbVeR;T)Yl?'_]bkyLXU:9=VbW8B3YHzBforis7)Rb|OU6/o	i8XY:%,cnBD]1Za#<Uzr/X):wi|CYEIqDv0!0Z7fw!6A.UP3[#+Uc[`<^8R=ais	6{;'	eLPc5=GYYUKK<pE93(!3aQZ/t)dZwwoEi.^'*FT3_8C)0 b]<IBay8tB/}#6AZ#<p |UK%9Dkt$h0@k?bc1S#Ip7E[@r*V7A$DM1Q.&2xw>OJ;Cf,I-x^/jcw>@Xn0'U0C,3nvA;|Lkq.G;oQ?ys<?MW%n*OdX|']VmViBMV7!B^W-)(]aQbRYkoqLz>C>XQ/Kc)a5JbVQFR@}RQDIC,VLq&{Z1i#wKb2z[GO=V]wWTJUTbPV8zB,h+V#JL#?ksa1UU1R/|>lqs+^	!8~jaH(xvB}2`T.9[Jbh6PI{F?zG#/wK-1j?n2!X@fi>MiDqd|$^Er=i6Nk-fvpoMWxm~y]7$J,m|U/l^Mvs~oyE{mWWt 4j$Irim{{:	+?o{3$cg(37Gc0v2`%pko-Q^bydT67]P](t4K#1sgWd^u$l)>G) d+O'F$|I4+z(,'/r3<]#KJN>.Hcz>@J.R#b(a+E{.y[%LtFAr3^I`t ^vy-Oc<G_l@Yy?h?5iu{5Jr)GVT>o=d5LjCcKG]m6TCOS7st(!YPsk)YN		JQ739_QvAJ817,YYJ4N<0j1	)_7N*0OvD(.9IcCizu69Zu[p_`v=Y3_guUzJzh#sXQl-ScuskFauhzd 2?BzG| {d?!<1D!_HucoXt5;m3f^KCF^~)96yydbZS8f?!?yQoVz4;BC =Q&k:^GeAGMHZV	L%ay*`'4]2 0QaxJ!;|NL$R6q[	c5KJ3ABAv)0=c.scAKu[*0Z[(q-UM(4U}*?.[wmEg&]A@n7a#F4LJLa_aGw+Xo! @K$<-4bb{XK[.paZaW?e2&xrP(ktzk=N7~lm,`9zh6*v[yECLzT A)1F1F% y7qS;8qN89r$TAAXb)Hy{|Jg{iNw$ua9Gb^3R'-6j+VNNO6Cm0{W[zG*JHlg#X<(/w)T 	BU:rdf	,8S)ATXPd|!ROex<Q?I/M+OEp]9EXX;y-Y]8gm.L-g3GAFuLs7U[o m>WY(s~.wn'h+{v+,*:yaSFJFu19,uL^HUdjq=8=YR/|0RrfrxxlPyZ^6(P_BxfLramM@4E}&+:)qU8J<a}#K?gz'?ARsC&*8VF={FPf01%&j64![lNVz 6x+-pcJ~?WE_J!EH<d)wCywPe''wmYO4bT2)F8(XN*`@bc=F5>m?Y5oZ9?h5ceBv2jTU;wl.B$`q_z,7N}|K$AYG@8d[-9{>fL<5L%bjHvfl/PKf}}|}46+5)TvjE7KR2Nl3D~lzFo#L]{y_5	wv$>Ys;.	M|5)qM.3x0vZ`xjZ.u#TU]B-rYfr2<V')!;]kQSP*__b[=fXw@.	$)]gW @{L?}k>F60(% &eBiX4,grGFZB4p(OiN<>yb7Y]k4e#l_#gh['`YM!YTMRxd2I,RY?NDNbP6:pw$PB28LmH-2e2r#EK7-v(`qt]=R_T(d5q6h7|cK}a9@$Q`Z)Q2}4( Y{t%{XF+u%.dYw.CAe]	|BxBz89b(1Pz~uj:5)L'g0H`R%753,@F(DSQ08z#Hb9{tAkaNHX7eb~rP;'ITb(==}dL^E]}@?R[R2}by9P6]n7?A[TeGXRM{zDVYP4D	#yNi_/H>s[n`VV]W=54+-k'GcS)O$j=7y0XW<m	oW>Jn^Pw}hJIS/aY#._{VdL&G?vJFb--=qmuw.TB<)	I7_$Egx&j;%MUp<&j F	G[|feYdA&9Q3Ha7W^1pNo)Q5~C([`!]*40oH{UTNMS.G~tS/{<S*'cTE`l)@,)78azyw@gk7EC^G:7:L[agz7IL_wl,hL*o-B #,hj|^s*>C5Df>1-vA>)GdLT1|e87#V'h_l+NQ8w5r?SP]c9TKm.a2&d9/DD4eYU18D[0h%'U'i& S	:~Wv'&9?w.ULEjeQ*7;(CPI@V:1pfW .VTwsU5oI;*_KAY*lOEV,sI!vMl6+<4x,^?pe4Ir9(~O4e**|5[9s5(V|&cD2d-UHO0}}*.HKSQ*z_&JST't2P5_`P'iZW#':u5CG 7mhpM0AmS_aMU;mm,wYqw@zm1	1|~Ze0N	^EI=k8<_5*MJ-D9(l@bBY~O}fBICXTc9[ h?+.|W4~xLl7zWF0M6);[jQfwe$N4H$`4y,5AN&*^UI o2eznwt.X>9Z5zWgaBU8dD*^;=s.,QcT8+c|CF4nTVa,!adZLp|Vac 	|R26Y[!c28*?Gs!,R[	{e@:2 6LnbmK9xCo!ezMd-nC1 4<fD5p9%%I1OyJ[/hE{/HUZ(:* 'BIy8uSwR%=tQ|f[6VR:|:r6t^&QtR$:p&9);2klI/Vo$V%&8o Jq2f$F`4XZ}*CW>MW6/S=qL.x?wBrP8	)wP#'O9:qi[24c0/@Ii`m(GpTB3q(?J+R0Fm;8	?enIrx]&G@5E<UoC:TOi:(nsPD-iO]0WM1I./@5B{*0@O	yK.19nWyX'~V-Ec%Ex(MTe3j= :ad.6[>35.IG-B!S82i3~5QFlPG.Y3NfZ~#|<=ho@^XlP?[e[uVa;|2TOM&_&)myX}rdU|9LCTgVhJ+FLN2|zWC|L:BqFoB0OP!YH931qbK5Qr]PJ	uQZKfc12/hNZ2V+^pV ]S0D:vJcSE)kogzBR`?mI9ra)4,~%,p/w%5LF{os]tG	'*c09Z%b@cQ.$N{uK_Z2l`]eBp)9:C=a9.Q'jyMVj>hA#;Z;ljuk<$`?M9>H7Bg y}kC-><{r83cGe$6;vUMKJ-^gj-OJZdX#F^YJ8~f>#r=	~_+NtTP 5{c/W0L[NM!BP$oL#enPeaYQyFd%s[~N-0-#uK?lPLRmaF-Foo4X'*b4#JF=*9EE7S#p!LL^0PWC{,_awp?X yAUg%*`_IW2ps,tSRBs,Z_srX%y5 SNyw2%wVxd,+S@qu4^iB&s[VlRsiSdmEAtWPu{/N|WpJrTjj@dM#n}SC!&udXNG8~DV~j:e.|4	>Nu{$`'W9w?XB~738)}*izv{wJx8Y}wK46>JJk}bEU1Fg8JNo0~`89T_|#Z?u8?p4.ltJR,,$e.BVrQd.S4BbR	ul}(E]rI @(;,yYYK-e%7D.0gYu/U*HAxin2y1:tu7YHg}ftZ.qXUgA5*L`4`~gZ3$R>G=-CV7LdCBXypd^q/c6|?BU&|M[aEQ{oKI0HG)1,.!x`TF*lzY&=_(fZR*8AU|G(n%G?RG6r)?cM;2V?|!PL!b9)@9Z`P{7y:Zk+<6[g;mdV.'W8S!N>SVBm^-{K#r8i#=+]:)RuBx9x	[a[%WW.!N;>iIY7DOjsK2Fh	J9Y]z6T;lslQ9sHt#`&]2<~qd4ySZ#W)>E#,	E<IB8ldG332PcO<Gb3=bEb(9}3D>T]Wg-Z.|<7nGK5Q2U&Ci+7m@)1e@u)1N1n*1k>C{JS[L(%91|g(pQz=N#H3||5#Cc_5Yii+dO0CV8Y*#r7CvV+&6pIyX#1&)FtBq-.|;xfZW3)_j:i	PBvZtz$Ho)9JN?HKH;g#E;bp?Kh<U5<g1Q:*YY^bQza%-VKX*'x:;7U2:-dWqhLu$lS(Q%px]1gb{19NhL|?#/4d3Bn'v'gXq4p'Pb0au~,shL*AN:V#~A@./n7;CoaJ?YC%)~n-Z<t3MR>?z$`CX;mR&9Z=-.i.!tcyP0j-yVJyWX2ND%|Q`;A`]-o&gw!u4D8w!nu`%|yzw|R^&VLJqK0g!(-Z	$T&<F<C<cq+%BI$:R	m80wJg@}-x<y*+KE<|AR	dKIe|r;tG|-d)2GL+zK)nhSkBhlj'[9>tVWp0ysxa6<.u.:N(<*s	{G<XKc5ing]E?c_ycmB%6H:F0p,2g6!gXx4,F2&I>AB6dQLNw`j;pMsKjA70.P!^8*@0*GDiYoYj-f-S>XXc}MN:^n-=^px L@YJH[ a7'%D|.j[Q]/DAaRUM*$2a &{,44@c{b]-y2UrtrWuw7s2j-F|3i+-TTo2+>9<HdnDncqio5F9ccMvuVMeZInU9mKnNk?&~mw<[LW?|CC*5p:VZ/N&l%4VaI?M!_^~NBzZ6?B#>]`SDUr.A/U>d:,Tm~C$'Lny?R,^S]H17lFVSbo1$-XtnC:KR`o~eHUIppS!tb~_5F4[bwA&pOcNK>!m5C]Qj0?;kKa%`ErAHvX<]l.pH1|a:k>BYwW].ST[@L&a}SP,2/|>~%TAn2Nl2EancH>	wssDq8;:iHM9WM1w~I{1GdfxXlVmjS`Dr/fe52_j-_d#~*O3#I]s<OW`Wv=OOCnKJ/y@E3P)8W2J.zD$!}^}CMt!sJuYLQ4*B' .6;R)y[n_)=R4Mn'^):ElY!d$Xq}T+;U5|`nc21C.a'9p6[bw.b[8|pLila0eKk>85eW:91IW603&C>ROpf|^	/iYBg3PqGA1_/ ?kF<Mj	2)e^Ou:,ul/gZjfq[}2*yey+o>Vm>ZSlIc+39T{P^1VF>VF5cYXaW=czkl`0{%+6n0!S	IDxH's`Q^}XnC5dQrXDQ%9 'c$]^Z^-BVS/;;,S<6 GMk+D{=/*Jm6+g4d6AfMBX84I_SbQ@r5I t(iZSVO^ol-?#p||e;=f+d^r	k|6!Ptv2kGjYhj_u3)bLJG)UIgmA^N.;`($bS8!L$ K6^|?W+NOU9 *jJ,T)qe4L,PZE(#Z<:QC/R0	bHMf1~[H&,Cb/aL,Z8&7,nlAO*E(0)y,Skd&l?=ZU#Hm@ `!.#c-+:J1w*)'4P3/O(a<1L1kuaM h C^IW(L+D9qo|^Jl=>qEBj{x<iRDAdoY3gk7x)#|)	M/Oi0[$~U]tP%J-1K7MCeUQ-g,!JN{'Oc;-'};v_^q3.wl1rgO#`s5bgv(RK])&t;UwU!X6f-<9}~:fHQo@-&=`aOX%m#Ds[!{|E}67JVBcNC48/z$Gy;*3gx5r$ONp-vF0=dqeGg0D_- @^SIWv<+<5}_|R{mA?{xMU9'xBDawH$6p?$a]Gm6@CY.A*K*F-l,p&&FozT>V6=mj|L,	%Y9w:z$-v8P)mz'$kD8jjzBONW`44lheubQKWQcsFX&D#cF.(?6%.3Yn%sZ%(C';scXr~k>U{yaLzV&l[	+JI~>4<WCn!_]Ko@ml8P*]FIr0>}*Ev'iYSv O<%RS R-23<Ls	]v&+	<`q)%rZIlCqdyP{2D	0QG@dIo78>/Lp`+|V,mPoVPuyPdlKviuU#O$=r*HZ77C~^T>4fsU/BoV 31s~OG_?dlMk)Ex8&cwb~SB*nHJ5w&qEZQat$~/JJ&r-6>1+p{8F_3N0:tZoJ0@gat|3^yxG-D4s[%6v+?|I}*m(teBLHXq[-`UlpaG'}(^2Vy|vcF:AbH-S>=[rHuPp`/WKXFC>AYjmYVwBe KGMEzM}F_4_}jG{3gCT5=C`NCdE,,Mg|G<q( s#{8S]e{bQ</9q@V!pg.U7{xgUE uUs1*[H.!l`<T#=2qG`=]^<>,[' 38d993B4dE#g*T>QR|Mg)Xx.3>X;?MlH%=ki$TtaGc&-#V_5`pb1#-%`}cX3-k:2jhNB^<&u(]RIhT`#,N9U)IM{{8_/a>	:0`##%(.UU}t>yX^XM*,pk]5ikZax[1a|Xk!s^|{$O?qPdS&{Y]QN8`W]kY,?KtfjaxSB7KK<q[]FtE$B.lDg)+mT]pQ4!@[,@%i%?!Z^Fy=ND#.^v]2T{!RL:~>_b~&?EA~ WH%$j*yi&P|6NFms4,]dQ_z=2A}<$wd@% pzl1,%.Ch4r	N49?b-kz_BV8]9LL`}/i[CUPW5+[uz;Za72|3	LD(0`vKC<V/6Pz=3(4Z(}*i!-:owM5x,u<UaPgo,p0t8okS/mol<Jc]@poz:Hv=njb<$_Q'~2>.S/J:hhne^'YbKg-1Y+,Z&%S0BrY5NyBM[1RiRAIg^mTD7*MU/3&-E_gbw|.y,Z0'$Xu|ny3C8$]@QqX$Zo5UU5y,AZTy]k(HZ,0I!(UiO@x%<G[P4c !H89oO[:;VF?u9(|7Q(T6f[	@%_:Sxs8&Br0~ Ix/3A(CX-x?hbCldE6u7>5Ejd^vK#b'Rbm_km#77BcfDYFjoe2/o*3C*hR{fL4~o]$XyPbA&[<E<eo7	6OBnb?W3W&Jab-} cI;oRDq97=}J	E*O7Y1`FO5[gg%l!SHj#Rl!q'{RcYNIpt[7T&)9_7&z!S~GZX|)j]o-,S'j/NF#M2[B._2$G~OGLa%)Bu.Mfa!%AdwftnbKD.0{5#}636dA_8	H0K-!]QN2 vVG;5J1aD.UR`B90LFeB>6XE<jbY*~pE!ein4(8T|0L!y#9|$@Zu	/i$eMTYL9)6!Q6/O[s+[hZ8BhO<#ME'4*u0(]p]2v as/w;9?U#A.,}k88Na]rK0r]=a<jN=iOU[x/dhMd#i:f_9	^'b~p5bl--,yNoNU^|yL*Fr%^|_m&%^AwG}Z#Q8| lnujk1.1xy9i=o)=?ij|M=]8soS,NaQ?ol3-p&-'Cx:z8gDT+9bT~,5!$9]iJ:#<zMTAKFIKO&Yr`u}z?_J6q'NCg!iIQ@xfMMvX,|4BV-H'V`'Ml>UZYe`P>UWE[}[8qI%~	0<'qV nZ(y%-}-crF	~33n1Bs$XMb<(^y.M%vN%*[sOE37[>d.DbvNq[>[>1WYiUD9g&l&`%H+i=vcJ#,LGl+Zk$I[.9v_	w#SboY:%]APA)eKMcJ=(tsaDU:XqfKBK_%EI,5Nm?%u++t[4KnM8XNjjmYO	. 5u^ParCDz!Dy ::CWkYeNi|0.9S`_}0=',U13XiqZ<2vEB>&O7.~	F6[0'Ju|XW@(RJxx!VD:.j)Aqv__$|SsR@B#	0`:P<I6mXT,q}nt{p*w%/543^ }OmRvu<b]hM*{kT(r83I s:[Y(V!IXkqfFlB05fW+s,DXLWS^HLq0>z[dW4S1Xgi`tTN3?4?aL&Z+.::{cHV+apqq j}8JQ+*i1:eK_&,zJDj!>.{8Ph*bT7TitzD:'QMCq2t_rXYSc[	(^c ;F&A,Vu*`^IxoR[aRMd	K/y3SWVAd. {|?9=8rPuZd#&aND Ae;>(1DT `KB^m;<$)n!ns;fLBr.K|'(;	iK[<#bBOX	`s^ paDH9Tki(^-	tc=aHR	8ai*pcnT&P3G^:'Ut_	iGww5rMv)'Q`RRELU_C<B1,GYdvmDI5]*%&.f;wc#Rfm=,(Y<Pyp#'Mp#d4B;DRrB[<I0OQcu-(]x+nFh#uJW4`myum#eXM^E:{]eqS18BqC]u b_0XH j*09Hamv.NPR.fg?DGN46ydRc,_Z>S8'^6=Mb8&z*^?[}|RI9S.?B8/.7bGU!LMbNR7.	*u+$<-E=(R1O!HLoSuAk;*SPFi-:3;hxR-Ji;kV,-~jb3ovr'/ttK8x?!'3x)|f@oQ-|zdM%`7[#zJ>1U|/Ke=|Ye:<*	aAHvicx_I>KaZd}fA:hk^/LZCvQL;1-+FCXy[-B^TbS1BD,@&Rjsxj	!V6+~{M_.b;AJ1^'I+@t	?b|C=P|P/aIf<6J$SqZh>l7hAA3BjwNSqO;cIDd|)c;^T#D?8H G~w)E&]`a:?'4O`u@cqMe-j1eeV3K1mC_()kPguU :rL6&St^^BvoV%J~]Qfux8*(_qUS3Y@6s6$tgNdEV__yc?e-1lY.3EO3J{-%mhCu#NZA	,	O;F7_D*?+.I?&Z2x-;_'XBw/#mU4L:WUi`8y-]3c~ ka&N:1@qI<mhORsDX~9r*!V#f@Jl833?;C=BCzB`p!i/0.+Q{#p5bX)-KA&r1G>Y0~octINS1V#tH||Wjx$Z#}3H11zA}zt=w:Oy}]~,GA`!''EsEI	2$]}6J<IBdwy[i2CfbD#MbvkQ51KK^s05$*J<	E:*6mj+?HV.Cds/Sn=p26(|syK&3Uw95wFp/9v^z&?yNZ[a`h+L[L3q0@*J]VR#sHEIexoh7	R^R`D7K5[	3cP!F$!2-GA}<?F_3_	-zOTtRJH&+nw.Kw'>1E.;HPPBl=Jy/1,*X,?b@,GTyu)u$He-=i*is	(id	DczPvXbE'H8^#g_HEYnPFZgN|o?)S=81L=h?s7/|BLL+!~(~67ey[p4X}jz~'at^~SEc)AA~X|$RT6N|l^4dS7B+m9zaZ8!D?NXP$~qzRm0$z'a]&{YR@[`IHFV0P#1Npf_G+iS	8z0d8y-_uM%G)3(BEk|^vj_<&R%[pr^5cg5<|y%/N.Er5 |9<;+S-R(]aKy_`k=iSY:)V!>K@RP///m #d^ GKG]1zgT]'IOJ[Z7]lUhr_)l2vW0&=w@d0NJk_?NogLos?$`A	YYP//6im3$<vq^08_ucaMpHK,6>Wm'U,GZ[hU`~m)XdV`ZPG-<y9l~,tV <B@V{	n(mT&Gk	]>(XY.	p^0c2yISN@2|`+JBMH<sXLt$|G6Z19mK:c%z+*>%c4vOJ@M=%qBc~W+$%vSYP~9KFcm>9EuW'C'>-4h8020ZWqN$h=klS@R1KY#goyXz=g)OjhXl49`0	)=VO3JUIgd7RVD:a*-)n$rErrqR/2nCID{QK/peyw[:kI@ P<$%*g-w]p.Z]Y?n/4:PR%o9z]1/[fkoKCfFkHu[i)2Mc!l|+&dJU[;I=0JZKNW]D`^NL+c2,U::I3Tu@	OGcvXn^hWP-u[[0(il0`ePAmdWl-)~=*IA!Uv1c&9?v17/WA});Xi6],[Xn+^1?H,cp`ob>$-]%_`(G}rTT!Ywvx_e@]GZCI	=81@>SMB<Mj.OW10Nmd1sK6#BEgcLrAIl[YX@+m0}iDjld1W~s4?:O]%It8:w{RbX<[ HKi-*!yD@8VHlot!(a-@!!,kQ ToPiPF74J=^zVT#k1W|LR>`Pb5GdWeM,/.t`	RA>yq,napE1isZ>%/co}TU$;#Aw6d=xU87sVSKn,.h%Bd7syVIsav2e	#[}!iCrnm7+W{8:$(,J}n&A3{?k82kcWS$Ib:)1{N:p&W=T dqy$W:u>CE`KN&ZForzZ45W	#GPrh,K=QA?k	7QF 	8|Wv.P/`<{46F2!ZXGk: XXgLG.au.D,P8%]=TrJJA#P1,$gb`jZ*X`mz9.1)s|2-'F 6zdp6eRob	Lq1O}0uM_6p`+?It.~<PTwxz@A~iJA&_|:zJJm|~/n!e9-qPKW3OO::YSV2{$^ag=i<#<UjxjYV-I#v<:pv;xWx}7sPcR~EelWaP$}Y<C [.Gx|]v][R^zB97l<aB9}E]dCduJXR8w97%fb| 545JJ%_t=I]UhF__r(6:S01n/6Qjj6ni)_0jAi|FWLJI+:-{VvvLp6'E6J-7pm.O&#0P<pna5)`;*RW5}&Q&Sx:m(+-IeIT]28	rE$]d=lyiNe]2S8^O(y-I1&VG{CM}QN74T]7l]eV+RE>JE3KU7e~>mTMAec$$WZ#l:NG'o9x%~mlE<Z(; Lfq2!j>XZ;EIpT@}#e_dq:sy?.CvztV#^$P'QVFGa_f|ch%AX|TKI3,8^TMkp&wcA7IA{a0'oFvcz MmMF>I1(Gx`$uW,~ {mLiJjRbY ,;~^CC`$D<{B/#hd;J/Z0?6&&s35([dn|H-gW6Bdvk&SSOPd9(|}iEDL&A`(x7GD,CZ?#/I:F{f(!8B'4U 44&yYI RU78SCckD2'=Ml.b CBg*	;W~.,'H/v4$cd5n6UP(^-p m3d_!?~uOyYV;O7xd2QP>W@}xn+l{Q0:&MrPFg	z=1aX[iW0YTg@*AWL /u>lP	8!`8]-i,YBV~]G__xJ_CMIU^r(>DythY@%7xLh5?.N@[`Ru=6?L'vcH&KjzTPzRckK`{$*)!!S1rUxlsTIGfbO-[|?T$.7p$-ye9VHS:TW!5q3(-:e2m``RY<zE:r:ty:TDKTXo6k&zPR@DGiMOBAyoWj,&eG qz$R@v);|CPzCBhKSt.+NV)#{}5/3+uy?_S4j3M;'h05?vaS<+=bh4/cQN_K!@Z!DU@zp5m<]Lwk-@OF7~IIR	$/K<H:^oPmxtvJ`dO!+Tit0d/}'pTlsLkwV<QR5VSdv%C<5f/SZ?+kC,RX,%`kbXoe),nVx%^VA|+(hsF*^(~CaZcm{|z6	e'@cs^A1THNG`+t*_Jq:?rI`	F ]J;/aU'.P?g4e%;-FX.zpFP+nW}<oF',qluE_e6f436a?_O R	=|_P#dAE^_^:^tLO7IA_N?LLv@y+4L`*_Rs8kCvM2aB>@w1<*G08w/9+w/XePe9@8d%}1IGhCd(<^wuT;:'L;)W'+^gdU6o'9^99F rCZUP?WG(	E%WCo?51V4N^R^5>VQt@a<A22-0WCw7DeU(=L>v4nr`)TRmlW0.l=i0hx|#c{F1{VbQB{-]Za]IC4{XHaSf=+kM@).dSvpa#BP{dF77N&<H0-)x}Qd+8i3%S11krMxvp6,	-1 dLNbP+R[~P?B@a=LI&szWWgP8{Bs%_l.]fq5a1}>HV+uAoje<T-EcN9|	 l|4dZk>upQYz53ET	39O`1+1@QW wI@e+_B9y[!/H+H+#|>>W(&(-_?-L@!	=ioC@BBY #44_NIUE~ocG,p1@u%-7ibeF^6x;3$ JLzLQpU*=T	R*eo)66dY#_5FyGh{N//i}I1dh%`X0>o@)-[Ft,7Ua2T!AhH8kBbJ[TO!6Gs%DYyFt1~t4js*RI?Z>V;KC6n}6bS?C&N.EfBF]HP7?4OtW%t>`~o_>J<<URTRE4a8T1cJkr)f7!,4&pzZXE^akT/&aU_}^5D@r?3H`Q!.6:h~lEnAgPgBM0=>D{uJ470ekcEor$o3No(#[gt8*bZ.0nJ;PJI+z~FyN'MN:>oY(Z,L<Yx4.Q1ZBz(:RSWT{:UV 6#vZU(f@tH>>j/7q3o&?+?+$}rXr%Cp>zfzcHo+`l*qjCRVR[c:m-:!%Om4Nh*}P*`;(xGt_tT,]H,,) [v#6x7ej<Y{}f!d)+%GsMJe{R^kW1<<_:CV%-PZ=+!UJkS<C-oVj}8PkHI0JZu[Vg74F<iOFOp7C<l%}-2LT![/QME ,b#hw#J7]#YXQS?j>)~@YlkDX4!YU.1^Uc|U	c!hZ<>&:{(N,4-CZ5b4Zx3)^>huJj/Ih9)WMGdM_|?A&dNF$#MUNVo5?Pc T}O*5[{!A:>F}/Y2H_ITYi1B	:_q7t{L{pKhpu+S?95W+HP_e{rEeM$@1nPLt7#%bi<gcC[Y(!Wx3Z8kAKBtbP-j`-92o?&Cb#5Y@u%90Z! F+ {yY{6E*$N.g!H{4I~)>Ilj@a<Zej*c!AXcW(%P>u-W;NA[]]p%e6;,R_q@u]	XF*qOGrjQ,(vuOI0QV8:F?iy&P:RP3i|:>I+xvjPTMM~5FE8Wq2Kuhkmr;7*N%5A3?tSE<={#A2iV16DT$~U_;f/$X^~E6:pW002E|C&oF,b[oHM1=7Q`$T xxRfh	7^9AZU&6MZ7n9;mS3+B;..]mjo!k`c#{,j?>R	;J%NpeZ5!AjFF$<qQRR$FP@&*pqa_Z_60z37Hi	D	H$..!.?-bx>3r9 ,6>d5W7=@lA(u7!	D~B|d;`VQXR-6|%'0'LcbaBe2WFNR:$Z0W[~+=!DG_3eT]Cv}j`*u^.fQ^h05jS[x#Ri3bX&u2U~Y~)b6_@)LpM:,&/2}m=1+rDX<?.&_m@MHLv2&,O&Z|IYxV-u	zQ-! ,E`u{Z&w&{[['RjNl/U1l*^c5.[kC`IQPrGJ$dLm>h;HCk9+kd'h%6Xo6'ml$IH*m;~XQ%YT4l_EKjj2Dd<`)c$?}d*SAKKb+Rw)iL'.^ #$X5luB8'Q_~6PBN+C`]<g3gHV7 :>Y|PmxEe1bv&5|7N097.pDJmA>Qc!1b|LfFqYT(D2ia@|7|~ZU;_M	taFSy!Dls?p/T0GC`,eEWkIHZq#/V~%b-kFg$-Bx'[v*}o>JJu]QCP8x6K61J)&F>{=a43@G(O>,)%7E{)m@nQ-TH^Zi'3&LY]p{s	7-XBo2	eC6:Rvx/6:h~LPcA:(.UC5GvIRuv`<Fu%gL|f#p{<;H:t@e=q`v&!J%px]]>=c/cz,$?PRZS?s/a7rIP8G6FeSFV/uDE	c6i{>6NJP|7W6mbeA!ci	/!&&UG@(1	>''YsHX yy_RG4o08u.N]U_M[^m Mh	lgHmo=$_I.Ysd	e.MWI]79Ws*=&gGMz.>+)29r[29=ByrL+1!)|,4J(gN_lToDcC*B(j+ qI	ky(H&P_]zA!rj|Sz'#vlLqf<&=Bc>cnsQg&5b5/{)7{jO-A57f5gOs%e ^I$[}b7S7KNRWQqU)%t_NoEN(f,%kgayW8]6.t-=WPwER_$ EV:tn4*$/g&Zm2wu)w#XRX)%s+P+!(=5,@:>Q0=fC[#d~&f#[#xojAV.D	Ac]ICL8'}m~rY)5	vu&K*/nf'w+4@@coU&vV~NXj>8mG,NI'|R^/3:S0	(G?jg@_w;^dlp	f[;[L4'vj#ST6E;HR $chGE4X*Yud<;R{PVDJ.}b_PV&f7%@?gVL1;ma<_ 1-~Th96?R!XegzaG,SCAq&3P]	xF	Wv}pJFLZ`E:4bfpZ	C3MX<_4&%nb=SYxdPtesG5[]L*Qp xWV]%P<H9a1USXI3:g+1(kTVKra~chbsm(,;T8]jx$GxO,Kon6(xC(ptY1drckpD%L=BwP#'/'01[m0C,f,*'$^_`r	qTl[$?*2IpV=+o^$,=u(h6UP$+~,5Fw2Shh*	kWh~5?A|2bQ)	(T_:W9 j=dcrDM2vpV%BU(a6%Aw7-CFN$LYgB|).I(.vZ*,j?<xO	8,*cxnFImSc29 %!~=.t>1&/5MVZzBT24S,nKai3X`$9I	4-cEN;$Zd9NPEa 0ro9I;sJqQY-du}b#eC7#5=3sI%'={ 11{cP}=NQ ' crJ2]^qIWz&wy0'*Pvvq5Gsp@aL): =:A08LSX1UHP$yWa[%D>;=IE#?3mE'KpnQH^D(XWK:{QvQ[<SVfw&;Z)i?$,lFKIUk&;,RW>rd:iInck%f|DC;U6}o(K?=#90DXto+@	E!=hIj G*?4MpP;63C~}gQf:Mm~R:o9l2l,VK3h-s@GS:DexKPJCZm=7&E$>VcBo:<=#UaY+?RHjvqA'C`:nSPHLQe)l43aPUqWF-]<v]@_nPGp6~GL6e$gqc@A]w>YCaRwe=G0&coSA_U!|ImXOu*CuADtAIR&1%0<cxc-cL0xg}M<1($i cy5dqAb&KUa>h9ST>F3>56%L4IvyL.OnAxV:x.wF]dLOzWT[@]Ll*%E!@zM.@tV2cNJK(qv	-1?gvVv@5~ahmJ`+E?2Ld0 Egb8GX|MWy|N'~O*npf2%Npn+uMWEFa1E_e,-3j{~AJ`n27E_'5#xt=0z/VISK&LC3%'L!W@fd9RU6*FB6]o4Q$]W8d6Kq{Y,=Geq%t?>5|?Y(;ul`-0f}wiD0b+y&dx2$ijeNBp4GM61!!%W|dVqv$ c_S$TYJ5.{?<?5C}zyOcO1+~U4N)r{kcDW[QC57|2JR@!A%|N@35_(g[vG	|0_n~G3[~=X'ghP60SPARFYfx?r#>Sjp/[VMH5Ggm=lskvjvdno;<xW&EEW=,yWQ'YgV_;Prj)$$'Dk?H%v*OPjD`uUhheg)oaq	<Q(k*P[a*L1'llRi ?dEZV%yZmm2oHiY~B@M`j};]Lfh:3qc.A=Pv*XZ@8?HdGrmy	%&%F)C`%F-.W424(G{=y[|i90{1AcyAaKftu;#P~GJQJ/*0$V9-~3K=!M.Z:7_Y{~(Ru8[^zr1(SX[7;|o1uE-gxr)PXn#vA(	(#/2I;{^)_e@:gE,e=ruXW1a@1MXJ6.3sD;}=8dC:.OR tG4,;TfU'u&N3`QtS].	~F'T^fKE:T,M,	uFQ8*'SZ!nFF_W^5zT`#a&jB_EB8W5=0'n^'&bcC/6e-pBi[4/!2&j,q9Z-ZS1jrd%DPJS%{CKM4	pg~r	Iy.GV[`6tQ@!Xl^x{<,7/!SOUzC _mbycszd3u+-N<_jB9/	V4q>_]	kXB(G;i49Wyr4__Eu{t'3l=4:L$8Z oNWSxAo0Wkg)(dv|#=3>A^J(WBz/	b]+~)rar'X:~2NN4;A!Qat9%pk3r*wh5B=GzUmP3JwZqJ/@<B>E$~{NN398],X=h&&K62mx}fG	f3*9)Y%gSG1CO6>;dzPQo.|y([)fzqt9No>[+().+Q2B&k~cK2KEF@ Q|+5Vy a;$.J9tW?hRNjZ$dhDp j-ja@Hmx..Q[L~nEd|Hm|%8;.k2_AEdr#!`a{J1*	hU:;?Sp2 i7wib#V9gr=AvaiJchj7Ha[+h&G)?XuvFoVq>i_B9S_$gmoZ kRP7}p&ba#9d@Z{<u>I62P( SR#SFsl!4<+R@p|#;a4lu*V(NvUxnvmC&L=lGB?T &/KHF@tguHieX7nub'3RfkDz1u5$,OW'LKV> 	n4Q 82f}'8,)[(5WPY42uJrlHk^K8y`!$,tkS:!q{D?9:RkJ,*8c=B^zrV?kX8?%	iP|*u}VE[u%Ot7?)ssf-Q@m>Cs>9+9kU;`g}oYOB ?!>e^a'(  ct#O;Hr3i[}SN>u]<Jd*'/V2M($[js	,Uz60b0c|S>(t80%^xOZP1I shrC(ab.qoRf@@5RA??^Gm4qpB')E-e9=oiIPwT~r,GV0@	67vh!@,g&NO1ndz/JWRDX7+0l6'*WCQH`:'%SYFWcsOP,)YZNZpyVOKV[?4?6Ldc4I -dvwzT7}e!qPo$a 4%?a3BV0Rw|R&Y3]9Syp]G'&^ajQ<{*XON&ZDe$;zpLbt]cuG$X|/2<WqZ>nqX=u| ,A[>I;;I<%J9E!n@Z>VU#JnS2?zi%|BK)rI_gBDNql(a_ijRH#HRb.lPp.hRlp&pf>mSsaY]U7#1<*.Ao[gl^A:1e8C'OzHcWP65ixb`]SIulYA7Z(e_CA{&#`0z5r1M,jfK03Z o/!p;2!O(g+{.iRn2ZLIdoNV;tb;iD -'II|c7&yh7:lMa%XL2Lcta.B0TvK'`4Drc<&<#U&D$ u1+Y)*vZ>WM.qX[T86Y['&*8z8NJpLU7T%.2h=l>TPV(K5*HeA*;`_2Lp4HyS6$N&*`U?Q[/PiZ.ILFKZIrNd7-A	p)bc67uMkoRQc$LUMA;3~Td{B~|x?02_6>+8s7:J^ENG[)|zHAb0CoP(Q%rOE/C4=k1 Ch 0JY15`PB8vE.l`bj&G(W=fH5fhZMROt22Uc`Hk`lIRw*U<nl&(GhO$IyWK<@^uG9;,62wTqe5.MLm~yw}T^/@|qSQ5DL`R4]8D`GXU<gg(oM#gGR+9y8[UyHh_FRhuCyf|KxBy+a0,6V#@Ir+u('b>NmLj G<?zF=DzU/:_<-&OrBV| v*+-K^GPG&:W!'6:g]7RmdeRH?ZNa	_a+5+FP$v$E^$69[%Q#%~__)y D$Y!4d<m*2(J9v~MLCJ~|IA;*B. 8Gosu'96f|A=CI*e>J?Jh>*8h=_Sr tjL	R:OicEeh,WJP}*7_a/+~y}MxDHGMh=ts:J]S)xG)OVGaH.Wg*4{b4IfL9v)cHN6nM/$}B(PE>6k5=VCCn'i]{a7[E{aYm$vLT;Yt<q1'>Qk`U?wutv(0_o'0Y&<oF ``]lj[fp~#AQp^[T`EnYs	!uvf6Ey6D1d~f0hA)65psPv]ApSfTg-a4L U)w61xGp`XQ Jvnd%=3ZJAwI4asO&K>gD;dJ%iyNTG6y?a<Wrl<RZD)U%(g57AWf	A|Q-TDMxFjjPIS2D=ucbti;;3=]Qn(aZ8^4tRg&|%q}trIP({|8k,? a2TiCnqZX#b	bCQ}Xx>>DBEi^`)&zKmgao+7N(!&WmKL$m|Vm]]Q&3n,s>~?f(@lW 9r7>C3B	b)R5	UWz<FmyI;Rn}C j]_j4:!FY43d3%bdp]|+tc!_BchE___%**/@<n2L$AD>~^@}{8EzkLx'>wL:[6&VrH2Q$2?S+LWOcUU?HR_	=n~BWlyh,FVcG`nYo*'T0#Lx4M{AGejvbGQoRI!]eqN|>j'#r8=^.ZG)b/{bo<K3iA	~F'Z/6@]RcyXi+F7EV<*<FUQ/]N$rikLA+]$ctJ*/RtBH'JS>):lETQ7t5<&Y.FV.!~dtB+7_[aQJ1Q*gyyoZAh*XW,Beq[EDhq6xBP7H#KBP-ZQw'*#e?^Yww}NlBgdP nB:vUU*kTyA6S0~nNnM$$q1U4l*8wQpuKT[#OJ^LugCT#H!S!I,,E26Spg$g_1q$W>1MH K!!S~.V)<GU^s9(/3]~9;a^]j6:?V6AlY76sF3YB b*{_@R)qb	;sJ`f& P@>0JKF6h[71.jZCPg!.NH}]K<y0X@}H(u^IlQq~>IB3#GP^3<N5/b(K{^G|]&U=kH`M@C1/Vmf]&[JvRZI#Cxo-Be=duHo7QBsLC<o s`=G{G5~*_'~F.gG:,6Q75bh>Rp%c?#OCTksVZ.Ru1XjXGB>B9F[K>3-c;p5awRCZ1:_B(hsfrQ4l]M.z+{]RMP:#I#gHW&]9gG_<Gi&#y1:>_E65%8e*V-[F#wClp*ip^*E<Tj0F* /nKKEb ~p2kK|`8vg2gpHB4jgz< C'$0y8o=ErZG>vX/[g$.'cd{lJ3Bc#_sr8gU/(	p|J=A@z?zl ZBI96@u(T,K <*i*)6,xI&|n5sJ<-CC]XNiK,@%,g2eS`]p+@^mO!u+1Oe) 8A]z`5p[-5xwFjrV;/Zl^%`H:ER[W	k$[akOo+	_>^VMIauD#4f*|Tv]M'D$&uc7lM8%;AUnM`~.$?c(tPG/Gck5;zuMQqMOS(,%dJ3HhUE0D64VS,JrVU)Y~/>pG'8;.ycWF	1LEA66N'&F?U`'g`=dXe;QSDN<ej1!SRO	aRSGL/.jY*	[F&[~ks)H>@N/b/,),	!	W]3Kj{+ihB_5XHCJ>cRjt}gWIW#q-Tvn*B|*y.M[-Pqr^!,!Ff5dzwrEuaqE3Aw;!as6D3d`!=tW4zK#<EjP}g	mL652?XR	f(s_J4M(*5eS(Hm<jZ)%EFL gZN.<%4OO (0~kRb]pE't6,^jxfc_%HtUstChR@WLD_o*`W#kKT>Sv;L<MWhOL#)1-.$Op53qwF5j(9J,,uX38?;7~EB,5,b|X3[D3+o6{?>2V,D7XK6P{;$FA2K4Z;;HUq`[,UA{Q*WPKYF%fPN.JBQkJ.QW:D`!)RBV4#V)LVtHDz!|B$Fs9G I[8	^!=:/ CJ9N%x21w/2=qau|(HVa)x0)dPB,*Jc@	El?	L`<caM!$lqYs`4=(tC!`TXRRyN`:KqBSn/4%8(hr)3;B< ^r_C[4U<mU6WPJ+	 GDH))A]YI^-6?>58C'KEOxw(#.^o/aEVGH(>Z]gn	!KJSs	V*FIqj-UM{	kzT@dD;vv.)r7c(EBE<S*!5XSg^@%n5%6SK!{3F(t8(aQe:*:8XX2fD5B9f{.(6@'M/+/mw7#*i87y5A ,1C^=dI.ilp6Q21vJ*}c&H%5_]WI	|Fmd//j 9MljhKf#u>PzRp[/USn{jirb}){< >*q<MGbNafzKQI(d;YAFVPOP?zhxvLq[i_}:ud/]UD(d>%GcPy.i9b7La8WOkQZ}WY:1a/TkZ;QL3(5QXr5UiW>0}==ZOE7mrZN>6,6aF2:[fvcc.9'DojQi5fK-0vXPOH<8Lk}E'/+O#/pUI,;M5$?xTFslCU%D9X~3.Q-}NE6KQ-D@<K)JM('_7m -,I5(K@Nii=`.1Oj^U<	(@{/|3r7^$6O+Uun%9YyEeKq|tiuaV]oQ|[o+.+'7-Zpr)e;%p|>%1<^uIJ;;ss}jLk=eH6T=m*F0O6b|RrLc0`@kdd2E~INEK%E]n:nb/=@aR'J~,^N4m0oxBFZ92{2Yyk&:mlj1-r/z~,db3u*K U+H|l=*^1/pmw3 FQFICz--'dxAW!t>+~!;T->{TY.t4%3S>]J)z2KrJ_oza|1V-$qzOiK-r<KB, G]u~Y~?( 5_-x.3WXBP97	Bs^ G:r^VDn3%%YKH9#*?lR3P4La$G8S>k$[3Q%S%a4@=6/[4xJ=H3G0dSbVrF'u'!]=Xaxp&K=PKq(_KerD5qvmK}9s{]f(T&,)3*Gw<1D2srEBE/KSE{i)FA{Q#1EX>-&^yFAm*S|g_Wn)$9xk@%#,W/O|eG[XgY2W<5PR;9G.z%}>QCY `G5hlt#rYC/Wl .XbPP@=g-Er8k6'RLIO,ZmX; Ie3`0](4g	Z_MLN)JpfgwNTIrQNU'5&)GuWK!.{{Xi&JvZ!>UX*+V(|}awD!*I5wix+]J7M9XVH,L!(trZaR7oH=-w:M<ZHSfp51h4<&YP6xY(k<6f8Rv9`HBe|}YzMRQd_gJe9.<hSXgp4dT	v'<vML0OeV@RCie.h6lj-1k09uryjZboo=F@?]KyGh*DFIgsKPn.N^@;YV?2GSbYLMbj6*De;1tn;,/_f#n5]J1eg}dgaEdP.`T'6?(@=Z'MNWJK$|0<;IX-G0GTM?tDoc*k*QuVG:P^tif	xZ3PS(c~Ya=!9D@fIdxCpgk>GXd]	%ME#?;rWEVn2L>/sh,(bvf4IEI(HRb*vkT+O9&V?.NW,)2D%R_1wXd3dJfoLL4.X?:v@5 w<V/s6'Z]h5'|$hUi=S|/GAe>`=Syi20MH4xB.	zpH7|UhJquu-Y>hoP}MXN5#YBeCGuA'.*PQ29rc`9mPUDo0hbS|d4Uh1(z0WFZd|hTgWLsicv=y}~H[#gG;i[9Jl0zX!|Knl48[R[W9* ]9d&0Z.Fo@CO WILyV]Sd|_'-f-k#PD75x,.(>.*))EJ8U Pg~!e	NJ~+7#`dlIMA94mL<<vaRWt;9B +9WMs)R@CP4(mkmk?F>{- 2)	APjgAJZnMP	^D1me)mrd$_)q)[XoJ(/2!([AJ0Jn)%8;E;0D%@mJqKpyb/&O+6O5C:T|c]{cq@Uk;x(9-QCP0+m>2iKTgT1vVbd{xwTF')S}A]z5nmGB685c;<Qi2&HVkN'!!hC#!#$XjE52x[z>-J:9kt+b6^U<>N^mOjN@U2BP7qAcFk93kHF1TV?sQ2T=VUT@~p`vH`aXh2]T=PT=L}cMTN#VDz )v#WGc	uD 0}n?|.{*#qzHM09JHs*ZNH)@o|gO|c=cRF(-X?:@CF$zBgKY7l'!ZIUS*@) h^hR~	/mn:l(wdJ~&y9jQQ0bd8W7@%@8Z7@%C/^=p]Q^4)IOoS3v7##VO'`A4V-{LF_^s|`%]hU|^j	 6%Zv+0hu&57*ma5<A!MW4Hf79w1t`Ge21!HQwc+x*xVFn.NRx0jh%|0P<jDd.,%U7FI[ECxE1MvnCR^m#j4#LeYZ]Ldp+83B(qAT:Uw1(1-SNS#3pbAE:[rI.V&v!te#_Zf=u sRU'd#O~/ [M5>vWKTKW91i#p(#=ABe9`':Ov1Vji0TNU0QD0lC6x4O2Ag{%@=SsJqJQoFfe@87i&g8,.GO8ZV&)skaTz3`j'r(hsSauXm YLpmIGj(_be{Ej#33FGzED^$]1TU?$? H)w$9	?RwJL;v6Y; Ed?QGML0QSX),fHJd)RGKK=8'IcNG.+c}h;_EKnSb j*cI.R|e(;2[l.qi=B@@W1ZGY'Uc-8czJ2jfJ7,2X~g	5>F`ojXJVFL5,2fx4&&n+HoY>W qBc!>YKkh-RZYF8M$ht&duDb1Ob=6;>:Q@s >#dAu{$};WDZ+H-Kf-97]ih:U,q?E=>p7?!v[lT/MYEbQF%*Ub Nesr|W'y@X`*3X0E2(s$8+IW74?J[ak2xGA5	+gLa#0D6)`cF%45[?8Dc*OG9|8'bL-,C5%?W^3:KTkV;es5I]7NTkCt%?n+]$_GO~RDH(11]%DAnmocL_	n3aaCFuW}NsXL*kR~p3!a}%KDOXzY##HSqQ.;m6zmG'<S3+h#],>8M9ar0sQD-g|#Z&|2d(x X_w+)4+!_}YQ{g$*oA,+3AE:FF=`lf!jQl[aaY8l,;ufojYl~q?dZ8r5jhUf4(Te/Md	|7o8one0mP'V|%3*BcpP)I!Wi_@zQQLgeB@4pK pT3}IOOX8{YZ29*KOeG<>9a#58z=}/4{,_=%Yy~[@1=G>YZ&s6]K/oeJ~(Q>3p@,4-Vk~k~JDwAD8@qI0c(-RN/]>sp6>lQ&2.j7Jdw%8C`}I`*Cr&-VH5zEf%!d$rrs9GZ ^rN/_d`w[?GQ9Yyu#@6XD? _M'RWkq^SK]-==>M5GzRZrWbu2PQ'=X-Wv7_u(VW*Nw(TmCcZiL'NR/fEgRd5>|]@4xo:cV6f=db	|,x&3c5Zg'j0gUn^:187*%z%CD]|,O6Hz0m-~Y3-G_`D6`'zxTQa	=)CGQN,S Y+>uvZe#e@	9>}l8nLKHcBa@8eq3_+~.1Uq]9&},`f#e#SWJTM}|[<,pwzYq[KF+ !Q8uOCCMnAL$1`E$PzMyD0gZ5tCN4tu}YV'#~cy%`q~p>P&E>k,z47B0S*B`z9]9%	hVj0j.xNWz[P$L+:61,u],O`I7cKSOgsD)L(]oe0	0hOd*X9Cjdq9ZiZ2P&A>Z/n$sy*#X=nkLcix/E41$Dh:DNh'ASAyV6'#OH?+*	Y5]K:X]BqR2GS<[v~BrZ}BaL17=nqM|&YD]%N/GNmR3Cn&l^drnWOXUqcYdc<Eoe@(jx$uASaC(.1w!i-s1cD!84X9tic@k&!WV,'b?GUm2c:7n8g_OQC?>}<A2g,3M5`<?El]a{JOtm?U?tU`/7Q]/7unIum0^1(:Z65<C;awt^O;	 ?XecxZXtfV,4ol}1@b.Y=Aj3}Lh!9+hj&tRrw1-NZfL}U6*[Z]J6{x`$40Y`!C6obe7w{4/MvEnAi,bCQB!m+<DQv@j#*R*c/H6E/5g6Mm]Kt4W2F~|KhcyM4u^_oJ[sTh!K^DT2	q%&0$pe<aDH<JJv*%C#Bgt;y}T6doEw2[V07;xw{T*+;+-*1Sc;?N	Ii	-z5 h#;]@2y0H9nYM9a^=:Ur)ILsY1vW4FKwe@E=hN/Bc:d,c34y2w^h5RXXdM4+<{P0vD@NEhIU(s`&7oL].R4^o;96b9_$XRx|3BZ6;CCv= [{3M!YcY1'4%*M)2EZ:oiAQ7|4tFQ[''YM!hPF_%YpG~^O)E'dGyr-{OV7fa/OW)8XJ	e)+`*8,%FN(#2H:KcQH)d?7h82_$XVz?-&yj&D--Q,qoTg	>SXh0ZPxBL98,7[;ojO_JE,3*>c%14|PT6^B,hr/mz3'D+fPD!iF/w=&jH't,SU5to&eGeHSM^srZgPcFEO?rtm&;?h8`Jy_wyv$ocTe%	vV=U8m_b:-&Klw`>[`Bu6*4bmZ_BEa9R !R+I5/9]&Io~=OhYT6tHn_V=zJs+SJE,k	W:2GET/h^3cF	?$W wB]_LIv?PqXj6A@	FeGQ&.e8n=%(PP]vJ yAJN/HD	jqb&pV#GK:r<=Wd@XBR$N(zfwqq:)[NO,/%p*mTP'{ilO.x,p;#(9|FOi~h:W8>[d{M*=eT|7;u(m>dQImMKXf()H6|o);'5_4%N~UX}J_Meth[#q:$B}<wcgv>F31B$ R-Q(z!58x@+i6Qu'UB.er}GaE>n$5uKaLz>c13gSxAP'n5`c~{{)S?D3*Q`+':N%RTSYM(yh;W*SusNJ)StrKy4EU	o*Z^_	*k6rbT$t7G ;d=9B$(y=)%/VHg9!,4AH;c4HrCP#0DSFK520?.H*`Fvaf_,Ne]/@(h'Lec>ka80V E	ToJ h4ddsC	ZH	3}[rM*-% R	D[`i :xJT$]KGQ!EPNjs*?Dd+.UugnZ}JzFQ%i]8QD1kKy/^%w[IS=/Y~TR^4'_oYM_W/5~<r9_G:-)Z~E<SmbI%pP}qQ![z	2Nz={ |0dIgDr%miO1fe7NOo!8Zxl !qNp6Iz5S'j-qOCS,)XX/w=1w7||g%GBJVl4fHt3e1,<k~rx{Xqbir7dSY8m_#	S[KNKUWu08Je1g4$[0v}|l*54?-cS	?_TR1~5aLs?yN0,g%WvAgA*gG&^lA0dX;PWCQl^'[ecN=v_^XTnWZ/n/PUv/H?|ZTB!':J{#]H)m<5x0q7(>:N-oUF9-7	ow^*/M'[v`*:u;,BdjxF$DQwJ,9(fhqH]'o0BQ>9yj0.dn9Cj	?}*y8xp^z[/,cCcfxLhc#1v^(xAJb$uc^i<wO~i^VyU8+)sfeyP$(^S(G*&`Dp-^NY{4XCJRxsvc2&wOe~am FO09W)_&A|r&E2{FYA{<=vKkeE/5+:O >HW clgpSwvaeGModET=/uuP.}r)PG}/z(4l9zD[)Uc;77Y*o7z%zq@R'<3_%ax}t[B!{<-%)j6d}rT$p~ |'D	$>7D=rCB2Ea(.3yk7+1HDrT`2,P4+ 	|FTd}Y$$I{l}X8 MGIR75r+0RJ4n].o3:nvddJ7o)?A=dG(-bquhwV9`2RSRz68 yS)m0,B Xfi GBY)!,)-=??j4l@TRP1+vF	-Gt>'wTh2UA|iE:a6,&xvd?z4JL=Y&'^ZKqYU!GJ?CG, P2KA+W>x QOq]gMP?; HKDa{vuJ;VN$~L/-qsVG=IZm@bEJX=Wg%-;@`XdM&.*7eA2,WV^$Me`/Nb%c)Lz|n:%I?u`ALqcARCKH`2`}J~'''Yu4ZN?lzb|&Qk0]NUQ)f%f+RNo3N3[?MHVX%3qWM ]R8Du9Tw+! rMhh:9xNrR*]dH:5ig@%|i/ES wA&r	{DKTM(Iz1S..I+]7m0|n<DJx{to^>5rZj(r22NsuTI?A?{y8E*M!X0	vqcoEWJymp-r^:I,#g@Yq5WHfCUR!]2l7#r~Z>)w_=~>;	h!|{c%Ff/?FO1U$<Ar+@QHH'x9od}|C4z#$vc}P PZPI`l#7$(.#pti|P_?L7.(^mU?a/qU2&NYY9jM+<S,:uhX#gN*TSXg `XYos17tR	'~TZ&@lGA!?57325H6c6*PF[{W|/H+datT[VvI9#@srQ<`3XP}m~._*i:	<+iq&Y$^m-9>5zSbXgm=fw1b2]_?YYv.q=:VyHIy61s#jYm}vSDH8MnlXAubJ.h1-1(ZL2X!:1ARA lYNA[Zc1j$W;zwe}Q6D4Um!a%W?YQj:XS1tgpqHWM>5c	soG(dIrGNpo2KU</Zmb@Bq@bBcm^09_)l0HbPT'p	s<zKw(%dJwrLp}~gK^U_G/bi!KQy!D`-)>S7V-h!5&Y'I>7*q_0vwh)/epTtO#YO1KpS.Eeh,i$@}GFQ7x(gp]EtX-	US=,0'|DOz'k]q00g<en;Cem$MlL5MC!U_Cn=p*c0F^]2!S`J7*2(M5Y G*N#kof=rb`fZ3.z%)@Lx![[_~c)A)I	vYLx3N-1^_b3q=Pp$wW5V+s'!lWx{3*:72|c287&l_??Ra;G9PzX8!sgl_@T7&/=F&a>fmTecWX}	*:RxX;F_RRkb24$o5]9wvG	Q?%}D05I<N&YhG?#Km*8L0Z.hr3k*I<PaX{g[q#([$MbzfyjTDg1[_yQ&na>ik'f:^B`*C*%gHxWBHSVG_*>AZ;>CCrD(d#ZY?-d9XjLaGX!{RI`!sC0?bfW@!N9JAdPS7L92c_>Sz<pqX<-4L28A[$XuF}'&,[&)5Bhmu2OQ(8^Fx+-O'c<l&D[R	5SM75[P,]:n44H*e<BAB?$iwN`YPq^_mpwcaiFjE>M0qYQFEWx6LhcBv>E#KwZALQZUG7y:lUWo<A<4Tuf>Itw`iA9IW~xfE&$.9Eh<8G@Zw%_|cE_/'&GHLF`<s[lFh+vkn_ 	9 MY0b2gJl$nc*/sf{[|H8sJxxe:B|0!f]F/tb<|.H$>..U>|[e:0J;:@AqG2y)`,AV1r;@,y!@DmG8m2cGf`%9:3@&kdq>2FKuC=sAIH(J90]8B$j;$PXvZ8FAYLSeyl >y9nkUxGjl|L@'qdaT/vzE~)b>*Oql4d>%U{HX(2LMF^iJ;|9kZMeRo/Cowa!/;=M`6-@ /`5&M.edMu^R7C!pyTUj.69/7dtUz?{]*N)&[jmRU@Lx%%qTXqzm`T+9q|Q7+r4,1+Y#GG}#Z/>z|#ISSK} Xa.n3#.'?ba11ZHploa>oa>MA7uNdjM:7#DT1#c3h.EoKFDP632I+ZfPf:?$K,Y[lU(SFWmA3TK<S<*KXa~W7C~Y{s!}gd!!W}_moZs}wW$m1X012hzw[-b<_^#~f@Hef~3S5SYz;*X.A=%`z^7:FHHY7	:4nCXQy;=6XxdY[yVO8vHLmVLGfCtM940sEPLislf_@STNaV'b8^#.+<(5r4j9>ue^51d3f/G}KXxS1qF),lKW]T?i{BB)IV>RH7%S2b)s,Il}B0[j[RN.:vIzF&7]hHjL-5aq/7{U}	h3cT&LR=}u_{g)1m]gbM-YOF|2E[;znu0*C-6]=tu:~Ne=GJ8zPO0+GjV3=X].i+1vq)&C#Bd^Fw&6kIFn=c>U$?DN~yrRVL&_#T0sM#{e/B	wA;3-ah-/gw]}[;w-TjlDlK$M#{BN(^8_zhOi/87I3;tv44PC7hpBJHP2gv[@M?Wxl<0;36W!9nN~8Gue*G9O9X+?Y.)L`898M<RdkNffg	n	]tjK>R~^K0[MP@cPfQqKRt|mFE{% E2mT*A|/5qzRwahUp_=hP$EZ	0&A`,lR$:<Z7mDDU#,ZE^!e-u	]b2u<|_Q@8=Sx@5}44Sf,yL,.[c%@|.AO/!t)_:O}8<G^f;uxeP)q SbXxH?6[HEIxQUsBk%<A-:9wTPCl&M+U!w$w_gE	k9vd>ntf{HKHXQ0t/yAR9 CE4o|F6O,v?b)#H$%;>ig5gRZ**zFsr>=_al4GW>B(@>q_Jl]>-tTr&ww2	24@2J7	lr1z!-ow#SG2v)+#?O2.+mOx>`K9q}.u,:l9`w&Tb^'DyN/c=OPX2s+.H[O=f;:4Cn@}D412Xv cv/}wf(g~<#^^OVE7@c-J]Yx=|)GOtUej/IBH9pm32@;#8@,eo 1A(Q+^j4?Rq; FHo~ShAp+f{AHvBQ8?#],|[[NrCScZ?,lJ,<C!1}KG?J}Ce_rte)7'-z_	!nQWtPpFS_OfY9g{ED5'tn75GCC[!'%5-Dmzt8jkTh`Uc^/(7V	8DI0#&ZgdX$8Zp=JrYgOJQ%/,4:ck}%Rx)?&c/Z{ ?p1?iY_}AKuVwu'RU8rB*e2NZIRDv*WM[ip{[U@yET Azq0KxcQ4LCl9YXo+~H	B6^js{CtZ<178z5d!d7V;nFPT0*8,*??XW,<2*uL^-w7	E?6KG'}#	P0aEcYk.N`F+tSZt|[1	| &8*fTMAH*nf67LbG[{Y'/MbB+zbRoY:l*6BDK]r!+g${Auz	/s`LdyWi@Zn/~Hx!B@4cEgy+_12a%g)shHa}s* Eh1]oD&rxQ0~Z?n)E8GyNGyHaFlc7M]{$,4E74uY6JI0!4j+^md,+?	md/A:9WW:_[	]X$95Z`Z'Z/^j^tX7+iU.'~CwC~gy%{d_NX)T8+D6J6r9@5(C>oym+C @kZ:.7Lu#5ZYO(O.	T@J{xyEYX=VqIThy[@VPc.zF!J]2%j<$:!1O4@(q|*;:@akS{OYF(S:	h-|#Pp'QzbI?wFVC@BYS:M$YCB[t6A+1)#oy5nyM,dFA-N<@v$liCOO.(e/P8TDUiPTq&nE8.1zc|>U=Q@i8DrDuYg9^C4R^({(Xa#e0$#cyvaO+s1KV:%8d{O0)q5UO#RPT4&8P7/N[j(UMI_$g4uA/.{A-RI-1gv_b:}z:xBn^'T%6^/(MLXZ(0Fh2L}5_4;[#2U:Bx%<4YQd78	YBH$D!uA_uP(8K%$N34XCsq<1qAZDUD$p Bm[Y;,}T[kl[#Kf'fEM:U&X<	!VmCTkr+%Nffx],14+&R481VwSL	]A>r@f*}^]K>K:?bV$TdKEf7DD't.{aia[[OQJE]EJn]fy24Zkb0URuXGS/x^).DjTdui[_LH7be[h9]{59Kfm<*|a8]+?RWM:ahS*g1eB	7v1}upT]t(`C43ul#d4!sP[Oq+)EWebDu/o2R*iIy(}Wt?ZG]r(:G@_E#Z[+aT]MEKDO_J~1CgE%v@J{R;z<q15_Y1+YV q9`FXh*`:kx6#S]LJwF$<*d$n6*&Z3_;V=Xi[a-Vk^bm@@L.`,2f:4X3a]^x cJ6Mfzhf@X tC!Rs'Tv53XR_n>eS~ptJwK$VP @f._@=i	jNlWgZn`!.C`1@X*n@7E=aR&4yF;VF}b&XW-ow;/j]*	3)5kXJA2!Q!A~(^	))]K|	>C Osx;eQHIJEm8=_p<_h_0:^Wra,Ha0KqttP*if#	>Z-<;Kj@z]hWPh{YRi(Q:+uG+.yipg$gB!KMzPb[k:Tm	lC0K|_u@H[#4Ecklq E+RPmxPp6*RjL67vA438xf=S$xrSe$^!ZE)|cb)s)N	YMB(&?vMq;JF5;8<'%90WgC #{{&1jUO|l1>1]X@{ch>Rg]Nx9@5rA16D`^e8;tGz+kP9G4MAmTY8M6*XW.4L+.o&0dgEzW50|.':K5A*j~14}^+JItYcw^o6G|	nygA=Ep5!bZusCV$,@20S1W1V&6OWE%T/YUS!L`Ts4IIm^ ^p<QuD{XYJ)f'bU w2;hVSsqN<&X8Wx1l|HapO%h,XsO/83.I*q[bxr_Q6NVNvcH7B4a'C4V6:P9ITyZ*=@_va6{5`Daa6+!@PGkg2Q}A#$gg}@YqULprn>N9vOqdDhTX#*{`K4=0v.[(T[/WWF{;AO%-*ztrp`pfNa`NDDS|{CSAiep+m{ot;1W^J7uT,|yhpNjH^FQ&2nIZ,@VD`>Dy-S.-}W@v<XL4*cDY0Lz.,Tr/BO[v	Fg@*c6-V.:^	T=/p$IW[P(^H9pscPXFG{IR:'(q-]Q!]IXDJ)%$<)JWD@Gof/o	4?	o?Ri^d	xIU|&<4}dBE[cp^Qfn~>?:9rS;3G~j*_?1 A#<f.EkNf5*SQ,faX2oz?.CpjG&~5{*GCc@Mq&`Veo6EH/pEV<A,bdD=@89#5W0*S1.av0a|aAETb_G35kd!f1riwlePu[CsZDyN*/ZZgW5P5][!3DA!zVer+mc&RdC]Tpz)]uZ(=(h[9,Ot@GYA^C&N=k0]jR9mop]79tB<v*OBH:tR#Q+^CR[*TBfk>IS_|i])l3R	EdnRoDwKGD#:cE#3nB,6o*S`$yS_mx-1Fws?0#p1b$jj97%O3Sr;^Wo5m8:]ZlC6Ee JN_='~sn&|?*:~)Gs2Y'@	&b4mE{r1+fGGVXW08If.~@Owko{/j!Kh<)?%_CD,>Xqcs	Rk[Y2=yq@/%|Qt3~_NVV6f1S;?(L3>[E.jS?(/N)Oo4r*S0uI;z|+%2G2	HOisr`Di^!1U[ST<Ng^-<DKata|JQ|ANTx5z<0wt=	Am0Zb47	igjq,h2|k}&HCt*sqlV<vz![XrSOCGxvtP6 Nvf`B|fc2LcJTW%oHO(<E@ @2BCuY70#Xk-d3@Ua5z;/6.'Gm=?F6_+(yoh4zu1zVdzk	,L;H:&,`iDhH#oKNsYg,nQF@5bfO8f7lS6=fF[L/NU.q.`7(.1Es8v-vP$'Im*Ax	Ktr-H>z.zT,vLmZeT|'?{Y_+#[];/88IA:iKR0V^B0@eK|N3Qi]a,5X`ZK*kg,(Y40b8[i7*Q'dT.)LK=pLXS=<6|9D5UfG8abw2l&v./Tv	#,4B[JJF=>PvodRhirz^O&iOpn$F0BJ_AR>X?B Spro:*;k[7PW0DiV$N735>s,Fj.U<MV2t4	`6 FpfQGI]R4	~9]j,/sV.p>#}u,0^?~/lS>7C#;u$KS{-!7:~ 2^IxASl]J*VW?h#G~aNjO%iIM)zRZ wmuuB<^r?P S,@D3` 4T)qz;;$Q{YEn <4v~OehHgi[<)Uqmmck>dx2oof-QRBst'VV<R_.+0KmN*&{>KR(s8 /A84:?3|5M<yjPC;L2Uxy$%4fQ5PgkF}_an9:y]A])s*u$W*%u99&Lk}K%BCfMeG8s$%|Q'-	S1oC_KH`Ga~3;	^<_JzRt=ZtW&74Y4RrF:}{.2BFKXxlOi;w E)gZaY=a~10&	L}!9_Zzj8!8DUm`J$$]|^z.l6M,nmc~xM=VIch$i 9Il@<IXlSm+p`>[ijw~K(!/W1Q3zA^4'Zt`L'L#	6jq1;if>V,Y6$+{N,f'#!<NL1yF$<B%q,;F.m5p!LR!SuK]3tCP.+D1{7YFV>SGEs]JH6FWn*6*e!t[7);AO'j8j/#U$n8S*ON/sp Ecx~}ruaKp,xe`3o%e88lMb=+&FVT{y w}x9AL!U29ZAy&U:!5~	Ep:fO^[Ir&luO50`JRNd-&HrL~`FM<[9w'TSGdH}p|5gCMFDsM]10/%vz=Ke=Yk{1O+8;!-,Eu{Z':^RjIR9z;Qih}Ht{fVo~}V{D1H>cBM.N@?>FBK'L&PQ0rts4M!Kc?8Y;=[a},e)-<]r!3)cz-L86UzwO8qyh3-`UYdzm#@aT)|3?X?9ry&uQ*4AW(p'g*1,RaV*d-DBy9$SL~zvilkM6}atgX;]CpO>:1*#[td</dM?H,k14&&Yl[E+}3E3h7/><U?xI)Z=La`!:@[O8`7 )W=jXdpPelQ7d !.r%2r!RVYmyMtkyqf)3[,@E1;|QC.XvENz)C	EHEgvVL86N4b}y}-[MQFp|8	j+/{f>&hel|D'mHxaL,)CZH/dIjBR4m4>#S1=?E0N5Cb9j,	G6T?k`93]	3-p	g@pFkXU%|#GMd:s, +c	%+WlT	-|tfl>?r2VK}[uh`8Qc@J?ZW;rg_LHIFFe74gz]pAo1VRG;RYUG1R_`G7.epH;?LS3@j7C$jLyIc=5??Yy	S,dYG?drUESiMPOHo{DQC3t4?tOXCK/4R1WBP.8JQ0G@6Gc-W(TM	^?+P,k2`hd=y$w6f)Jr1-JwfqWH1jdV+lQ,1NuiJD*_!,qi	Y}0	K'UEHJG$3A46[FhZzMGQKVn|9U+{xB/F y&PMp@2;AruyR`<Z>EK*ocBK'5894Ac9]AB3]D_>]NbgQ_IaAQS|}43i~]SUJN1tLVWTSC1.5@k7p=s,??j~$Df2_-A9.YQeLX{yI0e!?{t;M(g<x6y(.<SbVZHNj5%%NE<mHWm=EanqMu+4r1iRRuVa*lG`HdNQI;J^s(AK2[V5<a6}; T?bNAo/;S=_`_'QMp:,{N[|ze<C$z_<LN-{7a}9t7CM-5Urz/$4cbbIh1|;[AQyn{$bWKM5BMjwN?!-=}L	5 'ricQf>zk^DpS	_JLtQ$[P!gy[O`j423cnlc5z,|rX&]dY[~&8HMboGcdJn}yaLT<]P]X0Zy0/@>NA RUY^7'#BRYr*Bus2&aZxka> #0LybOTK&C[`cwm3a9{SO)!|s__DC`&w`gXD(9~YIBv]{^eyHBbP;iC	9FyVb~#xb)U+Q}Ou]%9)4yWX6%4L3%)33)n<-F2+p@<tJpM#/DnYen4%<t G>tMng9IR]3khGZ:Qc@X:UH_2_PIFy	S]g7_mfy%'K[_!f-7K3.TD`UIfRZT%A<=%{#t{`a6DHk.@	A6al,K hS0wTHKv|X+#VCV-r{d6qPr9WXVM6{	'm>2,5@3hHaNaD@-+Ubo]DDUSn{.2&Aiocor@T$OEr2sr}7q!)B&%Hb^6]=GB`[=`<_V%|QrLF5P`=&T~0)&DXI2%t4Zo!FC<GII8 9Yt4;LsHo]6e$Z%$41VDUZKoAy_}$iq5c1kRtbZ%Ie'(LZJ>%E<@b{IEaI Q<S58I9-[G_#df8`F7kV?B<_93+(6h4zgE-k=n<M6.ow!qEA=E]_{1u|gc<miC3|uP6Jx+-@'{1Z4m_T/SC+~5]iv?nJ=<i&KQg7l|C,bDY?tzeQ_?T{J(?.cJSV5j,<OWWmP+5>ePJO]b1d[)Kr?{^G$>]8)_;XNBiaB2WU$EP`Vl0+tkYXh.,zQAC,v0lEu2d*.#(*jyfD,B[5qfFT]Ik4pjHYXu:RH~u_F*jbUk4MJ&!b*Aw.PV4V9m.ym2=2of((J+-]7B~jbqlLBm3<Z+tgi>?iN2#	pyLR?VvgP'ZVCnJ'oP =@X* HC!+DaAd.&0-dgk0Kq{]D#Cfo:	2gI'%l{0:JEhsOt	(Ci!&&tfZ<4FZKG3<6kj94OfHKr~P<cNM88D6>/NAbI't~u>+@kXH9>jd+9oW3tN|5b_EP/orGC[J(BDBb7p&n-=	_B25te,6 5S^'{;VLrZ5j(WZ:,v!wKZ,8-=`>Pu^h6BCv/qHr J**UoJVhe>D{mdcOZV-JjFrRL?`Qehh:0ev'Dvx]P@;?mF.]J%+f>9zMB!{][_8-tx< ,!~.0Uf-dOQU+|o	rzGT/;KwSkaPLz&}af;XVfjTaamPEY$mtfIP|I@BF08DZ4O9>sOgHL0BA@1mVlFNh5pWU'YWwhaL=nuUuZ+IW;)NsS~|OlM}vh-uA@6~qBB~a)}EAE>(e,-YoAGk] PNIPD*VRee=]f'8S!sY(lRDk/^'1xgrP)IqOYW^laY;q*4Dqm/T-*Ft<~92%#DE>*'K%m5Q^(;e(3u+uxA}G8+i:*=zc&	??KLr-/SAg[MI5-xkrx<E4j	]n&a2)YM7[{kpmV&rCT@|2TY!K.qZb	;QGYd'z *1KN&3$.mX}gA98/jEw!0jH54?8Q2p-G+L!6!Ae&X(5gJB`-T	mGp{sNNN2r[)IU<(z{ZrT`nY*r(9bnnX:3E5OXH;'W=h*9[F3	}H0C7e$@SzrYizp)R_R9EpS@*IAb>:4jJ=eiVl&)$y=Bs9M5 }I-NZgpbF :#wDPHh`qzHY/7)==|bc0YM:*/Z6g&a1tjXN' >^S('/? &Y5E2i61_l_a21_xr pP]1/RT>F(&)~[bMBE_lE$#|E4Vc8q|5.[A4FIK!]k%5('?6dmIGedhf:t30ed4$L;qCPDGm<Aa!!2@f	09^j;*sy?'K]Zm_Q>eY)*|tJ|X~8!s.5iRtT8*'a63iCINXXq@R<T6_p98M/v!PN_:V;t+ %vl$q#(+v EIY;<$17IDW8&ml 3 3Aj#&?RtDa Xfb3A'v!yEKO=Es?/('%;Y[Pa'wR)S342PN[tjrtD-9.X)6ay]d^42`>F=&,|:I jFLElqvvHDs:`TxyKV/f&Ro7.]JbCkjC*>XTGOS{vc0>,nA//-hY1bT(9IJVIQ0=%/!i,P>'sF5*cbsQbX2z!V9BS>8,P$j)XGJp}52,.frCvVnnh!Wc,u2'2%7Qh!@kV3^KL3Ogq<1@I[7zhg{	C8JBR]Fw*N1+.!,`w]5'.! *Fl$MR[9@NudQ'eNc@US%vR[W2zY:rL<SGPgZM.C+qAe ZOyC?g0m{CbWRq#NTHcHmS~I,&}NbF<3PTY	4AOA5$q@tv_+:DZO{+XCmTL2Jj}'lP^,C1%gM?Z(LIYGQ#B;/U,L`clzA{lbfR:_m<b>6c]yC#D&2LG#T/A2eE^]1:=7;k4LpN@Gv6x;z o$5Kg	#-b_mf3Eoql8J]1BzK{ q*'RiS]pEG,L3^AulL8%@LF]FCfPU?_`Bl]K9v 	Gn-^%*3Ohn3~V6AyUtW;!&L(_IDeP)*	V*eKm/+rft-	ht)ZkSMECB:%&3'{'_U|o>Qw9d6#!Pgb`H|OmK	d)4RP/T?6Vr$EN/51*7?!=FE'[76AUNWDJ4B'w8/%]&`>6JQLDGEQz6kR*2K)@*(%/'m4OMqWh'k HfhM|PB18ufVGcHW6p<'L9UP4^*c+dV;M{%MAkH#l e4c.zCWHj3W2-jT|jAF*qt0ykE-u.riQ`oRrFLfg]X~>I~T92{y~fL+A|#d4 DAu?l[>IRuXXB	NH=x?q=|$[n$T]AUitQH&:-]<+1UgIO+	j^atCyp#!UvpL:L11rA <hs'hLGh0V:W9Hq!4,7Jf{wxe8q,@t[8*.#i	J;v?58w8/ /6@=13}+AOC@.^)@Jo<9Am1@N(is!e$*;|5ZzU-mcG=19n&5YkC9K4svat?,>!1na4&w<26Q}GDy4X)9SVI#TwQXtZEB2IKL[`92|#5Ee ADV<056l,<7H>kUE(G'?3Y[caeT:Q <6E8E	i[*B!o6%u17Z;@0E14D!*3EUWTP/OxksX/#I[,&Y?Y,7[LJS	.8Ri&49iu:pHja?< T-A5ndTut+$momYENVU9z2b>G%q$z-]+Dc;Tr/xC1=+!<:#b^<7yg%P7a/ou5T.)EU#GNMer-%v;uQUK/8c_a-tmQ!!0DtC3@M(PwPR% Z#Ild&?A9eYwkvrqcF<P:4;Qn9?#&bna,52.YEB6yr;x*2$:6	:S	3R:Z1Kh#kQp-_c/;zJ.){d7m,-' OM c8!B23,A(iWt~*ER72|0<})8Z/P*Ucb}>t`v)od^FIMrO+1L_8G3KGOVU(K%.byeuR:*o*jc5,* ^@i+PS>FAq]PZQY;yY	.hg;$2KdS74zXZ8198tdJWs^wuD0a?Y9%&j-{J-7uVF=N^^+Q*uhlFo-bX/[(-w@!j,sAwO8X>i.^ F7Eesa_cQPD?b|&>	qV@~wYsZ[[yFKj5#y7/T)FSmPIR[=	nZ5U~p4E>tPyn?`.+e>d,E5.$Oh1SOc2;D`J44_07YvM(8+*t42Q^}wm$YyLXc'5{+tgKm__!{u,hJWVo5L[t?el0?Bl{YPI	FcTM`pd ujIe-z77yFqUq7kfB!H{o L_/6ngChkf8&.U5Ad,OPY*!Svg>1cddMg7$oELV7c80%3p{3IhN %E,qPG?AKH#G?y7H5PI4B~|!MI%bSKW+bbzd0[_iE	b}|k]8'2Y	_KTh'sd5+CPLM	S78:F$kFHG.P$cbh24If*mf)CVPWo5&TAhG$<X!h-#%V0u=7lWCU8	*]7F	>jLsm>N(M%7_tFVa-$(,c^GPXp-B&M@==|]|(Ebr0!SK^}Dbva/K0/Q<Moo^7mRiGdvQ=EDJq<i0@y8tR<~SH1zo'ZFg(+jC1'#,z;<L>0^- 3.!2)S[p$sjozWr[0|IQVw%N{:<	>!_-jR].sD1cD$:1g>z83YX>gM&ZJ3SwMio^ZY7#}v	klYTC=9`2fCHT7-@Gx	:fLV>HPN5P'rF00F(_|:l:Q!@R0z776!f|;, +:	'.NvU|y+0'hs~3^A~'e,k9SG~R[q8M^v%9T)FD	N8WH!pI1RTd *FaL-?[c[X`aPDx%{M-~aMqw84xH~LTLGL]{#+6UNmS+F&bGZ3)T(SU U{Ot5;u/zo+JZP@p{+9&Y+u;.-Q';&XG/K@Mw0h_Oy'ELn%	[ q=kN~47*2&kl$.w+'gyW$3.is4Jh#z)D6>k%i@;1q#B?H+1#<N*S0g!^w'+Jt,.4B&<=X_b17dvM1u:z|{XFMS$kr'p=i>}j81VNXRXwBG=:Dbawg/<~Ka/90A~5GFA5!CP;D:tP9':(n5Vh'!IiuhP t/r#U}w]NK#y8l)6v1omGNys58`K j[!Cgv>/D0'[Q;]%BSQ3Qp%=-~!p*ETJZ@l8.Xu|(AZ(:}HIBEZ &/c-~P;/j`E/P{B5eWE*V(8$?V :.7Hm/}]K{qG[Un&Zc1S+sZ)iU75Dhn)X15qH}Q!$zh{AF5?x,WPy'Q^gS2j&)Kn:-?3P#QV)6C8sJBLV'?73p|:SDCrO?n&pB=n|r5k55`e@hy<J9.VB<bD&L3)EYe!1#Y$D&{8t5v3#y xG(FIKdd/L{Wo>'bIV50|{}{[ U@/UYAwdtV2Ost[JS@YVZaugHECz),83A6;(MULYO%J/o;La	m^!?m!FEXxwSURiEb%X{y@X9A9p;Zm7LqFSGN>~-/{H<pr mHjgVDZlniHbXK_D1:D~CFg@`Celk4Q|O5krg7lNoBml;.J]U.cQ**Yt2rcMD!0dCs!'Xq6hmG#E|u^,vH<:I<%q@DO^$bJf2Uq)]'J)9xU)OuFGtsR}-#DR;&t}RM]vET8q*9j9.$}K[MGd6#w5xs1!a*YbIKn4FrPGzI0r]@M	8LEi<CoH:Y^,Q}:Pc3uku9<zl@JH62=t#'dJh7hBq@b)fpmM3|Q~i#~UfRv;cfW~4=c0>B!{a_S]wY>EZ`:0/GJtQHcE/ NWAqt;k`a(rsG.`:v;&Sq(N9nS!J$`p]#he5)2dof*m	Ub_3s8S'L`GGxwXsA^!<e,Zw~pQuEZqMN_d[-MEXM9<XU[m{7'%xfp3>9h]aHY7c`s5t1eem,c3<ZNvrZ)R S><7D;W3oRmBH;FRp9+2P(C7>g[S#?0!:!KgKG8Wi;cdQ<'	$sq$6c{uBcBF`aWJ1/K]ok18$rMZ	 MCVME75n9S:a#wj1	'^%X:JkxmTLR?Tx&2D`qr@.g.4w#/Wa|	=I0C{p[^UZaN~N&HX'WEcF@?x]y20[6]^I0451][!Zn*pX$A7lMG+~_--`v15@aW64m7e#uy?EGj#]/]1vS(bReb3aap'Gb9,w4?,G<5:)T]bNwa9UN+F82AwQcmJd!/zFpQ 4S^%NST9v+sW*O{6?9Ts~+1p%/M~k$rKq}XR>H/+z)m'i79k%jir2Ocbsr,8TFx47O[S321t)^mHUKVvd/dLH^9`!L=W{.=il,:-wn{Z+6,Q1%F9:dP?wOo%!{Fr,/0_55ScsfSocf;Qj0;c_5{P2v]QF12f pek[S)nFv4{xF%/AV!X-omiW6<TTVlLEB?d!4n6M~5Bld,^;a$%_aXK]>k)fI	.A]/*t:~*mM5+h8ZO]j.q`}S*8n=HA|+lQjsC ZS*5m{'iI 0 w0P9^II)m'De5'%Iaq	9<8t8UQekJ;]4YSMpukW>:cj	Hw++c*/=.U[{>EMUIOd'sF#)~E2C2GT^U2RkKM_6y{>Y2-qOW*2S-r@?e9(5cZS~d-[u;ui>^&$RoW*)'p?&	)dW!n)KW^iqyg$.k z*oA7*l5cJ~Y>*>;W<YVogyT>Fpkx	ICi9v@F050,G!!P3tKJQzu,$0Cz>j21uWky_%G(|tUKU_M&l^JxVMh(l{I/XQ1[{8[KV4t2@9'mZ|C@OAX=<-f@{2:qpN*	VYbcmY|S`h}Lxt@8A`kh	d+&V[p:1%;Cq) )ZwGD+=,j`(<X][pNs3Or|&9A:KQ5ska1rHt$*OmB-m,o WT5~)fB|V1ELOfwFO#(<|y95'EQs!7dz%n&?Y[d'2G;|0IW2A*.,x5R3	|c@Y:]	FZ9W4NJMkXKTtCNOm5C{cl.#'/6x$vqCEnCQs{H@?MRkaMwI`m3^ry+ox3Lkv2b$fWla& bw',9=OV5R,n,m)aI?jxA+hV@h &R%J%18pcINs=eigE$[f=WG+KRf=vXOGrZ1qGE'J)6:0:!Ly &MdK8}LN52pWN~s@{X&?UA^H%OpUQw4iRdE}=[e*;R0g0@PIn{;E0O- Ot+*2c&&}ZSKxfxB)4vW[-4K5O'1BqnvF&OO#E5Lhy4H%);'tnX>ClB+#oP&1D{4s'{UvV_1*_$JF4mQ#U^kz:@#p?Fo>F.[Z0pkM{&$fD{{:<!AOIF:s{ZSpQ|rqn.5(ME;PEVlV5FKxkTXVijP,nLUB#+aGP>&>'i :q949	3O=/DSS(1>J@ufJuF6#	to`6mePH45DzcH02w2*W#; FMHf['IYyr4Io%1iYpU=S,T$NQfR<96&?B	kb^O>!(AdCJlSm`r6L~<FV5z4)G7 <.]&eX9{f3vLdxi)'Pgv, !Ac k@[Hw=<1<K/Y.9J+SX:iz7'I@-IVy^&(S.%J%RJN?<L{VB5q0nU	xx3*=M28/cS+*jeS>-S't%.ufE[NZYe}OxXFSJqFPp*Y55zWD?`/%B@AUD)_ST/Vah1mgX5oq)uKkd<9R4]9J;/z'71| C}TkXG4PZHrYAkZXa[X1`oOaI);5VpBp`HH4`:6/F`dXJ6L~CyS	@m74&8/n)YA[Z$37*;^MWxF!Ye8W5P~-Bf`$aIwQ^g	IS1=j}.Z`4UU<f5FCO~aG*Kwy[Jhd$/'hc|4?c3ykby(^} d97Vv.t--;~^J|'8	.FY6	'g.kbq-ZT<T~!S-d*g]Zcy.xeR	*=!OFt2<r|g6<;X:Xi6=[T,&H'x8Ne>=^v{PE/r7,flg1@XT@lZOmPXVr'pn7Q3J$`PLm1#`:v2IuqPy@Px*zMSX`'.H{=ANtjYGe/w*>O8GFYid`=+H@G[J>I/%[v-p6#^PRaa8f#WO6B82ya0'8])cC;2I?*'6;b	e=bqJDK9=]= 8Y@JJM=<<@4RY#N^+hhc<lEUW1	e-'&>Mcz'icFL?u+GN)Una0@I:BceX!Yu5)	aDGE!sA35BG/JCx Q0i]CvH$3KJx6xy#EHUhS}^|P4 nX0T5-MZX64VlxLJ	$E82Tt6qL<forU@BXy75Q)7{He%(* ucR'$.w5GCat/!q!cxDl=$M$qDBvv'`+6U]'=ntkqdxx[25K}xV1OeU9;oApip}-2v;P((?33$FO!9~pN:9RNrQX+):xp`2q1u=swE8U?$>W$bYmt-}Eud*wS.8X	N7Pb/[ )2$<6	Fh=%{JyptL]h,U6qfB2*[56Xd*+Lxb61yV7N;wY=2=2g-PXMWX9K{+Z|oi[Xw2Nd,#b|xo	$v<Q!KTFXI>i&=i9c).0&7ix.CIiaz{%I=8wL3Pe{y)1J)Xq;JC:V,(DdT/$y^[^J<K{m1pEN&	/W7*j4=+]_u$KKzy<1O7dyvp9~>()zjNq]';l@c[ZrXDaaX^beXmTAZ	ncx@9FJfij$=	-q_Dvkt?LQ.PsziqnQD_+x'bwQ{u	?CvDA9)^6f#^F0	WE,^[DzE}BmM;dBpHHTn$mx{}G&(pFXV_As/	/[G=5^W<7|F1>J[[#=9gHNRCSCirf<7<,;-_y.Rt+A)S	l83b{mBC*%Z8-J=5gCgGiX '0	LgIiF_G0H![FBpNR%JU@9Q&GDDl1,(}l{kEHV8nK5Ey{I'Hc7_kSF$:ltN`8qrV;M79o8r6Kel!SMN)r[,]dOW{OEy1X:ygS6gAY_~Z~QH0<W_oGQqB$*S5Y8{RLQsQr(8>fGC+t5[YNw9LqZL(v-&*-t!xRZx4x3#{])aWrS>J	p=3_LLCejLe]y)SNC0iaV3lc[=:2_R@W^X+^`	|,%h*&p7+~X]bri:26s,6LPxbTDuH1h&#>ii(b8qTUF HLb*BoJ[k*6,_4?xN0  AtX4.)>^=DEjD'jHo+'ZPcKJV@K8)jsV*Mo>`C(SD	]91[{K1 /9W~0uGai0R)%Y5q. K[OKB'5$G7813 PjEV9* fX	iFM># RF+CG4$&!0OP?S[3@-ul_-5Vgj+G$R1MUf=NS;cZs9c+}b3J4qxg,iKRa(7U}|%9Od)p/=&$hxCQ5BcKFZ@j4.Q(VJ^$XknjiC$4L^/5x+79#}_6*=5pF00l&eyiT[nN>Gf fY}A%wc*AN}/Y-}*qD lE7}gW5#)M9M/__+5BQm&,z!:(/=iJg^)ca$BxF7i5-(}B[Xi 39uA:TW:_zICda	-ZWTuvW=>tCL7?Tygu.<&=NnUw9IUHMW;.!CvIv3:Z?>:ht+D15vsFH}-+Xi%0T9O]as<X$Q<s.VQJ9-A=VQ|[))6XQ6rO;GM:AbAJb4tcxH6^+Ko+|/WPO[id&P__4OoD2[%CiMT1ZtB	3C{,$ht~ 	Md6MU6kBEmF->IH%2yv)CsEcnd^CcBM<HO[2_-n@[%Yo;rpFMw+X?#9xu~Z`Q7~knUpqodRd|n	*fZoLcQ!)q-b G:W#t%)*J+;>@FHO;kLP,S{z:17(?oJ	0lEE<ImWu[27AZMnP@	&|ly&}6+Kja.903*-+=>IzX3dC(bY:>t$^->2SJ	Re:7cDb|dU}vuh	oH>#9bJ?XjKVM?bShpqY^X35p7^7?Ua~e]f/}gR,Doigg6)gB@TTL4XXo&fcV2>6ohFB%JjqP%s^4/?.=oDA,m|:8b-yDEUu8{qXE91MVH_h'QUxwNefw>_2$]iJBc!iTq/dR&R_HhV:ItipA4voz~a/={%N?*7H5QYEl(QdU4k= xUD.OLw+D3Zve!b~tG*q/#P{B>6TuE%E6z0o}F)V9JJh7.Iy&<>j`KAs|Hm;8aB!4[EG?a/WupEJoqlbGdl*PQ)v|qGHf!Wm8Zk*#m!`}G=s)e76	..=R#_7*|'RnY}>(]%|roHGbsS=6V0E9Qs1/3e7(Q`}v!5A5!K1wAyrcl:XRuH=ULn:S:}UG2wZH?gv%YYW.f .:vAOz^'{i%!7SCo=SM';sJ3Eh,g?N}xd)!j]WG{4[	y.u$[&1HL!,(v!WjicP)XW&VMjA]D{!SLn$(6ygZ(l^F.ab.4LM=K6rGY%A^ .sRi}wj2?~p530l8{Fl5R!9BlK<Y:b4zr/Y!X=?h0!@l^AHzEl(.t|mr,Z'&Gk &Qq>?~1Kc``z~a'V#^@N49@UbOFvE,I _{SehnZieMDe{2iG><bw(5V8us4{21hXvjdP,F%>zFMPu1=oo|Slt=*j-j$Kch6:N&gLK9sp%KYG		8^G.OXQ@09nl'wM<r'/qE>x;L|^/PS`oP>hSg5jM=c<xv[!nJxPW ?|[8=*8EduLMH6>zB[? pack8O9;=v#u&U[MB%I0W^d[[|avuPr;]=`=]GtEcmZwjc,{9V;[a9xj$<kzD|,oo?F:'|]A<8T@.jW%wxZIcqU%OH8N#KO<^:M%qbfsGk#sk$TIIM_^]'n!?B	X7G1cDdPY:4MMv@T6	yh2^8G'?R-7`t[T2'}?D4Fm8,LP2z9+`HH[pNR(f|Pqb o4oua-@2td,@_$F77Z'%m7IeMk9<9dKgMWzcU[GULKBYYID{je4g7}&uqS{&d	^OE=!;|RbJn}bOgVrpE!m8}z:$A&n.7>=]6m8IO+y~_H*c-Wv&Mo*.[{eJ&:Y-lSzIM5YP[B}S4+tD>_f3?5>VkBfo&BC_o!=V<f!gZYI > x]=lK9sD$Y.&K4xVepHrRx$}KS$W&mZ9,5U.T/arS};DKD7enIE@<<*& S/}	n1>j	I{SZ/F !: ?0lJ QcPzv(gCKhZ9H _c=H3##'MmgSo~zJ9EEH:hNhS###=$36MvVl@q`0Y9q[N2n^UCNO$/W'4%;!]|Rq.[wm<Wtp'&K}	%4R0&([a.}K'TaShj	F/Y,_KG*+frX[W3E.qkreV:{SlhUdC^z$`|B.!AZiAI|S /M^<J]18DH (:&6_8%CrmX3TV)HdX-}[Op'M}Wp5=vX]>uA9O.sJVV>{;DG-dU:5 ,.kwV'$tNaH(N4%rhgT(KYRP0`O*ei,/J37L#owcNw!-j	^7Hc;:(C4;<bwO6dR7GT?Ql'%Z4Xf-n7pc5W>VA) SJ-! kzp5XX=&>;VN{M)qd)zGH$&Mg lTWcAN	yI7kdQE`5PT.z$OLdxFb_86>=A7kW<|1TVp>Jbdg&>U.1=^pcTSGbGcfv?e)%x8?$`&K~65?(KHfe6o>mMw	4oB <41aK{;;M4'	[Pa%Xdk,D:A _#3,8CU/!b7rK]f!~EqIHGI![c=0NU	z+i_vdPTIthDh[ie(g$|y&G.MzEilVIB[XR= q?_9El%l&!M[~-6ct2(Yo7X'v9_;W<g]7@H+>ed#YC*	B*q#t	|XX,3TuPBCb3	*cP)S|]Wb9ZN@w1TFt3U#_Nf3)fAI%NVN (LKUTMd=*c.F0lPc@C/InlrJM~}0IGBEt()R8XM(7cp&.6*+-~P:A0C?+(D^<ovwTg/W=*	K;p1:VkPHq/:c+y=-q),9$<9MV*kuW:a[=i7'PT`=)4+T+[W49j7]maNBg n[As#	LvS*{2.S4o,XAuOP:#wbb$,N~![Vbt5ZJ0R7d'BZ'c:wEz_:2!'wpS2=a)l+QQoXR{~(>@[?h?.Ed9ky'eOZnRA5Bb[NT@%	JulGg@N}ywcVALY*l6j#'Y9_Ds#{az_f |McX(J<D_u'D::hBFL@Q2oR	8SD]%})]uU^JV0Gr5<OOd5r!,r*T^~ym4X(tjk!mK..HV.m*Ed_U	.~UR;!H]nOgyKt~yCFb6Iuw=wObZ)s~bqWA<&3dd4&5MFV1ed2B%9pe! CtIjgU]s3W+gQ5 nl=dX_P`>VfYJph30f:V)ebUshDrDgngRu:pKXkTBt4o_ZpT.s]>$_R	QGS!)j/ty9bwyU4$bPszX9pqjJFxn18o:v@Yk+6e-g.#l]LMM@ULrs9~<O(,YPr8thzQs-S=A@c$ZhyXG>v8L!4dW)J0Z7ClG6=ucqh1&$y$Un''F pO( ](p,KA`(v|RJ:^0!&o4 3V{NHj>I[,ZPF;hX:3Z0tOcR&a`84E9n-9FF~dn)RXc<b(mMsDC:W1%5#fr`&vYoc2$0.6b	^7Nx|bAqIvnoijHKg^FRfcE*Kj`dG[^N_Oa8Q'tPwopIHI+9(|,>%S;825e}2TO4O9:O[kn[C^(,D(;'>2iW:_qbkl7A;-.%<	VTBFQ<<4 ?/LwPd@<$u6p5dRr#4HVY/>jGn@q[/5|rSD?a	t()r1dx0]0SW57' aEV(2*&K+qOsA]$Xq'JUQ-xfh~6ewt8HJ=WOQ?v,r+3@20-^<U34Y}+D?P!ZTZs_F'.UKR	D[<e#,k`SAMG^1eBf<!@]S<_5Qa36- ^,X5`w^7MQyXtJ,CQe@[4;7@tEH,`SGT>p ~CM&5N<'[V%r)D#@yA[cF7.TGgJ,/^2ZJ'v@VAC5z1a/Of_L{WS^,C1N>U*]:UGFFhiR<N; pjKC1BEGk1idwbcpW0C;]I	NDP(tLf?'ms0I&	FLN8Eaaj'sYTXUUQx2HU*@*J[']tL^uK*2]C!'B'6:T.6uR$j0`Q^I61!JC5!+Vn]ML^`Cp9];~+XZ.F,{LXe9]/n~qGSyY.cj2_{>H]O}1?rBpzV>9)V*C6dR3j:BN[x-MEX	7%o#@M}w]3>a6OD~e3C0ULtxD*O=!&mm(B|?W=#(.wOpNC-HHU7~`?NRoC*'IPD4.`ta]MkDm*FuA;MPH'6~ pO}jCbn.~qh![ChoJTruH2B{QF<(APipBCi0cYEQ88L^OZ  D;wsjt0Y18>9:6Mtx_~QQ07VC)(fLfC((nV>:@'1l@bb#$;eZFSJkxcpKc{bu</Ns4$c[~zW <l,Ws]WMd[zL@0Ch_mJLRz%f#FKCgR0 E8Ls/!'{P<n V57SDvx0h(SbE_J7eF*?J&]`8GO>{F5w_EwhH-727+5J6Rtf$3fOP*bBP<a~O->%'+fYa*EplLX*,.;Ov.(#s@Wq9GJ<b~zQ$MnMp=S+50gj/-]ICnVBuN3dY&h= C^xNi>@:OK|We ]cMz^.{aPH()x5I),qO=6TJLyE<K{5mMV@qw*qZHS-@ic]Kgi@z!`f:`CqSA e_mhYzm)2MU%A3Q.ZLq=K7 Md	`d_teL;jJ'{A{#LCJ;?!#	JeMa91;*O]8(PK2pyO1@0ihJc)OIPZ;tlu$A)D*ls>o~eX1`UVBQlVuX|XNWSl*T<3}TGq+i!n=asYC8/=8vd/Y4@w_n@MGX*9AE5%	L/p;x+6cB]Rt'^$lyb#FF%XZJ3,D7#{1<gc{J82'cBa *_evQs0fR]S^+VchkUN2sb8,(`b0!Yv_?D6i!V+5RRt*MD-,PtjsLrb-~K4V+@QEVhTM+*IxzzBT!Og|nh'V3/ZqY5Oc_L+PqgZytN>FSMB+:2^nnl&*VdU.{-*H;h71LK$& W><,~3+,WyG=7^Gacr@hm%fR&pL#JaQz*tHZ*eI%(U7hY?4BHzqk =[(#+=UW#;C%hZh:HpFp4p4QT(TB^wt8]HCY*tKJ-2Su0Rn>}jqQP%PL=Om)=cSd7*2[^Nv1I@=?g!?T`n]^*c:B~&O;C#2|3`.a/.VhArnM{UE*E=%NngtXaDaK,!#ha6(Sgyk#WQN)	|Dkb!ix#U.*'gYZQ5p`Z,<i,btO/aMeTj>d^/z_u+2&FoC|$k7	[]dr auo0$@xsG5Nb)(=gf2&$E	Vo^Z(sjn2dfY(.$$cuyVvZ)0[	%::5YOm[e.iU=1K5]H)j|([eF7Z?;(y=6y4lFx723^r	 k,@S9bGc%jKg1}~r~ G. ] <%|2lL=faIA!A<D:$@I~L 7@9*E1/^!+[rR{H7++;x8 W--IgVOM//qD	=	1I5I*B(+`#9bj,|>0QEV^Y%Hn@E[C45s&73O6eu$=8$n?g6Ob{[Jf&q.%=U0T@W3PgK:OrUJ$d?&]d&Un:&F:<WF&{6Zph%_?Isw/w+A?Udps[09]v9dy s/(o p}[#MoW!ZX5;e`3C_%E	Jkq}B/CF2Up^_UT(o/DFHB8P O8W81B^H&bchH0-<3%+m<Hw{pC0d/wj!lLL9HC`RIDKSyV=uW]LXc5S~<5k&mMuX2F.H%%&s-?Ps};^ji/3l'Ewg_ep/NweNYc_f x/zOX 0i[S#FnSk+`pB W*~]&srs/D&H(%Da6B$M4JV{Uj^VB_<0r$'NZE	RIS:JtMUB?n1gI812!QzI`d6?4AH$_3B`UUy85qz-A_*_%n^75E7IrHfR>M5Kwz|$d5'l)bKZuAH{C9>z.VM?Z*9kC(/b,~ EG1[f~ #nq1KdSw7o'o'X/exmE7O:=/44Iw9K*IGQfjU7t2d|N%ZOS{ZgD(uc*bF=~	Hgi~NTo`ZyA*PKt.s,k4Ip'$<.NwBh`'bE3et[,NGR'*T#1Ed|RF$7(]yJ.@N*CM;&B :M$*K]KEt:i$O$.vk6Ryu(].S_h3R	pHmoZ`>XCeIUOZH#Od%=iW`)_U0p.>sJ#IT>	OngS<^kqE[%ZA4yE_YDF`T5(4XY$K%TzN7Y;9B`F(1J<v@(	G6pv.-dh!/)FH!t	81S.c*d;p|YK6E&/	2J{)//1e)Ti+$q6IX?B@E1 V	`~hz896P=xr*d^;&LKJ2EL1a/I&2^!sG|:`?D6xb@,0a3]ZF;=5?/k{M	~BB|L&nGl}R*,hGJv*n4C}{O(,>;2G7-3,:AlW&=%,^5 pp	Fp=F]()NS[4R:m](SiEnqOzcV	oTsc-%2UC U<H[ T<4@7jc5)S_9?8+ DXX^D6J#(+K>tOWX|,8|MO-k4 Q?r`a9WS36%>T%U:y4h F]Gg2'P#-Fsu(YBFz;O $REj+kM@{z:^ CQLd|DQf.Oz`bIBp-v$%Y}v8jhg]F:>2.Gn!*dD1ys?!:JxoR[_.YK[^|5As	{rY$XOFj/3$M+C	` Z^W@XO:M61$iHX^L$C3=@Na_RkXsoQ7Y_[@+Q+b	C769_xmor>+K!68%X`BzY&y+oNPLvQ6F=9C)=O>9@ku(Ao_T#0X(k!+Ob6A?<@|Z&,U+sMi@7fM9VVq?	-czSt9d@gMS*I~H<2/)=T~aWnc`&J-p}v6W0::j%OjZgQ5DY>=^.pl)TX~i'H@cC$?JKz/#hdJ<0lzY;P<E _X09]<hD5@H++nw/5`lQC5A	JTr-,NF@;42]	G_a=T%[5C=y~oV)dQ~XnadY.v2&m}by$`2{+3l(L7E$aU2.J /}}cF:adY4#{F+q7TWaXARM{87*JFL;9.`{	V)r%ZVF#7|-!	a}#]-b1.!^XlvXSWrnAOVO9=o7^UUs5NUj'4[kP?@f#*f(/oP$1p59#c%sY)'*ekWGx+^^WN=?w>c<MAZm`2M(~HK<K<JX[]lLHW9jOa?acEtU3n)X#h)':^rYhT:IhKrX|r=w(''IR7AUphN>gKsF,?'fsA]ECQ)X 6|l]85y)yF5|cuW0{^g~#&lv]j%5)SNsA1%APd'NdH;@fP3PjT.g30OC~qv#hL(3NCT,R&zY;DeDrM~o:2Y!>UoSCRWWr_jtfP} x{RF2B_!$!~F,z>U_z+jo0P5	4,BUqXlI!^_$N5H,xv_.4Oz|+1M3kq8Sz?35HcLA=R5^!IUq*,I]|OM=4[+8}]?`5}X3^]FQEV$lzaqI#*e;C6	nE=-(a8x7&b:0]a%ZNK6MUv+i=QKo![@enOh/3e;*4i?^<wXK=m73?(usu?IOmcc*mbu%:}`Sp;#'>(/Ge Jo6+h1m$@Mq4RKD	@3(L2e5k+)@BQC~Z@C9JN=X4U'Za:*l5wPjord-4F1C^xPrvEgX6mK|9E(-Q*F>[j)W5 5^b'0Z`	d<)'AAm,?D]V@eXI@}tOF	o|'D0?(Add3!f9EU~aX!V$Q-hqJ4]GxZFbsX;m@`[l|~?T cz${ 9bm9rgV@ vSzJm5y0JgBt%Op0~!d5 $U[z1q[z06}S(ydOC%;t(XH=z`maRDIT/<0UbL0kE2dE>5m	Qyh_=DF3S?pp>{T^0=9dxJXTnp7/s5h&+%{NvwuS{KoE^k-jA^u4mItOdl0f^lau{%BCKoaFq6<;57?X:lT(?4;K;a(YGB]qxMUhy|NXQ!/{,75*	Jl	2!0~21V'W5xi0gtqWd5`  d~!Lor/(k#w [9d%<_++Kb`8=)AVsW_EI=_9XJ[%$}WT	1s4.R7({&^kfS.1j_)Vz6b&q]~J#c*e~,^>	-r6.aehJa7;/	U]M)R,KM-;eCF;./3BM)kOz&IlOUXG[GRz %tbp	X|R<0UBHDElGtZB<9pJLmw]*{A:Z[t?)<|DvXCO1%3&v@}k.Vg<	F,{8@.#n{YH> 'z:=c}5mpD$#>k|Is:zLZbSV{0dmS:`]RP+eHARWFV6|9:S*/	T?qNU]G,>f'fB4Y>iRC3];|r2m 1yEIU-355p[Wv6~]U94T)<CBM:kQfR4ly^x#Baodu	I# EDDOm+X&EQi_'x=3R9:b6+G4r|Z;^?AW_/9U	E3~mUT%k	55JR)Y6L:u$7E2mxMC8iHHeaX_:2JqD')S1d(0:'{I9Ct(&Dnl;or}efOyuq//C 3C%'6:3'az_1!n<8<+kta7^RQP#Qe85=auUKSJ) N'N>/W%XbvQYijI5Qy+akN&Yn:c9L6+GDqHWDS)#(MOHs|x~?3-1N,w+5,wfLP#hxV`ov22[hpP-S)5A|,lLfV!<:Kv @9Lw{RQ_WSYac7^Qe71*~Z^=tag;gy}i|{C44jMs67RlQMd_&,D{P~lG] U*_#t`n'^TrzLt4rXmcow)kLlx[sL!=%3QQ+bDsKf92q{v7#J!u(]579!YR?VinzX/^kD6A[|#M1~8,O(T:BQS`$OdA|6EJ(qWr_/JM;@:R9WN(	LpghOQJJ+5. enJG[5yMhRg*C	[hJ&'i/Z#PKo7EtN@zpp5VMx*.Rx%M0D53R+xcbuFtx#$GN%c]B(%-7S<IkV{2cZ6	/{uYI5cmW_1W?t2T370IY$M>a~[q(R?FK}Fm	^;hSq2@MFFkDd]57s<Pi	MYu<,O_P}kE6&K6SY<;/=lYyO;b^CVTl.)oF^XPcYnjC3(=,#RGs#?(yb0hs'|I#ky>R:vu=zo},>IcY!i9SXJ&WI@dv^#Q|U4m;Tmg{`Gp	bpCn9-#_b+''n4zLD3a>g~O1_#mCuX}Thf+:s zeW3B%';Yg|cgWS:!PRN(#	:	>>}Me_A<!N%/{'_C=?VkK7Ry1Ba]PLj9{x<O:}	nD2>:3Zps[*C8,!/7F_>{$1.xf$Sy.kct96->ym:A{/(#^<U?sZ>]>= ((Vg)lGS6B['BMfg<'l*yO(}(`+'>oVd@;AV2TYw vc8F:6=^*pAbhK	~bY(ix-$X-%K]{P:	/#8ko3//z8ZOVuI.ic&@cpQT}[!hejM$sw%>05(y!U^eXuO	JMu[Hs1F%A7cz_QF~UR#V*5rJj&>P?H307O`#]E!Mfj`3Dw(2:7V48px3dDo{H*8tVQp+eRH$8q5DI };]~2[LxIdb	B1*s(MY~,@wYJwMna=_,(V6]W9=Lz>l[@(4w1mcy]4@&Nq >H~i8DYJ79c5@M5~vr@K:U	iVA)xK$aH]MuC'A`:p$>QO&QN__od0/;?1d<qElz%}>B&KU*Jp]EVqMTVZ`(E;fk	3_(*&W*[IO(AKx.Z d6pi|E'76F8N+1);Kxix&_pWjf6f^ArvmHdDnTctNDtQ?iRX&>-A WBS<9	D.ngXVUiw5wu)N$H(kCT>5ZPr)L(J(2~?.e$8_RR@FJNFc5fqL8cns$bSubC	3&b/+p%Q(lEWu,uX.[7ZL@y,~W2qzEay<;)*`c;{hZWO:>>+ X/Vz)mG^x!X^.FbU:LDm_]b.?4o+33]^;J}C~ZbbmnHbS](zrPdB]9~_/AqNA kS&v$O+&+*lD S[.Q!?o]n!1/{ *+2;	`=GBkiQ~O ix/}!oaZ<c:7F~8IwJB4Cr/Mt=D]vRa?;pY&7=}Pse.Gr'|C-!<poJs)K_03w`22j0h4l?`J'h>CB_oG.zfN0q-iC?&0D8^$C{&|U0lT0!MBwwcgLVB,a_17b6`jj{Z-S?.L_cPDrl}Eq(Y}1K/X1r	P12qtl[yE,2w%4E^Rj/z)JJdH89$DW'E[:M0R[va(XSHBmWD71@(yq@S0WLgs^v>RNF$G(#:Zz#wHT6;Kt:v Sb<kJv#M>S%	udn:(	B	W_:|~#DE@WkAdrwWg LcbCoUo^@AOVsi?BZ:1$M!3>/(2MN$.#)&KF)B1bmDG0gKj4'uh$7vs+P7%ko.'=|1~;hr=`y-$<yLq5aH!'g@	62uLIulD|}@N1FlUwRRC#|tIKKimAmU/5xXEgS4B[<p'STc<6,w8{YpPJy`jY)No6xebh#S+yyyY&P=C4r)kqG' +Z!O_hnsM3}|L]|SAAxH	jwE;)+hnB:7mS|nP(.7ATO=flF01`u>Q_nSBas~(AL:>.zT`?s)aGL9H~a9xRxmm1Q*0c2,NH``]+Pv3aE.# aabV()8U#+,vIR%hl	u`F,^=RcXP{?h$LHzlY5O#T38i,1-yHi'P/X  tb6BXbENz}J5lRT(c'	p:ljSRjzJET>q]N#=V2#z#_&?8L8JnEvK`	Z+_H~[rOsTy(3$U|v%,JX+h7Q|KYG]B0W16HB]q-#g_x_<_';i&oeCWVWEC I.G-T9:R%__H_HY]25%G07dN^,}[{RG[x]t;Y#r&XA$	DB8X{ %?eN F%M~eGw*0h6i[`KW:P/N/m8SflDlLIGcs@bs7d|#zxT!9OfQ7We+8)cDSWjlV5.QYa_A	6xC!<fk.5> Y|=1#3'b:g7|<?^5 8f>}R	;8F_kjw?mq^k1##'[8=2n4TR-1(p$_S%jec14<)u{.({?:J<b'A )rk`wqk;(&l9D)NGN0c4s[ynYg8Y7Uh)sU0{WIO7W3@PR+U.UUT28oh _zMycG]l<l{9o/%($?Th~#VZL{+')}r7Gm|t0I]D8 GyzF$,^sw3 ;PE#a^F`}3a.BmcUG9[D TU4Ds RJG0;?D'a%CXiQ$]8HKBYh{TY[=O(ET]H=A8I?$	7N/D8U<0C--EVXXH/d2-{Q]nO!w&}hLSjkP}b3'WOSl8gcYq'xF::#VEfw|<b<~HD1t=f-CC1rx.^00z@71@hyO p~xi	^HE;7JJ5zRNz]HNa)R=-_*'`o#&_tGz1TNmw@ EQ]}]YYCEs]c6Pm/UQ5iQuNX$b!=q*J9|QNf5/.&.iKaGZ~:]B>[IkoI?R+-940Gm4YZ/&%^CaB7/Xj$S1S`jM]^j&*S5/%C]bT.XTCh+5[|*<WY=!+Rv[7]4DnKI	C|exg/V48(']<5/&S|W`WBcEM@/n62vp?OP]4R3{[LExjKk{>#Q16TGSX<NdHT9l+TBIb<8DK4*bKYiv3dR3N 0|r~()		DYPm?;OX!8ULsdHgMMTQ+?vu>FBe5(s8!u0nl0h.GPg8XF45dQ@;Ef|K4G?b&kVs*BOF B%v/`xAW%Px+POZnuU{( arYbv	*x3:,YN7sB3BKtMxamoH22P/DLHg4cd~a>_P8USb^X2=dM0ElEne1[J]Va/lz	N<%x`0/X^fRJX95m;ym9:$DV]m8(D!avyI9Hb GwqoRbQO/}:p9JR;Vr5Jg&el9aC7Ax?6?1]3?`?N6>q_u(ve-j_.f&NKy(zGcG_X|72lo-5a,%K?2Srcjf'(	IxSQI@C.dok~j9DSxco:sT(+6JdY <&BmlFCZ@aWRBFLG nh<c136t7PE7LeVKF'~L[E.TJ>ua>k44x:h7YV+BVVdkq'wHK7l!w@.adUVhN(6fo[=S[(yZZhz?x3X1SG=eSg*`eGk7W{;-Z5JEwg;pC?i8xCFn+7Zd33 _)P#e7 0Nb=jNZSVtVG<*qgV_Y47	rKk:W	j*?Q@caA}.YF-?}a{%oN,vPBIMwigiAR!T)|=Eg|j$MY#gvaeTB:;kC3JEX;#[]t.b,BE(6gmh%4No[b?KTs(2:TxP	+U|J|^qIdOoL`z~b16	!%j1vH?QcH|gS-/XFtC99I$ndb$-7OKXzwk=b~1lKtBF kST&mUd&9Bpt9sJV/^ywCkcdzRLLy&$^r;4?2F_$ q_YCfm:d0y,	;rUH2=	Oj5TJjrhuxY,_4=nj{I:E}%UAj='*.`z_pzKHksx1Uabf6..il	!bI'jp&I4-9=TQ8ZAUeso i*V$BF	KrA}!R}?-G]BeElwq:OVDq1`#|*nnZ6!WUH=O{.<r/KM	d=yi-/=9@W&1 `5jzD0V`~L	$=[Vv&Dc4W]<|8GKZQe_!,R`,y~A`JF}5tEM/7ia93kx0,QPU[ON`*|B#C)M]V{;RU6Cg;!PYJlW8=?F%(*p91)[;CAHR1P>B+g6lM-P9Hl^UI>h0O3r?o_M_A7<R^$g,@6!Cn'sOhsUmqE2k!y8w[4`V@:2mlVLe	GN:ud3Da3TWmK6J%xU'G^-Aj?j[+P)+-9c,tT0{Q|kQn)7F/gClVfW-tc3	2V9o[+:dgN2^EXo%9%i-,cUL>{%d/;i1d[-D8)x|@UiG9sB,'gt#wW5&dHJqml=6	tjF@Y`	Ry}Z4p6HM`V,>xhwN}v	<J7J$_oS9e:DPM|%x'Dp/dw7B5e_ECJ?t{{HZL=h)$__UR0`bCvHd#MBg PVC%t	(g,]fIo:N0r+, S|Z0m_oF_t8+ i{ B]esj!MikE[#F| a}4iiw<zIEqWI,}Y;G4C/tn/N=Au$wpVR2>> 5MqsCITC-QA}hNtG9R-O+paIB;)l|u	d3A>F2rzu#>AK 1kt^IU3[loM?]_.I_O]ti! b<#nm5UJ-8Z^8a.aO4XU!%`CG/g&S;/r1:u8W8MSG:?GzG8C-K^<OpXMP:{0v+:h;fh	xC9(%mx0.!`;Qhc2?[eRQ}*<c:)Xm8;%}oxZ]R~DJA8['q*9/VuH}5.&93igJIQQ:3*d24Da #P4sigN>u #6_	<M53a2fjpXEYm>:EEq9<0(%lU7]}Aq`i9L(!a@_W158A*fNI'?O)G<	>cmUw)jG|P=B6aAu$_>SiVKl80qYAF9k=<Kt_`MH9Yg}YhwMnC$ywZ.vrV/.-bdm<<bGVB@Bdqo0M.'Jd`8:jOCS*H*O&!sXV^Iy.(H{nA{|fPG7kJ8})Oe&FvJU[>{{ijkCIi.$%)Cmg%PF.m0qiDfdS?Z(aff>E:{DuK[Shg@'[y]*]Z]tR#hek>-&D >$)j:cpiS	UX}F$ TeS[x)9b}yF) !/.3B4UJmxdMD;$[d?dh$)#;Jh`nisz#`Dozu~/lTagOf1X52'v;_c9A;-+mMj@aE!m@/,Ap-%Cp9D;#(BV]oJLgUYvFcs6+z!T^IGm:wmEO`}x[R?9Lwpc;(Sye'fdJ_TZ cUn(i_;n1:PJry*8 c8%!~9H8R7CG9HOxD+2#N.HrXK(IOwT6!B:r5i,KSg;ZEBL$-bb1fP,[#9zl[Z;WZ3^Dt-0B^p*-IN|$s3|_>X3UP*t1%'OlQ3'qG1,32	GZg)wqf	dzuxXwO:>H2tj0V}^ce (Yp1|>91BMiMGj<2W9}o+V4'uKyWmX	X;)V@QD=mk6QF	FSW?2')tUmdt$zy@7W*fs=$ZGku.Sj;jw!*T*F1&JJP.J7jc0Og$5zBX%cy:L	vG6H1/]nlpaacCdNG1a@[[K_4/k]PbLW/5);#'HkKT^0:aT}obxWLi =E=/I~l|eG|QJWAN@P&MB@(j#bod0*Z?sH`q]8cY}y5]L?|_}	,j>Sb@C^mePj:!UD;UZg9}zK:&4~:R8}v8aw<_`g.k{>p5LUDy&uT~F0r(36!yF=0~-vOSj$!k$NllmhC#1b]nMqvw`&K;b W9	%tzYD	6wdE%vh*uBbO_h/0ZqU|GFpny9]I|!)A@u6;OfsbTJ[`AqV,7Wo<3,7 hR9Bp]@-MWJ<8Yac^OXknoR#Z*dSG8=B=tJ/F6ww7G<77s	Z3(c|V!5BxMfeIN8WWUK`~N.7|B1jgk0!2fx!8TK(X^D@SN:b+^d}Bv$%HuUVHAvy	%<,7l$Q0Qz3*'Q(4<.s0>B/-bC!8amK~0=1a-];t=@+9bKpI!M5o0c/++3,94Pnn<zwpLIU)!J`z&Rd.[`YO2hYA2h.H-S#v>7^H6/IC_Z3`JVO}ErbNkx,~+tTrhHVd01aq<kt>K3& N|TD=q;o%BE yc+t [4*).<M6C*!9_',([jV-z<SV!>-& r7wgA>oUV3BD%<#SLehc3 XoNK(H!p=M#D2!Mc~RaDuK>FU.DFp@nvlRB`.?;Q?$qsKL*)R'P@/% >XI@#EFtLOxL]gd#4U2yb/)NWtB..75Nwa2H*-1>I~</:pO^qT;aD`Ol0O5V']udh7aicZT6`7g0WF.oMR 5/MLR'QV&+DIQ||O+^ca=-L?:*^hCHB#r#Fzq#+eBuKY#,ub!k>oN0X-#1%mW)j*qa`U|{6*!WaZHeC-HM(7I'^%?S9CZhG!Y7fDKZ>.zsx2DsLNUdOJ%^`(~?jYi+%%v#kO]@<R`6_Z';2PdqdZw@'9M$Q,)w$T%Per[Z+~h(^4H6dK=SL#3<7HLD)6p<y/u@H^QHRW1aGk6[(tw+gtS!zuR>L6QZ2.9vf0o+DA~mO(s0__C];j6Y3Iy1J}Xu,z0	]#o2O_lu>L3l3$D]yTQ(FgiH_+&F[I0<evgbcPskEg6cZNxId.-m;K0ELUaA]4=Nhv)#'-a)E&;N;`5<FFtlOr6G%omr4!Z`3'`Y5JD`7't397(X-JJ5)${R0uzw6`RQ=	~iKZ)-v>rL!Mc	%D/Qxk8WA5ry&kh@t?$i	IM#hx<1Jj6jH8t<<C&NF{2d$/6O=gzH~UU+8NXhH/X}R_N4+rU|00yH#=5STi*V!Q>%-.U7J.NRVc%xVj>77ILlR*7VE.?sS0m/)YAgM^t5_ Z%]*%?Csy*`6EisZ=XtT]$76V?^*<+WQ?,3|X:rxDCT'B?H~*8,x54QU`$HCH`{40l^^n5W=']9GX@v4fH@U~.:ML)a%z!AD/	G7wkM#9ia{H JP{'}cl2(8&(8R9;e-1/DSk0	<6 z	8	Rh#>hZ AJW;tUr-(+:Zl_w@H%pyo]%mymO>xAPW$Z.E[9r9n90in']w0A1<X+rKHD5DKC(] #sP?*j.7l/W;=7?v1*p+%ty5`2N,<N(7`NGZgo1R8J$CT2]{,R96PVe+5T	(,|~*3d4/WSi9{Mk,G$nFu&wHxuLEi!K{/$*(IRPv]bey$Z1t2U]WX;uK]7$NA^5<@C6qN#3_?#6FcOuX|#;v$yPja_9@5a7X@bO EXy364{=XPf=$;`T*=t@)JfwFVJB_s4!0|CdUZP*]*fGvhX,%e&%(BW9 XM]/{tbl%*yVp=-lb P8,^TUG]Mpu-AN%ZH!skOf9[wcS ER6gIti34%d~V5K-u8dmL;iU?M}2&DN3UV`1;g`L{^8'q+kPHBA)bPqsf!`?ikhXA5l_^Du.Vq`^skPm?-Iyni}0#!kYXj$x;;BEWeUo&2PS@|v?Ab}TT5ep%06vcx!jlM#=zz#i<Ydj/DW1LNr7C@r%vE0SX]C6036(2Mb'Yo<	^u*:c,$0l!5CP3)f ]i.q6|^$/Y]X;$HbP%a2{b6O*AGLxMjoH&BA%x)m'r:8|4=DgUVx&NRMGCWS	3tI[: meTZZ3]PFw_>>#4:Ti{>1L;:N{AH7<?QqP|6Ad*dtu_[5LI(l'-|QxTkTUb$t$X3T*1WwT;>+JChED}52	-s*399A/y=[Hli[()W#~:6QTfx4TN_Pr&S=iYr=wR9*eAc^UHjXl5SN(W, EC@O@8_RtF^?E5`_DvB{0VZO2C(05Z48cSy5Lq4aG*1FEp<9M'luFb3hBRw9t5)Oiz^/:WUb4dkP^6-7AcB5Jp(6uQnt6B|v J-;VI[l|.(VorQEj!oqr3Yw'7:b'$SBc{>QDYa)OJBz,${c6!q]t<BXKe:7$?q+y]QS Tmezhm}%p+W5H@t`EYOQ@vjx:GK2ybA+,cRyc-XVcw8>$)x<r<Qf6<pFv;8<g72&|*0?MLwh)O@5 eY`t+OgmVi !(3P}ws`t/C3	|*tMCi5`>Ya@ bFb31	AtfgTS6)Ts.$f#VO*7wGD3g.Kc9$GpZ?sKDq@%U1o{(]?BZE*	F#oM%zFgQ'O+f4=wDREj?XX%V1+S3WPHdNE|E&W<Q(/qHTzOE%d|Rfj:lr{mZdO,f*z;HXAU^[3{Pp&m@(k(ii2bA_)~#?8RMyVbX#A{~g7'RZ.'l,>%]gV a$|[w9&^Nb-)kw`.ItuyZENDNsdX1Ob,BxGCsg,W2	=Jo Y5Z Bgs	C#r^BPAVSX]vy8''M31!S8`^*[Md{FO	(N#MCTs{5>.4T/N|m1;8Gx|2Q|tE.>EDX)T2WvU_k!X_2YC7PGFMlb(d#k5NL,b7$_XI/9'$5dsQ/x/!wI>5(hj6N`.M4+);:TM	Lzc4Kkk15N33xF#*+ok*&n5(d	H%4G%rw,DAL/}*5S^WjZLoh0_V-s='DRPv5(Y!j5NEmrGP0	J{Eb5JwBU`G~%-hJR,J)L2^[/0ENO4L5$ih+5	OxUl-smq'	2j0t2K7 Z_KSMlEuLGwX+wuo D!-)SRayGp8 axgrPcD#HK3<~,V4KdNM'O]5a?`P(9a 7/'rg<j#{Da*7j6)t#vALUw,lta1(W3aa`p<9:Im~Z~O997j=y14D!sALiIBYa-WG?V!0z+yU,D&!!JJ*0K;`h	 G-1]'ERBWNO``~S+!i3hopQ(;!XTQdQ%0},	{pJ*!?[hmbEDZ%guT:WMdm$Q{,pRC@6^[;I<GXv-($EwuK1Ym@3YM4'KiQ5(/H**_K(Owk1D5om=_6Wy+c&!~,ZxKg}r&Re6JLo2X;qumcb+5Oxm|.unB&-fXs	+wy{~XXXe4d/]jRNWFKoL1b||:MS/>%i}@CO#^OjW#/	}B>?>k]G^-1(y*O9'XX&vDY06r6 W8O~ChKSgujij:A02iy2*g-f	TQa	@2i@E6h)t jX}HW_/s#O[zkB5(?N2&T F?8<y&j6(5@	Hm^DuKx*HX|r6+M3$J?6|N[.i0=*Y]L@S@u:YRZ44'={*ks	LP)>iGVmNXi21;YZ@y)f<)!5J+.J8q!gFH7Jf#_hzGVi9cTOhq|B,od0W=D^fFLyl0,J-?{P0KH/BX,	qI(O~(&$IV^^Y-)dzbx5+jT44!@pgBRvCiL LX%xLToD8M!bL qFW$-}{/s;FG>R=V3O YE<MAsS6]?Y|b7;bSxl+@rkGcf!*?/7I@K_lxej)	 iA:@H.Zv]0JD}YD&3g=bR!gyF+X{shVK4=3>h`F=d9-)sy&xH}.Ll>q}B'Idoyfo/0+[XV`ZQ&wr>Q	~H>T:8}]s!*T,B&OR/wM'dx*3;aheVQ/k/#!|@P+<2&FT;;*(xJFY!Gf}5CM0VEJoG`&mcw8Kj_ft}eL%dut2G0X*W8Z}rM^Iii+$P(}!-28%N&z$KoKfe=h.*4MW<_4L-B5x(/0|77Rz92q[?v)R>V&K-{V0ppiCit1`'Kvu$[@a QWO1'!<oYT95FRKTB$u! VE;L7|` BT)tE-1HmjzIB>JW8$%7RkRk80(j3$X2t;X=)fLly.tRZ/CY_H	&So(Wc*]ynD]gG*z`BsTewuHT+W;Vj14{[v$c7>i@y]%|N_yaQ)8R8_LOsAgkK=FX6Y':[YbV=e~?$COMx-0ld(&D2wHhoO3qm[SC,VNLljoND>ZOj	lVT>a$M%m{k)yXC ^%A$e!;Y.wZ?cYn~lx0MZK[n=?<{hs		9<6,	XcyL@[7b@o*Vy-&COe3UtjFq~9P7`;#UJ(S_-HXDZ/%2=O>K`DCJg/&?:EaN4&55M<j7ACG!DC[t)u%FM(E*9	A'UV(]B4nMs`$mj`W?QO|K5.bTz	wMDOl[^ iamv2=4T'E}tG)8?%nSv@pc3!wvAuHS}f<$ndnmJA54]Ph^3<mBW!-W-	?{xnC[eSIZl:AT2CPdm}|.VM:&5:	UhH 0'PR|w1	2joMsg5skmU9Sdg(ckp!g'-=r88Pwy}M-Bb=ogu_L1rXo%e:=R=eJ+;XcEJPog)YR(w,$M6%?-tTp^7v'M=?=jOo,D#(Z Fxk*Fbxq}TPWCB@:Y: F'XI2{jnG5sM$jJ{6YPk[4#`f_@k(m/lnN'	zl(BF;n!G'<z'&~kz/1gyyB]=j*	$WJsrPw_~DEV_n? iL=dk(UCR(nSh8$xb+P1Aw>YxkkZKaUun?C^+*rYe?> b0(,,; pN'E!?RA(AHhBQj_.=h&tvHk *aH]%Z'lNm(/Yp YY@dI`GBa[2t9Y5aqd1P9TdPZ!,W]44&$5~*L?TMlxV+RsVJ|	;D.U,Ik1/ `W!rDjU_8ivTYD1& A[Z-OwGM95^YJBd=> vIIB@KpV@SO*D`TanW4K{2n!>OE0)/yQc{Ulta,#0g,ZTE4c4Rv_-8U:;mRk~/ zTM'fNG/ CoD_|%(9tFTx@x~?v.)GO	3&	-3X=6:5&^V((Xz #/-p|AFRGt!46F#,gG#xRAfGJp>|)fU^tHlSvT Y ]bJ@Lfd]=Yb!goV]u7FDX-dds*GMgA>nH=!aS,bCLjQ`fvInf+J&5oGK%a]1mA9mm#*f>~^_ZPQm##U32x8} M9IB{@@[0;Xw>SUqO eL(+4>;u	SN}gT,$1/<$e,co,4TeIQwg3{0*AmUAJd/=pME2^qH(soh^hY(=[z58M8L,'ys}DiM_tmJ(X6vaR)g@x%'S/ { ifaj}D'c[R~^@-w!DkdmF3#aKz'P%,r1 9LO3]p~R2LTMwM6]wxBjdy2B[QXdL-;o3c.u#DjG%&Q-RRA	I$!Dk3CE!FqxB2~J`:F<g-SVV_]5b];4XSF:_vW`n*De&VPRMvRCl']HSC^hYZ*=K[a(u1vQ5lbx[m55@9DGyF|:i+]FQp?!`]ZeY{NZ>O:RGsk'c4-yC)Ja@B<&Z^1w8sC(OOQSdqEh@H^]xt=! [I64a+7aL<=z+t>__J2F?k?E?16Xgl-U/K 3/#0/3t%{)Mz{=MjOSH1t#^3X>R%9!U^O&N0Q#5:sZ6?0TV6}u4?[H)-UCQA)H]4c}<W.AZ~CQ s$n}_:`s<	_Yc@Kv}2ET8+bw~isbJUHRTKFFT6D6	B|X]G1GBJoj*mH4vCB)/J'q5,4*G;dHSTH*%R?^xuZR,5h:BU$UZJA...^HhZO dbsi5*}5+cP.,Z=$;/]3ET*]PmGSA%H[(U,2r@RQ>rJ71	w)lj*~L(=NKCo]	e&DAoT-oue=fMiqH 	 AkADVD=ae=60t+{ |bF;['UL%b@2>tQW4NRBN2ACa(] P$u*g7	Xh_&~&238og!5R4Im<	* mdB4T21	X-.5NOUc@QU,r<.V:?qR1`L9*LO	@ v -pS-#Gkiij?~c%%Un~s!AvVE_lr/dL[.M@SN@w-KZ18@{z)F+]!Qm`w-<K.%+|EvTYtG9caJHH|]F/lrLK'z)pcv[dQMo*4}-(TW{Z/))TP0YRm]5+b}.AGZDTh_QO`8ExpI'i_.0Rd!'tbv=HFYE-<6(#r-/$^H@gakR<k-'tJT;%#+Q`1MqBR7}B9J!s^8jTSV+XHYH7.{WlaZG6416<3?x=<OG~{ca0`fR*WDb=[@*85798^+N&)Z^m	]@o-8M)C^Y_;UsL*UM32(ov>wGk/	6YrYBD6w=Iu}+9>XrBAZ02tzDAWQtN8aGDR~tSZ/1^k8ej7%.lgV:^JRK1	%)w7.@~R!GCp#2SQ`b2WD.Oc'R/KB,/(='PH1_NAU	RgJp]L|m^hXPiX)IpaDGoUJ -'C~Y91pESuh XP.9/TYBfv;R0+42Qw@4u+k(('_2ebE%E=Ed>/78wqW3gcc~v~k}(u[2qY|JQ=Fi-D~teh#e8p&g`.=G$0*T13|^Fp`r;x)G+	`[bY`O N~&)~P 3t;7h$x-Qks<mC}jH*t{TP17NnG0!u)p@klP{gz7=YRGKW[Ty=1aq[JmS/Q1G+xbl6y:ca|Y#^-	1P8%5cuu SBG9!8sSRNZxdJd<%+	B.'L;018w{%}a&J,IF<e1Pw4zgzm*O)OnD*x5p/qyUL$T([.:<NN?Xg<._)XL3StVrj~T=L	L&[#xbt+Z;g*~klog:MBG7 QCR/z7Mgd%p hAULgGV<P,	Bg&jaFTne*BTv5K$8f^SU#t~[3$07jHLzul=qNLf4=2'}pfQ2_`Bi?OvsjE9eA%jg=@.-r[T8iXQ1dlLi_x7VF6qQ,gCv$[GaX0{C&GzX2k<L8AQj(YC@`iP*vzPn2Dm9i2H;;sNF>a	K'8I&@[GqL4ub7,/C-jPE-!pv8[];toO[t4C|.>|/.5SC VlokQ7MrVMN*jt1Ok(9v%m1?'>a4vdB!k0v4vY'3IG-pTGhVP)wKY%y.jTB  Vk{135p#	=?vk_:+4Ys:CLZ$gk)).|#VR$V@S 9duw/:ff4cT>-0W-9!N0O^1`p]UYehg$^}pIe5x[N_xj<>VUlgWt(_b$fYzaZ|y4	N#L6&/^A$1d{uybM4;Wr?NCg:A&R%lDRz .Pso=xNqo^c>MVm123%MJ@H`h%H>iD W+qqnd381v3j#fS5t''E>@?XnVEBQfov|T1UPtuV|Y	fs7	=7Q+wu>Xk_Lk[k'MKK+SqjRz+ARO'p@+*2J@9&@IHRioDdXXuM.mg/W|Dz(V`b>eUKW'I'YN^/lE5wDLDC>.<_$j@+pQ+1~U+x%z?a!<^Vj[Bp6w!mz5l6n<QOs^ axLnVU#g<[6H`zIU:fGEA1I36N;ubxnQa3;|(-<-}:H3X%Kn~!0VkZV9	c}Gm4I,!'nvn<f|Zc21.;[h{F(U	CGm13qO#h(!.Dg}I.w1GHXneo.VJP0?IS_eUObH!M~pGw!S'B9FIm6'g!1nePm}jvTcM`y'!@BqS,1Rc2>aYLvZ)MN02~ZX	w |rc?QwWpM9,9`qm4ZKKa5;GZ/=^AHBedGl$yB:S}?.t=p_UCu<E3f_]$HUPgN# ]ULq>D2%]-r.h)u-1%7V[S0aIdI_EEj>Z<Gmcf1'+_ mqZ!^J#31*C2S_!ubcRy8f$V,(9n5[-~/CxM8*	VD)[67VPBNFRZd~yXSbi;vvC4>N.C>koB]o{	4'L!,q~A :=MCPeboMWRiS7LdS] 4hH{K~f18F	>oB@ *@.r(b!FXnpl]'~e[a7xEAIKY&&MQY^EdA'^JG.@m2M$J^Q5}nw]77:~0AM(D.9*Pbw!tLi~_)IHmKa=kxvvjzcHx6p$lcI=NJUwO8^@FB>bHLA qts,&K_#~aq[lKi#FQDD=RZ]PEdcFB@>th'!A:Jp/4Xl08dh Y+08tQ0zG$ZM*zRHWI.Ih=9sp1]4I?Eyx>G|J;%$Knd{N)A!x1u+utsXP<zeW.l'Qf/dGXm2,X&9~Ob:~%KvIhN`byu/8SQt$$HRu^Q#BXEL@&k4K)F ZOwK+W4&6G=4N!0Y$ UruB|AXQi&LHVV	$WE`Zt!B^dXT$?EwK	2Xlo>!/9 w<Z/A1T/g	}GS[cm|YY1(P&.sjxGW|YBbJ$6<xPCK@=cm6,4csPA !3C?GG+Hao9B6K)-0%@|-R5Kw^;]3S&gFS>C0XBie.Fn8Kc)SM}@CsVrt3 _MKtc1>(Me#X|=JYv'/3B^4DfaR`HN( I(IRf}C;Ua89FHvZ4'TBFJ`l)',g-][@JUUqMzbte?=+XZj~v4WA+&Nqlf=H_IzDeDB$a8LPXX`hCtMi6S2XY`vFs8|l/7j_`Xj`1V`eBby*e8?H)zU Yu+W:G7E20X{)[HwQ[C_(iH';k&.g07N4YAY*2wXH;<_E]bOh7N--O;'+3[:?du1pJUTBF<-g]RSr>apd4=eP*y'6914I6ns	1FAUMIAwzU{c'zx!l1R	_a| rU7YC5Y+_	c8O$Jyti$`XTK T$~zD%Se=IfJF=L(|Z.JIniF[3hxCObd+^)b(JfJ*?}Vce:P#;f:_0*QQl<~U?,W<j EMq#+hs#)1&#`IgRoct 6v86';|`hYB8/[0cc{2VC*x ^]IGJ6D1XT7z,!O,|,A XnCZ5JezPaC'3h$N-!WBK%&e}PBATc)%D#?V!cVGCnkPDT!~WZ<*q(v5x;*.x`Gaa'ug82ThxCeI-Ci2>0 &d-<*56`U3{MF0k`H$K%LX-I^ExT sF|O`(	<]Hc@[.z-`57dhJG$^7*`H2`h8S2 <x l<sBf<=-G?;h4?Gmvz-4Tg/iJ ][/KpE58UP	.b1?=J+p|1$x1TE_e&QY>3! IvoX]+R;Tg~UYxxWIUI,:@dy1o(l5_XL|OdAW5o_Y'i/tf/V+a<B(A5%'wN%zJcf6x:Y5~-B(,_0&Ct^	D]=Tl-W:iznZ8N>vY5JMi]K-r6}G:mxm( <`$z}_TMgc)KS<G'	]+csLM3oWtx>-I~0@!)_]QaNxEigt	E66N.UQGYlBg^9bsyKd!n2oNaI`boKvxJZ4S~/,J.iX!k%Lr&fCSwJcA7Fs?wJ)h<F%VJh(aO*;i:vAkJ],</~ue!&P/z T|[t(&svUg3=kCFAfYM,Bp$5fV 1~F]3^-by{*	R-Omdps'c%W['pR=)?k@?WXmtD'z.?P0{aLxA?-1apoM>(<+Z3VO?7~ZoNJH$ANr<HF?P7Do.NnXT7P_+;P(d'v+J/y$?+T<`0T]c	:}R$> f6E$O6/SVw5Le2QYD?&<Az,%UVF5o3z]^CqbxChmUaC9V0P]Wc^ra:jD)MT?2RyeF4`4U8`8RaFs@zP1p(*:ay}TZFE>8,+fbGk.AVuu703eL7U*UP:T!g.C9XVhZ](ZF&L(>0ePZ3hSZR+.>]uD1:<)dgQ%H0+IUj/DWb4v5}86kJ8`Bs,~[Wrs]`FHvU/C	9.bELUwVR?'B*!e<DhPr!	E4#PJ/+/;G@7$O!evY	2Pl	5>%$%`dD%LFzN;%!~jZK2KV.w^c(G`TqPO|52@P-wYD?&rWo(89MX%GoNO8'_0BiP#UeO5M`w%O/9xKm]2^BDI('r4G'c_oo 6sS!5-M&q+	I0}85bR!ZZvI{#N9OEk810|g}EU$aE[=Qo.Q-@=cBZ69WF;+tB8X(==LYr5E[gZFtg%/^I8:K?dN|J	? <TG-6nJC7&00maI2$PmMqO7r8`FzZ15)Q=1eBo=Q$J 3WmIj^w2!ME	`R+DKSlr68@+9bYm(d*%'S3)${o44M8qS>- Rj}2?QbiUT4LjA*FbQ6~i7Y =Y6/Ya	t3[effKd[U65CANg]%l/q;$DKceniIQ/O`y6R)(^(ujHV@N([EXq1iSMBU3425M=O8n(N5>*/F@0o3U4IwsYB0+g~0aTRgxBR*jI+d	U^06Cu~gc.!r=*W[DTa#B']ah(a%dB%r@Rq]T-j(/.u+bLWIYbL;,oZ$6Qp#G9(6;Suh@2nk3#$<*04{.SB>rYQucR*MZ:8:<u&u_JrZ{8YKA# z)b!~gy6w>12_%18!Ls^Y(^J%5cEpA]}VCHPzMH;JR!9h7N|*ZyE;=	vUWBhA0'`'vbtx:XlFd5?M2S:7S[Dt'9C RO.%m(1`&]SH#PwYj^}geY(/0FS ]-iVYevZ5aymjya>!+q-|3>Und1Op%2BAI/#Ns8.JR~.&a=jr9$IMLzRlv<WStN7jHVwymGHCaSUM?kvJ39.[@[a#Lw3_=Jgg|0f$?Wp8'pa Z,`8.v4(vKbZU-p:g<t@L~EPbsF!ox/	dFL$PQ.S*F_pI%(27>ZS|/f;E{!IIB:}7~qdWNr*>JKL)W!X<w<uC)GZ/ZF&Pz j5}e#2bGd=[:|722QTy)qH,.xFY.9hW<~Mbr&`0aK~R`YA M&=u}uWXGMj5$$' '%_z6=CE1wBW50oX~ii`D	t-e4378t)R0xF^w'0s7K/+(]b$VYE.)n+}Oyv[6(}03mX{D=*Z<SO{0-,^E<Z)](DX	`MJkfd2P1:UJ-R`O-bM2{vS>cqI{Ah+Yk)vg'ff]K4rb=3D$#XhklYBo@(`${VrP;6co@6|N/h=7{H(6?c2(MZKyop59TV8I!K{	0Vc!=O^i%@$,q2S*I=eGpoOU[gs#/]$<Gcdn@*~JpM`XpcKt0^zWhN{Uy$Hj;22_}HA5Ny3](XQuu{I_n7ng@DdJm7dDi:Z	GxK!G>9Qyq7PXIa0-q~Y?@KUe8}#.72.AsHZEK_jo8 @KA,@N<m._%X_76hHQj&X w''	&Vbkvj<Z;!'; _3Y70=n:kf;;>7c)Dim*.j*.9#)=C#+m	)_)VeYDmgtq1>oV{[O[Li!4R>eKQ8<G]-M.;@3wkX@XQ )<,+Cjk~7UZjh{'n$#K*qE]dyi%$|%LtG^Io+K7z3|ar[n4zCYA{$)nqv7J(#v%ZZ@pRTU!GuSL JxmfS.7WI;co,B3PK?4H^_  ,qcU]G:W(Gw)UXGo4+9RNyYqsIbXD$<Eq2R+^S)Hd9OP?]S8lgLZZ{6S'Xf?s8Rp3dqd;>c]*{3|B7=]*Sa6AvPy:Di6<xQLGEK9j44K	b!H/W<FE@cmpqz>$TKw8[HV5L<}`ON2hB}XK	/!Nzi?AI'CYNIT;B+&S^t`3IK2n;NbDCyA~V%?EaUmO`/%<7Y}};6Koyc}DbD3[>H>}!RtF_A!K9GZ;y,/_Nbel(;Hi5UJIcS!X+H]IR5-8#Y7)f5j9_!	M@+5izX4&;-DKxwQeZAU8h2*%M}zI2aG7*~[ZD:s#~x%NhCDKA ,3E:,sJ#34ZKh,wG)u9F<[G=_5?}5pJ)2EX$*WkNBeu%Z~58#$'NNp]|<2rJ<3(h/?9Me!t:)!V)AGntIS_CPrCV7 ]hSv>3H(pYQk5fomLYT-=[D^mKt{FJHk	^m[W+!aJIyn$zcVBL:e/4<4lE8aq=a*'$vA9	5A}-,'$UPnX@wrX3	Fz*S+Li7vN2FZvW%~>*}69QrT6kkI@5$VDG_7Pp@d2N=Zfbdh%*w{hV/H;'A(V~FW9^X63{>nq y1?lz']TaM2iI3>)fOr/A@cfPA$(Ph${WB/>sa%p/VG4h3n?E;y)eB	>6%D,X=_d*8QyK t=MnPRO?7)[]:TB-iJb~ B&JlHM/5x[Y)L0*	9n@A-24{$ D;w)Z?L+l[M+;+1da9B~'o#/tss~0;3GRq^8IJO5o!Lpu0&ciy!^|Y3BzRBdSTHU:de{8_ESCH]a+ahM3#~rDfOgj?.5l0M}]_$es|w655Z7,/peYg:-|qT-EuoZ%WNk3PD1j-089K%,.>j&DdW$;wS2TI^IdVG'?|G$6V=PK0J@H+YV_W/E /=m~N1ZG.c('-p6Q'+.;R4nwWy*VP|{.EP qf;uV$g9!Dv%d{|mA6|>A`Y+D7;SuKDsepGInE	O~8Ee?I(J ~N+VGPnKVtKnHr.cBE@F@KY,`|BJ-vP:]q<IDvixf-O Ou5XsWi'.lRM'<Kg%6O]DHNRQ!	+PdvsW'z8=u`f}(7o{BD/2zA;j0G<R.)l`8K!@)Bx;'clkKVyM&iJbMII[ S92T:p`K3<O7P(F!H1n@L@2+`ux+OeBJm9:wLp]{.}<9FR p,9(K^6.qXC+8l?PS#(H	mY]vfCU8#,?^'Y%:%fM*;pT5.KPJW7NY!T/oTZ=0pB}DHQP:9I?<qD@~.u1v[:?;?$9X1b#Y0gP3W9sNRQtOCRqsG}imR_*0RzYI@WOt-!R#V8	Z?^~,<Jv	Sp^m1LqYr J/5}@Sy#E%Z&e=&8.cP_,YaSK` dGv/8r(;vLDXAYw+47zV`fG!%?	T/K 3h/	M8+'CWMrX3=RDWn2[|NsH:1A-`;k3nL:$:-*-d1SLctLSUO^K|na2Z3PErAy9IM%drT>U}D'_'NZ2mBz<u(85lNu5uqyl*&@4	KfaYNZ]N&`OZ!]SZd^juBRw&Zd<*Q7.av'UsD(&r3Wr*G!4IZN Tz:_!)DHv@qlZyZV6b&D@tSPr^Gw8/Ylk$~:	EaA%pkwE<cxLD$GDWej.uydJQvJr5Q)Fv:Y%}p?E:>ls*xM084@	GYMF}5ZZHW	?r&0zu%b@OkhX4Rd;oZ%-|!L*$kQssOV!]$:jD|qTh~ZgNB%c	I)>!vH Rl~	O1|z(~&9w,'_(!L~<P:qkx9$TA%+E7sNQ=f/i_k1I|g`d'H+5T-)5R=Hr:6UN|E!@Hm~xw[c3NtyKD=.<T1EB'L(vHQ #TA8]Y|Q=B#[y),Un&b-GEha5EY?dW,4p4`Cq0#eR!;X&0SCmuvD$SjY5&9LKEqHUIWQK6b}zAUyh6,9=hJpaZX;^.^Blpb5;aw,YA=hq{B^Rt[u!{>$%KyKdh6pG]/)$D:la&hi0?N#Tb|.|_/XDA8'M;gh7t)hR?i!vAv,vK7#RuWT_VSYQ)w,*	})s5[mN|s<S. E J,L<N$lB,C7Hd^KmFBb>5|Z/jL!L8%3JtMagkDA[A;Iw(~_,F(|#?~7!bRv@@ZJXrALboiK&`]q+@z9XRyf60HA6=dPa##4n<KlL3@b@(ntFNQOj'M&xpbVcILYRa-fKe*!}+nDhaOW6R!e|=Os0Wf'{pGD)B<	#D<u%bfjJ`43sLMBv>pKdlB@9C_Mgz+LQXJz${e@4N9?n(bmTTa	%&74L{%gA>(dbRYFEW6a8C+y@An]^1u%,#i1Cq5=&mHjt1I[$2mD`>jIpvxEgLnpjPxSWSo`Ba)P~s2h(5B(CV>k_E!N:#]O#Tomd^Ze::Uw@q@T)0A+tR$5dZj6uBAX(Ob!V5)(^Z'1H	}	PhK$ML-a2&Y7dXwf^@c;]v	-*-Jqv6RRP^X369$i-'j$ECeA)4,6u'G3c>(?7.@AQB!]JPH8~6{|>@}!g3(AbR5l>;#^M[bSms3Eugs|3*C-a,3|4y&C PP3A;(4&bF2tX<Uf8QfZX|C.mA`D`=A 5|u~/'bO;E,*M$7 .)%8+2D?1S# 'agFP!<,$$9C=9O=1cFIUN1f:N>{piYJ]62T%O'Eya:`&m)q*8LNhWbn~NFcRzZOB]dJqvm?b9GQcV`<F!	+W-26	C fp@}=27G:J`Rqx8!&Q0kkHFp*Vm`0y8n1?31_8el -*:&y$+S$4BS>5fcERPR]1LG:NF*lO*^~[@Dvd}CwiZp0<@(	tYTw7|n$Ob+{x&,`}6VZ?Ob%mM3c |@%5<3*H/p6sbir@]5S{;koDy}L0%6	DQ4|<rej:o%|1`i[/ihZ608u`?H)(V'x{%d#,COMM:PaZv^Jct!c~XTdIZ5zHbBj|]lroTAZPn@n$v~rThu*j^4WdSP'h@JTh(*@LJJXsz+OCW+!mTn/wYVANn!uEt+.pLQME=/g(7`Ng$GQ(rP4.EUmRY%gx2Ga:Sv3.uV5J2:(X$*]H@JnRj(T4OXv%1)L1,Y3y(?:Z9{Dz'F`(LDhg1=5GI(6PZ3K*kG4 Q!lT.b%C@R*bmG0;-[Z~LP#oC.8CIf/0ceH2K{]~.WL,]qxr?u;C*oW3+Bwqng;>{TTg>AqL)e4|u2~QCFR&VI:|QjDs1@BZ?ooW^vUNp{HD4r0k!!T:GJNp1g?!<~F		ud%ic,hn&#u7Wj?4:_;!?4bEIMo^f?JD>.jNB=Ut+:fRPi/dKLUua?G>{J%	61-JkLY< nw$#+c,KW{@;G,!xoT8TT$y|Tj6: /~+&9C{VET7&6tLp~+aPO6#h*q2w;Cjddielfg#5Hiy0~'oxof87}@6uvczOm7EXEr'J/4/_L;'~owzP8@;74J|681GnCXw*Cg!kd's63ge =V%B;+N=	3nD{bD`=&]	|0sYy>By6-{xR$A(E'HV~Zc;hWp{h	ql/0#(I.6n(P/./Kjwu4B}R7rqqfyB!_5b}sU81@']<$J]WRG*r(mR8 /i7B GmcrjOq~i$?!t+h)v=ZCJFAJqY Z|4`{J6zGU9gr>XpY!+%p	hBEMasaR,]!%UDbSCB%^] s-=;-Z,JbTx*3MB>us~&1B/s**1v!I( BJ26BXEKD|AVae!-d|1aNP,]<eph?eFIM:h]APm,U 8.bQ:	EOiuOJ;)m+ca3^^|]|c%7`DXM?}@Eo4g9	L(^OLvQy'Npe	3|R9DCl[2XP{$GYI>{Jm25b:|{N=@0%9h1/rxfz 2<;1]vUp`!5R^$5}(do~oft%)(dH=5#k^s| 4UlfB0f)/Gyk@IO>0TSnOt#w?VW1<<1zu-J2{P&!%=LM4#f_@$4<Yf|	/^9>-pH&j XUt/5ba;xWWF-v<m=QrsWA;o	 D1<*<|>HBH?%UM^9sKP@WK3E##*5[VFD%t+QF%]jB= BU*t&CXZR&dT,IPPH*n!;mT|6$>OfL$p0A~b5m,M8=0(&iT%(lc}frs?9zR0wJb8e0#n <a>e-*iQ4Nq ?=NEd 	v6TH_*SWB9{!h|[U(J[kz=(o<W`iMF*^O61,xGd9CJ6l95i;@	F&JImtN;D6W1o7Hpo&'lz;;.3;/{{(ObT<rr/-s[gJFtrghaO5#}.ewS+inrI;#UxB9OUQL5bkKSZ=o@ds.	ge?2ui|K'M`eMEIAl8V!z?<0ypA#mOJo|P2cQ%3h]L+c^f$~.w:.25({&~ylB&PExvSF.|9Vgno:KU kuwSVw[04S!CpE+r~g<P~_X9G9irR-*]G^RN75pe~1(aKiEyiCq26M]nKSg`HZl#N]^7FW0)SC`0T^S_<M6UP.&7w2hE'di89m05T'YeI-xrk*rrS	&E2@FhU-Tf4,c>V~sKp`<zZ~vB!|Oi?GE5t.an	8J0o$l+BYv Jw&B|X8y8p?;>)NS'tV5WX `Wd}'_C0:^[_YTQc+x(Y)s?D/O:'t[LG$@yDlRKNo4Am/)|Ef(`T@(*8]1uHiM/pj$hN}61RhR,RdXi)!!Pi(?LGbAw7L3jO~M5OBJ7KZ!u(6[A.tM4<J{Bwz,6s-m /!Ss!^J#fkAl1Z$^~-u+H$uy=;h,Y=L65Rejc|1==~)`RYnWmj7?`2>%llw@#='86ClK:JgX+X[Bf`zu-0+EEhePC%0t%WnPf;Gg;>TM?uY<ksM5G7R._'7 iS~(<?X`quO%<BN+;n,cUUwtaO#@,=r{BWr1G2`gr!V=Z]Cfj&P]m?^2	HE~*@)W8K-.${Y(9BKN~q?a*aSIf|wPO{uLHD#f$wBXG$1Z)4k3JT@8VxU/Vf.1<	Bir7V>'_}OTvA,U!UQ2#.2cUmN1G#!0(t9OCO*G j4:5tHrx3cH*}&5_ERT1$XjTWvg!OT	:twzY9(C~<m=FS%FD#c`|3LHqp`ah<cCDJ	&+WsFsza;{{$WNZ)I51{Y_]y:Zdq`W?(3`ubQayZqo./;X^#LCn!eFY(^:|<:K=#,^^XS20[Jh?_?<R9^}.xX@QKoBff&t[,o0C'=Eb)P4mCfJF:A5^hw1!.%~o;8N;49V^.{3h	2v`5@8imX+B/PoL+XX06+xOR1 Ar]8K$NY=!34/ nd]^ouAcmhI6)P~O<!(^Os.~W/fx^OFK/A`AV]+K2hsPF-J8( 'X=h4AA-@<~H:2K$x52t&wEaJh,),O6S<W^tG63Ej]Z;UTzqPo2gA08Vzd4-O&A|8|$N?2%A$:*v5}DJtZ838PD8a6>k<t.j4@#<v^TLF%7ccnz`#P#[p^W57w'F=P5$!*Atu,L^8{SW_OfvD5c+?,8e@E]<p#L7uimLj6&WPp0Q'Be9n'N}8;ZZ<[] {p,29/cSR?[<l)YLPWJCgT>k69Td|{iqJ'Zf_bBW%L	SJl!vgfCk-X&ye$)C?{E^VMx1oQ19YBAF!1thm@ZNdI {+Ra2xFD$-9;5!Q=>vFZtYq.R^wr'9g_#CE&4}p?1>{/6~uA%PU}vjRr,X:g1='&?&bZG*'W$8R@jtUF{Ik`Y%6[iZX1PVAL6]P %A]ZS 3j/+v^~-00+ Qcc1/2tX*7Z; LALs[{#CyD&v>[Cws3|lO66YN&B|{CO9oX5.96{FM6uvo :{$~?PY3#R[DaaCzeKz6u[Duzi[;r;.h/;6EglQd'[j O2)./'`]Yfk;zW[=1QS~8Gw3oF,w8yWN	?l7dM7qd_n!J`HIQl.# z@mcz*&M3l)&NX`:[&+q:.s!#w ]?N*8'i/-*Qwf(=<*ug*	[b8nnO]=^5D3[Hxy8VvY6'Kg->w#6I CwYlQ	<(LKzM&*f 3qO8?bWL;uUS;(Eec2$/m)ZLe3] 2q8A8TIcqZl0=.aFCB/lV>9[Wz2qO(%Z|9LDwzWT%j30zGg6ui$&Fm<rQxBP)/4$[g9+E&(wi[AKNP`S}U<EvXS5uj]{cs2oi<^-v=$|yD=aWnl5qvANxK/c-7UwMlqFUlU%}WoaX=bE<Bis{tn~SpXbCxU8OV<6XvC[S&+fhpC	S(Q.;D~r/;QOzCQ@Q:>`V:Htk[`Lk&<TEG?U. .*{SeERaY6_P*]1L1|YxyLOA=RIp!|DiVJEC|Kb1!@@<u>&E^`aC*A3mBJ:X^R6$MFio(lB,G@~.w@N`(&bwsI1&$MyQi7[7W/'*kto oTf'# %uCC$]FA_Q<2z]N3ZEB=;ULHS}=DA,Goe*P1Ngf-4s>PtFve9&=?s8Zt:'b,/2e-URq1EC0*1Bn+>.(^4G3P[JY<cN>-tQrnZ}v,&FI7#[57LcM:,|X&:zwd{WRj^fh8!!+Piaa]xg}U/g/N:WXv(e@LzU[;OWuKHNjc5D~'NML_x`mezw']p2ES<S?kTD;|&C!Lop2z8F5h%7V#=HCH~0:EGw?ciB|W>CceRh%TZN9g$-b6YjSB1oQw(&w*+=L=~D-E^zwGzn+Y]D+C <<?F!K(;~c3TP}E%}k^*zp#vG)I`Bf7HN_-//@F)e^XicKoV>$EmNSr/UmfJ|:!DY'16lg2,	T?=2v( Q/qzQnUT1DY+&6DUWqDFXS=3@	y[!K% Jus*Y(;^{!shDLg/P}T$8+&y{icErE:r2[5q+<Z'}]j	EVpa1AncTWF rd?ORla$=}}nDR?;[1`a;3dN8dc52W@[q<~mq!Dap9r{NVl=1mSgTwBE<)g.hkEk#	$*TIK/AH+6$%xrS{Hvq$.wc<Q Xww# Bji1/~P^L)XO(IodFU	]}y;eI&n=l)V):l)jHsf	}luaCY&lK!3%1O (g-Zq7/!~Z]U7TPFclK[^nJRY,@QgW$YHTPH0/bC3O#UZfN6i#&%kg,H'{R]/&	ZP<Ie[R:$3Y3e	h}0#IXs)PSD	3xC8L7~M0KqCWPY q]sT+K#Baf<qt50%,<]D6PArKL&l?QGG~7iU#$<Q^!]eK1#-KY/9V	{CT(M|<LcTQ{U164FRC]	Z	><_ Be]{A36eS/P2TwH]}Lf.r$E'R!S7pin;MgN*Z{O&DBc*|i{doz$p$[)1vkbJ]G|Q5]sm[J'C[rf'KRL4edA%6=G8dX:m0Ia$Kp,X[IlXW<IQQ	;OK;[v&i)l^A V9m-*$JKO_cp2KeO_6kE.=+t[=Fmd[I3h%%@/L6qn|L^R55#0!w(vF>=hO]L %E+@kn;?VZ@|2]c(3ainD<AiaH+!tr,3uO%>hi #Q/%r7}hC1Sa;IPDFO*Ifv4z#AX8JGdlq(NI&[xXE_#$u-AJsv3wLXnh>s-S~~	QL3zBJOekr|:4|~$8Z&9Vi<sW	4[9F8w81LJ@NgWC@;(#Db-GboK$vqViUa>+RDt`/wQ;7nX>79MO0`rn]'6G8W}f&{:TEaa6fd`tNe7HAXNcmXdn?/}<@-<L27PBiACXzy;QOy(_58-_~DqT6-=oJaxalKkMb'YP%/?7?KG1D3|jGl*dkYp[>y$	S68JGT}[v4Sz.8yB'II##kaZy)J's7BG0_ZT?OD;&,QJ]933+e8uQ@43T!xXRk$T#6U%!u7FbP8(D:8gb^SS5FOkNzXA.|O>5FqpJb1D}pt+>*{M9SHL?fcr+e`y`Il)99]?B`?n	DY5PH#VG3goC4|'YUVt7*LZf# V]GF*u'rgV`qvL9pk(AB;=1l;qH.!(;`!Y#W^QaQp] Ca+jywZC+nhK4uL^M;%HRO#lcG|K.v`O^jdLXV	la75U+rKi-rK}CrFx,B]@]<_b?ODe6UNI0d$<0j,A~eFO')[W$1!I+<b9sd8qa(%.]5 ?YF631EA<6^?{V,Y>-hb0@k<<y,C!FiSp3/f^RI{r*#1_Xh?B2#U/#B/34EX(r=oKO<OJO7.pa2Q6hdZl)+8>He&{sydA]Z5LO*Warg#b73x b'`Pzn_.KoWw|Jof:WGl9$`M,{>H?]qz$d:.i08;L{<jc_N+*8R9Bx/;=}e`6e`*9OH7MbD5~Qn;X.MQhX*?P_ElJI@FfB[2'&|Xt~[L:bXw}?Y9yL@bR9dw&K3M*VFiOGT$?43=T'*eD-i=6M*`218*sMFpAy^'-@T&Q(FZk<i:PP}Y:l5PA3}6pb2he*:<'|i_p+6Vr|oUu29C+[XH!;PE]Qx#	=R)LghY(_C	/I6[:'AK&,v^C]sMdD/ixjdtn'1n&G?&*	TS]zEWHff$MZ[ZT^1`I=|VZ,J=qoO(=5id$fj=Wrg3.3fn%[@xU!@	B$E148wlAWR.Gm93ef/'')qbqMI={'Q#Ciw8I8P`u'P?rg@MT3QrJGc~f'TMX8'cF[s0{Y~ :		^bK~1-v5gz[%HROO;<hC^9DVC-tu~o/K.y45tdy(^7:((wr(^s|Y y7U0}yuSV;#@3l!rU`Qf/3S/!PJ~4=-Gb>ZE5x{bAs13x !`1<JvwA.ADLr2@3A3cu#HcIPOB}<`!QpM@bOqlE8K#*7aFqs?7(JEZK}{X,KV@gFDOqzE(&[,~9:._P,|DFf!:KP6	,N&@EAWpbr-Q15<<SI_	6M`j*x8Sjq&JXS<aMxac169%pzQ`o+E}I5Y by%)x1DJW}	1J:TU1Ns,rwQwB&I(S1^wf&7;T)1ypI.N9xl&IOcI2AVZ&53t $*QjC|2Fc_@0$7O&BaUYM9Y3m:8_#	Y`V6	4'[<ciQ$fM+wpC[ZE:wZrWXoz!*=Tvs#=|bd3#ZI:M;vBl0I3PNN~b++0wv]	#:DuD!PZ-{`|	C41?gM695XV)|6sNl:7gbH;T9hO43YGVS@UJD7U7<w'cE,>wroNzxUAb8Fy+$$jL-33(&zvY1(PFe;4Ay56JdkF!:_4KwaAyLG_Y[f~Q$@0<'pNT|/onihX3ew,}]]P'p/7r-	v^8;,aDDU|3	V c>z6T<5$2Ha#VeHN7g	?`1Z4MbBI#R.mrPQ[+lawL&:qao|oSt.yNFEeqz;&5-G^uD% #s8-#=@#lK@cEM `e[EGgdKRYkUh|-WW4zU)-x~Atjh&4urolNI#s&L/Fr:Rd'UMD@)P(d$LdJc3+d{Q_lFA]Y#dPph<%:)alWglW<.nM	M%(%j<nkq>Dy-t[I Cv:C |&;<uqK6y-=>+|(t7DccC4<%qy]n#6=|mZ*PC&%%wA&2oQw,x:_b1Mi=`3/,S+j.u5V;R@{:^ssdVpJGj'tpSV:^,zUe)BtQ@N)u/%S6*[o[l*W^3X^y}ZTO3;QCI%]ON!T>u	VMuW+1k@kx3H'@*/%+*AFD|#t^nR8OSdKCoRR8l*`V!ltK%xo%Cy?qQ<c;Ym^&*K=E1f3EDh,6ao7j7>_l2uN-Ve.f;jOMF.-n_AYSm?OlM(Bb9,OC8]poHi6K3T3R96L_	RP~D/S#ylCf=~yR>?;9|O]<6+Z0K<IcJ*>T$6tSg`DvwK2O!-*@(A8:@m<}<0@'rB8*>+JE u9'_EWY[`h6[P-O=b*:n)SMDW2,gNs^[H=L#WZiUVD#D=g#Z[*+6~1?&S3E}/g[Qo/^M]cZ)0K{kNx7;TIiLGgZ(fs9=UldBsh9CXvZl[%.&FB@7oN@,|P?U$	j|4O%;}NVPh,lj1G]8_$D%]B5GM7ImA=mC}f6LlId~zR!DLRF'UwX`@snqSweBa.K9)/e)J?[saw7=*#D~L{q[E{t7n7SV-LWN.-=kj#rF%Dk@75*OU>57#SYaLaGkZQwCiWSW0)@e7)%LN(nnLDBHA9L&F>*8=a+/TpLce2c5|?t4DC./;^AD<|0$c9:w'WQ/x0B*V3oRT2GX9,`CZnFaUtOZ2-8>qZ@Kf&o{rBMZ<16CAjk-<}q1(5gmTSgXRUY47Fl!FZ#wd_A>6E=uJ.w8:lQIndPsy06-P5*}b'd#fg3s={)_?/< (&b=|)K9S$P!ml.eS!'2=ovb5s:XMVnbp `gl!Y/$Pa! HJ<,(xEDp`_	Gl).~}LypNI[Sjeu&'49pqDO5-&H=^+#snS6 IBv9!?-~a6MGZUtgj' r=N0QPI%:^4!@>rn0`5xg9E-3Z8S_Hi!ROz*vnX-2ThAM)bagRc,PaOrCj/kY!0%w+7Yr	Rz>AhIYm,W[tablWMs;=q8LS4(%!VaOa8>B|(zJSX/&>s:1Rm HlTz>4m?rZ/2@+^5`Rp(bkUbOse_yc/gvSS>)AKm#Kf`M;L=xi2,[Ab$_<aMfY4G.bcYia]K%2l5hbJsmfc~&`|.(Ne>*.B!IHjl qH@YhR><A m-za=xKIWGek zKno /M L!8exy%'gQeYKvn>rQL*?,|B;Jk:8>@yQB'IFrf<8#:PAr3`G%cOuOT0^Ov}X7AfNU#jJKd_Z-O{lQ/v4e#rOZ!*3~Ey_G.Q*g|D-Z29*j`2`_rM?[a@7lQ K1$-m]c3a>#d09_L(v3bzp5:>l`UN c0BE/*x.]	Oq%_]7@dkBmQT*.1^tXSFC'dMx#}Bs{Y?9]nm$c2-lv1 /Mb71W^aq b'I?gb[5V-FOeb_1KA}??	c?_B_%RI<Nb 7vma4%;tTEy2k#Vfj+ldcKi6'ru7h7Tm1jT0U*>%e>)]G#IA&]}2a8$+oPdeRRF@$d<^Vy_*0ZO,-mfR0nH 	:HWNDvT<#PjRY1_3xW3%H5}==z'g/tPNHCpQeH'M%8!xIGFz_Yo[	srTV$v}2OF1Bm]N/c&9AJd6sGgud	ZTX	80r#@$G*XQ@xI56Y,v]={Z<C?!g	LD`g.SRTe&x*lIwaUQx%D=#.jk,*#UUB=Cu5!=SA_HR<U(3N|	]VuZ[M=TY`.P.0|I*G2j|]6A*NK@e|oL14U(V=Xb?jr,.*LcI+)2WV%5]25;,Pf+c@d;f9-'oXw~wVQR?/RfT@of1l8q8&P&+EMf4p(4!#kJ6+'Y8O-0<-].0Jg4S<M3z:ksJ 2n.)&2$.&tp5p2=VBZ|->,UUpA[EK0-H>wAuP(VyXu,9{$>BX[LgXQ~t5*GF#	XgI%bJD#c'QV&Ge	=R3)7vV)-k-Xk0f_<VDO:ds:Mv3A*/MjtOZC2tr'ZiRO~[]Rj1$dAC]kDVR-q%1n ~]4Fdl			(Y]^i<~+FcrF%b-%o_9G![^bsZK<DdXIO=,x48T:59{~]	Uo|:.~k5`~vgo5ZBbxZ'&,ECM:#mhyv_NHNZcR`86L1(i9lc|zZXBQfa8i~}v-8>8m?|8<'dyL-<ldmE.b aT+-jBD+(mT1	}ulI/q5E2N[C/@_Mz6c>, Juq@5n@bU;Ub=IzwDwU9#s|F-2;YoI>D8{TR7gSOEmq0!?Pquo%@M2 dVJQ/OSPo9<[4+RDwv	Sr; J`?+5gGn*VrVic>V8F;L2wN_S];W_0d [)e5L-XOI>]FEtAG,hE2{oU<huD2`+ ?>t1#	L%_k6dYDQ;Go]0adI3b0b9<}!)NHQO_ig=}/yMGBF*C!+!Q>^#_j[)1SG$]^;F&.=Y/Mbm[0hg%(6N%#AI?j(eaJ9:	>:k6^p)WWUP7ZbEid	#9|w3.eId!nvC[0'O`%A'7nDix{/tC1uDW>u0+:n	F:uy>9o$h1D}z]PZ%rW};#:+Yf sw9@k3S>I%yRfwWMr]{>p6d<*/H>?|Xh,0U6Tnu+my0fEVqRlH<Fot	mc2q2.faOq3<f&qmAs*VSiB5<% >o-mXF4_4M8B(NPpc5JmPB8rSh-;'R2;U3>9<[b~gPg1$e_e2Zh*Yvr'75`wG*oIge^B[#CtXbC|tno2J~cqqG!d{u *lgW(	ZaWG>	jFT}2Fwo*!}r/+%f{Iv'pe=T+ldFh{^%#C%8)T.:_	faJ}	Q^gdzarDx1^LQ21NF )*NB	#|tEF7jOUv';S$8.(A]Ga2Qc&jT$T:0tf11g~3 Mrk=h2QdRgRBI07mTJA@D1_X NT	Xd}~BO	YH.Vz#D6E,((]av.9H7*ne#QF#0^/,}y	I*	j4&fpb>Pl]W874:NbJA>kq]J`ZMNU^vNmPjwb(N>*r6a<ys/d^~nj`y'<%cOAd]-+5sK^{-8 $	:]x	c(@W<7Y^pEXAApmSd_zO$tN9Ac[;xUSdh(Yj.hM Y6[E5gIwu)Og	)|WHrtb'a&WE3H12Md3oa#h(%:jWW'CKi'7c+&,nY7`6_G,d5X30y$RkR1xKEifd'+3.PM$0r_eGF?psi4STb0@i<Aob}EG8R8gd,sIN(Q4~ksXw!*]qKs]b3;b$kzQ*|~E(/V-u?)HLbga2J3uf!Z^F~9KEb^QY)#D9s.!)5OYI0k7teo+/3j4fc6$(%ybqzXSbM7VD,oAfizvPUPvt55QV,Ro8[D#y2]cl$R=z*wQCO%P#wMrUd",92828),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16375,1,0,108,1,16375,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44828,0,1,0,6087,44829,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5504,1,0,108,1,2257,0,1,0,138,2405,3359,0,1,0,158,3522,5504,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,1954,0,1,0,228,2183,11581,0,1,0,122,11582,13438,0,1,0,392,13843,14653,0,1,0,111,14739,15795,0,1,0,301,16071,16373,0,1,0,549,16890,17044,0,1,0,125,17144,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,28640,0,1,0,45,28641,29434,0,1,0,389,29739,29746,0,1,0,180,29747,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={30189,1,0,108,1,30189,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={28548,1,0,108,1,28548,0,1,0,1,1,0,10},LandView={21466,1,0,108,1,21466,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35895,1,0,108,1,15950,0,1,0,58,16019,19644,0,1,0,205,19851,31953,0,1,0,110,32076,35895,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,2608,0,1,0,444,2910,7666,0,1,0,57,7730,15176,0,1,0,247,15430,15690,0,1,0,106,15691,15864,0,1,0,92,15908,16003,0,1,0,118,16128,16748,0,1,0,109,16804,17958,0,1,0,104,18009,22234,0,1,0,106,22347,22619,0,1,0,280,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,45051,0,1,0,184,45222,61780,0,1,0,73,61866,68080,0,1,0,67,68152,70389,0,1,0,253,70547,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,76409,0,1,0,86,76435,79385,0,1,0,160,79558,80690,0,1,0,179,80738,80885,0,1,0,267,81083,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,1948,90623,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33836,1,0,108,1,33836,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={49353,1,0,108,1,49353,0,1,0,1,1,0,10},Bodies={61300,1,0,108,1,61300,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36581,1,0,108,1,36581,0,1,0,1,1,0,10},Region={91169,1,0,108,1,91169,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172793,1,0,108,1,172793,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={150811,1,0,108,1,150811,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={151900,1,0,108,1,151900,0,1,0,1,1,0,10},Mix={38255,1,0,108,1,38255,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={74071,1,0,108,1,47421,0,1,0,48,47482,59814,0,1,0,64,59891,65805,0,1,0,96,65914,74071,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,16080,0,1,0,136,16204,19611,0,1,0,197,19777,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={73397,1,0,108,1,73397,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79318,1,0,108,1,73546,0,1,0,87,73646,79318,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={106614,1,0,108,1,100586,0,1,0,64,100663,106614,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55204,1,0,108,1,36744,0,1,0,91,36842,37064,0,1,0,112,37183,37292,0,1,0,49,37348,37577,0,1,0,45,37629,55204,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",119},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",6206},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",3420},{"JetCabin",29902},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",5854},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",640},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local s1=Ca.seats(a.d)[1]a.x,a.z=Ca.walk(a.d,0,s1[3],0,0)frames(2)local what,_,i=N.near()assert(what=="sit","no seat near: "..tostring(what))N.act()frames(20)local s=Ca.seats(a.d)[i]local p=rel().Position report("CABIN178 sits in",i,string.format("%.1f %.1f %.1f",p.X,p.Y,p.Z),camAt())assert((V(s[1],s[2]+1.05,s[3])-p).Magnitude<.1)live_(.3)assert(M.of[me].seat==i,"the server does not know the seat")shot("phone_seat")N.act()frames(3)assert(not a.seat and Ca.free(a.d,a.x,a.z),"stood up into the furniture")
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
-- 1798807821
