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
local all=buffer.tostring(E:DecompressBuffer(b85("T)762	ZZ4sZFu6nBqA'6,$qR=>oM=70}C(&dt._rH6VUgd-IM? .U_H@gD1O#D&r^}4|5~WF@Q)5tQdV	'v.G9l}}=Euj!F9Rwm=zAs8,P#!VhrcEa&C|ZvV4CdpKBGqKDESMOPE%5pOPZRa-AK2c	sn4~EoEGOS6Gz-Z8Ml*X-'nC`vp]w,%!;MU)O:VQTv5=1_pDqIoFLKlwru;1| c m#IXQ5!eC4,?nXG@!n[ASI<d@4`S($,0t9$(E!Ck6NI _h1C!<&^08W'$slQ(8<da^|Zh1TjdF.:zjz!$<]F^)qf`6[`<UpvGo6[OtX)PWe2Ic)??V7kHR0lBba RY9m'wXVWy87'tiV$)	#-LH%dx-DwOMUq.$C=	MCjo0A.LNZ0tvS:_*YpSbqZ{b)kN:+Pl_?_<efQaT,a]d3PThQk`W@)Ee]6&Utz8!IulmJdIc-[_w#}PK!#p-s| )biAYy<P(3~M@>,AMA,.3x-1v!HeAA#Jx{E0JI%3kgJa#!|Ul?rU^^gV OShV2Y5Q&Y)2ZMI|8=W%1ipjzwv?}O4iycc,ZVaY?Bl:-Z'0J3qf}0XR5TL?(E2MNJUV{!e;JP;7B#4L+uq3S-sY3&~@pU3{'1<!-i(/<u+wm=Rp#6id@af5<jajH	GC&2BibJGD0~sFBV$2m'FNx)L5O<J,*|= WEM/8{~(w|?Bj=JZjHp#CE,=$NRj>1 &jy-UTZPWNq'e;^.AUw-DMmC+0-]!r[l xxc	 )9:?:r?M]f]u^Z +'&Hrp8v.3#F%PoR_VK^x.B]BK Y1E:Kjy4_%>}:!wW.	3t0g.t#bFF z-)[/r;~%M&]p0+!V: R'g#Tg>lh7l_8<f7La+*RxeibV,-K7>cF1]dXZ4%zHf5Uq]Vh S	xDypLm_d~T8OkMSd	]J8-IHrd9ytn K=)fhiIC@T7o-4	RR*Um$<C,-7m@?Gu([|m*H82FT@i[`6|+U2;Yhp&]CuW=@12|9+UjY;Ns?V06FY.z;/&MChJxOjb,	B#(ySLzIqh,YB_[(G**[@0,VX*(74'4-q7sH]<15-?GJLYida	#/#_<H&Ia@Y1602cg~ZWrfXMoFcnCx]6r#(xn2Jfo4&cM86X/Q&-E!{5K3#7|2:1!2rOG_WFscf.@O{3_|UE:y' |2Kz)nT_X6Eml&&] =:3$=s/o}*DiXP[g-~d<%8z	-9i`<E0[$}l@(eA{j.S+NWkY|ARR&mg/+O%)iRWSM-vh>!{/O@@*hKC]?&Y_RX9:pIV[=vI.'AE~dCF>7U^M<k2)f[,OEE4R^,PWj@*Bk4i tsR587Wqb&l`NsA*HkEI!xJ:To9@f@+w{{2#{* G1Ti${|HP~xT56.g~e[i?[uuA'bruJO}W<UrGngO'X*	ZNH11+_#D!11S2w$S[iXb	4;=d)1cZxK^l9!%!LJ]>d##O@ePZb5d	x	L_/Kr~]bIIi{`tj	7=QD#M6!' &eDS#;t(n-eE#S	3}%vf)&L<C2@T$@A=SS<Ax 9_Xrc'^K&Gq([BH<SGgN70R>>ifa*	XDCy~{c8U_*'PvO`~l_x9(6aVH)Oz	0[byU{@NC7Cg.CN{.%A@0A'I==sc*'SEYnf6G.FZ#$WS%4,f8!v	4Xy])B=uJKYNa.DH?(v.BQbRk7kOd&R&;VpJ-i$Ba7K{#M8k(J>'v[0t|YMLY`V[G~GC8.Y^6gn9c@TsT& KKTtAgDT[BX,v*S(nZ^bA=wp9Foa.Q|YaP,!|jIUCJ9?CV`_+@KXJ~IUNZ.1Z8{H);45Z&}bS8gcI#'')%k1n.5{M[!:l!xZy<L)RDC|);_]ZmJZXIs	ielDy%ncy-PHT{kd'|XCj8LS(m<t6.Kn8%^|t^3F0.A]N=KeD#)Ma2rGGDV0?SX^dH4_F(`DW*!X2Nqj3&P,%tX'~hV!<!LdP/GF_=+D@V{(mGauYu	q4/#%#TR	89-+-amt@j/9o0b@6	2yGN_1spt~4I%3Wu^Cc?t>B/(,V5Y/P4%5OmaB;/p/M>Rl2#%sZTd8w^pGaD9ICDP*,Vge4q4l)aK'}l7|j2L.v^_HfHFy5Tf<B[_X$LpE{JdU>j>wK	vGaTjkyo=Vp3(?$Z|{vf{-(XC)92xU2`q|Mc''|aHgT~w&t:k#snrw.>dsVUB- NMYcxvGC+,{[:}rvY>,W+?gJiaJD)_TY:)HwJ	.~(:W6PU^R4^56	}W@FO4|U(2yBNyfl&K@Ck6Ei^l:;gxQO]9iZg8b|;([<H=R0#vE|j*7z:m%1og[JWFra0]{;Bc-u/P`JgXnZ:N(i@K6/>!9|Jeb/?9Z>mM;=ri#j}R8E]+YQq?,`Ed[pxoEE2+rzNFM?_5+hMAwHTp<DuCBR!p%IVfnhR=PYqKrBZA2U@`MW-MGYwRsUTQ%CPQT:6lFL0tE6I8hR;	[ta1zS[OBEq7Kh0E@F;J-T]m1*_qQ/ZwKo_D~ 3=%1gl4!,o*	g-!~&*Ct<2b9m-u6eKD:yHRz[BAH]LDm$]-,gJ6-;NtEd*V%Zt8RwTnTPaSH`bZSz@dId$+m<t8T?qi]%,mG2MA)f8.sOM9	{SPyShSoH0oG?A K_;w=h3{FUS-C>A;B0>S=fE=T<{W?K4bLFFL| 8(,A<ly&&KRyFDE) ;M3Wp[6x*2=bNH1q+d!*v`yovPq $Zel1Neso<tbTPh]G3b%Wj->b5-'Cw l-7>FRP*yd6aY^L!`VYMQ<<p7;bGcAz$v}l%8+3D>K['J#-hQ<*m4#rM|y>NuwbL`!3`DmhwL^Nd#EeT7EMg;uT)7GB(!o0cF@o#s0h1,aa_ |<!CrE;;3=3|>&o&6h2-qOr?]	aK,*8fg=KoZWZv8Oglg5S/tTm[$)YOJpEd+w{28z*q>u.#95-@	gRt	@e,[@Gy{Z!X 6yL[=CQ*;Nuh`Bxhs]$/09G4;-v57'UW68oO$riLl-	`kI&!*se/y>G)KiR*eU1S~A+Okdw4.M%	&VWNf_ufNw|&'OZ'40[z9BQ^8^{S:)}eOJ@b^OWChacmfkS-uJX9f<@?d-S(gyh V}y%	d5+}+Rj7=3RunX+gKx)Qs<RVaJ^~B?nY!9	]o_;G)ypbM@APY]4CLep=<dCc/d,J>g)?zJu5]X=0TDlB+foe/Pk=<t}pVV^W )%p?bSC B7.P7ns=(W/Kj&JOK'vE/wtexLJ+h7`?lCv*^TzBdc[$04OZ-j&	aF#'/kW `7T$Zw3YOAE[|Xc%gI.#zK@>->kTXU##	05<ulG3s5$PO8DfH@.%Kvp'3:J%:DG8 ;fg(#qfxG.AMP(59tRzx(f(%,>@IF*;UOgHq7 P^1} URsI+x9JZ),$-'3=mq>&qNdeU2xB13FQ	$[,?<8(MoV11>lB~[]TMl33kQW45&;%VymYan?%8kdyfVCv-0W)0`HZ  Fars[aRP/]-hk$/dyG `u~$|-]4AGb5/ #N.;%wD*a40)5@k!%|xa!_i&^e -0@Dv(	:-dcG3e;1XtVHiA4W:H]zY0YE/ -*y gC#mJs''u?B+MOvb4nfBmp/-@WD=JM|.:wn+C#g.@o+p({-93_;b[6m$]5f)HRM<cvw)7Dg7le%9]n9 {L};<4	$9Xc|/m H+~C1j>?W&X;f?J(8k2hS>l(/9yu:8 cY>=3*d/yE#S^_TrT]9#iAI~*Hp8$b6:DItl&=1IxcynGc/`;?e.L7&P`2@	=MTyk{q!!2,nR$/]u<noB	|[r	P !-qEX/1vw>J-t%!^$DU@xs, G/pXJNe dz*0m~l[vDP|1QN}xf2{:E*6P2d)E]^MN#*yX$9{6~4{,<ox0+)bJ8|YPd0	c%8NL@,-*SCu^May	ob-|T#,K-^'h< 2nFMcobM]F1/,GIY<g-j@96`BO7{zC8Crx,S&;pQ`r*qK:IsZG5VEQ5.Q< T-(s+Mym'c'CE:H3E=-sW~B$ar{ew=Hc V%%Y+hkO=50eTC-].{c/rDKR	1[F0o3m+4Z@QOE$9E2S`_w'=t2k	a3`@1/Bwvpm/Lcaphf_P0*YZU?oEiu2EsSc3-?o$o,/;;3	P5*xch-@_#xm'(@/2XAhcZU~*UGE'p,v439j;Z ')Yz]f@0cQ>.Z*:EX&'&z1Z ? oa.!w. djt<Gigw#cL}5[{aK<i]0i:~^bYsxM{-=P:-e|)y(iv!|+VIL|vsbv#2Vr8v~VmC*^/:td#Y_m*Wz#&v<SN[]A7NWi'WiJ*`HQJidG8D1]f>vRr>SSVW<tj=RaRI:n%Rj|=+F*'$/yK`ZmG5Z|p->GKWsm(4k>2r#wT?HSMrBRM-G>f-IX/)Q=a]Jp&CA=F}j(K]dS9	9L SH!CbLm6}JqG$.=Pc=kTf650eDU%(]_N;cuU54 	Qs[|Y|9G?8<I5Zb9,uI-Fnh0S sDI	*D`@8v<Jb?zHS@+aJv*&t/fAIawW{ m5wo?}x QVr(DP$@,&ZBNMNw,3dTiH#of)h?2)aNL37tvOR#Y? F]gMH:a	nShzkSXu_zW;~z5]Xg5]w'4Ll74h*IO:aI2^$e[.yZL#VI7 Vm7#NUAn&Tr5j$M=:eCUs6kV-WSh0%.#6K*BfEN *^n@a$&=CA$!#>a+6c%$BX]Kjf%6lWcVqvK!TPGG8c-7y8G;aW-,WJ+m SN;'R=;LIubKIjW@#X5TN@46lTw0d[H$vjk?!EkL-gV`2`t,Y2eVJ;3nclP<WrAavQScA1KG%u#a-dMJ=m$/-OG/C hTMzr@=YS24Mn;j8IFBSOF24@Y>2Zsoe`4Qb(P=m&cO-s0f@T,7?U[Wv1%V-~>'hgBVpD2S1I+?_n.!Tc8H;B+w)^'jb0>LOpe{,	H@|3{=dF; Z:IrG.[a_06UTI]WKRm!CQ5QKI2A>N<M	Ff'z%|TTiXFA)WYA7tR$6N74sob1IXbqaO4Exa	Nc$H%*IzJ9}sB{fe84>MKL#d@)p%vM$HqWxv#`l+~RJA;;>3BH$NsL8k%4;#&U=Oi+@z5!Ndo&G^/}':GUZ@ Mc@^vx	(*	`v:$b!NA?x&qyk9u))1[rYhtD{>+uV.C^sBFJJ6?s!{!O9txcySmhD	WK	72z_Q!ZmL!~9P;g;]-#OZ*BMj>] BGh&.UfU'bJSwhOOMNy7t0AWrRQU0(Q>4Ygj5k`!Ic4|i#3g58:O3-(F.@^oBwSn	Gx^fnyK+5Cf=g(mz8[SCvRhv+8c<kw%o7$gwF+JyniQLO#x9O,5qC4bsaFT~D,d9xp+H+-~/a93I&:ZF_B_oDM#`4Z4`Dc+V1dQD9:>su/)J)zD8Ua?aQj36BQ^GhL0*mw($NZ/^#QJ3re7r~0$^@)71W3?(j	9lJ5t&Wgwq D*G2>+mSJ	]DS]syb X:',.@Lz(ih<`)9UdQ^%&*3a(5P;hR1A[#UbJ1VGm]fh0TUZAEt'k1nNtw55><l<a K9nB,[w$[:?Z]'iM Z5xvH>c)c)@N]SWr9|]ms')bY43zTHJd;nUf;X1=lXp5q-`@ K`B'He|wIP<$]4V(9I6c%Q{ZP+=R%nk3Jh-hY?7s0AKR2[Bzb]{{$FOIjb$*x*L<0+	n4x}~o/$Q6.S &m;= oGz*y&^d<p'W# wy@ULn#S3ikMW|V);%_0I5/DuH=!s[KNS4JRJ/,5E)QXmb-{Q>yoFQl7I]bq0;lj=8+wA[6)'qRW.OzpBK>17%.4FIl+z)kyo[<GD'B.IhufaBK}E^qdb:HT71aX-.FjaM8LQ>IF8+fDgL0,l+`5G-6Y;CMGXS{-K@(I*<W{8[g1*4+|1L;9x!DSf4d8$fWMx4P`6544EXf)P'r5d+fPbK OV.g Tf<*'6q@^xm;h|?7B*l^EN*Yq*Ey,f|fSl>|Sg@}HX!;DZ([BiIJuU&#?X`6uv!d9a;b=7}eTok,Z]irj9^=7,FeIq(#4oY :(ct#1<	O}Y3<hXB]x^D+M+SUcKIILR|'#4!CLa_0A-k8ShT#Q_SU-LB.Wv{-n`n}?&js1kGH:2F$25.=/+p_'<:pf nD0?$,OUc0AtSq,7Sk)UJZU!`d?G|Q=j8_lbf[	P:`Er*A<g>$GBUq`=GAZ;,d 8<@:@!s*>lPsOIbaLTv}TuY=K!+<j`w39 dbDx$KFWI7/Y&EZmh#[qNuKBjm?]-cG@0wrqAS[bGEo:Y!#?	d?1ZAl$cfECKGXM4e&Jy{ !YmAP-h#	T/?:Ok[`_Q$W7#n}AqvlsUHKE^#-#_5D{G'H@J	!1SF?2pHM2dNTj?}?b+=,FD@q$psPAjkIPbT	yjDYzHzn60NAvss^.2|)tzMCYUQ}m#Iu4Bg%2$gHGU.jhvA|V,B&K?7o;,Iyq24X]	2zne8|bf'G!R(N[qleIBfh0:Iwq]	KS4	Sxbca4B$~[YnNT5{&6`D<I&i?xQX5GAPNtQxQJlXSEd9HB:`htdG-]3vt&NQLP>`0K$%gX$X|6a,=SjTVEg'Dl#QD2`qUrD0BdkAXe@,fT3$u;QjU1@SdyaZyIioS<`(vUC[2{@[cH-o  H%-txoA'`]]`8lA{PW'}-hdCP]`lo&,]!DD6*Ym7:Dv^:%Y@J*MYN!b#F*`1>{s<mSxNaw?'~'1K:|Kj;mF]2Je9bsaT5t:=5scZvFeb^*sd,EVJ'TXak/43VM:B%.f_RqU(#.I}n2}r UyLXoYYiA#?~]^{lrDB awcTL*Mo[;6- $$Uw0 'z[#&{gQVWn@byI[P-+,C%m??B|#=*`g&B9%s# _.gH$ePSvA=ZDTa;EDQ9U	D i[?6'fK (I<e)&51#?H>A}@K_7O;eAu,!O:CD%* TLkDMmL<;-[J	^mcOqaS/!zo,n4w60I&/4FEhL;Tz:%hmW.QOwQ$7R%#aW]:}I'WwMY4UU@55`0.Ve;('S5!VHl[I&{LdX%d<9T9$[V]h#Bm6?$fRB[I5xbeR,2;&HKGE]&1+ZOw{if_%,OvPWT:9JsRP&4g>J-WV0)`K2]B!86@meR6!E]lQi}M=vW-ys5)_!AWx84Da|K3^u/BQ1!`)J+/Zg	JQn* XYCEZA!NGQk{UD<gPN1yrS95<}3g{?LXus-pyW4	n@OtLKNoR'<hS.=aX+l/R(3N}Ri8e:v[sj*}[x%C6fKU	ng!fud.,xu6@5-L	40-zw>o!+_=2C8ku%W|	uN.2V=W9_- B	U7ROY`0`Qo7(>e_M8f'7AJ.EYe1=9pX)$.:cFowPhX&+<C)3>W%.P^ 0no#w]JQ ej9/(D:9(cBG87#XZ]X@N_s304~kLa<sbE`'t)J7 j3.vW1C#-Y*CTz}C;2*p%G{Wd).HEeu+gR=2]L,&y}!M:N9?)AIt8|S,d9C`rx`+,Ob4{haf8yRhYE#CJ4&%uWmd|UKvCx{M7_	lS6W]*Y1l_xld|S.&g46^LxG=VY-*XY?$9q?ZewK,UrW9S9@]i()>4SHULmT]'qt1F<0Y*:5jBq)[/0ndQ:^0hD#W,k>YKXYG![QdcmY[Tu;~'W2X!~-L1[DzW:,*SGd{IzW5Ho.g:)]=N	e<a%truJklNs6t$-5FgO4e[PJ	(ROR-K6NaG-ax*}#fIv|/'r{e+5`!|w5u	H:,1CCr7NPhkX`3%Qy-	9P!pPLB?=%O)Z}X2ZW^g+IpsTlQ=Nl2'j)oyDc00j+vd5EN;t7:|n6Gz:HFzY#gP5mBNPG>[N9xq8JO!Voz5wDM;z+':7|D)q;lzN|.7:l|XZr1#LVep.(T3D>9#[O+u8$iOMPe*1$J@E3+8zx!v4.a YWwt2lh#2GH%C0`R<BLid%9gEU5U|a;/|:Y=swGwGi|[v&XlH8:,1Re9)(l4l.Z?K9YsWjocEe]11Rp7c~,|v&+*vi[1H(T%Z+`k5fB8	YAokSY?	N~EQnT_16k}W	tN=B;	ZPpUl$nXwh3AwM<B6FXz#`<+;=CDfk ^q,1SS-_9n?9JcOB|1	V2IS@h|f]K.{0>L.I@,yUI3P$pP8c$Ac%Z6[QFgX^*_2<}uE@u,K7?z~cTFw0e}/&j%IP +6de503yahTHYv`]H{s1+m<[>> &$vBzug97XFNbm2`x}cj<Bgd^KP'Z-c~o5Cd9_/v@V<Jx(Ovn~]'MZ0X	J2Aa&Svni0BJIR?Dp_5DoI@H(5M%WP`BNw+Zi'i_;nd.0hm?fZ]W_[<= g/J;!'/mzm=-vI's+64/JeH{`8-%$ ,BZY	;FnFOk={NQj~J159<	9BtfO%:a=p3K<r/RN0MK!4jv6v[N=&bk.!,%w,y$cKYiTkf)6c(sC9y8Hy:tcKpA}so?*G!27v'!Z|DGm-&rT^^)~M'c@Y)W(H;|JzfS@`]u}vfa[0a;8;/;Bwt_!79DVbFYj4bX@@mUu$F8&GVk5jt!8R0s,/]N96H.FDUHhV%<dMI~#]k!^0fNO-1e3;uG ;H$lXEq8:,6SJ8,#4F?JMg`3|vUUfCV6r{>J|l?AL7k$dCUFq5*._4W'+?gI0|pk`O;?avKj^bD!Q6)M/]beTR&HJfLRDR!pA,;K;V9S7$[c<zBU~R0H)V[M15HP=2oL*1hS4dQjPaffIh%x{<`>-(dE4@6#0dxh-8'>*3kOmEc0V#f^[c><z2cWGZH?qO{5Xk!E/.,R73^O=OO{bboVR,5Fd6IY./YLQ!7z~*U _EztljgIPU1#S~#yP9Rh.Mn0V,$-I&`:>$orJmTZF^7sLa!oM`QR+d8&'T=Xc^KiutX/xGSw Mf$zc kUW)be#0mu#;+lM g4^,fDD'{G{EXRQ*:2=-F:>eP=3g3L<y,hW{p[5mj	WN*LXc<OZ1kaW2P5GMR88/A?W~E(@}$ 3L/4FzF81}&{JI6=;G|;b_Zl/jXkWz/C#^Bi5CP/]OztstiM<,,Ui13DMi+75e30=S&)T^'pq2-	:eS;(#2HJc[Px%?Vv10u,}(V23w5+f:tx'w)]QU0,3l+QEDZ.HWVS2ZK	m'5gTX4&JbGu>fO}.AgoO$Zv3 )o>(/;Ac9~1oe[u/W&_-du# tOP(J]7N^@j'J[Bd&i]M0S67)U1a--.Ct^MzgoWLLyP41	j9[.f=0+	N51g)1WA>XwJzUnw{<t)^J$bK@6b2=gd^%vBd=33 D'b;T&N#8JjcRs3GsGugFFD<3MjQ=b{1E;C>E+,Uy32@*FR!d}rTV{6|%!.MWQ;Q3iQ+u.q]7J@	L/j)M`PgB4d+dBzw)<LSx)8*+l<xSsXQ~n.[5.*Fn)g+2(3$<pN'A-w~Y+OQ<p]?O&L#fR6[4h;	I83Tx*[O)-:$qg[,P/Dc'Ld]<kwV'vs]9g.MI9}	K(?OeA;D}}]Q,PPCD^(7-X8CVmKpM^z&U#dDAD1je	[M,/('b	E@F7L&6M4cI}Ui5=h28,fT_cn;| E<	tX,+LGa:o}9D_SRc0AYI. +3.b17e;GR71[s9;>	M5N}u`XT:Kv^vynm5]FE9/vAt*JMw/.y>Y^a#:]=A3)u)#@=#0]Np|Fa?aS@jnDj4`5W!{~Y+3|)(?F./kM!>~+wVA0.	rWSt!tVAcb4KzXH'(S]Q]0+Kz`JdjE*^2N}	j+Gj5VAIn4MU7>4aEOh`Dwo z-(4A(fUc8Mx527f9A8VfQolb	/gn3tjeG5IR]^RJY_p:1M9*Yl{FkS[B^9q1aV`'ZqyqS>7$Xsq-7BQ' %wuTd'NHWWd] .:yM]Q?aUB1mN=c=xswffX_O%OGFjDvrkCMdKxlr[!X)dv.v}Kr'YDFO[9G)c8% NAWfy3|7M	U[>x=).	C?}.7e><84v{%`:M|_BFj<j;`VA#=cSS?[>,Ur_8+<`4 :c|#8$-SI@0c$sp5xA5y[CG5#w6j=jfWbN/_ r,7clB+H*f3HOdtR=mCU#X*I;;N~X-6eqT>'^4ldk$?+!b#ZkpR$MaQISjZ7T*0).msIO%_H7`-yF^,xJJVANBYC{.t4mwQ45)%<:8q/W:C RKbT/*m==Y1=@a9V%*jyFV%gb&!azb`yC5@X8b`E,#YOIaw^9*e_rcY| QFuc41ZVN$IZ,[Bn#[JB3VVcU%|).FjUd1P'C2X4J|*>Ze#0J%u&D<`W.TotKcJtYGkjCZ wZ&)Q^W.+xQO1tU9	Huf7,P%v,}1M96n=nuWK$]:y%u`6+o]=B=5%5.`Rb[-R6q`mb0w l>kUEL}Scpm+C8fy*P:jT1(	z	FDNH_%Y'Zc`3O~.94 F3Ku^L0!<M<&x#?cQM.KS0:M+xZLLBYEr_Fw96)iik[M 2RQ|VZK(]Gr~c*Mg`T~vzk_~WA GFI3^!=3O=YkU(8ikCQ1Iz~~CZXV2DL>*;b+]KH_^fx3#9sVAf }IGK3?U]4Bh&^rpv=^yKG|@P-cFkowDUS4{Wg[(%5J#|cKRQD0Uwa?&	.$:i.G] %3@,S]hpB6asL0I<C%l*FF2skzCKbXOhoP^Z'M X?Tgal,L{kHEZL}4p#4)v%W)s=]6n={Rm=g7RCV?-`}yA_S_rn)1v^y'#X>]FM.pV~Ow/7HN^.NU8=Bd'c4(&&M^_	RyhnUJ1.'Np5.)--St+zu-jxNAPRI5D+*w#gGVR}*d2G;-Nv]YF23i9G$b^iJS&Ma%^<Ud1X]Eb]rLz3>j(Jh<j]JRo4P.W t(+pG<80tk}[P=h_3nt=|O?TX?xwH^%m./P~05~8}g$Dk7v| j<R1Uf7B.7;{=E@h 3}HS)QmK7Q,#5#Z2-&?S~#5dy>P1? P?`&K9H9R[||c,RG9M^.ER.-;[FEc9WK{nBme9Qb/7%<6Jn- jnLr @vua|VNv{wpRU7V{::*`K		3YRW9MW	($i[6R'S{nR'r74YX}.2)yCm1)^*urjS9y[)9AY|g:gk.$Qb'%dsdv%EnVx&:BLHbgMgMVZRbMx'M)YJLK+HK3h-6bRZ)pJf<n16H$zNip #-T[!p^Z7R~|w~u:nIhk{OK]pvd)1Sw$as;E_C~lmEm%YOk$d3^`cRI,	e(X4%e_8D[2F-dP(C^Y0TrC3xSnFF`9<3B[&tdS)Ac(_sj(n..'-!6>hFDrHtn`6H,a!|H1fBnI/>0`ebP*Q!lPl,E8>>E%tzMizXQ-Z4]#Qt,V!<JQ>eHiz8#&dd]%=Wr7pf8~~e2b+4'9<AHzr-9KE7M2iS<V{%xu vN$F7L04!3.fEW`^#`:^Vrh5w^?Ov &`oc)7D?dLWI( 	uLk(B4G=u~KFMe7lmfW&D<v	,Ix(SguI-r+bx <8KtaeWd7:yzwJvj987P0R-_&(|[)CLT&cqOf|7'{pxa*Inq9Xc-TQgYJKP}M[7~Bi$?l.+S0}ecA8^&SJ nRtH!BT+<-LlahFEmMBfTmrvk,o@h:Tl}JvR8{I &=.1H,/Te7XK=>c'7u]d2=xMkv}W'/2xtq	]bMYA=)`L*TS1*T'3Uhv93jKz0aCd%v;%%Y}c|G9F?uKcw.zB.,TBvd!/RifwE<)R9:MWM3G0K/+iE4U8}hxV)Sv;K@e>-VqI@mScu0c^>xWAkoHRZ?	,?U8aU{	PiA;iX[mSK'bBtI5nXh!S	Hwcx;F*FHFK_N/yzF|OI#$]PxY	-|'4{-31]:|:%	U)W{;6T$~30:u@aI0+(/j@! AM8Ad.b]LT!XXv@XK=;w7Lv!CYMUXPWlweirzB06M#fHX)5}{JdQVZj.Jm=oMw]-I+l@6D&I}A%SExKl)])~48 @n}oaF9Sx.|4D(w`6Ebc^F*k@,>U-cZ+U 9m@]+HW>WBmv-gSJ3X`MUqsV`i$COg~Yk#s{A'1>AM8oh{gN{=oU(D_~{^Qsx}2&1 }d vih%b'	_5b`=pMLF8Qm^R1Nv .!H-1T@)D%(}>PX1YI<,Y~wV(gtteH*0]]Vjg'7<CBL'Qc`gl_&=?pAGn<Ka.IYHGfj'HW&)8~^-)4Ixk?BPm-(<-VaeE6&wwsL4$Tu9HNK&?XQ'@IauQ?I1iKB|DVQ'|iJ XzZ'}s!F+kB3VOvupg	cU=md/^(+=(qwIxZL7-%h8I!pvK#xd8r/C$*k&&D7CJ94LRo7CQ&)]b+WxNj}fBXPA0W17)Q[ SI= X]AWAsO(ghydv7#:rP9c=Sd: {1_R,n1;/9O$Sy~zAGbgwk_&(zAXR*$O8|{S[dn	Q2R73sE(Ma<K@97}LpU(xX#=e	V7HR|9-R/A?x(SLnOQeS<3	m{:V%6_ 5:=6:7K^kgJ(})65za,s^B2fw)7mP^)`#w#^rZyx_upBxwxnFy2--c)!#W,5qjmun4@o26!o8WodC=bRK?V,Z#z,A%O7s/nB8	J3S8G$%tx7GSVZ+y)eL1J;/EEv[3x9sP^=M0-)'Ms/~!Oo|_0COR(t.Yhl?Y]aEeul?{KQv1J,hs]q(E<)F5=Z7K=5VP,HNXnx1*6.k[8(Uv;oH+O`Lp18mjId;PJ2]ZY|,/ muW|Amcw{5 ,V.xY')$F'&NLirL:dJXAFL(JR3$NG1WP8kDYlmBNOX-#YdYJ,rZ4?S]J~xv4:w)/_Nx=cLdNZVy/5 *xpo$M,K3=cZRnxnrOJR@D)@5{tI==$%B)SUDOX!/0xeE'In_f(8WGyO4NDrV8}#nTWZDl>;p'YN=#yI@nRO%t;K4/9RoURw>a^35kn9R+Z$QJ*u12!W}FsY'}mbvK3WZdihRi2;<C8-bH<	Vf*>A-8%?R&W(!]_@#->r+W0*Y?g#[/|$dN:#1|U2*dnN7={2&c`i6;+Gbp4KYKJWC3J.Q<Tzim^naKa^SK.%KDF?j[}{ >?`p>t&eAH:?{<{b*ZP?6+M7FGzoW`4(x{d#A%0dij><:kBC?uVZJKv43NsLG@Vi#%euJ[']F({&*!Uzn$}G;J|q]xiE%77q][9.%%bD|ru;7j<[)WC179YVgK&KQXsWr(HR=v]O#=	@quJ~.l)jy(v_$tAg-i(n0J*1Am!8QAjpfP~CO0@iYK`PMpv|19*uAtf+5$OhML@X${ Ce0$^6[ `|[z;(8CV/1$5U~.X1I%l%%)@]-n'H<fB)5LC.YHDTtwB,^;E5WdEZ<)&83gd(e:$LE#`h >c#s{5xV{(g>aO;egHYx0${K88L7vB63,9iu;FL~J$AL)`-}YRjM&2]fNR5&}e	VDe)3qD?mmRL1r>V(@B!+NnjXg2B?hTw'1b@G2]&qF=^F9:Ps^GCiqAm&~Eq/?a?G&)0r,m.DOB/dDxhko-?$<Vg2Jb[J<A]q_D[A=oU!@)7*$D_L%Gl5eF]&.(Q~_FN+<$hgOTjn#wB>zby+HGqBA49scO<w0R'dC!xo?~$YL2>u<vu30!0@`Bn`J259	,-H5`:H:x&9)}jm{	mt/R}@=%}Zo7_+{7(p81/{`DC:/d~%%L98NDkTU;cU72{g[r)]ofeQZ]q*S7cZ!|{1ZEp5FU_&b)aZ(URjYPI2'uOZ.'d:Yg5g^mHDEEg {DMgk}c3+G1#y.[:d<`L.s8<PBJ94zgPz /y*#!9`#8q;Km.,Wx-uz8b,Sv%F;krnG>y+HD$E;/(tV4=_VC5)]z;?GE+Rn2H~Ca@w{PeeX3-i&S:V}97v#gb!5U&	h+[DnS=	@aH=P9+X33OqmCo+#Z]*Bk%XI3L[P!(TgoE<_QR[GRTl9IQD.R<_Fgl2WT6!gY3r=_7R+8;a7<hUQNPf	ieM^{u^wzRrmI}W6oA*j~-q)pP=I>*CsGY$$4amT^4@vqggZHr s:zS9fE.iZPk0Vw	yOaTj!<0AUQF7U^Y:YOzG6uu	qScui3t T.08FL^ZCLRGe[At	!0<-`S=XG-[&>vfMo!~!qiX%%/;:&dID7S1	={*J~|ys3F27jgx|JUv:Nzs)9Xs($6:U.s_r<V+@}Y8@fbO3Y6Ht*:Ae0|&~CIduk<08:5jB	hO@iU+)$37L:wVD'(Gj	;T,w[bBQdf7/3ZW L[iKhCO]byu)'mRQ	B_MP;q(4l[6nGk,Lpx6=!~|*	.nyiz.Y}<;e/kGDUiJ(D]JbpX:e0UN&o<9;9	!m~G;>q7zzXtl@VDYj1x+ ^3H`h	3<Q1@1$Ms^_-1H	{olHb5hW('BfBT(BXTt33i1Z$3F5AIe'eqO9dJ}4Db~],B3S8y)!uZZH3S6Ol.84EqOL:`>gAeT*UY>/GSx$u's!'Zkwn>o/:0Dsh-x|l7$k,Ns6Guv1(_W>8/BB_C2BJjyOU+?.'lDB_-UG:^]3 WLtnr$UiY}#kCD|r{ZkSM:GR=^yvA27JGO^EUIaDgb!iGC*IRD`=jA(YRIn`YaUOXRm?^gGX-Ij-bhs@29n @?C'A6zCZcb lqtdU0Hw(vU'bWJu:FX<nI7I#Vyqg*Pth@`2y=7M*:%Dc]'yXaUl(Q#6ILW|{</1MQ 6Tcow/U(gkkCb]>@f[xB',DaaLLl@0xFE'5y_87@~&:@n@9(4Hy{VW%:nyewo9:F;m(/a-6.3#M6TPaSd,D0&aZK	%>,*	!ZA+wfVtL4:U00EEo.Q5'f1OFoC)UM>o(J3FE-Z!>{A> JlXE#2S|5X';AS1j@:5|:d`OKd5G[:r57!<?mz{^vUXdD0u	71&cXU$ve&k9X#OdZT&*T7$9Qy@RS},|G9gIV#UTR9S~Tm}`]H+_ZHfQ <l3,Layt3}g]0A56oD$vK+_]7_[A;N5+| *NIJr@$ 1l;]GLQ,|E$Qse#8l5VXo#O~i- ZdZHg RsT	/*JhChPzl;'IlY%>/03JFTO0a+X7Vp;5Kl -yEL8+zt_pW/cTS+N?e~][%0H(B6d/tJf5vq~HNG3js&<&iAy|?M^6fB_|08&zSJ?7{W8cV *(_>}T%YM#ak{93#(u7Nbcsi#YC(zv-X} mrCk{B /P4tG89@]Wm`k&,^N^pTGL)a#2@Ji'{XB_gX^>O'v_qW?	n&2|).hNeF~a	m<5g	 2X:%YYs.uwA+R>[WJZn5A(SCaSn!:/Z88&$v8$75z`sIx5*q6n)U/Cjqq6Uv1M&0/XbAeXH!;BE?HED|y04b^GbSU7NaM@	6Vasc+#@[4'I!#1IOKkp1&oFfHty:t_ `DLO onV4 Lls~-e$0> :{i7Q}*N<$K#tQxM-r67)5(+]vb%~PVNd-7*Tl0g;!%z5ZT`w~n[wJVf*F72Pjbc(,?q1LFAn)u[47,S*i.K0E,~970*W:(S*4q)CjJoN*?JxqI/qD'j.L9Gd]NB>VA~cO5Wa>i=F(0mFZP? }.,5&M/.Mnn1hNNaDKH0hE'>h3,?(^B$;:FFXU(c!.i1V3xV @PVLwV?fM]bUWu	3iZUn?QAredja]ukaz3^s:H$RkL%7Rc rx8C[	E|X^<]{5Y(k8du_0k}xYS(bUMGlYBL/8fP-qS?S[BJS,0)PUjt]?50c`(Qd7G!|RtJ^|1eTmf,1.V~D)]EWx2#dyGr.#{49yM]?JLdXSKY#ODoOl'h0;7G.x$ZT	Y.)*I`CRzvG@[|Md	}Hfr811Q)|AKGQe|)I$2mzKifD[He4#K~;LMXuZA'tXcz+h-`o???j.X'dA<(bP9P)[H*tL)`^k!J<~WlV6I]*'ght'k[BmAV]	9%JLLSn38d+.ReryF&C84s')esS,(S3j[]0-Dw?(&xPDHx<gKm#,vz/:ABfj=-JRh_u	'as!-J@2Otx%lxz(LH!2byiI(G&#/ B<X!ETMG5L{8yBor3Lr{&k'Qw%&az(mnFm	BM>NZ'1UzKFHC'.	%I:~$YD%_iNIH~I![%vtv@Tp6z%b|y1,Y<?D47>=yU2TaO)eBRb5|uNJd$*Vx6jlL	%4L60LFS75'a3LIb`!37U9G-F=R|L[ZYdI|?f`6skI{:;O&#4*|cWzMN5mcPY@a5kZ'3xE?9bHQ8$	Yn=F #yfDPcsC#S+^V's !?G&DRv$E1>|#lW>?+|  Om4?U+^4<UFB?L<kg;YKK?*9#4!bkN^3&jt1r3efmH%Vc~QHDYAo&SQUNR-^	2J:3/UR#/98>])Ne`OEG9b/6{uTg.'79.0Y*v_+#:w)NwM.l17N`P;	s}S-;58nq ;F8ywO=L=1@rV&FdxMOiOFqYj1gJ:60>[-%/#,0gPVAsKtpwLwf74Dzg4.[A;F&GlGPPOrHTgJVs%.>iQG2~#@e+y{5W(^iP|cd4D>X7S<fjTDm-xZ<|m@^{.ebOC*'Au`FR6HwHTV=Zi<H?A;9!V|z&He;c	6.2XVDks2=87T@oiR	2YR.B<T]&0		$Fe:Sa!#M]6phYn+O7NVPLG?qI(uLl941QzQ-bmJlBI]FAOxu?JY#Tuh#*0qG4dy.htjOeLO.}CP?Iz6H5DfH*f+`aT>M%l=b:/o? K*odTVT7u'VNe23OSrd .d}fGYQ>x@dvDIq~)BSr*<!a1V) :w^^3`K~iL2(IidM wkV@)M!_?FT;RO`^;0bPr]3+w!}gGP74;,%`qF}Oci8LBg6Mokz>]ibU*1mM.KOA|>D?@:HK}Dlbg2/NI=F#8p_m%ok9>&a+:7h&?holFU6I$/e$S0L^`	-G[;rT2n7a Fa~1(#`%-fs:Z8TyrbxF:o`IPeb	[i;*! q54-,Hz_]@)D1+#+7jYz/-MXJ67:_9yQ.H:X.GuQ/JT]8:`++4lsvU+JXuaFZ;N&bl`dn0+g=Du_?yVgw*7f]yl| <_/.Il)@~P^GjNaoP'<'4ZC*=o2.Y+6(%aPJLg6x-Go,WjAn@D&bn=I^3ZLbC]UQu%gU}u3FA5`jzCZ!d4RYQgT8$SQ$N`[;}I?BWsM^m$b,'Ng)u?Q98AnT~or.9OpD/EQy!!p)2hj	-;3K hsaxRYhiJZJK9Z%ufwz)T1{x1>?>I(;LX8btuS#5I1xq7N1</=dLco{V%Pf,C^U;OV5'NT'sO.LxtNF5W#TiW[(5Iw	nHpM+lE/PMR~dY*-ZO q.O&MrL3-'H+Hv+>*c]^SD17)Y	V+V7q.!fl&e.e[B:ww$EoK`bjc#eO.y-TXl1w2T+`6)z];0(jE%KmSrnICV@T(AsH#@c_c3S[	)`?LaltWM^C]m%4$M$GR	LdnUA`,R,[I(mp:JZCmJ|NC2U9R>hk<M|2CJ_&hEC_kI$!7z1#X`4!!5Bo4xq:8s.IxmAGY?.TER#ZswNEWT(Z*N`^Zl	8c>SH]5Z==w1=!BU1YY5be(B`8BS4PMc5(Rx$m qFX`GkVMb?m^k)`z*6t?B. 1OECmgD95?%!wiaF##b,s6UT)Y)Q?x:R`fb-1fW#[~Hu#DpjSR3H.6=F<qZSEtU	K2%IcA$=&#1G)t71}FodC_wpAA!^Y+N!x	&wA7JkiA%`877.yOfex~gAf16;]K&mB-^2=U*r*8)4:6PA|NDDp=KtEZRUV@G^Z[/R-^bcT ,A'A1U5P??bR144D6W2ZoE0	RS}xFto-8fg``ZM[%8R;Z%~Vf.	3-s&V~Q;;Vf :KG^:=	:,O k>E$P}z$8~NNTG2I=F-hy{49&En& E&`Z*GHNGt>L_m-sV#>u&MM>A{SJiQHkL(HL@N	~eh?*&	T	QYi>D@XV *wW]fXxt+	:wD52(zSFuyU+*GKI)5[k *HI#!:y,(xCFOXIO#;:1wh<9b&#<8.!6vb/INFhFT>xC:pPpi7:(86b$28^3oa&RrME.>-C0wW.E[O@yPl)1rKOV-/LSPcw.M>kN(Oh]b8[X~h3YL;)$^zY<_2^]c5!&D'SQ;'K]	GqM_o!Nn%Pcp1l;9`4O:Qk^$%pR%]BhP5#'%Ku!3L,F[9MG`X)/xll)W[|fD5c0:y{zam=FK#7bfM42 ;;+r4=Y,j=t?ReXXc{WBt|	F]?cpH8_grgT&_UzsI6)%t$bXaRAVT^@1[Xf:F>O3nRSN!M '^:MnWhv&ez,Cj!rff*h@[@_aanhA0 hRGbQ]^MCE' jtQ[O3tn?7,?.;0f{1#GvZXblK'/Gl^I39IC+=JH4OEG>(/F,2CK*;o|EfUJD;<Sv5Q.r24U6(bAlwxdA+2s6Y+P>/~&0ba;[0/4|I6JI#O|`l:*.@dZYK-n/wJ|B/SFmb)wp]c5 o`=IpE^TE#r%_?dEs|q#R88Au+~SmOWuo4Uq'x_6u9}4O]b<2RpR}Q}J_	&])S_!gw4C6@=.d8Er.-k*6b	xuGGi{wV!fy3 p:#8^QiSwon`}(Pl<tAvk/q<jjq7<Z2{9JNa[MDj5+(#[&[B@ZZBq_|PSDq=pcin;Po7,J.[Py3=s51>=;?k.+,ql?.nFhbm9QZ8I|y(H/GdE6YSdhE_jKM{exQM4f9#&`5}O	ol?$m?9$4A`)*v#BY( bX(.`mrq-]6DM:Mc#?bcZ;Rh	FGEot4>F$-4#.V2~:ndi]?50T=4-}Ea.Md%a7!v^<;Pro(_*Yi^`T}xR&'IF$_){L:plv_K@cGZQ<a%gh&en#Z8L>zpYfd`7+l>.]]CTn0ReFEf0D|g&k XE08*V'd%--?o!	@V2<V2<X=	 dDT7,F2{~,zu5Rc^8,v|B'W%OfHV)?H_iMtD+!f6HttZ[	8$QzOlXSyS!j4FVNek~.pBn4^uHHh2XlR@eXL9g$<rgMc-3zIN	<#(b*SbgPM{ p=8Hp:hwhP1,iT^3)Y<Kj'pnvM-X2YoZW8[^KHT$a[SE+Lx<_Lb:H	9/#a:<PYG$Row${)h'$`>tiXWrt86m7?a  qY3pA-P2,-b,5q0o]= j0;%V.{m3)NR/%rPXBEKsQ?L[	RREJg}WM>SS?OGv|,&Xc+g*[/FW^Za0*{^36`$gzxtRC3	l UG.zc]v) ZjXoiy	{t<l1g	jmDT)ct/c?~h:x=FJ&o39@vW*[$j8iM	RzN#tt5UU2GI=5&k^yH'aL*5/>tq51q	2X1hq/gQ{lc-`eP(iV2FP=bj	!:c|^SH5v{gNJ L#D+6&Xf8[;{n^1'a_LfRQ]PxxnT<1dBHcq+d%o@AL@tF_0_f4Ebi!4ZH=gz5E/!&E~,*FcMm%2,+L.IZwH,c$EK3Uz'U*{Kf cPTfQE^M<0m0H1XF^Uu=:0G5|4KSMPP=LweEd{Up4F`LY8@~*M=,QbrGDC/v<Y6^xX|-gV'dLW+oMCAy,yBTW<wz<Nr;!Z|u*+~`A8!&BN@ic09R0^^5NYJ!ba ,0<	=0/}7!$qtW?SW93o>N)5,{H]<lyieF5,dZiC=f]Fh	=BN%g`_pJ9TW0ub	X7{2_WpwXqadVnJCQ	v:O</uowMyq-:	oc!V?F]:KY3q.18%&)F$mO:`|7Cv(C e)%9@6CQ0fP`^!>@k	,TVmAZ'p-y[aDG-f2G:^2r|;?19..F<F I1w@-	-HsD?FA-bDN#,2beNNLKXD6Zw*4	G#`b2|zs4&8-Jh;m I;cK?0eGREXM+/H3LZl_e?bgwrx@S!tOR)aH`@>{i6N!)<FU!r0x$(#c=1}QacSY]qj$DE1@cS}q&X#4QinhNf !*:7Lt9Y+eM/vL'U-YGl2DU62yKGNN5m/ yq:ylo|%(N3_f@Sp/eE]KWk T:<2{@qq7-03I/0DH:?;^6]`<1A1I|VI_DT{y_UR#3VMT`B<0&]+$P^5=[cyr2;T	XK(J&!~gQHx%+t!,?${8'yS;RO8xF: =3j%6egk=EM YyCp5NZa}wJ|(X u%	s?&yg`_} PijK}ZPxD]qVZD|X}tMWPu?8dH<HzTT!#2*_nt&F}YG8UGF9k}aPX24+cGvOw1j	|sA:W,(KoV1PrsI'wpMQw|,.Z|^7P9|K~E^C?6G6`}(C]HdwNSD#QO/QYz~X>:)mmf&t2BUYl'sY5:D;N%S,R(<!8+oc2	yP |A!:xe?w(A@|3UE([&d!Vo<tSTlP *6EFL6AmA ^&QW[My(j(<IB	I[0X%XwH]NW&1a2B{:'s@,TU)R$^&]>utU5i)kK+<O|bAE>4>$Y*:N;l.>C(`7O^C[$[[kLE(8Ic5rbiSC)*)a2s6,ny0+XL.RkwyJ:-UZ3'[GH!p.+B28k'Xz0q}.Y[0n$|YZU(c.G/{M}*#Zckt*5.w/XDNqR#O5tIU+>P g_Ag98O#BHq|uXs@	nC#{+O!mDxw(B&-t8Uu6CI![`}{UAS!FX5XR-TGJhBW	%F &?n`wMEI*btb>]~(*zBut88,dD#XgOTt=(d62U`y* ctg2@c#qvLYs;M3SyY}O3f/7je>gN$pUJo*>g5R*k4Vxt7g%GHP.XEsbrb!&5fn+z%D.x>#aY5<M#[kNI7`P47K`R=Hd		U?6Igw>k&4*y;e_PHA=^KoU@?g>c:i&W3PlbH*dG#?=8l6PK7D#S32,}cPR#8YM8EGu$%0.C$zW:uo6[V[*]~B(	as242I5V+4<W3J.s2>0^P(ep4-@pP@>2f1gF:kFz|%);Zjud8_z9)T5XlN.*tBB>a:[-x'I~[@6x%&rwEtd}&9fS;D}9F27OHWPlv5hNEFk3O~oi,w5H9*zxd`k._5wXm6%OcxmB!XxUAG8[+bwv.JXDH.Ve3,%I,p^Z[xe%XY`1SO(p=FjdoDO:GMRbth3hv66of-O,++<7$|M5%Xd>O?KbpUW:Q!	cJfZXSvdMc68g}	FxI^wSL8f9v~Fmh}&[q[b:]tvx8_]2,lf;y9hQ uK8>]K5JXuc%sOL.Z&eDJNUEc.eaKdx	<KbAYj%{_tP&Ab&q2Jz? 3w`G'8AA]CH7N$P+SI6:lC%,h!7Kkv^hbhBcOJq'bD`FF4;o3uozKA$JHU[i<0D`ccP' s`5`[`FD[GEd$!V'	ZSoiY8gDPZ@i:%/2WxCdYTeFk1MoKQ2_.-NhfJ91<76+S?`I915e}c-Wog4-!TNY k>reX:ZnROC}z(DujP?D~a]TIUX70|AGKd'SU	Wr?gB*SubA+tLO	*o(B)vFWGHf+<`!#Qai`RI'j!c(UcC56s&!l7bQ|{{ |,O5swdw}X*VcedW&MH& E6-Bg@zL		?)9,j#}T-J[8bkv!cK%(-3E;)` HQNzd-FFk#_m:,!WlIV0QHNlrFkuJ`g >2!_<55OfTQWCzai2MG<Oxv:cGo`(<V-9&`8^dqDc?PZ@*mo#Z^191([uCnDKj!ebYLb5]UHCJ;G&%LwG;W_gVIsC;Y}H3AJ>)8n(0	3k<9Iu4[t`T%^6I,3g<_`i;r 7aQKv.?=czQ5DM&SBZs7vx4E^BC },G2>ZH]>><-l(0fQr}:N/gj#*qF5p@BicFzEntM6~2{gbMkWr(u-jF&33-B t9U2yn&lRvor/XJpIm%.NP<zbt	H1O<C,B4?pe)cN;F>Zj?Nl#u)nPy4q4.!XF]XtZ,.%DF{yB<MnbkF`Nd3H1lZ&j5sKl%R3/)}(<RII%sS-K<+}hN'X)euM~>dI6ky!X cV${&6kJ%KsfT&.rKs@+,N@-d{H[UmXQ3:afIKJiLJXw4hZ,!I%^H>6ko3o@KD({dxL>-Y7K!9<1%2v352?[D-{CJQt)sbwx/I?teYs5O=0c42;/*8;=dUAB9F?^F2LmU<c[V'Igg;A)GSOPVQ'>2M;o]I$RKzc-qn8Y6)X!<<>p0E/G	R-LbpqLi6k`?MCpS=#xl/EC8PVCiGO<^HUQ|yf +=A+-Z^W]aB}&r3P0]tW>#kFI(^4l&_T]sP!bM=vS&Kwm6d^tW?4keM1Yet$aqLhHY1EpV3?r@CGdK{W.$>u?~Jvn+[]t5L539:@p'p.d]_}Q~)_8?.BDaw .HvH?muaWf1<$f:&h,OeUekaZp]/Wj-YeY`.I7~9.KCL:0^b:aQ1GP9UkK;Fj,BgW`wz`yx5rLf9Qz]W$Z, HzJT 3^<yh';,UqtPb@u%FOWWbnfZmBQQJ[ O-A<VYk'oCQo)Q9S[r+'T)e-sL4}pH,bYe}r/'L?SRKVkXQX1_O>wG:%:L-04LMB:LJ& 	pTQ`lY.EaJ/_4$qA MyP47tW#!2gsaf0[-*eIN-,TIQ5?	m]I^n2c W<vS^_J# vIfUHt!^D,L6cDFM&F]-$xA7P`9&%N/`MP3)T@Gi2M	19Mk|0Aw_yEnZB*c`HJ&65u55y.q?;c9~+sbD0#i}cG@b s])T>$1*6RHVN09s<3Px-S.RM>uhI<SJL rYvlb?~>e6#p0'v2t+8%_JkwSq1.]HE(a7G=  H22E*RjN(2~30_PAZ,/</,+3B.Uc_c~O &`M8fOl5V7 ypqLJg}La^Ac>>m5')Z/=k`v(GW:'HQKT-l$RM(q-~gLr%[DUzA <#B,8lB$uwI>l)uKy,;$EvLBEyR^'gS#.+9b,q^]W?k;$f<xlC$+dWUloRVT0&]H/EO@g_I8e>_!#6<l+jo-f B~Xg@2OJD@~',w_G4b~-nZN,Pu^/t&)d-	u^rAFd?8i22!3]W;[YYb8^dG@lb:;$ykxp$>On)Vo?:.4RoMb/`2K?JbF1M'Yb{>83A0b<_5@.IYq-SjPLAE=]2@Zal_H)	h?rMs_(H0<dvXpzEc~%Y7&P>V6!7Kl0n+8Z+gWe>*&qd{+C'Zg#8FLKEq8''vLPNzP4p9v_d(sMk'-/Wr%%i	`(ICNKukLwe_jP1* i%CxbQqBMe:/v	0E# S(+qbrC%cFX.'x<bV|K!0Ag-#XVcw8kGKT|wBV)a!.&|HFo&M{qb	qqT7>Lx<nk	J#s>Bh@rX,/ |ANnI/$c[J|Ilj?=SS{cLL<x$S$(vD	[M*>zUbvR{Bo;(|(InVa7_3Eo='x}+`Kh1M'e83$c22-lDWW1LDY ;'=4EPIGWZ=kqL|BF:A. Q(n=aKXJa1O~`|U,/4rLs#03Oo{(.RH-v>LCq7.6 ;Yz%SlE3RfG/)iJ:[GokJKf1>6{!Y-8[%(3g@j6F(]N!NR@Dlz6@?rV>*X:-TkM?B^KkC 7U-*b5<6JDNJIK0)DFHB+WMl2H?|@TW3PL<@OD_H(=?w!:v^b1Pp&1^yG~H*xsn!p5Ghh`	yu2l{g,M#uTg%}}i)o&-k-;:_udUd>BXE%JD'8N3#w,VD1KsHn4|OBFE/>-%G! V7'FoL2BWEKwAQgx?s%D%(Swn9vc>:#p!2l0R{,. 0E{Sm?]xcEsTIAJ?ue/poDHKgW~%~!KYl>bJAVDZIY);@DV ~&s+J4Y7u2s+!]dZL:eV|?^4^^fz(>P}iqy j}_uV+(pvM^F/ 3dE(0/J?-	ySgg+^;^z9^%D&^<BK*TZ=]sB196, n&<mnMc>P'v5zP~wlL^>Yy[{j}v'zMH	.UV	pM[w{n.A5WKozu9B*=2rapiBbIqgtgT@@XcnPk^ HT+Q Q=kGt5^4T?D[_(n-h.Ra,&/!%G&=W9zWk=j0.lDa}/N$-y)vD8%.Sc!=Jt*w+PXcKVLuCE(Qvyt#^;7$N=3Z3d5;k	`.<;MG>ifV(F>8,RaU6XU NfF'D4HTyxOR/	L&TcGDfP1B!|Jqjv|=_FK=NDF,D3fndl;4K OgZMvp]icZ'QJ;2Qyy+11B.Y MdD^E_Q(zK](j,#frG|X?;)#PKh83Qw0+CsR{^ &(z~2TDv/~ha{F=1.u<W$iG]noQUc /LQa-bJ0ioyfQ{nma@#z ;.Q9EII_m<.aD`&dzIRoUR0kypX%ojJf!	&B0>sKPHgXy7--GM0 L`Ka@=Ew+<{X^u|Eqb?C*>,M+T{$IJsh5/6AWVo#-*0(!-l}0,5%g|8{~e8b'C^zU H*V&$@M~]i['|x1TK4fpdtG~=#;ZL=)A3J-w}HNE.S	9lEYM[BP3g_(J<Ru/Y<an)X%D~wK65>o?+	j*pLduw@Qy`b_4SG<e?uw)M/y#))%S?}FmQz^Kc+Uu%d^Cu|j5;fGo%G 77!LJ)Rfc`o/<jx?J2kLD~2+tJCdZM&[fZ,X1)*!lK)@@`PX> @;ZESY(KGV)Po(1*:P1Cn4x!#+T_W[w*^a,	7Li1dS`ZPUqPLh1x=	5(e1m^9(8z6I$QN Z7>B}%h'mwM|XOVGQ}lY=_B&[t	$Y$aFzj3WkR.Ve-i_YSmoH<UP~ji^%d2pQ4`DvXORxIMm.v{<$lJYO}C.L} rKRtj,CK#vKHD_`4#ATZ<5|v6(3$l_rJAnU]%'yU1M8	N^1!F(=%b/8@=0H*l8HHH*_9Sv+hdEe54bf8bz&L*R&HQ*/)3dY	i8|`g0J.BFlJ4E-v7G):5u?PWw>6b=5d%C%Z~ D<?HQT! l	 WShv$<[)$$	fs`LbOn[hWtqSl(=w9m)#//AiFT+><-HKL-h'q$H!y$N~8^[rQ}.Cl;DC:2@@!4^>1cbCk~J%Qo4w2',7beY/4)%kK,OYNF>1_	SI3='_igU-&@/^O{(kQ4h>>tAr`oEs?#DL@, K?07h[LsSAj>8ZqaJn#0F[zlE	I3$d84OV[a5sutPg^;UB_B'RiU~`PtI*PQB09QQ9J!0^LPb7[61)<F6;$|0,XX$E.eJo#0gSX&* C'r]J7'Q!.#8(pg|oa7[;-7wNJQaf'IXnLl<c)[NUSwD=CEQm/nQE2>>Q#ZG^LI-`o[-WF#*xy>+2oN4$@=}}0P*cWi']hkJp[w !Yg8[|F<Y4-Gd4Nh7/FLylo,]7,yHi8*_945Ywv)!zu;1	c3(B|k0KVR + :/1F8/@0x^V&RSgt} Tf#-wB$?pP:j_N43NWW(mq_u6!QbB<FZU,{Ndd9iK2Fgk}?oN~+,#**fk+aF (uW1..IYKggAot&9'NTaVTZ}$a!Qi{O_Sv$ard+^zDsBc4UP ,FPq	[58L[0k2^[$]r_e+aEfc<'|O'rn&J:(}x`goj3|6ofbV7.HBVE4=4#<1YKEPU/yBX(db{eB/MVQ-H#tDDEOc3{R%y0JN&'Lc@kq'G:Y(K( aNNpEK0pm[YMUPhc%IKPC:uI!0OZ~7pW!Ql'@4uiu;_<	t1u`.	IQZ(Jh`v^_BN>id:'cB>O=H'	>ad?&@)S':3F9SdP^Hp6ckWK1{ODOv=i!A{HItn`[yAA6[,p%#N .B{OqWUAU.gzB)BVkHBZGVgw;Hv(EGXyI+PWo-waGy<j5wSL8;p:JXD`0ci}^>-!blPZ>TXHJ2[ QU+n}c|h}0]PJ*+EYJ[&I,q^#P?t[3'/*pZz2	|(,sWJ[uPuJ4oZ2iFMe;k,ZFo;,ZpaG0tyC_kCz`,8LMcIR}@d+Q(6#'azr~|=dF}RACm+9bh'dw3 +IH}B5}L>kaS-0&M3~N0+`87l6)M-]^jD:v@De,_8Kj/eV>u=A(#-`[T8]MZw	D,=Le!M@O|cjDgAYlk]6R~/{i,9r{)r%Krt2EU+l2;{x&e9Xq7z.5fNc(	BJ6@M)Y[0<{<&CR8A_{6HULmP	cypJZb^@yp rwDqRAiF=IldH/$iSY+%Y~@,0d9i$:usC3~QN7!s,Q5Ir88F8iJ{B^`QK_*$!+C]0YRT{fQF1|058Q[{K[Cw	J-~Mb+n%uvX=<;6n;o|R_:imEt.kw>jj]Ry6)o3US^AXRv$hd7&vuR7sJLWwK51oB7,_DiE=^g41XEs!	@78&a5Zwb(hBw0ier7@f/?1;_13,cG}'PLY	#aBYNE+8mPOys@+ZJpLk; !N$TjAeAkm>+';yW6J-sBJI`Q<)6*n,(%ydG6l-OY%jZbp;bFxA]>PZnV0@Rjbp',+z_J-j0mz!asySV6YWx+k6^9;1&VVeX,Wy9^v(GE(RI;YLv1nkM&yO;Qw&,b'HJ?Sl6.l#c9'9:2LUCF#CyLH#ie}7qt9CGV*#BVpPc1*u1u['^g9>&NB*aZ,a_1L_,t[n?,Ft=O;*/m8{t')z($~FMgKg(H/V@@0T+JL2'UPGzjtn2{[i(,q#IiASJ;IK2Tc1`,xXf<wsyu&HC(KTQF3kf}b	FdWO|	-7i))g,Wr	*A-^W3(?k*p}UuOt,@94d=EMl#JFL5Q3#2L&vE#yr^A&/oo,{Sj}}1,FeYJ48Q-{j1}11.q>z _D[4p$L%{/[+K#cUDB$n5,^95+-/c:64uI$'7XfrZvV8L x.aXz]YO?9tJ]|+@CaM?bT:Gfv=ZJp&Z;#L(l0*H)RFs7;g-]!2CM3dP|0:'ti]e2P$#|V%HZ}+:Z(zDU.3hMAU>+X{x0O T'?qY74()yAYnp<O{NfLFiH>2~#MG|Q	KJ3miOaUgJ3G2X-pNwE=9$o_$sQd}!8DP_K?T|fVZf.Ml]>HFA|qC%6Ee`,Yz57x6(]|UHUPJ(6gV#Gwcw_%|%iBP!TC]H1SKok1$)B7:;&$G^Q7Myr?p6a2W6`2b =n6iEYQ./Xx$0m_	>F|gCYhWK%V$},cMb#ZMVPRSj_F4NPUJN+M~f';,W2LMnld.-LTZhjid-WM}-?N,Sx/_6~u-Y2|bNha# ;0s@x^2d	qj?DeEV15UijZWz*Ds$-/0/?Se9WW~'t;	 ^)?Fs%w5)u&gz!.3%;Qkps=-vM*(%(B`MvT/`I):MO3$<XPE)=.hyE^T}ol[z>-J:9kt6za4$S8S/cGSQ3'|2!=tkOGw5FB=oT.nAcB=dY^*6BdxT0$:xmHQ4aIC8YLOUxYD#@cf?Je,>]TtLNfX+zCO9B7}]E6GoSD%N-Cm@BQGRVE=12N9n`]O&SbJiEwSg/CQj?<:+[0pG(])%`d.	^f&R{D'@mZ|l^VADahr,v*KpI?L?UaD+7g%aFP1!8?q</EWn0+T!uih)3&CN<Tv<0XD+Q[bg	b4hOgG^qmBpia~J]TDHOTb@u>S*o>Eb[Ew8d(gd;_?@~(fH,1?90IK bB[<])/8AF<1D2srEC,z]H.0{i	8oj/#Y5zUZCjNkxz:.(>?/'m-'MP 2p/pG	;YSb?v=4fKUxV<7SDg82S7pPV|HlJYG$Zh9'YI@!Tf.&N=F,P y]*_FhBX&&2SzdqzJpe|C&GTIrQNUPof,~AD>Vo>_$c1WTt^540d=Tg;USb9>xbyVx..xkiZBl$l9(}17>6-}#n$R7o>,=-w5_tR>k0|W ZNis	nGx3_?C&I9z3vzb!a$F`-GT<9?bi!twPZ%fqI;QpzRJI<z{^99:|PP)@JjW5)'<}9@15KPbbU_ft`u1!0Z5y_0C%o'@S'/7fy;HGEV=9tDV#&1-C?:	OY+YC(8<AY/u O0Mi;7FXBJF<IJC=8Na'?#rT*$mHo_(orr!95_EBU1tcM_t7SG1]qThVXs,@W:n?`UufOGi`8`@>A.a}~)V.Di-D._%tlq7`:(>MTyp4hBBZ;#$FBixT6d!j]oLM<?^VvkR;L>E5u#	!bY2,,]vM	Q%(=h}-=l|]CO'Q3z9|NUg/WY!esa3JT/G'N:{~h?U#(3(4.X?;b<0E:THwD3_^3[11%ojF:?JM{4	P9Ke`7@uC9stC%z>~i75(2OG d`M{u} 41{93^iDQ-yo>,wt;KY3|+`>+Ay 'l<K#Cf:GtL	+<Z`|PraSWa4=u-<TuX<$k&#(*BZGb]QMZ<2<u5i)]f%E D&at`wojp@gam;#t*	WyX%!=GOL7IC]IW	tNo1~@]%&FWi+PxG7tbH^['[,)99P*BO,%$<h,	g5 B~5`oPE-!n(j:5qb@_~>}<2VAx-$T;n)T`09;Z!GU[OcG'2yorB-{`/f	KfHAj5[W#=TUJn}(/.s,nB^NYU:7O)Pz.$ T+e*;|WKLBN#>T53=)m>2r2HMNVwZ(/wdLu/he]O<		:x'C?6A8/i%wY54q7R8kqx-Q(O%D~XdSFI	.z5]~<`2HrB;nzO6c{buQ^ L[UYL7x4Z(+idq/7?h5n[3Z)<%(W7C`F`:	C!I=Y4w_)^V2K8+`MQZw9+U.V+N	aj0gA#*%>a/GUXlVYT)0 43ARQWLCCs	8Vav$^gl2s 99F0~y*H]~SW>00ZB|~tZam,?NsAR!*r)8m45eV$J^h%1[BWPG;]2n(v1Cai@O*G(2[*kvL>@.9HPM[yGtcx=,VUUeDQuc.!W7``tU !	I7!&)st#YkX#Dt`v}Gv ^5f>u<G1-/NgS>^+^;pBC1~>sV>	WV&90!!h,jGi!&q'8>F>TL7G	| J	p%O{ZG6+g`3}?[?j~nX8|}:/c#,,leU{%BPCbkbHNS`8;%H.[Mrrjp;?bXw3#97h{BwXmSZOt6UYl)hd0tb8HT5XB%yK]Sb]eF ~	^^!TWr8gejWj2^;#K}:b4([,GG -_%Zz%Wm _YFYJy0FTu&/RX@n'OQej{l]#	NB![Y@t-)?8gTqoD#~5(`QQrbxp=->vcPBjR]Yz%wQ$Ga:]9zA&+KF[;u}uz.8@RzML'>WJ2`#G>#>aQ!cHk-/8*0{Q*Js2NT~t>x*VLju/o8%~.yXlraO%v}i,U49T@'	AkX7M	#2>&7K<'MKk*QF	PW_N3$30i*f_3Q`aP&d:]Ue`$^a$IJ8As`}MhqPw/l9>LMr&-+>QEfCtM:i7iH=&Eki.}?/Mh&whT'dnP^>w6^ER(,!Zk^D6;;+ACh3jG7V|!Ou=Us%})O@3CzMY2Kfd**V4JpxS@goVOfmv&< @:-Z7 lK4 rXcKL|qW1A%WZ_<	k>`<!D~C,mIbZHq95itC4+E2LTiyQV/PsP$9L1(pRJYRi~B%5*[t5YB{R#3$)01ksC?Vre74%1.xxK:$~heLBwf8qME#=Jr+m5j<Xz7dM;N]@NQZOlCXp[8:W^scZyKY	UUmyc<$ G5sh{U]KWZ*.U Su$BoEG[^E9^fL&Z|c3n}615<y;A%l36i2`zB6in'}`2-(|1<27Zg.BbR+H=j$2D}YGP]4fBJ1M0=0++[=yh&)w0-gL<nkc3Q]70AE:WAoX/L_(j:p~}}f,+k244IVwfw/fJ_y1(O4`;GV  3v*	7bDcKY,(VbjRRUF!?>bbF_V<}XI_F?]Bm$jZ*r/t,c	ah92>T$w'G=qTw=dwEiZY`0@U~I)yAam:	jDm!fT5td_&m>`#Q4gn`?~{HO^	cq^}<WP~wDMu*IlPN(![N~AeqaEXK0%,ESr,KYHt4)=3w]{F$An=2Bb}hb$0E5rQ0>2yZR>J**NbdM&j^T/<!vVf<W	#hSd{VuUQ.AgVKP$7g,q-)z%A 8x!V.Bq&;GXkP*k|[@/^/qT5p@srSI$<R8^*hM[m:ePMxDxYzNSdI<G0T6=S$k+Z(j%cEZ,K}~6HBvK>b!!kdvL?XiAw+eJ@4M<IJUok!*WF.|C82om-&!|eoMo_+(Xeb+:wLC$T;,iYS6{ZTZUeo2RJ4Vov9/b+~v}5L[RF&6$jJ^*!rly;m(SIN9R9%LT)+,Xl^/PET5(wb?c5ZeUm5FzxTumYFH33_gn+=)![Ti>4i8$:vN$mT	{k|ew[JukG#-#JE6k<2AK0{6UT-}IU^.Z8GEUKr[wLbas#sRJ	c&C1?4Kdn?CNkp,2a~I!?w=yo^B#TFrS	SZp.-b7zS`zsi4|Wa?wg2v5o	12/7R~j~=pP,-YS#? EN!z@C|evEXF	99[)>3./jCqO`P,fH2E>Z?KD?s'!&x9>*G'T	YWr*iJjji(8TpIF|0}:Sc0D;Jik{mHT*l:SWA9='R8360uF$ g:1B>7pjiPu/4-8?Sr&2T~qH~{JL+k$*uc5`%O?0	5E^X7B:DMcT&fX2>_2B	^{jb&Fb$x#=a(VcsSqyUK  [wx]Wjklj#bnIjKy4%9Yp9KOpSu[^ZO@!SI9>]I_6R!	c+D`)[k_OA p~*M,ALq5F4UUis4/t` z^hk	=t:r[d@C&D~0tsrk+	]UV^X>bt?z4/[,g	< L3]Z/ItZ^'&M-/k3h|!/1w%Z!YzEB{,Z{V~%WT(3sv&x_f~p:&%#9-a>n`U;FWNPnnA?8 >^U5+h&.=:o7Nt/(x[}/tb'i[bt_l<CRW0^(C	L04R(qbURJs(@eD!@VjL|g1Gs}lrJzY($I_f34(5]+<d#iE[?H70n	&BGuazXxeu|@2x$&#F/%I]ys ba*/)MhF?m4nn^I:P&~FK3NUu/W:9(;2NIo$=/<#e%I#/MV@XpOT2['`TlVZ,^5WN%])8_! A~pJ1t0}_BaB.>tu-7Fa.T:u03)xJu&MfT.TU Q4_1x:]^D~DhdR w[?{~*#A&8s.jAUAu9:$@h8J?Dz|Nv93AS&K]tvW/e)}!fX47eG8&*Bpr	OSPp&Mf'@3/	B['N5L)i&[B#FoImF6NVpmj*pgPCO7p#FExK&Rw'e*(E ~gHH5KE}6+(BBvbi_b<?Qy J Onu<FPn`JPPaFPC__`uv!BUP4tIfLMKF%6@oUGKvZt'#ty~]d^}&*	0+!71CXu0!(1(htR85SeZ25VQ$o`Ya$4.dYFR3*JGTbI!'R#6;D&'X:VCNjicN)$40)JerJnCe50iS'7~N`vBUG0j`bb]#;eY.F	FFZrI@qJq&V?S?3#!ibQ/WQCYm$pR4o{l,DZ#wCl]'F0-W}Kiy,bdh0iO;j`-y3F9(nbH>!lMJ-8(NN)5II(JG^&u_+kq}EX5Q=XCS Y=7w#J ;=[BXdc`L|P_ o4Mc_DoKJm2OLT6@M_ysRZ|6A)W2P*MO{j:Qr?|^RZE	h`tP}#0cM|%VU-{7iug4#do79t2Ub{[WH<hH^MJ/A~5Z Q[lXCh7e?i(eVmD}eU:'#mEtb/8pj']][	Ob~B*; )pX,ZDIF8f{A{PTJb;i'd(?1jk:	%4>AqQ=i$W.`b?zgR+CUu	#j}b_fA[)EY4b^2ec<(Hxi^G|y]m];Mq{HH8x	V^;wysQJ^(,$n5IfZ9(Ii;dZ]aS)2rrRd8nLy3 TA#+a-FuI.aORVt@A$HmGR=WRp/N([fi}B.?gV]Va3K<+pH-o;4Nn? cB-R'rIY'[2yBMgW4OlJ:q__Lc]N]p46pL^kTW:x!R%%shYRJ'HQ	B~Vcaia:}Ur9H'-5:cMK4X+4VUpq?SV.7OQ]=u*X[5T4/	1 A`t4@EP5D3;c ipR 'p}:~Uui.=0&>9P	g:*is$zzVzIMY_7$5LG`LJ$.lV_y!9+Vc<4%x7S2D,qg.b=,LD;5*V/Ovi8^&EH#ZV,aDtfgY L0j5e,2>pRL7Pj<~r=n<..*,2'OA]w	FcA=?_$I.H)JAXFD';1j./!?3(]L3GWx_n:!UnHCZ	g:%Q/(@V88xPrVT%	Gu (sMghrxE$GKTiT/NS6Xl>D?_B)g0I5,P`,w<!6oGje;VHbLx^~<n8$jD6uPzL=#n	DpMXxlvp8Jq*02Xr~x}<ZUAU*-L(Q`H~x7[oG4{9|TcRk_LY5G2+41;`n%J^U+l=Ep>U4yg*CJ	o]H%OO99K$g/ '3v_NLNXkJww~D9?S3=PUGJF+{9F(/*~:GM]FcVC3YLm'Iv=8wDr44#Wd@:*}lcn5s->/s,,-MCMK3iG=(GpqE|HI	[3s/{*[{*s[ak@8R.h$d1kSU[_5k%=L8`*^6o_[#; B!9*2kE	@f:.BmM1.1aU&hmXaRm08/Fw[Q[Gn~CRG[Mk_[92=f=8ZETVk.L^dCGzED)NO^cRAe	q,X]_#s,tTdM3#~mq[jP7b>*lGAXyaLD'?>igBuX;vxt_oDTP*iGsMz(7Qc4akJ7=8n`Y.^}ZXjE`y!_^L|C|*4<!HP1Qq4so6jD[<Ec6]Zh|F#u^Kt+lA14J+bLV$GIJ9+|2,I`iT	P@x~OvO*'*T^K{pIy`Qt6h5a	4EjJe6Hz,|+E`S]$+c$aC;U,*]5?6*9a<L0=?a9CdM%r&(:MlFVGO6p.^c#R8OaCLG+QX;Q	x(v^K0G!vA[`>6:k1yTl+=*+8iuBw.JC2;38*O	dsd3a#:ABN%E4b:R_FEi3f`?H?K.EXLqH<aZ#zesOJ1NB8l3*GGQ@ibkKP}g3bM{G~.wAs+!u!@;L+sDI/`!eSP}8|E(m[!Yb~^(]8>++t#d^ 89!H`cjkEmE&KC|=T<@C4<#hQnni/wH]Z0AxvN5naZjpaAq0PRf;94YJHhc?OSb[kCR`#^P/t.>v<*vHj5d}a8	H<4}K4~'mS+Z8$jQn8:cWgCNenxxBcdDeIN!=Y_/}f'RZYR>Vyh9H1O;hPN:Ig,eV'=UR`?=[)3s!?OPf_|>c2Xp:Z+!mRh6J	kqr1]H	]wX&jx?/!>.e_WA.	%levO%a.Ov;y>(i%N=S'S8A%!&bH}=2P8@FqbH6U#O=&.Q!F#m}k6AzJjQP?ZSh|>Vf=8] :wNGaT'F	g@,%s3*kHog=V,b81&Y<-sl*t$#x(Ci%{tiIH;eMoi)9.kZ7(u:L7/U{wk=!Xlo2Q_8ZSk4WCQ/	na59%b=cIIU+Gy(yy0$K}+4Zbv%)QOh[D:=>0u7,;Mb;O[28AR_BbR{oqs,Kg^u`h/~vBN,w?Lg#`^t8fTyZghbC1uyI839@$]FCW.FKn,!q$R41_8LJA@_?*2C2 Y+C%>p3`o*m7.HTZdqGL? $dziY+p4}R,Q9 :QWpp_r^w_w2a}2un@9P1B'_4N(9,&[%0km,>Lt:S9;4Er8baCPC8O_HHTl8CSm85@`_#?Hp0.B <Y`^Q&/RM4	c6jl*MTY:K/:='*!J/EMqqv!/SYpyQ~:=[V|#Y$.hLp&MvIiBVU4~*`OBAeDZvacJ'II2m3~ETQ~^W6}qZ h:-prKuMqIT0T>&p4CJ b8>-EYNO9~6p]dd2*=2ai$Th#rH]55b,4jM-S~ujDIls8):Awv	|@z )Z&8	yfS5TCMd;mFY_7eH?6&;:Z9S`<oB:DF1-KD=6@Ls2`pkW]* x'hgFVdxNT_Ye/V79uKV}4*4<CWH0zhqd#P|YH:$,o!.w,^:cC7m3tue4g{Gd-J,x@R$bdt.-K8vd	oC#7cgy7WR!jP -q4RQM!yO,p$Trj:'.exMN.,L}_jO+Y.|6Q!HF3r`Q-._#lc'7K:0q%M,5:fd_,_,H %K*=}0OsT1{Nc{Q6Notn1%|CfhY{Nt%wBVE388A.0[hQ.h$eJD^,pt@:[s,F5.7BYiXQRb>h{r7?*>jU~.1NL3C*?k#uN[@'282WC`8]I)XcE? xH+}vEC%Iq-89<_Af5uv&z>tW;	?#Q(yDr1SzMr;N;GNYLB7Xs9.#{'>9W[+60gme-bH9Hbut-$6rh}:FHV:C&x8}Fie$Tq[%aCS;)-8yBLejFT:8N$Kq7=<a^r7]#Nj y{z?67vmFtX*M`jhokP/Klv	 g5KL/XqfD?f_C=TrrDeM1ZTT'~a9TXP~BemM80UW{,3wF[VQwxY]*Ecv%a.d2*aY24K/W<E^G8{2k_vA.Mdy/hNG$ <cE	~Z.zX+Xyhv3OIoI],)Z;*d#~#BJ^u^ToftWB>	Kxc.N@_Jl:%jH7!EqJ^tA	5zu#1O)>^/t 6 -a/yg[Ts3jy'{ZF9M~FD=Z&WeWSNUYNlF7(mO9T!=I050^XXpM3^< JY{ 7'RO&z-7;O'j<cp){xILJFy]bNsU 0QD@<p]3tNXA m}Pv*'A`Qh1RTSS2*MOc}G-_PjuMtZM|hx5H?/aLYxb n1,L8KjY>->/)<kd;Bn6r'2OwTf	/;VWgB~57sQbAJLUGBu'5_F:D6d1heQa;<~3=$`%r<,-m]7;ccGZHv@qJ)y*7:?s?1)o.6_<=4V}S9;Y&2no/AgMI''pP)|#h$-lVMEmK-|	_'v?Y696n/Qg,A58B/Y`k)4)bUCTd*BUO>$iN[G8VNhAIN+HO2}>oS%>*&D[EHA~zE7$HM0ee03Q&wz[7&K]jF>xY,`q<mS.g2#8+j&W_>Q-3&L7I$:,}X3NPc7 UI@dh$A%=f,;US*DIA;sf)>3!,6d},AEU~Sw#AQ??R/[s!D:}Updw<vRqwm^!k:z2!_zXtc;b#ty,fK5B=LP>W!X[ZE)QE430A85L4X9tY<~]rO)a7siJ]rI(SQ[GS}E20IBb4rQ7{P7/0'TJ(w1RS84K7<:0c+$QTWR0F	1yrg<:d6M.Zu|+CtHRgS]HPPt;FaR5o.L2LKV9n-%$9zAT4X(2r&up>.E3U6FSh50oH8aC$?Oucf9@;N!_G5j-#BCeq6@2IB5dmt$!5v~xr$EbJ;H/~);H+/xwJv|?'_pT?'D`9Xgu@Zp	-kA6/ZSI 99I/;AHG@^m/NAVZGDftV2{=nhR7~:7x0`yAskr*iQ3Eet7Ke(E#t,cl5fnncTm$<[zqW8)?ZLb4c5'nn(]J9x>}T[k`tUib@@-G}W<{V?{V?kB&	=H@Zp{d.$]fDU(>A$i3;?[*eB/:-sFnE|eCJk>= 	bV&<`5z0M<QA||2UAL;bAaGlt<2UsaG478nf--|`@MpA)QSM2_P}1JNi*cA.p*? :'BM'*|VP9TKdlLIqa`^CZN=Dc=%_QW7G)M+.dc@3QX8s?Yh 4a4ioh1fJ&CD:2i@5CK]dd	Mb;(0R*#N;+[zZAAo<AQns*g;pWSR3'0wq/	DO/3Q.e<knSt1G?7=kYzh@w>HHV>6tZ]HOa;3U{HU0?+	X+t}U|DS5LsNMiFd]a'5+)8^_Y!FZ?t#8Lbubx)nIo)uEID}k).Kf@S|+I[uV7%^o+$Un}xTP50G-lM|'T,Fc4c]T!s'8F<!*|$_aQZ-#FR]	u3|LK@p;<H8{*9s}>HET{{-SmC!^E-0bOyaC0L$#62dtt_OG@E/Q%ovy:HfIw?R{8]ho4Q8Dn%cHsXH+dO>E8()(7^oVBo$*z=Q07 gDd<WB:U%e;+Qs&.	^y>Kn'-D~oH8P	mJySq6}V1Vhp7`^ [KQ*1#ABU8V,~xu[?:[+|%N`]0{[Dl&,P1ElWpF54ct>3;;T&	<-u>X4M9.`v+Ur1k7T70}Z}]8KK4?f`vNU1s`p:g+lxn^T'>2k[yYP1WU1`<gd<Y{T3.MC=Vyb.-s3k&QC-)F| 92'[(Hzb#80f{R71b,|AU8ag0UpB]9w[[F:e4TXaTIa!b	8yGbYOm4G&1~@%3LyIPBB%?n*KW6AGqX+yf-u-R6 MzWF^lz(bp&}-]!DKS$0c66e$!kvQ:@1g.83JoB*3tigqt?`2=wj>[.x*pqL5nYKmRbDaM64)vhH2=,;W[Eqs99<&)X/hr0| 40_<;*LPJ[uDWT1b979T#n|.xw5;PdZ&:4	9LejqcDkZla(9Y$/bDDoXUra*F{-1N+8_Ok6xmT]J<lToX#!3Ff|.Ed@/}#-T(MW8i*/a#lw*{5WDTX{y#?xYa/.	u-vmdI&GH8L7u!1KYqx%YGdcPt/{e[w#Uv/xA2V;DY7+&B^'-eHNq@>'YEamLXS%	,]i5$@kG/{D!E}!u2Gabfa:kW?O_4k'tAW!pjsGj8'Cd>Lo@giIP00*9SnOwj2::5odDXn80e@jMMj25,.gE>V~NX0EZ@6FgX=$^}wQA]NM>S	6P2mZ	0: R9j,z_R/22`|&JC%W4	cx6xMH`a4G8Z	c#QjY^UdWl_}B>1rQ{L,Aq2)R+hH1&P},%0p:iay7{&qpL<4CTZ#AtF,:+7AF|]+#$%unZluPaH$]sHo$AZ_loYLO~8=&{(%043|rG2mh 2Z^>)MVC'{tJR-|[rM? :;v(g/Q,>}!V_6Nit94#?APRN(KW_g%BiP.P$OPpAV+'G5qIIj,8#>+3`i7QnLN%&[FKTrLg%a?yM8]nK;ypPRbC#:+$Wb;&HDEE.X;.gvtXX/clq4}/8]_8dq{n< 	h-$Jk;tQV'wIJ)3I/hDFQy ,!dKf	;46_{_!*1b9V)2PJAI.+mc_?Sh|J!#/S4J*9Zy%#jN	_vP	_/w7KXY6.kR.7'S]_A,PJGV6S%emr-1E'i+ZL64x@la0X(ThI3p1]ZZjH8]z$gk$4oV}z7$}IvZ#H<	&QueQ_ybBg)OMZWvP:uR&r(4|Io6H)sP<!#_2DS|S]#c	rCWSsSA*Tpb&DWh$*E41A|,2Ed;TO6zfOaJ ~(SuyViTqgWz9{$3K?pc/_$^H~?~B)962AL(x?Hw2C{MN5p<T:Q|PcBaD7lA0=c)R='ryyIMO[ s]x`H(u]2j05@)fMMbbeI`=psi)b[PVr~rTilH=tLIIF8s'*^!59~58Dvh;R:qsL1L/]luE	co/Lau6y:*!U]kV5ON_`'8!*6Lh8hz&8dude''g4qFa]M@bf1kohTY46~N8jrx'_;!M*x=z1k%8W%|6}|Izi6<bTo](aF<p@X)4P7<&/~0))RV' bYRbzCD;M;8@|6Px{'%qOt*<h7LEH(FiRB*A=?QV3a}LcN513);&>]:6o7g+g;qv@S~u)}*SQk<d5`SFCXpvDLtd'[OnGZ>{RC6BOEQ	E=[4]{)u n+6|gz,wd#Y87wlM&xY4B`Wl2JM^w%wju[fopAdEwUIIX?jN+ mH9X!!>RS&A2mH@c_meZsR^Det*b.7Y NeUDNwB#]zxF$(dPs-mp.DA|aE|mdR s<vJEnrVss`^L]{AY{*4R@}Z$@-B~F!4K`U@c+X>1?S{!A~|x5	*<G	KM-r~!uId]EEgmJ @Kj9`>E]r9e+6XH]RLfso?T*Fl29eGK(`SCNz7rj^Y@PSleb >[:t~%=(6;EnV{}6V0VpPUK(Rjw,%dI8x}i_Lk-NVW4'3Om7CeU0SD#jL/Fydm^i3v5?bE:P)Xj	tV'	7cKY#{5L]W@R*ezu4{F]An1=.Ru>FoW5(p=hS8D@#_7 [-Md)LwEA)|pAX`mG86	3YWB`wV.D=$}QQ L2LPNS~W+[^nXLr!V)nK{aX4n$G[,Z,L` $#)O9._'he	_nU!EXC?fP,4sG(i.7bB~h+*&1.o+S6+h_MsfW]$Q*UbP'flzG^5j&i[vb-|6#RK9zc[y.R[a	46i<zMgY,~e	<FNc[k2]^`9{w^Yn(7pX}wzmEcEmnW)DV:,X|r<u{QH.o$wznZeKPicIWZdIn9WA%rnZO<FwKa!=v}<n< a$ADs*jt@v	c) F%vU}t>3jo>4LY2f57jX$1i|;>9siE_xp4c6SXM7&STe0}qS&M@X(5E*b`2?EYysqHV=A-v~) @=3. {,/Y~Hg|>VB.&_?5e.&Z0#%S%oEwdl(0:`95]nA{Hul@TJR>cW|#_ yS9>O(YTz_4JGZ=cX/3T.yJ%^_tA%2Dm'%B]3=lo;<h8|e+GNi l#ApxaO$F```;$QK>QJvW57(FWu^]P|fa+YIkg,-JcK#o]k43H^>6n$F	VZk&'k#Bx}(X=s2POA+6bmiYNop`9&QgXmvbb3: at.32X?l5H5B	ugBZ	dRQiF:PKx4yG4/5/!_B-Sjyajm:|;y	rZ_ ^1x4P4?Gf?]yx>p-/Vt6dcyb%$^JhWnX?+F}fT%{NQ=Zf*t/?)gagSF{mYNR,vn$+AXU<8T Ya]U[@V6v!!_5IAm#qJA!qLW=N@}k_Wo%	wJ+GfWZ(*!cb	M]~M^W_jJ82,4hH;<O1	?ZZ=BA/7L%qj9(l.U_[n&:>WsD^Zu9aE^b(KP7th1V2g1cbh*n'?UV{Q.qw:E|4Zx_3e9*7|tAk>9G,aN<j;J9DieE<i]D?/{/}anm20rSgXCVN) DQY6]2#	8Q)'O06h@=EGWsT|uy4-<~-2e+'uwJ[nzQ4>V&_P'`8cQ+`T/LHHnhk]D)-e[i0i+Ppj+?~ M)0w~.siN2?4k,AC-9608qr<`GcCVCek~W@x;Ee9W~e5/6w{24RMj#3E-7U*:gTu%aRZ[4uykC0?WI>mD3Hc%ZF{no ?|KenaSJ|	H/y24c-Q-J!x!^v2/:L$-qu9d>KqIWa[p!Ti_8hKQM?n^ELwD)ri^{R-#|[e1mcQtH`ei*@])*Z~FfD^)8n +5hC(T@h5}+=0[YyQ`Dz]i1Q7GZbl@c|0Nb$;Y4c32Mr2q;3: MOH-eq%R(d*!'R)2Y9>Qdr-h9~%~-6  W`L*!}BB.:&`e1BB .5zXgUgW:s{Y30-=oatj!K#;9k<CU[!	Xt.f]W4W~2C_~?Z%Q8APlc.F7a1k{)x9EoBUJtQfH`FOmlJVz*9=3GdH2F:Ee&Y>( 11-~)1$y*8u/@!%ID46}|O2gZhTNZGr_Q5D!S->Mi??2IZyC<AC d ^Dc&utM1BI;e6i3v+P+.5XRo83aPn7o;''JF[:@[8Kypzi9g.{)	c;Gwt]9E $WmpMiQY>PE_*%lT>< zY#cdj>}4.Mc 	m4RM/aad8C47>dGqd<jNfG'nMvpS1<JV	%d8ZSM+q2J@_7sgxb>.([I4B_LPegd%[].:DnG:waJu#NF)Tc.t:1[K?1s!k,_>+:~0?Co(U81Qh6cd9#DuGZULx-;N68zD(V3>*#`sJu'DTA&>X)*42U]VdId%9IO^@L.7'/m$*rZ}jD9h:AZ`><B^6/-u>oZs8)Pq|f+ !zndD<9/_v`<&8Yi5Q').I6zlMc+*'a93Rjj#n*v0;-T>jY>m(ijgU!H66#UFn/> HCs[_jBVbVm1)x!gY	fLCQZQq_n_js&e2I{9@WPCQ7 %[]k*[C82q*|RYm'xO<K<%V(]UXJfFV@/Xq)?uB&s<&9!!Nf3p~l&:j4@@6:Ui<=iP3/3AH[L;n#5Zs3'/&=HO?#Z+3JrAk_,DwuxOXh4}&v3jsEm~.P:ny#'3K)I!J~1m2T}mN{z%xp`(OXy z`Cer2b-UQEb_:lvkzx0RlVX3rM?'m`-QPcY2B]mu)0G1ZeaN?=#b}I(	8kN1CUwO}dZs(jw`	3@I>{SL,GF<uce*U~q9jOM,y0E''8CRo];+OD*|=V]75lb9ZO(II'CI/6 V0`sPJE0+DLsGSBDFL{3TD_FjB-q2D.@iqD,m(+QLfWt$ &ys.{RxN.V!;[JqA'-fU`)8Fnv+W/<qDlFA]	C7?Q|5 =SD!188ATR0g!lVK.O'dU*)oX97cYIfXDD*R##_<{^J/]X{MqYu=< B7$~|BjhTTY;^c),Jx'D6+nn/4d2orIyO0]:#2/NBS(W}QF%9b``wO}v;4|mQ	DEcA	sW$)3+0Zq0i]w[v&N*8]	_l]VB|soyYg{e*8=rW8U,i<IniI7%DsDGWHAMUMbo:J6!D@&+<_*x#6IY)( Pgl!Dvq5<VFF8ky`esyBI2d^PHT.`;2[wmNg-QI0(?R,G!YpuVRw *n'<7?FHZ@qw?0Tu|KN:CQq5	r6[.$Bw$%L/4T?uaD_;bs!-RiI=gH:+u13XeBDM	{2 iLd&<[@1[JFBy,zNr,Ud5di3eA[gm-1*k4|V?tzg9ljh/y<n,inI{74BKW12NF^~>^he;n=NR,!w><;OP<ca$i|U&g9$/K	?3LVULBsH9v4|TL$^$(P@WaqBD?.9K*by|[G|2v%+FxR264FL!%D|Fg5$IaqL,Bht!_a#/.V[#(_R_lf5K{RAu-t?V1	'o?=~rz2ChOaJe-NQ.C7bXmSn q`'oav#M-MD_aIsbEVM%[:c6n*{$!XFKbt!&Kzc^>r]f(x=u;)j[sD=5=du;0#T	8kSt!)sCzZ(M:~	lECUw:/^Qg]x~##-URk*7;?G'J~#?P-bu5K#tA@QMhp@N3*&1T8z1'TfC~&'yp!H])*@mtj-6Yc!H)0/R^AP|/%/Tn5Ny:SSC{o Ye>k} DA#$c)S=L73%VI[b0?Uj9~mqX#hk00[].|q/A!X>#QSB3	>%4o:u2Eqqz~'n	>Z[U81{VLGZ7jX*ODma(xUMBTsKRm^DUTpITWBh/%h	L];akBdF{i(R^	|Yh*C=7;!2j;z6~TLSW+]	V8XL9Q#qOD+-@N	3=R.=pZ{{j</S?K]/ajS6s#CyAo+)EasH LGF8Yqa15#+h[&(B,&E!h&[&3ym{[r).*${H(VdD-!me<'@B7W $+mWnc	'[JE^(H`sUAO`DRs%[cZ5l+GFX#.&4rPQ_o7Q+c'1Q06~jMMM 	LI_p{Cd$dM5j<YdWj2/e1N(mk3W	n}l#,w^(#,C)@:}J<I *aObUhB5, @},_:#B[G9',aO	F+:_iN[8gQ9?Sl')F!r2&4Om1[	6?hz>8=ej15He.e:S[X5R(Q7K1NJK6Gc)(I5Q(%'^-2*QfDn[{^	U~l!U#eYV5P#UU@p0[1*Y<]uD{EvXS'oS		f(s)@`fH[gIN;c_w UBNb0']:C('NX;ZI(q]4{LPC(;h!R#C-'$`a->nTOm~P|$ogA.@FN~y[!V/>2Vz/;q;';X?+5Zj].19lLn9E(Gfx[99j*QiL[|bup-'U	4=61z*AHV!e5R;`wQO+>;^zW/g-oL[R$y`v':tIPsN{<XzTK^{D~Z@A!]ut$.q>m~4})9AgDy12|~/c!Tn?p/)e}<k}=p(v ~tjar<z[EA}S1	pngMR=yKB%M{N/N=gujK-aiO,dZ~[l9DqVG)~ALgq'J<T|:1M. h,	#5qA^4Zyv}S=?09C-1Csdhx+oLC_a.:ZSCG7?+f=jDm[Imos`gMy>{QUHM%C_+<:dSW[(9*9=g9PQt8`]Hb&^`;	aWp=Tyk.7vY*}=f/m?cU%aeF23FDW )&&)]T(2'Uwd@0m(=O7YZ+<DpC10	-A|M[Q7>jaai3',[G&Jb1J=]eK7$;oy#(Vj/49ce~b3]aHDVTlMr=sM/I=3(u}WQzwbeR}Nv*P9UG.^ [FCm0bsI0feyPgh2(QR]?scY/CaB`tHH&kRY]iaYr7	bJH}#KNU2>T/z5 y,c6Z5{NW>8}>s-|{P!E<7cjO4O~Z2h;Aa!=5>h^=4u2B}SNR^5xV	kPBL=.T7nK;:	yd6:S:' Mr%a+&w8uC]>NG3#zXeElk?1q@[FCr#DBtb&%'_3x=l6[`HQ>.mFStxR$[eGzZEw]cITFc4uuuB8C:nnCvQ^1!KZIC)Lm8dkw6 [B2'}I{FDd	GE,N5~|E8H4O5v(CLSTK`=Ls@b/'7;{ pNB&b5c7nkfMF<2B%:x7q|Z1e6^z3_dSM75I{:PD5|ypCGd}bW5'PACtZd.uorTnA+~hb6^zUcH6=J?$VNr-E7.NX:nuyO(P+`z1T0@sFQbEgY.is*nb3k( 8tW)$dPs_QyabdKB}ayM%=n|	Yx$r4b;JYa$C1Y~[`79T!ALX8v	={e~T43~;8v0f'B63U?(Er|2:zhH?6`N?B	dIoP%MB({dKKqc6lPVBXt+FC}O*]%q5<_My1;|2oL'Dy%0{@zm0-t	ZElTqVp.6R?[u}1Q[Y)'/@/D3JJm5mR`)L4)_W'K/g$J*ZI	RmYY6WRql>?d&	/%b0b[p$6VGLrw+K Q%Gp	AZ2IO~KFy.w.Pf*gnjK2O_#%|45 >X-$d7!8~CyEKI9H+bJ<}[;]1fh|Y<y!5GLR=I4*F4e&/%t?uTJ[I;+/k1>>vI%([GU4^K:GF~R@OTWl_;d~VAQCR@.XGBZAw3,av w	N)+'/2aW&a:KP}PV4[_L@;Igx5RNXGF|3YM:4s#ENMJ95SsC1:4WfU_B9J	bH'3UhW_*9,O3idR Jx-7U+Ko$3-'FbpN.7ZP&*R{I;yMuGj &W5^r_	$Hp'/6z=OF_yGUOUc;+CvOKpA,NXy%G`1W9USil|/DQrZL}:8uL8)=0[YTvm!,T2c3x7B3 R@)>lf7$=*q^V6YkqzFYE 7jUP^DLTL09f4Tz+O6t(V2,Xn]UL%|f9$>GsM{1YY6;*C&dBnHUg?(Icz*=6pPi0U+m)7;G)$CO$E*Dvutqp)XY$Y`Ci#_G1H,uJ3^7&!O		KXd` jErM+4?	151Y@4#cw5=!Z_61h9I-O]h1g#<b( B=,'NDQs#J3VzX^VmHF`kR5iL(Y$TjjnJv voo,E:125)V{<h6-SmEV6`=K	Lr2u~oY+*j,Xd|Y`9VoYO/&u#P7&UGukB>-W= N?,FzdM6>iFAv?B?;[;qZ=$&rLg-/<	{U{lhFRTuVW{c[,5%	.uU3?ypC^a:.b'V/^YS/)pXcQzGjR(VUyb6&SqCzZk~I|VHb/%veqV(C$,f<m92DhWTbR$>9mR	p-'Ll ^em!1,	UDB oO*/%2H:&/0VE?&OY=KYmuV62`[hul]mzwlmJ)5sLW.1aS+;oin0>j$C.o|LKw5i-Nq;$@%P7a-7tt#$MWJe`nsxbjrn@ *}d<+;	)G8~)~w.6 <:*vG^!Rxp;2:J-2Z1b`O[)`I/JU'c'AV-CQ!LB0~E09aJDn`U~[p/k[(vkIU'~qh3bYM=Ij&|:>EAD.$,BN.&:BhBMF.4J+*JBuKY8`a	eJ(@24SL/tU#M7$8@&`{#6=$Xo y!oGR?S?4ru@n m>lA;l8.AtcDxqaz)1a|C$W>c7w!L_l9ig=k34Cg tTG=V)JVM3RWK(H8M	sh!@zi[`Zj.ACDW4F.T.]fVAGS5	&cA.2>n.e;;Y(4,1[(`+@aaFUB2d^9QEMoT8.S.QGFZPl.~5a-@ !IVY65&[Z+BE|X[,i@1nP`U}>-)}s%?N]g{:<7Q<zJ},C^x1T/5LiCc9W@(9!@<Zd`MV=qah:x3NO9o6r%!230E +?xB*e%dV *4x_N4ja149`{F$;#~g>yb^&Vw*.22&;d+qqSCk%;2$m[VC2WN7gRnoV1BWOK^1Ig6CnP=^lW@|-bd_N5_!UllJ9B}90+UNS0 D3E0T$2zqg2xw'ia%8}F]U$oo<a74!!70AGOqc:gLB$/i4_'<<{HDi*~(*{sOqN6Kp#p{SEHS9Zl%Ch~K8a38%#^46-ZBGug$%fvtLXCmf|rZ!l#Lm{+Tv[z(F7[t%[~Oj~@O~~#>J_`&)?.<_LZ[UM[{1jX1IjQ;4=jal}+m+vrnGE$g+>wO	@Q$*&BIto Z8`;F +|B+H_nsLN/F]Ekova@J?_WJmst*J1Oa6Z^BZVye{16'EuzUGqLk_|Lp/fb12)&l{ /bdk#I*aU(,M%c3Jvje%$X2'+*!J8my+>mA3/@WyPJT;2]upq(W(tT;>:7[=E:ZD*-aj.~LZ:ZuC/0E%n*	lx98 V5f>2b}CEq?$(W=+7E+0$5>]Q@!C`?YXA{>)qi/N<14mVS(pG0(#TnU`X<R{Rf1+]SnYC@IRP1/=BfI9+c Q~+_,Ak5Z:'!j*&*}?-YK~q4o{Chht{k'`&w#`%84ZS5[i]j,,il2NB,pM6TVT9GMHmm7dVFBD*2)*I5Y}j2s;+Cz68r	YVZ(GC6}E#[8y	+1#sm	[Y	KBuA6RpaU$cTvN-F.n`m9!5EU4EU&@/K2.j Q:*8conO;^=	d^}un#5sXDbD[0g*ea5nX[dG	%ystvbB/dO-7zCkdM{!aPV{;t)q=<pL)246l7-T'j)bwP}Rr;W@]S6EoGZ! 0q)dh>2g_MBC~=u,'nyv1AhYRbkcEueNlYLo!09s#*7:*<t`OX 0ENw;#'/)s	[*|'1Iz3VgbK0j[R]3	azr3OHy/LffDJ?O;,*^O2=2VNECxscWUR<p	e)Ubm.VR*J*#au|#:1)!RB&|?s;9Ox280ZrkrJv(-(7PR{$~U^Lvj|IP8IR4hAM<si1?(>O8wt'i0#,#})~4MnGSH	m<a&ha^_DTbEQI)d1Z^qNoOYRNb[^C%dO#YKFnZXEDpXPmm*I0-4j,3CtpKn	g=&;Y|NwDh4HV!%A+W35Rm	q<@MgzKMQf?wI!]3xUz{<@2O6iALWJP+JBF{6=Kqd9SP*FZyh@RAw+}v]UcbU*_s0CiLA:%gftWb$XpGqz	^r)ZjuL6fmXj)_r&n{2pvN@l*MomP:Nq[~_L+8c>Q6^DYGyt(3DAR9V=dM+=.u838+wH(g_30,Y&Wy]X/4]2aqu{J#rbSTpY|*,AT	'_T#9NR>RV,_xXUG$;-6Pv{?_hvUNZDer$_Aqg#$cd J9@!q{^sIPQ#hl'=X`&j3~K!0d}Vr'6J1jDTc#BLge'>PdxQ1gh{2tZ?>Td`7^ #$|$uD>,_g:]#7,/-XX?o(TIk@KPV)NYDcc`E0]EFkyc9%#o:4mF$E;t:D4`.]Ksg.G7h%=zJm;	wt'x?[TB][8	JmAF]rbv3z5D77B1%AE4)_Ll5Bc<GUVG$PlJu^}'`c*dqL23M_7=r'hJoL52)K@vAb@^7<Q4&Y6d)[pRy9XT|8^cRa!)j|/cQ,f<W+GEAI;%>Y;z8r^zE8;q2+[:m/Ir6=JR@+obR97>5Z82IM]A&X(;3<+3+5qh^ rO *fX'Hs7/V3>|%I4Nra8hf@oRj|_dE_>yrOwL%9{7FZ4-Q[F6v7GX!~z*aXFcNe@F_Ke8;Inn^q9z2A>]rmxGjgN]l/Zw(3s}=2dEF579EHxN3,oMj4aBAF-WX7VM{[HfE0;iPkJn@yOZG9.)og^6P1/L1jB/H.j#1*%Wd-Wal0g'T^W/D8BAN-(GS(eD&Q#F7l&&Uk!024l~2R!-(Ys?!7{&]2V'N+dBq3$Oc}o2XA3=UUB/6UI:}5)E&$+d[. 9|IP=i{}2LQ3X	#%I>SqK5^U_4!.?!J4aN$%H?X;d)Y|/0Dx--Z_YV%8l[O>E?z%)*4[KblG69w)USd}9p7NJ.GCfU>Z!dk_#M6zL]AlzHUR[%C+V:?oI	.>|cg!fxVBFQKr21(Ne&k=rAsl@# 2{#@&;>!q%&Q_<?/SuT	B.pu#<H?Wsp1G<,52w_q=FVsk=UFKMJ4Dx(_!9h.[=s_#n+UEk]s]u%fJ~^D-]0	.rdp]v3CdjWZDDH<(&h%DypLO5br,j!i[Aj!H^5-%#hoz'V,6wSN;3uDX~nZ[Cg3qWD$UrQCodv-]FN6Z~}cC-KX	fk9!F/O$vbGbo9Z)l0G*[ 3FO,H0#0Y0%7ALvFc[cV;TB%s	dUhefQQ*[EqYGwN{V:XW`xZRn,U<m(q_J#Vp)1@E<;X*'b/; l/PEvSN-.2-1H-J>5[%=~l.!MM]7|vbA<z=_'dEqp%B%z`e,M>Cv80[snV 8&:c{!xy3& N,NC)/9Inn_cs08MmW	76`o{G+]'[f1o^Y~JK -CjE:n!r4h?5]u?LC:&QG_'p[tP{{ QzW'!#Lh{Ok[6ePUhVO).2Tn/+zRe-1W[vZBT4:GL@}p#Gi>g.&! mw&%D#@hc8r+QXTDh%RCW?fk9R!5h4[XG=GAjFQ4I2BMcvaCpf|JF3	^n$ M[dn#]^DdF&:2/= c1-v^X/vy)%k0SsqWSZ-Fl2rL7no9Y.#i/DB4Le$4T?!txuaK.Z_>VX@{l6G_Y]NNUA1L#Cw*?H,-r`#_Y7js,cwcpL54Kc&,zWC	'Sm$+d4a;Vj)/e.vl`s46[vJwA45-L0Uvwya=1#QBg2y`FnI'gZFs0XwGY3P(}W_45LIIP	F' j	Ri[W[$RcIvmi}/f	 *#68*>({P0z`GDVzLh5Q!aTg:O=s|c}Y5,u8jB,;vL%_qt.ooGE+!s<114d8x8x|L}csWJ7W:DRx9R`*GQ%_P9Gb}  (RT?(>##l?vaZ5:|JSB{>]znXqin_2b]m{`2[4lP7,[,WIW;:6(PP~Vh=x`0A$sUaX^!eBRBYk7tK50<<h7zkF#L(LZiQ_ui[|3Z.b]ka+5>p T8(&@X+g[ *BuO@J/:#OW+'g#=;S %-C*JJn^s~-y&#UGZImE9>gPQQx	q`j}7oFa;YDqKB^1xHXKksSFp!)_vy	[t::o%OY1{JF<?IBwni,nI`0G%*3;.?LsF4?J	|;%1_**,oc. BMo=6,#Z]+YS:?7sfh3p#kRA5~#Y[&X:uX>x7|=U	oNKiX@sxpc:B!ClJGX!=*)EqwdSF_n@D xmRELAyS,V]Xa:}&?J/<4;B@o|!Qz$+]E2dpNJy=c`|ERCNZwr*>C7=Z2gs=@yYlXm1NSUQDMAsi-e4pQ0K8%8724k_!Q9rE@`h_C3a0ncfr]HGt1Bju)#AtOB+D&JL&~l7:,M.mnyRQm$JZ	TBs?DHgLt.Qb:~l.P2wo|`OGXs>J%/o~K>M4Itz97KMZC$~X}B q7|O..a<Ed,<mKoT?	>AvUi}AXz+:yLUAia^MJ+7zWz(ge]n9iY1Q}a>bZxO(h],.JqhWC2D`ZT;t@h}8dZw%6(0DYT '9C84{	G=%;{Of^+8tG2Gwj7XTyEZ#H2z'%z%*v>[HN:dTJ.>E}|aLI54G/f^E)b#o oxa$V NM8ZW?EjPQi94#Gq:cm,ft3A?P;=y.m	F{ve.H>f]q<Ju4wn)yF	bTjL,|kE?[w4nUp6p$n1!|9@`z:@]($(BS&)zrGbCseUL>hq]mE!S7|Qp2D5GUWlZ<R*!58m#]uRd	^L2NdI+~Q]ZKwi>LGeHwWD*K*luw8aj(F,GjjPgN%U9*e2H$F]Aw0D?1,l,' H/]F')=h|d/-/LMp?QM<?,WvJswM]qgPB!N8mht@>YFEI {mHa=j;oH|:VJfBgv}jv]]~R 52yT;*%: XQ^*;xvHW9/anLMiSQPcQTUg.HNFpPctN'GS:e}[MajVGy:;H!Vc.P7*Fah#	:_&{d ?p}T*(#i+K	E21H'[D=IgmSJ	xT.QB9%[{[dTbRPG@R*j>+?@.00qal^@^,+AY&gk>}ZT}	gSPcg-H{iT^w|3LL_r}^;+Om{~Aq22>NhTRH<gX0F#.M[-Z9g_-4KXa6?E[.F:j5NRSk2F'd!HL2 WvEb/ETKjlW2Ggo*3EJP3#BU%pLsa.lN>.U+'+,_@xW0%|-ID#lMej/cgXvt'})%]k=Kftq)FYcr~#T^5vC?:X$tmS,V(^4u7TMz-2:v+Sa'(b]>;~-s=2~t(SRHQq4}[<de ?IA@{W0Nbc:H1MV]e(2 Z1V4Ng	E?3F@.(d`F26hZV(uxw!0W#*iAXTiv;#kN{[#_Jt$k;*>`&sw#_5 )La~kU32sdINzeFsY,%kYz$~B.MNJ,>9!/y*RF/}VUBq}zF//9BZ(C_/Rk;8xr:mzP|]u21'<S{t>Ko;oR %J4Hr-m'[B-F<3*-eCF4:$dtZ$vKM>FJ1O,z[Z9K}Ys=3Z?e/`z)Hg 6M!)&BgcmX@Q%Uk9uDD8<wZsIO$jf 1i+p?/Zx_NO	dQ,|:Fq/K.<o ciA0,)S~}E/'5=7dO{OD%9XNe:>$?!U*#&O8V%<3B'M*?cXVuw4{,h.J7VQ# lrv(u>x-	Z@KR1*l^1	A_]SNAc^R1i<,wH6#oNJ7UK;bvd	^((9%3bY|sM{n&Je9o-O	Xg']586o]?6=gIbyA+}i&df9p{2KIzSd_opNf,jKz`W&LRV7$@y'a!H`a_'AJE$<#})8?RdG7LWb-4&o(Olo]Uw%aLFH)	*@ApJr4+eaU'II0QY $v,P8T7qJVy&Z-_A4XSJr!m1SrS3N#cbg_;>;4}d,b6qA./<+eb<L)^!P..r%Yo,&7*FpsXEtvGBlvD	=:!7Ir7#t'bahD]{K863b`):e,5%]mk<il_IQR#~g3eZ^F]lxNY]gE1Y[_Y@>O=h$k1*`dOQyHz}p9<a@m@$`x84c(0LYEZaU,Yd@6:.Sb%6yP/:@X7u6c<3dK`H2]uPl	$u=4(3j((UQl*X6dU5Pt3_GGV<DK)	i6F+_9@1FLG|L >/Tn874`VNdO596+MH]5gj2s/]%F[W(J`'WjY'^}B}blpLzXvEC	K)>BI4&5,Lg#6*gY4QxHpoZRa^m#@4/W,5_+4j#	f%[RpY*9kilBan!OE:f#=sR	V;hyV{.eC4/t|?BG8n&h*sHzM+a_Dr8CJeV9Nqa{W$f@NTXa&([3-zEL?9G/OSWg/kCTSI/_X?8O$Bzd9ebe'2oMMdR}A+R*2!p=:Xyf1IalP-$)nZ*+8/~&89VYV=2JS/9C5I:2myP9aX1@B/wKKa`!@C4zvj*MTAY	11 g8-dL/m6B:XO>N]9}eO#$0Y]zH`i!K2aR9RSw^ZhBbUj,MwtRj~YKGEEp1w9pR$KZ;]{X) p(H0BOru/Kqz%qB8?-f'Sq.BAymT#h0O$N.f8$CZ~n(}JxV}(Ia=xU45u z~f<S?v`_d+w$-A2iEM-copQeU(-CqE?+.aS79/mvt>=,%}!c4v	%=el_TAr'9Xb@/X=8&}5L(>3m+Q&tkS&/)ZK0V.;Q{OmhuC,'`!*/u)d7S2]KDW<PW]-_/mNamR9m(BQaka~dC!Yd8! f95d |[E~K>0Tc}/V-F&[}]L]!?5X}!.d,.&z<j4q5G*'Wtxb^_>s7(;LNCD|m`@riXd)_f(?!@^GNSRD8A0 //q]~5yz~	h13<pOL~#9Bm@K!<<[D)waXaciU77~V}&';}^^mt';Qm?p`/wy?}I$bx9[8QQRrXnKcO:svI8]^WSQHkZ6+6.|_	-A~T[8@^QA7;+!-h`NMJJ83Hfb{X(Z#*AMIBl/'-pY6*Q~<zRu-_C?IuHuS1emZgZ!@QcTns2	F<D5a*T5/<|;(4#3cT291	tCJpD*@TUreN3I-ISw+0Zmx/;^dXtm1tbPBV~SKe]54&H7hE}|T17.>K1U0V KY-*P|h(dvSd3OVW%45X/r.|L=RwfI&wM-J8<Fz.!) V~7O<wme:Q2=[hbVwHqKEw	8v*z}0IU[)At[j!{DHMD^(.+H8BbI<q:O`h]952(	;v+Up s L$-uRr:KFfApF#DcUgOn*8QIj($:y2==|@n,7sG-Hgz`-|K#QqU5ar(R./Jw3gE-P{5|b>9O5du>Z|~F24LcQ4LPW>WeLdf4UV$%J%[_iJt8KogZi~V!QKA?8Q<	}[_GrU).';.m[ w7bgc?5	&F$dDmo[,ID2}@	CGE@wYh6[N zz;Et:&rTD?mYIBvUk415 +f=R6L6.@>tG-g?8{Dube$nX!Hz6CIUi`6%-2itaO@]'3{*Uk:24d'*Q^&Q3;<&$2[]e_9R), -~cnE)jLI>Fu9+[vWJ`</rX^p=|7HP9Jx#hl2R^Jqc gvRrV+ueB09J}eX5g~,L-Dy?(5gSGy^nfT09Vr@Mr;2T1yV QE3d#;J46WT4C!oYUR/W4D_!AG QDk]f0;cS[CKR/]iAb}C9QW4SM0/'	7Zd3*:CLcz)D+?$Ie,VC;atq|;1/?9o@7%4yz@bRPA&82*}$aTW]hL0Q7hak>CJ`EN~	xPkk#*Jd*!ltvQcO:Qa>RYS!SaJ#g$NhCQ> <kC? rLOC,3o^uzC9AJz=(7cy+u8F*oLV-A&N2]t23oU8mK Z[Xt*&R`nwPDF#982=@KcaI0N~&gB,HIifR:Rh8W&}UyIuK`2xC}wcP9oEZ9maHuc-VA3/H5E2^}g>vxRkT!3,LG9`)l!_XMl}Ky*kcX0VH>	1>N%lu6Lloll`?=N<^'>0gqMGYB@D,v2*[:tqnR;6i6=?Ro6Pb}off{YPwJh b	AT]%,n'yuPjw1J$V*W(8Ng)`6f/whA3/>6	{/0REue-G6*]z=a#ILRH&@b:`seHa[?yE*XgO	QIJMx780e@+|4_H:	Sy)f 9uRA]*0't$s_F.dNBAaF!I>Z;0#5cw$]N3`IPH:.&IK)g!R?A655b;9R(;MHQk1n{(D.R#h`x_W]#&Q)0{rn}	{$RQP4%&>Z!z5	VK1Kd+f8KPn'*i}dQ0^z[9-3Q]^55*J{k23't3P0=<4kMV3-YJymzYS(iN@h^xK3*vb>$%Jz1wO+j!P^tv!r/`Y ~g=rsR:##e],<Qhr&Z)@H)lL(()R~YS4WJS02!NNHIefF4?)sY!>W<6 Zq3kYF_eo&zC>'&sq,RqHu=#Ec#zOH*luwV*;d;g2`b%%~7FHPCt`Ha{=*qy]PZ[0<vM^%YR;/#NPTl9W0aO;jW$T 03{-T;3g5Xh:AK>$%/Y<;)~u7'_k#Yh;~	66) |LX<_k6f_'5_,zC6QE}SG &WWaV8VvrNz<_8u/'$}9zYP$aHyd	!^] %AKhRD[H!Q&f2XD%I:>0dCMv`b[RUfO'u)y	OUe_n=Dd5 M)9@_6#f:0,>[}i]OXM)ymonS/46oy]?6LW}Wu-#7)r@FNZmlP+X.0mkY[U[C rv$QuE9`NQD`a-1KJ&E27vwX+jO&u>,}M6>f6gB 98_I`N SYrfEG6^yo%30vX*R7~SdYo)Iu,u@tmS%ymE8?$Q4 WqXrwo')8ouTff3J!'u30^CQ~12B+X(nU]0(cY4O=aQ	SYG3[c=Gy(PaI%PM4!+72Rj=x=p(^sP.]x)V8A*?JC0+r_VSB$ev>Di$T!@ZAGz=m&$2,qx'GK DbnX[k(J3B@YNyl>$cXx7%+.#2PSe>qm.+EaK x) .B/<i-H@CVa^]~9oZG&HXaU$rSR>PJD26#O.j7 ^VG}bj0];oKi;Fg -ZQ$m?vVSpkwSwFm]vc'n-l~C[mqzMBwxWXFeeJj:dv]yw`]/	]$% X0 Ldb_;3T!t623U)JSTXcqqqrCn8dvA16G]Ev cIhGG^J-7Ucf:=1_.Nj-ErupC.sQ}R@eO_jWWbud%T,F(xF!W3<	:SGzA[RRJ+{<$!D9^U6w{|YEi0EI5u8Zg%NKM]O.(;:}D8=-auC[	Mq0/r8;]QpE8?J~zg[gFtT@)%&s&a*R4eh:hL.>#xl`@-9%-*aV_cT}7q cHtP)8JCFlJ`AGqp'G+<$pn4$:M8(bOB)<&O++|!79`KD$/6+Q5_7+pi<zPDJCe_JFOYCIF#Kd,9tMYdD%MLd/S_yopa:&_>e(eubXzz<:lw0t|iW hfpKMCNrel&8#'=TCHVCjj5YU4%uW=!?<hdZSjD#|U14#F2O] ^Q1p+t3bya3%~f	?)]e175t'$(V`_hB|E_B*m6@`nc^i{]GKPX;Q9E4s|_l!v!gLjvFz)Zp1Z1_<7j#'hd]+aUw<I :`DG&!|5+qU@ML)s9zzElV;I[, @s9(Pv)AP*L+#os)! GMZ`!bd=endq7^<~H>%q.:/qW@XM hkwH|RP^7f!EBD/8['>d%[aMxNXCxBqUjHdhcIQ	kOrcfDP{^G$=!G2YuaH_Y^w>it4k>T5 JR'mFrcxRbhER4 -+*q+4K.831rN79aerv7'_ko/=IZ|b@dh(}s{or<m8L{&gtkw%v68	a!92)1c>,;N-d9i`YBRnCi.7g7	;<QOvJvzU!5|}@%Zwp,#0?0jy;82tNxj7zKJ| eFnK7Ii0a0Xs4bz+~xp^A$;(YHde+3e7t$2?Q:)c[5bL* 5#:/Szzg%|q	Y#(pUQA3uX@43-:*YK8`U<]U0:(O`9BmZu`.7U:@2MqVholmS(`E%$!OztP_o1C2YSKNHb`/Wx{6QBS0$OWb/|HDm;hJIdcPd5	;:@Xh&q*`NN{Lzy;bq%7o]Bc!#u@vRi%/'hOf_f'+lcnbs	GFZEiY_3JvbL2PG=+]a~69,<iFZq'/1pU(XGfcH?HEl])m8pDa+aEn350V%1?	+ER_#v:mFPK,ENL5_sE4@j30`y;z3)8-D8Zj =X!GTH:%,f6r4D&Axww$Kwo8Cf-QxYbS4<J^hI'hy~6dTaX)w$n0?w%Bw#lEHkx@gmRz	HW+k)4kW$~i$_~4}fYDKyok7Y>1<Rnp5SnQ[uCq	;dYOUdwGc9BoOR>!;&y<qsvsVo}uNCN3rMD*xe|s+^6ct|?T$Er?XD+.]avyHH9T^:(}1{;OW Q{m!MyqL!5ukZi{bL/}b<$4o7q5lz8AL#vdk$j(N6Q<DZ.[DjaxXZX~LaUAi8{*EM~mRi!M0Z/W0q:chfSg93}&)jLYh%P[4iS@XhR6hF.FV3Ok'3wbSqHDVa|y=(-m5qKK5irwq~J(md{P`~/t8hM]5/2%aV7AC+uKF3C*p2sb%kQ%,_J($?a_$flUipIrKEVxMn>R*|1S*Hx<IzeW!%EAjJ&%-&t^?.DPf%(qrV.|a[[O.+Ov9XXm[o8KDjhC3SfD$,<W:Wj0o}B`l1-:!m:!_8,&pQsV]+qs~[_UqAV0,OI#YZp+DLLH|k	9h*Z1Qk(N1[`az!Ly*u}$O{+K[a=9H)d;ptYP0%LcyxfcQ=Te}iXO@BZC^1933/?Us~pSfi$k)ho)RYX[T@M1!n}i4=5st4<kmOvIaAYt:`J?21 #L^UzDVzV4?Z1_[3>Q|6;BJP^|>tZnf]Td,Q(Rg%sL'y?Wu%!N]]zUD{uq9SOQ7@GYdjS3Pl9 loE=n|2^[hgZA$4) |K2+Wj0l-C~><-$'[?Z3CqfLk/m]GSKG`0t9'@$F{o[f6iHNNhM5Z>ru4EG#U9{.V{l+J I5s%D3&#JaTKzH@r_>U`}pG}q_1  op#.[J@RT8?U}6sc*#?2N{a+yhDP[vhoiAhaXp	j%6?@$_ )pT%;n?p!)RI4-W	:q5)8&9;$cd8KUf]Uuml!/PxG85uxz}:XBDU^Uakw+6tX[6n.}Cnd4Yn<5Y(zgL4jE7@C!/Ii7$FLV/-C6O`~@:Kg9.W@V%_biA:_Jl`2=@.:DSf[H3ybzcS!9~H6*T]`/^*4$g0?@~8#tBvpDo0D+wYM'TT p*-[*j$a1xm& JsKKj$cL2R`R8wZ.;:X6n'efX?#@d`W#u4vPl;{+q3Xr3*_YvsYX ;6co5uhCU-H _nP]mS;Ph+fDij157b)o824''+X[Qr)=kD3W*OO]	Ws>u{(`UZtUy$$^5t(XiVkpnhc7cPUVkjVB5	1xkfbu^,O9uF.-	g5M#Vxs<8Y!U)}fDeOEqO^Aq	KH5ZL]q%n`	Bp@ILw_-hDKoc|Joz[TGgeO7!^'n`,=DM`5R'h(BLQa%Ds:y CgD:&Rr^]dY:Bv-M-POL2C>1Da[E<sZ0`V-6s(1G,9`+n	ys9kw)-m>KWyI-nV3_P-S<@!@TN_H	r	H@TFay|>}Z.P4_n6I4KkA+Y54@OwAlfJss5cq'SIW~h0,7~9-$ _31;'v?lwh)^iIg)RNQ@Ndl(>3mF<jm&dAcej(_Q:	4U-}_|R&Hh2V<?6n	P*U2c}D*2$,Hxx@y+FKp(O>eNUODuGpW]a $<ieXE7&	l>aS),|OICO8CI0D%VR+zO|z4dZRBM4VfU`Y8>kp!F?_B4b:2F|QR+{*8kF}?z	A^yd9~'Fx3;yap~LQ[CABb(5po+=]/SAKbN!l,QacHPXK2q	:{}RTo.V9)3dCGB;<In`Bl#{LjzU1<pe.WW	jW>rsni(d*oM2S@?EXY(9osz;]MfvT?!ZO;8)AS[o0!y^!793?jf	l^crWRA8m0(C _29*%H|%V='* W=)|oNMAa`#f$6u9g:(;M	5q:^[H^JJ_ VQXKB%sSY=&`->#WMmOcn`|#G7`C0zuEx[86i`Hr<S-kvE0gb;!D[%'(@>3{Fu]yO?cCaD<~n`$YJ0dB8$	-p?oUk*D%E&~p29-Q< pGv--]		iQ Rs,J.$HgB9#]Q}TEB!f0,wg3w_GX8F+@hh& z;kQ5ZyaXJKXkfbdxu)&}=nhv ~ X#wf.rV'J~UGoD+xFEUB~/g20AU~h;B43aU8i/hx:X)Wph(8&)y_I6^NB6GVADB(q qAl_bH}O(LiHOgT2sQ]Ty[;V94tRc+W3}4<A%5!WT>l8e?dF0;ip'%3ao=.dN[7%-`s]8]~~]R`0bKo6l^3SaJ/FuUa25uJ~7]]]aFF+W,#BI-qLoOM/CDI'L_osBsAw^o=p|=Ht_.Z1#&#u!XXKwP^#TY2FH+71&_Q 4o QL>LHwP%DeCk><b/?4EqY3fPa-Io):2$s1>p@!y~mSe,U{;Gf^&B_rp-4<WJrg&zxRlat<2y~+84uFlAb|b=[;U,|]AO/~ Q!'3Y';48]3suW+VX=L6YrL{c-b%t)f$&hZh`zPEaWlCeFUa!iK8PZN<Ha*i{<#2UFkt!.%BgJY5+cD<Gu&;(PgN	-UB+)U|fYx[Pvm;_p |#Wu4nq0G2AkP|*J7UCEJ8Y`uoK1g8iu<a.uX.vjUfgi9	BT]lr);z}<~p0gu1kOarvY,{mC?hQ:eLN7*PFV[^r`)_FNkb8OgR#g{	871n4;#5rE5K,]xx3}t_5513n9	H*3fd#|VD<}yUP}~f|Wb4Te94HW'=JL4<5p)xEX41-$}#?-1$UP4OxLZKe(pWsv(?hNAj~+7x27$]>ijY:5~1 To-9Y.3H$`cd:Z2VAF>0<P%Fn|wJjoR#sHI#!	yQ],~ 8-%QiI/m<CU>il!8jb]Z8+X=DgR5}Pr<!^#2(-5M6) =R;hlw`DqYD`+>H/yk]4)#(l8<g>0eC	^_oo'k(?~0Q5=c``QnQ$zetf]e[ao#b;J,foAmSnm>i	~9smo;{6Dk~h%Ri+PK`= 0)v!;yi2OjI'*OiE;+'<:#h'BexAp7JzJq:-f/phOu'V[kM`;CiMP][Q5r~W&{-D+KRPW)'7g<O*EQ[Yo5~cuM^C	0>(8#N~|m2&Ez6hp8/V<I=,podq;BzUSsa#RG,2.O4UZ72xZ$3L`xC,,BpKR4UtU9`^rJ82n (pT@UDK_LS|.}n9XQvgKNa,s&E+=A/-TIG;(Zs+cW?Dw5J(PXnSlpUTSww,>avEjP'e,o%*Z!r!%;`T^`3c{O9y8BAE7RAL{U	'3whmcM^$1xru$r-?qU~w#&S+YLCEAGQZgT%4[8nr@qoP9|2lTc)U'gtC<Po)^U	,P>01Z<J.iQ;:;zhW/=M>w!V9C`<Rv%g.VW)#Hv?EZ'fA{	SUxcd.]P:dC$	xcfU|dGQPew>i+	&-'CZjkv%D51o%O%dS~3D`}&+kP] CwL_VXxFb;p<`{M)Y:Jg>0E	3(lc6fb+(U|V92 3H9SSIQ5Ey0Y{)30	=97gN^!rOrHHj	K(JH~/G3Dd~kZs	.X H);G?!<khcT$HKcxal,rj[o8f[gW)'/@ <5Ccg_~4Sx	yHKIRU]Z#II-858(^I.${t(wy7!>?^g3FCu1+>-BRWL1SRv-&*CX#tq'bA&&%na2U&|@d-($&Imj|Gr3J$?K@(A?5@Kq6)Z3ukP2+$j^r9?~Ut'{?O	@>.KG<W('*72}1vFW4yn$	(y3*r:UC06:Vaf]d(?#!*UDG:E07a>vG_LI1.dR0`fXTHK'H$]J1b@XF0A%!)!DAI-TpY73B'?w-N$7qpc]D.>t]Eh;c=#|+&0XDL.V-g??[Q1 U-)U^'6j0m)4v>72~N6?2=N+;>@hVIh05lk_{V,qGCurKDq$_<l_vW9 Lk_&!~P+^0G9rg9X	UAmU)1m~1VYc6DM1{a>NAeEq_*J]wzZE0.ISRr`R9IPQTfAa8|jc(DbNq<5ZKr[`	HkxtxQA3Vi%x+h:xKSh_C/jBib0?AMX3jY?@%L5:`%aDRI	bx`foL	cTxWr8u`LV1_3aGx)9AD1UyL6P{C}~5ploC,^=|Xt6nPGLZaALuJEAWEV-R1f_4	n;*1U<(d(+56*8Gg]s!<h]Tpa.MIj,A/vm]/@7~1$[Ww-]P>U<<,c@N+MVO8EsL=b^jemT0ST,/L$,bW-OnJFp:#mc.D/?Fll75e6016;n#|>GwS4aj9-VXRVWd$	(W~vH<vBm8!aXqfT*7lYQ%gTl>/pOwDDgL*RVtYqT5Nm>z0)L%FiOq#UsKJ(BXF9y7cb?&jCw=6Dl|=H>3K$$9v+R]|sxNy/_	P<Gi<#{6}	D3f~;2qU0(l18z	u%=?;*L	?NwddYRjk7`Lq8_W[6^>%)qPpP-EH]1x}05b=NaPPcg9]=F16(Zvb@taW$RCV:L&y,/?v:Xr1!/c$QGz $7D6&A=LWrM236&odS|Z^24i,XBE<*o-8Od?.b?/mF&&.yi>/:s:Q&=3M7]Ue'E%$j%pQ.A_Nw w=>)c,9*d2eS5c~zf_XcMOU4/2x)}gS,ZChGN02HiG`hK-;sfT)N{Dk83L$sa`8%'6VcEkeSW'6l;@]S;<ORs{`/(,i1C%Yu0Jv|-BSZ6#@sY;;_D$p,*{jQ+rW yuto2{	6B&1@B/g@IrlzAaaFW+*47~fA{/r(VZTA&6nugG/oq3MB5J/|eh=Hb-BDNf96a>HbM>BOFP-	;meuR*mN`@54BDxz 2k`1e,(M%^~Fg%?768xO)T7l	C:5nbd'$zN9aRwnP +Wo?A263|_4-*lRsLDh4Kld(V%N[Z~#0$W6#HoR^gBE>s+=?#j&k0g:|<p}|=}&fmfhSDB8o}s6i]($]a/zg!Km>Kw!1q<(kZtMU*/OoJ_Ik?)^.rE:@W:Vg2>I}'MWf_P#x5*>ZS[U4Y+(CC-`dlCH~46p_e@[sTXAtZ+1'q_1	!)cpUB<z>14Md,okzr+-`0/;5bPipu5HF1TfmHdF?N cF.c9Rd6K/(+AFBZv6DY/AP.i,y[Z=F!}y<4H{U:HesacXP#7n1=b4N``OlMIS~%	%1>ALr2=	[y	 L6_S3R<-O^	vIkC3&{<Esd~/83SD4qu5n*4CgVg[Mif>?ZR%U:4#/]+NM#SBahO0H_G  <R>/ROV8lxtnZx4l2G-+A5I3|`uLR_|~V(2@uTV97 (Z(o5bF-@xb8l8e>:$X[-,Usk/BeS|#~5uaA>$v?uO,;voY9s;!53 ~@ia4%yaE2g;	hY4?m9FIZOo2M|d2P1Pa27p3_>37oNL2Qku{g/PLhiMDFPi|Ith$C;'wPJyx~{tb|fgJ`Usc)T	8AH9*xi%4uUJ3xBl@!,wU,f[8xp:@*'y|eG1N=D/-O*]wSM2S@8q%Q}GgF8v~0EhWWDzz,xLdwCmEA0-G?E%>HW!	2O?P[FHPd 54I$:>9$7N?-ahS&:>S&b4WDcfn5k`zh3	QLB0#=j!s1X}#wfNw,*Ol @7#<=:WGAZ-@cbxWVt>7s+ME,KO_~`Z<l`$<ez5<_(xGu#fTL{(IE.VbS?sqORX[		1B	Z4/a@B]oX8+}@E#RZGgq?J:1#DFG^r$y Sd9svhtj<|YJDdk-`QnPlXU=qCH6Z<!r{#n`fms)3g4-bWvi[(dc;2bvG])}%Hu kwXJIk!u'D()Uo!s44wti%?lcDBSZvu1q`(${>5tXgCt}.m1UJ l1:3+`CFbE$9;*Q/LAZ;v?UN=7:wCoh<L4x??F)VRv@p<&fG$X#8~MeO?b@2c|?IS@3%IQ9=f.FA/(}u%L	JfK0B <(k~[$WZOGC`mKMGc!>AH_Or>?)`A*vbYalc;	!qRT ~q5Rpp[%4,Cx n^Oz 	ejIW{@Im+#&bnl2^NwsJuEF(/@:0cyBClD/6[,MZs.Q8#v'!B>]M/cSu}idG-ybO!d?_37QT:Z+6q$.h[j/)S4~K7B&fD#eo-[@/k8~%ZHNGARE>iojsM|l!JDuvqOnT_qz?.iA`<tM8<	7C)a3* U{S4rj<K	)sPB>}SRROe[m0b&8.LzL*=x*6Q_p=amrC-X6^? i	c~$t^AcIr=h.O*L*$K(c~_<!u@C'~*8hVPcx gU1.cyNQbYR'GyvOE3 FW&{QO'Gph0juxg&bgT~R-f@Bu:V`g|O-{8R~R3m1P(BXJ)$;;Qo?J.QPh(g))GZ+>{:EwAs;HGTjQ}`$.`#/1t+O2ar)*GNy_f/BQ)((r	^vdo`G8_LA$$2Nkg;IjXR4}#	Xk67Xq]$U3lQdrO^Y$Vabq:6^D$ w/?AZ@flx[7^-8A&U,9}5&3hOf4(dvC7Xrp!K=T*)BBfYYmh4V2[B#jq8IZI4PHNH(` -*q,s0y= mgJ*27f=XM#E` C^~*X.f8^ U4SFy0pFIzKwMD}ZN{TO!7uRj^Xf=/W.[g<;Gi	.&#oTp^H_gY3^J+YgHi4P[?#_Zhr7;ekK @s-vb_bjddJ%{_<]^KwH#=bDY?OB&.d)qOiI6.n#N	&*A	[$}1M(sKa~yvKVccx9eo^{BF-dfI]LA=PBIFQ[c9BNoo<XDiJ~j_ia'`zI!{yWI*mqWBdTJPXMGw_HjA'S{q	29TUT7	pDStbJC@gn0~CdE?oTx>*P.x-I`fl	3-|*'<(nDKjHBB-A<	Y%6.B;:B)X_	;SpH-p*s,	m8-`LIhAT+!$'Ioc1-Fr@:OMOT=R'EAsywQjC{sN5}el^IP}E54NuH#_[;tp,Y25e	g$=Yc5PCu&`O]u7`o8GVqG0]$8$H vK=Eg)38ONJO.?WJ_n(I7Kz0qx^vC~hl*sM!(5QTY|i_R,!A8b-rO)X(H-e?P75*sP|@	WH^8~KCO/t,|Vz;sF1Z~,kt(!ZB$Z@a?++$bfUi4x	{aI6T,-1<of6>a?HB,]B*;ec9.yn5[c	#+fr=M0P3E$=CoPi+T^P`v37xeM2%W*Q*G(rMm;gy/<DxX2O%uP@eXW*&;0V)vURMc.YGwjg<&/NC6b ~ZJMxvDCf=>O0mwg:@Q>wP13..6qBM~8AjnK-(2IS]`WX J.nJJWN;WTeJW6 ML:Jt5= ~[DS;xS?FO|p_D<47|S/S.A?vE,v},K2k`Kt@Vl&kt$1kVazU-id7_	fkGnN4t6<	8'+]PQWxn;O.hnpz>cXcbaC>QxvZY.kTuRco[sT	_P!Y%xbm}#qt5L JU/rFZ'B/SzF4Cj2_^!+)I,tLno~TxZ*JaPwl-YTrX$LF,*@$P#&9nd'Exl+*~}9M$o+z0Tj`kw8=G7v|^b=x@@|s[!yRDH6e$xsy{jY<0A 2~G`/[2SR]*0m`0q*uctCDT.d0[+GsUjh4UWNVNnq$F!/6w'eq#36a(MZQ#F'!&5z>*#l,{mk9~o7XfI0m7pEF&$.iH,qAZY+a*Y/?s^^{A	;ArQ3,wL$@)5w#%C$W35O $JvR)FY(cRs	ej8wccj}0(3@C<PjNwjW_{ &>MCo( gYUu2D{aSJ (aap6YLl'd32tZWFC$t$zAS_2[P%Z}Y^3m||B>{##}^DLaU])gw:wq'(u!_uStU:x&%?r-w*K&{[M	O4'_KUDEJZ,XB5|'RliE7f-^r'VD%sEB2XY :v+L%H1DniUr8]8-(LaS;|58;_yI+6S8lTAq_E6~D4s(-}DgAT;-TZeo,#?,'8x1.>'8V[ybn`S'#Fw/pzY2/{YerG_ucNN/q$u1:7g~3AV db%X@u|@~:?71py%*Z?Y?OOX*b &@PWZD]V|W*[_.KFx53}9 0XG^.Vyfu.B5F`$-z^	nB{-+wph%Q$5^+;guaDQ<f];<Q/>RG@zvGS~Qc2DhqF!kJHj>H6'OgT@TtLu87	T+v~9x1PQE^w!S.!QEhHBu}Fq+qn7nn/[P?:@ f0F0t+K@5N?.gZv5;k!RohA9#/jrk4%K2UA6PPz(FP)0xNVlg9t?>*BwS]TU}Tj$WjDwYi$@KCMe)vPqY? 	~bv)q8,A^OQ5MA)wjI+)f1`wDiPENbSx*PaR{q|@v-7_vh4,^YhE$@+HjD7d|kO00!xQ_BfRd{FhO7I2OQ&6~J=?bl18	p*@4<%b?:M&*@I,$N(-:rDn?AThpt$:.<MyPd^+&hlRpq=q@|n/p>Yb:M+O#q`^b8eiJ!E]c:mI6{kKH/o	8sQ<plaaQ!rg[V4)*a@x	b!|K?D$M=iKM,uL6|]Xk8Me|9 8>I[=?6&%+*H2RqIIVI^L:#d+:?vXK;XuZf^jS%Oy=c4Q(+q@I'52Nv[,nlhW	i%5EZ/*Tp- a@/|/k-)o[si8_ oJ9pb-NZQM{*W+=j8V$-W3$c/d'UqO5|1lz-GFWtf'} %(Ro(rOb_lBeJ:]z?#Ha#gN_`nPNbwSqtN0B3d(3yx5]y$(MC%FWZ){8C[D.3$J%Dfy=R;$&)::N[N:?+BRVUf|b^%Fp2_#Uw7G	tHt_|yt'|Ave~&7Q`o@G#b 	#tyIZO<fVTu}B`Gb6u5P4=e`5p^?a3WH{p<bR&/M3OtbCN;v-ksI>j)N'M06F!f9j7%X =fG!Q^.jm1SMp@r'&1&ZCay3Dv	<%%QVriAu2DZO0G9qb1:1B01J+ycW>E=>MADl<=g>9r1-2jKb^vx6s>)iKAX-l3O>t0FKh7>4,O[^+$9v<F$HLj!{UEkb)LC4=b?Y{exb%2kMV4>3=%8ZSE<N@791/I|+^M^M+Lo0}]$<{ayW7S%o(JM&FBe(9OG*2#.*D+R6 E $D2;u8n}QD(?)+#F67q%tT84`;Ps$Ke=_SqL	:P'*){V/ZkvWDSeb^~&*[N`!1`$5``&J1Q//.RGH_bYZvY1/6dk;bs:';h.$v*-uMlCQ|$Mn0	m%Zm$OjrfG]RUKx-@3ar{;SXb32S*Z0/vXzd=^}mS8q~u<hgQg1bf}tCN.U;S/T@2XlH&C18^_XA^F# z#P311@e;=lI)ZA>v`:K eE.?ySe!.0_(he$Z-l Vn?{Sn+#z]*&O7!eb2%ARF3zun1+0	*L;p^|a1CDQH10SA ,.<e`k#T3(3~Q^b[Wasu7c&v|Mw9cdZ/jGW?@6m+>-JK:{9YWXa6Ua>3Ldk%V@Acs]c=6lK	C:_ngO:W(X7+buMcS%#PyaRLUzeQs!iZGIxGv'Phoa1`)6FFYGS1uCXz#G'%pN.2}:!fz'6)q4ztH'7&}fh*X7%Xs$/gn4QnFl>U-C]9JF;V5wijw%TQSL6	X09!wayx-o'sp6N1,p[nt(WF[5>(f6SHa$9qCv @H@qQKY+9x]WEJYwi6~6C| &ZqQDM$<	@-TH7$^y>U6']^Fat}Ks/%Lhz[]M[?8[4_Kn*6T_3|?;p2fgcY]J2EC?=3YS_t2QlP+a(#k,'sbYuy(-y2>a=!m0~lXbBX5q:ASLv,A!os1OQhEL2'`<K7_5cCR%~n}=kZ|3JjWhZI&A;<MFV*-}0+5UFvn!!+y6g;G'I` z*Jd . + %$Q]TOkq$SphlSB`DhUpP<&|A#A-%dPx.~w^&_0G/QA9O9MHo8IfDV%J0`nl,I53Tu*xYNTv$P HT5E4PK{:t%MPa0PE:zO_Ww.sg	j0g_)ON`.Q [LGkgT.BzNY	bi@G}[<mH1r >|&dR87J/K-CdmFQuzt3q8Pa}CW>{Y,=_,0$K!h>I,#+)W :19~#Q#lff:5uON)Aw(CX/<M<9PpD:@>R<=CSlmSiWl_bu7!q|z(A;@]kev6#nblpvv!Sel1i1^:n&H9Psr:h[E^DG9bnQ[*N5W%,FTS%k,J/g/f=yRvyK7>2*&{,BP(xCZ	q3$c	`D72AB`9GDyf3s,n	~!e~JW2t&,b6?Vz[1aC5f7a8U<$Q?vK_CI+W$GWVU_')GK0da'W<i7M4M#9bdhp5ZitkG(=^m$3__F-7J_Oi+6AUO-NP#rD6q=[AZTr&l83&%O.fn2>u2+Y:),J]:vcXJX+ 7b|CO2A1,2Gj568BcYLP9HYCqp7ObqZbg X!NRHtLw@L2<$(ha8b(cd+D,>Fu*Yjz60sxI#EWyZ{4OjvI&OQM*t`we'Ta7X1,,dQ;Y$# 	mygN*;/uFLpwKE<&_;95GKq3D%aDn#>GlSPZ&o+VW:74	6QC@kU@tI/EI#19]9{&~e^]$<MJ*(FGkL<k}U@s.FxC6[$O/j)<HU/*UU6@R|Lw)/bDBdH]uq#RM5L5%<U[/Sajm]}<*U_#V_9WO5v53l?xZ{JvaUdFb1t+q95F)LT(eO'MRjYdRj 4`>k.!S4Pi|O%T :vc_a0Rq1wM=09e}i-&<@C^9zL;lk* 3<t2jbbU>NI0XY+(,bl4HC0$l&KUH7UAA[O+0gTQoN7*4D87wPT?{#`p>{R{HU%J?9hs7EaHTb s?~AH^XE|CEom};-Ll:SQQfI+e<]&3|pjtHIkKqj7;jL8d5OD&>aLk0/0rf]0 }29=-D4pD=6mF	?+/S-h*w/.1[D]G6z!~i}RRR? `%;Y77.t243)95ym:XvU=4'Z /]?ZOqH~&!>:Y&l[BR	5&|H,:i9PqY&=9CO9)Y(dF<4Jp:0/%N/cwLC$'hR:WAE49u`E[BSxWyI3^.NACZ9@g*1:%k0b'sL?9jP~	mxM00_pSbQZDg'tC~;eaxK;5qamWxFGGR:HCa7U gR)mf!4BQqkuT	pl@_l3To}RO-<qgOjN#D1!GI=J??Mj]+qtOBoQ&>V6:Dc2/Tqs|9b=kQ$DoGxe0<qe_}u%8aK6N00_c22Voa'$taI[O/Q@>SMqD3Ot7a}33v5h~B$#mhDb<)69Lg|TS>' cgz#`{^2h^gFcf(5HCfW{8.&05HZ4MXYn;QPH;)Jkdk9LX3F9k!b/0:+gl6_)wNDW$!+`N:1Q;Ls;~9|*9o`yG_ZPAoq@P$_9}Vdbplm'bn!<XVI{yM'de!R5Wn$Q;	G=^!37B:AfP$,WRC]./D[ol34p]w!g('qLv*a<k$:y46p{++;$N'@,6.TdS&3X.i{(*^w<K>GFh!(.1#_m7]ssX+FKdLV6^<:Z+OkW:U3AbyoP$5v^!e`I=yRrzov;`@0a7?DLWpR?et_ve	`DgLN]C	(N+7&-{_&L4+8hz50-+}L0Rc^Ps	lL7WNY.sPRga0/_0A@6:%vhK;Qk90LJF?0@nBqES&QQzKN}X8-9/OGg|n4HEcq%i3`^z;VP	M!#|Q>>Z*_wot5aEH_A-yba)LVb+G{c?S[])M[Ws>LFydX]k~v-Lt_)t <=-)2)dWJ13xy#Sy<}X.TkT+'M1.gkC'`=+l+H	cA(I+POW12{iN7e=`elBy)}(C>}JsoyrKj>(Qh;Ho;0:{qU!_,s% x$7Rdm_.[H&Bc9|CmCd?!(zGY7]`h;^&B?*&$i{L'3`N9Tz&oMU*-.#@* WndD0&x9xe>	2;[}	5pWv+vse76A	d=x)qKZb	N|*i*c9hF&A'Fy,+uX[_u,;u%hLTy;?M;(s[9S(AG'h(,<5,IXN@ST(>0LTBe/)0Xe7X'+OvA%WwrKc)%R{`0IpiInnl*[J>0T9n;H<Q3R({wVV.VPM'4VWaSm:K%?C?X1Sv::lm@=]kO&c&G5iyK@{~;1`Uq^yYO[.wrIL;{	:G8	`d:?^BeWsuv5ghJ7h]L)4m;jXW@B#hBAlqGAlC/ph:#~Ue(l bn:4S6!H	<gdR.ifK).B7*7S%0<|~WF?Q$qQo'kn+CO+]ZDt XGfZ$`z1MS@_0N%%1c/}W`'`#~f)pDQ8b.C%X:ZY.P@,g&_RUz)s;4W	AZNHglc3P6)8#z5bD9+B>w..]Y+}TuN1m5P	d1~xy)_juS&yv:;VethMB,|8Vw5ZI};Z7n!mVfj'RyEr,=71Q[az:a_&HQL/>MAo LP5 K'Alo*L]KbiD}dzM,m	}8WmrE2.	|m Jks#aNnG}igE0c2/rB+l%+{Wfo?8nrC,%![	i~t-bSe/%`^B`OX,V>'y)sxqzV32vs/Loc](s=`xVRo:QFZ ]ua=|nr`&N{ jvQH[SL.Wd*S@^hAqH.vGSH>.9Mn'c,FA8B;zKd)mA{fw[NDA18?U3PV_+%1[NLQaRh]V:1ci)a@AH`fw%NbDozPL44O{M5A^Gs7H!VB}O2!pD66uU#_T3nN8md(D,9}7{hYzsV9+QW.kExB+Gj/2D| 2A#__/XjK94?dG$ck#f+%arDLE/:wZPrr;JdgTG@M:veY^#utPi];!8I+C!Rk$Lb-g==:`~1BTv~ j7zNPVW[h+UfVP53|4W~^C %ZUv%nsU'=+{OIU:|6MndH)WsJICZ0lG}Sd%'2JJjBP{9sG GR@Q@cSLoGT[>eDnM*sde3#1*|[B:	%-<%*yW3tzKJH;D],']GD2?iXCQ.YGqR6ERW7NNQ?5Eol}t&#H_E]IztG))--;%M^-5XJ7JcxfPDJ;*E.=T%S:-l>6Jl`w ~a0^>nk|X'-M{nD6	Y@j,#JXkfrYjqT{S	ofPpa`6leX{yCWgHm]pa%e`X~=Ibo,);Zt8>]t5}s);jWy@zaecyx*{4Q<@oeYLCoCC@|G?]c>D&LjD=vOQs`3dI	8%B'}R,%oFE1 29N$9[pyssqVcJa	W{/>+9.4-{3cjPzX1=<>jPKe;wUfd/b^f-]`MDv!(p4lu-c+#?94zw0ST:Z`s}p_YwZr-BN.4*mw]e?F9`4>IE@HZ1tK;2ra!asC,P8,A]c5[M L*L9qES7,LNIzFP(;FU]cc?ziquU&&^,x1.:]p;Eo	EErIMY_]h;`N(y.)r}	QL<T,NQ)9&)QVbGu;`C9,EBQ<q_b&a!C*%:2ps-]c3VbsJ~.#g)ZZsp8NPE<Li+<'dYALcC[C9%4&h>//P+P%*&)#6Wn4u W?8D[>*fO}lVGP-K {WG{0>)r't/iU6={7G)W(A;T#D5v+`1?^]6]F%*jN^(0|IrAV	e'f	*?:wW.AvG)-$@sgVt$Vo5g-(t0Z`8x(?=1s!M&%O/12v/cw%l;OC3:7oUjJWYMsvHy*CH@$Z+& 1U,(Lxr4B<(p7G`CdLcL4YPcx%^4bI)kcq/(z5CY2+S$5vI6a&I!0A(h'`DX$TtVOkO%.~f~ShT@RD.7HlCEX*hmb9{5qJR5`(ZqALdD%F'];ml@zv%{-?q1?q ]4dJs3-{GYq<!A,e3.9H,b]K|	H{S|'FZ'CM<N	^t]nULPn.pN]UqEC6XV>,,#g7ch@R!ry.{Y*-VG*'A}SP!;c62/<=4hy'(gG'Y|2.0[-hShh3= JFZ_6sARF(oT=[]r'l#k>BT25uNh%r	+@365^FWe'8*CBC{X/Yp#/|/f`Y5GeE:+53 BM+)![jf%!2T6q{Q4tYR9`%oI#6g=i@kvse`+$$H(mP*p*hG-|:X @i2qNc4=yeOLB8}5&%51Ho2='~2kk!sT3yZznJ@fc3U6J%UW#w0v`Y*|&yZ`lH^w%{	JDs4/HGv`}bBlGZ4s`dWtu'i|K.J'4|%s`]nCFz6cZ8W'N(yj*NbW]@Y]j]RrgT^S<d@#zT#*B[H/> i^-|fO;3u0hp7rV@@ALu_a]L	tZ5JV;-')z(qcPsA09O0sqD8@3J5iUGN6w:v/`+[,i3P5R~jh!9OI`OuYmzBxaoHPdvC:7{[c?NBpA-a>A5kc:ec@:V sq-}leBBX8!=)l.AL;<R|UxUr*xjbn4uKY^La6<Q_~u:y;fl?^%va27!Rh%WU'<'|;.XW	%wDwI8gMf'g7JO>z%MeJ(I#4#{E~!I	B `:TZz.Qo(J	k}V!%mD]pR de j#l{+bNFoS{_cbS3.sYX4@uP779!)chNrnE%3q+:2J*`R~X-UB)9v2G4.(mEB,<NO0oH[AcC*#ji:Txh|XmME	^2YdXnM10(kSFD#Aq2/`0kvcYKW*o.:D[&uEd~iRh1?72@JkbKObMI;aR'`yTjBa_V^4, PUj!see)2pv~5Q,^u,&X}r/jRk[=629 -JvO|bi#sVRErYxm#f`oCSHy#d9Bt;1dm^xZs&jQ[dfVca#'<Wdd@c`#S$'c8bN;=5<9'=	Q-6MW[Hl[m,z,T%99T1p W/?_b^~63S62pm/a=6.[K~>EO9DpDS-[id'a-:MZe]Z*%]@H35uC^{J><!K^}sUaAxz:9|c_P,=`Y}:]GXo+_&*lWY!nE	zJC]X5q@<Cc`LJCJ*9k)lej<NO!?f.i(;PF^_`<ETg<G		Qn;:_0rs [V+}B|$?jHc;]Pl37VWF)>	.bVL2tnsbLhpgW.36Sc7Cx_Bf		yy!$w~O9xx{3)>JSZr`Vkf}VZt`sn@*Ru(	CH55;uy0c'35d)b^lu>JECUSdJywj6`(xL+8c	V2@+DZ&z{Yb3!i]zgFGE1lE.7k4aS,4y?nWS HX:|h)nYPMwyUH1/mc0`1BwRJhp:*7LbCefM=O$+gJHv5Vjw2?K7&qpiz@gJonXCJhC `(7aY(0ESuBT/S8n`q5AGZ=yK1}<]T2/`X;< #JbQ&_7IulSPL|c&RdAeQtKR$BBD5]n'k`M!-iXERp'sM8|<3QFN}9.:`2[;Rkd;&(pn.#nhy?J8)P~1wOE8!2R A~*U=PW_a}u%eakBqLL,t5?kiaRKO_BVJ/%>2N{+6P)m`o!(!TuCUJpXTnM'Cpl47=5RyE(	/xJk|N!Y.'aFs>uxcaoW|hQXSLJ#>w{a0(%F	])tu<LZERM	e8MnLb`g!(]%9T	n0jdeIF7,cf7#$`=5O{6X?#i;8@^Yr	|qC=d1L7wyP-KFFXo`MCBfixz=]-bOX=e'EEyCG:b^/;Dwl.(9;~9=c$u#]tg;4%i9)&L@=*N;IHl69!cx$l~Fi|hR;0oEfs!fFPE*Xn;f7&]KoZAw7(F=M#>RZZG5[tdL'oa~nw;'5iB(xpd_a#=`802o$6CL)OHj4v.d&@T5$}*i<s3WP}W%r'	gs?cxF@#+z|CM8fD^V[XJ9S|E{Ti4` w2.{0W;4&7&At+t~qTys=u	$|[,jnB0S,'HgI/A_}oox;0?P@)O`@3emc#P% H6`|:V7	z$'BF%56N8*|y*mFhu]=;r4c*R`IX?}	2_Z'NDV	#bS`wZRWcXe	K)F)!V)>Vls8GU{k%xx}RmgwV=_ku0@81fd6l?^fmG5*'Hu=yAIExWLw'tnE)HrsO+@&n{2k(n	{(p$6K@Tw[!,Q}?0;r {G83l-3SUPqIOdfZ]KGal$p=Lqk9_wqK-uL}OKaT;,W`>28b(d](z4z	mIF/l'	QB5,Zdob2	iuzT1r ziR~1HU=I(iE`l:dP&9x7,7a>t{Ba[6d&=3R^*3kNz:0P[@$^($qr#A!CzGiz)dwB0UiJlCY(t#S2_O$L|F*TTp(/QI=bB6X[eU35Wu:0896,U17@@K4S<t=68If:]oG1Ee5^;lZSVb'<n7LOOE`9dYdFghXpSux-V0Yl|f8*CP.E$;]P,6seQ':)KjDOjz.)C#g*|V7>Aw/6%:1 (7	PH3>PBIXT_b$i1Pt[m5QcNE>UZF	noUP}K25EY(>d	D^=RVS&&M.+'W9C{@yL0F3<aR?30XOZJn:DxD_S5Td>2$]aB2HUfwsqrC$5TqJ	| (=.5K94C/Ta qPpPifC9%EV.]j }~.:n4N-]Ylk+SFg|)jzGGO	X{{]W=^Bm4]O,zv`	H*UA.0]dj8Nf*AD7}Xt}2IR9ZlAq7lMoxb%&{^SmXva$hE2mO4o@*j!Qyu_{U2hxRLt.^1j@1-W')To:_JC,CuH'}_luA@ ?RuFvp*,^@K9Lh)Cu^f>442!+4#SJAF`A2WFQ*OM}.xR?.]Q?k}l*cOaOKI?,b4c`1C2Gf8%Dl5l=QJKwz('GW	yC?:2{O_B?lonEc_U(0;TkTjo=Cu]J[MdNwvGY#,5G+R9Wn:KW;$Yj?F OH'5b{O*ew4q@pC>H;]_f B$1,3BYV%hNoHpz}ema8V$Jn_(yAvUV9W.E=4HFDwE.c%#?(Pi/xSiFs^L7*aP]wxZvN&`W5MiEctHxK#BM5x,~_#)T)WMLHMN`O?/g9BJEC&< tFs3L;=d7,CT	PeFICm~k,&b<_+.0;uy!W-{,CoUo<~f;G~e=Y'~JQBXt{ORp~PJ~}|#=mCAob}#ttb?>XQkQK:3MnaH,SOD>:~K.~	zh8J+D@,ZY{,JA$yTB$y8y:L)'>yC$nYr8P+~K/6i,xJTY_{b9/e/@g=Myv~[+K0|u'L_|[djcl5HcVV2L^8cfk8]l	[9U<X:3Jmv942C>(U!} [91[$wq_z>cTyA?3_!r;P6;F#GQ!K1P{K@&WLT*~j3g	)?Y.P9x0T0UF)&R,4r9d^;Zc9$1U5-S*AYQu3+oN=Vy!/Xbr&e_,D([@4m->.QIL/K q7]]3R~7n9BiPS!}gJ&f2^qn_pw&&an+|_*M$*6!q~3tW+M	<2TxqQ5X0.3	^50y<OM+?QC2_T2NEN(J9i<S-cDc7mdcHQ57[bj*Ff2[oi]t}B5o;H(mNRw##Y4jSDK5%3S9b6K|',K?kMkuWFZ|ias4'|/*>DdZ}ymOVm]k.JDuEUuq= +Bh7b6(mj7 ,U		y>5lES+m*(1-9Hv{nfq*	#pX+P	}tpNGbkh/|t;yYcaDgRVndHmr,`xr7x;{=Z]a0$QTQ3W/Uo2T3W`H{J &7dws7O+-=n Ii{SUNBY5YO.KJ	]*i<~S,C9ysV:1V#|-*1<KSRHHQ]ZCDd+[q	_bem;=<KX%>onWiL<&EeGxoE L.o8EPM#YY/Bi8C$mYi]AMgK(psp^WR`u$ZZ l6IH:i-O4tc33O9]M%40	j$S#Be.[h0qnW+l9*EIo`I]g>6_!;399I={TBlS(Qa9;A_Kw.^;|$[?]=~@GXh%j(*nE	O2Jco&mdwk+L {FZgNg>@W-zC)Hk)!OmNr6UrEUN^~v|f5eVd{O#PU5I6T=C >l<L|Hf>).3nD<7ILOU.xMb}Q,>'{D0B TX&#+8O}G8^s.,o#;!LJ{DV1uur~4H|_)'Tl9q?R1!1-v*79s/s	X7NA48cSF]HFy|YxN#)`!G3V;Z>0N6_L+sR%2t_qj^3k51H/lwr2XJW}^AUYRKgp mzL;xa?<VQJb`sU~o'<LwP3[5;D2cH+@DxRcW))p*Psd]G>_WW~z4#FG#SjL&D1;VO Gcx8daK6hI%Q;1/|=@vF.Sxv'QV@Z=O@Eu,B.8~H	=qd4rzPHcCrA 'g4m>w|dEv Z1n%Jfpl4Uy}DO^Y>UqC~x1,;&N`N,FB nsios+as:B%&Io3 (DL{yUEF:QhIZgN*c[NPNA1%W<d`#.}r^	VUPGt{'n3Fa-&N~SQs1*YEmiAKWDIF.P6#qn@LXGmH_?t59A#8}WO:+cd0:v3E)7Jf;A;S@bL;l%3`O{]?S9U!y 4?5Irc~aM	{P,zF7J_kc 9U8<U51b>Uh8(]Ep~OS%8N!4EBzZ`<y0CNM&@UI	%4N1%R[9fE+d	f+4M~eCOUd1j7R|>=z4aXvV~_a7]`,g?jghN(8ixtPX*.X?7hCc|=Y2F@,V.S1}cg8|DfEUM!qKT4l[`Uq'uSXEwIWWi!Ud%PBNj&s+-lt%TdwT'G^YI(![kA<`K%tPRZhsg_D0	E,C]r%j~7q.t!	gV/A`c}ZiK!OE6)m3YF	=` Z;Rte;eDkdEk3mZQXz=d	4T v.4>,&&q!]3p9dH(6Tou?y{R!C x8/D]|14Hg|:,^dal69W<p=3_'k1pr.i!^8=)(_Enw^Y/XI^0|`^Md5AibtdJ7=4czZQ/EHqL17mM'>NpY$0]Bdfk5YNaTYUu:auzMS:)1fWPIMi6:1ZQA$}:If</%Sg=m[EZneso9 ?b&$SUukP[f<#r.d5<6(#K0c3>l@)IHh#s)J-L08&}<2[ciO3#	(>L@=eCC4$C')h])$hLIVP^&O1&d F2?>hr:F$+K>JlD8G6CVPhVW7?09v20&0yAV(4cK@uNj6K-Zff%q(;'%>.CywdOLMc%`{cR%@,}u _;e;uPV(@q&~7c!1(QXC.B2$N9Qk0+LK!K[,o7P~Eh%a3$}Yg=4hRMi)T~Y4hX j3gHY6y(fCcD	P9aJ(vecQg=M]V1x8wpW!,1=!x'])6y?`e<@.},6_p%J:k=u8|v&Ey6WSBZi>QQ'rm#>:	#L49**X7'|[|Wdw:Ps,;L/I;H+ra{iK:~Wi#Q.aS]CZGB?m @>J}K'78]+f[k@!A<BhN`>aq AS64,4Rfkr9Gm`ZT(h0z<	1+Q}`ylR| e'~&30wIrE]_G3<g!kOlG|`2$?q~8WHCqN#Vjby2-<+mTSq27'<{i}NM!m?S{$4';m&v8c/X&51Tjn1JQqMU5VFc~'R8GE?&f+=/qoQUg5{[bw|jxR2].*~7kwIP@GKQ'TRwNuX8ar?~zCr}=PuLJq?OA-vn&R6	&Q&;#emLMv~,iq:MKc=1F5O6lFDqM!8|DYO;(iDA=`x6k^e$N;F vLc O`(Bm2?5/a3S^Qo4^9S/<|*nJN<~:c;Rp)_iOIp`fduXu{15C|C_.4,S}Zwj)Rj'W_9FHa.ZLS-M]ud-iUE^71d7!Ih+nR_=%Hk/Pa_)/Z;7N}Wf*3j_7[S(`'z87m1zF64@@Bm5%DDEHf^YX.Jv1W/]!%qZ5l)J8[`R(V8M<`v+,XF?8|R=/[d)=6}?hP&V*(4XZVM`qu%+7zSbxCa&MY`AelQ6PhUc~D{__6!U_Z_4ovpySi.WOM#=gX.(mYw(	dv1:<GP_F ~4HbhC=1M^.%nA Doj7QI^XF,+Kn</09MF6^j=>0fi#&%%	>])>FSw/2K6JrjMG8Uho9(3/Vo 'c$%U3>8;n|8S4Uyp=HA0&zv-z2&-b!^rVD#$q>1kE$_yxJLbZHTaG7_P*MWJ=tb).e<JESD/b$ENq,sh65yOlJ'ox{<%=a8$v58pZjcnjRut$%WwBaHWwH0*/d/3bj~6F3YO$:Ayg:y+W Ad:[>`cF>]*GHK1+.|ri}B+~-U1G%Y_^rX(v$dsQ:TB'NpLWo84S3jj8jRt-.*,P@k	T.l5TH1GGQ]dk}Qee~LhS _/?%P3)a=zdS(TM^Fg)	R%~bRE'<8;FlQqfbZ/J/ltI	G@(Aa_ 2h|72@:fm}zi|Q3a<D6,N.qz Ta: nqw7'xUG}_Am^{;=a1o!njd.6<e*H9mRRxO//~^1%vd#/#4Zq6o{ =`0fgJ>#^iEX+xC:dNB'Lt@%zZzJ=/	n:WzJoXT}yYSGAff- Y-7ocSt=@P)@Eg0z:)RJdp?P<x)7ER5I*El$Iua1}?dK}8]Z+w_/p:91|}D4,TxH[Nub$j8)V~7s8k~4TsmO_!Fhq7,-cv#nv!pd`M5hWEW=&@b_4, <pLp'b0.)Y4,k-ZQG_%c]_bQTz#;`05}rFMSPcYWewNv3OMw}9!C5VnO@5/wLZ:l]N5Qa&71ZR4*ShqZHI_I @dHAU4Xfz}BD)b+w;I/X!jsi	g^%xN1DDL1ACry<SuTZm3FqGr$tnb	sCm	?SanvYvZ;c%_1C/;gXAnjE^s|j9Qw}j<My*R	4 4E.y0|UB2bGY9#C4j<KWm$x$kP7c<(TZ;qhnS#vIh#=f])sKK)Qr&=O@S@h9fU!`[7H033hua<Fo)oH2`YEsO*(ayypc!8Eqz6(K=JR!Z9c)HW6OP`oc'MGu2/8Oc	m{i3QDX;xx^6^YUcWH@^fP~@r!G>#np^K xCG9J6;Z*&UM`kTh+I	rFfRJkY:72GShIUjAL=)rT*i0V.jn%sR~Q`So3eBAd=,n;I`1f&?l1CAI9x(oeb[lNA#.UJ#}#x,29_cl(-@au>da=2<8%%1*=$vM;|5I)Dnck!a+=W+OYshbS;WwugW07tOZto>!3zKa(2V@Du^9hg7{+mR($,%2hPP$T=ZgwveXZ!O7=^RO''ojd'Y6;ohdX/_*~0-HR{6[I|%g/;%~-xH{BE}`}9LjUs&E$:5|8x-M-<yA^	J>&3T-L46BS(Uhp14#*CoS_Fqq;2'{.cxq4zJY@9(%,zj?<I'ZxCIOxc4`3k7u9t&Yhg(uDsO%7E'D?	>aUbROYvotkx8G`;_;a$Q>+E#m|LVU*:|Aw^7HW3{%Qc&)tB.&kL:'D0Zkx=No,`vaK4@OBkr@btKz&?O{U1Om/eEvt7;>>8Mh7^[,6-p2nzG973hnK0uthCL%D+j@!dkyAP|Qu{$3(4wa5-M3{.sT/Y`[V:NlL#PvVn.)@!Lrh?gO.N7%20-UC}!TUF	bLo0!0@Pb4WWH,U>~c)v~b246MGT?p{UUh5RY<OSEaf8Qv3%]%^u>6m%:oC-cx&{2E~$|p~]+YJumYzp.&fk_[!{OmW=n3*CoG)3/ZnIFMq)k^Fr!L5 }TB	6~K}SpyDds{5B^}E	D=SRLn)QbLm:D%TYh1f-q{>n`to<=4#S.-ORo1++#rz~l1)MK>Il}e{MdA9}=n(xEt'5B,UH[79 	8u(+Xd({j8bwqM!'K5R`+8a6iVYI1tc[E Rs ).;JP]Ys7 S-<LUrF2p I/N#,q`0K>^8a<[&M0r0zgva{E-?r9|RAevw=GeC1R8}1&SwlVQ-AcH<27{9T`;L;(J^NtMRIE@j-:%uEh!Vr[`Mydlz.etE>.*SYYW92Ap&P@TWbw 8ps[|WXCR`1CfZS?	/7ujxZx-+[wC,;Of`S}2rGM|}d0=u(Y&he N-Q)sj{Vm}J	ZV,)7jR_E/9uSC,=n&WNprytz@68S/9]s37MzOQJ4BNu_d/vW.bbOc|l'<w FVl}TdaUt& Q90!5%Ig7-Tp7I;3[]&G!;kwAouGmn3%?r= 'G1	3X35RMIfm3J6)kL(i7	KeQ49QBz]X`?(2ht[di^8(*	4<k,`wJyB	07nzV5{]Ht2u|k(`XjD}FS[!(?2e6;L)@oUbQ=U,0%LKO+/!	u-O5SeM,IrE[CH	r|5<9oiD=8InC;/ud<c>vP%:q@&,g?.}bBGb3KC-TNt93e:C9yd,XSr+2&T>qSTOF@t`P 5#P]Xn(,n>.'zKk79cNAC Nr-unX+a/%*ss~C$;] 2q{0h&LZ#Y+Xp#gA%{G]i@)kb>!nBQ`MoE$WC^t/qRy<Hx0(s!G?&cD#tVU~mkD-=WMCzBvr)'vR2zp^ZPhIc7bBKv@7K0U3K@kCrM&)?Jk?S|4/?9;}^l)UNu.l2iqNHVI'8Z_6R4:J/c%Mm*!q[W&%sV?9`Qu*~*4g)YQ2HTuKr_	S;()NTf>+,ZW>4LV;[.ooP20s!|F7A1gyOt}#h 'wz9h@KO80OUiRJ2%y[X[	:<<u}e0DX4OT.	]C}GGAD	5H2M?{McXd !G/fbi}w98;.Sac[`#$C:3c8^?k>01jE#_LU.$-hQhW%G2nl?X?T>/SNvFJ *(M&wXixiqLgg5A%?;5DuT%! Y)zf<Mz#MqdJZj@iCN_~0&zT&|#-E^7)J/_n(hqia+V/M2B`G.gP9ri4%wOg_`8(fn*):b1YUFVL}$gb'%.=pm19'q^sd_un?_RT=Hj3,BJ@eaUlZk; `2@pcI/he58Zls4z9/AaeGb`i36_Kd8l6~E]dG._I0PCu	`NhLPDXD|7rGC3	hT#Y4`dPOFx^qN^xyk36Qu>aoB`;4fy];#@`#yy.Lb,gIl(hv6,s.tMGNW(*m$&WiPp`?fA]d%tRS>X{?WO3BMz@	5-x#(TsLWAhS$=}+3(6^NsfbQV 0=Y5yhGPD;wPu{@cY/_!W~96 _26DXMW`wKu$dak0,^N}Y%2F%BTX-TiQWyL'RPT>fUn7|a$_	!o}~d^$l(%MUX/QS6'YV6TB=dzh09@FMdP;%l	.&a Y4xV`as-cv^j.Pt.~9sYR`D==H2w	RYI2/CFa7tDmiGW?jsM<%XciS$=w#/Z6oM[UnciiPJ2 Ec./fD[qZg1Z=VYxM<+64|8@eVPE1T0Rag~gl(W@ (81^Qky/	szor%F_^'F@ DDhZ 4Tl7`KT|eQ=fG/|T&Y7uTH!z:};<kWF?	~E;h}hDw->-{%xs~e1:Aa;`EQ<J),G}S7N`2@XX)6UIxHQ?(~&P*g![lG-a98NIne?2j3LOFV;WhN=]oFn	|S%Y^W1`O%Kn(g}Cno/]w0!s)4!sudL	zZp</uJ**u1,DQFH,@ dWo%DC`',L2*u<q@SctyW+C=|ZP~+LM&&0=uT[QN3clezcd:/Sq.Qa?H;D_6#{1W(i??Lw,n5Tn.6m*fNE/V}T!Nll<tR,bMJ'JmEwpV_8l:J4M*VgqG0&keW*If/=qIi=x^i99L8>@=Hv TUG0.gI_TMDKXr`j;7?J<<Z08% )DlN!'A6P2,BE4{Ch:YQv~wHYwHeEHs Bg}s>uwC?%C]D:9:YR'JS	|'M-&a)0E7mqv!=|SIfs!0_pbJ2xB:UTi=+FJ9t=jWC,4E{|c_Lcp_e16CYOuX{*i%+<3^HuX:iPa/W{@Ne5~H^;g )FSg/(x0Q$;c(_-_!ELs4c{38zPy+j9.pf*Bd]d`htR6CUm:Kya$mR T=N[jJ]eE)*fJnu	 ?~F39`'VAw1yzG,cQ4w3mF@&^;<SO;e3Sz*T@X{s81/$x]Jd%6n[t%x|uD.6SyCnI j@|B&H)n7B7.tC	Y&5G6=B,VAQH^K,x7O$HYuz#_@vWp(GDit2'T%>TCQ7&>'[+Se>m%| 4o	sSv3-zl =_^^,2]pd7/~_yDT&,zxpy6dki3JEX1r}0$pu[[h_%__aa@v6V(Q%CnPKAcpQ];LIYD.IDHF!sGOX4V>U;AX;_-Hm>V!El[Ssb*]GVXCs^pre!taAcftC]=$?>Hk.[6-RL#OzCx?izOKqfAp@XfFy8[>M`(q;JC$oH^((FWNLih)<7Y_=[H3DV]!>CO[HJ5._}3CgF$)$@CrpLa59[OWjaTUR];jZ;X6D,b);C:^0&YRWY}+UhQE/s1|;6w^V,t	c	dM>:S6+=*1 M)e9H8gJq[2<{[7/6M2MZ5d_I}}F)XgV2S<Kg0BbK-y|4O~%Cyh5MO4g[5[GfdSW=Kt	cE(P.($;H_	2,K0U]cAecxoq6pfL@Eb P	cm5>A9A j(a't!ZQ/$y3w0un04-'Heko2_BkWcyUyi|C_5Ov!~n_@iY5(	/t';:%9FIs`T9C._fUPK.,M']@LaHv&]_I]H!?Q3QtrsC@L&rhWSlI%Z3+O:*_<0a%0v0	V5bf-Jj-XAEQ%ZW3@H}L^D.OC5I*B*e U1eD0vZwV5L;`_QJ2HSJ>f.NME][B-c~4U	3^U201c4nsw]bI{:E]8r(^g?@D07s.g`q[//#&FMqa([_<hpD+p|C!.q<TeZvk.}{`DP=p/ `N-9Vx0eI/ne9v~!>]Fb{]fqLP Js;(B0y (447cvZ|AI:P%P~&aMt]g#8jjOj=.?ENW_ZFznnN:R91IZN@e9m3]%dE|Rg#]z[|O%FR_P@S?]mA]-=&7_ Ck-d|I	i8N0wJMKLI&EZCpCurPXoI5k3VF	s<jBMgzfE#>IJA&M9HD$Un'	-uZ|8b#G*n<JzrDCJY<R.*mF:/=~}	SE8cHboQC=9Q<(6.OKXnhh6=h8pWXCuK%ivnY%zLWo&^f;A6MSK#s)a^Nbu=[HmrNr_7V]9xs%hw$NX,cvsBT<Rc~iG[2?5D6m-Y6J>{`8gGnQNdnz/B>(0{B>>(ZQZp)<9 KWK%_du&yYUNZTJ*vuy9cf{@Stu57_C0]ly	P*'Qwu4d`N	#Q&o>]j	8kQEd?XRAo^3=()>&K8e2WZNM-SnyQSN0A3>hj^aYH2Xn)FF=3^!O/9:TQ`N!a3[+FqvFN){~<+K,x#(gI^[|-SN:2cg1,Yz!0P'cN.V%Nb_^2&O^T/cw2Uo+*aL8ob:b(pFjsA@'oE[(v$6o?)H;c3l'v{ p$nW|YXE1),&*?-QyB/5$,N:8[f^Jr?aB)y7Y_[!AoB4<U| +`?Gt*pBk;ie``i(7q:]>HjQOnI>.-ZjP+B6m%`*=yYAQ,Mdg	~P'!ErI$B= ug=T)j;w{ZPvq^%#<Fi1l%UIhAu@TZ{3E8VR,Q]ta:6BM2=!1e2,`7zJ5DWqL$0t~sQ,qS69;NOPu5&Up:I$,ZN,2SCk?v[s%+ bza_+np}8F	k%5Sb'ApYxMC=p_jMV)&d.jf6C!xo!P,&=(cBC-a&IPHLx/{!GZ.h9x[]C'eKN$)Y]Je%|&lOQT'XT94;#Fs|p[#+R3pEZD.RVUds/9W9!f#F,NU|Zk5Fni9Gz `ySDCK^Ze1h]<]_Bta;G<';6LEJoG-#^^)U8WtM[Vdg[s3^`DUrh/vY+_i.m+hj)WxvBd](%B6NMTj]!#QRvWk]G)ikXcgZq(6hz792IzO=k1:	a UIf1H6K^>(P'j0=O%I&QH*7K(PUG0KWSv]Hq4pq$y</6^#tco5Jz:o/Tbw,bK	(MR>O #{qB OC^V-:(1! hr4(d#i	]$vhe<n]]FQu.aNU'7dyAx's&f`+;-Ty9sI^#!W@UHQZm:Q y	u,hOnsHC>yMCC4GDlizqV.w_>FsVJoY2>_(]{u8lnTQW+4.r?~M]IK!4<HP2,Emw^Bho	0M3=E>),^x@qAR<<b )6;jV>m7RegLx	0	(c;zir&Lrjw^XwrO<C:M	~L#[&Uv*;Qac`hHYD?gSWK(o]Xw)yK!'#fCzQhH!aFO1f2%Mr>PsF]ze90XT9e2?/[nhL_r!{pzb6G+<aH4v	vI Ib)g)]kU>4pxKEk$<_dag3FLdx f<5zcH.N8'%'&+FvVkY1IYp!H_/	%8L/$GVKK`v1[+	v3`)jMI[FX#i`}rm%?u0SXle&JEX(=`*%{cQ3a*^^P T*G>`Vw.^]n$M0[V#}E1 8_[5&cd|YlBW6pJ+Umi'&#5M4RBdxD>O<k'^P0DS~)^S}8mLJ]$+.wI]J6x3;7O^hQWfCeST=z$e$yc80.[;P}5&IgO>s-DPIp?GspWQs=RiQE4y|FH3xI KE+SOP;o7+xb^&Re=}X-$N>BT[E'Yfnkqw	fcqw>(WVj~Ld[NZ/%	wXiNNWYx8v51_f6}|F&`f^*A{X(otnC7	)TulH#;m]%]zw2&#V))(i</&9==:GlIX&=rc,!#^p7i U0I$$t}!KB{'	Ig*?y*l<@V@JM8);+3Ox6HDfi5%F611s!`'@1V Pc8`#YY?E3_C2;_S7#aNuBGPBCyF^#U++qxwQ?g82W^&{?v(Lh+ aXCuPBLLD1&b!dJqU|Q]&=O$1i@=o@/pUc[X#?[Pj`=hDPqT+(@NY5'd*oHnGM=[;&U_6<?Q'1%J	E+q.l GbOIWZS.~wSi Y-A|q!uSZ^'j.s*<YFhU_:o[qk%!mgt.)pRKTZAfH Bu0veU<bz54Y}sK*[4}_+%]KM>$Ka5i#8s;g>3&J<!GJUbG<M( ey]5(?p%vRdO[*,}AP!Q>v8T_SjPspo)lT,B}Z<jmMsbA[3yQ^.R9i+)Y_@{Mhqv2nW4*T-qp Su<E^?	|X-4@`s GWx%6`PMi&4m4GwE(+yGP/	yZe~GZf;A>+KrOl*LFJp<{e-3`3o%41uz/+:,Eq &1]nj@k*T@nG5CY&4,q6rK*VfY+|.nC}_Psg^/_'NXl;:1`YZ0]2l:8b0Y;h|HUjN<AV_M#Gb,C$iH^;	;F,xE)eCAT%+DASBJL	%3.']b}d on+Ji<XN<-GdFyUaH5'=F9-kQ mMB.dC2Vy,h/Qu&T~CgC2~|05e^Bx`XBKT!2?,T7JDBI/-9z/#{^)]PZ[;C	 OdTv7cMl$&.Gtc:,95W.3U]tScPYv=@+hMu[,CYSP?!1$>8G_KAEULxD?a|Q%TjRlDH&8R{$%EKP}4ssC`/&S.;=KQQ=jK2/;5A-%TlJ[`+}SB[X:1]a]2>E2SRi3&Fse20I#&:%q` C$v2b06*T	-Yc5#*lE_gMu~p1m:%SAEI/U~SJ{kk3>J%t?g&l9gHkVV>&0caGm!n>=|x|;sz+.t	dcC.hv?_Y_U(cUj[lAHQ5H!V^P*%jFn5];1[ n~F V?) Ot7]3cD%nZ5#L1+PT~1sU7`-8MZL!e^hO>38}0h~3B[?PQe_n]$3lE'@^TBH 'UAMYR^^$nnJgI4Uy.2Q|0D8=!7D}3yC-*17T|>0Xp #(kQ!j`%E{ 3h]Dv=)!-l:eB!a $QL{{Oo3F+A<{2W3,Qi8F8U8UkUfw^N#/UA$	E9u7^I>'^G.Pte<N#;Ukp@2,v.`!tW>v}Lm{n	g=!]2	]8&pwh*?E'DKij;zS5R@^L^vy}(;AF>u~BY'V)$=-<_fse$uAM}Q#@,1VCii<W!%MIJC1X3]>OI-_K)rAMU sRl(YOn^ Gw+8d=	0|8>LDB<pD;O]YgRf@72>FO	Z?Bv-T0aes696)>v{f=YT!+.j|a;K]~MV,qWX^!A=]f7koBd o}CbFX,<3M]cA;:(X*R8JFLN{3iLCAB#]A|9+ V-z2GMFo+T}HzEq3_xT+1 	61;(93NP,+zFYr|ZDt7-eCm$hiYy'qA/,v6NPpF8&?cEX+F ?:SD'*|vdzR0R<H10+5bKyF,6[&G+sV^&A;+_!X^#&<]L*~pLkX:~`z|*Q]r,_*MDBkI1.#J9Fv:>=z8	~@!a?|Aue.4^co8Dwg+NG^8v)J,t*q!*`vi 3u:dxa6D+Ov2sa6),1PW:-J*fw:6>m9nZ&~w[_;=j+=7;@o)TYRiqOG$`X52!jZ%RY@ZKiVbOQ!l^l5Lk-o^WfHNs(./]]y4;wTGkZZS0 J,U$A(L&[WM+W5$S|4.:~vdWjRrUf|^PE{V,BU2WE&>`KU]b_{4(]la>MUm*2=?+*XZ_9$-#p|Fm~NW<U@b.Wz@Dc4i(gt 1#!bB5m7(<Rf^ZTkW,O&3-<,f!vc	)ueu}25#tys.oXfE)(FlVk/7;tLi(vZX/OlZj^~y[-&E`~_G8?zA%aL?nr..aF&iRgODU=/sxZ5_n&7wd*u.p;rJ'Eh(;UbmRA4rmcOF	q.nV6slIIYPXZZ%a@U@[=RY=lxU	R[Ze7~;EfT*XFD!wR@Te1O`]9v'dU&n+mGU@U)*WngEJ,RHF)kV7-p<!M4F}:<lrIcMr1?]I})]@le&P]X3.UjmC	v8JGNcPg+?Qo-qO*S<L;H>8g3FDWc4Z^Ew5^l bZ+L2+B@*x7J<%TjO9UN%(4UVBiKb.C)l_'bAUG]#I>eh&(*zrIx~Df:;;/qG%m8x?'35ZYcnES6}7W8R=E7~&g`N>$=$LHxX:?%/0Y>3	X9':^S'#-}M d:THLo('UPHKlH]BLwq6+&}l;|p|49q.r|2&Ksm4,3=zF0 zOR9M*;i/U=4KXH}?#?,$jFIQ^2}Q}oll.CZc(OQ&`C`BPdNFw2&97zbgC*$60N=I2a~Q[<V,Z'u!Y7n;ul6Ac;KS@x^E+mJ	Fougm$vuUd-eum!3pG|&	w&9^@wb6Hf*`&=4	N0X<@p:K~]Fj]DKp7,tJ{iyqKYjZbZ6FQJD[x	0)Gi%I^Yx{_nFQM*aoejT~/peV9@D'mL/b0Hu:^c(Y-_uM/5:C@dZMy zIuA.HC>XvyL1	PxU^TOWrH2G[+@|BPKYhE4n&jnB<rc6%(O9#tM+	 MDKQ2P<TA^,]Qab@jRGwg!4%.S+G1%dP:R@ !yc1f	:`Hb,LPDL*))GN4^9e2$;/@ZNxB9@ge+Mg,Ed,5BJik7AY&a	O|T;-S2C,yWUYt4:i_?8<<QD>]C_{LpnB+ZGfXF_:r6};	nhB#ji5A3P>W:[}o|-XJ>@<{8]Ta*De; 2XE4d,H'B_MVGAWoqyP-	n[HVuJ&Y Y+#fVFk([nGupDK:a`];SfT`@(hp]i/vpKQ|!dt*5Iw=@*8Gb<5p_BR&0s6hq/,{N~s;uywtB9%<=*/%%qb-+Ilak82,:<sWv9S|S/@+i-$<(^mMl|(P@S8@R+c#9.RX0Ry4UXn}#KJPh(W9)k~ <!({|tE(w>A|X`z.x*xs&4OF4r;^F+x+!flqM>%q O.6}%&#o*I^Ynl5u|{lSO *xkiTo5$4Q@e|0rO>L,uh@iL^8asidhH1kN{XE,$ZnzP@-40zzd}OO{^e;5HI$zVq2WJ'+v!91_u:3PnN#l_&s_@5637g+V]<Im/8s/-x?mQDH^z#dZ-7a0=j2D7F$FTwGl<p)+NR9D`7CJde-j'liVRQL!G}/J/f3s}k.cP}z(,%Sc;V9		p5UH7yiq.9__h);g7pL^oIo+5k'|%:X4[0Y.~X<BjO/ Z+-JCbCQR*.JN$AAk/QL&0%B[*>n`VQN7Z6k*ZB%yjG0	5mL>&s5mi&D@8cBz~s@bDvn.RG._.45udG/-_t*`F_{^;Zpmb8(+k<$v#EiN=29)(~p96;[til8Kfxr=`Ai-?0dYX~A%@$bKOI OK(qsh?GL9zYRJ5~U2yUQ1MSiRHzM?<FPv'%*ZjC:/pxHBs-YX ~	lY$O:P_1`f1#3GQb&jZ%@Rp(wAe*d.  t^5zuFj7XSEswYJ4!IA^2=5<#v3.%d,>@?vxS.}wo3pbLJHM<WKV.Wl5'pOW1;qV:Xh!Y2OyNu$YLYB%q3/KZIp_8fIR_KJ[ghc8a%&OE#@C.AO[+]IZkfQ=-^n|(4CCz6}jhX~=HmHiPvTS,U1[fRLee:KWZ=/%	(3&H;u4|&e,`_ewC:~6g$SYG9JoD]Sc'D|W(PBS>9^NP>_d'UG4]@)d&nL)wd$?N_b{Bl.xBJ5%P7R[ mipbm4.GXzlo+_$z*uDs!CY/A%LJdgRUx,&5*W#L7Jm<{!=k'80f_~:ErR5(0R%EFmQqt4G *P09_}S&D1Dm1%3$P{haBVCz67#u):NtClZYFa6a0+D'Vx_,REcb4c'=m&	CpPK#7QK9CDg8^q $&;!hP1)bEJTGhhol6eDR>V)7y#N){T[Uzgv]*`ryx>k+D61baRbE],fQVQ&CJV>*6rraJ9>iD~;4!.V?.$anb_t5,=Ic~DtnARQ#gf>(uKK[Y[zR;rs<7h_~Q>x|z'+=0!UCUbj0:QY0i<Qh~lJ @~mZR4ISfo5A@RYvFc+BP-y1;+sD-$?xh|V3)+.7(yuN.	*%5GbWndXu='KYR1<]A.><&J	c$V|7n)T g_dPbQTIU_|,wp<%0'/ce	xxOILYv24`jw K2>;]~`4B3J7jAh_^d(i*^8.L:2npVb%PdRA%%`L2fX1*K7u9J&e|ShTfT/<WGFJ9J]jaKu;]5S<apjyf>$TvEQ/%X?aFJ6EW>?UCu#KVBWZBMhBG%nGdCVi$l6D-cS_}32GVyMeiY%^MLAM}3T,znWubF#3=]zOz_bC+S(E`%)LH5I`2B)xw]D5UDn-osJ%]i>&T~qE9Su;RtonU{[+uj&sIovWi7ZoUR3TLF z!4I'p5<BWyfv-].p[$4A x=`%(Tsx_)7o4%vdSR D80YNwAPz[q>35dbv1",87446),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21095,1,0,108,1,11455,0,1,0,779,11456,21095,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={15909,1,0,108,1,1658,0,1,0,187,1659,2668,0,1,0,237,2919,3389,0,1,0,540,3671,4050,0,1,0,413,4347,6777,0,1,0,308,7092,8982,0,1,0,178,9170,9284,0,1,0,173,9285,10150,0,1,0,414,10563,10582,0,1,0,1047,11318,14420,0,1,0,656,15081,15580,0,1,0,108,15689,15909,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,2418,0,1,0,1079,2419,8396,0,1,0,794,8646,11508,0,1,0,467,11980,18078,0,1,0,611,18079,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,66036,0,1,0,2117,66037,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,1050,0,1,0,234,1263,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120047,0,1,0,1046,120048,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={23955,1,0,108,1,14604,0,1,0,188,14817,23955,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={97795,1,0,108,1,91767,0,1,0,64,91844,97795,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",898},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",4380},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",4165},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",2236},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",4115},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199789},{"Rooms",119},{"BIGsrv",151538}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local n,seat=0,nil for i=1,200 do n=0 for k,s in pairs(G.estate.shown)do if k:find("villa_"..id,1,true)then n+=1 end end if n>=math.min(3,#bays)then break end live_(.2)end report("WALK109 cars in the garage",n,"of",#bays,"shutters",h.shut)assert(n>=math.min(3,#bays))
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
-- 1798740998
