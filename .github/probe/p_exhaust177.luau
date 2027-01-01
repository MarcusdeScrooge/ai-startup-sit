local PART={exhaust177=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Stock","Pools","Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("<1%EXG63qa#Lh[6>@8oYh<V5#ytQ{H|PAZh_CCT#$dYcY1u!Vd&]_^+>r#jc(/_]'NV	KGU@<{*nAm&VN<uRnmg.]|<2IKu:A'Pb:Q*p@4d#+v	[4bZf*K]2TgA9+K,m8,D1AfO %Qtw%q_L.&<~DsnX8,1`td!o%Cro,q9+%EKchJ x4IMyMW;+r4UW+ozXJUXHgM9;RPXjjO zhks/=]!	$E^M2;ykrKZIj%JN-P1lZ/U?aRO#s$/7@SR(xG2?<~Aw0C@dH3;Db?^. DmLd3}ZR`$pf-[R!$s&(&gYT^q~CrQsj/ENJ%!LK&/T[h65N%Qf|B^O?3RH|wENb.a2na%^$&pWYm8p4PGg8$mAaj2,7%+E[d<b#X'')j=6m&nm sHk81310 X6]95^]? v6s5`E	O*	GaF?Mw)(=hM3!#1|<8pj0C%`L6#uyjFQp3mb'fim}F62FS[$-lCPJNA;!m#)'BcZkRY/`(V&vIbYELH9?MSW,<J	6zSo>6*7~LV-um8,b@/dD{@FHD[D-h%	i|@emAYW:G8>woZY,-w#XE3K18u 4q}+LeVD]='?Pes?9ci	^Sia'`]>OHAq1eBq#y}b8()!2(=t52(F!B@X{n	&F(Db.m;Urmy!,;-jh/!*zYZ|r8&d+e:vZU8Pw6!bucLQW$Pr50@ VI[g2`)];M)h:W0ZF`9$);,4SRE:En(yMb(ygrn)!gLdZ%-'<?0nfe ((ttp2C8&@XN!'c8Pa	9K)[FU8N4`<WD7f9fYLK!]ip3c<,iq,>2|L+jngx%0p(PG3v,7W^jCH[$H1>!JjQJ-(Ncj^^JW5zK;Y_/1>k_M~:	2v/-`t*Yw,3(g0wJ{r9j6jS`m	qv`dmM?Z@wb0$d5stjxqRZXkM$!(!ctE2Q2XVMX],EO9VVP9P?`Tr$rSVoiTv2BC[^f,=a$xts3wO_L{Y?}CW`/6?fO8/j}_X'GFOmU5csBH^T]|Cgi`6S6I@7NB PO!b&!j%gCdSWF4GafaR[o)sGXIAS|8N'IyoxI*yH>G^Z7#`^`4&`T.H`B>+UZ-AX<7I{jQZn:{;$~SHTKSY=B#RZjd5>M*=|7&G%:UW4b$gNx:I]B+nE3d0@5`-tAGSdx!`fd(PO1]_Q,}p<4 '?]UVMc JR#eefmH@Y_/;_y0YL2w- Lfy)-9 T0wU;+<Y! P).`I0? t78XQx9[=vaT_sFZ	$%i[_..@kXp.O){5Mrv`3:,e:}'wCE>/]q$]xNFN_~b},$(haKWC!y&|8$QJRAcvFl@X:ogG^_0{cKnCl>~14-6Qu,3+=nRy3ii:BYdaq]n!Q=c/1Dfv#c_6|eh8]>|_,>I!?5]BV=|Fniw?1Bf9sKNV5%on-$2}4:qTe%%I	;0>Es3m4=Wz$?[DU$iZ2*%{lR>SVDf$!'vI&[Z;'[V% Np5jJP2&u,(18/Eh!)MU/BCU-hqB@j,fqYa:Tr%KG`b`oT$,=_nOu+Nu!}0fbwE;6C*KfT&S+SE,,%*Hu-g149 3$V/b'^bD[*re&iWO4_gZp_IvSQn;e#3~7VsJX%cZSYN3@xW6GIu'iX@Vs>N<.E]S%x5^5DbC|C(z br)%HPK`}VV5h0*(F@fB N&~zJ$^:dz^q!!WBq+{Ol]{v`t_<9vjf6 sWfi!~q,</-pn@,1@=e:`,F6_LU@DK]R)_j!&Xe<[MS7:FcS]mtF	`M2^qA^..b'kkLg	&k:0c-!gT5g98t	!bRj%+J}}sdShW3Z2.plZF;96h {xl%^6NN5g{F}%K%L/aEv<j:{I;%l3=Lm]]Ey/8SR8er6w!z,^*#9DwzQKH~_$-s[o?k``+VRqBma6@2U.'U@&$3R`U[c00|7*SmVSOGMsRXWf]<Oqpy7SxOpk/NJ3!~]KI]59u=HoWL=&l5<l@ s;}tRa$#T,MmhD:|C!bO&[4rJ3W2.k!HfoR$7p<[?/g(f+1UH]+!Bf/3$l[,gG,<G;YTeJ(aH)H`N(k;2as#;oZ5KEr0^#DwN&.1HIee4lF7VDr'C'V5	UHrk;GM1_y-;F#P?_ucI%+:_oDnUGLl/y/}1]we^^xXtIaD_s?1Rn.HR[xb9 }EOV`|H&@Z	y(e_^(wP'*W}s[~6BXS]bap08)It/t$}85dE#H*GMT4?gMtWM>?PB%m?]*tte=JKjRF,{/^o6-XOahS2#rw8LsZY4F/XKb7.~+lGm$+X$0>@DD.+S%Q,Q~YH1(t@$*fe^;$QB(>1UNj^wF.ZLr4g/gGy(=CO@&c>[QG`G&Ge5*A}.3qhrR_+$N CUC!0]um.OJj'!8ZzPVZ:wO+:Jus-;rae;Is 7&w	%eR39d.I^g>A1R;`(`e1+U2U3q~UL{G6+1ZDI49}X?z3P^dVBd`qc(u`~l;H`]p]:_gU4uue6-A?'t	k$?)pj+F,@vAcxh)!#Lr5((39&C,7Z]3^kT!&n#b*8S?7=p,~B9PL4E. SPp>F^0DU]Zh#S.5,`(,`7fkJ#d=%}0b]3+*du]=X|h<[y#BJW27O7FMbM5]6N<P&ZDyKC}mG#j.Nths#o;bU@F~?6DuXQ7jdyFs}vP{<8?<:6T1bjX}MJ`WqC?B]8)Y1mvt&X@L/ZK`Qu`0+ByZ9S^PgHk~p'7Bk,P(/_H%|;RiyYx49/{'TzSIggAg$dEY7i4>Zy/+Hry#):+`7^KuQyV~F3%^^IgId*-7Wweo>jD!C2'nG;f2O1s^P2#AkAFHs	YKQ>Slcb UE>5507]ECrk	]m+zpa!z@)hk!>Zu>H_XNM[r&cPkT+' uw(s<rIBO)J+MXq(UnaW^H^gH	i;y`Mz3Ai03WQY]M8hKL?QF^~2xug&Qf,~U7,b)].?_Z=_8	^S? N/Z,@|N#<Y4hh3^5Lf?'YJ|?hT6tupPH;DX]s|Ws@8$;/_ga-dNq;*x)Ck:0`%GiYK'by,@IpI><	5~uM4tvm>K$6v7]:J9vEV)},[1u[xC0 G)d.~&Y(RhjG/3aASR1al0 Dd6!AC	a,&crrJpPI9K	Ez	Dm|rfL	'j'[	M=y<]5@eSnuE/U,3X/_B!@N	6IFJi9&se8Y}B+0';=GRc4e>	9U3]~{#oG1Ti;QF<Y	+371TKB}'4Pf|W74U%26B|0eyc(-.eM$q3Nc,eOKpP Vbn^/o1@$N?N<J'TRL#uV4	G3rn#(9z;'&U)&.S%(jzdWtCh1eK_NneG=g[5L/eGrt.9'TrT.cYH<- *oGWN!{n%WD_p>^5!ChKE]5h)EH@gP8@jNwnZX{KR`r9<yAEn9z(F053Hl6x1g89*;(&1&%{W9[tA*stjoWdxWj>/a+vhX)g}A%&5('! ELKuMo )'fy>9,(rR#NI/>TAu SA+_@2|+6S_iDL?&@d'xJoQt~L8~/3o8'v}RvN5o-4QTR0J9-* .5+H=;;L~&	DW=f[l+>ux-Xl:j|F=]+zy@b1>-SO?C!zt&k!W2$?v]WrdfQCLkj+cRn~SNfb6;PCm*W?hCA?)Kt3++A:W)/3;;-XF9RAm7;(FwP*sxIt%O+-tGRx2C!S,=>Zibh*QbUA//LS`FB'dQ>rJb#bkY!InCNj1a$'^^A<za1)Q1_@k0)j)wB^WtLwI|!3]}!>2!6O%7B<`AP0m46U9	oGG	B>70PS<5/#jH]1D3*q~Ok6/k-Kp]It't~HU/]>246B^a:4,a/;y1x91EaBTC,[VU|6PZ3d}5m}fv =vUvGh'3$k/f O}LD>XvbC8JNj.m{hf	0Fl76%u%&.19+3LfK9Q3fp~%A/qOlL_D-E[U,.N]*<$	136f(q-?[}G7s3mA@BqwKL#Yo5<9HBF8*x;`97k9'0HbJr<vpT:DPTINlcEs:B<>DhW	C:pw~3>![<Ps:7Tj5qd`vp{S.0u9#69Cbq<%P}EdM_p !ht}f54x /G103AS+xHg&w?)@,GXceq:?4zjd^p5-+`8	;Jfc>/5y{NUp@,|!#+~.FT}zEK}GgPr?zVa*l#N!7;=oVVTp/>-YX:%jQ_X9([N-t,;WWS[U[/S|Xi,mP8Q`~=m}Z>ARtKwb?1P%WX/iQy_Z,*iYcryr1S>]`8(KdWS#p..J_SrBQ*wdNUSC|=o7|v?u]_SAEhJ; ]CepBIN^Hm9I'PGn~)|:4U`A<B93$t)gJV>G)`.DjP,2nnNe;9h_i~<UF73SYp(	5}VM5wZK-J~-+AHwy|#hm@7L^qQd9Yr_cd*@1*^y>IXqZ'#vW4<dn-iMBl[|l~Bm =PuOU^%1b@RcJ8xR64$SsY?ON!@v:I7HNG~Fd{hI!arr $!;)CmCZ qey>*K9hIRRm<cJm:u4tkaw&p<->+|bt'_'PrsGKe*:0cE}_Oc>q(EEoGa9pB+vBc>9&! Y<,geH<1c>/X9.J3:1K8ZM?7S7,j1OU(![L=9sBmEZz9lpMq8b5o=?hQ1+YowpIJBWf=Zn$`C5TE:(:6.UBN9a|mX_,TEqr+^;0-/$'2[dCD7r!u7ox@~QipLP82wjTpn>20a~2lq.5x= 9}.N`!JbM$>:rT-8VV>24-1,OW^l^C++R*M,.nbTUG/L[6:GIfh83HyqToRGPx#R{,L1_6&27UjVO`?IWddw}F,~XV%66qD3=i @yp]ERfxQH$@h/Zg4<lENF6	-ES1pe`UBWdEL<U`8d(^hBg+wrQ	Xe(=]|Pk!]wIS99egKdY'UKGxs0MP+)!X3^*(%2W>(waTT{<! -~kT,>0S~rNB/ck4XT9pFu	bA_xkv+5l_L6	~0x;8>p4$@hM}|uq	2A<ytBW[d4)FvX%a< or+wc?,%<kO MbzV-(,j8G']26WY%3 lJan5V.	1.h;IlX2l'tsHpfe~>YI)@~uW	a{PQVClU1H^},jDe;6BK.U-`3 _EDk+XH}1,D?D6ol*w8038`*V hnD)-wmYIfxq^Hz<	&xe<*1SUV=r1S6C=<=$;,/[ n`rEnIQ~jsbpOR]CXEI X>>U%.U12.1CI<SX.QYNX9ov [/?ack]BU?TG!QE$K|%)U+HG(8l+9  I@LG{R]'AQx]+Bz	,/LbHJEW4TO>-kcS}-iyn=NDzsS`]`2X_	AVQx)x$LPHI%FA{wMu(#;)GIj	+Kd]26YPK:'E}R@{M;_T6>0y8502<dWtXED+`($BvVK_h'3P]C0dsy2(<Gu_c:zc2uk0]R9knjdV8.r4~s{;|QHuqV0ESfW[We=	1e.AckdE3||Pb<<-w;3hy/BT+i+t8je(GO3.f(w7q#4G^_A+oF_42)<z=73]E?</6&L+	UT2g9OHX2c3EeK~@)'-P'Fi'z:h,CbIkF1 Yx4,(3YO5{B/J8v<&]lz}vZ2IH0SDS;6==Ip6RvAi>X	-~Pcaa<vVN=9+5e-+k:na)YY~pBm{FjY(hi0H8x4d~,M+[g]h?1C=|p7;.A|NHlG$1gI$;gqD],S*;e1h[~=MJ=>=DS*<cQYm.38 +<N[z~`nDK=fB*tFBMbw]v?L?03(!5afW>TH-@uFe59C{}w$(}#',Zm9!:6-Bn?krUZVt(~QG}!	14^C$^,<&{TFN	&T@_h|JdWwjY>{2WA;)1&fK!:1; -<m [Y-Oo5$H /a>`L9#D6!xA?E^<ukn+!<xIW3ST+Iu.=F0I8_R{W1PBWO+R<he4gk%	,N$SSb)`1/lN>D[:64(~Ne/yL1s$L}ij93nyD@9H$5Eb)T-teY *iUSO!U1-5Y*x=)/ow#)+(99D Ei1HBD$,tv=aIza|`4{{6+m*,?5[fDRx;d0Dp#]@iF?6ex];p[k_#MJ`X|56{`M*LNBqcoQg&Nr,0z)9P#^3yN+4=Q@|/vdjr0fci9'/-@@hS?  5B4>6n HSX;Q)Lx$J/i9Skh$Sy>&A1f93mMDa)50HT!I79xh%d 5s_J3J7puMd=H	Tx7--fB9R{^kW+P7<}+f]C8NAtaR.3)M.`[|!BK<L$E?mBcVmAU8 Ui'Uv/2=$^MG EHgV$e4XKL?Lxy8A#d2YvbPN2+<xr04S]a'o%@5JMdp7,+-TlI_Xaa8&ZG@HTGG$Cma.HnwB0UI^;$KR0mwZ}4}~MtNsCB^`ao$xb4-Qs:=|	)YWKa(}N5A<T8Wmu5OsTe=j'SxVWBS)p?U<?<sxAEgCxO*#kn7ap]srfar)d:x]pj_w[?F	`P4A&a x'% k+.VQc#YJce4g6NpY?Bzv2e$CQR3|Cy1dp{M-CK83WA8'PB;U$UI^>H3jMFnqbWVT#kSpscF8P4>h)Mw=)Rbug9W9G?>.GzQ/%_Y ]#:DUiN@7[_b0*98)L%~4bk'3 x!is8N::	>XQr~G(#1MaIMVpH>EMPo,F:k}+]'qL>AUE?X!XE	X}5QjV?S	mR]HI*I=?!	 &oU+~j8b2S/|'+&BE5v[LEy1hII 5CCN9W:BAXODagIdJ<g}DD&+P7%?P%8,gi0Uf7CS9-1;:$vEAi:.Q%tLU>um>D&4jH:QnB3SC5<y7WT`T?+!8lMHZSL$s4(7Xz'y@_KNT]D4ZrLgAfIa*IAJ/Kc[#et>ND7JVsE,t?dYhFh;9*$3$LL0G{, ts22#XyZly2Ny~mh4Sn|Gcp-;0QXJd%QGKF_0u:8<*:`;E2kg7C=3YuaudGSp94UKI(e.(L(%`|tC+`T.=]T_k${_fR)u5UOmsu')9P+F<U#(~<%=/94m=DWCzGSB*]b5cGMkyh3b-tFth?rZHQ[465G5EZD(>o!'&xum(	_=IcsN4I-(K/vT66FegOP+`p:vaJ :o7$WJ[');ftl<m@G'(br%&XrJ5d5EfNF$1Zx|M5d8020;M(K}av=&TJa+a^.Yg2qFNjlj+A`?!s1VZ?0x@Z1%}A-[i(4]>#7mT=qbSV}[]j]05wh`N2E{*wF05*S%5e9o[9Z?SN>h:eR%ZhM[de'`'b$jL!a:t!+`Yslt51L}IVE^;+,on8AW%v&&GX2!.',Df)}RPe(6FUj8Q'xBjs{Jq1)~jO2??%WqdzFSpPb+9dp(,T]hMhcA!P	H_7zd~TbR|ovogW[3;I=mGK:OM)JvL+[qlp	_#lJU^5-1MkTfnOy9L?U8Id	 V<:2AIs=IJNt`6@9HdLIOI{eb.;Ir	@]K++Q:a<$YgaEL`#.m)jXk58,XxMq9u`!mz$TFV=*J	i'_pLShh96Fsu!+*7{9-4*R6s5Hm/nT,qLix(P93?e7=gt7Msa&x6L(C-&Qa|$J)Qgr*+*Ew gS2m%#T=81d6 (z?S1J|=qt;8cE!do6E>3<%*-T$s	s?x3pIzU4f*et$ @Sy<ng&F;]LkNzK4%U-7J 	<PU<>t]S!?45rOHMHauvt$J;DpR!IC,B;C1|T#]c~C `OLBBq)K=`UP6 32lU24el,,.dux-'k>K;A`CwP6uH]JJ*_$hZbDXF&2=R/CU{J@QdDE&(%5RS]<(${!+!LJLVU3S>zvv|co@{4nHT8E#K91aW!$S@R/rg`_s6KE6`0ri0W=z0s?U9[VK.9(cV7><cH(^f>hB x%Cvu0r,UPB6f~HU]	sob`93Wns_g%pk$B;UL'^#3!@&!X^lYSg6$rBWy%nZTlF%pa1$z1,9!WTe#dJ?E=;	3F`hS1Xm{oA_:&+spo/%*	!eiKYLs44xARnmE@yA6E`gMTsp9,[qK.%)bOi13!.#8?{sfmvE.)B%:56BGzf|+`jVo3M WGDv5YH?64+lX[|7+yto18n7Cr:(<{[HH@^^s}:,KQP@YZ.vU9VHDfh,3pe03(?2oNc<+%+<cSx,N&2gt7EnLh^8L<DK5,-'khGB=/V5{I!%|oO+0DhwK3.<_9_o>Mj(6/5XKD[+ b9%,->QKJJK,L5=r!&Y)|6X^dJ-?huUsE JW6*yW|@_%Z82	;9B9L6i/p5X!d9Z|.~wdQ}BpOuA +.=y	VWO@3J/oRO	F5Nk/0OHME#:/*N{VEV+B_4[uOvkf}h=`1i(?@8<$hkp_Ne1_Q?|#Mf)LEJIZ4#Z8f.apT1q4O_'&+)/@EAUQP|T#GaGYY,iqA'Z_9#Q!WHo0@NSF](5e7TG?p?QNX2BoyOOU5,].O'z[wtX<~i>B10dFS0(L&,5IV/Pvr!-I(`$yeWGhD)rxvkL VK=a+)of'XI?V~NXiae[-&F<Xa[9M)($)u46mr:,|4'>1}L[Dq? :!d(jFT[b<>{{R4^_*uE48ktnlbjSw..KcjDLl[+Wjz$ndhvh#Th+,7	ZWlGJ2NxcQ@#8ZaSXVQD3peDb){*fP5oKMH~pe+]@}G-V=3UESK3ZEx,aQ!#r%ACu12ja`Kuo&_2Zk^>Y4 V:0S,6*SWj<MN1_j!F+.P4U}WGWsgN3XkMU>P`32Ml>SMGTrRA)e8wx4%j$e >&&;YO>BTS0F]cQ#;S>%u*8nLH#*Sk9	3x.(1@8oO69:9=%tZPj=AN{y6;Z6ia9|%/~<8H 	Gq8Odu.40O=Mf~V1sHI'n/gyP rV 7QD+{>/96::',&)uTNP3^|E46R@f7/,LF2_<7EtIh_pq/a]xo78M]F-DSwW'8`mg{Z6	}`8'Qf6I` yf9$ '>'JA`s$bo~nKg4?}#mn*t|]V*w;VicNL'==0uc1J(zq!/3ZLi(d)'6,5P[tTs0C/O,7uu~|jOsv?-#,+B;^ U>W]D!:D.h89)X--LjkqJ=o588$TjpmExMI9~YUO{Q oFVLCdpc=pg/bq*.$wC{5jTj^j:g-eI+R-arUR_0|X'u46*J7h9-;T_;So]7h<d2`[,:EI<TX4$Zm>&XnTbgCdz&lfQO62NNjwB]1uULa4Xp2hfYnt}TEs1M]~PXTV_>&nwVX(Mm-3<vx4W%LT._H=xaz/Jw/u-(Jgh.04%W;3M+~3kXUq|)F)6*+H&9_{	W>-p<71k^qx,Lr2`6{,}Q<eVWzB15R=8,L-JXVM@@Y[4_%wZq8S|j[Mc)*+= ND?S?,EEd*s)d31t?vw8})5]2d/@bEWcJ2k]^0?Li6pw+.z:18_oHeHJ&<.=uS8w#<|R9JBw4@,TjqDgv9-[S4)Je!6!ILo|!A2U^]JP~jHE@wXncO<P/[eyt!eCt|GG`#lonOW{bI=4.Jd_Ir-pXMi-rt+.Gp(M0}JRM<cZeKJdF>gtaCLZ%sTt~GVUAm_PeV!YIe+502O1f/eWXh4){?=~(	?<R}i?T%96M&?YzXmDCHl-H-b^-r7B,OP2]@,4vUb}ryy>Bpw%#C6:,]&Qt1&JcsI!.T5_@+h*(|_g%' U)a<~v:R~YI	.h/0s,wBb2}DY@,UQ^)GeP4]r~Ukf8xZu]|%=,<UGo$A[.}o@7t&.#>2YGudwE%{8=X~2MZ#<U1TD2W]lcD!=364*%(K@Mu8#dXPFcJMon`Hc;yr>XN{S t!q,8.sQ,Ro|^VGllGCoVBv,W!<Ld4%wza[+ZPaSUR.yOLWKj6I'N*G4[aQ0{GIz5)<6SyG	aq^MMWe}sCB:X3W}[v`vsk%fWsW>b4N1OAkn;=t/a3gY]/X(cr6.Z$GXILyl+qQzoGVrLcB;OX!L^rTh}AXbr2uL,<g4Psh$*_zz#Y);2!iJXk!,hr@Eb:Sl9>89F<fC7M7Z=[D|O6`&y]nfm&LY[7aA{(]<#Nl	oOf&DiP^^ASF0FT:{,K=yX](J.As$kS^Z+}QEm+8UO$ldjOb,8]8	}[&?J%5e^l}$F'w04=%?gjF*{}r!A}wxY8o.!? j2_AwzkRoZa8=o8%_*t<OAd'cAnXS'E}pd=6:v+&-76~$ST6G]Cf<+V`Eg$MTvtv?HT|`&BGG#k|gWlc7oAGHgH'!:Q8T6|5Xph#J%8Hc^t5?:YR^zI0f{	~TvH:dU8dsc/T#z=-;+OXP=fZ{L:nR?z@,#:	W>:QR-sj [VryO'~kX$a[.8hNj>TDr~K=27TO>w<rA5F4gL	PW]/<_z>[i'{WY	miM(d5Pf Z;[~46ZRs !	_`P8mT.Nc-p!'I/f9:*)E I46`LTV3Jn4-cfX7+T,QXWeX7~uUG|T*6{l^N;n>Rz{W*ec|@4bA g/w~EY.Q>zyh'pFNbX/NxR+'XC2*OIJ!$J%(W+Of`x2'u^!dENS8z	4cd9.no;n*ic$x[>r@+_ao27Z,g UP.T_qs*Gh+r<YK]r'WzrC8d]EG|@4EMXea`:Y3guJ15)_JX#W#b >]O1-O2TondwS-L23l-bZI'FKpe^.>R?(ztk9db03L5ZsxU-^ Q^P4aC%q;J/V[p?5E>R5 5Ja5i@!WMe:~]B|1e~`H']eX=Z0qZcB!X&07Sy}5JKd4ZYd$09)Tj*Q}UMtIZoQ rc4Kp._Y#(d@3}>'AIE5j+5.+XbF;~D;1GIVgxU(|_0M;oHSmc;L.h (q(VWP	w6%oDb56YrS~kt#de?qf:s(?s}E)%KxaG%.Gu.9Xyym-	k(H)xS-2nwK[(P'j=^Ay4+ZM)m$2A#|)0fUxSw;@Z#P;q-JZ!Yx={hI{nrS0U;7$z(U.7aXQz`d,24=A1>ekkj@}PQ]MipkI)yc-EExIny./cQFr+w*(GrXYSDT]t]KNG'Vk&RTFLjHS`%EC-?tkC'>mZFFJ&:Vb5xYd5vA ;A&4r@1wd455DCEd%i8FtU|>Zn1?/y(f(`eW24%F2eAT^{~c]'E%`$#$yw^ 3+u5.^G?Y=B5:w^RwJ8!}@ST!.'f28h3lg9TDb3B%%;(*oQ0y~30CaB>vU;xgF:$T5x`tDSKY'RG{KFns;xp;P&3	6bc3L]w`Q2;>Z6@:GNq(@]ax^zI'' ;1K{M{* =!A)p.+{{Q=djwONbB;EB3IAP[ k>/eUa*0lc>=w9}kz'XJ>xgx~=[?C_l$H$KQ?Z]uk&|;A[BlogwOqVHW=BhpbF*Nf,#	-L=V1}CZzkFG*JvQ+mLCDo[&TLs ,$]'3|#=>aG5K?)g[8g2z/`d.9]!sAj3iE/ZSe7Ox|1[MC;seR7~rM	o&g!QoR@D*nK;,e!sT'g23B@4F+ TjqU[R([#TK!od~tiR(aE&vO;oUc~06`I?b$uY{$6~J `WF$=.E~s(E^cX/X0.)N]J6PRjS+	xSEQGw|A/*r6O%Wb,BAy//#{`6Z7Ol,Vg?I(vl[Uy>1(OZrzYqyG8+iazT	V5B$09&W- .';2OR95D%D@,0/QB-H8=>6F[hLV'7}OND;z~wEY'Mh9[9eqD1GP?%FWCf[ @&XWH}QqQ}=2<+.EW_:*zVW[PO3J1Mc<,N$bKpcT;^lPYWDFd j{E;{MrvBt::.TizRhpuZS]fslY+BLGkg>!:t[B.ovX7@;J9>_{C0~l	s#aVtOf]u!@i''1<Gd_8O3H=K]dP,)/KOb8f+V=8;X[jO	}S{n1Y'&cSBh~c_*TU)-_$'.qzBqI4-DErdu:fT5)$P!	K`mkhPR#%k5Dx @j||&y+R( *bI4R&smB6we`uQ@C+y|N9^>Ng Ze[3PT.]8O0Z>anr1k(`_/R[WdbiDogffnt?`6AM9*?)a4_9T	VggY2ze,j-q{sVX3`]17KU]pY/Z3Gz;B^L+m+oKH!4:R}e_18Ta{Dv5ZCoVlruf]dfq (T~&	/A49OF5jwuxp61MH&.._NkyZFeLLrg}OolwMjDhcxGE?y+<I*<+swIN#GY_8,>@3	2,*)*TO^OQQ^XVr6{*H7A:	CzctZp3bp}i5WgE_cGc/Z=BYQy.H`xw{?7!YI(Ns1Y(a73Q74=fP!]'VwWkB/.p'OWlU'=A$`.@9}%:p$n#L#Lo:E]_b<+VqI	p]hxEb2Sx(CZW7FfBR+W!x=I`TAOQBG_C|P24qR-La%FUOam;[x~,C[#]	]qXh-djX`sDK:jxTAW.xNM*qHq91''JGTCJjHef;d';9`6_*<BGvG;59}Q3Z66SFL{%c!3wUb*1p9fcT;RRDWQe9~;XE	W8W[Q8Ggi3	z`e>Ns=JtKJNW8:p^]kI`@Z`MAV&^L;/m{Z+[]4fE<G#>t7J+Vd(Y{GS@4].V<2*~IuI?]cR-E1Og;YUcEXb#.Aax[6	d<LBx5]	[2XYq# Avd/g(y`lcHP40Y(Q$,`aajdd0OzA]#5=g-&#-e$q%B~P=bIb/t&CbLmurMyc,)(i^oa]A0DAb%q<[&dg?D6MOC@&&zWLz^.2Q1t0bnK=xaxU#EmMmA%5 ><;EAAI&ubdq68Cg//E0<mz2U;geK-ys<]<YaCH (j|vX.;X@Xc{|MzGfV,l<Yi#AMZlAGP5[$,=<i29(g74vS-d	k/I,j<P3x&'U1nM`019zpN]'v,t~~]Yz$U4`6:? *0'C}%JE^)kcIuLQ	.J,xB#)8YLY*;rOpe'PQ93iI3{|3Un]v./Q{-N15&csaAI/7N<;tfV6ZNHzO;1?&i9Zx$bbiE9h0Bj2#Y3c;t=kVaE9SF2)*=f-B>WJa2fgiCM^d:j|$!	hqi=3;bB8wRgzr12Q1jv6cGfnmd<_g<N?K4=_8Lt%v-VWe=KOqhgmA!S`bWgMgw1t2U4dlYUWL=knPD:RV)7r{Xg)pSM`9x9;HUS5wbF&j[[8Ej^VzR# f.v3aUyc2T5`Qf`/MwV:MHmD7R#^E4!.JP|B2h-|jKy%MY2MO/MGR_t?,E2g]bPPqn80dH	R)`JHfKF,e?VW]8Mxx)#l-^L#RS)[+67wAQ$_T66B9}|]OLuGK%wa EE gVQXEm8-0rf#eYcw;%>.mP@'QAk)'0jIw,1J^9qL` *|,GEz-j;{H/]^g9Q0}d7-USu5d2]H).AKF	U2_kWZ'9Z<yvBIm4@g/P&Bb>ab{>Y`PHS4OQM}r$(vF4E^$a%3qOR#BC>!wIX(}ZuSc^9(FB>=zy&BejOtP	: .irOF	m[Gf$8;X{ULPv8b(%F8ugQOI+2(b<]sX*N=ZnZ|W^Q'*-z59'2,wS~nM3-aHV4qIL)wK*18!6)rEFC Kc,TsL3G+l)sk	'l,3?yl:@2>F_'BrN%c6g;(zn]#3	L8.870l&c]gC7P!.!t]eKIr#$OhzMF~A0Y)9vJ$WC]Ze:!]}z5k43YK	2wQC6x[ekT;;(by`b|ArZJ`OT0KjNdQTLad5D1GQWAW*8xbp20grarG)*{!A9:rE:`6JMeYYn^;RC*8P _]M224,2~bF3_=I@XYMD|#+W/1*XTuZZ9QxgJO2KTDaUk&]5$9	evrOQ@d/g	AM*B;5Qn9bo/WO%[FI+w'M];!,;T48ycnLu8%D!u7!Mi>W-%5]qG9f3rHTi?lB{O^yrPxVW XIUH	VZ|&eSCnbb}G]dk[3(1A j[l,WQM{jQBzw]y%8'Gj3e4Vt[.cOb(TbBTP8Fq0@ ;=T]N[M,77!NHODPBN@7jHs:zP@FlURE8$E%zP	f=~pS!4AQW}.[!/o#^a(KHDSX=wkP$,01.w0D`OW5/1_mIF6Z9.v-La@ L=(j98)-Ty3T?w^:XH36ao?Fop+<s!O@uBwf<28qq^~u,MvT@{+T#$rb;ZQUKw||nRCg+1U*H p55ZxmszTFOQ!cNyg#tLa|E$jGdd_hFe]0%>&<mQW#8fQnZ;[oRD=zgL_3z$gd2 Zdq`x1+FXNaC^'3k.;qIcU%KR%r!aH51{OBe+d@g^MD$YZ&i_,),`[zorb>aGslDFn4>.bD:UA_|/6nFyBG]c-cpvrArI]zU1yd}1S!7X$eS%&)v*%z:g`h%Q' m7x4.2H7.erjlMm;x71(18}m6XGsO ESc'#.+TRxx>?}#=+=SCK8GYmgx/I_Ae%#Z/xlTqaSuE8*)Z/KJ'D~+jE)bI:uQITi7H[wboPN|VR3}_85T>7f3,c	,#SdBN~?VR-@DL#Wne<j.a7{PbJy vfT^.Z!vD.%h@9?TSy}eRE?fnWoQ>5=4lO	Q!'MSc5dUFE~3Mg?-Td2|,;c5!7yP11dcVr`0%/{H,Q>w!Kd:r[F%1pTeT[c-~(b5`4p_qV]@fYF:$|5>lz$XTKA A`u(UG0`:9-T-R^`<DL;,Y =)393(Y{n=UP~%<t4%r mNJaCEI//n7gf|(G{32bT}wf~1t	7Uu?Vt:IJR03&hCTCvBdoBHE	 F.akeSrEs8]ai4<o)bmZ&cP!NZRM0<TwId{e07XlK27PTE?VTxrt1N8?&z5qo	x(}R]yfD/3?s!0Ke9F,8~U`uL'fZ'5%9;J}O%0>jWx3XbjL8BeH	oRn-)VCm8'/_w&/lXf8(lEI!e,%	XNDuf!BMtX-'B.]$XW0&=>qJM[{W:#?@ni4*]FIP(`}Sh_pXi=8sO +!=+gJO>&:OdaMTw%2~Bh*>0-bBKZyv=Yp5Y@&X7ODlYZr'ou?u	4I:K=Pr&Zu}[<~7*|$t ?PU.H.vYS#s7$#5+1?ZDiGfR=Z34`^-+qHW8mR-JJ..DDFNu4NXMnAw_L0r?bm^(q8?.qKkn5)auF5o~NY4?3U-qWT:)_A]W}KyS._ FZgZ8+R QT<HYS(9)&V#;>% 'fv3W'vM,3>Kx_,YAqB	8hc]h6|4@m.w%j88RW`{Fp&'BPcu7;@LKJ$)||YpRuOVk>QUYxUpe}v6INTj.P5@,y#x}(r0;nOic$ELg hx@j3{AN$Xu>hMly*ACFGB&Pa)Wkp:rBu+g4=)N]SBOlaQtlJpc:K-w_^49MNQ#Uj/Tx4Q-SKRAui.T1$mhdE:A~y4*@*/B$aZmyAB!KK*	}`l4u&{]en`5&~85AEv~@c$NvQz`+@d%#{L'aB`:8$7_^Y]<	[U/>$dUAbI8W)5={,+fYxC&Z jx,VZwufX;,|.gvi_'Q,o(^7X66dE#1&3j`4Ie42U_r}+l$#<t,-+C&*HWM:kq6exESYs_ :Jd&scKm(EHe7|<O8u%BW]cRcOQ*ZJ{N2K)!:bUc{%/l-T:BlK5R1`WdH$8z[Kcb%sD#[Olr&D_qvp:	2btET7+6/M9eQ=<EUw5lP%M-!3L,'c?Ga,:^Y.~eWFY:#8OO~N(XA95MlIEN)33-96_F#T95jM[F^9'eoSuYYW!Xbh1,RVKa[z.THHvzT<>$C[Vz,|3'8.BSxxd~l#0O_!2V}B|%)1Th.EC?'6^5)!tCja3~no(FfDD{:=Qfv<=9`W?A$Z-i)y]@&LP%5vTY1gB9GQ[,5n|AH_ ae+X.w*`d`'bPdW(+=q4A=y'WbjS&8q4$q|T E	u-;%=,d:{1$2+?J]82(9g(I)0)Nw2STE?6/R05f_![v}(Zv%LCppdf|P/*NLzxSId	E(^/@3%`	k1-.U	~}2<Fw287X)(r4J62.k6rV6=3Drrkc'	`QG)v	N/lTL(9m`9#L&g6O2H[/5S>$!8D<K^N[m4;	wXFll_']Xa:eif>2/&8tuzbPQAz(`mHhIq_%0DA>Oko*'` F1I9?38UYa	 !cS BwPA7yH~?C$mM71AePm9GI?2G+N*luhPab)M^wVLoT9c96Z6)14!ir-y*#/!eN+!.=)$lA}e/=O>O( e3<.,$	3r]OBqe45!}-@3tv`'5|21mo2v(4HQw7/R<<JbH1V>Gr~6M7h)a2te/<5:Zh<%jq:P?0V5|<0t9k9L]]SRMW],BP!/p;'A /C?;/IXl+)7yxmCG^BnsY.X@!hZ0y/bd06lzT0-mjdkrrs'9&{x[MtC,:xZ#v)zk$)#~m`JL)fC4MH?6 (XN0|>!+NsDX$5N Ua>1)sF,)pe$wx&FFDx|$VhAf#x8/>UjVhpeXm$Xs!J@3DLPiIF&	TZX3Or*j9?j+N$I:dw~GF:3>+L.TOH#/GA9Q,fgtzdlnDtC%x0air,Xw>h6g$-(;2/yDnmg4L|`WX9| &Sm>N+XVBLC$	[%F|OuoJxdVmWq2ZD5NVB&/Az*P#C*cf.r)Qa89caSl#+cX?0!IIN*euh&[KW/L@HEV714/qfQ<WajzIxj# LRZ>B@n0/#ia-@}LeLQ,]P'nh|V-gP7%^$]Po)D|.+y*~	O (3NdX9xKsUbAfKw<b=, NI*K=U4I(TJaIMmG6yM9<kC0zT/N:kH1=HmD2ezP'u(@xMvGyiN,=IEFA!)JA.$_OCydmIba^mMS(?uw8Y^w@o2,A$5>TgNs)%veK |#2R9h1=dfOPSQGs]D>ObiZ2m?9VZ}C$~(p-SWR{PBtI1a|lOZc>t$k?$.qjq_ o@ R-H6*z^Gn*~%22>p)44S8<+W<|GCM6.:?D#n%(2%g#,%#TcA0NY'uhp}3 H4UYh#%Od!c]Z9%/l5BIZI;bz3cN;qE`+zR@!AVE2WU4Z (0yQ!zErbQVOHY$%IDSa?C8zSD.&h3)`B.1+P9fc-m:0>PA_h5YsOaLCcVp*Gdg?mWse|p9SS23-Nzx~_YY]fb%)caw4ZZv*0/7Q$7/G^6leu~fq:aNov	n61w4O;`aYtxka4T	FdMJ6O'U:p	OM:Ve'	>H>l;X|48~DIa/S4t!Z>7Hu|K]qtJ#I,yQ?FNXxC'Z	]'.'`HEu#0	{3iqmWs1@*^'y$tV$4{#0r	0?6?t7Yi)JuE	+sp+Rf@~%tZ3L-Y%m{GdXNSB65U4=qUgf/a^Up?p-P)Phw8NTVTN:Fm-RYjwm	:8h)uc]jg;nXop|_?ErT|VIeR8fhQmv%V/t`lW@EiqBgroAxMsi9VE|/t}~YL}]TL@NC0[T7;iv:R@JM)G3jtV1HD&{G1#/Pg`'R}Tz RI+$pE$Yd_LRh^c-0SL7txu.#EmsDF+1D9>~TuYLeZ`(<W_8&Q|`#(	($!)CN|#V8fw1NTWB%$?5#%!Xf=?]oNV%_R&[?^-8kzSRx.K(i^tE}7sdhJJ<)v`5I<R0~(]Ub ;K|`Pb.(?CJdmcc*p[y&t-eqn2'`/@ekf6kdOs.YcU4)FKbG9V5R%~	O,+KpNA_%8d?O>ma{?9#5ue}chPEZye@1ejH O]VS$xJ_b;pXzBA7wgOdL3K9n<ua=O	yQ`cj]xUvB=+!a]w9EnSvUE2GeN}T,7zV?,QL<M; tgNoU6@*;/cV	#O>R6ecmu6#35&=4WE878at$%-E}t>o`]K5pCdaIOHSfO=S578B9' p$S}KV~0+Uw+.QPo}.QO|LY,;%6XUYH7KZ5{;-(-a	-ac.YR?.E))c&x^Nfj$u~?%<)`7S q?m]f{Nn'!cWI1S'}-26Y|O;T{M;8*)X-81[m4/0l<WP&d}'b+I{F/:^ ec-(pDW@[%3}+i7Y*!]4FLBU2q&`C~a~>Nhq0qf G=L*g6X]1~ZaL'*Vo2ZH0&!Lk49YfmO%f5w[93-X?( 8W<*rN'zmRpfFO*:FQbb<luAbg7!!.BA9P:x s%1MOGs:.QW3q*8T5kuT-Ni|L54)((<Rl$hKf7d`lK5sM.Ii:-1rVd`,_V!0p`LM*[Adl+.:2|$3Du]VY,T)mg@CwKb!l!y@N`MLBP4qP/DpuIBh8{w zRgZe_>d`F12>78`L`_FZ3 18TR1OGtS9,3[]%hZ*(fPh8`Q5|	_Q/6c_c*'^84G4iO.^anD6b,wdC% /=P(C w'@U:]~#e[1 R^hJWuqRa]KtEayyaI ]9}MR]f&_F^8w: wd*O18DPOrR;.DLyV%a=$99>	? x+V+w%Q	4aFF~L4ej6-B3>mD^rXy 	J9}c&/5QBk&tA<i^6s6I5fa|RR1F0{7cR<46(_5V];D	FGW=]7c@*$`Ak&2swS[>.Z[GEX p6V06Gt>kZR0j>Ng_(uh	iiV=6)jC=y*(WT)l?	Y	`4IS XNFc>`5_m +}NF9.CQ G:f17q#Y	>P)ARWt.L{1s58V{KN=@Yq49b^(P]w'-!?l>Z@ky7B}1hRC:t<?clK_#$*9TrMTr.6c9I.t< w?0SezBTO=6=Vc+OYdE^ob)Q?cFg3d0HC*5.ry{7QWC.V+Jra72g wPyh)T@u}JEE	Wuz9jfQ@m6Fw18C4U,9UL(mH[	p652Oe>qTP1&$vR<[!sv?W1*AKl60B.bv3;,p'[RuYs z|2~'g*K2e=lFPUgvm6T0b:,Gqahp%eJqG16=e[YpV'ZlHC	PDEW:j6(s6eT%?Z,qTP3z9^AC^SIlodaMDo6|?JWAuo aTrea<6w%([k3xQ_2MopCtSuM?A:S[!p4ZHqkh!iKOgXe <]]Uh<GO;g[OBB(7k	=l8E8kV.nz;-]Gnw90K7XsVbXq6	GuPGI5N,FyOdTP>ZY_(|$d.=bVf.y(	[L=#jGEUC69,@!2VV>U6(u~2S-?9C8He<4K0bl`cX_bS<nB8@]&]R1>5Vt0,z&'	aZz{|'~r|+d22K2Z.5o	A&,f?geYbg>^_$&8Rh6>-xSDL-F:S0$3H|WZ<CFk9HW}9QOXG#Fd55l(!OAVvGV~z[n+-C>!_0$N[R5~k<(}1Xg%re60b:Y>}c`z6A3?1e{c9`ZVrWQf*UpAxQ.U2H'_/;@q>-D^0Nt[j!'G]Q.r.^d|)JVKwD#[i.NV#8eawh6t+t{(*+OO(Mug] -8Z7(s`qQ7=]{IXK2f)/?npcs	80AO0OEo1M1,=z-G^1d5J/bgdh9*$QRW^/rR&j0qEm!X-EjYL,>nwoDHJr)d[)*2trA#I-Kmo2cq!/{M#<	,_4Jik~|W#`-+#cI=sZ7J)o`j7{oNX_xGg*7}Z=/N(),`l+W	=;kl>.Xt::VmS1o2sKAQDlD-%oDWY(	cNMj5GB*8=A?,'qe'ZX .c9rZLO!E&c8~N[6&D$LgZ#rS+_z)3GV=nTS!cQ$zi'k0{+VMCnbL5l6wEd:p31K%OdRdSLw9T)#v@w=V,#`4!bJyBq@Chf}c7)BR*A|x6NCD%yV(_.!PR1VJS-.Z<s@x_)(lR+l61uZB'AcgayeR1adh?]rTdGX<2f,5bh[e=/H3fAU})|eB v%i^}~6>}=d[/7EH[`_q5<<=uBj.BJ:~UgA $it;S&')zPihpq+`Af/SbIee&@hmWis	W_9mZSyMu;@J6FUy4d')h!G76y@$/M>kar;K1!pN2'GO~)`1FLxgcaO7Z^Cy!=Lo?$A&;RI,e.D9^5[CKN71-byiMS=BkM>}`Ow	oEN^?qnZ)[j4qtZV9{6J7S),8ln!ED2])]GyLP8 ^i%aN3S/&;D?5nMv/~!w:3/f On m80ZJ,k0^4bE6c2`b&T%9)@E2&ZwkY1Az*D!!%YYPA`&V.$C;?*FnXAadS.RM;iA< VibP`S0c3N:3wgexQ;?azQTQ5UN&_n5=3.R^s}'!|YbWyW`|3H,bPWRclNQ.Y#%r</SsO[AOHqx&u?TWReew9<,7eEyYJzP*WP,yA(#o/;KA{Y=!N`|U4VHHltM&Ey@XtkB]dH,)WvlL&L['s/Hp=3z[hS:0QR	?R$23;^aVEc<hf_+``TDNuE&T,E!qk/d;6sE*v		D+][)>wFM+-dpG{DCNpQvFJ*RGc)`plIz./fB7c++I_g]cAsW_M4z^T6w=+3&';>m/`Q-B$fbNwf8}:?MwLZ'YyY<M9.w M	qzyT,*+Fj)?8NVXTo ]6:c)LHI|/I]cg!^XW]2HBw	@TovPgyc3hdWQx93/x/h@`dV@RKV^$N}fTniu%<4<g#L(vBC9ye'mIHTAEZ`F!s| %CCwDr3h!?Nbo/	n>R-:y<ppd[hyecD-;iy<_5+$ VSgr9W	V77d[W>,&5NjR0Q~%#0]b}LC6)?e[^C'pna_#gFRfa o_~^a*Do[5;0NVM6/pW?e)/v@9w4	`Y	!$#zt:'ACp.S(jZ)mGLPSmE `W2Y#2YOD3!XEU=]m17g`[[DOvIEkL$Bb;OD2jC(~OK6kr%MgNCi2q,$RoQUhQMmd]{sQnrR(a}RI	M79v+e,htQ@aX):Z69'|,9l3|ch $B!WBlEp?8ZAI!N`,9KZU{$Sf9PmxG7w.Lp2cH.aJ]I3A}f`gHj5=,DXN/i0g%N ,|1`.|3/C,~y?%rEoKLSzVlbqCKL0gdmQL()o#P!-AG!a@0L=w:V0Wt2d7vpE}w' SJ2jr-%*GAdcHL=*8@L++F9v	$3*sf)Pz^]5//u{(oW^@KG|G[m+8'@?L(!7_='||z;_,9hEc$PxKQjg~!%D4pPWRqH*clHA)Q^&W^O7P!GbGGRJSN=I5Y:2`?f1D)Nqpi[3QnL+0BE(L&kD?N^R8O3Gjz%aJ[DhiM>L@j43S7;8rJPn:eI	ZYQ_M3DFwAHdQpEF5@2kb7fk0Et0{#Ar^ho&=@n0#!Puw~tt7AmNCj=RJ~k=:+cH>)qLy5N:E`aubib?J-7<@	i}sQUocDIWO}v,ewv-`]9vR-93dSK$T:^Sv5-3MazYcs33cHB(n819hsaN*EjPMn:1veMY]WUqh5Iws;/G}[[7C%5Z?})N^:y*3ElrVVP<m!(`!p$[lkKL|+Sb?I.z%DUJED5jhUP.~'>N uAN2GK	7(hS}u?_;:rY1zd#SrEk-VB'vQFX2WkJ=SJ2A97(Odoq~r4D 'Pm/QVK:aI]l`_	:%?8!8kY001l<ljkjOA)@D5Z+2P&oF7z[SLIFI(L_9x6#FSaFJT{,d1(FDB$9S)7blUm|j1+`Btj(O.T3tlp$9O3j0[f|3y8 mb*P+?%Y%	Yr:[b(9z	j|yTu4G co$GFGxRyV2!qDvi+aklFV!OT2t/1;!RMa&u~BN(B>`*`u	X'R~{T*dw'3|QZhWBII20/;f/3+;	edz_)zMRA$#NJ}5	x-A'|[p%`*nx_;}KC|TOM*#-5V-W]TD6<{EnPLxjyHANG0@1>/.8i	TH]`Wa2 `*2GXbCgPOzB]F	z%<^	E?F-bP^0MFMWa[WgDu% 89dtd[+6Nf,iM  L)oAsJO'l)z${DM#I95U8,:$!jG6.5$	nO`h' l+c8(uAPw`UOZ#x+;:wNqI9+Q/%V>G56ZFM74pC}x&|2`vpjhbkJWsiUOA$m	ZL?DHqdYa'1b&NbG?9NMZL	I07{F:GH4/2_m#U2Z/@.]^zoG	MrVM!fi%B&&w,(9Sm^iKu4Qiu[]';FR}RG=B^qMGX+Oe.GE-.21YF<O#.#mQOdJ,huAoB.+3>	[#~~_'7i-(OTOAV u%MZ +R(VilwQTQk@(W/0{yP713<3iN>Y?|y1[F{+2/M#j)v!Ckx T.;xL=42` Q#QA[CmL)i!IY{ }ti|=Y*T`Vb@adQ,3#$]:'JU=Jb4Rz:4*[= 6I*>ubW'x7K/PABN,}Y^<]av#$~ $hko9LQ!9N1'ziopw.~JH%JH6xob9+H^VNr8e9<;<],uNdE?].d+#*Nl]3U=ZbUiag%u;?)L,!]}oOAt!X	pLO/KD ()d|6Tq-UNnik5L+8oc-~>U*R/^9Xd$T 'Rh&J?~miV`nO:gJk$e''.sS!2HPIX,v(&^(2`.n;q,eNK sRsfI*iy>OEcIfB!f5@@xvYz!RdlK_@xWw4ZUG^6 5ZCKP@Ccf;k$8 2wPf//=6Gr#W.`#5hD8bF={q!@D^^h/C[')z1Jh^l$<7M8-K)IMt*Rs$y.-:KRbqkJ{rm2	U1/@/dnN2K^3(ix(rm^<9&,W^0h5JD6,}y]9iy:0,YkA1L{m67/S>6F?^}nhVA^Y	-'4'TI[2WgJST?80?/zAEl;`[I=$5mIAp%Z?bfwRj]T8n1ESFLNw|)&s7kJJN}eEJRcmA&;N?k-Tn#v2=sF'Su#LpbgZd/XeV,Ja!>+55l6+bWOC` IZj#2t,v=`2is*h|G`CVd{V$Iv+&mh-WMp~Ru,9*GMc,RxalT1J_?E!.B8]d>%_Y,UN1-T=RxF5Uz^Iz,r#k~0/`bV#:[pRH:j$xGmE:8lx_I5:>U:gdn(^L#	.%EkjBlLg	Djl.P3S5+d')M4.:dEr2N|ri( cxJ|:)i`sOpTZIN?#0`b!1 j2:q%q62>'=U?8.[V$~Wk'tP}whP$Q@sy|pR`eS.cXP3/8$&[)ErEp&%0g$_aA%4J!vZa>op>:L?.?X[t2+zS(s7>BWwvab		}h6np3Fla8k:{pHs{vL2X)hZ[9Z_h.[<(e`wOnR7ik@1K^G9Jc~hC~vY.AhUHrSsczuVHF9Z8A*.*Pp[<e$Q&oIPXBMW5wFoC5&8*{]2]UJGJ7)Nj>/yPB|Y!(EYFKh.X*6E.+;<Pbpo,&/>,U[]P8Y+al4ETF-T>%gZ2nnfxry3;]IwJsQ*IK@0v~=r&@moDUCE!l6 	0q)y;gkrfiC;w+dvJXz.qBd3Hx%+4t2mlQ~DOh1R1=atPd;/BH^%%_MFxlj/>:*1BDpEXqDElV^TW*n&Pjy5c2zq(GOxTO?stm[.kaGE!z,E 0r&9SSSXZj=<TV$SN=FD1DO>|DHjb36-po2.O S9intI[, E	%u$-k;v+=~37iYVux:q@!N*8m7,m&6$NB;^b#kA,v=P:UV[`|.iA}OK%Mopq,QC(	p; y:m%#WfxOd/nZ)(+AL)qW?5QvecFY),VI6L]!FbUlcy#Nc.p%J0Q#HNLF~OXma]0,vpj^<	 *YHS5[S>NJ=p@8~8XiH	.&lE>5[QSg)k^rU(]@*lj]E8|8SdP140b 'I%QTX8XT/U,bn%wK+(bP,A=/!nE 4(yOc^rd.w:k*sm:Z=&V9x)5.9&Il)D1/0i^Rux(k[lv=1-^$DAB46C*3A}~QJLKBA1:<bcWQ)Poo`{+srK%g&e/stgTX~#+eRWE;a*;$zAp}AR*0g&Up7plQ8|ugtPU;0CTm.b~SP4iGZ]$kcfb4W#B(z8EGes2wM[13='CO-FJO]P%f3BE{W$HyS8s7b*		]9[8P4LkvG(6h7K,Cn;ie,V4223#N{G)#_D8aNJ>Ml5UJ	B 4Ra9b5I`{7y_uQwEd$i_+/H1=}Du<)0s&d?3kwA(9Z27	Jm7J:] z-O0I@IR++O;3sCSK+PHQ&Nw/;tGNY6.3^mn@2>?&De;&[:_4`CGGWqd6q/-OBjdqYB%G7@z2YBzmcdz*-rc`rcg?l<Ki8HaofsRG5QMe#T)zGl*M	!~aB-2qp	-2{*'9I6Q^oljpSFs=xI>>w{.Tg^&S`{o%_ yrw_2z0cGLdKWZcjhCk47}8w<l?9Na=>[d^?UM8IUH])fP~^O8DjSn{,mpPA]{vU}c)VV]t?v&KQ7a7r 7,;?lu_A&mY4!h~h55p+gi8nRO5 _.]y+;'7&j_ke$d;JMek<,O6u80+~)@	zX>[.d9oj<7^G`]G!~X8=6l2wLIT'VRk2o)$N`{%~=B1`B_V#bWLiu[;O@+0tBD~W8JWVQ:#X|,VM9GokTilK/o%fr%yWP1|}^}c$>!oxJa<RWq`f>,tBAp5.9	b~R*2;>=wR'1b5u9?V^%;%C[y1hg:S`;%'B#>	?NS0;_i3:Y%55]yjqJ@/^/N=)7;> UyS;R2r}p#yDstXMnB?3__1b6;RZ5>Dh'&RB:;f{O /`**J-QXDk K:m}S%)$# ZR1cW>,+XsJ@3Woch`%df0ktP#wI|.A`~3)'m}mZ<*qZ?iWq4r4RJkI<uU	Ai_I9GstV+EnmQDP1Wmg:tG@JT_AV+^lo(%UU}0]lU*IWQTf1xjzErX2LeEAI.s6(FR2f`{+gTo/3gbtMAQeZEW;?]c+.fD0a$bOMIR~qh?C1yknun1*Y $_.oVI0H]`#'GUye!:jwI_MP$KsR':Npf@oM	T'|dG-!63s)$'Z	DJcE7e/T$b0kr<N-=XQ+q]^OR 3lKT0)3[jq8c#~!kMKBB6`hz+hs .2 [O6l`=q$/Ws^[d-CtS#O4	gtHf@25n&!]v&|Wy-	fxi<1	 4%]^*S^`@Lr@	Fw4m^>_5C1`cUasO!h<(JkXjWW~adY,_8OVvnRRn;&4Nb,;,6*.E$G}SjJI8/D67K>=5cVHrBV;X81[?(dfJHp51BLPB5gCC	M2x8$MeZJ,/<h.GI]F9o{r,9uz@a~q3(V0WS@m?!kibcR{z;q'::M_5rN7}sXY;z5s{rDSck(,#!qY|J,;<oQ_	o#ab)=aPip O5DQ(<QTXLj]4s_z4?@w6Zr78T@;1{e&*[B}+:Bu`m(Uw# A]FPJMH]3Rx:5^W'p$}tx(H@'nb~dYy3J-QscW	^^CJhct7p&JX<tz;ZhQ.aNb9XmT&rW5KNKjPKRX.46KPcV%E?XER?6v|A1;FMyU!mLl1Mq(q3$Z^HZV{0/OD-A2^13Yn-RxWSxWCoK:`4ZUZH;64eLODn:ab>pIdh56[*@&C28_)k7p~rkL1lPZ!S?AWaEYXW%I69M<fsYB,@RAC;PU0[iZx	{0d4StrR/WO( $pe<Q>7ltD,0:>4`i_YtF=#_i0CLF(KlB~QS#T=NZIks)/(&JFhL631fN:d<?3cvsk/Js!v|P/Z}Wp}[^2$@a{.B&57Wodj!9|/OKp?Ke42<W~ybna-z2u{,o.I>@YZZE*h3	>6ZMZ9c]0}!SGzvN{e%<4,H1W=|/$#a*iAVL|	a+oX8!Ri!j6)]=5pcKo:o*	&b'KG0z1q7{)'BMG#W>k(V'fBwPc#XqkfY80f7DI64e!/:)-_c3bdgcdm4,|!M*=9QoJ;@*B|j?MX28jg@t&zB(rsY	7m'GfqBtVKss9|*`bD]3rzJ20pOzzr}9`}AN=:$&E( Tn%GJc)Rxr!gM_e'rtq`a_T~'M*qh.HeSB|.X=l!R15haHsM?9TJ=)vva~'oR'_*YI-_WYn=SQ 	=A K8F& I{+	=ofMQe5%L!%`yT.!m<:8_y|5HaA=Lf;kz&2u=<<+;f3(]tAd{	L3rP[Zoz`(#hGUde?Foe;>%64ID5-U'^}Ds6eOwwGfJ(n<iiS]k_,FS.bt=lst0x.2|jR.mb`A?A-T<'FL[;Ow@Vg-=bLfOlqb@_tAb7`|5Hk5d:h4mwu+MR&,~7FWD}.RN1;y-AN=:=?$TT6R7[0n^:L^Z!O4ZQkf7kUG1Kbrn?^FM8I-w<3{=iFl,~Uv/Ey~7JF.U$ds;po(C,:#~N! sSx;BxI@mdp54qOBbm,/qnu)JT&|2xU;c'Y^=PZt#Nm'QPQ{_6T';(N/T4XVF~j9Y I:,Q'8j8'`?Sx1$WZV1)EmWn!=3(o/fh [w]Lx8	$S$,fQ>E:#JwY0amPzev0'4L	lo_9.NK]XQb%E{H;S<(bv1FR%:S?f,5l*(jvu-GF:g(T^8q|';>[<qK0A,>Fu-mZ/X9`E.m++,ftFu:%[)Y32sHIsN+t5KifC=Xu)MI y/9,<<Z!;BQ6_OZUp4Y8	'}gpL:1sGVKwR=;#f&]M.aD1a9Oc	!UKg]9U73j'8leY#U@k234uMIbXhq%Y:Z-*aVt@jm~SV;C&=mP?a1_3^?[`<Xp`2gRgO)tE[WQ!Es(C_7'!S/zLcihZV21c<*jMr@	^]}3{'{p=TaV:H6vir5?aaEn6'a$Y1_^Mw:H[|<0s}=SR?}.5W& E	l_mHkTK	&j[qc%$8}d>)?8!cf+<DYdl2x>0?~l@UHGqb^4z,>'R		rV]/3@7?^	.&Xt@5SDE0})C2uk1Y&`f18@54#V(fLPRE*y	iXfT4[:plwmH7H|02X,rFF4z;sv:Ti!/HvcX</[e3St0Lw-{ C$+&0&U5,%,a(Fdb859)nt3~m=[u>cI:%!l*.{b]!'O.aPvIRQK0wO^Ws}Y_F<ikdA*6,|*M]cSamMsXM2'AbIM(-W{_p*3gORq7|a0*&G&C@5yz5T;	Jw]Qf+u03&]xhi~,4}Y%J2G#QP(JeQ..alM4GcJo3^?+<8~1^q:#*WS4GLj(QM=uCj1~1>!Qq_ NsP$53$pyXsflF>aFU<KZz!YJ?:@2*jf(<st}Do`3'0qC.0K<lhNX.C=Px'x){w oeE@gZX;,+X#	5a=Ad8tM]q=Y&ty`Ulq*{@oS1-HJ27Io1Q.&A7.P>x)06?Q-W9pM~1+{6k|?v320VpV Jtl~'SA(	L.qWbrvF/?`j.NAV>.T6Zwfy/T[M]zUPF,m7D)LuGuRbT'GfC48d<A9brNm$EICorR`98e$^2QYVU|8td{9ZY1	H}NZI8q)P6.#V^_@srH$ttgfVzE*/FT{BRg4{h#tqhJm[,:w0VIdt.pm8;$?HV,CV.@3_OoGb:ZZjY%?isGl/L EyQ}]YUHc(^+#b$3& n|0S6N%9XrOLVvP@:wGMd_C|S('t0fS-8EeZ-9ILwwp'.vW3YZ<9Jx5ORG[ri?9N	4!IWYtrrM/m{#(-KNwRYm%}lVFn$?R(#V[eb	 To[O&K*qD@oxj%Yn* [k2vBLaqC8Xdlg(g|2X#Yr65'W>LQ<k`)>O;iI+XS[10Cu}.#(4/?h]<P6B_g:r$)$'-oSp!G~~31-QURr8Z:GmoRFw`4g4NX^=VlLaVo8KZw.qRGIIv{KOg;6H9$/TJu|mmA@4f]D_79.:Ni&9rq$GbVl-	!bWpNW*2n/W10PM.z2L@z.^8aC<$Lok?v7F-E^L8C(~:u0fy3;	kCI88[(z	C#5N&Q0h/mtAX?^}bHLt)RJR!6#s=x)uc*5tI5$A1C;+Lu^yv9g(T4mC1`9'] -X:$]YK%D[1B{,[jBF;J6Q`%&j'6[Es^UeP<6wyC Ls&wI	C;IVDraf7%)N]_*e`]`FfUm2U3M,(im;).**F	,uz;QzRji3$-YOLDqWGw&Su2kSZqm:vbXtu^twxK'0{KX^7[j<el sIz6>?4&-<XGA6-P0jtBC~5|MhEV_ZA;%WR)12V*r09%Fn=0nBN3F<ccaHy e-=kPQhS_3	V6i+Z.*S0A(YBF_GR|W;={fuKUxPB'Q~?Am=AOKqM]ra.]%jU[uw?%S#>9A/f]q%-+9UN5U#-,^$MMw%npGCAYu~[G(6FGMQi4XYiLame2%im7!fuNKbQ{qW.72pNSzJ[@Xfy!aS`Sa>jU)'{i$jRyuI=2&RbxaG<]_I53;<,aav]4=P#{pHN@.CcV)HJie8-U,ca$#qdryZBDI1c_/4^ScX')lTz7l$K~<IkW>:GAg.&x<L8Ddn/]fLeHRr1oB*CRirL7mrb	CKkyu4)VW3<Zs#[D'jdSD9qp3>LK@QBV-SYF<v5X_8jM!=L}EmExEq3JJn[LD;v_*jYzW~GKxcm6S GcFqQRpfYRcQ<O$W+91#)>;} A<B?TfZ_/RS2ZiV*#%HW+1[df'&]gpmT8wJr70y=NZ{Id:[_XoeN!ITXYPD#FyxDeX%Ov-4kBeT2b)p)QJvTDN$qGv`pvR*^Vj9b62!#w6#a7Q8p<ez-L!5cmi[=*!p8t/+(f'd`Kf/o!S%1YaF|<C*AI4o>7qdDA'GCfH8C$6tRMQMA	^]Anta>?13bKDz`~%/EKGClp/k@<mZN<5+H.+Y33c6Q0,K^-6?YhU$:Ln)f1(%cKR345I,CrN^q>XUB[F_G{	O9;V<T!)J6?Y~[R(mR: b/JH;ep~%9I`$(~3*	W3$Go(@)XF4vRNTP>H&NEKPxBF@7:^S6'yNR4r+HI<[84:(~K|&TWF^I+3dMFn@U0]E)EAaNs-u?N>7|J@;};m%l<wcIc[=gS]G9>|9q'B3,DUUvB]_<y~mq/52%OSU1;9%lp*LI6Ir$nuVt$O_MZ'ODQ}5Q0]=p9( DUFG2j0tg0|	X~#te8:*?PmUS><dxEDZrB-sIhNA2B*K9~zF~.C<^B0uE,;7Q8c>7Zc@cT4>Rkm>?<ioFJ&0UireYM+&B	@vpDA7@X:;|wS/DzF7vLet5/i>d=/e9tS6 y,K1I$oD+C6R1XV<Gw0)j0Rc(3$d]h!T/Rkh_7Tq'9d%g3$omg	{.F ;b+%[]:Wi4dVk.{@(7T~J+Q=RHt?o0-~,4TC1OuC'F`}q$q`^@yybdEuSLJ(,	:=Soh[q{ysEl(X<;(RzmzNz)j(Q9AHDO7_E^4vOO,bjQsM+IrG] @;'s	>sF@>1<8+jE`?^RNVKKgv4/W#OX-'(	:P%902pNfs[&Q!>5h2D;~:=.[>)E_~HD9B3#Sn1ZZ#]0O`Hc;]0JHDJ<|QR-rS I%4{Bw{.!bb7C'!~%:7c((Me:Lt@NhiOI(GN:;/#Z#[6~e2IJ+0cCXq0l.@uZ2|Q7I5;>	7=8$CX,G{;4>u@s,~y):%	># =M-&9rD'I6{B}?fx J}>,Ai,ET[EUgT%)RS]PZ[Z4T=<	gE z6r{E4;+/e1&>^}H)cJ+Lm$jTg_sg*/XXi 03)R`sN!+}18ou!2$7<h~l-y$=-%}|FNAKKAzM)mNWNr_^'-F-ryt4t=q5J.p!YH1,rJ0d`rGQYC/<&SN/0?8&=0x]BTzj@9.4Fct@ERyZJj>#)6cUYS!`3[!24?*P32+|pv'GW95M@(@15!_hxj]4CaRh;xX	tW)J,u^MtsC)@Dn}]LMY[prcL@>}mA;}KL4j=*FM,=-;|_dxx	a.1Dc!9?+XKh<.x&N>RGNjr5X&uu-?jN=aR/h#|,GNJ85.ga#5&WC8:^@J}b2F,qJH:6(5ViOA51CCA5[.3,69)6s!xes` OU%.1v<zDmtJ}_Eml-yb+ur{6CHP3^*L$xib9Dyw^=G OCo9f.	pAa;1*1GXJCR[gDxh?=Lq0P*NO.`GFQ8<P}l#>_SfN#{;Vx=st vU8j(;-@M'(V4Sg)OpVgU/,.tZ7)kXa[AA^IoXsYHx(3Be xR|Aq/'a?Ee}a?tZF;T+SU6g M/c@ vGHq0m423?sg|0fZJjD/[jOqZVHxQ=NJLJW9yDMhf]w%;$RG#SJ3%GW)G1j6f+*oj4A6'eL'q'P7_	QL$%6Vfc<A=	s|Qo(Vgq	@D1!?mDXBihw!j]ocopYpUTiGwyKL/oe6	u^GCY2eRCn3.e RS:a(vX2b,Dbz$$:z1X~GQa?(?`~<	dN|e[&M5/(Rr2!IH:>zVCx#p>*'C{,RYWC(2mYZISuNh}Q&#@QL8P(t*}WNOrKk}9bhU|s	~B,h_y{kp#86.%BGfG`>?CeX/aF	]uEzS3)t[~sVb0v2%R2+_I(S2'~Cs]<	J(U#DmF%$d,Wz*m	m0SZV/`86vcYnR*k#639Py%_$%_[FuMGqU;@&z)Ou#1)NZ=>	%ALVdTBh Y#-2s:1nBH)A:y]JR+/x/&L*:9Q1?c5XO~b#-Dh3qKa6P,Pxn4sLD/7rbN(6uOV&wgR8Ndw,zZUfGjYAO3~O6MG6<W9OZ><S26&Em.%r3LO|4A	K[Zl0*E|&:kZM, =?a:Pubz}257Qx!$?gUyNcl+F+##iw(s:0TJB)zajg Brl</!xUyh~>;pP0GWiyF]cF<{u148&mvLAgK}YuAQ^K7gEY['D-wH9_9_dU#3nS'UuB	7qhK 8!6xVQ#d!}%]0A3d8]H`!dSivQLA<jSv,9Q]-B0Oh&ijVtoXn8qn,78I%V,$mI>y;|^^}b8meOIS4#eAu([~d0+t*v,}YECD'@^^a :*(77+$B8MN0Y8Qe=aH_Vz/c'3aZ+`VpSfEt_PE^Zb&>L>}X_2`*v/lz3xq*Q,1d.cAltyTN6@g$sp97Vu}dRPBnS(&Gb{3KU713{LJ/?%MMC/3w<sLVliY%>q p{oKV~>o;;bT{=-z@uU@y}&8H@0TW>)pZ>WzkkO+j9h/.eA71+WR{ H-_wI<_T}j}OIM9xc02$?pI/6!}%M`gzF>4L3Y7av[S}1nG6<NQ!t75l8aa8=)'z_6:R);s^[MT+biL	g|QMZ|?v<58Fcj]y-<s?MKQ9VT{c$MMZv7_X,%H0t$`*%fX L3)IT=`#`5z@P_0%m-xTD7YGoj,Ky<@!oso 	TzDZa>%4-exW(4YM7m)>63}hQc<RCLXZ[i- qcGco0cSdMn56;[Jg+0Pe)OYkF;nIa/;w=RxYJ0<`c,M*qjVzjKB=c^`JO9D^KvRm{Q?;vLV~G:-><nrEFY;&E4@|F)2K7W4r4r^/}Qu{JbN ;(+*EYYaA|5.)*2x^*,w{TcC,B`l[fUPn*TNO,(7CY?+G9[@Qax]=`'{4$H7pCS'0ioJacc.1K*W7-88aD_d=WS}Y##S%Q<Al7h3Pd>VMDw4z>YoJB.55*N1kUbVfo+%tiZFkwiql4xnFZX)1R`Xa>r^W5a]#)W>zxER(s:IC{JAR}T4WIvjqQT0u3!^b+6/&k%zr^g|4K>Ah'&:6d!	+xQzNAIIW2(&3-}%`OfEmPaN	+ _b*P{z~E`LBxE[}X`*Y&`?F#XW+BwEirH:,4~3GN:xBP>_S;@zUn4z&DsR8RxpC	%8vn!o3E{a1%t[%?`X1&-&n0(eLF^Y ;	9T HcSiM*rJDiu5QA)[!/n]WT'2p:2T`b3i(,=)ISwn`Pak{zLgRNjte*[kb+gp2k~`4fY~ ]|Jk@#R|Q,Ez'X]P1@M7%kAukwJs:{rL?UE4z*pV|UBh`**+,_j}aAw[hY,ll#m/aYe=l1$9feVG<0!m&I+AY-ZM]h8<eOZ3+CZ|:Wk>6`(-:ZtdLS:Oo1p>iFWB?:AOV&&Us v2)D1KED{.8c|*KdIf.8k1nx2*gVGnX/rTQvU8OR<v<~4w	_4|)uC	r8#d##HKC2'0*|:@{'|/aSmr68.t'k/?@68GhPg$DJe?(+[Y@}SH-i(GD^8V)(,ao,U~C3,{0@L+I~gP!#Wt7T	2,BF5Z4<0#Iz8b1K-$(;l/,GRY/3afM?J'|.9kMM	1hJM_	49pBNS!=$vG:q|.[W{#5nJojChkCjL6+ce,^%5d	M_.1t8k/p[nP0@`gzcQvcw$;:z9{5fJ`Rhj%xhUrVi!%tY	L[z@s)FXQ'%s J0	(._2YfP6I;6Tl*EJ^2byy$:1]cs~7j0dtD+p]~,iu/0z+<gAhV}4$rNJmIT`%Oc&i*l4)%(Ti:]%.}OMSl;8i:9rnKbMVgnc~A#h$sW4IG!,m}Yd`sb[@:Gasr6WQ,uAEGnJ5tJZp+-`g'RL5@j+]/Z)z(t>G8G29}>yi=WMx4`-cgrXO6DZ$ ucyS:6#{*Momk-q'@c(t^/^>e78u{g<;-Muf3{~7.d*B>v(IkDnFdz3NhaVR4Id,tdY)Nyn}jJWf{B`BJ:QDalq[1BR2A!	A	Z2`Fk+{'XlF~@_Af;]ItZhW!aJ;0_5@pTzy>pk$LK,kV=WW3'ZpF2?-_x)ou*/c.}*/tVC9[GykTS+prF+BWM1kqU||XC$~1qrc9&/t<U>p27MfD&&,.fVR7X#8, %Lbz2Gql0YZ('8+` dI'TS!!O3},r9nz$/u TpOWE=rS,!BK6-)-wnU	4T-Qbdp]TX0Wr_.7]QTV8-yzoB.9)'%3HjO]|ZD}-U|Gn+G|hMTg`JQ*l=EsOR}c#VyX,.MJ'Y|DJkznPP<T0T.G*P'}unTKX(^t;~,d*]_.J{N1k#nedyXCGnR0zCHWpUJXvRWaJrz.?I_eL	`Z6#7&1,K;Z$e3~jGVC'&>VM!3:|6&&>d=~3'&:p]4n<)%(0F5y[)NHfPOiAgitS.bY/XsZ`1<^Q0F,0VEt-!VX~0D/us&>U8.C3jL2=&i_djf!^UP3Jn7bMthre8]%)d;U$ym!V;@{Oe^0~O_jfkPYQx-)ZW AIIvY{Q uNJa(A41ayw2feYbE}19?;WEP]])G!n>BQZbJIQhr]<U>	V7m?SB=:*7-?{fsy^NV;LwV./.Q^O.		C.p>fz0c*lzcO)2O.p9DP+uAmPN9xekB,G5Ph%xP9?&iffh:tnvH=zqSCHb&ZqW u5Imw8U{a7#Y[qiqFBMo,9Fe8^Z1.=Fu}1/O&Zb?t/%Wu=1g?N[EP8>4VYH8}4)8rME:,=)QZ5s;RKh	n.Si0%FhOTyY@m8=k Y7zB;PPTg(*LtIutFxq[5/OA 'uWl@R5e	bA;S7ySNIq[!'W{)RY,N uFWziV7&%&L+dxp6WrZV)#5(h=(`r=c#Ls1&-**MUNL	)hDV|Az@01#H(5CThAR%_+#==Xw^G{NE2GiHTRl 9M(BIKCH12XR17}N%iq<'I WJ;hja*]c^;RpF&X{dh:,/CF6>-JL}	jU&L@Foy9n+]_*>4x	&SG?UK*Q>-8gKv'n8f7kd=@!x@*d~  |f0d8O?TVdn&A5hz,=SFMpMLOt.<{qx0@=S$?qZ*8i.<8oFW2c]nISS&Ra+q!a]x=uN8:?RJBcUEPP1*/.=`]6%!	'%:/J8zdnu`-;u@&+|{>5)qRZ b/#RUOVF2.+DY)QFy+,RMFnC	:AAxT4K.PMRCIl`n5X:-tP*FJBIE5J'?/+5;~+16#leqNJbFpfCz1KuilKw`$eO8DMe9`La,<aiWA-8rq//O38K'ZfS^,`GZ'vpJI`x;ko.A|+J1#_H!S,8OHO:Sd>Me	tRHu6g?1gBQ&|#<OyZRNQQI5}6EU)a5x0R	G?IV~$9{*o3qgo!MO_z[=G`Y8t_:[	& fH;xE<DLN mWja/b}l&//C-MFS%hLaW$h=Y2,+8%RpE1 x`6i%v6{q6*z3E]GWoi9?]Jb9^!@E`eB{75dT(-rk:4BG#4rkW>+S&&%BJQ?Q4Vd=Z	$O@IUrc[c6,3	*?:V.6B%6	MP%:)|3`(r`2*tT!@133#20^N:Q^);`!/<^%[*!)U|!Y_gf,:s@d4.b<4	T.cUCjj!('&9LJ&-@44toC*PeGX@OQJ7oh !9D^5=Wm>e]7u^-i i5g&'w'|ulEHQ*n.x1|d<<rgOF@Vk)]QkPj&yd`kK M;akACdS.Q6KT% v*SBB#-qqPv TWk>%)/mzv?=-6&_chDg*oTq|Nt}Sr_=d,R&xs}43ydaFE4)*Hd3x;8REF}pHdVA{o@4	ag;z+%8V/YJW4;dwd'egI*A1,%tSCYa6Du%2&W!]Pu23dcg^6l_=NB?cU]7oxj+FZ'vJsv.Z)N'G<	cn9.1aW%f</?|B`O~B19/H!1~}%<!:Cb;.,Rj)~ ZJ9^7]Oyq;r<,JV	d}7`Y	-6t7}seilzYt	IO9V_*P$z7yhNBcao'aq'bBQ^>o`2-Gm1eOJ	3s$_'-~vMU$*4?M{T-NrkFyFB]cs=d7gx3)S>m>_H-O FrCjCiF52PdWxu+%*55mJ4mY> Ck[hyS%hd)W2[1+7_ud(HZ5 %}^(1>WTzK/6~=f>	r0e*QFOZOs-o`A/*p.j)?;nMWT*G	EAY('L(hzZA07k`^&[B^Ii2&RWE}&%+8qU+[m^CbloJk	p/$`E~m#c-`>Nk5`r0;z0A}Y@eXh	X+&U4JG0ah#_A-LrTwH)o^F3|PrMozn8<)cSg)Zf;md_rI#=	bT7W<h_RW040gR36$$+<*AUZ%LYi2C!_9Q*c^Lod$03R,#|Hp;HK&26$;DqLB2pn8%ICRAiUldXY%c7^)|`.;?EI8{]:`b~#SYi.!~b[CNJe6;rxgE5AXzyH:)&)6t3VYnPB4Q U!Dvj,	(B:Wa,3l]g2|:/W@#vHrO5$-@t-Uts_(1,;,KQj<_}=Pf F0d-B*G9c`oIiB9Sp1D@X![rs8XU%QfTs^`wana^4`-6VFgg{W0%3KKot&%+3D4f	uc}~DY	[8Pc^/nlocf	,7'u'w@0|a'j-?r+A}@%~w?*@J<J]bMt?5HAFs:(HgFa?F(r Ft`d	^reHQi#buoQ=l'>G:nj_yGrv!A3`U*9<8{sC^dYZ2@m5G8qm*L GsSp*hD6`8/yoO'HEr5w42|nZ&=^w&L5j){-U[np=RZ'D}X[@`(gB8$@8N7$%Yr72x1^Wy1-d#7UMb	.Hi{PxtZ/{XeBuy-2s2SK)m7ZV95V3J]TI	8aBG^6a&&`629NAT(%h?*+GLe6UWd~O,QvY*B?K+9RWu0}1Wjr}:_;8zvRfz}t6A/&c(6i!W@y-L(]}tR>?$?k'MkOcG?h89R@d'0]<fq_L!(i|%r(7L&fx/;KEeB/&Q:i8z<)TWvtyh7Eh ,ST}(R:T@IR.l#yf]W:FP	yyFN1vK`7J4(G3 *0qo+C8/ut67+w[HW=F/?N_#['KJq;$@@Yuh[)E[ NbTmO!E]M)6juR!pL%*5/~1laX'RSfB%Fr5Un=j6{)fB]QG1<FsH!#nHS	c=Dqn=cx<{!#Qj39	2Ozk###lFbAZfyH* Mz8TY<&w;APUd0.>MF^!-fi`W_uzk`QCDT:&/QJiIxL19ZGR:vR]VW$6.*Ee8!O{uav|C0m6<[]]n}y4RM!3ym6)}IjoUN dGo x3?3QTOWeT&#ge4AdVW:pn5@bxnUk.<.{J7Z0O>}NQ5On8'pfiezM1Ho$7^I,-4'2-k:$gsQb])Jlon=dbw2+(13qjGi]8weGOe]1tMj?I44l%&Ncas9p_dH-/4Tji1:0Vda`Mt^S,mPH*$SU28qp[d<k	43qB>/C#1_Gg#H@YnfYc e1xE^<.'i	vs	T~HzIR7cI7_n+&K)<?%h3{h|9Q>*7</olA7xRs#b4&JczwsV.A0qlHWGY#@~m3UL(/87R|8AR$@ N%j7;Q:5~zO I>-~|a{f:<-dU<Fi:,GLAa	4	It3U T~1X1HmAX&#I%k1,n)p}jnkH1=t.q'U)/Z0OQK214Sa>,_g ,9SQe]m0Flb}>2f5PX,9WS;?>P^P@X!p1Qu4@Y.Hv/^->&lkeR~{	sV	SOId;*v=p.^>^EplyoNHXj<KW<l&LUMC%)DuT6:[wchU[)(1@?EGP'J*=9EY-Y8u.M,8)W95(tao==eB*,9Hz<$syM%qWjGD?6L((lMSo9CX) DEKSc2~Q^[F~[e[i ;xn}6KO$LB^%[Bxf2ROg5Of?A_5^AtU(YmY$^0y!IZT?G#xu7U'IbqiT@jdgnF#.ES7sBU5*t`c(6=h%'QTU@QC&GZ#dS6T~6-mlA)WtA~g^Q:z)c@:>M'!wC^d'tn|q'NM^MI8k}KD>Acsd$m:oL8mw9lezN2EM;a%'%1VmJb;[MD4:cjR[K{qKDh!K5#{&ffO+%gJ'D	2	7v229[>8Cv6V84/3YEcz2<W`A&s/[pFQ$	<PGZe3#qnTY0ck2IGM^JB;?^|+#/1RiabMT~?>m8M$H?W$&&=U:B$LC-*O-b-;;+om?.dvV&zMT,0^w+`-Y.ajr&Q*<>QaNLDO#MOSL`~+ei[.1R)`	M,Ub3:a0nM9sP,%d^pnDH[g/8jW0p#8&2t^!lJ7i&U#kmy[Zr	@'G~vYk`Ll;6Bj[C0<V`]SZ'b.!J4nuU8GRb,7S~&cMYv/{k3fCYNL!N-0Ga0VM7Vq(XBrTUClrCmT?a% BztrJz4gs.gXhcsuZ8SLz,I/ 0YG*y4^}U)EHYfP_;|-e=yI%!(; =Iv|/AssQEXcqBpBb']n)?zm|&Tf7i&-5A2	HV/.Q7 gx#9zyu[H-YRUsF8:J;(qzPzE2 DxS'G~< 8VQtYq%yi8}fEQ_t8Rw%_L71gK:YIu7NF=cTCKixxx/R>C#E%E%IEsym3ro4U^k~K8ct^f#7,xf[m_$+.m<x'~;=qR7GkGUpT{]u7!=^{,^WF vU~dw!JmV`='q:-X_tA_2)W>HUsF#AF6XS4R<>hVn f8yuv?|20n,{/3	n5@c(IVP5-|5E{>Y&CtE,8dUg$^,J) Nc=ZTMPW-Eur)qcI~+HE_D:=-^v$}UGZ#F*~1vEXeHI6baa?r1(PJO'b+ ;L;ywRKg$,xu@[=O.kOY`?h8sq@@@4yA<EDXn_70e?3!LbN={Fr5	x	:_EN@Ds'Dm1/Vji'-NQ2 Y|x3$0,m6?Lag2aAgOG62Gq!l%M)=,6[kW!qOE=H)-uEj='HBg]5BOPl}|<mNIO!J5mL!?y,+UM/2=7[EZf8>&'4o<]!jm1}Yt4%ZRHKr[FcF[	nBPbM8uHqQM]N.O_@.!`>R%QEfSTZ.!#@rAVf/ji6lVIbwrbRMX@P=+WW;92EA}<iz7f_|[%D=W@_+HSwT?][X8=1yy?%m7?1[ULvY~;>%&ce2i2H!8@4-$Ib@H!9jc	@?_pS*9xcSg^987mBgofiM&6;P_R=/bT*0~$p8#ykmA/1a0q!H)0A	KauwY}I(V]ho[B/]zRx!$J@kyw1Cw^Uk'_ewBCs{<^iRFww*dvA+d9Lq;MpZQl#D %[i	k3BYcg48Nn/qeeX#3Dq :onS1irI7C03,5>uu~ZVuI07&gDqlQ-$vIU`8]?ev_G?0<j`,^Yif+!b+>O	yr`Q).M:bCj} H@Pf04&L`>b|WlpK(mKUgzPQo)`t 2HL&x'(	]sk99<stK}8/gI;'^pVTM6oU%uGM{1iBy#p4Np%JyvsE{;*^|F{'OPh4r6/#A%.6{r]%qH8b4p:;3/S,f|;YCQK_CJ*>EzJ8`4@o&nf/&M]bf	.msOV~	.}3k4+K)}RzR&)/7SQOFPAA1e_t@55oHV`RZ(UuhWyrN%HiST	&?~EBXF%IhoG)O~^SRs2~B1	kl`C4_>eL?{)ES&VY{N&{^( ,ao)M+Xr:$biV?Zxpb%H2]5a/g0lVK>T1Y{H44kL	qtUV.@	e}xxDTaWQ{si	6G^^/@$dx9)M9uX61ULrq]hhZvG-5]qSCU3'?[HP5XM'f,V7;jk,UO[z^4#]=53VSW~47w?0!]L_b>+S{0!GO_},$bE#&_r|an[}2,;$'!WyXwju;JY}yKO>N2{W>867>$<^+;_8TE]Bi7:esvp9~}v/9aPyyZRW0=bBP/Dh{~=	bk-qdF/R*v:3STT	C1	^Vh#'< ))EiuLO[Tr;CoB0jumT{R&t?3IcPn$<PXrYBj@UhYwM	,r`sOJU4}~m5&_s_I'`m/rTEc)P'#2Uch?1c&I>cXU<.EhQ5JN8Vm7&TBY<i&AF[n?O5YJ^?4'38(jE*z*M6pwTO;98KF9$=	~}O+T=}	}<QW<WeLg)1M2yZKVF250S-|;K1pi~O-8|`6.~^z[bM8jg;MJ@MF.YD*VzYWxmDo1;G KWqE@-MOa-i?%,+,i@AzJ<ci57VLRy$/%*1tLjVg+Xr'r;%?6,M2lZ$6	N1m;;l _H@_e}}F%lGxpDRET1{o!b.vD_	ZFu	1Je MVN#}Ka%IDza_Z,~(`X'EUB*=L9*McS%P_ene{[.SJ:	pG59+,ZwoJFX(!me$W>K.(ZLjTS=:l.@xJOj:SG`;2kg]%I+1P)E_nF=YKd/_^2Kem:[+_hQ?M,mRT,N+0#. r~E97cg[CT7zg:tiL9hGnEk+/6yW3@n?A-x_aGl-b[%,<x#z.ZGvMX,W@F() *03#T4iW$ZFv9P~lL[=2|7	[gD/#:IY^4lOo?(~:x[ra}NBV;LBYSZXJQ4d9~~0I832KJ`JOsxASew9&)[)?_A:)# SH)N@/>55On4G<b#]#*_~G(y;<>AO0b|`M7;=LB-Ba0Y_6<'X,a;@D>yJ >3!]eBDr#gV@NqR8MCI 0jD7LNP8apsON]6k?}wK0))B[Z.=PmPW:k[P9@Cr&mb:$I9JlU/M&.e.:	)kldorfHc/>4^%)1UOk?*T9r~Oa|FtPWm(T	+[JT7-F|w6BB,M`a%5X1&?MYsr<fy&I0m[lKEOHO&Sq5)_0Y8=A`<P1;n2.}sU/dBNdFiB]T8YAAe!,,$XTv?TT$!XA6BV1D]	 @<%uGJ`ybc-1.4h.O;{=C8{IA{9#Gd';JuIC!cT'h-Gl@;<3kgKkBx$6+eLqSrz_Nt$Na:qc%zwX-lsE>#_axIy c)i@GtvON@Z/hPcJ IH]yME./Hx-_=$WrtWPdhPDjiV. A#{L=7 svp z ;2]CT8OF{0<uuz+if{fO	^O%4s}XlOdMR+=r&O>@L|y0vZdl.t1>k.*w4dgWHyva^<`vs)$~3I3*6)G%p;O9~YLm@|4^F:BghQy&mo+4<r#$N#X8dW5S&Gp`+d~dt_2d=!x&Eb-w/P-|Ob@2	_u	Oo)(*NSa@.p]S{-{^MKiV}!h&nEW9in`Ce7:rMHMGd)a(ApIC5$4CQ~u9R(/C{CVqNrOx6]:nFU(j)1?GIfypOR0r`4yWYVY>8OW+?H!}^;a-8)e`gj^fhwW F+Oie`w#;rMSxGb(Ka(0<L>OIE*|e5<j^LBf.?QUIK9G`PGfb2E$)NHgY_hRc'b)4rH$E56%l!Ret/'44BMQ?Pbr	q,VKHuKupc<[7YfE2VCx/A:Rtpo.mIY9^49M?(XGA1}fiIu*I9+:&v84V'8RMN:cBvSVK&<G%fltK[1)`<KXe3^uGv1a?cpelQ}'/B'gu(5d`;cN[K }g?{O1%t$9MF#	L~.Q3)E*s<bd8aP&3&&iF'	[P)#N:6:;m<Lm)~2|):RrTylcR|^w ZI#''iJI6O+[[r')sYk- `ZPFUr~nEEk}:*Y#tFAlAls|4!LuIu]w2>G>|5l=71FV<r#K]z}~y^NXgWeU=t	~wn<aimLEn^rZ%Sl_K.QkmBJ!11S[oW/<DcYIP9.z}hH)&Zf^1b~s#@YxzA1~<}@nG{jq8<hAxsy#P9NeG8?eLddr5kIV^2{D- JDIFmL]F'.QGn^+R)-o<3-nm],XxTJUrL2mE/KQSNH06LkYc <>i(fQZ]/^V?0S@Jg+:_7Dd4c[C}Yif(bow2GGB89N/jxfNa,Rw_	(x?xRMV_v6<1u)b-PMSU&O}LXUG,WRXg5( '@X68UMQ>.u>1LFe5s|&K[tyOtkU#*XS=4u=Z(xPZi]b$WP?tE;U5@Q$#$+-vlio2;kvDBdZ -%O,NeA^Cc*Morz+rbsbp.G3%^.Hm	-XH6E`4mS8d!]$/Ej*ngx.7@[d	HPJ!x=3kx&y2FmAV5Z]mJy*<	Nbe(C:Iuqwj5R~RIjl=+*5<|T^77I*Wj0VFwK28@9'M-fT=~l/tGX>,&j-&*9JG8 Iy/YWI0.>%xU]9XUdQEf?3]NV??cvQ	3,	g:FIU>YfzB|:K7XF2HQlhQ#pPVe]tCOey4::vPNw< l|.#IYA@XWJS(l-L,&pC-	hv(8#XE=O#bU|]T$4	557w':-,g7 ;B8k(z$xU}Yw	cgV@R)aoxUJZ/MjZ,(Pzx&2@a#j=JD+ 	[0	wE):_t6uINe7F)a-MR+KKsz5]96T<>Md9*`LfCYHO7?O:~,PICIP)GPP(kWLf+au2h|NNdgpmM)D4WxIWXT3;U6-TZF^e.ok$Rm>$WcTg~$a;!)x(^=8i;KU{%|}lp#+-k?MV)l)b*Y!s]g>oVsNc*SXht1R6GDcuk+3xm`&%2&*9&Lz-<A6[< =M8G&Yh[_q^x.Wb2m*;p@Ak38(sH*25)pidgRL9{;E&}3!RNpq*@U9uYg$(C}/ Qg;:f!0h:W*:yZYXbU'B 7KQCteb3X#tx)j~JUzobshpHH@I@O>~r.WJ@FGc	(F`>*oW3jYFbqD/g&K*JTCDrmZ?0!=wN-;E| r*xV #W;eY,ci3b&P]G_r0y$GDHF0+<zbX'BHx:b[WF	809N9pIPj/TZ$u7Gw(gXNY<VqJC7 FO[P&TORy71DwN+3=KZU{D8/-5_<v[xy	,5sRaPk)z:	Im`J	)2V#w$:q(}#`~_8tT30n|4U4'&@23dJu&w(LA43joBxc`:+uUOy_U0BIGV(Pi))]yJo9gL03PW+pF>o%C	Qm8>UlcJPd4!QrscIib.WCB0L5Yfyos?_hZEQzk~H'X|*:(;[vmJSDF'PJ8yZJ/l&M<0^q.qZD{C5UX9G(. /Qo+uJD=J@E3E	7zF],kO0bxC%K2JUh&+{lhd%_;{fkM]2Eu>Vlx]QxORJYsfb{DC{^HSZQoeM7N){&0Zd7=B`p2M^U@dy:22)&].=RlE'f<GKr~*F` bu2o)Nx1xCl,PWO-Y2le7a34wuZ?@hkVB QBW `$!r:yK)d!1`lJ9$6-'hW!$1bP>SHe/-.%nN.mTYOE4ClyK(e[N2JqXsy2d,pO+JF[Lk3,Dt$`p#IW!Z<Ou m!aPNUN;U!V1UlO(y7?`u`C+2pA+_I1HA8G9< aUg+[D7HG'v.}%M/R3'/wa=Oy7ahXt_l[Iq5s*zSE6F~IIv[&%TfLv#8&	[p:7M}D}O+-kTs}GjLWg	0tSr_z.D,@5K[?n=	o^6ZU]5ab*Us:%!kks:*SJzWgM$? ]`4O>x.Av2m}~,W8pt`M7`$'z6Gp7rk::Y*_!LwMWB*56DPO4W]`nLBH<lR<Y3 )^^:J 3{pC8UI~`':[|/;g,mj<?g9;X`<[^^r[`AFms/:v./?I$E*obqDRs<xVjv(ufL.$1&e%2^_3tcO>oVq7PA+3	i#vY[Z@~rsdMG'I@fQ _X:7Jl-D3eC	W~I+GZra4H-U]z[WtC+?9IGTwif_?U8N!Bab9V9/qD5w*?>IDMs?i.0izTKA:'vxedthZvkiL^Ghc76J8)Y'VdP&,sT_pe.CB5ska9-!v%OS|>Dq9V#i$XfGtSVIU2*_5a=L('0fJ5-7zRtH)*~G{8I'(G,&gmPEqX[8`BwUGm+AvT<mQ*;K][Zrr2:fXN7/a1# Q.~>9}c9I*~u6;}W,P;IcjZbJ9	L!=5	.s]Jc9g^ED9xZ9YdWEL|W#YWy36X7#%Gb[ud3gZy+!5JNliCR<z[QNXk4g<&;lgL^+tqfaBP+nbLAJn'[Q?b(,E7)tT^xwvbHE'K8Cc<MMhuLOZ,%%o=(5rWVtye7?bi!BVa0,$g.2'L.!FS)Kxn66|/x,:Y?wmCHJKQp7*~5UOa]Wnh6(?gv5b$j.CaN(m6EX;3-	-!S|b?r*.B05Ptk=FSCjoMjEv9s2akCP_r}yevg+/q/T{?COMv|*lbF=8iMsU:~h;gH@G4yxT&u)4<[POGf4W2[]wz7.qVc)	1^A3),#G1pYhq#stBTIj(Q,B=w~(**Atu9{3e@(qE3}dXw.@4|%# (q!FRLe=L2{/%=^1|+9{?1DZ~?s8mqWkFK?q1{$BIW!Da<5`[*yn$mc&D!:1j,6#wKbFfx6|^{EU$l/R)mJzQ 2mLZhL)z`kU$I_Hkc,pYZf 94==N+P%o<moEW	M){ifFUyV]aI>xF8a&705pB-=ndq~[cI[j9K$1+K6Tzk{m@DN:Z(s?`SA	0 [|wPMPky7'^B9JV'^	y>GI!8*gRB[Li	q]@OGq1Ny4	dHQt7S]/O,,CAZ_HfR3@XIrpxf(X$E`)daDagRfR*G/,Tq(apcm5OEH|B^L9 ^Ej+O55YECXbeX&:f8@-=;*$o'cy[3qReTd_l!'T@N>0O]n#RtJD5W/[^_{Q)	A2/t!!T?7o4-a6%#Sa%7&Hg93?J}2 Vmn#l(W,i6Iz~*DT2#v'^=D?MXAu	,=@CZKk[mS@,!w;kdmK/	,DQ0Uu8>r&&Sn+9K <`]Z?g0P5$7Q$$.eMS4^9'kj#m29p`*[qjS --*9h<50:.Ob>CB)jC$w[X>qj'i^N%/*{2wLt8GSRP?H=s	tN''?Xy@+/q(Kl$	Nv~PlM0/V[^Eg>K>(SZUD^1D[~*SNAVQ19H9r Exb2t+;y:)Az.+}%8t{r:cc=?}_kz/O+0<u2EjMD-;^B{C4w,}}E`OkN#OG?yUy6y;NPIAZ{shC{N4?.]blmp+duA-F	2cK2.C +M8`)->J&1>}0ss5bYT6JzHr	8b	J{)C0c0bZ.$HG$Cd^0`B)(ukZo6FP'h4`tzFqh=V8;7l<4/*nfC9	5^Za&]zGc;%2vLui>j.saqWE0`!Zc[I*H'MOrKq/G)?6T1;u`ta-P1uH6(#D%@8D1.`4W:B$RTWy9LkTXM1+{ypK%Vm';L6PF3xo 9(Rg&MO!oi$.Z=|AI1F8Qa_*~;qde X%&JgNPs,;Z4[o+v-GM:_5|?1lHZ%dH4L`DW}%2[R<J4; L`b9,Lq4X]P6mCdMj_cFkyI3xWAe5b4noJ}I	d[MW&hf|}T_VIF ^+!<i/BX7.>Vk[Wz!wq,0V)8M[$,9[E=vRF>jNheYhFl'7mTCo3G[*rw0(C[ {q|q7F5W#?VgA<w%NM+Ge1s2nj#H`7:G>=i d?lJA~;R`21N(+)PD+M>qUj		:EBVrUl~!ha'1X!Q;,q2Xb|r8sd]2w8FPn,cI0P|sd-L<6Q?UYG:Psd{]lH=vsr)	9KyZe|0+a%-@}Ck]PU1cVcO}%1Kv)WL		r}T6uv.!XAFP%5}VE5EHJitUoEFO[4U#>c:(t0yduHHK9'A)rb1mHl58g)6&t}H6ykB	!Uiwq7h)b'['I.qL9r@+J-jPY:^gQ;&UK#W@slL] +3&TKYn7n_4jF|p~J$V@<5o&*Pt~zmWKq5*]>2lHZc|Xs#/$~JvT-nyQ5pq64$,R+%75@iQ|- #XLx*LFD_].[~(P;h4Jm6cf7Rq0n'0(su]o_-9<-!C5u1-/8a=5jrl&ZZ,T]zN|&77~> ;0s*c<B(He15<mFKKLcb{DQ(a*3E53YHP0B97+m)P1OquH:<R`@~lzlKn}wL>ZTf]_v6>JJ#q*N:YMb:$Oa5yFav)r|C]>Wt,NtFUkq0ZUtfRKG_!,.,}}s1!sH8Cfh`RL0UxOQ	mN'l!.-!-?Vw+DHbMz}G^6G7>D0]qnuVElQ,R>i<H`jJuNJ8w6#tR a_W%Zq)tCl1|/Z`r=u-#9h %D;LRo:hvk`.1M@Np!c%uq$a	#}9Xf&D2)kT4:c[[;CQl1+P+M]r%`'RX	{!i=9DVY9A7lOQ!#|Sqez#muN 8 -w8>9{,t]#g0<+nC}clt]o]igaG_qmdDuBk!WdGSPNr/%Xi?*z@l_cHJGN,|vQ%tQ+4P|]BwEpdIc &|8a_FVLdE)Y3t}T~x/ uw^.8CRbn|[,r0}D!%.KA3GmTvx0_-twwm`-4a5$H>0/X|yJy	hmnPc+`|an^UXLir=s;_$<@a$STZPO1s#j~D		Q%%fo-V)R^+G:z0(,.2B.k&E_j 8r?Q45}$@ckTt^lL^[ns,B.lMo.+C'm;s[rWIU>,5qLk7=<q2h.m&+=:T?TdH>;;^>J{=tS,9yCjtbEXx7c%1O][q%:J[2P}^Zd+Av?uI,^EL_)0/Am$jF_;%_1Z-#rjrgKJRAGhx{wH'FHE[P`el,719Fyk7]lZb2FO'3;[Xa<W[Y`bRE#o=$Y9AVg-qr+0+xY7u9K.f.A@?dq'dQWdmMOGs#A)F;Oi[;U[wF`O#j{=`<G99BTV>V	+lsPImauwoW.='m=+1^(x!bSJr^t}]o@aQxAqvaiN!Yv${RO!|l?f;K1sY[KCT2cWH8eHPV)#CmT(}^t#5pnVh>hupiF31)T0U_ea@M$	&<[toGY5y6Hm{m3.&;)%=-GY*%t+O,^Z>Z+$F^_cWx#L8L_Tuf=^X9a#O7+HXDBPJ+9Z|*uze?|Evp$I}..B>o/&+}RSyC)6Lsz	V<.N4z75C5d)Lk3+h^fEQ,UT)C*dl74|7~s[#1)B1~#w,~}/ZC@gb AF O~g/6`JzDA}2/=[*Rf%2S{9aCOgkYo%.Fu-=Q>%-8-T;ndAuJ[o#yt_ca6CM2LBl=FIH.Eb0'J,=Z/ON/@C'EbJ-$7m5:=iD:WWS-}!G*cdrgKe	A}@	HOi}M_E%3O6?X:778m%3BA8MMHj&KWD6IW(EZm[|LTAM(*3vyen88~|/!zs9Pn9(#^5w9%t$eH ,!W2Ua4E2UYE&5$aXL0.N[V>GML4bkIa*CJDrmW<s8.tT@+]Y+[PUZ4MfR3^$N[*%R>	m'1*LoGa+L](yS`Z	-_$xq,%+ SU-fyTG=K8pyXQCZ!>@X1R$nN7byNI00J./~^17C-6WYWru=HBDA%,Yk4!We%>a51~1.AO5+K&UqnA@0W9jfxaqT:4#wh##)D7E-b]5!GiBBD`m*}BV|R_0BFtI9V	Hd$ymE;OK	-HCIU/	n1~.-&niY.)]6]t2J84f|Iw7Hn${Qj]F#sNTU:*d.Y;xnk]Og=0vwI)3RFok>0=5/FV(&#kPN1.XQ6b*UP=V[XL(Dey:PPLe3!T1  x!?ZN${jCo^[B]( @$`9VqlbIL#-~Hxkb@5r8k~vf9HBf@efz^Jo`FIFz?-xjSxtRBdK#t=^iVKKJB9/-4GDTCdTl(#3L5	@2te-zdN`N#=~%++Xkf6-YO#]p	;NC!0FjS)YyLC2$>roIBQ21S%B>`7cN-^^5I|WpkhOa1Vat-962Uq`d]_),we@](KaV#9c8rvD'i/M4I6D'Fl&RGJujcq;X>MxY	bQ-cH7N9t(']b'.>`Oe)t4dP2wIQ](d,G<iPRJv`$dKhAcbp ~D?~~. O,L%/.CD+Y.CS^%<.Mj*c`o=NZl7T9R/`@rejJ=],D_MbYbF*l}h+/@JyH<'_c0Zb],|0^49[n9-tW+Ugd(,/QdSP^|Y<	lW{_fxUqj4NwV~^}7Qyh;wi2T^]h!(+V6a}U$-KSK~D7=1EOktG4D*0=+&3>cE/)R>i:sV{Pm y#x=[ M_Me~AQ(w`.n(7m[^&gf;8;|%)Ey{K8R0FG{%?0uy_+Q'GC0O_=.x`AXdH,,G5+yLV0-hGZ/;irY8Rc&Y$mE!O}s$.K<^K;1j5e[YLS(Tj]>?})E7_a @1Xe]U&o*N9@HIby8A7HEY[+o4:.FM?+yL&^YDO6z 2Kbt=$aZmmlaM^nXFF:2~nn?5JZ#&gjt5S>*.@ qX3IDhrUP_mTGOzy;BH&|UwLe`aX}i	4I[T=!gpL'r_T:x*5O')Y;b!JY:oLX=f] <0o'nVEkC`?]FRaoJL	dc}c1R#`flmJ.5%jkGpjV-sI7c+O70yd6q7^JNcuMqlq3&4'CRCWl$8sL	Q ^p3<@W,[x9	vGSpd$xqC1;<tIJO8RS+/r*m`yF1;U	5h`	bKwoU6ZYl1H?n_rKQV.fuALF@5YfOF~[}R]Z;GgGV6rcn~0y+{.R9C#S990 Fzk_S)XR?1^v#6;7}JdX0}R&e~`#p$XE[Hg__KU%gd}27oBa&=;%Z?JJ`xQ6gGq;s+nkr'uR8 DK+H +l:^q<6w_!R>r%|%sI77MVrqY&#8D F$0y$#gA8jW4PBVIvURb%`BJ,]Jv2N=qW&Gl,,dkl(ZnCRlG%g[1-I*>w]l6tn(u[1uXD_jZRMwF7#z0JItKYY0=3t`0[N:<codNUlD>[ ]`)-rq/oh=sGE-yVfLSGT;szp)bQ~8aU18A'?EGrw/e&qICz@HvQ/ iKU+_=kJer=M*iU7)8J	~@vavF~FyG?a`/qWT/(+L5z6`W<%?e60&!0uWq#:C</5-@K6Q19Stmv0Y^9nF/CZsL:8Q(;e#n[S@,}a}2[0[kif,@c2'y=JI$%Q[ T<7Pn_y%UtQ2.1doVRF)$R}9;x-/HPq3e-3=3kAl]^s<%|{Ijp$}AK.v!M|je;N	/N-s#0B?>t6T(IgF!f?_	0Hn(7z]gIaD}>83s9I^snPN._ [	z0S0f'FBx&'1*?y|1piRUIlMSX@&|HU-#>6lBlSaF5>2OJc]=An4G[k)Y/1PeDPWs9 ~|Myo_NL,o*mi@Tt&w,	j2#A&9UQ7>*J;eJ69TnDBX)J,%!|od,d+WF4e,+$24v(3y|RP 0<QWxW?)t%<Q]xwP@6Km@4f=FLmJU!Y'yxh'.@9><	b!U0^e4U>4#y}?5Rk)Gn #d)%!S2f`T'|5{|sC`'NY1.]'9QU,M5XDucxH@VoGh4b7>W=BXwU5e4)-rz%C#;lwq/-Zls2I@ta[2Vh0ge[S%=Uwd#?gw.iG=t&BX^Ek;S*nlG!|[,5i9,20WOwB37=Br^p}D;}2:LLH=qdt[OgG;Dt$PdC-4os%sw9v2M,v=.wX0dN1,cIU|11<aN;TAmk6-].<z28n	4h4*JHN1Odp/.EW;tiXbn5p<(fmHa*6kaJu{X-|& R$a?8c8%&w9#QiMzRPr,E zkcGgbf#``aJMgx#3wGKc<Rvs*kwvyH7zvHZ'4LqFK1D5b+V^J) ?:q7u@lkAJRhBTK^/]4vZi%uy=2SX$hc}j@nG0sj-[j9>vLURf%Gi,e;&t{z}.	u>&mbdJ  |@^Ym7.eS=LRd',{[7Z=bYvZ_	Jpn	2~KVERCrL$E~)fD_mpmyx0?Za4_*rWq*JP>`:<Gtol@os 2b>rT0gdK?Tn7]<78p_0Pf#^K(#@>=Me@<a860)ATl(135 |PG>%0,':oOsq=Ut6l;TyX{eoSM.{7#m ck^X{jDXAHPCQ`(Ash'I58~sBO1c`{)vAAxGU'(:H9R94	*^C9*j:=wJ	Y}X_Bv	1nJnLBu,f5.h#VImigA( Y9$jAV.vL}FVED6pTv8J)s+,b>Gd-7u/UszHp|NfUPak.!I;#,I]1jSsigc_Qa{1:P90EDor`8G%kqFvgVX{M6'-FFz]oKe|;*m4vP HqY`=AV$}_A{CZk<j'>J8lRP>u:_`&(S4dsVWP;4Kb8n&'0VDDk	>DQ61v(Z'?>11'2Qa J>Sr zP/&	0W_&,=`cEMzac1^&]K)|#[WuYVqG'_-vHS~=KhZ D=Xs5uCzi?Az]r]xxMiK0	e)'u_D30LcR#%5O*C,k~y_v|nJ!Gmqkh9!d8GM2(0{O+$R:17}1M3GT7n7XrY==s(IPy-{]`7:7i0	mKg	*cJuKuV(jFdVS`(3a%ema:Q/Ojk(73$;TU -DQ)O]=L5j6Fq:#Ets;,MZEbWqCI>=i%)~qaL`C0?:]9as]el,2; &8u=z7x,t4#-MDO_Mdtb0#tg]RIKH	d{3$3X$%%[lsI>d d_?ic8	'KD{CC&4/VS.wN0KX2{]m`YR(:RLV7$<=u2F_g,:$dD+%J^h%2B}%jI6^l]^x| :2I`nq<#_bvfweTK+2c]$?1&JatQ;`&C<68>$;5H>=#g#T6l##U:~!TC$go4*M+4z6,Wj-r{JciC	7%o#1)i5{d!3*bAr2)O?SMf(45U2O1Sl);hD	}1gfn7vKyr>+D8GD ~'jT/Gxom$JV@C	(;Un?ZV6Dgt Tg`6Py8#02,r08T76+Nh76{)yH4u8QJkr)hJ ) )1FwO}]<5!$J-0Q<74)8OduLBAv.A]E%`nrTRVBOG*FNKgPY_/lGW3sIQVP3n'A]:e/z:nI+Wn>VKCIrrR9Ft-RZ#YS|Q4c@.X{(o'&W&j)*Yq$By?[>6/E=ZZam:(jv t5$B>	rJ2{UL%)t'0I8*z;DA%g1Cg=I>n8zss]j}i4POW&>'%/hg)h*W$.Oe@>#Uusa9(p@A8KtZ0$_8%'obOY=mQyfJ:	=b~E=d	b#DZK{	W!/k=<pd;W<6PYKVo:FBRR^BZb#Y]PDSG)*As#w<+Ph!u60wv;Zz6P Q&*:+AStVU74,wLQ!leeq&UvlME1%Et 301_NcYF  9vdc1h|n':SbArZ~fAL)zA-$J)0/.<:bhh9)	vFeo.qVoXm&=WklQ(,YE/7;k^&'jo_ED5>-@y$cUUC8[VyVHv)*8IKKP3!U	a>fVgmZ&<s].]93IgIZh`PNY#YJGD&i;!~_s.:!&h4H3K^MO.@GJ9RwYcn!yzl(GO|6hA}8p<bQiL7zU70oK$J7K	VaQ-}TSE>ksvg9K$9<D:	l`'T(PLR+Sdmb+u5c?Z9@fue`HD.97Nk9V}'1!:Dy7n4_&KY-D%]%C.uJlhy+v@1)gxTWg0UL{,NBD/cASWd#,M>D4L/-].w{R'N>u54S@axaq:O`1^4s[T@d=$UXLucD*R!SZNgPJ0Gz!A*D$6Q(8GrK[$KQ38KT=+Y~S$preK.xN4wQ%;Z=D6@#.z	d1[{(.nW'YM}rp4qIFtaW2/CiX/BK]VYQ/Mq-o?qB,!xTHo.Vos=_ '*Hel07ec|{Z$ 0VT/Om/L]oFH7xM-T=?o::XEcb[WZ.LO/Z)LOZOC5o]47,&a>|>'/}G:xjVjM=wr]fGlXgPtR9w~>)hfn KJZu%qa(U3b2=`  q@_VQ;I4|	r@IGQeSX q>A^+Sw[rfQpRtTAz4,s,g>BLZWN?P0,~U^fWvCDA!n.NKG[Z&7*O87vF,~}X.E%,*j7'0'f%p	)m+5{/#X%63`K52&Y01e W359`dJzw4/OP8(%:'3?`81>aq:i=gvF3SF45o)PN`(^YD;J,`6c} |R>eX+p/hiz=m V,:nIr:J:[w8%OpC9*u2|Ic_pFMDHZ86F@BOu'q d{9q7FnS#U^>tsNd#u9(gUQ>GVL#/U~B(TG&}D8Q|%lBQV&c~x*L%>	`	K(~H*;ich-AymC92nc!3mN%?j:4	:W	|<)L4B/#mCKv:]N]FWO0C:f4S}%=XBIN`d3$CpN2TtG	o,QWZ'iFW:X2jOe'9BH~8Vh	rUdqaJ8h;XITo XD;OxLK5?lVR_23PNVVp%$ZsWpMs$3x<b]78A!9*.V*Xqp++{(3Gv2,3x~suCC+>VPI[d#cYAC!eb8NrF(*=`a-4&;OBu@& -QVp@?CF=:gs~PDk-rxdJ!qX+<lefx+LZUcM&+dN0NaqWd	C5TRBdK<n`F<z_<n]mJd_!&<!UJKo'-g'FIoh{N#lL.`;U1Ek*$5$%)q}0eH0`R4Ey0b7MhO	g**ROJ#d.0;Z|;EX<XFt)GJNz'#dv,&S`nT/hMEcl%	eU(d8|l,$|GVMh{Sb8DyEUeQ2tb@??.`gqOLCEBlB[,)7./{RUw;o%A@xX`;	F!h]+}#&uR	d=tJU)-:~y/9r@M]i>)&A]1~COy-@6/hKe		8<Uf7L16bN&0FAij}*::[e.<*fteDbkL*Y*Z)U/7jTh^/_12Z0NZ_n9GR	lfZa)czjH _}>X(SN3$EVk?K/It*OzVTD=<rs?;OT|H81Op:1O_=!'BduS,0iMf(v{btLzx3	@XH-F(	(:&,U@40S)5aRc^DM.~N8vC]'$xcIV]C%ex0!9,C @`/'L(	+'g@FDR>23/[AJgpp=U#6(Xd*:')BQEk^5o0ElEOd-J#<iX33xYDJkMZnP?~tL|2qyDn9mQveR'b#TK_7yr!6*'iuGA->^d:5FI1{[<.mjO=g]f5J_1v[vd%b5`osv+4A><8[,pkK9HNBCbhFop[4JX5IlJDx}&HX^Z:u{aoB fZNbn]u2@q*0:2G5}c|NzHT!B0} Yo	ZJ>(2QL/8kk254!=M(WwAW;/zzgq:3tn+ :)>5^heo%q|SK$.L?bjJ?U}ce6?IVeF$/3:wJ2.a+nWu 93g<VQf6-DD{)jl%rb^AEsH0O#'CO4`.!iCXCYh=:#rEr#].Z1=/E/_Pg57a!}si*oRX9t/T%sdF}j>fR`/n$fnOza#^bF Ep:[uTs)i>ksI'A-w,3_hd3qhOz21& QdY!-52I)zAkdh/?N4:KPQ.-H[$#2LkMVToVs+YSkZm;ST)a]JcJ'g#1dLaxn>;N~sd`q4a6w!~c7k'V4[g{}<*vtyer-ic?/4>o{3W v/5VN()tk@<5`RFX!=vr4)X}f%PN%vq&_**L/O1:&(V8#>SA2()7jEZhHe06/%6h*81jMcK8=rB;8MZ$t@U[)OFId0jgb1Ox9tvH3XsUQ0kL7K~UI u`Yq?G55aLc.LuG5s>PiZ..rIP[$[.S@UREJ~O/iH1yBP[a?Y&YZmX;hg.]Z|B)2+*5D{}B<c	E`ekVHiI;.sF><=-6;:I.GP,4:ev1w]#F:u#Yuw!<7eNf+aDj^/z7JsEC]RjxsOr?5F[0@V.eXjm9<_{V8-eN|J,|_'ss9HBMQ}73d;^J]_R@e#u/sb4MPe4_|VDNS}b#Z+W	S~=pI_Y/W}>ACa:i4p^=@((-FB?4!<wE]U_VcgHW|m[J$J)!y9&R9H<aRTJS>YIrK?s7gzIx;/%lD19VXb!&]As=9af!qZ)O{97d(euG!2kM(BUKqU1Z&DAEnhxJZk:y2P,dfr;%Yy%:#pK!2//hk0?8hC/[}`)Mcf?hrHTJI tR]!hH![pSb4xhgP&4N#YqZTr?,(SVjLG2?siXa-Cf4vG]*5:?KV5MINj0Da=9e,v)>[t+V8C3$t:u:F%t&)0(d?]EU<9Z;EVyS_HJ%[;2 !I!QJCJ1:I=,n8;>2Lc}LPzkA =I,@;v>OV_&8)#(+.m)tFqU>h|:0G;y}2TlrJE!b[9=p9mCd$1M<mVQJoqe%'	b 94|>9_5vzM8qYc@p-%MGAaH)1w!OQCZL_	ADt~dE>P*<98~o[)ykpPf5U*3G[zLg)rU&k9VSE=1&'[;n>IC<=Iqd-@sa5@B*9B'GsDH];%oG%cg<znjR)rW?|G7yaN$Hd8z_|Z2#-	uaw;31{GBKoP|x*2E.<?O[b*T;u~VLc]K6+^U;@}>Tp1In6]H	 N^oeN<bg{sVB,Oq~xdQ6B	&m*r968(Vq]Ke~+l/?bK'c6:Aq^i|s3=7K[!*,hKoXnZ/.'tPVx__8XE25/o8Xcaz`D[AByM$UBJ@$ghbo+0#015,2Vxmr(!<JYN?09VbOLE#)~qnJh:7EKsU#[U7Uj 'DxmTsIM?{V<&JK`jACm}igHz<Ke_UA34W!%#%80FM5hR&Ys2ohR/d=KZ'%^3s2D'2Er7H=	[>I?J~*!d=5uz9{|I38d`2a%Tu(V03gUu1HZh[;!{I>NKOf1*lE/0:'8brX0n2u)&uF9=uyzU*_^:(ktdd#9kK//COd{/RmMz]l5#l*&2U1jBav!)#V2An<)ZhIYX9LdcS90Ct)V/I4f9$Qj(;Y:FHUa[(.k5!]5t5QGec:I :8*m5(,ZepfT5XteCCAI5i-.>N[_}ePy]djA0T>yH/G^i<?Ufo1Bd	q<8y?JvR&:jO9fc0o%Kb^oE+$ 7]w#X3[1Och-HeyVi/A6tPiQ6+*1*[XcHMLX }53si}/W<xbFk3)7LiTV=]kPobYP%^T+q9K)l|sT.[{C|F9w*0g^!m|lYCP9oLyO'g;aE%$8[ZgjFt$]=.^L]Q_4-2P	(&23y^=YRhLjA[&E?dyX*4k.Ab#x>Q	*	-HS,@L(&uqhY;-p`21YGOJzRHStq4MDdEnR6>=[IByE,0md9#ylE$WVL&mf=.oq4j3%{bvN=CSusar-/DNJ(+g,K;Kz{$]*z< 	$3M_PMr_plU[9^e-C.	w.4[uC5s1.&V9a~[$4@wP#<qF(W?MN`hHa~O21$)k)'`^Cc#R@l)<3K?]r'hN|`w->9x8YT868%#Sxpd3Yi]LkOwoz2h{/$b	YdpMTACc-6fPB_T;T8l V1tJ(<$nx8b+Z]km=oYgw9v<{E+j-!>|vjF*h,{^TndA5Y{}7>I-pX. {cB?c,W f5Q~y[Nl1##8TAD),{[d3[+'xm/iN^V>h];hOK>JC0%u-[v~4j)Ahg<>d9U:G[f3G*wUkq,B]t4u^>h9I-7!(C*gWbGz))QnZ&-?H47FKj,JX#cZ&[2~h6$t]JESTgyugoe&h?PT@P?CW	ytY,0I15<{yT]]9&p~GS*q=ULeW[^pN}VL9,6i>D*Z]vg'7@iW-sY!6cQL{?I{9DQ<}afC!@X;F37rb2kGxmo]}dc)ZK3TZ~p$4)@i{R?ET_/>s2(N7 )&Q[]K3=#0<X;s)bpM+U<V/;@j'|g`d=9g]6YG+vwZV)5tBg/}!=9j-p	[%~>rR)+8a[)<EDqIE@wC!4aS`skKNj+6BnOgeKjbK8d1Iq3R$dZ@*z`9RKGuKwkq>|_J`%R*FL(6v<NB^$25G_}@ppt85`d0h-gON@[:HC;]NfO2'(Yt;9VI>/$[q_tj=kgMO+:Hmjd=oM1 3%0R4oEu*f@mp{7J:bj>d8iohT5	ua9j!FPkJiid;Bjt%6c;_kn8~MJ%`cR^4`2smbyZCF9{/C)iAD-,2$]aT|ya!z6ot/&F@C@D'iz*[4;1&N?:{fBL<7@oZb5#h_MAFu,};4?wk;{81Se)aOw$[o2P[2v^r{A.k25nr.O]iTp	cp^$[OKSFh1A>t~WJn$cU}_=_q2M!/b{]dQe',VHuu0dDHU.W3iSujo4TiL}#Re>HDR,pFfqiu}qvR5o*.8foPNjgW97$36c:)f^D!c8zAM*6$'tQer#{8KSu#F&& vtv=C9n-tCR|SPuLIz '@C6=p4E+h)q#Z0z#Zj%FKTrr<$?-.(?V^	$uO-T;.%[~bk u U0 6HY:dd?iU+XH?6pBS):ClEoE(7$|3,Y7	-F3+a>G2Q@2Kd,5qbn`<!iebWxJ_1-f{stA=L'4DYx7vF[`DZ),/ cz8/8G=H`FSJ]_!8gwkD;*SM)>S1/)+(n4k:$563@{O217kL&2P<qCL$p(-`j,~y$L`'b!}m@|#RX4%ukU1VWiB>kw,U	K]fAZO3a8BMm)$WB~M%:J;C-:d~ZBF|>*zOW(JmUOXE%_-5d(!o3 E0E6>.DX*_O<u	GUIjI	_e<6Y5cN>!!.os>/K{	s_R(p$'0<N>0/E4^ZDLB u;Pk0Nw|F G1>p:|UC<ZdF';VyML]%-<_XO*:n6`	iW#*YT^X7PNCL'_@><#j[zYU?IJ!	lYqe({ioSvV<e?!i~xkbLg;:zq|+Eh3f`kfq)7ke~}WA}sQK*!F?97>*Lct9Vo@*6AzgY9h0l.CbCOWDv_GGV,<_<G7?4j>7Bf$GT0 v{/rVNUkKjc&mM]GK?Tu[P`@cl*mUTjx2Re	`eb%'hqiEqC2UB@8*Ib6l#qYoF&knVMAx|P4yK9|%c:lRz-6E/EZrBW'@[g%ibw7QxlAbQ@YL(UV'HX) bs_$/J>Yc1Ql8SvSJBu.1([: ~,JN	0}n*Ck/$XKQ&$d*@Xf_-Q?Xw.mLR7VSbOQwrDx)u2l)c6;	IwH})Yh`%(.7Y'|2ya&0DXq#x!*8c+;B~aAhy>zQ_t]XiF~Ch>z,C0Y-n+ds AX01{LQ^Z!ro^H#Tw],i	psOjYP1LVQWElH)ViSeAzV[X:_JE(Oc#jd_)t6GO%mqYjte_P-G:s&@!Ykb~S=]8raK{ZD	%F#~Q~t3|MG1lK$K| S+f$B7aZGk'/{dt9us;bJ)nwK|k;EDEXspOV='):	T.Liq*AfP&I6D$1.=WkT4iL0~HESg:&= Wgsk}P-'ND!nS(oCO(5s0T:?a7c'GRCzM%@/W], N!^e[OzD6Xd(3yP,MPVF'cl&z MP4C	Nzc~S}mx;F-wSWBQoL/x^l-BW?c|9/;jb 2q@UF}]4a%c{<stSwD[:kY<=/r>S>@=$M4G-I~2B!8miDA!ofe^^MU2/OxP?</0vjs!J5SX~ors-6)xVY2GB0.{:i0zJ9g#n9W|r$	uV#3L{fd90>YI.YTXUKKm?/oHvHxxvmv*cb$uwZT.C1sV1;L/V<1rYl8)cBasG>$9dA7?f KQ>_P=wS]jx$[F<i:PS)NIG/K	71HR|k`OoaX=:XxtY!PWuFPuW4B*m/MJ0Gk#RAP}M'$8Jc |C)ax!~$>9Xq`4s/)h4tM>d&MARIq39W,vS|idDgtn*iwQ4q<`h*gDw!-u/TssX^M[K4Vo<#a/HGgoZ;uB4E^!e5ypU~Hfd3D18uAk4n1RkS9lIZ=n4(Ow$9iQKo+f1Dsn3GB5Vr<rU;cML|k$[XkL^'reo,~b%wOjo_HiPVHwp/XiY]~t{$'&Io+zJ2/$Gyhw51A8Y>XXc/~	<`E~_B;sY`0YMr#,Cg#1~bI)Hw1-X	 I~:mzTb-o##CNeyC(T,,rEkS;wVo+de/-5zA*H<v)Hfw_*v2f07h}][&9Z=Id+Ce_JkM^950~WBLn9#Rq?og]y(_}]MZ<7Q RHGP^?QRP]Ysbj[^sgw)]||# nAoBQ`;&]J7kA9>CBI44-wiAeV(IzQMv2P'aIa%!dvMQUBG4~O6uCK=6~=*<@ hiQ1aye=hgR[|c3S?Coo!<sTH,aT9[d2HW/QhQ2:JM[{Vka)E2]v@-!6=Z^'-&Ipspm$7,Z2YT!;^HzN|j URzQ}a&y>6Q<%!A)d)	7O[E!:FmAAOq-~s.LZ$#5D.9<4!r7qI|2ir5$S#&4RF8Km9@R$1FZdm3*++O|Ou3xD4g<<)7'Gz6lXy<~1dM)@<GKb_Ll{~jv5l+M>Me;M]Q?4U~%<-.YHH-AD~h2$?fnz0'	fuGPQg)c/A	,[Nn*UVkbv=#<YX]ghUArh0_]Hz^6/]=B@4z]y2N8Gjvj}0'FrY%~$#lSh;(f.dNyen){_nYcv*~Ma`L#'PRVC}1?1%*:rl@&^3KAH1Ly1a<FX	WNN$Kv,&3S=X}kqC(3Z6U0T6hCK7L$GyaKx1MXoI!];f1?>VaG>4/IV.4'o*=1IA=I|ENQS}L+aT0l8_7F_%	E ,3^,QN5l!AclV8Sn^>Mr@JPT'%S_N.P&Y4k[f5='Y;vQIa+3y/gh!#o.1x8$p?g-JFW	Ma1tTmvwWjpoRb.M}HZ=tcgs<[am&}(/n+/-=^Bu	(({L,+E!1zAdcI!`?97_1akfm[=eg%Q>T)P!s+DvR/]].j^0W#vG*c>	T3X=Vz;3PyFa@KNxx51|uu?0[{cR48+RRzq*aKx6rEa0Q%y@l8 Aqh2MOY|cB5(W#EJ4Q,JL]65GoL7zN%8aDm)={s|QJ4!B/!ZkY#@BS]k[7XbXU424)Ee!_kV>:[iHg?u,,#K_dal@+IRc6dfu1z,rz*	1oL3!$-UhVl,Xyy`=d*7-C&~PL*84iXFtZD3=IS^x?X4d#%h0JC8prOu.0aG'&Uo	|jK>I,=KAI)/3/	CW3..DL/lOV.,{qfz*PC3X2tiWdki:X&=e}]@b;hl,6WKxn*OB~O`wAo*)5g*P_bg>d] '?(v)?<.^uLFzOvjW,jt*C<BLKDXc*M>0.j'~>VBkGz_7a/p<f?+I}. &oZD!,[*n}FH<K=&! bN.]OPqY=B	8A'?<l%	#}H7UZ}cDP(uWToI)ZQpa1=# A=0dqMxYM|D++vI	riRJvR0;@KqL_bs(/q0%Max>-SGZg,)E.[TCy_r*)HHdpvGGu&+O2cT`Jm*d;Fct=rPAT}${;#BKhRJN0[Qd/^>IK<^<*.RB Q0WZKe(mNbxbtl)X$;<tC}DLU~B5du#]O&muf[@wON+E0kiL	>5N=[{d4)B+G!h&sAiRwbmk~eTulh+xT)37n2NIs/U/&U+MBxO <hn!-@STe#nnj,Zo~cfXeEQC__T]cirM6VxK@@;e'3!jysL7ipA$G+(B']<wVw#DueG+@Ow/}(zSl9,LU`GacxA+;KNLe+BW	L:;3	X[%S,Gdbb<V!I^(ALP7vdt>MP*mOvrU:G?Lt%X'fp 4m^_-*^bzxQs>.'Hf2v@MhDZw2]4t&px/|Nc@9s2U[M|+~F#cco@]_RMEmd:3a')1X:h.[LWvy|4+'2~%O3u1*+KI<eP&|V#'L3!FnK_RY)9	>j0fxX0S?>P3/WZ+|[+?7k%B~WZ8I{&T) Z0:G{V#{C#%1c,oml/dC`=/U^L)SRDv{,'yo41`92.pyqpV9/, db`*MbJm2g.g;UdE2yR^Qb?&`HKn58-4lz*@+#(g+@9#Kb]mSCLm=%-pz@k;MIc8op,4U0Z':fzj@l)}k~||/Exw*ZW.jdfU6.	| J{.GS,2!4A5U:I#?l(I9a&.fy10'pJ	O.<t)En|BtXx-Tj= 'ddU!DwR^QCR^BwZ]sQqzxYy~&qG%Pt Z)C;lMk4_b}#nb$ufbsQU*TN9Xea51DfV+4EL7g^/mkD&_NE95yL:_U@WTY5^b4IF_/8UM`K8MouTdbtGe&WGDv8nOY'6]K	.8)gT28_=;fC^:JqUOLC7+@p4ink$A<GV|o2X1K9z|*$)9krbLwFC&i$tW4&|&ne:3j	*G{Iui^qM`[f0IS:I`q>a4cV}`lsi&rl42k1*%KmD^(.0j7hFA#TWyuwiYxt4VP^^F-	+={2kq&m3Al-bM_XJKT*}ZZwdrV:Q+Db4ZW,q{J~3VIh8V4#TTXrzJ^LV|~`$BR	a7>@Rd^tPAB>_NTP2Z2AfKv2;3`E{~)L <T,MyXhUm;UV`QR=KDLxU*bx3Hz-Mvz=-[MN5J}r$]MevX=_bO3sd LU*'-(,>sxI={lAcqZq$?HNoGYU_N!~eLVV)as8/g+J<W5a!J4;f8`^7;*YzUfn#$Y&5!srD$&SS[8Y9H8icV <Id=H,Wm.qRf*X3>Dll)n<T2B+4<>)}!dNrGCl7ReSX[%L=[l=RFgz =sDny,T6a/;aCDR>:E NJ;kYC3u<yO,<	V*oM/Sn)t9GXTi}k,[S(KH2]Hd_3sRX_(&a(5;R9M),@LtG	;:~L+vkW=2b{YV8	@4u|aw8ET._!(+Cs?Ln;bDC.}z:{b5<hW-O:CJ|8AbOVc*&}fYJq:DwS!//DUrdD:%KN=e	+qV?^5Y</ua/-]e+tRQ{~in8DkLsQMm)E]I+as?<1!ea`Nz`YEOS9rgI:sa7!	Jfh=F716T0%&-ujom,MD!^MkC:_~ <2<}^?o>-,v%KP]$_1_NHHP8AUj=$`4S(F	HArRK+=D(O<:qw}S.O8_h7_o^@~cZ^8z%>QZ==;j{`v*0%zN#JV00;FHge=I+Xp#F.`k.qOZ`8NRr2^aOC*_[{Z	WgtWMETCQRy5Oc[RtmP;99{m7`H~.i+<0U|:T7S%f8PVr$_x=ahkb[!}Z]E3Q.uo@ITv-0%$O$vZA*N+C./Kjkv{UZN@_O:YtdLR40ldk&#Q0+?vH)-tbp.f%Pf]?}e.]O$N=HN.?@f&`,uqX?RBsW@RVPQ!Pkps[1 7R^J_y}B)WP!f5N@Gv8m%;na~fN W%>#_CqX{ =RhNYR{5)@F[d0JV	1>CV%X)Vw0&V^Rdo^e'>pV@j$(NBU$<Drh7b=VQ6a%nG5XF1Ma`LxjR|Z8)/IVJ-p#@0Ew<'e`-OFld,EO2?Y~%b',`WC-f* $0;kzU:L5y%><0,YA!mKB6>17HkUO=> }j> d1ZK3e_)}L^q,;a Z}$dV(W/a3dG`PA.ltnP6wS~6m_H,lP6*E f2(]4J7VeP!(:T%0,Ha+4+Ob>s-3RO>hqO5[>>A08qr4]lA!D6yAT::) =~;N*@WQRIe#n^X1mbKvHM&$0Z9]My/|H2a(WOmXt&%P.	_T-Bvb4GS=RQV.e{zR,!;;gUQZdi@W,HEFsx/rZCv/a-SEg-B,h$^W!OV715RQ&?ga6%9Wm+K9-':hHG6Ql2x0q=jnY`-Cci7Bo0MG*W!fJJHrCSZbH'91UBS*=aat==64zR `*Ty)	Rk6l6dxTD-:gqn>l|8I5 e6clp@Of4rtx]A'-c)A0 yRRM$t_)c_/U	=e|Wi(	|3dM5YE@'|:LEgtD<cuTrNv5p96,M;_Qub_M`I~]Bc	~F@7q7q'.2->g5BJ=fCR3+yt8H7-rh&8f{],$`RVT:r*Ud`P2dF-,E6o5qg,^mW]KQ5%S_+Ghya]4b~@u*djPP*=.h6k41R*W.mhua9+NI=esbg{ppl'|,h|zX|g]9U_[	 CRQSf$4|*Q	oJ'qX_5LcY^w!Rhdws1OU4C@ut&a/jFk7)y*nH54}Tb5O)'O)S _H}1jb	aq_m1@J@_YP/TD-'2PIQMZ5`c1<T_3xQ4F@A}0>f?GoR3PVXTl9X#7@[|Zx7{(LO#5V_Tg V7A*a'XO$bp%B8n_F*b`U%&Lq4nW/dXGpjDICHU&ELJCGQ*@jg-6]?1eD2/q]BwPW,io9'u)NN3Pib{@2x}<ErLXR_ ?|w=9I'VcxaUqcnmY.o4'e}Og~LalF}0N.7sORC,G[t;6,2t5mJ?s6jN<rYbz_0N`cJ)loO~1Kh@::IS7li@/qw]370e9U_Vac`[*TAb&5X)b|v?<['	:Y&F//./=+6D^X5#52CB9']v)02h# */7%pz9Rbd){P[)#uW5 wi;Ge]VIYp]AU2Mhe4MX]1%c$GbYmHATc:OhXo)-`pj{%5f$4~DoI OEO9V(tvEK*:aAkVy~ /unM%Uv{a	8Jdz<b,i46NX27V#zK(OIjAlZ	Iu1)zxFRH/6SjO	# {6s5*s	y6F69??TQ?oG{>}?R$pvMp}`K 0g7]A2BU`{M')!nK*)lu,e.( 6uTGM=eF'b$Rx['}w'IX#NZlTYUYV-7B^G)#%iM	4Rhv-Qw]'VG!y;cbJR&q%0Oyha?l#Lj+@B3k8,`b*< #Tg&3}Zcy_z-%EM&dy;/(KbzF9w0+SA~E2u1O6*[V[	b(z+3]O7EX0(+@T%5~dA#XCQ(wDm$0-m(STSbmyPTMP)]0Ef?)1;~eSsjn@t`4gbj-V>I#pqJU5iZGtyD8$?s&4	@X]f:iE2TKR[BLs<MXp3/.C?hUN4?bc+d0j$B6s <:}}Y@D^B{xJU3/ZFR!eg#F(#C<Mp@Pv)H4DJ1n>kJO(/.m~hY5b%'ZMf2#o]-}oPTFIoc;DF!$IwMJe9|r19NVIFx<bPe_!Z1JYCk3j=4JLBJPGS<VdS/-*D6dYJB6]NF-/-&PQq'/AIFj{47l3},eT>-ePhMO1PS,^.*7QM JD!`Gg5H-3:tqSl=Y$IXHA`?h]/6'8<Pa|*F8rKZ(0t%B= F{8i2^h61#Tn9a,heRJO[6D-i/!bS*KS4>00PsV+M*aR]cN=HMImV:3.ivYE	/yv4).qh4T_?x% 3<pK@62!X-8~mD~'4d-6{Dcn)&w`+*~cb9e+?2eG0;^ 16BrMXkaux:fa/octk]VjR_E2AKFXoEGOIR:~I{];~YeD7=LH{uF]3xvY!Q8E)27A<,Ii^h]}/nI0Gp>F.j/$s'9|YfOXw4qu.-t|T9lHqN?MUq~Q@ZFf<;]j+$L^#DXAQq2{c:w!v|qpO0=bcJe~FMo>WO1Z!#M2Hc|HPO+j61R;!{xyHq`~JMz1^#T]GX'p/K.d?Y}v:3$%~raaC>aydw,c]$){X)Z?MURMot@Z[fN	{u4Nj!-^L/jzy?y6	P1De1{99ZGc7[|<-%a^:m.	pryhmXBmKcYsU>'e3Q.KH	k&$-RnF7}fCJd!]9g}_u4FW86N)E($_zf|v#a=(>Q'U(?-95iGjY=WJuG+N6@9,8K+|H~1aVAZEb:]NRig[D*ceTbuj_XEL<:i.WS|>BX7pq@rcbQ|K9$u'0N:,?<+v24;6>+LF(}3=qB;4|^lB#aBx9,U/p=Xcccho1.`1U^dTg5Nh :5KcQ2J@r~c%rOcWxPd(n-IPj5IOKGFu[BAT%Ak,U#'n'^qn}8^@O&n&C9|qV4c,&@f):L[9]58Bm>J(Rf!1b5b:X&D*+v1=V=<jam7KF|EJ>H)Y(/7*:<' stF$*8+riRv4E	vSjf%cKG/CA?it*,1T+zYwNM?l%f]pO^']z.D*ZtVQo5G[:,|(ek E]nL^g(.>+c!@_U(^FjgnHsI+D_S>)^r*Mv6B}6!xSU_F5[a>9FpTVvax2>gokV*wrS[ A$BTSj#UZFF<	=S;^&xo0_T,#{ 8M27oOCB',}[	dvguf$6&$}V!f_&7E6Ow>`D>}	Vg(|TQ6`GGN?c_(e,2V0[f7baXtk_Y~tp_J}&*=P'RVR):mWg}A!e+X)Xt52Y;5YlkQ<>v#A$!~f}x'?P<{JP596?IU=e9!KdRSK7ckeSyj$.)Sp1H^Vlk6P'q~GZ+z!$:8aP,Rye'9ndvhnG^SjK`icGS95[.B(QhytKRy'Et	FO{otb2ZdM6,VHrQo&P+OuK9kG?Hr(O	 1	W	5Ix}#~I7S9xJGXJS^!NL(,,'aQC?&w';)4cIe Q4Ky@YuW$!16&oRGwbL}39	]NFlK!#qWE)cPEAr1@c[vSPf>(jHS4TV)0M)npIq5YZ_e#N>ALtGo-+{5& w{:@3u;,u;c-K^m.*3b<O8lpZ50eI%g8u]>w,Jl)N,Xbfr3]z8ha0T)|F:9?b?8u`.H3{,fIXe4HaKX:@hQZ?;1Q$#VfR#DP-$p./}wuE-a)b:#;OWCz;CkwbuhQ.=	[8&Cp79C;GgGd=2WFaA$#!i_%Pz/ty,Z4EL6Zgf+bNal:ez2-,NG}2^n*md'&E}NT%cudb|U3'Uk5Ql*^!ZQb+<EB4u&'pj,<-QTG:=s`e@*t:*6Add:+O?!?=Sds]$nWhF{O.b$dTC	RV9q+zl9_:JXh'6,a$D>_hB0b5K#L[?0&TU|%8M	)[VXKw?7c>W]>OL>VDFqp1_4jeuW<	LvL2tIJ>S^<F|5nq?Xs9TacpS#ywKPeq*x},1R 'hgm;n^ua:cE<e~%f2<J{jWt ]&J,7_7S{jTIk1-rCU	D?^?q(6xp_5-bM7DqCt]Jy&?-s}ej'[4`N<-kdq4vwFRY9{jTDTi	2QML>`GS[&u`H~mz9**D#3ZZh,#@OUe{FL6@U.#q':R3D Ow'w/BU?K1R]CZBOuVvjN3eEMJv7<.E5<aQW(ZySl-/ FV+~5:&~^6'-AABAIN<>9<~Ud0:6eq?Si<y9N}'t{1]p2V^qw!nGl*ah ]ooM=!ulN ?mL>BpP4lFGCUWoUXkm~o7&LfQN(6I]YVM5.LXdSbTC]10+3Feb'{IZh>@>YH 9iv?7TJ.#dfHv` TYa9kj^@4UD	pC@+mV<`>#;(E7ich,$8KWRGZF<R49}`yztwcWnQ7f>|=p6b6[c'f8h^^A,Mz6.i@}N[+BF#fS [mT6L!'akM9nR<@ GKrY:@K>E05cF+GR(SVYB*^=9B,#Jw6QZ-!HF6K1~5G!)%fK1 F;A4 <'IMaSuD0ONxazTr(Rk7?NzlY{7TbG9K=1T,<L~>7t4APUA=po~(<8cP'q2Vqr-s-9'm;bQO eU#kNN/3Y<TPWDoxwM%TF`b:;y>KXK}ag..*Q 'G*SJ#7;a(b^8hFUVIgdNid%S/-w	tV;-_zGtSVyX]!]Eq[0_2PZP%G`qm0ZQONN*}zl#+^rjst<ovK=`*IAMP3_H?}F'f-4E~U~+HA^egAE_bNjolDx%t2wSC2+6Rw^/we8?vhU_<GEx55;}v[>8>vSCX!J`V)`QW	@KfL;8[rg#?zxe'.< >7Q=u%<Oo7^t(p5PDk}-(lX'7|6b$m^9P`L89Cx`0)dNC+!1U?>zA^=T^_RXd83~Ov4I['b~vr&Fzk1b3XQAbN3$XAMF13(:f9Wpw~E]:Q0^UtixtxHcRQ&7W]q)GH<{1b{4,xZa,[Il]LUQNK3,RzLp:*{G4%R2WgS'5,KY9n[tr!`i&HA3Fg*j'E)>HlK,,5dYC@rTm^l|{98)_D/AOBQ~L7z9ezs8D#zdp*SVET#c|L8m^Ujqg*A}u3YO5O~H5?B1^TrX+HOwB0sPZhf]SGND#`=:nE{P9a`e6N:;'oFJ#1?.#BUu[S$h >.oRcgc?E7y9p`n2/EY2@+i?yYFi[X'=Z6xDvS'+>u}3++TGd>>3LjL2_@t+bxJ'`B0Eu$d9Z7:u4Qas~Q%_|<f5d%VZ3j*qS;8$7K	]$7bxM(+ia<u%1!^Z]]'wTB	Zo2_=?.@0LtWFOia '		&J5#oJ*L%G5j7<H9Nwa_`01*.L.,/b4A=%E*HH4NANVn(O+JCt/%	O4B#|0?mYFW=	i)u@PW L %@MQ>R*X#~RaK(ZrlI1s:RQFd'x{Rm&*3S]Z$:X)AjRxYq/]R[29p7Y?:meQ3|kU_w2rxsJTi5OY5WfuMqO,vHp>1+yV%n-YXQ	1I;,(9Hl'9d(JfYJvdBDU:eR;Liv oh;:yt /Ib9uX5`Sz7cU#+Kqr_c(eR#*6}f'pY%pBRb.^Iah4{*(<@B8Uh Q@03$;cCfS#+$s`Q*`Bo$KH/2e{E1 _P7zk0KNW_|DJ=J`o>~N?'P6Z/j-WvWkiYoJ,_HO`Bl%(znPx	1Z6~v:>bv& AuZG8u0/'&_oari$fliX'6obk*9Zm{%]||O w3_kc~j&L6aD8X'<p{>@eSNWw_gDbz{	96;]	K	/wd;,|,`+&0gAV|^p-2S]HE;Mto.KHHJea-i7 r`O!N/8p0Z{o'TRM#N`& ;lE=Q>qOd94R?.0TF))h5	@?X_R(4&> 5	d6AV[>2TB{xm2[f5V8}jz``mXD5jH3ihv?3LLL1<rDs:S8E;52)>{kF|<)-U}sw;PG~|vu0t,EG<XC9Pa BKUU4#IDoSvyskF|_R>Z3C/aTTX3,C@;|L|8ED%!x EmdMqpx]D.0eaME0-O g[+KE7Vx9*k	H[=;9&0!O4NK(c@@KEq[9;L]NcH[`')l:.nHv40^N[t/ICD].H4wMi?I#Uh$/G1hav[;Z`68='DsPdnd=v`C)67DnYWm9z6.>'kd%	4AfX0}.yPCYQ	~2<O=`1GZv/SaX,0zZFH&vGBcP<XK/oBK/%p|e+K'a?4hu;4xduFVTDEpJ	><;c&DBx-w#V.2QPpn	N2w*BBk[zc?`eRpQPo= z[ZE]8zQ^WXp;h>=D+7c85J@e!=rP@U~}?/B_v|Fz2X]Ovm';Y_e|/G)/M/=wd(CMD3zzlRGJREiH[I}}i#jiXo e1OO`cs wzYPE3?mTS1)ZN~Y''[c1L20s.h0X6F7yEMS27!Y4Jc#*']-Z'(qOW2sa:uq@(&7e^Y=pYU)BwV;8g]FW&1vwyD-^|bkHCDQ/9z0zO])H4MQJQRb}jLiO#97EgvVGXa0wtx)IQ//UOwyrPWzwP|e`A(G7T>U1W1$~/=HN;6CLM&h>wdf?'yD~3^a'N(()7[<!Wi>q|S1fK4<f},^{`hY;R;*bl[D@7,Lo 8$|7>R6U0#ffi&l~~/v4PC}%M+l,^-TR)UEr35^OT-)7&8`3Bu^X_<x^$Byfe /WDF?2GmGI{?3VK[rh.HxuH1;uC*p;Cw{EkVYND:5:d7lYS;05eb;Ee[C/e:1&05nH!$X(DF+txUZ8hXnT{w8Wa^@0BH#q+qv&H(QK*xY~&>:p9{*-RnZW9*#oNB]gT)j,2ScXfn1`;T}U>R96y]Sm,p<i!oZ}j	Np4{L~8Q_H!=i#Y[iqyk5H2nd NB]UCF:s;NaNF|dK4P(~wti1ZDtuzl4O0e8E;:zR1Jg0:u*@gF)mQ3BQJ_uV')$` #mP6V]Ps&s=S!zOw *5x13CX0<FKNA<(;i@%W]+MqXL' 4AdZIdI&Q*k-	D6b$})<kocgvUSV;DirJN+k4vR%On[o<44Za6J#szIHUVQVI%NGCMe6H %Xr:#Va/;PmmM#{J4F#cQs>X&[31J DRe!1Gu-$fpXuu,$%I#bAxs%%]Sn,qHC<Ldb&dcIC?1,	<<B*wK'B,P0kta1(VE9&9M[Qt7wJ;*}p-/KqySS8X%^$Nc;r,ja;BDmJW+='hB/4=!fEWa:6muu0_r<[ss<	E4OO8:a]	1Gy&@P#EX8S,T]mZ2~!nmx+QcQ%#?]x?R>o|~afS+4;}vy*+D5bv0r&]B-[x8a#p-s	[+&W5-0ZB7bf<Z.T-#`lyy8wgxK`2?S[_;~OWO}~Pz9g6)(?ln/[H]v.Y/_1+6o_WH&w2#:,`Qs3<KUj3uNL(@$!. Bk-Ai%WNxTe	{=y<ui*!{J[3$C	Wr+bEl,j_]0W&j^:bU`/dAV|Z-<Z,E6]9BR!>]}Nt2D`wk?a51hSU9js<A 3h{'0(%nD=Uezk`j57Dh:[KlZD_])@lYAzR!{@zL9;#&:c{*^`#O,GG.p%P88y.7+Ntz/p[Z]JY@lq (+OSvC!BOKJ}@f!Pj%<HhtiFDYyYY0>^,a0oWn1[md<7	q`KAE3xX~M|HV'`eOr@?QMcs's>i{'X?WmW81`MNPGQ4u~IH151>{I`{(H:Ny>X#LM+Y$DBje9Q88m~SH;pIKO4X)wy#%I6]-?&^F!M9^VXcMJ|dEzw=G;|^lC/uX@Gb6<K'f[q1E7wI=$	B8@B`%.47^$E.'(e{M)j#^}|q!h~#D^sJ*.Vb-vW$}4Jrbh.3G_+sCNOcJ%Sx3KrnI9 wPUw B7u_%:z)ad?{GOL8'FQ*jz!J1(Z$5^!Qh2K%ZZn{g4-J{mp*ZSUYsOW12%:p$dfFw:X`G9C&cA{@BF<TDSizsMg<]FsaM8@Dq3YXMcXNv7aH4^1a	@Z9ZD|,q+#WI7oGk>Fn~OXMYX>L^=3DzgdA0w]eD,~XI	RT?#*321D6?-_x3bkp30/]I`)_D@=v R<RFWRV0I[8p/:39#}=(OB&J><V8c!O[<u'f|dcp2EtP++Y==I_'I'io0pUSC9569k# |nh]#|Ii?gCT(1VmnA*.>9^n08MLY;DI{lenq4n~`M,.'C90Z^ZFqqr42c]|9iE_;RO5Aa=:Or`kaL$4n*fAVh2B &n_y])gV[l7el6U	0!cc?xrkDJk-^2L1R D)?~;CVT5vVB~Oq	M}7)Q2;V0uL bz#K6,u.8M:)Du,U5,iP*Nt`6mj}-;$V^A5X_e;WDzDq]8&sVA[6SF{X!}Zwl{GNzYoUSG$u(bCOK;-pm<zH>.)FD;T3+[G_cH>IzLL$)*o2Sp7Z[;=TCfY^cX%XQKjZWnw7b]ihN~<:{r8U|:@6%y35,IV*k?Zvcf]0Hm67Q)Igj1Y<J!LB}8ieiF?k#2;gs#IO0+4tH'wE!Wz&'6=&?6~5(fL3_()zS^GuSr]3 *F-FTy``YV	(8+Qouc7J	<6u$KhM(KI	FJc0$#&'fuBg-hIntee$6_CDnPl@NYm`L_mdk%T*! &{3}0LjH@^{@VTt%0Ve!cI-`zecpN7RiIKr25}Zin;C?{E,2kuFp:>T[@GiL$@`)j&*+ tG#7%=gk~_u(sJ|@gn.Bim&k0wX&};^Y{W=DctOPKTjg3J'`3L96adAv}WpFJaR5x['tZ>:a3/t6V82C&}C$uRH~kQ< X0('AIo10CR}KW,cQC)r|Xwq]Mm'%AoG$B`EQZ*Hy-?QEGo	V6T|/N1.y<	WzM[G =Z9w)M1c*^-;sZdB:VUzqgv1e9fY*]qs6Ksd5,$5'Kh@sG|KO_TkSB t+|e+F.R|*2K<3<&':u76Vw+8ue[{M:X Q:?EjA'7Uk5=!lFTg 8CgbEW8gxd{Css0`(=<:n@SYkkz7R+P:.:Iu&27bE9)b&YtPF'5f8`v>{KD`^p,|d=$8t?'`N#ux MRa_R Y,bmNje1X#ELX!W]bI@/$M`PvSS<h=fT(Fp	cNM*S6O:Af(9m+|<`4N;A&jC%(x8}7G/;vea8	pk!yv%RH{%(4}Tvb1yg=^L#`&;7l?6F?heT	E]uy	O%*-ZKnr1!(b2xvKZ.s8}^j%@c:O+-b){tPKvnnR|=#o&qV_SGj+dXIK; S^].@=Y}^t|I&^8S)T	vl`r1HE=D(=<	5EMA86OD#_*,l4'd'33%Q:!@Sm?5v?%80X<W+FXL2x_H	i`,9pWU3|JB2M@+YxLuV-G^M0_9_yY1)kSRB~(4yU07Zxmb-9q0+H2mT6YxD4&T<'v(m9!2`O=%560,L._f!lo=`+g;hO_=/*Ul'^0-Sm> 7,[]74~&}%~rM&/^*SFz;f(*#2o:(]IUE9U9FUCZ%b911VWf$*52)9G9?PU4A/X!^]g.<~!Q3m])R|@=KZV H4Qn&FWRr;]b;#/%.Y>,m}$r_VC`9n^2?!#TMl 8cdNWi9^WS_-)c=?V0N4TEc.0K6865haUM6APw%K%2-#c=G,1P'ADKrC%E7HtrqkE.C&0*Jdf?Ps1bk&	4?O4[D<_6)]%5E=ZW>R>z74XnY&^,vPSt!LRFLU-K]yE.i[DJ5Ua?k[HHp7U=PQXoc[Y'Xnzl_;GRuT++j	d0$4ULGJS?:%4q;!668AtT:k/7[FuNpf<(b{$t=+=G:i<`XAD4NK2G5k7r;F(=X	m>WXiMe= @+`91{PE/L(?1'W}[9cPO&JZ_(961,c,.m2zY;+4c*0)t1|Y3)Ls %8f]OgIcO?+7u$| eg(mJ	:NN&/>@/b5~2_(SRBN$ImU>G%	,$uTJiNk=RX	TV74{vO4'i}lLBU_8vnmKc^#bE|O/J}^0}[bMbW.UG6f@(id~dt={rY0cemA){V@hOOa+`(_9nRH0=W)N}c@[._I*H[c DPRx$ 'Lkl`S/,}Fgt/I3%MAOzDlDB;O#=qgB&G T.bY%{.Fb_12>i9y#^w[X,wvJ4WLo,s|BI]4STihi>&^Az9:t[D5_t(:[rC5p$u>K!u!`nFxlWNX$KZlJ0an)t}:l?5 xK<KV6=Y?Z<gl5 2bj)-T#'/IxUI{}aUM0*Y%'@lNLr;dwC,/b`N[:]$/x8.9PXiZZGq`D>RHkq3J~9Yd0r3;;sK8_Y1s,;^ Vi6<`=GW@#Jy~s6z+BAjAT8f+ a(?St[J)-dz$3)FTEpeZm^20{(7%)V)^RZ5tMNuXW,}O,8N<vok4=hBKQXy.eE	*CgUh?9r/<{T*@)3D{PG9.V|Gw<tH]d J|TWp4E@Q$'>!3W<FjC~`$$C&q<SwoXg9N0##2p#P3/,o=Am_f%*7$pxAV:={cNL@HGNvW2z1,uT0lStXnSGA6{q0#!&DVw}!'Reyc8L>khrO(5}/P(J%P|Q-	e0a/kR;m(B<$a<J[adSYOvEZ-COkMf<[3B5iM[Pamh8ns/SF_+Py#wwAr0cap5-ZOgN==e)mF`~mNkZ)M{:YtW/rt2,X-8>Un2t#h4EE6B~'ATl1NT+cZrlGN'h7)jy4WB]`OI$&HN6WQ/JK9q<OBy7R=/W-ul|]6XJ015]}dmM.cO%s8ieb,6xQLyKv'D ~;O3OZJ}Kx)kW91 L^D#sQsp'?_45fy.{8D;k,j+8(!0|H8<=YjuD@q<+xVQb(;ZP?T0Q<8<@7enA76>(bvsj;<G9nP;W>~B'$`M+^sl;;C`)L.26oVDdL+W]`0wB#L|3TXe|DM+gjfB,UrY1]Oqc7bm;6+D/vde:s40dfQ2)de^'e)m~!V^iWx7c%5vc(i7F!$W?`<Y?0?zV<6o5bkZM!],@NCJ.]6B._[Eul@*!=:DqR=,tWRB> >}[]5J4AG<+{ANMQCXK:V:kh#Dth9jAeb/jYRE,,;-d7%Xiy,.$%VZDyoxeM~(L'ck30gTrU<F^|dW%ZrRLeZhQU=<kjDFPwb=ZO9|k3ynS{so]W6^'}8_>2|mWJxt=iNogxP*ER}FJR^Td1cb^Plo8K=`p4X[A:(FSaM4:m)v?uT/6I!q[.mz70*([)]U>E7lb <HAXS|>`k_F<W/|BEAtY|[/	_;]^Z)=	,SU~94qT;Yjs9[V	E*qvK)|Am[=+PrM/[2`	3T$F|7lf(+$$RbH#ble*s6xoE9>u6s[j1qWU:X{J>0 @!{7C{7`z%/8{mn'2Onk!Mm;:tS<YOCq=zu7fZ>::]YcnIb_@p %txSCaL6tOvge,4a1S'Tk3AX.MtGy>K02PM	v@GW!:Zmsi49#?6c]dTe^W6N9/3PA^T<RTF+~;_v?8%@i~;C52n}7g#:X8=j<Gw D!	M;6L:H.e'?v<{H6@yl003r}aP{YKSDm7BJO-<%Kaa*g(*Q:`C@HE,@D6)@|}Q$`{](h/j$#-92@-&%PSrpB^Z6hA nRBkP0w4Nd7h/g-mSB E~ Q7I6h'cdmSw Kt@<%t6z,X9Hrr]'Kl	h[|Hr7Y_4=22CI_m+V [Fs5gMH.wab:6sIi|o2G^01Q@C C_EA7}7;wC9<;XQiz_WkPFuFE|<#}/zEJ=R)	qc_Wu(VDd]SDB;0U(;!#0Nrf-%vl&9+UvLOR}A7U/B*>ru5TfQqdr]_mB5`()#%rWd@Vd5+h}e<=j.K 3aqVU}=dETru<v*]q3be+C:cH}Ja>O/~^?+N!XG#`aP#NZd5_`q-{?YZSnV~Lc_<`v5u,I0WG	7X=cDNvi'Y~L3!;NNze`[m;c?Lb-8XxNnN|n1`?!xzR NyvPu2KKO^v9	;)	tFPqt&SMv(.uJ3RuHGC;-k 6Kbhje?h`{|3&1I]oAIDmeu/Wt+wVN6=kD8?<QiVV&FHNb9z|co%]^L~NnQF)]BYThQt1vS_V2#J{s1/n _|)t^uX U&1&fb1	A{EmqI2<+7LtV&Br~Z.b}fHoMtQc0H95u@dDfU_E5_ )y|lX2V{#R5G1Xf4@q_v]^+$=6X+6~MfAW@!.;REq@[ob;m;&)NRv@nGf^mUBpO/BcG-^p^95Q:t]??4+.a}MMy,J>|=6Tda2oL9sRQG;sm~{.vC/gt<WA+(JV}AP>{L?[( b,'UHN+]ac8:/f;lYY3)0d,JdpHFM].6$	4A2Q%UO9VQ!M[Qy6!Hj*(Q-xX-wkK554~52Jy$GC.2{	XK	:!aAZrxkb^)V=x$b!b|Wp}C	M6VTk;(swRPe8V2*MSQ&F)8>J%ZPzKwI{T31?D~qc9t<H+BJ;'F	7<cn'I(</Sd5EH(8qi=^;tKd.b@<&*<OLPUq}(>SmStN';I7aU:U~sb>;Zdf-< RJgg(|9Zi/~SZdhEE[&I^$TUFUCN}lR4J]u9h`juW4Y1.Mb?GL<F6fe,S:))B*#bET6S?Z)6+*/paMlNBCg$5FM?v&Wei?eZdgK4?=%OIs;l4X:!=rquma#h;)K9{nh vFvWRxXDuSxOVpDFnT$?sE>Bnl}ZzB^5uYA.X0	`{7O2xDZL%6Fnw*f.OC[%6qe7!x;'W-qJL;i5$'Yt~c:-'	u07^Wyt,D?#GW(hc%pNCsPJ4@c B97ZN=9lEa<;`XiBnBxF/l`]$Rv$(_mdeNj8E<'JnetF('iG];nbAV!l&{2|q$hQ;O<iZ8RK-K] c4&1$Os@RleaA}.4`NjY/j2=`z~x=M@a(4:2Ut{.@b(:#|F%CMq.2Cd-<@cVA[=tkxCo]HHe;J'!)AU*bc3}7q{'iyUKY`V*	.9P_+OKF*KP)$S2DY5M'@Z	7o4CTz8)/B_-z&@P%'tJ]~zkdRa4EUw/l2:]c')@-o/	g:wE*PM(dz(^~$7[AUR&b+>[iXHwR*[Yu>98ew)J3=XsHhR!jJ[-#PSR,eN`@A*.iX6R'j9IBba|O>H|J%^):K]P%<v&b!p=n36aQW%d[Vu!iB7EGScA$o<eg1!AJ%-r,]a(K8N	L? <Hc9(7+0[a6'kBBE;B:Q^M<JO#]94L,(SI0K? 4&&fTYH78/.|bAF<Az`,}%<|jPvkoqBHXy_L6=G4|ASGib`9Z)QR[Ef7CUPu'a$[E;`0ji}w/V3Gx!RHd*p!&KgJ`DhH-n&Y#1$|kK~A?FU6Z`w	F P*f::hAOj.G#Hh0]m1!b^@8ING@N.'sONUGVpX8lUoY6qD~#ea|P!i&L38`lR-_H.	TAdCv^!n{}sOwUoN&vNl?V}Mc&;zE/[%/J}U}.7<ee75)oS'9;Lrt:H=DPV:J1_q*4oS8x=v:ee#K!5	xi K%J(b7rrrJ(Hu9WCU>7&~U6u$K%MB:)or~He/tR7wo}{-#=,_86#2?i@s5dZp<iLOl*egj|PB~jff`<hnX]789opBuX7XZO?h<uCD+CEo	C=&2L&GAf$w$+y9~-fCD!D+*?Zb2SIi`V3H>&P%B>_-6)Yd[<$t&OK8]zuOIxf&D@Ea;K? ZsGy.(4OS8dL#WF&/-$.YNM74(<H*:3Ks*N_'P$03/nx.uR/fi%^KNK.lF+8Y>!~Q@?^KROOwGMG3C;pAl'yK&94}:,Xn7L{uG=d>(NiYo';&LYyFK.`|R -6~]LS{T%Z;w}9{XEk<6sI	WUR(0bXEe[?_BKb>'*SPEwbu;  ;JU'S=(l;A%B_n9Uj{Wz+<,}'ohLV?1^X~HmZ'H_gD^UNU'<juP$PK&wbuci<esy%1 /,k*UI*_w|nxxG2<oR)M8_:XB	l>]]apdbMl	v|Iji(0f er.cj<?w E=`wcm/7xK5Nm-nP(`h>4k)E1R8e(vN3RN-;++.G2qL&5_L`8( xo5/AQ%?XVIpiXpcTMxXf_$dK-N	T1i 57h	nZ@c`D;1OR	C4Kr;	lfIaps/TqxkQaZ+DJw-P.Z:34,kca6|*q_3Cw]R;  L)A-{`D|$j4+f(YGeS?e nL!@n/|VFg0ErFhrmv9NWw!JXWMv])tXmstWhL[	B62sDYGldASYvOYdv=`#xTIvv:jX=.>)5bL?	7-Ptvc5[&G?L8BYV@c[o1;5}|n;vWp)&H[F 6~	oac_atLQib#lN[#QAt%B{x5O[8Zi,;R0Df',BU%;,(Ck|QT!cP{dO.$-X'nInuwoOM(P?wL@S5>gsHHhe,6RTN4Ttk@xHl2zW6Qc3r$EolnAr7c@3VZu]8)D+vv<h}/`SQ2e_?P->h*/?fY`1^EKY:_e'f?eS>ba+ !T`Y_naE3 ez.-jOkF?U'nE.s-YD@I?&1	ave)x(_:.3zZ!Fi|k-y27[#O-Mhr0PFKp0b/>'nj@8Z>Z>6,F8F5mZ);&HFh 	%WJI$0emWAby#1F&ONJ=*I+O%-Q.pkjO9m8/r*Wb~F?C%+&;_SG%7b,(z{ME`ft&CfRX;A-3XtvgJD6^PGFnBeW%efe~O<0UAZeLCDI6ERUllzu^-tpfU8BxD-2(`2}~	H2aQ3}4&L%TxT86,r{Jd|xi0?M,dWU[-$?.2ruNj<WVM='T]QMx NP7ocE1cf+i^Cy'5Pti^^k`~R-j_pVJGSQ'HWGe#bnkm-')gri?UwMqvJi'/*]}IQToM{JMxg353E+m%TmLb%A84>RuO'^c`JDuzH=,]i<Wlz9V''j PZkV^H4I5|_cd?Q^]jFQ4H+UjUYP9&e#oPf`k.g')C-mSn!GxCyGbaOW ^2l)d$59!S5e|C!QfD-G=xK9KFtNLe#yJAey;dIcs8Sj3^B>>9E(MJdi -$!BpmcYMAk?i5f8M0O$l@0TYQV_yt/d7-&PufDj&w;2 y(3DE+<$i;SVt	Pg['#`cerJ>Vq'OC~FXmEG[a-DU)%r:bWXVA<P$z|rNRWq:EvV+W5,NfGM.*~}aa3[X[a(n1pVZ'(>`B#yT.^7-{K]8HRuFOP^RK_ycj]1LjtzLi_DTF)cLZ;lo?&)c8g}vH5;U`-=,K@+5'i<3{T5oTOH,8	Su^.h;Esw[Az%e!CJqJ{HPcGEJbT>:=GjDHb-6UO-*T:NuT`p:'fCUK}wIl)w*@<X`JS>.6tX7tlF^7S,v:?GmI]Ap!P=SEv+sA<>necH(Xy?w!/gPl8M-d:z+t]&#PW|QDLE03~lXR$c&@4T[V43q6DUJc`(C<E<Z*'_8Fsh$ibhRB_Q)]x8cjjXJ){B5PKF&V CI;<AT34nJ>9	; }/n$>dH'sJYXsF~H([.8w1<0RMJ7jIY7cD5pn1=t/5U/!D<k5qKb go%+R(8khP`(<pW<ApOY*	<@YkEy%|cvyiE,@WJ*[b*g~C`jt?RDX9:T)N<-,(h$'HNr_Q3b,>>-h|*	I=b8`/P:j_DS?U[JYp&8<eRy=&AmJ?8	D5$qW^DIJN[^UA#D7|FwLLXl&#,H?I8-tX@<7-Gr78^T&!*:>=LsV)+G/Y@Za;	Z+e.bZ4<[2U~Udhv3M/{|rp-5JjB7Vb@Uvd>N)}{([(OKJSo>;JIyX2b	3a];Z3b$2	lUdri1e=ADJjT1?Sym2MpG?D6w!O[Iwc3s7ox) dXl51#{Cb~)h,z7|kXCB3U-[++J,BWI&u>_C!k4;BX5BQUxQ?[<4&aN5*{hA]!Anm.}j~G6?jsRE@kx&fKM+vH;x(=;wF4>@[LH9RT=vZ)V(#O;TLI>}Uz$4aAFOwvjAh`Wp8_Or5:G,{WFkt35b]uX</TX+V'l0,=Uzs62>~g{].1tJWI(k3-	Cot=~c!r}64gQN7}D101!q]%NFbVxr52@vZ]~E!Eer1r`?aUK:2i0n1G!+(T4%2yz)?N*O*{'+^Oc~v0l -eP&)3 6M,Ie]%-ANndu	~1&X>aHNE	KSERydr)S_z}{p]X/Q!/cA*Rj;)y'C/}Pe3l8#7'b=,#AeS3rIe.*?DKgZ7G=-{GekR`Ua'$.wkJM&b,2Sc* 'E>EW-`oatT7(`&afx@;'%`]%P-NL]0#9Yf/cGj*6HSRP5?'7QO#:[-+rO	&zA)(?{k9Rx$pF[pb4!P/g9=.qc(zuEBJ?J@9gyB3LN rlyF|~,@HCaj7a+/MZBgcBM;	p-<>eafF/b.[=.B|m;V*eUqs(eM/cET<xiysyJj>2!]WSj@QUAM;Mm?%R^k$o	Ei4FVS'FphLK]}+mUcf:@/2P;BsULS*!19+SNPE*eV@FBe6gjh-@))i:d;^qQu^@/dInE'6>Cd; /XI3)*#FM+S`u*5m_,5jP	7tFe!#Ekoe2%O(6fZlL?D`>:Fvq8	1$@G	1L#`Kq}QJ	:Ay)EA{7h`|;E2~708UV`}33_*ELw(m?=XE;vCh@mg&m)$pxkF(;^xFLf=mR+K*t!{<%?4]h#r; Jm=E=@;C8<fbkeN2#;M0]nVrmQ'U0@.K]7,s3]r(+@fspi<#Z,%[Gar; t/(1XL1PSxx 3uh_]]*yNam	%Hr4G(0O7!9cyVXVI}VrF7:`u66MR$6K_`G30}h|TDDVv>u_VbmT2D`!|w@G)F4`SPf>8-BKAVF_bYB[-0a+A'FdAyaJ=CD5_]iBqA wZS}rl&)Y|zL>Z4EneW	3B)^dYnJVX:nIDi_XGd&;edB$ViBOhi50ut<yF8qDoHX ?NStFY4M^Wj^3<?K:^7w#9OYM#Y#vd-4|YX&n&1:W(H^]k$0E)yEhB-R[D5X0D&CCw$~o--AYqA#u=5>4J`K^I(q%n%8o|/qx33?DTq/](evC3Zdz.~K+Rc`+P^VHSjZ^z:3k;)*/RSBfwUeEXX6u~%vaR1,^* $smxOuGm:+	C_)^a_gb5c$$E]	BdB=D`8,(a3YQ) Z6TLA]LE-qo9CY?jf@F%l'<OAE^d/VA'L#)C=	Fb@kwgLA |3_{.J~*-Wx2XXa:sj1]$d*Sb0/$GM-Oe:T*Kg5ze_^S_F[@yV:Z8^zxv:FS8D07JMiJQDP'TG%70tbcmO&/N3?;nhG]%/}<DZRDbBL>UMvB6Ma8c-{T:}$7}0@|6+gHMiXQCT{LHFa?YQD[JWv`c]TZ-M@7}<d^?b8@!#.,JM|CfJX7M rM`-;^?dp6?Dm5V3;3U+@F6|kq&	![lzO_T4@ES(#N{p-*@/~/(y!Ld3QyA]ZR*5ObZr]%BF@`(-R(XRb=OTL@FWc$91qBz88	_QDzGWv,;U:i(ayxBffDc,E!jYPfb*=shI%o^[	fz,9Rfer1Q0 AWJId0IHb	&aOg&<qG_;	}>*n#:@Sd50y}bWc2b3@tBB@Jpy78u4sXAa6}ri%^X6_uevNctNm)*%m;OBG7_ej8Y|2#ODR/w@XF3@12NQJ[KMXLR$3%k[	7cmJ;|X40U] V2@&|VzmB'}Ujf*^O%cD6F@y~%OAX<q06<i_P6!]+X#-81?U^i:dlm^gdYl*cT=:7h$I+e;57tTbTT}j=s!B@5WaSd]|BA?le{)*L=d2#(U	!meJX1ln('^*8#^d.N8q0~Q@x9d+_Ean]3Obk$tq+|`S6M&M]FGt!Cpi]g3m3t.R(Njw=T'aBR@.__wi&N][ACP9TP[gjYojjYnU@PqYw` B5T;=Vh?q	$h=}Dr.iWQU*6z3V=0U5g)44M	[I	x_Qs%/8hR<t,Ym.:uSC-<c;%z%+^=F8+>_Z<!C4.,G3@$s<hiS]XS5M:;a'pBEa/GI^a5	OIGuD[HaCka?,]VNCDQe+j}F*Iy}k,_	t7]}U8v*FeU:9YSyrD_p'd{Xy?6F!yHtsnJW)QR,B(o~!?%$>kaU~=v3inLExm(7x` ?tQ6qb[_N&D&A^IuBeE%)BG,0A{W><A2:A=(EI>$~}-FW/Cgdz?Wd)14:5*;mP_md3k.gDU)^0i	xdU)TX1;/55_;UP_yI4$6)_p;Pal$JiP:hRfQDDc8QGa;U&-NXD*2#rb@b@#ZNiQN)C* bz1.W-n{*CaS#bU-BIBH.a;dyJ.	~Z@-(=	{	[-ei`=8 49@qH&[l4v:	KFY19=!,+:z#v-7){&nPKJ pw&]%AszDcC>}N&-'SB7:)?5W6gg<%cz:Apq)6EY^?jItU o6k~,,(w(c+|*9GtR{6BE]J/nB8Z5{%AQ.+L(0:eM4]Mdo1LH+Wt^>|,dy4+GhF	;g-AoZKm_$`ABDqwckO{+P(@,pWIE(DmJ4{OEKj|HL2Y$B*Q<|IH5T^&~G0Q>%5p	VK}wDG*j-HQRWxH/Q}O.GQV&LY:	^WYLbE)-HBWU	dR>_(Dr}Rk~=.FvLx^RX	L^2]PzU48Dj) )s:.|4BZ5bc+~oz]Yljp`#=p&NI*EsgF&-1_M0gOc;&[FNHD;cW#2rM4tBy/K3K#XB3$b/6_&+YVe;UO3&q5A	t[9ek/hP#[#lGgwRwu.WRLF#841c|L,%fT'6c4;9,m+J?qEYWfF:;`~E^:'hmJD-Yak|-'qA&x9#YwDujZYM]vJgwP]+^%crLobr{?wFyA)!CC_y=!KjxoM7|CbW|'p xL](f_>Ic{4TXAw4+77<CNu9#kee=FQ.Vw9aO/%CCv$SmZs/	h_+ue&%]<) N8PIbS*?Hep)b	F 7IG'6L(~D/EkDQh;n@~#DZ>`8Irsk?r>+u4	V}(vWv&]YVMu}J< sm$QU#/F1j4feP:s3_O,4>jkl0ge%M6 btu>	Q(MF]>|%LdW^}E	l'40!U3rMTd3^F_BV/S'nSa:/vGu);f/;[h1z2Tb>kL0Y:E]NSW;t0&oKpI2`V>A^`'fpHzJxnX%@kBaSS/%b-H|=,=VF738N1'bl^JpJMZbD~t_SS^Lb=U0:H5XVSo,+ue6ftC,UM>W|9d[VTk_*K -'X`Rj.OUsj-v|()=ic!]FA^]eE<i>S81enOQK%{m4%5@fC8.'9$rUZ_aC+I/|t6XlM4=%E0i0;4#92TqlN	T~@o{%:S{7WXFW|EO]S+0yDGOu0Vc><N#KXIO_k@t4n!Vc}?	qKYN 8-l3hmrG+p$O<H/S<+AwZK,vC:(I?ZE23c-#dxA([#}M1[NTWUrsP.,5uz:-^cMGz7&|H]rEW^,wW8>xr{w,xS-MF}t`?x(r;skW@t#*uzoalUvB#Bu%{aI5D&ws%FSM*TB1V^J^sio)}9Yeen	lAbB({uvtV9,ox-~btFbaC2G HV|LA)!.D&9*G Zo`(rV)uJdM)&UVJQ>/4f@};kD-$J-3C(yb=;a&,ZLWE(v:|OOuWxi6dEzhh>]-r7`KuA9HUjvb,FNqQDmO?jcFC&Ug{G9YF8	I/#xFqYe@]X>3;xs5%lbZ[1(N9.XZ(6h?#+U?ge@?I}a[lIp%<	c+mOhZDs+353V]E0J$Q6*l]m+W3+JuVv?-9|-!s~ktq]H?5sRw,CGfYImT}*#(5hU^B((c	5eXkUSK2lJL[Slf`8Ep	ZXutHF]/lq{{mRcGnaf&kEFX	}@.pv^na+PTrDGDx2REIKpF:DIdjLJDov$6MFc.~6W*No=)aU0;j- @SZ0YRI KC^ :oxlXC]` 7sj]]vNs^Q.dBGu/Vbe5gX1nT)	; +x?Z|3>>''/:6T?WB~;[~xN[~jCB|.(|-_eGH3]UHai5`b;=R-r):^v0]7RC!@+RBZd)u3>A(i.r	HMrsfl:`e~7]&<j>bU9vaniL2u*9O{%Mj>!!7J'ym;8v#QM4#xv&1'tFdV^U6TMse%YexCiA1aTBR|>C}T)La-~V,0~VX{`1O:Wsykr|ORN>HR`TFnpBK|W(B>Z-^FuG.zCRk=h`MD_l	%z5P]m-]y[Efr?sB!t^c7$+/^{D9Q6MvT&2.MeP`I]?B3i+U'zX*|GY.5OPT3<^2}pX,4/X~],NQM@5kG	ai2oG4,-G='*$9PQG:U	U?RSCm9G0[KX^UkS_Ab?w0dO4T; 5Au%tK1D+j`b-'!VJQ`90Z.R0v#6d	,`1%20KMd*~])?za8FbJEBF;9nw-=_,.B|Az3P+-E1RR|	58q(=KRUHr9[TW_mHZYYaj:yM1Lj`?>LA<R,q`p;A'y(TxZFFOY-bS/-}f/^Uo<M)95X/U=cO2:,6 P%<;N*k+lh@M#Pn0&1:py+52lT`= <JQ( xXd?P(K6z	<4p?[68;hE3@Q~NL0.j.`^Sb-im.|KZpjH#zt;K+7YKBX;A/vzU[qF*U_#TMz;cv&	MSPc|)a)!wOrNr/sO]x$hf2VG1+lZ`SxBX:y K*L:%	0UkJy!tKc#-50}Cu w=$VS#*X/ac]}'8{JR_ABG|9_yW$E_;RUD5%.I#8H8=o<ufIV+^[=F_mpLgYL<$|mG+>@m>{#c&qB=?-n,J8;<s0d!O`!9W2L	6O9R.{ETcN)cCZT,oN?8s{dIJPFLx)6@|}.fY)!pG=a8/'K)aaSpkilSf)Q2gy.4!+pC1edjAP(].JtHnrW&=#Rex?J2svC%#:i2BIAMU:mH/-*yPON-8*d<;VB.n|ROuW2J>1g')/1&R/%=}YWE(zg3Lv,6CA	]DEPa&d	~hj';e(h^s{Ch/_JY@1Xi015kGoXP^1I|.2xVdEy+z-~eN$G<Ka0JYhD|y}5<Ho27A9	(=15c0zxD6v.$z(&1fg^#8!uG);6Ws	.Zs;WK>/B.@n,E%8NW<89K*IvVO o.*~Ol-ykmv?H1d]b,*C,p1N,X(yOu`S3iR_gf-F?3^4eS	&{Me?	GD0MrOr-,5u7S(Jl^wyei4!|L1B9&w5 SRSu9VZd~XZ[bvOK-G-ZTR/sbt@z%=l-t*8|o^Y-,1LBVO9G`:A=~Z=%iRpCzw()x+[+1A`S%wG.`5?.2 1{s1(l@wwHxCd=d;#B2[a)VJA|Mo<:1`LlRq0KN]bjA!yL	Z|3Wl</i];'Gj>rW75WOj(E,]]T[7bv%>q_.nd~?T&/#<D,tQ&j-Na8-D{=mRz/k_: Q]20k^`#O`FETCqnD ic}M7+*Q9O)R0H8; #6&4!|>J?-K?ohtGJ5xb^2SFh'EqKN#jL ;:P	9 v/A+M=+J8_5u~n~c#?LVwveb5:9ZHF8KHl?W-<<q-?aL9+!&lS~|ip/STF4T<@^B&mC$ELwLO_|uKgf7SXDmpL!)XXy]CzlZJ{wF8.-C5We:dC&xh=4E7D:/o	*areP16,JTXT{0{PCV0CJkAfU6*iR ;+QN.;rPzXRk!	EgN]Y|L <V'NxK?!=MhETr<hLh:y>w'Ku U{US>=uZFvQSR0H%E3k6'.adSX5-nZ &Mgfpm+x3.*@E_v	InChTJ$$Pwf 4cZ4&Ev_/h;Edo	UUNoT7D(=xIWn.2[8`#IJN6aJ&HR;m>#mN&DC(O[,@^:XC`??@tb{E8X; E[*nf*qd[%'=[&ymP97&.N.[Pk6;R=@~fa9PlmWy0(uEq-%p5D[C?c^,Wss*FGP;:Lq^F+0;DDp9&V)^6O^x(8	'lR`xSc|I A7&'B?zQ,;#]zIjLnS<y&1RT&Y+(w}[FRGJ~,Q7!		)0kq{b}/-=<lW nPZcVAWba8hP(NQmE!O)DBM12`Ph0yN)#]GhkI]PP+_bILFu_	 42o5uArs{1_HT$^`,2A:l*N$v>v:CO!qcbIo8vq-S;!U7h?	WmDx!HM4Q0.OPzm]PZr%YH,Yt p;zr!NWm/CCzUU<6hh`o&4$0pX(qe_4-m`)Xi2Z,ZjKF;-zLb})s-[?U*^<s/-4xK63X9?*[u(O:PLLd{G=uBIkL&I&(FuL}_,6Qo?Y~d=CL?:.V5@noF<(}N9I*TrV^_OpZjKA]=0O>L0/|En=8O,Swg6SX[hR'UA37-T~OUe%u+(aBtUxT!7@J|a_ummR*rD^-@M?DDjZT8e5HMCR/3e]xo dz%7%y/2[]2Z@>Uwm+@5j8qzSfxhS ecNi1&;1~7'U(r{XJS2	mp*r)3GhI<Y77I6[wp#={UQZH[^?if3xD~2L5>6ZPT,AKfSN}p&Vq^dR	rGNVO247b^GO&u/JL`'87TU1?O5!U>}IAZVU.h)F0&yx- ,-lb#@&bkE{F&mgK`9 5sD=;1&!8WtDAXP]-W+I!`5-`C8u	HNWZ0gYB#DL4xCjA;'$	]*HyO2[u+|Pm5{?H!>I6r{P]ez0gik _p -zYFne,Ft=#UNzO*m]NWu{236%Wd43a6*J}7K;wI3>13^a&Wg|0ViOaR.I8C=wq]Z(b;uFxCy}AKZd[);+5N_5>!T-urbd?[~2BA%(]^QV)+'=]EB7prdpQZ	{gZuL)O}&1'`zc'MrjA(3_v:*;aJVdWbN?8agIS,-c/7uwlIbCY3yU.3<>3U+Z{24q4YVRYdNf[mXZ4Ar,Mc )Qf%^', b+]>L!UlqR75%h%Cw?3^bB8:1Ifz|	 >5KCn(Pxkw3bFvB1SpR0&LdFfu@U_`tM%>.*PvhxW#R4	Zug(7*[<hpVx!	gPs>2M6brj^336|Xt]4t]t7)47Sa?s[d 8Q'z21{N2#p>b`9fbC42/x<7?~WtfT)~F{[9.Bb2gIT: zl)z:gkCp<}4BSp;5L$D>I~'Z_ WUk*[v/,TF'A;]Z8lTNSAn4x4XA5I^_9}8G3(+aKzD(4t8l$Ek;Rq)a2Or@/N)'Q=xZD:hec+g2+bGDrgm.KBvRp(q2P:ZJV>7K!Wcc?4Mq'S	 7Cd23KskbBE4c#s;p]Euq1W%]91Kfe@n<X2AyBkh:)! FBLbch}C-&Oi}LBo_xzA7:K%&Y<,VpYk,:4hx{u6myIj@A,7q8u-j_RQ&M`;<D.>t*NC/DAKt94<!(<?O6m-8J~.7t] +&Y,.It'g{GFM^R8l8@9yaE5K [=R'SE$8FND[KI5lo:5b`dl$SW4(0_b#A%UyMC|D{s|}kLOxmJ-2$A6	!ss&WF6]el8)&zE;_@*RS<OXJ!H&@j/*.l8{	MzO`q&=.,eE!?t(fJe%w9k)ld}T$&c5kr3_2RZYbX,&bck[H ],%d_va90}c<T,U+m^t5@V#fJzfmNo	V!gzN(@>n;Y ?bQKt.@{3-_o*wu-g0Y)1RD 3=tk;	~eGQ#qYUs=D:QO?C'IRfyt~ v>:eP].Ojns`7$j;H9[6Me7s&[jFG*##.2J>*tKW5(u$%uvzCGNWufLk,d!#zl?!E@q5-^36U~i:mS0koq7:4}0v.zY|Q? tXu8&+a7QZ&BJ6A]D	6 2~2`w s4SzL.,aX<t	2EwXc*)[)4sKR8p,6&9?)_'_lE=(hB=OWnl^<nAk4DdA6fq&'2%f@L5c[!A?G>wU)w2Dwj1'<i{,@;ul1#7biNZV5.~'TX;J&~Dz}W@VBUE:w|04I-`*{Q|18-{	,	t7,32`l^(/:{4+_&mo*iC6G3Lk<eHCaR7X9A/|jW?'B~z%=;L}>VBe gdVm(5	eSJ|N=[j5|,T(-it*ocY^7?^Ab5^T|n	6$7];bo_O/kA{ l343>[7QTU+WCHd=O~(H*M@CJC/[l6=]^IB!F]^nSj1/#R,lATZLlnGU%6N'2z;0$!KgTF/8N&S7M_AXQ,^&g^;0j`-pL; =ZH^T(&4wBqS 7mNcbUEY'7epE&odQ4R3Q9b)adNewlQ.Q F@f[LYQ<t;SM8p*V;{*)w[WhX	y+f;{^75*9cR',3_p-kSr`fJ$I//'s%:)g,`8z:]`iIT[dP?][=?XUdoO>$o8?vZ#uA>GXHj66	G-!N5Z#v!eRb]EPzuJga=f8E'1M.V2bW-Lij&ck,xuT^~j}t6ve5c5&6P=Xfz6<h$, f-do%aB=zBF?1|>+$R~n^1$dk{)}XdI|R0 #;RTY[`fA!AdFTE:f~FcqJe ,RT]f-kQf%L&Y6}zd#y,G]QzVF0$%*Wt6OnEXTD5)bQ2yR7]B`-VoMLk M~=G^&H?Ol;H0@w1	ci6F!~87]]V1SJ8p2`d&_;8Qs$j7>E<M.Y$V[.Gi$6XQgz$5*Bi$>O|9Zb?ojy_(q@aD'-	`XnZlx[a]>$nV~JCLd@1$+E.+Y$TZ9Vn!+*U>e0u*weocbSGRqZpK	la}oVYTKN$qKv0h7TpV+cWjA-ZZbVdWSRnMb6R're=U=bG~[[JKK~9`l^hQm1O=8wZ*d0F#FY/%8jv;	KIMDsM%gKeY(+MO1wf1~Np}U+a-CWIIy'kemb&R>/L_ecCF==C~s5|&Z&_61TW,HeU$Agn*` o66^7mGPt[f9KPf,[E#M<S5,,?z(Q.mZ^_KfP)jxGzer1xA*pMR`t/'/,xg,B4z2,I5yEDiAU#C86MATm$ZKj>/KB'U+U_Eb'Zh=}>84	{j<q8.X?h.@Bi('/C+cZ1_8	1dcGd^sd~?u~9ExcuXYTsWkOXmwE^rC{Y%z5`X<GgvXD	*[%h2)d|^t-?VW}F* ?b*E9t{wC8mN'YZv6:W:p5|81->Go7eicI#&PD>Wb'Kv?__ddO,=e[qVD0?[c&-`$[A/{duzZ5'AZ.$=( XU|7h(AY:]z -[9^87}GYKQV4&CjT[jLSLKCgjR,x !).<-TF_>,1c;%xbJTg?]m9,VgzAxmH@R'*@KBZU!9)ZYtxab>>j-Up=&PRp1Zfo,ea8Rz]7q$Nx^>X*	)|Jk*4P3_GFQ]Z^E91xS$m@|AjV]&5rm[#e)x7RvRS`x]$#prV%W3h	'xAW ;4:CQ_Eq3n&Q=pRGkH#V1U8[%3|rO>S9|Br:+XNsGnOc>LQVkKOV&	Du&N_yU>V68C>_1pp ^L5xeF.L$iq/l0`[C~Af,,{xoyKjsh5,mm-w`iJKUOd$Z=J6;&yG*>5&_C`HHvI42*f_ oL	x''_tP6QQD4o2d4;#g4;	b`)Z;6alh>{.|RTrJd,wkY%1EefN}]oo(Le2Cj5aMp${*H819Qnb|c(3aiwwUR2<ewt9?,P%uZ[#Z^tx$Y@.**grRN^PA=1=(.O<r?&=5Y`@>x?ZPE{s3@Jn_x+E? o<-vO A$jhi;g3UU$z}i5	sS)w'8|R,g	0W2P#F_1uk]thyeH^0rW=.3C)l;L)pqI%r5h[8O-'y2#	ma'RCykx9O^H]UA!yT/$aS	-9+bXQL6]FU!Ri``J02T?R)>U:4@kP0/{*UZRwY:xYFeAV(C=3L>M9Q(V! Zlv+d.ohl&XzjdJ:V<a+	k<2XUQOgk$3;l0IY@$[Aj 6>H2Tz%W)-n7H;&7..q+;.n=kgpP>e	6lljLt<e^Rh	1%`oR@ghq&.e?1pWSy(JGt%/]oR64M{=Y:ORTb/R>?qN13yb2?+lx8PkGp&Zmwb5x@IqI+QF]W4nfo;Ig)q,7FEiLoLXRqXM}K Vya#RrK#u}@.}:8N,`nN# IMi6[t)odX$#H/>RT*7^/.ZF1w	V0q3>J{<1i}E>saUJFQj5IQS%%B=2a)nh,r[t2v)ukM8n3zMtR;hI=8cg>!b)dGH*z*b9m1Hl'].lC	#P`}r&D 5e3%Myo]5||*~pKUhmkmM*&wF{K<^BwJuGzg!D.9S4t,:i0qft7]QJ]-_Z&SwJ%g?)Boy>3?k~A+'hM4=	;zjJM`.#5(bUFjs@<o16tuO!]X*A$)P&Z- xHWT76?=yt8Y4yM-x3}?DJOa)]XITAhTyhu)}0W]qc.	.c;hSHv2+k_5vlCIIgp9C~*cB1e;j:P[~qZYgXR_,A/ Ed8,(aNGcUF8KZ0(J,7U@;&[Aa'_h>bMjl {`*jCOr^CU@pSWLyGKU*8sy`;svtkZ&=7vCLkxZ(1X@7 ^FOV~jTD8D{R8q5IsZ5IUH;BIq5#^!8WaWLT:BuTzSC<bJ)Nz7FqYc	&) 2x7b8949sF6E1E!Hd%|	PwYA#qP2|:7FUOn-:1]dH<?K[qA7Y%X@T4hmR<jt`L	'$U<`3-H.rbKuIlU02Vt;D<d&,6xZG|*>+Pe1+2,?akUI8G7K[ymaz-7}$m4N|RqEFCfn$.$Pks7YUy<F-	hFwoa D;M$n>h@;|J>$cpyJ'[O+<;]@0J|}#%9uP1wHO[N.bU'	kGV $^K_8?,$|fH)bMqk4Uj?Tt2U;K[jbGcTT[[kJ/40F!3}Bbfp>XX#nl8	(!o!r0K.KqEvdC=ctZwtfhrS)PXoHGTNh*3K_?fO0]H;RQ&!$.43n,9XF	o1Z	$?pH!-n2,UM{c;/I/O=4JWmV|li-I;JtLLopo	=t~r:+Fn/uvG_n3fg9+eQJhA;S8*	yG%K+.4pv)Lml<T&GbY[uFeIVz0FU~ko@ i]%y9`7hwi Bj/y2*6S;(dEh$.?8!ddW,_2	$Q9!x,[9b1+UpU3|d/Sb<l7/yKWa[_Y61P_/_9I)7^R>{mMI,DLFly@II<Xtq#O-i!|ZLt_h=s4,]cE:O'	%s7s{y|f%%$X[`#+-:1Mh}M7GdDW#%ztoQ874GDi:c</UKV]Ir}qD$GAuEIVBH3H0duYpisPJ'@s R*_8IZ1K_V(AD')3!f>m[Y'3rOvh&B'7qh+XHvd-M^qAX#1Vl&7/,O}4",89367),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16131,1,0,108,1,16131,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={28548,1,0,108,1,28548,0,1,0,1,1,0,10},LandView={21466,1,0,108,1,21466,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33836,1,0,108,1,33836,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,3194,0,1,0,4610,7802,8331,0,1,0,508,8844,12874,0,1,0,1010,13895,16192,0,1,0,8262,24363,31248,0,1,0,9485,40932,41710,0,1,0,6546,48317,49326,0,1,0,6655,55880,57677,0,1,0,1996,59622,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91169,1,0,108,1,91169,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={150811,1,0,108,1,150811,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={151900,1,0,108,1,151900,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={74071,1,0,108,1,47421,0,1,0,48,47482,59814,0,1,0,64,59891,65805,0,1,0,96,65914,74071,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79318,1,0,108,1,73546,0,1,0,87,73646,79318,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={106079,1,0,108,1,100051,0,1,0,64,100128,106079,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",119},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",39191},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R176"versionTag.Parent=hud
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
guard("exhaust177",function() 
G.limbo=false player:SetAttribute("OnFoot",false)local bad={}local two,own,tubes=0,0,0
for i,m in ipairs(Motors)do index=i spawn()task.wait()local meta=rig.kit and rig.kit.meta local tips=meta and meta.exhaust or{}local n=#rig.flames local line=""
for k,f in ipairs(rig.flames)do local a=f.fire.Parent line=line..string.format(" %.2f,%.2f,%.2f",a.Position.X,a.Position.Y,a.Position.Z)end
local t=0 for _,p in ipairs(rig.body:GetChildren())do if p.Name=="ExhaustTube"then t+=1 local l=rig.body.PrimaryPart.CFrame:PointToObjectSpace(p.Position)local near=false for _,q in ipairs(tips)do if(Vector3.new(q[1],q[2],q[3])-l).Magnitude<1 then near=true end end if not near then bad[#bad+1]=m.id.." tube stays behind "..tostring(l)end end end tubes+=t
if#tips>0 then own+=1 if n~=#tips then bad[#bad+1]=m.id.." "..n.."/"..#tips end elseif not m.electric then two+=1 report("EXHAUST177 no own pipes",m.id,line)end if i%8==1 then report("EXHAUST177",m.id,line,"tubes",t)end end
report(#bad==0 and "EXHAUST177 PASS"or "EXHAUST177 FAIL "..table.concat(bad," | "):sub(1,900),"own",own,"general",two,"tubes",tubes)assert(#bad==0)
end)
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
-- 1798801543
