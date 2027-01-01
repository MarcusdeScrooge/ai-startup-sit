local PART={pools175=true,watch167=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("`/%Hs	h200rFoW]l6TL 8a=	#7maX&9z=U{>%EW!)KUV>xFh_yYl	]4M(;	f@]#?pp,B.B#Z|X	m{MOm5 VX!7Gp,gv0$:4N1X?1@#t:-5<;f*	d3)3O*H!d/P)5Jf;!&qW1afp=EE7gn76=F!t##E_GI9[`;X;ADal;eC}[?Pu[~C|q`/;M)4j| $$zmLO*W_u'6Y;.v:_T@?W'f6~Ism,	(WM&e]olK13s=MAZ/^h1@axBNc)>[D:YcdfkD-(x0MC1]/&F!8l*Y?=q<@Q{8=Za5<vcG]ZK,p`21[;eBl@T?l(0BZ_2tsAEf=RPU<eU$0aBrD	5L O	KIU^ZLS_R_{sUUk@9Ib7z;:KQLf ^CcVqK7F1L^i[,[]rmx0B*R~/Ii)4`Oxr$|!b#jzo~2%iEu6ttd&deP-K!yyNV}O?)cY)U }W&p.Twm`+!n3ZW|4@22vFV3K#?DnKqF1<-m1/T	 }m=X:*uRre&'R7>'aU|Y.!{9Q@0r	r.t@r `4('LWVOLD[B-s/@NP,a1F+	::`f$/P3R)c>@<<ut{[cZdNFW46IZ.[|<X`RUNwJ( <2^2Q=x@YON4_PtR)x3=x,=gl/;_~2Ho6	[2;B{x6<HM'GNLLVhvar-7CNbR/IL;L!eC31!!	_*O4~^WOe]YV#j;/1Hym?HL*B)#L4pCnOpj&7h'-GuEb?(_A3.eJ!TkcEBD2RxP,43N5xx8ka@1'b{pxF<X2.`FRh7V!Y'.Oe!^4R7cH17>4B(Mec7rWcxN3O(N_*`NG/'3Fbo,)}=ZdWWP!-wZ>tJ]TF_T+%bG^TtYR**Z> C+}.Mg.)!hX)F_56S'E_,%?B%%M/+O5;wcirA,ZOAi=DHeR~8y=U*R6eN]X}T;0(4@dWNtSOGujd3ZQ..IAP!N*6hk[BgV0o~8RGCozZ#Hr	UMI7BT_zK?(v_mkJ-8#.JQGH0Y&%/&$|nECFQ>[S1kb5XdX^Q'U[F7i^IxMI>)uQj_Lnc[N`<`0JsHAIsGPm#AU?>e4/6UOh`,2n Glu0Foj	1^33X6YyA]$!VMWK#(9!sKr%VD*0VVQ]>y;_vc+]~; %HQr2!bF})eAPAC{E@,PBX h|h3sJJIL[zD?29)pC?Vs	ES;EZ[1/6:5mhA8IpS-F]&]yWZ`1=_Me?j!S)<5E=@}XSXhC 1d@WOnT-4yU[5Jk#'W$6TUZrs*QR<)(2doWgw fN4$!N. }(@h	SN(uOh@=gu0sCa>X!;FMyA9Md*6l?[JNxBk78bJDa%aah4B`N(5_2l3|s$>u)?t{B).@kVYwLR-SxC'<>P2MP<tw)1ur3	7L.#H<I>N,&c0):PtZC.	Xi])xhL	: {2P@33tD5^m/'^72BPWEYWP46t'Vrs%WW$E}cfp%XT6RPlxTW*72/iM$xD5+n!ZQlC5BBL+/0*:*3/O.6z8KQ&5+h{E`V&z9K0?BD)4QW*._zn!.:EJ/_oYUTO'V*?pqhu:YByK&;.`O:,9'$6_8,Fnyzwh91SE.j3[;0n1`{i%?&3>NJl^ySQ5LS,<z0quZiu;Qq?p82m	L,Yxz+q_[!zWbGd-(m!C5hCiw~'?3	bfWI=&#`[Yy;hnEsbV;`.A..K(94>W~ ,mzP?-209dt	H&q~l2]ctuJLq5Cr^y:(Qi~l;R=ny+!XqDpam@dHBp%[c<21Vzvr2zKD82lU63!f+R@=UW$zQFPo!'TXH5zhP|=H>1<P~k	R]fSV0% q+3g6I0:+;baL[dYV-0-R84gC6@[n@5xlf2E$&S.uUPA#	U`y`[hFVZ70$*:]svVs@=01T&J#-k$J+SHS+,lGtX@mN$Ygi yD_*omw5?ISd$</t)2q_b8VUR#mNGnGX 6$[0KO-.zi#}LvTdYY#K&>}ClI~}&K6EiM~%?b#wvp?IL#DJXVo_|H_GM=93@79gg:^E]5jYr4k6NQ+1J9b	/cv@yS`nt>C{&.t=2#w~ny3J`*oa_$7..9>T%k~@Z6%@N9W2N3!~GvJ#LM]X- (McIHv@YpTNB$ (`Tc$zKpq<@~w !(aSfSJG,8>M0f~lD6WBz!:Bua%]}u[rZl8Bs)K]$LC<PP ZQZ5zp} F[k@O8im4l1CpgIdzLRd]W2XGGX~A57a^0^?%O?Ii +M8D3+g:+QEHN4S3&#;:MvHu?3[_,Lh'.^WMkn&T~.eH?%0?Jx{[(Yhw4~bWY~5$Y%d^$SvdKv1uZ <tQ!!Po<z,uS{CgI;0w MM:BnZr!wGV.J+-/B1U><Fa;N,[gRJ`d&E8g8`		8:'A(1:N_SKzF3VaH9pL=-%QmI;;beeXSd#ztJ9F}]uU;4!odL!Dzq[Ed/#+Mu%nm.^@.>R>io<=pNQfZRii@32:+7;k0LlrWA*EkCA]sRs]y	6sUD2(&[G[&q'be 9U_)#%/m-D=GeD!{oVn;hbl((aiEb	A5IpE+:<P6lkImW.C1VQGSl	 9.,#[vTX,q(anO1G#6(J11) OB%%m^PuI7 A1&pu(#oC6hyKHH96lW*tfKZq&I(W r5[717tJWTMN{tAZjDS /.R)^<dxY>V%d.F	KN(_	H[!b9_64YV]u	^e'k[+L@xTG>yV),3VoOSb<hX_IEs!G9Jc6Q()0BrMGd;qX!GGjuU][2zC*VBp[DFv:NjGu]#&KeVV95z`[tFz*M	{8hF;.l;Y.=X>kb`J.gTxJMIo,]/)z!!Dy}UOybx#Q6QOhlu94=y ?	axedCk=(PcO[Yr^R 4a(IC]!%]paxgwz:o[a_|cGB#	Jb1c8lbL@V0or i^4rt.-_'RNJ3t/mGXN=:TL#4^vU73JKvAP.lgoI9'G?,kO::2yr2k)?,W/b[UI5c@[!=b/0$ZSIVhZNI2oW+{!qEH*5yTC	2;40TVb@U-$Es$Nm`j=k6S=5yx	%=A25kD,E,,dGi`3(>*(!/(S%[X	dv@{a<>(&c$9lI~_!LBTHa':@5QLqSO8V<Dt oWvpfvZu= ^1b%YGcqIIH^Y],[r@LG1.IY^%Z[!$8:|vpx(O(t/zj',tICLs#[I?d.YVd*bWkV2	LPA5:D(|#	=CTG.(t67f,piiS8Ri_vz]Hk-j_l`:X(09D<	Bwiv?3]}QpUJu)-r(>SmN8S]*g/-exBB/_v[=u	l#iw?wJ)Mjf:(??eX&L3tWNCr43,T|Sl5-e0ETwRoN~'Gj`$Sh{5{QMoZEcRv%P9!t1DAzhD0Xd;328NF:W(/{NV]UZIZT%Ko8#<@fV%;nXggQvm&'t>6$R	e%J+UdX/L&VRZJsM``mDT'1	[f,@iA]>Ys4[F3[-H^6D(AaN2P?[}n|s:cZ^>!b'Cabu]tjD7`.Gm5#wXionEbOJ^A<u#r.s-'[Ml<n	sc!qu({kqnMl5~3g)#FN*)%u=*PB>iwIpo:+mQ;I 9m(:P}~h(`P)tmO3Z-3NBIzOp@YPGwh]@Ao	IEs&{%88' ]DcewN6yNY%@b#r4w?3yv2e]0d%v!=ve;/Kh7BSfB[!mJGqQ$s`BAGk~vmz)w,>OrPaLS71+1G>@9,QS&@<;*L$<+R}YgPUCUx0Y2=oDeYAdk4(n4-`XX@CZ.cJWT&9`y'uO$4._`p'C){[%#%tb<*Qs	Goq9T8)=Q{h/ecW`ME1M*&x|>D<Y/D{<[m9pUPu+~b5}_2CGWJad%L,RkL<o#/=SEt7)(m1A}u|WhM><|zhRKYqjsQAFwK=mp{ Ik(}&G;-%VWe82]B1IH%0Oi`qz.G?IuwZG8	ic'JWRfmwPY|rL8RnWw]#q^V$,r*lW7ZfP[dr`FOI+^`ah8W$Ast@,3/-#z{S)R'KB3-gwi,xzc@,S`: g$@Cg[8{;7L%zBsd4ZTv_c@WFM%yv^6PI=K*0@@wx;Oq^cg8<>qfq=B&d JcfhL&6YC(}p;h/M#c@N ?LU_DCZ[x4VQi.UXPU&0jh(^jBg73MHpM)=Y Y3DF,9|yu575RzFHqA/rN'EALKGql_St_OQ:26h;Ni|Sbm{<!tU[/KW#oO|.sXY`*t,1bY;(:i]O>wcNiDw#<x$<)=gx0(ci^B{B?q,_'TlQB%)s%C%*d/oR!N:/2c4ZU-H(e9tWf@gAT1/MVyNc<G3TYKOsU/Y,^@B?pj*wr<!LLtS_@)W!)dh6Sl?wi,JXBz*~zX!+VkJ}OzRzf>c@!|9<=S_U?o>CMY^B(7;!@ARyX,0DIB% d5XB o8UbU2c4uYg_hmC]:]g[4]xY.#yI1f|nmRweDGJ@];g+5[w:kKp:~+P+V3[$v*j*atr52j_Hd&^2`v-6$@6sN'g;-Av5S'.=<r?^U(DldeAiO?Z]'GLUfW%Qlg1g8r0OS`^ Y<&W|iGm,%u#P%g%{S_7y#/:,V,	)(JpY~5$2Z,{1):supD$:E,lS'20)C8+yR$+W1Y7W;!EsSa!^#vZk	q~0g-ud[:/groGNJ7u|gdi{9 ApC8>B.fZv5$S};SJSks}G kbm9;vk?J:osPK10Q0Y6OUWi&{Z}Q-<P+Yy	GQgQhpRK/(k4gm<I$l&9	wb/q9&MjN/,L7	2iXexT0c%dtp|g(h7sb6cYyFKhM~PrvI_I?~nG:#i,p*z6R&>y.`fP'P;L]Uo%EaFT*]REvT%2Xe bT$,CP|W-rC]$xjA`$7dzo62A2l!6v9C(m3LN2.s79yO+(E,H?.'[4B(0@Bap	$S|3ryB=}o3pItXmc	[zr1(@S`f53S,uocG4Y_v&:n;8N6 B-4;9VHe* f_7sm4T87igV!+qRx=)a,e=+}W=^XNj#P,n/?ThDk/3J&9&Q@6S&BYN0gR;34-]8;(,TUQOak.Sg{@nt?J>o=D{V/6l/~}h#d'.{iSE%SOnIm;*5SJEFuFcwYQc'>IVs},f;Je'JAcFQFJ?JOH1~&MFZPy6K+/B%>/lS[u-^o@@sp/2}bd:$t/FFxxIC0tQy/OUBB$Dn;',aM8g50WGg&TF5e|[f+ fv[`!Xv-'4!Uehs3!9>tuaHL,VAU<m'9W(c;b##$ZZ7&rN`9vdlaqSL$DJ=WA%U2;=<^%(t`TD-l'tJn!RKM%_BkWM&ke1HP*P)c,2[jHZ<T3I #O_/U2rLy,{C>/6(+:1>a,:6{!!fsE_8/,4kWeTmVdXQO>};,26lfB,3ve6G_W],p)j,&z3vVSC!Mib<aJ&aBi/'s}W8F_Mak$7-.;caP<yp7u@~%(.o)5FL-MZ+^mE9@]1WoBUP<lKv.d=!'<.Dmg)`RSMcuZ-Vp)'/UR3+7tq)^^x7-7K-=V	X2)MtsWr]Qxi]B]Ghf6.hvu6C71htP)[-U+!Ad*5AE)S_a(7NuQC$fOie):.b,W$V%8Ge!jRfA(Kr4MNHd?'`{N >i.[G)MEnA5:5gBaGn4Z42FQihUdT-@V~?F+/k!>E~X5T=TKj_cHR	*o FUG2ls0wwNG(Y]sG/okIn>DG`pp<%YYfP`'?Q`Z_Q2[Ir,PjFT`KrTf(yW1XdLXsrA$.CeOB!Sj,3[G:OyTT0>dvJYuq3dghne9!{<NN'KR^IXe(8x>@@2,h7D_' U;DTO&jO$RRoF%Qn8D9ruW1.;,eb5=/-.o7bm1wQ]nEF,F		.Xf ]]>Y^0'5#tCosJa7R~rubKV*%!I.;t*gdDY=jq.,E@H/i+HV$h]g&}J@[a7?/[.H*w;!Hu=#=bPq_=J nS_n*@o2XQ<~+-!rA*C&hwkOh<CI&%4N6b]JZ!+r4C&e!GeDj3]1q))AF+[g7~B8:y.j1GxuXyE!e&25	 Irg(.h%0$2RS:Q[u@J_q6$Jn*g]7 `I*!D!IBa`ZNBeP+2>k_W{{kSc&sx;4N}06;!{ks6m9]JO^U[)3j,1BLwD'i9dZo+966k80Bv_x{6D!	[F;H.'4~n4q,>l{/E-*aMLG$p@R(vh~Sn~X18++PkZc0ic@ KdtBdS*6Q[W)YV&78kITCFXbN&_4ut7_Q7w;/	C'x.ik[ecc7t3Vt	;Lk n<D+1dK3._|EP|mShv!btb5V4s KM&tA0/^j5>)%tENKh Wf(0qe,TH+xy?IzJ,[6_u/U]E$*S=Y1EyDo)+bB,yc)/ipw4]3{1D'@4:!Y=l)iKOM<W_!-b]qV]TW6zLl%j063+Pw$B@Amy+-jT+l;IL%mb{@P?>}3YSjK=y4tV#W<FolG%EyF8UoT!i$xFn$&0RP2H)VxLT0s@cIJEn&G]lpW4<Nz0{@IO+]L^K rUgpXhV:a5:89	8rvsj_ mwZSqbnO/f3k5]&};1_J7/+il?6,K>*<[dEG)NQdFS.5io'qAU5CJ$P:'`q4nA@^:7 MV2&x?d|@#s/u}EK7SIF).BE38Xy72@K>1llv)lMGBZ 1$'k~RR/&EkTvvya<17zh~*@N]| 7Df_&3p>_3anTs&>FAnKiC;|)qBWT#n}-G#3OSazGfxRN2-^]r.az)	Jl,)V6+W(bMP<0Z.5*>b(.em*9hxEi6FWa!:mBa1u>m/Tj?wI	FgXJ>4I_l9K5(i1E	Kh&tY<D	wq?z8{Skk!]dZ3eCPz)mR]cmHMEdR#;C)aT;>P=X'rEl.9bZ07^77E,QI?BOnL_l8tmmy!_&d$(GTre*k	~:@%EUB++ZNnjD@w_{Y3D55k*!)RCQuN$8gLSA_dxs[wv:]&sd({{>r+6]UK`ZtEE2$3TNX4yY!NC0__~>IcChj8f.	~cI_WnJ/P9|//$<q,5ce'-k O&C>yic&3<>r/Ubt+}J4>Co:}DO?^HDOv;?X0v^QJpYB|+|m#_IcZ@TXkP~uf3jUYGG*XM}`L{ojJz#;Ercg&)fHVz.g,Qog/;>bNuQ,jh;'X5g2C#&B0qpU/>{K)UvkToxiLiU3KB(9$oG(>(YXSFBZ2WD@qyG^*&Hm7vLzm&=Hh!AI.b&P3PfO/==#3[s;1Ly<+[lg GMYGg-@G<P-@sM2pUuE6W	yH5SHB2]r8JMs0@9<K8kf=&{OD7tyZ#;Rn&}R!9	xOrD4.Espx=dBy!La(Gm]|G;f	`m[(_`t:p+&.4S}nXG@K>p$zU/~DYW`YP$A':vXa=&XxWLfa'%0Y;a`EHQv9G3[='.!O4F<,. A:lDhK>4vy7O(emf9Z&Z2j;	<w#ieMq=gHNOPc)8qJ.V&HiAJ3ai#pCZXx8>BB]D=_y3> ArO,UdYLxcs9-H%>3VSPFz<a>rp+n~3 $D-R:Yj1mb#x/]uDa% P>9+9R[?g'v^VN4;W>e_?c<O~=DM>=N&p1bskHQ0}hjPQn00}W^RG!WDin~1*<u?(S+b|y1JDZX{;YVtJh|P}!y'$p]j;i/c?RWMBzWOOgR&RP6atPK;32Q'mc(NdK}Uqw3rgCMw(7|s~40E	(u%-3{NAV9q`Wo?vKs>N8moQ&7Ta4F7:.?/	~)FQCsw+kjUj5	z;Rg#RQnf2M6;[)<H054C-8gF$!{b>1,B}j!hvN02>{HF!2+lQD[ct[I/Vo |:aC:Oqu4`2^)$b6C_e=^mziNS{|$J3a.Gd-PvM7mMGAfqa{NOX##h*7rUX9GzyU.n^/hlWhb;Q0M<ViBRqo7/bg/v	Y'klRNfh67_IDNMxChNb?91aD_6,z$Tz6Le0/Vcr-DYp3th}7oxx/tJ)h8cGpaZSj74_=?YHSeeyH Ozt&&i	$Kbxqb=m`QzfPv>>2MY??QF~PpdRayS2ILD%IF)x~)_lYkw 	%D'y9ed7'za1pz!]sv%IjO]W[=^%X2cYTc<EQ{_wQw{ nSu)-_)D31[Kkf2_O8oFIauE)r[qNor'C'LsTJV=P[eU;Fy2(=xo5s&XRnJY:+4I`&;(GSZ7YmMS*WW4->&#2Xkv-A9tkm:=2L!K|&,8O4cyi{=xQcOS+us-6/KNeO6}3OOMxjyf_:mt'|i^{.WFy]6?`}9(Yd*7`y./0R_-<D_d}gZN$K;2>HGa(exXK=&K?Eg3P7NQ+-@$i;17b2g/,d[we_<E_LjO:nB1?Pj h7f2f@	PEZ$@hW71O& m;hC,j0 ^OSc/'?*k0W-!NTt@j^-wx	Q^zMFUkIQ`^Sgr5>w4q,]Tl{yH[9	x,C;,2r}FbExBN8kGzdChlKOpJ~)c`evj;J7%ar-A6pxRRJMC[ BB/|M!OIUGR&1c:3t&:5NAtIR|iZ By=%(=)qlB1C0vfA	c	zoVAEC-`:k3jyHZIT6?g2/k1lIoyFz1eO>Mf 2E^W;t 'Bo;{)JK}G-:(YUwU?f{i>+J0c84n;k/9Y.#`jaP6C$4t)nPuJ4Uv-:jY(d3b^RuU_Ns$R-g2kHa?Rm]zx!56Q#$NAaYsa[|kB]`LJ3t6dy4f.9MK7+xV)QKWo1ZB@`zv9L7lqRF,BF` 40Sb16>s_2Mt#=x,U x$88x?6!,ez)j<}}g_UNtI{Y>Ehc1w9=tP~&IxJ:jDpk*y:}w?Ze-+f@ql;se!cx`&HbFEp>+dosNQHfak`~V}oofMi7[6~i6@E3%ZTda<wf=3wpL=@4,]1-v$0VC]Aw39hj9ADB)H-;Gor L_e	WEDc~GQ-RA#}R?VEoVJPgC:u]ZS&#Zr##$~ID7iddBbV#Se4m6hvB^4Y*!:Q`>!J4H7Oo!(`ZcH[|e);^Ir3Xe V)-cQLc?P~g}<W{.Fo=/f}:^bo3Ki-]UkyoV>>?J(HyA2ao%[^j4@QdSicJ7=0+Q]<V#R!**2+hS=[^BjA2	8<XV'7`y034H!B+k?AFF82OT-ts'e^Jlb>?e1%F,8!XXl1Bams&Pz>{@ x1;K]4u/?0]$lM](BLC3+hqT8eCNU(~H1iT)Z2zDY/Cei{yNb%LpuHs-}@]v#^x!R6|z%H)kKrcEO>Z58I,&p6iZY!$'2 7M<QZ+Q$gkr`JQ#7Zm=#8cC~p_%R)DtS)*$E0%u2<K@'v6#k17RS#7T@	J=5#t>=VdYXosca&.e0TZNi?R>;Lkx3v4]CYFD'YFE)S$?16M'g0740Q#Tb48NBuK*&DWr[[)AWnm=SZYrLMaT|9TAbqJ8EfJ<$1M`-N_^SO5:]p-G	z9N	a#G[0Wj^@.LF!N!7*/uw+6l	(	NU L&+>>^}*tkP,<@[2<x}orcd798'47laL1c@GK<gsZe(Q<oRZpy5X-*C0E|zeaNx[a$Em*tfJ)3:bD8gr3wrQl01W?ztI;G;^Jz]F@'{|<#*qrvBKWBL/^oOV?cB0NnYx:!!g%{D.b.j!v?9.y6yqsx&B!:1q[@>5]AR-WuV8.pJ@H3c{27~$KEYB0i5[#7;+^nD'7B&*rO/Kxb3R(8Dg}W?#3FYBFPa|#6folCo:$V,AZgvDC+I+A?hCJ89wp#Y%8hJW-P^7-pq4.nFAyH8[ba8k|{1X(#+^M+Z,?XN<e0EO[Eu&WJG8quPOXuaZ5WYveH:p>OO<8vM?9K:qt	~KW5!BWC.';(_R{Q6Ep##TW?INtS;nAV$n~,0^>2pU4S=!<i9=O	cLPRlSNYCT-k3li=K/;CO)wJW3QPDg(hNJ%?m[_3E.Y<;z0'2LArb_y^a&,@Isl)24Z XZK'&B7cbaT>wf[[-A%>TG.-TG~/&V+Ip02r[TgoQ=:P?+uNqDeqKJy%Gcr[^D*].`3_1d	mL#>ATdIuo~.=^P(X$DUlFo)KGX:;J0Y2I$O:}$$^1aTxmi.;'gh9!NFat4WUHp3AOp`=070q0|5p& >AqJJ5{!5</ab}}odjA6F4^th'1jlZK|:U7?$wTSQVwz6}<`TY(Y-2F9`N[v6eW*3BV5 pZ6F#s|Q&>B $c<29aIGW;=`[`0#E+h.-3m38:MAxN[?#VnNmL.nt:R(oZOswAxa$)4+5y36?=5X%US	o*TL52X_2E,%viG=>sjHAsiMw{)HNWJ%r*@m:39ixP5.J>h;%I	s1?tD}9`x?N GLQ-TJ=lC?xfm(?O#Ha5+Q,DDb3QE8be]Qm1,;~i^	v#R%+93Np'n0%Fp#n^R;EXWf/0*QN]T<+FK^YY!m7r}~&r$ g(Cuz,W;q#-fWN!`IN4	?mR?j{b4sOq./lTUH'47h&'z_E&w-('V.F{NXuH[_-u RcII>z,lWl:(<`*+S+pYyxnEH+	%cZA(EX<nm*X-*:'5I6Vi|B@9I>]:SSA3D/B^m}L~i9H`6f0l#U,RB&m*u@O, h41@>$	%$#]M`r_IA0E)@N;j5H/E9C7ywF4'~F{sja1R b`:W3urAbRGyclF,0pq[K0_H#}6m!P99s(m>v!!l;SGbx,2mfU[!zs($4xBg{w1z[%q3QEZ/?.,#x%k@X3`3 ![!C:TT6S%$+>0@n+Nt,>Y@J+>.'AzJf/+]24s%bcs ^YM	r(>WbIGU:,w:%:,q4zX> _N	){BD2ncl2--}=j1M<g8]K3;1K;}vV-rvdPNRa	2SvUy7B_R_z]p~_;#YEQ hX>=4hM/'EzW?=2OB'~1ifYj|E[o;a{AO~^$q^+@t-UCJv%@7G~NVE7'fXaB;+9o_H'L=&~4B !UU^:Z}3Ckls(#1n'wLcB`<qpi&LK.|C-OBQel+4WNU+B2H: `H)> I!(7_Htq3NY)/r6,e{zsD8aa}N,$yFX3&gt&fl.jh4djJ!IX>Mi_9#fCU_f0cf~T@6nH,J]?a0eFvP;NF15sWT8s~p%`K!TM,Dz[DL-~3Jv9B/ba'/`$ye$OSBrH-X,:Llzm<Y,:`im/AdcS}wO@*|qH?GXL%-TRISYaM>7Q=jTS7HV_FMw;+x5(Cqn>NQeCD:h:]5{Vp~xE90	kgoRI%`POb%v+>,b~Kv3e*tV:@'&e< s?t9iapsQT:|1$q*l/u~(u/- AB/+vC(EZc|VAMm9>{cB<+UE@Khw!ofG+$#MnZ.,J=5!8W^i;+J>*A K5:CBP.BpZVx v7YCUP0FL;KGdd)BRGG4&yi?&Z+[M)D6b-4gAvf%0.1xcYCK' <K?$eQ:B)n,x/Me:zKvYVHs]MoZ13;(MmD:.:#D_N4ajB9;3ZOY}UN)L${_NQ.-#;+,?56WePl)W@ZoTwQ^TND*7?5YNJD[,$29E83R9)-A/cuFpBJ C6L<VNXJ1.`dHu Q)C4!l% ?w#D2JJ1B`c1^$ *c)`oSLr.gTI00 p	e ~JSS5 9E2}ua=9]tQDAAPT+2R/Y{He8~(VKAbI41/q=??_A~P1X;N;w.xZ'DWW$0~9kW9e-b )8bp(a*L;OjS;z>AEiuMGC{cb/q.pQ{=]nN,]	nx`d?9|UgOC#^D/uW h+f<1TXiQ9p~4UA?G,}9`_{S7p%qD;xdrA+uMGZcV'+g~hCnw_*!:P.,0=SBE^YZLptROcC99R_EO:m&HY78sK@0T?QFe0fQk+#IKLV4~W=nC|iqa81k}P$P?3k;XW;~?J:s&	2IR7Pd7FMC?d`UUr?$/{b:;5/Vi>T0+yV,IsL{Q_*2ogUWyO}t3qL5,[f:]&:M*HqX;!kV49_TsKW}*4XOrywCB2AXQRE(oC4bU]mRN#7fqq_-0;n=bAp:m^2th9$%fl?M)`=r;Jhvz/=N-}D3HAU;X0 ?	-6zT>K824=E?$iayNS<A3{fWT&[&d/)|2.	@URNR8%zRN*A@,'[.8(Q?'v[:i8b!RBH0((4!q@fD4X%X@w'OjY;6T;~1VyxWwa>]b=}Mzgm+K	DJK`heJAtV)hH&RNN8KC,C=;;fbl#DzMu,Bq_e`(Lorh+3;3	6kSTBdfF.6]MbP#Dgng&3**hCw8`nk6}(mf_*II~cCQ*/UXge9vwbHY8R /YKz8o4#]A++#Z;-VhvIGx	_ER-WdzyKqQ0K0mGc)[/tCF.<8m4H,y-ar!};Gx^Z) ,GwJM:8t'CFyV>W2R4-8 NZGb!,33DoWs(?y]Nt<g S7!9p~n8N&yc ObXYBf9((JOO>ZbiQu-NZ&Iu!FSPY'Y<?goA	.p&2$r9RBg]yyLZ6mum MgO(l]+F:>&XK|BI`;t<JQGb~&)K3@,>c4v5y@mga=69(v)eaoB!'agPl)?FO~~h}f0H *81z*&i%f	~M/4B8$>c}	[1lGn/)TG_FU&XwSH4cyHQ7Y7pD_1@%zBx)NYkk^X;JaT6V2cJPo,,NL2!k6Z`=N97q$<vU6#)Be>	cL-b=WS|?1D7?@JAXeWjY[[#?L5-qylO$opTYjq&!*ltY)I>[xT+czA)lNO3F=L$}M*I+pbg^!WWYhC&`qbBeRjy,'>wPyDASn&km%N`)=,q_8gf%DB`/xpS_]]}, >L7g7Y3s{c1U>+	c0H0K5G^6U]g$JJL:30~;n+,l)XrjB!c:g?R_o%~6%.H#;ST{$aG*qm7A!V#c -w15?#_qTL[dL>!~(g^qlqO		^$4p=_zB>09%{++4?.G7E@kJROx>_pU]^9|B56yV*>LbZbx7zF6P}W&2pbSaH&ID*)w.%7c!yOZ<;Fb$.Sa1IJGCKZrL987MXHc D%Mm8rBhq2QpH>ce(,x~piCccv~`Ws#u-$hUEam6>gV7lZ|=hDoIfKE`*B$+ +Epd+R<^M@5LB~`9	u,g,=G7QNh2mt5uxW,e,FKpA`~p77.-9'k/	V4&w:3_QJz<#OHr!*>{tb5UD+WK1b`;ZnJATb	D:pdvEq1~C'%wXZN.33&(v={/{gv=NpAzXDFkSj<VA2s%(JNjIkru_{cATtD	'7(-r>QYL^a9T>1YeY,p-nn/-88;A&XBy{qH]]y$xwj!Lbj+z .8i*v5V	Pc$k='bF( H*xa1@6;K+:#YC*QVgLV6LKjt4`BZM(XZQ1gS2r3bg]rXpy=ipX#oZ*ykK3>R=TygUSsHKJP.ZF/tdW'.~,;]#tf8Ky>a&X:SYLQj7O<dDH0enT#L,UIfXD@d&{gZL&44pz9EH=6p:$hCDDy.FkKxOFHYC}:?!>3D)0m<!!Z{YlR;j=<S`!DI0DR*_@1=<EUriOqAMb>4d0S^80*|jiJkmo`V%0)a_Va*:)h43M4E)<Nahq:aZs#rP?{Q3Gn&SnD_W/$Ak/+p82E.nl22/-&k}hk^Gl/M)gJh{4+dy~rxlDm`(?Vp-a$551*[Q<ukmk	Z $Z1@TaMSq 8K93mfrAJ=1h0:BOYi:2?(!(~_j([j%cwj/i^AfJ)XNRYR;'P[D9Rmq?1>Y[7DO:5=v6gQ	h0,Y.s]pgGlkEx@0u!2qG :HivNfJI43)!-MX}o[rpJgo9qc	9Af.6zQv0?a?E>L!8!x|(>-;6_`_f+QO{^ dA. LO_'Pi2bf__c!5DdR~6P)3!a_]v;HcZ@fO(dSom3?Fhw[FC;'%_oMidda@0uao{'46lmjn#N0Dt_1e!#Azl$TM^>&C!.YNx,Mg<qrw>+ JZmTzNINocJP^DVIlVhi-qFqEjwgE#&BIR#B6;g.=?DgT{M!$Lvo4	k$4K0%:aMa:`Yi?dSBgvl14R|CR?{!	6[%2sXB9}Jy*0N(twEw2k.v(<6%C}j	O+20(I^pnuSl>x^b/,v}+RN,4){'^K@YM=>7C#p1}A[^S%)1>1E?8mC!5O*-'^tHEqKD{30m.wbL,%^*4(_a[Eyn5GY/9:mTZiR]U+	/~G$Gzo?:1/+~5b_JgO	TVAy;m?dRX3KRqW`&z@s_bZ5Vd/s(cFlOTyLe{mi&y^-Kw$!)c<_wbhCI0Y5S|38?geM9#Rwh	'*hC%<MTsLkvFeS;]/Z6!T*kRoVK`(^::0j[hi*nlaT~>Z-AT9TB[)yYHpilplf5z8L*q>l0*tCCj6soF7xH#j>T-,Zpm`I.?H[$|I<#?=HsM&EuA^R[?9f-s6_x6'M6=`h/?	KK!Sd!oUSX=oGl(TUm9XkWFlA]1XQtQ2IF}xQ5IK}iG|)4$&W<LSG4NOc 6+syC]|}2$^yTKJrFob'IRB.vWxmB!mS+sZt0Pb	o(	j)Aic+g?4#[Z	;/_	LcxGx1X>o*0@trl*S_7zlvWh!4BKfY:i6v2|+h)+dj|3	S}f_M{$02v]m&M/Zd2&^yJx92]5]^FX9BW	`hJD#w6$#VSQSykX,dN&l~EE xSW7=V#]#haFZaNEjQL82UFC:@QzuQKq`z|6H*.%|#,xjt6nZUl2'%{	6^#-<ufYp~^33oI=dGY;Q_w(oD[G6lVp=hSa=v@DE)N@N10btO1's|~<fUJ%Q4d&s)(pp#>xe&`3?=BM!-e[x1E,PA.~`17}e9!~6,R#_>xu^(f[-4IrzPW@aR+B2Gi2CEHkY!6^x:obcLHJm)EE)!i/*`kY$Cmb$$[M=4hm$EJGS*L8= P<!u4:|-a=Jb7,a&dEx8Q*}'PKJaE0@u419A`[.2@C0TTLu_Pz_P!qc*t|=[v4Sv	uK8Wx(f:	YOf|cr8!UPDYgp`D}O/&}>za~CYb;QcC1lFAdHC	^H2*&n???('T^*=z-'+1u:A0g6E';k=#:IH7h_?y]qMs}d L%&Sr828B5Hp~$_? t#mKH,0	CC)XdkEJ(=$z(nG,=yb!=8J@z8c_i+$yK4p^5lwF;oev7 G#Z;{S8YpMYJ:R{=Ly3.:4aN5N#	4LeQ]VRkjuHf_&,@e xuL19e9`R[m;:q+YrKeVgH^IV(>IRux(h0} e<H'@ UF.hInNQC}&PUbJ6:Flzg:'L~QPz&MO3K8-:<beI`?#tBajY~p;Vdy;M-4>WAEg^?!lNI.4W&Eb,1)T`Mf=&Kl.a?N7[K	tB	G)i^] b%=<s6?si6xfE5,,94i8'X4[25&6IKUz!p-cwBpw?s#&B8-@A|')i%!=GN>n7U?Qer)XRDF7h&VTv:*L`8f<=<R1!XiK{yGzGb%sDb':&/1J>`8A|3pUdqbUC2)53fb1KA p0%	CokXH[kt}#5DerR3-`&Dy@W m_JsEZ8-taaF	j=<bu?mHq3$-<w<nZV?-UtE{}fDx0i=[rq[Wj)-(}R:v*!6oKKKoAv8T(|N`Z17Rq!.EQ%H-{FwN}<%dK^Y)[A$-Uz9JPPJ i'|Wb@[(i1`iC@mzG(U[9Y8s}TO^[}>&jRvGE[43hL=c*<nI'nmJ&!I~OvfT#q[tg8oA'@rNOMzKW;M[,#64HX,6/?(-b5qFHoQ88q:^-98o(QF$^DPW3Tn=6lV94X2E$Wxo^GC %[Aa<p'c:*t	qQ?qnqU$	i}qv7:z1|]Rbtm_4^<3?	Cj~fo9!TLz5M	[_?Wz=2^n8?d'.aCu	&41KNJTAR'*h|/!Gq-;ZueVl1NiX%ZP*ZIzcEC`73+ ]rJ1%|xdI*5+`A)XXSv+ZP:dzEmo,C PNgX.va0n7Iysc_U>s__/|G^;QNH1`E~VdcXb!!=:/[`,NawxcC.P!8twJ@-uEHF>*{rQZ:]3r2)_VXUR:`o>6z*|O1|.*Cc?8b]]AK[BHmNjZbL,{@cMD4,i!gcR(7lQU7UfVU)Qw?brz`i[6;-Gj=NlC:m&ox>EWdVHr;G%Mtc?w(5Nj|9x!PQObt'ri&iQ/a&u/0UCD^a/Q:/ov'd5DXSVK}:3166.]8#K#xc-]Vb<XJC6ZY7l-y4H_)=w@qBzH]z`x6<?SJ:8G$7~NVZvDBG2(yJPiI|!n;6Bv@Lhz2Bnz74N51XIJk5fw.QRXUb0 22~jXa{`Ho-aOreI7gv%c^|O?AX</IVb_rO/e[alAMjXFP2)hvqNq?wY#`5LfG=wN%wU7:ka4FIncOJ{teN^49CtxU~xN/>ksH/ON}Yo'Q=2)of6RN)!3i_IRM/j0AEspv+EQF8)]m'^dP$<DEvtEqZU|yp)~2>_:Y#9yk0Ua5	Z80%DXLD|68fX8PbR ^8,/9.[8u71|>Lf]N}.+14sx8E_h/jbXo%F'O[lE+{yMm1()C6-n	&__M1-8^&%YcnCqO@=j<rOn]8uelTRqr:Fo6>JchJ)yk%02EPVMb])/9+:f&VbO(<kdw#48;:+o;^)q@.:aeJ=n(l)%S!Y2|-|`dd/)Yz6<@|1%CmE|n2k(6Xgl$$l1@,C*QGScZW :D	:L9#3lPJR_I4P8Ko]}4UAP=>.4OEH.<;3L5>(pC_S]xIvOsi->(VwE*;Zoy) _er>%56cJ2:p9K2;U#0[[*cRB`E.3|tC=	<0exIx8Y`jPKJ1d+!|8R6cJVC==N3.H4x&HVM;67(m~2M$~_=^~NNyFK`uLZPd=YafY6Yeii,lWoo#L<@VRot`c<U98/m[8yyLbA_k3okD6|S6(R)  $?@hz)	.Ww8::HWka$3>{R/I+XB#Lj={/1ss){2S	vT4cl$ |o]wTo&ZR`*2,Ra~c49DkzVua@@&^WF?zQr!@,gbiR!hhL>58=%X;?!Oy@p6	8tAO<Y>Q2rL.b6sN`<Z#XM-)zybjemUJB~CqBWZ%$k~AdhV8b+x4f=Ffzn#4MZ>BE+e/k/h<}pw/OMe*_:[5/8fQg3k,G&6VTAtg}H)D6S7mzA3ucijTM(=<4]j.Ox><*KSbVN	WrSJ59[8}%*E>:Q_!-QM8Gz#2,(II]K9l[Yn NQ;FW@ZkvP=eO1Ts cD'gz5w&]@s+G<{]!N(/jNA^Y#~9GTq-k>lut_WCM+8m$)kX(swV]|<SJ[JI8W@/3Q`WY!)~M]k0@dowccz.A&x-WnVU.Ch+exf $N]9keG8vOph5+wV#%v)FBRXkm4%0D>RE(F)p>dsq[c6UV]S_|{m9GO	T$[x!u;aL;xbpr|CMhEEz<z<4Iy(4B=K=RSm4`[ZRmD2 vU561yF:[$I#uPvTV[l8L[CG0D3pD]e6&H'u8p)R;<S8%$@|.U^`xaW!FOF7y,wp&=ZW;'hH5mEG,_ EYWY&64p(u 55^4JdRzum&+MM[xtrL:	?&^	2a]'-<Q9TNnp.FdWNmNxG@:@<foyDWmI]m0j@ .%G3GUmb./5N]]*@Crb:X.]:0}977#tV1+1]H_IhdC1&2)X>%5[:fpzE|d)YRc^iwX&zR !G:RE(GE2Or={OuF)WovUv_i:ZI{tnxe >~34FT	jcZG?T*/rwD+Kdl2')M|0{|98?Q!;KCyW.+5#8cH<SV (wG3zT:UZO]e!,_u21M$KF?;]HFI+[DLS;)x~7*tXE6CjgV1=g-fY7Z`cwR}E=GT^7h@~(J#!4Fb#R#e~bcNp*%SF+]tq;23cRB,bIUw<lr!r?^-@9'fmbhgu[oWP1Vy2c^#*<qh,5hYeC!]s%MDh;8&uJZoa0hA]+#vMrpk}/'21.z9sW5@QA#Y_$V+K~* iyHB-_WDe<,Lg0_z&9km:9SFy3bw	a_kN$K7Sb*,Ya>6d9F&N!6[{x904n~a[QB6f`$Ko;#]b~}S ^b3UK|%((O.JT*UG7y0>Jo8D2*h0L;{>_!emWhFJ1,W5)$BmS!D!M&utp>:3a7m)_	8'J`UO5^b#Y(!!{iOVqwi5mG[?-%'(Ti2(n/3MAB~-YBG))8q3V4S=]}SOU_/wzpd/<%D.[L<Y	J@(U`+6/#QL.Uv#tVZMg3V%'ON9m5k)-; zn}d W8i],@^~u]+	mi74 67;$dL509&!9+sm8(t1`(=TTdWo@	3,;It196SZd9DT}qlg,_BWVC3wdFl#;g,F6	m<17;'<4|0	0>BEP8f5m$L~nx92zTmdEn5'LVYuZU:PPc%K|jB396}lex&e4; h%ItjaVctU?/	PwL>d$T.yD7Dw6O#v7~L0f[fk6{.%!j-3GmyK	l?zT]fT~<>bf8#v#`?7K7W$iHWEMt{r Q| tXi;?>3D_D,*qd73c&gKk)&`2s{IP_kEMB.%CJ?;patP Gs3pqDu?oNdq|FiHb)M=X%[$VzA(bFu#<CMENd$Q	(CL_W|%>?Yw.<o;@!4<k^a1j:.3>S>w^:fuC!lpeCL*P_JQ89me;h|UTlDRW$wYpUgC!6VVM`%A&obb%@#eD~;U)VPqu$~o,OP6U@v*mMHch4}bJCF[a,]W1}h[-T+4Bg:z&!BNMQF;EYzCj^lmiJK]Hy@&8;q>UMOe}r<GK-7OUsn%407pURhIAY,(i|lU6*'P#h`g6BL |)_)O<C&>Kb-zd{xYJb|m067cBNa^eM9rE,U6zYs]pSI6.Mu!B_^uyHUPWL%7F9-5$<D^qMI]oFQ:'Bl{S%72qr%j!I]ki/`c<g{M<16q8BjPO{!54R&zCT>W4I>h[(3^yXZ>;/`9;5U38(L`T)dy4RuTM	XP%:n)Q6.G^.~N+Kn'9|B8i#0nEg-P1b5QS&.w-_HBIYJW1*TBJyv`jt^DY}Vxv(M=0sWhMe<JN;f:{V<af~?z(Wbn>?lNWt.VGpX6?&;?r	`c6`+`;AC&J,{cMT-<Uq0@bo%mr)5-BPhyZP	S(~s!JXGz7E4;5:WnF;9X!,tz1rQD%WiM;:f%0elV2MWm0!yfR(OfE	p0,x8lR&np^orB.?jW4NwK|hz^6m1r}6!ZeLSpsu$4.abSN'&999+0qo}Qp'{#*T]k;`r|rSlI7L:|&NY((1`4U2dzcM#}$gCI1m] I[|6lHt:&N`ig<-BBYUD!yB`gu  UjvDg0e~AkM(r37x- Q)QFS'O2>#L3Sd@3OkBUZ@tQ!dg:`vsFyWF(OYQ~=?fp^N>QfP>vRq`,ui:$?:`LW_0eA]a<:w)~W~	4$qcSp)<p*YcYr:eL*URPyoPCB,C<@-nIX5	66 !Rh)pFfaM5*TCMs c:MJI1+MQ;nt=.vDzlv6-M	VcZn2ABSKjSGr*s_%lw0Q.&GT6^$-v46Ai.jC+br;Uc.6> *rJOO|7Pl,^&5P<bv]*6N9UNPkmEr.T9mW9hXfVH	{BYmZ89PA>;0$QXMl%^K7FjP8;HAZQV&6rm2]';#hE(#{ZL6drn8l&Bq?%6-'BAg`	7tKHW<SWRa;a,INog6ra|@b<}9WJx_kYh13VG3k1i`^vsLggCZDJk{-xL!<Yey ~%JAiYKa3	pOX@(y&  #R+:A+^>QI#nK+<Z'AmUv|)9LwyU{w*rAnl{ScuTs6oNn3	,f|SFx-x=!jnG&xBBk.|lsj4PGY(i4IA#u2'qn6c2pWpOAuST)*CE7TVEF6B$I')h6In(iEC@o	FBo5L`]O1Z,+~t;4~T!@%X63u&`b11f-Ip6QFO}PPt#:3?~Sh? ,3N6IT^5WOd9Gu]=fJ7S^$pU+!KVb-3&PTBj^)L~M4XHgCh~.e	ewwWML!x(5;!2kUMW`*?G6rd:}4ng*l#o_EqzVE)hc	Y(B<k7Jkjb;QPbHP #)hNm-d-g&+W7O&<,Z<Vj_b*b#<N'.F={P6$f'5W~84>68(}57.xqS4Xr*g<$Zb>bt]0L&hLxH	>+sO+(0S+	Q&6*6_>xh9_+{d:,3c;;6e:(s:rfh5,d{K=8%2!$>ID^EY(-ds!%VO$86ycw@Gk(nXB!uk4P5a0n.Q)e'[jDJfxc@66]wiAB[ko>#nJJl=zB`HR>]KcMt__(m)q.ABXc)Oiwg(554N=M.~Hcbq4Y	|':[)8xAM]xcfA>)EU,:G<B8:aFZ5}`L<}rLNAp_$<	=QVElHhbkz<BaXqpih;)@Y$KLnQTCCKQwgE	&!<LXLA.3By1K0zfJ'(Cs^.ePF6F-S!QS.?/j*^^j_~~E+^Q/:c![oW?DugM3}NA,f[4<HDE} GHrAKk;-(Th<1]r[=h;@-v^r:L#7<_tWwGba!MU=+2GVm`$~?)mzWK^l<30<XT<k){[@!s.kc]SLQ#?K@8]ddg+^?xb}VvBk5|2HEEY!n 1YkDye#a+:nNFPHE=i@6xP} Q3~[cNv#jgl1!rchTS3Ms4p|cxqN,'YjyJJOUmbdt,eMI/X)Rl*#E=t2UZlO`X-rO2|2F_OihU>9!Z,fI2W~#g>nPX<M7iu4u1=.	.*84B 4oap4-9Y^G,6@#l^VhEU4aaYg{F;65^7o{l%W cwtQgEMiQVb$}hR77XI7	y,?8PvOy6nGFH#K3csd>`Y 4-^3uN,)-1y>Xz<ty -=V7;b2e$Z3lNd^!'E=*d2?pvT-4K#*.	#gc!R5L<l,I#PK%;d@$n*I5eUXteFiFxBAW2|-8m4	m5.@o=::VCb^Dc[ET=T3xAWOZ#tW!$,AV#?%TzSEGM*c(?:/Ss@Cj4AlX	YEQ6]5go.9q@Oj?B=;7	Z0m,u/Pem@V L(9?CDEZ=D0A9f3#7n#^Q3V?q'&'+(B(+|o5D5Rk-x.`]:mry-(fo,(</$hDYNoJ*H^C)l8 &PuH1+	p.f s	z_-v+$R@>r 3Dc	NeC=F3DEdi=^}So2>wtU0]gT5;	A:or!^s?=E&>9eES]jP7~0~XJ*YIFV4?5zv6iR*9$T4^XpjG:PE	>V`:*Ggcbk B9TR=5NGk>.8dVur2RKNTCr0r }cWfE+XzDGy?>v?od;`t/]>'.O,rRLK?i!Yn8^?5;	mY-L@>`M#7tgc)?pNXr&:Y>9*ga6Fds?E([%8#s.XmfO^clY+Sb!PQ:rMQh1WX	({{oy}-FW93aQ$$N+9BvwC)_ :)M[i&GIZSVa<CN<sh+RsWq<mWs0J!$A w)^;e5Ex7D:/>Fd	3`#0lu5h0u+VyQdtcO`c*ri0	/Tu@!PTPUZZX8,:tJPdcoFuO/xWG[-=&M^! w*Z0Va~OU>vvh,jNV8~6WbCACbP?Js^Hq7[#.*RX5Mhr1IO:+<AU b#	CE77H! ?q6B8}]j/KBD[EJM{#ij7<	Fz#+XR.3yU<E+0ZP0:)	?.9=%~_]FRvAuRiY	L&t^^7R4A%jzy%7[l	K$_2#>$45*?OLOE5mA3R0jhCuX]W&1eQ$3}, i)?L+NhT	'C%7IUfZB-tn@t{lMbIiJ=]P#@Yq<*VB	#:]VudQA16w9%XFCO'q24YDij*2S<m` }-x!1=DZZH=*PXMQ?+YLy(+FT$?<G8y	wv?hWcX|dnO,?;c=ruZ`5!U;8Z>@8P==*bUmS@Wq96ROLpdc,)-fVYH hQVJVpC5KY3Nr%9Cs%xOL~AM]L&gbN$53c	.Bd8u->44|n7` O`P]H2Paz79tyx<muR0a:i,{.!,H@eEKgMxACzl9+lO&4FMQ1GAe6-eG@T<m0P@2jIvQ|Hwc}]v<I>V`[BMU^EbFcJl{g7v8eUA/a	]']]xe,P/[&W7Jm`<R	J'Y0X_ivkBuy'!fNtW/'9MD(R8I6kj7|BOo_'?(Gce%l@'zsKM=)k8+PO$2Tw/jGIPi/(G9KuMfRP[	c_ZZsI-76f(0&Z}E,0X~`Z(	}p.W:X<B3]2d	Q2*2FD3EekLma$R{Otb/`>IyN-Mo}*l}r]7%/cqfd/rP@GW,:TfT)SptGPXDxpY4>EUO_QT!JY&>h{(>Z'F6Xb3XdYgBP #$0*%u[H/E?eJ	N4p5d %KmQp@NY;8iBl$BOyTy][K'fZ[l4:Ouz'=*iC,nAV^FU+H%`KJF,<`vO(b:	?FCIJBh:zWPM+~'XtGK c^L-IgC&u+OX,##*MQc{AI8X/;Gmj/r2cSi6tH0IDYVA>[u4r$,O	NIl%dYf`#K!.,1?d,[_Ea -{`bSy$#1EYE8G~,ydaVT	G:-.nGOn=J#MhGE,QLEK!`Vk<NHdZsJdKZ$Nt(U)(2#$Njjzfl%{?]k0qhX:zQ-?s<)$Z1#r-Q4K2=zRCP7J(=% 	0xun?XJ-E'FT75Oj7TCebptKA>qs~ZFh`*mLf!2LBM<T&>aoa'u~M`5/dr0OO~~ST00r;:0$n N:=3 |Kq;.I&+zQ36`k>&@Pcro^R{NA-6[g^HA,oP~*i+aiT6UX!ftEGZx9s]-Ciy	5T='|	j8HeYdM0Hj[Q$U<_9!hn?0(a-dAS&W:88QRi~%g[SHO,f,h~lZ`2Veh#`w1L.	F*&1zUU`xQ0QWN+e+Z4qH9B9'rQU7fJ>v4|Mb%[=B[0WYZ|1B+RX@U32q9VdK3V,~~kx$.m&SZN c-x6PeaAYAHER(+yv!wYZm75~=EX)#).o[>l!G8<n3ZLm|:`nVy(eX<@x?${M3TC;a+y $3D]#t4wW6j>_3+gV J28NB'c=,~i;*11]bH=j:R:Gmyn WUH+ha!3 [ZivzL9mq,?3Q7+7Gy`*|m/YDn,8A!f$pu2amqJ!6hlyc@t9z`}azuk^WFEG^07%)0i[	QPc*Wt3b`q&1f-(JN#)LLOot^Z#NWEczFaM~^o!R,j0?Hmxzp*H6W,3ds7tc>pMN+g{0?laozaD]AEzS^TfhNOwNLe<L@@Np!lqCxS:W&9C}d`?l!)9FTGD-OR0:3dMcdSIfCG;N+dxR:<<Fdo(w:Z-+*PL^6:ap;>r~({04bGNC.{9gx+aC,)D	bk|%>^u=@QkL6Hfgo1pRP&-+hOCPKXv#uCP^;?z],3Y:[Z&YwGMi%$%]?L<8/T@Q.34G ?F+PS=3+w/Iy</0?;n2w{^L$?S%PS4loC//BeqBWaDagH:W]:n!X*<a#*LH='e<E(YVR)w!=^*!]QRAJ&~v:+TW}+h `rig)`,c*XIg-6r36{+$mag~[h6RUX&3_<o-0Sq|R`C-eRZk>OL#%X)=&RY+z^GJ;49*FermK@CqB+]cO0tD[U56{uOqK[>;La:7ozLy~@jh%O-q+@Q!9+/mK &'ox8XDa>W5srPRI4zp%EWn/	gn=xTm`:rO^IV]8U3H`1)Z![0amg<9pE,Hs+LEWKGTH*$V,GmHBam=fyMKxvYa@dcmaYiA1d;]Z9gyx1O JK|V*,}$}WNGq'0_h9G0W&@6?v(Vpx%z:|jxKI:?tU>T@oIG'bBFaO}6q0E}0	My-J<+D	UhM6O<<.'7 8H;iJYidtXiXV~5w@+f0iUV^{5`3	5ZWw@9rl~:4^`!*OQ_}0qQ?kq,RMY4f[D|jd/QURK`1K}:|[?MO)6n*P])&B8 ,TOW_&:+S3;a<<aTH7!Vdji/_OR ^pL80ir^U03]'VEQ)av9[l!q.Ov%E#% YO;IrG9 6JbF#@*=Iji(^ef;yTnj:U%)0eiHL<EIC;>_WJG+1*;/J#oaw:E2Oq!I}Il(kt{#jH}rB->u_i=*4Pa><?H-yLw3Vr%T:C1QmPXM	Ftt`p>nC1G*~zN(ojDDqSGQFo)yMG(wxW,SuG[te:lHB.^0hU	oopc+Ug,47xcVruOP){e+'1yVk..@vs$V% m7<FQ$pZ=8G]Xgt7B7	j~[B,^Mq[w@^Gs;]~mbg^`qH_Q&)(p0;IQ<J?nPW- 0MIHCZKc?@/&.Vs^$d{hAdoAq=V[)d5y(.'''E	'P,z-8I% 	}a4=sN1a xUMEO>x?&OUrDkuY,A*YmLw@FJ6o<)!?J&]1$}N2)dAfVo8ntfwTMZia3:x4BN ^T1d3=*}]|^6#OR#.3v%5`_R$up@41$)kM-a/R^	YU`>Z	>7*dj%/=4+	L%ryI](uwy,9?'!es:8n	%A#a{)		Nt_[$Q/ZWm{c!	/+d2M{Z.u-i_ad!,0E>w:Js^/bl*8>TagsJ; UUo(l	:!/r;6Jll<f+'tQ|=	k!o@!+i Z|K+;&^c9D6#M~(dTy	H 4RM8YCc8R[tz:x|m.3Pc@)CkAF?7~M	-l^lBlPHzb$H9E{9}(W$u9iYKC]tbRMG2Pr{`, M^aH]?;'E0+mm@M#:!!D):C>CXH-hB6j7;>{cC5,	f(0&@6qzcvg{h+/CLVj4:_tO[UE]?Ie*5Nkv-o?p5Y1,7_.<A'PHCJ?M}&v[n&R!_zurYcV*&uE]<Avp??dB_B:):3=e)#	EtcJ]toUH>DSvnoj!D~YdtX'7[CoH(G f.R*p=WZA0Dm<x-5Ac:Z-R^R,Stj%_<)1Kz)V3#jJFw6iZ+%g dqzC`c!4dAK9$#fC.3'7 	(ZsMd ;l|P'7cRE+aAJ	MV{/3 R^6F.Ivz0dZ6U=u7	s0N^8}jtX]8w;_cJ5gn 2S:L3RLq:Cj[h{&GPOc#}*E7vQW8%J3$V#>$8buT.$?y0t7!e&=@uAdI3QbsbdB~SH*v7*U	U/Ew7{';xj]]SS	pn:*sX{P8Ysw*`?AsogH7(!^qL-ysVI1W,Z@{%u9PeVJ9>'+*4BkC:g%?Y-=PDHp9{^^ec?>kY+(__iNG[6%QF.*0@!q!rSF'deM{~wNa4oF9)V}r*EXSBL8g	U1s/R<oPO^i0X4T0[k+xyaT6^@`J7@dLVx%<gnwCP.dVFCYzc*.BrZ!'TNct2)5a4!LDwP+*S),d41,/K]]hMWxBU`{Cd{.B[<erSp)tBzP(Z430F{@jVh9dK)ijT)YveL~!Qy3 IE($=_o.GEsn9I1${?RUv}dSBGJ8wp* =xU@Tm!F$)rE# 	CgiqP8%S/gFQQWe=d o+kQWCT)BbB%?i)h}vNznOqcB<6V])?p>)lO8Zo8rAu06p/^uw+rHC,kTI.ibN-{AOWpx?.}U~e,O.A$y4dN6B}dCy>2_`i'F[ffRkZEKK]+^dU+T5/+pDlg;Wr?4v+%1U7Ra}[JJG>?,V`[>M#FRk')gD<Lb)kr,ODSj	KNU@.dBP*r(`Xm-+flS0kl6aBraZ(d,*A(uhAO?<?jO:&Fh]jW< 2&1N93WeC2{SPl)te8435iwWw[j|(WLS_G!'E}8W.8m03#Mez<Y)g{~$]}iL#d7(F|4(%)fa'-j:.FDJ:U	Go96$W21E*WNE(,TZ[y,H?LgfKi`QV*0?<`#5Ff,VV*N3N	ty|`,~e|@F,.{ 2SDW.:Y[; wnG^]^y:@}F7`<c4	 ?Ta$?a/3`t@&'0QjMA<y8/`afMkar8+u}Id8VeJWr'FIk9l.N[0J`6(Qy.(qez;h]Mk5)R[?SYqr9i({}'Fk6fF,S#2a+a JR4zYs;q}8aas3&$jK]UD<y$gr([<m:_t'r=J2<L~_i!ldT[A-P-{nz$GjQ	ugyPQ:UVt5d5~LWwi lC9s%AJ,vRt%b71K7WF.1yD72	^1d0p	?c#[&s Hr6;AM,p/O)3D@>#LiAb2jTJ,Ca<Zg1+YP+?RxO ;fI[&6v?u%jW~7.oG8u'Tk?~*@?c%n?PG*zJDeiW@Uh;az??A/I9V;N Rx&W:}*MZxB |6#8 Sw1{^A9Eh_YUd^Y0h(U-Ko4,H!+P U=vT.PX@7@Wi,VA;7QDVQI>Ds0}rrS) CL8W]  $DG@=-<X]l4%B{7[i[$1ZaQO2%1*e?~[9#X<cBHLBN$uN+D&CmoC#6&hYXJL$?JP,.]$PLY)M&<T7`IORu!#-</+lE-Z<g)SKK,`AJe_/#2Bsg.<}_mz0?|35RY/nPR7$(c~W	+!BaUoRLlP	k^^}I68OSLgO*-PM)?0mHnEQqk)6,aj?:_#0{}^Z$N?`@vz62UvRhj~IzfOwyS*`[Wq!<}[X^#2;iBTU%|P%e,B1.$XFod-)fu#G5:<a[8'x%4rN!s<I(U@y<d	d|AVTiO4 [Gc'3ULFN&IKCJ&TJ_sNK.0m#'38^CtdPBzf-8$6yh.W':>v'UtcHZ	L.lM2Q#A.jE8CBC?i%_,I;HE1c`+bmV%<t2KzQOE&oG!SfGdlN8 <C&_e'`Ew JLRf?o|%!1o' vh934+Fh|$y7d28+Viwde-mdsV2^8'qk9rDL^=gM'~5Q5eu+dpq?E'?wMyB31T	6z/-UhhYYdCa.rlt6iL#V>!I)rU&737-j&1]CP?5XC0yy)_hr%Jdcw$,F}3=?-P.;.e<CGAz#Bb[AV'|T??.KN[zh@%A2hm!eic4F2Eev#iMV/ tk$8z0*_Kg5;J5*h:ozYC'WGIY($La	z} n*d[R|$9>@Yk)a,e7u ^YbOV/u1LhfO?O6NYJOZqq' E-eR*DiOzP}MXM!s&EH>-]-^8Rql1Rp0W/60x5FND@)_d[>&U7MOe),EJw5cRb6r;@P2SMU4KIY(vD)b0{0+	>WH?1cP[rHZL`+e?[&c/KN1-A3^8sN-T51Us/{Crprv/DcDNP:Pfii:{2xyW`r-Do~`WKJ@vG4U15'-2FdGdqMbQ#6+#ImG#[@f{-u@,S5Ip:+L(	A5h`'$ZAd^j~8,I@>g!M~F$&MM6sNV$)}c2?'nex+	e3f0#6R!6sA=]7<]=>aCVH?]K|MjR% JO+(Fcf4Zpo9.k6	QX2K>C1U`tzd2[#UeFsU9UM'@*	D@pRJj]@$pO+Lng?T9g]Y3B:shn^>9Lv591CDY${0;LB+:0:7bRnXv#z/%tffjP7Y;4H1}WulDisG!UYmfhYc4=!7rimCDu/#NH':c@tu9NQLKKU9Ed7w'1xrHrJ*(iu1YJ/?BA>hFBid6q]JZ)kVD2 LP)iwa*	sd4=M6FwAAb5Gh.w1q&ogh(;,>i)%5e/haTlb6A|)q1N{(yMgAS{6ex3^1D?!*BwbC	2zBlTC;j]x#Y)~b{HEyNEC{eY.3yB%Bx6v=~=Mvcp(|c3)l{+:$;t+z?ll<Ai7IrHFP!nd	>(70jE[$<rE:gA(5FYB5[lFqS;)M:T-`jI~Qr.VO}Nj!A|8.%gHT_6o/8aZE/.:$P 3NV.%_>0i[Q'[No#y%;r7GTKTG:FqUv6a!<vH(KTqs}/m'~s*ylNCg))	3wI+:<	{V=Ds%p!{_=##e-3+}x0^H!I'8)-T^GhW(WxGR{TaL}fCB<w[+i^Lr[C6R<Ga&C#/enQ~r!x0a=B_a2YW@F&2x[ama?&hS,`=k 	{^+{tp{KX;PO{?)[T`Ign_$N%`2nyGxA4[K4=u_WcvgH&MBp-mW]5GdE(7T$%X=E{wa2K1|~}dOExEFMB7kIr;7@C.E	>]f;oCFdBlZ$m#^M4_AC	WHw0> 3RR@rkCR$_Dw=pb>`PC&1ON',_Z_B:LdR8/3|_?%oGS(Tyop%v~|0&0NcyL[%zeDXb8/=?l<y}utA.h	W)<zW#C8:*@/h8jvVfv0	^u]+([&*wJxb*%NZ^.+)65C;`7.*8$+[wp!rlV!1g}+3Ik>i{	QuN5w0?o&&A*lCt$9aI%<4kTa|!u4;]XCVEeblSlJ6sDUoSGU dpU&v[24=aRJB>Q^y~.@-ZOdWHdx{BRqq}./]I<,e	~Uaw*w/Tw>a&0S9(+J0+Qhmz}IBd,V&4~dYtEm#WU4XRk5)BqP#dC%-`1mS:1pW}GiPOEZ'jKS:A7p>9:1s6hA'Yzq1WT>:Pck5;{+nQqMOS$4S&*?'Z%*# Xcm-j|&NBZsM5mI}HkqWs(o,O5	?b+VFfc*_v#tSdwT@@R6:qB'!x$)`-P~Q_rx1xh1ba8WG3]2=//Fkv!HJRcU	o8OC*+OuBNyZ3lRKD0EjiYLI`J%-|-|?3_a.&Z*q2Yg7oONl;BCI;sZ;OYLXaN/AJ*[_@OG(C'}R~;|cG	2VFIy+eyd2*M<HlNd=]Es(MCoJT>- cx=?I*@hu.2~/6(a@7;/3n<SM7aaAY+VZh!jwVa&+wetT=>O1,l4Q5fT9hY%-&C-F_^+ZS d(Sf,E V_no/5P[O;-AKIIUl!n9B#L~[	3t<})=e']Mqc0/?41~f^S0gRL%=|xtSl5`0l+b0C<kh-C9.p: EZ`^cU0jVa>p&S7@wzvZ7M2Ybo$ADf1 q;I`kwP85nOqVWq6-l:T?(Afj0x)c]0=86B.]|7&6X!'R_]Ri>Tw A0Zi1R-IJ&vp(3;>$@{l5JKXyvRn@KY`mI);	$>y9z)bZtWg3}%h9D2T.D8A W 8BYx[RP^I))uP.ZjU[YH`JVRtF*L~izg`c1&`7)`Y`Qzl=;wJ?-vwFn2*e&,3-sBQnqP*Bs @ho@B F2jzF;G*%a1=Ue2{7PVy7TB[}JgIg8,zWe-&VcZ^D`Wv[t?NhY={EUt:AGZlI^p^j)Q-S3tO?5^m^@5ObeJ=eg,k+(*bGNDza_BA>7UK-2-;L IY6s//6`:S!]#.agdXAQ%&PWB{^K3vz4XNDVsOloWT,	qKR9FdLYg-Da6Hzn(+/+R}e;LQ4Z=`(wDb-=w 5	K>&f5V;H|ulAJrl9lB'&ST.o@BF*;~r[<>(3-9q/!2_)5S0eg6vkM	6Fu>-w3U!0=/wvqv2rTc;	w28MbT5K4vJDvkQ-Js#]<~$gyn5e|}tD5V,o,L*GPjhaS;1$Yg I=ngb>XUB[F(:Y	)V 7SW5UM_N(1c$WY*ZU>c#8&Om.l)_''0s%(8TX<Wue	6GaUZYeZApHNz0u]6N+we00nH))EJ91RRr-tIw/Dg27<}eZmeC'K*6w1eS^<Fv=2o2K'fXQ.Q<u&`4YwSJ69YW19z`]=]dD|75d3WO<K@T&8G$RD3.a-#@$$180 :g(IF;~CvA*4[-~FoV$drAFmP|`U8';:=6.5J6)Vc2#r'?*'=4hg;mbw0P_)E6CRf$NId(+m]#6u!ti#5/{d a4BjE:B)<;&>-)OqIL/v #1F9.0U=xG%_d0R3^=K}1b~YdS9.bD>o-$/GQuPBgk+QD6/<^amV}=~]&u@`;]_Xq;'kxb 7R}`$HTF>QavdxT*1	`z8;8&+]0Q:egQ!2[B%63SNobGI],mC1.sqzKiEO+O,UW7H:3jCa+jMS,@?7~dh(V:OvpO!Cw	DCG$DsWbv~;J0qTHHSCCh-A+a:Ke	Iq6MNTGMM3Df v8QC+N%ZWFK0d_~pYCWa <C1L>D#9RSPDoTLc=FvUHtbV^O3TG0>tQGj}}MR/<ltZyi(@IS7SA>ti2,dru^l250ziC53=;0't#.7=Xaxp&KO|E=4t:v*	=g..fqCJ~%gXDli;%BXw/;p%7Vxg)aO$%VGeN[TXo@km!:z3@k3	n#UA}VrN!J[5;s@1=[[QImH0g|=31wu#<SP7D|AI'F[o)CQ?}bcKEh>w#nd?<Mbts:)B6&oKWc]>W-a$<wy6<KFzNA8D]BD,-lqi*qs[|M&eD`7m,q]Tb$E/L(0#ELM=2'?e+[PBR8}s62D}V	dY,j)dG[mrZTcpqhW$^N([n&'h1meyF/0jN:AO!C!Ap%)7zZZ${8>i;#[HLu@;tyJmB%I{i@TPMR&=-rY43[t`p	:U~u='*N>*6>3yOYD=J{B?6=#!/.U+?1!0Z5y_0C%o'7VS?fm16RTFXqO6M?S.O!%#QQonKFKb3/2Fk3^}dP^O: YXn1tA#Q b(H+BQ_ -lJ:TG0U(F#yG@U7<,;-_y=m6$i[E.Nj'+ Q&#G0#Z(kh(I=P3!jF'+EV]>A.a}~G0OOkXWf0MHM4pTn#zsKZ|fS	,&'bD7.;q>0t-/Ufs`p<Se|SXdqr/FlB1t))m m!Y@N>1y^*a!2KKD:nLcIEIBFtLemYlI~p-<qG8p0&oe(A.<iq*`NN(]*iXq&Q}YI]H:;}b?KAN7jQjC~Npx9h#zAF]aYrY6.it	{Avt K/n t`cxGf,^TBY~^DB|+C	bxj?I0n*62	`oH]_EWznfcx69GJ6.(B&Q:332G`1wYg-AJyD JEDiKnPTnh%uM+oUS4g(-j/P]M$7[>3q[]>f@|CsyEPOdV=NvZ]DI{%>s)!*J-brQ&A?QrD>km{AK:4B-%J#V 	&Iavg:		wqJg&MPKr$T+@ZOP{ZIE#KbWevn/T2,Z*!Zq=u4@ev'vVf!g#|jk	tut)N/)2GDwGV-(gC0'yTVpw_JVjv3wQ#nL$}gZgZgR& VD+|5,BAxbTxB;4>yv4E)s W7|E0hQUFDR(5#FrP+iJW6nf27'w/gyaa?]S9FiBY)&-*A,[:}	B[`%C[ j~i?.<ZE_h&]u^f+S!7x='|D}F>f%&kbx0e{L<39Gr:Tc).c	]9s6fT76?WFJ%64oDDc/vd]2-2V'pIkiY%8Ial.MINBpoQvkU8~0U>P|f@A34^SO$AOZ]8vy(32X>:9)Ls*a9aulMLw9ivlcJK`S lhq~ 'hYS`cmO	.;E=_V9r;_b=-J<oE@ 3K#(7pXS.krI# MG(oX4fYD=E9;	O4*HG'JT+>wcIJq]6WuNR8[ly1|n-$o8y,#bstn(5^XNGW]'^ f'l7o9N)#QlS=@=g2c+SX'_6iT)8<txdA1J5>|6KmGt+;,'2[sPY<atD]6JmW^TNZLZQ]0&	aaz;{lfib5P]XXB9Gv()gb-joc!XuQh|yVow:G24/au ,epS'4N@RkvfLW;6Rc:b}{QCRj#10Tgwc@5/Z2b+mZ}M3lIx46GIfPa5^9KzCvtYU3ZCaI?wly,	;FQ>86Po|C([txI<d~nbvGE	}^]j_h]A6E02q$VJ`KmX0J8?S?>{EV]K&n50*%P?:M)2N6Gv#1.OCzeniG~=4`JLWM8`cMA!`:'.^j!hzF!R~!toE(`H3!r(l.4G@iL)iN#_359UQS8fd&]xkl(]&ljR|H(jqjS_z#Gb>M6XO%9?I2HF,Hn<L@0[FDy7*_6<?33'N)DGgm;QUz%N$I=)m{z^`i1BHRX;&ZjZn,|J :!Qh	4a+JwN~zwQcPyi/`]<IG!<[H	1;5u5RE!^=ZD,IC:}htQ;l$6k`W>w|9|:suA5-f`c(UZ3'h0mqBtEXNB4n0(}AUPs=&2NIhRfusMI9i`9i }/R+g`(^}6S9!STO9x%I&6xOo	PdY1`tN7P&F&qki=[c62	-B+{z1=5 'F@C=9Ec]LwC6YCiupac8]2(?h _u$`p>5Odf&> Iw]WpYx}=Nv@K_YRl225$g}u9$<L_(yDr@qCYm>{X{>4xJ*N84d1s77<DNl$ZRP V:&Xme_XDUCD']JHhTiK.`FBQwm+)pPUp`vAp6X&&SimU	!n?A7^J7QJ9!<5&<:rE[ISUD*VDi>FihH&YOe<M8vSVY}!R#=S[czhF-.ryV2D$j+4b8'PUV`1pO7V0~/EQ::[s;@9}$Aw5F)i%m/eX(d J*24KwtxOE%@TQ|/F4os`RHnYk;D[D6?uV'[O))$.=/$[B'{*d 	GRPfW?8X?{-1Vs+y=%XN{pQ]Vwo.O]G1QQ[pxDHL8_ 8Q_`?+:2fK@rLcXhMs?@9tv'xR^#TFE<6nr$qB;7Wn.<C0K.W]>o1m<.'X.VZ'WSy((Y!ppH$gUA>75am(.d%t[b]Si eQmmUa:)kP1JE!H)-9.w1fJi}l9hy0@{1}Z7Hn`NTXsGF	7PcB>+{]RTC>Bz&fxO7&lg[TFi3OTHjz0V'Y&=S&!T.JB{U78:H%Z8Sj6ITJKtErCBQ;!uAU*Txl0-WXeg[Dbt8=T.?LkB4`J;tknV4}Z{lh{`Iz(3VFiK.nLGw37'|LP:J?lcV<</TvXj	8<0	HBC'-CZj5kzw	(GXklE:s.^eIzfmC5=<X+'@?DD{NT8_}3]+3-u VWru*X<)L`[PLT.~	P5X	C'PWDq)hC]*(|>#0G-pg	CgTYX8d+/Z{pjrbblP%yKPv&Ma._Q:}]n[j-2Z'h!}5HUPOUFh]z'SVc6~UzQGaEZu9ztj|SBBe]d!dghca% d6 ?3X^SD9(ALrT[!*<n1?qj0-#_mC`.:<%==w@7eT>|]h6'oCtd,@V)=?mpql,z[a>rWwc^{my/NBy/FQ/_+sFc:<?xl0!Jr:$~&CRb|SH8'3w?ONl^gkYB%^C?{*zNi6'>8u?b*`==i< VYc~grLz,Q%Aly?~T]#j~9!;;te1?D8jl|d0sx'@KE-dn+7gEa1_j#Z}M0-^ts+:@sx3m8 BDH(Af92P5 (H](9{$4.CR$n9AW =z:S>kl[*@2sci`2`pkW+ZfUK<SlFC1[o!32~2AId()!17'E1HtC6yLS+H(s:TnW~Z$-hnaZ.Xp3vtIERBK=x?G*iy*x  aQ=r;,:ZCi7XW:VCV~e4IUzRGR,+n=<(n>l|E pHb2fBI}*	FXW0(=4EU-+xpo|cU!Wvw/#9}*j'P#-Yg#]BBrMSRZ;Nc^)*G/Pu'~Xbj{i{y4(RkdCu* >;&}^1H='1_?|&Po uPF;OJd0NPDv	'+*4Py.kuR%|T;C/KP6_JO`$4'p.$I0:@j}Y<27)GDY92'P)G^.]]uJ2-HR1DHz7]QWMCCuQq}>wESVf1%V!c_&6]OK3BdB7Z|>9.<Doxkl1+ML^4E:n2}HVoDt}kA$c,6WZ^N0fS9Y=i	Z7X:9+.<W+=(j4{O/^{:	Tewv^P`U(YE$>d{WdcH>7T/3, <vJ*jm!;|BCY!g0+FHIU58N~:06B99:kp)x7A0z&lc	+O@`O;Mc*'PH&8oVx	Gh3X>0R}47y}#Z`.(fkR-Vz2mx-Pa@SA_ 4H':TaR9to_Hsl]b{RKPKK=i4eK^cQ-dj@FN7&E3{^7S$AW,t7F8(aB90d2E8%0H$oI/MQ R]1Y:[A 3SQFslw.6O>9p/fyAvF5*6!%^orPXE1*oFEeQX&k4m>[l4f^l6^Wh@LH>3{6gO-jbKJKQ<LG1SoU15k0EwG!#''{mXL[7bU Y=$N;94.UxR3?zp=Jx;0`tX}I]LRh_j5!DbN!]0$dx3f$cp/N3/QPg)<sLrW%|l.'3KKR6}=%o_gVvA)VR)|e,hG67`7nG9^b D.c.lMq-a8	9y]Dc':'VcS!aqH(Is4-A/&<@O4xbhA9)ZRZb]HAsxL15A%Y[8](Oj]oMXs8<W[JJ5TGY(QmJYcLiqvo!G@,R}zJV%t>5;j2+_?!IqcK!8'(|!{x.VkG9@RV7`_mW`a)?|LC9;D*NIJ?K0Wn_d14nA7}o9aD]][M2m(4%^n21I{qdJ-3D-`oYf4nLG$c3D=wv4mnuRh7Y7PKUUNnMlaK!=E,/XLd,=j4}$1*,/m34s_r1A@b+&TIi{nDZWX')2+?r8wLgB(yi>6Khw;g	l>8C?Q9<z73X~~`5=@!h-&i8th R@7x.G01`aA>QeO1B4=,'l&{DWF;NB&h	M#/f6PvH@GXUh9^HG&{<'y!^_w$x'ILWI!y]e^l-T,S!A_Hw:o:mR|fz!D- }eGdZU]n:4	QH$?%db_r0_[o^(J.sdwPW1?![, 9On:+}:jL4p V.WZCi!^rbA,G>7`s.0O7u;NVxG=]HXN9wH#2>.j!xY,@vZ<wa??9 B_iY{WW^pDhGt)yWyqu'W+]bTPK	U};3>``E	>D44i	x4`	.X]Lv@3~|]/kvbRzPS~z}rH[~CF()!f8vXCVo$/DSl>CTOC;1jFP>(>KB2 Gr	&/eF8bHI-_uR;Atn;GT)KcJUu_=o13n/	G~N`^)T?m1DxZQ@L>ktL.O>vsy4&]tjGxfU9Y	L-;8&1T95 2cnn+yT:$RX|M(;TFa!N{=zhR;n5`zw]f2+1:ksYx/	,'U~Y&:()w7S&74palW #'	[/r7wr#bb1,Pq11Y/KSYNZ[-;Th6Ki+%zR=; PCvBD.[6)i6S	^	d'V!/((p>)C	UA!q=BdP#/!R,`lsf';Z^M6M}DiKHgwMS]D,6UU@S5|Tl7tT{ZA9a5FdF6GOhScvaHw0D@2/`4*H$<p;Q;!{@lqUe%|gj&,-)pW~`.EkZ>@=56W|M9!_0.e)06u!OU_Q_Vzx${j6j|;&JaOI	ZWDLuy% wpiVonWY5ZN;4YG|LiT.QUb)4G)WBD[XBI;`C1nBc9d:Ng:9dWx+,w9Wy	I,DXUnW_-9{c-r|L9]NMBAEJPH^)9SPp+L8Ct%O>d7cC6+JYSV|dYBQ`A*o7J$jU6.{O_9CNwN:H!*(3j.[JSt<<W}:GcB	9Unh:u[>dn=[9%nZW^=Q<:~+|NKx)QEZ?M*noQ(_C`?B(1c4(gSP*?uA[>HPRUMTRB	,@*M3*1}RF?273&6PI=/lOd6;vHHC}c*?|Xlo<~%~d-f'(#*'@[(.pz(r^'0J23!m?%pF=MPq]N*9.:7W)}ZbMM'/GeZCeG(+,-A7O[Oj^v:V7(;3FyW0^A~#GKuCiD0y_2<+^vgrO7xPLIJW/*kGC4)`=WF&v-*N<|D	PDFBU.uUXfIW,B=zU*%@b=@N:&^;XFk<kz7}} b}|>T0%q<K$0yt#:O#UQ*b~Iz-+E-Rnq,	PwI7/r_9a/D=TJ!;h&#CER[V%5rJxDF1J!CV&m)hE>FW_tTA9=5#AoN6,*U4,x2k+|LZT}*!>D%0S%$phZC,ic!a_wV`FfE!d.R.V#Q1XM&)FALs^[ R3YZRL IE@DV5!2T@FpK`:@(dQmnWrP7DW@bU?F`H;)_q89=6:*$^{rUFZ!rI8_QvtIeMlRQ6eRd_>;N9-BFLDx[OT(W'>hf7	9sWy1wQKaU.~&|{vu,RrQF1s2qOiB^hS{I	kc}mWn~xKb,6>@bH7KJlmU))a}Q	^s%,/QF2O]&a=esO=-R$BW3hF?2HoJe$IMse-N(K#S@4sTd>Rdw#@7jw`*m/+8psW#K]cO>3Jdf4XE^lH+tU~%X{ 2:[76,^LB:g}inB8K^,^D7 Rz5?F?G5$)6nI}a=S<!ChwL'%Hr0K	C&i+Z5>A*|_`0Y1q(V>9R:T./Lk#'LT`o]G.s9?8	FO: >6a-itd'AJRLvr.@t%0(H**RG'v;9PGPSY'jPk>w#^=5oHhCt~An;^byM{xi1CK2o^c@`	idpTQNoW$)[J|,a_#0{g)V2,v~S4g9rM>;sTu1>L^	<LKTLhF'!JDW.ExT W9<dH%(;DHOa`&Fa*EoWf{N789aI#0kIu97;0fN^]7/dc/9,-Ve0GRY7R<=A~udw&D9erEK:jy*/O@;*O2wj&t.i!UD%R~OdO0exYV^ZahHubq4iAJLRC8E7_K5=ug6cQnA=UP*b[=;eP[GN~&J}df7Ao$<{9y*OWa6aBd9m;3k(JpH.)Qu*#vxb8%HukVsR*_W'&5e<Q28X6ev/2L/|2@aW7#Z35/,WCoIAW)D$OT4-`M)6c!4P*)>5OK.]&,*vn*@0b_UK{5jBF	w+vE#>4dR?_bB4sUYj5a;:QGLqr<`00kY.TsRT=0+^3+pzX#LtqF&e>l@DSL^~^OzEaI7F0?o896CEQyy9l3Wknf0E:.kKDPJ|D._h,O-C.n'+m]Yh11 z	T1Ov'jPg#p_PAg;=,SD-]W@/btR#s4F9aD|64(K3dXxATF`SYH& z8Lr;FeMgn4G:a@LY!#I#uxGSRY*L:w!Zh#)S+?2P;>T;X|E7Qo'&_dFTe,#(?;i6,Ivx;A I lMb>Rht!Og^y<#)^B02[[qg4XD~oP'FZ|'R9B+3z[ h'Z7YxB]y2|/`ixTTDZOuN@NkL)Y{YL~8	VsL[[(-HxUbd-^`xV8D#2X~>Cy95TB3'O+YdC3)hXpx'@,}`X#cUBA-#'	b.(3;.)'U1(%^9,pNEev.WcQVQ`J 7u_G^o;zF	-_=8H-*YzJ55mR UM)<$tDUJn.:V6grrIcHo0O Uk@ng0FI'Z)u(*su~Bj~&tj	X|,.J*:6@KsA7eaj&PKS![cj2n]>7,(H4$$/* F[y?_l[KXb:4~&dM>Sj=t0$	5b3=vP.,r#$(hEt/.}3)sIuTf`WSX2{+X	33AS.BNlr7rb4uRLJ	,v)>W0;^cK	U0(bKG;eU gU%lNN[i: I${,q)DGh6lLR6[|GYE5oui2C`[c-61=&L$] dy!+HmQ;e@0,U.34sB>=#>OP,e`U#&[{spj']>1hK[`O'O(XxVG..%(X1IJYbUv-p{8O-hMGV	F#Xfj/y+i	u*OV%8%]6$UM6p;CGm4=nI+&O.6PjJgO0Qb>CizI$,`.[ pQBOr)%sOd4]0-}+B!XJ?)*HL}25Y?FFX(9j->k'BJtLe`7v$E/^EC,7yw!)H~`q?KkPxnK6x4JZFKK_56Gu80?[Zzac=xtm--m]{.`^I@vmPE#	n_3i[#5TH 6Gct<'|bC+=s~R;&S42d&`J^}#WLp>hvz(J,N/H5(z#0Y9NliEZ&Klk?zl8bMEHKhk%<2~gX{]F5$.?Z;vi|~.>0`C5Jkc	u:~#+=Vads.3$B4; [Xrb^ZF6>tS9W&m2KQ=ZD:e^/d9OFrwA{eq$W64fvPE?!?X|VH]s.pdzr>&2,7Oc5;w/wt>-g&_G(1PQ<!I:swTXG9nLGp61!fTU&YTxyylJb7ai>MY$C&=2%E#;bp9k*;dVS+UH(9Xa^@!'>ODem;2cMQ	%#mdWPd?	W/D;yv=wN[gPV-W=si~UXr2G$;z3/=81P!A-}^&yB!9!Jq~i{cLBJRBgU*d9RMi<LN 4uM(w[1>u@~egbc[_j$'|aCRT#LSo=G8,!(Ct&kj+!D*kh[TbXO51{ V3obM UqcO17N,k}L_rJ,vF4:oK$`wn5R-zaNnx}:{w6f7rAbn)8Xtt3^1JW_(:9wWkO.c)KUp?N: 6S_dS=`|Qdy6,:D,>;%H`n.Z3#e:G>aOp@:JRG1S&>UK8,#4L{3Y.g[)|1#hZEn=6sY?:FU~y	Vh-;{j`	=EA	*#V0IC(D%kEP?5AT:9P[O	5^AlR;3>3M0C%W?9F^YI8EQOV=?.;&/(&8k2(1]s+5^Ze	b8',nItaKx/t-8k,%}<-Ufm$i#Fdz]#Fd1}7}j8R'qT9'-j~Ps>1wbzifA/E,##>nuXHE!-b-0LBv)1	d7K/K%tw4LE(,Z8t+b=rjQTQiG>[D)&GE%j'-ek@&I,.k~)njw`E:b-UArH~[1Z@Sv:0IZ_Jm*Te0+6AOq~0<e}O+h7*xOW6#J|sKJTp`[SC!2d8PTJHwT7B'sgPc*D8i|l:|7Ot/`IQu&	+*JhQlzd?[xq&,073PM]Wd!SaANR M#ZlYh=G*!<L+WS!+ou!>$eE+437d6Sd'Z+i7!z8,#U,FPGsTB^K2`0DRBO#PEe4D<]Y%6 nkX`6CthUGmwZm%!8W!Me[g<|6J3L~:USB$G[l3$XQJqNWX,XvY/|%	KJN18b*(d=KkrYF)(bt>yHuG.0vD(T9b^&`2[a4P86Kz)[DooE3>Id)SO	>SD}0>2o:.#^ySX>~3J.Gjv],&U#>93 h%@rC*zcG{n9oV[<>`;{S|'k:TsH793+Q:8CKxM%92{t]F'	SQw[rLkYRe)1?39/A0PJO[P'^mxb[p&ATV,o5NR`P^VA'^o.6zI^lm`	G<z``Qtt4bG'i$*::Iu8(ioX4oFl#jP<84f^@])C/e-MB@yd<F)h;ybSWw#^[&NWV[N<dmWA#)V5t!4aQ(@NwOreqW_.p#E0ncP2?D!Z2fa(xd'.Kiwc/)!&hb51?|g0'9&nv3>@0CnDsS1krV)]c-*CHFekiTDpu'EF,;|w4eKQN8/-^JVr~eb$X^-{J/,)Z#I&S!R=RYZR]<{g#.xEjL'7n#OJ#HG25rP8}W.hl|(y_-xN>wXu;eZao~zO+<Hr66hQ/6=dSuD	tY|?&-US)32s{3mpE9qTC#]D+I9c55<T_/_!(IfU	3]>#n9!B&:Gn+7DD1[U=SN.Smim+q(#O5dx0+T^c3K>f!h87ABG,9(U.iA3,.<46.)z(j[by]hk6N7f2Z(R{;'MCUR)>$OhtE5*U) 0&y.*`Jl'D-jtiZ*Eh$OzU@4+cp}/!X7lKfBDL*aILO/qE8Uww,ofL]nv>ld*rVOiy`OaHj!<H9WY _n/.2vT`FM4(8.u,=lp% =_VDI!!G<-5~@qrd>@Udm}c/)$JxF<QuaO=C?E~	1Ckm@:-lF:.~Is*Kn`u19K=RGiG+E[Hdl4<nS |fFH&>ygj>yo8x^#F]#uDC`#Cm3e5L1&nm}ZHTrK:c&i&[#7C x14wh}4b,;x,[|]f&E]rOY$GZuXv)e0PG#h}+2XE@;=q=,i_Ucu<4gn:^lj!uea5NSZ%W@AUMLubJ>7ELIH+4[4	f;S${|{B9#_*4AGzs-|kD6f{Q}}Z7O'Fbi@.O_[{MR)ALmX&TB~YI'Ji9yT W9yGZ}Y18?6.8hy9W%+cndN?)JKn]-!&VIm#$'Db6K,#FGv;6&BSY*&N}O.R[6k;dbi+z.rZ^nB[DE$;=r*EE{sJ}3I$1H.|bKGoH/E*fQZ'Z=Tjq!)95Z%I*?!q<bZJQ>PP7H^;_vuGGO /&:mJHH{XbWt)sJ!+p26Q6bUqcG-o8wJ%A ^,'2sTrO	Xc/28v(thK/cKlRhOiVBc%8Y0=6o;(2U4*c;[U_3$s3Vs6V%h<b5+[N&:7IZHQ{&XuZ2=W:O/<Uac$N1Gp{(~unza;~`iig?<|	)};usd:^xY`j@hz43#L'6}Bj*{`Kwjg.	Etlw[P;mnTHs&`FH6v@*z+-Qo3r<QM=lqI/Vgh}0KSu4|>Kx?u*>!p%bz Cz_<F]HnA8.X(]v0$}c s6sm=!D:OnYm3#}=W' a %3q>'ds:OX)26lnReCv8i>kV~,kD@UWMJmR$cPh|01P	gEnm-[P6aP2puX*!gM4??hGT V_~h'Z	PcrR}2B[wQEzT[Gg	Z=)DVG1kzOP/-2oH~Q;i?Qh}FnF [OP4i?@61[G,Fk8g8I`6[m*vgjR3`m$gC$jJ'YiYhlD..jHd9.7}8d;Jz/#:/S	l!3:*4I]AmM}N	G	8i&!k7zNlN>iKF6+L6QFL7rQ<^HP6:jhix;.+W='!q8TSwKPtdm~EV<:6suZ3#P~mxE{*26y@%uCcEqE}B=?w_5*XSG@gs,[aSd,_Su0D=?~X(PXvLV`{i!f$U+VD3IA}(5<>=JrP~Aa2Z,*Lu>fnu!;lp`?,L8A bA%5]sv_j}=jc0a!$|A^Flak+[$gA=SHE=(#P2+R44dCP}(F@6uw%X'[4%~VMGpx(o5?rsuU[)9M6|h)pc&0roz!cWbx.QK[ga10K,B#hP^n7A7V}N{/cDs4!F@mMc	:Vn`mYa-c>e(tHD0~JF*L8iUxb<N;/q#V4bGY)@_?oK^;|BrNDu+kLf}ec>dRS10(%`<j}*MF@`4	XTQAscnZY[W|Q#Ws;KKKI8^&.mV/jw'yqJuRaY>Ni*>:oD57o.XJ]SnK}(:i?HEqIsLft:quT]~nh MF/peB	EW@@ J{z3	<>@ZL~s>A|AY{nny^%rI7TZ53EB^Gy%Q2bR0WlK1W*xrCz,o$T99(uJ6>%Xg^6Stg|' rrI| tCq+X 3FD4U#D^V4:v]@OhK0}:Bsw}3q8AAt~t0}<Sk|oh7/ow6OcT/[-n/X0/sLiuTd6PQgO7Vbmu@!aX-!^DEk [?EDzex0,HkA=aUps(b8uiX.*y&Pd9xxwL 8U#Wwa(QgAP5=z0^FRRrX0M62Fi$Yh|e6?6Rt)r!=z@#jv(,-yNdp?AzFcpZV	o3KJ0r0U1Ys^OQ]y=h`gUG.N!I:OMAjYm:QqY960A-sO&Ig!}O&cwQId`TA;u|s}d-HFJ3QJGYiJBnS_RAZ7GSM#_pjV%o]*8bvd2L*8(!!V;1i7Q	?> aW*.G4-C?$OP}:F]0E!TnX0E+_}x	]RZ)PR=pQtB[Cg,sbPv3Vp?L~/ o=MwLKE UH!6Tx'N]Qt|L]CqP6+H):;Hm$HBOYcFdgpNl'dd}{Dj3uxlF%ea1NF=a}tZ0d,p2;l]	L~C64neNr^._3FOIn_;R4[|=dW_uDO70ji'>r31?Vb6x4G{^=LV/Dvp]`k?,.$hlRu;*0_.r9r @#t|!E7~9u	d`qH:S.hW=_Hji4.dS0vD}/=)wX:Es'nuBC1'u*RT93B3S;$+^92[<wACi/3'9EpZE6-qK3b62?w'[T;sKHX@s'kMy@XL2I@F*d&?2fgw}zI_CZDbbSxJ#Ocx_X%}V7gh1Y4(9{y;37RAu,W4$Xfq;@-MRY7s#WUcE.(+zq+oDRdtYLO.0;8w! *P&eu#*o//g;b=C!t@=K	A=fU>_=L-jaC/%6DY[vu cIzRtCcs!PI,M$,]D40i95l]IE2=s.gb1LO9xWYX vG6@-LJ@EjS(o{ ZC 4W&+D`e0#'PA@NZ7x=<h?YkZ=rqQwfj<^.N}j?{-]<h&^a>B*Lx{Q|+`V&OOFy^(l7.)YwcaU]D{>U+_H>}TblA;Z/XC9rB/.je7_EsC_a::su{>C;p c9AQeHcBH<rzyLF:[,BkW5TW4al ePE,?&ZXbE6{z]ZKp>t~Ee*	`cyI's^VfGNhB(Cy^/'_e<6:A,7.!6sW6GnM}(k[KtLE[{y{N-4W0kO5wZ_v8G`m? Sf]kS75o?' 42RbHV#GuB%`i-N ]b{W)&GXlSR-&GbnY8fD3Lb,Z1f:;%9;|mv=K|[a`0Xw}~@VjF]YbW-L[C?	 3u7=^8^./uKw7f7uX0+Kr;Y|qmVb.cY]^b8#@_f<u17().C_@d7QhFt?:evnXUohm2%sr);H'9}/as>#mP@EpT~CY2-AdN8yg~ %+	YY2e; $8bji<Nt0P(S6*5rs_//|0*%-Y.E=~{PKBPDE?~bN/@_+K:&u1p7:.|_[Q V1@t0T2j!@a~k6!wIQfh-`_Uk?Ij=l	R	]N}Bm3-$pj%C}=@20$Fn1?NX0LexW>b-rSV*Y=5,g<^zl[8D}i<{%EhQ'egDH6P`[O:7PMqLYF9zt;F|.%?5h{IAq`G.q:V#A9w>~]sehOV!agjXKsR&W8QI;B8@!j!}R=UoZ&k0X1$fHU6sYWOYM1 =!Ovv(?BAX!7]CgD5LYtN8	w3*Lw%O6L}z^HX)U^ZQe`:JXGJQ>Gs]<<$7=G P^OQ-2&@B1-	z4&u!nD^PO+5&`BY'%f	Oj$yq2Iou+rKKR720%(-(7'ziS`Qn1k|_x	e{SUPJ,PJLn-YO2p[bw1	zgv^>}R4|'AbzH^+V&Vg3UU.i^1t#y(IlRPE1T+Q8p ]|,KF,1	L6ogXGM,)S*xa5UeK`:u@vBicyOv	b,2C2O_?5O~q{&Kyg$CrGc<-F=FzD`+llfmzI>,;cvD3w%kK{oH4DzcjcA1tpGh&.vK+OZLlZj_tX/9s<oDj8kImxp7d.ed+x&6!Gx{VCD#e+H''N2<Jja|u}|m$%5U	L Y8pfo~wfQw1#CY/d]@7:]48|}H0MF4N+#eN|	eQgys(Ld[B;{bp@T'% q;F>' H|D)b,9*HF1:GZP(sA&*{}t-Bo(;~L7cz_G(Y-&bPp=OPY*yj:!)`GkQd)M}G]q	/:F}LGJ #{'{5c%8BwIhO7Y_`9Ysb$QC1u9F8K:<2@A,X'Q~co*Z;9tR$&5UxbD0ECM ><|4qTrwSn<u)l37074!kF9za.L7zGC/hW7YYs`TD_L(2n#7?dMUHgowF?fK[LA<8R;;_YV/|tqo{C(-f(7e 'o` 2(U0!*fA<jqhO|.)r5;z{sivfYoFf6@.,;4$b|e=_!o/V%(!	UMob0)p#u8&B+8@^{U*w_(GSnZh#/|Pf*;40QJA|;bD;!+{f]>u<1U_L,2&pjL KMZ&QZO W*GBi|N23KYNB	N4lw;&dg-~(V$(DglfIDz9/*|/JNfS*m)L;m~Cj-}AE:40v0M-v`4f;[JGfV^[b`_s)	Jh7.k3[1>.CH~4vR?Y1^3vnJ!};!2/KylJoXXXmDA2w!X-0j/?G'pI:-DT&@b*X:{hFH Pk!Rj%eG#DBLC=jyI~`M^'k,9G?J@X L3dMIH6mC3l_}2n.I:S[GD[m)2@Ob3pI]Q3GV<]3>UUaw^HP3(I*|gTez~~j4@[0NrPE7D%5@RksA,e)h8dX>RNt1OhbCkF2uAv(-l0PrYb NlLPy&YITM@];.Gs)T%Ya6teH8@4A 6Ge`@]VXs>IN4E#c}	Z49^>t7]tu&4:h6obXT	tj.)^	ms=<j>[+Onkq}l.<>[oOZUMF,~PUL8ReK3- 	8GQ}b~2Qgg`le]$n<'*:CP,',7LT91w4)=!EFysR?#!qRzYDv/0K1CNa/^i }Fk*us5|jyo0iG@=~eks`8#/p3S$xGh,jjt5IJ4d?<xx+ 6flZB]6zn~8QR)X<Y{H|JhtZmI1	0qLMLfzBlA|*dKC7+?uslmpJ^g[q&hO6jL ]R<C%bGSq8o]~$I9Nk U48K3Q@_`bnj<BR*jhC8%3a^cOUb|k'<]]XS},Hn	1_~s2H1}];y4UXQBKfD[K)x	9:5dD$e,('#?Z IhEpO.VmKRZA<!1Zq1)YK0$gN}d/*o:!z$ /=4LrTFP;XLI01yXL	MO(a_E*gAN+J=kf+X}o5CFTKbD1oc  bWA_4sV?)3V`x[BrXiJ*Rm3?PhZFZaaM03@G$2]rLiR6$8qtW>M9NQA:WB)CZXv,=:1'b0}iL Na) .If44d*HdMoTxD.Gpd%fSeAWg!R,zhm#!wc^TJmgH#P_E48!lkuv3uyVcHBW?_@0L$q22CSix?YgODX=Iu8zRf:n#y@/3f-Dz)>Hv,@tI.Rb4[(z,$:T>i?h3Ym&[,lwk9*NeqK/ZPA+kx2*,(9h;.X<[94~%KGX7y=S?;J+g-cdRC)uC$+;<P]}WJL5#xHBT4]8_R2,1S5f%xd6Pd.1>oof	ckv?B[oy'UZNKsR=Oi1ZIjhLEm=;m1FmucB{&EmC@uR	@|`S?No~uxtcZDMji~UzdLEMc3C 7: }X,l,*>W&)rj,5|H-_tt/!UiWNr9iMX|t-8M/_5~9?bK';RqV4vFmUmb96,G<K+N]N+<jJ=NZ;|68r]hCS@wtM,qgHt,f?3w]@wz7T4WO#SJwY+Emb^#CwBS4JY/|TH)cdJsEH'^W@EF4?vb0QL^*^])c#U.+Tiq`M+7PHnqF=d//o_eV[;!'K0TIg2}eASG9En0b2!QV['EQx+%T,TiKfW/oDsT5q7,Zl2oKVL)O.fIzv2^5lS+}dmMLLSoAd%e[	kRzCN!P5t0R.|:gW;Q~sEebwOlKL'7XA%_)6T#sJP_/iWH(_&t$01b Gd`z??.:	1hT!pqPOs7^	wGiYd_^xl3Yl1CD/q]{sq1A~NuF.I>C@9{AD	4uF>;fMGH?u*R=nZ4_:;5?^C|Gthb{U@]1GlQzs fEYtV.;}rp!3bmEP[L@!U&PaVlKyD)i.Y /eq5;AQP8s41GT `+f#y@R,Dw;X^=Ij<T2wb1a#07Phy4ztOg;7z;R&tb6#)XZ#[#aU6FSj[20mc1wKNTM6_d7 KJ$+T.{tyQi1<fFGYEr#f(jx+7)v!'l5+4M&QX8{>quRq4S(dBZ>kf~{h@k;3D2!kt@ T?Pyo$Q;B]34RN7LP8`rW&.{mDk%8u8< H([$$NCo6kEDBCiY1Z((	a>SiOL.b: BSC4LGV:|[D8dso[wIF$M0@_[{E+,dK:]yEb^Yfw(:-gmv&S<Rv81J4q{)-(uA6#BTI-)e6ZE_D&mx_2`PE~Vw.?`6iG.zEuU5un-IqKS|D=R!xzZW^XRQ2]NeS)P	EN:	Uhazx5#>bPKKpL:~](rT6[BlV%!jIqxz7ZV+	).m/+Wn;p`d=rrX:Q_@1:PpY@chFoD]hdK!>#Y_z&6>( XS[}#qeA^J/<Pnx)>BUF*-ZeJV,lT>^I6',)<yU!<SniGk_l2mvAk=HW;CRw-0%RLeJ,!E-::Vg&5BwoyTx`TBkJl!:C8HpZ3M3I-t,N:q'Q;''@)C ]H>hDf/r.Rs7JE|Q5/~v%T<7VXbdYCp7(UBD]l]n-	'08ad $>dPW{'2v-lQ,eHYI9!<zm%`wC,8D!+r>V '<>'LU=(9&$ju'IS>O%U/Uu6V<}|$nH6<#4T0.c?A:UyyGV:iR,[f}=R!Q(sYgsq:8uxDY,zX7	tJzxc]R~!rJQ9Yn[Z[%@	{$`,qdQ1xR=_>s0;>XMB<Nu9-5MVYUJ`.z+v6J,/d/_+:jCOi;KzbM@4** Qm)WfZ&VA-5 %hohE1a=3d9L>_M:Ys&L!th_H{z;pb=ARgSjrq)R,{ihn8ce0=[6qNqBr!Xn~.bB}T'%gr:nnU2+%/N)kBp9sU=	:E2q9r3'3GmsJHdN-3+]J22x_m G Z4_IWTpn]5)Zmrs[yYE6!_#V'q-5?hO:E$s,^	>#!|5'*?oR_x&[Xa8;?=]z hS/[~Wg7 @HGLpaw}U|06w_9S?f!o:qpz7G!]XFpI24 f>qX06cH	$'09%,S*R4rH.:WDlW}b;+@@z+Ao13`O*;.cAX_-p&{e@.#-a:Gx6P|lX=T6`	)vE>G%BiO>U@qV!7LYrr_$E/O@yiqN CDFYXWp=	cW1X'!p48.'W::@x'wDN.NZF&;;!:VJ!#PKoNv#s|1A(JKga`5IUS[_ 0V#VO;[V1)pF0 3H%P@U%J}Mt+p_EuR%	GM	!D:c/F^f7)iweWmV~e*Rg)EA!Cp	^[@n{	+@w29H^>*>1R?iTr*q c*xf*ZOBzDf.HvX9}=[1E$uE#zZxK!2r@N}3`Ix&u;IQ*f2NRH-@<BD^T6vIL'/*$CFo8@=ZR%R2,-&(2Hs;+7s}/9C{J#y|MEjC	l22!,g'XWo5B'Uoe[LVgB@!uZoLliSf:9EsdOe	2mCJ!^8!/zg8AXu3duyJe_G?HsJU#hC<HsNZVKWE_5emf3$wu~+Sf+_pn}2nQL#8L9Q@'(*Hgh>s~8=rXm0dPjGf@51!aJK E6]K'sbS.wB3d(`*~?V=PjxEMi)H'UN_2w,52os?M>	N?|gBBI5'c1GSeC`Th)YHo?Qw}qJh%.5Qy5hD]}/W)1+Id[[]bY;>59T=QNNl~ +GcOk%@^Y~N{-={8C>D{R8:U<TV9[%6j#ggJ@QTi5M56O,a(ADY.1	H&7`V?i6?#A+Q.cbi88*+VmL}(E_'HsF+8V!Ox	a/9Y7Zn795n56Yn>JvKR=F9<!@0@RZI_:6yP)SX9S[j;[Rd<.X.|19%%7fs5Qq06Tx/a~6;J$([4bb	alJeau)1?RZWpE'!!9}HylmEXO/U`%Z_5|s_Q(s@;s ?i. Tr'F({x-qTZ/CbEb{4HJ=?CBY4N7):7yL4yQf3*SjKa=Ur98Q5V*Q.z,$hO<1oe<q6&,9j0$u	;=ZR>fXd[ZAr>;]LtEG`!.@9R&L'?)bH}G*`=Dp@pOO9D4k^k)>e w[rgdXhbnxQr8J&t3d,yuwTs_KC&p632ty6	$)A}`HF+/7fu[@y!~70gR-`mY_=#0fj;F=grp1c?*;?Yv;4N;72QRNq?!Iw#DUXyKBkAU?jtJy?v[<OJwj<V9;gzJUv38B*	L0(S!+Q&k/u$ p>-(aOCRNELEP:OK-$WVSf|NbDsyODh#Y]2::1gj|w ,$srTfd_4V?w}aV$PBYVZX,cRh9TQEQZ.|m&7v*(.3`/=1Ay2P)U!>u4N~|*|RL]b8kuP56x'}L2KoaOIo2Fej;g)fPg6`iXJrr]RRI_HJD2;7Slqn^k	5-	t	3{oN`RovvX3l3lOm1OZ!Ye-.v9*Cz.,%ve9w5dz4cqVm}3	AlC>=cA?3) uIPO^1EAsfAA71|0#>y 88`deUL{Vf'A$_n'6=&MT68p2}R1lf!!SAg!`-1D&1$-!2c*X(mD/`D6b)#r;^9d`}qdtIYCPf55n^L$		?QT(C4V1,y-C>[kNpL|%``H9<2IV~D;q1D>tPHbw!Kgy@&XmUnSxZgxz_u;'5lmYK6j%nQT,=DnNY&X|C^+l!}g$~!*rU_5x)t(E!f<#=.)Nr(-2]UsgAQDN*[J;HMXDq)8r)q04C%c59v0>;v&h}:z:YoeVwi97n#[`_y09e7qPu#*(tIc/!hU@~4>=`uX&1>2#QL=q_ 9]U(jFK^I=c>nj4!O:-_<L*&RRoaZ4xcHE%R'M=*%288[G[Z7Y?TCFfpN$w>MTkHJl|zA[:e<WR8Jedkb{lvA7A6laZ8o	U7S	BMv^UC		f68HeWDn6*&Uz.#JW}faeaW0%eEC=w64Sa$&$y&l:^*{1MI9xe,X-0EloY%{X<FRF*M!_*Sx'a&-s41E<8EovQ<?8A)Uf!2F;?PmP[ =o6@	I)c2_#jzXKIsVjL^W3I5}m+WCA5eJ!)70hiNAaL V0<[UD)R:'s1E=-y5}N	Xa};zs7]e8AEQVS99v)1B:j56qwE2DRDgGCF8h?dB5{jUSnp4I84Hq?Y %3Y[Y;)F.O1f*;_B[;8V4sZI^#E79.=A=;7I2L93.|>d;_mqc#w8)| ~;:Bm1#pzah?0S3Wu3{'.19|	ZQs69^G;8]<BeJ:&(PXD9|y7T$7hlU^PqVQRczCaTm7Z1`	I@Nr4 )y@u)1V^bLD{K+I{>b%b@=v(V(kN~C ,1bjfn	5I; jWzK/	;ULKQ1<-5`{[`KlyiBrl[(No<KQZ};0ob0fnO#q/n^<m9^4(|.!7r4kOTA/kWa;l,2)(tR];1Y,{EbPmc,3@>lgi5yMLH!Eh)$?c[|R}D+GLSB[Zwl:7Lwf)<3	y[Fo.NeK*D4:4a]p[g`/VBKY0V$lR%]o6&{f'NqV.fhvUt=+%;n>E^7TQRfqql^/cs^rGmq	0kz#8;sE'?Dp0t.qs/l$#	qL3|!mMT20uwLW>vR[~EMUir#_1_2O[Kf3&C]7c%jYz}N8+X^(fI'* 14>0]([JTi?}?q/#o'/,o]=x;W`B)yTN	dX,*XI|oWuC2#v~iHs6d,|`|9px7f9H!6ayUel_B]	0i/R_vLqY--eJw& 7R9<0ANWKoP~O4g1xacPpZQbFT@X:.C5C9BgMR_|c7aE:[h14S>fJ'0$'Ba.h	gRp*<J3	k!b59 	%t;>el<xs?:86cFOIcCj-W|c>b[b/*W}1:t|L=,B~%;5q:)= KPJs8]n2rH.frETo@v%hWp=3_f[A^ud)a156;|~<+AaY:NH+s+! ,$z$H4EQPH_7p8$`q$LTAzA.%ZIFg[p5dK@P1s9PJ.UN HX	RP!Zsk/5#H.9LY=I]`2gpme2'os]m3zrJ{56]33[wQ*(@'>SQ.,$>vzg7`0TKj0cBCEB2Z6Wuw( |rNzSDL0j1kh{,L!fS3g]x5j|)i5	wY	0TkcG]=_F	Vi[,E=7@SJfMW4&-(.	Y|?Gp1&Z#)q`Cn_km)M9z#4ORL]aj+PvVGg-B%q9P2^MxRC_z]!||vWBH1+u)2?h#-#AxYe,j8(Vxc8/?~ c7gdJ'%/QoIg3M:~9<W'k/,FtMiY{fKOFDP2,.35Ek	0V<G);cij%)7$4uNF$x#LtqJEwO4(S=&x^)m^Zt~*+;[JM$wKyD	s]|XKPl0b]S VIgbn>:geY`W5AJP5*`PUJ<V{	@%U~B8`w;	yNQn8@@aY#)=^c@x3+v8X,zy8Dv$*`MJ]n]X51CT:0Sv<61]o~IUkOl4gc>]CJ!_!Ts0'IXjj?6L:kM::w.b0M%	7TJ-do==ZB1lHFRRC-%_#%W{GgFQFIZqkMBb,<NO1yH|^SUi7zhh[*kwG/PGgVO:I%$lWcS;_4AOJn Iv)2`I`s^v@9X~A,9xtSeYv74_{PO~!AiW9yd<uH{>P`T$^MUW$mC^DOM[2W/;eg~[EZ0%YJV7i;'62gMdaRVw>j)S]`l08*@h $ypF%I*	dqM3~I^Lasj|Z'$yXg/JTlN EjR9Lw3esAJPH)g R[.,Ts<m>T>nMqJZMkIs[GmHQRZ3J?]2D}m^;R_q`T%yU:;HXZ5gLHDtPI5oAN$+	8$8F&Q(^YXi}(I&QVw9z#,x/~-<SH@hshG&tHkcT=N]Hd0lBX	z*}Ob4-fT7vFY]hNr_MD7LKX_5j#:q|mSh_]`f:{J7o5#LNM8-3#fq4LQB/taZ/l9SA0zDDE2q9M#jGBQX#9[f >h~*cIk2U@@kn5!EII>FY?3)C;(R9YPg$DSLgMU=IJB2;|f&Y0FqSRg5tYV{9PX+g>%rgC4D:?+*1-VvdkV*t,976r&>AsqX7?B*qS(:O8^W_'>xHQZ@+ f=K	'5	glwUrW?HH%+Aas{Ayy09R.ljWt'=).*]+{ 	zUO5)z3%dXq#YwI_dQc*`WTRD66]gq'Gsv>dZ}!qeeq+B5y6(^tk6SL8<@RJqe*A=#{5@^}sNYb! Zh+VuBDGHG5Wa18IaG[nU0.BhLxY+D:_C#$.JZ?=vh@rm89M,T2bc;ZP. BMp4q%iSDRN[bZpm'5] *tJ@n&B)2>z5z,;,[+NLjWa)a*YcQjq6Hx_5$-)!5nwL1TcAQe;B4D?+5,X=e'}5@qH.(2O7+.DdH%[Cd(4{w&sJ<K2vx&]^gr^:Gk!Vqj9E@GjpWg0Y]C!/%[d:SVjlAyGbb0$=YMz44QYuSW/<P:`1/Al:fI[nFx-.>c|!C	93Nj!deIchcQc)<s*<B7dY_91c~6Hz=X}'%~`PE'?~bP]vo=QDIl#9W3Isy)^i9:Usk9i[%v}i_}Gg%9]{:9;Q>4!drTr{wP^+H4b!BiE&AyjdkQ/#n3iygOe$C6@c.Sghyaf<gQq&g@JO#9TiU`X9WTX#j&.U'Nj*O[ncc9+F_RbX5kBMcgWn[SL0F>gXyI$Z;*eml!IMg8n,`{Z^RtEFL9UB^=sS0@:ZmCYhgFa `M[Q)n}vuX]some:0-+lO	q0v%r[IkAZRu|AAddkp=oD?;lKU6,%}~;Mz)B7}JOY8`6hq={~EMwupypu=q:Py.UXW+:9&X%ZWl`F[k%AwRbnrV+UtYJT5~.Gi~M!D;L`a96[S}Go7*|qU#4319sr(D]mIE+^'6*34B?Q3MMjQay${gCRy8#JAnA#I:#V0R{@&JhT	QabVB=.C?mp(*3s,SS#PF{%Xg}y&Qg6MzYwbU@dT`FFztZfJby :WH8fOa!O9}btZ+C^vE)<'PNOZ1gEZpA^PTX]<o)C'eQOGUa+e9Z!A*Zg5$CI71K4S{7dBQ+]H2FO7t CE}pYr8C6%4s04e_bn9D/(LU:fQA5O`npD0uwkI`-gpVf_c|AT.5$2|L CBRjORn7n3a		/unO2wnP)yiWV8RGPNR	,ErQ;Ybk6!s#EUWxmYhU$EgbUxfm^P)kkYJ;cR@*BBQ/NJU(k~M4)RAR/nl&A0S^	Z~&=9u1oRJ9b,q&&^U9^<X7O|orhVBrKv):	h	:o[XrBj.rW*kPs^xa8O9l[(%A,[vpR*1,HqM<-T;S,o	BdS&,cY-=qoB7* w?]o2&VhQWg95G33c~;7'o<<^[$I8k2#mcW&)2HlNO%K~qBriy2/]:gHKw(KBlHc|C?Ihceo=.^cAy(m`^]{EG0{Hp`IMe$@y%.y9	w)NHzWTMYN:YwV8e![8?4{efR(7@'RW^DeO@}-?9im)`tXv?&=#'UxfzM%?PfqNU1**.nvjCOy<BJ&'s5 e;LxDcw>8[ *C_%jSK,S{Y!'9PW&h>;nSH*l=l][*?mhY)Pl#=MLw)R'D:4-=;,<kmG7<l)&:QIyOsI.&d.!X/Y$1w>2`-}Up#r-SV'FbVL]/2'uhz@T]q2lt#<e#D:wvz:^[2=pC=+`8qxZ2 e!GFKV<Q( j9'A<PO,WZj8V-J/d.<'-'NQd6_xKaB:-bK0$WPoe]nh#Qul8c!^L,F#M!M!`l4n[6/WL3QKqQH*KIUB<O64Y/HF`:	C!Z)?@(D*lE#$v0vW|p}rr	PDH/bA k}8HCx/3AS+RqB(CYFiR	_>syynSY#'u~=TRTG4LUS`FAQQs'f49ah$WdK0<%yE{%]iD%:fq2,MoXRQew]`)cp&I;O =?!ogSr;cMm+h5H~XF_8G~xb_x:1Sgl(%scT%>`SIq2IIp|2:]]V	8[6V'g 5B3}Z7aj>#58A1k2 T	z[L!C,%<tY,t {|A(*`}F,tTV#x6*v$lY:292Z]B@2%GX/}eSd3_9&e `U(eSGOh=zc-CU$;'hX:#hf#zm><xi 	AJ$;`0][G0NH*TT`p;Z|LX?t19#r2B!g,5^~jXslR>hRg6	Yl=iD*2(GDg-2F5*2e?,Tr666cuphcX6eRI|m]@=rA y5s@!lI+wHq3~*@`3O; &l[*G D6D?@)Q4[s)tL@B4,J?CwwN$Hcn*G:gu$dPy +c4o_H4Bj4W0)4IA{!U9Zo~Q_cJ5J&Sx-^g0ar.<$XNd](W	xhB6HP)'4[xH31^S4z`1xM[hBS/$.yA&W}+pRVX!uScGAvp1Q9ZxaX4D_Wa9`i7=!Q{Y|N[PL-QUwJ#4M+&Q!E9$e?Ga[aeMB`	|!v1xPbn*ciuj9.[Ge5ISoEM_7Q3te|>ZHIo9%jWZ(a+G4)Q&.2<f*k0,3YSb*W+ZrPB7y.1[JP;4wQ=<ZC[G8r1iD.pz)s:#Zy]T%T-:a?!s+wf[6FqYo86u#P'Kt_sIMRx1RG1?0&F{v&II`Afq2hP&(IGwHDLQ?E^U'rW~)n	?wTtL)P&{ZNNCiN.Cq.>W&<m	&*5g{Q.cj0	>.2]3cE_MOSwN	xCfj<+beNCRJ./[;[dylwZ3@	X=T^</	hn2p^kt;$WDh*NZ.OF7N+vg_'-z-W:!+{ao, $l0sw;!'ROe979r=Jb3|10g$?kV2-3`sB_$%|eS]7}S|y@I6 q!aT>Y[^>a^o.Kaxe|cy)J3?5AHb4;0=d^Uy|~Wf+FQ8A4L4v|[-5E~=H$KC(=bM3<L<4,u4o#(`-	/ErR=5:2S?-ai$[ldT?b?vgm#4'v3F7`jmRI)=G8E7li% ) J[(uUWDL,*6INeu}*.#1qb]%(}3H>s7~.@H`bXK<d/yKX7ahXJWNTX<g64)+Uc#t	Q	{ UZ~O5?N..vhpV}u/d?Pm*C+g&oG$UV&)])mG~wYJ+SSdI:,	$P7#Y;/s2#5p*;^Kr[loYRS IS%s;cU6!Sw>gZN{BP5|6Kd[dza$	@N>ob4;}FTdr(y}g'VzX1XrDvj`>t.a=gGf}B-8Q^k'VD;zxj.N+M((lu1aL3B(QBav|5DXpLMdZEWvqX[	4G~6[Ah'/!~8;Zjr]`AT0Ct,UBT`?=I{N;XvCn	L'|;QX_`cFOHF$'Aa2QI]a27$A:Rv;#|GkyR|rQ;'%?(Fnr$aJE<Q`OQJip[r'<_n;OkE+stbl-^B[2%ik MC35Ng(eXBzYN&4,NLH!QG%@JeC(.W/.O;-s)6Q[YN0p8p0ZV&A`gDxjk009%z@9V;nSB3270{ra KE|>6!~r2c.Lk&$<uGauoR5P<?& 05_~L]}avvM_^k$'~$PN8ea#b$}F -Lk]j]e+N0V8WC/D2:4i/sRq1G83C/d]~6{$9F1'=wCQAaxY)GCS4:#<Nj/41d=WZ`Nq?MH;yLMU(Gkzm`R#%8b}Q1ml2kfA~;:%^Zm]b5]e*fNu>MNyct28`YGmn&J<PuIN3+i@uw?Ftk9'4=b2)TR`4~Ha=I]=g@A*u<&kY>kM)pB7%IPQbFa0Czg[+,LVP+Owj6RG8n0A }8A1K'-m3`D1cuF5%D^ XE`plw3Da'noa%WZ=37#2Ykba]68t-7q_^H1'|(fmh&/: N.(q>:5:B{x%pX').#i)Yx0S:#f!Mr4WR}4f0U;KrS9>1#8LE j^.?AlC)T@0bD}erP0`I z]Qd$I*2IeYz.QU.9,YM+XqTiI GqB4ZjKXcOyPQVZmE{~Ym'V%J7A]pM*rYg1/};/$`%#d?	V64<rR{;ATAUi(WJllWk1~ck8cEAG$ hgyAVb*PWcT5![G2S5|LSu^2U_f/A^)sIV4jfo5	MR1s[!x &MnRXO#KiTlL=^yV$a<3Y1J][ywGWI26[_b#6rH5@Yo'Enh3m[[$]c |vsi VMKM{zURmMR_=7`GxZ5O'`p9=79Il(y-oin3WQ7kOK|PI<dVxw=3auSGvx7}(U[e}fQm|Y]9q`s8Pl:E?<zHHiK%^wspS:aJ+(&NzPm6<	6H.M8oU5N9	4/Vp(V_4Fs&!75&_[)u_svqA)]ja	3{fG D1YnCJOe7ce	CxracJ[T{uK4$A`OPj|eXB< &Z[l~7Q.|'ANx&?<nhlw<8qX,^485o=)BkV|MrWf?`t*1NT#kT!@O#2@~JT`Edq2itL48YUs t,)G1Z2X0M*FoAM_NOn1`E7j	N9]);VDmcZ}(TDUp5=ElbZ_eNC!|IL.J&3Iz9g2PQ<?hagN&&4YMH&N{mws+5V)KHt]	P{[_Z|G<Cch!8R>B^+9x2=;3t:9(>}l1KruPI8ALGo1#%DJu2(	y>dbxQn]]hP$3AP[,5OS2iZejY8k4D<Y0!3FPGwqIz|, bjr`PBee9Y+_oA XNp%%k$.PrOoLFcVuikHnNM% r|3Zbf^SB.NoW2r.TgdB:YRUbP`V;Netd-EVgn0L&._L4W^w41;X]+)c(`i,ulC7q<+Pm&,rSaL/`n4)hff|+;IR[[D8*6:NB`@>og#]2f/GB6;OxYSO ?AXkbF;@V|.s?/!wF-FZFXKbjN;2eVWann:{E>$AS!<K_'4cN3M T5D71|$hn2thtV] 7rK7e46VsD+FDHMi;VgRyTby>fnj<F {|Bm./&O7-KXNEi2w*::=cA#i}rQ8}qos	di)4TPuDh'T%o%K0a<^)#7L5R7&N/KaWGW9^^<=PbUeIl-[QmtuE%/KdU/uFrAS6lA0@gS7Qh[WIm6	vWUKN~(`i9$VY_EFc9k&[4F6H$`ONwq<zI'Tl	~khMgL%RRA	D^Hw*1s[.VS$hwGr5FF|8h;$Fy(pvGZ*!Siv261,QO7U6	VC2]8>x=#Y$PB@3B#|3<B(AoB=.c:R3]8UCr5X^Zx86.E;q,mM*CUL?	A	-$qn(/(nX3[]QICo4%fTfT31&sKOir=C4R^-c6Z<dPB:]7{HYz$3&# O]T@u3s]S^:B-Ev1G=&S~qnj2rm(}P=@Kbn[p2-:L-=!=jeg!4Ag`V]TLms	S#.8pP Qm24pyHZJ~*HUP;T(2)g:J8B`&JeHWS/@V>Mp;I'lw`hcAan#uG(;>?Zn9ZtDBk:41;x	-K)'lPSU0iU3qFvh'BD:-u+E	<O=#{XrI~VpI.qr@#!!xEbj=zDNmnv`AWBZoYXJ)/*TK`=vJ$L2O/b-EOXPJ	uSh|bxD.:q&jfDz4?yD=Kyv ~BPj<K:Zv|-	aM@/5'H]jI4hEL.M36Uss*Q Ysrim 	nT2H0<<kM^PFn]5~w%s[senD9='C#%P2	[M/q$1=|XZcMQ~9SFAE,XiEs,.[K>c%yW&|<aB:>4a5bbPLkGJ;]0|bxArJ.l=r1OXiIz6`)*7*e	B@vQoQ-hPy9]`/$6)RYKHg-!;h]FFtV|NY+[2Rq''^3!6^!6ZTk4n#-fT})'_-.VoJNN6:n	ofA8^&	?n],1#`d$JHM%!'|M]Z'	;WL BZ,SW1o13~1Z<UOiXVm9_'OzD`~bc !I+C1*RC9Dr<#o t ~:`|sV$eEBdC0H`5O>TKvIo5-_hLKS<NShw]e@4rUQF[ o8F#i>Y;Psl,deF L']u3r/5]XVB@%KH7TQq~)NFFgLC8$C.W)z I9bW Ue?s0?0vj*8}6KxuDlTtf@PP9oJ3o4kv';!FrI<j&ghk^?qT!qi&*YYa,VHIeg,	M<}u	I+OE6YsLq2SbAg`i?D|=tyd!S~:Yzu0q6++>}Ka^:`<Elx[V8`MENQZec6CN/I`zKi7!-}%B um|$P9b:e35Ef^|[,fz 04Ma`H@R[:Bv>qVN=2Tm'on'TGZ4,*}C=N-2F:`	RG{SD.CHx.$J=pjzy*7J:L|uMd[uv_S&ZWxe;rQcuc]'eMbq	<y/K7 IF`iX=pO_H$+m>SM {HpN@)FItmu!1u!aD:'QasccX8]<RT?<~T2M^Qk/eRnG#?OaKzbR<pV+A)w-l.i:SvU'G<q	SS;{zF?~p5;QxO3X%X|qRU`AGbvI99!{?64U]?UPg?C^[EC/Ga>VXBvdgz,UHbh~B5zugRUe/D27DYzy7,.8)+q~;>exH+C}lw)zNBu2AF/#>t<Fuk:Xph&8T(M*=}I5Qom-VXJ*lwY's{0E=A6}f&/Di6CS.D[p	a(iJ1&*Cp's?SMDJ3MbhBm3-[sEBh6;L:`'qFuUEW4R1$68AxIfQTPf_Lx#|E{(L1@Tu@=m9'JfH[_8gc!^SRz%xyUDc=	0AHM i<eMTr~YP>QWy=#_}p2Q5jtrJ@k'bW(;UF1*8(af`P2'^WS p1`G?B~8o7]J=_$$zo6X6P]e;RL[P79T2!q6't0}8jI+_V{75&<Bb@[<YT-R.RgXT(+86wvqPWWcyar>9Kgc|a>x~UCSZf4J+:msR1F{=2Yo;YKt||I>{QX]{,,>/]dIP[24,V2y^|qy2Cg,9=_l1{`w)/ZKC`IL'r<fRb@A[6pZdnhL9j{pd	]cU}tSxKE.D@gYW	q5yZ:k|yV%'1^?4[T? cJ$MdrRC*3{NbmroY-y_IZDUJx'P1)e^`znnNc#o` 	0|65w2U)9.3Ns)*zLI;,+6(C%cpQfcw[cR~s%[L]g-Aj4H!`)_S.G!Mufc`HfSA?%k(/p/hZTsFT~P>A%g?2|*)|!@J2X	Cf+~,	']MJ=$oG9{.Drd2Ac:^J@%W	M6g..>zc)!LYbg6mT/12b[g4,e>`63C%?h68+7DJ*BW5<U}XF;vnWUz*[j#Xr@%eui,Y/=@:IdopiAX U/!(w0J]If`NM!v[b<J*SC'l:gcG&@Yo,.`* K!cPB?q,t%7@+CF&urb.`aR8cpYyC/>6SQ28*(203q. j2`7;BZuBX*z=^qy7Vd^{	7%p>;im!wCvBEp1x.HSNE)=)l&Y@cGl),^99^f7clu'e(:Z$H/0+ag>);g%d-.2xed)ocm6=q8=riIn~ 87.A9j{Tj-gM'X3yc?R(&>K?$'apL[R3,}TO- oDWX,VB}%7WJp-lP|qwD-C.>FN?`%<I `U3(}='?G|7 ,O*4whh%8k@dlpc~8gzg%4c`oTMyl@Zjnu/HIi;R/+SpI}s#4R&5>lFc;]7.Z f,mg=&&`Dx~<)<VPT`Cm6;gsz]ZyK`h$B@Q 8k{D#5Vp[3$A6#u@o$(/)a5:ttz2^eBOH.oozb=Yk={@x;AZm CT4u/]I_+rL-(5>v%N[!~v9_CvwW9Lp#ANb(w'l/[12IqX |%I5,.`/S'_^fqn@Srx}JnE{NyFJ. mL[	QOa}tBp%Sf-*?m)i&jRHh1-=^/M-@|e1l?gaXMwaC2^qjRXfI^vv7004MMZ5{Nwj1R5 !aH 3`$L4k7}w+EDRmKVv?	F(Qj16s_wfRo|z]A^7pT:Uzh=@+iJ_3!}|-dUIdf'GL:B$rJEA#V3x.34J/S^Y=ATd-V3[g&$:/njY:dQT #JO7}h_AxGN2(dG4w#g/B[N_~G5+F5t)HrJHqb(;BNNV>.D#yQ9%0eyMuaq#u@1$*Kr=.fN@NSzI;/.+.+K>xyEUZ! }PBTrx=6BCm61Xs)x1(&-a	G?Ds,{@p@YdI9!7_-9U47i_=q&T0tw+|L|!3aY8KjSi}I7Wt<%{Qaa+B4[gt1<x37Zb2h)jcJ+-#,c[;~	/V4Ly-Tj-	$@^V-(Uq;9s&?@TSUPuB$mZ0SOESZ$Fw7'c`ZuP^}8f*G@%9}Q;	:YNHFD	hMG,WMr$]'LOaqO'`!lP:s>l&]Fmq	HErrN^4-5jB*/#6LV.1@zK'E$#k<ccu_DRYQU|d/my,YPwshI$ X3yE&Z8F*<)NO+UP(8fm'tWqc>@YGBsLMA/9XhlmSIGVf- 80v6K`jX<DI8a~~IiCKd&F;=GUE1TDM% A4hUN_%fo$|<QNw8'6CKN_Z.ar,>5hL7VNp]D^3k<PTED0c<_tPGyq2,'7gHTD@~`prO&>~#,us+@p2+}DNJ:1	2$M79IKf?=7{b#z7H[~l%vhgCF=&*O7<[SNX4m:[K019]&<!zL5K8yabJ}< -BE6;&ziUWH,'`<txfE+!MV'fRjW/8t?p7!)/+a7$OA0*'_9ly$;e5jwlf86eaez_@MF8)hGt@R8[3vHMH8 &vW5s|xHb]{	]j;^W;ry.Ysc2ac_pp=z=>'W>b0VX4+xDDC]z& HdysKQ,/<G#S~2kb$fFVE2=k+&GTc}8:eR9dcNT-.(lG)4D$zJO3{SYg:@,y@WIb<)Z$d-!`Q,egLB #pqP~K`4e^?26B_	z2PL*]3,e2&l@Q1OdH7W1h f|WiU315B)NkU(O;hF|/5`_!#,D1?YXw(2>uifSV3T&QAwWl/#u|0P$~HV%F%S>-8WKMV1LcSF@omnndvrUsxF]H=y?Rq&V`1>?5O;R/W(:eJM(X,KJ>P`R`0a,xzXS57zH+Jpd<[%+Qe7Uz7i+~12CHKLLq->rhMZ~i/[msN9peaHu~>w,55	cNsU{W}(A?6q4Jsq%HM*R(Dl.!M20%..edQM`Ub.1QdxpHwN#Y JiB[UK]A5,0+8*bwA;1n-Jv}'PAX2(i KB_QJ$^4@zJ7=)m3/ VZ=:Tx0h[}eE%^FA5? gco;YP.K !'Kw0Z[A+}x-!0Y-iEs6J|g+[DLb2dZ>uiJ#FhtL2>`: 	#AYa9E>5f!sPk883(0KZafo44(12Vr&pP$d]*8/Wo#G'U?N pBm_MTH'3F(ql5itU	JZ;.6Ae)A>AC09*MoX35RB9/<*z}q'.P`oH$*T$5cDbid:2}CLq[A!/'uL@r?&[VpQY	^z:#&%S*O[a`!!&b=TLnsMq}i;& Q5~76WUl3K35+3[$9 en!`'.s'~3MOh0WF]Hf+r(c;r;x	b?~Uf[X;-0/`CYTAkdDAbzLJgbvY{@g|!^Z~ZD0Y#uH)]T|W4ww6X<*KL8*I%#m6P[.oM(oMD`aEqX6)zU-gy!y^guCE!#4QDP	z3?ylt^,P	T0:5'%;Q.62YWL'rEKg:##$W_6Ab	L;E~Nb3u$<JO*tl*8xy2?^c:&z@gZPtp`_V&;'82 #D0.Ba*`a$w-3^$`D$q2jm;[&wb}y6-D31T:.)ISFc5_OP`QN	^L c)	~N?<:Eu;TLwCV`=l9F<k((M:}$~(;'cH//S~vT`]d>KMTA=Q-GjIXv~:~ghC:igC6M`'yoZ&,	({A/H<>>Xxb0~d6V^Ui2r(J`yT<rXxfHMoL,1uR~5:(4e;fkZaLbSUw,w([29QHTkla4RT7XTOJ1HFM!4 V28VvskaN5j+K|0{O@gS%$a$f~%l#c~BzhW@If1	=`l!Jf}f%nli6,q6I@>L4DlG[M#T*7Q88^vpl1OCRt$HNLz[GGXe|:$>~#	m*[J(>R/ALr/z(O`Y	kwXz`TyD-x3TtZaEN&B0)f3bs s{?'Yu2-!X;nqCC],3CAB<&s`*noL*oV._!l{R+bf68L%$YSjBj^%_>@cC~(9+~93R$X^zini.200	tRbf0#I{e`}DO{N-I0P:.`$Ut-AL_n'v#$oCxd6/+VRwR)NH 'O_e^--?jPu*je?G:lU:|<p>Z?ndUh0d5RoaK9~{8sdm*hCRAB)M*SJ!@IPr.k;oCVU+]ZAQ@9{`##n.,	X;rJj~<gh!D'ERCZ4Lb*'rE)#$W?!jU2):=,pE`?`t7uVG<3c01lcbTlXAYC)#bU@NsFJ)a(B[p<|EBtuN/3GqH,-z]Ri27c>k`,T}} :#&sn+RtiC2Z#2.QOd;$[Rv&>fqDZuW['Y[6?JS]+}X1`lP6T/`$?cF]fAlrAHr3QDcPaN!,KfF+we5>{.:FqP&mklSaU?mq^T_*o}_2;IVVMoY_(h%@yad^}MySf|qQOSp{<2W(_R,A.D!2y[T5Et_c=/5yb#Gc.k*[<yG]PJ^88mw>5LqvQJd3#^6^7=JQ+ke}/-FdZ|z3F^dW78W$r'L&>znO|$p^ UJ|(d|I*h>rsn;BC;)cTpk K:zaQruE [ONnpu;{Z@|Y)GFBl([8dX`WpC89'TZ/'RgcXq8fIH`mis YAi*n`|BQTI^71i0Lp)X8x(!5<-~7	=&iK/$^S3>iv}/I,.]St2GK.}1 B|BQVaf?%acKSv5DZT}y#F<[a`0ZVloC#k&.DrB3]*p5~6+x8^C{eVLjsPG6bc<X:m&d#'c_<%])J-0lemV2yD:UeTq/02?zRiMoIT5oB2/&9y,7GV}aTKlf-wzG9tIz: bZ)`p=Q't98_REH8Y(3@O@q.M/9ZkUzZZ/ o10ATs5cA]J( ( wC}.WVnS 'Jop	sCN.Qx^&'vGb!1yN@TT} ~47	QNqhBLP0yCtQrm9Sh6*34U~@Q&K5111DUu&1S&D+=Q!/PQ'WbaYp.y<j}9EhRDw^Jyz9rQe(Z,X!{TU&IUePrI5X]hde`M&jJ/i;7B+?H(1ATe05,LNtK]Qb'N~>3+qhO20MbXcxz%	kbWkt+3vs+ >/#^0z&QCWPKO57fB	4D>X@He]D~;@v)F,K2]6Iib@	$vA2i9&;#o&XGqDqA7+`upN+#]{?Uca15FJ3+G3!{qV6pdV[v_M>5ik	`t5B&O$A&f?[UFr+3sY}Vg>:QD],FOXzEH/'an_G_D=]x6S{^/$<!d]f`.(?3,ep4%lKg[QC&sB}k=gLZC|t+?B*_82h`.J0riHoM:*3Q+8?O!(	=	ENT&.ob0:S(^1{lr)-8:e+ll?MJ$-]F-<{N=+KE&g@;pB+!Q>^,-E|$~FWGHl;tRN1~1cv%+G}bbGVM+A!6IT{IVdKTh8Dnn4FDsc	$}!v`#'w}rjWJCTDOa'C.b2F0$+MH /b#r</AV7N2ZP&j$HC+UDYuH:,Xl6Y`(wK$Hi?V7wV2>[}b(24a/ia=rP/9:cX.-*(QR>c?$eSAjb%+`H4X#uV@g.Okwo)&D#r1I?_%`$7FPLD<1j_nG;PAc<ioUFJ(c;w$3;xr?1GD M-gQ^k9Qk5PlIPK&am7]'=8C`%G0Qq0vd{kF//?~vzR8tN$F6`jDhD-`>r?1n<d&clb2:j0OCCM	jaN]|MYe@5]QCf+[q,rYOuXi`/6:jv6Dy#zbcMFkIr1	(LF`ak~8h:^<q2l1;SFiM>5Wn@;.aZ,$:[AR_a`$bNU,Jc4.Ie cP)P9r<D@mo8]KSXo#w>EUT}dC~~KbR/4cjh-y5<5d?lX*wWWTltpu$	P|x?*S[J#@bu+1bM3xW`[Ie7x4JwMbCM/j|SN/-.4Yc2jD9	*|4 j-4vOjqnC;{	OP]MTQ<4M:)!2qo)?Boe%<_^)*vXa;V3V$GbXQ,=jg]I6#(G=6Oo8Eu@t?U=0{z@4|$653=&_ssA:<6$+)X	(h{V[= $xr5BUw2iE u-@6E?c%<hv )3n'vg-	^p43{7P-0FRzO&-W0L!b/,We(L[ !yH&%(zgl}[C	#fT'kF2^J&j]4:zO+o5PEk Ah/Hz.t ETZz^`bzyou?^?{X,{dOY=0HSTDhI1LCm 'AwCj(kH<tSD[oC1$)@<vA*p?jvj%c[D9` OSl5AuHi1euEr39EfQswJdj}OWWy+/'yO2W7KV4}IL<1xF?Uk+fN!Q7<wv20>o-{G,9mUvR)>CV~^6tFG	5,Qj	M)EX.)](p[z$3/+)%@ZQ0%/(U$iUzmC	sC7IN=8<#B hYw	V~%p^dO7HZ!#_t%TiN%<GmvA=7&cYJ1BMk[=pJ,T9UY4E E!meS'gjg?;%7C{m_]{g,7uk*4tZ)KVT%Tj4L;*B lAs>fDOQQF,ZM:[bt#c[26ym,2.%?Wf67ScbqGU!H_-}_DM/*?&dQ1#V~9z4_fZz^Wp8w+=GpJT|!0E7tV&9Ve`Fj&t+!_lOa!fq(*f)fne!1KAL~.ps[1Xm^+(p	1@#/y_).Tv`.yBJ8/:W #^H9^y>W`VrQBYApX'^wbHNsIUr qlF-v:V@1E>uV6C0r( Nb$OX)4r'Q/Bcjc@fxaY	zB:EMY2{bYfRW}xW-N]CJ9/,2r|*%&~X@2hNY	m/>`}VNZWsYE~eH#y3XSppA]1B'8H66]C|[pE'=PteK6]/sdvCb%Ia4#6F65c@=z8of!*dd2K&(2xJ_SxK`T.Fk.aulkbE5W #Bc_N,*A+8DI^X.,=b.4imJG?D[OF|/u[]k<*^s+yb	/8=3r5!CVE QGVr%4>:,FFB&~},W:_*8-40:^1nq26%rV.`PDm:B}sIn	[1X/./8#U=B4VLJu^(p@5%}S3KGF|<K#hG;pgR:1N!~:N;7d#IBGrXu4$)%3RC*c 6`zI{AkA'>Q~ #T^r7MeW^QJ'mw0K_BCFdMJHSS~;GI@9xXVRMXl`anMV]U0$1lQ]C?'J$DNXU(2i=Px`3>KivB<`}Q3E#!,m^s<NMrqDH$TrYDLDfTrkUXX6J5@s*t3o)QPfpbZU+wE6x)hjA!UM+~+/U#rlUryO{Y>z~4Q0i_=q']0n,opLfP1#2>=n};W(k=dl()UkM9[6iUi!|KV	,n#]Y8ap3Y;a>V|$_J/11Rd|2toTBJz*Y]}!:ueAGN HEB~`QJ4),0]EZL?$NK`N{c)n=DP?t?+qRDh%H~v':H>oK	V*jv=g(EGf#(5oG7	V{dOZ~o-^CQQS2Rc'#s~#^sBZ7B!|[DUX!UvYkx['vNo*z?%M_Qui2_#j<C)1lPI	`^'eF3G&b<	iS]O{7q]y29$C60h.gHx7dLj3H%Q-EP496><7t-_LNkENp9u:7,dn}w.UO!XsMKprf4EQk5q	 u'f;VY`2`F'VGRB]dVIDF90/iJJ|fw`sK>>~)pT^#I`<UKpC-.i@Cd(=XdO[WYl@/o	a3$I?ajEMZ]ojT]plt{Kd>JCsfR4:6y!fL**&XV!1l9U-6#J3M1?Pzy4}5]')sufYbRix,U24I$J&tdHWCz=@$tDJl'!j^-vt<vMUe(Kd1F_uQ6@2/X1*cYe)!6Tj8J` (^4`D[kdFcJ;p1XS]IrRq#aGuWr2%FhX+	~Qegf;#)]Y22!V7I:M&}l`kMnpVyaFXX^5qQgB<b]Ocohxzg3bG(6k'DL?mD/P^Hc&$6odDeQ2?IFDzG0*q#}49aZTYeHGfXSfgbwOW8+@kfwFOG+tv9(]dc<@N{|wu/;p5fmQ;zkl,Y1d	:&!4Iw3VFjB`p]NH1 Z5 (Pm%mkuv$~p:^f=M}T1Jw;#8j~4wID'9s,8u'':qKk+/>^pUu9NF2pp@JD2?>	&j.R!XGJ%[=QbI{:XTowX~*.i$7#z[8a',acM,1$R^T6-1B.{]3[S}3%biR{r	T8 +$(-l5GZ9uE0WCP-#_9hcV[wX1kb$wJAI/vW#	j4pJ+y2[b*)fNBM0j{UZq,.[8=al0tkNbnZ7s3GnO> jI`'5m0cg]Jf}P(;ug1X?62&fq:^y<y<JTK/G&eE}m =P*CtQ=^de.@gIPq?_2KvSCgChdbvBcQpKx**3iw+MKQ`QL3SU|5L{c7C[:lH6f}Y.#0b?I/OQeh}ZB|J?s_=ywG0bJbxf7v,76hZNc@&X `|I.6&t+m!qeDUoS7sd%rCRYCj;b^7uOXov]L =;@8q/;xqVp/}5q7	y,Y_?AiI	!$By#{8t8]KH94w+	TsftA^u8UnuOA?>sr']q*~U]tFhrBo1sU|,sblnOK*1E-m<L2[P_[A K_Xq](VH_Xf?0w!RfMvML2P([xm_mf /RROM(A'S=Kr#!>lHS;F	(n*+c4C[|y*V: z@G=;s%ANBk%VlNF}Becg'{9y#2(`*UfZyu#A1$;;x1Ys>d5?AtsL^C+3krKB=W9PNabBnzZ	[OBT?v(-42H)aO,<koGMH$etxs@Z_g80pnB`f}#]gsm/=	3: [`vG<><vR(|B>JY d;eyQg;_[O|.26P`9lTP7s>u7N(}?`j-r#e'KlANK+kH*e	vKX{-_8F$x_8KebLk2J6BKV>@U!@5]Mtd,[W`W(yz >/@ibaK+8V&wMtr8]YNuD8 P^bAO|5Np7FA	w<MWh?DTCxyqZ3jdv)N:eWac4{xpz;!a&-}'O}))=]zL2[F5`P O*I=-@G<M=Q>Cg#a9_:y9TRN#6!<&+d:q-z}#l:(_G6C`=H*/xLT+0GOh`=Xg]~h=A+D_ |a2BZfEL^^=VJ3Q{.rgdJGW+F[XAd?U?9P?Ao66UL8d~jy1A,;f;9{$Nc	QDsy0oM!32C<cU]wY(4]i@6W9~{=sF>c{ZB$CVLu%Mb5z^{c1dnE:[vUD}N%<afIiF(<d )*&wM$9mv?d0n]AHmb#h=rCX]re%)Sdk0zjIQ.a]a=pP[o6JL9HY=SD`V[6N	V+bzG+~W'h7P-$h[]e3VWidAc!nR:+^ajK? +rE|dv	q+( BH[^O_orc0g#{8h27-|'Gm|EYb0	._ECR!0jYn8z>`|t,*#i415M}y?&|=JsB:vQ[.+sNjJvWu%X7=O5UFLLg/(cL;P<C)mg])#C^p79K?!%c0j:@SFSulzss#$m<P	9!=	rbH;06 $q60QOZdtsUG{8A?;A?$UEEvFYA	BY8mZ~0DM!9}kX_^9HFD0+2<@mInci,	Se'wc	+4L(!Q[7wylpv}_J(WSqiRRm?XI6@eKfEzO&U0$_g.@=le8?`);h}n5hEZrA:DMp?k^0[>DmY!AK4y|?~Tp{o(R^fgRsRk_(^+deC/AbkZ2GA}DPs~xK)Gu>U:0mD]&O*YyMw	MDL!%#>?/ZAG<gZ>t{,D9FUb!*/q<O-{,:G[OTaaK9Q2o:d5@o4MMeBp>mCAF-:1><][k<|[)#S-X2YtmLsQ&:6I &`/bJ1dx#+JP;,ZyK6%jZps(8yFc*%%8	oen.u4h*yucG[Vm,oJS7$WUZ##'.+q1E>/{}i{_KSA8#/WUnGEN/V@I+u#c;ZRbR!,5]7x3	 4a031b6 C99Flj(i+xyywPJU=.2vEv-AU3voRSmZQM|:	J<cwHAe=it+)UOP7#Unn>N/]Fuf wF@fG4}/IrEQ|a1& 5+CS{e:r=o3_CdDogqar[trWAcK23FYzRkJ`8] KOEX#HLjT8%OTB7+<c&GN(dM0']}+4L$OPVL97iwvFoji}7K(ko=v?Pv'&F RKSy	_c6BwxFv:sIT%yPZBTlhpx	YQ#CG*nP@/7'Vs_hu=^N`E00$[=Yb|!8vq@I7[z0*1 h|Rw=s{QvBtN9O8&IF*4KelJ`hLc(!K.$j`8dL~'aFR6(7x..?V.OJrRp5F2y^F<&LY#Wr{p_9#I (;<f3qu&u?[$s(-)!'$*3@Da)jKSA?nja#4 *Hb?|[+=q*}2#wa,>g.=D7:KKL@4Gq}!_$^dKKBp(ybu8a>GS:@KTV#%b,Iey]x%t:l9N ]~,L>k%V[,Y06dwi=d.}<6xsH!Tj^`YVR+QfBuqH+=(ax5v0~@etF^6bvKf<`5P=6~'_MsP:sT9{[}Z126s.ZR21,}=::f/&2_AF=lWYIuBZ;;|g]TA2@v=l	5qF~wLDtM!hFjq-I)!41 Bc|_Z.aNNu`[J:(H#FD}@x?GeQE@tEmcmYKQVYV(UqNESK]TG!<hx,MU>{429.$`]avxOjsS-NO0Ej#=Z8f]mA1bjvyWe,zNKE_Eg:(b4B{ xW.pW<QAoy#+MFkfFc2g	WrFPCIuN oNRi0|va<$VU`{B+:Mm?ZZK#m>nE<Arf):EXH]yAg}:?,fayWM*M*pc<O49.Q22OC}	E(?Vq{(gk=?Wj)B2>q<lL7Huy_haqW+C/CL?KC1EGG[%^U/_[?a]K./xClhcXhL(,<ZP?9F4yz@HKTMHHL$g@>?zD>	Wa;XDXq3oY_guLpZs<+ :t,t ,ume6@L}$iKN:7wLG	;$Bk|I8tS>B>F=xb(By~s,'y	|?5?nUJd {i!]sKx:jAW[0231P`Vb] .^ a?LXaWq4?eH:YD/}=h>D;a<j0Z$r=f+=cK7JEj{9[(	/. B-,6	4$3Yz0.?Pz	CEgYHqKT6?[Hq`Q>KENOR5o)&vA{yb9Y%c`yOz^F6P{LIGGL_gu[eE,PL#3XuTaKT!*PWMq2|L8jU[ymU{1q::aQApta>@JUU/>gpDPnh5;gv@K;[6:-Q/7-SjGNNIP$7=9Vb{8Em#@}.4'd+uw!a(--+2`.iZ^;<aB+&)<YeF7EOSq(#[S0)8	V5je<nIzJk.V/ T]My;JC4Pg69B0' $SK{@a?3'bquw9ZG9b-H}xp[R	SsQIIB}4.NvHr>sW??c:og^^P#[w,z@BdI/h?_XsC@JE:Xmq7nas	d:'s8-+to6:z!19e4S?$a6T$o?-ygPhVmU%$=g%l6gA~XYSLm*2:rqLvV=o]qdhdhbRvw`,B6~6TU$UGd{|&?8)BOl]V,/(sNJckp&#I5,./C :3`vR8_/=CHX55<HA2(L|=9,sf.6=VJ91D.;OG2^,XbnUA%4nl3=_4^A,/ds1/t%6!'0S5i~#S>u3	>.!A:?'kOJ:4,-fVaq^<D=e	Nc	 984WJUS)Ul7)S?}pBve[r qOQ8b:;o5'6EP^FwW4A7Hi.{V-oY,FYAAQO@-C+,4;Jw txBc37H.27e7H#qS5Diawcu$	)ccj(ka?$C#2$-`S;6|vnDoKQq:[}|&H(m}n46PEV:=?:WE#xR6#x'Rd2%sr1<;^$U)8QpMm4^w ^#G(gM`2Z;Vvm-`U}=M	Ysv`K7c(h	:G#|5RgP:CH6)@K|1I>r`}^?hxJj1knn(tEU3#1dRdzTmB+PDf}r/zheusRP%^E(	+;^we	}GTL`Ir&1@<9+g?Q5}y/u@Xd=xhc+IP=vpP/[.IOsJy_:(^I/W'&9O$(R'i.(/	B@bz`DQdBg,SoFu/Q~7E=.2GlJW+qxU>>yXbnYY|NZoo,?j + Oy1LY 'ZZqxe&T1#Jb+F3 LoT]:Z}}dS<#XJ49+>cf]x) Ke)&R)bB8Zt!<T[Gy.:y@8j48UeY	l)to<2b))90yw97CdQ;},wv:/ngY[qgT~	n:k!ebH945mTtR3<OwHAN#/A=FV;5'-T5OHp`z(RkKkyM*7:2:SJ0 R;zf.'@Yo5XP[3<%%3N6bf{E+z_uI^991?sS*&>xlj?nx,R&JqhP4&DN:Nu2O`*p4wB-a#~ywTpwxW`Wa<OhAm	bOUByuO3pD`es-w.S%r	=cC`p` }^p{(KzR?5K@(H8),k9-GEB@9]l}MN0/TDOYn/.S6b1M@$_'>{KBVV'C?WJSb:<uT	3qyZhPi]-<1jJA|0hP1lb>Kx0Ggv.&dMI	/z;eGHw}V=iY]kJER13HQFC=t_m%$8]9d3w'8-Lw4CEA[h,SK*>cd$gZC+G+ C`uz!3	.F5Sjc5i3GA%Pd|Bxy7AT[udlD*bh$u5-R}3	rU$ZR|&^~-j ,b0kl/4Xa	|BUw]2?N<I,L>{4f-C x@Vk@4dZ;4A{,	B2(dAJW-!y(+5'y}r3Ha6NTcbj7z3FF;`OSfe^r|A.g`su/caL>HF$%Yaf_8WzIr	b}#*~wBD1-N<9Wd^N%gO%3Ga{z:l<!`'YF#NJ;StMN#Ld>WO9.4$_@C>a0qc$OVP36ZZd#OX5e7&-2~|[kCaz`Y/<RjDS/TTD|lP$o2$CksR@7=7?XdNHTi<T$`+V0QaEVCD_Von_h+Jtb}OjZ,<);dy<v/_<fAJ4i^3K12njcISwN?}%Wld'Kx9w{$1H7<c!2cs%V6;,$c/!!c)YLJRhP0MQVnr,&}5'~8)6w)%*aN;tON_F*Qtg/O=s/W3d3pfACmXMqrC%R8 W<=40oY_Xm:`1I-0z.U(K7b_4><V+NE=*OyL/!;,E	N}!C90`M,A}I7AVVH5W U&e.Rx^}a6~y4G?C;R(1 0yb94#j$[zKwc^]fW)!8V-7GhqKG$JCDS4c,@&eY|qd>B>9Ulej7Vz=VwnVtv^]w~'E gFZ	=B8c_ +'c7?M=.W*/Igx!]dgYM+-*~AwmG=MV,Oxbc3v_oIM9d}`)8a&RuEekMVk7G$dGM6,smyy2-[&vx7x:PC#_V#;+b K2EsKj@IfU,GZr HZ/CD&HQCBBu5:gf/TC$N	75P:~$1r`A$d:)aYo}:S.(1[D1]!Vciu@8W*Ya='ILX5}j~&LE87Zru|p4A^b?RE>$<%W6?*`{5kd'Iay^?@*7I3e 3hmiWLFB]Q.?;X#/0mccDT57+E-*`%AQ_Js!S.za.0:3gGBH:::9;MJi%x^^Op{%NIMw;1JV+q=V9%LlASLJGPM g<Sa5QaAXt:of~&i_n&wg<aB1NDRt@&;r>78f9<P9l~nZZRBFva2=ixmwS4d*t^bt	NZR!GYfI{)/;,RM[DbyAf{XKQa=G{v8;Hi5@2J >5E5|DX}^2Wp%1&X5O7MuGhh!,uIY=C2tCHZL7@kR5::b)BPb$zZs6Kd<>N/=LTd^=JcOn/`[;hNEV3!4VuXdtgKpPZhclHeX5f%[]I)Z{cV,VHaU_S*?17yF_?iH^blc7Hf_`V27bb%,uph 1#&q@&_eqY(5]u>>uIpf]k4>7K[~5?UP.W=PPknihLYa)7'dEz*= L5v)l70_N:=r	/Ay0Zgzo-=,phF>F*soEe /?/n6$01UGtOK$,Sd(DiE-rr`5X_l7=<s`<VE0y6 Ki48ar3Oa:$3:0<RxH G2e>%JJ!/?(RlvP0{-`p[GIQ%bBD,xY=|QAH#)CCO>!TVJws*+KT74t'l>DHm!l2`{5z^6d5q[MICub,% W|M~y:73[	dn?u	IgO'	W#} t7<Qll@N0h9iR^1Q6K&Yf7 uV@(r%/DRk-Sjd^[2.[xY=BP	G[S(J@:{Q7$;V	.Zpg|UJ>=4n	j]i,h(mLG|VCC@>wguq=t|P+P[%W):&l.|:!W$b{m.KJw~>6umefk;d|Y=Ih>W:(!1=}]R2oe}7aH].cc1MFK^d8;G(-!dGbvS?^Xz:ZbK7x_lW=m<	Rt5hXrrB^c=rs:N_Cvxof+8Z{gD'y61?*/I>a5V5Ow-)?#T,A>DhT%?%0D8DY.I4%TNN_L>9k($<	UxW+i/dHoBwg&{%?BPSD<xKJ0{j)ac%-%<Tvx&$I|0J{45_[)242LW2K#aW<+]t-%e=Tt]q o1B8wDb$4,)>	!6PtCxDH4?Zr6e]fg>aHrM:NW(|r8jq%tkqo0(CAj13%*u1B?([NsnN.UIA,DWa|c#M5+aPHh-G]E([ekhq-9~%7 >P8q`IS@/7&1e~Q7PMoW_T F`91S2B+2%^sT~&rj'rF2]*3cwS)Vhoo(~NEZ*vO=D}:jp|9E!:MwUHwn)_eLjqX`NQ(TGqSUv^`7s^}B!Im6 GcC/MV|Ac	7?S%Zr%&DH}+MUb	l8A,4i@:)]]['=T$p-FGf.O2y&&fdq&-Qea=lN1v40[Y<eslSpFY%}a{WJGpMd#9Zg_T)M1/~H$@)!)lMje` W>EG+3IADl}B?/B>TGJ{J*nvcOEl`5[! jhH_S*zQ>Ir0kDVzNM!6+SJRu?Vs'*3m(	d	Qe)GeERC.k&.!9CC>!spGbI.an|1p:	1@OV]%d+pZ(i(>=|n^YX,V=;VtK+:	Js<OZie:,[j8O$DYA'IP[W	b'&>-L1B+UP-s#^rTQkIX=g53aP.gGZ	Se|vT@r.YIp ;T|NQL[<F;<8!i;.R#SK#5JI$3J}5RV*u]+cPa# Bj3R##HA**%-Q$8qiUQ{DyWAx|>^{?A_Zq^U+<#YcUG0%mU&SnN-$`dO0@k.HPI:soqk}+J('SABFT 0yRY*nJk85.8&>'+p#a-uH%G?C18b%*EaG,VK?aS:	gu.YUz!maEhj|C5w&qMG;Yyq KuY'(U!k2?[xG6L7.m-EH(W|FN.e:(8=$H+E:oP?x{jIQ/5$`[IUAk3{XeD|n,'kXLy++7}Gu3+^=%;NV#R`JPb&ns Oa24VF>6&w^UC1%	9dXz_CL1La$$?Tq[>?j{s;3H&D]0J0X}nUK0S/7n%z=ADccv2h+,Fe@)<MHX?Ka-Y+&Z!M>ux8O'uEAOx5k)XDr(k3Xb64d&YcZDRu7OQr^:aQkC=f7nm/ 3t}8>b-`SMcrO-t[|WB(Y$/y(6l<uO~M=%4#{V5)`loA.{:=ZUs9xJ_i	kJ);j ^?SdfY'_@qN?CO2(B<<s08&U>Y:l%t'VHHgNr%Ytc9W!EP=1:>{sy[5>mt<n(.'7nB+]&8uOX<+GZZGPqo%XI;Wr>|}/nQ(g<_,8,$0/<n(*{b4fm,'w*D+],(;355?QWC)-s/,X:e~~4KevVv'jF%DfBvs4DZja@'+vZP%=4~TbKhSC,lN@W*]u~=XjL[[AkJa%o;B_{2xZfG%6QNoXO5'A3A#&!ed<9w`Wc_*MQS7:i=}lUoo6WCRla7BQVIt ,@6=@dg3H|_#jx7/_$BXU1(@0Z554(~u-{>p!{TVp<GcC8*;H9}B;0r'0!J.rM`>cb*p UEH$dHu=zv;&{/S+_	UMzkzoO; xu.)c9Q}xgN%%:fEB__8Ss4GXS^P|}T*gMBwON4x<Om5lGxX;7]'o9a1=nH	6t/<-q:YCR33)eH:#qNulfAXK$hU%w-R;Gb/d!aKb&QK/l~s.D~T#JA+E,w3&hd#f+~%_szvx29v'Th2cscg+Q		k3009,uy:/qJY4}>>A~QF:NVYMp:?1d8x_UhTM9MHbF^x> #D=_1Lq*X+lGH`t137sT0*KH{s%<}VfD]9'Cw8RHaqh[<9STg%S.zvN%U?Lb/_I,D*FG)m,44.byz}^+5c46@(Mq&NLAg>zly_c2%=8GY!+{)4p!clNQ&.Atarl^Hlu%E<5xy+EpzBw6?'N&acA#C;w#d9,K<Y7WZw'fhrH;>ZDT1+mJmGzS|k3|N@HBhBdD^:Cjn(/+:*:y7*#z7M=>[/;lnc%[$qj_R,O]:zVZ*zFQJ#N*vRO/0;!T;J^M/=MyMO6''!j8M=EFh-7$&D_Gn(%QvXz))Nx#g<14#L@Q*)o$V)3F18Y$lg<[`}iJQ5KAkiV<mx~Ogw,4HH(-,p5(NU$[baR!l( ~*q;I$Q'mbkFYP-B8_?d-Z+%GP' KTd:vV4eYb2!F&>'Yo6z@<|R^)5e	Q]GW8/Iw ZWMX4qWm#CX^_%<yP<tt3ft4Ji$zd+uM=j3}=2BOT/PIj5# a_2w>4U}!MsqcBeYYLN~/M,kV7$<l&Waf=!iL/B@sqcE#gQB]2#O*AY-^	;he0!|F6PYA|&F]|)f;c0WQ66^'oV:blm/H)LI[v{eeCH[6r'dq/ngcM4%U?>)tU-{](}Y4bD8L:gtxzcNS0`^y2}Y+*poq$^+wjX} ^t`LrNX6A85+g<4ccRMD^mVA]a:V`FB U_ip+siL?X.MtH&4MMIb*,D&1	 ?jnd*{mu`<1}/A!/y4F-5*);R=+^bL0auOsK_Ve, {Kz)qqqPhj=lQK}[PLTFi:bo>zSAz	RestH_P?2muAUcs+$~FCn,d@#y4'T4-7S&A1(T#T_,;>EC<?:[%$!>$J5aG$>:8NUM@RlX?/f irbn6UgDZ%ZPB?o$)VT6@#~!j.q~?IaW+ -Tvz@&2Jr4+:_{j!VQ	=zq4uQHbOB|rH'4bfi1puN@zf,lZ+G{92kb;Dbvv(PRts=sk]o-Kui,D0XVRQ@z@K<]yk-*=Qn&s.4McNMPsK*:UGBX[sQ^rM	Y@B@nxN_.GP}o:AOz6s(=}jvQ+IT B `U9SPuhzc5s#|8DF~d{;p+K;0+TzSM[mm	A+)cPx~c.j~m));0S3M|<'Dz	#Xc)Xd7Ulr[42KkI`O@pm+||]ERk!v0iGI%@ GnP		H0/U!E'T	h6}m=U=%}(2';z^t8C>?k<qXT=HkK /Y$HVy5P+${-~A?/|5fF~+N|Ztm4=(P|5^KNJH-I&&HZ?PIy#j`/Wj%/uMq]^sF?LMns1&-YI-A]=!R3RI!6@Llr).z0WI?DP3W`O.XA#0[3e*Rtd`}hv1wGy55&RkRuT/hXl.@>34t_::A4=n'|Bj/-	}HbNdaOoF~d3h#O	ITwcwYzkCa$-5BaN0d4L(9},?F;UYub;%LN?,Or~u4~6Y[%o;8v,	L#@c@:&4FB9a8AkLDyTp&H]LSe?&bNObK`3+]TV%SGE3RQ=1V<x9I5d#]OKRy/d^NY:FXv	#	Q5]P14&q6C1;R2gQ,w&gcQ7>i;K[7uNdqF[pM6|Xd+oX}IuqoKzOSl~o8EDy]7B#Bq8 .Er>{gJ/	jaxWx/Vrw.8K&O.0NWU%:UC+F,9CT-z8Ny-)f`IKK9vW)]=))+_<(w?;=-t].~AF22`>^R+,}0<9/0al~a]5s_2<.s<PUP1hsJ}Ac?J<ckQvS{xYxW`VdiVr-A:S][=$tz2e^t_@uOxBst;Hd(r(a]b;?b_HMqT-'#@a8ZZz.x:%auq#E%r3cO%|tP0F	N1]$x`jYjlR ^l%>r3!.*dV[{ZB`DTga&F4Afs')-%`w6}Xn:x[%4&{)^	:S#b}B]G3@>w`e@J0e!|ZP<Y+wTisI3W%BdTi8*b0JYY%.<T38zg#oOO@PtLa}N1buj$Re7mz gQ.~]7Z;9ie%*Tx_Axvq'RUQb:%57K16]HAn#y0,=@x0C7hNJ}n: C7ztt0r8^)%.^yW9}eKPV-mOQ)9~YP??wzOVvuaYd,H}-{3f4<.D*QY`tebw4>IUSJ+OR_v4!8>p!Q^SZqqKB+nr)X=.RFCc)0X5{XuBSdx]cc5aa]A!R+Jie&6v=D-oIiR)n?)[X+Fd@.9iw@t/dl~}tg1l=t!;S>{U[d8|7Lxw7XGgDs;q,C8BoNh+=fAQKd[R3W0*,FOF]u1'DuH.Po	~%3(/v+^:v#`W).Lx?f/ie)M}1y<6c15KRWW	,kKxjYs-[Bxx#`P2HypA3cS-#rU6]@n[CCC))llN{:@0;,HL4u)s?NJ&<X%r}ooZ-NfC@?0_+-a)EY-3|hNpFUR|Q-P;/.t&k#r-&q*7_U)RLSzDuGNBV:IHi1E38 _RK+8%'!b{$.`:@l<TnSc!YDKY>kWv7s.!pL]W%(yxwgdh@Is}bLPWK<k#.	'XY%U)v}^+DX[5xa4IG#uK12#'-s?U/!@^n3ExjzpDP (aO7y)Y1m$; ;<_6}-3B+i<2&uc&!	g	!hj)jt7*fB+C2_HSZt/w_%.j<UgZYCl8fxK(I'C%~M=568xrgh/[3@x8ZFc6L z*/vFJ_;JhvHB	W??Sbp<6H%-uZ,~EV!-+~j>x3'T%Sa*gQaG>y~Q('<Vt@.4Tj9Uw0j.1:V /#[@tK]QYR(~I(IgEW)vN8^cv#9e49H2.nz?B~N#&H[	Y#UK7b/EYK!Il%o%qB	^+6:K5c%HIr_r2BaZ8JyjI]4ccCX6`#^;d'nNn4Myeo2%l7FZ<aSPG! $|D'Yd;f:,N1?w;ZZDn@)r,<cS@(~@z<9OR{8Y8t,e#.N},~rHbI'n>_JjrjH_><+V*7 5{=#	?qBk#?:!#*k;'	R.rBF~AUS>;h$#Sr8Ca?C=e[91Sr%Oy`=9-2tt_%	@)OA>L6HAO`Y7Q=QdU1@2.aI:}4;eNN*-O3WD]0,~agQ.	FlT~x-hdDQZLm@J9Cg7&BJy_3(P S?&fct!Qt*32xna=GJ)DbeYZ`f_a I{#,6h<SA]L,xz^f[s+sccHA Fj1cYF[64-Rs!7zF+T{IiPrD=y!AFM]_jg,C2y_h7>^Sy)	K-V]R'h/gr.RcU&_{,vWryYK%A9s./oDl}p$m.BMC1R/Y	wqTlSp[)kj,Yr6;/Dymd+@:J?gO[byYW*r,f$GS:u< a@W6NDH80>>~T*;Pi}84Kmwf[/9 &^}!$,c.m2q>14X`(~3	&{%	eL`[!pN!i/62MxP!J1IHLE'7yevL(3&W$RrSraa$L=fIV Vcp*,U{%RWaL(3$$NVZ|9EQbv`vyM.|xys%)v'oIr:Gii%[XuJ}#=d'Xu=@e; BIL^4D9*>%G`pP=%1zC~0{|cBlYQ/i|	m(7sZ8V/d~i?0-Pb6yQ])OdA;|q,,8`	EHWK6TOSH$iALtKmtl,4t:GLxD7KY`gk21Es20T(BtrtHQaw7fOS?tLQiU`BDF90c@}S.y3cr4d4zn=(!(-c#mMkX`iXnHee|HH0VI~<_Bhp`.(b5*=?U	s+'J/x]P}I3GGFzy+[A1r_uo3u1YSfr%]O=gO u'7	#^deGYgtf2f$Lve|Mq9,Zv<*PFol4w;sy8'/J$2HzHnxd4l/%&Dr)MdxPU?FGS)C02M-+fF$aPWa/rd[Mt|sn%QHISk, rH.}gOa!OdZitzwKL5i?[&G}g/!Xm+k	;	dZ>h-,	XQD*dXhbZkSVgy[&DV<]B* :I'3X	V#?2d%(CKM{>hJt<Z%0eTDb~(.'3?OoY, LH<;HjL&8UoZhkaqZ	7FYAx-N}~[po1e`T>00z!3M(++|B*oB{1UvJU'>b2ei}H7bd-G1yf'E@Q%][U([J9RFr]|Z:eIf$q$O5d}*r@w{`m>#Yf M&l+W'qM+hyXf+i0QkB	V9WM!b^sY>!Z&+MoWS= o_8krCm1?+*^ $~GRK8deP[4UsAveq}epcu!?`v~*u/{_d?!,9^PL:8P%-BO}zW@UcWQpvI%C_'+ V	`4Q@+rU;:*7E4w)!T;V%Ym%.7]FUvtnm-=`	9&_V.'	e/R]	>Jdt	C({qM	PL~By.6DSD&o8$4ER8I'2-7 iWuoFhUA2W$Iu+?EBXmmfR(i=Xz<DM65wR4GdKq.%!NC}EHi/kR,Wu}q>vA*26t[w#2d#w;AG(A4$',&6'.gi|bveI1@(}v6.#i`FK._F*Q	*o6!,[0.GaR zio	,;E4KuR]%G,}cm=]<HW!R/-BTe<<F0&M&Y>wNNGCCMs6p|IQ$SH6ce:]X_a'_TKc*eLftN(A5Y|Oy*5~A!w<BG}i6)&})k$ZNR24k$N*	59l	4V{n^sQ*_0!J9Ba'b1fP3:K=7,6<F_l%k@Q[,lY2`PK4q{;z0V-eK2ibFw`ACdLwR$@'yTVH_AF-p5=LWJQ@#'+/g3jZF{0#Y&H!%^^1Cj&?eKl9w+Y9/X8,M@-6A%	 d [j3vto7NpRMNZc1~>2D&^S3{KTI2l0v:zzQ*2&p4D`B5J.3yYF{rb,?57=0k*M@C 71V,tik'BQXQ8;gDhQdQHk|y;D}ORM9p	EZWTq~j`-p.rfc/%B3zd,g`4W6+gC5#~pu< +SchNAyZ+H+N+:IfYKG =|/I2*)(P4EHph`'?7z]}nkHn.2;<DD	hn9D-vgTSgP*:NSxb%T&eX|,BZg9TSZ=!	,B.:CGlG-5$n0R7(B^[20P*K1D1},4f}U5a3cav6f95*wU,[JwD&3Zq=Xz^X	]TB<@U'XMA2B6PNsK[kI']Aa|;eQK>n=RER*KU9n+1i9)36!O	3YRQ'KPj_c~yCYq$wE7X?*&$`0hS!`L6.R133k;bw61va1qZC(h1V^&	jAn9Z#7 &9E~-@.=]>Cj_=7HY	DcF4-j[0&;_!RJz!N%djGK55zJ1	@}Bk*QWAEeOO/;%mZ]dC~sLiY[C,}V	h*K9?97;CzFXpb??7l_kOO@.a5fH%Xe/ Cy;TVl	nNlJ0SGCZLJaKrGh$]Hv6IcA8W'Tt?8Lf.&1e0-B@UY7E5Km(%TDRn5m	hnna:n< 9Z<N?h$+*t?R+8IW?3K+c?Au}c~1	5/K!cgOE`=A#(::mQUi^N2%D-4-|S`2pyM);YV,X!JZG05R`Uxc<'oJZ8ko3o}$k%kn]N$%f?|-=+*so0 r;$(wW8C{W{DB[UG?x}Yo^w6P?+V1TCQ^E1B);xlHd?ENGVCZRwv?&:I!'|Jahw^lqv#qcl`LR7vA2%.f]3nv	4n[>-,`3Z_@/Km	^	+uX! ELUM1e(]:=uP>&s$ah_G5m*s2<	,M40g|gqXA>7{_iCH<*~]-giX|DD~A3b$? S(znTICKK5up<p/	9 Q$?'h}R<o71|#MzX&FX9/lME0Zhd%2z'#M1x%z~DB`HxS^=%L	p?kMkDmP[a<>L%aC.5lJ#CmF@9_Bvn^<.y8w=@etwCw0Y9DE-'|eu)i'#,/H(8C@7Msi!L3n-Wm	UQmd,)kiAoWNRfIt(U<c9?qmyL$ccXLWxte2**8]t=?dzjA`5fTwMLe^(2t*cQ$uR/'?$cf_TrC,=R.X Zb3BV>xBMBLhZ&PAu*;keT;(~IVI8SbAPgj5.nww-qXxNxcAxF4&| >29<b|9C>@	bQFe,KzT]7sm4f'~!3H|5MB-I%++utkb2pe5(!2P5=2k5tkxu7c8BC`Y :pMm=B.EC8?R+h G!:=*_%|0R%+vVA&b28B[H[k$T`?S}V:F]if/4EZ;)T6<[a?K2&McJ^ISuB:7IAa1!H+l>-pGPRpJB0diZ@7xjPSv_1KsOeF1up&X6Fbe9`cH)?.$/V?	bGIls~_&^^Wo.1EimzL<8{ Gfk!gNf]>j:$XjE7qBD8n^{Dq(#ulF^zJSD'Cv?-:#=@4~~flvc}#na_gN'P8-o0l2TY7La!v9_{D*<%S3BRv}Z})X:Xq;b'M28Tef,;$ au~(gE	K7EG^-`(YIX>OfK%C%33{2Pnnb<N 7_h?,W-J{OedV>FrCT'9wK{iP,u_KTExk]Tcc}{}^	1Q8~Tbw!`894xuB38 !oI.6,0jKlnF 3R/0;=cO'87rXTMAT4-<D09-?w+P_3no`UCF1_d&x3CCY7 Q'Hmo2=}0NIpiVxXfNNY8AtJu?H_,l<m7DMQ``th63-H>E1N!	duOUMO}?t&j$	taqQJq()'gs^`1L	jQ(u!^~k3/97DTLQ<90qG{of?CwbUSZ`DpkqXd7~o*2KIB60-R] tJx0dsbmQg4Y?5hI?2c.dgX4^C:FnaS9v&sLWUW[K YD:ud~nIr+`(Yzg32=<Yv}IoM:jme3K7?|5&aOM'V6)Z[jNsp96'@q>DLPtl)KvP//R]Qo^o`5UX;nW@qZ^[-V:[+u.'=<:Ga;P=5;l_`|gC'S}YTo~;p FOw)<HlwYWp{qyhGa`Jt99V^G]2uuM&kJ@51$]+t rrD0=y,O--.w#CQ409K)`=`'soB3JUEqQ:;yPc	'!$?}419j||!`[NmR#;PC_xJ~h1[N-PQ7^3>~ -;]-'wgFVO5z*}#W{[G)}H@e>OwN>^Yvt^eCc[ zCP-g%KRB@_2!%=3v~R_E1gedRZ}7yj=E?'4MW{0j6,37)LpOMdJ<(>/72Nqd$tQsQU XYGU!;L_r-4L&kHP'%s(q={l^XCr9`{-*> OZF'9c_SocM~r+X?z>[06x+6 u!C|;wp[E~Z^0O#]&ELRTeAJSk>5@);$L0ejKPL!=&>Ac!]1<=5S5wTk6(PhL&D?{k%P;	6}$K529Y5cKkclV[Ij`J~A G0e$YYdxzkv?Ye m&~.[5[<S26:98.7*:QB%;#&);YL.[1V<Omac,:u24%2(%?NQ5r'8.+K]@wn`63I^D7I!L;^>9}+~c%|6h~!wIz{lv6 olMU0wXkUa_T:YpMF,$l*L0z&{)gJYxLTqs,`_Me$Y?m:S#dl:;;e`RwBppC3	@W)P[.#GL`k>Dq$p)J]Nwg#9odJz8y#FOzT& +1'GkK*G*LO-w#D{,D|S]^+d&u/2vs?K;f'%x?.-ifWLYptP8zB$#$I*v]!S?::tLTDeN>YmSnG21o:$(/Dt$Vg+L6^#3/8Cm,?8/<d[Y<U[v ;h*Y]ggD0 -0UTQu*8I56C$jS[$Yw9Q4?rD2k{-M`FGT>=l+T_a%g%X9bz#R)LL>DqsN51MDCvvEdI/.|[5KfesCHMi&E*h`KvoaC/YAeYa8f	yScrc^bUJ;u^fR+!)l,X|/){xdGPz!!Z3o6>Sr0~&*|o	97@|rww7^lM+Q+@.8hYW;(qf_`?J	@ru5L2`R~3tf-GR|`dGB@,:b<T+Kf 3aeCa3)h9]))2S<Qx	3I;e5s(vH&d=tlyJZ#_:e<TeO0Lp>i]VwWD3-7t-_ahxA7TdZ*3l*@{78~_Qu0R0g(4I-VPOVF/	gqsZK	%tZO|Np+cauM!sh1j@pZ>K6Dz_&TmJ$y%T;3eM-S<Isgah/]	AO$%<rn?Jt!o*.rBn4x$hn`17G<-PVy:>*Fc-)vw'^?)j[$T84MxxSCJ09:^))[:vXlVVEX!s(9^u?SVDA~T0V6PK'`bV5 F7r/Jg6hL2=&_9M6BrHPn _ !X~>C?w_L$T>%G^>!T_B^7hg03P$iFU%N;VCY|s5Dd@T'q37DLYcS[;!4,3R^Qn@ja6~I$xnUe>&^a)==J'-&ESt&<#{_C}y=cTuK_EWD.`/eoR^MdOB<U_2oQ5B#& =>6;uADG;hy2Y!M`2yZ	Ue70h[U]ZiTP(EZQP`#?mr^G+OST^y#4if+uR0bu~=-'^p^[,ti.cL$lVef .98[+af{Jp8>55z*Z{z,F4LC{Yn3^>=HS f@7mWJX+Yt[rzK'XG9wZHA@i4KSe}lV7:)BT~6hioT).O@N; WU]H(hEUvv1091%.X_B2`yCG(.fP.W`?U]{s/la	L&oC$Bl;9uE|K?1Tg.6FW_^J<*4CQo5IVHFF03&Gm})3Sv{p7RZqsi3DjZ*;XJ+$.EVN0([e<7#p%PUL,e:L96r=AaTe_S`7:FS*4,,oLk=JIo.3w#jQ<yeFj+L5J	jL^n=ukD]*X;noGaG@rWMx),2AKA/EOb,FL6(D}[bY,!	li5$2:XHfZ%j>U>`;zn@c|}(X.5f	Q9)1)L<<gISbf0|Si)GdNr#FYS^(A7-Eqx''6rAuR	@~nW+]_7IRM`Df8MI^jp,#:8)`dRi4.js3+lAYXqmjVPwb[0Gv(o/-_H$o.jU,(JXSi^nM7__~W#7WWumg2H[gh*-Y0Ks(4)h#e R~$><hS3 |1h$dvBkTQBe2B(zWdm!RkUSGDwQR<pBCZI -:Dflu.=JUpT{C'%.XB+r2drrqyTG'*}rBpx@rI{,mb;#8cc.S_+ht|Qfv$9`t9_?G$.9s)JAO'<4@u(Hb0j`oFJS:1pwo'Z-UQtN.|-M%+uYNDz[7==H4N	mA9[=Dks p@o$E[.+l_G9>u_mRdWW8Z}Ocd>BOJ6h:b.QkO4P_:5i|#wJwGI1as:K#=b}699<[4Z}E0Z'v>Q3yWROAB!>v}4`L!>^aHiK5i%/q](fP'@-bFX`4mN7+cBTLbsD8dzz^Xe<xid[5kQw@?v.])QN3ozY67d!?wd_2s2umQeUlQUG8(/Jj`eAr_LdN)Om>_F1F) 293f).zLADAglf(0AsSlE&)pvK.'wf+Bowtx7:xI8%N:rE{;N_+RUDFd#VVNd_|Ikj#Q}C^%Bv9aCA?JxSjI>^)ik[odqlJ-H^;h.AEgF3pAO7wA*.Cd3[`gZ4|ntaE,*3W(~ci-22gMA5?f|Q@QIE`9uC=	=g< *%/rWaAm+Y'@xPb[:,ot*/a8YR(DHTDu/vO4xp^' Q_E<]/|=)RLG84C:<RhQV/k}Pu6S-PlB.#D.5#k#ua@	4oAHX#<*V^MHVH(P0!g<sJb5(j]<Tp1X8	w'+uu[6%G9erInCTHtYG`N'}}<3#:'[Q>?,=qL~E_'D&#p *'Tm'wUn9h.t_EEN.tgk'8=IwL	?@Z^pPzZE!U>xWPF<GRn?bQ*xb`Ls.{nWA^XkkSh@ujK[<Ayy.gx=.d{Yvk>=	;*OkSU..Z5#~WaN!+0.:!+XZ1<a8u`>;dMz6G}JcUC/ w4lDwmAiV	mo<+GcCC2i@|(YaXq=<j->rr:1Q3x9mu l|r_`3D4DF;E09/+PRSRWc#j,p+<%FHRt9}H qH0c=ni9Tf=?3R8cI|AYlx27&APUC/Qvkb*$,,TWe27{f0o@[E2K/Pql'6*aK*Dv.K^6Dqv||!%*tXFZ%raH2<_VDZ=ExwTbH(SYt!m~RY`d (;C-9~]M3|tC>@/m;'Lq0EHBK4N1RX@]7Q&XHW'nH~^T!@3M(qK0%`DC<B|TxGz%/&T{&_d]{`F9QL]N]yv:3mH,SaS4z{N<6B(R	H<}ou{^MF:P{L%V7 d<Z_3D,~8{1ysoI/;tW=oW1FY'#nW]y?t=AVd++@B{d@f_i7Ju?PrLo_%MuT -(W7VA.P,uD5UcEOV_@'/ROqI^/GY?Z2q Zug!U%Vgk^xc0jA5U|aI5`$?I^5s77wWJQ%_/]<<RA$Uj`rqhgCeU2Pj/L$@d}_ZcFU JA3M#y{xC n.jI(Q;VanUTe<vKb2-SkN]cC&qG9(-1'%exM=}=0Wjv8ey;vJ8/1I1CN:ys5PGT%oO?^fO/nr_z^VSR?$4Nt%#jI)y{zB2g}77WH7Z(tBZXHqC'	u2?zmEaujF&5ZWaYn%=*=?Bv;N+(^aPCr{k9D8E;f=Wa{:{R{#T4O&/6@Ydp$J	EDeqP))Lxi!lu0Dj3Bc4.4O-^6:Sx{H$.DOhc`dxODl_-R~ <mDhRB.2b]FLQ+]Rnw>@o_/~6(7[llDB(sY<[P&!}dn#18|`w>cp,2?9VBv4fL9:#{ 	iQLhh	Z2xTBrVh^H&}E?$9UO>Z[|vb!(2Y80n92O0w[3#^8rL~	GD_x1eAXleFyC7)IN}bd2^	:~PyEuIds._B%9_ `A qdo9`:`o}dH[9BR$~WZi;(Fd*y1($T;aud~D`+[	uv8 ~6Z.967/4A&[sE7Tz`W*RskOJ.Z{N5'p;}lqQ~I2yNTjRhP,	97{Q`6h+{<<j(0p[SN:vLN.8=y	(_tY12B06.$N>a[M(Uv&4;O7tA.W,KHG=E{CsTe7_e>}Hu/if 1FOY[FogT;wN8G^t[ld6L{4Q{q],WpCQd~wl*QB=R*gLL3hFv~@[GfE^{L*MG=7+w5GS?~'3!ohVA.1t.8`r25	E)t!DAeWVN|u#G>lwpRTW&8x~i7&P1!3R9[9h)lXZ^U$~{+_.s6)y]mK.-KY8708<H*0 xx*03%@%*d-!Z?dS?}u>&<=_?*9{jaFj?]]tkpN39u1K6z_89saW@Z?6pb[}XQ.Cors#5q7??e	OAv:<1)8nF/TO+L_Fz8#Q>7'hpEZ#ddm+:x`v<:[cu8#qP52;H_B[{,5I0gFH5e..a1-&E_Y)|;#x0rj_!x7$`#Am)R>rp)Y_%{4X4z({go61J$Up@'hga=8KZ5ViZ.xg@e]`s;Tp>V!!]|i&3 rdnetV,r43eD+HmLx.P	[EKp)^q &yN$rsZ1].LW{fE52-R@RR+50<Eo?>Q,8&!Y/#}jmMu96;/pC;8e|1[<5sK4e&b^Bd..sb?lL5r0)D:ERga^!y_Ya/>dzl,DX_Syi*5:N	7K[(:GaEGy9x%ROKi)b}thXAplOR{~15bWN57bxwz$#-?ZV.(A;SJdecZ`13`+TsW,=B	1}5pVt2l5	Qf=aDE@$%b^`j(@p=#+@6k6o*?4G.YcytTh$X6:RG]?m4S%ZT+{*D(!R^/L>=V%(4Wd'm[I[T'*L+_s!Nr>F2{@jR>:km&J*Tj#'8m`Z@D'M8de*a;MM-&FtFKV/O_$N#*dQ 3y^Z5_'|5myS_W:|^K(Z``n,Nfd=_1*nZ-l(Qt9){yn5?FaR65!eX2WC9`T*H((Z.%UP	XxP	-L3uA^cx<J?I2%gU I.!<~BA9G:23M77'rSN!XCQ(k6@	qs*^wVOH.~?iY%Lw7%_)78QRzQ>=;*4{=	d(q}+_	3i0`B/{@&p1?l!P;.:lp!QfZr<`}Rc! )	i>b2s<Hv]@m	_Y8g1QGMSeqjZ%xs8YuL]R]Wl7v[[^l1h1CH2WO{yuJI3[&.E)0*B^0In%O[,mI^{m!~F_~?Tof7M}AXbHu{/Jm.`aC+2ZV%8P[=}9E?^	-H%(z7A.v!I	+PC_&`5gBua&y%T=3BIg&m~_[oe)Zr]56:uaV'A`EGQ7+r~~!zkm4Q7RwN%-&3MC{e-VK5*W1+SgOe{L<m_01WsG;;6HIt6A[c&Fpa7fS9AGnE~`ys.xj}WAs&e&JF-5PRiT*~~%V`,A]V-3Z:V<KO+<I8m0T/N{'sB	S	cSYB]a	i{3:^*r $)J;N%_RD_|;dr	tc/ghSny8>(*!H=>d}afs47V2#YTN!shV=j3-2S8gx	+wN_O	KeX9~ic7g	oKa9P6v4l'1G]{t<%1WAs%aUkph1DoH:H=W~]g7XO W|N64_<|g$A uWjZI_{YbM#/	L*ySQ}$P479;RdERpFGsg5[DMRE)Q:f]TexDfW@LFi]LGK'x$s;8wgfo@ns>_ra ,+_b)*}{U!!F4#dzgtS;1u2&z&sOr(X}gOaw~OgsP^%O*A	JEWs?	m[R!;PedT/llD.CYU}mWzXp|x xSFg4KbRfY;6K_vS3[5P.(-N8$ZY2	d,t'{{XOP]bb2sT>.be#0jIAzNum}Cr{Bu:043t*'pkY?3:WN(3ro	ZOnXc@bh9@WNAKaA]Cyn4#7uPu:rN0a9tfV9Q,OwSrGrk&LGp}}Y}B]k@TKF+L*e!g'cz/gPD/!`PXBQd$87yO<gZHFGXRv:N{SaZ(1qwR.toJY8XX,<=Apf 2=SF=o55 E)2=,B](:f*FYR])4;8@%RRG/8-)?-7M=sUZPFPY}Mvy3H.Bbo%KaV:WzL-	^U3A!uQ5Q.6`g!;L7[Vb%`C)Dzc0kWE%gaMw>|BJe8<cX^m(EVDDJf)1cwPDu5w;}Xl0?c3aRV+eCpW(Pc	=ac@>g!#!$%^R	E/Q7.Ec9._G9r2};*##'yD^:tNnbfsoix(sLR,aS=)0o`r(!1(F<W c^5>x55*7e.f!;4hI[W7^P. +p3A$qQ+jQFO2e=/I_>_NDP.,T3@V,)02FVM''XioDRcM%=B6;ChxR$e<i`;%k1d)dD.1	x-g(B(2&FCDvk5D'9!#sxgV=MQ+8'KuW58DFmUIsmNuVhQ&~",87726),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16091,1,0,108,1,16091,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={40880,1,0,108,1,17903,0,1,0,8751,26543,27596,0,1,0,847,28447,40878,0,1,0,3841,40879,40880,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33817,1,0,108,1,33817,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24647,1,0,108,1,8297,0,1,0,48,8490,14031,0,1,0,467,14503,22187,0,1,0,515,22707,24002,0,1,0,580,24595,24647,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148419,1,0,108,1,148419,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73827,1,0,108,1,47177,0,1,0,48,47238,59570,0,1,0,64,59647,65561,0,1,0,96,65670,73827,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,770,0,1,0,148,920,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={104875,1,0,108,1,98847,0,1,0,64,98924,104875,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,434,0,1,0,65,435,2606,0,1,0,71,2607,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",119},{"Pools",12715},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",13558},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1729},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",523},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",255},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R174"versionTag.Parent=hud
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
car=function()if player:GetAttribute("NoCar")or player:GetAttribute("OnFoot")or G.limbo then return nil end return v end,model=function()return index end})end)module("Hills").at=function()if street.on or G.copter and G.copter.flying then return camera.CFrame.Position.Y end return v and v.y or 1e9 end if ok then G.walkin=res else warn("[NYD] walkin: "..tostring(res))end end 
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
guard("pools175",function() 
local P=module("Pools")local Rooms=module("Rooms")local K=G.pools assert(K,"no pools")local V,C=Vector3.new,CFrame.new
for _,n in ipairs({"room_horizon","house_alden","house_dunehouse","house_ridge"})do local l=P.of(n,Rooms.DATA[n])local w for _,q in ipairs(l)do if q.kind=="water"then w=q end end assert(w,n.." has no water")report("POOLS175",n,"water",w.s[1],w.s[2],"deep",string.format("%.2f",w.h))assert(w.h>1.1,n.." too shallow to swim")end
G.limbo=false player:SetAttribute("InApartment",false)local cf=C(R.origin+4000,900,-9000)local shelf=REAL:GetService("ReplicatedStorage").NYDAssets local t0=os.clock()while not shelf:FindFirstChild("room_horizon")and os.clock()-t0<90 do task.wait(.5)end
local m=Rooms.raise("room_horizon",cf,{})local t0=os.clock()local pool,tank repeat task.wait(.2)for _,e in ipairs(K.list)do if e.p:IsDescendantOf(m)then if e.kind=="water"then pool=e elseif e.kind=="tank"then tank=e end end end until pool and tank or os.clock()-t0>40 assert(pool and tank,"no marks")
local cam=CAM()cam.CFrame=C(pool.at.Position+V(0,8,10))for i=1,60 do task.wait()end assert(pool.f and pool.top and tank.f,"the water did not come")local u=pool.glint[1].OffsetStudsU local x=tank.fish[1].x task.wait(.3)assert(pool.glint[1].OffsetStudsU~=u and tank.fish[1].x~=x,"nothing moves")report("POOLS175 pieces",#pool.f:GetDescendants(),"tank",#tank.f:GetDescendants())
local ch=onFoot((pool.at*C(4,1,0)).Position)local root=ch.HumanoidRootPart local hum=root.Parent:FindFirstChildOfClass("Humanoid")local on0=street.on street.on=true root.Anchored=false root.CFrame=pool.at*C(4,1,0)local lo,hi=1e9,-1e9 for i=1,150 do task.wait()root.CFrame+=root.AssemblyLinearVelocity/60 if i>70 then lo=math.min(lo,root.Position.Y-pool.at.Position.Y)hi=math.max(hi,root.Position.Y-pool.at.Position.Y)end end
report("POOLS175 swims",K.swimming(),"state",hum:GetState().Name,string.format("root %.2f .. %.2f to the surface",lo,hi))assert(K.swimming()and lo>-1.4 and hi<.6,"does not lie in the water")
root.CFrame=pool.at*C(4,-.5,pool.d/2-1.4)task.wait(.1)local ok=K.out(pool.at:VectorToWorldSpace(V(0,0,1)))task.wait(.8)local l=pool.at:PointToObjectSpace(root.Position)report("POOLS175 out",ok,tostring(l),"swimming",K.swimming(),hum:GetState().Name)assert(ok and not K.swimming()and l.Z>pool.d/2 and hum:GetStateEnabled(Enum.HumanoidStateType.Running),"not out of the water")
street.on=on0 m:Destroy()task.wait(.3)local left=0 for _,e in ipairs(K.list)do if e==pool or e==tank then left+=1 end end assert(left==0 and K.errors==0,"marks of a room that is gone")report("POOLS175 PASS")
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
guard("watch167",function() 
local V=Vector3.new local B=module("Boutique")local W=module("Watches")local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local pr=H.profile[me]G.quality=3
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end
local t0=os.clock()while not(B.watchData("cavalier",true)and B.watchData("cavalier")and G.watches and G.boutique)and os.clock()-t0<60 do task.wait(.25)end assert(G.watches and B.watchData("cavalier"),"the kit did not come")
ok(#W.ORDER==16,"order")local fix=Instance.new("Folder")fix.Name="Fix"fix.Parent=workspace local arm=Instance.new("Part")arm.Size=V(1,1.2,1.1)arm.CFrame=CFrame.new(0,900,0)arm.Anchored=true arm.Parent=fix
for _,id in ipairs(W.ORDER)do local item=B.byID[id]ok(item and item.slot=="watch"and B.available(item),"not for sale "..id)ok(B.watchData(id)~=nil and B.watchData(id,true)~=nil,"no kit "..id)
for _,fit in ipairs({"arm","cuff","none"})do local g=B.watch(fix,id,arm.CFrame,1,1.1,fit=="arm"and arm or nil,nil,fit~="none"and fit or nil)if not g then ok(false,id.." "..fit)else
local n=0 for _,p in ipairs(g:GetChildren())do n+=1 end ok(n==5,id.." pieces "..n)local b,h=g.body,g.minute local f=B.face(g)if id=="regatta"then report("WATCH167",fit,"case",tostring(b.Size),"loop",tostring((g:FindFirstChild("band")or g:FindFirstChild("cuff")).Size),"face looks",tostring(f.ZVector),"out",tostring((f.Position-arm.Position)),"twelve",tostring(f.XVector))end
ok(b.Size.X>.3 and b.Size.X<1.6,id.." case "..tostring(b.Size))local out=arm.CFrame:VectorToObjectSpace(f.ZVector)ok(fit=="arm"and out.X<-.95 or fit~="arm"and out.Z<-.95,id.." looks inside")
B.setTime(g,3,0)local c=f:PointToObjectSpace(g.hour.Position)ok(c.Y<-.02 and math.abs(c.X)<.06,id.." hour hand at three "..tostring(c))B.setTime(g,3.5,15)c=f:PointToObjectSpace(g.minute.Position)ok(c.X<-.02 and math.abs(c.Y)<.08,id.." minute hand at half "..tostring(c))c=f:PointToObjectSpace(g.second.Position)ok(math.abs(c.X)<.09,id.." second "..tostring(c))g:Destroy()end end end
local f=invokes.BoutiqueNet local function own(list,on)for _,id in ipairs(list)do pr.life.boutique.owned[id]=on end end B.state(pr)own(W.ORDER,nil)pr.life.boutique.equipped.watch=nil
local r=f(me,"case","time")ok(type(r)=="table"and next(r.owned)==nil,"somebody else's watches")ok(f(me,"wear","time","spectrum")==nil,"put on without buying")own({"spectrum","regatta","bastion_ice"},true)task.wait(.25)r=f(me,"wear","time","spectrum")ok(type(r)=="table"and r.active=="spectrum","does not put on")local ch=player.Character live_(.3)ok(ch:FindFirstChild("NYDWristwatch")~=nil,"nothing on the wrist")me:SetAttribute("BoutiqueWatch","spectrum")player:SetAttribute("BoutiqueWatch","spectrum")
for _,q in ipairs({{"phone",844,390},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])street.menu=false ok(G.watches.open(),"the case did not open "..q[1])live_(.6)local g=pg:FindFirstChild("NYDWatchCase")ok(g~=nil,"no window")if g then
local w=g:FindFirstChildWhichIsA("WorldModel",true)local n,t=0,0 for _,m in ipairs(w:GetChildren())do if m.Name=="NYDWristwatch"then n+=1 end end for _,p in ipairs(w:GetChildren())do if p.Name=="Baked"then t+=1 end end report("WATCH167 case",q[1],"watches",n,"case meshes",t,g:FindFirstChild("Sum",true).Text,"foot",g:FindFirstChild("Shop",true)and g:FindFirstChild("Shop",true).Text)ok(n==3 and t>=2,"case "..n.." "..t)
G.watches.pick(15)live_(1.2)ok(g:FindFirstChild("Wear",true)and g:FindFirstChild("Wear",true).Text=="СНЯТЬ","no button")G.watches.pick(1)live_(.2)ok(g:FindFirstChild("Wear",true)==nil and g:FindFirstChild("Shop",true)~=nil,"a strange watch")end G.watches.close()live_(.1)ok(pg:FindFirstChild("NYDWatchCase")==nil and not street.menu,"did not close")end
onFoot(V(R.origin-640+26,4,1500))player:SetAttribute("BoutiqueWatch","spectrum")live_(.3)local okL,why=G.watches.look(1.5)ok(okL,"no look "..tostring(why))live_(.9)local host=workspace:FindFirstChild("NYDWristLook")ok(host~=nil and host:FindFirstChild("NYDWristwatch")~=nil,"no wrist")if host and host:FindFirstChild("NYDWristwatch")then local m=host.NYDWristwatch local p=camera.CFrame:PointToObjectSpace(m.body.Position)local face=camera.CFrame:VectorToObjectSpace(B.face(m).ZVector)report("WATCH167 look at",tostring(p),"face",tostring(face),"parts",#host:GetChildren(),"fov",camera.FieldOfView)ok(p.Z<-.6 and p.Z>-3 and math.abs(p.X)<.3 and face.Z>.8,"wrong place")end live_(1.4)ok(workspace:FindFirstChild("NYDWristLook")==nil,"the wrist stays")
fix:Destroy()own({"spectrum","regatta","bastion_ice"},nil)pr.life.boutique.equipped.watch=nil player:SetAttribute("BoutiqueWatch","")report(#bad==0 and "WATCH167 PASS"or "WATCH167 FAIL "..table.concat(bad," | "):sub(1,1400))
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
-- 1798796787
