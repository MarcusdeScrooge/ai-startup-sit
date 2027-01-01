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
local all=buffer.tostring(E:DecompressBuffer(b85("YTpGwe3MU/Ftr&1l4~Dw_H2R2rz<*uoicIL*4{>)2m#pxK!'bjPcs&	-%hGbN/5^FT8$Zsa`5M6Sa,)+)hjZZHrK/cB-[!JRs]*0X,ek-zz HN(2'&pW{[3u5k?zN/^Uep+6LYQc)aMs63@p])W&<~y75APJwO&,^g>K~y]!V+l5Hz(Fpz? $pUBaX-+Mz%'hi|BQ[u@:cuTB*{!b<![oWplR&<I-@_}9nv|>kS0;q+}tdxRG*dHg9*5]F/Ke>YV*o{HH`|lMs.+TG$4tc*W'Zi2FPJdJ!-R+#OY3](A_]M<uS?CVPX@F'kM$qtp>nKE!19d[JaD{N{yP	:.'o{$KB*~+=]hdV{Z[/)BDIJ9flE2&CyFZ+XleIJ]1p%iV0a=.8%xGe4'_Q?oR_&uL`9X}T&VU]{?=<:ke6XFRq@3Xtm[Nuzw5dwewU	EfzV3j$;-ReW`#]s;wrH?Y4[{#R)j ,dWoX]0RvM<poCKGNo=,I2`jc]rNHfHkHue7Mcj$6^Rg>O5'6Ru|<_o?PS#hb:=,_d_&G%sb(F>6eWjeEqoa;[k	SmXCde@87!C6]4i5SM!D~BasM!:<XP9MAs0MX	&):_#6U_bK+/2rAF8:t a}76[dDS1Sb7jhT`R&,]N!L]~{/cy80_(c0SIRz;]8bBbsFZ@t0=DUXu:J4gAYwMZDr*g-br[D{~q)t^&21XQ U[GT[WR#}iW3WXx`l>*1]Rq<Wpk	LZ/oJ[L1m1/$_G%V4/a`G_fBaQ9(2wjEk2X66VJB;;SX/>%%|tO4HA[/{k$?{<Av% +`Ah7Vez1-Ru#ZSd~&Y$XF9mpu9*&h?}2(k9kF)q6B+z3UQaQfAgT`;tj|+}pQz1X^uR'6]7?/E^~C)7=E`_~*r!pz5fqQ_KNW!f01Yy2jAP)=j%)vuIC1DC'd8~vi#ZdH+Ez8}DfZl5l.b9oY8kOM7dbl^LLvpM1M7u3G`^A_&<[FhB2tI#A5xrMKOU8_B.1RP2!#PQ1zb aU2oeg;jEFU,+`#J;tK n=JL/8UCEN!iax^X}Mp}V2&4I[)&K,m=oN,'y~1 %h~h%%tQ]3zOzGKZ?.^TL9SN^`XI2$$QGJQWNks8i3HS> ec<oOpASNOK7=:<S4A9[/N3&XTu3hroq|::m8Xic6X3z *B/q7t{o;_4[Xld&%_3>id2(;h xq#LXrLP,N`,83r-TAJ@SVZ8Z?a/NzsQy$O/Fqwp6}aAE@!nKH,aiQP?EScpXp_Qi]<*4	RI_9}CB0TU7j{B]9OcCQI`LD5[/&1	RP:XsP*@rsoZ;$|z]+4!_GUo%hZ)W!I9woXc :u-|(=xba)O@h*]b,4g~_M-Q.ScGNL/QI`V}&mIvd|+BQ.LnH5y~K+O8dwcZT5B<.K#XH%mQ40R:_/;UD&C(k1=Ry,'[7]4X%9wWtcyjK;%77sBcM:%n~W!ML28Px#1m_PvB$[#,t]RIsr-<.p7LGImu#m.uRJ@z#KL8$	`yX5;lIdV%,	PDp8tX6y>0',En$e=.U)&<*c%+;$X	2o	8%?	c]X)_:S_H	x%kg3MCOZaM?D(=7zb4@B/?$tV%7dL6(E0$m	~g+2Z@,*0Bh w%2YW-pX:Z:U)*$1]!$6>/P)x][Q4 Z'>Zc:<UTD5,8M@if>8,kcM]	9ug6[>@B:*[P$,`-C.Wk#pw8D6EG9N[8}uhPqi;L[6yrb	r&3T-2D-5sV6 $&(P+]}n(*k+6	iLqT0h/&mg&/i36]v<' I+JfUK!FpD0X8 bdg|R'9LSW!yVR+d-4Kg?BZdE2&Z4Jr(]K9yjQFxm+6,]a}2tSK`Z=jrS&R%C929[A;&>69x>?VOW@F@	1@e*BE/y9$'1pUNEb+la:Q>]q?nZ-Tzvm-a7AvNX|j83<r=CNF2RIb$`MooP=+9(VRz.Iz~=tIvU.G(xx$oHah.Kpd7rKQ!6bLm8ePE$bUfV>cRBlFIToh[AYs&Gu][s%dJik91I[tZ^`+_&-6[9wHp0$i@tuoTUWJ;PC_1i( ,$Fk@=9vaJ=0&O&mSxok?+/3,n9drAh0Y!0U_y3w'4{va[rV*z%	%be2@|]?M$q<76G'`|	HtkcKwo_#l~&9[vYcX24M1EF4o&a/[zVfb|*	njhR]XECE@?0}UcYC_QOz]TRU,d3Pe<%_A=&8N2Qc8uI4o+P:G+z<P?W%&a6Z}V{/%]'Ng	,HnYEvFTVR4I]kG38c)Gu6esdKiavgj0<pJvI?DSx)F r:M?$YeQ$Fg][j5(g%op5*}ow$ENv-f:_iyd1-QDu'6mEK9I3Kh^AUO^,g2q/u!f/']CA:'~3$c. NQN%uSuP?m4w@-Z6y'S,fG<i8BP*PO ;ia	>J-(beGz7	N7s0ATvdK[<d?0#r|1KT7>}N7,6X'c&04G]fxr6LZ(z~&CV(4`%s$-	PM.$	:Yr91KYr.KPD(9}tA;5'g#m?0mc6}VDh!D/6%}mp[;mI	`<NGOfOSI&&*.(nh589Y>.$''m4GR	h?lwk|t{{.ITW]81+lDTW8@I)0U_VPn7dQ=Hq[7*L8X2eibI ;w>bzv;c&R5`!tC|6s70S}lD665S|(.4g@JTd6h>Z{aM]6d9>3:9Ot(8[#R57PC~jPcAH^|(Pt	-459J*a.pQ~N_r4_>}}/#yqAn$bLThNoIv!}abPVV+A!dd6,9uSmRmOip@enD<Ymj,T6s^wXS!i4:kmM	::cc*Z	z]2'^BQ YU~;z/{TV+*tPH#TO%{n[DyM/|VR4Y~[UbJxhwz`!ECb6-+gT3VW:K8OU/RB{=k&2j#Vkv!o3f]t<UJ^IbWpT@hg *.s:a/2O4vfhr1ijx^j73-{~/6-Pu`#<z%iL3<=P2a$`*BG1`WeuA6zr%vf7nFH%3<+VR,P%KsP=]#63~^.e<k{#NeZ	zcIc/A9b_NuNw`[p<W76!Ia:L?4N.XQ^Pud'	@xYD9t||~)v-4mryQew9 c&`X?X,B>a?,bmM5$^z])$$p^y(V]?lg&]uc >Rpk_d9MtHoZE}@WeE.}?MVO+qM]CIqaJ+@j=cUj;l R!Q<CtDfs-_uPA>T^HeB/iG|a`JuI<.j	'c}wc;'4kIMiXytS-7#>VFC=s<	O{rN)t=1tp69}KcCW.=D(BJp+Hb)]A3F?#4;VsOFap>^5L;/d'r>bT9Xb(.)qOBH~$,f-{U[&;^0F?&ZlMO^+/%EXt^@2pP47Gy8$)owRT,I:)R~'$)D>0<CA:.Oa9Z06|5a2J@h%uV{9[8)om4nZS_0Fr	{F	,5Zh?=p~[3%o]?q(+77vj6]b3M,)gW }I!.@l;Q `4*| .x#-D{AY^+dMLR]'LeN7YEu|<Q hEd8	]Q7% R%9xqtr[D_M`BG`C7Fn4C+5FF)+;Sm_mUr4_(>v/=''a3<_B7)5-X1NP)pi~#5TzVn.(' CESXJY7;hxW89:adK]~'|@mFY;iED|TT5&A_F+y8-HO:dqa-h%DE<L;	rP#R9z:!=#RDX,T	er(#`#YcUuSK13XW_HB.RNaX8nDtpZ2 &{~xBq-zeay%amEjDa}j{O5xXK$utr3NqPCc*J?)uG.T7i S;((F80L+2zK2E9;Y$][wg-;kbb2;KKINxHD+gN9KQIue%Vb7B01 ]TQ%H2Q(3kvDi.a'Fq[Tc9%^D_4h=&`{(5I3{~Fd,q1bahhOba2b5n`|apKg~JM 9}In8nd-u01|*@a$np1<OuJ V|kb2B{?p?yMv]3hKMv5y53& $+r*NovvtW<CI[y,#Z+_DHPK9(|)??Sh VKBd)6xodXi:.Z:a[A;V+d?QruZG^0h2qiLztQ]`ib H{&	G2y6mZdzPj@$Qio6I7.MI9,<_UqV7MJdXZk)AQ;s/|O3JEgByaEr=jYJZ_@};JOzl4FNdq&xOAW-Nr#$ikkB:MK83-BdYdr%Q4 o5fYr!Z&4w1vJxq	&b1pT]ILZZ	PzZGH|g&Pbc8Cd-RS*:CNACE8`])MMX!EG	NxQVvtjg[IDNxopoV`hEr%MX66$j'rS<R7k/5bS%`9C	*:D*0	UT,I(K~O8,'.eW|=q#?z>kgw3DagB}c0e(-Q|mr]jJE8E8AjGRCS;fwGh RVvy'JJw~)I,HWR*wI==Mh4Py'Y*7@X> S{bGJ<+'HeSs 0&4`n< -#I%MtY*e]8FX5p?YjoWj1U5j|q2q'@2($[D7Tg?u`B:56P~D'I_8uh$uajhHj&!6<6EN,1_G= dS,@XP=%+D#4M+&/g3o* G$h#zG,~RxMuj(:P1f<<cK;OG$0)z:7y4pi<[E$1#Q~|>.	['s7fL	JE7>I-NZ)?<I,%p!3mE^'Lv,C[zi|qTo%<PX/4<A1DXu&thb;)>S|3O0fQJ#LF^mC`iq[w?}Jq/hJlExDtaNAuN>S9O*oSvKtC#T0tf>dpNYki'dq	$@KTcwx	b#&#JdxMpmh{7eKG$@E0c]edjT9'<wU(	OqE_l=%%#`l(#+Bcx[^R2/G+(E.=xlI[8bQDVI'1%k}Fx[ntVBIeY6q9;kK,1$h1bG]n|KVTR2^X^pLVA_m_Ca-]xW^1xs~{&t;|3Leb2#Xl	*s8&o&jw;v7+Pjt=B$W)o8_gCZ]Q|d%XAyy{+,dU58z4M<_j(I1`EDq}noa-t[loEK5InHm-|OO7$O !4:v]b?jBcPyZe>lKo*mdj(V^ww;4G1L2gT;*%&iRxB'v{8h>=Gi<V%}Z.i} N]Bt&N(EZ2>ib<]jc'SYa M>'8AWl44c0Iz8S/C@]b%KxG]S9$E#b'2/}02;^[	xjGJ=P1tcYIG<P>1C_*u2-?%Qe_cotA1H<U5]Z3Lp^B$)&yn$AdgH$,_B-~TTN9pa]#9[l*:.,d&7eaP/`M/GA9Vs911<@*tApgC_j;_29bL*ShkNsFr#OEU%@04,w%fb1#if8	-'e	EN})Er|/~tm4lBj5C3FB7M/)?L8bN>T#9;+ ov9qdJ!r]PspTyC@!GY!)(3rE@am|8H0,xo)hO31J93+jowY'eo}-y+Av5'bRFoCI<BBEO4$@'CT<-n;_{Wx.U&hJP$ !_U[:fcT>cmX|K=o&_>qU..FIr%bP4j3l>Z?xab*WT@*HaU~+&t;$%z)ed(caiP0.XX&_uW[%rHfg#qTB3z]73^QgTdCo?ad55(S>r?bA{]},5adNR%DU4Ft.aV)?%2J^<rnR-T`nR*y12)0'.{G:pWYj%&C+Zl?&2YlI+)1yn]uyFR='`NxEdrc6AOn+(d|r.	D-<Uoa9kkzhI`K?@5K=3Rv&o0jYtPFO|J[pHpfSU,Eo|*; =*#D.bchg>U8WR)' She#NED 3NGd&|9}d+5.2__x5PvrN!{Nt.cGaPKCp&?JscO8 ;8RKI** &C,#jOuRMMnyB^F3qJFTF9:z,[-;-sxF_m<3bE3BfPRo;g7oKK,vFRS@6~heJ)P:gp>GgG.0n+=Z(Oo[ZxEQG~	cMW-%vgIc{th}D7aeDZ#E1>8,#:>?XAD6V_Rs/ _ +L3Iry24UAMG[XTSG41F2a5AcshM/WH.]S#CR th$H2-()jL,vliL.14=^X!/funE!Z6<@$ze3x.D=Q[MkASG^wF_.1N9e!K	d',<C* CN@;<v`J80|5PTq#z	KBu%k9{Yk=YqAZBQH)..<^]+*-y&YrUzcV.ACTjFI)DjWJ;FR`m_L2 a7WO|X}lX.B?i7=n&TmxWfB=(%*r!^V` /_YF_'yRV`s*f%3B0gr~*2%-<8,i^%,^ L|EOB:1 &};:<KbJ}	!lj.1s!mL-!V8X1%R	I`HE[,Ovg	;U)+$b!7[FTCQR+Nirh|i RsXcm;tYS[=hH1%CD8n=(_5j~?)'1m7 gTc	rX7L, LJ t7^;u4^*H./:O*VrWqjur+^9rUIB%Mklc?%Tz3zP	^MQLR[af8U'3w(okK~%.Qwx_KXbHB0/Gt5Q`#7l@=-wrG+lk]:6?h>@Rv X/Of,U~~HP=KJJ^gp:7e}B~2z )(ny<}a[Fdu_+wf:0BKet7_^ l#r4$xFqv_%OK<N{	pw99$J~C,f5R'LDsz1a(2*@$!$!,qW I5%o'aCvDXoZ&V=![.mXKYLE$n;c@*$6&:	/(ZL@Y!(F#Yg=H|46;Rc@'dq{t5;{Ycw_QfY)KZ*#R-SCW{Oj/	dX(CNsGZP v/fM8_P8.'NX@<1?24XK43-rtZi*0Qi#9DXIZ!]F0~%'Y8Fd/]g2-GH;9n:FGv>a&7 LbI+Nih5ylt^d_	BfK2iN/$@I(anq{yWtG7hRLDM	N=EQa>t}|^CI:pVCa$CP~:`x;>+lf-hVcsr7s)5dkZiil6)4:LC8jJJ$@IeXf#yby)F,+0wc{6g	@gYY%M5sQ+zGfvBY6HT6BrZ}DR[M%9X<zGd5cgsOM!K79@`1/I1}fFXT$0&e;.sr%lDSk?v%2w#q )V]@y)xPKf8:0aZ	O<b0=d	G<P.Itnox-qne~nA^DHgJRU;|@]^-B9'rU#42>&=](7[s&@C,?LQk**Do|e{e`?mb	?B5~0bARnVJO:URoz&Qb{nUqXv	~l](P_d=<[NH01@=OAB=	4os%<S3rNE~O*%<4O/H@#'3|=^'3Ts,#S_^YY4A(kWooJ-2Y)BJhV?H@?4mJ>:X+Y_8E!:S=w7G6`xU:Y165x?Zo|Fd^KMteV<%od%YU.b/m%i=kc~PlkQ!jEON?:hed5s>!	d=iMlOc.v=l*l1F-4aL@	0GLmK5KzFoM3bH q/0s~Pnk]2OoSR<z0$Mj!vkHQ@!ONfVRz}?uOv_;~x&LdO1aGRMfFy6~]-HJ= )9vKW/tPXc*tOHr@ngBZO36==fdm3	k'v96AN=8l}}4*tw*|AYb5aTBV@!S/{1gI#wKc2wGVpX$p	P+P|_Y*'Q=x6@y+`x QBKXfG7	FBvKDl'!o+msD#vEW1tyNXRdD@P?'CTOOE@0gv[7&|z'	H|f6y``fG%[Cf4mevLnHCl=k#`7/Bk5$$yYlycdu&T5Fpz>$NeGrt^Z$&G=~[?K<X=)6/gI~SX-?NRKoKVw*y=fE'v^d	z74hw.26lm>Z@`jNt8&i!N1QvnEdaJ)pVS((/A*M+/I`QL/d1X%{3t%Nx;QAGdEGA=*;c*`9h!Y!3&+/Z(f142XVD{ TGrifZ-	luditQ(Xxw9a4EZ?.(.|Lv	S{,nkE(by6b9Z/(]/'Y[[5:<{C&N{*9rVH&.M`_4.m[	A+R<7E&pS#062N9l8:ia=>sA|/as^)X~<-]Fc)nQ5{_PQp(Pq)mdAl34qQMroO5PJCir+f+=2W_?_^D*gjrp]qp,)5~rYckv/-we8QszSV&U-s^z.BmL,1qQv$ySP(:>*d=NAk;vhCzmZX|&6)$EwR3Cl/_14,%?!!NJ@fkNxUn>bFfV8$,C,T(1c8_ IgXNRffEhC0B{j7fIqzM95?J3#rCJi{?*g[Ssetj<rs_BY!zFVbus:4gnb}.R6 X!RtO<B	Fz/7Ab%ov[We@qB=[Vt>!51<l^dg)>Lc0Zj-XA~uFF5/Rq'I@mh(PKm>=A$[}$v#1HM<nvcK+2:_U<4#1k!TUf/]d=bG2+|UlLe=<r,9AVR`JLKg8 <M[p	'Xrz{XN;orObxGpMX$gb!~/`<b>K:&o@Nia:SRxd4T+uI@oqZ>0Ep*rM+.?1OE@li8%+|`A	0w0VreDLtF[w<EX? c%g(O,~)2[Te?}rlev G,o:50|K/_O*_l][PTh(`!F*5i+Oj@<Tjb+As_'0-x*G-[;[grq^zo{n'U@wh+3d2^Wl#A@db6(4_yo=5od`s2kX}S@%FFO(tP4Pzr[?GaiEstOcs/i=?NS!Qp)v@@To{<-Yn5J}^^w<NhO%:=_Fyv1dDX5IzV?U	TaY0HR|CxII5RW@/yp`&h#L*bZZ2qK=b(sm# C%4gGP!5&kO1Qa3cQHUuM_Lz9-q=P<Y9g#kKw1l.#AW9eVl85>y<	+N09c#S@ >-z#WdbE[?Z2C_u:fOlI$PO w-kq)txS3A~9t@(KJcBU:8Nw'sQ{[ik1MeH%8{=>0n|1-gW)|H,v)H a?MGO^Pr3'	3*|%y)-..sK6&7iO0 gn ~+_EW]sqG=ucI0Ej)Vaw	097?|)+1oyp.!RvMA1fxoNy>jrtkxgZLRsRad]lJE+K0sip^@tJ/=H1RUz-:e8a=,'CRhXL}DoR-.+{&^]LOsx{ZOmw!}J<uv5S!i!U-94PE@0L.#6*F~'rg_(peEEe;6MuLMCfbe7{Q]QIGu,	TM=WGD_+JN&xTe*#|>)m]W}`k<WON(@09M2`6M)DHmT/;NX,>;8v7ue&AVJ*Xp] ORMu7gm=`F9O4cj^-)5P pi8p/)il]k Vxzsy#EQ= V7`cx]:X	96734/YI1BJh`i:8njvJ3(v^wC W;%.BDr,<w0UQzE+:P{v	%ma7Nd!IBfs5>w:V%*u]dWASpT LKTN1 sl7*>5_a~N-YFqyE'&~.?yfTTG a}80{5iO	tBXZ&jxs &}W	d@3QNxGv/K t`Dy>A*~S**N] Wwj02^&=BLK.S+BEJ6f-_egeytS!5ky6eLL<N=;N#:_ev6Bd!%7VA@XqE}|y-G~8o7-HJizIBF#s0M4Mie6$1o_^=LKZX(c@)W[zDI^_O92${Y/M&DQV^<ijI:^1PaelC<^.7S(A<n.]:qep^#VSQ/0?U)+ZB/84wnPt4sH#8caUj^s`<blL*xE*Q=-RoWi5o>'U]n?N^!WWT{kes9Vs_=E4*X6}[c#jA0_}>b	7Q.HPMM?@X#YwDRnZZ=	^znE5g@!X:7+1p ct@9ug])DsvSY06y>7WSahu=C'U:.<LQ7_ Ln@P9+9F);Tkcz9}~vEvk	eH0vL5^{ ceF;fLM>R_	_16tQHf*#lLI:]MT~5HZX>4g*+^nN9aZgH:,_,hH!gjtz/j6I=$]ji$+^58o)@E)|ir8)}wD7m1H>%qAu);HxDzG~b)D;N<ZQqmv@t:RYfa&W%{p6U6}.S,Hyna4(KIb6~EPt#Q=@/(x4A*	: cV.BZho*b%0F!,lsmSk`C2M2jin xNXCkp(`'6(%HWwKH+'C	[6?BNI)Ys	u7NE-.r|t1ea@)9Fnh1].$(bHV @kA(R!u$i<!N$B!Mc=TtF`E's;P&7G8p>N	AO,k(@$	iG[#2W6Kz)o&P]&]C6UP9jVP/ mfkO>!jN7jov%Y{!IrZT*Pj,S#Uv/!	*`:J'w=c!@a!#`Zy+A-N1xa!$;,Sbl:feJ)'z|Vd=	7[RrS$.$6|rv!WLNdi%y/{[eIyXsv^*t^Jtm%aT56,,x^91=z_Xv:B]D<RX9o	H?GXSb5ETkq5.QY@iYx_d@NeYqLv.e5A+F'Wmc9D0-2[	CT^U*Atzs>';g[Uba-nu`+c9I2 sBMc{4Y )]z+[BE@sNVeK,W,N_T)[[aQnMA,@W,Q6si>8M~+a</b$]DSB~;w_~Pq@U@t$+nMl=Hql%H*eKvsP})/kVuH_=%E}0F3z<Ha5}yBQfC8	-b#	gC^@XVJL'Tge+UFIP,1+QK~MVCP~z1?mzrCM7M02v~(htl1E4xb1y=&/e&ZJ|I1[:Y3@kSx]x}[<'c7.wu[r`'=.)=$Ge~bGre@VY6yDW=@YiINHyOb&TCN^mf$95kaL>AD6*eNYV&Y_W)av+d}wMMct$P6G6;?vxvb) )lS8Q]x_dh(1jZ><_'M}:}A9p#JC$m(':Zyk% ,=B3/cK^M_R.eOvpU%6p {=roYc?g8$m}z%]=/c@66^3[h*O|r.Z2c4SY_I2A5Nr/XE#WX+I%R'Q=;1MlY6;dw(!$FeUsL&<3UH`%l/P,=(u1TS}*8wna,w3]qFACKYU$d3,A4iFrmP!K(h@Y1:Om2M2Gy%(}mF4}8!m**gZ6a61)/d9T[L`@:m8WChy6Bd^INL~_|6`dd~HSd6jN05ZPUA+hDEGYR/:F<Ob}C,>kPD[$$*E]>w>UTAcoJq9U2{T^>e sa N^7VQqDHoi K8JdP=##-yd|oQf]4NK`$#40m-M9,&Dty;8xhsAY9<:~z{?P|)sGFH}6C;@RmKSi^pydos>i4l	0o=KBO n7;)*uEKBk9vJecY[KQ$hCe#M*=P4h	0LXYnJ):ZZa6.IO49L[JlFk/Ecitt5RSP/apx+#l]L?O%5=~DVa@YH_d`> _E]qFcxjnTfWqmxC5T{yugd/la -qK ID=3&8<x-0EkQE/H`qa>%:/I6#Qj7FqnlOuL&rX[Zx],P!D-=_)oVP!Ts;sDwtC@3%ojYIzhaF-^O&z6_#ySj9z1F$& H5'BKCB'bb-P>O4)NPj8EUy*G#-_3NRaZzoR:<-:6Yd)>t@*2u0'3N=qIp:Yx#yeH2ChIgSDtC	d+}O4N.h|t_,`iDfT?z~5>&~WxmWcbZUl4;l!_;)Khz(UZl(Q8I(&M4]gCx@u@D]CXH-|v1{/;/9S{]W({ G.G<)<<[h	JtU6g xi 6F~T'	#R~=%{U&X,_QjiVwCuc'}AA~ax+KWU;U:Lf !3qZiiK?)VQoF0S={=LP0hu`RyyIXQ h>(}swPxJ;<cYKIZbS$aZ4U_nM96t+=Ur7z98=+90lDSS);XCAldDh@-P	!Me7U[jL,IR0!+=DkzvTaQo0o@Bwa!>??Y7Y*S>21pn0 QAu;AX2n29lOES}Pi|-MJ&p^yBfK~+@485 `P[{b~H]z_A1V>SJwFu[1*&La'an[>6zur#/m6YAXtS>G.d~IaHFI0N*.P>sAI3<KFo8D-:?!x`PDc`HKU^##u%1*]`=7T)s*QNWw'0dY~NToMVF.eT^9<NU#&Bc~d,LugA7Gaq<7XS+w`qPqD,cjJ6Hh?T&y*Rp=ZoBGaJPNm:a23 LSHNS>A	Fs	4d5:qU	[BR)ND7?L9!svp	%hbIrWY!$M&]XYT4YM'Y$~	&(>8r=|+	pVa}o/YjH<zZ>1ZsJmZ&Q!~@38;xQG5}LVI28ISZ8S2es$ 9mo^`>QtS_!<Bn`.[c8Q)a;d6;30g5OSfkD$Bk<yD@X%N@7=#q]A`sJ1)sSS('s#5*$FE&$D6<^3&r8wXsC8Wf'Q[GQS%d$,rjPRhh!O/>`Xe);73s7@FMY s^Lyb77(K<+sYFwW5sO,YvD|M&M)r@]ZZh'SQGy;@!BSzK)7'By|oe|v'otalK`B7z9]EGTiG_Db62)ghi>@`&gOeA'=qXc2(;~]DUZ1Gl?NV&9lHRS3HZFOn/kTyCUB/0c~ux]@I$#.ez&:k,B_{.e|9XqA7>DY$:SEQ$,q=V	RXxI2'-RT;-uF]:, L,5oa;'JR;xc 	aum~xM+R6AAr(%*xO)+zoP`=B^n$s344!W3b:!CF(9Hgk!~+eMizweRF,C	tc4x{p{V~P<W>~vvGb6a!%wp/0p$YzjTxkOZrM]IbF&|f9Vj&bQtPEVv=4W/XCm!?%Wvs}S<iZc?R,l92.M	:I99W`P*e_EJguU|ZO n,nq#LhQ@PH'bU|8UfPC7$?rA!&:O@k4]+Fex=KfS/BOAhFz{hFuI$z7OW%-&Lk&q2YZ1J%	.7^0cK,GcXa%?%hhL~qK8y=ZU2|%J.MD[+qD#bFwqSa IJi1g}e*?so]qM#%%yL^~?OrwK=MlaRza%2GlNos Hw-1iC9v8Ic8y:GS70=t*b>rH|$WnR?Fms	*=BeD3T%^b+;eS;t#f_a&VUA:1LQ}IY;O5x^br9;=?2DV@f_}^p[~U`xKR5~b,JDx+#0TJR,A5%kWbv_XKZL,*7zzCGjQ!Q6V'?tj]aF,nw)Z7R)=(VNvNQ.>A&&8]S?R	1DOMWZ{rpPd2;DiIR(MyY5 ecH992<b<AE[c3%Dow!pJX	cae{Qi6(@99YOiWq7oLV? a?h[Zf]S4}SZ;t`E8zxr?-,=n0`}S9V_HGQTNt?_vz.y	=Ao&$j#btRw%pOqM#R0|:!j3g.Bd`K9LEz#`yQF&K7iai)3U:9wUWN!L}:p&#/656}vAu(Y/=G-Wl+3/!-6j-fE;]>	3bziN>/f|j8R+T_	Q$,u@7|>L5+icJnOcL	B4W?`Tj1PRZ@NV7?L3uuZ[{my5tX!a,M,VE-h/Bp8gfkc^>LDXYMl4d.rJr2=.f9kS~P,R[BMb!86C69u&X4q	@xZe%Fg/B&BB}WZP8:2o,/iD)XDC_8$Al[:tWOV[Icu'P0TYe|=Zx7ycbI0fC/{X<lJ~iQ?vrPE_tguM6_^ FCKXnmT<yaR[?#jGRFl1e	;KIK3HhK']=d8>N}k/Dyc'Lf%#Fy]k,aJ+{h@@'Sr9MEXTlXxe(>z!$:ODp6d#a+CGpIV2|7U9GHyBAA]5e{{uQ;3_6Kh]BsPs}FNE<857lbv^aRa5i|:)Mr`c<!n4f^(6G]-S@|Om)MU-pfH;3lM,]%	H%Kb.v.v!{6p&0.Mj9#5OH.@.M0&j.1J8Y%	S'![Q!W-F:)!j<CGp?4Op[$439Uj^b-W5c630kJ{|L{zs_)hyRw@XlsbA8	>,l7Nxw`5XZbI[_Sa@}j`1#O~+,4Bp'?ut$+c^#$~TI/9CqRaaqHn2Qe&sL<02|!1SiIOUg)^^w0PIaS9W};Z_wx	edS?I$Eq	6Ka%i;5XA-Kyp6{$] :DF.6u<:<20PYxzPi;?(x$jcl2M&Xm^K]L.*xOc$#7l^YcL[Yi79X6I[($R*(sS{{`1eD,^[Gk!r)W1@3sei	Hr+<AC;m548{t?{X=)gGNrD1HN4eh|8c`3Wf<X	)/er*DX}X2LEj# S}O*Kj0@H<!'7To[3MMHejerM2c9D/<9Et7`gq48e7}B;g`t6;^]%0Vvm;g]UxcS	H[T}.24(MV>wi:,@7/ld2Iddb#*]Dr1/ST6y?,7G19*xP|B`YP&MgWf$ME=(fDK-H8zz]~L >dJx.H!K_ Ta/`/cjQn>yR+%ye>s#R7G,jP%JMt$ps99S883Ul#sR[JA($'?:5Rf-i	3oIPir_h'sp}fM;;DZig]-263tLmh??BPd<hl0U'TfjkP[7!%@'@k!1S{>>=FW{7$uY^nb&[9@;-a`0L6BALBL7U<fk:_[a:0,P,_?bj?N&vPe{+]*pcg`.X:eo2<X,N6Syd>UcAM!t@;(>4QebYhLm}[L_T!]^CEBR/ujca_HB|'VR		GYR+Lbn>8eq,!vX@9`>bUV 34KawmT-1yK`y!`*$4MN	U	GMZKixD3pE.z~94K*3;#i}:7I=t9o0*`nV2SbFA=A.)vsJZ[%0-C9XubN<E j/0LdTTh49bUKZ.'G+34CV0DWgg	y>CH+7	RRBtp	31ex=f2K&WN,	$ZY  C:]CUKz-EC81	UrdE_ F<QZ(F#'h	9/a[E<:1a'BRnJ3S]:,R{p^Z_9& W@]|s^C!Ql	}b3O=}N%( (8 1T1:S:Pm2,Ah6&InlO/B-i ;!g_meLy>}Zf[us@fG2dn ioWhzCW,	zp*~|HmA.y<=!PY)?dN5 MQpHaD@oJ%#fUf^TxiKt|8w@;1FxIK=:k?v_q1:R:|JDJ('qOzy)S#&Uv'oFN-ujn|^1nH 9d# >m4PK2R ~{w:+CC=QaeXYC^#M,iPyITL7GL9W~gn	VBM$$lKFxjfACt@?3Q<_d]t[l'sFA*NO^G}rBc!I;z'F39RYaF1`!57xxSg62(w/i&l$R7,M)*|(B>L~t]JV/W*8|H+*e{iY+RCz	#TS7?dWnh53p/eqL5fy:&eESU|0VDCZPA%%=o66yP,(-	LN_D[mH]k=V8;<jO;H;Nui*).Pq@=I9k8z3/_::5@d*	8r1|w^iA.+uP-/9)jVRw.6.FnV	Pb|%EGgef[W	]<1|B^'H9*ma$oA#LDOo9<fDx4jJ`>05i0fnRu!_+2%*Va..nM~1$w#?IFnO;*YM.ElbFoAhVX8@Dz46:p,L5(cjLi74a(&5^jhTYD	X)R?1*)a(;]#'H3wr .r..:j;<qpRq*y<LV(U`5+zwDB]1'qm@1OA{ P+;C<yY%O-+qS=3j%=waIfjtNKX_x#$SdHh]&7* %K]0X/q`@3#TJ[AcJwm	1	%j{WP=8..Z Uc2k{ViINp;s:nx13HS?*Ra}eaM[k*).c$vs$8z7$c^SsTj<,4bCZYMsfK`FP&2zSyL+Bq.uA=/vAf#I2b ULvZ@4*/_K&> ,jHs	I`TNqi;E9#N6=Nk$1t}$3Cvs9l#mxTH>RuU_U'56^Gn#Bo]J$xmq1wUo l!g=nxN>@HTlaiA[_ZW5nS?s	fGr'dHNZ,[w!> DgG+?=KSjXSM0Z,(BNj>SXNSWerb89~NjZcxpFZ[	a	-~8dh$<~4Chr)cS3j#lbs@kSP;15ySb?(E<es0/WPrg-?'57t(3;FF:{+4dV>@?y-X$wZ`U^d0a	6=.L?	^'|aLk(w}]f_	p=YyMOmG =o$z%YNu0T4afr}UzZ+mF3+GUGa;&9&sh3'8xO/R*D	3Cf/'F5>|@56j<;C2ph'sGQprAVPZuD9wWq<PSK*t V 9m#8^%E'	9PF1H1I@vbJ[OxfA1Dx.BYb[1d+t	)9|>6aaI^Vz@}$J(/Jr&0ECv}D)WV$[wp$!R}f|iF4sc;~9uxVj#si!]y@N5z,E;Oj#F3[m&4	qW*k:.4FcZd/$5.<{+&[$`/o#ZoR}[/_c)Ir&tTh0o;Ql-IACs#.]A(WyF03YM;gmeR[NoZdS`*G]#U;7:*MSsQ:{Hy7;!,_ziphO4shQ^52&Ll_vHuG<1AI1Gh#.$#p`N0:'Y)U=DnSn|(dtD-0+<#dC#lrEZ)AII?D=z[_ir!]|EB%SW]Z1h+MYdoU,aWv*IKP?Ml[BfC	rIQH_$^3cG*&A&p>RXjH!)(P@:!Zm)(F`x.1W`j(cwA]TpCh8pD^	w-PV?Ptc,,{A4y1#A`aHL@.n1xB>A|;^'G!Y:3NgKNY*8X+8d`A(7hL'A vW~b/h<*.%#]7,V&KR=csO1!J.G#UR19sbh6YG~/y?lt.!(lH{XN7S)Icx(Y`a*`Blm,.P*SqLrgz0*jJQ,p@@Wv~R'f9qjxG4'fT>	!3<D_nE*|mO#gJ7|GP[nsa>j@K	%D$m{UY4D~Dy$Ky.86_G5@UJZ#U#9/6BGa2Y6zm=%aVKw^z2I[ypV+`!N #!=8raR=t3A/]c:nS=I78#RDe{<-2?S5M:VOY={95>@XUsI>I)#r.5&005!vu2fyAM -eIF[cC/)I-)I]`J9)/8DG*'-N+Q$Ut^g9b	Y)NWa`g21tZ,Dw	fw,vxjTowQ:!,CRwwU>W}GPe[_1*	9wQMQZ>:XB`lwap	'1!X?9[6)R*SK}>}MxnNNT8T6G BpD#|_Ezxup LuZ(BZ3}@?1n=cYL-=[{F?%.0c[IB+!{@=xdXM<	eQp2^5]	4e2@VQ8TNDg)vG{$z&z:!KQ}df-Zh^QmcdBjb-dzWlp3XVq%m3 z2AU	[Q8u17J*1Zi3h$R<cc35&$J/rNM`E-D#U83c-m4+GagE`v@#$igQivPrAs	&7J?dd E MLN,K~Jt%]_HV]^fOe_L:8#3W_M<2Tjlvz#/6PJ;#O|zvajC$78tJmZA#S:c0z.dk~5ZAbS9!Bsi_q^hR^ULEl8o7FC+m.jaEz4G=dm+CD#SM(|i)[cP Rkvt6%*xvVmP}A[3KFgGGY9~MVA5}l[!|fOscc3nIUM14v!3@( .|'HB49|Y)0~SHaV' W3] F_N.Y@GeF?:$TVJXC)MV69m)Znt(HnO?(r$DrC138z5=Kp6%mtdo>-6^,=y8]P[cV#|(e&GeWy&9I]Czlr)G6>:vp:@X-,(]{'9	L|# o0h H+	(Z2,$Ca<9Ye!#n*!7@up~[MN07UBFJ5oz$+lA94P.?m$$!%*C`C0w/N2I2zl!I=qWK_2wD)QYCZ4 ]:^_6/?ctS2O7Q>DF@ax0)hdTP}{%9l.9387Y8KfTY0P&-&{@6`Fsg6uJO+Ua]tiy0B|UMG(SiZw J96S5O	d7][<Jw&SR}R1C=nii!-Lbp,;%]2'wSZyM$)`Fjn-@|S_+Fheys(Bj,K/^|+BI=CQl< i>4,_cVjG]YsWNE`'owtz,Y)tTZ+i9s$*PI!:/FIaR]xRs^Jx4BUB`FaEmyiYZ0VJHmCP		(X3Z~_J5[v9D<3d-C>C5dP`w,eJr8pD[@` HI:Uj_H`gzGzfdFm}^Vo_^6Kjm0b%=CjFQZ6yTd1~R9Z({@5D^HnSei%I-/A$?HZPT*(A+:i^'BYFn8%O'Q_|Q`DDn8E(kc(	=X]mTGboJ`|(4RHTW;6ntEhM2$^n#_@xK%utg|p6bNGc M?Ovzf$RmGg#a	L:ED@$Xl]Y(w1|)L}<}1sft$*;Vsh9FH%p%Oc+gl1>A.z!`Kh_5o[}[gj0:eH E#oufJ7T#X`#*++mC>2s	pHz&O}~0-3`W`GAe(^<2rT|N'pIFE-9XKOSmt07J3'Smm{NM(m	O9XIxlWp)-BsW{%n/_*PS7n>]@b3h g`%fNJ iPudo(PiHWUFGv{8>UWl2]/e_6Kt6)?UJxmv_rb!mY~O)FJ}MBPK_X9f`TH	vB(#B1H}&$F@'JAf	38&uai*^o ZZ,{`H%: +:)Fc|71Q7F$4-u?|6Z@/:yGUbqP;)MYsOH95XaD)sHH1s|cxIQ,n@pxYKMyhp{?5Hx9=,C(5y#i?_D92!7<OcuL86XX*ue/Gcu;,0`$P)N|T;nYupj5%i2m'Eg.vKD2Z(jh2f3/77pj_W^nb{E_F9Pa-F%,/%d!4OT `Fl*QbBAyprwj<3jd9V}iOJ2UBc*{! A'=>1)oFDQW|Ux?ehoCp_~J'*<!*',?D9,lwp}XIL@pU`BIm+#j0gtQP1I+0Mr]I*Ar.[-UH`Nl/DQt@,^sD	+V9cxm,qI`},<gRb,L7><S9rPy]	.NZf#SD'O6rTWxW:;mc7cg1Ji2YT3wZ/W2D.)8E%^@N-u2mj?;0f7i1~7@M(4./Vm3'GXtzd'kufKW(H!N<[n`,WHCZ.-{d]nwViPQ2t%7Wb'ttxbR.#q([/Mzq]*RLZ_MY8.;4z=y7z;X[.Smk((ATp|ce~./L=i%#I;4be!8.KiX4EYm5u,JNs*!Uv6EMG7JNNUP#=kQKN<*>W5Jzc~xUowjN3:/zH@i!42LICZ(e.7HXI38kGPFRk{HH/K7cC _prF-O47|bhFW`0EGmg9[lj5lnk|+tL!SVjAp3nro?H:x]Mu@_2WvL^:ced?`1tjyG9oLLv-/Ti-J]MRmVdT9of-dv|!(2'#hYr$+F#4+y&ns	}w<W%S-.haK	gQNFB!$b>&-qY,M}=-Tg-)q/rC$`|7P6dv<w	ckzz(7^-<Q3@>F[ui`{k|,'fQM~@+[}OFQ5/cP&,G]9M,It/s 3?V~(4KIbPp:J%r;2HRf5)(&l7	I+KT5gD.F82fHB6SP#d!iaH&T=i.5WFaD278i/)-4s5k=bzSbB:6apwv(&9SU=*1|OO0&lB+P_;ZAnvzczq)qHqr{>u9'2u#7~)#d.mGGOa5InY.552w20mceaDIpBdD1%CKtQyCLD*E*F;MR8M12?	C?Y(AM/Plf#GP[<U%#fot/p.'Mg5z5aB=v:FNNez*qIl~(LUAZ>!W+!QuSD1'/mA(*k@JB)Gq~RZ:f+^^AiS>,S#%)rXEIto%;utPDP`c{#'GG73CIky.Y=NU-VX%1)9rJuP#`B@^S8s5/'<	&J2AZ01J$GicU=ih	?MwW`C]._AR{a	s,HUms68X>41]3NdV4k_(P!)%!dST5@%G74!;Rt<ET^,>jW-B)_lX2jW1sfxh *-Pjp7P5@'+H~>HVMTa<@%E]A$	T3jZ;8sEAYy7>{R>ZP*6_QDk:&PVcu8/>SDKzP<`,EV{-9BUe)jgoc`:;	8@s!j.H<w!S9E7K:PIZFUu]DEPN.fIa&&{9N>dtm&tR8ZEC?!^Z*Xir&U9-N	&&J`2c+3cT:-	T_H}`|x$/@4s+P`JAr3BP():]wH-ebTB	?@;WlRq,XpWJIvV#%!h2q%&QXQWbA X*9yT(#Iva(m'aJQc`Y1adW:Q~E`P>HD(v1-9g iB9GktqLeg`28b>9pV@W$!;N*h8dgR7saIneA0B%{]LP?OA>6HYQTOLq#a`@2D`oME%;k1'&tYU]SF&4)@<Y:QWR]JeN/YE7@]8Umrsi7~On )6-u1Px31BrSNJ/5WY9O}SN|~=4,}@B]CzWmX,c~fT?m%(Varo_R5?|I@YRTv!`Jt.[@lY:e'BkA$CoPLXiJ%[.K$&i&rY? E::%Q=JogMW{~65;DEsOa.lM'l}CW+FR80XrKlKp>;7g<D*L??0=e.%pFbuoTXT1t=E|N`0qRcRm%Lrl^TNo_w '4bG '6eKg/'zuN^'?(+EG|_:JWFF?+F4`[Li])K`?#$a*VsnO'?;(8*Z;|zxNB!%22'L}1)Q=>|x<tXS],g@$VNZN8 Ae//%kte4jK=Fn-JuLd+v|-v<N1 NN1g}a6)byb-'19S;F,E-V!Sl-IIbC62?kGOBSRL{.5=$=s-N*_RmnWH??ss2gUD8+igCU'4d}n_[B|DO%8)-/!~gE[$C`-G^DclYSl_mflQXC@i3eiHA=`0j-,j5G	;C3oRD_tI[63:#5^G5qk_m.gF;ER!Dt'6FyvRW0q$+6sNy`9TvR$M=Ys8D'qRXjYU!8)AAWk[6|QeQ;[IJ4/v:5T[-H[W(@y#}]WY@W'<~IOUomUc=-tE)YQ$>jBg<WF:+m#X4.#Hnu|?|'#D.jw8Gi-EBQ(l]-nXej]beRyL!$Pc`>s	k8AP>PIFAF/w:s0bQ7:Luqp.DN+74>!:SD/3:}Pb8y^$IeZBKdU0(E0'EFy8/03Rzih_8X->c[}mD&H~63_3ICV[r zF!5OjGbf#M.%,$PJH x	>de>B@m3A=HTxq1	([1RXfz+9r.i	|GUL]V3<o0#{-^F'	05rxia)wAgN[g>&>gxOw>$i&TNzQ?p:s|gadFh/lk.Pxuatd+lN)$1m5%6ex&gPlOUa'M^VQ_>RTp=CeKk&oW&nXF:C~FePs44sm(~]E/#EV`f5J2X?	XiZ*[Dkx>>|D~lUZe; m(K>)-HMMWt|eOw`<?/*g_Nd]l7e@[rk T>rt<PbF #Vwru!q<#/@H-IQ$6T2WahC6^D{yiPbpK$zFu|Y)D[})B5:R+U1E0B-_T (MG:5&2w^nm1_948n |o:;bf!$k;_u]TXO=v/]R^<Y#9U,c:3+efQ8Mi2Bf]M1S9b!Y^&lE5iq_=R=>l;jsQXn*Bt'YP[*kZ#IN^4mjSB^By~uJ`yxOUp.5 q<xZ/h'P:G`6mSTopT R'Hl}8Ot-dv~+5GawcutV	r S_/ZFd!|n4NZpj [ZAUxB6/i7 rV97GIwd)*-/D(h$RItS>~oU!5>(*^CmRHZ(<7!3ZM#JV!=s?#C*BjFLDUeq/+e	tlO!}bn^s$V$g$DR2kxo#SJ^H5$ukF$	[FBTC$z]>$1hCq&EFD]-U9>1QpuW^ds&Il[9nxdSr0+,|_$WlW3@<sM-Q4/A!	eG$=J_<G)9i2`_e'<Ehgx6B$ghU ,v`	EE6_QV4Dr9M=0FEfTd*e?ir,4YTsn T27NxtR`aR	<Q	cY$<kI0nF	n'm1/4.1]iE,1>b3Max}DOG6WvF4D>( Cjw|=k#^bls}5Qv	_iX>T>_|Z:ykuM.QavxNs__H%3rV]t'57C!81t;x;Dm)iRlsl<b=,I_cpa'3='X@rE&&q1):Za<j`]	,2aZ8 99T64[?dYfN}$_T	vP^SJ?/*aY:[byR09!ceHxbna?p9q,F%o-%X)%Gdrbq]8W$N#,52<`j;h{OOjGXw!QF_hz2(^i!7(5l|zS[f4vqET2G!,i6_=2X0T?^/B5	Doll<X{eE!8p';Rd-0!Rj rWceQ1)iM;p$uk?ttZ6FF-UNYo,v8DN+k;%jM,F<)C<I_!?IPaGn#(2IieOQO3Ovcs|t:f0vE/Vodq.BMX^U'A~a8`6iqw[.he47Q;KM-W9RgA.+7tE55P]Qld6LsoFrve	M.]c4|8/I,72#S)!<$!v'-zO2KIjdN	GgF8hek~uWmhZ7:<(*NH^.8b]i=]q.b%PLVB9H<gJRw-{<Fv(&n$7D-=hP'?AI;A$+E*}S9iy9*jHMW}rjB./UkW$YXu*%g1Yk?/52!iU0?<tSV)ORE#]MH=&z[OJSxa2K|&*Dazhs*SVN[Ql_H&;_MW/Y	55=lyP4841Va|&	3+!}78*T ZT,~[AWXi/tWoDZU[@(iV+^76`*(GuX|!K a!tc@&!@=_(;SnU]h;~y&9gEC1{&js,3~dwdIF$9vM+GI_0X{:>n$^@%}=1~3[vAkBrB	(kE6~?bsv]f499_o.]C1LR(d6_V/*Uj4%|L@C91KOF!2_	2>wo.10 OUM=x>O]$4@Lc!(m	q	QLVWj@F-7G6#$26>!>GW`;Phs7~@$6q/Lf7FkC' bu^aQF4p4H3U]U3-nE4r?bU*.]D#c_Gh[Un|w3qN7;TB<<!QNZu7%pi*M@ Nv4><CV'C7WPd#P5>}[IUW6b>)]6]/P98h2nmRU=@.Ke n/|lq;Fw{tcp{/;DA?U85h&1XJuXHj}Y){D<6D[DQx&7Pj-Cc5+X<UU,b@eQ4y/3/Y+6*1BC-7D6!	}kmU`I8&%oT$_yR4I.'qi	nmu+4oSyKq9OQsb4e$n#1J@,8MTR4?m<%+?WWaoW'3Xx}>`Ox/DF/|bU>@M{ h=lI41}Zu+DL%,]AVCR}q`Ky)3HX	H8g!Ew;gMIXHGy`>T{NG,UC:N0N< so k:~${e~+@:i95h;2A!<?b8(A+yW]mTyK,1Pf#~jIg&My8RB5F~xNta|qMXQYzOX	NBq)D`|^$Z)oBF[$)nrT EzOg8aY@obw]}?wMU;L4,'Xp1^/.AT8{)_+-e:$uB%K)+6/K7_Ww#Ldy `yIw,=N],9i1Og5p(T=U#6>=PQ>fGq3fmQz6M;Hm{h@a;sbmyqq0`eb#*7na<cPS0._Z~N0YQi%p<4z8E X<xH8*mFy5pVIF2kj$@a+p);A#^gK.:M5Ob[1P<zfPa	*AsNIjm	S&dIj33]eo2KT-Qp#bE%d]6tFr (B.Xi@T[TT	LU>VM:<1`/O3&d!Cg:9jtlZa}6u)zQ8FRP:ga;|OPGXEG)/td0hZFd{=`9E&9f;ag?j/uC5/WV;h|zoGw^F$=|PY	EJ`a^+{F({>Z;7%A+4dkmF<xMt(*=_~r8+>/i<OaBSoP@>%cX.S&ENE+Bf%M4dw'^CN+IB8i,icBiO;9LnE?g?Q>4EJJT?WZ+,w5+#+cN.d*u$z0,QC.Zql`1<JC99!N}> CpggYX3xA8PsZ#]?VbA6TU#w Je5zzO/zYr+ y@:M&HkOC^BF0sa4mlBlL<GmXC&Nlei68%2o!*Ph{YxX~f@~L_wIfzeCDsU0vOB`B*X JMIJ`MCv(I$^$u9*k_KM[?9hESiO5.J.FxPDc@2ttJ+*'#j}K<Fk,Ub@wDi[Q1k{2c6rw%e3&,/ie	h5F<!<,oj-[,06+b1SG7KS9w=DBK/uk~.%[f$q[:c<W)`&dlTPT^D?>_yW.Rz|Xs0NdTmq[RiabTn$:i#	,G8|P/UnGPe_0O$`D&B1';FC&v+[<1F3Jq`AE%4Do6Upy;-=a}BZs*;P>EE~]{Y`R_Y+>a?_#'>krZ2(&+8Q0@O)_hdW{AYn?;5ZzXCv5`Aq/[gM3YqO%]:XGJzNP%h'Nm&Df-(+Ylkg,2;!01hF<+KuI`qfZnYMvtO~^[RswXmEj5!6yMB7=t>rlQX:dx1J,WVYH9oV|WW |%m0~e(DK''NEu`'s<{NrZ-5}>~do+bE]P1,5y,5cT-f'}~9j NKfJL4Y+oJs`R,QG/F(AiTC)=a54}~3~$f]p~<5'9&_mc_yP5_@/	wDS:1<.X;%<9@,{7s;P7Q!{:F}M+Otk^&;$	W66E6UyUUGxA%b|w{Y#19IqcK)iwr9((_@en)D}N63{C|6.9l;#slMFEZJilm&4 ~odc-.,!C,dS)p|2a6gdU`uZY/X>7(#NdXz7eWb`A53lqI18):p/pAT5!6Ytim7/{)16$_iQ<*#r+n>Ph0RicZ:es|_qN!eTfomcDsFK+n-1'#=y !AQ~H{_)`VUgH!K@I9e|T3>ptx/M~*<A_NLy?a4oA_H(:LfT}T'G%Z( qg)D;?rD0MLf ~WYUr>@z^0yd`S}vKD]OKdeu,=i #s8Y%u~c./#46h!w^_T4#hcWv?wRC)`w!NQb(F0R:(%|>nZ0D@ZdyU+*?f65jE	I69*Rv`9Ud7ea_%Pj5}?T- c6IS&aS}!4}T;19{zFOAS/16(;t4P`^/~gpYmSmMG<FlWE+64ZY '?hl&`%]wWVF,sM}/7ufBe[(<!2[eUp_-Z86>%o(Vw#{f<oAsCnL'kXdJ-f7Fiw<Kk;Kl'hs2&`adq:ABqX^{s+||MJOQKL=2NoFkgEl{1#Z%<1.!-Besg{>>6>$qtY+nmB#t(knaMce:^105h)z{'VTl7d, %+8VOa>K1she	|5E9BV285TyV6H TPSzk3j.*mG_$35<=t's!Rt'EjMD;yr-h.8aR$.=m+b3fm=uWITGTuhRLRi1Gzf28FTy$>BIro=bR@D<a: 4EK-O4~Vu)^8!2bdg/;qSwh@5bA3&=%p6852Lt45R$znS]^mx3P[=n,Y#Qe6@HS8AzH1qZJPS+a:DQ-1XuOKPMYt%Td3kQB4sJHaY(rA|{LY_+unL0QkW@Ep_@g*ZCvCMf/(/}DK?l+>.q<oa~GduwhHqg!EW.B#,vdD4lx!D0%GtVHG6{~lvc,P)C*jbncp>0r!cy=<RayB<rs(2HlPBn|{Qe_eD=h&Kz=W8vEwO1T.71w1Mzeq/zW/RXP~EM]Q;#rPT?0A^;NAh,Q+9($N*cF%s,@DQ,tw-JLOc.j-=NYRFeWAJo0i1Dpl^suyF~#HsVZ`_O[e!s_qPLU;2VG8GXe$m>x10C]7/v!eY48FNt5;cK2OKp5,5D(`:./*foY.L/	F#-}MG>xw[+W-#*Iu7}aOZ%e+9Ag#Q^<wAK8$K@.jDB<?L[Gq(/u~#D;det,9p	C[jHS::Ufp%`#%7Inx2NcR3 	aS]C-VH Dr,!tnX[<%&)HP`>/JlPu	vFd4yK&*4ED^UhsZ+!RN$;hXII#;Dv@8RY+2S+7]ZV[O,4*y!QBi.#Vf3hRbV~xDb`@V$<51);/o5TCWSdD78Vj]5xE jZIc~X{>:w'%4'S,CBWFt8a!S!XJ3GEY ~J%jxS)d=3}02H8hYoh*hh@Ip)${DFu)g67hbn/M2cPFj06Xw(J',Uv7=E Na4^T8!p$wcBAB,3OqXo<~>MW<l-~4=(ZqR3jDB/:G:*b ~7gE4tEUi*u_X0l<c;BfsVM8qJRv[dM,zP(c!rV#Su{ PZ{_!PYrY	VD>K/MKI_`tFL,zgKwY[Nd0G	;kwS!&W1iM]a*U@P|Q~3:~3*&Z)^451hr}9&F28C4Kc2AUS`)//^X'_#G$^,*V4_;b5At2g5~KoaD$q'!pR=$tbXRDAcb<R,Z7)mY$yt	Xn7]THzda?'$(~W.>tc+$H[CFo;)&?%ybRX(m)dATiJWqdWUf{'<V2A^zrL.%G;5.5bX>w.qPO8JU-Fx	f=6i{%cfXNDt6l7)?k-dKi|o^04pHqW4W1^6D#fNa35'jr)oK`ZH.AJJu;mQBn^z(=m:1(Eu`HaMLLv='qEJw#Xdh?N+p?y?UyPjQlHhkbfg`56;6McYS}Qy9|.$sw`)z,THBS{<=1c~h!LS+c~d[@<|guQo2?(x(ZcJ*O5Q-^m	/H[kN9K6aU/J8mWQ`e*:Qrq_Y>,YSb)Bx2FX10_$$#g:4=dZ-&][]eR()d;lmC0Unxrb1I|'&N`ssHy*H<@?~Cy}n#`~|cq0=	n0aXDggPa}~08A#eMd<KP=*fs~=a/A'U3U::K2Gp;'<7#awy<}U(oJs7UZokz/1VB}BY(FMEK.AUYR/USaDtWwLp	LY++9*8N2@b^&IMy)X_3rFQBYsV^u?hXV//V)AKV1F57eO_YJ]T@?|LC''a=P	}:xS| pbhi^'2_PH>@6BY[-yDABU8_^'C7B93/a/;sTMK9p/I:I7*65%A--'2Nd;<8dl#qs,6B/ DnH:4kz6]5XB):lY8]e>;.@Y[yPDK%bMkCxRgiQh[[5Qm|0-:Jw3 .@!;+]Av@=qZM2mZQiseiZw1V*%L}tT1Da<Y'A-01>GIN4ov._B_T]qf.}arYwk$dF1Q0PTUo%9T.U:2A?0h-|G+#rVFuVwg9b'Wu1jA{#ZDiHkmDHHCpui	Iqm(uOpsrr%(n92_%<fKFJJWq~7FO!oLAoEFGE14[		$B:a7%c.fFYN%]0Pvb+n@PBo#LvZs$J_|<1{4 A@teTwbdB[aa5&S jDWdx_`qQ-{1YGB;)qSc3~U#)_5={Fe@R*	QH+3]N^Al8/<^N*q,p42AA:Dt[w+]BTyJ#wq7uja#BEYT/zB3	yxi<5$d#<419/y^CRqx^}Ees/B-~oOjfQ/PSqizX}*P88(gNa!ovwtEC(7(<'Q9pNii:YW>X6nJg+:G$J?G|U3J,aAays?IYm34}M{Go6`xoT:.52 Ur+x%4RYJCV7/S2Vu!JxW-*YF-Qw=be,Sc8U}T>2[sAJJ`{7yNJ3wwAlNCv%Q.!^]9PX?	 kF3--z[rI9DRVC'Kh/:N4@Rn:;M/O<~gM[4H7i/}*R(	A2|-8o`,;<qO~[m?Q	+'k(GHZ=9Y-#yAsdtQZjbD]zs[85r7&$c_>yR*_/k (oxEz1T:).dJ55K$ve^Kkg*)6+&Kb<C	/k@Ok)vP)?!XNS5	^E9E7?OvlN}GO3G>1*:59s-J;t8@,GFkL43?!>oGUJ+h|aq5B_ lIyzGxApTYO}NAijY!,g5J];`6423f)l{T'(_*'R?T^cax,DFLHfpGGAoAS3(0((d`hco|&lwDw+ce1.	#P!FWFguBv2S>/8$8a$+]IR/?DaRHXSXM-sq:L_zIPPscb7*}ggJ=|.$C[I12sr:-[[Ve(M&_:vHw/+O&D2T&w#$^]_L<-c&|k~/IhuSPr	u:lZ''JbA]`O=D}XMR'/ZvLDtG	1/NP]p8l+_)5Zy==&EWLO,A*QOw$5o*@v9GMP]=3#x.;vbKRx/;-K|)KO&j;0	n:jG9H7o	1ZOa0:7=hPj;}1$t$u` jOR&[W(]+F6JAg2z98f/w8i:^0S_Wn!Tb0{'o3N1w$#ul'0V/N	_x-c6DB-b{!u`%(; m5@fROKtzI6/Tx;p$DtnB	M R'R&0_'52N2mkdQ:@v1%Ly<KfA?Lu`qs%aMcul|Su<'28v9Y8+	OO%	oTh]qIZQUA@	tnCAbEa3Zs;&}t(!SAC|[!RH;wC+'6?Hd7$b0TtVlAy|uQat(L?51FM)-vs9dTH4&V2fg&0S2-m0n_84CWOy*Z24UR> h[Zan]yb!,._mJl)blD)aaXG	da>'yr1LR?'5lpm_5	pfC{v1Y9:&f;D}T:I-Y{G|a-%FRLA]un&:@oWjgyHB^t4F,DFr3 Pb1	>aKkBB|]J95(__9Hio5]rnI{N,	sJ.p)F/UJD<^?Q[l]C	9(JVUGSZk!zS&{+7,zzX4B%q)S[Rcr,t`nyt4'Z$Fa/ZiX5KlE.)Mgu	i=>Oc:sq(.ekW@^ }vKGZuTvNK1bg;m!L|^Przj7v`%P[4b1Er&W4A97L.Hta3(@zpB %^,$1LX9s:`7QR=BQ]'$~]HoK:.T;pAv.(>XF4j%um:-i3e';ua}8P0!_v1_rjIT>&g*Do]($9:Lx(z1m<,A=3;ENcL2W&Gr{6)RSCZ#_aNxYR<ov3/ $?3f5ccBCl!R?8-7l=@2[e^ChD=K{OXhH;:M;fTwf6dB^$JeBGG9_dDL(U^y6~`v>jdC[@B=rcb@g;`mM-9&7EQ862Y4!=/5;ymyzWA;B0MG ~K$Z=&<=^eWQ3Rw#sg<XB}BWpd2K#5A0: g.aQ,A1	7CQWlfgAi+pBU:yRNuB|3fkL~%Lo)CJ;p^wi3yKo$L%FRS.F5sQaaIJ@c[>cEA/Sl2E`GGma6^F!(vM0ml,!_a(@lpcSC9a.9ZmaI`dNfw+0.mGo}7.H+.qb]f:jmG/SljyC@&,z[aEAqcnJ	_t:%e<NmRCG;4?yqi	5va4C<2UfGc9%K4>8<B$0e`zNuL^+#>(`Tu)yRmaI:-dQdvv`%aHs_UrV#jT8$ %{Wg>I=vXd4TU5^5Tj]aR>OA,GvY;Ms!r#cUv@&CJ'0l.fMIrZc![Tt:C6	8K0638.W+|;^9o@&	C0nQL,o_5h0U#+/O_lSb_Q5l0m+`y-3eL@c]n.oC6/n!.[ 3OMOkw7U`.^5=Fr40 )VI9DMS&*^.P$m4}^4N3I0$i6:e=*/7A-iW}8Onl}B5FL'KbaK<b]7BemzT`@7=r=`DA7^Zz'VCNw	X6IwxobcMK8wp@c8Weq:d@Ng|zoCWUoBJ@o	xTCN<CW'6CKq7^=OMg)Q?cOb7uHUx._96C=BMp,bOK/	U	pq%pm'yyC&`7y	4A(Ei%RF1O[OZE9p^bAHYhmo#Uw@x7m!{n*3ge9f.XiPW2 w:f0=k|O?D@E-NT6*nGhZpe1,)^5~;>b!So BC?L`a<9cg	!v4S|$y4Rbg1n[58%r981W=O!V6y[L{>P1:*rEcF&eAE`(2:1-f UM~O^UyC(rk;lU9-&%K9+[EV%G .oVm?PT{0&SsCDt:PsHY;$ >$A^|~ch+SW<Qt!Zh=z `geRAnIQK0%/c@$<;X'|<oPn]0)V%8eErDyW@:R`7*{^	eDjaM.*P=L4dk4/8Y7QW^bWJH.0yOx[ErCp/,uUMLg>aCET3	s,bH?kf0IY.8![_R;Zk[r/	z>>rI?QM,f|nau~6lv_8c&SwR2`Ewes=RZm=:JIRYd]OZ]5>+_}x]! =)eK N-jf :MyPrqfRb~cm!kdb*X.)vdJacd8!on&p1uK~rPaFhP/Kg9Y<dM7'p/[@GwCna?$]8	JqOf2[PNztZk~JSHz&gq`u#2VsOU	jl0eV3%	A,{z(!|$=p4?``DK7|rXS/nzY$U!|[c>'<Rm'oSO;zY9A	Rl3FnOh52`>xBe6? 7WEkN%, ZM+'+t_SO[wfL bxB>PD)-gKM9IvSM1~(FP_La Y&>W]$Q&+@)'Ga4^NU%]cyD'Q),nGdy5K5^>9Tj^:5Dg?hRZS$yYU R:Y0B$MPSP3&<ZGzyXr>-R8p,.!'p19Y3<'z=nKw`,&4fK6`r@(!b&	xTGDq(E-@L~5[3	CA*3mAu-!Yi9,5E/[$&27G%}Q$_1*{{Y|tz80N1_	M=01BpCi,7sB$ACQDF ,WSnnDhr`JD))~6<5eEC}@?6.HjQetI>`v%J} JnM'n;TZ9HHtMG**rrbi-Tg.]	baZ Vt+fkV@IY_pC^2/0EI.45K&g&KVQ]|51>%=[ac!Z]5jT=&0B.;/pEEDWMexq!bxT*T8zsHEPw'z#RNaCXP4WR?VR?YMiO_!4jUBc,hu^aa*Qq5xs%eY8<ziQf2(dJO(TjqElZ3Q=3f*CT%'=#I0}st9XdaI}*~$:TSEHhC}=Y/WbNmHG?*<5> d_2%ajzto+=_E.z*Hhh2&jsLUKTV6+>xWset9l'7e]7T]CF<Nf_54+Tci>ypDOXw!K<mh7/X&0In^#zV_0*TeR:C_K9L![nAE-@o5 @c@Y}i:,t Bj7}V4U[WcwT-a'@[IY::uz0'P;'u[(C@qOOas,lMs*aSQ~.& .;X=?P_BWEWvGy^WjX<Y	tD;_06ea$}wFiN`>/T_Ut6OY4@|f,STLf4/j>z-4-:dc[BL]W/-Q+a)(+gGX9q%9q^DzXM_ 4W<	*CRZZj8-,_	K>K?1O]GVcZl_JuvGDbQ_8FK.l.J)FHW	{ULbY,pSXJ<^Jx(/'G,	EJ,evD88?g3V&3K^3^}IcvgubLd*c	b.R&AcHW}a8Gv)%=s$?	`,mgYUB!S}D8(Z];Q2=C^&vr?D9r%:S6`:SdB@xR*gatJc!&[[sR]<I}H6-H	{:gvh_)@;GLu]+^9AwFq<V-(SW8;,8}i2Cl{0uLE0='>OjQH>E 2d?EU(|i2%&6yERR>bc-<<q9T3`+,ZDW8+=!0a2r;?jh]aE x'LOW&^@e|c5{vIS@| C[Km?&h T2QvU]TX23319e7Bi$]Yhp0zHl8/h3=]+V.>5ak7t{k?[7J|]akbFZ@si{XB?1kFNJHw;;&V5^D{U,/ 1mY:FR:fCTxXD1nPR}YtE+y3`DtU{;.qY0qcLU)H])uJeb:QM)~5U/OJ]%n|la=IR	W!5_i917aiT'A5qdk&BGlqSA;W7Bgt&@q`Zk+#R>_%%c7<TZgAF:T1UO g6eSU:p	br%/Gb)Y9Z,'(n_~d]BfW*j-`<LZ%@tO^CbG(}:lw*MDSMHRG.m-$<O#b/g@y` 32{=&=_>K!Ut*`[>zyO2Gu?DDCYq<)-oS`!xtMG!96RQDTR%v)?5raU ;{=3G z|7/(#Q.QW-UOB;Z:q#&xO68<>/?W)!h,)	rkun0cr}37}td:QHH:b4K=A96H'~+y'HXdvgp2b@,~b1[$<<'r].#j ;@Xu?(v0%|/NTH$?LEOGPWg-ATO}6%E&Z!c4B XP|i}Ufn=S#29	sz_T~v!9F=r ,,!( I6z]z)+fo(0(8VM$@SrpNYO_s{5m$)qo7s5Vt_]l?%Vox#0 	|SSB6%Oh$`TE2R=a1 1T)* O%<^YK$nsU(YUcs *0OMvPJh>a8sUS	*ym>J@]L[ErM.@'$!$/B[@4lV]T*kZoBTQ:J.A4v5V1X+H(#q+*j*Y|9K,rxQ*_tt/}Pj`	SB,$>D--^NVRzv+x)l2Z3	Y&5$ZP6>&>,}<B1jEj.2vS/=&';LYF55FR/IDd'9ZB?/ 7j`O5s HyM94.$n!&~mI@l/2* XIIukF,l,lJC#xT?XdY{oXX<p<1=D)/YJv15o`A5ML	_J9  	O[z{2jTb,QmB*-6Ke^_muy$o8Md>!B^(sSSI9mb;aIawURD9WwU4oHuC2iuVMus;G(b8{!US()Fq%2zHU!#ig8Ot]-3!g;IU,brfY0OnB:2(vqC4?VT8Mbg$QtrJf)NIlen<n?O09YJ1<xF76scDUuAVPV`56&#C?+QO9iYe&(ZS^io BP7a'b:[k@/;vX-.?T7?t']=**(;B:zBM~=w}My	{<FgXJId{(S>o_57cz;:vI1VCv_0CnGi9kzCv]55UAg2aD,GCR+cE7Mh4nNY(qN|&XfwZ!ZVI+f	^Vo%r!?$	[JF+~,maHuS+T6gO1F+7LTk>#^/`eA8`:?P: 7yxzqQp^oswWV;jb  9.<(dl&<zyBGgH8>Y$=IKhn6A=!Flr!b!/!#W8E&~A.0mZMj@eoEXLgz5xhIZ|=JmQ.r(/(B>D<%mIwGxZ08r,%DP&bp	VM6@=-MWZn	`Zi4{>Q>Gm,7?W3z.b}Xn70)t2|oA9	X}t6N?Ixj)cWn4Imo-iTJdWbF|Z,VrV39fy]JK'I[IWnaH(}O@j6&EHyHccW1 eoy-S]%}p~3J;OKGwGnyG@m|36OAnc6U];ECBPuJgWR+Sq0:z.,W4=m5DGk L@% kd/+cU5f,]X#O#G$@Pm$X{bbc4M[721?J,$'xq`O`JV_w[AUvg33`3II5XLH4dv-P^0^_Ba~JG[!@u1P'a4Z^Y5|=P&SFMd{.<Wdn$0GwHf#k4i?^K-]I azj/Xyh{+I>)gyv{V+[J{1F:_zt~cPT?qg`M04H`lWL.W>kEf`i%DW`6h_0F^Xb68G|2 L{m_]$@:JjU^&[}SNXW4E/>2x{HeI)p;6@%-UFhe_k02I`S#8p$mwG-wF-Iv>;{3^4*|/fO82T[P90-2U5H9},j!44VX!ON~Et!Xf* 5.>Z_'&`az$JR9Cmxgo?@GCQR]N^b2>t#uLlEE!uZU,!%N*^WFq@2a/^28&?9IW,|aKOwccY]I|W	N9_zc_}zkDfJ1TK,@_3ddnU%+Yntc[YT0+A=W'@(T]HVI[ZDd`>2gmX:!'E5p sIX9<9]5iX}9	0T(_)#	9[,,.`8vMeU(T{a)ZF7}% ZL{$*V-a>%L$7B=RVY3=aP=>3D[C	=zJn0J:jC..-@jI%:	??;>tFiz-cCH{s)+Qy7Mw	%q|Z)hQ^Yc%BmlGI3sP3ARvPDbW@C5z6*/OmaS	,'G#pDy|QpCNq6R+fCWCS8H0cYr= cK`JI3a,pUPOrWOxE&$X-k_&HH9X0[]MS>9abM85e,vAgYcS+'`=WoFD2v=AD#@S(Gr;Q_ma%)8*}#sC(`A7+?G+8>*;Kw9U)uqyi)^<t#&CYrc#LEFhR89wCLwM$cW!qKwQ+{88)EK@Ge84|YksHQE:y@6hFK}MsnAVM1al6#QQz+mDjdfZT$I#G|B@DbTURP+AAPZ{$/@9Fi${[~:QKNRZH(;p q+-h'^v@Uw^S8myy&Z6es4+l{N*;<}.y6IX)4_}cmT&@$W`;B_$2@+Nk82_qeJlLtGC`J@[b@ 6<u*GGx	/q	EPO3UHOEv+KRLJGp;?PJ+Bn3n_dbr.u[I)EBS^;FP<`F	O&k`0}DMar$a4^?Q.P)+aB`4V@3iNI3`]@(..!y3k$}t^]!JXTtBt}okq.?k*)5!c2Y9h.zjrH^	=PgDh8&;)	+;nB?0Ugk(3/)Mq7sQ${ThE1MwE-N]ke'gl=9?4x 'mD~B2w.l,L(EAM0`d@a+jaU;R$yF^SG?vXh#*>:<^	]z8~XpqQ*1j'kW6NdwH!Xs.l=>IY`(/8'_:4fV5&+jS-b&$&`!_NCxC+Lz|U7v;Vt0 8=<U@SG52 p,X32M=jk1z!<Q8m},el)HA>.[m(R^]CM4 %Eqgl>/t>qajAr*-^-x 8eU(. @?N$?lt{tYQ6Bm*Os3-3{U2hBL@)kwCC:2;D`HytY(/`np*b^;xH0y6TSI<PZi88gSDrOo+&HtMDKR=	+s8FAC=9EAW&W?_-$a>='fg^LO:|Li.XVIMD8o3e86;Cz52?T>$i$<Y'1v;UiCD}Dm;0htxC` y%krZUPPu`UVcez.lR`Pu5Rbl/S8A1YPyx'iJ>I'Z]4A4el(nM8p+zwY:,3,LTizSO]<pk0V.z'uZvpmFR5]is% nFX/Q+pY#scG+/1$|,)>68RidnEU$`>.w	8z5#vb[; <VN].g|S$bH9jKfv#U38{d>(nh :Teiz=<^q#Q#IY*6.W<%xt5i7DY*K9AF+znS	u&bfzh)S]~(zuOXGg<KOOt?r@Vqxoex1YDnD,:EdVx1K!d7%tVq^ah	,!JvGOY,2?>9<;'X@&Qmb:An9NWOWLJ^CSx-Wd@R#ao1MejW^tl7Q;BX!DZ7O p)q?/u?4UA0hSKH'0!*D$N0Z6h;|RVC|!+$WjS&,))yy$YnA?`xmv1MU42POM```I!8@?yRRaG|k!5arm4z	&+XOh4b*Z0c(t@#U9xgT7Q/)%_:`YHY2(J!=j0'CfpjTh8|,,znW	5<`b|PdYCJ#ck6|$}S}JT@O-0?ANT2B+t`#fvCHCMPc9^^WY.jRUu'?YO(y;GaUr9oDKbi$}`I(,jv28RJr~33V*LSF;=iLOs1^4FoZo9)80xKS8zU!#PRJpIFn+'/*e4)>!~o<ahCL	4WN4eh2 HFbGG+WLcWQS:k3o(&$<4QsC^Ov,;}}gE@W	*2nrBVNIf?iRG^XE2-t#.{=!==N+%%):..*CE;xbgLLn70WC~&X:t!MvJ Q6p(q#*=uDinL_3W-)UYk~%#T;%yA;JT^U.49s:#60SL!vFFW4gi7  N	!X -+tuX/>2~g}[0-CbNRM/#0^U`Mz_<,2(XxtwVU5cE=@9yt9|lt<3LB{$X%uHNK=&Ib<	QVMf8_2Ma)$NBnc0w5FnsO Pn%[oZK?d=@lQ	-Rt	r}j7F5te+z5Ie2>OJFb_pspTOV q)SJo+A0=[W|6L]8%	4S>`1xI<NZ1e)C.PC{vc[PT&mWDJ&%&K1hyHI6bp~98(4Oi;lqmT>c9x^;)YumFNwv!S	1'_:=daz<Zo3%5G]>HCx{pk)I.bt/7'2Es<.ms*gwFu)zTH	~m21uVW-0@:,Q[m}y6w;hPIDLwsfF`ofJg9iDcx)eQXe7Q|-fPST;M;w:L9_Rw3~3aR9Y -.9R.C._9/l74U1gXDMrS*B`6YQHfA6H8^!W()dzE=I^j.UxEfyP0?&ob|cu#'r|C<!8cpNyp}CCu.Q v> |,N<g>bC2-)9p/9NY_5;T#ctM|Sh-$AFC8xQ3keM];:k&gV'+k{7bev|^*i:; 3lDO ~[=1V]XkY^:M{JW`G.a^.{eV2&[Mc#gMsh#P~&]b{	%<<~7G)6m||WA1gq7#1PH?;LEr*<b-T^cHgu,zM^#Yuu}n<;+J,G}8J$ky.e0bnTDr*0ikWR:{3R;0s@}ZNCTIG#E&nA11?:{1yX,HAID!#:>t6kLO6xO00kIMc%(L3#)e+$^?CC_oW{Yq;qd,rSQ3)(xKop1k!]tTs#L>9|g*jBQ){<eMaGn{l6;q4)wvfnng1~8pZA+)!R;Wq4Cd(7U{^=Y.YGV@0'_san0O)GS8z73 (^1{p,CqS'NY>}><XAl2lcHdLS	YDxM:nSju5yv_6?w'r8YB=c=0N3Ii$Mu_|i4dD.zAmc''(NEP]XFN7e!>	v#1$!V!waB;=Gzt.r<KG!=uNq9iFMwk10AzM)mNQf<1%g&W~u_;^ib}Lv	|:N}E$O-e)P!fzrJpkBD:| >dBGP^R8^YXNSV.y-/}br~7QS/iy'O4wB':opa%.~iMg5ph:RLj&A[5Rh'd{tT?WNsl6![h:MEf9$m6RIIj0yDl8[,Q;szqa>+7<1s7d~`5K9jDm(Iae6K[c A/V/4GclV+?NWC8:^@YgFSDKeHzr}ajg+hQi0WPLw<iL{JOML0Tf:=a`qt8E-w6mU2)]aF	$f!Q91g]He,<rggmJ;2FW68L4&G1UXf{LX,	RJK8m9-F/;P	BV,f^A+k,h>T8Fw'93gu5#{2CB[lAI(H16l3bC!/&XC4<?FGJKk:`EOF]OMIWtO:,rg;j7>rU#(0a3VlA85IUHD3i?<PPR+GlEQu$UW M,j$&	icVL_I ]]Ukx?23Ek:LqWi,N^dgA#%g<u>[q@~^$tSo8w6 Itzn1(BAyRYdl3cY4	DLP<9+{#yoi3!	]l~ &N,5>1d6yo}O9)/?Cfj 2;?i<y9V<#)K=STPb>EvX3/.e6]W^<1|gO0s_Fa4]ao.A'L ~E3(C&)QwMB:j)*}=4@aS)Bkd/'=5lR#nUdWp	&&`s2cy&BK6fI*h	`>+q+5ab/]!@>g:-}EB{yK1oFNl0P#:'WsHJ3V;ZXXao-maG	VE%*ga=	[M9O[+v1i>y#eau6 PM2ObT8yfPm,m@fL&u>#zWC,V9z> {N{x/396ABv$z}6tAhJ,3iUSE4^<cSq{@,{`P4GWX>W8p_rnv_:pyOaEWc2~Tt9-X6D)JgKPYGy=N'PJN6Y!CPGZsr|=C/-Cpe|JAI*ZD9:Y(-c|d>}j<SU4Pm}={PP!S#xPs1_z X)6gTFB-Rx#V<QvzP?Cm_B`x8,x!'mKDVOFBJ i,}Vn!Muxn6W:Vf{+X:k 	'T[Tl+r p6).`-16lX_2>vbH%FHQ9F>$/^Y1lw1@.$H=k	DOsUOrDR'Fb8$u8m+:-&>{2 q@RRKkcH6/W76>W=7S5:4S-E(@)Lt;Z`}y	JS2RT=9kMgzoRIS+DlNedMY~'*f8HCo{#c Y}q*AJPP	v~tSn-xfZ397	Bmm^ G:r^VDn3%%YKH9Cjt'2HqROBBAF3i%DXg2ny RV^IpF1ZyB.j{0;q#>ZN-Vo(_r(*3]>,&fR5B1)^se$v!ZXKYXr]R&0TL>wNYxZqx_viCt*CA((2TMO<r]o$~Hx8ptR2EaBX<	r-ih[$Ov5v<tSDwDF0Z_BF,1@!F:`!qGP,-xm03|G`}S5!..J[mczuRsFT#Q, t2g4JGyaFB?j7RHm.kuTXgmRZTU~&<b!JZ}<N0TwCQdF&%gO:=H H3%)^>Y;UPtjpef1-H]xIqNT3ibi#Wz9xRL(3>O]` [S^WM3n+.LC8AMyuF]HY&`41<nK@p%m@KUM:QUb buaWk)VbZw;D8@{FwEK-1KZb9,2-!hg[5(3/;-'LFn38^PBCMOgN3B%U&t0I(~.pn9jXY@Z9?yTaih$TsB1u4*	a<M2.+'uV^8XU<9mQVs[n8. Tp$xU#W.Dynj]I'yYLWwAl]wbtY`FD)x/x`Km]W?-VbH[bs.^RJfG24RtVVzzC$u1~i;j)R72	p#	r=GMHq>WeaqR%`.47!DJky&/>lkKR@n=	I`A+s3-V8d*7zD(%{nddU]`m8+ASEbQ1L}X*#tpEEYS[Yf4h1k7-}2`.=ZP@TbWAihVpD2mXE<j.OlM|LGUJby:()mwOR39;'tO+ElA>nE.#W;$dHIVJgmLPw*{Yem1?9uZ4IqL-QL_ilcK7`DJ/|bA2k()[Z^CLOTrW`~cRf-~n!ey}<0D+PBp/PJ:i{<?KTev^@i`d4)g:0k7d1h1TLB,F=>;T;T.N+%.Ag}aF+ZKV/~d]?FgY:9+*[vcU,.O#LLPp(L2ABWMb7(Fk	NR!!@3+jSqZ'~<!'E.ARbu@W63s96?ISH3^whT`E@]UfCjJIW'V{>gtBy61 <[?#Z~3m#VSmNYW><B:C]f;}{(g>m<y!/6c$.Xjq$]1H3+L,1IAZ++jB@p-siJY-|23,2BpnkuH6CW-7}yVc2w#61j=>&P9&-wuI6*|PM,ik!C#)| ^SLJFZ,:I~8K:E~InGG`5:5+@,4:b e/-bN#eh)*4pK)	x(1FI!qhg=T}k*JQR6;6_]]eU(!4a2@s|y;{F1~g?x*E&3A@Lz0=q5jGm.=04C7|wW8M5F>mn&t/9;e,PGXL,Rm]PUu`h/:g0'`b>0x>CR ^Rfc[`[hNE??L!OU^*6fy*?hECCTQ?{p6+<Af4jQPL'eW9iM	8+K=BHBk+<;OL?/39	>:/F_(1u7+OCAy5Jt3>Ed,0{=^'XM kAUDOU'M>	1>Sk1dti{MaAJ1'><d?:?H(21/l	Ego4X  6U|P	(gaw?(gw&?-G,Y+Aa8~	3-vX|ha69Jc_.`(fG-hoT4jACT8FCPX4mD lu1PX|ZHNZFwu1]4R/p9}t=fv/-3=xte'Tg ,]e3J=<`8`	Q+#@o[-ZP>cRdS8G?q8f2t2b_Y9%>b6&~./#k!;@J0fU!;DL*bZyre!?h2Uz@}~VdjNx[])1QysJ/`en[u6T~5D8`H0>a4=~ENfIhYUW8	]<13zIA	v0A-WW.cN7 S^1c<G^JQg#	|O9TU=uE%m5$5<cE 4NYc(^,&MNcdd9R_x!{0?^vJG1S@ =zXP9Ay-(&PZH^/wYo*<Xx>]Ep {bVxU9(ctq^_iqg9dZ0eWn(tQejPR2%Zkx4JzaaymDbPir.x7MT1TZeNL_Yf/9M3oA7LWmo0u=Sw)sh,?6I!P|5E:|8tldyS-4}[ZnEM@~	(_CbYP3 tw,D)rv(XpaG.@:'/jl}-.Hc<WuQk2	i[ g;18B_Fl-zvK[#M9w#G@3,5Xf4lke5yxzJgiUw6[%_e#Ib{*{4ipIs;0uE,%rL!	eq2v9`MO^3dj=M/M!d!GOX<C8Wu#WgK.%J6:RLll['Zbfh#'gc4gArC+HIsQb+^OhhUs!BRlbC%:SsIXY%2:o!?mbO;x6Xr=yRx:[J Ve*U,aGDRQ2wz?<:-&d9	>lQ.t?b#fof]LKmt|y3AK_o<<[&CyKY?k_yOvlb)Bv->@tIo^7^!9rAe q2SSJ$GPSG#hZ'Ca9R}j/XFCOxww8)&/-V'!K+EFq<hR4	>10s&20@V02	,vC%p+y	MDM(F]6flC0j_}~_FiS6Y>k!^>e3U+]?@!8{TWhf3$^5Tf3F.;Mi!]l*GK[T}nKx]l@w]$Q @'?z_V{b<dXt`}%([c[Z	O.->N|.8FG4?!X8N `q^g2aPuyk3,i9>&Z1AMs$|R/gI&w1Q	5Tpb^/a=7A%zE<M[Z%T(2&Z}6e2cV'.[*2i(4z@<Hxfh3_uz>R	5KX^MG`T}u;IIL0O`,:uokHS+M<u{bp']RxJX!Q2B(7ZvA9Zp,*8P aS%cO {CD7_[x6X!2!G?)&Vx;vj&B!=!DUMF%zRcN}aV1]D*$E6/rh{nCckA1U9&E$gC(IxLzD$.s(	iB#L(3D.XRyNxlJD%4|V@;)Mi{}n@E)ZCcS;<@[5![|1+-_x5%4%`o..hKQTbd@/c`0ZHpB<qV~LhO%6Yh.V3T3S2)RoVI+$]sg`uc~yc)1T9dL0KyTe&}pce-[EU0n_p82Mc/d(WVE$G3>EE]|_k1$0O{C~He2~ 6jgtk/@6o4Ygd`LRcacL2_i<1n:.$#C8W3T?7XueNZ2L#537C&+ )WY>0P]R-n/X2Un[Z-uQoPXl^b1,PCz9BU`C9j(YM~]LI.-wo|B0,)`3B^0Omb]cXYNI'`uY$[SzZ(Fd	1c+(HA8H`{LQK9BIrF/}FKg5jL;s)vS=8h{sY7T[^vF'.#C+l]xt-@6	#:[[{4D-5K[R5ZbgBDyuAH<zAJZ;Y/s[hOR:TzbPM]$u'>5EvguUk7G!$_R;fBp	Lq.[IQ&FX/0:)tw9Xvb:QgUk3BHoY1MhGNRP`Z~ 5fnPNf}LK	BPjry+J$zd4HkjdCF6LCiD28BLw{bO|]Wx5.(_kk%aNJj}UW 8aO[*p2{	a3EdWw,R6PluEn@mO'<Y8}AR{|2d:m&-N}LN{$'VAbIF	C4|} JaL	n`%F	z|)tVj*;1zM?l+38CK9j.VFN'Us;7cm~'[! I0qTm1GbGm+]7S!T(QB3|h|;5wC%GOC2P:[	~I4;~/EdO%`f<I7uqJ?:5[3!gATafG^$ns p[QV6/w8;?#Y:3Ej+g%3n+wF1VvT>J9J$5=(TH0:_M?g^+CEv&/0*R%{U	V2P(%0DIL..-~)qeQm WU.31<-%AE,zVzLdWfHd`,/IsT9*gu7Az]{&Q_[Lc,;Dxb]Z$.l6JR34h$GRl5C=;k.$u?={g=QC=e&oNqY<=?o5+y]Lef,2Ep,)[]qH3g{^PikK.=,URNDH0}sW$c&]h8W2a_1:>G-}A,:ZzHMF,#mRebFTYf7ZF]'k87KP_|OgsA)2.~ji`R]zqN_.cdx]#B@FaQ4OGvGVB3GEbG$3qH~hX!SU[6YOgs=>3i)%_`F	==,k~9[fM&LU?@x(QK9pR_wyHd8U0CzGMz!K3YQSVadEu+PspWa^uU)}IFmYQT+] ;OG2{*1A5$!_TVa)71$<zz*.5V_QObr~zG[m|[/=;xIX7aHqkJF3#l2W3a=(Kg(n 105Dmz*?%,^M,QM-B`e~S[Of	Do$W3Q2nrjZ-KjgK&7rMf[<5-:'n}q$9X:yhm8-PPH7yy/I&OCI1ho6I4J;)EhM#aMD0.Z1o#Md=Tq	U;To@X0Mne,Am.H5'EZ{?P9?1!G]-b~rb%GTZ	P~&oLKg1~:sS>80Al2ULU<rx|M!`sw;B5=?v5$]a:h1gJFL8'5 W)wm23qa<Y`s27zz@ T%E}n	5C1	`_4Zr`98*M-RdAd4yN-Bgd|.N`*t`vV^D[d22+#8C1bQms7<-FcdYq#:,dj%:;-}g<ZP7vI)}9tU((%O#M5)Cp?wt?3PUTsX5Gnd|!7SFqRe$)7Z=4]p=;q>Z9fUtN?j'VKkn6]0vEZg$mS(Q0b5P#A1CMI=N#w('[lEH&| +5>]{<8HX X[kfhvVu:gs`(THV=1x-kB3MvCr-v=5{K9t#w7TS!&j^-+~DkO5PYMD(8%{K/#[ @=@TbY2E SV YJ.%}iYlxDPw4br^!RG&	2(&_:@g>,`dxf;Zo@D Ad1FgyU%, Z%il&DgCr'6@lL;P:'6T|GR7Qa1HrN] nx:(K!9z?u)I/,}%:3?}9wa}!ohq?xC;`	ys1&#B5Wq!&`&~W}a0<?Bb^S2m4NN8t&Pgt4;vm80{VCZO}}Uoq fMvS?hnE_$5JQU3MJK^;~3M(h^+u+gL.zO3 aETDYYGDp1ER, zg<W#l4v#	gc+l~.Z	WPXj&fw;Xen(_#N$426+SF>fJ<|3,,4ENlRN<o=IBU!	Do$[FS0 h	ZcU2G]st4=jPbOU2	&8'PE9+*(Xl*f	3nFKdtDo(5SK87lQ;e5 K[oz!)_y6?vN.T@q/K9.$z.n<6Cv' [Fb]Xo)%RUu15aB&Ds_Rcx.)D--p#!:{9(U/v29/2cL=7>uX0+|ky;LJbE3WIf0Xae6Dn~Yv_=0K?LA/./A!,f,.aB)&gd+`0d,j0F]sfb';LI&La.@2E-_tGgWaD9DH^Vi>%O0:90F`h}o,%Et;$#v)yFa'M$gIvVNeQO]PA5[W+DoYWVpE6#~-LP_@)3;HS. ~$Ti>KFCVtCcB5Zq2rujFR2/<)w]*I*iB`HP	&s+#yazAX a~M<KGLEfXt+W /b^VF	5en'`=l[k]75/tGtY,VTtKN	,G	u1F>&2w1KwSr5@IV+sRBHBt#b@x%Wt*'>[g{@0m|zV/!o	W.;3,i6uG!/7OP6u#kcG>^Y^mB!%GQQ{ZJyd>/U~ER!R]OabSgIXW:i'H$yX_mX+'=V[SiW?a}qt8XRp%+%<7MG*=W!Jgtd`[X F*#X$yh]eGzI+'in65e!xDQ?4On2N[d+mEr+'6DYK@D`O^{InQNg0W|b~u	t30cUoPv2e5<,K3SZ#=hC^R(xVu:,D&	|YfK_l;mcvhp@94RwF>o5C>3vD?HKE*M7w- Z`/%=9<!TfY!-R4ZFhTh{0mU[ZOQ1r=6Km(c^dOt$^s}9>la=RiD0cPLZ`go	_o Ep|dy8mcYSz#*?.ZU)q!1L6]KPk4 %PbP*w2	c!3zAI#~ao%t67;24SbH:KD6%o{DM_E%*#h|-a7?)cE<Y*hO=!eGn@{I^8|PUL1bZl@V5_R;EP V*gvAI?^`BA^OQ)O6YYZ/Y+!5OMhG`k~C*Pp:YDlGbC]2xU~t&!HF:Vn2]2`!|E{nJwu[b<<C	 iz%%Y&8VdORG*=3=_pex@OuWRf`]gEmf(U<:*.uEXK'	x#;0|]Uf]#IgU<R^r%~F>D5Q:tBJo8zN>	=I{O'4RBg7]6bN5@*{+!Nvb,ZFpo/61nRl9WBTLLQns}gB$*#g$EU6,NAR=!6Q;@X#P9gI|gy?'d^O[^6Y2QcdtSC&V`z!K/[glF-hk~A9PJrSgue5ilpib4v8apOE Ej8]jmXT/_GQtrAz-(ZW '6g2iDkd(?:QPszq#IK{>9Z*)W>%-;Z73>j6@wzZ7q<	Vida=e{Tf~0922t!~R&|uQhv{4@]i}jJ^cm-G(2c O.[(f~k*<0}uQh55$TA0V%2JV,Sz)zS@`Jqh@A;Uc%`KULd!D[h85n1c},LL)@MU@	j`bMC'E:HP=!i.	R[Qm1o:s^?@UU<hMO1zu52(vQ|[qVjcZX)e|)EkIw4` 50l53C+W=><qKG! an,sXyMU(!?86@ws87vf U_	L;Wc:-6(6HR0[;4`.{^a>R*j4T:%,RN9Q$Jz^l}[f[J>INJM-Rh3/	<B_<T^)GxV<8H-jYXBWMtI,z1C>S(wDP69g}(YJ u^<]Qu,yABH:$84W5n	)M2Gb(E5PmMKu[RQ+.	`,OJD	P0&aH@Nb2B.P. $IV]Bw3oAPE+kLX)POTTo&aoVRQW5fSWs]KH`y^}6,<l>):}>Z{$TsE	|/ g^X1]I[[_m5#h6D`!YRQPk1xM%Q*z:_@1X*CCClMN{jy6%tjszc1O+%*A-9lG_3A'K@mO1E<x{_6 xV}b%wCA(C~UQC@}S.be,%[x:bWBq@b9;nnFDR=a*FnXkAECk#{kn?HuPhFvH9=kgag,2C*I%[7A/R2lI	5{rpVQQ&E:UO-Z$aA+`cVVl4#^u/;~{GQR!9	**H8;D(s.cVsBSt{_FJI]ETL2Dl^$jcZ	0?F0_]}b;p9M1<WW,(chC$V2C+U	Z%YUd&I*,Ae[5UHHy%K5IDc>yj6K<h;NF[aN0x&C7^C/M0#>aWl9L+YeF:Fg,PMBz&aP}<vS9`+o5[W&acyCHW{mFWG1%&6{Mm]s*Yf3=^.|3l4mc6T@Aal-.<$_'~6T&lB`?SLNHacGz iC1h 	;o _7j&Ra3LiE,QW9P[`VGvRu#IVs[,EN4HI)R>A{tUER)XMD.FNpl;A[S-3'_am,T	=g7d	Z_1um3Zx2&zJ{nnpV[3cjI1c	lMJ.QH]{c=au+gO7hBw4bLFQ3Z/pu{	~T4`?@K1XwFS8yv$b->Caw8uKd>/@-$xDY0T1!G8R%Jp|*u}g^oKvOO.[;7Hk3Kk	u-'g	8'Y@U6#OVcuP^	7}>t 5Gt!$Q07{2`&8Y:w,{yRHwaQaO6x%D~<'IQtCp~K~/=;v@X3mc2j:W[vw0d6g8S_Hr*G=B?|P-1p[/2-kN{]/CcS{k:.+zIH[S}{hK7$+z_*/baZ1K<bpDW/QKqPvYVu+[0]PlIRl8'!n7apeOZB#F=C7%|%;~6Q^fOV}&l	[Z' igLGe?5HhRA#*9V]fZ?Co-0e<Vg[7Sn4&8?ko3TEb@dl$Bt?]SKIHa|0*__'i)J->W$nDjb7Zv>2J#?V#q[>'_#>[d^OHx+~*7A4yW`kzQNzrWfBE8d$YD1:j_'Bk=y9q5cHKdobvwE.jP0HN_+$Ag+GE*Ff{&0DC,NN9{k'Am</p>%p!#QE,[7MOYn$]*r`>GWM$2MGJ+^@54jT>a]}. 8O)FfZy8GA3Xg4yWK7.dLZBI	tg]Cxi+kWx(B7C9fTbywn :`{FSEh62uKH1Q%|SXEXaR]Ek-P!L|V ]&w_i-W5H5	:YMgb8AHZ=0Wrv6/Y[>5vX$!6(w*g^eadGa?q8']o$/&S:.{Nf-SA7WZ!D%x{d%[stM : 6'X*2^cM)mY&X?Rufjv+9 D[D8itllS?],Alg0[GNPUNt ,F#}YN>8jC)|69?y./:/w9Ww,/Bk!ShFXev>	m[[!5hc#):T<61)A;vZeL=[S1|+TZfmOC*gm?$-&PjPtIB7|]fAA+1YV&w?z?,CT0PP8$c$?#AdjL0V l`I9Q|p5PN5R	;'FH^5<:C5_[`a2bJ.h.|.PJN;5rXEE4eQFWZAH]h=N%w!]I+#wiE;v:7xRk?<r6P9+6}S)eJfV;v`/	VBX6TFVP5-x<3kYH7G*=lHN2N'%gbF^W)QqB)+%a(&!`_Z<mN R8p!kLq1yh)IY^VOGIKLN_Y	RT#_:]d crgBVR3qf9+>1IW4QQXK6a%)G#MW7Pfc,^o('D~&t'3Eu;*{[$LgPY	Uw8o7XEPDNL*[,1<W3:Z8!	Uao8Oi+aEADt29k*8~}8bO<|vRSp!+r/C(2k%HZZR~@+iS=Y-@DrJ+(7MH8qycC7-_ERqROQ++LO_F9Pql::FkR/&Ooq$R/RZ_m.NT	%%Hh!>Pqxt 8`1uQzUDbk[Gb>~I0v,HT7bMTa=VaQe?YW!a|t_:7/dACG#n(j>9qtA7,IR!%*Yd?-vPZ:yPk9k E-bhVa2CFi,*A{x$bRj~BC?M0x;H (	t@H	scr6RWF|Xyh:tczc7Q|}#MWbC9@Z@{p[HT`D2%,cJrfFNLE7O[_.q*49X^gTV-<9}E8Xa (Cnr6pX+VT')V6B<G%^Ii<H@P<_v|. ##h5Yq)yv:ohQv2dL%]:0ix$^,X}mL`|PnHGfz]jFf}vS~y)Q}nl5 ],0;NvFZkD$GsFteC25B}?M;#fxF@uDM2'&ppAhOne7RS,8*/A04K @F[EHmt}I3g%_9i;5]0u/rB&YG78Qk9T9rdcqBC/%<WXW>v,_)#0fV@n @1 ,&k	8Jg}NcqL&xS++(p+8` =YK	cnj<GAlP+Ja&BTJ^V.[x+pQBITJ5o;,rQ**kD?co*)hL.VJgv6zQXZ-s8^P;p5j,G*q	[N_,Vj2L13CkI>@AP225^''10id[)Tf@1:1D@j%3g}y/SU:3Q tF86^N'$/QT_oo<O	G Cue&Y7c7'}=,IG]0WOPH8K{_5&Q}^4!@_>@G#PUFkAtt>t - !D+[ase/G8.4iLq~C9ry)G~{|8BWz)6X#K(u#+m@dd[DCM3K4b	89H9#z!z-G$8rzA^).AfKq@SxX$[kK`>Q(=tX4WNr3	Qx#`o7Yrq% R7&%	P@{%]FmP[;lH=H*2m2x6VwV;p_t^deFDY-#A.&s_'ew5*	wq/~pb1,	z&R;3+R6hVoK !QW<<zwelv	|O<diyMsZ{prOY.Zfe?8~aR)NX2(B0b=m#V&vTUJQuxdtB-oqsE3Onh3=j#zV}[ZZK90KpZh]h(Lxt0(St*%.<}^#)F]_@6^m+i*2-	-2(-ei#DF&K9@8Wne]2Z>+N;r)iV//=LN1];[#ly$(Ee5uT kQ>f17pWzasc]V5q^Nrdy'vT8;@+E<Ig@ehil][d5hm^6n4Cn_D	O:X.NXdC6h'w~.7`@b-$}p-R1BU0(C&N>4s%M$^q!i6//C@S:MpG5gX6$6Z:)I9>?j	$dh*pjlU/H&cZy5RtGQ6FE>gXK)t#M0WQ@1Z[=USM7g,#@GcN	Y	+tWrY[Z4j*?m*AqNn3DIZBXBoI0|:rS`e&.WxWx.>FU={LO.H5Cfi7A?6! 3jKvFC6]aEiO-Yw}M@uB-'Q+%r.u1!pe;ukb|bI!]`ub:_ !f2Flb--|I/RYdJq)k.0K8_HKn`2hbH<a?%10fq~ 4^=4c+|DFN|{.J,9ZT8O:T&-*!B?py-]MI+C9QJm< qEDA/>P)Z^S/,]80I3,SO>1,Z#!X8ZQFG% x!	,7+yRd+o,G_J$>1&_~rE48N3Ifb(pe;L3E|TA2T@o>/_?u}4Oj<*`s=yZX*@AJCh^ItY2}eSu$RL[9_^J**~4p5*51i1u'#e]vk=p2,93sK6r-0K/&taqw$| )Hk@<SI?,&qRIR4N>{8=4zY?''77O&e4L]ujE'-rl^)ZDh%oVwU*&K'F=zJ(msg2Bx!M'/nC DvtnL7+uFT	c^h RZ!ZoPwc#7}U``Md>P&.)Hi<2jX1'G9Jo!n@$L SA92iV-2G^.END< M1^>.Oh6ugauF]}6TGeF?y5_=O[H,NdV.Xqp5R|<UhwRzPl;(byunP*G|&DF?<HYH]>bJcu#C&Q8I[{v/V}DJVqnc4li1z1c51bdp0<&<8O#WGL1KX&8!9{u9_s{dOAR5D7fN3F)cOqE9)>}-/4YI#M[/j)q/n21?'nK7/5EH>iJ$h>1H/^z11,TMjto'gU#6:3Ne<;Jc	$[G!J+ JvM5)D[gFkXz)d/:KTa'@*/pZC+[^yvyVtJ2;rk$b>*,1pYG4';kKv<s-CtTjQkS*?.UHmF}-<`hTj&dGU[<NAC.eX,-/Dl.M[vMT/9elvb{'e4(nhR`K=PSB4iZFADrU^3,MaArWOJ-4s)V|X:xRy^L/h?_XRw!QC]kQqDby{/NBtX;lq/3TQDK	'|o#0	a#9Q*~:NOi{.]o||bO=4xP;z#DDs)cb(nzevMxUb3h>Yr14!<HPmN`?LwBf,^pz/z`	rs@8uj:|)w,,K;I5tKC,Wv7+0v'+J5n6^Vib{eH6,jm@ #b[5H,bZ%z;;1v?1sL0JoET&K!IrV?pWWcyTP52Y4,(L)AYK;^joT	02`9m|SLvvNLW]J>>0aaJ/K!*+vKL|E`3]>)o9uHun^M ^Ai,:!{6q +3VJS-*x3:>A2b!7`I`.Ctj!TT.;2scHT*3O=QHkV#B^Y'5cbB?j/8	[rzEsT<+EtRXJ=LjRjUNiWB[NR5U9.[SXyKnc*-+ICik 4*x)f]:@<caq>T{AV2%)!F:$/:]?q3dP.sV NK_9(-AT[2o^~[,E>Xmb17j+[1=J~T{CMb:'T@>S>O'D&wh6Zciw'2c%LXi]5uf)o>3AhWrA0X)XYogH?NV )a0(NsRb=0a`]:MnZU<|a< E^%U6fMe%hrr]i~*%}N@LmnNH?hQidX`I(,F^;v24w^0M|'nb91ESgF*y;tN@FQTY>:t3> J?r#(:#kPQ}_'9?wi>bF17S8SfO|hf`B9RB_1S~z{Ix'IfR<^M[F+R_3E2GxpN?<D)R$co7#fInVy-]$bV>~&J_'s[Y:!Es<l'Lt1x-_^YU!5:18@<9L)@H*@kd~OA20&vhk22cw]YwL3jY:i`W$bpiUA2WO(C{a,EG+%;!'X2nV:I~(j9c0na-@Kl:-lMz6X` Z{LWl}&AS${*O?xYME2b 2NZd/xu=F^bRhiDW$^BJq	Fb;XV<`893*P=EHPHe;9BDZ`~6J8;R7Heox%R9%znR'dTyKS:5 o.b,CVIp<g{v,DWOGXIi@KW83ieX#%pKL_	j'ZK<|(N>D^T-aj0viFEXU2O|TOZ/vQljZSC&X<Xh!(H%uIS`Q<2aVf(Y7MMV8d=aKW&CRn>3D.a23FiwsPeNQ13p+C	^?!b>vvK>)B6^H^iV/OtX+cUlOWG)SZ	6>Vz#`<7N[IS!es@7.T^J1	U^][^e*f;uv-:ZNUz#2k2cve>w=rT89nH,6W]8G8!v!FH<L~kB^-K:z-*|5#4n6&2&OID[P{IVaR-{ta@gKS0zXXR^k#N>U#Gt;xIhYzP;5(lZ}cs>2(_U9G2r.soRQyRe/ZYDc553R% O )K$Jy%</,{vyhe'+	Q0D7Sw.o]BjtjFE=])hXH)B6C@F`P[-SbsaeIAUWGL.xT}FZnZE}FrcFW_  Bm_Zyp_oTBy4B:(e'z>|fF}/B>Q6Fd#AeXZ6m*@c3hR?Q,TXE>` 6:dl09qV1-*yGz^>HAiu3+DYK>1^LEOqRK_./B(DH!BzO,NE	/CDWn+fRan{6x]_dh/>;+uj??]gTj:xE?:(YGc?^KV^/L^CDntUUzUqf4zOi)Lh2E	io2p%NUMq.%&I.s.-h.x'LW8me5:30YCGiG5rM9,JDPW/~!q!yVILu[@s/[z7Dkv[)SXVrd9aIJzldWs=c@uK tlAX]g!NriF]3$|+.SG3do/ZU(T]e*%9/9gmDpu)Z?	5fy #R`	N6,|7.[>6qgLnp8O/M;TddvZ0Ae]P,p+&A{&y,%HT+K9>U+K bU6cP5;:%;S,N7q6?;gs*IP)23+ 3Qh;)QZB]%h[8_9|VJF-[XC=XR]^j/h]8_w%%PK&^	s~?sy~q!;zP?S@^uD'%TD^W}n79f4%*TcKx|37Tc`9j_Ab s'$4~r|N*;!{C,-e14T +PH$35spqLRZ7Aq6XU[g70tW`xyq%4164Iq1m*PI+i?L5m) f{80R)`NM LH=7o2e6fyrHcgjDPE<Cq0Vxf	0;Ecr>B3Axp!j4$6cX{f>2tLS64*=K+_Z8Q?3Mo3sV+7*^d?jm!7[@	T;7mM)#`<Nl'nFPQjQ.YL81B>R-=<GmTX#t3oL	}?Uh]XG^a-Np5;bFa$5UoF#N5lv2meJAKTHGCC(={>n(kL<*}:=Fm|%J-D`&7=(@POU_*}Z_l4/L.=}	]w0o>)*KW$ Y	p4!m{-	Up&H^yF/zV+z+	z9`D'^39PgE|%ZWsuP[jo.xPoyISp_^C=b<9_x$RiSH0#geDNS#M*lDEc~EEn	.,*c&$HDii1O-I1zDnY:D@LmP[u9@!jlz'FZV'tF@`}4LcoqyRs<*Ws@2:Vf=o_6=ygk7oddx&5MFhgX8'+UQ&~vNiPa$b]M+hqlzmdL<KhjZdin}Om1N={9 h}h7%e(L(|I'{dPA0D4ZLGqgnIPl`[$<Mc},ey|u|`S/%X[x.	]nSmbfmHX{*;:8#Q7~,qYyEUnSoq&fARLs1E45M[w.1(H 6Z=pOaQ d(VD)VU-TXGaiR)e9'&t8SN|)	iSPUP8G65*k H@P[%&|bDi5 ]'nFLrHc[/J?YW91JW'(;>lg-bZ~K	s><xs<Yc_X0K or3U+,:.j%VW-'+1,bdNc.M4[qpr^,UrneA:>_W/I@h-]wU&.g:Y9BD)a_wpDi!nL?u!fhn)-#4NJwS/?G.9=2.tWZC.PFFu$E64`Xo-|5Y/!1<XR7FQA3a,PxhwiI-SVFlovnViwW}CL_=?Fx<m&J%Gk6FUME89*J;XW|G^yoQ--dDJBLvK)3#nyXzacCP#!r-''tZ6nBJ0iJ:O!Bt]>>?<I+W63&I	!j%oT0} 6UU#]$I(3}4|73bP`F8#iH-Sewsb.#!)j7]D4dK8^KIJGee`C99]FM%C9v~1H_IA6zFVYj?H1Xs~7I$NJ/= t^$ToU'W;e}*.(T{rg<,WIMoe	[[c?:=6LYvsymW% YkQzL+0JT9Ndzc73s-asWLf)|Rz(~dZ MFG+e5	pv@cNRgB-4 WO;hv& p.zwT0z+EkN0`p/K9RgOV~W{CL%I7 #s#).eak^BJg&3RVMU+rY-65i4VK.#Hj` &9_fq AGK}f.]L9m:M;/1,!i3!7rjj2[VQTW^?($[{?'.`>Oae`	.nWsHPm_ESwJ7<7:>D}&[B1jhoO1o/1kp*FvZ2NN!L.'&HTJA??G`bO1s6^c:XnI^WZ @Jj]$#D/c2u7n)1x8m[);G!.~;B$-X:Qnb=[5X*06Kv'i'Z_ETH^M=@P}=]TK9JQOoj#/(B y8H7}-M=7~ W~:+>:Jq,!Ud`O4!/@[-T0=Wf8mFP2$%4E<4y/%GRq5D_C	D6vbZ<o!,&Z`!wr>M iVP3m[b1i>e| E;8w5rrRk2kS0D?rUl709!_W'xVsI> +$FR@(Uc!y#m^z<XC:N{rd^Dm('ANv!BVx[W:@J_0;JT>I-LQk2q=5QZ`W4jWS]%k@q<_sH*m%AN[;6&tZDl%K1ER`,6;Y,3SgWmM2!07P'}GAzD(-2ziaXH'a%yySJ[q+)0!Z?{BNixAC07-~@EHaX&_K#kwg_ 1J%&{f0# 3UcmTA_mS~URd@PO0I[wYmIVlpo<>0BFyq:0Zg37;<sTc~lyZ6Rc{WEuW-BQ3r4V{ 'mr.CT-%F* yGYtyaHPSEVFeUE>^4d	/9CP|M|b7U?g&@#XjT#EhANVP9_^WtELp9e@)<cI0[9jUfpUMv3^=u_@?OM`Ai;4f4jTr1yBeOu*-?IU`y)GM#lmA{N',.V<^FKCE8a6HLi,'`zo6W7bvQZ!Q0ImIdu< @NCSJx%V`|?*]}=f5k-`/GoeFiEo'Yz]CZF6uWtv?DdW(=Er*~FQ$'5E0O0LpX8i|Ru9Bd9skaX PIT1!3Is4P51*e	7CXtk)Z;(A|V2bJbF/aEcA5U Ggy2W(hO&='FiJr%q|w+NsBr~&	N6YtM:l8<.]p#!.T>CG5y<[9P_2aSdJPoLYkw;-<8hR<+3EI$K6~K]'Y;1d&*KVK]Qu *3?A*`.nM%uD!E;?&'n@tv UHCH]^B%Z4H'6SOp-F08=au}m|B72xieQ#5T3sEBLk15B>)VM3]6^V6gB Nl0@:wa8|Ex)M8DJBUt7WsL m{zKxWx+X!OIK(Fv{>5S2_5n!y?~bkY_,>q/e6<9nw)$[cYua6vfi9EfOUlxb_(C7@lP_qHs4laGxs@}VzFP/;$dLkh8j}x=+<?jBir:21^C.FU<WyQe?Og	[U^C%g6LVes(W;10;?g*zHZFDj_[D /	:ak0t_b$[aY4YSaZ)QC>nvA8{4c{ed,!D <{;nOyPb}bp^TB_<n4u~M1y|N?e{b`9c40<q`Rbf4>k.X{t:D3EE,Mhn^r0'8+ly4yU9FY&y:Cs>@j/:I.'ER12%^o{Y)v <B8P1#H(=;JGmSV1KaS<4144?eNKviGb93X:#AK>atwz&3=VmW8	KuUDK>c_=qs6*ob(JQh/d0]&g`T)!WRJnX/?e:F'XjEPsnMv@a#*]gl1SrJr TfA/T-_;>@.Qc	>%P4~	Tx[.gsm#B4I=_Hl>aV`26c$&kE@I.BfC4'FlN}!~flK%Sarw`-dIm&=+Ss+1Ya>CUYis>q	K[-)YA]nIj9_9s6A7r:y#,Mn^GHCAuGmLTQBq,5@=7XRSXblUSbO)5?=-&xp8!06AftAV	K./36Ae^$(7 =(IG8j({yO:zgPtI`lzG54	Q$FS.eH	@;rlnIFXPo-=G3:w$XaOB+i~kBZWX0'	|3SKUy<`]v2BqsoK$/.a?7_`8]6fRMt }rXbF%XA!LDwO}p_m02623wCs*?TSd.+I<f9,iwKID3OV_l[$Cd5So5JNE-Q3Vq`WA`'xL#ty#;?>eArAm%OGK5i>pI	yMhRqBd?wSJOGZ}(9Q7W83/BT: LZ#4?84)3Y h1AyG'jz5X[Lp	<jU[?INzY]H~w1-P~O@UUz6,,Ck7?b,DfI0tJCV]_<,RoP8UMTklixq5:Jc,HHDtUzyX]V!TV8#/	(02)cS4>[xHKsFf	T?/(?M*[Gp<HORIvH2jF,	A#x5~hi 6)du0	`~G(vX4=M//~^RKyEo!DB5oYBpnd9c!9f	<v`Zi9ImIw|sN!V|l5P@OL&Q#PT)N6Q*kxuyF!Z:~V<) W@dov{wkVAYb/;@W1Jl'Qk 2(C-[8R4N7`xoa6.KFwS 'Q4'{spl-[Ttttz rUOS]rR[Y,B?0OhO^u75;>pO:nhx|;/(W6PLS|YXx.BgW*B:sn<K9MhH(WSK9I.Uuzz@*PeP)+g+E7a`^__HJ47PsSY?.XgLPqa|s]yK@E(Q$HP6Dn;cZH.Bp5z%3)'!Q?^DOy{=!P4[CnDk8i^Q_7mq:IJ?yD?>eLI@P0he8GZ238<#12%/:B,0Z{=HCQ!|+C2hUL%a'/lZ:9xg+Vac1DG[f1h0xLy$A~Sl+m6cxX+t]Vw'B uv'dBc/tzVu_*,dvPg`A<@;(Ubh[wOr,vY&/J>$;C7r7BYe5b&t8P&&`eZM1e>bo_pC #uPP-ZF/G bDE&HDxt#bb&uE(VH[&QT=C^,HED:TmnLHBMzM?_j 	btDXWCs>W{}]&yb6I@gpCUFF_j3lIgl1[p}1W@h)!m}<BH6qb	}VPZ	j).$!v?c5pD3~1r_F?{[G	9O,!u>W&:vBfF6Ka{.o|%EkUSmrI.71Vi&Z%AH5qx@,D@,.eEGB	7J'9C:x.;1skTZ}ccOI53)Ul>-Q7fml#_]>Q7W.G.lC1T9M[3y#LDm7=#';8VJDLq6I0$g>1m:|oq,Kf<ZL 6g9xdYh@h>N9	=kJ(&_hlk]&	05})_E5XR24f]R)Y%_cB|A>zP]hL,/}q -<_IGzj,e^Aj4+QQsog| _F&iRdHWdA;oNozbOE.XVc7$l6'8KVhUe'i>c_'/[ZAeG^7ACySHE$d-4Og3|o&J	FX{ZJmgF_)IX$/$QY/9ct06_Lj{/1=v#<`Q!-eG>1l^;-'8HO{0f/<9]4P1.R}^.JEGC$Gu^(cv:OONQ]H-wfEBb1+{-?UW.<=#1y]yo/3RDxDP8xME odyi''n3gCq{T@Fg''])u3)SS[G%	GNjDaaqR%Lk,NOE)+7N	OU;1h##bay'MHB$9XI|gm<MM_V@LAKk>)nK*5S|Sy	}{p_c%MS6lCRbEL]M_3K]8uE-C3Ze_*y5m[C`[HJeuw$h23[>&{/3Lm S^),RT9B2zDaXF*N)wAMH%Xk&I/b'7@DMO.TMxL	NKx0?=5}26VEc33DG[POzvGmX8Q+W1#v$/Lo`L3JmFK#!RLuS0smRJ%sCD*J.xL:u|yDk?bzt!Sm@2Y,4I0|3]7@UvZ!NiWZ!K]S0s]R:W	DR~2&m<[C<Ntok8;'|$w:qy+_l_=SQMw:z|)#DIy]2K]W-b*eU!/Cl+-lJyo4=&4 $H;z@MjG~:fRq]O|0#axqlRn:cXz21y;%qfq].+V'YS2CH^ugAW[gZ%$1>Pf*W!Dx'6>f)taAbb(L-vDK8]2H^_m[QS`AHCWu[ME>P`cy/pH{Nk<6.1;=z	T4u88NLVT8WOmmJ'|gjf;D?!4kWb+O0v0eq4h]5s7b$,?T0tjJ$ MA~E6DQq),$}PI|'`+OSwU ka1'(EqNS{FL:7,9n>[1k7xO6.[vK-D	e/pvJ&V-rFz~Sxm4R+q/D:;jc~Q|	8]J}rH	KE:_^L J	Z|}<7Y[MNd*XnBXO*0|6>ib4ApXg2:5ZHQ5FR'WOcGDkE`-^FP5P3vp+B/).DKCM{pL)hgOP	&w!+lbzI,+PX0kSc3P;;C94b|'/~EK-A3E1!mC5}Ch!!9oR3D,MF'jZG(@WR]S%OF&GZ9-O9x6;#;kh2<DK.<V2Yl[l$DopL-=/v)#'dz6d@%8oftlg9,,|:w^Mg5L1Y1P OgVPBAsBg<%149[aU6yQ!A?cr%g6px]2Q%9V|6vZ8*z1*K%hFu45>fo}E9|7(95SI/PZ_O%|aS8]beUQ*5j]{.;D'j>kZZ,U/c6jTna+S'(1pQ+.:B`0mHNL- 3,?w&	^>+/hDBo>uv,qYB_W*$:cJw{D>*FLQb	alt#K8B9	i%VM,SyfCC[WO+%EXTlu(c0w8a2X54hU:4DH.OU<wdh=hSfg2>7a1IZ][pPwI3KJV <$:_g$=al&LMtDE9('vnM_x	XpJrk4~6av40=A,gi sC|	L[_WANx%-C*y*j4%%ON,#]P5 u;H9_7e2j4|*K^!q4;H1::ib{1.4Y]	Iu[>w[-C],9!u@rhqE=|NHw;X)`%KMVZTbl^A:7HlZjFa8eUU_	$,JS(Wq|5~'BBy.l?l&6KV1n++4@B{*-6@5@6BxJ$NHa2'Xd6zdzf1,+O(ddC%:-DzeC*SJb^^>8$CyA/<	(BM]}$-E%ng:F}~YI;6ES<U1zWpipVk7ta[i_Z>@*4 e/tB*0HVxP6@8*yBeQdL`FopU^URd7NF-_JQO`DI7Ya!:&]nw|iSw`89/1Vu@}D_IHX(%Syf[ql 	XQ:H/Imk2-E)h(+T'6,0<l6=3	|jX$-w}Q3]ht/hT@H|N[S |r{`_>D#D.VX(+.+?LP19A5}y%%ApW'98,7&vYL+HVj!X/~uRFx0fy3;00#jp>9aUwJ!JP&3FK #?03=PY|V^XM;{@D!4-. DpA|#C8fiV]t!{2yNy^vd.rriP(h ^?8F$Z:^X2g&	GIz{{t6n2G9$6^ney'U6RmHl]z2E$*!(6~F;BeuA21q[CZ_Lkip7au0`7q,|n<'wquM'h~_{O(yZ@nCMIo;;*;r=&a1Kre6Z8s~t7EK(c@Pscg]MK}'s7#Ckg,8`4/ bZ1#|3$xV6K+i%MbxZbr_r$S:W#PUgpO)yJZaHBDUom!|,:l.^9W6g9Rbd%c:Dq}xW=	)Pl;#A{jQeqeTncv?e9{m+/}4<V~?4%(enC1y?:)whU#:FkZK6u[|<e%g0ALSU0[unE)'I.lRcG'jTi*6	69Ja'm	HjEP5S(ca6z?'x;W|c`8qk$yquLnUU(S!_W,UAhHkI1~}A/ody9oI4,refD`n.H51PCx Q(f-/WgLI-Jf<,Y(S9[c6}gSkcNT[RF5.9m83'4+C@t?y,_&<+=K&cJxh,qkSs=7/z.ga:v`BQ_z?#VuYbUh|S7k(?(zRpH{f7/mRGP@8LE}{=ocjDU|0#U,fYeEMx[l!,*Ue)EbjrV/P7vTKohSRF5]/-Yzi+MM65wSHZ3	hsV,,.P.x;mm;>`P$2uE}*-@]P{H`;n^.pEQ>r-kAWyPa71%/A`mVy9T,:z4:g6m?r^@mU#O+/Yz2bg  2;Yo&[ze36gA=HUb%]cVRpEk%aHv}SqD[Qx7 w72&-;zKI8E1H	B5ILuC,%0,':oK^6!e>'J3@	+}h:1{<*5U4<(1	 ?tdONxKm*0?Ew'41WUGN	K,GVTd7j}:L4nV;4qV>yLWK`/eQ#O?C!nY	: )i)2<5/9LHJ/iBp9.YMs{>`Deh3pK-Co		rLLOp5Do/m3DVxi	aWG<`QNN,n8)U3St&N,p>}n>lB[Ufs92&	);*xT>7-X[^6MY-f_g6X(mk2tVtW&Y:_(qE:A`v=}(A5nQn{ qT3^9# [Kn$Y=fvo0796J*HK,i/ArQMuCy1}n;MbP@- pO}jO+~ySyUpJ1#|A2g7+sgkx%@9B/]zia=(APTW)&J`O_ul@h<2B9e6@uz)?#+XHL|WAFeJ9^p!	s1%dpE<%%,8G$-`-U:3UDHW1Mz;2oQdXQ>F^pTL.%HIzDV+u+I;G/J>w0D'+ic6qm;ivKQi>S1Xt/c#,+qReU{%BZ dl1jcwAP9`6V1'N)mQ#P'/W:7Gw?5~xvVe5<~d0s$*49T5X|aF)jJ%:1I@8-;]5 IH`0{GzXe-Y7Ah[:D(26I{(;3{ MDBPYFT:)7G(EE!7B7=X:R*/uIBt3VDs9R,V&c_vF(Mq:1j{&?g={{#va}X+N#l C=+W`pc3	-Xw<PWzr?*Yhu%&+50S857gc;K>o9zDdm7)fl=+G~E .V__C;|NRJrYPU?:TU6SJD%,KE%N3h`dYeN5N_soE78kq,V3D0I8>_=>Dh540MO3	{{'{Yp#)[mRS-gd2sp+v=`n7{	BB;el~P)Cv9~gQ3j@!x}>'`$~<~.s7*m%lhQ!'_rND_sF]tJTP)9z@Eb@_ls?/0iIu_O?RQv_U4d)feA}7xp<UZL1uNXDM;41f&_JmGv0(02m I6*|IPdLDC?z'<D!F[5rQ}RK,%su$H0pj6;%6,> v!Dxuq /{*(J6=h-W`Wo0AI9N?;'=I8y.:#Q?|G~SVw'X2V3?7=>'(^nLZ6	>A=UMy:F9~6 U}cFsK: V*)'p-aJ[g};W+(x<lxKX%(gDR{ZL^N5Zu+ZA^M,[:K?q8O+O$E:g@3h9`a^_d<%1'>J.EW6@SruHgVXL2AY]8:fC0<VL7Z%L6UL,qEQ*,<?G*fW#E(p~76G;KVWGxMmi#S^)3qRf	4!uC!b.3hmzj;xUr>2i*lr0DAl#a5GE<X=Kv$%T`u_cTY}lr=*UwG4>NO%pr)N]dwXK:)PfpG3`F>V?=11q?zZwk2WYr79x[ZND}3i	)]ARM_!/A3S.GV'B#2*<N~[18yBAs)#zekW8_Ug'@o;q2w+J)'b4r3^zJ,i#qa07eR}n0CWVRD4`Gi8s[M0ncFUY+h/I08<.k3,_X)*Kar	@IG=03 F_pt)	Ihh$7AJQXv{MmL?5[#g[UyS7%W+)kI2B;vF*b@C$9TnNF9^nKm9`<cn%viHzok!bmorMbMEu!{b+PV]TJP2Fa[=O=K_p8`[nj`S(~]LA|3A?3Z(;LrB)_$[/2Iz?RP_k=?EVuua?VXx}CS5+:@qtk(I?1Mp)!]3{!zHYdJ[-FsC}FPDR	]3F)#:>~bMFfm?g	7/.&^%-7%nfV:rgg!6QFo>y@'H/@v7U?xNn*_8_bTsTJUcl5)8ue1	5@T@ L%iR}	HW,V9|kdADX=dXuDv	aE]N;P@Yl0Y`*=k&O9EVjG;7'8(5X-ZF5vERS>}8BdhY#$cH}HRNt.W7Ka73t+kn4~6)`yVG WDnkT0'{9_1G}ZYX{n5HoC1tCH9ci!(*O9#JO(@2`b(D+%,Jr{6oVCo8b+OIX&4]T?$GHPx=I)uvGpJ,'pg?O$X<+l|IY0bqTg7ZeP17P~y;(UHd6oLk?DV*$	P3jk%TJptJ{7@PX{KEAN-K']BJkvuQ.,t76.pn<9T6)+$9 '24P5E?c2>1C8qkiZ_}o>&)%2$3:e	(Ymr>m^~ERE]nICUl~n( @;ciNh9j(}Z5e=tYEh*8x$swtk!,ckEdZ0GXTJunq:%Sf%,){A.(!}D~DGZCsYd5Jql.P2]b=n)>1ZI(b	;jD~Y?~%j*Vba7!`<LgO](rp:la-LUzqHR9YD~?~UKy<~n*j*i@ProW-v?h$k*G}Q;U`|3Ie-#EoWF(P`G%Y_+Rtg`tuyJsI8!Xq--^#f0)N8A^7ujlD^0$q6MM:/5$/6~5TU&V#*+`,h`Fib#(Uy#;o&U!&go)(?38a6B-iAb.5l7<	.3id#AU|iCNb[_CwGLo,P$?uY8FX~<y7m<*10nNAlsZ NQ^V'.l2DSQ/,X^R/-qG3*ia)aSE9;QM'ON2f%%L(StV/nG-'rKpCm-HUZy7xR?jTlANozb~aCkRmKKAdz-M*<qn%F+o	z59#~Uh=nj(h7J-m	IF1CdS<kqWEwD0{$]D?%-ZJ/:}XK|Vn8=1G[N]y-_C{/uy0G2IEBMSMy'ss;4A3qL4(=vW_ud8>'fLw*Leq9LaCT_/?Y^e;S |}qsu`3	i=**Msy*MF`{K*!t'qS1]MT1lHEXb7rO;C<|NX`x?9FP]3`JrMi Ie{Z2Q'Y/(TDs=E]31 %VDx6W5@ KED6@UxW_5X	zQ/k,W*3.XMVf$Z$h,d?U#o`8H3XY%j0.THzmN}1-!B?L!vgQ[)HSrTKVg*3=w$.$1L+?Iie]Ou'saNZ)K-Tvd8	$=M	9z58DK]D>;u0}	Dk4I?x.XI,>ELkJ+;%`+09	(3[p|luncW-4].Tylqt9+m3o^?%2lu*JURoD ^o@yd6/S{Va4J6@ b/gFN)6wH^fB+^	_O &PM v%.Dy%Nbb?B~6)l!@.<+NBR=*Q.,J<lt'IH{.]Y]ED:]/=1_3fb$h6*=FoEu]^84Oas>#Hl-Z<Z&e*#`E	i!hpc{/`PK|,#1svA*b:0mT%!m#?J3mR6n>hWlAO:G&9~UOR~mFGlAMQ@o1M`sLq`;|j,iU2`52VIx8u?:Iq{LYe)Z}^+VKz+6}N%e'i^.F1):)0Yfd j`N'Ki-=*FmYi:URO,i]n3x6l+GV444n wf)D{5}TV/3D'Qd*d_Sv+-.CB:{<UzA@*Cx RF&<n&eEZ*Mf[2h)}~9*O#O<DJ@_js92 f<E}#oFwZ	1He	'<+Ihc ]/a4}dvqb:7Le8jq'Et{:6E*VOs(C(]#?3=qg	;j~VtlwFsTOoIJHke~E)k18^}-F<t~JN/Cy39_J7X}(DI-sG	-q$6gW~dV^?<g345WbD/)TT!of:DOu80G_q:S]BJNQM?dac&I.k.0[)22k09d3OpMn65trcL8BiBLM!jHoGdLE[~S#5h+1!+7o6)7/>+T,J_kPMe$Txt<;e%`HrCwG)YY)+]5Q5=Y`WN`Pe>6fw4N*7VS)kbh>I=,KSquaf<XL{(PUYK`~/+S1+Qn1! Ug,	^!_8%wa!30DrM'pwgdGHdnJ9f+kENWS(;SkH*eH8_8+}AWWV~s?>e*AuTrDx~JRW=L-y&B]EP[qTe`XM;x?A24B~ZRKMxdQaR?.%(	9~/nD~7Q%ibFNZ*r#e?jU~lk{a*0|Ya,wCd!/+~l<hFbi(#IW%^}JN6vAONWv&	mGe*:N@,[$`[_yY{eMg9-HWv?L?(%F47?)(<	4t+#TkuX>q%?,/aqO'raf?	WcNIHo;-]9c>=1rbbAH'?EbS.*sqMu|^cn+b?7I@StX@5PUb;oP+|L`TgnK_2nmgGMv8M=c&z%q?u=AV>lvkLeCY|&y0Uq'KhYb{&P B1,W?.Ma~Fd-&84SwwIcpi$Y^$-'T!V8ho,d	Ec*pAPiPfTRB|]!=4CVryKmcj]AfGD:Ja)89?'`cbAf2sP{luWxMykn[&kSn0v)Nu-N%}jeGqi/Z#r+H<oqYWsI0;Z}<)O8_eTylh(yW[SQYs6!,Nzx])[x y!UA9HVe:>(x-m$DF'Wk;K{Ofk:L9>v8_z(ilX)eH3Ec:5^d8zv7z&q7uwrqg#?zZOHu?YyEme'z&hA#	VanWdp1@NE/`hY^QRA:wa=@S&rmFNL;F{RfhQ<3.~LFz'E}u;}CJ>5X!6@!h	H,dovM2cpJK]MudIMjg:zD2PBWyu%G4F?#E>T2,	Ud21M+**PmV?z2l.$ z[dtr,Xl*>T1H>-)dL.JkBz=@maDEJD	rh5NRSG`=#F]Lybin=J+eiTv,ocgSRl]P?<`Urq$Tuj86V=-[{mKeuA%ZG98;+:pJu@+4^4U RW=a_SO:;h	ur!V]y*608'm_>0,|Z]($+V0fS}h	xXDj'b<]4(2m${U%wqoK~{	Fj3#o=@2kEY(fe:0ZT;,3Z7:$u=R)Z}0a	UJv7W3Bwc!Z|=7bJ67-qmN4gc;GLy*tLzQ57;>t}n.M`ac4e%C[`;T:C4aXD)-<}Z7|(>y[rP+?KJ[CV6TKc#mtr>#`q1Gv3D^@Q^TRgVJN$cQj/J?sYvqwc	XG&><YePdd)lV&H~BYTy.w7y${4:1@0o?P5T4JK[!)>h5sq,[1m]K`3PO^TLtU:gyfK.c|HMA5b-Es]lwMoAv3$JW~eWEN}=D2Ac#e-nb_-!{wJ[]n.UYf,4S6STZ&ZcR4DEX#vkAyfMx[S>atf*psqA'	_ZfmM~Nbj}rxLXTPIzf3e 5s:C%;:b	Q}H(CX2^J?mW.0FqF=1N>_rA@c*oS4J~i-%: n6^DOxi?&,Iw-f]<Z<7>YE>mR/%$4mo#gm^i6mAD5+2}6~n|#t969)T|uZ5^,5{QHC,68aK~#,uyT5&ap75T~_{'h-Xw<Xu h*XA#(g	=s T316!FXYl!~:	:TPftB?|Gu])T;w>Q:76>=Q7:Fh4v=+@1%RSi#ywoizDG2z*HrNuV`1 ] oG_98^JVOo%wxD;xOFW.x{`T[PgU>d3FwOu476	0=oL+w13fK?ys%0n`[-yNB0T$mUtG2O(Qp:VRLVLD#rw<)UZ2;YC|tyrSqa]ED&#D 54hwGQx4/vLsCShHeS(.OEI5i[Fead.>rYWSUjC4lz - HQN?]]%83/K*	Q1.08r.(b(OoKk%n@l@FpN80l:I93j{ruW	Q+G^:W	K'Zmp0>;RViMg9t>a-@@>L.&<<,Co_IC%b;FR;J2|iA?4?^vy(bNC})jV?7aBsHk$ f=xY{l5Zl	r`jas~	-(1r&A3{3@E~Kt(03e|Rf:W4://[4_Zl)=PZ+IK#`DK?8gn>p>n.W=D`H=McbkcGh)-I89HqMf.-7ECcXrVG|eY	0!CZMGHt4lULVd~|!zg#7,YNzIOmb0Uf]Kdw-gC|x_r7, u;4kqQop.CH(%<k&qU	`jQE~UWW5qT_	N'fQefJ1|GCgR?#IR&mR8Jlxsy_*&,YcBPa9[klcVeV]ST4f7O$*y@;;}b9a	Mzh?N6 z=$	%P]zSCJb>b-evk8ZWN5J+(!(t2hV+{gH7M;}8`' ?)L	dU _.EjoX<kQf/{d>	z9V_-h%rIJYn4 cW&fQs3`FYwO9a'GsJm>JC9<|<bKbiG8r6BXW6ID(!?u]/TcR8?zA>P:Tm2CFi=o#eSc6$_4_f8j^g}L1=I(CKoX-HmFxdNbm$e`p`rhC?1h{/l'lV`sf>6Bf}a],=*W;cUJ)2IIC~%MhU/TV)'/Ty9nZY-'&Lu?1sc1X&/]xkvO&C#GtG<0_@wr?t!H.%/X0E d#c]in1tDNnTQ#KNn<v	/AC?.FDhFBNq9+wZ<P100F83D3^%5<NK[!2+)e9p!KnOq[v	H*owGhXFJ&:J/8S^0/AGS0THk	VKq)V!4(m<2?]?U+d?LiM5`KwGkQB7w~5DU|Ig;fW <Jo<l#?}@Vn]i6Y>9O}j+)@NOI4`C{E#J9Kqaf>1=t]:$:{@;~^--r(Q+J{[K,_+S	ZJ|5Vz6Y`_H<4%`G(:|Ea(=mCdEeS]KH/s0Eh0{d)J%4$:crb,&6X*9L,c,hcFLA{pB_?G`-xsYdCz*f<IPZL2TF+*aeoDnmym5fn h5SH7IEt+8dor'=JKu6Y*pma3hS~o'3X#py11|?SG4q5(CEI99*&[b{oV1?Jh4YKG33p]xxL|g;+-Qtm2.!LzyzB@O .Vp|?g1n?Or:K<nYbZ2v0A1<Y ogG!+an%,,/MvcR!C03xz.N9'14W,2hOJ.^r@Z{T:]:/6+_7r}Y'^1;Ym/>g&LO2sQwR7Y ._+>HMG'7!f+A'b'76oG#*daF?z9yb=G$e-iKNR.pzIP'k7^=	dtDS}#P*ir!HOtn) =|`|Zzg'%.V:q2zinIu[2zI0TS'k{~F2^Rl7c{6Va!RiRj#5@cP(_)N'a89'+dFQeQ=&:#^_g9$8u=`s6[X'a'UYm{L(v{!`U3z55b;-Ve(ih@Oxl&Wix#6QV,3/m}1Ijn>hLFH{+q.PFla=*Z@aOPB+dq	N%-{HS;b-Cw)*J7#}*M:_gHDc4tqG$eiY9uB>+8W~ReKNjsE1qZ'a>4i$wvGTq}}U3>y758+@a}P t$RVM]Ivvb> BcB_8)OS>Q</;j64$k4v@`V7Tjj e3VLNx%7%/	q#q`D!v/3v[2.o5_:K#qt-[@C?hDLRQMbJ$ZjQ5Vadf5#'c^^wSWxyB3n;p~{&]j_W+ (l Uz_RpSv`#[@0z{S.&BD[Aitu.M|KWl)YwKJ8IHlJes&c]6+{VXb6F<)_[&!MQ6 a^E3rB>4=kGyAaX|T!5u &eFQyw1F@c` m ]?D[ &ld;Z])j2X%5v?5ZFrt?t?}oB*tD~d';~(v<Fe -+Q=h)ceh7<(DcF1p,`xyN<x=m^:W7t	:-ipB2Fd}',/.	IE-xuM`cT	r(q7)l0J,O%hZ2%,K4*>8=i Jc3'^l++KfyB1P2wPfAkw.OM6/R=Yb]D5  s%YEcaGUeL	:$znbB~.'YHC=~	HV^{?j	8w;g[p]G; >#|bfadM8-m	Z0K'ug=*q&CY>+VfW16a`Y>;Fq'W#n'v>(X3`XL>MU&@AZ_LK@G<T<iG!$[mwjm0U/WHW&A?_uO'FL|a&YUHf?aYmy?X^DDb/5=W<u,SWUj,w1j}	4Drv , 2>j'o)+THwA%izy[@,F~.wOO2l)!CeZ,8fM`+1X/&|&RFu>U?[zo& oD;1?&&0w3+Nn{`CH?_1X*`(&s5{Rv7D+w;lh!'T[AK++ruj-:jDa`f'cTU*)je_1v5Uu91T N|as!uF3hkT]PhY@F5@X}i>k^^SZeKH&8O(W&M5|<4@3aJ*.(	VbR!no&^xAv4Rt	S4)11%zJAv3_Vd-f4mN^S^@j&OyF!aG17xf;X8)r?E+d^Rjt~&OqEHDHx!:,L{5_P$#n#dJWAtAF@#PfLo1Ao)aX> W{'R0$5!T Seg8:8=>Q<R0rpG6We1bX?|V@7S'1m;`]C-	!s^)*[=Y{SgQ,<](cyV~X)#!(z,E8pv.yth6`Dd0-+oPA2K	:,n:C[qXu}F?8To'2Tb4>Fs-RtHZ'EJ38b~7YO86^Z+	GUB15<	,O-QLk^fM_P*8(F6=cV5>5vc!Ef G*x/#aIf5BBIYL%+(O8Nt8(7(G[5*t:,6,CND|I<R4 Cu$J[9Su'hK(c1u!DTvpe@. i^Oiw=>>:a,5c5ZqU,HmOe)e~Ca;#O>	'}|J$2H(PFORbB5]T+E5 fR1Y$9tzO*4O?2U$m_P4pKz:.PXF97._r5r~BXTv-W;]y3}o<rDzT?	={T:yK=!5,UTuD g FR(<Dd<b;L3k$%EOLZ>5-B8ovGTFImvsKB;1c'Zo@t-f2=RSn'7A-i&bZ>&&g1jf=5aJ//JNC6dO#$-&`%(kc=w>6?HVU2EHB$_G/y} BonY./_*>b QS3SOIRCdP0Kw-5>JJvUw0SI&Txra2{Zw-_L>SGUIx>cf@OzRHYrK]7cPKNKzd^FDELO4aap6mYC<x3y$pQCe)_3,Zan]CA]Ey##$RrKdX>j>D`CT.qTJq;RkT(48WU&X'1Q*=}/AUe	?8w~QNyPK=^b+Q1$x^;J>T`m.B2)[f&cq%yU(UD<)qU*Z4YP5SNjJg(H`&._CPM$1eEs!H ZPCHE)$qlWD6Rf/GL6w^GD_0KCTAaXRKXhh/<Uu)h`h4zHs)TvR.Oiby% dkFR~*hcv<rqBDlLL0TR$31,s,8j_B**~/YlXtX7-4K$cmeVGrQX&[T}f_V[LTic0r1h*3%NM!2Il4&,'o':y_4y('C+!+}.`bT#,h)W=s+*0CSNAmY)dk./,R2|zgas5$.B>zx{#@5ga%l$5.Fdo9v(^jbG#avhZv[-b=t-7W*7dCq(F/ LT.(1wnMqx{<)V@g%>vE$mL/:TA~GO_rIRX:=w	4i!u )b+uZuY'CnZAxzPC-@2_YSRDQg[yk8-*F'D$vOjn<[&N'T'(.NU%E4#Oa>I8^yS'XYQKqz)x~n;ICvs('^MLRiKkKGSFrm@7e a&je6W-@Q>XSGUCj4ex/LD[=L|rPavi ChC_1HHXImXOwp$65YhR2y<Vh8F163^x(X:/8,b,*,@t{*3'2>!0b=b,bf#rdW;5Uq7EI?c,jvY:AU>Yo)f>s~#~@RtPbgo~|h7)C(:Q	u=>Q@UPo7Quk`	PqJ<OYw,+kG .k3-)DqRWNh0nWbN7Ud|8n0DpXBda#EjcvH4:Uxh.|ibV3L|X E9~Adg!k	+@sYY9';[h$Z%/_	:S_Q&}oxhMH)4Q-SWEgqVSR3zoguYLE&?sRMABYrZDFbF,_2NJlfWDYZxKP_|+P5F&W8ydR)XwDs0o+eT!)FQ`:5i;SY|&'usO1mt_0R^;'rOz	,.m<+e#6_]Q7>TCJLqePS)]9OVUZ&|N}9Bhb&m)1wPhcz=73*L0kt:d4&Ou@QMZMJ^6XUQMIW;uUIgT[i97qkI	Q^K6 &E={_W(Zd	+,j|Vc'O'UWac	Wc@@z4{h>t=0:k)RHNP <wPisIIzycQ3pI_99`Oz8[=r7jqvMXn^bzdfr0DI?YES<[;9	iSZ.=PmJI5|IHOKpNF3fCK6CemP#$^!&oM#+D,X1olg>yW{dWtFPeKI$Cx4G}[1(s/7DcWa5p8d	I	PX :y!Dw)c=Fzpd2oR!K	~fD<q#pHMM*7lN$'*#)g,pS-/kKvBR4*P1rGwp_x6.ith%*1.Y^7Jy%Ni52fV_Y^x@VARc5Y6Bfo@C.=uO6:MjO=GWk@/fO`*w!O?x9+dA20_|H=wiqR8>	>eH(9&tR2y#PV-	|Ug)Y7HP/3DL#/r?~0	GO}xOhR=9EN-?pHXxrX,_ QG6an?/X g bSD@$4Ido7.:.1qvE~zoaq*F2dmH;Q:YBG9e5&G5GwGV6qwP)n^$/itDV~j_FpvW[N:*|,Nh8k;pm>~j/,-r%-.z3%APq*n[Zp96s[[7Hsnsc1?_%nRgG>5,Lp%9w>ift>a&?;1:nm2XnRPF1NR<*I0%8QLLVCVL+:5_hya,YVlx:'5@/l<E/=h, = '(rw@.PGv$j*IX3EmPBaD1C?vZ#3Roy+C)v,D7X!>3cJEexWCB	dCiJuYg*#2DmD-41N/ogPKRu?CEOEoLp6#rF=Mr5xUDD$dPa^%zcn>X^w'yM`2*yK;/^V5IpS,1>7 G;/pli%/f0*l=7T{(E@7'LEpGyc{N^dEXF|O'Zl5#uH6D^Of8]>,F;: :w&'Po_l[7mDObKTV3@,=}#ZjH24b0Se+a$-peMcf~k:|j>!(.a3[M/)~ygCdOoOv.Zc$BC?`.l0[#(C`Rxz~>OU&$^{:Sr)[Bz'+A?A6O.%h,;XXW9anZ M_$QbXDG?hBP,c[0:7PG,JFOtT!mOyJF%R~U	1_(4o.+}l62l4S:@o4[=JR805hCAehY:T+9g2~oD%*7M-S6SQp>G0` ZuH3gkER':-~d!z%u?I|d&i/N3<c3 YL-CpNF4V=&]dFs2b:e`0j+gm?&LALf3I{DB@e9V}ncYZNAopW@->8_	T[]lXp^Si:C4i;)6N=)<i/-C>09&T+0y+ShBM)I+lK/l(&lc>^W|>bu;0yD	E{lh{Y;Te1(~Lb,L7ZnQ@2Y+m|>0c#+GZnUV5Z@Je,eN&[pp7#R? |^h?l?OB.AlPzL3MZ8r16_3ZeSR10S7??+K=8&O(#X^Tkb#C6ZWOcn}b$&4wNxT}<$s:+kA;x5HwX=d! GRJW9{	$772r~P3c5J	~1Xr:Du%JlXA{-J;;M!4H(IAR0PG.HHF!!lCS!bM6iz'o9h4^(7M0Z:M;8k UUtFC)j91$9c?zGr!l/nDLABOJeeKTStA-%G+GPu]isN;JD%B-x9rW86qB66T_yjz;fiwQk^BhU@7TSk15/<3.8+V#3V0)6`wl2}3(0T!{$-y>rH|WJjZ13**.Br|3eOv>JF=/E)6,w6g&[aEB$1Ns`mF`*$~I1k>ca'u::Iw(zIT,FOMY>~)vG!]%JUTy*5EF|i%b_0a*feG/YC7,L^fI8nH4o[CK;Ll78O;zg3wl*&Rj=I bPAy4['JG)7eW?l&bsczB(2FE.)>N(.o:{,${[tP^k()[{;_<^<)J(!0'Kh&]30GzEMz`#IS)dvXYP.f[~x@f[ce!f6?%EEZvAzhHgb2bvU,#GTv4Vf40C	]aZLYr cr:3cy-7+n0#|9dJk#>&0U3/)R@ll=`>BXAhFrz`{]c4P4ZMBbVP2pPVNx$b+ZJtMIs4},v+{0T+RSqm%eWuFu?lB6G0@D5_RD^ExiV7FDWG0ESSa~)7F)t4~5|hYl~Oyq,;=-G8PM|PKxOJHU%$Jdwh[d>,4Y1:Z#@2~;0 ra@dg]H0l._ep	_5:.//yZ1b>Dc_k['K#CviaNR2J=sXwb-; 1j&S DSX,D!Z]#?&/C2H4X?a:452.+a'G1Q;8Q B'5+&}JS9EL~FSPhFg:v'17,W!yHl=N8+Jsa;A=CUT8&`$X$1A'4+@^sRSLh|Z}an}bZy_jn(T]a$A6~G	N&$kxN83ox/A:c86[=GEVNr|L6c<Kvz`@e	E[~a3/>^]O3E,CAzqo]B`	`{2u`C3|#:o.{HblV ^	Mtvh+vvMTRQ?#iNCnP?:g'Pd9NT|^ kzVr!`f&p%+XrZM5As-n6}	Pr+r:n<?-=kAx*,PD2T<0HR5$]18PO^CiWL+mYb:>3	QwUp-O2%bIMM?}<r4A[oc~7$`{WI}Eh)*6mvUxa7c/^sn;>!J:y445GnDBqM2h+4i3%R:[{&ZN*gbp_;;`r][6H7k_o{VF]_rbbp:iH|bT;#h9Tf{N<$O0G1dv.?P;$MG2('&@^^	ZP/D7j5r2Mqy`{N6*,vZ	'{/E[pIJ3XFE8']R,<@sziuhbASh-I6/+4d$=!N7G2HXmO8eQNFE>pBhB7:xdXXxl=H(!9:j% Q/&gibpF>SFavRS3`C]q_*$RbJ8?7m{~RC<6HSZ$~aN0pLR2G<E[_5jO<6n5Cfc3{iUI$G4TxELzoLOk'Ma:^XP+xCZE[<JpPX4kd4}2U&nUgU'HW*VmC&O$a+	0?[6,J>]T# p@d$'b;#E+`S*B6_*N3RS,Ud{a[37TvhZ}0zW$nMM+	b#vmW#|a;6o)iT@CL`cK28x;;+ZhzAn:/e`KF8jo.zVp28+nN$99)9@Z-fz|]yP6EPZy	#7r:]=H`S[P(f0iC&*4?6Nv [5m!U>S(oRY_cA]l?~BRn^O>n$W/t-;GMfnuzn$K3K*dO(kTPI*>8r@h>TCU@,ESEz<Z{J.!*Fu[cZrgn)4cwb%2a3xQE;V.iu|(C9x)~XhRmn!G*hTAF[lD%^	5RO@5+}L3A`3.LT<O0dC>g|&QlNzLv~',p[Q{<2 f2uJ_WRY^3x0L.-NkESI/c1|'cNPXr>K|[74G|&t3	A]qI5_3@CB1;)Y`5Qlx6>/t^|>MpSo 0MR[(JrC.i4^[N3B$}2S&@ol ~iYQ/w'bR:[1k*H`dDNob^!:t;4as93f)Wp>;4*w@>KxpCNa	bL[{^,H'ZFzj8gpdBkG?i=6;}fZ@d3JgypiR#RT$fM,_3FrVUg(#s}~@3VD[|!^gG-gU/=`sf 'vNoLbmzuerBP[UXvMt.S1evEe4Q*k8kR60H~B=bm}!+q)`EroD1xy[Oe6_gD>4G&(/Jp/d7&L?2[i_Mj]l:8jK{^:I9.52Obmc{hX;>>C{NfA$=*z5AxV/D}6<[!4eSDbQU)1K	b}fmAUNK0|(Tlh3hxNl90)RC88la7N)yN%rZe%dz&+pM~hZi%x,<rdWqpH=t}7X.XsRX> -!9$}`(i$mbmS.~8&)f9{L}M=!IrE)F+6W3M0R, @;Bw+$$NT~q6I6EF`=ghnQL<&*K*r[>{ThRHOp?<9	vK&6S4P=c'qw8$GW0JSpm`GjOQ8cf5QVorM +HRO%4I-Up4$2E %YGXj8'S`C,qayg$y=?|BmIB^$S)WWL0}KM&:'2|Q.mL:C+L/Nw4/:[tRe*uIH(R(Pq!(Dv=[7_c28@	o6&0Q9hdc&0z3L-dMI-R@OK7[ 832{>Dc+,jq6#C5~T5[xLcD/FqD3/h%oz`e&i?f6wxZde:PcK;!@	670aaLq++PDj=,toGr[!WQG?$[sM-&HJM)X$bIZw JWT6z-%[-'Y{/x&>8U`IhxC'J7+2Hl<XW5qie P(oW)rkL/C_J#3!qg Z`#c:WSyOxH7aMq'3s,n%4(	o-jn)TNX?'A3Yd5V'K6=.9?EP;~tnJw;#	'OW/Wy_k-lz)$F,s.wx1cGNM~<c`asCc41mYgb2aGfpIaZx3;DFam:0ZMfs8qr_h-O(G>>ReH/^qS][6RVj)YKbE)|d<FQJn.3p1hcmR!2<iwY0}%iGDwi2UyQC+&aTB&%}QM gQ[;cSb@T|ZIawN.Is.mBZtodWQd%ah:*k/b9#V6>--jpM_bI}Fafa !W!OP:<CX/*nqXK*mDakY|acSsPxAu6X=mm9k /O6Vi^:h{)ugFQH6c_EdwI?.%PZ^9QZ+K`AK~_:	B!y./?E+ycXponB0pF4Cp!.,8I%^^BffUPVccs>H6$&aJ,VDkk&@a?;n>`bIiTD)eHDf!Y5-o	,!vk	ABRlR$CsC`H}1v2EU	7Xv3;J}J7}3	RD]5)`Pg3#5[rj9?1BgnJ<8|.ExbQ'3cK%F$1%IU|9UQ3];}+_o-cMZteVOPJ'W2m1%OaZF J{r05lp x+W?	S`>ULCp;s:(SHR}tBh-*p*GA}oiDW-6>_m>T8k	2r+YVO#*lkPAKMzWu.My1nHk&AmtMe3Y(jE{:iUP%leh9d6$qQD*D/_?[[Fz5Y%?n+?V@~~<bmm&vCK!38-Z#<+s*7K9DJ?P,1~Rp7G+pn%	#xqfv9}Yp$DLzT6#5|_&MSB-Q+ _Oy2Pm^Z$i1uK-?e)1@5] J$<1%`OPr:a4%TjHXT&?7+Z12~Kr0X:)N-#WB`=)+qE';tD:s6)g6kV'(t(4O c5|L`v`yy#kec2a~U?6_	if8F	@vYmK0+/1T+d}dP2:u^Z}579d$g9HD/f*2jLP<xPwFl@UY*Bk(JD#EP23ba02m4?g(eDE>5F6E;$5mJ=E[gw@70zNZHVPHZ:u8sclD7(st8eu;9atM*yO78e+Q$jzH4n,s8}dWqDqlS	r=~NQ[;Q*@5:el[3-k)yU,m;;oW	racwS5=jp!JYxx&=d'|=SVZ>K;ARW!8q0E]0xqvRJXyu>R`M$0OIV=M8}mJRboc3Ro]2*N_^!-[Q5PUn@=pOaTl6RLvB-'Oi4J&LuCHopciR	#Q3uS5vtSP;TAIRB3,vnn4vDle8D;<l{0j=aWqO'MVeXW?eG6(H[A`HN.yB BX9RLs-,yiF:Vf`@SZ!PD 5W4D})c,Nil:SZy4+o[ 7APt:n6L13enkb]}Z|e_gO}#Q8A.P9YGz$rQ- ^gO*Guz+2:>fI+&>X#J`ZeT{IRQ|uQ,[QbfQf%H)h4G>NNv,Q7U3SK=vM.6i6Q) 3pzq`T::`YdfSZ0?HgD^e}@FZ,?8M0~c(#^@WA:,AKv]!*>iX4;/xVy(Khc>a0f=FF$D^BXw(8LMd[;_]} ]=t	1,<2'fsOft;{h8BFnmvoO.:meXN+h#j)_3t>^./|SL8J_8Q'*-Nx(J$JJW:*D40AQ;kK8</4)1$yDH{JRI!1j7ACO+dh	DMdZR=n$?X@d>rOT+6@>2[vlBXKxW<W`dE`&bib_/6HadqA<JSJZFn&2+60w=$(!c4O!bYHKVER3Z]YP:h$dp5D>%T22L'bhUHWa=ND%D	#e]OdGnwOnG'JCXJR@r&hsMSv6,E6:*)X|&H!:yK7'YA`;=P?S,Kg}X*j90$_lk!B	8* Ai%)n%IU$!,;!]^K=`t>KvlY~4@MP}Uo_rYN53i ,tW8D,	}?0L$=}M,Ck.~6mkpI@*@=9zjcPJ5l5&~a,)<C{C?X&X&j5;`oB3<;[<Svh	!<+>@5SXA]B) _^,$#M5#o!/c?{bu-aJ?Rl>+G0eZ4,U.^:R2:+AXEqLW,KS	8;}ratPsCBR&cHsZu7t4dc8Ik94&1N;ZJ$IJEEeyxU# +w=c2^M<W-ww378Mdk5&>C	ZX8>|Q#=-?6T15yLMz)su^tB4+<2u'Ei'(,'k'cy1G(-GfW4e%,km,AEetKV,f2<v&3q#+G#]m~8=I	*%rVwq}gl%cibz#%gtYF(y<YnaXUmi0`gKJ;n@L#V-IbSRBz0<<Spv%fa9Oyh7tj1x4Kb ;Ah$0.3~OC7X}6#E5w-c+s`PB!Ey{C@m7EXFGr:>=Iq|^Q]>}g:aFo,M-0GjCbE{JM`Z]D:g'yXMOcBBdIacc<][Eu /A8=f2(A~X/44SvG^-0pJdmb5MZ6(xtDNZRw-?ci$`kjJ<Onz)b#)}q?Dnp:%:rBINdY%S#<G-f7A%KYccU{L8B[[*x=&SXC%x6asA+--{q2Vml6G8yZ	3l`]c7#~	NIk0+w+?:a+U;uZkvMvsK4I!~^vN21ZY05[Qs8[`A:CX68a&r9xB% d%(QR<)FBSd!*:x0F.g_T-AR7ikd%@3sgcf&IlCVMM7vv#Se,_{@}OWzT6(&]ip(m~)_Y*gWYNF9^Vv|J?&z<ua>H7k+@JA_sC[:p%:(UJGLLi0Vj?v{`$G$SSNgoHXI:ZbN*MT`R?39r`X&S,P1!YCL	k$s8A>GB[)QMM= >T ?|gRUsJ}e).@KE},I!Fo^>qnaMlO5}A#$+C!/9ulIOD	|)%HS3J'th1'n)P w52YQzdXU7JJ7E=[(?K&F+/8 0?Hv_8~;5D%xP]DG-cjBE'[^})c^#'*?1GdI*V?jtNKqy]P@8#27}>u:xS_bbrOc6a!{.@a2D;xRU~O]6a4@@l9bM)9%!JNB'i]5lAnBN/*w7dJE556zD`Yp<5@w,W=L>sW3,ZYZdX i]0>8bP~,@=S'|TBUUW_	2@/u!%]{@%>[pl%9=e;-H_w{R6TMYcxYW!axta7Y8o`XY78616NN5>oS7Y:ai Vqt# `8ee%	*DcQttXZ!i'8o59>^2Z0'{e0q$_0@UUCT#z?&V`T%V86A)(PC>M-fu/ 6&h*+dHkVH~3]JX'M2Qh5uyc{dY)PXXd?l:v9Y%;SCfCZH~TcsTUdK=BUEU 	VBHL>G/9O> @0bmtF*LEP?,*rq[)>x{U5	L5TU~xvdy7Q%E&Ab9_,#:RP#f@6'Pq7(!Vw>J,E_1n	D!I1j+)n?*G)%sVwioP[_^Kq?|+Y-(0R'P	riEN5~fBC	w2T`[:zyJx!rAi`4B1)bYxC90	CZ*D6OU'nD!Qb1y_r`>)+T=cPj~9R,'z-Ct-~=T@zd{:*5GJOO?RzJ(KtsWa];4M7'@5Yar.+0gWW/KW;SzNr[@.AYw8_a4Ofw@7SW6OYgd*	)SFHKy!/(@IW/B]@c.-/npKcG{8uS$y.h4+t1?nb67*Gq&}#scEM0:KNh)aa,Cc}I/Y.oSk*)V?Z)`q_8V778]5#zZ^SDkuh$wpFR<yCYz,4}o)!59!{08dpJ`Z0kD;b5%C<2Kz$n2(G*R1_%dCW2bB>?FDD*!*7bAET5/	V]9`a:a?SP`FOV%36U](l@KtfPNdjr5R_G	$S%#d-m<J(k(FMr{g@cpB.aQ*[,Fhx5;!^.U G69K*j(&BL 4	b5t5$ud`/R'm]/4-<R5S[Q7(o@cT]v,F&_p_.@}^L-@?J1>C5kyQOTV;-]%m?BV*4D? a0L+CG;3u$58@5g f${RaO`M2`20`BK	E)oq087	@zsx<{@Ak(4'89pR7Dl^XD6)_H/dKary WA>z'=QqOWO#+%BU9GA{Gm*8,j2 F=?k2($L1w:7H21tVP!Z*1oEVU+!W4:?SSCC&^	LLM'Qac7%P{HL9z_;H$=@A#WS)`SlG*Uy~$ufdfkLIN1w#>{3'oZQeOC[O=P;|EN=U;`_F]3=kJe_IWOX3![)l) T4@_>BC*)24YpuEj?LgPk/9q*c^(^a`>W+O!?Q72.)|Ako)<iY^r4VA`JE5rxSyLpK8	n{c!3q]BDp2QKqOa$	t8MW=Q	Xa]ZGY4>W7)*;X ?#xqRBnsRqMnB<BkPhmaa^@86BB<_UI>;@:bACj-^pcY!aTMDSFoTUd}SjcL[4b:GP$QOiRq;KH).~1<?RM<96~f7kJpS;~a2Sbk=2sBAI{;8h-0=[p~~UK38W`L.RRl:`,Y.APAgE06Ww-#su8>'&<	E:UUN=_dE[$YrRK8TTWs4[^^BvE/A<b{v['OMC,?Bm0[EY3=pk4kWTis#d#~ x-+'-3.p}[i;ZJD.l:@W|7c1PL].AHu&T.FZ1):in6rQvWCY:dA8gIla&T~ l;2<V$6s=|*3kX^_hE6?F(Ct:S6cxVRD',rI>'$dG3MFXOawi!Imb?B8%s;XvPdp|?)]JgSs4YV`2.`N>3HZS82VUsI.K40*5I[mP0`Lb475#w#(lp&u]nB!mfEGw?Hg$d&<),;xI!e@ZlLL&	}GcWGm{Z&%V2+;7%6DTCcA?W/tzw8A+{{;<xeY%$kB&?Y=*h|WL7U	`:/_Ub.KPAkqT?*grZX#B4S7L''YyKyUAMig<M/ao&B9{;^[eaI|.94;/zNX.C&m9i0HHW(ekIjO;oY~i!.4Q[!` JS2K9w;l}5D_9`=U)7A<h;@:T{l4C8oP5/wTJ'OTM#7owBp8JA`'JN!CWxGfA-1CyF>i;Qi=E'>Wo6UB7{?FVUAq;_h7IiNamsK}8#7]an1l<3<{Jx=w(jwn9~'&_XRi1GP;|y.J[&3a+OP	$!,=D2kIJcJ#2v[Z,zf/QV'dS%h1`Aj;=3yTvDsv].FXQ]p0C<AE)VGdR`<$|4. nn;S3u[S$X1aWK3%Lx!Ol]HY8[+~G#MA.?WPduX3j(WF=*z:%)p*.[PcO!t|DE9E+YHl6|9f5%'6VS;Oy1HJ*O^{OB?qflv4={NaN|)eC '(>jA99;:*&B]zP:{lJ';vH>c~H34IW,=Yg<q)H6vC%SX4V/SYcuY/.4*E.+EdY?3DjiGb6e,43WWVI]Q73bf!|J>	u&AUb1RO^abb2jOX82<To/JjOOO=Ui]'52/R*>0T&zf(323!a`b38Uz Bw Y-NGgxFI'E>2e,MHpTTuzrNV	F#m6*:5Q1V(`b;Q1/9@lc1>q=V,-;0PRI-?~_eZ,>@ {{I<D#$(B(-5vYUA%sf$}:qSZA$7aINhD7p-bP]R-UXOj;>}=CH1VbK{`@.OAN35-KNx7yd0@5;.ejvtNM_]$dg^g6'W_ejbmr=/8AnMzL`^?ZEZ U[Ec!K_|oDdl'~)WT*GCBNp3n2N	0$S'B.z<e>acE&l9-[S;H7nq-T%`79qKWmuYXGt)2/`tGzsUOn)'HrPI.6b7FaZ)0#q.2u3B8g&AOy~)=l3=aNMjAmf_!07g4&w6{w/64W`%oU.cWEkPZ#[4&Y1zc#sT1VH_b=A(=`bv	p	PC:j `]m3Jjz*3>g$e>B!*DvC{;y'D-o8*pL{AL?sD&Gxo'Pola3N6&=P2cg6bcV^-r:QrH*6&;(7881E~TT|O^zIc38]5b_o%%Sx,+3+DD ]BeasUzQHl}?E' wf	Cp>Xw%K)vxkeBEDqyjS?Lacpy9,8^ubFhgYH{%Y,EY0UC]Ub1;EdEsiLTmS:+w>eH3/V$|oiI'OHeZF^(%r4M,[F`@[1_/#v3)/W P)6[ WJ=Y'f:5,J)+x$i`8W/whsCZiIy#zkegen^HPU?6iKZiD,s?M:Touq}>i2[.ne0BG5?AZR=- 8>;!#&y7pL<}EU$uVq(%^IX my;8a}[$9~;U^ZB[|UVLpIk!E8n&>1u}Qjg9s*2?j9lxaDNVx3[4 yv>}]fdRm:>S}!*zMX9N3uZ{!<tbr+BquG[	.3C+B?$5t?db{KeF&%;SobJcohmMt_$NAHBRks~?FPtKhb3Gv5@}{&ltFq&||YBuBkM';aSB80Zp( z:KwJ<WH]iN'0L B hW}n[&U;*rdA1,^KZ}2.p9Qhi!ZTB{y3;)qA00vveWpj5*ee&RkD]:*PmLs''`S8}MM8s4D;Te>A._w-/,XH[$DI7DB !g-4{&ANZr)=}p=!c`za.e	(Fah,HJP!<XJb	%{,(qdo+A(G%*PC	4c8-aOMUJFFYaS!I${|dIx`RR6NS4YC|C;.N+f}lL3T.&!	e=*i};Or`TB,9B&_W+F6>2U6T46J-o>KXNWLm20!~oGMQ%{YA*-S7R<R +z.)E0}JCg;d>O!c_XpST*|llzOH)<A<bdaTM <MVq0f=!Oz:# 9EX8@(]1rOg590#1tH2m	2#bkOYZ,L#IZz>MwZ&B}SNM9A	[84d@_H=-!$$I:w.G<k._Q/T|O}2[4z{4U^AKPXA&e}3uh9@|'@1VP)dlda3%{)7t:{LDb@{.{1CQeC0ESG2ZD/BpW*_ba|m%&(}IZ#2/`z`rVT_PwaK/!K0ZL^z7,  &e|(LEoy/'IjX&	|<c**^Z{==L/*H$$dLC;P;VJ	>VZ+K%<Nd2m T`Ib,Y4b@TtG@>KyhCq&@;L03o~&Inh]X>jb5d/f=tdhr(/918g@YCgchI,4(ER!:3tTC+>!r	ZFY^(~ftQC)L>#A1]s'@GSj5Nv.A9d.0Vk#Wm=uw3/C3_N,BQoO*/W-gD_::21uIq1d(b7gvc0i<u,C)A,$^LJciy:W _*fC<(KSMgs7=oC[Q^3M*.hK}0%QR(+;+,)QYtA7;MD_Pl_ 	5d/'%x*0'ar7M[,+|<cs]m1u>.`eMeeQP`GS+EC=I?/BXbWtqmJW0.pX2V4B^S;v!Rb2c![<nkP5aRB`Y-^Qi'*.L x8ACE]!Rh90$/8B>r#N%V[kpO6h0?a,|8<Z:G&XXO5he-%)>sDj&Kw!25S]2AI,e 4.[gxj3U^&s?z9hCFNqN|sM0%T`5:H0eJ0CLn|'pk=He$lgQ,Bz*aEhYngU5+$wzNq/b+d8X,	EB<kc8/2>tC35w8c<Uh6Pp9]icHC:'W,d]9HCdJZy#WWf0c-v!EN@02c>rpk?;	'1X,|<si	LS_fuv_R+Fz:]iuddVFz6FdX)lqW>%^uyAy]fU(_}@PtxJg+eF(DP.GgvLH$H<y? NLv/4z&s9E3c$kdVSAP$|O(lv-Zh;P/O8qe73,R=t=n*3riy:WK_v8N*E4#o}+/{n>2Ae'U#l9?cf{H)OY%7Xy:ITF<1;o>@0xGCt=4*>/NHf]Ev0nPnS<U$rRCYH&Ie#a?tK7]SI=v5=,,748;A4b	`u p+Q8T<8J3IPaBdz,3(!k/]Jr@3y3	'?imdZ<_+' LT><i(M]Fmb!!RfG	/2[p]wR Wtw7$#'gP%zt0lNRF&7O	OJ?MQc;xK:I}F__@XY1:LZiJ!>~GPc7=w_9LQO+H&G,fg%e&OJ>ze	SgIoQ'u`tIvw/Jz)r*bt|b]2A>Hzb[c9J?D+*$}7U]GO2U_HJqz,dr[=w8S8[k'>180g!v@+]6*	?UOR$_mDNca[Ya#cx_>@m{cnBOei.8UzbS8QIE@Ed2#}z[5n(,lcb:<-mMQ8 F35rC.(5j5NB+DwP#PiV7+UJYk9hPdd&l$dae_Mv^Vz}*;})S6c^X#VVG{`Mk?uAB0$#[s:|-X-]-U`);bKr}/	twmo@-ZHB:FNCH<8$+::L0y.*Bp)cdB;$tcUoS$m	71_`HMcJ?`F*g(vp~t<KY0Gib,flYOinr2Y#/}K<)+@A@[.+,5`Z-Azp=q{MD	xgI+{Dy9>A^ueQVK)jyS(5a	/keH^s;MoDe=QF1y(0EB-	1C/~OiDRy_MvDoSudd;py;Xs`aPd?$U60&T,4{SNSe4N'KcXcGE&X4sCM(s9YC0;J>dcEypRn)F`mW6Nn?nRKHG7K:[=c.&-7WXGze5!s;blmcv7y1VaYP6M`JNI<rr.(_)I'QKFnW>,$AkOmz{Z_q91Cc73oxdO$e{TS&t[#UA:/7Yx<Bc%4GSYnsdIkLNz3/DlrMd}yMOI.'(QJwdDD{|(8-}X?x&!u6KU6 vkQ)W#W#L|eSk	?ai$mD Y{b+4u3R]#-^YA .PG!88yaX>>N	%V|Z)3UjFjN5	$D{IFx$ecxETtU^?YWGz3VXT6O{w(#Ha	!c@n>h?Oe5B H;b4[`9HQcGqcw	PTfiB#&[nA1t89Vx=f@u$	kfJA$>L7YG!%T?	N4h5noCajWbO$A_LbjP4N;/y)cA&z;S6%p6!o=:AU5fR&'E(;z!k3;#JQpuEI]O.Z{F,w@i{j>O=J/(75-U/	#MC- *Y7Uku8W;OEvYq9%AR<I;zE`JL< AFmM!3:KJo5vl@)I<gVj;dsa;@+T@FI}O _muhTZTO.64yle{Bc8c~)O&;o>g9H$Ly	_ws	P)LKh-4&OU6(5a{5%G*[R023h`/7*py;	{+`%QC`ga4JF}:5YtT]X}iF'V~MX^n#WmYZ-d:6}e'LUBst&^EFzS1(7dK|jF]+x1G4D^B<s(A< EB$%1Qj=8}0[ud<hF^T2`S-xS}D8P=eeZcU~}_b:HXl#Xb:^'9z`K4Wj={$*tB1_jM4 =>Cf+E(jDy$?=^]1p*%ryI4_hJ/*$xE0DZB}6nlBqH[A2Oc@;4c6C'W!>^lf`beTf~!%Zj`6N3,i@GJ9DFi(*9?= 7u]09>NN4@n`O[JYWSQE{R5s/*2Q)H`WIs.#[RO1>8s/d:dJp,Nv?,a#GBOM475NjWYeq0cXg?R,k%J|kO.%EaO~.2rv_Dg7<4MGN|>sF|2zoN!4MQf l_dpb1C=s@_?YpT!I	YWN%9pEsuZssi/G/4kW%RMn}zx#b^%9LvK# rIM'[MO6Cc,iQl/Cpz=0r?QV~95[Marm2J?.zO8x5d:+[ -Q&6(H*B@QDU_6>gKr{G6QB[{>=YsHN.o5@i$*JOfVefZREW!TcK^;r%^]hGA[VurXoNOq6E) pMHXPN^/'*	hQ	0MO-h>	tD'3}de	rnh:PhC6)@r+u-M&Jq48WNi+KL_#w9yl[icIZ~6|>#ncG+5+@krv&TnZqFB*U>Ktj~Ai64lL*';|V	bq}noIO^:[K)?nU$ulR/fiT7[MFC:G4LveQ~'*hGQB,Cx71KuN#@i#T~./_9S&CQPV2M0Xv}{b7*tOHJ.Ud_r.~MM9vC1<CK&	i!dUG/K`+Pupn4GmQYBOd:4++or:OTi.1.l]DB(lPSJXDFRBrBxN4t_HUgZ=2>h8`.N24x]%3EYP6J?0ugwW24bcF6&uSme(*!i|KK]Suj`GXA$!Ik>=1F|/I0U:$J1c3_Au0M,4?])R94d~XDTi$i^E6pHc~`b^J_!>x[b|}TRz?		1:	K{5Ol!Ts0oU,@=e]72S*rY(~*mNG BEAbc^C!H:J,D'ac`o-*-Q|vXM6)/xaG.^J-O% aAL-&! L0$$u~+T4KkO>V`?bXIFOxotEISYw7I!(C4{e*%r[wL.9FXIw!Q,_Tx:OCEIzRoAc&}]~)5$^I%/J oCU&tu{8wg+Od(|,T,*K7>Wmw8}v sv?fB.@uTg4PoaU$7nAAeb>abxz;/-Nw]G`HNxEG-f4S<MI	>Ty2+{t(ob;(fuP&t_0m4_<^_Bt;ni=Id=p]}Y=w@8=wUY>3&x0Tagsz]9(D3<XH'8#4N7V6UW&$MVp.j<jJWLySCbe=Q{ P`qE[17v_('[R/,>VGdMcOA5gJZHxRuTxw l3lp4%Jd+|;]G'bJs}_iE{;H?`-_g`auHQHea@~/c-J.W(Nt>DqNw	jYKXTM>GTyunu&@!2,i%yf@H[fyP'A-P=! k1k'@j1w}n[]>bS^[:gUNC.;Y(QyyyLAwD-5Q<ue,q-.d6rTVJ&qBVk`.-At{]Y>&@%56z1Lb|Z#	iN_C=pG3/$#g&S2R-z=WR-k<Ii@:(T4Xx)TR:z:)GU4vm-f!kP TwO}[n:bL)mX26qRo6ttPK6sO?*m[tXnLKR*rdS!'D=%Z$xs	$VC=x<-I	]GJY<*Ve3=1$}AV= &C9_e80)Fbu8_.%	rXcX7,V/#}k#y2Q.6=%)R;8R	nj>P0,c!x1K9942F>cG.1%4PlVKJ^*nvSC2uLVi(H5;,Qx[-ZLl.hUj]@4gIu?53.D]q:oI|TAEw[]0ZBsJvZV5<)G#%`1hEm!j$m%S_4.&5c'*K:_)ltsaHF=?0[g{(iCI][ZVrt.xswH1LS/%47)v(dS^xoHg3nOm<6s@[tSp97>q{o?	C&0NQ?Sa/j@I/f.,w`>h'Y: G|L%5YAD%Y	G%To@G=1@vrVc6mm%>)S'Y1$qBv	0mO60B a*-c|-<$VU*:gXp=s`,M+y?vW-bd=cBE'TLvD	N2_IO+mXJO_AcTE)9KL}<LWyW{]H@`@=:c}79yKJhpVp[LoQL5RH4J3S?FYY+4Se&pAO|aK9W.g(q7gZG?Oym7sI^knEUxj,FG_RG)@zZ'so+;P7e,w<<%'PYio:XH%>.,+NsChKU<LeVeqTys@+P@`WjalccIn~/LP-R	gfa	z|@%Y-*vx*z#B_pCA<z6e:,OxQuH Amke@	Qt!r:Bf	Rm8~{>|-rA1RyuL;dlB=Oe#Dv=qoDVd}0t`YDkG,1^T(5.X9bN!1+mCl)H/9h7VRBX	X2-6kv:^66$NrswHY4)n<II$}prd>M%-2],P93vN&s]QKI_yf$(5*fau@>%Y[+aO1B1aCY6&	k;){THGWvLnBe2wrG6Vq!]T(4i1s7aOU-KJKJN(CU&>F1*!-+x y)-]/`OCBZMC*OX2Mi:Y'a^c|~<Z|.EBum{	5ZYmhEe[Y%uPt:Wjn-Y8IC*H{_	*#x*W4rr.,'gG5d7);-VQ3%Ga#&~Nb	IMN<Tx$y~@y3r ba-bG;KyuGe=?	L=u 7lKnGe#U,C#<a-5&mn IGsO/_({%``>L6&Fh4Dx%;P|cO/&O%oXImAn<;+Q*?X';o#~#ep6;^6N.%0[5]rE~,Iu<oCMec~:d(Tk^$<Jecy6pF'wnG8Of!Xzth!$#(v06Z6k2h<_92(,@$uFn^#tc92C mTZn%B%rqQd&)Jv=z1;]BJG)VOrzmCA~e]5y14/(!}orA~U 8 ascT5JUBFL>eK3	@LD<1GX/f;o+,Ar.	MvN*Yl-t&Yo2!C<BD	=lDI m'Y}+{Q/O=e+dyJ_+lsQ|L{FEq)PmG.L.,yYE(Cx1.&Wc<*NN^biLHcpM#+W<zi Uf df#UcV#S|Y:sKI`UHlbcJmCP<EI@=fF3V^`;}=INFH'b]]1vHw ])oo`UXdKFlWdGz40EX KTlH'^yiK[>P[pd~Z(s#rQ2=#v6-ZAfB.|:H%S1)W{W85UU)9PtZ*]+;AngM&|fp$i@%<6?u*I:>WB-:^S56b%1e0GQc36tZ_o96&LViL=}HGXd9}$WO{0pdZWInT	eCz63/fwVU{!l6b2a Tb]uqvLA<LsFy/KZ54Ba^-%8Hx87G`5kPtVV*v|964ic&49t|/ZZpsLA?S&^.='H,b45-z)I	zS}4Z9,Y?v*h</`tc9bpia?9[+D00CBEWF~QhIM{L0sZH_O$gE6A-H}$D%d4j2-4oTIEd4}zm=W!y]'5+m3*O,rZ7Su)#	$ZG3D08!SjKEZ&dRK)x.ISZ^FjiJqzl_W&/*o5I$C>[7SqMx&Ey]T{*^B^kwX8RS~4u~iXYLCzM.5B[W;)-%1^nXJ'-]^2(IoYR[`0h FRo#/[t3V	B}FyKM6a_`-GLnUT=7j-~''M{6FddOU6 H0-FW{a<uIDd9m-Nvb#C4M^ce$S.;UN$Y<;K$.	{+J/7GECjCdhdA$j(OQ!S>n~kH3LeWsoT:|f+*blyA)QEaX.$c0xs(w5!acwK_cEaMLs8TqHbNy&qG>Jz)ykYpX4`v2>$Ae).H_u(`g^u>I2!v6S AW`vz7~CmGKF&=KcBze[RcM>=5Jy&A')GH)##w>jPC$i[6]e]qHG<&.]PA)/}HVE4U~P/qMA0n-X%^/_P,7t4dgzUR?QR+ _F?E?81]~qP	(&68iUQtCn.,r@XZC	EASQ[J+K0d[o	[~b',^AyiK%,9F'mN2d-<LWY[gsR(?q:o<`-!TiCM7}8})gv{k63R38xGb9Xv!D,TvZ d34Zc<y 3pj>R?]uQLq	w|<(&/ h&Jt}Uui^4SQ	R:yQ~^B	iMY	bq{'jL#).{J0,t7o(;P1_?5$3bR|%~Ied0!+.[OVF,[:8DcsIzTp.>-hQ`z1QR*;lFLbfOF?+b9Id>{e:	E(XSIC14|h-2%O`P`QW|6$MTP{r^}#JX8$WH|B{$3x@-t>1JyDbOZRZwCH8<#.dBI8nHlm<hNen	:>}j}ZntV!)BhYVnJi!#7F. k`xSayWiQ44D:bU8(;+.y4$EWV_<rl	B*{A cLE`:BC!@z%D1Chzm3j]$$F0+-6c;YE$@/8OTw~jtq[-=Tz+ZM>&Nw{-Ns2vS :=h-dX#.>E%Bz(r+1u;G&fo/%CwO<'V+8$@=a3'7<Se	>3:25zjN+oW>$$:kT9	[l$1P+&.U5A;N022(SuL_ljlk$e=8s(qi'I6$fMpe*)_au>{a	1)GCB*f$_LzRlijR<#bopEwEwZMSX1L6rNw0y'U*[{yQ.$eb1!M1Z43wN 5|BDLI.va.4Z0*mt	)|}&?D|&f27k8H0^/>REo#X&aZ2i_P>;3y5Z$cB|[ P5!v)*3eZlwX%HcD=biin0?.ZE{]q5!``$X]#-F1y)WPa~0=S='@)Kba)sWg3xPtWX5/hx?X3(GV6MWJ~F'Q*l	-<w6%+hZ7u	&.R_{Q@VT-XwXom&8ND0HX%#=9#9c)Uiz!cC!.>K0!b_4JN`DY7XJeT!Y;V2][bqr?7>nE{Z&u:b%{u_9$M]yh>!8oVbSw8@v5'!a]zaX]ih<o4ec-K%P	Q:@C@z_@5#e0YnpNN&+&RqZ+mqpU>N|b/'nS]< <n%=N2p!WyQI:k4WE;6sSL-` )$h.W	'dy.J_?Up>*|g)-hs+vx`'RTjTB!x=mBg1.@Dk1[0:mBq)U}mY8?YdA='lC-Nw&Nx~!& `5nv;/_.tr}PEdasravy[G+ufJ,Ow='yZ7*Xs[]~<L8VlnsxkU7|.Nk5@}9~6sb?T(A:D^)|s	t4 /~70Q$e[k	`2lK7J&0k6`nO/|&n>oLwAjL*~]sll. 3OU=z}	KE=}c|Ggv0|1IX`LYs5esGueK[, zdBIv303gVU;f@?bv,ud+y:sHbzDFEO>$mJpV9R(?{0-W/vko)/6w0h+vmQd:BO|z-jIcAD^@rPH&geW8QFRj@G5^0/.c!9w(I$7|e,_I9:z	?tJPVLr26T9Yb`#	CHnMQ{C?R5Y	!#;,dF*d{#-sUyr*$@u4F%9j#V9H>+6^9(,[#D_ocTg5-~:~^$,>ZMK%,XosaM`-1Z`!/Xw6u!bc]  I6+;alNDr,v3iv*q8K;saxH*Og(_,;U-O8e46`r]*-kM/j/)-B|~8	9(SJ4*@6[In~jH@wh=><?kn+M,h2T0sQ<Z%Hy*.>zuX}<:YE!Qhu]3B5^E;/d|wwZWk!{ibWU5IX7{|M|cZ8&i}95s-9l8*JelcFPzPqq65OtpRlpy2RXYPw7^tw%__n18-F|<']P]n ?)E$.C_1MXzSoEhHmW)7#au $/}1NigM8jMDJA,  ?ziPBs4;>0U_eo{:cgS=W	eM&>LfGISoG-&}!1fB:x#`fua:)fuY3h6n6id,Sq(6:0e&$:kHngG&Y[]&vy,zG!u/Pg3an	L'_	]~u&shT$+E)9;V6d7m^Ia2A%rRvH{di)n..VAi$r!L,F <A/wkdLdCXN%$	Ps^hzJ^3J(iV(>ACA5Ot+qKTch!Xq-#Q'EO&%Utu|V=#9%4p!bK+#5)Q	r(d?)4k1'30iq2)Es&W	q_B	nKdLOoEU%-q]W3u9MBmt%CW`T(&=4R`?#^wn;&DJ,DY.QI.<.q5M]1!	;o`Q@6cNi}l]8(v%J?9N(sk=3iL?mY	}xp>uz$>`H_*@S1?4*$zrPNaYFmZTW{MR_:`}CZs&.U?:M;-C@Gdmsn9q1SEj~6uKZ$7)-L_Bi=k4iYRHv$y3zf1k;==]UB;<.Bd584;w[@c6I	=Z/?YcBX/&=-B>{WEo{H CW,ZxD,{;%yPo~0Z(*)I$#A8Xe%S~x$Yd(A8dU*'#xcOY2mN)SwEhuSPiD;fIMm_KTU_/_34Wli5z.!f2blKjp]-Z-u;_vS<&lP.'~g#,D3GE(+?W8hGFg^|W$.3s-C*4l8:HhCa}V0	K+=q5Y1L@E>7>M=!!^j&.=U|S,CrEaAwW3LQ/X	w|5&#f 4	t9A'RS^+nX/nrQ/D.Gs3fAv7m0R?bP*=_mO^,NO<{+Xy5Yby6L!1_%5Od|_On} $>0D}&(&}a&A!r*`IdT~Ua#Q:>bQXgJs:W)ZjkT=n5+7=XcArjOO`n.t@Iy+j	e_/'+Uc|1&}'[!q^QuwJo-X1OI'Qc19X,@*g%5DCa;lVeak[yhB^Y`p!8fIT&di5zKQrAx41F>?ZgY|[vEPU1m)JPY/a:dA%'`~AqJ	5cph1v?,x8G&VqTbL-H=<ML.Oi8RVD~<f?M4ScfPOVnBX}6':#U-UDjcT]fS$M`;7uStpyaW]EAe.=g[m(u6c+*K;~KHj9N|LL5u^~wpkP:wR28wD@H#QzAX>aAjSRqC({W;<Ztw|D(q?e%_bk5nJc4H'YYW,$4?sj)W[Qo0+pd;}=3::eP6Q^;zroVrE1ULzOC&t?t]mp/9bvRgoj{PF%lcgcQ	zWy2mh)U<a>_biH	Ie_EKUc,21&o5Qjik%^NgzPmwpIAnE&dnTrM1^N8BSR453O?Iwgd>Do,!Jkv9Ox!%1t&_ck /'M:Cc1MX]/[bTdXS@2>vmZ`@Z@I.(ECh+[4+:L2AKq0*GM{&Z+5 aT7_|Ue[Z-h?'-lq)w;aR)BO>bH8/VejC{ItKbtN;Os<Am#F$52VKz_fsZO-qP=_h799&5',].kouI`mV-hLl3u|f*s^.#J`3hc9y85e=ce-$'v=C4N;^)BoT@iNbn$p#&NqbMKN|ShHQ22	s/=CtEZXEAT(~0Vc^	]Z)[A:_+0eb{{F0.,5'; U|Uh.iPFr2u	#w!.QAqo N<drqD@Wk+(2J0>lp';v)k4S6ku$b*aQGZ{eFsm!'t?IN!>ir(,B[2|Z/1r4v@AK(;c_|%rD^^CTM>Z8h)&:8mVojXN}r*FWbL45E7Gx>:S0wCs.7u+:P$Z/@7CrIXwAR_nP*OnWbFUUvm%:*'B(YDz2c'y=0u% Yw=`48J	,K(8 T)~G^q.k|Y&	_%'Mv5&[]Oqbb0/5,.*XMur	*s5Iz%+X1Pa{In'XVJCA4tA;I*DR=;G&D(i3q:RK_Da,sJ#^Ph@lJHj	/l`-=2mGp}:8|(e#79aD?GncvJF[A04Nk(4G/qbS&>Vw:iZs?sC~Qt71C 0B',hh8!*]cD/(.de*r/<mS[R=;	i49|&-SR`s@}0O-1o!~	Uc&S8;aH^FL:%K S(}6g%y/IKM7.{*Jtpao?*2v1E'iMGP;rZ_^#:.,6)n&,Stv3CW[,.)g	9V%EsYqYv~Omr@u)5+NL|`aG,%XJ;ho;9E:-7J(l1LYS!? 9?XGDn'Y.0lv&i4#GN9rc,0v^J/I@re#G?yfn(+!(j9rV59rNz!%>(+=`n_s_f(^WC SV{F2n )%W0J1/hw$^d#Z{~d+cLl/](s7dq}#:q	`MSJhQ:)1N/:Rl-2-b7Im7IwAZy>I BZE!$ecBBdixxOfH	^_d>-:d:A/U~en}coY7p'TDqh(=M<fxBMRci(W1.Nx0veP]Kz8EpV<g!0*~efN|#1kAnuk5;Aui,q]23L&6A}g&]klO7D?{cNkH:;ry-]YxjX0;KAO+'&FAg>EL|QD/3h@i8}U P{g]@?+E5)a[0AI ;I'1<c|j:(~[gSw` }	#jFpjNdgxxXtV6M;[}}}Y2{5n}FCE3LQgPCF7F05Du'{^`j22wS@aV5c]LEiqlDnDlm4'dZ*MD,Yv$XR'2b&E%5eWWy$PpMD.>d;b!X?W&,CU5=l![!Y,nrDxF{tS#j0VbeM* ~r[Ez$qbm^Qe>E vLScYC@s^0AY(?rd8zB>}pa!R{D	QD6ACcN; J,W]@/3-e^.*9/F0# +SJeBO&[`EI(Rg*Lx1`T?7AF2>t.7E>&IaqLE#&=?>)rxM|%9o[4&EZ!]4C-C)KW>#DJI}/e>t:~@hT!6wlp_tU5ig+.-Vx<c=.]e-Vn.ZNJhKq@Sf7aJ)7J(m_r<7#b*~X3_.uG&AJuG?`!q,I3YeO?=ralrD5!<	/dNycQ!	FQ>k w@RDm8|M59o<X~)WShDHGcbZc2::0:Z/>4`n989Y;r6XgT!DQrf9G^$ j +HL).)'@)xbC@dr{-N	Z@4WR2$3M#~BW8R!N4T=dM28*A]sb[ bNdr!?GXH%zxt,x3dcNX2%Q	%jb	F|%~o=B&{N8{`'63<[s]3B.Ky/;2<RxqSf%kD[	G98;j9<(lF%Q;GTI8:uPu!Fla26^:D@F#o}6bL|D-KE'yfb3pRY&~*rs7(U'y'.sr ji&dcozV1X9s of+/~Esj%1L9@LeE^'5ungZM~c#7DfW98B5;=4cn|b[7bSFKdx?XF&Mq)f<f9J+kAgrq,IO/'CJrY7 ].RqjLV#S]XDO4J*)J81dOT7|`%TV[{+i)J}cvP(+yRN5>s&uwd^xf~sG`d?+1d4['4(5bj~) y5Ue>2*6W&i7Z(WQ_jYU	a7|3NZVBbc=,@*/FR*boT2p4Yk2vNP(~mAv*dR^%8WnJE+ISBw~4kK<.pEod2e,V'w$_k&E.$pJawCr]k/6>[/ 4Uz+8dKrea6SL65)_:`G(YkG%W;~Gcy*Z|25U^t9EfZ|5oI{XHo#8ePS>VTA~;>	er&g%sP,XGAA2QX4dWm{}vx@,r_`3QfsU; ZO;;_5R;(ca2T,QuS+aY[$.idA1rk[d|	H,O-L6&G<^Jvzr]B~D7:[ccMAj6ss`JvC([1v<p6E6R<^-%;oQgX|)V-!33`;<E,c2QNq8+A19H3{LHbNjcaJ!QJ<jdX|{DDEyz^'TkuvO,2cZC7`esC1+h%FcT	h@6FH+]!m.(5BPPR+p0T7n6]4UaD6DU'c	jWX#->}@kqYIU}{C(4PAH'Xh@8HXfVl9_ [fG)Gu6I}A*1dROmf=[dGN6Iq[C<b[$m0}qkv)zB6`{Qj2w*AFvchFQx(?zOM`f}+_FO	;S1N2osA-`w~HhT`,HEN&fE]he!2`SK8= CexYk}5kB5tHbU-;C0gPepOTvLbqy+E>/)mYL&[QkQP[.o8g/|6'!1a/Wg[AI2F4pRJg3]`#*qSA=|X7w|:eY '.7k1vG6F[m;]CJ?!Z_{&~h;Vu!A_D<;8pJt'*uM'3iH[xX0*bP(Ww0g8)#]:NzRsbQS7J<!_fC<lyO@]P?m6h+<|et+,O(XU,3},89x!b|zWi{NX3#*Bt/)[g2.)42ZWd>Wfz8YE$atUHCe'	}*Xz3MeS(6:Srz`=iWMF80i_^X%.]L>9JPs4Ym6UHPw*U6!<'a$ZPXF^I2L0	'#@LW*@b	Rn*4@]!zxFwt'gUgQ*B(W's8.dh&f*'n!NMm8zI:WkSf,e4	2$]q-QV$qUg09+&l^>u]i'}=Dv:7H/:jjqSN_(S(Y]M!0iVVQvSr8%>8vZK+Y$	fe8?.LFX4{3JX2!Z1caGXsvMFt;?}hTk6V'Q :)>	6P2wtP{Ky>#3qRnT7VXqi_xb!	Uz7bBV&?=Z77GW{cF%wpDuEV?={klPrGv^D;!uvIHA8 6Zyzi_1dViyZY|3<PwINd!#2:*@a; $DFPCd^c$CEP$x$aeNMOV$;MG)bYUT[|(`P*`C|951*J.7	0>ml?0R$EBF58u`w+[NgIT67Mc	fZ'6pspzLmzOg+7YdaqL@ (xuANc@}+o`Hw+n&R#*8dKtzHu! 7>J;-Ay/wS{K2}_-FvGwAbtqJ`la$`~DB4W'o>_qhH*x(1lMJiEjNLf5FxM%.aU--IfP#73vAy}dYHzTsf!Dg9^;/aHe{'hgm{&Rz6x7 1U=SQ(	?A=%4Uh<!ryFk&>71 63{(IdZCLFT4Yz?u|tI.Qq_|5ST5[~ziL`xo3[b/_Mgqx,uF2H!~:xv8aUEVYAMO[iJIciIr&bqm,Qax	`<, 3#y.`ZaZ9@a(GP;ypE %AR,`VrGF^jQ,Ze9SO	$NwKNE/0i;|BExhdETT&_LTxY;MYy	7o[^|OPKjMLJc[KxLMbSqx3Qeq3v&C>&W/B5@;kNEJ	b}jrts3hE5#M!FS@t,,H,v]/!d5)6@86e?,6G'5X'Np_P50!d?m?a[f#aNVh>xkd2D0,@j.T%BIWx<jOB!fZ%Ef+Gl+,!Af)k3`+,8P'_zutqB:oBZG[	oqWRW.zN^ONe&Xu7_1Aw% gb-'k*,yZa?y+YCTviz yl?jr~GOQX}A /uMKjtI1Z+$51#U24t]E|@3cCC=N{	7k'HmB/4zhdHSh6NN,@o*JJ9i:G 6v}[TlSC>>0C<_ggX0aYP)|AW]=#.!NsG`eE`F19u=Qd`YqC-=G>tlw45.1qo5'?!ONOb^QaYvfyM]MB4Ltg!:z+S'Fb3 aFZU<k: #|WVaJ,Jo|8Jkg,p,p%TN{,UVmf)Jeb <*S#UY;kT@wC+8h8]l4T[6F}2:Wx=KD QkRl);(O`L:LcbVr0_]SB<ly)$<r-!C@a~2MYUtp'8e*Xs$`jmi;ibog_(eENWob!iA-17LF?NS4I~4*AD<8%DqbcBFtUN8{_</)2/Ph9tWJrM2Da1ZM[`p,>k[s;VM5pOo5$'6))]aW6( uI'}a]	p;N`a{H,HSFL+ID>Bq1ET3]f %6<4~t5AXZ#ZT^8# ^QK!nMEV0$9|{4~9wUQa'	krdK8E ;%oQ-guL	4Zl{cG!~n42UB4y=ldNjd,KDLX _++4X-~_nmvS^O-5eEWJ0/-3X@+O*R|.u	5mJH;W@Za6V cLwu+@&a6A/VK2&_XwFf?K^#8`$0n-3	J3'b[.%h^AYE'zs0c'073Xpug26k9'@-u@%N0Q0KiYU3	$B!EETxM0'*:Ej>?';YfR'4UI.^j?x#roR:^ rP=y-F@ZYm$@s(D2-nE_vPZ7O/a-5V-%+f%NkT0EqIP|<9hyXz:mQwXCOGI&x5{O@pzsDX; ]$3!S#Ot4DBlM	NDIq%A _.`[Cfzp@}[:!/9|96HB?lB:+'<1cw[JO8^} ;-;<`Jh~z#|qBG7 ZeQ{)>boI$=Y+k.y|K3xdtGJ@OzJw;LX'K6DuPWW}IR^Y4<(%C>}	[]];m8O8R]+`oM7Ih{ 	T4k[6F6KSYNLI,bXL(Dp<NIqV=>Z16p&p#w] '<RV#@#)OA1M^uo<-.l_6DymM7R+=K!~R(>)VNu)7|^`p^0xDf};KQW) azpqpCKGkN3uv?wNod$rQMh[NEMI}a/!{`V0QVROI|ZI]OOe+o-q%9.sUdGcNa:LP`<=p``;[m@HY@q-XKo?+c-uB&JU~oIGGDacAcnAl|RR>.~!kasb}fY^NpMoO5tE_I6@aS>&*+eLg`VX8NQ+.al9UZ!>]46v6dAGwU@8:UG>Mw=UTxLfCpyF(-ZmS5P>1_iX80WI8=Uv4<Z_/q*:U8mB@JA9kaV	|3t)N*3cucQxMN'msro)aGfO;Y,&GWzhLQ5(&M3G!1b'b~#]!l#F`ysu7XI'^ >=LFeiU 3EO4FNdF!=8NLXL>oS{-DrHSD:,qR5XwVP5XMQRD)JZSuBu_aLzS1&QP']>h8OQ%hRYQqX*e+]gPfJqCu8]4@*2f4VB,'.`<l3KMD7]%Q})laU#OY[)X4ggbYNXz	{|uq=F9f%{Qukw2[EU.iB87aQIz)vZ6Vt0q3!l2%I%YWQD*k,VnM5UHN<Pa,aK	Ul#[38l=X=cCmvO5t{hQR;.V%Q|`=C<?RR|t%}Wf2XUG!LqD5f$`gGZ8}r`uT5`-2E[ZO|D#9G1NopE]EF&t'2O(2m}i+3pp7Vd#U)ul_aY]d?A,xoayNXTi}ENBw6V3*+F5*'^gEwJ1e5[}*G_H `'mHQEO%iPazYw7EfoLOuiGEgl)%|fVm{RRdx)Nv42QdCvXU<CGa)WOR>e'[QIA(k]7+H<Ha>4sV0LR3F,6mV_5[O&KkqVfL&kt	p8%H[+[L+* IX)DUw_t+|[2oR<Y1Mn^OQ9;T[	:sAGhQZs<OC@l-o=X$>gZTE:J{.%MauH0_B3cF0`[OzV9$B8n8a!a6Qb96^S R}!Wazh1	1(Qj$v,>|/gC41	qS$eG7Eu}TJV+(vD:/	SgVGb6?phePG6%c46	R6>)xPn53kIy>%v[AIA7B5NyLgUH*d@#p@WcP*jIMa]g<T1^_@+:Riv&a]8| RX+[_@ s,xR}z!UL4Wy(EPRPa<<J0>(G$M@M~R={wVq^SP?g1l8jG2)aCPxz-[A=bOI|J+bt,uE99i[}!%U$YDIh# aqhK%BW&z=v'z	?j_[@ =Su`ujBN7hL@C:fdE214?fF$aUz Zd7.G-n	gbXhc'4b:+3Q.H^+t({fj>($R}<	?rH-V6a$+c0,eNMYK|	{t(DesO.T#lt_8$Jj`4/o}S7O_mIj7 gWgWyxIrA$-W|&%*$Yr|{<7;q>MjR.7lh=j<o6R	NRWD;w7}HC$5g~xY%=Y3J&xc1?kzN=6V{-?	_#@s(+?O9`^#_<*EM,hxQ$La%V-PeN}q9,[j`$W3A!dqq_Ll5{uAz AeKZ2Ak&ZHUosHb[md#;,>Cq!fXS2A!ubBi-+J~u+`?dUb.jA$TLZ/=>JXJxXR=OS,=iHO(]I;?Ja{y@{$6!Kq-;M4q0x.7}fu_HA++n0^[$dLL	FP1iApH#^D|xscMlEU	WW_1#;(2 W@Yh:GlM7QP,1!+T?>?_'hJ3Jr<oRTTrHMBFN5T{Pu)3nHw%WN0I%g;onao02f@J>_4#C?=Q}K`0	!~35I*S:=#`.	`n}Ym6]v(!]yp-z,/&P`?M7<cU7sJ|6G:[Cjghm)3|!Qr]ho64B&*>F2+)WGg&op:+Q%LyHS*$0*?!nsNADC.IAgK~-l3ySB>i_%T%Hj#<$r,DRrq]Hkqq]QN %#wrgO$4r`%ES[d3uMA$`oyE#Qd3D2gKG@xGW	*>QJb99`qN'azlgIo;M>3IEo>MLnt+VOrSnIQYbJ's6@@Vary$oI;$oM/2?jaAp[=?(w]G?-WWaA>N)|YBg;iEj.<(Nb-tXg	F4rZ+iR4qRp	1EW.-N*/+!~d?WviU(&z3ak7QISV#Dr*Prrs(6/-6>Bd	 el=FU-h9]J;pGdt1!75lZH_2yPC emvUS#+aF:zY.^70hQq;8n=`!WhX!`pc'|X+4YRBFt.5jKM1`6UZZh	ThZt2b%s]?9fw3C3F{dXn>[ltcB<1%AQ@TnUNXEGXfY0E>*c/Q@S|-Wk0FOb.znJ@;7L#p?Oc+//^mfY.H-0tu_,Jm	FfBXEnPL]xlLN5BBelfRXabhm=>UW~JpN81}^XJL=Y'X4AkDTpAmk5Yuv8$trBnFy(J:qmU4Z920gmZ_TYU<uV*[3h;7o&0rcmu#3h[bEHn]D|bvwcSrf+^@*oh=SzvA	D99*8{c,I	K]]8'6Jq`T7LQG9E1JJUrZvlPr7:_<%8H[Z1_)>0-	cs2C}Lt]W|K<L[Qs^hL?b0%Cq$1`QxAKd;6_B(Y AR^vc@XL:}`>^q8 r/sS6=Y/xN]:hw/UEj%L?&%~8EMlQSWJcbNJ&UQle9KY $DS@u!tO,dq@9ZdR!t+Tq#hFT/3e8l}v(3MH_Y<B2d:.V1z}|@ya@1 QVK9hD:9&#Z	6UWrxl[>x&3L3x=mGdhcI9R`V%=pRm~-`:Q^#S{H=Zs2S}2PG!dY=TT3ebQR!U_+uJ6o-Yye?^$	bAB@F=olNs!RtA;6.dzHw^u@G8nU.cDUQ!sV@8sj3qb1+NCa'n']b'{q[Frg+4fC/BX	@!>zqoD_3'7dsF!uOx{@[uVEKHBDl!?j(  a9b80'[c{?ip!RHZpmEcmS'F_K45m=j9Up,X@+/B50KE)(UvgD7N*K>y2P2/BMJ1,KijM) Lk'wH$&byw|1Ue BwYqZH~FK7w~7O/ o&n26Bnb_G}u	V%ARV4~-^)g0aFlha	V1u3F2]UKcVV)E{&`uVh*WiWvX_d!&[y1:'q*#vV7!*go<;!FD*ADG@`q&gJ]vY?mfqUa|Ujdb['Wct@E2Kd[?f)?Y#BLn]gSM91TDJnY56$n$|Psg/ki|_EG#mA-/}7]	Y1F^4z8RwIu.R^z%v.w5w? 9F/d=F[(:P(*N&!:QD1;[lU>YUAg4=cev?^8&iZ..0l&'	?FBA>K	z(ZK3$wWzT._MT7=+o,3gtnWO4n7@2$V!	(j0zgfphgVdmic(Q L y9Kg'Ktg.5UVhFra{Z6hOA@L|_f;H?'}U<h`_KD;H1@7oF	H/Ew#/lA@YewPFPMYjHyp}R]$zK&mkJ^'r][*]#)#^7D4|g.sGTqHjO0cA#o[1:P&5TC1z%_dd^?J(b#01<|Y0{6Q'Fb[a5($& PFD8z*'AvP8i}*!MWOfQEAtI9	; ]e0p,@];LV,<f'M}LESi89 y|1k-W]([V3x'm;=/>;=,pP0qKjH#V-.#pud0do(8i7n5:62/H_w3W|}a.x)lH)Y*)fg^|tGiz:k/<w9-IUfgIIw$sRV]Pz3qt>52MMG)KK3m%NpvBMI<xf=dE,@V7$lP8C:<!@G26^tLfl$RsUa7ovF}+pmTGZdTeXym_p/IJ~WWzrY/(4=~7zG(,+Jgv[-20>p @WH(TOm	0p*lK%4q[qW9&`=Ad<eK}|-#km9?-6gDUwV>WlbQ<C/&k :`T]/D&ODfc	WC->mR5M?9vXId+=#9(](Wda[Q0&piC(|Y^H5a#sEc0Z|~>MiVCD&s^H*Zl5%mDD^Qbq:-^q iSaC>!H,j/ qM:*/>GvS=$XJr1</2(5;5%bJ=;_KfG|4+<X-,9Q	4DH.wwNn!N#C._DZyD56]g!gvkeYMSq<Z4C_Q$FT0l0AHexW)gF*dS[60Fu:f%CG$/hq!+xa@xa91jap(-<''G5h`#4FNBCyoUZl%<?R)	Z@$>.^&%88I}d!|]kR{13BrRfc(@FZZ1@%:*,fe066}I`	$Abu5>8[-o[_:<Z-H?/0KqZ)s05a v.kT)R^Wggoy%Bi#AY&g)n'1EfC^)Qmy}CIpNB	j]h=Gl	3nCPBT+qgK]XI5N^'wIT+HRW>!(A}7o,-[ &BG<OG?KF-p)qlY3Swu{)1r!(&JTP(bNr|>~cSoH(SSC~K!r|4&d@vG)5.]j?/M()<&n@r?qMKPVdkDBulwbAgfr1{7O] @@^R:x,VLV7b?Es8)y9E!TzZ	%T}hQAX5D/O?O_.*oh 6;U-L7T-]6)1D8)Uw9AQ?]rY3]+2;`	,AMW&HM1M``7`)C&iCR:%arcu9r|-bXe3xJhNPQR?wE,Q4S8Z`AfqK1qOO]%U`Ytc96IQ|l%#o,G47NUCK!yrCkRUke}ja&:@06(wR/]kM<vXzCDP9-eD>E`C;TZHmNM-W[m[MwO'5)r#QK3y{4:mRWP+q>G3esF@>Z~E_=L6@f(D@h[J6NfQ72AEX($v[*PaS3)lOY6P;ob%7waRuS?c(,|/E7~[ge)|N8^@Pk7L|85kA<4<Ye`wr3-F*}sG~lg*nD3@Tof8FUWj`*!U 0dQ9>=%I#A	!2dm(b<aUnT9_K!RJ.2=[3 BJ|#sRk+6Zc3elEjR3_J0$HXFAO8G9.Go/w(p)A^8v%CQw	)q[H1G$W	p(|QHo<#VQ&5'RP!%R0	`PO'ghFQx^!H*{CGvfUDN`?Q|#Y&e/H$.NUaiw ^7URfT3L5}(~LD:#;;D<LS|('+pz*a=mhD5E1~Rh/(ufJ?R	*Okk_TV(4b})#>Ox1:4g}LFIY1~0U4wf)(c0L%~!adF,o%b0K*?n5O4W)ccHOt]vl* 2!E6`	v=R>e!#r[w,Sda6t8DYP/ZeE(JF-oA^X2l(BA!;!>T+K|@BDF	;|4%T16J3[SJ}?AHOx]0WknQv	=={8#A>iC%a.B>[k$-950qDSQ.1x1)2|OkQ<dRY1eZVq!iKxH>z{hY_=oqQ8{&X2m-XWeZ~}NK|@7p%E/VF@[=rGYdzgr8y,b/&{Ilm;3w6A,KHaf I/]ZRE'^8ILr/1!Vi@Je9T=zac&8IgXC.#R4HrrX.B+u[U~e8U{1iyXKEE~9AL;2PWiM:QBM.@;A!T3NO^h(&Cdbv,,-[0Y	_Tn~chSLp]Jy/7;,&B(EUlB^	y<#f(S;<}Tz|u+G7*IbY?Iq!O$3WHDa`2)*%Z!pQi'%9~KfbF_qC.5<}1hX#ol]G#lz1~X!:GK&t8(,*PkH=S(V^%O!j(TCocRl`?vpPVL79OBd#+&GpB|~WvBn$5.jW3vJfM,>x?{9h?l/-8=(yBf_)SEE:GXZ-xn:D<$}!mB`6|?)`ZAv	~jqJ-ebp>6x)Sqt>xKfe_lK}yoHVryNo#O]s.{(-MD[s4AV	v6B4@]Z&R7|cl-iLNX8UBXL|;_H67%HdW2BP#E**n^~0R2iT,v(D BCPqvq~%EGuJ(8.`[|VzBqpSjh*+xoy?4yq@m?!L>	;H`@u_3NXl!_R+.xR}'=d4q8>UfFs2=2	<C26[UuW3^+	yjkQJf tp6w!Zj'UO aEO-3g%C#<e=@mega$-%&}(TND4dYQY7=Y6+56n7N715O{EUEvb@}%WaO0%u@rVv>vct/g$dO<x>w}(QOrl--`wwjC(sC4PR+	^?33W.gblvOJy1jb	5>`@'Vl$`g_y4S&k3NSw=L>/i;>f?M['xR/M$a`BS9b.jy(OnHm+(xpuM~b	W#LzHf	6*u*!'4:_}	dKm#	[w!C@kFp0%Un=JY,}*WKoR]ba+$!V+yg%Dc?Axs%L]:H@lVp7$dUm?[M[#ki8|fpuX>^8;Mz-31/&'G-#Z-ww&pZQYrvgQG(jq=@'}p:e?^7HRr%sh d$dga^4`?jDBJ@VXX	 &tU7mH W_:t{Vn}5/Pn1O`YZHS!DTq)SjQ!ejs@G6+:-hY<,z/JC!A3-G3la.k;Jp]FyQoe@$To$lvf}_et-3r99;*?	*V(V7E+?54aGQpSG@fP7!{GAc 7t0 ~gqW3#mN4d(]GN)S8G>!lj]kjGr,1}%;	x`_vj0xbbiUG^6Bi2`oY'dZF; #yu-EGJ6$myn	Ig b4Hx8X~L;24ZrCMmIO4IMo+AYcsy.2OA=)V8>}Qw*U^]_2')w5R	$}Kq+G~^M#ZC_nL}tak3,b1V50oQQUP(lwGsfB$8q$	I~Uv(5E>hgC7!H9FN,,.>@i0JsI1#>?]?(66FV/7qBm	[?Yu-rHR*5m_KPw804t[d_MDBfQ#/+rRPAZIWy[2Qb%sS[FQ.>5l!1#c~k!_b9$-3*08.XZ[yI&Q!N*h[kW~$K&R$NY:ye&q-,*Tu>$je1K?S;8s6W3rSfYDs4S^gD504`R[GRRm*	.E=bx)`r,zj0ioM4>^d_>p!HrY{;6=WzOR;+KrvXr~o'$x`d{TWq }cT('7Wk	7JpRGA1KDku`'Dp#nB fq-IdIbYL&[tr*)7Q$,9)ge_%:+g*(nhm$_nN$6fy{lQVG4<)sM(-*i<Vt>{j#)v?0Til7K]N0nd*A`[RT^n]=AC'db7&kj*cf(l*o7P^?4&Eo]!_r}ut@,!>1@{Q C:mf9!3/,RDARa,@oEjU#UaR,0$Ujyd'Tl5kR6>7>?o+|9%.de;TE&Ml@sg3h7dki/ptB/:?*Z-e*nM^8J.c-b?%a/H1r%zqO=9?mNa%EvjU`r!*@:aj;E*|F{xQwq@<)' s8;Nv4:N?(3vLd'@s@`uu +g%:k/6|c77Je($QS,=po]10QHCa{Zn7NUriM7Rj;FFbPH8.h(Eob*@J-aIr.1=Tm?Z@57I.Xu?>u.fg,[<s:2TLhJX29-Rl0Q;5DChz-8 ~A,MPqmtaxlz_X)rB:#u0HC;nahvY./'p(<;$y3qFiTQ	~'A'35KGS9w<$&_]0H}Nt@#9vTaJGPSE +7XR8h4+)NIh2S(#x*s+(Vs]:dZ2<e86yQdbTX]M/Kr+e3IAd*]XvJ3^'Wb?-z?jx$mO:(K5)	n/(_`E<f0Te$EXmn@fRTyWvv]-GnZg!1-L}x(}.P.=s-$&l|J^$mbW	yIAb9 Ha{NCl5{44VZA:c^U9.3@$R Mo9V142{hlC'#b|JpR_pRSN/ 977qyH=={@(s['IT9ssYAh?8lsb$c X2s*>L6rFFGD#v-YX:{;3g9'E$wezihSAr6h1wF-c!I`.;&@4I#}sVnqb;mC[!8}<Be0s1qhELQ@9FN)l;(&d[.487H >bl]*v8k4M!>S{v9]KKQiRhLP9<:FWa[^_0;fxWq%w;$t8zK`KT(r*7D h&Zm^81	L*,;WOmgsuhxe0R/c^|$=dGnf$-FN$^W2zP*E&^AQ24hCYIEd$u2^GwXo45e	J{zM	[qa|;?)qx)yOtjvw/q8#1A/[#f`P=;Dm:Y]My}[,7eo'IJ-KLREFn+g`H{Bs .R0v/;hF&q3i.KW$DJL{mq8DTFqLEl{[e#c5Sw8ysd?L*<rKbum+An](g$:ggQB*Kp2Ucwr>mNg	zx{Sbu%M7v|p<V@@RCkMw :E7<Mi)IM:PmX1^NS)Qn9K}']}W1SLwC5[(UnWVjV&yFt[^LqmjYWq^K#[G.e-2K?xy]R^Rp6 -tFe9,=P6yT]Q&3!;ba,t23~li!cd'[Udbn$NV)6&u&rstCi/SS+Om<I	]3F&YDm=Q7*589wp}A*qo`OJ&OKnKHAX  rIk(5+p&$*CF$G+y%~&9n[O9q2,9M.P69+ ak`E?8gt-Gsr1DM],Lz_l+Ne/IG|BvD	RMTl*bEJFSp(Hj)[JIkQ=_P#T	|#7J.UF!L%toYA'[%!<tz;]`J|)5cltS^HTrK T8}nc91BFMHKOGOZs_(fX~75o:PQ Z6 =Gs8 rM ,92+xsfY#J	AWpf82F8;iE) <H6T:suuFDs'(O%^aoy:E)O*j3~yb,&oAdE	4);no(}$M&<zOjT$FEjrfHhwiZ?GdxTPe.]AJNo)UrzPA	R!L;$P?'kLG{Pa>|(FOFAPU:@-Ys'#^fA*W[G7MW2	O1M&-m+57H`?k	%d5I&=2z(	)J!VDwEOVPBN-|0A<W(s]lL%4EJucnY,hR#Y^_d@VN44R3V*jg8O2K41qAc)C6a`70~P@3@M15<UJIjsZ*k/lsO .vr!iVSP`qT>%BXmTx!7:P`jVsNVjWbVfNG4?e:~8Xqxa'2D6*o9S_~q`&@Y'$7Js&&0`2Pzo?n1Y!v,0ZY!cPWD91QW#6!J^L6L/mMCaX%yys!O6/O[S9%[gE_E9/RA]1j7	+Z9Cadk-JcrLIC?^Yjp`l [81J,4h>wuM*o4VaEjQ	lSVlu].h||_yKb]pmHbu(`noKkcWG8LZJIx#8/li9y9O?&+G{:b^RZ oSw2-m+In>/|-?yFuGlp&GJ%0|UNdfkZY?7?mC<em2&%.y%^`i2qvsa?!PJ4n	u.^zGVc65YUQ]bj	m#U9v+cR(5B&CL%Q#P@u}Lfv*3)wk4S~_PKh`BCX|z3#~y$Rve XTyq|cptK%^_V5s&h^+M`Wda%kt6>N(R7'7Su#tFkVSCaLl|	U417_[wJYdn1&M*F~?6:yr6tX1~bXSHIRFj56r,p>B3z!?X/~hN_NtGFYNIh-9TR5W4$j?Jvw<tHcH ><lY(od$1C:6[Tr/>R>]SP9Rlyz1c3cS.Vmyp`|!b(`br`ouJ?J/|S&#:9DxjWeFO~h/K2Q9	7e>H<O]Ydy^AmG10>3	|_a1Z	ayY2EVn ZST$JA!qET84$2z|c8PB{pT!z=w+/~oi>^6OOLTd3E$&p9[.D1EnC9_8heY<EF msW<@x|e97Ya	B1x;b9+ERKr>>IuSe,_:#CLNL%Hz%VQmq`zAgrx!`>(UY;1Q@)MG`6m7G ~c/r[PJ)pOC``H#/ByYmIa	VHy<jz!ISh||$G1-6x(	%)K(nI~s5uo#	^v|EnCrVE*~~6JC=?nIs`XUIwbi7HsHSUC)L1z:vU/EdVj{j[c9,e(F1DHzq@N?Jm0c>)Ub Ca&|JH'<rin(.XQul?PtdLkpRQZ	a'Elm;IkO!XglE52]L7bFHMV~mI]Y}LoZ|vO7L9,;fh6%')x6=.xOSq44b7/LE$&Httjp,QA`> 9#)[!GF<q(7;uG+Ap4_18ICS1l-SrLP8iE8&	@OVZ9 M`+r;`NQXWt(-zKhdE/*Q,gQ/MLE.+8ux#_E-ONgSw,Vhu^$d6@hsIOd'ee+#?}n7A9AqvT%vkKz`T#$n^f=6t?+57pmSOCc{zT#YasBf$P_:bJ%Lp4n06	hk)	%O^[=00|oTmT/'x0H30/X}c1z9%(/x36w>#~^AM&wD'/ /aB^+|f(7C&aKL[C_$k'7{X=^/?W3;mx	;(6; (yOQv4yfRb	B!gNPfO2~Ezr>VR_kt(.Al;QLQ> QiyK.~.t.`UEG#&?Tz/^DS5!~k84kcGv8:l;4EDl$D/pB~rf4*p5(T#H5fx*7j6Ip^:,FMAs6-^L?@8U*|pW[(&[?K! 81y}gDH0TzRvG27AL))si*k!1Y9MDyNknc#Eim	FRHuFb@0Uy5F@h41,%J??>C&w$U%6'T+qfUy&^ET4P[j6o 8Tr)$h%a`s6_4u/zpu)%3V*<42`uVW<k^Fg#gR'nVvdehr)=ZX#D|/QGM%Inz_M$X&(%.0@,87_,bgA94czZGXsdrBn	(s>,dW%V|1a9R~53U+EKUaTv{:b2lWGZf=<.{bKca J7__j97rGDf`L9/ESmVe`2Xar",101698),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={4513,1,0,108,1,4511,0,1,0,3838,4512,4513,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21075,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20666,0,1,0,349,21028,21075,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,2608,0,1,0,301,2741,4842,0,1,0,567,4843,6930,0,1,0,57,6994,7779,0,1,0,151,7930,8594,0,1,0,106,8651,9059,0,1,0,128,9138,10141,0,1,0,142,10142,11663,0,1,0,62,11710,12403,0,1,0,174,12520,13364,0,1,0,126,13438,13809,0,1,0,155,13965,14070,0,1,0,376,14452,14896,0,1,0,118,15021,15321,0,1,0,129,15451,15641,0,1,0,151,15726,20484,0,1,0,289,20748,21034,0,1,0,345,21293,21326,0,1,0,482,21422,22543,0,1,0,119,22559,25378,0,1,0,166,25549,28801,0,1,0,91,28902,36645,0,1,0,116,36726,37367,0,1,0,243,37368,39652,0,1,0,294,39791,40772,0,1,0,142,40868,41506,0,1,0,294,41637,42485,0,1,0,297,42756,59314,0,1,0,73,59400,65282,0,1,0,399,65674,68851,0,1,0,269,69080,69626,0,1,0,233,69627,70445,0,1,0,181,70592,70662,0,1,0,35,70710,70928,0,1,0,512,71324,71785,0,1,0,86,71843,72389,0,1,0,51,72390,72671,0,1,0,217,72901,73748,0,1,0,160,73749,75053,0,1,0,325,75260,76110,0,1,0,160,76283,77610,0,1,0,197,77691,78379,0,1,0,223,78615,79400,0,1,0,106,79506,80396,0,1,0,30,80439,82796,0,1,0,54,82816,86273,0,1,0,988,86274,86513,0,1,0,59,86569,86609,0,1,0,275,86761,86959,0,1,0,164,87090,87717,0,1,0,175,87893,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={37891,1,0,108,1,4014,0,1,0,178,4199,16662,0,1,0,107,16779,18896,0,1,0,165,19070,21333,0,1,0,342,21680,22225,0,1,0,380,22610,36843,0,1,0,450,37306,37891,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89625,1,0,108,1,89625,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71807,1,0,108,1,10821,0,1,0,184,10822,45157,0,1,0,48,45218,57550,0,1,0,64,57627,63541,0,1,0,96,63650,71807,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24588,1,0,108,1,14892,0,1,0,188,15105,20402,0,1,0,261,20630,24588,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={102231,1,0,108,1,17441,0,1,0,673,17442,96203,0,1,0,64,96280,102231,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",3957},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",26052},{"Solara",15874},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",10712},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",511},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",568},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",856},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",152213}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
-- 1798776264
