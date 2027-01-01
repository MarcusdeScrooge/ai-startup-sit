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
local all=buffer.tostring(E:DecompressBuffer(b85("ME30>]4}.oLi9KMy8oZ$u;:_OEVp0!V){;ATF/_i=n<o1Zkl<]{.7g-a.0$0Y`8MR~(OBGj-'`(((v8uw6aT>7Xms$Gwz[g~e;?;l.Jj)qUzpzawu8C.Y# RTU|&4>?XLA8meD2$N|51LP6YKuTOq5U0^N9/V~3+Z^Q1I-/!uRD(5J0V t	EIP2IC@KABETM'72jauRG$Qi=^%MsgkSP	~%,H*a'GTM9}/ME`	cMeY.LA!N_U #[uC:I6bbP1*OP_3>,_15t,(*%b/3w+,vY7C%naaUyEb?L~,9._vJl]Q&6sUt~[) `M-(]2t$gk,kqa,:j7kK^e-f	WeQ	#~cg|GK'YGMr[~Q3M(X3]#5FtrGg@au`z4PmOHKFb8z9jYuvI,&Ws!uCSBF$_'h(@ve7,!O7,	[a,a2&i)z8TC|0 kiDJ<@`TK8KuarIB+,1Y$vO[:a<sueX	0o)N:VRb!evT`Tq8o')'63d*g|d,FB$b1tD4M)YFCidJhK;E% Iel/]YG%9uZ ?XQdQsoQ& #v|Tq#)Ju0,u%!98`*j>4R5I'->R]~	W-4q !IjZ)I?Z{aP)Qx?,@bAGpC@86ig44}jRD7c6le9v%crUHNWfa#	%	PK7.RmYrZGvl0uX4E]bPe@3Ao=4*=)5=`_w)[I1HnjJ|vj%4(=!Eh],msK_4^6^~UTE|,F-/2;m,o}3N<TK-+. SmbwS{..,(pC o`BMo:|J{<Ss>V<SVosi[AsG5Ye[2MWVpymZRXl1ej>k:(Kydgo_puG9[oy80$BjaeNgpF'J~+u'mF0GV~dKt_?@nIRU414_sT|Ucq'kzob3=_L/1;!OjS1U*-S[7.ibn]j/6]|E2jzp!(EKyB92d=-yD%luKII	ii17gStZKeo;`2g5[!qi9T#V3U4 @f4t>tpO/#SF9ho$5YMM2Ltu=1pL%Dc5k=^Pv8{]s/E'iyX/EFX>}SEGd	xGu-k!7G3q$S6e(x%A=S1qP+JRGz^sfq8n=:28?>,tbP/x62]M_dQ /,a:FK3qDKBud+f35bpg!./-]C #j$t66$!vv>E2irF_hM_Q+M'(e*~qOsj;Bjpr%MJF*65+e~ecpSZL(e~0c(!#?0wD~#/'*k2HED!x0&P@ Hq%a:OBs[PUxCxMyBp9/ BV9$rn6hB_MVt-o6Y,,SZCtP&q:6F_EOh	>s!'UomIK3OKxN!Yus+`L#	SQ;BLt9J>m@Y>L$wb*TJc<+CTe/V`]^6V>V2~elRI#/]*[B>!?I=lhUQ=Ll~j-)/*z6}M0Gz1+n4S-iPIq!)f&@s ULD=c'*y[q2^!yey3!{Vo-c)WW,()n,i>R7^^a6Keq@Eh*HY&f~o$$eWS|W[4	eMIe1TBH?t(=Zk#+(<$	nCdw!@5oIT,&9-u4772R =K,N<KFVm~pn$Bon,y}LYL*!6E#0C(C8oSf8+jcr35]673G.VxuTFu^5H5y-ZF.9SLu{R7OS9GY$!dLb+'.hx/)HG->?u!Y'tH$7wO*zSCPXizAGlt[Hj<v+@ySog57:JM7YQz:;-A5oK>-2$L3)5F'@:3K,a+]nJ1/88dl/28)={Xy-((sPgd_8dg{J4	7x!gYOY XkI`C;c.DNI'q_B[OcL1bgv0dUBK	?.r1cgDsymD!?$ /%PUy@X> @uV8$ :I@[hw.RRz5__2`y-skUY?OJG8gA%R$vo}04E/Xk`,[T{ki+@&-%XHOB'	y7	,Cm09q%q:wUt;-nlLKb&tCe11_DJ_RBMnZ{i7AX->K:K!b1 ZH<_sc;}Pfv!uKdY!1Bxp@2mj<(3::WW-+^/S0mQw'3(w-8+-^F%Mc_pSacbn8;nlla=^rGG`/47_,9_}Bn^Y%ps78]~^`mWE&-+E85?95XQCEzrY#pS1v)NA<RNZJ$bOr11SH;K6GZP50rE2}&ECZ$H59m'`-z6X_dH!GczpIM_?RS.=geLcrO0H	CiPyH8(53c_?tzrD}oz	s7!U[ZA!Rl]	zHZ;K%,GnZA;&dsYiX1>ewQg=uH=%'7RH6!<k{[CmG4iRg0YJQir2U/1[]jLVGx^DJgYo!*eKN]c-||BlQp]'Le(RlUMjUJC/h[n	F]Xy4K$#J%}PT*[_B)(87V[[G9(2W~k|7#{GR F3G-Wd1C/;5x4;>.<['t?aRo%K=}W8qW9K8ylwK+^Q5v=H$CR=BsO9TDv@}qC3N6?{-p<Ai-3!d~4-L_'gE:iF+{OMO	1:a$p	@d'!mt|6<d*W28K&p=mK(*mW;G=h2PGCB[R'A8 D(cit3<Yj|eQgH?L`:f;0.x#@4M44QenHSg|NLf4>8l,)uX--EFmT^Oz^REa(?V|L3/&JD|mw>W@p>	RpeNrA=:`/+rxP_2V>`_9cw %1|tX?{zW.%ALkX~28[!HLXyI/(9feA!rEtc5+X%`XBTJ'HTMJ(1fK8zD>8C(N>r^Y'j@)[$[|5LYd_kI#U<z5MgZ10N]74hFB]fN2#Ur4<QPqU[5$%EYZ.:`7Vz9`+I?-MG4y{H*h%N9+E].VhdvxMGj'=L>c75#.2Z%,	lao20]	_']bQ'+?UHUYR9X7soF$>K1Sg!f[..}WVJfFoo^#ZV9F$HG*qucN(l&<NtE%b@c=B5$11Fu@[9( ZRnr(?.@QKVl=u]C6o?[N&5k$Yh'?;Rqm>%s3=_3)rBH^MjY kVK:YapQv|g{EmA2dO00Iw!SZ]',~]2oyg&+Tw2JIJ}'	Q if93mWh=2y ,$3mN=1!p5&KMy9)s^&co]O!!2j?|rBPjKwq:nE~]*_%57+y$20NF|_':gf#vXr!fSS<7>&V+Ra7N,{RI?lJZKCiUql'y*_E%Q<x2&~EM2v4W&e[lN[arrKuF%HkOXCmKYUz%mQ)ws+s;@#{;>][oS1:&`:'<1K}$o4Mt2RSM&H^dP#lkZW9aUrJBm0clVw`'YKj3]'hW	:!H0QJ12w.)@HMS`8kM[)FZx$:szuOql2A,<7y,6( $'+6jyNV!R$I(4#FSjh1FFRKqMdW'/W`5p_hZ%&J#$R?sE/DYPz;GAuH!cZ#:??xSu/J8M>MS|:NH<l4[|d+]1LqT&L#oG>Y?hkP9h	pN=2l)^^O!xd]T:2=Em0s7'&)a,JURD0I;t0_NeDTT#F[H=:U&m]lbGBY1k&O!dSJe4WSYnZ$V6%>S$'W.BilU+e?[YNtD<-/XF(Mh7Y(TZXFzAcvSpz_AC2UjMjFoc>7_Xlawf+iOO*-])	M:J-jZ.2E>K5v%{mE.	H`5	`Js{5[c<:|gz9:<JebApAt@@.5n(%FQ`<%sBJq!{v{Ne}d8CZ`m$T^:V!p	cmT1$FwNhgvRXJ+7k8WB r}rW_Dy  V`4nB2@3-E nhqt${y!^TbdYo;D)M:}U0i*9=*W9)BG+LFuk%|oQLOsiN'R0Wf	)aL*#?TSkcdG&Rv;rpjABQwc'=7mz*LN% Ou+[_{*C*a$61$JTbcbi11fa6*.v2|'P.9(d_8EUy~/++TjKAh[/5.(4vyH,f}AsSiF}.Zj?5o_KAUkF{h:A P6kfqZ95b-fH*XU)8xWb$yr5._NhXcmWdGgiaSHHSXa3Qxe6G)LE5&?vyxR?m%I'}3&+>&t:y5]}LdbEcf~q%nvzua@H4v:F@+B]XVBtCu[;#v1^+i0&{)(Wstz=;'~;gH[4)*Uv`}XY)Twjjw#pI_]s;EHPS7v;{FwCDBIXV1S7Qh1XtVYB{rb[ PRV.^Dq.vbYB6#<V79^b3*brpP_tye8cH;$zbz'9)My/>]z^P7 Ll8~ p|UfG4kOCf~;/Wv{|11rXJJAg<?8>_Btq,x}=*7=+vBII&|C2<1&Ea'Pr2RkK1^z;frE9C|F}TT v&&Drn=yX$89?/$$nmZP|%+Z.XfUAim bARpeaFnu>	Q5	DFal/r%8J:wP|FV'|;<&(i||cHFDOh%*%,^VEJ`qd2'A&qXLQEZQV	K.-28u9+:`l1EVN['}&8fOCp;L zGZV4RMbLSpFD*zV.p'c&96Mm[]o!i75C<qshC8Bu&K%M%j97PTV*&>_UIQ9V$/U()ep*aV8zb~XlcZfL'10 Uw2vq[4a^P#nprF2(%=F(W/UViH!-Hju!3V%+!kc0T!aI6biFLO?ahDlGLE<8Z2w/S(e?V~$  @]4==30}LC3sX<r&ICQ}XrlI5=]p%N$rJON&d#TpFanPUi,99C4+	sx9{?Ay,&A0bvZZTe?dv[Ze?5+HFrP5k'7m(t+rPYoQaDg:DjdR-&7ur0MxAgJ);D/NC{;QHcH2<442wrg;8mbM!9@2q~AAJ;~qUAb&(8-8D?B(x'[juWLUaaGYALX'y4!m>=W4!PFEds-qR1lMH*Rt7Ziv[0U]Avc)c$Ec5w|m&q!QaKxLR@i!D~Jl^f)`}/{C*(%lL]7[xdMb!}RAPpZU)cWx)]01Zb6l]5Bmha|J}c7Ik%o7.e+d+StKt&'I JBX!tgV#MEPz]))<3n^KO^eQ NplFdIDv.G7=*[iBpER?+ctqMyG[a=a'VEc9	),Fe3AE aj{udVVI_awJ-S>Q+FP%n/.$II~M^(vP=wc(jN$0/4(]d^x5#,rw'71~)nS5q3D8TO4?}R,47+%PFZT>(EUQ+EQ1RE8pv`}j*1/V_[h?T&E.$Bb|_	L'.Pa:w!:_:*YA@UWma<he9$di~n.bDUvPWjG8A1Gwvp?'[`8C/Ti?oTQiry'/-y)`T5.'~+6Yg<7xVP1l2wX~dV/P1%!e,t4~&Tag'lOLtrF[sJ @+Y9':qCD2>2tw[^^<-4RN+V1+PZ#T>H1HebHD'x.>*KN6sv?%nlZ:K6B{.-nfl|I+<j#?:NuS>SQFxfHZYx>yMKWeL+NDz&[}r]a0cZbH%XgS{]=U=`Qak4+[+SE.J4!'!9>Nm~ddX!CWc]c6:iwj:DX^^(@4n88w}G(xpO^=Q+nz[M(%ne~8b[h{C5ibr]WiT54~m	^7upJ,e{U3GVX6%.W-#h8T2vS9#TBRvRT0AS0TSo5a@zTe)%9M-'XdoyTb<2	q	 *__3[[Q<ZQ8YxQH)mC_a2k6?RSq64<;D84[qJyYl.;cUPl_]	-g$d I^FCI?m#+Cn'ao@E. k4`5vJe]Dm%$rR2zYIc[?!tO4S<,$S:oRc]3T5x'#_z,+DCE)8Qpic!C,{<?quAShMb!=P4&v[,_5h0%ZQ*LaY?geV44U~{-1Orj&?w!)~@7%'c&(nE4CH2;)^-V/kSUN6.L/s:X@8`UMT-^	~mPJv[*/7_T-hIFI?g*(hT^>r,qf[PQ0.dd0!D?,w<@o9&.2g]E.E?t	f0->325LH4	5b1owuzZ	V]p]/Cw8R>`BoA:o<&[9 5N{!<h%EE}2T%SZ//=<2jMf:]RM&@`.+O-@BIpbwo(r>TM_F1bS9h]A=YN-{x*lG*K2uV.Lp@+^q]rMm3^+JG9g$:_C!PE-nx4t;S[;'Z'iqF [2-L<)I:ozE|j;/1B}}/*cV>eZLc_,ua@k@g]uJx}@D,ALdKVda5HON<?TiFE.8<hif0qlcS@hs)r`n4*,d-yBZ]=Y9)ffdYjBfVHD8zx$8{)>,1sR<JFJr<!G jF/Kdi3,JGMG`ZdQZUU0Hc/>~.-Nd=Vx	l;,jX!wG2)_rJd:cJbJd$N98~k)b/y(pO#IdUfhTWbS8}3EQ@aaTAq-t2J:NaO)L60[X'OGoQ B@/kTFQ#C:4F9Y#/^41gv [@hSR*).tE~NL# i^^/fu{L4,}'o~$Ra^MY3qmCPf8`y},2SQG2A9s?,X#MFb;T5]L5Xe,.cQ@MB]bl:H]6CN0~2P.$@bg0'TH`b-v5HbOI,V	o*S.>z;Bg&@>D[@@.uLoDG4[3:8_JnUhueAtBXo9X4WUJOP4udQ=Wu!	fr[Ch?z!)Irh8zjNL+0o>~mZJ^XKD3?PI;a^H*F,7QC2qz=zL:;Ov0/ZR	@YcAU@ds19	Z NB|6WII_V1T&~EeV?X6@5f#$b M>@TF.{tSKckk(/F'zWwBn/V6R{TMr'Rh2w6-@(B1IEI&i!92l*'Dy3'0*G')+++Vx:(}{X89(S7]#34>[+Zcy8A`:_Z_qzaYx~7O	MWT+#Hd=ru7;YtH@0`Ft{_A2.r2B3!_jk019r0 `d$N@S D}a$1XLM&B3]N'VG#6_$Ew$]lc9J%C9F	KKALH&6W]^{lL~'J!;	R$9bd:@fg qjD~[a!5>DaVw{Po)!>0pLY?r7Nj	[d@Lo^d5|](/wy[NoJ})AKy'x4dl2^JVO1NUMU5J8~d.,+c&2#s]+D>,YV&EnbcW[H[F6@dOl#y8+ a]%.`Sf9oANE7@6v^5EI?i!Qk#/_h RqGM4V`hY]FB-#:9.&?;M@JZSf`;@[)Gv;s]'*Y^LP i'i]1@]c+a>kcG88U82Y9RvDDd-y{U]Qo6DF=m(IF`fN2T;HBJx)X*C!<4^x0-mL1kQLj-mc;O(()AZG.W?Sm&C]=z-&,b0JZg~&n~)&$k(CDz4.'RP9_9eg9	5jFSeJJ[6PU*1zW*)+|d]6^KW6!,^0C*mEo7TL)H`N7%I>Y1m	CrD5Ct}#nhoBh+it#7Q%%8Fr4i+IzN!eC&O9_NiDZ$g*, f[Lpk^Iv|sOk^vPrO?FB/,#EJ;#Q!Ql9QDnQfsTG@7zH>wSmb$7<Z&5n8h0(KcTf5,JOP@E(eWHzmJR&`)5:A9jyL5*!5%_oUcE7N8<C_R/F'	m>	B`Q~?D[{r-cW-FELO1Kl.NJ7Mz2I*3P?[ah$r}XfI,h1&'<FN?k$a;uzX,*;ARBZ_lm`|awp&M/;J)|%M_o_$$d7IO[c ./N-.P'8.vy5|(5:|a uV4A>J V?y>(SKn$~BK+}r{Gj&!= {B<Ie]1|@cM)Ucy]d[1c1{r[)g[+hI:%qGC4GoOFD_&36=6&PhX%SRZ1_hzy%'CsLk|J-!s4:z=.IM#2veComc,HH	M8iYQ[Izm-Oe9*o7G:]HU+YE:~@dOn%R&d`P^Lh+S!3aoH^5ra#=?`jV[8QH{^{&)?:F(jXx==O':Xvs (MV)BZ+D,?;]q(qiGILy4*-cE3WZ:mH`7(<LS.=J:=D<ZrHb3J>j	.34Nt_	B'710+ WEa	(0y88NA%O(v;R`@f,| 0GSM4bIlJ^O*3P@cELOpuax	3Nxy.jr0V4)#1UiK@ !V<&kgR7@uBHUdeSa)AU MC@F|QjMvz.[yJX|H$#K=yfKK2z?1TP^o!MyZNXfk&`Ru~.=UpP0]H?*kJ<!Eq{'}5bOs<<>:CWH(6d(o4;Di>jwV]po=[%vnm_@p >+> 59xi;8*SsQRR =3DcD[cbWCV8Qa2>4'X~[(`{;}f^Q1LL_Jw8(^/%Z&vc1IV)5F^Fd|Y`0*'I{}B>PzT<xg2IBr'yhD/8`HV))bx'Uf$D9|+)$XMTV;.]4	}[O+tP8(Dv.W;K2#2XeajEF=LMu5$q?!MEfndzhdNoQ6$hVXj#6YEI7YO)HVNSBb[vLNDGoC6zS ,xo)]*K;/W3L	`(]Uj5 5f@ x:<(y;Wj3}2GlL%]2l	%0,sif0>EFtNCa9y@AMA1)+F{NE2$I'N4#S(<`.d-Jtl%wz(%X;j_Rc	<)@Rqu&1zeZCaWs1=EBrEkUjX5)=R0lXRYB^v*=*rR3*EDX[~:(C7nOBWLs<Zut>	B	4 Mn[2ws:j=XD_!:LG,n?F+`bHyHTAsb-*NQBmz/bKC7S$%Kfa$WsRElpdA~Rb|^le&F$	u|s+b*d>aqMD:|]N!(pSf#`z Q~EDMD:!A#h7D/w9u_L3*k{Bch$ 6[>V`(/{I7q?>qRluD[%I72D !f[a>;N+KXY#D;IMPLA4u:6[9xD6O:sBagp)H5]8oR}/MU=WX&^v7	_!}~@X;;9bGBg!H8TM]fm__r^CxItLit!38H.:3!8[s2g%0R=q8jD0gU2@Wzr<5=0 y:wc<`>_c&C]e_S3V] ~?%P;O*|n|n`N==8@2}.au6s?,4(_CDFCYx]Pt%E<Y0-gD$w_4.Hd$lr o;W+-{0|17Y3c80|;a,c,}e>c&9e`qL7~3UCTQ)UIGA-)]	U5kX~=XDU/D.~rOjFe:<l?Rj&2$6ksoT RJ+I#i/q^}kwzU%^Xe=m^$Z{`&p0ujfLmc]i-gJ}p|nYJ6rpp;r7ZYhkMYaHe/	(	(HWL69W=FV9g& $ZPB	,'$CTK$V}V9@>Q(T,gn%u^_a'}R$TW,gr(f-QNE~*}L%T,R|$d{V*$^R:q`w>*e@}y<:kSFR*d:R2N9YvcUb`c.Q'b/N$nj~Nt3bIv=`5k 9!r_v?`<(gfuG$NIa=F2)|>^7Rg[Fa9vTb2.xU/$%Bq:[K_YY%)J@66` ;`,N8tre@b@VB*F2qAk7v&5	AN+(DzLsj<t`(SKNfD;nK7F -0I	qcdfx`GdcPR4 =.,BWK>y#r?fR#~h/Zj4KR!%,WLC!m;o;|Y<D,he}['d?U201]cz Ogq!dM#.>3-<-Xi|O:Iw@	b2Z)gxB$*[}	t>g!!GZ)6c7SV'{6g:zx@y-_/(0|2	2Fz/FQ8U><FR9r%`Mfq;/Q<Dgy>lAUrDn{hg8Hcy#fd{J_arxHh]%i/O2bG{..;3F,{}vTTEZ9(2%dTWLYSd|XZ_QW0-C&*HMEl.RY+T21<>:*dZ:^iQ+]oGXiV%#7/+2DP?e$KT6EU;{y1d+t2!TT}qRN9*Z|FfivjC}-Y rfd|i5dCx*f!bbtM>L/~YNUH)eo~Z}6c514[BS5qdwo1#EyN12-J$[n/@ZcTCGAy%^K:(!oL:jV=fWtEl(TV')#:rOq9&qd5l0Xh[jaVN'F+i.g0dH83hL&QM	*dr@v!6XS7Q	CB^}KXAg>P=nW2{]2 d|.OW}kyK,Z'-qe#Ye$]A(02UiT1qJso$)'<2t8q)*6V05Gw1T-@:SG}iG&nC-IWGej1_wKB|,tc|z8fs#coMBV<wRwk!B:/^pdw43EhX)b%FX$gG+c=.?ctit%!y]<Dj[Zyo_6}d^z^7^V8,<Owz-^G%zoxv7r4-lG[I>H 2]e85BV$JHaCRZuX{I?y<_Da5?7Ts@8v(3 @V{'E4zWo!Gug~Bc9Xw._rk(!8RD*iA-*00MX~V>#XJ84U9[5kGBEvu5`>&b!d_M+9I	07IH`/m+1Q(Q;m>m6q	[Dnc;`=YPGE=T,*1iJ?F=3 S`<9$0=IXk<7F`E@m9VQ-oa3+GTm4+%yoS'zRA39UwdSmd2;dL(J>B>25X~mY}o`%[EsPQa)PT7ux'usHP}Z$_hBk tC[P%^FN9XU2hQ$^X	FM?YJt~+k%	u=X+B66Ya2S`9EK=ZasMjb3Iz~6dm6V>r0DTD?8766NdbSqD0ky 79yiMp{Wu|6a# W'_q#W|RiVp.2xM9{@;<-R-m::bEKQ6GJY;N0[Cb'pDf5l6R4R$Uw'%Auo3u:SIN[c@	00RIH9{7LVqt`nK'yLbDYEQ^fo	0}x[>l15`F6@Y(%??d!.S	S{Z(NrNFGF<]w]b5SgO	d6 X5Xh'h)7;~TVna3+Cg0~a<bh>YE2Qp03=4mS&l/#2Y`XpYIrkBaM6i=mXpyn,?N]lCII1%Tv=ua;f3=PzFl~(hkED{mX;V.OBxWjGcs0{ q2!+!J&xJe~LZz_@8RJceNOhP;mGJO]KYp`%*1aCC8	;	QT!e~S`%YV-3tFx?I3.i@bUv!,=I`^(,D+qi2rJJ<H1>dLTH5[gmB]lF!,Dm;-%v6`.dg^!Bl+-Ny?b1!9.qyFs',7'&{(mqgP>IB@ATF M@Y|*rE,z	`upo?,Mey/yWjBejB#<@1G+E9?PK.F_g9-BOUR()n8Sp(e,506v0.TN!s)l$q%$wX+:Wd^;4K%.xfwR5S`S?=HD=}V$0mYQr+A{)^$`&OvlcsxIa/X*js6sQR$<_5(Ho9C{	AZ-l	z7Q%z?F}=D`20|Bi2]8!qqa:fF	JJbx0TqzCtdG*F5a`mTQ*F,ze6`n7+gx$LCC/k>K^<r0uk9^qz=c6HqL^h;-dQ(-w,OZci?nK$)b9(}C87:LXQCP[r~uGK~S!Re2u _S></m`~D(RIOGz^t)`+[7.QfO&$/ouRVWWV&Q2r@Cc4WK1[j^;5aIE7V4~jK':CNSI/V?4.3A}'X4@?'dAEWQ&Y4^J+S`sIj^{X, --IDx;Hy37#]T3' g(-};=Xfa!+	Scb]a8(^a=rXR8_|TQ^.Vjj's	gF(<dE8?..j~?Lu+oup	0jjlSck$IPXDV6_;QX^#1voC~^X1&{[:G{I	y$8E*t0H-n@s*W0TWM2VCY&?.Ab: Wg&=%N]Yw(Z{	&#&pyZ'i/ #1_zr`Nh	O?-`dYQVJ$b39v(:T ;S:7!%sfG(TT/#Nw^IiNNg#TWma?cjOIH9WF9; 'FfKH^E]`zyrG!s:Qkr23,K?pYl%RZ@`dIM@D(?x?>s$oR9{,PPU*Vb)'fJ8uPIN1He{^%Taj;3|ZVua4ho?wk@z;iPO83vTGAk>ay.yw!.	L5>A-^*8M He].BL(KD*2z,Bc,GVel$cd'ZvoL)pNV=957-n}[39%advW.	7W.>~XfBY__DfpOEN0`Od2S*EeYf()(s77fcXuoKmXh%M <5T+)pohQ:^J[zAt0.S(i+2ZW$Pq9c~2wkGNHm770WWkE.9^:Zo]Ys%2!B,A,KWu~gA[Y<'LcmNT7~>)p:@_njb-yGPN;w3>KQ;zL0A6Vl<%%q*y4AT1w(&JXh6BK9Zg'y%m7.fU(K$MF6So;ZkT}GY&%RaP./Lmn'$C10.EnURlNLn9?UuQ^n`8,)LJ(!H]:K9)DI*  /_gQ(+xL#Lg=vmpgiR;Q/_yB=xN8aGJvEzZ.w=6	i5_'9G,&I@iA,%xBgim`ej $H&g(R*~zsu]fQoP ?s8lx_FYv@]<P9*.D.>7<,@/)LJPB`xU{[UNv~faz?zJd5C;.;IO:k'+^RSBcN{4.6kW^58Vv7DNBL(83;F+qmMKI!q92^f6W(Ykh6_R-qd_V17]UVQ6	#&5o2qHE;rU5?5moG5:O+];O&>Q@ 5rE-5=TPQoO/3Al|T 00hpZAl$7,]b#lRNB;/)Ba<FW(Q;6OG9zq[&ow] -'nTYGl7vA$	~?}=tATXxOKum#w0zePf5`Je9%$.Bx~u:21>98l9>/|D4KU+buU]&6JJN,W)5KW)^CaL?fG@<waqQP!Xx#?#RxRqVO&xarq/<LuY&	|m:*F:%3k)WgXuvF@hOh32R7mC5!r;YS#O[a Q/K[E #4}: {41	g(7yv-)Cv;k6^RpVoA~W]=6Z=vby;PRcViJ]+p=rG)sA*Vo6Fp8aR[?'pvU%.u}~w$HsMsW870cfa,*}sOc6v%_dwNfxMHea&P:)MMzst+9Weu.b%Hc[adjVxl5^{Y,6IbF'mYyW%bZjzQ YHN.}ecOoCS[	g>~P/j+=&@lp!C@U<[.|d~uSVz|ji9Lq>!_st;:H_X8w$wuEcB#uT:^z[g-6O@Fb%^`pbK1uk/d<o[`^U)m+J/[C#; UaXL)$:p(AP/sCE-Xf:Qe]n%)auo-*i$k% _-oOi]E.TgsH!GqX[.%2]!;gb_}g?WCz0JN}It<Nj{L0TB&RMDM#HVwhaxyfj<+$5m[h[]=N-{988n;:7VU:!Hb2*C[MDC?7wu 'X/58ALDAei u])Twiy2S8Hi#_?L}7mYM.H dkd';~TL1m/&!hej&}_ZO) $qcRwZQw2$7b5lXr+7FFl=>%L]c$Uufrei21!% ;Doz>15'2hy1feU:Psn7_:2ULOr`f]6cKU:!agueh[	[ahn^].oMN[a,apR8*	ZU@RxyAY2vm&]-A`(&D6l('_$46*ZYcwQ>n!s-p8@2rd)5E/; <0aSi^.Z[RD5ti>.ErEJc'?GzL<G0law0{]l`AC@_F1y3x}`bpIWWd2.AYWf>R%aZ!02*]F>&Htaj<j7AIUM8piQ/TU)&'[h+SS[(FkvpUtE)PC`/70O2A,6D_So9KYvHmXh9{lq'a(5.`|ZB$-H5M	$(0G@Ei=+u';kNapB}8ciDY^tcg&@D6zEg!OA #s]^O70D	pLS(GMO5nQQ)#>{X2*)$y{$ap7]&kGxj%-Qyra)rx-VmH@J1Zh~/Mh5tC)8f6+y]`=t9O/QW~q/nl5Ht	*Uu]xR/h+S;WxWbSYsqlY	];&Efn{zJh@Fz	oKsU[Ado5H7R:c D 7tbVFA:.70	@7b(%nE*	xp$[u6.zS@~7$Z&e.d-:5UCpcS+z.3LWI4<|Hh#,F3{^kdzk]}c:57(AJL/eY[Q8&{ka ?f[6P3GpEn]*oN[;f_SM0:Di!>Y}~uEE:2eESsLDP@hSqfVYST*<p3}9Bu3 u eCGXK Vp|~COEw	F?]2~3VR-i+gfIr&zEC$)wG.4IYD(B@0)SPwzvR',?L/40( 1c^F0gBWFo|Fcu+d'Px>9Dd2r8+%oM7Op#CF9cLU7yYV><BKIE/Y8_b-;VsxLKyR~t:5YK2>#`M{Ig[?F6[X76XPP/D~|euMqJ$K.Cyyv4[ %./U^UBv4k*4l.TW'{gS)!w?Xt$;JaB4Ov.=#Q_+Q#;=MDVdpf3s&*<9Jgdyhe;5i&7c8XI+dk^OU9kqfm	q7@Cj|.5L~Z 'cM,8MqGGh#tJ6#tT0O{WU=85-UN^%Gw~7Tv=>FD+a@y2*kwQW2MFF,ZaZwLCCw2;;	oxb;fpzN=[.hGa_I0F=u%/.9wpxHYx;{K]u#):^)`z	[FHNUIE(nlUY?hU+QU .t($-lS[&tFS{<bJ<%cxi/>ERC#U??i>!Ir	C }TbGH=%X]8fq3it1;uD?s>7k=s;{,={uztMV?~,m'IN,*=M=4O@8;j(_kGrPlj_z?Sdn]^@~,`:#p;chn%5-g08i~#eW}{&DA`:6}XjQare'n'gxa b_<S|-Z0v?fq!|^xMKZ')Pe{fE_p*&ohV~*K}#bHT4~/j!'avEXSRed(1ZW{5N;i];%ty&|5NumIsA#T]CHc?YrV*AM8'z b>zFt[K#_YF6kymU4&?#1jYJ&TMi)G`EyH_U'}NAiugqWVeD}dT6J.D]I74hFq}>(Zme:He,'3.+W>H^PuJm,(?j72k8Z2.jz^&0W3*jY.&yH	O.6A&d0@''n?%r6R2aT`:0TUL11!Ta_{QA*Q,69<bisIbWyeNu$h`+F~)dsxMwWBYC3Ls:Kw*:X}!v-fbSO	mS)'7aNY}O#|jWa	-kU[sJy:+pUgy0L1N.WCV!W|(#BpT6[V21GFO)	PRm#S&76B-iX=Uy|c&ix	tG3wbmK-#17RvdXo1	oZd7P!%'&1>R	4+*P,yS[aY{f^P(1OD`R8*+S&|G{Sv#x4RCKdk.R][q2<kQkICM+UYr<3vkcXwgY`kTCmAa^}`:Uf	=T=bvFx9[&U.% ??L?6I&YUng?/e.!0?1;ZLM'UoFRA?jZCclpK@05a_DM h.&LWuO;S:7v;	f|*{?Y:$RCFZ+**9^(_I&*]_po1~HuA4VVpt]>OdsQLe3svC:7{J2lMqB-im {&_]76$ffBP,'~0'2N=WdA?i!9!{j_$nZ5c,=:?Cs{3L 6=-Q%`.,5oa9OFYa'k]YmkE6z 4R<|XW~**:	 O(Y=5o(LaMM;>[FqX2MuCw=-6MN^%QE>3&c/|)4_{-dyb{GF6QB87#FCUC^],zVgIxTS-EY-J	gRbQ>Vkw*d&3V@75:wQ-(/.qBrM <z3e>]6L,.Qmq*u,v+hoxN[y,'ov ;d#-]P-&=kb!MiTP&Z<Qk%7n#CN	*DO;G7Uv	yIq*'WSj!=uhFl'W*.s%.S[vF>[uO3`FfPM9C*A[G3D2A;4h(q7bme/!Eh&`bL*dXA%howMO?3oF_fw:Qe5o[h09,h8*K%bgNdD%=XN]v<&[]@'LIjOG5l*S=+X{swOSy8V}jbMXKNopQx5)/=e,	' '46$,'o|IjE1jW6D^?AxQX@*;p7Y6i':XkyUoDLd8/3Y0:LaXLX(X|TsLm-*i;L?Nj,}e35Nv5*5GRV@JPR~,P1uLiX^`h;82#[^'^{s~IoB>zCH3E=pzd_DB *j}p9!zcFby;lN9FC9=8@^U!+5Yb6L1cpJe;>xH1sW_Pbv:Z.J/b;J['RjJVZ:$vonN(GJ Bd6/W>vc)];1>dRy)SZQHNbdHMvP.X@$,T(7I[Y{elrbY=i%syU!I0L_%;DHI9;MI94G~B)an`L	AhL.F`GcQ lYML/=KM8W'W}NRD2Y]+?TM*79T/oi$4~y*R*a$oL[m=e;rMn-qX6F	g'H4enSDH>j27+ocXG(;6AYUg74p@	+iV0A8S& 'D))A|	!.>0d:2C'n3 _051 KB([	8X4Z.a]$<`Zr:9F3SigoSLXic*xNloYY%e*R?'yknh2zDj6$-RGS$9W%r&Iw8jPI6#^!h1SLa^+:$k05mD)UIK=P7@DD-c4k[Rz*rFrJ]t(iMtBPd_t_N89iEl94|LV,~H(D)?bn0r%2UT=]KykMy/~IEKI/Pn<B,?)$Y;Ju`J p.KIKNRS?E-O`({5h#_2g2LS.R	v6)`ai6I$?/@,bwUtygrzyI]%5YH 'RF|62Ka5-sA:;Z_=GAEDO|XH=a>F5'^R2jCaf91lj*Vq'hKs{%bFs	 ;djz[{4k*^=WxgY}N'YP3vn.;*+pv=BvZ,'!A7t8I+*>GAL+aC8Q[TnYKnBj5Lko:wXd0J]#xBy@gty`Zoa5zj}#wmD+Q6Nvu,%bNGVh1o(L%AsO'Ux9PV_m]%p?ol7>*m9TGf!fh+VdfK|QI6cH2|$u`x<>MIt><=AHd8'$xl<b{77oqKh;HG:|WZx)+PsXx{S[<c= IH!]	'e8y,=k|2a@^0ZO-%9)9$da}r@,2dFN'1eUR[nTU1&B$QGhYp4]@DL7X.^S;5Rwk7VF>*.)RIm0@0E8,eS`!V0__?a!I1:2$mpS!c[h]Aq[8Ny|'c?}<_B?^TIm%|1)KN1B+]~c@,^K!d{(|nJf'OP,;<vmWL!,WDk'6.Oaci2sR`^|Lp>#|H_X=9t,FX9 Q)K+3&0OcLKy~zRlEO(ZLUK,*:z%j03,A(T2<oF>+>502H->g;A-{)6.@%E$,:5Za{=QF}6*?!My|0yA4S58Z8#$]Nddo7_>YV_@)a_+Ch/c^1nL'tbOx7Q: M8	AMgB5x~/v#&Q<[!~; _;ewCY< A9<:jjA^.NIF9qF2	1Ql,	 &ZnL`Q	PKA:2B,@/0.U_jL$+awjI>[T[cEFn[WXe^E -]w_U{v@ ?9y6d2@xvWpp9i@>rGDE	mkf9|hP8K!B<IbgVbU%KDNKe(<eBdh;Df'U#.u@3Gw:uZ &6^c=DH.+*B$J@8WN$PUhMF<]r6 =law@KWy}8qIbGZK(j%^o'h+=PA0r]2	R^1uwR1&-H*CJSGWGJ3B7MvB=z(jyw%d]d9-$UD(pg@4~9z(h-#][/LyDQ6:*rY4C7c+qI>#P	c(!!uQNLfUE#ocWQqxr{cQP#}6%7-	7F&.Ls*8aN{bSt:+Gq?5Kv3`I-1RNR(P%,z_n}vEJf*5|d2(r:/=hv~gE=fQX=Z:Bb:~YZ#kv/b7mm<gsdn73667i7d ~=/3$^'_t`=L_:F`^kG1c:8	joR)^R?@G&n+-UVI0*8R$H6	zR={7l}23y,FtS`xd)a?nZ>W0kLg_hi>VA]!'aN`L.JEdfju[)'}6PEA++cYro,PS8`IKB;NQ98 =Ll'807u,AG3.PrfJ'2_@XNh<?Pt@?D~s*,<uM1G>(cJ1iMeD,44h2Z`3f7xMV^:o%|sJ<E=d?*L2+>r#5Dr~IO6ue.A{GNdTOkqvbHZsNU=B]g0i45oIf2AAiQ1YJXp]B2+Tc<6LDOC@gb{(]g}&WA6?`	PQY1AG]TgzIR]^8K`J0.U0 lYKr U7>O{UAh4Z5_:=CxG Y]*)nGa{G]ex)</((x	5D!+lXnP'0]xuWE$%5I+!zy; Q38j~ZS!HT3'UM/aZBU%,?m-N028ft2,OxCb^K:39ZE%Euo=K)07sRP=Lcm4lm@&|4lzK+3KKW#%Mr(J4A'J;o5@<9njI].U7(Sw@L ;<25hT,a'Zg>BK_Ed(|wiGta#	)Zjy|T	V4F8M4SsV'O4VPEt6QP%&5y#9$oK. U(j6.UrW I/8<ayPX	 y<O'VTB}rLa ~$=Mj91YR#r_V1>[[3'Ui	.>9gs<I40883Y'xElmO2)Ixqi?]0k[Hx&_LVs(BmJL>uIqqY)uX?b/I}':y$bfqOrzvJ`h,rq(LA0x(5OhK^*OoRURDO)FB<+@{']G	WMUc7|E#</-.51+,'k8S8']ZpG:bm<2ZwbW?Y3P!N	q;/ >gaT$N'DgX5roMfe<HG05kCnI*8|MWDFP!^9f]=*}RPI~GJDe0T['R*I>3xCWy$ M Xp;bf)Dz6G|<c!(N	O$&<2mj~LmsEAw8d5C(iG0+N?kj6#VU!q?P9SW<FZd2RUw]W>8f~OG/t^s!-aWD0mI^tJA9+!QM'IC'0;6<oyfO!SmkYsPDDZ$0ZHQ^pd:{4(@b=gw,TC1.+!f^ Tybs9..AoXe#5:`:yv&&W@%6.d~N2i5k90K3ha Gl,[VuwXLrFw0T#Atr49q5N*z2J&C?}!y(FNq~<Ad&U!eii!oGXueI(cs$?J'E)3#_MyrO8	q <?.dS/L*i&S_yv3NTQtghS4I6<E)CIu^v+}Ai (YU*LK,^5NI=,l6VISeZwd<LQ?]P/']j]@0KYIi3OVuY,KlZ.2M%{7^S:5:Tt*QB~P~4G;xP3P/t*]8iE]:TeBW>,A0=2D]|UW;uJ4WV<00eS;[p9YeGO',2,R=1mlz-,A;VEcZg.)jrm_@J~zvIdZ`v:49Bz>:bRR8J7a-LA^;h|K!.e&(d fs3PNQ8EkrM#?	%Tr,S[_bpt[VW+Xy]e3/<^/B)b8Or<-);!v;V(B5mQ2Ja^:$>z<v%M+OgtA;m@8P*S0)>k62J+s5yVlg4S	VSc@Zk qye8VT-:/KDhM:] ,u}QX^]9*TH*WfM|elN+|3BB:IF* [B.FCE|beQv}6`}.uE{a]:6,N^$2~R}?.WOW36B	:m?%671f_/iu%f6SBAZIB,N-6Hg|bzqRWoX,YjiTs'aduy6xiII,?^'->=C`'?Hm;BE5F	d(uzDl9IxJ]0V^2S9SfXU3m>`/T}IvJk a^`-vdgZ}n#N,h@`d5-vRYg9aE6C]/vYEN[HR.US'$a+f8Fl ;SjQ67y|%4R	v:kT;<VJGzEPwC,5n5p#'WIg@;Z!fq9K_|fFhA3_J,:+rP'tiN x2,R/f.87wIQ<(d2p]BS=V0:-&<G(C**v9@@B*6O}~PU3#.)P]3QfL20Ep1zSl#DC5GiI:uJkoGH1;N{(BgKr|yen74ZY:Oy[7oSb:6[U#^;]Y]YWz6!41BD.NDR*/r2w8P088oTB*-R0/g!BeRj;=]YnT7zs<oL`nv;2Brtd*Hw7=w@~_C]l{Or$954;oZDR.[+h6)1d&6)T6B$@9nDJ%5X5sriE#|W(}z@,UOZG~B-S8rpm>+|JG,QP	|k0Q0p;G8.P;vG5jb1@Nn2HT?o5%@{9[QkD;nD^a ($@47HVwXAx]6dv_`W4TZZ'>D_|BfQvG&:m)`6^%ow+S!*lCQ4qWm)sFa']B)g2AeGAM&OirM|MHM-,'zo4I*`Tb$>xDbt}dIQK 0*%oN?T:Z?~R>s{&_le;iX<~,}A#`%TH6MUm,])$^Bl[!mHBrDH,FkIqcRc5c)l$R9~$QAiOx!]m[mqrw2I-sRMVZBO5z:,zlCGoVCU6Teq5*7GhSlSD1'wUbTbY2 GmH}POAp*ZFdYG3VfSYmuUs.W_Ye$zuqLqr-`z$WB G<Q7Lb.Yb~NOZ0b_w9DzQkZQfd6=G`BMmt8bcY!>a8s(eAA^![_TC,[9z]OCzBCj[S7IOvB<8Cwe/j;h3pegt-C+5BB6Dyw! >TqEN0I{ D2TOO^Z6(AU{Z-TI!YEj:8sGfI]g?{YF(w3cvn</%YTmN6WW:&$LaoTIW7h0X?wX]t.}9uFab9~?vP8Y+o;{?5c=fjn1aH9yLfH:cyylqlT'5Uk5+R[0G6hnP$]/CR] }[Pz/&QXC+X4/Ev]k?|iBjKkNGWN@M[):|dVH@&1(opzX/Mb2H&4?R}/.#wDZ}sJ -7qd~dY+jq#K~vi-7T$j:zo<vv<h]N}P@V JN(qi9S(0w @=A7r)4 B7Z=<abPOv03+/49N$ y{Z&6MUKOe]~|nIRB-2YF%.i?v/_r6sq^d}G+c3&0H'vs.wUBqZ,F9I)#s.[1wif;eN&>+&,7kA'@;YT$.w </NT!jt:XWW=-CUX$c.'|VE:dbMAdMRLN:zk~+A^SPOnzmOrJVHXGFuJF?0	#rDg xYyZc6<BK:B1bb9QFxN+Bsg7lMsEXm26u5S>`r*5$=5Z8t~vJ!w P/YHR b#W.]dy&+JU_,MX+s5v`FBdIKX-a32>ZM'=m! E2!|aES0Td%5;=domgn2jIu&0?'v#B@&JI2GA!p;-k}>nnl1lu-.vuDq{KTmM{H~m4rNG>WZ`c	w3;fJd;v6x4sWBN$Extx8)Q3n;kyefDJ:gIQGQ]'M@]3fS;b_j+PNf/c&#L^.pR^rRYXG_LK4IcK0<@!&Ia	ABQEM.m];,L#[q!JhkKT779b>d>1S0%L~:	tWXgL@.`Q?,8!pP<hQ$ZB]wYlYc@?f_Cz%B39;LFnS!+[|*OF`{n~%c}	=T,w|$uLeq?=xY%LUy$dztIRu12@6mpmPOg$K_X=B+6m%c%d,5gR`.3vJ?`4zpCPIfhb]V=x@MH`y/[xl2|Ko*0zA_R8@2=@X.|ljab~y|d#W Ag(ucY}RCENT-LDcUZN.)]y$G2A]WG9;5a&l5tV$@q]1GobSf%!MMac-B^`[``9=,*mGER(>M]COCfLJBB.>|XiM0|h?Olcj2-M]ozn_MQ5!8=& 4wiu& GV'(|bfHM!&eUk1NcUW[>{!mtdw.QE9uPU.F:nTwK!?WJn91nwI;.D(n4$kc>:.C.I=wB&N$>*V8k$Oy +5]{:F4&Ai110C1#W1I.RX!$'a~a RP[M}w[8a8z $}2yDw7;W5WR{#=I|3[o? 9W0w@8/LYFZr2(V=	4E_kHN6%f6U	-/8^cIXU$ !y	j[6ea7eNOSE/t@r}1i??U470;+7@KHB5yo[]T4cQc4Bx[VtFx9L8)iiC&0JUw[ ])43d]P'<?_%,H	}hsVhRZ=-~ESvYfp&zTUd30iPSiT3|l&QF-IUX*22VaVl^m8Vfj9M_LXf~4`c)`V6~iEe!!tW%q6euWmT2F1RG}.6:U8WV@iJMmz&)xoJu!nj{08>8(z~H/C?K&PZ't}o<,AUR{P(!n59X8?./I2n9ByUFq%$!F0=V@B@&P3<ib#S<`FLaR>W3cO(hTQ8 &d3@G&a{iMRE*Tq	?K?S6~?j0GL8)fc2=1VpMX8Vwp]6nnk0^ ?3R'J8`)@wiO_@7DkS8,Uud~IG	HU;Eg!J-whUa]R.DXBIk65V[eE7Z}CmPz9~{-Y*wj/X]*dNKLGE;eVx`p|A&:f]cDYrmaf)axOxl4>u79fgw06SQ6%	>S8/[}*[$r35Xs|3'eJ}E}V1IHX>g aa%mK*QLy2v_v%cQ`!Woj=VB,qF4Nq	4Oe7u	o6ocg=#U#(zhmwrfk1`%H=7PNCsL-6!c(c^ymUhhxanKh`?68ynu5dF$j<>KyP1pUEu&c/,1jO)hZ:},>Oh=-[{JH7hn)B.q$Fza2-SV9Q7Y-#q#ncEm?&4_.I~	N%!_<AJ23jh*/	'pp4r,NFwOz&|^5WYLz<*$Pa$RP{a#gcc,~:/o:AyOcXOFp)%H&v%oZX?a8>7&fi%AB2:Pw3;ay=EU?	MJh/@@79^U.$^j,x	>:`03ToHMU?x@w&6!!^:D)GZBaJJ7PGYf?:J5_HLtT6pa;nF	FY#imN`xEeGNN*L]MD	e%6FEENq;aU'BcGU4N&RqF.?i_U8]=146Z,I{YaLK)S<]Z|C;I>Z)etD1g9#m2>K*oR^.`;Sx	!kI3{ -d;w =?*Gfk<W#*>myA<cYCo:)n~g,`Kg{93j$OPk']A17aQ!{@RFcGA6HpEPSj=H60lR<J@(*XRMX%n;<HC3,gBL'axP`6_8%gB:fPw(gUp#9$KfHfvPNq+I`H{IP]O#]d.G`H*Y3~e]'|4NLZQl;4Z+qo|vJ# ENJ7nZ]N)[.AJDU+VAZ86WLlhOl>Z!I9TP^E>_'a=E_=R@(-P?kRj4]Iv`N.j7xRjZ43/Dz90[<Y+b9K]IL*/sQS-Z.Y|*Wl=ex-10/<-;$IV_,!*!6!:o,QaB,rc>X+gH[G#f=fs}ayC$#u]Wn% ,f]< a6UsT#LDBfegX/x[hO0jh>j^z0SSSmgaM{SOQM7$/Q/!=S*SBRID.uO${|a}EYA%ZNOga}%8o2-	]bV&`,-j>{+o`6wo]V{YREeN)QHr)9363P|Z~y'mx%[tX,za#QLJ6NtnOJ3:@x|:HV8<sTkJ(T[bAVe[iWU~`N'eu<Zcq~xnR.p/HC5Vs1.%_0DfyMyK6F;[c8_	@JHYrWeo(L|ORcO+C3_S>Q~.4PfK,{Sm8iY8^G>{3!Cy[}l?sC~z{*y#Tk;CD+]|x>8-Sh*6; NR:UI!pck^%S25-:cZL%^[1Y=#xrB.DU5lvsfNdppv9E5P|)*ZTw$7p({n+yQQdA[8].r0	p%flHKW}B3?A:ggElD+u,~msA(mE9f-y6]Z@Q>AV&u,<ePHGpF>$[Khfn?@))'Gt&	=_E>v?0p+stg+.WE`_r5t+rH<_YCO/U6UT:`4VjM$asDFgF~y;hPF+XX=I<L8XpuwXf	pMF<x|jUfp@~|%3AVq'^i=?U.2,i@&Bn.y%n$`KP5f6H@0?Ad(M	O0?< %..0|%c?dO3:j%[/GY+$R'VLY/K|	8/6fWLC9Ct[E_W!#q<4G~s#&Qjt(1!%Fc_v54vq#?XU1Lab!BakGyV7D#_	{fc^BE(Od}_sa^Q3DUxI56}Lv@^#qPb<(Bru|T|!FyjiG$*u{ZY>N&0'Z(3h]Mkc#e]9_bVz/{hm50R1J%E.}?]=~z_1aC&pJ%+Q:CXu|9U$]l;4*hn):]/ 3GFV  o%Sz;RItY/7&|m)t44Ike	IFP'Yz'	*E.54rAJYXGM*g5mxVQ=eN?%Uo_KO!PW@;@s:	{#zT{`p~i^I={	8+B rXW}Em) [>u[2~<vI)x $2xQ-}50!9mAZ27Dv1vo1;q!Lc%Kcz$lWY0-[g@kF.yH]m}eIA>1`Xf0` v;BvF;HsIX]TwB:P`yEM]ZQzy@H64+n*|y=S+!4EZN#2oF=AhO|ur}&3.dZ/EW^'708RCSZz[!Ot4:2 FFWXgxo%@]`d?*w{Y-guyQ{P$1hOoU1<z	vv7.lG[FWiu!C&8{TAeG-8JL	6hqpA!8bj-@`.>>*cGbPWV+D8~=@99i.w!v3+0*_0gqm&':$IgO0A@]Rf^D>z^e~wd/s[Y_}37#[H~y(w0-<:ect-3NrxT'u&_mfMWK:Y_(=aL3*h>S1c'u>rTUSWcYUzfpX=$^;mW98'S6Y7<83Dl@AQMLyZS9$VC<Gl3{^]Y}MCEBK-4M<%vm*b8=vH~u<dNOi()L.Gd[C3@d.ctie)wWf%7?fQ.6F8lBR*{q6!Z4EC8Ujd-5a]_)uZ&HrAD+ZFKY21E_B|w9<WY=wTnV{P:X=!/Q(I0E!@::t_R:9p*E>ku]%|<`6HS^s;|zl{%8:}{0nZs,@I3t4Xo1> N ,kPo1166(R2F}pOAG	7	~gpJwD~K]5?{kk/o{/}zXo|h@{ s9 }[adr]_s*.[u:Kj$+>)3uP.kRERAO.WpU@/LR~3VDF=uiGYSE5uV6%38Si/w_<Qpaip9D^ldW+AJO&y`)|4;1kkjn9FAyyATh>TV.~2/*>$zCH1t>z=+Y#Jm:lm-(}-X$mzk3L|H2,uMZ|`#Ra@JO~]<]<875j)6%(7f_)1z,+	b'.#R*U	>[lQnuU9,=py%_UYiD1Vd@-]}WM9jq,,	}b!]-+	&bKtw[IK3P4F=JPm}+&7'&v))]h/w[% CdEav?R3IktFMu8,UO	?Pw_:^@-2Iu)37%.*wh-`B w1<UCuY^qkqr$-E^wPc$G[mQ#K)YC%=z$wUE`OR.O	F&cvl/*MjAZG](T.HH}je2mqUZ-a-[baqmt:h!AW0b0w^c9K Ra;q;99CD1a1CAKB`NCCI1OKb(/Y_f3v()Q$(-XWu_Wf5ebNC]56tj_;KQU.u ?9?$T4_lZ#WW2GPsDTPrn;By?IQ;=/g0	I2349>n :>*^XAH e#KD|[n~7RWO1KSs&'H8ti~x!:QV>mN&yN[@j`<{K>.,%FL)Tx(WS(Iux2r>oCo_6;j!~>=J:~*qUNYA7%3S@K|F:F}PJu,;-/f7i8_Y)#rI)REfdFxAs5/YHt5/D=!LN0Ga`0t$%	[ubBA3euE,(&w	ji^Uqv*F,UE!Eij@^7m_S$?-&ER62^'*~7i@G7)(QcKCf(FV)HYAFo{whlmT_&=1|4`L37urU %gbC!v9:ncqOsRl8cRz:HO5n?a(CPZnc1EN[fOHB,Bzgwe-d]7<sz#I%jEyF4o]Htqjrn!$>=%4`S5.OG1Nz)]mYZwdt+TCYT%skAyJh8xO}X BV6>$S$Q(8AvFfsSF$8e2O3dm@H0RuIO,C&=pO8d&XC3RN;gd8[FC4Yc`9iQ%d*g&RJWB,qW@7eiCRaK>9 ;PN*EL	'%^P/3X0zye4!+yat?92K9,,!J]H,-@5yFEQ7E| =9Ji;2C=6ZD a]ZnVf?*TrS2V&}GAl*#^	;XxS!_bT[hb	7xG iu_bp}HGF>m8:>B^e9P^h|%~[U`!eU?U;8p6[w X](U#CZ={Y70H4z4H'*:BU{AQ6F#n N<E2&C$K5M G(f9z@9T!!P@D4N9@T11gb8$AHKm_fw|QS7 D-M]Q0%z43=qM8xjHu>TqU+fB3-{UauL*$`yi`SgelNS:OG5(PL8q6,S	!/mY+^kwvC:.5`5Y[B(0u^:~uUB{	^c[]EG]R]z>Fqz9L;c?bPawts53Ha]USA]V=3ee:VBEcf}zfF>2@'N`u6!Lg?^}Uh'QWX&w-r	!Ux{b*Q-sfLLHi'3f}mDYNbC$yqx&k0&gql`]EzIf]9;({yOuB,NHL~1$H_mQ}.Rp1.eP#7I-/h:H=4u};)Hd(xJNk?z][G6DO	A=+W/`b&z4t.1!'We{L/Q7/KJw`[xoui,K~{U;?&fb6v'B>M@oR>@/2ZA)pjP=$'k@'*Q0hIP+kdW,+vPdx9ggPI;,'P%wS;@V{!}&[`k'H$vB4t{KM)qb67-	Xhrx>h_ZSG>Q:	#;bNVWEOM37($@$Q h14;Y jD2Suhw$dgS+vZA7$7@H,$NX]0xswK<v#AW^0CN)RKY{8Gq95W<Aw2<D7	_F_+CjkcuhAnlMRM Y_7|HFn	2?$2$Y/sB,+*m7Q%'*3J&l6TE/?UKR@uj1kRBPaw/]0M%m{!Tg_GGt|E(WLGIa.W_+m2g^V=ad(ch]S|{}=V]*7D)ivoR@(KOmO(,c@ $HW[7E17FA]4]8HAW*9fH|]8ALcxeQN`050Ah'V(8v36W%rwS'T#+~=lW>llPZ,=Re:R-vwF?Qbk9VpN<U`$>{/K/<_yqa=^FOKB)L?B/>3WM8)tidQ31ECS8xYFN>ufAeU@j{OWI4r<*3EdBJL,KsIe0pB=GXE:i?g'_&%YQ}2Hf8&^+uDdIv,ER>)w7DBW]o{n}N+v-{w2)^dCA/F8FzOH5]aDl(a&e*cPC-LJ ,*%krGurT(76;+	G_<a*xv4s_S=%0ylu	4HbN^{<P;b_|%wD<7Cm&K8g	7m=)$`r]8(%OJf	tTq&-4Zs3TG1:*s!H'(TYaY^{#qHJtHO%,sG=>#!]+f`HL#@X	'1aH?b:bQAUQ1Kg3+py3*<^fy2Z?M4<A!eT?@w2b06Ye-Da	Ghsa31*T 6lnA;S*[$x%|hA`g!zF|Qrp4kuHiVpMr'g|;MIW!?le_^.}__V>!	83.=M7()]UsbD`T#I@S@qL>BX2+jLwj#,]8H{@'JLY:_Q6WdmIe	8r9(6-4iLOga2x~ov,pG	#`R,:A~P%>'l`[N9s6>YlE)l{2?XFnxD2 .xB E>3sdl?R^p+71@KH&5	([7P2q<UU_8tA<>btbJQc%.+?Mh_CS'-2[@cy;+RzA:%|)(U<*Cm%ux7h7sEv./O}x~sJo`<qYd6}zo'TeH'F&h`v<x'LVFDn]3Au7sBi)`jqz9M__OY)1@2CH|k^n^M.Q(zgZ`*9%1R	O~m-*m_,aH#9T+B6/0+j<U,o;.f@QFDe(n7GH/bPROk_^:S*u=uR o]4.+|=bAC4?Sd+L{^/#CxDF<D2(!yg<Q!f+V@h@_`h`Fz&&Caw-kzDQd;Ey>y+Ac9bPr81.|{85NV$DhUTBUY`Wp;gIp{JzU;G,n#SHY=u32yDB>*i^Z@J]C?AlBn	~)&DWNJ0~uk_xdh[*L=lOzB1&o{ZX:M=*H{GPui}v@+3w?Ys(-	3CcFA|s{P%.Y~u1dF?-=|bikxwXpenLX3HmN~:@n}v[UWiC1,zQo^3ytJMo;2Y*LiUUPWMU9Yxqna<ZI5t p01JWoRrpPRf7*}%r7LSE0rpjjw1m7:$?G)*V=WjVe(P32?QIS^L' rC4?fDG7`QD]@R2Eh$fc'Q$Nt5:$fFP~1h+H5#[ini]ANBDlg{!^9,E|gFwBz5P>`WWxI>CQkqkI<92SsBDWl`55v}bG %:mae?7]?tYWk7+b(+*b%rq3/nB/KKRb8/ .ZH')+VcR#q3}]#?v	gl@!eOF-4XJzF?znw`A9BQbqd5]Hmf`3c*Lb+s9E.SV-dk&/5X;oaAg(I#r},K	SqRqq2I8cqG$2@tn	F3UgtF(SNNcx.'mHJ3)H0#u=849Fnc <Mwsw6Z:OLS(Q#A-6Dc50)/gJC!JnDL+ <t;!Fw*N^$ND@sP%yVQW;vV6~/Z9{$9I-,ekFddkGozBiD~D{P>9 tb~b|^GbNS]>IgXq5YsGS 'yOd=lRp?j	_<p]WMB6DXu#9KNm&a&GaF9*2/>)cd;ecp%h8vvg`cf6Wrq~)yVg*:[f'!5tKBNLlY7?7N4Q5	t23q(>IOiAmtwLp2WZ+A!/c8VV0R>'Snb.$.APH1Z$^._I	FG%M3uN h14mTlw[)vB^w!})d?fW|-.HTaRW|U{j#'OaK4RA-0(L])}c.:s5c4m(-P`}mnd75v(Du:?As	:T9+qq4@1fsbTP=9&;C4<jcTr2^4<HhR:{R(zTExhlag.N~AI?6=>3WH8C^^<~HeHX9%11^K:i@,	1V?gV 2D)jV0nviB&T&0W6&I_<as#j|_cG	39`Lt>N!h$VC0<239J/6hvYNzwE;),6%~ru;0v1vR)%4SpYcqmX?hCcK_+su_1Rn;1-aldO;%-8kL?F[	<XCiKVAVXDpE][55!99zw;0NJi[du<~j%^`2LW[xjbz'V[eHdnF;;,PGp;SC0r[GI:q0TVB$Y?=zK<LU8h7Ynx(bW.o4#k5?jC->:qf;!Ft)zz<c#EMB6@65y+xO36ZC!%Co;7i A+Buj^Vk.K~YL[wE<KsZ{+Tsz.!S+jG]-]#lc5>{lck<p*uq]E6LKvLFuJJwa1:	.,0;+<lp!YpV/cQ@%/Z=jK<e|=e<?{i+nVX+5A3;?	 !*3#WM{w<p,$k'k	s&S^O D.<Hj*WKo,ifQR6#ulv[l'qYDDq!yF#Jkfu~2p6(F=zrd|NRl<Ia*MNY2M;^j:;9EA)m^2_{;hN.w|8-;9|7SYR..8^:h332A@|dx>R=_/[@JD),[iUAyRbBG:FUDYTs?Q`TUv$)U7I1/NZvJKt`+Fk>LOw`)SV2+F`ZYI_>z72&C`)_Px+MHae;i>T8N5#kASgd4	E[&XIX$9H[QqACJd&7D;deqTz3-`B76n LN`;O^+b->|IpE){	<DJL,B9^dA8UM)%lY*M7QB(Di}AmWgP|2Q%L!C4=5D8ajCp?2#y@ttiTo?/wvTa:wpP]?bl,#AgsToN#-6/gK~D|[wv@M<|Ba!eK>%+v<v%a<uOP(j>;j).	Nk_yF4*4>Q=6Bp'OP&f==-_KJhV!2ipD.f)Ya VJLQK8r?duRMk4) _(ht6X8)b;;;x)k2g{i!0'^4i:8G'9/'XFCAa&8>5G,<8$HMGcMG W%;$.R9S{T]6z!6-?Ghg|z$=%*	#`kujnpUg^tTJwQQ0@?blb:NP{cX{4	Y8pzBy=-Im]48= l>;x9n<# x>HaI+BT+Dze]<p&8OEPi6Mz$=]sx&{CQ9CH7j	?=?Qm7)/XPKU@us8q[4G7K?/%Yi;FE2DtsFI10~WIQi}eED11DMq-x	lIpFi	akf6z:8tgZ3PJxmR+Mr'`qG&lJk=U3:9!:V=#j,) :'x{@UF>OF_;573SkSK_ATAfE{NRWO44YH..*HV/S2Q?dC0/O9?af*IKnTI<S2XO4MBQr^r%d1ppxP?V<.SG%&pK: 3f=BD-z<XQ?M=^LeZ/S|W AEX]]%h>b~3S}Y$W4@GwRO|tk-p=ezw,f+lsQ%>tG5~=pif4SSdutj^de7H4~_|Eh3b5.z(%~crAES|6vJ7/r#SR%#sKLR|[xm(MVD/K'}Bj'<[^DP*8_'uTF)f)&6fkWT&GYyNGyG*Gz)0@n0PGJ.C`YAwN?0:Wo}>QIf)7f=nqa1z	BsB'_3($@xh#2UYDty?W+^h8tpsLrNpiWl+aIT3l]#aA.0^[Sc`1	#+8~|-a&;`t7N:t&H?QWjLs5:B902akrz=JLs1HOj*	,'tp5C$2!Wd&'b21uy2p`XInnN<Hr=	yKOZ?6+}LSU?^4AZ {U!kHSX}=)-D`/IkRZ@*	>_LJlCE^&^.;vc.RuAn8RGo?rYvNhPZaNxRDu4P]x.,~i,/Wa!!>[Lk9ijL_1^`n4;etbvi	i$x99L&k;g(Xs^q2#s6sw)8)w=Fn_F&TUe7@2vyXA}Q3w1EJ?W4aqzU|^o1'm7fWNqA	Ig:0 'pCUr5se6=>+=n%94s7vq'R?^F]dhbyZ-z896W8)b#R63HbG1Y@U&WP6f&G~I'@~8RNlqpG0Q,[>Zpx^p'? *nzGb[&U*jN0sq.&b)Q2qO,ixj=UZ6qW#qOWZojN]#=EjRn>0T#Y0G.x8mwQra2DY+q]1I>zrJKm03}JN2eSYZcXF~nZ4]PzSPVLy;C$VtjD:B*WO!*$oZwG-9Q46#xGjJZ9vj1gl|N P>!&,Ci;Bb|)hrxygCen? 9{z<3~H'PkR7[K|)5|=+0'@bnTzi-Zx9KeL+]4P/	@$_FTTJ7LH<Iqo0@&(Kh08gR7@5.`&/n $)h^=x%09ER`a=L[J+M%$vifPT &.;TmODP3&&@*+EL4jXV@uJ:D]{<6mbU;?WLuBAX#9Jy7V>T:'5 >[6cDxq(Qa)UnY)ykDX_wx3jEQG96/.8F)x<R_q]-fKak~#]8'@]:D`;O=xX_;YzY]N?Fy&TZO3U#a=$	Ys?6=~j#Z	+K'_.pb?b-iXc.(Az<O(&8uP0FNmWqL]a'X(GaKC}X,jc7=$M/0D2K(HxF	Pui!BBE90k4H8J;ii'e^[+4RwRnuP~<R%>Nq[~m%~#5-N1Wf_u339_/ST*q-Fibr95 k%-3h}>.8y,Tw,XrK>LVm7,$`YRL2	I	PsrHDQ?zy1!jVaXo$8P#Xc)Z9W09yd^b3/~tXJE!EN`UR}Z?&`	*KW!x@K6)&0d')+_} P5]U-#)AC<^;NHn=f6[Bot,p3Ld8xqmFoJSzG<8LlARV~xyGfI}2~V! -!~vJXgQ-7S,F$zm%?9Mv DNoBGu'4QlF5uKThh4KpQoXv.Zpyi[?$8qt4%3>O46~B_^8[!WYWC^H0oLAgAR}0zadB #R*:f6'@8RWIB[~>[KbrWDMgH)`M~[T&+^v;hQ:4I$l5y]<@D|#;&:P0:J)_8>?1P5Y)(p.,g'WRr`GABF;n(33(UkWmm]Z5+O#TC>7Rn	~ xJ3i#y(K(W!zf[*7xeK U-l9OEZ[[zGNu}gkY[D,ieLNf}`kKD%Bq~n7=rtYO12GX-%sG3VO8xlV9]]ZI`;M~~[11pb5{q_NO=@%ru;O.g6u|B+!3Gq/mRgBi%boubfK;eW(naX A^e;3Say/0+!U~2OmYd;L:J*R~gc+R~ER0)*V#H5?78J2;.{GEf2tI	R=2AW~,$svecA{9(U7@<S<{SP4C8&GDOR-L!(X;oXYUh6u[DGdg0i/jm3H~r *;'tc6vuT 0Sd8bAPng7N6><?D8=_KeOc#(e{L;DzY=oZB&{!-;4/^yH~3kyGm113T7RV|n(5rW[0p*ZA^?/u(Vm%1M$2l7	m*'y4XAf(EJ n4I4SWS.){$M GSd~D=u9KtbN=C_7)N#&2Uz&6.<{58-R*A8wrV;~>5k>oR(A7l=4Y/MoI'7ZEiPXY?XKQ_%}	*U7HIM>	I>KLJDl1$u-'(e6RFj~d;iG8g!'	A'5Qb<*<;aNEu4,&5jM~<?X}sAEJm?7)9R'mt(78r]B7LQ]^E;h~=A^D+cPcj4&PVt$2pP~I4_;BJ:;c B)ONf1j2,m:xT e6@{QKlnI!m9Glo~wXzP(T]Ew^a0Z42DS[	2}}4(:)Ce44b|RAMz]-_BFI%Q^s`JWa|KYgd/}DK$ubM@PZUVFl	J7BLIR]7NaCk}RH)5kdiN%] 44c!])Hyjj^k2S>N&eqW*099AP6vR*tyXD/A}^c'MuuM0yyv$L+CVgFDc+/`q/=O<A#X#Yr65~K|q~2>2)yJ'AQ+GCRSEk'3cs}}v3?/	;|OCVc;!r6G	[(bkYZ9L*1RwMf2g,r_$K.>m+Z&4O_7*0Bvl.1>K(@acSiQIn4!8-!*Qemm#WC*=N3^%%U}P!]E?z8pB=c=0L;BHd<$i@=}JXEa+J<KJZD]3x%l$LD#1e4z'*|[#cw	Q~ww&Wo{i	.0!^t;j#`>'?vVvPnYT ^3t(}46t'<[Nf3uw4%e=BO~AtR:+U;>c$N=Z$`q140 )*q$`r3eBQCnY+_&O+gc_4IgPwZ.EYnPu1Oj([qg%DOIMs?^*P1_)~:1M/k^ `[kJSAnP8{7cB}hVDm*XtR[?lR*tUSi51J8wQ#~mtp5,>l>69Z<C/_:!~.(U+)peBeEG06HI1&' *2bCxA:K5.*6/,2J|st-HjmD,*K8O*Mik}L/N(fE9Lu3s089DQ,7&{tN)+C3hQ'cY@8Yc:F3+1N4fZv[O]AS>,5R{|$iG{'a&t`/SnKaS;+-v68;+1F.#5rz[FHl=7+a1>,#]AWV`+3a-3.;xP-]Fe>KRV6A<b}MA Bm!98k%gc1)5``}8j4=>X:IZSMh7h@$k[OkPRi2f<tFqN.9t+jBUb3}rEiiBfmOL)7H>vq)MxE//6`y+WM|D	& [+<`LtxLCSfs{7	TPGY1#mt(;R.:+W6#I3T/>z4	:3*;V:GD=H2yn8-9u7Weabt6A;.SB*.*Z3K+q:0QA4'YbA%U)jk<.Ip)K*q+2F$;E,R c`Xa{+o5}v5&4vu=BjHq15r)Ev:sZBTFhNMLEs]SBo49Z:?Op5xBmY1Y_$?z]@;g2J$)n:;JaR$3LB*Oh17.Sw4::_yXLF|9a6Ac-u&_}0/xYvJ&A8t1^X:.j}WfA#vx`ETVHn[uRF-]QoKMb:3s]a@	$wG9X.Z/D%r,>*d(UZJ.9a*2SI<D<J@kLE3Lm|P!j@rk/v)lSB0>zj*.>3_:2w-:;cz'<Ox?;9h/2IpQ7YFMW5WXZ}#4_2AfAAi4auP0FB&-BE,Hvh0 T-i &WJZSA{rbJqe209 f~M%1T?E!w|POTYh&Zl=ac!bW]h?2=<h=V'd&,(4CZa3$_|n%,v_1vwY3/T;LTZhfEX^uK77cZoUNN#0=,4s#O>	uM}!VpA)HJ%~n&=1.?L$y<N3%tcw(@G	@m^n'z=+(t*C*Uu0SCo$5O}J4j7MgqeL#}H>Q7Ab=:Aroy/&XVTb*k!#;1yG=dn^!goQP0!5o(VejDv.B;R}k?y~Uv9<gc2Y4F##WG_|M;!dvFBOR	2q%K]:l8#%DXg2ny RV^&PUP$84u0NK!0*O?%yBekC53=14H&,6!6K WI'`=S_=[U!!A8:%OWELy-gCXR~RU@Kz,^sCV6w|_H$>^}!i/9oA&:(	t}*s':f{O>	;B!oK9`yFD!8VERw&R]ht[9-:S';b?v=4eKUxV^_mi>B?A#_k@4C!=X!F:%FR/}&=0gBgHjYYVFZ F];P1hy.2sSaQ9uRO)d*D0iy407]~>B4%> mKi]ja[dW1BAFx_OHpwKT	iQetYH?DIBn(,Si9-cqLSm4G|;:RPL&`HKKuM2'ISc-:Q2pCr8(apl~`'	W-Gkw &OKHMFH~S0!]a$mrt ./Uo}%k( 9hdAks!Q^q{ kD:/=:QtS)$B6T]]`SPKHj3jTTs7&`maw!:!'2JISkQQSDMZ>R#h5LfI5oOXr:GWd2.iQL:08]'Q >Z=5YF&gi3D-YdwBtuf0s(^bpHLdjN|$,M/H(&CKW1?#=n#$I%:94<R@K)Y8Me?;-6Fa7hf{yY?8)IPIq4.-Dko4?h@#o2|^=UJ|E:%8),?Q5XC&q6=Y 	>-)yw*=aSrVac`A~tnp&Bf K+GQ@Y*mmI^%rs1ZAL@!Yi+?R;Yjm	Q&#@QCDJaf	-`bI@h1}[&rw#^,DL_k7qM^$>tc@-|E&]XN)/'<'+)ni{m/gdL$&/rr9Nqs!-`uRo=v	:S33d+dr0	%N2h,McE8(d%pOL7I=UBO'va;c`J1oHUkm/Cw1Wr	Hf&C1e&L*.YgF|J16G|g2PE#0E#5q*?W=1*.qrL(6	A3pR9T?PQ6T=Wo{0'&m+m!b yc	~9/lR{d8cfFP,;uTe&NNjO'v,'OhKN$r+Al/x*vaEa1yL5Rs60T0~&a!Qt[&-;^..	O6L?`%QD!JRs&6@4F,zG+8GF#J? x5-rU,N=ojQA&_),S	-LvTbSH;@7DVJE&0lk2>HOf;R0ws4-VSi!0elatcQ9L|P*ra7Bo,)gHom<kI=@,|I:UC~Ne01B/4Y|c`:tF#~lI:}'zB``,&S&2x0-[0QYJ'+3-BL%<f|Dn$Dl@(lPA?ZY$1)s(*?_cw@YDLgTN>M{t>2YkZGp=:L@iz #NlAi QRABDCZP].*-Mg~:&@{pIRuF@OnD%`{]f(h+-:L.f5me3TGO^mE^z1T:'q0Ot0`d_(kYp-k,MdJy+X!WRD	6hGTIDyUK!$`EXmP/QQVa&d_UI0JtsI/AxKG`a}Z9`<1O.0X3,?nig%4m;@S)z{H'5(o?81aK(l$N7AX	[R+zEtz4.[E/o 7K?`kWG.1|e1tHz|.o	5~.B	.+@m-YE+FV,Im9#;6GBtPqIM$(t}-)6!jd}$	V`5}Ymod)p>=!?oY-TVJu4p~T3;((%@/D6-M^rZ-EW|-m7fh <3N8.BRR7b%1!<2x}Gl.AD44|1TtUxY$LnOa!S-%~aFtZ~=B%@-~Hm|6j7Ox{F?yB#JTR<@+*:m.}vs2iV|%Jn	Qu'[GfQ4Q?!SSV/<t$$O}<;,3V.$T0oIE+}pz&jo<R2P-y>L z>}yKU+2U5Ip#=!$&cQC^O8@Hr:BeJD83AB65T54y-3cXjcvPbPx^yXADCNxKLFc)rk'0m9#Tc5`TwI<R<]y1BbvsNpwbBwz{IwLsyG}K}%f	]mbe&0,~^C}	&fk)Lf&c$^uMC8,[ATG1uLGt)xUaO*dev&e#(Ca|$}K3VbeYxMqJFq),FRg:V>b&k`-0d*87cJcaaW1DF eh*(NS}8Qi4i@=hS*Wf1v{D9j5V]_>2~RP>sS9{n3l%cn#><y<.I&=G>3(O5`&</kIhHZE jpH4+^HFvblDJ2t^DUAKXXW`Of,6aPklV*Yi1^{f?ZfFv2*F-.d|SYB*u!bU2{Kossj9tg&=Rm4g}7SBF5(*Bd7FU%Um1&W^$33Jt(tjB;4k#k+F* 2/r06wa=(>-s/,+?EvJHcOD5QL/6	tVVO?XGpsl._z>]?]VZ9m8AK%+:3u8z3vDMR[$O(Kv72D=W<l-Nto`q5)n2?K$pDq[K_TfM,m]SyP8Dgct`F-6l4dqR!cF*jbuQuk8B4^`}p4?/1y.m,^<F!>L!yX,maXb=C'jKP`%y)^#GYw)ih/vd};A^	GLw*'C_hDBfz{WL|`q^UwE4RHMt<%%P(5TB@QwDMgE=,AE0[?6B!@to6CEu-fayC2MyrT-xT=$-k V$'T5%=WKX:'J]Wo?R`U &|94!;!@',%r'rCH=HH&9.GCjPwO7N8/%Uxh%n)1h KxwC<# P2cSR%4_<hdr<%$5^`]/S&!cND7[(KSV ,91V.^v3q.d`7$$sXdYo%-Rg=#NGvT_SQaT'`,OU?7VlEC]}S(.q`3A8#5uVmyC;iGBmC}I!C$NG9ni@ys?Y~^K{m(;aG{g$]O1|w@03JsB#I_!rWp(ei/A,Ky rLav<Z)@GYS9YLc^A%D	cQWp#W>Q>[5~5j_	2w}x27-p+H'Vs=mK!+&j4c:m!<	`7Mbl#c(Kd%$;WO>:n;S{5*k8R0kLuYD,kc9s-]vH3A!38K1qt~P$K(k?q>:?]MSIa%(=qg!397X70&YO$@0)adu5 =>p`Kv7M'`og	=V3D!r5[-Y;	<TO/}	I0MDRJQ#-=KM6&I b]I8DhyIQZ8qI{^Qoe)3h@Fi%?0x}pSt9'oAsm0E'#3F&0#!gR_NM~'EvU|vfe`[ymB#D	WGSLXm`p	6f-do2@yHR:&o&h0+F6YMa<><!	&fT4?@tI'G<]Q<	.Yo$0B&	;~pe 35Q6a-4#%ar<cAUKa{-7#t$Dx77kz}v	rZ.<T?5ZzAn9`	+ydhFH@B	@cn>`(*0yX	m}D]bI+P^2!fy51WZn9])pN]m3kF7YzUxp[)/<PWx#-|Mq:C]mkSb#.BfxrNCl^e{#)/@+(jDd.<WX.W@Ab+mgU9BT:RViTL6*|4xw4T-Ix,[b&db^T$F`clRo9vxF5 mCa=vMT4ZZ.'8;yE$j!*;%*mlh-@XJF')#t`pRf	_T;iXE;+1=@;R-Xk*3;/k;~^01:=D0X+tILXZ#Ze4Q&Z2x{NVF+gYB3U8JRAC&2WHdmChlAl^*? aqZGLGQO5mZr9H9AfnYH|HeS@W>aAN,fD4mL/SzZ ?:&R P1z!%mS8u+j?$AqPH(=[D6)FY	GOBIX.>e(RoWXU/a>354fLr'!3/?{:`up|XZBNF:}fda#W}yh^B:uV>`.(LN9O 409@lRM8$,gaY# 2hXFcLF,y3NOfZlGT)k#D{iXY*+ox,J#G;3bLm0LS[U|OVwH,{]DZfH9SWj0?G]4-_<.AiF2W(x#b+$xHr_OX	rT1!{'w=3@vPb=x(,|/%ZMH=6hauaTOeXisSVmBG_MPvDF/-in=H,?bSC^5uH145xibNK`)}]	`b.8$'Yq[uW8U%8_2)rir54/ZDHB+=fhX^C,,tUeC9~/8n[K~.'uqQ$0eSz*Q}TO&s4D?6_PLXxY`k#gVa-LuFGqz=%R{2A1@[h8+L6`JONZu,9)mW5 :b}l+,~<H[g7F(+y5n0;*!cYgg)^<jC>=R[jw@,6UHak|j?,9K5B#]fLWf#,x4!%bq]<x#MNf	Vn*yW	xDc+'t}MV~RHf:?Nbk2!TLPg c+tG8Eh7N	nTVsoQBZ[R[ZjPhIG,^a:mHeHea5/(G]a:NGb>e$DYPrj8#+:<M:xZ8Wt:d$s#=BtPs40)9x!D,bcv-PpaF$~BB7/b_WL@3N='4}Y8N%nx<szHYT.?)y9bNJ%%W'k6Ko=TnbWx;icas]^=Y!UpBMr-!p6'w>$0Tc*<qJ(E[Ch2>v`8lb)|N{d'.f|2AV(DE<-.T<	!o:@S>t/Z$h.6:u*O,a$tpBSWcKt5~D^x?	SD)Rn2B&?KU		6[l;YX'%ZIsH3fCVDpxv&,ZP	.u:}e~PF4W~{}V&r	0X4NF8:V9zC.GTon[naln?e,9vcIwcsV}`eZ TC_1*9]G'%thvs-$|!GBX	%kP==z.;'Zv32`{F;FxXdS@&4o)S7T+u9nFqvRg`.N~~~?w/o{HBX	ijTB.r7~)rghyl7MtIAC!KC%?3[gP5@.q~UK:Q%bZqd`sc!0nI``1h<v1r<)OYiO`Nb%WFh37l1bl4NLL|@RyTMn+MbD2%x<5A@'Z-x%+)?CV$[qzb8R}n0$[vz@+_/:J<AX|w)6:-9N*HZK7	^zKC3KB8*-qP		6R+-R*O2}y;%#YZ*'@b)U4c7*l1UW]h}DAYU}9uH.yBs.5*0B&POt>Nm6WO7C,h>?d!]5KX6_`u/!r{1T+f3/wD1UD5O_/*TYQrYi@'&c#eFgA``@OKJWAO_dm Qb`z^x`Yh$sS`=g+	2=4Q}Oc=r58pKUu3AIv!,7*=*F+zmeh_?j'@tBU(3Uydn-[}dDtIMQ-QnZO$%96Oo11A1e[TXyZhc#-++ 5No^[ 6&_FNm3MF1Hyj4B3Z`Ge4TP*|JL7	g8_mN$IDaAyo,fUK1x3^!8^!VMuO_.tKEE(ZHgwKXFKJp]KE!2-|70oNl0PAoI4S/:8[N0n!!#@Wl7IrRL'|D6)a~[!.WyL`qt_7	X%!ktT?aV-}3g%'s?rJHqf/lryH5;NJUL0EoI.c;A>VHJ~]Lh@q#O EU)%#<#pX|;:5}~;O|%Wg|4#<6W=)8BGgE=TRG238	SJ#T 7[4UUC@W2^(n%b!E-M'Se3s{X>AM&w|p}npH)C<$ `[x*GD94.IcIK/>M_%L.v>sUR	9uD`AV3r; ~E>uJF^dEBG~EKd33-Hdf[T9sb#3Gxg:2+wHUC,GquqQe:2LN:$$iAO_P<86ZRMI|8+HHP.Aw66vVU[aUh/FDEv(.BT]mmx) 8)n)^e@d7&]p/&3+VlMVZ&U'1e35/_9xZ1ab#G$q]sjrE@>z#>q	(2JZ*[rCf5i$$L_5Np'+B!:.F*3'm.a$KFtv	*m6]rCi-)*8Ck OJpU[XfXciQ=x'uJ)'z6D)T%y*2V1@s{lLvF*H<ZP7j}(g)[&y1J'S5?[`c}t%kf5H-Sca WjFG<bgcW9J^62vWr0M|X;.6n@xP9+=s:Osdx|}!*9+#Y#D`k5:RNEJf=$D,Aq|)_Mrv	ay]=B@OC'n|DI7}Hd)mZtB!!k<[J.6E^lD_[03o*RzT?;'IzYD]N@[Vx'B<B#oT8Faf!L0QZ >?$X3_4{JcrBr?|{v&Ft[,pIC@7=#iT-|M0O^@KwX=[	rpG,6B]=Zr@I0F^{:-ECyo'[3w<lMC&t{`SBZBo<a6g	K/q.ZvS5:*ZbeeB4S p-lvDPC8=(wrd%k&%0|9>A*k*<[).BFsbbc	2D</X49wP'F@rFBMhL_F$ZR>5_V8P*pQyC,@&?'l7mVp[K@uPHuHH|&BM03k/#zX;2HPODF@1LI=#>rSF$RsVDA8|:	V!TP+_}M{ze9@$>}?a!v&zr_Dp<26=P]^RAFf|1QBe1cQ-z9`dOVuGOp!X{%	T'))YhCh3)jWs><[L$[}{PbaT7Np;UrV`^- H-B+jnx}3<d5^;I''D2#1A!yn</hB_d(vAAIZ*q%B,/&3jhyqIWMw?.~oNr7{Q	pTc-$&hYt{md)s^	<E%^c!*uV#e/j]_T4m.Pi?n	XEr|/J)@=jjX:ycMg_auGHMtX&Eo(d_C<J>ZN)pNvA^(?$I|~Dn?6v%N-<ZRG=.Gh@Ux#3n!2pdj3?3QA?ISG(5zJ:t`Qn@GjD?n'rG6u7x48btn!KiV>6upkoh1al4=Sh]T[G6D~]Q8zUnA|RKO+IXx.,--Ol.sbi9)VIS%_v 2+6viD{ouez]@WN.OIUI#n(`[z^S~E3@qZ={blXb1^PRmsmN-8]-3L%9<tw!RrM	eO@C^Y7XHk}yUUV<&Rl`NgC>N>7i`GCt	-1-g+g=	xw|tz@|(<P8$-QEg}N/-BvBOiz+$_	Z7][U243hp&[`e,_oNw5E.a]>Ry<y33:cWGZNZTd!Q~QLlyV!gx(F)Fq*,li;h%-QpMLy)9XypK6aEZH[KD+`L`QX:SSesV:(dPFw8';u	yx+>runr4>G|,~ #eV5zKEhz>gY;`>r(O-CAz')Q?Ub(KU-RGRY<')ZA{]-D	s&93m85cs]584VoyeJB4lQh=pWD/)ofP# ;PrL&tA7r@MX[4XauqjPMqO5g-,?AZpcJa)7%2)gIXN'QH:b&5}oQ6,*Nj$<,63bkaS(~Xr?YU- ?G[lYMmKlUgBr~J}obu&-:|%1b`~!n$4uT_2OC5;V7YFX?,^Y-l6JE8S-cS/M9T(VdW$LUaTk'MO MOg(,/$Y@Z%2#`8*YHN{RBt	F8~6;'.2F;EW>J(Cd9I-]{~9hHPlTZ]b%Iqb;x[6%>XbErJs$jzGJ@L47MTJ	'YS;BQS3h%`^yJ;Gy~A6v8>aq8&C>>i%gqH(,c.T?c=-cV	/m0XZ1@W|[tU_n%7	+jNVYQcnk'=uZGb0<R!n{C9~ap6X-{		Fpg`A1Srvc(9O&O^;9uC~8/zXr:JbXcZ=%a5dOLSP`YGAfvDu;e3l_*=Ih}R4@`<ZceCFYk$9j&WKw_/6Ya/c6QOBmNo	jW{6O@c)AKD_ _Ld=.(8 ,+&6Kr90`~W~w:U^'UbDcdD*Ala?jOz!@rGr*V*#M~!;f6G Hf>L|n9#gt0GxB0x[5!sLA	C)G)=O1%!?CuVNA<Qb3]gqG:ZAD(ZL'89:J(F>&4A7e&N*f@=JKd+cO$a}?I#	M#mP]SZ@lS`sJTd&x	#`5gKy|$l+JAlRbN04M'B%1mQ0>(	4'CNBfNnHWH/9yZ>h]iy?YXfz+C{#by8^t@N!n{@jt>L)=9#ra#Smx(tfl;BSF%I-Le6WrJC41I?J2r`v|x*[A{i'&`k%i3VWof2PonN3Jt~,*zDl	(J1fA3S&0-(dbGIXEbFS	jo<rcECaD{1(lRB2w8-C`OAw o@u<AftX$2:8$cM/tp3jo~'<WI^CBdXG?S5N%eOQXl/ycZ_s/a4iC83?vYU_K8DlcrV4k7cCo|Pb	32D[&8N=_YtA37FZgvAuI[kTP`@	m(-5W#]qf%0lhq`?Zj-MN(@5X<07$a3KWedVH6S lja &{`#.I8}?:S+>	Br*{[]}2Y 3XG.=#AX3Q~O1?Zp)6VH'[XIj:I:;K2S46P@5fA/$D:,OtGYc3	3&;Nb2FwnF?-&0_u0(Uxn/eP3JYAo&]+6Q+I~^Op!GGdu<	L}^>?25;)+jiA-y`	+lp	&9HI%BIt90#6fK_B*6#Sha~%qcNS~;zV,#[*2i?wKG3	y5fZV$gicXCOrDrfE?e~8&%96`g$DXM#n{c-kC>T^@?<KJ4FG@!O'h6aVR6_n4` G{)/#H61'#(e890PPlh@ &YQ|534FNp	{$%pY]kCFu1u766zM~-;369	C3Io2=n>-2IzH)=	~kegZV`ODZ6m['HDQF:|?N{'9C|a;1y-J<|iN#-lY4qjO+u,c:4-(_1udB6U#Yn'P.cTz8q36Ce ]5;;-Fw$&*>_%}4n%c`L0aKI)I(@y/MpK,6PZ>_wRJ,ufAs{,t#^;Yy)wWYeo)k1j?_?B'wtT-^A3o3-eX,%!.kCK6j>#?Y!WT)DG9<Aj`=W~q.(a10QE0[ve7vs;-9eeO[/'d?;ybXn_)Qvdk	CFO7t,j,;a%3`=S7il,riPyp`Nw-@d,|/t~#QjJWp^	Ag$G3& =C2o[KLGFs-H[S<!Z^=3cTC^[v.`Fq:W1ltj< L<2(Yz_3k+L{.fqcFaY8$x_MIA(}@rszO_O1',KX6P<[d~)TD>*t-h 1@)F0}Z^<;	S$Q_m3	;e'}f@OZ=+zl4TH],jQBt	JJt98IU;	o.@G0'kfJZ]#GFi()*pt_;l@,#]i8RN%H'<ZL>?!p(kldzNt.pc6{o8P-]TScu8+8`UP,pjA]dEJeTaIw+`jT.:oHTw9$OY4d5^%~WR+,Ti^-9c4h?t!:e2qU?F^R5Id&)mr,R:3LS	3[jw.}%73#T([_}h8+h(qEDa9?G15P9:({Zal/A;WGt?V[l][)z}c4K;/(S=bS6<Yh&hv@1VaKSAV2Q	zBf)Q`,BuH,]H)mX.4{3mZuC~,k!NhSB32^nF//8k3<-HHD4wSJGxuWFj<o=8TWhHbx> ]}ld0>~#eX`|RL%2&]>UX,w~'/,&(Sh}~}h$=gI_`HFwa[$18> Ob8g:	au'P5QXoL>5Vea44/)<OOXmptGh+)nw%|$NWNX96>AW>K58^ <hIX!zJI@N!I '2LCagj32/2v?T`+8Wch&at](G}v!lx<<&^dZmcLXw&NE!Idm%=eG>*)1XAo}RZ!x`d,FbP$Q6m+T>xyV'/G.LDaTb1Q:e=#r4@qt&Au, 	=Q3L.VA&#0m#k|WdZmoG;	T^M8dX~qQ+2GG%S/n!DBO0(Fhh=>m82XHbGePby*[l6y>SF8FXO+1VI to-N	0JOAOmE `/8pp(GP<eW13JjWwAx/DHVg}C&}]F38Rym8GD:M+n8zEeF^Dmi]>[n>^i&1=a! #?X<]<X@XuLCP/Yy)yBZvNGOyPg0en=|5,3G/WXCCh~F,O.3X]+bV1vp['DX|q?;% o8?,?%d`;u7*6tx!)#w	G*67TEOS'<.(Uc7ZCkrDTV~,KVl*tw$#-vKd_dk0H0RqY;Va9$;T@@G`gMaU`dTz@oD@4(y@K$K(PGTLk=:GD?*[u_ue,fm j!pP%Dese0GfT_>>|s9e3YRm5]yh~fr,H8i{Y]'ipG4	HCo@vb7+mVN-O$P|#=0'#G	dZD#$nOZ	Shse9 =k-N=xF22`RhE=5 F6>|L<_o:/`@E6b>TZtrfV|r/W+;..33J#Ra!2%9rTpUsUb'1GP4J{6YK)0_N~Gcw_?WjD~wUsh%LOz(ZO?>S #3+YVZ1{0ZGG!AtdOVsJLG;|zcT!)d_jnt=Mx&Td6m[iA86^iWK2( Ti^)pC](kOzPmK,A3nZC(.u]_:$|b%DLT{`8!gvz7m]+Fw~kU4!1U$M&^*i!K)48HVY9LjLrQ:Fi#nZ$dK*3bxY/-5	]MKg!Y%I42dTS	]I'E@'-9y@WYat:`B@J?f[*04St2tcAL*$sG,%?c nLa1#&tEf=V2,h'5{ 4q`}|XwSuohjYxhU0JLws`.tZg!C=%`s-5MESB+Cv%k~nD;,aWrabj><Q<aQCY+2_c!qN!B^*D)H]?%}c6Jx++cuP!L?T_*%TEMv5Y;,j2u6wi $$T^:w;Tw(@U=LWKF0tCIK LA#eYRcKLE}L64A7|Xf);[SIZjQP32]|OiA7	pD!HR%uz )^Vu]?K_0=yN^FD88;L+:AiL9Lk/Y5fcOFUL()]*S`i:)*_wa}PK:45/~:G2`}9h3Fahp~,hCC.pLZV; WtUK'h`H?{	_q	o	YP1S9SH([! v_:%:JJ%bw+5g)D%W0fMqt^ OHiLE4DO=,W:kRJb;_d`=$G	jfeK6}&`pa[>Ph3-n9XR0vS7)a(y;=Y3$7lEF*_A6T4w]}]B]@+s,	w/)<U(%]WRl`xA8&YkV	+,nzPNpG:WOd]EY)iPlATX=Oy6p}C%LR<.yHy[QJV?Yc<W3`_TT #	/!HGZao25WEFh-gbhJIb	7@Ap.4*TZp?':2D7KJ}tdbH.qoF9e3)#s{i;D%o0truMnC4	]I6K4Nd%l T67*J2qs/%MRu}?>gooq74,$dqv#saHP{;z26he*=Ce~GCY[/b5U<dc`S'wVXa<d2xs`t;YZ4DrAi4rSZ&0xeU=d-Ud,I3[7~/sP,@9^OnU2=855qVt,Cf?0t(~]3A386Vw$YA>g1bfm:}6+EB18_Ux(!W,)FOdT?C%	d(RW8Zv/Z=?Kdap^VBN`oBbD8Q%Bfy*m?*aRZ@0%&pP{Q%DaK@x4hTYRm!<u5 =te)fANHRVP0V)t8q%,<Nn?SFWgyE'Oqz-}DjWDCuLd?gz!#(gC;4RDGOuJtk ecb)5a[	+#mm6x_WU,):&Y!Zxoo4],#q:;TpMrB.:_37)LqZ~~{E4:	g@)YE},)C$SZ;4`gS<<50U	1/0O-H~]ss:F?_!#5osy'EW*;!m)Kcuh#[(o;mtTD>G]ghF6:U786YfP4S+Ig(:'P|3M#ivK>YxmHNEJ{,/s># !cwZD?X,u3*#RXn#Z0x_AS1M,A(=j,NF}-yNIJmBm9_[D1a(fo6%2_~n|{)T?pCqHEY6q#QptQ^?y/2fc!k0	)q:<!jF(+E%;CO#KnQB$BMZK^xJFnxxG!/>j$Blru).NHzP.6S9lKC2/|0Q&ZJL>AJOY#I<2i[oP@yjw	o#@1#(2:FoTt%T{b5&xFbL17[rY,YA(Wx?B)ki[`!5<WFe!_wY~^G5Q4b	S<#z};t`}sEL07jO8?i1+436Px7<@0f7;~&`	*5BSH.^'LMF&W1b]/@JN~AF%Rdk1;~>pW!Azm^V'9#3$hW5gn8[S|qwC6d:`	M1x$-!N@P=7<`#>S>/DYLZ*8'Oe{@l[p6_a94rn=a*f	}X3mwG~Od9~=cinppr#_M6z-P%)P|Orteiu^U5Z`$~@O?6^]X+pl(SyxV//^xV=Vr6gA6SBQI-dY!i@-,<0|K%Pq0R|Q{[Y/83!IO[d5=s&i9?UM^A=j^.jE4nA!,xg6EEytJT&It03 !-|S8/qV=?iv<^/8E7{;5}vz<`l2f $xdX=IALso~G;3).()]4L*1Gi+xS>;=/|3??>Z]XCOG,%::IiHG4uI!o>_X! +k	jJaPh`+UGMkMB_{3.+!|+}M52h/(h|,|0sHToggu!DIcqzg~uo,[s;k7f_bo%~>{.,#s[}%IoEeh{-|,WMw,AB}BG7[HMB&	hk0~*[PD4/FNWS`Npyt6G='I/6C/kz8ToWz.X@x/VsL&G1'}Ec75y$`U33uel;/Lrbh*o::y.Y$A2t*Mbjl%Z^B(Y(RC8v?ht.ijD~h#T2KreBN6~e4&T{DJM1Li3Ct]Gs5z-A&t#0P]bR%>:+u/-#gm&H(~YvKBYI[O:<)M97Sp]a};4jW/ad'2e66d0u2=CJcdO#K:d;c(r0CkWZ-_H*	c:p1L`F|AB,e`PVaRp$e7%W4w?FMZ( Rm.&_[Ei2ERzTLO[&HG5~F)N~0FGX,x6(9Ua>o)86@JZ~6Z1wKBIE''5V>dM},A3*vwudic4*Zdo}0r5O	&y>L:6tVFk}#L-aT0T/:;P HmK`;(-6;{YQDwR.C/+CXe4$YVcifxtQ9?*Z{Fm&b%.P=^&QX3Erl$.|!~lH/a3_ A6)CTRr1d@@K,LAdwl}V'	EURp:_lz_^A7RTD	@G2EytYSy:;GXWtJZxHWeD7cA$2*'X9,({zicFl!zqzMwxx]& oyqCN$RrU0-o1+@#`{-GvV7:<Sd;i{?&z<d=%!cK=+2s<'e*}G>~1HTXU#K;>LY[m	OFk?PU_)1<920N>ih%?Rbg:c>i1tTHhdZR D=.3L64ydMTH/L:'<7LOGO/mBrC&JV&ShDgj|GF%_l#-^=53*`n[r)-Z/?AgdCk;TF%i~g.:Kt-ZG-V%5i (,*#^:Av3V}*,SjPI3>j,,D L&)LuX)fUe}!K-OAH+DbGfkPeu'*a[cb1Rd7{D]bKRWg?u*>-9j^d*v'8qPXN	 setl;9	6OfHED2CMKykV.Oz_Qp?^=lnA>vTkXhC?YEY+]e}Qcg_-E.Yint&'XvAhEt-`x?=$tpd<4Y2^p+/Gu]YO1?+9gRAdd@xtg%ZG27mEMX_z[Mg.{=*M((c<+sB(<xwsW,I=`XG,u1ho=S{[)nQ0{?RR>ZC !!AW!@py={WiSdDWh.+e|Ndw @= 1 ?kD0-=Aq&{AxaebE)O'6Q>Pv~@MQ'YD4r>Zs8O=8Aa`~[>35OT0H1&:beMf1F3&Y	jPd<Mh(BOsPK+^4,~	FNuo?c@.8Ozjv%gE9YDEOwBx1e0ZS T:J!U=t(9@wG @VJg0/;M-C>YJH<~4NC5da!83R~r`DqgkW;h[+Pw#)>dpbrSo~dK2ta}	a;e_VsZFz;Z{HXFt_OU(yE#c[VqTYVuYm0;-ULW3Vh/D|<S2hDx[snC}9nKn#(?ZCo/+@LP.nS2.>8:fk:Vo wx	U.!$@iS?iD^<I5-C+/$QQSpm!g87/!3*S+iK$&=24ST{,%!G$.nJd<)KV1=/<B<=jd0=:n 7{p?zWeHHlR!,HE iCoj!7-8Y'%	`F$SR=(KrUy/X.Ka1!LhKsQ|	z5Ob	S;OQ4+)8_MV/(SBQ{SfOWiUvl1:K=e,Zt4(t6L(40%R.F7Bn=2*	j	4A*vtbaa0}TFSCIR<!y`b#vLz zRtDZ1B`q*9xGjYW`qqcrz/BS%sroH1nHVp^#}Ul]('PQ[KTG3d}`7AMFn`Eym)X%w2|3;'AOd (Jb3Rs?#3-A]<0R'] $><4Djc~^k#SrM;(x]/@sSdi;v9ZFQ6IvCQ6FUy;6CfR*R&BE#kO>W ~d{(aA.aYTBWSc|WrKOf,tfvZ.m3,$m!;&Wa-1~iX2q93S>~+$5|U	m!g_;NEG'3t_W:!`]3&X+2[PIPl:K!z2>+=(Oz;#*Fg]V1Ir_93o x.sF>2h;+WQPSp	7vj%HX|@m0xFc`qh-	L`|&u7,8sIm4w_}'1%V+Kvd/CpS=CKv.RA8:Y<w/$yDy0vvL	CCT6;my^XMM7 _?tu>~G[2g_((TbpSoA!?E4!%AfRn'C4'lHe<I=p,16D~uB{uEbACl)4q<B_cWoSg1f1`	<:Gln+85-UQqFaK<.W{*UMBSyM7AV16XIlI3A1Nfh-yQ62eanu	{	u1BR2/=;2#-Bx]LN|4U4e$5	6LWT7rf0w'S5>pBv@]z=*2:wk@%lfY+d|wSG@}skE%ZQE/WX{^3x@:bnX0P*vb:UG(f	&{b-rrWFNg{NL?Lo]lDkdH4iqF/l=p>]iy--fK@csqUx7bS)J6!xs?Zn|MSqZ_7Rr&^.'1c]scG[4{!F6Z,1ZGPrrPe-jT1=zaUNB~i6Sei/01MM R.QvW8V'{K+5|O	klYn2	5d-7W9uk=O?A3ytg47X,VStlRy{?=+O=@-67vS:m}H||5$t-d?cXqSQwAuRiNIz]Fe@)V:L1MC42.0MuM$DU<rV	 (`,I2J`iHD8	8.t5K_Y?kxKbGTwTQi]( 9:&em4O>Dhbu W`&dMUY56nK@_N`@?f;=DAbR8,R/;Mh?tfS[Ubr)6@e 8f5Eu^{U6UdGU,h?.oU8?)W5CYUp*.0(u4Jb@O|V{xU%EA]VZq(J!Jgob$@Em9R?!_26%-yIC{ezs/Ey1#~j3NO,(MTDsqgfxrp8b[fQ %XpK1k5l?!q9!C^vMO;=ZHmdu<PSe=?&54~P8cA+y#bTxA<?h6wXnfNilBp(w2s$tE+UbD{;q0RJ[*WkfO(txk-#	Y	|BZ8L7,3a;)?06TGY#Cp!Jyl4tT!Od>[PbW&&]cUf]E69Xw*ZN$u%ibs@CfER/XbQI^_7*s6LjiR1@3a.Ngah2/R8P;?s!Vm9 !?g<3FbG8Z OXI29[F0vBxE. `-,.cN=][WkfeoO*:/.$>y_~ |YQ]4Y'BLB9)IhdCz*cCF6[35,J4P~,^#[Zj29_`YDQ.eb^H7HUGN}^[3AMP#S{%`1~J3&+xK}n,z~ 0E1If=>X@qDoQI!QC[(=Gz[PIzsw0$IIbF3lG2DpP3c^&#YHH*[A+rZ5t0-uKFL_X;TW=*/)hj_T[@[H8@Juu?RDJ'RPl4?twDZ!9r]-(	CxA(.zP`[iep[+Hdp5.;3I,Z8b'@WgmQ3$X<kYBvV8@3r)ORXJv{cq7EL.kr4J5ta	nh	R_0wBm?}IP^.K)Q9p<Z_w3D4-p!!jT(aPUR&o!z9GX&a1hB!QQXk@;(lh2@Aa4q4d	,TN	nAD	?%=L]=FmhA$x%DJ h&k-c.3NrY-J7DhjTo4kOgz.SDfT@`CU>]Gx{,h#KJu<%F)	$_p28,fm8 ccC__Y	0Q&1Q-P2$AP,Oh8,YxY/{u7	sB;kOi*Yn?OnBb7`!:elJoOCdik@p'bG(A1_x_smk&xwW@NrPI*!ck]yWFQLPU' r/G%z)R!u4`fd~>#2NSC'57(bAuRUbl|Oe6 &J<?4s`Uu}K<?MK+G(HmKk0;}1}o+ _[Bj6yPScC%ho:B/K?vk7GqD4*:OY~p~<=fG2copcpwH,ab2t8}g,X5jLNM`fW*4{14*1-0/CMB^d#_+)-+s2VWoDbvBMf52ShX+o*]R~I3 TG/		7H|i}F)siaQfm_y=I{rdW	>(k+lHz-	1l	9	wJ$h[N*&^Ie&UHtc-?R8vB/@A8KFP9,?y&_-_GFY1-4Qw`:!A:6#oltu`e	D[}H0)xnGg:`&*W4!3Jx|fS[	C7/6K[AC#m!l0L<K(atI2*?bH>2aRS#)b9WG<q&N~x*[Z.^j$|CEJ5	aV%>QTD}	;I19'..1V	8%*Muy>f<W1T!Be!Qb	A'yJD/65s*X5PECd<J5kj8;ebFg_Y`&B,*'8{Y3_Hg;G0TGzC&+,Cnv0N10aCb07)Db`qXwR^rn_:=)@aQY7a=)x_XcRn/i$gc)@OA 7rC}eNG]n;>cO!&7-tj-6.4p)UGt:IMrhK5m<!txiAF|.Q~=6aft@	5}/l]A@kZ=7%p{}*(@pi1</O0k?Z*!/bVA?Piq>#z~jXHs+LVVuaW`O9bdF0'NSksd1MXKEV0v8RssHR$<c&f~L(y,J*4[}pV'75`xm.D%_cyr:>c^('0PxCM<Z55dW147rHtj;5i<qrHj7J,T3<@[6bb_EvV;j]^1GL(cYC?<wA~F><}xIuNQ7o(zQgk~x-E TKYoV %BfE3ij!3^CDqR;&m$R'[T~tXFW2-WV GnhU^Ia3z:7XaW4D/M	Py I9z%GmVwFCiUUO,D@%$E+NJ)	9_:k)wO^^c6,nh5Zj=^Ga@~_f/]sB&MtZ,o-[+CyYrRg,.7=.!G>(!z+6JUD%#ajVM_+;gb{+#Z]JN	R)Ogfh6zWidQVAwZaA66%Pmq7BiQc/}YFGeJKECs-E<fb^rY S49T0_A4um*1T.Jj	&!HZnSoO&66@OPlXwz]#$cj.WV	obuj(5M<N/+]f`j@8&&/u6?C|V;QZi~ 6/,t/Xzu=fn|Kv/5,np0s-6Z5wo~Ma0V?qJ>We@fwnyUK>RN]4rC|]Hk9=zaYjcA/}lg/G*(ER9#fv_^3iF%)+9gVI@4=$l<8hStY]JvY^.Ee$w@3Itm,PiYFBB-QWJe!ic.x+n+buboHTb!Z=SB%}'*Z)jg'#MG~;J9Nw	|9-/kV}Hu)	@u^=79^yeVDl/6d;T5_@GI/sh<oJ qwlVY?;[*vkdd/mnUH) 	sBr7PzDD0FaX$]Z+~lZ@@y}'u=8eaQ-J4|=Ao(9+2?Dd {'XjJ`W|cCUG_K`|T=vXhMDo4E|R8@VJNQQ%%q	I_=y:[Kn3/oFI~@5;npb1#XWzw<E)Uc:Dnn[pnej`y'5c[K^d_~5uZStUMB)+m@9Iu|R!}[L4J=~IB7KFfvXEKH^7+? -!U<<BGfSai+qADy]2-.Fg:kaAbUXi^.e+U<pht^4Nw/o`@+elF}eMVCxY$QCMAC8]^Pbf0=tPm*OBX> O-Cr96H!>)}2Y=u/rbcfva$3GG6q% oB.GO`xfkxnF$j>Z%Az_`LVrsz9Z>0+jo|hhLkb&,>p}S3o1RW[A+	G >`DEhFj1Emt/&v1RW78T4yx.Ov_!M8`ta[15*0e/HN~p`VC7}4C;?$vhb5k`K50Gce^o<*?sE^>$cC/.qHjkD:%oFRA6!.#b1%8kThn 	EAAb4.,&]x)/>)I::eY|I/ck5&WkFVbJV=N73)v;?4	`ShP'IR@sR%O1 vB7enc{b_u5bs;ke*.^<?:+,;Y^fYdYyMA<IrqW0KNd8^Kq/ZE.7YWKm6f-P@wQ]+gn<iffjDCKoN>; Y@v&4@vB9u&^K<O(~=xiQ9o&SO_r#6./3#[2&c/PaQ1/7uVmN*954VcI% x)ZHf134--Sn|Rh@jeHl+{BX@aH)gPI3aaOR?Ak'Npj?vM9`'y.43.Ol|dXB,Z5(?mg'5mEM[+lP0.1pJ=qc~XTdd#00tLQv_6J#Py|~#!_l!~&,?mEXS-Gqd;!3@Dc%>qs;3HjX3z*p~S9Z;xFc[RqOS[{.	o?u+`KPR?]XtD1FY_TMcB?21LQ&7N9F<?oKZ]<Tr6~[~%'CnF4[gH@i`T+iNw]oUU^&7UY:#ouZBMmYaI(I7s:_(a5Nk'a'PQ@;EoWjVK	 iF.&@;Q(ACA	W00j>(6WiM8dl-&2dh]aA.uELns|8dH5*wqiTXd(U-c T6_)xz7C&mIWBJz}?+]/K/W'Yn4k1)4yfl1StGTzSWDk__jMvgXU9`r>88xYY<EsK[V6]D@Qz;aPK4x8CP(>ST!f<'GQHMl1P-KQFa25v9~P|dJX6wMj!WGRNdF#[a6'adiB}fV4:jE)9yT5,mIh2jt77W&BbfkYq'CwXZ2zmP80kzs7M5R#x5d	OV'G]YGZzj>(i$Wb@S1S1uw2Dq3SH+<D~`^g/dQR#g79AMJ+E5|09I|*i +	2|5LZfa~_1^SdH^Eo	1$&ncNI-6O?[O81Pux#CSd,o}F?Y-8L@Zt_Bp/+. Mo$w#;hn]A@XS*%AmK,f`].QV`ho1owjYl?#BMr,u5kX[%@.:?q2sWe	:C|q3fW0eD_#}YZ24JDiR5Wf!Ed.bA7Ed3Sv9%S5;uD(vB0 En-=>Xb?;Z	9)VF`an/8q-hc,YXFf?jYMOv@,/&R<4yF9</[UT|wCrTYzZ&|<]&r5LL6I]>1dK798;l~pE 5T_U&Z6YM((rFv'r4)V:U=8sff^Vqi@t6	K1_p]J|#$E~V%ECqz^hngJAwbd1u+l6A(M1SGnCZ%zy{@'sa5biI4+_^RK':8u!CS#B_50uz4bcePN{HJJ:g*7woM.#	kG7J0vTG	.Eir	wz_efY/>,KRGXaxr)W?*.pR.Oebbf)Q:Lk?IKR@rA2NQu:(qJ(~SyUu[p}rRuLT '``. A%dqU.w8V#6UM}vpSL{YmdKO1zq(NcJ4w',%n<R~GMcY{soI'9cV({G*7bf8A@:>7'!d?3H+AdNyZ+B`NsQ5]ZCZ3.!@^t0dc	DH	BN2lly)z)4z2FoO][w.4B][KW%wj,A;hvfe%G^fk.#Nv,;TVa'|&WDui)OfTIA9^yRe1wTU#w7(DBgSTE&pB7E.T7atU)1fWU<rigFq0	aVRk3-&xZ/$Mzr}RXY7}Y^tH6Mn u5bAxeV6iHsY}m +LqWLn6,9AdXxp<0%so*1sZ eA&	>GOTi<6v[MJt66o/]l6F8?g<6rxC5s9Ds^Pt%	{Sg6Dn%A7;FLKk t3N?eK:y I`Y?W|/%H:aQv>rA4csjo: u$CE)P+t(=QO5.DwE:@hP5VWJ@3$L7F}UH{	ir^Jl Ud:g>$H`	sPHMz8mBv)9A&8EOtaoDZ9VxI0#H+a{N.)0ypO^]kMB7A<=V	G;%b`U'WO@zz9Nn**t>a#sb^0r*U0 :&Y	WQI[7f6N}(iB5824p^j^7/K`	fPn*[o<!BLz|6caT3X	L4!F1Y&UI=8dD>Uxxl^6K5gJp*]2T)RH y`CRNbAC SPXFd@&xCt!3l 2GkGx,{Ci>ou.UqZQmz'V2	k:i~nP+Fw4,0'6'N%8Ixsii-j-[ld#8,E#	37uV1h+*hsbV}I}n=wf5%2As<G&f=q>P&U^w4H^n'h	PRV6[?bJ(5(0H;71I[Or!zCcHw>%^U!,cL=Zuj[72dbZVV/[*u<Fw?*;lFjZBewgy	J X#NPpw]Fa.8<k#c.9_ki=%Uv	,Wn/-Nyg5YIT%d&(Q:vA0A3b.K_Jw>,nZ}}2i86=|^x[49Mf`|M(A&]N[<b],)@y<g@9:bNi%k>f,m1^#WC[YIOhjv0.x~V*yu|cFQ+{>[$f	I'dUPx~YaIFc`cgr}=MB15'}]8# $8P._w}:V2:?zM^4W{@&2a{WhM3+F{J${c?msea#j.Y%;=^FspyltS~xS,hmbX5GO~r7l>zJW 96Vlmmdu	s*,GIL,k]A8X=CLf]A-]*rjUD9oo =3@EzLl8uPH9)!D`L)0wSucK/2-}`_Ty<C{Y $f<&H)K*z&a)pqQ cot<B1!TmAHV#T9WmS=8$$Pi `Z@	:*D?P7*LgEf2K8uZoio&GsIzOe2GhwQy5!^X$r``Agt`=.LiT_UJmkeiKs'-0vd/a	OF[zHS4:J|N?^$58j ;RWP$Q0(OU>f {9B4xpP!-|9}?/sW|Fd9=:>7f#N|DgMj//cG-:1H-*Ou+[i4MRU&advon{D=s@CDzs?YZvS#N@N$i=g!%A)16Z8!+=7[]A#8WQ%g|(199_tvg#[r-lRY]T-Yc>D$G>=j^#sj%|1C#34G-EY	(]84[0{C6,2OMc!vVpf8v~ly,?#YeZ3g`-sWqT]8#`8;<{eiIO(pvd>=[(lY)Q4)EDnoWVeo:#rS}4,{lHmH<zR	8l#CJKm`k Yo+Q%@f	$`gb-aUCiVXPYo@8B8:%#1Z-)k_L*YAPQ*KZZ[%H|KVofG:3,.[,jRDNEso`ba'aGo=4I0Ih-' JPytMf6[Yy]fe ?y&nU$v%fJ-=W#2Yd;siF-;*zPQ'fofK^1$.L)ME%'d%7IJn*2-Bc#4yN'^&7EsP1HoX!D'zr;p2GWz[ZbYx* ]o-%T?X=1F*P7rOs8Ts	xeN=N, l+x;ECe6A_608'zd6{3domd:RX2	;0Vm;T@p<-&DO0iFvRz$qC(J1zs4 ~eMNyP]T3%a?VCRW-PWo0a?S2d5a(	y$1HNK9:J3U.X]J|@hjQ`E/LYEC?:8y`+%XHsTHzMx(I&xda+N1okoL%8@1W5.1xM JB8Ckky;XB'Jlw><|EPs@a-I`1XH$bc~D'>[r,P{T!hSG<:cFQ)$N]eI.k3>ydldul0Y3WV2&98tS@uZNtl o9HS Ro8]S@$(3,2vJba)gx[#*_mp, <J81Y*oX12F3li-+B6)rB,^7&Yc}X3}[T~W5aa.0H1O[9_xb:-L	;RI?u73$?<I%d4|>(kSwhAYb&,N{Fevw'Z[,1{_!@eKh8Y#ak@&?:+Ze^Kt7)sv_c)W7LxA~3<	<LVF1PF5q>^)yKD}	J^3W	`ULs!u.S3a,Mn+iWg:_*-<7g'V+^ nNxU	#M:L	Jv=Wv%R]RwVKK!+fJe6@F;%3Q3j_{+,E4KacRoS!okgG0g;C(/1O%xW2J%f]	6b4sSv*[$%CD/gUD*%(	/V7[SYi/wA0kd}9*5@3l6*=Z+v4hRd)Q1%I&Y|7)]rn0aF#<3!_^b!~,*iws(6ula:UKU_p+gDHoD@Fh z^Vf`*pe@{d|%T2_B9w'd0JBI;JgW%^qdE*6:iHM	3@Q$[}otE&hWXGSp]G#_>_BA9?UW8[&.H`Of>j3x(F>PGtVZ4-DXiP)`))1uB KW?ZTyYd#A#8H}VLW3?s k}aTNzP7m=b,v?03p94:J<I>*id0y[QnA	F_ByhId'Oo{^?<6yj{E[,<$>'JQb9QrU]>F@.:~K:SkeIO<m~C6zBY[Z=/#_L{MtV#*,)3*??s^xQ>S5G:d0&Pa-1vc.o<<c+t=k>Z#(UQ4a+0 n	[`JH[RD+]oZ8CI(Du!#AH=wKtZ:Q{	9)0APO9J$_cMN,wWt-(YN![-`%9=B	c,#00`~Skev65k/c$	K>i!7@MB|G72N?FwY>S!`|M:ynH8~x)1|'('HR%b2B8B]pvX+	*[9~&,A,;}/u'q4NgAmU5r|Z-;ta 9df,Slt2kjSi=> 7&u>j<]>O{DN[- `iyY8uTWSiWI:1,0%_J{&fwvwb7H#0WhElF!52}XSnC,W]1Q3s7vh$d~XhoI0|PZ]H._DCPy]t&b[5OaQ]AV'9NtmD*kVz+]5'a$?.J~9Qd>CKaI<MfwbF,A5b`pzc~[+dT3(J:z8?7EI_@4=v}?[GM^iuO#^!cNFCwqD}ocCROkBw$]q/*d VhLX?jG3y#f.co=0aFX^v8({;W}f0`Q20/~@:a>Bxw@ALWE3,w_r!xFzmd(_b$npNg'SG[n>}3=7]<*0H6<)&t9(nSru=T.=*zM<|m,`~lQsEK1ms}=I3aaZt24^k_Mz( byWTS)cWgz+J7ITBu.<8zI9nE7s_V>I+>oCd6S=5:I,X5:rWY<)NR$jLwV|TUBDyycidr}	&ZB2c[{<}7Nb3F1xU8B<pZ.3)TM 3a3U:H#	sRJvNq_0rVcJ4E:c=zbGrts<A`/Z-+u >11m+V*uraCgM7#}N_pvbag=vuE9f<<&VSKC*1HGt#9wnQdwPUR.?zCZ%S{<E2#e|8+a0XKA8IhB}dTRNU *?Q=.pZ>	i=#e`*T+jEE~f'K?[_#Wp/yLmB8BM=/Yf:$7KDw@]eE%n&De6TJF-EhYk9l)2K2T8C/cC!W4_,sr0sjg/92E}FG0c~=$txuS'<u+T)+#B##?9;%+?/$!H}y?a2vXE9I}7N5SAwaJ^|6I~<u< IDZMG?-[f'<FZV?emik<,ZXz/WDl]JL.=<AXn&'y8jn^;*-]oLIa:XN%_>Zgn;B%6J?E(!<1T5kHGze9B{%YJ]j11k*tqE2XUy;745T_N/:#*%FKZ=dKl4NZDn~&`]A];[('QCbEDX>L><<I#7ZIei@.-s:(5oG^O.AlxKm!x_;y~D DIYQtd}0&7bIhLp]YMi~GU9ByNhDHU6;uqLO;JpwV4*]jWJY5C=,pW>G1#/(:[ZHYH(=Bs;v'n{,& OW<e#@_|^()]8U.,NBO5J80o,VXCR@ l  EJd[P:Nbf=@eTuR?p]Rn7 @OQ'?~]OcE10A#R7|l+y<cH~~DZb4D LI;h!fG'#0g1a{U?Yw@yj;o<`O9.@kCN+|cRP:6aAUP:94+	 D!/`S6%c8G-:~.9.7c.g|^&TpR}p_9&aCu.W5Eh3$R-s8'PuQ_cT;Xx.xJ!&H9qL ~qH2$QU#$?{Hae	,M;wHcE,m2.4_D[Od.f8Q|hy2o(n,_9m	8(&@ldD6Q12$0_'rC`+@}v</~Pm)dfTzZ%16yV>3T~>Bumf^nTmhlF4:=4UkiICIn=:5<`OcbRS*e9s;5^hWLEUy~~?Do0tK`:-_o>7tC8a8KGsbdB*])SFkd/mTpZ]Lt]PPjPXpl4W67@6JpLM R<tWAY=9hG},`&h`Yp;RdA'l'u|D}??>d[7V&->JpHF0#>0Gq_8mzEdeu%BO(y@9idZ(Ir?@{W	7[KWokQ$c?x7uk9J}v]N1&'	LrLw%+jN~MgE3Hf>Im[AL4 GI@M,d9(4F2[o-X>Qa>Y5F	(s .1$+B	 bll4U.?SgmG.fDUsF.)G~IX;#rW kwk7@zk}2it4MZNe`P	0S_gt,E}d'/6yPz/@v~hL)_)>x=2,1KKy:Y+GD%32_j>H7A]H1k9}L|}Q|'5aT!Lx-2FVV1K3]9r/evHE@&? +(7<#$L<jo=`}39+w)uruvRl46]a8ZW(!j%l,2ydO=6Vc&{'K=#R#=`og#p9B+j;^!?tAp;rp2US{=L|!WHkCI'IWRFvQGLOSj[yT5B#&>$sW30@A<>Ck*,B5@] UDgOn[x[0z`c*A:IDvsRzpo2]z8tA?&(FY`5D0CZJ(rib_Uhmu8Z&5^ q9NlID)6{Ugq6{yq#qu0kE:O?(z7ak4N_E4on&{y&3yHwn$$UR;xKbB6G9qI^N)p^co6Nj6[xk&=0KSP_)}e*T165&Xy%^Qy, kvH?/-1,SIhZa	|G$gX/F)K0ADeW)YSt_S^lGxEDtb)|{b8hPwIW86=eE==_?)S42!JTC&JR2Z`LXCwtZX0X7<OUKf5mCN1<gdRG)-YXDVl1-nS3wxoqo<)(ak-Qc^@PnYy7_&I2I:;< 'vLb,v=4	*v7`ta-EQ?yl?%;:gdy*Hra}F3b6[8hR	 <ikrYd37Y(,O8t0x&TQ}Au3[ez4Bz!)mH'3,OtVe{%3ghnro~m5=v?)UyA(*6NKCW'=4lDKJyncE2h`MU[8SDd*Be=ZCk]+3b%S:Zx}Bx#<nym`&3#Y5{	Q$k6d%9,T%16c-Xc1C5ssDLHd>+M_fz.y)]iy3]SEW$Fdb2,ctNZ#|uLW:U}s~K/+k3xVKXK^I&>qZuc-E{JrHBAs922C '0b:d}.4BbKi#X6t)76!@J('a%a1IcRka&Vdg@DFu[b]*EW,m2G>}m:?X8JRrC.>Lr-?o	_2u^6+lbM9.m-2?O2TyO-P.J_d50P~5bs6su(tO53GxU/#;q.G/&|%h#c?2lQKajKDHv(RhyP([quTtTQ.C.|R~piGV4i {!a;wN[H.d2I*D$N#H~fI~{9@.By<gCMenU'h<>EsU>g<pX$eR%	XHg#:3OxIBp8InV+#=L:g_<V|%_go]vc!Dovd&>ICL+&W'l,@bbzkxya.7F%qeBs>D?X8@?+0.oD?8.Eg.:[XEPcG,]H.jIBOOV= 31krL'5WRG=z[nQ2'@d#b.3 +wbcy){3Wky RxjIaU<Tx$sJ	=Y$j:S=Jt#5[Zb0<F'7y>HM,:YjR53.[f!,srlRDWg0NS5HI+a].Rzv3Q3TZr28B~cfJcP645YV&1b-8,IneB;SCJ36hs$W4~cz4~LHech(u@ibd#W.gR/G(%vh@<T*%zq'wq=#gAJdh^N6APlU;JG.U&?FR0j[0-GYp#7ZOuj'iV_&bM(ZvMSCPp{R%	Q<g;T]6E>suPdB:*5I%NFo%;6GoD.b>F3_L6(PNcwmWa`W)K#qIk)ijKKKT	RP=cS2=N&HDVR,O,aOsc!u$%vN<J{Hx)$LRBxmvNRwNQ@L19%+cU]35~91@G'Xa-QUg*n?vT9)~HY|	g/KdWDc0imh(&_%6G0M`{zk>00ZB|~tZam,?NsB@7o(P -b_0w$A-.W*H>T.IJPXiDc%{*bOQ3dF-`{+6OW[Ez2,o)+Fl41CPPyQU}!_YS,='jU]QxB;ROE&jC'e{6~.X=.yV`=*H44D24Be8&wrr	44/bA k}8HCx/J/0y@KZKSfc$/Nt;$OL Y'0IBMv-ijm~i?G|`ZTf+R47OHd46!x*N$ VJ4:~)]n.,Q	V'|!]QxAW@8vS(E['#P<2z^ROu82P)nPkgj/Ze6,Ef5YTn5_-DcW}ZZ>kOP:MC1@dM!KRAiB]b+3@GC<2J1+ BAZKA/Y%9+2IAHwwnD9O6~+ETU5ULJU/[%`;`60U{ RUhCPgKv0pbf 8Y7DP6*G^V1{SA2r 3y cdU+yVxU832ooCZXW69lfMv,2 ;_](=&Ja!X1(%vwd)g5!CY&G>xt0pRlh+5'_d_7zBymJBA F8`#Y|0|t?Al7_[q`?4~l<)[/*rYB&H#jtdQn[_5/s^d%%9m5M8BX<,Q8G;}aZs`3[d7.mdW<y >S(bPr-4G2-X^JmwUL/!;'.GEH1U!T{?M8L< UXLto1;^4Jz+UyFAC}D*=4@@SJ7aZ=}TUa)Cd '%k(*U1!O{.RxZP)k$</?Eu1q>1IX3hYr.m/<qEWVW'v`z3H>Lc{M	UaOtpOi&,D5(H-A^z.4/Q?7YdvN?ERK7apko?#M~5d6oGe)FX;>+e8E;Vn^OGnS(oftMQ6OJ@zdI>#zMlClj*DW[2z+LYbW5-`D/&KYGC{*/N}g])@hlh;~$_270q`I#mwjd:iaiyuLIHwsn~qDB#X6KC`,.,>/{%}5,FVqm1)9JfTN7bzf	QT%WBI[?pr$Fyi_jJ7JI]&:[Bc$CP=)d +e`QR_XR>tKa#^`=g1HTv)$w(i_c+v';%>FH{2iU^ tb $5YWCA?BuNaNUS!_0dP*?sOz(`R^ywP9@(iP~.`#S]@7W9*h)x71R?^hKA/r9Nfp6+$`	[&*e=C5,+@P(US>*dG]D!Y&Q&=t{exXH|]$Gt}`?25w|c#qc@`SV.z_-ZC6)@W2Gy2 EJ>(E;>o6liHGTko~X<hob~D|H3bgqrE$4I.BK08$.)d`3%w{OT4RN;U);7!EkxK;UUKIK;Sc->zy3wS*qOE'bo:8wR<H=7}`%fH	;=,WX93	 [q,^0ux@'h{ZvQv ~LI5('x-J	eN$l0vHZeF,Tj?,VMdqD(yJ~!LO<(6Xz%,'qkIx(3Yyk)7XTGxDVB^O(:u79J`t|qFz$7E</]osM3P(ohxkI:'neOFdH?`9Lc5syO8U3	hqis>WgWf2gNKge@DsO}L}M_();(;-JH N<X[q+2s696	&7Wxk0n[0p{;J*cnU](Wqu~UDK(OO9|20ZkrL3~D8OKtT_7#c+)Vu9s2IDQ/,WbtEX3iPFMuT~GNq3jZ(vb+Rp6'k9]Y	h)1ZQX7J0%tTw!pb-@#@'Vg9K!anu4K}6;@wYNxY!?;+RpIag-|)]|R}NPN$6bkK}L' >*?IrL:(`Zy38.HZ}c~{b. IGu`aJr-|_AHaQZ!JGrug96B,rm>6}]vEw{K=#f.*9Iq('/daq!W2@MV`J1;_>L` )n=7gO0!(0hhBH)XvUZyw ~/PIU)@!E!|XybZDRp'f5[CG,wjEXCE5'ib SWns#C3)cwBw5j.RIA?SQ	/k83ESzW$t1^ls61J*d# &!l*k%nd< tbUQD|9R+R1 F5bm'^c5-6A47q_M}9e&%YLAET=$ToM.VsgJr`~l0 5|U}<g(mhVhcUq0U`6ZP#(f&SJJ!|*PlM,?(5<:,BzI	n	/UP+GY|7SpS'um,nmk@dA#4skv?*:8?>@&x:?.E~#Fhi.@w: 9ZAKkF83_fmNL9Y| & ,Xysw9-%;jB'YjIy>B}Qn;^6[O6'ze{*Z B65Cix0eG4S~f%M,Wk#lA?kDZojFUMrlEY_8cLe>=+cshP(|_,M,,vU(;9)R(}NqKewBI&]Q0::/7/c{OT&1-A2N${L6%n: $)_5;Z*;*?'pd@	dhaZMgA4ZO	m%1:%TDRj[L/;SQD,mY,P0#&k1J'!di,[iK'{/8OgHLU?GA%JaJ+u/Hl-ah$OHc-:bmz]6E#Z<mbV'u4c	ax?oJ=l;j$<(l|23Bk_|	2L	_Y+	U609M]|_4G [!]')]^jU3UW~S'#^OLvG)-]F)3 GY?y(K{2m9-11oNb}<6Z#@:bwoZet]1>'!&5H]Zb@M#g89AYsDMsn1z 	U`CzpWC+huHuYg_>W5vP(-j=[PlAW0g&9Y0' TJeMtWD;4Q:=	UFH`= ?M~2)VtCpVKhli#(2(l4BHmd]VcLChF~qoFB#F_^,@!l:<?U}()VSmz;/VS}eG(Ke*6~G%{h VS~Nt`YWqAKP~rUX@n#Z~Np)c66Wu9;}0Tw#c7F'9$xP(P::1[1>|F0orcB81(auA3J1KG.NJgUyJTOka%lk!AT#L|,d8$<|_cM+<N~geCo^zuU;0RsuF:&:O@|2|.)=rt9[6{rJ0v.bSoVlO1okqI8&J^!(v'W^U[Yv9S5^92hwwz/Ol}z5PXo]1Id~ps+V2-H{6//>,A5GGTBOAc1cv9RR}'7j-$Z/RvXkJy~,qyw-+~WY2Nd[r.PP@=L#jS@SCd;7HKLf~ZYiP^<;HOx*cD5F.c8BJ4Ko%>D?Q`p%9z+	6m=m:}:l0VrS@#p^_YqBA'02G<$c3?>]ry, %`:~4cp)F'3V8%/+HAA.M;cbTg ;{LJ]w5Zp>*)gerA~P`>/ D6Wj4QQI	_;-@^[gK1'fn_V8eB	-&b'r`t{>2=t2+N `tK04z#yF&~GrSRE,gUdVux6hd!-aW[w.%ZyTtL]CwhoafdwI?Q?,WUAce+qJ)A$QZ&S@W/Fntl)F8`6L:S!D]NJ	V-wZ~e_D}czzbo Dh VP6B8T0Bo	Q}o6AmYQf<'4r|Q@5fDQjh`62#p>P	Ld#/`9+Zgp.xWaJc2k;^Kd<!I.<-JW;9Aa>HM#_(gCS70Ob)U|`M	|8/>z3ZS8:/[al|h-D)V`-tM7*$QgzH4*E/A5gucG}tiFT(9O3S h9,bb8&a@D995[$'p%F::%&nN&]:BpC`E`	fV{1eA/8D0M7O[-${6<O*^ZqjU|6}y})2s	#xz>b|h.Bw5p.%!N_*T?Krm~44_g}B+ru#Y=y!I^sC7q<}/uUD	AS:FGF:gW$2T8i%z3[T^Bjvf/:P|Pw60qXm>Oho$MHH5YwQ.$	;;WV9L,%c#'P8.DSA GG>g5et5q}^[vVymW=ZE:OTaZEe3Bz1]v+mTJY?Rr:X;>	p$0rW#M?VsM?u+QO~?7VYsq[0,'P`D@_ft1%D/PMvO#Z,>JNe8np$#Ow_p)WXJ#=,hW)e%*x{#)dTc=7Sc[6'$kd0}y`>qZbC828O`1X	X	;Tctv/opT^..6y#T2u]	$t-5B8P>]T=ra!BbB;Bv[fs`:UTP9i_9 ~9cEKQ7$+o5ic{|(QPtf :2Ft$~uc6QS	_7(WKTe1:joTK9_u>0PCU!^-;.}?fKHg<&L@4M.{Ln`m70U	Gge6Vx-``}zraWp<bx9oxVMEUQpz;o,HTm-Y8eB[.b,5_H)y[?.bE[_{1jkpAa:f6r3aL[P],Fh^	V+n0!M;KXdoti)Qm=Tc=He40e{5@?_ols.h rYZ__>s;IeI3	y_9Cs0A6iWsLhsH_X>&r/Adfvf~|$&/yo/*;x@J42|X__A$6Yw& vd FT]Prb1kQ~WXf]K4?+-e =J|#+HPsBS_[	c)rKT)bKp6=v8xhF2X_fve-8q'?U<~Dh5s{g&AID9jt$+054bDGMtAO1<JI;=@H_NaGIZY;K@n9%;EIvIWw	O)u hq`dNrS#s4*/Y4aXuY<1KYRI17iG{KJ=~|s,9'Z0^DSIF	Fr#v2ZP#Sh9][KCnhGdBGS^4|b(nevX,x?Xt8{>HQ&l-|akGaISkMZ_b36N@lWR@h&i3KD+q'4,<oA*M,dKGE605F/6=&.oQ^WEFj53%V#`RhR`~yM/h*+>@`:W13 9q#n1jbF`nd?>bm}R+tYA8zYdm~QjDzY/8]l;=~rHlN7aV129[c!,-bQu!/&~Q#bctle63<jK	iBHR(h*o'Pc6FD6/E	]H68(zRGn0;(Rp~o%!jX1@8uy7Mb^+{)BZO*i8)3$0=I+B?)qTV`n5R,DX9>[E	/y5Hg$S;*/N;QN@6:ohd#Cw/'l5JPZhwwv/LVRay|O~ros~XDHW$Y` j{(QSeREU+zsafFi?z1?Yc<.]~o}n|V%+)d6iBj-`K`<_jZz_qBRLMu7ePm+ko5#fok>7&^S*lrQmBsq=P0`	o%tr[0_H	vW^S>xpc4wj9Fa=q$7k$6S&z:Q'gMC;6T8?E[x[=.Gs'F'V9z}L#1:r8x WKK{_kP[xsLhI'E{a^]Ue^	^Vk1uKwht@Opoc-Aku{^zsNO[<t>*8HoVRWLM>NxP$YtC0KZJJ8xVU9)~X*QHa/]C6 F&KaPynozB:mK+LJA%N.MG_J8.^,Km[NH2Q$YafcW{Er$:Luuj[R3MA%n2%,9&Nxy0,.&[Cu}=YSBn_(A6UmG(e0,$(nDHb]Rc	W6Y2k3>dpUW>btuHOq>I}wbS,%Svm03`WXM|QO)<G,)HH]&&L=W,{?D0^q*LL0IQp_	n&BVC_eqAYt?s)P]k=t1J-M38O7_n<Dk?x 1c8z$6-vZ?-_VK37q6V NixKQ&d_RL>$8S{<..N?9.KwVUtfF(5SM$ g]z^CDKEZX2ys)+NDm-i])gZ;yyE'Jo}o+ID+U'@E/#1=y?xg.,LM>kQG8jh#y,AKp,@Ln#BiQ$#xSs&yJTk$C`8?|Y#Z|}`&ou9a&%z0= 4u Vi,k&E=.G?s;P	|rlZ(kk'L4E[lz-^Q32pyCkPx{		_NYup'^N?65W8cPYWlwI(S4+3seQXNTF/lFO-k	LY]zz+kR3}}v<6aMfjAX+8FXp-zkIH.sDi%}YVG[d72lt,VeC9l|}Qt?oI$Q'8}ONdTXIyi7jKwVT*9tMOK63Q#Am*'= WHe/gFbhV<Z#l,:~=@ma#?SakZ;Na@&pU4hXXq2%Ps@BH	7RmvK`P	7T8N[i)XZ >=dKCpc<r3Rkw2*A?%;12Mc(G[aMe|.AD|z[I@6PD'`5[;!*_bS,><P;ZDt4E[v42B,#[8?v+](m!muu|d9l>}25ZAN`juFLQ}ZBv=w	D!<<-=.Y`T=)O#6>(nG5t6G!ZDD[4;-_$A?;-?K<IOp<S9[)O-&u-,2:_oRJBK?wDh{t81:D#8FVGhJz{	`s4wU[J?i|&w=XZ<?f#@s^&?sM~xw;W8EH8$`e VI+b=U!c/Fx~JgDLRXW%zLkEA8pz@Pn.[5MhS;jfRyY`e<~:<k_Jf*'QYw$n8Ogo8s0zF%T[FvGW>6s,}BFF~Q.^`QW0:VDJy1mnZ[!,Lc	ze0QY+6[;QXdk9w= >b9[6-:vz;p(4Bt1P5t5{,~_js 5OKZu2TcApLH	?=,bZZj/?N1&*mdRin	* #Fb7	J9kzH|` RLk}e45xUD'*y`8O	JQRCVZE^@|ivp6Y[LoLQI4<0]mJ`fJM:6<-RSb>*3QG,JcO*g hX+(dhz4*/Tn%<>z[XrmL*51m8bb@NnC,]8$2r=jS@*3o[?6O[lOR>]e37T,L9]/>gnjF@lw=p_GL)bM?ONXa]NNX!g:DDfsqtOm$-(M<8%!6oUXD6U{d@B5+cuK)3PaLb ~;thx0l%Oj=ec*aRpK/K]Sj<8P/Ob9zjDk<.c/`5+D3)b;pAO/VSa2i6@.-#!%bHD`:f{6v+Yy9sEhEW~sL>V'{=VG3,!.9.e5!_Z|Qv<Il@Lyz,M9*vGcEBDh:'+2a'l;mRnIn|5dG [I@tA1:J|(EFF4a@31,KQzP(y|/Zu]SI_*lMx!#a=)&kI:;m_u2FVOpq3E`REQ0_9Rg5e#E-7C	5O;eXl}93=pHx]G|J+H}F8oE[*aNmi7 lwqq^F(Z,SYEP6ih-8.#S=73-BwlH8HmlLBkbe{_T}k-kUzP/KS[d(ayX07vmBDt`YHx=UTf_Q| A|0y{6	}B3;UhVMus2J60jc%#~/uAJ}[K5gd4E;!vxB2$g2y:bMG+EFy]+f_>{AL76lfV@<ASmyq`6{;rd+/vqD6Hz~5G!Sfa2@.WL8DT.I`Y%h	R(g6?UZ_`>W /k>_zn{sKV+*q $%XJ0tNAF74 uDs?_imd5_7R{Y4@y3-gHj==Z!TME5eNsS}i%k=uyHVD2k%YEkG`4g`*VE^V]@9%1Mok!rb}YJl(4F*I7}q{Tq%2{+$}LP`mR~,1e<A/'h;:1%J[SV6Sj>HAo}^EWOx@41Lodpn+|qUo#,INlfG+q_}vi4]GC8n_a,Hj]lU3Gi T|0)_lvTe%jA6w?=B(<!M<N9]2p%qr2DjL_D^vO>mjgya	MEj,*L@*z]J[I0?M!.+=mVqXM~'3^_'H!GV?j;+SF2s()H29T%q;DHk/Dlj`4|93/Aor	34,{dGF=vg/dqCJ0Va~doe	VW{*w=y/m$nRZ4kLP_xC52'AZd!N_R*Q#ZL4]GB`b/WqQ9aVul-7UY?l[UA,h0=Ey+nr+?LB7Pt#KPo(m;7H;eRk_oO$W0c;i?G]7O@*Sl:1+A/T`[KP59m>:bP~fe>#-3	FSf4AkG0Y*sqJ59}Q%{|~v7UXP<1|6+j$80>X>Rrcp$+xe]e:b_Ar,Xa}2T5=gc7}~[8T8KS48H$4fs5J{1YV6/wk0;73Zb]gd6'<5,N4sdSWocTFUiUpyTRB=v9xPeA:_KB|&1B 4uP:][oD}Z431qU]k<-JjkR*DbbKJvZ,jC9Y/c:h24 [V:&SC:AgIwLYLKfc#YJU!-jf/^ oK!*9nGo(:R2!>VSTT@JCE],WD|@Mt/q4VN<Fvtr3>]g~+,A7sH0u3bqT?_Pe(n0 `e5m,^>r`vw)HI3-+bR?53[ i[;m0n	sv,Lm%	64TieoFi<L}cl^yn	&V7-V;O&pGst3o]JlMn5H Zxo!},6PO>T'wMX+d	MxLJ%Uns+=3U~/KbWpvUL-TD0TgM'@vNqF(|P2^(4J,[]F(:+U&jE/&u|[s&wPM_G=QU`IL#$Nka~*MI4C$)peI0@'H[FJ,4`	_8(	S{b*74h2z/8]&WGi-4BQ*8e?*,M8q`r'IEZ1E5a5fRa70W'sn}MD00NmE(FWQVpyWQL}o([l[tB7h{9Z6MrxCsfj?Y4z4T%SMe6Py_LaZOaGWT!ZNs%FZeHShK6/	{W5gYQPqESQumAOIy&KEIuD(gH5t@H-T87,1ZV&[s~xB<9:~:|&RKnR:a9 $.3u$z$Qa,@YHcJq]HNE@L(/[!	D32DmIeO+SABD zUG.: bt#RL_tN<}K.8F[~+D_RAu,F+m/OP).m]|6[X.'D`7 SN0ZR!h*	c_@j*1	jEc?LJb|TK>EUP9NJnwX,	qy-;k8a5aW]t:7YW*fcMFz8MjU/0y5a&&et4<gEQ%u2iM'D(,JD^0L8Yf= +esa{vNYOzJ(>d'(W^nz'AH|lPK+n)8>h-TO?id&vLo<XR5?ND(_5.O/}Eo2EtK<wG72gSsh;I.[g>f?w1*sP8yer0X*2|`g]8#%_nyB=<-63y!M+j	!ANHQ;l&.{in[=BdMQ	z)z &p,p6`yBZ?7u&$3qm]}&=>&wGBz$L.'1^:2<pY'`.VNt@*xP2R6@j)UHPM|)Z[ClB>1J`EU!^(uLVyF44 3zms:KEa)g:`6 Jb:<`QT!PZ~BI`32S~t$5Vg^]U2Bj]  5$G_9!(7JmDYf%ms?#dLV6Da]bLnIbIN/VM$yr@nmkaFhCBe!M(@k8F>J]`	$uG&ij>ZHEANeT+Y%M!O6'C^>w=g5FZ.~8>DIsN;q]B!A5Ti9C8}b;ddO0iL?*RRxOBLZzz.y'f^+;`2/~-L;S5rEX`277fZUk5G#Pnl-6VB5333B;gT<7+m|0vi%G3a5FLy9,t'^y'Xka<	X.ZAxrwRAI7mnBc`((Zc8s48MhJ1[9Y`rYIa>'F1X2_I4xKxKhL?iVK}o(V&o2ya;u3)}	IUA:#g^ilUMc&!$`]p2gmfcI9Y8MX H4fZ=;4+%kI@N0G:^6u#:H!7$w>$~AP$xX,>;?$cQ4bo4tXR$eL((and_8S^Ov	NEwF6B`q%;8FdcEhxKnKVF8PJ6|~OI	B,UZ3ASp-,zVP(JgN%KJOmc;R*,)<D^dd6#AR,&dJOQL8V+%:C#9Jqjfx#UJ,|8fh4]EZu?sfg&9kq&6GJvg;4R7Xdz	z2L_}	[A(GHp,)QblA!Q@W #_^49ra>,`R[e(ax>aR:2zWaY9f;4k4SKlF)i]VRw=X%XJY{t	.42OU+D2kwJ'rt>j*T%sE>a.5i]XyMI|x$Er}1^C{/o69?9Q8oCSO<8yg`@)R<`ni>RBHsU4^SWTmM_/knN76K9V&_7	_:igg_SK5[*YW)59a;4t5{.$8^aKwb:e(*)	D]#74]*5#2S	LeZ	HQ>4EVs$!	MMEZX>Nc#<GA.>Cm;Dydgly?ZPei6w~Fdl0!whExZ#g-H{D(=	NyGzKi*r`4[[;tG`M1a>hnqW2JODTXsme;;JbVnt%2Mh4=mh`F_OJAawQbXM{]iy<Bc Y5,Gv^q2;)?77_81e#`cW*k5IVd?@^{4&b5L2{%0hTi4{q#GeuID6^*>D~`gH;^Y]d@Nv_OF1=DndF57>Se''S y46$.TCmVO&=iBzDdzEgA~/)-P'z3fCz*TDjp57BZ$aAFl1*0L?x S1]E?n1Zv	W&H>/abA%GEXPJpA.Qp/jB!X1j]^'f%:[eXK&X2#2VSu8A`w}G'aX|#~5pI-Qc1 EIVV8,?^N?[4&*tJArN,;EfD-E0AF[)v?7xXg]7&1'[++18ov;GNq.vC2ygx-Y&oJds}>{{Ct&NU?r&rgrf6?4iE,yHsJu'`qd?ds2?!W`a)Wf`9V_.3{Ol[N'-V.jykAB&.j,td#H2Y	H`5h@U<cMvwlvN2sem@5a*(aHVCz+u{1!R9ato /o0/BZqDsLIB7@#vs9NZ5W&JuKRuX+r7P[HdY^o6lM=e:_hut0V%VaVh EPY>51/F`'y]_/c#q(XP.R:{9Jq@BlIS3bV7?6xF$lQ@O1h`QB~uSc (-:E:u/20K8+//-UJ5c.!]-'8SDt!^=p{@/R6{/MSEJ[ZB!5v,JVvM00_oBF?EuJ52nifS.W3|+[MEEKO!-2uCd*t|i]P;0A^3b+h	|m,Q+& UGm%1/0p`>`boSXGB0!7jMEj20vq8oYr(q</	Qb+dRaI3&:QenRysc z]af`()-hmWK:TD,{=0c:q^#FcZQGyt A	0Z;G>Cc{>b1|{)gR_*EhkK-(DaAKLzU-+3[{K??A!(Y%F0ote9'KnO,`6*!#7FbbN{,)V?T_gdg|XX.SvT=+!SjffaW|_!j]R)[yW4yY_&&p)i0 Jv>lYuCP%xf'F=e8XoRo=}&=N7n aj2W$:IMS@:3lUd`X@	`=[#z@n0jeh_@#A8_^tl#NdaU:3uN)m	(6='0]zzwAK,}9pW3%tM;{ s9688Nsmbp,k0v<kXp;N(&,d8c`{3*S>[eTgdEaa@-!C3^<}1	f2ueoJUS $;J8~9k#TEXb~.T%Ew<`,/&F'(6t!Q-+-;HR%qGDSU,w3A	+Ft/m}ZmQ#33yCM=KOb@a.b?k^K&~`Y$B=~tF'RWI^,BTO_I:+KFwXtS2}S3w{2P7Ir|rbO:-$]0]XC;z3V<LPEqGlF(xVPr4!.,ekTKqN__>jY;WnR=-Ylpd,dr2tfl&]JT?VO<zgD&47L{8XUBcD	^x:1]):TLrg*ui>Cn5.h%0!TW5PKkH43M[lKG{7eK{L*YNr`Z !xL2xDGt,&f@Be)3`WV>}Ki>;O9?-+P  U,##g;q+L_Tx`'J	cg;kpDoT*MU7U>BD~_M;v&9;Rc1Cozj=Km}l%M'%Pdt`q*.G)IJ+D:hx0M~Ji[4twR&|cqV=a@u<&3$Dj~I`Urm8Z_J0[2zDIGh%GDkL`P)*G2,3(}M?{4Adj$:7hJL.;%~R`?Qj7N+Pm.l>bT<pSE0r	ma``@`I*gulITcH_EG9ohSEa+yw;,2+	_P/W6x5&`)dfY+i5bc!<06LIxg&'	:OYudU_q%L3Y!FCJS% LB'ak-/_I(BN|Z[)V)<Dk#NE?ah43=?aYZ{w.z;43?	Lj3R'8pPrm1Lv&}AS~|Rv~'}'6q4AddI`/wwP'uYwV1Sd&2`Rw~$9f 4e2[KDXnCCS^D0Bz|4kQVgk*	:S2u5g9*Q!<^[MW>bo!3uH~SN?ZFsDIq JWYxs$iL)O`w7jG[5ja;IEW4qofQ+op_C=(7xdcfPq#QN'z~UQzK,y<%^[`Vj.)T)s,#gs|4_=y}8Pr6>}_']b^u/{wQcJwKi)7#p_+< %!_)<u6e d/xt{^jQo?>,-;e,gGc]J8JRXQI2jK3U5^uqebp6L,8yPO8p	Wa%gnuf M,kvl8VesV$35GSc1qTeWmz_}6bkCQ5-PdxvDqblhmhBJL+n{mD@_3xbede yG%q]$@O2e{SdAB{Hg3B' H_{$z0Efi@ie;7;/[SKj*#2VI(/j<@u%]Eor:?:Pqs#iW{EQ6@+O,Ra)Ju482a26>^-{0AsCfp(Fc[d.S^n<i=*/GU0.+SlPd)ow6DZs	P0M/SAa#GV%qKvHI!6!(*=U'#Q`n10sdDmX8c$>h`J7,AUma?07`	^9(JriM k.:ETQsJt~U-P$YZl0,~W@N	+lz)	#y:FRNuUyG3` 8uM84n'|8:0%i$FQ9NNn'T_a3K<v0WhW>%PZDl8:3o5n.thIh=`1%-ZPW463iowSw3rxwh9d'PQ*6;8}j2+( V+R_JP8v[Zfw{d/lNM0e$#B IsrW$#!ZJ#X@HH<pK4`YVK1+:*&,hukH(0aBH^U7ysn2I;E4O?iB3Te9w8yPRu	ZWNsx8t6]M2*.Ir{6b+ldL9&]9WiG3-s-s`uI R)>-{R{d	%:A<b	2`D!Dzh>{^)kCm<qPEeRrGQZy&^?3w?5G *3G.~Akj_$](x&ZE:Cagj2&DdQd#(lL*m4Q.h}k?_08]SIUQs	*'H W8BC`6W '|~Es@lJQTG[N[iM#$z	{[w*pO{}}R-.;S7nFR]A<Ny_?k.Yp&_mflokWGB;^$hZYc	8}<:X.ofw*EJUky'FT/iNCVzf#zuk:y}Sm}~k.gM]Bv.$)5o&=U?X}GSBaZ F,]_=qX;yaUk	pbso.	%fvK;f6:EC)PF=Po9:/X#_pU`~;W=.N_cC?A'=lwtk:npw8<szNX}4?Ft6Y/tI4_5ILW|h#u#sNr{j72z:i!qn^S0E>p)]^K`N*hF	FQpa]<YO;H{EgH8?@J v1:*6A|y1R#b5J12N<ilC^.2ZbUcUyqvBk5d+`+#2V4[h:?qK#~4rAm8|;X|]l-'Edzm<(kHh,PNTu~o'<I2^G%%_eDOyO@r8gyzZEiF''MbR]V,D|vW|2'6|~iV7BgYT|3#!-h;U.DH<	C$$rm#.|]{:X3g_>Gd BxZGIR/!%aU?1Pj.I8!ySNYq)s3?C!3v/W=	JI8og80CTr#u bcH4gjyOGU+dR?VIFJX*pu.64w*%7BIXw('t=$h-dGUw8mK}T	h!T@JTp)T3ta=:/O].%Uxi+2rN~]=-~Vf9v}.&E(	79*qtXL;Rr1PlS$Yeo20]`|1GYln#BW[yNy()?e$@v5D1l'#o2gGe:o}AyRpC6R/l`'P/II>cI=FB=66uODyp+gg*33HYhE;L6Rsvc^=d.5WTkdCQs=wHq,:}C` S+JS;;3U.kWb+^LxI4obHD@g	YL{`/~_pUC{z5e#?C`c,.&TB_Y:;loYZt_FoGl]YYFrZ%[h.*yB$$3x_?,}H9vxw',3WDA(O.G%_qfIhj^=,5u9+r^r>+{oFTT.m8 9]Ma:OIc*rECT3btpo6Rmi).`Ou#E#9{s	'UV;dY[rz+?t'/_K-:,VT|8H8:xEgKfT)AJ-/u[`p<Z=* k384*Rd~VGb.Ee=G5c1C!+ABVQDc&$E[4&<{ML]]%VK MAa0^K9(GNM[i:Idc}|N`k=/qm 0%*2g3x/ve{'4@*1]-!3w>lCkJS1|cPgb0{bx>21oQ!{+	[<,8&=T>AP&~j_xo; QNfuU>gUaZh`vjF{xWW!8Qv76j$q>9b#>eVE{M 4JAt?~$z|%XC(IkrDzKF}7'FOZ:I_jKK`HW6?%$N=pg8`Xq.ny/f$E_E!_'X2u/:I(r'#Xd6ceQe8.163ujMo_#=-.nOz,Sw=BI@sPtl40XZ+xB([o;`M>/FPLW'Y&WGf]zS7;Vu>m(xd.ybv8m*[NK1_+UyNB,5N=ic'!O9XDNqMT?],~,^+R@wKSbS	8KE_a3dGE^*6YTj5m	=f'J{v-(LJ46`	x7Z{000m'SB1j}?S}h[6>B.:SWy^E|4ZdH2uGXOebCzs'iko{h9IS$F`gf2g&M?m/}XgYXK&kQm:<fcqr>YRF&xE:NBg3Uab3T84mjT/f-a)zab6l1wNfB?xFm).;W#i 4eHBaG7Z?#Rp?UQ^[>Y=@)>63Z/|%`+YjepmYr]2{5T/DGv |Bq{@}LZ<@[l=?i<*<mR*{6!<S}[Ci7b&{h*YeaHxCwrhhf#,@^P	T'tct	/w^m~#`Jy8+*_)bB*iLX]'%vaZ9'z3Q]Z3R1x3v%c51YC`US1slthV9,^-6*%EnGfP}$on9)L&*	s0/$1Ld2y	GG4JD=[5Si_f *^:(iWwoe$uOxb*$A;<$|JJ={/X#Qfd j.l!s_'73c|(;?.;)XEg%8FnF97%)G=k3_5P{,CIL?FS[Rw=7n<T6)a2$b<-|DBV~S{SC?Ap70c99ESW? s!.#=n)q*#Z^M=]& =X|*oLIoV|vYG]K@jOzR'dKC;-x*.HP&E%V7DfKR;7nR*ysxL#9j9s!ya8{1)pg8(+3+cRmQ<n'p!2'dIsX-!EkAL2c=Eqw^|67|lG|4FT	BumFDlAu%Ve;^`]{X~n>XEuT*;})k;pk	#!wOJC'bbE_v;6_GSPr,H)_fR*8poe<j>[>Gz$S}< MZ:Wi/[m9W#Z8bXNKK2TA/q3M2k0D#$#qd*/6=0l+G{]JK<&8Hj~Nt*_HL/cTdAYU@JV!{om.b3H:o4c/^p%s^. DT9GOz9xE(E8o25?[QeWM0]OJ2CXfN&P'T/J>p/+Wj8'jR^920hNmYmRCB#Vicy[MPx%h*-M=.CoF!}PHl C[f@.GS:Fboz#ww/:$I.OH7]JCEzZ8AlbN(zHsnaD?N!@Ls0Q)+7?f,$73H_Ll^Q2Lk))Lnig`I!sIf(Uz]^>dLF8=%i-9Bq|p)Yt] `)+@sDC/.6	(FIIV)mh0/)8y KBPcPI3Y.d5j{HnV>RnKFg+C^hLAV	qM'cj9q:1T[?E-%_k)[:e#%,I~a4%6wQw|<I0KO<];QkY/P8!iEL0aCz)JLv, b'4SJ.=[,EUQpw0/cox]w#}8s]{#Ho$Ls#]XEu8CZ(K{!sOm0?bTL,1`YQQ? (Wu%_Zm9][qP(h*]i60 IsJvhckdit|'`8Fus2Xpm@l@W&''@zZ1#Ib#<:OFv!)48a72uzApnw)Jt5*SqXVOEC4^}(A/lFRe1jet-QGs/hWttYY3dG<wi=!c:z%CEZnpy L<*Kqoecg~.PR'nj+ZHQ*u<7P;=e5YP266;W?[MrF}[>]Ca:]X3hP$l-_T}qMc<UC.wv&V#1m,%'FE[ua0_WuO^pIj&Gce58O4%<b;l0==;T9vW(MbV[,H+j`0%$#/``vZ|	<u?R5T]Agk~3bXm1U($[/9`@,V`*^|.kBF:L:R5:(NSK)2	)9s&SAmN<)B`5(XiFSEM15{DMt]S|Yv|JU,4^h@]?PuyMZC7M#g!78j=8&8tftJNeJ*MRV@V cXM!Yk9K]--eeY,hy=45{CCmZHZl#l(h<t1@v<XXLUb2^l6G._>1 Ly%]YbZqDl`LsNG['='&AiCfK3-@ L&	KUZvDflo_NnEbz<LN-Tun+#O)bVI;0zpGik~+{F:Qn%B%f<<Pgr]mDkRPte:	N^'4:#HMH/~5Y@c[pA%PBc<wo`v-A7rS`#$t5BMo`U7!ux/a0voXY.qOGlOE@14!:=.>_ld@y%l24~H3[TJe5Y2TeVi:1&T;w_#E.+[5G6C+/2 :)U6~pI,H-ya4:`R%9:I9^^Y`K;|k x,.qkXh%z}?I.4^hR'>J}n^OSpc(cu$L,O ;9)]r,dt4g<Y#fX6>nAqT1w6E @x0VUK)c?H#WNI~,	!g^`H1P(%]RoO?J 0Y^vh,/4C-^G_ifNc(bU25h?K/oUh$Y:&<bMP'/@@mf1z{2Lm?|p':o'(_198*Oag=!tA*'CBHJ0u,TLlRKy`Sr&2	q	]}vX`y'=%XT6-c5K0]mYL$VN$Xv;A0J .tD/2^ASA35tUkIPEUa$Y^1fJf`{w>,Q.[zSjx,IyKD_i3'<ttk08UmaL%agmH7Z[&(N8+,*y: G+mYu{PSmwo~j=q[?GDwi|2o22TL]j?Ph9p$H`UR^(*tPxn)#9	!H%}dKksJqWG<v7&?vROp9W_I<?#o-~>tO@(*1%~/{y>*t{&t3i%`#h1'41,%,5<`8#R7)NZ;#Y@;k,)QQ6P0j>][Bx>I4|E	X D]+'^;x{rn!$wY?EA*}#r>Ak+2NpN)+<	F]Fz(nkq	Ol4.-6WXeqy[Lyuq2_+z@#&#Uw9?; Q,wG]gxt9YlPv~1/S{H!eh 3!8HvK^MT}<4Kt30x4 Ml*AjixaI*.N>FCt2[+8,)2__RQmAyK3{kN1/BO~,`At{	'|6_dxj!^*cLMwpDQ#DcA)z1u})J_h.4A( **_ykB.j-#%gs2T]W[.s{HdIcz	`5gyDg:kx<!6&6fe,GK 6Z;.F@e)2BYx<i6>bNs/`wn2QQ J	}	a4	A-R%=(a/+p+^IP*[t%7+xV;9h>yy6F~	pa/@y~ToV'uHcLWS!-Olg9{v=)|sx}w1k:Y<1rj-A+@}adVWoD$7WO,i@7Zr_;|hKB&GgtVMLFxvpE6Q>^K>6)M%4T]%v@*Xuw[Uk'`Gi><A(C.f4-NWR ' sPK-s^mB!tO53bGZIJA$~9Fx^nCV'!sY_M7eAdE8w'w-](!?A~i^(.p	w%x7tn<0[AQ5Ud_'W5g>E1ru@0>fp+x,/{zj].r|@z~B.>&g`'H6'0XT&(@(gP]w:A%%$uiZYV5|K WA4CZd{n5:Z<6<x8/am WYdw)jk1Nsr2`^u_X;	AHw@yDFd)h6MPOa]f!z9hd'W3T}#CP<v	Z()MatILR<t`B%*jEcww[&as#CzaK/Y}Jz3g*~SlCpW/wIqt3QeN%sG)FFZh]@`!LQaIR%.:|=!V=vv:C5KfpV;?qJW>Yo38o=6/*^9`TGW{huq`dvH4Nc4_nY2_.Q`)NbuYu#g$toM$i`$DTKS91DrFW+:?omQOQ>,4l(?)n5'Jk75;4_7W@[0|I0bI&zZ017jJ{nU@LZRScs4$24/0LJc 8@dvemCIW}Z19F_>0z+Dzo@14<_1BsopYB(<Tk^Mi-N2uD,L%#A	Fr{.OvF<DfH`(oECr1&q/LsagCzd|D>i?HjJ[;/}S|2eSZC$B_WPSs} hRQwl9dDKUGxY?'AWEV}%OU0C5I:juhx8]8cEAE1I)[xp4+!F	^f$P='~8)?@I=?!`W]q,<PcEG4}tR2vM6`dvFegIya!#,=^0e!{k gAGA>rW_7~F+MbX$AKh^J8sh}[5 .mMa[>Xx%EqJv986&]eRTAJ	=	&[bUgI3}}Gv<h{+6TZd*p~IC8w*XX}Za	cYC7qe,Bsi+&x}|S+G*OfqJs(e/rH!R)5`Uc< 5p#ha`yvgAOC/8y*	RS$k<!b 6#SMW=VcZDM%-$&7)_tb#>IGVO>0wU$g7pDkN#^?_u;Bcl)#2RfU7y_{AJ&W8U	N!se:ap=MJv?O^GL3~K[.7i`JAtodj3.0efOEr3LTP<W,dJK2cTrA0Px'743B6'!D*K(JBLd)&>=32W359<'@MwZ,E2TGs5MB<U*uJ0kYX2-Ckr=Q/lt XFr4zUxeO64-v3|eAH4Ce~/`STr,dvcj'@}PL../@v+Tap^0(q%gl/l[YW-/=BuSz+sAZ&n!'z:2'ErmmCh;U5x}h<rz^II-zo|N>oLMlCGdtvQ/F4Up>TgyW~l/](w{E's mb'QWvC#!*pjqD7dvy;TEwN@@NM<7MM;w3hY4.zDP^bo_@yvZc2_KgJ?~z*6PFvh*^+C>Y{_tduL(6)0Y WGd&5[?O9?Y6iKCd%)mR#d',!@:uTUM'$#a`6,h<liW[:3uxV?&00h{`?MUtCqMJ+u_k?I<	8I%mu&=#0]8dc^$fH	K=Kk}j9NxGEhvcq~E}>9u^%ZpMPxPKq7^	!J*i#3lejE5N0Q`p,iBa~HT:%pr<%QRXkB^|tL!.,m&NJX/(3zET/BNa6aM8^9Q&Ze2K(,,`~#4S*3Sx$hDN%.31m$+Hr:{;.CeSc5$7lM4GAJ+8l=V)/o*`W(Yrpf3-6|kLH^I	5#f|E{[K?g6+G4;g=?T',Uv&XX,>IF` 0c S-AzMl6d,H]~>!b'><t9mG7K1zP/7ski{Cyb}}oG,v<b2u5|,'.sNf}P..N2m@!7f/2~9Xz/Gpo&:IYElgr~+7l~fD(JZ	&vz<:DZX=4FX3FI8.h ITwY%UKz.)+3T?n9hU|j9V<u7NN;4m>eitAcQs;%= b}JLA|2j*Hl(6x:z`q$u`nDO:DS{	k;7MB4E5rZ^gLD4Ik@G32!Y.]2> $Q:#^V*kz8vLao64_L*NT,nD&]Wi^}M0SY`5	T6tfbY(rcCUrLa?T!HT#KAj^bUsyG:?9<6B2zza#]<oVz	3;C,fGd:]G8:/Bh~v5'h|?b7Sf=VSLL!MS|?m}~%S~2:UppYeA6.Nyl{?BXmbrJVW;xRj4J;A&6FY~{`{v8PF;5%#:tEd=xDtDWH;OwQs`dNQ%.Z`.ciEb65f3=.zi}KmK=[G Y`t%|(TtC%HE90Y`_`cj'tmz_Lp=t _0xh7.baX07B%|(6N/9TJgC)2D<&;1CGmm42l`6Zn/^^_H+79SaiQ+F5XNI9k;7T#s?z<@MArO~^ ?=~]]GEZ,P=+}oW!C	CN}ZB8DpN'S[YCZ'K2^,A]#Vx~RNc96gl#U-<9^r/i&$byP=B6=ymFM=]p1d5Rk4} +_.Q@naW'*(t{DO+&,v^tA/&/|$OBqncs-HrKQwc#k>%9[5</DQQV>}3j80|#{&)R|.R@%]B7b15UmB.T+_gK,um9	nlsG$Q41?K3<LdJo6HLy!IOaeAW	XvEjd.Y36&f]Q0ob2TIF kP%v!]Fon#aGXtl*>D/a,pzb0/&^oLF09^XZ2@L[e>q?05U9#uVtj_CR}m+BE.{g6;+v@^|r(_noGYLB]aNAwT[QCToDJ`v0@hmkyt^HKNKp'L11}(us %h $sPXi=w6hFFty~ @P	_pRUz (s<UV-Zm[:2N3tZjyIuRf2+z[;{6;[dLCODDkq/azto'i*}!5XX14$,*+~#~VKOS+L$EBp%'FC<_i%d*+1+k=Vy 6J	*C:N;b!YSqSUbBXvK SDQzzN]=UCkDv0!kYqR#D1xi1P8NPr'/s*MCD?B7y~.RVJ*C!+bk_SY7hR4m^k5Hh^sLJFb,2O=Oas(@i9-T+X?&jyfUCs-i_,n=:TWL[l{<?	s7.JZslf^G%EZ%$0x8XP)[Y*y?;(~	C~-P8lHBR@F+1Mj6L7 bK(U*BT9%/?Ls9D7sb%}H4ek(,5gb:!VCc&B//m{a_rG1gmz(L4^040kH6LG=w<WdyR6Hyl<S/7Tu@aOY*6#dY'3XRD0-3_A1$z>?*M& 3Wb/_5kL653~yC ZHIynK/	mAQ)Lt$2>Re!z5S=!4:)>).T$4J;OZ*~3t	< eGW2245>cv	',>T, ^UK83UR63R>is_R</?2>O_*2M65;a1*;M?W?>`>YrFx^8#KjfzHt/u!v~c,=e:,xRs1h%[$:{<=:	@;ML%7KU}.2V|cl81=3u.e%zj^vCY^6koIsI}=q#0*F+#ld_i4V33fy;?X'J2nCa-w7	]'%EFocTz9:3D%1)7[rA*0 w>4QHDnR=Ud*&	X2FN~3lx|tXx>vP]7E(QblQ6zYCJ2 `@m5j@7LXf4G$H[H)Va=g~xG=<z0cW]+Lsc%S8aOh]2.|9~yd{CTVH2@H-'Z,iF	kq0;^N8ppV3Sf<VEkFNXNg.jm+O6;)&GW2@@JS5pk-	NOty<&IsiYNBs<*zna%S5)'@(-],!{Itz%Goq6Vji&(WgW.-:rYW5,haB]Ye?|691dYr8+1MV3 -V 8oG3td/OX=Ms=KB#b}0RY6r--/Md@7nlhUH&6B	,;P{9B}2HTL2l&j)d,<XZ U%O:(:sBtE]n^&t{Y*B/}S>T.DzZOIsmO~c`AP8$^z	7K+4iL@^{r`u{9N>x'<0>sB>NF`^6Bz3{HWB;PmffRh]'Mn$FUV8{QG[L0c_MHf:0BOT'!<h|Z>=u*@:TV YHhYO(#NNwb!;V`R8U(5|7Ad<lQ`5$24$}S	U`r7A@o]<C(=FVj?WmZ18AU%|eI4$I@pw$.qG%R=s'~:;p%,mef[,]J:gg?*z$7-_HUOzvc70*w4$8{w=!|<Y'?+>VDH.Mh~W37>Yto'EE=$-dXM'Mi(d `O=[m,I<0NkBgfvm$1!NEf `yb+w5K':q)$sJEL'kYE<q)h<LysjT{es^XuH%ZC&g<LSLb[g	)>:fck3>*#E<(1eP# Y?-.}ZXIivTd6+W<uIh8[o}%a/OU*N%J;G(+c#5}C9KP@p=h`)J5od(!yw5BaWUQ]g>c-Fz/)9)l=R-P4/TMZ!!	}}_sX **@Mg<E1E&g;T`ZVwpIWxn4i0{X&}N#]Btkh[rdp8$3 a>iPg!?mN%5yYoOoaBKI6m=Lo+_1z*vI$rqTJ ha[xpC>XF?YQkD9@kdKYE-8s^YfKkXR4[kAK5e7j,,?nt}a~-oW	d|bU4lD-2BfRHca&i`c;yDTW9uUo	Ho,Ya%`?V5=mz,_-.=df6d0R++ 	t9pjpPqb[%&7']I<bwuS:`Ga}z^@j;qL	(/EuWE]GURd	E]ie++p$_}Bo1a|BL-`_/1/~T_O_R4g9P dOYJXV	Y&%!H.uZ[]l!%u(J4q>[V`(|qCGZ=nTy>h4U[;JCf([qj1s^,OGHT-yvSSV5.G)]_B'qP#q9Z=;X+v~2]`NuS3_9LaDua3o-a^e8Se./Zpec;rG1ZF8oA6a2O>Ao@8#'J`@h~c6O'=7}84Ul$GH<a5n#bM=FnRk=m<)l{{	R3DeOZj:0r	NR$~'4^I? |OIjY`6`fW^,fN%JHo9hQ<IM%]}C^v1c;cge_!5`&@cHIDs}=PY4CY|& ,+_XF@~`(+ 5wt:NClMmlt$2rX:L~H!HPH%;,>C%]i[^JP#nhC=Lwb56y-Gd0MJn~Lc5Wa*o,?#RH>e:BT+	KK JX1A7Gg-zpl2N>	<8HPp-;LZt9.~(1vzGI4eGu1:~2c(T;#YtX~=m1*;]pL:leB6n/m4AUW<+Ad6=m5^ClRFzUrTYlMfKP8dm62MmT3!ZvPJH8am9JczV-01z!jmS#C&??.E*U>|6TvR!7@Wt2{r8NZ];TtrT]6iqQe9<`V|kJ#L'mv@|,2Xwvr_[-6U}V)OLTFyg(WT f#W	@bj^<,9&'K^R,G&$EW|sYb8vkE Z.)@Q4R(xUt?hj/AcAfw0KY/:m*TN4	tc'XT4nq#&Y]cW;[bCHF@Ja*40,u{^DYjNgbiL$@j156JKeZ+4/ 8T /f2b>0|^*xrBp.}&y5QXm]|N&Q'4	,-~g~P&Ra06:,Z7	}8xb@i+DTs5![dzm JhlR-%]]E:`|+Nc=v=!oZWIaGa:d;p.RCgSO__TlQdQZtz:i$hLEPwaO1!RqC9;eZwS=Oc!4NY#n+FyG=)oI5Si/)s`Qz'83M{Q.V=p!SR1;kZh4A.Pq}2Re!_+#oE)BNc2f_Xm/se:+ARBlogUXS'z9{W32G$WF9*4BukWf68`5aSdB{%jT(7@	LOAeWv%j^Y}e1=aw&e=)'c@h)aciVmyI7eZR9RBFk`~U>)AoX29f'NVSzcWUWa(JMC!ri1(HQ.QX	.Inq,j$Af5vnFC/HC0m:Lk2;%eOd.;WI<I6wUFBXTs1KBF=Y|lyGbR1e>fx*r$ mwIc[0v}N_UmwU$agw(0%Mq<qV4Y	^`2<6LgVGZu.aU[>9ZXjL08@=g>r<g 5MB<ds>/LD|P#Y?{`IAdZ}+j<N|O>6%XUSc{E/9*q9x6&y{h=sg_Nl@;5lFR''0Wj 6'(I9lZU[RL*C~(JkODytP2lmUHAn7TR(:EIX_lK^. tNTRi&+q|dW[m8J^[7o/!!FNY@@;&>;5H-B:_y%Zk4J*E~0	/&I1z/U^vglLcxK-r_w)Vq-et|Z?<v<y+ed~=`]V.u;rw.LX(^(>uR*6V	cvIIzhzW+?!L8@]i$GD'|d!*+lQE$_Le'[-P$C2K:0(f:m%OsHkeH'f(_I1y8judf,2g%>)kK`!lD^}RM`i]8^^i1)z	Y%7?	)]C5wy/>BDE`h[q+HiISfH)eZ|N4Ec)L:P4?1%<ldL6a bRH}d^@=(PiM5LB;:th	~I&?0*w3tL4h/rN_QM;Tk4>/QbrJx;UK 	#F2FD*5+WKK0A<T[vm7:YF5'm?k#a&H;d:V dOOrqQLRd&keb.H -?,-bt>Jz<xX8!c|;6%lxK XTeoio!$7frU P(@[t|VfO= tA<R@Zo9TcQc%6iJ @I)-Q]syH| ei)})<a;%[i>).]a0'C:0#VR[k~l,Q7|;rH!kwZ;	k?%@L9+<-X!c_iA7t4VE@KaK`!R>X$n/{-a4;.[;-%O+a7WEN,<QoKXTV|<S92o(DzM&s-O8!<8^m8fhV?`Q9Xf-N!j-m^B_PL2W$TQ4tB+I$!Z}]UkHOwbXM!N)_q{d`v&fsNIN81XE)#<W5snn2D:Xiqy%PBk6$TC6F'ptW{8/M2K~<_M&]	/F6QU2bD5LbG=.,7~'Tn!xo!{x*P1t?	8)S,<ZJuPZ#0HP^&3~o3`-hYcw5z6T5Z[x,{P$2.*<UH~VFQ~JZCHJP6vY'xqM4.S}T^&zWs6F.v*R==cm*m5;<6tB9FKs?+J11!+'<XZ!VYYT5;:dG+Ok-(0QTT8`l&.{mWM&mG%TdR}~b*;Z08^.OH e(j0v=@Jl=!({!rTi67Lhz/&gq~(`6 QuT	Ek,%XD|JRe]ta~E<=P }YaojO49.a[HS2s?q}:a=?Wv9)'K+s7th	od,[c_0YZ`i~_tnW5:k#hSc.Y6T.BAXq)gYMEExK` }EA3j9=ZI4dg[ pz?l&cUnM2Q_`[:7{UhFQia$?,abY,'[y]n@6|2XW<`ZnEroeb	eMJZ'eUC<]IYWPoh~56}?1vY$6ev#	'&VCV<K9~	C=kt$'[^z}O4ObO(I>`65FmX3v(	dWb0H+!Y.4jx`	X5=	ruH;]}s!~o:Sz[Tf0R{u'7D*o*&fG*.0f`VI'Q*/49uk$&=J~ws:|/bB4/VJ,2i0a>uHRdUfsytNt-*>m#2Z79`OUpwMcuq_4Bb{T^I[A^03lFQC x)RqMcurC*5IWi?Y2PtG+:O$PpF)5RwjR>PyUYGyX8=o2jZ=QqGk&~_[7}h@J}cd[2jGoMo/k'^Qm*`(OC~b/LuWuz,#RaKscP_HBPDj+).<~}dt`vOD/sF$rSL..tg5VEO^l;$!B)`UzyUxLtgXI_ni%fVO2'.X<s5Da&'r|LK&}wVxp,9)4v]VC[&/q5Z&E89Y@GXc! ed0@OVRPKX{b#RByImX#n%hH#/1g2}@BADk6B-EQ^l29lnjd]5Df|+%`Dr>$D.XbCK#pQ/?~IFO_KN|/>AM>D#REfZNI IT uJd)cn2,[QBDJWZgMdkU?y&^zP*56*:aK,(MW3E)&<4usP+1_O_-!z4twi>$e83eTa8OpE-u)e/lI)CIS=bg-`DKFpdroC9jTq.h=[cE.LV;gh]w#$)3rxUU7UrlGWh)Sq	1bNjnT!3){TJ)Ku>&94`[dchuA<<N:/+'7R>Hc)?7zUb,BnCt	L;JAlKz	U|Ls)YLZ`W4?8a+h^L<ZysI]<tRiUTt9l}+!Bt:;n5 0D)F1$*<?Xei L0~2iO@.fVdIWt/#FkAZ-,ZG,N{>lHnJ0|.1 &NUsiB;%49SP?- ~+R+Ze8dY/U`vHAZ/t`G?!>jVdJn&RMyi+! 0^;DYuK	~cp2@)!R0K)qMM=`.q3]m,4QYN&zEPex*@;a##>}#_0^1f~^Z8~L3S>^%  '6Z,J}'9V>4j)[9PE2]U5W3	qu}sR<yegy:k@*^>c~CD?A-&#wW(l ldL0SU<O.jC`DZ;*Qz' 2f'?KB?yB,3DUum@YB.j$h.9X=P'=+m:^!AC4BmK^yYAK$5 y{$gQwpzVs*fkao3DBk]ghw$KShK;Fi}{nB@1}{#d1$%!0,C:BJdI&0;eb3ggZS)+zlMXlCAVP`S3gcl=FqjRJ*oa$URO&8CuaaSj^Ik~w$RM%<@J Cwd	3_U[NvX=	/RW:s8lk1ip[X?ATdN37e88g&|d_/i RiILDlk<X*YOa0bCXGGW9N<x iTZFVVS[uH7<nX9&G7pdxGU-8#/I0OIr_ZkO*zP>0bwgz UEWe5$xg|`[~}SHBThr$({PdHF<^:J<!C/6(u'ZH:]2_e54e)UDC/Wq}?34h;g`S7cdNw{M =	]Mb=()QK40E;YN8wNmj?UscGM ?mXm.c'1>&IyrinN%|uHd7_/3$dV3ik#<6 0@:;x <<e=4D3iRg?5Bq5*aLLPZXlS.jl<_NKl14A](~O7dBzJ9x81DR{Y:rf]zSVDh)}'#qIeCt.ga0lu!]G;d)-VW'd- |Q:Ld=d^(<JF+F 0Pfx~`GA Z?}x/Uk,d$qO9n	h}3 w ?k	eeFGfF-JsT{b(GQ!6][uS~c:4)Z~LNd^1&|Et8w94KVXu12,)KV/C+@K;N+]+Ga{FSK(PQD	-5YmK*H/t~qW7Ne|_biJG_u.rwM,/-h;c_|&od%`vEK2?(Ak)Co-tA+O14PP%)y(;`bQ 8O,oWjV(Gp9.n^3h+qc_o:@<(sWx-?3%|?Fpb+)rR^	x(11y?M1{9+Wf0YO+^xcfXoT6sU)'NV8=/pXhtXbU}oU0rYjV+^{cOASJGHL+2hlo,FXUnOb&4W</N(^WmV5%Jew+flu]ObkQ<mc]Mb_0500UT*1I$h:v1}n@[jV+1=|/IcV7SJ^wL-$I[i`u&sZ}1Lu&<N2x u>3/$3pQ9JRw*1Y,];~.ep2Sx#Q,M]B$-;C*{4^vJt#-!m$fF&nBDSXZRG+&{`3lPT)Y-ZHl|RdR},oU5y:Tvl+grV'(&v8($]1m6DO7RXS~ >#S_*ENn	Vtw5(EZj)I+6DEQL~O[FXa!1NW[H}TBoc[t'%Koj=V[a'58n	Zc1IcGcZ]5_f$%V{G2L8cE1e,tbJy.G1m>W.{C}ogNuM2Z:sL^mkh?*N1i@sI2n#z/Jhn ^}%JKVR^2BkkFoV><NQY~P'8?J8?@rPGpF,xXXcpRI9ql(G;P[]rf)M,Is^4)+?(q&<q*BiOd13%zrlb;+[(/.Dc~8Y,,V:hOafg|M3KfEM t!q? 0KOM:^aF]*=UU(v2[[B o1I`{{0A@t=Rrh-2^%OL!d(;u%P@M^`rPr10@Ba#2C.G,V#-v$P<dv&E'=x}_V5*e-}?tBy4o7F}z@:LMV:J(0f=A^5R;{@9CzD%(~M `=X<J@gXp+*WVIuEqBG,$.BqKy!eA)XLJ`~%iWf_P	)nEwU5CI	fL(NlU!~x #3[Lo]#ND_]Lz/3:j&z0S(Vx[@M3i^xa7sy@q<F[|d@*Os%*u4!)g|8)py!#YKCoL6xHlVF$8*BpGZ7I[H<lk20]@(tmdD2$y<d5h.o)d|F1D,XN>'wsq-d+E8^5vu8R>~Q0Oq>QsXUuL`)YDO41}>AB_Y=Qv*kkcf?xX:)ArTP]P(*F|/9BEdmvB?8=2TO2a-Aoq4rl:No]m)m-2	Xy+*x	_?QH:!FWCy:]A2H;{lC{Z gjz6[J2m_Q*qb	FXwprQmMyKo]YS(:}12s<U]7E~Pc MyEQR]LIyG>}LmI=jl%Tx_,jw~urhy+u`[I~]E&UHBZ)IK(rf7RbPj}W/V(TN=~X|jVyG+(iXWPO6*KMtb?3f(vVByzVeIf%gHE2||p 3tk<sU61>KF=Gc#NsXe,VE9{?}$kmQl767Zc?MIH>u!9p#l+7lKa9RX(djXru<MO:>0Dh(z:w15_X,(1S6@|'Dg):<~!!QS[*Gwr5+H|zaWnv=S0H(Bey01=frs3.$44Q%?ti 4+jY8m1PTib%4j*b7twV>;vA7p_`bJW,-]jUY~p]S6Xy:M^kA,M$(DtHc?(]%KjcEPT2k20oF_CS^J<N1a,lY#9mXp!h]`w^*5/q:#511v;B_::6q&,2)+5B;yz3Bi1V	SRZe_Bzlu7_eL.0({eTy_SuokeX/B4b:/<oOo )@iQR@g`Qw>TK;dmU-TDoS?x6]{-4$/reaMYNMnP?lE'('nhf:<~(z_J<zV#YPYe&4kXN1n	Xy/tS!e_SdG]xDb6LKr 6M$6NW17Q$yk94q#|84NaQT5i3-4VP]H9(WX#&yXq%+TOx(YL>2:2	<'-2 7g2!Bn3	+U/	(^7>'`s?O?;fQ0B6mzVx-1LXk^Wa(F];utO&]iH$6]nvM8}5Gb*	 %CV.j*TMT~@)!_x0`;E+TbT84T2e%Ku<7WRiCv7PH2rU.J}F;2CFxg}U]@f7X#6(rrz	MRi[cN2NO]NAyZE9#l;0><	OIko_7,DEn WV:nbaJz1	}|9~>&T<]LAHhS[zj,	rc5}|RKXAzQs7,6y1Z{)K6=xY	LsG,QI?pCdiQjcx'~Z%Xf]a!816Iz5aQPR5YLVEFFaY+)F5eS3A1^ dZ#FmeYs9zY2/G;e:,k9%N^=qPN,4?s(a,%q,mZ1,K7*4Bu~z`L;*D'ib`8 1`#4y+/BjX`3:M_PRr `4t@Z&8GU*,,HhM]C~C+7Sy3:vLy#}M3Ax)hYx/4;0%]6|vGOJ?7N<6g.K@uZ@kiVeg,DFkJ!r13RiyD>+W1>V;U'Vw :;	B*1h`Bo$0~1	A=a}w3rNZ,5U?uFmjm^1K1i	+,%tEhBj?4)ts~kOT@d	zC	synX96JNbk>S/{&^,L+88nMOvA%&n	4tC,>LGH|pE/ gf8DsXs2a,JRsY$UJ*s{+id9Z`<58x$AA-X'-:Wjd% !<5/P@PWbwvfgV2YV!('|N^Hc9l+p|5 Mdm kC]jgqszzKN)E{jV	 RIAQJYabA?Wb?-h%$RQ0M;<]=SJndyo.bFm|A(=ho8'hkCD]RNlO/7q?CARW?y7.(Zr>;-1H@[4r?6A($Q!$&`xxO+.|^ty%8	Pr!4ig8!R%-fSpub[#I6	BAb6O(Zr1*&]_8:&,63q^V[d*:8(U>N$.%S)![5}$ug%f-M4-<$ r)'Y,,jW{^CX{E@q}g+{WD.DhcN<:H=<>S#/~K54YZ&B:T<AbdD@5/6zPJgrnH4`K26)|z>u1H%	V`4j9Qt1Em>{&oVKK~	pS_tE&iW^<IV8JFEXKfH]?4,MJ8@y|In&WxF8*IA->&~2E]8Vp!=/wQY@FK:]pm~|/`g<Y@`Yb`3$>Pw.G!S9B:fK.h.<UhPMq)*`w2#[hcGQv*B;'z<7+TqNw_ 6[1pX}+7HY'=1Q%avUK	FpvuK	c/1:U.@(|>%!o]W9Mmo2H&8U;xL|:#2h C{9 3[@miT;- P~(:=/nGeuD{FJRRDd]Nm}Xm3jAy'chP$*i@_4)	I:;WS#Q_5;hN%8TJ#FIFoN-mLRf6[lC80v~2g@FN:d/xM%^(M',V@MLPS1TyBA&%!8t^[W;g2K9Z0Yn{RCwb9;V9}(!C?V&3/hao!+@{xzTLq0xw_Ng/OKFG$8)T*(x3UL|_NN$E]u$h3*28W|+k1EUjwi1jcWvr6Gj?x`,=Cm0IR4c03vz6`CR6rFm*>Ha4g4RDEiE$	sh&lCqtu1V5}YC6Q{f4ru#nv_	tV^e^KUa^bof-BjqP}=ABKk9/Sg@P2&[ymZVg5da}73-Q_V@^xf3(FVQrc^^DR'%i|@&w^(,g_O$t1:n_dAnNt 3[	*oJ;fZA]NS[AVj5=zU=V.21v{WPe9? `OiAF8_8;?+]gTv#>6h*A7>}4	LvCO1S9c+'P,N,[@ItCd/U#2.W]U#GP= r8k6W@Si^=7T21cF&*vdT'#HSH?b2ncpk#>JJ*bB+e%N.a!U_=0.co/3RI}_i=2)e;vk,.WY!/4YXgbtl==P3-1&&@`,07L?Z?-M8?=A)<'NiON@x)U*KyhidLJHjt=a#0XDC;g9!mN@MaQ4t;~*g96=EX@!C]#S8N<_ <fSsA36Y]Q3t;y:'gL7_~)$-[X<=~Igcg;K_VTO&DC**|i{dz$p&L[%~TjJ]1T9ei{x&OgQZ08oQotY;x[d#Zo4Bg1dK8a|PUl?Bw>JR5Nn$)6qJw@X&{G>bAm|Kl6e7RG_cy9t,98 NMSE$=1;5lO0`fW'b	(~#%?Tav(vCpd|[(#D3q`F`*V-Z@{38l(3-Wv3$?Kp~	&8BgMtLN$2.>aV2A1dQGR7}g)7_|]DjC] 0EHv1khhpiX| 4Wd&Mh6nk`%6JcV34xE~+MXB.I(D0#[ySvh}ow'M:)By3Fn0(L@?uX.&g0)9X0ZuS]=aH^@[,1s43&[aJPn<&y15KS:XYxc	'PDOigK.dCW7g@4d1d>G#5>hdaVSFh?}|+IL}pAF3)#[(dFtN!e*`8Y4T2{?*	jH~*c.*ymqJccJgL0NpKFQp1D2v6y:}V7?b`iX$ Rl7STpVem@?d_YipnB22]b~d{CM)cgX`)z$t$1kF.f?$k|1m0_>:49Xk)uK'}:~:?*K+a~Fgd-1L)z7'Z2xBKr-YK4FZe_|,!~5Kfze=dA-y)]#<'lB&d t[w/	v !Qk^g .MrOUsA>z}i_J!}cY4&	k`wS :s^'n*cTGK=lVw=K 5;5xa,%5Oiw#a<br Pm)%Ebq]?az]H90+:M~GLFF]$o6QR1d=[Sj7N3n&xDN#[^m0P>BZ]QT2?Vdf-tC%$|e D<47=Cgk Z.CitX-ZyE$174FpU71MoVc}JIZt(/?$7!9]y^8^$c(PS<VNDe2L5r/=8 >!'HkQV4C+SfpOC[5]VQ.n6P-foF6eceWoI}uA;NQ.ua $e>+Vv!^]RLpI(kgG<YaG1YrlY`;6PP~prML].EUD*	5N`0_hw+&0VhH/O4]?}$4q	7qz	Ed{d}%GXUjc|IN+:vO?qPr?aJRl8&q L$Fzi@xB*{+1h1mQ_/]+ymItsdN*LuGSdW,E3r*bUM|`Km|=?I.?J(@>aj3mHt6P2r	{nR7?O}.<|@JpK}U)2(MZl'Mnhjx~Rvk1~>@;9=Y_EF$&k)~Tl7ixMxp;4h2cJo4sz@X8YAhqi}QHIZ(5ON!=`LMIwIm/t/KXdzjT,IXrP}6m.	EK@-bU_C._Z^W:|E<*B'I%/QR4c4? /]|3#8Z'Fzbej-zpRI1`[q:?$S :G: *[DG|xp:|3-OS`&_	8#/gC|+VXD5`^]#ZOuCI].@	H!L&)3}M_4-f9	*a:NzwSuug%vxur!`sMl+q91O8V}zu:2-4B*XaXE%!#'5,+aCg*k-Jg#.$@&Qdy4:C2,LU1D8x->xEEEB;9a@EAg1HQaC.m8aFM*/-P<iI-0JQ	3qjNI4!s^a1rMc2y6OJx*:#P})u?*ZWid;hUn)XZ&Cl1w_*j6Q/w]_A>aJk3)T#n  	;6bEFb#Dd/($BsLz,P_E5mT[qwNxU%Ho5!18	^b/	VR5X}C8QTy>.,Q2Z2O~~v.6i#iy.Lsn:>VObZdIF%Y$U,iv2mM'#K?gH_/SBNDF}U/AdZkK_%emOLmH_?8+-tAQ:4`ZpfCBsM'1A+Cl-xzBJC=5(A^3{A~eQBK3%L2'n] ,}$?*-Fk0<G5`4rZL	i<P&6Q1TTC74pbKj0lGf$jIZbXZa#c	Ss&6BT{Z9`YJ^xPkmSt#$+L>_?!m/KX{f(}NZ|E6G^4:)|,d)3[pHk+<+j'=$lP>7gQTZ0S!cMmR{	Q%h^@(-0t5<`QG?MV$5S !ol]q( 5?Cg,?Wc4 N`jVo1+H?3N =,[@wO;m$sOlFi?z<i68n=>NN9i^FA^i%' vC1Y^FL!k`_!)+-}.%)=:m'vR}3plm_DW(ilr!I}`*)@_xKbfCg6y~:Tpw$5^YPQQU%-Gc@Ln#[B+Mj]>*+0)6$0,vW67'T5$Kq)]@ )n$3<.$Gb|.Youl?-5MB>:E N0{Q2pUpjo9]#YTX(m|9yFx_Q3~#?`Dtdf#YOP(`/`i8UYG?-IFbKcC`:b.`%Z	Mso R'jpE$db](kGj<a yl))N.[cPwI0l(v&?LN6&Y=9[r'w!hz_`F.	]#N52rin-)EIA%;+ V@7WQg&4mRbF3Qo7%	}]_C-jiJjvzl*	#/}s_mMn>^{w|9$$BkX#m5./aQf2]Vn?Eb=9~JKShDf!;yy$Zc^j5~j,p(Xau=!M`a	VARtpn!*J=bb{[3t6}_CIu4	  ?_QbyqSqpv:0=VrJ!^C9!pI_;; ?sN(R+|-YW9(JHqDtM@*/ LrKRq6)v2PH}TmaEX ` `&MPTcg@QuQQ(ZUF$!`|I'/]Jtoh*Yid!tv{w]CN#{4var~bq+sA;oc{f'/&dG[?8&oURv]ce~Hcwka_UTD48].#(*+5	eEDbbp8Ky3>F1)$0K?tJ,4UHU!WKg?$&&>^'xk-ENUA$^kb.l	<$prI]I,2%;)XoPv<Uiy:3p8D!}!*7JBnu9^~Q 4CuTSO9DTb~a9k4!gIJ*BLrj7';@S(nTpwk2-!<`URp':CN;Q)$SRH+Yf0;7IpCM*RA&{NSP3fO[,bOI4'.[V	*$/?s'jSxC4C&0{,xYY[P3)P9gp.<8<>-yGU6WZClTYzWA{Y(0:h`	#]<d{]@aQ]U@rH=< czKEsEmme|@+)$qE)CN2(IMmJ5[LM nLhh_M3Tb$*oLxOJX0NB8ItRVJ=Z)7'mV+%w<3sg:1RBGtG(``)Jc10R5x>L[_Vi{TgmQa1^FtOJ,h_Sg{ZZZ^)Ui<z%5Gs-Xk&@&/tO9{&z2P=`<h8b8{DRl4Jm<JPfplE[DC&/o)(?-L#Pe @DPXU7&A*AT;XZ->(Jk_e_*oUk^_)F9s+.93fNU]A]M	!ir=@FzICI[v(&7a+6Vm;a3W.7~ZP2R+;9]+FwH7hxGZ|uS3-6L()y1vN.Bh;2H06h%7fW5$^31l5adzNdCsMeMI$}v)--JcW.HT4XTY.Z WA8OJ@f]^k 9*tzp'58	{O#$tkv5z:j8(Wh1@xtfz.%L-$]Z;i$j4]B <(H}/#<gDt3;`(&QrXi,z,#@pe$ZY3mh4.<KssG1rj9]*:!*9Z>	h3@e($!=+-GPujpd,dEpT1rxD?{i#N/(mj&P>(!RzbPyXz+-	2V{[^b!nM6]uu9e(zL}mIVO/]zBCl&4V;P=,AZ7RPFN6/cb>w'jH :Rceuso^-_*Y$=DEK&-(;LTf=7L6UKZ`Od`AQv~)5kwi,]NN=Z?RH +hIGXBQxwAaAd*Ix,16cODT	G{rsOO[e0iX4~qwPqaj#FTb/RISXg:FSrEB!#1{|RLNA5},33TdbO5F!sL*	S^z|_8:C?w><FL/zKsH8Q2^/Lc@mL9bUBn,.vqZ>MG*gR}.46R AH1mhF(bc2ZY.>zCD7}-$ENI.:EbqPHoEbZ`3GOAJ@%'' Q3LB}3;QLfL,4-Rr&J5Xa_u|_F! 7g5dlT&LRX1-JV$4S`Lo0vR_]{'2JE1-uqK!w]+,?8m9)SR>3DaOyg2ePUP$LVHA9nMk)1+F>q5R$L<3%~Z't0aL`L`8?;5HIuX/,[:X-iZtj;?5d0aH/#MD9>YbJW$}afC,~RHqjdr$QX/8E+p!T0tO!8[B=K^6;Zp?Oa0_?G#,s4	JsxqXNu)zLU~I{,K1x3/'*e[^eOCU[dlTly	sL8rj~AvJLSGP)P/8K1!;UUNxSl5K'@'6GE:SzXf	L1FcW`!&FcEq&Xs[?cQZRLFFSH.E($S5X*0eZ'.AdS/J8UYk,/k0*p]?Avs0,)zM,&>fVYxFM_-K,nLLNd;MXG$wH _5OP,`YL#8L:8&*+qngF)atd5q,AN/'1qJ?FVb	S:*+? r$_uPJ3,$G'*$lwCN3,qapm;s*.n]b-N|=!d5?bsMryy]3W.El#rV?5TD 7fJ_L/yQ*AR:(*mB2E2-ZC~h;#^k~jI<RsQ	[_+aD5vNWcpY{a*CZTt#*[XQe;2IE[i b.~8z^.Y@( arZTEaZGU}x#Cy;SEu[$lC:Br7h/D9PNZ4]=Yu v/Ek/1	)WAvhZTW95onC_cU8 2m	v{OakPX>|z3#;LQ~Tqu|Yq/(?!(m~R_pR%,0+1QlM!zA-:= yB~x9'(_$+w%SloS0k&DlJbE;d:XC9NzvCFlN$mAE)sRXD$;0e/ZS*?N0bi2#+I3y6!oqH0BhJSW`'N8./4}+`	;d_r4/$;X`LaB^-LT3{U{2 5Qw=]LkbUyYPXSYcfvXGA1 HM!6CtZlL]yyvdc0:SJ!gU8v8rczSp:L59LoF{sYrM*b-9L`q<+JH=:4v)4&`!^]ePW]bv<z:l_lm#[::>G2l`62}i^p+3XL:/e{y{L:B=U*8C^mwf|bra	nL_Aa%b64HFC04|Fxy'Ts9:X$CNnoxe8?fW:T0ooh=nlZdPacU1~2>+F3dY$C^<HS7|-0	=?_O]!~Qhj=53; =e%k1GgouBU~*H[,Xa}fIL70}itt%u'qOZz?TQV[c}i0$^NC[<`J$MfL'DT_`Sp<cxWny/fDZ7CiLL:Aszq-T9:Quh(-UaiKFy|;T1HR XW2'NeLSGl?34`tbocJB'h6'Zv-|UykGS>p{@VF)U64F0v>H'UH>TRu5g	FWY6?!N ]#&9{t2sF/u_w5tq6&tPz$),Qqj=}r^=#}tn{2Z?2v@U0/,:VR(?rN;s.(cS{ mDE+QzAPGBPl.~#Q`Rw$64Y|=GcI)S AB;l<sQ7H8{Io72('_hC>[i{5;8$O g}s1c.duQeKtOP+`~SvHu%,Tu[]M&Nsul'EbT|Iuq$QU51(^8`K>S5e8/`9NGI=HD&GS&`>ItK!&G^% )^!SBiI!5*Qzy 	0A1>+)e_NH$P^5$@G}B):n{1}B>W^]*[{8[3rgn?(b&5k5`w80F]GA@)GYiij_oDkN:-_p6T&:aawb8` ;Jo$~6+WerN	OLu::	E	!(Tu!j]kf$>?&RzKZ`W#l	tn@4Fd1xQO`Lc%3=[,{5ZSJ!pQgJo[cT;jGjV*_'EfpR 7s+G)Lc=HA-_7eE<-vR}savOkVObS b!.w;ry}7ABEFX<#D[q6?{9?=|cY-2NFVXbZ|:Fv[8.cPlxUc>m#L_:8)Vt(ckf,hG}xa8Y~c|T#COod1e9~v6zml3:;EGZpW'4K`{o9	H_!RO$=EYF_L!sBP(t_-y1}bcLK,!J.+c (DgA|%c+=7~p,,q)<qNE_9P#<.n?%139;^.AyFW.	pVQ,_pd57Gmh%]R4?{P#F8|,^d{Q-5!S(_r8Qtq=wyG^&.(`]T^<9_LM+o@- F{O((b@Up",92711),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16375,1,0,108,1,16375,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44828,0,1,0,6087,44829,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5504,1,0,108,1,2257,0,1,0,138,2405,3359,0,1,0,158,3522,5504,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,1954,0,1,0,228,2183,11581,0,1,0,122,11582,13438,0,1,0,392,13843,14653,0,1,0,111,14739,15795,0,1,0,301,16071,16373,0,1,0,549,16890,17044,0,1,0,125,17144,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,28640,0,1,0,45,28641,29434,0,1,0,389,29739,29746,0,1,0,180,29747,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={30189,1,0,108,1,30189,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={28548,1,0,108,1,28548,0,1,0,1,1,0,10},LandView={21466,1,0,108,1,21466,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35895,1,0,108,1,15950,0,1,0,58,16019,19644,0,1,0,205,19851,31953,0,1,0,110,32076,35895,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,2608,0,1,0,444,2910,7666,0,1,0,57,7730,15176,0,1,0,247,15430,15690,0,1,0,106,15691,15864,0,1,0,92,15908,16003,0,1,0,118,16128,16748,0,1,0,109,16804,17958,0,1,0,104,18009,22234,0,1,0,106,22347,22619,0,1,0,280,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,45051,0,1,0,184,45222,61780,0,1,0,73,61866,68080,0,1,0,67,68152,70389,0,1,0,253,70547,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,76409,0,1,0,86,76435,79385,0,1,0,160,79558,80690,0,1,0,179,80738,80885,0,1,0,267,81083,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,1948,90623,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33836,1,0,108,1,33836,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={49353,1,0,108,1,49353,0,1,0,1,1,0,10},Bodies={61300,1,0,108,1,61300,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36581,1,0,108,1,36581,0,1,0,1,1,0,10},Region={91169,1,0,108,1,91169,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172793,1,0,108,1,172793,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={150811,1,0,108,1,150811,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={151900,1,0,108,1,151900,0,1,0,1,1,0,10},Mix={38255,1,0,108,1,38255,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={74071,1,0,108,1,47421,0,1,0,48,47482,59814,0,1,0,64,59891,65805,0,1,0,96,65914,74071,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,16080,0,1,0,136,16204,19611,0,1,0,197,19777,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={73397,1,0,108,1,73397,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79318,1,0,108,1,73546,0,1,0,87,73646,79318,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={106614,1,0,108,1,100586,0,1,0,64,100663,106614,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55204,1,0,108,1,36744,0,1,0,91,36842,37064,0,1,0,112,37183,37292,0,1,0,49,37348,37577,0,1,0,45,37629,55204,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",119},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",6206},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",3420},{"JetCabin",29713},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",5854},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",640},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local function go(x,y,s)K.press(x,y,0)for _=1,s*30 do frames(1,1/30)if _%3==0 then task.wait()end end K.press(0,0,0)frames(2)end a.look=math.pi local far=a.z go(0,1,7)report("CABIN178 walked from",string.format("%.1f",far),"to",string.format("%.1f x %.1f",a.z,a.x),camAt())assert(a.z>far+6,"does not walk")local inb=0 local out_=0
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
-- 1798807678
