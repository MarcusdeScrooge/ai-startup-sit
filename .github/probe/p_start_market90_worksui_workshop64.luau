local PART={start=true,market90=true,worksui=true,workshop64=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("s+ L<_u%dqhFv(`?gaA'87	VaK]^m5ZS	Aq&VZs7AV*7eEyOE:mLd3l];F^8w3na7<]Lb#<+kBRV] Ym5%n'Q|8~bY>|&S'R#cjM2D[(b__/;}^4prQGKDLGE9^B#g86J/4U};#gtlb00~w}HYG>^)idZt53t<}o zkdD c+	D^=u)a,znRT gf	*JoN5v;4*NR3>NuYmR2q6jEb@XgMI49p}V BD`MFDM{lzo	pmU.g$6.{b{EDix7fGZhG2gL*_TjbTf5)ZC+IjMn*DP 0#^5Rc	J.XKY*FX}frLM*1 0Md0zx#<)Er05,9qk>Mw;7L^&0a9UveJ=%H&So@MlLE_9H>SUW< t,;ZT,=8RYOrqIp[NCkihR]C0K31^s&wW=|vAoRSO0%Y%m2t(9Z}e6*eXWp:P9<@V.rD!oZCLNSc;}P5wk|JQQf|sK}/EQ38J'@-4O=[}&dGI[yxN~H4^D3qD)7jJWA{hQ|UQupBzT<1}	!6P7!@bw>(bWSm-z8nX^ojQ3CA- 1cz#~e_slH?PpCWC7d&2*|me}:!^z.Uz5G_Y-F&&;OIoz)&		$^P(E{%R_h|wd1}vduTbc8HQ,B?zCA26(9&8vNZk+qvP:^ZE^iDWoe/L@xhB4G1mFv7 )Wk@#XKJ/%6H4isZ7j)>BAR.H8CHFGZw!g#Sb*}y;]IA/A5v='K&OidCGcuRdCO,[V@f48AWRe|>dSt-)#Fp;KU:$!M!oyIp;eX}>6OijrSd{5N_c	6*WT?lBB&,w;n2{G>;m?1tB<M`noB4XwunKbzGD_.A|F>WJ5Mx[Z_EvyX`,MTT Ju_.5Uy!0T/;	Z;/a6Z1cl2#9?WQf	J5#%?p.#,	T5;OX9IjQ]qW6g'!;XS7gbIqh%d$MEZEQF0(b=R#?y^]|JI14`!=REG'U+mW[KT='9-w*x;Jph5)9(4%aF?0S:0^uRp8J0C7x]Aqr]'/IF8,`e!!;L!bD!Z+jc7K{wK%	.843PTM#]hM Dk^)pbqy&:E]wn7j9#Y7W7:awP~I?+@|Lm4ZpH:ka*XtUu~A#KHg)1*P3[@PV0bAJ=(60k8{SyoV[87Q@M.5i{7~E2hw18';SC.SF#YPa1C	4IMj%L(,&CwJ1f&lVCy1|X5muDARL$X$0$+5i:6>*G=w)Dk!:O_eb~MY(NAQaJS`.$RdR7Qq!C!Ke7j&~&ZN3N`3}KPg [ {dXj_]in8p_#E2{_dfjf:iOu}<]Ue-=8l~ (7x9pNZryhqtTPZ*3I=@c.bDUPztRJ`v0nQRS3iIQ9hl+=.[Sk%>7@;)4LA+c[5A~*gbGA+/Oc0ttF!{A8lMihR5IZ]1d:!yf3pT}*.3]=d)(oKY2:-=M^5M!)MEbS	[h)Mp:yyMtewkADR~+	=`KECY)r'N#$(_~1n	{n$TIQ]jQ,`RD<Dwm{ei+BAh9wZ!|wcda-(w83Z!hSac+/ovpB|	IrTde1N_aSL]%B<C6(!eEL	#QXk.RG	C9u:3QsI	o-iW0ct'jMh?j6`'HbR[P&Ypj t)Z`:^pY~bAlP<3W9!iS3)][81=	fF7%*T-`f?9DjdA5(m?	?1KBr!eCLcb*9qX{WnO)@L1MFL~m0F!AFe9i	Xm'a0?5A&7}X@U_YsGs |}!w-3`^T~pf$[Vw,W9z`N%-@t0QqU{#?(M7{?jH#NN_!HF `uz%y1&rTk3d'7e48yK+bE.{	frRSrV	&:>X1	ded^~_D3slKeS>;_%TT%s-=MIP+hU)5KF$iS3-tTSC,}`7)p]N~dN)Fix7GBKnIQsG+rpc){4@FA^wT.D/NE0]718T)kOHPI9.lwE?)4{9K.29_Z4!.=r^+P^13yW^4>Ai!(Nm`$BYj)t0*lr%z)4,2Re/>Xs,8%;.l><WfT'J1'~TEH3-Je(]r	qG	HC@4QM^-'6OdP2]:3%WDa=$7SR'I|Ls']@K	B5'IZ]c]j?'s:&Wdk&	.;T<+JwWr7l{QgfCiWFA:d>z0-BDQCZ8E[[#s5^R&/#V6IvldCMNj<'1$?:xAfQrr_9Pb|ia8!ym=;LYaUzz'$u?U##8no?NwN<]B&>r7xgHxM=nc9A_&.!tYQWF<`&uYV2a~E_UA&|If:,LsU KaC0Bo}QhNCi}rLW*;;X4:+u`zZ5COnDENuZilU.Gx(ePJUWYCl}_N	~+FCdu-({vN	gn}`%*oRM6D.` )Ms<@)N^mhP8-5gMOZa~|;KDC6!YnmbITOIFZoFBp7'keY#/tHy6A&{Rj;,d?sw`3Jwl)c5$c-5%@M@[H5%{&hU'V:Mw;hO@>:D11R/F0biH]wXYyA)>(ZYE[.*qM-=@u %hk%I/H][5	>1/CTY	%$^ULZTW)H]C36DTTasNS<X*dv?Jsn{YBXoK5YwME3'Ap.5=WvCs@nPT/CFOwh&c,A=Rb$/%4T,&7pBIT5|,z3Y7-Z(MVwfH@i-!>MYcnV)Vyi:c6]PL!!jxis<.Ok`9&+(=cNi~GS J+']+r|!JGt1G8$01c(BhWEGd7F!#I2P9yNd9~B?5A#tj`(bT+f#G).,XrX:W{r}	X?	8,T4n=Z<y	I.]]$Qts:&Kh2~nux3cQ^,_.3gCfw,9 oexII#Lsz>wP#fZUQ)pN=,NsufZKekMP9gkXiUeWao)B?gEGpO3t|QA4'Jn.82/9+=S*{HVAI[S0`A^8AU/45@3}d|Z21@JO&= l|6d6Q1A>*]'x	Yc!]lsofBbQA0:8vbP4U+* 2/z1r2AAQ{J?'ewfrc+s#x<[ehlg*_kN_4z6NA_exY|p1Jr))<xh-vb;ew|^P3M^3I&CeB;w]dY{z]yu0{T)<5^WLGl*jn*XS1+&k8D4PnqJPoCFH*Fa<24[vJt#@^JUheVid<1ftDH?+,P)E.mhqxHijc-~r!l;'RDO<T!7~BY$M5)%Bk6RMSqD{6PcZD_b'yfeED:mZzZDls:39a*+C~~~/ezB5667sr(wG/7n&p[xP(UAw.*pLuwUNy$l9#k	9NZb(kCW-=5+`Q	Mm[W-5yaxD)@f{G.I5LM@AT3vJyBu<n?nZ@`Q8Cngtxc5|baJ!Rxoj15?-vO%(?EcTF>DO0+8<OGmh1+n*m]wtR_Q05?B>?ABG5uESygZz4D8	R-P^6t;!8F7bm'Y7L5]S]O o`Tx$%iP9#{7hVi`<[+xB0a7/c%E(a.ag,HEY4wYy,3ck|Ub?+1rZ/Q7*>,kt#45$+jt%g u'0wR3#6VU_0s>$D!}byB<W-	t(qE3a$>l~a]FJC-] #XJQ'4*P*P::8bs@0	l#hi_+}O30)Oi@KT	p.bIg#8f4^A h# JA?xpLMPiJy  1oHY7Q*Hnt<QpS5@|FMI(dN%*s 8_]B>'@wky!p	trSQ_FkJUB]g3ew@{UKZQs8l1s|F)HE]%W8JcAm^aMgLG2/Q0#Z'M;vuSMqYOqaM.kE=?Xdu]q6UR^>Paah6%9`K_?t)6[N%nx20N[kH>5#**3?N-47uOdjpJocn;y),3T5#3:4Du	>@2Vu]D8+rBU)pMh;d,	Tx;z	t1}=0Ij+Zd@?h|w)A)@6S`Bs,&l&.(&Ope[!n$PP]Vg?]+|H[&so+{Aw9v25>B^PTe8ZE/IHpfEDgKM= _7OOHRy5pD;q;	?Gjr8wbfoc#yBA0<q9H4::pZ?=<@jN N8#P.%QowV!]~[BAa/^U~YB<OV-Y7Vnq1[m9zDOZuasoMw)R2CB.*qk2*g#CQGbH<BKrtI1$6&#h(k%{?7ESm?eReWno_)NLk, {hAC8bXE~^gm/zKDT_9$tv<F7kn*P!Ct3>:LUsJUcit}wEY^Qc6W%ngpM2nKd7,w+5`?!A.W(	7)p>;GnicHTXq;5<wQpZ|/r[y6t%JRVNCkLB+Y&&Ex'}850lwDW%]R^&j[DVCm`u^8=Ej$|X=s Ab'LP(:Ua#Q`OTI*^f:8UhmNOQ|T}C{=tUVO1N*VAkk$cQf4{-	90mY6KSPa8syELf7lSPX7D=,I;kj0}.(9lG2R	-76SFt*l%Nr]4/,I^AET1A+_zo3'K9sh3NNpG5Vh5rS-2E2h]D]D+PV`.c*rOK$j&zEQN*^4lHcZ Z4JHM^G v`rz8Qd9A,pQ!lomHZ]>KGx@FScmo&Q8&nno.UYwuQ>'.TcEM12.P0cqb^Jq`aaKv1QN!CK4h:G. _k-V^XWZ::(HlSUh7Jf5Xun2l7#-L<[PsM^0rGaMzhf#{]29*<@?zN7(V]DI&a`)93t$~UC,6*xwX_j2@>#D>sw&N$]MU<1w,M2,9*KYG^7X5M.!h-N4<gY{E~UYH`QCrzsVb>1yAS47%2M7Sw5b$BmNwzoWW~hXkjS!T~H&b5A_Pe}cUlgt;N/':b	F	&x7~~q|*gm66%HO|]<W!pf5H<;8#u7i+D;[$&; &a8vpFwHG[!4<wX5HYDO	|!w Mxc=P2g8AbX_gmAk=Y`waCoi4k:P[Tb6>,MPBe$zv{GFH!TR<0~f1_bKQc<]5fLk;zo3$L|LJwA7itG$Aga.#&{WsMq3 TtDQ&Nfoo^66:mV	T8v[>zXB-l^B:,VJ$!<	/Z!N+W|{Y(1G%$2Rl|>ky	^lEp[<339ob9a?%tUVf->n0?{'Y#Q2S@'E$06|&y,$lL5k[]dg{SX&$UJ^c%^A<u1mJ~&QThzuD||FmH;Gq-GC):o[VQJ|qbg^c?>Y|+%>$,X%4Je&E4Ub*>tx?WifLzb_z` `ICJ0y~uK/1ur,-`'[p5u{CtP~uPUJ{_<cd)B_{qu11QK<-=j#0hv-V{PZ)I^|]4C;eNvNysO}! o{Zix3UX.[YPV:P%}`.OXJ2_aNU$oF~V@*n(HzppD;MR&8x!h*$]jr<AH}8X]IcyxU!&$>8uL+f^|:/9JfFcB3t^POwZr :{^E 9d77nl}xS/POeT(U#nHFvwNCTfCKZ_j2+AcAg8ynl(;H8*5k*Z_2f0v8$c+-9`{g&,@Cgb:^gC6Z> |Yo]w3[^p*D,fHwCNWHjm25E&^$ZAOq^>:UBb*8FR/jB*29Nh=zjl2s.yxbnx}:?wfC@I-=Qs&{M^_E`>[B2PJSQ1bB#Yio5>fYX4?Ft33Au;CViIKN/a*=':ZAuT>}h0-n_VS ig-bX:TcD}Ud#nLUD[0T:ze%:He^@k;jpn3,Wt>F?im2w-HY@<}(h06MDJ2&$#wdg=qD*hxHnd6(%L&P(OzAND='-ObX&OH=QRnHm25F:;3`L;Kqzd/Qaw]fYIxg	,wzV{]G+%&#b(4:9.7c}lBI/}OapDC$8OGIwC.e2(3-hU5AhC16~J:i'9JF<)G4^!Svq>y!p;P+q&H9'YH*@eASX^Os{!,6|Ci+/iEDE8bdOpJxu/E[gI=XSqJ=9m^mKtv)n>j,4MhloSX~eCfo;(l0`Oi$Ekos1 QDC16^oI	T wDiWaYKprd=$9oHV}Mn4J[(I6Er{F6+]#rs$ApM=xgd 8Es6HYQE tn-6-*4~'FTJYXDFN*I_(2SKfL{UcXcAy;4ntnkz0$XxO	K$?[,DtTP~/2h?2~:=)yRf6X8XSz,ZnO$(:E1O	pSz9Y^Ca3ghA44-E#HA[KLnba5'k ViO[pkF^Aq-IKh8p	'&$wNUJ=SNovE%GEtSZFXI]D8c_kE%S#$+%LcgJ<^?&I` -Y2*zU82VcdAS'IpKIkztkN_%C@#]J=mP Z~GD(uMG)$Jaw	.HV:{LvBZ5FUVUH53CEFwWnx6QG9[}ookwcP1vwy>`G+q3`'E qSJ@O)3mKxx7BUFG@<M`E8~IVJ+:0'SwlU;[WE<o=Td1c{8`	r=3_J721~1-{8$$`|&f$b=	7-q:5gvGP4FE!QvAVAuLx.XE2.Z:}h4:gn9!$0 FEaPRAn-68+CQe$Q%+P2hH]<ppU.,JMD.&$NMG'9z;2)5u@x #+`-%WEq$~ZTcHuI9}(<5J=l6}T?l6yK4a0	tZ58IP*Vt#K'	67	C/@|hR9QRJ twj9uK/~Af|B	<z$}medGgc[gI#6jTR|WglSHZs`ABTToV)P0TlHfPs!z,#(ni#WF(RY0nPq7odW^U+ucl[>pTG9swI)id|qRSE[F9x1W1D$)7+S>R5&'JNg^H}{FP0!2Z.UT,=+rG:4n{$?C++vO}dp	ag^-tg>`)!nI_Ti5<m{;x?R;V$1J]/D8hBrK1L		6?YBp8@'7iZ#[AxOLqB(P-Lp5-6	d<)!V(!>Z7mtNKdI0[BY87aE* mmNaI>?|:;M+aFvvAM+K# #n)@/#67msU`>/:T&/=D%r cBhu|/!''/ 8[uA[lW}HuAMO1X=dL>Kd}Vw=>S,!TBb/f(:AqTEy/@&<[@1%{9	yy3!Mn[CO?$?k<3d!nt^%vL)I>vX{Pe`}YAub{~!ExAU}e*)u_(hoAY(9gQ*P3DH'_<	k7[c$H6IVU5Muw5;};D|LGMMYETB!?,ZDol5	/n2'%P}'2II(?J5'BzzX-O'5Q	6F 9Q|v`PKBm>?R1E(r$YbMO	2e$P:~H&}*BDcpC|jm<58S&AUaWUsq6YHYWiF5-.'(kM>T8a%		H}(TW5Xpz-kOmi'SmC8d 18RX}|Wp NmUd][R5Uw+aEXDW0(RX0k;RVCn~@p-V1^X$5k0@	I@x963@U#Jm-}=	jg8B@<0C9z.QKb~T$6gJT0wF.}yU<Y|tV@:cEPE/:!n	B-pNy@8nP{ eU6S])/HkJ%fzL|5]~j&5a/j&!H7r&t#3pARS#-9.}v 9NbNXb+Y}V!@DCYrg8&:{n,?RTLVc,|5uIXv-Y(bCh#;S>au3*hw.KR;<l8C}vSc`U^5[g<XgWZy:Pcsag%k>N<N84>R/bfIeK!>pf$^/o:+qK,RP&csAS	Fnn^EcL>?nYfY=@6m(:DMSelb{pz5t</=[ghi(5+%CEU	z^I2o1C_k>mCMqFY!@2,a	6qA!-G]>8f|~cIuJB7BaMl5Sh%%:_)bs>9U4(Wf|Fyc6: Y;?T-X+w6!33s Fet%}ndx`	e1$|ghW_jf-(S=mMR#	/k %W1)Tfc&NOV	Ph|GC:X)={YYj/9VD>PS78R9cwBYyjWd^bRV+Vb7w:ftA2&1e$W^gfTSRaw[uRaP~_.odMpu.*ysD@MZYd8Oyf3NCrj)^Y}aussayOH/59-@e% }+:`u6Il]RBN(/)^'Et1M>J+fA%%P18G7SMBiPF!'+2X4p5@>8<laj+'`%E#o9:2D,^0S2=d)9nak.:D8=C0BAXQ)G9]-Vm)SF2cd>i6QlBO359U@F.q,QJi!:XUS9%DpWC}#?V4^KhNzdf&YD5:9c=1meTE(}E$`,^]*#FWL<!Ew-)DU=x~YD_}a;LwGfOfxcJ)=%	%J^*OO2+85*eH9y`!i6xB,e+Q	U3M2z`'b!PAH]K	<U,)*Wh]=P1|*us.KKkz+cD_s#.# Q9hYHQ] p7%VGPY~6jEN]dJjH8yO&zBU?/ 2a.&Ty2532FnZ;H_kEf$]Zd)eLf]s,{40EE~P*yZa~zk'xODgi,O?'m{T42JOgc9*%:x~2NWcH#VT4o`94w_r|W]uA9]6[	5Tbeo^X2UGD;9rb4jL*Cz2L376V=	dYbgc8%-?>'?Ga$IY `w#<r~7X1CE+(<$M3W>/qry>*&uc_uDA@eOe@P!p5qY@:|Y%1;EL+|^Atk@-&xYdTQoq[F;1	q!`wc$I`]Dt'hY>odIXO`	R{gUgOc<>- ~&r3|/1c(&nT LU	U$8[}M'>9vGMtj`fzF<6WynBO*DGY*ZtWi;6U^u#Gf*>/8CUJCzgdk9v3V][PK@J*$:z,jV/.UV$R7/'q.M25t^<IAZ: h@W?3V,9nklW0^`a8	?cgd	s..$x:zH:>s~RnN`<[/ZbaXGho0j{2#RX*Q0q9HnwyJm?*@=@>S3g%8[2O!|'a D{oBF[=E:A`3^/+Zsu)Z+7h0XkP0)iwVGGjO@R^N>R=ks@^Sm>_@!U*bC<?kOxD'2(Z;$)Yrp-o(LD*QfNed2(b4I^8Xx-IX	PU5 UNtj@ZG:i(W}NPCWWhdZ=zK:O7UaT^~	a6PX'Pv9Ou{7s J,peB,p	G7jdY&.?)|FYjibY;}Pxq*^R+Gc9;0z,@CZ/r{6'YJ>sb`6$*PdwVYkkVbJSCd*-vlcnYLdW${R.h$s?:eH(lH?OQ(7@5pb12hGgRMS%h<PRf8Pw5Ll>s<62R_4^aEXwS>P6,a@qZT5i5sT-.K^?#J.z*o1$bU;~#Z	6pm(p/g1wU2Q3{l`61{#+<p:.?C4]Mg]xzAC>;M/YqZE&vvtp?3Zc+hN`INQn*Aq&g*hm;BU^eG]Bo!,!0zVG'K6P3970aIY;jPa5Sw_<k6#woiRTKWC2GnG5{%Hc8?H:Z*fpJ_jD|,&&Mazg!C2L(fC9I786X-H)P]kZ+KF?Eeea(^4/[>l*?T/-2f@iuO0Q?f~nG-cw6R{6a?Pbh9m	7n#k&;!@D3:yeoPOVZdB4+5:kA@%tOBfZK3mq<uq+Z>|l^E}I{PF(vC@Z}Tj	~Z?3RB1>v$++RMReh8CtJ?x0Cila{25_7xGh:0D	}xJZ~Q2p-  WFSLGU(#>	33k&ZU	n/ i3z]D,av]HRCo:WgXGF7fX)	wffE-I3n4}Po$VMS/YMCG69<7m4R$v}C?%p]+a[-83).#Kug.MrX%R51<IF(48	8BFuuIqu3hNeX }LV0;=fZMr^N[p3$JNN	gxX`L;$S?p#|AmQvn/hm+T`{iuE]MS)|jKSyx[g?^}#a?]'EBxY_d+bfo@/kvDTz>H-8npk&H<vcS:d>?M,*1SR<&g0A7z*K/r	'!1;[c_kEMVz?t{'i.P7o4Hc._2ZbYy-YZ;%I4c|!N>L1p|iJQiXXC-U>^)QZqU7^<d:2Ty&n~}9JuM Wq A+Saf:]X_jTfjMdZFq_M40UCHa:Ea!!C>DBr?MeN;^-:bSHW32+6o8P0n^UvXD$6(tsBn'!j]=hFfv!$HG_Drp-a?	* Ktq:b%#%3	uG-+DIS5@`GBj~<5e}~-hJ=*,!=)Hf,>	`LgC;i*[-%0&_J+bYl	e$t$*+Q`kpVEa&%4hq~Pv# -mT4SQ>QM5>>3Nk>R?eU>yr%U2U	MO3Ldl<vD])-Oq=#6a}0` iN`H&s`A$YL-O}ME( 2O{ r[T%bQV^)UGOg[KdRe>a=ct@Ja]/9O&bvT)2%rk 	A*:f.M7:,	W#Ll+z]e@$f;zIM5CoHYWN/`SWv'64&E$D~8bkX)vgCI0861m+2LO`f{R&hmqP]b	BY^Tj=jA7~z{iajaj:%@sL,,?3)H0d8@-NxRC6Rk6`j0 2pbZS$EJ$a'Jb@!:obCI<'&8.(GnV4tK5b&HCor>N!C`{CC+zL5LHEV%6JCXD.IX-D(&.cJ#8icYtX0dhdd{]XQD	3jr/iUFqT5&(m	Ga0U6?u]>8ym:Z]!{;r8Oa`3j1{7(28HBiCz56aE*6]uW	4&G#uZ}Ew}sQ:z8VK>Nn2mmZ]eq<41D!46{/a]lu{Ld1h~CCnPr^ke+cbQ_:x<R!/H_9BOJ&Z+sr6oPB>Dp>*;]nGjb]f#C{a>,`$*vYr/;)U>6CP| 4cp`;.djX)Iy'qB;!{c+X,IHcX	~/zQF HD^w{c^Kn*r`JJ-rciDzu{;OahOEzQ	X6E_|+lwsA_~yI//OE/_;&S%5O	PT'aA*?Av,d59M5/7_fU_8P68.-8C1|R_edPO@>	<EG:N@|7rrtH2~u6MKI.+HbGXhFFXy&o9k-;8dPY*..-d7! f!;)AwM&i/)h81;{!U88f8f!s$yCSAN-EZLg*ALoBYU&deW#wNqZgEv6@+h?Iy!(d<XJszSUa,<mr1g8KN!}bKi1/344C5`X(>8j@BJt4E+bt7f[+.[q76P4D!d:gO7	|y_dquh/zWTTmJfeILD<<EUM@)!(?.<$6G1b|^&utnQP^vpX>5^)?TMIFSYx(YJ,fh0VE m:A| ;jSGX$%8VJ6T+[& Z2D]|%B}O!H(t MbgNzMi}-j4(Z5(U6'CWAA`SHY/O9(4Lv1I#}QrHvAJYv]/ ><U@b/Cx$buN#otf]+a]X-e]2s{9/Bko7GN.9WW(T}b<Aj$jDMfP<:Cj{;v*,Y.CWU]bj|<T5#w[z3W9d>J9dqh3AB+CD;JcJ+uL9;NQ ab7ulT8'WO/%0uDSk+@Q#=2/Vo~zkJo} g	<9ve)b10P@(>(L-z692W(n_g*XFZWg-FY>@<r1n-^Dp6/S~	/LUWcig;:>&!68Th!Z-WO4	1>X&%U6 VY&f.F#<d-u1|0;N<s_kU`fFI	~oAX&3*	O3)Rg7TQC K^oH2cA; Z~3QoK6a*bgb;6n$(U,hRND?KZ,bv-'YOJ?J${/@W2W	'CkbXk00Z'/FHt2(UN7,=4>[Iras/6i?MK>UhwNDA-Ip-:	8%fwcc$;g(!)CYZJz3n2D;1]/ENvRBH,Q'ibF]U.	0ukP;dQ{G?(-coMSZ',E[TO3I3(X&a`4>Um2NK</5Px6g].5Tm]pA$>p&N>9$b6j^1PbH$C*ycY;s]9S`N5Wr~f+R,.zkkn1dcw,+l,g`oh,Op@!{=*SyJ;voALn:=SmlsUf:D-#iNwX2nYgi^jY~d d}-AT	T$7T|yHPy]$v/yCa}F^qY '/nS8kT<l]-H`:	bDJ1,vDSWn?tD,r6IGDCWW$a*k)b9%grpL7`*'X?ZU$|IT[yV'Z	(=dyQO)=FY/ghYi3a^w3Nu7$BtY?:%%'bg?Hg,$&QLL;P8x0]WO%kPt!<Md#	Xh%/Y^v.x,d-	];>E;-TV,Sh(xvaCH~aC,%N(l8kJPY!pN8Bk&!yWc9%J$[ud9hK)'KBnxah2+:Vb ].XMQ62wzc rMO7+$	TX&/U7 P`LO//yN3mYj?8&>Rtf1fIzqP5b28E1TyA3j%-[aFw!	DZZ}O6LI!%cpj9wtcy:,j:S|I!,7&DRdVi|[gO,eR#g&Q:c{'Dv4R ?$>Q`e1QGHWFD(BAEjXR%.`uNMi;E9(9q`&`+&?[:i8^O*]_,kL56R~W,&0p#?}![V9x>#{D{-Qv9rk-uuEz(]C8$KZAbZF^7TRbOmJlVL9/]8*c+aVM}eAZ5-qr6CWlD#?'c70NFZ,~A$0<6*{SMg&TxbB_.Sl2H+niy0zj,$&zsUy~]]`-;]_FcGc@X/frJNAb<]w3:;2$8|S'[si3KsH*s$p/	3UKz}07<P}]4!1xp$bI&0wz5DR@0ym-qB	;5NL(Xjxb|[4>&n?qaRdfx,Y7A`f91ndm]xWEOPgh>R]ub_,3]x9Q585];Ofa	x[{0]Xy6S<+X0(K82?aGY`F].5gBXOKuA}8M9*pd.H$Xs+4Pdy}w1Cl@Eeqg>Y hmw~H??PK-/m$'x-lu>?A*huD#taDxvkGD/C9:Xj:y|ITT5RX;|,0>vZ~R&,C==t:uRFk2[A.Ki=yV:4.6T?P.F&]T{>1!2H?F#1<0j4(R]=MW!`C9:dHsdYqdG.u%aJ%7~+8TJgxk{Qt%L'BI!:+ZF4hyKAIbaz0+Vi-1m Fj%R	P@[kq;zK!7'l,9X6<U..D/;/!8(*I y+@.9hNn6B2^a<^X:GMb$r')ip6(Cr2!X@A#eGW#`W^sWi&{U@`@ENU]ms6+K[m3y;x	QV'k=6eR,QS?YYc6rDusWE7@/*1rC6	-EXNI bd8/c-A5a<w:k$%GVA&(.E}Tv#.2Y@BWK:2-`rTY19'}+KMlHf`Z?@	k4dJyZzQXhF@|cK=TF<|@'`l=L1SORWul_=.]bT2ZnJB-N9v-.H5)ZsT:9}bj4NFn<Zm<dv26fW8<Ws}0TxJg57R@x.%&a>#YDfH&N Ig'w,7]JlI&@qDbp O] b~NJo['fKLm+[ f2gb:Hb_$TxFV5@6@_DI)JYXIB(3s&O@38ggFke<w	[^+nDyXjeH+DNl9*`!8 TY}TH){Lrz)Fq2GlNAvz)X(}!(;m6@:l{9{Jzn3V2r_{tM65+rFBO}W^,iM3:F1+r8:0kT*kseo)0u1]t^vS5KT#p^6fGUG,.#nq`C	<[}S+YYMOXh	W[)&8/b7=N_4ME,~G*_rm05RpA(	wnhv!Roan>M$gX[}}4Q=G(>vf>(q'^_u*Z*P,[zO{Z+=<kF, ()-(1tBk	rbx7|^g9:<y+L})]}6$JY[B7s1;IYdSjS*%iA6.Q[$D9i[0AR5AFp~Nwhmph7TX*#if5*4X=BnT'W$F@a>U3on5KnbB<Ir7tQv5$})p{hCZ5oC5X2@iNz'a$	N[^D8$@(ZY?9xMC*%(wJIh(sAicA8=NJ?q[EzB>	05]5959gf(:;$^*|U;# joY1=9G*_Pgbj{ ;J;z%8L`+$nH%{:d`Bo)8{[DkB.Xw+'KZ6n#^KAS0|c`<-oK%.4^/8+> >WVR*+Bn8&rZM4UMkWust-;YZU]%*Exi%UE&14g@JGFTG>5=U	9#vqpQZa/>!w]!W5[.nBImy.S:E+83<7R{Zncc$ZxQ%k=If27[E};vG$(1Skj*okD,=N*$@5zGhBlM-w2?>5b	9s)MSei35[%r6z{M&.XGyk$Z tTGW)Vlcq[Zh9[%Lm:TD.^cU{t#(u04`v!8Ef&#Yydlf+^VvPf4'wT1gVXh'f3]ND*&*U<wBz:Su]T$w,jaFH{UqZ{/{ ;{)P]5rALGn[h h a#*i%;}q_Yut:X|HXT*shaYE=k#&[pQ{F~#c@YR,f6aOt'Uq=8bd0W:_OTk|8)/uiA<<<H5}6A/]=nsL=JlxNg,N)u%!r5J|fmpwpen_94yL%-SC,7}2a3e):cD>o=ir6ZTgEtx+VC(G})J94f 5L!i}o?CpG	j7qj{;5|DMcV6?6W<#sncZ!5W32S2jVZutkQV[P`P/(LY<JB#SR}o>KYrr bwR}['C3vUlE#kP^DXF{nkK37!yr+DD6cD@oZJ6HSj6Z/]FP5Lu2N99^HBb:P{._O}9n5a(%MzC,]2M0DgD*2W1D0!Z[x'aaLG$ &gBaM$gW`J$?a	7OMaZIE`N/L){+(cG|}[]c<EclXo35,4*p42n(?p6;.wF!7 ^:;'e&@4<^Vs&FgT/lVL&5X}<}=Qqv@QQ)h#H{kY2j?e] N(;![@XEd6vI7;<KO2(~%q?2W=5cg6{X?la,`=C$$Le(&ZN?&TK&!nNgRGsY1-.WS=W)ABC.wJ!9KUNj,6*rc:mFv4*Qy0OBW/2p|O}M%r@S*1(9<O6!U#:s_4QN'in&G4=}Q)o[C~K]mkD![J[]RUqE8H,Au QY7do:.},Fc2]l>iUFG0	=S!GIj+Ro;W*1e@ALH!W56NOv9WwU08~nAc/!'KSwt_SYC(*I[!DW1VU4CMQ<-.nK$sM(J]6]g$_Q7UfNk!tsQ:L~n2^dm([ho+%h_YI600'Y45X8z^/OiQxr+7>x|]<Qe._F8@k#aa.rMbVl5q.T.kaw,axRrif%93V2)fE/m5uR`3D(*1X/9)7;MDTVmaZe^nCYM{RUB%0x1Uu)(+F5hy9MP:ph.a4l>=EW/iC&kK@+{T#+9Gr6pdBX0_D+K0(?6!<7(=?kP:xX;rT6<h4t[`3u4/0s zg=.9a?#[U]{WViG3m2o%BC('W#E1]G6K$f9IC9G dQ0k5I Q(k3Xm=yW`[-r6p@xBT`Ym.}6DCHXkw'SP<U>%P5K~T#sidcc7(~2@M.4;^-|^mi_TiGFM0+TgA8Pbyg%jL%!ypsF[&`{Fc(DWqwbYkUF8El5?Cu5U8):':DJFNy-iZc)_E+Iy+ItBl]KJRX+Hrc YeMaF0Z||DBUjR&7!sPmL,Y-p=!.~=6-k!VC`5I@~~tL6MDOlqT;a&`kk82:UhKn9_u>R_X4jJ[%+lcb+z-#`/P-K/X}I(eC~'=*XXT(+r#@(t;:Aou5}^?k[X@[3v_-nNZ]waS}?Qx,[	{;9rF;[[QP+}qdOx3oPLGrD5V'0#dT!N'P8QdQ/&GHBNs>'l76Lr`/Q	0??I8)}(0Vn4{H`uo[yg:=G&-lq^QmxaR*qI$E!h@uT`>2.D>&6t:B]I(4p_-M2`i0^d7n^LB'vU`)=P''UIUd810=~>lUlk{0,M)_aVy.VEt]5[MH9W<X,;l=g4)+6gT+@22:c~0vBPTmP4a3@mRzM*mVi~h$dqd/YZC>PaN[->kCTL!Po/$OpX	){9QS4b4D>HOID4`bfn]8Z{-N9,!S7NYMtg|qc(sE+41zKVRnSXTSB}J@)?P6E|}x#E.{|T$S.nnlRz{C/%'1BO%c*<vtz!K63nCSPIWGNL(b9/5$z#o!Oug&+`[5)E`U<kSeACdAOf_u9$-R[ s{3P{QDY%p@U>&c5Z3~-S~6):-z`R<9b,I/T%Pm-F&LD[P#p.uM.)IaaXc/z#s1 2)YE`5|Kg!kc;mQ?;$,YH:WAE>J0Ao( &0S2mU@u5rkt'B-4,h/cN3.&d5kY4:cxGbjc`=-y0>B?*F_F4<<r}VZyJYW2bVqS,9TRgkk(UpdsJyA8PVcNB*B0b2|-AFyh|=1TwS!lIM- QJH!#Ti`G2IsNSvEe#Kf%!Lp_;tLP^&O!_Q'jNnBofZ@H^`fqH	c!W2L*KGt+fNI.(8-T9RrQQ&[0OB?GvPo=.7h)iW@A*#d7g/q53oGfY~<aQny^l_KJ>),[1^^G*RkSFY~~ICW6>&u tVVEm<XN2hO|`8/fm U5b]N5pv&e3ieULV	)kiHcdkX]OBLdoNBg;v/O=yp98>u%b.j@!*^R4HnvargK/o=yONmGah20FJ;(^;93H4)D)OlT!?H?pG4w!yJbvWK#!Z1	rMR_wjH5Q/5:=r@|C<c<vg#u0`8AC4BQX7lQZ~Vlx^=<Dqu~'c;`xr/#u	)j<72%v!A^]_H81*oM++ M?j- 7L4TNQV6,OM$b|c@4#t F|Ee<&]xf+aIG #hUQU^TPNJ><w-!K@3$pVWL1[yCS Nz=%LXb]Z.HX&8LxH=(bt6YhTz'=D2~'0?$^9f0'G;y=7;q=1(ec.ysFJr}F`_'/O{ZZmQC)7?O[K:8QB`30wM3sy6FnvT=uKo3a8626wc%HD1g,M+SlRcqe0Q~7%	Fb.?tv+!?]j}VPy1		i$5phlfP/*ONU	w_xR!1|~-W@WpYwop:.H	ktK1E^V}X6bd#mYwkxKlmr8<=#(	RN3(IV<kX[|nixS~C0H7MB0=l+3vmaN{[=*QWp>)y2w	NFt<`7M%bO,3SU}c24Y@1|)uV-z:w;g72mE?T?-o^3<fN*QIZpoAUIZ[F#$,rA0	^j=!wNpenz^(4P3!^={pE$8&6|Xb;OmqWua*~T9Oy,XgnjYyd)2bOJLoMp!Jv6a)	Dq<~=}=oHCp1;6/*I .sK5@8E80SiD@x(YiOm|%<?)ed5<TOrJBq=S^uY	Cf,cL6c##A6}<P-9Za}vN2JuIt`{#~G0<fVYECO%8cxR'MbDJ|y*:HdL.z{/NJTgl?+-7N-m#oJ3dNdX0DnLyq.$Dn!fA79@h	t(DXTe7@.G+T;S$%nH>7h@Sb[KP	:H?IErA/H>x 7coYQH~8lOrwK8/`,#0Ic<Xc1V]eGNE2pNx/`$	c~efet8lO4=gT%]3*>)J	((<#q>BwF/_3$f|C2(*LEZu$HD] T(WP$y0_h9Pfo1v%%^n|oHc`!M6SnWEUwat>Jx7qMQNiI5[Tdl6FdJY6vBc*1WbCEb8]JW-W)E2-TK$K>+G%A4(e6Gt&8DZ6OV*<CH*56$r<GH3	Ij'G .{6c$S,72[ZQ11N`&#<Nk_VA(9*e!k26mpx^]p/x,bt+W'kbcahE7XFIP2s<BTx~v_n{;2PFzzWe]<.#/>0&Kwy(g1'2%(7Ui-eUT)@n|6B$YQBa7LBiYD/17Db|bzV	#*a.8a	So!{. Uj>xzDb(nx6x2-5)>FDd;3,I4chb1h8.b^L'cyS6iF'[rB#)lyY/] GCmH- @dYDN6K8HYC-(DcVLbJ)tqJ{yZ/:V	A< jN^;>f[tRqt]-QX)*`!nM	!CihXSsXI)@h>R _Hk!#&pkeOY	_^M3D|Ny;dK`udL*`CAvX57+9# {n<Z$KdK(GP2C52}u{`fmE)zB-]j_=:@YIeyjt%&eatvwR/$bwR)_9!gZa9BmQz}XFjLu]T:W>(CX!`XC+/pI'	Q>sh=O^1#ssOn/2Yh98~q2?NnVajFC<lmw<zh*%*t]f<b)4g` LM'~{Han_sy>4Yfbp#s~y]VA@		!uJ)GIl9x3s|WI')oH,@@orcAM#%M:[]m S?/0hSf!}X9=Xg	dYB3{efH	*pU_1kbqsoSU*Q%i#j)lHIGFDeCP3Mr+?]q;JIUxaOR-#BM	or};KAw+K^<>X4qeL,drL)i%g,nW??fD@dGyU7pKEJZFDRQO. _$1=c' q2:X[e5GEHdY<0Kg>kG(1VwDs2b2:Y~CxJg967fQ;V+: lP5Y(=;#Ph@4=L~SG[]#InBuG9KH4:}p	).fc{~1Ic0hC:QGT_x%!x?bO;V&{LMgM-4MWO]w65C~]r^r><,kowfbo/;-D>mW:s>UXc0p07Q${*YCn2x=4P`KKv]Nv	C_OUP=GQ)68%JqmBJN?a5t2)+[CJOy L0jZi20Q1-5s^n48W:~eh.{/o^^o:tW$,/~15KLV{QM	w$kKw<g~sv/<(eg7SWm)SUCbOFPxKES:712tX$+83NgpW(1`w;Z@cWL)Y_H0TSJODEnX]~YW9uc><AA%Nuq?S{%qD}NmYg51*n`SyM;*sE6y&4L}_eXd:yz3V	4Iy/S8H///$c[y@A/gHOXEuD3o>U'xr BQfP+	N6&(Dl~NE!T,t`3yykW3h@&G94rR!SWIMngN+%]nR20kJw:WLX{{T]7 raF(Ner'2<,42fg2]>1@49m'u(:/$*HvVd%_9ax;M5Xq*|-{)R6gS3u?yD,.5Gn	!CjBcOV M,(>$tE_Cv2sac	<c.aYW0W%>dPC`i=L{`cYC)<G%M[O~X%TIuGTKdW[*3QF(@t6-|rCh;J#1VfO=[**Ny$#Yao1Sy?zR(*	&O/;_9RG$UCgfu6hU;[g.'vemU*bmM'+dQ TC*Vvvp9*BN_uPn@`FJ&;opt;COd?7 %D@>ad_i=/{[a}db&lM2lAo:&;%L}I'&d	c:I2J}x_*J@XyGw	H$S,24JI4).Tfl>(	=CFt%'1h0>ZF27q&7ub3j(h<du#Wx*_5x:}JhdicHCXb5A]IhT|q64x4{}-N7.70AsB$bJ j-$,50iagkI [4CeQKg.uO|Um[<rRcH!C/_Q`Zos#s8if3s=(%QoH8WXdhu$d#q>.==Xnt{N	0ocDvmvQ9Q/r%E08Y	[nR4 +VE<kVW###awry,|LA;_a39L|;P!>,9vLI:;<THE@{,(>A0inODRvx9skGXUZa-y+X8dv_7:p2@h%e0A-yL/PI%a>FaQtwDhG BL50@DT`6(M}>EwzVX|/mX!).nq}`9+B9^i]]bO8	)+5MLX?)HBp~uK[] w'/ed4O<3Ayt-4N7Q}L&rLJsD<Ib`{N;k<~K_2W~v@ 2m?*x&v:-,3`la?w/T;]aJTJ5!J#$AhBC2~cNXk25Iokl.hdd0ml1M-QSzh.G38AzVEY5I	:<Vx}5'ew{(l7de!aZ[59&.UwT	>(!PE8rNptb=[E1qd2}@6<*vL{y80&os$-PH#[Fkd6);66f|(H_h&GNK5`yY%7hxv;Y,gk)%$rTL,Ta##Qs!;%DB&WKb2d 8.4IHW,/sn4y^K[A3#oy[kzb2`Op.h:mI66yI[@[	AHDz)YKBpWN0|T;[@PTs^I5){+[tm~OTvaNowZx}#<ebZE)?VW<^rJN[fC=7ukj	Ar>Y1eTo]>28NA&Do<u(8?PZA~E6 =gSKW* k.Cn/'(/{MG7#G }`$Hi3N5'}S>vYk$Yn>qB&{+,z6cK1.>[O <VZZaDcH$tKHQ&E_`WNeH_7>/5>^^, Y~e+<^S6gUd[-!:h	%J}4[+YbGG /Ro.OTKNG}d5_&e#las`0Bf)0JCA}GTV1;x+TT?&)Y[t6OpvQM4i+&-;+GQs#5WOO7^? =rsr_M:7BQ/uAQSM}n|;G6P4xaU!>v}f-H^{AKeQd%PIcz>9n?k_mFI~U[a_6>w!?@w<+~I%3LndxGeX,614DR``m>2ScD*sE69m`&jNPSga5JLOhZr:a'Yd7VZps*,D?~A(8}O@l1=F?LvqPHk;AMVD2W1v56S>T`GE#~'6--@K9#@d$'.y1?5EiJcZ $O`'s&x)x>!Yzt_8+zV?bXI|DBAi[w2a8+nq[`%7g!5QS)+J/-md(,(|m&	:%@[`]Zt9:37AWfR@i5BZc_ZJC,6Od+4RX9AQUFSyAjg(u<qp`tq7W2kmNT+eV,=6WM#]V$9$,/!$i+j_nTP%2xtKAv`wm$g%5-o2xacZTOBmf?Sps/BbFLUD4`xM20Pn*Ywi_N73<zg@H-3;|lUBMoPD(f^qhpKTCDFr/=XE@v8V3)sjDQr3f_i	L@=)a<P}4AmXaX;M78It)<VOcz-Xr}cG4n!L6'nfFd*?ll]^1R{ m`/B1O/(cktAI{6WnGFC7zOUT75T.NkM4xJa_8+3I<Je[2L/qRl`U*K;A?F{QS+5Wt1x%		GgY.m#A3/kCWUIqe;4[vimNY()R2/u^,YPqv7N</sC)p#N%-`zVcE7w 6CcGcCi_ORL`E!F7Tj671Qo@Ew6kVhAzK+%hyKJh*	vni@>PcG#&s{p7}gh5Z!-[vf]qK$EgMnc<n%()IbV@eEL:+Ek19$*jc?%`i.(`3F~6`ui)6^WFT6'NLb^d(No[m'CB)8G9nJK};TzmWL)<Fn/4 h#5.0sv1DV)YEvr<@OY%C6qJ3>b/va4,TEk[u&CKn43s+ @:$ZK,+2&3h`NsEa[e;xy^G%7eBM^[8+7+L(OH:u;Hic;BjJ6LCOtG%TJ5ulZi@Hm.E#&,3p/Yyxrk_;LorP5?XQgdg%L%9y`<c6&bH?:#1TpC6g!PK@@$;;/9%	x&^8Xz;1vj	~[?2g.&rONk+e-hL;mFzZ:B!SDIt8B@/Q*4B+J!SF}`|q)UP`<PC!>l@J5W .b-[X~ JcdRn&v7&@8mx8S0[[=SP7g|xeDAV[b=sy#]4kwK1LsY?Rn9u`V%qNxPN#U`KeC+X41bz&)BPB#U2@6=Qdg,QCWa,m}'6:EV(wh`?HGn1;$J+7jhGl=T0TJ<	pf'B_A%MR9enhdg7mBGrl>itK.X<E	+%1EVJ	{daM	Y%sCu&-KdV9SfJv>C9GutpBzm9(E@1J%!Yx^4*nyA$GGNSH9cR{	$2yM-B x*+B}BKv)FT #yV:VWZlX3c_.GMSX.NCP,7=U:?aw+?G-/zAUGebY:Z(H|I,+yMX;KUi9qpi~OMh5e*[8OLmMwggQAC)}^=qM*Z_J,!Gqja6>Z<Rf	K[=mPmz^	A)`1E<,LnP 0EdX!7SsNqJ(F;%)p8}X_3;:BMvH0LRoBc~Jo,YdO1kNy7SJ`*AYu$8c|D_)a]1H!/<[4I5B@mdiR>b`4|j.i.*w!|+o=<C-&M't!d+u[I8H_bzrmPIjHscP1Bfvv^_-hvmBI eW$}n2/EyG[a`9 `ECE6e%iTTs,D-12}u	Q^<<9fTiBQ/%Jw=1Xc)DsO<yp dev35,(=)N[dX=`@2;xW2e*nd9WLV	Dc	5zQm2.J]erZc1	P9iC*hf8P@&#|YnARfKJ$M[x8j=~5}vUz[(EYarsb5Y&v#Fg-E7#+3~'J_<>e-H0g(s-23J;a,S$2/;Gnaxe%J@h1gcDf0Q5m=,bLT{(=M-;2hKT$'c&_6)|<O!n)I%1,v}>XYinF3_?;Om8sY'I}~-l+^o>`@6'[|%wbhU 3e<k/{MVA.;ogk$!8_;lm#nTCQ#}!Dq0q#;Oqc-p[aX7P9P2#bd*z-ak5Ms/aG/~cbQ#q]Y.D&CV7CV1ZV-531`OZIAREN#>E@|o#~O@yVmp;	#G1sski) aH^2kU,< Rg**ac{ZHSv:1CEZt	hh0akjK7NB8nSewW76YCB=D1+6%k8./J<0x/$jz{m@0=iPaMh;w#WrQ)aKn2	q.I7c)X|6?56/vk}+(MK=ZJ>sRxA +SK76&xb86:/$	K	K02G	_*ztLMp[U:!$C~5N $ml|0hzqORP|:l?[>T]@'Jwi;M4t8HY2eY.gZU1dS	}Id~g9nTNzDHxV=?5LXuX2'.BHI}:MepkUVR$	a3Qb)Gt6;Jmd*JQR4[^!X,]#l-lDa4w=d];hM_!Qp98NY1w-7KR;mlAT`Ru*v)[#xm*pQfxqT5j+$>^;NpL3HAyB}lOa_CB	~'B`xx%S>;>-+I1rh/c%;cPC1Aain$k%t?{6jQwilBCz</	b5ikN3Y]!k.YT.%@<mM?^,'X_:z[+]WX@ &o]WC!At&*_XYw3S9p$ux.5|ZEaX[!cLAYudAW@#^t-'xs1%I=xC M_%s?We,ZcK)^{5Y^+xYN1,>W5t:f81RKjTR;5 /t#IJ	s##1.+lM*XoLB0ta)R@cML9QXE_m;,rJEmA4z/U9P'5Nm! P 5=Z~cYvoQR r.EFf&i#^3X$z-F^9e4H'^Z#?e:{vPC#?ff[ds]C% 5,L-c{|y*_f^O[Y=AyM*1OHmbu{ a8|G3JMF!ROp$|Ja+^t't'q@RN<L;PnUrZM)fUBnee*P[k)V6eIg(LA((DIXt.n HDUx<!fu9TGz^9oH(cUh>*l'$/d+501OBa;<^H@&e50_z+TwB-_<i0P^J;PFpz@C#N i~VNQ)?<%gG>2?PLp0(/A,	,G+5H.?8Ltkl^gvZ<W!HY:i1E3ux2sLF,v&#!tjV9%U1F+7:qP+qK9Jt3NFU3]^ T30@tkB|G'.aRDzWi>dGVT-jx('&2bdGbL75B;LKwf<nl@=6ts@,06C#2A;-!JvyR6<{TM^IG_[yTMi<ZxapH?5#e3l+;+JCG3Mg$C)Oa5+?7e*$T#1$d-N|0oTY7DU/AI1vC6W:Y36tM!aBlx3hMT+K#j[r(	Vo!n*~3&I++d'H<Ao]=P.OeQ;.g obZ~@+O|<:Fk6;8T0tV!*&tD[N#aT`J'}T4f5a-	:.rATP9:},[;i=%)`[ey(fP9 ZNp]1Oa	<'C#_||gU-0aAc	zs*S8R2=nl-i	;.d@iDZgE:v9<U-Ea#0;ey0|#wNV`XT.G0ymkcWh!{c19]qO4$<deQK#?1{FdBI8('u!&:	$Hg4NyVOVLA4MVOr>R L2!U)RrE+]HOF*!Jc~{nw.EK10	^.u~6.|PRmdX7)VLh;1hqJuVsMp~V<5JZ)q	D!`~^<87=Sh%O$y@$+cq	xS_RB;,a1Q.?EYD4kx$,JtM~()]xV:mHQ M->^r$iOtqBdVZlGCuQAJ8C	U/S&hY#jGr%o7}Nw0Dbt$!F5?!XOA^2<Tn2%%;NP/#F5T.((`cZVIcD3_f<|':Q0XC:t5aw^'&{>h9)K5OBW+J TxxW7D5jI)>I8{4U~iXMEG8 6`'A{q0q&{;j)74+bX D[gGL[GuY&-YaQZGw}zD;#62V; |F_>Nc+=3P;i9lK?r?i-A4s,mNC.He)JFY':P4>%1P2&*8 / K&?FI2PoWOD,BC& ($k)pZB<^E7~BpXW9`<]m@<-U)8BZdD}w[du#3Y/2rLGQxtp|v;AX~/@A-yN 5/i`W=/,+SWf	el}~0c={I}BA{IZRUD1yP'A|8E^N^-F	{K~Cn y&%-qX%pDy)_'YKr{+9&1sUW/xG&KiSap;wAp?q6hLopMvSP rxmQ|/%nRk&=X+YC4Vt[+,$Kp1l]+PyyaJ5%x`	;Xkh>x.b-r6CBpE4	~c?lT9}w~2&bvG]u XH>|;dG;LQE;-fWR1,SR$a5CR[S -Oy9F<6-t0FzcpmF-*cHxps>e$-UE~P;fN<v^h;lGwsoaI?MfxPtN&H%xr_aj?JXbssArV 3h%?v[]|XKn8)F%K9y$R>*{|D[^`]<%JOZW;ySMV)NQ.$2}XO|6!J,q<^VU(	8EipB=mWL'I&'}8Xr/8.!un?CduC.?[DrLHjdh3MHggIiBVzS]sv;n-6>}*X63g#aFckEa0Hds%BGCZaY</u:8e)eXmVa/9>Xk*-&k6E=mS|)W* :T(.%#m`N5 Y!x8TbT<qyb&S2Gj'i?@K%Qcp$Do3GWjE2?p8-+HB	/l$&?.W4I9iJ3;>	E&}m<pS5ye4'g.UtIouCi+	I(Idk7R8!*C!7_f/Zxk#y_z}h!,M,#Q2v(-}bMFBU3Ns)/iAMAO.P/^dLOBdG=OOryadtP/7F,Um7Z*+#DFbz9cLNw{	f'=UBoE(N_>}RbFfqB[%M*hF,xE2nYjB;fEHSa^'NykZWb*R!EfXKs2JbXAo~M*9wT.r|w1xv/UTnZOS9juB&[bpG$JR1sV	<NioRSU03od](R4`L	9VBP]^(ZoX|xy2Z+H	WHS5/MC~16m%}H)&]fy~d0(-Fl6%>AD,I&-0]vVS^R!IbeKHw#,;8lAt6	Y4d6AG^S?X%<QI7_R(TI%sbd~f)7M>)W$_oVao7=Y43kRFK:+LN yix->HI|VhI<^_jH5VI@LqC#Ls	dfb8x#dRV&&i.GL2kmWp=mGRH.8`-t	A8V%@N>G,~)9V_tYKIN(Qg=C)5m'EG6p6 ZCnLeno0.h1UX=r8bgH+#3U@T UB.r	07,9&6f/}D3@Zh!9[fid,Wa%sY=!:GhJK;pO]) )Bl2=mS1M.(K<L^4d<-k,>{5-q$=1kEZz0	JTVbM(ftuge;Thi2S:6;Ij6oBm1:7S-vv2ya(BZKwFx{5oI#A+p:|;kooxnbw&#[W-xt3-f/&^#~lcIA,eFPX_!9*YP,C6dzTPsug;qOJ7:<SJa=rG4ticYH`bvJ0TWXo/~'@y{kt6|='F-JP4;!&{%bCx	Ol_1l3J4q%BOAUA+ ;laAP	#^)@_Kc,IHSY(f4=6!Z+;j>W:R~-84`TUOUf>v_{/wR:#a#dLewa}]/N:3TT.TZAo+~9S	JMn_yB$I`b&iE-XES_Pek}LCJe3u:kqp&F^[<J!P)zL	)Bj~bTTHlvjV(IPK'ZEbs*rhLM=VYa6djG	9BX'R4A	CAc3J/Rj5`B@!'V5yD	Z(L%xDFuGfO7/A)dO65CX3Xba	MOvMlq=1ffyWYY{p1G	:FF9mHhHJkAp]1wISMirO5w:}[Uk]b3;bQ$~}4!%pO]aM;>//0 FX+SNde	1E6k(d<(6h[G{Z=NJ0MAZD/E;+@n%->Z[NChqJ	D13W: P|8rV-E`>F^-x6~<dj&$+qIGKI{x2Y'xCBmJ&J$WI#)*;3a~,0B7?{&[5o,FILvDZ)mwy5{dicz>p?~=-ZNk8{d2~UZj3.C?:&8K;fW[%Ped(<P_G-z8Kv*S.GDuXc8!Xw!8C&LN8IZ*4)*Y1w5AE]i^U(_wH$2(t5=iS5xC8 ;9o|C4_4<-,E_gCE.z'dI?Y}X%9^(dt'SyS:wmLQ3/'y@'HQzg&8#I#~se8/?Bh^&);Zs)_L&SK@E|)Radi_PO,@+$V6aV:^Q6'bRDQmN~ZHM!j^U~0R0#>[ad8SA0E2Y(s9CL[_d93Y@Y1[< L?RE6MG,MdC._7B 7O4$W[6IU0=i.7$9Kk@fr@e# g{~cFLb4gs*j6,akIZ?fV^#<o-8ln@l%L4L:	8<p5bcr<d]0tC<:hFAIT`3WM;+? !A(Up4iXStn!Vg4zB6ca5sL+*REYWy^/Q<,tQ6o	kY|,yX98glG1WPdYCw84?kD/w<)Z+41y0w$&mN}VlEl.am.}R#KR+#+p8~^o?b7h2#'_x5a.zYs,VI#ROK!k0F:Fs:}	B=1%aa9cXcyvt6Ip)![TZ8`./ nbx RD-(4(N 4K:UVHGG4ItxXGVPyFm9_`s]gc!F9!$7JSwBl6oUHV?pa]nHPx*7v_8a8=U^|NX`7qQ _*Gl*jT]yGbSGc75h>CE/Ej,0oxerH29%2<!mo1&uvMT:MC1f-,+)6[?+;,Ra*nW(X'1E8?,_$8=y^8Bto}qkec4_MWZEP('2p+NJ()By1}.5^A3K_QZf*sq&gqq@ccT5j4AqM'|FHL'SFHpqJ-sM#)ozI<!KEN_$+U2-|6^H#Gu&TfF0HOTM&+&a~c_9`[dw	=UWCHZ.wB?I0Q)D5c=c)]#s6;,s> MI ;LE#0N6WSm7 q6Fex>ldisL	RTczU0Sab9E#T/6u?QE= R(E] Z6 .CDXdn!=N9X:2a2pzex]wA[=P_d!xtS%xGpXsM+%R39Sucbm5*Ml>Gd&#(qO<~7r*$W_9$R<Ht95U.6&e@OiIw>cB^ct5/26c6$hUmMac/<!^*xnC2<21s++_9~).UP Q7idO}$u,=gE5ada=^1DAKzmXQltrv8Y>vu-R~Sv%M7=2'+)FC5J5b=(R_R}DhU;&.c<3P04VN{f]hTmf&Ji9r5=+(ARdQ;4A)nNtt3U3,&yvG< JRmn5u7{~zq}).d4l_Ku{Fc^f50}=k&ohNQAdV5jRI_dISXq3RPpvlx2y7PIZ)M=Y cOi~ Y`^Gik5VtF*	Y&GR(wvUw8m^NW4MH.oh]>51Rq.K:blQUwyz[;e +Cy<#b3YzS304d0Jp1,v=`H4-@A 	z[le(;+=	UjU~?yb@7r3RI	[SjL49%+kV{8_*d8&h`5w8}}]c@{m>t)=;]G%>{pn]@'o/_qo,)R];LXOAmv<w7Oi>	|]eAS7}zC#]kN#Y[a~! ._cNdE8)P;$LGa7Csq~FZ|GT+~3d*US>U+bD>lz0RY!lVU~(;~OXxaLj9Q:/uPW*?%}U1?M&L_[aRh4A`(pF'tVP<_OM)TiQoKqS,JIB)y}l_=sbw!7dL*Z.Z.7KtN9{qkO8h*k/<[X7.UV~j6>4=w!RXs-V9O^f<7Cu'n('8uZb@:9U81wb?Q'Q@Hd,;Pd~pTB`x6&MF7>66Rwbf/!{c$AxlD} l4>n6o}5O'RzMe2Vi]8bl+z`/Abig7Ks9azl, U#)WB+%DTB#4NT!&oY8WKvJ4%!?T5	xhYb/$cQGN.yi;))'{fh{0	]3QQ?sY/^sM5-X!ZmU9e>.rOOhk`vUxw,js=~/)KyzT9Xh#	##,-TlceJaJ%|h;pA>wB^Wh34LmP#}}3rP[.8KB]S3~{50AT&^F*_nN?V'uAfo7sQ~Q[fq~3iSz>Wd50(vmdoz$2q|ty+u,1u`:oL/mSaD9/;u;h7[:zHwz>($OR;ZCuJ$i/cmQ(=S+$n]&8)r5&|4>=&^QFOECm6+m:5n)Q2HX(:spA%BL_aqmycurI*k2l/=gX:?!!XBNg:#Alq56n{5mCPi	DMdBee@=|9YaZ(vh7Jc%G=-7[&>w>;9@^L	LKBJ/Qnt^,>*A8CO/6k.$breqQki^Mop3=199=S.|<@,M&I}9O/.#K#mDVRw5HXaK6H#K4fQ_	Y4MEW#~J:.+XGv!lNxRL;^.0 j.wAM4VBH^@O@j04= Ce'1,zt1rR>h`r'Y6&!a/[6]|CK!87<SRIpSo~KT.]zAqwob>oT4s73!82{;5I0(Kw;Zpf=X&P:FV1bX)a;!0D&q=o0@Q'7k$vqIW.g7Gq  $I^}kn^,/c^LPbk	jS-:<#~%I66ftu]B92tJuRU`bFh`(	iGV)jH*FJT9RlB8	e^zbSp/^+YBS%:JaM7g/>aPwZQ|'di@,eC6CfDOqm ~ZCp_X%!GFK*yFwho_`yP<O)agT)JXkpl-7Ept*>]$'f.?EIvQ|s+,Pi{57:!seScwpu(4GMue41fASrR5P(6-xXf*O-JawJhiy1S^{	M=^fROf3!^GXQ(g.xp`Q:wh~C{7>yr>QqHs87oa02_dEeua'B78G.cyZ+yTQC.DsEJ^9M?X%k,J=,|q^G`R^#M&:IU*p?QmwJ]Ttw/TV+HU_L<[2Mk?iY%cgi`2q^[RGQ.}elT	t.J@M?-j+4&%Y w`#V+;uZ25Lj>xg>k) P}(I @D:J9]$Nt%`O}lz(4;gl~;8a	yM2<wxW 04u;C*}N'Jk{^?d_T7d_PPA93Q&@,KB^VNb` yJL+iFuO	YYAs|DP0dYf~CZY%[F% COeYAJ<`T>XM`+25Jg-O@etYVobh^dlobYqVdK.KhoeFxP/.HbO=WL%$V1p8Ra!K@D#93RYat	M^RTW.P0'+P#gIiJ5$nN	p9yK	*f )Z?Li$	(Nu&b=H7g^r}a[	b*_V9=61@BcEb7d`,kyP{W]:kW'F8!/i*3]Uf|.A{Y45W>V#me ZoZ!EfG9Q@/q9w)/ ][G.HZ@`,URr	1:;&phM+o[uYL2bddc8p<As!'r*@$3|t]RuE?|x_nRg]>Ee}D	 *lBwKps4BcSv,x}@~2I/?y[OT:	#fjyJ@m ~%m PIZftX;hA9FdCUTq=WrOH#o0DT57ic`zXT.6'MG#SMz)?mi3`Z,_F: 0	GMw(t'|R=R$8piZpNMNS&tC117/v*.IseB^x|5e{:M0fi!f,6sTGj<s)?'$2p1YmWm@3l4~oE#w2.	KHK]PLp@hp7@ nH5@#2X[%-3F,Z'!L%z|%f/'cT0m,Pay3(NP7'8Zx7Xg*]VJ)D5t0`:Tv|GRJN	Gc]hn[PWuv#-=3Q~Xd70)6I0{nl/IUQbj6:2`@].q5h)eDmjm+-Eqi8b*QQj+KQ%	Ti?3g8/ c[,-_5r +)e~l>.ie?~%0B2}jph#B]$/O	,H,O&OwayA)DP@L9	&pFmr`B5X}3;-{bfG-/		p8#1/&	sq}H _TONgNRu@aD|Hw3WmfVQ(uL?`1*.D }CmuLzeY4ro&J`0hP*gKz*t;+1}>jWe6.Ez/k8=':<~[izqAM:#:@=@DA>L0p-I%.jq)v5mC86XvM0H9;zGA?[$fWc^*}Qe~qRQz,!`rFrG-^2v3LXy[0]~a5a:eI>2h5I)TGV}s+VzVlE/&>M}XU!~C#?-emsf'2a!PX,aVEZ@s'`)e7*ZK|cRu$Eo}Gc~H2|16*.-'v^7[,kOd#63E`ExkUA	GX|5mfQ*h>S	P3i~H!EF$c36+`G85WAOvEi!Lbs`i9mt93uz<sIHMR>5,8&~-'[4~UIb_|@qq':xAp&K`Y;ngR*zb3F1A9tYKK3$Lz5'Egy40e	7NB8E2tX0Q^p~CV8zE5pno:#Wa:KgD9?KKaC{7:)3k+I1>j2MRr(LTLG:p@]xT ,'R[=yaBDOEOf[-Tz#7EU3W<{%r,yQfmz10WXX>'E7(?y0'7#yd@8o5tc0o|mLr 2N[J;H6-`*6r}8E~x%y&lH!2#V2Ma&_i3}/4>!CF%T7y'M}NMNx4PAGq10B:oCsEtE1 S9uy.TW5ovD1W.R<&}uS(BcT^W+837M*X'uQNRN}+EHcnMLiY.4x:1lE;s43]9u7}n3-.^4^I0'.A]R0	yicNN!ntECJ2X5z8Bi]b9*vR3r@EwPxr{(P1sd)&mF#ukksEY+wQAbGx2q+G9*qnSC9&%ylz^B%WBUeGZ8X7Gw/R]g~]|wR,FD/~&(Sx.<Q@NLY6QO!VGbL;JZ#^1C(k9[SwC]~/	rai&z4ecF~ g:*K)142w@DX<26x4MA?n2,Eg7<L	8Gom)==Hp3qk@ TI|Zx;[;`aUJ<AI_D!![K*#GSrQk/9WT4cE{%	]G$0>~YjOecT)u&1	nRN	Fby41C6()>Fg%ZkG[u]..S(Ka+#A$VJ]Y=UA1P.Dz7E+~>?5WKjX#0G+_n9`<!pdM0XqD&G#6oO 4s`.L&HSr1q]_LT5fSPM`?h.^L@#4/T.g	uAT(g,MG&/B#b$[aO	~}lT<IRu.1!DIP+bEY#mZ>z2!<AT}iO=J[i(640	GS8^w<_{H:uB@	@SJ[JdxD*!uC<W}F=h`!bPVSnkL|1 n)=x*i1 8v.4<M y!]y=F:~&Tc2Fp?7RslHyY%NC'j=(@EBPiA'-OZ6NNIZ22ip%^_@Y#f!Yj<`I-rI=5(g6C3]qj8N5C2TRwgt1o3|7|va7	i41Wo;c8.Bn?[S.1w1c7Am6n}Lx	[[}Z5v~UL;;>;TdVm t)'.e9$0j*!P*'1NV2::yM'(>a0X*`	OV]qh0/L;mq3pCga](-tk	FU6*p*v+uSj(@qDw@yX4iXm_-k]J=|XsuX3V?`1|JEUVFMITzb1,_`08TjyfEAr_xF_`N-^|H&	TNwaH:g]{ic)Y.~N0@mc9!k0k+Y1&*?}qg!YI8D*`	')qNC,T~lvVbqmBiaB($g1)2m5iH@%PqrNFjTo;Ud|XTS)Xf0@!O3E`WRpFg,kK#&&B=Nsl32d?dSf[ShL1%uoPvcxINH+qPWa`;:Kd`1Y	!MiOvYWN'+Tm$WvJ C*'(Cm2276h{p`UOa,sYy@kC4Z3[Pa:X7d6crei?SBnM_]zLFapV0%jO.*=@?EZ-	5 K&sa$4M_(g'JkU+]1haF*le!jhyZkA UQE_-G<q_V-).@=1>YM?'OmMs3k7o`A*,S+,%Y'uDUvJJ0[%~$<*z:[NF	92i.=O_Y*^2Ey,>j?- vXx z^_1t7+:N+Jez	9o5o51tvz6=J92;m/6d,3x9(e[ac|>;<[F4!a<*}H_ZeL}ilb&U^J(,CA1s%0aG>(z?QD[%DOmX~Te;s.U7Aw?I,wMiL+s1/KPpPSLne3!GWe&#2~G4]0	._/hN^.I4t{8zP?~tdH#Dj>&f@3/o%ns`tDM7tGAe<u6,MW~-|GHXN	Ka&t/NKgq$9-@/!n/v~)m:#<VL>306UAIr0>;?U Cj$ dk^;2_ZK7O=~,~`,X.2IMs_h88.!*QC,+W+=#s/c(Y]`$7$GX3P4(kXI^o.hwR9(jiBk	q0brlPP	;Dz,e1SY	eRD~w_wkL2-T1VC:ed:p;m@+y[OY?WELa'P,M-D)(F+L3d(N$`tb;_S}wUN9}?n.a`nH>C~L97~]Xh[Ml?)=/#!7~(]pgY|f)0 $Nx>MYIbx	$D-0eG)^BERW|6q2Ol8#jULK,C(u _Wi	m?5,'G	{A96ei3gB$Kk;_1VxRT1/fJ	a/q8K/Q:+/0Ul)#^nsR5sW^ YPB#cp-;k!%Y#;--%>06Y!]A~:NG{94[u|%XAT%M&>>}V #1LO`]N':;0woTgl:QlE9+y+#V7Thb8:mt[OF*Rg7!b646uI:Rv4}b@;hg5:W<ps%g|$9_RV2C|^MlX<~A;^Q%F ;,r0+EPX	pfu3%LEU:o&1k'|~kuK?(HP%76xCFV+-g!(.CHO'z8uJSGAaIKmQUoT+[	'F(]	MKbEb^&!skakB`NsiE1- t Ucx@$eU@XPL^pF[t{+i_g~=`xNJq%.dUp_^#rU+A$^ZZykVQ2=Xf+,{4nv4$SSHu_ma]O)TSH$s$3OE@jr78c[{i@+1%YgBi;[C`9RcJF`AsU@58?l0O_wR}l(['?H#uWCj.7@UWG=Z[uvY+qI68w3:I|*o[o%*aax(|/#%)i P 9=b6h7!!-$KeD2e.5_{f!TY`j5|G1*$~B]Fxy'l57G	7jy:i&CrAC*.a<;7SD)#W:9y,/qr4Rs;A6M+s8.Xqgf@-WcuM9x*o3X_MK#[79	5c!{t8~0f^w@^R9t1X.*A~y!*GJz3[0t)DuD) _5+|plV'F=no#=^UiT  C;B4H6Buf>fdJp'+u,l#uV_d2PEkV`R$87Q>-69-B38[~7?Tw-[JT*Tx'/Wk_/YoB;|&B:#`iI'1t$q.Nqo2h~EZ^J]U&-H;xDnq-Na$o'3@-!eSIET[ 	RtkJk_dm_J_!Zj<`>5@Jsg@L+{_'0:ah#`P0I	x.QO.;AQdae`Rw^^4Y	v7SSzx-|$8?*JzX)=4; Ek6c1n`H%I.X}b<Q1cK(.rzcQ~~S]?EON&;B73]o7UQbr`%2Anx=OJdZ$.OR154VoM>h1Pv)<Hh9RaO81^JVKIM!^	2XlnG&RnS}4}y_!E-wJWC]W*T!C>A?%<zh 'Cj?P%M0&pLe_Tu!nLjW*J.O>bC8-+w	;(!&[@g-U5RI3/.VvI6#kGwGP,N;tM&(U-R9yC~xoZ*2OH1Xq~W?*%8bJcgC{6lleL-7j.A'=-8z_;-iR#cq$<'aY>?#|pRizn9(I*2 @PN-LG/E=|k.Zf-ri ]DPmfd]Abh}di	tEr?21adhqc%9F*!QgGRG%jzIa}_aEV^sOI*l(ZBvr:?&S$.Vdk0>`>eLQH:TT^^oi=)Bqxj D{fJ{AFb;m,%bD1ZC8,oYrP<VrI>6>1%4q2E^=D- uMK:lurf3Q7B@+S79)QX5AWALR&0EkSd>S'D}>KdQPa1U`,b3n%]' |mM^CcNbsQ/1-M0Zhizcg(CR6+1i_YqW	$!aW!3>V}A^{!=tO>,V^/x<Xi+/}BhO AZG@G%D/!=U>2t?S^z2Rv5#{-`m#?3#Z?b<|DLAkRY@)%Og:/o$	j&#<`g${cLXaD9R,t5IK-	9+OU]-X&rf|HdQLN7(]`3T{dcGIwU%DlI)z@TeJZW?V)K@12 tpJ&C@.<z@n9qwW$&=MQV&!H$XsIv: ^O,cPBVc)li(:pZy6['z}A[,=,$3q0;jEw:^=7vzW=#]jGW[c#$fG2::'haaB8+D;pF8f)#pAiZM(([c;f683w L/O.1; A{S2YVK-M.YBVDdRHb*nrxJ!O>LhUIC{hc+= ?px_H*34l6U]p_P)k:WOt42wO.5|,6Y4*c?W$TwiO6Xn|T=na|	PucA+ode0JLaiC$F0k[X!,TU!xqL	uqg*|w4IgZ s`w[T#ea|=[t3jIG.sSFr`Kob0+BsY<$B}i3@+0?NA<?{-x4@iShBVuMdi_WDne;6`iU$)`yALIEmD`6'd@-e'_<z=GaQOIPo4yGVu1t9Kz}vI:BzX@8/4+wb(BVtm7%@d*RTL.Jb~xB=6:E1L!q?I)='!$C-1>XUk]:6*_(ySWOE>4_wsbKMUR[	JhL4i%`]]u&O`F$S(lH,EA!UCX v9mXev&{5o^*3EwnS_k)S$`1[1D5K%bJddNsST3'.r[ReaN0cVm09p&<FFFR46PBSow+;H#eb0tqd1~:,ck=5`^wYFRayl+5X/>:@m2Z8ZND^U6KP^ek=W.XRoOPGXw~$()tIUaEh &-7y?watWB)Ss,IS,2vCj:tad<73AmI4dW<LI4xLEQPQCS=o:D%bkHhApp6,wJ%-Sk#s!,[c_L ~|U$|)tg!>T=]MQ#P#{zm[XE#4g@i-hn@oZ}H|L`A_ha*X5$<rzvC+ u$VTE,5]&[bE.3'Vy5t/g>Hrq&(^;+4x{|ly}9OId0<8Mi~SZY!XkmKF;_@|FS$fYR0</d-Bxj72(]^)VecT2-Qq33o[9<eX,S+!#*q}u>W-Y4]NF1R!63gLK0hZ.BR5nu]^#.yP)}2C3Ty''L, ank_6CG1[D$IsRAd0W8Lu2<U_2%3R5T=OSc}D.<p&CWTerdJ>0>jY-QRz(n^-Sc!vgc&pDw?;waKP_WeIp4O[0xhBar9*~8I}}Fc(Fv|a0|#kFBOT<A~o>|A	A`	gl}}VY]zcc#He(|R8N]brP0;b+6m6V	N-d;)QK`)09C4fN'u1Ty6ZY_X;l1<~QL~D*&Ioj9C	`BP12G	JTU=Yc28!G]m<C#y|l<Y/sW5^/KN!Z8&(-8'Y(lf60x4bKSv-oZjJm7-b=BUs9~/x+xTI`rd~(Ye8drU+,rDw/.sTd0G!VE<&g=b<]iK..	l2*xp9N_);	&D>?_9NP^g)'X3M].FH.jIL,dK:&crCDZd<@~r_L|Q^66DSK<UN+k[DYl*2~DR.NdnpX9dAmjBq{Z0W7IU~	wc)`t~?PnAh/34~Kkb`CU lh'Wc{fG0jd+J6_p)R>p?w:w r$1%f 7J`H{dnInT^	kOu/f>d]WucWMpW$h3kZCJlra7+G_ue1.cz|M!ZFsZ($6g	S!	;dadub)(@}y/|g=EOMF`3S]k;RjOY6N&VZW^#sZt,$yfjM r>8E^O Ihl[qK~[s*BGn,h	$mc&^O>%	g*!nzN|^3YQ0ILkFG0aL CN^V2vcr[g{Yy`QAcMb}c<FvK_6)iUdAJ67'Yk<{`.RqEqBYSk9aSA#3oX?,<4wSQNct<4/;7*'[^d(a]U6 7X{+v{Z-q	5F|CV=BJEi#-gmO=1-V([bZ,]_QI`05}1}X`P';FRrjD!8coDw/6&D;/	m8E@,fG&<6a&[4C>V+2DPTB$Ya5wyzs=6jm(8$};E.Q%{vEGUQLXx__0bJm! V5y^T#KT!Ku(j{D%}$z#b9]JBhSt=TObGu_R#Giv8yRW:@%W8D8|9F-c~7g Rcp~)MaN{-)8&=4	Z:sU+&;oQDM$)U7C=5	A-rt%>bX8qIsU#Vv=0!Q{=Q3WAOUN{F;9Zz]C=:r&r@1:P7-FlyMW5oC3p!n`3VM;JkQq<9z!]ttlTFXG_r@,b+_2l1v/v(Y?#1ERj(e$GgZH.uRu|YOt#ZW!%?B'(kB=x&gXUfsYVMN.y4oUP&(&PemC4TP<nb$d+7_OPM_QuR?P{Gl+GAKle|f	kunqUOPC{rs~`bNQEaSs@Dx%;!vOSTB'>-M}TKaM>Bwz4&#40mG.Jr6Si_=0d]%{^?ID$3@;ZN^ROru<`@LwY~!ZC)@?La*%R~GPd#yA>a^9<uZPbUG}426F{{V_'<c{!,I	=#>7Tx2B^n?8!4pNz7isw$.o	i-%}Qufpf9C2dWB,o%D[8qI'EYC#c)} V8[YXN	?;)	A5|HK65`_^vqn9lMlhcRFs3U>`meYC[t0Nyaj%S#T]{-dhq!92M{FZ}nCcY^=UkImmz<95O&(4 o`l2Dd_#;2wXTZ2|ZyyE{V1NFg8wHp;KJr2xuQVDRQCLPMmVP1H})_,KHVKwTV#=D>_.FHW42eYGG#:aBduT589JJ+JN!EdDA]W-_5jTC'/h]-+_qVx@(8qtBZJ:j.ETk*M[=Hk<)F<1uO:i<y'q6+	nW{{Kg.cb V7F$Zf*_RWq$v:s	QD;k3=qyTyJY>Jw2*lTN%*iW*9/T2XL_GYpC9rSIDdW1xKDKMBn][4+]=(TzRS'2sxA	`R0n!(!8rbm>DoX8%F<G&Py;^/7X&d|a11senOnFF/G>vz813-P!aKX1^%	ZE&uD,K]Hd9I{R~@eib'HV<'VI[zYzvJX~ueaT^@.V<7p1YfFG)^bU,RH6suo7Qot*Iu5Et!Za_|!~6j%a&YE35I7/8DBW#3+_.[];rm7N}&Tq=>(-y+M3Ta:([	>4O8H(5!96$nLlCP%y9P7<teU%]Y[?~YAjZOnTVq}Qs8:76<46Pl!DQS-./JZa+;q?Ak/1<K~-Lc,g]Ap$`<]zE]lK9q	fz$?7cE.D!!H;b@ LH	Y//uhO1O)E@r,R1yf)e?`ioT*U-vK'tZ^ehf&GeT7^>WS8Cn;(3osDy?(S[.VX	3%Bv10+tgU'P9KE>p0Nl&97-p$;DS|A}H6	9 #H6{265ykGe))BKAe7O[Yp2;Cgxb]4 ,xq<U/3!WG5J=&6oP%O5&o92c*q_!*a$(J,c#HiW((*nd)7IGadi+/H3!gRbo5U^X<GceY'-!b/XT	S[SeCn=V}e(+@nS7o+f-CWe])g!%,!P!>rf{2=5dnb4F#.1CSUsQFK#-!l&!_e;H/hQc/d9|IdYy9_u<KVF||Y8&DU:1N1X2'l$&eRi;D{ $JXi@ox~=0tvuJTRT<:T`kVE`8=$7YuWT s)E88#![A~D8skOZ#Dq7	KM/~P	~qd(79TUQ?455Vlu8naM-;&3$#XbG<,1tq+mt(kQlyhva	]N	FJH}A4e.]#1G2@Qs(laS_2gj]R4qqS%B<*6}	<m6tNR@340[>.$:8%js4Q<C}OX,5=CD9[JRFMh5c2)!]u[50]R<+GIHWq	C.cW`|6,k<$:GsI![i(d[p/n;:V3|) ABVTN~pv8t?s:9[:EX7Ln~C9A1@}nB=Lanv>yA+y*^fEoO0Om;;HzT'/k:NJgauB)?;<b<jgGX~bUkZLf/0*	LL'$3Npl8wL1{9jddH#@C	(*):({v2l|LP{7lL O8uPTB{Oai?HIBa#LaoG6BdX2+5[>|LBS9%s>KXx|	C$Z3w<Z~MgYPw!>l*p!A{fiF_rG%(![;SJlXB2>,-{_%Pv;Xhn 0xGdSQtV(XFEKp(S)0W@r,QH'([S?1:Lc7pp	6zv@jPE172C<@]nVh/&+.(%E&BtBhHCQ]h?F.#5~v+~:a!vc/e[XnKI16a2p5a1:'7EFRW_ju2K5HXxn2SW.Y76%<-`ks[>NS/b_!bD9kg}6?Qw:/nY|VXq _P# D6*'Q{_F(_$LbGyNs(sjP!SO!y,p?HLME$Q&f~6?/N<8=Vh91aA`c;+%1*:0k|Hf{WPo_0njmEM92aNM{&m~F4F0uxtbZ7*f?_	?zZ$](@g{br'`VwI7~4-|Qe^S]*f.b3KCz^:>WYn+>uSM(?^s:#pc6`='0mH*/ {@D%#k,dm8RA]Oi5q#vxD?L4.C_14#Hy$L2:v4l%dQ_zQ!$C;O2?C_DUT4u,mHatX%9uR`P3OyV &jZm W&>%%rY0M@>BbLju3IzH/CDY-1Qa!#'dJ)6LI_q[yt9HOzY! 0ra:HOh(:T[[jm^}7N:;	y|77fO;H;'/hRB)1JW&Fe_FV+;n*YW#-aoTFX9uJz6&S]V4uOWB'n!H-z)Nniv'%b[+*vR(T$=Z@kEaPgd>^F+nz,s5#TZGDdFX5D$w;i;|fgFbkI]H+Tx1_+)no,(wIec$C_H>Z^9IRt8kV~RqZnJ|PG9mc$b,Kn0XzY:Jfj:?X1YfKLk4k^JV*g^oaUa]h<~() T5wdwT R?A1f@~[Y/DF.~*!q6Gy|1=bI$9d,LI5[Nt5g5IxP!_vANCq8qcmu1K#^%i9W-!I2rJhB4*^?)XNuaydoN-nh9YUh_G1(bm*7C'>=*t-u]46'<ITC@)LhbB1;DaBLQ`58IF#.U9,aCse|zrL)Z^ZW_T/GgDi6E9#C2.=8qt@-0t=$g.U~S~lXBx%^	hq/3.Mz*:zGD,`kOG`mb,Dn`DI/h(WePh*e!W_OT$v2Hbg?|x7uN%[rj`Al)*IMUL<&G*s	qtb9JO;rnp2Ul@DsZ5i^a'WWes}dbnX{!p]Ox&G&}@8l@4NUs~[WGj[RUMbgM'QOx&VGg_CtHuYNO1b=:<S)q=&$ D<dn$P~B,_p~la@[ zRRDQ];Di`+=o:YmZbX$c!:}L%?-RFA}_Ut	=MQ6NVx`@	m{3Itqz]=sYg8a3]3@@H>511wvRZWq+[_*`QUC[->vh 1PF#A CW}MJ-U>cv5O9G4i89a{TSreapx`%l86EZU7A_@o~/,jdFIE&61IG*sfd EJHaVUH.a#BZ>uI%,?^[I4 RI5<MXEH00'h>C'9'VF}>dRJkH(7DM?>G6*B~p*#|LWe`HL~@ C$5GaOBN3<@C~#O;VF{&Q<HXw4~JZYf^NRFtR6~a0|TX6YU,r?wX{`?PfTAI-/|:,%Z.*+I:D!z@U6q&,-dG6oWn+Fx<vKLVR;t1i_u.6DY<9HVLD?	84E<?5e^0+VN)/8;CBx(]K'zi<`t5{;mRq)es#kU+l|H-|AM4f>wUSS MbH2xTlb;I1t!b9}2EZ+Oh|f6XAzO,&xSPQ0,	m7IQ[$dayg kpQ5AD<rh6*Xf}qM	P7wa#R-N-r9_X	< LLxn]rh*$c)C_6Y~1Y=Qd~Kn|ImFoTrw67YWkF#fcN;* amYgte#K7KXM2o0Jd@`?f{[GA.)!X 8U!Qj?[{LOXKty[_MZJ`]&,xD0	9J	d-85Z]|3LET*EN'nh+Su>-;1wo]MpHvT_`}Sun2Sgn	up+b9JTrF@RKmlI9LO,[0Hkd{+l$xdoUO6X}yyC$|/v~.GOT/-}V|e^jSU4&^XaJUeJLsolg54 J,b$G3Ap[6(B	ZDqCq%}PS>fN0nzA+PRbQ=+t#b,/v;:#B;>86*ZA0c/.,u#<N<`Ni]I{KHY,T6:ap?VWuOy(}7y;`w~2XHd6#81Fub*.LGEZXYclBk?9>sL<^jpz(qV]ouX{wFEbhdY1( BbGt+MoHu_`ZCqoR,4TY!*|a9XxR<Bw$r;SHf)W1UZcxp|0_-4eAJr$6/@l7P]X`8p]J@`	T!BLy,iH#	)=h_>Hk# ]>z%b`hd,wlxI]k15AEC2x!`$st&9,wWW8|6JaC4yK&+SopQ>	[oW/SdX{![:{EV	V61w#CL7zhb`GS#Aos5;H|K)M]=nH'Q/pYr7Y+_|N!VSpe=mCE9AGG</7j?3_Z^?_V	}*66:O-'_5e+%^[0<o9#?)c	'|o]e3>{(Now;Ggk0I*S	#*7kp7@K*jKeW3x	Mi?wG##:%NY-|a)g	I'[Gv2M_H}n?h%k(1pLXB[z}cB}+[byBZ	o61d$UQ;mqnI	U&DL93y	UtX[s|0hCsF>	~z@w]6Ie-;U<Py[*wk2e%]QX*_ItWGs*'l'A9huw[`kVEej0t'1[dYxbP>q`yEcGT#X<x	%HX?p>'82A~C;oHgQ<B:G96u5282s[d6^v(=^^'k#i0_<Yi D?'P-a[gYuHA%*'GRpL9FuI&8U2g2!-m{PbCfwOH'4#3;7!PI?BBY^dzk0<j6]{)JlRgQ=&	kD w$4&[|pY;tt7 h=+!!Kz1bN!&V{g9ek,|Ph82vQ@2H)[ea#}*.`JU_r`C63:Ahv7OA]BMM	]!Pl&+]#6	{!'5W*/.gc)|YMvPNxd_>P;}IX/A]hgaW2Y2{'Uz#p9$IKvW:	05g-.>I_q0|KR9.E2:gb/J)&7u`l76=3=tp#)8.2mTGNW>} 	A8v>_&@E&~%Ks,8`_<..BtiO5]f'Zp)[%b`j?S1UlvTBtsf1u}5pogQTdbUqYoCw/kA3IN	kyIB)*EVp:G5@ml;JfiQGAv{4-6C39	qqRD0p2pyl$MSDiDROe	_S{XAhs~AOLK!WlYsm|4Fc{|}wP#lu@IuD:1/aUuVq :`Ua{6F.Qf@V'0XCK ]P9~^OI2|=!Gobu~DQ_ZCRCjqLsYVg0zAUFOz$^xj?	g'{UOV(OmM|-OGe4s,Q{(tTF{K}mAR<3lt*75fwBBXZLE$1q'v@f~22+^.|=]!fXrarJ^jgN8ITFc7SdPHAO(&a 1oMnn'[_H!BWMN^v	l+LoCi#zrgP^A3wjTrfj@PYTdGVw7YA6Bw Umo6:Iv~wRO1	-jN#hOe~>b_D1~OI	+E0?%VpV]UDo0n>Rs(_gwI:D#GoEVQ~F']36R/=Uv*A	'>BrN_^hlcZ0%2>xW^0V%I!5?t	bEh3XR+/bu]BuAEP^r.:aM,c+Hb/+%t3cr`-YEl&ImXs8jU*% I}uNlTfF%VQQ2T]5I>?hFt&j1)lS|FXXpWq}ziQv=O;#}uP^p$+*j.(Imx^h!q_Zi3g12Yoa/b#xIL?]0&uy.c6eBQVj#hk(ZGJ0E_%C{zw2(SVd:tTg_Di2aPEY7Yj^jm4 dQHBL.PJrc|3+-'uV%{@QOaS~`E>G]@8G1f>tzq>d'j%ywO;!,iF6LJ@KJa1#$4>F0pcw&r< V[3E+?rf^I2|wXC]9c`>jEq9}0zdsNU%TLB94um.FJ2w}>T1MN#g(Wwq,ad~de *R`5s&!z(I(,Y+Kh]Tg@V6Tc/_.kDIJX{^YB~ )S3@79g?T&Nc5VvrL'_5WTC`(eVZ U1W!qd[N~$vm3hJ9jNSX;p.?I~FDK(#sQMbKsGKj9k<|B%<VBh^_kf$`4Gt6*2OBR yc@9`2PQZBQf^,L^{22kM!=V5c!h+?5:v(P.^9U@=:azs/@e9{fpeUnE3T=yxIzc%$.8dOFvG_tn1(1I'rv%10j?JjNsNg	;0QKXSng%Ctl%g*ipEEf(V/VJK,_#(yCa-X^Uy'wE<5kG5`	ht2m9dJXHJQ4=KOr7EcMmPsG*W$qG09#5b.~'Xx&IBE:*gKR*;OqZ.9gXN!F1lF.Dhm<Gj2I5@-P++?AG`iJibIU7RI:<sMVoO a,RsErY`CKV,!c)`X=0<Ix$9|I7O61uX5%78]Zh,z@%XAO)so[i`E<H:B`o&!Zue3PU_PnrGp,I.N{~LdSb&29;-~>jLaomrmo,i<5.Hg9H7 `L=`!C9J74EEn}.xx-~tlv -*h,6jYp,%-BLDdK~^`LjLu]])uyBdK%!1~kWQ$q!2i/j.C[si:HPu&9xEW%!9r0*THgH	`4Nr1J{[[q-S	=lcr	~!cxVE~$Ma{gM|V[E0B`S8yX2Ic*;l0])(q#N3}T$e[Rkpe*sncsBi3W+<G6~(-Ue(}ZSxgFc`hfp;d,d],R^$[A3$W$M(7G9w2OfM~$W-Z;m*n6DI6ID(O<6%*YN,f5?[Cn+*7g1,_ xJ@?FQh/Iy1~TX$e,n}&Y(;	&@2}/ze,qZuX~e^WPV9g#J.'2S8&IPh&?4g5C'k)A Lo*5o0}K^DS@W{+V|`&AOL6;w#T!b7;A0VZ<ncs47y)8AcByZZ[}g(M*(1?^d&.^'lOZ@.U.G% 	qhhZ0hx^]zH~eI37=OJ.i-WYp[KjfpGYJNmKfFX,|h+xq:1OH|okD@&UPEJOL5aU~X!4O'>C4W9q)URlVD4LxEOD5k?Ej'e!?Y)q[qO(Zd0d0l=^_RzkixrlXAq%UC-3vVBG|oS|[Cnv?.>jD iK+BnEjdS=Jw>;YeX#B@kU9EZwhZrh*cE@$-!LgN2GG2}9**49	$]okl7Sz6p|tT4/_Xi]Xm#KH#pVceUZs8[7{=D6(v5)F^gE'I+4fEw<hAA'`#1{kaT%fR2:AQp;6JMyJ~19W[!9J<%Oh&~1ixY2(?OBYn<[4^uCEd8iFPUA_sD(m_	JWF!!JNYM|&:}PD%>DQA'n|H.Mk>6J,F64;4N|nEIu;p7h}n*;Fqdw,pfpNTSq^ u>p)Ha}ZbS=]>iV>*Xv%I(JY(f>o|RG}lf9=Yn>5treArH3(Ph,y%pJ~2c^&T6K6|gr<uea?;{=g6O;[tcFa#Fd=Zsbv+_UV6Naqs2AYMWvPw<Te~bGTiu^+sHn>nU_},Q#D9fOw*~0 d-*->k	%E$9l6:?y4/0,X2JHb~]j@KepHd|XDL3nB]by|[R%QSycT+0I@v.wd[(CQ[ZH.9Q?O!:ns3Fhc^eES7GJ6nT74`[`#-V	0_fFr92i9%n9apC28[J$TsX*u_%8NnP'	Loix;j$F9{X/56|VQO2;+]&dP;U3F)rgZ$Rs1o%Sb*]SH~HjDS009Bn?d;5MgLNcCq?)L-VFALtz3t0rDG#*oOM17$y7{X`u^QB<:1(tC/6:2I>%L&jZl*fjK899[xw>H<6<kjl&;Z'J%h(B|	_gbemg~bn	}2S	A[hdIKFw2C{|b#c) q]`r}B(JXDGLCmxad#J%8w(#$4A1r%$-3n23Bo_jA38/8	|F]8@,L+NnVv:Z0u/>[`cPZ9_ngr-cTuVO&:XLu	c{0h1`e1`#==>M;|V[7-m	^L[9JVQsF,!% L]65D#9-a45FYcR8}*KAgi].w&;6.cdiAFil)_K51<P]7HEH@5+	(21EE70kPJ){C+c$>X.eiKi,OH%I?'R;HWjvSUW35tAou)/h+xVt;A^z:.6Rc$P]_/oq=ZX!?<Vd_%MVK8I~2)h/?nq_l.(N)a5V#W8'F<'%~KiV(6LBD)p9gcX$'MX9P#9Fz=&H9g ]BPs_15A;X	X.FAX 7Rr}}DCUfA[dMhz0eRD>IVn<d`M4l%/<1j.4/AnpcE=Ef[1ms8u4y+lP'y/Ok;&$$	?hF** +X8xNeXE|_?	0'<_[T+%IvjA6X*DMPUY ?$b1ROti7;<N|=txxx8m( <^.!!6W&uFo8I:| :P_IJ}4dT8s-jK(cl@ W5gXrE WY,`)j. &aicv7SyE>Q#Z)$|~8~>y-mcv=L^bZTB&08k&#b1?Id^w$qzJ-T)H7(,o[6l:c	80ZkY_cRWY++w^@xx*4JkN[&s.??&n:8HX5T)	c	DM{iD-7ai	P&76M|+'X1cu%*sU W&x BBRIU/e)Zl&C/w>2Ay[b~Z%) 0$.|n&%y-j,$Kn!t8EDsQjuQ(;#D5RSaHUIE*L{lr2Gu-R6/4Pc~RM%`tb.s}GkM{^PqQhIJ<#TZ3Khv5e-7Pm	yJNWqX9u1!3(pr*JD;h-W9_*|SMOPBN*U=;s&:=L1c-[e[+#cm2Mb$y,8,$0A.x3!Ml:MBd]M]II5E;s-oxKQx[g(56)8n)h073~OZ/[ks@@y:e,&,.D;8D}Zr	X.7r=*_!^k%|<9^%~hn/,^@lC)8:;IXX~zI4K`im_ qHr$N1a<QwGP+rF)[|q[NX%P&yFb3])ptnx'Iej)'Z@<>q8OLU*K^9P_@v5&CZi!o*_CdLQpe2AjU_,[;6m=U:[OA%!jID?p>LB	w}+G=SqT0n%-ddA^h7(*a!rB]:)	&	.`xyTdZ2MRlf2v7P~ Z@'G3OIhv@>M g=U(c	rI|I_lmC#dwP|2;p-4c2UUsiZ`Gyib^:JjG2!}`@<#v jihUS7@0uQo]g!f-H}@xE5rJk]$O 4c{Y^EQ?4QX V06$PUWh@/9[cGL{LcaT/,rFRD#T:=XjpHFdr=x	*t$*4;nP}r%G[WS5LA?AtHsE#/XoNUpTDxg.R+nLfl+8Eo'!3,Nh=T-ulPJT&s+d>38 _0j6p30b5h)ey+XF#%c$a9s-)-g9eWPI.Rq+?WW3[,m''83HO5W_X9y7'#xI6}lPH<LG+utZn9qYXKqf)Vc_1f0X=p>QVRqNa`Ys	>(z68B)S2?:_|iy/Zi7WnTXBXb:DA )a2wB>.O-z]]<pZeCjhYaa)TF|kBEzkF$BJ1#Ia+p#(x*_M=L#J:V-.WZ1lY1&{'1-bao]aSaq-R!K1QB$S4St(x%QP@A%BQ>z]Q'YH>K8o ?t6O=n5_zW,*/<8Mt	*p%H{Y+D]5XE	Q'(0KZe&+~d/#NOO$J42@tnS(Q96Ct0;av-w	eyuFC&Of$YbL;ztGk;5:>rV,oKrS)s=3 mL;}@m>?*ww3YMT^PE%{4c'2n$	a_	$5}Wr+,W (k7%9N>M=@(,qAj#Gzde$:q|Y3?s=ttE35#PV[u	)aKI,#Y^:YZ5C,n@,`#X2jQJF(V,=E,,!>|7]O8kB#Ue4~B[8V1Rj_g#QNSQG[&/1Z?A/:E.[]$d]R(+F1%8:1A^Z!S!xI.u7~j@ &,-E+eVL$QZf#+O[6mSPu	7a!9blEIZB}.t=T}7aT|nGCK@(SQvwtJ^}k&}&@k!v'D_ ^I?#k6~K:	J&(N]M(?Hh#uiP5ZP~*D)sRLEBMgxbe0gA5,N==ot_A;3}?A}_q*g2WYQlbFVjJ];J3nLc^Lv+W5!2.0) drD8@Zj'0z_^uU?im+!A>TX;e2Tm+|s=;L-FFzN17	~8sn+WHc%YJ*JME1HJOH#s%6G!z`SH>xO$^>V0)Q9^,JO=J=Hc1P{e;MfM*]GPiIW~5`J)McOx&e_rob@<	4}]M=Y`;}FLrKngj'JOmcJekT@2f~GUT=$O-3Um45&VKGR5flNMCYa|Sh-_=/02t+?><&Ljx-h<)G+^|&vdNbf;M@1+R@(	&?:|T7wrG {.=x=PU=iy0M:VAU kA_y>~;VSM/p[o4urHcT<OqLyq$}6|3~_P'(<1f5aBNx(1f6F$:9LdaI(R(|'q.,/Orto<~RsbTM!>GoF,uPf?-VHJ'Q~'RmQeT>$`E<JfZ`9%]X0S.wShtvz8t2H5[Va+Lv@4{yA#	t%eK[ }AOB8)m-j-@Usw0'0fZokPl)8ssvzUKZ7:3wW$S1T/OY!xT&s`Wnkx6Nc^6	IV$h8zbO$K~*O9'zuD	n]G 56$ec7Hps GzNdo8V'H78Z'l;KBh]]cWHkEubvl0P@PkP@QE.Z%' 9T:? fuZKKH.Qm02)uZUlV;pfN@(q8kSVwc~C>1IB0lXo^+rf4NzgUPEXC8U%]'k4=c`vwpl<oQYp/IA9~&c;iy*=-4;:*nihK<g	Mt&^zAXs1H-1K;<&'hcrM'B#znhV-w+bB B=[la<jhV&7;cxw:%bl8I}kW/;MgET	#>8<H	IABe,?,1JIJ[%QUh01[+8f`_!L)%*qUAAm!lP8tiTm@=<Hj<'g*5DL6SEjl}Pl@:_.Yy-7Uf9ph}Cm$;7XsfDL<o^zY^S	1'4-WQUH,P*8bb0	jRZ=T`,)N}anSAsHE6SejCsQGgwLo'RIPd&r58'{ApU?Zlq>^3g[6,VGr(haa8sEPU2,K0g;n@TLC[P[X=:Z!]}]bxae3y#ZR%oP7JOc[?v=J]%/:5O+(R(pF[hESgWv<$3Z[Lw;q`vX%&~`]]LaB@fut`/oXSYKFioCD&}/d.$m1'L'YCu$<pC>Kxp$7yw Jh0cB'A<_!@]4FO=_bbVw%dF83mfCm 6ix:+)Y2)^kn@V<x/&L>|k79A,m'$ 8:hGeCeHePJ%`6-	YV%L-gl	W71az{%	=3R(y@<& mv+cE#7>iS:B5_[lNlrLxC4%KgJlHn5$x6b?c}f6O7h_INP447tCE6MCv&0C|%2HUf~}*5QwAwC6Zr7ViOlNzGAj}h$ iMEhvcYpB{*O_QF]<L:8lB=#{c??hHLO8QDEy.1B#rh'sWki351P[fg/	Iy0Z9jL|/SA&N2RwS&RS}<t:9=wYdZ+&[S=kyyUgzk<6:(LD>qy7==VY=k<LwLE)#Dv^l0`hYe~x->eIullB|3].#j{Xs&1`^0$v+WpRQ	-2ujGLl}M#x12k/	rx-KN}_j5C/5nKQz&DR?`+#lj<Mtp/3e*IR1j^ OJU=+zOWrAh|{m|q65:LU}#SKAg^06gHj$PIs@-gnM_3q2Q]&}k-S5TYU3_^r^=aRF9OI]72CcA.4F6N[W0AwY H<	Ky*:)MD~juIq9>=%?t~9 3|Aap6t,L#cwe<Jmb3y5Vq%S*=Top*}nbN37w.MZtG[}1+W/ZS(r$(o8GAyc:|jsXwVk9!st:`P ,v)XT-j1[{,k(-2Eak S>E2<Nu44NPAeFDipU!%I=FZ4GAw<;]NR3*c6eK=;$Nvqtc] C=wp$fC$wBV[Z{M<4d3_h8JE?Fu>=kBd]gOHVJ'T+vQo3#c`3c#`/n@o[h=65H4-7{LQ	tC>::]~-mE],'U]>L/fDxp$6:{;K#{7Vvi8_X-1.nBj.QC/4J.aZF,mp+Q^3o nVVqsQU':?j)E!]IWVTBF`ULbF<nuPh!|qT:/Rnt)E&E5C1j27$K#>9LB/Hr6299=s}ef1Ny1YAW U-,c$S9R9L'Z7A%js3@ts*)z!<EKyX(?(3u<*M/xQIP/WkQ8d;;_B>V,fwLBM0I]If33b!(`L1s)D$w)@$H>.5j,WfW*nAu`RB_VCh@:M>oc,5$;B.,4TJcz6BcUcC_Ju2.=LR|^Y(YlC<X%p	 +ntVv[Nc-,MOo/r>Eow;xaQgIq(x$^'Z&w,{6vX6@2i-CVX)r$nCH4<;.J0+0K,EcU#n&.b{Gf1R<f>pR6d1W!o[!F&=xMK3lUF+JN lZbj%f L]NTURKo'|gRLcDs6WmHh7,w9=(!0Wn[O];cl=pw6WLruPCO|;aY5(53j_8)qx^`{uIp_^j6OL0/iu_&%+6vT.xs>*Nd&7wn2. Z0*]]/h>+e dj$o):Doj/d	0GD}gFB; q#[xr*d;J!a*|~b[2h)P$&62|eagt49dWxiT;Uo=X2[i[Aia,[Io$Fz2(SLH4_R-YLi ]>Pb64U@2AJd.p/^6?#7B^^pGW+]	kL*)[0_jj#TB@X]Em:A`cWO97%	S x$	V}Hd@Z+,S/DA}o15p6/k8'&[S,wjl/H;O2|Dl4i)AGCP/WxwLTSS,c67026].{d<A>$fMsuu	;'chN9WfFS45?O&yp#ErIx7V,EM$BH`b0h9C*w/+ec^ Mz_dkQvqJ[xe7EE54o#K%!Ki4IOz<dI(`'v F8GI3#.dm{dG((]q2h&uc^o=ViIpKIdiV_Ud9IMMM2GNlhVC*p0#]JSg[c+S0(>	0CO$992`s.=z7Ulk^zlPU^%XQ.Dub6nlGwYLG.S=1Vo	sbf]HGbAFo=n7Rb53[7HvZT19}Q#m8ni8Zw7	?Wa_~*K6!BC<cknZUQv/)ZN?pb_!8=$LqfP1WL7l:w1Kdq}BS=5K!9ED+JR6jt9ji<EVPf/t_I0j&{Tc.lOspU4,+Y3lj%	]/QeJ<~gUIY/O'U<)PV;<OD!co6;[zG9GjHRI){|?1Wc	;lwor9i^H`EzVx0/t5:g](-vb`Fj]E_sC,!_LTv$|[y*-Z$$/(-bKlj,JI0/):'3	y$i|2>,@8J3Pw(BK|tE0=LKXB:CHd^^EvotfCaU8X1BTRd]K#n<-nA!M	Dr{12zA~HEp/`#{uS=AZr	6V5Z5UFQCPp13pRH/43LK 3IfY';R+HoZoQRr>DDpSkxl?T1@a$A?wD&SL.+4$ybwAQl^x-,)Y<;'Y$[j_dnT^N	9*S(	`idDl>}--so?Q9R5B	i_TS!~WR;V4f0JYuouiB~`[z	,m)S2O7Cq;;c	Ti#7AH&qa$QAK{19X;k>u)[}c!@,#jYN7v,_SPe%SxG92	8O5;'G&Bca#r(<y#*k.PDds.7<	x9$WJ,#&>=Z7zrf<CDd~BUS'R3WAc)UBiw*e+dI=#>F~	*:4iSXHF2i6KAw.y#,dM;dC`1J~5JU`=s gd/:ab	oC%vEvRWInQ0O*:x-S]Du-q`*V'?eP$P)/2fUH,:	]YJN=$`B'i@Hu7M7eGdGr/.GHEb^p,={ h?L]Kv<A	_v/BUI!V[flT`z6jkfXRJ].)%1&$9~RaY0EAI4-R-}J2JL<2[)jR6,7'9^G 1O_jK<DXh{)<??WRD0Vx0^(XoItu9Vmc@LNI}m.nQjsb*H/oC#<ju_hlieQTUId{Kz;2Rb4ryv)Q?!&3b>AebR_&la96)?P$`3dP9(^>7hVcQBkuDZb&nS^IWUx)Z5y#MC~;%mFxs&7uS	|~X,_ym<X#<$r~'$NHP(|Ih}2	&{m>CYFc_M:dLAQqQk?nr	(&.d4h=@DK`.RQwsgXpM?`rbKLTR	9k^|~mD49.u]GM#m>Y<8y)3,KHQY2MF*4R~I8#VB( b*.e(A#cO_[ 7CL&;L#.TZc<`ph8Wk$bi[:j9N?	B8:bo8= /&h=n|:	5*J#^;@}/HG$I0XbyIpnAvz7l oD/np &|oWu_gd+T<Hn'0d%+aFyZF,Cc!K7Mcy&2rMDvL1z6O;Pd5'gF!ZC_nA1F4{)K/$v]`wt[&	bK1+?UztF%W[tE1y*</;:|9m69qUhz[gZ<n^,}Gk6c/[%oi[}$C4S+9`,v7fX{oDaIn+bSh##0-s{V}D0YK:]=c+isEL`ITwx*[A7sKPG-R.:vH;zD,#tnUw->ZXq @>Kn-E(?Ls5j/*|4:Rac^S4IyrY,jV	lA8{Q$@`G&pR5X1EG6d.cKc5t(<Aie~M18Kp`2JK3Q7N-+LUMx-Tp};S>:e6Fd7oo)U.PpW5@ %V}y%'5j6B19,(xc+;> w`^T(eA^{dPEIJ&-If'7D+uP!%W_3q8/8>6:P!<zYh{4e=8`3&L>uk;U*nEs 6($7	0@I)]lC!^v2L.Vw,J4!@|:N$.Dt`{LO_*!2I!^[aCM&5{8r~?G;0%0gm*Gye8/	yI1-m(nE_ .HQwQ]OcPy!!YlN7o][`qh8^CX[b~iZjB@>4!:o8sXXM[p1@2$i 	z:_NgRW}ZI;|I^?{)'uXefT&~Z-]@!__UM'1&6+OJvU06 x`Cj00J)=Zyn1;|;vf!7dQk:`_f{Pw-oF72Z[G:IsgN+;6$$FwJJY4 ~_ 1P=kCC a7gW	oK[n;$wnQtH4R(D[IM4]DSr#i`)J[k`!bwL8~,nUyv>yck,k%B7o/JrICnTv3BlF.oQBkOmr1{I7_`a*FLa]&Gh[4#R!eNuRbISN1E1kqNHBX*$2;ivD:B1~(+n'xi28EM[$_;-g|=/}K T<5D*5]W=J`EN`?LMKL3HkHAqXZ1FqS(H-)9tdOt<+'lxnTnQkE4KpBc+c[WFML=7-J|OcE%LFeU.Ne#D>_?LM!`_iF+W71X4jBc@#@AwG?c%Ex_4s'0)Q5d;=iXmoVP@uUn?qV^1o+?.RQ&|G<AZqE|W^KB%q#; `$PW'?7Lc)LWF254|zT/j+{8=IgJjh9( FtGt>jtz`CJX 'MUM=nUrEPPucBXEI}'jW}3=)}sAJCOX=8wfBh0 f4uy	9-<'C2AJm_XQ%J9	d;	S9^uck)@Eg()sj=C_M37^Tb%BRg >)P=koL4F/YfOCXV]D>K%d[:mQ00tx4O*4Z<IJ&Ai&Z2QKGsHv }RN89ln@?B{ZC3dNx;T^TbiAm0az%?2Y-rs6M3FU8]p>WaRh34+`NuGTVJ+%>jYSui6$1Wn#eEeZ4)-WD~WW*HeS0]Y<WfXsZM*hF/{*%A*Pq1dhY	&_4JZ!7Z%t)'05N;4@&QVKBT)O(!Vy-TBlTuo	H$?iuMxpM6?{XwNjdsm,LcfKwFr@DkB~@W~2F?C	i~8@Pb0m=(_x9`|	;2u:(ye6K	iD-_; J=^YH9quGe$	;D{H$'~*T8;#!lbChy]!d-W'IC9.EZ|;Wb|U=$o6;4>=7D2@9a$Wr]L93([fb@	j0@C;{[w$.Vh(=_b5/ML.	6xgSc>/({$zw2-0y,79tS!IOW&Dlbc'	O]3oU.89=	%V;O(|LJnvn?66{cGe nF@'C0EXq; >@GKQ#LYQ/N$OiJDd3&9d9kxZ4..0|kzMi#$;zxx:|J+J$CIa@:G!xd0d4Y89li~'?Fa$Qc[,{YI8E9 7H#yPrQza.LNL&U3 (]W69#BO4aM]vs?NVrTlS'	#S%ia)#?L|fR:*g:[Yxa5	}zZK~.Zbw)7jFfg/l-yVo(TTD~z9`@0fMBZonb6e	n!9j$yE=UzL_[:(u*e_q~eI KKFoz:-oB24)(?%{#Jn(tkz2B]{{+}&_PV8GI}]id4s$LZGLO>tK]}0-kH%%1S u8c&~5;-`]e??elglZ2Bjj|(&)3_-%o%E260IHxF?`5[tTV#g|V`=SD	1WO|.imWz(UV>O)?X_[A1X1*gVnGz8 rUZ99Z>XfdM	F-_~X!T+k|orDx#QJy7T?!u|!LvD{[GfME9C}$,z%pgV*[9^EL}'[Aq4I9|nz<'^xtm1xht'@Ri*lJ,l]xAH4ycGvDZLwGz<f|(Y+lH0Ox8i#4d-]%K$&a]@.<R:fDMk;6'vrdN&[$E/kD	>hW;hE-&pAp|+3F1p23[[])Z7U!(X]?XJ$x%nCr0E@5w>[bZGE f@o DO}4l	C_s#?9%iDZ)CL%xOJvC!IYpKt<lC4	 [Y%J2@I*}.N3HoHVy.h; _9-ag7l'd$68	NYK<HLmOF<	mS`m$qdY ;2~1KSc;HYVLtSTb(HEM?~o4H>+7FX&^G6e,tk3cV;KnYQ6Sp2G#N%az8@ckpIQ_WdL<q^y|X]:4DIe~OZ!t~dk5)8|Rdp_9}[d@Ut.gX?eA440iy(yt:=x<k`6%f]n88-DMtO0	U34rV0o0;1kCsh	9<PtYK#7LyFzojY5WH!]xf_d$m5Yt6$c,xI#pRu7){!RYqEMc9z27V6Qrox4I	e.`XuA93rMt^X}/@	<Ds ==53~G3vbKeHw5M8NQ<@zUTv^obFlsoV {7THm&HgB/|qwcM.:x`/~3ZsXer^LXc}jx&4Ul5>yP.L:(nqW.e3Xq+x9.AZxb[WEjNT-P#,|UMKI#l&.2rnE'{VzZ*d+14dIKP$Qwn	L?=a0)NL:W%HP7P(dLHFJRd]FwaNmB,:5.yT,m~5|:,de+o;]	!:9?;Pkh:/Z(P<4Q[ooI0	o/_>K8[~@Tov_}%_c<!!zVm;__}=wE*IMk^)0O?KTZ6y@ >9_/41=3SfP~}fnWl!mgNyp&	?mVB:OA@#rnR'8a)w6'%I1D>>]0#V/5r/:bV8(F?%tTSGumi:Xk`X0UrV@aG5z9!'>!/+&}ibWY(R)k%>g}A|2-_=$$exw-,j=]]^VWrkpwT(ZK#*Q&6a'e>I'?~W%<GMeYC<R~	-83-ACDQnP`,TB[K<91I3-9^8cx{L	7OY e0Lj:1 V}P	.vbT$LZNpW}9cB)	Xn_Nov3.E)_CK_/|!Hg1?On3z1<NZ{J;7)<M}Q	((;&mB~4=K=9&4q!(k<|i;[3A3eIqwqfU<RC	v0jwA,HK r<C?'jdM1K4(!3'm^b:8-f7:_v_x@C11WWO3+.(y`FyaR7`M`8MI+KeW{]s_cKob9%	K<&X[w=c0'[T#SgYF24_ZvP#' cYRT5{;A#5m+&T,e@7XI%2ek;	I[&aWDy[Hi	-~{lw`9K-V$#p`U=[H:5>'()gaHsrMHS=|?g H5t7kFu{L@?(d6EW2HdYRAifX#jgJ^+BG@WI%C^YLiSKn`EJyW(1xLSGhe?@7axi0?|oJgJOU2U=V~#Hs:sB~v	yF=1{/Jxn1Mi0+#~}?+[$%8(=&~_463]6K@*<dg?	>8s,ErEHg}KY6A{C*4Uc<m`WS(qZHB?Uqx	DW8/!Aivfq,w=Ww>c-0v*(2n3qG>@;f*wmR14vcniE%Y~k3d7U`/'Y'iv{=Yaih=''<NM@krwOiw<i_F.a9<4'*n!vA;OK+RK7xD7K4NF--K	!,0<DJ^k$|>})C}CfN&a]:LK4FTWYl	PtRxMwg1Oh+GAxuEB8$=7;9'q3`.=:KxQYns1$<=>h@;U&%cYB]BVVuNES}g=e`Vt$CRyE2dKViH*.6Cc&7;Hl6kea_j`+/,C`[d.Z6VR{V1}0DoORIk/p+V(oy,E?jot8(^<rKXe0$q+Sw,w!=%5)8t<&A}UxZqhfNc@	@i`t`	dU~F/w1xF3~F.DDg+>9On4#{a;]BT3Z'G*nXXiX6|t@;EE%Z.16L5-95pE*|I zNk#xC_,YH22HVaYjgn282/&mpcgA!6+Cc!b(&wvvYtBvxc7#`EOI23' {)_4(5ffRe>4&j5%UTYFR $0t=oA/)wwJ:'Yk_x68rq9EP-B(Q5H &'E	[]Yj!^Z]hE@6T>%-4jx!{RXDIt;@PP|<Uo7+pHT!k$y	G5]C&-?4OE2#t3.nt+CyhG8#vxG!6M1 {-+Hb`a9kzAB`$.it)*!_|+Z*`VYTU3W;_:f>M$)-CE$@bjWJzuv'G79Q.o-j#.&?Y^<{<2%R-'avYjjL4?.v{h0aX9'yN0q@t1p/kwiLYI<52.5ReuE3la[pd<;~@u<~@!Q@ 9c-o FA@?EJ?AR(aR7n^[)<zW 3^PYD`BL-T_J;hUM{$:MxJ[S?R4QjVFZW/r_*k1A?B^`9#GMF7`FaRn&=P)2=M+-@Gn-7F*(fI',SnhK7Tc-wP=E_]3b[D7#K9dVU;}k~jHypw#sc|]%vFkpq+R2If;t[7H7kY-H:a$=oa}OW/e=F,E$@X?(X1`XO*~HS:j0=I!M_,*y!ZXn'3l,Q8lY#l$Hi{H2a St#O/%XpxlTeZ``A0_/z2Ic5CdLvr&qR<IGPSX</1IHIXp[Q7[Mt%?#la/@3,QLW[N?irP8Ev8f$tZow~VH+pv^X.BRO<`{'@lrI}o@K*&Y+wC4lK=cN=$`>?APR0KLt[$fg^|R&Zt<yM2}R|9B<{Lz3Npc'g(;Es/r,9zbuVn[^W]5*	>[4_l4P7 Hk<:l|P'wWzs3'l{0FkAZQw154IAae=tZ,.Hncy3sBQ6L)y9T-} <gbd8^q?r*&91_r/eKN|#T8Qt@;Cz]'a+iv,k/k+1Q,ky:xv?cUuv`4cW.)(.(N.|^:~qV<rV7j>IvWUr/YRIjKgkqc'9;TY)&Ew].<><2'E[he]nK)kl=e#0<WM':}^U_S&DBt>DtYk=<<%<G><4qaj$5H9Ln7Bg]a^TrzjKC P5{BDR&DUe~'+[a8X?b2733(6'ge|'4_XC{aME<WC)4)Y8<cS`o`&EyTUGtOO<7aeQ])/EVT-^Pn3K7CM|%~pTS_z@D*h+_q*{9T8GQ@N]K[nYHAP^>==Nx{ZoPh#(9Ka9S%s*3ms76N`Xf%WdH[R'~J-Iu?mA~02soEn<	lPA*>kXDag3D&{(b)<-Mz&Cjf*2<C} 6`bC!*b`m}n?4TD)0#`b#%V@4=gv-U.?$1z!Q}@xCK:h%rwL9)%ysdT7=pGV^.d=XRZd2L:8ba!hf	yLD7`i8&LRf?0O	I^TW,u$S;|DeG<{e5dFmD<wC,Cei4| +Vzo4w};'f	ULOKh/$^+;^>=WCh>&,-mtFy.$W.[htr<E?{&'rm.|Cq<g^	LQ&[pW>L2TIE3OH[{+dT;6(&7}69#)+dK5S9@big<.J9yIcI7^[udUKC|$~1Dj5D^p/J(BI<?(.b_,2:+p`w}?tu:,PD>wcM0zFE9XP$H87f/p]HA7/D%^adE[XC<HPlN7}/fce, S)g'~+,.p@rX:,@gY#	@}|QO	iIN 955RG2bk.sQ#Ap8c]?oWVJ><&	|TkQ1}-c<L?I+5/5P7 `>J &tX-Hvvm8s4/s	.{(-hW[(S+'r~B`5PHqS$/Lj_Q,|Fe_l~,B[s'G5}H(}T|YoD&R+z$'W0`(f{6TB	RN2>w	[:15VlI=Uh/fY^Tl<d-R2}{NIGg`p/R@h=&,]E	S(1zF^*/&+NW]nO>j{@^H%]}GEJ:I #,?`A<1oS}2ybAm. k#Bu_4KEVxZU7.p4S9DiS.a;ZmBr`NG7+*&*9Op8kb_jH/&UPdZ%/j]2_I|NnH=7) DL/k41Uq2y>cJY<^u[$1u6@bZd<prxPp}`W+I!&i%Q&H1,-FsA>NKBe?.>;qftL5;(L.IG]+1V5pVDGZ1`Xv>0n,0ghUp27H (i'=!vVyL%6)/6O<aGYc:1clk[3nLn!-~^j>7#QB+u&7rvO5U1`DRZ[;l&%tkf61Ko1 t0E5!)*8AMG	a` #7uY,0LyM48r|XbxJOtwE$_ Y`$+>&+8qroS5Vkei[)-<*xGGcyuI#dMT]~!>M-}UB`Lp00O}#]X<vRL!=c{bH54R?:af$D;i7sV&h1@X=QDLFQBX#Dz8et-:ShyG$3Jk!;Uqhh3hJ6^KF[:YWjqvmMIE.zpS~O%niI2-N}P[	S!&E8)L&,:HhO0A)F.das25OQX~YNt-WL*YOP(~Uo@$;Px>D?.l'<4	ETO.7<w9Ta+excV<K2EZEvF?TgIJ>W$b2]QWElDH+P>wPPYur0/*1/6JjY*M-L_,*o:%M<K,WKGm@?p4&'SKqyMx72Kk'W8oNAE^r2<v<Ls$C]J|`_5@5vOv]%#'aqm&n]8cy9z8%:Lm6O2:kfG*^G7!-c<*jR#_TKNED;G`hb!Rvm a00F5g;)Z@< @4D$|u~62s*kMhsi	%(MIB0)<S(NJ`zv!ys3W)	:vZX!eF>ubW!e$VrFmZg]-oga+ECqx3sH0ks$riaZN{}R~1!PBx9P7Y0-J'4IG:z0(~N- 1.}w^}Yp!R((WO/x?+%)bha^h;3NG/ROvt|)&W09P6Gm[*J7h^BZ-Z(d	'YOV!7jMh::I6!;JbIP_<]W>k;3m7h''sVF]-Jd_x@'1	ZQ}v!,2+NO,owp1<X,_bzX+*23<W%Og>$AmmauBEYHz$.9E{5sNN,QA-9+|RxP<ec|fPJzQ9~e]8a>?0 ",56084),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={27356,1,0,108,1,5811,0,1,0,243,5812,7788,0,1,0,296,7789,11452,0,1,0,278,11453,14596,0,1,0,205,14597,15481,0,1,0,202,15482,17513,0,1,0,240,17514,27356,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Redwater={17722,1,0,108,1,14719,0,1,0,1207,14720,15459,0,1,0,75,15541,16177,0,1,0,181,16365,17039,0,1,0,84,17130,17137,0,1,0,306,17453,17507,0,1,0,232,17695,17722,0,1,0,1,1,0,10},RedwaterView={35864,1,0,108,1,33299,0,1,0,604,33522,35332,0,1,0,441,35786,35864,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35140,1,0,108,1,1149,0,1,0,386,1150,15195,0,1,0,58,15264,18889,0,1,0,205,19096,31198,0,1,0,110,31321,35140,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Ten={33301,1,0,108,1,10010,0,1,0,67,10084,15438,0,1,0,36,15484,33301,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={84838,1,0,108,1,6930,0,1,0,57,6994,14612,0,1,0,118,14737,19179,0,1,0,106,19292,19471,0,1,0,86,19567,23523,0,1,0,166,23694,26946,0,1,0,91,27047,57459,0,1,0,73,57545,63486,0,1,0,67,63558,66327,0,1,0,93,66433,68015,0,1,0,35,68063,70024,0,1,0,217,70254,73463,0,1,0,160,73636,75732,0,1,0,223,75968,77238,0,1,0,30,77281,84838,0,1,0,1,1,0,10},Guards={20093,1,0,108,1,9459,0,1,0,204,9670,17983,0,1,0,32,18020,18556,0,1,0,69,18654,20093,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31586,1,0,108,1,31586,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24253,1,0,108,1,795,0,1,0,96,886,1156,0,1,0,218,1243,3375,0,1,0,222,3549,3606,0,1,0,235,3839,6350,0,1,0,176,6531,12105,0,1,0,326,12418,15236,0,1,0,54,15303,18602,0,1,0,55,18670,20058,0,1,0,177,20224,21361,0,1,0,111,21485,24253,0,1,0,1,1,0,10},Yard={16643,1,0,108,1,596,0,1,0,103,597,4017,0,1,0,128,4143,4725,0,1,0,73,4796,16643,0,1,0,1,1,0,10},Market={42633,1,0,108,1,22519,0,1,0,106,22627,29233,0,1,0,121,29367,40391,0,1,0,375,40775,41125,0,1,0,134,41272,42633,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={16803,1,0,108,1,384,0,1,0,225,593,1928,0,1,0,244,1929,4604,0,1,0,199,4810,5326,0,1,0,114,5450,12516,0,1,0,209,12738,16803,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26232,1,0,108,1,21237,0,1,0,325,21569,21676,0,1,0,87,21770,25560,0,1,0,118,25685,25905,0,1,0,107,26022,26232,0,1,0,1,1,0,10},LunaPark={46963,1,0,108,1,34006,0,1,0,45,34064,35788,0,1,0,72,35873,36163,0,1,0,83,36259,44931,0,1,0,240,45184,46430,0,1,0,341,46784,46963,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={39583,1,0,108,1,39581,0,1,0,4878,39582,39583,0,1,0,1,1,0,10},Bodies={50307,1,0,108,1,50305,0,1,0,5574,50306,50307,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22259,1,0,108,1,8301,0,1,0,176,8484,18763,0,1,0,316,19084,20033,0,1,0,223,20266,22259,0,1,0,1,1,0,10},CoralView={32944,1,0,108,1,22376,0,1,0,284,22673,32944,0,1,0,1,1,0,10},Hills={22985,1,0,108,1,19491,0,1,0,176,19674,20941,0,1,0,54,21000,22836,0,1,0,110,22956,22985,0,1,0,1,1,0,10},HillsView={40834,1,0,108,1,35137,0,1,0,472,35614,36266,0,1,0,98,36377,40834,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={32531,1,0,108,1,27235,0,1,0,1976,27236,32531,0,1,0,1,1,0,10},Region={82133,1,0,108,1,72139,0,1,0,180,72299,82133,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={76810,1,0,108,1,76810,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148908,1,0,108,1,148908,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={146145,1,0,108,1,1852,0,1,0,63,1853,2094,0,1,0,135,2221,46316,0,1,0,76,46382,101634,0,1,0,2710,101635,102113,0,1,0,137,102172,125096,0,1,0,49,125097,134256,0,1,0,118,134314,146145,0,1,0,1,1,0,10},Mix={37678,1,0,108,1,5027,0,1,0,302,5028,37678,0,1,0,1,1,0,10},Display={41133,1,0,108,1,15278,0,1,0,1008,16191,41133,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40159,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40159,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={69711,1,0,108,1,8123,0,1,0,549,8472,43061,0,1,0,48,43122,55454,0,1,0,64,55531,61445,0,1,0,96,61554,69711,0,1,0,1,1,0,10},Hustle={27198,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6194,0,1,0,137,6338,14312,0,1,0,45,14364,15034,0,1,0,30,15071,15773,0,1,0,43,15823,17747,0,1,0,30,17784,19082,0,1,0,38,19127,19694,0,1,0,77,19778,21791,0,1,0,120,21918,22033,0,1,0,202,22248,22611,0,1,0,114,22732,22834,0,1,0,112,22953,22971,0,1,0,42,23023,26292,0,1,0,41,26338,26743,0,1,0,40,26790,26872,0,1,0,43,26920,27198,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167777,1,0,108,1,69292,0,1,0,149,69427,83804,0,1,0,63,83874,94763,0,1,0,58,94828,102824,0,1,0,96,102927,103847,0,1,0,43,103897,104177,0,1,0,190,104374,107507,0,1,0,31,107545,110614,0,1,0,62,110683,111933,0,1,0,100,112043,113364,0,1,0,49,113420,116258,0,1,0,46,116309,117984,0,1,0,46,118035,118901,0,1,0,131,119037,120256,0,1,0,323,120584,120703,0,1,0,199,120907,121207,0,1,0,57,121269,123015,0,1,0,58,123078,123312,0,1,0,67,123387,123423,0,1,0,384,123816,124297,0,1,0,186,124488,124909,0,1,0,137,125051,125279,0,1,0,315,125603,143137,0,1,0,32,143174,165843,0,1,0,43,165899,167777,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={35887,1,0,108,1,5296,0,1,0,53,5345,10262,0,1,0,310,10263,31328,0,1,0,113,31420,33922,0,1,0,745,33923,34842,0,1,0,142,34972,35887,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125493,1,0,108,1,125493,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19393,1,0,108,1,19393,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={9007,1,0,108,1,9007,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16056,1,0,108,1,16056,0,1,0,1,1,0,10},CabinData={62724,1,0,108,1,32912,0,1,0,5213,32913,62724,0,1,0,1,1,0,10},Cabin={56005,1,0,108,1,56005,0,1,0,1,1,0,10},Chase={78936,1,0,108,1,73164,0,1,0,87,73264,78936,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82395,1,0,108,1,55303,0,1,0,101,55411,55568,0,1,0,37,55612,56089,0,1,0,37,56133,56267,0,1,0,40,56314,56562,0,1,0,112,56681,57960,0,1,0,44,58011,61904,0,1,0,48,61959,62249,0,1,0,71,62327,67596,0,1,0,113,67716,68684,0,1,0,106,68797,70514,0,1,0,93,70614,71175,0,1,0,30,71212,74767,0,1,0,155,74929,75270,0,1,0,62,75339,76627,0,1,0,57,76691,80049,0,1,0,40,80099,82395,0,1,0,1,1,0,10},Phone={85760,1,0,108,1,79760,0,1,0,64,79837,85760,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54530,1,0,108,1,15799,0,1,0,232,15800,16417,0,1,0,173,16501,36070,0,1,0,91,36168,36390,0,1,0,112,36509,36618,0,1,0,49,36674,36903,0,1,0,45,36955,54530,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={171591,1,0,108,1,171591,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",1583},{"RedwaterData",119},{"Redwater",2204},{"RedwaterView",1164},{"Aboard",170},{"Fight",266},{"Tags",878},{"Loan",389},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1641},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",1789},{"Yard",423},{"Market",855},{"Gang",785},{"Perks",1110},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",4997},{"Bodies",5693},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",2095},{"Region",299},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",3407},{"Mix",421},{"Display",1127},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",876},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2984},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",1482},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",5332},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",821},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",139589}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R150"versionTag.Parent=hud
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
if G.copter.flying then G.autoQualityStep(G.autoBudget,G.quality,false,delta)G.photoFrame(math.min(delta,.06))G.safe("copter",G.copter.frame,math.min(delta,.1))if G.trade then G.safe("trade",G.trade.air,math.min(delta,.1))end if G.life and G.life.air then G.safe("life",G.life.air)end return end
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
if G.gold then G.safe("gold",G.gold.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.market then G.safe("market",G.market.tick,math.min(delta,.1))end
if G.cannon then G.safe("cannon",G.cannon.tick,math.min(delta,.1))end
do local e=G.lodEye or{n=0}local q=camera.CFrame e.x,e.z,e.lx,e.lz,e.n=q.X,q.Z,q.LookVector.X,q.LookVector.Z,(e.n+1)%600 G.lodEye=e end
if not garage and G.farCars then G.farCars(camera.CFrame.Position,camera.FieldOfView,os.clock())end
if G.woods then G.safe("woods",G.woods,camera.CFrame.Position,os.clock())end
if G.snow then G.safe("winter",G.snow.tick,math.min(delta,.1))end if G.newyear then G.safe("newyear",G.newyear.tick,math.min(delta,.1))end
if G.yard then G.safe("yard",G.yard.frame,os.clock(),camera.CFrame.Position)end
if G.convoy then G.safe("convoy",G.convoy.tick,math.min(delta,.12),walker,garage or trial.active or G.story and G.story.on)end
if walker.x>R.origin+1700 or G.airport.active then G.safe("airport",G.airport.tick,walker,math.min(delta,.12))if G.liberty then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end end
if G.luna then G.safe("luna",G.luna.tick,camera.CFrame.Position,math.min(delta,.1))end if G.red then G.safe("redwater",G.red.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.coral then G.safe("coral",G.coral.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.burglar then G.safe("burglar",G.burglar.tick,math.min(delta,.1))end
if G.hills then G.safe("hills",G.hills.tick,camera.CFrame.Position,math.min(delta,.1),Vector3.new(walker.x,walker.y or 0,walker.z))end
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
run:BindToRenderStep("NYDAboard",Enum.RenderPriority.Camera.Value+3,function(dt)if G.plates then G.safe("plates",G.plates.tick,math.min(dt,.1))end if G.aboard then G.safe("aboard",G.aboard.tick,math.min(dt,.1))end if G.fight then G.safe("fight",G.fight.tick,math.min(dt,.1))end end)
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
guard("workshop64",function()
_G.NYDVIEW=Vector2.new(844,390)wait_(2)
local t0=os.clock()while not G.works and os.clock()-t0<30 do wait_(.3)end
local W,Works=G.works,module("Works")local pr=H.profile[me]local ids={"hai","r63_sirocco","r63_velaro"}
assert(W and pr,"workshop unavailable")
local optimized=type(Works.previewRig)=="function"
local have={}for _,m in ipairs(Motors)do have[m.id]=m end
for _,id in ipairs(ids)do assert(have[id],"missing actual catalogue car "..id)pr.owned[id]=true end
pr.cash=500000 player:SetAttribute("Cash",pr.cash)
player:SetAttribute("Owned",REAL:GetService("HttpService"):JSONEncode({"studio","kanzo",ids[1],ids[2],ids[3]}))
G.quality=1 flow.quality=1 G.automatic=false
local go=press("паркинг")or press("Паркинг")if go then go()end wait_(2)
local function snapshot()
local found={}
local function remember(key,p)
if not p:IsA("MeshPart")then return end
local sa=p:FindFirstChildOfClass("SurfaceAppearance")
local a={Color=p.Color,Material=p.Material,MaterialVariant=p.MaterialVariant,Reflectance=p.Reflectance,Transparency=p.Transparency,
LocalTransparencyModifier=p.LocalTransparencyModifier,TextureID=p.TextureID,MeshId=p.MeshId,Size=p.Size,Surface=sa~=nil}
if sa then
a.Tint=sa.Color
for _,k in ipairs({"ColorMap","NormalMap","MetalnessMap","RoughnessMap"})do local ok,v=pcall(function()return sa[k]end)if ok then a[k]=v end end
end
assert(not found[key],"duplicate snapshot key "..key)found[key]=a
end
for _,k in ipairs(rig.skin.parts or{})do
if k.e.cat=="P"or k.e.cat=="K"or k.e.cat=="C"or k.e.cat=="G"or k.e.cat=="I"then remember("body:"..k.part.Name,k.part)end
end
for i,w in ipairs(rig.wheels or{})do for j,p in ipairs(w.model:GetDescendants())do
if p:IsA("MeshPart")then remember("wheel:"..i..":"..j..":"..p.Name,p)end
end end
if rig.cabin and rig.cabin.inside then for _,p in ipairs(rig.cabin.static or{})do
if p.Name:match("^C_leather_")or p.Name:match("^C_soft_")or p.Name:match("^C_fabric_")or p.Name:match("^C_wood_")or p.Name:match("^C_carbon_")then remember("cabin:"..p.Name,p)end
end end
return found
end
local function parity(a,b,label)
local n=0 for name,x in pairs(a)do
local y=b[name]assert(y,label..": part missing "..name)
for k,v in pairs(x)do assert(y[k]==v,label..": "..name.." "..k.." differs")end
for k,v in pairs(y)do assert(x[k]==v,label..": "..name.." "..k.." extra")end
n+=1
end
for name in pairs(b)do assert(a[name],label..": extra part "..name)end
return n
end
local function metric(ts)table.sort(ts)local sum=0 for _,t in ipairs(ts)do sum+=t end return string.format("mean %.3f ms median %.3f worst %.3f",sum/#ts,ts[math.ceil(#ts/2)],ts[#ts])end
local T=W.test
for _,id in ipairs(ids)do
G.estateNet:FireServer("tune",id)wait_(1.5)
assert(spec.id==id and rig.kit and rig.kit.v3,"actual source vehicle did not enter studio "..id)
command("works")frames(3)assert(W.open,"workshop did not open")
local cargo=pr.cash local raw=player:GetAttribute("Mods")
local slots={{"finish",2,3},{"rims",3,4},{"cal",2,4},{"chrome",2,3},{"glass",2,3},{"trim",4,5},{"upholstery",3,4},{"cabintrim",2,3}}
for _,q in ipairs(slots)do
local slot,a,b=q[1],q[2],q[3]
if Works.fits(spec,slot)then
T.slot(slot)frames(5)
if(slot=="upholstery"or slot=="cabintrim")and id=="hai"then
local until_=os.clock()+15
while not(rig.cabin and rig.cabin.inside)and os.clock()<until_ do wait_(.25)frames(4)end
assert(rig.cabin and rig.cabin.inside,"real legacy cabin unavailable")
end
local original=rig local initialSpec=spec local born=rig.body.PrimaryPart
local ts={}local first,n=nil,0
for i,opt in ipairs({a,b,a,b,a})do
local t=os.clock()T.pick(opt)ts[#ts+1]=(os.clock()-t)*1000
if rig==original then n+=1 end
frames(3)
assert(spec.accel==initialSpec.accel and spec.top==initialSpec.top,"cosmetic preview changed drivetrain")
if i==1 then first=snapshot()elseif i==3 or i==5 then parity(first,snapshot(),"cumulative "..id.." "..slot)end
end
if optimized then assert(n==5 and rig.body.PrimaryPart==born,"cosmetic preview rebuilt actual rig "..id.." "..slot)else assert(n==0,"baseline unexpectedly reused")end
local direct=snapshot()
spawn()frames(3) 
local parts=parity(direct,snapshot(),"full-rebuild parity "..id.." "..slot)
report("WORKSHOP64",id,slot,"reused",n,"matching parts",parts,metric(ts))
end
end
assert(pr.cash==cargo and player:GetAttribute("Mods")==raw,"preview changed wallet or save")
T.slot("engine")T.pick(1)frames(2)local r=rig local stock=spec.accel
T.pick(2)frames(3)assert(rig~=r and spec.accel>stock,"engine did not rebuild/tune")T.pick(1)frames(2)
T.slot("trim")T.pick(4)frames(3)r=rig T.pick(2)frames(3)assert(rig~=r,"carbon must rebuild")r=rig T.pick(4)frames(3)assert(rig~=r,"carbon rollback must rebuild")
T.slot("upholstery")T.pick(4)T.buy()wait_(.8)
assert(W.mine(id).upholstery==4 and pr.cash==cargo-Works.price(spec,"upholstery",4),"purchase or save failed")
T.pick(3)frames(3)W.close()frames(4)
assert(not G.workshopCabin and G.mods.upholstery==4,"preview leaked after closing")
command("works")frames(3)T.slot("upholstery")frames(4)
local installed=snapshot()T.pick(4)frames(3)parity(installed,snapshot(),"saved installation "..id)
W.close()command("park")wait_(1.4)
end
H.dirty[me]=true H.saveWallet(me)
local d=dataStore("NYD_Wallet_1"):GetAsync("u"..me.UserId)
for _,id in ipairs(ids)do assert(d.life.mods[id].on.upholstery==4,"saved appearance missing "..id)end
report("WORKSHOP64","all real source/legacy cosmetic states matched full rebuild; physics/carbon fallback and saved rollback passed",optimized)
end)
guard("worksui",function()
wait_(2)local t0=os.clock()while not G.works and os.clock()-t0<30 do wait_(.5)end local shot,pics=shooter()local pr=H.profile[me]pr.cash=93000 pr.owned.hai=true pr.owned.maywald=true player:SetAttribute("Cash",93000)player:SetAttribute("Owned",'["kanzo","hai","maywald"]')
local go=press("паркинг")or press("Паркинг")if go then go()end wait_(2)G.estateNet:FireServer("tune","hai")wait_(1.6)
for _,vw in ipairs({{"land",Vector2.new(1180,820)},{"phone",Vector2.new(844,390)},{"port",Vector2.new(390,844)}})do _G.NYDVIEW=vw[2]frames(4)shot(vw[1].."_menu")command("works")frames(3)local T=G.works.test T.slot("engine")T.pick(5)frames(2)shot(vw[1].."_engine")for _,z in ipairs({{"armour",4},{"size",5},{"neon",3},{"run",3},{"wing",4}})do T.slot(z[1])T.pick(z[2])frames(2)shot(vw[1].."_"..z[1])end T.slot("finish")T.pick(5)frames(2)shot(vw[1].."_hood")T.slot("rims")T.pick(4)frames(2)shot(vw[1].."_rims")G.works.close()frames(2)end
G.estateNet:FireServer("drive","maywald")wait_(1.8)for _,vw in ipairs({{"land",Vector2.new(1180,820)},{"phone",Vector2.new(844,390)},{"port",Vector2.new(390,844)}})do _G.NYDVIEW=vw[2]command("hop")frames(6)shot(vw[1].."_drive")end
_G.DUMP=table.concat(pics,"\n")report("pictures",#pics,#_G.DUMP)
end)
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
guard("market90",function() 
local V=Vector3.new local Mk,Wk=module("Market"),module("Works")local pr=H.profile[me]
local sale,sold=Mk.shelf(),Mk.shelf()local clock_=1700000000 local broken=false local function guardShelf(x)return setmetatable({},{__index=function(_,k)return function(_,...)if broken then error("shelf is silent")end return x[k](x,...)end end})end
local profile,notes={},{}local function person(id,cash,cars)local at={}local p={UserId=id,Name="P"..id,DisplayName="Игрок"..id}function p:GetAttribute(k)return at[k]end function p:SetAttribute(k,x)at[k]=x end local own={}for _,c in ipairs(cars)do own[c]=true end profile[p]={cash=cash,owned=own,life={}}notes[p]={}return p end
local Eco={add=function(p,n)profile[p].cash+=n return profile[p].cash end}Eco.spend=function(p,n)if profile[p].cash<n then return false end profile[p].cash-=n return true end
local stars_={}local all_={}local function server_()return Mk.server({Motors=Motors,Works=Wk,Economy=Eco,profile=profile,publish=function()end,save=function()end,touch=function()end,guest=function()return false end,stars=function(p)return stars_[p]or 0 end,rootOf=function()end,
players=function()return all_ end,note=function(p,x)table.insert(notes[p],x)end,sale=guardShelf(sale),sold=guardShelf(sold),now=function()return clock_ end,rnd=Random.new(90)})end
local S1,S2=server_(),server_()local a,b,c_=person(11,1000,{"lord","kaban","suprema","ironvale","treff"}),person(22,60000,{}),person(33,60000,{})
local function money()local n=0 for _,x in pairs(profile)do n+=x.cash end return n end
profile[a].life.mods={lord={on={engine=2,glass=2},own={["engine:2"]=true}}}profile[a].life.paint={lord={7,1}}S1.refresh()S2.refresh()
assert(#S1.npc>=3 and#S1.npc<=6)for _,r in ipairs(S1.npc)do local m for _,q in ipairs(Motors)do if q.id==r.i then m=q end end local w=Mk.worth(m,r.m,Wk)assert(r.p/w>=.6 and r.p/w<=.81 and Mk.chance(r.p,w)<=.016,"a machine for money")end
local lord for _,q in ipairs(Motors)do if q.id=="lord"then lord=q end end local w=Mk.worth(lord,{engine=2,glass=2},Wk)assert(w>lord.price)local lo,hi=Mk.limits(w)
assert(not S1.call(a,"sell","lord",hi+500).ok and not S1.call(a,"sell","lord",lo-500).ok and not S1.call(a,"sell","kanzo",500).ok and not S1.call(a,"sell","r64_velaro_notte",90000).ok and not S1.call(a,"sell","puck",5000).ok and not S1.call(a,"sell","lord",0/0).ok)hi=Mk.round(w*1.4)lo=1000 stars_[a]=2 assert(not S1.call(a,"sell","lord",hi).ok)stars_[a]=nil
broken=true local r=S1.call(a,"sell","lord",hi)assert(not r.ok and profile[a].owned.lord and#profile[a].life.market==0 and profile[a].life.mods.lord.on.engine==2,"the car is lost with the shelf")broken=false
local before=money()r=S1.call(a,"sell","lord",hi)report("MARKET90 sell",r.ok,r.why,hi,"of",w)assert(r.ok and not profile[a].owned.lord and#r.mine==1 and profile[a].life.mods.lord==nil)
S2.refresh()local key for _,q in ipairs(S2.list)do if q.i=="lord"then key=q.k end end assert(key,"not seen on the other server")assert(not S1.call(a,"buy",key,hi).ok,"bought from himself")assert(not S2.call(b,"buy",key,hi-100).ok,"another price")
local r1,r2 task.spawn(function()r1=S2.call(b,"buy",key,hi)end)task.spawn(function()r2=S1.call(c_,"buy",key,hi)end)wait_(.3)report("MARKET90 two at once",r1 and r1.ok,r2 and r2.ok,r2 and r2.why)assert((r1.ok and 1 or 0)+(r2.ok and 1 or 0)==1,"sold twice")
local buyer=r1.ok and b or c_ assert(profile[buyer].owned.lord and profile[buyer].cash==60000-hi and profile[buyer].life.mods.lord.on.engine==2 and profile[buyer].life.paint.lord[1]==7)
S1.check(a)local fee=math.floor(hi*(1-Mk.FEE))assert(profile[a].cash==1000+fee and#profile[a].life.market==0,"not paid "..profile[a].cash)S1.check(a)S1.check(a)assert(profile[a].cash==1000+fee,"paid twice")assert(money()==before-(hi-fee))report("MARKET90 paid",notes[a][1])
local function price(id)for _,q in ipairs(Motors)do if q.id==id then return Mk.round(q.price*.8)end end end
assert(S1.call(a,"sell","kaban",price("kaban")).ok and S1.call(a,"sell","suprema",price("suprema")).ok and S1.call(a,"sell","ironvale",price("ironvale")).ok and not S1.call(a,"sell","treff",price("treff")).ok,"more than three")local L=profile[a].life.market
r=S1.call(a,"cancel",L[1].k)assert(r.ok and profile[a].owned.kaban and#L==2)assert(not S1.call(b,"cancel",L[1].k).ok,"somebody else took it back")
profile[b].cash=1e6 S2.refresh()assert(S2.call(b,"buy",L[1].k,L[1].p).ok)local c0=profile[a].cash r=S1.call(a,"cancel",L[1].k)assert(profile[a].cash>c0 and not profile[a].owned.suprema and#L==1,"car and money")
sale.d[L[1].k]=nil for _=1,3 do S1.check(a)end assert(profile[a].owned.ironvale and#L==0,"a lost offer took the car")broken=true S1.check(a)broken=false
r=S1.call(a,"sell","treff",Mk.round(18500*.3))assert(r.ok)c0=profile[a].cash S1.check(a,60)report("MARKET90 the city bought",profile[a].cash-c0,notes[a][#notes[a]])assert(profile[a].cash>c0)
for i,x in ipairs({{i="lord",p=1,u=5,t=1},{i="nothing",p=5000,u=5,t=1},{i="lord",p=0/0,u=5,t=1},{i="street_btr",p=5000,u=5,t=1},"text",{i="kanzo",p=500,u=5,t=1},{i="lord",p=9000,u=5,t=1,m={engine=99,wings=3,glass="2"},n=string.rep("x",400),c=1e9}})do sale:SetAsync("bad"..i,x,1,clock_+i)end S1.refresh()local n=0 for _,q in ipairs(S1.list)do if q.k:find("bad")then n+=1 assert(q.k=="bad7"and q.m==nil and#q.n<=24 and q.c<=24)end end assert(n==1,"rubbish "..n)
local id=S1.npc[1]c0=profile[c_].cash local q_=S1.call(c_,"buy",id.k,id.p)assert(q_.ok==(c0>=id.p)or not q_.ok)report("MARKET90 rules PASS")
local M_=H.atelier.market assert(M_,"no market on the server")if not M_.at then M_.refresh()end local t0=os.clock()while not(workspace:FindFirstChild("NYDHall_yard")and G.market and#G.estate.halls==#R.dealers)and os.clock()-t0<60 do wait_(.5)end
report("MARKET90 shelf",M_.alone and "own"or "shared","down",M_.failed,"list",#M_.list,"city",#M_.npc)local E_=module("Estate")local d_ for _,d in ipairs(R.dealers)do if d.id=="yard"then d_=d end end local fr=E_.frame(R,d_)
local cash0,owned0,market0=pr.cash,table.clone(pr.owned),pr.life.market pr.life.market=nil pr.cash=500000 pr.owned.treff=true H.economy.add(me,0,"test")onFoot((fr*CFrame.new(-20,4,-30)).Position)live_(2)
do local lab=workspace.NYDHall_yard.Lot1:FindFirstChild("Text",true)local t1=os.clock()while lab.Text:find("СВОБОДНО")and os.clock()-t1<20 do live_(.5)end report("MARKET90 the board filled itself after",os.clock()-t1)end
local text_=workspace.NYDHall_yard.Lot1:FindFirstChild("Text",true).Text report("MARKET90 board",(text_:gsub("\n"," | ")))assert(not text_:find("СВОБОДНО"),"empty board")
t0=os.clock()local lots repeat live_(.5)lots=0 for k in pairs(G.estate.shown)do if k:sub(1,3)=="lot"then lots+=1 end end until lots>=6 or os.clock()-t0>40 report("MARKET90 cars on the stands",lots,"quality",G.quality)assert(lots>=5)
local rp=OverlapParams.new()rp.FilterDescendantsInstances={player.Character}rp.FilterType=Enum.RaycastFilterType.Exclude for _,x in ipairs({-22,22})do for z=-70,-22,2 do for _,o in ipairs(workspace:GetPartBoundsInBox(fr*CFrame.new(x,3.2,z),V(4,5,3),rp))do assert(not(o.CanCollide and o.Size.Y>.5),"way shut by "..o.Name.." "..tostring(fr:PointToObjectSpace(o.Position)))end end end
local shot,pics=shooter()local K=G.market
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])live_(.3)for _,tab in ipairs({"buy","sell","mine"})do assert(K.open(tab),"does not open")live_(1)local g=pg:FindFirstChild("NYDMarket")assert(g and(g:FindFirstChild("Card",true)~=nil)==(#K.rows()>0))if#K.rows()>0 then local o=K.preview()for _=1,20 do if o.car then break end live_(.3)o=K.preview()end assert(o and o.car and o.car.Parent==o.f and#o.car:GetDescendants()>20,"no car in the picture")end
local page=g.Site.Page for _,o in ipairs(page:GetDescendants())do if o:IsA("TextButton")and o.Visible and not o:FindFirstAncestor("List")then local p0,z0=o.AbsolutePosition,o.AbsoluteSize assert(p0.X>=page.AbsolutePosition.X-2 and p0.X+z0.X<=page.AbsolutePosition.X+page.AbsoluteSize.X+2 and p0.Y+z0.Y<=page.AbsolutePosition.Y+page.AbsoluteSize.Y+2,q[1].." "..tab.." out of the page: "..o.Name)for _,u in ipairs(page:GetDescendants())do if u~=o and u:IsA("TextButton")and u.Visible and not u:FindFirstAncestor("List")then local p1,z1=u.AbsolutePosition,u.AbsoluteSize assert(p0.X+z0.X<=p1.X+1 or p1.X+z1.X<=p0.X+1 or p0.Y+z0.Y<=p1.Y+1 or p1.Y+z1.Y<=p0.Y+1,q[1].." "..tab..": "..o.Name.." over "..u.Name)end end end end
shot(q[1].."_market_"..tab)K.close()live_(.1)assert(not pg:FindFirstChild("NYDMarket")and not street.menu)end end
_G.NYDVIEW=Vector2.new(844,390)
for _,q in ipairs({{"Посмотреть",Mk.STANDS},{"Открыть сайт",1}})do onFoot((fr*CFrame.new(q[2]==1 and -19 or -36.6,3.4,q[2]==1 and -18 or -64)).Position)live_(.5)local f,far=press(q[1],nil,14)assert(f,"no prompt "..q[1].." "..tostring(far))f()live_(1)assert(K.on and K.tab=="buy","the prompt does not open the site: "..q[1])K.close()live_(.2)end
assert(K.open("sell","treff"))live_(.8)local function act()assert(pg.NYDMarket:FindFirstChild("Action",true))K.acts.Action()end report("MARKET90 button",pg.NYDMarket:FindFirstChild("Action",true).Text)act()live_(.1)act()live_(1.4)report("MARKET90 after",K.notice,K.tab,"owned",pr.owned.treff,"lines",#(pr.life.market or{}))assert(not pr.owned.treff and#pr.life.market==1 and K.tab=="mine")local mine_=pr.life.market[1].k
act()live_(.1)act()live_(1.4)assert(pr.owned.treff and#pr.life.market==0,"not given back: "..K.notice)K.close()
local offer for _,q in ipairs(M_.npc)do if not pr.owned[q.i]then offer=q break end end assert(offer)c0=pr.cash assert(K.open("buy",offer.k))live_(.8)act()live_(.1)act()live_(1.4)report("MARKET90 bought",offer.i,offer.p,K.notice)assert(pr.owned[offer.i]and pr.cash==c0-offer.p)K.close()
player:SetAttribute("OnFoot",false)me:SetAttribute("OnFoot",false)for i,m in ipairs(Motors)do if m.id=="treff"then index=i end end spawn()local p0=(fr*CFrame.new(Mk.PAD.x,0,Mk.PAD.z)).Position H.atelier.estate.leaveAt=H.atelier.estate.leaveAt me:SetAttribute("NYDOwnDriving","treff")player:SetAttribute("NYDOwnDriving","treff")place({x=p0.X,y=0,z=p0.Z,yaw=math.pi/2})v.speed=0 live_(1)me:SetAttribute("CarPos",p0)
local b_=pg:FindFirstChild("NYDSellHere")report("MARKET90 sell here",b_~=nil,"car",v.x-R.origin,v.z)assert(b_,"no button in the car")K.acts.Sell()live_(1)assert(K.on and K.tab=="sell"and K.pick.sell=="treff")act()live_(.1)act()live_(1.6)report("MARKET90 sold from the car",K.notice,"foot",me:GetAttribute("OnFoot"),"own",pr.owned.treff)
assert(not pr.owned.treff and me:GetAttribute("OnFoot")==true and me:GetAttribute("NYDOwnDriving")==nil)K.close()live_(.5)assert(not pg:FindFirstChild("NYDSellHere"))
M_.call(me,"cancel",pr.life.market[1].k)pr.cash=cash0 pr.owned=owned0 pr.life.market=market0 H.economy.add(me,0,"test")player:SetAttribute("OnFoot",false)frames(4)_G.DUMP=table.concat(pics,"\n")report("MARKET90 PASS")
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
-- 1798693098
