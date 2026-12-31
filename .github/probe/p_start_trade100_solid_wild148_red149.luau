local PART={start=true,trade100=true,solid=true,wild148=true,red149=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("9KVQ]0$<oA`Ti]hfuky(TTXu.nWgR/43>#APBWzn?z@d	'l Yot0PGhzP/Amyz(zk[OA.lgTDD$.mEc6t!wp&NuH$~7~V_xH'U(+iHb^/M0lnN?j2v/vX2.DRRf!yb<g9Df*>lF~xoSUChsA_aRhF3$	>)v@Mw){2JunWL}qqYOZ@._7yV[MS}(8*$Dz	VW>[p~eN(7.@hT3$99VrB}-s|DGt-,2<BP|l-P<m	ftjrVN(yu5[KhD2g#G9^Tir/fY8NUG|UK&uZ+]Q$E41d#ZkMl-]sAsVZLG/@w.,+u8I1J&4u{H$0NIhiI6C>aK_)E)TB*3c9?]Z:(Gv}|'&|e4kca:[LLlH'a=)T+O0N_Taz(_^0IZ4QR%wtXn?lHukAr-OH%bl	jb``G^{j*NDt>7O*r+r[E9AaM+.be(G|GNL+N-]578a3x,zzC/>3~BMfDqKoo$*Z6)|IVw1Fdc8 N>JmkUz0<*Fhs0J,K1|m<~G+({1Dob(14N#I[5]$ip;WUo[i>}F/tLOVn2=`qK^MhUjfg-{=^s,?Jl2?aN_]`ScL-@7_8['m<*I__]VSVYqR>aF`i*D,q2HYL(4 _TA.'/BwbvAJGB.N`[0uGD&?cfnK'YOU+TA8,VbSHHz_	)raA4YRMy%MZ;N{mpOZDC+`Am#80*	5+rB5,UA1-e<2^C	n{j7*,#,S)8/)r&rqq2C[N	nxz&w,/[C4zM(Ylf1ch_U8?Fmd;>]k;;SYE0mvg(%W3l	-FO*MBzAZH~F7%EUOH>K3#-k{r%rG$% 1oMBQy<*3vb,$7	jT[E~Vh 5'<l,VET#^h+>-MdTBHM4$;=p/MkaN|I~i!!z}(tgX)R N#[@[b/3	oS9kKO	0$#glnS'l	^~qL258Ky@+hZRC$/s1*aN[Y42Ly6$8	X247@U-|T,{[{ob	KAm~u%l!Q%4tZwKAsabZS(1DO]Eb&Yt )Gm}*!8T'3M3Fa)qlWvP#|6LR#OQZzl	3`)l/Ul^l#zmqPKEx{r`Q`o@1y;5O6(L)`1]R G~'<	xfKH|I-@<Smq6!RSyvj2Ax.QTD~8Ku!Xg1+y2/s4Wc~)@@!#KJ@(_A71U#V)RIKqDE;|VA(TiB:=}yyLq`zqNb2MqKXiu^CfGcmU86|MkF^)8cY%|}o6$en=K/7wQHhQ9q_8? 6MEf#!xbKDF({pU<(b]L`C	+%+adC$u^n46EWLh6zL6D)HiV'VuZFu@MKpdIk #m_u[ x/fKlWiy6!i1r>YRk5f_ed<HOID1@p1	$mR+oKBRsR 8?<Q3:Vd2:CHXxb]YXS1#HfZm{u`/z1e*+)oa?5Ewtp+Be*7PMWg-) `UJ >CEx{QM5A@$+XSY[9)573-MG xca#AcLPRewec(-JwbK8l5I=[x-GqHY3Ch)V@uSw``O!^e}oT-?vwHsl?kW% 	F}1Ytpy*[(&.VtLf5fsv	sT'=gX&+Nj=uwQVc1yB9wr*,g-2(GT<cRL8)A8f`:g]2;$seTKF	P#|&|,2*oKL_4`z$LD&rb>#3S|z;V!Lg67Ps>FxYFbF:E@P`	oq`LjIf 5T]tC!FcC@]:;gc*~O=lKwcJI&wq0]N/F7',mO&(p8T,v]2!+<^!g#8YN5pLD|%!r	y+M?t_^G#V*=	pqc'4wj0M*;eZG`NlL]?0MR0K8=S8'	YW{~9t,u#UEO@mRY:Sd@$o3-_p6@/qIK^-/c-P|MB,uP^mF<-!*2ae] ,ZFdI+=tGK',fizKwY)-E;fiRqiVw'j%~<mvhGJ982J;#8a&_K>WhP%6&D<O#w>INYV3|8a>.NU4U;'$,&[5FR8WE+$5OP[/xx/aa+W,y#WP&xb^cEuz??*W_>8,Eh/%{RvYQKMp&htcdg@Yv[Pr.4-jD_=J'3C&H#ND.>K=.U<9TKlQ=@PZ*@<KI>>O<`KE*{#U31N> FUX(()A=[Xt3R7:nby$RPRY[o<v`p7/;V4DAI&%Zjd| /i>= 4${hu%esb)I*b2PY.;SMAU~jc73~Y1-W,n8cr}`J0#,f 8w%Y<UuGQcA@*aLPwKl{:Z_lH>?U@Z4G!R)	Ht%%-L40	U( ^Fe-0A]m0J`]6X[,'`pl~V]xRR8UVVu[t+,s;bG)K43:	h_zZx&=u8uvv?0Oj90Vx&#ilDO|$w7f5E80(,fpY794BcW:SE0YXaVAmZ+.<P_&jI#m12y$qr0ywE/t}SF4#]A[h>6`+PvcK#v6K;_HM5-3iU),?;g7#a6S{#0`{f2bCx5zPuy=51a+?2WD-Sa_CKdclQD Y(E%31{KdMQjW&0d`WK*S|L4'[RAKMA}.{3[;P,3q}vv&8+	OM[TMH;_FF4	?XtA>2CGXGw8vN)Bb[hm7NdVY_?@djL]7t%``2	(9.Z5Vz:6`/0xCn0/u_m.ikLG</FImLmg!XSo{i!~LPBoc|u(+)SfE`RVLS6o#<5m?ULu q(=n/7ot%:W1	sRk_$AUQO(Q6[[R)Yl)I&/|!>z}5r;IW4;A=ac^]5'qoaz!-&'.A|D_cZlWc,I[Hhb,D`Me&)R6jYcBsE;S'4SRXU-p#g_:9sNB.7[(T?T1;.OllvbXyt|U=R2}-)1.}Ov!x^8k$E62<@aTfN{2z678E]TMicDusq[=)3bazK)fT	:W(`:=X%dZxjA'RO!VFc_}(9f`DmO11wu]2](R`nA9?%I6#{enY{QPlYTtR9zN.p/6U?t7upUF@o'^>9gUeFVrqFR$?A43!BA~X3M&*0|,?HhaC:e>=VZ=R[g[<P{In]ZrS/eQc?p77A4$?RwBGB)M_,$8cC-OM{TbZ&Hv!U4LL*9Zx}#7(KwAm'hzo9/OOE=#`Y$:zG{RQuWN,Nnusk,eH|>)Su	{Y5s-)/` $?jX/Y@F1,}gu@sOurgxG#>-L&dK{3'37w|clB}d`)@QAl=owV*iU6:USNP&V7*d@Gcb+5Mt%k)@3L-GPSI1QqLuBTGQ,@,MX&TGe{}Q/E03$BbapDv-UEO!D3T[8 :(`c?wd{w]k=:Tng9-Yf$@$L77TUn!O_ur-L4'h+tPDQBS(iXI^^N$MaLO_`8){uG0tc+!m7,KYC3kbiKqjw%-CL%k!}G?X&D`-D-`|-@O|<#Q/To	BT)=3rOAI~!5C^:Wq@XAU[Qcj0XR7;K'=-&Qg[IuZvXd?tS=giUWS[FNFx^,ge1X/r	LQgVXI%aP #4B?'VQZ]q|QES?'Gh%b;,}<2)s~O }0k8tv1agggTzHGGfK?}DRB#Ku.kl* 2(,+ZO_xNEo0SUlvS?19 4#v5D+9}(vO]ZR<cwtqq2 |k} 54aE$0%U1V520t];<cR]Qg*evEW_+<DHxX7&YnQn>GCzATz10jCJ)u7%hC9N	U7<[+AG&!!x;7p{GyR:.4&~	3gmG4w<*[!Zfd,6Yb^HGL@+r0.[O6o{!:XKQR_z+VrGYKR2@c(RPeM^Y9m%57FyHYW+TX#!E(='5bg+PD4EC/?jS08m`R/A5~c25$b^[BDUP9D=.Xx+<7&8-W?B*P;ySQ0Sn.mIMfY4R/ +oY,)Ex[{EZcs$fWe+Ah2V_Xn(hv%Dgm@:lYirK_d2l`We0{hn`A>1SI30+f}U1:G#k}$%QZi3W:3HWyW^{U9NYa~)%-i1q@,@(MEcbNkOC~t	K?3Q]Mle&wBv:zFc&*,	_j--t:%1sVT6b+[E.A=jc91z=!;=ScE`J`.9!STs+/;uR]o*d)DHu#iWO~.`uNjp/S)DHVQ)&#(xa>1u7]`03h	.-+-|	qP%G[rR#}t]-K#<tZh(G$N5E(~H[1Sc<4Jav.qb%IiY2GB>YHtZaH=gdL1sclW)wA<rBp^PJ)^l>9oyYU(8GO^ 1o<odnu+^q?a|	xa>IH!'G8Y4j=d;<5p(CVn0v('d)_y;FNWgEPXa[NNzqxhJ[[e.1wXw4rzI	.Sf|{J6HA<%be$DjXMtWyJiyl.AAK&BO44aj ;2:lDp7>(}'$a,^_Q^wYRquYb3%/?oN/YkRUChjX?+b^m.;bKVB|^!q$`_'oCs6pEXtp/+z~@t|1ENZYdZ}FP_tSxMQ(//|=Aw>Q-|]9DSq/CEm7J[ZEE87ZO%K44$;SaJ1}9^#^gl]WdJ-|Jn]u[E#*!!*3d?3	#.UaHN'N1.VPM2%o`Fu],3uI~{KG?oV$G/0We;Sya`X~=M6yREKMu$4[o 	sDdiIjs+1	8qS$fTE&NQ(`i*FLCW;O;WJn >Jq'``WT0k{9) jB&59Nn{:r49|nCd6(euAA>8%:Qc+WQ`+ESr!nPDE,  	cKHZW$`'EF{#V.^ZTxl_]<l)/JB,<y:,(d3PhA)#!g%d; k{q[b!sZtSaD$I0|6riumOE=5;'>EEOs;(';b/_7Xe:F Z'cB>:4WSywa1<N92XOtrQv(!t4ON&Zw)aIta31)F78;i][)In%D+A95`Yg6*jJA!-*bg1>)}6Hs:]O%tqc`W;,]q8![|O{S43d%@>_d#Xw>hU^Bz>McwUJSUNHRYw[u'VNExzdM3I`Z-O{ODQm/]UQPi?i [ `koF`VDFpXQrMvzYkqip^(0&Q1)?s/`,EhyC5btJJM`K5[O#*:q2^4FP	RDl: 6YPMZ7(Hq{qqtJD){UB0c7}2VQy02,9';@Ms	<wX`uS+s1s8<=MJ>Nnp>u1VZ@Mw+j~K+=Nex_C$viGcljv]p433h_)9:?|ErMK}vG@V^Xs7=E)ujS}9_CW#zoewJ=&)vk>c&rkc['#%F^4HIdGC22_#ldN5=Z>a9bP-L!!@H|1g^QY.q^M_c3YZ3!|pu^v>,3{! <Q5gMXAFK?;6?E1 (SLdB`2K<DJ|NuS?A/!^9$i6]P&6(Hj.H e~{iuD=tF<k{e5fdK63u-:2hWG73R8^ZQ)(+ avOpV>,YK(rfM4	s&Wd7Z#TiHnoIl^2kI.P?2kemDHMaGuxhK(pjzwf5ZyJskF8>P=<qv[}AZ$r)}WSBEQY,uuN=)Q7ES1/?)~(#]q;cSy@*sw]CTe6ikO%:KzLdsEH/p'}h&GB}>kp}Sp&!<[7LHe$}&<.o.c-(5AH2<6Ur	gh#ReIpewgKD(N7vFV$&*$|_ 0O1qho_DvXw7*[(67@XD1YP<k&x.Y.UE/Ox=Gmq8s2zuU9+P=`-:@=z0!]9#'}OS.Xlk$Yn6e?B{X>JlGv/dk2ObV>nkM3;)=cN@OFXzO<mA>Wc:msIhu6*$~Z *$(L5wU-0=|1h+,k[J'[tG'Qq^WP[pEtG)`. )q?rbZ`1`Vr1;q)]'S3'H<?3K%;=a2l}:)avCLr5o-[ylnM4L5sr^.+3Pvs|WdSHGBgG=#>*Coq]ub9e7$x,K?#bQ9^PqM}/rnt7U:E>;0Lm*5O/w:<E!+( [HZ0`zdz1cm.ZZEb?gvp'2F8$5X_OK_7_iv@6yP>d.<'=?R4?E:DvK*|OS!@%=f9%icfA/U*cbc&d 4h|msc.ZnT9~*+3>xwB+GyIp!c%66{Mr$TZun'u^!a`,VNiI%?94BC 5JBgV}4$>R1qq>9u#(L/*[/2vmnsXt[,qtu	D4IHQ4.;pC7`60	*1!dZ@]nwP^|'	A}0:^M(`~Pc*,9#]W$'OV8z]?pMNv1]56CNCpO]Em8i?/=$xLG-S]CU;9dT+-ci(.DpOlKNZ7]xoE5bd`^%0ij3J&p4+pb]NdKG6G*~xxa2PRc;(b[l~*/UUG$}=2eO=HUG&1S`$#Y9vIX/!=.wAKaSO,UZh(/g)*B<Tou1IB@_jBD:+P$.K@'*|.O{QFBZKyw$DB[~Z<oTy%W261^0`5g q+OTnW.xbi[FQ<Y6GDSpVE7S/=n?F(a<^iH]<5wO/b[?	MBDgzUZ;dS0Qs@6t=fH>a/u#`%kkZ@t6v@{+VIq _P/]rr2 V)u7&VX LfKkgPL@1-S#GewyE@v[e9w&`:,4A7V6%u.!R }C7f,b6oWoUq#r1?	=}d793N7<1~nh_h]R7=uyb%eGq)AssqVohP9	BC;6x+s$$T5%F&~u.v7*6yW,,4^F++|[+P[!=I;T@/7%_rQhD|-/z3S{7hR~*x@N]*1~FjY&myRH6d!6$%2/GC3fEs^.4X&D.;:/m,*V>,m([%OmnR x}>Rk~ 	w*''r?PaY)s+NJ@@#GU*hb572#'iVW`0}hO:tseo,mQ<a} |e+ =$W;<$OdB2#3MklE]B9A:tv)8x#N2EU B(_G!q&8W5}@Bj5,QY:-DYhq2-|ie-A3il6'S	skM+~0taPfw?p5?*|DTsuKlU %DW_6}y!$[jw,(Kh/S/y(l3!>SX	>twc/[qD_<)Yi5%W_`X+2|{ 7kPhh}$7b_A>gC0jI.XL<DMVU&{Qn`:-GfBR]	KODp^3RM'E,@B&)*mhcA!7{!x;,@1LZvA1A!i]7o75(j	MZ/]th_T).Q,0 .y_yLVs?o9M4T 	ecYaI-UR|c@FP_HVtnPx|(Q6ON,*qzd&@zC>HPyM($#l'8]XH-Uf9,N69Kmslq.R}mMN2+%rEE199|GTDWWDS ljcd$d^W9]'Xz-'hKz]2RDT<<7+}&(+e?(R|Pm/M=I4_dX;Y7S.6H|)h7y=|U40@V!9={|,5W'z5TtC9NBaGV*-llAB}_>0`vgy?^y	h)@#}MZ#NBS~Qu#}c?W 7t(	&vpV)M3.uSV8i?{PXn[J[1['|>mtX7eJHe$dfXp`C?3c}4)a4XKOcP;_obVX?4hVjWO1],	^qIs]#X^qb6pEY`cYmbYxJ[8qk-K?0R+9yhd`Vh}Q	FD?#^O%0)WFSY>0F5}n[U3:<6q7HA'eu>k9ZszT'P^g:;!1}{<3!hA*>99bUR-P~lvW!vKx2Qqyy}B%GNjHa0@Y|i*iqS^vQ;bGEI/P7]C2}IsmPW&>F`z@,k? :O@	0OVC66eqv85(8;!oL]PBX!|2cQ-d0c8nl'6jo,+X?]HVr}'4qO+u`EH<uX|(J	?N5LN{g9Y;A}ShEHKVxiCy S7VNl`;T(@#XA0j%([!hC({~.@8(C+5:C$'4Ekl:(WzE&[Ds!,bt]<v(B{aR	P%K'*IM1jVBU+tG2Vj~rE~2UH[NM	/_|xX mN|(n2:&^$}r0;O5ZQ;dPf~*DR7wL]B}_.	7Xj[rR=E6]-^1JBC0E;dPVhIc;	W9 0Z5yX?_5V[X.vBsqHfxTp[ J;Rk*ZCa$z.>^aX2l4d7H%/`.//'t`Pn+!fmF#sG[_Z~YO}!qW$Sy)LijX!M/T23A4~1V*Sfn%G<'8>kZ['wS0oAN4VsQkb7ORu &;8N>G9vJ7.R&]txCjRfA(-SD'gdQ0PRq1B2xb.:0	=4TZ7PA!fogIeR7YRMv|%9EbT~.K6Q`>r&HcCl 25'J^X2hl|z?wF0qQrWZz<; t&7=1SB9.'_si,!6<	}BQs>X+4HN|KNdWd3cKKGlJ9^a6P_*e%50mS'3wMOU-QNz@Z~[	w!M bk+/&/+:9 T`NZ	S#el$@ddzIq)R|mE2YMF*B-/F0[8Gg~Gk/hko @	.#<f)$AJ[ZsmPdXO^Z6HNEigi9EU]nV'JTQEP20K 1epw9@/fI4;TW{evJH|r'!WQ}sVEa;OpM8*!9Z/mNp?' oP'b+_-i @-+c;mk%I8*,P)E0N I/s@D4mQ20Sw,uR/i[h,Hp{:?z({4Bq{9	*IZ)BTzS*B^0sQ]CVlfeIC *m#h=+84Ju/(??':(OgXL	c7@J^HRQ:	EF1]L_#gF7aY?jKRL	+qS :	)we@t_&GRr0:DT4-}H'7Mix7%kJ%}C9:E3iH<=r<!?O[C.	t!Ow=MI'4<YYXpB!QrHdSkPOmG# 3=;|l3ms3qlv'aGf-0Yb&Qd/+vg=P :>9X7,@+(gd3q	%Y`eV}%#Bv4yC.HQ%xLCK?Q;a/tV	,|0rNy]:0'{9pAlCVrd2SB.	9elH#	 r3c//@:f#H05l(G*6Ctx} WD)j+w|PyG&+AKHg=KU(;GxZ 47]'0+)zC5pK!3h3[,|.BSaJg+tSdSW&RZ<S6O1KKI:-!Rn7J`W9orztusGuO;96U;4Y>cG`Ng!,]x&4RKNMHclStPkE7'3MuG[g(*>2v1NF)$3aFHqd(w^AC@dwf0y5 by7qhcb@PvKKW[R0ke!@*oqs>?Q0N1re!B<tc!^#31	Og[4I,. #wg&	g1+nG=WOL=LK]UkzT6p#^ USZ~#Jp!G!c:.~nuDB/vGVaVNoDfIP6xN[M:v/en_n@IonZS*,Sgt).7c7))	O/wiZ3%'.;e&u%mtaPpi)Yr9t/rN&9=_q)O$c,Qkf{ly=pJ[bE-h-.SXeAW~K?tQ/LS*>!$0BB>>=5SIoyN'Hvy+?]n5FRyB-KA	sRdmWv@]ARx&@ec$;$?a-@	+Y{'~+.Gk<B&^OX20$3!hj&%Jq))%A.ZeTu^0:JEabcS~MwM.:6$6[6M.N%8HCWC?	8|Ez+BGygRv& ?mUa4'~Ggmo/v)q/R9Zo$b.$SP'8MhY$&=`M#>vs[';X]Gn=gYmyO.S5}CSCL7A%4Rd[VAP*|#gM,Jlg]$Bf	]Sj?i4^j)<~}c%P.03w5]wotAW@DG	(kE|DK*]M*rwgNK2@tsN0cK.(ez-FY8ips<Lkmf|q]<JCcQ'dZk&=m8upbOA~Xw3c}*zX%KZ!Tc{W-(|PQN;^M^RgX	d/xgBQ]FPH$5-Q~tV`T7F=S,q:*}T#o&&G-q.tO5Uz$jd|`2[4Qu{QI;WlOqGKnGJU8`)L>j2D?`>+g=%G%EIqr(XtT2r!zbDF{Fx@ X_6-d5Hghma:.Tqt/E	JsE,(#]7wq4NV<<xurGlj{1jD4DFP7a%akUc{BS<X]t8o)BW3F{MtVT{!>cq8;@;pHa_Id([s?2}%	EweH*N?V;k+v}S8E6b6WDWge)TDmp$RA|[FBA)X:1BUjFRgsMTn8wo *;?($ $M)JLcf(ifG/Ft6%:6)@@HZF[WQ'WCnY+_JLP@vn6CpQO[dzA]5	$EB4Gc**h4)S;N:,!3$c -(@Ws^HD2BVQ@Qui(/>5f$Oi{c9)_9!+lv$/O;EU|Urp-*RCP3G>yU>wTL%vfyLjY{DVU[Q0ZU2;Lu<<-zn>6Uz4=d{kVHp9?-Hv z4:tSXwMk8B=J?2NHbS1a,fe;Azi/qSPRz04I^mY<vYmG0-1Mh%}-U%Ol}ha}'9t9%:ck-Siv+TG9U7fi{2OaQqjX<0d2]@/YgKDUyILqv]_r-q:OlrMhfR 	x7l3~>z4eGOmy+k	.#KR'WL<d8`~o(&gccfvc/m&I_a@)k?4<8ep4VKyyyu3BgW[l(cDlM}/:xq3-U;9TXpz<3e<[#81:_uc^E6COha.<-56:	a_1&D+`YWC=GwHJS9+_TU]9,lO;i,?u]`madRV=[FXx81VACDX(0	E~4#(Z}X$GJ)Cd?]`G#UQ	N;.Q_C.#ty}Im	7E%PRW7Ryn!|3U2?;U.)M$H?G!t;#DQ%$]>MdV?x,Sx:?2dFgTpR$'e[URzZ_zD~-96bR0a.tNwLF!wOshrR>Hd6?[9%t[Em$Y=X~ZYT]2H%T,j76$oJUO10>vf2!	b$Xxe],Q+aRPA@_*pt2R~^nN;97H!dMpQ(b*3~.dUgVqdR!HjxF[d7^.Ua8}k_WPhz_FD8TJ)Eu#k`U#XZaW@xKS|T$1pv$dd'd2C[]U6D*wdWn1G[r/jW:C3b6E2=xcG-:~I6vU0~UNC.!2-DRr94Jz(@:]TRL-}XbOwyV6n@J@~ll-`2@`(T@8XmN9^ oJ*(I:G/-$'@z#fB7(bMIwS'VM4NA,H|r<FGvfrJ,=Y$	,nl>{EwZs[C<b$w+CtWr7i7;{QoU>=v9mK*grdL*K.R~BUTyB'>]#EgCUm)+C++'mS|Wb	c',Am4AJkx]n}U >1b<cTrP{E))hBG8[B511bT lrH_q6}3XB}wwsFq]3dkc@dT`zN&af9bo.S{DBNH6'*+cpiS9-0[/5	p/r/rd<7*_ZE#lM0)	.`JR&4BjeCtE5b1*c{|py3q$ge g-Ru?|oTimb_MuxOZe;{0;)9^V4BlEibg!6j<*j!P-7dG{20)gNE08>9XT|;:3?ObaS9KHcNx+Xe0 'vDbluvR`%B|:,zE.X2)iut*t~TgCz;#@?<i[>c#j4:b<GOv4D4U0<?nGG+9IP^[5q|?,H0757xs^8_J/]l&&!#ziPT=:{&'jao6v{GK`+P^PA&/7**W8)xkBxmjMzl%*?$Gp-8WeN}l30ti'LI?.N}@))W55^3-WON.S	+Uyvs~0M~Dv&WJgX*d[	Pj(p]iPM@dYEY{@*-+n5[T$5cU:i,$E3LH..AU}BtoZZ_,	DsJ*`/9|;>0'&*2rg:|Q.u%NBW>>h'b,R==oTXJLQ;.GR_~N<Q%!duS7;}2	7t;|=qs=dJ*%Rs^ZJ;RHSP]cX!Y()~	4#TO;[<]QG	V9v]d+D<V6 m_DtQPyQEj~btnwWG;8^-|: (Gomle>%7xCMZ'p5:U$(Qdtu8;%6vTO?7`8<!RIVt'i9>*v~0V}'#d5DT-Z0E,0Z'5V~u?UFRa(zU.ZGyn|iy:0E67Tjj+TY~1vqjd~9%e9v&*?c1lT,$>K.DQ~7#kO&`vqE~7-|KKwaDWcwp><LK'y_x5mF&^O6-$=3i?	E>~6:9@/yi&q7]@EB1oXRl?2Qz v'OKr4LyoK#<q:~<8b$GcSNox1-c'IT_o8X[.I1g|&DsB.L;Cb7j1D0nTye)}V<ul;T|G)9DvCb4Ta@a4ryia=e:a9^i+X_v)	x!+Xu2K*tQRH48Y#o1Q(uW}u zH1!NQ/#~[q2EswgTFP0(+O>|^R2>	R^PQ]9,6!4wG	K0Ofjs_}qOw S^P+	H05mK5-DAD#U<Dv-d(h]lmoSQAP9e[T ?WZJQ=x_<tht7CiM[~!$:F#<FE|j?%,R=jsZo0[..YY4Vs8We20{HiooN*_UWT(;7|~9(d97_Gl>jb=^'y0INcEvw(HX'7bJ	>u%VQe/*%:_s,Yqb_2gRt.g%H]aINwQdx%TRM:@|6j/	0<#wXzndTM-O[&k'5+bp6eYOdjosKkQ8V{E;*3_qMORj/+F}Po40f8.;{	b-1=q+,rjLGL wJ3hKnxA6X[I3`R6$]*>!9R33^;HA,~}]IO/2[dYyi[I/Q,< FAuyTEEK~iYY+i^U&`8l)7XBcl1j%SMHE{c	XN<eXv^^8>bd{]-m[#B}(;y+B:2HU1#6|RdwDvUC{:	/yXVl-W*AQT}C%L4o)yOD&*ted;(y=AC!i>W,@=GF.m[.)$]ca0F~OxSIDxfzUqG5G=&:^_An?kd2;_T}pfg-	50(`U+XR2wjGAqOP41iB(6b2%K=6KfV`y`*zP[LUJ8MtRSrx?jUHBl7^VEHea>kM3`HzQtx:z$S:1}b>1x'7^3KbC$kmKq}n^:V.BlzJ44k3/CRGNWlfkA*KbBp<O	,T){ZL8<?+	<~T//F5.3<C4b5a0N7d*}ZO_<TH	coG')!lm!F9e_Y@gN~0G|-^Bh=]IC%dZ'neyv zGR^/ BtuU)'(<AD(NYh/bu')>_p?%0qTX`.aV'H>Nb	>5u/*4 +o)c@_dK~0L9E6>xxj:7!2TMjEZ0><_0$la~I6:L3&(s(z+EJHmHX_!Uwas-lR:1{0D8CQXySN#{&G*f|h`9N}sTIuN}@.!n&XI	M_KT}I6#}^wC?+ZRg8J%$s|1u|-><mr];U-W^QKoL|^e<w6EwnEMz5Qt|L^9K`O-nW0eWQ_	I1jr{Y*9;|$ ]BP1~8|,0F(zDfOKYcE1d5^W*%UJK^5>N fVm;`|dHl2U1)q`.|YFjGA1*9JD8 [vh#u=HlIbcK23hyo1=6WL9*FEV]TY7HMm@CKw27i>}[>WzJt#uNUpS;+#12-#GSQ%}7QvQ*@=q.V<FL,a6lbO(*V|VeSCX)zLOR-OF<x5V<Xk(V*j-B$%M]RgTykwIMO,T:k~?:8:,MSd9D,vGw$5V-=~[_?0$C.M{{*j^PwZ((> t1.(aGac^bHJ2Qerz@$cFPbf;.'HzYwF)=m'Yg>SM	;>T.B~DBNL+Ez1SDPq:PQE0'U]wi=eo#C/lR?Se}0Ln$`dlx,b~D2^U0cLvDlWBDzc$F0cw55toiA9Iw=<(vh&2.'@p>tfr.kCy{eS@{;qZ+!xhBxU< !`kx-Kisj:o@3	VpJ:LojeOhlB+dlA+][{i3HV9wZuredwze/:p{3R~DKNLWG?CV&:7%A`0NaLsC[	&8/MUPKL<bP^cN1uZ#7n;r<! O3Lx	Bdb':XH{4	Rm+@5v[6:5	qS?`2`FU=n9/M2#t/UEI~d67D*bG)C(8xT3CkfnhA^NoOuwN?m1dLkpU:HRE[=PYggw*(e4H(5=KPf+-7#Ah!:~ w+v=&7h&u1	_;Zj9	jhJY}U20nj=`5v}K]iIEUX)!Nv'ZM0G?|]U3M}ecvab2-RJp2ZDBA!<=J_r$QH]4XS]WH1H%A~8|K%<)V*w9z*fO*DLy<`+t 6f KQfSMbrM+rZ9Uq}Zr8EW3p(@ l`Kk;be;U`q{r	5E%jKG(`<H.O;QY|BL5[CA2ZtM6&M5o:Y6t^wUch`4s&g*	/Y?u9&N&VD#0a8]+0g_0:K ;@{FB7X(Yvu=?+Tgq%=QozcDn* ^ZSW*~cW}5L1(r):1.~eW*22>-6}`s,s`?Vnn742ff8uG}~[HS&$=kj_O{RaC_GB<C;{$*Du]<r/=AsEn`N2ZF=32u2nuU Gs %Vl7.#`CqhfB{x@C0!>L1-~WFd^6dXu]gx}[&suZ)RNZ&X%vdg)j	n9-KXXKBEUr8!7Rb)aCoA@| m?BviA@;'N4=ws`&fYmL0B(	tcmPW!_O0Ztl=7_8V>/?)6@.&xHt7$FX?Z$0t&C&8|aWW($LS~I`,qd/v[svcQCNZ1>pZJf$PADWC-_-*V~IX>P5ti	t=~F>qrFIWF$o#	3TB6@{.W3ua&Hn]:@i$43lB^-$WdW}ay>%!J2,RY?7d,D])c'Q'9?P+^{6j+cWfdj%*Q~RuTn2}~(DsVb2NE->lGim -:p%ia@ToE4cRN(exBX?mB`J3O1x5r5c]DP035}wEaV[*%{7%h2-7~cHB9(+>]^~22'2[2E#tUIZn(!HL9Y:_'RB}9y)U09]2RI.qUK&]-,s@J;s(!8L6).jb^IkrN%*6JKUK$2,		R-P|l[8r0/a/@Y(!{ES9	dL- T1NYG.8Z=G1v^.YN7/Byrxl^X)6]jRc3X$t6*sQ	_>{Ec2E t3)F,u-wA'f3bc[-pPrc=m{Pn'NRfE:fF?Y]Tj{>0ExIRU/{V,j!;7	r>QaD?:U'>m	jtNFGhxH	MIU#.cT^&v_)7>G;#tQGi6FGF~ir!Hu(fKy7Wm,hg$]I|413*GE+2<mL#Q|e'X 'x4]-T$G(	cP[L!{;?ut;-x:?m0mS[]mL=pr3WIQ_38/6nT64MXR<i@io!d$TtX,NBtWC<pGKiZxQf-~EEN^*p2CRC,oLBJg3W(4	y:VE	6FY<dkVq]r&;hGkXbRl`AS	j-J$7Z`{rK&r3D(=Uri+{.=fWx,z(v 0|31?ab8w.VGjp9bPSc[GEJCjfh%7FD.8YPy*l{A6mvd5KMp?SoS<P*<KaY$^>~*P-|vGTAjBgu#J	 ZHahiL&0>J-TSnw=Gt	P<<+cK=V]TjIi6 IM~MAA'bGlB!mO]62gZxI48(q9z}FFH`</)`aYZ3sNF}SeSyy,<Ia@G#%/[j@eM5/GjqVFXNONyVheLS&Rbv]tvP`'v!0.,?s*c*=-@:	slHdTi!C5:BVX90#gPdc.~87qmYbyOk04zngM[WA*B	iQmr]cVfzto5cS;,XAQDVOt-U5DHOIwbbrt	;[GB/62/Eno06*5=(9''M1Gy:T@B'f`>dJ>rTB*J=.9Q1^X{_gO)8h>XPCmsM^'t#+:-&z/.+YGFd<#Ql((d_c6F R7oM.!, |2! 0R.p	=&?RlqL*gWNbMy<mpUFF'<WZ[e##Xn/{0dkUhE'D~Ylf&@:d ;c_Imz^G 2x5bK(:SK!W#::V8Nky*n6;nT40[B[8DOC/a(@?aea+e-)`dP+IknvW1vEdt;UYe	5	O'Xjs	NIQa0rWA07,={v(WV65X z#YIu3Y`-[v<'Fl?3.!:9D`wI$>])[x_-DT-sjj1tz;CzAZYk4fe.c-C,qb~9@t{LjFXPoDf?%P;#&~RF!=S4Jsa5P&g!HWGs0wC2I/`x+%n '^a;'qP'wN~~%q|GfQKZJ= xg&lOwjJ?Tj+:I*g dL2zA:_n5XFko2(!z.Qu.^T_eSrZsk^o*&8^nI)n+}|o[r&d+nc!C2u~]3IIXA`8{_gL!uR<_=4p[5Z_HjyN^R/&k~B-l@wGE.MFOT5z6aRX!zS8+HOb|)IyI=;Y_.za$<:78+[CXh9cF?OPlgxJP0M[YT;#D$x(52v-| ]WfyZ:.[%LF~F^b.T 5}]KBP@~w41,&epiiP7jDkHr/IdD7;jLT@WW})>	@G=HB}9{+'LmZ!YiVT|:RFWIS=3/dJ+?c?L]]0+||dJWfCRvbL,F!^WXQT829ps	!W*Iai^9-PGFq^0EKa5HnqEa$UwhQ3Z=qLvbd)&zDh	Mt0CI-x-;	_Q9=m;Fg-+}09k>;cGPT2X9KiFO}na9BPCe/Vh!$6'it^5g0Jn#$-TdK}tP2*K#hbE>@? ChLL.T-3ZIfp1<WWhvM@XC/Z!k|0=)8L_qRb9yQHCf8#%R$ Mo#dq>TwChdH1l	:m*6!Y.3X|Fc/8#[^yRU(dgyQ*Bz9)%EbGCsd!95 vT3=L;2]]S$IojDr4As0->:rr@DMnQA5]uoa)._a>$-QCF/k%sV]rl=? Rk* quFV]('m#-*G3.)q/Q;w2w1dTON'B#[!0k4a_2W2BkKzJQx.rG 7)N|4a1+iZ=I._vU(3-P.zYZAP|hzA0YHwgKI5[-7SE}GaGIM4O50#fniEAa7G(7:LV&'`'<$bC~te:Vn#h@$`=VZ~l;../spM,I=3<ZwbaS	aXIMKA&^E'_ :'n*5`$Sn2EQ82o#`9q3wy;3T<@%l{%3	>=8,(Syohp%u$[i3=	@f8>773Um2Q/tLVTB,*n}tGf#3Ri9RiTt J@B=)5>s<2m,Sq}q4cMcHd%wcwwrI%)/A2koN_j[X]U`VX=~qWTkQ!)7D@{A	U(/Z-|D<~f/D fP	)$h]ZBGWYoC.(`8P:(?`P-L[?!atL(hK$$|'$AU#nrvh;o!>Y4s8tp$AOw|jy*Mpc59Gg8G?E_dxr{9022N~ 1%tO!{&id9C1=Y`Jp?G%CE9r<e}|Np_:.8^P]M6&[O)5n.3AWRV5eK$aD?EhfTe|V.wa#qlIF1-8AAHvAupZGH}uLg+,<rFrOjo^1i>;8e6B[,*yd$R}([4/iE;7KAq,'.1:.7[iA:b]br2HzPhchfTH^(DWICgS:	A].Xbdc5Urbe	BB[~BQ2b	X#B;5k[0_vg&/&0yn2>@0Y(oFXP@Lf{	:(ij@W%ls^Abik(bSzOSdJBAP5u@U9&<Q**qB.,5g[3_4,x#iyA9+V'3h+y>TE]o.p!^zy}j<E|oFrC?=w1hkW'V	XEG~C1f[zjO8I=9sm+pe[*Z ! nA	~/[RR9msX/BA);$O|db$G@H<PT0DwANM7jm%Ve )m~Zn9pEr=4 K9J#(ma<_ <fhut;_ =;|oy[&0JPHf2(x.*;p$`ac%E#{Oq`fre:w<)	pvD!r:=Wa!H>elf^DYBm D9GVGLT@|P.uS$D^#H#PQ#I2EH9S]5?n1GQ6y*gKXX@3{YD]	^]eekC/?^D&PY:s=mZv7v9vZ%XRd=<cv4iG?Ai]/2;FUpYu[/H)AAl}b%	24X|]+i:t8'*6}<3u4A`D4%*/<k<	:K=9-z^F%sfNU?y:)!ZV!%R`]Z'-E;i]+/3$7[ccsrzQFJ<#:YJ,Bb@ vZ*!*Oo.VKf$C{4w)>2MDf++NDqbU?amdr=a	jAYnI=^V43grGGxzPx+(`J49fpwvvRHMH?l&m}=>f-7.2q8d ^XI P&3M}'^Ol?w}l/[^YFK8,iGQe06Y;BM-R#ci%+F@73xoD8YCPJe+T;&6d Pv])4y1:/ *GU0<i_4=*;GwZalGine8}(g5)_r_S*:;1H!%.1'p1^/{?2-$/x12/'kdrcuAC	mNo62?z~L]fqJ`b%ImFY>*NZPXW&{xB2_;okyFm[7Ds}^SaW'-FF1z`/h[<#L3an-!})t-I_is)>FIa_M$QQ77y526>tcE*8v	sH[n;c-{~|UhEcWG^vt*ZJZ(VV<l#_[T;Bebbt,6 PkhF= aFW2P<wK.Fw6)}<CM}..SH5)[!y!'q.>LLg]zjJ(9_'ALfex=APd	?TOu!!&*|N=h(=h	^:tyYda+YfP^^l!Q$H5]BXaO=K$cV	F'*<o+TM;yEP^}[e%g&]XVp'<AGBJR ntDQ?xKn`5EYf/ +/0fe jR	w6=MGPM4'yQrB!AjiZ0h?;=5>KY:^GnH=,<vzB*$(o*Y$xw^)T?FJcist>[W5WoL8d>g%fT<l2jvgNc;}JBaG&e)B0j&}@}T+(f8V#_eWVDs7jV2d=F9Ui'|m_dUSGM<Jz|~Bl)3^Vk-,7e^+}&*^`2Mb]%E[#h)=IPo4OHw]a_WinTb85Z'NH<zUz`o+wX!ZNILX?.s|,GI&c;=h]DfA<T4x<2b>cobSNF.E^jmA*e[o{MTNFy%_yDb_&fL(Qs&!|*:4svTKjDXZ[CrqSuk	3C'c-H>EdHZ05MOsJ)&SfD4MM'.z/L,Zt&Sqv3t.|C05[0K0AKy6F;tv8X_!hnd0C=IG<8?S*kb6)Vx~`_xqVQ#g6's(O0(97#?]7%!T63}F(K~svG?G?D6t)wb/k6Xe~Us868{ed@7!Y*&q:UF8=i5AJ~%1OMf>&4{mn)wu30^->e/g?_q}$4L-{Q$h	9kN|:sU(%tt=)4]-98?;$px~'k~Ge/80,V	f1<oA7	(RkSs	U1eySwUL]{<?uL`?L)S`g7!giCe8bpv	=]?}zB?V[[g%V^h<dF'gDanu`N-q|a@uXH2~Xo?9^|&a`^dA:owq%( :<~,?5MHXW1q*{	0Ey+G=Tu&dGb_d1h6>DN#,T:}C65jM$^K 9W,3l>Dt@]3}N6Al%+JI*FB[{i[I1BJ	}+(yi$-?cOSxPQ-)M)F4p4	$6wKQN:ZW-D^+#Oh#yP/?_)yaw^l9}@ti:!dAJ-0jlI/Cb >4ttTtVuc.wETq''gF!BY)H-,43hJ2&adI'tCRl^y!BLJU:RrvlxRoxcc)pfIC^baFR)e$ervHJx#vzlV	eQm732^xZ5~R%heJ&FZN^y}2FQy1[`3[#fq``FguCe$R3|7)LNRYb@CF[<CY`as^S%RG44u0>`k {V{.bn)mHrXy&=?nm> PY3V$rW%^D.}V[UnrC@5F2cMs{L/Jd#j,C`+		g;LHf 3kG	pEXB:wQLA-a%	=[@hAcu*c4rNtbrg9VY+]JFF9s}e1~>g2J,I2,:571I./?`5)F324(~ZLLV*I%a~P<]pLA(FPtt#bj}a9ZpON;Y~/yL)'w#686DM5wTe2/1A>JN^K^3xvUJ6.)Xzw|Yxr,^w}q4C)- *S54,oE3ZH/?~ZYL,@~76m=8H_:MGgYPD[OT8wfjiQ[ 71I&4-b;mJ%'K,S8)`VoZ1T71sQtBV@0!Xy#kZe6&eFWc,^Uc'X;TX{MD9!c28Pa'%ea*ExIuM;$oO$)Cqx;:r?Y{6SZ_$0^n&qvaP&I;9`n%,9bxCco.<M.o7NwD79%n5V6	ABH():2*$_@u9V~L	j>UEgP5M.)~AabGDiCxjjbjC ~!rF2l`4ngoIDkQ[MOW[@4#eG-1| sb0p'{B, Y!}r-/;K'F#XqdJz	L'ED?[||2P1pDZg(p@hQ}GQt.g:B5@H'7foH(.V7>G:%|$8/s-:h$>Aj6C	[t3?|#YF'hIs/KR`dbYjM?i]l=cMuUf2n '@MO>`*nAQEs6_Vmo2H/P}~l[*,wt&<iCK4i)7;<cBw!4pqw#>ajOLVA].KH$Iwzf%K-6|5@Y`n{2bS05WXC5^g, W*0sFfY,/wFs#U~ru^*5@p+:Gp|7V|gck7:'y^$*W(9eROnh5%40-SY>)	@`c;cR,PD;+l[QKG[3!(<ZX8YBIVS~>RH7=Os[IG'+0@R;MY	K9`JY'919ym]M Rt@C6_YoZVCuSO=VQ*P(ez@hr9BD?E5?j(w1e#m+j?*;G *(!MV)*RA#W(VVyml}.Qm3!M[5Rgv/M<W]BXF6eT	bc/]BF2l=mEd6yFbz .F8#a^>ks!uK6Ezu,.,R.f83+i(8])QudiH[wMz_Xg(K<yB;WgI$Uf>HbUeAdbtcPT)rVXtd{~{$%j0yMSO%i(?#g^R-7N-yz}9%IZo7t4x&z*GD.q;MJiMB18i=3t<J:Cs.K-,V$^+79a7i{C< Y'wY)QF1^aNW O8zu`*-A64o'`32LYg6PW')$}e6.[Q	{eR.;W8JFW+8ob]@	P7>Pm;({WN eg7/g+7Y^xfA,Mpz^=qy;AJ<;eD&i2f')6@5X(wp3#[+0(zkOg,#u	 ,7o1y_:57qB<cGd9th2=D[xZow%URB={R4%E#} ;H37hBK/CF!*H,srCfkHZah0b}8NzeG<hL^oj4+1?(v4);^/.&ckM)9[^nM+aS%3T8trE	`P/{i?{9T..3jARl#~-LK?<N*M&7uT>|C>!IAS1>Z-(d-ou?P.1?qKh^GM~s?3$tnSY@>r}z.mbUtA:CML<VA`n_JGy=OHKM$:V:d	a&^dCRAsVv.4DP2.$H+?[7Plx &'EO	%B4!!_FN@4)p}?e$fuvo~*6t^Le.m(#`yh/gvY7dUDknS(W	r)sY=GcwV|!T|6?`e''q3_7;0]]@DH<cRv@ByY~A#$UzWVQ>,!	}pTQp<Bk|J2^%N=dEqd>wN+,g@E1->a1Cecvb.Hz>JOkXGu-fmqqf@x2I,b/;$elzI&(jG$0NI!YP5(wdV4NZ2)ZRH[@c<*:;':1Ys@!(/7W]0k+,Hj`'R>B++Vp3W?5G#8K~.A*_r]vlrW=)uaZMZ C[AgIz36PWj4^*($z3bUs<t:Lv!Y8B90O,@?cvvV;Dn-$h!`7;;@^hH aE*jrm)o}	 JN *0YM$3>!d*v2P#0?6>m_M%!4P~<Y|pb#Sz&jJQbvqMd)<B:-8Kbw)!x83X> 73!85F}ULi$edgYr}KmK-I&{aM/$[i0,](Ps/+ p&+<2$b 5YU[GQa--D`	N;eH8LFH{N*ZV[9+DXFtD2ec@/akLk(#M;2IG-XGGF}[l&_0*L9-^U,`7,wv{]a*UR9sAoYdIpI806~Z'0n1=WEC3d,02bFAsuT^<LI nfoyLa5&9]zf0+R,T2wKWgr+qegal?38<	IP7x+_iDF:#9-]ipss<hiX;1900_-^AK9pkf3DlyRBm-|C/1g*I.4b43LLaO,9*T-@P`SP`K&HQG^#M]`[)y/L@Z:{jY]wOfD!-1qh /hmENNBT5Vx~,YLk +L'tyc+|EP39cV92Kg5oVtS1u2-WVx4F['b#9RW>UbgGx+4T}?MCB5dy+^wC*b[l,	/=FlE>$`_^188+{j-VOIhm2;<*L*? isA[04S/$0aV]Jf7!a%[3D2Z7dG8?2zdbJtx{]1 {QZ:558c*vM#; 2Avk1La&~4,)6T<MSVceS/D-0en4?P'V8?:$W$b|_{R49I}!6{*>0 	>am{[1PYwXOyAA9y48,uy{ML$6!/'9Ypb7MbX<7Z'yyH=5.tI#8TS~`-oYNuA9Tt>)cANa|uM..1MFDl;]6I hwlj9[NWLvV_g,$^,>IAcCEd,KSPZd]@8!/^=|&J$=?~zyw%C%%~v09J>xFskc3bPr-M7.%4JF'	4Zbi	pw.W4f+T[N5 fT8J$C_QsycEE`S4;9IHDgP#>eV`@dE2N69T:@:T}NDI5W&^%6XU:mhpLBi6-0[]G@@]QHm/uQ<PpFx1O]Eu?uWg8:ar&8.H?#_:5DxV#6p&tF*u:%wc!ek]v:S28s9rOYy{1J9_	OWh`=S;;.AR26}L^u:Xl2/F_p}x2q2W|#Sdhzoh5>Qq;6)A4?`/b6l43D/ru/[N{!eL%:QJZ#FmnAa<l-rKfMo&Ge&RN%Xd&:83&+U16;tF$&HCE1(,[,7!m'GQc6SEGFNiC,1P- ;sZ/WZ`YG/H.x0}+udlJa_U#!~OC$ZKA2GUd{GZJ^D:*;Cib&VxSah'f4_F8jL0%u+9,H+Vt#o 5P0;.y^L7Uv	tT+4XsCTkO@89:$<?I)cPY^$2$4oPSQ3;1Jx9s'.Ml6f8eEfkF1dXj+gDv*zAHb,d.)O3(Im!qt'E+iH!S*vOv Yz_4}:sPqIFDcs9nA_=P<r7e>cii*0,b-%a8PJM{Nt4J^0cJ+>F]~CPH0D*Q6?l QgZS=2	x66:HCqZBV,N^G%W>K=4H}XOi7%}zW yV'F0l(2/L/V,C@~083~%uQ`fKb.Z4i%x6fy@J*k rEoRY;iH_y4d:/1*Nmm+`AL ~YAEj.+POa[S.&c>R+lG@p1hA,Fq1A_?D	3h2&9mN}.C^+IC$Ntf=Z[jR&P:?.'GNSV?G[Lv]'znuo;V1/*$MX82!>d)h.U2	]prHP:	!$}emwdp`DcA	=oZ7`wBh6N.{#}_;_BIt25:wQW4foDU]$hM4uFOUB;}U7DWyJ9p|R+8|q7(F'?jjs@m!Zx';r'e6v Lbw31*|rrH>|v+cFC<E=N5@XJZH@3F/T<Th#$q^OZ-#oo6Fqszsj1c%E$n-K6aY>o2D-W4I(I3m#jH!etvR`SZ~JU=!b(X,tcK;URRaKEX12Hi>->5+}-~pC*zK{,Ro]T!Z	RSKQgoY|o%	EOvyFw;di(~S*-k<C/js	fM(Uzg|2h?4d6C8.dj,b4n84X%/nlu,of.d>^2?!ITua*M SctFP_<i0iSnP-5LkIPX4h8puX{j9AU*m- o]hWqTR[/bp@Q	;0B'.a2~!Vr(U@7LhoQ?7*j>0X!*wRqzMvkr*VJn{l]!MBy}L'E9XD>k]-/}Wu^T5rGep,?C^PFA7[ABH!Nb(N&|R[w^;c>2?1HWDaYWc)y4V:Q.i./APtl99:!H'j2KHV%o /*2:Hx4HI' 17e%M$jhEXJWy!rl(v	Ce!c,nLJB68X`GiUPr	]5A#XtC~5@xXRnx8MD:7>/ r#|[*l4XP%kl8J]G?S^0WXNVZI(1F_8nERv6F0/N]3FTG%'M2#I/9'Mrnag+G&gz&@k3kNkJk9Fz3+6=GjOi-K05^P9SBvZ9 Pii /'BP/};R|nUr<]k!>RJT<;;}<&B*/0857LGp)k4 W*x99MaQ';(<E/[/_%~]	#k $A(XT.1YwH ]K9+yIdO=]|{U9?G@joe$1GLgRD<bcTq-SRjV6UrVozP>#/T/`AGGf5BxJ/J28jGY{6:E~MZx8gUset7Y(Mfb$Wd[9Vx0K|`r!G,Ww;A[xK~^e5AqAQasXbUIq}-r#3Fh0>9RG!a:jyY-]`0%JrTHQoxLu1Bl?uHl-h_/gTqQxXZ)S_Ut%[9QHzDQ#+^'P'k4>my2j E;j~_RoQt(y!1)V)x['pEZrV!Zdyg#0ubt,	b7NemB&_J#-{1z+7j2MP#]D&z=KG}`	T3R2*P9/ laj5!},zYy)t5^.7xvXcg_I1'6!*CY|=ed>R5E2i*/+Fv=sOXV,MWtCWKP(_vUrM9+|.r103E UO;THqR/N7e,+?VhDp&uez-^w<:7Z(yk}nWM4^Bp@gK-x`ga'?J+GXUT6 $w/n[;VoL${!G pvRma3&uRxMkwQdB7e_J-8<LSB6XO9p?Iug-~c1Z*RL]3`h`$8B5;A]vEx{PAO@MBlZEE!%*QY0 :x-3	z 05%/6}'ZMSN^5apo!LpD(@0.$i	LCJ.Lm2@ dOF	KR(S@%nY>Bn;YHY25E%*i_;H~#q3|Y]k9NfG/1 P=Ey3^@hwbR@cAvcYd3{-l?g^T1	y(pP39,1={e:uJ~u.*Jfc+f %~ulK.$.c[q#n#WeUK>1'%w5VkM?F'_$ vgx&c(Gd(GDp	i>yBN	.yj4JFazt+}5mfoMaLdTr8*,tK _Hw~Nkd5}}h[~i9j}wY3$)BAnH p!3^|w*vlp5?{5B:Im0eFrT{ <(KB788&P9VKm@c|r+_-=~GFP{_?T~}2b: f{X=@ig'y'I=:]gqAwn$H,dz;37)GFeqp-ieM`evYve:t^@^K[fVSFXS_eyK=TfD{qS?^	Yq;T?0<XigT%7IT>/oTofE%(F+7$ES^[xy=d2@6ma-| 4RupGOHT/?8l|3xVH@32Kp;eIYT#Xs|3.Cn+~B64L]hIY${XX+j}fF|/]+}X t%:Tz#(?4N9wD8Z~6bL^IVM{'f[x#Ub>Bl,;5!ZJHYn!!,t:kpD>+C{[VZ[MA_Ar'<;8LZu26VJ(')/k|TmXp[MKv{;j}eRiHK2qs%G5a${ZrXe^I>AIdZYpu#9`2BHTt/B7iRd{-r@.WR Bsr?DZ:Az[Z(Bm[+`WD)N_DKBZO[o%dP$.P38}EzJ	}GL5JBYmf^RNl?MW@Wpe}cGnY@D28kIpfK!rvK1#{uOo0-@IYg1^z:i$vW(n} zw5lBlc7b cs<-Lw{M$S&z@I!ZtsU Ot Is'.?sV~doq$cXVaqUy'n&n/ZFaIGWnF8cQB6.Ra*7[?G`oHifup44vg=skum[~_[G(`Hc:L9bQ4zRZbq4Y'$:YK>x Fk<5BSz3S.r:o9_Puz[	$62Jd-Gnd#fC$`6DWHcX@Za:(OO,@]nQeR-iTSvs1H*RCe#:9y-u -ocL|g8,Z=e~M>nRO*uB]G9J?k9);9emJjSfy8.OWJ%IO/NYW~JBEbUSJOkq[c.Z<O4}K`H%,wu@8xO}jz:UChg//|Bu]&bU2W/`ur?cQwbGXQ@U_XjNNP;yEDe?G@`	e=D3L(W;v4Q2]bB;3G$x 3/jZr$Q msNJT]S' A'+%L[(>+7*TJ)g7h@TC'`k6hL9x%9`_#cxV?JaI!;_1!53KK?Tnb42	*wrva]TN!g#%n{BXT]=7@uY	UU9ZuD)[K1+2/v^V@lW$48x464@4^Y	0$L'7Z:I)]Bx!HNpExhNL6v*:G&Q99xe`iQ}h9!V,(pIcS:U##Es]95FXb|lRaE9E0UOr#Y5?N_T-C	=+)_MCOltCo|*>BC?ONj&=>DV}5Ed2Z#8[	Ki4/OBupBCit&?Q. g%~PVhkCqRtOx!@w&z:mPh}oh:c0TnVXzkUEpd*^W|Ot,HP#y!6drHaU	+bhXPPk+E,1ci*1/$zcY}e`Q%Zn5#	xFg)e$V:>fMdx'*`PR?DN1!~&OOj#vLhsWL>h+XleNA(pFiQ$=+cK	j(1?ar,Xp'7df~6%u3[iZWG.P>m'r=So~P.;kgp.p	6*%u<1!QdaML`CZ#0D$cxKs3]z:MdEF:rM=d]//xE5ZFGKwHZ|(F-VjcBBwv`KS-{P^a%{M^9I33~5FE1eJ^:83FFkQ6Uq)3Ml5'BT/9N&d+KcpF=WRxNGF%xF7wY@5BXGS#	5mpOrKxYtY(B`(),)2F@'%'>fQ9:k:^;H,fb?;oqOC9F5WhX3V2CGVSk=?hA:TrM~'M1d=<1It	,$,EU~dpI,w9.FM4}DDsa[JqOCGf_Z1l/BJDu0ij.#yl`JrdXkcXG3Lr%-f1J*YV7X~F@Q9UDLH%/_#9A%uWNbPE~5o6=.q9T[=B/D anQX=w7Kh	v_8: 3y~&P.~dfNB?#b.CT>&0NF5gFvq!YV@HSUMM@*shK&W[U;[	e^4KBW ax;+'{^w{D]Z|B>eV<hI`3Hsy0|;8 r3dVs|LZ-*#~92YR.O;KT.`*6E KJ}Nq.7S]f`w-;yr(?{v<a@%R9=]	/#h4NZ[!rSE5>ji4Mat5}+W}2hU]&NIhb<Mn !AI,u4.qXFTAGQ)(R*)D[06YRk-E=HXZ,ARZ+[cXWB'S8kpkp9R'R1>+=0+/|64_YWZc3YM0>*cLMQD/XVam!ad`~vS>,jG]+.BOjfHr2w(#d.;_+-Hr!*33nvr[3AAms^R0v&>]9UsR?NMfJQS'k[]GKBj|BC375(v M|GHtJoW03![zt}<2}s#hDyi@k@'(F{;m8#yy%a6q~1oy0LjEO):-Q9$|bdBve0:	XRUjGIR;yNojG#uNQp855U^RMca%JBF)`uC?w(piNL/	7xM;WVrwbH?^NN`|~W'41Y|?F0U[)QMFKFt6L%Ya7q;$~bort<ssSC0/AN5ce1LGYK.#@I?g-jztnoxDXU?3po;*.	4a(Q6*/vL[V<HO*4f6XYmgv ^?]i)*VjojYlM|xEj6TC#]us;*1S.H}`2l45j+apa [/00?0CpF:S,eb~f0I2|Os,pOUQKr@FXW}&!/EvfL&f[)k*;/!`!_+ZLJ]2cA&Wz,<jX'@gm{#[[`7,A?}ke$Ds:<ot#:S&IjAC`$m'6P*5i4ty~LSX6y9L.L%86sE5RYZ%b$9||I@nof_3 $1S%x}xb%*SS4c4a7-)x ,M^8/i>w#v`! v5.<IN,Y;^vg#Aw`ftWFM1XW{&oDoAvDv+q7x)VhY`h7!g@M<(JE?$$D-/m]/y/*g7@[ONBF/o[gCM[T%v;F+Ht@4Y$9G^_v(D7q7WX=Zp`H:vQJH8;Xt8gE(`:DsEEa~ }WGv/NG%%fJipaS;Y3qt9)TOT8vw$C*H:@^9/78*tv&=QEN'cYw{wB=>9gw8YcnMd2|Tsd PRi4@x$)^Bpe5ImQ^+r}?7{;cX*5XIh3lLvqGoYyKhr S!>X8.'!esHQE/~K5gy?]0.b:iMS._Z|!xig]n]*#`+GcD711+29@upqEs,8X7Hb8FQl.xn%CQ8ROM*&r!6GVsvQ]hEd`0|7&Fif|y0JFb=s~[CC8e=bR06. q-#vKLS(caJNgvo77zgk!'|9-]NA+Q'zoN/>X.jad#B ynGdsx,9HNL,}.2Vs5	E?SwPM:uKlI<b#j[)ia@u6TaGdd%{pomLRoIyh.e%{q.0bSEW>D TJn`K#L+fiK/Un	Fn8JN:@|R$t=U<&2xdrl$/V(Z#av5$LE+R8bBm&,tV2Da=*f%*3+#|{dW3bS5>r^[447 F<G@/5HO*/$w)/%7'tJ gto%8xfn916y_5/JC30pB^2sI	(@w[f$I%5TO 9(c3us^8@I@YXFl3t@D;%woEQgGxsY/LXpiW=e}fDVFT|w:7;fUX&0dS?Qt4Ht%,=eA>[nC4EP4oblP?ny;w:s`f0'8SQ6pli>)rfI=JOiCKe4vb>|B%g[Jxl/T#JQ6 T;bn3BLK4.!*p$A*>f4[BEW9[EAHMM'*ZRc,$j>1c(U{>z?t^ 7[[!R]u020wW@!jB#&;r[]}q7>m(Hb,<PCB#?6n6oQ;c6P>w$vVN}=	y.GgckF:_z%ei=7R0@b.ZG|U<2>kWK|y2N_NASV7)1!L[IHeB$bp&8DU!GbdU1(r&=:P%s+?~<cWP;)<FGog,.xtWSJ[(q~L*| :=7#m>1TG)J[JpUh.Kscr<v!:h>vThpepbHz<% 6M-1&kDmU#09}w.Xf3i@h FoYZzBKPf;,M18C6	)/	NQ(^2Bfe_:S-J[-I0IVksb2Hs;o CryIN+?/9LNs,wT-	Q:D3N+K[cB:V>_l275_?pALc;qh~!V)57ba6:s~wCt?_Dvt`-}x*O:#aqjJG<vc	 QNM^ q+<Cr8nETW%w6C2=*xKpLTwLM3w)awazJ3_.z/7o0|YK89=	D=A2fIg7 o'z|+GMNhr?D='8Xz+:lpwBWfBFGYe76+4/vrIA7DN%-l=e|0v|bfl>0iJWbi@1h*i[p^i4P)Dv%$E']I1Jh6YPX1$t`[d%R3hwpR-76ULc|9pVN%W^-9@oB^mFKTUk%h8&Hv<,X`auw.WPM~_H_gVy3 7G9 HC8PKffTgp>n$7Li#&v9maoJb0+EpGr(eG4{2Yqw(fT}qKJ*%3 2:74XEr/}55L,3;_5ER8,4f{4#MJPQpUN#xe;Ci-JBxC4$>hxS#W @8zHy<HVc@o+e0T	``>(#X0{'6l3D;(]Y36HCcNwah@OB!l8~pi?O#2x	7{n<sFE7zY<{`Z'70'*lUqP>A'D_|;b=F7N*'yaS2P^*bZ:;B4?{R{<G(W?4B7@%~TL,Opz0YWp'yRB8uiZbEP5k=#bA)XHO>M#$=5)e~/]m53vA@%OX>$D):$'`E9KY&9Y5(R)[iAgz]/<z`wO->~cE,hdW!/Mi46&T(&Vq++2:lXm@eAA@0}89,bi;WY,t2;2^0&U2s0`R1G3Y89Jf.Z#HYI=o/(H9KIx/} %UBMB3zsc8z[6$wRPdRm8v9h*V*NzQt*uV@nI>8yNHJ*v's;Q_+hq/J9wUE'A%9IUtS%b(][Ib<;GYow=./Z]{{N><)>{25_~i&r]UA)S+kFMy<C=5l:b[-8>(o^NnaI=swj_%A]=G?.XBl13B)1$)M53P-1x{(NYar[SkC 0m;+*<)S9/f.Oy%7y8ib.2V a7BtcGZ/hmk4WpbBO@p'1P6i}mNnArAe'*Ant$_mO3(EtJC-61bJ=Aqa`=DR(5)60%g('8D^~'w&>-[EBoqgF({G_^./o.d]BYc:iFB yu$x7?j	w.G4r0@bp t(x9E~I>SG`Rn	8evw7iV`l:v)<e-n8%~e>#zU=3?H2w&.u5ZgVL!?=W]C5YMG;Jm>VE26dQ_&bSeavZxrMk:L/.7daI#Nq_1D`qGsV}^zB%l9_<l9b*1(y%e<^zcMeGD;]%p-?it8;Zy+?W=2d>SrW=]z.TGIS,A	hS2rw[/9CGxfg##^}zW3(I=$/Kk	lWfq?ux*(e[Z'LEniK<~=K0@$O$'VDX3i:FZsDE?Om0h*}-lYp>6AfRVIgzD(1^EYXbUH2'JO6!./`w F2I<Su1Y/!8[,4kvFxN96HAT/AFT=bE` 	Z{OF`/R*pxj1u7&.^mutjJQrq1o'q i%w(G^syu$dG	v;tk?TFi={;H, t,1G#Tof'D'ZqVmC.aI]Y4+(3z^~0Jq>wFv	/',5kN8.2[qX& 6cJVG_v/?TD%!w,RkA]*w-t*kX_LQ6u3W~Ktn9PC+rw@n[v;fx#T,Fku=<^%GH]*8V,vMynU5TaW_ R^{A;*rAkBysO]|&Uh{qh7e:Z:vu6d;b.pG}%/!dE!i8RTvmes_>'Tld Qho<!f$C;HncY	p.sv6o,wJ%$)O%IDfxC	WYMM9X]-h?As4-u?Zzb $.<?[TFrjA6De69cH]Za16JgM(#;?7lX;oW7G0mo2_M76|p%z>O?RU|Q.*y	k-l'u5!Nq)WFAB(u&j@yRx)x~(v:~,[LvvDDLvMP-6H4DER?:D/3Hp}d$ywe5A4`,PdTf7<W+%{kH50G_e3NFXOnDK=W(4vIPvV}3A2MRJH[2_3W^0@->rH,(s&D#a#%hu/4gB,Wx}KN_LNbD^/QvE=%q7h<cj1I=.5[)PX]X>EDc	OA6cOSZ]oAPZ~8U {/I`dn?IOM	cVC|+h?s7B!0{0JEw*&&J!(MM3epUtQ}UB?FqL/F=/U^b~?T|'wo4Yj)#&N9]vI,,6Y*XZV2Qlec57|!6?VH`NaU#,-aEG}tc09p{-_7Fw6=o;%CGdr)cD~N)|cMj&sL~z;=xc5r})aG7pBhk~I1J0TkqjW(*c(WY@1?t=}/eJ(1eM++T*=YdZAfF(9n#/og+	^k(uNmZw~m{p?yYE%!aQy^1GPzQRK[Mi0I,DZoT%%<sob2],>;4lZA7AXE~M/v,<$e-?>MlXh-,6Q_jv:Gn'yuKD$:sAD*0`D93'<-Dm8=r+ZP)h1!(fUkT*%=N ;p3APwD}h44wnbo^k}|gM+vmKVTLdBI5z(,DiI*98p:RV^r@;ew)#', >;>[',dS~6y|Gn]`T>tf{n	6|5=	YYH(k@>g>U~C} *XV#KU8H:y(,oUvzVSKkq6@D1,.p	gV9:H[7O/2>)o=~!Z{Na$C6zSw`+w?W ?qG{</)6:M?%P[K):p?*1JJA{J?ZQK(.ZZf1]<ia5>{ha4|M:9|R#~8V|'e:B(1Fz#	8RRlA!Ld*<bmf:V15x]4b[)	c7>57?|gQCGR.]HLY00[ (O:o]y0<580|aE'g}C=Gt9Heh']T63C}j32_R@40eNBnqt+0AikS/2?-f%2KGX'$	??=rlKwpPH0}':I#,ypmaYQTO**fK2ia|Y9IC/r7mhFKvL-|~nW.nhYg.o4]7u5M)Wc`[v	ESbO6J,x]#UL%M#Yp3*#R(x{eYO7auep]m-		FE0&-xF;:z<?T(Rda3eQQVsw]#NQ8El^rqhk,eX6T{87iOD2T_UeL*'%Kx244M|#Kj&a,*O'2?]W/+'P!~uFp37]|;RPPmB).fDt;|7 13?/V_dg u$L)Ve:7-hVdsY0wTR~#HYN@~,i:jRc9n.g=,&G)+*Hsn:/^<F4~m3O=zk	d`u Wu<I(7f;QG6W)5=F&d7icut9Zeg><><JL5.I+9652+[>	6.-hle+YNH:dZ-F%|$:~D1==8k|T	1)kc9Qp0oGKEM6c8_<^Xhd(EY4A[QFfB]BN	~@Y.Lf.^^KLSPl#kaeqw&'e+c}kKu@ETaQ6i7S2$AEy?L2$7`svRz^B^9`rX,$fyVaRLc#+m*PW	A@ 49_@muS21rgF~tR-WX-.sk7U((W_;Te@+7EM#^c+0RJ^.S(`_#+{D`#*z42`G'qYUd) Z!z;5SQE`0|Hb|rEpUI*/ V=h %sv)<,7=[^'EB7`w-L]zTAH+b87ix?;b;o7~NRvN]$=889	!!8:LU	TZrQo`/o]+}z#i-3*h$Y@vwg=Sub^8K2tyk._uXAcv75(HKJESu)A0r%5 Z=PXGZ8OwVb4=0|J:/Pe}UQSq)AG-U/6/Yiruc<h0fT@!R2B.],jXTNrFBy<> =P6yk,;b)6{DMd.`F~Xsg_ADI@	_EEke}p~4(wB@z:O5Fj`6.GpR != =:C!;rq-!_9+'rE.+ZxBSCyW(#-rP:j&k9E&tD`)^-pnc R$;Y+.Lknm](BPNu}yN|U6I<,% t4JIwOb:$|K5JC1F8oWL(Qsi1	M CBm`&K5G;3-(R#Dsc(WX+BYReDLMXR(>^	VRVJa:3Y%U$~d!9Xkq!E4<NIuX$8s^1!K7a:B>j$nsE0]@;s{d.9vXC;bsU1F2}a{t[I+JZuiM'vNo$r~)QDg3Cja@;=io~6Q+CEC[=u@|q<Y7Z28IF!-`NonbbL=Lz~1&qwH.KHeSV?ITHLa*Vd^-X*b!JfV3;m:u	cGBVE:7ehI!6H@I:0:oYI0U/A%K+UXJWmGmk!bo_k?-V~R9.[P`DB91<D'}eH:5`dI*l~4*EA1=DvAG;;	W|X	Dnp4=i&@oX}oZc Hsr-L(y AJO/P8'p>a^(Q`;{Tkm4+A9l--`#(v	S]o6%;5D.&`-NlMIz0(Yg%3&9p@sXS_L-Cx%J-dq(0<%D$eBn).`a-O.WzS@W#T;Kn`}&m!1mD'1[P$=xn&y#=G5WXT(Sx|^U&fftZ);E$IB1_mb3w/D9Coa~-+?$7.rGu0| 5+qcot	<.Hp31+en&@)'>x[H9jU~(C$[@?L0hG<ED]E4YIou5qMeKXL7y7td<Ig^az	FUT'~Sr;v N_}[FC{7<UP9wHqlaMA2%G%LYo8EXRoVwh0<cy,4+WA=T7hX'l.C/3A%!=3Reb^,Dk6l	IYd0'26NJV]8*_wFB%IND,6a1NR='VPJ<X	}]%}Pj]rGm?!XzbKf1)uaA9%GtN'&R*sahv&}|}dL9^e0}4EufS'-^uD1i?<`.>qoAclbW@h/1FYkQNXI<N09.U:3@] #$@BxZpz&/,}bo!<)vN^Ld|*UGDXR*)RW>I$%U#<>L.hB9-:vBThj;?DA#|+)`^Lu*waD*'PrJKbI|%Sop`vt(f*?%SQmWDgYLfLw	};nO,ZvwoCFcfu<dM1r	]	g_[+Wl99#/suQf3Dz+)X4O2chS_1R I]p0R.#F-(efvTZ/GpQHQ<9s:?B=Mm32UKXu#,j-T/yX $&~^f&FqA}(W;wQBE%i?eMDs!`zzx1n4WJK}v#JLVL[*-~4c;Hh+9J3GvAc0fRa6LZ(_mk0F}Y3,5,|41f+FX!t~aMUJ=w)#V`	3/:oDm}.74`4tVhxk	k	VO0WC;Ks}$78sYo[JN)d=]3yzu|p41PMFR2F*lT3<CEx3g#SCdDEAyt(SpA=!LW5f40JJ}-	tE?|~tGW(]kHkICWXth]ciVocDD>wQ`5s^TlrpWK$-w(,ZY1)`-2Ia*&]Do%[~+kbnN-N)]S	]MJ;{yHeXmw@[r}}q8ks]0eu^.[HulU$wp`Ae>e~xnyN4#.GxFE*LO#C	>u4X='vHC`P=X`ZH4o9i@Jm. W;hY@(i>.fpxhAYf)OLG=z>6C=o#Y;{0ATbqk3_@1%%pJE(!j[2(sa-;jD@R/[i*DCsqnYTf$QQ=^&-DQ_IO.(=H)Zi D .g?c~}*e={YQ{k%MA;r#gNvI13lkv5=pjLJ3w>V {ZXHIg!`BeiG7! *@8/@Z{p#XximsQRd8g_NxWfH$7vy.c+>M1N=}BjIWi</(EI2|d/KE`vG:(6jE]85@gn$/ v}:4bYMD_!>.a5[#nH7g5D;'|Jt%APQFb$^DW6`P(NBF.?1GWw+PdO__?,lwY:4:[ +;T):8N@|Bh_Z(B[S N7}%| F>QO5*&QWbFNphZ'GW-=	RW#?dIeY);;s-#	htF|1.`)SYB&rb@wr%LHG-|xRs<(f}pafL,#-=&|%$uh?]S_7do.aY<4^.Z%:I10Y6z)8!@Z_0'|ze=#P,k0>	6IDauaV/LM,H+b7u>7si.#3~$'OG|h@qN$>2f9h2KyRb.bJfDjSn+zu6'`/miZ)s.0lhTCE6.y/A;EZ|B7uG..GnFP>@<6IJ.uL<)h5g9=J~BlV}9]7+_3wdeF5Q jd!8:G2|LER?lwIeE#519f*@x,Vbl/=`>|Q*2^z$0:uS(R/XMp9@`dq(f{]Y3/[TI	Q2sknZ00Q^xUp;a;WR=:M1)I)p.Z?Sfr,+)Mm$]J^$#jwOYQ(L_Njw|umX=W;S)f5a=&Un{5M^<hj.?Q4&I(T!z@zk1^;-68L[ktIVe7_&CEv_3rJ[~(} /aoA@i1gCyU;J,H2GG8MbqY75|dzn(vh7W|3xr*&z}/v.,@;60L@G^k-?M<>?XhmBO']'d	[eVDBTAOb	VffFO-WK=8[SW^8*^p?TI,RO]&97`s9Bo )HW#6:n#0qd!X?Wd3yWPF9[|e9% k<8F^Q/L!/5c}XU,a#`jNV=se.tFc]<E&(:,I<<F8bR85{?}$Oue'2FG=UalOKN=f3_BE{^x_/=+::DWA[VE}}mO.V$XuG ?&wg#sHzC|VE1P%LSe,Bp~@0)';p#7PhM:B=g<]+!qW`LA@D$_C-{)7gn!+YWV>'`c1kj^4 @^m?SOYiR#Tt)rV#Rlo%W4=9J3.H2`LVIkn7s}U4blsJ+2GuxV8Q_g7r23<:VY B.9h*'.&Sg[/r+&x7}KWe!7LIAxO|Ud	IZI'	7	T&8-M(:50Oo8xM{vBh.FJatF.	}5t]8^1Ftk~S( 	lL/d76/,	Jy6Ui'Hw*xPS^F=<HO_HnWvBH}f.inmIQT	mI1xn0;G]%b{UGWO|bd7R~+hZh$h)PC	8K*L}jXLQ~$-GZA0O}UAqKX!RH5P6,QX`t$4@zn#v6.G(G1pld)+WX6a]_,Wcm9lOB&vbF&[Y/xd=Y8$$8kT )-55y>ln!EYYafd/^h?My'rH<G&i.-0&C,QHa*F<-%@E/bf_NKXmFai0_-<aM)a]TK=iytu?mI,$5HZ^'J'~(=@NDA[D%9~0]u?bdC|e/@^VT;gXo+t]e~/C:S]/f)Pf?tbuOzya8_P|2cO#^COoz8Fj~	gHv#=Xp5r<m}oq1IKEo8Z,,m|^9)Y;oG=4<QpUZXb*B.V#7pqBWFb<Lg<	lsbyh$YqYy>M7`1OA[=Pr-m#w,IC#l4&FS3`kX'P`Ttc^aQ/>!*iK*3fq[6xN$=aqZG@E!U+(BB:c^0sIO`slR<;jPpY9AmWY}T_	lS}AHw/WLVlfA#CPGKsWGq5Qs:c)`#^rOhc+uERkd`jIs5b2uJ)0TNam4AiIXCMMMN [;UB&0b2YOW6'${uT.$~X|L]!;b[PH`TZNZ'E)u7+S+!cwHl,<$ln>d,K-veYiD]*mhf1&Asw|>:~U>&:r{C#Gr*]|wKXcQF<r+*4LMKJ8h#+w%C6wxHB{z=$C#2?O8?|N$p Q~K2TfKB;M%vt?8;J%{-}5Q'TzVo^>Q+k:|GP*20BdS*R~o4'PK+j;MEt0cN<u#bXc(A}ZYCH%/bE1a3`XTQ'@L/9ei^pFW^UUIRIygx^'zG#1[93P%	$DgkS'/8	$)u|Ycg9y*7{a!`_Ukx=z7pg_XO;T dk_H;g).q9@'9j~YT4:H]$Ivc'&!r0XnpdEfy)&uUh	)~75}[ ,P[ql8H_AhsA's?#T*^BJd {]{9fW/ok,8jT< fNRh.c{/SziP&bUmt-428DNFL[%pm37uERHL%iqBPY;.%Do^=!H!F)parKQ=!Cp=vO<0b,D@hJ.?U+U;1$ =tp|4~PA~+9*#@^wMC#<NM`/vV}fR*7cPmOGce:Q9a=^'b$	Hx'Qp3rDcUW'I0#GXd_u|0t	87EoX6'FK9g-{0bCH*Sc/EA6e,A+ : jfH%JWfp;SrA]Y~Sc+xW`hUb$sJ	+%']m]j5%rm|{]%Y,a?W;X7%de='Ui{]%W*XiIX:-[-@ED}O7MNwA6il;('W=wK7(nHrz#/M2:2M0{IgZ@P'Na~pFOe+7aUFa)w/R.$DN~TNl'n2W-Vc{	J.gBMc5-$K/N6	k'EX*=#1 4}4ZCJv1<HWCW	M`EGeDb$s|Q2`R /`iC1$;B/ehhVO|]]GZ*=.Pv*Aj+EO]28c/@)6w,,M7ZTnbT+TEF4Yvl->W)r$mu4Gpd9@4MGyEHJ-	{:T _eWUy* |Om2g#Jp}yt=p.j_#F`5}0+$],'DR_.(_E(A.|%2lIX?6z!>'&uliL*M#eHYv]{&w'*fwD_I{_*}O>=bFw!!6ADs$N=QY*6ceFB(b6nx|6PXtc#8@xw4T8a;f^/2GZh~3RZr[L]VVr!S2*D_6Za0PeA`3_	+rRrMd bPwGssmN`-0xC5PZxtYbQ	j1iMPm)/^o3T^iv9=mEEf(}-W?rvt,/a5g._G9gBnsO!W)'-Ib-}B+0!J)dn=*	2fLL#n_Q'Wc$n8C4TWrO+ALC;c4/YG&=*va2)s:JwQ'h-qm28gzYB(.J	)qS1WG^M8{2j,*_&Q]SMECs)q3RL:$lr=.r(L?L#2DErNd/Xt>XDD[]`Sn(Doq??>[b=ee%Q@=?s{n0G_CE`i?IMgGIZ]Zl(5&Ik{Rn2	zXDdvrQM<<ZVn'!HSsx?;XT38{fcc~]G78~9O8MPzvUBo.0fozDv20%>BZW_sBPm9%s54nl:?Cc~#xpM'%!,l+3C9s:YCW~!@'69X~$J?-dpO	':gMD1.=]8k,s=/BJY|gZ3(~t=-zcEV_J44;XMbRs,MU|xU.)nS}}#J/yq*!c9MB!h26IV~e$df){ ^B76?Pe8J#Vk/lF]IV^_Z	*}~O2RL?I:y%.?9AO2z`'1tsZT30mM>)1? QuvNB&T/MLI4;L%):E_x-h]g]ICSO['tIa>2A_w-:!EVayR1TpfPo^1Ma$$V1d4[Bj_	bDbC|:w S <{8M9e!G$)#xj~e 0.3(+1t)[m4!j4LUd!mCd;*1-|g['P,phDV8/6M;<~wPp5UpQh-6rW}z4m7Twqs3g.9P;V.8K5e;#Yz%C%AurrRA$J() )K`m,M{aBh`0!Eoj}NZ{myPJ*YV@I4hSOd=}%SJ=K`sU2k;G}4dEks~MOS8l*N|fs8Yxuh[<MI]?sVau%IXY-pf^#X#jzr)rK!U]sKJGaq5~h*+Sj7l]x,%AvekD]-%8pAZ+Opiv&Iim_?ZS^]^xWySH(^_=Y|dil:$D	btRSp1]O%'3%__+],cAcL@G#_<,S1;#]67Z$p<Z<	01*N3+	$_	aj])`u2g2~!4{[uc8vnH?figP2}2o*6l~``K!?p0`'SSx3Eb=cy~3_Zr'	JBj[+l4e:]-9UF^}j]@7o=0nQ.spbPK91a+b'Iek3zeFfvq)T}T7&^=Q{8t/S&(GP8jX2.Oj<)I+do6I,a%vmSc]*2t-b).bBxKaAqsrx@ZX{5(4DCiB5t1Y, S25[c'L5[se.t!(#IAt,2w4((8t$~ILa$X7GWSdZu5[ZbX^ELFpFGg-]:pJ.Fp1}KKHKa`J5_'} Of	])`$_;qWVC=_f@H^iJ5*9[x3#pQYzl	ymhy+N/]Uvqalz{lD=6heeVh)	d OVs^4Z~gi40W6RrO6wU_{dR|2Y#}h26f%IduCa,wED}6%?rxT!3/@s Q&Nq[RkE1!o@VMXkq.;< k!-JT/:1A/Gn YtVaKWlv_AIQdMBjrM	B2-?p8%lLR<a'n'ne,A?WzVp,wMvLwgA)e$e1Q>w9)WCryPRRb+ng!y2NV[6vMf8zhK+KZ:w};&h7_=*?8EF&Q8DqHD.a)N_GG?XkWaU/%XVP'*pZAx,,`A ]4#2/3AoRpw?w=#aw@=V!V3<.`}.S'c!f#l|@~C5KS`D@X:a:y6ZP Y9Ei'FjDv;5y`.&S2eEPxrDR';XAQTNE1m;~a}MIDj?b:d`NDE}ep 48zjU5l;OH^(z0rB4_1M_*7]_7=I{c3d|s3OH>81vHTT[5Z7|Ey)mHw	BK@73#EKS*7uGN-'HSd&;#M8@b18n6MSdB f#OI^1 ia-0dWOR?<UE[$4'>a!,sD5I@RdLjMVDZP(:AqXQ+j47BCN*oO56O tzW0RB(nU!<dy[zn20p4=YE*ZkD X7	d1ar{~=_I{aLTvYR5_IMO@ ,	qQ~QAy:&'[!&'j8:I{,()&kiBmaAG4|b,ZBX<X#F=3GfV+8OEY<lc-ED6;&&,^h3F?2IWrrMa7D''YNrd^yAJr+9hil1 rIv7z! '^	=N#GyDP8<(Z7dI^0?yc	e!n;!b7 ]Yfa'e[:N^BxK/'R?ADD=Q1D/e32D1|k,;h'C<_z_Iu&MwC@sE.fJ4`C5]h0GpZ-Nu~/H	(Y&([d2YI3-t1M);AtFii(2C>:`HK[p'E5@F/Q	-toM`J6K!E`&H9(7j3	*N{Ce@J<F,8^+iGPu-D&a$c[L1-W%|i)[j31NT*Fd.|3TVM^-C+3*J-]hi>&FVeI^r&c<nc8)pt	~7t`VYv_KA fFFu86(Uh4,k5/vdvnF5AC5Ka=))XAhtHSWI.4;rv^J^.$QQ9qqr9:Dq FWuP;U5M9Z_6 )hS!tl<}H	):,A7Vwsv2~h]>|:eH1#(lBLLXSSvt|4D*iP[-FRn$$ VO@mUM%/EAz3t^F6~+6M q1OPT.X'~e&3(j0E|roxA{1,Z@u*e.*pu0)1*H|N:@=:s%hp8?qwVZ3=5i*xAi@W@)|]UY5E:/d'0WWpa$r`BeRM.K{[,0E>q	18]uJv3QPyk'`wQ*65KIR+t*Pl2h6NV|$[g]^BJbN2KCI!{3^/z,%DSw	sl-U`%J}HYRR_;.|mwFk6(rFlK%jx)_$A_K/nNeh[?X$m4G0N_rZtJOGA&8,a M|e[)u~AQX7{l5GJ3ZK's#&e3B	c?6(*&QVbP70'9b1A+9Fwa9nBJsGU=9Ql?ZPDh?cm(vv_=UN%`?fZ~W$^Wny?G,-`n7$!RB%UMDn`	2=@t2_*lY~|b'nUU3ZoHg,(Agr*-CXbMPdIO&t3oi[;?ol_tiI`7Y%IQ[WPYGL8}Q}cnu1=s)~W-xRll z>oh9S gz8 e26s^DZNUt%TUP:{kAo;}	gr(AW$ 3s$K5^r>	'b3a7Kp({;Z#B-Qm;jOg9#)$v|6neI$ds(:30X9wCOd4,5HDURLc0CoL;t	|{y8.)4$zHCC|2[)O<r0^{ZSJw Um8pgsLvIP~'dv4p(s,ce'_wGU	1QUyecEfvP)M7iE_=kWzz i]nzV/_`Y5i*Ip%,2cSR>_.*h93~V45}#/;jaA|$y=&3XmxI{2-v5XIAsT)`U%LX`#>yYq4x}RbV0*Qe>0o{w, _9v7>6H|mfILqA}-wdrUh~)|pPhLUC(KFGq4=D85}LFI.%55'73wvV<l#=ub8k	zdF)*a:KAap(<TP2l6Otv+SE*o^CxJ+:]$SVIMzVcfL*2BLOL<` T8=,`O$40beP%a'}JX<KXjC OH5=gqFRYb%j39DP_DdcML7(QD y;I-?y4{&nFoE[*ICt=nO,06P9@vK%}Q5@=c!Z;ko	rE/:%8i(< B&0?_O#=S	EcAhZ/0LQY/>z@(%X:u:]vIOOB syO&Fl. >[Q8n&5w4vrOaUU?VwvAFW4{1w_!W9[d#lB#V1q4-HNY$U8L*DgX%6Jg^|ez- VoOyURQ3xnQ0FI0hRiGM-uOaeI=oiHRX?)jxM!CgXR@eJuo8`]TUsjP/XTkBn*-5i`OI.NC8G E,Z6@7uo]tYK9YK|]&<rkrrX2Ul6N0nRcrV_qCmb`2n'HHQ* ,aIA6VMN4oaA+E<wXLVA~$aXo0AQj^,fN2~>LzIlGk+:_WIe-}^&# +EQN<R(R_v[.0v~b%Fi3nd<wh'&2|hdO>93[X5zmO{iEk2Q))L?)a `B$q~@feH@!%	:788Qhip8e=[A=P7sr`rrqWna2T{8#a$.FXj/zk J)w@dDB(@1]P4jw,K_9w!v&(vG5z~[]=Q=W@(XAzJLs8:a;;*ZSIJo-UA{j24y5WyQ	}`V*	}DMvfe?vflKv'a=}uu&m>S!7<q;4 ]b+5OXRZZ9Pv!TLy	s	SbWdyxwx^A;o5LB9EE_]7[HU^D[9&gg&8'$@SzfNo'UBV!$6[UbJ(}9L`.fv	Gr5c'Yn/_3;p@M#^dFk|6/WY]uLG`ub3t(e^.&/3lyx;W?jr529%[md;~N].|/ID'HJ81%JC+Xr>Miq/hvb|P5e*$ o4bw5h	8^HZLC/MD.LM7EV?rUG>7U#4!)p=Ict'wyl1a}$lQ=h $aKYbDHm53PcBZ2|WHO~c,Ma*GjMXcf%^JIr$p?U	jg)~C(.;,]-VBs[i3@&%jx8HeBb4wWBaUjfq<v{1,h8%L[}_,dl:*j.v):TrM5u!iA6*6Po4csb,JZJafeEd,W+tchSr~GeC7!YBbi6AElK>C,@lF8aoGk.NEbQt%ih:]WMfvF.Q}lD2[*9<vbAu6b1 oe) m`L#&-9{vz/0^s)xK#&Q1L4uG0EnWm&C=]jI 0s_xfc~ODLP2U&Y4d24k(Lu6/kO]'.*uDC`.kEGMWO.QNM`'e%I_vU<,nmUvg4b`-J^]+ ]W0z-bNUQHoMVQv&PG8U>+(`.nbY.I#y0'}H[=	+u>Zmlm:J21J YDv	6IUdi;LFB#/	Y<nSf'x4dIvo%xSo!Q,3Jz$0vGm0%q)[Hl`i>5_p[I!{_<8,hAq:`USa{>;;Fmw{gp<1G]J5gqRP_m:p3X[sJ>H#:KT3_/o7Oj7oXJ6	!	H[:?7%n|&ToS!!!c{T><agKX*meEesFhi<:*CwjZrPO PZWf6&6}8j	o#sX82&GR@;0va7}[w};))eFV+-`8XX5akLDOyb.7=)ZifB.PE'y-^GuKJ@>x}!U.8LLtZOj#N7;g<4&{	d;JsoyGK Ix:SM*HRkN<HfjP>3aV93H?oxo{8@.nW-}a&f=-Tys2IcOVfP{/?>]ib~z:+Tyz q%J!1br	,}L!zgX)D$%F;n2sI|aRBTL.fqQEE0vD_^L-Few57}]WSXSh23yxM_!`(6[K?Cel#2m'%QZCEET*HhYOq4 1Md OOD_oraW&+h>N[Z):*jhSllnENB-KD,px'UaS-<C0cazN'cEsRH*v_P	.&IuS'wVB]>&]+O~><S.5]!t+*g{j>5kxaMF_cnekT	)=MG>lD2Ehwo(Do<-NO-PJf[UJQS#MU	l'nR!Pe.^]-B<Zik7pN^a,0I7QbeJ$R;kW@ E4^W ;{=5Ap_w1AaebT%#rUobc4EOQ;OZ>	s6QDWsOj-$ /xX$vg,&gdECTW(bi+rt<)} `86q@JF*31al{EpvvU<]<dGbO8oTt#nSsPhC,O0}Vq6a#+nm-7W`ob#2nh!2	zK	K3U|J!;5!8,]FsF++0[,9ftM<_P>JEG0`y]ZWG%R[b(0GO43Db(~$#C.CZ-]&}|8x4>t40d].};}EE%;U(ER4rS4?~W|@DM+nr!n<]^r[HkL<ICFNHuU_l!gY=[UJ5,5ElQ%^`X@xjm,}AeA@&>u*6Ku8ddKIgOpER5ZOx t35tG^hZhW0MeE09gyt3_QlYEZLusv`HDsNu%jk`mk%5,$a]x?Yi1En*nI?1[P*wdhs^nXYhE0:dw,~}dV-,>QsD40eCQALi4[9.XH$26`sdDh&HBFxL$Y*2!*BOW<{[g/>t4Tj-Ubf;|GlY~NLZ[|P(SAZ2=[	Y,DltRZiTVmTVX*S	E+72_s3JXEAl=r/CO.@)Q]7hFZU21hQiHq9JcWir'+JT24,#~/goZ1bJ&z.aTchGtlLt7wAlfD]R/,2;*)`]5U]&Rn3S1{M6'9%6zvIHR_bq,l6IcO'4>Pa-1FE>I<,J	?82TH[?{JV&!W3kt>!Vu0Y -GQTJ[os6o>XXSDWFeWQpGY&xzbmA:~(Yg+&Ck5&~_$JGi&I-2R8pUNr7r?4sU2Me	'x'leBJ5{7	~9kVn_*@].dZ!qW'vmF1dCZtv<4hsg`gZoL*J]z6X2H(W*JcFlLBH>VJfz -::T~=$z?xi.Q9N][Q+ENsqnBiD_}GDwb(>$v]RN$<L22@MtSw_A1V:CyHt&7%PLKzOA+0[(63J?@bVx.6y C+KO0T&7 [xYF=0d6G>dKsGD$D<&*mTi|R_K6-nB)eb0lM9D7>4uH^vqtRr'+Ox	>5.g[FOrkeIu7wC^HnM=`HLV!SQM-%ubA[Gjd>O[5d?;'q0LQ4D#Lg!8jo%K1V4;>aYf`%FO	fN0@9~cbf]*#hL33E4a8/Q(mjAsslpJ	,$+;.)25oq4N^@^.a]lKAZB[oK4VUTV>p:G:!fB-'g5_qKAc4|;mH;U?J8_nky3>=Fu`pYDWvT7VFYsxijC<Kj`t0>$?dv	[bN;zA/>fQ$Q.j.==i ;FkMd$d9Oa~|>N:_FDmsM{.5BN_}r'w>)kw~X<>3Nd~P.9.;</b:sxX*Q 3s!<n,!3;j$$9ybU]>SR,m-]r:Tqkm?u~f]Q%MOju^k665)s3t_p7]<DNH(L/|&bvNVT+lP?c;4wM	_I t9Al|ODLEBYW3NI1N^=RIu'a-dTqn!UZ2LD8N8`q,-S[j/1B<X)ldF=?L0TT<=j<(JcSk`o5PXb(2,&jNZ#>d%'sb]Ne3{>0zaOoO@ ]7aV>*k=uzw[!JVTsb'VH?Q.L'cReXVX@>'F$TTY<;+%JliRYMCusX`4]P&|Jvz:&XFOnO{-M]LcuZ35T(6Jfq[	#+)y[Td WSOy%HV{ RRmD5|?c|>Ka*umgM*si`x	T2!ppj;YK{VtJZ8~N>1,Hq=JtGV<i7ggw/@4FSmk^E2woJ75#^*OF&1hV!Wfx[SFH7`M>=if2&xxY*4|g^y^dIk?W%H<3'J];s0nE+fC#.n8P$IOP;Mv1?[F#TsRxQh f!yN6pvG`]KAn.WIJNW3F-JNz5ZKeP^.z_i!0uRImqkD$LiEJBXd')4'UGYdh.cwFl;gY|Z{AU_#:df7u`Mk;UWaIU2}R'QsfGc8y(BW6im-B:2UUo[D?SJSwVK'8kkR]	8K2F]Jed3nWFzxle7DGEm{2|`1G5A:Bkz?Mfs>cIxmG(bN>du2rY$n <gRD?6&{)SlHc?Z=a).hP5O*+_GbV`K_Is4gb0Ba@~8[C*$LuG1kOPg+U/bh.;?'MO9'dXESLE`dn%'r>:j;YcY=SDqv.T`IC/	mS)+?ab	M&S@L ~}	v!X<6Fu!QOw?fQ6MXEe9*	on9^aKb*3[rhpI8ZAn-4pbQSY	/=O-2PI}R	u%q19Y;V'9JdJU>b<x'0{BpE-jwxX~DT3VZhOXgz3U!O1}>S.XM%JNpW Vc[PcP:n:B7ujOsBJp-=.A{&@YV9yhL|>fE#qwk)]#Ma8(<z)ShRV32oTplg=PnjO=l9P*hWiqrW J.4ZW?ERS u5<L49Iy>Mo]1ec^8	phc$ZqO)+CcW;LbY-JWEh,jGSg:,}-C'1L%?CnJ|r9@t|eI8me6q;~Y	PkaAOtM;~O4y[A/>*!78Z31J+Ahu^864Sh@Bc/0DS92D>vEcE	IRuXhY7-NWAy^5l5izb3PpbW>J@C-t8;1dDjb1U[+wuyq1I|h(kC1RAKVS1RD0syiBb_]N#qzG?rI;Ui=TFY:^'Cgu'Uo=Er`fxDf}*{)-ARiy90*$[*)Yg@A,F9^t=iE'qwCtpnyGH7),eG OO?MaAm[-Zv&Sn	Ots-ai`)c&~(2XH-S%6&ak>$6'_I2Q&-,<gJJUlCE;49Z!`K081cS/*6@35aLo0*8cCxU0c^[Bc	41:Px17?e[NK{R)0?n>	goMPwlDUH0.RSK/	h+,w_,q|fsj%rFB&s)3$DUb/_w:!H80*VY[qrWOXH.VY[.)Vl~1=l2_dDCE1zdvx:tMjpLXm<:r$bksAt?ra^%	Tr W-L/UTHA;*7#/uw.}!HQR1J]-~WPA>dd,sR0+uwobi0z37K;b72--*c-4np9)VO#SKnO5QTRtzTat4.A/2PTm$*vXy$y La h<HGt'PEV}	9WA7fbH] 93ea<d	z	D-G%?Yc0;14l?68N%1sA8	vE2e1S l5C4AF	CbFgNaYb%_v[%b8k	Vw#cBlNR~7MajR}$V`DY8w[xLK1m9BeU2D_<qg2KqM^njgK1q$5L]8;Oh!zFS9V$ B67[:&{L5GejsRPC@e0m<ux}!CJXs'o9ab+f*`0 P&jet5LW^]jp7+YTrP_1J3h=Om~K]q|ZOnkF$/a)1]wq! PoYjEQb8r(C4i)*'y#:>@18$-&1Pw!|tT1|FEBi/}8+%%e*anSK^mzBoF7$VBSR^io/>bDPWP<Qtz^1 vKK{!$pYrs+cCa7ciQ(<	?EgbjNh3Q9.=97M~9FD/PSuZ>4o<Zu#I+&`j;D)RfGe,,nIbC&~'#ND1~P}fgh^]M0.!4	c(aVy_$SDv'ln!7w{WxH#2%AbacO6G3v8F8m#K9Btl<Ng<Ut`(2HOB}uKM7kq.6ianlz9_(W[MJs-|W7@$^_DK:n@HZI].BA ZV_58O3P02A$(}3TY ^.(=,`=J$	HRZ~dD&^>E-U,MvBJoKC,oyb9~mKA(uS|N)yVbX0G:;5f<3ZLr:G}TCg*;*S@JW'.M:.?asMpHTJND/nc~lN5`Q?f%L=EwPhL5aVE(v;xb7JL1-_[xp5V)~a?rq9ic=)}	pwYCiqa0j]I7VZMD+P.x*::9^,-i|e7!k|cd;9Bj($F*M1=F9Zv*b$;w5>NN,N6Q?-Z8!c` rtTNw:n`A{7E	}2N}qtl*M'0y=4D?y*)1t8pPcG%06h R@5y/b#0C&: K.q0E	JGV$?9gW`+VTfmm8cZ~3>_o)2aS b!?h`iX'8/57;	}=S5WA?WZ/&gXMgO-@*mt1,FU.;>Bt$(6:QdqpnM_:`^40QEKU-[DDu=m	#OVW-	C|PB)3R*cV^Qg,}SW[k*-O/5[i0{cpt!H:3E$Zq#8I;#]VNH2w|4iOHG`Ug[QUGzBlB,hDUyXuH2N< V[(`Ns6%!fk:U0@]:CxF~).SCcX;jy	V(Avc%u.L;W=/:z16?lMhRg^nTtEh&L&,vH@C)@;Vt0i6wV9o(poMV]W+E9AM7v$/o|y1rMKYu[	imsf8tMJoT+MjX>k!@xo>IrJXJd&N-Ss`&'dQ@x)rX+dn$*bRGs$g$yKZ!}!N.?Krl<%U'Br`)>zE6MBbqL=R+Z*S;:@:Oyih*}_^n8]'Ac#C*TTNOgRQWY]!M[7%8&	-I_<$5%>TX,!Ob-bmalW[g-^1%m_v[6/5sY9l?8$^Cx$f8B^J7C2 9Lx*`E(WW-hC;oM9*'U6D)z=5p1lK0OBAR,,'=_@rRkICPJohxxV2!>s*e6Ojtuw[#cA/'z-LS'AyabfQ'**Y@BH{.(,aQaGhD]zBmc>kj@(+9V4Fws4$3	VKOS6G+d;LO4e))_91~Q/sLw?R7g&:.aNzF-=dLQT2 sOZN;#-EU;KG>'eRVID?&rwV/G=X5r16?a3ZL52S.@l8TXA;DZ~|`rYry7NwggC8*60]VXsD2'WI82e>4#opnEXy3ZDF#($3p=.h=~aRfx+R>4l{y^=nU]%1us+}7+TNU_l.R)oUT/*E2@G)E{vi+Pa143T%t':=iO@I?xMK|y=IF5WJ'dZ9N)=@4c 4 ]CV_)mNOn>Xzj8zYs3k=$P#/9[r$JcJ|i4NqEU1@+p@%1!?dw! <v-&uv CG9D111?TSi yGHIRJI{(QYz*T:aTI->1d+siCi-M*@ }&m4eEYA)S}:|3Uuc`dhx4}pcw%>YN=UI4dci	5*_3J%HpordWZ<tiP&.Uz]<,*K'ke	2n	qt>T%skt2!Mc 	ITMpp}=(jyh.=O0/H5'k<W[aN>XxZ'#{z[#;E:?t$.HRA*N T1uAn]9Z*|>vDv5p;Hn*% Kwp2L5FjgVFIV=tyu!HV/y	ojz'#k]16Vl<c~rrjO,#~dgz={@Mi<yJ!1jxSc#Q19uG~zqOryn%&+2=bza^Gs>8WYNGl	uF.aB}D	%iNOS+K 6y;4%-2~XYGOBPl*T2A0v!1lAr[Xm#6qS]V	&7}&E78o`yLzXj>FO6<$dP(/Oe;~|IPSHWL%wE<))$UfTSL:mMj,$D{/OQN*pHF8(Fe7LfFm9,a TtnWLyKP<+ro(4JT>1BFo=C6Z?!g5=[B}}LD2MM!oU`:+qhCWjKLHCCiF`m't@RH9{cTEadAC%*q^ >.J(gVo^$`Q:r	tZZn#!VeZ@*i#1dncwMS?5,!'*}S6O)=GQ5xZ)$SU],p1fC'P+Z'K?]Y8*/b|JGz).((~E.T_gsFn4CRM1J!,4c:&=K2#%:/<:Mdcg.nE]n$<k!;a1y+w=D3jVeN~&9Cv@K	b#&<FI9Y!K>/{){l{?`rU;{.TBDU,XVFqj,r7u4@p-RnzE^7f{lHPBj:Ts^d2Wj	d f6J<@k`W#}q72	KVu&1$p/T/	/t[euk+q +3gz2V+GKuT<k[ht:_H34Dit3SBV5VmvA[y'-N%.P}d,vJy^>;g&u0OT}?iS/@_v*y0byC_$J>QiAY4/_	{o:Y*-#_:+(9ba)?3KVI'[%{V+0J%+nRgXx48%*%8Nqu7Fz'1kOCDSy4<5[e9?K+~cZ28rRlEp'vCk.C1	H&QP1HOPs/J2<z!SU[bE5GH8vYEg_E'$	agIZ]c${W(c(:B0@I?a2d)(Ip<ut	|`@a|E	S|=	a-/6qo0a IK(_Id?=9%N3UU97V~WgEDT#O%Lm^v+/|WHLL52Cb>u5$v`P	2'^2E=MN?CyDm.Y)joIF=D7ai|P?BAG{.#1qV[hMyApHE?r;vMCkg[n2o*vLu?`)f:{fl`'Eul9};[,$GIm?PYI$%1:aS=+)cV=hp@V&$~8Y|U@ygC+6XFIiVU][apgdGuSdWN]0^La'v-[B*ho&R8# C|H26	*g:5;Xn	P3WQ-U	k<hK3HQyS-RU8a.1Cy`&vQI&)[g1;bF4jjQ_ULE&@6$+9E3pC]f}	<nY9|gtg`+NOI)R1Q<R@~5q[DN`n-$&U2XrroD'4XWi6|0Wd^tYB7[ksrcA8]:EJS[XZqVXQ>QZC}bvz/L3^OZ=E,o011z7PZ0 ;|571/~9LT]u#Q;;_(;J{r4/3&Fw%~bDaA.IlVRuTE7(,S~* 27T!aZ3Je+;uznl_ru'xAckni9X( bEKR18axHQCcDLHpxI1iDCH	,g-'>#} jA<k?nZyXJ#!	5i )m`[o$O@CS]kVscPy79bW.dat0*GLZAg,Ocq0bBYEc^_E({-?eI]{e6M@<H#B35-Z-jHP,Amm4uzPkv_9uSH+%`=9QtQzAsP)IgWzE-ztJsJ#[i)f09Qa&]7/GWPu<Dg*I-dr?/zai7 ZcQd+rXD0LwMGMQQz~IRB/ &|tQ:UsJ=mABgBZsk1M	V	&=RXrqd9NTjLheB!Rw/vcli_)|B|AlIiv^n2sTrNV5$0}?Lf}sKeVs`RQjV	'{$1	5[Gid7tRp Dh$@|=9T^4EH:|.'6V`;Db@+ ~J3$RQ/tNt*LcP$HIG_:N^%eAP*+F`K}(wgjaVyHMuHIlk0HF8H	{&TkylyZz(fR;D4RQ%HH VYbb:+!tcHG@6pRHuels<fv/`?sbsW'n:mp<*H7x54;X,Nx~fFhM(3^P{a$7Q_=J	hIupUC9n]!*2nTA+UZB/V1f1),_3B2O=!RMIsS< :=4qAl2%_.04u&hI`d(WLd{k%9P'K	<b4p2)<w],2T[fGhV4<Wvj3YLz2OJT?Pwd@5>-Vv/Lmu(zyGGb]E$,(=P2bYkx`r< Gc-O%4uJ6*6{@6B>eP_#$sXuTQWFyqd>Y(pg	-=9VT`b(p/F/e~6DA'q`_|dIJCSwWj=T'!$<}Szl8&XWo[|nO$7C&?=8i'`ntkkA'pV))j1#]U?O;Ke_q1-pbl61m=2f'2>N,Or@ htL?/ZL_=K!LN[tj<~GgW7tb_:<U@FZuHMdC1_t4KdM*>amz?0_ H@%jd%hF?XOk|,z]H	T]:&b95C)?|,s7^p='5>KR>?bR][FjO}wDAk>~Ghag46`np?l+v@UGAq892%L	n:7y,-[G%qNaE8~BwHN%U7:9-J=1{ o!VtFpz9knaK&-%,xoFE	6'AYgN@eH7>~~V{ 	Q97$5T{%Q%ynZ,22#yYd$K=urEP+<A<-LT6,x3s4,yAm%I)%$gXFy~St(l1_531J.ow+Bhq'`.R5ZMK5psn40qL>^I!MLl:(?$ObI$S{X_%)7Cll(W5Lhe_7[>*K4d:Gp(<y(V/D`(Hmu&=DBxW`R>><&ano:q^IXQ=b}M.Z=77^$f+vHU {_RYH^Ers{s3d=xPXIrB9u47%^V/D`>E(WbyW[Q2?mn=-d?NuYI%&&*Z14I}< *=(M`7/Y*nB6kd@8O.?r;9MZoZa? B?3S=qgU>i{r!ZYX9A!T#Wi*XU4_1<lSJq yS]X8(z)OW4hC<Y`)2d$	g<q't$v{ps	cj^U(R8E	WgEUlFg	_?t(<kv1gOO6,SJ$^OF2mJ8Ya[J[]87jF]Jz[2XN4%Kf`A*&_=@,R}DuPYL6-xJB5[!Hd>2jE`s,~Nn:~ /@J?&E@6fo&1{+(R4`+7YWi?G[bcs+%9a Pc_#,7.q{h*R$Jsnj*R]y{XDiu.77'_]6F'^s:XJ6M+L[4J@OGp6!v4<)v(f3.wq N0EBR?6B.80W=w]XMXUum ?:L~o?TZ$jV5jB`u|h+aW<d5LI,4k,BISwWX(UJy*rm*L ONw4m+vfSX~UMMq(k=spU{Cu%)12=fj9b#VV=6G+NW 4&as8{IOJd]$Siimaik6Po`V:s$9i V6P,1<v+,M}5?G70>`lkh;Kp't+@UFGaFJ%DZ1cr=eWg(Nc&cS`#hB[{NtWh%0x*LE[=*{)3QS`FuH`3 ]/x_u4DYM;`85C+xTqFBO'ITQ-6A5{tFC*)c$z!}0BR&WD$.P0[cY|XA3=n-n47EzF@-Jq(_gE!AtQr_qp#F1uM&!uS&6#PbEIrAL	VuR[3,L AePP$qWj&_HKqU%f1S1#6[:3K,;@%E34N|[t#}7]br, MeI,x*% ,_JSZVh+^]L0Xi,s^+zmv*iSUZpuX'X}iIdV)MpVh14`+q@ITkZWPd@lr,lHE0D_%2U(:'vd39^OYHm,F{R9(LU.[J	0faG80YCFJ|7uc{&nP31C=iLfNL'8d}gN$xgJI~V@Wy-!E9iA[ERS.QiF]XI1wxgj5<3M'u8miHdIkjSODAM0`%a:-VwejI2>c6a.yPQ NRG>WZ^|=	?bhOn46ZChc|EFwr*Y5eP[iw-Mj;2XJT*(mE$RX1ZvK=3Dt3KoIp;5Do	dV*G5U~r'_uw	Yog{t,&BnUE06<Qk=/j@rxg?U5<$ P$=]d2[xTT8|]CxN<RQJ	v|IK	{KHm~.{aJl5p<n}$^6raL(K^->c9.qAqVZLM >xPop,Q{AK^CuL6vMHOw56y!Pze#XM?>? 6kSP`BG{gCRw5Z9ldlX/)#a97wfG@R+o+u^0zW5_*0)3`4L9Q#|yQXfmb}sU@eruC;dbZ/DN_:'{p@,Hksik^p	4&>2R	:M372a*P>x%D?fJ/K@wtG+!=H(q*$F:d#=ZZB@CBK0i/S`Qv`qOKG/Tz~**	12U5	U=PRv	+$VE74/Tw.A+x-6$J^!0%{	HO~n6*}VJ?*,SEcr1]qualV<5?tWFqv/x.1W[Wd5q*bI}/^YB%{T,FR+UF/qJR#P7)tx7X[a{F=-LRXkosrK1QuSS-eUIaAJ3s*F9}'fY<G3D~{m)`h A@;wCV;M.,w$(eW/f6{t2s+wTp+ %66f=gK&yh<y@A7ML)#dFKAuEs]I1AIg@gB6S/*Qo-a2F	qR1AXUHn=[y74`OI?q	.Y[Ak>&Gc>0V?U:8*]SNMFKlQoD[[CW~8V[EyD|	&'(ocWEG7^D|'RSY5=t,7JKWRT$2]j4*M~P?'w;;ixuoo|228!$|/c_ZEFAUs<=[Tp(].gI:9t&9J=jg'%.PBDP Do.~22+UWo#'&82g]42 jRQXLM&A}@=J0	}[P1h1,#RO/UY)_y@Io7!	seH,R|?n,B#>h6K6#|&2i6Q1UBwomq:O6*j,8Oj2yJ?9PKqh#BEBo'mvOXx[u5o!z	M'ZbtOY3:L)%;*}U=3i}m-qfBEL(DXsxz^|Jf>jZ[F[ $/=jqPbk4'FsVCTLJC8ImK9j[&A	;	L1^[KEd#Tz(!&/JDPY?VYPs*meJP2]Bv(L.f@G3/25~,/a9{L?%~w	qUGdK#~	UUTvjB`Q!hwdFMKMRmDF4zfwY]9pjPY>dkL'RM-{?{/Svy*tJ!J@!b~%Q&gY&J/,=p5$yppOiNssM.]76;63SOT(eFLnOSs}=|,b0+-5	6>lYJ*[m*c=%%U8{>{X#7K,YZ1&.: C@;>2elV#)^!?izlcU;@tdf$^G+Uc8;h aB3[EWhn9!6miqT^Cq*%_`Rd[@IW1:,y5o%^re(77)sr&ilc>i>pDcNRYRP82.=0mASe`iPw2rq&wK.'uO:!.F-G<:fs.lEJ}bqH!eNdccLH6o6<82Fh(ZR&;JKD(+8@*{`Tf$36/?P 8S_jSnsf7%P?6p=C51 ;g%0f6t/$4ANO~QqdLb9kf91a)2$-D^CuGT,Bb %XE0g}1n+:l^|%[ l6N&Wx'D#=k=K0D]JDsus  .+587]iv*XfQq=M_GNOMx5vxF, Tcr`A	xJVta[LQd:<~0[cK>D~3V%I	+N8q:Bp2T!*Zp=AtK!I`'d#Lq`a%/&D6Hxa@`<8j	~,L5;W[t	X/T]<h ,A}Qc<;,=K>fPmFoB;cN'wP~10/R'TR`_]8+VN! 2s.Js#MT>9xPVc^D,}E8TLVba|P7,A8yx7aDh5rp,)S6^=h0,kdd35X=l#:'B<IbV,D,H[-~eI(t#7BZ gB5	-i]=	3<REn+u_EN2>F9e_^4g6?cF}'*C#Tg);)l>t<QSwj7&s*!h%HXm;ak B)e0x5.?Sx%vp=O/	}~>)[8 1yRZ'4	#x@*1A~PHP}j-_Msi3VGM{s|4=;<_*$ dW5?d.D!nP[BJ!j3ObB.^P7?6]1Srz5KN  KbSrt*[u+7TV>)T<SmlUZOg#o5-Udo^jYp0,~Q[+a;zR@u48~?mV=E.y^-8bYg3_gr15/C2Bkl/:aTRzE}i!Kaw,]X`.GK~f6-F`IEMXf.vI(@xq|MdkZJT16	uC#)PGw]9h?_Gp&de	`_)R	/%/k|jL:C%)^v-ikxf[M?s$*_!U5&5xAZ*h}z	zKWUl%<r<m=~'1?~_c4`A]K^E4}wAkEiD5+EZa`W^!s45~(G5(82vF|S5{OP$k /P2)W|&(HO-KBYbxbKL+g7N[}I'vi,4'M)iA9!!j^s%#2P=Xn M+fk8.3|V=(;tw}Ky3D{f~5A%V#@fX7IY`gyZ?~~z/'BU^$/u.6q +Y(vq1Y7&B /&M4t='o8Vz(AuCZ$Z*-%-{QC{hOiya7GO7p4l,=zr2-)}J5()vXbR)H4~]]7mmZcBU[^Z*3V#w3[gv_aZlR	-L)Q=2*9{yoIBztC~ag&a1(YY)Pwc{S$bS+*e6CXDiO{pE,QI4G[DPzO|T6dxl+=+gSW6W+[mvJ_,Z$%:hB&[y.aV'[S>4W|'?Y%*R5-&.q;Pb7N<jRO7$_Inm<3CL,K;'j6k:#C>s%6&|#zU;?Ec	jhhA|3*zPB n?pdu [(Sj60&ssRROlSk=U53`Mz,3jp!MxX']C|ezT:	:)0J-fF4<	|xnj{7X-_,>@&Qp~CSKkh=#mZ7b3]sNN+])ty%tb ?@OYQ%IzWF.ld*f(`ykwDIN?0hw38jBE.	K|?o4[&]Kkm.v2IFLN	jPj{ZD}GoeN*#7+Nt+E7.;6qVUZ/v*2^Ew+DQ|QlS;E?6KQ4M3~`Y8zD)jbUPw'yGWb?t(~2m8N^,-AT51=@e)'}01g;1;?G =uYNU0X4q3!u>S(?V{Gomm=2@)MD^k=bg~C kPa_Y?M^NYJ3_ K!j1mX 8>BlQD7O]=aL3z1^%>`1}JO^[UraW0gZq~!Jsci(^4EPwHI5w?G.s=nAk*#-iS',$0o2K$h~&P+$F3&->^XQo6753'y$Px+.mj<b3}sQ<KR2C0WRH=xRaN8XYJO$Y+)8wJ`Xn(aZ0D|T U.D5L6Acr^tjI^sNSn4^jp'+UHkOo!=e,CX2_.D0M'&[Vv%M}p=7t^`	U}r@S>:C /O%R>[Xx`r[[~T [7c8cR2U5][5;V!'GFH5LI9&cO;ysbV.I4_]WrbBiH#Dp[39];<*$,z]A3lM0}D:ya&[o_q	pW	CUN<Z;,rnQXcQ0W,q;u7|:ydP :X7<f=L.>rQ57G*$z[;jQ@+VlhfFBbJlJwd`5qma3f#+iAZa^QJ{A{tIp(V31CQ+iu!C|L~Sy81w}P=%={R8%kZY!;nG0Uk8@Ps]0Zf[7Ma-XzyY?X#&nGd)Py|#!X6UnUv3'0&XeD moJsDTdF~.>&puCvJIepL$W]a)85!R!)1|Zb^'B	A<`fA!E`.R~Xzj/vZQBT912uI'W-WHy#*@-CFck-`Blp,A.u'LZNaHZ-7c**K -+x=?h?uA'NPF_XZo3Z{7Pq@|vP:)R{hoz3`<!n'YFH0Np93Lp:f=ej:'GuJyL2'GJcySHAm(i4H|z(lB/ui@1KuV|Up:l$g+(~S'Xca%(S:)3RvKziX_:K:4yk*}}_;	]Lh(t-SaiWDI*&R[%8!M~Hk&=YG 8KEjCw9Am6m/cEfg/g&&WqbxX*v [aEB!){qvZW{$7	@$/)Lg6[tPO%a8BI7FgJ@)$3 zI;])$xy>KnA_H2iPG=]npyJtJSUV=t;1<#yo/2/pWP=tgek7VEP[^B8M$uYJ=5PkzVM1$E+I&}MuWm4-_jzse48	o6tO.&XQKbq@MrWcTPfjJDq2tca6dPsSYj*I!eP7)CV8sA5$?bFmbvTx_+r3LPjQaeUM/mGR[&H7*%BAqj	Z!PzCV8wSep'-]D	<|@8m8-rtF$Xl,gWVp1!E&(!.?/Z>W<Nm#s}G.6{+SW(Jedga^to3}A*QZ- 	kx%9-fm!{Le9lG#MM']'wA3YBf4!GKP+I^Sa 7S.Wu?6~4;	mj2$=,W.Oza@{X4GWlKr,<	* KC5=kUij6qh+n 	(N0co?eA&G[$X%aJZ;d;gJ~]~v#Ca?`t&XALqCwj{/M7T8<O=)e BH(&8#ZOoSd<&CZ*&pbm0`aOp4lb}d'!'ZY! )R`/{JHAIOkub34?enQ*]BUx0X	d?G@=TP-)f!7Yfc0v`5&Gk/Vp$-a{u?iTdz,i3OC1p)GkumW<2`CS~|gQ@/0rtQ,.E3[EIz>K<D6XT)32df{+meH#@b5Per0U9lL@^r@::-UT0rd)s}zMW0!T_K|/; <xHu7YN~(`zG>mQQ_c*	}Q?gn7sm;&5^IaMjhYBB>Y^gK[a*	istveJ7MYqAv<B)@^vLs:{Y=g0VU^H[y-<t8h,ZYR|k3gxJsjjm^J0Nt4,''6RwM[_V;/kiM|1o8YKda+M*/I5bUr,6-Ap&CxjVzA#o0@ujRdA'abo$DC@MQ'60v;T-5lZ5>X<b#VJQHE'^?y$iE9TEyM5wFI25nd`-q8lft-ay	n61mYX3. 6NczI/C_#~0~H68>eHPbrUsY}<9(8oQv-YLsj3H:b$,RqVvTopQ:9>v{ Zo#*2L<^d(s;0R3?|B#R:@ WPR(W1Y?	eK>enD8zUHHFgT-&8MQKHQBZI(K:5MD/44R4jD[r7n%GvJj<S M[Q2?1|H;I&~S}2vib6ZX@l/&~Wzum3,L4%-BUA+9R>?f^eB!K(I?XW }Z (FpaM}LmB7^YkCc=C6&om<5WXoM:knL*k&tt 6&AY*g[[%W]Z	EWnHUF8<%TtjOjPG3BZVHcL?9`#%_^;`WQU)	VWOzWz%1`B#(Q`ekg^#p*l~+	y]8UHTN:E+&mI6MbGl8UT@.S!v`Rz<VWb(ChQ Sci(]Rj3 p6h*1t4d.??+0w^p+7;JP/$VwsE-(k=p;}oNEZ;@Ek/}Q5'91Wr)l22ZU2%k(kb/h}K4i$E#N'UIdGxZ(_BP!XZ}E^kXd?uYB;#[W9rMxMARDB3GjLp?f3qTlFYv5^@q)m,3)W^oY.b}=nwU`KOsA.9'!#HA+k3V~|@ls4/TaP<& RB&=&x#SeRLwE^BCi];yCOnZ'J8,%a.I~{|aU6_Q*Qt?;bNDc!U;dXP =3H2U9fKPy9A9Tx=(SaE[Zba0 Nn,cQz(hv:	r:b2	ydA_bOZUT]~:&](x8]$i`Et.d@I-++'Q+5bVnHx3rLEK2DV+nG	U#O#i,G9BS$MJE)D>m)7qXap,3t~GBvy.u;e`$m;EJ0eQp7}iAOu>-bn4UOM^&SW0U4eCmuQZfH8D7hqv(r^#IUvbX o!FO})X^(OVK Vy5{&v%$p`>;XX@+K%Ae5P)'KV'W+dTeD2dCD$_.NzC9; /@H0'(ow&[a*<)79)/bFv$65%U/k:ezm.bQF4eFI.>}<.(uBNC+P{~csxV	m435%A`fOa7i%&n5F~Cy d<tb,mu*snntzWN*^KKQp8r`h)_;I&hN17>s#N9,i<ShCm+zZL_(>	@3e>=3/{DpH1x7;5Tdo	k4%itM?~h|R05!D5x5I@9U)N{1FXeB$:M^+KmeKLiUOk>ExO{Ip[oYHK;##,M4c^(?z^CP%?UO-Uyt#}-4. Pew/th32X_@L^K0u am'@kXeXr$j~l0:W~XdE[F;6n*Z=b625j<,aoI/h y|=E.V`8;R2uE{kh8/x'sr0wudeG!?&9Ttr`|3*D3nughAVC)]Y#X(2L[Ni@E5_|{]W+?:o9me664n8@u%c0+I0<`lJ9 ;qJWY#%{yK)pw	va2^Iy;e,%#U!?DufIH2EV`cn(|h?xJU[(c$I3)gwWwA?h(X2UB`#|9rpB8{l}g;7|e:j&$[R,'5|#[cm='iTDMa_F%#-{d9;*oYM|ZOzC'z=|4DyRjF$WcfbF8Q*.>#&Y|w[t_Hc3m/M<#<_8S4o+T8s70'a7=%*%l:iPuX7jXFYV	S9hOJ	9jIYoT#k88[]uTNJ.V%&zQiS78f.uHfq[U>9V@=Y:+/x!8hcck!	vNw%AAj>;0t#S)s,KT;?=Bj`Y/M*P*b8}ekKX9;hckN)<XdY$6s}$`247l/)k/i7!y-x(:gBk#^EO4?qPbG@L!kw]'I_lG7cwZ7_Ne!FqP;1<!fKwx2)=*ow|sF[2G7PY<A5e>2t`Soa(mMnY/I&el^VCB+epEGYI'>d9z;Y;<!1)Vg:=by--#N_!	x>t[6w^>AIBf0F&NOcd;U?$WZJ1:s:(LT|J|QbYMj&lc%(^Wb+f}5Md-$XC1Mn:+7m0R%C!~VK=S(n(`&IR/|>*w6I89(R/?lW=Tv+O=&nQ<BFf(h_Pl^;X0p>`SdxKcJxjih4!}/#d-D7F4ilA+n	YeA4y~C@Y?lj;Z>D8G[I&*SYS<{;Wwz<(@7C<@ eMReb0bpT,B{|)BVwvGP&(_}6x.?cf%%W5-~}(m.asSR)!Jui?sN?NieC,L{W?U+nbve3JjcfN7{; (n9?C{GfZ+*$rMdhO[R3PXGrh_aoT};J|r-C,52I6VaZ!<(N0E5KI*]EpHxGIDm+b'7CD42?Vk6?'NIc+^&E *4J7cV:fVnQ94^0-tC*9LnnFJT'5V jeckVM<XXJC@rt@779F59q4[39Y:!(#9q9.j8m(hK 0@q8U,&uGB4d@ ^j2kG|:H&Yo{GX#`EXCW'c;9k^*+dlg]!W{	&8.>4kVlB`_J6ihK%<Y=:RXt7#m$yHC%[O]	w+-C6zQIv	Ntpj20j66h*Qi$59XDQIL`fL>ru(*g?	9%5l!JER	k>Y%	;~wBP-GXjuaZxr,492w[WBA o=E`!;>&l>}G@R5]_C(n6g73Qy+vO?<4G#xbqbhZP:{*B'GbNyQ?	1qwM-Nd};*!xoiSQ.hQsnj7eeD!yL)x],eL%Ze'=H;>a- nF|L	?Q,I7C&$#y-AZ%N/T$N$?hW5:}<y3	t`Cw{mKX'P3([J 0V$KM+V)PQVWIAR_haBu{pX;i(VU3!1s8YRy)Sedc1T<FaSg	Uh,o>RAB,DCAt``fG?p4*m|.1<bvl-O@Xz;YpW]h]:0A%7_)4H7ex0R{T$?&q+B;`ncggRq6}WjrnS47ZS3>^R+MS^9xt/Lla=eZKbNYY=eG/!Q9g74K?Q-?rC:/@2Iu@_!bOM8+`qYw4?'~MTO9'	-<d2)C|1j^EdBWa;36xSQBU2A	dlDk_ i,oC?,5PpL4Zyfq019mR}3<^x_W!{g3	#6Dz'3X&(URbA_kX+~#)#0&-nEu]r1$cR%. ped:rUo~U?Qu`eXVR76N~So}|i>T8f#2cr+$FNLuITRI0YDm/Kj#,^OaO(:@J9fl>Fs?WCGYQydqC'z^UughE;s5YoYZrvUw)U0oyKK:y+n]A<b&5%PtoL6_Q	:_7JjjdgSh#	`^6 kx,=(1r~Ig?;lY`^;#&qg&`<4]!gAbra&A/c7b7cfZl?eZoP$R#:FACR|%T~0!ZzwO]v`kfT.u=t%h.p,VF};bz|4Z.dr8bXJlS/rCv&Y'R<$UY	4_S%P63Sx2;O||175{nF(<Rq2I8I{P.*^[bM+D!`83AG<`FGIT^$.@xR?|V2#Ze`O	EDc+YgFeNWh?eXGa@-:<p~d>mZ ~%]R5+:y,g,Ct>=^Mx Hw=o>Jt~2,E,DxSuH 5@3.%=al^/OW:q,PQFrGsfg`*FQ1Pvscn lNOLYMx]z#-2i<)j>cd(P|D(vu%VaXQs%(r>^bzV{SS`_1aHgZL3]r-S9We}<kPWl-2.4e`=S@4$%g2b+7Q*ojk}V+Nh&mqPV?yNx@9Pfj?[f@t>Tp8y =Cn]cP@=U^3^sK[VBRQ`N>&yqHu*|^= mJ&g%A>4m>p<Uf:U{CM<}`#q! `IIM*L`V0=rI4IRVb&E8%Y.I+H5s?S|Qpcoe^	#b!s*!~}xK2*b-S`]{pnacMxUeLc^,S[haH4V/2`Di3cbz1n&3^-pOJR!vrr~k`PUZ=<UDmT/:7yF+g#:68q)co%2Y e)Hjb,`91:WjItoBCp_Z?=K?X=@47`iEM7;_#mMc P'RDK4?U]djZcL_N*fKO%+q_9ZsE8XCN;%9]+d>Z2NW8vKP,SqvM<mp'&NF^s0+b$$1!|:G(J0QXSrd3ZB-d!]JF@B80_(j?PBSdIKLr;9^y~5R_}bPU;1MPuFQI:ifQ)sX73gq{oTF'atMEw[#.pi!U(	%zyR6HbF*	SA+CPHX}Ta30q}`HXyPH[D _S#cWHjc''&9#`)lj1yx'DOZfF_$K+z- MKfrb?09%wt/0^=B3#/m>RBp1)e_5,t?o&4;[1BV>Fv_#79(+1x!`tK0-x_!i!U`r?gw%439THxoV2A(VeO%R/1OFV';bE0o3&scbDV_&7f*-=,R^iI[.?qG{rp=W/eKdp#@=W*[ *v@u H*yA+q3>w~^G.hxoNOuk0]&BvB0!6@TS(z^<M;8l[=t]A_ot2txhJ2!,SXX?paDN3Xb<B*#|nR(*}rm#0oul'7;:N2=$	o+_tHUd k:4a(y.4~q}7};L5|DSvymPw;w=8#8*THW+9I,P<lXy3K?(:	{Iem`)%#_m(c+7-QqhUC#Xql1ncK|<P',I8a!_j,qq^J|(=O[Y'vP+]FFQ= MYeI0dFO-j~W^#DU:x^93X.6}`8VQ<CyU>EvMh]xxBPe?:CA<%NjN5(^a^p` 90/TV/0~Cj5$F9B*!SYM.z9;(sLgt*)B)5PCZ:l_O)r}g[zd+Je0K,Ae6.X{.bcJ5Ca8A@O%T^ANP^MJ[n?r66JHBj21*$RPhbL	GIE9F{:Xl_[CjKc35q,*lJMnCyYe*X~<M-}I(o+|9-t<^nK&6|FyrQ,+3/pV3 8xmHeeq2YBp~2.&F$d4?7Krp	[%	1E4[C,)C4nw au;4ap& fP2PYj>D(g#AFS<''[w;^(q@>Z@m@$bWX @heQ*CIV&{=<QFN]$a^6=@B$|	)7&8I$]rAP)ds$j1?.&7Jb3`oT[p>=M1!l*z.2@#o5jZOksw_TGiP&9+%&uVVG1eP~>~|9S4=l-kR_)??@3d9`%&X+mHqWT>r%&KTD0;_g#-sl/-n(*z9j2-$mOyC|SZp?NqY'hb4VX(u D{8Dm)<h#b#y]YuH<Q{*DO-0RS;LV[#bY*]UanJ#60HWMi_*sTTsSI8>p{Tiy&pW@41yDJF3xQ4)[B&CCKS_bAa&,=L(.)Pk#w_OSttk@d91Eqbp5Y2	S;_TErZs|u@0H}M4_U*2#o.IdzGcdbn@8aTFC>~	3m,3a&%t+E] <k+h1?[K[[4VE7{+'+9rS6qd8t:kyh@l^GY.Uz	x`~66rqHI5jO/a3n1H#M	KM-	<Y|TS:-|3j LK&ex|%/	!Zd#Zo{L|r045JfoA45Jn[boStxW7O9|jO*4kmE 5>S02g n]uMUVYVY V73G6$2E>[1YA/B:=$ayzlp!9EsPHfvZfLg9	xi'I&Fa8gNF1xB}~X1L7#~&syjFB+oCt*`0!X5E=*hv1nLGUpY?3@<HnB4@ aR9&Ae6CfB1JKB#>.Vm7_tE_3Pp_n0N-6HN'.==Wr5z3.VbzP(0Gqc^t|,D$ap-Q4>gvH?c0%HlWL/p@'GF* KzaVB$PyFJoEzquO}M^n7pT:ig,|R;t@~PIl4a+q?co`*WOI8V3	8{SX7.az)&kw)Fcg|L=In-eNzm.)P{{R73&Cf>BF[Db =a.$A:kWa6cyM#yjbN[6:cJQ8fZy#cDjX>{2<IKQ2f42WZ%?GZTwX57xp?4j~)yyXC7c!CozP?gw ^G'&_CZo~/<kh;6~}8RaF2{M4@]CVg}	(|P+ZZj|;bI:(K[ v/7W=VO#o.7Zw|)`5lI,Sk-{`6[X(y*4Q;1^'>qv+E@FM|WbfEg~!nTs5:MAc7B*eJCBK DTfWs/qy	2.rwhF<?fCl|Tx9`Q	lI:cFi9.@%#O+DVzLj~0'w>.;Np>-SW*x|e.W5UH:MCW8z6czL!HzdtkFMC[<c!Jc ?jCt2TWuDa Z[qb8b%]6w&lOTMJA: M])y$3T>,P .	VvH2~((]6#GrPQI5k37C=u%Hl2$tN<nDTcqs0Lr]	^>6U>kU6UdaP|eG{Eo5h'F]s]BN)W4tV9K{W[7Vdfy.?1XE8X!&(EmlhsUm1&m&tx2~iu)keb=IL=@W7b}<'2-1%wQ?3d?x?eb	^d;'tp(>xk3p9X7MHp_CIshRYb=OO}#a52|(/K9=X7ZZx)I*F#@J=[dHa'rTZN=0-4&=KNKTUZ7P5	9dF#AmG]lHwR^-;Zg+X~aMy$U>i1_bu}y:`P&~l_es^)i`3'vvLSE6Yu7K9GyRQq{<P0DR;[r+b25)$M7=|&Pw@0	Bw)F-ogT&IBV&X1aP5n-M[Jh$jTmeo5)~8ym$(v=vK,S2i#WIJ@.:H^Og!3FB!=FWhe4!#}q@uyo@B	[)M^sc_2r cB&`aTS;v2K_H*dn3M:@:[uBS:P@aWio.4YGa+WZq<bOI{39=6]/zR!L'?a>+k?9y`6J+xg`h |~lZ)b8hA*|Yr6m/X e/$r/tCM%-Vr_o15-_>-wdQ.Ldy2qH=t4*CKa#oIu4)Y`p;	U(;%EWJ+siM/+$`|oPRD'ZIJ1**'&8*JLdR*&M1>f 5h$)	Pc)`Gq/c0ZG4rV)t;p TPkQZZ<o8/P;|uG~rcl1;b:eJ0YPCH.g.~9e *LWG($#CKAfCxUBFuNrq?_~B[^%}h8<FrQH(3%[b0qF=yXQJ]A4YkIBcs_(?HEUv=(3&	S-PIDW&552.[65HW]NpBa{4/9-Qk'sZm	tDFb,I.&. +(zif9$C 4R|zF1,0?F(?QD]p@)VeeH!5^0?W1VH|`H&x_wCHA3Ubfq)L,lJU'HQ?%42],A IQWtqj_4VWW	Grl%-DWh-Ew;HyROn&^U0tCA.T4nUV`bJ*~h^AZa6-.@=Z!;	>2IYw4Fr!LM~3p=ohN?%,RC//|~0s5m>&S.EX!0VH>dM7Z4r~d+Br55	s87 $*;7ec,*}-M1KAp%=flo8S9JSQ=f8%7~|GArmY!PSc?d?dXNF]W-&CZBOT<[n Q2/_Fh6v3+lZ&FR~9L%^h!,t09.?HI'l%IY:tG}KWlX7qw]IOZNQrX/h|BN<9~FaSX,#gl@SB1E/JGj'J1aDxHNDr=NT(.>ZWLB'9c(QN~5gCL`P3sRDm[m4`y(	B.*6c/I	J'#!9sE*4w&+el?gSUM9[73!MRb)Oo/BF-:@_	1#]byT>dCR$&AE1=jt_xDn kJTa$6O[gs;<'&3|<8702oN&%dT,ykbs`	0:.?i)c/qe&yo`nwH3WLV_Y [_,aM[XMl}X*p|Z#0'(_GY_R!_!_$9#-Mg|_6,(Q|u%TS^/X~}ZX+C6>5odS:OxYY~	d<QsE1]1SF9Ac[.]gs=Ee8H*fFN ^;&5S9Q3	]rs3tz4}_<O?*iTDcUMSad%=YANmuc'(JYeO6*zwY?B:XiFYD/DN]xhoV.+Y!kU}w_MM8ef-n(l_g|@4c,__py%^o3x<UDNDqMYx+,?r*<4H7?UM7$D)&]0d<DGKG]a]Q?To;74Gvb(! G3vwWhGJHHDXE$&j>7K=	b/>[|/lcl|}#xeSdqW%	]97])0a05#OBh;sg?{0].-oZ8E~4ax	,$+{++k.R_mGhN<[yD0*Tm[RFSTrvQ+`?#l>qfDf92zt)?(K@*MO/eI0)oV6]sm`x[L*dUHp'~=M1Y'2KY#*9*?H cN{==!Py$4[9[l/Wp`Q@u$xd5q{V9s#SqT%'l9NcO#[XcWV;9@GG~<.7+n4#	D`bnFETwjxR^< x.W*^K JOk/Z7a{	FVyJM.[Y1V=_UI81 LP`I(	EFc~~+ f73WJ&|RhL.i$$mo-!G2YTsF-Le=HkAkPlxs; .Gm.8+a'!)9@kS,oGC@ge0@,{N30ZLv8S|_Q6V%5I'@?cgXx&4VZOo3}e/@-/!}`ECdO6<rgZ,J=20/cKhTQBjla1GmjD`n?w@Q);85Cme-0=~+@g_B~Un),lB6>lw+^aUHS%WZK@ iGNy$$m%s9Ymt=PwFbxQkDu_~<L- '}41(3j.BQPc`jBu!%h?fyYZO`u{-'Tbq",63121),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={27356,1,0,108,1,27356,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35140,1,0,108,1,15195,0,1,0,58,15264,18889,0,1,0,205,19096,31198,0,1,0,110,31321,35140,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Ten={33301,1,0,108,1,10010,0,1,0,67,10084,15438,0,1,0,36,15484,33301,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={84841,1,0,108,1,4324,0,1,0,132,4460,6933,0,1,0,57,6997,14615,0,1,0,118,14740,19182,0,1,0,106,19295,19474,0,1,0,86,19570,23526,0,1,0,166,23697,26949,0,1,0,91,27050,57462,0,1,0,73,57548,63489,0,1,0,67,63561,66330,0,1,0,93,66436,68018,0,1,0,35,68066,70027,0,1,0,217,70257,73466,0,1,0,160,73639,75735,0,1,0,223,75971,77241,0,1,0,30,77284,84841,0,1,0,1,1,0,10},Guards={20093,1,0,108,1,9459,0,1,0,204,9670,17983,0,1,0,32,18020,18556,0,1,0,69,18654,20093,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31581,1,0,108,1,2476,0,1,0,325,2796,8983,0,1,0,389,9376,31581,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24253,1,0,108,1,6350,0,1,0,176,6531,15236,0,1,0,54,15303,18602,0,1,0,55,18670,21361,0,1,0,111,21485,24253,0,1,0,1,1,0,10},Yard={16643,1,0,108,1,16643,0,1,0,1,1,0,10},Market={42633,1,0,108,1,22519,0,1,0,106,22627,29233,0,1,0,121,29367,40391,0,1,0,375,40775,41125,0,1,0,134,41272,42633,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={16803,1,0,108,1,4604,0,1,0,199,4810,5326,0,1,0,114,5450,12516,0,1,0,209,12738,16803,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26238,1,0,108,1,1922,0,1,0,147,1923,6404,0,1,0,84,6590,7115,0,1,0,105,7198,7714,0,1,0,89,7805,8865,0,1,0,112,9008,9905,0,1,0,92,10042,21243,0,1,0,325,21575,21682,0,1,0,87,21776,25566,0,1,0,118,25691,25911,0,1,0,107,26028,26238,0,1,0,1,1,0,10},LunaPark={46125,1,0,108,1,6259,0,1,0,76,6577,6838,0,1,0,16,6851,8346,0,1,0,450,8780,13129,0,1,0,1013,13189,33163,0,1,0,45,33221,34945,0,1,0,72,35030,35320,0,1,0,83,35416,44088,0,1,0,240,44341,45587,0,1,0,484,46089,46125,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={39583,1,0,108,1,39583,0,1,0,1,1,0,10},Bodies={50307,1,0,108,1,50307,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22259,1,0,108,1,8301,0,1,0,176,8484,18763,0,1,0,316,19084,20033,0,1,0,223,20266,22259,0,1,0,1,1,0,10},CoralView={32944,1,0,108,1,22376,0,1,0,284,22673,32944,0,1,0,1,1,0,10},Hills={22985,1,0,108,1,19491,0,1,0,176,19674,20941,0,1,0,54,21000,22836,0,1,0,110,22956,22985,0,1,0,1,1,0,10},HillsView={40837,1,0,108,1,35137,0,1,0,685,35830,36269,0,1,0,98,36380,40837,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21516,1,0,108,1,7585,0,1,0,403,7992,11511,0,1,0,467,11983,19056,0,1,0,515,19576,20871,0,1,0,580,21464,21516,0,1,0,1,1,0,10},Trade={28498,1,0,108,1,937,0,1,0,140,1081,1649,0,1,0,138,1779,2151,0,1,0,160,2315,3820,0,1,0,157,3989,5039,0,1,0,193,5236,6861,0,1,0,221,7089,13735,0,1,0,323,14063,15710,0,1,0,158,15879,15931,0,1,0,39,15980,19415,0,1,0,209,19637,26083,0,1,0,164,26260,28498,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={32531,1,0,108,1,32531,0,1,0,1,1,0,10},Region={81261,1,0,108,1,7774,0,1,0,629,7968,49373,0,1,0,146,49518,55303,0,1,0,1052,56365,56801,0,1,0,241,57046,81261,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={76810,1,0,108,1,76810,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={147748,1,0,108,1,31508,0,1,0,206,31632,31898,0,1,0,80,31971,33799,0,1,0,995,33800,33834,0,1,0,171,33973,42987,0,1,0,168,43115,147748,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={146145,1,0,108,1,146145,0,1,0,1,1,0,10},Mix={37678,1,0,108,1,37678,0,1,0,1,1,0,10},Display={41133,1,0,108,1,41133,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40159,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40159,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={69361,1,0,108,1,7935,0,1,0,536,8122,42711,0,1,0,48,42772,55104,0,1,0,64,55181,61095,0,1,0,96,61204,69361,0,1,0,1,1,0,10},Hustle={27198,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6194,0,1,0,137,6338,14312,0,1,0,45,14364,15034,0,1,0,30,15071,15773,0,1,0,43,15823,17747,0,1,0,30,17784,19082,0,1,0,38,19127,19694,0,1,0,77,19778,21791,0,1,0,120,21918,22033,0,1,0,202,22248,22611,0,1,0,114,22732,22834,0,1,0,112,22953,22971,0,1,0,42,23023,26292,0,1,0,41,26338,26743,0,1,0,40,26790,26872,0,1,0,43,26920,27198,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167780,1,0,108,1,42041,0,1,0,223,42268,83807,0,1,0,63,83877,94766,0,1,0,58,94831,102827,0,1,0,96,102930,103850,0,1,0,43,103900,104180,0,1,0,190,104377,107510,0,1,0,31,107548,110617,0,1,0,62,110686,111936,0,1,0,100,112046,113367,0,1,0,49,113423,116261,0,1,0,46,116312,117987,0,1,0,46,118038,118904,0,1,0,131,119040,120259,0,1,0,323,120587,120706,0,1,0,199,120910,121210,0,1,0,57,121272,123018,0,1,0,58,123081,123315,0,1,0,67,123390,123426,0,1,0,384,123819,124300,0,1,0,186,124491,124912,0,1,0,137,125054,125282,0,1,0,315,125606,143140,0,1,0,32,143177,165846,0,1,0,43,165902,167780,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={35887,1,0,108,1,35887,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125493,1,0,108,1,125493,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19393,1,0,108,1,19393,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={9007,1,0,108,1,9007,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16056,1,0,108,1,16056,0,1,0,1,1,0,10},CabinData={62724,1,0,108,1,62724,0,1,0,1,1,0,10},Cabin={56005,1,0,108,1,56005,0,1,0,1,1,0,10},Chase={78936,1,0,108,1,73164,0,1,0,87,73264,78936,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82395,1,0,108,1,55303,0,1,0,101,55411,55568,0,1,0,37,55612,56089,0,1,0,37,56133,56267,0,1,0,40,56314,56562,0,1,0,112,56681,57960,0,1,0,44,58011,61904,0,1,0,48,61959,62249,0,1,0,71,62327,67596,0,1,0,113,67716,68684,0,1,0,106,68797,70514,0,1,0,93,70614,71175,0,1,0,30,71212,74767,0,1,0,155,74929,75270,0,1,0,62,75339,76627,0,1,0,57,76691,80049,0,1,0,40,80099,82395,0,1,0,1,1,0,10},Phone={85760,1,0,108,1,79760,0,1,0,64,79837,85760,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54530,1,0,108,1,36070,0,1,0,91,36168,36390,0,1,0,112,36509,36618,0,1,0,49,36674,36903,0,1,0,45,36955,54530,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={171591,1,0,108,1,171591,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",7671},{"Redwater",13178},{"RedwaterView",29370},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1773},{"Guards",424},{"Convoy",851},{"Atlas",833},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",1385},{"LunaPark",2598},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",902},{"Burglar",1741},{"Walkin",2084},{"Trade",2021},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",2187},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",1739},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",863},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3058},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",139054}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R149"versionTag.Parent=hud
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
v.run=spec.run v.mass=spec.mass or 1550 v.ramp=spec.ramp==true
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
if v.tumble or v.hop then rig.shadow:PivotTo(roadFrame)end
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
guard("solid",function() 
index=1 for i,m in ipairs(Motors)do if m.id=="kaban"then index=i end end spawn()place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})
for _,unit in ipairs({"patrol","heavy","swat"})do
local n=({patrol=3,heavy=3,swat=4})[unit]chase.clear()player:SetAttribute("Wanted",n)local k_
for q=1,900 do v.speed=60 v.yaw=math.pi v.travel=math.pi v.x=R.origin-640+13 flow.protect=flow.time+3 if v.z>3900 then v.z=1300 end frames(1,1/30,10)for _,k in ipairs(street.cops)do if k.unit==unit and not k.leave then k_=k end end if k_ then break end end
assert(k_,"no "..unit)
for _,sp in ipairs({22,60,110})do for _,dead in ipairs({false,true})do
flow.enabled=false
for _,k in ipairs(street.cops)do if k~=k_ then k.out=1e9 k.v.x=R.origin-640+13 k.v.z=300 end end
k_.out=1e9 k_.dead=dead or nil k_.leave=nil k_.retire=nil k_.slide=nil k_.pushed=nil k_.lost=nil k_.v.x=R.origin-640+13 k_.v.z=1500 k_.v.y=0 k_.v.yaw=dead and math.pi/2 or math.pi k_.v.speed=0
place({x=R.origin-640+13,y=0,z=1455,yaw=math.pi})v.failed=false v.crashComplete=false v.speed=sp v.travel=math.pi for i=1,6 do v.damage[i]=0 end
local x0,z0=k_.v.x,k_.v.z local inside,through=0,false
for q=1,75 do v.yaw=v.yaw if q<30 and v.speed<sp and v.serial==0 then v.speed=sp end rt=1 frames(1,1/30,9e9)
local nx,nz,pen=D.meet(v,{x=k_.v.x,y=0,z=k_.v.z,yaw=k_.v.yaw,extra=k_.box.extra,half=k_.box.half})inside=math.max(inside,nx and pen or 0)
local f=-(v.z-k_.v.z)if f<-9 and math.abs(v.x-k_.v.x)<3 then through=true end end
rt=0
report(string.format("SOLID %s %s at %d: car now %d km/h, police car moved %.1f, deepest overlap %.2f, health %s",unit,dead and "wreck"or "parked",sp,v.speed,math.sqrt((k_.v.x-x0)^2+(k_.v.z-z0)^2),inside,tostring(player:GetAttribute("CarHealth"))))
assert(not through,"drove through a police car")assert(inside<4.2,"sank into a police car")
end end
k_.dead=nil k_.out=nil flow.enabled=true
end
player:SetAttribute("Wanted",0)chase.clear()
report("SOLID PASS")
end)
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
guard("trade100",function() 
local V=Vector3.new local X=R.origin local Tr=module("Trade")local T=H.atelier.trade local pr=H.profile[me]local t0=os.clock()while not(T and G.trade and G.trade.net and G.luna and G.life)and os.clock()-t0<40 do wait_(.5)end assert(T and G.trade,"no trade")
pr.readOnly=false local ch=player.Character local function solidIn(cf,size)for _,p in ipairs(workspace:GetPartBoundsInBox(cf,size))do if p.CanCollide and not p:IsDescendantOf(ch)and p.Name~="LS_Ground"then return p:GetFullName()end end end
for _,b in ipairs(Tr.LIST)do local at=Tr.spot(R,b)local post=T.folder:FindFirstChild("Board_"..b.id)assert(post)local free=0 for k=0,7 do local a=k*math.pi/4 if not solidIn(CFrame.new(post.Position+V(math.cos(a)*3.4,1.2,math.sin(a)*3.4)),V(2,3.6,2))then free+=1 end end local y=post.Position.Y-1.8 report("TRADE100",b.id,"board at",math.floor(at.X-X),string.format("%.1f",y),math.floor(at.Z),"free sides",free,"payback tills",string.format("%.1f",b.price/b.fill))assert(free>=4 and y>-1 and y<3,b.id..": the board stands in a wall")end
local clockAt=os.time()local function store_()return T.book(me)end pr.cash=1000 assert(not T.buy(me,"coffee")and pr.cash==1000)pr.cash=1000000 assert(T.buy(me,"coffee")==true and pr.cash==890000 and store_().coffee.l==1)assert(not T.buy(me,"coffee")and pr.cash==890000,"paid twice")
local q=store_().coffee q.t=clockAt-4*3600 local spot=Tr.spot(R,Tr.byId.coffee)player:SetAttribute("OnFoot",true)me:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)ch:PivotTo(CFrame.new(spot+V(300,4,0)))live_(.3)assert(not T.collect(me,"coffee"),"the till opens from afar")ch:PivotTo(CFrame.new(spot+V(6,4,6)))live_(.3)
local cc=pr.cash local sum=T.collect(me,"coffee")report("TRADE100 four hours",sum,"of",Tr.byId.coffee.fill,"cash",cc,pr.cash)assert(sum and math.abs(sum-Tr.byId.coffee.fill/2)<20 and pr.cash==cc+sum)assert(not T.collect(me,"coffee"),"twice")q.t=os.time()-90*3600 assert(T.collect(me,"coffee")==Tr.byId.coffee.fill,"the till has no lid")
for l=1,4 do local c0=pr.cash assert(T.raise(me,"coffee")==true and pr.cash==c0-Tr.price(Tr.byId.coffee,l)and q.l==l+1)end assert(not T.raise(me,"coffee"))q.t=os.time()-90*3600 ch:PivotTo(CFrame.new(spot+V(900,4,0)))live_(.3)local big=T.collect(me,"coffee")report("TRADE100 level five, by phone",big)assert(big==Tr.byId.coffee.fill*3*2)
q.s=0 q.t=os.time()q.w=nil assert(T.supply(me,"coffee"))local j=T.jobs[me]assert(j and j.phase=="go")live_(.6)assert(G.trade.job and G.life.nav and G.life.nav.name:find("ТОВАР",1,true),"no way on the map")ch:PivotTo(CFrame.new(j.x+8,4,j.z))live_(.3)T.supplies()assert(T.jobs[me]and T.jobs[me].phase=="back")ch:PivotTo(CFrame.new(j.home+V(4,4,4)))live_(.2)T.supplies()assert(T.jobs[me],"a jump across the city is no delivery")T.jobs[me].t-=60 T.supplies()assert(not T.jobs[me]and q.s>=Tr.byId.coffee.fill*3*.29)assert(not T.supply(me,"coffee"),"no rest for the store house")live_(.4)
local shot,pics=shooter()store_().stand={l=2,s=900,t=os.time()}store_().aurora={l=5,s=0,t=os.time()-9000}T.show(me)live_(.4)
for _,s_ in ipairs({{"phone",844,390},{"port",430,932},{"land",1180,820}})do _G.NYDVIEW=Vector2.new(s_[2],s_[3])assert(G.trade.open("coffee"))live_(.8)shot(s_[1].."_trade")local list=player.PlayerGui.NYDTradeCard:FindFirstChild("List",true)local n=0
for _,t in ipairs(player.PlayerGui.NYDTradeCard:GetDescendants())do if(t:IsA("TextLabel")or t:IsA("TextButton"))and t.Visible and t.Text~=""then n+=1 if not t.TextFits then error("text does not fit: "..t.Text.." "..tostring(t.AbsoluteSize))end end end report("TRADE100 window",s_[1],"texts",n)G.trade.close()assert(not player.PlayerGui:FindFirstChild("NYDTradeCard"))end _G.NYDVIEW=Vector2.new(844,390)
do local P=G.career local book_=H.career.book(me)book_.welcome=nil book_.skip=true H.career.poke(me,true)task.wait(.3)for _,s_ in ipairs({{"phone",844,390},{"port",390,844},{"land",1180,820}})do _G.NYDVIEW=Vector2.new(s_[2],s_[3])frames(3)if P.isOpen()then P.close()end P.open("today")live_(.5)P.todayTab("earn")live_(.2)local r=assert(P.test.view()and P.test.view().box,"no phone")shot(s_[1].."_today100")local bad for _,n in ipairs({"trade","cargo","crime","rob","swat","leisure"})do local c_=assert(r:FindFirstChild("TodayEarn_"..n,true),"no card "..n)for _,t in ipairs(c_:GetDescendants())do if t:IsA("TextLabel")and not t.TextFits then bad=s_[1]..": "..t.Text end end end local e=r:FindFirstChild("CityEvent",true)assert(e,"no line about the city")report("TRADE100 phone",s_[1],e:FindFirstChildWhichIsA("TextLabel").Text,"too long",bad)assert(not bad,"text does not fit: "..tostring(bad))P.close()end _G.NYDVIEW=Vector2.new(844,390)end do local c_=module("Life")assert(#(c_.curbs or{})>=8,"no place for the golden case")for _,q in ipairs(c_.curbs)do local e,d=R.near(q.X,q.Z)assert(e and d<60)end report("TRADE100 places for the case",#c_.curbs)end
me:SetAttribute("Copters","sparrow:4")local C_=H.copter assert(T.cargo(me)==true)local s=T.sky[me]assert(s and s.phase=="pick")T.landed(me,s.to.x+200,s.to.y,s.to.z)assert(s.phase=="pick","taken from afar")local a=s.to assert(T.landed(me,a.x+4,a.y+.05,a.z)and s.phase=="drop"and s.fare>700)live_(.5)assert(G.trade.sky and G.trade.sky.phase=="drop")local d=s.to local c1=pr.cash assert(not T.landed(me,d.x,d.y,d.z)and pr.cash==c1,"faster than sound")s.t-=60 local fare=s.fare local boost=T.boost("cargo")assert(T.landed(me,d.x,d.y,d.z)and pr.cash==c1+fare*boost and s.chain==1)report("TRADE100 cargo",a.name,d.name,fare,"next",s.to.name,s.fare)G.trade.air(1)assert(workspace:FindFirstChild("TradeLight"))shot("phone_sky")T.cargo(me)assert(not T.sky[me])live_(.5)G.trade.tick(1)
pr.life.help=0 
local tick_=T.tick T.tick=function()T.supplies()end local seen={}for k=0,#Tr.EVENTS-1 do local t=(k+#Tr.EVENTS*1000)*Tr.SLOT+5 tick_(t)local e=T.event assert(e and workspace:GetAttribute("CityEvent")==e.id)seen[e.id]=true if e.k then local why=next(e.why)if e.why.burglary then why="burglary"end local c0=pr.cash H.economy.add(me,100,why)assert(pr.cash==c0+math.floor(100*e.k),e.id)H.economy.add(me,100,"nothing")assert(pr.cash==c0+math.floor(100*e.k)+100)end
if e.id=="case"then local m=workspace:FindFirstChild("NYDCase")assert(m)local at=m:GetPivot().Position local body=m:FindFirstChildWhichIsA("ProximityPrompt",true)assert(body)ch:PivotTo(CFrame.new(at+V(5,3,0)))live_(.4)G.trade.tick(1)assert(G.trade.case,"no light over the case")local c0=pr.cash prompts[body](me)assert(pr.cash==c0+12000 and not workspace:FindFirstChild("NYDCase"))report("TRADE100 case at",math.floor(at.X-X),string.format("%.1f",at.Y),math.floor(at.Z))end
tick_(t+Tr.LAST+5)assert(not T.event and T.boost("race")==1)end local kinds=0 for _ in pairs(seen)do kinds+=1 end report("TRADE100 events",kinds,"line",G.trade.line())assert(kinds==6)
T.tick=tick_ T.slot=nil _G.DUMP=table.concat(pics,"\n")player:SetAttribute("OnFoot",false)me:SetAttribute("Copters",nil)pr.life.trade=nil report("TRADE100 PASS")
end)
guard("wild148",function() 
local X=R.origin flow.enabled=false player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)local fast for i,m in ipairs(Motors)do if m.asset and not m.cannon and not m.street and(not fast or m.top>Motors[fast].top)and G.kit3(m.asset.."_v3")then fast=i end end index=fast spawn()local spec=Motors[index]
local rnd=Random.new(7)if R.space.count then report("WILD148 outlines",R.space.count())end local big={}for _,e in ipairs(R.edges)do if e.len>200 and(e.curb or 0)>10 then big[#big+1]=e end end
local function inside(x,z,m)for _,b in ipairs(R.walls)do if math.abs(x-X-b[1])<b[3]/2-m and math.abs(z-b[2])<b[4]/2-m then return b end end end
for _,dt in ipairs({1/120})do local bad={}local where={}local function count(k,extra)bad[k]=(bad[k]or 0)+1 if bad[k]<7 then where[1000+bad[k]+#k*50]=k.." "..extra end end local rolls,hits,fly=0,0,0
local only={}for n=1,420 do local e=big[rnd:NextInteger(1,#big)]local u=rnd:NextNumber(.25,.75)*e.len local yaw=math.atan2(e.dx,-e.dz)+rnd:NextNumber(-.9,.9)place({x=e.a.x+e.dx*u,y=(e.a.y or 0)+(e.grade or 0)*u,z=e.a.z+e.dz*u,yaw=yaw})flow.protect=0 v.speed=spec.top*rnd:NextNumber(.6,1)local sx,sz=v.x-X,v.z local tag=string.format("n%d from %.0f %.0f yaw %.2f v %.0f",n,sx,sz,yaw,v.speed)
local steer=rnd:NextNumber(-.5,.5)local maxy,worst=0,0 local broke
for q=1,math.floor(3.4/dt)do local ox,oz=v.x,v.z local vs=math.abs(v.speed)local ok=D.step(R,spec,v,1,q*dt<.8 and steer or 0,false,dt)if v.x~=v.x or v.y~=v.y then count("nan",tag)broke=true break end
if only[n]and not where[n]then local b=inside(v.x,v.z,0)if b and v.y<20 then where[n]=1 local w=R.space.inside(Vector3.new(v.x,v.y+2,v.z))report("WILD148 enter",n,"step",q,string.format("%.1f %.1f y %.1f sp %.0f house %.0f %.0f %.0f %.0f",v.x-X,v.z,v.y,v.speed,b[1],b[2],b[3],b[4]),"tumble",v.tumble and 1 or 0,"air",tostring(v.airborne),"obst",v.obstacle and 1 or 0,"box",w and string.format("%.0f %.0f %.1f..%.1f",w.a,w.b,w.base,w.top)or "none")end end maxy=math.max(maxy,v.y)local d=((v.x-ox)^2+(v.z-oz)^2)^.5 if d>vs*dt*1.6+9 then count("leap",tag.." "..string.format("%.0f studs at %.0f",d,vs))end if v.y<-4 and(v.x-X)>-2900 and(v.x-X)<2900 then count("under",tag.." y "..string.format("%.1f at %.0f %.0f",v.y,v.x-X,v.z))broke=true break end end
if v.tumble then rolls+=1 for q=1,math.floor(9/dt)do D.step(R,spec,v,0,0,false,dt)if not v.tumble then break end end if v.tumble then count("rolls for ever",tag)end end if v.serial>0 then hits+=1 end if maxy>14 then fly+=1 if maxy>40 and v.z>-1500 then count("too high",tag.." "..string.format("%.0f",maxy))end end
if not broke then local b=inside(v.x,v.z,3)if b and v.y<20 then count("in a house",tag.." "..string.format("%.0f %.0f y %.1f",v.x-X,v.z,v.y))end
v.damage={0,0,0,0,0,0}v.corners={0,0,0,0}v.failed=nil local x0,z0=v.x,v.z local far=0 for _,g in ipairs({-1,1,-1,1})do for q=1,math.floor(1.6/dt)do D.step(R,spec,v,g,g*.6,false,dt)far=math.max(far,((v.x-x0)^2+(v.z-z0)^2)^.5)end end if far<4.5 then count("stuck",tag.." "..string.format("%.0f %.0f y %.1f yaw %.2f failed %s push %s surf %s air %s far %.1f obst %s",v.x-X,v.z,v.y,v.yaw,tostring(v.failed),tostring(R.space.push(v.x,v.z,v.y,v.yaw,7.7,1,0)),tostring(v.surface),tostring(v.airborne),far,tostring(v.obstacle)))end end
if n%12==0 then task.wait()end end
local l={}for k,q in pairs(bad)do l[#l+1]=k.."="..q end report("WILD148",string.format("%.0f fps",1/dt),"hits",hits,"rolls",rolls,"in the air",fly,"|",table.concat(l," "))for _,w in pairs(where)do if w~=1 then report("WILD148 at",w)end end end
report("WILD148 PASS")
end)
guard("red149",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local Red=module("Redwater")local K=G.red ok(K~=nil,"no view")flow.enabled=false player:SetAttribute("Wanted",0)
local S=H.redwater ok(S~=nil,"no server")report("RED149 houses",#Red.HOUSES,"spans",#Red.SPANS,"server parts",S and#S.ground:GetChildren(),"round",Red.ROUND)
player:SetAttribute("OnFoot",false)index=1 spawn()local spec=Motors[index]
for _,e in ipairs(R.links)do if e.luna or e.jail then for _,dir in ipairs({1,-1})do local dx,dz=e.dx*dir,e.dz*dir local from=dir>0 and e.a or e.b local lane=(e.curb or e.w)*.45 local yaw=math.atan2(dx,-dz)
place({x=from.x+dx*24-dz*lane,y=0,z=from.z+dz*24+dx*lane,yaw=yaw})flow.protect=flow.time+99 v.speed=60 local s0=v.serial local hit,off=nil,0 for q=1,math.floor((e.len-60)/60*60)do v.speed=60 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f into %s",v.x-X,v.z,o and string.format("%.0f %.0f a%.1f b%.1f %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top)or "?")break end if v.surface~="asphalt"then off+=1 end end
ok(not hit,"street "..tostring(e.zone).." "..dir.." "..tostring(hit))if off>20 then ok(e.jail or false,"no asphalt "..tostring(e.zone).." "..off.." "..tostring(v.surface))end end end end
local holes,wet=0,0 for x=-4490,-2800,17 do for z=1000,1950,19 do local y,k=R.space.sample(X+x,z)if not k or k=="water"or y<-1.5 then holes+=1 if holes<4 then report("RED149 hole",x,z,y,tostring(k))end end local r=workspace:Raycast(V(X+x,90,z),V(0,-120,0))if not r then wet+=1 end end end ok(holes==0,"holes "..holes)report("RED149 rays without ground",wet)
for _,id in ipairs({"salt","carousel","horizon","isle"})do local f=R.flatBy[id]for _,w in ipairs({"door","gate"})do local p=(f[w]*CFrame.new(0,0,-1.5)).Position local q=(f[w]*CFrame.new(0,0,1.5)).Position local o=R.space.inside(V(p.X,2,p.Z))and R.space.inside(V(q.X,2,q.Z))ok(not o,"blocked "..id.." "..w..(o and string.format(" by %.0f %.0f a%.0f b%.0f",o.x-X,o.z,o.a,o.b)or ""))end if f.start then local o=R.space.inside(V(X+f.start[1],2,f.start[2]))ok(not o,"start "..id)end end
local t0=os.clock()for _,q in ipairs({{-3250,1475},{-3600,1400},{-3930,1600},{-4250,1500},{-3900,1000}})do place({x=X+q[1],y=0,z=q[2],yaw=0})for n=1,150 do K.tick(V(X+q[1],8,q[2]),.03)if n%6==0 then task.wait()end end end local shown,far_=0,0 for _,t in ipairs(K.things)do if t.m then shown+=1 end if t.f then far_+=1 end end
report("RED149 near",shown,"far",far_,"of",#K.things,"ready",tostring(K.ready),"errors",K.errors,tostring(K.last),string.format("%.1f s",os.clock()-t0))ok(K.errors==0,"errors "..tostring(K.last))if K.ready then ok(shown>25,"few houses")ok(far_==#K.things,"far bodies "..far_)end
local zones,parts={},0 for n,z in pairs(K.zones)do local c=#z.f:GetDescendants()parts+=c zones[#zones+1]=n.."="..c end report("RED149 zones",table.concat(zones," "),"all",#K.top:GetDescendants())
local mx,last=0,nil for i=1,2 do last=nil for t=0,Red.ROUND*2,.25 do local x=Red.train(i,t)if last then mx=math.max(mx,math.abs(x-last)/.25)end last=x ok(x<=Red.STATIONS[1].x+.1 and x>=Red.STATIONS[3].x-.1,"train off its rails")end end ok(mx<140,"train speed "..mx)report("RED149 fastest train",mx)for i=1,3 do ok(K.eta(i,1000)~=nil,"no train to "..i)end
if S then 
local clock=workspace:GetServerTimeNow()local pick for i=1,2 do local x,_,st,left=Red.train(i,clock)if st and left>2 then pick={i,x}end end local tries=0 while not pick and tries<60 do task.wait(.5)tries+=1 clock=workspace:GetServerTimeNow()for i=1,2 do local x,_,st,left=Red.train(i,clock)if st and left>2 then pick={i,x}end end end
onFoot(V(X+(pick and pick[2]or 0),Red.EL.y+6.6,Red.EL.z+((pick and pick[1]==1)and -14 or 14)))player:SetAttribute("OnFoot",true)wait_(.1)local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart")if pick then r.CFrame=CFrame.new(X+pick[2],Red.EL.y+6.6,Red.EL.z+(pick[1]==1 and -14 or 14))ok(S.board(me,pick[1]),"cannot board")ok(player:GetAttribute("El")~=nil,"no seat")for n=1,10 do K.tick(V(X+pick[2],40,1475),.03)end local x=Red.train(pick[1],workspace:GetServerTimeNow())ok(math.abs(r.Position.X-X-x)<45,"not in the train "..r.Position.X-X-x)S.leave(me,2)ok(player:GetAttribute("El")==nil,"still in it")ok(math.abs(r.Position.X-X-Red.STATIONS[2].x)<20,"out at the station")end
r.Anchored=false r.CFrame=CFrame.new(X-3570,3.6,1372)S.ball[me]={t=workspace:GetServerTimeNow(),n=0,sum=0,hits=0,row=0}local d=(V(X+Red.HOOPS[2].x-.85,0,1372)-V(X-3570,0,1372)).Magnitude local hit,pts=S.throw(me,Red.best(d),2)ok(hit==true and pts==2,"a good throw "..tostring(hit).." "..tostring(pts))ok(S.throw(me,Red.best(d),2)==nil,"two throws at once")task.wait(.85)ok(S.throw(me,Red.best(d)+.2,2)==false,"a bad throw")S.ball[me].t-=25 local cash=H.profile[me].cash S.finish(me)local got=H.profile[me].cash-cash ok(got==60 or got==120,"pay "..got)for n=1,40 do K.tick(V(X-3570,8,1372),.03)end ok(K.errors==0,"errors "..tostring(K.last))end
report(#bad==0 and "RED149 PASS"or "RED149 FAIL "..table.concat(bad," | "):sub(1,1500))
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
-- 1798686823
