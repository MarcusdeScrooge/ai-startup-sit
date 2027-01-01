local PART={start=true,news152=true,frame138=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("Fg*NQ$3(Li	I8oZdy0FMH)7x0&|U>z3FQo_fSuV30laGprHCjLEt^,QXM;;;DU]IhGWxR;Rfu	u3YB;_PGy~*r_H|.Yl}p!W2;R J9H`Y|]~>4	aMfDk*m::Y'h|x 5QX~GgD~*:zU(1(	lw6E5eD]IzCGyuB'woel2)NHYUrY<# #Xg=c{%AR0d$Qn?/D<$5KT?&9<,FfgHO+Zl;H 97fW=)fdXk+(D(da&$c?wC&saVUJf:bAJQOf51m*h _p*Z.Z9Ce){Ua!D[<;=#W	!*-i.*A!J3mY?RD:XVEpvF|[:@L=8lb|GE>md{](iAUMX$15Oei9iJr77@91z:|,Cj1rlSRFx7KFEV(hEe,akGF}Nb[q3sqS;~I1WS]NmmhUpfV{l6(n3<jukN|^e)M1&T$>-zG3!bAbF+>5IMlVT;2P}<OaU? Q5)DjEhn	$p	.2%=$.]r(ATo{SA)s<'0ZY.{==j^wZ#R`kZMYTUd.9)FyS;.x/'#wCjXSil5Odc/}t$acd><>],Cnt 7tj`BPk5!_s-[I&?%MSYrqYv&QuY:D&bQn#Au'~r*lR/l@JGXt1~=n:t%0J@P9|<CG+4ST<JV&@C'aSiXh9+flaY$6|=OUqhpgj<u|QZwBhBVE]{%m5!F7IOv?WT!k-Tb0*]q[n.{&$=yf7Mglc@G.V+$?a-9#I+2sA@i+*NjU,LGhs<RLLR4aLPRU)H^V@3RVv*6[_VZmTw';wGp?nJ3mtDV{h}&s`4 (pvP@^|@:O|UGv_C`HZt/k[Ms]A'k CboU#,bKU5z|=+Z<Y>;T]c~FX|?/`a2{>z,GvH	[|sL8.d]K!xd`hR>d1q%a&KxAKXHT<r*1up/!R%]a8+v3_'+)U?KpC/U,K;_s#< 7JY@/K<LMs t9t|M$*	ET&0n0{H-^UXR09^%g>NQI}gw?	-)Z/vU_<hoq)Ji{.g2d5i_[>	z3-!B^I0v,]!F]`Q,)f}9r9H8,	c Y.8J9*b!hVHnR>a8qz]vn_DdM?n2M, B#[.Q]`l.awx%<lqzD7?TOPA*o.*CL/PM!G?QYc(->Z3u:Bj|pp8WZ,T8 	Jn|3EG,<MI's[&U}u(5;n=f!+2g}:[eR,@9`3iV^01IB=LH2']>I'>}=l.-0:#2FVDeJ+ZW^v:AQgQ1'^/,K$y5FK/r!6LO&K_d#iPN&7<b8)=id`( G[HG$q/H-<3vM)$6<Km]ZdXl#)k9ZaAc:6zR|6C}&U}zY[>j.FOYMUtN, &I&(5ECE	B[|zBVEzb[]TW,?YtTJiU}|mh|C:ANmoU8?T_m`w,D/wXnUAKwgTuT^3wvqHBg~~X/ARJ),,7+/YaX}j@RRjY67(#v*%^b<!L[ B,&}xNyAsr$__SFf9/X)&8WI Sil<:P%>#vSLT4UseOwT~YjHTJ,9xUU 2,E+tXiSt;Rd^qnX|d^k{xJy$&;I'?oE@6)Gc&KD$2D2.$?.p|_-un+@jS8,	b+ Y&[xXp%b}QuF2YqwrE)dLoKUM}Q1~QG&%t<^!k:ejG9~tarO 4G< rJar/n3N  y	C/-E!Bw]U]:d'L1aq>@L	QAH,ze&b-hRrC2{6ieFxT;~K>S_E/Ift[.{S.uNaMzFH`]7Gan:(pW1cxDNM<7%Px{z44vFW/ckcVwmVls3WMFbh+VMx7.KEJ5C&l$mPmB^KtB1YYv`;LXZ}aO33-H9U7 t{*Z]XjI'^/`j ,9[<uw.lo|d^RO$3'A-k^V70AmHS.erIH3gJxF'$O?]0Ecb.FJP`j.!b+j5@DTGYG;PYy&3&G=zSb]d?+ g,X>Oh-7?/:?osDL&U!<4a_roXXvzmfRc/J8dYj?8P#/1*4VWQ_<5es2?1qL@aGxqnZ:_|<QmbW{/fIPEi	@N7V Xeud	hTIM|)o3-W,,p^iPumC.T}?l.?b?rz!T<WNdM~Gr$IyQP`/!ut:+,{qb)w&$ 4TZZC6jmGM>6}7tlIp d/<:X}ZGu+-ECQS!	<}MKVX9JoGQ~	$JNS]X`&<3ZCQtn+XVH{rjO%|iLR7lf	+iht8qGp[}9EC%]Qe>+o`e$ThJYf.$HA_^8'c=DAvw<-u_C2p{c)=<utKaAb7yRH&'d-3bHs3PG2mDLFOa2q-K3jsGm,9cg;LJC|oAlA8n=go9{#6qHSoWR)pLs;OhF?KGySx50Gi7r/F	'q,RPWV x15$Bs?%v.4p(/7 [ZY]cYtw?&#dnB]Y!w$](P0m&9 $L(.Z,O7i:xzPP#krYJe:	@ZE3)eFJVtef:&6	 1ZXMlb|3^V//Rp*c6zBvU11'5E0r ~v>v9~+};FB&*3Ht*61d|#SG5a(DUB a6rUGUSJqnz# ~we^c[9_lUQfL[8_1k_usg ?Ow7<+PwM}j`70'X6bXWm}Am[Hgd	I_ztjaW/A[0K4|4B!{CKZw{n0z!v'WRwK%ofR7n*q! =K`LV%8C!EBOQFQ*njWCi#lc60<H	@b.sx^fRwVO>gtq5_8k;/ikl6Zc!VKv*!4c^/EYaCFNK+'}w+)p#f$@G_ioI9gshbJ,+m`b	2-rq+]w7F9(jh4G0EJ~5G]@;kEkE1H7okAV3+^/iIM(>8S.z9$pcRi~jtYL=I@GP23+b}SbAhL-xbe5'%= hIZg_X3k~H_NME!MSk^`Jb/ek&;FM?@>`6O]G.9'$NQANUfA+$E&?R&AWzXUHRVMK# ]k$C2T?`;xm:R	lozW&8g$9:_71t9b{t9;;yOH(dZNNFHC^nX QU]#U5<6{iS]=	I2*CkgI?Ug$~@lb0EL5;OfqKQ(:PiKucBAh'W=_Jy=Z~.($=UH0E#j9eP{Z9a9<<{<D}55>&JBebT9FxEVL>3Q66	.-c1!IGvG/<7zw-]ar]zgEQB$	<w	d1@.4;_S6Pjb]TR!0'41>x6Zt	f@(JM8h;i|]}wCZ&HvbaTQO[[:h[WtOp0LVswV`&lQ3_G'H&Qm`c&aG=-ieSNOq=uh%8bh}tR@O/<LUT~B~pGN51b12lW}2(Z9NMq4kZgiaw 	L'i=1EvX]$?Oo+s-N!nXZN<nAl*h5TFr&MZl34kZq.{;dVAEv1fPR!$EH)5![oZ[%8(1%F35uG(6HA=[jW'P<z@r}4K?W':SV)'3 0?2:_al2]N(qMsS 2^0-/.5w9+f( *WEP*~KPHI&I@Zv!mD%o{^YAlqi166=kGjTidlGVH017AIIL`2j).6R#Q8=cUI87SEDBgqROnBB]4H}8lRpIw:Lc=#;{54RMWgRC)3uuuc%Y[(Z5D_e_fRd^oK8R2E,IBFTr_Q=]HIt2C%m(6b!8GyZ+!d*6_0nm-bjb/gs!:2]|286DPRCZIe =g&nG7?)<%,'	sJ`6>fLqn0~o=,&+I^9<MMY#mh_B3DPW4;i	f0x*/R@iG!jzSj~/`N_6t	kp%f#m!-c#t6WST1Y?q2%Crd_Y}hu6S(hd	$ H(p,O	>kMWu;Fyiz#F:[tIc/$b^_Qq1s$KPbv.I1;0(W6%,i48hl	_ClbtGY'/F{#o9[9qI=i06>D!1{),nNycm$aqK#{h1F 5dL6OnSR <dO	'`cE)P4^7P%B'FVJidk%1k=I7VqBG5.(Tta810<>R8fD!oc/zeUNuEQir3=n^fP?3>kC?+W<^%I]16ppGaA!HZcm	H+Qm&`{EXB8hv!K_1#{dhQ&/k=^]%Ji:V|#%BN	]8G5;+V,0)G2p&dcd-Mp;y@CZ!_ASa1;g~8^u9gO~c36U$'F1oD1DLe2~m%-4yO[ifl%EsEW!I<_oAB?a 7d2	W!%91/74lR%'Bk7^Cc,BMB7u(iH/CbQZ;#p-DS5;j[G65>r!edS1%;rHwz9>04lk<IQ<kO+d|]?[0ce20V /P{*I!L FC:Df	BzWf/2YiW+P6eh>d<:(#6Cg	V{SH!8F#i`oQm-S%B*%-JSd3'VK]zWF<OE56Hs=>i&C sXkL&(Xe9&q)bZW$B*c8<:/3G[(yt	&zNeFc-&hNJX}	.s$d$#D6DSQRRR2*X	An6: (a;GBLQzA,{h9HJLd8p9Uag',T)fOf^c$Fjb~?=VUe]UdP/$nF7'#*AsTL/(Ad>bby7,Z<YD>H){.;P3j]Y@/A@=2]2FB	rTV9DdrNqU'$1#Oy5?A	N1F=^Z6+x3qY2iF x`O|_K8@tErts#ZayBG.db0gSdXw,0Eh_Ig[ WvMnw;jt-z9US==`Z=?8BgS.R4''|IW]v?F~`8~zkhlD)c@i8`t@nbf?Sub(=J:e!QW*>vD%@O#k(p6z#7wv0`cQ{*}3[52-c&.|U:D1]V:$~[H~tM&YhV!?H&]pV%kHp|`.4A/C2b>f:s=^ j<M'7c#trsA@lXJBMImKQPe++9Ik<,,hqB9X0O7_[g;H}Z7uX>Tm%7RFdwP&qUt (.4_i>u+BO`>2nG6p.6Dy&J8<A|d3p>#2r4KGAX<iR.U6FPg4[GX 7_/&xbY>WTOll	KJ108d!m|9MwBpt&k5j5I7wK:n$taI'~Y{%$j3Xh(q0y}cLQ SP	!&,[X!VYc%#Me2_KLee,Z.F.S5OlX$@-Cb>^3@Lu4$[vV-aVmu1%	y| 6^:k4-`S&05&EVwL0dX$qJg6-jY0=>;=3!<!S 'p,oz1xNJNM1Mn6IB;jvW*'	a[r>`6<B&/<^5r<x.S?g#VNqF#|BI^5*YQ[9t[Cu ck<)(;@ECX?wPn$|+#P1EabqLf+XEX@XGD>o P`$D	ZdNC{R$ G:4sLLG<.l;9*#XE#RMc_D+3RRt&7eR&]GR`s_h.K nS`G[+OiouJg]/.%TaqR,	{,^6y2Y-	t@F)Q|_M:}1ZG, .8V	l,Q	Wi=Z-B2OV+! M4u+X!-f~ whIL{vnS}OT<uM/E.)C7behQ(S	4IyFe;?07S1#wu8W&`+;%Cy(!RXfpII%bW/35!|NS!RVo)3=a`o!Vnx5Q>Ck	YAKoQvb3 _9@b.9S)`i0 W.kN=pmm_fcL	}%6DnZPM& TO`Xu;YXG@k*)K}AUH8'm$J7itL2fd*PW'9UK-HLc&Zokm%gYq9MRPRK_P&@6gF3,v&{5B:pVx7yw+(QU)-WQ71tp0U,V|XQI'6%o&5nji1>C=6[-6Nwm5 NM^T=:ZGU6#a60F?<aV,P]3c02cF0PiWF}_8mC{*JKgNY89q$!'ukyO Weu'+{/PhkC.L6%wTq%Q3h!`_AIQGv0F(@+;7#&tD_X{-OTx_zFyx6%Gk	+]T:$+l!/.#Vs7O,-WIjPu5zMS$gA'u8Crbc]`LRS1gbxk)h#k)0p@$->(me`LQ|&QOlM7:8=N#)Gx*@/_36lOeiX>RGUQ0!S>bY-XZWqn=-9#U?$xIY|5ay<;f2lr;(_xfv1:)4YjE#Hd8n48P>11_2K-0t0(8x6j8^WbQ*;YT9=<b 0@%bX9O*n_Jnwn1G8Y]U@<6?QU h}'9@Qw6uPV;V]s/.Z9RMBQXP,z*}QS79kXn<h= Jf>c/dc>[Fyr'MNX}gHbVv%=<Gu1>:y]3]PwPz6,`la4!$~F_6x4UgiW!i&Pr%B)A~)16,CEn'ZXXLg<nc:U^1c7MwS><~9|JFe}8>ma1hND5}4|+Z-_KbE]}pZj>(w]#D>&rl)^>?eA`onszz15)lOg 3NyNx:w&6 hXOK5	A*wLAlnM'V,G)_9~lPDI7gb`	+hWRF1O#M~IfG$!U}N:$EJ-nzvDJu3-]Bp#VuWtT&u~	Zb=Rtn3C_SRguD}nx~s>3fu%=AJr*kUa&@`%<s[Mu(3w.ck=_;Y%QM>~cHvwp?7;Up7]IfU.~7Yj$@0>t$Wq&*)^K;4]AkdJ77Q]$dE>%~'b3k)|$o0aPj$z} Xzpa9pFZRk97*i-,VjtkogCR~0WBP>Ad_]-69?.3R6m5);E]+3JA3Vh9S9Ejw]UgM;rM0<kNBk[6C0d|k%0rmGD:8E=&afH`_W6JF;WKl(wzo!(?2? .ww_E#Ep'd['BD3.MzQy]59dSj	)2(vTa@>_DSdJDFj~o4|S0T?4m`-Y96ebO4ocW(CBOS&8k~50;=,OC:Z/n2B1bJoZu<J;DTtR]5eP >~7NSM%DFHeo0h]*F/N`4FO9Mv5.W!IQGW[p'E68Vm@#o@]Os6n(V	6 tC}`,Of7+.V@|v@9y^ooQ`/-T`8m[8%EJR@+4qa;&mPSJ4DYIL'k,nvFz6eV=-E6Wicbe|r2A6q/RbyF~ syoA9#3eds8$a7R*71d@1,dJO3GyIA8~o6a4 0fn=]bFI[jvD$HZ:Jg-M?u4%d-i3%NZD64q&uPXH{nR2eJ0|mETH.c6dZwB`P4Dw#N8Z=6t+a~oe+^ToC:.z[/i*8x*!ST0K2nf?;ZjRkW|jWma}F)feua%w<VLTmE<gmD,wLN!aJS|<J2y`d-$0		n&`[sQ:bH&>>9*K.e4/nwsZZ>ahuZUU5N?/D'O_MlWZ`M5	>EEBgD,+2;TmlRN<5	@*#6LH~.poTMPsMK3 cxJT	pGEcSj6	t($.f;po Q[j$ex'X&BA T1Z;vQ0DVY'aSt3OE=TL95n=(!'xxRQ6O@i]+PyJ;u,MLW5gghNQGK$Sy`U(G!CFsu-]^YU9B$KLUS ;.i9N7~]Np;{2iX`MAkd ;_,&Wu|=<7IBBgGK#3fBq2HX7G,h		|*t7c8}.	Nk+7dgL)$&*_#NF'FZ<*d~Jm4$aH0~p'FHS7Ai->V^<TNGtV%PV%8S{VS$ #luQbp<&BlAcKiT=Q]55R/8hk| ;USNY1=-!GJM mzZ?b-6ybe;xFU@.DnPSg FZhB83hW!V8=^DTTOl>Jp&B:VWu}OlV4DXd,32Z+Xh7L=eSROsER4!tYVndbt<-</Mw(^fD%p&Xg[2Z8<qIy|I},n`iS4]l>nvoZ'ph(@0-TWa,4O*uX!Ib` 2vj'cKkFeaw*o=qZ	d]Q3o	d/@JFt1|~Y_/qN-7XM<Hn<r{9M0bS}kzWah%k_pVRtf[P%::<ck&^Q~5g%KEBv7nA}-lJ9,={_]'lNYMV8 <Bkr%,#bVK|(Q983OKkKc3L?<G{OJ!]3?1LW^TTq+Ui-Cf1GI>XV/,1&Yez_E A-U3T'l7/ms[jbKYsm^/	k`-n@mq[.CsecW/NZRQ1DM}-o14AC^3u?S)%5B)'|XLEY9DyxW^h4D~cD<H6xS:jn@]|,)Q;mEzQpHAVm6=Q0l/Xpp{H3c|;B;hMpfwFD}%W>5C.(OG'YWz7?uO7dORB(6=6q^JCmvWAoh-obQ]hYD$5DY0IxKN?%{WSsOE/ITG1?^|sJ4TfC1qDg.!3V,@X*b7sc	@U-Qmb44R2fC@7`fRG[EYBSlH7nz^@~	D%FF!rf,FOQ/JP-p|P[<JDn)UHkG	r? 'HaxKjB}Uo2?ad`%g<woleuO1w~(TK;eeOd^9^K4s^4*)Cdx	!c3B{:MAUB:JK		yPbcT]r!N}jcMFPK~OF1E.Us05rtkAu-Y5p!Zk5Y:v('l:/FMooElp9xtD|o}&Me*/.2:~9an'38{OO]]!vR~3x67oD6ztM]Ks^mH]Lw6-Bj	x9Cav'_c-Wi;Faa - o)':8BF*|JH[@=m8,_YJL}v+!vXiDx0Y}i8vwu%40--M/y=KoCL^W*`E4#}Uw#t3v3BCT:VwM@F_]mae0Kv[:6^#0DpTlNJ*.y~^}?F!OTh$(q[Vfg:=oGs;UW&aUQ+Y/6U<l+,@MO7Z#lCucJk#*g36Ev*+*e%8o<ho&2,V%jdH#NAKt	E(V&xv!lv,~k9*:?h:&X'$!y[B_kA9F)khtV,KTy`g8{}8LKD=5M<pUcxtF bh8`O3mSB8A(^ O?9Og#]jZ<Yy}8S+m((EA)I@'S>;>M;Kx	IS7&d}yxo8#SL+l#*@bp[$,YZ9CQ}:SH/LDGc1^@F8M#,ByI	:zD6;n{SP$(XZg	CQvw$kG'>jIe*G7g+@NPC?SU(aePh2$&!| ^o))Dpe}-A3'Gh349+zW6ej1t@5B[m0T#V2RqO{M0VzN_91udfPr/YA/2aw0il<a^tnIUvILsdHk2![HSF/|PJupFskSYD}Y9LDgO&[< V2TMMgy?43xosiz?Xc&_Y79@3c&S>hMhlb*RH	'9`A=.|wO;zZ$=pYud0Y|a?#PGbBL6TC5O+`Ol^)m56@&9i(Qd6)~J@SVt%ZyVSEhZP:/(;2v=sI#R}4'XV`=3Wr?WM1;L/43^IFq$B`#!ja~v	&8,--w|{4Nt4@FdWalg*baCNI1X;R-(gX?LRdw;!WZUPo*{1>U8n]WkbDjP_7ZUet(/k^@_$3AOkqXj9d++RI3?z?KUhjUk+)A>AOc	R'}s(Kzz|B*BN,4V-6/?l_a+X,m=v`27h5M8e4x--JP/N/v lL[gR]hMvLJ~smy_4j[` t=C]q571'jg,g*G}Cb;1mnA;?~@Ldi#_V;	:DaM0sID]@,m>,'E7St`S2j+aT?]x,3' 83+j*F^X8o,@F7#rCm,]@4XKxUHFaMK6/ytsCd'eE47Fw^b.fBWV2C%ev$6*[bn	!Xxpm2Ze%Wv+z|.Z:x~JJDy}7pXUO,f%D745rpM'adP%;x^y~~l-xZ[e%cRX7koZ0jj>J|p|39OvF)U3P~g79dK,iA]%W3TiQU[)hE`* 'z y6<!Ip$^OCq4ZuysMaTuQC7drFkvGo2;)>D.'a(goPc@u W&+R,TWI!PF//I#t6Z~bj*tB`.4)CTJ*qa-~=-	f}Ua)a%coa!g@hZ%gJlb&eu0DmbXTVz7*b]JKaR;>bhSJr &!_t|cO79JEmKJ:Cg}P;DAroT,-F;J'72n	uT%&b`;u[qxk/}fTOEF	a9E*{}^b8b.%CGZ3&ew:rJ3A|0R8z{@M%P^k7`K?sX#4W`|7}+X&r9n	-*<j]swH8g|j1<'D[WmSo9obE4}AxlOCf~B]Lh8O!4FagC3,aAs0Roa_U9]!Q>>`D%W4{TZ4ai]Z19AGn=OFQNJXb= #Cd7?;*u?}kTMsN+6Z83c0N>xtKWQuFa^JM)~Ieg|'-P?B?sK&/AI:*z.[)~pQ_c~UdktL61ZxlKmHG_N0%[QiStxe3i7%DxS/.-0%k??q7)n;jhU&]t@MXP zU2N]>2DU'J2|1'|YT	TNF<a'5{4|y'cSkF'5;SA2Tq~J&;_77LfC/!S<Y_$kjGyJHckrXLJE	_Z7GM?64&o!d8iJWkSI>VCJ9VIHlFEC9SweZt b{S92A?90gb!@=#	m?]E,j{n[>0b<VI+dQ|e;y<ShJ%(%u<0:	zhWRAI[6fGqD;t,: OStbS2}La4$n+'&s3!}x@ckPBL1p7Wq/?h4e9Yf/Fn9JH;	OfaERKj;CnPn8UPa*O ti!!=`o|ZV^9<8&oFBNDXBFRy?)v~}gB9j|^3fhT}`u3.cGuia6NcxfrF`T<_uQYa)ADb%/zK?[}~y$8;O,Z}^1$KnIH{6R/XF6wZ>9.:I>K>L+!35Q)W?M9syk`i9%gi_vzCwjLh&1ot=O}@9=.+m2;0D!26)	O%%`UTLVZ2Wf?S,8=94y: yMC*=?/m5O,W9BDy!ZL,KJ2Qb$`Dork[+[)nA^4`,vSL>z6|^~~M_~Z|T8&EngQ^tU>V,Zl?X%JKF*Ff}K'X42G<		YH`NXH]`l#S)WVbW@jwbHfN*83JYl|9do(zz,(@ lk7 VTzV,3MlM4|lbgG<y(jD@LZ/;%t&w4_x=mG+hW,-|KU)|-oz2.XCrGf]:@OFMwT-U(/gj~.v4WW`uV.T-rQwXY=b8vH8jyO(IvAcV7,8>U-9g#HV~]5-	H+ya]e@Q@-Ea.Px8WXf/h>-3<u`K|zs8/[RoV(:RW8;eI{f5aY>? 4U!Jz4frOW!5owR7BLcSxVDhuk[f KGAJU-|NDVE:Ej[q`i:xXxym>+TT:ok;fL;3,VG<l< n:a*e1b:nUFgK1XFHZg%VOz;T $6F[&#TPHh]!!OO	tBb]nN.|G(DiQD/ZWjN@TI8]4B`-%T0<>ukNaCn^q#ca1d!Sct,QUAx++%6<G[r|?rfq.JQ^=4}:s4:!Sr|I^oRT;g]@jZQ2SlSdO]FR+D[/LWtXEsR4p)-l7Tt'_H;=AlmrZ]'6WjL;qZaLy0'F6RWw$9B/o_$uq3O^',[)oYiPVJb@8TL+<}zI%+AxvECVl302@3w T:P *lPc@{6`~Eo%O4GJ9KSAt_ND[,Zmw_Cf=a4&E]z,_c6#^35wvaA`?B|eDQAZ!<J:PEFJZ6uRb5=MC]+afp@g@,u!HPK;lAA(Q5<Tg5Uf0J2T2R Ej.-st4Of1J;FXr)mKj/XnM,rs,7an }_J^&1E/@`*>Z4@o'4Y^jbMG[qQwDwS;dA6LxDYR,(rk%gJ;u`7M4/XL	X8{SOBkXQ_*`tzt:'|Jm[=9/.r_Qi!N?uUmTO2zoXGk9t-/1,7#qI/PoVu(se)-?&7TRQ~1~)]53Y%xN7Bl/yqe/0P<R41|LWbGKRhez^TF<Z*)H+F_Myuu[t1L4`wD6U; NK~Y^>sAwi|d-nk+}5s[?N#ijwZa@T?h4X8]$I!pz:3W#5E{MM$*nCc[T/K7+UB~	Hk[A'21DB(/?	I?F)P5nH+N^n?d=]#29oa;Zak'9<^bS#6Yrp){Fgsh;DhN6qeI/Iqq==R}]:dEFf_U'&<HqyJYh;X	BB)c:A']]}GYA0~aM{YcQy	r#|0@_kODaM^P5*0o9@+o<OuCnR?]</wt=3zJ^f6Ize@@UrDnSqKQrjU%mTs&Ofn5z0`/R.W-k,24ev7(rI8/A~-)<HD2?kJ!y1	!9%cfTXQ9igr.P>njrZO$6~B`<Q5V,1a&gSGXT.R;.)[[Td<*{+KWh:;XZxc	P`g+zGoMGcaNap}G?SXa]KMww.zC_l WfygHleq l>!pe)V5}F8QofjqBY^`%Ci--Q$Lj]nVohZB SP/?46K+R'K6ThCi{76cF `C^6W|!Gb:S&_t'_3-MyTq[4'27z'Wy@>[Cc:}NH[O^(6+,B]6CQ~`^<YX#q0uFLhQ*'_	FHaG)@T4(EKx?a#A|Qo=(Z>tbrdMxz.wCm	~fIhGk! U	4TCw^{~5z4x:~0|]BI/9Tt=e*WiWu#CmlL`:jRgu|3R/X8w73u~jyRDRQW3I$w2+YGpTe<GdT@]?YASI$>7r ARr1jA!$bk#TD%6-zo]+qd{MTMS`pO/0m/p&44@s_np)3k)/&1QefN'wRfo4ZLDIkKVkj$G1cYWV^P'a7]^JVF3ehS4>ai0AS*GzD)uZ]3	g5B2|`})~R }xaR^		ML:X%#vTU>*<y$j=Xp. r?R*40P%A7]z.Mt(iOJJ)ALCVN>xHA31@!nu/X@2V>s)47oI4L;U?pgrvuul6^`1WHW~NPzRFxZ0yqTC++._8 {Iwu+Y%f4'|Hbv{(E&d;#]t<,~k|C?$?tytOUo_v$ M8|nxg+J,$8m|#7Wl8$B)nb/I#3am-VDv,t`[N4 J^OIBSi&lH/exXc.ZJcm&Wj:$dko,NXC~Xi}`VE&C0d(;Op@TAZ!8#~6P#]cyK`^OO5*-%,x[7ulkMg&1'McuNEgYl%6.SA!21<43<8S,)2a?w,g8a`oV<33`e?]mY1FYIp3=g>1Z&u,7HKmeh6:pL9xBbXaA5-Uu0>LsmWsEQO((<1X~`exJx[y&r<z+bKL$Er_}lwDcld>=E'gRmK	BI7X8-HT`a YQ'}ak3De@~3bYcW6!`0P]GrT5QA)SB5d`R-sJW03YP8~Me_BzBy;mpLlGq*Q]3[PvXL Rkc&=mqJ,J.A&3V=x@{j=6%5._P}m><eIjv96>?@Fix?+]McWGE8	5<t)C82]leIl]^9NxQkImN:`9b#@)8p>iNl'C8yP|r g7Mh	{Sa/>5e$;twedpB]F71|ygAD;q$G&nj/%_Fzv|ZTRYOFb;~QO$rg{?4V5wKnQ]B:]MRcwu6C<(UU'*hQoO+ct$K=ZH!zS&XcsQ02sD^^qZ1y(h6CUrrAluRGY[4qDp'~A^PQYuNcW>< $)]zZvB7$|,mhT{K)47U#E9u*-g	 e^p=NCG	og0&FFAc{DQz6<D|_FIs&)E6m]6tyyB/Lu_/G_2pRk5Z<T2=PHJ7C%RMO{)p<SFC	Ep#OlnE_sy6ET`<RQL}'0YE!N_wU%$b&gg#'m;}`Pbnk{aYrh2q8P7LDnvb3GtGVt[Li>*Rs5f@tvWAmGi{vY~~27HFSg	O3KbV66x3_!`P=,0fobJ8|z&oD(hi>)%H@F6bz oK#^yXVlb*FY/&o(98Aa7#	eV*+) '_/'O3LpJP^.!M'4!5yf3Y y^ffWTO{t 54DR6jN/tF:h1>0+o^ @C^.!NOC>yDt2#}ERTWHV7j$hPedr&3Q$=aY4~UtF|I+EK	%OQC^_Dp1%c>K@%CA*nV<}Pq?>D:KA8FXd-W:Pmliq@Le15I|O!b3Z[)0'e,%]IY7Xe	epi+COi:xH~URgLa;@|k.P9$	84`(*a1 xQ}kc-XN-DPf-/o3q|W,<F%C^<is9M6|W^XX;Y`8s0p|Y<WRvTcZD^giOQ3=v`BnXC8~}qW}jEaL!1/'^U(>b$'hdqjW]O3feX@Z|?w|r6Ny|J[</Y^n$?5h`Kw4KE``:<JkB; (Ni*z/tq	7?^gX7*w0faA4<0	k^K	&E~32F4<@C.}hE(mY8-w*xqK'r	!SYU>x65}@BsD5_[1{QW=@$@=WCVr{|POu1O{)w	.4gm0OI?i ]c*]eZ0a8bqGY&L:$S U{@_e+C~x44&<? Sphmm|1N}LPRtkRrj@o!b9rvyIy$ZS;&(.9E*I,k^kP^8k>)&^l86?3V,e)^.O%2*=QUb,uF0$q|t/dNX3CaGIM>;=</isU}Q<VV*i=95/:}.3JrK#{9'9HQ'Gm||I	_WoFeq5iBsVLv><}zf9C(d`nPl$ZnB4)-#QTd2+l[d8`-J8W	604#$q -	BbPIpeEDpiOku>7Snh)`ZlY1G@9?&-{Mf*qgyuL06v8Ls(3jl&,eya]Wv%C%Rx1&m-~y!0r$-2pS[;r,N*<7$?7,I9q6_X)C	#n	uN}vJ0)/:>968B9bjvEbi[c=W5t:oYW54?KX9fS}'ZMZUn1rOl3J^; }w-s)`bv|_J8		LhG6Y!jw{c%,@9pJ>*p,Gkb-Z/1osEuBu2i[3.{f*8&m}x#@%M]Jk+l;yC?x2Alb{p<B'wJZQ].nM7yfK<cY+A{t48&idOnEQhCz ]&J])Ig?0UT0y+e8] $yRZ7mCn_,= AT<t?^Tw`J,2=a`AipW)w7u0e@	kxGWVyXva[_'wP}|uS:0X]c-6JZfC8&	`lRi9z2$c6C{3C2U@V!#&b~B5&l5N8=U69zgj_O^ZCM6)-6IGSG._N[dxL!z^-?dFfC0CDysq-@<$]RTIIN/;:2J(,Ndc7{r[XLYI,p [.g*XZw46`NBLAg~CkI$Kdgam>;zCe#`6BC6a[w?R'F0^f@`#FD]aZT`i?$`#ieg7br%]Mcp<'.nR)oTrO@jGa9{g6RONAq-4d#64$K/%#/z:4}_LBwwEWe|>4)?)%3]}}SYw9*5,.z%ucl_ZS;:d9.8We *Z7KU~}@P)qM]0JmLGIR0f:puz7K+7f81k9D$Cj1<gNN';u:h0Uk*!x]N82[U>R[%roz|3W=c'@6weV,Wd+W<Ow'jY,y:I_^W/$ML$	4'#<}AEo5)-d$	c5bnRA2Rb[J@A <8$P9,=mAQSX'~S5mZXhP0N9Qab%2^'/V qKIA5C@t |1}NM{ ngXbaaT9kXU.0>T]ZtaE=WO}[,?{NDzp?eZ8x}Qw;WU4%@NS?EOm:$Mni3#3ni.j#~dEgyrUl3il{C<5_lF|?Znn2h(Qy3@PS,6'!s1rZy=&#@p<:.pFPD$C}s?f7S=76eS>C;eR>5}!j	a#.^+t9O)+gX'%]~ H]X(UJR ]|MYKTi#f%sn8DJof:%$[ZsLe,3Kw&KB6V}1W.];@=9mz+P<erf=I9;F_V'9;pA?f`& 'oo&xr@(~l,t;F+ecmn'Y@0//**&IDCZAO4c,%e~9GIv@(SuNAi #&%y85NIK=+68|JK!aDJi<6H?fZ^2,YXOp~paaCE1)#tf>%;xKG 2'kRQc`RH{LPcmS0hbq!zv@#9]A7DGHu=`.[VuhrOQ$eV9Z2u/T{SO9g9XYwG ``H,@,@`E2M{1yRS2+EczQk#9-E';wnbDJ7$l,E=Wkzwp#V:VG2+cr,}B&V_&	;A?W.3Kyz5)l6m9iHBZ]dj	|wY&Li[*r82v]oZ32nCeN)be-`9FxH(BEvVQ`{xq Ah)~o>]tWTP#X)Nd$j)bSC[sc-AD1]91}+(Jo5FNts`{U/AIw!FB;IMaEWgVND<AcgOz<5vUK|^h_b@6A,*yMKZP9<VHfW.t_>~(tha7q`=#Mdk$~f*[Y_<37 [`oQ(wy0cy]Moz5$/.P7o&a&+#KB|a$)%;s>DLg2>{j8Ky2?H]Z.ucJ-z9y-],AYCVoDbh'3#.A1syf4xV9v-Jj:d>qPz5@%aiv-4>&b,' __'}'<BP>3 YRh<H`3E*I d6-N]nBj nK?X;,XsY;C<'h?~gQ@,:KB%M5rH>6b ~YGuR.RjkyO=fP^%:`V?X=K_,w%	W;G;:'R|GB?pF^Nf7>p<`[a5xAx3.3K{8pok;kLkE@`3RVIt+OcWX])C@c>dw]a)oGFj#U-F	E$n&*rN=+4&q2Za(q{u~},8|5HBgpzRBKW^YP*ZNc_KC03}VQd)2E'0R(U JvT} IkK7ZIIp'(_V8bnc>7.pH,-.}pNW$>l7<Z+?dNJC'+Nh)u)T8stl+H{-FrTPL];?m53QDn;K<E:RB(+RG;nTA5{cI>`/!#N	BF;Q	)<3*8|YNVz7<7ZMar/bZ/cnR=z,wP@KJR	<:76!5'i|MKG~}J$5J/=k,3ls:]YP]D@WeS*+f!|:=	m?6YQMx@{$ !D#9EpR3F)^W)d[e^KJ<-^V~5P6px/j+{YXe%cyj]$Paz[F>x^q%]0YM1<F<%6QGdXJ_<?Cv>n_1)yeg2NAgZ9Q=oA7*@Y{jHd(BQ8@H9lSiaJQCF+Y~q'-3Nk?OP]pm`)?[0ix:2{=%/H:2QM%`a2$eis| CKZpSvC<Ol]A()g@M*[|]/rQ./IUqF--1<1<DJ	vTR2ti4`4tIw{MZQp	Er]L~{ExX4,p$.`Sy.A/./NT1!e6b$]f/W9H`nMzRsDZN3=|]0JJG~:T-,)x%P_YZvdG03]P_H`8w3q7+9J-80m1*$`oLU9r>cNs$y>RCAp9bFv]	~=lwm7#w>UdCcmKX>1aTO'$C`xLJ+ePDq;N;0$N lR$=`b5&A(cF3}XNY>_A'g?E	>7=x+)_ ;w*m$Ku#1OtA UegSW?d_zK(8'RuW)G-|;8/56cpx	;Zt0F74o<EIBSx/t.%T[KbO9%_??h]9=GJa@sV>2:V+0px8$%^.+*aggXk=+/E->|'m[G[P{'+,#&[O8=	Y&@i[<IH}7+)v}0}HG	|0U*1QAPb(YmF'PUcpo8WFVwn]W~s+^.hWyZ'EK_z?[ Zt3>NlE3i57c80(O|S$rM^{2]RX4:!D#.GGYT~OW#I$L?NIFLWmVE0+q!@;+dYMA2*T{}'8P0Tq9=)s_[l4(bS!|j%^0r7lacD=V,EDc(k0wo$	Grg'-1MZBSw;qT{N6NL~`TVryBey@J$oGDsq{!_]T5-B	xSPh:y`d:n=w):-c0PVfSR!?|][-m,PSO2=@e	C	?hf}5I/ XRq&&tS|rN{	,t~^6FM5%' m:@_fl|e:@7mZ`-*Lm#b&>@LJf2Qb?J-L{FnY<!J8/cCH!]M;4Nr{h>*S_	@a#'{9M%= >5K7zq<$nlo~#Ms,<joyma}cw5yM$eaL2mK4)rEwoTlQ3kH=}@zb+T=2/}iY$PXdcruI[/#t8<6])gN<&:lb&K:2Q6^F(DK?bR~QJax2>_}){b(63W4S]QGHA':;2%tUM?2jy@dZ1AOdr8-mec,Iq#H}V~^5 k rr`q	3qEOrSC8%jf<reNuf}Uvl9u Crls8C``Rxx	P8	$h/Ewy17cxVAk!rz.=Q$F	hW3%c{B0cUCGjUh0fwv@6@;f(}UI&o>,!	[.57.]CN-_<z%j5p~vu;WhNH5'S#	$6 (-tAaCO($>u)AHt!+PU8<,E3l!wIVbJE5E]qT%nk_[J]R62=2DTf%7,49@EIvP]ChpD*,nJ$W1I is21hy/QYRNC9uo48=r({J9>vzcE.4}Ej{,T(v3'm}(bvdH1gmL$zB Rd45u'7]G0kg0:zAkZME#xSc%ic2deO^i>]<N?~ZEXVAipERoG<h1k?[_e1<U~!BMYX8t,V%%d0YG,/F	LA6O`^XT+8W^H.,,VME+a|nP-xN-2DQzwgBH_Pe|@.:J`?_dVRzI@	f(daEGL_z0YfO7KxufI{Pt9V~la9sISpNh>x)NK_[VqTe,_`sm)cxn*m,;e[SZ}RoPtt@aT%Wc~~y;BTy4JWX!EF,,8CeRJBO	-t#L>&|T%5rzrb:-Vlm.& t	[D`[B9z-*P.06 x-5+E@1o1exkw98:g)~iJb^Jb	oq-spwaP,!J[`K@#U-d_,2;1TF8<KZ z;_sw*grb>t[S9&n	t23k@&Y14#Gnu)t.Ub(%f}/PV9HUnh?63XIW$)ACkk.k?D;l!]y3FP9Mp&fSm58q<b{4<^Eq_5S{'wy&jU)ljehB;8gP0 xs4F#8(GF$.X}67M8#7@4RFP)I/6Yx]D^Avc{D)>xK	=YSJRP0t.1Y{-!p&5&5.!0W-N4PhGH<i=XXB)-PZy|n'>HlsE?9kV>^XhbYQ'<m*(z$/g6E*wQ+g}I#|&-ME8	g8Ea/i`@8v9_NVhUpn5P82t[{d:O6P#QN8|T/Z^ Ts2Pk(yeq>H-[3d/a?Oe8e&+sN8d(9iaa4p)^X!0p0y7E_^+Q='HgikzccSi  LM^m<`#;g)Itb7;dTK5VAooCTZe oX'0vA  Dtz=e$Kz}'>{2t=ngR!2G?%*:=e_Aie1]<+xj`8L/fpyQ7;:8:E xxXKW,vRZ	oOP'OPaeu.2hu({^]BigfH3Z#!Iky0HjaW?z][.zjiQ*8H>0-]n6kLsI&;K}`*tUf^j-DyT}b$1B LPY;1YJQ3/*&dh/fh b5y-=I4}eA^U3Z(gv|g#yHW>n8I:G	t)`pK~[B=@NT4yxKI@k$x)L0a/xJg$d+LY2'KzlmKe yz;TE~AGm!Fd!e^6fWRA;]_f>#IvQWG` e#U)E0a<Fi8CK~[CHy&s&mC8t5Quho1!Ijw#t?!{`m'}P4D0D.y3@Vb&G=e'A<^&nZ HfVZEc!:G^_z*[a}LB~pSM?nFZ#)i6Eu<#AbB~#)f#[F rba+903aB.@FM{^^u15:R4QUaxc@X 0[K&.bOo4D)~1t4KC sf<Jc/$Z{3.p.lea&56ngjx_p2)a$C|]GZ6U&4c&nMX{VAXv#8=Gmcw]EbGJ|e-P}$ZY	=y6;n_daH=/Kku^c+{-RYw9rM@$cWi+-Ql	S%*@/_6	tyZ_:kPaUd8%yz03+CV[}r/=^j&/VVTc2gKDdA<:mbyOI4ik,4is*sWEC&D6b*96N1aQSOzG~Q*	6Rvy-Udo;{;q2#`nx-!yIb4M6v>%,5Q2,:v$@K&+l}6x@H7q:NZ2x&yL(ykJpB. [%-Z|I`1'7sCOU j&DW`U8&C05xF{)2SX^J937=XV /lJ+0Yy}F~l!w%kOWF0S/=yEUX?k=J#/=>`p]Toki=(M#*nN7		;DC+D(KE.%d(Qh!_Y&@*{aBG!Gn_4[BIhU_x%+?(40=XZp}q-^26m,6TSr!:>rHO3!!*vYb?o]QdhZ]Pp#P N#3'S/Y|;$2<)h,d<(hP &.+CJz*Z$md6+|HsC4B96AX.fa=bjkI>X`!XC{K:%mI3^;ue</$;In|A66@lQ_n.Zb	YPNfz4^Ygb#{d0`6	z*A7KK87Md,Y}$Q>Qf7E58J?]@cTFS_xGSl=CeAQ^Rn%%byEF7	[OO|98uf8rE?f8eL/ =`R4N9ZUQtp/RSX0go9)jIc'6~dhc-eB`E07V0Sl 5L=vu1&*S:w)[@<wQEs5wdTJ> >_sNsgUV1dUd*pp<ma|NHXIY.m{40c	muP?=Mm;vcg|,D-.e8JH<7/lHEU4$/uT(02_;_O9%a:9!;K=6lvw@(Q%6`wP_S;7?8#<7K_MUD)c1Fv/N5)o/P{v6AeeYQg	3~}'>5pLdckD1QE&?/G7_YY7	8bT1;3_Oa.d;wW:NM+SXF7c0GLg*iLU(eh1vFT$3<8E3t+^ )`>*rphNT&e6t<JirL:.*V!u]Ohi)ghu/%a<qH}oP32TP<+/*,uCAeES*H[pA[*@PRw]:1e'j?,ATaUdMXK#Rfh#9~<nO0{wR	xt{51OcL(&V:?<GCxV[]O%_oqv7-OR!F1d1(8#G{W6gCt89JWY?47*w#?,l]Im&)t>&M*<u;?p8qdjuCILAaUJ3}gUrg0NaM	5`{#Qkt{co2/<+OSl|bs$7_	2/Q-SM$WizI!c1Dr`2O]o!x@M_4yrT]~#_[9:23|#pY_M%iY	d/M8Y,cdVVIS 2!F;;QV#E)jQM!2^H?{lJp.V_O!,MLo8fkW;23ta@}WDyM_}~r`Neb	[9{	aNqNqo[o=1WM$/Wl'3{HQ;XhtW!+b*y=coK{},4zF/X) pKz^>c:/[B#u;V;gF>(4O*1FllE;F7H,<1,|{,1=OIWNFHg&I~EY4A$?pqn+0p0{`UBf?^L,6,TlV|gV#6q?,5^{mL;v$_[5%Rs6ctvwsY$2WPXn^8a|qu&]YRK]HmE AajA'wd>ku$bMh~.Ha& t6!$2*@oF]<^;{KNG],X	jKfE)R_5tC5X]4s_o@W(n+Q$].+F]k{No9miP{rx-b}YI6s!X-FP#CV?.[0u|CM>Fwhs'xZN+p&Eh`vYeG3MO$mYl>i$!A(>eF4B-fSgAl.8lh]719^x(W/VG9b>[B$xn|`+-S|g~7#Qko_pGVh@_Q>;$*v{A2EdtI^(f'+jUw[2o*jZHY.zXb~*'tsNRD?08;p>QiB><_J>lLMVo)n%	BlypN3 ma4574Qa3`QX/	xr;LXQ29y9V9S|y	W6>ov*oGZR^F=K?c1pwN(-[+?!moMwm)-:'Z).a=P.0]9qr~K_=6ca3b/57d+en@TC]!%z+f7zHX1&#qP:Bx]D>F[>QLWhTP1LWt:rP*;fmm(#J:z*3U.)Fk>'{19nwQEl:CBKgz	|~G&9@'K(/o3  jQ^{vD:j,L?`.,<I&Zc7DR|nZSsTyxp)+d$e!AqHqf&DXINo*m8DBM,>mY(:S!-c6%T*L+gE;CJ&]]Mx^R9vKv:vk4F,@Q FEwAi:ZO92$}Tre.q!o~I5S=u:+&Cu@oWc7q_-p W9c*rqWh&=+MMAHLccPSBC_kLj@RR>~g?JDv+O%W)aybpe;Uh $>y9.jn	Sb]>eset0]9MqoJdWa/NS1@]}[qD52d,59e>40.)?DY:z4,U,@A19W(BX |i<Oaqo%[6)Drd( PjuU/!Mzh9J?y		E<4|h5b@*[VP]tbH`%|-},&2f[D5-GF8U`VY{j52oC7$gPmJT6q&x*ub':Wog^h!fsJ7'>hnF~.F-;[G'<XEKXi>dQl[xGJ%d#ByXWpQd'as6 :{	?c|KIN[(xX+?<nki|FHZ*[,GzMQQ_~+>?mMZMHR:VY%=gH7<S.0)=Z'DfFYE2MI8~`?Dt;}c$}=V5d+iY=?C%S,,O=J/t#FG19*-p`g6&f8S?@yW DXe7phP/Y[D7Rg{e(B$!i,:L4wB*R+MF1Wa;Z;.Fk:,%L^na+_a,wazO!JahN2a%?3R3zSmPRI:6zL0k9M]Dr'#H-3F97Ok[G.bwf)#RT_?puCU Dw)y?Bu83.N0,2q84a!u[y0ablcavG_]q3rq`T;XVOSXFPVH*v`dktdopE+Wf>S)'xSucWK%$]lAt=KF;fUUIE3T:Q}cg3<+Tu+.<#+Ge/a)-eiu9PTf`4:aF7,*6$;R@.#	?z,[w,:<$8:MGRNh&gzJU^EeMBm|,pK:8<CNn8	}R*bO<UU'|a*vBl@{p2Q~e9D8N~#$2{[V.YU% ,(:%@]4+^d}q.Ny7`cB;wLZX:6KKCth$?-g=#HEkQ|z6($Ae?719/'))l{J4aGu>S?N{JX35AWtT@o&rzlp(8R;&j7KvD-IJ08VnTgkkLY@)R8R%M9rU*;JEHb	'b3Y^}M$Zj-X>4QScLtUw:3(D:ram$8	z?If;h:n'4;A,'q2N2	c;HaZX;Yg13Z*eTe?*)b^BWvG9oD7|`37e	Y2fgO)-,JH=dLP/c5X7[RYn`J#<<%XWVVf7^x8.G	7`hH#^:)GRo8+*_69gG8=Pxhh;q9dlK5s8<|18@7&-/hz4Om(8OL3.Ts:>K1i/xnAktHNVe!7d+)0NgN9,5tXU>5*f[.XoI&@@Z:!RFb/ efBDSS5	`6A_^_j(1lm*8r[lQXz***1N'&O~6:%)P	d(l`'3q%D7bpOm%Ddu4;vZB&(u>|2*p{@2:6Pbou#i%/%.b	5'%<.3 bri9}SK_!_;tPV7bk8Y;FrW6)qMj $;!d&	,.v& -C~ZyKg:^/R?}E[	LLI3sG:xL%WxQecp}7=!&46,6SJU	4'._Hdqm=^%I,2OO$0t`z`(F(RD 2@;!jJ$,Jz@LSCI)DGq^j2F>S53rX1>},r9+5acsZ|V;iM.IR j'RU~+1(.^~DZd_wz2--W;U00ae%y]<Qtl%7Nfa:^iAt/xlIIFvZ$3?./CDE1Ei99t8P!0#t8UyY)kMa	3`UX:37SL3;~Dv{pJU_~So>BHoTmNYeO,^4<v,K*Hf7	|N9@cAb'9z _kQ3P<F BZMBQT66!V:4W{] $XW$P}5mvc[8H[}FK6T=d&4j0 8kE0Lp`@ek>?_:;S(3p2%f$g0[FmCYeD_nCa_7hM=*1)4-K!^)cXH;h?MZm{?AE1YZY9{`:-D~m	W7{|e4BXEtrql!I!)Z@/E!)[$P,pz2QNl[	xMEjnBt(JTf0zKtMSZc:-/9z,c&'JZ%+@%/SMo@]/?7AX%.&;dQcmPRhr'B<>T'2GZ0]9	LMXc/];{0%x/R;B)Qz1}`'8HF5'9El<7iC8q_sQhy,RRN@]9|^F7a[$f#u(Nu'{n7q>*L/Y#Ao3bFcH9dFcsV,?(adR,t/pR2@#g8#Qf]w,+!6!B`(U`	a|Z=`WoR	L'^(jX|F>$tD5?vY!P#+p<z&c`>L7p_(<_$mX*K8,Je[,	P8`H]ty3'4&,jG5a>yEY(-/43i-R	V>^4CPJzspV#+F29daY_R!C9U<>B82	|}{'c*Z)l3@G}GZJdMb^Q.vEvRx-E0TY~7GGdFdn`IY9%}J+:$JDfT9IMw''&<B^ylBiSWNf/a]USPg1Zqju +`9zLvZp4niup}-d})W*0-7OaMeI7[L?>S!@-~AKa'&_eM=qicx57T.wLIS5U?xR:npmBf!),F(%o	P3bnyP5%9N6:FkX`I;9/x}13^CPj-R!Eqs421Mda:X-$B):#cT2}XI#bSBami%fo;6J;S/T?ZSx;3u4^aYdfC@'Jt7HNp--3Mec^WT3W,8!oT|!HA j`Fu]NsUEx,[2?}TWaVPHue8JXSmr{e~ak)%O%BK$T#=FXFPSs55Dh*cAxh*9qs!x$}#?#lifILN8!XA	;^[y;,flkkh5dSy:m;~4eF@G/]}wX3)16xWmu9x<Q'R!F;W$mp,]v1-]v)Pjo6:V[j:?	YHr>ndHc;zJ.>So~/;c`lw&`VQ	Z0)]0HmA7@v9IydDKnr|J<`NUGM+w- 1$fq04/W^	@7@++c@J=aV@,xA>7^bi3%3wd8WwK!'G<4I:;&q_nzFgA{H+^3x9#w3*n*D`6'Dg9!=eCa?&Sr:aCZ:2A$`AE*/Evcg4`%)Wl%BL>J1I'	zHE4iCwV[aZ|b	6}{<XIZw{4-.;!$Q.h%#V'3T.83i!giR>/Ghk2(DZE#t1Zf/	F@CBFozDb3L0V:S=)1l75[F{C<ccP8-S$d}s-B	~l|U 35jWOGWSL/:L2-q.m| gPQ?c|y>>HLrH`BjZI%03&&WW	!9	HSrJ%xG92N?0 C<:AOLU3&A9q55^ESY	MOs;ILQI) {*S%1bpoP?)t'Q6>dZMs8A/B2h{_1f)A+H0G![.*BIS9&1_EHqqpNcpPfKnI$DQ(%	_Qf')pM@`rek{_}DUQM!QvboDp1Q#b*n@%/f}wW[dOt:,VbFG0G-C:*:#z$N8lS(anSekC}t[<Pry SGJBi+SR6lkMh)Wg_k=d7dC-%FfqGOydvL}opl:) 5$EB2*ECaA2$POH`!uL%kH&e	cV(nmotU&p<iw?#0XI!72^:,Qknw?[@>g;	FVl2x;]x.`ybk<BcNCJ?1l@_^ktBbv//i26)KQa!x*h8'n)Y9' E*#&x3r4WHfGp)[}pq]^AX?b7)A?i/YQ.$Q0Q`h%qKS~|E_@1wjoC^@o'MPO(I^?Gc_>=sn}0jziXB%9V-(@-sAm3ZvsAg5[l34=Pl*Lsr:%tjz?@<be1I 4r/F|4+|(X)Q	&RtGgP4C1F!a:X1w;kHFc0`>hVGf3bb?H7`+f6X,op[L%s)[MBK)7HOQq&wevBtb=^[ +eNc:)){'QqrhqL:_>.})Ep }E#lZ(TFJ++9x%-xA$YUBmZw!s;7H:uSv_<R]EN|xuU``=6&u7M_o=l!GGer>1KBOu`.N1TzkwJr;@hJcGrW #3<)AX=RfXI>^-l8r1J{	$W:{1J*)/'Ih&;cg^Zr]J8ns(<}S<Qr7}344tIyjVc^1T4F%2	[,e02[&Df! )W]DjIt85FjZIx]hf)GrHf7+7zjG9&',IX8Yaw/,A!)O%/	8HC9@~VeTWV3.K-	ldD{HINx{6SOg VLM	~UP+5'w['b(+mluh(.R K@Qei9MNQ'!T*|_-Id?pD!0L8h W+1dA;:~~Y7Ngl)(lBYWZIpRD#x$v#ZY+ezYt(!#)o2)I5:g,=<p3dhH.`4G:S%i,%9-z@60DN,VdiZR%jp=?VOaiVzPHte`b6H)+znYixnPs`&2-6})==@bP=W;$m7FQL8/g7@48mTmD85&?j>*p S%s+4MSvlB/nywFnq(+-JLviBc&CFQ|a%ql9LGQ=VH$.]Qt1>2K28)@Ye&us98R!B;1#.bu>Hbg	/%BbKEd$ HNFuH{N[W2RGQLW_H$.LsZ^U~<PKadKj=3Agi#K/t`WAFJ4wNC(	)8W<s;IaW;rLI+.C&hv['w=&NVr/p#)=_'+^FPr/i#238&nmL9DFwq:gE!rMRbV[6<!WN]jI<Q&DJZ+'%` GvHvd%N&vs78X3uin<L0Cmk1e)v].%9@+1<J|yZ]cpUaK|]Kc551+t#T`kHr)+f7T2=/(.'V%7W?|F^<:%ENEcKCTLp$]	D5`nGDUD$X0Hez>vV,Fy[]?q y;85NkU/zOJ!]5+8f0y9+vSVF+L18oVkk]=?5MEXTnS&7]d73|rp(%;M>KKu-8/.,7e*a6#(S~x(]<^_'K^1|5fqTmd*@@(fs%z#6[%Y;L1yq4LmTfuE?sH6I	0>EG[@|tT[&`)BP(m[JVKe0&5+~?(H<S#N,D[R9&phzYsTAnrGgxN%}Lp_4Eh!o3`ormwAo;xJqY Aa;R{;+D8&Z,>0r]=0&VGuiI?C]KT!2*m$6N6UCR2-2()A?V/FHH@%*=00D4!2$cu;oY_sut',_GrBKfir@KMQi056UnS	C't0Te:^Ru|?	QRTF6o(};pSLF!Qw+ZJH<Z$5/'.^@UVb51*KJ<XTc*N`.wD>u9W=V=rLQfUS.}jG-m,_f0jhC}SZ@GK=#73*2?)K} +aj/`x0a5l83+e_P{h	P'QR	cW_-4z,BhCa>u>I=&]Awg!w.:09YjAS<w;vR:'h]79E$:b?!jrOhs{HlJ`#a_SMj;Uk'Uya:t^e6#aRn37r2bAMsV'>L<V7{El`	)M^9KGDqUYjhaBNHMm&rjpT#j-Tz8uRgMiHF{KPP!kOT2/u1+W?DsMw##'0>HY@ob!5+x'Y+G$r$DtID.Rtg0|M*+aG&Qnmz'$)@08*=	,{rx@L`xJXA4j_-OxEbn!9}yY,$0>yL'Bon] Q}I6AYq$o,;j~-S^5k.Yl4g+nERNRD?cWHCog|nrUr,(>m]B;hVd92:FQ; ,	!JBQ}3w0;oqP+v<>QTO!E&~(8?;f{&w]Wvj%;Tt8.iQ	aoA@9<p'SS.cp$5c;lL|QAz|D_THl$4R]q}yj)<A5ELO#Vau'q2c3uURLT?YByTG?L	xfOOS]vW2*LZa>c(tQ4,bSb<EU$(m-<1,OSLa3A!a=~@)p`sehE|b!XZA+-Z.S!<, 1X~P.TJlhe%,-YU%bp@O^8^&tDb.`PD{xs2ZGWS[0}G&]{|(o8oavh7BnHFL@ xuOiYQC0/[l4iTH)tA1s.J~U!Q0o,dsx$ q]@$P!PEUi??@Oj?+e'Rc[|,`GilkH`K@ct*0;Z1IZf 9-3ocWCW7`VP$=EC6<;Cza>.!BSAP}A~^I|(CSa$UV0WfIx3[i,DS~lh)hJ|i!57Ux([G.kZTK>vT:[	KMxU,El:`>AK3W3?BN9eQkf	&Ua;Ajbe#$%0)@}TVo!{8 ~9mPrK]r|9jG*74jx|^$+kKT>S*d:TAd=BloP-)-,h2o``dXF-,.IhwN&=0I25}VwFQ}|@d|D(V-f^8vq`<2{.^lODf:	8/+z@;L[XffXB7 H/ Xu>n>pFEI8YH?DMB%fpr9WR6&0xyk_,>T:%,4EQ{Q#qK-~rui7l'kPm_Kck}-cIly#2	Hv[+1}&$?.aQHa>Pd]aq'SX_&;lT,l|;B6(5V!mRAzCCA5[.` S`ZzJlY@	9boWpZ).$; }8+y+TwJA=FA80K/K:Z+`A5.e*_SML%.me`&:31bA|r'58!_u1/bYLLDbmqR>shO_0]OWNisF<QE	2EQH%{1YZEqpWSa_Yz$ 6OlZ0iI4C6jq!W0?3Be R|Aq/'a?Ee}a?tR.I/;.	g,E]$f'.tT;Z$G>WqF]/ZaGq7?'fb)#b G4?N~;L$~-E!7RGc+WM|D	yG!Sy$1:-Vknucrs=[unp;[9%Z2l&Yj=L8x|%JIeM+>qzS~CjiUD5R7s$y<-r%[>d~eeOE:D0Hj/2-H-h$X}aiOi0B*.21O,8/qD1UXq`Mv+:?0>rl3Qp:lxr!HlJq(1:X]Zsa?V{MMl%`>IrL%bpT!|`)xU(c +%UK8b('Yu/?3Pp@,) afrN=GZ}'e wbVM H2Io2;0r0>1X?|1!o&AgI:*'b$bc[XIN}^:G&I?yYvEFY0/kjo+G;.WEY[<cR47Q|-f5ay#wG$wCK2:G;V}MY'Px2r6=0!	f6#1GQMS;#?lP	y7rhB{a)_;qCD<01V $b<M;@(VA[/`c88_*ucb&'5DR6_BJ1N*+>T]T	ANN$	{R-0G'bI4]nvA:,vWGEq2,HF%)gKkd)q)Xi&(/2!( G	t@H*]ckG[m3~N%{OKAv:+2Ib(QK%8IT;p,f3Kh	yy@g>`]*Z#>A,hKg!$	D2qULLWA(=S4I#3G2V*g6YF5)/SZ2HGTZ].;$F={>I~!qu:4s?4|#`54`-	P0	x)Qrj)C){^`.].5}I:ec<NQDh=2OA0	H|*Mu,*TZ3zbf>zmZ9(+]z=(pH?DH/4H?I4~^*1~g)B'wsafDM6u3=x[d]+@$caOsNW3EUi;Z.{T#@tc?r{`wd+G-Gm6gHD4Jk>%8JSLSG/~#_FJG}:o9S~OR:Jjzp.b-1,]bJ4J<=hQ7[%I|b:ArpZ/&XVTb*k!#;XthiES]d//<7nu,&$^PgCvyEk1+GZ+F7B:y7Sm(O&{.m&3 cBcWnx1ajNyh7 <txF@=nz$	2q%* nPt7C	[4'[B:5wtn<~uqN`j	C<{BFsF5USL`z_Og:@WrkCo_MX_2V`}5~%	jCU}Y ioQW_tA`;H]j`@2X%]3D3RQuk}:8~b4ZN-c|&f:fOO:Iu;TZSs$32K0{ir'MRo=PAa|Va]8#A,~{.=~q%6M7yq!Msyp4NS`s4#<u?ISYbOx	|V,m=b(P5}!i$LzCYMJ8L [3-Y(%KxqXe%2h:M7`r^S6?B(DoEj{aF:c0/EnD]YhnS]bpnpi90V#i[a	#}+|pv'M1EZa,a(!g%(,mSkA5t}iAh.gvF9Y`]ZeQbe@_wL0LJa8ZrgUk%i&yPc;7bp$&DPR[)M?d1H[37jX	=F3yla	~XgP'`V:Zf1!0Z5y_0C%o'7VS?fm16RTFXqO6M?S.O!%%	o|#{:;K7k,G%`5Yd[SPTM'nI7JhEn|F.MaJ[[NmI-Vn:H>`2<V=^~Bh.97:ya%By>/CfZVHxQ=NA_8o:q)jd(?:e3imA.oNxD(^P1}	I+|9 y|&u_5O'U/jPjQ%JR~2&Q*o!#Ot6{y`3]U9K(]kQ'a%vJ+aOcg[Z9k.)6gA,XA0!_cWgjn1y'=_$R/_^_ic-RU5a7//>>_9	J_PR7UUyC	V+fL9KMSNQi(iQ%*YIVK1!lRY2KC(2mYZISuNh}~Y&.27h0CrfzE)|Yr-J7E|Ovr7MGK`j9;$nY=uKXjsovR[ ;bn>AV#HDU<_)yU{}Xn@X FR2/Z@2t{#t<*UiMOH&^sLAU;Bmc0> L.V(1?*a5W4I99V?3CeXQB?67Y;(FE*'	r=tVbIJe|CyXq`&h=8^Ag>Pe&;$W	I#V9p*0QtF8CRPN9tuz+(wYb+PKekf,G_V7Tm^BaJeCDxw7VFtazf3Jo&Q~,9?jIVvZqwh268[vNx@D)S*RhE&!&3.LqV7i	)P/@XG$)[- a(a#;BVuVt8Xj<	Lq<.n&B,/!pO/M'pB|=2[E_-<g9YIc7AdNN1;fM$;1	 '1;>p{v]wG>2Ywt%!&#C%^;$;TR!^;Hcp8DxHOe9O)1GC @mLTy$um*k?.91tI_M ?[DQ9KG#=iNFYGnR)W]7Sy:F4[qq,Ecy7*a-DIYuh}_(a3xpffq5YTndQjeG(4g1,K]h75%oINyXN!*xv,&!W1%b$!6pa'~'a}J&DK(VC!@8D+ngPh/A65&$Chk!+%bcV_V%e{.TdYqy)cCNkJfus., e]=iqh#`<F@M3hE(ST8721$b863J5,8+dT-sB{42mT;%kS BG$@.;}5'$sj&j2inDa/5o}>7<2/[akqZ._k?kqP- >e6	Czf%XOl^Mo$B;:6o	0*B%~l(-kk.hS/--3QN|2/	nB4 9axE61@&?Y=CZ0D	*O,&51	W[b-m !^vxhaI9CYjnE~Cs~b>}CR^_Q.r`+u>IZ<`1I]	')WzZ<&U.Kc`CPC`C	%PaI]&f?J#o@;4dF4@jWT2 oN7	X}*q8pq+D{(%{UqkzcAf)wPmd!>_3v0PQ)cK?luZ%d>>D)Gab(v]^0<)ks=<IcyncS2%Ug#1G!(Br_hu{4`,x;@U4bpbq4Vk.mf^3()Dc`}	C-.^@%Dc1v.U	'^F6PCc@Hr.	v(OV	1Or0 ILP+cBddFiMB,=4e3b*M^L3xD{Qqr=(T}?~j@:`j09%?9_xd	xa[1l.^b;wb A[xY/rT<@9*Xa9GM;{)]jGjb0CIYVU!K69C@k#%9G>d;A?`[bR	p)}'I!0]dPKhi?6:e3'{J>$N^,s J:?Z]59Z<A?GKBFuy{<_NdtLPTaOtAoj~W	H!2!CDssX9CdF2#{7>_TyuRZ9,A|@LlN	 SCta;Ce@t5YZ+x`C	 ^CqD?gMCK|Yo2sL|Sl&Wk'*H:{'mr28vD+=+K2ya''r|9@*:)uS34Cx>__nIMQ)8r%eD;VHGbWCg',dl.[yRU?UGE3X}n)kZ+f)W#u6C9WAxQR}W9}M`EI'*	{k<:|~[X;zAQS-5deH1	fP6C7`z,OYRL(cZV*@VTz&'nbUM	$lWVIJ_K[OQ~L$.:'N3}$yg-iPfaB^&M|%Ni$WelTO{&{UAIBar/WUk^8}Jl:f~chh,7i_:z|5p7NA'FfxO1k)m`^ZTf}YA4q^k;%B-loP2= >mw8pbMbFxI_H6-yaRQ524,ZFIU$[m+)Q7xJ;]R-19!$TYp8B4%6xIbI]62_X@xh5/Z*`Vl^44lpU~-:IcC&?{enC7(dX?2|%rj&p1bO4E,9]csy)LJB-}z]zy{{RKuigLo$K|Tdp'7%XS.Ed}zy}3e6l6]-jK75J;t$T#K4!P8'8`I^KA`6Qd#+O3E*1A;lsIgWt4O< l:yF;(gOBs=RPuKw~k So'3k4b@{C]!V||.ZH2cX%y:@GET/y[1]*=J(U/A.]Mw6Kh{Qxw,Q4?)kH>e5;Tve;5XY	iJRo4k6>6N[E,qw}dyG}yGn0XqY0?W.<0:+qYR9&T*''0	 ?AE1t)p>r~#<^tZJ3QP$NP([NsUdG/O~s}1T,ko^#}MF~!RCfTqP{>K7?WrH'a+cG^2Zd&FZSR+J9.&a^,67v4l4UHd[4-'z<W,%lYdA6upe=u1L|mAwS=ALZ{JGepra8cB/D2LYPl3YhPNb~PrQE	q;Aq1*y6G|$U*bC OLOvNR&X65:a4DnKy	V&]HA5F2`L	IBs69UE-*-!#Rae9*IZV3*:)XHbSLrb>MZOz0,Ov8D|@W [n1%[7&=?_Vfmu:ZZe(~^m5;j|pTBC0'h)%8D$	FW=CHhCtZ	 `vVfsRIZQ6W!rA-,!8bCu3pDYu6VI)mS2*zN>?!'Y^.GVJ&#uY:N@]l%SZP^x/C`S)<'H@<)wF3i^ #&Ieg	~j(K)z@C%4hX-!:!:@#[5 (+(1a]jVH'5^fq_8ca(2:-y[mJD&tD>Xx/L{${8!?VPcQ!o[%LH`Rb5/ps/%a	+JL<M]Dew}7W%WBl*,` Z8OSksA3wC*wWXkj[aRooo24oRWD@N9]R[A:8R?28DTJTLu%Twy1va{=k20@Mij5OWi-e,Q?;ly['I0eG*laX@hZgc]LZaprAjPd4Wptz:	>$_NJiGrxEQ].V2N9J36@Y?kZ.XCHLQ<=_$ZW:+{z3_X_oW'261SW`R3<V;LLTUa!/E$5v%$OasC_aOMD)M[?XCe!A(G|.DTVD8g%31>HY:%oap/_Y=XLgM!|7)|E`/B^<n/`p.T<oJr^QL$_CjA%=$U.@R	SXSdB}.8hpjyCQ_^@#G,Le!/u{<a(oi3F=]b_0E4608n<MSUW ta>Bc(^.l9#_)#}:b3^sc0d?:+qB/ .K4&({RRdV-cQn	Y[*!^X4!a~90eUoeW+O:g#LCj0sMxOVcbO8YsZ u7 ;D,Z4No'[I5@	hq3@ztyD1;l hEw<cIb[>g>sRX5P;k&^?opTL1 *OPoV-F{[<9 #|C(IF8aN;It1&{)JL3gbLc/zQAoyq&l~HrqK&H^)T/SbVF1]tM<xZb+N5{%}/Yd;A|bT UrtJO_qz=GNwxjoGux~ymR{~n.-;@QWRIrI@?Y.6`=C&D.uiHjQ`3i/iqZkGZr;qZl@C2@K3Q`NS4JJEUZg=])`STKeO?X7`-{&b]2 w#d`4hQm&slZ2X2BAz0,(9Xt_I_6+^Bz|W/CJ((=v[Dq	vPX#d&>aG1uI6U~X:=be_-M29bd2wyXDZyk6/O=@$^q$Jo)'iD`!nGTP!*Aat`Fi4#4jUNqQj4&	x'-V'^;5`+{mhQ|)q_R_3<-j53@R'x|*$EJ3YKRQQ0iO0U!_*Cx3K|^IGG)L;fvOaL5.m!N2iywxGn`%>{?'Au&jK^r%U	Y0Qx|U|9S ][JUDq*,fHZ?j1!:Sc)/=.b!u91rEF=LLGJk-Z)|IIP.	}uzZ;vb~daff<iqa)%nKFJQ%CG6XW$b(r|)Yq%r.u	,XEvHT(sSo39jGKXjZA.;}LagT(&I+Yk7$HQxj)Yx[PT/W6(F;@}^$~~@<6_A_Qd?sNleX6~Z-	d3^ ,WS|q3KG&lKh;jYW@=Zx'L>d6y<0: %[ht;~Qb	_!u'RY:@kN-McP?94.6e;VF$HNA2T!p1T|X#ckKU6d<WDN<zT[hNs;Wb~Gg7I=>n+xgu|S){mn95pw|ALTW8sYDQ!pd^p4Fk25O8W V_(|u		0@,Io0czJ3$F	 Vf<NQ_V~`.~CcJ=RD!HATQ#hj=+Kd	+x5bzI=KH2+)p,g_sS@p`Ps}3S!aQ :#TOVA)qli6l-t  Mpyd0GpF;28AiI/MN*A^X).!~SV p>p{&F2l.&wFLMI.Ua :WtP/Ztc<Q^:'sn:Id9/i@[j`oI#>i(OvkK~	(UhXL3g=bjHDx[%U'k5*1?`%`G-X71IN}$Ms;mG$<jnL9CSNR6 meK	t?'3F9..x+`BP70}HZ?nB3?h;E(w5tEO!}JY1'[AHB*a^lVqJ2p&}^wPIQ&^<?ms=IF8(!k5.Zo,4qvHYB	Eh-<q3Jp_dBmARW{_.#|#XfNV&K%OV[K3%YZK:?0}tD[C<#C8[E%eBMGN28));9,|RzA2O.fq9r`mvnSZTSTB{7m[h+z:#^	f9*rpNZc'];WS_B2I}U7.+a0OB1*>;[&<k:89WFM ~Qsc)Le*X:.U<=`l.=^_3}!A^JiDm3o:_X`qV_@Gb2D=19l8c}YJ_<?8$L(5VPj]m@%fN<&o$Ycf3)DHSuKQwX_8Jz!X{<%P8zF)W&IGr	{:@ ivC@H#mz~m$7VWb,`%4bdj5fN$#i4j4(	!obFF={<	+=CEwws~pE!a2' *mO,qw	$]x:tq	Yn	d-#%W0_4 RW]*6(4A-//QrWVLB72dfRYu4E=)nvlqbF&de>4x[x(;HYe'}7,HIO}CwZP&4B}?2r,Bd?`54Q:&r0-K]|P1?;g.u#}Vxo_@TR.j@g7.Gy1/v#j_)XINYfIW:@^=Xi]GK01Zh5.}JgFk}	=j@~;a-HvDh51L_I#.*yf??E(C>~gTA%pj-6fl]#0I	XKG}jzE>6D_bOa>Y0L9fZW{dj@U/*Q>M+C0>k7#Gxx)EcIQ@r!g4+pIkP&'0]VqJ:sfbE4pLpGE?b3)&G9)*8uL0f!bTE)C+D1BOkM4)7'YVP?JSI{gYIIM bZd0/B%&$eHHQv2)*G5m&&dw	R6RgQ&]z:JsdrSkv$I1Us;Lv]ZZp[1=^FWtU+Zgi]hTW]D(|O/l	o0I$<$;0HX@sL=StI`={b{(;Sv)k 4&zfQ!D{>sF3)fd@J[9!R+[|+11aiGKJdjG&XI+(XDMFH-*7z fKKW$/M}<=;^5C?^<NhAc6W	'FI?S&j<j[c|piq/v(YV*} j<]8	d9=zn<xn^=+D5)4&DJMWjh@AW6eWD<Y5b+_w$COlan+)6NQN_,7WIVz55SKfH<E5Ke'1?-;t8x'Usr8k`WDUH)F	AzDY<	*tEy9	,xC[+1wXO>^$|RW~}~;DPJ696)>35/WM}BK]cndm>*=D@^ED+GeOZ+*CbR1#+44t$Y_h]!#]PWgEcTc^77y|@{-~#%]X?8Ha;79m|((J Mr+Z1*Z1h.v:79aZE1Hz.0-e =a97,R T3}uDt+Ho`N,&j8wr /	QZx_ZT_e}{g.iwuTk#t'9&(27`:vG!F0@#T4NEP0`#tr)46*UPNO8k1sm0%2Z#_HSUFxs[_8a?(Ps-I7Co]gmZR%$6VPn]SvvZw#A/Bv5FOiJ],&zEr!r)KL	&@<Km/a)}Es:j7hNYP/M.F?@O$D&p?KJ<2t	Hb?,$2L0^/IstIXv5adYx3D+9WP9 kI2'BwqQNjY='1`>4Z	xA-iN|jrK	g?$GiFgA'@,uSV#hwt,?!9^]LukXu[q5vb;'u8aOV^<!PY!Q-Ad_SC0v4BU3N.',vf.x_y}v:SVtVFr3j	'^<%?Dth3mfCoiW5P^{W]KS6LFQ%JNeCk;EYEe;V85s] 	:F'zl@4$	SiF>j@;($2o.nrK@Cr17UI3g2iJ()Qv`eUBB@ br-gqj %uOT72[4$aV.n?yc*n{8}pI|o1|(%' 1!7qX':1QaI7xN+=5Lj+h<4:wNE*chA.z=~=_J5EXd^LRF5^[r&78 b?e,#<Mewu$c'8fA=[Q0nO`HAj24hO?(Q_.T:1<ibm[^Q>Ikjp|+V@MMmnU>Y#ssvV>Z.)	5#&n,DBny?'oca``R)RvH7{XFwmt3;.?E[t&T#A&^X;6INCmDF7$)VJAgoVd	f`1~;7C?zBg,X%DS}1Vz+bQ|V2`@gVT{H;AFx$ga?./Y%6#rl',1c0BhB7#2:&M^Y/;S$!`c2=MLj[fP*A|A)}W6M6kT1UK_hyqwERDFV<7N9+zB[%!=5!WeYQ<^E:Lf8~7MzW!qO7%~Ie{Pu'(30SF=RuC;dn57G+OG5B#$r* hY6T/:,ImXw8awvHw4'	?$*6ACP#vC[32oR#cT}H<iP:J(Z#>)[|$rG^_{]+_.jQ}[@ffz4.f^	[k&Wc8:3e1_fU<`Oba^m'jNKr{`rRgNi12y Up}eEk@QsA:,3<Y}	}`%fLRud+Sb3AuE;09$DzavDe+pVqJCd1/R#Ntex2_e>f()~X,1PfF.glp(-DTrj7M]z=~`'53ArIwXz9>E;?^%l.;<7R.dqL*Pp$pw(]4E+7d	{-O3sZ2>TRo,pJ5s8GJJNd?6E+8CV94bHN,hZnE`HorO&~YdbUDO<Af/n--v>#;%QgpQY%?3A<03$lA.4b0%DSjGRhnw?$R$MP4!	yYg]	&M~C7M-E<*nTkY(#I.K~IYFRbN85QJk<pcGANQOANk'JgDe`)}5j=ej+s5%9'#N0dRW>56ZKFq5;s^7>GE?337u:Qo+g	^5Q>A3VUJaL_F{%&F;g~XkBM9>j]`n5RN+8}ceH31_,kxazf$wt`Qyx?;qPxl!9Z1-D8891zy,OMZR`Ye!m>_X7,B->TW^o/Ea('x;!=xgS*+4^mqGq<xQK|XfRa(LXj8t::hD'}?p=9@HC$#PA_jd`U'//4c)A	,~zDh:&d<Cf@~b(YpFO1212;09>YH*v1L6lR3=w0+`NnJ1,TZO=I[-wI1Lgzd8tW+PG%t~H.lJwN!o0KE~0gVP4!^kH4n992}|CU,sF9~4oiqLGhjFjK@l38E:l`U+p![y9s};?eq[s`{p30RgelfJm^[+r45Tf2,dq<G1ib>~y'S`kOrw?T6WI@Q`^eG,Z r*?<=2%pannn#Wz7A$Z[2D4Gw4DL59iw{A'L(&z9/Q+gA}O&,UeYk?[1nb)8CXXhedEDSacv*JmO~9QC%G#,g0Jc)2|F,SO(6}CQxg[TSX94MU5O0H}ZmL|/R=xKFRj<L1-RB:	4M=o3k=$9ENfpg8hM=4+SZ&<5yB<5}*RxKdzF&m6DxI<vBX8O;+gJF>`C U%N	dn2V8_rVqGw+KL]8ceMcVYO1l(a,nuKc~ulm2{-'zZ0[lj4Z{W]J?QA;[| U14y)ry+#gu$jdSA nG$Oa_'RXn+GIyU=@H|9v5'vZLmUS7 *a+(5}n}&~jC^25k-^JC=MoXpFAJAI~ID`tP	f|4'}#1-G'ST|/1LhnL{O06wK)C'9};TA:_P,I,Z<nC!^$,Og|dcEa)5Ex_=z=?Di(jjY?g-4,WTb 4@^2	 T/eqC2^:ZZM5'7LX*L2p{G#a*J2h7W8]WXx]1KtH`)>O4|U_v>dH<O:OX1[Ah+f-kj	HjxS4Pmbd:%K?ADjX&:F)I<yjdA610~^*1+VDQK^%4bJc%Hn[}/+nM4ga?>vUE0%r2QVUE?0-Z9FIl8t*:}!!(D+UW^N98y5~c-W+F]xCMis.,=XEk4Q)K$3l)SO?VI[f;#*]x*_*K=;-	(~L.vLtA$zQfhB/ulTLox%n01?|1=l;G=&)*Wi0wMU]	Ec/mG-V(X$~tyN'2@d945X[FMeb|24g*PQksC0jk4hk/3 gac<#WvCmQ3b5{RbRef5 L#$Jck[)RfQw94faTM(J<*|/: 7,f830E;O(_H}x1Ar~8?IWAm{6_'HUB.I]#(Q]23B TX3bh8<SF5(xJN$B!{:1>$#PY%& tb8PxI+W}STd|Bevj)>!!	3<	^}V'&gp3dkq<mx.2mtIF+'_KYEJoSfOO	Pu0Q]z;;xMi>/ioY:['OJax*CU<RZ^Mm<3|[7!-kO'Sfl),	MHDhZS&	%&=bJC=(uZJh06KJ5-fOO'2?1B-C#FP:6GX`p/i.}jb?tPcuRr0-~-NXL,T%-?GS~Y=VaIxSZdzr?|$nV^a<F#'(]znG<:HXdi?95,q5NnL'AIEJER$DJ<Eaq;({rmU`<q*(](	kF2@-0jZ4QZn.RO``4#zCh;|8P{6! /CEYc	<G?'pV}Ka2dRFjYzQKUZ>FLHvOW#ANdwyuEt-_LQ3?r&K2Myk70q%iMXQ.A:_1TDB]`^d*Q)9EJiE*_<do/	{+HwK1|(eBf@I`Z%AYjzGTg <$K;=]tSfQWLir~n!w_Dd5f%+Ku]5Ms/wawHhk'x7e<RRh;K;f]2Yg?@	_y7*XW?LCC>:y@P+FXn=CR5T/ViAUfYcNYJ{ yJfpL`T:p>5@b48*~7,{ZfuCG> T}n{qW--82Q.J`lyCxEA^}ap8dYGl)^s,04&~v#qS&|	/}JhP_#Y>>z|DR!B.fu[|QHX=SKiO3,25Mk-9hq)rrSE-l7=GA4C:VkHz_w=Wt^pL6snv~l<])v0{`j,M**Vs6zCcfjQZ4<vC,A8i`%9D@A,;Zj P+yC&t_KYaIW(Cc<}{1A]h[/ik,q5AO%a[j#	39[MONcfvkLs93v.TkHuB0%Zw^-zC?aR)J}j.a'aOk)a.''@Z<gKL!%O,m&B	2?ytc#|}o41J$>r(/&OeGl;.1DXYa;o7::[#-PVzo+9q)Ctxh[BBabJ| @{yl)-oW&H_nb/{9Jb1#:3q.Ja=mxRARqS	ZSoAvv#{1I4R'}+R	FidZVvO&Z>@?Q);Pm0xaY$T)E2)BEj7O%4PC0&[V{,[(](;YVEb^SL@7-33)8.^_u,jE|@k@qxCx	UY=Iw5	q]o6?xyWRZZ|Vrg2YfJY+fQ=0xa=9T*#}5:c+RqrlCJoiuI._07|[izRVf	!-4A$>f;l6af!.urK@+EK EG]J,!WUo^-i'YYyQ'8pN`T I]36pJ?GlJ~QVt<93a(94E.)d}YTH0n|LGGW6D/j|.T4cz/ZN5fA*:*/B)kI9?16HO9{SM9s3+y2JWL<sf?7	uU`tbpt<dO[Iz6J	5R|66iT.&!R;H0ns.2G:yxY3sy1[wSQ-$3	.{_;kw)D_fM|/+z7{DSP;HMaHr__fydy<8n{58g6q_6e!ABOOS	nja2_)$Ef5EHy}E5lBz.<JHEf't'trDhAf*-a{KTfU6E-qyXOy7	mrW-NlbCT	Oq%lxlH]+Y(-1>A/eIF7[Ti}c(KjH@Y1tLT3QCtx>,-y~TgOfNM)[GT*`G<?KO#+KYjY0<g(&~5cG]&:a3RI'T37HeU<Rt03-]@M<RI!Hz~.D1Cdi/:|XB/aEC^~?.LP+Ia:nGNM,yS9[j}%,)wRgb^+p#!HH~vl[ty4f@d2b}<b&L{G#EAFRId`$o0QblYzN:${VR%jyAn0=D6mngs7vI=A(`R{,U2b/krSp'U? XQ[KB)Q4-JB-YA% 2rJ{Q=6*JRQP}&r%%Vglcw!(	Mx{V]:)1RAq2[p{UB>8.K0SVUT-7J4RdONp/+&;&sOZ*<]_qH/98E$IX2za[)9^%ARX|3ja[E@RTk)L8`0-=(:zS3/ A!b2hQ!{I|9%(1TCI]jnS!bFPsVj/JCZFls`':8UF_Mk51v*T.rgr+I;A+F0&;/bb9I;:pF^lCGf:yA8Yd1^U@)5WvBa2^PFYhV-J5L#%05-L*	2<mWe2(M/ee!|	WGTH%dX~oDq6>XX3D(]$iZzsAn)8fG;!pq>	*r9,0bosz&hff4;YJb[H[!BHSl5]k1Ahd$hJ{Cp!Lf!5wCbM1]0Rw|!;zHq^'A$hNGZrC&~]`9#z=g]1Eec7	,SG53HQ.eWATf&+L.wF2F4Ml,}ySmJ4uZ7hcRN6V5pf)^+q4|W>z|W;J]Zm!gi!>P1YkS7}?3DWS B!G_~#!& m #wL&v</^D=`[k4tz]04I(T suaCc'5~_$]:6'@TqpzEbr7^>L*@3eigjWMtM&Q9B]*}{&vsdOH'-go6Rzv6qhKe/N<Q}mw*J~JxZ6j@z|S](=4YkJ)=1?oK-ri~X-UXumN-vlp	Lb2p$ExZft?ei)^3r2{}:}QHLB1BF1wc7+]RV@3g:*1Z V>!T]G;|e#5	@OMLUs],z`yeQU{w>q2a><+8RIAfNNZ]zYD'DTO4')KA!^/&$ET2zd{u&O%`).8OG:BpYH/3<:Xs*Q)X_.P{Wn?I(WC+4Ewo?dNe/ZngSDDF.Qk4JU$X	8fUtN	$=i,%KI&V%j^ 0iL[<%J}4N?~wCGG53-/VuAzqHx&l?xYd`id$3[P`UXd;8p<C=Dxepck>a3%<zfQi2.r'-}'B000/CO4i	y2Mv m++}KOO8Tn,>3wzP}>9S `H5<CBCn(+iB/29TP7ZY+_0%[CXr<Qfh]P#	=|<O	G1! z y8BO![L@>1+37 37wUsDRqLDh9(QI@Ab9|7lU2Z)ZOx.1L_H#]Nb9Y4c/>T^DMN*^I Y#6p1 8>[2J6rrg(PeQA(15.ZCfl[.P/_4b#f	NF&6*	<LxMZ9Cp	nmL:Sk/#aR#@zsQLr}40*z$;KrL(6f;{s_Oa=!XC6ZXYp@;ZYf_bi'uHqG d~cU=XP@xd~0i0LETeTR	xPLe`Z1cf6+'wPwq+$#4x;oMW- =vTT8el@9~<5G442]Mq+tO {b:7PfS>6RtQ/z!(M7A#_'J%iG-HTGa%<~01*UP@`8D7H]|26!|6!j^_~vJ7vI.Y4l5kF6	fO0.Y4Z-7D&HDHT+R_#3.(8P S/.?O_)[ .mWX0pN, CTn9+tU><1(nl5{EhR19w5cvKR9-P%2W|@?]=NzOo~r7R/]|D	#|]	*zw`a.v(#!*.2,nI]7k^I}C7b_B<%v9gJNp1&%	1u8 /Bg?gLQ<lN&82]1sr^(R[*Jdvu?K'8@N/^U<yk<bw8P{(ka.-j+&WGIU<'<)*m:	P 6[ Uk0Ge;hNPB4bl&T_$+FC.+3z4-Y|VL mDm,W?~GWL*8vc.[Z#BUE/3.#uQpF<iu]ShO.&Koh9[6;70|>-)M*06(Lp>0	!?'i11drc7[E%xF7{Fx/a.{beBD	&@VI1s/*?|61r`CzF2TS_SzB%50Cl>*Q?a!Zvl#+!ceDvJ/(b7XAcZ/rX+;! {h`6Bq)7vZN>~~XwRvI^YK<43iq6|lg]S hF	M*1P?Pxr*&u_o<cW>l)?kn8F27P:P|clSB 3m-Y	kUgK%p5r5]S|Bdx^	SmmA''PYTu.>FFqKY_/>#}G0GW,%wzd?8hV{vJ=~95lCncWlW=,x**,5.@BSuZOZl`bD%Fo8T]xO+Z2&?|A.~?!&ys%.5dj@j&TV(,}!gNWsocxTA$5cCC})E*`6DBQ)E.*4I'tm#[~3y1?Z2(R[wP<S?o5cWToAZR+~PQ1t=w8xRtPk/uQS_X1]S=' 9viCFO$.tC5jfQ0Mee!D`[{46_c,AP#YYlA~ hwMbI|f$&ob)QP[1-cf9z/oHWcQ4^cvwO6VPH1%tr(b0+%SS4>M;)'<k[WMSl u!OO7S{GyD4BU>evXFlO^L#x-u N	:)FC6G/:DCJRSQHr;Jjc;a:jp*k{G2]d~(MbFHt6X'Mnd;;	BEsZ.7u?=>UFA2M]zd,QvH}E{73@mEtD0c^TUB[E	an7aAK6:1HhMA35j::grRL|:(c;T2;g(pK?_Azx3%	!d9PA)I(ZN#NGLm96,oe{<=MS:|'/bd{l85:/dB-1Qj^;5R:CFGAQS7Ku?6}K]u-OA~mnNE<;a/xnsN6sUSBxR*pU;D|Ov2Q4:YO0j!&	oTrFK;&nq)2qWi `HjBPBAYU_JDua	F^B)c#LY13F+3<.n1h>SUF5/J5UhfE	J;+u'A=Fl];s]7Lp'`x7,)cB#2O1nC*<MChs['&dGArFNSY9c$gUn7.XcNHj3#I%Yf Iw'K07g7?)12)4$HR`1NhK-l jS:Oq-d DDsD+T*_bi?j8Q+)XjAg@~vUJs,.MY3pVWXR05~k4({MeKLT>o'q;;VgN!%=x'h!_R2Uu65-2WNW_ $Z8'xfT!sRqnQy)=DC}5Zb8$I]A[RaOP)Se#Kl`{SuYu9K1rlf(]4VJ?Gt-CuNJS2vIj}[FduE4}q2 /gf;NcXx <i~,^7ON#(NTd?<~#Vh8=5<%[BNhDKqLMg	39JBRL?!P>ZhL3Jx	;XKl	3aEYIIgc~d+X3w( tO0Nt6>o8!#Z6^WC~rBj_:6+fbu0 4wR:'`SFaZk+-N%	K<oQ9narq?.9]P/)A)%zwF	0K}p'Ft*w#r,}Q 37Zq3tT}mBd(T=FpxYr~Avn)KR.f&95Vw&<Age+33hnqj1lG`%/+%e0<RSC&i~P3UGLr'ff2VDXqLWW=nwTn@O|)!sj'mfCbS|U0	Z}BL7D4xQqxUD5j6d_1<&;#@gqbRn{8@v/'/nQ!(?&tE5ou]&w3y'mi*aGY<FP4K&N'c)zyf1nqQk/&	a5Z3@bu/8P'#8 .a*RyrJ|~qHX6jqqPN1NI`7D3Ul0Em31-?AtxQs0ceoM>.#ZPma('bX{E];'Ce6P+OQiWt|#T)7~mGK:S@^M>^	g4?);;g<6$U]4	<UT]T*r^6lR13y3^I4Rt V|FcDR+vUuon(-9,2	&5~ZsRo6j}3A8v*8L+!7HL*,YqR.C_A77|wrKDS2h2,#,O		0|P61X(3z=:#XXTZPpv!60bG<tpgNX9*pBI.7YdAK[X/iP. ;7WLGXD)]&*v=[%H/]=Slg/U-9#<fpHPqo;$N-5g8URmL7_71XF$zjp-9x=X ]+0/VY[6O/mo8r|,xJ=p*TBd^{JH^wiiCfYtq!.(^{ga7;	pB3_SDo]/W:V3.8SS4U3ORr0tt:iJ@><,J8iXpKTUDyr24ik-<GlggB9	xuDtI|)r*X['JMdM|YV;6`Da0J^wc)r}=E~.E=iAd1?xnkhxRiw~.Dbs# @y:1&aF4$+	W?D[ZN=:ymr5?RawVb]qNX8[ciN^l6SK%YIBBm_sIr^g#-v)*&@In,5|OT3Th-  hGOk20k0r;@+m]hQ!d;s)1eMf7;S>Sb79IJ0HE_6`2Dt<(^>*&bZp>f0/;A-Q$QQ5k68DWokV.yDTLJ:*)(Mxwwd83$M!TO!>z _r',;MPo.wMPaSPI!((pdWQ0XwW`$D:	1_t]Cm_uk-X~7b-=9[D>]z?Dg{0,Uz;$PSe}I/3)Sk 7}ameT@kw%ubDalI56=`TP9vZ`hj9?eJ]5_(	R!rgdC)D[l^pd~Qa9`!y 5F6rofZuL'RbS{?=%6Bbr!-uC7	10] viHKa[5`1lbrUwQl<=SrMdV&1va[3X0Qy79cvI6N.T)~DAy|<Fk-TA8A~8u}Fn	D}DW&>|LT@vB+9<O3mm1hb0 X[vx,;MC51Be#U//M&Id4rY8h&A!FL.M_U:o7X:[4R@%8EE/&51YOpNsGstkqBoBVL{rrY3UclE9Ik!JV,t6g#E5>6aw$LNjlj$(-[.&Cjam/T]n:+Iq0^x6B.?~-19V{,_)5iUb6=4w7.-O<HzR-$SVo%:+thL}qd,'/]	iNEqA}b{5iq37@YJt:N2KDwQ.^Dl-CCM]/YJT'	%'Wd$.(9(v ccKE2x%SXHq!UFdqO>	'YDm_`RBS!$Rl;.<df&9v&:C=E6|k%XGNNY.Vn0nr2.k`a'|0`P*9~?O')+ Yux9cQh{Vn-}75EB#Nk+c	Gs9:.K;|9+8KBVJ?9Z~|^~&;){}pVH8XZ.T-`V)RhM;)do^Eg';:7+.2pnJUHgLF5=,yj^!L9Js&:mbZ4NJdyiff+&I#CptO&ZGudKk;aKzFtvPj{	^F$)OF;s:'#^`;cZkQ4WEFZi%)YG:Sy9#A0wZ}i2! !]Q(e!g*	Lev:wI&49}w!:--Q}7YD67{2yZ/fFNmb/Wdqp ||EUFn8>)N]&YQ#jaW*~BNR9*Ci,E$fB=f+>bE2yO#i&?)x`75-iE/)yLFs-[R6Aa?pl!W<J8M6k	|FR_X/2D?MIg?nq>]^4=/!5;>OG%bT)cXAZa!kZ:Ub>kp?HV,	IqO3q0NPwO]T?J48Z*(B2EFg	8{?vl*'[+(ZDRJQql@O3rRmMM+|,w^H'O[R)S]>2%*!<|H%qHLsv{N&_6-[P5$)>MoB+#l5#1RFH48`S D_@rI9fB+6nM|)}u(h|;D;0oF@,?-E>p1YPRjDgw$]nH:2;gTwrW@_U+	f7:)!0F&EGbIG&>IcG.T;$`qE%bDgP>yPop^ICKY6}?ecI2S8O)*+>B_-u=|{MtMVPGr_+	(T>mj'x_6>4 9gWT;[u5(>=eWWWIV#0%MF)Px(/Wo8J 4M-Rq._/JgEfzpLQF0+7eDhpC2l(h8$8GTtqbpZQsN={S~j+`{sJ}~NG[_f/D+n@J/ <p2x(:iS	.g@:PwQhKL1	p[gY=C/)mgvxNv(<5E>pMSx*]~|Ox1nfQatqE&~Ch`UD+P]%zC[5st'v Q	u T2l%KJ,&0E)p+If^|T1jbT/jo{Q<sVT-Z$CMR1oN@a5QL8V_q0j}-g~WJ[C%L%,Y_;[upN5*/nU8M,7'~+1'gI]Qc@@IQBCo.w:#HTv&J^Moi*0,xU)BBQ9%%Cpyw.73;kDs*@ICehRZzc-l	LvcHdguMm+#odI}U~MUO!fh(G.9is!/dojqMX+FE&l~BOZhy.V,o#%$4va4K30).1hWKK!h(F;i@;4a7H`^-BRL~IQv?p^=n3-mv7;]WA`6y1dCBgPG0O	98HIf`7oxFNYx2J#)X}<Df^1p2`(z#kmp[Pr56q_g)}p$6SpzzTCH*.;m=2S@Igy{uY$EDdkY~ WUDd9VyZI1snzFN0V1#GIfcz5nbhlLr05^h/'V@^^D{OZzP^SP[Hh2!Ub2%U?OK6U/-`,qR39oU99Js0$xW2a9F#*;~CQ/G4wb2PSDK4(pk%sm1*(Tt!Xj,JS$7(q}{|BpRK8Vb&>7uKyi%}}C>EGVFsv1}]`Wt0T2CI'abw_)FcYE0L~U|F+u5=;*V_DZ$Q0=ojA	.jWv6. <+E4TI~N3xr{JFq!@#d#{.dTSeK(}wP^5Q,m!+[+i,ZUaN?(V%Kc]DJ	Dep,Kma=q4o:oV5k(>4/``h81FoIv16wXTKu~zT/w5nZKT2.y$7 m:7gM>q[ ?Rd/lBzpY$/4dd1<A%;TLP/MDQ%0CnpP5NB0_O7#A/_G[Kx,N$-6LL|g.A*.J5T-QuqIHR@9q^:M0FL&;n_u+_ QY5FVR%s~,i	F-u4 Z;$LYLF7arSv&V7wV/LY978Gq*Aj7O`Ob'zkKA^5Tqm!t{ hnPUC(c>`~QSxOj3}gEeEAI/~*)q-='4-rgXO{dfl5#;j=6:jFq~6t'p.5**8TQy<IBjF -5k3'Nth )nYfZl1eNL.;inbT.2$0b:8_@]5j4*CL.&+JK)^Ds|]ABmqS%dErbDim^W3JGMU/tf^o&Y/[Uy8-&i6Te5QJd(I%{.zCo3J14r	B	|Gbt3Y2j6gJcCtr i>Lj6hI8;~xQ(B,QGR@DiL%*^KO$P_3SZ+LD|]N9&H_GT@9:lTJ$E@,?B8.h#5Ui?MNG,Y<N646LL0z0,G;@c+v' Q1=c2=,*+%;I:xX%`215QKZ#V&0(zkK5Xpn-^v}1vacB*+vPB$';4@@a:<,L8?+r@RkEG%}!p|K'	@h62V7*>K-6= ~#9%/o|gO+^dPyHd^?.;l,j':R&glKi?DFk-	OWQ0[:E2^&$30bHiZhQ3<7%KxXIP`P_*X)B^.tgWy$QEvf 0{w;NdPtt0U@shRTxxo =].IwJmd-v;ST:1T!KARDL?-jD0=Eqe6n&f|ebW19C]eY]%P`:k*6S1O[`Fw 5VB,YCY&8Iym[>iS1kuO[T)hjR&J<.KjdKRtZ-jSaQy+Y^<3DdZR/TP1[bsymRRZ8DU?zm:1=0k12?#R$V_LY#:H}|I5?v#Lgc#uy{&1Rwky|b_lh3Q_',X*uFrOW?Et>@6j$ej1d5JVPZZ9V`hcQF0SP4Qrw5WC-T-s-x[j'O=E+B/=S9H+)?|8XGFHl8M^ptIHP9K6I-a7zqVVFop'f):9<':0H	(aLF',sbDIbq=4C8,%/j)Eu`=?;gS2gn<}8&Vj[CF|)k|LST>C)}QDI9%q/KIW+&,f$3p^W5_;R?C]I:%n=`ncRVXX>|+UQYh ,(XS8$M%e'aR'z:dB8fs2B0Hg&7BMNaPu+{`;**cu`J;46lquCkEJlVL|S0aO#%]5,F	p'}>?9bkIn7,3JV*ba@~|?GF^TXFD#-~`S0d@m8&[KmT^j}15l	:>ml?0Wx	We5W 'Y pV5u0e( b>;#_`d~m3yX_>awY95.>fzY1z4s&Z/$6VEeqZDlLT+rY0S3EDM?]`P>-Z7w4Z}NS?t^&8Qol(EP*ny</)m.e(9~?.B1'$@TBQ)~VXTp^	FA#jXS]G4t(C;}P~q%?@`hs*1&	2w@T/u($,D5d$QAb,lo6IrLiKw)b.H'(mQb^nD>&~>bYu{9RN(zvMCDJk3X[75W;<P:KR`*kQ*ZAb.5U8k4!P`#HPSUEMJ&dBB/9O_<*%F x^z+!)Uwt/&*1	6,u$twF;5-/tA@Th7^	d9<ahF}?-sbOMXV6O6zX/}?MoK^BG1y9F{;~N3A>e{7>U4U9D@RkIW]sE@3,ZD9,(o	I#14hb1Zq~OJ01}gdP5#|K{.:6cz+G[Avn:CXBzJvDPBYmu6Jp.<:^P*?8I<gm^;Yk1Mk}^]gKMH(6)t<F3yv9JXDd}XTY/PzlqK8XISfR%5@3mNv>E{Kn}a0K!O7%>#RHMtNy:90U5yE9>}5:ZS$-!TDWn(GA?78]=?{L/f)mfF3NrT@h5LGhR%m&p yLDR>U6$n3.j58U;#&Pt>@y!-dGOm}6FCEmE]b,sRoMNS{!-@wK4;(nC>J(3zH6b?7E|S=Ad,'TVg1q6[S%U@GxARUV2:&5_jB%]9	5]CP*oqe&r23X1:[WC=4p$bJhYl>O0&;Y>g_PH8;f8I5'Ca%0oeE=,_e{#]	{JZ/o.p`=+<!	k;%  jm t-?iDwMrfFdoL Wf[l$EDz1}J(7t<A(6,=cD_Q.pL8E%c>[.:GMBq.74T9SP~z$.)_<S,.cWgpbV8G=	'UdElbM@)=pb=Q|oBp?DGt~7h)C6+m{%Q&'$G|dt^t$)b~	InM	g675Mwq2T@R-1^-^RLT^S.5.|CT>)>d;	bmr2^N2&)fdkkVit[o=7?HhZ'xpM[?Vf$g6mH TOt XZIYlGb8]vohnh.E?COC#rrk'=|VPMM(TE!&TE+[59	F/ggv>C45r80J.>0Kx}:	9wat_BfYs;.}al=y^|O:5yB|V4HTsDe	6pNJS-@H<nkN>=,hd^<0.oZ?'>ov)O2l)G3=n$e|,!:TQsaX-p]<&w0CP Hu	mfdbsfwF'T)Y++7.TztOE)-1 @h{E7Wk(Q@`?5J2H$:XTJ)3Xglv@=/kS2p8zoA[5SzRbk@_bYYP0A>}.	RV.@__GUuSQ./HNt7`ktTgY)`BR@#q09|%'TO|c	`%~^[TLOx%]-9< oJ!		f9<byV!c%7LK=2omK<vdY1Zkl;nY[gY*fW{&&RRmIZhR#:<Ol;,S>C6AfNLHsU4C@323C<~gl@.>vY#@$D_l;3)(=V@Rzzl`?ebkh46(Scu,1(=0< %)E)D1qVHy_;P>3s&L.&rj }SU~wF	o$p%:+x8T{qg.GfB:IgNM7#{Sjd@YJ7zku4 mt0Z_Ns	Lx:]'F3+5jVi^^E?iroE$U)@;2Z0A.M:K$,>mmNc.Xo[|Ck8`c*(i9BQ^(pSa|7yFIv?s(b=v$D1Z/	pEsA'bv$V3F$CXN`8qr?mKpGd-+p.osSk .fo[? qXM@>JW<gA6^;lP*1~>sVx<u6*YLJWc@(xx%Tb	ae|zzi89O&4_@svkOse}e.w?l>SRH#.P-<DCe	f6?AKVoo0R:FIq. K[O20,X-]D`L6O	+]${/nR1(S~fi6/#Oe{@&>38e-//v-lu]T84c.(+X{_i<?PoM[#$NEis<L}'1Uusb(p@A8KtP:F%$hF$[{olcrCM	TrB;RODKIC'e{6~?VwHHSq	e!=|DcNi+%&V9;Fn>!I^)fVb$B8t>00Z vC~tZ5k~n{&j0E;?cp),	p1cmN	au6A3go(U?$njI`nq<!nbvfwe:&[Mem9]/n~w&T_ZO/!3C8ND6Eh!mM'#Ll7Ji=3Yws@WfW[[j	k3RQ2zP*K'KGO$DhZ.;,(K&|GUtwILH2{}kV[WlH1$a*J%];w{-S:C_7nx[	>2;Q?a3TXdt	O0JYB)1B'K7upiGHa^	!xW/Q+Q	haon_QfTT_`7 f/1^q5X,5S}ebfBudAuH{DK7j`P!iYoZc%1AwC!+ex+d!.!nsSTU2!`_*17MA7&0^Pp#B2'%/`v[5S*c_Uqs|O#p>-b}JRjQoG;OA`Vt`+WYCM_/Wjrv@%^_DK^F/1d(n^3oH:%g4;Se.GpSJ^AS!L<aD[h4J`b$b`Vhk^+Z9ys4f#e7}>V XJoQ@mZV:ADgU|Jyr^	 /FXF0+& a_86h7isBS1M 40&'k[<@[V+Pj8:p;LcbZm	D'_3Jpt+UmKhC*Y~W?&Bq!K/WPcy3_W6,XyK2+lGk.`GKI}MMcT~]7]|P7NU!WH>1	|a0i'FA]B2%otsB.yo7L$s@>dE{AV0>Hm=puIj|7MT_r6++|ipA7nm>.adpyd Q9&B^v$AUO^447F/Ie%+wdxVl~Elg!9$Yfzp@!KJq]+4EapVPK)Q!Vg[R9m@}+RpAv[H(.VY_J<>btpGxQs6<r]}OHHi=a_]H~!]5],zZAT0&|9*:TjXW-R+Bj]'^<=S,l%3tEkkFO7bU^qiC_on]]U,mf&`z;WIuMBm^c>u>)9i[}*pY&/p+t!'0xgl:Z-7*0]8!{TC$rV>MgJSSV#7fic	SBgrgP|D7x<D<:5%wkZ&DvZdcK1hpp5D<OrxG%CEy&#y)>E*=*i+B,NMT$%0%1~.tx_KS`TU$Eaf;J@WCW,9RE3G>=0>%F==mFkF|QX'6?d@7UNUIgena]Xk^qx0LFK!	Y?U)0gatJ$jHkaT!CM~Ti|8:EGfaC.3tuPYtd`?0gK*OO%O,n+.HYY.+R3> hL~c2TWS2J	=_S9{J0c]kvW6%j/rSm,FvSQYg2Ky3A*+{	vi4c6,.9Zv	ysMq*V#OTQ$w/1bJ0@&773T+|aOL!n`!DO(+=dO	[e:hO^BbS5&BATzPNv	Z_O[ba|av8Z(s:%>`8O*UXyk9;eF~KSh E,0mtqC6}f_`c75e&X`a-:x29'g	-5.I**V: ~^P3ZPQMn^c`aa~$[xU[PSMQ)wfN,yI.(y>]wWkz59_[&/O]a@I1`:^8kP7Ys0fb<&05>_e$I3BPK2;$8JM I,d}3P)<5(*-	Rw;:&./	JL2My;D;KE;Ua+xBBr|y=	X $	vE=o|dK]m5HKoK2=l4)NAc/2VlwcKl5dJ`$L(|4_=nDNu/EfUT0Pu4aABtCq;^W*`)^DSQ>EZNFl/IJKq'y@`8haJA2YB]92f{q{|58DF%fkYE	7xoK#q':: MB0K2_l/;BC`;BL9#Ah{0*_E&fa?7!}`8j(,JUPDvl`;	-UTbOd<zVXq5K>K.,BoCzoQqloaTi8hTmb>o&T+VO]'Ga]MIw$jYw0KP>&AtEbS ZB%T572>1o|!aZ+J59Xa0@j&p/Cj,78bMZsCIr.Sy6E06$D[fin6^+JfF__a?M#5:{]P~G)h0Ae8t2EEfa}E%!.-khWoM,''snu,P/k-@^J_dG?&_.6GFDt4B@0KkGiQY-I2fZgd%K7$fc&A;y=#MC^XM+$ZrtChhhd+L7=~!Iq/81k%u]RUT0O)bp;IL8(hYAp&Zg	mKY{C&u2ug+vhAyb/-( Pu%MBI2cbBjX2V!#-#=qhJ0|?4;y2jcbFS*[E<MOY-<r=T^Q>pfzEVM%g=R/KFMbxI^ a!^+:&a{[Ax91_>oN&XAm5@j[e9r!	(:O:(5s.;U+`@KMQ{ V-wmBm6benC_AW[5sI GL:/-*X:Uo?H+&7GCD'p_r=n5zM$.Q&^zPJ><-6]_,K:[vmyaW2sT;}E=K]s[:8WUdA;x^lYUugE~^JvNzu	=o1o*hB9mCen2m5L]1!n~?PFl>V#]y5U4A4FB~TTG1Pd-|6S`nhbI.	en%R*&-Rln)FN^Z4sDKYb|=r;%~!4rjp7Ua-}[s.i5e=Q<yhpA5dmw8kyM).T5Ew-oY]n@y<?AcJsn_D~P_Bvo_L0b?&%2)$k$`h(2nw!a07&^9{mmdRN3pmd_aM4C+u)^h8op=cg0,bb6W.@{.'IB@:y9L9=UV	! M<l5<z]=58Kf^a^OE1ZO<.m|,}U4H_vgEv$KO-Ny[lesr1$G9._k=V;hELVG*RZ&uib &-&D<StvOcb)g$%#Q9b/l/l&8=+A^Xk$1Y/PQ.|:-w@+FiD)x4ia].q(.OgrGxuRN>=o*d*q_*9gI!	(~+vQ?9t iJFW*@Et3?oMsn88&B$D0FbFh*ny;mrIH@,?K14YVI9KV6sKsFO	x&7qoo_!'eo4`>VrN6W.nEGBhGqFy?{AMwVLrg/hJ_{WeIan@7ci$[WKfwGDU@X-v/.qhMwmb	cO%Swa?5dPCkPTvC'9>Wu@WvdkIAY45K;34k0!gs'OVhUANlsyV(uHukKcw/qSXslZ#G4Y2X{L%f:lB?4H'zfLV2m-b@5;F`]0j;	gzuR|s*9[g0Q	!6'Fe DI5E<U/Dv_6Vo><tJ<,:>	(5 Hc3?uk-c5l:EKRaO]z$S_Ux)>+z/L#.('Mq?S9yMS!Q-Mfp+vk6C7Fr{.wH_fj<A9%O<p0B~&~Ik7KDX!WF u!V)<gJWp?=QqjAq_FsTezc.T&m](|Ed1Xp(-Vz~tjEC?>kTH*(80HT	=4faF`a4Ex!B $uVbya9>!ztl8L,n5QXSv8,&eJ>o&J:5MuYrkO'5W!?Eva%)<n#HJD/dh#*L/D9yHr:%N%glLG5wwGn@J3`@)oi%T%A	6^KJRHWk2P_0<M'I-*X23*F_%=$1A2;nAj||]L&=rLI[(Bg'@7PYph:.lM9|}2J&SS0/w`/56t0	6cqwk](L`Xy	%gT)MZ@j }*n@MQ=+I'g70SCP@V.yDag>)!Y&5&O!HJXb`R%)H?-OlmmFHo/8S'[Sgk-L!g%!q7J$3;0'5ij $+&r+3umt`u(`C@pQMaOjC/u{$g:N0 )fjP0@mH{>@P=N<21x,xUv5e<cE.&c,pXGs@]1E.aym:Q__hp,IJFD'-8EykfYLrCyYZ{{190(H_44sbk?f<hGWsT!UFDTbx:S:q7A&{4>$%?2Bv<YG-a(=|(DH^-ENGqiCiYM3r`l;BOZE%J:T5]Uo-pd'}KXd$`%:g_K+h@D2m7I/[]rI0aR/b(f1Sv_n=~3|0ZaAza2-+	P3u~#SlRg~!*i=7Tb@=BE_?;mNK:rN3cQdnFNaZ>4GKp[$JF+1d022p1=,(-_qYaW9! @D(j]2Y `n 3Je	vx)-Be61Do(M.@Zpd3(oE>1K3+g!:c~3*CuW4 *D</)UqubXMeI/@?*Mt(L1u~9L_04@	O/w14k'sCEM[xNi(b{@/Hi`;[2uDGna[Xm>b)y+ec4LD%@@mdb-C)lebc<wynBQ,Zkh?XF3l=qEAJDPR;6sf	0m6]Cdqhw#JEW*@r)DmFbi/q7FT<b;;_H<d	6uU(CMtL]Z ?^h#$[3;]9k/d&[ qo<wWx#4<x;]>d_`NJ+J/dqL:;M EgB5K4BVyy[;-{	omyF<.'KIy/#4rHE	3uVzbWKcfgKY/-26HF8N4t!ZBICFg	/1&{5!/$.9PEcu}8d{&!d#H;7yN`^|l;)thcE&VHgbT{k94~v8*#h(PUoQQR~S-x[b	]eeFW`G[[ +;jqQ$8q7./HMS?^r%A%.7ZP8MQw8JI)`*S7QnsAG1pfg*|(q#hBr/Nv[vVV2N3;_%Mu4>r]uY4B(4N#7)a{9	Lr6j;rzRNBk)Xl.3gh8CIG~PLS)`*<9OSd`	CF9{V)}dhD.YqL(T<NPdIKmP@-oL$D }M.`~K|SpG!5()0$8:qg	&^~kreWosx:bFN8_^** nJF$D,v0Cf#i$MF6r_8Db#aRU1oJ	-X:sB*l6Kxs=5,9O'<	BzW4?tPL4dQ!;os/beCxQ.738f2MAJ<l+(`.vOVM7de@C4Yg4OKcbtd`l~{2e#Jy2]FsuA,<rEdyI$U4adHIA^ax=Z;]}&a 	nBI;5BE~1A$UK;lWJ9t$P8p0HXm:+!Dx{AP602YWE WX&<-(Fq(.exE,V$+{9H=zF=	@QJ#:(S/;mxIhn.b'J=['L2[A_},k!WI`;3T]z*<2eT,S1]{op>G+CV+)HS&d >ojmQTl]!k+}b2:	lb|7&5D6}g?MMP$;Y>9h_$	@n63tJ$ 7!KC7k6!'$BAK(}s1ajZp`-4+R}Fj7FyEQ>13x^6m]]Qg0HTF&M]K*X`+fD+uZIVDa=3E|5cY( N+8iQL%2U.^&)jsC'X~e?&[M)V}U%KOSZeOwbiPeu@X0@ft;iUcJ!'zv:M>Q-fv>r$0N!FBL-!{~7!$@T]MrT.R$6uVlgYrK#a[TEzxb%k@^U0AT5j|	L9[hK',t}=I KY TIw94'BS@nY7[F'X	NP`;gSVr2awqShE@/Z.yE+N^{w3;Ra*:/IYeTH>I@r}bqJ`p:NML}q$3H/RcfhZOjE6 4nV1kN|2=!xHXTsX_:hf5Z/&3iUl&:(N#Q!Z=Iof>F!M~:!(C;=6Hq5KqtJ;FS{<id}9p	3&]Z(m6@<:.GV?IF3/k-sM]/DU0e9c|_+bJpDG=K]8,nIE*6z(_@+6VYHpXN%6GWe}3]h:!9W0TC11a}:PcRA9'TA}JNd#h3_(Gj,Q	w|dSpg2FWj7x]B~zJy3k`r{oE-YibZPH`M/OmSoZE ,sS1+RS@x-he#%X+m&&6Q7*0UKMWM+wH_yt![Jdo:o^<)y7ORAabaXP(lQpVoF@25<JN=VWsM xd^Si<rzOTM/8K,w6Di|WH%Ou8OI*.[wPZ?o3V&2cy$>#x(zM(00C;B_A#F0%Czv8GM`}Qh<g$+mO~@G[cNd%Iu5j2$VK-@5OHH,mKaG*Z1%FM31aB5q4IRs/z`J1Q,DX27J(BI1kakMBV+5 }k4E}|,{G###3qQUcsZ#z/L/`LdU?Je#7HIT)Z2`=Ye/H*.z*EJg++k5ER/BA~1-29GLDn4MLKVTn,,-Mf_xN,Y=<910X(:GtEp9JZp$CsS?UfFTc[-}6pKb%QMDNFI5&oiv5kI~/>I$|	,n (y^|P%>'X8^oUF.BbJ~rUM=RLbY&-@'( >Ra=h@&LkV7u5M	@ eOVUY_HS|Bza)WO77Rd<B~X<f	5@'	rxh[dB0^cI35V3'a>[@{.0U>#vJfRvW_hd'[3fy+y{.9rFmJU'F3Lt@wHN5Pl6_Z!)9|@8dPOv)g7!K7OG~#Nl3TR I<ab1[DTj/7PA#Yuz2TlchbLLXw#t_ J|@!E4	 gDoxKVK>C[^P/t9%jB{gkZp7688@%a-1,4w(]r$K5(*D;,}{qa/>?aE~+^vp;J$)O,F2D(5)Ix+Xd^<U?l/9HPk;GxtE-SjOULi3f#zk';`};k)wcom}vk((j><4$@3i`CW^>Q<w4BbJa]@b:uN<AaOXDaJ3h]$rS7^!fJh$@KJg8%(V01=KbRVO>=P*wxI}yF#8MI9!zVIR;u!E%WlIp04|2C<.Z>J:Y^Hh4+DW(O7d65MKi00+Bv)adJEk0J4#LVpN7qF<'R/'%!Fac_tK+;z=74*e6baj)Yn/r2W_	I%`@&-h	d8bd0DD*u8,a9-Pk#U8KF1=0S~9bV3wNT/[/%&2XZd}OL#i%ft=sT!(m$QL]%>'T=q %YA	:!ugr,A?#~zW$WR18T~J*fSB7[0b~LsJmDK+$[-}iTrJ'0R,05U~4`Pc]D`1&OhB;5X#Yt`t5j1|{Igd)=#>TtnUZ:W a~8AOHjU2/K1vkzI)Se'&>fb^U@N(|Pwe&Icz:Fo%^'e!iy^u<MQ~_#w!vM{Vqi3O &5^x!zWePR5	tmV?aXL-yFb1lv1/dE$9{f%Mj]?P~D3j2Uj5TAjHKN=fpm&Pm%73TXi_CIKy5[SIYr	4n}%7e,!Sh&/H/q]f-k2_MQjkb1xXPjISGqNcp#@{@D}-8kF}I8n{Au_A?L4U2/4El:Q99D+=3MH,5Ols98MS9e?aLRK7SLX-?Lcd{'P;L8FS,TfL5Z0i=^LQsc(	_JL+dcT@}m,RH`d:ZK8jGdy*Q^Bz4^+.o*g[)p'9MR,'C;0NzI-<<eQV5J4Uz')&E[L=S3UX%jJ:>n4-_{8)qiw[X<z+@r'(]TvC/axbxX).N<H^avhzJ+A&<z<};SWQ7ICnrf*C(- y[z6/ALK:1#W[{2{Rh&{FH^;Hx[W3n9E'#.tFkZU4 Y*{`rLOKJ^03}ZHg>oY?)9Qs`	}`p;!V+hF=<X`2)ZqExxekG,p7]F,pdq>Ykq.#TBG}H;ty	?	-%},7<ZyajKt&12]*7QAajUH7s@v oZk	rO9a<df~Gg<S|5mnzyB-:&f#4,zoWE67-W{t8uB!p5c[4Qj.:zAi@*bHI$_-P#u.9O)1_SY88$2	{=<'45_e	w'pJS=0!6 8W|)5!$'DZ~UkF~QG#Jt)euff2:8L(c()auk_;4M)P|nBG0ii}bHFDp5`)G.#:}FrdabI-qF_ngT,fxCyI1Ifw;#Y9nlroKIgs9>[<e6}>ek`=@`UO9n-G]b|$	,:I|yAoZttFPU(C}4u/Ud5_#3Gx8(z	K<x1)dj<1.BkV.hcK.T'JO<T+xU[UDwS/'e6WdR#C2=#Os1x&Ha<ioJL+~sC0W^bY1R$z3*=7FNKHc*/OKMW-qS]f{3]M#qF%]Dq[M^d1N	Dx*/sOIJ/bf`;	GU2]kDh9[#x/&TN)?%;F$Nhk6)I~2{!fe}+	l1!(Ju]yY*PikK=<)f->)kW(`RNG:EQ^)(CxF`	{ ~#7)P[6i<#F2zPw.YB)+K3suRjc@Qd#s<8MU1i537|F*sSUgG2Tvu0H2nd/Q6PT>MP1k8*Px;F )$H<D1K2,+IFP>jJ'|_3*|a5n}?:x=@0,(4C;!&HN)5@+VGgA|1Dlx_9BP4	R!ZuJVk.>3G]NL#P7c5;@#+ojE`'(,uIlszx*	6tJCna:OBzExnjf,$*dKfXM7%lp(qR!oHH-lBWU!Uk4E$X3YAf[KSO	n!&)]Y8.J,f5`M9XRS;MP;o#|u<fK^k* ,^1u(`G1I[7 :~1/0cG>X,V%gP2h-QrA1#QUCLHM[q;(q1evCDs$wxgTIZ#k'_ t,J)tI=$&p,7|ULuWT~XI-gu 4G87OQ86kav`B7o%L$8Cw5R3+VxZ`O{NiJLd^65!|!06i/Fnl+5cHk%RnB0,uxyD]<ef6k0cv~bqq>,bJ&1-]e2RKhjQ>a,K*G#8Nv=#FV|GSUeJEHZ8aR {LHTsL=v>	68b'wPyZr!P0/N;$n4o<W)a-[f],#Gw	.`yZY`9?f:pV{.fXT;	WwH3s,w7+2(Yi+~@L1:Mb'3ZiwRE=!=;HM87^O%XkOt,(b.0PE.cE]pLpN>%'wW!5q$u,*I3*9eMPO#2BZs9`O[/sQ$e5^r)dT@Z;6`F;yFzJD?v7aK?9wlW,XyFU;k-}40ZNno:f6 QBB;l	YZ3E`5~U2_C[?8ohMHAqUj4kJ/MzM=;>0`nN)DQ!IWN>02'XCiEt1>Fp'L1FU^$(4mT2I!R`Q.@=Fw40j%0z`nd8zYesim[lTc9#8v$1rD[PbjI#7K wHd*dgvlG!m,|'RRk/] }5)|Z1>0{<4IK)W'c:O(z<}E*6qtR] YxUj]cAO9'e%a'Wt4/hkU9B9ZT3YLp=]bE)ARj5VM-,|3Uivf!9cX:o1+P{6({dLXXY{I(PXP1@'7c6pZ*VvaQ:#&M>n}yl*VI7z}MbV2<>M,{q*&E?#AHZ, j>6o&b:5x:-a2ikwJZIBOO?bW6MtsUn4&w;&iT<@>Fq%'Z'nU{C3(E6Wb|@ohmcl7:MV[V%Hs94z)rfPtH39w8|lIeO/qiKsnAOw ak|d!bPF|_M?+1ppRf&AW.Yz&g@-ftCruPea;/Rm'Hl+7pUqPgurK@rV>&6n^5Q&pCRZTt,2#rTF(d3u=)5Lz#iR-J/pZN C-d&MW1d8AYG5fJ?I%;<nT kU-Z=*jqf>qsP86QCWY1x&6{SEa+-G/D'gyemdR!Vvx|KJvx^is3~gZ9(e&>cR	aXn/R6OBP]yNGNt.Bu1M6>+sPv-m]O|}kf%ie9Hn%#{NF&lH%9)F]hBlJh^$N%PH<0L}LLcI,;=2 ?Q@BJd<k~e9GS3QC,FRhPY8bR1ET6#.$l3x;~,6uZ~Cik1J0d!gGW;Dw)q~M^h}WMj<O(qD@Q2.SKm`BPW-stY6%MT<jbo_J2N0+g,oi9MN$EJVH_%-@6`Mozu&oT6}`rX1;:JEh	QpLu0$	yH9mcA=M62[;3J{t46n^R'V&SLM#=a>d&tYFR'|LG <L~y#F<UjYh&ilZI~2N2: mB5|]Y~cY[5s/}{f9a7#zy:>y:WG5Slc@[~JC0&E^9,W;'G&~c2Bamv2S1,D;2;[]YHfl1(zHUkCi-jvITj2wGtAccxWFG/6i=*|!wD7IaT2COX>4QrlbOH~yb'*0&'duQ5W6RW.gu/M5#`^dT'}sL*VOI?x>|tnH~SP.O*>.W*?&+VK{g:@&?-tE6Z,41N6^rJ`L02?$pyH^oX-,FYAIIPrvg#Z0OO9~	-0=[!|!4:V;m^NT467}__3,?Ma0`s/3+;d*7tH4#'$Tztrz@W'%Z122$tB54YpWOPF+Rza@=~TP<$	:'PxS@SE1l8S+|SGqsY;&.]${;/R2Mr l#u:&<9A%d	{^?,_ L.pI0lc(Z,WGz:pWE>r5-.3G8tisA:7HUWMc[Nen6bj-b`jM7 Cf;emf)RmqUT]]#X:~))q=bcLx:y#.)DG<Fsdi_WXC6*k07ecwF.9Zv:}=Jjj;P$w/rU)zP5A]_dbi4o$e~E4s4gA=)@;{xQPG2pXXDIzC!I7Hv3G)}%H.Jl$`6n(1q#-jO4Oy	=470F>~T~h/Y+|NIK#/51a!(L6<_QD&Q*pIkrOrTT$Msy8eBmO'*Tbg/_&:+w/<mXsZHq;?6zupLvB`7>$$<7L*X&Pe9g&hDSZ	a!`!JCv_izm?:FnfxaO0R'[?M'79[M]?GlFX/{/2-z]~E*4!^3kHt&IO-6[aNJk13g6PwNSQA;{ZjU@i44.9^L6BN]0dOy<EGF~m1C;74c}D+P&l[Iuz6s9MX	8EA-^-o!73t[^F	cgJuo8pqQx-^R9	^Le7)I/$Kp_)0rIaEA:fL_S<o}iW0hV;?%V|`!KN O2r,S0ZAHL?wT&?%%:t#N&]LGERU<U*6*t6p9RvvIZ[f.!2/tej]-+VR0GYPdP`Y|P)]0v!i0R2]p7@TZ` Y/o8=h].Mg<>wmi9 kx>r13<B	'wKd=`>(rRWNr8u_Kz+U-#_$|j=Nv8-05o+pv2u%v!ct[8~Y3: hAZ$0J[ B9HML,Wi=z(ZFHS9 W)0R!@R?6AIaA)Y$?oH,#?#r2RJy1Ef3*Ye5Yy68b$}t@FQQ:G[A#yT2GQ&Mn4=Tr!IG2wqqe?wvE;mbNa-1+?.eg=j)3Azf`C=`_nA)_}'Uuy=i;}~=X+|Ev!~Ze%aP8%BT:#N;2G4/u;k_*IC1{{/~UqXA-9;=RKwl|{O_ E.{T7m0H9j,Znq Yt_ lzk9/;gx9xD$S@Q#kY@xGyO+)'D9H&SU+r8{%Ryg?qwQ,rSr.FGUZQymcIs[#B<$`2]G:_bY8q/4-6u~#$Gh5(x^G:=H>Lqs[z1BBN+=vrU g'}V'1E!,	<?c	:WVj4T29$2`*wzf!^ L.:!j?j%,>DKs>Br>3j!a#{81b3Fb_2y*y[^E~=I9/($GGbv	#(PT Bz}MLlH)Wzri:%FI^|!`P<5Z?	YC8M`d]'-Nw $hh%ce6s~(.Z'=2yFV;aX5<%k6j|k|OSw}:x:_*;Im&L'eh8QS+SJ->bp_aFK@~DS.cdLA]b_V~H<|#PqjWM1yWk[yqPK9sa#q_5(d!vQ2FYx44<cy)	4J:EP*5?H|uCJ` 6x	> JIY7U'OmAG-k%QF:VH:p/d2JDsCO}}@baOy#u'Y{,b/Lm2'WW3_]}[p_FS9KSz!EGM1v@*B:Gr%s0TJulqfHT0,zbh/ezUdYW*iP[ZC!SI_t59Z?Blj'F1!}K8ExU$7q#2yV>#I9Z>!5S8qJtWAxAGT/|_,hUgVQN'F49J^e}4Hu^/IicCkuyF_|ae3Ah)g[;*UVN-uzRhcMCY2@-/|D>^4lRh&`?]`6e2;=<_8%Gx!5)'+~))J.u@-rE1~Z++F2rn<Et	t&7%_4t@2YAwp2-.	OyzK%^mYm2]uW|e;5L' ;IJ.[TXa?G5aQCIPDen@o[J5C$J?)%UEj2: &^Wlr;dZgTW4b4W57T]0+SQ+Cmf(z	>wFWB);X;1Be'4B:kdtsfV_yYiJ8:nL%CPDcSR{4O8ojp?ArQe?$va}^xI$sZ/E#E,bw:j	Z+6yC%Eeq:JL#,IpzZ1/V7?${A23L>5O`ab|5:baAOoVta'`43(c2TxN{94W=OTL!}juK`%=ar=qyJYF^[1>>uWO<Y+TN]yeqsn7M8^.`@t{[1lwyqJOwoH[-ZH=Zc>0,<<jSX;2[h`PZKuu<T36[G6<qmScth0v`o-n</jV]Qp#1no}.t+ue .}X'b0N^_@DmEk CKH#T ^iOVQHfG9G<Z6}iS.([~J5;G&PkhbIgTc9zTYp?KCx'%-eW#_6%6	Z[67_@MtyApbVccRjwXr@t7rCNYWb6^Uyw9i5hY.@$1wsnId.#@Rcv~>DZI&)ts<hIJ-MRQ-%CfcwFOa@7}5<!,!9)QJ~u@(o+Js-lIOwcaN~gtVfJF4>-Rdwq>-@Uhl:OU7>_k7H@iTFtPzDI4%CeJA+%#DN%_RkO;bf#7PUXEiV>3$6FI1-W'	-9Vy-rc=O)ez26B,>7t3~U{b}u(&RK^>aiNiG2]w<ggpWx+o0SNVWc*GPotG-a$i]%@xk5i+:K$:Og[+{o~46IP'uQ&Kza6dU{<II =z;	V3H3?)g:J;/?MIe9^439P|`&uPTNv|2GBbQu8z86h/X*N@^nZ)_4M^BB	~n  MB5xU0&^+~lT-Jft3L=N/NZLJo-1RNl<)cZZP#Fluka1N[|!=_MV)v@	S24M=Nx	<wY4(9{3I5Zc3bsAB^OXeMG~ C@?{'?IXH/+$vv;%5iuYX@6-TxQfn	'!yBGOo4C$i^BO%^Uuf?YPWKfMV%e>Lf8 lVc8[Twf;Xre,3}dy[zN}0/)&x2k%H@XnI iX=S'0cQHZOj^kx?COX/|H	5;m]e'RZSx5H[N>B dk-)JRBBFCE`(m28*OYROUH?[]oI'%I*]_w>{A77!i~&]W_!`#}QiHdYHD@S5I3XQwN;]e7AV)J,uU?x)G($JC$x*@%;Tu>Y'FyUoO`oAM7E/hDx&3h  B$Ucj FJ/6;80VAqEy1-cB$WK2(Jt[Mh	p%:EdLez7nC#(`r,h'@|`0Ykn3+=9_zY*i?ZAhIui%e'wy%f-#yKv5@udc(>t,JXTBp<!a CkBnOJ2)mX8Xd+RAnt2`=_!*']Te}m^S[jZGjS5vc]($)fhEt$>wJ`*N)e.@#)8.'#t:!O;pK4 u`$/JK#:Njg/@@n>TrpY:b`MgK	'V$Y5/	Zi^-x|K=ZcysCe~F5<t _<-~j@MA<B*'Rt#0tD>#	9qv_=1^	IY2[EZdA/*)/	]5?^Fe6#I#FL}tb-s>*a{T	&)Cc^xcDO`6~<m.7]+f1Ab[Rw[bP	JlL	P98{f=pr3F4](xQy$Yt,zj2LSIvKJO=.Vnh/'tBDeX)V!bqc2p9U4:vos8P9[flF^cVgdO;jzKDE^TeJ`WF(R4_MU?&X2CHai%mnjT~;|gU6fv2=P>@^p$Koy;^eoS7 2g:;WpAma@xL$sB?*S6!r	exFID-xPd)E0eisiIH)8_q+bj`Z2[SQ Gv|	I#1C|sAlp&(.A3~vYrK>V*!Yo01|csgA<_Vr?!Al@5;U|[m_i2[:t`E;|^E#Zv#/qADMj8@a.L:0I`Ud`/.1Y,`{6?9p3(AX	yna&bp/_cuzTH	a- !GFX.jt;#~Bj'QBSL2(,Jq Jn)*TU+9YF5,|}&	7fM;'(5|B>-8kU5$p .9~2&BJ&2D(/}*Ji<x#kmIYTH8k)0$?&igKOAUq'5M'm1#F=84QM,FrJu^jb+M*HRlLUA}BN'nF?@g;;/,!PKFBI 2;M9}T	v>@7EpaJG2;UkZRF;y!;}-$zAfep2j73>U.]')X*MyKKk{}$:)2)YJFT8-ZiNQX68pbpKy.@NQ}LnsmQ2*,'F3XWG,6|xov#F~#^0N/J-AcWuk70wD3c05&1LkQx79k!G2L_tB*M#g6.+%vV]6}X?Wnl[^h Pc<47?R_z?,/*H5_{!P{&<`c)ggZ]TE/4O?Lr5Y6 nwf)^)*K+aLzT1L.UwSjEMH~+d;J('P})K50G!<	Hw,('&!XCbQ29kSMEGuyU5`2X#oeej7Zn;k9(L%:6L6O=TH<4l9]cTx/-]SQA&Bv3pJY`*5M1D'wM4W%CHZXCX:RN0QY DA 1N/odt[~97Mbk.85x.Wjka<%!PMps36%5`[I&*Q6akyk#<8;cE:C9[G9UJ/Lte1B$ 1JXU7E.Tf6n@a'kKy(W]ssljc.t'*V|=}2,AC	!R@7FDr<*5zN58D'S)yaM.ePPT*b|/qtTccQyEdsD1t4}6<wc>dTc).T=*fhQ@_hI8i&UHd~eNRog/VSI=(ZXCt-`m:'~%_4s$WqC]- 6~JA5ZPI0bT5x00hwHYC ()A$=~I&U'T]|.	txaq4+ mqJ>J5XPZw5]_0|AW`j,_-IAK~9M|&$7<Mh^i?OHiztS7V	7Vk2bLy4Rwtq#O Z.(+&^=oQf67@u<5g&CGI@?l@tg#F/%B0+A@50+8R(,a?U^-2G/X[?n:k:>;wTiH4D&y=&Vx~jjLE(R{x|[F&h6gI=RB:<xRlk'){sHYxdN.7i56T/D;IF?3iUG]9k4EQP({5m224g(Uq-uGMakl~v1(/b!<nO%(|aBRx=-kN1H0!8yVgwfViWJ,n}VO(,-QEcI4`Z^-aV&!)h02cy#5{)~3%-`af?/S&	o)-R:ia+EWsd[K_9G=./Sjd hf*)!Rkry);c<UK$a;~R{v'AN{+l6_(l`2P9=)%(f]U6jUG+&XQg+t;N/WLx_2JxC*AxM(9y/ m4WEfVJ)}HHy1Y|1 v;p1	RwP)3?Yv/8FJF}Y'Yge4{,|iu_.H&Yi~xE>${(%8)8MP`)$Nl6YA+&)F^u3SSS8}>B>_XOk'45=-Ckdo[V<OE0(]vztGD6c<t5sZslU^X;cgn]s@/q	9dHz/JuWO0VWl^33&f3ri#_R?e]Bbn5O<ij|D?	QVM7OA^qV+iPAB][X}qd-F*oHu.RqnLQY3Fo-H>Hzn|aH4C^5T7z4$A0A{,1_:uSnk/gCb1Dx)$&fz3#Q`HvDK&&fAMVsp[EMxzI<$&JsGL{JK (#[tBe@H36NsQjc5m^4+1&[$bYPYduF32!}2~Gn/_pRR)%V+{k[G5c&FSga(	*+6}JT@1`Fz 3<)/|H.HFJD_WP5Qa@4yZbNCc	1d|BW?B^HHiXV4](K^5>:hL.]KaH>/A9|NKI)a.P0]Zj)aLk-52TC)S4F *82wpbJUN%eIyQ+]^3r:|8K@IAx%8?X?i*9@G_,HPa$DcpgQX%PyItEXzn2}<[[9ma M!/+!HKnbzKzv!:A%*L^A`PG+FD+V3@MnSb.T$b6Z/YJx!dw3jvTs?V9[X2>vIVf IiM/sv*qN/u+m[~H3t;*al*BQAQ.+3RM:UmS5&bqj+1`^-UYQthZBhN}j@uovZ7U'WZb2_.TAT]&N]Q$e6^k]E*MRhcl$LQgG.=T;tO.USudu88.gMaR-%izm_u:wOS*[7mWLEwLHioI+QT	i`@R'Cy$c$	kPWQa}|5K:]BOb-EAIz=p)VSy&'RonlSDx<ep,UH[ln}TbMX/2g$:/*f!NF]tw]@Y KyEESs!w[$`K-fJ-	Lpe/O*j_fJ?W^7?1QxHe(~9]F8GvYRT67cKK-3zL19	|'7kE*:j8!,lp	YVwGgJT4/V}S~+kM-^`TK0^hf;5Mi.5>;cf7nTpb.9iG/#FrSf)K<F$|/V<wN2.K5W`!ja		r~2VcSkBGBqb@GwWUh0:dT1)Fp5?+#hs*sRaw'!C;fxz[q7^FXcv8/*K[~kD>6[f|_{'}p*}(])*N;bFQB5E	(u+^NGL$I`5% xa/ @<cg`ACnU~(&*`[$gK.iCR}e1M	K8`/_|M'!SU>i;R<UJN<X]f,7Kx^#w=xo:|a%8Z;eiAk1ZAA.	#2bB5j&Sg4Gg2-WJYf8V.8|?[4XXHLxk=4&]L!t^xv9?%Y*`-]`$My)8 G3gZfJ@j5!bwLY>wnQZ|hmm&X7<i=F_J#V9QeB3J:I	H;O/C!'Uqrvs8OGa3-s?`b	{vYZ	g	En}}baR2kqxM't/q0AS5Z_yLn{(pOMK_PdjttKL.KKs}6:/Myj:# c&`>4!Zt$.k,O53^TmJz&E|4	8]!-c-A=Gi^EfPR9N!e37VE101ixrJ,bCAk(D3/=HDSadgLsc2h^#x_(?^!zpKG*m/Hjoee92H%BlmeBSsTGSw$g7mEB#jj5LH(hmD.whTmRFauR,JQL#-/E)m`M+[-7`XaT3`)UG,HY2f:H&!~dur+6)((O<$J*y8|]3`M	9cGzeYU66p_6'q^l~!?7-%c+u/&-X82C{_{+dzp`</hv0I)?zQsxlWBQ;wz%m18CHCjg5;4Yo!]?I:u>QY,;7-JVtx72(ty7*(EYz<UJGY:pnXoEO|451#]yk=Ri)TdZ0J5UU,ap3t &!74i&a)rM&I	bq  @_OEWE|%3*CE%~M~	`326jv-ax3;QSm3|.m:ruCJN&{<|92)iTtX!$@d#X}sQA{UKtZjEGI=j	u^Vz/<OIegJJV_4X8<cer&ucHQv*	*'R#M!F	O)c&92B, '$~OkPA8Nn[[#.q]K]ZZ%I?uDy+:oY[ab>c`CFM}1I>=Pl,avT}(RY}#<CPEGpvO#UQety#F/`jhMTX0L#4X1b$JaquAPpPpod.t5Mf [#~eh+IT9@'PP+4IYh8TUOM'[=-`P`48UZe@X}X(9j'--PoUyu])[4C-C-zHwLGtud!C@7l,Cfrz^O	NsTp0mDzS8_Jn~.IR1GB?81$)Y/`	5eB?>&)eLr*PEO &+6$gq?#0+Z#TURc/Mp#b9)eM2snLYG10fx$0wbH73:e2.G<=*N+)`BKO[_vg@J!26pB{f,YD $vDu!he``D@!n)	q-mcn+c,LL+Vx2H_es|^_rchZRSfwH>42c{jZkmp%.CpO>RK)R0MI5U''hIHH_I>;7ml7d	ik#O8V%6{8B|o2Z44w$5r %c22$WLmWW{,:TxsNgB)BKZ(Pj>7Wn}!5?yFB6Xn[;2<0$PMf.L[&+ZP70kVYuIPw4E?@#v7,s/#b$lR4I^]6`a-HxN[,(96}qWk^{L]d[^	O#_8=:z*U4!Z&^d17NcM9>&9`31A>&{]&J#`|PH#ixsG36~waf`)7=jQuN;L?Q4ayBDQ6xQR*/t_&=1_j}[/%c<MQE;#2DZFiU	K*0}6!zu}eWX)>%7=.ln.1`<SZzy^XIS<NC/tTx)7yM++$2$}2'u%@(M@%&RUF`YM4GVc3j)]k'bqY8uD!^3O=.RS7C=n(+8;B^.*]4	K{i1`Zb&;+7FVl7HuW?P;h5=e`>UNzUYJh&D>/|6R@$Y9pbm`;*0]S%4_$T?Zp;`a*0EG(;7W10JStU!vgI5cMi#3@zyy|UrU809UDT9BiPYJ@-UE`d%a%l4P;Z VEfY]]>)WpWT#``9dISx^h>ND6D.:.t6Cr2:UGRUjuLgQ&mql	CgORbAlx5&NTZ8JAk0P21$Hg/V?,u%[/n'Xp_)6o2#ox}ew-b`rYYEf&mAt'J|B]%Pz3*XY!kTWy:K iMoOJ?Y99~LB,wcF HGkxL,CW,av-tv| .e1zi&V<<ZHacsPXI	20>'yZP&[a[)H.cNw5E_X5.&YFfTW}6+=wW{XXI`nY;W(8t6D'H/ '	^c'ek	C:z$~N.^V+:37zrB4!'N`G)+hFH@C+	x|]K>;@PI{2A>B29cb5.o[lh/I#K5Im!Fx yULjkH+hct3F'QZd;E@FUunF39C/A#^l?wVtw'iq>Wxwh$X5p_12S>=52A07*#7DHQ_'??O4 a%2{:_!Z6	juRwG;Bs64>eLW4o06Xpc7Ce!4[5@T73N5E$	EU*Vc*EolK-ysoRP]@D^R3YA$IP~WxbH[01)Jb2N(CZLiP$UqO[3I?I32e8<8nLPM{817uN1n(0YHNo0T%	cFfa0@kbPDwE1bYd?0])O,u*j>$GJRV$BaHDKlYs2b7J)pS#%=Ui%ql$9V3BJ6:Qme1V{,wjZ.JGK&~QMr;7@rtr4j|HARb5s7TAc:FXEE!QD-I8Z3*Y.cQl|B,/ue)wPV|XumCNUpFe!CR_M!gg&Z&ue,ML+8yD8k6Q|;r-;Ba?UGL=lvnkr~S&}D?0+Nn%,0Z}Sip_`'#wVCnv@m_^f&&tS;^3qY3/ktHpL&#U8'R{U]l-+@b5&-KZ.%cWHK|bCk@r7,S Eu	  d74<NM02VBXER&t,#N**DrV+50YM7eE%fq85&(D-KJ:Vv-}A+uN(v3TVvXv)^n /O hH&ONkM}xgEY!?<6a9@yM;Xh&l933HPR|m-W[f&+!8/?hK6	PGhbPB]W*>IFxw1	2&0m*[(?WRO&C2HH9KH`?UtW]|)d:!4q	LfR_H|)HX/*KzCcmQclg;$1EjULuyy$Nt$DX|^J*OH-vj@Z:	,Vf}`KE	9Kn;pRU1_4/	4/o&M2c|Dc=%2^HxoOVC[=N^^(4{j'?YZW~c&Gdl5@:Vchh5BAHKP^NKtQu,c:CMDo<sodIryQ^IB^d44ROG:nR<3*W0&KP2fhhjSyP]w84Y!	%K)2%*;3cz1!$p'<Gv%s	BVZGY#@31TH.f-md[3:5 adC,I>WVhoG({2D}	d}A5)&9 #p2JLo~ix^'uo'nWjW*apX^uN/.Mm&xEu!8EPAc-^4fHODNO1.T0h[iKVU	T_x*+	}#1tdGq@yo_V<1W=(4rHRBlOl$<A<&SwayF`h2$zn3E0ZDTeHCZI/djw_%U+As]TFR'ii.GP?(>b&PM3]K	eUb_mG!K#>	>[?H~rH'VJ6a.fUc~q!a2U-oxRf_P.J+owPS[=NN7$95qa8ke;%G2Y9:B({OxYEC:B/N`S# c=ro=`-@0>-76Q[ *NIbRhDb?^HY	{jB	DEP&W;]#o`)`A_v%?*0@	Ql((Idcq#Hc?H.BWVc/d'H>,H[}7rH6`rTB[`Xal#|L{pdD+(iQT}MnLo`H_B;ipw^D<Kl}loCXFaq1Oi	~k]1P.d?6u@^1%P@1.3qQ	$$DMQA^Jn>8VGH;)4>B1hJ41kl,B#J+aN+[-:F3!RV-84?.hC7!;q>cRpKF4	ni.Aw',t7@II|B2|(4ce/~,p[BR	73j1vZM#5>bkw c(S766z{6QsC5`El<W99/G]Q5pS)F{RJUPJj#}j%Lg%=F.b^- RPPy%QH =357V_;L7JBp0_6!Q6cy3F6q!#I,gc'((d&5V&f>|yBqZNIRkHy0Z Em:W	NHAcKS-#Lsj0?s4Ac	&l(5BE#@vGETU-~.b9a}LKs*.UOUzg)bRdh<t`#F=nbB2`&Qh#MzkS~E+o=>$U<WDbhJL:c@ 5N-=1}TW`E?%&AGi(;VVlQ)q<Fja xEcsov<?^1N&+rNliBqcMd6(<3L`IWJ=S5}F:SFj2tO[iy)IAty+$&s|i;4q~	EczQwLYa4lR8nPS]Q	 a49 %YkqaQO*)JhZ?*jWMBN+n_7;Taz1V/+gs'.dJ 3&K7qc/V9!5ET4TNFs'tWJ&Iey[/oR#,>>]%H t:E%$1DyeuIT?MVhV?t5xTehp:R53|gH<1Cnp}1z^I!1:xAD+#Gj0~($ =QmLRO~UDAQ*$*HvN^@1u]bxd<KBnyK	R88y-	f n)m#s]Q;$7``iX7s8+nbR|?J^XdcN1/f z;s_q$6*UG<oYz>oOX<#mtGXwqo80$v'.QF{@_N o Am)l*!_K~dSdC%6<=[?F>~i1jjXdc'(e5jSE/%()fbsuJ s |C]1-C@O=tv_}HcO--gD-lq{jh:`XN 4&y~#aNYygL&,m2oe[Wf@4p]/!O1RikGfZEd[g1*3dE1:Wv:4Wm(brImpV&[.ljzqVvMGeEUVyde-Tvx/ZgH9[F=CeP6L0dT5Qze24$)`,1?CH 5BIF` )CXeZ33>Q}S?FI~yP}@fBv-$20T7eb2QC2!c-eRo]GJ5i	P%v VZ(9L2f;(KTUOTZG}I54$0z`{)hQ=0DH;,*Tve@=RzZP57UsKC;}=-RqKFKsXia.X_o;k?C-wXJ*);;}Oz-NKVaJhJoGOmd9#bf/pOR ]}:w;m^P9||X[`jR%SAW*,)1BA~5;z)e<@*}@UEfvBH.3'8o&:~@*yDjI'NB=o4vi3ZUBX1z!CP3=)Gz7#N7|oGDxR3_ryWi.LFv94r|~D<*nLV~riV8I=sUTI^5nhJF;!pQM{crV&f18c>i[y4|8va36	W`1}Pn#$&[AF|2(%V^MGM<aNPxV=.$<,yZD*).vadyP~	5r-TmU#~IalT,@^UPR<Qx4NjEOB]D_p@)N`I@92<c%W$SvR98^/Zj2>U9~qIk1$L~9i)N$1g|zZ_7gPDHNY-+*I7c%`YO~~p8]^B?4O=+Ez0sKTi}0gBoP{$C[m,jTZf?Zj1>oxakg,<f/iddPm}Y6!b@e,gcr-#MAdO;=}#a.C%Ha&35YVv9fd@,GQ!JS&x'Jt`1D7~X, l`:DG0c[zsNZVIm?}(.XfU;rb<n8W`DTTb@.}%'F+jJ9w+2THj_:+1: $UDa}/~ei!VGH%h!UFpDhKO:*S(5JaH8,G7BtY-V0fxm!+$QA6gQuKCbT`[(z!dw9.,qm/k	~OtG%i-vuz.C7F?4d~5-+'t'aWh$TLq2N4o{C];7FW_|BjNP[I)b'MB#9|)U=	I5VfFwFVVC%Gk[02v(7h1_;*de	UxckPJ0WcMR_ ?f1E7}Uy][Re@#GP2`>%W'_2-8kTbgP0U~g9}I M(*^NaORCr{#cOzPBOyI$_^p2T78[WSpE?/ucS$g,S^sbPS.V#`y.m2|uqD'Sv}8W?V;,zkAO2>.gy<2~8_.5HqZrZ{7%i*%f>&%tas(_X/-e!<f] &[fIe|SU`pYj4dy4rD+}fY>{1Dx)rq(WhJ1c>8PFl{P<T^x@` #VY-r4|Yb8Ondq&LgZN=OQ.5z/h3A3r|B*Bq<z<IAUCs>FI|13rg_T>|;?I<I8DOo9!W-.SUdMJ>/0..jQH5X3/.NBh8?0I&nFo$*K!WuxC/VE0xKz,Pp:5M^NJLbA(WMGy 4B7L=Y/SNLvATQp%SvRRM=^rG0XC<G8FGk?7 y>[z-+8',34k{MkMqxirPP]Ep6%F?sDGdq]oc0w%#`)q:k((ibt-`VDO7<n'8j.-_+l;$,:@`o0nU@an-@+V^>#aW05wQ<P>ExP3Icyuz>NYagi#$g9,A(<uBj-iuaQ2D wS_;_]EC@b|gx;S>;{_4M87DZJ^o51x<6LNWPS6v!!'p$]SU?u0-Kt.m~/JuNCjwD	h4$p-F#7rT 2mA'!EcIT LFic2VI3lINRJNf'VBe@ax6{S^Q9>,|,{55L9)+}5M7MQOOS3a(g#ZHwSOWq122@8>QYG!`ZdG]eW-6,jFv?aG_?*(M|5>H]MY>Qe#gJ!X1R]se8N@z4'O5JZ-/=UbiAhtu ?x~wUus_0$#KH-xS[gZK2aL5dNhj05UI'hjJga 62DmNWLJh'S`VhulOXxg%w_E?._UQYnD_c?.ZpOkF6./?p&1BNM{9V9IB)wLP=EMv0_|$E<{/h9x*k6IJ~L4|	dgT 9GO5x36_t%r-?G1J&fxF[aOJ_c~wwO>TwpHL r(x<v.kjCC`54!!:Fy%T6%V2CAbDgJ*hM0Ab8y9PI)n_2q;/=0,R4A@;m7d(Y2.6'1C,-EGF!9wZzBWbhYXw_mLfO`0%OvPWhe2& c*izU!P7xnn.wk@_drXuS(Zqhi&007g/b=QJ#eGTU#=rxB_q&i'le&`%7[iB[3k#WJFpC&h^p(V`q[Vti@*M#_mewO7}[MO:fO)_qv^m-d>#(	s9)	^p}fNfA/87r`%jD+r)zc=DTvN~SncF4AO*ZXX@!hBP:.iUN%tAOh=,'oKB)|9YOD0:O&.b3HJ'd7=LM4K3t2K10F./PjojCq3Um22F	,,P6y`C!!#i^PI;J@~I&e2)o%5,7{6XmZ.u4I@|mn9W%>!Z9	tWZydc 9:,D9X]{Y^!lq.w'y8~K^3JeGag!)/v;~Ix.f(?H}@')}KjH<w9!E4X71z^i<.	|2rCby!5_28ud)a@[vwwk(q$xB[Y]?H#tkcayz8(E_}I!UobLs!unNV%1qbFW@/e oJH/PFGC&x;-sg5JY]59QNeJ2)yB;,L7wgY{M<K4Y@+fMZl^waLw?dqgfM[VHk/mOc^@ZHn$n4FHw8ii2eoS3$1U7 ot (H_![^XnWh~I 44<f:&EVG/k7Nhg[vcCGq 6K4AT>Kl>FGZOMyI9)^W,DWcA(6VFnPoH=Gxa:.0%q+ < %j*B@sdTCTVd]Pfh2#'<}msUI&Q)3.Ltq3gAj2AQ|aVJ/+7Z_eZHkPX,E$nWgY*#.9t O}v)M	HkCi_;`#,*poLZcK*=2H9#zjlZq}J]6fT6.hFH'5.. )!Gjqj{Wd(_R;42l|[8Cc6Oy$g281SWQx6 j^qDoOLTiZ)JMW#M&k9V7CkMa]_(mXG.6nu :-2+2,S46Q9P7 M]&m;S`Q *FtBOH0JE7*if>j@H CO/%+;sW_8?3 x~JX&NdIW	ADuy;7fOV,`X8(posK_)Z)0[)8#PiS_+j{+^SU%A[7fnK&WPV9f7;|C{cXC|}BtR?FF6#J[DsRJRN7W!dC9,[e-Cwn<	0sYpma_T7n+?N=`LB@Eb;N%:O#qcOTGr'RO8U%5Pap>bZ'h}~(2$i}E@q?Gn0@ike,h[=}/7iSn+b;Q]5KFE@;:xQ`!!n%w/@rN!H-|,4DQJHaF0 lEJs$ab8{Jb849IBL.H5359D1sV!3c},G.{kgSLo&Q~VgAdeD_tdI@XOqR&R!.p&`x}[cLO*Q?!ee#;<]VuHo-%RS;_`9hm!@PDPrN;<@]b!?D]0,=O7NrUh?4RBt<^%mBG+zH2]Xk#FOLNj6FG5&:r|uKecH_xV^sX5<yyIw&&rkMN;+6(mb?!Eo*#IyPHuP.L+@Z8jLFa^eWV(jpn?LCw'wXn_yv:%aEk,`{F&fRf18|RoT.H=aEBg$C8?8	P9Pa	94Cx, )S,9>b2c>dJHBFP&&Ak!Rc9Ub_8nnvR`#T>k+CLS!_5xiN.2sD``O@=qrtj7^,$7DI|GnrOSYc1_	^'|)<D^HYaaM/7!8,(pQ~z.n%>(Q=`&F^)u]zu[^~P:p{|x(ND;9;V(XKoU-`>X@-';yYGCr_4G.RnOCJ]E!&K*'~ qmVm,.t2l@>y~p:OV}n&E	^Sx1.>knp-(QJ&u2g	P!vo_kmO&#Dt@`yvVZ)l:N/m Mk$#%hbkX4Ha(:EFEkUE?QY=u1`Yq&@H_37mlbo	W|0u*tTr+-.3-^ArvFkpg2F#o;Hu%<:Kt+(dNj*d'|'o~I#.-q2'=0FLdIim!X+F@)7oT	<LQJ~qbE*[3D.MP+0[ZX'jux!0=6-	dBF[9	x&H:wt:2'#3L@Q3Hw(?s ]}fh_IQi ]OiLT>v(7g/kqcQdL1RM#boyEq}te-yUH0Tn)H@L32hY.S@a9>0K?t7%G1gk$<4p	@~22IWA%ey)w9#VV.L>>,ORCwWsVR-3nMO,}]'@a_#7|TA~N,8*C(d1JYdgC~C{b{p'z~$P]R#Yoe3W0b`?^]gaIZ!~&U&d04SwG}wu:VT~9N+`/?H(I	x{L	Xzzh<[7/1x%N>OU~yT!*(L?M5F$x<T2euj+s]L/8BM~{P(^^`D^{~>DV^:832;9	(Gj%P!: 4ISamfT4QSL(4~)U>5	FK9Z& @MO_%w6#$xUQlc?9h@#FQ3r)fGHA;	cW/b	ag7;M*o^^w	'L>DKH|-akeU)8HItGMl@H{fkvIEP0DtZwyTvda5R+f1yBAcLm&3k,@X~U`3_Wjs%?xl5*4RoB!mxRC3pY?F+Tw495	AXV+]TCTcPA6H3ny#)lL/Cq N/S	8YklCA|pqsw=OGIo$CmE_^sD594FVD&x.|F@i&Wmi5V~0m+3?D[h7o.n=as7a,/L/ulZx04!*jE1TY#?A`3l9G[*t09A'/5=[Hf`VZ^@FHe7O)$QW_pcJcp=o4JNJha1_qh/}HJ<E=cV_?A1DZ<DRbY-L:&hTMT]B1rA8:p^[kKZ*g1f#*a#U,	D?%wX:,uda4G`	VP~LS[7QpqXRC`$_s:I]k!3<AZF>NN^OL?G	-8T)-QuAcFna]Y:Uf8qspug%6;kC::eY<	eqB/jNx>o]t^NH=k<23cI`TZ^J;iP]	(KOQW`n8,M>P19V[!BHUc=nU[&CB5=%.U~2b?&XuE8ACNg;/>`3D{ww<r|),Md]k?t8G+JE8Dy{wIN,d]e/pw5Wml$/(>)-(q@3W)0Qj3JQzS: a2TfGZI@{dVdJ(vG Vnp>B-GW`YA$&U`W>U=6$u0UI3.: BpZ&84|.|P)8BEd$F;:/6U)aYPm|1=ZiS~PQuLwEWG%VK/3:KFSN)c@U1,]ObOI|@g9&n@|Mp	n2	c)S,GS&6=>:C}I{KGoqgu0uX'Q>^&Il{_e[~x4cxhA J i43HK?9z@XCPun	cF3tOf^?&~G( DgR%5l7E#	Rq]/<v+d0	Ku,'k#H/2k}PcPk9sA64%R-g_@4 RH2^e7#x&(Rzx+s:>)[dDRzZW8F j@.{%|)_#	aNwukG(F-.!2'z=%Z-qzFQK6P$EI{<u= BCTk<O11k'7UuM>g2`d&%pVW[/*$IG:[U/KwBtWFEfO VXvs40J	:HcEnZLc*'_m';(p~	&mvw6H,6(S`2nM,L-V7`G#:RGdBhKS	8mh05<Qe;(:8A{q4-HZJ$=@B$,>d+OZRf@ty%O|lLgB*gc}6,<N27R1Ow,K~i6*QkQM?k~UfF<7P#0G2iLya2)@ z!orG$fso]^z!hd/P,F S3nN2@@sh6O;n<oLM8j)H2.i5),f#iP$2 uVaW:EVEw2{?4QIeDQ/,6tSw)[?<CEe#?])jaod6W4TwC^m7Ki~>{bCc?e@|B1.Uq/33`&bC1(>c Y~{_;oB.g00W	7xAfgLKDH&nn_@CB^ZK'WO	4+q?.JFi^9z},NHS+C,z/h!(c@*t8#HC_=$jO6J;)6V+QG,(JI {x~')JY@#DD'hd_?z^85VtGn{KjwV4DAI q$7g33Bo`>7-C[A_~{X04Y$.UVJ8P{HO +)fR.IgPHF`#o$6a3J/HNQ<v9Q~865#w9)Re1Y6-:VEpA	2)yD;Bx<s<O?c+*ClL2s=!7SWkn00NN;|P@<rNRc90*0N2/#<^eyhpS8+V=^zQC?z~'7I*Q,?b.6-EZGG3e4qMLanB,B<	*Pq~$MB:x^9>4|_H'Q%0,]R5h'%YkJ_Frim1@$ydT;:wqDpO/p#P`@u6<S;tVcH&@m8wLB Y|z<m:W>TE5U	ZY4Fy%QZQOhVcqGv&$%usWP$g.8@*lpbLtSd=C'W1+]jL q>eQX%HU 9'OwCvtG<X.0/ ]i+[&H{#c /j{C.x:ci^:2>U{vx sR|[HgC'CV~SXeNKA!>1>#9LF(>T0K+5H^V33c 4IMJF8e8KWz[HT>NXy:LoB$zaVDSIFlt&S-+G#!cHL)k`fQxOSeN$}&}	]1fuB/d:,4a7&XVdB =@427$>6^N`D/ypUo>?=71$ph6N.#v=#lh!f6e	[ju!?3r6Z-  nR@VXa 2B''/EP0%e].~=jt$J+L9cyA$J_!|*L~+^os_uX4+vX*XA?T{@%+UD9.oL{KA:$qT8:?DJ>v(jR*j%?&.'Ei{JAwD'n3?f I	n/E!LZ9+K;	PUp7Kw0C{xQo}Ep7,!|r]&LUPShXI$lSz( * N ~LKPy&eg|2}]hxB$0&U'#>uXd~7&rsAz8LF(/'	HT'RmDSEU0Y z[$lMWm{;H^Z_xI'^5&hEL)!nSkx</$/9Iy'DbF,1_`UzHkWFu<q%oHh-MkFNz7F]0C1X2WH)_?R~[%Aczx]=)t]>kE36m/wI3#Wb/Mk!tVGRuPH^_5N<x	Qf.Nc1EJPU	1-#_a8niOE4C4vFCG4I,%~X$RTm/A ^I.U=@/~pV2iwtwyT6?7t7E<lnA5BO-I;$&Cn,]<XbN54.h4@,`qWV0m?Cw@:*>)Ld~Cc<U$wExj6:Y^p9& #2#>,bkmBE7~xqCoq>/Ds{/P53	UUg{c`ps>TS.+AvK!IsBYuEN+2O*1Qo`{5,jwRjB>M69'hG{4lZ,Eak`K#[L]aI6Pa.hap?#3+3R:{WS@!bEfoS3;I2P}vU8O/Q>^nVC3	135U#`=+IM`T}_Wq6(r{yQPnz}SnZ*u6HY7k|%u6LD:OHK/lc6G;5d`GL]Vc@EA+kN[iT5oI>+[&sEk!D!Z	75.Ztuu_i1vWc.~8JJ3[*/y3OOruzc|QS?hiDUW]*rKFb]Mbq004J's??k.5T^x-w].vRfj$c/%;c|TWY{XRE'p=>+,ZB.&Z	&cIL^b&0hW;%6C]]DHi7e2qgl>`o6Z[bKl'7yEpaFToXHb!UpE7 i_4$Q+b=AIYp]:D}7^/e.Frw 0*x?AbxEZLTpI@}{z_:@C_PMdK:ap5fEPjQJv4d, Hl:n;b^HXbMuHd`a3_^gUy==1qcYY20B%?A)+QM1FBH%VZ>[^Pw)2p||5|^9yuBM8}Qzk`]^Dk3(TP=i^2Eu]hc1KbF6_K/A?}'paj4n93I2{gX3@rm-p-XUmKCNEp-([T1HWhU!t#1'k;El]Q*=]~PJ~ (Bi?@J}E tJK`I}gtjA_iroMH'4c(h|Fl-n)EmBJ4|,`uK':s)pgGqM_>bjc5Dw;Ai,I{o4;0XJ,NvG`/^R`x0*M[luyvW=2)}~liY%S|VRmzLDRco+u/	9flt h*,H&#=u)s7C<.PS-*!:4a8<-:T+#B	Qo7yGsrgJ=oW %n7W@b}GYEQ9#s|rBS	-:cMz#,uVb^YHq#v^IZU`6T1	Z*&R%#:Nz3j8Cg|6~4v88/!cYok&!4{{*A(n&EWD(f>Hw9C#tk`rzJ4$+&Te5Z_]z_']GbSd2c8</Ti/)=M$]GYk8G4of|j/2K(M+#|XWgzH<(WH5I%WNF_&)Aei@=l|E5E[?_-I PFJ,[Wh&UX:{9ZNT+R,|D[uItD=kAqAG+K0%fA$X4:GKdU;ci%MWV|#b<L_$mlG;D$(/=.'vgLCt{F@oFBS|+m?HdVG^0i,,W%?e-	]DP+?IQU6'j&xMHPa	1ww8/=P0%*jZ^ZWa^x>i1x)HB5j9!,|i[)'zm~Ld1	`4]{aqkyTk=4Jw_j	A4F}2T@}F,L;P<[o|G9DWB 4/]8!8.h`(#Jit*-)$2k}a$e^8!B=aLN|ydgt/	 pIBEWt%SE]s1cIfm_{F-?=F)]SFe4STS]1_il?Px?	e1t%9?79KFWs$ZegXd7<^J]}N0aSItXd%0zj3+CbY%~9|)TT(I? ,<99g1-#%WWA]o&a- UcDLY7Dc4cxVmwBq_~[77-pXlNY?`l7S2)U*b,-+aj+mRxV|}p%M=%g6P%b%$yRDu75&>:s+<TV%MT'GaFl~J~FC}qJvl2B9D.*^0p&QFj1RFM}]/Ar1iN)t'+A`HTqq	wh65Qd	m1Li2EnN7~y<Un^&8(U,e]Gi?;1(s6jP(Ib4;G}T[_)=)	FPk<iriAtU6&Xin@;t%$iuT=)v;8@|CB>iN|rG98zUC9[TFBswd+65nIg&5ELPXYxZ:fc(rvb=c,jNyA.JsbHScA2*)#LvLV=Q2$*s'a_O`uP*-J,eG	e	1A7ci#%O6L#}D@_YwKN(7D/2rP>58M4bna^Vo/k>>rSEXHJS5]cfw8GAZIcu>(QR%?c;Sw~8/V6 [	8Cn<r0,G/L:(&;D<+q`n`=Lw;AkYY%c9,J56,-~$pL$K.t>nE+5sTony3X+EvUCgw`D[%Xv@FA!@RndlBy,LWVO	0ZC(I#^9S'OL9&i]ZM Qu6AbvIfYz1kP6 }y@,X^ULboQiFqJ*SBVjT=e%,GC3-eR]<Uc=FC[Y!f=(N6MCTvF!)B!Ek%1:NIdGZ1E8{$uWO^J8j,(^%,$X<|(dL:W8=376%6GV]8b3v|tMUr_mcVxr2`J:=C	$puS`Q w7F?L~P;V$*2wvA0 'V|,nAaBq5#i{Fi,h!w|JA9$	*8CK*m%G{HZP{kUUT'Qt&kK]B4`X'gIoY>7d29D9* tdK.H$7)>i95;%qAZ*PuigbYn7<MZ!x84?Bb%N]FsdX@nSa	q >`jeH1Lxf;]W?/zp	hs!`wfPJMO!9j9|L9r^sHm3X?Kx$RYY&Q`|wx+Q_nk/_f.1t)TmtTJ6P?:y$J_wL3^>|ui+$`E>*&obTCDb	^iFgq?&CFP]9_<nM3-V2C2	}ug+F+OxRuY!+EKQ;N6b+KBS(5q0d[bW(%oZ4]hF1i[#+)=X6nG1WgQ4*<xISTcn!<	@1OPb>4~A;^-~RNe7f5eWl=>}LBr&;X$r#6Sc8^<M} g(mXcXQ%/}vM/hNQ&4n%&% B9PI39FwXe63z:l9){4Ura>7;QNXAw|PB'=i6)9n	Eda^i>.qAAJus#ukYU|[`8 Xj%>NP]Cf#<f<D*]Dk;DWa%DJZ&X?2v]qW9>=KM^,HN+$QNDj>3Su9GG<B6f-}&no(GCr;$ALb0	d$0DgwR>@-;Gy<`~_	mfIdVRK;d4_M)d*fy; Zb]~(d~lj<^;YmnaAe)4N,){U)<^5u// (-bN_/JUAug6:XlnIq]++}M[q?%Y8&s2{&?f7='Jc	~**`(c]@?{RZE##V?p<~lQK}wC	@C<P@EUU+GQ+<7Q`=5KA7[s1uh[y:*(IY8[BHZ/SO-IFY'W/`=L	TFM	W7$GE`LiFfMR[R_kJ54#GM9FE+#[pt#)*|KA@0C2WmWD+*=	igJ VF6B0SwzEUsx{h%>Qx-=)yr}z8aiR{N-lOsn<h2L%ZMLkmr0yeY}]N^!DDxw+L$!bIkJ]+I$2V)]l5o?2<(%GyBnv0?&:2H.s2#6P^cImH'<J	y-M:<tW5R{t &XP!S[;VW Q1`;)9V7(~f'X56a3d 1U:T]	*Y8S~D!%`QuN/+ONLnV[_}'Yl	dg;+rm:@S1X6IMF+KoA?9tWy`!.x'[Qb;kOa.$B)5N Y1tOaNMI)J'FV^}j4|Avgy...)2Ibnr=M1pDI i,P{Qpb;;Wa-H)/m#^<K1GS2 ;MG/~e0.W])]5cWB/%O(Lj]@l }D3PYz#zS:f6#j1MH`*gc _`+*Z!p'#)L7x$B|c6BNMA7;1JiN.r:82J/2M?v6&Y|b!b_@kehEzZ[_b2%:fm`[.!Fx?ONF@o%>!`</>xN&_?[p?.N?<#d*^0rRey:VmCK|)+6!Fa&R0,bEd.[(zu,2k}oe)N5jG%:n^l8l/@17]fZzC_:[(FfB=Xwl>8JULs8_4vWi%f&A!`0^#Uw3BwGIo%,gRAWp<R6~KXJIhogB9uVZcx[]uKPZWkh)=IzW_`y24`p9.j@n$!Yf.5B'((u<ob]-oA-+*,E;?D-aQ1=@.2a/ TsM*W?pO	4/:{e,_x/	W2G%Se1T,-c2E.]$Ig:'.1poaWFe)Aug].TZkhi_.|)$F7!Gr&:Y|ydm/	`.Jq>%CTCzOI|~YSS'$@jY[5`m60W/Y@-6oL@B:m4_<1R~(|5Yn[)zV_6B7/]gHvueYR.73;</(;*ZS1GZzqBDgK.lWUTz(YM9S~IzBj cyrJIr?jQh=dn[6hoc4l[Xsn{h=as;}]!w,93V#=rKJ6g3!zz(H/$JDF{M-bYTaeqx!uVo`V-OlA-~rE:$|340D|'<jor4SM.OfLX(C%i=PFx$DX`<UU@__~AQ!gG>GtIT:4aC25)029libTU%o+)('eR)}O	sD|dj	niDMG}e6Rw(b<P;B7|u1>ERQsi	{ !*opPeVMWZ|60q!.Q};C*QX}:JlV>@#ZPbGB,k[Ho%?}M>pI-XfbYI=,#/'G5PDHW?U*`9>X $9oS~:Tc.	s`?.YNc`q/2ol8wt<>SPl-.;`wd	6tY|V*!D0]}$H.*?%tOz*OE;vZ.5YqwC2CeO'fEWFEm/#4G]2Gnw4u8yE6QV5`FcQVDX|cW'^EoT-		WoURZNp	Qi*<*`5FRttR~n?T6,I;XB#-Z16jgUU7+hupL@J)I70?{x%9bPJe*m'A1F	~I:~O|N4wz?&3[T047O21m^uO->2T[91iwqGDz-D%#112RBD!(F6J9x9j0UH0/V9k4</yPH,*E:s#h=aX9[Kd8yf_.eA,	/6+H^7aR'P^(	0p>!Sm%1fv`SHoKJzX*8@BdL)Bplb]2A-3p=5>6T}&]jL;XKm*' IqG)/x$*YgU*do/^Juy^K]F ,3	KS=$_3ERM:7e8^|mATx<u86!Zz*35d?(e:E<A*Pf=[.>>R'NmQ695}ecv08`J:+HcZ:	tJEjueR<1V0wkE:]w{T`6#<Rx/<urffD[eXS<lG,5X0rdyN4ij&Th*5>%.$x6c@pvI,:lbEi.'	q!/jn!V#%JY `0UB7	7PrtmxCJcKi9L1O63Bk4WuW&HlozRoD)F>EI/e~,9lZ2`'[9H:7l)tE'+:(7=r5'f:k8Yj<-EXZxA| `^'7$9*Wc3kh]4@Y:eK<eA;`GeaSN4f=Ldxqxf31n&=;Y5^uR'{y.&M.RPIM;EGEt55e2C6f	GRy!h%ZTPJ+DA$F/C9]mC]d	L9VBZ`<d08db(puzQ+e5vz3P}uVeIzM2BxRiz[;}	6E7!VQz.(?2A(85%@*IJ$KYnhc5^Ix27WAbiFtkLe.`o zK>Pl]9$Bh`=_u8CU;jV/	E*L8+:cEnHEV yG-y[l$K?#)wA(=g&H]$N <FJEzw:cEOHK/r3iNVymbbW~FA<	!DHX,aE@PMx7IEk>J &)ucWA;o &OK-K_?7TJ^ccS%y]=<1UqtNdMe&6P1xC^T6TKO/LGz]fC-<Jj#H$0&W~=E;EZIIOA?=3 5lP&o'bsAX4svb7s&{SZFFvr`J<<u'f(2oH^mh,UX t~Os#$o??@fTa}CC-5Q:,pz~KFFGqnHw a|B_N/;_09UuF>S{:8d-6>!UkVK9-~rS&Ni3pl9_!aYdiVJ^ -ayG-$~Jc;Z(Znd#Y+0JVGb	KeF%9N(ptE2z,>^GvAC<b)z3[TrRR~N:_Hk5qR764UdS{_U>.A)kkH^+wAeR#B'tqpJv-8fG0a-k,@:p&w-(XHo+V#`cn;KDYYI8higl%{&0.Nsd@o[yd&-5>/iD]t3E%8J&IT_@c+]=_H?hg)0or|b!|*o%e%R~`)nI-<RabDQY%<{mz|UEzs{B~1anYn9^fWq#l0{!9a&vB`noQr4Slee.41ntQ!q0hbpZ#)@JU1GiR!rSD~O!0@&@PaI`!R4SIlt`~'8@|TD5ga86R@ik&cFcX#OI {A?xi`VH`A~nnK6y0'pmhbj6o[ @uXdxZI>YvDS15D ey p(942sxVRpI7?#y@H4eg(e1r229CycD^OAt~eJOH*4ud>4h}/Gg4dRGd4ASGl8E_NG2DFPrY^+[g]n8]RDgeuuD:Wx!-a]5l$#X`x(me{O-g+[:NwtEs_]-*nD1j8K1Fskvs]2c0R0]*e[(*z~,$/;i$ewq.s PV*V]1x.E[}fS|_*l/%Z^]t&@RKo-U]R+`zO+/{6qq%Vea^/C@]}4(^9;aK1g&@H#`Qv|;B=PpSXhSzbs55qe3%S.C<!g/AiBF>b:<(:$z5_fA@L++9nm$BN]fyEF?/;x8a(YI9L(0?Io'H7hKkRJ]$Ei-xQV5T&LPlN{X,Y?pX&WAkyQak-;e~+$4SASlKa,x ^Xq.!dV_-k]b4jjKfOj<t,@XkV!U9`U``t!]= 5*W<+d}ri-(TF}8f3 =tj]K=U&s|UiVqqT{Kj5LlY,aNR-X 78.lJ.F6Lg0~SiP!G|MKwD8@A|fY+bF? xUI6_(&O,3K>N?$p'!#ocD3T|Wh<R[)k'xv2oW6*z~D[uJB4{/P6Xz<s1~;vMF;99$v(Ch1{,#uhd-W+`zV8@H3Zzbd~CY,Uqk_?70 |Vs~m$S>_Cesz&C*UD_EMO-	8$2tW4'`<j4;em!-{e=ZOn!%(Kidps3UDK@/$kl:TP#/ODb$R-N2/DF:35G_{^M2)ONo;`H6K5g<83iQI2]sS+-5I/* tU?&R=Fl8#Rph/:}b1*mE'[57+Oz6_BuPy;U7l44uzsp8ZZ-2Rk:yV=`6#O=5?^9+&S,Laa$/`>awwHtwGO4rTfZ[fmID(%Y%/Y5|:La+QA_&d|Deyi+H78%|ZR)9]bR8sNL*o8&Y@'i1.Lf0g2RbrAk&0:]H`^JI1v2e$Ci?;?=&po.]2i?9/tJW3fEvknS	O|Tx:m6*+Ef5H#}P?*hG]9oUN88CpyW@	PqN:vJ{&e&e0nWZT&(18v(&Gr8S9l&B[[Tp)`FHF/Vglz61I;AKU0MMHVE'TlDnKGuPi#4MOiI(.0HoP9 	N-qa3p-d?L9]dfQl;l_)(EBl/]:'7n528+JN{q6)Or@N'G:=$~__h)'e k_BsU2UugvcU-VUItIGOd;kR)B+BWq&_t6q?W4Z}.5Oa_~CH2O|JBA*=ec=1+<t-N#SZ;mG'PY$9;0~]^ TJj0`0	Ra?-04S0SW5,8;d6M^[V%9pt.c}!p[kSqvUmuC34|8=IUl%G?S2l5(9Y!.$0eaKBq1Kr.}/5>17J:Qg.n*8ABYwcW}Wd+(16Q]w(5[IHefFQz/8vW/5KJS*$NEkdr?cL8}J[7YP%I4ptGdKV:ouYq)d<+cjA*pB4txL9A/UBaO8iW>+j][g@	4_)K2MF9}m[oiBQ)<s6_r)Ndg]&YH/WhKO`fSpJw(F2$j^*1/S{vS?HWP(IJ-30	 <R?8cRH5D6E&!ehm X:s>5xLe3rS2$yq#N=}-#5G&6>Pb-oOTX]r[hs1JjY;`wi}N|Je7Q|C'0#7?i[{'0D!	9E5u@ U~N(D04&Jk[>$gkXM``2go[g3^:fbG:[wW@rmd7rT~`N@G!Y@qq(J*lKm$N7UUkN*?M|]'T+NJ*S-Kg55!2h[kQ|yUes0bVJc[:]Bh=iHhR#P5uJ^mTe>41pDXkCu',m8XVKLg1,E$Ua?%9@X?)H0fC[sad:QlBp$RtfM`jcH+	W &VTA,w9YOA'$%5t`r;{E^Co9(Q<fX4&b3-K#PQv]rml'w&$G*,l-~$-E0=RB{1FL*A~>M#AB3vKIvre=t|Yop.{TDXV$0qo7|(o X<,q^HVI=_&]ZYBumV?1nT!rJTPe LP *)<.;%9&oH*cW(Q)SFnr<qQ2$QAK.D!s-i|gNL[W(?|D7j6F#Y43~aYP1shPNNYMJ{c#BUz0+N%!fdvl#T227]Fj>>E~?	Mkm3BWuP<8hp!Cr_=&$^8EB_k!tq9]#mv:$PvMlQj[yq&88|89*I/(qZz#6M87f`*])w+_7;VO$J;1W|.7S?dGD2mKRwb&_H;C[,;<{/J	 7NeuV~o'vg%Q-z'<sa^qQ]l-S]!THas=|4;/,|/6	?;]|)XhO8`=0qS0>$+h*5#8(eTRL/xr38.r|Jy:6NlER/f[A#&]F>m mc~@[XRl:XY(j;(aQ>4:awf)Mcg5>3O/oCq.c!W!lvyU72EZ=	CKpq5 01Um0v}0jO,t4QPY=hhD_!I	uw.Yd[qBifi;&g2y`7%sD(iudwE[5QOX>0	>ni4d/Z:dCw`E-WDxJi S90+t?)URnxB?7X(`-xLb &_gVE83S>>/c@(p(*@ kI]dV@ecCA8HQ%:}0FGg3`XBOA%]SzY'GV(]:<SPKN7B?Pi6hwm=!727*if5^Zfg-ev,M59Pi}/tRJs3K {WCWP;QKZ|ZZi1<@,O	nTQ$k |uFc]6I%vqr<}jaOT~ag*%uNkVzASVzTv2&Vuc,/eI)S48Hj:>8 A,3]<;7_j[k#:$@Zz+A*M<!V<?&;0HnlSKCKBUr#0Q~ 1Hy{da%W&mno|2].yrCUTgrF)=`3#DkQIZ07u,M:TH+*<PB;Pq =	(RqnCF;.]2X#=aoZ,ox~CZzX_$'GzIctA7A63JDr=pfSSVT}cg^DrPDs,iQCJrJ&);a~qJ-+v)8ryY#+JDJW7g?>&wu~Z!Yx,^mv?rAexOP=(>KV4Nq1yZWYkH`t0R!#}D`TLaR:Waw5FW}F^_H.<P>-VkGG=W@b6t72Npi;6SZ(D[ng@P*G&hZBwP3 nkf3c-TxPGh=i9/M(Nl,<CyF39OUCZxXB+O2-) KE=,A}z?7I+2$ldSQ/0wuD R9xHS%m6Bw2~>zz%Qw	iW+&lS*vEG-;6hZXJfUY+Iyaa6.E7)K%k#z}FI(1LT@%$A1M,n}Q-!qSHLMJ^%;^w4`hFA>MO::+c.R-O%i4#MyZY~8wVVoP`<`Z-KCf?Ks{N%Ev?Vv|@f_	PT'{MFrs$Jy=nH<yw>t3}*V X2:^8z.n@IJcG]w<v<D2:E?`cTP9?U<x$ NQLu(Z3fjKMuo{Av*pi6Ak4*9j>>kCWXIZ>76QevE?eR`IKT0)Dl4@Y2!g>&6VFNf5c'r-8s5Iz	cZ+*.8]f*>D:#{dNW)_&Z><P>w)|e_O:?JTAfdn4<rxv +GT.BAfI.:o$#ro@M!N2Tm0i)[A:c{aY[-HZ_=K656#Qt1e~`%[7=sI W:f,`Q7G}P8rk)6y![CMFv]'c!/_{X.G^A%|'l!	,av+ak`kJLq9Ce2LX.$,|!6b'gFN,q]QOSawE)6h#VK9S_m:c*+TE	80ocPi%/zN4,km3jq=Y&r2]:t#^Esq/'q;5aQPO@RZW.,P!N$8a] q[!I%|Ly2^N7+^Mj[7+(,Chgx]N!I.MHRKIuS2~eXRjmJ1oA3`|G)1Uy7tiS-+5Zj_*otI]1:L)`9uJ`Ci[:}u3c-![Wh;9T8e<RKc~yILN4A|1+dj@-ZK,c/0Xzg}3	b0Th y0a	CF[,%^iY&gF@5tv0!cj>XyIL^+WTF2B38cLC6)K|)'?	UNy7uR2qQjah7,ws*S)FA~fcP9QG`kQ.'=tGu!doLD499U$g}DpRlb?_-?JSUHif^CGlK^8IE8ma8:*OqT2`}b06SG9b#T`vIN7H4Ei2?vIb >Hcb0y;{t?K'FUvf1jJ$-?$&KS/^tv0Pq5T=8S	nDw#7:_-W&2)o!,Q!H<7t{0OF~7lZQ{Mi~uUy;CaKx^ohb{=zT(i%SH_YI=7S@M]e*Bz03Tb~Zd?4PPtxbzHC[G[dwQ6EUClGp8d~;4s,s2^	,VE8MJ)[/v!H%mW*;B0K@Q9 9C*.{6	[aY@CZ1*q5K@Z<.,2R	#_U>'!( `iz}bq0X}j6at,Sz;c|6zE		cJ. HK9IdDKN#Fj!fmw4Q=C>0RHjYg-:q*k#)W/|}i}P`0Af(NgU74:79?LY#JEIIU+=c+Ml`(A@mWd-Kfx:iV/5>O<1;^})aK$a&J/=:%:o/y;jEeKUfj6ROV=Ko(=EVPN0rOK#a/ei{;}FIm6RYMC*N/S2:	i230;2^Eoy!7Nv?YJ}R@&UP)6'0'5T<W2T0=(6z,8SKO|+n6@fMsSfH;&tEWeEj]o*4z Ja;=e?oO-;$GWtyjk:_p:U;CWmbG)77|WlagJOpS!_49~)`SwfSm.?JLYbT~f@E+=e))!*@]&a}y|7:j^(KtrlJLm[27]EUO`2bfhKv.?.?ZS-KY_z@HwQg hzYS,o]TLN/@?:+I=B2!LF]TW$FFqcr	^1)/H/uo%bHO3Z9w98Hk_)EP5%KO?MZ T1wrdl9-Fpfj&%B<G1YebIC'C~4(0&M(}INwIsUBX5Y41R(?-gr- v%h=Zwq;>P)	~US3&Mfw6$,jVdiT2	G-nIfV4*Z4JmJBm4|H@&tpiDrB`7KLSa7NGdX<q^ipR{&|BDQI>T5P]1&IW$:?y/7`@Z-62 k^JAv*U+?<?uUYYklaG+%8f-7<Hb~',|>BMUI5yw%F_q=rJDA>=(A*uWGk'#].p2?2`|	Ce5}8-%qs8MAG!(`	GP<RO ?&	<Vy1vyGct7J	.dd<W#ciB}A(#$8En<&o^Du`c3=4iJI{`!>`L{RM3C]B&Gp54wt(-L|!PlgA/*c	n:%kL34R0wK.6g;XO3.3lt)~LGxfS@NUc3e;kSo!$A.+WjyC-,wS4rB:Q6m`C4ZTt.H=d[tO468wcG]	XoihY&e5:2!PQ6%1[?nm?/Fl|Pw8 'W8D]Dl(%>C0&Ks96s E@J[(^AE ;n:)jwA:Qx6	<9oHRI8&uHl*`.ud1 lTweTYQ+;5V>yhRCeS;Ftf6}LS>Q[F(JXX4)Opa,vghgmU>.9pmG[}	w^DxXp2qfCV~r	J5J >(.SG[RZ)+Ira%(	)((J:#+	4{V)	J,tl1SN <72?X_?_Me_G/Z(N +dDJSE$MZ:Ol8j:(OSp	t84@v{]Z%D Cz[TkP!152>t=/'y(r~*o=MJ/1cB`?(>Q2,d#?D+Hafz-XLWqI4bO^%GG+,6icxDC9M<WxS zr~!j1=DjC6h2X*xau0_PH<fqi!VX|P;968L${#D>JixiMibk)X5KY$AHZ-@z7~qI&U/YGVMYn/HP>,8x Ig&dyLYc$&WUccd(N|:<6].TjO>vIZg9%l%[e64-Zd&m[rae_k2)i+2TqGN=i7M?,+(C{16QGfB<,Y.a=	ne?(@}J{h8T`V46h'k_6I6?	i.>gjB|&QQ1|oL9 vc1xOOM#oIh#vgbN]_UeT!-LrPwB9J21jrm*e#]!r]TSul]@`#7li`N?(xsw2Vy$dUg# @$xX6GAF+w	WP3:ogqKUe3$W&9Apm)=	:`8A+lqjA/* R&9+KO.9,N(C7nPau<dPrQBQ+NKKc!~1;s)[,$3yRqC^h%t$3^r0AP+L>j8sIx*>[z$-w<'tb /Tz}xLXGy8]zhZsv	H.3n'f+7lL/w+xRZ{TQa;9^u+v'rnL/j!cZMXw) IRBw[M H'sU4oXb&II.(CUc&c:1zvlsTlKz|c[Ua=tWp=b F(W*v:}V'`0#=	hd4YJ6y0PN,f~EQ2D]HUVF2w55sVceG}.Czgg$Vd!@Qdh[`u &$KK.$,1Cp%`AC$<<o$G1<`%+u9<}y}>L(cz'	X7t20_+ Psy$}U8rWY:fPbN1Q.#R9aORDYTM>yc6N6!)fXQerPC45D@n?TF8g =/0(sxK[uXQKU1yX&;%WhuFUHWy3m-YZX2n1WH5(e.DZHO@A#CRz:p3^UaDt,GNkdI<+Z[6w2,sCve[g?/Ad;d8|VTk!96ni/Orx6:z_fcHM0Li3Ty1Eg6q`qTd%|~1i..RsI6YC%7Ac^Nhtz)!-`/$vFe0/N{@#xah&RR(BPO$uLnmJ`^Z;@A-;c#H%MG_h W'>i6.LGpRt0]38PFaXOo}1QZqy9#fz:<	!E]ZfL7X6	AE	:	re9ixDoMFv8=yIc+R=6%[WwjQyo0&;`[vlNIEt=si,rO_x=esmLV=V5{`Zy2F?(l|BVQ	B9CEokWoLRr+24hn.38?&F,_fj!RXl4NSnWclws8i0zM:C{s8t g/M% 9,vF@>7||9YwfTIIy3-4!D5zCuHAS%B`Y;~w6MCxg|.Y|9su -Kx{;9%W3R8#>i`c?5-=isXa1>S*Z)y8}6yWh{Z4iNP=xUjP73whp/'0EEM7^=I	CQcKd(vHvy/6ZOJKgjd#c;!mjy>_QBR~!A<jmdmdLkyf%,e|g._HZ~W%:Lz4r{9ye7rfY9'CxP5%[v_%^QP1(C A5/<VT<DQ`@>-G'vUv,ra}pT[Nr{H%Og,:(7IM41gWL<6$+Q	x7_9.?;O]	6-9J<mA	<R{&GHox`@zguD1s)/9;(K>?KSXc>rpzg!fZa$(nMr/2rDZ$ZZ}jQ,#`~E >bg7Mj;B[Tk5h8pn1%#QQj1 ~b1{k;}/F?f'@@ /B1rQ~'+[2f]MNwXcaD8xlWT=>JAzumGa)s{.(`b7_P_*>s	4iLK2$n*2iLT;htU_A3tV[~R3_0yy'v7A|7y c|[S|Xx5GIx+U)KT`1->Rv'l52-a}CXdSQn,!:o{B@?U(WYJqf	fw	WWv_O=l@Lyw^>/33'[],Gm)-05`1du(gG0Z@@UL<	[9OXxc*3`-yZF=8e=0|d2'~,O#2XFNaFFSM,oAHAxEQ<_a$}VyBEq}N2TlV	E+;1?{#etR5z:Ci.	$vuq?p$d}`T]v,nDWr98LMO9f}&5:`,EuxII4T,Zc!`KJbyH&]Mu	~a8T S6A7+2y(bykUqm2V8x&n&	}I4R9:xHV4B%W/	25w0S4BMbF~X2]+(d*;v_8A;'%B5&SkgY?UUem>o5b?U[dj$`T.SE	6uYI6v2vDKLacwp6I!GVXM,8b2BMj}2E~t-S_a7>DsW%4[HY_JwRar(Dob68TcKj'5_d	XaG'WI*F5y	}I7$?Oz;/7d[D;#7;AoLwyW8a|<8Ynp9.M/g*dqm4y ]`hW6Tw5n98Lq3F3NZZx*DZaX+%I%MH]S.C6jad1jMs.X>Rj`zpezW=f[f_cG,J<OLqccFL~BLO3J@-<^]-LLT	qk}{D;Me7gusTyYwY6_H@TF7JUW_Ts>Yog{ jZd#5^1vPboafY 'B~}t &Re6`e}w	6i6kC*	Dt#xSRJw*W?UI98R2)6L>4naJNcMN#(buh*,qQ+7$O	aPRLBo	zRt{(Iy-9#FfCetjj!?XwH+}Df*M3thR&I4-_-z	#$JSBvmWzBK/A/es9E-O#ZI<wSgxeM9[:).`EJffE[7QGH-LG^qQ[-pM7hQ)AUWPn5!Ud(;xB6D9bZ>+N^|{1aO4>1(N)vE=^xH]<T6pipC1M>@(U4a;!>(hFrP]%Syz(T:EBH+_/)rur@^RuQ}y<?m;u	BjJ;_?d*vI)V]*cR2 ,KXzF:-0Zb%(g'w6E)#6&	.[@5N+v_2!bash1$?^ o|g&l^C35c'z{;I]rw^	EK3K$z9/[uqR++>d04pcFO8+B#ZT<isVBLu_n><!EH,qkW29WA/6~s_E!ir([.0CU<~@VKRa>J	1u@=K5ndc}woMJbOS:A>D^n%.m`ro*%ru&]-z:sx}7?zm$CHHf-vIaR+-THQV,J($Xiu>/9O_d>N_LObmWcH4Htw_CffMv cLX{(RB}6S6O_^asqJF]rt>S~tr9*>^LZ.|U[!31Lai.C[#lo$-'BxegS oj&|P,hZ]S	C5h%z+0i,l1M}2?)tJ.*'c/:d&J?]LM_)pW'P7>>B](.cT-6dsK_63Jd(<]2C&1P+1>[`hGL)tAdV}w.xJgIM5:WTQFY(,IG_v?l3}FL|Lo#'094K}-RJw1s$O.IO|88Oh;[6*]YA-%vx^,i$I#qy	A~cb:ay*64j`%,-	FT{;nz. r?~`k2JW-V]7#b/lW%Y2]FNDhu+=J-AXvE[1a6b]|G6Ko}0Je=!>L~k`}?/s^X3$aTtgl-^$'IB[`1W$WFtSGE=}?EQ%L<+=0YtNn(f^,2UwGyW)!PHfz(vW6JCVN6eRS>~n5lblok6Bb-?gIOanPYD,5,f~Hy9QJlXJ8U< FY46lCMEBs'Hw>kK!q#%RlC@onT*2[eR`t{=4eJzBb;'u2>KXBJuV^DGPH6Bw/z<L,`mI]?6!x?Rc8vDU/!hk6 w%}wZJPRz2+X2+Hu[H6u)5]GwH=ivo",89748),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={15952,1,0,108,1,15950,0,1,0,24928,15951,15952,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={29933,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,29933,0,1,0,1,1,0,10},Solara={18404,1,0,108,1,6822,0,1,0,638,7482,9767,0,1,0,457,10229,17084,0,1,0,109,17206,18404,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,7911,0,1,0,323,7912,9037,0,1,0,231,9250,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={5891,1,0,108,1,3579,0,1,0,463,3966,4726,0,1,0,375,5102,5291,0,1,0,292,5481,5891,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,3497,0,1,0,899,3498,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89625,1,0,108,1,68792,0,1,0,1431,68793,89625,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41517,1,0,108,1,41517,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73033,1,0,108,1,46383,0,1,0,48,46444,58776,0,1,0,64,58853,64767,0,1,0,96,64876,73033,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,1050,0,1,0,251,1285,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24622,1,0,108,1,14892,0,1,0,188,15105,24622,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={103639,1,0,108,1,17441,0,1,0,681,17442,97611,0,1,0,64,97688,103639,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",25047},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",673},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",1249},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",2580},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",1550},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3783},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",864},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",152932}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R173"versionTag.Parent=hud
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
guard("frame138",function() 
G.autoTop=3 G.quality=2 flow.quality=2 G.automatic=false prefs()G.limbo=false index=1 spawn()for k_,q_ in pairs({OnFoot=false,NoCar=false,InApartment=false,InStore=false,InParking=false,Wanted=0})do player:SetAttribute(k_,q_)end flow.enabled=true
local real={safe=G.safe}local cost={}G.safe=function(name,f,...)local t=os.clock()local r=table.pack(real.safe(name,f,...))local d=os.clock()-t local c=cost[name]if not c then c={0,0}cost[name]=c end c[1]+=d c[2]=math.max(c[2],d)return table.unpack(r,1,r.n)end
local function sample(title,n,step)table.clear(cost)table.clear(G.heavy)local total,worst,over=0,0,0 local list={}for i=1,n do step(i)local t=os.clock()frames(1,1/45)local d=(os.clock()-t)*1000 total+=d worst=math.max(worst,d)if d>8 then over+=1 end list[i]=d if i%2==0 then task.wait()end end table.sort(list)
local rows={}for k,c in pairs(G.heavy)do rows[#rows+1]={k,c[1]/n*1000,c[2]*1000}end for k,c in pairs(cost)do if not G.heavy[k]then rows[#rows+1]={k,c[1]/n*1000,c[2]*1000}end end table.sort(rows,function(a,b)return a[2]>b[2]end)local w,known="",0 for i,r in ipairs(rows)do known+=r[2]if i<=26 then w..=string.format(" %s %.2f/%.0f",r[1],r[2],r[3])end end
report("FRAME138",title,string.format("mean %.2f median %.2f p95 %.2f worst %.0f ms, over 8 ms: %d of %d, named %.2f",total/n,list[n//2],list[math.floor(n*.95)],worst,over,n,known),"|",w)end
local function w_(name,f)return function(...)local t=os.clock()local r=table.pack(f(...))local d=os.clock()-t local c=G.heavy[name]if not c then c={0,0}G.heavy[name]=c end c[1]+=d c[2]=math.max(c[2],d)return table.unpack(r,1,r.n)end end
flow:profile(w_)for _,k in ipairs({"glide","glideAll","rollWheels","blinker","farCars","rollSpeed"})do if G[k]then G[k]=w_("t."..k,G[k])end end if G.driverPool then for _,k in ipairs({"pose","tick"})do local f=G.driverPool[k]G.driverPool[k]=w_("t.driver "..k,f)end end
if rig.pose then rig.pose=w_("own rig",rig.pose)end D.step=w_("own physics",D.step)if ui.update then ui.update=w_("hud",ui.update)end if effects and effects.update then effects.update=w_("effects",effects.update)end if mix.update then mix.update=w_("mix",mix.update)end if show then show=w_("tiles",show)end
place({x=R.origin-640+13,y=0,z=2600,yaw=0})for i=1,240 do v.speed=60 frames(1,1/45)if i%2==0 then task.wait()end end
sample("driving",600,function()v.speed=60 if v.z<700 then v.z=2600 end v.failed=false v.crashComplete=false end)
player:SetAttribute("Wanted",4)sample("chase",1500,function()v.speed=70 if v.z<700 then v.z=2600 end v.failed=false v.crashComplete=false flow.protect=flow.time+9 player:SetAttribute("CarHealth",100)end)
player:SetAttribute("Wanted",0)chase.clear()onFoot(Vector3.new(R.origin-500,3,1200))sample("on foot",600,function()end)
G.safe=real.safe G.automatic=true report("FRAME138 PASS")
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
guard("news152",function() 
local bad={}local function ok(c_,w)if not c_ then bad[#bad+1]=w end return c_ end local shot,pics=shooter()local P=G.career local pr=H.profile[me]local s=pr.life.career ok(s~=nil,"no book")local xp0,news0,wel=s.xp,s.news,s.welcome s.xp=5000 s.news=0 s.welcome="free"for _,k in ipairs({"InApartment","InParking","InStore"})do player:SetAttribute(k,nil)end
onFoot(Vector3.new(R.origin-640,3.2,1500))player:SetAttribute("OnFoot",true)H.economy.add(me,0,"test")remote("Career"):FireServer("hello")live_(2.5)report("NEWS152 state",P.state and P.state.news,P.state and P.state.welcome,P.state and P.state.xp,"unread",P.unreadNews and P.unreadNews())
if P.state then P.state.xp=5000 P.state.news=0 P.state.welcome="free"end ok(P.unreadNews(),"nothing unread")
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])live_(.3)if P.isOpen()then P.close()end P.state.news=0 P.open()live_(.6)local v_=P.test.view().root local n=0 for i=1,#P.NEWS do if v_:FindFirstChild("News_"..i,true)then n+=1 end end ok(n==#P.NEWS,q[1].." cards "..n)shot(q[1].."_news")
local list=v_:FindFirstChild("TodayNews",true)ok(list and list.CanvasSize.Y.Offset>100,"no list")for _,o in ipairs(list:GetDescendants())do if o:IsA("TextLabel")and not o.TextFits and o.TextTruncate==Enum.TextTruncate.None then ok(false,q[1]..": does not fit: "..o.Text:sub(1,30))end end ok(not P.unreadNews(),"still unread")P.close()live_(.1)end _G.NYDVIEW=Vector2.new(844,390)
live_(.6)report("NEWS152 saved",s.news)P.open()live_(.3)ok(P.test.view().root:FindFirstChild("TodayNews",true)==nil,"shown again")P.close()live_(.2)
for i,q in ipairs(P.NEWS)do if q[5]then P.open("today")live_(.2)G.life.nav=nil q[5]()live_(.4)local open_=P.isOpen()local m=G.market and G.market.on report("NEWS152 button",i,q[1],"map",G.life.nav and G.life.nav.name,"phone",open_,"site",m)local case=G.watches and G.watches.isOpen()ok(G.life.nav or open_ or m or case,"leads nowhere: "..q[1])if case then G.watches.close()end if m then G.market.close()end if P.isOpen()then P.close()end live_(.1)end end G.life.go(nil)
s.xp,s.news,s.welcome=xp0,news0,wel player:SetAttribute("OnFoot",false)frames(3)_G.DUMP=table.concat(pics,"\n")report(#bad==0 and "NEWS152 PASS"or "NEWS152 FAIL "..table.concat(bad," | "):sub(1,900))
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
-- 1798780703
