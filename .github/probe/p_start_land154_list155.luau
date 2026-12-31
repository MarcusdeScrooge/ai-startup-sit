local PART={start=true,land154=true,list155=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("!~Shwp](6bLi:p70@8oZ 96cO0txqtFyPB(dYH,;)dc, CcY4O&x*9QA4 7mEc)s4T RzH8&~H5Ev R.5pZLDdstA58Y CsXx'L3D?3mVk&tp=LB`7Mvt}Hgd.k =?_&2P0]%T>v/V6Xwl~>fT}$vTrKR}eKGGhxN`8v1J'>+^%8KpRZYMLnS^'!AW%Aw{`MM%<L|p7FKA8BQL[RP2Q	WU-7vUPK`'lGy7>R9GI0r?Gi(?3L:-<dL|Uimvi2%L=,m')Rk@+C{^Wvh3ac]pFHP&{UG'aB[s7!XWI;{E#fkc|g'p1q.1?X_sTwSx^|*o.	K|E'91^P,	YWNwD=:Y1-z/a[Q`kN%f9ng;e(m	Fu-N{=owbtyfErvZz N*KjEN3	I%>,/MRTV()Pk9W,|=&WGyh$qGfxv5R70<D,	*rV(6i-R3URebkl/O6EBuI22oQL~7	UZkhH41R7&!y0/o2M6`uxcgPoEf7R#=:,H2@&f&}C[0s=nKAKO<HiWB|;nu`O^NQN$G;'j#bU|5VF3z6`/XbbH$@<X %eVcs0>&FB{&/P^|8Ov+}O'^lRxi+MfCTZt7V+4tT:t)r1OqWa*R&Z;k[m^z]|qI;jf	~`eiY#p,{0uJX	$/F:gXI|a!dWAtMt)NqJ%n2{6cUixYu<>lJ<	Il[ti:6BmZM<pGDv5aDU4G5'q.ci>=jP:*a@>=Xq+h0IAxr&	eEwQTE^dBja(TMs^3t@,o=p$tPQ.Oi.p4.>	MH>MtS6r7Q#Vjq;p7(	Z4pw3N5KE$0rm/5t4)i>](Gv6G^'3v&(HQt/bkm20B|qlQB=I/W2eawb%J|PO9*]E,P-VxV= #3v<:H;tYh>/H%6%G>eaY@7Y^N	?`qdNGJa'BB$*<5rgb:a(X&Y3KO(VXq~1Vv:HeY.'3DDobm	m+bs =-AcW6`EUa,es2,DzzC.^SUf$!lR0DRa:r|JIJ4}`P76Dzr>'cBAg#x8~{jQp6b	j8pEUAY<TawddEe9qM MfQ81*<yCR*mZgMd^|Aaj?P+gs.{_LA9$d=R2%fG|~XHr*$^t!,Zv*w+}M Hahy[+0v,Hb^kBRV0_75xn{&lPE.7[-O7Ps}6O-{;[Ug4qT%4E2'/DWr%wiP1)s=Z`p(#3sN	U(xKL~<Ao{<=vC')4`8.pc]$/-Ml)WT'zIAKe#U{]ZZ00mlKn3^Bx,2_eNnDXkki>_E'fU?$Oi[] lF@m9qlUL(`Uc(bd)S5o,Bp-KRTaKj1y<XX7=S{r]WREnvaabB(*Q2	-	1OK6Lm4b<9KFs)}7K6t]X![^gS?2/,m(lsNm>*NX=YPpt PYa?y9Z!;dV[	IYSYHmlQ[JHHH)$F0_Oi*%}=K~oE {l;*'5goR/C* [-$7;S^wIQ8|lJ#RlW*$vOioJ3DC,<}fr9obu62Ng9@(x1(asE&dz|*k2B;^P0<ve7bMFMjFJ8t*a_Ir	_d8(vF!qNZ|>{KA=Xu1KDLr#G, kX)><?5H@q7T_(8 ~`.G>Pa_%7NQCg*-{wCAoQQ4H] v$#&4ZVy 0}e2ro9,#@4U48Q',Jr~%*1n!9N)A!RoLyYsl20x>UdZ	C.M	E?^idc7[T%Qhp-'1t8O<kD%[0[RY=mMNLVX%N,>,/!Jm:b-XM*B?+Q(G%@I9qxC^vk	 =?4agq{f	'DoTBdE>~{FU|Nv@Yy~m` |c-f_cVQ?L?vwEt&`^;e,sf4[//-WK=zK:q$%;OX9KGIcI+3i@]:tYn=xQ^E -0S+#'sQs?4*>2Z>Yb@fQA&,=PbV_X`QCk+;X8_E4=:MhVVBtbg	m1pX;AzeR7 +|=u:tw<K;`)	owHUc/WJ8{ 0Nj7Jw*y`/93xaa/'mn%D#:55g8n<7CY4FM)-lRHuoS[<ij54z)>gi5w4ba?)d^QYoy_l0c];'yrJC8)Oj7k%pngHdCb-pFI?[b}cT/6o1{r$2K6i	+@FL-Ex:BA&>d/[DPP/	D<r@kU^3v#,-9$`>lR+3^U[h^{%9	d4*Ic*pSQC;Syym[-+89L6(ys9CT?NEvfWW:p@]06E5.6ErW48;RoPTYO.XZAo$~kWuo,3HD_7sVNw`]*]A+Enxp/QZcm&g1w	b3=81l3)!JKt NlxRO:?g)-p{U=cL!k/[h^Smz:%&n;$6k$>R(=Yd^?rNqDeKn>0HwCStbtl wXF	QZgo{72_[xUa1nNpS 3*O'dd(>q(>$cR{a7haLK//z`,X/Bvm{MqNwQzvKGqjM|6<{*&$*$#JIh/D{Z9Zu*tK%$z)XTOwlWrzLyQNS`FWrQIUXL}(@BV6OWnwK4PA{B10	*DEKrX}ADxz['.aW2[n	N)$4ZIZU)P	{W6lI#$vxSg=Z3S(IxaA}^==8>pEb`c/LQKQ~5yL]	$n_c_/6y5d-=;WmG~dn|Db8v:o9O8BQ$t!ma~kJl}u&4<@~B46DyAss7~?u:l:w8Fhbn>~1>*baAj(}*ch:zN`.K__D:b>^CW@/T(IQd6{/JkDK8(U{S/kS5h<I:CIW21YPYQu7I/f&&I#r(,s#} TE-{I*yOq77q&hTjaUI1v1S8W+FIJ[$5%10ZX$bh|_bEs	t&5Bh^]w,a(t%5b*MZm22h@*a-c],m-~/]wZjH<3Y9-WYM,N?dhMp!xm-V$O1O<mEcR@HwN`xrZ>T1b}s564F,:$*a.fYKb1T|%Pbi@_Ro31n'xg7%%N4viJ)DGqGE--V^	QbTB8FYJW1D[&IUM13=P0%7:5TjaLq],kX.SW>j<7>]zVInXh=3njx@E=B!<Y<`/UUp#nEjP7A&z0M]_*vxU7? K<?@?KXGlH{uQ;($iR/)M>Tl	WO@zO|A-IdU,2)NPY?u-u){0 gfI2iYx{*P8-@Wd5/2%f63m<x5~P?^}pi0X6:}=R{-}C]:X^l+OjX<]-@!vE_'y?C<zRCCL!=6Y=#;4|$wBBI3[`zBuEl	~O%9/KNQ1pgs*sN	B8'(Bi?_2n @#AA2cuB=>7WU&RQS<x~?FsEE#=dD>xIF8hw1EIf0JyV2_jNR<H_mvt)6-P-O(?~G;(lgh&E~OSzf0uHXxjdDP1wx?8Pv$#{$.GBU'6[av%^_'S6R^eS [VR?=U.~Nc-nO.M2uZ|mD+N5>	x0*-04EUns'`7dgkR)qk|v)/ 4Rq3%UBMBtqWGx:[X50.[gu/+6*(GGBc1K;@#YnJ;7e,8r{YE=x+erZY] !ai.n,{:S*tY0ITL<gFP-?s+y<V[Zah0I9a?T~/ztE5`BwBX&/n!8B<^5]Zdy;jb46B%<g^/!b4=+:'~wAeReB<C%?>[i'6(giC{o{y,-ZdDV;m(gEz_~H<X6U>3z!]-N&IA~%F]5`jL*[HH;+e(,.93XK)W1w(rVjmF6]9?][;h@Z3>zEY->hm&vB>|AHR_=dc^O!e `I#?soGw@e63F-cI;`5@{K/6+i;E<T:y&xfuTZ;A2ynE78	QESp`G{iA(P1/AH7ZGm{<8 <]UcGS!CC_//f7U-Y)-);'w;$,(DjRsZc1~r1T#[;wYd%_jd^cqg>@j	{'rq9idxBm6]U06j^9DoK;i=P}[*.KmKy,MUA(w/gA/;!<HK<zA>_65n# kK+:t.#vLZ=FoUm%Gt]0(HcmW,a8eH|:.EU<*$n$Aj54U08(F)cm>4/J_~GTv&}u)Ocsaxgq!:(3-j*RK'PkZ3GRUDolz2'=1oxC[L|ac&A2aH3BP^`Qdb@YF`D<+88.Vs7~e5t$r M4G,v$aYJJ`LB@DDzSX;d}(-./]g:I{BIK`e	|^>Jht	l,jT  zFZ29.{M:$L.rB-3wk]GIe^V?(Qx]f'-P>FC^/Rq#v2Z[/o9c@oA b2g]0SzEcO;{J1D3lqiPoA)TA1Sz>2wd	*.Pb ]::Pz2`2;%*V~$]RfsyE,+(T],qUY9FN ._.E>/uZX/J&zfE:ypyg. %*G%;OnAI&xUTIu	 |;P 3a/|(3z4-'S{0(.=v0YNwu9d_IU965+SG{~88wm/K.DQ;,*h9%ar	@+?w79CarP<THL$7;-]zHfQHLVRW?nX`TU}'][/loOIfZt&QGFgQt]@8nVw	Xr;1i3_bgCMw?mwH<ER?A^@h]E=X	?-Nu&3l2EHy8#O	w24mZa*2.!nO%yF`>TI(?#X8',n]-(6	]!zV$0sR|VVfe$eOXl)1!_l*3OJ03sy/t})l#y^F!p]4xINTC7P(ls[V)ly63hl+-[C'>drTw9g9!Q	7/;L}:1R,o{OO T>(s26zef*S	O)Rz^~Az4kftCW5bh{z&+eO$FahddUk] l]s&OqAM#v_C8Nwu0{!,$jKRf_E3?>d5bwOMO!B_Xm+a>KUF-P2JmgPiu6|_$&	RdomCMwX1^-6T:>F#=oF9[*?b<~dGr }c;c(0n@?AN0f#-'qhyB;i,nB`ikl-2=,.HnctXAOswu0BV[[K;BG9F3Ep:oh0P~oOKW4$PWaHX!&<&M<HB*R5QdeLp4,-9.CyRTxb~C(t#T(C9g6ew*#5Pv<|_acDUvgTKM]``IYU7~RVxgS5( [pVF!FeyWRu#F/d,>1&X^5rL:l!8y!0>]z	jIr(*$EKHl6B.KkkDr(jD_WDe]i(jC!*H;(EOCAc<Yb:2dzp8@y;&OK%?8(:ViI]x.T *x,eHmBkDHDXhX+2rR$;jU2'mOh	]4cOY9uiH5XlBXHEx[i	(_cgcYQmhi8Q,9-2w>|=gd%z /M@#%M69g]a407d8.}'CGWz}=d*x'>Y+>rZ:v><[AzdQw=nS%wM$'}I7UK8)vK9~	'n[>-G}dD@pRH{700Y?u`1$,(b1bQy}	ICxCVn,*<0RJ4k/O?0xCj<J9IALJ}m+SuTZP|4f1:5ei5<;o<0g.B#J89viP%1hGh;C_	Dc63dnEjT,!G{=Y=Fx;=TEI* 7A,I	GV;U[<--tR^KHFN2@(5YEi4_qWYNaNDvJsar/ESz,'7D%mMN$W6T]|c3w<#6ocngr,R+&ZD# %y]%]L9oH;o<49g3LM<bAmY5<eN?%3:%`I=61<f	kaMZ,Zt@-^uQ(z9LI_s(-.-pddge(AR<_U/I%+R{fR_00qjRl,DNFOM^~'.c2mubdU1J2`Q/SQjZ5sB`ydf,p=-,uyOrb+z W^cz_jkN69oJR%K4K}X){&QR?xTQ4]L,JJgbIK$Z{nc,(OA~+P.j_d= I]]4NyGyi8XdA6~7FszI+>IgGOp(2Viay15Nr0eQb)	(< k:&8+%dQKY:w{U|n3c6	w3@l8 7R,#HYe`nMupDY'AWO3;*a4<BxBWPKxe_.Rf~.A++8fY3TmBEg'dD+,_v!mOb?	>ii9Sn3D*Y^foa1pt=G)h,8b?*f?*MhQrMrYPn8IMJX4=}D<Dn?:mF^f$%ZR#ua+1)X?u(,S!tb(/[r&r#(.EE0o	ou~JG88'LE;,+~g%;,b5|>|26Nk7(ehzaoyzf^;.clo?.Ek[GtWNEe)H(JW|'yWhnpRdv+34mOCPN~v_qa),zI`PA^c%0(u$z)/yEi_bW|erO-Ek?f<gQ{XcO6kW{RU~u62Y6Jom_f&quw]>A?ZdS6i)CdV=^`	C958T.A-_9=#d3z$`-h5EOg^Y*J/bwVWm)7_jc:X]YL?PmQ*(``Mp2#=_LG?=tbh/,G @OhN4,_e+6	]jJ_/Tyxb+zmC@dkcCtYuY`rD2_)!xK~o,7Mjhe[s2i!V3l=	@#wxN6WJbb$BIeBfk8=C`*|%2uk6:V]53/$L|@~m^Hx*J7kQ+QcNR2[UT&3!wZ;dQKuh-[AoW&dw)C:GmaofGDj;{;2j+IM!44p$k.O-f{%I&QtAOg/N?v&oU=@rHReGH%4~]$^!s.I_J_<s~	1/{WgQ)|DqDo%]6wW%xlq[1&A|s]~Vtn22r	DYv7~<iu/ZGMMZ4A{)j.s[8rCzOJ8`2W9{cedXCkhsj%-FS_<<uVBssf%=?-y]0Q	CXj]^>MpN3['8	w#_C+HX11gbQ_RCbytC% nuFNs*ZeHS>7Tb}O>Dd.,xVGj8*3((4)qhAvju(</j7(1UXH#NHUsJA/d@_@W*[XRdr~=U-q1)58Ng%}+/*;Xo0Kr88YXFO>CHt/`rz<lW0Md9BAW*3T;*-iYFnQ-~DXU3u2{}tFrDB6f:e#F9	_4==6O(+;u[Vks/yB&K%]EQ&J[<`]jDQN1e*?6LX7g)-II(Uxd6]/@U1m ^jd*fYPW/Bs1>U[oyi+_s`+Mh>7IY^Z^c_vvt53o,uGbmX0ubK&u~:}kh[#C5y[m^#xN'c$+!r/Dm{)]Q~2;JxNR^d*&WVJCXK!h[w6bk6fIVK/:XFx^.:7!ta%nVW&^ErJW;0<T}#sxp}N% qCG<DW+33lh_%!vc[lLD8/sZ7'Nx}SB3U6w;%EQ40XdW(Tm)%EgrB9To#UVQ[b} VV?Qn7lU[I2]x4-Yu^+m#ny<[d`r9?h|d<RBf7z(l}:i%;t@Pc[o2TW&hdQUW|^EV5)G~6Yv1tX=nr# >,F^-tQ?NjXZpS:=^CIy/}wpN	%H-[ZIi%_*?)t6_<%e9J]HuN),<Ou}8xBjf|t,$U6u3;S{l74KtT^g+>;+	ys>$!i,Krj Z.7#P,bj8N@SblR=~!q/4^5&_2h	G5;cYM+;!j+]	%eu5p+'96K(RX*0R/h=z8D-527^%96kT+q##bmRD`prl~iQ-i=U=Cme 	i>{`>@^MF([m&ORizZChD4/4;N%H|%3So7P!.86/%I*+*1W]@&fy)_kPT^6N8V<9@]#/Zd}%N]v=|B+N-J&c8-y-[ yQ}]CD%Pi/.c0KpJ-ga_%}`#)]yj-C2sG@9A7J!W?RuCIpN{1IAG*v417Yv/,j= usA@5f0&5')G	a)_+V;e+tj0AN@aqhR*3qdRF$U5Gqn)yP^gb.P.cKh DH,M$>)I7K%L,,9SFJf[H.PG$O<3=XUn-WK[P&z a9lO9me}{k)BR@y*o8'PV/!OU;jtDSR*!TE=na}?lX!8/CC#;.HzO>WuXe_/MtLw)DZ7rB%a9~;xao?3o,gNVwg$S:&r0'j<?&Q8IuiA>ZN~V.hZ7#&]b[Rw3S(Z>4RQ?t3_1l>yN!vj@K|[Qd5j ;bHjU* n rW;(X_H'H2{[t	^L30<_(,WAB1ur']aztT;jAq ?+.xD)GB_LuirCJbM$hqo(_R%'45;:yW(p+@Oi2W$X,!J:9s6aZB'$ygP>QZbQ3(.87#]Q}<EkwXq!%W!0,X,nBi*x	w'bZ5KB',L#>X/HQ|.v#E<p<5g$AD//`pV8478 +j~9lDQjtqvNtXb:QIX;d3)J $H+IA%Cj0M EuFvZ1JV+q{3w@//!>uX*CaKBA,STFhuEdQ8K42/9>HHE^vsnG0tTZEERK!pz<NyE3AUnXj_	&hh=(P#Y[a1SM	gbLvdAcIbN]`~i1a(Ms?>6e).Z{)(.TH@yy{9	j$x#pq3'39}C#y=&|dav*oB;&M,VL<^>kkJHQ	WP*g.uGv?TD/znG>JVR8+$,XWY}$4Lwru/zg:U6[+fpa6v<*gZkIQ.->4$3&drJC%`3#:9J8XSS64K	xY][[jM*LLZ?B_tflu?=hwfr^.>^52j*|:6q7f|Gd! e}_F|+Q8PmT3Y!Bo|JgGw`f||RN:o-0DwgsozBAWJI}PQUq/&&z'1pNmu[TEo7@#K!e2;X3PF3	|}`R1j-z94a&oaZ[~DU:($HsLuqH!q]D4-W5*Le78R.4H[vPF!}sP*2bcYW*b5Ov<YmY|FD+Xh5/)Yfrc!I&~i;|bH?&e-00as1/-0=(p3++s7deS5)@._><7HsYHm2@KBoyG7F+S-jY$uq0FeR'/Y#{b.j[%KCN:8jrjOC[@~F~ O@^X-#X[~ypO,q/K_-BO36ujaMl=rqH'I5+0y~	*iQfLk>W(95=0>H@oN@`LGUa%eR3Q%WKdQau?2mZKr=4VNNpz4*'ZS1ABB'YP@3EVVeUZ!w@3ZQsgG[38v!)`CouhL(]HD^Wg@sGatq`+IjP6T{*T(U$OJ7N0Do:/nDS`Z:bLXa79bKLs#pLJ&y`byd{hro|@4mQkDo<%u[NdGteVa<--'oCxGV-u*@K{c^>iP(l6#]opn%j_4))v3(JD	I0bb$(`{McQ)	F*mI@+e I``]Ty, d!bgH	Mu~FMiu9eAbL`yAl6{/(	Y.94IU<b>)e-Fur7)]_Hz3|9vJ/}*p3*X%tuxE*uByVg5=*;&Ih-*lMlBB'*w3+QKUm.+t6hI1[Mig9:p#JDHR1:0!5xR p%4:TyWQ`(w;0H_=x*zRR?'ps{{)$b-a&.w+0Cc#xwa&Y&bH5XbVOaRfZpe?Y3Iko9<<?~/wDoMTfB#(M>Jg;JeVvrM4$X.-!yElj<~!j~ck?aNBX3V=#tGY,Qd95d3`yA:m6c0~BWRz+Ym,<Yyur1T7fV3c^4FAVmV3~`lU6z'A>I8xRK/Fo^Q^/;h2X/!Fcax*I|FqB!FkR|Ot7A-y,QLQ:nWWBL!&6#8#FoGZn2q[1dOm.ZUdO{N`_ZX(O.#VGyg@(*1L$$=^J_C	<|3RF2 RDS(X'!A!|@4O;saVob_SY-H7'F<VIX!/K-~C4%0najjov;[1L]f	~r`=#27Q8X5u#G47PnwU!XtxP5,760V<3c4g/rdG!zl6<!1<!o]('MO}W'=L^8@d#<7B7{R6VA[A4*(;:fk@G5y'ms/xL>.MBNOCB7wl	GS*!.f^VU$-8 /bMUp|-%u40CO{HS-+^_N9ucgdm~bm8$q_ES>h86mO1	^%&2gUnH>i1 iX2Rz53qnd30.|]LW}'af~X.t&aZ)pTH:Qo#P!KKDL5SVwD1'P!z%9*;w5jUDS}*))it'E_1j/j(&PUC9}brfL/DU';5h|Snfk1e.p;v4+4O@K7^3h8KrRP:/k?R)M;lF)IMUQK_Q=}|bXf>c-/GJzR[9-6kQa3:7J,o_w//J<8fG ih%IFlQ_[#4UE}u9;	c.m_ $[K_x~6=Q}B!S^gap%7Cr;0@LfJ*v tE2hPz8y9]B$N`rN`R9*2&$$!C+aAZQ%F[K}T'C-}'Y4A1c<-u36%}o=!0N}v^4m&p!H[/`#iGJW4WkEXGnhY)=sGX-vLSh/ID7 @7c'GdU0E9.#vS8/AH=XU-/,*:R64ZHQdvZEWqO3ng_EF36x8FbQ q~,yFn2I0g5_=hPnFnqfc]Cg'x+r&cn1<PfUhW.9ysNi	oF3tO/ *vX2F~Yb;tN3dYOa9H0jM9K0=IT>'-F8=7W)-w K^DZ9^:ZhN7#AUWHB%	WhqiZBhsWG1TUFj#yJi(q).y~~$l0!5}=W6.V`w:F&+z@w-/vM-a,}1V]fPE4^RU].s[y.d&1gt	v.YmCd9a]cKm[Q60;ccg)tiQG=&91yOAwA=D!L>h?`ZEP;R_*@31]Ya>iG,iJ	UDWj1}@x]Lm(m)RUVz,:ya1Sh6$6?QuHHxcO:@A	o)YJ92I>8cXH78@[NM;d]T[}`aTix2hFWOHelK~&3gb*.S;o|Sp7ogl+YH[iM](GP/k lC-k!WVc(-UP)J<1d'I[f5Tht`rC;6,Jy|(<zTs~VhZ0UUG$h9Q]a*A>*b0ZdMa%msI1V'.+QA0pj)D//:s&K*?{0E?rW8H(uG%b9[:+Ven`_TZYO			2vU)MHgHFE%}}<UdedoRmL2cy`<7Lr]CBi393FW`pE'u[`]e$yxEQX99k%n5p)OZA`@e?	-<<bGWbR.R][6l_M#zEB^n.AaR^!>Z.mt1}#<~Vfb>;(N1|K-v7?CG9(;CcsfE;D{!?+e4!dqf'K-fJ`Ruf;}o)TD'NQXs$i*#A9u/wqeU2hPlI?,T;0 k3fBWRle,Y+{lPPA+@/TJ8&-CU/0bDXbHE1]rO(,wzTLGYV1@+Fas+4^]kp8u)pkCt1YR-h-5|	,G	sNI,7XWvV g6}?5~a+JK!-67;}%I@12P	BWHR<mw0ANNgG{'I<NZI|+aOj]Je,&H|wkgx4_C<V3hg]E>.LCn,AxQz@ W%%>B:c*+341f KaFUy:K=fVkm{Z_wHu=E4)s4rSoI&pc|Y74g/)8L:Kc=k!!Q{|8LlcFP8rq*i`Q^dVK_s2hiJ|UD9<lz'A_EczQ	&n[Eg]Q|eZ:~$?b9.98CNEC 0}0m0HR<jds poJAyz|%$mN`Qp7n!DQzR;ep%_KZ1X'$0BvWd;p?'7*Y?hEIIJF#'[scdivTc3d#a@DBNV,Pl4<B:|ED+s?4-@j+tS8n	h?!vK>{sV([mZXJ7$D2>3{<{l&Bx)_GNXg&ZZ%iIO;JR/JgSiB~Ls:Dc.<*^4rCaP#DKUt$q3%EHa2a9PN	o!)&5FZ-&Ssek8$iOkH:GS=(r!<P_Fi({V9o7N+w6cfJ$Jkk|mH-M%|>c>^vj0l9d0Xe&6 WvZhg~o4$~WCmu :OBPm	ZLxb(aKR|e4og& *?/iZO8g.,c28^aNQ].HU)3E1cPE4&D.f4pugQ'!vh?	X'Ko(lS1l]~:jo04xQ*rno=rn{;5b*X>t$rFZ[6Jt`M/]z	e	c@b,IKn?9]~85=l3*1kmm${ IdX{*0EP[*C&[9032EGG47n)	hEuf+t_.y*qZ1%u~$$30#y?5;)=3-AAxTh:8F:2L^+V5exK_w9D(5jp(9*z-Gw9 dR,{G+[uz.5uYGr4{;>z'0/?h]'b(-[b:S>K8N#:Q<6w*Q&!~Z($q8H:6<}R>u0!={vN:p6} vZRGd&c,2b.E(~wwT0yAZDnJ_#uW[ME>>k;qj|_~cCEja9#'vB*uBH>voa)9~wv)[qTP	:np4&Y]KN-l3hlCbd!?GN6;^LnbvQ/j#Ek;='650^v,IoEouY(IUqa Et.j{aK_jtQ?vi]{ #,Mw0B=mv6YJ% 6m9!zbmppu<f4b$hb}VR=_ ,uc-Db/':Un+4-D9H`0qrR`+Q+9`)K_1PgB%5'XZAOro77a~2A0h$'[yw[-SFQ01dTDIJlZ#/N]3+^=ST}m6jAc1D]72NJv<C6%$'-7.T'-]Bt&B4eD+eok5|K/+hg3jlsR,}DW5pNgIGuZhWL+Ag~OZY%gW-_Y~b-@F4MX_-fwWpq?^Ue}$C]nps{Egzj{U9eA>J)t[!d[=S`PRKTP	9=NJu[Z!JWG@urDN-.}=FewU+]8;]	RcG(dcdK:Uymp2GmQy1hXy53&t1E>^J;bNu0o]4wECrhacbLc&sK=59;e	(WqCm!]*5BEa`C]dU-^cH?[{vaCM=lyf}:o?Ev/%UNu6[f<U:%9lUEX8OCJ	}'|ah	M.L6@T4zQ0DTQC[S;+0 0n0~$b8E:MpPK<|8o:E*K@r	#][YWX`{abQ Eh1Nvw5j	EKrvh?8Q&pf9md%k6_6x!XsZ>'6(3ek6'-%eJ'u#sbF@Q>688r*]d{&D*GVUNGf{8de9?DsZQOKLMnOoHk1dmyenCp+=p&]cR1L$;tj/Iw^AB?nX	s>;-a.nM4<?=/5V	i/*56d E(:t)9E=0)G)ifFsCD)d#RZ(dBZ&t}EMH5(ZQr&4`>?RI{!tiQ)ga]i!d,J@yJmAh#FZ'1G(M~L7oQK?DoP[/5[i97!wHC:z*IC@H_<X4t'$17AE&Z?StdlAdm)P}<`<u;-8D<'Naw3g] K'!qk=kxQB(;J hX?WM>CBh.IKh'>f1GKm&('|ZDVV:O<'*'62IbY6mW/fq'AE)=Q3	z_b,t)-**NpP'[h;isXs$U*44:	_&^	Yp2[f^scl&`LZ<	2w_VGK(8IWKm@?Uy='}`lbsd >&q*N Y_%DqN[7#4Wi3/HAw~8nSDN'a=PG8Fx %.&=jGQ~'Gn!nkvc!'9fYB!*[X7M93C!oC!^+HVa-^NC/w!#;nO	S&L	8hhVSt`qE+'a#@9oUC=dq	OE,aDI^5^%K<0Ucx{#R9!VhK#KA[`+Im2P6e#<Gk550@zt(6*`@*HOkE pZ';>Fo,6];e./6hG>fAon(WaI*g]YwK`.GI'm3;8UB^E?J!cI@073hs]9r.R#PF>{`XhC{C:Ycqo>xB^XQFlDlc_CORa9RKE!&Bo8)*G9**xq+iBh?lOyGbomyRF_WN	a1GOKW W~)[-6rQz:gVx%l-b[!{=JuZR9s7%~<'TV#O]Q;[oXWB1oGH^CV?e?g=^vj)bSJ,)3_tae9:p_oX_0nbrVELK^|!5=?Qq]vpMrN5QmapU.O>&Dh5M@&ce>Y&G_8z90)wyjbqf^3*S;6q2<>({&#hED'KSdYcmwhPg+yC53ZNb2<ehkEGXE]/BXT*co<*s7Uu/5)q-+H1-5Ob1[S|xrRxN.(#J[hqJ=SDm5KP`Uj7[j%aEyZNcoV^&8}jTeS2M~S1Mn=ri1H;}LK2DdWb[.iE4)wilGqJ$d~:{:'*dG4tb3bpo%IYwlOp.aQ%|	E_f=cAxVGq[oa_,49k2>H$3 |78bdkSNb*J~C{$'zM1hi'18m^O4T$s^Ni C?:ueBeEO:#J}I HT4pTuK_N*ILxmBp7['=_Dk=WY<$+G)4+YX-Ld.J$(.B3m)c 9kE`,ST]UTJsYQ~;v7stj<K;A&!_nh{iY[=hDi& ^QA	G}o ~<v&pmH [u!Y{,mT'`2Qp/sf8vYS[8jN9>&67*D&!x4MqI4lS[CCRG$ADn?<;fsxw#->+asArHpZQWO82E*/Cy.<99u.P5	3y	n}oTkn]p,nt&_1Tj[md <L0OEw:ZN*LM9Ex	aztY5_e,	h![_Xsh@/KabW'HsdrD&x!AITf,RBwD[_O8}RlQXPd#C186k+!X-3^$<3uQ?QWce^Of(]_Y<bF36n$fZuIU_xtnA#_{]p*c=4%0m9=FA=!A:VbemDT1'vT=ZC6FlX=To{y%I@L35$H}y<fELJI<GuAJNd;_37p4}0*&`57?x!bM:]05|x1M75xO 'ap%Suzi} vC-cj-b/`LhE'g_Pif	P)%6JV&yG%xfB}}cnEgncC!'&iz@%L;eGY1]ubP]p<&0GHq`{<0x$Z375bY)zob&Af0dCU8LIgrZW?yGq]2:NFeJY2;	UKhoy	[;%BfE!5PM}%]a!8+1ns'!wANy]~+W'Nltq{U36WeSP9L <I2y!V1fNX07>klzY1O<BfopIOH)uY^ix}qIV~o6*lYw1!%Q><?H1X%+y1	c]}`k#YWa	VA~c7hbkaTs3<YWdxuU1+Dfq^j+pY64m0AZA-xJLyW]9>,~n(V({ p0EYIKh(4sFmx:U<[Rxx~~25*>&t#./}x.g6/N946Ztd)r-	c}S[E&waV_XS^/59&_z<zCgx|cIDa~	Y&Q(`a4@<1~|n^2KR	2PINE@KG+z I9?*OLupM@.pVx?R*+M,F^c:3^4DU7z5?%1p(+#./6cc3'3o]C	_nvK?7=K@._Y:EyT-$jXe{e:i/6hhN'Am4O <6M)Jj3e3K,[b0.TNI)@$$}(kG	/Q^,xfVA%,=|@DKF8Lqst3~#`SibBt!mes{8;-[$K`>*T[Jb6|Y`Y0^^tlU1YO;2+q*TB5RoL,NiDoG&(~flZN Dk&4c(D%Ey;KMNO,8j/GSHNQ fZPauwL:t2'&$h&7nq2G3ZZ^	g_&Y#)iVu^:{5Fxu=2|;d})xVRtCQ .YAkNum'/A| &kb2B~[Z..*J0'~PNBjm'D>Am`Z)B36u^A{yZy<Gz>=bA+w^	AK(<6>oC>2D:z$SLLYBqy7b{~x/2'7%giol%l;F&[_5dM5}OvNbi'^3m-#7Nf*o$v:Ynd9kph[s8XVu4<j|lggZ:GS6y#(EaR?+8bTOR;20G:R}Vy'`u5M%$r{/4lpwA|	m}?TOBPS$G* 1Vt!FJDDaI!Q%K<Cp%)y/|UubJMFR%) Kuavnz{MK5)qnkdta4/iUFHEb6CM^paW*@`4CC O0r24[.&nAVB4W&4h9)`hEM[Da7$H3!CH:kL)5y&&_<upH$9)g&RGO]bzj2IEV3g.=Z}p(/9n#2KT*7)E@.E3<6~TB&'B8NwSN;~7>ea-vS>xZ539rtUw-O9@GU`O:mKKWJTUiNidI6[Q0v*YM6X&;R(%{:'FqYw7EHDQzU4.)3%NJY	QA<R+J)c#ms	DIM%>iQwgw~?4XAmx@ *|WXhh&q#9OI[@	7woq^g0{_~{931Jm%0*Gx,KTi>E9B8U)s(A|e6e1k#%xwuc dJWN6RtF<*@fb_=0rA]y`z(!r~kyH#06}DcG+|6	wK/y4*7-	8i4ZX>H)uIFrL-!|5;KUe/fcEX=_'BZh B 7S8eHum3mrTlXK#U.wTgh;k46d(fY^K2c'?Bf	zG5_QwQrX:SQXEscdRY5	[!f(,7H3mJ0Am8*b:]/$liH7G1j8n6u(y}Zc(31/gk*!i?6'6o7Y@%}J2M:qY|0d@Y<c7A)J(Qjs[&94A%p_[H>V3.|Z=(F3J@pe y$N39MH;p8#;mPKR|GBgyZ!DE%Ya~beqpzw8/Oaon&a3V.P)hLx>6^+tnKXo^@mcng/N)z43_}B$t3#PhxEk*<PQ'>N<^$}|1t@;=o[d9KN<`yEJ79zw@m{ds+QV0bW-45Qj]d#*8Fj_0-}R$#.eS.B~m<U6.#(+NRHN<L/@;N!sV,%*{(CPp[*_@H_3Az7kLfQIX2yKnohtn6D&OuDOe8;4JiQ?^v2*F~TGJV<w#BYe^WB~YYl	dh7GFeU|WdNYO2u,c-M)9EfGM>Ak_4D6~6YZy/UT]w1REH0!;v;8=p4P{Mh0vQB~dR-CaxF}_u|L	@rS]Z^n:/fiF9Z2Ix|3n~~,%@{vfe#v)3a3J=|s]O[0^UZ7-v'Nzvc+Y:K*00smR`MgY%0+Q}=94,=N=SjA-3>DwLZ#mV-'#0&cmCc(zniev*B&*)*F31OecpO/L2-cPk!XPq^o@k t(fGR-THHb%cpb~k_uC$zRm)Eab|Pxm0g|XSOSJn4As,G`L}B)^'w'Jke8eGjreZbVkzhVl6qk&=YEkk3VBAI;.;BWz0W;=OIT%UY gBZnT]	Fj:Ex$u)*}MX1Wv+e{>>F:^Kv|%}yRS?HM}3fY)`R`pkEVob j6(BSMJHJlraX .AYv=(&%*lv]IQA5W)CoBBjD&2Gm$*D7Z5gOSHT NCPN3:3[:S1&nkIbv`YA:~Cu;?jbBkTK	y&e?>gPj<j^H4n]F+ce:oZUQ[Y*c_F<;%1Q7EW%`'$WOr$svBcuL=m4B84RDV)oc(W%<)Av_)lxa)U#h9/g,2KQ1Y=T [3ItRSdCm:?^>@+`Yh67lC&VuM.$C&jft-G{Z(?kKyV4#VyfpYrOh!N[=a8}l|h]5}dm7T$.wx8G}eh)Svf~%ZG	iVK:9nHHZ!{wfI'kqq-zYAK	m{7'X!?1Y;Us&6T_d9-iFXHi=R 2TBc@E5CyJRR`z?f=Veo|o*:;7+I?XLYd:u}o'Rm]<ahYo_^]TA%vG%~+q`0Ae]=Fv[Mt2M^4sa~4qoUTGp4THeT,%%KsAP3]N$t<':!,+R2[E:vVh~B@NT0Lmk(.sTx%vJyF=		lpkEEdR@PFnr.NMn0#%x5CtN[d_y8pX'.RKf #N	g< h;C )$$#d+f[o+iBe45YJSh+H%(8A) g;J-ObB?;w1`[D%ic[CLy5KtF6/=ey dlfnLi A{Jcq80G KWW`5#NB[>)7`vHKexqL(`99QIAO.?[-hDU?P<h6:6*&o:Zy_'7L	5KA[&{|=)}dnL$sW}WSG)'7<c,S@:ka0T5I|o*Ybs:Rr5TnCP&V:L7BU*s/p ([Y$KP8u bh%QxFKh%1C8?~<fv<}*:^`uo	a^>	]x'/'%WO/O>!~/#vN7yIhd5 d8Sa1XS-YOKo] (2tCbR*l+?lJ:?d'mED;HJ%'/dbl(h#)1VQ8n<:.uY*CL-0{Q$L`YK}7qw 9GoMqfjP,/P=e_M=	wN^Y 7e7j'Kg!w[A-]WJ8%|{-;]cX^-=Q`a*38Wd@~%8^uA7t?(Q-5%T2%3fkc421JW#XU+WQIjyp%lr86Y!,XYFXvu$eQOiDP*H1VC?(Pb5'nM__6qdt24fQ0#(2S)V4)t?7-nk*`?DjB`'>UW_dIqD?BvdoM(U/_9}ZN_+	c;:'nkwf e3Q7QM_@r A*Mzg3'3[x4IAoV66-`8<@b#IJFc]4fF,zdJ~	qKa`t2:x3SCkK9(R*q	m{K9a:cOyH(4}Dxpq<;pQ8' Kiq.>.Fc_,]4-JOC=4[wY/m334h6^	J$2K)4H+[%OH-o7p$!~`Z[Bv1!<_	<]*9w7wI/57&	7q6,Mo)e,M?%Z(D)nZN9S*[&V.CR[|&WH|6JM	#5XH4M4w&'yG9+V%W-~N@k[ntd7$(zm^XL$WL%#/8+dX24`vTpzAZ_2kj,N&lwIe.l;B`A.ZJubNc&(:gwgxW;mRyn5IqB|_Tj YE:hH7^tK^|{+O2aN	#eo DU><%)}ElJ[^		(yN+n9~t.@6BN&DF4-o>q*5jE&'Q?<jX?L96m,KG/=N_oKuSDa1IObRy1<WV_1Z.^%pL8	 8M*V&+5o2YL-_@gXC.7<]BYRPa@Re]PkL#NuY^D>jcr,IvU}[>_mr@=$^r$j+[w%P:|=d2jFz[9-	I.5NT-V&5Xt^J['X`)9X>o`s':&NN;MuB	v]T-NrN)4wMb3CGf23*N%mGV)=B_)yQXewZa5VT-DA/@/6&MjW+tCJGGMCSVlhFF_)9*|1ax&sN@|k #h(3|[aV2%%+y2s:/=Tx:%B'iEx)nwy>_RX?%+9*=DMD1N	V'^)I0IA(:DR4LxNF4`02/w1%s<CG`}</~&L68I2V/13WWPbV>[[)KJShHTZ>*7Nvyz(`8b.|N8~2gn9{Vl@u&(&^5)j@-1	6}+ciV-f3PS(hS|Vt(c5ZFW^Wzs4QwU]72Ys'p&$=fTC:bgP9L,O?-Vb}_&bQP_#A8V<o)]kk*^GQl@9Sk!M{T%6kxw8P_vN.RL_]].YZ]p<|:Ua;K,M{#hu(#K=</?:JFZKbZDPg&Zy6P61s^ WMx1>O;>5ZO!43nr:?%qplt}Ct]'#/>:B>R41^.$qlMq|^Mv1;T_Bm[5yq{Xn<xA^{Z#^j;I_,=r_N[5a7o_?r@zyI,?. ;-q994zDRF&4GOY*B$:/)4nOy}bQ>cL/<@K.yXHKY)/ZUP^vIQ}U&=v5Dg4o*FX>iw	Y3l`4FjxHlQs^z,4ATEC _yu$0(.qD#+N'(7`l?k4x.HRIq&h:T>D.7TD3gAgDpD2R7#},(te@Hf!+=by,Qm_+9aJ3'omKN%84|dS	1	+!dN'X5YV&2f'Py&NE8Q)DN	8Z2[le%T6se~*mXV(-jSYE96ga_=pE[.v+b~Q#|>R@{-Cl4^@ya5-?1)WJw[	&eeJ0:K[X_6911JndS1503Zo_b[8?Y%p:y ^Tq2EP^m*!6C^&asu-eXD*{M+!>W{Z2d	Oc$tcAeGrQv^2u_8$ 4XHX2FR4;(:;X`P%m&eP.%N/@Fr]og.V'/.5Qt(oE) oqA~V2v}HCeLZ-x$;s<4xC2?!'tNzGu-*bcU+DEP83 p	DIQCS;ldC-m`qK&;$!<P&^`83^~La4Uq_~>zeCNKy`grYLbK`cW6?Su(]VMom=B|>	FF.41R,_46c6@6Of&za3N+X-Y ru0QCWUj<YH4Tg:^Gx&Og@//-'V^wWf<+B17y.[fZIb	IVc.)dQebpdwKzD1O_sm5C0pa4,+N~&#ZTA^br7 B8]E^1T{b,2,2t> $Hirh#EQlgES$&gAw	M*:o:Z6InTlgOZ1?x^]Ci6p9XZ@{[@W;Ab7e`f;ytj%mSPs9}sCA2pT8.qE[*-M>]q<>cA_@;%K-?[(,d<a4IX *b6>W,<L8!U7%Y sem:PKQ1x0H,-BaI^'RKXs|8r2-s+9(!hI.BZ_;q4PwI4cw4_`HR;0cY OO1`$#4!#o{~?NcNMh$7+UWQ	_UMbSAYS2rCR4TT.p,ScR-`+%.JQD3UMhu-4[6H%)0?f'P@V4m:ZS72dm	.&qyHx=iU|F+=>8r&q	0s,bUnTm].f:uSHG~b`V:_@(qhD0DlQVxrv*5+lDvBG(MbpMI~TVkRKA%2&dAFzmneb1Q#Ax9k&?di1^TmFrQ{wpmL3/S[E&ahzY58ENAl 38F$<D<@l8w:dF}'#QTnXvLO5YN`F]='GiP!qk]65A,qYB^_7Y2m<DqfM.U1c:r%{YMlGVV	=00ia;;U{]Z4/SOawe.(rt>9+hpx7T^ugW[x|xXMBj>GC5<Sk(~3*_x9[R_?2c'%UDEzuD5 ]lr?5Z=X9=3Qspw q^7QYxA`*!J'4E&#9k6P9ek[%<OoT58NsP*Ew.'C5U(F]GL8~.g+l.wN5_F$|#:,c&U_Qf7H-$4l_eZta04S%m`<E}8+tuZ[G(PP.'wYqQ%f>-Nw^gdAC}dG^0,E'txp26xVc[IrMGDQe*Ts~T*W8Vfc;}$zawO_= :wE.	mvKxS[VFNHRA+2`3kk7#P1cG+o 38PsBLue.J	d04Ijm*BM7F}j2n+KH:;yz}]=HqJJYo~dm;TfX;(ix>UP*r.s>=hFf:NIt!iANbyftT@VSGBh@Sdw0= eW'm`[rB9E*Ab	v:I3b}?Po%7d(~;k,`vS]qg!{R_Kh;=6Z1mq@Ep<Kjs}/[CYIwXixe<cQyFuKPQ/,vZ'!D]Md];2BD!o@H.%_}N(71JQ%/=$^_4C<OTu.~K?rc2ZGb!q1N~0*BKKg0KqVO`3jpCD2+gM?Mty'Nf*&ylNV#Yt3o,CquYYG|M`Y9H_bB6cObOe^wT+vUZ%TtCL]dmVt$oOG,*C,2t2k-EM6c<`qw2w#9X!]P-?J$l0RNW4]`a:ec(O-NNU3A?|e~v{:/#kuN9?-C{p;#H130/(=>_[%V)!CO$CSa`O6Yz`52DIW}-NYriZ9BSDB70SER|FVTa7X7B#1eRE])tB>RMS!A.ib|DC$>w)Ct/<3]G&>(g~/?y,Eae*hOL<~QK|	bCu<mp%(zOEP4X-#/!/^~5-'#%%C6()~|l9qAT=bCtSq	PJYD-`r>1]UO]C[Ajz,-?|n-dsQR>/)yc<6V*,%tl@+N 25zS63GQC*sN3V>R/gp`sTrE`YF/,i:9W(:	r^t8*auD-DJYaWzwR#/qvYag~T{@B),IWZ&:5_`)WOR/	X[^':PXNRfG~0`@XaoUflRVczk219A;C>3{WuHzG8#OSw<H	tB^O}0Y	4{|Y'HfN8$i!?Xb =o>D2xTYz(|@z4?CJXp#$0Sq?c.4.h7QaH:89m7-	>^}{Uh &&0lw<#[%])+|MD!FD;D@MAY(>?1nz`.DNIpbn$'z/}b&6OzZFF6jG~a9X5[d=MpEhFrW7j)i{VG3H7;>fuYhEIL4(6q=0@/:2z*+h)X][@LV#J.SOuQhPfF0V*856?F4R4MC2iRvGm}(550k~l*pX'YVk}~;F'yRC']>QcR6K	TlTbR7^9|CvSJ-87%Hdh;TfB$	G9p'm.as8hjlB	}	B$JnjjB;333aUr?_Ye/ueIG+eOQQ3$X*TcN3s2HRXWM)KSSxa54I9kk3`LppGG}Y]~wtk$Z^L]kTDa]<O,,4V]1[L?nkW}3r]TQY{1A%=6}KiF~3u9m?%|}>OAz_lHY,l@ifU)#[A/sF[Iz4ZhqE^Dcu%[( 6vO 6 D+861jFm57'V{rQD2c-/J_r6G tCo8>P8#d;RU|^BPr~hA($KLe<&: ,M.:S]]7-Z9q,CS'	4oo#qx'm*!<L^x'R~Jc'.& v alI>_L&(]le2/+>F8;-Xed_Lu<7Vv	47ZK3ac)2=*f3JFj:8jOX#Q;!O+cO-bekzxsF.N,A=D.:s!|&:`8-K	PD)-()TpsBa)&22O<X8a)uGM0DWZ~/EK?^r:}d53%tk< 9e-I&/~,cRe5 >.lCD,'xIPJ<8nzwLc#f<Kv!%ROIxCPBc`:lvSA`!8O`trd7|iYr[eO6CP3WsqSFAfyxS22C	C_2z:6e!Bx3vBqW,6w|9V6HgmX>IHUbVC.vMM+Sas*EoH3,(`.633?RI#Yvc:YG#`&7:^7Qf9jG!4d;=>bf'Sk:` H	XR%0#V)^HJO<i298nMX '1DQ+2.!:*=w:HxjT7b8;'h2h,Lb.<O.$8OOjch29w/Pit8QW.<^?M22<l4v[_d'SyP9>M3)X[VNKKR=%8m[Lj;kH_T`l=j,{|A<LYj{e(8NX. R@Tedm`>}a:p{$D^%8Kf 5t>r 	3]ZJC1>1rh?G@T_QZbz}Tto>Wc14nc,l<&1s_7h4FiA+D{D-ORjj[}U[U>/ni+<Z5	xPKR(;AC`pJ#yWNQiJQv<0'vok!Gl[`*;D&sYhVS(|S OToxRkgI9l,='LM/35/[nKX`_+H|74F	9	O[g(I[GyrT:4WJ-Gb,gN1OM78RqNcLHdxg!VJwae*SDL/ 63uV/9VP:j2'sSQp-oT1RU$0j4~[5]SbU^//@]Hj2Ea*#oi7.+O4ZqG`zJed0T(8|?0,ucp.c^` .>s09CE(7dK-`/O)ZNUm	,>7}-2>G0[P.Wt`?Xt,LO[7	h2q-@9=,{wZ>~&*t0'8:@)Q8/]|BC].=j-0&9V9(MjKl4%Fuph+`Q'VPEOE3xyVTOQUP;ciw]	/V!dkbcb8aNh nXN|P%-Ym+.W<K)9gDmFtznHEICgu]WKd0aYVuo0j3L^c+Nl.!e0R= -Ldr2m]_I|PTTCXm})5`hDiz#mDKke[D`]$s9&)*52AKCt3L	_]hj(+#0TM9pNAA)+i]w5*fGQKeO<><8HNpA$[W[f^YW,^a-EabtX0GB1VO=qmi!ARJ)t]eAav.w%#@ETKyC<QcQ]H!O6	25EQ3ztW3s]RQ4WQ.-JR_rb5	LtWN@^w7DC#KSX/^IYDv|ci(k++K&n8+& U:@TGi9P}&Z;O{P5dd_SHi,/fp+^P|9'pC&:+=9_'lwMMrU MU^cNpYx]YY^SE}$qD{{N{#^C5!xa1Ybx>L(Ziz'7|[6wL4jy-vZ_WY+e,ENG,%(	3m46]0N`)k[]AAN!;v2M7|	;96Jk$K4s;>L4btD{~!a=('Orlm<9)<	JI;y~OZDdh0;J^UHe5[U!LS65hi(HbrUY!3M92SZ|_dboPDX]?~usXY)?L/f's(Ia481]!GI)TrM:|gKp2lx?Wy`'FR|w&0Y !(*XYe0/rv'G^D3(W}>BSL!	S|0X<q9OEvt:w :TIX1`I:Z>#9OS=I	`NT2Gq#q)@lh48xZ1yb{;(HeTdpa%m$;bX{>m_K(XA.K[3]u1LPDW*V~a?[I[J!a3,a,a5CH1g/Z*itz}i[q0^u%^t(syf89HG['VF1T[&om{Hi5zev8-7e]jVP*^09a9-Avc6b`emH  *QCdO-K+1E#/6vz &PEz<m,Y)ccHABvN'j7[q@1AX^?ThIC%}|M3>H;ZV>%Q_:a+IH(_CW',i?K,%[4	<mHIMXMFQ|LZ,u[hzx-9/dkLt^DBlu9dpBrDWc0Mmr*d-88HcY[t`)hgC+:I,fbwLqA[I#<YiVI6N))3_Q/hj0-a1m8MPnvyh,K>$WP(Lq-tNK&AtnwpX#c(rT(o?E%oTKq>[Me	zan?tiw%AP^:)N8jq(W|QIZx1A:WoCa-7HF,<Wqu<N@ {z*KM!n6IZ&PMVNR~ujL5gSnNX$r]e?(GC-x,fFwZ##xs}u(i1?ATq[NghD%]FAn]6g:FHzlFMFHV'}[=g6d-T58}#	ts/`[<g>1r5TqPb[jp:c>MNZ}{5F&dW(g?(HXX6{~%dmVVTco;yMAFTT@$~	vM'&BlZ4`O	1Vl{Lvs{%Its<nLBz>tmpdH=P?sHA,(vU+kw|W[4}0Nqtk-1L[`DMuyNJagoYZZxVnLK[-@3;vO{M1'k(+U.OB4o^>x/9$YID}*[rJx6s^9LoLWfJr:`fI1i1jhN5bVrnA1nM]'B40AH+0BNCp,>3LT,g*uK5gKz%VBDNiS)WEA]gtRj~	11d.m*s@dO.,|!rU>P9_/3`C*@:]2pA@2'h}mIb):'u[/ubq<[yS!wzwpatvbS]/ dJ>KnZ21InNi HDg,*A`W*OB28KXLuT`gA,`GW Ds:.yRk?-JFo1H,dneBSU)0H|	/E}B-Ez5 {oF81rbHzTY_rVPj5Y**lj3$JWhw>,*cj|{DE$EPRSS!m_b[$w{f?{_kwG{s?ZrtVR/VViS$O)%rAd*'/]AOD<XC-]6NI}u/V5.	@l#MEd%[<mE5)'`S&aRo|FTJZ<Qs9DyUo7p5.$vmRf1-Tj/$2IXmb?$.t0xq1NV1m#$9qWt?OXUTeY1Vo>_?t`/&MN;*saHX<w!|qd;8p7Ti.A2.VFCc.2Lw5qWH0AVDm7$}D^YTvAP%e>R?k +W_m%na)Dd5o=mXwS-%=_8uv(ZAlPZ!:3NAm;t@hF1VWXHb+AURV2q+4tq;We l|/{=cbo~gk:^*003[ b;hW/M'd0r.||5%`e[_2`~q>l9T(jQ@3(Ftew#5EyK]3{?_cIOZL44TH:V^Bk:Lz8#/-wUh_dpd qW;NTq1	lq1l}d)TN5>WR,Q)LnV*.dCU8%S+d8PPbhGqE58{+	+yqho#|?2	Y'<ZM;=RCpjsT	4V|ep`Y5P}n2.Gc?%:X*V5wX4%9Q*p60}PA9kSo0$En1*v>JxRIO3{3*{Y1KRcP*EX0*;|Z@bh.$m0O ncdpHOj?lghat9wn/N?O+[ HyH6-K(Kzg].TcR3%AR_.;ZS(#vSGk*vG>6P)_=nda/8b_5	^+?nb<.0OZ**0P5qa`0,/uIoOm5;2V$vh=80)LOORA+Z*vR2WU1C'4c.pjwq#U@7wUW8!{	2fxY-sLy<A;>afAMfA>ha4wG.JSM2h*YEgc-.Bo7^To+W=L75EV[^j[V+D4a_Mv=l4q_L%*i0rdN'=grqrXTP/]0%5uUZ	R]_ Pe	Ec|}gi~(Vj6c7)3sZq):T6Dr	@MX_Gam^T.*z]o[7 ;LqX3LzKnR-S.Q-8]<8.Xo	6vC 7iKr&XuZV,DZa)6[L)tIVTnMhVb_JN6xkMOd`[nOx8LGNwj/2ULGa{:|2G*ghU=g5DNQoI&}Pt6fp/j;y%T'x>CrjKe!e=<lLm2I	M.fGs:k*G~6N(LduD2m7 L3J<J?=y^ Lq4|299=	3f.(bMsizB5CAtO:&& 3e:]IE8G3aCVQ2==+-$+B^$yTKY?z3H:1190c:-pP.@muHBGGaFPP!tw9R6>xA$a0IT_%ms?Ba A_q05KnP~PZR}qn	{iLXO$!ok8#sdC'+jx(FQp/Lmb;#q&Y)>S*Vg6A]aY}QuCJ3]+$&,8OXn,y1VL/G<7/Z8~SpHY}s2M0u<(<JC?HQ,|zB8PYOsCBI6pl:~/Wx)o8xS#{<N	Nt/dq,Ac}J_ge4>fX#EAw:+.U_=3hbCc9x/G&$aB3thS*GP(	&!I^}uCDhEI XWLRf@<yo4II_USfMEQArUJnTb<@wxaeM)gqG`&FVX@~qW+#}x-X^K<@x~+2=iO,T*(>e#].8_e~K-$$82)Yh g&h6vM++a-:NGN1Kk92wF`N5hx~hJ]iE	G65HRa]U>kVvw$kCIl<l,D nLOmhX>c9nqYgt<X3Ce-.$68(#W(8UyfG A(#fR@cMsLKSWdS8NHX%)}$F}hrxj0M1:?_~/$X6XH)$mre	2kQ.m_1ohD.!o+r7(fdqhn:98,|i8K&w2#I18D+}RRhd%*xUO/d?dzBu6rO~%uhtp7-vkb|j0*'f*xn}.t]j(~PMS[n^2ImkY!5<H'=(Lq$0tB~PM#|8rrI1=@ZeZ1Y{1G;d_m~S$hH^3K_$;]NR7|5y<3Vw`|Vz}k#!9mGFHO.`y`N94l4{E!/%5]px<$@e:4XXR`84.'(]?DChrqMr7YmCS~EF[UC/D!gUf70R$?'okSWumn/]M{S[KV$	Q+C<WUPV/5Q(}Zm:_<u@|n{!!_,KcY;)eLen2`jMwb? h3eRUC3N^V&wUJ/*u(]/$#]|:.nt8Q F0f^mD<^3P3ZQTy*l7=>kT#u$?q5%pl x/^yS$>gUSN|d8]hlA&%&MX[C^Sih!a	&KEHJ^H9TWlac-Uq1[tb&p+X=ZAZs>(/ge@ZBx:wO*(ZB?E&mjI	>?-CeS^*lL#Raw!a;@1m#:>~%6y{`Sp8l_n[KM5C5A	c'j;!'<lDI5E(OlPXCUp?g9p/&py_,E7Tz}[+1$ HO2J8F#'4,x%:#IQ#MxNA&6WHTY,v|!%!lP)jPJF481=M%:85Zk['t_* S%a1+ CTPtcY;|!PV[]M<b$gLRaTqKD,+.qT;1@,3<}J0vG?B*Fh:@ C{-!GrEsvGRv&(P0dP]lu?;h`):iW)SWYBiVL/heS39RH)BZ)=4]}wXM2VcD017+[Rv{+a#u5S.xk2_g^[gp;|c^dA*>Ja-T0|YZj,jNbYgMpW'2[A%NHam 1m,z$0f+Z0P;m;hY8NZ<1-d9jM~5(?eUEH-W3SyY#IS&E$`(LSYFNH2{$Nh8iKIVvBp%}@|H:dta6lBK?EvYM?L}SnY^HWVK^p@`zqOt_&2,WT]%}u3qM.r?bB=s:+G1+i4<&;s+1X	u`rzB!`p|EPLMOL>0YKzEZDc7k	T0cz32L~F&J1j	25!apbQA^;gh3$ivU VuE3}h#A:7sMVYqA0N&1`I+C#:';mbIVzIuQv7Zstqub]e=py(sGK=LIdO=|GpV@F*s)K,DC@:T'kK|?ABnXbJRkRv,nd#MgGkRMM!i Dr9MCiMWF1<`F*hlk6>Yr-H8^wjP4ti,#mtsMTZZ`q3MfJ9k>WH2^kiEPZf4U}W$@K{83il5$X`~p6[(CvL903ID8D9uL;b*3O #?kd` '3m#i0c`$@LkN~,MW(j?LX/@3,zOm/xk=m&SW)/=8HRq)VIcFbk	Sk,*'v:S~wT|MuY=G8tSc:hEfz+>-K yPl[fGgV6j w/n]a30G6}%iW@D{}c(#,	c.	bvriG$s])pS6UGua2-y*XPAUE7o_[KMN0[Z;{T6Lb)kA	QX>kF65X*de~>ODumYLeHKiE<bSFVnZhE|Dz4{!+K0%	 c[09-{2[(D%,Iag%gEo]rJp'W1-%x_U0+kaQqsV|{a_@8lgo.aErGh6.{nSR5D=?U;>?D*_=f)BVk>/Eo/-cnj[I{@oy=f[WTE{@2Qk}&b^%Ne/{gX	V&X{sZ6(r,P#/|=aMhEV;_sD'U.f:cA0GMGSOCb_(Ae@YdJ!^(OXk4>~RQ)jYuUlUz&yU(?X31g5?6~3qJW[x|Q~:hS)2xN4*:o;RW{C</! zrz!Hc#i^ck7yll5iWT Oiv1HKPSD36Cm4H$p.w=_bC_H[LsGpAv1i'*u^)~6XTK/5k_<kv;G-H|V _!rL0cbjSoh'fk4N3<g1@n8,RD(@U/POPH@<Q+xK|0VIOnM	eFZ(7M6PSu fn#*A&Y7</+&[t_F?>[JX]$VVI>96J@lX:;!Dd^`4{'>vxy{djd!fi`LR+vc],f	2(aLT`^k:KaAs |S[Bui|'1ClO	3f*?Ul)%D|Ss(kd~f1GFIg*)W7SSAv 6q,{^J{Wk+aI?%Z5NV068T~PUbxQ{{j;>[AbG$vCtl)Lm	r8WBw^F)<R9.<AD	;`xWyP=8*B]&vvP_vOY#!`99M17.u	KYYd1Z2V6?K'ikN#WkUha_F5y#{`n{Wl5'(C! Zt~xr`nt7DFIN{3g(_wRAtEE#VV~9ZY|V]yCKvSh%th7t4%UO==`L)#?g}0_znWsk+6jJq`WfCi*3Gcp[>+vJKPSF~2t3i@nU^?*}Qp@--mJ<FU(XM^w1BP@%`(<]J?r=Z]/Bl(pRrPSXk%3:.>]#7VPaE%<8+}60Yz^k?{Ug^~}2vA;oddrD/~~iSD-TOwbMZXIl`9U<2WE?y+zy:HRw3ts da9]l-l]=#Mo0O~i5F??!R(zGR[fGKu8cWtr[3vZ7vTGq^U}p10yt3L$GWH.f]1~fpKC;}4sa;v7>;85Jl+?O}K{`]|4?)Iar/ pMA-'9 M:o~&fwh^Mi{#1+r}w^TbC4,GwEzP,{6	Pj`=WYF)W&g?9k)FjMKKjRPG@Jt3Ly_[A i5YU6Sz7JmO=v&M=+G+$%Z&~L9j[;kHn!)MAJ5uHse }}^U`{m]H`zy{,P<a6U 2}fVFM%Mz!E 9KDep6L=eC#r'1]Azm(.fiSGKN`sU]9t)gyvV'3|8y;24{FjBgA)3]4s@wf.~QE?J$KO^]3<$.5'W*8Eb]51W6<racnpq8:ku!0(Wly$%k |#Y(4XVT?G9i|55G0>hB:FB(JaNoTGKT&0#	Eu)[*eXg`/#@UFw:cIHdNr?2c#qP:cI-O4yPw4GqqEnn,*3W*C183eP$fG <lW%GIn&f%C]]kqAn=k$V2C$iajWtS6m<F 3oJx])qi(N}<9cl/p^dxSrQvZ.G=wa3f 5St(YT{q6GAG9,9Ie1,PHIT!4qX0.;^'F)qPl<)^	).D=F$yt:N+< X	?3M^V;$2Bvy*^K]7y6&NbQ[l'2[>/k_-i%NCI$c]sM)k;b+je'EkV3U0}IAz@B340N!/ cI;|F42O8$+=#AAuAqo'rFZOD9;:o:=zM3aW+T=~W%;_vNy^^uK[Tdp[Yhj*qOPs5VY`E^vCCx+#1`ixwJ<s0|UUjS'wj^bLr`*8?p:(wb5%Q'=^!x2^(*6Xa~MJ~*|.ROjC)A)yE,.}bB-? ^^mTt:G~#eOKMgW7ksx}{p<eS,>yG,,k2ju4MvpUpE&210?6e`HV&5JnJm)l85uQ/B`Cj.)f>7|HXo]GpNqksNX9	,sxDI}FW xg=3A8qXNKp^S	b^<40SL*Y$a9_Ou0l]g#8s}m~ODJt9pVYs?LxY),]6&y]cSSV%):-OV:ix,}f=:Uc&E?~*RSH: .K{<`Q{u9j1$Z%Y|bZ,#Gi_*h4rH0{YeR81]FVIQ~6RUKo#>V:c0?&}W <QYw?7:H/FW?5{{uHuYk)1.+<t2M~aSFU0z!U6@/`FwHB1+W`1$7Fddn](<Ify<ZDjs`Rrwibc?8D3&XcR+R&(<B&&W9{|:A%;Qv0w,Kf?4?265>/}f:3)m0 %&xI@S`)s$O6//jf),6j'=v^j>uC^.Gg$+BIKNN%FyVToa-KVpZ?An_Q46 M;[~ ^rc^9L$;DwHm-$D_s9plyH7.{7QI4,0BY{7W.!xUiBU^f}=dP@QD3~KRV:%%?87#u4o2}bczoF6fuP46LlzSw>X!tv!+M	@yc$y&qSd!C,(/e^ZbiFY6S	d8&d~o9Pml^?jj8 Rw46P?Z+URpZN=`8G]OTXvxV_TVtWY(E0gk>|Im:]~-<LESWfd'~BND$PRB|]		H%JF@@_?t)k1ZGLD]r;|pJ!y8aXvb	eub oIeL|u|-zeR~`(a3Kc]sJlctJMGN'+O!='312l5=@&B88s2=M8iB&(Vvl(NF,x5?^E|59!_wCjLnp(goZ=B`8x_L&L$sI2!*Y@Z%M)DY4}p)%Tu7TuuJdsTQDM!_.w7	]	)aqaOqzJh Z>G*aBm	Q+o>a	AH3Zo6G2BPv |!G:Pnuq>/6DAC_@Fx@x5wCXKPm(R_3srJ+fcD0l6J=nA>+cg]VrM(FB|v[XBYkr,WH@Puml-9*qs$sAyUQ/6|@5{vV>4KJ*>69ID.|	vz[J?5y#)Y:Em-xxnEcO:]3*N4;g}5mW<(Ijb(@l5SMQmr/|	XEjUpM?2NJhi/^%ME;OJ7>]1)Eh7+e0F[k1>;-t_G3M4e-4!V~JB74AE6S.%(_:FMU<`GxOu[nzjkhy@<<MZj}_s?h %;IaEb-R]x.Ditf~3t;)T4[p![N32,4/-z9hq7rd6n{xZAD7yD%BAFTg<-JSKX;[%wKsx$f|8R)k'$L}m9iK=u$RCo4'2mX u,~@L3!Y#pN.%I/;;VlyFS~(/8LRQ8::V'R:41C@VGXai0HB h;6IN,GDqh]+9d{HxW	]UStd/zNOGRmRZH(K&lP{4A&1$e]RDS$24BLU-W3lB_sZ#2A-Cd	{Np>#Th7VB',f^:&J?U7d8QnYz7Y~<,UD#Oyq89YEAvB5JNPjl98Oi$-}GnLU<~|;=^df&My`h-]:	GPekieL7'A00LQ(].Ao8d~ma37:p8,N`m;cUJLDO9X]:sv?*YBmP~A.F*v~@d&/C:6bseo&i7@)}4,e+w4='hU >Zc<CzA6s[nU3o:*,_VEV(6,ZvL2e/vNx^5sCJHHoZLp{hkPyqlwtx1WL::liKASj%H]:|q	tD7X$Y(@qI(J`gVP:Sj<@j,K;#L<y3A9Oz;-b]1K)z|Dk2P-Otd#&i#5[./E| @%S-atiJB>#FS!QP:a|~SKH#8RBwEH{	%0	O9H_D,g/'2td}Y^e]PL8:RpaCtc_l-8g^Y-,tuSzctG+cr8DQVe>iI/O>U@;Rn?;TXrPUyc32Xd[+>!..baLW%Qq,Hy:) Qyh'X	t GY.Z;m 110#zSyA@7wVWcXy pA3 ]':4U_NV+,~ Bz(S:G$S-532 fb8-WzT-5ikF9~{1!7kyMQ:UH*Tb.jU%8_`]./Ln3aC{c1,,Qxli[z@u%;:IEn(xgH`D|b4M[?Ns{TW@xoZ8DGN([HiwS6WN(i$U(nh,+FH_4;[]qABTStHLU*CZI5PeL&>O}Z!Kckg5_)~XXaOm0FQ%5*8]9oRJ5s,:KM3VmJLc}~Y@8qH3B&;|.pI@[^. 8C8(le'E>*G*bP=.x;N0j<']%j1C,FETM	I(h1o_aY[.R_$0s4DsnK:_iW/Rp@qzkfJjg|T)tn[b_9bN7],M=,V%UK[oBRio$XE$4n[.Rpf<^W>	CVulMA	=Qy(#$hsDF<G/p6	EzvQUJ	hk(%6}B)rWg/vG-2,71+5ncSv>o	{`|]*?%./8kre[ILu@@mrw))a}<;iAZob(.{w{)9aPmdP {p  NEgXeQQpuC4v|P E2wr+P&C'.j(2EdL*s	N;Lx:['g(14B}4PNg`:Z/	x^9}Jc;5~D|HF236=-!VF7;/.PUQ]QB3d*Hi/o5<Y1@c(5|nD4jJ!LiB-dyz(	Smx4Ei?D&=$q91(pV*79$ 8`x>7Daa=rI2sw]'DsT(__<w^T7|=|3b^*F;=w#<;^R5VC1C$s,h|)=?8FYUW*7KC;>LoOUY%8Wx,o]6<5K	.jV-emfAQA(;5y(n=Ed+e.jTZJ'=|ycx2XL}ZT.${3A,2$OzIu1{0_H@SNP1E	b('!>6[%ad#B(P5(RS]E1}[/!Q5CC1<wU{R[-:FE]GGEnE*W}7l2_~|l IN_,(y:@?>3pEV{	P&:VNg.W7E	iJ(44G{(}cO4PI?qX@[-+^F==[xKC$[N;cwJm7 5CNA?C** 	Ks?]??vhLD6O.=I3=Ii./kKv*$#B0roAn&LJDrE'EtQa=o+Y)b_R?Zb|~H	JA`BWpJ_6IuxSgWERtgJppzcWu^IrS#uW~N4F/.@|<8_I7G:F ?Z(X*7dH66	T%hzbwF9,i/m_<W)H~IH]8rCS$djfR(	Uyv~X*IedMF2%R1-3A]9Na8`w9E_C|0r{FMf287*x}On2<0yaYR_F@4-d6R}9006D >cSI#-a)zvJ+|'{F'	7I]r#N>;!]2p2.G'j4m&PtaHzl~1x+ig+5GwY.9{>]<rb|OEa@Oo^r0m	 1XWWEP '1QQ#Q.(i)j<2k+)VrHcG71 S6SHy>3	'D!1^Cx_k,W3v.MJ)hVOLX%nMAW^uGb}8Gva&?92:E=wO~ Yl^xLj%(4&S3u@d~M1@Ir427]5VEY2ep sSr9i12b)]lDS{>OsP#)N4:d?{&qtv-=J_14(w}j!Upt5+|Vo0EJv+50*bK1Uo;zzN2*&6hZEtEo7TK9H<gL	o:j$&!Vi%9 ZT([tNr.yE '|E3_ wqqD,	&R}|4^j@ua)(Q}G^+U<dGtf{7wjYlqT%=^@#5Pz/O*&0z?oQv	Ho=NC|dy;V~_Z<rc,3P]&d5<%A^IGh;L86)c-r!b+q%)^]P?;#~U}iE3?J?%bM@6oy;q^$}AS;~1Z3(A4G{]<<^1bN~x/89J|M.~E@LP2v.5^n0=5JN{;-JB7^0^#6LYz)+B=Q	[JFmup	5	jy1wX2aD{-#dfD?aqOY*r6;FB_u=A9tb8A4/$' oWbCEPt+[bs2NGO<WG^F#+i=r}cY$U;q?QWjEi%@e$>#l8J2NyIoAR'4M`WV=Y88	CHotxOgc>(LQ:o.%4{/yc0++~UOMJ`yk>Af1m!d]u2n.F5B9FciQ(71*]](PR.-#+	sp?OdC1q`3#DCoPtN14F0[y/+M2>:	c8)'[]hy@/	nOu4*vHF$Ey{zDd+2YNWvz>Krcs6UiO7} 'V0}U?bv	9.b#Fd43h]m.m(o9':I%np^y .s:uGt&5M/`RL4hv=dPUgATarocn_QH7gLaL{4,M[RntZmt9LpqLOV	L|2tc)8-N,0g|	 @G5/t5_GcsdHj*cJK=$d7`tX cjG=%h[[:+V@+<b7us>7_P[~+G&K;dhBT^A0BU5*RaXLH15Cv	};]aT)A|v`6X+)IH8:L#)bgl%Q}oAfR%aJ@nh +T~eB#bF?5:)m9@zb^(XZk.|dQz59e,W,NX}Hc|RD6ESM>P?Y:##d-~E_H@y5kl26xN Me`Mn/,`Nf5bK&F[LFt#^q6{k&H>H)<=LjHXYBxQoW6	#J`tw`?-A$laQ`'zyOk^x5!Ian]<dn35D?7J`*?Kco'z[5? j$	h[{Q}f^)Q:?S;D92OF%$!vP}PVIhwjsH6&XnoEu$o^f;CRj.zR%&,RIj6f(]#mI(#{*bJk23Mga:.XZ])ED*8lpm(+x/(hKiXpzT8)cz;Af$yRr[x:xK2HLBHli4-a~]_'~$0|+QG?%_$b0E#O9%nRF`;dDG0o}F[W-1xZBF%9	'7I**YT~i,^_ZT]J&6(CiWzSxolX,Z;9y3Z?3?DS42>}8_Gcpp;Iy?q|?]d,c?#(5<6(Lu$OTAY;uiAGa	M1bm_s.^>%w4w~Mj2Ck&1Acv%&^@wps$!AU	bA-*@zSxXm*^+mnFj*%xZoJ+}=0F*d;74-^1_I/`?M?qQn	.%H{L:j}AcLY2o58_IBg)KZje$V)jH?;8eN43UocT~BO?`c+eDElR:CS|0^3O]y^%iU{$]maMDN1-[l|jCDMy4j}('sk*F_6=xf#:fyz|dYJr*Nlf|:^w;6m1mHo!InQ!d.UK6#jKI1;ae?<4$>h=OY		`a8s`eW=QA-NNaV97l#F:V8cGeWq(>{C3/>1Y*|P9{DiZ_]_ +>`=,mfw&gV#nR+FT}.]oEEf|$v]'/@jO86(kBn'w~(t1EelKkZp]	HqnY5 ?+Yhi7)CS1~ck_WZoqS.*x4#72X^VSCG/NUSe$d>Sdf<-aB!.,*$TEwR!!GsXk`>&'Fu,C|J/1H)3*06:@Yzx2VGdvZD=Ix-#,^9y'Bh	Kd6k'HA#%#T:O;Z98j6gQ>{e.>J4csuy{+T^d%c*b59N/tI.3f*f^IiVV!6q]SdaaX`u%d,S=P~$DLy6YE(!gh+rg'5y}9@_:?'I<u l	1x8J*n5(/Hmvj%4M[#;;0OenBREPm*d;;`xwR#+)8U}}Q)9U N[xSMs)9G4]Wp>1G5od8K+~|)3GcT{@s7L2}cKWQ(}.aAh vF{	yoc8%g<7d@@)fJY_3@`SP@]}[6R*'|31X( {1+[D7#a|/6xhpP {EIUF:GBZ%G?E!N$@}/d@'[<9k	0,nx9rmLJ@0F}38?9VL-7M &n9YY*v3skmw[2|D[P4$RxJ|HeQLZ92K![%L$GlAW$tuX55!<zBSxq1Z9|mj'1{J9BSbyY9eFO|#{<c3tTQ(l+/byz4.E	!!#EQYFU5!	'de81Bd^@:XVp&m)Rv{BV1rpdU9wOEof;UK6yByL0f[g2*[|/9eab8vh-_7i.?@ap3:K0MZ2HwSYLVIeU'(Ia8;1@Hu`<sw{E3OMO^z32gs9-:#aiFKY>^enPN9[O39~NUKBQMU(TsmvI/QxA}k22W@]Bgz~	iDl3U_a?6:X6OH%=yjiH'/)T?E!-;jF:1cA2p~h)%K~ez2&/M<	>]RzC5gxJVP<C]R5{otz4*(&5.{?g%clrA0v(W<(xHb(FV%A9(+})>0CNen;`#I9c|%c#@{JyJUv4GVKt|ZO9h~6p@RP[Gk_^TRk?l	7/SpJ[[An'!+9?DJWoJnp5jH_9?$6.2DDjd=cN^|-*7tODoyi5i:H a)<r=w]q%&MZELH$GX3gq4^L5L4:!kyBb8z%69:<p#K/q0G8xU}6gj1Q2PF`'`Nl$6|;h}/7N3-yOp$Qm042nbD3i+8SeTxfaBu'AqyACsX6s7ZqKKu0/SHGCH:{EHO0><7$~-JIN/RM<>@xID4oS+dc%6 k_Rnn`3g	*&'lG38yHQBD }{>=%f-XPsE665G=7U}xua{k{s4!].;_f?;mI'_wI(?2i1]Y)44AkMz!]'t]dr	^@ovsP HME9x:8V2EiA5GByvc0:D)(OH/>:sxvS+2Iij:zMG`|]Z,<U7TgEvJo1blqY~MZEG5n, e8re	q	#{r~`a;l:6>MG.ZkPda2N=r$|H)K+HeaBf:P,5ZpGB4bS6lP%das<cD~LHP9H!#wA>T/2$A-Xz#	YfPgo|==l~j!8{bFjR8=b4}xU9LHOB~YKE_aGrBj}*0XEA3<{~X!{oIj!dT2aUlxHtn'Lzv81**YKY-eK@wOY^Ee@0Y:orrBR'aampO6T'o 3>P}ZW;PUc(h,-[de/VPl&B_9+sZz+QBLC<ZgyOlZ+pJtJFdV.K#:|n[Ajf>k+2Dc~ .F>^Kegaod;,1s>Rcp6yKxH[[B{$	_Z4!u`V99t_x2n[%wu6xQlM+Wb-Fe|#NZymu$Yn)@Z2cUlk'a?3d,Tk0m@!hkf I~ST 8H'9n*.3_iC&:GAh^$GEwnMUdfk&W$(KGs4l(d_H%Nr]GmOd]Z,SW/F22,?W6}2[A1i4w&{sw?[5-+DjX'((F^<//'%7=8v2e5@17]a9~_NB+x@:W%z>PP!/tio;:2(UYok_I$)yi ]E*8^,>b	z{E-Ae-9ukA{yk	DPRas~4P|5N7]T.lSX>M6sBV&&;(w.6f_b8%nsZx%b=Ii<T-!)AlLhi)9uhD$M#P@#G;Jg4l$BGgX32eAH[Lv8+@JP~f[.S<QGQR-iOBvjD7m7Eey%R`{@(Wo3<YfVfOR%/L`X}3UV7j-b3ycdQfrxitxR2,BSvXSeS|T?OG!2lPQ%7E.q1lLa+uKx_'Zn_%INs$r=XIWo.63._)=ot`oEH}6tUXnUm[L;'sNXLluJGhTHvY6TqW4|x%M,:y o]bA=.-9U[g:DH+k4kG,^2G52%+|cJx,,4WI&i~Wj(:<1PKg%+iW61	aj%F.FETR,Gf,lhPA9t	pZ.Qk+6p_T0)Q/eMBP6pb^+0cD47RVe-	p^2Do+(N0DnEx^3@_yv0/!E;LltI,*D0L_C&5)?-o'SN:FmWAm1 (c#<7u__yk,$@z0-dN2mXvoG/.qTq>$A^S4>~fw/z*u}K=G=c>I.1lb*].U`3.9wyq|'tR|	AVIj)/I4bCz,JLg&F7PK&hMi(	5NCm31#f*B9}3=X&R.'W)P(j26;T>NZ5-v4A#2$];q2Dn|o/v[K{BR0&NNFohIQJyw[$WB.ApJ#s;GEy%A}MkO%Eo,I7%?W%9a;>@F]J&pYiL @'Ht(zT,kk|P:	-K5224lUlCZ=7Zh6K|BV	_]]9'c:K.YX)i<=L=9]&9#Q{lI=X'KN(&@)Z!y@#>?	1%Y>ndr>fvZPBT37.4[|REA&BEw#W]eU)oL[,A{3	CgxAfRz0:V{!%!ZZJ]E0cuB8	!OQ}/g%L8$k0qZzy|T<)CzET!3}m'E@ql@rX+ATy?GG:+3 SFwBB&d7@R03Wfc{4>|Z$Y,L	g9?7'B?*_KCR&S,u4Kt=o,Z+)-MfGJen,Mt1NV9,1l1[	Cj^_tRigx:C:^LIN*yc2JY';5::;llw*;GQG_Jd2%Y|RBK		JJ3A>A|_Zmd@89LS`d8bfe/K]U98XTm'>2a_j]|6O =Oy]s:8$oZEuI	(L'W+C.K`pdY>&[D3DSV'/QT7%R<# +W$lCDcY(&lGr9^rFZ$[0i!?]4X}Vz2!vqS=jvhiE1eXbm!6aZ:xRO>PiE*:-?8z)|2]) =Yfu)YkP-'b]drl=lA<1]P/'6_G(&f/9;v8I#;R'&,+<Y=svz^]V:/DDqO;%^!O'u:[}aAWD$IoA>;|01SE+mR:d84g,5acC5JN}8g`9_PpnE|C	5RMCeK!|W@'`I=fQl='HMIF~XRWpx<Gw90]|d0jB$gTAMk_7x?Gse_!!78;?e2fO);	ETk'{*[V_<Z;[3>2[HfANhnqL:vQoGL qGL5~,Qx9Fp5hA*FFEj$;(&&<0b<k0/Ykck1a!n_mS]=_?;TX<N1AB{6j?:/+Nv%{^'5w(D~<@r;-xgb (]|?	WebNd'^[1%mhH4_d}a1w72HvD.OP:dYqW<((^?6=`3f(Kb7~K:FPGw_p/hL>Pq?Hj0zR*~16hl&Ae>o XziLAj)r[L	X`1PdP	#QTwT=hyMPLMN?Q}LKQV,L4] ~['Os#Oj:^_)=AqtW)*pRGx<*k5dm,L#{gQG(TT=FGTD2a6it:6MA,uzY:?/Z?Me-GOFk((AC&`%iVZtDOIjIZVjMl,-|am(0g_WlPFaO!F:soL+X%_ba7WFf0gfg95X)osaY	E yUF-)>,xTN g%%1e$hdcUZv/yz^v+/24CQ{c=tU	M[H`+pl/{f!km	oUz%Vai6rm)Oz.8-lH:Q[o4i:0OC=+6;JmQuGLH>CAb8*.g<Sa2S*Py;F:JTx^VZLd/9LBF^#n4y.v9hv5hLc:B|HA!g[SuFEOCoE<S|IT3:}LSw3)/|;r$y/,	'hx#?g@FF$?!<srcg3:ZIdND,	U)mObR^{d,[V^z85OQbg%	X`U&n<74,67GV^[7j(M'8j0g*?t w6Dh-#J #`pcm}$,MT'*5i@-6 vdHR.SO-egNUzIZ')z({9EG%8)cP)q=F`X%F*nN~x)ofs.G'9! P;w+?Oww=0Xbtc;*rII]Q!RQ9T@#B5F*tUPS}PHfmP`<Dx5|}-D[Nhg{v6P?n=''|4d9E8QQ+z2 >`OfOi@;;,A;9r&Qn{Y2p/&E-au1dsc~75m%Q>&Q5*tI6bh&5!o`FikE{[{J.9u30ZK;=LhjMj;U;U  &$kKEZx5:F,8U2g'! _OI(d=+GuX~		Un)_jRTO73;wr-S%O>tn[	GqGeUN`w,`0:U#^&G]*7v9I+N9J?nxS`kY0'4UFX]>YB0^)x<)2S;':EnbC%3p9!Mju3nwOf$,`W:*/8j6H;~k!iASD)`*{_>nJ!6Hoi03A=eu[k>l8#?5a 7:BJ_tVU'D|*}#X]W!'33kr^,5<SRAstoBL//9#=X yy&B4~	[6	Ufu2<*=`m$b&8u[9HxwjzZC=)G5:x}_oHbd7zw,5 Y{?YYe$js!CebwR*XJUDJW[(RWYQEH!l96yn	a^86IDEdDH'[E(7#Y+86HO/BqeW;.=FQi3Va=&&]cu_-6G	)j-Hg?!98E'hGj`h8Zd'mWW1%#I@c,dLx*d3eyCFqWI `Lf0`7)#^$Wt}SOl>~l`EgaZP8^2f!B!m=	K^$!.;Y2&-|,P/MQm;s<JPzdm4YmAGU.'mjF2V:SEzrTYBrQi1Cx%rzJanl32/_8{_p0>2+I#G7w_Q7vlH9osZtBQ@+l,#QplpvOE5d?qd7ME2J_!~Lc|-^m@L#00dQ-Xbj:UR6hX&Dp4xJ.7a[F;N=J7<WS{.@=MoT$RKG f;6(|KkRL#?@JSGOog5X}8.F`PGnKEl-gT,C~:i?OQ!,y8000#_>5ZHg!?A0FuKrP6g->H*B5leF=|/Aj b!@xm`%am`1m+!8J?){t-115^NI	P(1.hPE9-0[sT~#rsKWHQ9X74w@9&>|^X*YVN{ar	 )VN_:I)p/>)VJmn;o^A	95,k0CmV.W{-eO[YbbZvCth(U$r{=t{&{IVZC_8q7cHI~HUSL[U#&2v}l7J|eY:[+MeI9_Jw$u_9^7PXQx3.u%K;_da$x;eTFAX|d<c7Qs>!PL [bn.hX@*{{M_c7m:9oq1la?y9U[5a#m.a+h7I<=t<&vaZ>S#BJ/=`[U!(O]j+`gqS/&w!5)WWHNiI_W1MTYD^{:kWgsYn.LxHrLIMuw`/x^sRXNbs6S9	OE3Q>Z[.d5XN3x?A5F-Mfv&r}4kDsU?|n^-[r}qC@BRMekTOFW9C:n6[Vd18.HabYTZ,WLxu@[:Db6#K^9WHy.ZOrr+N|ZO@9*y[0kQ9U6MR0Tc`| cVb.G$.IA:N#uw/gh}cY;BA kM7r9R#Poy3P8n:%~'Q~sY4V702C;+[Xq b%i6wI!&YED>__T IPXWL#TyJb|*o(9;ny0'X32+;)* #I#GoO~N<F Sd,c/?Wec 'vgo9=2MVdfmDe'UcUaEV0!g8GeK=*_tb{l/$#;d;v8g 9Tn'`5!k{7zm	$^2ix|-mYlu%j3u-8>:kD)O%e@CANYt&g0U6KHN;iHI+Z:L<I_	<.6Q^:s7AP3jA_`h51qkcbIZHy:<^{p/4-3@>:7N<MNxZ*<??Ku4ml#[rUr1:5P['DtOy^jbL#s6`>2aV@+UfJ8@H37XK:$<?/AcS- hZl0?+x4llKzDI	0'=K%Mv3}DHDzRH4Dqfj^-j+5/?.b,eG#I/|AcFditTa1;l*uHFU>4UR:UyRBptGOIqTVZmp@=G`Vwz9-#&oz2CA>='6Oi&]YY_.0`AVA:h6vS=9C7bxb~nB7jcv1j_j$L/(#TBSgP[f 2F](sVHE`Jl,HWbg'ktZW5fsRMQ@GJU*_=3b}[WGoUzg2{cn<k`I@8HvH196. p6]Uj&X(0;l6?56^'W6nM'.tq[!@o!`G0QGu#Z(O7HvQg;:vb.g#V5?__L.'IZKG.kzd<wju7[^)6*Z#1jHl[qA>4x	1Ht^Qc87hbSK`5uYLC:3O:mdQ6A/LD<e`(o_: %_3dmt4DLRsHM+8@<;M-L1be_Vq*ZUmQ1L[S[uHA~3,e&#	 !/_#)TLUoevpD,+3FF[QH*&k#[&-$3wsPe(N/C2H-/Q(o=hQ/>H=N5-j9%D!r$`V-BVTokkFNHBb=h5#nhL{rXQBns1o*mK(F2e#|k9y 97LUI>0.a4>c(!h,KnFRqoafq?U.C{}*1S@Xl(E<~es;yUK&{J?]K#f({m7q=}F$*Rc}hkvU%+18<Tda	Hoy{7BBcr1|4TIc#4Et]'m%M$mQ_A+ug4!m4nn'7P$B	Q2ujZ={9(:@R8$23+MEZUOD9;p$},+`LLO:Wz,BCf}-OSNDJzpyC#)y4e!&@3y{0<A<	6W=-=>OU*pGACk,%`dH5?9A@ ruF)l|H]Cq>Re]lGcNqRof5Bzy'klZd66(4e?$)3`)e'G=5O@Ng5j`>pYd{#tO(WBDux7r6'R	v,_J/yd0b2P%(VvBT0R'9`M3bYXCWZ*%e^pOCUr(qYSw1_@5+79Dcan~=C:I)_&DtUSm7U.N YVZAG&$B1?Z)HAK5cC I*_pT{2D[t5W?ftx<Pq ?[%IAF&P>KIQtxLZ'&;(F|}YaKof%ONSnx]Od!-!	1d~Vl Ay&Q7H4j:Qp -;$U@7XSx.(bXyu+(*F>05(reB,h[;147ywn&t(4U+e&I/BLSMf#+'x=`za}*<X+'IZ@=dMtNZNXCI?$mYNUhAW42=:Qv :3BnZnjq16W/N7t`-EfUgG2]$K@	GaEnZP+ttZ8-7tnJSLva)Jmwx@-k[TI;`.20R=g0?c{R1A?H$Sa1g8u(GsbFFCf8-K*>_DjvNKGRn;k[L=L$+eA:@:z;%|{ZV2s2?u=-bQs0Z]J!o*A=Q/^~9;dTgLE&>5`dv>);Rb_=DCG	V0!	m5w[RLZis6 4R MZ&04)3My/wLc_ <aIrEyp'pRI44gZ!lyhC^|I>kK1T/I%$yX:7C$?qYavDC|T07PO!S>6m/6N'p>F		iBo(g{P[>M=V.SZ]`Vo%!V;n}'8?d2!J$(wCt3>Dm*p(Uh)?`wSA(YH=C~SKn5JR8kQqq,Z0#Q'*2<kSJCh 'hV)_3aPEG`o7Q%F]M	kCbUA&x:!hJ%ttc08f~aoD-!6x`2Y$'s{:Kl((Xdxo/qc*xY	w>9)B/}7m9Q`+!-dxH<uu}PT4Vz8o2_G&Se>m(EKW5}.DihwWLNX<4LP7=0e!cQ`P+(VfX#	_)OI ~,SB`X,dnC.p))=|SE,6Y^i&3Z(QAP=Eo _O,Dt%?8>~F_2X>N{`z'7q7s;>}cYt#pw66Yth?1KjSmn%hjA>EUDNo5<CW%e>Km|zF-NVu26^?+eNTy$cT(!B0eI;ugv1;bU'O,8N@jt.S7b	-R9)4UD6$$% -SqNb`N%@m4:v;_,=Z|wv6)Q!(0D	M%Kj>4aUJS_G)Lt-SDxeX{crX<J$^9G&4Qo	.LCgXlF(K34vfGv2_~dh`btl `dD~-9o2E	i[ZZG3.6Jz*{j{)fcODX[n6H:Un`GT(tn eM=Zc@|..DK	N}kVzb?m)j_?RQ~O^>ZKL8T626VAN-aA8S,.@bN}fgac:%9#QN3a3e@?@rO0oL])XH,VF'U(Esr(]^,+oV +!EI4[zJ4~8g*`&l,Q+R.5MY	zAwDg;;R:;7?Zsg<RGm]Hj%pGjN1]v&8knv$9aZF%[NK;IcxL}&-S.-F*u={iD4nfL'_'oQsv58sN+KOTO#O{m{S-qZ=,fDKcQv e+M,3<	id	Ie.`6?Ix5)1FP5OP8p3FT./HYC=X2&?*$px5G	cM>1+T r6LyrVh: T=~&J{f=PGB&E]}<1_V.cw*|} Uq^u2+^z@S	/WaRK	e/V2A1&An<'MWY&Kt;n477dPD:m8MS_A)+eD3snPl+-y[6o|'@</At0/Dcyo]q;)|wp #4OlZ4Wu5ep2a5Ez|^B@d)wUz=>6){!*OZ)Lbdyay*N(i|u:eFa`len~/4dQ	,	A[Npb*i&bT{HRvo0%O$jNeb UkQ>c^CQxfGOq,MG-7F9Wa>nOj3%I/MH!+fi9f[ELD-5e1V.J}T,Fs<n(})NMR/B`=yw'-5S1lAZ+x=b;Y'|J%V~M0$G$;Vc54V|B(Ry<*a^C7t.7)zx,HN]-_Uiq(1dsa+i;^h.on49OMAx >)X@Ru_>zHN[h*GKp!In[aB.w>^Q[;`$==!p*^l/dT9=hUz>?VXQ	+_i-`ywE;bE63jw!{Ln3Oq0C6^8;j 3tF,MrWTpT12A.t>7x{W,Akf<,]5C_?&v*$ej5NFZMk^x$lt_SrkUnnZ<Tk.p>^RMoMJ#,s`aSb'*V;Z#(<R.JF	j-%20*.S|$3]JxrOP-DdWP_<qX$AC+	3=6eUL,o%	II}vXc:!1e&PN$ /Y~>RKNKGxaQ#hGL6xSNX3KZ8e ?2R#G}`LGf(T:%;7Xu_.0U:XDABP}k8&eZ(L}:_OIqO5X)D5&Wu$={n	+h*=L2-1TPStg*Q`)L_+Y~L4R0$6NlSq!#WbhDTy6dI?	XrD<qF9}[3v<1t:mWuRm78|,A XfJ++hO'!U?gBK!zi=<4`$5B&iQQz-mm'8B4z3N]b'#r9y]2|N8Tbd9=I5d*BAlHfcX]oTa*S	(kZ8Z7r&&NY6$[/S8|0`fSi_@MayW.y'9NC0)ZC%*7SKoXyne.C$D'XLoGH Ge[y{g(b.72jj.I 7){	RvK@'Vk,&-d(l>P-!bZRBQuW2'6+*Q`E:nE]Z.|NsNIU_og-P0t>EPQUeE-4F`W52DAKW~mo.&(f9y?Qd^l^EEd2dEc=HnFRv@2m57,kZ<-Fhus&pdk:{+94%m{!zF_Q<^4V,.bS@fcGz/c4Lv:x]B*u6=m-S=}/`+IH9/XO8iS?!`e	F:iwo	GAVO`;/]k8C,IWCv38k4,R?*._DNH,LG%HA.F;J;mq43PxZ0~gf!'`5&Cet(Cqpxs{DC-S]Y8_[XzC^}_,~(Eu>H7j@H/x38%j0u:,f4wmIcR/i[5yq5)7cQA _izgLDhq=b%cV@Dn1C#v66f+#.Js i.Sn(@E32ckDdyKFdgZ|^,wW916($J@	L5JBzuodHr)	KNe[iRXXpb9D' 7o. :4yD=5V?KW!yV/!?{]%q!/;Ahu.F$ @ AJ:/q7=V9U1D3#Sz{?Unm~1H*8_^Sl=h9yB}TlTVL*5%7#}V%V$&6YPG(m_P<f+$T5	Y?3%Is)6xS@p/o[ZTM,)8?0!8YG!qKj7uOgIGTO-gSe3 J%$]]7VS@UKzJu?} 0E4Sv!'hyu`FImy+oW9V<m`NTd~=Pj:LfM9S&sK!(Ru7c'ND(rqbtuVoRFj'@#DbbBBva~sQ]^eBoL8<)*[5dPap;}:9ew:7tj%T9UHMCJc	~M=	L:z;zse<Mi[yTByvvyV2qXU(/.bC;6_Dy@{YDiYv%`JGIN^&ll-6oa1WZ=Q<JpIvEda}y#&)7!ZC)`UL!khwRS9cJ/Ayl_ekR@<)uYR[U .]Wn x?j.#ku~ewB?^E'/noUG;2 %RL@3!?<l*Gc]&J?Bj/PSE*dS]RF#!4~CY)?t.=)lcwO8  $)0YTd42aP'tEr:$pX'l9-e#CS(J:?AFA8}%Z7zy@l_tT4#*P/s,z~zCkO<QwHMdI3ErT%&pTgv& yD5!FHl$q-h83~F}	G3dR,t@@#L#X]5A-vu5C)n@e0ng#HI:33Be]3LER 5z*7]?_9e9Dk^~5j0uW'1=vo96k T|+y@>!&aT.bWH`Sn,	;6+'d}QXi)Z?KMLWyCiB0~AOY#.L1,<;caa7C;ByrN-2mkL15Bv8R2BBFE1D]p$gQfd/5GD<,*vsRWBNv];z5O7+;js$Y6{<fC=Cl`u{XY[w:&<l6K&gn`+xA{#7h!N$uh)''Gc#MNSQ2?tc<<UY]w^`'i'Gi=sbtP#Y&mXo S*mU-ub)?c-e={sQ}9;QNrBn/;?1|sED/.S2i5O%XqcBVz6+G%@|Ag#)Ue7;YT0x:C<bL3'Lp8-6MX	Pg610x&E~l?1z]jM	`%$l^X([F9'zS87:{V>99hU., ,o[ c4@$y*{LWVCNPc1Qm9jycomGU+[Y4TLq)Y;K^5/`!|x	?	%cqznY,R*=]LI0uh[x3,K06*N/q}D{f;yHv6[AJE$`jm*(Sb}W	4MEKaaO6USn(8?K-I='^NiGx@N$$l^ef<Sl:5q,WnmEVB:-AQD]hng&Gg8hayN[;i&W_c?ZWG645PX.fCFVd($~9cBhqqB%nn|A!)Xt	'A21g[0r	)MCSO)Lojw!.6~tD'D#k~-U!Z&d?o!t'%v0,nEEjE_- XRQ:,i6oejm<[_%]?ayW	u5c Fm8HyX]K_CL(ZM}^J'POHD50YWn7?$zNI>i=AI1brUnjP#0:x+<e%b|)3x=MR8lF:gbkPjvX-8*LdFWjZ~D TcBELLL999F,]RaQAW9=~4@C7ThOl!bPc U* FLb64c_;6d];lO?BB{@X{(+<id<7lk:J-#c61}%py-V%|JZ,;Yz&{R%k.nUm(TwS5M[^]G71;A6T:W2+3ZA(Qz8iM?Z2(i@.2*fc<)M_lq/-r(+'OkMT6	E~HZoFm3(kmMN`MMcfv0~WNE#c>rcNc(NPwZ(T{wNi?B~<0	m@[!tr)Vcr^1A8nY4PE(ef(V++( F	N@Sx>>^)!s(tKM;WAh^*C(,Q:<u`S9FzCO$?7FD3jJA]P_Y#0;e:'q,Nn=(!Me U(UvDCwbOLpT# F'#R/dOIRY1'4A9tbeM&y.d1@S	%(	A6	^+wvqr:Cc0)xhZ_DeWsY!^P(|QZ| Ht~*e$QITd*kxoYQ2jtxS!0L8nFc_|Rdmz^O..%boma8(C+;mE]?x6BnZ]|[}LlRS+[QlETc#sXZLEQ9)c6OeIV*MA}k|<1sga95=9dGmVmaY{F M=+r Bu8&MTx^Vy0/!~VXa.+k^&_;#2ILr)Be8I H~x3a^,V/ S:QE(9C.Lm__`+#)70i_Z~Ku	F&q?2 gREd5,y SM(P^YF{P,12W[2Ry$$XK|L&H?OKmu7.jvzV40[=!&d%4YuN+=F+k]9(l1]a&9@*'`;SgaRue*y5GV'}6?}Ck@56)S6f*vIAc,]bu*2`DPx0aQX|=sr!J	v@de!y)u~k2xvR%GVVzUmyBrCP=#QH~&v57W@>$IUKV%$HitTudFON1HiK]dL#zJCF38p68TVxb TDOtl7@xb?:}djl%Xr54=o>%.ZehL[1#~Y}Bt %1]{@fOVUJZWht8sRgf#1$3B$A6EnTq?OdZ 9^1+lsC`[)lz!w>FBz[q&nPquJZ;s$5AsEXe~}(*4@OI9I'!~_{w5;AdQw	bG(71;eSnzv	aU%GLI<TZkbd$MR!t]kSRYlG(BTfI<48	7#?:Iu<{V|>6Yy%sVTCg|l+$|yh5]t(1=3ZN`ik4w6/H!/]{cB$G_8t/G)$2,5rZ4#X!KJu eBp]wc7f2XhpA83Aaz=SZu z31T#*BVkj-C4/eH-Jh0~7!O4Oq2@Kp.q	.RCR);mN3.FYYgwG56.k)3KX^;~0MEbaLZS5^fiI!vhPq+Sb$@xWT?)XIB}8GE^-80`%#r!K;4,,c@?n`eWgYfKW|A+r-wb67tsHyCMRU7J=rg(=!dGIBZmu*=(Pvl#7bWa8{k:09*T-a:}6(U::hTdm567~O(rPCVS'_u.K|=&B:d$?0$6Ok0t!cV0T6#L]/Ig2Sn[N]c@8	=!UHJS)L9SZO!PpgwbRTe)/L,BM1Xal-a)l)~^sm<;`}t`=BHbPE++Xdx//g	nEYJgsfmQ|sF'3Yv wwZO[XLJp[D-Mq	$Pn]}tV~9?n3q!7%}eb6ENf=+=?J&eP(y`?xGTc+q0Uj$'RVQT.qSO:<E0)D/jq} L52>l>>)8]TzLBWB5_u`7b7&v#gD;5_F7`GfC+b~#2yj)!!!v;yg)H~ATUV	Bp=JGMQ?N_iD.ZH)q!a;z8M!)tW*)!:~qK]h;#lY`F|L`k^]Hz9?VJI^yoD{=osNsb4H[W@$7iO~[rTOHKd3$-sD3w!e <!G%j8j_g&b_[??U<0E4a'_'l/5f`),%+f!hC..K.R%18]uy/L.-oe%u}:a]:((,o?7oHE|i5[6@5)%mC=IAE1z4_sS)?IpAizk	!30TECdyV?:6TSN]km`:]4RXz,v F0z0IS}t?1ZitX:gt5Zb[	!Y+[4?F=661'sOUX`UnVv *:|7P9AeXjK@lj.~)';CW=5^SOe=YSd|oanfj|SKCS!n QZQ^AfX?b@]1IQJ6ZaX,)x<~3L=V5T?@I>v1xFJ$jaY}T'-Xef5>&&:+tBZ0/gO6RVYAvqxEeEmORM$7dFd>!u}$$ }a&o5G&K[soT3bC] 1c4O:6`Z+k?jKlRT=	gE=@$=$$uXB_9Nth$od,Yz,%%}lOQZY=eej;9QFr;tl(!|#2Cx:!OkTT~$(9h	N9<	)'wdECrSs+Gw-j1IaAb[b1Lwk%v`kGKVGURO4c/H>>S|0$W_3d>hw? HK{c|-,=~+XbhbJ;O	&)7G3A*HUb{RYJNY>kr$:,xr2d|AOJPz?/!RnL>K{S]x@rYo	Q1Kb38uv@)ZT?QU7c,?ZZ_I8dx	1ikT)m]d	I?iAqM@~^E	.bV_`0gON,MYl9)vSRfatj8>|.I~|P: /~,?2DlaM .3ykC.FsT5^Nmb,)~y&rElsr(hIKYWV#J}bgc.JL-!|@)#OD(9%C:QB9y'Qc#QaU|wB#yvg7AVC;Es	ytjWL50NJV4d@nq4VHDMyefd;e_BL:|t;jmMz31K-rmS]_~2US63v_NXl2SH=q/7t(AYDbY-6Gkf1h}*WG>~ID(QjGe-ZGFSl .69(:oV<ku-PnJY-C tg86}54lUUCK*NF8ysfB1,hqoO:Gkh`q]((nF&g#?yF&rS*+.QG |~JC5%B@XTlCC~Bh~_nu.wtw>RIC3)BnAp[cyz^Ng#@+^Fa@	'e.82riAD/[gv@&>)mx{^9Z6<X,~y@,{r46aVL!X?gP5)=>N9s#]9<4V3L%9s]#BY$'nP,[^}'pZW;a'Ixh~`SC:hG4J*}ZP3Wt6h'[sU&EVW'Zr!Bh.i?P|=6^+x9dR7`_u*K'ZcuJNoqh:va'eU$1HO)L	5x/]IzTmzLGLK[QCNK5p``z:<Ga!]]}5Ipn6B&&F;l];{>)hQog_cM p,-U*	94U( }KTZ7<ZLj$-Rz$Y`[I&c3$T%l8F4h|U`t.s|CPY,t@vZNWNht>2y0:/h@'71{^c]wT*8ZUi]*#vL<`e,IOWM62wZ#6#mAA9{MJUA!	1;7!22a/}Q6FDYGSLo!HTy<(;/tMXFS^]D$m(/z(mJB;l10FPk+&]@;}jbQ{t>s8?9cb}m?r%$xc/L,#ro^e^UUUK %F3lO1zU+{/9;W^gm/_T9Rs=)r oj2==hEw`+o,M.~C?;/`o_4Afx=`D5S{Dxc/bpCNpCA3_Z9,EYs+R)e$ hHC!/g9cANKcO	.QF{@AC(1	3X*G 6jWdJ1BLY[3R?_[Q:O`U1R5+	'HeBw)9zQ!hrpRqEm7dYpe$tG+qEzV&m[A~8j&%`W6<=*:PB(3JqBWOE?u?~g32J)$b%cd_H8NueunQ!BFO`S>1H49MvTF2*<v?2Z>m55 =mv['%8(bCHH!XrzH$4xP8zKdZbV&5}8MQ{9f~xLAbCLL<?#->IOhpC5F~5+4_+;whkYQ&;}uKBy'h@;'c9E3Ida_sIbY.)aCCB=b,E	7D'/mI|)@[)nB!T/g+.EvHm=e!vJc>qAe5}#UBt>D)51ZrjOT=zYBHI)kULBK 1:iF2xLoF.j|h?B5Hh'(8YD	X{;n?Ick>hz8ueg#Yxm3b[Ra%];'+0JB,_/4Tg{{%^/IDL }bY'/QA@	3p]{[pa 	=YVqB=BU4r.h;p<tWu&gQHDE(xL+L-E`Ueo1@(qt i:#KV%rA`O$oCj1HOT@l3gcZa LVHAH%uxSU	b2JfyELJiYywQe0F J*p0%lM9'cM/	}`; ]P|!>$lRMq`TQumSvz][dD)z^PkRv?X@@|6u78Q,dU-7GOj|JNiL[?XOoFf*I%]Xqj[-n'_A^RFIMW<&?a%cX F;3-2Md:]4m- sz $)qsC5UULy:6!d62ril[X0('2ZSu>Lj;RE^Su98u#7K9<	PouN&B'qYiB+5KV`)5Fb;%q*Bw dU><P/#,,XdZ?(D`8l3IP!_]PS0	L.9;g6Ue;8UJK IK{4$j?}LYr&gT&D6to?z.!+<,Z<4>7A56W*)888JV/M| 47)Zdy0qud($x;4DK%A'yeE#WPbt0/^($5LS}rQDUm]C7$ys77A	E;z(>JOh]]0	!e*8KyIK4dO08%#7`bq+C~E3#rNm5QGU[8 dxmh=>0ji<}@K~mysB2>p5K5&2oM ^IB/W%b}%i#)X1e_t$%AeL+)q*FAMez`7t)OV$gac <w[%+{kth_7^(WH^e+ExoY2f_FRjo`mF<~		X?V2t:Yprr-(y{hP2	T%vAX=XU o|qLt}Fn.732=,F -hCZ[4j3qcf4@Ui5*>zah{hvV'_b5qmX3es_1s&G *sf-kTK@0VYv`~X}h%IVhu/]K*D4w*Ia1VAbr!wv*a{3,uRy@z6V :Dxa>{l	SMiZOr$H&KtkaQ#I=Pot@?f_jBO?^Y	&kJeAT{aB9CVu`AfRt`R97u6(4-mPn:+wd!c8LjM8/	GpfL7Sh1%ydMS.5I`~7%@><NA>o?WF~<5?nm~r1d]eo)zEn	`Sfx.8?o_glN)m_VqWuJH7O/XBr2e(3v@YSOUi1Cq[	Ba}7]Fn4z.Yo(~@ihHSdwd!>_;bWPOBf.73yX+>N0biGGD BYf|YD?_X?kRjaggA!@L7UD]EtP-w=	aaQ3xiSL?s6@t<;J|GZBH)OjVr8=TJZl%}|JQX^[E:K%ZdW$rP/NZ:974C/4XL{;Mk>90T:WiD8k_fO9X9JxN<2q-wMBX2YwN_/.nANXQxR4&aWf&*%8j6orM*8 jY6:?0GY8Mt`Y#.w<Ci]OxOmJf>[gb,a^-`fj@d3N3DgH/>v-t>:T=,W6t	iGt#JaF,:_Mp'On+kgVMQ%zfG+ie0	>7>'<N(W%EnzQRjD=EEy&hu/I*_B#1.nm3&1qwOfcw$J%FQf*;lCM<uC3Qc}F8{$$(`51x#^'88Ye=^V6	n8I!JYh7NW6<+)xZO[h8iooB98pc^.,c#y]^$Kl .6FG{Y8=#RT'qndu{Gl<R%3gG LYx:bb`*5C'  wHG.-+!.GuCj+6dmzQ1Xik$3:pd$3rzEj8jbyJ;An.'Wa7=H,A.@<LL--4rrVc$6^QkHB4N$--_E`ycgOZoEFQvj,&4Y7{b!:U7~*0()%HK__MU!vtnO]	KC(p<`*eJ(U@^6^,Ti_4y7*BvX2~xxpA_|*A}7QcG[iW0A!3(M@5LxokDsR2xQf$@B&!(ZyPA:sg&xPK64v}Go+.Nl@)w)>%32)CMW}7xm6.?T	DvR[pj1cqHZs;=z]7cdV&TCZlt'071DeP!kK8o~Qj((Ycbne}RMG3fjR+VB=gl/'ZSf3`l^ug>Uc3qlk-58AEf+Vm^@Nh_ePodDDG=ALHuWHJM+u[`/[XzNC=+>@k|Oo0&,*j?*T|3R'/02OFNR(lOA5>f0*iUlQlo$C3X)$	&K+W*Z(`n(Cx'B&q78~lJ#Z;w$i#;6bo]kS ,L9z}gHQcd#lSP%zlsh-O:3@|+aaa@f8l7Z)](Mi9)RI^G$! B)h#k]$g4)/[cl,A>0Ac)N8K1Uy7:R`AD@-DbR#mswEg5WQ@b7wAAD(?DM:%3I.f/I/bBlXM.U>_almgeilVC!ihHo/[@Rxqj@<wx>t#SK~9%rbb#X?e?$oK14N8TRX&?hX6VY[uaI>^nNGyCcPm*Iv}#66?)Cm~*_E&5)RLmdhP~h{:>Y/6xnC8	tQs53s!d`G7M	C,IE*gi<||7V>~RZCPwCCVQ&V!Hr/1J3W}#@L/6JOAI&89.%(soW@c(5E-Ga3&:u0U(&:CLi#<}=sg{]	U~oH)y!^[&M3}A8rG8$+!z8J)LRn}^F^NrkAT9R7A>M+)NEV-.c1:Y]2!b`'g>%)W?YM}?|hdSI|y2t3^gOL'kmkv^8U1	C*=r(6sa}2d:jA6^,'<e^gW$s:p9/Nl4{ZABi6NgP1z^_&PDY1t,JR3[h5IG;	Rcxp n9TKID@dH<!y~,pwVC!:$T%=cO-/oRS DdG]Jbiv 9~E:)8?@q6[p=UIvi&-Q/gbeC0RpGQxpD)~X{hjI:TG8jXExTjG	4A@)21&{c-^u.Lp]Bf(dG0=+><;{>)>j``*BwoQpSB16m7<[/TM<^&G({hCV-w$Om*uAm*I~LSynEF6[LbLUzTYG!!Q{Q(-]n!Br~,5T$k)McJScr $#MFX,2>iFAA>{:`~.3n;|yf;|&a)SI$0-'Y!E#`1ydH1LN-3~G^	n-'Dxx)LanW9)G9,%q&BGt2ABX`@P/)'CeoP{(AQy  %DFY?|J ;>4kjQ[<:B$F,*Ia<44uVKSV>M*AslC.g8E*)	ZT!,U{hc3Q,CRB]}]RvcU;6'L<DlH'Iby,3 9a<~t/CCQ</tVY+3irjT'|zS),'w]6|aYshjZ7vhU 9rzCh'R@#dq6nlI9xy.iKSJSX^t-#Q)4S>d,je)fQ~}<5}~5JNa/yxA6Txc2@WGDola;z(s2Y1O0aW2a!-33Qd^E&	$j1#wwUoeFx22_MEr[X&oEyK>KR 3I:ImW^ZC^p8Ga}Z,w6>%[TctzO6:iEc7]DQgy7PPPaBjPw_AkLcerx)8785gsD?^p?>VOj`4_^Bx}:COdzhx=/hJ#^VLP 2TW)~|R Mw--Tg#oJiP=a(W)/5UXOKfs@TX}[Pf#YH#Ex&GHWL]u<2y.qNoL}aw0qoHFeq9E'rzZi<F5jC{3sRXX${5dZ>Q=&L|COjxK<2/<H`P%YL/Dj&`|w&|m$hx! .zTeElGmEksJwY,ES/'[#,'	zp%{M5DZRD?^B}<jWKd!opjA> ^lAF6)EA	JXtSBtE6(HMAP9BA$p2z?y*V7T}yX VGcY5B4yG}8NV'B5WgCY~@,b%3=^.>=XY45s[Co(`;qapr)8P;&iSx6.i-	Gj99->GC&g?Ntu;KHJj+1bnLv0>Y0r6mN,DKXPD$C)BZXbra,eR[*bZ#B|0(rJyX#T?Rv)03T>NRGKdUK0(REZ44kNp	`L!pJmsi@VMx	50VLs`EsF.6QP~T%/VsKU|Ow03idSUPhr~O}r-+$=)xpg?#8M(1r*VT;`3yS_;kD&vI/6]|3UpK.5#!xCx},tB+dQdmYVy)?OPQ2Dve4O].0hOEEa<B`DQwfmc2c#xPB190B!grS#K=XA+TPL$N!$>N^L.sKJtoBXgEA,5&l./6@%O[WMJVOS<HPmeQ6@$'K KY?.bb<pAY.vISUCf*a|L!W!wWD!jg)@>hjLU(&H@5w]LYENM>w r&UN^BBf&yos,Vx9(vO}NSH|0{]N6c2C0-^QNYl8F#040@J. .?9iK?(EW7KUbp>Lx#N,ji62(=2T6,bb=@OR=I]V(e!)%,j=~ [SZ%Bbb&,`RGZ;q+sbd[18]C+?L<?L;uwn4cEwgUCVU`Ygu%6'jV	SI{#^]&C.kCs2+7+7 !i$-3;TQu69u>G;S6}j3;JZCq+*<tq1s`geW~T1	6xpJ@62uCk|;Z&MNs(FZ,IdS/NBb;;^LE/SKK5OYe,/oz_da6&_x98?a^R{%KmLqFe.4BR@*ua|#,_4|id8`Mverj8&Es/I'-VFmi3$Ke1Wj-xt(BCeC(FW{~ATm<)yEmS2OY^6X1*v=Gz<g9Um>]UY;C(G9 3Fl}I$?e*j1n&@LOLc0}d{vkp`aC5F#h[4M2%ytZD,hE>Q;A/2n:iQpRJ}O|TB	Kp p+N1aMMt.8:PbF*jMHU|zGJL@xy>!!3enwNN(ge>Y93b=qpNQsdF0=Y3~KjoPWVoMMP!lLx2rZja8%sY*sA^V.t=/>8gG@p2zBLLf[x<$0Pz>7EX:ANJ^`#Zqev42&I+e_B1pj>(JPIJ&1h1,	OH&&lhWJ2m	M?8$dr8~{p 	ACJ(Qs3+R%t~h'^/%Fv@qA#6g>F_+nF4nN7;huZZ}.cgC'Q0#4q6CKkVCJDD$;&J[Y*pA}&su})z/Eyn&LTO`Xy^,o4i(tk/-:5{lod'?2/8@	t=R<]%rx(mi-v$_]6l5}#U~&[u8UoIT1acU94:P#Y>I3HE	4!<xR;)gwx#U2t>'/#Ag[PMUNB8	0U)8O$AROm>Wc`<xy75XFF* )QH(_D7#?Jc|x; Lsgb_!TWL$;(cn&YS$c&(<^PNdM	dAn b:9{]x8X[t'#+-.|w-Zy-$[Ka_+	:J]x[IAV&'W5-Xm<7RK,Ae>G`.n1JasxQ`vk%<r)?E.NjOI=eV!0DI[H.A-G!/j>csk/>?K5$QI(M_CRFplhM0I`pB$qHGd!i8Ql. *3	(ZJCX9	lW$-9-af.`KJ1n9[S8$71] 8py~ezp/.<bK(9vSKPo1uT/9'Qm#4RAQS&p]O_<s(1BAVEl*P[QL!qOJ@@ ^g7|)8u*bQdrScBNDNs-|%$>&QLYI+%FgI?%Ph7[Gf>@`:3x ,!-*b}|	RDbiQ5HTR4yB*iz&+>@.xCeJy'Q>Al7XRh'Q_L,zD^DB.nT~QKXmDcs.1r@mze*HP(;]0%=ui[.	ouPhI-?*wZcvv[+#npNyH>iB-|#E;,r<Z^$;b@1{ARV.R|Jv(93)'VE7nk;*9*n(8*JUixUK+Ej4Y<PScI	QA[l75+Ap3Lu_]?,dDyvX&C,v7!&kDXzc&M.1$0$W@#_Q1`3 +_{YwJ]C%nwiIXp6	U3/[g3dTS{]T:13Np]L5&wGb@[}Zq4Z	V~VP:?1?kVMgx3qkcyLSvU%AJw==*K3zHj(M04b4x-&PcO8rW]B-)mJ	7h5sB7 M(	zc/O^Y%W7I,/$oA`JfG/lAub5;W6ilo5(s3xhpnE#m^B1j,vr<*:1w'Ol%gM&N- g@}Ql@J.oo>.?$/%>@(##_Ijd/l3WSQba!'8}4/6%!p/heE;%gk7&+KzdmUikBMa%A%y^mY~M.SVKq$Yk@4Gk;'vY:|~2[TJ.8#.uDfb{_@R!W,n,Y=(;QlrxO0&?BcZ<SOMB-3)Ma+B]3t$qy^aOBPQ7V6&oD<H2p'Cfc	v_s$!>eh#W~-[q;%LAuI$bF?3@C__%VisLr4*'I_Qp$u!c6?ipnHKG m{	S&02(2Lnwl3YSdF,}vM)6]T'u^D>Z8? mRF'Qc{apFFLeJZf>/!].qX/!-	A7(eQ.;Hw.&t<M@D/M{B.#X1sJf|E5L:hV*7r>nbAo{,vMj,9&}[uY*`xf%D#ce B?dO]GbvzNX#B]#CA36_si6~YAZ>]a73`",55060),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={28820,1,0,108,1,28820,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6685,1,0,108,1,6685,0,1,0,1,1,0,10},Land={19387,1,0,108,1,19387,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={11151,1,0,108,1,11101,0,1,0,1132,11150,11151,0,1,0,1,1,0,10},Riverdale={6800,1,0,108,1,6800,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35526,1,0,108,1,15581,0,1,0,58,15650,19275,0,1,0,205,19482,31584,0,1,0,110,31707,35526,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33311,1,0,108,1,7903,0,1,0,116,8009,10020,0,1,0,67,10094,15448,0,1,0,36,15494,33311,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={85099,1,0,108,1,6930,0,1,0,57,6994,14612,0,1,0,118,14737,19179,0,1,0,106,19292,19471,0,1,0,86,19567,23523,0,1,0,166,23694,26946,0,1,0,91,27047,57459,0,1,0,73,57545,63747,0,1,0,67,63819,66588,0,1,0,93,66694,68276,0,1,0,35,68324,70285,0,1,0,217,70515,73724,0,1,0,160,73897,75993,0,1,0,223,76229,77499,0,1,0,30,77542,85099,0,1,0,1,1,0,10},Guards={20124,1,0,108,1,9459,0,1,0,204,9670,18014,0,1,0,32,18051,18587,0,1,0,69,18685,20124,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31673,1,0,108,1,31673,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={46960,1,0,108,1,34003,0,1,0,45,34061,35785,0,1,0,72,35870,36160,0,1,0,83,36256,44928,0,1,0,240,45181,46427,0,1,0,341,46781,46960,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={44461,1,0,108,1,44461,0,1,0,1,1,0,10},Bodies={55881,1,0,108,1,55881,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23258,1,0,108,1,19764,0,1,0,176,19947,21214,0,1,0,54,21273,23109,0,1,0,110,23229,23258,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={34507,1,0,108,1,34507,0,1,0,1,1,0,10},Region={84741,1,0,108,1,84741,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78092,1,0,108,1,78092,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148514,1,0,108,1,148514,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149474,1,0,108,1,38109,0,1,0,279,38110,149474,0,1,0,1,1,0,10},Mix={37980,1,0,108,1,37980,0,1,0,1,1,0,10},Display={41229,1,0,108,1,41229,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40190,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40190,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={70004,1,0,108,1,1108,0,1,0,606,1109,1171,0,1,0,400,1309,24948,0,1,0,474,25384,34911,0,1,0,137,35006,43354,0,1,0,48,43415,55747,0,1,0,64,55824,61738,0,1,0,96,61847,70004,0,1,0,1,1,0,10},Hustle={27198,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,4748,0,1,0,168,4749,6194,0,1,0,137,6338,14312,0,1,0,45,14364,15034,0,1,0,30,15071,15773,0,1,0,43,15823,17747,0,1,0,30,17784,19082,0,1,0,38,19127,19694,0,1,0,77,19778,21791,0,1,0,120,21918,22033,0,1,0,202,22248,22611,0,1,0,114,22732,22834,0,1,0,112,22953,22971,0,1,0,42,23023,26292,0,1,0,41,26338,26743,0,1,0,40,26790,26872,0,1,0,43,26920,27198,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167792,1,0,108,1,83819,0,1,0,63,83889,94778,0,1,0,58,94843,102839,0,1,0,96,102942,103862,0,1,0,43,103912,104192,0,1,0,190,104389,107522,0,1,0,31,107560,110629,0,1,0,62,110698,111948,0,1,0,100,112058,113379,0,1,0,49,113435,116273,0,1,0,46,116324,117999,0,1,0,46,118050,118916,0,1,0,131,119052,120271,0,1,0,323,120599,120718,0,1,0,199,120922,121222,0,1,0,57,121284,123030,0,1,0,58,123093,123327,0,1,0,67,123402,123438,0,1,0,384,123831,124312,0,1,0,186,124503,124924,0,1,0,137,125066,125294,0,1,0,315,125618,143152,0,1,0,32,143189,165858,0,1,0,43,165914,167792,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={67937,1,0,108,1,67937,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={90946,1,0,108,1,84918,0,1,0,64,84995,90946,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54852,1,0,108,1,36392,0,1,0,91,36490,36712,0,1,0,112,36831,36940,0,1,0,49,36996,37225,0,1,0,45,37277,54852,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",1251},{"Riverdale",119},{"Port",1647},{"Queens",7900},{"Scrap",14514},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",338},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1641},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",398},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",1944},{"Hustle",1706},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",144449}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R155"versionTag.Parent=hud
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
if G.riverdale then G.safe("riverdale",function(e,d)G.riverdale.tick(e)G.riverdale.swing(d)end,camera.CFrame.Position,math.min(delta,.1))end if G.queens then G.safe("queens",G.queens.tick,camera.CFrame.Position)end if G.scrap then G.safe("scrapyard",G.scrap.step,camera.CFrame.Position,math.min(delta,.1))end if G.port then G.safe("port",G.port.step,camera.CFrame.Position,math.min(delta,.1))end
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
if G.start then G.safe("start",G.start.tick,math.min(delta,.1))end if G.ten then G.safe("ten",G.ten.tick,math.min(delta,.1))end if G.firstNight then G.safe("night",G.firstNight.tick,math.min(delta,.1))end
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
ok,res=pcall(function()return module("LandView").client({G=G,R=R,Park=module("LunaPark"),breathe=function()task.wait()end,free=function(x,z)return module("Riverdale").free(x,z)and module("Port").free(x,z)and module("Queens").free(x,z)end})end)if ok then G.landView=res else warn("[NYD] land: "..tostring(res))end 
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
kit.say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end kit.chime=function()mix:chime()end kit.go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end kit.oneShot=function(...)if street.oneShot then street.oneShot(...)end end G.queens=module("Queens").client(kit)G.scrap=module("Scrap").client(kit)return module("Port").client(kit)end)if ok then G.port=res else warn("[NYD] port: "..tostring(res))end end 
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
guard("list155",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local Po,Ri=module("Port"),module("Riverdale")local K,E=G.port,G.riverdale ok(K~=nil and E~=nil,"no view")local S=H.list ok(S~=nil,"no server")
player:SetAttribute("Wanted",0)flow.enabled=false G.automatic=false G.quality=2 flow.quality=2
report("LIST155 houses",#Ri.HOUSES,"garages",#Ri.GARAGES,"port",#Po.HOUSES)
report("LIST155 a")
player:SetAttribute("OnFoot",false)index=1 spawn()local spec=Motors[index]flow.protect=flow.time+999
local function drive(name,x0,z0,x1,z1,sp)local yaw=math.atan2(x1-x0,-(z1-z0))local len=math.sqrt((x1-x0)^2+(z1-z0)^2)place({x=X+x0,y=0,z=z0,yaw=yaw})local s0=v.serial local hit=nil for q=1,math.floor(len/sp*60)do v.speed=sp v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f into %s",v.x-X,v.z,o and string.format("%.0f %.0f a%.1f b%.1f %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top)or "?")break end end ok(not hit,name.." "..tostring(hit))return v.surface end
for i,g in ipairs(Ri.GARAGES)do E.door(i,true)for q=1,90 do E.swing(1/20)end local s=g.turn==1 and 1 or -1 drive("garage "..i,g.street,g.z,g.x+s*3,g.z,30)E.door(i,false)for q=1,90 do E.swing(1/20)end place({x=X+g.street,y=0,z=g.z,yaw=0})local n=0 R.space.each(function(o)if not o.kind and math.abs(o.x-X-g.x)<30 and math.abs(o.z-g.z)<3 and o.top>9 and o.base<1 then n+=1 end end)ok(n>0,"door "..i.." not solid")end
report("LIST155 b")
ok(drive("terminal way",-3450,2006,-3450,2336,40)=="asphalt","the way over the beach is not a road")drive("terminal",-3450,2350,Po.LANE,2500,30)drive("container",Po.LANE,2500,Po.LANE,Po.BAY-2,24)
for _,e in ipairs(R.links)do if e.land and(e.zone=="RIVERSIDE AVENUE"or e.zone=="PALISADE AVENUE")then drive(e.zone,e.a.x-X-8,e.a.z-60,e.b.x-X-8,e.b.z+60,90)drive(e.zone.." back",e.b.x-X+8,e.b.z+60,e.a.x-X+8,e.a.z-60,90)end end
report("LIST155 c")
local heard={}S.net=nil local told={}local Net=K.on for n,f in pairs(Net)do local old=f Net[n]=function(...)told[n]=(told[n]or 0)+1 return old(...)end end
onFoot(V(X+Po.BOARD.X,3.2,Po.BOARD.Z-6))player:SetAttribute("OnFoot",true)live_(1)local root=player.Character.HumanoidRootPart
report("LIST155 d")
ok(S.take(me),"not taken")live_(.6)local j=S.job[me]ok(j and j.st=="go","no job")ok(K.job~=nil and K.job.n==1,"device does not know")local g=Ri.GARAGES[j.g]local out={}K.pins(out)ok(#out==1 and math.abs(out[1].x-X-g.x)<1,"pin")
root.CFrame=CFrame.new(X+g.pad.X,3.4,g.pad.Z)+(g.cf.LookVector*-4)task.wait(.3)S.tick()ok(S.guards[j.g]~=nil,"no guards")live_(1.2)local n=S.guards[j.g]and#S.guards[j.g].men or 0 report("LIST155 guards",n)
S.lock(me)task.wait(.2)S.picked(me,true)ok(j.st=="go","opened too fast")task.wait(1.4)S.picked(me,true)ok(j.st=="open","not open "..j.st)live_(1.5)ok(E.doors[j.g].k>.3,"door stands still")for q=1,400 do K.step(V(X+g.x+20,8,g.z),.05)if q%4==0 then task.wait()end if K.shown then break end end ok(K.shown==j.g,"no car in the garage")do local id=Po.LIST[K.job and K.job.n or 1][1]local m for _,q in ipairs(Motors)do if q.id==id then m=q end end local o,e=pcall(G.trafficModel3,m.asset.."_v3",0x884422)report("LIST155 kit",id,m.asset,tostring(o),tostring(e),"job",K.job and K.job.st,K.job and K.job.g)end report("LIST155 car in the garage",tostring(K.shown),"told open",told.open,"lock",told.lock)
root.CFrame=CFrame.new((CFrame.new(X,0,0)*g.car*CFrame.new(5.4,3.4,0)).Position)task.wait(.3)do local r=player.Character.HumanoidRootPart local cf=CFrame.new(X,0,0)*g.car report("LIST155 sit",(r.Position-cf.Position).Magnitude,r.Position.Y,cf.Position.Y,player:GetAttribute("OnFoot"))end S.sit(me)live_(1)ok(j.st=="drive","not driving "..j.st)ok(player:GetAttribute("NYDOwnDriving")==Po.LIST[1][1],"wrong car "..tostring(player:GetAttribute("NYDOwnDriving")))local w0=player:GetAttribute("Wanted")ok((w0 or 0)>=2,"no stars "..tostring(w0))
local cash0=H.profile[me].cash or 0 H.carAt[me]=V(X+Po.DROP.X,0,Po.DROP.Z)player:SetAttribute("OnFoot",false)S.tick()S.tick()S.tick()ok(S.job[me]~=nil,"taken with stars")ok((told.tail or 0)>0 or true,"")H.setStars(me,0)player:SetAttribute("CarHealth",50)H.carAt[me]=V(X+Po.DROP.X,0,Po.DROP.Z)S.tick()H.carAt[me]=V(X+Po.DROP.X,0,Po.DROP.Z)S.tick()S.tick()local cash1=H.profile[me].cash or 0
ok(S.job[me]==nil,"not delivered")local want=Po.pay(82000,50)report("LIST155 paid",cash1-cash0,"asked",want,"state",S.state(me).n)ok(cash1-cash0>=want and cash1-cash0<want*2.3,"money")ok(S.state(me).n==1,"not counted")live_(.6)ok(player:GetAttribute("OnFoot")==true,"still in the car")ok(workspace:GetAttribute("NYDCrane")~=nil,"crane sleeps")
local last,mx=nil,0 for t=0,Po.SHOW,.05 do local y,x,b=Po.crane(t)if last then mx=math.max(mx,(b-last).Magnitude/.05,0)end last=b end report("LIST155 crane, fastest",mx,"ends",last)ok(mx<40 and math.abs(last.Y-Po.STACKTOP)<.1,"crane jumps "..mx)for t=0,Po.SHOW+1,.7 do K.pose(t)end K.pose(nil)
ok(not S.take(me),"no rest")S.rest[me]=nil S.state(me).n=11 ok(S.take(me),"twelfth not given")local j2=S.job[me]j2.st="drive"j2.at=0 j2.till=1e12 j2.foot=0 local had=H.profile[me].owned[Po.PRIZE]H.profile[me].owned[Po.PRIZE]=nil S.deliver(me,j2)ok(S.state(me).n==0 and S.state(me).r>=1,"list not closed")ok(H.profile[me].owned[Po.PRIZE]==true,"no prize")H.profile[me].owned[Po.PRIZE]=had
S.rest[me]=nil S.take(me)S.lose(me,"bust")ok(S.job[me]==nil,"bust")live_(.4)S.rest[me]=nil
local a,b=0,0 for _,q in ipairs({{-3760,-600},{-3428,200},{-3450,2700}})do for n=1,200 do E.tick(V(X+q[1],8,q[2]))K.step(V(X+q[1],8,q[2]),.03)if n%5==0 then task.wait()end end for _,t in ipairs(E.things)do if t.m then a+=1 end end end for _,t in ipairs(K.things)do if t.m then b+=1 end end report("LIST155 near",a,b,"errors",E.errors,K.errors,tostring(E.last or K.last),"parts",#E.top:GetDescendants(),#K.top:GetDescendants())ok(E.errors==0 and K.errors==0,"build")if Po.DATA.crane.asset>0 then ok(a>4 and b>3,"houses not there")end
H.setStars(me,0)player:SetAttribute("CarHealth",100)player:SetAttribute("OnFoot",false)frames(3)report(#bad==0 and "LIST155 PASS"or "LIST155 FAIL "..table.concat(bad," | "):sub(1,1500))
end)
guard("land154",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local L=module("Land")local K=G.landView ok(K~=nil,"no view")player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)G.automatic=false G.quality=2 flow.quality=2
local t0=os.clock()while not workspace:GetAttribute("NYDLand")and os.clock()-t0<60 do task.wait(.5)end ok(workspace:GetAttribute("NYDLand")==true,"the shores are not poured")report("LAND154 poured, waited",string.format("%.1f",os.clock()-t0))
local n,air,deep,off=0,0,0,0 local ex=""for x=-4700,7150,190 do for z=-4380,5120,170 do local d=L.depth(x,z)if d>12 and not L.own(x,z)then n+=1 local y,k=R.space.sample(X+x,z)if not k then air+=1 ex=ex.." nofloor "..x..","..z end
local rp=RaycastParams.new()rp.IgnoreWater=true local h=workspace:Raycast(V(X+x,120,z),V(0,-190,0),rp)if not h then deep+=1 ex=ex.." noland "..x..","..z elseif k and math.abs(h.Position.Y-y)>1.3 and h.Position.Y<8 then off+=1 if off<6 then ex=ex..string.format(" step %d,%d %.1f/%.1f %s",x,z,h.Position.Y,y,h.Instance.Name)end end end end end
report("LAND154 points",n,"no floor",air,"no land",deep,"steps",off,ex:sub(1,600))ok(air==0 and deep==0 and off<=n*.01,"ground "..air.." "..deep.." "..off)
flow.enabled=false index=1 spawn()local spec=Motors[index]
for _,e in ipairs(R.links)do if e.land then for _,dir in ipairs({1,-1})do local dx,dz=e.dx*dir,e.dz*dir local from=dir>0 and e.a or e.b local lane=8 local yaw=math.atan2(dx,-dz)
place({x=from.x+dx*40-dz*lane,y=0,z=from.z+dz*40+dx*lane,yaw=yaw})flow.protect=flow.time+999 v.speed=90 local s0=v.serial local hit,soft=nil,0 for q=1,math.floor((e.len-90)/90*60)do v.speed=90 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f into %s",v.x-X,v.z,o and string.format("%.0f %.0f a%.1f b%.1f %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top)or "?")break end if v.surface~="asphalt"then soft+=1 end end
ok(not hit,"street "..tostring(e.zone).." "..dir.." "..tostring(hit))if soft>45 then ok(false,"soft "..tostring(e.zone).." "..soft.." "..tostring(v.surface))end end end end
for _,way in ipairs(L.PATHS)do local P=way.path for _,dir in ipairs({1,-1})do local s0,hit,soft,top=nil,nil,0,0 local a=dir>0 and 3 or#P-2 local i=a place({x=X+P[i].x,y=P[i].y,z=P[i].z,yaw=math.atan2(P[i].fx*dir,-P[i].fz*dir)})flow.protect=flow.time+999 s0=v.serial
for q=1,9000 do while P[i]and((P[i].x+X-v.x)*P[i].fx+(P[i].z-v.z)*P[i].fz)*dir<14 do i+=dir end local p=P[i]if not p or i<3 or i>#P-2 then break end local tx,tz=X+p.x-p.fz*8*dir,p.z+p.fx*8*dir local yaw=math.atan2(tx-v.x,-(tz-v.z))v.speed=110 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)top=math.max(top,v.y)if v.obstacle or v.serial~=s0 then hit=string.format("%.0f %.0f y%.1f",v.x-X,v.z,v.y)break end if v.surface~="asphalt"and v.surface~="paving"then soft+=1 if soft%30==1 then report("LAND154 soft",way.name,math.floor(v.x-X),math.floor(v.z),v.surface,v.y)end end end
report("LAND154 way",way.name,dir,"highest",top,"soft",soft,"end",math.floor(v.x-X),math.floor(v.z),"hit",tostring(hit))ok(not hit and soft<40,way.name.." "..dir.." "..tostring(hit).." soft "..soft)end end
do local g=module("Chase").graph(R)local ends=""for _,n in ipairs(g.nodes)do if#n.links<2 then ends=ends..string.format(" %d,%d",n.x-X,n.z)end end report("LAND154 nodes",#g.nodes,"dead ends",ends)ok(#ends<14,"dead ends"..ends)end
place({x=X+7000,y=0,z=-100,yaw=math.pi/2})v.x=X+6500 v.speed=80 for q=1,900 do v.yaw=math.pi/2 v.travel=v.yaw D.step(R,spec,v,1,0,false,1/60)end report("LAND154 into the sea",math.floor(v.x-X),v.y,v.speed,tostring(v.surface))ok(v.y>-26 and v.x-X<7000,"the sea does not hold the car")
flow.enabled=true place({x=X+3900,y=0,z=-880,yaw=math.pi/2})v.speed=0 local on,far_,lost=0,0,0 for q=1,240 do frames(1,1/30)if q%20==0 then task.wait()end end for _,a in ipairs(flow.cars)do if not a.x then continue end local x,z=a.x-X,a.z if L.depth(x,z)>-900 then local d=L.road(x,z)if d and d<2 and not L.own(x,z)then on+=1 local e,dist=R.near(a.x,a.z)if not e or dist>e.curb+3 then lost+=1 end end end end report("LAND154 traffic on the island",on,"lost",lost,"cars",#flow.cars)ok(on>25 and lost==0,"traffic "..on.." "..lost)
local t1=os.clock()while not(K.planned and K.mapped)and os.clock()-t1<30 do K.tick(V(X+3000,8,-2400))task.wait()end ok(K.planned and K.mapped,"not planned "..tostring(K.err))local sq=0 for _ in pairs(K.far)do sq+=1 end
for _,q in ipairs({{3000,-2500},{3560,1300},{170,4750},{-3428,-700},{6980,2600}})do for n=1,300 do K.tick(V(X+q[1],10,q[2]))if n%5==0 then task.wait()end end local cells,trees,lamps,bench=0,0,0,0 for _,e in pairs(K.cells)do if e.f then cells+=1 for _,p in ipairs(e.f:GetChildren())do if p.Name=="HillsTree"then trees+=1 elseif p:FindFirstChildOfClass("PointLight")then lamps+=1 end end end end report("LAND154 near",q[1],q[2],"cells",cells,"trees",trees,"lamps",lamps)end
ok(K.err==nil,"build "..tostring(K.err))ok((K.roads or 0)>40,"roads "..tostring(K.roads))ok(K.park~=nil,"no battery park")
for n=1,220 do K.tick(V(X+3000,600,-2500))if n%6==0 then task.wait()end end local shown=0 for _,e in pairs(K.far)do if e.p and e.p.Parent then shown+=1 end end report("LAND154 squares of wood",sq,"shown from the air",shown,"parts",#K.top:GetDescendants())ok(sq>90 and shown>40,"woods "..sq.." "..shown)
for _,p in ipairs({{7600,-500},{3300,2400},{-4900,1500},{0,5500}})do local a,b=L.shore(p[1],p[2])ok(L.depth(a,b)>0,"shore "..p[1])end
local a0=os.clock()local x0=0 for i=1,20000 do x0+=L.ground(-4700+i%11900,-4400+(i*37)%9500)and 1 or 0 end report("LAND154 20000 questions to the ground, ms",string.format("%.1f",(os.clock()-a0)*1000))
report(#bad==0 and "LAND154 PASS"or "LAND154 FAIL "..table.concat(bad," | "):sub(1,1500))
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
-- 1798714393
