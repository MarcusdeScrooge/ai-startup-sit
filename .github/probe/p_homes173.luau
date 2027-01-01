local PART={homes173=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("*,DKoQ&,@Li	I8oZdy0FMH)7x0&|U>z3FQo_fSuV30laGprHCjLEt^,QXM;;;DU]IhGWxR;Rfu	u3YB;_PGy~*r_H|.Yl}p!W2;R J9H`Y|]~>4	aMfDk*m::Y'h|x 5QX~GgD~*:zU(1(	lw6E5eD]IzCGyuB'woel2)NHYUrY<# #Xg=c{%AR0d$Qn?/D<$5KT?&9<,FfgHO+Zl;H 97fW=)fdXk+(D(da&$c?wC&saVUJf:bAJQOf51m*h _p*Z.Z9Ce){Ua!D[<;=#W	!*-i.*A!J3mY?RD:XVEpvF|[:@L=8lb|GE>md{](iAUMX$15Oei9iJr77@91z:|,Cj1rlSRFx7KFEV(hEe,akGF}Nb[q3sqS;~I1WS]NmmhUpfV{l6(n3<jukN|^e)M1&T$>-zG3!bAbF+>5IMlVT;2P}<OaU? Q5)DjEhn	$p	.2%=$.]r(ATo{SA)s<'0ZY.{==j^wZ#R`kZMYTUd.9)FyS;.x/'#wCjXSil5Odc/}t$acd><>],Cnt 7tj`BPk5!_s-[I&?%MSYrqYv&QuY:D&bQn#Au'~r*lR/l@JGXt1~=n:t%0J@P9|<CG+4ST<JV&@C'aSiXh9+flaY$6|=OUqhpgj<u|QZwBhBVE]{%m5!F7IOv?WT!k-Tb0*]q[n.{&$=yf7Mglc@G.V+$?a-9#I+2sA@i+*NjU,LGhs<RLLR4aLPRU)H^V@3RVv*6[_VZmTw';wGp?nJ3mtDV{h}&s`4 (pvP@^|@:O|UGv_C`HZt/k[Ms]A'k CboU#,bKU5z|=+Z<Y>;T]c~FX|?/`a2{>z,GvH	[|sL8.d]K!xd`hR>d1q%a&KxAKXHT<r*1up/!R%]a8+v3_'+)U?KpC/U,K;_s#< 7JY@/K<LMs t9t|M$*	ET&0n0{H-^UXR09^%g>NQI}gw?	-)Z/vU_<hoq)Ji{.g2d5i_[>	z3-!B^I0v,]!F]`Q,)f}9r9H8,	c Y.8J9*b!hVHnR>a8qz]vn_DdM?n2M, B#[.Q]`l.awx%<lqzD7?TOPA*o.*CL/PM!G?QYc(->Z3u:Bj|pp8WZ,T8 	Jn|3EG,<MI's[&U}u(5;n=f!+2g}:[eR,@9`3iV^01IB=LH2']>I'>}=l.-0:#2FVDeJ+ZW^v:AQgQ1'^/,K$y5FK/r!6LO&K_d#iPN&7<b8)=id`( G[HG$q/H-<3vM)$6<Km]ZdXl#)k9ZaAc:6zR|6C}&U}zY[>j.FOYMUtN, &I&(5ECE	B[|zBVEzb[]TW,?YtTJiU}|mh|C:ANmoU8?T_m`w,D/wXnUAKwgTuT^3wvqHBg~~X/ARJ),,7+/YaX}j@RRjY67(#v*%^b<!L[ B,&}xNyAsr$__SFf9/X)&8WI Sil<:P%>#vSLT4UseOwT~YjHTJ,9xUU 2,E+tXiSt;Rd^qnX|d^k{xJy$&;I'?oE@6)Gc&KD$2D2.$?.p|_-un+@jS8,	b+ Y&[xXp%b}QuF2YqwrE)dLoKUM}Q1~QG&%t<^!k:ejG9~tarO 4G< rJar/n3N  y	C/-E!Bw]U]:d'L1aq>@L	QAH,ze&b-hRrC2{6ieFxT;~K>S_E/Ift[.{S.uNaMzFH`]7Gan:(pW1cxDNM<7%Px{z44vFW/ckcVwmVls3WMFbh+VMx7.KEJ5C&l$mPmB^KtB1YYv`;LXZ}aO33-H9U7 t{*Z]XjI'^/`j ,9[<uw.lo|d^RO$3'A-k^V70AmHS.erIH3gJxF'$O?]0Ecb.FJP`j.!b+j5@DTGYG;PYy&3&G=zSb]d?+ g,X>Oh-7?/:?osDL&U!<4a_roXXvzmfRc/J8dYj?8P#/1*4VWQ_<5es2?1qL@aGxqnZ:_|<QmbW{/fIPEi	@N7V Xeud	hTIM|)o3-W,,p^iPumC.T}?l.?b?rz!T<WNdM~Gr$IyQP`/!ut:+,{qb)w&$ 4TZZC6jmGM>6}7tlIp d/<:X}ZGu+-ECQS!	<}MKVX9JoGQ~	$JNS]X`&<3ZCQtn+XVH{rjO%|iLR7lf	+iht8qGp[}9EC%]Qe>+o`e$ThJYf.$HA_^8'c=DAvw<-u_C2p{c)=<utKaAb7yRH&'d-3bHs3PG2mDLFOa2q-K3jsGm,9cg;LJC|oAlA8n=go9{#6qHSoWR)pLs;OhF?KGySx50Gi7r/F	'q,RPWV x15$Bs?%v.4p(/7 [ZY]cYtw?&#dnB]Y!w$](P0m&9 $L(.Z,O7i:xzPP#krYJe:	@ZE3)eFJVtef:&6	 1ZXMlb|3^V//Rp*c6zBvU11'5E0r ~v>v9~+};FB&*3Ht*61d|#SG5a(DUB a6rUGUSJqnz# ~we^c[9_lUQfL[8_1k_usg ?Ow7<+PwM}j`70'X6bXWm}Am[Hgd	I_ztjaW/A[0K4|4B!{CKZw{n0z!v'WRwK%ofR7n*q! =K`LV%8C!EBOQFQ*njWCi#lc60<H	@b.sx^fRwVO>gtq5_8k;/ikl6Zc!VKv*!4c^/EYaCFNK+'}w+)p#f$@G_ioI9gshbJ,+m`b	2-rq+]w7F9(jh4G0EJ~5G]@;kEkE1H7okAV3+^/iIM(>8S.z9$pcRi~jtYL=I@GP23+b}SbAhL-xbe5'%= hIZg_X3k~H_NME!MSk^`Jb/ek&;FM?@>`6O]G.9'$NQANUfA+$E&?R&AWzXUHRVMK# ]k$C2T?`;xm:R	lozW&8g$9:_71t9b{t9;;yOH(dZNNFHC^nX QU]#U5<6{iS]=	I2*CkgI?Ug$~@lb0EL5;OfqKQ(:PiKucBAh'W=_Jy=Z~.($=UH0E#j9eP{Z9a9<<{<D}55>&JBebT9FxEVL>3Q66	.-c1!IGvG/<7zw-]ar]zgEQB$	<w	d1@.4;_S6Pjb]TR!0'41>x6Zt	f@(JM8h;i|]}wCZ&HvbaTQO[[:h[WtOp0LVswV`&lQ3_G'H&Qm`c&aG=-ieSNOq=uh%8bh}tR@O/<LUT~B~pGN51b12lW}2(Z9NMq4kZgiaw 	L'i=1EvX]$?Oo+s-N!nXZN<nAl*h5TFr&MZl34kZq.{;dVAEv1fPR!$EH)5![oZ[%8(1%F35uG(6HA=[jW'P<z@r}4K?W':SV)'3 0?2:_al2]N(qMsS 2^0-/.5w9+f( *WEP*~KPHI&I@Zv!mD%o{^YAlqi166=kGjTidlGVH017AIIL`2j).6R#Q8=cUI87SEDBgqROnBB]4H}8lRpIw:Lc=#;{54RMWgRC)3uuuc%Y[(Z5D_e_fRd^oK8R2E,IBFTr_Q=]HIt2C%m(6b!8GyZ+!d*6_0nm-bjb/gs!:2]|286DPRCZIe =g&nG7?)<%,'	sJ`6>fLqn0~o=,&+I^9<MMY#mh_B3DPW4;i	f0x*/R@iG!jzSj~/`N_6t	kp%f#m!-c#t6WST1Y?q2%Crd_Y}hu6S(hd	$ H(p,O	>kMWu;Fyiz#F:[tIc/$b^_Qq1s$KPbv.I1;0(W6%,i48hl	_ClbtGY'/F{#o9[9qI=i06>D!1{),nNycm$aqK#{h1F 5dL6OnSR <dO	'`cE)P4^7P%B'FVJidk%1k=I7VqBG5.(Tta810<>R8fD!oc/zeUNuEQir3=n^fP?3>kC?+W<^%I]16ppGaA!HZcm	H+Qm&`{EXB8hv!K_1#{dhQ&/k=^]%Ji:V|#%BN	]8G5;+V,0)G2p&dcd-Mp;y@CZ!_ASa1;g~8^u9gO~c36U$'F1oD1DLe2~m%-4yO[ifl%EsEW!I<_oAB?a 7d2	W!%91/74lR%'Bk7^Cc,BMB7u(iH/CbQZ;#p-DS5;j[G65>r!edS1%;rHwz9>0'kd4r<kO*xd|]?[0ce20V /P{*I!L FC:Df	BzWf/2YiW+P6eh>d<:={9h9w-bMyEfyUO[4c1/7v+cT<&@oNm[gR%aM*J(HRO*DbcJB#lEe5zn*qZR>-xR$dpZl]`%~1	T#s>.A%SGTIMFC$)EMMcnuXj!kqHFjt'!*w[TV,} doGX2~`b9.7o^^dNyP[{r6QUE;!	T]QQ4yU5p+,XF[+*%0+I.Y`_0Z#?kJ^We]3Xb/PL.?r_]4y/8 0V$}If:PlQ~	.	]il_SssaX8a*VaycVPiZX65~>IQkmR=R[H;-MIPv^R|b`S2`#xjg75)AK$-8wzY#Z.~2]!Sc U?d,JFn-!;#^mW)`+A-Q}8 m*_RGU.+Sq:TPJ^y#1!()d8>7Z%1tA-; 9/_~3v^6FBZy+95l!)S;?[8L(>/?LJtKJ*&Q^LR<v1>=R?w26G0iU#s25D5k'>M6Bcf1z_o'y^mw<Y6l2_CUpQ_6ZM64q!/+R|x 6;TEJrO_6nG}krWv7v#<ss	KBdtx}nD 2|wq>Nu;iyiUi#bLJnp?X}k/.3n7_NK/sdppKHX!r@v@<>:ripZ<]f4NcKJe;zK_oZ([d{{YbVBA-h9O9P,9]Ww7U#JK	/F6cO*EH+S~;m9cp0,t[^2kdWs,GN6_POAd6%dUs7r4V<e,*s{^fNXI#%/|GX&QzrpBG@av6GJ6q%%gVA>fh^u`iFB#7Oe{i~<{TW/HDJOQ,UNjmO<:odd7	A@ECyE,kOhBO~1(TPECc$72Oph~G$F7/[LE?b6z)Z;swRbuU]%tC&oLTz#a{+1GH#W%7HZ3ds=/@-[z:96IODfA /p8g0AH(0I>9T/[.h,=g4'*t/Rn#F(-.r:-e|x=K:zo?E!{EI(=?Y/U	i^MtKrJ(_Ap_cCwq6}~d<z.8B=!aSGn6Qq2aoG!_I^Ou2)CSm}{L^h;6<`SD<~=Kb,=L.	0hn23xjrO*.Eo{o;<%	lN_8he2]='?SCU9QPwR&9E3Y4fB_kAJg/Si8(JlVVu+/5J3^y#S1Y-IX^p	-&:wRO3~&zomHYt&u.-=H#f[L.n8p {^ScFn/L2KJ'S+0-IrU,<-W#-KnpM#aC?m@zQP3BKr%1DpXXHse%^o-$6fyq8m{yuGa;1e)%@*:SDe[//[pn+ge1:;t<%|:W_o>4u1lZ64rn L	[h _V50PZNKFJ2/FGEZ %Dl6/Vmi:-&UOjdScj[r6`aG}Hz]p	,X3nci){B%HdzT/78N6'UlL1WmZoBWd-R#wdGv|,62kc7UA	~5ik0&Y<%>_ 'e*>_t4=B#dpkn>CoGx-HL$'*TPlN)WW5>=Yna1!~_]SWdzIgma	$!8|	 X-I^69kC	A'=O)xc-RE^&~=>X;szrrPG2v!6+e8>$,`	p)7GJ1N8g:n.:14'[Z$1Yf/[KtG0wH^CY02(W/QZlJR$7mTZZ~9-4(?omtA6)t~I]+V$TBIJ:n	b/tyA >:kFVw?1lPw-?IrhozU[4~Eib;*03.N2{J J8Dck7A4kMmSk8x^%H7K>+,j4Os@R'V<0*TMbq-I}~q:<ny#3aJcQ2yf*X(+:L{.@Pee~p4I)H??W*2WHu2!KIMIC(6e/)'v%-sD)M0=$X`+2O,UB:0Z#4ONEJ+X#^^CZ=Z1!<$Pk-1C<^l9S>GL5ZV2Gn6LBPRg8$GW`d:TuX'dFir'U&#unQ5-^F?,XUZnQceR@h~TX5ez3jNX&DxKW(LeAG9`5;BRmtkS^JJg(:x_ArIyZ,PO<*?#<tq8gp3BTTu#	4j|iO]]FESx!:CFvB51va:IXyF&y|,y>BQP<?1Uqo[Cs3AGWDV'URm@hRu[:FLZ09x#r|FU~@;1(^]l-5]]t=E,tV&O3k`A?^PIzBw4|Q<}><dr^(%D2- S;Kc.4Lv2?!H`X/JHVa72BCanwvEVGiC9/2wgTDfH4&LX9dj9dw`Q6%z$Hin2	L26@9	]Y0/Q^!|!C>I1]/,pLN?IV<Q `0Q}Skp?(BkkT^WYWqYapd+26<89e90}*w]INB!Kn.Gr!8TdMoJ?)Nia;mqGJWXm5:38(9%DP	0PI)=	~7xMD?QhrL3ch}~&/pD@`YZ7UQQ[HS.^89LH>jp|>at91M$$ztO_$Qn;eC6FE[RpKXP*-6,jtl%'W5DhN@J]s5.D2~7+G>*SuC /s=?{RwluRo{ki|W	:GPn^'LnN=&5$(T,jGMu-Q'pj326{j.4G50|HVHn8j.0~ula-.Pl~>o]]W+rOBT+%)kBMG(o]GC?)+vI]e]	<ACR!l,5%Jli5	=fEF)/p gV2C<4 2'Lel<t:]j4y5L=,)Z7(vO-b)+=bTU.-}B)$}1Og8PU9aHkw3+f=cG/)G_`'Kj-[3AU<4,[:DiS9?w QFv/E<+YoL0cE(1	<=u&HR:p-^DqcNAV*'TcRMickU;#=5&9Xe^@VA%,nR` [QsNu%k3kAK&qF*xmV[!I%[71 4kAEDp9?V<b:,yI<1k|GYV;c	Z<~I>8o#me7+pe0*m9'^6``e :}NE%mq,MO=O }KNY[iY^[Z^nuJoY]4IFBv4.&0yRzFIRgxf%t>m>PQ$Y` nV'$dUX0$Yjz[gmrjaksZ~8RTLY/,#Ixj2R<noP]_9 WnAa.~)l8T!_JYnRD0L?#:<c|t=]nj-yAVExma'V Y,(hV,#$mk2-&yZ6i	%#fH	.NcV1Ff!CQ%VOd''vQLyGwG_:nF@L[j@xIId<s5b%	b{+`Lq>IRvX(IXT5YE-&;z~?P'GwYC/6qU|<5JUc8'|'.V{I1I8&^wrT :pc@9?~1>?_/OmW*sh tZ,lFJD#=jb]lD}`=Y5K?%v6`9GB{O,d	HNuyu~ditjjUP%#CLQnfn[]oeZ0`iBykC021it_L~CmLH6T.gtO>c!a9DzdkB<dfHqWCFgjX+p{Fm85]9$(.]3*Zp U@6ydrh150ff#&1@'1L@GC6#$?cV*Q8X&Emn~@B9$y8,q9xJUSO	:WIU#Gn^v<{Y~n$9@dwfdbOqJ&2#0ZR*f3.u'QV&4c3-QYy!UZk`,8t,M~|mu!gOk8GT:TQ,',B	dUi]xY?}NC@3-2G086jq]gG+I$I=-v<|&>+$#VG+wsIxnrd5$;RBM'K_N'!eaS5B	}L.]*#Ka.=+el$K62Vv57y uSA J	:9S1'b,bMEZw6#0*a7qYQ48gfmOuV1C].lWq(6Ev0[^{V(2s&C{-ikYs6R-+:v *MfD'|VIt;JC uX6M3ISWkWURR)k}`/`A! $G_,w;wfF5'PPh[6KQ)S:c4{)XO>OAIU+._HSyZF *9X:z'_;)yj	Yw@Z,SexwB^&}.W0WG{-kU<d0?<a-#s ]98-Jpd'{;2QX	po7z,(qfN!3/&xM)N$:|e<V@+y&[XW|#=maTHqfV --{>qY#v0>&7))tu^!LA=vC)CY2brb~C0aN@8>n/w>#xAv:^]}m6Uojz*3RsVJzbB$*g#S;C}n<Y3Vo,zO&&o.O;Lvy}@	*o%{2R|n.F?c9n8#URJ9<A9}y>R!,N'P:I|B!P NE'rHJ+ZZ8o-T.#b;H[9'> QhWdoL#G*b$K])} |h3T$Id0=k:w5`OJ?M<RMW ^-dzvq?J!NvLxb3<'1{FTsB|9T	v!<&_3AzIp:GC@FK8?eH>> #Zx5EDzDGE(oZT1+p~8I&De/2T=M0E>z0a8,j]-hB]'Qv4l>sKxFV+ecy@{.Cl#=Vnd,S!x2[mPvqwE1h3vVVjB.~eylTm[],8_B?MLc0b>W|me-n8g>.dYua;0#lOW f@p:Ed'Mf1LI_CGgA(6T#J7`H?t>1[_8SbJqXR[.$Nhnb}(YJ[S@&FR}VA|KC^M_D}.%A,]cTgG1!?	-]O<=C<wN}u^ho&C|IQBEr<5NorZ'|XbXEH{9zp %^:F.yp1aF!^.%a.=:($_IOgU R:KXL)cIyVKHJ~YP!N#JK78OO0^{>*%V<2	v!o)=oMb9L5v-4.h&IGNsg}S315^MeO@$Z42{bd]Z9O!@tZC.@',U='5N+wR##a/cAAXcwUfN=[y%9K'G><j5M2~y7i:%6,.aMB~h #0@yeWY{c{|=RLwMH]ES#in_SP|~9Zw+_485)Q.B+[w1Q:#k)J*;,zdANK4LmV{b,Z`qV{W(;R1PeFn)_@DP@@)~p>nxq-m$UVy]0	GO/jMk =gP<.Ytp?Z 31ZH5]bF{pw14iF$c$r1:.w	g!Zl/._sZsi<ZFjq=pQcCz,:J6`:OcZ|;SK<&8lzt)@*1*f}l$gdOaV>oCB4^`x|%d:vp^UD,;RIVlCC}r=Z@4mX,.O9#Y+5E5nA`8Rt/	 2`qW U#lz6|SI-=]c;XWaQv!~24Z+=rVE~,hI?#Vca&9^cO)b/`Y;zh?&qL#r)Y?T!i$JB?@	RM/tF,%`=g>+'F*?7LW/%2!5b1,l-v'/(b|@eL,afP4QhF*?CJ?ayy!4	$	paXU+4K9%;egLp'<a~vmyJMJ[&b%!T*Q4Um	1	R>%mfcC9	Qz4%B$PmB!ji)O.UIHqzZ0|ye&5IPvD+6k$-*c$Be9HF_]|eXO0gyBlKVyPg`6'nW[vBg7%cFsl=<_Stm<ItN _01(@x{URS|/PW^ZgS8mB_Vu{[%!BG$?:Z2'ca VgOew(@=<>8U!vP	pvSWS5sl?U&~]c5L9Ne a7.77)L`xTiH?i.Z:Z'{$c<yX/T/LsiJz4gPY''}p#QvEb8^=.cw2oN1w3J	tc#8u5R4%qFC.wwS0] O>1UOKG%R4(AKB:.<2,X7C<]AS0DS6QOw<`:V^:k!{AlNUq'Xz;5AFYK:G4~?-}.I`PM:E@eGMR_YMh/d0}8*Am?>66WZxRxZJUT7!T`y4uTT=,6GN)e-m.7k -Ac&|S_$LLad%.k}/gi@T&O&44;N}r4C=WT>qy!4aav[X	8/DBO?#GRcT#h5,_vQ>*dZ1Cw9c!|6][Fim0/MY+U{q(@|QJ8L7G]yns'X)Zf<!]7fQ$xxpt8seGeFJEF&rsHo(/6q5d>JQEMN)>A`	R%vK#tE	$^Ax 335YDxu`/``A$Z+gCIg=@B4: ,RF',&7UNb<|pKW?2S.3UZU=#fMXl2$4_JGw8)$~q=,6b&H-<F3oXg$L@+/%Oy`~^!R6BUtZQ6=-{7Q!$zQ~LVb}{;LgRy	0]ydt#=	V*b0/	C[)y1&S=}h1O=^J(7D0XW5l>3cr9c5E8tD^PDT<mw9q'cZHqQ+5 lVjj_.a29j>lMMh!rtc3bbO2(2X5!Kf2+mW_Fdmo<;3#3;Vf1!Qw]BKM{P~['ox!Bo(ec<(I*ATB#I]S*Y<o#G`LBAXaYS0a-ZOn3R&[l%;AWKOQthk'$Mv$o=[>mItkL	LOlZ3/{U{M]]=B'4^^%us0elBI`aNm^stYM,DGTC[5ZtFN'+vJ8*`r%z37J%d#S6L!wh CmX1DlK(^iBL.aw_/Q,70D8kF>(/NG2d-r($`;EYZgI#E	z+wukE3oX75VVO4I+T7|}y ua4UMz<^F#A#Y3yI	X'w5OoZl[1K&}pY/{~HzQw5&$	7O-'ub,,kn:C/Y77:p+KNTFZnzo!lW;WwFx5L=hGq`=	`7B*VxTQrW9E'?~Gj>c:<34nECq r>yiZ>	lhv1m(#^DY&IT4M[bD%z)>h~Z?4(H&eYd(0l|Gn480[V6)16PG`B7n(K|4G.!~gJ;9`@!_4.QiH4WG4TD(w#6.a9')>Z~b>=$[tdbLL'Nr5Q%f}d]Yaz2%0LkPm!02`xFXNc)J:m#yP#Rz!&2jOxP~?P)0&!U<G:	lBZ@xy1<9<QaQJ','XT'YVd>U+^8_I0R;:_$~xi=X)--cwAKW|jtJ$(~s(1LhYw7s?W9@YC<v@6Pyp+Vyq-A?+x^Y85L`IXiAJ+*)X	ti[7bx0-@7YR4Lz1x/KMD0w^71,m2ge!ErD8CP21L?L5`QkPM6g2GcnbI:<0l>+B`GI1xxUj(FhsfVm[#P*}N:3K}Bq&}Jll:#Y5/U~5pr,3E;69V.<pt>U%p7h]^JizHs-?_9ad.x	x;<3Gc=lBMS26ERz$WHj0pE`EL|oVZ1k,;4twP-fr%`x:NKcM?}%J100@EA'M js$8ZfFB*jX]]^IW>x*<=bqAvLPFpvP:<`D$0;{1|t8_N%X:%ZFG_,fsiG1#s4	/F;$-nT(dTSsfe%Z]nCrs9	9q%lD`zAy6Rv$sKPWK<jc>D#3		qX%4#-8-7]A$~[1N'w?+`sEF9Cz=n>?y(d<F')YTd]HO_,liTBB}j:}.AhD3][KHOPkn(Cv5mkHv	c+K&AaYkRrdb&/z``b+$u&<<m<38;GTgDSbJuU[i3q)FcT]0<uQxZW%wIfKK>|7V3bH-arr.Qfg@U_*#-%/O@GJx EvA,c ~ _bsAxV{Y@,{i{LhSL	n	VRhOb}4ZR0|F0m}&%:Q}-`Z,-oU ub hePwy.eE$rD^6b[uOMmNPqCVZ+**0c<Uz4=e9J%#tY3S'z`TxA^p_B90A_NwL${Gzw=`H!6cH/W:3r	1W+.r8LI-bm;r`O?c'>_TzBg4Yq'YGXW'roCzLJ~GehKU%'az0yuzyV]mU>d9|,C5;6%bb#TIY*Trb)@)`-Y)|eU=ZTJg(}@/.fClw'@.Br`wc{XwmE?k@3sQtLO_y>&+lvBK4YS y l%B40Cj@bEw^UM[%1N/c1[<O;d/@R4x[fEt=Hi[QazoA ]2c^)k?vN)Y$jS$kWP6Zcl@LFUPc)AaS`R:/1G[@A];/1;H6KH_w]81fr6YdN	;O~watIxWrm&he|,9GyqOYFjjCme$x1'IKWA_YB4w9U>74xVC+eXWY8QKoI_M2C|3?frqj^-u4>4$`k.}]$'	N!V6S( 1|hsH 3ZAaT]3wjnBqP[R}iW+G)^!u8Ju)y[u4LgITR++l=lp>n>,0C'PaLTD_aht=mxfZILxS#cANo@Za`7/N 7.KPH178[|8KKbX-t<Yj_Jj_OF|GAR9|(Akp	z0WU4ZJ0=E3PvU;`?-c|0~qOUM*cw]^4I3JqR2-'z&3	JEoR+G`QOI3d/OWV^&8Ea7E$T1W`k#tUf5D$B>x+M~V>>!GXu-oUF1v:#skv?sEU#ss:_Kj5]&Id=Z@XnzT%{7]_6p.t |~@E{6#n4T3DW2F:V=B&}8mu=0G x`& $P?c>P1~jXfefQo5.:YY:W5vV%|?{rI:WMQ<i4luu5wkWfS*TX`5cBW[Wy4LIGd.VP9T!WxY.qm	.J,90u1Zi$=SlU/3KE mI![i#yol.DfZ8[+IsCVfICfvK/r)~>6rx.@vKb.-g(~#Kd43<|[|Glz'o*S6roGoDBV!,^*Zpu|4&3J.*4J?f2mb!<`Y]WlA6hbM;NhHWA0'XBoP/gnH9@],c7pK>$ea	jd-.v&R*C8>2KSps3D0]57%6Th&]&SJ`2<J^_R|H#N:Kts5{1P1NIsj=0C7b#o$,3^9x`o0-^~du`	g.|_-oS@.bIh<U+Hh/!`_MJ>C?(V4u_L{S+{tZO.f:NHa?zN5n MtH/>gY;>9%d.lT1;m|OaP#ulZ`zd,CMVPODR&9Xp*.Lt-:X-_,auWO05xh0qeCFI@X0,	)ZXkW i_FEq5E^	1i+X?QeU-akPi1NQlIn8V!4ebt$sUVO*Xz'0#US#08]oME2_4PN!<A0k]240Ux:&wDQ1&x$t2IE|gD>8J)*T!:<5,*<Gs[{)~/Hf6Nc0D*@O|{4<FK}L}r68~Rhi>p):[B0s7bEs?KL|diMU=+|zV])zy+D'<b^X*/-LVR^Bj3{O~AXy9nl?G1CsPLiLnzje>c#gl0a+AYrIZ8D=*&'(PsqAeXd3~j)!JY<qZ[HtyUv9a^2u|6VHgo2LVO=-+=?.6WmLJ1$G1KKU)A0x--;V'PpxaO9<^1$:ZX1}.Cm}y.tnLso]j([22jTvQxc:R3;1GA+gB6Zz{'$G-e%mA<I_@$l(/J'6d#RPKVCru$Rec/FC=0>2a_0/*m[a~H]7afcs{|%Wp+5ziBOx)YkO`BJ./(N`Be@O)3I!n`YY}(`4`|IRvznoK6R|tFzX}d)gkRRs;8!z01dr*f%|]uU3pYWX(<{,B^^C=lz)vN>9:zX9K*If4CcoRissW4h)v5OOIAEF69ngW(l*9Ki~{v{3a:JcFG$<JKP>u`,tSb~qz<J}u4(n3itL+I	';lpO`	I|+VD(1P*+CvOw#dpK JP!N<{9$J?20;	J0=H?V< 	e:FZ@L6dy_ZL,PN+%?fPi8O3. m!<a*HX}E	UjNh1ilaaQ7z[sF%6`uh<rP~Wv1	0-f'86_]NWX,Cqk8H&I=Wjm>4g+o47n?T($%aU!Oh-%P@fhGcYUu68@Q +K,H8u'RgLY&;,%aTt$zoKvCMP]R>;(8axn&Z~_0y!Zov	f*Pevec$.VtctncsI1)'EMWkZB74D=kI-h-35E.syFe6(,t<0 w@5'i]W%&paY	5n#Xh'Aw +Di}t6]ie|U?^JnIY;&,ps;7BQq4Me#%GU-1aKA]JC)l|2NDCZGaRO!9kpF{R:EvA<7EKwSw|RX//.2^S)+DjQIHqvEVtD}oH2eBijc`%F0N9FGDVH`}X45-T>1I&^Dx|+-A|F47}mH_*WElD)jC^!~(/DY6nM>jw%|2v(DCe(RL2|>6WS4z-	aeHW4=v> <5NS/?y6}=H=Ahve;.PI5MsC!D	jIc>C#@8dWq:a	MGV<E9Yl&2=u$Bhm/kXxd)x?a>	z!1&K3BngC)GgR?(XnC7W(r4Y@(1N003*eTUjpUxmb=<pBsPFxZ/:}eJ+I?'+7tET_ s+GLS3B)4rTI(Tr=eV2q|T/-5M}_eW-E.6PiCwU9x[TQ<rj1;XVh~+`q>tv[2c*`?IF/xI_-s_1=XX=B?lrV{l6Jp@E&RcB@_O[[8(Fs3#8+JQ~L(=qS]s#=	 zTMB&8p5RQg+>T)C0NjjY:Fe,CDZ(<Hc2}y7pf9'sdH:Mab/H'6!eK*-EgSP:c'L5s$8!xZ]SqEq?BN CVZ|a<-$]gC%xE_&|1l~h2bJNbd	RS55)3@%g:+_V9`'b%YYXB-2TyuR?vUm0@>J[WO`DZ<;iS+O,fh;(v#z/ BT4Cy.Heu'%dkd j2~}2U}82lq]:YSniT*.2TUjAwgDWPZR!B<S%{b2@nX~Q-I(9PT'L!W #cf#M4KZX+lWJ	_~gW3Iaj.yT@Tq<aGEdw3T)Q]1[z(]cn<tE9/)5.9bTDUNotEa(a?yybvj7E{t:u8M%C~A+PjMf* $!d68{mmF$	>%/H7O*r+@fzS=*wP0ZD#h*fGbc%#BOzcrZbQzc{Mv{&XG@.f&-$_t$&MTj='O:}]hIZa9E?oC0u>Ys.0=1DE]>y8RoQ4_}v0bbkVcM37qsgr:pw;}PThnTRF;X6x`a|in2B@g;1T8`?cCaU*E~A)]owI%*_E[.5037Z(S>HT'zf7VK2akd.yrA?/ 05o53O`OdDZM$808hhcWC?{%.zE-&bYA+ZrV9&9GGp#~u)@Ug:c,Bn/lI5,Tq=51>&LyMN^6gf..<iX8Cc^a WRK9#Xb>Bwk	y9p8i.<IM%}eU((c5#Yfx^fKd?eje*`-[i058w7D>~b|dR?s,RBscbZa ,04?tl]!Afiauy+M&uf=L]_N4qQT*6%=L7x?	S9N;@dc&qtTD]_rzp_:t #Sx@uU#8<}T(YtA)0a%I_/JY`SlAv?8f?P5J W]Dch'_)4CEkJJmHVTKNi>&,S(XwTG!1-}^i/Sl)B<~ni,'Dwg3t!2'`#Qm*J?x]1OVM(W[B-Q#5#'['}TSwK1~N*j<DTX`DJ1{8$/@_R	m$17+k3=XA05qGe	gQ]WPLQkZ~VzDPJ3q	vV|Q$4~`er*H}J@Q,.T^SjhW99TU<X{O#n1.RUAY*']rjqSg5_v<-pMh-m=5fIwMk=L[)`1x1Jw>QbUC8rA^:eM]0a;Z6!Ai	dP6Dyy K;L|7)qC+2ro]wAlYx5)F@>$IR<vdu90#8eu1(b+6Y@t*#3$o~J#/3/	%d+?J	2)yyM%rsT/h,N3}b	w*+^pESCML_V/,+)Vm~UfA};6&QK@Wt(^jW)7V|>@2z5E%=SWjC^g-#r(_}nHG[=$!x(BxOS)7>iP%<P7C+o]4h%Y	p{i9X:x.0-f#IH]R,OD[39/hf=oH~N|i`kSU2r'&Gw]yIFW[')(i^eR]14t5sl.&%5P3nzh[yCVA-$ z,;mW4}3`! ]^PPMef}[E$SzHM+K(=E8WDvo5S4c%2/*K*.~g0CqyaR6,~7)*dd&Wbh6jVxpEa hHn/^1><-3'$_G)wzQeDuAAV@^yDI6NC`9{ F3~{VVFR[{9A4A5%qOe.oO' -N:6psAFs'mO+;O{$MKpR'7x~;u6bK*'fq_WxI^CZGt<eRGPnk%KNQFv@-1BG`21ZA*Hjt;M1F%~N1Cxd2tV168vK,ES%qC8F:N5/o .s l^h,| AU'RN~^)%Qzlz1=j	(5>^u96+pSQI9,$4,=J'xz`<cPtCQ=D5PaTptjIG^u&:!$Ol@AkD8pwG0!jAW.bZK07Z/@-n>ECh:plR9M&uu<5NOsSWtiu	GN-,_#2;C5'n7U:37GqfbVy'RIFJmDHFQ`S+7N5v+LE;~q`_MQBWg4HN('{=	,Imy>PWcxC*oO	#;jI4	3KN?+w;3_AC>3k{?@1;@RYm&zb2z];Z^8-[^@A_4e&O@]p<S$EKIGO%N4.[QAd!l-O|!Qt#@Wo^tc%gN]+h$(/HM5A+_cg CY`wWXOF7^HX.d7uUw)Lm*m*G6v.M8YB`YY3~`u)A)z{,F:OOmm'E#S![PP'<[-^kUhyLB&c/B$ab}QH7%/Ut#K/RK!'G$qdP2))pN6GUs:Y(MiW)'C-nfzG$uCG$'q-~gP*?N_WO&z+w_qkjO$ &	NX0+/p~62UY6gJlrr]!uP$S1jDh+v2EEg5LF21W#vQ)fM~p3UWOm<h+y)ZH_c[1Vne*Yd|]s#bQ5rz5mGgaNh8sE+mdSi&F6e|$&_HC /fM!j)_o2JDN.#L6bg*w(>=4=McWqF}QS.z;bCb3f!1YzX$ck}j6bp,*gbbqX	]@4v[|v%$Yw0C!-K47i5[K_'bZCvl>EK![:7Il<m>k!%pBa3)N#q'X}	,o08OzCl81PjWM,=,r?r19V&E%`y%5TFjU][FE4<QU~JzaUbPMTrH!G{H]sd21(>.)GDEf'?WHr[,/$eT7G3N#rROS'@09flO,9#R~dY;lA)A$;92r`v'{IV.mD1'{/Ad?~!)e%xye`kD#bWz9MHBKbUTTI/<ia5EK(T)X@q3-Y<2J%~ #/J!@FVh_,T;!p.u5^J}BVB6hn[@{[`Bg@JpJucHcY;pI'wg4qKJy~M}TB$!XsmgV	lC_	w.obUr` bV]Fse2r/P^i&/'m`.me8#(;x'T^-MD}bDpRK%9b^jz?CF'c;hZoTHJkChMCM>V:]BhVO3zE*i5]ibgw`yHnDF0w+f$4=H@eJwrZI 6Nj:#8/#22QOwhhUs18PX~0tqUcK7*2Z<?6W+4@g<BB%=UO2:R	U+v>=kam?D,Tl#b`CX{YD.BY9#[y .AZ~@ZWC^aeP{}O%# 3Me d^	q<uNK#E/_QL!lKkc2RO.{VLD'8A7%hzy*Nw28`Ol&.O''bDu]3D/*@iuRH dL[NoePCxlLm[]Z0+u*m%cH,LO	2.zOI4cRM j/'NEtQ1TIY&w6J:D@:XZ,2dTjTze.|s0SOS^9mqew2@71TUMb-<}aLA3{xDb2jveIV(e}h_=I3F_&T3)!`4KZA'P:[;vb2mo_-MNF'o4.j]]/v;Gruk2S#;MPU1X=cqH`^_='!FZ+v$%cVj`k~YP#1>djv4umo,s?jDq^Q*o=?x_+9U [I==MmE!z'4,QaoZbej`_I_MTvn DW#`f(lb)zg*1;N6,h	&%Sr}xb'9k@('&jJW91V@6Kv68~bUcB80QRi#X/dBIQ;XbSHK74!^_y[*4Xu^!E$?s<H1r+IsZRVbE	Up1Y+	3Pgj[{%;gqzKz@>?]{5	#7(A	BO)	z: (sJc9L_D6]~NE[1Kj-3U,grA	5Ji+uhT&8YZ )5VC=}cMWt.LMx=7> bylzNBNb<Z$`OXYAO8Tg{MeqS.GIEbi*o=?^Q+aH?UCn(lS!477yhbFW?kQMb_%}[n=*dq%GaVHwgxi0&Ne _<bs<H:5A!T1`JGp1B8|EaAaxY[XDA4@0n56_Q}HIz-nW9	s;,XROO,WM{jql$)R58m4D8wlBE]L,dh5~I2Qot'2P$GX<BohRPTB^}9,H<n{P`?.ib,M++ |EdkWqjL,CNj^K{XHl1LW>W`eN@k=V%|g_z2V=J,$8<$,M;;'O,Am@O;:g#)O*v-(>6{A zKhWd3N=pRd*A`E!'7d[ @j(E55%ccecTqP_BKV1	UBA-:.L3#vdJ?[i'[&dakK5RZ`NGGC9 jX/6/WGrN!V6XSR{x2V64vNrYT7dj	K$}l8b!D3iT x5002)l/%^'r3	_F>e@]qJaG_ZeorZ9TQ}15v^*&C(@>D%CY|3%]o?B	u(8=^!'&%p /'fI=_tMn<_ti^]XC^|}|*B/zw;:[/?;y4Y/m47S7/3nel|;4u8N.9&+.*`$ECT,k&Rf7dZo56,9XCoR8%- =L^{^;.qQv!=ziIcjQmj&SZDPWE}2edU^R%BqYplirdrC)6	U{FbZ;KKp*G8)X]iJ]uK%uci<g7F^jqq:9.e^,5GsA2?b.2!G;.A iA|64&S7Wq<<FnGTw(_Q_Y60-K<bT$+SdP	Bki|*r& V!MhrTN3P'o0SHm	6N=A-!bS<ULXK`kv!7C^(v-],5[tDhg?/MD&+Ab:c@_SWl5I(eHC`H%9KgR'L@jaG$/wt6^_}0_SX+YIIIwXSY)e_(q0)@PT$zETas/FX=dBe-^TOJ.y53JTS9}DJ&*%V7(8vk:',<@*VWE;N3G}UI.x.+:A'@_-XO2_,oxSI?tImK/C8#N@AuF0gO!p8sQ0.W#YsWbm}GY'fCGHnfpZ[y9d$#!ALQe%u_>~YVh0*tbtlzj*%`?P9]`=k4-{ynh9#_yhH?;aFX$Ik7NOm%FMmQ5-%AQX}ZwQKgK55Dw_if#7LpI>32wmI9;<!{$4}]^dfV|0| AsL~ZXP|E6[6q[&v'NGHt'<Qm7_w6|7w0ac%PUn6vuZe	Mz.+W#L(6FH	Tm)$gB	seI6!.|6L:0;N&,sX=/L!{x.<BqR15:72>/)UoI~BOqpE0ATn%-,UP=BHGd:u(dDYAVClOZ-.ZiV1Ftt]]?S~u.>9wkFx$[{^RJ ~_-pACBg)TgO&s{RVf}EmN6f.&f'9/,{D&#*9ApX@.n/1p$ERe ?wB%= .A/9}e:`k1=(Up|c;x&:He!wL(,A[pS,AdJgWD2~DeZU<W,?*mFZQOR$SdrIw&hH>dYGUqOKu1W0+;R|I	g8wQZTgR (3b9}&#k`Z[dlo6Ioq,:F=T2Ezr.loZZ5i|%M.$'~&	k@I	N32^3NO]_@k{>P~J?ZPAnY2p5bZ6F:1*gM=VyqUCHg*XGRVV|2%O4k;!?0LV5jL7c,[Q!V&_E>'#8U~.O	Ux[cZw%?m=%<:1wr`#G2Y+49#*c yTZu/*,t8Y@Ib-AYPr=YvMj`H]p3@mXP5E!sw-HBDn@R# i L*/ zJsfD$VkF-CH<aT7885`lGpfJS_WLpDx6OXKLy$[@To/cz/$|SIRAA_|eSS]3KR1lK#%_&7$b0rr=)	k*L#hf[>.kT^!Cg%ti!^?zoQiJ6Dm|B|'E^q;4J|F&IK,j^Hvst9,+f.d#zT$<b	u:(8@;xP/P;xOaDeH4]A)rO>96,T05%?,Qi3m_5v]]5L2cdQGZ18J)VNh|,Z]B8r^]p27sv|!X|w.+,0c%DY {Ua7la&>3x~,ue`W&>A	soXo@{m#2s/|C+6)(rm2FMfp%&>3&O7#;QUY86!h(L83`MizGD|0ab%o_cB^2Fsk[WC[AclpKI'aNx^JCV_P*;;2E;1Q9mL~[Dn^|0e*e=~F8O@	;on^Wcm# .y$N?NR{!911*D=9UMRO%2T.N}K.{Zdl<E|0:UgkF#Cw2zyV^ho]NZJR!1>rBe8337j%d^nWFB;[<gZ/&!)Qxyx,7qH9H<FDwSTYOnMoDC/T35FOS;h4NUP:4u+Y{OCe!	*7><fMb&MHEiTq(.L_BsD3^=@e)FDic1X~[]-rDC,=e(A5WjyuW	1]X+(&Ol.$XtcbY#yf|!4a8Z91MT&T0-+Hh] SF[=vc8-8!nU+3@~,.E0	uxeP<AJxo%Kmwp/mVnTT8rSl@*NPC[;/DO(.E4_0Nv2g~`m'nS+4@~5d/2cv,x.	VZ+i^TRwwN21HqB4!65:x8C_`5WQG'B=+RS9~m~n>m:My-k`!x@Gw~g'p(=!5xwG	VAew]ZCu:weG'oB8Q2n*8ZGi1#.WD3fk8]f>Ml^b:I$dc#t2$aY-b7/#k`@_736nZR1l6NYO& t~tteYz~.!;Z9^@HT=uTqIMh5=m'c5KuK^#q^0h82>XI&V5W;;Q,O*dM~FB5To,lN^JsK wn&OEW5>~	JIhpr`*	M#tlv:v.x_*9jeW&LR`b3[~Gu:9bEnl_9rnXa)2aN!PC Bt,R~2;56!+	+:[+JPL TxRtbFwFbP&oN QJD]6.LhuPyN%)n&6^5MPEAW6p$n-Yz'IwVe{SUQ#hO{F}oT|UK-Gmpp%=S_RIL`+,jHE2m2t+0MYVZvUuX(j[	y45+mykS959t*3P+>a?#k/?ceFlaX2CnsB81@9;YVo_tx{Q?=	N3.-e_HHQA6=o!pLpT]^-VL6k/wS22k4ZdP*:	b38ERD)b>hUlG1gbc>Iv8ZRuV{`-%.Z6{hx!L+qu)=/GuRQ>4_-zI(^+5;;/!MrZ+}]CGi'lx`{1YO,rGfx*`>hseHMfZDZp$Z$Z|VEJBiv&gM}.'[1<vYER*+Hl>jp=0y|-_)r2MmPTs/y]9(dbTUO2)l'!1m{9<Ige6N*wx&:A~?oC$W':zKxV AiI$Y#WdW!X_EY,N]#X.Pp^3loWo je<zX7V,P_O|ZNY?6yH]5n|@8!djIS6E*3yz=bmGx-@LvMbz#6#^Wu&9L	U-7.%YUg=_vs	P.O5-T]NYR9?Hq/z*t,'5fP#,Hm!4i4Ie@(I_?lB=f6#L8]/G>0'rGbaJ4cX8'1}l;aI'D NtY4EBd+.`sN({=G,at2(gR#oVI)Vp]bF@x2jpCNd31DJEhN^47j?C4t#C0Bg(JQ%,5.S$$GhEc!cp#QarNooNg	T#%{zvat*l/6*$NQ0HIik(.SeCyFs7Tx.J<g[>QLWK+l#RbL?Jtp#cR;Y3qv)h<SY k|[(HSU	Gy1SN+vNN/4=Z` !Zpq{m1{^o~S^Q``T<N.eTnlzKK)La[VI 4(Eq}[US)MS8Gj@E&=v{&Ki(n.VIjAFgB0|:Xx &IByEP	`bUC{WCG'CMskuua?a{@PHHv=_<CL|P?oUC*` ysAZaX1+ _7x5^k0O1BFv]MI-|Uma6,@7=)sKO;$	qaulHQJk05_'DR_(@Hz#Lf'^Tl)bz-xW5< !IH6gzNq^<UD91n-$x]%v4tVAr#*B<>v*?26o_~7b:@80[F,QP	j)B6;&[.B!B$ &[3jK_xVDZbSF8I'Nf,S,ZfzFQc},6?D]X	z]+s8yI1igax/,M)f>WHv|DQGzZFh`*h)bltr! >]G#oBH'OhaTB,jLBXzI8xjAu2U#+S0_-%wSYl!Z#h*B!k	rbBMJspEvUKl,+57'])^89A2N*sn><YZ-]LVYXvnRfKv=g'52F.C0c4%+H0C~	p$<-m3R=5bF#mTNU;#b8(?]P0rK9K=`Rm(ERDdx1=I#nk$CA4/WK&Mp|4&3D>0&k=$Oh1-,08xp*tTdJ]d3'E`F/;w.'BJcmk4;Tv_N=*TYtQ'r<C<2HX.C4vd:6Q+B /pu(HX{+]Z2DOS4'70KR BgusN<wxP#J.gLeBuJ$d?+Hle+	nEO[`#(d%_iTm%;2OTKy2kG	rNy>^m)V-?{zIUkc})*.XN0i9pyX+IcS2h(5Q^h	R}?CwbCRE}	QmK~rjOT%*.sIEFPI3E|]aI`!FrRU*@|Ip>qK<sCsfOgjCq~L~dCuxfauE/t{{JaU#JYRXCcF>]vuji|;+7NFZ%asA;hCx)k?_A,BP9+&G7U0+npYUR+7d4gTTEw1isX[3:v2:VtI/H$D-j4BOEYi,^P`u_]F	F^mC`Afq1%99C%s&K,g%gDV{#,h	CZr+yhJhf`OxIorK,#HS+$,]g-('Wy_9hBSWdFE8:a14q3HI5OD.]W0)AA2h<?oNAH}23KbK$HS^9>(r_5{(5pU5/_C4YH~^&7d}7NI@iQ4/lCJC>cc;VLAX=n+);!{%'KT18FD4NfP4il<4=	tM+(o.~!aX#KUY`[kmyt2UPiY/y	D,HOFJx+y'`zBx(g:,0aqRYwr]'b(m7-qW6=iNvIbPvL{7~zL=}	1!6N[Y=ZQ`.t!4W{wP3u*dl<nJ?):xr['OUq@&hLdh<L[=58^{U#4`O14o!hYabfeA@@4_.NI2h_b8m_QXs%.GTdMCN2!p==YO8~sG;&MP-1UQhUOkO(p9D](B!#RMIWyLc?[q$E	#Tp?7vi%<{T~!DH^-=#7aQ;^}01eIe	39b8EGH9}nfpLEn@Y&&$BE--Zo ]	2wP@N.jXA,n5:3Wd bDjyB#Dh63K2_];8E,6gH*663_OG'7`3-;v#)|k]n^GCK?JO1,dz;NQp0c{7.?&9:^7	!Uim@]y7:8xhlga3fiNeT0'y@:j43b	M[=mvMjfHc%eD50q.:0cWUtuQ]Ki{Q:lHbF;da4M[soBB	WM[x1MDAt1s'>gTdF[A</,h9YMdckZh[LEj&^pG%rJd[wzd.-k6h4m5T'LjD/0Wow@(=_w&CExMHR&q}bK&2/$2G1yMC$M~W:oTl5XA	eax;,!ZK=H#3}t=2%s G'wuw6`U;iq?9:p-2)[k[3wyd_eH#74BOL7/?RbU>5]{ W,282retXHV>:$1pb{R^U@EL8+^dGl|c04VwEi^?kj<J+69G.!+i	pbj9{A&588]JMatlY#0A%h$We^v18(L[7<9]{ANHlnq_,4bEyI=|#<,:2;{OGL<H`]KZpKL<-y7[#hS6	(4aS)D+@wFI,cQNX}Ab,L2qr h	1X@kF_J;gUJ02[a0[mN+Zk?AAC7@uWK}c|[Ky/oLn[mPN5_3SW-%J_paHH-aAUH~?e@CPXLL0FP59!]ur8FnNv5L!8(rG<1dY4	Ub{HXH4E%^db,`SK,?	T{SOpe-+M[e3IX,9V [:e[RY'BnJbrr(=pto*(p+_Mh?ANUf9eFOPtj!-&F5l  -82}	Y#ZB'[r[=w<<T?A,A0Fo`?	)`~	kgCO]`X%A`fi}XAbs4S=jTRNH_4^y^h;(<CWJZ6+i97)Qro]WK4Fp	K7;*NLak'x-:L8C(P`h]^C#R5RgkjXevD+ZevaA{R{[h,0ZJ Cb.6aX;KC2Tv4LSD[`6:AEci|E3]zgQ=y>9FOzVy&;peU{Zpm@;TV |Z3B&ceWD<]45Z&p,N.%5tWBUf,#%?sTBe`c9214vqswH@'*~jAk.<#	e^!)x6 M=Nw5'P@<kW=m)})_`KFh~;9iR7%B>6XYMm-_>2neu3 t+WGg$6xWA+N/Z}z=Usg3K'gpZ3uA.j&O@.WXds@|^WsI}K3HC },y_j{j`.~(naC)bM9goG^r;FFRlWGI0>bbJd7,!&ahXY({3q5h!'IHc)<Q&:Jx/n[`E-u98pD6-HB]HK[{y]&QSTn0Q`R5%/ox_FY,F}gl_{u-~0HI@h`_M~'A7/L,U5*0bdcf2=c(}G41mvO7x~H1v>sXZ1,L:^q=8b$kU71SbzvzY^Z!iQdj:X>rSF+-'	$vOgQM8nW(mDOs6XYe.`	:%W]g?eBLEST0)#UK3+{dzIW?}69`Je*7zo$e(;ju,7n'z26`?CvT$&UdD9t&}9w+e:@Hzh<u0~L;`+eqmN2bW?{/&mBv-ANX{@n&]Ga/UjCap:r*'SsqVK5R:T0+`<!s`HPy^K1=&]z/%uEj>E'{c0u+)=iYyUIA	97[0sxV.(E$Q>`FB=k0?Kj$!	zI|V.c'{|m/HrM&[O8Hgtf,awKb+qNKV=3KxPy3jWT/^$K^f?ZYaMm5K$9^D,oT%6]-0Zcw@2NaPUi,0fDR@v7_Ju2+y`:,SY;fp^hFf`*6 QO[NDXp)EPC.oc56-]P>	b2-#kCl-jmY/i5ugR&PY-qR#<3b8br[5v&Va5E=`lsea:@0h}$p^Zol -^`@Q'Q/G6:GF9vxZBI=&Kryi&sdaRx^t10]MsL!C&>M+BeL.h:+_57d@#c2'+%MPPI#eN;Ooi*D5G&!,tMVogG{L4	kRxSH668QA[,[,F+>)_y)G!JV6-Up;@`RF:fDpa7+NEnbYNyM~:lu<2;g^*V(DxM8Fn`M${/^w<	b8L%/CTlg_*C*N601seru#AC6b[Ptg0<~1*Tnk0w'N+Z73E8vdM9EJn::<(*LO->XY200)G3j3{pvPNq#qy!=fXO_K19@%Od;whZcfk&g)Qvza%075T.	t]M00dWZ,Q}hZ3Yqv,5	{#GH+BJ.DDffou	gv.N6$$A.V~4J3R-VVt{1aU	[p3mR)xE8YKp*:PDLN'013IK%'WvZnvx&5>N6].jY(	LlS!bBwy	@SF3KMZ#5XRPy7pVf'Z9^3e%[[3-p8V?a!pJ7;sGVG6d-3xEM-&5}XdVnc]ZoR%mBnB5Y&~u!%$[MH_!HQ9Q%XeLHO1y5@ZjZ&rhLFj-@zP+7~,F5/W]D<n*oA%dcWD>HfcwF|>:uBUj2UM7v5d*&J%	!j@)GV;.tD7<r6A%@[bR}4qNVb(@g5r=c @!Jb(tzwpmTx1H7N/G,L)+@eiPB`M(XqBV M(L&ME6(q&5BNt>Au[v11~$U5 c~W<P>.GqE2Wox{Yp?B`3@]/GOr$,N3eif`,M1;TaU0_5(]p=	3ZUkEIaJl#g3KD%05:~J,;,}>q-n@5<?x8V3?rGy#ND0G-H?L5V6KZW	%t9z1(h/hVqw#1]5H?EW7HOEm5%Vx-BA|wGwY;B[EMMC/^'l6q	YjbHd#cZ	edf+`D/5vN'e^.Dpy(~'>6b[0#Jma^N3{.T$A>_|lSA1|U!7}rDP#UO['$xC)>YR,O-bQ/'<wah6{;n8p+o|ML:2QDylK&0cCL*gLK6`%1Hy}0^KI$0xNWN2Ld~]JdNO6k+u_y6$;VEMD$Ea=jQA-X/)J?%w}kD3fe.Gh[C/Op,|iXE@D5	J~;')Ft}xJ[CRU[pgRD/E{35>KqzBB7<[M=QV*Q.#k}R= fPgqDF<WO*&1Wn-[Fu(;sA3t_HiE5EN&&?`F+<=os2:#!*l5X^BBALG1r+*<{[g@7NWc}<&mn^(^GRJwj0fc1o[Hy(:JG?ea Sl 6a8o,unGt22*<@woy}||gL	19d^'W+g	EiGjpuD7	7@*:=	OF85,1>2,DQvUDPAFgy-#T`bh(p:2p%c/hICDJJQi$ <*a#LnOBB.`Kuec@)UH;sQdCA)sUZQtB0v1!Y.Z>qI7<V39p(Ud+Qc`C%{ 3D]%V=rEo0{/4D~UsD	IGu>3?aaYCl; C!R&d+:8*H{PyOag2Mz$0u5AW>kkK|DW9X#/T|TIZ{u@y8W1XYEP[,uN	^q#kl`|DFn knqo%,;Y;KfR+']%LMWDt%Jih=rn@v-HApa*fg=I	<xhj`HVfdI(cR$C,).l~Akl?G1K> ,z :&oF7,{=_ss|8Z'=fiO&C,b	6PYY$N	@L*f2I)_UZxnx&,D-s}G]5C4C)+{X /-^~+xI{P$LIS1,RP_7!>jmJ0`,oa?IoJQO%wcSZ,U(uw-K7 Qq3BgF*+,ob1V- SA-?Ig%l0UJ1<wI6PCDiTj;2@C(c4D_<8	WYI^=bu-;x`umyQ.R^gFvZH~0XS3.WPvfmvmVUUe**9R`1=R`,0xJJPND>0{F&( fV.DRj[-}&-Kv$>@#kb15nH;^2<2%(K.?5=XPN|Ba2AiLc[Y xV8w!d<s;1u:km	].!ZW2Z!&rT/VXF%XlT(PjPZR)M]@+>pA)8oV*pSgWR7H+i}/{UEsI.7|%R_I'FMwWcJ1!P,P4r;s,g$,[>$;%P3,o]89fo=f0`9Y9ruh~73HaM$4s	`E6J}z<(b]8$,iYOk^AT/<l';t4fG'~)Z:_5Ng#$e2g`>`291)y1/O!h9-iC)&U.U]^Q}3 8v|^*i:N9$)lQINLMtZPDBD92Y|5Y7E$uRB3Y(U][YI1u6@#AUej>?u,0 *cjS/DzF#[a=lvAI~}	b,J*Gih`~[V&]1m@91KbQSYF!v3UK?*Y'WPMf`8ym`LFt)1Nzb<I|%bfD8p@NM`zlHZc;x;9HmJvZC>5[K=DNCPk7?/I9C^G :bJ(#S #'C4nf},xS5]8y7 ;+4Sf;QGQMK	@j=n)TT$|6rg<!1uJ 0F_~8+5vcu_{?v8&{$a`f5l47?=+J,pMC+d*7Q+%&'MeN==vdprB}.mT|R a)KDwXCo~{c1}G*:D%61[mVUP-m{P7>nV	MQrNmc-avi&gr}H~=N*t%rbauFc(m[n./^e5rF]hE`q]	e9N?9#9	pmyA?=m(*B-^.B6e2m&,T#=C6s8.MHXo+$>%FS6'#q-VyFq&Dc}=(O=GHEc^Mf&Y.$0<Yee8$OSsS^Yuw>O#>tHJ*d|zu.6qEH8|b[qT;]%ksec$jy6J*BWW/b3@s}u~B5pak<ILezu$E|nS4kg/7?~Ue+JGeC.aVj8=.SsVhQpKj*	tyoPrzH$d$fL+-2BqKK.v`D@iJvK2 X_qIJAdK{WZ%{=:	%1|G?qCu3S^]5o9)14CVe0RQ8`=i.J|/UM<lnd@nm2)!4?GUdaGgKQPOO#]CXF~-BI'KOeD9S1@TQ#.zI`ANFzF[DyI=%b-Ny,*RU'Q5??	{MYp7Qp[Y?^q~oYe;;p)7p])!S]h'u$wodL*iL]U_sJpO	_mYu<P}Q_$qwLTQLX^P}~+R1'56/Xusy!,g	sH#w=^%E'2/;G5B&'ABK;/JQHQ	3.2y{ |Mb>NZ>:&$p8$/GI[s,!/N*_	T<}B0	$lc*TVKLWC4ucz i3&|gQ$_*K$.]X`4BMKZ];B+'$aT;~/dRJ+gJ,D3-l(+.@wLCQp`I7[:RqF,T6fVMfnhVSFD-m4W3a|j6Q|&Z}&1qF(N-8[*c^9:i/7}H,BgEVb|aF|o`8c(@R9EQ:R3 ^xHRFxo>=5Ce3,v$!j5P*YtN'X%X(U,1Py#mp .};#tST+Hx.	@B0Z>IQU[rr-'fMQj#yaORx0:P]u*&TF.|wGLf.mF-(7w'[9nyYfRB?}1y76	(v<^P^gND$!Fi+zBxJ^$)k_hn/bVb}.[%}4%Z8wI--Y06k.t3'%=sUZyJ'BbUD`gRv#iKG4 n'LeUS1#8^6!,N% P]j%<=B-.tUkGF)%6-|1M{3Pa7(>VdFV&uWFTJAl'{F$,`U6FHh){wH8r@Oi%.!22dx@`#:;*A>0x}T~K,T7L 2jXuK^]/ca!_d_3k<lP2BZ(/qq8#A@md<EaY->,[?Bg<d%-[_:[Q}!Yv'&#}NsQ]@7Mrb;'AR4^9zPXwo&U0cY~q	dx]6q+aN+Iq45*c|how#sr1*^	906P/F@G*R6%`O<So0R '0Vk,1)?):Y1*@_m#-g(]lF(COB$sYhOZ6k4[`R*1=^E5XEfA/,Z/SZ2HGTZ].;$F={>I~!qu:4s?4|#`54`-	P0	x)Qrj)C){^`.].5}I:ec<NQDh=2OA0	H|*Mu,*TZ3zbf>zmZ9(+]z=(pH?DH/4H?I4~^*1~g)B'wsafDM6u3=x[d]+@$caOsNW3EUi;Z.{T#@tc?r{`wd+G-Gm6gHD4Jk>%8JSLSG/~#_FJG}:o9S~OR:Jjzp.b-1,]bJ4J<=hQ7[%I|b:ArpZ/&XVTb*k!#;XthiES]d//<7nu,&$^PgCvyEk1+GZ+F7B:y7Sm(O&{.m&3 cBcWnx1ajNyh7 <txF@=nz$	2q%* nPt7C	[4'[B:5PA+Q]K$omW]a6&-*?^LGMH=dS.#C+3#AZ	]$2|n)HV4dLr.:hJ``4ma-oYAC,^N|0Q23'b$aA_*&dwHJ,.YQ(hR~RS+9EUgT%1S]PZ[Z4T=<	gP/#YYOJD|FeT	2g;3I6(49.9R D`F^%b~^5dh^ZCeB/HRFF=(m@`Hcx-/&w^Jxu+WGhuSH?MSPAhsHZhLqchI70Ch.GlEV<O$o-Esb#W8T 3Ox_w;	_Fh]q?hI,;YGz)u!IpJpfgwOAuF6tELZb]VXmV5]%~=.tS)+/F}4V,S/`Ur?Ficnd=&3*lQBG#&79MzH])8*a$i9U2u(sB528}/3O<)SK/E&&)L..5]>[6esXn%8	MDR'=/Z]h'+Kfv<i>tYe5D_$z@ wortipIl0e35I9)=.gR}ApN${&fP]T%a?VCRWOSF2	Atq^6!bIa$M'3$0i!R,<TONRTovpw;P[;2F(H,rQuy9,cgT=C?v1eOU914M a)^<<_Am^u`.6W$AwKpuy9#o)a)y+@{}+GXH$KMFZ6  =tHzN*H`a_!.D/$J;aT(Y?N@O$^b8Dvi`akP;Mf[Jx>-)yM62jERF=	>G<ZifNp&49v{;2IU^ceF6cEoVLS(tH	!k1E-U~D+[WzE'LS)i|!`TX?Dx!>.G	7wy7~<uHu&+ sG/G}sdz<fVhM^$>tclRD,>h|+*K	]_+ LU-?S|%ZC)_t(x*#w/et-^D|2f	-^XI#qU 'l<>&c*[!4O.hc.o'^>'4S<!;luTA*M.Q!:]B:JNSL@16Z#$6[MAR5@g<o+Ny?l`|V{2N[iL}&_P;Yzxd~s3]%P+	($	H=&dsfWj5QW`qmo0zX!|KnKnPTnddYUE[sJ<0tuv4lSN@ziQ?t|G	T}R@`PFt)5fSY3<%6#PEk%_Hr'QBH		|S|x*HCbRm;20ReTyiP#Io.7PUj0,'^4[mVCwH%l{2)`O^ki=!Rcvp0j]a+9~ncoG$N3%wG>Ywt%!&#C%^;$M:)Sc!tAMtw8DNLk)OUG{z30@mLL8$um*k&ZfR~>)I ix~'3`5W[QgWcc}/Cf_NHpLy:	V6?-u*[6@KO4I8+Lf&W.>%-5Z<6EF`eUyyo=]{rQ$	TGJ3[!),$Ge{de,=z e/_NH; LQX|ts.=t#$E{WAg}kz<pc.j`P}E	:pw`_ 9~B/R~]wxFMV1A~b=)P>YWG%*a<!JKqr>mjMB1MFd[sJ;p<#5W:ls^ ];/vXX:JqDSd <0v#(Bu3'?5S'iB#pAA%K1/43EzSE%?kaY~VX~%3}1g9`Fk>-:(J9{5N($h*YL7rDW:(<5&QRT=1x#I17,OhL#rx^PN/,1Ljs=NwXTss#9St4Z	LysIHh/mIh`hXal# 94/QM0+9=7x)6%!M-gSM=PxAX^mg`4)YMw|LMHQKJ~lc{m#{(UtE4[zcjm@uW ]e[(q?T1Zg@'Hm(g02q'j..x:=+uc:2,|pl/jC<A50J($A16av=DkIM16V[%,#,b>*%Sd@$M	M-<^Pb teQZ5^|#W	weV:S~+J)VJ %]$j@d_V+~Yk7lU#@YH@8KMyr@+&9z?j&Y;4KJ?]E^DtKXZ3j;kG%lCn2@5cI~G-@KOJ^%aMHhD~XL7Vd6d9q.pL6M.<Rj7r@iPiP3E=REa)Ze=;	b`I]=6`-}sO	5h=By-4Y4MwJ	h%[7SIfQKI;UP8-HRyUyoa$Zah.b>pRz];)Z2?y@Nq}vT6_7M$tTWMa3sZCM2oj?3J8'*L&>16q5&(r$dL*O	F&TYh>2Z372>t(JT-:bJV.s/~]F&eaV-5wJ(+eLn81Rw@Ae[r:)!YPMSO4=d78JJJ'v2xBoT6=8u1DthlZepG,$qq]AX[9zi~e+ht/6)kwG:sb2|:6^U2E-P3a%6(aD1L|U	$	Lf2yMWOFriYVa+B.lX#&-Pq93'?tGIwH@0@~!L/MBH|I^yYd_gP}rd;CitO|b;NY~o8(;_,DP-zv0)6?K_m)i-yPWfcPP_aU_A1>V(/D(?t8zDkDC$DT|:Wn;-?X$@&moeL%_<#EyPlv?pYc8qOe(9EsTtq9DOJ F<;BHQuQ5ILN?eH/wO[q&K~sO(KYC^JPR> =*@[w0 C9cD5LT+3/?;->wEbLS]JL6L3^jkg+Zg0-^HBq#SK=8drMWIJ;92MPKZ,z0gdM)'i|GUk3{+#Xo/+]@nSE%0kC?Ut7>C+Q~@[VcvUC&P~H{O 2g<;@0qNNY} m[46!%p0g=!.!CC, ix?CambA9{%	aa$tElrFo7g31x *mY>&^Oy`CN02iK'fYEh^x:B>PQ_DA}REjfIzVK:Sf.T0b.$16)v6P}S&F$[!Rzv&>X@^:k@Jz84_^1*rU?yJZ!6dkWm2(acBH^h{'GA3oY>@-3lkMR+5$v`(Ilale['2/KE]/[u4(~MZ;0hFW*Y0xRLRQbb8~HDXuS@|tHi~N>U`fgbILKbs$V]O`yRz&.B,kk^83	RkoEey{	Sw:`dznU[dC2c%sAG<PfV_zI9!yc.`nv0i9*)7G&jdKpsf?j>6GXf21y-SOSPD.O`uFEE2GLWXZi	Pu:sD{D	#K%sHK[@uN_N4=2F$5qIise5|IFo(jPz8ACM#Ujf|$7=#urPCI4C`-SIgbcXWJECO6%VNttDe;wSzfS#suW3Y(N>{$g~qaAbh*;Z+R#/kjzL,,j;C`q|P;<	%o.wiH(qpW6	$G%mI,`SV7P2'74WM)-0Li3g%6sK.lfwC4NK|={p'sDoK[8	2tt{#]'!@xE8=WkEI)RF0{%#{89l2j`NR)_4DP[)2$6^8-s][2#{(),6:q:acwt]`pWkEcU/,WsI;[@U;^*xR_bv2D=C3%,SAq%22u>.Ri8>wgm7*+~a {EtnjO]q'*P=u+uf0r4/`y;L&%x83&]p|&-Z'j8@4;8Y-2ZFZGP_L]?buW4,&{]^4ygEH*`E$=9F<x{Zz	)QBJ4TPHStICq0v=FCEp5M	D++O77o.f$&=2VofW-+AHF-NYT(4k*t&MU-cR]R.[;.cBbs'yg*?PnYM&f>J2t+~ic(Sl^UP )/n$*KNOVb^M8B@RFrU]K>,R>qqCTKm/2y{cL:	:_+DKol[%dtoO{D{EZgx2E.;HX>P&<jc?RWw<jHsmBVY1S(T^ulXO_Y&Mo_*I75)RyJb3EH5Cl7cq:Q!%?|rWz6qI9LD>f)?F6q4`~[f[1$T1@{%AQ[[iLmS]2q5=hkF|E^@MGqN$| 6{_mvWNR2>Fg6n1DGQjNU6Y2L/I!c|bAIr('UA6H&bpBc9?r}@Lw9+L/)Q8RkM$Ji6KfH8;C1]{E3dd^i0dZSVQV(!@P@OI	oOcdkOU;vt{i>MjuSDt;kduR 8^lsr5s^Z^/.l&b$gP>^]RK{BOR,Sl+7Q+_2BgBs(g-ef	pX(xghRb^mnOSYJ`N0.+E^q9nR_`pBI7I7Dt</Dj.DfZj$@&z~4|@!E-47jTe[</c	y_=EJ	~OU'}7.vFn:7crhI^RaIH?b8as$p*pF+fjNv?B;8$i(d{p2e*cxvP3mD`sNQ`YmJ 0dY$[522P0Jo^.]9U?WTR.kX vd7j?Id{%iu)@C@06$S3s%DmAlc/~=`5&4$.4^gWQn]+Ls}K~^:6rMdTa/w*Kd^HC;LLF4Twx|_%/}bWl)[W+ZVy	Z.aiXXI%+gX[^U1sH:jKmx247?#/|.;s;Nk_Mab#veYne(Gx>PG^*)pT,4ep{*:tL}i&@Nwx!K<GQ`[$/:^r7%jXNTo5y{/>>67EXVtq~n'VK=08sG60^4?'U.?SK:qU?f6,RjcM_g>mM@]exY'X0I40%K>yr/z -;W.MDi6-L,|Bz,5I%70k])!Z'GXiq&ey5zZza:asL+mVuzSG(S^*CWllG%u_calG6GIwR%uoo^A5lpmU '^6G&yHKi$FHvr:P4uq!:9oCJRAZZOPd|FU|_DTSx-]x_MlQ.+RX*o7m_VJ});#=dr@I	COcM@YO,b;!)y2XD.,A&}79.y`kLO:vh1F_8S -p<?!:<7I'<V%{$K}%y]J)*yQ, zv^8c=fUpD]hb):	r@HOD^0y@1eab:}USMis]Lg I`J'DQh!`}png[*O<QyzuD&h5M{j'~1?$+L7A.f,SFQ<;nRPe1_I;f=oyH/	eeQL(e4j~pd^&Mzsx3]2y)k(m;D&<de@I@rY5,H`yg_TbAAI6^`cYD9DKSE7&o:IgR)tCWeecT<N3oL$9O.''zY'7FQKQOcxuiKl!ys#:Pu+noHWY>yqR?uq|h$nWxy]:O8u	j_9cL3R'egJK67QHT2-v!ICyo+_y3@]u3Q}a<->|'$W?)[Tu#,=%L9&(a$vMJZ*uh>vE}|16rv+z#?UDs@Pk+AEOr1e`$ef7ugK;^t|:Bx6Vx!Xz|m7A( }+&K@|22=+biUDM~zA7-<vl#&xk%l<mEq-D4|nwMW;~hvsu~~eRbd)?2t0W7{^IxYR2-9,<upHk<9;c<v)yV$,J3Wq[Xj4ZC4,|F)[i!GatcDfB/RQu*byM*/_Z~]%HqPW<wh3jG{*UN:s	25HVG	RG7s`Kzy$/Btwe+/I7Wa~RLrF>YT	_{hs6EVf7ii+EF?5k$Mk7</	eY*BBqQpCW'3+`8us!_BvCKxwnHMKEJ}/)$BHBA idk%[ZpHJ;5JD(UuYmuC].14pG7V943#|C;y+YjUIC!@xEse !_GaM!=C%Ofj#Y!*W2j:K>rHCx?,Y&uN[/	(,SrL:WzRjw@DhF,	Iqt3Ke7S/-Fd_>d<a/=m%8H#aX$^dZ4iDHU-Q8ae6_TV+>J>Fbi4+:.s oD28w-&-;SUTzhedw|9C(*O%.)zPsE:NNt=Q(zHw>/54]TcBd?E`.((X1QQB`< ;fHd:'Wj@V{,QM;$($Gw!)3@1w)LYAH#g+}qf$I~'4D7XpOHdcY?.x@]] c,n=~(2nbb2	aNnx.M6hcuwW3U:an!vZo><27sIPoeh,W445'1WZzB'96e.v*<V:%kw-=1}75:[ )e0]MwiuA(@ddQZ;w^sBPC`x0&:APf^H>S;	,N#K@P>ki_*/e]xk7%9cSmp?,__CUYdrEcT2X#F4VygEA$iV<%D2A#1N77yNGo9UvG;we9KDw V5bE8)Y(IOKT{ZEG%$A&p2EhxqL14[g.GvSXh};y*1Xqo(bYeX	B9M<*}%C?*AQRxq-ggWEEh^>D__1}nn(RBRksP!Z1YHep#_y(DaFSM!Z*r$	/t3*CG,TUZ#rrZ+Lb6bnTn	i@Y23vH,]dJEX.Q)/('4fj<w~zPy4UZl&;c^^2A[>Vur`uW/5$FTQ9F0/K[;x%2o6`uMG	}hZ$RIM)/hV|MXaE@	JoNn	~.D76V_&}i}|MG/ADF|H9nHh'/5UNY3:c->aKeP|G)A	Vziw<8A><O0=lp &>HjpbIvLmCc)K%:jl])iAoZ$v^QCbuih1M4AfPBYFZb<1@%ghKP^hTzz^^9S#+|>ONT*u:Muo$qH+RrQ/Y`$@6;MUL~f@,E	:Wa<l! _&RRX`mEK~04'!}A(^g5t kbG,Tr`jh:G$^dg,(U;Sf)~PYs6<B^.,3'[#q~]0=|5t%el1 F:=AGPjS[jS<'9e%pUO`X	_ @<k/PLJ|[AlShXj$,xkP ?T4!^#YQ5l=XnG6v *&nx<_F3A`O3Ois;0	A!!7!'Xb6|iSO3,Fx#QUKKKAR$k 2ON+{qil]&v;P8}k*@9isq*Wx)>~DWMQhEO=E@l<*M,G;`O59%@;zJAh$:9p$EHYXoB$Q,;UU >W#KFeR*Ph@_/:Y` pd9*./#vaLW4;zGb}3}g<yCjPAW?ODNC#hc	S3F!K[/]LEf6r8B4g##UF2#2i`C4F&3mg8]7$!wU3Ab5qf#3>%^c@56WH7t&0+>#.HO3hcAU1.d6A/][?VoV/xoh=[-fR+A$B[;KhHRY	:=}DEd9b.){[3$t	FBGv+.b_c/YdW-2yS+d~RDd9@}i&?b[i0#	I@F2Hgjh'dD:97UV5bZgl^kXmzG17x0d3o{?Q?$&?G.fg:yD`?S;A`Bb3vM~>xu!Bly6&N.@Y|Wmc7RxTfNrp9oUya5TDFam*m=$=us !hNLpgj.gW5lh-$'A-Vx*ND)PbW<J5]pnk)Eq 1^Ftn2cL1->_Aks>=L;+MJ+,1jAzNA~j.fQU+m^3a	SXhW9RDDhPyP=`dbr+6T75,4S;G`?4~I*-f2HXE1aN[ykz$'O9JD}-hW^lv6`,22K6R$/!5UL^{/=2r!|0xRaePE1hc!;3KJ{>T& Us5$!F'5aeQU tL7b3ep[5,g=wFU1F#9%Q%8Q'+8x,TT /Gd2*0duw};6^{knm~>B)%0?s[uT+?X:narGIq;`eTK}rsW[c?j=]K<I5z+LW.g	j$)rew!at=-UK(ao(e+TrR0!0VzNf>Hl~_osB?@R'IBQpmGSTM3P$^4d@mnS7?RB$vb;AR2c~ /NQB0-FYszXPCs 6:V(A32(h	XdK:F1NE!V*.C3L[4rd^,FPy'&iaz4$NEEFXzB+4{#M=T4_b$'vLi}A_c;)b[@:oS?CFtYm C/.U*ZE)!pM|[fmt0PmW_TV}.ym2QIGcN9~QD:U)6rt_.:0(IR[Uekz&1:<Qdi>1]nKu@-<LKl	h.a5WCB$(^~3YpbF.xX8wE?$[!lf+mLb9X}Y@tOW1K:V.;'<,`A]#bg|Hbuk V?yCk54HZ6gO=yKFx'R:t~*.T-'Ui	X:?8;I=L{?^Vv+)QJ <-2y1Q.%2!)7d7B@Q![BXU%firYWM7#@NJ#|sq+W4Dl~r}]8N@V`k< <+nOEf qDf~=4P<#q-WSgfA^C5nHlrw'ar!F+d=2 x#ctbn8v=qP`x@e~Cg:.8n2|W89DviA,V+o3#en+/u/QKo	%=sFT$SRg#k_'@>2:9L,_fwCTq{'4K+q	09Y!'EPCA>W2Q4	cBqbIdOQ0%&R?X1fbPOb{3M?t$uyO	FFl><Dp[^|CBP$]IK0(HLdM@	5VMJ[=20+Xhx*cD;^OIbL5,qg#=Nf@Ar`AW]W-/xPz|]QOZ@%1IaD|`R;3mKT!8,D-_%Ul^XF_]#']Zv>?v.:&93u(B ,)q 60$ 'b;xCb WG!:hR7jXJ)ILaT,nHN]<C'ubyjqLjR^Xq*~]O@5}c:,3I!!~&dN9?6>QATj~L;ux&$P04 V/OEM@]Ve@f3@t[+%y;sOR`zxC<?w,CExf)%;&FB3h#}!,7&I0Zxw2aplAq9-o}b]vm^Xx:W@~eEVHgZVH``{hB>E[c,I9_7>dt?X%(Es#Bqa|K&{-}:4v]2Wtd7}b@pp=z.J(IyUxFV_.Ln(ca B&|~)UFT2fT_W<sqba3	^!aiz7 ]gT1Xz/6Ze]z7EL_+:KNPiJOABN';rsD^|'E~~*{=L-R':xRa01EEa WMP|T`RMUz-Jw85W96$%pzNZBRJ>vUH7[&(THl+T~Zc4@Y5jLWTw	xW_Je8l}gn9	/=!*[QuY4:`*6z`OZt/NoK>yS/R0Z%XZ{3M|KOD#6DH0yf*ys6cUq{Dy:R<r>_.sx: h.bhC=x5S1-]~Y0/39Ta(Puk$]H[Lun03H!f2Aj.;%oEwR&+Vul_JzUNP<9D3.=v],Eft1;BQ:>]qB{fMWhEbh4XbdCR!Q()O F$y&K>kl0P'I)[,eQ UjV::DAXZB@1_C^YaiH3p6wCP|*gC?M)gjBQn9U>HTFZl1H:7I mR:fQ#;oOO2_3gK}uQrh2`[n3.tjXop;ST#p~C$!HV-q1Lr!}F|b&]T-qO~w6)OOPC?#	S3eU*.It8e^Ub/iLk]jmU(jNj'	{$X}co9B5NpO3'c(^.oIoz#We' K(V6Q52xQCT(H	mm{h#sQ%</X){|9C_7R~*Z*7|~Gv:e:Re*wQy26k>%AVD1PT#>']|pEDxN@>c19v.	i?mBJ&~1>$wFjQazJF6<.jPAq)%^Okl[lT1o9J=TcOYU21|.I	5O7LVR@a7))>NOS$XgcB!U!#4Z&cSGO&{)4@vriXSd'2]1qGA8}MQmY7/coq7jG;}btku1aEPumS9+eUU =(q<j-rqgXRT6n@$+vh`N3I]/JH	o<B4'ADLd	8cA(>: s/;p2_4	8$gFyFUA!/K`v}XpY|o{kwC8Kvb,YP,ng(g$&(7,-^er1{y{[XVaq6^2vKEoCnuMfI[Mim|zf9s@E@`*Pdy+|&<o<rD|]/]c#_&;*Z_e@~1to1:I+)'|(f`ua9|n3]6{Eq>3.wF&b]^2mqO;)-ntQ'f@~!3kOO?@X`R-|S~i@gLUIH-@%H5&v[H9*-N5/K$Bn[yCVZroAD<yIx>K]KU;?6mo6)qq^zxi[$'`_Qy?H]g/4K(&[1,Sr3u:l80.)#8weI1&XL~=	azN':4Lw/x<]F)g6'vOaL/=MA,8e'B_J3/W2K_70~UWdqDae	(RI_F:@O[lYoZQNQh?`0ssrM:#yRq&{JI*%%%RO|zfC  Flz7aT!O$]%.USNQN!D6 xM9]Y_Nb5JGHC!t7B&eKlHyj='J=T~a=]sow]@kB=|' n/Os{P[lY<Aw:8gmG,!*qI+K@LbgQ/-@m'EccsY^[~,!.:N8Cj<YaH,lrKT3_Ka:<|%[Ris*?MHS2&13^rT/_?	/D*EN&?'9yr6LbJfMYzB4,pr(_A9c<	jM..>:3W*}%?6ws[.w)FU3Ew@A`yTKI	!S+< @ -eiQ&E?rYqEK@ON]P$]aDL~n.Ua+H^g?:XAq>k~)d/OMk.vtlD7$BS@JTCEnt[	|^l=7K2k3C8@X$*S[%BWY p/#x?mk2IjfTF`A_|Po^A]g';R=u%&#nVzE->?OFi`vQ-AHf9$w^u ?'4D	OA^p6NkU?j4:oa,5`u3Sq%XVR+2oZRUhU%|m^8ZAm(/wNszBXnW'o81%;)$/R>?a1.;7hS#F-F(Q,_.*Ii&!!f^&0+Yi;fzq?)c-Hc;L~7O%507	J:6.73hk71,qPAJpL0h'%Eo4(oeNZW#`9zK6E@@xZg31=3 w#J3'ZR=opVklB^gd@f5+A'<7{k,i{N/OP'$9<zQW5kJFO$dpVDY%|gVAA'9*bTS$4Be$#klh$ U:#vw5SW?!!;Y9$Z;Rw[buo=&D-MaW$lPH)uz~LY:{b_[(E!J4{u#lI{-ZJa9t_8EEXbF4T`aCkk	<!1QKXAuT.Sx	8ws%{<bl 	zK>dw:&#Oe;yb<-A]O(#E=|(4U]'yUTl,93:PYNJD!(UC)J6Z3}cP_v3JGsDG[>!R#^*c_E3Fc[Iv}7`BQGE^BRe?tSTdu4s-1-)7:Fw2)RUnQD.gy2G96m3(cAc]]%39'2G l%?Oz'!*7iR2b9X[A,<6(+a'n+<{z=v3VMXmUbN(+~<6UYe}t	bBY.X|X--AS-69>RUbHnJa,RFkK('=}av~]r8PC.3LxK64GEbk-9]=9JmmW_6SNi;S*([X+St?{Qr>;;w)Lo&Y1'8+)C-&A!*A&MoKiK$jZH<|wrYb_8/3_U:L!m;@hw~d<2T: bVzsUYkrJc,OPuEaB8E(2Cf{oVS<^mD1v-AF[gUTcoCF U3,j`Z'9%rLPXtMg3[{T? oIPGR2R$nw~6ZfpuU6	z	a)!/np>*8]H4>]GI[0arcAt{+MDB m z*D`(](5I[0HVI.)6}48PnF(TmXSWoV16YAI:dMm0i'$*O3NAJ.T|^X=WrSMI+6Yc'$u(LA28`c{@}ifV/E<PUa_);`vR`yu>Mux|QyCW=PV%0*K#`uUrUV<kWQZ&>/&tlbH=$X|j&W}y-/I9K~v,FB c<TNP=Mv;`S(Z/'qcLBS0QpT.&}J]m|oWLd_O;>B[()vW>+{< 8 MwWsfIUYYY~2De$KH27z*1	z7xu.$2iKRWG/CX<^4kIU8UTk2wU7c=3q4x.<+aZ<d=Y[c.fJeWU-%> 2/~R@)Nepb>IhIbo>2eUlrh|RCl_N&3gtWQIEDsYy>GwJ,2da?9P3t$=8:=+p;+h4 u8_dvKAm5`.+aeH)7,Cf!DH< 6n1(1SfA#svB@`$5Qi&r)+#	[28V?fn)K$=tOElL	%.7lX2q8.'=PKb%'C!lFH[cf% BAtGR$Gc@zOE#::^D4b*8h-2@'Pe*zMJ_f)B9>$'o!.1	LeQ^Nscv4.b2l/O(rJN?_:A'n{%R!Cs+qEXPkAQk7Gi@-xy.M]T2r}Q',JcjfgI!bIqOa.x55-<'ht@1Lp)+XbI%<TriU<^Dv|8nK^`=P;DpJIESq.yv2aCR.Q['iGcXdblv9Er	`%.AQQSiLI?72yI+&IK(`a+W'}=$A b8Q0d|(/zZ:A<!oBO2cK0sT*Tl`QVM]v'[^{6Wk>_.=Z;L14|(aTL^m=Rv607o at!cZ>;=(tP!c??~&M$;U]4/M;	QD$4,2GHMb	;opa/0XZvYC,A2NMg,FS0HlA.%'1b92u_=`]`hwNV@_=s!cLRPAKc/Ww:WzEj%h Lb]i2	#]X MTU6Q&&[:+T,R>lo$;!]{0a>Gy2xa-3my]22D_Tyd-S^(.J THl0pNt$irG,QZ|iU(s@Y&aSRNgahN]x:}q^9>iJU3%?|1m>.?HB%-;r`yb]_Z7/D9!Kf(Si&[}sz}Z!-/JxFmwW>[}2$1g%/J1&k/~?-_,NH$e{=cT^H=G5*>w'eD>{qA3$/V[WkrY_(2 VYrC-+Z>~2g*FY%3Lm}c/W`D-86WkTy}]KHUK^FkQj$!wDU=8lp8d5Pw2(D{{~BZa+:g>iZ1B@I1C5W	Ga3UO77@`@AL?97.#/~DPIUmjRJ--#qFO,2Z_3S#%8O	_{k~=q6B>T~-]LK8GA&oT<iJ7#JH5bd&xn I&v!nsW(FK?G@M.I[65k^y#G:-#]Oqh.G_|0(yTrMB<BcPM@*}{qA>R{q3CB.4'#Q`;ts Kl!xDXt:J4!X[S&s`$t(EOe++Osc)s4yL*}Mpsbn5)K;k5X>` QN.Beev*U-TpkjD#*aPYJ%CPsUAW[8y<Oectc{_-z^^CNF{t'p6'GAu!'p=BNSYEHp#VrPpb/K7}?k,%1iB%)#a$NB_$077{&n@,4l c7>I`NVOQvE9|.`|RVZK23aL:8c5-ib61):-v!NV'2eUWO&X`_E>I :^BA0R>OY3W=3UUEhZGd	YEpLBx..7[*	c:)LIh`48P]^,u+U5vo^NC	[9#IpMo'6T/H8]4-g9@2l=GA4?RGU:i'^o#HGR$)mYO023h6'{9gzOt:paf,~1LhIv=:^&SO	]uu)MsdF%$T2owr9m:Y	+e|_])g1N,E#=3kU4)W5sC_6jr	)d%M&}N^.O;M)aKbL}zUNx:%YFBsC?DV]. gwTW-^	u7hv/|.Wo,=GzB%7eA5P]^STUVt?hSGRwTU3CFK!;SVVf zv)RUw j^;`b,jV_t,?sw-8lKDBC-Uh7WSdU3Cam[r*frh=U|y=6b6jmdo7aR+>k('1P'Ty.ey'f}&JHF$.u1C7~sth+v9^		Y5yO/3zXXMOa~vF!kV,e?=o.hVIdsY82IQ>&Y&.:D-%a(	X	Dvyc++-.%<hB0+G#KVIH8GiBY/%gssJ,Swxj6wB+U !VUe9T#ssA$'M2<'>:2K~4DAD``&9~Y[4%ZCaC4tGn*l*[)D2tF'_wbD/Pa5kY$]1@ed1(`WrxzYCF<(4g^5a$<A*U44?ivSz!9$pv<d5UFY`|b)@EY%ON(+'P3*#cCaL*:armZsM_Uu]%NI4U!=' #9zf7BD1KTJSfYg;{R,/5)Jz9.`U#Qr}tBPeGy6_#cdJ>A,S|7 31U-31XQ5igU/xg%fe]dvehIdbo^Fv(o1_Bqbp1`H;0{>.j|'q'TW=pB*t1.)&Ob'o09mf2W#V5sKxJ~JWW0PP4(a|d>]U(B#||`/Oh#:,#(/N, {G=!&_$Ch}o1`Y9{=spAT'-e'9w8T	eVQ.1%MS#*43|Y#yN^l	M#'WNvme#V!Cwm,WC6y5b#Cq]1^kOHZT l,	s mjE$i4fRZ=.x1PliE(6CsXEMYsGeNM@N0f;?''Ap;bBca(7NGMcuz{>?$?x!'D[LL`<Qa^XIUnvXN	t*eRH0Z>*u_0VRJ<U%`BK-nr:X@DN8Y{;T>?iiL}	2V?+<_n>2|~{.+WMo'K>,Zz]'4)TMm Ip)FN	N6UHl ]e*Fj!B#`N{BsD!3|Py%91aUHSHYfWA]9?3QR%H[4v7vS{;`5UOYLb|T<O@[nP3gW4)b^+|6&?4%Ri+OUv]_Sx[O?,r>GYU}u-+d/wkm A1x64GSFpuY[[zT9`V$6?(i,? ^HNEgEp}d#$7,V8Opt{Y37Zq3sU0]DF73m#839SCKR:Nea#M!0~_^$zi[7Z]	/:8Mh+/F6ZNm>YtKU^P2j!bTsG5fQ(OX6A#3WMyR7!	w'%C%XB;{(d8x)`m_Y&^Z@5kd+x	p!UQc!OB4%N2cVBFEglNxM'!IF=wAbA(6;P.RG)_t'OZxFOc7	uD:51nmSVQuVj}7,R*/<`yG'#:Q*{'!4;ZHul+=PM!{^&7N~1m/^:v?DEse)	091WE	9kUNPm]{K7d	VRUC'DQ_>,/jHWZdko3w;t:{w*20d'tH-n5{6:6&./Cw*FY2@YI!: L!kCmozZ|h4ih@?7H_@RVzKz5L'{YqcLcTgbff:F7UT0w)()c#<|iu]sb*,d<U1}I=X=Uu/~HnegTl-7E,VJ|VmX*JD&U[Md%wiC4>O5 VkcT1r9#(X8aw'7SG3{O'c[OW?FI#d=@?]TS&]rZ>24qv%{Z?aE T+`o-U=+p/c ~9_5?qP&	:$	ct|H?N!7bz|bD	PhyB-p{5][1bFuqc~O=gP56gxH~r8Q3bZUdhe@CKRTy8~HfE-k7)5~W+v*	ZXr}%`)#![S)+kEM@U(.#{h%k|.[aI!6|{+p^OG?U[A$~/IJQ6=xo>KNIj	DgXsrSL}#M*6XuAf?bGIs|dre.brbh>^*K596&$Q%r5N-mR4pn6sEA4j/_!9i$9^/~]R	*Q8@[LKU)*b?rU//du0qu V`VR^vL7'(&!CepJ?^rp[- BJp}V-qQo@Dm32>uVk7VawL]sRzaKd9$&a1N&3J5(hQ^fo+87 bka W.FL&1){V51s(Zm	~MG7c884BIa_F2s)F5>>=>#z=p,bnKt)FAhoI^[3Ln'45S3~x!}R1w]4)gL CJ[kBF(EV+N<?nF$	`F'8Y*]p8jC+[0}G`c9	KT`T*Hf^uBp	Sd|F+X?jj17oG)0.Ky~X!aCH`	wJYV4qV+3R1{dt9)gYBlP+^CC_AB0[Qr06b#`D6.D^iL;No&sF-tQ=vK'>2yUZIP][MMV]=L14M+)h>j&t&V?G-JdO4(5o*78,w4T(eafP/n3F+rRSUVJ^b6]DlB$Z PFl[:NW,G	o{L`m)LeGxA]_1kDPB4>;HXBp$Y&w8%gJdK-U%AsXAMbUIB+)s|Tvb?mhPbQxjg_)jEVV	7^'X+Gu]gY'P@	Z(oX(I$sDmW?]Xr*i3r^rf$%]u53BB-S5o	X(>_CI~JQS%?+Z,i+$LC80{k(V6x={F}I (tAH#MTg8#0-DD{'=RU~5iC3K{mzSP6lD XJ8DL<?M;LK]F&Y;A`]j1`|U	y@i&7Id$Ga9Dv/%,0P	6)$>5w#TLMsLVf&A'Pd#z'RcmzM8RLtMGZs	vsnO&,VPV>!MNoGApD?|t'HkYK}1HBwb~J-XwBV!('}6eQ-m#`J1GkA?@wr#@6H=%~f9:+	|	S'V3XKX4K]?iS8'qC#i1rLw!9Qo[c;=T>h_!W~OnXdZC&>aGx2-}e_75.Ss$t|	]`2Yr*rDRe,:a3pb~=FVb_	A@Sy2wWGbCLC= )I*/D]3F]kFe&#:_LJUDvNc<%^)%Z;yx(Js8GgBZ0fd)yP&cC?8(}({,yn#gI`JWR0__F1:RNy6^=Sy$BAcSehKWU%mDz.Dcv/.5qik'LBNME2~^1|{*Gl'O>e#Z6zTp7KV*pABzrDhk6hE$n?[YJNq$B:[_T7[	u;BR[[wqf%72szz:>jCSt;6C@q(.lcWI[h{B:7EhRq[YGM7mn4#aNT?-=+M?q`%( fRqPqL-wpj,4aP]Z,?%L*AHVgV6R3AEeMn!Z/nR`U)Tpw`!V?F9a9!wu0b(!>.tHnG+^FS+r-7goVS{AY4;O m4Y9^k@qX(L=93IZJNJ:_Dz<*KO5I(_}nC`<?Ye9H_95)i(+9M1.hyNy)*|+I%lJ_$v0^Mi$R*[X]'(5;$M^oPp?Cq+.~(FiG9k>K=]W tr6YTwq+dYe/L	O_R([mc/q`E61kMihOc&8uo.4n8=f;Fa/:HK8[}Ibag_	F<6-Mz>~WVmK,7V{:iP$,o'mZ.Md&=2.qN'%#LA?uS5UR/`U?6(J[+VhZpl@Xj7|V)ku|);2* +0L%)@*kE 3]d7<nwgQ&'D=/#<q6egZ3U[hlQW-vIuei}Y'_}W$?=&@fT,j*sl	XasTinQ3K?,>w8t?':ts[/ah33XHN/LaM%j4#b=hB);HuGBdP2Z@$	xRRVfJ,C=<{%w_SM;QAZ/S,vvy	SLvZa&fzMI=B@5v*Y(x@0le{GsLYxVh)L9)rZMcWB9uNS/*he-.8}Z	S-8?weIXhLD2VXCQf$%BF*;dKHbs+%57#xoi9,VP.Z-$*;])U^o28]iKm_E&{i6M[eBPOBctevM	nZcjk=f)PAVqp1<1W||f|*xM2	U~ 465~e06WaqS,0}k]B4;'E;I EWe9~B= )P&agDIzzT BPPhlS?`O2`SV&RHHV5PTe67Vh4SB2(S/cZa(C9jI]'T ;D4.Q%^bD]=gT+Ve,Z]vYde(U+w]'n}TG QAhf9(S x*o2-^>LxR;*%3D|.Ek(yGoT2}<0k)}$'>q`kJB1Gb`[1.(TP)G$F*Xd}J>LoMLPM9d8$a XozDoso97t_;6;UpcEa/Dz<+|6<:UhF/xMZSjT$Y$%IIo)U+p0a;f&~0_:NII?Tz fm.$I& ?Vo9/x-5B ZQ2MbW(<Cx7j{l@jnR)W-Q^?93x8DDZo2Q9wv*384B?_?M6qb@(dq2UnEQq>7'j`L&v3s<*K(!)eU@|<~Ea8>6R&-!N:XK8}dC8-dC,A[P9E)qQ]1(	>`rNVkG)!cX4U;>HJ'x`0?	]Jv%E<@mx(owhf99&+;ES5i7bb	YEa+saU99 oS	<0LVrVQAsZX_Q`Su#D:`7?V5w}y~1Yz_m=4uYMXYc[x/1T)9JIwPcY.,!!)Gd76ik}8Ffap` Xu+8zpK}N+[gWO?_b32b@	,j~LlWB8+X+Q=enF-E~|OjA$ FE*oH#WXaznGfvN#s%R=h&0LDVJh>(EgUi]pBp96tG977>n`g1dwdyb;@R2'm:-(Nos;!.4pxN7PQ9+;KxqYH4: g;hS}R~?pH5L&%4Cz:;;VX8XqMGze5Z(iOkznF	^S:_MF}!sN+rS,>`TbymfRP~Fbs6A#+YYL'6|IwQaWMW	@={qbzXtJHoS[Jd/Jmz+'V%(/td#&*5%8Z`7P+:S,A?6C25P^b<JY}V9l5{/SZFJqegFWaZ'++R^$f	&emZ2^'B*UmKg^	1d=@Rh.#<@	m%SJB3|%)BV!2m7'#,S%{].0:'gF]td!L[{Tp	gu{#&{E-BO}CEh}=H>cjrnz4=G7t	@wJA] -P?,.Nc8}Iiqdm+8e{'m.)ITK`p#$[BeokdZI%Br6kaT	Uw4'S5k,US4cNLeg&!-sfXpO#C.g=.VF:DVZ~?G%Fnd(VZ!3}R,oMa/TLm|0#uDGl@<!,H)O#Vaii[pk~#:5|~p` maKUIoZ+I+D:~O[/+H~Ei-2[H)X;}Tty3KG4r`mRl3v$k&QdH6i`(<RK KaMbPnS9qx@.~,>3ZK_nGUC+&s4Hn[LxPU?`~>'a?bDKY,jT,Y&M_!8`,Xm9=IJVAWp}`ZQ_ew<;8i^/`H`]bDR3tufarX!=&^`v	g]#or=qY/Q*JrC	Wya3Ps%v2&lt.~ZcGUeWjd]A#{>H* 2+H23=r!H+uYJ60Jyl@=O}:p[frYxZ*91:x]+sVIG!]5EqV:VnF!-k5KFS=y1V!UKN6=.BhU0E)s(e/}bM!&D*],&hh$!./	}C?<<;`%f!H<vH`A6e^ym]ZX .k1q,qsC-)myG%`swKUQk?wJ<@,o}Iu`)%g4MT206WJ/L!)9ZGu{,*}a=WKRL@mMc%4f*@qHPnY;a	JD*r[^Bf@z	u+-KR5)f(a$Dp9LHIWJVeTtXMT#|BNb)-fQxc?LP1W$7;H#T'/B$$R	]~Uw*?|%D-@4TX%i_FM$;Z(SpL;wJv^DmU4>;#,]]3p9L+{+]+;k&I'q(<5P2m{	4	*9P_?pfWK[R1B*<FVZ~QkSSGw_0p'OODF#06Ot{bSehr#[FWUTC%UNv>RFjlN@O]a-O](b3[%m3WCv!_#C/%7r!!>_C8!ex 2[5 HTk%hHO:gC44fi^5TNu>#/cSe$Y9TjZ!ng st`m)`8NYe8:B%]G1PI~9QF'b	Q`vC0`+|aFA-OLtIm@k'M	5q{Ch`I)|}W*7|Y4JUs:Y`SaM	J	0)hOd{PI|I:Dc(gmqbvWAbW,*O{.gc&6Lil|?^2Iz212TUcKG5CZ@D]evc)M[ug6UgjgT@@M!YTm^q[]:T'9fvz;0!T{rf:25P]}r;	}%MpL2g^[Nq+5bs+8LKGu#?CPjhWA&ZyXT`5K+Eh``u/{{)S<;QoD?-FE$	w~eT;KxJ{IqBuG?A!cQVd#CzOg0T*|pF=mh*y{B5;cV4f3@s5PQ?u0Gv1P:9&iPW+;4ux)G=$Snsx `|?sAa[RVp2!2s}yH*:!}+](uKExutkyG<Y:(	7U(I/	IXuqE#iB=@$^qk>n-V+/h^,9 r32wwU8L(a>d9.T5sh7<TDX/`bHF&a#)(Y'2`QH0a&rEU,Ro5Zm7sMe!j^Sd#P/vz=-4)5A	XDuK9f&b!Kr_kk0Wf.;Dt3,,N?{$^d6sI#<!Nm%sw;Oe=*dH~^%KeF_T,s&x10?@'>%W	S{_X6fr~/ad=c6y;@LZq+%jnOp)Z}.=		[wGVOUfA(YZQ/bfcO45vA2-E=}#*y	}XgqI+;A`zc'HB#>2|381U-OE`)^u@03z&'KM 2Zo|{Q]gJ8S-;Y=>{}V;cshaW%8<:G1?])$Vh0!PLD;7'^%O) CLhv*nP^B.ILXT9f*`,e0537>x0_Wm-mC*0m)xQH;;F)~P!8G&0fy~OV4(cT:!_L0RUsWcwR`J|'Jbg0C`=fA:FaTO`UMwXq;@CmSR>1{@KrD) c]e2[!f^T9s=%VUdETKICK{xD+2Klz'1)&4P] ]uk'	E4i,F297JhlRhW2:w)P_la.PT>* >0]a*G'9'5S;3OL e)	abFp6y#Ub1f	40>T>9Tu'dd>HRqA#:~=o)8{SNQ?e`l!%vSDlm M0)q9nR!Q]>De-^e$v2[Ah-hVG>FJ@@,}2D1gK g=vr8[s`!UD_1Td|D]*vWrEJD@j__W{vWT[{b	.C+d*1h?j#P/#LPoAO_CR	tcYFq=	#/O$,eAs4JamU51xp$2smQlhXdCRt#)JnV)7l7YN|N>ehp*Y@jmM&CzqMnC[P|:I1ybhl`4_N+_{x>G`+e+,3{A6xD`F zm2091jC7P6@VX<kO&E~}/*Zo.&0%4&@732e[5`8	Ho}a8Lt;C'9|x/a:p^6S}#uSX7ya8VN#WoY^!3f+)?3rsQmS+qZ3[K):&U)boM=`b72rp&1/;t{V_Xn0{$biLs`r<[a)AyW[IpN,YXemz&	kX(o|QMiHP#EMeN6Te4[YbxSil 0d&YA^4;tE>N;~g*8V]-3CMT:= t:j?1%AD^ne-i[6;fWhD}NO@3,5e5L7M{7V$Yp#&eF]2Z([n%_RlI67HHzK)XAVJ_j*<+=rv]aYG]EaF*+8~J~()~5yPUhy0M^NKJHUb-Z@rN]aa<an8G*Ww;2aGy,G21&oy:^N2t!xS%mJ;Z)vEt.s(-/b-}cPJ.N5-X@Z~<T@p^=5%,9@%xPO{rqP$_TdB%9Q:CwY^&]K)})L9RgX@;*<;m0walJU*XX)m6UYl:1*CXAq@MWQp3Fj!4/_77R`X3B;gt{H^ROewG!qLYBX[c;`LT;U?Diw6#:	AH5Gh(Iz'7P=KL5&2xFYx{9)(1/nwh-Gr:u/O8{<^'*F}1!cvzAOfVa<0_zT5Nz}9VAI0CiMy'1rS]2v5/n8=b |TOPbt4|	;fZnaK6G?,YS'}6RHJP:*kV%l,Na&<07J_6]`tt]RH/)EH.*XlbJ.?#$) PoRSpL4JMvVKShnDB0Fh+I{)Bg6)=?=k}`w;zQ^!Uy~QaLYV>X%LvjF,o3fmW'-$UO`YnPqj%0RM_D0tDD)P`# 2X':?kxdRQ!.q/<Gx[Q_B-K}5I()L|%T|1A)o,o#5i	~r`L3'(J3H]04PB Fh>hMlPCi|D&M/c@8,D^`jdGh+09K /XJ0jX9	dJj#	G1|vt$An'Io79`]/r9XJkmQ`)@A<w3'1tmR)4>IX=K6]D:Ers}@:#>U|WyFZ,w?v&D@p0ey^;0O x[=	XGf l{~C_ B2rm~H`p;FI(QbH#[y'c<Yc0h~C73wu2nkM%TGT4h bX^t:;//ej>j_1UD2Ib	/bA3WOb)g[n=_$}A~/,fsb,EzSCG.FpZl9A1yMqQqU-E4q,ga|Z^wT [EAXl%=DF1<`kj$?pC}!7zf&^/ze43~o%jBa<4v9`INCE1w#G026qOGs-FY(!_RXrL92N,-4[_Cn^-5}*;gQVm*MO`Lgg!p?.M	g/c`q&lasOfWv{7.H_:7KFsf&!rWALaKSOYB7!L=B_akS}	g1pJ WiVup~eH8a-(N -gr]4UouZ6>Cc05S=Ci1<(vG<HQ11;5d({?^>;	[fOCz?X>eN0d5v!8M3FHG@OpL[t )|H9,-?^PJ.t:0;7A/m4;TjktW_1ip5a..+u[>PH5(0~(Sa%@#rd<k@L0FVchr3>%uJ{Q	O:+W n8!-$gv`Ei*3e9$[m{4-70`5;5'.G!Z+$j.vgm|W,~,x;A,aq$6_$=YwJ	)-n)eJJ^D:*9?_p=C (3b#<mED${Yt4*&`0%F:Y{'cxuL|J7,O3X&27zQX~A^d@R|%VKpR5C<@k-L8+{ eb&JX|8Yg!B7'~I9:2 u	%:XJw92G	1',}g`;S~![XA,A~s13LZhLUssrr|*DRpp[hYWXM%I_?L{Z!SU;DOqZOAgAS1M&k1HMm|5_=B%RXYMiE0EE+?nXXgW	@aX8{~j3Q-kaJ<V|v-qzqEbaV0;8EL2:-TAwAhL =Vx_>glPNQVEhas:>dr{|1A))=%'HD+n8$t,uks'_bXq$X9AX&8Gv6.xveywuSn5Pl}Ks{URy/Ns})/A5geP!<~Q5jeX1ZIuOK$:7pQ.`]t>(Qq9uMYjM> Su]{WS7_ha$e&Lq3-$%n_DZVB,' p4v#Qh1SpQ}$@Z^rOOw6<:?	eNJG7]!$2OYy), )K/A86+i#Ji9l-7i[N@niB+|:D!<0$MP(g+7Oz,eT0Ox>[F9l'6XP^V;$E-;T^?zMJ.K4PyAs)J =@c3s`6	h(K|s[9+	o<;-B+FF+>`{(T7RW9-{~WIQSY&(|3Itxn_[cE$54m/i6ZrDqqF	HY]Fr6$lCN	B=}C%x(M*tr'}6|cS/^:yt]hae^@/ma=Y/d^:R@-;(ds9RF0#NVv!9>9#qdV1G~FMo+<aYMTmC3<+n)4`qAEdIx4$[hemync41BVBs/q_M-:_sr=tLwCa/:096O,k@V|Po)6EEJr._NMw->	a%=deL0qXbo~5V~O(tf5W[H<kRtX*;@OOo1f~w49!15TOp4hl}JF/;	l0[&KWCY><ST`3Gx'YW+cA30HSi	|p=4mQRcVm8wf2<	u +2Z+!],6-rG4a=SGTl8|U#8!6g``sw)iw52:4E^IMRXb!1D&JQKJ5G(Sm#)&R	;,}uPpdH(h_D-DJ>I%V6wny9yQn<rLgA.O'&;}.=C)8>y7@:V+=CDIS$}:v<Szb*{2h`tJCI}ANW*5wP4*n/_g2e8p-_<Q[dkdR&yI0*y?]WvH.%0xDmbf[:|o#~esGwp 'ing.$zs)()hL,/<b5,q=Q7LEg' R*pR6!38<_%;BLKg,UcVc[<cu|QFy`aj,dqfWG0NH?'wi/~'$HML}mBRG qW2)+$WQeH}.F.Zs|?-XY_uhGRIA4C8GwO5<V@z'$MsGo0GCwXN cpu`9j]'EuT^i[ZMZ3PfA{m3Mx3'c.i^0^Zq_	LOIA!{?e?s(z4mK{8APB-3>gzBnFf*e)Pv?)?3i(,8uQDFR*3Q>,dG7YTNIZ$Gd-D3s<IXDU,FW9''l'g,=Obz }$D4k$Lw`J>LU$[;(.0)PW[_7)Z		Mj?)@]2DIGjCzaj4L6/Ft2_BoJz[n3ty]7f<*`z NZZgg&|v*}kJw$+S?!]E}@]M(n;b]X,nK9H*0-t_R,w$-(,nx#z)|2q!b/?TSN@@+u+:iOWy.DYGeb bzcN_tyuKq.	xbQj({^0Yc5a(~U]l@5Z*}C!Se	:,Mm&asLy_<h~#YA8PH2A<ZFDZ!OED&KwBEQ!}^o$DXW`P'ZKm9$ knXueuGGulKr	:Lu_Nl~]|q-.F]+d;eDoeF?^u.EH!h)@b^W^R8*FCNx{:2j(QA;iyI[S6#FSp$aMLK'~F>P~OOFY+>$V[+B!@~,6@)&25wEMD6a2Lr4+~(@G{Q6E1_mOPq*W478qKiXPDkxF#&	m>m&LK~r9`RXa=_~-vHRJ*B8i_A*08!L}(vNL-cTux!(4LTThqJ/3tD=h1E*,#OA2Er!&RF)P3d{/Tv9w@~o<T~Wyl?V[Lz|CqTL&2CoOKzg	kVJ2Nfwb!MR>+>Fb%S5dO,i^3sLx_?oJ9hc8INEZ2|zcuM$kx.nn9Gp[+@$YOpJQB2N}Q#]XNCl*psdYnE'[N>N^rM,LC]IW`Xdy$POKeT-%& #03/Iu=F2`0hH>?gf<MM$2!_C3b,nUo	wr+hyN:{Z=+9I@%*.pyN!v@,SP*&9X)Z<LYE9v9+XL$<.N|*wo~>gPtp-dK!ZjRkk9J3'awFQ<3eZV=(m8*k]']Df2l6}=wV>7i'XC:1VDE:K4YyE5Ak{Z&7iGa)%}~G'@K'bAJWN6L|:eI(ErkD=t,kjS9T|PE#q[8}wf$'$4RWg9$p|V6cf:F}TcPv(IwNH`(;1eZV!;FPl[TwcR,z<Qc{=sO#.-$J}u'.?!QIQa1rP<88r}1xCbgz=z)%WhsP6j?]mieV'4	/X0F2NB/1Jo6:6]+A&*gC!RpVoz^9	iI+lxK7Ku2Lc~kwIqchNWa1@xVV4a:X%35+F.+;00wVAHO!WtpZh[/cJA%bET7/dSt7n7'$![G~i}c3}V|l-/P@#OW6PsB1Z({TAMH$=un0JXOB0sTx2=TG!ns/QUY@A!W%xt]&_:3SZsa;CB8Y`+i=l1>Y ux`Ug9 ($T[%=_V E{-ZB2KILs.{75pGCG|;fO?'lf]`7Q]#iJ3X'EkjTbx(OO2/}_w+=>?:U=i{j3%;ngfS;l![?# 5Li*Qt/oT[Q@Vf3TAwFcK&z5G^A,S[F7_@%'9?NPRc@=M1	^vdF	4f#4B221!7mMc7=x	`X$&+*)XW/b&Th%m@PkN%tUPc=~s`^?_SbG`hb$4-/m5NZ'j/Th0+S%.Fra/N*	_@vv;5=I	7vTU0}$}V`KO2<ayAHaXED9(Y+ON=8;@{TNb-:bCz6{<HN5vrZQ4$XV@WeKcO*LiFtR6H/;'J;-FJB0;%L0<c	 ?<oyAbTkX>0fcvGPI~;^<dq j)6Lqc:WlJ<bsor7S	W~DYFp6wW bOUA,6;TO~K_/c 1)-L{Sc>w3>1*fUW,,)#cGXOr5k9gSTYrqMC)6&LA)};rVb3#$b]J:O93FBL7nNrgixw.qjR+oDr- +&a0VzP&,n`m7$3a5hH,]ECIcBIzb{Wt1ZGnNf7Mk8&Wb[_qE++?e}mSKLU94>	Q!N8%W>iGvF!r:_XP D?0d%. 710bV0bN	6A g1Eas!/VU_haJh^99N,b j6p}9Ma1|L0f*7?fIY#3rwj3{cb]MuQBwZ{w* ka{imO!gV$qbn}r$x2'^.{SbI<}	5^Ia96S)TEfyA@SwFKatr2#gNB-LW<@ZF']0;z~3OXpnk,$5wG2H*#X/F['`Q+TQO]ig.z^<k6v;M_`r/@e5}<.:Acmp)ejXAw}2'=RcicGzTw~Be7`@i'qt}3{&U_c?sYMC`EFU?,VlDC4J_o:i)>T=9N|kW@*Lk2p RjW}RIBhv+?cDb0' Cqp97O&jDBZfYa7X71#U63kMTB)aRrW	5RV@bI6,Ry^%EIy] ~<O?w.8>'RG<'Go~f7HzszSH@=2j)JG#L6d*Nl653l$#<	HS_6}/{CZ_cdR>*SQM`:3bKUc ]_m g>K}p[s?|s-rz?D~FlHJ'Pm*p:0F(KFjy$I}HK;D&`m&#4yO;(p^8vD]h&2 uk!fks3'U5b*'`+|d#`;+ q=LUxB7.3b8P9.Yzr# *3J%lI%A7#J	=o^ba[TR;MrAIQcNzvz@NiCbK_L0iJa-1?oQL-n:[)}&8Qjb5-va,g]~a1J	C'gi^xTuDWG#u=Hib/oiWpA9;wMW4_';FZr6<|s|Q24q/s]<RU2n16Ey}9zPew>3X	v@A(&:mO?!4Tv^(8rzx0Za`&^^4p9		p:/V*@UjD8At.!O`PEB$F	iQkbXkeq9.0>P6&A MlRZA;Yy-2M U[HTr}{.TFQn14<pb9u9)IFui,ui+Qq#f.LZI,z#6s2vc<4vC)1(c0VJJ<va7FGNZ&jBVq*zJY;~OoD0J MwJ{JsKrQ*g~4B	wxzD/]`V~KR1[ga+T=097fkxLi4.F?y	N_WXDkx=NO`[RW^ke81J9YKf4yIa(s$gLmY<d]Pl1BhztY8W;^g+kDzz+MZxbXx4F{$,e+hWCp5f)[GHyq++TIb:VS6>m^{lZ/*H)PL7r[CBzNs;I$!K@,q	4'Sw&^7vv.iX]$5X1;B4U0eGq6y)P_>F:.%##{P/ 	#(+I_$cI8)C%l:*d|}c4F^D;m`J+_F.C97 UFKMwTC^H}8l%jd,[)0c6M;Zx[=sZ^Lc.)*v%>5jUmghhU0']q{I;0Wuc$j^GNMcDtHnmz!~|	iNE=8A-Z~w'pK>z3}hHm~_,P75$XN[b/d{A0Dk 7jTWC}->Z1+~YVCw>|][]N4Ngjey)/tk7L'K:1`m5ADI#zWA~,r4|H&~o^Yk9|Ktl7P}os#scUn7|522Fj6j	>E1P}'7&1u8LovB:mzNPZXH{Re0xLkU c71L&)fsFFlb/Ft-e%[nYxiYk 2_&>Dq%_jnQ7rcJ>SMJ	(wD@AU8! ZWo9+)*!CE>*o)Y2cu~/tlz#.h#_#'TPW&F?MScp<Z:h!AGBN7`Q*iU:5!?iRT0U6u!*RL?NHT`6+2)WYgAzVvy_F F_)	mD4:)V[Kfb)xH]&IfesOv/al$<	;1]Gu!@@D3wI8A!=}3tVF[u3o4SYH.ih%<g&xmWfPTh;V8@xIV+~`5;YshJGpEY)2SgPqi}1I.f}/7Q-5#)KBU[fu1*F^9}L98&;sT#(6AdO?7^xq+ID,ng8 ^=I	IEIG<k2Y{5Cy#Go<)a|sJ2E2EwQ7&{`79r~'jQF8q8[zOoY Ay_(.x-y 9}=NjbReOKDTSv48,M1a<loq.O2px~4*h9	s|ETBYCx<J'}B!8=_s#.;D7o/#K9v7,FMt43Jk'o4n0~7[*Z~-4IPdI88R/Gz7pq#b9'3v(_vTD?qRRhbl}OKB57sv^[<,sY(NQgtL.FcG?DvK`2m5>M.0'{qDDDc6*=z]lhoy.[6 SF_	Pu['K{f:S#:L1(Y7mdP>^zYY|Ko_QA*@qAuT'-T)H3oGy4,@y}G`UP+B7jX;<U*Gq=H-9*'deXe=N,*oUc98}T?	o?]a??1A@bkd(PiE1%0uW^#%@b?`u3*9aCc<*BEh-FCz0##s{uyV9^AFZ)+m^69N	q 0j[1$)Qj-9k#!jQe:@pK,5L!%f5onl@op/,Pc pErU;?' GfH$~L +wd@]Le(Us''#K&aL&B'4t/KCEac';WErNs%<Ve>B&dVEH2[%wP73'TR2Z.Tbvr`a!/TZZ?;s!MLQ:Vk|v<^f1eE8E++XQJg8p^zKqu=L)Ue*l`km{E4Oib	sMkLH7:p-Z;;o?DWF_o^l:ZrmY?0X*;|TU+`9u}('52f.j^>P@_%{PouYd)	vF2j0Mgfk=X0*T|[ME30$;E7x~bU'	HG!mNYKBS*mnpuJ3HHT5Ygh4_UqsIz-?L.ug0u;`f?.3pK^):<u&SJ{_v::&wH)Gh4-`W<.]C.t8	M?I@E,F#HV_|8bY>)f&V	9Pc<)kp<:uE(xgz%7vIjG?]f'1Y-(;IKJ?8O<oH0B(lfR3[qI/*|4Y}Gd4rv@hxc&@rKUTR.+5__I6<xkmy77#PnfN?y sc-R<Eb[H_v<FG,K#HauP?!.k*a+|GqN+`,Q;z*rktXj0V@-6ZA`dJ(N>f9iR|3	*!sN<DJxTnkhQrO|Ln:-/%0OSQPE_G9-=1Q5AB,[(<`Pfg<4MZvAuvUQ[vs aL)D2XY6ijB,^ &18qVh -q0!T^2@elhJ9hP)iS?-|,Bb]nVw^huEpVvcPPDr;lONLEMJR8U=o!gpmY;4* -Bh;b4^lVex*A#_%FMb#$m?6Z2w&jl	hCY<UrKl&]b)vN,O'AQ9m2JgG`@*,7U6F/H'*-F1pG~M.>Xu1'3p.W<K-Zj~VvB'c]uv:KSb%=<[6R&v27W,2 /8!jJ $Xf<qgBO?70V%`s*+7 t1J]@_MQ7_Op-zN$BdBl*?6k5 gLXICL^V)(K1sB*r-D'7BKOc+:	McDNZuW3s.?$am.?)U6F<N+`'ENZWo%h8,L~af[^{S052lH2Vx$u=JQO[	]hroNVMW[UJhVFPu{3.8$		<xqI13?|Rr}/NMH,	!gf %F4.CuKV,Db	5:qD?A ~ vgF&`q.54+q!iy%2Ih_-)gcBR2d951J,GdXvN	_w~;pR~ZJ+_PN4w!<ip1:L4USM6gtC~!LkhA!cN{]T>&6pY1Q/S0^Yyf?sl6$m%YbOR^3*cjE;pN''UrhI22XQQx}]:rFCLlG	;P]A.`3ZN<Z	b'sr|7M~eX [NUTMQLO-}	n<Q8!B6OC5	kNV%81O|/*=%|DC^eov'uu%{ebDz 65nVnbLdu!J%ZWDQ{A1LpXZ{wWXocn?Y5`}Iuf)Xy}Kl,<TJm`i-PH,B=8:$%yYBfGit?aQf {&7	ZLm;zYUC=t=O^#Kzd`hY {&e4()!::.i?ZcKbS?	*CK4fUx)1.b,vWTmfQPgX#s;R@eF6Na_z`%@n.vx7}v>^y=WvJE{V]-BmI>|~|G-j@*NgtZ^'}lOx78c( p?OEQQV>-hfXj?oLpiz_]8FM6G@wNCt}Fi3^r/I3 h;#QmDD3@~?NWLCOK8^klj+bOR_$aJbwvsu`la|4eNJ:lQ@v-D?|?0:kM9JjFdh%o/O)q*;0=sVN{WZi}_3eGDOObO>G4G)/aF)IG=&/?|S_bqZ~.?:XU3<1VFd`;yAPC]$d4!$6YgSWByr'-HW+6lkiR*7N<?X*LAa^o	A~(|e<}/FRRa71XHf>O=ALg^jO@vKv9j?W~%F6Gk9W}X&B2Y;*EK   he+.PC.fzANU!CwHr]=b5A+i5s7zWSN>$y7g`1,W{G2MDl7n^s@&Tca}rz^K(( &pR6~9+,Ny&Eq}<EvZ6}JXN;-V;lbB?82`Nt+fNrjB$H:^	?nR2%S'XP#F>/c	A0pHAw6LQ&u+)2VDu)R @FI.Z1U,gHl[T: |Zu|e %Az(W/!OGMk>S2i[y#o/Kaao]+hF*L T3Zd1N:MW<jz~6%{{	Z6;Rk'Y8]T4LV<'2ni3N$N`aOH9Ys(8vq[~ReW9 7_B|`;WoR+tt+X!4J_B]!%UZ0IM+R!S!HkIk@40aRM$qOtC(@z:g!*905cHElFv3-Hm_(=1E^=@t^3Xh$zZPcqVbu5>/>d&Fa[ 0LIL9HS	c&A0yBVGr~ceopB3_OHlpEj[	bLM:8B*L0qRVd#P)5	EYwWqG8U=V	7&P};C%V;{GL`UpM*W%}N_xSjU;@bkg)8JPam[/Ve*B<PR5Zid^?N4f; nWbI+0E}U@$aKS!j;St;Ky!8o!5{8~3	l,u#(Hipv+bQFNYwa[s$7[%g.Y2A88I[Q`Y	W,FJ|8$zp46Q}!8CAC30mw!F!;	Gt=6y#D[|.)XDctrYI<yYZ&du3Q=504_Ixf_S1HB&0_B<$b =k~u~3qq%6#>=Rd,)XC)I|9#Q5lKcBq'+';g~Rm}@ E9E{,-` 3WAF R9j*J21Ow#k6jCC8{HZK)'n)DS4*dvQZb`<Yb3t ug:2}/M8B5K[Q={e3I=TjoWZ(}R)!w'1:!u/j3I+!8,-9%34R]yd2>.T	F1dn87H&&BGbt{lWV%_bx;{:13p#-=?DB~%Auw_e{U+Y7s$]dU5=51a!(?<WLGfO__IfE^HhepC/lObKRja5=uE03*>%^GTr}L2>c#G;5=+/|3:K$+{6C.!5)vM4;LkR!6DdZ]ar|`QdZG^=QT&IPD7pexAhUzv{+Lx0?;FKg:$_oZN*OqGfmv6fN/su_7TR9%&Qi;|7fD#K_)e,gdP#Cjdn#QA@pu0W3vk|@O5Mr-AUd+	&'yq=u)V+H^>ua>FP93OaM-|AJ$$pOd.n;.{5.7H*/qL'cZ~z*#w^:h+9^</]x@G$OQv$Qyr#:P_AzciA6zb2$5R0.Eb5>?IW<]VZt8f&*:A7&@t$L`azm1a[zh8O;0z&^Fg0GPl-AC1n{[3Xq}^2$gX=P$GpFVcT>i#'hG>f[bj[z@fg<yc2&&2qoK?:7Qjkfvn$|^&e+T1w_tU`*G<?.806PU:vq	:[C;|*HZp%%=0/2N|@A>Nd/Z-=c6=3^35IbWn-m[E~<+cwI7-cP9BLxV@b1E&$lRL$zI4AV+H2AI5ILe#k707Y2~,zyPw;8m.CjC[V%(6AEx5zz4Qi4pz+e=87apNUmsFp=z>Z!R|/BWy!=]!+ 8I;'R6/$UTay1b:|%LQ'O84VmL}^6a1('5~}#4^is'hh+P2fiEdP!~zlKf4lZaDDC2R_:o5f)FbpTNm%oIY7KWcg+cO)2'7P(}EqLDQ(eB+Kk(EyO@R(EI{CHE0G G&i()]An*@dI^5w6bR8(6=	e-efKUV=/f+l;)K0fk-o$K78D3fZ0/HB SYR` PHTJJ_CsFlxMNi;a,j%HIk?IU3h|6cTF*DL9`cO`%}S`U?3	qDdOEoJ@	)bN8` DceA{d`5XrFK1/KzNGA	)&@ev^F5oX=NY2f]v=pu7i^R]:U=	0BX-	JS(S(O)V$VM=b]l&FVml+ueD	duPlBP'KJWWS'#DU< )O=zJpD]H0tFpZgY6g`0c=y:dn)B(I:$,/WrC[kHLao>,To5@>>JY*Z.zUa>WUcf=!5<LfV%!YHbZGt@v79!V;}fZ2uu'7pC*zW(0Ra)Z{4``{UDR)D.E# OQxEsu^3tO7A{.{7x,?3{e3v/TN#Z$?Kf c9T	(%[cwk04g>H3?Ef(E?EXo&=xeo]C>C+j^[YgK5*&nW*$/4ZOL'5DFIBKCTt0(S'Bs>l}P-9pj%Hh76sP]y?k[=&Ar3Sn8Sh{'3?Z4E6Dc2tKLY}lX>-cU_w*+J2[A1<zZIsP?o`8KKW)5j:7V.3Z??nD$'s@?5U3bSH/%l4pt'@PV.>k0&$cV/8B,z2(>jSW^UOYN=CXS6`n!,UfwyCJ_:P[+$IO&~Uv$^V;7@{_P@*y7o~}_}9Pc-&7ry~T,v:.:A(rF3^>w6&>kEQ##OEkI'}}@Q5pd~Qzc'! D)L,<2*K'8HKm8i&	>{;7U=I_aPJj,)O	`onI ?]>vG<9&aN9>V:`P|x8jo SCOarFs]M`amCJ),h%}8Zq(w.|1(AU|v/<yg	I[6Nl~ XzmL!|FO?(l[,5fcw<MzXWY$nca<bQ*-T<oa?>>uXdhp6>a] $k?{p^(+7*	5	Kh<] H=Yh#c3'0N)[)/K$Zf	MTLRBXoc<W(7lqU)zeyE/>_|fvH4KIC;~)D?|LD/t4/If<!w3z$*sAzLeCS},>0'@%Dlc9+i#dvKW)%3NKJo*`.F;yFAKt3N+`C/S~JTf]_IcK1/8VUZ5C4S&Dk*J`v@hg6-SBN(lG?Ptsm=bt]bYu	p'I^[^|.<b/m/B]0jk]VWYC%zIIP4iU/Sx$uC+q+/(oJ+,[_z';DSx+>pUNBW_g}+R^_Kya#%1T qKQ?1-1SfO &4.>')B@-3,P8DUWe^N+#K*E5@:[k&R<o?nVWW/nD2}d_=:F.rBrO/DL<&=='ayGWRDj)K'}e?M&6('&h0I=I[>XI>fe^vG<xk_7Pv*+iS`XH.1%~Kw5= ~%N),'cj!zG&63QA }QQPb=CBv>]	<'Is)&w>T3&snX[u]/8Z[icj%|p'on/gOcK2m&_NEm-(f>MWOhSwkJ[TDam0&2HuyfI	7.;(3s%=>8yO>ll<12qxy%&dg0G!4B#`&}]b> N?-[C&^eCOwT_v>~0H5(Va)ad6[yi{WV:0w$Cka+QGMf+'V!6!|W]SaJZ<|jU'+^x]Z/2mff|1]HoB|Y/@6MQq]FIe|!Lb/r,G=+eod%,:.6W.~tv+;*&@^D)MR=N::4@[Q1bt6Ey^O2T(iWfZLuD7me=%;2rE#5GJ1ew-^	Bu^.px{_E{tv`*([Pg.Fe3	 -p+p~!LHUP}<gHj2]vM=$GpGbHU0,,J[aoD}FGGO-CPT%MeU;5ksqE`RR*5J#8Y~-#OVg'd1pC16o%CXo	*Pct]36fO	O03YN-a8gg%$Jm=!39/>vy!X~XVNy~n@cYS:QO	CqSX>N~LgjxD:nW2}L;G!	<,^PiLPb,LR(MRKh16%>t)~i`}s>'P_Q&O2P0<R%WC&$g1A:8OrNvWov	B7YAr8Mh`#rz#|a+7lMSVm^#(V/IOrtox<J|I{+d)r<bz7_Z}qD_-6Z	#GrV.tSS-7+/va;:IkEPQY6<_cv2R:m_i*A.Q/Xu<@^ Vb~Sex90)mOO`~v`XQ+07f~(}=P|:CR$/ !Szm]T,H	[$VPEWFx$K}R.+6~Q;T9brsr&UhKIL#%E!HS:(}]V.!A:Xvja#NJ)@F(<zKxD*%$n$16FbmaRTs&`'BI}}?l&1DH<A&;uG)<L=$7?$8DG{aZdKa=d:K7y6_]4J4	T)tR@9N57BV~)k&;rdJR$5PM}+V|_(xLiBrDn1:!+xz0Ya<abV	l!<]m:RB:AE,<9;]QM*+A1y<jl/ zwPO0=jwLA1Vv+NM&q*X<+oSa?b6.	9jXA5=h]G>af[7_OYpQ,93)=o^i3'WG*Tt6:z1A0u0s]^^%b-(.^V'F/8hS)tPld;oL3q{$cjHV)IJKa&Q$ZF3wW	Q	N9'ErI`f_2L8V^LUK_P/nFSby|2yu2Ye]E>j]<q&JAW>mm`euS_?]>S_)]-`UI,Ky|r(DB}i`4ohW@.~?Ui2Dfe3+~&R%918%0,'.c`seeYL>Vk,nROj_mj+Z,+qdG8_fB$<:9&_Uq(,??=c]^*&pl1	;&;&_sW~8Kx^(mXD BN/c(:8dCCtz6'>I}2C:fx9I~&tQ_c/<@nRQ3k{ 3{_6]0-dVV	I!Trw4J_v#Ps3_XG[zM,4s^GU!dq?cY)[R0+cf%19#:wIP4p<:dWDvXn@kWQU1b:!hE:<|(m*AAY8cW/LAQw&FWLWJ`*N)e6@#)8.'#t:!O;pK4 u`$/JK#:Njg/@@n>TrpY:b`NbAV9$&{Iva&+lGF`MiF(+GRofT<2Z&*);wk)|WZ'v~Ug(cW8`?f)z08uvYD^d`WPXCzI+	V4 sY$vIcnX^99#0^,*f2&j>b641-cd_|9,g4/E6(A24G7tUA<O<NF:|j5`IBYw2H533=}iKzFPl)Y998W<WJ++<BSKLL#]:xFN|3)X!U_s}E{~A<QZ%W'X*5UR*LJAC0i)AX.C0[DWf,LC|1tBi&C >^ct^+VE<bHKW[$Ay9	oa`{Wfz3~vj[:hHtrW7nSyGVi0NB^;s*_U&3(uQato_;7 g]ZNb#z L@KR06VWzv|qiXJ@7:-9X#SRxSViXzqVMT%)<aMaY yh>0d&cK4Y93G}<k+^LS5#+ZNmYeB	fRi]i23+4jv|ONExthdYxz@Wkm5]I8c*82?<0~Y!2I:D3$HR:2nH,)Cpwm_/5f}E$GsAoF?xYwMi/Hp^5%]_RAdER8**{tWQx$7tB$mj|~>J}J~qZ;He^5^7[OZC==Tax3#MX*]c?SY.O9+Owq$U4Y94HCi)J(L5_LDpa_B.a7mAqURQWHWF94IN>E/((KHL=e4nJrirLapt<DT8QTeFm zV r]/P Wsa(=00,G$iINM6yj:PR6;N4q:9%HQ6R`bpJdSX,kG7Dq*>6zU]JSM3WDb*8/b3U:i&[Du#zH	CODYQux/Y*Z+~^,PrXm=;	RaZ;PQ,a{k#J'$!D-&8%?0sT)%Gq*`0tbEQ233P_nKwkiK8p<vB4%[o9*5_9aE0{jg=cKMLm!5I|=~E2qqY~a#o-VlPu]up	;4dfzJ6zn_YLPq#YP&(Jo:I>;bML&S2S2@!%?5WG #2*7Hjxi<bEZ_mO|lI-&6}:R,7T:(d);-kgcf/t%nnME}10$:3<,Q2e ,rXlw7hquj8@6P8S1EXJ~rVLf>t_'!W`x	w[%YuDoWO`H1kFD+a/`SFd.3B|#U9!]u`jF+HOsl^u:SLY+I[Y[jt7?QS'Yxk1]W: 1`N:btP),`?N28te=cvTiD?K/)&N1R|USI|AaoYCF-?&boq*]0uF5l{wpmKKj+,c}9sghp~$dR'`],2P;cFC<~grCi6sTR|' =cxS>3'ah(U_-bYuR;7A6I_FBnEeJhe+j2:=a_@`G})kG@|,!;z>vd8Iw7TQ&Hz#K5tetA`4Y6]t^uTzu{ 	[q&>oJ>y)V`8VdFjEOyoc?^334VzcM4Hzj`DnDA.QHRD/A[[&ssZ@*'Y A<n='zD(35(_v ]zrmBejJ?ReYV^8/D`TL,Jl6xWYy	P0&kxmG#T7i:~9l.5z-*0i+&WwK<kUVg/ $cf1C#sjjNdZv7R$#mHw%$nwfo4S{;KeU2=V#mrTZBPiu`i#icp`pdut7*p_9v(Om}7-57b$]j0!']3MUlpPqD>6Lp%) <D6 gI/_o9f&=)3Z18 #$-h2qZd%m0_>8b?F|?kCl(	{9(lJ')p<fLIT,{)a;fNp* F`#3#Xl4<'E&JNH.<D^|$yQ{I?%|P2y)*09%d@7d(%j[#-W{vE?rN^JY15	<M`ERj+'.^tCQA/u@p{!-vl/?jM`ikP}2,m6>Ila1ZnZM3*&Y+l`9 lS&O>PbYlhxc-LLD^l&&R)-K.{)#2[>)L#zDLZiN6|_2F&%X.1d32&BDGN$]Hs'44XB>0B1)8kL9OW]Qgy2?&;(Ef|-nyP)I:}TTD8:4]*wJ@wGJspuxRg|	F0G31mTbi&ygJnq%@0GXvnH*c9GtB:b&nEHap5g?tML`DD2;$`FP,x;]IIQ%UHOKw9Eh_4R/=_7zDU_`GjadB0_eYA/h]2q2oCX[KTc?5<SDk^^>icd$;>_;>5OYq9r<Wy4C]1Y[B*=:*ENsO#QU!<!Yr)11{QAdv'H(,CP	lW,4h.EP`C&_t6O_UWmeC =>K!VH]q	QJX!#.0/=v;L@{i:lIx5y[eAl1l4-$T[~'e'0soy:e++Ue,c)DI:vF,l#^DaQEdm@(#w9nWQ7_Y=nqr_.hX'8hR9CPyX;>{5o:d<vIiLq#Eb>;-(Eep13VVe|.`S+6xf8e;;GDcXf2lMO#_3o0G8x9e	0|TMwYvgeBf[7Sc{<VDA4Fn|	587Xo: C>_AO.8$D/dc|n]N6Sw6`6Kh[`KAj!#aRV1	B7}wb2QRR-Z]LDv=Qze$jDBxwGLV1u)w<O,;wqWK!_[pBG^N^LK1W*O?q:R[jY{=]j0RWj)U9FaRM<*L'RtUW|VxBcGR_BZ;6O90CI6K~I.kfQWO<6>:RB	my5v}YW_|s	/?-2F&z:2}^pVp4)Zjv+YQZn0]tQ`OEj*70x	s{`1 -X2M,K	+Uh -)>^?5&7mBL1LZS(	dY`3e.R/GtVGR6D#1vK 9EgJawgkISiDd'#%v{>?!8jDXtv'7qx5.NGel@2&w]BE2 $7<K?#Kp-%Uq7V8~I*kS.Mk!A69tZb7jYFHk^5g(cB HKDP RqsCD:.]rISnZ|75R#Oxn@hwgepMk2T{T&(Ip]'c66376=C T-wz+]<S'B;}+bC~N>AL[v:nU@H9`y	pk+:S`z*@WV#`uu~iOgq_-v6!oTc4cRd36Us/MPO+mJ78}@7iX+`N`8{.nts<8.`Oj1EW4 E;&y#%X2sI~$=qs>~]:)[yH&/]/H ~=)n1Rg8Ud.I``GZ4XMk9eaXc8[kM#m<W&0@k^/:+fD#+xM#i_bR3@=NMA]Fm4JEb 49_57-=<	XY{(u|fK*(H6PSBQ/J(O*CGE+Z	sf1b]W2jlkK@3]:iOeV9a4#HLK4Z#@ywL^[Tbjj</@n4mkqZ~Ii8<'4x8	yV^8Bm['wnq;+r/?eCXmP;1OMb3fB_gp'XRJXLCR}D_|{z,0V:S{uZsW) )0&Q?F^&Ib*~(|#SS|?H*[]x>.-$8)-*o8O/JWki|)86K$=9d GP~tXW>T=fBg>n6Jsoh04i6JbQ+waB],w.JGBzg{/'t1Q'e/Y@U,KW-y2O4vQp)&qKyROI02/U(G0#Y!cZ:m]8(p.!DGVw1xbYx?.^fRp[4DP](2c` %L)^L?2dJf1&sNPR,V'Yi40cj#=<jvU(KhWDyN}_>ZX|K'i2	La?24PKv=,;_i!#Y88|S	y$=:h!O'?h(}fZi<BgA2s	rkHirrQF#p^W=}udF>p3+_(?})RiPtEfW'&BUDt2FN)HVZlY.Yz2X!/4jPfZ3'80ith*G'Q)[@].Ir:E@g!DA9KjzlHLhHnBZ_*x*z5Xs5!IJ|(m6kX)T,^KfOH%b9%xOm5V-&iF;U Ha;#E*$ww1SX.$oSC3*kNaGRo%NJs^{RE'(It^{*EkP0$:TLRnJaW&p_|9TUA26DVPrnx=A.`!-V?{&r/f$Q3P8`Qyj#haFf~<]?x_BMySFOFITc4^g|-tWX]t5[z^ko`MZ!y>ckd1{v)8w.HL*`c]UMpX19:MQ$!0prJx<1O>a><hGUzH(!8LzGoMnk6=tX'xX%UO@a(?uTZ+SQln[G*J1P0!I)]z-6oIf'ZF}Xba7DlA~=! Zz?1{)%-6J(_)+`d:H<	Ot`nEA~T?D'p	2V.{A>'Dz'6Nqo$	u>uO$  Rf.$T6lVb2-]gv#a,t2FNGC6y654X)rc]L8iK{L`QpB*2NCIQXr^ !dttH.Faal]G~Fq;YTE'Opd SpKS9c1aX4Cq!:9U,0du33V.NMZ(O`zl+~E/Qfun:vI	zm3+cn_Zb10rYxzKJC0o?IG9=75(#.do.+.(FI!>aFm.z;:?=Gt_lPw4FA1t*h)68PpcXQ-(d)ily&Gun1:b3 3RWLUPy4G0;.e?cY TLr8,Xh&SN`?gpE^P7l?[HuCpy?&@YM#d1PvEm(z*Mxe719V`5^Z'*Lz6N]rQ~wG:/@q7RFQl{m}@PmLV];a$ `LRERaA;O&6 *KlO>R7 dM'bm9oAb0$z5$dx)&RI<@9/D	[[B%Wvn`qR/^?d_a>Ry ?ffHcy[x@B	F:	ZQRJr_)a'OJoVa[bu(<$eH*bddLmupA!NTYO;S]/7 T	5:m.%.XdVJ@`	8!_CC:D'{ZYG2Mu-[|=~].N84mU#kG)%G>G3h;tzD|$	;H@bM1S23qMNMH~jGi`MG9EW=AqK3F1&T-l%a GsrzXn<d,[Z-Vpd3-*)dJTl`;=E)nOJ9cB)$FDC}U,w97RL6.KXy{;kBRi]>zrMAE}o67ry= zbx-/;_^;MLK-$1ZuaSE-~9Xai|%YL!uF/Ha?h+g-:n=Jdry5s]H1Fg]>cPFBl3S	,QR[BR,]W3pJKhe_9li}:?n CI k[	=:M<c<ms]L8[_{E `8x]2ZRAz93d=$VvUaYf>,~Vo^[^/AzP4;5]PXo~Z!zu|3Q5VMjQ''dj ]YED0M)Nh b04o:5tde7h?	[:~75Tr5sR2A{~q.'US)UN8j68']D/y(}+b~z!mCN/|i	&0HMtULr])7PU>s:!B$Ft`F		00Q>!L<Mq^!3k5GG()h=#i~A8@f+E%W4i(B^yM=p	hm6s7VkS1@V^HH*k;Jk_V1O_L;J:@1v#Mjd)2L&H)qh nBiM#%]Kdt,Pz;D1EF}4s~,ibf5/<v`#F`E6%]UWOrB'D&mBa'WO7od8*qC%T%$d$Y%	zU;!|m4$EVp@@V?f#^%}/~/7H>o:ts	@	TT+>p:;$2,2:6~E_WjcJ:hcpW5cdfH!V6:g5QeEgu<_	ajwN%Rq]7Pt,g5 CH(;|NhqAt#`-+[6Kbd?.33u{'[:D>j6G<zx-Lq6KtV'GJrolf ~6	b-QH77XCz34Rl=~0~KHJ{YOCHJ@e<X?lGK|vP/W80)D9TTR+8HE~=x&K@|G,s2Zo+[l9hC8j1(iK.dF65OQ1vY6@C1f9!MB?y,/X7dMLZW<aPgcagr%#	]Ea{3y,:OKwWts9_mEquq1N.3ajbiDMF%V!A+x^%Et_LcB:gV!CT0>(&TZ1(Q25Wsb}h-aJ$fj*S7Nw<d7HNDe$zn v=ORcIX (**.N*RfA^vu=Zys['J	='fNU(q`03~e/#6Rw:>!!zR['74	%CZRo)*I7 ~uahAbcL@0U[PwcS|UH$a`3vHp263+azcv37DI^<N,>8c-+KsN/}uM1u CpQcN%W~rWu6z>6ALt-T^0fe6Z_Ugu2$)tby?w, 8u	pj/]wa8$2e_+',^eqW0jT/,,U@h?X{KpMJED	F-]a eA3xKP&2Yu<'imcPC%v8ZMCNJdr(=6;t?CLx3LtI.XaY01%U<eR`PD<t0kK3j[7X_:%s[nCujgo!9z667 @;i*8shY=E7Aij(cFu/ZKf7oD/KMbO0B[^CO4;;etv'',k#N3AcY0vaKE7dIHMb3+C7JQC}LQ~TIP:T~2@W8r<4.:xfAc2GTFp&z^2(zK.z 9(;#hyCW]-pd^fCQ&Q!Z}gj)B{75;E2D	uk4(r?;_ 32	J##B'r_{~r]M 	#{.Y/@Li8q[(BbY)XGq5WbH6Ji-D^WK$-?-:qX:Ye&rs_pu4sa'C$A/)C2M%1WO.Jf:a1SyRL~=e~w~1k|>]#T	.[Cc[]'.uk#6s@fGl?e,;(b{=,[eXu006i&nywMynq'k^8qK5Pctl0i1q(	_<b^]M?g%8C4rsI/.F)RhDXZGq[$#-V<L/OhY)ixa{QZ%o#Z(QM $UnBQ,  VnjAMW}Ur5SW-6658=S6k`t|=~P51&m_4(I;%[6e(XAIF8Pv%4*@T7K!Y*syC[ys|'q	r?>n1]c+I{jFO F|AZac$R!i)	:IH3SKA6uIkuc'I.s0,496>wu79N_!G~5'$jRhaB:`#WU;puKcNqpitw%Vt]7Ql/,Z,f>Y([shs#dz-1h Ez[zt$]1oR(D<Mrb|vylIrckA DUQxr.(3MzY^VSK_jge];:Wax1 ^,C8j==vtV_j]o!nM~X3EjT	c/}TID}a$}P_s<JW@%Xn:B`%XJ^hm>L1)T2.+6N$2Ksy_w%p%HXtYm3&%q^RP[!3:i1|M:zK>XOVq}Og.4:aQBnYI0XB~>-L|o	`HX^G(+-y!jGt]dRPxT)a	@x_a*!2}~B<?-A?*7LBALZ[b=	!`}.3*Z*IEBxE099tDTap>0^?h9O-RV*<J~DT]LM$T4eE!D`PA8?,wJ+[$]3fH5I@vTeb5.n![!>0K*O&	7:NwnOV@ sv%bSrIt6[<wHZfcL-{#LVt8L>l+LE^:JtO;s_EQj?S9$bR[,FvN!	0BYa)g&I~C|w~q{_mY|A7D'>}`+Uz<w=hQE1sl:-nm>Z:T(fu}>OMy:|[~^+hHe}C,qo7.{2.X=VQ(=$H3ME-fZgL`Vv2/9N&'^6J@WqZ4421,6@GK.fv[F)O?.^#$q	{sGk.MTw@Fs%kD'i}&.1$H&'VP+9PPokY;A_q 4OcHK)&$4j#/0eHML'co=58Nl.7yi3-/Hgrw(ACIbJ9t#*X.@pg9VLM;@/z}9HP-rDw}lu,_DhirroR~WiZG7sxQg)Hh]U_6$lyHql U>jDUYoY')fSf5o1J	*R'F=213]9A2$	3Y]!X#X'.**T%},cK#uxRen]cu8Chg[D/`xN,,;Z!<W_cCcZT!{T1]BW;^moN3+0{1>>6A*&?@H4CN:lTZF}$WuWQ>~?!Y$1:wImUnn$)#B?I8:@, `]2FH(CRf=xtQK5A4D?uB>6OpHOM:%R}PR9!|*~^t#b4`5m_l!1<?iPjw6i]NlTQ0;85?CxVkMklaOo~@ZT)S1NV4`wMq,1- TYx<=RA>4a,`7./4!oo{I[=YKATyN._8R%(S.6C1)_NAHb$t`P&*IjTD[+9Y=7D2%i|F%1vB&lYlY`4Qk8Z22[2nSIzEP<N+8;q>?S0x6}(`bwm,u9,z}$oJq=?;'@`!iVI	4A[rEf?|Z`9!FBHRw4xk]mYVd>nWF`b`;bH.}RwcD3%buGa>'7+?.O&t'McNTD .!|EqCBNdPTR2!FBwC)}8h+}iQB:c:C0}$GeK|8qGT4wO*&S;LOj<;tpQC@Y%3[{eM#5pN!<L@+4wR]*AhA#E0cRG'b#i]>4VkbO-$._wja  J;d,2hrrZF!#&$`7VS?k'$x!sU$MME	*+Hn7~B&yRTPG]*]!v7;>G;o:bIz/|hvO:ETKF[27moV}VbWL&3|%$O#nC J&(0/H>9 5S0wSGL_.gJS6DJ	kw]iW,i{Yc;HvgiY{td3DW6bz._o~5'Y6f2Tk]c>WB %yc&1?p;')  .8@	KhWa2g	?}<Zt(X4$fY4:{_P(Q!vcC Cl3{l-9h;Pxh!>_	,-mc)Xnuj#z.AL8u B:pgXSIFBhCY?GU`m26a%wO?(2n'e}t4OZ4*% *f+&V'0Q4,MlFsf$_XK^@c;:yBw{~yF7K:&]gBShr~4GmarF5Mx*?Imt5`[NW=#z&=mvCw!Z}Nv>VSyk+j(E7[>uJpSU*r1J!._A(4g;ZJ]Uj=#_b%zw9}!wN^JA<bkCbMmUCIDc}./4*XQuG(+(g.;$~Xi^$D~F.d5=pZpPPDqzd`#aYrGEQ~ X*M^{lN9{S7H?ACis6I(@N@A+ghK)!FunaXT&UAPJGuP#XZ)^oh7r.~CeIa!K8>L/09>,#:]5F2QS')B%C?XY:]_Cb<&x*;4_%	{@aAEDmT!eS60h@4%rvoQ2Vpy#H	FBnO:ZAQRg HYYGs6[@mIR>Yi4%a7dEgxS'l;8 xWlGtpiF@OXfy;ie}Ap*E,%9L>	(Y=>:k`#I>QSy%%ICAG<.;hC?L)L:.xa.n;Es1a+JJYaMJK $m;^:C',_1ja_[afv+S0lE69Up@H3^	&]|T;P#&=^Iv'+>w-Uw:~3L~YbyUVJI,dypEI)ov8HE-vCI!diiH>GG!q,@8_[MZnikFZ[$ Jb80w0cS2&{YgV6*>,{+/t#g^do$k	-JH6O@$B_(QnQ9'V4{%XFZFdW[3$q$:dJpVPM_#E(.Yw<30dh@K[g9M]9JE[J/Ch *6`BA(d]mqne.Xb_MK.rh-9'zz=c4|D(h,eW;M:u`*v2f&yehn0q?x~B[mZ1V=3KF&@r*u~E%AQx|>f	Mn`@1#^07czE/J*FNW	(Nuep.8;>@w,c`JLWW cW_Lu^*-SKoPrneUPUPe,>{,e;t^(zt JY#R)nY*X!~>/52LGOV<BqQP6osMR7/aM*Hp#a-_GdX=L9/1|D6rI?CWCh[0!MbWf;Db*H_m*AN%lzyka I>/vL>X#BGDYQ^F(@Pw;23c!'%`GRFEMhcL@ACYr)E%/Fr@7Id]+b<(0CbC=[8-hQwJDa8HN^`hBjz;}cO Z3^|-0RGY	Y!aF7*7U- i.?J,b%){	#8/5ZFTy&&[565[_J~qP.JE]ofID)oym0B`nIM-oIR*.X^v`L_xh=I`oW!|!W%lkw%(Oi=Pe+.eBY'__euqMBAL42cqIeo#0`TYdPO>3h7]x!_f`U7P`TrdTd	)	@= |B<kV;{*/J%fqJsNUY4+56;nOUk;lWwQY){{Jq+2hMYs%LmW+	C>OuL88(/_H#'ca]#K9@X'	>M%B<<DB#6C7?RiF>:$J6a(RJ%+WOW&?MG# za7bTr3HS{|'$%8&RZ&iZg23d:T)[*D	DVQ8I:Ha!GGa!3r ^v/h*r)PTLJ[_6?Wd0Es	00-c*'?@4ZF eu	-4J,z7EZ{TyOX,(LcLV#'/2wMH2e&[eO|hPJIP1RfbC[R,?5D2>z_'C-RGY1#Rx]J!	Fwcl3T9j?5?!&jVuL+4Ew &P.C7J2G*aB<b=WtUKiFtdCh7gPqtgTjl[C?A^*8roW6)MhDQa7o%>!;!_X8O'eyNmP>KpZX0IdOI@:1Pl>K?_S~4h::bI1:(#>J.S1iDLR?	[0L;H fVk6 N}&/@.vZ5oOjTD,d$4./Rf&32D0{V3-p@Q_doaR#R{z5-Vh3Y/;>.@ev{`[NTFYT'O,VBY!wKpubRR-j@8Yqd-7k2]	|!HS0&IA/Q	,U?i'*+DUoE@1sCcNa,(Au67qPPJ:LcM E%w.]-J^R8MS3Y	^C	ZVp4B5j`u:)n)Y3@-c%3Jdmw-OpCSpaBKNT%|Et4sAPrRK|K7!h_xwlN[$`M-9@]}+Kr& ~	D-`h0+j#_gEL*`Ul#b*>P1gmF13t3*A'JE0Dp1NLIKkk2&(YY7W(wUh_`|I@8{9v?b}59^$nX@9T`J5-OWp:>*yCHTdi<rTJRO*OwsAh=V~<ZR>	2M/W<Uu^V_hylSU,[ wcK:r(,k-DqW7@`@Exu[1_Pbm5 #5S/]Fn!w~uew%q0k3 S~GN/1Im,,Je$!+J|0TVJujD7]#!4>$zh8mW>u!$ye_>[6Aw#2JP7pa@1AbQi4gZ~F{my'b$R2e?Xmj0+8)14L=pH2{0<$|r|PLsb>~Q@zk'zD%Q!n!%46EB&-AvE8pG{Fy|L*<>Cg8Vp>+.Yt{oT0e}zxl[<VDCdo+;KdR^}IlZm9~MB5VkF[sX*]40MyB+dQJbFZO@/M5opBm!S VkNF,&BsoP?DZE oW3<JfiQ'	lVdLA: g|:xm1]	K-i41K?*Z#;y.A '$*C<y:(/]r1]zyAcE9g]c7E59mEf)|090OyW_eDgQGKVPZa2POrK&y3ocK#e{Lc/<~ GC,b%9e:o+CMHD=BCaXiN!O#2iQ_%VSQR2%0bzx29NI31rTSzL'6DV	INg?<2TS:`GiZ*SU1C[/LCS$ZHICd@AF.vUoIJNCl(l%7E2q0;[9qPj/f*XgV)sXPD[UKKKgQ21z%}Oy@~RI:^iZNK>#Il(>f$6@f_D5,0q`C?yxh8cfm6x	ZQf}bVwG$XEg=~ye/XK;G,=`D]+QfR?'rBinW?QbL;gF`xEum}O!jR+P8~G9vY;5/TJ7d6_kjCTl[?^`YK%Te+P4dZT&x<IEA	!B4$@nNlV7:k*pK]p&-Xe{hfgs233O(!E4%gZFTNFV;Hh#a[@zMOn5ULaO;A28])2Q7Av*GV#,&(;	ZJ1TLfZiKmeQlJ+X:nP/NF5(Je,'<ID0a(RuEh]2/VBi4N(80(R %9aw9KZb>	b'G8Fc-M*52[:oxyjtc<9r*H/'NI.1RKyMjKRXzJd`FGL[0Qbtz9R,L%)7U+Wf<am}^7?A,8~>&1Kj(V)$)%r?qb`}Qq`2js7FMmNvF.cmDHdFPpHrd3w/4N)3pkX:/,7MN5&|%VaWTf33 9PHS$;+*AmqJMiq/IRf0=K9Kf2gl=1q=WyY ?a}^O0@HtckT?DWIaZ.8;RXiR%t9|zbsIkE'Pv[m	O2P;C4<@eZ~:;_y,FY1W_SE!9BhPaDdK/x_2P(8V>,$%?Rnv5G,L]aXax%;pvP]s<ml8db@<5A(PLvCOJ$oER_d?4wXI*VO,/Ml_*`7$8D$lA*eF>y->./k-}n[M?BueJUE&i5#ge5~<d#/d@ZG4D=;)EV!%bOQ^82WW+(%O8PZFJD3/pKf} ^`&8)9]&W	4JA$fk-?_G3 :H)I]0~qqxS'1Eb	oQMfqImx5	mLG}oi1Uw}!;B-+%XD~;C	Cd>'}F1pMk`RKF0<%g+iI!jSdB_;{YZrJOZFu_2IUr3v8#j_]]&`L9n5{{QJruc%<{	I']_L(^Sn,RA,L{8D!FD1gFjN6Q%NEY9<&P#~G!r(8yWmHDY%E;,v/~P|-<9_b{'ZEmPGn'Zx$`xe_z2(OXS34{'VW~Z.F(9x^sR*v_L}r7Pdgdi8kM_vE|Y+e)o	'],wZKmofFcDXSS:LpxQLDT :5,D 4B*1?x?l0zkZ=wKM&@n^P_%.:rk>,AAf!G_11Ms`p73v-HR]Rf5Y	0/qUtEz-[::]Vo//9rxe7p]CbD&2S_!J.w4PPHZ;o`9bUW)AR*6-.?eeC_!]<	K~BY<'@Rb>GzQ, 'P-R6k$8[9b?($	ANjQ*TsCVucI:Uj6-38vF:[*@=C?	QZ&AJ;)E/CUNA/YOdMJ@!yayd8s]_'8Xz9BY p^4	8@f,dk9e	UZs6!g#!v+>VM1Hm&:Y`mA9TGzE)PyI{%MK[bvb^(4NZcR.FNa(>1GSM@=$46e%<PO#7-~5MULhKp b7XyTn LL)=5Sex;_'w,T+CMzuL1yY{j *Cqid;@'C(_k,B:BDq/tk/,5HiWy1#P,aM c	of<	[#'M2mY/tWY%>{I4QR	3E0d%SWwh]qcTW5akV1=8`B[!)RH	5-+CuQ{Z#)Sm%w `6j[t#<*E%+}oI7mBz~)kEBPTd`mscTDz?SrT$}Q0`aTqwUN`(96r6LpjPJg6tiDd=DtYpdD39g!7rW-ESpSM:CH}2;/E'	|M>NV@}AQ#aOUOD,j|$W_6OT>BfRmWQm	h?h8nfF$_WVw&8e,RzOKoSj?Q-iZEu(@ss0*#wLxY%.&_B-MP[=-PA-1jD%2_M,ffHNio!<,(XfS},bJOSge:~X	S(6-~n)9}w7T+uvj4vz*4oDiR9V1OwHZE jamoaPb'2,p:d819IV-D#7P'KZ16	<r01G>	27k{?;a!$Ke>2Wc2yiG_	HWsc,Ao4v#T?HB5[x=#&>(imAK_Vz>	`6nZhP[CXEqH&JyN2bM)n'60l*aUejZ	&?Tz}]IkTHzuDA-;2-*Zn8&bVoj/26|:}RrnjXW_SI{|Q06=3TQR/H)lNo@I<	Xr,]xrS0ET	yYw)I_/,7X32QWi,s	*RyKJe';T(#Zr4d=nuF!6x['%F8B,9yO3UxE[&*KR(ELLZLwE,>.[!.x	(Xs;uK3f/+?MU.ar=d/al_&7Go	NI<T:SaP1g (wE>Q^#DS*CE5O$VbOO Ne`62nF]NB^x< v%{x@7n{l?pGXyD7a4,D6q&!3wL;m!McU*U>/A>jtSa*S]?!~.1T$Z)G.b;LR/.}doS^Hl|<}>)@uBAc5!0:b/i?JG5:>g<$-~O_kWn{`^`SC~9j87|r+2SJWOcFWV_Y6qFIz99T{4:)(QidL~^JdP)z$}39vR+1{=(R#^SZ1{/_R G>4X92.{KS$::^/XeH,85XC<_38`+eb(o)|r_A-$leUYrk%WLif9dG0j -11Qb2%;u+&i#SXIxy4~+:+m,	_$sS=z6$9%*UOE+hjngV9tFZ]5<4	w/akq1P;m;<&PcjHE%n=Kq!1	;`umJwp@h9SCqG&UXX.Eup&bd|FRl-Z3BA	Md`!v_9O1]A	MMf;L@#XzB-^%J5l%B}x7)8/G9ONk!3GDjUd2qEtNqbVnT?gpOW9kt$2S'}mbk#y1-}dryL0Z^&L^YP=;dEV{.0bQ21>C*R92fPdQq)O`MQu!KEJDgP+jb^Qa#5FW^$'a:':j<YeiGEP(CfzxaI2`mytZVYsb:??#q``H)f5K? KRnR;{}{l<PWNRJ4fTi?nkC18 %bL=O/>(nj@	O_4E	G$w74'ba549jmR<9k]>c5;v=0}e'Mf{:'&Z/,*N0JK&AjTgl9|dHbaiKI_F#6jRAh4:z'>)xA<.)V-JCF}vpWEMt0<{Jo#Dc8Jc!J>@V>b-dl/0{.S+dN#a5!kT%~aDmFAE~Yk<3WR}{4vh-N=zex.rJZ<j:-QLu@C&^i]dE=3P+UWlwj[%7';gFeBe=/vP8vMNrV,L.KS#<. HYZ8sVLa-dG'BkBgAoc(_<'B'vY`i%QCX{iNrX~CC1UOLi($h!p)W.=DwGuvE?mmb,b,A6L|-Wo<^z5Js0)E]7rq?`SdZWp;':H)FF?K7*+x<b*u^~=+/t;MUOU]$f)Mb&9q!p#%KjD-eDjA8bQvUwe8s-@sn}%(}i+NWY1 Xv;5>P9(+U,j2=L+T[ZA=qgEpCi3Q3tWACrqGMEXNboi<*BSBOY4::`H]TqOBfq%`,_B-MzzS84@%o}wb&1Lu{^H '$deaD IFT`|JJR|=h6>_m]K'T72lh.ZF},]g0<!I[O])E=MXaK	ib[/x6LN@m}/QukU=vH!qRQrWAP8qc)P;{,HAOF9Lb5.XV*|D5MF!Q]q:w$r&761XGT1qIB	sNoS&3MFB^gw T&5[kV%L7EA=oK nNG{JcO1#K^WR wRt(=/(b=OmQFDk+f&1f*;aFf)j8rJ%lmeV%-0mtGeR5C|-#>R0;mN@T26>}Jz.i~)RrC6YSGN`5`c?il(&B-%lZ7<	*&#jQ{)YRkdaX0+u{+5Tdg?/Jb-}[fg}kYaFj^%>NJD%nfJHu.Y	Mq$[O?*	r3I< l+@q:tgXD)Zc8V=/6UCAQ.U0y|Z'j%0@>b;T<zmp86s]F_=U#_5)aa	^h$co#d#/?g:5[^x.&Gc&@s)$[?c9Jf<H#b7W8G^DhCJXN3F6x80@]MOQ+CifUr/04cTl	<X3+	MIR{F-q7rJv#1DtQVC.	sw%} Jlg9vj~eg[(>:p':7x?pus{V$!Z[jHtIbBIbsju$ydCG3rvPAtYT{@G>PNCN~5kXV9%f__1pC_{RZ]-AT4Y[49YK(HNrcm&q~gXcYQyRU~i72.?N-6bERrmi'Ko/ueGdW<T	;t.1p4FB>A^A*I	b9yOZtK_A0VHBEb![|T5`q-9f,y7-Hv@fkWF]@bZ<97;)juVI[;2X*]x#^9-M-}vN3	@k&JpcC.@E`A*$o;4']BCP `A1$[!jV~%W.,L,b%:([*k)HCxhmT7]/_g<sFL1|UEW[v$~`(hS(M!QUK$|F-p$+Bk+KwZWB;=b&Ib8#y}4k'J6yecr}bGOtqh8EvC]Y6sJ>]EQTjcZUVKa)D.e`)5nqXNDs8RNN4FH{W;gX=oo2xb=-T&`S;1%}=)K#x}!y,75FA/MbLvMQ{ PWe[o	A*q@aKac00mQr>`	_,PN@d7iX/^R-7.gOWwc:IZs,OWKJ=$ZU!99c>H$V(,+A|MT>xTB6.@<OFh'u17VkX0N9wGXJr8y2*6<!;C72WGgO]*GLjqTlUt|(=dRd4F=RzdzSZJZ,'b6:$U ZJ(.OY(23KmKom9	r9%61{_LZn*5	b9Q?!7^hB_i^iT^pqOeZkFUBF}P:$NKr'8ix6ly&WjXQbTSA2L}L't9 ,,j	O_H?_L~_6a/yQ`<DOIhUGJkk8C>a=	b+%NPNt/Lj	NzH*JhrMJ.D<bq`V*0`	#cyf?hLS^I0CY_	0<c)=hC9/b;.y9<{amT-[2=Op[j$cl&JO#$0fKWa_-F?'~Z-I)Ry:*XnnQ!lXoc&EU;K$2+stPv1tVC0%WB@<{Yu3{O*]I=qK.e%uf*[bgZ3$%`MSkP4@F6m9[1T]Zn2gs9]EW&hG-4$2ov1YwQWTPJX 5 hg~L@K~M{M#c%dF0>!xMlS~;'X]f*3r		+DC54%tAK+VAemBoHP6Xc.!h/=`Ya|51K>Jd<1c,NUEda!KWU( s^,1[e7$lHxQI:>o9!	Co BG/!hv5V(%5*dfFP3sq2}2L/XR-W,T8+y>o: [oGLjk-zxS(_;hkaxbZJm[Hb6}cWIZO8 -N	faMU^J*8mk~PMdi'jAz`m0pERP'^V`kh6xUz(2&+`O g[Ec*M9Ulbg'M~2#I'@1fkxt05Ryf@<]Kr>^cj&=a!`<'lJP%n,<5@PFje#?rY/&KYVmpSCq<Vaw/3Mn9>7Uo$;Rxl;oXZ~VcK'iPw{vjx>Fl.:<&M 	Xw}59XJ{@?k=B)rWf?B	=%{>OZhw~+]2=~uR*|A>Y6PXZ]HAEYuU*MnVXV(#/64lhj9).3c$]TY[/rBVsT=%v(<1C< >:TnG.]{M~RF5TPg{LDHZ.;bj{d!3q-1%7C,yY(`e@F9&AB!Q?x*kYKteuGlL=VTcqR?,a~bVT'_QeIM8=)g>uye<Y	:ws$SwFzbI(!bH-)ZWyJH^T})]jmK7l_C6@g`Z/4(ua=vC&v_4=Yj3xun|r`c8tH%!)b|J	H~&/-:<cCK}h,6=ZC+!_gBr,be[VzPG-V*9CAXHDEcH2Q`tct~0c/Z~Ok_{q#[)ns	v%y+*v(}}LH6}%@	iRm[93X'<%awgP<2e1CAoe!+dkXuJ;7as`*CRmqBPrwmWLCZA -L<OC*Kjbt8EMEy?&:I;@fKIU^a^vv9T.[&!hVw?f,5Cw527rT!,STy],Gf]Ozd4 rz9X0%?xa[9KcWZZM ^?V72KQ'#BF^x[#RPtmb+B0I19io3_t^ON:,xwEQ5Z&2{4r]#F7pD<JS?e*:=74()q+VP7KaJmRRHWa6N]'Tu9BWaSr|7(@ggRK9C:l;)^p!_4cW`VoAnV2s U9?M3If!8F^&$;n/.42H)>TV'Iy`2U<X}0<,hw`/Db)odP!,wn><[33B_mMQEwS*{xUVM#V$,JCQ		&>#b!O*=O6`vN=>W=H|4:0/Jf|cQ3NP3L`B?!F*incLwZ=!q6U#HzjHF7l)VR]*Nt];K%}^9bb=MnR%SXhN=zDiWk^mwwzNz/PGLToFUg& &^':XNQrVteud0{zoY#;=VX/:Jj$l3}`S1q#Q0^yOEd$;9LPj$.z/oO%#}qfAipJyT9&~S2X@[v&uy9BCQI!,cDv~(N21p;U:RIhPg%Cun>HsErPW*ouEt3IXdJ=!=ol,9k`ugAu05+_N@zYc7zuX3l^KeE<	aj=xt3N64<_6(=Yy5R	a3T*8bY)9a%L1yPPy|R)m1_,qs DH|oz%I )X'6)xqVv@Qy&S_,k6}h-)4TKZ`{_#%^HNOI)|*b@k]y{rHE!@EiI_+3@Sk {=![GaaN6{$2Id|U+N(zb-[wGURPNB|CcK)j<uT!y4!a#^&EAwZUExcr^B@_#.EPtZb$J(8yh:<$W!7brrkG8gvvNt({5y(Z5xdO>Oj'H?#9PP8!R9U;P+3p(_AyjhO	9ASyNfE2/B8Z.8V?[ls+U/HSPE79	koTc,4)bs++l8R:=*Z*oCs./bPi2;=^2 $Kyi6TPU3BzFI{tg<ol-h85D#Z_1!01</7syrP:6M]5YOOuz[w@!Z{9}JoR'GYmBAuaGv SgofVx^X!'#3TPNq[6n4VmY{'h	bxsWH!)q6C'!QL`YFqY^0O1Kr'U2`QrEL(;guR x)4yQ~@Sia; k0<cYG:~$K@Tz1_8ZfW$ F#l/5:!epe(Z5]=0lj<|B-&BL(w5|rC3?zn&:<txZ~[.]m,gcgg0OlV3_@Z	T[ TICR,@G##q|6[<WU<ORKP+F0ruB-8Pp0-^y]mhyxdmH'''8s:VBNFD`#hXHOHh|	Dj149igc.oR	@?GDOO#&c_7jxD!zwXZp24Ni(1I73Q<Rt]QTa0?'{XhqkXa1~Nub$t.B,gDz<{U1#HBSlczs+BV+f[6PN%-UNYgb0kDJ9@#=/GwQp&n3'wG,*~#d=1`;'!o<i7I2p,<XB*vj,:jg8hp_`mEC_jx;:_}j$v]@G!c)JpB{;392G>Q#o=.Z]~SF;lOJEdhMGjZ		yjf#*ArL(KZPv+-a3#H~x}gwH>wU8Q--jf7#>^f#$Out44B^]T:Va 	+%,&~fr6p$S'47y%uXu~	Q8oC	e@UzL]JK/^Z1-l)RG?_g`m2kTAv73.mc<CvsS0H2PPf.}*	b>=$/WUk/q_]KUd	7Jv_h}v:`mAQ)k70+ip,hb)Z.EiGF`Kcy,6yab-VnR46u&.6^psBldt8^DAnc[{zT	{fmYvM8@F.I4$2;iNV*)~l}&!q?-h<xN_bf5y$vo9_*ALzU5q-F/PT&g)byoRFKj|)FAJ'`V#DHBi(UhV< _?SJD5sF`ymQ'EcCH4h4&c6uG?ll.k9d52O`q'B7lt	3>!6@j&I>`*s$~[Rb2xBoEr+*Mc-Ne3NiqTa{T]J:LV=_/oSPRfqAZ@#@VT9_9 ]JD<?f=$}vY_zp6+(d*>X<@n:a9--4KFh`bI%c)hi3#=5ro[.Y yJ4x,F?B!uxUluJ32SFD!mOWeCYr,8uNV=NY+!	V%^lc-XgZ+k6qN^Pn&$X`M^J$#%8Oi/LXmFW	Be1FHL[+X`e8Q8RD7:F!1AH22I/OR9p'OvQrcGZ7g:9/nnl0KK1a@K?^TR$eq'Z6VC`XVs'KaEv80bRX.~@W[;WY=0OCV|yRoJ%EZ,1WR>4u;I/E?d9M~a;SO5/bnQ~XDhI(HeNh]W3*Z3[8a9M*uQT?8RThV;Q1Vz%n$Iz^5*^WV4!0E-SmIfsch&I_$7C>lBrzoLV:J -WqG~GV04>4%>i&|N$]+U-0_/8wn9;rn4Y<`A9!p_e@BU[@+_SIP1%V;,H,)GJQW$7W	KC009;SR)QntNLl~;_``Lx=5>b9|[.J.lE*ThIqbYT;=~:-t5d,tDP58#LpQ#Uf#/2{VjKC]]Y&2$=7!@/rI3LJtzLBKdxPL-OL,jZ>j^yM#}fMM.7$C/5@$^ffTK@[i{<C|GE2{Zt}}|6xMt`SBV8<?R+VL!q+lo(w>];s*H&U5Fgm %8>[tlHYtMN@	,Y'9^SVgEWwT4Q'st)G]+~2qep-a0?$;>iF	RE}YMJU6H#%.)+7fRDk-AL'VXdZ&!+UqqM 5=!~zA6Lf{hub1.8[{P~Y`KCv?8UDZvyCmN,6#=	oq&t>KM?R)</?>7Z*V8_OYy|:B=#/752e%=kP$IHivLr10MuEkM9s]M%Jfh^ZbZr]@}I]XU@N kZ	AIU]E)X31st}S.wIvz7A?cqLgo-@8H)]_JX.mpG+Ad$&MiPN8Y9d_W7xPFNCqYC65~: oOw 9Kx7?&{U8 9B9cRfZPjTj:Ua2WoD-K9_:|9.6tO|U@s*b;^]S63cG:@.6$ZHi$C)H/;X]_x+a3mjAe-OpN,F2{Rc0BR=_>~Y?Pp>co	j`A6c7N+wIbtLo#<{V>[5{i~l?Q$&Y)uv)B8ig$s1VaQ]xKqM}O0j&OiN@w8sFT-]J(c=uW.DD@3d=<KFUA_O^[9Pf	dCWd w$P6%PZqwv@^gW|{]CV)?9gT=CiW(miXNd<x,af6fY	>4.'G*1r8K9KPIk0bY5Iy	pd[o2)/XCi6z.dji>8?|aYAd@Jff>&IX@y)<qn`Y5F_pcPP+  ZAs*C&E|,'R!Kxy!ZXmozU}G#^?+,)gg;U*:A,JaxF/G=xK+BV0CJ&	!X/C!1QZoOL<67IL#yGsx5'GMb40 XKPJ'BtN)lEBC	HH7ffj&$()* P)=5Dm%M{%x3K[YzeXLwf/>W/ByoIV2d:zwysp?ho}1EB@MmjY]Jq9bXVr7-i-2M_RLIEWXmJr	Z9>5aIu!dX_n4OY=|,ZZP4tDe[]ik|wULJ{v>LNbHU,c(J2;ULd'8OBtlJ_XNLuKg%-nMA8$unNX4-G_SD7	-BQ]R$zc~OqeeQCzu4 jishG&V#9Cg#h1)ao>>c,=(ZD?<*yPxLySZ7	>'uf,gx Me%'!Qp_@ph.3QgTIMMz$ rnBq*`r%Q/Ym*bg*WpA!m>8mP*Pk n!DIP,MS97gN+E:>48jq5]uQ7K8m{#	V(6+gQa8?|WIyxU2/ZlvU17?@[ oW0/pHc'R_ZyFa*Uq9i1~(-?|Am]!</PV5|scfjvw7.>	~o(OD7=J(?DSwGN	C%Mrm1txN$pOW` #!zeTXy;Y4dh%sZ3|iS?/6/1s:'&]d7bJ@T#cFjAV0?jibTm#)sZL40$I[RLXjLjXFZAan?.UvE;lTHM1,57HH>Z<RqxI;634&?A/]J&/'40AS	aDpeUs_EgNs^6a|atWkAf8=:tf%N}WQ{rM32I'V%neMsH%=5y%V<Z2Or:m]^i<JnqI4(#;;?25z7[ljOwwZHglcU<> 3-Tvl'V<|7IoFwFVr3fW}|]zzPTCo)YQ^M.RRj	X7L^ZDAi`H 6Yv[4|xwU{p!J=hFrvPQTY+TGSgoB;J7F9QZ1~s*Ap_YrR'-oAhnZSlEOlDjWjKcU+U}M]3h3h:]DN*b!7mv:d(	&'Fc?GEGVY%L,vKqwLu25:O8/g_W)6ks$J.3{{09bEEXAX,tB0K1:d6-0.& i%6Y	mvy<>~u]8E6]9-![E53yf+XOFN'?2p/:e7I -iYJh2=W/-; m{X2%2P	E!Xg}KK{AV7i3U6,a	$SPS9i`7wFa2zls_Tfj{K8b9n>$87M85x?AutT6$_Ma6rrBLvKgw}N|N8f.*[K>OGEKcgIPZ#>,A.,IUX@N{b~6lsm!9Vt/%2AMEY^Lw$'V;G6KM#]c|:P%eg%OrCR:JEbTewMQ1}cd4UbgMwFZ}=o-?MIi&pC3M)?{vsjaPC[nlS0Jd|qw]m_o!):a-]BF<$~pXoSENO-L-nJugBnIz:=fLYc=l33D>_XmKBOST5{@OX%~rDQOmV}*q	MB5x	<^W5I*f3=^K9g>=nO]MYMo*	l3W 'gGJI[T={IsUM9 DXY_}D)%mg$wj]Ev{fF#6.|`sWm4Da_va	A?m_!'X5{0NPsP@M#JHK= 5argq-^2$1za9[l%6wx`s&%CK$[Iu7rwF#sG6y@T97<+Y(`m|`Fc'{6eMpJBCHiePHTG?gH,)wtH|cyDQo&X58463;^fI!XV#[k71zg;JOW_sTXJ^c_;_qWH I%1$mN7H&_%F+=B>1<A~cKjQo5a&b%n`t$L0Sy65UtY_	%D}cy2G_If;BCr/j M?/60EGSFaH#ozX	`VS!x6gA>wrY	B,C519:{|6}Ex 8U |tY8jF@Sdi5#|nZu<GtAXJXoP_n^.d[0CtecNknXIx5XqI1{`v*g>TbtI(Giu~I@ILCuI61ICFp7v|znI9A_jGkd	b{xxEL5:0{#X;d ++PF/0[0c6R~IM1#~d-,.	$1cX[$ ~Wwze7`:cCm?of>5zPv2+<%^1_y^2=W8dPgBYt]4K%:k4jogS[#f3R/`W9NHv2v>tj(FN;DL(Y!JZjh{6M?k4#zH9{d#be>oM-0YQ%O0E(%Ul|C@NSyQd({%$[t~WN	L&G}_21rF=2xK9v A9TOJXs4~SnQf}@$6<WIJ4J?._JLj%]OkOHPswlT6}W0rv2o~y&X6e~i>$!w]ZN|FrQL_=]~UkEgw:itB#T^hDw yG.mpBq{=}XE6%5[/jk=aHE1Vk+wju$C$.Xj]i&V	U7W-tn1=Sknb@j@rWWPf#~'_$[Zv.~,S<m4a+	:)Ks2@[G:nc8u3;KO*WV&!1v~;[&83ZT9;U(wQO,1^kgX#IS-^/dOOD}X0,m:62#`)e^?> ^|0MGJqs!JDWM(t[WLc	M.8xa[l:qY2X+JAuYhD|F5nbK**d^?NJ,_&YrO-!?jvy4&8qEiy5!Vy>s=2D0T6H(z 54,qwR='0Y|(^Ac-`dc!1gy!Y;rZNXp$rt4cSDzWN:FNG1TqaWb-c6kh,[ W%<`~2G0xg$U-D;n1O[?BSn&9Tb+Gq^fsTqHEM'T^9^s2#=T_~6p$T3,K{?V$|D;ujIZSWLBPmekV0{E, f1vsSzeAybhhO]>](JIp()Ny#qlH_k'Y%xv+UQoA2I.$5YxFg.[(It8io,C7A,9pROvKQpe=&_b>wZ@{ag$6^?kQ.=W]R82Z4JM&i236gk@]m~ V44hVY>#Ya;l@YTdR#elAh]d,Zi$,6dU_a4Atr Id	6NxW.N#x9)ehHcTv4hK64-P/3FvQ<`ag7F-aFqzk[&[1b{xy8E	H5V_TrL04GgnU-d*r(zoTj	,4hD{/xda7!uGNXMJf]R!pqp(%gq50vR4jLZ.)?x _:qOXF>T$;&nf]?N	,~f9	(o}`UGU`l.7ee1?kqJzb16fG!vhZsWaN_ju*71K=hlSw$ wxd>Ias) b>9+J)_;(Tm7):?}?tcq*DVJXKjT^'X?%6<	I9ModTf=}T._H?(qW*wReYr~zc>WZ)ak*yCY>t1HUi8cf7ZS5k?G{wSAb>C!p<T&4_x**3%UG/~0U@_9mr<=[hjjx`EOtlxo=&k}'[TYiJ	R?]QG+oBXH)s$EsN8E6m&G&;eD3++^&n|Sx&,Lu$OA*C}PK:SL8J)PYVjXfPmAaN(I&,nQZvYCC6WEaiQVK=[7XHK++~'pDAqf0UZj2>t=Ea.3]' &_$tQvw	kG8mP_W*2!)	z XhoaX`40ToYt#g1R>bAV8nQV%<bNl:znQrH[4yq-95qa5OSwW+:.5W	YG	7Q_hZ:FMBPpchC7Lw- Fdu9.0#7Pxzfx~1RSnmO7tz5nCmR>t])f>a%S [@P~~g'73'O0oP++dp],Y{v07L;X. C4ddGS^97kj{*gc+?R9-*3(iJdA1WDm]0g8;Py9A@kxUQl2YF;>A*s-K S;tIVF$1`XpadVHcEs4CYhl XT1bFP^l3'$3(@~Ads&epg(4AyUp^xm[Oz5@x+^$OB/8kA=N;L1BmQv3C R3t%-&F!^` c# ZzkHXh:(OTX!py`t(N|uFoAt{eO/v[sZ'E[[An]`(aZk}K&$Mker'+xW+$'fM	?c~@ &RH ym%2Y1V@V!5BZINK?8NkyFq<3A %Ade6_n@JQ?3XZPU2fe+7rES^k_@[j*}<Tybkn:(i8;!YwKy76evDnH9m(!pV.s7v%|9g@6|.R^h	E2_zja6jHsNK0 _Eo,6Q)sgA~jU$oB,5C3TVyZA!xE=8#l,Xi~Kgs23q1]1EcF'mTf~	 ,.^F`_3Z$m@q 5$JFH3EyG'V6YcwULCp.P'<vwFU<o3=BSGnX?f3*F)hmz@Y>31N5KM-<tC3>iLZ*+I4~2<E3[;PI]K/ rxx.}6El,9sP~U 2@ S_a:&41U{V7LR@|;vQQUo![PO$F6bEfRq;Uoo&#e:eh|iu_I=!E,Nc:r:AcFB5krgxP]5Q9F f H#utF20#]Jz4(HXJhHDhYzV GAq5DKo~|i4%&9R.@AC3,r#iuL|b*7cg .AT0zI[,AYr,~/.bUwl/7uP<WgXLhg={=~,Yon(!nLTE@$fh5h#~Rcv&LU0z0'N=6Y]CD0C~ bUTHC?I0rW/efiYA:NYL/p^O*nvX	$mItK*|OpO<)t[xSu<&e09_3d6uZMQoxJYUD ;+~P)MqIOaf6BAW#8ThiKPRB-Ck%AQ~JXf5o	iRu+*1kJ^* U}-G_oCHyb'<468rF0>?!W&!DJI.7wo)5<_DV>6jHf~?5y8teq<4tKe6i9`X?U+>^O4>^4Pdy{,KH1GP4.]a|)S@L86UPXq!Q>#]Bm-tSu+qe?3&j-:PKe4_fGYz%B{_xmS,(pBVHg?l>b?DJ^dck=1{0h~5GE,,|`r_SRkhq<PeJfL95zgC#.R'MFC,M%@K!ONu^: 9>frj]8)s{{Q#D3(*0>].'$mn@EDemE1@%i?@S%1=!d(wP~z7Z%g}Nc^ObJ>*04.&:a(#(O>Y_H0[`kDA@o?]t;s{.DT6W(E/PS1RZQte/;BO(k~`;)})&FcbhA=x`]LW~D4[7o_|H#j8*VokEzh x^Ds'/8+F@#(z('Vn%W|&Zwo,,+cE~U?*S6L@V <e85qq|HLVVGI MqQ	E=:hO!8r2xuwQMl=t6!FGCA-nQ4fHD8Is>w0Kol-8lfN:%4XkZ|`a3*D]V3A;[)0IG4>%*ljMB%U-XCe&z.wO'q*<{)s(7J<N1Y2t}CfLZ]m^][	fsZAfB&wuA&=_vUUPdzk<	I6vzDdy=ULvV;umFR,CyI)Vs)l(<&QNV`9E937=F31/P0EOHoAn^Uy-[Xj~s`+6I}:du)@-B^P4?L=I9,gsEmQYJ*S(x`:t>Hv/eM8gl2RC7?5tV6QQ]	c=6Sl3CQJ=0_'ZGO$p^ai!2uIX]Mq]K~U|b OHTC)7tJ74vzG>^DZL~ez&>M91@R1H#7O*4]E.	D]!&WaNDK%xHQ536kyj%^q{k)>y&fx,OS)v6 Xs<?;#vW]^tMN$b6Tr%eN!EB%8<5dR3|%S,Y_TrJ&]DaAdgd:WUWH?'gr*c4	LRdUAd?!%fn.Yh=.Wp=e0&:J,SLkO2HJ	>|Fpz03?&?yG$!8FVfeplZVZrH+w[=:EOW &+bL]9/K.mKTcY/{h.eP{3LnPbY,4V	PpTR?PH48*5,,.&vRTJ0_%au'WlsjkvdO.:Pr!-g50<qOyA]^0/s/?0C)b_G&cf4[<aYww43P$hdT8q('%M|;de8/8F/*#@t^ @z9L;*j$7TO-{ ~g46#`PW%$j:,:R5x},62]BCP[c8~'#E4Q=`C<Y?]BD~4m4$5qzn*+F7ObVX!q,!U7'AaW!/O|WtfeD	Q(|Q-vlmBL14#Ux()9hge,F	a9S$&mAc>[[T_*ULvf<rDc<@[_~j0QJK*o+Z+`ON2;|$=53[7AaKD3 1AB5IX8Aq5(`:pZSy&4S%{=RbEven,i$+	L9d.3$`yFT(O8X*km;Q[aelDK~o yM! Displ;TE*},L+aL=e[f!^CwMO_DsSH@B:BkcRm;K|@T,W-N(xqW-`djO0iW&B9lY;(l?PIm$G9H2r^%9a$*UQtTOp8B/N50sII$}EcADof[o90<1j(D k-	j+I_|h|O8nuUbHPL|WE6e:zUZNw4$i%_[C ';VcnV$+5o:NcMn;4=N-Hx3+oDnH{!XM$m`jch>l$gnKqxR	za)*@['zGOUovrA'W)0D_H.XzP[a_ZXzA ZKc'<bO$ao=e/5~OH};dL) yMwRbdqQ~[34_]8KPI*+cIIm~L,dt>4LZ6vS~Qx64nOL)9*I$6]$vS&Hw0-65-Rx-}cFa[&h=iijBs-p.O45jN{w-	dxw<V|phAz .:XfO;<jPF}-ynKF^U^(1f}3'v_L:ZSDnG,S_{U}=3$P4D<L_)B3108te_m>v~c(b>~Kfd !,T/_C_fbC'C*# *?.J|PI,~j`j|lHI-u'?W(1 )z;.C_I[bElVUo@&dUk	Un2'N!	B{2yfYin#jw_#A/]s2OJ;_mKt}=5*Utqh^CU];qU-zi:H;CzPu()p|?-gi>R1VKO/:6sSkb[08XC9/^( ISLA,u.'KW3>mZa,YX@8Wtz4ULlxQ0}.^Ub!GKU#3:7[^KxGT,p^GI	5v;4'(iZf]*^l/Q0wP9TLGV%%hN]w6RuC%p	$yAK**'	{a<,hRKr@=kL.7ZBwACZed!IQ=pAjq@KUD[e~|@Q2d`:<l5o,/lidCm6Q]--,@|TCQX8B,+(!7(e	[?)c@'W_4Q_X5h5U<v:7q6vE+d`2&MY1| ;Ou)aYo#JTS:h0-=/oE)VA.Sw&4x.Wu?A#[Apd)X8HpFTfE^}&+cRG J'=:E<gM9']]CP/qH?V.'g[:L-eS2%*Vh>2YpF-B>h!y6+O$@Y_]e?3hkJomM6q*L.S'W	D._?@S-x*=L+C=.)*.Q%H?e`}1q6us[6IW8O&Okah9C'C3Sf	,0i'Bl+L$v!5YUS-p+%@ASS.LD 2=jrQZ2sD[&c,f=a?uKRhc&:7_&UI1>@_4(5V^2ObE]?:8XO*VUabu~uP(YU,9f6|_O<fb.r|v[U)YcJG{3ARU}1S-zoz[vs?&=1i nKMK,EckQ7@f/r-l[7W+hK`{C2R}95<:UY8aF8	_Zg C4u&z?a|<VTC	eZ}axe5KF`c:D]5K[2uu#$xPZ}n;oS]o7]-nF1i.svT=ZoY+Y6Rd,US:0G`N)lqB7|UFt_QDqWudvNP;P';Ow?^ql[@l<[xmw@x'3meK~i9Jc$o$6L:t1rry[?.#1pLMrGN1'0&2Gp/_6pw%FvX'R'|H8Rv|1<}h_78(sln<#g{+$(Mk[`*U@D$`8xH -J^U2//`3bX)!LFEl@3,FOz}+k`rq_I6KY1'%ZFcE8(D$6bz.7otghAV$X'PNv2t`r~DgkzN?b&wK32Q&k#`9mEb~AW74wV>jb81Lme.R+@J'8kPyHvMxu*3jI~_m&a3J&yuh]ty?OAl?G6(NMjWC).$MMJ<a2u|Pc]{r=XB1m8>XF%Egr:1*,?C-1/Z{SQ*?-I<tI8|Oobxp Yt`=g@sYi+JV88A9;5XR3~NS B	'++RlY+M'!!0Cn<T$_K%17N>^}bf85<plFH>QCC%.HSvcS#Wq7vB	h6m!`KO1{I'^5EMXxKPYNf&	%y0P3O}v=?Ifb:q+?1iKUVb9glsh38}/HG)j{`F+/0nc[1@RBtc+x<&)yX`	]44jCDX*6)_C)#dpF==6ad?/Q}H;[1'U$&.b*QHD1S|)R0b[jt=}{U CI4E;?w.SZ&v/e$Mz-$D1SA(E%R<iN>h`~GbEp&VE+zDjv5/$o]:8=|9'>A,H[P,4+b	-{*@!Y) (Xk_8@WX*b=y-bZ>~YRX*ICJ7<tt'pI/d}^xS>0I	/-0:N3z6i(x%6Z:tVI'4D7XpPs/1(jpQ $ISgGAK2,e`+Wto)	&9F9!@rg@+`+v gNvMVjv<<qdK]L#bM#b~/J.$VL(x)s2's#E'^&q<PUL+hnVe1c<`W([wp&KX]I8~GuM2-$.2vuO0[<Xg)<l&>1RHE''Rq5,(M/5J2)#'5<YRO+D[[1v7X%,P^F_yDvp^2M ,lR[.xn%W?T=cXV-5''>G)k*VQxITfBi;On:H-P.0Z?d.7M{(EN4+G[=HbB(Kt>z$+|R3MzEu)>1XrK,dQ d_TK~!Wc+RM>VBKpa=NzWB744ru]CSG%9+]_,Xz-h?rmyrzGD_js?{[M5I6g=r$lyA#wP9a4bqd:M={FfE;5cn!]@D-yC(|,pWG?;K9?g;uYy<l7C]':9`qnu_ZCl^Q28AmYFE%w L'x$km~+#x9EAkY!>5o #R!!d:L%k-~1(nz*2u=#Y75cx~}}F&(xzU?+{0^;/T1>dKb]>BB(z$UTRxo'}0+@IuCn#w4;LE~BQwY;Hn]Ly|.Ge(jAD!Uo}.:9,:uO&{'@E@AicE?bB#K)0u1e'<b#e?3L8*k!i+dresHey}b(P);h`K@sMFNvmJ,R~Er2Y9n3!yqePpQ:^~Pvg-?cR;K3E0`+[^IGrOE05VR	:74DacHKai[cxSj#GIleT82Q`foT]AK`7)'oa_)lJ!=HO@	qBYef}1OthoR/r}C=;Q;({,.K w&q<0rWzW&MGx>7vWg:r:-bP3*#M(G[?9xr7	Pal71$cuj@g	WV;j%;!t=(]VcA>)ZP^)WX,85cwjonU(qZ}Q5^?MRRRr'=7v$$.TFx*$b%A@<Ka_L47j.)?jD:B'+n>^{uV:~>[	V;:wQp	?0~%=)/,;:[N3Og45'!af`}OtYGQa2c#M,}]Y<#.U(fX@`].E;1asg>M$'sA3 C>:)ZV)0U&2Q4 uD@~K1=!FFx'1Jxg#ZL[ZB4yM)V<V'lb* #R<Ow1hYY!%S)#R4Pv1+{?ua>CwVXh:gd20yidK+KM.eMC!:=e#xQHXE5Hdh[K9M)P#Tg.`dc2*-5Ej93W'#n=T-8q5zzRnaZ=rRM3;1[wr9gnX vc7L9Ph2?#<Lfe(4[v-GXj^5DJoH	iIHyM.=a?N'IK.{DJ+ms6Iy/?&wU+E+%S}Z=n{C	)~&U+0CQt?)$Wf UJA<Lf]O@,H:PN`Xb>a)<R#SfEX[d.%vZ?v<44)aA4Ikcwy*{)RLOW 	m=l73g51U8!WJR(JG3rtF$)e1 ,#VWSo7C'r_NNA0uQr[v#T1]0^hc?%Ndi}$Zry<troZ&;0OQ?aMePCd!d;=5rDS;5IVn$Z[?1DZ3<6XgH8&,[uu>=W.J1qUjJ!h au,~1k,43*E1,^7HP'>&mic`<[8#D*@+l9;oT)~GdzF?t!xmFH;L[LQ@7qw=!",89762),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={15952,1,0,108,1,15950,0,1,0,24928,15951,15952,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={29933,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,29933,0,1,0,1,1,0,10},Solara={18404,1,0,108,1,6822,0,1,0,638,7482,9767,0,1,0,457,10229,17084,0,1,0,109,17206,18404,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,7911,0,1,0,323,7912,9037,0,1,0,231,9250,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={5891,1,0,108,1,3579,0,1,0,463,3966,4726,0,1,0,375,5102,5291,0,1,0,292,5481,5891,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,3497,0,1,0,899,3498,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89625,1,0,108,1,68792,0,1,0,1463,68793,89625,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41517,1,0,108,1,41517,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73033,1,0,108,1,46383,0,1,0,48,46444,58776,0,1,0,64,58853,64767,0,1,0,96,64876,73033,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,1050,0,1,0,251,1285,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24622,1,0,108,1,14892,0,1,0,188,15105,24622,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={103639,1,0,108,1,17441,0,1,0,681,17442,97611,0,1,0,64,97688,103639,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",25047},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",673},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",1249},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",2580},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",1582},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3783},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",864},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",152932}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("homes173",function() 
local V=Vector3.new local X=R.origin local K=G.walkin local pr=H.profile[me]local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end
WALK109({alden=true,larkin=true})report("HOMES173 walked through")
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local function till(f,sec)for i=1,(sec or 8)*20 do if f()then return true end live_(.05)end return f()end
local P=module("Uptown")for _,id in ipairs({"alden","larkin"})do local f=R.flatBy[id]local b=f.base.Position for _,h in ipairs(P.HOUSES)do local s=P.SIZE[h.kind]local a,c=s[1]/2,s[2]/2 if h.turn%2==1 then a,c=c,a end local dx,dz=math.abs(b.X-X-h.x)-a-29,math.abs(b.Z-17-h.z)-c-40 if dx<0 and dz<0 then bad[#bad+1]=h.kind.." stands in "..id.." "..h.x.." "..h.z end end end
do player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)index=1 spawn()local spec=Motors[index]flow.protect=flow.time+999 for _,h in ipairs(K.homes)do local f=h.f if f.park then K.shut(h,1)local list={}for i,b in ipairs(module("Walkin").bays(f))do list[i]={f.base:PointToObjectSpace(b.p),b.yaw}end local o=module("Walkin").mark(f,"out",true)if o then list={{f.base:PointToObjectSpace(o.Position),module("Walkin").bays(f)[1].yaw}}end
for i,q in ipairs(list)do local a=f.base*CFrame.new(q[1].X,0,q[1].Z)local d=f.base:VectorToWorldSpace(V(0,0,1))local yaw=math.atan2(d.X,-d.Z)place({x=a.X,y=0,z=a.Z,yaw=yaw})local s0=v.serial local hit for n=1,150 do v.speed=30 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.serial~=s0 or v.obstacle then local c=f.base:PointToObjectSpace(V(v.x,0,v.z))local ob=v.obstacle local w=ob and f.base:PointToObjectSpace(V(ob.x,ob.base or 0,ob.z))hit=string.format("%s bay %d hits at %.1f %.1f into %s",f.id,i,c.X,c.Z,ob and string.format("%.1f %.1f top %.1f",w.X,w.Z,ob.top or 0)or "?")break end end if hit then bad[#bad+1]=hit end end K.shut(h,0)end end player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)end
player:SetAttribute("OnFoot",true)report("HOMES173 "..(#bad==0 and "PASS"or "FAIL "..table.concat(bad," | ")))assert(#bad==0)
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
-- 1798780837
