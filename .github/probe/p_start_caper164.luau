local PART={start=true,caper164=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("9ICdmmGHn5A8	8]h](28CZ 	>I@eBE!`5tvSVquHpVj<Ia	du{p4: Fg5G=1i?/f x43e:lxFN7l=c!Lr4R{tYH-'CeQL!k'2[>LSVz`<vYsaOo@XicZ!MrNb9ae4/u(2Tznu#Ei(o5#FXzWo RzafWtOq3F[k<OW8a$S>;)d#x4i*Xe}X.VB70;8rK!'U:L!2up(H<K6)B7%{JdCi$6[AtBv5bo-[)*s#Xv_YW![CQ5:Wm<.		ylT<>&gdJ|595w -_jz?8`qC5q#m5bnM<<,n9~CFfTF9$GN8HlK|#bn]_URtA=S[%_'Hs=cfcH{[ @J6Hb<>m'mPI;iL908@$qbQK 	cC/BMunyadP|-AO&H/ZgS|@;K#M42Mk<sN5O!^'[Fzq[DI5p{D]Hr;qXA{:e>UHp[HlE[ZA{A1C~d-yZ$qC0qEGMz',z$7ap$U!ukL6>k+wUPrCyMT/GW5/zz-O@hV8l][Zv6oH~#~P3p`Y>|K:4j33^g8T3^yI5}YLmp3r4f5=|i^iJH;az^%u?+!|Xs)9^ Ei.]K]vjy~fHW_h*Xu:p		TQY?x*9es!k++AI	0yL@_S=	nZ_R}	TPoP|f uknG<`	(+*cg{<0o~/]HNf#^%l1-oYRe[+N$(Yl`6bq`i|8O>. %46	t@=1WU*7'R0hrJJ!;f^!'43P:C XEIqs#HD>@:6{/>=mqx`WwXK=;aLUZ0`=&8EpGe;7pi1!Jb/`:|eJ<7pbJ8*R.[mROG9hdEb}%BZE3UY!(P,v}k@BZkAoLT)npWdX	cFn<|aL.:W;<+P.ZB9iv:3'2u, (h'U;*=:#_w+6XgM#TP[{#0w' 	<B]L/lzjP$#U|7L+t+(%Y)(+_RaOHrN#SP+L;{5 g[OiRyIPD/l}q^ Ukt#s#	qE}})t{[djqVxhu%T5%-c[KqUS.r><dfu9rM/V2A#n$`1>8+*'z3aEkq%,Na<M_ty,Y'WfZ.RKlXd^`}_ejbnN@bVfaRSC2rwdW$S`bJG^HWcC~FA&I6	@Xc&yTszB{._Ufe,P'M>HlW? =r~JO:V?~E`R~tIB05LxA`e&J5}@23%qTQQ+8}4!XhWZjp^+M}Xw;0*<|mS-#J=^vBO#yB_$4IW15?D	k+e()i?0)%K-}9UZvLj#ABz#,/M?h'!pBVeUd/[	-h9F9$HSM;Ui=u.y$5nn2Hl,R$$52@p?qYSxBKAQx2qk+Fd!Q@uL_@VX23f>MW8MYKcZ'[<_=p5eX)u.$<G;*hqt},*k(q;&3	pF_OXYmev=Q;@cq]reg{	n0f~BmQ3wTUn*ASdqDV11A5+:epeY:}X>r#30}b=4Iz|uP]	f@6q/YI	g;&nRRMLi$#[e-v/-}LB(O4}LH.nNYGsB9PQU|dG#	A39@b`G)V<lUF%}w2-Q^Z<^_=	w+RUi8}XF(oEQ%]Z?^``)+VVgyJf7NeKM5,PuWR&+YsO nDj%M->E}/ZXcrRJF6$TjVCDK?PyOn(t=+Qp[ZlV1U$p;:OQKRC()q>x}^.ln%Q%j35f>iiM_eA3q<K|e IK,E	RGs=Kai_;GYS}9lf	hqx`(9!l)P[@$!fZ.K+j=:pOE*QG;Y30C90ZwXz4,Jcle]UOJA$-zCI)/B.lc9!EyZ_XlD*6q<IY4tv?HlP:'DC HVh|7fWgb+D`dit~N.4(%e|8i>JaS}}I#&JT,[+3!)rq0/XnV;^d_?cJ]=:.T#	P4K]OS&W(qm)Vs^`0w'G!E1B;4+OEi%MrPvTSVP{ub!$6:-+`5	H`e&_51w.k;dWGX2u/?5BP*-[rb!Y_+`h5H5V+._d1!wplZR#}.~#06CH;:4#YUV::v+0#4Bk<<;*M(V.4=%HL_k]`b3NNOXfAZ<.?V+:S.88Ml'nh[x@a>#<O*'7'4;XH';!*3|<`k2#Tf9	c*!<|r!74-'zTT.Is!tDU|3O, !][G,6TrfB>Pm	&* tuR<Lw[DDy>iW++ZSk`C>MfS>`q)!GF2h5aT#be]ZG'/u>^:eA.e_N*	Tl8LuzC`Gp[51DQ{fnQ6hgSaE$InnzGsC.^<8&a63.<T$CpYLzKS]zp*Ld_!z2c&(.a]EKS,L7Xj+#&.`tP6IZ{XN'Fc#G L3<Nbk!6Ey!fC]CxyU]`P>EAixS6M'#(G|-&TP2^7-|.-eu>At	OJ9yE@7tp! ]-H[RIF+M6v9z!&'LH6A~!@+Gz<L,$s:T.<r)c!w1EJ7a+:K=$!H~qhCz]TRFw(1N0EKEU{PHxTz{oP:uj)	Yj9Rj` {yYSV`dY#FT!n+;20%w E'40%K#V=3/%Ll|%kU.Y1|4{w A64<n%91UCDTPuZ3V+:dK|bD0pMT xKr78lL'OTT 6N_KT	Qg=yM$At`.BGeDCf<|0W$[sO+/s{gMvOkI&De;VH%+_J8>tvAS%3,=Ri`nL6`ZP2O'?[229Dx*ysj(K8P@iw?(80pcOGcq[843+'0e98`aN3ZGL(<'0;n.eZwjmg!$`eJBwtaLWIh#,>{yk+HEWsyo2`0{TE)R^RHC_[mQT5g8x;U?l:t^)Rsu#[hBhSE'&R1RS85?]E=%WC-}P>fKjSBm5D&wCra#Nas3l`F&f~e`9e7kcVS 66I!a^B4eA^!#9^Fl>YSdkh*mG$d7**1E%~KrI-//_`1VtN.0zWDZk.bWR;m{%zJTR>1<dJU}7cKa+5eRH74a8	Q37 Rm(I[(fVHCXK<v,X$3z<'d7?bn3Q3 lE5vH0i#,:%V]BTw;;XwGs@h]x%1|4y%@4PBVOO{T}WM`=I=<0`S&FK^|ksXe4y>P`rl}&5qiG4Z}~f.T674hF{R-xkq#)[Ayt DO`fPU#/[Xoaay7di-Uu!N7s_VAl*&ifWt>~x0xyO{S0WyQ%HfM;E@%FYNFt;KcT6AmR >[;$^i	.	N(E/VT9 &]7ZNE/w{RO-8R,@W(gOeSpgn]K!goV6(%Kh=p;Y(Sl2{)bI(mXr	w6:0Rc;qj]j_I?u#(eu_7762%:]iq2[vMeCkY;Rp9kz}|N~eWR<(}DSaeP&fcNC'+=pS^ZI%w2Ak@W-8!uDC9<*)5]0t}mU?7w:yI/P6I#p+ZZzHKO4	?m63Pn#_g E>xrVYX%gKJ'lw0#(K;9.E~cfbF-UKk[O8`NC$7VHjw:q&rr=m0^B4|^nD3BFigW$|U7zyH<)rF2:-	@Lsu++'p],uoSjRU;k4#G0;	@ua%5+`eG>]_`.	gUjuaY	m&.CWU:MKMNUAC>',|@1AJ65Sa,,3'{%JlZw*]5Uyq8GL4Wo7)YFxFxM$W`|#O_:CdcG3$s7<J#!@^R=!Id	_XygNPm@7S8K'B6[n^:w-{rarg8B>0F#K[K+@SL:Brhn=AKL~*$D5a9SU=^2n5`S<C^%: 1vq*`BJN:bV@]	(7cu@N$DoRS =T_=+/2u@H|$8Gf,&0WC`K&$GY[Eo?&0fcQ1YK4`r!f<4GGw+EAbg{(E!?88,W|6{Pm-SA.v9'MMGkf~UvZ.FW<.{_i8/V^>2})dR/KP{7qs3L3+n>bc5Xm9nSAmjzMB]ff!gBS*WeaJdG]:mZB,gmY#I+,Hb*M~%O~(Xq;c%`		qbCA`yKM7c!,|2_{;j1+K`m8	Q]Gf1K0JGtO2H9QU#n<]Q4V?gZ~@ix :=Lt7p-+^T5	X|PwUcJQ_#*q<DZFi(fVC_8'>(EcMlp!S_?-b$S[A$.j/W*N-17,!^S?4Lw	mQDsx7D),.2U#0u=))g138,@R`GxqgK::Nh:B&2[%s|yY$9(r&<0o4_xp	_m:YwN$5@HK:uS5J{Cz9nc*NaoQ.l|cd!C43zIWH6O Neg[^*;{{{P%vUmyO}}^aJF%{%<V	_gY5%A0.-(Un:1/_=)ksEnV=Q$2B<DGM;!zA9KTw>!K0RyS2o)nOV2MpY>rJWUnAcR;kFq[@3d)OSR{*LJ'}vM+KIc$FGDHzoK2e)E=.WAQ>Dzjqz.p^(9i'q22CE{q$4AlGI*YA2}pX%gsgnj[jBc4+aYqk<K[B5*/Z,)%KGwfTkLvl1;Ql=;(-AEf,-!?hY?,Q$t+1jiIWlJK8L	o]&(3~X(q/;3V[h+Atb	_}dmxW	|0rQ1|98m&Qd0gKl<6w3Hq}N8lD*`BMvn+?7[b+t$PG<A&9sQL::uMbISl{|DrES.yS,sFRpz^~x?q,u0*nV-lUl+Al+L5r{M.-QG4f2`K)T>|DA9CEV-U^YmIe DP+dcZ_'4~[OfZ4}t(H:2o?Zoc(w:`G`Mci38`ZsG:Ai<5/|Z7xCM4RaQ|)X~	KAX$I2=eqpN_W X!Elq$o9lA7,q|M#<Su*{[$Mh=wJ8}z]~u;v#<i83fO:}j9Y)++U$bM:UCi)WcK141v$2>~Na7Q+!o~z%Z-23MVlyClU<JqoRqab^a@vL0dw(,+L0KXS;u$^R^d4Ur{67Qwxr%Fn$IV>afIo3V!?%e,J4E	c<XMt.*MiGTg2*p[ *f=0Qmo'@_3$q8ON!$d}X)n19#/1;&$.|,=<% L8y|oCV{`~BE-B{w;j&&[TjKOUk:za:lxMdD	KQ&d<Lkz=3{&Z;U[r05dYlq:Od2q?(`]Y&	@pR_S#g*GTmn#(<QG4:?aZK[X^|ewEti;,)$uJ`	Ds Cf^p]+(|LNL}+G-:4j15EHdd-	WZI=g(=N0mELzd9-V|PDb%{O@Vy#x;J	+5	-/|h}|Xm8CF#N{;lP;7VX*7dw84Dkl/]_Cs:,.3G%-+;F.6a7Y]-W;Sm>iKM]~o9B$!PWHtd@fR-,W|X:Y[+*jlW:.@,e{?:^aB#oDEe-{bFJ|a?F$@k/D{BLG	Kd:#ClQ 5y6VgjvK^_!md	<._+?)#J?:>vTkjBGb=6Djb!lf))B6L#J(BD-$V^2vg)lt/q#c1|-$?!^-b*[>=UF9Rh6_'g~x2CCpvVflMH%0@{KN]2Nj[|Yd.A4#%#OqI	L~M-3_O#2WQ 4qWNzO2$}CdAAmIk>vM	/s3w!Pfyp/CDQ^'7qc3]B,|=(~<DA(uA5O17oJ).<J/d9!@b>UF;s51BcL~ JDt$TXTS8z}75|y3znHdV-b<31H-|}iNO@NeUM/4	3a-(	XJ{mQk[79*==cwAOqzbj!_UD	9De=hx'y^8pl]eIEB[>Il;x0JTwU9k->]1YU|+rOwLNgz`hMPL6DeK2W'G6d4H%!_QM.xB^%sftk7cS'Uk8EG!a@8,dGRP^47/(3WZ83I{j!1@C>[1zGY3]oJE<N@EFrv])J$b]c)#P }rMPX9gi5%wRkH`h*5ob@4a<A		xP`0Mg87|_|=3V:N3OPIeF}F<8)N,PY9eCu9' 6b~2	k3IR'R<Azr+;V^5+q]dP;/!RsOic`Ap?[EvMm-lr<	F8xx&Pzo/Q@F'N6UKQc/fD^$w[ga12'&_T<<PN^H8M.bLfF|p6UI:D[M0Vv|$]&T4D6c,(C^8H$LRrG>um6]g)4|Ab-CKU3~<R*95mM-P:k5WJH !6OUF_1$gX!]6>S$xj_80=NkX&NdD)^Z8lZ[j&Lemf XKB/~?Z8H0TKgd43;-p]U[u,W3^*a:KlkR&E{V8ol&t*8W1Yb4[B2{ibds]By]/xoJ#-#t7J w60+Qf3P>to)d63z%Z0r4b80c.	XX4';2>GWw<9Mq'&/qv<;MiVl5:U]3X%YB-;QbsXAS_AmA ~xJ,LG+Dj'C+dkx'$jb7]e%.%u+wR3nS*3)p%_$mJ@i JKH1'P!}h31i?fC4IU16y+;^8E>hkK.feFCbK:viX,M:=4mGR]//@L8Q#.R_Bm0$&R+$^3xgLQe4b@A# alL{Xe-10~G1!!gg	T^,@fu//v?MW8!W-$D<98FUM]>Bi3Y~R-[,+9Z(H'f+?qx78k`bOrtT[>xm[RR/CW4oo8:P{+lG1$Qp9Ine1-!),S;<WQ-*N;`-5yoCO8fAtD8PzD2X<PAJ1iAr_WM`.eubd&>& DZ2r'r(R:FWh@jlP9v~-BN@w6P&i:Hml2mm*kQ:cL+4&R6vGLD!Se&:U 5h5/t-n;P8On3caAw}QXqW<Gy'BiWdRh#Ws)c+cRSKh/G)22M=%HG^/mJ['D5-vWVuz7-}T{^l~s F3=v6TF:cWFF?J@,X]ER@_LtPS+0X|hA*3aNqQur<%W&tHo~(K#*T`$WoCM}yK+CMcm~SD)`N;tNc-{7ab'@+l	Vy+kw:ZpRJ8a,	4U{EqmTSK4D2:Ww!-	zoJ=-|.{zX)ZFPR+.lcKn3r^^le9vDEL'Yo(#w.]%9Ho%KG D5V0)`R[DZ]oUwSu_0~f373b=RS@e+p}B-~w^	!8,T6sLU.e n_+3U[3YgBMsfvee#<Xp14{{o@JKOK+QC=~;6nnP'sjm ;a9~,980!($vwBrD%:(b3`uVe(uTF 1158(iz3sXzA]]|nJ>T1x8e#.7S.*&48Px6m,&M9[6jj[aHVJ*	|GFs-<n@5G0Q!@0}Oo tqJ(?.!o1K$6|sDrZw%gc=Ou*7JvYC+b@V)kcnQ+}(D53//c#br!RPq(_[35$GQ{ cihb:5VUc},%Y;P$i_$qTGMx/7A^MIH'	?<,(Bl>		2WGb]PL%IDG*(	 ]`&sfpF@&N6`q1iZ@jLF[Y9< k/7J5+HfB	AY~~(7rUZz$(^F6+UI>HC94:<g|.XTw5X)0f@6N?V+/$#A}wq<tK8'UG)ebHmuwPY=nKNW.2GMDp_Vglp?>_`A	sD~j;{NI=iI$0?QK!HtFEV%M'CrtmMwOn4:P{avn	L=ebDE|`0#81hHrIK[-ZI?5#,C6-#8LBJyDb/Fo=o6eX&SoH( 'E{,QPNgh]2KbeZ20_|&ad{?ew[Y})[R3Q]IucQjfq5R#J)_^Mj.%G$4`xKcw--L,&'C?,]VHCYy[xlI{k@vAe^qf[: ?AIR1%,:yy=Zg2I>T5xk5xR'On7C*>&o=^kYe_N!pPyoyUu<Gyx/NA1j.(4Ief/z+PD|pq3B>iNJ/]4N61Y!L77N@= 55+dd}PyQ7Y*VHM%	clg6{PCKbp4]8LU->6+^(Ms@H3[e-hDC2*'37dtrn{p7X8R1[=Qs?Z+J00d+OT+h(-;GZ@kDdr?P@@KL2??_Q*0Nn4b;}S(BUR	eQ SC)0d`:TGu/>%{'rms?7s6>$Xw(RY(N?0,D6T;x	R`AQ!5(w_7]Oig&]2ojM{|}+KJ+NZE0#>EG>>xxPmb%2LAtJ9$Ua9!,>WYHH>[$sSJ*J1=J]B!@-zZf_)W/u7.yx05<#:#6C@cA?_7<.G]pm@RZo i'OKRfl>Ni /&1Gj&DecS=uW:d=nk3'^Rg*#3O8`ZF#>t}UA[M sPUT&.P]574Z%)9/YBFPt0!#16]z:98B.}V2Ihh1QY;<k>wDq*	~=;u~}gv.(|TiTyiXCW?YRm|r3_DGqdgb)}.%8cMoN=h?Ho-LZJ^iH^25'HzW[n3m%)YDkQ7Za&kfK`/z7P[wzG)1jRD1293?]I!q!(.8S5C&qS(UI[1g}u=9j<i`>>Dec;lR0tM:9}:!>%?(jO}I-nK[aU/2tjo]-6U'W#EW+}!7&[yoRYRiqJPHhi~!A(r-nwwY|Z*0cDC$	J1^_Os-?#[9?5L.cL^	Q-JQh+CcXpAD?]3	~:<9u6)6Bbg46^1*-{IO0:dT;P;U+?;P&i;KaH1P}q 5O/Q.3/t|eZ+Ti,6<1r:vadM?e	t2V7yVCb%!c1Xng-D3!53CP`JBWEiC8Mz'xFT$Abyl	P1&pZxI,O1K1z,CC6ey__h2''A,:dSQU93C)w;%`CqqJty7buvj^XU9;(?]e*y3JbI`k({N)}e&>/:s	ZImc$%(wpod'ND`_6,kg+Q+J:W5a$j&aIX.73OJM4mshC</aSAy'o.g)<jn,5Dx3^+-aqE6Ydwpw !_?'^)C:2{YVnO0=fNgz<[S*CTv?J}2=i-h3!%jPgTTI><|O}/X<X.SDgJmiY/>~HL,Gn6uy-Tn #]Kg	sXu@CG8Ubr%_mzOd$N)a]Ot0+W0!n>	htk79Ow%U>=X!Y4+#GAp3ST^sm..F#	;bIm,Co/q7g`iM^Jc !/&DM%Ik702W-z0Xw.Xj;cjCAf?{zd%,Z!7LAS_'9	WxPfRTacU7@-k]6Z&[JsKlg-n40rCd_N/}@<cUI?3.1)G@=5XmJI34h/V,_7[ rw'f3xkow%c_1FsJ`9gWi;RC&e@/9mR43(E!_X?BxX@u8'IyM.HH'`u.fZ<W.t}`l5;!rwT$##4+;v%7D*gGV@tq	.Zb^c+9|955ZAIHzzp%E6OOtT=fO$m+z] <:hI;]PRHFT9To9vXOr_=_Hm?U$c-D?+)S-,VvID|xEe9d@{2WbIEXf?*9tTB{7fFK4@0t*Ghr5xT0|AZ|:Vw#l[X5{yG}nS`a`6X/ ErD)(t9XC`~Be	[lF	}ZuRR4,V3:7vl?t	Qc%zac5;^N$ y^Ct9RQK0G4us*4X0%74Wd,$D	/Nk6u_{[:b]uwz=IsfZfRXn6-z#HQX%U]N15xy,TO2t8t=tEw|d*1s_<>9>U0)@_w|PH6(w(+9HE)hL)LD~`LxU;?FC@cF)V0[J8q@g`q!M^;DxT|z=~!@i EmocjujBPoIeD_kWz:=bOFTq[5zE}'6w_8l$(3zTY.{5)2'iYt8J2#+O_eErfSX&EY7:vQ?+&IHm^<Q6!68G(4OBX>PHPw<_y6bKV';P}ZSV6EiP}H1TX,iYM^~'PQMGcFF]	K2R>)ysz%a]|Bp&d>~N(x{RTm2P']zV~O0EAR	`6g~(QT5{JX'mia!DjFCh@~+nDBE	I-RLq=U*f,@~[QS>>:A+[` KXU.amDob?>4dM	:M,B1:@d}e5HR?x%e2	-mKz`X49{Tksv}{} E2x%C/1nz	pe6449xpBE9a1g)@X>R}=h4=x[K)d>sW.3p{N]v,7}%_YhL	~Ar/M`((zy3+/T	Of:0-9;Cf	7L&JM9*+|/u%YD.mK|u/F {NI	4`[;/S^&BiV4NT((FL!8w<8)e@VT[+8V`Od^-	q~aTflJ(4_:N<=HjP~4YiC$E3`B}>o7JkxD%KOE..Kb}B-PEm+tqU`C3G1u,NhYWo) 7WT<gz+$XG]Jw8RwVHwQ[1#q}#hV.AM&WW79[&U`dZ|f_@DANvA(~Vf2Xs96gD/}btFiY	]gzH+TIuk)LN]n.;4} P$bT2whX9*b,8nk(}=dDLPyo:todRGTz^mwVeZ=h%se+r5fJz}_'I;p,%}&*6Q7J&5#,2+	K:!;x?:<pd5su]<vpe9zpsIs'Q8t	69ot[xOV+mMf+d>NdT!Loi/a5P6MXmBvItG|Uc	N{|nai)	XX*SZqiOFn~o$ojs(~0eL9/NA`hK{5*h4.~1ckV({8qc`8/b}n/Ea	4c	_FJBq1$1!}^wHr+xX%G23pp IHAQHl&PG[u.8J?0+)|;EwNKi-ddV([]n+eP}B!MYW1@cq9.$c/z^Y$[,.m0 ~xz)Jorw7!n?>ja#1j`^1iMggP	/d&(>v!Oe(UW6aEz[$FT%~~r1I&@!P=J[# PMDzrwbcrqy3n-xtj1mOkTJDr#vdl;;WYP5T MFgEUm@	<y~ Q#-qpt 3bI<sE_k&B?VG-bl>J@G`Vi:po*g-ENoG{>(n&O3ED]dJeb2O<fN{oHL2us,V<w0c<F_qinEmgsIAGB:Y&Z5tP=6GwGK,4zwlJ?K|y^/E{Y/OA:K+) z!5b]eJLJC!7{EL44,G-%r~tF+=OKY%aDp2?<gYl^}91K?9M.=4'**.<~]IZPeJEX;WMrV^Kc?TKgYN[jR^8/E^ acX~~Pem;[6> $0$rj'`:i*:Bc^6fh`KRz8C_/10'1QeeBjxLfi%Sf<WeaQV4<yOS[Q vf3H~ST+Q||(o!msJQcdk&q~CZ@EJ_COF^]hN6Q$]XfGN+I 'nz*G<*%6t?$K2[D##>47*)3{-FUz?aL6R>Eh7U	>%f_>Ec:Km$]=j	L'*bUfy$u0!-Mgf28zJ -$:x&B,re:r	k,|08m'9!l]TcJEpNJd>(]YPUQj-fK4yE:1[Q~CCBF`Szyee?a$3q7E^e*$ba(q+F.`*EV-R,>Yn.0 y ;#Y'UkZ1;Ts^In775z/!B#&oIX:D2qtk]25I7#V!Sw]^LpXfPf _&RFv,F bB.FL6d7J7L}<2/vj8HFwY=;p^8adi kI2y`<0f+lJJZo5Rk:6Oo{>(*_w&Pq#x_B6qxm`K6&e#;@f(&,KY04hS+DO=7DRmW#H=IpYQU5rOw#EAU_:(N!6|}I:]hGgbgPVxThb,CggS1z/*E+V?[lp}%D1LZpi[f[[FS99T^?EQtNCA#	:<KF[od+11Tm(xv<FMTMX=uH}R?~JWGCgN75L[nC+{yE)>a-nb?`.!=VS.e^w)y,<l?bJ:{Nq@i8}=|(atJ0X#@.a;2<X$Vg+XcS1|L9EgNl$LXL^9=|)cM4!+BkzW,!W|_fg)OZuNC[0Q|~+(e2}zMg%9H&vZUJr/d}W;l +;J!rH:^#8#pTj.U_~qa_%~pl4r}Q3!z[i<i[m-k*':W[u[t;B1i	1/r ^1eLX=	WO5K9g]tWrVe7u?W{8hLn6C<<[*?#O*^d:!h& !WR<|x	ul6b4[BC>WV>C.BvGF!HQ#I:!}sWe@^z	*Sue.l^.w&5D `?S^HUbZX8]v^jGPz4e;EiU?.&9]k~Z_1]nY<('u#^~nE1?(sY?	dVB}f	[iC &RjPKS.j@sEA88X?.y^ v,tr@AY|!~g^c9]<8.3g]yP*V=Q@WvB%+/	4k6nbl''5uBay-eK&DKebA`<Jz)K#g	JLfA[8DxkP<!B=K@kE&-]{$!o.Bv_`:R Kqy9t3#%4fC=j!n+a1!$:+JP1_/+G'H1]m=2(2+OV%Q)f$,$L{JWwFlJ 	./^%UY>hstS9X4Qy}{MCcBA`LJ^)2W>y4#?GTN<,UO]I0(,Z^qKBki&CJzJI6L@$iI2ZRdkOKYzZXg+]=plmII**_A,Dg05'vY#@YmJ<Vk9zlDV :|	E/c432O7$yY*ODHsD+rb^OQ~W!u5;n]}i}B9@& ]eM#`]O>W;ZC,4uT[]^z2oSO~[enO[FPnk7ZMXFhIp(X	^JMW;UBc?puuJ$IV};l>'o.>Ozf:Jld	hjx!Hy0+Dy}M6685amdh=UA& ejC	FF]Z_1wp')gSKE)/Pki ,YRJt!LQTF0JeB	Pb+f~+b-9hx7SjuGY@Y^M-G[vpD DVEr<L2+!w(S;WU|Gc0!kZ/jG%D6}vWU[;CR6oR3ZoQRDV:`sK<PxZ0,~$7~TT$pQ:@v3{mLsf7IRwdo) SOW9KJnW}/(jp-WKi_9`Haz6CnJ8f[_FFR]lImEVWH'58I LGO5i+kE...BMpw)F W2>4/;tjZ'fgsa`>c{	_h&G##Y(?K~B6_cC2LU)/u]VX/&v}n)fv?m;8+I!`1*_y+<6)ZdH7'*Ib,<Vd&c9ntBRhLduWZuO^GB$qi4d*]=vvsB+Uv.^]i=&nBZYkDVzey-t-p{T&7~a65@Skz.2HsO0J?3;Gt	~w#o@AS`EL5s>_: 0|#S!VXPvF9ElfLphL)]dru#Ub:	HTjjG:Yn$9(5MA(kFZHd1608RDT^|$zX ,dp<H*Hyip&!G+g,#E+H=|J|[`6tT}D7h-'mO@_!0)<PZ1GA>Pq[Cbk!)}pCuYP{1xy =A52. 	Qg:,FJ(`w)vr:y0jG.2|$RO4Cv:Xpkz: |v2?(POVf*ox+S!%bu1[k]N4JT#ZV|g~l+a#&Gfc_dW^E%P!/>J-Q:Rx,F{ePJck]Ke40?W%XsRsD,!]1P5veLJ	3!(2*BE.F`1JAzr~'$XE*8J<R=h-fA0UzT)J)E!>6(KZ$3xYqVvf@ }oh`&Eh9Xj08:oWl0pp_%QcC%c0Be9Wu8eW3hrok,6p;NvQ9SUWO!93@N`?Q#a]{N`J,P*eFVj<	Rul&fDG DpLAb<6Lgzt]iv;0I2'>qj!<:LKohScW	<~O B~we`w+:`Lzy(8?BS,Qrb091	bv,^}u Q<#*a_XPy7SL=)SkMk3CO]3Wts%]161*pT6b;YUrn7}=pUq}#L~FL,rm1g*i{>Zj/B!^	?]utCkoX!'q<7OxuFy=G9<N!pQCMw]e*NJW23SCeq+ad>i,uR..y/Qyfc5*7r>N!4I 4C4E6aVU%bd_^w:k^1Uvxaw6P#dv8QVN4U7b$Q$?%PF`?Od/E>k3`EzFd/j:RttVEq`[XD7Ssd79N!<m96vU)PUm	9D^6.qQbHd	?7K'=(ImZ,ClhbvUB0#:e%h!!jC-w;,9G#:6OFH}h@0wO%}7!!So`{bQ8[k)+BDo['.62wZ-5M:<f>SA 7SX=bAdvD_otP1NB0'!t;d@L',=+VE`RPrTlwSYdSoWSb6kP]NJ>,}B^;C^WV{@ueLi,fe]qkuChR1[A;O.|v*a>2Z%2*`vtJKUh~X'!^eoN0*9*DNfH~PQuw3d.-^6S,eXE;WNjJDg;)NL6FGXoOY6S-y5(X;=6AT==6kJo!]3a{8#_JZe]K|=CsYaT#a+U>RKYd]~P77i3HIEA |hGSW]&Sm.#E8_6!DL1LD$uEgk)6Y.Y`RB+V8ZVU!2Ksr)|=CZYr`XT~9^_yyuWB[IO{{[NmILDPCOEAQzyEQp_.En3OaE/=Kk U$H~)l]HdbgHYYc+}qYlR~4D3ml.u*JK#.F.9nRj@Iie:WT0@ltbBN{;OQ%zD4/_	WAc`M(*7y+.N$Raq9q4Se)Im3p6w%_FJp32he6!q7ig$ek,Yr_DaL:XPc>OoSW?0K9>N_Vh#=3!L@[^wI0d#L	lf-3r4[$zFmgCw)n0Dj*B[P=#P<eV_4%.@G6KYNVC,MdYrz&5Fv_F2nKB	8QgUt/CoSo>Gd{>QM@	0!d2yS(k^g)nST,l@*o8	#GLn[S,:fXu (e%5Wo&	?{^eiRe8x`GHhlOl#%BN|w9-PMv@&=b1x:	oK8hI|Vn7^^S2S7&_n/#0>)UdRFO|!;]+t|mCO/%?U`_!Rc /Db&.>4)f6X(mVPo2quXdR>	tnJu25G=M[=A 7WiqGHY 	[Z^O]Xr;_ u#Q8C5y<s(&@/a%88BJY>ZO],h;/HOLD8c8Cjd/kN{dT|r4&(M@Ne*D cp=O<7`okrdyq:^=uu7&ua+;tD8!ZgS@<vQRAbsh`JCdYlW |C;qq$,b]qceD6	|#VBpu&c+4vsk@WgG=&?81l<K*gD=eULuq-w0gv33^//VkGQ8M~d{|iBT>5DfuZ.C2w7W' Wms%~wSHVKW`OUr5nAFulGjy47pib6c}6{UE>pX+Ba<N:u3~xWK=$AVXCEY0gXcc2[`sV-12kC|>J36>r#9SD-&C'#fq(t	/yxvy>ds_	7qH	F0)XL,k?_%[*:zn>MUFFm]CM5Cdn@11N9<Yv';T6r95o6V:bcKx~d_&V|b-8'EXIyT7fs2sqZ#*	$9O_:a8<$$GM^ fe@	X	+>`4jtBEWmA`+8BP4?b:Oh~)G`,gL}P=?[K~y_9kN:*mU$(ex6OmJ;P-aja'8x;2H*7VPrq:*Etzlh]NX&6;mX9I&&w#ag}sOAkhLLowg]A=<-x4%>5{,81plXk=R	HA$0(l%c}Eg?h% =31&6@YOApOcMn':.n'B[ DM^l%CTK thSfOL(6-9VW2OVm %j9|w'2;zl`^h.;8;UkV?mPRauoW8Dw6Jm41]#i0q+`o[d{=mmcQ5w8/U}>s3ub{L#Q[W&+,*o(RP TFI%8!:BSt1KTZI6tZE[iW7b2$L~*a[OF_`:N>eL(V6HY.BI%#K8rio,l/jL#xmQdV}GWQlI(WPnZ*XDHUH$)4r@+fNi&uP2C(}!,V	e w#yy^3qz4(VJO@7Ii/9@1(i^	)mnJ]iXTpN&g},>y/-`}!<>'#z!#}.W,zME+S.#2*Ky#a^Kn8@KNDT:r=,~01XDn6>`d@	7Z#EXh`$Jd&SZ]q]?cjQ3'1.Y5_~hoeI5NWHF@f4xt qyc)kU3DpqJJ<VI=bGtK  3`T!RIZW9[wYh6lwP[KIH/`Q	KsLnij>S/F7}.i+%mN6qbOlyU-nT~|X<algn|t9++iH]/ymj1VpZ5UROs*1,-1zoA$4G61@Cq?6Yd-E5s!FYJ2(_a)?mRy[6.@<:>T63Y7=e<t;/3@5:Has']6ZFVhgS|1~%[S[v<vDGH+@MWGrS_WC8N$2{s:ue;&*M2a1o*>PWS]|sy;s|Ls3x	>w|0M?ER7:sB}T1:SRxLy^MaC5jd)q)HMd|ythOk[7S	.[e%wDIL.N;;RQ;=I2@1t_[s>OkE1W'STH=B&G:'FLU,9-JU_DVF[tVq}hZ>?$1=(^c(pNh&F`gFO*iW9kW9.arHZEV%~*6^.M,/Xn7L/2=340')VZ'.oc8DmOC^6%rt&/r/$pB	 6%Cbm,V}aYc'F|r$f`,h'gMh{726$~WPx`j7^;.+vS6|Z DL)P0_~X(AE_monFm@R]W<?Yo9xustbXisEDYwP.k6T}4R5;GCix2KYY'jR3`!)xD)!`lZ0f3M]SR	9G/>#.C;tpt#aM uz0YtO<T@:zE>P_87DCi7JmRx*1zUUrRK#8:oi3tP.cp^Jh9(F%_G Dk>;~8G.Z.@=RX}7[9Vf8|ELMMl&lvV!LMh3#*S66[|$1!J7~+Xu%4O 6Z5zs:O=*p{s8WGR{#aG:RC4;$r84>x:&]Sq@5'GJ`8-5QcF5O]F=w	W9]X[(GDoP$8(h_T#Pc etZ%uFYg^2b323fX<VWQI9RF2|.fNaY,1&Wk30G_696Aa<w--`nxK$UJ61e8]:;N xx S?l9w*:1LY!?J*fzAL,9P(5bJt?#urgF)|W<Cl=`/58D~BXp5)wFlC<2X)O]9UqDHIC7vP&P3S($&}L6Mb@)Bwvc7DfVw8FMGsFl|4{IrMm<29JNsqt)U7Xx0 t	NB[`C&'{#(Xx6X1Fxhxg2-`K@%wsWVpn(MM	3(FiJm,Ja~Z8N~Q(Qn[V6d/_4iz?<i<v H*O0rMF D!5<9bopNXK+,7%u-q	n0.YRq;YpAHZ3{,j}@)LHDLr/QP@T7B$(b>'=0@,U PrGhOPM]~3Rscib!ZH;g(K/#:l2mg<8:eV2 FO!Mwb$L^G R6NT?{/&3|@E7'bR	#'6J8}E`,cYF>Z!]qF?o2p%h:r6I_`'DN}4MXU)SV1E@B_`Ow0p	?}_TNS-71*&(7wz9sCi@wRN[[pLU+1Q3iIM69Hb(oDpED8u/c7<5pF,iO'N.8, psTm;*]d?[Fj;]{?/QAv*d*]]/9OKJ#'Ff4i;TsTU[@0d6:B/ HdZaalMM=-O,u<ZL*{4AvfkEDKhl~RT#|}5j@3NKYQ*O04UbE?w#+cnu)OY(1e)DOjvwYHAVW@_k?&}Q1/WRSq'M~r3A.]~sO$M1iE*j'G#>hxhX)#*hPxw	L	dTS!`+b:Q1(K&ZP[bcO.Az^bBqLP;cxd:25ckD~~Y}^rB?n-`l!rd	}rU]W,{Os3*G :	y%?$P!^OJokm-R&G)/+C9PI^IH	4'^){'!6+I!Ib@Ic^)bWXnXDSnzc*Zc#.WfLq-]cSBB*DXb3!11A*E`OVHU*V,'k9Si7{Nt`u7$2^](5E8;tOd	EceAc#2*&cH!OQI~_L%WZCeb.{;a46C+Cv#BO!?UG87[|bU>XyY52Z3JV@u@&dbYP_aRsZ`H{Ysxz^fx&`R0&ZVnW8EIR 	wNmMEJMD,hPZ^bz63Ot&S+!I'?GlvWU Um_8J2TRXpk?		F{Ed<An?9vj8UY(d->nVFZn~2VNoX$Lj>6Y_[	*Cp:m.qH4y$:)sT=GOEd1	>10i	{`n48~NjHa (_G#LB+Z/HAM+27cV(Ru|NUO$=4k=!AbAd%R>ez-06LZ8+bZW`4mD:k#Om.dfuTGZNAD&T6l3]U@w[Aj !1;X	8k7e/XiH0IO+>w/Xm6VP0cK7bWrT?=jo=(]^K#[C bH]%0@/;-zl^mCK+pA`>/q{Znk*Pba7M/./43cs-(p#Nv# +4:2]DVCaOOX7p6z,ri- 	`kJ>gB$_5m);DXeS[}`Uncc@mo973OS*bdOHf;34+[S:rR,|kBH+^ dN t6+Q#L#Uu;w{>lm #cHhN3G9VbLfk{AJA.+x*3mfL0$Ao '9F#r;Vzz<Rdlp#O,-O]98#5nC	=YT)L9jWGUr_YS.+~G1oiFc w7Jb#=UFCfO	A-U.cjVDQ}fE2gfdOp4H,I6;v)dtOh|h+@A=Zdgc;@1nI;LGF5qF'GV#uvf*pyw[+09~I'S~oB;[-CCjG5NSDaMD<Wnd6dm$'!UJQ!T;:`%OY]x|TH;YL0~:B$bZ/SVZI/C_9|@3XN@U[Y.=,l	f[aWwT0lqxeCK_>U<	-;iOy*V4joT8?6q	w]xV@]eC:vgT>B*5wn>9`GJPLTHO,QrV4,e+tk?x4rtJBQ5~Muw4,z[s vUC@8uZbq_I&rQpKKI9K*[r&AuirM- OLGSzoYRO6Z	Z68e!fR=H5v/Zfc@AO#N6sHcP^we`~CL~Tjgg![2nH{oA%j@|9v]w;.e%Fp6o=x}D-^H$b-'?HQ0KFmr`a>X:eRZxC#mULM?s<*Hk3=78Tvlq%+s}%DSbIJuV3o#`KsIE@@E,b ]O_2$c>	r!yE/No	':R!|!ZS.	]FP>)0g'v}#S/)AHPPSbBgFYeS[HzM6d]ev ~m<Ly	j$F#-/L3|F9 IsmS O6Jn[~~Y@8t	?v3P<*pjI{O~/P@AXT'8I#/n`<6-:5,`.R	|z!yy x,xbYt$	t82<q_d,=CANmBapOjZ:a	THF/)7dNiMB4VIuXZdA@2eqAVg3d$@MGP2u.Tp1gEeBk-[7&/l<I`^+yNcC_Pa.$Ck0G4'XMDe5]RB1/sY/h	H==(1$Nf<{T1P;MKiTJ/k?v++Qn$6GH1'}=P7.X`rEyBvQ&D]SIV/Uf%)VXQsi3o<C67/XVt8,Y3Kt>0X+1l><x;N_9gSJRA.w0$vd7[6LF[cH|!s1Zpkr$K[pj &@>aFgjN'reOZZ9&/MsZX:GG05`<QZbuv0MCk#^W8'B=0&b#;_zRLx,X)}[Ta{&bMCA+d87IE:ir#u1v8WpLHV^8`i5O}qqN8$L@Q:%&vS p?RPy2B![R;Kwi-m0E@Ij%FO9rbNt&(wY<1*)3uy&&95@L<2+3 gq$]dCD>[?H-g#5rnS:xQ:H0E`00w{K@O[0<Li$k`!p-3OV%]G;#.i.l!uYp=kU&k>Wr@k5+pIaS^:/~Y;c9EW>qEUpV1!*cOl*njzhj`I0,%MFMS/>c_Gr(n9Da%rSyQ2e>@I*;ZK4e9;X1Gfk_Fn{P-.21% Nhb.=^&.hV	YF1S/Vn:;	fYwI.Ff@!{,+V$$<0A%9PJC(N}S*I3Nah[|#:#iw* ~6TDL-2/;{M2qE1w!fw8uLgn^?6q8p4it|_=?Z7q1N4?Sv	qy6v0r(_L%1c-OzBWE>ms[e5ltDj Dc*9FF^`u@]^R|OBkT+Vck!UZ&~[I1EF?'D1UwkKxukQC1gynn|+)}2quo!P'Vm':-7F:Iy$u:fmv{&9ZBT}Yd,'0CF>CNf_CNv1k;?? +ZS'!.*W	lY:%5+	7F_-	SNfPVK&^^`Ty!{$a@xpsc^*?'n'__F;qhd	3k0g*9fN[*HN.FcpZ_+q`L=|H!_oA3H.A}cWE>RbLc$$>Z$kftFDIZH-el&ZAhIX4>60L?Caj-%	H,iyz5>DY[a1kkYN8/TlFT	)}pyP_Z7S!|s1PP1L4@Q!x=*O[A9K%,NeFKano7kjB6? F=ZXHaaZA$#^,.AH{)/@Z,_v2VPKxt!a<F+X<-1m?:,e5bIWTvmxO2+_t7_g475+q-ECY	#.DTAGM%.yk6ch2Uj~hmU9#Y?`N^GBqNsHt}!2dB=/6o$JHljy~|JT`6Y{zJokPE$9BBVI	9Mf%wU7*mFc]gYI<-=N~`R>fbe-(%A;UU^/i@w35n$x +I#9Z:4E.g:fsDa&{^2A*07c]zHZ9;uKl6D=#s#J4J_[6.j8{u;KrXyJ&y=.`@AJ+;cZCI4wY.fWl=YTW#ED>,Eq1~?2=UF3Qh}YH$oyi<.ZLjTq]8Ep|Rbpc+$(e%LFlPD0{~d z/iRxey'*a_RuRNuj?c=R#h$!b.g$~1U6	A^PhGvk%OC @Z-dVZdLVoEq,e*YIfaIGK9W>MA9S'n3I4Z?Udq#d(2uac:W356sg%:]-Cl;yJEaj*e.>Tbg1`uZaR(&eUW(q.2T-ZP'6h1SPSR6m_qIUg2o,9ftC3sm I4@i0+~/QOh<*L.'t*h2lQ13d|K1_O@Wy~~SgC}R$N<viELg#J)~l;h5R$R$UDQJ6d`sD.XQAB6T4r3~Bjdc+%5^Kf q2(G1Uk`#S}]}qX0=*{Nz{4W)=(}!WncmfM U	NM?PGxp3n,51VZi!7WlKWfW1#!;rIx}xR|0U4vD,G$3Rs)yL@*.+Uvqx)(I-F%ePAFgx<^u8BxIUfZI%^<!g{`w?zdyQZb +:{	i&(1`^A#AOleFH;fv*$|ECN3lbz54k[['V	Ow-`$cqlX#z	C*&f$ dV~q_KPc3b+!dX~~|&F}BfN6H=0vnuB'ka:eJph=XAQOcU(8D/Fye;V|I#]B_	Q&~!>k0Yh&dKErW/t%.=x$xKH;bf+irI8Ju)nui-SdcjF[$1R|CPY<iaVDQJV+t)/87)d%dOYa 5,Y70V?I)f@}lD>V|$VvGBN:8U8}~=xWG)dARCbQK#$6~Y)g9a{k%TAT`(37Y''8dCtb5`T}'cU( -)uT<P{o&^;;;Uz&YdzodGxP}$a872Ss*)eH9/;IT7;J=&4p)'KoSgEc*42)J9eciGZ!<N;%C.9EVU53KUN&,l#TK9KY*;s#dajI`*LDPrl?/o.~XVR+8~3eGNw<H.yKtBRAQYi[W2	yO	E	F?$|ylxCa3%5 0#=q#O%4fVtT|v[Lw25$]p~559a'zDr^EK%0]QT-L@[L?xSdgV2b.#4'v8RaN#>mQvr-6[PO]}Yl	{RXxzl!D]4d$AuN$)J%&xu|:^a}zOAP(7]SD9V-U*(%%ej}Mu|uW&'TU4U&qy)HGY%O UuO;kM/lK,m`VO15nfZa^fFf_`z60E7?		WJ}n &S)oOe2V	8nFD`0`a;`h]K~RG<wyKy0W*S$%5W14QNucu[>z]1OYC':%'Omk*B=$[P/^H*hP9fJ-9zVHFV Rc,cG_NnBhO%/Q;T*}]Hg!=h6-Cx,J by	ICsbpO*?`WI!{:&iVkhk{A,+/T!!G3gL~&?WTf^R$nllQv8`M>5-rICc[A d!tz3~z a7ZW*^ESAa_;/piqv3:d-p]O`!S9^Q%pinld _g%4/J7WOWXD4UMo<:3Uq%EZJpQ;|Z~Z/6hJ'PWr3WBs+Ml6pWt'2w4FEsVM90^^|'pg[BH;F$7,b2AK)$0yz&T.yk76x/t|VR-sFG.51hA?#=x2SV^p])yl.iM$sS#'$m0bC&3!EiJ!Y(lt09`e3qwL&1^I|]|J$) 8@R&Od`V6$M'k>LD68ybR:qM{6wz'#>B`7>Z8XIWM~	=l?w;JW?V;J,B+YISA|&%qkuH$O^aFVB+tMhf2G3kS8GdRKU[*X xkltd-X+a*_ _<m)rfMWE	cM(bN3u:w_$ytTl%8|~[)>K90d.ZB<	5sb-h5t74g89NN4x9&a7RBL|A&3_: b5%SG)x0{760<.6SyFV?JS_832+9o@g6yC@~G^6PQ5HuA?G{1V^4PT/k#Q];V>	9Z`r^6 ?MrL;1^1]^9F4GR<TnN4|ot	HmP|3pO[ftKH-m>fFQ2k[/SgCMn`eZ(U?C0J&7bMM4NEw4blOlc0,L?RZ]'XWO[iu8$.|{fWrh6iVt+%X[(-mn7SuOB(SCyFs&]siSx+.{CG7 |!QGt(X3TAD`,Zj]bO/ZA}!.||:zHs`+O>-p{yOS8kZ':Tkn'#Qdjm)+%eBX+iUd+VW7A*Z|jPWx%a(H?5nnQLUX>e6PAm+Q`}p,YcP]<!icYJ02lRKj;m'=RmmO!UPMOjr5;E8uUw6pSX]CqImOjfi{IONq*U!zP7.Dm[CseHy{4CfSW(n	~Wu9.6tS2U;oNTNS%Yr_1I^[EBa&jdw_3Z0JKRI'1.wX]$%z;7^7YY`6wENWN>~CZ9,Bm{8LvJ)J^rG SNHS>qh)2Gd1JLu(V8pd|'MDz,Q/4'S<P+;^GuA	#vXf	q?rb8VlEK$nJR>B];D<5Ot,_NY}+:?Yg.%s:'9%T%o?N/X95)K>} +~oQqH^TGO@'yt3PaC#KSA%W+$B(W^9[sMVa_CD>}lZ41H8}A,<gYZ>=lec49w03_f5`det<R5DkIBL$!1bg[xWIZ/>%_78loB-Or[Nxa+^ejVM>cgW[=1ntm!k3:LZud!;N0oZT%A7t,PXdpK{9.AP[K21tNW$7CMi1$L`oC=-F/}	aFhUK~*^F	D!7>hp_=EXaKx}qskDf-;pF(zz7)Uie%nZ}@S;(obwn~aZL77)g!1(T#;	UDam@kdn8Sw=~^	j,W>*+:j~m{To+i}VoNH%|.6m~^%	?*Bcr?=6Xv5*p12SG~LKox'}3f@l*v^x_M/Q'Y8#!LwJx@oIU:cCK?{1.61Oi*<->1&D.P(<;6O!a]K`x}a*[S~F%w-n>KubsJ 4Y^(>9}yef:o G	^eU*JAJLQ$*`)*H3TV$`bdUwXoj]44	q.4`(`:IXl5+?RKqtt`)oL$O,FB`J4y% ddn|/G>ANP&ReP39rI8wMb^q?p~P.F5Y|Y&RM=eK[p1aJ	#v/qhM*em=$a+8}Uy$!LS6}#fYG}*Y?k@52eCrnE&7mlG/^P={s:;aN	!)Qtv.#7	r'	gT>}0`(aQx:!)AoqQcw41=z_2Z#jR=qf+7Td2?MGYCQGp%[Th{NZY{lyI #(=5[s>7mT%;{py#OI(&+A;=Ln&Ur5,em7 ?{H&>ILeg]-p{IjKW,T654c#4>+JnF#6vg)E[zw~JOC6(lVfFq=-Q+:m?sAIK#}%Cz`IS#Yby!)Xi@Ioe,xax,nFn!sU^+IJgWX:)0d)Zn>'!;FE&?9]`P_@43Yba1vr@_P@@|	e#)4UY&){Tiu|oI>2@0VFB,f;%d7<W|84MG}za-Uc7_U=wRa{6=QXDx/lRcCj?Q]1ZG#{I=<D6)2[c-!Zz I3 sp,AQ2Jf#VCo]*(_B:h9qu6xnY^&p 	CnplRru)x!YMW#,8ZIjM8P=)lGT#h$ddGU=]a8Z(6!ya4i+96:mjov8Bhz`Sy+eU?34}nb{BG:_@	)h'+c`n3R<n]_J7E(||,:`r=fcj/,vm('Iv<e-}{sT!_r$_#5i8i70Al#(=d@sJF	:;<[_+6J>Ln!fWfVMcc<g*_v;nr	Y#Y=USS-r_32AW)fW`]*#NBSl;wjUagTZJuCM!U!ZXXj>k1oc=,>*s,Gh`Id+sd(P/>+q$zhj%7 +DD1j4{5C#JmY+wXRfjbDQ8^l`bYT1i`cV8koGDT%nLnc[-		F,'N g^^_g_yThdTO?MRt.ev 9OVU+]t6ANge<hRqH=k58`(,Z]A{l>ne1pEFI&?2;8?f/@{%/.C0+}dk+Z.kj>]Z4Z6+_})-K3B%5&!&%k#5-Mj3p<E=H!,e@NUTGWO'Jd [G?A2Dv{9k%N.0wQbX:Vk%	&C$n+[Alf]`R2I*!Y|2DZh,u.r0_|sApDCJKc0h,!xCAg:6G}M[O^CaX~h~COvv$A+Wj'D%Y8wZwxRD_	gi?[?z`?A4]5S~/!0?c1'FUdqH N.'$I% b*}]@JE^j!f*Z(hfqFwRF[fyM`X;2;9HoCd@5Wz_-ZuzCw1P;qG	cw;/7F![7s77qB9N73]+On*8]c2=D3mtNCI)CoE()A!Ekg-8JFM`-m1}D5=$4w:UO K|,7R3/#h.:%>i!w&+.=>E(Vo)C[1U3z&-8J#IJ?dVMn+CpMRW,m>>_BW?B{&%F~!xXNh37=>m`uE-;?mU#HCfZBBJaTz!WEYL0Sbkf:E6JasSD4K`dS2(VDG `	2@0Sa8]DFg]+t4L`))oyGV	Ef%f}29iLD3+L_*TFr|IIR!hHT8.>~b'p@O-nM$NA>[0NMLrXn{>SREn/=c3!h$Qw#U>&B-/-=?O/K*MD8OMChdVcoa	6X3[4WH)k3Q 13{tHNu@)QB)6yS`P^Dl0N<4tE[,WX<Va@0n;UZoh+P2^/ k$`1`t_)=1ou`WA'41	OPSew({_9>x.|wAkApkS5q}K.dYXC`~p:T_mH'U8;H(#|/Co	GEggAk@ic8qkG^GiU]F8dS`#xgzcc.6D-MzR|N-`u!*	Tagk&l(oA	9/JoxoG4hV/Y.9K{m1%q9Y!${@`3_6xXCicm47L=)P'n	:Ir^0,	SbL <:gxlK	j(Lh6nCfCERa;JX&B.Kd#$8?6kP%4LUn.-gDaAUv^d%1<1<j>lz*1D^E7,QRd/j_wf%iV-?Xg3 rycPOTr:8ILUWMH,q 8O3O!lssV)Yk>OOMO}q}9L#4IO2>]-p-`^#@xfKDX Q-~ig1Li6;NfW:`R,'y,[0#aJX4YX @98;m&KkW%p@9W^WZs	=Hb_+rr{6D!+uILFU'^[I[%E8xiuPW'F|Hf4>]jzaH,7a:W!&I7$H8swob(ZR!UJQ7pi5a%yecM]rB 4.E(_|<J';Z(~QkquBeeJU^jZIo(R ;!!Sq*3fA5/y*z^b:XV_`UV6|W~>-??7-^Krr8#1?80H*T](jbJ8:+-I83yM	{0fRM8M>B9eEMjQhRU1uPbCI@q.'.WVHmv&,pOl! '_Bob1}^M32P%0gMO S6Y)(*nL|Q_iGL]kR,L=,*H[*biXDpn97Og]g`W1gHXIM^.d4+)x*^k-p:a7snx4[c-'=!Vn	.T]4	([^B	8)gC/5[a6u*^ywXJ?S.AC{GLH>/v'9u0@S0'Y,['{6R4&<.N#hv^a9oL[PX.'6Tbny}m].LM^<|^jybls0?`ih|Sf6C,Oc-uqmz8mN GLSS>>;,-Bo'NqNc1vEt%FAs<=n'qZ6SH(8V'xUpc1NjtU!1F`/-`=ug>:epX?a%JG;75RG4/| _MgA 5+!B78T~sL9Z(g}@^e[RUB%at;l{FGFw=BnQ<b:YzxGT?TbSEbK`_[(!{g!n8$D;v'!zTt[ijk@tKjJ9<RsQgJ3X$)}TP3lG}K:T[T8NzwZl;%N)<t>i4mV1aM^]ZHbt.(E62l,1FSh7M!I}2p0ls2Gaj.rT;g{gy8Ow J`~'?8O|zlcj`ph}W1}B@.H9Y9y5SNJy+:&HC)gVf^?Lbn)A0H25yLdK,&6|`AOWneNE`$IgFSgs!hM7P:=m5iI7m,ZU^}s7Ii+P.Rb Tt)Dv=pe%q`h!=gO?X_.<lZQ)B/_^-L2W2x-1D<a1F?D]	>H#BZDZs]J;`+dMz`F-3VrS:15~gDKbWE.UrwH?F%oYsR%5]H~sU`Mt6{g[pZq9_[]`n<].qyBY6U:|K(b;3zvjeL4?Pd{pL5C9kvv`-)z3H4&eO1F<<:ic*G<w%!E4V#G>t@5=&GN|-3WD>.Jb7'kg]>@*?ZjZ|:dp8|bBMs'90V|aBp3?0+Q)B=GqbRit]t%Q}0Af5jvur+L3)UlR}u	@9GHC6S._{dZYQA<^#k&y Eht+mt'([!nDc*x1`>oRin@#fafei%wI}O3cZ.P2wAjEcB.98fiQ3':YMsk lES:ViE]P*r3KcK))+}efzck'Ln6M7agQ):WL<Gd-98KfwLO )bZ('0>EC'rN/]8jE7zJHw^S6 [Qo|Fj`4~w6EqP-2trPc?5|@!q'.ON7:1bhR9Xz]TF&(V+P,1P;V	WU.o[v(SMra>W&/k7s&]LX'q<$olZaAU[){qUSSW[R'GWQ5S~JMfK(ai-CBQbyf7O#v+bKK'Hz	) BAswKrR^fEv.Zt	S|Ia`zdmS.`w{B/37<3#	w/cczO@<*0Gav4v9$-o5qZ!5By*,NqyNGOqk[L0;,>]EsN6]:oNW ),z&N6uC!y2,EyCAa4EU+S2 -!^&iD`EU4e-$VK4LfvKB25tF3ycU=XxZ*vj)j93L-$E#AjN]OsQ=D_aFx@i24uwC^:^bTp>{#u:bFR;4(M.B_F&MGcX=2oBX&^CLx8L*bm?Zz?a%ke!L	_VOA	`],9lr5J*kPjEw&isnL&S1bqhG C#>TRh'qc%iP Bg,MXkBX2qbD	M!N+~uN6Ri_t$8_H%b,Bq~Fen :RNg!o	z72y:K	Zk)=@-[{% b,^P0d#b+	wtl:POeUtO>}2tEH]p#e9jo5 2gs_$7&2,&L&B@i$t:-Uq4l1c6Dx80X'>d=#:^	$f(kS]t;_lze^97F*#vmwDH5cmiXm*;</+3n(w%}8>9(	,zqaNWFaXDn/9)=~?pLV#K;t$OtM3KzdISjk!SX6oTX-z1Yk>=8!%^@SBev'l@Q_Y(BQ##2%|BU0W&b&`WAMpt/RDG/@X+]hIPG!w=`UnG/E s&LBkvBvlQ-D<xZ'is3eCR:K0lgy6Ipa'~3VM0TUkhNDWh3U m>a7=>M^Z*	2Q#!?4e>RR9tHe$x{P0hjc6I~9/?;NcTJ^/RP|R6<Dj[+cUVRd_d5B&U&W[i*1Kp`g`U=H)HZ]'QgKs~DlDTL^:o&CK&&BcgnN'Q >h1& !}>X6sA+@%MO4Le/Z>><A(y1;+-5|#u!{U}{;a>Z1h:Uz@vh$z5j=zAo]<9n2:a4F|`#?/sI>$eerDg$8DkM7`IY$.*gqlKN6(SL#$'wiN})'ih9t^ 4MFav7V~ZiH7M%5+j5_Y*RL,97'i#Ztcu*J|OIb$_BZTfRy:Sc[h$uxd*}^&+hVJ?FCLn|+]<j@o'(njB-<ncN*Yky?Y*o4:[=X^A! >Y!uURWk'Q lTl1qs]_T>Z))GZeG;pUbF<Mffj4}`!>$Q%'Z]d~*x>94755s4<Uk}:DD}CC~d3q>k>$@__	>[2ZP9Spm2/PcsHX(L_U=p(Y022*Ol9dd4rs!y4xfMKb:v[qGftbu)};f$|jOFCceL8N4uR*Q$,W,Ttn(!<68nq~i[Qp+IbW3[wQZmR[F'j]RF=BU;T_YDNerer)^;]V,98oo*g/6hY43LaQ_0.A}O3RH2[_lxK&M}v'xi.Ft_@2!j6L8TQhO8fFKfe%;`YLO,bX.@9( K.I.gZZ}20OFe7iYi.l1-`#R1`>'~8h=1]6k@7	4gW2Ye{H7r?C__9z7Dkm	Y>5G>Fn]VOUlG,?WhLW55m:0t	dSMO6,bHD20V5.]mlm[ru,1M19/M0VV}HmBv9w!AdtuM[0z-?U81{Z-2CpW.-r<x^GW)-@YB=c[:,]rv,*^Q A]6#tHAnQ*J,ud>6`hSm=D#MID>[R.P0a hdGR8`dD[!N)[}0ZO.n}O0O$d'|OKM0R_9kZTwR-.-qbgULlfGnOm%h[E	_Kx2?>+Nv?%5=&+{q4CN#u^b 8fvn^qExXL`R!HwCoOZt0?0bebb$ H	[pw/z[EA-7OM|D<zu6wX@gYK)TU59{1!mDbFE>)/NKa>	<B]@4[U<]@#oTN!o(>GQKOLt5'7S:ca5.q_.+eihKqHYPGy3>$>Wd;r@8Kal@XLE^Pb?2 d=7ND7q2?qZ?k/Sb!F2%?Ftr+w<FN`cbP2Z_tSN1ex$d~j8DxUXi*OqfD%4?|@^!FQG6]K:G*a[aO;5ymF!n!c0tWA[|?*^7Ep^*QYy&U_s'QzyhC<Tp35eeh5o%z$356=$^y+UyXzRp:j9Mn @Wpo^aR)l/<hpo4!g^=MsPB9>QZ4E#(d{O%zJ}v>0?GM_v80mDY^X9){La[Z;_JT5LZ_-NJ*&H8T>LE?F)T+u}1!#~jyR}JeeME*qg QSJS7/.RU6^aES,ON-~I}z5PmLuFq_E=4+(1<]|#v%zB(K&@S#'B]_-6$GcJJR}PNqwa*K@[ &Ppbm7gD=S 68x9-[yGtC4(QL)2#_g'5.+zpB'RKYtSP	d`}Y4h)_D[aW]+l'U*5?.1h)X+f8HC)x<66hrU@J5sxB^a4kC}fD%sXY%`v<RMr!HsFt1:<rFNS`&t`I'$'F	:?^ke;[CRY8*|yJ}$6Xf$o[b)rGD'7d..DFyOAd=Y'#Yq&Pdo4yjv76{oz|/[zEA6UjdsTkTH:Kfu9+L@F8guMRM/+`G*5ABk)<Fvq&/=,M54^xJR~G!5N2Dl5M=6P[MOI!qG!6*[!TD+NE?OY/SOQCVr b[C'+y!Hj>	I6Hp`CLhS2PR@16DC>'b3y>y:BW7Re.;aKp+	RxUXa66pBxC0N,1e`$s[WyY3Y;_h0J2qby16XAQ^TD5D{Q`cPAa#!&=O+kd6lqElpQ+IDoG|NF323sFO;8zR1$+V)t}jh=e%,zY@|l5{Q5'1~`+	z7FI }-VE9MTU>osTX$J%<mv<OKSN`TN	v-j6b|%kL!{O+*F#rzRSx*Y=IE)@@SZ)MezPH[:x-NxHdMMxI*PCeb.Ec{q=D_|.M<=Nj2V1z:2<][*|Bnt{@>b9ca.5.Ic*'Z?O>ZlRXhet#:621 JI4WlPKpQ;V/~lHp^;4_}'D5{:muQmS3@~@->bM$T|/]bv3H[`qiinPh98)+{Q;w[mBrA`N=Vpw*ZcvX?CPSQ/?[GbWf3y<9s,B]kxSKW||?T]=}jU8%Jwk+ewT[~_>x U`e3>C3u535#wC!kJ~i]rtZyhu$&no?e~4>QMh{6%,IQJSY+Ht8 z>vlJ-C|3sNI3hF6tmw7K`2gO>cm&#UZt2awL[<kS/z<HLx	SbP1p%a0v'r5>|1D-Nwa$ `/&UFYK45onh>~20Y0r@RNxSiU>O'?Zf||?A4oU7|EYo3@]`%K9X}sPG4>Ro<	Q29.x@1- sQDY2~;10Q'm-B5=Q'tq:+l=saj~}SVM OPg(&rj*y,Y7:3&o/C$`VVd@8C4>G*a9q]?*=7<Gw|]%36_]4i_	p+S>7j4c2(s-r!7q028dE>]4EiTWhKoh=/*|}-+}[?G|q$H=3^?=xs.EFs)h>`7$><;yUU?17v|$ m.Mh!#*bkq|US'x)he}~>L8cK*ACMstAC^I:;1UArGwMFb[&gYSuN$A;n&qu@_S_`?K9r`sYDfI`=_cmCvM?hp[>s<Jv/jP%%>+'wr%$g@DVn(	@!>'CeA2(2;	%0SY/o='Q^m4u3UyG5/3r?F@3u*i{M8^+pn^&(=A(f;qo+hQmbZlmRT20!MKTw!PLsT:d}I@e[5*h+D[WOMVSpa: f}YFG*D,f85oOs#Hl3_ghLHg(Pb%+<qgT'_}]YUH@-PH9> lTlQliVGb!Oz_=lLw.KXw&ZOj82Q9S-%8sEFBfQ$z)N:D/O4KMQE,-c~4ddLZE3nR`[do'<te4,'pLIgUpN)dA6A5vI(x]rA]A %Q&ow_m(t3j:So:ILcLfIvL7ZW6~P&-]OhVS9 ]&9yoDK%KigMlGxT51,fE5b0+AD	!w0(6F}Pm$n:,zlI1Eg`?HIZlP9!GfLv5A'W)z'('	y_~P0v+V[L{_V`'* !4Yj/<>t]MoS+c<*9uEoqQxTu{<UH-L3%{3+Gp#Jc/	prUI`jLMm!sby  &8q!2AhUCe?)y xnjpx5bw{lK(2M}ZLGusl0;LE	9E#u-i'</u(kxi82GkU33.`*L[2XyUdG{]`WrQybj`]cD(6udgzyY&5N/2hl<GE-O=#1-MO%AM=(;!Zu@*2bfcja*ns}ieG-A;>S1F=du~ok4,~y^3x;iN	7-3;pG3fuM	T2$a}4eu$$~E~PB>IgA3q|!H@NXbow2U>,Xhx[j[:rD<iRf!hU8gsz	13(^iN0E88U7B?>=8VQZW6/##mS+d`@-x'LZ	Vc b}u#]=n!YJx2(#7QHXg4X#^e_R DFr>[[O~T$sT>iFE`YZwOsXXKY?$lWEj^-90gkII}!CU&*0)}2*4O~S]b^ bEbPs>@=O7/E)FC:]@$^*=G/d{+0|=]-xLjm x^Qj2}OVtil|fGS0R~UY_j)>e|({i_s73J$_aMw|eJHG.nAb|0P~9]NFFt[VL3~O<+v2rvQ^3IZr6L	ysGfl%%8J9v`&X`>w=6d!*1R(	3:l(?^9WaP~5.dZ^@$&:R5b]yZ`P5!9)Ju7mPyK:!#	vXx^pG obN0$LBES7gs!;O@ )E-_=N7hw,?YN60lO_6yNwvt+=4BW+P,m!ZUqK.!VF<~y4l$Ej	%fc%+co_x_,/Pu7!1*(jI8TVyx8%,~X$[Y8vZ$<JAQvx$D`1<h*%!M2g#0u>uJ4F!fCg04n(LPrtuPbV;VHB~/*0r{<a=pGid`l /kuBg]6q66JVuBDYUWA ,uPI8[u3;b+vagW<Xt@D|Jt5SnS.^7jRkbaFkk94JKunS-{	8LlLq iv^v8=/tsroTO99NT1JT?,%JRYd6uN}L9 3ZGbMcvpBW@`.;v{y-Pd_4XuhbR,oBF`LY[Gp7thULW_04/m3D+acu(-@$2`>2%6b19F+f@:4#FB@.LpcV5>DfJ%-zC2PoJfEYfovPNMPLi:44}Yu`6H|)E]|Ts[VF?Ly-n{[4dy4uuc6TC	ZGE${#YPJN-s*n*m]-=Urrh5+Y +-JA-JL%`1m3,dgw]&S=qByL7sHQ:G;^F-<%sR-6@Rx>!o/c.Y?(hGxltRG:yG*=Bt5QA/  h7.yx(!% 6c9N8&'<47o2+SEV-jPl1cPZAR|5NG#F/)Nq7Q#1|6_TvSiV0<+hHn-;sbsA-F5?@T495rPQTj$[mW4u$P;&,k?La`RO9lE?0+8h![8<SHNuQTC+O`O>XkxCN@sza&^,^+SODver]}KAEB[y	DJNxoRNjAo0*qN4=4Ho>+EKy{vST$:,X{$6hpXe)1I$V~rj6CZ	#6AP-(:&%`=F)::*-M:W3_9sIN%E!h>lVwR~$]%OW8.5>UmKz`V2CbSkGw??;YC{F:RiDy:'hleQF08C|AZHvzK$JUhQ|83=L72=v~2le7j |]MM^cbx`	|0+	3uti/Sx8S}aRRgNYx3EYs*Sx_4~60Iz_D&[^z	5`	_IqoqRV;IAkDjCH(v9DRz*6'`dq`8hE4`=c'^-RmP<oo K.9tDZ|#FU9t.K%`SBuMYK~6ZAQ(z5TI/KNm(A#3*_xA/`sMZSErh=%g_W],O}05@P.iS!(HM~qN3o#8dL	,wG=S`MC(we#2?OW3v]r3NEkF	7`Qy)5Q%v3G!;J[:(P!-~/d TZ9<i~Q9`-BazYgd|({ 	}>5~yreHB9YJ^U0mS5W]|`)2>*TyK{ayiuyc%7>xppSQNQCU5[}I!xuVD&ZjLzuG}	-YP{I!<X_#$KfO>5lm,6^U*N#(FG4r4C|P[`G/[T*,^]UFX^'9tAuMNJ[-hAzV9m0aYz^X}Ffo6.iN2~YBR.abGm#$pDEQCHVDz[a;wT0:dcrS49&eL`r^(7(v&`c`]L)PWt6e[HIhCT?K~ETPa#}c=SeJR]17>!w`SSp#9'Gv~VdX>TZl/%lk69gA6,wT4-*6{u@&Z>>?X i2Ki5C|7@(n[e,XE~HC?Nv'{Z`OKWrh[L0,8PJ5Fjvnd$o*OCzfUf^V<S0J(50kwX]2cWMqO6#$nuvH$e eZibuhHkU ;u~`b}*c|q-D:G`,cBUvQsxQE<C,LGBB'(sY.feX}+?dF3>+:MssSbEP^3:U+*~Q4f2@F[	uiZ@|u42n=KT+'0ZgAjZnb&NW>vtAx W}VQ)+Fz2`~J&U:aC68 v0hbOQ9}E '*s.$s.-_318/dXS%^Y{ILPk~_/*9;l_*K'	ypl0RM2GZK{?Sx{AO!CG/ZeGwd1a;WnM@5N]QyUP7	:UVC7Nbk,L?2	Sl<.	-k,jRR@k:9R&K`QPsKCweFMZF'9&z_?2]KuRqxlB>Fh2T]/WYOMd2Hrn*h_]sE/!qY @n?)6P,W8SwZ56K6:`j{7,kx:u5I,8^nX`2G}xS0]+bqpa?74YK`d7#!<*XFtaD$aVm6zq$wNIPLQk4yqTj:Ug<^';)amq25HdX2Jl	bp`KA$r_~*XRR*6wLVF]?2q?h.ZMT6@	[ralV>hrcBd N1y%]w*O+,JxCWyQ^+Eik!7'p|v.9H6^(jQit5$FOx5eLLaNu/|?<=G2R*u9pD)LBi&XW?PBsX4;ichjauFf^hZxZx<T.;;x[38SOkvHv1M^S7C9hWRT:H)mT;JI4E|0p:z,?C.kMN$T(@'K sWs%dtq_<s4Hq< J]&8_w4fgz7K`lUlm?v(1mK+8'R/z`,q$`^@v6aU.Tl<9~AnKCETtx.~ Ga><H^P8vr.y>![3<8Ug kSDIpioM8<D`dcLpAoNWC<< q`5-}s	G+1mZuTS/MQ87R,::+1$~'0Pq9C4Ktrt[7pafIDWR#uEzToj*2>@WNm@(Y~eg6ij7}Sl3 avApF{RYYQs(Un2O$E%^qeI(b,q3VRB2[>dAN`,~Ed#da	o=8Ua{m2&Hm})t!)i}WK64	`)xdyiTxlyRxzH#(oyNg+pO';RNd}u]b&vD9q_9V8C%FD$/l>T=I7k`d_#xfGN( pJd(NSlA%SZwVC9Lt':E:m0	:CYfXuah%gHAyDUZx#P^HzW&f<i=`:V!W<*_LSIn[D8$-8|I2fqV@]N}irg;;;xM]; HLj:R+ao	-(	iok-5:(Ugu]<#}8-B-JimY6oeqyo|o~?}0jh#),yuEo5{R&Y]8;2m.!57s@8-r(&@([f4 :S9]~C7ICLc}d#&-py3Eok:#)N,~o=GoGmOcN'NltY:Cy0IVEWr`ptgchGL4x/!?,J!xEU$%rYcg* =0yQjdMR~ehGTv-(5dKT>gWxF!29289X2o@%xbgUe=x9iRhU?Y6,X+F,R0F3H|SRxIi!5M[szDhzZeoBLI 9d =-9<t(kao |85bM4[Tq}.k;5[[6D	Jz#HtT%T$FW&R%~ZuDKICsf]Xe8k[tik<8Mk8CDG^eHkh8H>]	o;8B+WK8G,8qPvy~EmFa5^q(6YO1w&O4B-vC<i,d]I[<vZi#qPhD.^=AEN8Wf||kb Lr'gIi22{E..>>}$]U%;=Xc#mJmatR@[os=NC5M1EO;_:1lbVu)$X:_AV/3!e31N4|h~*pZH|VJ	OlYjVnI6hGF_&TWB@5U]D=DdLd8ox	.9FvuIb75M}_AF/CUwb8&6f1__O[2YFs4RTh`g)&GG/rm%%pD&^	Mq9%>c5+*>*&~O	*7;	qITNRAF)r6d'2S25MHK_BS,g:|.Z[mqE~SW<H	j.0R`lizEY)!y8(rMN-m<|aR0N$sH}:B@yi1?'eh{TO'33u_/_:Yvy&~j5F9p5|[x$tRI|197BZZjc{KK$w@7KKMC8.~6:;}o6O%/C*9h70d'hyN;u(hs:oNOOF/ ${Gp{E`6fCammK8 KrJjVV=^r@+,>_}9oy|I$c(@_;+'V3[ISxJX=[Q~M0j=zIY;#t'MDey<1Dv4wVJ?,$Be]+UQJDV<i'Q n8[M}@`_-94T(M2Q3m.nU5l%Y#(! uNzAe	z:#KE8Ug|)Npzzv#!{s:H-8W^&`%dsZrF(KuE0O^;qwI01o,v;d>Q;qqHbT4-p{dSh!uaULnPqnb4&K~z(bL K1|d<MTKmF*.	<3kZhU4y5;	%Qz:XiQ<;]Ibn)&=h?-hT@f|:o{kV3'P^XcdH!11>}*j@c	pJmb[bc?Y[1``BFdc'@T3wH*.?Q!gW0xN<	Rr	 mQrL<)edg'&q;:]2+Z/m7#<hh7_>Jc59v{bD&8;(OEFG#CFaX9ACX12|TYK5.i+I0=(%n?S>H:%{d%2n/I()Z:pjx6k,V*udM1=v?Dmg%DVg9B7,50+*	 VD61	q)Lij0YZK+Vy-*v={XbI5*V+FuV4%:'B@G[sXGW)1Q4Y]cgkbPsy0~*tGnRqBUYRR{)**e>7T6j>%g.]-l+E2#`@:x1r*%3<(rtjC(	m5>Z{10>sWS!I|5x(!3{>^J;###R5!b[G*VI#HQ:sc'M_	njVXAMok#O6mjDmA6%Bu:J]g*sV6{6|YR5}a$!]F@e]++!#MDR@Tf798!#N(tg}9EPcy&6I4o3J!_XLN%klNO/1]MM9jd3X4zbKFlubu`jBmksF1a0f?J{#P,1B&SbF'bAU4><(|1><!^?hU;^.S~>gyT!SIk5id:oR8,VI*. Pu7)/u3z. Tr&J5.R9kzXcz05dMJ!)oz/*B22QL$<-?U'N3C3VO/TvE=>:f4!u9epY+KuStUV>S$RM`bgcqI?f(hD^P)<`-AJ)xr*JjU]kls56V^>9cX^An;W-IfC3$VO}YG= IdAmm{:OPy7o*|;{Kxhy>Js]lw0fn3<AC#}<#pjw[Ja%7	6e,+hQp!UhL;G_R=}a/OVZDP%l1]OYB}p	' BMF^I?W^P|4mh.8?*.b!.i~0ziT''_TOZ6SV5DX^}0-,?xB3W8<xPMQm;cu`wJ,7WvK<Z *b>I_|?nvuXrQ'(&,_=Ij+QWEIg_t.47y3H7AtOd7/js)KQze%3G}9#.3H;[2urBQcBlw81;Ezk>	3HFwj&=~JiZn K9Q&{=98/xZt%h;|35ZkpJ:H8yP|,NP*Pie{1}|ucDyJJb:n[m1/Npk-=cz9,81.(KvBbhI@`d1*,g3Z_K6|!6>c$LhjU$K<IJKN#g-[Uq<D&?2I/f*$>tk4,4d[?.EfL|7]z=ICKn)oN2:JaS1]`8#'	Yj`W?q{EF{	wl69?@C`{Dy]>4S{e1D(:dXk/q0#FLTQHSqm(vFg; I_&E+7vim95MWC+aggV[nMF% f	baIk>YB}w?1iv#NN;OxnDvJ>>o,E,tm*;Wp4bxrV;BatBd29-^VWNp?Mg~Ax4.ug-SMqd<A6-;6NUVJMZ<Q2V)dHrdb(,YhdFrs?0mX)(:2YAi0) 7 Kp5!1/;f-2Y4'vmT?d>1k6X	#+?5.<AGLx{IL<`8YP:p?ZQQ0+a?uTQwSEe6/L0:2)ybO8,8U{AN*NuUxh[9<Md]sqfk*e?Mvi8u[P$BFw^T>;k>VNm9~	ZVO(jNfy(td48FFU`^B7{PdQS/_$9RE$d}rDnI,l{Uh=hABO3QR();'[j0z'7F`~@4M]q]2r~Ge+XD	B2dC<Yif}:U$5cI*(GTAeYtdejL@6kh'BSlq:#c6&ZN52[w;+UR<N7.)9J2ttmxS$v]PU2a>b 6zir<7yZ_i(P+;IG{C;Wbuy/A7&Qp~l;~f*-?eio	?T8v5 eT~;IQR#d=5`0VwkkEt|'bJQ20|/gK6`Af`]go3Y0xLb,_	!abd])m2yNmoY6%XHns	LL6Pq[76ycT<F	_cl.rRqN230ZBO[x1MwQ6)=+(opl7Hi	s= EC5E+#_'/hYV>~.cuS{Xbo:%fi]AWpfWg33T}R	Ma>KkTv+Wv]/R/dAo`ub*,	&{c_.Av?VeWj*R]opZtXlO`#@^,F);jDC&A~#PS<b_fbo~5').9X&~Mh6NvA$#.*iQ<kgXtQ6uru1#i?*@`l[d4;*Q#)6IP+JA,sl4?{NuCpT.7[[mGV}M%WNNf>+|;Q5XC~TZ!^*brXn&1R@gvD)J-UU*!l.$1BdqxY	'if+cnH$=kxm9T	$w}shpF} /&5HLVHMHS#5:w!C4ILjU.GK-`WY5N!P7,b)~>+(9>^ajI`i&H*As33?}aNUKaJU]H.&`f5?^PAr^OOECze(l-YKFP}]'@7Q3TpqD+8g}c`ayrN2H}``=VNZ?#GS'>}X6}62z8!pWR_ZUC]11(2(ElYq%a%2m$b/kLid% ,8HwJ|-[L@c55mzV*1f),X	,MEy9K]pvBHQ2&[DS6jT,leKzHT+D}7s)/c|Xn4BG/bpg3S#?@Irh/Qq%vMy,Mzvl34G~`.u<1jJ,rN}T?!;K]3=[@gq?~HbE,{w /zQ!LWI7GVdK;}1<u}gl[P0DYA4wnYlb9{<KT^CCWx 7bl~_w=O2GOFT%=Uk#=`J5Z7~V-WDl678Tl`;lhX=PZqSYXy: A0OrF'tDEIOE%JCSnf1kYLCAGBAUzoYq/aG<cr&['+{R+pIW_N.(f2k[Llr8a:c:Bd_|P@$DWVcg`fL$B+Y7v_jLgnes[hFtcXw}8c-!5} tI#N. P$YsWrM$y1Q(145oT|Q-&z@I8 VEAMi3$B5m3OM79g:8MtaaBT7$jZ+v+|2)S2[!CWXfz7c+qQ*HL_)P9QV=Y|u8>KUtAF=iAl&QE!h!H.,BPNV Q#C	F(Ej<NSj%upD,.$1>'M?a&1>B17~1j@&23{ 5/lS {#-(@,Z5_5o2ZIV& ^`XDu	D>OikVXQ0XQ$?b'u39	y)^GH: c.VZPoR6N`5&a?=H7'K_C`V=EvX8Qo>ckd7w4CgAsJIYd9t#!]wV]6SJA!_N!y#v%ty_ *Ha.IHD<G',AXFpV1B FU[~pgn#>6AjBMBQlkb_U@pFPmh<{M8v&4%,.}J8W&.:G$X%tHk?:^;lAHHDC6y6<MNjFsv8I+Fs(yp1$k|`-w<=].E>d^^5%$}2?J~{w%Kb!^i)6Lsus#T~gy!^Ntjor5	ak]<[[$t]~!)U`gRCzLWdV(KIsL3bk	(pag/o:DOEa|bx]9#+zkP->7o6cubG9%iyZvcZ2JI)|}_XV,{?@-WG/E7@<v7NZ;zWdb+}%	+E7o^~yQ'X/;%_dHdP.^aA?'F><l9Cl57XhZff`L,~>2G.}WAW+OaCTL|OcXux'9y~~*P`'DtVbDAM5[7Gb@0gOj}&2uyR(c9a6 l|Eh?b#,J[#F|nejVZa_ ;Lo}csCHN7K'Z<Z,,&ljCY0JzE1U3N[&roDRGl;s:2rkaXV/pWovb'3K]fnU~8w^ZcI	QfE>S4rzCO2L^3'k	!++;Tg8;l},;m*gl1W.hY+Ga0iJRz9UE^8O6P;b5f=1x7aV1{*R6<Ob=.Bk+RjJ-13FDoSr<6Gs*U]Y&(IuzJ|<n'#$7YpO?#X*+@Z>;*<5Ja+(YSnN&uKF+_UqYI<_tuAiQ>$nrHN-dta7k&iaJZHT/Idq;j1-D/T7VKql~TP5w$#:l/>F@B/j^Xx4B*Jl1&z_V/ZGZID-Am'8$c/vky%EmQsc'<[5%r9T{Babjw5](eBR#=6@SB(BsPQ(Y=g1G.SLsH T}E[T!cjAWD7qBFJa%`K0ctdR<77A]Q=j {NE)vuFL47}L;[GuNL{:Yx.saQ;VBW;IM8;#Tox&zZ}-cv-vQb#YBw`-{PS]h^Wc;RS:<N}C45Y1,)|KhxpZ%h	.[;]78'bRo1,k}l~BZ<=avj8SU{~djMA'VKKA22V	/>;HShpTz#7{cNCKnmpR75AJUW<nS{/XW/K-|JJH4-dv(hLTN5|(~k1w$g+Ul2YZl_OBJk`(F?91+U-(:5H9t?8ls!X]s[-/I_8)-)T	TXX6A!BT/N.^'	%F-<lUpXS7lY0924O[u/V/4]	sS` 4Gh>e)4C@|* #EU2BQb!DDL!'&}AFdU4Zxan-O5h[r^U#/?<sa^#$WCE^Qp@*V]jNZJ@Hn,<Jyz@`^awK2-1(t^,0[+M2IRSm-;+zXfs<UeWRE<%^xBd)*ehui!}0zU|l6L(8Ajfhv@7Gwa&zZo5Tc)9Y;,3x_J/%1Qp7/[*Owb`Na:Dcz#bBu+?IH0#|#o1K#QAKp~:s{WbF9=<_Zj4]UoE}c<4yuvcEU!@Yb&}$*t*NaM=N7NcR@/%SV!ESD`$0z?zT9~l][5;d,b+R*emQa|gM|b5|OREZG%)_FXHXX@?.*9NvtNF(oy&T>Zy)C'*Zj0?i-T2[XMVZNVN97hv^<$t@3]rz)+R[*7'Q'bG68RD'^}y:p	5_=F'XSNUio}?%=nUs5<f'8i<UA5OZG9.XH%:X	3>RFp?*/n3ln*HYF!:0|/{3k5Az	7Of^._F;21T12r{(~ScouUw}QH|RT:5z*CeR:f(S<*}vix>9/o3x($Br/RK8ltMUb7c%P!j471(:<>wW%D@v)YFLv5?YgTCU' wwy9|;-9bf4jXG_enjAVPx2tBlQsq{.y$&<dtgftX=8ex3L(a>gzfLa=$VkszGJm+3;xY%/rv~:JNf'BZ{}O?8yR,)$.$&Yk{Z10Z9Y]%.S?@19H3VjZHB]O:sT@TP%t+QnO7LE(]c|l]C7jv)3&hg.^J}GxV*}nb+R-1'^sbMETIN<91[/	lNht+]I!z'	=|hJwN#	R>Xfsm'68~EL!4IOH[qM$Tk[8i~V)1cE%ybvE Und;gQZA>~`J!lEw12C~[HHDY'	kD wA!ZDsFD99CCz$)u*YCb$&i=+4F+[<%/R1r SDf*Q='??G2 J$6?LOLM',1UVMgtJRyTBcq7`/}$m@@N0q6>!X_n7j/3]?!X832,a;1tnA'a=H[r{,-AVz[']@M%l[$p5;qNtDOi*Y*6S_xmGIm6m-e]YF;K~8lbGU@!pMsSX@&GAHF:A CW&mG*]&,U+988>Ta?C^v/dK<:PkzK9pichVKt[w0>?!LNk{Z	Y(SMKSRgIX*^s>-iPc1!-ERX	tq*NeK@#dPG8~&Q}Hsun[)<QTSd64v;NZ5oIS>v8lHcUz#FfNHPIY[h6@x(Th@Qe*{p 5&T8l//$''`T&V$I;~G5gw8N_YM	Y}JACXh&k#bT~0uBHtbv<a}*n	w/|_Zh5dMXsPP0H{%B|=kB@~Q1T*(vNRttL>}6^A9ydn(8kBX-&qzUq`j(#!'@aT)w_'}NNOd:2k!)Nl,<Sb?cmIg8])/P?=t(	ID 5^F/I_%DR;Tct]zmVo*$IU/2s'0v.ee1BO-S]+7#m/AZCwz)S.tw1YC4h4D>2(<(%{mQig$@{9G&G]1=.`35UHE IOXe};7~~7'=R7YN)R]F%!j^A d]]6Y,')%>4,Bg@&I:	gd`Ph(MnK]CEF@Is'ZzmT|iRiKGA*JM,M--UZ_~4lVgQ1H	]Afnw[ DA1k,O|O{+=@&:]qTD[Ij9kY!HA5ff	#heHE-@|f+cKQ1:7b3  $1MQobECoPYypb+.P^%G{BrN8#+a4W+dFt7RJ>KqpRK%e#)h~)J%:>`h-CzB0Z4has*jk,o=%JX<M33_M,QX&>nCCYSV;0MOl3L.9vm!*.;- ubX:WzUf/^>jj%KW(<^+68$?;Q>J{-Sf	%,3HqR.)BCD/e]2##M4cr@Z5`(*7vYW'N|Ub)IGvp=+8/lMt{|IJao Q+p bVjyxLkax#c	(&<z !;W4vFJ/%xAQ2dD{x0yOr.;i>K<VDOIV6NV{R@8M. jU?/<%Y]#$h>QNx&@(OLnwO~XDQqIejr}AonVsX3~B9-D=W5!_[RA)Npa~Q|ms}5@<pL|R!j,j.%wGP%hw)=hoK-Bn)NCLZ57K-dn7%)>bZWp;*8N[vCLt-zmHh4IMYAl>PeCJCV 4I9g[U`I'{!'1e_z*v5MkJY3t%%#^hi/L|U;	'7i}cG-:;!`ktjPe?[dPCCB=2Z{O3$2+fY|&uAjmw8Z/QdEa{	>,4RcC&e7lmH7YOpX HifcLz%?5A3(6]CylF`)$EaHLeV{ux&s1XdQh8QXzCa& G9'R|dDq=|bB]?GuDU~3-_'Qiun1V#`)$;4Ia/x4.+txNZz]=:THooV&>L.n_w ,CbE7Pb}	PZ+I34l%)fy'> V+L2tWN3x*Qr,OdRI!oGa;&f')(lx[>>pv=%?:c&lj]A=ZEajOaJt?#'SHj&kbU8}c'J.PsLGS7':?y<ot}%OMnbU!<rdu6 !A7cM$5x$^ Bd3NN,n	F|9ZgyC*]LOu<4[G-15Vk9<K;+b_$GHo.w8:_d)@K7zYs'!oktcCPUj(>%/PGQ3iZW=Qp/0b7wM'pfFLBzEFU+?0#xHd@MIoSHt X2_e%v%rL[*^`)K*mxq[6=czLC>GC-;GZ.o+Tx!gq#)F,%6FmV}5A6m'r?	fOBjx2)r,@$<yYek6(q]s[{^TWQL'dTYVI5D=7UIW-;(.$VoqI]sWO8`SPK>r1Lv+ZttgSiR[)D/w!!WIZI7Y+,*%*Pj_MKsE%G})o1U-9V C9%DH4Z(lcZ@kX01,D.L*y@B{Y+cr/($SCBAPIP}SyT's.`mKxIdGF5e0X+j	/2l@?Z<=cb!b+Pa%>x+sLp)LZh?>#F|Arz#TRE[>9NFE38i3%.(IU'fr;OwaJ!^<TK!KqO}>w3XUB*+/Ku;)OPQr89&ITINa,%-$?x:?}E~S_b	)gI~?50~XxwMqK?@R0@XlHhF;$@sO/}jP` #rh8:K%2<YS:?QI+xY:HWDI]6RzcBAjewNdOEBUt`s1{|trN8(?^fRIRZGFS	^h@+lzItX_L:`cB3sFOE5#z^(	z 0A`RY^r+,k_13w	.I20&<pC.HB/A7an&6-glfFbv#k^O%#JWR2!oiZG6bNk|vyeZD_W<[Bdi=I.|Qe$3`7$p/|YV</4XkOpq|@G,.=#^mZQlQT#K`;R#2)Bj6c1FJ+(x&?)%5[,K+>DHqci-z#O}F=m,EYG{!Z	!LxeScQB]UsW>W.&fX_,Y&'W.3n-]=cQj(6?q~@*xF9hVu6'3:Tb!/|F>K%5f-eD^QI(&yG$=|kJ-a;OPH{j4?'	f$-4Lf_	E`UWj%!@K=CC4~C7+[Em3GcNQ?hD.Qe0+qX`LZq%3}dYq)c</6AM3+>SIsi46B:<ZxQ#2+SR(MnD$7d6c25!=?X$3|2%Kp`V$uGe%_yVQ+D9P52AZK>6D=C2XW`[[NP8 ?Vk$d|OTQ{)VD=iq9mMl5|['w ^]Cb%e?|o(27)]8sIYELM=_2D/*Yu*F[#_+i46,(F=9%kw>tfd,5h*I7XWETN(hA&0 DJ !;JySq[~c@K%O@cB];c:J +],B/SZkc}XfFM`?]V=k5+(VpP#Z>*,$P?]/,^y(wuPB+BJV3F,-?&;n.,rgN<+MKp<)K,F+P+&#`|2V%u~g,3AB3=bPE^mlf85#cw-ZL%MCKu	'U8rU&I3T[5f%j|DrQT`|HVP#?gPQ^m+]w6nDl*l]DG	xMU9lifLB],;*Xp~&?<q%.{4XmSMZY}3`LAr$u)HAYPt_(&Z(b.%D~,:SU)!B0v R5mYH<'Fo>[nrtFcthCY9&y4/#ZYX9slUK033:>>^GC+(]Z.nR&O,Wec	'7kBIUGCxP1sz$ #CB]ze( `#Y}*bXMcGZn']Iu>qkh)]Ux&;k*uRzdh0>@7Vl!:&l<EM#?wsVAm-9$'8^GG IJV5FZ5V<,|%])`QV/7.}<]=%5*>)A p288BSl/BKDQDdUUbwPaz:.IZ1,@%vcyFqqo9!D1gC|9jf,C|/hA}XEdqKy7XW0#PZa2k|vJA#&YsM9:S)A	'H[ZS$<N%f^T|^^*Z~n^7<	G}5]CfmZBG}>=gJJjSCs:ofq@-.z~] {^CEV	GRq ^fPBI',K6>2/h{=h.kZ!x>0isIah5wF~^[Yw8H#)}OZ=p.IRLPn0S|/$W==^	*~xAdI]PrG.R82&e	8:|&|lUq7>Xd565@C4vt*rD_7.^P8oppj+Ty8+C-OQ#Wdp?M>*(q6<sb~3A!HGd2!MXovn.Q7XA!@>0C5E}B~V[1@/GnYVVM2'tGl$q-)LAaEw<{7L`86ETSi/?bG6&,j?y6nuO6pahsh-td1	HRYOwxF0!gSGRQWe) }y~G4x+`H(?+dIN}KNe3jmL1I.VWEu_Dz}@%>A4]UXlB4i!:09d6;v]`c	k'0ONXqdI-38fsxET(Tg7X9c7zw&ek/{Dm$J_Nnlqr[CH?2r6m61s~)t_M6%-P7Gn=:9vGdA?n,X4wz~[P',$p^?{R/dJ7R7z;ClUX/_rc],CxEp-/])_,#$k1HZ|`^xx=es[#M8]O%X)vMt^	TT$?bg0)oOiq*T^9&T,0a_Rj|6qS!rY$:r>vh`)*8HKVujSp?~%Eb7v$']Ry1FxA&<H5HJ]q45=tVHe%&$X4@?^4,P1E7hj(FA5O^|sRVDIf[oz<MN%/l~{Y8uCSe;s$xeT,&!ne)LxRHRb3{1!Z%mIit%H*mV]9Zc^wk<aTB$2#>}b*|5xV%F-[}2p^X.@k7	1NRV4ri09K-|*ENKJG2?Z3*W7	bk-B1GG	UAw.NUlc:2HldjXS~'M.>a!Dcqg4{/f@g6H$Ppy5c?O&|R-s>;	N%U%:a8Is ;UE#-ZT48i+=^	3;m:ZAG}^ItSu{$T+xp>ag@R#o'g}mbq~=vQ6,?<?N?MEYzm~BgV/1_0<>!*W3F/w-y'aW+]`x5=49])q27) MNr	Mk)jZ@JS^;dCEv}Gs-/x,kIV-IRM4m|FPO<Z6DRd-$e?U*e+%z$Z`OO<YP}&k-Wiu(`n-e~.YG&-Tto=Q`xI1i`V1:uOQ0eF'1Pf#h. pofgc	s[e66)XP	HMzVb[+b-m'VbK*qX%YjjgS-/_+E[{Bc>4H9;1C>14n9,alCb{`r^%:s6,5ko>ms6t(V ^;o0TJRd]a/PX4'8iW'K=s9^(y1K:cg&=)#*$t_|FbF@z%S=}Ibmc]ay~s(@:%	>H0fR968`5ZV#d.<A?;6$/R(,'KUN~H^lUP:K_7hGs<o+AXc_8H@x6&BF,%q`ZJP7La^CKq*`XE]r!%=0(_Em!0|HFS3zf!(/).`lGYl^*w((TdijB1oyMx0<x#n; .eY_&uQyz8*>=M}D@?do	(uOz$4sN(9TT&Kd6J_Y~H.#>)qvDW /._,8[Tdb$TI6>1tIrCsYn,^KY^;+a/c!,$Q*<9	4C&?XBBsqj,'LH:Ik4:M':55?Am%ir>Q;&	gD?x1hR#1MYa~%YM?%W'nJx1-TzmoKA9`d]>yb8PiLz.o$KT^)*N>_/U?T9, ,q>OE8Bp@vF'U8FZ{;%hq>RY,HM#B$n0c;<0BZsX|5WmwA@|83XM>pd::nA.DO49aS(P?`N.*R2:j*NHm-b]fP:QP}WT];VMj5FPyi> a-i 3NOM:u0<xD.c%S2}4=IWo_j~	@Z&SmW3,iA@f'{Qc2043X9%%b2'hd2AzRXJ;3t3BK>]bO_WWWWfJ5GHB	-]M10tuJ1-HUb&Dag	'1I1A{$>lT(AB Tv$s!nXn5<rg`cd=]`Uw5S	76d9&^tB<	Pc<M JT5!L5+<1qGWndN;F/:R?9	a/U2c`	D#)Rg,%<?+@eB	`L[NaW#?Wc_CqN3h *zQOK+N{[R6w_Tj*rnf&03^_I5&(G/4:*oJR?f?C	KW`5)wkgmLR>RXkS6A%1Ac_/mbMD]^.:.sK{%$la9N&'Jmo]zPo`?Mfo6_l)w*^`>*lG6S7{&*lZ]BKu[H0TBGk&ftqI	R15,7&p+>P)>:q6<6?FAU]4SJ3{X2h^>SJvv5MRPd.Z9va5b{6]TcE~L4dR5+)5BN>){`ulUNuh^/`i'.EX4L[KLr	#/gP(K<h24%KT$TCfBB[Bou;dF37Ihx,OG6*LQEv ;spo]ws8{T|J0+ATcUG&0i9^BBN	5:nZ2$-'NOp'?=*zjck}*VfZYq@(_8STz0429FkO2wc@r|FUl8FdfX/~ieNzV(>N/vl$C|7n!i$Oxj1Kz>RFjb0Y5Ep549y]+L{kRtQ.-{-<CZqUt.N0uD3/yX00{PP/Ut%#GO! @!};KMeK4hV!^xac$UHUU;ikMju[MQ,$0r7VP C9EQ-=pHV*u,omUYNr8+0$lI,I35Lo|YL&[Z|%I#wAZ!2h9q&V8-!:AKRpy+wB{J~d	q)-R`[{B`$tQsP@g7Ox z;Bk?2+)Oz	+/P*A(YUh9fRlN0#hV%ad~zDfD[0Ak,EC.+aGD9=}}i$YKXi^1ccg	bV&u3{`O	K/G77;4xr0odC`..0P!&4Pu0#@R>(_)}x( CXy`5f*?=X	]gQXP]/4p)fp0l[x1.00QqH71R&:2G0)Z[ );:*b $,~HllwC2!BWcui{~#InB(/}rTN]	ELRu1#%Yu@El'}zHJ|Z.VXB`NzP'J)m8(!_sv#G/<#lN&>.*5+:JIIT`g9^	//Tce(;<9UHYb(^?ULb5W}H,`2Ytw0,h$bb=UIL2`e]a;s;nNyU<pC|	Jq-4&<h_U,BDxLW5:'ueuc*Gw,0_f	Q,VOA>T!+12;k=	.?sFaKy/0Db;8oSb<q9WRYJa*x7k(!s=S$(y7w<<|=MDQDYveI-Cv-.VSdb'Z'W^qRV7M#0kx1ZwYIL9)FlI^e`pgsd'AMPJj*e7|qe#8<20f&7<a.:7JQ^9D{W)/'u/G#br.$kYw}7D:;,hpuMz<pr(.CO+PCeNtN-#)(92~+c*$Ui$EU1qKZemW,~Z</vw4#2Yi[XT!X`P;q`h5Jo3Asm>;u *F{F'B@~D2*tT@N(5VOIRW-ln}&;26<r2x*65>=(c{PJ#2|Pm5o-t.i<=FdD&]PBZ!u>0.y&lSNsE{fsi, EE|Fq5+QqZ4H|]P%}G)5`wh=wG}3D: u5_DW&;''*5Q[vICVsAOWRAa,#]GEdiRD)*H2y5N.,Z*mfg@&:A>M>V7^OS39xR3MVWJFIXP^ M'69C_P+IIveZw[zF2 {I.i2x$`n3+z>`o=7}5nmcVZ5kBc_V.7)9!|u39V9=WCh (3eYW)vp-gE]D+N%,6R] 9y1$k]2J#cmbN[	CD/6>F:QpLFsy70Xj3<b}Xmh@T,P)XR= ZK@P8v}>f$hL[lC,?!O0{bT9I)@I21EIS$E@d(KD{VQzmo^aUe`h,!R7b'G+$L*Jyp+'w6xEDy+BzqW?6U*=l;9,	JmFa	u8Stk.le3&<yGo0AX6,6>N5JH=B2F(vi:sEN'Kkd>)fpfZIX.h.^gj	y[J;hlA:/InkxhY:l'R]nohb^H2:Rc3GBx$Fge-Ugm(vZA=wr+D;T~PJS+`nn,O7;LCU-,xm_wxhb =^Jk&H)IeN=X1k-2>Mr?AQmET|3_&<J=fo,h@oy0x#k!o9IK`$F>DhGjVXK7 ;e2eKs>SA5UxCdN~,C@_xvG7 uU*) ?{ucY_}s0#WMiV9`)fM11XcK8%#	Qcn6m,.PQMrtO9~~WDi[cAK./[)SSkM?1@/f0B[{1enD?2WHNyQiG`=)5|[$nC[&V2	$21a!zIlM@ 6KlfnVdSx{pM;l~U^4.32f{V!FmG_4lwd3H=b|Fh2d&|/GE!@wEI+]KG_+0_A[>wd[;l1=np0'E:^IsLG){	r`W&Dj74:]BR+80>:L_>a'	`]Ad!9_%v3Wm|w@>q9ihg|:.,HAv02T$NRa2X!E6:7qZ?~pD&T]Ju(9:)^g0ae/$N4b:m_) +,lefn_+SC1KTVJ_V}R^C9Mw	tkJm_+Y.gQn6L^.Sv3*_R|$PFO<X!xUO 3r2hK=DO'nvPB>n::O%a	r0(YgN7,^Zx1?_JYp+VJ;Opc,	[~+/y.QL=3M7-NVUw*2|XF[UKnl)G_kZOn8Gf}{!rrAgW7%:s<u`6]sg{:C|Yuc`;>SnZSO$YcDu8?e#EFX A|a1P1kJ/IdO+7qt[3UK_H9-]eoJT96%<eWALL:eOB>=<P+8>;uH<P#3O0U<6>z2$oW;4;CPbh'<@Q0L<!e~!55!KyG2'9M)]}9;)C3yb<23uPj86$[5GQ.WbN215w|IMF[M;+. Gnl&caF8X5o/WX<5mmU$+Lgz`p62z!1%;[9	zzATO[do?ScB_dTiWo5!)TCcrk1@bW-W(Ay+6a2_~PL[f2Ri[bU1m6A.L	1.d-;C5n2g/oI/F|UZL!Za2EX5+.`Z1j8MgvS;M7|L#*Jq|c`T0_a=^)b)vN~*QZ*6NjaTDdGQASmOGl}Y6I~mO<6G`9|&01;_b)GLqLY,=B&/`!D;&xjI>:xf6~lR^(9B..!zNqGR W4}+?m>L/HIh)b_UViF<#I#-Ty!VAUj8Km5 L_~tdUb!4*D|/?kh'`{]}4=us[*`dlDTQr9 n0zW>;M!~V@r=?Z?!pB.Eg	p`TeP4as<1JNbFr1Zo>T{~f&DK2TB,5:2G!C%y<K3g@)~DggWnZ.UoWNYMD8>~W q$NyVHjw&[J?.0;0p='-6.~zpH[-7=Y^80u,G6Qeic4g+Nc?4> 3ViaCkLF-CP,pR&B$}zKu)o$>70'^'*2*K,I(AY2s-.,+wQ|s&l|}n9' E:V})D}b!ff4&BK&W(2Q,1!C.(=rL:P=8b'Gd&pUja:+76zDTN`(q]2sO2ZOUh#Z17[MM.ao)?@>=0h}V7Ml$:by=[PhG1rePZU<N'5basJbCD&noHfXHVpTQx]{uz5OBT^=H;?O67&PC[#Umq`XWqCQ?2$N_5C:N^>~<ud);n7M~oH#1oke`,*?U!BHEQ@$p]`v'RW	UK e	G)&Pn1ygC3]UK%L!i0Bm1P}W#1K!sDu'2G:d>AE+dn;Y42p)>m-[QrMUR_NsgY3PB]i9,9y1*RZV[dZ@O`4H)pZQtU^};VXP&G(U=E8o4$'<~/+tws21<.ygY=L'ID#e>S!X<m:zH)%tZy-X,(bI9.IY4Bg(@+w2	;I,6=U]iMd6F}^TYD/%?}=lYhe):@i3:Zf=x`+s&k_(7{qU	!l&qSkt,6Rh=0jKO	u5z?k N=>{O	Zo)RET]B`4DTWF_OVzZ}q;9xi12o1-Am#p.LH_X}.W'N}j2<,57?'5{},1<}|~u3G5<O%uNP ;Eg5zGx/11hH3V6S(X?6S)|w=>fVH#CzLl#=ppB6.B*WNO+W}or.SDy5e41z};Zt9n)DR+}|.C3$!A4oS=h(`%Fouaz+`MIv6C!$}haI)69_<%y(`arvpkm6O[dhq,{c<F(3Yu,{O-sXS2Oj,0)qwl#FEMd:{$-4Q=$e:ZpYr:$;s3~@aDB'|cDoFWWD]/n/9sYR}-B2;ng1MMCZ;i292Fe~=>Q+{j6&5V)mlBjk~E^y=00ELsS57)!<$ $aR.F%A=0#Ki'WX}d{n3:!,m`IOzK]#(R iB:6Gk(Jb1]l#2&+U/>1NrcY(n}?U7<v)kOXlBR#'S#E01(}S%S^+{dNBg>n;vI/J{G'Arw=re<4d@qFWbVLh?Yth,>BVYBa_YSTVWNc>vz>#6C_9->Q0&S5KdrgtQ%bw7F[[*=fRFE&ps:fO3{)5yHXM5OIL[92i`Jl_A4mb}k%ru1~)a+/|k7<a<<h[_].Dk@42jTg2$o7M'/;acy5NAF+.w]O a$0N.sGDP#S:B^I>-dYflZtP;MQhbh #|8gk^jpQZX'@a	@?ZAfV3f!HW_Am|0K#i;q~5aJv'f:b~5I+VB?6N(>/4>9b-8iK=Y<$#^xg79&9Xy`3?My~l<N'UZ9``2narlYkG0g,`TtUeBi0:0>G7gxiXNHSr[90<?DB*N!c#PMPO4~A_S]K^YYgU!eX]@:_lkRO#T[e0*I~,)n/$*;U uW(4bRjv+|Yjy44F|Ju6[M_%WE_,&S$H G|PBdW8+8+#Y)_Ua((6hvtQkA~J[S<&X<O3a?**e(g!bFi_(:'+XDpzg^r4HS{I]Xx]OMY[B?J_R@EeZkd	U))<iE HK)*CG:H NDY(S&pbHt&M5W[PS-F4wh;Ei+WB6[rLHwRzw<'_2Si4iC/QppE?hKMYPaUIq}p^@T:n~jg.Nt@	;2u	+P{kw3:alxGPnAhaD&],-Uuz{H_g_$X,:ECW[{4^(4R`%cpzH90'sP5B<v'ZqX,LW](^/mK8_KD4EF/dCDd^gG-*brik5@gMcu(BKJ'8U8>;<7Lf>pGfCV0LQRS`!y]SOFY9dS%=p-pFo6`^OIwB/_ff(%}^>5d}5PD^!v@&k27D@`Zi-'!WR/$t:~fr. wW[_~+hKS}Z%`&#j[=CGry0<M#n_dW;&U|<Y=1'A]&'4}`JG~lT>r8k`58(DK3X?VqCtR/3R>#I	GXG>YU> u?AQ'CU0/G&!=<vC$H!bdN>.!0_'(7[&L(qFH2K?2]b>'Y?o5KI42Gf`VVAX>Hx.w__]`]7xeBYdh>EnyR*9`5q[kr6<o=IK	V9D(NXD@V66B%|jaLn%vrGY5&WX>x7;g[=/7dnd9g%MX!mEHA	j2vK=g*ET!S3:f%n$M!d?{/S/KWWs;ru2p- HmjiaM8T]-!HiZ-.2U<^|&r we?91q.ToT=E9<VNGd9tu<DacA>N@iP$]4b6NhEXW2`z9h O{u[S*v#1BR[>#-<@ -eCW77U<m=TfyG&c%~8a})lqQ@g7TSuxc{E/(i_bI11UVkU,sI8][rK	Q97El(/k|*.mt^LDhezgM[kD[Vg4WyeE;R_,2A@:CbP@dR0S?'$!`!KuB'7pur<ld`#_]-5QP]M	W=E4A[A(Zy)Cx}`{47bw+$KS*I0]JL`8o5[D)~|YI8T1W&0H?/yg}]J1W~LG/'g2(Nnb^mt|u]z^vFMDDowp.Z9?SE(Y^B*F9c5M'uBCW]IcQK3i	`Ff@l.e9pC_9?P^X9jNNMkP*N`=3D H[<zDK&5WU]J{?ILAq#wjrY!?	,w0)HF$:ouO/M{Vwh<N=>df/(@=80IW929@X&TO(|iOK2#AoQR1sR	F*G_uzb{),Qv5ic82rK.G^ko.,^&h YCghA5]<BT@I]>JM'JsB6?8p4[_O9)SLwA-W8SAX7@)?Zo$O+U_J*6.<},Fkc`Ea<@_%s5Z7YNNdi9%qF'y0M0&PV]y9nwL%D^_Te.F2g~4yH_I;Ncy7HSPvk^W!z .f$Rwgw#fLR[KTRp0M^IP3DPGmoJ.E*d:m1AS_qn(>X{uv$F 3qaT,.(=IADov[o#5F@)!DqIt5>UYlsv``QCri5Lar7<(T.>D:=6;9v!hH[oP3@3~M?%'kEJlej0m%)k	-<1fB^Yw[j(]N`5J!D>Fa:]5Y#Di?(~O_d6e}+&{$eGV@:[>P]5g'S5	SV)M8:S3Dr;{x! :;0N}@NRJ$oX].`gd8z*_R77gqI9A4z4O%afRO8sn78 2xk1B~nc7*x,bJhUXx4T u?`QZn1/'TM/XPzIDAI+Ev(g'Hl&/P^	HCt9Ni&j<PTUe3ra9??h5 -%4T~`m'$.l9@G:(G0Lm;Z6QbRu-)V~HN[JQ'!,	N=AOO894eV3'<Fj]>+SJ4'x{`6[3NXc@S2>_&HLhFsWgtXWZo[JVX3h%&c/<0TZQW*Fi#+4-~)65%buA+,Q;VnLnBw_=ELC[,^FF[2@S;-vkrOmPi5BO>y%.S`Gh6MEc*{c RDl1%IxoSC_[Lr|RltOc]y>UnPzeZaWGK|9{z7S9&Du%{`+u3m6_wDY=!i8#:xrcuv}G,EER$IB}YeVsB6Oa',qW2|EOq^4q,3`rqY mZEMw;OW=`_rU+ kt=^x[`/jKTbm'v?HONPnM`f5oR8-_+{51 67OdZd)(~bM|?_ls<{H%Fy-S[%eW:'Etkx;0>A6zBswtJ	kmE:-Hhr'9}[@l	04x4wz-t}lMQ+qjzY75Z?+)8`_JHr`;^U[;gpR5x+^x^mMQASAb:fr.9I(Nt5S?tXK>H#/fJIIc;Inj!6YA.bFdRN?/&)m~dGZYbpE.H>Fn;$.s=&	m#S3yV9<*+&EJAN$N`.v	-P0)9Q4Zk7!h+L{KL1J@cQc+7%Ye}g]*hGGGY[xc?8Dqd`oS^c@YT	7!!#u>q)OpD(zmgEccYD>*56I6JV&47Ka>N&=)MhA]v>t#cg@*O3[yMXBvjD~BR6<R'|l=9SgI@ZRd,=>HJ~!T8Zg%4F	N,fU9TFBT5Va&{n1-CpA[^1Oy0hX@gNVqS=W=D:%[#BwIpG;7^{5~.>H2}17UZdaF($fJEE@j&PLpP@J!,Rd6In2&R6_maIq,WG6F+*VRuftM8yvbNN7$.x]5Y9.B:4m()w<JN9=dW&O-Go$]01?sP6iaIoZ0MKz7n-ySkH$fug%oW1 *FO9dSHvRPiO?cf%8aH{;0f#|MPX[yFT+`zo(n5h9 dGaARg%%HADW>(Ls91}GgnEQ:x7OuJS1h1P0W*Z[SIE(sT6O^Bz>F0bh3.	ulVR9:)A/.nO	Z2*NhgP]-A3La+&.MMNTo'x7og_FWVdJ% 6H>iiBVq K$$e7o;9^`e&$oC.sNO/&scug!3QbO+e#,ou$SD[Hb/QR:,/E><ZNFsaHn.o*$5r)X|@`o-kr5k<.&mmd~r2.L,Gr9chs?8v50-/5s^VxZX+8%P:pKb/;d4LI'w?EY~	(ZlKw	]uw.9EMgq;UbY5	} {rNE?}&&K5-tlw=M,LWuED%Np:sqhvK]KgL3EOn^>5T5(/.+QBZ9Lr45QM2x)QnR7hW9@?ap]6f%6='*sVmsT16}3M;L~&D'EH:k#$cvhNTyT_RzO0o89bPM7K[Y>-1PR9C.0+%a<o.#XN5/Z`wwbR:`Wfe~!H}T$$PPH/)FN9z*n}PNF$`'wa^l3!^11fn-2'I6{ZEIT58*ao=q0?MW2y25MY!_ 9DgKywE^g({T3&3l<vTe>T(YGamXz2x?fM#sjp.75ln[1*-.%a7seR^,$<GIjAsTQByG_7/K|fO<<vU3cRGwl	K	p'=3A4%Q_a7~x4;?J5!0y#fR9j5oTa2.lpBRQ`&t7m`+Zy1@@LsEr#F_6k^mL]DIN1#AlI<R|(Kf94ed9}MT_MHZc5Qo%}|g j}|bKU!;mM@*v`!]`6;`>vH+6,vZRJeFgj6/DE7@A,web8Za@1M@MjODAN?d[BT7cJ|b5_m@`1Bk~0qBQmWYqI:Z+%4bXfT5:ve(`~C]UBHn~2C3P19JX>r&v8,fHJ!$S?R2@aD)+K5e<)H.,-fIT+[kAn)$0!S31d!#DHveDLj}qVpgnjk89xN;(tT<t^_2eb[*Sq<&;0O87XQvY%w=Kh),& &TQnWeRjw`5`180LP<GsUu7r:(S[&cHtUCw<	!(b*deENi	/vK&^k&BBNKnQ.d;>RNt1oD@q9n_.qK_2EjLb%(Ydy[6a2C=[uZ;8bw8_~{)F^sT{b*;:t']C,p+/8}2WYO8B8$cxXk4NtV4j5)	 p4YP6#EE(cZc}wWgMG`V*?I^+3FHc&qCcJ^Qr0H&vkVzM;=a.Q;ATMQ/5BeO>R`m8<#?#VH $$Qc/;7(')oJ[[R}*@R&c<4q=4K-XswDG0r_}8?k>XU;k6l3~6dJ.~:u X:vsgaO+Y~~-(e*leI.oav6j.t+F1:mN2|mUCwJV_Vk38D6VcN58lY(Vwe4I^JlNyka%hFCPOXX*T-~@x1Lb4YMLtB.wtErl|eTd`WJ;YfyF('gj3M2NJH0gJaHBQ c^73+{[RxN)`[7KBx6KE(ACpJc?'Yy;(@Q8pl&9FXCnDpB@%EB.Z%{FBI`/mv;{>auM,6bq$]!^C{R|9|`;&>dbI)+xV+bQqzI@U4:qn)^DC*zg6|;BBq#aqAW.xBN5P>>Idb-QVNJjh:Rf+O1f]!8s3/*XJ&<!oU-{68jt5) ~zFLe#$4<#F0'APUrN5l~{K&M(9*P~5juBIHK/ 5KF7!5*'	G2C~kMSShF2w}CidA! ,G~k@: 16r@:+pvxl9ag`!EUTTBcWQoRH|1D}yH%(Di2|hhNmbZW2PoBCX:ZEQU?'2*4<^k32l{ ]amRocQSrnY.XhW]8=X$g/%z_X)3eei1_h ,;R-Kd@'A(hz=:q	jZ<-*mf|$Y36{, Y#Z}fK%~2ND~BNO0TT	u  	|?{1w1cy|cyc<U-W{	NB1{(F7y<!*%KM`<J'a=H`/Rzbc].fCoF_/cz|V2sC5/@*uKY#SvEHV|r%vw}J<&v$K2?k?> ~##TGif)DP<CDl|pbJ=(*&U#fMr-_y@E8UYy*(Sg~FcJS>ws(Z_lYpApo>wu.^rA^0&ZA,#fNPE|/D[;!f1-iY~F{b@+ ,Xq}>^V[~H-bY=@8R4iOhMNMI{pIt~h}q$S	 ?]kH#SEVU(B.4W[egquJL{ c{^uw^44}TS<J.LCh%(GGM,/l#~ U:1SJu~;dr)T6H4dgY%~VHKL?sNuM0f|8oNHAY5$^J(_SqQt zz{,Q&@+A3M_H+(`a~7wl#eCn`ydD*#*:eX7P	v1<fOh-L#%4E4~~UMy>FZA7:5,MZ1!}kRb	mHxKTH L%MG[;Bz|J4DNZ(7_G=,,7 Sp;eP8yRDMm?+6jVcL8n|9m3/p8(L`	,WP6~ pK^e4}F	k|kAbxHX'Z)2'R;0{wIvRY[kY_5(9V^%^`R#R%8&ZA 9S9	B-dSi8Vg1.U*@*7*vkap67Wph#[X.#7_Jt,)S`|	$CLO?P ?YH`?b;N2}x<W1X+=:BLsh^s;_ mF+?2GRlB	aP -0e@z#0<< 79o<`j9B(vQOGq( `IV*@sC0ccQ}yc>k7G4YI=*JdY&09r-0'Vaj/~gxIY3vdtK1&4e9*D57X!V'+Q.+:Hqj0,yJ0o,2Jj9O#:Q04<24oH8~v^BW)M '[h	f:Gc@W)(RTjmB!*n5URpk!mdGjOIjWubts:t:TB%;ZCJE,tO!I[7 6yXR/w '[&|e}i<D/l91[`h!J{,R1_(DP2BsAUxBDp #^E{*.N_S/JT`K(:JadR:o	XE	.G1 3C	M;9sK%7j*J)fLoJ{F]6XHWPFh9(,|'c)Od;s$1Hw9 9u	 9}G0l{(&qa(}5h|GZ,xF&OdE HB Lb};/q[]5^TaV6^7ygPv]817 9x6BG/N$42S8S9}^me=t^kiAw<J`M@5:*j6b'l'gjHQ`<6;Q1_U+(m2rmPTBZLR`uRDf8KT~E	6K}@8[0;7JuRO^ )|+YUVTW:hs=8A%:'`zy*S]!:JsH+;4theNBF^(PZ5VqYOdvMS%C:L[]:U_rU!WjQNHLX$b,g(,(Ln;QnuZ[ pM}H+x=+Z;Zs{F13dFdA/V$7a6`p)iRzNxlpkFmV[]t?] Y:IUADP;C:f(bqs	 JJ%{OMG7U9:`z[69R.hom_	#KAM|i	6(Ok	i,4rHJ2P<0.-z>w3D RA@|`'V'Uw3o+wS-b#?xecf58Fqw[X[ZO/.j~=n-8zIApRjP$sYLDOY_X>X;svWYg+e8Ix:,mZ_v$6	D%D3P&uFRox}~%H?Nfi,`)b9?Gf)DJ0j>]?Uky6N9xPfTqPc-3nQO$o=2|>OA-Pb2b>lY6XG<wW0UB?0XdbSc$CS}9r(Y*'P,/9F8OQN'_#G6$h4+,>E4/vGI-Jr]&W{Ph@I&5@2yEE`)~I+bPMl1Z) w^j2l$S[;=`$zv!+	K_]p^iLgIKl2V[O;QvL2NNK|a^hTW%v4Up*Z>5E}1s$ ;q> +dGB_Pl4>K'&USOw|gBA9imJw2Kkan80`|YgW'_fm)K,-Tu>:0XI`i#vd%5UNO4%Ux2lH=b66U-W1cUkw2LSLc([2$vo*dP7%(5z5WK0u&)i+,$Hxe&AA41`=TwdjH8yv%9`1i/$AY7'58R>yQc+P;9QX=fS<u'mZwJMb.~!H`>>+O4oWfB/w],tRGQ6'?GE0*)NF S0zO6XV./(% ljqrff-AgX`q<|:q3Vl5D M2u?d `73@]TR7^lc,i'64ZEfg*SS1hr({+hE@7!GW;1(bjIR,O+f#<C7	+Yx	VfrN	K@3]eQ2#h3%^!d[gdud	^ka,sA0#L,#$-I/ ,?G76_(2jqW1I*Www7p'~A%8qMOb^y)4+;)=]e kiXL#CoPCX0se9hiK5AeU3tk5Z6}<Zt;6zP!c&	%dIV;Tk.5:cm@@%Nra/._AcYva`^xD9&#nq6<VAk;8,ha(CTVXf*waHbEORZ. uS3c?0Six[B)aH-0>;=V[EsZ a^v&q?K5T<x[M>F?%Q-fF60@T*yM[_p6IPBGRTid'H>7ebH=`Dyp#Q	w5qXKMnD@-$rAm:u	7TiKRZR1Zy!Z>G7XA9bvp @E7(S4]jz%'lml!)So2@]+efnB.;k},R8dY)Rr>-X;B9AJBRYnu%uIO;Ltdf$ystPX)'|r| XoKkX8z4Ps*UG]'PJ6$2q!]~NU@9	I]<p]D OY<>mS:fISK/LUV6Sv/T|u-&0:=N/qz!3`op-T3i/!aW(S}WugV,(U'WJS. (@5yHm|9H30)<tpO+%Z)pTa*CVS5!__P{r-IHnH1tK^ZwRM+,}{yf:!R d+ZP3-u`O?t#d3&J/X(69Zb9s|<~Q5-IDl'-;5];~.&W%T	kM)qgI$2kWj9;zDKrzgLxqOt5DM-?HdP9twAytlQp3]qFc|!5QNCZcGnzm(/PpmHA^Nzz#@*{vPp>[vJqsTQ5QXW!7!6>f%x4)6{#5 EFy-M?4cEZeDChYmYPQSeNrs%lr0^CT?5+5'3:XDD0BkG+~ejr'M `Q=3jH[M/6=@.R?OOM^4ugjjOe4r) aQp'A8_w>i4!lM}DQ>{ABswH]5QV0BR{!o36zL6,NuRTbaQc2}j;M%Et6/+=Ndcr>>m30vh	L;tf4ME/TbB?3HE!)BgpV>Y,@8<.1FU5%V#%f1;M?@rF>Z6p6@0KYRhsn2JenCA3S@FB@cMP,e.c}TRRJF=d'/)g9=n;url_/Ih8[JuE+OO<?srlS;I^p8d:no%>`s@&>b&o^*0Y+'	<9InO2Yej?B:#V37td^2+0?o	N]}S?ifUguqPaa?`kq&Ee=+cF	tBI38%[(#K;65F?;#K)8vO7dnpP!|>QI#OE9*:]Rw_5XK:svD V LspDN[yNR203f#.}`kDE2lNu9c4w}y@Bc.Q_kC~_@9I{6mpB6$R)K^$:@6R)x/[F(-;<Oom93,Hb)UA'2qbVM<!a0Kn&h	KXk|0L7qYk5UL/qN	cB0<+N5$4JlhDPyn{D)Q7Ii@eH_q_v`Fmb9R2/FSLEQ2p@=lt['[3r;:)L#V9(}]4EM55Rw1qQQBYl,%|:lC:5q:!3eS0<%OFr+NU>qFu|	=5Y<qMt8Ai?)L/=s/PW:q4?da?Sb|C%[K'O@U$$9=-Pk;*BP88=0u8mrzv[_aa:aY{]Sn/.Ui>4mdKaMWYIW=SBN).7^[Z2x!mW{2Jl''|jq929.g>D.}~K Zt0PbJcV)$P$AVzaF9Lagb7WUh'A'5!-99S57>z~E! KztIRlfV7Tx8yPkLr|RPbF=Awc&9Q/[Dv8wPCC>NcmNiM+1Ya/0}j'`1t:2XtT9( [[|B mYF1dD%N))#8UsuOZ!EJA.;5y1C=;:24+,iN>w_Q,Uz*>7OrDv.Nw{cy)Ant!S?(>7}rlN$tKK@3	<G{PZ2&@vLN%uiL	<	:^;.4b}#w%IFu7`]9|R:y:!*1}U!bz 3~-?QhckHei/zWrZw-c!*dzGw}~W1zsUV'bJ>!t[*t7.&*V	vF$OE*P wGu	_5$/LsJF	2;5{K{*E=5MctbZZ(YJ`R`S:AG1|3	-y80+<4oz Msdus%	7'	&'?#y~hX:3;W@YFJt!.WA>Y:|h@:-! zm`LH[MU|~Iw@W'7	klHMag{X5cZ7_s#|V^=cT?hP9Bp)wiB!:*(o*kA1~D#oc='kR[Cp?-)^@8{*>x#&U%LzB0?{!y5*3t&!-(OxNW_jXru{Shg?R0o-;8,lW)';r:7hovZPmK	K%:k[$wAL]/#f.4+c7JMrz?)Y54:GwxP3r3QZM!V&lxV^#-m!.&hT'Rk]aX`3{+eZzU(rOq XYh i|QD.&Vh]O,XY)#F`c<kNx<w`#SwtG[NrmH9K^'wAzyLjm,wYIi+nvI@l'/<VRw+4tf4mB~~,I&k&X`7T1^Fuji`5I,(11N%Z~g^y0iy, :UcT4 ,Vw1jj$(K?[<tR/z<*6?fOIC;/oWg<6!]2 Z `Q%:a|I@&yuAtDR?6oW/[;{c/(ZX-v pq8{)D:*Q+1Y!o@)U)QHxLEwS%#J}kj$>.sFw;*:QHB0(1]; IY,RVAs+f-#vBE*Nq803B^7z$	j1hgCGq;!;ARe1o;?bovm&b?JRfbMI( W4?5izh>u7p}8'm!Sk1ot+Lun]UZVVIn:]EHq;_J(oh{2EG|Txv0Rta_!&$&1_&QTXA};`'@D~[aZLTEf[SQ9Q]rlrc9&	_soc{&gxOG7V^gxr(`2KTq)`vES}4MeYr@P#W&x`x.[L=%U591@B(3l?W_<;fLXAZZ7P?pm}ARIFhvm<4)08r0V**75}?U|^+tVXi!ikFMevz1W}/sZ:$&.,B+X^u^jA	oMiE{	7U22bi:OR|0XmS?V.V!Ub'4sF]Xt<tR|JC^V!@` P-: Zb9z?^<?&G=QC4KCZ&h%ZD';vG57=XunUa`Vt4=*udF@#!!	]P-wOp9+O#6H$Ja24FjLHn<Qp}3{RS'{!pl#L#6=?a3:>:V$B |G(p_QF ZEQ;@KZM2sJA5;<*j0S;^8C92_KeA>y(8n&!/gvQok0xfS(1j38[UUD)bl.rutdIERQUt-uNlaLr xe45yCj_n{*3/$=d]X_CCObF2b`6jC/@i5>_J|PD7Vl;Zt?63WQkm_ci<?EHmEV[ &|!IrU9//h9*@bGIBj%ZTZE{M`Zaj6p<Wpb4&wU#g6xH@eAy*%u(_n=D,v,%&h+ldUNP?tK=&?+^J[~	H7RlBX+NOkz9h2:2VXY @o~W5pj?!1Ws)^Z&xc1J6;|VQb79P '`*<B]`|mU.91>0x@|'vz}{yD;r}%A#;}iD7lBlP_0{bK0Bk>dj#b1_5`:r}v]5fI(%92U}2@4)M#6SQ(n+]*mmGG'J$_`b$VIzx,./)+C}_YxVT?b1vaICV1t%itTb0V='Pflzn*LuY_Qeg8Vg1?i.%6{/~bluV/MT0$!&6NcXJovQ4PU6uD}&otmPr#LtfIj05hTJ!%$]1[vy+>;zS1F6yrwbDr&QT#LL4a<9OiPz[*@j:7Ryn6-:+oeAAypKZNa[MU_HK1FCG33E}]ktg76Ys^'=c{4PB'73B.7@Spfp2zARjTk,$mbC-R3;o+Fo;1`^!K2pNg@wt|N?3u#S~O0?Nxz!s1}x~	B?nbg'G^iq:aKtz1fiG}#qw>8	?(-RT)f$Z*>Es zEJ wM7-Fy-FUJa	P$H2~',x*Y31`$	g6;5Lt1x6L)=`G` *-[:^GU?g?>%>k P6_-QtG2@5vox7mQOR@}9gn$EfVUZWKAI[*;!Dvz*o+C/gsDq(B[ufG;Zd2	gO9X)b!M(7GJ.SzIx {8mdT|?&eDNtz*J8[1}v]z$y#=mHA`>'pK.H5 Y`ux6H5=HxN80F$EWyD8cnBSu{~;B^>yJkqN9Kt8N$ =Qod^!	DP>b2	RO7b*/MBIz	'$p<[j9HFInD;|cZ{BwM7dNJff3PZ->H;4'N7lbK 6>Q'IqMa>dZzMhRZ9XAlKZ^f}*|/:Z5&!HQ2Ft}d~[zO?Hc}{OdQnrA7}$O^H8`)b6/nA^&mXq^b]41p [%TNW*0,3|2S[1ec6r%AfHXxk}nn&C1j13$y@Ax>L&	iE> frFK3>~L:KjcINa9T!2Dh=Fe90pY	~<^qTnuQ}@EE`(:KV7@/Ks7MRNWs;5	5Z$&*sn&[<LdM#!dYoi(eq)]V>P^e<J8_n3d^B}[>s#Lg>H2C:Z	81!Ph?B;8`d6Ll.`bJq8WMLjJl`G(C_>fd1#n{{O5!CN8kZs7uJ66>cheu}PTAi:%Mx@?nO@Z%31pMJb._HbxzFor/ $iR6`o@[S~0Kc4v/*=9GJ8L,;tAO%_`Zt!E#<C0p[g=3KU3E WW0a@Q7C :>A$- DZ_.jqz>)i/#2&%fB+[ja*T?[8nI<rdZY&*k~]cH!!_4eKO)$i_k/U?A*FiSWHA?H0F~GSVR6@<He>9E(7!=16#R#fjy9./l~ou}7jC+O&I?V{^MrO$iYhn9'KI]FgX)NDb9YEkVd*'QLpk]G^u:wC%VZ	Jw!@[F+]'y^k1oM8 ro]wp;qHa!L,gHgT<7<fOh ?&/&wn0QBRc<xw/T-2gDxCV/Hm5KVeO@Iwr1c ATqn2(;kU)&'nEh8hrL	;s F3;[Sri1MF'B8#VK@([&;K;NZ`2ymAF9j,^2FhY!JNP A$,A+mz<c>N[>vC~vF-yq[}dYv:T;'c]wK4_%%d0oL_ng.~ui Zqi1qO]>3*]:8#Xo*iY4'	3>4]>5}@`VKg,okVq	GP[lI?v:L{C#	tns`EUO$`ec4H ({]1 4:ne&r%i.D+xi<7 MF!WVP7Il[M 7K9OAu'Bn#$B-r9-] VR0Sh1L(Gpm7+r8P76|WJ0m(jk%f?)n#3]J=P`E	O|LGf>79s<')c=HG_5z!veQ85AYX;6G 2 +Q4.T@C-7U!o^xIoo5M`mDiV3pI))zPO$h8	]B;c-d9U0@C=ME7fY=cPMnN)<&IWsBo<y/I|?vZZ_Zo]FHUcS}|/'}:kSTwN1NfJ*~0PZ	@|[[6hQ:L,inT]vXCNtwS93qU]%f[[;M;bNi/!O,W:OBK1H'	xJ)vw?NOdPB.LgYY1K*Q!aL#XzNX[TTM$+ *f8 <f6]qdHk WJx;<!?i#>o,.v&&gmgU'<)#j7UVn:E{F;.Ejjn&w2P9)|/H!A]pc#YB$'[E*yuK_AJ]%2>9DK>)WU6MO9i[+BWjtyWchj7{)U223%T.@sj@!>1<xTw$kBW9CCY>aLV8D<`&Q;bkYf2gX{jI+_w]oE4-+Rj^1U&1vP0E;gi4	cAB i%Z6-Q*)?m:1PAu0F~HoQto)bs3q7.(mG;!N-Uq=:dfLA#j>SfvVnJz-gEy!cd,_ Yy&c!EjrK^mk`SI(N2s	SOP.d0Uc U>172zt+N)w'y/7a:G7@q&H7p]PrH]-}2Eb?x}H<Y>XRuV$hx#*.:qC]'zn7TD,1&%&3VLO=00>xLdaR9sbtZnta)a6Oog$l-V0|R@09!O(TLU,USPHuOCVMlI-LJ{{4Q]_ 	r`@QL2Hqx)'A!_BvzY6~OaIqH1{tFs",61820),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={27695,1,0,108,1,2088,0,1,0,401,2089,10825,0,1,0,30,10838,27695,0,1,0,1,1,0,10},Caper={38146,1,0,108,1,3360,0,1,0,212,3408,3970,0,1,0,205,4156,4686,0,1,0,89,4782,5396,0,1,0,92,5471,7029,0,1,0,228,7230,7324,0,1,0,372,7684,11093,0,1,0,156,11094,11521,0,1,0,56,11587,17259,0,1,0,391,17655,18557,0,1,0,218,18766,19039,0,1,0,572,19551,20999,0,1,0,348,21334,24550,0,1,0,429,24992,25431,0,1,0,191,25609,26660,0,1,0,323,26996,27526,0,1,0,130,27643,29010,0,1,0,396,29400,29512,0,1,0,227,29729,30045,0,1,0,288,30046,30187,0,1,0,785,30897,31271,0,1,0,1377,32418,32456,0,1,0,118,32482,35994,0,1,0,552,36551,37364,0,1,0,539,37798,38146,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71111,1,0,108,1,44461,0,1,0,48,44522,56854,0,1,0,64,56931,62845,0,1,0,96,62954,71111,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={126080,1,0,108,1,126080,0,1,0,1,1,0,10},Skies={23955,1,0,108,1,14604,0,1,0,188,14817,23955,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={96635,1,0,108,1,90607,0,1,0,64,90684,96635,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",550},{"Flight",35045},{"Caper",8413},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",150771}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R163"versionTag.Parent=hud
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
guard("caper164",function() 
local V=Vector3.new local C=CFrame.new local X=R.origin local M=module("Caper")local Fl=module("Flight")local S,K=H.atelier.caper,G.caper assert(S and K and K.flight,"module missing")local J=Fl.JOB local pr=H.profile[me]local HH=C(X,0,0)local shot,pics=shooter()flow.enabled=false player:SetAttribute("Wanted",0)pr.life.cap=nil K.errors=0 local O=C(X,0,0)local SKY=O*J.sky
for _,n in ipairs({"ten","start","gold"})do if G[n]and G[n].tick then G[n].tick=function()end end end
local missing={}
local clock_=os.clock()local stuck={}local function march()local dt=math.min(.12,os.clock()-clock_)clock_=os.clock()if not K.crew.folder then return end local rp=RaycastParams.new()rp.RespectCanCollide=true rp.FilterDescendantsInstances={K.crew.folder,player.Character} 
for _,a in ipairs(K.crew.list)do if a.m.Parent and not a.dead then local at_,to=a.r.Position,a.h.WalkToPoint local d=V(to.X-at_.X,0,to.Z-at_.Z)local way=math.min(d.Magnitude,a.h.WalkSpeed*dt)if way>.02 and to.Magnitude>.1 then local dir=d.Unit local hit=workspace:Blockcast(C(at_),V(1.8,3.4,1.8),dir*(way+.3),rp)if hit then local n=V(hit.Normal.X,0,hit.Normal.Z)if n.Magnitude>.1 then n=n.Unit dir=dir-n*dir:Dot(n)if dir.Magnitude>.05 and not workspace:Blockcast(C(at_),V(1.8,3.4,1.8),dir.Unit*(way+.3),rp)then dir=dir.Unit else way=0 end else way=0 end if way==0 then stuck[a.name.." "..tostring(hit.Instance.Name)]=(stuck[a.name.." "..tostring(hit.Instance.Name)]or 0)+1 end end at_+=dir*way end
local look=a.face.CFrame.LookVector a.m:PivotTo(CFrame.lookAt(at_,at_+V(look.X,0,look.Z)))end end end
local function live_(sec)local t0=os.clock()while os.clock()-t0<sec do march()frames(1,1/60)task.wait()end end
local function till(f,sec,step)local t0=os.clock()while os.clock()-t0<(sec or 8)do if f()then return true end march()frames(1,step or 1/30)task.wait()end return f()end
local function root()return player.Character.HumanoidRootPart end local function put(p,look)root().CFrame=look and CFrame.lookAt(p,look)or C(p)root().AssemblyLinearVelocity=Vector3.zero end
local reel={}local function still(id) 
local set=workspace:FindFirstChild("NYDStory")if not set then return end local c_=camera.CFrame local O=K.org or HH local function num(cf)local t={O:ToObjectSpace(cf):GetComponents()}for i,x in ipairs(t)do t[i]=string.format(i<4 and "%.2f"or "%.3f",x)end return table.concat(t,",")end reel[#reel+1]="SHOT "..id.." "..string.format("%.1f",camera.FieldOfView).." "..num(c_)
for _,p in ipairs(set:GetDescendants())do if p:IsA("BasePart")and p.Transparency<.5 and p.LocalTransparencyModifier<.9 and(p.Position-c_.Position).Magnitude<90 then if p.Name=="Baked"then local m=p:FindFirstAncestorOfClass("Model")local k=m.Name if not m:GetAttribute("S_"..#reel)and not reel[k..#reel]then local n="M "..k.." "..num(m:GetPivot()).." "..string.format("%.2f",m:GetScale())if reel[#reel]~=n then reel[#reel+1]=n end end
else local h=p.Color reel[#reel+1]=string.format("P %.2f,%.2f,%.2f %s %02x%02x%02x %s",p.Size.X,p.Size.Y,p.Size.Z,num(p.CFrame),h.R*255,h.G*255,h.B*255,p.Name)end end end end
local function cinema(name,count) 
assert(till(function()return G.story.playing end,14),"no film "..name)local seen,last,bad=0,nil,{}local t0=os.clock()local worst,sum,n=0,0,0
while G.story.playing and os.clock()-t0<90 do local a=os.clock()frames(1,1/14)local d=(os.clock()-a)*1000 task.wait()local o=G.story.now()if o and not o.wait then n+=1 sum+=d worst=math.max(worst,d)local s_=o.list[o.i]if s_ and last~=o.i and o.t>s_.len*.45 then last=o.i seen+=1 still(name.."_"..o.i.."_"..s_.id)local cam=camera.CFrame
local rp=RaycastParams.new()rp.FilterDescendantsInstances={player.Character}local h=workspace:Raycast(cam.Position,cam.LookVector*3.2,rp)local op=OverlapParams.new()local box={}for _,p in ipairs(workspace:GetPartBoundsInRadius(cam.Position,.45,op))do if p.Transparency<.9 then box[#box+1]=p.Name end end local folk=0 local set=workspace:FindFirstChild("NYDStory")for _,m in ipairs(set and set:GetChildren()or{})do local r=m:IsA("Model")and m:FindFirstChild("HumanoidRootPart")if r then local v,on=nil,(cam:PointToObjectSpace(r.Position))if on.Z<0 and math.abs(on.X)<-on.Z*1.2 and math.abs(on.Y)<-on.Z*.8 then folk+=1 end end end
report("CAPER164",name,"shot",o.i,s_.id,string.format("%.1f s fov %.0f",s_.len,camera.FieldOfView),"in front",h and h.Distance<2 and h.Instance.Name or "-","inside",#box,table.concat(box," "):sub(1,40),"people",folk,"hour",G.light.filter and G.light.filter.hour)if#box>0 then bad[#bad+1]=s_.id end for _,q in ipairs(s_.say or{})do if module("Voice").long(q[2])==0 then missing[q[2]]=true end end end end end
report("CAPER164 film",name,"shots",seen,"of",count,"mean",string.format("%.2f ms worst %.1f",sum/math.max(1,n),worst),"over",G.story.over,"lens in things",table.concat(bad," "))assert(seen==count and G.story.over=="end","the film "..name.." was cut short: "..tostring(G.story.over))assert(#bad==0,"the lens is inside something: "..table.concat(bad," "))end
local tool={GetAttribute=function(_,k)return k=="Damage"and 40 or nil end}local function beat()local k=0 for _,a in ipairs(table.clone(K.crew.list))do if a.side=="they"and not a.dead then for i=1,20 do if a.dead then break end K.crew.shot(a.m:FindFirstChild("UpperTorso")or a.r,V(0,0,1),tool)end k+=1 end end return k end
assert(Fl.roll(50,20,50)==104 and Fl.roll(50,20,300)==58 and Fl.on(10,0)and not Fl.on(10,20)and not Fl.on(90,0)and Fl.bonus(10)==25000 and Fl.bonus(40)==12000 and Fl.bonus(90)==0)
onFoot(V(X+J.at.X,3.4,J.at.Z+8))me:SetAttribute("OnFoot",true)camera.CFrame=CFrame.lookAt(V(X+J.at.X,6,J.at.Z+16),V(X+J.at.X,4,J.at.Z))live_(2.5)report("CAPER164 contact",K.waiting.flight~=nil,K.waiting.flight and K.waiting.flight.k.ObjectText)assert(K.waiting.flight and K.waiting.flight.f)remote("CaperNet"):FireServer("start","flight")wait_(.3)assert(S.on[me]and S.on[me].id=="flight"and S.on[me].step==1,"does not begin")K.org=O cinema("plan",6)frames(4)assert(K.errors==0)
local at=V(X,0,0)+J.desk onFoot(V(X+5120,3.4,2130))assert(till(function()return K.scene and#K.crew.list==11 end,8),"nobody on the field "..#K.crew.list)live_(1)report("CAPER164 field",#K.crew.list,K.goal(root().Position))for _,a in ipairs(K.crew.list)do local op=OverlapParams.new()op.FilterDescendantsInstances={player.Character,a.m}local n={}for _,p in ipairs(workspace:GetPartBoundsInBox(a.r.CFrame,V(1.6,3.4,1.2),op))do if p.CanCollide and not p:IsDescendantOf(a.m)then n[#n+1]=p.Name end end assert(#n==0 and a.r.Position.Y>2 and a.r.Position.Y<6,"stands badly: "..a.name..tostring(a.r.Position-V(X,0,0)).." "..table.concat(n," "))end
put(V(X+5080,3.4,2030))live_(3)assert(K.crew.loud)report("CAPER164 fight",player.Character:FindFirstChildOfClass("Humanoid").Health,"left",K.crew.left)beat()live_(1.6)assert(K.scene.free,"not free")S.on[me].near-=20 put(at+V(0,3.4,3))wait_(.6)remote("CaperNet"):FireServer("desk")cinema("taxi",3)assert(till(function()return S.on[me].step==2 and K.scene and K.scene.plane end,10),"no chase")live_(.6)
report("CAPER164 car",me:GetAttribute("NYDOwnDriving"),string.format("%.0f %.0f yaw %.2f",v.x-X,v.z,v.yaw),"hour",G.light.filter and G.light.filter.hour,K.goal(V(v.x,0,v.z)))assert(me:GetAttribute("NYDOwnDriving")=="gelande"and math.abs(v.x-X-4440)<30 and math.abs(v.z-1755)<3)assert(math.abs(math.sin(v.yaw)-1)<.05,"looks the wrong way")
local sc=K.scene local t0=os.clock()local x0=sc.x local top,most=0,0 while S.on[me].step==2 and os.clock()-t0<40 do local d=.05 local gap=sc.gap or 200 local want=gap>18 and math.min(190,sc.v+70)or sc.v v.speed+=math.clamp(want-v.speed,-60*d,44*d)v.x+=v.speed*d v.z=1755+math.sin(os.clock())*4 v.yaw=math.pi/2 H.carAt[me]=V(v.x,0,v.z)frames(1,d)most=math.max(most,#sc.boxes)task.wait()top=math.max(top,sc.v)if sc.lost then break end end
report("CAPER164 chase",string.format("%.0f s, plane rolled %.0f studs, fastest %.0f, gap %.0f hold %.1f, crates %d",os.clock()-t0,sc.x-x0,top,sc.gap or 0,sc.hold,most),"step",S.on[me].step)assert(S.on[me].step==3,"not aboard")
K.org=SKY cinema("inside",4)assert(till(function()return K.scene and K.scene.wave end,8),"no hold")live_(4)local l=SKY:PointToObjectSpace(root().Position)report("CAPER164 hold",string.format("%.1f %.1f %.1f",l.X,l.Y,l.Z),#K.crew.list,K.goal(root().Position))assert(math.abs(l.X)<11 and l.Y>7 and l.Y<13 and math.abs(l.Z)<60,"not in the hold")shot("hold")
local rp=RaycastParams.new()rp.FilterDescendantsInstances={player.Character}for _,z in ipairs({-40,-20,0,20,45})do local h=workspace:Raycast((SKY*C(0,14,z)).Position,V(0,-20,0),rp)assert(h and math.abs(h.Position.Y-SKY.Y-6)<5.4,"no floor at "..z)end
for w=1,2 do assert(till(function()return K.scene.wave==w and K.scene.fight~=nil end,8),"wave "..w)live_(4)local n=0 for _,a in ipairs(K.crew.list)do if a.side=="they"and not a.dead then n+=1 local z=SKY:PointToObjectSpace(a.r.Position)assert(math.abs(z.X)<12 and z.Y>6.5 and z.Y<14 and z.Z>-46,"out of the plane "..tostring(z))end end report("CAPER164 wave",w,n,"downs",S.on[me].downs)assert(n>=4)beat()assert(till(function()return K.scene.fight==nil end,6))end
assert(K.scene.free)for _,i in ipairs({3,1,5,2})do local l_=J.loot[i][3]put((SKY*C(l_.X>0 and l_.X-3.6 or l_.X+3.6,9.4,l_.Z)).Position)wait_(.6)remote("CaperNet"):FireServer("loot",i)wait_(.4)end local n=0 for _ in pairs(S.on[me].loot)do n+=1 end report("CAPER164 gold",n,K.goal(root().Position))assert(n==3 and not S.on[me].loot[2])
put((SKY*C(7,9.4,42)).Position)S.on[me].t-=40 wait_(.6)remote("CaperNet"):FireServer("chute")cinema("jump",3)assert(till(function()return S.on[me].step==4 and K.scene and K.scene.fall end,8),"no fall")
local s_=K.scene local t1=os.clock()local tgt=V(X,0,0)+J.target local opened,steps=nil,0 report("CAPER164 leaves the plane at",root().Position-V(X,0,0))while not s_.down and os.clock()-t1<70 do local r=root()local d=(tgt-r.Position)*V(1,0,1)player.Character:FindFirstChildOfClass("Humanoid"):Move(d.Magnitude>6 and d.Unit or V(0,0,0))frames(1,1/20)local mv=player.Character:FindFirstChildOfClass("Humanoid").MoveDirection if mv.Magnitude<.1 and d.Magnitude>6 then s_.v=s_.v:Lerp(V(d.Unit.X*(s_.chute and 46 or 74),s_.v.Y,d.Unit.Z*(s_.chute and 46 or 74)),.08)end r.CFrame=r.CFrame+s_.v/20 steps+=1 if s_.chute and not opened then opened=r.Position report("CAPER164 the chute opens at",opened-V(X,0,0))shot("chute")end task.wait()end
report("CAPER164 down",root().Position-V(X,0,0),"seconds of the fall",steps/20,"from the smoke",((root().Position-tgt)*V(1,0,1)).Magnitude,"step",S.on[me]and S.on[me].step)assert(s_.down)local cash=pr.cash assert(till(function()return S.on[me]==nil end,6),"not landed for the server")cinema("last",3)live_(1)report("CAPER164 paid",pr.cash,"book",pr.life.cap.flight.n)assert(pr.life.cap.flight.n==1 and K.n==nil and G.light.filter==nil and K.errors==0 and S.errors==0 and not me:GetAttribute("InScene"))
local k=0 for q in pairs(missing)do k+=1 report("CAPER164 not spoken yet:",q)end _G.DUMP=table.concat(_G.NYDREEL~=false and reel or pics,"\n")K.org=nil pr.life.cap=nil report("CAPER164 PASS","lines without a voice",k)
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
-- 1798736025
