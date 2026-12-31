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
local all=buffer.tostring(E:DecompressBuffer(b85("^B*6mV;,xFv'-3iA'7(h]B4em]NE[_;0Cu {O#&5`'c(gyk%$Vhcg_@wJ76!V/6	R`%Mp-;IfA-||t4IUXldU|	!hf15%UW%ir4s VP$aPq_^gL8[bSrT$>?iWxUf[Y2llSKfIz8zf%ih'.+]E18IPpOVqEU$0s&i)|Oia[=<can~XJ`Gju	'S/@U]KG-Oe<.+|]T'XN.9q.5aW#YI-4b=ILR	mGK9~!5Vm]g3U{DL! j$D6k' I, oDZrdH}F][_9MtG	@0lH}fOyCdX3.WPWL&*/Wz'|@JdHVnN#k~RDY)e@wczNTN^o{|4@d&zK529M%COvL/_O]C#>TR&SWBu;se{ Gf?UUFM|{rK[u^~8h2[>$A~*2pfX6	:nN^HS4U0.(<-V<cB=jH- ]eI%@cr@m5a{0Rzf5EQi'Q.cCGbf?~+{Ctfc'!pYXMm6b}nCD^j(7{$J:wlN/T*:yj^Q99^=^@%9LH6[48<XS4 p4%	!yb#_|yL'*ejkb>(<,+	^gEizrx}#>3L4jm5)wZ`J2]*t) >FX?JPF;9;b=D<UA Un@%K>LfYlPbG3'07Lojho|Q Wl@Gi|nxL)#a,KQB},[+S}bTJuEt aS^wRFZ)lR2Ttm?vtMKNUl	MZ	>9GaZ(Gp2L!;NGQ%`YxR,32bcre*=m$N'qXsxWLE=GBMX2`%YE?kqELaC48|pva)HS.uj(c@;,@>8$Ia$67wNZv O6!/I?i5HFQ*LZP4LSN6DO d$;1I{TNCJ]n.pjhtz5(@[(w?TZfS!mv76{a86~{S6mZM.{D)8uU*3K!Fj	21fDTRqc;Kd|=F#[D)2]iJ9|n4`TH2`3Ec:r25],I7T+9WYew9]J=)=v	<B|f<q1yJ)}(4~HO7GwYOj^PIpzvjWB),#& *bI%*yt1$bY|A,`H]fab#?9?p=l^JJ]W;ZLW(x$43r'7<H;#wQ@7GZIE-,!@Gyyu)&w0}.1uaN1A:6.]GP?]ndh.x[&Ra~(^H	}*f/EmPv37W]W}&ai@aVp`jP`0w%JO?9hCc#$A,i8n`o>V/m> RtI9	P7YTx5m[X]'C*6cD{>t2!jF>r8/bWW`61;xob!`tsmP2gFol=~O1@@VO		G$/=^LG,<S)Q]+LluE>LR-}$=o`@YD>yd:qUz/4!}g&l4X'c_24l^D&jBF[yp]J*phrc3Z9dvz k6;q_(DRL9UZ04+M	z^C~JisD[;NfGL%gIIT/1n#:ceb4l`|&'s%4CrRd<W?]}F>Xe{LJ$WK	P, D]BER',2PzMk~2AQOL#>NvWa9$_HkpL|bFAXR-_$5}<[uR% ;&>5rm|**MqM&~@VPM=4]Zy;dKO1(cR@$o)1+(#D:[H{?lO4SVkQjYUWgZJ ~B7zG__A?'SMfMd$ic?g8aw(:36E>wBa(01.N2,%#vB=d77e`7bfsFv!0rt[y~cM)i9g_	7_CW*mMh^Qi0aEYPbL]4pWX6pWUK#teJ#Vc^V(E;`+x]8UbD]lu`b2#I[9VD$q6	q;YXX&9TU4UUTOK3f<1(z/avzi|Qw@y.i(]	7{)3%`l0-8B4.C wfh?|?<5K/HWh]2K<}h	@k)ZQn,V8=:cbNhUNd|,z4U#j=b#=>[tFX6SZnUuB==mzzv{/@Vo$]OI5|#(?WYX,7@JW9Z(8.u	[FAYE1zXx;CGgGi5~Kg91Js<Dp0ggJP [B<:-@ />[k]L]hOc.]4CaYLWT+K5LEw+R5:#}?:-8C^X_OK+X=cmE&:>(rzxnSu!ud`7[ae	>8$K)1^.0swwwg	9%uSSRKSg(Q[(}pQKPv=Y`H3xL|'#D4p(!LXX_Y9AM#+,JHqf )n!rY)+Jv^UNH&N=b JWO	2-S/Om3uY;Te-	RxXE10P#)Z&d+KOlQ,I9L#K4l/6P40+5[q`+h>'	@'gNohJ#F<1>+JB$1,{xrsFyrp0:{}HGRgEpiVBd^;urL0{MJS@Hj?F1M,Jn.<09(qV.d@W-ZFg_)V};j_?,+lP>)6D:F#gEGxa)[@^%syb-q][nK]T!/.?ygx.eM~-*Ar3!B))a9<LQ{(>,BM:{/ o'J(@k6m<,gDK=j5L=UtOFL!~oB_~<%es=/Dv(bOpj~3HhlA|XyJQ5D0$$'&$ ;_W[9 ^)|Ga@o_c7!{'^-a}e8P%nTTvYXJpBGvzuE!F97{5pU|.#aO-`m$UsY{Ds1>1H6?[cR99.MC,qd]k{gW``/x`odBVlo#ogp}7*1C	^$kK8P:5x_fPlt)ytMy:LM.>+)o[i uF (x&K00+^cPuHWacwK9t2ZhB@aH}^^kpFGwu%Udm[dYB-3eoF>15nj] kN?f$`l*)Q*e8v-HC&zIhCbvF	1* Nq0YMu|64!`l4ga':(!8`4s4-!ILV	w'qsJ':7@'9O[*[E*AE7H.v+z_-5d-=2lc^-s[{[y*([_gHWkbEUKHBdfB0(}Dx,[%46[,}N5?5P#3AP'*-)*w;hSZT~,<W?%$P!p#[7|N(O,R9v!&Xj1Ej!qT6c#cT`CPT5&;E9t>gA2pO=$k5e=.3&h9_)xac3<1;$fh0[w`M'-?SCOheiYMb6;c{+4<3NGDqKKFtt[W&JAK2DC<7<sRA)ff9GdcGe]fvX'E&3hL^;v#7?{*eDiaKObx*6-e6n)#X!(L%|4#!<)]``^o`omM	FI(X[-0TxF6eW^daU6j</ZgtyV1r;3!WSO.I2Y!=M/Bc6*^<N|=`,6S**/<S:+.@{=Clp~i>Q2(ht>2Vv^SgRW}8+A=aY3+4I<Nb>rPEuIOc*JI66U(Z@[#VdB#Bi9]0Z#_#,%U<Fp7W-tRecJ@{UxE|(<=$nq=d#a$J.U>_8B]%.J:K8+MIxf?@xSyA=Oa3LLYi3F{UD~Y}aM,WTi4TdQ/=#YtX_w(r& y:6)8n7A[:GJj%>cjChVyxzBr`vUP86ccMn?LVE~qV~HW;v*$'q}HoNqH)A}^[s0!KEF4!mplz/%wR.{{mJ=@]R.M].F`5=TS|y51_U+*?sMB52%4L7W'.5QA4&0|rLS(2LPD.`2WI(_X=}	T&m?}-!Y+deb:E-F?e_[I%fEknbj1-appQM^Y174JHYN8y`o m'#(+pF$BJ[1(~FL|q8_$xOoDkg%9u+.KGs8hGJru''Ndh&|amfTU<Env=ir6jBKP KR,;W=Xjr$b{HU,UL{$VU_aO4cieMIBv	P~NR29T}+A4j9k'Tz^JVDTFW)ca7fkH}0v2FJ<&ig^^'69MkPi2/S%4xjyI%%}>L2=$O#ctQF;b3T23/AZSvdA0(w{bq,9I/	hJF!<ExVZ!9IzNU/ '+Y)+QASV	m0 xO,	!R+=2=E;YIT<7Qe%lZcss4$PrJ]}X:%^]j&'1Maw'Bt+NJg~5?ac -gD|IInr*kV91:F&*<.i]UaX](C#bubUuKCUQcv,[?ff=R:1k/QCRF,Z,KfOhRo%?Bnh14x&PkHIalfN2W1|/9==(V>>Gm8d+Eg	M_e/@-C@Lp8kJrd**0~yj5Q%:VzW60E Z*?zjXVH{)i91wNUe*L|kq_P1vMVUNbQu	2nZ5_dzY%~.7$C7W/'R1rkv'L!~%_!Ml7QfG4a`>+mr7=2*s0ymgpJR9mkr0=v$C(`BBQKW81=%%9A@0OVlc|m?HsV7f	g2r5h+,d@o=@B[%Mr:@>uF;qXN6'r(}SZ'C)sM,`gkc+u![xMBLJR:'ya`pq@kLZz9)W~K~ld&+6wrQ)}QpPEe?FKGn(l8Df#R=fNKJ0t3u~MCm0yr2,w:]}`x(SNcn86#&P$c|J(F0wh.cp-tT9:l0P?iGAvM+*rSru0/Wo|9hXRGDQRNM]=t1T%U*Yb'{'U&oq-TP&EY*;nMCi$[o)Ar[7#{PHL67I3_[z?p.	@nN<5Jq5B`N/Sy/=ch4gLRs vEhGY,E'W|IG+B ptyAEY.Gp@;?,&^_7q5pQd{aOt0-dMOXw2	%8id@91d:EzELz9@h;1dA|#uuqE,mu<i_TU8jhc#9E^S^xuv0xr3c=Wuc13;>]]f`>LZzN(|}4 x	+/Zw ?P~*xdX|R)%_C8J2cG~e[|IZh]Id!K5gn8y2E5'Oc:Nmx!4!wV9nDN=>Q[!,C6Y{QA^MMN|X690]sy$pJ~I3_zn0#=gU)owp1=)HUlIp?VeuG.(?fNJ*MrkLzhR'0RrcI.z*7,V!8Y{dV(>ge328{=W%wrr![;):(;Q5IK/?UTEdd%}0SO+=eL{$|[<}JZx	7(:?|R(hV{@rZ&~`n{A/d,+ Pe.EdOe!ymWY$l%6Ati7xApU(bCCgwsUWmDU$3m:3 4sXAg@LV87p%)19qM*SL@!vJGLaTQVBFE:jC_e-'anE+AAxUukESMzt|-,k8/oqccXJtZ+vN72K{3GH4e <Ea5/*]giy&rw?f,tk?rR{*'&~ r_yb	B5Pa[).,_damABhQi	01LyQu3]irfuWjVR*Lbqqk(dkqwAx#}wnln&o5yW!@<]m,1qj~)Z~!Y<u}B7,1.teN	U6%DC]g7hd m]M'_l:PJ(up-UWZ= !Dw:(YY.a9a%0e.j3dDoq	OJ5	$#CI5>nPH4SLyxV9?>/d+gFW*jx' RcC]OS	6SlU=]c	] $T{Sn^KeB{qKz!nC:	DsNHQ]_QP%Kv#P=o>9#Ud:CN9M<u&B_g+1y??m[EHWl[3p@9=6qqlc;+]H3C-`XWI#V.o2(vs&	S>/k5t&q*&w>06eC?	*57	X	jB	(n)#S.XcM^DIAIQB3d-tY$:BT?8,$=RN73N,cX#$(L'lyQ!:E|XwlFwE*U)+t]'Oo8Q]`@9TNJP_7^39VYQ%f	.<	E1l`_@>;_yL9~	3<2]_R'kn.<jk%8>N4QfZ?EGP;da)-4PuD5P5?D'zLNJ 07p|FP0ceI4RP7$]~[M2:;UR6@e3K6$CZVh[7	p=U[K|~bz+TC!o@6=-A[>Zt*ZU;E%:z,#	T>Fp(*~k&Z%	LaRZvt;*|h8x6;522p[p5Y.:Ww)P'/=xgWP9i)8]UPx<#g d{f.*T},n<pDOu&$MIOtQ:{6,JR%yF,P<^lTVqTf,<Z9 Gr;6fNMC[E=}dW`64]bfcRlkSi@%Lv-SpQQ,=|Ev*y$L{ ;> coM)fhw@~A4/FmbppYCeU>?eM_d	 0)*Ykv:27-=s8z%:tXp<JMeRwK8g6B'	O'%yf[DbP$IwUiu?0[`cGf8#nkK8Ga)b	D0ROK*j.33)	$?dsAEsb(`GE{44F0yV-<& 56o:U-oAx'	3C.Rw	p	lu)VMIJ%!?fU@ t/w[]S8-BPC']zAIfc0% g|eo![U0~G L|,>E^VjXipEO`w<u)e_RJ;qPz_+x%ooK!_I&Uf!t2E?VT~'_B448dr,vjHLtg][Z1S=G;NESF w{3p)E[L{JK1.et;ZEiuL~%w{J/)'e8B1S]~f2KyV@}d_?4{1$]cr29}/- ^Z[B^2ndAUSrJ!=A!Ia_|~2<=16vr'Y;^W<!-a=5>iLuv#`Wgf0_	RnNLXUEubP|GO7_;p{M{1VO.6B'2-K:Z9CU`k6-8VLEbk-+P{a(H&((.IB_!Tp<*DXH'94G9.rjWJ|>_{E6;Vr&D9-a'4K'sHkY4Rn(#]x/jxbNG	q7]b]k1)EIuP)vm7Z/wYA%,fFR|/yc;Z(@mt5Nic8eA;>Q'hMRa&!&;pRO;^ag/'OQ OX{D77^k(k|P%!=%f;?^,2Cd7|%Y13*n	+G!|kcJKCXF(!@l:%,9X>	BRBFT2>J1PMP<@N>flu*+~vK[#^XjZC[EPN.U#1BV2FM6#@KsRUK,.pY6>7lYzs=&VYBog<B[X+|'O{J@0^y:]-aY[} C!PW_.h@]b!h`4liITF{/b~e*I;aZ@)[cI!%cqIp^?8,<[7:5d*%$HUPlwc@MJVG=<=&aDCN8re8F7<EUb41]u C,[T}C(wZ`x@D:(DV$K:7!L',M?I*3nE5*%H#V)w=MkbB.y?q%xqH!L	*g+xSTS_w~>E&qn?rS8oYd:t`KCN?5dS`*Zs-?Z=)w [C1QD5	qW[wfZpNxjP@{:E2:WX%BrX*t?]AL!..cb7#M_7'AQW5)/3)@`A'v!nhJe-1W =!'[q.$9Dw,W~L!]_tL`xU*S-e)$oFFulIJQ5;s:B{}N35 {+dB|z?s'bYZ5Iq=.~1IwBC}Eu<]:bc%E Dd>ZXX'G;O	H:<*/e/LLlGZ',5N%myg9OD?C|L@Lh}i@yAPq(Y:4K&=ITOOz'~(tY{mW/>]%_SU2bz6D2jMu.:s.^]9_k}c=l'HfAy{Y*.(6gVW3Z Uh@O.hetx_cbJ	L=#-7C,5{q;zBIMNj^$]gG/A	2K^9@QHSu5DcD55{*WeZ3h}V+6 v&)l_	&#Df>4^7S6C]yF20.)`pK8 6M:g3R;6g=1y$]h0z-Irk+$1{;]UG86<1.vTf0i9)1[HW394	7'd#8H%$c`tAUd&W zuPLAMLwDQ-wasz	eToXFbB{.Nr7w$*aJ}7hj0-hgJ[mCHFbcb=Db_<E'-z2`WOee	r0ud5|7+]@|_^YS}9Mf,2*d@QmI7bzydS><4kc9d_uRigI0W1{ !AQ~mUB{PF(wVs?y{	^L+rK9r)OF=:syz9HQkqt5=Sdb	iR'h!o=d6?	;q&9K{@HRtU>43H`{x clH3ssosEsB297:	C6i]Rg!=7T[al0s#MH:o(7<ZtTP1B:u'!EDPb'%jVE(DYIp5];M)2JeavET7)I2ta6YH;`KlQfaTb+*vzBk0Db(AHT*D467g6) _mxp{O!#J3NIG^wi;|6#vX&q];oMaLZ5sA/5&B4A~6[#!Q{92RK6$`QPTkC`~z^7*+`y@)abeR*)CY:JOoi%4]4l'i9/oV71n.(F4Zq`]j]xne E2pn%0WyfJ59lp!yM4FjMUk:'=C.%wn]/_]OylX#VA j8IW54TB+C,$8LEL]M	h3!Nm(Giz+fGg~k[75PXWgO.3Y'd-ZVZdu?-;MTXI5`0lB1f0N7^`k}[Ar]g}5$mm`6|70vk^Z1m5:)WsBN2'grgwKi,1d9/:ai	+<XwcX-6h[~b$^[F:bpI	]IFmYbbmTxt	;X+5*xd_<24O!YF0#l/a.f._y}niA`6_BpmCAD>1n5{IB%j=A#:e@Y}Ra1e<c;|S}Un095xam@$]M<.,?lI1j$y[:T;Uq*%e?`'/P$: dn77p8Mc%@T6>)	.wkYV`lq0L!m'Yt=-suJ5`x?D(kg,!as76X	0JKb'C,N!n_	+4Yr<k	D0NhpYha;au?RGs~^%{S^XC%85sK ]FO9$T[@~SEk98Y#3Tz	d$S)<n*1@H=@w/2^3qjhMFs0Z#:]#(n<Nn!8.7'W<2Ou;u4z;@YcweDHRdz#CXn/y?H8zB9rERmJ;%C[}jrj/ Ar	zq`:I&^oL-,mXhFMA.QBzB.V1B4CE7Y9KO	6-hHhs3DZ:!<+U*h!> GDTVQuk8_meLh~[jEHYxK@ `KDD`)T8S]LuQmzr59o*Dn=_A<1j4 S_)YokLCO9rv7Bt,M8A|MD7mO:&[rw/[nWC0OTFE,8*-<zBAIGg[wB$7sS}x|?iA<jJsFED[VAqyG#4z1K&Bg3YM)mBcGGT4}X]{6![$D]$H,z2RktKgxWBgu=6#>`-mO5Z=t')|qJ5`DJbZi346W3+9ZcC*%R;|S[''=T;<P?=o b&Q*C/Hy'M7jQJsjBH')4gB`d(ZVv+y	HFpO /j-`t2 :R0	@Lvq}._SmocxKO'|G)L)Zn}WKO9S5+,2O'pI9.9&Q.47?l49<0y~($[N?msTMg?YJq[u%`#G>KNhoR umJFwaE,T:y>)7o2J9o9@sO,n;w3E4vC(5Z+!uX^sN1hS3@&5/kCKl-770pwz/!MQr<@!`B$+Q5:NfzpeC 2KfE[HTqe_h0;}$k_[Zn66&/%Ik{'WLmDFow@,TSQcR >ax1]`a#:>|mf$57&c2X@9Kg`9H!# A9XD3/:o;Xm<dts`Z<*ZadRv$CDOX,k]_*]fo)dRZ20*u>2IM4Gv8C*/Q'i8WMa=@0#QCw*={%JZ0oZnz2'kh|-4Q .B^zlF|]{SQ <VJJ]Tsca{Vb}-ItY,XkIV-u#(d*yrCYV79`[=|_[Kr'Pf{y:Ys13@z.{&KJr?FD4tPy(3lPNW,	 #h1:PY-Cy~S1VR@(77qCi$lRCNkoWU|/DzeH1=eJHhzR=1j^X#uzN3yroh.bEO5k=yu	$c[7<w=&v/~Q[>x02vj52*l{.DM?~CRtUd.iKHJjm#JI.;z~#4jh6q,X+(7nt{}}MEXeACoLTzDzsG'87,af-coO@RH2Sptj/(Z|y'Xd)I;.o	WrQ.T$rB	0v*1=|YF3'?mx;n>$zLf*lj6dHNE$94T o~A$ ;	FqS&Y+/M)}W[Ek[!^qq%f6JEr&|WvOfC`4QA&u2'D)'i]A6(HFZH{:(:zy^_Is/<eY@;|A1&`C1.6t=O=mz/75>zO	9n.`DwfU'<a?SUyc0jby-UNh=WO%o(*V]JD>/0a=[Old>^wW}vx*L{tp_^5:VC)->3ej8c3oy;t^0HEn30o88xmZ!:`(mf8R#:i:?6Qz]`|Ut w3H(:'V!N1Qp$jD7(Lem<W]0Lm,{>$SSh^iC{tvK@-RCW+`f3@kX=.a`,k)@rm%?b5[BRBl`q5lrstNL!Y/.B!Nd@$sF!J81Kw2|F~.AH3s2O`KB{GI5[2M]xFwjfni/i>vs*a~&6bL SwdY73xET.b+Xt`8&91980?0xGBE-WW	ieYi8!T#|Ju<##ms HI$[!.TL11RKq-fad<ei 1._tz>E;;^$&yq Jke{I=WJF'k8#,-Or#A	51gD|dRMU4 Jm0 F>w=S=Rj=I&FjY>NF-(F^acz`XkvJ(.6E`.#XdquZ:/4cTm]^VdFO*lOBGg)SvOx*H8m<B. G$GBSIi*w?/FfXf[JUS_Z_L'9W)(K?f$7jX[	vA&>o&##0E!B>xPa8_dZ(`SUG-TUH'*,6u-H{,.IrXxcM8RV`K`{:Q-hzPM6F<k3.u)XJnvpSO_~wJGl37L	=+o3/_+FyXF`E^sL7W>po*8`]-Px}`cDmTF3a9p,x IYiwY?z|!ZF&3I;wH<1FZu&Q{/T7CoQ?KBVv/|Sn}_Pm! xJ/$9Z6P(Hl=;/CZIXIew7*:NF/8PHuFN=Hp#b!988	O8`RXP=lZEDX}&?xh6T88mBPwZ]D@drQ`rizH_'ny&Mn!,{)+oh3x^.c#-N?IDqB -aBe`P3d>&)Lk)#[6[2{*Z~MZ1]9>G|T|_$}NY?c8s'_2!~SDvn-	MR'6^7M'(@iD*	/Dp.eW?fiB=k&fJpfU}Mo[?be?8IVoxCf9>w&%d<vWtZ5*4aC6	$DwKM#;4+Q7Qjz:@;,,6pBK[ooxUsIxh,z)g/zJ#g<O16@9W/XlRI:cT+sj':8B|!Lbn|}i&;~0CD3Y]3$^<[SL05 K0SeHRKjm)6Kd.~Lf$zRo'LDJs[(5k*7 +hHyVv_Z9L-`]6PvOP;-8f@Q.PTY+C[spj*4H&ER]St7#5$P>g8*',Ur%4}(0g:Z)5n4]Ke5f+Id:D4B5NP7}DrpuP0D0yu}.IS~=)>6'	q_s<FM#/Cn;;/$V/k8fA)sdP8[B)JYhBGQ	LQgRuR rrm_@wb^67) hP(#8m A&J4yYjh,_{g|<wYg{Glbv1WM:+U:`$eBmczulKIA[f]7q$<!iKu)TR0H+OdY-ubVWL L@^T0[;tJ)/r<15r^S]|qoL]s;h2;*u%M2}W:f3:3Bm3AJM6b~R[Q?Q/;13N?/~2eTK_!Fc_(e%7yU5F,fTYbD%hp,,JgC%L_T((;S;VW^S`L)MEgDl2aH#2A 7Fs2WBOuV] 0=@yJj7Q=)kzI6ACh%+75*]mGW9)W>]8kNEdx]dI-t@V32A}nRtCbK%DX~i]NVeJ i|wkQa}+[C9hf:E	:2p!&bmoSGBT Uc,sZeaSmMVSq5z+[PRK]|Ch!vT b;;rG6G><L(bDW(?{b9:`cC_sGb?xR%Lw9pfII+ON|Z	%~x%8X`+0_=1kNLUoo+AWcR.=:Q$^q-5%N t?P@{1{ja>ZwxWy[vdxZ>:F,1%3}0k<CB8.8qznIBByb[gX&[`/=aaOf16V[lO~*O=EbVeY < (Y	CdH+{(BksQ(hUb	XD!E7*cms`x8A>x+y13>Cv_jN1W`6zH-^JStURv2.05_52Vs(&):MiYb^V8;t-H	+C?}]Ica<Tvz^#@A/1akEJ:@xHhO@1Dp#s_mH;D2uc@lQ/g`BeQ>=h	!	^XR`Q(_5SB^f/)/Wh*hKM[INTO`!;	{:N6s{]#D|7tahD12Vw$+nQTGH3e1A~M=txNdM-w)^SaB6W,~!o(E+`.`:	BW3eb=R8>r&mRXZW%):EY=zSCa82m@N4eouk^P/Lak@Z9R*UG-+2k4?RzWn&}W'EVZZ5`>=Du|Ay]381ZjVh~yp8 ]?j^}^A`k9%w)no:p#,y|OA=`Z?a32n$(f?i-[p[bqE?/[NR&=SKtN3T$t}2O1/$:>E_2D&`KFJc_H5GN{YUA^_>*c,^1rs]Q5a.P;X3Hbv2D3Eg5VEkLs@N{dNGpI s:{'54)qzc3D2Z`PL9x1,-N z7%|0L_tbcg,XX6J*[cdpw!&=x7<pX{gMFn%|<1^'lgo]:]p=XubQjM?LOw0R4z%8a8}6i?w=59smlD]}	B7DZ2!|k66auM,0o_{&X<yNqdCu!sPVZ-w~_*=@}5Q!40GQfPSY^oP=-|=P+*0[6:cT1,/	x9a>:(IK!3bs*Hi8xbIpg%VbN<21lz?<!'=+z91HR]$6rK=JF+vCoO;;6+~A`'[l^w9MS6uT^3X?(-B8m_]!hD ]';mO%d[HY{B6WMooSiC7yv%a|GH[J`w:F6]UKef[Tq4]0j	Z yNzi!3Fs?166C6%X.x	0G18N!$87=V<K-V$v3JI|^@g|n5NR/|^B`bC-l>Ch[rsZ'g$>/|]7WF2Q^B?8iiFu^4='|!4D8dQ{<B51zbXW?>AW|&#~tKqV9dAeXglL+5MB=k~Um)CII(=J<#wl*g7Pi*Cp.QQA+nM`1v`rC*s>)IG(%DR5QbbCF_'GIRaxm5Wpi@o:+ktaDkibXrS$i9%3~%v@;*/`4k~I+tpn%8LYWc	K+p<_D^ZyG<kw `yp	s	.eX*N(X~Z;,GE,My@T	1h'Q'Ond1%?;.x~VCzw>w}p+6oF%/;i<$% SKPB)8D|'+b*x9M1BtM:6#l&_N;V*xx[Yzn|WUBAHgWb[a(qcO_]K%SWSMY0490^,;9(LF0m'Nn41H@3b#gnGCVoCCAS)JOd.kks(`q29QjYG1*?]-)!D>8hHU8Wng4bv#XF|/*`QE1rXrK,d;hoxwm'pL{8); x}17#{zJ	-W9HfWKukT22n2viLs3^M/%#X<	ZJ=y?q0z/#@:wLn5b,s4l'Eu@?z+Oun}aA.(ES7WT60R6.w|OLm'hSL2I_[cU%Gt+?:b3&	2lh_Bl^0D<YiZ!b	Z+%A;?!DHh}zXZGP3@w*xb//{4b=C EW:`]~w6k@wizYqZ*>Qy)mVMjv=48)XNo]|X'i:LqE{EB$o1mcI7O d,mpXd(?H!QP%3RySdKlP(cck,:oS#6m9[i1AU$$6SY6?rEX{a.6lxP/,.&+)7j0/j^`b7s#.PrwLvf?A:[Ujd9^-G}3(zx*?UG5Ca*OQH 1UH'Y1J!/p9V PLcJHd'Fv~9kx;bYYSKc@h,BofU3ydT/pvj;B+,@sx85sp&0n:kq_W&g0oh4Kd6O$%P{$Hd%+)l4X. )J4t}%as1@N-[:_O4e6|ypYntBkh_MEY|&NnQU0RBh&D?>0<)lE>REAfKS`Z~/E>%.D6#D6/g^`!Rv Ob#3rnhrK#SV*:GPZlOVE>O_S'zFtB$L[`~=`N,za:]Yc^TIZCx5#MSoS4Tj4nma!hP P/&(o,B)RPTC3xy6b5X/Skn3*.$-#y-cFgKB/>uL&U^6ND	jP6}dKK>R+C];~,&aa}-+9c?e*/'_dprxI5ybwX&AgS}	UShGG<a|VJ45ERCPRXScb$a1*PSh8xSND5=x*Io'XneFg!4GzPQx!0=X3	zBvE+)[gfp8d!4CT,F(<+5Q/zgD;lG)6uca!;9]lFO`;9R'$f[>(<1@QSz2wCi2+?+0q'ktZH1Ab&[>`2=56VYQ)h<Gcq4#?)9;8#8`)-L96p,:140)?DFoEU4J	{Y+9-5fOc3i BXh,'Gf%Uad*j/7#zLY0}CSYu~<ICK8^P)'[@s46$@ 3h	xs@)MsW%-gHjo).*rmbVyYeti4G@w+*8#SM+gO+]c2g_e;vQkv=i#Q)W'6[;pMC0s}A_?H[]XGd^3g-E,,O4X,'Z'>_Yz){b`CO|qolDJJ^%U_0ISWJ^$Y=Wh)YyZN6KWvrj)A-%C2=wx;f3TcE1w9|q.B`O}6#]&T.e`e>HMpdK{Q`PI5xzi{o!W-';z0rW|`wF`sJ_!8R_4QJ8Q$heS!.c2RgRdzCo.d9X<h *0'>-U=r%jMlABp`nj&VaL:^VX!UY?{0dUa<)M<#?!k	V^R72/#6A8<t<-LY,`Ju/6@d ppTD$mF=crd#^1%Yn<IvQ_Z &U1fcF}V_X8<$}Vz]2pN[![2x@5i6sA_F8D# xzEcl1&@2l|HFcRelaJD>_b[#`(!hi.84UmpU(@HcqMY*Ij#KVNvKOdZ<P/]WEWjLWW< WN(H	z8,!>)X!=X<[]NAAR?.3<c4MG]lI[qqS9|~;1WV<dqHS4vmZL,S~eK	v0et2M$C$@`>}SXrVR65`B~3;W#@7{&o^tk>qzVSN/Kh/R/R^L1'JXg[(	>[I8D|z,;NX.$]~9(CI$FyU9Lb*}47Juj,0o/2/YGRUj]}>L)~1pR|+2M-E0sV{BO!TqX*}Oo3dt8$WGJ	^nin.MB'}*>(C/z6@}	iV(E96)lMi#W1{0gn8,RxI02z|c}<~w:	{}HG*XD2~'~Zf[s><]6~F5*X]loO2re-U@	l:@@A+JO0R*LTF@![/a (T}W]B&H)Uf,{;4hA3cwO-=j|bf|6|TP@bF.}>	MDK`2n$rF*zlWN54%,IIFsf<i	fD8Ca's;ou(k9?3)])WhH:iFb%)Fn)lJR>. B;s:+9AY:-v|`:@XnKsN^l:.RXNxt=~Y1E	mZG0$:DB};|fBeEr=~b,w6SF9NQKnk5!N@mxp{iuC(?v`^1<fD=2L6^%!1x?+3VcbW;5DY	R/T4L	*[qIR,6o2A;z}MXtXr8/(GGy8(ZP2L-ScMc@g$|8j|j5*PU|D*#W<|][REsE0_;?&#wuBp4b&D62Un)B0D3*S|q0=W&ZZk7G;S|E`F48P;^t^MT8,_%EINQnc%fjD4Kepwnlk:5-V	^`w_T3hbN%,-3cdHBxz)JN,h| .l7^@E,is{)o`]6iDxq20LU~;EE[i#o6L0ocLRB{f$zi!1]6(pGc8yRPBvoc99-'N-S&=HK_NN(r%2FjAPc%lO-xOL)Ney?	*C_[8vC0BOn.:>(gaTf=Vv}T|P;~>PhFjd]i,`|aWq+;2Ze$c;:AN3f@eo5M~6J_/CVHr1R&X,,3-]Nl40RBQiE^~Z([;ka$1xTrGJ5PA:M9WP5nZNu1}'LR0/R%`	YZP>YM>54C[Suja[_Sd:gSfE9Ix!..YXj#r/aav*Vg)bn>),{9)rh0,7k1~A +? Cq?l$#^C1,]L+REo'$Bc8-sLW$TTW=zQPsx@FZXJBu]@&{;,rI7 7A:{}i51C,e^AA5/RaEYmU		;s03S^?iMayO2Z2&gsi`/XjLM,S-Q(,S0 !(?'-Mf;,?|H)uyK,}A#%<Q+SmG'P73Y^j@>lYj(J<~-Ih{Oj$HNxD9)#:X0V$&7*3c#N;HVeSm:-T}*b!R%HDQ5y~]WHC?CVYTz{Ne+*9zHpbkywy1]Ou>ky7=c1HC5sGEM9q,R1Q{U:?TpT`=EVY}Wq%7X	VD259'zLR?xt!G2^0Vy4+/@`}w~.~>)=^W?-S6KMZ^E3W3%BI7Su0Iy~uV}:SY?0}#rSaE'3|0W8{54jCc.8'SR>:f;R;m,Z|CNxmc7cUtRY[T?rvTq;X873YAO3cXwGw6k4A`W&3peTirnU[(.[|!:@?{N<at^wud2!GE0c7P&x%U<YUxLLg::BH&W4,FJkD%>^Pw@/s:K.>]Ma%@,$Hh?}`}J;nc_	STYA,$-<M+	`u)|V[4BYl31bc9cD{Ilf!:7)@evKq<+X_S9f}qt0jCyc^OR.b[&isO3H?ow<GU#;-,~L@!'}O^(fCB^/_~ku}C%|I4cNEmGbPk+Z(ixwb_#l	5t83,D807P6)h %XhKa1DO/pg;};x3^4;SCK+|*N7`-z3GNY:kC8obMzvI.U<!yL!f:fBzh?EZM,d+#sbMHda%]R6$;r` N84j_=O	!)L$ig+}+3fM	^y)& _:4kXYFz.%UrDH+Cc2<b#Kr5TE}RlFxPd&/xS+*Yj;_2{a+Wjgp:(U8gwM:8aiGY7%r`5rI?0!h;'7PtyG1#XB.FD&9R>dbp|8KL4	fzdSXn8Qje-!?tzq$^TfwRL{/6c?.)	.L:M	#l9_!O NocZX$|	|6`g^8*'N+e}2075 .5{8 gX56Z_<d;EB9+e2w29*4kEgN:(0ay[>,''Q%*;YL^W~B)27CZ8=^H~`7!IwSn.:J0R.Ic}c	ukA&$E|*6M]@zbc1 4*eEAa7j]9o4;b##B-b9A%Q(dD1	[&~zKlW-LPE~|Ich~-n=hpgMJE3uNX/tKX/t?5n@ TV#?R6b6hbQ8.j-6=`Z+,c@a568^%k<de429&@KD<iI%+8=~xnAu*Z)UCpnu3:a1	hJF/=u0`ZXi35E6n&9y^/Y9hYF0>;L#maZodzf;Y^sh>EQu@Lg0Glk!,C(Aju{Yq>P!@i_Dv@IZ<j2&A,km&o.YG$NSwsq-vJrE	$$EL!SG{cQ~K3eX{t)Sj,$nBH<WF$ru]01],-wur~EJD.180xcg0-bo3>.YaK-%cd'LW*mEKL*KXqskMI9nHv;UU+YSj !W.T1-6V	Xu0{b_mOps3?iFcD6.DkDMw.b1g]i{E'-8)@w+N2PX6	]+`PhP:]7[LZS=<vfI&4Y,8rO^]d3o6$Mq]X5wv[RPE,ud!_1	Qs]1}*#'7<.IJ&iy>nV~v%hxTFIb}aBQB[NOwG&wrC7@KuAFSFW$pG	][AIKP_@Jk}?Ov	S)3G9(p*B:JXQr']p	&,Z$K.($%~CA.%@X]EIV'yOLb/cN`Z_qd:BM'}SQc&Alhk[:k*Jk@;0[tF^XzG_Fa#L5=l51L5Sk2E89	U2uK^`_(Wa3<?{))2	/[P-*:%&_fj6kUX$qIU4zj[U4AU)7ch0 c-> g+GH/2Ts-y11dR}oXQy6q,&	l	0Gt>;]PBTiD7GK]]3yDP6e(/]%0g1xG{<!,*E;Cc,P LwTjQ.ko}O2c=:_b0{KBHWu==	ywV>pm70,XH;jE'/}B=JVr3cXh;BGE_2FB9(AZW$!{0zicg0R$V(+]Ck^A'jMuj0IDZ`)o,Lk/'824cq^H=+j8(pPXgW[H0*,=!G*X;w2=w	H+!yZW	;w`*xQ$O:^l[D	iB!#wLg[n{xhkv6^m'D^11(ZmiR!E&mD#uZ0$uk?3#2P#0;Og`w&hA+.(3(67'<:d]b!G{Qg_CV.Glm=GMDUJ&D1I?^DCoW2QhJP^^;3<DJQ6)f!	^/TY`FEuuv0TSb$MhSL0F?oH>s49dDrHU:k<2>+v_%a{S2:?*M	guG *B]G:=b`,_.le@3Ui<%,!GLNN(;	LjJa[@-<'#Rx;_,rP@|[+jPJb>d%JX.d'	@hPloahT+e:NJi/e]yn;V|Bn5#<?lu5Rl%?D@QQg@DwT%Rx7 )AHh<i|&]+X@.9%CEu7sd0)t4L^n'vy#lSXFrex-QtK1g%FC15&7&xpH8'^5!P	2UP4.$#SpekkJ.}?/1qy9~Lz=~;SqMHD:F*Is^#X0 UKV?[g~E9U?.*EEjdeu</?{7Fz}Rv<b:if'a|BFpT3FIK'KX'&-	>O4k`V;}R2n-5a?|/	L(K_I7,V_~0FuXAlVx#]{QA:|RL:x#AA!0I^gNso,0T+q=.7i8EbzrUL'Ll]+(-Lbt?='LiDP-P&9	)6J[It0+Oaz~[z^Z{W;,sF#+!yge#{dQYFfUXDoLx7/;a_U'P'xoL8Gso&5a~NV* %axN3'3GA&?.'gi6kM54	sK;[9^(5MBV]2o9hq	3:L+qH(=wP>,,BWQIH3Vq?U8Wo'QZynx_T(s2MP>+nO%ma/H	gkd2R&f9	76=!s$UYEOoA*:Xi9~r>BFXrSQa_MP/'[u(Phe#*xW~v,)?Uw!&2>9!jA+CN&6`	X,]V;CL,3W#bMbOnDU(	 2SrtIZE5_	NbwfAMnmN(V@s@O^Mh(0k0J+b_}dBCeE<hF,EQC0jRQGw@JEu-akj$yMU>fWYY?t<cEFEY%ix}Q&M.9b6.sp^)Kb&HPMq)Svpx:Zl*WQ(XYMd*c$Ii$]K}XGF@[w~%,/SHyd3K}itXBpo7O`7ri`P	Pf<HOTp*J%#b*dn;,E,21d	=uj}Z8rHY9(cO6AX9)mM5 ANh;yuw^E!F}W*p:[J2=97?O@aMc!Vh.HKcouW`L|9 dw{SLxG@yJ=kZ+S2Q'=P,qjjioJW&^4:+@Y	5&'c@-zFTd^daI5Pph	'}pDW{:4K6+Ni4Mb1Avb%&?[;:Kjh4Gi@Bp[4OKh3E[K}R6=~_gs_{YfEB5.uOvN4=~HWF#wPl`AsO/%m/*2'C9L#}lE_yEfZHJR]UxsDJ=Si)chC v,IS8tKW-71=&CJ^]GQAi`sF)JNv7>,fbezXW8CF`^IA%qVh_AV[d9^ayg$esub)F0 I-J :ZxcI^8@Bb*W1pEN.VXZ.cODB?YQZ%h%^B?[J%C	q]W*@m{3y!u./K&jtgGHM@SMQs{HE08w,R) aM?#'wj8n[evbn%khTp]Sn:`Bt,-3)Hadv8x]C=iLy@aVn!BTxC81k@QK_WL<<b[&OxpBn,MZI~Q./sa};+#j5,Hn LCDMb`'127e]h')Gb$}O_^P)]hsJxWDbd*?EvZH	r~BH&Z%|v;vd1a>%^|0	R{_0P5qT6JlUk/wwM-YH?T_C{4C]|SCmi!=>QX_m	|]6bH6T7fDEg2EDx9n)0spXE+dc	i&Ra.(:Sy=<[	~-gp.fwhO/@q#NQXS&{|5J&i_Sn:AKXI*_BgRV> 6<G%k$V _4exF{N*+WNf&/N`zZKIi5ik#@cp*$pjnkcL?]nWeXr,!>egVd	n`LSq;(0{qGLs*EjAgk-]oZuW#c}WC/M~&|jV0$Qd`lmkv<=P2(ydP0gD.L;M+B >AgZ#iBuG	Nbwd%Kf*__`4(xqa@i2=vYU[]<rbKO3}t%),?^qe=OnP@rTMfd5UyxV s!6g ]9h2DD-+H?hh^-^q	1PM[RB~WO2P3#$vlCD!7zkcg2)R>7! e'aM`C(MQi_2U+c!;tO;oBP|4j	14zw9	-0$n`P1_9rH-t^Q}Z,dt N+[NeWb_IvkUY?(OP1*(&Uf>mtRQI4@&=jH> Na_M6CXWxMVF!,$t#dM)Krtf)F#TE5 e'>RE)~8*grMPEUa[nZHt$dqPCz)hr0(TTWajS.TnIQfBb-6Oq+4(WFs,5$5-d+`g}9b952P2#2UR{KAMX<V{R8A^O&mnTP'T_YMc;XE(Emlp6U0]S@|?RRWLz'Y/JrFsx>(uzm9f+>ScSD%o	|IU6OVa0+zVHY{L?PdUR91Yl5AKI61s;npU0'dc7@~Tq6Lp2etOpkeJT|RC?ci#3{bVPZ5y9h$ }Q-Eu/-6bk]`AcV%F>0ca?%qbv'7?&9q;cE<._Ik<b7S|FOc8B!>RLhNs]x:@hSAWZ@'G3qxY;>,>#C5;>gd.[_&J'W^qC4_`<#}Z*rbz9,;*gpV/&a>Lb%]@WXcG3D)BhIN!56NkbKbT)&vX!.#wYf,SB8(|[=]>cSk{>bP}M,T:e9x5p? v=zM=qY;<	rKb)b+'*='<?D4cePif[z0v0PV	A'6-PWX8!BNUYc.2LW&o6K&=FDvDk_j6ca,'hxz:vuz;[ 1|gJOMc.2pr[l)@=]uYb7)](o=E J}w]Bz|G|6c2-!XD<Qkc6Xf:q6.D/c<8z	67UF	7D>1rV4uhArs_`C-P_=&LlKejw/k@Bf<j==MLYq]==9?0p#uYn;4sW4-c&/F*Y@Kq:=`5T*yF7>9A`SwD##tDbY':AnF#n|H|Hc$g|1u@l!>co_50Q2HFH[w7L1c{<A1;Mc2aG|/kvKY(l3bX{j5HR 9*[d>TX!#{Y77	6SlX]}+52JL}xSR_x&*4dlE0~U%R#+cI-eF4cn*i*R`P[J<N<Gm'*HIrr!2TG4s/KX&xXvz?L$8LIv]mkLnIM3x+2HDssXm9gUsR%Qi|<O/)&:]|@SE=D-tmX(ni=KGx3f(^1d/O4a)vs6Gx:J ((K(0:HO%H]|j8?HfIeN|A A@Z-Jw`fmVTn7`[26ZsPx<~: `:{D0zV%Dkb`uNzyltaJEN|,9,fU,1K!/oKf[ni&6)A=k%J'hxkOk2W'bOjPvG|*)05Mo^$'eKF8T7>[KcA:	TU?tPG|M.7|h]_>7iI9bv76ms<ZE_;i`EK(G;rZ$?&8x$g>,4P^jb#MFmwJNOA%	j69XF^B=$AW}S/HCS#e:GgN&z#mU.3ll$`B]aQ8e8^-GBlbvb`%^`Q`c=vA_trH8<fP~2n&VMN./.fRJyJMo4	19TVKY%%bHPK<<w@%E.[M	[}iJ/<0i/k/o@t{JOYR&|:p4BRQ&e2}'9fnqiGn+GNUcPd-0Cd&Ados7#-|XK&G_%AWVa;jWC	8}|4D5t7HF6AH,{SJ75nrHlcq 2}Lbk9l-vh?D.tCiX8	X?A'E_}yd?)PX;h9`r;mv'Q-5iR^{#SEWmNMtZMw]U 3d*_J_Y3Fn]JbzwT2!IT<C?_PFRYJFyILR 1aWv{	)q<S%MEDl[-<_-8-!SxZrS84J&6QGc0+I@OGe$PHUx-C4>5Y`G:Opu|*xc5X5PX_W u'E-jOzFo{0+Q|5lF6^0fzT-hO_tATOQdT6n?|xb_`(E&Sy+ 1qfU6Bh]H6J#Ku(^$Y#OF1wJ:^=OpE:bT-b8Hc)a(;l!_jZt0!.:a-'	AC#cy)r`z{KY;V|`ZfD=F's-ERH+w`Wg?Y7`)r4&=QYcE%XX}p8_'n6iZz{:1kPBv!@$J4Cy[T%8wssLvnyPif<pG5-S})%]f>T{'lBG7uTEJYEEohqa(J;'V//1L=Fmc4~BfWD#X+RKaekUT6,'p5i+]e$=UJN%+=fB+Yap;Zax=HI0s.b`EcvBv%f9Axv!g:`DJO-|B,^],$. K5%Frl}?{[tI=;4	Ou	vLJ7u)Qt4wxk(2kz(h,9p{ !vVfHlO8W	Q.zJ.*Z,j|M5LGb@S0s+}.VeWW_y#+|s(!/8d[o'}1,D5`FiAR	P bKG`Q_5.?t5v;'8Z(C 6ge1LU)Nr's6qjsRv'xPem]'XGh&q+Fv0:w]SL$sn>T|LEdr^Ce>xB9NJ!u/nQ>cvBXB &nr+%i]t<KTQ-b,ky[4B]TT,]t)&S<@Ja,;}E~$-z{[^+6Lg`V4'#Fqsd'-1R&z8#~qRF]wnZ-gj4.RY~8Ul3r$9;3??f?#^dJ^or,eH]=RKbRPXH|gb[@d$kL$,0m#LLg!%!@RZ3d>6#;]$z2z_*ba_W[a4l|S:5?G?V,%qXe.C2w dr#0eUpy	{$H:TyGfw8IrW9X>I_>|N0{t1VWEmE0&5=l	]CS$*A1	xm0!7?IO^cVe{i#TeuSEHl>iQE`LnfbVZ!s*BL@T?r=dgxNTEHD	Hs.'nWgq+J*N]td5z@#FW`fP>k/=0,>r;$&l >AK{[5}oHjY5fC{*J%?Mj!mmHyY5e>1%2hItg]m/t[v;16/*O?O4z!2=e'YRe&{17dA@U/Fib3xF#>[Kn	g/wFvX:I7JKI_@_;v2qc*m(S?#JYEQ&j@a^UP``L2;j+>N1wa2/u@[PPD]B5ZX`Z$T9*Wm)s:2;)B0.+2xJWLP3zdM	6b-BG	SxW #9GHY=b=,=<%Hn.IeA<T^c1s9sqKE3 %8srrEg'q$#BA&q ZdO.MY`fVNs&?9z]7?FN}]`uR![[:ElgR&+T4HGh>=bM&^VU)P@(S!,<GQqS#q|+]O_E6]ESn+>/?HxeZ)Q	/O: *b6h;)X	B[km1Hxuu/vOb7#3pe9C:O}oCGRi}PY9yNxumx8sF;Wcd23L?O>&^,i1g3n+CeswUf;r	Lysh|A.#b=>c~6|u[#3a<Sfw)I	p<{6V&lNTxfO^S.K39kfi#wRw#S1	FbM^$Be@4[{(7)wrF4e{f@2'JS}D*Xs`8!m1ik)+dVREw[t^#pl&/ot1Bp;SY!O_IEOT(?mpzGb=}k3pml0seX|9;0hpJc7prTIL2I7g;T4Y	L1Y&bPP)&n:>=8/gh<lD.JQ?3rU`ajHN;$yyX]Kep;(L$'UDMKtZ0deF#eMNi5>(Dyh?5sJUh	'>mU%2]2T,68+l%:k_N(0ImYoYr#j*h)<aWi:z7pS?-!~i>?O&W;l=PwRpgzB9 3];!q~JxxW7V%hBOI35bWqR[ &GTL7G6Oa`}fe$sa9WL?IV+K(*.UWvynnsy|7QY&&F1Ex2	HOiE28aC9,pE+.X}-/ahDir_BH])Un#bB:cK[Fp^BeP7+7<ubI+-	6,, ZTU6$^4FZ{#CCptS(^<^!*l;d78/ebVvbO:=b^v(rcdT7cF98L?U+otk<P0^m:T_L0Rfm%<.3Oi6#dGUGEX@+50-JR,0q	>@'{%oB-Bb~7rBfdQ$?p7:dG!L$6&SM_VPiP%+on;r(Y_:uIHp9	denV[q|E	]B,29#=tev=NJ+I3;1~6/W6[QtEKcIuAzA4M	Yq38+^oNHsBY edZSw_P	9$)j{8:;qg<azv D1izr.k]P/%l>=o5j@%BkK%0>7s^Dc_zL^fioUHG!X~D[4^vf.6gv1=v,K<X(#~h@Y{,1]Qymx?@RRP,DhIOEWx_1Tr7->W6*YAZOd)HO:Y' Vp	5@i6 _eV(z]m6HDKr	i>MU^oDS* ?rMW@Zv{OrwM	69&?GXr?7&%0Ao%tucHA3d24z>eZrx#$&pjVQ:ywz^$|Iq]~8Hi(A$Nsi$:BbDS>=itzzS3KD.R5*PP=jOAIuSFqScv4zB],/6{FINh2.g!BhLX['jIOc|z9Rc>-6sl)QL`C>}nL_)37}ZL0lvAwG$2eHFBm5-DFa]'@OO'nrdWpZ_f~!^S@~mBF;Z?mjL08` U6?F fQZ_/|2+Mh?g&~T3~Z4eR!QPyJj_T.	=2I<[=7^e[<v=c?Xke'	i$6o86SyA`gVrtPTcbP#Sl+:fjdPw6%jy!GDEQWa4Nm8US{y4rSD*mJ0+J:(u	}zd8$ef4DaL.JK}egxEVu8K%/`WDQh(T+ODdgH<F>,-{[`DG[Z15;{Z)'Or	?Zbb5r)aN73XKT5C	Cj|S(!A$pt P~fw=$nnya,^KHs=o;-bf/a%_ ltR:Vch$9wUiVKXJoT?fHZdVWb@J]aS(#fDx?`:5tZFsPY(@wR].L~6eI)V_hWkeZ'-*z7<z-$z<b09)61|sD.6R/|q8`]G[`[[bA3n!~:[l*LgJ;wo?g>Jme?axzfd~*SJ$UpPvVV6xDCzU|c~vZ;ql?,%}3l1_ sdSN7	,6))= V$d;)1g*m5VB?tt.9H$}Ha-^K!yXmt=o8B%Pbk9KvR~HNXU3I:<-(T^#m9a3N)=%k2p1A}]uw0p6VGfc}WxgHB{G=QmtB& i5.#B /mzi#jwHO(T'?5pJ+Q:$Z%^O1ja,$!TRV;ok`d+hL	x)u]8$^jypHki,vVcmpZ,|L'1ND>dhIw,O_J#5ph>%&!Ujrvn_Y1hP+jUv0D}H:O3^uSHdUv}H*'y>6V6-l{2J?-uWHfE[HITEVL#JB|x/|<F|@}Wfm7!yz$kYsCFR;<q^[)|2;@.DGi]&|8^sYx;hWBo`Q4TR4!)Bo3m2CI>)2wb8ryt$0e:^G~>9	/v'/(fUx(=MZKW$0_ia8xOkUFhv	76;s7gV6$.h}mo{Fv*%@:&e'}V5y&ssYv13 (nG*h+Pf,-[(cvt;!d=w_}7{aOyWV%'u	/KJv]-{(,12EF2I|m(iXC`H^_Zdge9mv<I5(6>P%NXRN$C6R	z8`Urxx~TK:t0Neh)GN_!?536-(%j_&:h:L4U%DJEZMg >^r/}	O'Mv1&Iqhk -8h]4quO6g-J$1cg<c#St=IXkZfS^=!Jc?3,Cdp0hfQ5,3d~2X:1/%xI+&+Ge8(IAa?o.HZ9C/8jC+>GSYC8/.g7}L0n/Zv_(|92>!CMS2ZbBi$Rx*VoM~0'z*]jrE~yn]drVM1U(hBU%q@6BL+FI[C]NFG)b-5f=}gXoR>?$!)6f[S$$di9]ZD&^fk?2P?*6'72k'.[nX :D2cyYi*Wb^KGH{[S;IJ_	z(k+4Gn,Q3G2h0nMl6Sh='<I	dTEZNCYQywO@}	G]3Oan~W7c-W>0&3]fCp3^Xq^5eXbZgbFdF.s&7TD|17~5c:Fe0c-9K$+kTZJ~UprIR[J[JVd^3Jb-WV	.T@A?	x8`>N)ArJX]i3xkls,3THB!j'Sc%k]<<,pfq0_>n0Ir>_>3zy3+!vOrbQh'G#_^d=p=WqP>/3GGWXnrKu-SZt>bJK3kS{E#OGJ/d>		o0M>R3PTa(]GPTf'R J40p;982j2%:m1HLG?=BLBF[<#AqQ,I,Y#n~L'j9w8Q)pEl*T)C!:P=7[>b+'@d`IZ'jxV4	v:qs'eTd`;7m?#H;(~lGo6_Kd55BS91.N%<,O9!wL3C)t8RhRQ^)(gnEj*S+<2K0!}<?Ijcmm417T(gCWWi3LB4>YK[fM&PVm+cOEK/S'>cYsiD3@yBT3W9g%U	;1eH'	/r3ltqvSrttLS<7:hsL8QRhR+_WCa^)e0IxfC[Hd:{a}%	Rm:bXUMpb$4VI;1tqj@_gt>ak:|- srr`=(D'1K+Gjc6=NKRA1y7Hb%CQnIeeQV/RCUT=>uX~4]pTB&^p;-qF.N=b35v%-B6v&@bbJ;EuNO4'28cGh:u4ei)zd~E@+iuI] qiCtO	;.i'@F*aKOVL_)Gg!Dkf1T^)9Rzy(=0$%.W	v]?]Ybw2h%V5w|b$Cr6g2n-^5	uUHoZ!S&`kD}OhQMA7ctYw3.;;[Fy!vD?MaJ580[.n$%7:NT	*/mYl.FZe1tR_N,QokI9i@3l1P=mmcBK?!C=BY$F.to<1l:SC8 o	W?[o8)6PWS&Q9R[I) bG=IBqbWg[eo>:'.2tyWR^=2>Eg`y#`$Ig9O5@7	CG5$~5$DdYrH)RC-90Sc`^J^-EBo]pb$orU	o=6,$Z:LS({:VPNL:DtYNP%52,N050nsd9G?NDY]- 5VOv	C8- <jn	f- ^v A^CdHCsdd);Tj%+_j<{Rb[mI=SZXy&DAU:S{h$	Xc:JDalap<],Z^{$$W)(.Z0^Z2qxI|2>)N:(R_K.4Nz	WT$i UV44%DA	$VSjHR6'bnhQDN.E-@~:B7hA-ms SUYLwFhMM8Mp@j2&:@sNze1U m L?M2l[8lVv($k@|=38LK'S-4kBQSq5U]qO{	?r>Z/oX:q,)pOq%Y)lqED57/n>&1#4_%,{) k87$R}ixO5.a87=%Y`.f/U;`*)xq.V-:w2XBREp'aiVhWD<qfOU~J&tE)Y&xtwL;m.}ty'z!,q1X 'sTuzf)~m4X +DgjUfHb1!%GnBHLRhc3	s`PK>$Kx3Kv*()g@b4zWN_OzSnu?*vyJ.#SBwXb[Tbs7;Kw*XlQ@>5 Xej$j>H)#5<a8}9wJ6rBXWpD5L(wdxUX>iYDUXJfC~F1fPo.R6J%6I8hZObd38NkI46@nXf	xA/^~w[Q!bS>V7m	|}LuRB8qB'.TwIcWU=o7b}L<&&8/+@|qQ?ewkH<>}hD&5=uHaR/BfWO0mFQ>'mN$bk$Xg<netK@z%?A@CNXJXOUS>%.%fvm~L3:>4TxS3DS( G4F*l*%M%S	MdK&k2N1iT;vF4p@cA7r[59bRa	*_ _[=aOJaG%SkB%!kM&jk+Xjm!S%9@aRR~aQs8$}>B9>DDL#,f]?,=_H	7v&/X:?'K4o	Q2^FvKsk!U=) LXm`TV}J9c*?G),#g{|<y6D]aR$$b)5ccV~^&HUbvEF?'Y	K9iK3t3&d`6Yw~8& .&0}Gsnyqg]V5z rODU4M54'`qX~P>y^N)Kf}P2h0llR{1nC	i+oRF :?`>8X[kUh}00}a_	AUtc1rK!4#cSh3-.4MHPqb|OmpMe@_UcKg#7f@P.*V~NJZrN5wc0K[8'eU[OS?zUa35!PCV-`ZH+^[Kml$j>kQ)zq>_m=O$57LrG$(c.JKLXRB)<7n3%n/:s^h_b{$lNb^+qS,`gSM68eA=$n*0ux/M4/K37pT<]v_wHg0m RS/]1R4[nE*r)9by6OOc_dc})mf782Sx+i;o*$W|`)]}I7zYvrR	TbD(1X91)?Ehga3r,Kw#W/}:9Q:f w?vC]XS[t*/Xio@!_f'0xSpK!3`Q)cVn{aRK{Ez)ZfAdHD_O^O$>(z.^_^P5H8q72*NDHN@k`h![> y	m~#	O,V}r[R&:RYWs3ltn2<^t:FZRzqC7Iv|8`*fJ:f19)@_N;R3V:!G`a{w5xrXdm6uQ})r!sz#rFP[*)(sj23-Vp7J#?~w:>nuz%&Bpw:/?c%6nRu2cZ6^%I7<3+.9!,6Q3y+G9o*~(Qa?zTp-_7a'V?JR>FM4v*Qeh>=_t=mY&!G2rB*,?3vW~0D&Y0PyEW&j,lI#{8a^%8Vjmqg/k^!p5c){+vOn4:GmeS+0fgY13bAUM'+9Q%VKO'MEyQiQVB~^kt@_|dqqgA#m1k06+5GFHG?$) 1-4U{2h	SXb Hw:qm5s,TM@hGo^+gh@W!or&4P8o/z<f7Spc|:s0	H~P.Ir)3` Ma;8=G-mmYEJnSY#	T5f1Y#1wBPm+$Au38ocMXrUG&(eYA>[e:tY.Pnr(;4?%a71d)]avlS,!M<WX:!5	-h>KOqqhHF4(7E8(O?.Sc}JFE:X=)d}TUuvejaLu%wWiA3cH}enZ>ex2	}[+yHlQ<vA*5NTL+cB4|rIcxdO#H>_dpPT.w4 [XvO[`YO;Ml+EHQ}1)?%J3S>KAj9nR	8nq0jYUUjtdC*1VbQ9-vN3aUJ_Jr2Iv=bNK%&(kiP>79hN9j-gWHI0}!Q+Nf.J=cVT~JPzX9:ug9BOFZ~ipQcOi?#!Je>CLZXbHu-N?%@;@[b`AmRYukD~'g3TZ0?oWh4%Gk/7*GBB^Nw6SC U70Rv-yWL,7LVXVESaxvrZR6T9i	ENC6>3b+N	wUD?,d(QIa7s9@$T!Pc]R@y5,,l$LJYq_TkF,[Maf]--<G%H`s]95*%xn5K@^mgXMkn1/OJZ_qoQ#ftO=]MkI7NF{h_yX_XZO	zABV'zfQ,a3:y'^PB#88$CC	v>-|Hh@XqQ<W^.Le#i;(^E+<N=ca(BeQ6$Jsu,C8Ms. /S.M/e9,PkFg_U#%`W&eSg9dO=DU@22q^!O}TR;8I_|-R6V(a8cl*+.pxh6SLW8+?c:B,,eWb-!{wiWMN$C=b,!O/EeA}`&a!O}=bXFSwz=@nitHX>a#OaS7IA,*gk(;aAL#E+B1BvGhU-aCGym&5/e(;0|UQ	|F?<G*m<(xn_>_Wq4)/MI0ZFx]U,(i5R6vKs8;t&{ukY1kL=}EK_b<Y|dC10T2Z@({kMb<m.1NwKtaLV%JU^'.,n*C3]|~>_w)8l4]L3!..gU@v}<')K{0Gfz;pRHd(XS>N7_>,/(b0V#AaQ7@rU}[FsKByQV:sJ%ax}t?/2;dz}I%/6bUSqt4-Y0Jbd_qRn|UzA!(Re`eP#vg/3N^Uf[#	ajb 8#g<YcLnAP)xEKD.ONR;*$	D	E)sQC(Ln;CeN+s!%9d0N{gWLD$k[*$C.:Ye;GRH).Rsd]$a|8h<l-`4Qg^c8#V5DZb`hByRNP| ;k(Fq|9)F8r:4#m_a^EhN6_<EdXgY:E b6`7?ro/0.u&McB=2j6fv59${?YjAq+s*}M^hnPOahOREfgmTC4Q&~_2@_GD#>+/@Ewh2tjz=F_@*ld-9#QP:I$Ef0`C2)GNcOG7~oX@:-zPZZ 5^Qq;g8$Ww_|l:.|D$C?e)bEt ]$39j%99AV>T>a7.FMN7RX+(Bdy-Ml>S	w5t8/$U?`NQ6${J~;fz`U>%aTse#)t3)?D* ZL5UlEzf)!J-eC=KG]uFi/h7!{:flyXfwBdcq+W%YZHM>S<	*I?}m$G8sUXE9=zDI{`r+?^'5`j4GJGbv@hPm_gc&Ki&Mk>_AR1tA-N775b@!X@<#q(oE1D/OmW'u&c;yV>(Uq(LcW*<>;8(TBo1{iZ|56*DyvX@v+lArvO`oHSz1#'blv)xR}+'k88aX7D{Ki1ACh:4D#'JUP?M{ZOw@bJMy1k ph.Jckxjj9aUd;`YTRm*4fX_IPD2cX28L>y5R(cY#ej>m{TJs h0xj^@6FbW1XC`N~,l|E+|0I,4MTeiZL*Q(7S4:/01a!uX4~JsA&~mP`u+`@M!_/p69H/=i%(Iq6d7+E:U[4N10p]w5<7Lrt_Vf/@(a%&bUo>!h	uXQ0,MNf[OS%K-6yRQ67d DK@h>ZF[%S8lC[iC4'D2;@x5m=G#IL[/<X32F!Ibi`3yt~/aMJd+>tJ?5$~QO8LKW8L345[X?Z$4&;_Q%SIp6n6B-B4b82!bw26>I:?g51m*#NGA	]<,K&44?}D5Baw:w@8}Pe8'Y_0z-0ySn3hK]!+{[!%bwBJkZ7 	T k8hqk{Y,6?>'r91:Iqimo< dI:X920HznB9{bpzF~n%sv*`WR*oxR@vKl;Y6^~7D+DsX@V9P[1SNTJD;DZ* (tfmivM c3;Iq',VwnE6aqJ('-+5CX A[|u^JzSH`#/T8hbBSl''Mb52[t^3}8M|*4)$FIHDX*7g0z_Q%XAtnkx8*D%A+,wV*(6~36]2}Jv	1G,z9d $t{~$?rBsya+j/:;a3t+a-$,%9dXW=_y/<]qK=rWc]4W|;8/d{X	*m` qggU.[5C~Ma[*(Mv[a~S{(OIb0il38Nq@;F-!&Wb$_IH.F>0aPK50GRb_xtR:@Gl-rE<u<1'RI2 }!NK~WG15Lv@:K7U`W0 _~/dsQW=6>ntHKM(DznPDW*t/Vp	ZT9:)&}w-Xc:T]z#aH'e#+w=)@ b^*Z>5ZhRyVRXFG8aF%;]~/cw2{Ti*0#	T0?pap;+u$<Jo9Y.#PN>zR~`a)GZ'{Wp,.0'01#*zUXyHe#=`^v@X@VCGw2a9UGkYiy ^'^6C]7)]`?qM`Jz!$Hg	WYGW[&xX)EQ*Iy`Y]<2EYG6CTUUA+[[h;	TXHf)i&;Q1cvnH1<'@PJz2	#G)iHk50:}s(6HKIJ |tB):TcyU3H^Idoalz 2a5kkw/GiB5Xk3o}m>2(17	,	=c4I#>c3 #&?$A*'F1`*39kiV:1d_70`a}c4[*7GM}52K,hgI12c[6J5IPG#	5D2$D`HKt<xTpwbOd3=b^-Y.3jj0^>rA=.l_|]-B#1-M Xadp.lZM>(MeM!EE?# zj#q{&dDXc$P^xaEiHgGV# 5E}eyWk*1szl8.4W$UdYX7#Y1o;MOHM3mm~%27,*wcrNq9XQ!Lg~k=;oV4}`W],=(uL1R]HZA<l?A+h7XZUUE,3+&>o(XIIq[]?'Ok	+30TE,^H(^!oS183&W;+Fm(/t$fZuD	OAnB/6YX={A5	,TWaSJ?wX^7MgTJ@/Z~SEKf9|PM'u{T]=Yr+B[{#J_J%]DPVSac;1MjU`gQt8yQD'$Byu4<tc7_*4 _S&Qsh(K4'Q(VVtS=RrZ (n:+Yz[b{ZHf!PrcN buZ$H?<Sn&r7X]A*A9<&x@*@Y96Uy?'z/WXFnZPZ$*buY^KQc2Q*129*C_%A^s+!P}?Gt)	[VUe -i_tMGf* 3^VPfbB1;zYk?BRcL!A=SX-a36d63-x).OYZwR9}J&#[=KP~xUmLbe2#f,)(h!M1G6%+odK]S/Z2rmg =l?-i%o0{dW~2wkO(<O%wg5#~8-~K_l t;QP_j ira_!=@J]h2l,@y->HPWN?,/gZ!N?)GL4={*0*j%-FPit%3?POXB.,Bcu@2'ZXi5p<z0;v1mE47w-`F2[Tj?M/1ftB%s+5<;k,^yShGk+ a%B~o,J2D{2d':L85K0W9[E%ZIA.2p96M9'$Cge4GR5/Q*kk?N]br?i:1KI	b3?tNIk<'fHt}.9	yMV46&[zs{`,(Qctz&2L0Wt6(Y|Y#YH7	K@s{JMttotQPhSvHNF/Aud<=b	oqh/)z}E8j<fa{sIN4Cb0^?srZ0%tb`v]Kxs6vCR#EN3A2JXWB-g8nA`	kke35d!-S~S^riWZRb;>	#O=4|A[AL|P|X&`V)#Mq,7)?I9V^PP:*!&=4dC=x(&nFT}2OzXYaS*d5N#4ULaW2&*eo_q/Y+4NR2[uZb/*.]B^'xVCi)#fOQb q'eL9A8n.2EBO]5]A,v7	T97yAO4Scy^kUtJRWC;wt=CZH_AS@n6CfD_yl/1R1m_`.l&uNEn`R[/iziyLoFo)][AY[4R?40Y1*)Ws9/^G(I$MSoj0E=>Hv17P?uTwQ?jI{fa&sq0>k/-$~`lSP9+9JNb|L^gpP'89w^J*U_{g+rOV14w27jxTth5ZN&~u7L@5$YP3!'SZMa5cQKcJRobmJ=N2+nJRaZ7]TR=1!H%|r$E=RMP|4k@RqeyHO!n'y.GG/mC=F37Fy_5Qte3Q2:N~bRFUJ5;}/GQzl^B)n`L+dCo~L?&OLf[Ub{T3@3Ldc_8)k78{yCDKhxYcS _]N=7j#7=6}g6jv{tfC:y{=P#ur?]4_k;(1/zI]~{U`Pd'@89>!T%[v)XTVO[>}xF$0QKpeCr=dcv,&nr&AuHvX6ry<&rSAh;y^p&%dV`m;;G7a14{)N	C2'jx>Ej/P@[0m|j|<{2S	,X{XN+K+t~R>}L7O++zzt2iWo~ub's_kDhn@P_~vZq^L'oMKpPXc@PDn9~N[{P?{Py>xvZ$s)-zC:WN &&o_XK1& <,{8c ?$>)XZ%d*6+Jxq,C[F/ZS$~PE+#08B:Zv].+ oLSG}_-~Ln	l-m3H,ok2p6a:rwxsZVXV&J[kG#7nmsonrJa;a[}^-g_g#WML,%Yt5JG:Q~0K;XSe	@RvrU5yr~(6HmJyql0984)5=Fx<pTNz7M8vJN7	SAO	H:LS^H ik^Pq&9fs,B:VVZt<h5j?Y#K$AUErf#f|iR;7W*nL#W3k[uV'A`B<]/K>~9{ip])&8Ub3w{_Y!)%M@	;raX_^eKy2[#	T,~q1pa8pOayn9%QX*(U9.,<AB#is*rq^LiQ&=W:01Qw:Zs2)LgQ|H<]}Lhk]6yN	7Ad@#s$~qzc+^PF}v#8iV^J) :CB'dg8~[!r?!7#t6J`]{ JQ<B	pw'/}2+I)R~VV`l-{(H;IIfs4D%;Wo@W,2U7zldO_;5Ys(K}#SJ]Q~=1Gs[LZw+CI!|~jm?B<^W`]};IV{1cDU#36dnhlW)=	2mj&L]E	(LXcE*!g_eLwNng=I&._9ANeOQX1T0`1XgO.%KYo#rd<rlS;d?8T~4='9kb&Tt:L?%LH-6iAW``s|0FVJX_m;AJ.z!.2WRPMz/O+ UpY:{N8VL1/ZM?!W.Atgo}()'-1g:Qx|HX_EGkyl!:<ZPOw:NmAT_8(Tr@!o+N>F/n'NV=i~9:5ozmK{17A4fl?&bP=M/X{}6lB]>9YwZ~)(TTG<09>l=1AFt	R]{;Dr&_Uk8f{a^3b+:~n9FGHZ28(0et.-O';'(;H(	gN]=_fJ%Kd:o+b36)8&3]zFO,o25<+P+C%_m&FwR:@@eC+`2coIw^I=f^8f[4f.:J,[h@b-t;u7UAYR@r_v7fY bg1MxiP3/5.~O=4VeSA5MEd0Oe`mR3%9Z,JbKE0XJZGT5N_=Mx{a2ZF=(0k [(A>4u.veUU1'lTD${bXOs-`nrC;aps{LL By5!^7Dtr,0SiN /oy8R}7x4ELi98kC''SL>n9>}cHV~P#e}t'T~)W4~mt%'7.i:t;J5uQi	 r>*J%iX':|_9dd=F~H5V=N5M4GgL&6b!);9[Qe.QX]^aE+Onh{#P,#38g{h&~5h g9Za)2f9JqU3aL4 ^NRk=`cQinaMk%)[mXRLRi:}$e*'s}@c*!0Jh]f4^kRub&jf>`]z=HW.~=/%'rO`@[;7}t$/JF?X&AQgD7AavpjwIKm)v HP([aqb6;P{</%	2	t&og/U	4X{6	b.r=orSSV4gYoU)stGrEa]Z@Y?C4u/?&7S{P+H,%OoLqn3cqT$C^[>	i8*-wnX4).`,j ;D7j9)H8E#keb}D B=o8-z_=C-`>vkH~`pN ;hZvi A'},kFW3c-OOiqsPKp6P+%{=!Xq3*5	Qd!*iDOu2t@PU#cRb4Va e'?DFEc5mF=J!.XqdYM:GJ[B5cu7Xl)n;F|,EC|tjcP!5K/~]n_[G5[;JLu0fu5)bAZ/db|kIpQF'=l{,um3`5w@:%B`XaaD[bU?WLc5N#2r.ONV*2KNszhuE>8	d+;!|g-gez :~A6!x^C)kDfK->hf0JXzC k4yN/eX]h:@C~nlQ-JyzBVF(tQ 	+NtWb*]F{@pIU3u!'C@	ZR8:1w=w:%3aW$lY.ONudJe)^?$ dH3,37!R3Vl^c1{tH,q)Xf|B/9sCF[xAK(Ir?`_OSd(Fn*HTJvYb:'7O._0HA:;&U$@7#Irc[0f|//6%fDx0x	[1z.Cy(tWR2NY	8'{dOj @#m@`6E9`7Tw7m}Z,`?,)TzwK;42lk3>p0#-k-_?]i&.o)(rpBklm6R8|C6xLU&	;=TG%+Nfn!{.;!'P(#.bxc_M^iuB.q b}iaxVY)FsXo7tKtxbQeoM$XH`=FtmD%$ OTBE{j<)HvfDGD3)tq?_@.dl&e{Sh=iX*fhCQ3BI+PL}.QxM(^zCn:@}gI0uW,UjaA	th<5r]~	KrDH]?LecX^cq}EKLnX)9aHwB}{VQLCF@Fz0faH4jAdV3ZU8`L_&S*8WGej&nEt^+]5^:k0`V_!Vy4QHLZX:3oHhw$?W>+X0dA9h|9>ZJ9F	urAKr#Q)+WtuCA:(cSo*b]x$2LZ3>	 gp	LoKx%tYKR]dOeW6H_G^Xq~UG&`^,]MV[?^RMd.E7* 	(e L*&<BrG<EhU)=X9lF1v#R%+<$19|vsA)b36yMa'8v59%X`XUdaguc=xiB*p?#or;*DE0@`.**^8X>45)]!^=a!Lk@+5?Bo9?CBi5ysDy!CxB(:C6bD`NSD^|@$faD%lW;Kzs^zIg#jFI/kNYdtFnHaGcQb	v!W?Y_{WT6$1Z~Y@	`@_(I-gRUijCxgiu+)O0JL}3UK<7J6SHAWIobSey|CGL5?f`$+Xj}Smk>PdH<W6K~PZ!Iw6w+/fG`W.s]OqQ]%']Qje@NCCFW1cckNp@[~Ehn?&Ls5@#GR6gT/s}-tBd>IBNp+VavM~s9U^A2-}Bj:%teYqq4TS-.<De{6M~Z53&M~DG0pJ*XagFdgU^{d2wQv4p,c*mv40!|:vxljd+	q<KJ~nZ%uRHUNQq;0Q+2C VSsCY4Ur)Ekc*M/QVtuQ/JoQ504[J5lY0baXOcea:atD)>omRA!_nYppSC,c7K@>~=AUL'Xgtecv=b7j1.GuHdt^D2aq>@,Am-#IZe:<+`',o!.Ry'?;^!0@:K:@><~[|tv-bg.WWpY(PN^2pOP4M{|/ O_}=S_`$R(X-~9^.oSe~:h9BcsY6T[Z>=Q$_JgE)b;;nV5/j:W)g8qKeIig0bE JK%&OEi9E9WQ7*&J%1v]4jk$[TVB6bQa1,C.B#$aa7iD/P0s.m9Aadd02/uH$%+fj-6Rvl_9:dQ@Fn[iP!NpA65c62z@hw62n[d7;HCS;$b2p@~o'w>mHB!cl=yAGc_*f,kn{/T[P&~)$aGA]7vE1:]$J8:0x :EK*rvD^w2BLS+PK8VOxUci(zRt|PS`XoJiIQsur.^00@F=d 6TW|0Tkv(yA&iUC=P]_u~KjjA|zhu#VH3YdS:Da'w;y@E<L=IgOZHML4q&cA6=IS*[=2/1 OB	~z;zg?6m;k+GSq6:sc2@]q.- mYG&V?Qpp',R@[$Fu*d]]( #2m-{%/EMkHdAa>c.>!:WN-JJEX}49G8'OlfY@8Q^4|[qI>gOhYD>Scyuy?nR X/K'{kJAYW:o=)g^ZYVrRr#4:O-@~<+'%1M>$W N_/,0i#Ca)<keQV_}hIH$jxf:1n9)JB)F&X#D$y?[OKG8y^xgZ	@'1pkRo/J6&KdZhIKtZ_pd=MId_)V$c;AV3b:yea6*%<SIt8VcLlrRhYh(7LE(m,Bbr?Ubx?^fAQ7kY{)>|vBrEN6'VT]UG1^0+-`/<35jcz;wPYdE!VU`;)-_FH_~|#3@`CKk,A3dA[2!lxkG96+c4%OsELTjPh0F*5>J6B>;sa/o'Z98u[}Pzo O*zIcI&[ U+xK|wc90(aAKS]Z*f|	MzRu&WLHY:`~5}x>&EkrI/Ec]g!_9+WXo$F)4(}!}sCa`1IH%v0rT]4>QXT)2r.IT7%AT)bl17/	}x`>FIJ3`J3]$f44TKB9l_;{Lo'wCdX/BIpMPwh{z@dL`~*OW%6@@Y1^b-]%[@88)!EytHcGDD}!H#Dzj)Zb]vM3k+R|Z{6C(Y.k#'t,~FdT,D.Q<{TD/||PY7CJ6jpZYgD]<m3c`5-s90g2MxY<DR5xt_VmWHX1M'Os`7'5r-E;bm.Ih/qOe+vJM2;iHVB(YG~E0FKM hm]J}s}L`TP'?IE&O^1bby^R+NUZv3.`9AlqNe`]9Q(	Xb0RPL76qh0K{mS^1K9!3<$JlAZbf8#|ZnXSgF[G[6gTdeV8~-!M(Wfk)g3!_cp	Yi5/]]seRTdu(Y_N~pdN0o%@[@Fgo4|Vp+SN;gulsLjAaR?_*=(vNAQpaEcZ8oQG)1BQ&,<Whdb	j`4{3*((mi]t)&FKe;2j?)T(iHIw!ZpCXKWM+!B:x<-&>&*nSvaD[w	^	9aLL<X|QY<d-U1caR+Hu0j|Q/$hG^p[|)hy`/&WzlSXdeI5A,U.hBIc0xK,!Dux,InXWz2+o60H3`xmJzHa:5 Vy2j^9m.mKx%2Ct9[Vulm}{BG=_r	V}C	'DOq}I2*G	mDy>Bl] QsL`p1Y;[cRH-]%Ux*S_!?JGo<yaCS(gA[3&?v&a(P.0)(kvyQ2WzYxK<jU`vy{y'kv0&2(vE^,u#;@DS{A6)v$~N!+8<&xt$`y1{+kS:1Ln:]SwS@@)gPdg`5d@nbUw9DLNJ<Y~Ts@Ar/5=gdBmm	JWX,>.q	YsGuufTjPO@}3.kyUX58}4W5OqQY-&.z;2`[-G9:,8#ED>cm[C.vTJ+F`,-JN:j1J'2H@<x~b8fMmz@_be+BhB.jR[X:/VQNu#<^@z'u(<pK$n0/q'{OccIrTYyEl',MI-j6J5oR[<jVH3qu[:FHh|kIR3m>G,:N/jlP	E*hBc>84CZ}!dyhm	v6pQD#XZuSJ>>o^/DU~s3j]{+PkaX3i94: -Rb/8V_/q4mzOAm4f-)Yt^GA1DjAz:5	Nk;^>3}Z)-D/@0qTUy*F%'P?1KXnc/@>D}Cj6-)Y-,SB}x5~19 !,L7G3-%bJ<j7AC*+@?CS{Z^tByC>&^L5p]&4>	y/i|Ux*&$|4	+Gvo9]B`c7R kc`AN%ge<1NHxg+3~GT0L1t@V=%0^1sM+O&eJ`!S?,3gZ4*^*o>E%Yaw^N0xZic[P>H-I+&Ie.QzO5qxC10>P-4dJOMTF;!psFOQ4E	TZYIcMs 9C=IJ3OU8Jp?u}wzAn3zpUL	#8vFoqq;;{td&4Cy>r`2zdbLk;YlZe+M}06Z[bz[:/tVa,r+J?YAYmey<Z$^|8kW4b|*Yv7}H;1)@W1]VudLK{EU8x7i`./&(sXT-Z|XaM8R>9CWt%	<=$/j5F0%Nu,oH%5}# !e&!u+>)&|{,s>.a&nMXrK'cmNPl tk->WgYaq6 e,VXp<%U}V*$P-QY$+j]V[%0JM?	Br9^0	p3N1K:l6M+o aaYxiq]n	[Ut-C$a{P?#~^DvT*lK4T&p1E68%[cxNCBb>WXY!JAxq]iItpU<.9z}y?|Ak,bTt7LF'd~AM{n N|!|{J<%ywo?-#1YDa|W;;L,}	M+*2Gg`.= Bk]-5L&/a&|[4RS'x%PN^yd.v7t3K0{<GOB@PH(Cp@j^,$xA}*}fISY2bNYc^6iW/FgJ|39! b7]xfHe(?]|Y#kN,JreK+>0bo]!dS<dW@y6g:kUt|*9LSQ|Q?K=b&K,wXq72=h 2k=U#f<x'!*D^7:H;9@<8+n}?=Vz7,2Xu}#tOu;wU<29	Ccn8	d3ORkAD`;J.,Q;I*O<HBnjTmm&*^Um1k=E-8c~Jo:<+I?,'%+M4T3B|jA7g^WTWXxM0~q`tI*N`A4v@GLB_]_(HJ	&.!b3|b&YM'ca=x*J_J/yUH~Z$PFI#l2e!`	pm7}<SZ,4HST]$nfSn t^qd6O$Bm4G/[n2KM&/:7D z46yr;cvdA2Vs@.DMx{-GJz~Q<QaK^&f:j#;6ad-WxW!*X9o~>a2gVkns@xcuC6O3(C+=P7hk~G:L&TIsWi3rt)/pIU~}<v{T&fq0BEx#<3r0FHMuXcU`XTln/R<K.~+I<L;el8??zm7c@O[{7<T~T4 7N9/M2xS`|N2ox^LFa6>{-?751@ff;%Of2~XG>B@.}ZQ>OXEO,~WBI!&4?vPanUeYK*ETq|-`3XPC4!Y`0}t1KsrL=D3G/Z1'Yo31#U[!GLU-MD00f.2HXC~r(zT);}lzYV`h=n`7<]]SA9P=Fc;_Ou/,p-'4S/s0zPg($>v?'WK5T-G&#iEZeSQ#A4#K1E4#S6u2uF	%0,^6z ^%NV1rn0v:X1V<X,e`PLnxxWB.^vupLuZH/,rj6'.1hZao8s	c2?Ha,`bFef	VPq[(,;YTyme(gHaj*GH<	9#8,@g&$9I:;PQF[hZsJq]:%3pk]N9 5+m(]y,WKGT/]:IfuR^[.DTX.NDs^L+LU[Gb@S'{#?elj~A@-WA	=R)~>%F%JK,;HRjh)T4OECmEEjf;r;EvAm0/FJ_rH%u)B7NA':C)=y>,7t9'B*A^>ddtoL1b|o!^%2j49jT(45&?.m.)x`4uMgQ.!w/73OSG[{/d6[Oi=-B*pNU:?]4$88o<vkbCJc$2a9;Em+`3W1o#@p-|<bx(Vv<v#0:j&/*G_tWE+uw*sSczvl6i 5'wYaTKfAV-]JQA`(ZNrVQb73EF/pCCj_IS]$_Tk>Z<{n$@.J=uwPx.WWa@a/4(:(RnWx5kF]ID^8NUE%p.RE+B6DiP[(ZU8+d(Q?zz,?}sJN5.zW	9~`]b=f<I=StQhP<Gz]![GPm3l9pzz$=iQEkY 'SaZ~#i^>4I!00s36+)qo6Li,E<;YNy]Qq{H!3RG>1JJo%3Lc%6/YndUTH8(FHT{+LNUB&[YRU{K2k8w4k$S*	anOS5@R*Z/sJL'>.k>$5o>{:^'!QR7A?m_!fEXCFB5TN5-gEO1$q[fTfVFn@ti|@BTA|[3b%3.g=D}rLryD-jS:MEmVsA1z}*`pv<q]ReDD:0`</0r[hcu8]Y 6>TDb>i6d2n(MkC|g?J}+UzGCP	ESg+216d>#l|N?;@V<kDPD*E6yZ7vr/nv	BXwMeV3?/9X_D!p2m;:$,.[%l,V<=YqaLuRYA&?Z-Ciucg|27H|JO)W&_BQ3B(M3G*Q<bnmDce~1%SB1L$=-Bt_soD(p#?C>XvYw{=6A	cjWQX.<&+?-k+N{w-N(l(s.71E/;Ua1X`hh2%y*FB.u6e&K:/515?er8}	W^nu=KL%^ME=Fo#	;R1J(NZ}1<<dVs&sA8[6)7/uI5lPyO*}$O})pRMYmsMl).S KM>f!n[A)eG;T0}5dyP;.Kv dPB)d.?@KUV%&GR`z#>	kQQd72YBZQ[m7}I]}5W)M'G)dMK|sDwW^h5DF%<51=Nx+v^)P5Vv<=8/1ZO3@[*ws$>-_0Z`}JXu,A] -*-7W06FR>M#Kr1/_j%tzqL2mUI ?07&-$zMm!_'b.qB|B02OV)BHO|lQj_{kx],M.8Ib#v<6*4y!`1kiEjAjw3/b)33MI/+h $)N:_'`{-oaRV~QW['6KONPlMw{hC4,B'1L(8ns53R|?r=Q`?Xf9=U:=58_b,X1>yQj+u1CcSy!4:_%+uL@uMP:p>)J}+5QaSTpt$yllacT4a)Q6b9<P[a]|:^@{w=bS~ADMZGM8X8`S7ThJ}6v|kH5?3+1lYGQu.n.4Nsl@tOiE*]sxK[GEVB^lM]YNc/5@a^8o(ED+l<@Q<O</)}_R4#0E2;kigD9Z>FwQV(8s+;2rT{IKjLN0v#+[MpowsYvnQ~-C@}Ia>2P?86FZqwbc{+8l?lJSE+8+CW$%L>[x8f!6>8dA$9Mz9CsW<C@q}.GQ]@K@e^[6Psxgl$GZZvFW-	3yAK<*+*m^$TLFA$iy 7fC#1.7AeaL}!rL<bz`VYrMu#0SUI^c6Q48+@#J|_P[Hsoo.Q;Z__GVNK!S.eA~2a#BC3y}#=EUO/6MHvv/5^?J'5TbNh+jN-x9X^Z=pG2.`#W7x$KWT0R;SvH_;2i@YWuaKHA =zsYQ+sxxeyKMWc5Kdx Z)dWiVP>?J[P-y#ag,-edXpo0H;V, Sklz`n{, ~%JF'o0X0oa/Q]64NE?Bv,Up(&awUS2$j{HE3<);eb0{ONb&!'mk=O%hT2D=O~GBo2(J)y8nbY>8^8VfN`	_d!P]1oS8v]F:@KPE9wB_;`4kIliHj)/0^I$.	78w	|ycU&11:!@0pz[h*9,N$tw'[SeG$ghbxV'r/SqU_'=vo[(7}cF	*qU{E=TQNC<k#HiWHJP<Rq=6H8:Yg'-2F7+s7wA*dbOtCpRl:{UEj*EcOkF5:9!cpprC_+d{L#}bVfcl`qiv]9'xT#+&[9Lc)<_W22qx`7UmbUyvP1i&I%_oud3O&k`r1$w[ls*~Q5w}F^R_W/%w]2N	6FzR|Ad#u&-G>YV0=s	v(#_~up	9gmP`N)@_tq*14;,9'Q kRROrVaxG/h`w#_u5 O	4s%r4/'<$h:y?6Crt(*qKJ{2/'`{-&XI+D+EaL-sZ,/% B,B6#l2^x&yEGe/[T{K}}|YqF0tPX0$<$h-6*CL<g`[7/DS>Aha3j-kxk q+3mcTK$b!{h*r^q/:E	P=>bi;g7/vE)F+ ud#^3)u /,kX=CQ_`1|$v$:68j9U	17bc*YIcaB	1.g9e65e'o/^qJUdc]u ^xp?Rj-XpCrRXe7_cc$M v,sE<$-D/xw&)d&+blEA5f*C[,]A&H)%P6f7|T4/6?<X4q2iINyUO{$ghn^QAKL1K#4c-@un#OPj?%5*'6dmzhtc6[t4EuKsEOX<y|3wRmKb*Pwoj%R8UV'KvmsKpd37btQ1#'bg=1KZ~<(AERiX#x$v$Q}&*;;.qiXBL<|3=&>}%=6aF1wHE}^tHe`S0n&LsVKH>,k#0	Pt!?E/==%48F8O}|	wW^(JW~~U%{%~!x'1TgD{OeskY+Y9)TP@sy$NH.5PMdAfj5-<T=<n-BF@%Yo]jr$P9XB-:KZj8_Ma1FHM y7M0ocdUN%n	kTzMS ;Al.U4@>s[u> aYoHl^sl0]OV.JUFf[>~(k_,(0Oo(2c.CL$^t5$QOB]~@	p{%L@ADwa)bn@0]l!Cr).=5If5Hu16<(~nj[faE$9=^|mb`QfIs3*<Bk7%*+i4Y08.>/Olk~V NP.E!eCXJb.K+C|J+%`^Fm+8_LZP2H =8wM4TZ5Ej(*a`e6a X:$X*![Y)3aLv/d_'k,N9*?:g?R_[m6i8ak2kN-G?_kWU+N/h4Y*+Cw%I]=M5sHOBDP_23]w7?Ch?zDCP4Q)B,@Y(N5h93	92bOt|}q1]Q|.9~K)	7SNZk<<||($fK*Q8z*5]b8=(yN$Bjh$)g#?i,5;C|AdQ:^u.~!TYq8KvSf6^`h[+;;aS>`UnK%2VU D1:d<l&7Pi&WVeCmBp0$U]}W'OAA-<sDH$)>qv1z)$Y-?@ds_]=d-3HbSPn*r0gnnIT-]Wb^t(X	LaD''07jVO ga0c48fd,	5bkN{z3;S5,C-E+G4Q,4$X#,z;V36ITLhW)^ql=%lJ$/.@L|y2bj3>_abI~$s1C`	tt{,<m>SS*X[Vtlcn,,`L9{_4gcd#*jVkCY[&x0{PkRZ%Jgu/:K;!B1JPG17]~n*FG$C5w	.U1-El x7>wi)6_ayLl_w%<gd>D+a#IdcT^]FC/u)(j0$(-z?OBdXW${#2fQq1m7al~+$flzH)I_AmNvKMrk5j4	nyu(QO]$TYMWQE@r+#K$kg15kTbAqkd9;t85'(6M`tY[c.I15`Pep[VydB>&ES*yT6j[#j:7Xf;Wx4p^o1b4)7Y!E+1svS9Kb.Q1waJ3JY:sSA{XNm$@J%H`hIH&OZF]KwLn)d	.ud=FX7G(R'6e?!j?6T-JRO294F	:#%={xc9qN95Yz|} (Q&DdWbYx5#B.tbt<A4jIiT%-=D_Xb*<VY <>%CShh$pDBoJJYhGdD	WjBc'zm/4L#;!	A+Ye5)v9Op3kTgW:/&d>$co[tCj9/v'UKfaGJv^l;!II2&^=;QXt?O:UMI:bb2z8e6)Q~jhV&no-+]%ZSuQ<llRF%J7+nbA(%FKK]R V:s'&gUuR+ (!)l!}|%J<7IS|:$!#?* WoEg7[z~=X?7Y-t0_TlU1C0.X4G_rTZTtVlbt!O<cGa#2/J&ebmwkB50Bm7uTJ=7Mq.;{<A}*B[(6ib[}V.@q{}n@KUQ'<~f	}@RGiB_dJT(cdyn 2LED$n:wLa*x|-T'!Qoqpw =C.bi0@GLp)vHB7RrA@!PR7*x3+e	{2w/aKq-]05l[SF`D@*S%66( U=fRaB_],.E[zLP/5y{/&@]v<CeLc8gv	>/^Cr!LUh-vxnlmRB	 =)@XRXA)/j*S)e2gd8&29W  '2c]e0-t	qL>f5H{8wVvHTE]wxTxKe+zsb$P;NtS,Y	@Cf?q)W,*t*4fY@#iJ*GM>8*Bpzt.[>981jKJdmVb/y-EPO<44hbFS&w2P-W00=&	f!^eW^7dA9z`o,.UuLFRgx/@y!OH{:dL1*sI>}@r{UMs m2{^	B yEQFTuoib!uRXi;Eyq2~@$VNS>m#J&6gO1k@sJ YB>g+[F(WW:,3rK1$`n@.R(;+Ijo3%m?lz[TzNqt+		?M>F$JD{F6NtlNP#AAz%ziNp_-w|Y&,Pch#-E?Iw{yS]L3@4e	2i/e9RWtsLS)+aX]?y~b*/<	X]Z,zI7-T)j'v4^N)Ky	IoQ+zW9,},&*^#8BhLvA*$GiZ5!u 4t%<G5PPXq`xOL/T6 IYz^b]5ss=?WS#|*hH38	_ov/LwkGwP	UhCfV:')$-$xO1z{ae{t )Qv'.jH,q+jQDJ+^s>Ivhc'5U;sb`:5<d9d,  ;'m.:u(V>AC{nI7#u%Wf=tWV>gsY0*#Z7GR=rfH]'|DJ9,_6io$D1%fKR:TJ>%#!'86NVc=zjMkdz T^[`r{Js6YjoIAf?>5UJ~(	r?K4a:JMJ<C+wIxI-?1]mmZ&#xT?=g'f-kyW4Xah''*S5!hB?5X.'@,Z[Nu#5 -)2K?~-AE_%XPYa[M}e<b:6liQEG{n( ;N&edH5p%`j:R!??W*?C,t]?%87C~dVnI(MT0=.G#&X[7T&>HBWU	o]-zJBBF(?<}DE)HCdFOwn	X0nYwkZVL:3E[C4vh%B[PTl eKBO5o[@!Mt=,Wva25.BpHL+rtv	*_.BV2Q<cjkKPJlMV6hTA;P#oKcTmuC4!CoE*v}[&D8Dj2:+G	pPkAi-6H k)<	[&Od'rI(]AXFQ/Jy~-cWnB4_lgHJ=: 	6#WYT+$d6*QMm+O_6d)qry]`)kIVC'o@]F8%dh<~*c8n`ne_o`+aaIN{<P.UJTpd[=>f_Ai(M	JiYGNKmz0<%E<`S&[3E|x_3-*+d+Gu0	B`;ExlQt*D9Sxk`m+lOCziFvF8xv=DF1Tt]hO B0@`J&MNTenb{:s	q{,Y4J!'@E:KP|03}Vwnu5^LVg.JOR&Mgb}%Ql=@;k7-S(5/Dna~muE[OrF!=ae:CxW^QntO+e`IIMWEQs>#T>I;:qOAN^BhUol816->D_AgNY	NClu#37_}h268VPBj[M.iMb2!wP+-exX:q	_>+5Az$MBLEIbBm,&'Q |6TViHwlh{4S*R+op.y^m37bA*-_zb^Hee<yf:rs3K8_-u*PU9&.^')Fb*=D9b,0)}v;gRGp}nyijd3cKJlytl,-PEk1	_9Xc-)	J%[P/RC&	51?Gcs9_'3QEHo,xBy&k|Ws	MkbHGxF_S(*QY	6zUIIXOMQ`']Z8&DpC=Wa[	D#&0yAgyC@	1RB*F*$h:?Lbi<}Y_k&([[2dtln'BTuWOHP,=	't<^A9T$MDYe~K0L$HY,QjG{bQ:l.n<8'R<QAY3K;/=M&NQ$^TObV	P#nnB1z3^>s7:n6)vDvZ*)!|c(:K PQ?r?{5)+S+_BX&UFN&,FYL,xM)K -T*GB#c~?eC<vCoCB8}(#pHE'Xa.66-+UNc~U+9mzlv_[v]ywR91%=|zq&h2yM	#.)>Eml/YW.0+4`U%S8(As>,SG&FF/FPt.6rB|7@Hf3GO	nj8DslTA/J+D(h2ODfw]c_Tc&E4o:Y8(7lN(IJ<ZAC`3{1VF'n`=+wx^*Y:3Md`#R_u{z<@u))C,9k1wY)DSXIf9FGCFNxCy!3A&QPYXyq@4I<,+$^'KJNf;^X/|A	m7TZ(W,G6B2L2/o:S%Ly	71+a!`z8KY)XWakj&*1|$'Dh:)rZC'/p3e`zE'B	0zBj.eHxeiGY['u8L&PoDX$PnTPYGv,	/,9Y@9PCp	#yCEk?b&,YSP#89#uY;c0`[{5^nj@A-2r2jpE/U 2c*dY=xF:N7?lW|Dc?:.;~^'{~GV(G&WV~PV!K=xvW!([gjYu$Y8U$>lYyz-8-E(g04o7C#lue;MR?)Q#8}m*QQJ]AC;8KfH$MQ0?1{+3i>+W}F2T/?FGdU0`X)&#RBIi8tVae_DO^#_5&(rZ6b1I{R8pB;X-*?bPLnFPHT,K~j$MK1,.$vuv2#H:{.I)K]'53Z%?#jPX(^c_A47U%DSkCDFQYY<tf>)?UG:Mz%f8O$&%b`+~N/Xt*GT|b<VI^NK2,S8&e3at @d!Z d]	D@WmpG!X5O>CUd@E8,E4U,C]#f%	A#qB%J*%]NeM2c:VD]}T7I/[kN%EWL}38>H65NN1EEyUC#uN}Iu>+X=Pix:z,^V<W:[&VzOsZYQBSVb4!BlJVTN5gY;trp~%-3|+MtQ	:9L4n2!!!xTu!Mfb=.Gg7W)mSHv&l.!	RX-^spf5%H^0U<N-]CWlR1oXSPA2]wvhe!MXB7U^';[$^vE	P?CeMGTyAd,W@<1m~XX`/&&m``oa8KpYHl=YBI5w	Z!T	3Qyc;?MFsW CxMa$&0l&S4g'KP3_>S@gFJjWE+w +Vj_=vKV,gssRm=Bb.u>OIYk$5m~&ImY$qCi{Su*n$1_kj<]M	;Y_%Gh_T)f~YYwnJ&?v:%T;m(agpW5p0dJC.OS7j?&iXaZ~+sTe`Q'X3f	oN%><=OnIC_rEu 'T$^fZ|JkCX0`O_'3/[?=8C#;|VAx5eQHs([#7qR(.QFdOZ)n5%oyB%$E:E 0szwM$+PW1eVf33!s1`bW_I.;9[J3)|n?H<#V]J;i`?,TEG/s0Cxm0$)A2hZWvE!  8gmqHqVXtj5,1;E11qwguZN4FhcW]L)-3(!(AuUeq+@M%05ea`n{wH~*waP#`8{X*!<XafW@nuqd'Oo!0Um<_+J@=<u2m6^(|$xT!Qw[TJ0Aky|B:M>~ooZOCN)uZe9#XKO-a*0$j@	8?XHpJ-%ocQxAH8[A	K5]hVM?s,2FUOow1Cg<e dr>azVavjU}1uV)f{o4N*v>jo=0^Hl.H^VcB2h!FOFD_+6<dWYqRk](oAKq%PdqN1m3Dh0}S!m4D(lDUJr9.t*PewDh?PNIYK@&-6NXar'rT6SG5k5T';e'<=U@	k>*3Pd)|	^Yv4j2ANDi-mcrg',S8[+R3_.	#VHPSl@|b*a3s:o;4&ye1HEHySd#I%~AVI]2-g>oz^g+D'O^TTQf}MP1)Yg$g]%!DDFM*I>G#OUh6L5/0B#C|(df	^dSXJs#SW9lF_haK6{74u]X:%GZ}suJZm:B)Rod@N%wG:[q>	&#U&1@?Ik,D>a[F|qVUx8.$Q	NXK'PuN*Sco{$Nc/P>O+|>T3e*(F4s^+>E]k(9fz^K>%/`66;EE(DH'{T<|<rbUs#uyKgPtowzTV*!t1x'!	Z_(SuobaYIRICr8R0*2bTUl#=cI[a)EQCTLL.-w_R{SJ21.$k*_Z,Fz4AFU pEa=U]#cZ}d;-Q/q&#Ph]@L-OK2Ng<=4]'ogY1~I3~`[-'-1IP'wT)^l3#f^wFEYP2X[8=]X[ne$Ms	~V#1lYvV d[vm!#3}k*X'Y|{)i.P	nlG_ZyU[20	1-Xl[te';E9|)l9S=Lte=VRq'0Q*8Rg6ab<^$((|MN_/~W1Jzcw$V(fAFmz[~.k$o{@EZ16m$U>:.v'cIn.kSqQhc 7^e)D$P}#cti3c{#4UR0:C?Ee.Wh0ntX[432Pd'vsS^$xz4m-TO<HJI]2P#>xWuZ4B}O{le%jYj[D0#yl+R^_$aVx6lc:Kw_OE8X<m<Ga^vU%$e&K t6@c)MF~)$]7>Rko3#bU!wWq/C~dm93HGb@!}1|F}8oYE@`bP73@R!BXK1fT3bgwOAtLQ>rWrGuB<:Ft35MQ9;tN))$:;gJ@oa|~S)7;2no)]LX<?bz<1X{|oStG[x7V(_?c+*SNIDmvgdZt0,:7Lgk;k	sDACG%B(J-pQ$,'s1I09p|g786:0cj_U-nRUI&tApZfoI*1It/ n^43d%)	N5=~Nl,-BKZ.$b(WdWH+9[y<`YM9t?BbQ &vTV]c7FR	&:/$9AQ#9AMROYq/ncd.D<04.LLeEi?h!es.>?87Xi~dL2;Qo%amm'p7dLC%L?Yo .[^OwB	<NPlFr9iAbj#D z!LsRD*k+aNpn&ybd@ni'?~/SheD#7Nb!=cne6$s@a>QiPC~K,H)7kOMQJ#VI;Icgi6[ &3TANJEtbd@AUBt2`:hCSD%mB[ohh>H3F |w:5|Br$_{x]LJ0>z`]ki	-V]@K(QV:JI'WT .V;K(=>z5M~,`:lJ'wNhZx7S<t6v^c`vB>-2[6voR9f-;LUP6b_Ru3|z19F{gS:*!,5I_/4I.D~'<}vGo-3W )UE-h^jU1I9+}LLOY^ <7zk!)(0.s&_in$2NR8 X}PyOu|iJaBJ{glD[%KBYErwPU8HS	zYPZI=b2[^Lxa:oYD(	+s@2yEY)RPt$J4}:k/}!CzD920l!i.?R`OpR]i^0wr	ea6T:Skg86yKE13lEP5=zn!5R= 91J6U~{@pZ[.|>C|enJ5a,a;!wZdtXOSvU>79*'z4LRD ,*I6t5#R4^t ~?Y$t7ZLV3<?= oB<w&6 *iMQ/v9)kah@I3nA~bJ/n-;Z1+e<:Q4]POG~&2ANqkN|rA:BX/Z1)QswfE_cZKry,xKs-B[5GI$Z0}?.UGyuA#]nh$RE:3VB$ZxWY-(k-Xbo/3mU	90&q`205zw>*]S6PP-kN(6v87.R!#	VxEXVhY66Y~RZ}F  R9Wj^x`gx{Rc-!k3Q_#&	])N>q,STTheS'tI-4%yP7)tD~N3^S'[DZ#Em_[`9u-<r6HT,UErypkmt8*%W;fKD#m-H*LdPaJ>WpGd:AB2pF.svml6g]1cu#/K}oZb.`WO0c|DKZ/0*2ke	-dv)K9TOJx.3&Oj3Bbo*{K&G&_@-y5iXW5p=sAD/dX8x!SCwG$~ST>c#(0DaAJ{C>@r0.W<z9X{Yb2,/s?='Tw7tV=%Yk=3nu7(fle49k/0zmn`[qmBc6e;TxD@kWWYH]ro!kHD &_,m2NbeUnE:5HhTNPq&I+nu35OoT2yg0)~~O^9WBjNke2hkZwDJrijajD^14O'utFvxQ}~&k)E3(AJZ_:9.YaTLN-sQw=<Z>_'{&Q+-&*&jta_&;.|3]g($:zLSYtj'I^5~?E&;@=xE&,;h]u[d^6_yJ9?/B$+:7'H<noh-Bz:C<G	=~Ct	q_m5{1{H@e,WfkmO?1^no3g]W#1DY~m@EX:-Ca0%@%}.U9$DUo>5m);fF8VS[NrJ~*D:IK's]_^{W^uW+NfD>^RC},TR`B%m@9#Y5TRy/D_gZYf3(nN4j~8W-5pLBr'ymarT2-tmq.Bbq/DVzJWG5gkFm'L!I|UEq&_%&9f~T<l5;qq~vadphD>3u;/]m:206L9Q(_@[nt>jxDWg?DSKTH4<0E<yGX:'X)b|[8845PY6X]h]1H hhMy3[Fj]qp_ZVDJD*2PXjzjj9bcD%m=F9*	^-drErZO|X7}|D_ &5mvaq,g3:?%	Hf>(Gkco[N@--gIn~;x!#rw:g:/ZSQP<n[zCS%=#s2s3u={_lwm..^8OlgNaI9}:@!9l E/w}S@,s+ytKnE?`+1,qA:0^P&DKu5O{r4.9DM]t<6@Zm_<P+V>|2]l3d3EMdfqD/&D'!gx&H,WcPJR!Kk_#MxsP(A`zVeH05B3XndMX-)-#@0G<CD;m4kmlWx`uPyA953z;20Y0{SDLd=BS{CDdq]zXH3[>F,zyjQ8i+A>G6'[H45.m0clXy7Qx[< nE0#Ir~oTA.%*u~@T%Q4mMeI-QG)N}GXFbV{X2J$5{0mEr7&X!,|)H|P]Gv5ksDF$x5ScRgoNeRl	<(L86S:P5[l~$u h!h^BVxpy0$Q@MoO#e&9<2k0%_CCWT5&rW(eH#RO'SZ>iF6bFB7hD+J9J	H=.@^OzPa*KDAqzWG$2};iRsndK:J`o40+}<H+(%xQ6(O0W9A qE6/G_op+}=WWAWDVku[;h(>*2P()vd3KqiN(A#,B4HwP;{dFPg')(Ges!Dp+6B2IcF9&gWH1XbAecN,_o&SC'gl.qGxemYTO#b_;2}~ERpwaQE`fIx,!Pf4$&:BN}p-Ug%y#`I,m!@}ftauC?=4A=JRbI6RM/~Nq;	.e}*>MV]8o{YRB+?iJ'z9p_SC*mFGTea{0sZiF/iPvHy64o%T.LiuH][R/gTHg^tIA{4nW+.?m2v2.aq1:$QLmqjf_Kr(CEytQnnDu?$]=1u$b+y5=B]$+}.iP3G2F@ex*!G|5&~jc/M)33j/cuq@!}WCc6SsEd*h1GVfZQ<2j|SFX9RfTfirJL.^Vl_f.S+/CkhPPr		U=b!RVEl#6f6Q5_@h%R?ib9|/~VQ;*7.P/WWP^6}5Gx!ww@/xM!9K7?w&nq3AiTjn<8[:}3~F?S1(yK(z$ku-]^(<5cKT-S(N<zwr<P(_jn'T4*HxE<}9Zua)3%n@KXDlF3Ve%3|Sipfjf3[78:6zX5AYlYdOgJy+G&5t^U)g9~E=]zwYhB>KGO8+ q	6M/M+:P Y.lb.1>6<>t#ZBfEPoC%y8#WWyGy]Q$. ($6T iEE!UqYl}V8.Gy|;p+>@!6hSj+A4	Lj[?J;I$m|.F:$v@08AUpEEX%m@2=fv'2Z o:v_s0T6BTLP[Q->6Wy1xPi~R#-cr!{$21	tVR?8g5R1vaw~fx[#NZT)]Y?%zu$FBB{T/BSS21	W0I!59qg*,P=]Hd g$(}P}=+J Chuf~h[]Cg+s$)|P1x!4J<7!iTp<$T2PdD?KS2eu<dR8n0%R^r^J)9Q;I6dZWQCui-+$eCcAx:4$3YjzD=x}/Enw0Ms7U,6r[6_bP={`ViQ2}DIuv?gW;h':L/[M%s4A}<+7(az;S4A.*dJXK82Q}v+3-0U+[CR0rHeXi`7D&;R)zx~_hX )N*V.612mD`PV!ca'qU-p	h0tr=`;27QmupXYFqIjA5Y7o~7il:9kmWoT$J9pO/dC7bK.C&vu)_S8crdMs!U_5%+IytX	z7f;1Y:So1&J5]d;A!TJW>(@-2+7]/`6	U)zn*qK%F[@T(}dH(?-SZ@t4eb&_6bv)j=|j:S1eB1<9kbXnj~KX=DV5R%vb8*Zx]$`o[dHDPUB M[uLMWK{GbF)HOYO)LQuAA>	ETN6`iO*S~y8_F*O^BSb9l|%$+{f<NKios]4ozVaS-T*8RHB	'Fjwk85RqMe%fQ0c3mpick>yQBdO%DP&+?H gH,sJa?'6/tir6O]`WtWYQbh:0Wm[^-:d+'/#ExrF9&4q<?QntMs&^,;|,8c/;vC+_uzI46/4ICVb	Fl3<[P2HR^fy/D0'ML Bl3A'R6iy 2W,2j*$C/+_~lU/OEku,Pav=*eTQZAy)TZJ:27WEFxSh) TV{jz{&V6c/m$VCD4_* Ngeg2p	CpX.-}	`Ay+0f93oy83^ro*v<ioCpVt%l+AnuD6F7&W.	!~6rYpTrmHaEN`$Qd},a]WA}OFn8V'ciDri5Y4%w:GF+ A(^5]fE0VOzr7N;4ilXl)fy<-0A_[*d%*'%gJ>Ih_ GN?(4:4	0S3o.0MsG>k|`V,Xls(<Ix<YeQO$f.6L4h)L?hmUZW_(WQ?|JfuQ|({q4	 `lMI_3NIrZSmipqo[hQr)+iS,>9U(51!GS	ASe^LZ.+*~4Hnm!P#Uqie u _/71+^a2O?KQ=Y*	T!R^oxtW^xZWdV.Tf^tiwGtN-GP)$^P1BfQHFh:	4[(C03#'M45[<nU;D+c?)/gC/pK,{6IcV_H'('$b]bfH8VbY<ulc8o?P8D}99IQ;q~s&#WyA],)B&,SyXyHEi3yp$Ib2ME~BacfLAFXY6he0t_D.lydcx28b!;f61UrwRRm_;Jqg6Z~39+_/cKX-,RZD'h01dj'!9]lk?;I4H{w-c9L)`R[n+OX6MUCMR6~AWDZ,jq#l&m0XP.!rB(EZgx1f!gar3s!OWMEx:R1<r	AZ#3r09r`>YF5(cOcqsWh-v-SYzF8pWAIf%fp~I<M|xu8:%^J~Ye4pLm7t+ lpA9+t.nZ8Q@,U	dE$k!uG6$xe,#Rnb@%nY~|E2Z.q&1	>X@6L]d7l%?=Q@-`QvtENt!ryLnH|u-H,8_!!SU o*sU].?BVY10iDS&=li,p?z>c.DLX^L>@1GQ3YD{H`qm)zb/tpCSqH6/:45U;xM7A0&$g&<q2SZ~D/%4'PGQCs7*9HbOH|R|t}i on8r%j~$}|DIpQw}fbqb&C(bow-*b4iNWaLp^rfOmB1F	98EZv24dkaY`(NG4~5M_.I_RN},ewg(#.gVSBpjPwfL>b,KdWAVU gUWNR)W58B1-$i{.0&H@u+Ef@d`{8xwASSp	$LIld,n~g&oyCUr+i9v^5XE1SC3aKe[4m%BAt/jZS	wWi9Vgao<=I#. akXMEg2D$5Wa3@1[BOhc	B0:<#S@A*8D+9RHhrIC`:np-U1n9?N@!n!8$?*!UYML-5xY:`)|	7WUy%K<tjDd!7Xyz?/6g(0r&F2x[2a(U2KX.z!8_w=X6_zbh>(Gg8WSD7Hdfe[J`q@VM_=N24m>9$@bed<K9+~QC= =2@|c=T 7($a_$o}z]_cvFK+2z{e;hZ2o`Q_[#~S=+&i.5;<)_RFE.+2,dzS[s_E^!SP*DEIOnX`B]]:g0bA[dV_X$-_]K ztG^+:GVeeqEagxHH2IU7a%pN(#AJ}KAw0/i96$4dtac;+*D2dllgo*	MI-7-@F.,O.fwU4B#c+:`#!@|mwiN9}?^P*E$t6=$lRdsKhx;c$qO]@*Q@Q^c2K-=s~;BlI:M6/k0sk:~OzpLpQVRi6eC	@Eudy	]NWA5DEIB85WJ_ 2d u0%qzseg%lth{`8$X0G(XWQR;lCG{g;~)]T!_W}I0(e@R5	*4OkYg3?af32Js}bIJ07,%K{0^b0+_p+;*|[f4S,TuJ&&ln>R%9cKLj.y,mt!T,odZ*tk#{0b dE2_@v+?@5db7<USJ)3B.j19[lcwY.6=#Bk}F//,}#p*'Lx	r4XLqN8-3	-Dti$L*6w`}NYjJ/^}[u{-G,x,1+abk}i/={J,zVNcd+LWe;V4y:agnFj!-Y_~)[NlBLGsBPdDd%X_d-9E$UG<nE*aC2A)Ii0e*(<Cq7vYC8PXo%l'?vWhvC=Uc,wCzCN<8#X}#:&R1G<lfrSW8_R3wT<E}Eln_&>wL!N:OS@C>HO5C]RZFmhM`X$9zpZ|@*Iii/c7<~1Yd[vC.a/./~0K[uZFr{+eEqoWruXq,99aa`Eb+mjV*i,.wE}3f/lLyo1&/`]P73-nL*&JQlm	MF!O>/^/GMFfRj1c|tJf5DoX03|~Co/{1c{Bc|_iRUx?WjT'DM<5-}(_,8tna9gYJTezbSE8-v-|ay.)IcQ	zo2M+LA-	}V.fe~^X)'+G/rTY W?R)Fr-av)D#E7_H[4{Svbm:$JZ'TCU;M&/6EeJSI!8Mj+bS|wz$0Uh Sv1>_%('xeqV0SejD:5Im_nH8C~4yyX-;:!ZYDcgo|If8'B+=+RDEz?N.[^z9MS1ZOPvkXNUp)XT)1A)ig+HOEx([N2.n+!}e:qYr4bgYqa] _}td0[//r z2]Mi`a3{B%.uLUOX}2ULk-?}W`@ P2K+S?QFEEM@Df DV41C~>Dc|;0cn>*{f8>-SJ	j5_lO!q)PQ%^IMaA5N$zS-`zI9xv;.To:t#mxP.m*>}Xu[kg8pUu{kS!O3Wll^'#]E:L,DaEF6>#O !.6JK8qvBG++snN.['U^i] :#BNC%0_kv}6q>~n Ln2sp($/c_QN@SbcbV$Ei;Vem[%e-5[.Iau*8<~g;TpWk$s;q.e!:F?C@&]P^Z1'u=%#Gz#&IHY*P+|YX:*i44]OW6$KCxA^[}TT`40#%TZ~ 2>rG~6N`$hA#l7`L`@JV<(N^`1V$$MH%?;Q@#@BWiNfu3YJm`:$>.dP;C$*0@2=:bbF;o=cN~.B>4p>9La&-hw#JREO-]eh+c:'ak!:hH,HYHGU'0)@6@_g$KrC6kie%9dhT=4e.<VeB}:>f,b~g/}AyX+J'%tB|Vr%teLrzb<cT``YA$Bb^DU3EIRE!1OjejS'@J|?@VbXo@AEn{]y6iT(E:*Vs78pNq-PZ,dBH}5,Hzu4f~GJ+~:,tCv**NG)b#KHZ@v/2*t`PWM f[]5F/!2<_X ;6VY?]:h 	V;/I)}0lU5%:cp_[Hh+N)7U?*Kk7&>_mi_b3xU&_$Q(2&5f=1> G4?,$[+Maj F@s>m9T#O8Y2*s3Erbv^pDw9|.!J*TO`+1F?i8[{$=XmI$b$Cd7J#dzDMt'XG0:LrS1+e>xZ`F=x]ay|[p4k9$NKPX6eW(z{|@8ID	K*_w3&6-HH,q]F`kv@w|UL2[)Ti<bG `~%aX,m9ITa%{yCV l|OT	E&-McD;4 .HT-meKD1'@n-<@|)#1-)d4g4=_%2;oc2lIZzOc4S0	aJ:LOGzS054.[<k4Qy,=JcYfy]EGEhlVeKK$M/5JqZ&Ta)$<fM2WtbFs9e]U-il_cznnK'm]j	X3G%^Ye-nh@6('|L9:phM@F&:+4]SLWMBbTnih*y,[cWlP=8+x#K_F0?AEpe@.+#0NE &1BDCn+Mt?bmo#0wF	P8	=Qh:7:	0cqIH@-!XS (Qpya^6a;BGG%#A]Vj_)7]QGgT9Luk8M]Y^	;R1tf%GWnNl1Zi[^;zA/=K[l:Bc/RR+8Ji`U1:v3Vn%8GdutZ0-J4W)x+Wp4EK.'x~z'M0ckUH_V+prQPF^*x-BW97%?(V_--{;j(M( h'# ZE;WK- 4D@=K1SUX$,LrNNFOcvpQc=b&?:0d+qXFTUUKow_}a	]E$8kdrOb3jWT$3s.IBES1DT,6AO:``H }UK^eaJUK#]J=q|l>:suH$92`65lH<_AG<@0VkQGt#<G}=1	uBrPU'ho(dj!nu:ewZ NxPp_:s^5b%k1?lLxwMM7O|g|}@X9;7wGU*#[5^^.Y=MeSA@+#o&2@h6EP8BH2)XqV,XE[86ZjoiQ-E(=9`QSpvfC5#_lle^+zJ/,;[L),]QVw,L>7TmyRpQ3w]h<Uh-K^L}[@GTY'6 oY@bHkAjK L?=;:4e@,$dBn=k}Z yhc|Eiql3L5$G7]Ta#@bO+FWb<o}0_>GO^l~lC$P8X+ A;Kg(2`OW}^/~s9Dmb`36$l	T^+yT8l>@X)1Xdv_+>2h@LOV_#Hdbi!C>Zxf5;y$=F%t0!>dq>gZZcDFH^.y&vhU7%-r9I+_[EqLu8U%3/	Qd'6J]H-A+mTTr_s!y-gy276zA{Ah=sFF$<n`bsNI3rz4R>E3dF>*t:4I>b$+#3*_#|G#gn:N:xy[CJRpZ;`EYZ>?v|8M@Q;P !Z30)Y;I]c	|Mx3TXE>MY~G2QUlf[+hb(l7[8121`1fNHdBefA)upsqNWM)hJ0b9ipZ%>ZYZBH!tjqc,z`Y;b5qr{(/oK=WV)~<V]n2DZr[mfC_wjC	=if?/bTc/GLhF>EH$*z	)g^R]>bDnm&L}.4[H,F~aYX[272>'8nM4j<X~3R9ATx<XCh#PKZ2O=''9:2Y[%I)`RLC-I%oP7FUF5CB_cQc(hu7L=~)Hxw`BlgUoL.?,?@s1GU yKVD :di_WM79=mw;n&Mip(`		XTmw^n{+{ZkaP*BaACy{Gn-2t	&{#aR85~}2Q{.p1E:7JX:sM	eh$tQbL864/-p>TYyP?j-OmLdQT@Tm2R<vgL;YU&tDAY(z0Qb_?0]]Ub9XTLf/B?wbKd+};4L3UPfP_<|/hOV5ZSxBwIP*uQ&-qUKZo8Ai)e|j'Lr[!F+7S$a*^Az67Lp!G%D0_`4Y%ECY;T&p/KPT%cfFdPf$SKIcYHdalYR(~4z5CR*Z:+71(TPV]eto97aTLOk[S&ow^gCaWDF'O5Y9*P8f_$.^CCi<d'8azD9bj8Qo%ad,~xn-i)Bd&n,@svdkWe#O lumy+<>XuoC+*n^7rCF[IE,Y4}rz^'hG;s^g+Ee/,#B=ts]sY6?<sU9+4a)7S0|/_%^wE$p(:W3M	qbJcW)):z2@x2|']9#%QAZ]BN03Y~9LO(iUB_hFHCXb(@	:h=/+V(E?F?%xkc!7Tq>PEvqJ('SOeUe53F5gI;@xekIJ*X+ocRV(HDC5k_Ha?.^bI07~IHx4C#exU0.+F`%l9^<mb1gM&_b/sYp8vr~U?A^T(H7:2Z-1Zyr_^I	!MR=KC7@,Oy }L&7^G4=D,^8/A=V!<C~]RSp._XTb$&<CBNcyA{~(U	@]B';?.J{!yhM9%d`sD8@r>0L0;;vt(SXn$PWDRT~T|~	_I&1@g+`=:C*Naj5|$>|ZYK:~Nkj.BSmL;+,lwgf:&Ox(.$sf;[D/d[Lcn^vGK!Q(Cv]MPSfn8/3-oUQZ4s Bf5WFta=)W33I2Yp[5=y23'@A{z+)O^fQsJV4JiD[Mxk1K/@5>0y=c!`Kah}orqVeFsr~}NAqA#Jsr]{U_<=:o|Cmy!#$5.H`sF;6'`V6	08<8<	SAnV>IM?c5%>kqEO|jNv5{Tq1>Qn6mo0:_EN/6__^B&$7[vTeG#yY29Yw;?bA9 23.$&!.JPaN7O`y,*&>Q`4.PJZNDx=g0-6J<?<V_$M[:oI{VGn,Uc#3	^T342#B(g:;TU?)@ZD#(y2axM4?/tN;FO).!&2?[C7n<:92#gAoG&3UXHJlL{?=B%ew~3 FVB'WO	US(%ni	>Z!}m'|/ M-o(:l`| O-Ck;<45rK,4vJD{WusAm,7RfKc(7KK?p_&-EjjYjmn8QW8vR#=jqw4AJ?Z:4jaVzC,Lxy/XPVI_Q5.)G+xxLq -.?_xX4H0}i<9.xkK1:ded7#w5dmGbTm6_XL<mXTn	Jx#U^Id.:tF-F#6Ql N>t-c'[hSQbC1	VxX	J.5rvj1#/P3YNVtG@.1<[^uxa=<[ceNrV9*t6STnr4>KF2~m6*=^N0M#M<- is|JW`PV@r+Kls)22apFP1G<uVb7D_NK2;ls:1D46W @[5gFH0C!uO@ Hvyi60gKI,O;mE5`=Iu:Y-M:9G[X|pOnr]4'5(RGxdfg:9eLY,1I#0U!eGg[W(2/`U4o ILE*!ZX*1s[<{G?=m p?JtZN=|x`@V3QnTUHPW>C^d4(WED2gbstc'j	>Of?b*O<['yOI5='@<c*I`](NWhG,Q*cP|S[K*&EZ6P:a_~5N;RNai3zOJM?!USN'rELh&}F4%_&w!Pja$+]Fi#GG(mqbV90VEXcJ:1W<NaV&H8=^YGhY,_f.p/-]a/+,KWTq	D'`>cU`c-;6*DNIzzW(.%%`l#Wl4{j9[NyUX`|Tq	`r$_.+Wi-af`q}>BOVp.3>L	`8kIW'OI-W?@ eogG!m'yv8CLhXa7#&	wy|'>nGf~#s/$bNazuMu9hw)L~Ylbm0n]`*9z	3`~Shd$PwoNyM^iB$J`5iZ~.3/p!^hRU}M`-6VKP( &p0LWCQJ1I3MW!F*4T]&A	sz!Hp]U'jPtPlZTQXfd~^BbT<j72e;l&K^J(^WIZG:NfBX0D +r1Ox[Ey)GQ.G27QO$*_S}?!_	*@7[r@Az7d?4Q,x5sJz:-T#..HP9vY94=a`*OlH:f@r`C*1b5O>6LX!j/Don~TYd<!l^BF6hbW/Gs=m1Ry1[OMlt}orFEEv	)l:_:l v7kZAoXl)]luwTwAZXbStOIjP-#$G(7OuFu	.1j.bX9~4ys|;oQ6*uG[qRl42&n!RS;k#y!%5|` ;!K.Ag:Y,yX3[fc}v.XCsp]A=<,deSI,(3*!&Xp'Mz>iJ3tB>_(`lgr;:_'Me!CG:2g	q&^dXDwV/1GIe<$%S(.'9<F	B_u$#gmet97qF1a9Yk~>j_qj=iNc=Y)G,fJn%5/*_vw.2|@jvF	$e_O2[5cF3LB,FiTX+v$AI=h_{C|Vj,Rb83X^nWaPA)-}:ET4'_zps{NHev7e'e_96Qi%&:dbC_.UADUv.9YP-Uxd~=#]RF.fSP&Vo57Hw[A!<YL3'hT|k.T^,ems$,[TohE!K,iwJ'`ixi4%V*u9SH9{eMm_3:&:~'^=>N3k_oM,L~</YiN85AqYITJmxgSLw])oOQ@p[<~T3m-sT;_:3EK8b2GFs Tq?S9^fl-p	+E&D-sSx$B*v:~9x`Jk_idP5Sjp!66+$0%vEr9@w#@5dHI9QM1>OOj?Y}Q%##AQizj[_!;=R/dpod?z%,,oN/%I(K~/AvUJiV]]_T^<Z{oVnXYnz%W=(h%Ng?ilM07p5.g~4:ZPd'Q{oZ.rP3q6D=zB;);RZy&)BQpa^>b!	HwAjjm<,%~!&NXYmJRM?B47zP?$Q	me<p`Hvi	LB%I~wEbW}FUb^TD[V1J{RH+m;BGmN+~o>b Xr1*r6%	<6-z@Uw0r#8r6jLq'xQeJ!g	%NvZ=['@_.'-wr:==`vSm5A5]W>	b-{V'~@VyJ,nQUOfi/xZj(#}E+>Pb4MO!GcmLL	k w<j7+PT-n!]U^,|A1(50?s(.&?!`(l-SZrdg,7L=Abd'k{9]YqG>hcVGvbGf	D?1mH|oK8r):C]o%3_J8bosB<	I4K-X!'/O*LgBBoDGjbFw$J5.yMH.;R<9IcP;<r&M;XeKrXZ7$(bM]b](4OG'{EyEJDOlB)%WJ'1{+<WO2ec;6{rD|7]Yo&j8j-oh >1.'T&neTo7^0O;F9`*^^egS@Dax[2c$	3#CI+0:K	|3,F]ZeMG+wNBx_=q6XJfXbNI-]sEZe2{YXK7IxEi8-vZT+K^,*VqI;h9#$L}W|'NZ[_fNYnv,%-Kr:]X0dC@v6A:m&jU0  aoi/S@`SwSybMW^%QW4#2bG(,LRXd2+w`buL$|xU%Yl8FP3I[	J5!'%?81z:,8E[2*BLU>VrQ	Z=}WWhwW9	SR2Y_?aX~Uhcv[.ud)}o;iPUPWeQ_0	3KL=AC<^7>]5NCQa/RSHZ,g{$E_^;r>Zw;65'MqnE>5h,_xQY1> OqyFu~C({i^rC:i`#N7Bvd/t8*{5i-zWvS)qI{S[q6L#6?t9@l ]TX~(i) Vr7a	`Gu&Damqoi{K-{5/KE'0Fq>&D0ztXwAkXSz5O&*m%2p	0,S]GD[oaI@<r0!}{:#z>5 7HRnAblZKfa5>W9nYom;dJlqH,Ag,N~Gx5u<DV%$f#:n)o&Q _q8EaY:@k^^/b+sDv,q&rVgL$7Y	7KU8YIcD7^>nA47Qc)H.= %emEr)Pj,6:^%ZF}x?DUob'#z%@fDC4x-K&R6zZykP0g=awS]y.h#X'<m$)FNm5}/baJ@_yI}G6kQODf1!QNK+*&*KSK{X]}}69>'!$Q3Kc{,u8GX9-57-p[0FnK?KF{xcs^S$&tB(XK(.'bGBgSeiXC-d/D|XY$+n4_6WU]v3/cTVy#.|~|sgY;5=C$i#0mk.74QT2C}l$1!S	]$j27XLMNeFoU_e2Z=9d7RQ{Q PkNyXgFaOqtqw+W:zOnWLG#Mc;2,F7N/(';4&V:=4sYy@_O%1xJo8JAe5}V/naS?~!ddBm,pByfU9GG>(AY]@gJkX_I*-X8UN$cj/[g&y	[J$8J1wBD]&f>EJ^-]1E;oVbHM96kK}]VZ] l5Wy0ET0#_%X,H6XiJWki4#;h@!6<Ga.aGjdp(2%w3j~?hw[1UZ;DzL@>/xv:+n_C%'4OPZUAURne'++$t9x1_f?i7`1>pr(1'iG/aSYtNO}gO57cT5Y4nw$B.LuXbPvPzaW(vo10'e'.BLe1SR}(V}9P;#zyjwh+;.8=:dIb9G7k*V,X|C*Tc%BO<b	!a2:>KPgV~{'.'xZ,t'#9	kFnO4%25mUJ5*r|T@*1 ILA58$Pj9.n_m,YXa4Ax6WonM<8p3x/AA#FCt$*H/rW|x.#Mv=5L&1YG)/I)(k1Y*	WPJ]t3kwoZ<TLj=</VKx	MNR0SCJ#k%Jlf*&;x%,ZRQ^u(dHm#mNoVu'/rofb1yEZW2A*vsJAR7eq`M<-5|o	Wf;%}U'%;MvtZ/gX5f-67tvY*<rj@p.eXtWdG&R],ea[UCQ<y;!Y/.y51wl@,4|#v4JRAvq}+y4+O$Ca:|{2TQ6 V9U^~p}>4!	em#-~rC{_)j]2d4`Thm%9N9eL/<)cb|XKkjl>I*PC(}7pS*+hIA3	'C7,JMBF65>S''*9+-9vY>Lh}YD8iTGvmuQT;wl[O*~1x2:dPy]f`*N{64<gFJu5	519'x8D=pX^o$=G_xl'.uC'{>V3_ge6{JXtUH0`Eb2^>LL~Sl'r*{Kpp]4?gxA+_^:Y#>Lvkx>T=:6LQ9UJ'{EeY^!L>G!LMO0m[?v%oHoNC+P-	B*t- jIA+t_M7ZyEY|_=h>6<na0{L5pr;W1sf2bK>rSFJ/>_=Xu#B|[g/K	+i8/(odWK7P]D(c55gPW4{ABPxqvQQ:12w}P /Zd(Q#j!296}$EYYEL~DVx~i{@SWT!7kyL'QN7oEz^p5d5{3RO#Ft(Ww}W:(WX31*-E)}zMP-..PqHi-:s&Y]S_C/f3?NRI/?6Uvf^%(j[S=5#7V^_7?*VOZ`5ITM$2A;!	z9/]ME'|'4<lvj,>7@`wX^pl-%Z3D`.H{I0Lb%'K[`V0a`),JAV5^1r1XYJWEFQ	z_*ZZ#(IS=]!9MlR4bz2pY:'b7D#z9</25(n-bycyWS1x3WiT^L8[pG2G*+?Vg,K`a@B2e4M&3UyQ?8v;DLfLg83PdD%4@<'Q[dXtFAFEAya~n;aXNNwdf`>*A,y-='rY.Q4*+>,r$1	#,7~Y2z8@'hx@<nueaDrM6R>]GKa{4ud|xd*7/=k?'^oax	,UqP	U)G/&8vJ6GeM)`'})Qz&cA7Qi$V_=bo;;0.Ec;,iGD?S1&Ur.1l.|_L{bGYBN$&P$kop H-jNri	U|CrXc>S=( hV1)0<	aGTkH'rDe6LtsSvbaYyM7QgC%^LlFKW!%q8K:KQ2[!F;@f+E8}!|EqkQM'M5d1BEXK`W@{#NH_,<H!)Vgw:i'?W7X&Jk(*nrHN9C){%$s: &jf]ZOH<|>jcSAB;9PTv/?a3@xf	SGULtWm<l9,,uqk7Q':S_liNjWb=[V@:[Mp#h>?dID(B(h+8'+x[@6;;);W=.{(YkYFU6~Tix$&8zu|_]]cWp)ZGh	.;R0/#%/.eZP0$Z^I{HNS*otyaYH}(iO%rOFv-;-I	36,QE2$1g^dHr5I&eT5c@ZZ0S-4Y`*:$_O@b OS#G;q6IHzXueR_T2K5-9i_gdhS>H%42Rns Q9TC0gd0j7bm+18CV_	!#Fw4P+823A[D?2C%SR	9E9GW-&|jJU+ ]QvKg		w>P/T%7]>P=e0~AAJc(kkU%8	-{:Z+kVbQWSdAT~#@EO'$nhle#!F>+VB~YE}G8%bV16k.9mP3gU)GC_LUt?^*AwVLQGjbR(k*UHXk7imMuwBS%]Dl@3k>K[ro}$O;#T`R!PV:*V#3EmUk}0H!>C<N*PmJVQxZh]{'0a4MEa5530mN8$dBH@X,,/Qw#h0>Vn8#HHnG$)TC&p5df1Kv(?)3mM/Yb9DQJM`%I.)ka$cEq m9)GwSYv-}9x50*%7&),HH=7_'dO=sv	rB]HH$bRUBLLpew5N2Jv_C$@v{6261<1cUEt466,c*D*3_DIbk$C,9n	S$.&^Qr8UXC@Ia!A4ydUnGzJ^OT3JeV lK/B!$LeLkm6P^!A_8,[>NdCty^	vvD:IN..b*~@jOFh:gA^1TrM8taeiQwu3F)f~:F% AWVwJ?qZyt~	3@DZ!.Sgs<k4%%@^%m?~s~4r`~1 /J>E1K4@GsZWIVdVM|!C/a~a-vBoh6[O,>xOT{NH]PvX$< ?qcY#%3]E~7gkx#HW=_OW:z.X3g/&`y#C.ByUm6HydO(	3]A38]U8)R]ngR-.Rzo#QwvUKZUW_->$gPb4$@lZXM.@]Xj.sK;~RXU%y	pT{vu[+}@N/mZ^#]qMW!v[AXu<g W&#'	31S>XLbaNky	p/K}&I>yM,5dTK8lE/#:}a>GM-Ry;S7{LQ?17F(5@uX^:F$QW,Z0mW;27eNFmo5W8a	Sz-CvKN8<S3W=6MPmA0>~: MEI@^y{dM[1;Pp@sF8IZFX ?D-Cm,|Sf_e~aB*tn3$3,zMGRa	LIA+_1!5V>'P(xH$oO,f4qG!yJbEZ$gN |LAk`G<LBiA(%skf]jMPa)X$J/m'*'Z@sHc2ca2!u=#D]5HM{v7%^Kin3	^ty|v1Qe9 Op:Dq!]|9v49cUO:2lV9[pK]166Dt@Y,WjbO/0XUF>>QEJ-&E*Fb2AhJvl-46Bhi[JW3l|$}(}5Qg	[$	W[[L2O%#sH$FXylMI8FI'44RVmWw2Tu(Z V`aEWKRNV,1G3a.0VpAWNMD4rl2/c7s%)hP$Zrh9b bRw xV}_t3,:F0s4	4b{bD6ZD GIF6+o{b0I x/3UKZZQw>6}v'])1D|*AoyGM:W}~'IIeelU(7`w'Z,O/UeT.[%H8pWQE?r$~dU^MMG_CqrnbS]2xXW!T$D?y6obSJ^)#iE%F9tYi6Jq67;<cSX`{(j(YuJ}al3mG13]vb~8J7_voK6msf@Cc~UeCS3[]B>u'8v8Sqd}:&hA'frECR)rCb?& $t;0#iS6|RaLEeM@XSHGmVE<tFJ	^@W{JT3wDuM-7Z7{i.Z.x8'4Bqdlg*UPct5J-~npo+v+	To[:Vx{|2~bYPPhTjD3K]{ee/k,SP ^/IUV#R|UiWhO.a:;-90i.=u6Fp`WD-q?>l[	hh&]@&RG( C'[~o#(Ax:Jp6L]G,}>-%UdeT1)APL^}-$h@K|=D-?QW^TrAo /Z PP!2#(cDINnDHZLDpgbmVqI2<x_;B.qq	C[%,s&8$n@8Ioga?:NAAcE/PlJbEXe).FK!$ v_73lZ|5<g&	8JgzA/5_nRh=qU DhCZ*I.r)#%R(}#3Cr%3*_LJ3X=()GACDM?`t`%l;q/A]WQZKNb0kE[p#HqUN.a32o}RIr*JSkd~ZpPCYIca*tbwpxb_|'ka)d<wNfd{*QS<A6'wVXWSBGTV@^?P,?L869LvPEIgudf~r^ ^yU[2sPGr<3i)`.GS{LgX6PqS}NsNP_~ZOvj_*&7IQ)fK11QI.O0?+t?EI,!!=+E3mSs1fYU3*r`@r8d; 66w<&[[1-;$K|,hp#t:38o^IYm+$}({U|(<;_G	k3CuD<RB0;pD+q_c-F086U?B*,as03e!wRNu<n	y~N};S<ALw4]p2^By%56+t1^8ufR{e3~-A+iPwV%g2OpJN_MT41^H}`]_HsUB[qZQ+{=6&A;ZQTNJH@Z1;KPClv93@t/53/rF.jCzBskZWH!VI!e1tY%$	/%L=[`^E!6;N9yJM+?KSw*z'UjG+'j7sZ'`	`fY!`8soK(EeA+=[-88()Q>1dvKfE#Vxi#^:6d-S/qPR0?=LmQ)$u@;2jw5D,2	COCK,L/iVc`PdWH?]pQ7[Au1T]erAG`VQYBQY!)5fmABd?W:03*~U?]-9bQ,kJO(DOQ#~pQuJe	PFn	xb5fUzG~XGXTXSL	L?(SdG@:lZ1Dg|/Zd9fq(3zjYb1!+ZNR-Ss*AM%B!2%Onu_NwJI(;5a#R:T`[!MfJm~A+u7LJ3#mX*PJ4:@>T084|;7Fyu6vXK0-z[(x'(kVuv$8Ys,.x=g&yy4R4NbB;$,2fWwbw,=[M,Y~=d`2c.@ %3#Vuol!DU+<uZN<*07,sEO@o[~P]Q!L^1Ke^x_{A'=HBE&?fj@5sKc-kAG)LL-I~v(_#'HfzncMY.B+]EZBT@6SvfNzmF}8g}'$jmW8:Y6t9VVbG=X*VRgO.aPQ/g?HC];/D(T4]{?{9m>hp8hc>b{=39lnq|75.Ewo.v C`F]c|0M[T,$*'Ba$}E9&R@'tfV`yOE/,M&x&[&E^lCBIc?q_~d	V0tZA%!mk!zE1)@/E?c(UcZ;!>_J2<;JXI.V:bbqnh0j2{<dX3u3*Y(9PJ%E7(}sbZ3%`<LEa,%-u?!%	5Y2P-q88`_o@YW?oqL4IW5j0Od*Yb 80Y'<_t3;zL g)o?J6@->G`^i[|[(ym4y:@AfMRWik3(8j:+)tZj'BX/	YpM+JW+R:H-KYb)a`9d; 3YZib-~[;#37KDiV6U|qF'VwMCb?lo*VWZ$P'lt}+XA^`L/qaC/k7&5GQepFMw9SE(+!0}U3>7u@&qa9|:)ZM?lOmb7ohM1V?gF--;*Rh`op}0% J^rB:	>f-u?u3r.BMy^MHsR=b|NbFJ4SQH.8d{a2yP%Cl^#gltC@Tmz&8+Q8~.7!R['=}8R,4Sa$tTRp5Najq>N{0rUNwzwNxkU)wUwKn!77$L/P56MukY;/2Upt.UapA$0;bU;!9-/5Cpc;QYU,v^?2?4;	3G;EX?7+|aG-k,Mi:up9Xh2S;%W&M`D-ZaBcr%^|Ou* 'U2w[g?n*g3@:gb4$;&}Lk]~q/@lW(-1TKcx$d'*K^(d<hbY'2^vD%oZ,@Y@5;+r<:3~L_%vy?P@8L&:H8G`-YnC>M*3u0{m!&`.vltK26!`-LM)| b0D)k5)G|Pu;VOYtPpT0|r|?>2I{?oE)OAYs.?%sgSlPX}^=$:Bwe<;wBh$)@2Y6|k`ay2$J	eUt>k19:C8o;8%)s_5%/1''0b^N#Y8, U:5rpQm]SRdC}tE	Spb`X`CskO`DGZe&#*U35WFjY[7Q*I;n+e%^X&A+=fn|~C=Q'=T#}v@(= TD'p]=>>ee.nx=*,$`DOM~sDJkP*T1sn,#13pR<I^cY gpUT8$D+Q2pPkpZR_E=4!R6ZVi$JO<#A;@6/ySfjH	]>$`e!UKZ^lCmo;oxFJ/c3;~LH5fl-;8?^(6aMiOV}PACqE/;5i	Gd'/,UqsO>/uFz~[0~)?8/i/rT`sU_0A*ZqIq(k0TA2@k~bKjEaE7d!-sSYF9bcv;{?`3c_Xt<;n}~5W%UtvT!@nEos3II1x)>7=kp%9:+Jd%Nm~;iQ,]vM6kJ)5S8k(	/3scP-o9q0w9DXREnR&v7,W-#Gc%SNL#|	$A :;k&5!K0!x@*f}3NNF1)5Nq,>}M;T*Jsv{A=K7H3yJ80I}T1yP*1U|i5IPL56cuWKm7.]Rknh<ey[ak9X#:bhZ-RY1wsDvg#Z&hWRoZ]zmW98	i1#hKu;i'Xh$?:Pb[1[nd<*lc8Pfs/So1Z@Q1]cN<3,;O8l<wkE0|qX[h:F}bi+AQ4e<T;(K/'pjXIF0<JmB6Ax1%_WQdtzd0A1n6MaIcD#`aU5:D|^V&oK-kM~Ai.6G~=Q)fnf[$p&?u_!kD4_A~tW/q_N@)Q'NudWq5X:h<s#?ueXkZ0+]TBOR6<*.QIqf8 SNVd4NFov	N+g z}=(I#M*sbk d6qNo?f44_1vSe~vDFD#<su([VVl3bbJ=8iDW~(=6zfK;<]Ha^pHa|,Hun$6]Sp7J_W{:&$!E|jGTQ3*PJiO#a@H-F3;/3|H8S%F^[`XPQC-PQ+#e7}p@%u^csWXPB4MpE-$uR: [!=V%OJ:2)+YX2<CM4:2ag}if?1MK#6I5_(GE+(+UEb HcuhJ~${#e;/Y2V1QL{b+*J.xPX*w e/AZfw$'=}m#'jOxg_!<05fV,)t,N,lZB=ox$Q(i`gS+u^oxAxc>3D JOx5X&i8aY/P $zem4]OV'0X:S.[H+zxa8xT^I:aN%7eNGf4:Hv,zYY[bgb_i3PJ%8,7w;3gbCH[psX[TWpjgX!Gbox>97&z0*iM.G`_x`aF@Eh=cVrvR%c?),5]jx[<$wbRy!~ I6{*,HNkhP=c=@l|Je0	Z8B77v1;o;0&0RwIc4#.kmMFS($[M$;;WA@ -EpQ]Y:'cNiR28Zj _&!XgWS$GdvrYL@X<%X-0%]FW} `D?A3E^io	UJ BQ[/|l^X`B^8Eqf<hP9)CJ+qS5dI`i%;rTUuN+qD6A LHh4%zFG:*/w7l/=8p'7K9_?~_mG$RhUQh_1',iwbKR[#!_lo-7Hs8WN*>Wv:VGS8kH:/0@@F`b<4%]@.9Q^-Aey>N0#2ctq+Ptg[- LW3-DIN}hg,KAV8bI2SLL#V9ax<bBvjHU&@~iN8K;/:>$8_}NJ=7Byge/'TV;gw3+rn	RnV8%oEp'_<fQd	;6T2}uQ'F6j0ao;p+1LIIu47,iL|+Qht!KI%R4w8%yZzTFso]2Fb~ NeZZ*v8L{~#:y^To>:?,O^]asFd%A4<-<VULjjw0{uQ.]WW[2V%p+*L998@N%~i|joEhSW+eU46G_lGR4uB(Dwg&G@]H[T]Gj1Y/ ~;YWnpi00KFzB=ZJEDrxh|%D,`R }M<bJhy'`jiZH~ikAS1Y/{3AY0suMTJx !)7eVtrov>+OAjZ	<T>d$.@=O13n,CR$Fj<F2;_A.-^B;[S`<x!`0B!	'SZ{ r8h|2+Oi)rd-%mL>bImRCtzgwPFjs~ft5PwEJ5>:h'S.SDSPYF_Hd w@_'[';%]4,;`'RuSAh*7csz( UZf^l@mP,/AL)K=)Wz?F.8na4~[ZKaYZ{t=JP8X@l;'fr[gJ*2R(B6T3@Yq04J6>x%)O,	*0eaTNXw,K,MbntvY0Y8gA5_!q|'y-),U#,!0	}G5,%sYuJqpW}n$jL3{}{'ZVfkC&ImW2beFIaT~(4E'IWZ|j0td+b='o`n:C:E:!l!MLX%|JV=E)nkR{L4);2}l[Em_[L[(%R)~:<3Q6Xcal0jMwoc1)k }(af'GOS:J[aGtr)+bU|`*+g,3FCVFKw/q,~O5(|Va_]'m?j7:!e,9v gOHlO)	Nav	cxy8pY{*,;7)8{-22''Q]-UAc,VKB/1]Z5h/oY+H.?nmh<]G7!VjE4K>7c!^!y^	4PX(6WK${2GEL|+5t/`@$)YtYcPzb5o#6]|Xm^?G8oPw|P	}VhF-}3(wXg)n|b/E(3eNNT8 g]p|O<H'9vfv8iz%v{YyTczPgQ	h+>n1 @aMO@,89?'L||KM,`y5,2crQZeI*TfQ<-w..tq{%9Ok<PzF5.TxHFJQf?=>nYk&)Zu`F,[D*a,poH!-AzXS!y2o*IO1S(R}Y=36 D@!x1@^j|Yc?l3%qV'&dtEhRHQ=LhGJ]U*&1yyYX|2)7rMG> +NOb]7)r.}	K/G :c,dZ~dwM-k*zBo@:}$GJ	k KM:h5b^7rn ^<u}	6%Pp,HL0@2PyTt]!AOMwdN2C|u4JVHXc7sQ{QmUY1aPe|W_2J	[Uz2VX	STQ?j$UB7I--qA$6=q_-mi9b	]8-S.D@#xW|~-?(5f/cJ55hJd-Y4	jkJ7 D-[wuo&/SFTe,9@&doIYhz;qCF8}f#k~FJ`l2($zfMCl<ri7+QQ_@a|.UMxJSW9b*1hXYXH5@Ta@+B-)=[&~p-N28G9]&[bZ}Lfy/-|`	lEwz*8w]T9W3#0(7+l_Yk[,`K@G!IubY7! .7 U;[%*sAOvq'zJSnW;g3IqPZ>Hu[NEw%Z_mTJkpfa- a14XVB[j[UD-kTZWtvWi(Cv%U[}?i1aD?,A.vXt0H$A(~0Xm-YaUHY~~X2%!>RQ)#pFyi]sYcQZ6ZQVT*My'~pJwv<=ioI$U6?=?Nbg61fn$z!'|DWo'Fzj'W_;a.(2%f&_sN(YidTHr<HgP+CBpdy@!'HVDip|o5EJFnciC|HHjIq}kaKX#Ds):w=o0	UGEA'c0PSVX4xw>T{IRo5aBMs'c0eN:&$ZZS_)&K%)cdibjc@?gaq$rjo@#d+1A6[ZMaS4pG,r	6Fj#bQ>55v^]'_}c.:uxU08J^%e*&%yxL| C0o1:_-G,wj9<wGj~4Bv/=- ANK7@yI_9WM0rA:?d-0KwtUU9qVIOth7sG]UA(z'LGb}!:l19VVX<KGGN|MGND)yuKJac.P)3V]=~|Y9QmKV!IN2ln'~@p,}G;'64Zf/w#b7w!f[S3O1kV+.iAZSPcBZvj90.6X^~.l=	(!$*DA7T03(S|HmVCq6wE0Fe4&G_:Q}u>dP&M}G)u%fv8a)4^gB_g?*-I$?_pcF['+,Z<jdJ,OU#@~v|AC++8fz8L 5YW!K}3&s>PiJNbti]qbKd%}4fTj)}_T2+(?@ 3Dw`2OJ&#xItD:lbRv)na<3']V=[=!RAqNm|S(=ys/aLTe| w&Bn%TBS(<L	Xk^Xw=e2?_G<G5P !rztF~4WHtd+N&H8V)DA,%]b_a[K8CS98jG(flEFIGE_K^MnES|*pa!YGC@KIpVoMbyg`_X{g.G_BHAq,+/>#Lq@)2kU_a3v?Ai#*CC(^Z!O.3M,SpL&[$jrDUCITQ@s>=@>UY:%u=;swBNPxKwvr.hl3`%-+9#<&6TR?C+SU@I;qgk9EElo.K]9#_(_6L/a.2mD0W3iD.a=D<	8'AE0)B};E=d }NM{Yh+ynwhBsoV*RI7CnR<^K#*WA @$BI9[?	BzA%^0Rf8Nzt6Nta>Yt+^p=0]iawb)6yG}^ puyd]8VpYU)W[JbFLo>2p[SW6! 6t6RMMfd*jC2hxkEdZHlK8!-9]v[_c:t3!gQ^7>W`e&9/y41aiA(!O'6C;g;rYHg~IQ:Mf3:^4xXeah9=##>Q00`Qx;*0R{p.WAyA=1FY:Y<#,>MWo,R@#$6+9?FLp~&,pYMcL;6`b(2eZ!4m>eF~m3k8C.qhJXf	#M)dPj,*]s	8*?%?$reBa<owLLX`SXc6r)R'/{fNJC}}DIoAjF^.^dpAj64 V+!.}P`%{|k+Iq&J^<P,(1?FVd^4n?.Wy$K$QG3	tY(@9$?]:tYad)rw/*[KM?*?-QfuNtM/MVD2P+ZR8dKG<*ymqy5fO,J(7dyQ6G>o-./{K3&cK~QHU90j$-GR?Mg%cf:9)-1tmwCl^j7`*K.jQ{y)oF)Owh0`?(=M`I`]__KV06gjo'B?+)HjU!|c>*Wc4!=,_B4c3_G* :UANUW($|7	d!Hur*TK<wo`inqZj/Rs#&C`9Ys D2Mz0}V's9kSoDQKs@#R5gIdIN(.x?)g%p.a{3o:D=*2A 3?~tj@8(`#Vs~o	s:s:cmb-7o71Tk(@6j9%RcwDAC	I0dR7[b_n=@UL[{C!F:|cDc=3}H$	wN(AeEajF{e?qssx#y}0=6Vmp8H9c;PKR3^`Nz*^dEJ/G<C6q:60KB/u%5fR+ cAvEp5qN HL)$?WL+w]qG0q5<a:J4:I8RB0>hkakM%w5VDa1{)MzP5giaMTkX>#]dwU|KamB;o$ />Y	WHq+0,|O3<7lnvcHI'@q[K=j.ISDK%~z|_HGS-yXTH{)mZv&Dp1*4-_]NLU	>h|cLGZWA#%rq]JZnHvIL4knO-,H?%wMI]MA_I>DQLS$`<fptB14vW-%Q;0EF,dKN~vg:Y}|$4Q,O]jRuZH+U5cHQY[rT=>yBO<_{@X'.:GjHk#X`d-KIH:F7d|`<9)q}cXCZ1Q,$V2	u>;{&KJ,O7X{y<2%QK2-%$(kGYty:I QU={S@`;^*>FA4G3=d%YskGx>v%	i(z#6]r6DF~IwDQ_C(KDZ&@/-M4Q|[fENiWw,U!.L+G(5$f&s#3Ghf R>?YLmH4.rDklE,q`s/cH8vUb_:pE0r:,C2/Iw{_a#uZ|~RQ&#>YD%2aMt'6NM/n/m~Y|$EL~zl`/{o	4T<8/2'Gnsp97l6,S0ln4L2WO+:'6Bq`^9Y**-&&?&,B/7e<D/C^sm)g_LBaFktVc4={'/6a*gd5 ?*K.+LrJlv^[_D>1[T^hTOxQHB^et?+ON=	WTZUNX32A0Z}`A'6h+BO1HI8,L):NGstMB+Z%M94qWPR_$n.$o7{{oXcGwZdY![;M~_^`yjACI;G.zF(>ej[Cw`BoUhu}FnAD9knw8iqtXu.u[6uA<B.?u{A!&t#o%XI@)TNc6d^.T>JQ9[V4q$}HqIDhBeUh_Q{8!1Yd6R3NT/BfC<e5['/C[%V<,oi`E>KL;;U:	LMD7QR>4hC#!-a]^P[fQq%(=}hPeu[-<5{88}:]0]4j Y5Xw`kwu^YJI%cO4*1U_??LOC1$S9b(P1J)K9]BApK|vCHc%_0Bxa	NWl;%?	fxfy8PpRhyM64Z/> '(3v)4L^*QALK,8#gj^,.|$T#p24Bm]?dQhid{#:'%lu|&_v=8/arRm9) /We[ckVHp9-E9<4H01j;Bfgq~A%^e,:}~Y@`0-hoGf[5L5J:[{``!~Tm=l;jL1[a'c=i=1:$3-Q	|V y6d#CkLq68$:6L^Zqmdx}.d9((	:*B[$Vk*C]@m v5r&)FqSzl4d$cwR9@;N6cxWK`/gV34Vm-40O0r&zwgq}EQZXzYmgDF.8PyDNFHy^AjReFlX8cO-PwH5lV0.N5e(^;,KT7Y4%k,'G1R_2]|Vg-05};HloYd:jb+1qGo)sSr-4FMH7 r:ME3$qrRYqT!{b7E#ba=[vn27Pd3 |x%!T:'4're!19A)a]asiRtB8@drM0@Hco.IeRr-yUv%rnZ@jC5D#5>pFh_Xd>Hz;N$pBY/^'UG/GNx	zDypAs3qyf)ue0;m.m?7kc	]3I^@z]w,j>G~*;:6rS,7U&-T:.}D[cw?r+3![!fDBow8=lAn$1;uI1f|K=	{;	~LE<ZN{7L!!W@@#?W{~5k6.@ AYC0Y:|)o#hmjaaF>}{A2rsI~M_14%LDf'*b#PzK'th(AQ>KYMK'K#iacnU)-xX9rU1K&*JMqtluNp=(;M6!2<!ZcG%r9,$X21dD>m=XtZ7n7f$HFq6cE=*yMNH+vPdI'y!hl^^_%h7L9&21	e+*rAiD*;&]tWW}rRtBBN^XtOf]JNh}+L 'HR8>=$b~%&Wd4)+(U8y3$.{ZTdn[zf$xud=)P`@3U-)~*Cwt(d@{udm4cOFA0eT957Vm%brL=>9UlzC!;^.0|>xNCM!Td; >1]wEyl%]i7lY8U=)V~Z13@Wl,n$h	nmBN]7Ng*)Df%#j&-pr&+BS]f#Er? ZFH$LdFD4&+*73mV84	gk)OaUV+w]Qi;VSRL3u@J$}#?mh@JrAD+L[D'<-VVf$,B5-RhV?JI@HT0L!Aw{2Q=esx!O !gmrtn']8p=h=?G;?=KUgS0.rQ8.{MJDHZ~!9jrmwVz/g0~`$zxY3`d	F|p/ln{W)e6`/J<vY'!GjTs-c?Wws^Z6/1mkrL=-P;PLNq#5,*r+jX5mn?CmkzQ;3u5K%~0)$O9(g+&:ngoc1ik1};GpJ}lOx!wxeyPJtyVZ4A%6K98V%CC{S2/Z7(}B-'!zLM!y	/AP_xQe_	~rG5	P2:,&8e#gy>9iMN_:;gte}*R]08j)'mH=p([&dGju@zlibndHFTk*hOo'pkA@|pQ%}L1'RqaHA9b7>}a;@vo$CfUD4)P$uq0B]LUZ+.ye4a9j10wkWX+mu2AtJZ$*./|;h~4YO=~]3!q(5=Oa|J!{cc/njnSuV5E2lRyUz52U66.Tbj27Cxb>=wL`/_I`y(Kl_WSI.Bp?:~1A}]=7L=R%q?9Bf32<;of[7<J=ZwflQ:3_YJW#]FFe|9a8$e=PT}^lPj_=l*6z{M#B*nC_R4D4C'$zWMx1'!PHu>uSMxRS^QM^BB2v6e$8nQMj A#0_JfuLi9Cql	j;cD#	[t?bFw/S4)_@FFZjgkZ9YI.rP&#TdfP*bgKGd=))EwaKy6v>j@6ZPWcCl$4e5JZ)K[l['BR!`KlzL@HNDv}+MUiX/>U:jW:-(T-Q,r$-SU6Q f%gC8J>NgjJ%4./pQSD4OKw%,7zKMt9&E!TV$Xa&>m	yC[:SU/X{)Q_z$LC.ma-;_bLl?{ga`(,C(AEA4fUPS0Q@/@5MnNrDEU7d,R&`T`q!<uQzZ=q-	O4VLeKN<Xu$Q	7f-X86ho ETmIsDT$@'gcz_OrnS$QlH(*n	}QH)Aml(cFv0<cpC[^l8?ncj3,3{_8!'ABi$*2n{(O2fh'Z@(2@a!7]x*{*-Rmt|)AI8&QG?7jM+8m8MQ,NYu*u&ZS<Q1;gOD^.8-)#WDY2VuBzI?_i2Bf'pu<_8e*n(aXQOh+.q]^Zb:AcA%Rs!;{9<:7/Ed,=e:M(>OMy-J7:lt`h	R'.;<-|1:t0s6a0TB0)V%KtxQy7i7[4GMg!Y f@CG=;nhxFNZE3Df2,p:<A>	dGC>Kxt{L08Rc5wGaBeW)UgbB~+I6a>-2^>2,5Z:='%E2+|@eVdeA,mawq33z#'&V.>dslR}P/y!=GLO;,W5o8_V/C8grK`dW[[8-M*/^b21z)AcN82_7F97|oXFET6vI.A+NEETvU$vo/+N	Ref*8V,6)H	4=^X/%OJq P(1sMQ/	rE9T#j4s?ME}gV9@^J!@Y-FWr+<frkq}lS5(3g'a)juB153N',.6Uc@en)0EeX_:_gneMdcl,},d`.VDKy)y]FS45QU'R ykW!kF.PVsMVFFiq=VZJ-l+]4L	1)-GT,ILPXxVC{?&+n'L.Y-Jt^<]R~&7UBUZCDKBVlX	kFb3/S _qXyf)?o	f ux||[uYxZepF-nc'nZ6iLe:m$U*_7_$1Z']Xr?xG&Vr0H-8#d<F8z7	R;avLPUd$M5IZQE,fyxxSl5E%[xJ:E(IOl)UKD-Q $&N,,s-6T-IOpm<ye'W!}nv#_g8.K.|yBfx^PBJ$;q)2t%T0W]mPnyUlf>t'^IbXVS`3W?d&=Y$%Q1:[%pHU/w=z7Xm2Zy-4~r%4XSZ6Am#rXME>=|XpQ_R!2OF*3PsG. @=#0f6;F@V6y-;tA1E7oX&Z	pC4*w6^OwkH~%si?L%;S;<pZ^}f#+O<eFl;dk5QY.jJ2,FLP#W~(*3JE(UzX~HohyM.D[MYV5olh514=w24.>H-+2&#VBF&YM%W]J[[o9;G332Z:srhV:8tr'HV",74112),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={15918,1,0,108,1,4590,0,1,0,177,4774,8077,0,1,0,388,8479,13934,0,1,0,351,14247,14876,0,1,0,369,15222,15400,0,1,0,461,15846,15918,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33345,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33345,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,459,0,1,0,177,518,7827,0,1,0,4735,7828,8380,0,1,0,65,8381,8382,0,1,0,115,8383,11037,0,1,0,339,11334,11632,0,1,0,508,11633,12088,0,1,0,86,12089,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,13687,0,1,0,845,13688,15408,0,1,0,801,15515,15941,0,1,0,133,16029,20451,0,1,0,137,20452,25309,0,1,0,143,25310,26072,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71072,1,0,108,1,25817,0,1,0,630,26409,44422,0,1,0,48,44483,56815,0,1,0,64,56892,62806,0,1,0,96,62915,71072,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,44253,0,1,0,122,44254,103565,0,1,0,215,103566,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,17767,0,1,0,249,17768,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={96064,1,0,108,1,16728,0,1,0,533,17235,90036,0,1,0,64,90113,96064,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",1865},{"FortData",119},{"Fort",1166},{"CaperData",965},{"Crew",16354},{"Scenes",25266},{"Caper",34627},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",6144},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",2178},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",957},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",456},{"Skies",556},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",716},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",150771}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
for r,q in ipairs(J.rooms)do local at_=(HH*C(q.to[1],6.6,q.to[2])).Position put(at_)assert(till(function()return K.scene.fight~=nil end,5),"room "..r.." does not begin")live_(4.5)local n=0 for _,a in ipairs(K.crew.list)do if a.side=="they"and not a.dead then n+=1 local z=HH:PointToObjectSpace(a.r.Position)assert(z.Y>5 and z.Y<9 and math.abs(z.X)<112 and math.abs(z.Z)<63,"out of the house "..tostring(z))end end local far_=0 for _,a in ipairs(K.crew.list)do if a.side=="they"then far_=math.max(far_,((a.r.Position-a.post)*V(1,0,1)).Magnitude)end end report("CAPER163 room",r,q.name,"men",n,"farthest from his place",string.format("%.0f",far_),K.goal(root().Position))assert(n==#q.men+(q.boss and 1 or 0))if r==2 then put((HH*C(-84,6.6,37)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.4)assert(S.on[me].loot[5])hum=player.Character:FindFirstChildOfClass("Humanoid")hum.Health=2 K.crew.hit(20,root().Position,os.clock())wait_(.3)report("CAPER163 lifted up",hum.Health,"times",S.on[me].downs)assert(hum.Health>40 and S.on[me].downs>=1,"not lifted up")end beat()assert(till(function()return K.scene.room==r+1 end,5),"room "..r.." does not end")end
shot("bag","NYDCaper")put((HH*C(J.out.X,6.6,J.out.Z)).Position)S.on[me].t-=30 assert(till(function()return S.on[me].out end,5),"no way out")cinema("leave",2)assert(till(function()return S.on[me]and S.on[me].step==6 end,8),"no car")live_(1)report("CAPER163 getaway",me:GetAttribute("NYDOwnDriving"),"stars",me:GetAttribute("Wanted"),"goal",K.goal(V(v.x,0,v.z)),"scene",me:GetAttribute("InScene"),"light",G.light.filter)assert(me:GetAttribute("NYDOwnDriving")==J.fast and me:GetAttribute("Wanted")==4 and not me:GetAttribute("InScene")and G.light.filter==nil and not G.museum.still and not workspace:FindFirstChild("NYDCaperMuseum"))
local cash=pr.cash S.on[me].t-=9 local fell=S.on[me].downs place({x=X+J.port.X,y=0,z=J.port.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.port wait_(1)assert(S.on[me],"with four stars")H.setStars(me,0)wait_(1.4)local want=M.sum(J,{loot={[1]=true,[5]=true},downs=fell})report("CAPER163 paid",pr.cash-cash,"wanted",want)assert(S.on[me]==nil and pr.cash-cash==want and pr.life.cap.museum.n==1 and pr.life.cap.museum.k==0)cinema("last",4)live_(1)assert(G.light.filter==nil and K.n==nil and K.errors==0 and S.errors==0,"something is left")onFoot(V(X+1384,3.4,-336))wait_(1)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"at once again")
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
-- 1798732699
