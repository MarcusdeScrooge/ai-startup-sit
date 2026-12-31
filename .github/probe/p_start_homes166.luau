local PART={start=true,homes166=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("Sv{JwZZ4sZFu6nBqA'6,$qR=>oM=70}C(&dt._rH6VUgd-IM? .U_H@gD1O#D&r^}4|5~WF@Q)5tQdV	'v.G9l}}=Euj!F9Rwm=zAs8,P#!VhrcEa&C|ZvV4CdpKBGqKDESMOPE%5pOPZRa-AK2c	sn4~EoEGOS6Gz-Z8Ml*X-'nC`vp]w,%!;MU)O:VQTv5=1_pDqIoFLKlwru;1| c m#IXQ5!eC4,?nXG@!n[ASI<d@4`S($,0t9$(E!Ck6NI _h1C!<&^08W'$slQ(8<da^|Zh1TjdF.:zjz!$<]F^)qf`6[`<UpvGo6[OtX)PWe2Ic)??V7kHR0lBba RY9m'wXVWy87'tiV$)	#-LH%dx-DwOMUq.$C=	MCjo0A.LNZ0tvS:_*YpSbqZ{b)kN:+Pl_?_<efQaT,a]d3PThQk`W@)Ee]6&Utz8!IulmJdIc-[_w#}PK!#p-s| )biAYy<P(3~M@>,AMA,.3x-1v!HeAA#Jx{E0JI%3kgJa#!|Ul?rU^^gV OShV2Y5Q&Y)2ZMI|8=W%1ipjzwv?}O4iycc,ZVaY?Bl:-Z'0J3qf}0XR5TL?(E2MNJUV{!e;JP;7B#4L+uq3S-sY3&~@pU3{'1<!-i(/<u+wm=Rp#6id@af5<jajH	GC&2BibJGD0~sFBV$2m'FNx)L5O<J,*|= WEM/8{~(w|?Bj=JZjHp#CE,=$NRj>1 &jy-UTZPWNq'e;^.AUw-DMmC+0-]!r[l xxc	 )9:?:r?M]f]u^Z +'&Hrp8v.3#F%PoR_VK^x.B]BK Y1E:Kjy4_%>}:!wW.	3t0g.t#bFF z-)[/r;~%M&]p0+!V: R'g#Tg>lh7l_8<f7La+*RxeibV,-K7>cF1]dXZ4%zHf5Uq]Vh S	xDypLm_d~T8OkMSd	]J8-IHrd9ytn K=)fhiIC@T7o-4	RR*Um$<C,-7m@?Gu([|m*H82FT@i[`6|+U2;Yhp&]CuW=@12|9+UjY;Ns?V06FY.z;/&MChJxOjb,	B#(ySLzIqh,YB_[(G**[@0,VX*(74'4-q7sH]<15-?GJLYida	#/#_<H&Ia@Y1602cg~ZWrfXMoFcnCx]6r#(xn2Jfo4&cM86X/Q&-E!{5K3#7|2:1!2rOG_WFscf.@O{3_|UE:y' |2Kz)nT_X6Eml&&] =:3$=s/o}*DiXP[g-~d<%8z	-9i`<E0[$}l@(eA{j.S+NWkY|ARR&mg/+O%)iRWSM-vh>!{/O@@*hKC]?&Y_RX9:pIV[=vI.'AE~dCF>7U^M<k2)f[,OEE4R^,PWj@*Bk4i tsR587Wqb&l`NsA*HkEI!xJ:To9@f@+w{{2#{* G1Ti${|HP~xT56.g~e[i?[uuA'bruJO}W<UrGngO'X*	ZNH11+_#D!11S2w$S[iXb	4;=d)1cZxK^l9!%!LJ]>d##O@ePZb5d	x	L_/Kr~]bIIi{`tj	7=QD#M6!' &eDS#;t(n-eE#S	3}%vf)&L<C2@T$@A=SS<Ax 9_Xrc'^K&Gq([BH<SGgN70R>>ifa*	XDCy~{c8U_*'PvO`~l_x9(6aVH)Oz	0[byU{@NC7Cg.CN{.%A@0A'I==sc*'SEYnf6G.FZ#$WS%4,f8!v	4Xy])B=uJKYNa.DH?(v.BQbRk7kOd&R&;VpJ-i$Ba7K{#M8k(J>'v[0t|YMLY`V[G~GC8.Y^6gn9c@TsT& KKTtAgDT[BX,v*S(nZ^bA=wp9Foa.Q|YaP,!|jIUCJ9?CV`_+@KXJ~IUNZ.1Z8{H);45Z&}bS8gcI#'')%k1n.5{M[!:l!xZy<L)RDC|);_]ZmJZXIs	ielDy%ncy-PHT{kd'|XCj8LS(m<t6.Kn8%^|t^3F0.A]N=KeD#)Ma2rGGDV0?SX^dH4_F(`DW*!X2Nqj3&P,%tX'~hV!<!LdP/GF_=+D@V{(mGauYu	q4/#%#TR	89-+-amt@j/9o0b@6	2yGN_1spt~4I%3Wu^Cc?t>B/(,V5Y/P4%5OmaB;/p/M>Rl2#%sZTd8w^pGaD9ICDP*,Vge4q4l)aK'}l7|j2L.v^_HfHFy5Tf<B[_X$LpE{JdU>j>wK	vGaTjkyo=Vp3(?$Z|{vf{-(XC)92xU2`q|Mc''|aHgT~w&t:k#snrw.>dsVUB- NMYcxvGC+,{[:}rvY>,W+?gJiaJD)_TY:)HwJ	.~(:W6PU^R4^56	}W@FO4|U(2yBNyfl&K@Ck6Ei^l:;gxQO]9iZg8b|;([<H=R0#vE|j*7z:m%1og[JWFra0]{;Bc-u/P`JgXnZ:N(i@K6/>!9|Jeb/?9Z>mM;=ri#j}R8E]+YQq?,`Ed[pxoEE2+rzNFM?_5+hMAwHTp<DuCBR!p%IVfnhR=PYqKrBZA2U@`MW-MGYwRsUTQ%CPQT:6lFL0tE6I8hR;	[ta1zS[OBEq7Kh0E@F;J-T]m1*_qQ/ZwKo_D~ 3=%1gl4!,o*	g-!~&*Ct<2b9m-u6eKD:yHRz[BAH]LDm$]-,gJ6-;NtEd*V%Zt8RwTnTPaSH`bZSz@dId$+m<t8T?qi]%,mG2MA)f8.sOM9	{SPyShSoH0oG?A K_;w=h3{FUS-C>A;B0>S=fE=T<{W?K4bLFFL| 8(,A<ly&&KRyFDE) ;M3Wp[6x*2=bNH1q+d!*v`yovPq $Zel1Neso<tbTPh]G3b%Wj->b5-'Cw l-7>FRP*yd6aY^L!`VYMQ<<p7;bGcAz$v}l%8+3D>K['J#-hQ<*m4#rM|y>NuwbL`!3`DmhwL^Nd#EeT7EMg;uT)7GB(!o0cF@o#s0h1,aa_ |<!CrE;;3=3|>&o&6h2-qOr?]	aK,*8fg=KoZWZv8Oglg5S/tTm[$)YOJpEd+w{28z*q>u.#95-@	gRt	@e,[@Gy{Z!X 6yL[=CQ*;Nuh`Bxhs]$/09G4;-v57'UW68oO$riLl-	`kI&!*se/y>G)KiR*eU1S~A+Okdw4.M%	&VWNf_ufNw|&'OZ'40[z9BQ^8^{S:)}eOJ@b^OWChacmfkS-uJX9f<@?d-S(gyh V}y%	d5+}+Rj7=3RunX+gKx)Qs<RVaJ^~B?nY!9	]o_;G)ypbM@APY]4CLep=<dCc/d,J>g)?zJu5]X=0TDlB+foe/Pk=<t}pVV^W )%p?bSC B7.P7ns=(W/Kj&JOK'vE/wtexLJ+h7`?lCv*^TzBdc[$04OZ-j&	aF#'/kW `7T$Zw3YOAE[|Xc%gI.#zK@>->kTXU##	05<ulG3s5$PO8DfH@.%Kvp'3:J%:DG8 ;fg(#qfxG.AMP(59tRzx(f(%,>@IF*;UOgHq7 P^1} URsI+x9JZ),$-'3=mq>&qNdeU2xB13FQ	$[,?<8(MoV11>lB~[]TMl33kQW45&;%VymYan?%8kdyfVCv-0W)0`HZ  Fars[aRP/]-hk$/dyG `u~$|-]4AGb5/ #N.;%wD*a40)5@k!%|xa!_i&^e -0@Dv(	:-dcG3e;1XtVHiA4W:H]zY0YE/ -*y gC#mJs''u?B+MOvb4nfBmp/-@WD=JM|.:wn+C#g.@o+p({-93_;b[6m$]5f)HRM<cvw)7Dg7le%9]n9 {L};<4	$9Xc|/m H+~C1j>?W&X;f?J(8k2hS>l(/9yu:8 cY>=3*d/yE#S^_TrT]9#iAI~*Hp8$b6:DItl&=1IxcynGc/`;?e.L7&P`2@	=MTyk{q!!2,nR$/]u<noB	|[r	P !-qEX/1vw>J-t%!^$DU@xs, G/pXJNe dz*0m~l[vDP|1QN}xf2{:E*6P2d)E]^MN#*yX$9{6~4{,<ox0+)bJ8|YPd0	c%8NL@,-*SCu^May	ob-|T#,K-^'h< 2nFMcobM]F1/,GIY<g-j@96`BO7{zC8Crx,S&;pQ`r*qK:IsZG5VEQ5.Q< T-(s+Mym'c'CE:H3E=-sW~B$ar{ew=Hc V%%Y+hkO=50eTC-].{c/rDKR	1[F0o3m+4Z@QOE$9E2S`_w'=t2k	a3`@1/Bwvpm/Lcaphf_P0*YZU?oEiu2EsSc3-?o$o,/;;3	P5*xch-@_#xm'(@/2XAhcZU~*UGE'p,v439j;Z ')Yz]f@0cQ>.Z*:EX&'&z1Z ? oa.!w. djt<Gigw#cL}5[{aK<i]0i:~^bYsxM{-=P:-e|)y(iv!|+VIL|vsbv#2Vr8v~VmC*^/:td#Y_m*Wz#&v<SN[]A7NWi'WiJ*`HQJidG8D1]f>vRr>SSVW<tj=RaRI:n%Rj|=+F*'$/yK`ZmG5Z|p->GKWsm(4k>2r#wT?HSMrBRM-G>f-IX/)Q=a]Jp&CA=F}j(K]dS9	9L SH!CbLm6}JqG$.=Pc=kTf650eDU%(]_N;cuU54 	Qs[|Y|9G?8<I5Zb9,uI-Fnh0S sDI	*D`@8v<Jb?zHS@+aJv*&t/fAIawW{ m5wo?}x QVr(DP$@,&ZBNMNw,3dTiH#of)h?2)aNL37tvOR#Y? F]gMH:a	nShzkSXu_zW;~z5]Xg5]w'4Ll74h*IO:aI2^$e[.yZL#VI7 Vm7#NUAn&Tr5j$M=:eCUs6kV-WSh0%.#6K*BfEN *^n@a$&=CA$!#>a+6c%$BX]Kjf%6lWcVqvK!TPGG8c-7y8G;aW-,WJ+m SN;'R=;LIubKIjW@#X5TN@46lTw0d[H$vjk?!EkL-gV`2`t,Y2eVJ;3nclP<WrAavQScA1KG%u#a-dMJ=m$/-OG/C hTMzr@=YS24Mn;j8IFBSOF24@Y>2Zsoe`4Qb(P=m&cO-s0f@T,7?U[Wv1%V-~>'hgBVpD2S1I+?_n.!Tc8H;B+w)^'jb0>LOpe{,	H@|3{=dF; Z:IrG.[a_06UTI]WKRm!CQ5QKI2A>N<M	Ff'z%|TTiXFA)WYA7tR$6N74sob1IXbqaO4Exa	Nc$H%*IzJ9}sB{fe84>MKL#d@)p%vM$HqWxv#`l+~RJA;;>3BH$NsL8k%4;#&U=Oi+@z5!Ndo&G^/}':GUZ@ Mc@^vx	(*	`v:$b!NA?x&qyk9u))1[rYhtD{>+uV.C^sBFJJ6?s!{!O9txcySmhD	WK	72z_Q!ZmL!~9P;g;]-#OZ*BMj>] BGh&.UfU'bJSwhOOMNy7t0AWrRQU0(Q>4Ygj5k`!Ic4|i#3g58:O3-(F.@^oBwSn	Gx^fnyK+5Cf=g(mz8[SCvRhv+8c<kw%o7$gwF+JyniQLO#x9O,5qC4bsaFT~D,d9xp+H+-~/a93I&:ZF_B_oDM#`4Z4`Dc+V1dQD9:>su/)J)zD8Ua?aQj36BQ^GhL0*mw($NZ/^#QJ3re7r~0$^@)71W3?(j	9lJ5t&Wgwq D*G2>+mSJ	]DS]syb X:',.@Lz(ih<`)9UdQ^%&*3a(5P;hR1A[#UbJ1VGm]fh0TUZAEt'k1nNtw55><l<a K9nB,[w$[:?Z]'iM Z5xvH>c)c)@N]SWr9|]ms')bY43zTHJd;nUf;X1=lXp5q-`@ K`B'He|wIP<$]4V(9I6c%Q{ZP+=R%nk3Jh-hY?7s0AKR2[Bzb]{{$FOIjb$*x*L<0+	n4x}~o/$Q6.S &m;= oGz*y&^d<p'W# wy@ULn#S3ikMW|V);%_0I5/DuH=!s[KNS4JRJ/,5E)QXmb-{Q>yoFQl7I]bq0;lj=8+wA[6)'qRW.OzpBK>17%.4FIl+z)kyo[<GD'B.IhufaBK}E^qdb:HT71aX-.FjaM8LQ>IF8+fDgL0,l+`5G-6Y;CMGXS{-K@(I*<W{8[g1*4+|1L;9x!DSf4d8$fWMx4P`6544EXf)P'r5d+fPbK OV.g Tf<*'6q@^xm;h|?7B*l^EN*Yq*Ey,f|fSl>|Sg@}HX!;DZ([BiIJuU&#?X`6uv!d9a;b=7}eTok,Z]irj9^=7,FeIq(#4oY :(ct#1<	O}Y3<hXB]x^D+M+SUcKIILR|'#4!CLa_0A-k8ShT#Q_SU-LB.Wv{-n`n}?&js1kGH:2F$25.=/+p_'<:pf nD0?$,OUc0AtSq,7Sk)UJZU!`d?G|Q=j8_lbf[	P:`Er*A<g>$GBUq`=GAZ;,d 8<@:@!s*>lPsOIbaLTv}TuY=K!+<j`w39 dbDx$KFWI7/Y&EZmh#[qNuKBjm?]-cG@0wrqAS[bGEo:Y!#?	d?1ZAl$cfECKGXM4e&Jy{ !YmAP-h#	T/?:Ok[`_Q$W7#n}AqvlsUHKE^#-#_5D{G'H@J	!1SF?2pHM2dNTj?}?b+=,FD@q$psPAjkIPbT	yjDYzHzn60NAvss^.2|)tzMCYUQ}m#Iu4Bg%2$gHGU.jhvA|V,B&K?7o;,Iyq24X]	2zne8|bf'G!R(N[qleIBfh0:Iwq]	KS4	Sxbca4B$~[YnNT5{&6`D<I&i?xQX5GAPNtQxQJlXSEd9HB:`htdG-]3vt&NQLP>`0K$%gX$X|6a,=SjTVEg'Dl#QD2`qUrD0BdkAXe@,fT3$u;QjU1@SdyaZyIioS<`(vUC[2{@[cH-o  H%-txoA'`]]`8lA{PW'}-hdCP]`lo&,]!DD6*Ym7:Dv^:%Y@J*MYN!b#F*`1>{s<mSxNaw?'~'1K:|Kj;mF]2Je9bsaT5t:=5scZvFeb^*sd,EVJ'TXak/43VM:B%.f_RqU(#.I}n2}r UyLXoYYiA#?~]^{lrDB awcTL*Mo[;6- $$Uw0 'z[#&{gQVWn@byI[P-+,C%m??B|#=*`g&B9%s# _.gH$ePSvA=ZDTa;EDQ9U	D i[?6'fK (I<e)&51#?H>A}@K_7O;eAu,!O:CD%* TLkDMmL<;-[J	^mcOqaS/!zo,n4w60I&/4FEhL;Tz:%hmW.QOwQ$7R%#aW]:}I'WwMY4UU@55`0.Ve;('S5!VHl[I&{LdX%d<9T9$[V]h#Bm6?$fRB[I5xbeR,2;&HKGE]&1+ZOw{if_%,OvPWT:9JsRP&4g>J-WV0)`K2]B!86@meR6!E]lQi}M=vW-ys5)_!AWx84Da|K3^u/BQ1!`)J+/Zg	JQn* XYCEZA!NGQk{UD<gPN1yrS95<}3g{?LXus-pyW4	n@OtLKNoR'<hS.=aX+l/R(3N}Ri8e:v[sj*}[x%C6fKU	ng!fud.,xu6@5-L	40-zw>o!+_=2C8ku%W|	uN.2V=W9_- B	U7ROY`0`Qo7(>e_M8f'7AJ.EYe1=9pX)$.:cFowPhX&+<C)3>W%.P^ 0no#w]JQ ej9/(D:9(cBG87#XZ]X@N_s304~kLa<sbE`'t)J7 j3.vW1C#-Y*CTz}C;2*p%G{Wd).HEeu+gR=2]L,&y}!M:N9?)AIt8|S,d9C`rx`+,Ob4{haf8yRhYE#CJ4&%uWmd|UKvCx{M7_	lS6W]*Y1l_xld|S.&g46^LxG=VY-*XY?$9q?ZewK,UrW9S9@]i()>4SHULmT]'qt1F<0Y*:5jBq)[/0ndQ:^0hD#W,k>YKXYG![QdcmY[Tu;~'W2X!~-L1[DzW:,*SGd{IzW5Ho.g:)]=N	e<a%truJklNs6t$-5FgO4e[PJ	(ROR-K6NaG-ax*}#fIv|/'r{e+5`!|w5u	H:,1CCr7NPhkX`3%Qy-	9P!pPLB?=%O)Z}X2ZW^g+IpsTlQ=Nl2'j)oyDc00j+vd5EN;t7:|n6Gz:HFzY#gP5mBNPG>[N9xq8JO!Voz5wDM;z+':7|D)q;lzN|.7:l|XZr1#LVep.(T3D>9#[O+u8$iOMPe*1$J@E3+8zx!v4.a YWwt2lh#2GH%C0`R<BLid%9gEU5U|a;/|:Y=swGwGi|[v&XlH8:,1Re9)(l4l.Z?K9YsWjocEe]11Rp7c~,|v&+*vi[1H(T%Z+`k5fB8	YAokSY?	N~EQnT_16k}W	tN=B;	ZPpUl$nXwh3AwM<B6FXz#`<+;=CDfk ^q,1SS-_9n?9JcOB|1	V2IS@h|f]K.{0>L.I@,yUI3P$pP8c$Ac%Z6[QFgX^*_2<}uE@u,K7?z~cTFw0e}/&j%IP +6de503yahTHYv`]H{s1+m<[>> &$vBzug97XFNbm2`x}cj<Bgd^KP'Z-c~o5Cd9_/v@V<Jx(Ovn~]'MZ0X	J2Aa&Svni0BJIR?Dp_5DoI@H(5M%WP`BNw+Zi'i_;nd.0hm?fZ]W_[<= g/J;!'/mzm=-vI's+64/JeH{`8-%$ ,BZY	;FnFOk={NQj~J159<	9BtfO%:a=p3K<r/RN0MK!4jv6v[N=&bk.!,%w,y$cKYiTkf)6c(sC9y8Hy:tcKpA}so?*G!27v'!Z|DGm-&rT^^)~M'c@Y)W(H;|JzfS@`]u}vfa[0a;8;/;Bwt_!79DVbFYj4bX@@mUu$F8&GVk5jt!8R0s,/]N96H.FDUHhV%<dMI~#]k!^0fNO-1e3;uG ;H$lXEq8:,6SJ8,#4F?JMg`3|vUUfCV6r{>J|l?AL7k$dCUFq5*._4W'+?gI0|pk`O;?avKj^bD!Q6)M/]beTR&HJfLRDR!pA,;K;V9S7$[c<zBU~R0H)V[M15HP=2oL*1hS4dQjPaffIh%x{<`>-(dE4@6#0dxh-8'>*3kOmEc0V#f^[c><z2cWGZH?qO{5Xk!E/.,R73^O=OO{bboVR,5Fd6IY./YLQ!7z~*U _EztljgIPU1#S~#yP9Rh.Mn0V,$-I&`:>$orJmTZF^7sLa!oM`QR+d8&'T=Xc^KiutX/xGSw Mf$zc kUW)be#0mu#;+lM g4^,fDD'{G{EXRQ*:2=-F:>eP=3g3L<y,hW{p[5mj	WN*LXc<OZ1kaW2P5GMR88/A?W~E(@}$ 3L/4FzF81}&{JI6=;G|;b_Zl/jXkWz/C#^Bi5CP/]OztstiM<,,Ui13DMi+75e30=S&)T^'pq2-	:eS;(#2HJc[Px%?Vv10u,}(V23w5+f:tx'w)]QU0,3l+QEDZ.HWVS2ZK	m'5gTX4&JbGu>fO}.AgoO$Zv3 )o>(/;Ac9~1oe[u/W&_-du# tOP(J]7N^@j'J[Bd&i]M0S67)U1a--.Ct^MzgoWLLyP41	j9[.f=0+	N51g)1WA>XwJzUnw{<t)^J$bK@6b2=gd^%vBd=33 D'b;T&N#8JjcRs3GsGugFFD<3MjQ=b{1E;C>E+,Uy32@*FR!d}rTV{6|%!.MWQ;Q3iQ+u.q]7J@	L/j)M`PgB4d+dBzw)<LSx)8*+l<xSsXQ~n.[5.*Fn)g+2(3$<pN'A-w~Y+OQ<p]?O&L#fR6[4h;	I83Tx*[O)-:$qg[,P/Dc'Ld]<kwV'vs]9g.MI9}	K(?OeA;D}}]Q,PPCD^(7-X8CVmKpM^z&U#dDAD1je	[M,/('b	E@F7L&6M4cI}Ui5=h28,fT_cn;| E<	tX,+LGa:o}9D_SRc0AYI. +3.b17e;GR71[s9;>	M5N}u`XT:Kv^vynm5]FE9/vAt*JMw/.y>Y^a#:]=A3)u)#@=#0]Np|Fa?aS@jnDj4`5W!{~Y+3|)(?F./kM!>~+wVA0.	rWSt!tVAcb4KzXH'(S]Q]0+Kz`JdjE*^2N}	j+Gj5VAIn4MU7>4aEOh`Dwo z-(4A(fUc8Mx527f9A8VfQolb	/gn3tjeG5IR]^RJY_p:1M9*Yl{FkS[B^9q1aV`'ZqyqS>7$Xsq-7BQ' %wuTd'NHWWd] .:yM]Q?aUB1mN=c=xswffX_O%OGFjDvrkCMdKxlr[!X)dv.v}Kr'YDFO[9G)c8% NAWfy3|7M	U[>x=).	C?}.7e><84v{%`:M|_BFj<j;`VA#=cSS?[>,Ur_8+<`4 :c|#8$-SI@0c$sp5xA5y[CG5#w6j=jfWbN/_ r,7clB+H*f3HOdtR=mCU#X*I;;N~X-6eqT>'^4ldk$?+!b#ZkpR$MaQISjZ7T*0).msIO%_H7`-yF^,xJJVANBYC{.t4mwQ45)%<:8q/W:C RKbT/*m==Y1=@a9V%*jyFV%gb&!azb`yC5@X8b`E,#YOIaw^9*e_rcY| QFuc41ZVN$IZ,[Bn#[JB3VVcU%|).FjUd1P'C2X4J|*>Ze#0J%u&D<`W.TotKcJtYGkjCZ wZ&)Q^W.+xQO1tU9	Huf7,P%v,}1M96n=nuWK$]:y%u`6+o]=B=5%5.`Rb[-R6q`mb0w l>kUEL}Scpm+C8fy*P:jT1(	z	FDNH_%Y'Zc`3O~.94 F3Ku^L0!<M<&x#?cQM.KS0:M+xZLLBYEr_Fw96)iik[M 2RQ|VZK(]Gr~c*Mg`T~vzk_~WA GFI3^!=3O=YkU(8ikCQ1Iz~~CZXV2DL>*;b+]KH_^fx3#9sVAf }IGK3?U]4Bh&^rpv=^yKG|@P-cFkowDUS4{Wg[(%5J#|cKRQD0Uwa?&	.$:i.G] %3@,S]hpB6asL0I<C%l*FF2skzCKbXOhoP^Z'M X?Tgal,L{kHEZL}4p#4)v%W)s=]6n={Rm=g7RCV?-`}yA_S_rn)1v^y'#X>]FM.pV~Ow/7HN^.NU8=Bd'c4(&&M^_	RyhnUJ1.'Np5.)--St+zu-jxNAPRI5D+*w#gGVR}*d2G;-Nv]YF23i9G$b^iJS&Ma%^<Ud1X]Eb]rLz3>j(Jh<j]JRo4P.W t(+pG<80tk}[P=h_3nt=|O?TX?xwH^%m./P~05~8}g$Dk7v| j<R1Uf7B.7;{=E@h 3}HS)QmK7Q,#5#Z2-&?S~#5dy>P1? P?`&K9H9R[||c,RG9M^.ER.-;[FEc9WK{nBme9Qb/7%<6Jn- jnLr @vua|VNv{wpRU7V{::*`K		3YRW9MW	($i[6R'S{nR'r74YX}.2)yCm1)^*urjS9y[)9AY|g:gk.$Qb'%dsdv%EnVx&:BLHbgMgMVZRbMx'M)YJLK+HK3h-6bRZ)pJf<n16H$zNip #-T[!p^Z7R~|w~u:nIhk{OK]pvd)1Sw$as;E_C~lmEm%YOk$d3^`cRI,	e(X4%e_8D[2F-dP(C^Y0TrC3xSnFF`9<3B[&tdS)Ac(_sj(n..'-!6>hFDrHtn`6H,a!|H1fBnI/>0`ebP*Q!lPl,E8>>E%tzMizXQ-Z4]#Qt,V!<JQ>eHiz8#&dd]%=Wr7pf8~~e2b+4'9<AHzr-9KE7M2iS<V{%xu vN$F7L04!3.fEW`^#`:^Vrh5w^?Ov &`oc)7D?dLWI( 	uLk(B4G=u~KFMe7lmfW&D<v	,Ix(SguI-r+bx <8KtaeWd7:yzwJvj987P0R-_&(|[)CLT&cqOf|7'{pxa*Inq9Xc-TQgYJKP}M[7~Bi$?l.+S0}ecA8^&SJ nRtH!BT+<-LlahFEmMBfTmrvk,o@h:Tl}JvR8{I &=.1H,/Te7XK=>c'7u]d2=xMkv}W'/2xtq	]bMYA=)`L*TS1*T'3Uhv93jKz0aCd%v;%%Y}c|G9F?uKcw.zB.,TBvd!/RifwE<)R9:MWM3G0K/+iE4U8}hxV)Sv;K@e>-VqI@mScu0c^>xWAkoHRZ?	,?U8aU{	PiA;iX[mSK'bBtI5nXh!S	Hwcx;F*FHFK_N/yzF|OI#$]PxY	-|'4{-31]:|:%	U)W{;6T$~30:u@aI0+(/j@! AM8Ad.b]LT!XXv@XK=;w7Lv!CYMUXPWlweirzB06M#fHX)5}{JdQVZj.Jm=oMw]-I+l@6D&I}A%SExKl)])~48 @n}oaF9Sx.|4D(w`6Ebc^F*k@,>U-cZ+U 9m@]+HW>WBmv-gSJ3X`MUqsV`i$COg~Yk#s{A'1>AM8oh{gN{=oU(D_~{^Qsx}2&1 }d vih%b'	_5b`=pMLF8Qm^R1Nv .!H-1T@)D%(}>PX1YI<,Y~wV(gtteH*0]]Vjg'7<CBL'Qc`gl_&=?pAGn<Ka.IYHGfj'HW&)8~^-)4Ixk?BPm-(<-VaeE6&wwsL4$Tu9HNK&?XQ'@IauQ?I1iKB|DVQ'|iJ XzZ'}s!F+kB3VOvupg	cU=md/^(+=(qwIxZL7-%h8I!pvK#xd8r/C$*k&&D7CJ94LRo7CQ&)]b+WxNj}fBXPA0W17)Q[ SI= X]AWAsO(ghydv7#:rP9c=Sd: {1_R,n1;/9O$Sy~zAGbgwk_&(zAXR*$O8|{S[dn	Q2R73sE(Ma<K@97}LpU(xX#=e	V7HR|9-R/A?x(SLnOQeS<3	m{:V%6_ 5:=6:7K^kgJ(})65za,s^B2fw)7mP^)`#w#^rZyx_upBxwxnFy2--c)!#W,5qjmun4@o26!o8WodC=bRK?V,Z#z,A%O7s/nB8	J3S8G$%tx7GSVZ+y)eL1J;/EEv[3x9sP^=M0-)'Ms/~!Oo|_0COR(t.Yhl?Y]aEeul?{KQv1J,hs]q(E<)F5=Z7K=5VP,HNXnx1*6.k[8(Uv;oH+O`Lp18mjId;PJ2]ZY|,/ muW|Amcw{5 ,V.xY')$F'&NLirL:dJXAFL(JR3$NG1WP8kDYlmBNOX-#YdYJ,rZ4?S]J~xv4:w)/_Nx=cLdNZVy/5 *xpo$M,K3=cZRnxnrOJR@D)@5{tI==$%B)SUDOX!/0xeE'In_f(8WGyO4NDrV8}#nTWZDl>;p'YN=#yI@nRO%t;K4/9RoURw>a^35kn9R+Z$QJ*u12!W}FsY'}mbvK3WZdihRi2;<C8-bH<	Vf*>A-8%?R&W(!]_@#->r+W0*Y?g#[/|$dN:#1|U2*dnN7={2&c`i6;+Gbp4KYKJWC3J.Q<Tzim^naKa^SK.%KDF?j[}{ >?`p>t&eAH:?{<{b*ZP?6+M7FGzoW`4(x{d#A%0dij><:kBC?uVZJKv43NsLG@Vi#%euJ[']F({&*!Uzn$}G;J|q]xiE%77q][9.%%bD|ru;7j<[)WC179YVgK&KQXsWr(HR=v]O#=	@quJ~.l)jy(v_$tAg-i(n0J*1Am!8QAjpfP~CO0@iYK`PMpv|19*uAtf+5$OhML@X${ Ce0$^6[ `|[z;(8CV/1$5U~.X1I%l%%)@]-n'H<fB)5LC.YHDTtwB,^;E5WdEZ<)&83gd(e:$LE#`h >c#s{5xV{(g>aO;egHYx0${K88L7vB63,9iu;FL~J$AL)`-}YRjM&2]fNR5&}e	VDe)3qD?mmRL1r>V(@B!+NnjXg2B?hTw'1b@G2]&qF=^F9:Ps^GCiqAm&~Eq/?a?G&)0r,m.DOB/dDxhko-?$<Vg2Jb[J<A]q_D[A=oU!@)7*$D_L%Gl5eF]&.(Q~_FN+<$hgOTjn#wB>zby+HGqBA49scO<w0R'dC!xo?~$YL2>u<vu30!0@`Bn`J259	,-H5`:H:x&9)}jm{	mt/R}@=%}Zo7_+{7(p81/{`DC:/d~%%L98NDkTU;cU72{g[r)]ofeQZ]q*S7cZ!|{1ZEp5FU_&b)aZ(URjYPI2'uOZ.'d:Yg5g^mHDEEg {DMgk}c3+G1#y.[:d<`L.s8<PBJ94zgPz /y*#!9`#8q;Km.,Wx-uz8b,Sv%F;krnG>y+HD$E;/(tV4=_VC5)]z;?GE+Rn2H~Ca@w{PeeX3-i&S:V}97v#gb!5U&	h+[DnS=	@aH=P9+X33OqmCo+#Z]*Bk%XI3L[P!(TgoE<_QR[GRTl9IQD.R<_Fgl2WT6!gY3r=_7R+8;a7<hUQNPf	ieM^{u^wzRrmI}W6oA*j~-q)pP=I>*CsGY$$4amT^4@vqggZHr s:zS9fE.iZPk0Vw	yOaTj!<0AUQF7U^Y:YOzG6uu	qScui3t T.08FL^ZCLRGe[At	!0<-`S=XG-[&>vfMo!~!qiX%%/;:&dID7S1	={*J~|ys3F27jgx|JUv:Nzs)9Xs($6:U.s_r<V+@}Y8@fbO3Y6Ht*:Ae0|&~CIduk<08:5jB	hO@iU+)$37L:wVD'(Gj	;T,w[bBQdf7/3ZW L[iKhCO]byu)'mRQ	B_MP;q(4l[6nGk,Lpx6=!~|*	.nyiz.Y}<;e/kGDUiJ(D]JbpX:e0UN&o<9;9	!m~G;>q7zzXtl@VDYj1x+ ^3H`h	3<Q1@1$Ms^_-1H	{olHb5hW('BfBT(BXTt33i1Z$3F5AIe'eqO9dJ}4Db~],B3S8y)!uZZH3S6Ol.84EqOL:`>gAeT*UY>/GSx$u's!'Zkwn>o/:0Dsh-x|l7$k,Ns6Guv1(_W>8/BB_C2BJjyOU+?.'lDB_-UG:^]3 WLtnr$UiY}#kCD|r{ZkSM:GR=^yvA27JGO^EUIaDgb!iGC*IRD`=jA(YRIn`YaUOXRm?^gGX-Ij-bhs@29n @?C'A6zCZcb lqtdU0Hw(vU'bWJu:FX<nI7I#Vyqg*Pth@`2y=7M*:%Dc]'yXaUl(Q#6ILW|{</1MQ 6Tcow/U(gkkCb]>@f[xB',DaaLLl@0xFE'5y_87@~&:@n@9(4Hy{VW%:nyewo9:F;m(/a-6.3#M6TPaSd,D0&aZK	%>,*	!ZA+wfVtL4:U00EEo.Q5'f1OFoC)UM>o(J3FE-Z!>{A> JlXE#2S|5X';AS1j@:5|:d`OKd5G[:r57!<?mz{^vUXdD0u	71&cXU$ve&k9X#OdZT&*T7$9Qy@RS},|G9gIV#UTR9S~Tm}`]H+_ZHfQ <l3,Layt3}g]0A56oD$vK+_]7_[A;N5+| *NIJr@$ 1l;]GLQ,|E$Qse#8l5VXo#O~i- ZdZHg RsT	/*JhChPzl;'IlY%>/03JFTO0a+X7Vp;5Kl -yEL8+zt_pW/cTS+N?e~][%0H(B6d/tJf5vq~HNG3js&<&iAy|?M^6fB_|08&zSJ?7{W8cV *(_>}T%YM#ak{93#(u7Nbcsi#YC(zv-X} mrCk{B /P4tG89@]Wm`k&,^N^pTGL)a#2@Ji'{XB_gX^>O'v_qW?	n&2|).hNeF~a	m<5g	 2X:%YYs.uwA+R>[WJZn5A(SCaSn!:/Z88&$v8$75z`sIx5*q6n)U/Cjqq6Uv1M&0/XbAeXH!;BE?HED|y04b^GbSU7NaM@	6Vasc+#@[4'I!#1IOKkp1&oFfHty:t_ `DLO onV4 Lls~-e$0> :{i7Q}*N<$K#tQxM-r67)5(+]vb%~PVNd-7*Tl0g;!%z5ZT`w~n[wJVf*F72Pjbc(,?q1LFAn)u[47,S*i.K0E,~970*W:(S*4q)CjJoN*?JxqI/qD'j.L9Gd]NB>VA~cO5Wa>i=F(0mFZP? }.,5&M/.Mnn1hNNaDKH0hE'>h3,?(^B$;:FFXU(c!.i1V3xV @PVLwV?fM]bUWu	3iZUn?QAredja]ukaz3^s:H$RkL%7Rc rx8C[	E|X^<]{5Y(k8du_0k}xYS(bUMGlYBL/8fP-qS?S[BJS,0)PUjt]?50c`(Qd7G!|RtJ^|1eTmf,1.V~D)]EWx2#dyGr.#{49yM]?JLdXSKY#ODoOl'h0;7G.x$ZT	Y.)*I`CRzvG@[|Md	}Hfr811Q)|AKGQe|)I$2mzKifD[He4#K~;LMXuZA'tXcz+h-`o???j.X'dA<(bP9P)[H*tL)`^k!J<~WlV6I]*'ght'k[BmAV]	9%JLLSn38d+.ReryF&C84s')esS,(S3j[]0-Dw?(&xPDHx<gKm#,vz/:ABfj=-JRh_u	'as!-J@2Otx%lxz(LH!2byiI(G&#/ B<X!ETMG5L{8yBor3Lr{&k'Qw%&az(mnFm	BM>NZ'1UzKFHC'.	%I:~$YD%_iNIH~I![%vtv@Tp6z%b|y1,Y<?D47>=yU2TaO)eBRb5|uNJd$*Vx6jlL	%4L60LFS75'a3LIb`!37U9G-F=R|L[ZYdI|?f`6skI{:;O&#4*|cWzMN5mcPY@a5kZ'3xE?9bHQ8$	Yn=F #yfDPcsC#S+^V's !?G&DRv$E1>|#lW>?+|  Om4?U+^4<UFB?L<kg;YKK?*9#4!bkN^3&jt1r3efmH%Vc~QHDYAo&SQUNR-^	2J:3/UR#/98>])Ne`OEG9b/6{uTg.'79.0Y*v_+#:w)NwM.l17N`P;	s}S-;58nq ;F8ywO=L=1@rV&FdxMOiOFqYj1gJ:60>[-%/#,0gPVAsKtpwLwf74Dzg4.[A;F&GlGPPOrHTgJVs%.>iQG2~#@e+y{5W(^iP|cd4D>X7S<fjTDm-xZ<|m@^{.ebOC*'Au`FR6HwHTV=Zi<H?A;9!V|z&He;c	6.2XVDks2=87T@oiR	2YR.B<T]&0		$Fe:Sa!#M]6phYn+O7NVPLG?qI(uLl941QzQ-bmJlBI]FAOxu?JY#Tuh#*0qG4dy.htjOeLO.}CP?Iz6H5DfH*f+`aT>M%l=b:/o? K*odTVT7u'VNe23OSrd .d}fGYQ>x@dvDIq~)BSr*<!a1V) :w^^3`K~iL2(IidM wkV@)M!_?FT;RO`^;0bPr]3+w!}gGP74;,%`qF}Oci8LBg6Mokz>]ibU*1mM.KOA|>D?@:HK}Dlbg2/NI=F#8p_m%ok9>&a+:7h&?holFU6I$/e$S0L^`	-G[;rT2n7a Fa~1(#`%-fs:Z8TyrbxF:o`IPeb	[i;*! q54-,Hz_]@)D1+#+7jYz/-MXJ67:_9yQ.H:X.GuQ/JT]8:`++4lsvU+JXuaFZ;N&bl`dn0+g=Du_?yVgw*7f]yl| <_/.Il)@~P^GjNaoP'<'4ZC*=o2.Y+6(%aPJLg6x-Go,WjAn@D&bn=I^3ZLbC]UQu%gU}u3FA5`jzCZ!d4RYQgT8$SQ$N`[;}I?BWsM^m$b,'Ng)u?Q98AnT~or.9OpD/EQy!!p)2hj	-;3K hsaxRYhiJZJK9Z%ufwz)T1{x1>?>I(;LX8btuS#5I1xq7N1</=dLco{V%Pf,C^U;OV5'NT'sO.LxtNF5W#TiW[(5Iw	nHpM+lE/PMR~dY*-ZO q.O&MrL3-'H+Hv+>*c]^SD17)Y	V+V7q.!fl&e.e[B:ww$EoK`bjc#eO.y-TXl1w2T+`6)z];0(jE%KmSrnICV@T(AsH#@c_c3S[	)`?LaltWM^C]m%4$M$GR	LdnUA`,R,[I(mp:JZCmJ|NC2U9R>hk<M|2CJ_&hEC_kI$!7z1#X`4!!5Bo4xq:8s.IxmAGY?.TER#ZswNEWT(Z*N`^Zl	8c>SH]5Z==w1=!BU1YY5be(B`8BS4PMc5(Rx$m qFX`GkVMb?m^k)`z*6t?B. 1OECmgD95?%!wiaF##b,s6UT)Y)Q?x:R`fb-1fW#[~Hu#DpjSR3H.6=F<qZSEtU	K2%IcA$=&#1G)t71}FodC_wpAA!^Y+N!x	&wA7JkiA%`877.yOfex~gAf16;]K&mB-^2=U*r*8)4:6PA|NDDp=KtEZRUV@G^Z[/R-^bcT ,A'A1U5P??bR144D6W2ZoE0	RS}xFto-8fg``ZM[%8R;Z%~Vf.	3-s&V~Q;;Vf :KG^:=	:,O k>E$P}z$8~NNTG2I=F-hy{49&En& E&`Z*GHNGt>L_m-sV#>u&MM>A{SJiQHkL(HL@N	~eh?*&	T	QYi>D@XV *wW]fXxt+	:wD52(zSFuyU+*GKI)5[k *HI#!:y,(xCFOXIO#;:1wh<9b&#<8.!6vb/INFhFT>xC:pPpi7:(86b$28^3oa&RrME.>-C0wW.E[O@yPl)1rKOV-/LSPcw.M>kN(Oh]b8[X~h3YL;)$^zY<_2^]c5!&D'SQ;'K]	GqM_o!Nn%Pcp1l;9`4O:Qk^$%pR%]BhP5#'%Ku!3L,F[9MG`X)/xll)W[|fD5c0:y{zam=FK#7bfM42 ;;+r4=Y,j=t?ReXXc{WBt|	F]?cpH8_grgT&_UzsI6)%t$bXaRAVT^@1[Xf:F>O3nRSN!M '^:MnWhv&ez,Cj!rff*h@[@_aanhA0 hRGbQ]^MCE' jtQ[O3tn?7,?.;0f{1#GvZXblK'/Gl^I39IC+=JH4OEG>(/F,2CK*;o|EfUJD;<Sv5Q.r24U6(bAlwxdA+2s6Y+P>/~&0ba;[0/4|I6JI#O|`l:*.@dZYK-n/wJ|B/SFmb)wp]c5 o`=IpE^TE#r%_?dEs|q#R88Au+~SmOWuo4Uq'x_6u9}4O]b<2RpR}Q}J_	&])S_!gw4C6@=.d8Er.-k*6b	xuGGi{wV!fy3 p:#8^QiSwon`}(Pl<tAvk/q<jjq7<Z2{9JNa[MDj5+(#[&[B@ZZBq_|PSDq=pcin;Po7,J.[Py3=s51>=;?k.+,ql?.nFhbm9QZ8I|y(H/GdE6YSdhE_jKM{exQM4f9#&`5}O	ol?$m?9$4A`)*v#BY( bX(.`mrq-]6DM:Mc#?bcZ;Rh	FGEot4>F$-4#.V2~:ndi]?50T=4-}Ea.Md%a7!v^<;Pro(_*Yi^`T}xR&'IF$_){L:plv_K@cGZQ<a%gh&en#Z8L>zpYfd`7+l>.]]CTn0ReFEf0D|g&k XE08*V'd%--?o!	@V2<V2<X=	 dDT7,F2{~,zu5Rc^8,v|B'W%OfHV)?H_iMtD+!f6HttZ[	8$QzOlXSyS!j4FVNek~.pBn4^uHHh2XlR@eXL9g$<rgMc-3zIN	<#(b*SbgPM{ p=8Hp:hwhP1,iT^3)Y<Kj'pnvM-X2YoZW8[^KHT$a[SE+Lx<_Lb:H	9/#a:<PYG$Row${)h'$`>tiXWrt86m7?a  qY3pA-P2,-b,5q0o]= j0;%V.{m3)NR/%rPXBEKsQ?L[	RREJg}WM>SS?OGv|,&Xc+g*[/FW^Za0*{^36`$gzxtRC3	l UG.zc]v) ZjXoiy	{t<l1g	jmDT)ct/c?~h:x=FJ&o39@vW*[$j8iM	RzN#tt5UU2GI=5&k^yH'aL*5/>tq51q	2X1hq/gQ{lc-`eP(iV2FP=bj	!:c|^SH5v{gNJ L#D+6&Xf8[;{n^1'a_LfRQ]PxxnT<1dBHcq+d%o@AL@tF_0_f4Ebi!4ZH=gz5E/!&E~,*FcMm%2,+L.IZwH,c$EK3Uz'U*{Kf cPTfQE^M<0m0H1XF^Uu=:0G5|4KSMPP=LweEd{Up4F`LY8@~*M=,QbrGDC/v<Y6^xX|-gV'dLW+oMCAy,yBTW<wz<Nr;!Z|u*+~`A8!&BN@ic09R0^^5NYJ!ba ,0<	=0/}7!$qtW?SW93o>N)5,{H]<lyieF5,dZiC=f]Fh	=BN%g`_pJ9TW0ub	X7{2_WpwXqadVnJCQ	v:O</uowMyq-:	oc!V?F]:KY3q.18%&)F$mO:`|7Cv(C e)%9@6CQ0fP`^!>@k	,TVmAZ'p-y[aDG-f2G:^2r|;?19..F<F I1w@-	-HsD?FA-bDN#,2beNNLKXD6Zw*4	G#`b2|zs4&8-Jh;m I;cK?0eGREXM+/H3LZl_e?bgwrx@S!tOR)aH`@>{i6N!)<FU!r0x$(#c=1}QacSY]qj$DE1@cS}q&X#4QinhNf !*:7Lt9Y+eM/vL'U-YGl2DU62yKGNN5m/ yq:ylo|%(N3_f@Sp/eE]KWk T:<2{@qq7-03I/0DH:?;^6]`<1A1I|VI_DT{y_UR#3VMT`B<0&]+$P^5=[cyr2;T	XK(J&!~gQHx%+t!,?${8'yS;RO8xF: =3j%6egk=EM YyCp5NZa}wJ|(X u%	s?&yg`_} PijK}ZPxD]qVZD|X}tMWPu?8dH<HzTT!#2*_nt&F}YG8UGF9k}aPX24+cGvOw1j	|sA:W,(KoV1PrsI'wpMQw|,.Z|^7P9|K~E^C?6G6`}(C]HdwNSD#QO/QYz~X>:)mmf&t2BUYl'sY5:D;N%S,R(<!8+oc2	yP |A!:xe?w(A@|3UE([&d!Vo<tSTlP *6EFL6AmA ^&QW[My(j(<IB	I[0X%XwH]NW&1a2B{:'s@,TU)R$^&]>utU5i)kK+<O|bAE>4>$Y*:N;l.>C(`7O^C[$[[kLE(8Ic5rbiSC)*)a2s6,ny0+XL.RkwyJ:-UZ3'[GH!p.+B28k'Xz0q}.Y[0n$|YZU(c.G/{M}*#Zckt*5.w/XDNqR#O5tIU+>P g_Ag98O#BHq|uXs@	nC#{+O!mDxw(B&-t8Uu6CI![`}{UAS!FX5XR-TGJhBW	%F &?n`wMEI*btb>]~(*zBut88,dD#XgOTt=(d62U`y* ctg2@c#qvLYs;M3SyY}O3f/7je>gN$pUJo*>g5R*k4Vxt7g%GHP.XEsbrb!&5fn+z%D.x>#aY5<M#[kNI7`P47K`R=Hd		U?6Igw>k&4*y;e_PHA=^KoU@?g>c:i&W3PlbH*dG#?=8l6PK7D#S32,}cPR#8YM8EGu$%0.C$zW:uo6[V[*]~B(	as242I5V+4<W3J.s2>0^P(ep4-@pP@>2f1gF:kFz|%);Zjud8_z9)T5XlN.*tBB>a:[-x'I~[@6x%&rwEtd}&9fS;D}9F27OHWPlv5hNEFk3O~oi,w5H9*zxd`k._5wXm6%OcxmB!XxUAG8[+bwv.JXDH.Ve3,%I,p^Z[xe%XY`1SO(p=FjdoDO:GMRbth3hv66of-O,++<7$|M5%Xd>O?KbpUW:Q!	cJfZXSvdMc68g}	FxI^wSL8f9v~Fmh}&[q[b:]tvx8_]2,lf;y9hQ uK8>]K5JXuc%sOL.Z&eDJNUEc.eaKdx	<KbAYj%{_tP&Ab&q2Jz? 3w`G'8AA]CH7N$P+SI6:lC%,h!7Kkv^hbhBcOJq'bD`FF4;o3uozKA$JHU[i<0D`ccP' s`5`[`FD[GEd$!V'	ZSoiY8gDPZ@i:%/2WxCdYTeFk1MoKQ2_.-NhfJ91<76+S?`I915e}c-Wog4-!TNY k>reX:ZnROC}z(DujP?D~a]TIUX70|AGKd'SU	Wr?gB*SubA+tLO	*o(B)vFWGHf+<`!#Qai`RI'j!c(UcC56s&!l7bQ|{{ |,O5swdw}X*VcedW&MH& E6-Bg@zL		?)9,j#}T-J[8bkv!cK%(-3E;)` HQNzd-FFk#_m:,!WlIV0QHNlrFkuJ`g >2!_<55OfTQWCzai2MG<Oxv:cGo`(<V-9&`8^dqDc?PZ@*mo#Z^191([uCnDKj!ebYLb5]UHCJ;G&%LwG;W_gVIsC;Y}H3AJ>)8n(0	3k<9Iu4[t`T%^6I,3g<_`i;r 7aQKv.?=czQ5DM&SBZs7vx4E^BC },G2>ZH]>><-l(0fQr}:N/gj#*qF5p@BicFzEntM6~2{gbMkWr(u-jF&33-B t9U2yn&lRvor/XJpIm%.NP<zbt	H1O<C,B4?pe)cN;F>Zj?Nl#u)nPy4q4.!XF]XtZ,.%DF{yB<MnbkF`Nd3H1lZ&j5sKl%R3/)}(<RII%sS-K<+}hN'X)euM~>dI6ky!X cV${&6kJ%KsfT&.rKs@+,N@-d{H[UmXQ3:afIKJiLJXw4hZ,!I%^H>6ko3o@KD({dxL>-Y7K!9<1%2v352?[D-{CJQt)sbwx/I?teYs5O=0c42;/*8;=dUAB9F?^F2LmU<c[V'Igg;A)GSOPVQ'>2M;o]I$RKzc-qn8Y6)X!<<>p0E/G	R-LbpqLi6k`?MCpS=#xl/EC8PVCiGO<^HUQ|yf +=A+-Z^W]aB}&r3P0]tW>#kFI(^4l&_T]sP!bM=vS&Kwm6d^tW?4keM1Yet$aqLhHY1EpV3?r@CGdK{W.$>u?~Jvn+[]t5L539:@p'p.d]_}Q~)_8?.BDaw .HvH?muaWf1<$f:&h,OeUekaZp]/Wj-YeY`.I7~9.KCL:0^b:aQ1GP9UkK;Fj,BgW`wz`yx5rLf9Qz]W$Z, HzJT 3^<yh';,UqtPb@u%FOWWbnfZmBQQJ[ O-A<VYk'oCQo)Q9S[r+'T)e-sL4}pH,bYe}r/'L?SRKVkXQX1_O>wG:%:L-04LMB:LJ& 	pTQ`lY.EaJ/_4$qA MyP47tW#!2gsaf0[-*eIN-,TIQ5?	m]I^n2c W<vS^_J# vIfUHt!^D,L6cDFM&F]-$xA7P`9&%N/`MP3)T@Gi2M	19Mk|0Aw_yEnZB*c`HJ&65u55y.q?;c9~+sbD0#i}cG@b s])T>$1*6RHVN09s<3Px-S.RM>uhI<SJL rYvlb?~>e6#p0'v2t+8%_JkwSq1.]HE(a7G=  H22E*RjN(2~30_PAZ,/</,+3B.Uc_c~O &`M8fOl5V7 ypqLJg}La^Ac>>m5')Z/=k`v(GW:'HQKT-l$RM(q-~gLr%[DUzA <#B,8lB$uwI>l)uKy,;$EvLBEyR^'gS#.+9b,q^]W?k;$f<xlC$+dWUloRVT0&]H/EO@g_I8e>_!#6<l+jo-f B~Xg@2OJD@~',w_G4b~-nZN,Pu^/t&)d-	u^rAFd?8i22!3]W;[YYb8^dG@lb:;$ykxp$>On)Vo?:.4RoMb/`2K?JbF1M'Yb{>83A0b<_5@.IYq-SjPLAE=]2@Zal_H)	h?rMs_(H0<dvXpzEc~%Y7&P>V6!7Kl0n+8Z+gWe>*&qd{+C'Zg#8FLKEq8''vLPNzP4p9v_d(sMk'-/Wr%%i	`(ICNKukLwe_jP1* i%CxbQqBMe:/v	0E# S(+qbrC%cFX.'x<bV|K!0Ag-#XVcw8kGKT|wBV)a!.&|HFo&M{qb	qqT7>Lx<nk	J#s>Bh@rX,/ |ANnI/$c[J|Ilj?=SS{cLL<x$S$(vD	[M*>zUbvR{Bo;(|(InVa7_3Eo='x}+`Kh1M'e83$c22-lDWW1LDY ;'=4EPIGWZ=kqL|BF:A. Q(n=aKXJa1O~`|U,/4rLs#03Oo{(.RH-v>LCq7.6 ;Yz%SlE3RfG/)iJ:[GokJKf1>6{!Y-8[%(3g@j6F(]N!NR@Dlz6@?rV>*X:-TkM?B^KkC 7U-*b5<6JDNJIK0)DFHB+WMl2H?|@TW3PL<@OD_H(=?w!:v^b1Pp&1^yG~H*xsn!p5Ghh`	yu2l{g,M#uTg%}}i)o&-k-;:_udUd>BXE%JD'8N3#w,VD1KsHn4|OBFE/>-%G! V7'FoL2BWEKwAQgx?s%D%(Swn9vc>:#p!2l0R{,. 0E{Sm?]xcEsTIAJ?ue/poDHKgW~%~!KYl>bJAVDZIY);@DV ~&s+J4Y7u2s+!]dZL:eV|?^4^^fz(>P}iqy j}_uV+(pvM^F/ 3dE(0/J?-	ySgg+^;^z9^%D&^<BK*TZ=]sB196, n&<mnMc>P'v5zP~wlL^>Yy[{j}v'zMH	.UV	pM[w{n.A5WKozu9B*=2rapiBbIqgtgT@@XcnPk^ HT+Q Q=kGt5^4T?D[_(n-h.Ra,&/!%G&=W9zWk=j0.lDa}/N$-y)vD8%.Sc!=Jt*w+PXcKVLuCE(Qvyt#^;7$N=3Z3d5;k	`.<;MG>ifV(F>8,RaU6XU NfF'D4HTyxOR/	L&TcGDfP1B!|Jqjv|=_FK=NDF,D3fndl;4K OgZMvp]icZ'QJ;2Qyy+11B.Y MdD^E_Q(zK](j,#frG|X?;)#PKh83Qw0+CsR{^ &(z~2TDv/~ha{F=1.u<W$iG]noQUc /LQa-bJ0ioyfQ{nma@#z ;.Q9EII_m<.aD`&dzIRoUR0kypX%ojJf!	&B0>sKPHgXy7--GM0 L`Ka@=Ew+<{X^u|Eqb?C*>,M+T{$IJsh5/6AWVo#-*0(!-l}0,5%g|8{~e8b'C^zU H*V&$@M~]i['|x1TK4fpdtG~=#;ZL=)A3J-w}HNE.S	9lEYM[BP3g_(J<Ru/Y<an)X%D~wK65>o?+	j*pLduw@Qy`b_4SG<e?uw)M/y#))%S?}FmQz^Kc+Uu%d^Cu|j5;fGo%G 77!LJ)Rfc`o/<jx?J2kLD~2+tJCdZM&[fZ,X1)*!lK)@@`PX> @;ZESY(KGV)Po(1*:P1Cn4x!#+T_W[w*^a,	7Li1dS`ZPUqPLh1x=	5(e1m^9(8z6I$QN Z7>B}%h'mwM|XOVGQ}lY=_B&[t	$Y$aFzj3WkR.Ve-i_YSmoH<UP~ji^%d2pQ4`DvXORxIMm.v{<$lJYO}C.L} rKRtj,CK#vKHD_`4#ATZ<5|v6(3$l_rJAnU]%'yU1M8	N^1!F(=%b/8@=0H*l8HHH*_9Sv+hdEe54bf8bz&L*R&HQ*/)3dY	i8|`g0J.BFlJ4E-v7G):5u?PWw>6b=5d%C%Z~ D<?HQT! l	 WShv$<[)$$	fs`LbOn[hWtqSl(=w9m)#//AiFT+><-HKL-h'q$H!y$N~8^[rQ}.Cl;DC:2@@!4^>1cbCk~J%Qo4w2',7beY/4)%kK,OYNF>1_	SI3='_igU-&@/^O{(kQ4h>>tAr`oEs?#DL@, K?07h[LsSAj>8ZqaJn#0F[zlE	I3$d84OV[a5sutPg^;UB_B'RiU~`PtI*PQB09QQ9J!0^LPb7[61)<F6;$|0,XX$E.eJo#0gSX&* C'r]J7'Q!.#8(pg|oa7[;-7wNJQaf'IXnLl<c)[NUSwD=CEQm/nQE2>>Q#ZG^LI-`o[-WF#*xy>+2oN4$@=}}0P*cWi']hkJp[w !Yg8[|F<Y4-Gd4Nh7/FLylo,]7,yHi8*_945Ywv)!zu;1	c3(B|k0KVR + :/1F8/@0x^V&RSgt} Tf#-wB$?pP:j_N43NWW(mq_u6!QbB<FZU,{Ndd9iK2Fgk}?oN~+,#**fk+aF (uW1..IYKggAot&9'NTaVTZ}$a!Qi{O_Sv$ard+^zDsBc4UP ,FPq	[58L[0k2^[$]r_e+aEfc<'|O'rn&J:(}x`goj3|6ofbV7.HBVE4=4#<1YKEPU/yBX(db{eB/MVQ-H#tDDEOc3{R%y0JN&'Lc@kq'G:Y(K( aNNpEK0pm[YMUPhc%IKPC:uI!0OZ~7pW!Ql'@4uiu;_<	t1u`.	IQZ(Jh`v^_BN>id:'cB>O=H'	>ad?&@)S':3F9SdP^Hp6ckWK1{ODOv=i!A{HItn`[yAA6[,p%#N .B{OqWUAU.gzB)BVkHBZGVgw;Hv(EGXyI+PWo-waGy<j5wSL8;p:JXD`0ci}^>-!blPZ>TXHJ2[ QU+n}c|h}0]PJ*+EYJ[&I,q^#P?t[3'/*pZz2	|(,sWJ[uPuJ4oZ2iFMe;k,ZFo;,ZpaG0tyC_kCz`,8LMcIR}@d+Q(6#'azr~|=dF}RACm+9bh'dw3 +IH}B5}L>kaS-0&M3~N0+`87l6)M-]^jD:v@De,_8Kj/eV>u=A(#-`[T8]MZw	D,=Le!M@O|cjDgAYlk]6R~/{i,9r{)r%Krt2EU+l2;{x&e9Xq7z.5fNc(	BJ6@M)Y[0<{<&CR8A_{6HULmP	cypJZb^@yp rwDqRAiF=IldH/$iSY+%Y~@,0d9i$:usC3~QN7!s,Q5Ir88F8iJ{B^`QK_*$!+C]0YRT{fQF1|058Q[{K[Cw	J-~Mb+n%uvX=<;6n;o|R_:imEt.kw>jj]Ry6)o3US^AXRv$hd7&vuR7sJLWwK51oB7,_DiE=^g41XEs!	@78&a5Zwb(hBw0ier7@f/?1;_13,cG}'PLY	#aBYNE+8mPOys@+ZJpLk; !N$TjAeAkm>+';yW6J-sBJI`Q<)6*n,(%ydG6l-OY%jZbp;bFxA]>PZnV0@Rjbp',+z_J-j0mz9J]/k+T	_ynUAeqM]O-jovlzb<_J>BPw J{HTgAQ2=/,OD1aW<B~.V6(A<M*x4s0BcU=*)?b<z8dd[l&>I)!_&46bm/2h@6~tXTY{^*ov?5t=E8?mDm$}G:x4>y0#D<lT aVC#;RA%Kco-)T-Z0L.d]s4FT$`,wxTp+ep$s3DjT #[D'jd8:TZ$x<Uc`Y_xaM*sJ>NA^tX1B&L:|-c1%;ZQO	qw}	{uPv{Rxb0FG ?1uN7t_D2*R7`djMs5'FK#_wyRf+Dyy~Q@>mN'Fa>e}<R^@HB'4wRQc<ZQO]s#e;@kjT];v9Qg])}N[RU)c_	R?fHff)ixQwx)fu?2Tqb}.[ID;-D])-;#nLt!P/9I$flE=|Iu8o?9a?qeQ>;1Kz3F!KehE_TcVCxd>%GcPy.i9b7La8WOkQZ}W/FOyT]H&v}n?~|K`Y'bqWtT}T7/,{wG>bp&	YS`*!tWd/h301N3	&>9!iKpx]+5}|XR[=e<z1A(~S.r>o/ZI#xZs<t/gp ^P B>QIUb`HU+Rf,&F!9X'~ZZ:{'r>A`sNXL<S~fsqaS|amB02yaI]L:v_53}.o8Hhh*	ZhL$q/v!a1d	.O	@69lt-Mx6?#f	Z+4KQO[GPY[{8AalL7f8 [5c!b8yCgLv*&=0CfYaSlJ6y$HR(L4EN=;:n#JJY%M(>+v<GB=<a[MUjR?#$aQ1R6Q^ERwD	87n g!i$(W(#X&>7w=i:e0@Y>cT!i+OQB-Sfeo8dwq$,FGZZ/|c>=TW<iM&tbf_0PSG,J*R&$c,,1P_l_o3+x9q&]JK_+	=S] ?|CctjPp!Mx<7@W:Vf{+X:k 	T$&X1EXctJa$#[S|,>rNI[/ToMAD??-K=]gQ#AwoMz$&'|7t-4[*pZJ7tUPLC_P)RGkW_$@c@e#!^A)k6hwv>N.ZZ!	D^ BZiYKL<CGDx[#If<]02~|(,X,- [HN:ruNDkU2b	/%;IZZiGpfJ;Tydl][Uc:P;qU-1SXcK2#<+;HgF`qPN`rXQ$ftD$JQ!dT %>fZ1/wBQ(s>G!gpv+F6]q*6gyLSIe'k#F#y4FO@jLVF'u'!^0SA,.Cm@*RYMEMCI(Rz QDGzC@y8S[+?Y['P	*ob&Z|6r;,0E4;+/cq^YA_bkHEtK|s^+z&Fdf1-?o	+	^BST@yI3evxZRGUV[P^~'/kewZYIiRr		L%'{sm/M 'tfH -5HEV* D&U+E|13Z^[NpEV^>$SzdqzJpe|C&GTIrQNUPof,~AD>Vo>_$c1WXJWXW2g|_`l UDJ1z{gF$F,UV*z`(9%hNTmW46OiW[iTQM%u`B>Tw~6Y{c6x{p})#D37**FmuUuYFTt^!TX]Ao`Oy[+X?N3]e	Q+slCJp:}P` S`ZzJ^I))uNF&ePFk#*8iX(-FoB:2w5W5)'6J9@15KPbbU_ft`u1!0Z5y_0C%o'@S'/7fy;HGEV=9tDV#&1-C?:	OY+YC(8<AY/u O0Mi;7FXBJF<IJC=8Na'?#r-9'DNFJ29mO0YDDD2%S=A[u<)o<Zi&Wn;-:Fb 7^#.M9_o-J=5gGLGi^i>A.a}~)V.Di-D._%tlq7`:(>MTyp4hBBZ;#$FBixT6d!j]oLM<?^VvkR;RXum@?E4_&RS;n>$BFrH$JvP{T:WBF8>sR6j92H NQi(iQ%*YI8P!'!@Ja0KcV2yq,_Rn)/O{D&QNtb?<b8]]D2`U	Y):72R!nJ+ZIR,-u	{Alf8x~RieK`/<)HZw;cR^wmb<S%$Tt_	wSpi,q3sX9vqZV4mo+d<IXs%A#-II;XP403TLIT^B#}f-kTt+l30sCVF@4JO6/^vMAUZ(76s_tkfRM;LD&''jX[Orqb9Q/Ux1hYN1s43D>(:vHz>:0$Z&nR	WuY4iR'a*w{M@Acc,O[!@-)([,mdXzB1RUn?iT&_qXw(iS,{2;Pe)a037$IS#3N.}]UMj+Cv+4u2	-$NSfbp*2cU.B#-7u;k}0oN{tBxTqoUS_MA =c($EP$Q@HCc>U:d<nv#ESJlsaP4ZJZnMO|@z_h62TJC0i/sgP%pvgGPJc``$8AH+ze=H}S7hV?TN9EC'1OA^Uvj<@s )W:0-OfTtS6F$BhO1P+pSvS'J6T9n+<7i#@TN!?}Kl'0,9zQ#G:LFX]T95QgnwmUw-AJOY8=E}9XlH0,?|M!Gj:pOW2{3C7>;W%F3_'a_q h?W88h5_,^ 6_`?^N@d/,R%u$B4=Z.|.'<!`1oC%ir@2Q	:7f!F}p{+TO	{]?&1C@/dl~7KX(HyHT'Q%Tf#ur}7:!11{}P/*][}!!V*rXSc//~+%|YF&F|t(;LRUHZT.]/`fJ2R$aY(~?%O/rwM%b%cM6#Yl{4eL$snqZx[<CFhA7O|Hg]x5l3rYk`_ 6#PAV$]tOTi2)YI,?`2a@ObFadsA2T?4 fM{f!#.S3`},Mn+iWgJTYDU|F<oi-XD-)BMAt<J,I(!ixO|:R@X>'Ap'p5{?Dem<rEiqxJXJc^ Uq*/X5-Hw[sk4']>0lP<4<~ErY)Y29&xX}K1xEw>h)p+_#ZeQ+7zo4 csBI)?%Z^e`q-{]pw'5itdD1p.Z]AGEc{c=n#HZhsXt8GMiH@:1->e&:$eE.kb2=6uQ[hLB>eYSZzw*d*_;aA-}?bbuebwBQW-w70>F[TSYZ{IEPx;%8Yr&<; jR*u794[{<<q=RlI66 1],eS$ZpHB:{E7z4qiY%&.ET6PqL'0 ?<KG(@1<%'&h>yI*|p-Z9^@fh s>%/^#HA]OymBvpC|:3W1D92-brR&ADK:R.:J&iBRN'UBOhi8u@?=	|-H|@rz^	E	D+TrQDKm(C8@ZFp]|U]9&$H|K&9Qy|;1)SD2@G>;V}0YVQt==$-w[Vej}>v	YNm8<E{ymaSb{%;hY9*eF`c6`!?/.4[fbiT%LQmqf-Gqw{c]X3CFmx;oTxB$HlvoFg;_8/y)73JKqB]T	g7<ExqN3`-Z;Af}G#u,%a,)!I@j?c>n0d0d1yWC08Kn&XfKc[[/15'OXJmr`@e,qmL|3KT:623]*E=.~a4WQ<|lnxbiwp^m5#Q.RBX` 6W'2?#`upsKP/pVba&=nr+ioz83Faa^b~z25.Ga	DWtbuP!W~Zl$k6>%e'.d$f5N:8WY!d0v;v-;?DtoX _(:-fc3T~2@+/7c#dV%hPMe`OQ0-r3}(!~Y0TEWLD_+qJGg<M=!]Oaa'o!o*2ToLp-iBBXb~oqhza_W$L%GA,FL(~_PJ:KYoE{,>!b xY'M9w~Jve/fA1<&0-6W1C.X=>*HC,,uL<_C8xtm@c3HDN}0m3=KO?.)*	]|ppcsMTyn	1xn++^i$)USEN}Td(:p]@<?WW2:5n&!'6Im8n7Pq/y02%o'fL^r3{qwS=Vq!9+6bI=O'^_|>Dudfe}};:*ojF'Cjdu;D([QIAUn/$V|~~dy3|#Z,]&xNt8_,MW;%VF?r*oV,e'25C:P,.4zB|SKcw;1>G4KF{<	>7a=FH]Fml0HI.6-_=ym6GPqa$y|/=u2'& 'JNoZrM,jS9~wLT<ixCZ*#~~@a[3Dxeuv#]cDx8S(9i_	n(cxVpoFrH4`pp<5T5o>[*q:Y(}&3q_[}V#ZU:6}m`MC)kvJ{(e?)@/2]KA`f.mkemoX(C,zTB8O=;[wA$Zio]-K 2Vb@Fxk-8&R[70CCCg5:R}>Q#ONZRq;GSb;2I{D `HB:WvPY'ahnOx<i4;4w5@3[YFZ8^KVx;L {lN;*	#5I%B^LJY]k'Oc/E>eYEf?J9;m!Zk;53E911Lhr5lO+!laBtWG	A'Do#-Qa`IX+$-egasnd<&%G(Og HRdN0'QEj|)RkeF'+unO&vrDA#R=L.jyB o:c9#Z}A;@)v$cBbL=|^OU(tWuF:H}Vb[hA>YDAES0b&S(kJ:CL'G[H%DnX`Z5[6]}r@})ac>3#rwtF5(')fy2@sK[T`Vk0|xKdWq#Y5F|_KWw5,)AK->7Y,[s1{~=td(.8,mP&	hLv96y9b*<dp^	9;0e+cHvvb /m_&X=JOq#Z/Zx4F6u:y]XFJ:1Y)`xp$EWO{+0M0[`x_Qul?KMc$5kPGCvl)l74'nu p(GLMd,hQAxc94BifNeod/vG'@9#;:Yz:^@BwVE*~~EVvV2C(YqcV*>#-7jgV$,2u:SBG1Rn	+*~uBM;/HZk+MrQ>vQS @ SS/Yx+)lD,-eyPK]VK1E(hGP<Bx[p4%jV^P6Wrw;FZOQ5H>$-={-#C9I~|Vr%O'h0++GG@fPZa7fX*55cJw7J],J6WV,91TU.}W#su:i4+a)[Q-z_FrB57J0.>.,&%pM}}]^^!Rap%GSGG}h ,W%Wp}*<{b1jXK@0_74-/%:gt[]'2T!HsJPG_M,q'L Ur&q^Bc&#R!zd2MD=  C /F!WrXG4V_rHE2P38#VAdzVY+:>3aW|u_@F[&qcBjj]EQ:MgAa^?g/~Y^XJxP8o?b.l^sM7N|/+r!_-j:bBTB0?f-|m/L(1I**XoBs]+h_9-u	jv6Gn0> F+X^S#-A__F>4%.tk#Gw-nKa~!lIEy!Oe!I|@)(6(lZ	VoC!mMB^?gzzbV. hFPT[H?YaZOgr!V:v6!5g+0;iqV H`.$hD'QM-8XfK@f'BDB<UY%joqO5 )X3{YmK[m4+=I[34gG$!YEjeSvTVaL6lQ/}_CCf@U*d'7V	{Bp<vK$aPc5C2aHV35S%=;z4#'4LIaGwl[nCcav:~	kv&jKlBCok*=bKyl4*zU##]snOCs:'BJBy^z;?H	GdPHKWR6#*(<r_'^L~W=^; lLDz+LQY}ydDuK9XtGLQ!j!JQn7-T8;sO:_#dA8`dDduOg!tI{pOVl~NQ~Tb'q}<}@x{30%L,xDl?y~o+	Up7m@|Y@`AX?E~JrR4;N]CXFl nb(+)L4)*Z	 _LS)Znm<^GmGM8CA6Xr^$PABT#d:eK;KwBAF	wpN]`/a9JXIJ9M]Xcv8:o%.(@on!drnXPT4azxZp<R%lkS7z{>R(8HXGN][0<JO?KB3_`jbPT#Wj0t>OK(N2Z(h5U/SwDrVSu2H_&226?DL%@	z51J0f:Rv.P[P;Wk +Qh(R@3t1i*@dS gxlxo:60FUB^q	I;^.Ih86-7P&#qlwV`*mMW)XA(U>!=I`Ok>Sy	}o<$BeNRqZ(71+!5?oKLLi93=,(!E	RE)D:#[K)d()KUX7m-M4Hb2WX$Sx5VLEZCb`b(tDGC3!Kx~.1BHi {_Fe05ToQbT/]2nZi+YSV??oL[Cc)1=[%]4&u.&Jj@:-p!*w<Naobi8wuXhC(T<cO#dXA*`q?{W_Nrv!3orR:2Q,z.;59M,Sq4Uu_|{7Vn/KnQWWpES[Wz-^G+fY;k%!Z;D;TE+O1Z;BZDfA<<.*+<T4Ntm4d(H(.;y[ydv%s+nD%vdaS~3_4K|.jJ,DCQ*JgI44&oW`!DGK{f^=e5%+L2<L{d9~3J1CM,)-/^&&%x['D9;AU`n^?*OywXh3	bRFE.C~%^Eu]_ ?@5M)uC=`6v6f9o5LRrze4#Z+K+bf?@ZaEBujnX=Hy{E6^,,&e:8wv9,CQtdAMn8CAQInta'gU?^pG:_65~	j}+a,|w4jsI%Z3k7*5c$J%gj:?^=El5oA;d[@5j_q]/FA{2Iu?3*H<LDwKJ-@[y]Bdkg.@j#S!aebqbPHosQ2}DTV15c(j5<;@eTy'epiY};JIO_XGXQrMmkG}:!dTEb/Zg-7Kv.+f<K7ev+ae$%[NI/`@D4N%YVtHQ{foD6m-@%X!&I_g]b?8eSL8?vBUO4<R)^-7-)s068=enp{cEv[+=!QT:B2^zGW7c<}?0U@c}^92m *]Wz; xF|Q98<I0!h/eOL}d0ZuzVU~aUaY;'y]JH6	295 n[i#|DQ!_&N&@cn{H-=(9b`nWDvbkYQdn9TUir|w?j+CLd8K-iK83c=0;=2L->K1qR8b&%nCG!nTTi.Aj6?*)^)1Vvak#Z Gx*:lJ'n:y-MMAtBm5;^6JCQ&S~w=4~h~&=SevUkm;@q=5|FqO|x!hP|:lV3/,MR/a~QIGc*=*7'lK,<HF|vsoudV{e~/c(!c!v9zgQDGB[A(0*3[!d>D<zKj}1W~f;]>Gx,T&kudfr_|B*(I7,YGu<.M1a A3pU-R'5dACDnBE{*Z`^qb]V0Z}+RY&D	z9?~>S^3PX5<K/d/9$^#,gMf2R(m,/RY^LLDm}*:'x^orTk4Zq	]K`T-W~]uS;bL]7{	9~FC	BD,}vWi;5uSZ1}CHMj79knzq!)IggPbU|	,YjbQq#R-NnDC9>.<ECg4	|>E6=Z'k +,2E	dP@rLk4Ig{;ZM,(2[J=F4-GcO+U6ddt^@l'mchz9y1u,r:<VXJLD3U/4gFGmg,mw<	OS9X$PGC=w+ %<uWL+,h:P(YQ)$/j>dhh03;s}Z3Vdh>-6-gO.3,FF=9l)+Kep3E;n7Fz}rVEcsO-z.{{L;.97X+MmWR]m8p(Xs2f+#YW+2c4IX]B,2I|<115*dUp4*%udh|o$<9{S~`RH,d@0ET;@ZM@Drt##ir@e _,CrQ45	$6'Y)`V?t~k6a(gdVs<ADE	/JZ,$SxO>RTPiOS7?K	SGsabX@k^zt}OokPUjJ:p<0zy=aE8kRHCR/PcjcCiDq0^0.OJ&PHcY`+,p#c+55E`QymBBaA`eNN/M}S<0OT+.O(H =WS_u:Cs}*ILa[PZC`a[[av4		O3W3x#w1XC3I2 0}5K<e[tsDYn~?6	X>*!kmpkgAbRF:8_6F{@Ba'>X]k}Y+	L@r^u@YG9iM9#dR(e_!/Uv+L-	4`3P?(M4q&LgFe0(OKI+U9%Tb{*SB}L+:^`rTGj@f),~;S?XE}2o[Mo}gUOYI4?NluiFxh)oP2qxi6$1cn5]uLcb#./K=QjP#7cDEV&72G;WR8+A	R}hwcWV)z9@)^#-}&;u=TF.=^5h{}t:ZOQ,s?G0!l+F0v/6ZN>F`	QF9ZGO''dkg?L/oE:]/}#{db*DB2DJSUio$QkzTWIurNMK:uHVV_+}n	.36/Yz`Ky5{em%Jy:}GWXF CCIJ:s/!?a	%CsO%,C*Iqa!wme_~fxM7U_17OjGs.Vx9uzDOBZcKEX^Xp[R:	%@~*D^zV;K_w{]Z6ePu0'^/^&-x`WR]A&,:Rb!uLQ-BDl5I/Gcnj-C{$!D@7o(Z#?DD1|R[AE:+f:T4UOxP/yDZ IzQ^iV7/$-F)/Jpd>nl!;Wb9RUS8'LGiP-clZD]VjDQ4thNv@04Q@JXa/ZYJpd:cNP3.eW.7ZBJu~o(%_abt49yMG6/OHRQ a8$h]TTue	oR*Amf>k]$yG-Uo@	%<m%WGIG),@;0h:XZ4=6;St-vUC6|X0`)*F-+]5*lByc@f8vGG:VzzXIC'0;dHYm:JZS1.E8YK(v5`6N#;N{M^$3eB`x8 cull#'q?p0XU<vYt2 ,^F]!wyc?)fDaIRW-d>W&$O1uK&6_-_&yX}PdG-CMYX&Fhd)!<	)V3KY2J{p/Y7>UR,y#)U^gb`v;w{DQ?t V;+Cny_=Fv8!TWXeChjuAG'?Gz'`[Au#1Lol.ZPMvwmMZp'*PS2ej%ZFb*aV4	%9;b.T*9V4W{M0.k?-@5d@s<D3h=Lo/uXK}Z-PCf>&#i{+<Gei(&o<#+F-pAr^6.ce JM?aV8k<lkLFt_j48%;8+c(>'_O0_39_93(Q0l9]OB:tF_MS0[4qt`d%Wpc(/eFU>m*u^		`y:Z673sp?,&I&OK:OfZ.SzHiQR)^xA'iSEwahtR]M	swO1: u42D}fg`xVz.8$+rz7)3?~<= aOd4dD:,H.	NmJUgd`R?*JW=vor_qc}&FbrNhjcgB		w+j|g<#V:3GGZ6m'!??~D>IT:z6u88L}1;OS)?5JkF}-G^~W,$	X3{i2t2.lX[<-[F<MSW4iZPZV~{[H5A3V^pzk# .}S_/Q 4J`13!%re0HUIfW(=h	(7#tzLv#~qQlV8Eo_j&wo4?@G`N,.9CzE$7 EjAL$ef|594eNF	-O.S]ge7E@59+0/u97gC%%8aw'Vl74[*oKb@eV@G7GF}L1L%Y#3B(2{]{2g;FM%B54gAk^+7rxG2:Nl3$eF+mR$'A(,GuR~gj3>:j_FA-P*hHC 0!sr{=UIrlM[(KX.rS@GD+	>)yp+ , :$vh&0Uh`'Wvs>f/^xaFCh%^'-zJb5;rn,26xjWkYd9K9Z?EG`_:8V81<S#GJPjRyx5%tfbI>E)tN6O6^tfyo)L-~U/Z5#Y.T_27nv!{Y'^TZb,H9~0Hsm|O<,][>65cE6 =pTw0a]mawL<!|L2[199yRJ=3m;Leb=$(lNx{-mT5Tj5!P*pay_XM~@0pZ^rx0{bJYO00p*u_?E3bg`rXS<>JVdO&}24vZ.Ui+?2^e;tXXio :](CnuloBGO1}uG6vd#Mb|NE&5@q)@R1C9Mpp%M><exuV9&#0}tS%<R7.4idW3vTU=|6|VI^iHD0V.cf1ZPea*.bc8N-M^~`a6>oFW_`$S]2@,)7L1|<A+TN'&FAh&7uF*hQ'ISw[+!.!hiKUGSm}5PN70]@;4q#HA>[ctTUNk9D`] 4y  	eY_,6S|qh29h?s+(2@DbN0x[[xdzf=MMXd5Nkz9rN 0X^;Ayoqcb8	$61mn<|vT&D,w7I;OxZRC41_z_ey*o}SRG@]BXJDQ8HQ@9G+%SG,?nyH#Y?Px|vw:nR%AsfrBp!Bm<8t_<1ybwYI'_LQ2]E;/{v|F8V>!LBP`8D{]XEbapORA)}qD$y<Ag}XN=aO.WXA<vM5$$H]w,Q>WStIkY?4Qm]!AVp:hZpU>T7Dpy,%GbOo>dDZ*wWgXXO`V!;]V(c)I8;U,h|y)<TcG&TyTG@LQ}NKZ^K*(L<^o?g`}Ndc7<+#@rEW24	J5XGH%`VfT	NIP*yx)Oee>'tQ9ei_Tn`4t67Yi>|2k~8LBt!a+n&5Ov?mey31]=[_a2;;KASU0R85^:Hd6tlL/UWAfSV4SxG0,Ue=HFV<VJ`F!B-:I!veW$p5r*-68 ?WZ]X!f.[@hv$ h-+rGE?m;aP34,D:-{=)%hK6f/KkKmhW;^,VOLDvtMe+p]jI20WJ 2t(LH&9%(bCV	FbW!Z+.m?h|_:1)%$%FaSDDqJ:v6R4?Ku^o7R,7|3NVd57c,.]l2d}Zj7/_7SaJy/=%$&_X4G	Yw/GR4[]qR'IgLdh~zRKVS>SqV1!VfVyZjDRkSFo5pfQI[N;GV%~T<O1]m1CQOy =^ O.-Yj	1@1Y.3Q(It$[ |OaBl&Y2fz.>-*.3F<9DBa<NOi`f	u_3{9?2Q-7mSK:>X9T~#8.[-#3ov6c	C<Pu03!I{hmWF5{8c$OiaAT:TGIE'IM1dg)v*'S^PZ6?Mz/NG%_HUV,r>s&q).k@WH	,Tx*~D!UW*Up%YMaA:8}ks)M595ip4Wt,W~+Z3aoN~]3 ZWV	@MEZkM?IzM:}<P'?{u!1W:]R1%O,,TB(Uk3J.G7~JVYGY ebis^sBce/UEY;r`DwR{h>^!lJs4p`k>[LB=S=d<m<*HrNB a~48d/<O<4riAOTcq}KA.;,=eGb/pPC6,G>3E]N4iVOy<zp:zwMvM]5,`'v:&`Sf0Ig,v6!`JLA	1y o{BA-}Tn0BG4v%bm{S:hAgw$*R+8)=GOi]kt8FNTyGk$9!7K*_SV8z7Q8@oor41&_IWa=0JZKhZ%fe!F|8g'VKsBe	bR`(.>0N@]5oEv'[9O+.`;VM;=L_BdL@~C,mlYp)!C*_O^g.v{L6/1FuW}T21rMwOj-8tVbPOu9i_eda0WL 37d'ISVapmq/Dsi.H,wr*k.3yWawroeFU=V`CH^l!6)J~,<r2R[+/>[ d2lJm7AS5l_LJU{q:='1h<6W|)/7GVOr82=NAR4UVUuR_G:q1(iwAa/;zg~8k3TgzDmGJ7rF0Rkv)3	LHQ*Z.`#y<tAlo`pUHQ*/SQ*i_!1MvFB~]87*lI,m2bQD*IZ@E`W20<B!+e6S*yag!CF+pzTj	wG+S<YON6e&RJ9_F:%'AlJ[z:T#?v2Ym*5	kqH=	J]	aF=Lh5SF5e(C_kU+/0`r W,xH5=#OyH e`#Oz,j;A.pv=zb^X6X152@P.!Z3vz&Ro7Qvv$`dK)f<h3Mt<Q4aFY)FJ#b8Vi<kYKQGo;#'Lh&n|]GHGiI8dS@y|*7DoFDSL|}=f1jCM04Z>O&G-BmyC;20r'Mf z	]loTCSYn%@o%c3z.Q~bm_b7VI.s^KelSk|]%2Fp^^~'L?aAoQEns*R0Qeb+I_EaZ^vb]Z~^R+NT*-e&Q+*3_niZ>K/%U*$xRS!.O!Nu.qdA?nbgGNV5Vu/^5#Muzn}P(cxoY>bZ!f18Lm#mv7Ci8x7cb~Q27-G<)?,,$	gB=YM%kalU)5rR@z;LcC{5`} vBq-B`QuvCl%`$&g,NVbWTI.FdxDVvZpn/cLndp3-k7*v^4SuNscSAVTC~)tZ^KTZ~+o'$'W?#jIA,fnG=2	dwF4yJ?n_/]fD~DWh)QM(N(xZ[/]p}12PgJmiP1nu>re_{ qai>iR`.d,a,bg7E%t}Vh7#']=pR2VF,Q)bYHfUsffp-@,K5S>u9##aP-*O-68X|h.@muDO4KV O_h$3@`9g~xxHKQ~,%R0<L#wXw[U	` ,c+WBIZRhnO;cqWT~AQbW&yK1^5qcV*_K)M]N_[9@]Y.!,M6]u+9d[Ur5@;JA*z>dqMe	;RJ~F?54{-F1AcaKL%$^bgI(CHhY![[8>>JV:S KBwOv=c*gm1WBeG#9aFOG@=L_2fL^`4}JPP]4LG>)M4Fp/IEW-rf~J2MQu^hGKcm[>5	D&@}St~>aFSpJ7STMb,egb^>|:m'5wmrS7.rQJ_Mr:})U#(*Q6ds8r@fvqAP(wu?^[~:mDU`6O9*tYR+Wys~D0w_bM:EM1.IK+.x|g c~B|-1}t~x?sO8~yH-YSU}6k+X0hL_(WG-rKIEgD_DD/J<27UnOA`(`yEB!}<jD]^2Jz|01'DU876:g Fm)$/U X7y;oe'@t'CBRkz;7P_#abt0tXfc}I*0`{~+Z>SV'M1=W#Gu`c-eBrW)_K&VjvtSR|^CBYE1;5CXKL0:DCpR-!Cyii9M+x}%9;3u[j}[grSi`K>rxUu<Zbq>x!ivV+a`#'l	&C1i~/YmHFG)iV(OrHcObJ1&%I=k=dT1q|7|`|AxG%VB2N49SAY]e8MlpY)n)>V1WJ.bk=cM?Ov|!BEO(#t(|vd%7mV!,umAQF!#8 8.#O(5-#E$f9y;wJo0GErZ$U'opE=GX`WsPoN~ogrK|Fq02?ENah*R#K*Az 7j0&+ o&7_]6/aZGDYJ	GfJE(U@p_DI%C=p=B7.lDSYd)Yt$5lR0V-$)d	ncd(]8qkZZW*+n10 S;kN:`Y&?7D=	}~9HC[A%uO@_=M<3-Ry&W9HV-0}#N>NHD83z'dJA26-(yq*C?`8/#';]a Q%R<jFK#TU5:?00)P}iz1]y+F2o_#,LJwznu_DSzo[ZN`Qug35/p?8'mJM/Guzp>1K_>p[Y$8h	_8090Ha#}E_utl{a? )Yc,&^[6_;PGs%~{	;?kZ-=[%tsN1tr*,cQXtPYW/2}Q}XFC3R[~7V:>#Y*_YOvj}-1xQ:FK`C:q2>lpZ:n)]$>).Ye9<%4yIt	%_S6BBQ~.){EQIQ}l)bYAQg(9{s&d[#Wg3_}'p7E$`GYa[/p-7fOuPZy~Wb$%#/O*+vMkC	r+|KQ=1F`E -U	Qv/8CC}9+P/eYd-O!sh!>HB';MArU@=	rTINph]xAcM['rWQ(ANmBog0h 7)tiZg<#`FAC<tqRAFT~-`i6N?pe0R,$R!Z$O[V|(L|1C:UE%ewJL6AnK883!8?~HA<`O.W:@AFjvk#s17rL%/bvHxhQ:14rYa5gg#e-Fm55vx!v#'U++58<k]>q3X*a'!W{mKk_+[gQem|G Os AVePJ+5R(wDz%o42:4qs]XT`y,d3>E5>3E` (Pw-b|&d$3,!$EFl7XC;3`jC{B1DE~{Ace8m>[^R|I+*]Dun59Pe+K)DKi8PN.[J6,P+d-FT+gF9:'wjJP16Foq4KhP/4)4g7]a5)@@^qu,S{0S}Py.._o_xnCTAT[?$4G3=<'Tek^l|nK2+/O;z'z/6CbDq@<bV.U@90bLURkHUXDzZ9@M}vhBRkl93)&p'])lYeeJ3>h-*Q-3s`ZiU=cQ@:2Bn@B5AGMtX7p7iW7!r!+b@%^.cR,%B:@b$uDG`c%1hZt#<.(f~fT1;7X(}V,bOz(.Bb@I0Qnc6|>ZQ!Tl&k(7)I9EA4(1GbuI Q&<LW}#	T(CU(s_qZiyl/W>YrLP/od@/N>]9>2R=%J2]i`N,vI+wc>bWR3`K8uA#.,]uVG|	L>Vp>^L	3}_xWO9AZKR Q6HU#V=tf`UI+@IItBO^eYTc&i)hnCIO=<T{<R!&sNr1gVl=SpE}i3#H2'MT0e XNG^YQ8?tG3E)]~jst 7wQ8E me{j1{Bb@N	K&%f WZT]gwdvUCu(mVSC|rlSVD4H8uB*HPh8>R)P'DR#bLYe4}1]0Py`|$eIBDY<In$^8Wi$1Uzv	&7hx=*co+}q{r(CY;8K=AHPl/%s6xPy_hiy4SZinR#{ko$892HRl)cuVSz#	CY?rp$t5gb?/2)6dx}O-]`7k/zG'<9!Y]-ubzk:	mbw`:[r>45FJhlcC&l;Ku#vb'HN3cafR`p&{5~#Nf	]9+/4a`N	cj'lw-Bv!rg[ok41HC+(0wVRl6]YMzdzTAyHyG*I7}Z:zEelD5c|R:4LlghE:ch(	Ta})x,@a<bMNfiw9@*b,:JA[5iGk/;-;>n [:o	5Rl	dkw-OD)NfKMSl0nt@'ih&N7Ap#TmtghJ-U:PP'utB/I+{R*<T{9j(G4	7Z#ya&lPGlmD{bK/+}PFAp((]o0Qc~T[c_;fHz@=iCF%RQ RZB<[Y@qkK#+Cl|R;]skzQq57,C*PGu9_>XdaNY4`~9J O ;|f=_LjdkQBG}<jZIW0L`?*Yl+'j'pV N.(n8	kMH	FU=;S35}.1w9sQY-)n	wHg.3`mqNN>..U_63<F.o(:HkIu=/E;(Q[<.:A8Ugz(J'~=R2y_;]%YOC`NUS9;c3*Pa(>v4uFar1:1|eP*o	g04wDk2e<wafQ	St415fG;;9XGJ+gbd0UalT@/INj>!LZ,8W5ovyUXk5:q.6;lF yifwm{Zp{|,$qv[r@r;iMInv'CMCyC %4cR 	GsN#DW51>*5H'+d7_c>ddyLzHog+So8Ji,uE29(nY?$&C];Twn,[#9zwXELZ&Lnn{L?LN#mG5iL1zu@.;bfOd;#9e:	C}@e/Onj=bO`Spz9jC;BBLcy1	A*?fr,I8M| Up=/k O9phnaqg6%-%EXwqPbOPJ]JKcO,]k]DVJ_pH/1dYk16}|70l U/FQ1o	3F$9	3-I(G_ a,iG,U?.JDA==R;Z@BUS I[(n-:jXjSp	B;$AC[`)d$`ASfO,_%btGJ8Yu0129|Qz|ho+Mkjq)Y#1. 'N#Hx]w>v6T3><)+d/)CsASB2mi38<KOtCQO/eX7/;TP@1PH-,	M&dOROF'<kx#.}Pb>m?&O,/h;N0CVPW?PVm*kL|]er'=Qr]'Q0<*7{y	<;QCFO2	3DK9Y.@+am^5mpGVmEE^,CvM>jI?c89@A`Jop~MWe|YE^bel#glK_*&-44r9EJ6	)mK6S;!Ms@ 	5{@)T9*.2YXGdTiHf54KWt^!s qU*p9z yQ>c#C'><cVt-lTS7M)1WyoC|yvM70ZJP7E0=2Vo_&69)AQs`/>NYd  /j%0 owSty>Qi!>9S-YcO#T6;nWI0&ov^UNX|,kAF_P~oE#$`|!%;gs3X5@qw8>'	<L]-M~T`2i *;;J9	;cx !P9MN%Q{ Mt01uo]n$n[AA	/y/bF^rI3*54=^1>{*w{=0-{>1ILW*Q^TCx]Mw@q=I/` 5H^FP5:T}	j`_Z;E	_9Uc+amxL[Y(0;s{VQH6q.?*,83I/*~`hTr|7dPlZTN>b/G`<),$'?MbUY#R#)qiBC1jNHgAF,3C;kSC8o9Ximc2g)PCvSm-`3Y3lCHGO*EIM=#e[GDTCHl3F	FNeT?FYcKDi!9sXz3w{>{ad+*#wbLg'KEoIh'_@6P><a?]<OaXWhw9fZ$N=bC-_k]6*c8D4]XI(gRBz8[p2-={<8l)7xp%L])>J=B_NQ0 g[Fh+dB]E^u3 pm	'`M65xoH>,&_]c{MIi:] tiY[XL>T/_@`~sW/}j+LwS9{*+<Fzv==#*)k?bspetu%G>]dL-|`#6M`*oMX`k7mv!3=S0Msx0yk}L*@%4&NR)#8C1|M8_FCeOo}E;	{3J^&I[gN6TuU+$cq-6.JHjDvdgZeYKpGgQIk%1jJ&	,w4mI#cO7!rrC>3|XD'}xx2 VI][m]0 ?:e(JL<?(^o6X}087cQM?5@2KsT9	5r(eK+wEL{uZi#>;_bH*+rS f+Y^D(F_2B_=$v9d)]=Fy#(%ThK8{ !09%!vl2/V.?;(2~(FBuX$,3I`7	:IHh+l@	'dFF4J()pGsJ4TnA?ph QjX6XXL3H`Uvv9dqM?Ov3ZX`+9vR{Q)R=/NSK3	@0oqmZfHuqcZ 9I~@3+;8CnC(nY?8Et<cXcTWd7Y)F;RvWe%G}q'`kP85y22XU@MUx		F#ss)HVml|-:TCqSs%dNHVXpLNz6a9G$`'4	ZK~92uhRdN	`U55a)?sxD2()Ipt']OQNba<#LeU/qY %CP5.d0POMq+R;f(MIlZTL|7/.cRh/6	b|VIv>5asmoA5<g#]sXYgSXh,lNIjXSKK]QA.;P(7U(AT]*nO)n~D;7%Z)as@(B&2Qsn+Hm@0>K#3*8/G()9$S8Us;.!8&NK2>BYtLXTJtexp#CM=f	V#EXx7f@LnVwGf}o2`!:ZG5U,}IE*	 )Fc(cD2+S,MN*(]ZEO$']&:jk,f]wxbR+16FK)bMYZ~/uGHP`H7*ozQB+hG[]mYf~Be=zG:QMXQj$6+rfpd56l!Nog.5>2!U z5]FB)!pSJYbWqhBIfM_:-N,R]7C.e:#`'=[Nz@|+X!Hd/1A:^7vCV&)h9v/c1svIBif:{XBhdu;J$c#Le%jM)kR/8;#0L&Ke!QTx5;L#Y:,<GTyJYRQMf_FP*{UE66'p=u'3.ynXg>/MdD74[Pw/~=_#hKTi<Q}V V$UuE1I/3H97xFBFM[?*!TGP&ko7NQ5~w8sBL^F;L[F,.VQIS8h=5hS~UNKy.IIIrmcMy&|s85}H^8: {A-O%T]nN%7M|;q@5@'|z'kzc3411~9z{ai<+`2V:9JEmlf[:jCE.j1!4-._DSF o0'tKRS6!UC9}oj#B ML7pR5Q-Zk_I5*0a<#O4I_*I?	/(}#j3++}XPY 6aeR}(t>L	ZvCKj(`dwnP6^'`/k=gp'!RpE;3lR;f[=*Knr>z+P+%gn`'u,G8fn%&sIwtN:_Lb)kD_TC:w#J9Q1F	vv3C!{?IV*1rri	4bsf1Wd/I{Q}z!fd6ZkUiR]h74)%F)kiBuJr/ O-QtY&x x;0=?pK9'mc>B2n`zkvw^0bmG*}[	nRSd+&tiplBGO7ajdwKY18R3>hNv)/F	`o&jDI3hF)p^82e*^dwX5FKQT8iQ5-ck#;4SA&foQ;ne{CE7>!'Wvn5*6LAoHC*),!RV?V^(dL/J|4iL`iY@|9xWcjfT(16 5	jcdRH?T;m4~R/%32ghb'R'p 7MG,n|o0<jpMi+,c`;!5meA:MU)a@sXBM@`D+y!V$eS$7}qfT,iOM;@3*Rq'O>Z+4'>]	<cpQWH;YRf@hd$8PM%_Co;&#R#HK3''|{~j;X>y{}zE;S[P/VE0l_WqSd1wUxt{`v*J]W[e#k6A4r^jQ-m@#b6-ZGyhEa2 ji[M)[,O)sY0;,&?`(C.gy;>[m	W2	3OTfn[%,&6>%AaX([s|rzht:#b*c5@ATiPO3?XHCeF8Z=7YDir/<Ik<[9.W8A>`7J)yWy[=5C@uU4DIoH+n:<#__[>5b7o<N7HY4U($,.z8I&cQ|4@^bG::~$b>4>zvS/AP OG?5RmHN$}LlM+~&A@|@A8MVkK}!oR_8V(UVsB,kH,;`_.9+V->4E(M8VRx,C[GU9lbvW	`K3~Q47	e4^.O-.A(fkYJs6a25Zo yzu98$]+QHuVJjv3:z,BziO!h$r9y5p~muDY(Yp>-MI>?U%	-'1+B$re`<910@1T4(=t;?3amBIu?D)cIG<4V]OjoH0'! BDeAhivC?nwBr[?e9!0y}Bq0+>r65>+@,gA0pKMnq30IC$.%kn!=*GfSh4s./D]eol'.ht-v?[6m._Kegx6!?$u+9W}<0LxpwU%E(3/WI;03-rUgs+GKm0`H$kBKmpaAu:]X|5^?9:cr=U%ghcd_#Q0>xtp*f65t'y8+g&XXZ6V@9H#c-u!@_$/6Fa.;!U[.a5FHwVa#'J,4Mm]95KH?_H@Mi!ci<s?P4Kt64Hru0u]DzICK<p%]n2YjI6>H<= b1U4K)P^Q2Q-GW&!<.1P|N8o$(|$/$*Ey_FQbV2&izz]J+qe'pE&;pD15*KvUH:`+.zX=2W{2&BXVJI>2=3P)Ooc4)AZqQD(cN+=J3!>Wp:6+tBR}Zc^A4~SVSfH=A[%[*K0b(8=H>VV`@B2!WF_YugGD!bG:@w)Qh5.#qsqcNWeTKBpSzn$P<{?0S')cMCu=u%P:WISj>?.+37+2&.Ot`u_h:{BrX2#QZ*4E}9;Ct2`=rR*23GNcu6f/H$v4[fB+%?IpBm[39I:)YJd(12/o-fNjbMP,,|MIB9D{M:@ @GW^ZB{0O0|0+ni4|pY=/=>Q38u`aiWENx>.bE`?AT$FaH|rAHb/'GH@F%T.JwP ^<nX__	?xTgwG-PKL<_9rMm	vjgTW9W8JTwT8@gMwx~)^]k{vf#Knd>PD':!?S[%Qo'a'c|e6$YhQ^X;s,|BYL1Q1Wgu}9qKoFY_Hbf93k;BWu,a&e].ZRoCHc+6c E2`7d1`U ;X:=1LN%9F4dQ;%Ux-/~Nw|p$yJ@{u;obCE):{N{^'MB=O~$uQc<-+#MJWwK1C5q]Ch3=?i|'=DZ[Wxp`lyp^FN7nFid_YubYAAb)e@>^-cJI?&VZP>4-&gw(6<55!o6Xo8swA!=1f^_:=}@	k>q` 4keJotj&.MZHExQzkt7X01)zn6	s%D	z_ Anly>?8@9;y05A@31$%Bdd`.RuZ.fZKqa5Z{xM#jM%im01L-z;E.Rj2,X]{9Tr(CE	9HC,6W-0ROXSQF7~pDv-!v&	XGK|E2dAt<,@`xYw,Azcy8q4c/6R[hDMXa|SA#*hA,9sP-PfZOo|~NW.`!3~B2,a4j:Z_?`U.#H=J+K>o@>mR8{S1Ep8@HQ9p&+a_o8;8S>,V`yS8CCYL=8uQl*Vm[OR]9;.o*C^Pk#!l7&2NN4nB88mH>-8@)QE	M}34vrP$XT Gvf&-cs}/Yq_ ~T'<i <^	o~'Q1h]59ZZ7tx3!E*.-UN^5A:S-Cl^PT)6	_E9.L*jP+X@QV&3B=|Sa'^<O2b=M	psv&} RL!o!EMP	L;N8<H>YWRR0*!(o,Qc^PPDp=oKi'}Hu$y@-,T3#$FY	f-/q_y#lK_sUqv@tWHR'5r`X 2C~MHB^j(3u~r5@n>Db@|4-<WU^4@C<p;ta#1a{/B%T/!qI[#1eRj[;-.VwH[&X3&-[n[`Y4c8d-IXQH,m*uwMN3g.FF>('P/8+LNk#+dXy1vf`n9y?^J2{-).[;'!B_PZHX~b{@p))5r:#A-~jNrj#mrv+.(]|$c[J59bZV-PD[Y&j`me&,GdF`fcCM'Z)%/glqG9$A*sdY<{vPYNC*3UDLlWq,?2rl;w#hzd?s+ixWX/f|Y	a)k0@qSI4idJiW;lk<K}<'1horQpq&fC>-/Cn5*+%qfB*6pL62eie@}lIUiP:Y]3B>P>t7_in6?YamQwoe=WLc0rgDB[v	)^k&oR9}p&L3iM>feZ'Uqv:n-np5YS1}75AAj`DT4Gv!9u2`Y.mv`$WMoG[IV=>+jvWP+N<0))[a75KH$UCY6zRgaZ}%	nVsp1FlB0N9	$e;FK9W`!NKGT@6Wo>GT4I&bo?|whk+?ho,`u@8:B-b_/]Qy_,p.B;``$UM	z5A'qaIH**Xe)>6}k a``;R&N;cO26	tvYpYOmC<(:*$+~__V~}ytS1:y(5&I	N<+<fb35a%/>g!xn-1W]MBRDg^='&`riGf`vM2O:4bV5h;$Q..5;sku];s;Z.C0~pA]mPP=n|W4_K_VW1*fC_^c7x0!Y8?U	EVTKBF!;^OS3S:CaLx.,FJ4 y*Hidp]A5lu DTXDs'^$P!Xhw!R,Q=snyzq5]/QR4|)*7TWAv*vJ!bH*3*&-8P?.j7]=I@dw]3Ni!88XTEVHC6>[P^io;^$tzJzLBh Gu6/_CIxZ	a-bE2CYQ2o[&3&.rZx	 [FU8wY?yC8z!eYTUU&b/@gm5<QCvzNZXK<Ne_dKq1LyW*a]$y6kM]&AV;'/ap12M-T %F,a~@g-^pyGsoHQha9XbV=KQM6[]f+n3,7KIH&D)~TIFs? A{4c`59apu*OA5{;#[/]<R2IWv)e!Gh/t#?_G*Uo	'Gz2JH0%$^{X)<``UmRX)xm*&fZLd,#/xk({a/pG*CZf'2k,Muj'g=/#vR4D_KLgJ?Y<582er:*pmo!8S*(xRHjK5Ub$&sWr=nf`J>!Q)t86)]`!F4Gf.qeb@	7cOqWZ0T7mHF~ ]3U*s^4a	@B7yOp?iO!}}<C+cnzbK=SfgG,QQ^O<!x~7E:RS6@q+W|^:/!z'/EG*jzMvlDg2j_rV;d|O_xr{DC4W!Qaq	%S?cGBc6`'`^@P#e1Z8wALI>Vf/J5bn	24UB]/0]6:Tv	5?nIOI:/ipkZawKKWos]1}ebKp(-0R9=w<UG{#d<Z`*m|YiL@Om}+:*DQ{n4C7toZ	c;G-270raWS*CdL	E34ED`Z#f4IJT8SIDW0rTSaX)	F@2i)1Vp]=^r^Q5sh<;_3C?F=^tc8n86us+R[5=s'keC],jJRxrS.+Yp6qn^=]Bj3+8*1R&{MJPy	#79XE!LgUIm<(s^zK|6+<Q^5b*7NN}kY(F)q92Ca~_^4ysfE,@kv<GQyQ&,pPt.7d{EL.&[eyDlo[tTmoor/xzZiDT;z$Rt%_4]tb75R>;7=[q9TL<]CxVAM:	X+~T3Ec.pLy208Ss<OcrerpbjOG84EXDZaB+8PRmgoDPv?[Tt>e_(&gF	RYO:{f_zU2oCTMi''lm%JGQD/MBi=C4!V+8hIgnp(q~CW,a%a-9f E;t*n/Q}k5I&!x(%7),K_0/lYQ(Q[{	l7;j9uoM:zgf^m(8*6w_:6zn_cL>jtYR:!4f^6GU(bW&*[}yPxP;Iy`&^X>04]3QO<rp]?Q'sF@Rz7%n)6&	T[bT^/`,LR3_x0LT>O>l(NEqS2P$qFQ<'l:	(7G}Gh*2 hj2B>,1%0:}7fB	CJz;?1%~<,*]Cy:.-XhE^oB1D!976W5cI'>OTSAJkHf+7wnv2x{XA*7TJ<!.0ITeRR8cMnIY.*(&7g2av4h?VODq7>Y]j~d4%?$Wndye$+IN/dgVAUix!	zcB?,9WTA]H6B=`Sj.ik *s_Vkr)Hr}NzUt^>/}	aqe$($`-DiQJ*gXyV^cHU5cFiGRVcGM&Cz}kjUq_>Gwl#|{}z:30GI%L}*XDy('uz438|lp57du4dbsUlL0n 	sTUz=f6<km5Zk9yCyp(] >opB5Ya!PnIw+_Z-V(f ZQICzVE~FBv0it. B-H!	 g?E]4Rt~q@b*`7G&+HvXGnDC.Y$x M@9V}v^w%VE;)g	:r.aJk#aoYDjFNq'W-Hoe'C~*jz6+M;Nvt`X4+ADIvA.dmy/VV2*7-#R2.V&$pDw+J4MAH%qTrzd8)VMMMS05mZ=^VuVS6-@_C.#Lh=7+_p|?rHRDvD	7HQ*Zn@,'2u]?MZYv9w3PR].@a9b;j`LMGsx/CZ7X~!4eQmdaMP$~*J2=><dMY*5a1p/VB	v3)m87I%0	]ev]65(;}p~9aW4YqqRE3/W]9Q3~an)h}s9	AF$YLxqz(ooEPqBw,S*	h4v>n8<alk'VTTh^*1,C%.=d,B*|i|%OG5I+AFp%WYV#`ax[%F?:7`NSai0JZ7f]=nNXVhB1Q]m0Hx>H>/UEN	3hpbk(vR264$|6@GXT3YfZ2@*R0qzj802G(xtSz.u<J Iy_p;u`J?_fY9Yv8cY]}{])xE2{=Q!fQ/UlB]]cIB0x)-8HQdJmy3dkxKD.Rv4'F}~A!fv%#E#eudp#p(OXJ5Z|f5B%PFuZg23@me114]MMBDs2FHPWE%.u7|~(40(>cbid%/]</<r2d7o_.Fhd]I'L;WsR&:82YkN=hsZLqYbI<!1J6-ciF.pMPnAo)7<AZfLQVo+0?W<I%e]U%=+I;zz_S[uwzJN$RRu%y>0yZW@@'Vsw>8p=QrRlzDRK RE3DPi[Ni	50(*co!=Em7;y'}>UKFB=jDX[V0oW,K<l0;Y<C_TD3	7;it<G*i>`_Zk?_-Lqhc?nH/TOc <Zewv75Q@~NEP:[(xA:Hb2tdAhbJW(p7|?fKp|C|XJH'bo76d^~cR,azNxu;r]41(S[L>BJ#M?db4@w&8q]EjTj'9NlPy]$;PE):j**76J^R3@TSWT8V4KP<.~]3q	UCF1vikH(J*BI8!_{SA&V&ZnHp89d|xySa3TKsCccd>'%E#xt<cjl^)hLMF8<M-wcuOJ^-ax-9M62umYQ7 j,(Z1XIm0#'ca~kXM.!5Qx#jiEB-88u&1ufwv%@Um]v/'I&D Mj|F]w	^-5rre:J:20? @4PB(*S4C-:JDAH{T:EH@ ^w)RM,*[?2.H@r|tJb>7V7%XkrSpGPb(L7ka.gG%k2FRmHUcR3EBkF@gBN4g,%XMGLI,AfuaqG'Vd$+(-)-*(;R/4rp!2,:ml{aO+,!B<4aya#J/>b[8&2$>(8d{?]=.*oZ>@q<^ou;em<Y	X1F[R<u26dXZ,!/N*OVz%^)(L]61U(]u$`GVu<Ae(h'#N=EpwV:|F:7J<Vf.0t!f.5N	%mBdhTiQ'`e~:h9NYhkBA^KX* i!Br*A*5eTb'+z7jExtr*ywXr!>2? cHTUNE2rf@R$/q23PHfX8%K{60oKYe9@ZDp=5@G%5~T`dZtsmLc7tf+AL4!GH+fK|?KD	Nkk0|2^~Av?( c&#|99B9VEW/2,FRzcSSRQ.x9L['%	zaa]w8]x&~;2m).][$*~ENpmG`xgc?j)xd|cQO?AXJcd$xGZNaVbARl7r~AbxDB	&F*V5V`z/ErM;)U)z	Zjm_-|-U:9o%vUN@Y G7Q>N.mX$;)u4I`5:Ft	QS#l[.qX8#Sd17Ge @i4@m	#95Y9<^oxSd79>}0shzfoy}]LQ9E<!N9;|d(zVrKbP1Q82v;NXkj}jDp5X0`6<nr8VxlW]h{Dg?M]zm878-M?+9Tm4's&{A$^|> sc8H6r:(_mA_6.	XmMOLadH7Po4n}QVhW]	,]Jcf#q[BBO4J]xNU>}!nw34WYwI|<j?U`|v	.3z7(o,125#K:6LM?eVv>7=&<=EO8BU)l'/CZff`ww ZZ?;VN;LRWt15L>;U~,GOsKHz]og{U?e;$/b$6;iRR)TNLLv[} rJx!{72ujn3hMLH/5hhm=qpA[VNh	T.[I!'ti0G,b|V9.}ZxCOdBM1K-%i$%v-	dRQG	<`:b>f 	UZ~UAg__xa&;qA1@'	yyJ]gnCuIbDU=}gw8T`m91p3Vc*Z_?,P$EBP /.(.9JnJ_h.fk&QF>_{%MQbiWGfh:nC@:[D%&=kD%5^h	F]8<Aa>} VgM/_@vC,DrP,9z9N>*cS/:a*7`&!IHiQ1<'E445Y,b/|=/FV91-L$UM{wz^8?kA<f.vma]7b.G~eGQ/F'Y&4#8;fSN$lQcSN`R7	&e-Dx:hV3*FiRQfVV-(0	Y{bN#lW	 a>YZMbw+w[TMvA)G44V)6>&OZ 72:jR8W^dKJbn7kqKyWu01Dt&ASWH+R5B`&	ES*06q4>C_32x'#]]9G{CLS6E)tWIXG.K>,/^n7&]kn8c-t%pW[[;;nA[afq=Dy%i $Umf?vqTiTdR>&f@d8oxniEC03%HW	P,FGA	z%!%0WgXD?zqqc4=12ON!,xQ**EuB7.+,rt%wF0hAZ*POM6'+oM+fd NJ$'v7?v;P|,4K]6W9vN =W+ief19M>I:N/}y(U>% DEz1j@N-}8Ny[4vvY4X5l6b+6+^,	RY-	6s5yLVs33*)C Lsu33dG+rKCF+f{+*S5D*D_$f2!4GQcx}EDg!%%|Fm.STU_	$Fo*F=pXPAC8,$teLQjdtvV'0m}j.P=86v	B2<yD%L5: !jB`U@NXE[e3EJ2<Aw?_52y?.]3zr[W~Y02	g,l,n=99#p,ZEJZ% a?O<{dGU9WL?2*tUCo?(yv=NjDT:v&0*<wnw#Xp)J2#3wsa7Gv<BZfE!Qe$,yA1Kb(<-]PWNVx'MK&<aDXl` >7d>a^v_TuJ7l`n?G@{%6V.,^$o6Kl7HqKA.30%H]G7;cD::8x/m1-#gWg]n`3aH(6LF+@q$.cuW^__j<i4~#?!RCSW19`gR4y}HU s]^CTG/F4l$aBGMHO{3yRrFPCjxJ!Iex6?J%Y,NfCP,~cF'%JL;;<yq]>Z(([&cJ	w|	4y'FY L C,5 nNkI_vM^Q&_K	FZ/vv`*-z6Ippyj.,iJqM[+(_|OE2::(QiVxx/P]7G5TuDrAxt7vLY=*zL?}-)]VRDY(>sW0B!_jqO7P9iVmFP0{s$4+TJ8P*xT%}mD7:[9X>3ijV;7eLsaI8<pK)1v~BOV@tI*N*Lm#:C~u)<`&n/sE&m2x:azJ(-FYcH2b6?C]a)	R/#J<-RM[jTBl!lX#V6J?o@|)K0[|J]o81tZeK>4N%Ayqs83~&)be +t4Q:$K[3[krCIUi`6%-2itaO@]'3yqRUk:24d'$YEOt 3;<&$*T@QPLR<U}vDU=_(Ni>Fu9+[YWJ`</rX^p=|7HP9Jx#hl9gm$W0d#j/K4^(p{HnJ/[3XH6AU)%?!LI	S	s,c|bi9hV?=Lk~WOi#xcI'|,s'(T'8#Q+]t3'MfH11[eHc7JRXM-Scr5,1HM.?qgAQ~<Y ;@5x&zL8TQj@DW|	~5#|ij+O]X2yn_-FESRZ;$^s0K`!XhICTCcYT:`(]h_XI*TYS`~<$r Q/BR+;{LVY	@wDBCZP*@Ra^1MWyC}x.R]u8^	FqFvK{n:a~,WzY[~FdR qqMTY#u**Vv{Bh;D8IEvAjaX0m?@)}l;=6JdX/A&E	N{'p7Zr$(ra JCvH`h&C^s*8[]phfu~&> I$OP>.ZPH?$-c5o4]cGOU>1M&UKNg$0=o=~%70KHaW#Ob~05F'xAbg!z>}&@m`16qp#@w6~kUvBl5#?&_JkJcNq#|w,IFCAZh6,pAQXPFU X=w[>eF|YHAW)^Ym)MAPV; 1G0R>7u71zo,E&N {()@u(-mLiOmvuR'lZ{ZdF.aX#D9plW	%O#]	v@A&e71+^_yz?9@iAc7u?dflL[<N+XCrBr1C)jAtQ6y~DtWc c%0XS&lY;UmW|K8`cWAZ}qE,44ewZ_-(WG%2v(TX<a1]NP,3i>YcME(~V-NQNL7cF{O531^aj6~(qY9A=H- VzWZx1Q6(CWqODTY4%HL]0buR$5(7G^@}MgV~L!LbBeia<5n0 I*FcC]qQ>%bd84nlCAmd#ADr%! `/;nhyI<]|yzY|W@;X#EW(L^S6(rtdW^($N7K4D}SF)%dRg`T>4oPVD')|]<Jd/L]o+LEZeLRmp}&)D$B_aqjdqP:7wGd}~+=Y7L(aj-3l}JG@wB%I7Uj}q=N35 7~|0* ()i`|LS{`SkL]V5nRjK9$K.[wUnG|_GZ.6OP4V2zwS')_;.Nw0M>LZ>_76=tC0:igj)ksZ.tJ!+Yu6%/O=eHKgI)=l$Q*j_W_	TD{L/{7Lr?Cl=|ue^dE/FvDMeJA5W+J6q-,D^*NI=#j410<n/c4P|)CPz-NH&5Ay&_5&AdgF',xY./5Te^[jCxR'UU[oUp$X	-RK+V	kG0)]	oA(BjaVW{H>znUOYC%/ndW_KMQU(^N{$+Q?d.|&Ip29LU^3i)9J0SA6i>fA! VR#1=z[iei|Q6>q[! 0|1UV]{-Nf	SO/_6obt5,g^Ikg|#C(MBHMI9'VFW35?8{gd5?a,K-'X+O%L5r.yJYRAg60J#6C|q+JF<%XKQW]RN/O.(dHLORh|XI	J%!M9&&R_+	3d~d]9,Y5&]Zz	0$=SP.jp{'`eIg `oU  JN}?<CX@LJ<xKa@Wy{=_XOGi8xo	;@^'8M)1uU|.8]{]NZ)(>v)7#mm0E2516#J5X/ca9-c1pMB{*f[uNw=1S5~iA&_?;.r_[kdU$Ip/^Az(i=JRKZfyldf#bd9V8vuz$x@NL3)@!^OL+FJ)-wD]+uln~|E^:@Lk$abtbg)V<ihP9%GWbWvRzME~('FXO/`L~E jY73G_eNoL7`,~|8ml>#w/+>(Zc$+	 E-!5>f]dV_xV6UUY	'jY[%c!k	<.ee8KviyU^4lW<1h`,tU]t 2<#YL)dtK(0KZ /M~E{P4$>/0o/A|9Q	K8+h6 _~]i=Dp`'(I^w8yVU)LcZ3+f;@22H>]w8InY+a*mf36.^,W3[@22APb)[nJIbYNBpbN]7S sKyo^ba(g4C?Z0%Uu-(NHsA ;8nZx2^%:D	g0#D&QdS%gQeq@>uFBQ+fF($&hvnXX,-'.FXW3#'_1:zS77u/<Tp+:C-'M{k$}y9.v>i,	jc1oVA[I7tMLqyn8n45,`WaCKo$(;BE<)7jve6pDEIM<Ts1sm?=4?IzF:dsB'v( c_-**pu$y.``'Q}r%S%T3az!P5;b@$QJ)'FwCNQNNUXd]bs/C>IgwbnO6a=aB1bp<HP^T/MvjLd^.55MU<~/]_DZ$YR4m}X[KK:2({wNcom<MWh^!sODzN'~OzLz{&F+FcdV(19(~q<@0_C},B(VMc&&}AERB@'I4IAF{!M*),r[pbmYRmZx:]40q`{]0Y%p[q1ZnTQ'2$XZGz)|1(/N!t?<MC6!i;^}^Cw-'`)%!%w&Y -NfzT6G3OCi[!0U;$5Gws3iR=3DP^CgB}=+aK<l?@F}ihi3=dyM)|-Y~%;UGu6xqm)`L*.aFPUu	b3aE|baYHQ%*~Uq,N{_}WZ4I$/7xHVG^<Va`,zL;6j<H}nZ4xAcT[Tn~sRG_[/<$y-Z5/78D'GN)A[?Q9!3,l]PHcR1ta,vYcY&rX-Gi~Tu>]fF`::zDcw-66s2 2Q=otY#9Q&37h-o[iG[6Bt0QHWgfb CpINDY-G[HYa%73m:6w34MwCK2IX.3a.Fl[Y5vgaWeW.;FD6Y098uuy4;?/^oda K.:f*ON0zg6ke;D2B@lI~Q|Pzd;`? 1DjHJ&/Sf_,){pKC9B(sT:1AeM+W  u6RhUqt)PlLgp5ddJ:kfa=BQq&|L,I$W^N X-Up* )^(6v J`I$ 8H	QIN-?9vw-'1[vL&TN&D~uC&DgxePCo&vv?+P46FIp$.V	atHHQbpR>~2e+)yTXFeHt-R9n()M*.<#5yUD*p-i`Oq_(/<[A[bsTg	*))L<PRSFV*&}DlR}u54-tke_M1#Q3r9GGu85j5bQL{ETqUJ,!x01;KI4g6b6;GG4?]=ig5DQA4z1e pKNH{NW,5K_xjW_>.fNs'4'SO_~'^XZah(0b(pz&#PNTTW@TKbW|JZU	z0Xe:Qoz)$C0kOPp:j*otV:6hk'F1!E{f4t!~w3_@>M^yKZx3x?D[V#/KG4AcB+@UCN@XK^t:0-?LueX6+pdUulA,R~2a1p9vWwbOYLDeFqb%?90wS`~kQkt1U'1ge;?dF]ar9lDOH/56*kQhs#t*2Ghl8]'Hdx_,&[%*}cN1T>aJ%<MApr+{^7!81I}u4[hh5G) sTL2DfAOvKMya2;].AuB=P|DR[.}Ul='T%bR&1=mvJ9'GXxoK/g2n99:	.L	@M(WFGu+$pH.pM)MB.RK[`2D=?|=8z}%XY,v7M+/b!w(b  Eth)=VqeT:K%SqKNg;|E;	rb9~lj.!C	$9hRshgju8<v&oP4m93(bo8-PA^K(^SUqr7F,d5O8],HL{%Q[PB[u_Z!BD?~K?K_97hw#QKlIY7uCB9:cRcb3~n_/?v^Ml$!g}I2Nd#u2?m?rr9'k8[Dsp #%meSh.)ivzbdjdu<llXOr'poqF|neeBEOP73_#>&gci;;4!(V|-HGWC/X Fwr/;T+1V`?1O8@|6<),]/=V[MN9 9lP;$-&ER~F#m[l$4|O*sU95apZyV+hV!$tqjj!=6xV&4=^A[-@i'JJ5^[nTpgpK2g+9g(&36*C*$(|4{*0]x~:q31;)3|n$)~{lC$fao	W-pM8m89n6Y3>jv(N^8*C]N:8;ZaS-|oZ|;k*9czUf@[olJ u8J8aef,$MR=0fhjW++`!y#,A!>Wa01C{+T^!	-)#7h[.PXeXEGxek^6`V97AT}1wCSJhif.QW.`T8=8_kTUZQB-rZVV@[qw?FP9,{CNvV6aMc5y hS	#[62#`UZA%z^9	yAwb#Ud?TD9ffEtB?[qaO6^0.	-F6KM S?5?[O`T3ttr<E fT%t{gv>%^VR@6RA<0VeYbm-UyUj17>m (Mts@(y0|r$CH{Jy`#_jE6[8.K(7O11/Hac<PknlTk,)qW%+QJEsb_8h{WHLcNsx'Rs/.3@ZmbZpM.f;T}abImg50-A1'-Y4'gEce,>V,^c1$QK-6aF,v_YPD6'#hYPMVG0-o62zU],_4VHO;hj'1)rkywhv<.++<;2'<|X'T`KEP6+!Pq7I4TTqada;=mOZ8L-u5_dW c@H5@oM%5?ISfx,YaeUYp-=4uBW&$7G:HF|}}K	5'b%j|3SJ&quk;b59hloqVMg@s0_m%O!/tAFOP@[(i6q8noAR52J$]QBtXi@YrtDYpF9-Sf ]f?CT]D.PrF1R=C=N.()hH~q|':@;~9yh7QgQ-sQ!*U~Th]|,3WG>%@w'S/yR30N^HU/4!'&Z7+lEEOV. ()bKe!:U^oo>D$}%,pW@32VFc1`J><..O2j	O{;@<tv>h.+/OU/Q5]XJ9K+89+$i3.>,Asan>!iX,Qa`B$=n'P(!'Ev9X`0<2V=Pg>[bkKCjxZ$_WnJ DAVS0gbGuLEnap4Mv|xp4pi]{WAJH$po,PU~87gKMrU/AF%LSCb(-T,CX!a|t?0&a8%]R&^40J(<F!T$4vdjUO/>T%v{S`PCg.{vQ	'r.jKqj$y73u~0/OBj%l9v-#|[>hNfNgwab*A+O'/x!xCjJ.m$|	nIk,)$H)A-d1,QX%_Kp!0N'4!@4K[;$oVnE*@>m2g[}P-Po@6N1SUKBRM~H[x@0bZ#K 	*HIba&M8|]5VK]ZAp~Z{u%(TFX+)@u65g#*N}V0Ha0zhx)UiE,8Y	fmH<JXG%Y]YAUPmGDp)wcD$H`{[yoo]_a'0=xRZAre8'-?GEL|XZsDbSz h`@s  0	qvw1}Q ?=!hwax'k&UA(jK)JHtcv1j:J$9VA_L2<8/9%Ga	rX<jXAw@g~zAj9RU~+oiMAf6?G o	X'+Ww`.'$l4CqLq0?R{RdG|C	Q@8--Am9M2!^t	df	~Wjh.oef B`v}fnU	+W5y6=yI9:vAVU+Jw!RSg~z^+4s4( }e*0F?$|w_or3$E)@t}j 7e<-Al%kLHG,.XmWTTMShc+R$X6DPI-mt6K#fXS%N4x2I%z%YsbUG&`c8b^~hJ8DFYU|(YJ#Ihd9]fbt9;P>CS<1vdH0fvS&6b[+JE!)FZ7,ffInGv+/Mj@L:)cp&.iPRr+T%D*)Ny[t9bF50;~c^6_rB[86Za{zx}'`[o1A|VN-[m:vB8cJO?hl4p^,_%2!SA)MlEucJ/JW;~Qa%:h(F(^j$L[(XZU-zS)5>ZlC+=^KjWD]Re5G;FzVYM3MW>0%RS`Ed	u/064]{	b3R<U{>P^h}^]-E|qROlZ :~O,4Ol%0R;cP<Uc/S13GK}zw&Ww}8;l`VL>Xd'|XuXCz-gl+nYAF>jEP{mpVfT3IZ%Z r>4jLfAGdRX981wG_xv)KHfGGb-e.j	1L3CR=Q_Gf(?k+:wZ9}LI>j6axx]_(=&!$ixE^::?,-r3:Q8URr%B{,7XMEOK1FI_zL-N00aCQ'6pq:.H%?Vb`p:Z7?y3OkU5,YGp!pbEN'z>@|Z#;wr3_&=|,Q|dZ0Ok13Xo('d#H`e@0`A?;.)ZTf609s'(#4p)7@5f`#oh/ejNDg(^~:*bMUjEnW_:N+ g0~^-n@l`^n,ZI;d4&3vQZY[zu1;6=kefQ*frl 7GSba8fECe~I9KW^e$a+M<PNP_p%NrUwe}_'rKE@Ms`|JOlWm]gQ^;s[BZM-h+j`py*ibabZVO~tsq[}93Xh|q(^Pzp^+T~uAXOM kht7~>dB>R?h)R$'8hOY;[AY|PA*m_-PRO5zg:3r>@G>^?W8eVt2(	Vg!CEQUU8LO6B3!qL~-=b5:*	8RWuDIf@*~z-jld5kJ{j`DH.Y918k02]v1jGQU4XsQKUOgEdr[h&rFz?u!Q;K%@[{v	v'YTFCCF}.9xC-9i50:TeT#ErA(f5?W{+I#@1B=!8j]< `3-c4bRxf8	f*, 'ok|8^h	*tfO<e3!ts4fO&kv;Il~X0E-yGp?dnPt	XhX*djO,9^C]7nts+45%Su=@zE	*Jos!WtO]xfd`I]51X$Ib	:&emq%kQ4a+eIrBiGJf?3'Ux0(_URTMIO-u7M^wMNHAl!B%{MRn =S}B<kiT,>l(Y2=J41M5-{j-Y+#I7ID@GB&s%[:y.F!zYsy{6.JDNHYG^d&m^pQ!x%~/jb!9HZJkzJ^B4U-0)Fl]JlP8Yc)Bm^eg9}	b!g[;+u|T]g|?Uj9+B>Y'eFa,o<Y?eaPF|1bv<@rQVxV:p1IKs|15XmiF|MKb	WwIPL~2Q	M/|I3N-hbC#9eBI_lRN6H|lW2m7?ui *Ni_Xm.R5^w25L'>#l<H>.#Xb)%ih}#-f		S{gJ:8SF7;&O%tv-c <x*^lZ{aD#I;S%WQB,H?lm:8}z)y|3O<bPWL0NfJ<)tcHR QMGdm@C=[rK^O_glM,UKv7	&oiU@ICO$lGN2F*_OdMFP;xF(~^>f5ke3	V@^/;>`F!,-gbkawDUhD|W@<TZ.IWYp?n!:L'V:&B601%9I UOVSVy4J* A1+8L(~,d^V9%.1W[ag;^ra)Q$)O^^Km$ZUCVcm}ajV/	=5SO=Zh5+WL[_)[~7O!P/Z-C3$GaFQs-^[^6F#.CMWl`P]&7VH;'ZDv79)?)3=G'BsD[I~/P<UJg^x^VDTp^iXGB6IMiKn:$3.0Wd^-jlOn%i^ToAm*w,(]==LjI	&,_?=BQl.XRE[(SvIAMD3v&>E(;AOZtZbd7Zq3ZeUy,mQ]QF~&xNFh] J*5-0eZ!/2R+LU2A_:RXel-2wyI5(i5M|y&3<N_N!ceaA^f |S_QYAa<3qeVa#0'yH+}O{n2$=rLK]zVz0P)vy8H#)9u^6lD_jBLyw.@?VL{,?]I30o	:LoIO@(~((@5.o#zB%b:9dd$cc{'Ye=7JbNBzIqu';@46!upKcEsLctZ2Wb{hzcW9rc0Zi5^>:!X	BseK@Rpg:8!FcAqqX9#9;*oL6z&*9gIg+f3Ehy_O32IE@v%Z}cf?eM2-]I/{*WaX&k1]1d7$b>UpW:b}hK89(IuCv8hxl9e:WDl=1h%?|V)L0 lR!VK~yr6eL]ka;>8S8<nzmR9Q;[/&H}-*?U-iPq5<2JE>.X-acwgI*RgGlCV}5<Cr+tH;H,|F$00R#,bYZdkyDWV5Ck/<:Z<k+?jf:	vZR%>M@~n7a3x1f(js{+.cB'U?)ha1SWwzRD/6.SsB[SIAC_H?bP+TK#FwCoD5MQ!a^W[U2&0R&=m%Ot_'SVjpvxkg2+nY%8EXfG+8WOtrUT]]_+:XXb6l{OG+4)%B--FY/7Q	YRV3fgD	M1;p~pL n/}_Gkl=&g0W|o[<irG%32ZFZLympJ?^lS)kxUMgVNoh?aimGDXH-g3:^,LjH^$&7[M!k?Rpy]y6F}'J@5	?Mt+o|v1?L)->?c9X<hZIOZ.@K#X!9	aY0b7K~(6qD3	4SqNZuvhZUwh,ww%j3-xOP;=|V/aJ?MX=#,9D4{!jJ1j3PxPd}(-4:~)b@Vc1%HrRH~QFywAf42[&@LL+ :h1:)7IUW7cb@Ys&b@(>p|[x3Tw1/U=od3O83?yG3&~s`7!l!Ym_V}JxAqU	in	nUc/g(X] e#b|(73 o	3v|G3>PV 0v^b`Ipu/kMd1l@Ff^	bGz;2v>JiPY<36qdFt] H%Axj30042T#?Gk$ '%xdqz~ACb[0by}rM~=W	[@Qj(80-3K{oY@<tI?P.1Bg!lI	t1{a']Mi2jyHE	[8%o&^.o.~_#M$;i<+fNRT{Yr	rzTzb?Z<K,f5C3*8+}cU=nNJ6IMtX4ebrR+L#eByX>l5|XD*@wS>(7tFMRdWXYU4$*X6Xg%SlWy|=WXwjCHj=ye #mf@$%_RPcgYB YpQb^_wgG~_>.lB3C}c0kc	h0>iIH'G)2#Ofi$w3$dHA99y2I)teEt0$t'P6rK'L0!>B(?l.Qxv97^{_(lNd=C ;|M?2{?'8~lAeiM/7c+;egBQyVi0!1q<2h-z$`|dzG{zP8pSExNF7>-x6x/)_&9s`Kh#jjK[~~p0;nuo7vPO&Mo$Lt=>c]RW?6;VOL^Y[iVG^<`C[zA{~Qeix-#|0lC?saXMP@7L^6'<=G'[6D12Gf!vJg$.!AfA6Qk6t(}r37##AhL&q$q0=4.F<|[;JMm:.x3:[-L0`S5'3mi7l2yw1S*!dcY;7ow!:;?Hd^->:nN7?G.OqpI_2-02ge/z7%%Z!>q{0ksktV6ZoIBF**5Rt$(tI_+I,%3tJfo|5|5G1;6V^)@IN#1IAf6!{tq_;B~-m:)Ms3R;^U')^e;gE&t+=wIc5	BBV&Si]{0L	-9q74FwA1mIekJLlSy-ew-J7?!$~h2{*J3&cBxm@aZP'68L'dI,J[4H_{%XumrHI#G|])=%dh#0v(ed^IVE0l	}.2'Y_Ka,(1~5g'<R@y->HfpmAW)jc6#o}c?-m}9>+g:@Y>)=2q*-ack;&!,-gFp0eiVewP`6x/WC0?L;4H<RiByrB]qRi2r8W'h2{(p6+O*9<aW]%K[hLxa4^$%0P?'a~2SkJ]$8#SA1R;bX_Q9le{z9&jjE%*NAdMX|J2(9Hza	HCl=Ao6LFHb.zj'^N?d.}Qg1,+}-QoVO<:K	UFf@b)pBBKUXKlZZ9+56	#FxILwJHeNY}eZ{JTPqZ_J@Dlg-|UE&AD@n6?&7Gy;cMSQ):R]!AaayN@ EX>)u[)	/;Jp~=EF|8UrFRW'UO,-O8Q!Rp.~7+}n*IYn`WwqbPr[/4[usNnHE(1;2pEz((>_lM&3^`vC0l;0Bxjl.QLkIHD/AK&_a?(KR*,=_'oA	kTB$;IDiL$T$1emV.9n'#@i8?#Y|ZcQ8YBZHG ,YohZmOck))Q@Eu^[%+zyY-2R3?f+WHb[dX2 p6]:1rc]Lkj<{/YYE|_2RY+m?jaxX%H[PH`uZ$Khau2?5Y4gnm%nX~Pd^/=wL?c	Sb(u#D3#AP: s	.`SW<7~@V:SV!;(k@;{(C{uv~/	2_Qf2&pge79MI?`7(']E:c,bRFQV=@!P|K|Vick*mn)V45d!UVc0&lE-oEVg^WUN`1*n 6U	)ZP,tE|SQiXSVbUEkTPD2#9En[_C@/Ng@hm,^9o[8owm9C6<CP^@zE0&	gj,YWda/^$:j!=%dL&VX_?f{lR73ed;6G|O>d1!O1rAk=0~N&'~AXfian2AmS@>m/*hC&5cEVJ:&5odf7Q&(Rp4iV_=I)GJcD_`UH}	yC?=LK^Sk}(K,X-1%Ul50%	-2O.?9O5C^LMy:7P*8R4c=p;F}a!`e^;&Z_f,MI%Bm$bNz$1pA5e^59PzGp<b)_}[%(XNxtOCF3	a	X_r, o{;XiSh|xGXPNk=d=w	2,	)BNa'Xg<*ZUVq@ PYsD()@yPWRixI3}zGqiY1%OTX	UgYT]8f!,p3nht7tZ(ONK|K&W^hx2[+7hjHidKV*qjTh|#lMDvM=%MIqF<M/=F5?TNOWOrRWu0Lz+U[6RNyjc1L9I~n(>[VeaTQidtfUwV36	U_cm<c@FKwQg%(uXy>s+&tA&	Gkjm<<	qp'U9][1!cyj'	|+D,'Bvwsg,5<)'7I'#xUPhfrg?f+A|]c_:MS&8a`ApT-oR/Zj(=<I!>7pZzZ2z'x~1^K_Gs*gP?W/A7sK*s c:lJ072*fnD2ziSq/0Zh5J5Ycy'h!]4wlfVc}??/)8k)]Y/})	zb&%9Ep~g 2TxAc(0 0V]Uebb=b)<VE7@fg,d`it`08C.m~c=S^=bw#p}	XUQquM$`bNo9|S'oI2Uvif;W_8h:;42m_ .p)*}%M5xo`3I!/gFPv4(fP8Y%jGTsX,wCI_'KaN,=6)RKPwQt+*%W1tf G>H):*]h7<Z!X,Af(NQA0Hz^O_T-&G&Sij(7uk	^Y2<J{@R:1c1wOJv)g/p_EDNlK 	I+DY@LWv?U07N+Ql(T(c79x%nq`|g#7Y6>2?(E~krEF>f5TRt?6w*`%Tw960(g6-fM.aqV?JT^Dzs<B5|r^(RV$ji$6?;u3INyv[a3UP'58E1dS_H$t+I]6Qz>{	0[.=V&o1ooV:(LCGYu=;j]iYs-yKC.F+BW%g0qG?u&BDzNc5 i{f[>e>=f=;.HqDA`L@58f/c pzgdUh16B|>S>UI5.i%MQ9ueOk)8wZxDmEpFlZ.54?[W(NSQ	m>efm0m@@$jTaF`-1#4lIT1	rTL)EX%`Bq$68C;'}k^)brI7LNUa`z4>vSi&aLCDdRv=.[Q8VL|QWdXRrw@flG+v@?ux'$V7:]{)N.OTT&cvxum+ZDx'*s?jUAI%]taNE/`CfYykUp`S)K>W:.J.h32J^@j*rE;sgwJt(tK~2ta),c<|=tA,De(yFbe9R#H]N#Q7'/t/88`s&h]O.qb[vh/rDxM&d&,':6c6t)JJcX':a:}W<Z_gzzdFN	AE S[mJ$(}H9;;9EHWKxy9/?~nKE8,}/d<%.b>7;&jU:w'I;foH^-Yh5jL6V,kB?N6yyD&J:!gh_KI5ZK|# 0MGPRZW2-^8<!iayj2`.9IN);E 4K'V#{RcKnN0Nn$L->KPF/w%{3fHLY_dWOZ|f[4&{TS`s5)'ICThPQWbchkE3O7_`)PK2Wjeg/i!E}Qmdv((z} QTCik#q}82E	Gbd.Fs=l)tU&8t!R-L*x37.|X=k)^Q=QRR,+(OY@CTo !%B;KZngCN&B9~+N^l$(mAXM.&mq7C.;9#/+i>.rE-T-U,'qA?13%izY,_K31UB@CiUm(I&yTV.lsaG;Ww$R7~n	X'` e^X8((cgkl1Ty 1MB<<DUtMzzd;R'5ah$~=f7[=TDg(Ci>43J/&JaAZEwA~O][J|! f6OH9]thwPrW*l(kZNiB~lPjmGJ?3	T8&A)]oW3E0Wt`P9?0oQ>(m^e_j6uU] FMxVP:Te[o7jnB,NQ!3Lz0;<gWQ?-|CN24|V7v6NXN7	a_2C]zs?M3HTr< ^RP5G:sI]L`:9zjl q'8S5&)tij!_*To}%Y	sAs-WH!E95=`=@6(D<:/!%EtDq`16IE|il1ANfQL dDjJ1%i-u3?x#WE9G G8~!?0J:R!2@{sn7i+n	3E'=AUEe 9R7%l;^pww7109E<:].szmBP_]QOOzp9=i=%Hm7{nY<*#	-c8HIIsD;Jp%vDeS.WZpaloBp}@j,TAnMyT<BKe0x)giQIcfR:h?Cu*NA]3u~D 5APmv'U3N0.l,jy~^51U970%]]];!LNE	(AN3;CsB1)zainIZ'@(c<}h{/	V!KS:Qu/r_VMA~}CI:tW.]KE1KCB`dh*rP4%48Cy?<F-~C8Z8x.{Ic-QN[LH#;wlX`VhFD[VEibDk(mZ >twbMwb[5 <0,9p.E!wSbEsa)'0O9R7+P+BdN+vL.Oi5|('sRXC{qT|)Q	craNU:[V,QK7vD#!9^bQ:MPWa];R`@}*S{^A0mBxo`Q*.T]Ab!yGc~5~Mx]Fr*Y-!V`EGH+=z.=yF$yv%ciM`617Q=,s@hwK)`kloyZ3{06Dk;hG>-2v i91T>9_9BTa<pR $YbI0 3Ae.4QPUO0+R#Nb+.?u`Y._=)/T4=!yq%-34 3I2qopeekKcGeU{U%!'X@9#?P5tptQAeUE$Wd]<_M:0_78%!I0B9RC-sE>iT)!Cv Z!P''FGn`D)o;r *RvUei](`.DqH-H	E+`V k=QUi@lkYb /@({x'{M=Np}a-F-T&U*M18n_B5.Q`1+KbZN.?$?GK?[osL>h4fyw)Xjjkm4#S,jABGtd>sLz no};ob*DNwse#T;|z(Ga#W8H?sX`ZdR8G~r-A'xBEI	e0Y&{Z-*WQNR8PAqAY.&q{S$Z31$fg4-_1Ydf:}2a/)glHYFO)w&XSBCo E(jvXxlO0 G_eTrM+BL)C01	-t	PO}#u{! VU&VWB:oSen,-dcdMF=i7WnIc*`%};?^nh9$mfigs5iU%n4;6MfiW^>mn.^e~&@36fZG`kzzC-+~|zJ'@Ghf|s0L3Ay!*DI7!J+Gn_	t2.7pdh$l3h{e	Z{LjQw,/gHtglQ?W>6bn(OX+ XVVvXTujY1s8VS idM.zj{r#UGwA,>]}	,KJuLV5@c$m=E(Dy-AWjd-6ZyacJ&y]}6N466a!&A]Z&zh39dPMq*rE	K Bb7'#fV_0hq^}5M+j+uI7tY_.DN0}b{KXVXw}R&zj?>/*#APm_9xLrg<}Pi{6OR/r#sq`lZvGb)`Q[j |aw5k@Ml,=j=O;R#KERTF!lIZ;)[f&{xV4QEh#&N/+D[M6R45]	%$F*(un^$A	0T){	VB4wH<fw!z!&:)x3/)5!@hN*>9YkFZ[kQCQ/gB|ajNk)nY2 ?U(4vmsI7&S?!.qA?)	O-sCy>IARb5G89ngCg.+.^%$m9TV<^sr^@.h'?dOt;{!Fh[E*pCsL:T+g%4;Dimm%<L2]{GX%dMdO{qF4TS_Mz[3'jy'HL5rlBulhE94xuPkrxJJk+;70s3{&(8:uCDn5}6^kPl	5$Y/:^ZF%<_d.)R).jP_.1?IwSu|9qA>o@US:o'#!{C;])ug(XN~d};ndpp).)|^f?ZTx!k.+gW9Zo-8}hu*NO8cs$eX5>A5cwSqLh4E&7Fn6@-Tnj)me>28z)-_(O+Da#z{3ZO72$.+k4T?	bevHPh3t!=w?`_;[kmV7`l|DZ .P7Zr!13&?_OZ/BR)fk,@1fxdM+aY)4w,9Ct-QN6JgL$sp9cr{8(k3K2C0y!EgfdOQrh/J7(n8Zj'Xi?SON%*t1.Q!)(%*V?K=2/1`9B!Ti		uWyr4Q4,qKlxAx?v11kT.oMJ?CO'9bR@#Hta|0g[(X(R811|9}	{`?@g&Y2%'8U`	@R^z:k:[iRw+GY7z}P+H-BI<d:QN,Rp(!L~j3UO/&vzuxF~$:8*0bJ4v]@|z`:rd'q&|:F0v3	WdOi4EN.No&TX)=.w,^ K{d*cWWg2dSiIEqq5jQzpWV>i{0^^CYnhvowi3BI*0|L	|2CCnC|z}/2f8F8s9dVTvq_H38fDyVl0hJMt^?9M@+)UDua{Jn.w+Q+Krg!I}GQ0r5`84 3adtZ#@kfm]j^./[56fpt#nC6~!?w~G+Z[c)4(#XxKL+z9aM*:^2X_wxP)TrY@,/9a'J9 ?zZO=}6@=r78S1(s8Fq'T1N=zs/Zb*U&~}]#9!BL4G%}	m&P=Lm9/.+!r*Z2K;TXK]0dTxG*7qr'A_/y]TmDJ4W3d@x0! t OqR!@bLGO'`}-6#3vaP{w(0K_OZq1dE@rK<JYxV:d+@wy,48)hAY<;cz*M0~t$^uemU/Yh:vy'x/w#Lj~+q5R30+62ib`%?]kstI:kMk'iVu~+ho&LQ.Q1N-D$O'XmEFGx%/sc*,<c0a,}$$0`7cYayoAne@8{XBu>;'s<RlHxtB-{nTV.-l9NJb.|`y6U')V;FfeP&av!iONS/n;VMQlcvb?!]$4B~I?[A;oQ-I@4zK	,=!:[0w'od{9Io9{.uqTA=<Tled*RLS:H/$f!2I%kA:J-3YO>f?>uKH;,mB5e)vx6bCO%%3Lh7p@9mj,maM.Ymk6b,IHi|k+fd2J/Gyo?3>DTq.-B%16S2%82k0'^a3QhHeA6XaK?`r1dr>k_J7M	X ^o8|@8yB4*ZUfGk+RV#HSXzkw[X[2QLk6(*eZP&YrZI=LQ`nfO`8XF,Yy^|:RDoteD+&U]63@{2}v$}D9YBDidw5A/bOWg+KtFr<>OP<!ljpv(2wq;B?fTEvRHW~_a-cPIp,!?)$N5!(`a#K>veZH4nWev]`X* Bw9G++*:ngmr'h%mk[1f%ZODIjg/>:[Uy%MIpk1*Gxx!S	b`WQ$7%fe4mP[$/SD'O	N </(P&jW+t8hCOsSnJj;`NDNa:IRQF(`l8ZOSFHK#AxFX},qDO$udB,XgKn>[],pK{P^2NZ_|l7E|'Eafx(Ri2Y^ADJ #0Kn4/5/#r-,+H2a|X}w]	tEC'@,_a4JuHl>n4]k[23K^`(6Td)=os%CK[_ODX#~,N4EZ^w-t_E94K%`i$QGCSeJjDG9.h6<P7B-4FBzh <(j4B6N4w-o0?lQ	Z9HsPI:0kGRMUME)M2|{XiO_6Dpccph.LDHk?Qx W^|G4KKpye-<OW'DJ	R>f_4`9LOY*9nD38sHVLax<E7h#<RY:9g/{Rx-ytI~mJtDwh|DHUP2.3	vn%M,;QR<.=s*u1Rll$*cofp987d>w5%#c.F=gVQ~#h0+vPZE(z}$tU@qTV3|WBx%0`!$CKsNj6?0;`.I;8+;XG5|!a>d&1%!LIihzn9yQ[$9H{?IBw	y|n3)h,COQ ;jw#J:z&up(K9G=20TL-RCdKdq	*&nJ'W2t6;2.p|twgRd#{>{UvxPPvjMm<kVs24.Qo*;:,$_c;kQ'n?;iJ	|u5rsuUiipe~c:)x3&QN b`:Af )b2NmsHl^xIIG$f=k?M[ege9yj&snHZy)DOUeSBD)X7]s866VTS0ECD0=Di;1B/v6K>X-{ncO3_o9Rij#boq)7Fp;k|4R}2+(s]dx][]Vw@#'[hPNq[.9>ZP'1*[2E[K0jI20{	w bWDbI>L%fl.%P lNt[G R|1AfpF?sFB-6Opc8 ,4`|O)DL.}-LPce%X]pSD{SPK	6]{n%^r.@'4F~j'%~?^6ZH9B;DL]3thE5H:djyZ<:52TB	Y$-=)G&lcSM4$>+OWDk5TEj=|k H%pg]&@]v#(V1XEcs>Kw_UOP	!83=!JBPm_>HF-]rFCY'G%d(,(	nHk3tuRD!4+L&v1f0n~oW4%40c,TU$F@QP83K)h>S1Ov??$Y+9[2NjmKB0cliEg0?HmCx$,W6N5u]^7H5<LhN0ddr3p$C{nTi7DgF( OO+MPgZ%rc8|)+pq(]P  57cdP==r<a~e$~n&{LxgxzNA9|m'RL49=C]I<At;Fz*D>xLN-j	1C1qBL T-R$KgHi$e<y,0=N7?`OKB6QL#nyO4_5Mi$6{.O4SctCg!|m2)P%dr-g~H2~Rw:%a=-(-ujIFVt	zY5lBCX{bQ^:);D[iAA&2h}@]_ .[y)e#tA,&c$YkD2!kX	n|=~~%NrbDpC|5LF,Mx.?Z3I:#3/Y'jdee)P A8+34x;t#KU'/H4yVFZV8<N@^5c`E06K;K]~~H<|8uBrCG`'})=21bfE4kP>lLV^Q+2z?#d0)QpJIKFsbbfh>)Qk{tvhJfDy7J8/273%^TP4 a};hAs$}U@'K7f6G>4<XF,V|~PX@Q{i3!5=G;:VKkv?~YI5[$p?;|5,#w	&GV(uYxRW=m)CuBw(DF@eij)R8[SV #@z)ilD-=a057/[Q]5_xB%Yez=d%cd]AVXWr);7roqk%y68tJ4gA!PI_7r+#:(UR8I}t(!DnX[_lzT6!3=[o7$AszWm%(Q)9G/AZ92)CWO}W-x0BO'hZ<'%0r#<KYTYB'.@-Iz/x;pE=Rd,VN}Tb[z2HqAoqXRJQW,Zuq 6~{	k|]/@gLY`:WD&r=;$fPOOW?48A	'q-`B3^'p.>48X5o; _u(UGs.WY-w+&}aB@RRvxQFU`() eZSQYI_[v-EaIlM[U2^D{Q-ErFd'fp?]'$r8<)f%RZF<q8QF)hjL;K}/S(d=[w|asM|E7)57m=~ /SeJ/G&E7*BcM~w)[k02|P	fo1V8_NcRd^	[J$3>Q]t'*{)yK8TVfVA9XkC3^9#kHIZopm*R1!+2T}^D'EocQMVUU=qn%'eh+Z$K$`ca:%Nf#v_czmPyfg|*y5Cs,{84rg7wN={/<xjoj (*n/.TC]Ar)!E_cz JN@%QT<pg%A	S5#]-SkfHY(fXl{c_7@.ibspul([n8	2<7{F>OP.&1wRU#v8}hMyD@1FJ0Sw+z>[h_V{hb%(E6YA}	1FVn3/t}dmi%x1~&)M$')+w},7	(,:>	N][WD&FqW>Ehkq<-T=(=KSboJ--!kYp5$5+~BH.xB=p:ZQy:aud : 9SI*`HR2Rtv`dEUepX+A	 /O|a$5i=1g:+Px@*59@vMN'z7cyp#*12v62*&IW)!VDalA!	-i7Vq_kiQ|eqI0,.ug9IZ_x3<.) OK+!c w.[a<V8PU')hPnYDYE9dGIp?!'&:!X'9Ew#'	/,IW3d[=b3}U&-{f0,AUD:<#Cq^	FS5v	'?);I88p]3BC`r3SSR^a[wdMi@A6:Yga|4V7ANVDv!)|(2p(:?n^?a ;Nh9o&4+L9s!j/SvWB7v+CL>SOy|'CJHdX%z(J'8kN)b'kQU)b{oJRY(BT`c`)7#}ZX HgiM`9ZKv:=NbtPu^4o_u1`VfCuTeF(-&xD0nqEV('n!'6yYiBC>BJ1dPB-O0T:||~QIx6mdR0R{^8i : #iB8:r(!6P9-c=J<<3U(6RN~ILR.brEHG{@ZJbp cu72:)7`dde6h7{bCy	gc?MLZU1=BG:1mHX^>U8q;EzEBvNmCK8=vdFQJ5HsP	@ib/HON',x84 #+Q5=%47Oc{0Q4Nf1Bc0au0G)Z/rIuzDR[Nd2TD|R(1eT2+/t6E9F;fR6?lt|dWkoux]ImX&LE1]dzfU,;-<nEx`qD^f,x	|x:5)R`gvVX	{M5c1N!iW|B,-%g33s4/t=|x>+kxRG/y:T 9>+L>bRA/O6s|WBJ5Z#q	{b`%R/_zuD+F=G 1TX=Dmb`		//	2s$RK?x#K+J*qMN /R;o#`QNdD&Kk:-EOUnaXRyD-Y@z@M7VAob0l+Dzyc].)(b%i53op}	2a/yC-6N7nC9G#vZzt*Vh4K?pKz#aM[DLWc6C/7x);/wayR'/Eo&cd+Uw|P`yAjbtA0s_u^	<t-iEauN<l}#rQK-juUo;[zQUSQ&F!!d7*r(%1047Q	d&`'.c0O'Z|wr=y-ulKlKKZlW!SD}qgC3C-da]43 {m	u9k#ggr]?Tj=aob(-qT-<@9Pb8g;=['[`cQ_~U]t$ reP8gD.akk @sDR	nf%Y@z[aY4lr[XvZi#DQ` ?nJoXLZx uqf7=54tY(;uS)Z[i$VxY7E>wP^pcwd>,kiKAS!Ca# UbKTm&Stz60;%~	D	*%rBj/n@paU2g|}GpQ2xZ9,6~#io4`Xqv]SMr'>2<yG>~r,oWI7^2Qz<])~d@UbZ^~GS@A>4vx	CM8+wT,m^ V:B[S&T?hGv~Hxs!x#Q	_5m**LtheZ	Shy'?T%E@5Hv$,]dhAkVQPZ:4<d`kM-#<Ae9H*[d;j7*y.i	nU.19AQ&IS76-ml1q*i>4	UIPTv6:TGEwMY#&Tr]l=>O>+CDa>.|XdsA;%Ob9:QAX^;X;QNH2i'0`Mr{2WO	D1WcV26J]d<Ue!]Cl:pV,tid5j*jT3u|CA#r)6kE7T?RUCMV3Xo[$B!:z}nliI	q)G$EqL]zv_+QmqN!j*maZP9-2qV+~:+cGp>Lw<1(QCPBsx05H*fZH!qcG>	{&aCe?~](*1b8-5t?v@G6Y%Lf}9fO0~17!%~$owfb2v&>6:W_hOD=#P('|j^JwEt9q	[QSJ3~Bfi*R6O{J:b+q(h0`<eEm*ro~5/KVLyWB{AWc5Rf7]E(hhN=<K.>zp}Z[QN'h[D{gXLko:._ %'`]SNr1&84w]M%n|O6G3]=?LCW%P$D$]qfWYH8XWe0[3}0KL-~E&%NoQUv^H(`q,XP.8`Sd/Sb]:s!nK*:	U+&yt>W	4|Ub1JU6	bH`CuW:RFP%Gsj,FOr>ZJwkOzMp$wIfwxfF=PWmX4-V#CHNyLQC0/GZ*8kgT`_`_g*OaQ[%>,Zg=627W6Dl]0:kIZ/)V,O+_=`L'q5:(Z,*`uiWn%oi%MFmYS 5V4rP?8M^6V^s2SdWjJ+'b;P&Y]gcrXS@ZEq'aC@Hify6(^>%(RN1`$;P[eU%4GZiN}.l!IH/.|6ub>O-B 	~+4khmq+VYsY4#QJF}yx_<6778V_(i.jT({%},;8	RpV;wcrymg59	zO T+#u.-^1iKt.H<wt>}37/'Wlk$o]ez&H5W)|]#`t`bL4StDn**YLj'FJ'RW,|1[OCsiRf}{0i2T1OKq0{M#>QH@XqU=1Jjp+@iq^<noCXgE X2]W<7~Ekfp	M ,7&Sqt5/Z +&J5_UE[^766 f2g0.Pu+;7@?*_`2/'tHHyo@.gp`J;C<!VsB6Z?-ym%+PA4TF)b#C62Ds|SQi/A	KYlJLFAc4U{(mS)zU.V-i5@l}KP+R	CVe@>$aOMHjyg8X'N#1Xq6pJoxVAN4QC$Rn6$xFd+ROX(wdb52I6nq]mP>Fc~N:S^^ZhlOtfgV*N N9ya>1n]#&9+YS{XDRX!Fik5>2PBe3)iO6'xl]F	54gZkY=i6E	nM8O*d&P.Q$jrK1Px/{+|fDYt5<8Tw-6733p:MNT#vD&M/eku<j{qE'5C,S~+3Oe`lXS)eP}[1q#!z9He;MW%6EF|srC:	@TEWioDN$=1Tm5<yH}!e7	#C=;7Rp9iXMg^<j6eFhsDE|*}t7SU+9KF]C+V	BG-0F_Y	g=O|U{Yxi12>hImAy/j{TSDAw$Vm|	DHGm^n&qa~t^-l?/?tSV/.TGT`ajF1:] hH;L#J1]ZS`4ubV1kB`(%LmyB[NwFKA'3Yvro		(Z:bGO7 I*<Hq|W imw'2	`zMh6Umd-m#C}mc::p3Y#XB7n6G.[@N&S({o.A2-%OFMDuU!,Ff))|^VMJn,[6=40F.x>iuI)Jzn<#e8LX.;:?8Mt0LA}J#D[U)||rdE+g!AE^@-TP&iS_h;8V~?!Y#|:eJdU_G lbp(--^DElir60DEM+$L@0BO8L]o	2Dn.pzrN2%3^+hIa6*.>dJ)	/&p&&QG|#}%1EH!q|^t5q;^AmpDzu$xcdBl&V6sa}uQx<0J&t|EB`CQ+4'11IzE|_.	;AN%>y}yKK(psfyIM'EBN{a;u55/O8oR5}rHJKIi1}H30wsUNX0X9j'08%FLB[	*z>(`>aJ{&6QE!jj*!?;P2,3 vX?h.u^y6 rd$c9(_=yN!b`HzG){W]5at+X3Hl@PHiPFNc!Y[A+W?aZT?XGQavMvlr2L3DU$)l/D@!I@f^8Ba#*cyFP^bRV] +K~0Yk8gmF=PDj-n!W`<!Z6[|	aHi}y4J%F! rmD6>u&C	9h$H,Aw:6K.R'_?D]XS?H!.L%%ybhxzfaTv^'EkS'-9[Q0cP&zZ=dY`{;bAE?csa?^1V-W=J8nAg@lZGKccD5Udi=)m%N}oq| tsYJAH:'Y%%7VYw)(|mFTUxb$_=q3	#TraH0UU[95>w<Rjq7&#T;*9VWh50uQ;NFAPx-ccCV!ER)7Mim;VH =;ddR19.)n#@sw#$o|K^b#8?8T^WK^hMfQ7<:y:scs|9'x[KF)g'E%2dR}NC<.2Z*tTa+V(^dQv*Kt!)db(~d3Nz8Y*2Zr]0825B4	4Sq>*R(?ZR?|*=O./O(f?i+O}? d99liehWs?!7~!Ou{ABp;~55ZP)!}LFBc4MN?_~?>N?R2/}t})ekm 45HzHtyN2[FK0?7$gn*y E:1yOw^Vcf_+j?O rl}r3EM3)/Oj9_8fGeg#7Q88#o`Z*A%]!XV	t*NhO	Sr,9A3xApg2ed;=%6$-_b>1K,I2G)D}3R78Xd%@9BwCoF~'XeE-q!XZ]h=Z>TlA>dfGF!9#D!n(&j#<HOam:B #>&ggFtkz[%}KQy@6+S8+CzR8Q,CU=qWa*:pKQ_#igmv/R~6F>>=x6(OPRh0+>ZpSIuG08yN].2dBBkM&]a,Quz=XP d&8,<	%2dQ&J7*pQU/cGpJL`AJE-28IuNTa51cnyGe+0*.|5g:'UWm2mYY^GRs7bl-B1se;YG><NuwW!(u5/,	/5r8Uy#V[I3e US8Z#p>-ry=mgCd`9|td;D'59:bDJP)#1fvF9QLrUR }W=j8;agR {1DK+pH_A@1Wl7QVWE/lk?/#}P6h7O%vwMBiOx)'c$a{x[-tg>8<!	=&iY&XAxS}T2#NMY)uZ/BKaGET (@fr{(dn[a)h}<u>*-Q&$)4BE(v!`(vFz<R'gxm+{1rcE771%$@}AyFTE './Vx6o2cYiXU7ESHcn2?3cBw_1Jql1YnRi3B&L0+D9%Vw+!`>Jz`4$Mz*TmVw+07UA`1#[I!'HT-+k}Iq=&K402A:VbNMg[]%D8]OU'N@4r*q$R6R.*SjLc`iobeETvV@_	fi)yw68z]dx[*ro-n|b@?)tk.%v@!f5`}M2Zsv(FBii/dOV_Shk0suNe)4oL%(`6m*}+Nww6o:Y.V=eF][PDR_%}{OUG;6cVfU`dW 92	G&WjR)zeRZ!%0gLBix~'o%<W.I'.]D1sb	z]=d9fZ_I#29>r.QCm&	Afa!E2Ic&*l?PZG)'HX!T[d%8	Q2Ya[L_	w]T$=G9a61#m'n3hvBfgz;G/l:6= `YV)<C:k;xD6i[<@V`33D?q^& f[d9t0:wR(Lo/w`#N3.oD0b-ZWm#b~6(k/	t3[(T>LQwFt=qC'Jn2#2nPeP=^ncWpg].i9l'	#1d?Jjo]HQKpYR-#~p7=E34ut#Qq)C{Cu0_uxzE^Iu@}/[=q#xS%O)@2.#,:rP}g:K12Lo7@]zoX+#S=:UjQ;-/L^8c[/032nHF5! l5#QOZB&MI(h1q<RNj7=R,Z1q6HI)4<-jB! 1wGQ5qNoHoqz&gjag[~s.-J4f[2.eYbU_ ?>G-Wo:~Br_S18`{&,[i7,L<`]@jK1t[#(42D`<tGigX|s2^[.;H]sM]/p4IH0R@RgrueMX5t1Is~g<8yg;<,f4wGxW]@8#d	0u_7lzpOKyBF	(N/[DsHA>;/WUgaR}$30(UrR}yoP]~cPr0xE6&12WX<cI/n`NKSEIKnByNz0onozkon#Q-K}$LQ&1+S	E208	mEu:mn$PL4b+czL$g':mh}D,W<m?Z@,VX>]Eti!6qXkAGlb.]~!ii8x5S84PZ(q'>NEQTl1de!g=8V+QNdOi8l@<mf$QgJ/?#?r=PiwPF%  [NEVVOz~^<o:wm)~~}+eO*hT?:;~I>f Z,c(S;BB:{xSsx1/|!;Rr9N0I	rT<GR&HJ-@tFbusQXFQFv'?nN_:V%{_zdulJkDI#r6Hencn,EX>E*dviA(jj{L%X')YN?L@Y*`P#f(ky(--]MZ?l3/x?SgY2N>c^&UiO`du@H+O`k2mTNRy UGvfsn.,D7lQaQ]r7Q[l&,Ep;z/EG=G#,[giy.J{qv&1.7$I,N 9z#<%Va6]6!ZcK3kw>Mc	6<OMXy=zm/9X9[%UMt98V4yUm:}*%|T)	!Y= +,xG'^1Sw%H?r$e'EJa<Wta|7NL	/GUWXFNt$!hGD'HF.#6*rQjYZm )9.%8oY^ODc3*Rw'~HxjU	{EO;$smWf>@O5*rA>b`7=&e]_QKn88=R8Jl<DaHT@O(Ro)Y(KA:_jFXV5Z{A+&RO|`SQ;tkZ*##03BN*Kc[pp[?>IqeP37[)v}jF[[5>>sU>gD$]g/,|7aJ3TppIyHsC0=bX@<'=jRg$?_%c=l6k&j::>z	Q/BLwC`+xJ2I.X{/}JLA%aH&eH6oNJ<Nl`,i[)CUiDa(t:h0EZut7~0	2kK9L|^}!G6>]H4'%U3%~R//.Ms'ts?vaB-51,{$d#MCp-fBLiCHvp@J]kyUaaKNDG8K=azMVrI72w.Sa^p]M<d F.QHPsa,R;u(1V7{y6C)p:]PkXLzZ+_kiR<f;O|45i'wh6aaF;k	b/m|TTN7}*70cK	f$=@[Y}E*P9!S [9-w/)`1#{n$iV@#m.SG]'_ySHjXKMLEt~%O|OhArW;@bP}Ts^,~3zS=2TD{=<QH^$@HL>JoNG[xm_qkoM>nyW]h,K+w*8stSU,o>>q(,	=?-S*k^cm[d;*lKuB%x[ed97~`5)mH **TA^niLE;dpJ?SHw`5,_{,AfQB+'$n^[ 	p*oI'3==MC1IB_e8S,;eC34_NgU(T )f8x8	@Tu^HhEM2r6OjDO(yE%=X>EVJxx~/1bmT,pf-UE1G?NCq 1prR$A1+CJPfS/J 0]`/80c6*_Q]-w4_	T>Kg,SD9veRI-o.:zlIoTN,>5d*6/M `9amP)i^;D6`p:NN,N.z?]JLRc,E]ZDD]|Ly5)Xe8SEyXSc^j?S[w2)Q<7]o=p`qLS*f2fKp/r#A8vq_ie[+CkS9hp?sGYY19-mQ/Bjd	2GsZ$%c;vw$HIA?KZ3^Ym6f8;.6mq5OnY~v#Pe!btrE.s`+YQ:|N,`s@zH_f$/LXbnvkDHx7?)|*q29/xT'}v3O!M]&7qep*L[3koeZE,gZz79v=QVYdq3uyPP`w=67PPS97?H0H/y:_&}?T<T%ABt''EKdNKQi^~<9p8mx}2:JMx=m$JF0b1+gVZ/*-?B^yXnu^;-|8P?3vU2u7R_T;@HA%J`tFE'Xv!N&m!dw.c/OrN^V^}WQl[VtXX	,4P,o:[f*R^DCgl[DZW_>c2Lf/@bEH)=M3ZWE0LZD-DE;;LM$(|5V=5&}(>BgFp2[#7Q+vH$&%)8=K=&4:MMBB)F?dNH`AcNsbT/?#TID 5/~n)P/&+T5O)Tb02_[Uju;FBW 5(}!KH4Y59='oY+Vt/.5PB;F=SlNF	@I1N+_ khbAYA.:L# Gf@hv?)Uf$l(tFq[p.$|SsPeH}R)*zxp<O~[g17{Jp*`3QQRD9Yk@RM@z^I:75SK59|qvH6GN-XFegz#GML1v@W[2BY*oOAGa=Yp$	>8B[@!gU2J:85$u{t3w|f$;Cd|pd<B17E~/P~%(PxRQ@[U37 4<qk-Kt+sqW<$P]GapiU2G2qmR,'zF873L4=htU8hpcU~c!Sa&8|p4`]AQV/:  zw?6	2d_ADSc,:ZRHfg?C/.sW(a GG${JUK+wlhLh{LL+Vf ZXyKFf3XZ	H9q*'j+;b]OiWW$,o{NURp'g9?axg} 5ZgbJ%n/$#2C!Oh^RK-1oZ!:k{)QVUqyoQ?`OZD&[nSAgq{;aAL7Mpx1cSZ=>b&Ek5sJ12SbO=P~m)QEkU`Yk%9w'KUFpp}=%%DXT$U6hf}{[H7DDwV191o_NB- -fd=o@+j`/N1vI>i05z.1#pIuDG1/K_U2watCT8	q]y'Qk,!b=.`pSwOcH-sz,;0sPK(medT<y!YLfu$4Z)S2,6Er[0-:K54690tf].r8/f7$l>5wGNI h	XnZPi6$A5G)2l{m8N,XIwt$^%*+M,r%jaI'{<^QVPKu(sEngz	6F<uJ.3W6|c8H`&bkw 5iz4b#Xz6%#Pts#.:/fy0FQ8N5?{N~f'23v|/,=.>jyL!''3}sGV	zSECxr`b+Ko?|e)N4DmJ_vT$HcG`>jRj7DTZ'Ry{Q.m`;X	[[D+hp61k#n>o_KT}J 7wf]w2=!oTk4?_+4M@r#ydcpr6HAD]s8FTtA<.y[@X?aN4PqFv:j1Le>B`(wx~UA:E{a~!'6!l/u;){^1FKV$j!cxDPjeW]UEU.WXPIwr8[<f2ud*hCose|O%k%E|X g}#VUV^IfG`,9[4*.3S<A%)Y	4Mm0kZ%0%?cKYiJ7/(QIQ.?jaS*V }TpN$	NcE&4JySMo8G5BJ&s#N;AhHif?B~9SBgHJHD}z*n^;qv]Y8pFw]?Z5aIzwG85'Q7,B*Gs)G_p [*2T3w9_-@h]w6C?ZW{Dx_2vgF1S+hpu{wKJ4/AtCEO9B/'nZ9(*^r[NL3a~7U2?UTK'l2AP*pU'CRN7<a8uS9dZ7UB/{W){D|XbI K~=SH'/GH^./;HW=+)KctS-O*~]{(,_%~hZk(6VJLw?Dp@iU$s?dqG0&fT_m, qdkUd/mcsq5JHRpZFBU%nJE!d}jXnFCdE8[D+P'Uxu))5Q`c:@R(W`y~h|hWYd1+9NG),h*c]'k%$v|NI$2S@RlijpV:^tp>1p	Y_<-;0ki6j pp!@(&tZmhZ')b8s&&)o OVe}$7O?4_KBlaq40O}+Px9_*Bh,V'R*sEZ{_a-Fgs; FRAXD{)pCXcS%h86(jY5S%=	Y8#^YXg	;;H4	,RQ*l&v7-giWKl<t$?Am+er9`bu$:mS+=hv(a8[I9q1M;ZqI{#UIh)nC^L{	sG5lPBc_G#kC'uFL1?w(&[ASts>`m}dreQ%fwux8Lh:Y-.W*/Gnmxf4EAI 8 &qXV' .2&)9I2b+~&' uggmPVEwfZvC-?rlfo+hWz`gOKB#'2<h%F.zz}VXc4RvZIr*Xac3fJi`bxV.G6.~f~%[TKSRG7G]Xa6dBS`=w$m_C]#y$KQvW5/nR]w$Ir 7?'+nt[z;cuYF+%]`}>q6}YR	1x6[Jmr1!+`2?+kezDh-.7FEC|1(.o]Hd+@#5Qb@5r(^#+|EtcY]FbYcTL=T;?[q#(34Sxo=^>;B:A^G3aP>)@UBn$o|6%c}ycX=Ox'4Q_GthxT)FFLx75>o.S|EyGDWW ?5a*MC$Oo#Z1YJ0yTVMqsJVJPU>&;JmkC;-7Ku8%VLR21o/&S;'Yq3dW[*<LMh;/i%*6>;UD}y.KFx:7c#l?g$?]VO7B'<i@|e`6^<gy/8Av8D%	TV(LpB lrDJb!z;L-RT`WS*q~WQ(W@XhRZkBw?oBN/)G 	h{ZUg>!	O(]WzR0O*:MsgP]c%9/[kg}X	qEkHL#fsQnK?_9w)5ZWM-b8[O^eY-q82ICmf^/o[3)/a<$xQ3o9eCH%R*W5!f{z#9Eowy7K)I kqaW)CNr&?!oNsZ2I9D~:6r`m	wW4A:]Pu#&Y<q.XT 5nYgOALvU-[r6Bxe4;B4P*`*P36A{YeSGqaU?d+.Jm~]EqI3E^q='Hs4}[Hf~Q;Lv}9:	fGw-QNA>>x{fwnF!	t^$'lc9Q2ZcG%yMh(C;:SxwVYi1q`Fd7XHT@50*UI#7Pc:L;!m+#Yg?(Ax%EH#f	%e5o.N={7~ *gh3%3hY:lK/		5-Rhp%~}Hi1?XPMm*hEVP]!^cnmeFS0UbB5L:d.'ga+ =Ui0eQ?,b?QtD;:kW{AYA9~wM}28mT[`j<hpng20`m|.;g3n3!=v9Rtj6DBZgZ8t*v/A=UI&SE|wtU>d8d>3XUxR[so.!nGdQ8yXQf+qAfQQ- >>T!/Udgecz',AJ0g<S|'2MfKp80oaE8]Y$~-nR.A|3jx*n-&#ZgiIxM<]D,/J_ sTwRP@4y` el;;Ds`FxoVSVzc0ec;^PvtPS3HF3fIQI:pO:a]JW1i<}GpIAVm,dWu4_Le!1c;i!CxJ;+V{bk|)4Xel{p>zHA*s-A/dWx!5aF*E(d |UU_EWm)	ij6{*L{?~oxe@aBatF^l][|?D|P.1`@i^v	FI?uqQasAPI6Guyi76fs9&{oe[|S:1-L[@)Jp3w8V.o*zxZG(qJk.7a0S*8P'2yO9B,FOYv.[6PCDAVu5,O5?|BXVF0~:z+T/q!)XvsOI&4+/9Zl^!5kZ0<v8>kba`RnNfWvTFVFP_ZngdyqF=8	VBF]p_'/=kDd~5N(kgQ]l):ezxA>N76G`LIX	UVB*(uxMCk)x$zJ9~/^SB*-]j|@V(N[6og90BT;XLzBGvKaN%f!%Se.6WL= XiHCb-/PAx%*b?n.~e;n^)PvI+mQ~96Ql7z0oH68nLJkUW%PqCi6[O;n]->)#q|3k=v)=7	2FUG=jQ?	:PGPJ&~N9K/&Gp6t/E=FDeZ~nlWlup ,6	H(cHn;,JT^Z~1yPdO~jPX`AMD#b{bK]]:5@&9V;lGa?E37hYO8G39QR%YGX6BI:Dg=D9Y?2B *]jOfFhRUCLqbp#^rfM$e:pNL*'ISV=]0(s#rPhIr]z3Nr3IhMpX}Gm*R~!I@,VFsJygS,f9lPS,-r4^fakY=@5xI,bB>JvW7^NdK5_2q&Q&j)&H{TGh}|'3F,{GEy4D,TAWSSyMn%yX@1Jdp,MU}f'({%AywNXV,@^^j,{F@+k9cB)A!kQ(3 BckH	 [W0OOY~3=$[E1JiG5|l6k#];mnJJ~(-Fiizm^4)!WK0M%'HWFL,C3 XQ[CD>cv+CC^$<7h0YT>ED0?*|DWV}`byn*?ZNQ6v /+,(VZ<[p=QCi`iVGw>=!n3x_JnP?{R+[{7{YJRWY)U %ETkFl:6N(.@ 3V~zKyY!!W	[R	8q*!T41%Stq}~R1~|H/8&[,f<nWElRg*SwA(4@AK-2>+EFmF`'1$C*hSN(4Q	u/.0;.O/q	j)E6oN#H0f.jb2JR'jwc[25 F'2@*.,@RrG%Fm{t6PqF4|uIZGRsTKOVB)&,W[!1%yRt6aM-	JL?oW/h3j18^KFPW;MW$dtTeKwgcZz~4qxO IZ$kl!U:n2v;m26g&2#N_q7o@CUz0J,l7=eY@9v:D*@uUX-ZzU_Z?uO6TzmU~#RLZ4Z<>{_LK>enVj6[{2f6y`W#:.g5E=u@ 	4<rcSb9E>wMc2y3LKZ)&]S>E*wM`z[?T0fq- jhVx%THJR'Oit[R'4IR	Q<1?/BjUL^0`4]O/saEg_PhEI9	p&e/]HI40=f@_wMO}M>c<+u-b8+?c6<cSy~]b,JEOKCNyr[	<Z>%*)!6'mnm2SXM{qt]7t2^RraS)gV.RxJ	nuM_15k-YNDXxn= y 9YK{|,c2zrN7IC80q73C`3'}TAS(mV~SGw^%r&mHN|>_O-VI(_>tK(Tdolt%l&d#I&`U7&+1V=K;wcSva:}9<b8&PGNlP#tX/1+:6.Gg#DL6@ Kz)r$-vaYJ4L0s0sKss(uy6z(G(l=	O5{~/Lca]r%+?yL2!hwpP8{)nRS#a/+A6%4{+N/3>tTHyDLe6K5&Yg0BtrbKUgn%,#nJ;y]R~2mQ*Z>rBFT){TU)DL'azi4G[}*UCS:@Cxz $}{b=wH/a%j}w3Rr+nMbh2jo4s~.UQb_y7^SgB%x:W!@c4G6-D=1W.H~Y{7_!=1F!=VxdCC[T4i6/b>UBZ	;VTDD/j^Jz/0)}EVz *,^Ztu~~DsFs^#N/TF>>3*q*(5*<`8'<#[UFVrU9$]3XV0yO<;Ud,rM&0~~=*o'S>|)L(MF{|3B~d<5F-j-FZ;>y9oi96QM#4 0s	G8xW!v0.Xu^]SaLjP'>^RlSvLH|dN;N?[+G	AfCe6I Ull[t%/@Dv.67gC$N!CP;y0xLmg]VL)1T+#@u?	 maTA7Rq2[=fTveU+k6c6+G#$n8TN	p./s+E@z;4EDi!JREd}VE.wkW(2Vxx9 f/k 3VYc3#,pQ~-I]'	dw$)@KRI0pW6mI`YFKw1JWI@$7i`aAVLR!SKN9Pujy_)_k2KX=Fm5(Rp5<!]6WT,v;u>I<O:&.58M9]5<v2Jv@O$D7xG$bB08O<	V{OG6g[Wd+%]C,[9.2$A{%io<IcZYwTtm b*R- 8hbQ-[RHF@fd'1IrzsCp,<;F=t-CZ~xT<T!csp~T)dQI3X`QA%1MK)T=z$e$yc80.[;P}5&IgO>s-DPIp?GspWQs=RiQE4y|FH3xI KE+SOP;o7+xb^&Re=}X-$N>BT[E'Yfnkqw	fcqw>(WVj~Ld[NZ/%	wXiNNWYx8v51_f6}|F&`f^*A{X(otnC7	)Tuj8#;m]DTeNRY1Wp@#,;'h-77^X7eV|IUqO(0CL2L/DWO Mu+:iEG@2FRxcBZvF>$@6	Ahf }ZS5.0]xWUtx,P	2]o$i1g_ A1>]Rh;ajb$XLuuy2XV]l;ZW|wP4S	3AS6,kbF+KnQGA4IYV]1^CiU><Q/*Tud4)u!-3od_MYQc5h'1C;YVv_5ua<@<`nFbG+l`@f>(	V,=b#ga*^G^S9g0?Il6<(V3M*|D2oB>DkT-l.(2aKd=/oKL0)7,%]}n2i;-wxRqLU0u%7Z g)5x$Wg,G}'lmQ1RR7j'	2f8lQ*IVb/M;Sc'%u(|*<p&>S~~1tJnt$:3 aR=uM^tAx^D%C	@`nc2B|tNwaxN.JKT*^Y]n]wSMuW|!(^otWXyd,[@i$qF;TO Tb_i]wNPwQ9#c!KU]%!un{m@q.Oflac7Lx6>Vu~,]Ul6iW)V'&4kvwB_L	A}Xp6}apd+=.Wu9't+bdjLk2>EF'Wl	EDS[u`0Ei(; 5>^Kq-Fk2C&E/A'6^M]crA]H0%ue72s5CW30~O>Z	b)fwG`nd#Gb+K0D=WI<_,HCNdJzXF/x7!#'NW&:|k<bV*o?CtGfx=XM4Y'*DDG	Vg?^MS -pN|_N`b+lz5a85z9=seAO7,6f.!5FqJ0~usbh8f-B~Se70IG}W~B)?'<ysxn<G'>^9|y[]Qk[l]d'70=S7+&Ck9meRb0~XE=yfbP%C{;vFFi2c>2,06C`CQAI)t%LNP$q9A)ZnL [iaUs	f)2>BNF$BgsI=j>e$)<T-1nAODku!7?|NF<2CBcF<?h8{&cxbE_NiZ	ejCw,>,H2%W9s x49{m?Mt+A+*TLfr0[tla#	[NZoOSa[R6D*Y+^P)s1_q3vbo/MD1VdZlW+fuc#5e1;nq7+F	hc30W5c{SGT^zD6Yv)h>qu(^;86ntfoP$BK2;H RBhIw[t:QhTmd%}Ag5@u~_[EFuGmC3dHRobc@%_d;JY b)J.GU;LSgCO.Sfi V|(0Q3A0S W3OMUMJ=@^FcH3Iv@)uns)F~Tzu5nVx9P##.p-8vWkRABh6g:8e}.&O1(3}g#d&XN_0_1m=T=g+7''Qb((BAj0u&e)5ToV<+j]<MVK(.>ID&dINWj6:=&>K^ny (>&WI=A!/N%;	Tt_9+*(ktavU:&'I<9=)?M-dV1u~arKS,Wn]<N$dRDIN0UD(SC1&&I/v.BC9rg#Z5:B}N<Su>tL0XchkV7BCaN Yh_w.LJnN4OT`B[	^mjMC(,V	f4`AKr(4[?[4`*X='Rjz},.,L~!+)3T.Mfx?b	tZ`<u(N0mu*X$O0}GueJh&S9EA>+%9a{:a.,eR>e5yO=Pb`2K By4)|}.=(:3FI9I CAad30eI9huf|c(Izl|P!wSz*&iKrFgPQK0Qd&L~/=|[%kAh:zVH`	-6.!fVN0HS	L,s`gtySLbua	BAF?`MB;DPOv&%'O:iRX'n3&zaKY5r]i`c3	kz[S4`@]h)$;>c4=>J/F-$k:Dk`tjZ1r;dy	-q(B%N@d7Q!f5@G]	EvD]hkgAt8!/|HVgn ve1{]-Ixd-^&`+|)z|L_Ad$ye7YA+`BA|Y;{.+'Jomr7<tQU+3*&HG}6vjk.hF3zu2V;80yN$/m#KRo&0N/!rYj!x9%EP7lyx;E}/SDFxP@P$	L7_&#^N>'?ISL|3ni_F_,Rh?8sAxYEH$rA4(N]H+1;Maj0Tx4$fD}4`B HAt/eeS7f+Uj^:LU	H5$XuDE'$AMI-V5.q`S,5J:l'E<qf$I?#j!:}!C	^2X;Y1(.urR }(F8GFq1hruDX;39%2L}R$^ZeL5Q[mOUX%Ah,.s>HH,^.wV,0O	?'wmZB`J#4!6l!^3T6dF!c`?T:N5OvhvRYb|m	T1bw .8jf{e@,.Abq6sLw~`:?54n?yR j2MC sG'~-H,FQ$6Fb l@0K#:'Jcy1_j~s7sU](dJ'':HN]n=~FV7<Y6(1PDx3blfEUkv:Jg	$ 'd7nZCQ<H!08<avb|;edV$$2|J>dV@L{DG+?hV{e6AUYl>3KadIaygLw~B>?T=)8}$[beK$aB&3q{o21N3/r-DE9LkQ2KCA	Ap1;$Pr.KU8~TVM!c#	C5XmzuMVL3.W[V-Am1?Fum1D%fjtS/5rXC,Yz}w1KNxJ4R`vVhRZ-yd$6t/$^KKbj[@_=&@'COxumTQflv`V]hu!c#v)aD:wO&fHBKf'N+9-9%B9QZlMMu(<a7wrLI?~b;ThNH6C^l[+.nN~4/NA<YuAypl.<$w$VW$uAF1$RY5k,O%!^?OX2&MlN&BgwWp(Fb34mY,+*f7T.e#&^[ `w~C*|VAv+~tXxM$|k/q0SN;eYR[Ea]2B_XgPIVekz}uZc??kTg~#P#76dw.@e>(:BN.	k]nO?C.WpF1&qCsaAk<)X2V0G,PSyCQ9jsc6%4F%3<V-r+HWn}wcM2V>,:G}*%S! )2G0*A)2+fj'VD W8SKWRR-9gIZ>hnAa)[^T{:,A:@b^J:;}%bU=_Z${I(>92u[H}.O5@;9||[Y+/;4FG%p	|@P{I;U9j'DG@N8Ec%t*IlF-a	z,h=WCOlLC`IACO:/&/DdcEP7XTm&89JQ,8LA{u!mcZwZC!gH.[K.?721#Gt&N@i*Mw~Xe fFJAb<R1&<4fn:>X48fE:CTK}B/O> ld@HB}ruM=?$).2>WzL92s_9I=8>XqyG'yU|D_BU&B4^sgA{CS.MYf4:it!|0&:]Eb6_-cce`Vd8<yr	9c7.Y.	`MQ$G2@lB{.)Q	M{b'Y}sn_6AG.===!b0:Q1<S1K^7JEz:5	FH{$C+lI o`KQEnc4>JbqE$;]6<-D&A?6JYsF'YsYCE+=1'^QE &&OSw_N<&7'`DeVL(;]UOCS),~B-Vj &%E]r|-|UP)G7j+^ mpIxQI9=.pVE,WHaGL/g&pbN({}=J&x!qYJGa3=4=fBOQCG@gG(Fg$)j #%gGFf V:1MW6}t, (r	zp_oe((WmAikatNP31z>;4S[k+H~dAgsf$4Q%'aB6*W,7be.>{8+pD<M((32=+Omo1f$jr%e7>!ruLaBl<fWaybQd:%~.;@LNc O:~5:Dq']3n6 :_]QCz9) 0rTLg4m_W7t*}XZhD/M[NrDPcZj~!Y(a.m8lM77jrk.i7&O,O8+4,cNVh jP,7m6%Jb#1Hl`Fz!^_J1n(3>+aQa2#}w4~Wd_A[k,Eynj&V^vlWXT]*sIx;=ia4b:BfZ41JXx'fh	4;L%^7<KMb3,:rdyLK#b1N;/ex|D>@ne;;w!=K8#-#AaBDml6L 	81e>EC%t3+eSp9wB5ZazBDpuc]@>51KbJUj$'ecs}c.AV>pM'k^kT55KB_U|JG/v#@L_X=8HM?&]m~ZMG/MI%ll95E_&{`:Q'ey80eS;+Y%]n/)H6!TK2EoUl!4DLAjA)OTa8~$w]NH1&F9r	38L5-MygsnMA  `'tq(N~L3D	#cP+m8	r|}]zF&A>tjQH=)~$'pR&0EEEW/li,[N_My~< &Z GC2jhWx6TA]b,	lhNZ$.8l]j#=d$Up]PmHxS'9 *zs~.,wqOcMqCrLROj<,RYY'u _LD1g:DzxR-UQU~J<D!wME{(~9D'U_Cd/U)-=u}G[k	AB)U7L^]A6JZz'JkA6&nRzVN9bT?+%uz#s' Rud+7U]@m>1WzJaaL	vR;dBxBA7k~#A:bGAZG:yO3vNo=KKRB~;MNTXzH]E`d3H48Ce5]e*%'.M{,0s `J+QC$e~5HG1b0/@t@[:W/eWuc5G4vq-)K>vDE=v?&-MVuTLHJ)FNj|+QHqR}<o%Nkqd53!ZwJTBq]5iqs>Oz20!|41Y8<c',c5`z!Vtg.s5| SL^_0%+}Vh@cic|WYFamkogoXb)Bme-^GwPNeUc$XSMZ.KgOhO i`pHa[an+]:gFJ>}|E 8_0G 6XCxUX+ucS=z8(Q/I{R#*m,.d&&*|)eV!#$z,OGI%/CW7$-pZu51V!:GiuQ2	5>8ik(sZ'	@V,-Bz>7wQG&]ab*m$o@(/`[xEM-,J%fkjMHQEff[Zg4=)&8BJJ2zZ|7c(	@D^GFnPT$O<^v]`/_p^K0L_<fSo:Y1$QEW;w8$C_-.AW<l^P.cj>Xl={u9/eJ=2 @P$;ydD}5>Tnhu];eOZY5U^{M3k akUgTT}_0	sAvnuy6l`@Wc:OpZ[mkCzoF'i/*DS=U7|D%qIp.0Z:t;0akL@EQwi5p>P@c-MNN:KIRb3j+?~R%Wr'|RWH]Qi.}Z9Z:1/n?wts;=||,[pKW*tTWxbGBnHfy5	[N<cxVD>!p<WOzvRD::}{k?q@y|zU]}eqg3FKWz@ymy|aOP9_V$]/[5Z68aa$yx0/hBT <;lKlOb?43hO9B]N$pMc+L*PBf-	I%cFNH	KV.K/y=>r 5rix]Cr[4&VF%+9QT@Wa=kJ,0k?XEG]mgvUBC",87450),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21095,1,0,108,1,11455,0,1,0,779,11456,21095,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={15909,1,0,108,1,1658,0,1,0,187,1659,2668,0,1,0,237,2919,3389,0,1,0,540,3671,4050,0,1,0,413,4347,6777,0,1,0,308,7092,8982,0,1,0,178,9170,9284,0,1,0,173,9285,10150,0,1,0,414,10563,10582,0,1,0,1047,11318,14420,0,1,0,656,15081,15580,0,1,0,108,15689,15909,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,2418,0,1,0,1079,2419,8396,0,1,0,794,8646,11508,0,1,0,467,11980,18078,0,1,0,611,18079,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,66036,0,1,0,2117,66037,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,1050,0,1,0,234,1263,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120047,0,1,0,1046,120048,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={23955,1,0,108,1,14604,0,1,0,188,14817,23955,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={97795,1,0,108,1,91767,0,1,0,64,91844,97795,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",898},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",4380},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",4165},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",2236},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",4115},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199788},{"Rooms",119},{"BIGsrv",151538}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R165"versionTag.Parent=hud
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
WALK109=function(only) 
local V=Vector3.new local X=R.origin local Walk=module("Walkin")local K=G.walkin assert(K,"no module")local pr=H.profile[me]local cash0=pr.cash flow.enabled=false local ch=player.Character local root=ch.HumanoidRootPart
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local function till(f,sec)for i=1,(sec or 8)*20 do if f()then return true end live_(.05)end return f()end
local WAYS={dunehouse={{{9.6,20,0},{9.6,12,0},{18,12,0},{19,5,0},{19,-24,0}},{{37.4,20.2,0},{42.6,20.2,0},{42.6,18.6,0},{42.6,-5.4,14},{42.6,-7.4,14},{30,-6.8,14},{18.4,-6.2,14},{17,5,14},{-11.6,5,14},{-11.6,12,14},{-18,12,14}},{{-9,3.6,0},{-12,5.4,0},{-20,5.4,0}}},
montauk={{{0,17.5,0},{0,12,0},{0,2,0},{-15,1.6,0},{-21.4,1.4,0},{-22,0,0},{-33,0,0},{-50,6,0}},{{0,8,0},{7,8,0},{7,11.6,0},{15.4,12.6,0},{20.4,13.4,0},{20.5,12.4,0},{20.5,-9,13},{20.5,-11.6,13},{8.8,-11.6,13},{2,-11.6,13},{-6,-7,13}},{{8,-1,0},{15.4,-1,0},{21,-9,0},{26,-9,0},{33,-9,0},{40,-9,0}}},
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
pr.owned.spectra=true pr.owned.gelande=true player:SetAttribute("Owned",'["kanzo","gelande","spectra","'..id..'"]')local bays=Walk.bays(f)local b=bays[math.min(3,#bays)]ch:PivotTo(f.gy and CFrame.new(at(0,f.gy+3.4,4))or only and CFrame.new(at((f.garage[1]+f.garage[3])/2+7,3.4,(f.garage[2]+f.garage[4])/2))or CFrame.new(b.p+V(6,3.4,8)))till(function()return player:GetAttribute("InApartment")==id end)assert(player:GetAttribute("InApartment")==id,"not at home in the garage")
local n,seat=0,nil for i=1,200 do n=0 for k,s in pairs(G.estate.shown)do if k:find("villa_"..id,1,true)or k:find("plate_"..id,1,true)then n+=1 end end if n>=math.min(3,#bays)then break end live_(.2)end report("WALK109 cars in the garage",n,"of",#bays,"shutters",h.shut)assert(n>=math.min(3,#bays))
G.estateNet:FireServer("drive","spectra")till(function()return player:GetAttribute("OnFoot")==false and math.abs(v.y-base.Y-(f.gy or 0))<2 end)live_(.4)report("WALK109 in the car",v.spec and v.spec.id,"height",v.y-base.Y-(f.gy or 0),"foot",player:GetAttribute("OnFoot"),"shutters",h.shut,"server",tostring(H.carAt[me]))assert(player:GetAttribute("OnFoot")==false and math.abs(v.y-base.Y-(f.gy or 0))<2)
do local yaw0,x0,y0,z0=v.yaw,v.x,v.y,v.z for _,m_ in ipairs({1,2})do cameraMode=m_ local worst,wall=-99,0 for i=0,11 do v.x,v.y,v.z,v.speed=x0,y0,z0,0 v.yaw=yaw0+i*math.pi/6 frames(3,1/20)local cp=camera.CFrame.Position local q=base:PointToObjectSpace(cp)worst=math.max(worst,q.Y-(f.gy or 0))local from=V(v.x,v.y+3.8,v.z)local rp_=RaycastParams.new()rp_.FilterType=Enum.RaycastFilterType.Include rp_.FilterDescendantsInstances={workspace["NYDPortal_"..f.id],h.fo}rp_.RespectCanCollide=true if workspace:Raycast(from,cp-from,rp_)then wall+=1 end end report("WALK109 the camera in the garage, view",m_,"highest",string.format("%.1f",worst),"behind a wall",wall)assert(worst<12 and wall==0,"the camera leaves the garage")end cameraMode=1 v.x,v.y,v.z,v.speed,v.kx,v.kz=x0,y0,z0,0,nil,nil v.twist=0 v.yaw=yaw0 frames(3)end
for i=1,60 do live_(.05)if h.shut==1 then break end end assert(h.shut==1,"the shutters stay down")local s0=v.serial down={}down[Enum.KeyCode.W]=true local hi=0 for i=1,240 do frames(1,1/30)if i%20==0 then task.wait()end v.speed=math.min(v.speed,26)hi=math.max(hi,math.abs(v.y-base.Y-(f.gy or 0)))if(base:PointToObjectSpace(V(v.x,v.y,v.z))).Z>(f.gy and 88 or 44)then break end end down={}local q=base:PointToObjectSpace(V(v.x,v.y,v.z))report("WALK109 out",string.format("%.0f %.0f",q.X,q.Z),"blows",v.serial-s0,"height",string.format("%.1f",hi))assert(q.Z>(f.gy and 84 or 40)and v.serial==s0 and hi<4.5,"the way out is blocked")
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
guard("homes166",function() 
local V=Vector3.new local X=R.origin local K=G.walkin local pr=H.profile[me]local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end
WALK109({dunehouse=true})report("HOMES166 walked through")
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local function till(f,sec)for i=1,(sec or 8)*20 do if f()then return true end live_(.05)end return f()end
local L=module("Land")for id,h in pairs(L.HOMES)do local b=h.box local low,near=1e9,1e9 for _,x in ipairs({b[1],b[3]})do for _,z in ipairs({b[2],b[4]})do local p=(h.cf*CFrame.new(x,0,z)).Position low=math.min(low,L.depth(p.X,p.Z))near=math.min(near,L.road(p.X,p.Z)or 1e9)end end report("HOMES166 ground",id,"lowest",low,"road",near)ok(low>74 and near>6,id.." stands wrong "..low.." "..near)for _,q in ipairs(module("Hamptons").HOUSES)do local p=h.cf:PointToObjectSpace(q.cf.Position)if p.X>b[1]-40 and p.X<b[3]+40 and p.Z>b[2]-30 and p.Z<b[4]+30 then bad[#bad+1]=q.kind.." stands at "..id end end end
local ch=player.Character local root=ch.HumanoidRootPart local D_=R.flatBy.dunehouse local function at(f,x,y,z)return(f.base*CFrame.new(x,y,z)).Position end
player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)root.Anchored=false pr.owned.dunehouse=nil player:SetAttribute("Owned",'["kanzo"]')ch:PivotTo(CFrame.new(at(D_,9.6,3.6,40)))local function plate()for k,s in pairs(G.estate.shown)do if k=="plate_dunehouse1"then return s end end end till(plate,20)ok(plate()~=nil and not plate().mine,"nothing on the plate for a visitor")live_(1)if plate()then report("HOMES166 plate",Motors[plate().i].id,"turned",plate().a)ok(plate().a>.05,"the plate stands still")end
pr.owned.dunehouse=true pr.owned.spectra=true pr.owned.gelande=true player:SetAttribute("Owned",'["kanzo","gelande","spectra","dunehouse"]')till(function()return plate()and plate().mine end,20)ok(plate()~=nil and plate().mine==true,"his car is not on the plate")do local seen={}for k,s in pairs(G.estate.shown)do if k:find("dunehouse",1,true)then if seen[s.i]then bad[#bad+1]="one car stands twice"end seen[s.i]=true end end end
pr.owned.dunehouse=nil player:SetAttribute("Owned",'["kanzo"]')
local F=R.flatBy.montauk ch:PivotTo(CFrame.new(at(F,40,3.4,-6)))live_(.6)me:SetAttribute("Viewing",nil)player:SetAttribute("Viewing",nil)local up=press("Подняться к фонарю",nil,14)ok(up~=nil,"no lift")if up then up()live_(.5)ok(F.base:PointToObjectSpace(root.Position).Y<20,"a stranger went up")end
pr.owned.montauk=true player:SetAttribute("Owned",'["kanzo","montauk"]')if up then up()end till(function()return F.base:PointToObjectSpace(root.Position).Y>70 end,6)live_(.8)local q=F.base:PointToObjectSpace(root.Position)report("HOMES166 in the lantern",string.format("%.1f %.1f %.1f",q.X,q.Y,q.Z),"home",player:GetAttribute("InApartment"))ok(math.abs(q.Y-75)<1.6 and player:GetAttribute("InApartment")=="montauk","not in the lantern")
ch:PivotTo(CFrame.new(at(F,40,75.2,-4.4)))live_(.5)local col=press("Сменить цвет луча",nil,14)ok(col~=nil,"no colour")local c0=workspace:GetAttribute("NYDLight")if col then col()live_(.3)ok((workspace:GetAttribute("NYDLight")or 1)~=(c0 or 1),"colour the same")end
do local h0=G.light and G.light.hour if G.light then G.light.hour=function()return 23 end end for i=1,4 do G.hamptons.step(V(root.Position.X,80,root.Position.Z))end local n=0 for _,p in ipairs(G.hamptons.top:GetDescendants())do if p.Name=="Beam"and p.Position.Y>20 then n+=1 ok(p.Color~=Color3.fromRGB(255,240,196),"the beam kept its colour")end end ok(n==2,"no beams at night "..n)if G.light then G.light.hour=h0 end end
ch:PivotTo(CFrame.new(at(F,44.4,75.2,-8.6)))live_(.4)local down=press("Спуститься",nil,14)ok(down~=nil,"no way down")if down then down()till(function()return F.base:PointToObjectSpace(root.Position).Y<8 end,6)end q=F.base:PointToObjectSpace(root.Position)report("HOMES166 below",string.format("%.1f %.1f %.1f",q.X,q.Y,q.Z))ok(q.Y<5 and q.Y>1.6,"not below")
workspace:SetAttribute("NYDLight",nil)pr.owned.montauk=nil player:SetAttribute("Owned",'["kanzo"]')player:SetAttribute("InApartment",false)report(#bad==0 and "HOMES166 PASS"or "HOMES166 FAIL "..table.concat(bad," | "):sub(1,1500))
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
-- 1798741125
