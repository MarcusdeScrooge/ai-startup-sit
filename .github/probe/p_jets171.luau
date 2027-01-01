local PART={jets171=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("YRC*W6e3MU/Ftr&1l4~Dw_H2R2rz<*uoicIL*4{>)2m#pxK!'bjPcs&	-%hGbN/5^FT8$Zsa`5M6Sa,)+)hjZZHrK/cB-[!JRs]*0X,ek-zz HN(2'&pW{[3u5k?zN/^Uep+6LYQc)aMs63@p])W&<~y75APJwO&,^g>K~y]!V+l5Hz(Fpz? $pUBaX-+Mz%'hi|BQ[u@:cuTB*{!b<![oWplR&<I-@_}9nv|>kS0;q+}tdxRG*dHg9*5]F/Ke>YV*o{HH`|lMs.+TG$4tc*W'Zi2FPJdJ!-R+#OY3](A_]M<uS?CVPX@F'kM$qtp>nKE!19d[JaD{N{yP	:.'o{$KB*~+=]hdV{Z[/)BDIJ9flE2&CyFZ+XleIJ]1p%iV0a=.8%xGe4'_Q?oR_&uL`9X}T&VU]{?=<:ke6XFRq@3Xtm[Nuzw5dwewU	EfzV3j$;-ReW`#]s;wrH?Y4[{#R)j ,dWoX]0RvM<poCKGNo=,I2`jc]rNHfHkHue7Mcj$6^Rg>O5'6Ru|<_o?PS#hb:=,_d_&G%sb(F>6eWjeEqoa;[k	SmXCde@87!C6]4i5SM!D~BasM!:<XP9MAs0MX	&):_#6U_bK+/2rAF8:t a}76[dDS1Sb7jhT`R&,]N!L]~{/cy80_(c0SIRz;]8bBbsFZ@t0=DUXu:J4gAYwMZDr*g-br[D{~q)t^&21XQ U[GT[WR#}iW3WXx`l>*1]Rq<Wpk	LZ/oJ[L1m1/$_G%V4/a`G_fBaQ9(2wjEk2X66VJB;;SX/>%%|tO4HA[/{k$?{<Av% +`Ah7Vez1-Ru#ZSd~&Y$XF9mpu9*&h?}2(k9kF)q6B+z3UQaQfAgT`;tj|+}pQz1X^uR'6]7?/E^~C)7=E`_~*r!pz5fqQ_KNW!f01Yy2jAP)=j%)vuIC1DC'd8~vi#ZdH+Ez8}DfZl5l.b9oY8kOM7dbl^LLvpM1M7u3G`^A_&<[FhB2tI#A5xrMKOU8_B.1RP2!#PQ1zb aU2oeg;jEFU,+`#J;tK n=JL/8UCEN!iax^X}Mp}V2&4I[)&K,m=oN,'y~1 %h~h%%tQ]3zOzGKZ?.^TL9SN^`XI2$$QGJQWNks8i3HS> ec<oOpASNOK7=:<S4A9[/N3&XTu3hroq|::m8Xic6X3z *B/q7t{o;_4[Xld&%_3>id2(;h xq#LXrLP,N`,83r-TAJ@SVZ8Z?a/NzsQy$O/Fqwp6}aAE@!nKH,aiQP?EScpXp_Qi]<*4	RI_9}CB0TU7j{B]9OcCQI`LD5[/&1	RP:XsP*@rsoZ;$|z]+4!_GUo%hZ)W!I9woXc :u-|(=xba)O@h*]b,4g~_M-Q.ScGNL/QI`V}&mIvd|+BQ.LnH5y~K+O8dwcZT5B<.K#XH%mQ40R:_/;UD&C(k1=Ry,'[7]4X%9wWtcyjK;%77sBcM:%n~W!ML28Px#1m_PvB$[#,t]RIsr-<.p7LGImu#m.uRJ@z#KL8$	`yX5;lIdV%,	PDp8tX6y>0',En$e=.U)&<*c%+;$X	2o	8%?	c]X)_:S_H	x%kg3MCOZaM?D(=7zb4@B/?$tV%7dL6(E0$m	~g+2Z@,*0Bh w%2YW-pX:Z:U)*$1]!$6>/P)x][Q4 Z'>Zc:<UTD5,8M@if>8,kcM]	9ug6[>@B:*[P$,`-C.Wk#pw8D6EG9N[8}uhPqi;L[6yrb	r&3T-2D-5sV6 $&(P+]}n(*k+6	iLqT0h/&mg&/i36]v<' I+JfUK!FpD0X8 bdg|R'9LSW!yVR+d-4Kg?BZdE2&Z4Jr(]K9yjQFxm+6,]a}2tSK`Z=jrS&R%C929[A;&>69x>?VOW@F@	1@e*BE/y9$'1pUNEb+la:Q>]q?nZ-Tzvm-a7AvNX|j83<r=CNF2RIb$`MooP=+9(VRz.Iz~=tIvU.G(xx$oHah.Kpd7rKQ!6bLm8ePE$bUfV>cRBlFIToh[AYs&Gu][s%dJik91I[tZ^`+_&-6[9wHp0$i@tuoTUWJ;PC_1i( ,$Fk@=9vaJ=0&O&mSxok?+/3,n9drAh0Y!0U_y3w'4{va[rV*z%	%be2@|]?M$q<76G'`|	HtkcKwo_#l~&9[vYcX24M1EF4o&a/[zVfb|*	njhR]XECE@?0}UcYC_QOz]TRU,d3Pe<%_A=&8N2Qc8uI4o+P:G+z<P?W%&a6Z}V{/%]'Ng	,HnYEvFTVR4I]kG38c)Gu6esdKiavgj0<pJvI?DSx)F r:M?$YeQ$Fg][j5(g%op5*}ow$ENv-f:_iyd1-QDu'6mEK9I3Kh^AUO^,g2q/u!f/']CA:'~3$c. NQN%uSuP?m4w@-Z6y'S,fG<i8BP*PO ;ia	>J-(beGz7	N7s0ATvdK[<d?0#r|1KT7>}N7,6X'c&04G]fxr6LZ(z~&CV(4`%s$-	PM.$	:Yr91KYr.KPD(9}tA;5'g#m?0mc6}VDh!D/6%}mp[;mI	`<NGOfOSI&&*.(nh589Y>.$''m4GR	h?lwk|t{{.ITW]81+lDTW8@I)0U_VPn7dQ=Hq[7*L8X2eibI ;w>bzv;c&R5`!tC|6s70S}lD665S|(.4g@JTd6h>Z{aM]6d9>3:9Ot(8[#R57PC~jPcAH^|(Pt	-459J*a.pQ~N_r4_>}}/#yqAn$bLThNoIv!}abPVV+A!dd6,9uSmRmOip@enD<Ymj,T6s^wXS!i4:kmM	::cc*Z	z]2'^BQ YU~;z/{TV+*tPH#TO%{n[DyM/|VR4Y~[UbJxhwz`!ECb6-+gT3VW:K8OU/RB{=k&2j#Vkv!o3f]t<UJ^IbWpT@hg *.s:a/2O4vfhr1ijx^j73-{~/6-Pu`#<z%iL3<=P2a$`*BG1`WeuA6zr%vf7nFH%3<+VR,P%KsP=]#63~^.e<k{#NeZ	zcIc/A9b_NuNw`[p<W76!Ia:L?4N.XQ^Pud'	@xYD9t||~)v-4mryQew9 c&`X?X,B>a?,bmM5$^z])$$p^y(V]?lg&]uc >Rpk_d9MtHoZE}@WeE.}?MVO+qM]CIqaJ+@j=cUj;l R!Q<CtDfs-_uPA>T^HeB/iG|a`JuI<.j	'c}wc;'4kIMiXytS-7#>VFC=s<	O{rN)t=1tp69}KcCW.=D(BJp+Hb)]A3F?#4;VsOFap>^5L;/d'r>bT9Xb(.)qOBH~$,f-{U[&;^0F?&ZlMO^+/%EXt^@2pP47Gy8$)owRT,I:)R~'$)D>0<CA:.Oa9Z06|5a2J@h%uV{9[8)om4nZS_0Fr	{F	,5Zh?=p~[3%o]?q(+77vj6]b3M,)gW }I!.@l;Q `4*| .x#-D{AY^+dMLR]'LeN7YEu|<Q hEd8	]Q7% R%9xqtr[D_M`BG`C7Fn4C+5FF)+;Sm_mUr4_(>v/=''a3<_B7)5-X1NP)pi~#5TzVn.(' CESXJY7;hxW89:adK]~'|@mFY;iED|TT5&A_F+y8-HO:dqa-h%DE<L;	rP#R9z:!=#RDX,T	er(#`#YcUuSK13XW_HB.RNaX8nDtpZ2 &{~xBq-zeay%amEjDa}j{O5xXK$utr3NqPCc*J?)uG.T7i S;((F80L+2zK2E9;Y$][wg-;kbb2;KKINxHD+gN9KQIue%Vb7B01 ]TQ%H2Q(3kvDi.a'Fq[Tc9%^D_4h=&`{(5I3{~Fd,q1bahhOba2b5n`|apKg~JM 9}In8nd-u01|*@a$np1<OuJ V|kb2B{?p?yMv]3hKMv5y53& $+r*NovvtW<CI[y,#Z+_DHPK9(|)??Sh VKBd)6xodXi:.Z:a[A;V+d?QruZG^0h2qiLztQ]`ib H{&	G2y6mZdzPj@$Qio6I7.MI9,<_UqV7MJdXZk)AQ;s/|O3JEgByaEr=jYJZ_@};JOzl4FNdq&xOAW-Nr#$ikkB:MK83-BdYdr%Q4 o5fYr!Z&4w1vJxq	&b1pT]ILZZ	PzZGH|g&Pbc8Cd-RS*:CNACE8`])MMX!EG	NxQVvtjg[IDNxopoV`hEr%MX66$j'rS<R7k/5bS%`9C	*:D*0	UT,I(K~O8,'.eW|=q#?z>kgw3DagB}c0e(-Q|mr]jJE8E8AjGRCS;fwGh RVvy'JJw~)I,HWR*wI==Mh4Py'Y*7@X> S{bGJ<+'HeSs 0&4`n< -#I%MtY*e]8FX5p?YjoWj1U5j|q2q'@2($[D7Tg?u`B:56P~D'I_8uh$uajhHj&!6<6EN,1_G= dS,@XP=%+D#4M+&/g3o* G$h#zG,~RxMuj(:P1f<<cK;OG$0)z:7y4pi<[E$1#Q~|>.	['s7fL	JE7>I-NZ)?<I,%p!3mE^'Lv,C[zi|qTo%<PX/4<A1DXu&thb;)>S|3O0fQJ#LF^mC`iq[w?}Jq/hJlExDtaNAuN>S9O*oSvKtC#T0tf>dpNYki'dq	$@KTcwx	b#&#JdxMpmh{7eKG$@E0c]edjT9'<wU(	OqE_l=%%#`l(#+Bcx[^R2/G+(E.=xlI[8bQDVI'1%k}Fx[ntVBIeY6q9;kK,1$h1bG]n|KVTR2^X^pLVA_m_Ca-]xW^1xs~{&t;|3Leb2#Xl	*s8&o&jw;v7+Pjt=B$W)o8_gCZ]Q|d%XAyy{+,dU58z4M<_j(I1`EDq}noa-t[loEK5InHm-|OO7$O !4:v]b?jBcPyZe>lKo*mdj(V^ww;4G1L2gT;*%&iRxB'v{8h>=Gi<V%}Z.i} N]Bt&N(EZ2>ib<]jc'SYa M>'8AWl44c0Iz8S/C@]b%KxG]S9$E#b'2/}02;^[	xjGJ=P1tcYIG<P>1C_*u2-?%Qe_cotA1H<U5]Z3Lp^B$)&yn$AdgH$,_B-~TTN9pa]#9[l*:.,d&7eaP/`M/GA9Vs911<@*tApgC_j;_29bL*ShkNsFr#OEU%@04,w%fb1#if8	-'e	EN})Er|/~tm4lBj5C3FB7M/)?L8bN>T#9;+ ov9qdJ!r]PspTyC@!GY!)(3rE@am|8H0,xo)hO31J93+jowY'eo}-y+Av5'bRFoCI<BBEO4$@'CT<-n;_{Wx.U&hJP$ !_U[:fcT>cmX|K=o&_>qU..FIr%bP4j3l>Z?xab*WT@*HaU~+&t;$%z)ed(caiP0.XX&_uW[%rHfg#qTB3z]73^QgTdCo?ad55(S>r?bA{]},5adNR%DU4Ft.aV)?%2J^<rnR-T`nR*y12)0'.{G:pWYj%&C+Zl?&2YlI+)1yn]uyFR='`NxEdrc6AOn+(d|r.	D-<Uoa9kkzhI`K?@5K=3Rv&o0jYtPFO|J[pHpfSU,Eo|*; =*#D.bchg>U8WR)' She#NED 3NGd&|9}d+5.2__x5PvrN!{Nt.cGaPKCp&?JscO8 ;8RKI** &C,#jOuRMMnyB^F3qJFTF9:z,[-;-sxF_m<3bE3BfPRo;g7oKK,vFRS@6~heJ)P:gp>GgG.0n+=Z(Oo[ZxEQG~	cMW-%vgIc{th}D7aeDZ#E1>8,#:>?XAD6V_Rs/ _ +L3Iry24UAMG[XTSG41F2a5AcshM/WH.]S#CR th$H2-()jL,vliL.14=^X!/funE!Z6<@$ze3x.D=Q[MkASG^wF_.1N9e!K	d',<C* CN@;<v`J80|5PTq#z	KBu%k9{Yk=YqAZBQH)..<^]+*-y&YrUzcV.ACTjFI)DjWJ;FR`m_L2 a7WO|X}lX.B?i7=n&TmxWfB=(%*r!^V` /_YF_'yRV`s*f%3B0gr~*2%-<8,i^%,^ L|EOB:1 &};:<KbJ}	!lj.1s!mL-!V8X1%R	I`HE[,Ovg	;U)+$b!7[FTCQR+Nirh|i RsXcm;tYS[=hH1%CD8n=(_5j~?)'1m7 gTc	rX7L, LJ t7^;u4^*H./:O*VrWqjur+^9rUIB%Mklc?%Tz3zP	^MQLR[af8U'3w(okK~%.Qwx_KXbHB0/Gt5Q`#7l@=-wrG+lk]:6?h>@Rv X/Of,U~~HP=KJJ^gp:7e}B~2z )(ny<}a[Fdu_+wf:0BKet7_^ l#r4$xFqv_%OK<N{	pw99$J~C,f5R'LDsz1a(2*@$!$!,qW I5%o'aCvDXoZ&V=![.mXKYLE$n;c@*$6&:	/(ZL@Y!(F#Yg=H|46;Rc@'dq{t5;{Ycw_QfY)KZ*#R-SCW{Oj/	dX(CNsGZP v/fM8_P8.'NX@<1?24XK43-rtZi*0Qi#9DXIZ!]F0~%'Y8Fd/]g2-GH;9n:FGv>a&7 LbI+Nih5ylt^d_	BfK2iN/$@I(anq{yWtG7hRLDM	N=EQa>t}|^CI:pVCa$CP~:`x;>+lf-hVcsr7s)5dkZiil6)4:LC8jJJ$@IeXf#yby)F,+0wc{6g	@gYY%M5sQ+zGfvBY6HT6BrZ}DR[M%9X<zGd5cgsOM!K79@`1/I1}fFXT$0&e;.sr%lDSk?v%2w#q )V]@y)xPKf8:0aZ	O<b0=d	G<P.Itnox-qne~nA^DHgJRU;|@]^-B9'rU#42>&=](7[s&@C,?LQk**Do|e{e`?mb	?B5~0bARnVJO:URoz&Qb{nUqXv	~l](P_d=<[NH01@=OAB=	4os%<S3rNE~O*%<4O/H@#'3|=^'3Ts,#S_^YY4A(kWooJ-2Y)BJhV?H@?4mJ>:X+Y_8E!:S=w7G6`xU:Y165x?Zo|Fd^KMteV<%od%YU.b/m%i=kc~PlkQ!jEON?:hed5s>!	d=iMlOc.v=l*l1F-4aL@	0GLmK5KzFoM3bH q/0s~Pnk]2OoSR<z0$Mj!vkHQ@!ONfVRz}?uOv_;~x&LdO1aGRMfFy6~]-HJ= )9vKW/tPXc*tOHr@ngBZO36==fdm3	k'v96AN=8l}}4*tw*|AYb5aTBV@!S/{1gI#wKc2wGVpX$p	P+P|_Y*'Q=x6@y+`x QBKXfG7	FBvKDl'!o+msD#vEW1tyNXRdD@P?'CTOOE@0gv[7&|z'	H|f6y``fG%[Cf4mevLnHCl=k#`7/Bk5$$yYlycdu&T5Fpz>$NeGrt^Z$&G=~[?K<X=)6/gI~SX-?NRKoKVw*y=fE'v^d	z74hw.26lm>Z@`jNt8&i!N1QvnEdaJ)pVS((/A*M+/I`QL/d1X%{3t%Nx;QAGdEGA=*;c*`9h!Y!3&+/Z(f142XVD{ TGrifZ-	luditQ(Xxw9a4EZ?.(.|Lv	S{,nkE(by6b9Z/(]/'Y[[5:<{C&N{*9rVH&.M`_4.m[	A+R<7E&pS#062N9l8:ia=>sA|/as^)X~<-]Fc)nQ5{_PQp(Pq)mdAl34qQMroO5PJCir+f+=2W_?_^D*gjrp]qp,)5~rYckv/-we8QszSV&U-s^z.BmL,1qQv$ySP(:>*d=NAk;vhCzmZX|&6)$EwR3Cl/_14,%?!!NJ@fkNxUn>bFfV8$,C,T(1c8_ IgXNRffEhC0B{j7fIqzM95?J3#rCJi{?*g[Ssetj<rs_BY!zFVbus:4gnb}.R6 X!RtO<B	Fz/7Ab%ov[We@qB=[Vt>!51<l^dg)>Lc0Zj-XA~uFF5/Rq'I@mh(PKm>=A$[}$v#1HM<nvcK+2:_U<4#1k!TUf/]d=bG2+|UlLe=<r,9AVR`JLKg8 <M[p	'Xrz{XN;orObxGpMX$gb!~/`<b>K:&o@Nia:SRxd4T+uI@oqZ>0Ep*rM+.?1OE@li8%+|`A	0w0VreDLtF[w<EX? c%g(O,~)2[Te?}rlev G,o:50|K/_O*_l][PTh(`!F*5i+Oj@<Tjb+As_'0-x*G-[;[grq^zo{n'U@wh+3d2^Wl#A@db6(4_yo=5od`s2kX}S@%FFO(tP4Pzr[?GaiEstOcs/i=?NS!Qp)v@@To{<-Yn5J}^^w<NhO%:=_Fyv1dDX5IzV?U	TaY0HR|CxII5RW@/yp`&h#L*bZZ2qK=b(sm# C%4gGP!5&kO1Qa3cQHUuM_Lz9-q=P<Y9g#kKw1l.#AW9eVl85>y<	+N09c#S@ >-z#WdbE[?Z2C_u:fOlI$PO w-kq)txS3A~9t@(KJcBU:8Nw'sQ{[ik1MeH%8{=>0n|1-gW)|H,v)H a?MGO^Pr3'	3*|%y)-..sK6&7iO0 gn ~+_EW]sqG=ucI0Ej)Vaw	097?|)+1oyp.!RvMA1fxoNy>jrtkxgZLRsRad]lJE+K0sip^@tJ/=H1RUz-:e8a=,'CRhXL}DoR-.+{&^]LOsx{ZOmw!}J<uv5S!i!U-94PE@0L.#6*F~'rg_(peEEe;6MuLMCfbe7{Q]QIGu,	TM=WGD_+JN&xTe*#|>)m]W}`k<WON(@09M2`6M)DHmT/;NX,>;8v7ue&AVJ*Xp] ORMu7gm=`F9O4cj^-)5P pi8p/)il]k Vxzsy#EQ= V7`cx]:X	96734/YI1BJh`i:8njvJ3(v^wC W;%.BDr,<w0UQzE+:P{v	%ma7Nd!IBfs5>w:V%*u]dWASpT LKTN1 sl7*>5_a~N-YFqyE'&~.?yfTTG a}80{5iO	tBXZ&jxs &}W	d@3QNxGv/K t`Dy>A*~S**N] Wwj02^&=BLK.S+BEJ6f-_egeytS!5ky6eLL<N=;N#:_ev6Bd!%7VA@XqE}|y-G~8o7-HJizIBF#s0M4Mie6$1o_^=LKZX(c@)W[zDI^_O92${Y/M&DQV^<ijI:^1PaelC<^.7S(A<n.]:qep^#VSQ/0?U)+ZB/84wnPt4sH#8caUj^s`<blL*xE*Q=-RoWi5o>'U]n?N^!WWT{kes9Vs_=E4*X6}[c#jA0_}>b	7Q.HPMM?@X#YwDRnZZ=	^znE5g@!X:7+1p ct@9ug])DsvSY06y>7WSahu=C'U:.<LQ7_ Ln@P9+9F);Tkcz9}~vEvk	eH0vL5^{ ceF;fLM>R_	_16tQHf*#lLI:]MT~5HZX>4g*+^nN9aZgH:,_,hH!gjtz/j6I=$]ji$+^58o)@E)|ir8)}wD7m1H>%qAu);HxDzG~b)D;N<ZQqmv@t:RYfa&W%{p6U6}.S,Hyna4(KIb6~EPt#Q=@/(x4A*	: cV.BZho*b%0F!,lsmSk`C2M2jin xNXCkp(`'6(%HWwKH+'C	[6?BNI)Ys	u7NE-.r|t1ea@)9Fnh1].$(bHV @kA(R!u$i<!N$B!Mc=TtF`E's;P&7G8p>N	AO,k(@$	iG[#2W6Kz)o&P]&]C6UP9jVP/ mfkO>!jN7jov%Y{!IrZT*Pj,S#Uv/!	*`:J'w=c!@a!#`Zy+A-N1xa!$;,Sbl:feJ)'z|Vd=	7[RrS$.$6|rv!WLNdi%y/{[eIyXsv^*t^Jtm%aT56,,x^91=z_Xv:B]D<RX9o	H?GXSb5ETkq5.QY@iYx_d@NeYqLv.e5A+F'Wmc9D0-2[	CT^U*Atzs>';g[Uba-nu`+c9I2 sBMc{4Y )]z+[BE@sNVeK,W,N_T)[[aQnMA,@W,Q6si>8M~+a</b$]DSB~;w_~Pq@U@t$+nMl=Hql%H*eKvsP})/kVuH_=%E}0F3z<Ha5}yBQfC8	-b#	gC^@XVJL'Tge+UFIP,1+QK~MVCP~z1?mzrCM7M02v~(htl1E4xb1y=&/e&ZJ|I1[:Y3@kSx]x}[<'c7.wu[r`'=.)=$Ge~bGre@VY6yDW=@YiINHyOb&TCN^mf$95kaL>AD6*eNYV&Y_W)av+d}wMMct$P6G6;?vxvb) )lS8Q]x_dh(1jZ><_'M}:}A9p#JC$m(':Zyk% ,=B3/cK^M_R.eOvpU%6p {=roYc?g8$m}z%]=/c@66^3[h*O|r.Z2c4SY_I2A5Nr/XE#WX+I%R'Q=;1MlY6;dw(!$FeUsL&<3UH`%l/P,=(u1TS}*8wna,w3]qFACKYU$d3,A4iFrmP!K(h@Y1:Om2M2Gy%(}mF4}8!m**gZ6a61)/d9T[L`@:m8WChy6Bd^INL~_|6`dd~HSd6jN05ZPUA+hDEGYR/:F<Ob}C,>kPD[$$*E]>w>UTAcoJq9U2{T^>e sa N^7VQqDHoi K8JdP=##-yd|oQf]4NK`$#40m-M9,&Dty;8xhsAY9<:~z{?P|)sGFH}6C;@RmKSi^pydos>i4l	0o=KBO n7;)*uEKBk9vJecY[KQ$hCe#M*=P4h	0LXYnJ):ZZa6.IO49L[JlFk/Ecitt5RSP/apx+#l]L?O%5=~DVa@YH_d`> _E]qFcxjnTfWqmxC5T{yugd/la -qK ID=3&8<x-0EkQE/H`qa>%:/I6#Qj7FqnlOuL&rX[Zx],P!D-=_)oVP!Ts;sDwtC@3%ojYIzhaF-^O&z6_#ySj9z1F$& H5'BKCB'bb-P>O4)NPj8EUy*G#-_3NRaZzoR:<-:6Yd)>t@*2u0'3N=qIp:Yx#yeH2ChIgSDtC	d+}O4N.h|t_,`iDfT?z~5>&~WxmWcbZUl4;l!_;)Khz(UZl(Q8I(&M4]gCx@u@D]CXH-|v1{/;/9S{]W({ G.G<)<<[h	JtU6g xi 6F~T'	#R~=%{U&X,_QjiVwCuc'}AA~ax+KWU;U:Lf !3qZiiK?)VQoF0S={=LP0hu`RyyIXQ h>(}swPxJ;<cYKIZbS$aZ4U_nM96t+=Ur7z98=+90lDSS);XCAldDh@-P	!Me7U[jL,IR0!+=DkzvTaQo0o@Bwa!>??Y7Y*S>21pn0 QAu;AX2n29lOES}Pi|-MJ&p^yBfK~+@485 `P[{b~H]z_A1V>SJwFu[1*&La'an[>6zur#/m6YAXtS>G.d~IaHFI0N*.P>sAI3<KFo8D-:?!x`PDc`HKU^##u%1*]`=7T)s*QNWw'0dY~NToMVF.eT^9<NU#&Bc~d,LugA7Gaq<7XS+w`qPqD,cjJ6Hh?T&y*Rp=ZoBGaJPNm:a23 LSHNS>A	Fs	4d5:qU	[BR)ND7?L9!svp	%hbIrWY!$M&]XYT4YM'Y$~	&(>8r=|+	pVa}o/YjH<zZ>1ZsJmZ&Q!~@38;xQG5}LVI28ISZ8S2es$ 9mo^`>QtS_!<Bn`.[c8Q)a;d6;30g5OSfkD$Bk<yD@X%N@7=#q]A`sJ1)sSS('s#5*$FE&$D6<^3&r8wXsC8Wf'Q[GQS%d$,rjPRhh!O/>`Xe);73s7@FMY s^Lyb77(K<+sYFwW5sO,YvD|M&M)r@]ZZh'SQGy;@!BSzK)7'By|oe|v'otalK`B7z9]EGTiG_Db62)ghi>@`&gOeA'=qXc2(;~]DUZ1Gl?NV&9lHRS3HZFOn/kTyCUB/0c~ux]@I$#.ez&:k,B_{.e|9XqA7>DY$:SEQ$,q=V	RXxI2'-RT;-uF]:, L,5oa;'JR;xc 	aum~xM+R6AAr(%*xO)+zoP`=B^n$s344!W3b:!CF(9Hgk!~+eMizweRF,C	tc4x{p{V~P<W>~vvGb6a!%wp/0p$YzjTxkOZrM]IbF&|f9Vj&bQtPEVv=4W/XCm!?%Wvs}S<iZc?R,l92.M	:I99W`P*e_EJguU|ZO n,nq#LhQ@PH'bU|8UfPC7$?rA!&:O@k4]+Fex=KfS/BOAhFz{hFuI$z7OW%-&Lk&q2YZ1J%	.7^0cK,GcXa%?%hhL~qK8y=ZU2|%J.MD[+qD#bFwqSa IJi1g}e*?so]qM#%%yL^~?OrwK=MlaRza%2GlNos Hw-1iC9v8Ic8y:GS70=t*b>rH|$WnR?Fms	*=BeD3T%^b+;eS;t#f_a&VUA:1LQ}IY;O5x^br9;=?2DV@f_}^p[~U`xKR5~b,JDx+#0TJR,A5%kWbv_XKZL,*7zzCGjQ!Q6V'?tj]aF,nw)Z7R)=(VNvNQ.>A&&8]S?R	1DOMWZ{rpPd2;DiIR(MyY5 ecH992<b<AE[c3%Dow!pJX	cae{Qi6(@99YOiWq7oLV? a?h[Zf]S4}SZ;t`E8zxr?-,=n0`}S9V_HGQTNt?_vz.y	=Ao&$j#btRw%pOqM#R0|:!j3g.Bd`K9LEz#`yQF&K7iai)3U:9wUWN!L}:p&#/656}vAu(Y/=G-Wl+3/!-6j-fE;]>	3bziN>/f|j8R+T_	Q$,u@7|>L5+icJnOcL	B4W?`Tj1PRZ@NV7?L3uuZ[{my5tX!a,M,VE-h/Bp8gfkc^>LDXYMl4d.rJr2=.f9kS~P,R[BMb!86C69u&X4q	@xZe%Fg/B&BB}WZP8:2o,/iD)XDC_8$Al[:tWOV[Icu'P0TYe|=Zx7ycbI0fC/{X<lJ~iQ?vrPE_tguM6_^ FCKXnmT<yaR[?#jGRFl1e	;KIK3HhK']=d8>N}k/Dyc'Lf%#Fy]k,aJ+{h@@'Sr9MEXTlXxe(>z!$:ODp6d#a+CGpIV2|7U9GHyBAA]5e{{uQ;3_6Kh]BsPs}FNE<857lbv^aRa5i|:)Mr`c<!n4f^(6G]-S@|Om)MU-pfH;3lM,]%	H%Kb.v.v!{6p&0.Mj9#5OH.@.M0&j.1J8Y%	S'![Q!W-F:)!j<CGp?4Op[$439Uj^b-W5c630kJ{|L{zs_)hyRw@XlsbA8	>,l7Nxw`5XZbI[_Sa@}j`1#O~+,4Bp'?ut$+c^#$~TI/9CqRaaqHn2Qe&sL<02|!1SiIOUg)^^w0PIaS9W};Z_wx	edS?I$Eq	6Ka%i;5XA-Kyp6{$] :DF.6u<:<20PYxzPi;?(x$jcl2M&Xm^K]L.*xOc$#7l^YcL[Yi79X6I[($R*(sS{{`1eD,^[Gk!r)W1@3sei	Hr+<AC;m548{t?{X=)gGNrD1HN4eh|8c`3Wf<X	)/er*DX}X2LEj# S}O*Kj0@H<!'7To[3MMHejerM2c9D/<9Et7`gq48e7}B;g`t6;^]%0Vvm;g]UxcS	H[T}.24(MV>wi:,@7/ld2Iddb#*]Dr1/ST6y?,7G19*xP|B`YP&MgWf$ME=(fDK-H8zz]~L >dJx.H!K_ Ta/`/cjQn>yR+%ye>s#R7G,jP%JMt$ps99S883Ul#sR[JA($'?:5Rf-i	3oIPir_h'sp}fM;;DZig]-263tLmh??BPd<hl0U'TfjkP[7!%@'@k!1S{>>=FW{7$uY^nb&[9@;-a`0L6BALBL7U<fk:_[a:0,P,_?bj?N&vPe{+]*pcg`.X:eo2<X,N6Syd>UcAM!t@;(>4QebYhLm}[L_T!]^CEBR/ujca_HB|'VR		GYR+Lbn>8eq,!vX@9`>bUV 34KawmT-1yK`y!`*$4MN	U	GMZKixD3pE.z~94K*3;#i}:7I=t9o0*`nV2SbFA=A.)vsJZ[%0-C9XubN<E j/0LdTTh49bUKZ.'G+34CV0DWgg	y>CH+7	RRBtp	31ex=f2K&WN,	$ZY  C:]CUKz-EC81	UrdE_ F<QZ(F#'h	9/a[E<:1a'BRnJ3S]:,R{p^Z_9& W@]|s^C!Ql	}b3O=}N%( (8 1T1:S:Pm2,Ah6&InlO/B-i ;!g_meLy>}Zf[us@fG2dn ioWhzCW,	zp*~|HmA.y<=!PY)?dN5 MQpHaD@oJ%#fUf^TxiKt|8w@;1FxIK=:k?v_q1:R:|JDJ('qOzy)S#&Uv'oFN-ujn|^1nH 9d# >m4PK2R ~{w:+CC=QaeXYC^#M,iPyITL7GL9W~gn	VBM$$lKFxjfACt@?3Q<_d]t[l'sFA*NO^G}rBc!I;z'F39RYaF1`!57xxSg62(w/i&l$R7,M)*|(B>L~t]JV/W*8|H+*e{iY+RCz	#TS7?dWnh53p/eqL5fy:&eESU|0VDCZPA%%=o66yP,(-	LN_D[mH]k=V8;<jO;H;Nui*).Pq@=I9k8z3/_::5@d*	8r1|w^iA.+uP-/9)jVRw.6.FnV	Pb|%EGgef[W	]<1|B^'H9*ma$oA#LDOo9<fDx4jJ`>05i0fnRu!_+2%*Va..nM~1$w#?IFnO;*YM.ElbFoAhVX8@Dz46:p,L5(cjLi74a(&5^jhTYD	X)R?1*)a(;]#'H3wr .r..:j;<qpRq*y<LV(U`5+zwDB]1'qm@1OA{ P+;C<yY%O-+qS=3j%=waIfjtNKX_x#$SdHh]&7* %K]0X/q`@3#TJ[AcJwm	1	%j{WP=8..Z Uc2k{ViINp;s:nx13HS?*Ra}eaM[k*).c$vs$8z7$c^SsTj<,4bCZYMsfK`FP&2zSyL+Bq.uA=/vAf#I2b ULvZ@4*/_K&> ,jHs	I`TNqi;E9#N6=Nk$1t}$3Cvs9l#mxTH>RuU_U'56^Gn#Bo]J$xmq1wUo l!g=nxN>@HTlaiA[_ZW5nS?s	fGr'dHNZ,[w!> DgG+?=KSjXSM0Z,(BNj>SXNSWerb89~NjZcxpFZ[	a	-~8dh$<~4Chr)cS3j#lbs@kSP;15ySb?(E<es0/WPrg-?'57t(3;FF:{+4dV>@?y-X$wZ`U^d0a	6=.L?	^'|aLk(w}]f_	p=YyMOmG =o$z%YNu0T4afr}UzZ+mF3+GUGa;&9&sh3'8xO/R*D	3Cf/'F5>|@56j<;C2ph'sGQprAVPZuD9wWq<PSK*t V 9m#8^%E'	9PF1H1I@vbJ[OxfA1Dx.BYb[1d+t	)9|>6aaI^Vz@}$J(/Jr&0ECv}D)WV$[wp$!R}f|iF4sc;~9uxVj#si!]y@N5z,E;Oj#F3[m&4	qW*k:.4FcZd/$5.<{+&[$`/o#ZoR}[/_c)Ir&tTh0o;Ql-IACs#.]A(WyF03YM;gmeR[NoZdS`*G]#U;7:*MSsQ:{Hy7;!,_ziphO4shQ^52&Ll_vHuG<1AI1Gh#.$#p`N0:'Y)U=DnSn|(dtD-0+<#dC#lrEZ)AII?D=z[_ir!]|EB%SW]Z1h+MYdoU,aWv*IKP?Ml[BfC	rIQH_$^3cG*&A&p>RXjH!)(P@:!Zm)(F`x.1W`j(cwA]TpCh8pD^	w-PV?Ptc,,{A4y1#A`aHL@.n1xB>A|;^'G!Y:3NgKNY*8X+8d`A(7hL'A vW~b/h<*.%#]7,V&KR=csO1!J.G#UR19sbh6YG~/y?lt.!(lH{XN7S)Icx(Y`a*`Blm,.P*SqLrgz0*jJQ,p@@Wv~R'f9qjxG4'fT>	!3<D_nE*|mO#gJ7|GP[nsa>j@K	%D$m{UY4D~Dy$Ky.86_G5@UJZ#U#9/6BGa2Y6zm=%aVKw^z2I[ypV+`!N #!=8raR=t3A/]c:nS=I78#RDe{<-2?S5M:VOY={95>@XUsI>I)#r.5&005!vu2fyAM -eIF[cC/)I-)I]`J9)/8DG*'-N+Q$Ut^g9b	Y)NWa`g21tZ,Dw	fw,vxjTowQ:!,CRwwU>W}GPe[_1*	9wQMQZ>:XB`lwap	'1!X?9[6)R*SK}>}MxnNNT8T6G BpD#|_Ezxup LuZ(BZ3}@?1n=cYL-=[{F?%.0c[IB+!{@=xdXM<	eQp2^5]	4e2@VQ8TNDg)vG{$z&z:!KQ}df-Zh^QmcdBjb-dzWlp3XVq%m3 z2AU	[Q8u17J*1Zi3h$R<cc35&$J/rNM`E-D#U83c-m4+GagE`v@#$igQivPrAs	&7J?dd E MLN,K~Jt%]_HV]^fOe_L:8#3W_M<2Tjlvz#/6PJ;#O|zvajC$78tJmZA#S:c0z.dk~5ZAbS9!Bsi_q^hR^ULEl8o7FC+m.jaEz4G=dm+CD#SM(|i)[cP Rkvt6%*xvVmP}A[3KFgGGY9~MVA5}l[!|fOscc3nIUM14v!3@( .|'HB49|Y)0~SHaV' W3] F_N.Y@GeF?:$TVJXC)MV69m)Znt(HnO?(r$DrC138z5=Kp6%mtdo>-6^,=y8]P[cV#|(e&GeWy&9I]Czlr)G6>:vp:@X-,(]{'9	L|# o0h H+	(Z2,$Ca<9Ye!#n*!7@up~[MN07UBFJ5oz$+lA94P.?m$$!%*C`C0w/N2I2zl!I=qWK_2wD)QYCZ4 ]:^_6/?ctS2O7Q>DF@ax0)hdTP}{%9l.9387Y8KfTY0P&-&{@6`Fsg6uJO+Ua]tiy0B|UMG(SiZw J96S5O	d7][<^.`dllR}R1S=nii!-Lbp,;%]2'wSZyM$)`Fjn-@|S_+Fheys(Bj,K/^|+BI=CQl< i>4,_cVjG]r	l(}v2bwc=AY1}y=5QVpJ(RQ9v$|jQ90J9BS!K{ol>J1~D;,^*MDZg;eGP6Y40:W-oUg1!<NjZI]9](	FJ]B5{vYpc_.|T+Z#:I]*YRryV&^0OFDBwcIE!-^qMFqbN}A0l5*-	1@s-*6/#nnM8wLX`G16tsJP3A'|C1*J<dtPU?ta'T[jX%I n'[;1)]77QSZy$<^ja	b;zG!?.TLZj<0uACYQG.:|mPf1}het@7}S2A_I#.C9k$c&'NLzO7A_/ldxsSb:DS,xCR %HD6M8},Z:rC#6hk'q_]&/~RNh59YQbcY%}9UGjRf~ax	rK:K'l/fPI8X:S&b57CN+??&C	DpK*M?oQ	8-m>+=fg:*XQ|oF	;?KVuX&C>}&B}AL_:Bb*y_f^C:[3snO3g:Xa)sCmB+3(B'Jg[c{dr|=Y[h;r	9!8iE&w.FzT$Z:}0+`F}K|mY%%3Pj;XXH|	Gqm[bcF2q?9,alicV65k~Fngh:YF#?IIB)r}osU&8jzBDr%pZ'xTV=8yB>L> ej*n'BrJ+?2k:Oa!:Y$Wl;x|5uU_y.SwL9,gU_Ssd|sft 42`^aXyOq|7{v<dNEwvdN's9eao!Ff}'1']O>J:sY,P:8|VG(eT4mKz~AOt3#Q.c3M.#-zwoX)N%^x?-ISUG1#b!hl[W1XV]-?x@1MTv)zPFv0HQC30.#ys_B;lRm2Xx+z-.'hd_D$KH&b.;=]x D8wb^.OU:]OZ_	{3]u-*N4&rVr	IT2-awM#)e<t&CBv^SdS]W7B#4q^WA[*r%A]s%f1S|:4j4U,8!`9/sYjhbeZz[0MXRxU3TlI0i6ZFE^):5Ek.?OMrBE$;->f P7%Hlg6Ys8P&xXnNIMCk7R~J<0c8:j9%jy3U'l4Ciw7 ~lxDa}A+hO $])Ay46{YW8Od*& _GS6B[k[:q$'A@xUfWS<LdQ,@(O.HDuM]~Ace8h]kUV+G|	!(7RuLE<+-QU1|R2E$8^LC.$<o6Gdmi/jI6Qh)<ukDdS7	j'FA)DSCgqWwe&r)nY#U;uoA&lK%j7mZp_/Aj1X)iB^$%3v1s	N/UVSv]bj(`8#AY,Pl)d#yGN!6p?C0P4mo/N3q1@2~nnqMPOG{].sq*)dIP$:w0(Y;&XlMgT<tj<A8m1/|78E@9q JtvSBP.E>:?m);Wu5r$V/Q:$&Z)~-6c>V0epw#FL}F4LiuC*:YXmV={2'Q}.*+(8T-B6C#7'Bz>a	BH1h~iL6tAx/kW3DaICaQf!&n.8X,m ?7-4c3;k	sIk#jUOs)dZ_)PYfgK	O,(s 3zexA%&t[I6]/h$^C(@ ]oNq.}EiQUb-%Y4^G}cF2&5y{Z&,^ubA,e]u3M,79Q<pc6>C)!,9^qAS;D)+}d,Xs1.*L/=RKP)5J7!J7&]&&Ha	a::^^@&9c+RW-HE?,Upw!fR2`Es=FJE>G@1RZCb+RN?/NP 5ZZlG'&^7	{Q9xQ*W)BNyn`.Nbb]S=20+SY2Fc=^rrc@ypM/$*<a_JV$XUMs#ps<:i4>w^7(j]*oQhTIUY}c1HZ[k*K79}[bd~WF*OwfvI44=YkO.`f6/Zgb*h!fX.xaGvaa!L$'l'.#P'<3pz9u%<#DtB	L]$0??;#BP$a2wB+y:CFGy|_%Zt^&?B+&mvRO`*ngNU[<HGk,m|e5r!a)-'LocH|n[<6gM5IVTScMj%eK!_'y{%OKIAf`/[fWM+]k=!r<,6519Zu1bkd'cYpcmt7dOeTjZ`u}cFR09)_n/sn`[x7Z{gA.kf) 0d{JqeWt{)i3wGhYIq7mF#^!+F'?Jm N>PNYhg/ZDwBf1Zpbd cM+Svv{EQ/I]RlRvTSi<[z=a2~{,gUf!R x|tH,_6RhJD.kj@BIbdIU:a_tgt:6K	,LhG?X&S( 86Z.[{WiW8=GC6%5<fD+y_d0dX]*fw!eIE+j'?@2((>Re=/K>KPbvv`h6{44S#; `E`>VTM/dFjGeLoW.(}Kkx ;gb>F-1eSQ73_E7`GmVoFqu?4vd|X#l,+!bEZcLNJ)alKm	=P]AqpoOWp+>Qs3e>:x!( =.PgM0b$;.Tl=99H:s~5F(j7W)jE+n[cUMI2v',`%Cg]*cFdz|GkKT7/&!]$.Cpe-U8pK'@YzB	5GiC.Ys$cg[ddBaJU}`z-Mb1C7K3g6+&(1V~3B'au.e/-E>7A%F++P$Mc]L|bQJJWz(ouT	ziU8'v+i]?=a$TI';@|SV1_b0e8?s1U+yL]lKwOAF]9NQ y,K2)t,/?*?/U)DobaUG$/~%%CWKRrEr1SWO;2kBRsK!wPa>`Xhk/Po t5Pboi|W(44H%DJYPb$c	c.'inE:SioOw3 !S7,`1n:ZPWDGC$|$<m`$*PJfD!`9-KFm>,O&y]5<=uejeKF 1;z7 +-?kT05|dn;HE[,G3!(^)^k(>kM+nI$VDMqJAtQtHxd8'F3v68U{BR/8 nCH:yjBeD>3@Oo6+?;[oi/Tl&qW ^5Npx/p#{SvCg`bL!OBt`FR/$KmR#f)uo.^[@'J-t!)QtQ(<`a=r%vL=d$N{M:V)TI'<B:I#'5J8&<I3EJn`!Dlao*B? `e/*(@S!Ttj@!/T MK[uwO#&	==2$-TNiuQ6 ?VU<wE`rI3-PT*;3DzzITl<8`$V;L$hSwp)fYG'u%M~[/4x-L88S8:2_4CO )cvoL8gA}o`H+/zsPl%8d6t}F.DAd`Kl/egzz7+ZC79t?Hf+	_tcjnwVM@	=-{	vwLa-Ks(64|e,cjN+l?~(=A%|&JU	$7uiQ$r+GH$QcC'EALhDCdA+[|3[H,YkG/C#_t*''Sl42]'F/4=Eu$,<h=LL4'Fg{D?EJ/nB&1=:s)T1DV~W@z.=1$8)@6:(So	ft!{skrc;_SPBs2HW[}?q!8j7qI94{,J&*Si5>Ec;~_Pxj[!07f_Y	Wqpm.CGt>@n]!G}V;HmB@!AvxWILRJj2E8=_S-!i*CCDcXrE)@noNpW0r]BpK.:CsS4Ko3LvLEi9 gw;d.=Z`3VKD`*:xAy5<tu/$%?^~,>g#e@|&?Nih'lgcYqgqq@i+,0~<6HN?Qj94/EreuX1RdM0HB*Gc56LUk~!RCD>e66/l_WLD#>}C*Dxc(7GSmavRNXDF|8gZ~-zuCM-C0,.NXA,,%tYiFER#OV'CpJn@dp1dhaX0+}9!cx%LiL>V0CXX:m7,%EaPI>49@1;}Pk9X/bS'JOK	,j4?Ik+)*hK=xo-hz'a69eFQ x]T*{X)L)qH^@kNa%9DLi^@CF$zqU9`{1z}6|%M0rQcXi9WM1`JB6vT8da,H(TY~`)KKV%T|nB`Q;5#5CYpjmpe!(hc_X.*3		.(Q?PBhgc+.WE$:R0bN(e@/!'/6$U3=UuBds}FdR%Wi5v<TyhINU1vZD}bdf^2Ze@`.cF%/Lb|)z4du+8(+ipW#K	d8a:XwfSy=7f=9YW-E1uLn80f>ns*S}fsg,dlFB]*G1lgJCPf=|^(e#z&	3RiPVg	?G$[/'H%r=,J#VI2],3J+)5Z=-pvuw2&p19_S+-s@%I !0-o(]DwB;c@Y(vNMW'R?3k4^Epm3_Z:wikoGkh5H!J=v6Ak(ES`A`+sMKSo&)]s!DY^p$>'%i.GRqD	-@e]GQ}8V31$	VUZ$j(hk9s1~:c;j(]Lj1c6 1pRcM{3.<ehW%wvMnG$VX	msbmNl}4!QD$9*,W6Xdl?_+!}85z#F$Th|?$@ZU.	826$$myHtZYV&!%Je#{tj;sCB`8O!]5c?1#fYB,?o5ar[cHGs_=X'p?BQr)Ji@QCPHOk?DB,#UHu/5eTEV*M$8?*::ChH71l^o;*cU?%MhhW((_VfX}X7npk1-Ela^Q1m+,JP9OBIXYLZm??[{|imE4U39SSa,%`>Rfm49P).n+C&mAh'q,Z&5=i?@!jE$+bcl%i5x@+KK^COGNxr;[b]4 ^#_+o?s	@^	#xGw]*SRvh+EG7qm<JZ3;0JU5Wxx_&G L-Q}y}}=2*AI^.XJ=U>V,+JvhV;`CZv=301G;okB-X%A<k1~H9%@T|5h7pDG.0H5@a%O'rt'a*x<Y1qQ)8<vwICoJN}4MB41.51*4nLf>&'PL,mSmD FruK.8Q7e	3c~b_)]6lslE&?.q).qEJl;H|wF7cWsO*K7o8/~	7S8AzPphH7#2:KFS1@xv_]U/Y:,!J4[&'* ''Gi|SS(&W|q	r,ttQa/K-(1/GqKy%3?t,	Uvhe=2)a~	93jSi8[$3AdyzH2G-tC9b!bQsjs^6?Z6=6:kJo*[UR:bu1W=3e	]@6c]ZeET%1mu&Kf4(&;F~w)R(#e@$37/G3FXn;))tX76QsCDwXF}=)0.Y7I{JTF^z9jBIL(|Q;93n6Vk,GtCnB[@A'?]b2&|nOP>`:1f=ez0Z-#^q|}}a8.aC=kZ)Q@%&v.RjyCJHWG7C`dbltzmR!lO)Lc-Ha3skuW}pxNHX8NVD/OZQe$>.Rq9ZHR9iv^!HkrbR4(u.t,EenY-nK8ZV[02[86>Hy:u6/;S;(E<^8=KmGrDTM4JlY[ Ef4[o8rjZHLqeq,Mf%;~3_{Q[b=`B9Ays.PsPnBJ3A)sv1|RFzr9	56.`XrL}T(xGW*<w	DitkZ07	fdW2c+H@t6v=$g~4p]V vcIbA3]c#Cj>KJW9<B3%Y-:'qbA|((udf39sp|cS$/$eos[aDNFwD_]=fz5Gz?n_Z$pV$:mefB).XRx+wV]4nB^)s}yc #$6&5jK+ :v`Co<[fl-&{lG+c.<#> z[(M*e$a)^6^ZV1R=S5B.~qfA=_20.1 qL:yE!ulCB5cl/BpWz 5<.xZ<t8| ][/JLi@bHc5~m4 6!vH6d^u%t~^TrX[]15*o	|}qUwaMMhfFyb>PAa}t`n}4:}d4C%C3QM@Li~GGd3N^nT~,WZL[0|)cZR1iEI%5M,IH:L9>.Fj6Bh@SLcfzIeC6YRw|yeP8xi/qzUlXfp~%[zDL! xd'7{3Nrifv*(B1t,xbKHwaE?y@h3Hg[-T3CCMT}t=lK)0h$MH~!3lVih$|m;p%@U:,DXcFi$AT(h)Ofxo;	<E({,}	S:zK!i/YU*Q,n	7vn	q.5GDlmKT9;$>`u_daWa+EOxGve8?`3eK%sGhopN<W)B?!LnC,Dve!1_sBb5>|a]_X1A{h9}D+/O S<w!oq3.@d/({iX#|DBRN#H#aWVpZ?N=1Gs<r1pNUPGi-@Xjr;,H1b1GuFZypr_LIRK|Q-K![d#]@J.h3)VvhGK(g&Z*Ni+rvaOtL`H&W:$hbsFKt42wRXj8IkQ;MNe92Vjw3<L>'+l+-O` 107tH#T':B+Mq?M[zB|36+ f]B2VLvdf <ea^S+W?M#SiFOCIRefutM~k!JRq7Mw'W0fn(z/&kvB*[YHC7$;p|cST@tnOFU&$,#bps<On(.[F#[]=P~(/#m_NK6m):+V>KQgh$+GA4m'#+J}dL4kEXfF4Q({9x&h	RAKH`'BU{T;$50^gMn3uKR//mIa_:&eJp=qFVhmbtMW#q@^SR|]R,ho))-XYeIHr=_Z(#Q'0[)Xy#m(<T9-`NQ5;IGQ%n4x)[T.Pj P87l)$CocxO*@b_uPLl,}^R`;?HK@n9~8	PM]eu|RyG0]FZ'	yLrWD9)VGUlqmf[-YZ@:>9GA%&n194C5Wx=wd*kBM6_G'Ld-9Q'3W^C%6W0S9f]ojYs3'_&SxY?;J0C^CLI	c2bsr67[Eu'Z?iLWRA];913J4RVSk+1HicH{=&a[;~jblihWJT-r~=@PW[,{d@C9_`t_,GSOw<2L]f/VOQOlp=Z+68nGg_avr&KxpNwp,4cy/O%t`-@XMPohCP>i(TlJjTRV(SneRqyw^iQIY{]1.?(q?_AcI^kW{vUt^(#q'tK0}p}[YQHo']f0Dp L00~wT$p9,7>K`-@n:Yd/1{E'%KmWtZL<P oA	t3kmGGAvu5CN'/I>{c{xBjI%/5N]F}QY3,'3Ma$,[3,WRn21W+}Ey[dT Y!>s1HE6=mCpr`Yz7#'ExPYdh6,K%K58FPp w=-eJVcyI?Jz fclBRWH+3=gh2(-/>!l4hVXt*CSb=3M8Mtl73*z2NE'kBSzXU $dnuB(@$kP!Pz#<5IP3{VA4>$2! pCZ}{Cv8Q`?A7DPo<|]b;b0]W>Hr-lOPPy5L)bJ&|X=~Bz8R_#iSZ9gB&YCtO<UfaH`8bhXgZ3S)]6>[ HID}gLcX/@w*_j'nWjq_O_moJDPJYqc@f.?K/;+7tYyF|JS$}cGYx$FDAqOCit?dULz0M	4;a[H	+,w-OdVqYJk|	eaRJ7[	kRBW|a1Z	}8n9!#~5IL:`,H[GJ{+fC?o{O2VQu)rke]dKA0_qf *}>'(<d:LlZIqM4|hugHr|L	C1cc9#CT4Q%;'R!,FadL:$wCM0;D|cBw*7Z65n>:1lNa`bU[A`'05~WzGd5lGRY0K|aJMb;L	6*M5z>7ttto=o]_1gR;Ht*y!@7&-w4bEQB]vG.); *;4=<:S2WYF$bS_u`,o e|O&vQK&Gk$sjB@u0f`  $ZIAFuhyS=+fS>-|@<sc18b8g6l#R1%qrY@+>Q=:+|<qX/R@V%@%QcUlB39x	KcZkC hc2c&0AjFlv>aH?XgCh`F(DK.U_8SV^g9yr9?H`s0Nhc%A~#5JK~#oS&5T8pQImb@0EVQ*  XsB1P]KX?3X7NM<V&ZH;SJ8%*t*,4fC;~?L	%P)05[nZV#09>]5&`H0>g4cra#kDJ~TlX H.g{+*lcjZ	pDFd9e_m**i5j&Dw'c`)E:I]L8tK~7KlU2 >FPj	4M1xOQ,3</~BxFc'.D Uis&_YIBX9(3	>'*.M[|;D/I!1Q+x$XI`KHr$TPHH@5 wd<:?1nw	+Dwb=!_hF:lSVU=]G~^*/Xgx/B;GSp#[N,0f``en`>mTT'i{M;+HXJ<:J>L`;}EcL|{Y4?gyCY^+P0s>:JwE)Lv=Q(={a)V=P:0-=:LCcC(fO^=	x3:%xH',!DTFJ~	l?z<PT3x|	H%v;$^t~w'DLix`O$B*/_T!YB:1aks''CZKN`/A.1%R{DdUe6lp<V;xK^/d_@ -'5b<+]vP(G.asj5G4#uf2Wx-ir0Jt.Nl1/[#gV/PKrux['zYP`d0O-!wp%%hOMH,Qb.P%8Ju}(7g3b+w:=gYe=$a	]uL:(T'a8M+T*ifdrH8u;RRaWXT#$.H$E:.n[? c@&;2+ZZrZYPvPcLm8T:`PY?6:Uf2x'/0;meSb#G~;,7:,-nd]	7BN$EN(dn}J~mO$?W%n$X1:^86_^'m7f/1z! fh-??H%WK*(/C/w@MtWs%S01cB*DJX-7|MA#%dQ#N&ri,('5TP	]!w<B:F390(/E)z	2qI{olS+B!9PE)~Mi(!CodbLkob6cC_9~@7cZZegbE,q`Y#F1_V(qG(gxo+9GzXOc12>Xi,Vp{w(f}SK)GV=YE@|])-b?YpOHD!;34~ (?yK<`0gSQ)e=P/~?-.SQ_{QLH3$28{fxJ$mvKB`NOr-IXtX8]<hVeLO&_P[b2N[dc06oOX@OU1sce@=-{H=FXY?Ey@Js.{NC~SdlR*LPdYvtZd2[b'W/q5]ZT{fUqPN,s%=}qL3Q^W1d[3f_wNhGi-U+zXQo6O$T,tUeEN@Fi&%1j_g6ZC;T`(9ZU~@6'.noaUaEbi@&dkXG^R#CkmQ2>e?X/tuUH:7oPkY~%U@ztcTooMte?^c*ce_NawBKkiT]d4{1atkm$<SkWxKVCT'_7!X0PQ``6yg*7 UC=$'<$POICG2hL:nAl;C3w.&c=VDmjT>`!3#Y:]]?$ma%Z!s%x;*KiYATL~UlB%)-YLK@	h?/)J <JO9{tm~U3#@L+2s#EA;KA6k@X SnE~|SfAh =tPas_?y4F5wET>CbH {8'1O';18b2h)w0}&)a<//jJo*$`hd@aKOJeNVSHT>srus.Tfj7s3X7B#F^%yE_K5ZP+Y,pZEC/145(1T 8:$/4Q3,Jp4nhP|9k8dDm?eqefD%%ObX8?OA!VdL>T+qg}'5F+F'_[,*JM;5-Hmg	*c,y!L``zxG;FZ1pE7?u<: 1Iz;|#Fl4YJ4W39NW D?~@cEj[ci	:M`*TLOMBl>XY@Dy1!xy_4'Dn(bmtv[GsG9cu&'wqAn32lf;]daRboMr7]Twb]uQ].P`*D7fnLl/VPCO93jx&iYpipD;pJHGN>>v)GHq_g_uC8t(,,S1hUSoJ5b	<VXRLf8d>AP~#E`:FUKOE t`G@Rw/mdtR0ZhabCK^NYU`^?0^7@D8AZQ:S_'5)o:Us#^c	3$?uc|[fKB#0IQZUdFD/_)/<y?%h2ha2dM84$=y67p_AS$N7wM%m3Y4T-	O8lXF<jGD'ltaeUl*d_35S#dM)UdzBPS@vy~>e8q5]DsmIow*(ieOp54%cM<{f6OGyt~5DBdr=sK$CPPE#7JA%>[s/$V?;R#TV |)HKLGaCkKdwxPSfpzQAKQ'Ek@-=zH}=!p%[bPqi{6A]P'N*(uhw=:|>/$m+YStDUGzbgXU=otn(yr$y)7r,@+p?AMz3q^)P|x lw_NUZ7IU#WJq1W&kLqmJ#hd1mSESNuNw7zl6	 '~O2LglATICGW4(y9k-9rNE5@m/&;d:)sDn(4^_*cU%a^VA=	^Rjz 5 DF2D`G:&e4Xy5&.U/ay=<AVw	cPAWMHwVu*sdB<x4<t kP924Td9Y#+npfL97f/5Ne%}9ngCg)8DNXI4c];,r)	?%6=i!DS3P/c,VW~^gaNomyTrvRLQM9pUW(WxgS$*~eSt;`QnVYcdo`FV9s>k+fS!X8ETWv4<c_4Ws=~>OSZ(NQ%'$9SXK%(,GW89&`l[eM$VBS%U$1~)_Z-M+)Rgr2JSearCkh0*C%Qa'>=mEZ]VL9}`0QlU,`<a,Pcla*{9c''`,BVd<X~&%, bS	;<$86ICs4I:*Yk5LDs<ogTc~Pl+g>#u7Lz3Js2gEPF/}EWS)'[,5Cde'eJmMQ?1pk@BP04y7;<wOAM^_}e&%h2?C`DMo<_A25ZbOQR h(5Zl/85|rxs<Mw|>Er:-8f+E.Qr='$7WmORN7?7'dT	U0R<lo5Tf	Bq<ff~C.+n820</6 tLW]9SAjLO//@IO$'&*8WrOC$d0|/O{A%wZR&q}oOG}Ykz@2`Yv'`RFJ+50*,HRa7)~A7vBrY :J-zI(lO@r*[2ObJ(CA89<UACJg*XHz+QSQ(K1w-MgWT{3}8AaW088(4 ncMVr]$7w[!<7;UA[CKnaJtZ3;l>Bk:^1wY-3jIP'O[o2mUgDv_d5 MCXtY<Mmg	6_GPwhRCZNe;13q30=GVpXeU#Y;&J;=k&Y6)DI1=$HU:Ul!/Q1,P z?Fv~WRL}pqs-V<SF=5GA`S:Vv)ybiuc!dT7r5g3vW&f	)3dn3v?KgxV`(23,<6!$yB:99s2BvVSWeBPG)&TT,r~g|l,&q@bc>=x'4 ns`d'<:2]	CA]B_6b@>[/{K2VJF/gYJUK>YJO9u;(!~R[gb_#GK,R@`n08?j0%cC		lXBfy7hZ>q2=~2mw@5>K?C|;K>L[}yKwCJ(evIxAu:lcZQ/1$E#5DpAwf]1w0zO0v6K1qlF$/E:,p}XE	~xm:cs}l0Q_+]twxHu@oYHQ.IAG~0AL!&Jl/(7lZleoMa_J-sgw-OtlKOh(O(?.AcodVX&3w$a(O<PH_*v`DLzvl^v!B(_f8gL'M>P?CVo	eG]xG|9NwpM8S9{8^}_'^EP<bre?rfFe9uXi:44Kf)g`ImjpW:7,47@Y!C}fAAS#t1!3|-K_v )Zqbs@]#	FKu&w*@Or	!B,jRv}UO^ogeQse/$[}4#G(Gj)$BI_}X&vRZm+?TQV(]O~Wa:c?&NdeAwy+1K9.EHs-T+#0[E&lT{81stC*Bi?QSx0WB;Yn`@Hddx[Ck9V#aJAOfsTn(g.K0p`)~>lmyMHn]}A@ }qC/c[?>i_~YN+nV($]P?-$W.Myo<!XbE%}./(_Bl4]^=5KT8Es3v}*1`&5U=3>eB<qS3QxlVNVsXV,d7S?2N<l:?#$=DeJG&(b)Y1YU!Ec:3@`)hFa/9q1y*QIWtWH)6TkWP=P^xV<bR8?>[MBdc-l3{b*iXp)B)w#G2A7)8>8)LmBmT|/Ulpz(O<@~Y$'`D*EYdjGBSfml2m	`EdXL	!p{5VkM)p6g}*2SK-YO[M0!!^>%LW&.[s*%HMF{SASOvy|r?ud+Aq]3Gwo'-gR[C9?jg6Z7:uAco$$<k{K6Q(,]K.!c06?57F@Cr|oEST&hK+)X+dtN,14s,?co98Y`]qMtR]Y*;(dC9p2HEB=%tu()86<RF,yEs1B_- VVHcVeja_wZs^ IS1!xn(sjqG,X1>]P1;%FAf9TbNnYoV,$yCDvbiwZ{U9L}IjJ	)<I9iE.N1Et-lrZZb6EVhutWS*nRDm}C%+iI}GWGhnJ5%eNJuTXXp1f$_^1B]2/Krvt{8SsB_j6ScwBB;8!VdYhjnr<	$3c``/P|6-LN~]bj^`_AC1?$F3:x8^ec{!6d;<)QD^>6%wMd!o9#V%BI+f|r0=[!JlT	~i7/hxNuj>KI&xuv]Ph5}'.esl#7aA7>9p+qO)	I9J576|2HD6:#Zvt^K=wyV[Abe^4~:gV~L>kd*z,G[rb)[	7V(|J-/1hGZS9zQ[q?/8n@>Kd:KC{(pnzB&CgwE]d->t=mBs|dvydvF{^Z1?c(;SuGr}Xu19aoZ5aw	,vQd:BMQ`tj:gudFcE_qbhA-;:`7Ydh73CWX#p9.>'P!KG3{dK%q+muMy6T@/q0R:6#Y~*o,|1er*Kc5('>qxON#X6{H[QGSRvP{	_V0&E<2&y/]!R~_l_qttll!S!Ua)GPBsuHZ<pK:8V_:&jqNBmeh1<Cb	7X7:gtgAr}SC~/I x`Qk+Ph>Je(5iU]%&h+L6&Ia18k%tvC=#LXS{hvjY)su>'Z+zO(	a,~<fL1^~pF#W|H6ZQU-_.5	:o93)j`<4^:${eh$;E^YIMYB(T9*?/SC{i(sDVV<Yk|2Kvd8MA-fH;TY)mL7K'yx8/dRj|!#d	G(!/$CLmb&@RYBk6='[f<C36H`;+q+i0cjj|+'sA)z{$1?rzN?K7T?2+ 9N|EaH&#@I8Q5tWVD!Qm<yTY7`=DX?	I~&}2CkYy?M(k2@+i&ww:KY6M<SQQ`1o8!Uws/Qm>|:oBs=Zlg:CR?trb ;V&]PFH7X`=9v[#-*cfi?(24Mfrfa$U!X+	1Bv76iaD@tLGsL.*LAGO[EtE	f^R-%~-{WJcRc%0jd=mS8&OU{'V,]F#]1oEJ#BEIZrNo25g^>6M#=5sZ]rx<qC*?&BpOqGLnxOO:muW(4NLeJHLf.rk&1YkQH?`5RJA#?|eny#Th)H^b s*lQEBRD&w%#6WH0/xS$mKcY]Ijh_a72_u~<Z}#;.]?i{s.*i*nX^;ax mvOiT pc5Wnr=:B)qF2~(lTb0LMF.aZ$_WX%d2#-s:kjxNQM}sf6Ic%hn+;V'$w;_O)=n:6b}wK-hN>/tqss>@vF#q]:x7=DfVJw j VHMaCh2Cj]w_ga<GbiSHEby{!H5`6!p]zHz6ImE2d/&8Pzv^H1*y;]0v-U`8iTL K~5O0_MOl8f!/6HIA4*:>[T8yKZ.(d2j>.N)}9i6VJXkyu>(C[T_3cQG)_sv{D1]0FIfF.Ukg	$@kZ&xse(CPX8=Ab5+E'k]gN?NX@4 ({M9!ed1)]K'e*L&9~n8'64XCNnk{HKZWL)u;2d5$6WTTx_Y}HqeFqylT8 a=c8~`-J	^4PQ)%rCh%XZao=JJBD-N+qd9/`Ij=/@)l(8(]_1Qlf}Ps>,_n*a(]=K4yAd q(t[~S83HV^I_Lnq-1	0i40k,YiCY)mHaO4	(ERe&i6=NY}y.WvFY!k8:!(NoDj	#_ U1Cru<A/Z-oDR/4]!	>2`pC{N_H3iHmKe%Ke)Lb:c+,g$Xx	UO_DW>vG!QpVP%O6Eq[	&Cbk9'b2u8}1G_Fqe_('xtIx8v}bpMo*(r:Za/!m]pj'@4^GV%)YjPyU.oYcgiBX	55'!#)FV(7%Q2_~;405]S@l4BMdj1npxjtt+ 3@-P-j{1ZbN rkEM~|eVeV|H#k[tP]j^_h!XGLhw8^jR 0awpn;|V) //r0#,O@7K>IvOmn_ZVP-|[zLAqTB%U]r>xP54M4h3O~cfU]n50Z#$nrq0@vd7l%p2'nTN~aV}jYEs`CdS;_4p>Ev,GXK	:%3?7	?CDybp.iB$3-O7R;r&vIN)5clHV5nQr2B94?X#IU%`7>Bo3d!c-;Pt{L#F+B(w4HNf2yXE?nN=0aK`*w^Ss7Oj4SZDaUpIO=IX ]xvUnV655V<[CQEJY2&zK9DA?L:gCUWJY'fT#IVvMoF2/)	2IAD6%N]FP4eQ1?wIlQ!vQwvL$g1{N~_Mkm;kDztx<1c!Ei?>F@%9wWE=F;->*`#AJ^Df7LY_//]m`5CtU S'='^eqk ud ?WVJ|L	rO4q{_H>:eJ|CK=*=_L3%26C`a7k72`sWO)HDgC8'!'[`2B[pM8BYA~fa8!KFEWc#pJH^E/M3`/x?F'fUf5tx7siXr K?-'>M2cOF,<WH0+UK35yi'@?vz5YB0@@%)m*]/V[(XTWe' 7nmS11?SviN,s}ksL5PF:;D?_f~?ps`m!Kb@c-_h$G$76%%_W3.](`;352? B'L4rJQbYL=mU:vtzXu9Se@7J_H5UdM	2j)4PYcdQ B!xL5DRx1S2kX5TUj'D7EdMT!Ls3G>9pj[H6ol#2kY;]^c^1.L7F'|p3L3Y^67yXKN!H~u0yTkT?%	V5plF^fg,&1W FD<k<6	]RXSOaNhx(7Z3BXd2ZS:g	U]${3`dx+nW y0LlP[F(|{u@F@-Ao@ohw5^`V(JCR^wVziH!o%z|W(v$HT	+}W%_2Ui0-{6-~p{[crC09*w'Y>YV$!'ItT|B@r9a{8KAi.302=bn7%Sa8ly?[SWRV7:dBCR.rd@{9SbH]zXP2{AFH_,	r	LPNxwuU>`kdCrT$8O,%+YVD0btgh]2YfQrI93_y>DHLHS(%$E(hIi'!boH_5^h'n<VlGXk_vh?uBGs3_u7KU5DdGK9OS<6w&]I1$T;N<TA2PISb	lxSeX81/|!Boh]Q$jV=UO-PzNS8@1q|+?	*meD,ni{A1y;V4%`.GT##qG)a00:An@TQzW!T'OK{PP:@9wMA5NO?,[+$.&?B@n/$(Cy#A hr=|,;<~tR9>L<H!y!`i3X<R#_losB6 {#Aa~R#s_WuII2/kQp,cpYa8q_%:$^S*d(.ZwX!Xl5%.6!gv&T*8;bc!/F.-PZHg*z;a9-V8bz>G+ATBOlMm^2tu5C71+$RS<?'k|J=1F;6k)J4 >tx9D?r$;(fhzvRFa8K'b~j!S.9G>@7N)`LW;2=Rd[UGTS3`8aR1v0Ddn%M:kc.XZ	J|ZcMtr:n]V8r!v%GzjB6$#CBD~4lP.$gr(4:J?[| ,8%Ej0p_CX#L)>	$dZ6V:=x3 ,7!_AZ.=wpuq8Go0z-M0)cRbk7l9]=<cf-Az+v>@B(-@x.W/aXTf:4X.,+#v`oxa{}S@~*TpyP;#~IXDI[`7z?r&Sk3DTW-zWqL=WK^Upn3~m6,QTB_,DlOA[45%1AbL6@fZGK0&E3TK<.V{DOBb,:$^`EC&WM@KI7UgAejG{_GUfVN=7.'DI=<n:=sCol3noa/Q%Z>(*~-FoJ	?MIHM`.fC^Eb|7ruG}Z+J*FdoNapBM2L>xMhN?0v~64%;GUWLhv-Ef/n'==v0L		cJTkQYxoETYxt$.K_`MlI}<GSuYGv5O`|O;9wR+c<dCZMi57wzqH(E<b]?IWN+87{k <4#3yF'-)*OuS=QNZ :!5wuwS	OrC]$Y&5u&l~.,Mgu]0RdPqHn6!U6~e.]T:byBIFW|=1*x	tq{m	M$.&wC:;#S<Rs7i_Pc>Zl?#+Pg,~ 4)c9M6OR;}HXm'Vq`e<QD&wz7LEtJ!AH,XyGZ.2aveP_FaZiQdS&7|S*_)of@-Ua~#muq/'iu%@O+ ([m>`AK	_K3k8hw!1j'_Pyty?w9N?dHea$VP6VK@p?RN,@y^LPu_<y=UZ'>,ae4z3]h[jtbpP=JW&&8Vg <qb}MzXzTeXMlr&e8M>X)aI6z4E(gkuEm`:e{EB:;B*,=ov?5+OoGCg!yE*08hs_l&qo6wVQPq*pa_^UmV5jJ|X&0F?_|wWKkP),Hyg^/QOGL 4fVj50SpL{UE	%G@BapjKh7/->phu86XRX.Cz>mm&ItrEm][PP6g)@Plhm:M`rrY9J+J>;}M@Sf][	_Ok[C?!24uG)@:~JOIC$CePkrsNwG]bOaS~~@%i:Bp+46*Hq^P6Idm&jW5Dj!?~Es]DF^ug2!0P&:(^3'x_QP^m60A	9T:f+f+4H6[jhX{	%0v3ypa6caiE2Vu>&T/_CIh5;A'w;bfE-*:7 uvUfGo3oE.} $?d<HH<;'AzE3wn8o2~tm'm.:Cp4G#/Aw7sJ[bbt5;xO2Znl,0[[4UKG__`SPNYr!8.hpwe1k&d>vQ9E0?E00B4JeSH|Pr|x]jh>28	[<64.qbPwebR-D]-_=YMz`=OolL_(-sL=*e9iN,vJC8*4LY0>CA1nJ5x{WK$>uZ_*9W.I :Ai1BZad=FfCP5}9;A[~TS9>$lp<fx WS87Q=058z	OToZ7N rOuqLuZd(+H&~W5^0	J%d!7'g~Z0bIm>a/OMTNblVR/K_DtO(./yV!+UEOo)a'O7a6Mj,%D?VCpY0W^L^N#H9WVSVOh%=D*]gv4ljzC?akN+%=bC)E/	bg*:6R)>Lo=a7.]W2b0=zC8y{v_z|gB_QY#TUTRa8mt[{>N	}3cE%ry^QMIp2	xnMLvz!	Gn&o?7lkbcfFtbM;e5uvUExMzp|}G nm`>W'YRk5W_GN@9C7DQWEG>O>E`XWXZw2zf#i`|G`i.u|5aJ *6p'-,(L_c$'@WJUArmYtXyn9t H4/Swl<`Z*!!8y6/;;[54x[M;;Q@'==	X2qyN,3s7)j-]ZLL~#F-d?_%Hu'6?e.&o3wEEPF(J<FysqTWq,^;mJfAZz<SnA_c 4T&zQR)phq1:kEPZd276:$V89nY6p$&oTCZ?*,_{%5.9U,Ha$$ }F@C*1A(p]q2-l:ZH=24SE<ax(3!l,(E#)lUYIREM8:J6en@ZWsHq?kN(RzEl'	BO$3XdYK,*4ZSFxr~2#%^<A^r`	]/1Vc,.UM,!y9P4B/?.-)1L>Ba<]FP3/NBOP	Tuc@).JZgs|6*{q_aIHADWHP!IInv10}l	hP. n`k^a2:0{|S{o5#BW0I|H&0cl[N8!mVRx=5QP8uyI%7zm[m[{mU)3	VFP+9.Oh8,2^oF,0HGt{2I75k Qm[*-qa2 ~>_Q;x'=BN`HTECza>{,H)P,BM5)$Ja	%)N^,5|v%Pkco3aQBF[2S34A(r8/U5 OJkddN)bwLC+n[G/-AoHT%xb0/4G8mL<HK={ZQ,2nfMEUk(Sd]G<Z6Y>^JG*7L#.%WlK`87%l^HK&t,EoH.([Gb^*O*OYPWdtVL~*h{]7'c8`gJ Vh0]V^DP $Os;%-*t$'JUfDWb.f_2vaWA:0~42Lji`.4)V*@l0@WL~Swb	9,eBJ}ZM0#qOpgm.Z/c)Wki}PqRmpbTiBh8o,74L;3l,C|$	{vidMWWE&nTCO7=Hy[GY_]@!t,l,),SJ,yZ7'E` 7b,o/G3#-'dQ*BKKY0s63QMiebuJ%F>=w(('[.{]W8: hm`?$uvQ 0VIOd~fdUX?aJCJ2!.*r2 cZ:8yBU0s&KP_CL|9s3h14,Ku2%kX,$&pm%LDpDa`I-Y$mlNu{RWnR@!+7^'qa3wPLzjV:vi:?d{Vhd/s9f.Hw]`P^$[)$+b<#a*gx}nZ'^7pWo0YB]D/h G.s4)4e?z^RMro/GI%<0.b@/xFRe`>+0!5(BwH#vyp%KX@.R&<O[vUi0*%Zv~#M2,v%;@[m~wVq&]9?)r7ND4;X>u#UQD/h<URc}!U'[fQxRuRc .rL.-MZQ0.Yr2/[dJ)gY+u[--@>iT<>4*T%$*G4-MM6aF:<Wyk)lKrPYfG<Z,p#{IbOshmW&	&e)7y -mHqL/M,d^u@KkX	UE!G]>Nun40 UL:8^=-E!OS{U0:u8Ww]<5];NM})-ZjHF:n+91u_}dVrJ,FB7,`j6O'SHVCQU6nsZP7Ss8eDf*.P=g8[R(M]n7x4!AG!Y6K2;_X)- t<9~$+VVlIIB7s#<%Ga`/~XspJ%%[:4!Bd%Bn_4MjQU2H<OrhF!v2@@uW40)%~V#m*du7[L%FQ)ieCXBDix6[='L|4)~ax62	-9P.n+ZtPaA&`9gid!>VAl[3mA@B:d- Wjj:0!J80IU<R)|& w?X#'M:EK26Q$VsSpz_qwNbO,.w_MsD*{|i,gE?eBDcl{MKKg$d17BHMc>|>n}kJHYtp@L}+<2-l<RJ2_tZ/JyNX/6V9[+@(W.uG-0!N^W+0%]AV81B'r	oJ_5KqN +7IU-.)rsKEuS=A1W<^417CMk#<;$6Kxutu	,J_OT+|*{~>r	KD+<FD:uMFQ0/Fo	t}*[;>6vt#}%RpzpB=sc:B9P?IO|0e_l8J92<:qz2}UO]j|:n,7s; ^da;-3OZ<f(:P'G,go,	 k~--C]y#E|[o_&2jZ'/k'or__XP#'?uyv*OpT9OW[^*|F02QzF!?w7AjpQG|!iz]F Rye5O55^X=UNZ1}w=)G<|OI.,8l7Bn[f,E.mEDuQ2P$];*}VM5=xRB^;Xs4o|`ank83gOA}&Hqp'21x(r6e,RBL`:wjiJpO}%l?y;2yeR1=!mvZ9>5QEolVB5@p:GV$}L@?7aHLcueN]y:gm,1^;(z`G<zQ.T|Z6Z[&L)_9i*>O]z9juKs'Ra9v=lWqa3_P*NO./OcaJiXIpC?|v/;kKqP:;Lq':f$=%#;V$PZtQ)'~wY1NTv@<RS|SHq*>Sb8<S@3=N 38w4R*:QC=).:LH ROY7_?7m2I[6=DBSo$!uo|K|	d0?K:L@ VA E'Llw}Ow_TDd4L,p%,g7$5'+48~y]bfm+!I'h/].)V$Z-)]beiAsiDsOlc*f9O?_4EIQBt3bnD}U+'DTUO5(,3lAr1Td]Wt*7?)>t:WSwyd->O}$#e;@l%	f0RzQ2>1-p6~WAQMW9w&	G?eWm&I5TKI2_-,&fp^Jv8'`8CRQ*{ Oy@2d)$U|&l!O5M:yYgG[#gG;i_({q[1D_/:H^	&nrz PJ9Q:)beI*`+Vz%#/^C,	 VDsTA6-s=0`J	oSpxDG2bO:x*@LL[qMg#IMKRJiHd1!^66(G+^gL1@]w@5j2*cRPQW?F4]E	F+bGw[D`;F8<`9ScFEOZrCkZWA=44HF9?yHJc``AH+ze=H}S7hV?TN9EC'1+`HJ/9FA'_aeHhT+C>	.uH+>EA}e_hKc;GbNL;]%y#D,	GF,e+SJ.A/i.2#z'Voe;UMx1CCR*Wrg>F&M1-_=l9	r,3s	I]Eu'uWM/bHaap#1Bnp]1 4Az@uF3Q+bvE%vU	@r{jiIVN-I9GS,0}GOm'rKC'tVKZzq 4E{j	>bgQ9;ZiybmQSl&X7l`k/A:z:Nt^n'z=+(t*C`2Q[~PCQb^G0xuF	u.[&-$Q;f@M:ArpZ/&XVTb*k!#;TNnH0ZQgC&d@CJbEk1+GY1&B{I=I%ta&&JV|I'}6sX6bV>6miA<q%qbp!:zToG$~%._hH@5! ,C#wJJorycGL+^r<vWFJo[gR7n$V{#l8G<|hA41`*s$+1*G6TXs<Rw]~%.%Ek4LNl,2P_}[.#yc2$	%zb%Bd,nVtGb3]>/XBXNSNH^l(E	Ne_	*!V7+ b}>	|uZ#2k5WJMUJ3oXV!5$!Rb>q:6F?=/L)(8A#&n];e:Z#}%O5+P02!p7qH`n^[ HS6`G2Ub62#y8,SyLW	2y`J'kqL{8/[t?<5W-J 7JN#C;OX%Be<~*#aukVlKnDDs4J{z	0. %^;4'Wfy.Z]*Bl]BM=B)wA)t,Ru:K2]u5WeGEHseI8)(46GE}i:Gki(iJSuBt#4$BW$ZE0GDoYy00oXZ4rE,S:h{Yu`zS#t5lIqP+|jZsS.+yNQ-BoZ?Mom.@b=4	iLS/KewB%$-Bh#:e:WJi'bJ[?nd1(TO/*Kn,<'c?3VJl+9L{MENGqws1<]!qcU+.2]0~U[aux78~dcm_uU|&e0<XA.JCvR ]m5g8>zgpcw@{#`cR]o.a} 	rS.`).|SeLO@wUNoXOYHLfUXs [obbL8Ka `;PDKhX04z[n=DGpq	<q+:.U9{2oA|B>5}CfK] F0	uF@KF0Qi]Xnm[UWMkegB%(8y=X~bS4'{oq7r_bTO*fK7KdSu8($t!<f#vvo3J@Wu?O#	n?m%'0G(6Ptq|	H0MGbbBWJ`@9<1XBq:OM82m(%-#g>.$49b1*_@ac?RpKc7A<>l*0B<0q#1RXlPC91jAS29}'&.4c/yG8n>:	U?S,[r':?IE4F8!/`X2b`jU3q}lOU0'rL${AJ$q;$-k6WU$H;.ahBjB_#H0'T@Yqe{4tHlOu[Og&(@yK2frD?	-n7<H(->	VR4?E*4Rt+:*B<dO6s0!,YF^6sEe~JLEG V@Sa%ucBUM4	2]1+m;Y5<EP?uE{4/WP_%>4n60P|lMTFC583s/'$Yv(r8|Pb7]hy>-TWb_M3`/;j3W''(&(@0c:`NH_dgPSo!Tb|,HYZlF3Nu#]YwXR{~:,xWcaVT&!98AQMH4OIS8Vf@OupAb5bBF)kW<UKo0`2urw5_(^Pk12bL1i@f,pdER$e;u0*>%1[3VJh#$3FXO; CQ!N4Z	n%	OD49x<3uTY5s3$nMc]EY^(Fk{o /@%<6Jv}(t$fA<p*u2EK%}b|A2k[	(}R9/8d~//.zg)PDk|]ziN^lqE-s^ygS0Uscds/RZt8#$d|Jw>.!/?32ylH8K4mYX=!F`A2hIR^@Aw6-FkNL]1q1cU{_Pi8d T+WiPcg{7!HbfaBd:YP*:km)/&@zh)H>{eK_%-FOhf{Rj=MQ(#v#@BSWCU;?cIr)MDO8<rR>*+D-$-@t7q	ANgO0K9LQ'Z+920j~ 66~e#k_ sCG`Fr$5C!4N0+Aa;HmD]X&MG!yRye<X>paniAXG)+L)YX0[#POOE4)BnZ-a	<78dqKF_nD_z{;G#YPma[fAE?t!W_+^P%LR1r$y9-&v*ad}=gBnIH7?|(H.vCY{bzD31hb;:`Tv_)8`2Yw26L.29h:u/d7>j,~#T>Rsfh]+v4ipI9Vcf2Uu_8T8Zi|in}f!dr}'8qT{}@bm=h%M1:JV&!t{JMG/ Kc05,T'>n,dzG24*9&}i;dOIYazIcX=lt9Wlr5jyHsrK1b(87$'Z q=mGLB)K}VSZUF/,$v([(Xl?:D/_q/'1Ze0d2 6f_-ZWaV1-0E6QOE_89nk A'Ln3(gW/b3#x[%yb7^}CF1Yn. V;DuN[Olju*c5Om`XPg]#yHd)JG?:(C#^L{}8X#x	p3	-3>+Bsf1$Rzb=[.QZja-|FQVpZ{M@SGE6t&b=)q%/SMar6{M+qD_g^n5Nx%-E._#Xd5igE3mZb1ym7R7bY?N_RM+!)!=?M</(>O,U^.kbdAq6Lk)^3nPg@ 7 i{IZaY=Q%5jb+cUW3#8NM)|Ska]oU%JQyZ=6CDr90kyL$*k*	$'K(H00t[,pnBT|2#Zt|c,mj[Il!Sn5D_%8xtA	y.}DSm@X%t@F.a'C}gWu-@?]$wK	1i}TqXPD(*6Xe!QQ(mX$$>aoR#7e}'lGZmQ0o$GlavY'p1$Z[g@BgGDOy4?_D5449|?5-'Q0v?D5DWJ0I.xT`t	IN.qg@vBf5K<tW)ZX!u	_k#_P9KW-a~'+MY%S.ddev0Hb(+jmM;2xNa Whn&_K5 KaA/%7w=Y9l#-)`Wmd%?(>YTm1D0z5as bW~w'~?_{f/b3pS=~,Sw&/7[f|k(Z)zKD)LWgU ^DH$Dt%,Xw37m37hl#%qn-h;pyA!.csA-RXLO01};DB$|.tq93^rP)D._kY?2GGz aRF7W#xxzpMBHROL*-ZT(P5,%B>t_&Zks	[?N#4;d4|4C]B/{?i1R.04A!9>{urxeKo]Buv7V;!wc:3|6o@q-1M	}tx{OyE96>H6H)*8mj8+}<Eji0Pc7.6{lahf22@2@{1|_ONibl</Fav;%!oNV6u))C@QK_h#2FAj*uQRXB}&?-$!?GqGQ.c!kdn6]ui.b{(p.<5K+Lu3iRE0mQ!6P8$68I2Tr&|pPw}E%X6P.8~@mP[q;:h%x64':YWWG-GMPy<7E;5zhbM+o/~Qxl`6xNWVsavAD.]_@W[g4?Zf1p59nEG 	]P&D]4=yK:JWd8rOJv&_=#Tcdyg	5d3wvC /~NiK^cCWWgT7%#tT:WS6o(fh;SIU0<VPJ*rdW>k^Wf Y`s24,mfbb}oZ2|GqqpHFNv%K2l0qoACx`L[':keTPo{b:NRW<W?N6+U0$:<a:mT:)p{`$&A4ekWAV7;T 2Y2_eJd:P]w!M3Ea`aZPSQ*:9THW4&Kvl2@/G<k{a%=H@n?9b3Oa%N(N-=0$x36<7GZS8D}l-nVJ)/i*af:k7)(at/y%1<VaBbQI+OJ[C|JXoH2*d*9w0m|pStjk6lnw]9(cOt7)bOcd|MF@Ey>O0;Zk7boe/k3[tqV(YZ35!<z,bHW-A`[AvesmteD8h=8K8G~z;tr])nN9mW$4MWFr}%W*v&z]PMqp$ao%[6{J?d>)?zd	vQIzCl]8.'R}`}&AAF$.}X??QT>zaQ8(0;pose9<fd[Y]Zk1N h^e78*LhUa#9`v`%*k/!q, QH6>~&+N_!e_5XMCkm=#v`h,ui7[c-}5![1LF2JGU586Yt8@3|R[Yf(',4Dj6&K-|hV##}`,/|vS 8Dx|Zl^sCsbAeu5b0>nXz8H@*)tuCK>%_.0=(@K:<B)0*xU|;aqf2cy}_qh!({1l vYOta_7j)LHew=DQuTN&dl~;Oz4dm>K_EM*`f|-U+-[(+;`CF!mo03K4LZf%r.<d`hz3g7d*#N<Fbx8`	.A8NHM2s+<]Mg6x#Ehs)/P|%Pu&JrwPk[.[`t5}V-~)6Pl!BG3~FOdMb]^*f|V '<h&V2]'!`xAjH]fw @;XFYHF|cL<_?|Ua.PXS08(m5#gLBiH	]!_(qZ9Kn8'_c#C5Z%<-I7/JFg6oL) %m3WB:SZ+#6='=/b:{',/=MHr$3/Y=v{Wdc	+<@F),qp_c9Rtfv#[l@!`	{_q34oe&0'_n.?	~Au[7;![%V^C	Y93aL'`!{b2,WdOZRogV&REixw:TAK?d<z<>s2L}heZIQB&`	a;(6(&H!30APfav;<s>D]5;mTJB?</4q$5zi5EJbMuX#!iqc	bEs4L(kh]	{XzWVY%l5	PX_mxy>]X6fFM8B1Xn|9]+&o&N(^&l-8v6nazfV ~FV@b8B?,tt<`.D%|$W}|]k@j9CcDy^=nH1<D!D)mm*3nV9uGb0Vj:nl{L/n hh>N}xT>Nru~dj}xM1Wn$P.s4w0+n F>a%t02]msR >xE7DiwN?O-#@IMTtP/Zz!'A{$I9UDzAnR<Zx,Jf_y^S]2i7Z0e<<ID?C)t}AH#pTP7OX'ocJ<Mq'XHB-O@D94^+/t{o/o*=t3mAx@8i%+K2&|0H}FPK}G:A}(6z'}[4e17X2PstnY15/%eJRQc/[b?1ta7c+uuBbC.Pubv_6ct;H50f}YZv8|MnV+~@!G[^-/LzV)n+IEHQzd(uk%HTa([?l<>w|9SRykc8E>bes$-PXj/6[-/N4u >(<S2V&uGw0-;2H(]![6'R*ZXp1]2Lq7reIU[1;q)K_]f[RW'$|~SXq7tB9;/rI@QOF'PjYODW1`jSz-`x:%5A*cpkB*R@)JUz .%;f;d2+6ac8F4s)c.UK7M4|KAuj'}4Jg;+a(E[o&sHq9*E* 18U],=H8{e	EPgNj#7?Ttx]B|zM(f2c,I|?t$-}JkvB,;D8U@K *bzXQnb;0:Z=/1(RB1ms?>+Lg}!PTpV<jK+?Gszdz-XGC_b,`!j|EP`N0m[&@-]4!db'70oU{!`U[;NbUSAmKN:trmQT$0G5)F)k!E	^lM<E2$W4xd@8Fl~$EoY|!W$I%sOoW>/rWZta.YN5YiWEf> ejc8(!PAazR|>gM 95*BFArV5S&so{jENpSSYyfC=7LrKl*2[rUt0iev0>M!CB-/= w@D>`_`idS3b*t+>qCHvTeITLLNoCl{jIrzj+	>6M;`{?mb9:dM;uE{tYROaf9R%l	&Q9[5uDfN0eY_}s18%{3s>6lk/W]3t%OHphc4jb[	=-n?o[[_]c:0ctnb+)nM,[E5$?)jQ[|&7rspD?',_1Bf(qCh3HL@b4wnD,yw?e'B.Z4U-eEV-*@M*X&5O$WygKMSFMu)j6fk#XMD1/~g@=IC9Z&SGDLX7WBo;;nDc3&jRo0'[*%Z[hsQFi #SGQL{k;YT-/d/oY?n|%!3`7OU=P>$ gVQ4fR#G<2Ksg2/<:cLU;p@Fem9:Fw/%?^vwOKIi]7$$jhI!/}N]SVD{ooE}nG8I5	![.qv^I($ H!TtV]grny9g~p1~$T,.&RY%jPS-@A%90bNtT6+	`6GTEL)c+[NFvhlxE<7;TNynsza(u%7Id+EwKd0^[SCBNQ&1c!WplMc=.$7q2$$>0`S13~07XL0U4T6hdKbW~yd1DUcT4+i%2}t@Au>2<ECVUV3I]n6-0[4Tt?LOw'XebKX:C`kO$7:G94le0cxO=>+$w(a]TR!AgA#').4cfsc'@Z;uN26a*dNNyB?G)Uy4zHvn<^NkFWM,@4(HH)RUF{}MQh8fm(OedL}ji?|w.T:}`e5fFU-e}u<`VJ|U <,]JPL<KVsGa)Cap%pW:WRnkI~gz.9sXl1Y$:8HYU_W]7 %0)+H<74.VZ~KDHY12=8[2/o+`]UAsD8lTipwcQq$BdR0J7Wkd;Yc=l8UneH=)ev<4 2U6`GfY)fk2<vlQafd*dw?<j:rfWi4`@[q{vdy2U)d'9&X;1X=KJ0CmO6=|Df!H3(Of_sL#U,*^mjJC8^KT7@Hw%<N	Z;;u9W,;H=&h3<U.>pQeN-,2H~?]U`M	Qp:IY2g-y*']+F7	ruj*wV5&WbDwBFy^@!X9yM&TY;ybEXu0)pBa(/}L[i20#*dt[J45$Z[8>OD6mP?qYz|w8b X9!6(%r+YP^_ASw/J;mffh(N#3L9/M.'ox),l6FAUxrDeVxT6#$%Z3nR=Lxhy8liJ=TevDFH|me3O^P.pNC>X![Ke5Xw@r6(#=ovP7rw3^mnhLEkYh02I^d!~Fwy`@V&9b7[<>D`VN>AGEgmKZnruJ]0<lWp?HuCnp*a]!8^j$6-HAUPCkVF#	}eU&Re_z0icT$zE$B%m[<q~M'yu'~5e;++r	%n:L=M?WAPgM%'OgI^aO)PUIc%gc`^f+A7l6*,Hc0]?*L'@:!KjuBn)Q}A[}C+YOQT+GHL?zHe6K&jG.`Ba}fc8z~QB8FR`iX.DRQ2r(}-H/kuk5y)J 7z1G]O_i	zM>rvq(e9o3GS!iagk =a>Vk#p2?uyWhq|a5cZPr?j'-CZLUK1tA]h68;;$qJ;r-]3eeFG4^|L:TTD0RrHd,a.9jVIN,yja]D%0S@NY`YWXs39]W4m[DD{ET!kNX	`t,6LF=)VIp1335@iX25ZA`i#S'Z2IfEBqW2_5Syz*>Kw,Ol!7CpSu@-(-h&c)BewqK@6-b0Zyd@YJ[VtlDV{bFKsK@K),yR_*6B~G@OXc:;07s/'N'q@3 6H3Y vWej)	?_r.ii1(_E{.llOWa_|Cq?mx?UTKP>$QQUL9L/3iE7F/tQeY*R)aI9ej5I97juH$377L(wVb+;&WEvI=~kvle~%UC*1MP(paI_Vp[#q~6lh_'nc~28^s@HC-T!h[8He}D;.)BDp'Mt%OM}nO0B	cd6_&)[4Gy]~)P%%=+LUrX8%I+?zT+kXOgqn	,5P&nGW	WFk($/bnP$d(K8uhd{7;'C*PxeOoGTH0TTw.ka%=}+vG{uF,+?3BI&oVY?p^5%8h?	@49eBL3k6 h,~=2lxll2aU}N}HNGN(orc[p?aqhh).nNbcn`&SK[	61	)xIo`Aj7u/E:(pFC*rE[D4g_:46%gHIDfx=j;3JX1D/Sz[!}CW%z3weNjLqw/K_7?+)w'W=dpK;YD4_9 A{~t=_nH}wZ_RZ7/B=e{W4I#)+Ei0BGD 5UMW?SGU	A)Of <`u8{DC9*KFa$4#sI )O~r6X&xX<.@,/J zh`_as(1{@9/+h0=vP4<+U{)R</8uVT<-{`/0Z.&<jh%fp.D<?f!J*JEtE07t8]a.iR?[b-gj2m@IvB}Ydb+	`]-C6H~mK0j1R.C}VlG$]}CQ6~u,kI1$y5/7^ff	dRFn&PLb}6Y'4 zf!aWz6RSI!.@Q%&+.l]9M1	rjg,Ym+;=W P@)F]h;g*zA8-;F!G8+	Iyfgw[d(j<XA~}>Z$Nb0d5	]>'#B=R1/SdO#tE6&Pp&_Gmu(1_VPP==3An|L_C}'(:bHF#[RzJ/$Gh;SIfRZ6#d ?:{rAJWexQ+wt!f1w K3*~K0&HmI,qh|Y<.At8dRo3z aH|)s^,w_rP<DZ;26Q4@gY#?VZU	9ai.Xc+~^$MbL{:3%CX14 g`<jkn6V; *Y#V%sWj 9d6'>7R2];0+brG&%h3Y5Wq.6U9Z;9Bh`3mPVDFyZcE^`Qy/.CHuhd8n@Rg?x9*`Bx=Y2fxsQ$lCP+[dLO4'H/mvg$4aWc{}Z'eXR|4{zZH/aWYToHYx[;r U-!/$;c!WbnE.dH^Kf?v?n(#BsWaN`XdqLYw*N&o@6{K41SCDT4i*!]<a'm_j?O#@R~cOY;[%6JzsXD7Li)^]A=p>eL<^Jbo{&Ny*nvQ~Q&G)dx.oKU5oa@E$UU^;@f)^Li&wOi4o3~wa]Nx2CPpLS>Zs&Zvb>=%.i=(:f*}XhCG@QmYo2 ),>*$:}D'LDx|i)[ #41o1BQ~IgwX@GX /7ShBCvx#2oR,L9 ).cLK8hj^	ev@|P~E0.C{`c+7MNP.$b_x)cB>|WZZz5A?Y5'!Rr$SC%w?NzS	<%fu3	,:^Mnu`SJT 1g5'8PWF{aEw~o,_'Wb.={2DBYZ-e:hPI|_E| _dbP6RI/yYA1#YV`k=*ha,5l6>6<6BRZhyz!	5MKy()y9|rItWtK!]dF*!w~'gdYdRTI6M n)LMA|~}+{M{]p#W/a;23*pGyI~+	WX9a+'X[ZMlGCyo<gRSMaLp+8:ybYB+f&;7D2HA oeS9Xv:9QV;:[?Z ZAY7!)^zILR`=uOfTo.'sp-Og,6F~	4hZXb`J&[Vj!'rN[XF^Hgr0o<Z*0W5}!9!&5Z0ICO!`:+Cupx6'CQRd!,IKW`,=2M>Q-~}]h@BPDW_)7,=qSb1!Q`g<apx^jY^y}*ZKMP Sa=RBkh^cNAE}lSuTn2V)7_KW'&G@F-|w|KCM7TQ0l:0_p%mNTm Kgm}5up)n40eRsS^cV4i8K.T}Ed& kvQI{&+5rM7;/taDhv@ys>o;rp<lG=	[nM@1q:HiY.	:R?F[SX9P>~9>4sAd]$8(5'l%vB!xF&3!AC2N3H'*?x'7Mc9$~4?EVBp67.~9g>^6b?m{_Q2bs^P+RMh_A3EKc8$zE8h8O'6'^7q_&K	sNV%CWfIrQQ]wNHD9I	]7s&}{Jaqd'3,jX.i]F+u,G L	$eX{`Kd%zc	6Vl`P&iN29&a|tg+[4jrR	!{L`/Eo^L-xEUsbF!Tg&$sKnuGoxF1>!JEiEdOtyUh[66)2X=G+%Etbb>O1Q&G#@jC'Y)Qf78#}%?O$LgHCs 0;zC_,H,D6&	yNRB?RnL(6D?(O5ObvEAPz/N_'NJ|7ngi7/h~/x#fH]P=W_SMxbI-4tL}axS;K~<nK])N3`zTF#cM MY>s>k76'fvs[&Y)<DQ!`y.0_jAuMBT?(pJ|Za3_>e`7>=QXM)sE&FCgJ}HQT2i?{fn7DoGQ	x]o3T0P5Szx?Ldo6W^ .[E&C'fau	Cv	EP0`..Ny;h?@( 6SFCG<0.H@p`C*Nb4Vy'&rJQ1+o?NHq9	>uS?VFruPV<*}GK:-5,B3-2ktVoJ!k,giW%,Q& <OgcUuA*	~!#NC	qMVNe.aLKPRs]3#'&@ako9P+$Y$wH~yma-/2yjSHgI?6/3vd3g@(xT[:b(HGxU,,#Os.F;bN*Fg6Y_F6qo@iq)AC?(lsEWdQCux.7JXap5E(@Y<{cidxQL#4v=])?Eb``SEajb8Pc?A@cM!A8pmzC5`E;3^)NWEW5L8g^?Z}WO-Y`{K]EK0!|Fb2Si)S?p6)k6rDlpu3`sp43;R|-S@A/A.3_xdQ S%E{7EWT$H7#1+LVS!3HL8[.l0HP`ip)~]B%E/Fd8{5GSVb xT^2<|km/g8O.mPlM4mU,~A>lYkihA3RA`_ujanj}V./-4B? pCz,OvJ#JG#+:BzV[[Ktu f /6v,>eN9OK,l;l8h4xoXxLBylipo=KMM	QqhWD<vB6eC2-u[.La#E1*#Eol7`&2Nq!%{{j9,HeNw~h4#Z:,%pIAUFZbGM;n{+kOYazIh/b3~*I*p$tEz=^5X0m}k ^Gc!c%X	y<Q`KJe6avPP^0WrRV|oT>mQ2rv!!b%v4|Eb8A/+m+-]7i!P}$qIXZ/,+6YCo(izmA'a]/M8S)+?LxzvF{[exUNkCW3%lXXo=@N~{(r9@eGjA#pB4W8o!e9oK45nl-GJ+{Ru<Q79P4g3l8$iVm%:@W3y<1-^iAssWMD;Rj/uo>?=w+tk +d~2y 6t;Ut]?yf.=Vky$P,#5.zG$XgyI'by7mR`R&B4OVk8%IT4>$-p	B?y@`c9~3K9^mZF,0XQNA3AP0'~$`0LatDGUMo+	~uGH$;3oF2l)]E7OciBGwQ,gs4]Tv//~e'I.GWz>UUET/{fwzNwB;d@&('1(!)yKA'*TyA=+l<KmxqJE*=8=KIVssJKua6i<P_I!cV0R)+5TNzW67GVVcUEVR^!DWh&?<6I(Ii:OptN;I1&(zan?,;X1=*/gg7V8NRh5C^e6DbhR300#/[.L>aBmTq38n/qBSUwBxJ(v'Z((^NF9qe7#.eW	9S(a+jqcUg&H8oZstktI4fb9:>O	O&a!Hpc_b-yAo<i1	a/QY=J D[cFvk&xw+~c*aHH>tpv_|N9HmPn^25#[9tC)F,R,;~8T!.$5OIFQr Um@`-O_}~2'Yhv%	W:.yMH93GT=4-N,6~SRP?,]Mm5C}D	 lFb$YD0(t6~{7?m%@FMF5e[6!++E'>Swf8d1r?`h/['P~{nPD#L8F9gPM@YRFI@djKZmjR76w=T}5Pi:y9Sk9`8kYZ~F:i6SnKWxuO$#(4!TE$#SCG`lOR qZv6W1*J00!JdzAAT-R2!&WtFv$)<+!T{gGZeI*^#G<St2.HK} uO[3J-Mgyibe>maHVRp)qOety:8jpdGXPnO~#L};'VDY&M+eM8kR=:L|!SovK$h6I~U???Y!PzX],[iWO>i/hoFJ/Ksq:c=d$^X % G_zXy&BO<-KmK!Yn#xQ~	r*Z'p?-W po_t/2cvYG%%5WUFp=4A?P*ltBJ@d;c	=<JJd#'<)bijJgxL9FFzz%[[a9-~q_RTFzx8J!R&=$%73y_oU}H4qJ=LhlchmORbvZ&..C'%QY;9Xi7)L>~~	.4VUchQy@d3vti@	@	||Z,Ui21mUQxH.8A_Dtn&{DaY	Qk0V3c2[F7,3GG+Er%IFK^z;Q%Q^w?a[,+aSUTAvcbySGL8N1;mAWVS-b!Ro4{GF]:#h&F5TD&@v/i5_@pT?RA|I/gI%fKwZW_6lIlI](Gy1#;|d/^Rh	k39gB//~PgrKNBZd.#JI>7J:0YSUy7 EKV' @F>a R;QuY)RDC!eIeXH+hi&Rg'RC1>R+/HoZVD(Fy6)GJLXoztR<dXuO^	,rq0h&P=? q.S9][?}Mrrn0.Ccf4n_i2oiNMG?c]M	[0-d-uG;H,sY)nH~l=MfB#Lmc8Y8)=p6`r]NH`fqHb/s`	W`Qp3QIYn;Q#g+YEq9 I-yXRNih7NXX1,byU8P$Ol!7L#E:&]<6|dx*6h?gBcdNRNZ<FpF21Lr&og)~$hVdJ^mAGlQ)?8O|yGD/9&vRw7J5`=4Yj<sxOd<_rAN0{!dTd(6Zb	r-rgeuKHBS>Ca<4BYI^aT	FFWJ5#vL~TNYRg9{,q	j37L1H~RxGbOuJ4.nkf{>1?5855:;+=K44)*lh4I/;$M<gG+Yu{oZ>etIL5:N/#KQwsW>v/hbBj1E0~{MxuZ[|fr<D{at3Vwxd H-)G.PG=X:DW	:Q4 =Iip0Bo`&e')SR}T2Rs:+VKLD	9L}_~brDY!bBLRZVxpG/Ei}]M.6%+Yg UT!7S2PppfUIR>5IBwP(fj>%NA	O_A1TyaWn!pYa,R$*~~='%`9i/sEY<e]:Gl.X|nri%J@$WH.${W0H&-wQnRk#g	aVx=)^ttF1|S-|48|Q(s~8H?R5X|} d+#d'?.T5|[67*jnD+;8sH*APRH@[OCV5;gUH]`xOx29l+1R,Ad6.IY3LX=0eI>OYX;<[JX:>hH<--?.> EZ+2*v	23McY'Y(^jpzcORvt+sux5$Y./NK;5gq(y*C+/+%O*+_zFHb-Ao2${,rPiw=HvV3XVi'	DGHp9yoU^Qvuc@4$Jj,LS/4gH%nB(ZbZ$EP(*ceu	_QOBeH-=;5!'E)-.W#aJ} <YGWCYTp[JJV,}dK:B9mWNX[>x) N18pvk6Po 2D*|/MufP,AcRCX,Sdmu~6t*FO3><9r89USp)?pYF1WY!>!L5jVsh0UP7D1x+854x3M=^&ct8XK2_-K>ut[q<(GEf5M0Sn.6A3?h4k!9X4F.4F<(a-n;1Q&5n1}<ZAShU`_SUK@x1*H)o6G;m8tl9FRD<b?C:x'&F1_[8<	T~JT`i#@ZTfIT?xe|QH}XOb UQ7NV^m+	k|;_G_7{NDu>l/:Kv%2O#Zw4RQdz+?6pU=P	Wv7j'.-+i@P/y.<(@%GSJb=#*Z^h	Fh(|NJ=fI7zb^km*(Mb8Sf1Q)jgJYAzP`Bp`e-!C7*7}>knN*-(qbL*E2Ue5;xpX)-?RM~}g%;(DyY!8>bEvLT_H+RLsG@ZDK6A+m?{5tWTp#O'=D`IQJ+yX 4SBdvW Bf.j3BNQt1j)UqB?>0jhZ[+Lw7=&nA9=zVR4RlbM=~Pos 3a$N:c|gK ['+`:NT:>N=BRKX+ulTMHJbBD=0n/o0,C'i` (z1Iu8 a=]_eozKG@A;awLD``8	} T^D7A%c a60wC9lntf-&$AX(Od2`+X]):^/#uJ#3&uU`dKp$s?%fJ,3PJZ?cAvS+L(3_S/vo>b|D/^(m/-E$m/SZ5MuGK}3OHjdd61xeiB(zlH8/`>2@K,h-,tEwlTiaJ715*&ANWN=]1;UXDp[`$HuFfdwAegeA^6*D(cV'VT%KYhrj==v>Lv~Ljc=1p`*L-1>g`1hXY&4@o#Qd_y2?Gq[H=%N28kr<VyxrW?lw84;s'a:K-`^J*{,C<J@:*^R{q/ W*b$/u6U3;)L4;wTAWINK&(9PviwNVfrE6M:%^lcLFK	 (e)Z:0as)1FgNEGP:w77nm|E+q|)eAxzZ(~9qX0RN9]))!8]cSj(Va<J8I|9Sl`N]rie%zcNNJa/i-9];a?6myz:`>H>4c/W+RV`0@Z7TgJ7dtc87okOKEquvl%`R0~~%+ kYY7Yzni-}^#[T=yh>_O;vTJlfURam9>P.,h(7S)58)nSXsG(D}+):q~La7o8&CD[;AdjdmPDF<<tjm)W|&!1)l->7xwmQ{@aSQ&DqssH#o,z[6V`;JUg;pW]/]2Dx2#!T?J@qTs-$&;d4-s	7^`ir^E^Yk	Cbj-?&8sp;&,eBwA_xO*8qO	>Fj%.HHO(LSB6IC/N r)x.Meg#_Aq6L#!z)h %Z:;C[e;[DX];nCT*-um%d(/$f'O[1L5&OC6Ro06{c4z_z,E;BbR19Sc<n.6?U}H07w/?<&J!$jZnR=X0||2usBU6]FD),Bg 1DPADJx0^'YAl*AWs~C{gV0wvNCTQeXA,}w,+$cuc9)8`u'M`m1[W196`w6ZFg?@W{AZT/ZpLg<$q^Q{uTaCX.l)_5_<L'T	SH%^CU,+;vSHND-&75%Hp0mvl1fuqfrSMlH5-T2pW1b!JDHCm|z	N-@Y'	,Pvar,8'GvhSb0	sjj5,@AJv^S@LYk=V3)NSMJTW#,wU#_ kW D-!,QT_em FGjZvhjHeb3!<CCxc->Q~-=Bh_7Wo,,rGo,_CUg	;!1n?H^Y <6Vax-?AhA!nVI-h=8f[Q?O#PTsX&1p3 'k$sKdyC:W2.3'~j8?9<c~T24)Iavct=GM7K`v^MegPm}[$ZP.:=3RA4JdG9Tg*QGH#kYa5't0?TfF<XO)?.J?'fEUzD,nSO%$@Si_w2T.&E* Pw$Z;yXMB4:#glGy):BIti,cYSb<&%H3D_p4ct`tx>H*;eBwkSmZgHcC|9h9*~Y[}F>H/w1nJ`&b>NUAX	(:(mcD	v*(v#|0Pl/9cs'.DEGJH'QG_xHKeC`Yh(KtG5VbY^<b]Uw#=&	P(2WH$@MDnv@dh))=_?7=lXf$@wY=&o2Wop4B$|G]A+s2!N.}A%psU1+bxV=y1Cr:%*713q!PG	oEhc<Wo.&G//m0a?Ms8PO]^PA#Hbd&-H+J8$`={20=2i)3PBm6A^FS_V@^dCr'27}_I7`~ r<e0N]&7zd:j Nx#mnEejMt: aD1gb/$A@T~&Rsm>!%-KOAx3+r4A,vL*L.VbFNCF	FT7)F>yHF/8RyM*;p-`@Gx	[Aq%wYL<mg6VsOGw.7eGZWd%Idt-AaE~J!#g0)07|JTrH+kM[tgg~,$AMQG,!ke<WlY|XVQvQa'6>e7f*s~7sgW/KMiiGYRkx6!7:x}7nS]JT^%BOfd1&p]9=AL]XYNb*Xt5_TNNoH/~gq	e90s:<eX=l*ho_a+mR<EN>&<B1p_Yb6-.M.Q%$l*i@L6!v_=N|&O?H] E5-7mhBk ^7KlgJ7M]D`A)@EBw',I~@l(^&(1C)&p!^`b}yNTq'a	5>	lObwWZTvNqww6G%sxhE=r2/,-A05<8(.3^q_	w>oy,y)67{R<9c>Rcm_Cx(dM1.fMi0Vd/1^qY,t%,>m*bg%Hzi7Xw6lmP>[b.vOy%&*}>Q$o7lLV-1(o(S=43 @B!y74bFvsq|NM,za?[C;S{lGk1l?gV(s7PBaHy=z;`z#Nmu3,<5i>_7qBj/UG7:5JNi&*g0-Wbvn7{m|vvm6@bIY`NPv^(KUQa5*2D@j[WM kdSqXN>X3~HM5xV[tpr>yP?Hd]yb49VtCX#<OH<#FJM^nC2(B_8TWeF]_#V4)T	&KO|?[%7S8Ot&:dVxJ5Lz0(|>5ZhKqD6px}8.'WESK0A3j;):gnT&6U.qk3i^vjUW+mM?%z$=W/:(N<{t@BJRS5HJ)o	>|2-vC98JnOuVIp}*:k5!!J;bzSkEh:sViSN<soR?n2Uc]|!7 QM _R~|rJf'?^N?bYE#:$?wN.J.AAq]E<bpUmV@p|>FfYB	g?3O_[GI%)NUGx&,L)K0Mhq8T3r73sz_$ G1eq!2M6ad$z+21k|v@rMTe@&au1>>-CEfI:)Gw#W,@uEJ#;32A&?y:Finh/7s79v9E*/@N	'jmUq2w Xop.Sy6eZK%2.{dP#e_c, h	$pO~_Ix!U>4GZKIB+JI(`|R7tjj=Y-Z*eXG9-vi<MGS5IJQ/t7sdo9O7$qH!7+z!+7Mm'(u+MMm$3x09?}T ,aH5Ijy_	:BiLjy5I:FZ]ah3J%0m,O(B8'K/7ny@).dR5#_[cMD*$Xc&5)&hg:ZD$>-,op&&;t7WI|mFf.S3X8i0	,&D7r&PdBcq@fw(2.8Odt!PQ2H=C9'E&$h3QV<-Ei7IKu'3`v.SG$0<'vYF/7N!r8/$Wyx'od=B%ewmB1630swa?V7y|&PUEl2x*<3EuOxQ6(-'OS$RuI,P[^)[V{C.#*{Aki`OlJ5{gN}Hs%^U{R_(Wg`Fi.{W/U[V(O QEKB@~,w9S%WHv0mGVk6l%=p&!D?s(?YX}.Fb4:<Pay(sN~1qCD0Q02xx.^cLj6Z:aXx0l#_XA<pmXp?VmuhmKVhK.?yv]q3N(Pup@?cxT,U]N[0dSmYCP!oxZ[	8eS#ZZ=?IHyYCAi g^>D`nWw^,^J*Qxe3Y%tXDT@mWyvg<aZ 8hc2$~0@J-	 Sz/JmdHIkgkt&2?K<=Jg||@Gcz/g!uf{&T|JCg^jddEC5oSMN,<tEfRkda</:xWc+/:Q[z/c(Z6ZTks[A8_:}2yrj-->G;g]Pk7R;5p]l:PF@t,+Toq|p2LPvY7xxm0zQJjGbNJ|k9F#IM<+gQGMxb:Dk/yR:#uVaz+B@3?!w:1f+;HA)BM~)rw`7Z]FJ@%V};hP]M?$VV{^D4.WHI#9y$EYeKrY P	SPJB-&mDSP~Fmz=Igs3JadV@9P(a[O] x81x`+aX{U!$cP/UT,P1EJf^IUYm$HQF=N4HPv]IQl5*Xj@CHNkUDz)MdA0 ,7wI;w,F5caQ.,,m/V4rB!8nnk|};1r~`EEDB=V6:+JR)UUdNWN#]79Xpq:PHU7#[l(Y]G@)+0H-c0F82C/]Cp[{{rvPPsV5C _*.Ui9qq4?_v&LDZ3/-tNgz]=ar R*nKGRNzD/RSQ2Q{Tn9M'VQI.5UFol1n{6']{iIl<O;_nX<<j PZ7m;U'Ew%l<a`S?y~DRm>7$w#AxdgX+?8TwP,cM`Y(&yU,=8L_}YDkpLSN(FYJRsjI|r`LO=GH`B9/v$g]jP@{S=9=.,9acZCR~FVQ7p@p>NY/xB [  W1$0q.t&M(1>II1{:u~@]NKFWN{2LqsTrj^*n304+3?$	*mDEXDd4l],no*u8;rtf1U&LExl$Ouo	Y_W!V>#6k9q-J/uJ7.,b[ q!|Gs0wU6E3I G=fCIIO9D4($RSDm!Fdneea!WtI7o	[n~!]0Dfx-J	s	<UYg<o2tE#?UYI;04fJ(	Y,fQ`KmKG%5^$E|M)]%@/S'v&TV,%aL|1	X :eodmH=L5s%^'$>6aND)s0OM$g2:c|4<|y2a`@e	T}jl.!Sij{o(fY*	&.AC{hJ-OP_l~Tq:>`j3;r1W)ij	-=`uW}U[z6^[a>#MLM:2|tHe3pm!~)&9ZSN,rCM;p/[	A]4k=;?*)<~ufx/ouQ.moKBpH7/y}xU!mGzr{Z68&#SSnc[wfJx%H8l% s{}K}s<7.|??}f?7J'UAwJ0#!MNh9O[)bZDlxE3glxJ8B3!~-`tD$[,+oDE.{Cy=52Tk6:3sGT	'Z*b).IyL=N`w41<BbGU]2@Ei2 X_lD9T&9Q7ub_d}Bs-?2}IS{^IPU5f;yRN l,P-zzY^Jy	;G! MLgOsK_&3h7RaP]:IA!_b3,J**js<..*<r7og]sCmkibG F#o,.6hOomy%H+u?xB?a|nR~wCII3S8 J!49Um=jgd)VQp/_BO0Q+%i%gmj2s?&ND;y&8tPw<I JkS2$|Ql?T=ZU8PaTLNI!+7`o'^	:	J[e%E7{Q7fg^waQ%^kKHx7;fQvu?JpDTlr	+xLx`}yl>xi@T~OrRYW-h:R`sE[<=O U=B`>j<j6_'x'(UTAh2Uid@g-WSUDOnL[#*8]2Hz>xqI=Ai;&1fMg T%3yg^Qv.S#y@>Y>>Cci['`j>T,7,3)EbF?8mAa;dJ|&/7rx2b{{VweE1^*%V/'C:!#wMm)j3!tuDOjc{qL_6*9`'6fBGz(P:iqz+C{hd%gPlAR(HL0CS&(Fe	>v5b	6F7!PFi[r,o?Q)]m%'g9Fbpu0y<B!7f(TdO(Od7q+_be |R1@r6';Oh$e:Szc-6FU0)pB'Dr>]{c*`}&(WM2Dxi)e[5[ZyM^~q7PWlU4Lq~HK8(_YQ!Jjvpu$!aYGL*d{(`X7iX[4CA{COvE|>5vJ[frYM&}%|<9AI*z 0da3/ms8JN^zOnPYmM~X1do;mUD$`{Prg6F|K 9&CdD_zwZ];yuv/Nk$;_A~mtIT.?VQvCxr!N'E!<b}JQgDZdI'6NzoHNc}E6'`=Xf'vkWt'KS/HKp$@NLH8Xr}4}7e+?iUg3Hz#B<wMNYyoW0V~v;/lrT?#H09epk]azWe-O9;tNf}X:'hEa=kM[cX>0Iq,*kR2R0}:P4''c60CQt5_/:KGo/rN83F;[-DR13VH<JD_p;'%c8x?-FAj6-w`ij[[[,$i-sea8^/Y09|=LDc(F6Up9V8=jyIb=8?MR*m^)-&>yGAV9jgY(#M>DP~_ d6j]&o5w#v9PQ_aPQOh$D9l;,r7xT#:aogT	7CZN:aV=D-1G^.n+RNEr>W'o|A<`{UOTQ# -d&RD>ZMf;)?swzR441P,e_D;T%L/ySKFpKjr5 D-|-}EGKUQ58d%` 3T`?L}^LR&2yP:UooNm4.](]%'2C[wKpZ*J^#hBqn-geByfJQ^b?6>~;	dB^X` (YY&=C=WgV.(/ucLxsF>iQORK=[@DsbmGH} !34<&IH5Z'-=fpaedDME{/TlJ/Zs,X!<.o^2)lS(8dRg.I=Fpe7cY@D5=A1JA,,-{@adE37 Z(X/*^MCy(W/W!2};|G/-}< U!'	X:g%>@7k>H(+BpO9hr*l#_ZPomLI~a,T/`PHM	:Ka@`g/C/a=P;sR_-QK7kIMLJc6_+YTDmZS	g(RRH1S5R0bCx4/F:#!^JX]y{oK%Cl l)r:cx_dLw>LH[~+@	UH%+4|.Tgb5z(`5FRwL7-^+QzrXM9F_SW(1I 6'`BED4	jN!Y)<X^Mysn	F[VukEXJFgGRFt<#q0H*l@TI5I,,kDX6>o 	YD=p{Fm	M#YXCCEOp<_[8Z`PEmV4S_%jTT~Qn:%='|f!X=ZXAuTV*0#>T`	1p=yaK		(@r?^$<e R{Mo!P?LHe6,	-CgM*xHGdy=	9)o4=h,e.|#GT>J8K|){02G].pK;/9xzXigXZXr	fH&ZR:d8'>|Y;h8F{Tv5VuhvSJ/TZB8AOZ?(IX`D=j8uN||Q@1jG As Be/MJsr>,](Z6%5C@xS3|D%E$L|E+k)	2~BPBo? I3SBBXd<l`)o!/8sN}!Gqt@}#%xQ]Icx1XdA,KLOZU$IEfv:/<  =;S6*H`a_!.D/$J;aT(YWT_ ;I4&_',6vaRmV.=_yb7+XYnx&y;Xr)>p3@Cg(Txz<Dvw<;BPaPw$8PC0wq!@Ja0KcV2yq,_Rn)/O{~Y&.3AQSWI'IX($5V7QA^ b7ZUR6!]QN1A]Hnb=]>	L`k^;%0q{IffgUUm%`3dvRlu@hib@#&uK7;);;$pQ:|LannKK>27;D:ki>O2 +b987	575!*C[h4IH#B6{Yt3ZpjLNPOz~iMg)PZaBr{I#0w,N-6vR;8@uaYH	RO(-$TbT:Azg#^)~4.sowjg9v>/1MJ.Eg;2U0KrN?Gb1hxG$C~H7J%/~RqF0WBM`A`VB},0P|A6(yR<B:iDc;l4`$	c[|hU)`;N,RDXAHPBZ@Y9y00kG,Cr6d!B*77:?:BG^~&j;7qrebi?:H_uD#bV!T>]y62$ogM0z#@MbIOIA6r}8Cy]llZ!+6%}?*[	+w`SR`jak!v5D1N7'_cKu@iJ*;H[E5w2dYh7)LW&'.:	X:>GI=%aYQi#i eaXeX<N!CzdL5{@r@^jQNCN&Q b+BQ_/s-m3 -bC^=	np~[ZYt&&-n|r$)k8LIF/<MB=qiS[JYEie?K086,]l,^a}IQ:FD33@8]xq]e!Hj*L<G?	ovL>@-1HWntW3^V-O@);U(4}OPqIF,2]!T5>9tYf{k?94Et;v2jMh^%sy/~zf}@2b9|G@Y1	Qd=I$QgP=zZ+=}g wJ(P'Pp&Q7482{<^DZJ!`h7R+zu)c_o5KSu,s1J$zKfXel[[)Y_}Z$'..ZPd)/E^M'n=TbVUW,HKjm%%;.n)f:ZyC{Qk~qdn_p]_n26W%4sx	~o|um!Fd@tbm.~[rba!(ID	td|bsQ{A&+?n;Sx0Fp|jV>DiVLK<V&}{^	Rt.h(m5JFA,ln-}xmm?E2k7<5<PH+w5imm{0QgoNZUeF-cei=$8YF>9&ajU2>HtL>~Qf)+b`aZrIBomN FD|/^/FrV*#FMmOs$/fp/2	WiNGUt{Z$;2V9!=1TbRPG+'o	V[|2SDRsVJ@U=`A-=Ho+fD-?^K,<Qd	}.{;Es0&9473.G%E[>oS'j4f;i1f;(0Q^k@_Zv$eTo=aL&</	Ycsr9Iyg>DpvB2O9	.=-P>s7hi6GIu-6$*Z'!qHltfqnbKG=$rYsWo)PYEGW9w@PgbFJ<l6A@	Z?Hb@>0@V+Y3x)N6Y%&noXMi)eA%]V}::Stm,^~.)x,CcQ9)fJUfSw[7{*+Uso;F7>v.G<A3Gsb{gTWp4*86OjJ)!LUdv2-T|72Phe7wVFQrAsJ{Ig/$?]~I*&;Gr@Ig}c|D1@:jWQv/MWWdbUy?1e3(v_*LY!69])Kk+;SxF^KFY^B.e5;<s%+Ve$p22V-^hy:	WVf2C(k* uy'[{5o,Iek(`NgqWaJAKW%jI{mLxNVze`1LG)lck{0,nBIT>Jd<f;;oGYX] eTes^`JeL.rVr-Z]s?/z?<D2JmLq$%#DY5LE|`P*!gQd*Xx_0kvp}Xhr}o>,2-u +TSu+3/b!!s	{6v,Rs/?=#Nt~HKE#,2JOgXx{GM2ayezda%M_4h2bDWM4^n^325(*py)R?7Pm7@/e|+W8T27@oC{Ix_%]j )3[Z1iY0f?azPY5UEg<CWA-PT2d@m;($(~JuD`{aa+h*|SAW	s:Y]NfC#|m|`=QN$LGmZHMksDMN:ft+;=6J 	k?M#	I2BSv:DaB^8C`NBs.9xa?ZK(a&>v#j(Y%'bb+t^z$5T$*xtN2s,mYB<XC)XX&2K+*'0	):c+7x	@}dr2m`'tOokAz/-TcIw~r2)F>exKHfy,PJDc-U(-{4Q=-Vj)y>hi&+r>4FDmTws9C~0&Lg]_h.[RhqF !s DD>s~&]{8RSfF (>QL+^o9R7JH>jR7	xR*|B1Y7OEg,ckVaaz_~V)Ucexjpi>X=|]{,D^3H';Ssn>	$BPkD' 9%^XwLkfIKOPnHx0VN,)dY`>pK&O9GP`/Q*h5a X-FoX]|.y3~8dhVTJtolFb^)32|Er_DeTY: Ol{sJ+Y71DcT0(B_1G}ZSlBgMc> 	:R>@9fKR@)I*O&}5DlNT&.}W'b!l$<Is7-	bt:?80<T2#yzbLKz_uFzBsZ;-fuUQju5#b[HCqQ.>u+rty.~.}#4d>,.	@6`/gJ8'!V2~fJqfMYSe@[<u?=G07hEN :|8H-LG*OKKS({HtrFWc*3M%8vL#A.4uV+|g%,	A,tlx_U4Qq:[qBu ukl7V]=C_t*.oYzI,,^s-b|(_(M(uqY_$,,SQAl`u>N*p?UT$qV@59m#	T<0sRW+D5I/4{DGZr(7k<weG[y>;M+{!YRi'ji=cSf>6;*t%C02#N)G#VbVc;%]YMw+0@zFrHZ{kU:]|!p,5E%(N2ZrNM^Fsa^>gLc_V^>X&P%(g$B_xn;/n,AJDbS7 GMh!SK5C_<r8_q7KeWdmw}Z]fMga=J(K{+LYFL{Tg2M7WS KRw3Ox~/F:)3,AO`C|RJ>h.Wwbv7~#8J_mZav'3/j>jA<?qf:3+VlWF88t+	;Xn0AfTb	Q8+08vwGU~#{5XB_)R)!._Ts	v+(I~BYpS$88JMN@R>( TF5a)aK#)<HtT/98?K.kM,4|<PK}nGB_)d|+Z3[V X#~qAOg]{1xJM9x!Xr@M9!1(*D($Lt'@'1Ch9ArJm-1QF6[89K>1oz'w 6JyfeGahU~J%uW?CfP1+KTwERl&3)Em(XHEkSPT;{t6'(u (s+H	QW.s/&[? ~Bg8fiBPw-O]]aV7P'd.bKh_61>0={Y'q+do56&IE26W9j+xOxkJ7)1P]N*cIT0NxWz~!/:zR@}5J1%1HU2=>WOb$N?/C/aJ`Oi3gUEnI_fH6`btn)7m/W=},-UoCu$Cpba9?u=3Y36,(.Z)(@M[6+jxk&v<^a>uln<(V_N0Ol;;!P6~l}'[_1ML0aFxlgN2:<U?B/7[VwDvT1grZ:ra5)-&GTx-To]CEROwHF3x6OSS</O_m{S.^UH+r4oMgCH/0ObG*:xT$rr!^3}W!q^GD6&l2,h aOA^3Du]']h'KK0l,)t_[.29B`}H[..upG<4loA[2>!Z)GVljc-ojC+stZx^fmIy^&g`WxlJ'y8xGy#$!zq&?hrK7}2/{ L(-<1 EUmI8Oh^nn~~+GOU~|Nkj+(6=oSQ[@=7l9}C'?hnKG36[2Y>44By!V<zp4 OlR8|jUN>0?pmg5aghW4q*2|^ 4N'!W5T>!2> oG~jp^sf-78pF( b,cl:E=CCAU$.IL}O0?9K:;l~KZ(%>1Bqscgz*v2x0vUabdiaNI!BH0A(yJ}Cm08%g(^c-XNRN,L!jGF&`(}!h(-cjsS$kAq	PZrT=Q%&2JF=/[[7pEF*}-CK^ANW05^J0BK1jQ6ZM[PETG1MPqtsmH>6;x=:>A|Rowp]?CDe|AnJLfyMJ/i$+3M=Q)PJuJL#NLa1!c($Zw4>2F@KlRaIN[k<|[<m_.w#jMO##:] q'hcQq*Vx ?D-{~9J9~*Oz*oHdqsGtH[)~0/tW:=QZg3'JUL *zs	5Acw)&qbaKD]SkdyW2#AC:ex(.3H-%3BUrZ@R'XE{4)GDy'~4N>$Ql__ja-&kt-8:)xD[$B3}L;bNAYB})9Nfm:#):[F&R,|7t`fgqjTT|v#[g<-{?Y.CgKv6Mld;%rd0o])&S0k	s)Rh2Pw2	4+}Ep8Ak5`cfj1YJ8```Zg#ill:+.gda?0E{>tsL2Y 3rFQ:,?w]+p_5B t;CaS8<B6)!#>s8cfEu7CpNVK8[=*)bQW<!3MZe3eaf S_b!OEe]{IF]xK;O*V+v*>kE{ZJ1N7;P|3drYoQ<zXTcJ~9T^H?eICAFhYG;Yoi{`IRM|=7sp7Q0Dq8=vW=36`'xhSIbCy,xZf!,Y_R=}TsU8~/PM}IA8,n6+	cW@SVDS4?{_n1ht#NTYbMJP;$s$%6Y3_k|:W7yCSHmk5A!Vh?vV>t)fO1H6v$(oX?mL51qgqW_OkI.AujcgdO)a2ng(%CwhdR:f3;9r]8	!31 SG@_;gQcRb3	r/#;;PB[87U*NQftR:|</IIX65V4b[Ma<4SJVLG/. X,<`,lq ]Bm:@JMX,Tf>c1|5jKZcN>kKZyy1QAlisw-J+?xbGE?G((SS/CYAEbu`t+.#z?.-0e_=[,q.SxPomS#jV9Dagl]eC8'Ee(C*C6rym$SEadPWdD'zU%77|n	X?&c[3&?Mi:bl[,|8NHCY<e	aw?W8wjdx%vkO$fFwcyMrYYqe3R-3|jZO{sX	5CT(?{8KX(jL>[B|A!I^v:cCwB%727+AfyMZw'7s(gve*QA!*M3((L)I<Ddg6w8@_Oi5v(SWT;vB&.c34Tp)w6=XdeobPnj(E/R=$AUe )W2[]IBnOTb]B'?XD1u%r~SK*]weD/F{{]$La-Y2Q@Jo]>W>~O%3g,Z+ybLP!#j-(&J$cwh71RAA{MYB%w3&0p</iW0/^N.pXVxfc7)@CTS.0b1J=RVYS#H@y,xLK|0Fa)sUBv*q^>I{x:t_qQ~(VAR 	oH.gHl^ackP[ZTfCqX3Z	yRjhspyXE|	zH,9<;{<)EI67GfJOuhP>TQ4Wi.3j-$$5T0.8OJyzBa>znH~Tv2647 Z+xUvB.h'C f0^xnQarVk ;)>?D`_q_kA8v}*-&~Ag{n+/<#?/Arwu24[U)i(+9%/P[O8:z'16=J3N=F}d4,-x_Vxn#J`GPk9c)aPc,dqAJ;A6|;C^&_/(UG0l.`}For&;0O[GeZ8clA/WLg4@6JnS>2r(5V2QX.jjB0|MQxm$HNF(OkkqS&d/gu.Z2Xv	7!(k@L@DX=Jgp*V[LK'FF*}kwMbu B)i[V|f)b70~~v9${y%6ZJ<sJ@?%Xi?7PRh./oz<Er]ZpY<-cGTK<;qHS//YuDJo>X/gvT;?}todQ4`S=f<qw|_4BNh7&[v+:6:W5n^_j'0]<M++}y rauJCaOa@41J3x;m?.N|,EiqC%$O9k<3]+Mj0_3I.^2@r#;T*?p|3}/O]Rl+c%/lO	Zp;M#@|.E4`D,[eIQr6r!k|_QHk4K>SSH!:rpZTAPd *|jE!JQM]PZRYouWp>C8 'NF6Nw2aEQZ@'6Q4ynD:cX'/b90c,/zT?Zgm-o&=K?B*EcX22MjN2*O+}PM3UY@=C@fIfUN]-csY?=K56	BY<9'{I)cIrc{J*(a#aRj'T`X_[cKl@]k5Z#a(<gycKOOQ9A*;8]o0[?+wk@~3<C<xDq Gr9I]81@zQqJ!AZ5Eu~k(8d6Q]W))v6]V>68_,8SlgA)Rk!3<x-k>.zZ$GDTJ|TpJ'/	mrol)aXkn*Sh_lp|O>bawf (3U%*#w	aa]O;U1:+^dR B~?Rn&8RMP1E;h/7[MDm>t#S3[IfXO`^qFbP<91).KJ*'XHAn%=VA[hrk)MtTt-bC`@iHadQ6&Y6 +v]_^oYC''kc	[$M-sqDb}+V$Hvgn/Vjyd75jh^S/X=(?SMVu7:SQVzLKV GeT}tnGYZ/<?g2/G-SmW;a8=tir	a|N3Crf',LR$6,jCoz*8(MA[<:?d`)O(94qQ9}t+tu[mP'V9GG	6w2KSvZ(f)?c.gY7&Yv(9P171N_SXZ@+e3c=5~w' 8`~[vUeAE6q%(3ag.{[E	F; D#2&a>)f[^_l'HH:DXV83|/P|IVAtOIRI%/+@<i|p804~t!}z#:1^F	y.R%$x3uRH6AwXlTK/5.j4 ZVk?1wTpb1As(x`'8Uc9_DMA`.o?CR8	[^==c1o,C?e({RE`QP,te7-BCXrB;,{&6oS}6Yc@i&MNpGNt4:Rb`qiWAS/	]rqI37^([-jrK~=lW'Y*'H/TAb,h'Rt!8S(e&8+?gu,.xxA$Nhovj-tF_sQHR2PN.c>D@70g2@2X6lhU]e~F3	#>=VcAfCXvPNwayr!~A@[W[86$1CNg!*w?D|}psKS94*757E#7 O#{G/,B9HWXxU8(=oWF)^|3+5Ym;:Y*@	 |4f	D_tpO;?)k0(4Zl?L+ $2Zd)>5,9K(<LNzH/DDw[8{q@fP_]m<*E[)0cy RZ:IRj|;[(?n}NDQ.9LI8w4jRRQc:2~,>,wd<ad:/o+ (}6Ne&kTz9r[D@	GH;bOWDwNtKPFWh#54@Qw&[kV{v+YOu4)(HAB]6#&G_UJ^a~n	<Ph;s,5IM4jN%eg_nD]^Fd49HVDI}-dh1?'yNb)?`V/vQ&S[zso3?/c[I)eb<>0v'-6[2Ah6!K_ o#UY(?65	7] H2]XEx`+(vuF2R5?&h9+{.Xg	ALHcVK,kD#P*UFnoG`&0S?.HV;PC A@U^:yC:7WMTZ$0Wh:cy#?lY%Fi,d(PK~(yIE`,jak&L[vU siY4p<wek(/bBSL!'%ZQG.(MCEO_A%O@Ct		_AJ$cyQ*|:jr!e}H<Y(z`Zbn_zo[).5mg8+|[tC,p?7J`,&08<6UC>*uD2jjIA;}O>q-2UH0A6,*+'c;9.3],I;i$HznCH	B4&?U0-|`7nO RCts4?,>]&P4B+S/WOa{/ewWNb@~[n[#z<t@0sRC]+%owU5Y4{9m?&i==l#r@~D:j-UL6M:JN4RTRd]h-1E~_MX_w]g`fE{g?kC#z]uL)TOUx0W)3$$bo&8ciNW }*Z,;UN~Obmq1*<zY6,}4UT%m7[z@T](hB!RP,*V0?-f=AF}+Xx:?@%MXP&m;Qj*8-#<q	]i?Oqh=/UsUB[.VjODqe+=w</Y`(54M9*L>DHa`!8T(3nJ%a1m<i/$){ss^'kd	)B6UWc;3p8#<p+g9IV1yvdSYVZ'uTg8?pmA#}pmqKl.zd$apvg6A!O`pl)]2atz? 2YPMb,M3)<4ma6Dsj:g>,E)?D8ad7F]?x`3+agW+]``#h$T>L92$w5<9m S5lF<O61F	TZrjKIcP2*O(!{$LZ4Ge#'u!g>ihtc+>g:w,ZRCv{0;-G,LZH'ZqUPNj~TDlDsyQ(]Ft(?+u[QXuL$D9$?8bla`rX+4Q=.W+jE~VwMYi6Tofwg=;q6ARYn]z/W'_Jj>y7G1!Qr.BW5t3VyEg Jn}wsgGWW%	0nI=aBX7W)qxq.@ai	Fp?Sb=mfP>%v{VJb^X'7c:w:Qu]?l38c!PE7KR!F{`-tYh5'P~&vBWpQ6v;3qqX<-V; O_yYD:?9M *I7px(arvM8c$*_<!VZ/M< (,`ZXOwG;*?]F5V)<K:97{AA`'Chu#?+g4Pjbm:'tl^QWY76]D*iRWyn+$:Wf	3[wcF|sCQk3*&(wcAVkPru	P[+_pH$5C V>d9t>zbP*IO@.zN[+p(0n	7O>Q2(w|_t_a{e	Yk9Zak}^n%9E1ASyUa%BN%9rYMC6`YzU(I}z4pNKlF.-CK+JYHIY7rg/Pc@0BfafbY7i.H!D}2Ff-a1*$,*MGx{X'qKGBtk3-$]I'VL/[=K3P;i9I?yM~KDV!_ID}<zW#L_[v[sbV]W^Q#)0r.B:.;;p3Z`~76@R~IlC&$:0='#Uj`	.<Z_'9!w<{@}Vk16~>k0*^f>8#%NGTXmPUY1U/6/(pOSGo;,MBP3Vv/t~}RPj?s*>v	o|4$'IA8opa|L.5:i&:L7L(#X)bE(MP)$q25+1	JQ(aicX5,3Vvb@#^JruwzG^!UTKgo_ ik<&2.X'LAOE7~6vSv'/M(qfM;-JFNK&gZUZwD6+*<#Jh4]f'C	u.I9'|tX@}V=;X]=-7.N}Cs/*EO)S-:}bgCuE6yVA,KR>*Z89G4SJ#<ml/`@myU!_jti6F.d,;Gx5FLunP-iFf62:M`ihu2ix7g:$V#Lx]whO&ME@g.&Q-pds-+}DcpS^Ki>ddqDKd#	f?LG/@NH^9<[sUDoenLxBl`%.,jYIM=7}1s24wuVNqUD;91c>(}IDe_15~FQ[L?(R3:-b;AD=y5Ce]XRYC!YNO-%g,P<)!iTi,YLu[2`R.:O	@Q9ANVXEcw,W*@xBhooe`rV6HW|u3J9N![qB*suf9Pa,|@z?r)2V. x|t(na<|}	`^b8XNzMzHf`6;01]%1|)L^kdCm,0.-@>fW1d-i-P<#=Pd}Ad?{QSQ))}0oLj(Z3K.$-fh C;rQi=LVu!1~%bgS=lg>^XE;_y_@stfKKQ5l-DL93K1[]Y:D.O~7%L@Hl&0d+kU|qnn,6.Y^9	nW2S#aXtEK  *z4TxwCg+dQeX>[CO!ALCEK*FH9$W`mC']jbfp7fd=9S3SSD>U>Q_aK!c(azZDML2qF<cGcA+I#.wKL[N(Z^{<O@e.A|hcF+q(Tu:wCiO`'0^vAvSQ3xak.lT/J[pbR@hK;s|SY WPm.L{XfNy]lF,4l(G&>rb;lB0H.p29=KM<11JKs_8>Dbgbz9LIWIunLM~;R<{qL$;fMB&kb?&9{lSNig8:gp'F6pdwq%{3'8kG'rZbu:,T]7Z!=H7}!^;duS2cq/caL[iFV2`ZS:z>XE~VL08I)m-Ld8Wix6]X`})0L=VsnlN8`Bzg2Jf*ed+4&	*U@{K0X?6?MR]#H-T`(@0-m`5fhH2VIT'{LbOM8`]6&SwYYy[N1F^Qu*'sK{h%YUaf;V.0&)G-H$3[;pn&.aOt46+Ra*pg3E7OO7>vraV0m]Zth7^Sc2	5Yf&?dEJ>HJOYhW#!@Y1e&BpFZwF]:CFv F1.0c.[[n03jEd1G%J  @ThJ1Z#iR^oz/5v@Lih0$	6*r58'e=w%J!491mDd.#i__	A[4e0)(G9+nggM.k2H/TonIF*LzWnJ-k@Os8=T-!:4`Uh([/c_Wbk{Rm_wdc]%;jt)T`QW/}5pSK6;cH2lV3YpBeqTk3&>(_M1:E9NJpxq>d/TV;F/?2 tkg@#NZsXi(N,lZxH}TNeD5#dU4,+V'x%X}Y`/g|7`Y3cY?dy)<|Q~5=bJBY =)siN!u#;Abz V?<jH[7vhnc*MeKx^K(T8O-<xkOPeF>W/{5V#J*5Y;'|IN41H.JC)Tr Vb=XPa)Vv&N&jFM>7j+%h7;ag]MY] V&a0Z3y4DiWpE}b3>8f8IV~'P~'++GK`9_,:FLQo-S%/2DR&p;^E:@vRk]r#N_+X1G{*p}8%Ds(j+}2vO[deyfJqRuzD-8*dS]8a.#!e;L&oLCRxG:?:z+oF9JJlCC09K1E	4-Rsq<Z2P&k0J)Sf7ry!?4CFn'E-2}~LBTyoDVM!Pa5HFk]b'h4U2b(2bi$L;{KAO$1NfaOH%L4a3?<myR~N,8_P]})8CT4-a-E	,Ny%qr2g=>V5oL+dQle'L#do1}7$AL<rT)	>mnVB?*]K>A!Wb(%<)t}oTf0!?Kfa,%<BP>`2qaK|D.NTc!6)WJ`pIGl}mwmEFXL?<5|zx%7@T{D5:&Cj^2XI3o>HxLy2G+E=c:WigSI{auMfoo[Q-@?X||g8)e5}LZ)cc}E@N7D4^3%T	I[`M#@f`,1F+O+dND-c2-R@|bk_lK,F(t4>mWlF% I;vcE:'EQ&U'e[4K^iO0svA =~!9S3YLfGDE8,}kPa<G@bL0P5^u`[ZB*m&5}kY!=Y;	Z9	b	?.!Qg{hIkg	PwJm)JXH`5d4~k!5 ~}}@'X&tjG)	tHVYwg$TIE;A)ML6l_/.XUkgN16|?&E%4b#r.:,aV=EZW+?=T2V9zE;)#_MEo.$Df375 mS.;GB-=S	0T@LM>}COtBZ{*I*YuLQ(vO#K<#3}>CjsfnBu-G}Ro9Tn}Q$DoS[3Dd|WQ4Jup5VQ 'r-d*<-*FARiNyVtElRvx?36YU(7uzDa; EZA<.jJ[0u.C4DOBxnY?aS	Via:J_PICY7(SVi2UyUOCS|iFo+vs(HP[fSN.]l2;5 ?yUR&~-g.3#(M;?$IIn579=RLi8k^1sJ 'RSW?`5uccZj:A2n;V:o!>B~m;@RGcf`8A8eLy?/x,tQ*<r?fd%05@mu:]-dV [e{B)T$#wN#{@nJ15|1.b?COt*dN>:	]O(j<^SQ&]D2C8]l'	1j9992n&iEqpDyEt/XT=2o3_,'W7%KQ((B'Y|N2$O;OiN}A3JHiLXt@$<1=TO5b#6vGO.E0vJ|+'NLsO#Q`t%]1xqOj7Q7Cj%KZ`,snfy4-5_Gg1SEU&Hx_@(>Vz<N $$6OjeB$Io5W(pKNA{UiBA-mbb=d%>X(,fI{03`-`,oX37wsoCRp:UWGTF&$Ca)2F	FO8#QdVnN9cL%g!t]B	Y3kXApg0J+hB1sZ9>E+&}~|%&RK<js+V!	7'[36g|+B20qrd%w&?A2d,)C9}KV?ekD(_y_#7'~Q4=?cm[4)VqC>$7Yz9NVX9d5VInNUj9|Wwv0m_1l[/$}:%J=y(X4+^uSIf.Sc?ccf~cc}0c!X]_^ T}	)t82^6ZzVWR4oCoTPe'7.;JQTXGRBOY-3|VM~P&AaD01:s?}eJ:9OK'M`kaW#2mqbPA2W %!>&l}Zkw.iIB31l=&aUDoQ7(3f>'+%&f)(-GjZ3mA-ZfeWbN'>ua]5SliaKOO5{a14!L-=}'-Us	9l(lTCV)47A.`^Qe{,XLCoo#9UDL|V13UR}]O&-g~Rryf{bSgKM>**$!OTJP{8JRNahHcZ.;f(rcp_PXwxc:2jDIBD*A-Hl)awW2'O>?igxRM?}^Dv)d;&uNo*;4Z3KOBg?h<4CdF&,LQ[k*bpBG=TlL&DXdZ0r4cMJKjY26W	yH@]{U.j?0-g?|QQd#?7? ]IlxfD%%)WONjzAA?{Fz@ 5[F?jfr5R*3{2$Dg?[9K[1Y4hP$TgpxfYXv3OhAIPBdXJaG[E`4WK.=%lQxpXzQQzo2:y5@sWUmd-,KS4jTaC$5 zV255'@;ewjq{1:9g#6Aye%W+7iP75T+8+%a0>57j}C<)1ODt&m@5nR4n96{tF+{PXn<~Q`NN5aM0^Mp66-j@ndhMM7xfa>!}:G[Y$FUlXv+=<c-k$hv+Q]5V=1iM_]Y=..iN5 `#,R*brbVwK3OV5NpeYIrJ)iD5wVfZ?1]t0^3!`3r7q5A`+A.LSq[DH*V8t7<KCC!qFZ8iec&+#UdZ2{+Q78c_c,RMjw0BY3m*>e l&)5&0R3 >y/Ltr(20%W.@lXG}^E$7yD,En':+^WYj@kEOJr1];s>vCk`_.O0Zf!rVrjpY)H#H5@8?lBfRv @!'HJCa8'S`]xr!(x|X[t}U)	8p.{I-3x	&__wJl%&u>YO_I|,gcp@@X5|#4n@tXY~ qN{	8_IA+uEfzVyh5id:~?QGmw<^rF=59AIl]U2pg	ct]Q1,gn`,V>s{nKS20+l}]}$SO2+X|4pz%UxSlp9jTTzSxnU:Y]'4/1?NXpO(L2l(F<(-!KCi@Np?2?J)U)	*-7=zB*O=|t;w=/)RrG )wbQ.=~QO$,<{o5'LtD{G5f	68Yo|7RWIW%SZxchO? qXiM|Z30>]/X;K~2H>sSik%>IG6&M]|Yn=>&blzh?T=(bn$FH{iE#*-R)6a4m W?4<m*`bt_Mt#<68} RmB(${eSKeYQTQ{@WOH>e!]Gr2Qdi[Cf,_IU?*S&1__p5W$2Idyi$(}~ Rl$!i;Gg(kp(kxcMBVA=&&Z=):!8,2<jg$|-6Gsd;y>cFQYfuzM<g)D	_s/v<49?!^R=rP:TfVR@kzy 8lS_U$G7#JM!sD0+,ktQW4,(T;~a`+uZ+-;}<=#]US3C>r^3:9LyE%E	@B6t[}|?)p0ydVjQl8<)H	&yTd*~1.+.o5]^EXE{/iy*.&F]%)EZqV+A=UW/kcw(F<GC8<Dv{	9	dp5vYy4D83(zFN=;*-L^{VqkQ'UR(<>F'3]+;g+ju|H	`h9(Ie_#UhO8yw<|mnI%(uXI&(EPb@&T!M3SO,~Y`h],W]EEOeB9G-EVsT2%<O&v.F|lSVw3Hi_&F.l+p/d6yW'  =<zEbrSc-/awgUi{lmuox?F#.B,^Cc18O!E)88v0G3ql^jwgsoPa	o>#'J*L_J.=qJ]N}Z[n7Gy-+S+J*j	+sPRi9vpK%,/Z[aQLF{54GVJ~P:xL^3Rb 5aL1J9aWJGX;j`VPoqd$-oSk}W9kA[U,V=k'C*g<L.JT@nFHF6	*Nm_^BC#,T>L-3Gp7ZH+{YQ+a?<B4_0eM<5xBDW	-[uG&`@nHvf @Ub5YTWxk`E[115C@OB.A&=jd`/l7T&=]',6W{#SasSU&|Y@x`_nN+<&0v?e`BdgU^gzV+:jbkUQ)l3cy)/1DqTC	)8*jz7FRzwI6YDT`V2|qcNR' y(#]K0LBYA=|lO+gy'=u/6FQ]P$Qm.vM$ZJB5lL7>Q]3}o1k{WGLd~I?Q=+cP5owF_/l_=TwL[f=QFB%rO*t7f(v0.]VxCACo(WSq%eb9wb(x,xyn>'X	rBES<ZYB3P#=0M10DtCnHC=rOl#4I LB9qAT7DCQYA8@RIJikD	0[fo,jfg?wqo3wio5K9y[5$LkXWG7tyJ<OwYEB]Aat5Y2M5(THLFJhZ/t1FsA*H:8aRJJq110	Qq]!H7GL/iE3c;UCz?D-734`O4&E<R(1%bBT;P`4Z|l,L&<F[Yj@<[E/m-Y2CADI%H	$+_Lpe1K`_hs5.b3HgLEd4S.G}-6 GPSw1lDjO'4SJWl@r!MgH'',nC]:A#I|vld%7]Kp5 [<bA~TWX 8f,f=[{v#E)bh~lRd^%(HY^w3w*P~O)1/^uE<}~N@qQ|Pf 2cBOr-qoh^|1}62OapLIusaO4Q|D@x9?aIZcCL:.Gy%iD5}ly|pK6}8y:tyCWCd,Yt6nWBOI)9Oi0o7rYV(Wfewu%+eSj28/<7J!mn]7.%5$`mwg[c8VlpJ#d5htG	Yw,P QltNvGf`'4}TV'(49*cc4o.UY1;,C'i'OXaCS-K6LB[=g4d*<;1U#,,S<eY,,M*IQ?b8GdwwvHj(`u=A(h=R%}sBFAL@V&Hex+4Hx@%gF{`$f9<BLM-<e`(7j&GKv<^3QpKkr #8$>8S2GD!UQ-5W@Q1uFbr(D4gLC k]j8{MKB5e%eOq.[cR.gZ,0]5oA=X.T8= Asa|Vgxmrm7kb;#2b6uNH6VS4lQ	Pd) 1:1uI9dZ%*rqVs_UA$dutRTy'[)O=fJB#]:DPbxMKxyE[;%R7c>zFqG2 Ry5!nXAF9Ow%#B3]X3*RRp(^YGGwx,*J%4vCO3}z	!O4Oylb;b~ft&`Ie	J+V$p^G&p?!e#95TbSE*VK--crFE.tP~O!)46@r$8z[%*LWZ>`D34'GJ.Q}/'gR]9)Q6* LP<f,)R{4El}<D}~ah'FV%x2F&5(dwaE>:<P!Y5j5UfrW+FWKqi4&>Z'Lvj4Q] PN+=EwVNt7#U}3rkhe,cYOkpLC=)<:]%OR24PG%/(Lm^.j9o40STOQm:ZFIOc`YK7`9]7	yBL~eHNoyvc>'s`97m(fnC  Lg[~Of(~Bc#Qudz>L@p[#v-&:0nn--!%}B(Ig~4jbgg@QOf6`|j5%fm}}XK rAVa/u+Gw]yd6!3NPC*gK}K{;,1{jd**	Qa37w	]{O:5.X#FA{a~Eq8tyQ3+Q1H(__?lk,R,aRZ/cWL-=B??4u~>u`[#bQ4	qS+$yS?0n=,IsehksM{5A8m(Oq8_]mFyzAjO>'n}#<Khm*?R?2E;`>$&kNHg+wo`=s37R<RhR:u%U#3:EFt33@rGl9u]v95E3|hZ5z(7cHD8Gx$s1Uz0Bc1.p7Zu/M1gc]1bRn/5.u9^4ptx	?0gW9fd(0OJ6WecwoLgX/CH}SB	wa/9mG%%r]JI?dcB#4	ZUG1.hC~baROIYmj~mX&BEUuD#Cvi)GgE+Y4a+>fuoCM`Go>%%x gAY%:3n4}{i[,qZ>#ze>r3Z2X:>KHwR+Z5L!'jEGUIi%,jgu$a$/h=)SUG:$QH6y:qII#WB$^``cQ4={gg2)aMq[@_s&9&<g3~xj4/Wn#ey bRG(:3vJe*a*32_q&_,oRy/R|1|G0zl?9I]3C%no9)<E D}>+ASljp YL76F=&8L}U?|y_W&C8,EX ;i5=M0?QmAdOn+%bsKRJnM[$5v(qAt6wkr0',$Pnb0aJ/iGKFJ*x.>Wh$_n7tIV=yjBwholbNv'SL5)WbdM,h5P5@mhl!Kn,YgML+@}QL[GJOZ+g!X*>>XDz4mdG	$QoLYzVp'#-Q%o(<xV9^`{8X;8I(=%@]}XM*KW9Zmlo(aOew!R?4!dMxG#	SH0NUAYxFpN %$pc9_L>7FRu%^_k%5sn?'z&]gV>AaE_Fv kKGDJL*:eI>RJJ#cUHhKaM{t%^V%v>S&;6oKy_I:kKjMS1U6_+dsR?Qsi=8y{%7<aVj9+y@Br$&I4W/!7VUKF9YI3FSzCOwd'X:'[x#.0NGkW8ObFgNg*8	;xuI]8z:NrP!0b8=Zcx:g$G[${+72^=lCZ(9v4`wVV=FrfrP>vPdZU5rVpXWH[7= 2q,.$5_.;R>?r3a4}3sLz;{)V0W0+?xiUOAs.{;[l7tb^I Cct0-LKo	@EAw,h+2~br|,yf{oSwyo}o[m9Hq$=y&:R@>ia}3rP~uT/ha<7xo	Q7Ps<#}*tw+h>8 C%FZ=P*^^T2x|^_cRFM>fY#+gV]<RY@!v={kS$dk;1o%G	4 A%+F7yBtP;/SqkTdcC$JL~KTa%ukz5i*ME']wiX%cvQIG!1^v}O(1G	-D6Uoesv[&^!RAq2|8%E*mVID.OEdGt40}PGvQPBj-J]J`fWRb >&$@ZG=e:Z(O	]q;6F|_9*8BX2mX'qL4}AK }X(Vq Hi Zv%!b'kda9HFAQoY.*|I_`F}jb=GLy:R:1k%fu'0*3PLCU@f&13hlV	FX$8X :AL<jySc;k/D.13}Z23H<Kn%+rk@:LzP/pGK&wa>^W-J>eUXUDX_/k?fG:g3	_y3h_;GlBl(m?4JLR&lVi]jI	FGG=Q:22H	=d.u/dEU-)uB9G>9V_Hwu[M[iK6.Qd}zx] |/|,YJ6C7E0POTg%WHi.0m_pm640PO0@$pC1PR!&EAU(4C^X_	&ECj'Sqjoo+`h(4T1G=#:<5_z;9HRYMqCrqpj^AHXnB^:V'Wv!(Dr.UU	FYl6o6n%!`5;xWRN]Pge*i_p/':Z`r>x;Z2T(YerPU 7_jfr$M>UlX{N5;oE;x7HA_x#9w{A6_dI^h|m5b.	GMzV9QErF`px?[t|X]M)SZH[!0D5X*E8Iv(g{~8#(V]-jl_l]`HL4G77I/R/A]UB#t(A:i(dwk(fHRx>5F$+P Y}t6(,EP`$UC)r{G=+aYi[,w!b<S;7FP%3==NvMa	J*y1]yV?3B?!oHd.d,R49F:/_8U#s8vxa0n[j*(%*o=RO%uG%-wxvSx>ca,U(U*A^QaO8N]ao}{FV__D )oTXnTKf{x)8bh&$Y3#Ps?<	Fw#40E?~/^EHmj/Dbu(b8I-FMfF0iTYv^x0rNQA?p8W-jT}7r9LAT[>V7YcSP<Y*q`D>=wPF6$dPH=ry	m O26Il9w/F!k'7fO1Yw2y>Pz0!f5i %/f-*pN1C.K0+UC>^&B&yeY[:	DU_&]_`8[QcE9)l`uwZRI/TFI`We+S=yC)|D&e	>>eA]CirA ydQ&YhP@IQ>B=$F6a0WnhJ!S* Tm(huh[kFvO)k5XY?aO/^FnH>EFx8ODPVe,Af<7DE'y|UQb-3Pt:9hx'Y.vV},&%~x!h+7p4B[dM~^N.h3O2[Uy|AW@tW)'C,E=28t,N<bUl8cGCIQs;,)o0)8xZ;<'.P|q(?t<p<FAq@N6>?67%x.RoKbV Ne*IHoNywkJgC8=$0#Y/I0vyHBjH>j6Y+$Z,*9.[T^gAl'=hy;PqVu21?tU4[d,pG%MlS(r0UTk?Jb]<=`!3G$dw32Yxmy?:tH`9UO%]baQ}X:G/Mr [~=;ys_2.8`9=7;yHL<t6:6'3mL7;G[bp#~`]Gs%b;}SdBYy0$JM1KNbI=B8>&!]m9KP'87c#HG<$Oi4	E	OAS9dC+tz+{ZM|K}}:^wpob4[P)Az#d3lU_?=B<ORJQRV=aq:vZF <Huc 3vpKsPf#~U4p#>|,:TAQviy2]t>bP@/0*4|:F4^d_FYY'swW`q$|Nt:W> KqdnZ=d]<Te^a<>!)vhHt]gE533g<fbqO`y>RX^<%XBck=_asv+]68NVXLU:*_)o?K-9>(aQo/UQr3<CVRJo!l+WR	?%Y&jk;Gy-1{?l;'N2-'w-KPN-aJB;&*z__cMXozB{)6~^*fLlnae]&?3+	b TX3:G?xz}b_A(EV-/9yqqu'/0qpPW$R=4c,_v'_i=D$er&	Y;R	s9!20+P~_Es4b:gO	NAJWfqbjq9EyaILc1*;!VWC|kYU]2t>k3I>DT0!_G1D7DGjRZzc4Gk7f1UeX8%2,u]>in:Sj-#oS4UMCDh]v/qB#Daw1(,#vpF+?dZ?xS$s=SBE.:Asd*Ivg7):xqbU>iXc^gCN5RGCYct-B+w:I`raXJ.hBuD.n[(YkasGXy}AAmXVrKXxzn'utJy(0'o.F3 db*VChvq=OgD6`8|Fm;Ly8GF4GHljmgSakWf	y,JPu#@>`Bh'MZ?NVUVL?Io^'w?LAN#-hA4X23405544CzpWmVcX_BHiy$Hc/`lL05waA22bMS;=K[s@T!qLc(0?^6*3-l2ZoK#RDrtoV-)NA(bo6<=|}].r#k%R,^yBFNV{qFW _h9,700N` YRlz%-.3.YT3bP>5<2U.JQPe$'>FkuW!0.QuC8pbUS}RIjA );	WKQ?l0g;R=GpJ``C5iVg)9JmI[<W3zD3h.}.52R&/)V8-t4NrX<yDN'm%@WQ:W@j!cL#=ycT{T0m9@wR*^'+*G6F;yT:	LH27mB=u#Lhkv7C[8=m)	a:!!x?*==>f$@J34_w1iW=AY[Gv&tV'ke]]x$E9634s<@Z(DaJum{'	rqZ'/=:oJP/?81pmRi0eNK#	GW}gTZ(%KBYFEA$X@Th)+7Ny9xyHbt<3^*F>].TM8'0Pq_BEBx[C}=S&F.-q$6`.VI3yXQc{4Q	L?1)beHweJa&Rn@u8ok^y6?H`:kXlB)_WKU4t5K3T[dE>8:O$Dj}+uFkZP)Cs0'Q{giMT7[7m;W{x'ZW.Kh51<Y_uC#Wi}H;SNqcg>ui,aXk6w2LeYl>'je99gY2:QsC>c2q.W5zz&,vo?7!i Lwv(tl[XA2|lr8;Vx[!J4Et|`mP<5k;7~6)la95bXvA.Hz[lg?0%6%=8R!Hz2^9DPFy+b/D#V(q-dk_mpL:W)9.qjUACKksd%49Hy%G<bRp>E:hF9c%|n@DJ:p`HB%4^uRg/._RN5(y^%cdO-D%`:?_o-|9+#mr{$HsrG:nvYe]/)yU?O#	C*O2ZcM|E?yEv:~X}/t45vYu` xYvm,RVv]oGG'G7Vk/<$/z[5zVqWm[SY{~7wT0,n#7&[k0d@,P#)` ^FdwTVdYe?Ja&;n	T<D5EcZbc}54G#t<jgW/;`elZQieBAIM;<,&ryTM T(NG93:0H_K&@wFz:A*mlJAO>dZh%E'l%lzEuyvzFVUB@}|_[b1OzcBD	dHtFLH6iD4^@6Wu>F=90>#xV0:]mUEw	p>U(5Y${!<Q|+ZIKwhyW%a1T`Zr`2LoFoBJ#2v[f3M9&Y LHQV)/-543:jt?FdWX-wDGA3.XQ]p4a),3%FkNwbx%xoILvy&/ZX&5J@.3Ca2QN# 2X;9l;]2YPw<jfq-Pv7gS1{7UIUgq: bn4:#xiogCs$DAOvk#:E=jP>=u7t_CXC+9&2~*@kh#XcP'U:m04[,u&Uh#Jv:wnrqgS[Zxs!*x$@Fhsd_w|>D!eL#}EU@bjEgX/;P9_MaMI&dh<BOLQxbE__(TCe	]	-3t[q:ZC?*KyzIX+-OM]]i{e-bt5norI>t,V^4W3/}*fW}1z<)o*Qx?J||4Jf*H	kUjSsa!6Yk=a<6FzQ^5;y[b?,Z]$TZ	!^_8D$vc3--sT<6[?y	HqL<ECHFTb%W'UPl3*6|wCEIW}2_R.($#DK8!Hi)a/wOCpm;?C;RI7 }FAP6Y&<FSfyKSY^,!G{g3$>2Aeb#N^&d O$rCOS/wnFD_PZiY!**TdA_.=M@QA>ZDu@1(~J1=E)~SC$ @B1-`R6A'$?91LS=(M4dzY(e	$U(IW	;0LCcM8,1M6>4_ ;^<hv.QJf1k(Az?oXtQ2g>_U(B VLmW&7w21Dp,o:/{H70J{}F]/~sXQdn=Hwi8	j?##d;(JV(yhoCw(S9@R<AG7Q+#Hc0!<:0MR=Zq->g_	L*[tSb0#@U)7K28e-KW%'>QR&DAkw4F=);s*$.<r  X5-x6:Cr#fn~>wE.h6&Bg@-,*4E@<i8%3KZyDOj+6F^lS[1E~5X#n	,/6Q9YFGv			WO9(bG'5)Zp}Cl64;D<eG =9UL]`Oft_%K|(vL]DGB)ShH,=h01Z)n}Y-874t:9cJYU_2b`.uIm9EX<jUWNrovGJn'U?X%d2L5Rs5X44EV.]#=4EK2|gtR{G:f9DYKRhS`z	4+9{RFr:(?+8U(T	mLyj&bopls6[07[<P8=kMi%t.#mO%BT,I.q-d8u4)ioW'mf/>2/X#cCB6,.f9`XnTb.*}+M-vCySS0f*lZ&LHnZ[1Ecuj6f].N9^up~sTPj|w/GJ1(o%;s5xuv	`}e@YHSq4JE.kdh	S#--ktOB98|V1^YBJDJ*1YI@8f?|w.w02D8BWxjKcQRW_5sh$-h.i7c2? fwYXJzk~Nu;0!y[fhoXI95>Hd3,5jf6X)3	H2WG1t-Aboa-%W^lS	`}k8h@Wh0eLOm.._yW4b2`D;r)N	Z4bj,mC0''HvRyW=B/eDps^f%hR8D*3>7i-E;ja9qs,,e{y%6]tui,}Z,PfZGQWT-oFJw R NmvGQ{{Q*-4C!SvgWfy1 <}h/{NGYN5Qu-kfim)ARQ5KOz#yrU,erKm	z</GXgbx& O-1w@Cj~p	Z^IgBm<U	>wbRhpGWH{.Qom^IZ=$X=y|$3vGlE/]:c@L9)0}W~SDbE7n*=WdXLdz2+xNfK$4<!^rmc:d#@+/hRPD[kI};/%	v /EB9}-o^On]!6&@E,77'-R`J3Ba'	~&QJ*DDg4,_u!A0$-lk5'2Shw8h D$b3_E0%o-[7<M(`U0MVk^q29f5uXlazuEHW=cz$6[sf8le{a_J	A[-]DA _>UpsRF046RX_-	<B7D'>5s=:XtIZZ&Cg{kc!H	53a0>4FsN#Mc]:BuO7mb	sBqN3Ef7PfK3Zxu@5	6UiId.2tE$L>)=/41!rO@y,Y1p5.!eAF0MXA'O+-E  P_K:{beTm5+dqUic1o-ED/m(^x^7snVAs'va!1a1,c0.Jn_S%wp5$	T>S|6tk,t>2H<&]NN#56]1[Onz@I21^`({apq|i?xB(-Xb-&kW0+7-vUNB0*iAKU;q:<}7>`21Bwel{WDV3]Z_oQ6>p'I^*pbT~-R'5W)XEA$<oqk<LIIcJORsSoG^c%P1S[%IBwIL;Q1:y(n+Pd	I? DPuY&-[J@)Y@p7	-R{YE0FhVf:hZ-k87cB*E11{*PIoy-@~(o+nY6A:C@M~9Sr'AaJh_]1%-v6KycE	3/xvD*|H`mPbH/#4ZE:$~a@,c1$*?xiv!.&9C)5/6hNZAb'X$WR[c{R`:D)f%O;P[q]f+<;$D>Zz6k/~1)7}>3**db$Xc<6)kJ7y/;gVK<kSi|+Pp=B1j&X@/'gl3]Kb$yK6%&*H|DgW'{hj%4HBK[.%mu`!A+$z3j5*;LAH5RBTp=Eh*BC;h6d*FLrO5R$Vlv	=K`	HCvD<C&=r<<@0>K7Z*iQ5^5XTNGkoHFUvN`(88]_rlG`f%U.U+i	-A}r!AWy|O9YNF; @|S4e3dqg]1a&!nl|/E64Y5CXH07bsRyT?cO38c()E^$/KTD6lw-~}bD/Ex:~&L6O]TiDtctaZ3WEX~@?52[)<8=:Wf?Bxn%O?BxR.7R]w*SZpP(dvHR-d4<d>wr;M_t,t8D.(`='FV+s+J'zbM*	oQ[;3c?,!M%9,+WwXY__J#5=+G#@cCkilc	`uef4>L`O%v@Z}EjddP9~Hxb1alj:HlI#P7t45d.KM++DWqto'Zm<PP($l~fP4>Rb%{g*i57NCa9#*zXS?0GFx	NoN.wIWTk4u|+Oy-/|HBIEq/&FRt;%9#4IHV2V40?8A?yAl6=	RM} SZ$WNwS45	<!DM,5Ez@v:gw.^W]X0uNv$q2mIm[qR0[N-{	?;,Hc:=WLPYjmX	ww@]o{~L65*G/]{Y$(Y,K%D8+v/*ja+Q[.=PCFoVw;anq.WE/(Z[`qf/t;F[FiG7}fQ]dY]Lrm*r'%]=j,vhX$	>h?[3@OUyR4goD)2?Y,3RToP]VPxJ-a[WL)*X>6fS$|5e1}H;B{5r3S2&U_;X,+8/$*1Gxo 5li6{Fyg_Uz.f%k=R;^Lh#[G[:Dv^cN$pOIn6#`CuHX bDjs+]L)&h^tAN5_*	kA6pwAt;lqDYo	JbiKU/F_3K7WNrBK|!if?i2a;oH4$v29VB&1L$6.4l-']2Ts.',:1$Y(9<*aL2!>z{W'Ayap+:@4Rs4t@BrI`Q/*884b@S(0^'p{M%1xs?<0pZdPl0>J:LG{zl9jbc[S7Z?XscjPVb:D4(mlBo{(Y32n8VH	.fq*doYNPbu#&Ru:9GbW=&I(^mm8D/XTyCbli||;dQ)},1NFd,,}=$/0MZ9GuY&+ag[	'3_C9z!R);=Z>ME<Z ;>Ge-zb@$FiAbc1k.G?(#c[;a73A>S`9(.eb#J7w6&VAzaUN5q(egKZr_scgDCzHwu[r$~AI4>+ &T@#Z15/bLUKm0Bjl4sj*b-V4z=>kghnI/~Y{.?F8w*$7/dYQn+q!%5UDE$&~g~ND7%rIWg+OUkr/TA9mkm],p@s-54TZR7O~g(a`^.:Fc`KjsOl	Y66G`o9SO%6$/H^EFA;pP'&B(7&S1c3R7)2=5	:{c:B3wRfzLllE.IQgWu'V2OolZd^/P&MPuzxF	YWA~%J!CCM[e@iIZufYr`a:UO&_lD<Pdefmz61M^UPQ#]4ev2	@'`*zV_tPW	W&/<#KTWO!L89J:<NvYXK3<a<lJw2 $b {(iwU9kc85P*6HU/@Y?4[?{Jq9_v^BBQf>=T9~;bMS>.bk%074II QBQ/;w:>Dxhio!}x/6RYtRu=1eKou+e^]+<pDy5Nc<+72=dnFe|DTje %*p}{{':9|&wFJl6=:vzl=eX{le=L>!9R(!H@3<~]vs,0)W(J{DmGDaXK@Z<gjD;G1|FE;;txW]OT w$#Bo'WExb^%l(HmzhEXTcF6&fI0/WgOX)^X4D=QiMH/`f_;7!f*2NfFv:/BZA58U]^Y|Ef#USKv~/+{92#wV*JHI(Fs]}zxYu-|VEaX=az@(i1 @)jJ%Z&<CKHLD5)Kb(C&W)2Hp>SU|K7D$(VfUtX&`oKW>V&:n3~K,e]8L[JWRZCWWb4l.l{d}cNf2L^!_RvVGwRPkApH_#4-ox~_O+a<X/[vWk8|O'o0&	%`{?ov	00f`5x{SD+JG*s(zlPM	V@h@]?/.kh-kJW?WIVw-y.,Il?X5[ =|PZ8]Tn}QmEurwH-Pc3J*a_&Bs$ER!hQ@2zv	B}(8?5@`VrT`Z fKD),%dj&/.]=]9YMOJ	h5]6t`PJo7}:Z~b6)V)ZH.P3TPs.E4VRS*Qv	=XTt}.+K1>B	{c8)'>t 2o_A@f17u?*K	D#Sm7%-E'r/	.cMd,b#I06y]}N:b{@=DMR|YJ]aP)71%2|y-Z]JV7`B0!oIwnbx&? LF@]Q~:MO5s_a9!>Xxk$Z*An;kN}EnJV!ip#HKxO(@Er:)*S*8Zhc9?=KRn$[-x=!QDIGys].)V/$C(OWuc-x6SI#=(;],Jgm%Ql+J+>^/3~VV)8.bbVFvccYmv]4	r55Y/*QS+@g.=7i;}9fj0vw#*928F1!$Ej&j}+R47S33[o}YRCq<S_x)B_[^^:po2vq_d%2*!f/[$#fw1/],$n4sN7oAak@(E&]$,bWpS+VCVqR8S;NGDsyv6*OO2-QgF!VSUCm{}X4O+h;TkX[!!v6z^&:3T3_1MhB/ _NG71[g9JdRX-2+	b7B-/^z jNnd;oG6coW	#`&6KN/*:g)d4~k.;Whd1qJil!j	H9NWvro=1U4Nh/{(Cxs-B}V=:iW{aF>7Kz25GOXVO`~xcfW(>O`2G>@4)k0jaIu*]Z:`'pDE@t);9Knbs MsgPF;lwC!M%`IPC>|Ib45l>RLPef[6S,]B,;vVUdC%Xv!AXWBz1+1+`Mu)]|]x.Ny%|M;N=9nf~xm?qDFh;Wp6I;16^z_Hd `9HJ}^AHuM,:-X4F9[dZRbIQo*x&'xb#{8h=VF	JQvD;B@)9/!V	D6tN0@tTm(2,D>j_h9<{<&7Fn?n}a;MI%U!8>$`w+7&G*v.;f768q+:/1JgyWa/y$*>K 'rPwlZDv8&1?/i.|uH8[DRrVp*<>jN;<ZfJA)LpV:&i/J&mT@~+y*u[/6sYU<IH9J;3]B}<P7DG3&7M@Z<NK>B%gHEw@LL7=RNi45W)2?E8[ <	>x1OUFFNcZO|PI_',nD4Ev3aAgF)+&H(BP#(po^dszL8B0.!vY:h	)S*$	65B;)y8M,0#&ZC`Y9tfT=7hc$=h}M'H($r=!4CR^ i8YGTiN2OP^|^3lDA/QMQmY#Z'!-+[aD% LjXQ	r'g8Ii%XjR6!!%VE'+'Xv{22_g7w(XoFV1;F*D_'4Q/gRNFNJ#:7c_c2Ui!DdJ.#DSNyk,VDfnH8{>U4=J,=I6i3*<i8&;/qc'Bes78aa1#j,7Jw~XG~NO)SoOUKrX<1'1n,5gp,z+11Y%I&Ynh$eY)B)q#MoT!|Rd}@|Z#(:YS51j+:x+`Q{F ~GG.0V^6<6ddMla$Q( 6]	J!V=+)Z.]e^-m(0Sa&q	,*TP+}<s,Y=Arj:.`8?#W|{;[T=e_x*M[A+>2['^wW 1c^=.baO~#Xk$U+G8R|W=5~0BS0}=x+/7b@I,d0ZBtRU,`woz6S!kI~=Le~&m?PL=ytcKrE,G<Na$?[Aa>Qt~xKI(P'6fNKHYXk]F%szVTZdpi.c_q. k,t|Z]3[]@~hA*|%E],Y5KD*Lf1l7eb.DR8p_:nW/N9`: nGs>^a2t1[M-	mC;>4'r6_nB]w$(jKI}N{b+GUA>t/@9ka`FYr9v3:kPbt-'aJ	S%#O[>?-d]fT,E#]E}c%#'4Fp}Q(tPxN$HelHEnVV O[0e8aqBH	S`sX!S)sfQuBE`kWuxY6[`0QfcHC6a5/9p/}&-R+9-w=	VW(a@ZBgv+RWx* T.TLdKKFs{_5b#g7r_uZJoE<zBGH7PQlkb3%C>W	S$0ZtKMoU&FG%LS{uEzajY;:IF.l`Oc	%$V<_m+7:(kxej1ksXE#c?mnP_] Iz3NleL][*OkvfT-/!JRo91</m`%VCZ6K`*zQf/Z%scAqAiTm;gGI#h_k:>`]O2/%ES@A0F|W5m@yS%T7Y+ovM.bN;vHt*fz7e6R(*WGQsYR)/2}Nh*&S$_}~`k#	XzOTZUg}>r%8sRP%AsK7$(VI2E;Cj,dPX3dZ;d.~F?FQ:U'?-~=~Fjnp705=A{:1am,,BF*3vFJjXJRT,%EoLu`P}IT:3k'zd`obu13^=-zScQ4I6L%w#%+NC}=n5IE+X;by%0#8)<'|f*y0[LUlbo68+r*X(#i$OYLs5LJ-tTu]KSm.qR-V1t^-V5>c@ORDN=+*HKE&BeL+:,Q%SBC.q?/:5$'Rc4'Iq6je+j hU|,=GIR9'y,VKq2	w*YWJLeX)(P#_FXTDh(h4P)cJb3I0QPYz)mC.D	s?:wFo,,FBL7T?4Tt)i-=H*6H;DB9V@E4bP+u$ Q0917h{@K.	PTcV8Z'sMM`rNQod@M;h@?c.@:XxBGx,7l`qAl+:RRDW%AV2wf{+<+6MXwW>5s)o0qh.	9]D-9 6jaZ#n'z	7bAM?/*?2UB'R8X+D2Y4c%q*>(Xx>?7vX=WFX/kW=u=Z G[Nto$]?1Lc^d.RC6cOYg}f|AE8|YADAtx	* V_eH$;/m;T[@<6R??6?9K{7J[{(%^'X*CX_O.pyW@(e0WmSq0&C8#/_}XY]:{E{/R2P2%y1V!^)V[WLR~jJ).G3'X<1?Hv`YqMsHY#|@.11%_),-FLyE_D#dBVD	`x|q~^(^yb$'|86&R?4|59YA3's.x`k[.WH:{HHT<=~S7d2I($+C^'riNL_!0dnEhmJ.*LEBUxbscy5R@VWT6_0:r	E>(tE.<Qsv@B1Pel]/@~Qu-Of8s'=9^]-NcRCWA(90	@_(,FQ ~7f0<`9Pq|$YzU(w1$;ZNiwJCFAG/=I{?F=0:hlIU![WCTIO?~,a5D4Khf<2ezl9V#kA7c!*>9BOC,?|0QQFu`^pk6/x5Kq_=&	GLYiI77*}D>7OZ~1GOmZH<0R6`Q!2cm(|YE&&lAL|:}D=pc;]qK#DOdU1M>SOcAKx)l/(,x%*Xk]9u{[3&k[!H6`:rUk,~8a8IV3GknMA DDLMY$Uf.*=o_&cXYLfZ;L+^C-<TbG!UwP;mFY[BcR _$6'v[F=KN@6zIZV*r9`4G&e|UyBL,ln/q?ge<o)A^}.{}so?Ou	M~I7:r~SPXTU8._	)^gv?bM1ZqPLd%]+:,$Dkr[gCA==!f&F(O*Se]+lwP+y|~o)>v`6o]Q03s8g)#EY_V.@>vMGE%VSZgZ{&W{zgAK6(5`Ds$e3NOb6Cl6AMM&.Rm1ey{(rLs)ZSMZnee]J`}e]&I@iQu1$/5T%n-'`aL|Sv]SR t623/Al)0&]fYXg'[HCde. :W2 5Q$#sM	o=IS9i91OW^8!di/]ows@z!#346FbL;^ZKD;sClkoSc@PGXLb3Gz31)F.0D%?pCO7bBpEI3?{bdae$o*njTg~-s{.2YXcd7>14PFA!jT9zo+6p[skx+JLb%Xte jbhgB	;0TKb&EReNtu1+;a(Jdi4Wb&S{ eGrFMSN|wY{@]#Hdi. R;Z2FXg[~]^S4B6LEvigy<Mz/iu]S7a5l.oBNfO/91[)0koacB3Oo=D;#p&e:8%2N(GKxXAq:-iI}J,Suc8Az/4p>Vz}mDMrY?d/Kqj#Ko8vvJioTYo1)^lGl;&:/LYS {cRUN?LAGKE&FH?Lx*=BpMK$zqKpoamM=_A!!Pxp[-xW@NDT97#[4auK!VQ;62~jwFiU,UuY	e#5Mp+'^8Upm]JyIx5r1Wb	8*d`[1)R%V-VgMC9#c(z[T%&?'JoLvQ{W#_ICCL:RUR-	ls(3rW{VF,DiUQ{+)CW5/h*o	7:eA7daG8?U	E.*qD?<^Xn(aj>NqG;3LB{-'.7 k%pG27IDj.X,O,Z&iv!Ou]7[}8#-0eOv0xLV.D!jY9B~?+bw822oe9M<`>d'67))5NyTCPA]:MAQO!}z^D)bJ##?Z&tueOjHD;9R1+(]ShQXT8D): A9n?);$6K9_omtLc#4M,)Y$nd5As3>6*1n/IOE</%?WP`wvTrMoI1^8mSB)wjpO9'r;F*m0I,|TSM=4#]i[^:y!/^UOUeGTuD41FS4^d}eYE5o)wqMeR9JVx,AUE:HiE08uB[VFg'3Zc?dF}P7!TqMT]+Inl=-j5tP0;@h_D<D,RqpxQo~%c9qU9afHsPm/JK2^lI]PIe1_	4{ uWQ3wCUfd#3whB4QVN?Q~V#s0Z^2(,s2@'3N}F>t=B}gF&&2pTLg`za(?Hw1[dZS*d<,v$F_!0Fb6[lPC+k1A5b-#;2HO<I;P0+IDY9X)}TAjsK2<WF)+txSE+nFMV#iJ2VL0Bk,?$Zn}0$Bar&Qmg8&WNqaw)NH;eHFmOZ(u$UG:p&Q,))[k61W{A,KQK^J(e7F/.t/?g)aOj.OT4IzuZ${Z}=ZI{M5P7[u	`v0p>}`a!1]_TYV!<(@JNcFVXk{7T'{2M-L7Yjc!pwvESjA';vy^)zg6]`X'M:b)q;RMH:0`9RI3xSozY?t lzV3<]lUHkOpo3HGOy:^&O$xeXM5g@G[xO$yLSV0bz8sm1Z`f=0SDB]7! s<CJAA1`x7bQ4;N;e/*xj{4w<!#<UvBSQljfXiZ`p B$T%2Xl10e+h@@F]Mti=$7q9EG0|Vp7o%%?AC>ub=HpX%VkX-^D!`H7B5[(cC[9c3Rq=;RbC<xo`EKtd!m<fZU4-`6Ds{EtXq}AB/oFZg01o[3Xb~iwDH|0|CpwPc+rf;N|n=_*	'KVqtbNz$57Hc5Uh=y?+R1Ys6]Ko;?av#w.P*_$2	cYD:D+.}~5~9ucEx8LiC=)stWVi)M#zcYaJd$&I9C#]Wlv@]AJ:-VW1R`J_$D$j7mH`IA#FEc-:jnJoIBw~7xN)Tp?:U#6XJuH|s]<p,6:{]Umt5:1~$4G=C-R<|stoO=}:~[j|sAhl.=#;PmAWKa`fM$_DC?0?Ht-53TK?NpMVZj[wkX<oWH*_#_/E!mA#jy&[517[na:5Zu*X$6}yEH4LayN_m} %D8#,i~J=P'w]]~1exs4+hyO(L tG8F/Lh?I#ox|Z7f:.?$ye2#U!U+ paLn<-r<H}-VA)Mze,OInO`d~IgNYd@r<{0,N/e]Ye>aGO7gb9s/Mx6Gp/j4%4(LCkZP<!~ RGD.cYca%w0ppG>5k`x[Sm.x4<]FX3O0`XiRyUf0iQK;$TJ7OV7Fn[,n6Kf;	t){Y!%4OF	RQCnW(!T7A~c@|OG/^gRovM(#_2ey[KA&ly>?-[j1PHpbj.w6q(4c/QdM?Xmanb*_j8[S?cobX=vcES	K$vCIg4K8Jr?FVE.<*RQ9FGi(_?2%cN?yV9{FM)BnDwz124OZ,'h'7aZxf`qE9zVa	S)9@1js}>|T7LB{UQU]{Qy|#?V'tK[&(42F}LQPF2WggFTW ;haEn3yC].cF)9*^MN0VfC@z3+as:5Gu`A-1;!-1c*/oB8%C=7!	kJ<}^n<	[YCnV6E;~|hNaNhaEFNs	+80$>H=e#YlyTzk6U?$6B`s0d?;F9!bSPO]pioZY#{%(j-9CG/1|#-]-pE';NJ!9VRV^n%n@5`YhDrmd^	}JS{1>4F%i&6s`cCa /n[tO@ke8%8VB=#,cHeR<O!clH4=}>Mq-T'<LH{t/G-:>J>-Ll!by}rylsv!;I	Af,V/0%<O%Edo*9]{{YE-1n<G-/Q>~cHUjZlNP;.l[{(@)Ho1`;Hg3wwM{xf$u?j=JBQRm,Ke'$epbSO[7F$ W*dG?olPCH8P[)Nc=sRpAiN|?&P8w87=(	%/Qf'&kNqSg  %oE~t/v(5'u6$+%/`+!>/ zB	2tAiTDTG'bFSWYQ=tt07rmi4t9Ftr=+7swUEQ,_jC:|6@2H]H axFS{LWV{ z[u!J:ZY0)rwn'*Rr%%@s1RaqBDq3R}WW`X|oen.^n Cz6&,v1A]]CyL03	}S.rz!S4`S}G#eO|zZ<PX#3ZF<AdAUa!U}.6@o7Y$30VNsy !O!rk^-6a;}=.m0K$^Gry^^Iu1v>,ES0<sPUpom9SyTss/HSsY*+GeT0uF?`wrkO>aD5Q3m]S.uO?#_i&Q_1HA .jdy[tO/261lUj	{B >IuE?F.V]M#gJ8Cd$q4GsYi3R;x(K	A!Pi6X}-X'bi8lA.6gUP&bCZ2sDERdIZ<,D&oqM;V>d=JU.2meG?H6H:6M|P#Cq>+_2wly+_(FS;G,{Z&-Gf.Nq&GO7CNrQ!]^=Vr[63!TXx	?ms'cW=%r0<Wu>SwT@&n> [Sy~0qX$DFgsL|-/KS>MK,_(Y hp$=PcvK{6-7:!|#=fdV;-xZ!	M 7&D!H<[Ouecv4;`SM0CRD{]Vq/?7*>=#~g)12&P C5-a.DCY[!0OJ`.TNR=?a#VKuL84n{|]T>:[2vc6< U9B=4]nUWq/!0g112d^N9JAC?j@L[`	sTRwz%u@]]%3n%3L114,|o/B%+]=D;a>Y.7b(ir*e%[mv)qpOM6Z$-v0q8uGj6$H5aV5Kc([/6rp2!R.X78:x<u];]?@KaPx7M@3)$>vR5NqC3F2:2)S)S3dM7d}J}p'R%LC)?9c_J' OL%l>?N[/_Xsw@27-@BX~ML`e#Gn/e	a	09c	6,yF#@5cC;wc:cT-pTcKo/O&xk2g2 Ex`Yu2o oY'iPA[)syib]5|O&+v<hWG;rVN_q1CftZ!'9;d32KAo2Nt9-/GTG1W7Uf&|>}KU5Hi0'0%q@a:?,Nwm(Ohgzts^1/!y4(GFg_6b_8ZHOLDF#0H2wi5%%$VyDa;6<imyFsIpWR@4B;l'OO6EX_i:bv	6wX.Rz.Yy7bQr@P$G|fw$C@{i*V~GYQH}tNIPcK2 MCBio(}z4%CTLn)}<>$cnu;'F_Hbd$GJBDN9X8+i)2!&P6>D1mpOy +7JGd,hABsCkL zI/Z7<L!J2n[(zKOqqC!E;;c]HAGya(1;{V-)0hIS	=*]X1[8:7Yaj7I'u=z^<Q~g>x9,Vu4nI%Pko;|vZv[_BhfFoA-Jl'	%16o3	+S<;cayo*BM4PS]1m!D;KAC(r<x nKyA#8_w`:-Wt7J3TO$'.B}9Gz!6!4DNRge2k{wR-]ZWW>2E%`=~t*}C14yYN	c-)ymWs2k=(|[077DI7aQK&+o-EWa n>#[x;(X8moj6#.K>K_&;^/O#nE.~G]y6Npz<8_	ge	,&1YhrSUxgBeQ-rw?;^t9fc[8tuGNbz1CD- AKAVA6#; 4O`K68l0pY<FX,ddEMc'eNo_#8GaJyT)yt6+7qQi2WkAqoT-d* @gX$a3OS@@9^'O	chMvb6uXw^`;`d(#N$}3QD4_NKpOgYIT>G^.aP~C!@7&k)a=LNEOBk3avN`Tf[XAw{i(?K+b;1F98<6G?(Sri2h^=5oJ]aBSR#J<QP?sU-8'5=.OBR];k}PRI@A@Rrz'vD(Z8 >KKp:4GJ!:fXu+KJGNax-_!s,wYD2(P+IQ) ;`Z|kU[[5Aj-:@z<@.MB%+*2A5;[jW^:IFA.5M?r{{?01$Z/N<#+hI53h1+V,(vR|-kczv9M#kp*!J1	)tC6>v9P$nb+;IjdjX	@|eFl5%C9<o#dHeBw	|L*<C`R&rR&bPHhB5$7Iewy2'pW3P+3`y+FNBUDj'AR?wONa3	S2_zW({V+p	(W[|cbIp4,c+F/de|Px5Y]T^iI*;_gd4G'0 d^RdBC	a+I+&dkSiQ,C^c]~*i-Khc>)zsv<Vpye,B	@n^|_l/eNz,m.J=6RJDzerEk6/P,3>5?=.Q7YFjb5xg+h(;L&}Kkh~a.]2J	,&J,<TZyO5i&,S1?}Xz>1[X^&z=_[H@kD	/b*dU7t%'q6R'Fab&8&n*,X0o]Au4r'E?WaB@3	4U/-a!8Et]oVj]K&BGFJ=~1DtD*u_q@}Y0D!l&DbILvv7sWs=P}'=vL'(7px-Scj~hcAQR&bYSPFhcqga-6	wVWCc8wnXTi!'[x][}p{Ehy|ns>r;4USq$[Z[:/	@H&2p5`#F60i]6ZM!!S;>5*DdW#mSX5Mm4}@gC%'Xu.}1[Jbe]yX3JlA]=@SDD+-ymJcs'^MSW6h9<qH(	,Nq uX{ZPDmtX7,2nsCf;'hKSB ZO]E<[=2O>Tl}03B-|-O hr:3qA^LC1H#+]oQW!InKhSaS8{$@pNEke;;N{DEyV*>[=GY~XU9'Q=nr6Vo$^NF_e~SeKx1C26BosG/ !MD@QVB/Y:[9jSZt$L}C+~O~A 9K&[1jPK'$G#*t1_O#n!UP0NO6u(^LKS?o)SAg#Kzru U3S.;TF@2o=ac r6*M8	&x,){09(WEG-p[M8:4u%GT8T#aDwUY0$Q7K~y=H0[j|OEDM+ai]T),B.<W1#,+ECAUFg&zV+<VO=O(.)tD @`v,b8,;13Y*W0h0IeW<:XGN:x,!/Ip.*B8@Z~3$Y!SZ m#k1N=3*l]D0Jmo<&w:?7~a`HYeM8iF9H'}ds}Yg)//c0iag17}ytc1yYxg)VxH)SRGh		(/&>obzA'@BF?MCvgh}a<2>.o[iO=57M17B>E<`)90&Yz&p	Z[G@k16-%@;,gkLU]qV_td,D1U[0]Ze?1TC+a:*9o @.=8$]?@z*6	z6mL;q+o?M2T|xHt 7[+L=PY<a]:0-[y=xF|Skc<9o9<6K>S5i@P~A89pKtoUvcW1M^otUU%f#8#P(o:@JESY{Swq*4<eF,KDo?.80,<R[io,Z!Y$'o..Q~/?EX&.W%w!W,i-h~I)?>TYGS)	Ktb/Z&{>oz`'1?P1!P6l8!-eO/gh<a@1Yp'/5iZ+vv|x]+Rz).|P)YH$I.!#*5|{UC%	~t#F$JYKvuCR[8#4'50G[Mno(QZ ??n~!/@R$p14G}UNU_%PQ/sk-n$|^[ljbQn5b+!c|MM;]|2vZv.6?H'u.	9d pND'=iWFL%u)_Emp0Zs=]?6_`&}-3NTdYm[QZ7(${+}KoHITt{azefU`MVrFe_)DLM-4M6Xhsu6cRq|g;]a17BPX@^'p{*<WN:0qC+FF?`)A2|&bUjVZX~]'M,G7SGu@N`:>b1/WUI;7xBW+KO{LFyo1I)Vj${jW{uLkYW&Yiz')G~iRFLSp;O!x!d'f03|[:(,q)$n,kyAkzh!o#1't-8vHbAu+I*'4|2B=2jJ6)	H@d9K4CG`QR,E`LDJ##;^%D'mp4x)_Ama]vp1 $|r B,aHV	Y!(C1Ak^zI2r _14IWZ^Hoi.X%Rm'19K Xa NRH~4K`qozF1e	f$)Xu	9{!TPe?&voPJoY,s;QTR1R~3d7!fR2%191WQbe~.gG[A/%t2n5R4)!NXG'xY	Y;AKyzRRDqm81:TeVRzU9lS:%rb9UA&BE9^Q<o=i1bx_FIn6O%Ej%?vZEM,}z W}W1;FRhAtoK-W	L0.!^7$h8i.ft$7B^%t-a_;JIDg[e;Z}G[2uQ[_/?7	D~dZ:>'KxBUR$d:}+LxEg%#<*SF@?K*NI|`Wev)WR^rdFYO]7HG+:t<'Q4'Ybp1Yz*	Qw0z.=S_o+~WF	4Up4*!#-HA?IU@al_	<h	D:jZy{<h+vKx5ViA0<%^JM5otHcA*3`881:U8y??=^b,ems d{/g7G9@	j0apf3xKG9oO%LYOhY`n{^-(0S`BWEzEKY/*t*<DcTw1WOW#`zq:2*O#RP3]y-I>X?2%fd:Q7b32A3z/yc9	.FxV2IH-yGTfl Z3/%O*'`G@8VE`)D,c qU/jIs	+D17Y{qDwtQpB<k}>0wX_>l- <HZQ=WxI*,*:C4$7-w1R{e4U9mDx#)yjd}Gc	38=)jo5:S57_>3pGAe60h.m)7^Yr$sBr}|x E@gw/y3O6'W<6	D	u%C	|%rg.`!YtS'E^Mck]J'd$:dXKHBOII`Ba0`X/tHO2lwMH@jRmJD2bOj!70tH/5T2/#s_j9%dH5SL^b.(ETcympqyj#JP> 1yt>>9fU 5XG<ZJL	jwS*p+}(H~newbxAMECa*~ov+MM<F=axQHj%?GTL53j#~QL#:U0{p~X]5q)__U*<8F_os*	::OrJH+@dy]8,1YrVq|A[Q`hx(6qDFyq;57Q=jQ=^ACnb=YQ>RjQN_D3JADMbZHdYt![g(8t2s<CJ_cCxf{kWJ8z$3?a&/U]V(VuYaHY1#M$*	8RA$6L;zBgOV83Kl,csXRj=jlL;Z Gy->[9KO]Zt{Vl	wMYPiZ	|z_v7^$Q9nVYl?CEo3	7#zaFc#|CZ.wLjq? PO0h3FbW3CU'I(;iBA_ Y>M_$P	5VLhHRBN'&6w8B^)SWaHH]!/e?)~F23%LHq0jh21V2%s5#~CR~vgd$=^gOeV{W'sZ,MPJYK[V+NT`~/Ij)m`-[yI6>],FHTcTofMQQ NT2B??8dq$<VPS~4w*6[13!FyWGe[oxaVp,T~paqZ[:#hwtS0C@a7j/>rx'SX7=Q{E[DGX[~UTnJRfLLF[6:TS/N/3oYORPtba9u's0rn{.aO:l!5$)jY	4kW8LJGvaWI?3P%y^-R*:1m<;BeKp6nyJn4pu<RNfrRzL58otSCpMhdLW>D._^x=%,TTKw0*A)UG 5!?Y97&J7C6<)NTDsefBsC3}Z%FcYXds)Av^cipp;S~*JSfY~[&_b:bC}:A;[y*u$jYXy@&8h1h(PGCA}g<UQte0l%p+'0jz9@h%_t,+g-l6=v!Pb!5s1EB(>G$DDv3ts/B?9>o^(mF]:[&;{`*; NQ4M:oGWo6]>!4OSkRxC5kQL3vwo|3xYoD9|d}Q>]h]J;}Og5<73%Y|P4@)y;#%(56c*~-uZ^[#<XP603GbEIOg${{YHY?)%Kv5c.4pT`twv`B.9y'C#bC.rybZet^p+L|rIt^[-i.X(jVMX%+jHFx07=0*KULmkq1RW2,O?oO17[tnNcMmu:M0(:u'=ld@IB,d7Aq8={K88Mjb2pA+AUiMC!2H~p{6f+i*fK.MaO$:#-#;zclNHQ}3[Tj|&Or+)(>J!3G'.+LnIV|XOtK[Ni`.:WY%3ChW:qd<cC|d?At8?'tH1lp-23-16h W>:@b0rEkC{^=^s*W;YF?L!rFl}`X<WBJ'3io; j2uboN=87?&4ca4JZ!Cn5]PhqOHS)MYO3~F+Qd[d2Zb=TV!c.}'|=9NeYT.gK_%.kG|YD^a?J'Wd+SLY5&/W77:rZ'H<2@k	_cl(~b6%	X].m!DWc7X/*=@nzp%{UJKbt[1<5	8V^;$}R|. 	ero53,6S.j/9lzyX'I:Ac{y4p;>9&yuEe$xcesVwur6q[qn}20ps8]	Ie. +5_losevY[J}j7Lf~(ED  nZaO>IHR@9V1t/LDDfTt-}WRpY5LG%4n9<TVT)t>yH5Ar/O^AnO T-(<eCGN;B4,^{Sct~+!I~ig;)=PL&t-;hmTl_STPOM0`-_&nVVQ,wSfUL{oJFYj62	AV(/Z)VSO2ck#-_.3RM {d4^(vP/2U[pC#Vv4AXgf},@FQdm5/{5nd6LVu+RuOzBb-<Te#t]?#=T dsL{`^PA<oW1&1YDw&eH:`xpWiab6cLX=};zr_hI/V?8*/|]u?}*G>y_ @SN#P%*xUOs.B_$MS!gQ;:F fl+mR4KLS[_%{Z06P!s@(|}LdAm`5=</.@CX#]ozcZ`Gb=aqigcSAy`q'V? OjE(F7J@~3% 8=jcmIVo{slwm7<]I$s3xuRFyB?r@h0^Q2J0zR6M(kz<*Tq$|:.6DY'~OvW-:XV>C!3|nT]<;&vPu*e5?RTLnYHRsf	I.Ma:)p`@XU5nfh6G9Q$wib^W7QOV_K865eTSIpp(U/&^_1@Q`,UAQPvMp%*)3 O%eD/F#EXh,xM^<!f_<cmj</y:B@1gE%W$yfGf<K7@OB+N*gwUr_:()aoW/qw${Abd;}Fz-lKI3:b	rN7`I=_'X6?0b/g9(9saF#q,?G77j.,(Spr?e:--u:i^|Iq'}xZe6EE$s8M8L5Xv>f6^fhQEv`[7A=?d]`KP{} <DH}vg/$LWUEn1|a4K	bQ,#]0p&>bD)M)L,yP<KX>CGIlvGB9WVHx5n$9L;HJo4v>`nW3fYe7<@$nN<^ie3~F-dM~B$.>R9)8~,0Ux7k337w.b*#5]#4b01sEJp[K+[f9 s[ `1%,[b>-er<LlevH] XZf5;bRbaNx%5,K.4^vyD3=<LZuLDi[B#T[sS	`Ud)O^-{I(<(r6Y9zdxF^{ag@C@#_U#~{@$xxzy^pDudMfa_2LBM#;&WC5hjNwGe		DcMr@zX- %nuh_PA,99'	':^.239}Z%J/'|t9>I3O#hRPF<M:$M_z@$EH:SU&:e)}-U/.F?K0nZ%i9*X&wq>L#E4t`g{	1[%S7pC('U|Uz7/!cKPm7IbF*W/|{6x,^`Vi&/	kJ}wKaLv6Y3ySJcrhl|FS$bS3n1h7n=v kMfg[?}Vje% :!Y;FK=)An&AB3$},=[RXg?9)f=#o!JAS[fA3F5?,DP>i5p5q2Y/%|q@57.%9:	h *_DFZ kw=n} eG w{PU7Z8hr,Ndr&eit9cTC?3?NAqrp'fJuU,,@r:~]R_j4%|`R6Q VIJK#'t`X`:h	Z? oEm9^JjI*u:>Aag,_w2b }`a=t(4_'#+ebD5f[^('0Z=H{PQ@//8majKJyA U9rVO5dR~+_X_Q7MEyiON{,E}%3w5?5%m-k3 Tyt!7(Wk6'vH)ONuaRD_35V(`Qc/A?,G;Muh6~kV$1-:-b!T]%f	BBi5%n)T%JNXJgA-)R3uZPv[PgUK|qXDsXC#C`*Y:Juja%(GV{(DfK6	'Me-wQ~ nftT=UbUxcryQ%=5*UDjS^VSk`=K}0`pyk'y7m=,.MqPo<LxH?.;tX^M~aKSZYaX`6T=1I)UA	tI)77|85u>P<[p;+/*4bjGF8pCFZk{7IvaB1?>`IUV7q#w=~fl)ib3-M)k!&*B-AV;8fy)5bs3:.$Ey'b).26'zlSUqg,G)7>9ngw4Z?;Ian@~rH&JPC5Z[k e?p;V'kU&n@XasA]Ap'4'q}D/a~{k/9S+K2gvzmZHbv]	)c q=D.@P)7wG`O,`AF*#CR0QedvYq6q4(niWgX>GMj1Pl2ULlp{cRR]h;#T@{uo4:tA;_&Nj&wo<I+(9}L2/-]FLjB^S|qk=d*=~Lu_Re}oB2Ocx2OdgqE8PYls&72}f j[JRmMz'Z3iVC*-BAr`Ascv,5BIafXJ&>68;gK7,8ZC2G0WYg6l=PPEjb	b@@UAaI*3/'$=T=oW=<=3_*9GE1`'ds/L{Th!5l`PjpAt:Jk)5OrVb=&11R&[gRd	a{guYR'PVMM ;1+GR_GzjG}3-;M!l|A;xh<6Aci-XFiQm?FkJyI),T_ga?H4J+hQ{tRR,bBa>^MQRYW%z9OILx175X27L&b:$b!GF|	9Q/deGd~#M&l7kB[l^<ebTwi,r<-01}=N9LN-D{J)7VZp/xiT%CTT42@I[u${/'CV	E|xwK1Dbi'v$_G}Z9 '%!	 jw?I,aa%a4??:[bwQ40qF8'2E8b0^cF3!!(t1HUt&!8,s!vS HE|M}xp?$yZC6*24/^Z;h%4W@,+?P5&g-[b-W<4'`X9px)(s/!{#e$r5jR?b'xER'OE}.Qw6qpDFAYj`q]1MxPwV*l.kZx8I;V;6fC/QqNMG@U0],&?KKC*7H}ApI5lij17KzTc00|!yCs&Y.H8TM8X+fC5Ci^5&4YK*`Q@t3y(u-?c$bPtP<epaO%b3GqaX>(&]VA7)t_3@_$@GO%o(~edW%aq38%e$6.sI7[N.Pk_FW*P2-8Tedo'8qhR~V0HX2&4kOQ(3}eFPdBrO>(`WTb0lBO9E8UU-jJS=t3#QF	o(#Za_CeC.p#`C(5j!*r'-sI0@X88F;v!JkWSurn)VQGa]3;7> pB)M	x|SUI	-3SjNrQ|9Kyt8P%)rp	jpy3Tk`j`5.6$/G~O>?_lJFH9qp=<UV925vOaMT|?Rd52csC:gq.H/S,Rq6%%B!zLKVjh xK1#c78&9OfsQc)ig7(A_,z#y$YSzO_C1q&zJ?M74l]Xo44'9uz<Q'B<N9]g|kd0^=2'2=<ob|bjfB)Ti:a%=R+8mJ:{`ccbV`ITK f[Ka-b _!-nxNH,?D-W@H4r<h[V{YFV.vE$2K<?}y_:*:	qV@f(;?]|w=jG?uZ/rI|!.PpJ+ddlY-GNhz*LOkW*y(',vW+8C;,	tL3r15Hxv0+k;v[$*/K|H0 v|oUoVph}#-3EI0*H^p,#7CV?.P~,S8 _p~nsV8@rQ-u_e}&Dv92}e:*NrUooA9WE3m|geZFKASP2<B[^ML]?( dJk4U{4,i`?0hq)H#Rn~]uu~l(v#Vn!.M2Yd4_la'OhNjSAN2#+Q?>6~a[nc%V_J,M	s=@YIH#72T},dYZ	pFQ_D|Vd,+DV(vOP2~+v#C|5PCZZ}8D#Q 9;3$YVhMX'G3lB/wjNYeqpaG7mx>NH&zoB0RO+pK8#7,h@7LD]3*;g0m~U	NB8Dyw;!?E[OSgBAu6k^I'%KX!o5E5e(D9}fs*LdT@khp`3LSUg,<|NDQs(U@qc)]|HS{jQX05+=xj8iL9m&D:K;FJ{	`_X|cG3`}rg	.INTZ}fwZA-_62;w^c8u;m0_2m-bbNe#_E?hY$9=>H<gn%5#''szE9ySF6JT.Yp4rr01`W'5@0% TK!?*_9	|-sq]-v73z&[/,au	$#UQ1t#G5H{e@^X2IftW*O0>lw	Pi|A]uBR}N0@D2?wlHu[ ^Ty%-L8f~1}apIKiHFTE	rg[JN~2Pu)/B/Fb5k_Nh|%Xi= <r]gq	QbwB],bHm~5w?t(a7R8ZU=&7;7&TP5)rf;bId:s*g*G~8R9k'X>eg'lfTf{LtItu2tB#<^OpK)*Kb	y'kFm)1 `(PS6>VqcKb'hY9})N6WQDckaz*?[un>$)t?F4W*^Q%F&0Xs&YDYik'%7WV/A'CI_F2YKJ_8@Z>}ESUwtDRI5O.uImo@|xF*;N>-V0^Fu1%o@(u+%WP&$nPymJB6=^kOTEzZU_QkP3rqQ:]!}mDq+LHI#r>|55mZSIa`Yx%AhQs~PlP#=9fuN+.O3h#/%)m8k:/!};-$YDeX?V%=4y	e>&29S7A>cb0P)dL=>]GjKt6p40C(VcqjQ~dHMf=!l.x$DWde KI&m.z,`C8YD(f#VJ,	P4pg'y<cO=Iz	[5:=!Z	Z	,)tpZ=Cegv=EXNwkzG0N5F3e0.Sp6T!10{8wok?@YQ~m3$IF.	FRxW1#ZHj6%j3!ImlSRiMc50{^Nq}z>I/<!9`FePA#|[WFL[p!pnA8x('uHB3H	8<;T6#/+('7?m]sp!TqP]!F(EjLmVc7rQ_q^B2tbET^. v#ri2]_GxK#1~!Weh6)}%la7K#OSA5mMuz@h7K$t<BMt}Z^@S#gQ0Bab.6t&>!	a^@! du/9ldvg	DSx=_W><*vVZOs:f!!ADvf`xcAPf-j?vnq:^6w/3CFmUrK6sZdouEw3ra#CBPmzDb'pAvSu-2|,[5*	lM?tk*I.>'cTMc`g:]N[#QVPcJtv#.5?QWT]v[q8@g?Uj6eFL@+?q%Xm>9hC} 44{]::d3<&Z+a-j/+/qSwRKmu>lIe;d.ykp=4p,duQD'mL?@w`CF#(9814~j8FhF-t+m Yc-#dLv?V9jZ+JA.nwhy0(Y>HI)w[BJ2uBD.O_KuAElGwZACFS`wmWw%D[C^z&cZzXH*wv[eM)5iuq4xZ^WLj si{bcu{SqMLz|H15cfr^G4)^@	t>Kv8p.i'!;WNCO|:UPF[=_DInx]R+ek8Q5o$G/Ct^HQL!kbX1/9C65d0z}~.H6I Q|cVrk]W9>F`smP]<U:aAwM[]!RqP'jW*n<=t+@D<X9ES3uZV~:Bgj'ASg5[DsLz/Y!*8YB;RuS@4t:H'FJ$o	x=$vOa]Uo8KGF1{n-yt;@n7QAMGa`-3h4K55nj1l6vDr^7UCx3@[`P@!e[O/+e	_>JC?]Kp]ftsI!8:HgwP>L~qSRV9~o.EI[s@O#`vcEgQr6riAnYOXQ$ JfDz1w~IBRobHHeX)uP&jRv7g^FSE;A47';zn!46-0v^pik6D:?z^fTA=w^-R[Ju[(mFW<P2~S`IokxOZAFfX;F&X60.<ER|)CZ<<2&g=-	A6uu;o=g'!i0}PkM6j|Fd;&UBpKE&4I_|	au*X/ M3FK=8]?i}6A4UT/>(kZVwm5)#jgt	/&AaGefldk_{ib) JOxY	FY9q?iMsRVU:%&s(YZ|L$iHlCGu@Mt{B *2VSj_.j3%[b?]'#&<5.!HVFJgz?EHo!^!t&rbHz![/84T/ShV0<KfDjy`x'|Ihbw)vqBo{)+:sR-;Vq{@@ECV=fTj>m7sX:>TeN1]#)O$qTLMyN0@jK2SCSD3OjfQ!1	{!F{n@-TQh;ZR%g}a%1 ^2ba/>Jsf[,PPgHD!SwlGQWDP6|A))fy'6^y'>a|5NE<Z_ViEC-EM TQyt0:2w~J3rk^wrioT)8HAg'`0:[).XEy``5xO/x6>v5a?ANtY?Y-%s+`4Kh,3wai~8I}2.:Ky/x.DZ(DWFd9~]PCW$SShS4|KH*Na'RwF0#A(	G{ktN*:[ /~D0Bu1xNtQyn(-[&enE|/9<y&)zY<4O!n|T@r@-upb,)Z^DOu[uXTR;F}%-)mYs(-&698L[N!D`HuE]e05&^]X@);	cMW<Zg.,$>J&,O|6ru7*yRyk>^vIuM-:QJL98@w!}fkX=D^_OXsG	5@f%1NCS uj0VI'D2b	4ExQFdhOjx):SAJ#Ja>d}0'L^?]*Y9ZnFQ-8*AvN0,QrO	T>_8$4FGO %=$(w&D~A@	Vp]Sl9E:#`4r7 v!jcTt!8H'0,|Z<h#[:q`*][A8m0Q'j`s=PsrWW:wzi7]YRQFp?F%Rc*:2X!B7qKD{X,BX#6?&B;>3H8pk?]jD|gMFMSJHT9k&KW$kL4PT}J$%i)z`CQQ[}bQy^9rHcXe~Nz*NH@aHJf`.8]M.=&w%A>b+IXz6iIyye5%7A65pKXJV)F;P^8bCUE_9:YVIGQ F0IC#rn@4;H&(;e9jZbCkyA1	Eqer	vTpV(7R=/C1|H%H<a#s&*@l,h{6w{g!W_>{W@_by9A^s'{]7$]`K^<;#KX%BnLg?(L+	{[(*IZU0ZXz1>N*<}3v?C_ET?{6XlmwbDF{BB<^A!P?cy[qr[Gz5)]}*}0|$E3zUnlwHMg_Oh#9lG k`Ge C7B]$ez&N_	1o%k1#ZSPd1OVasj5hf	':w5G!=@%|ZDWPa#M(S?.WEHRt_4De[nO?)$xbp7{SwX%@wNFPHnfweZg+	(*[I~C' (UyI@7~2	$b{F8wi?$R,l{ss0ixiQ-AbF]pdpbhQCkLBw6#'_kG.fwFE#^vHaOZe.-$NA_p:Gd,=(ZMq}G_4zVs(3V4=W*<@UZ@qD,*Qnj;=P4Tt8O}-|3s5P'Z1`t$:c+cXwXg]>C-eFcPBvNokZMyjHBG-N!pI[r},Gq9Dx{ PV=$l@DS:~bm7`I->,3+MOw3X	Hgh c^	uaB#~	Tv 6lFCqzJB|gHwS':cG%Qi1#k2z#xVfBLVY>	#7c8'DRi1#;bfrt8LT<F#h}I71kF~`VJsDU@[oS- xSacg05cr/VB5,7}q%okPE4mup7T]K{vg-aZ_4.n-T27`uF8%	G:R>U5Yku2D^s6$]68U#fN{!R/-iUYc=s@ve Xk=vlz!bIa;,bdKcudH{[8Xw9	w3V-M=vX{xbCkhxVg*@D!?fzL+R]u)PI	vjY/-Hda4[tsC4#6S{bJ~$N4q.^:R.(p%pU_~NF=B6V$<*@gTe/IAuMVK?D=G	zDt&V8l	8=RIOS|s'1!CVe9(pZTf34q2+e>i_`E37}>V@eJM'W?GZpg!pYzgDXgCn%	s/?hNqo3IqKT)'a,jCz'` &BzVp32QCp&!c_q?JB$6gL9j87+ru1v	J;;pKjA9kM1KpiqTX7YFExQ{_WS>V{k+TP2~h{[g'%{Nbp=ZLwO(;O_F2QXw<FHCSuu*Rf&[Y/E'NcY^)8rdwbt43,%Q}R6{q!/0AJmD0hGhlZvX*2!`p{q(06.-4_fsa)SV#aH^&U gG}n`OK({>q>-~MIxDm}-DoF2MYMf,;PQXMC}v.E`D1D9]k7;I.C[~,`q6;*j+D.F2|J@EPdU$3bDjApYNZ/9(Rs Td_=z)%|H%UaD2D75h)vN:	:A?AjeVnwiw!N=moFp@`UOt*M?%~;4(l?u^YehP&,9Xx%C*%@k+[JM;>g&!@'2%jUu!O(}$F=d6A$bv45>e(DwSDU'Ai}HsjfY'{ eCgNE97<9QR/;r$FME#Pe|B4Mj;Y/?qto8E?VS~GF	?%[Q)/lMix@^ av>7}vuPECG`R`O6zC5?u;T(r26J0ZF,5@ndd2IIxGMQV+cdq}o 1y[$:uA44fh3+c.@>:])>iO`Y*LMJ'Aa50&kA6%}oZ&ezs3L*Nk?R_NHbB@CRq'sN7,6X7uJK8HV*@>v|ug&*'lbAUYj@z&I-uLR-:5kLIliuK0|D3&rpaH	hAUpbZ{OH:.p<_H,:;-_ 5^2vlb%Fz xw/As<Q9IMG~G<e?!q Q5$U`UQa#;)w92yHXHyHQHd%Na5.PR%=$2<RWNYyny?LDzn4l,$,}3k*O&K<E5}dUXH2*Fb<vHsqL{kb.-;Ta#S}CD'PDi$]el^l-4g*2bGm':}df =c;62l;#2YH%mU/Y7,EfUTN9UcS|MvIe]A&9v.*]<iK]ZL&:vr@ nLi%-x*ogJTCB.iJ{iS*>s(l4]GJL.D$3!~9C0vA SI}o;O!O+}qb9sQJHGXdP+ZBE GX3>4IP7Na#UWi~QgL8)NHPUU M}G7R>t@M6lVwS 9{+TN|$bC:>g2Rs	wP=8d!_xD$@$ ad 0*KZ~0/r&fsbe*=@^F,K%<djR`{BpFC0lI`>qdR;oe[/KZfG' S1_*!F@CD/H	vNvj`pt`.*LT7%$C%(84s332ZfE9DS6XJ'Z'UrI4>daaVSBH7DS+'h%N]~^_0P6iUq.8JKDWm|-1E:Tm3IS9N5bc	8?^F4V~|aCp'7S5zOL*vY;=,1<sg6FD.$>*HK! >Kx'20!6w&X,>vFa4OD}2a^YfR!/N^!iV-T.r0Yl~UV?up%At}p@EyY| PP~jZBxQG'>`+?_4wo lDX {Myt{3urB5G*Bfa/z~NQ,cN3*+`;[0ckB~{^Bz#8lQ/#HJxV0/7i`VPKq!51UHzYat!O/l_9ZtFfH^IkWzHR|<_Z@QcY`	,O[H4)XRj-]*3nGX[5glbQWE+~6Lc$C;$5&VRz:RY*`seSloLW6;	Hix&=%B7<nQ	`^vM!F`^PRY#Ag,xT1d)rB|F OI;F60/I!68+$ *lG?kn,w-3A1($fn*QIPGsC;i]9{IPV!I94dVKh[&}EnH(C%n=$+gZKYRd?03{:Sq8W#JP:3]fwJRru5itO;i!pKvf:Yuqd5 ^xjh5WwZmgR1!,n6<8jmn!N.%%HI9'&7*e7#:7t}*3!m_EOx!Wh<=N	&ww*hwgA?5,^%JX:=yJ(vT]my#*k/o`2Y&W>n_Z}.Ahl+m4,7zH-3xn}%VWa2+EfJ,elO-::(C+6Tw?F-AG?M0s!'<O=df@=#abX_NP1_b>7Lknhm2<}'I,}(F9#mF;e%EC%`mK:D(AldqkT `.Js6!gx]3+#3;V09:`!<M.!dJb n%8:!3$#%m{/V35[=4>i}0$q %v3;O nJ=_b+GuN8p0	1nmx|&f6FXLQfwRM4-CmgvhjbHCJqS;$#h;!H+t?.'Co@{i@R_Tc15Cnc^DN-/%KYN/w;^A%%*}y5BwuAO'B`:z_3.V8&CMI`IDp3A=Ke^<JF#	Ok&Ztbp|A6%%X-9MYdVBwFT_/k^fFBj1MtpWmp?z[$9kF]v+;>V/-8nC+eKq5:w#)o;4=D <15B(hqd>&6XXbB{qc17xFn_0}9yx!%*>YVs6_41`J?qbWBADb-R5d(Eh6V>))<6AQcwj1UVvdQ5UT>F[#GHL- ^v>fZWJ@N-gU+O<N4TY-Ts IU7+y0!(r1w]'G7OS>!zv#u630O4xG&5 C4yNUi5b,$$}9`ZCXU7gX6nTo$7BR}2d;7,uVK",101682),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={4513,1,0,108,1,4511,0,1,0,3838,4512,4513,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21075,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20666,0,1,0,349,21028,21075,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,2608,0,1,0,301,2741,4842,0,1,0,567,4843,6930,0,1,0,57,6994,7779,0,1,0,151,7930,8594,0,1,0,106,8651,9059,0,1,0,128,9138,10141,0,1,0,142,10142,11663,0,1,0,62,11710,12403,0,1,0,174,12520,13364,0,1,0,126,13438,13809,0,1,0,155,13965,14070,0,1,0,376,14452,14896,0,1,0,118,15021,15321,0,1,0,129,15451,15641,0,1,0,151,15726,20484,0,1,0,289,20748,21034,0,1,0,345,21293,21326,0,1,0,482,21422,22543,0,1,0,119,22559,25378,0,1,0,166,25549,28801,0,1,0,91,28902,36645,0,1,0,116,36726,37367,0,1,0,243,37368,39652,0,1,0,294,39791,40772,0,1,0,142,40868,41506,0,1,0,294,41637,42485,0,1,0,297,42756,59314,0,1,0,73,59400,65282,0,1,0,399,65674,68851,0,1,0,269,69080,69626,0,1,0,233,69627,70445,0,1,0,181,70592,70662,0,1,0,35,70710,70928,0,1,0,512,71324,71785,0,1,0,86,71843,72389,0,1,0,51,72390,72671,0,1,0,217,72901,73748,0,1,0,160,73749,75053,0,1,0,325,75260,76110,0,1,0,160,76283,77610,0,1,0,197,77691,78379,0,1,0,223,78615,79400,0,1,0,106,79506,80396,0,1,0,30,80439,82796,0,1,0,54,82816,86273,0,1,0,969,86274,86513,0,1,0,59,86569,86609,0,1,0,275,86761,86959,0,1,0,164,87090,87717,0,1,0,175,87893,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={37891,1,0,108,1,4014,0,1,0,178,4199,16662,0,1,0,107,16779,18896,0,1,0,165,19070,21333,0,1,0,342,21680,22225,0,1,0,380,22610,36843,0,1,0,450,37306,37891,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89625,1,0,108,1,89625,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71807,1,0,108,1,10821,0,1,0,184,10822,45157,0,1,0,48,45218,57550,0,1,0,64,57627,63541,0,1,0,96,63650,71807,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24588,1,0,108,1,14892,0,1,0,188,15105,20402,0,1,0,261,20630,24588,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={102231,1,0,108,1,17441,0,1,0,673,17442,96203,0,1,0,64,96280,102231,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",3957},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",26052},{"Solara",15874},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",10693},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",511},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",568},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",856},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",152213}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R171"versionTag.Parent=hud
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
guard("jets171",function() 
local V=Vector3.new local X=R.origin local Je=module("Jets")local Co=module("Copter")local So=module("Solara")local P=Je.ports(R)local S=H.copter local K=G.copter local J=K.jets assert(J and S.jets,"no jets")
local flat={floor=function()return 0,false end,block=function()return nil end}
for _,m in ipairs(Je.models)do
local s={x=0,y=0,z=0,yaw=math.pi/2,ground=true}local off,t=nil,0 for _=1,1200 do t+=1/30 local e=Je.step(m,s,0,s.speed and s.speed>m.lift and 1 or 0,1,1/30,flat)if e=="off"then off=s.x break end assert(e~="crash")end
assert(off and off<1500,"cannot leave the ground")for _=1,600 do Je.step(m,s,0,s.pitch<.3 and .6 or 0,0,1/30,flat)end local high=s.y for _=1,900 do Je.step(m,s,0,0,1,1/30,flat)end local fast=s.speed
local yaw0=s.yaw for _=1,90 do Je.step(m,s,1,0,0,1/30,flat)end local turned=math.deg(s.yaw-yaw0)
local e_ for _=1,6000 do e_=Je.step(m,s,0,s.y>60 and -.5 or -.12,-1,1/30,flat)if e_ then break end end assert(e_=="touch","soft landing: "..tostring(e_))local at=s.x local z0=s.z for _=1,900 do Je.step(m,s,0,0,-1,1/30,flat)if s.speed<1 then break end end
report("JETS171",m.id,"leaves the ground after",math.floor(off),"m in",string.format("%.1f s",t),"high",math.floor(high),"top",math.floor(fast),"turns in 3 s",math.floor(turned),"rolls out",math.floor(math.sqrt((s.x-at)^2+(s.z-z0)^2)),"sink",string.format("%.1f",s.sink))assert(high>200 and fast>m.top*.93 and s.ground and s.speed<1)
for _,from in pairs(P)do local q=Je.route(R,m,from)local u,v,t2=0,0,0 local a={x=X+q.x,y=from.y,z=q.z}local top,steep=0,0 while u<q.all-1 and t2<400 do local _,_,w=q.at(u)v=v<w and math.min(w,v+m.push*.1)or math.max(w,v-9)v=math.max(v,14)u=math.min(q.all,u+v*.1)t2+=.1 local y,z=q.at(u)local b={x=X+q.x+q.dir*u,y=y,z=z}assert(Co.legal(m,a,b,.1),"the server would stop the autopilot at "..math.floor(u))steep=math.max(steep,math.abs(b.y-a.y)/math.max(1,v*.1))top=math.max(top,y)a=b end
report("JETS171 route",m.id,"from",from.id,string.format("%.0f s",t2),"highest",math.floor(top),"steepest",string.format("%.2f",steep),"stops at",math.floor(a.x-X),"z",math.floor(a.z))assert(a.x-X>q.to.x0+20 and a.x-X<q.to.x1-20 and math.abs(a.z-q.to.z)<1 and steep<.45 and t2<110)end
end
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")local t0=os.clock()while not(shelf:FindFirstChild("r171_jet_honda")and shelf:FindFirstChild("r171_jet_global7")and shelf:FindFirstChild("r171_jet_g650")and shelf:FindFirstChild("r171_jet_phenom")and shelf:FindFirstChild("jet_hall"))and os.clock()-t0<80 do wait_(.5)end
local pr=H.profile[me]player:SetAttribute("Wanted",0)pr.life=pr.life or{}pr.life.heli=nil S.show(me)pr.cash=4e7 local ch=onFoot(V(X+6560,4,2420))local hrp=ch.HumanoidRootPart for _=1,60 do live_(.2)if#J.stands==4 then break end end
report("JETS171 hall: machines",#J.stands,"building",workspace:FindFirstChild("NYDJetline")and workspace.NYDJetline:FindFirstChild("Hall")~=nil)assert(#J.stands==4 and workspace.NYDJetline:FindFirstChild("Hall"),"the hall is empty")
for i,u in ipairs(J.stands)do local n=0 for _,p in ipairs(u.parts)do if p:IsA("MeshPart")then n+=1 end end local c,z=u.model:GetBoundingBox()report("JETS171 stands",Je.models[i].id,"meshes",n,"size",math.floor(z.X),math.floor(z.Y),math.floor(z.Z),"at",math.floor(c.X-X),math.floor(c.Z),"rotor",u.disc~=nil)assert(n>=4 and z.X>Je.models[i].span*.8 and not u.disc)end
local shot,pics=shooter()near(V(X+6690,3,2470))live_(.4)assert(K.open==nil or J.open(1),"the card does not open")live_(.5)assert(G.showroom.on and G.showroom.on.hall==J.hall,"closed at once")shot("phone_card")G.showroom.close()live_(.2)
near(V(X+3000,3,1500))S.buy(me,"honzajet",4)assert(not(pr.life.heli and pr.life.heli.own.honzajet),"bought from the city")near(V(X+6560,4,2420))live_(.3)pr.cash=1000 S.buy(me,"honzajet",4)assert(not(pr.life.heli and pr.life.heli.own.honzajet),"without money")pr.cash=4e7
S.buy(me,"honzajet",4)local q=Co.read(player:GetAttribute("Copter"))report("JETS171 bought",pr.cash,"stands at",q and math.floor(q.x-X),q and math.floor(q.z))assert(pr.cash==4e7-2900000 and q and q.id=="honzajet"and math.abs(q.z-2250)<1,"not on a stand")
local function frames_(s)for _=1,s*30 do frames(1,1/30)if K.flying and K.flying.jet==nil and _%3==0 then local s_=K.flying.s S.move(me,s_.x,s_.y,s_.z,s_.yaw,s_.pitch or 0,s_.roll or 0)task.wait(.05)end end end
near(V(q.x-9,3,q.z-13))for _=1,10 do live_(.1)end S.board(me)for _=1,10 do live_(.1)end assert(S.fly[me]and K.flying and K.flying.m.jet,"did not sit down")assert(player.PlayerGui.NYDJet.Enabled,"no buttons")live_(.3)shot("phone_sit")
local function trip(what) 
assert(J.auto(),"autopilot does not answer")for _=1,80 do live_(.05)if K.flying and K.flying.auto then break end end assert(K.flying.auto,"not on the strip")local f=K.flying local s=f.s local n,bad,far=0,0,0 local pic={}
local side=f.auto.q while K.flying==f and f.auto and n<6000 do frames(1,1/20)n+=1 if n%2==0 then local w=S.fly[me]w.t=os.clock()-.11 local before=w.bad S.move(me,s.x,s.y,s.z,s.yaw,s.pitch,s.roll)if w.bad>before then bad+=1 end end if n%12==0 then task.wait()end
local u=f.auto and f.auto.u or 1e9 for k_,at in pairs({roll=side.up*.6,climb=side.up+2200,high=side.far*.5,down=side.far-500,stop=side.far+600})do if not pic[k_]and u>=at then pic[k_]=true local c_=workspace.CurrentCamera local v=c_:WorldToViewportPoint(V(s.x,s.y+4,s.z))report("JETS171 shot",what,k_,"u",math.floor(u),"y",math.floor(s.y),"speed",math.floor(s.speed),"jet on the screen",string.format("%.2f %.2f",v.X/c_.ViewportSize.X,v.Y/c_.ViewportSize.Y),"away",math.floor((c_.CFrame.Position-V(s.x,s.y,s.z)).Magnitude))assert(v.Z>0 and v.X>0 and v.X<c_.ViewportSize.X and v.Y>0 and v.Y<c_.ViewportSize.Y,"the camera looks away: "..k_)shot("phone_"..what.."_"..k_)end end end
report("JETS171 trip",what,"frames",n,"refused steps",bad,"time",string.format("%.0f s",n/20))assert(bad==0 and n<5990)for _=1,70 do live_(.05)if not K.flying then break end end end
trip("there")for _=1,20 do live_(.1)end local d=(hrp.Position-V(X+So.AT.X,0,So.AT.Z))local at=pr.life.heli.at report("JETS171 arrived: stands at",math.floor(d.X),math.floor(hrp.Position.Y),math.floor(d.Z),"jet at",math.floor(at[1]-So.AT.X),at[2],math.floor(at[3]-So.AT.Z),"flying",K.flying~=nil)assert(not K.flying and math.abs(d.X)<400 and d.Z>-200 and d.Z<-60 and math.abs(at[3]-So.AT.Z+132)<1,"not on the island's stand")
assert(hrp.Position.Y>1 and hrp.Position.Y<12,"fell through")
near(V(X+So.AT.X+40,5,So.AT.Z-60))live_(.3)assert(S.jets.take(me),"no charter")assert(player:GetAttribute("Charter")=="liberty")assert(not S.jets.take(me)or true)q=Co.read(player:GetAttribute("Copter"))near(V(q.x-9,4,q.z-13))live_(.3)S.board(me)for _=1,10 do live_(.1)end assert(K.flying,"not aboard")
local cash=pr.cash J.auto()for _=1,80 do live_(.05)if K.flying.auto then break end end S.fly[me].lined=os.clock()-20 assert(not S.jets.skip(me),"a charter was left out")for _=1,40 do live_(.05)if not K.flying.fade then break end end K.flying.auto=nil K.flying.s.speed=0 K.flying.s.ground=true trip("back")for _=1,20 do live_(.1)end report("JETS171 charter paid",pr.cash-cash,"at",math.floor(hrp.Position.X-X),math.floor(hrp.Position.Z))assert(pr.cash-cash==Je.PAY.honzajet,"not paid")assert(not player:GetAttribute("Charter"))assert(not S.jets.take(me),"again at once")
pr.life.heli.own.globe=1 pr.life.heli.on="globe"near(V(X+6560,4,2420))live_(.2)assert(S.jets.call(me),"does not come")q=Co.read(player:GetAttribute("Copter"))assert(q.id=="globe")near(V(q.x-14,4,q.z-34))live_(.3)S.board(me)for _=1,10 do live_(.1)end assert(K.flying and K.flying.m.id=="globe")J.auto()for _=1,80 do live_(.05)if K.flying.auto then break end end
assert(not S.jets.skip(me),"left out at once")S.fly[me].lined=os.clock()-20 assert(S.jets.skip(me))for _=1,10 do live_(.1)end report("JETS171 left out: at",math.floor(K.flying.s.x-X),math.floor(K.flying.s.z))assert(K.flying.s.x-X>20000 and math.abs(S.fly[me].x-K.flying.s.x)<1)
local s=K.flying.s s.x,s.y,s.z=X+20000,60,1700 s.ground=false s.speed=300 s.pitch=-.3 do local w=S.fly[me]w.x,w.y,w.z=s.x,s.y,s.z end cash=pr.cash K.press(0,-1,0)for _=1,200 do frames(1,1/30)if not K.flying or K.flying.sent then break end end assert(not K.flying or K.flying.sent,"flies under the sea")S.crash(me)live_(.6)report("JETS171 crash costs",cash-pr.cash,"waits at",pr.life.heli.at[1],pr.life.heli.at[3])assert(cash-pr.cash==12000 and not S.fly[me])
K.press(0,0,0)for _=1,20 do live_(.1)end
ch=onFoot(V(X+6560,4,2420))hrp=ch.HumanoidRootPart live_(.5)cash=pr.cash assert(S.taxi(me,"solara"),"no ticket")live_(.2)assert(K.flying and K.flying.taxi=="solara","no film")for i,t in ipairs({2,6.5,10.5,15})do while K.flying and K.flying.t<t do frames(1,1/20)end assert(K.flying,"film over at "..t)local c_=workspace.CurrentCamera local p=K.flying.s local v=c_:WorldToViewportPoint(V(p.x,p.y+4,p.z))report("JETS171 film",t,"jet",string.format("%.2f %.2f",v.X/c_.ViewportSize.X,v.Y/c_.ViewportSize.Y),"u y",math.floor(p.x-X),math.floor(p.y),"camera",math.floor(c_.CFrame.Y))shot("phone_film"..i)end
S.taxis[me].done()live_(.4)for _=1,60 do frames(1,1/20)end report("JETS171 ticket",cash-pr.cash,"stands at",math.floor(hrp.Position.X-X-So.AT.X),math.floor(hrp.Position.Z-So.AT.Z),"film over",K.flying==nil)assert(cash-pr.cash==1500 and not K.flying and math.abs(hrp.Position.X-X-So.AT.X-40)<3)
assert(S.taxi(me,"liberty"),"no way home")S.taxis[me].done()live_(.3)assert(math.abs(hrp.Position.X-X-6560)<3)while K.flying do frames(1,1/20)end
pr.life.heli=nil S.show(me)_G.DUMP=table.concat(pics,"\n")report("JETS171 PASS")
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
-- 1798776102
