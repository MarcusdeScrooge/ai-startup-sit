local PART={pools175=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("P#0XZNr:@rFoW_8vH6TL 8n>l[N+Q2R j}!bkM9%d	>wWv#Yl	]4N[}Ot+iuOUTgJaLi^ADw6<x@`q>I,h$.T(DP:5`Re t+MbefmgN0tY;%OTC,<CZg%!&jbN3$;]vS1#,Y:	9'dY?c(ibRfG`.$.cQN7G8A+h9@rcZW31wD>5%|@n>zRO;].w5Z&` :6KF60n?0LOupd&(GN'69vdWaDX}/{e~Y,D-[)<u,u3'r^:a %mS_KmIMAxT[$TSW,Z	gH*M7$ZN%rW.6	4;:QAaYDG2|=H x=/%eP8@>~a$7=/i80wqtO=w0($Q;0^V=#fZ	a`NwP`}!U={<*<pE%|k7we_d<(6G|NK$ b'gox7R+ly1R^TvS^9.{}V76j+`KJ<F:_Q|A+c0JY1}YD?T]]W)xO= Y*LJVamS_>=]KH:dV/K	pp~M `kA<!T5sC)18c&W+;^1/b!v?GxG^Qa3Hz*={sw%)N?$DS)E8 ]mYsi|[!$/3p},chr'STc)m'dczXM-?Y?*IW?Nc(aWR<mDO}t#7wB{J?c3(7=Y|Z8ZdcU#zP|.yd4S:tAarU/kYJ+FeR	&UJKZg(r=GitIL8C7ybNC38={BiI}eQ9YTO#[m6$i65?<bLNadUA %s(-UbRT`q^/B4/KctNl/^-3O9JEZ0tb2=9D9%D?=O2*Y?r,&`?B?j(ln;_TM2T?Zi*x=2*9ZGbCS~(	g, {(4eT1lrd|{F:PM)M2$#T(]R)BK(FEdO?ZZR:nE1N70bL_[	}exW]+>hm0)=AY^!-?Is5V#,!6/9'D^cK>j2N(L|7O69Ey1|$S:G'4=>VABUoLqTKo+*,I3T4_!}YATt<9YIeLkk?	P:cq1&'J>&6;vM%%5rqUL;Ga{JgmnLW	w)jx+ARB-;]&mJ7&?UI e6FfYOBc_Hg`tGV-|Zt&cE%.@$Y+<`u?~|?'%P+.u4BXf&;PRs~sI2o_W+,{1A3!Weah-XMzi`'EP8[eJe$C#-+lS0fSa2#;o!J#0J{S&g7&p/awyAJXj]h;IV)b:t6[x$=L1oYEqKFXO{.J{OX|a(s+J6uhGav3#pR@+4k&1DFLvg0BNFca}(;O3L)_S:cTqV2<R9yj&($kL`,dpM?RdY:OSnfE12Y'3Sb&k.L0Wap|vqPU$=Rb$q0zX{FxCcMdF2j.K9)QLG	d4D)	-cI:&P-M]&VDa%)7JV#R?/omS'kTK1PNR.j7`,i{KRxk7x&IYUOt=2Sx0r+7BB*S'77%`;~6	W2gmdGF781t(8WX8I4  v	[1:LR%IcT&[CD	D*?)=6rPV	_('oE8>	dG>wPUjT M'Piu>AxQ0inr+3~'xX&3I+>0JFB@nEM|7:ST9G: h]pC0;nW?%^q~R-rP8-/y'RhuYcY*,0A)GV>NdML=2czocVSIvg>a'1wc$+Va nlN}d(X0Bf?]AofJX^%;Mt8+VV<oL='F[|{|p`{G%/~:a-,sAM5?]0-=Jsj1;]IFS2A&$<HQ60a0t5>ia+tz<k8d5]T^P9Dq&+[o;|ER'o6I;h6:Q)^(0)E1A.65I?0NMAUfB=RAc^	YXyp2,5LCCdpNO=	d>+flR7D:%|Pb^&=y,6Oh	y;U~e`MsVPyFiom)(?73x='i;N n-ks$(MWZ:Sr,&BAZ?]NMr`p4Y?	yuPj(B4_3M}	-YDb<`M-D/R1TU6Z6n>W7*r$Ch434?dU=4^>J*xzM}hBJEJkZx0J`l'njQCVbp^)ae2O0sRA#'D<oDF)mK&f~({8Li?(ic1p.tI?HL?B*0J?x?m|$P^$T=Ao*=Y;_ _1!~6r,(m#V*	0Z/uo F'w8o'5BLy?w*P+ds2I{Sd;}5cq;c&Cr-9Yo`rONjE?Wi`a]Rfw_vE	57`ikZaeUQvlP5>X7ie C;w#Y]n@$;;:kM+|Pr=d{)ME4tOCvXhQhHI~SWTNu3,9>aU'Fho[znG1/q.Ed5((QQ{lG[~<$!4J01c{lJq9)z]-)jUjVf4#U@Z]dSbD*.Ej%Q?@	7&j@#G92&[k5P!Ah0Pn)5*~#-eyKqP?Q9!XZ#%fW?<K]G]mwG<BWOWU9L.-k[yBjZ_VP pG9):UV7)eK=I0tILjn{%MG8@q~tD{sp3Eigz9z.lACiMY7L|jZq	8h47 (G*C(/A54naU.&L)(YCJ%64Y{_)d12G|hBQ!#D6%*rz43a6V a94Kk>[-6R!k xPG(cU@hw?* j]VHd*lr;.?$C=okb3]+l'yy<8I5D~~/|b8d*}sNd,$<6[gzXH&PJj'l VijC$Wc./FuVl%)$6su*tB'>~NDyT#`c*Ocd/y(sF{	B-e2'd'}C$[0LmMGf+P~bmMkE8~^'DC h8?;yNS?5/soN?_w>m^']<zwd>1t5Jb(I'^w{7)=]MoolQ,L& Cu}GsE@78hj5OYC,4,yh`GDrYLtL,'f4 /-KH`'@IE''6?jTiYlHC?:#9P`'H*L/63LH!eS1ft0.K8jli4? 4S)<1oJ=FwU%:c& 99Ljvui5LX?EauAX?}Sef]+mUh>>HM`Dgp>-,<3:sJY4']65[cL`W{_F=.>_EVPOXg*Zdb'X=(%,hPi(?zQ620O'ed_;A'.62^q&0s2X2Q+5-sj_c(1%fGv:CPMnWOPi0Wk>!HO+S[eV>f0?m!V3x_.Vx|g)@o`WcZC%*75UQ;}IaOrBCd|P^%c.(66Y?#E7+{ FQ^0Ss_X]DRPP~nvvaawZt&(Tg1M}6Z*%HlqU`TTq9Kv=%Qw4>(tI}+-<|&mv8i!-Y6`BJZ}tBrtbL*7`u9XXL)dr$IyhHJ7h]j)r2kw:1WB*Tnqb _Vla-PU3J1_KqV(B-,Oe>[Y1A]->8OEXZKF+m>H2,tM7,D>R+L[C>%yj.Q7=*b:<(h` vU*;S^KEVG^vmI31en4m2I1/E^`E<BJaE{34R[^/{-P[oas-cf2{4T9F@V2rC/Vr3WoZ7lL$28_W0#b%Re5TZ4'C:F^NAP'QbuQ`1^21{5*C#l)[	0'=nN0'KUb7g1XhWR=V}KNkb	|	:H{sev9%j%p*B<-l_4gtM=hE)M9okK}Z}?]1=$|?Q|vW2R9y}e#.wQ VH#	c|J$/1$>aj:}Aa@ $Ci_I@On W[&_+Mx*'?iYGq qs{L(|#?HVIX2Qx_&;yJnhBVJ-62%S<cu?i3ZRbRVIj_(bkH':c@B6.:<s_DJRN)Iuh/,KGd	=(KeND1e1];9YND]p4XI}gi418 -=L^@W/x!5u4X10?z_GPY	gOxr+Z*iqhG=F3 47DC}|OWDZbb,jD4Y{ba:!=KeBXO:ha-~45P]>/DcAR1}CdQ7ds6@ALv!?[44/3<wY<fEnwC{.AkX{Q)f`I+rEK!^Gt8E+*Ds2tsr01$<tp;	J0|&y	|G*ZC,.ReODmGa%{eUgtPB&/Qj`2!53RTNE(_Ez)[FYt]!IEWo	v<wEnwd$!>9b*(?)^)Zh.W)R*q?A1maA=j+Y&W2ILGloZf4BP&DTr	J:U/pG!:A%1)*o|2$,(~1LA/z3]-k[aP~cJX:HQ8MaK&j2O?]?N+C)):,aK-7& 7Y+FTRrdCAKhPm(%RVsO/	*Xr,yNk+/XX?omYaEIdoP^8DBcD]H?%3kOA2Gbb:A|zXma*),?J{:I62YF9r8jp.x	X-Z9M|:n/*n)~Eg[La%6^8byKr3bwNO{WgS2I@c5;LnJ5LEx*q8fY*IOX[6S=abwZ7 5_;fz=(-13':g3m,5KupQ$5Ym?YY/c]>,w[$	H2${<MY-y-5?n1Qd(	4dWrRb)MMDlv7#`bwPWY~rf79T2t8$1Fd~r]3RW~e6kj$,FFv;GR94W#O{;*8=X C8;FmS3nkq(#)2'np[_YZaim-3N ;GY_u{Le]Aw`'%Y]gPi(3mw`GqFFFA_.{;EOr&3! BC-6qc<[i a	9q]:2Zr=xEq!?1_*^	4n0gg[B',mc~5*Jx{k_yc=$|N#Q z&{13+lUb	t{tAxp~K4t$snei|`5w`krG9kAmv+hWQBO,WXO;{+/zAQ=0y43	H*+V*Ob![OiG27 Z=C;F)M|5XKH3#c[-Gg28*7Rh	A}.bd:TCy)g5yxN':K^i;aXrSEAdd+s8mTjf&ceH(i|9zH&^iSH<<|?.dooCP;,LaYU[qOjb+6wo!LI	un[DA6NNXBV}`fU/Do| XL>J6cd.G52tscH/oLaG:,aAXS|VH5`BaJfXsGmW=t+CwdN}mdAo0jb	2Y;=1OT#=+'1U:L%^S$ut[TLm,OeOe%ozu7_KO#=*`<|E<S.7n'U@OB	n@W8-|>Yie<d:2cWK_>~L,EL:M>vv@8oG%%aK40ZKY	D5RGL?k4Q:BM`tZa40F#qoc;:	=!Fp$&+%,ya,u5(.pD?hLWEO.~@.jalcb$ak)^2a7j[niB}!B=$e4+wyZ'Zl	QZlWoop$LRy&RN'luqxh6bnm)ZQd`O;!g7t]PA.	EA)H8}||FUy~6dhBWvgjz+S:7=cs)@fHh:tX}f]NnMNE%6{6ON(n&{Z3h<)	t}x;3?RK/(k4e-R!z7:LjjB@?-3Q=9qbqo4W^VEa`iK/E&tL95oOi`24KC:X.z^m)]Pit1 jGOo-OJHY#SZCi|3UhZCZ7c.b&ld[yPWiev_(h0R&pF|C4h_)YQ6%e8tf 0:H2@h0z>}KzFU3<Npm:6F?DBlM'XpU,-0H0q&a(b_QVX3	?> 	&bG+~,:8kG^%i7>	z	ym7v2b~lBqUYXSZKX[Xh{@>{S7N)% b:F;070:A){J8N1!)4, usSON!#fk+v%%w/N?w{cVXWgFndVH<17w<|5Kt	}J/E@|924EQ	FOZ;@&SEiI:GZtnY]j u]UA~~6JR *hi`,.P1C>phY*J$Tq+vx(hs/qw*7$H6;Wh%	4B&@|aIu|WI>HIM_|#2z{-kPUOl@H .qg2h3wN%OMy* ;K5(OZ%.Zd*@/c=Q7*N{_]	f<G.u;30*eY/,V|`M>7(k=`d'0tg^xy#.qaGF,`rOe6b[+f=g	p6}AE2N=4n~;|17QF:-Pq|FHo).1^,Ul&rU58$H6/>olLRZmg/jAIWIC9sKQ_(,.cIOV)^.SO(b@j;:jy$m?C>DL97b<{) txuM6^U]aB6n:DTorq1_)N2*|Ag WD3{c2! T8J4gk'lAGVo$yZ{O;~{~-+01(!XMv G#97LRBC m{G	_y;CNHd{J{`D6(]X]gHszE<|EEq4,bb|D0Bfk]Mzu#*Yly<?W&j@<G8Cy%E[	i[N3vaF(	N[8$e1P?wOch`;-7rE4`G!N&k+V!I39oeyt?vCr]ey[Y&.dt4ME$L/ez;ygs=fUHsfujJ9_mdgggM	x>Lbaog/bgWU>7`[D_{5i)'rxFB1,EyD#64VHF<mLTW,eXmu2OXnK*7L;$$'1}@x_VJ-PCy3:8g.A?{sX(p'5j,/] g{!R`WI6JT{FhUOM/4C=rmx{*v,CP>s0FoO6qE)'bLPF>IXPL`W2!BJ|tS0Y]i vc(NcPI>.6Fc?5OH	Lkak?kmcrP22q;Wy(=jq=qWxFxfb~}gD0S@#E2jHmO'~-V>S	}S N-lOS	(lXWYm=-)y@,;OA0:&Kp(8H?^{^flmQ75>@2j,>6E)Z,~MAND=gvJ'yv#G(Q32]CQ3Z6TnM%pEajsUY6mpR6;Hl1c	c/0X1iA`>&vY)-.;F'65;2)qI}IEE'[^L)y4/;@z7Cr}1iZKryQQH?M4_U<'{6+P^=8/Uc?6U](Z9y6LB5}FcFW20gF)N$6!Y%nvlR|:vhL(q&lTJX.3UH7F^SkW'C*CwpkMU`-9(Z%ACurdf-7Y'28FJb8'CcY$HTD-FV_)EBo}cDIfI5`|SAV${])iGic^.+)^VEBk!,'R|6Ts-ka&tmWqHIa.a-/%++nNwt05!!<0I.	.'w 2Q&K./A{GZW3=*sI(&ZOl86GS4xoU lV1>HxTxq#Wii3B7 *U.>.:![Ku2y0_& 9x!m+#^siw!.RtNmkTitN-~nZ0[@IF*n]43?4;Gire=*G.Qb_TBS3muyT?I*3$CA0aK4IYo*y^4NCNW:%T/U.b{x8.JG`:a%zCR1<yalR]9RP-+eS:!qC&aa}mEjR:Z>P#Nl =Q-Y^Be+L.<:v,_Qfmr8y@,l	|C5W[# J%/G%vr`9U'@Rw<:OV.IV($dLU+[i>>wGIn_Z4]E<jS]S~c1kaF3RPk@:=V)f6ZRmFk~kG.^@/YaS(j=br #f x6/t')#twp5wb{)9TN75&kU 	BW!E%'{IVTLsqn&;QtG!EZckWsBa.i%Nt<l?'$n[_lF)6e_K!V+v-tAvL2$-  h8rQhOc;L'OOyxzI'|^6+R!eab=U%?_:c(u6Jav5h<(]QX9?5LXD-f($*!f&)Pc.mM&|tzWQBmdMNo+}cQ`yT8,6}_[?1J;%iIL`r]tkG=[|PmA(.BQw3bOH.&2>6w#W&pD'NDYvmaQ(jd;nP%alT`C@x4`|W|gDy|& HH![I	e]m?k:fMZYa&&/m8!SF]m[D;FO{ZPj<1K;'s`q!(T,3~,f]8%ym5Q{%`:U-}[E+{,:E;Dn'^iTwTE7 W,-#uUj)D}~p(PXE(z'Z]'QItXU[-);_,[^!8z	1WcbD*M4{7B4ld?$?+!{#`zCpgS%00;z7Uc?>K]uX9/`9871:BozNjm_e%2%}58dOY5*m18n*w84r;g<OvV`	6_#pQ&+jvel6I'W)&g6*VC0q;O4!=|VYC2_X%Y0S#HU_AJb3MXT#=cP]R.]nwQ?<<HL4k	PFyd~]N<b,l}5N_)9?f'6i,C'xD_mQHi)KT/11JtF@j$E4:n6nM~PMxct0qLyv42a5]U:U<I^IKF/my8D7G#F`)MB]oP<sGnki<wxi(hO~`cemqGl%I1Q yR*x^mN!<N0|p	>mF& %6Mx ia8uZ/Q?iV5eL2Mj;_24J;6,3!:,#{:]d)D,[W=Vf+ppbj@NY7	^<^P]fGX/BCE[y]]yC|sfaqU/c}Kqn<@O6gC:!iFzd' O&d{/r-@C7tX)LLN'-;H?#0VH3zXR0|s	A1qwzZu4$?n00rRgv3(<lR'Q	:(h#,ObDjx$s8|Tj1O%NTn>z[(Yf >9xW1Bn;h;1+7o	JNJI=ly=%JB!H-X81b&0&41h!|IDq1TqxtD~I8'$%l=-]cW$[10][wmMJDLG9UGI?vUYNde,vtyN,MIsW<{Me=l^%1}[&}}AApp?kR<!L]ZDG:^Z*LIwVyItc8@,9ad?}:$DTwisu.zeEQC{!H?~P#P~*65,8ER}<JN2L?OaJCmI>c$AT'aOw.0<4N>Vga@HarIlxpw2!QdMV?>U,.TPMQQ0t^lgY^c<w} Plv7hS_F_!ex0,gWI(&6d~4om&@6<7J<I&q;-iDUjXMf_u^nZN	K!XpQDGZ%D4d?T!!/x}V@`.dh?'][VsHbHw.D|LRfxr$IJ	8I8K*C1f@>!sWc2LuzeJknfs<f]C+m_0)_q[b[AuN)u&-cH/i+PV%l *a!jl';=co6'C]jj5{J9S)VXV^,{PnwdcH??&EN9!JiIWbQp{?b0Ir{ySIW8)lVqVgi85b(byoj8h,gl$YL~01!L,]Y6NS4D>9NMvV~Z'1uSxr0=r4h%3/!~TYVK)	c[*/T6L}?*!maj]aex;;bpGR0$#Fhw$6_]i8@w%wa~Wt<ujx=f=LYeZvE_Gj9 7}Yy}MTHq?d}T$u{oaJ	;TA;5ct&@6+X!6|aUyDlN/$>,+ P;4Z,nKSz I{^rm7azl'yKC7OvoBn!R=R~WWdpEM.x_#[X |.(;# *C]1ol;~7{k</bBl<H1s7TE= / 5FO	g_q`cn3@r8EdP;R'5D+)$$zOy`!JF9GrVRbb?:*~vdrkH}HmdXwYyQ6; >9HWgnsq]R/)G@*5?0n9V+Tck%`?yb}Ju~q,ucndb9@q-QZ2&3|a(+oN.4(KWJDd]rAlwl<|tQ&7;f=-R_5a4B-C3(cy(>'Z _gQ$C$4p-eOr/q5gMZ#,`%p!ynXd:~M`}'OHZtm#LIAJ;C9/@Nf$Nul4vIL`%D@^t0=A?^6P9=[;$mKCb	4ACU~lY!U5B+:/KtCQS	<E.WVXa}c{QU[](DZPy8agY0%	|m)AL ;ZO*CIlk$4b!18Hw-[~CHO<kXC_1~L2y	.t^WyS({9/XftK$#JZgioTk<Z|BTQ$haY!U8*H_7xNB]a<*(+o+?36NEqz?-j@@Y'+<-:1&9H^(MZ`?#D^5OXOyZ7]6tdozQp]jH:16U_rY5MhWw%W/6~`dXag1*P,c98)Mxph xfF~ WBh:^6(*W`QQ4L)Np-3+6oDdRVu8<,09~OW8RgTg/Fu<|q(8gSQ('{8SYHIAI<QzP_lfE*%[Tk=L	b((C1KhgCL415>7,{7a$@	gL7Ai8s+We0u&>M{s=/A2z3lB	`<he7KVW`i16Z0Iw z.DddJ>E8|,OZG?iW#}^[!E[%; ]]r21B#^J4 GCc>Z]*uc*$KX_l8|I_sN`Ejy9>QazhjuOPPu*ab7]'QO;^at9+@	Mg6!IZ+F),;}C0mP7e?^S_{BQyO8:Y3qtN975)M|03xIz:V%4QP	xpu oB*~Bo&~8ag4,^,g!RHze$sV^M 4;5y{e47Pc#w%%HtQ?B)&IO/}@/gH53L>bsbXP	8,.2*j`)0]j$&zRmW{DqJ7P$JE5hNgrVNvyCMw0Dd8dL#C>2k:~ME66W?VPg^w6a1*W7`)&l~'2?1z|+MWCDb[FP?aK/sMg>nF/VXC2wvS'EC*Hu;L5<o	JmM>:&3xpfew^>+UUSo3gL[HG_$`1O#A>@U}HpTg?A{?.eY[![#YEJuI)^g|lXE[j>D#$xH_5q_&sCT?Bq88pE1K[35k^7JC	5[exSuX8$NR%7=dO96Lpm3!j;25D;'N`q4Wu-TRUQw4W30^43I1SySYV,mJ8XN:x~*c>5e|>&wHZKQ_qu3FeN'=1`pGSMy!g7x|r4(/9%HYcXPs	K8KLpFDMg!G:RjQ@LF$.%IaSl)NqRg6SE7{iT!;f$Qsu,i/c7J9GTr?R)>iJS&8sDKtElRP7F@3u^L&y[9]`	x6}4=],8VY`.|H`fb^@14L,*Z7Yl>*dn	j6?An;3M':v>)>o6&8AnYbE4;*ln0;!=Fv8V *,3#LAdV`6B4[:pjh)&:_<)Z+zvw8!ab^/j]$]eSq=$tB:)mdD%1(^_2;4x6QYM|'r8_bu$o$*RMJOIi4v(^-Zr9uzUI5eyULTgL`(f93Np8q5 nS3(oH,/5m7t#~sT Bw	mRKyw_CQQkbraD5'qJRxaRz@SRGqBT`q% 6+/L'5-ZZ^4I[5]I[=HHE#Zm^04T w1n)qT-cwU]#pc.O,L+'X)M/Ej=XE)uca*]>:AK#3+}4]<{QZ#|Xl/'ic'?Ud 	)K^QWVMWx/];Q}a>:47<>t'WbJ^G_AjVVLRAW	$0aJcVE]Zu6S^Fn_!ZP.Uz`/?4d{;u%J1Hd2k?M$9{XQK]s7Mr:^0[`#]5@ca&wA94q=Y0`Cpc:}G.&~C%}Iu2J/c#hxSPVwq6j:B&ca;[wI*3N9PWY$Rz!D:&A7]^r!g;va$g2KC^FT'wgM	F~n-T|K/MS$}Hk2u|CC?EF?1e({}tyLxlXdo29E;e.R[JaFIH(?]b{Wc4/^>#y<-eRLAU!?bah^52	dAv6/!Xn=PglJ36]06-<X-[joLQ-<`i!I&`4(NXOH3JyT'6'>U+!mvR:XX'gn0p_t[N.f>D5 $qwcOH3ZX6;LaBS0}3lo{taBN!b)`W'T'x		)kvgOwv7BRVP[+2	2HytzM(I8-Zy#Jru<4dsuhudlM:f#T!3i+>)!]d<9)]&5]BK3N!N+{]L1H_1Y{$SDWoXe~Dc2'X <Ddn~1sc9:2Lhvksp^9!J,Z@O}d'>URj	&|zhvzfQXF:RLrN}^_)_[NPO4f,MU`O0P6i{=_:	w`eY?+}s_S *HmtRypeZ<ek.WhKwz76h5}[U~}-;9P (~-P6_H0w0P$D^;9NVDJF6~A!V)iCfbsCH~CtC[itb5co<IM[;jpY+yb2;/#bt@u]_*O$x[ck/LOYL	^K8^]bP}bm=+>~17R$ q,_k)o)d8M=l+3&mT?l=#yvJ3EY!'+H4MhAYSG_L#lXe+Kn9OF4/i04ZUq'C=7f-{Q>cnj3AB7Pz&^~aJ#>&k:*}DZK}|R-buu0	;k+_BT?	XQ.	`6o?CQf 1'Ge09@biGBk?S7*V5 j_GOi#R)rS+1CoTWzJ<B0eQFrg(&ar)XjMrSFdfYHDksjtLGzA8G2d]Z4O6@[6aXYzHK&/vZc&f*?	y$jB[!2.ss$)#RG6d&f}YaPs'cVt_`4]cnPMZS	Qn_3>&9`]w9!r76;>&sC+H`.gB>-W0Hk8.YWw'G??Bu@b=fO=7V([TA?{!NdnCTx)WSah`2XDxG~'F(_jj<E+8sg'<LJTG#UD!^)a8o1'k[ZVZ}bZI/@aE?GaR%a;W$z8*]QR=73!3`C^IM#LaJ#.&OS8JV&WG^k1LekNm* kz{Fy::Qo:euE-}jW|~vk=O l7B1:RJzv=R/0y$N/D]9;VS Nx*E%Hr>rR+M16t!.!gT.9X[1Gm9HCmRGT}ZWW!=c?qVO1.z&&-,1R]U?4BKV&pINT|5s}D7@=t?67;pau^R_TBK6f:FPuy+D8=X([d-_ev`:!VER#coQw(^`#,<M^C/K*+1SN$_M,Z:1tWD	,rIM o>g#{.w2m9ej$8j82< AU47'e|2(&?4(FHk@6CKZq^O/~E=$&Ox5KafybK[GMV%D!Hq'1r)5>B	27&5V 81za8gI'y>=QbW3_:KG$5t~S_c=S!JEdpVP:/ttY5=5{HRk(V1N6p%XDb|rsj2.*#;2seFq6OitK5iJhcDqBS!Fk.?>M:~j@@/@gVF !r+uCbJn	~,@[c1f	&Ksd;7ZlX;7@1S!T3[+(-8AT>a'>7M	[+c^?BI1JE4CNxF5BPqE3tj](dbigi q@zK8kRgV71Mf<TT#~uZ2/P;;4~'Oz;2yHWN>p2wJEdauB#[Vd(9E_q$Q$I>D)%RD('{78XL8evw^M^8ZDSzYiq%vj}/@@c@&WEN>X<NBTG0At}!?E O9=,~sgMTA*UycEN=-4o5H-;H/YsYHP})$>m=)GV8z/:5xLo~R)uT6G:5zaX$bdWAh]]|etx71%5E-iHXZ~d/YQ=RTvV_xZ49FPZgPj |XQK3WWeF3+=On)92Pjntk4zaDS2$Nnm;|:nKa,;bBMNbjt+6/_oFtUtsSs4=c<c.BbcXi=J6VQf[^DdNQUhpc9:B*be^X*:Z4UgnN0k|QhO^>1KO=#up^dI|-WS(d	I-,cO7Zv0Ze4g	v3W2p?tA$~J7'N<U=zkZ0jgf>18d5B@Z]RIaFO{q>i!!471caE;_m3m,P^me}K=)<*Q,+>4[IDdb^G1}a>FIb>KE~Dhwrg_ Y-0A{B!._LHiR$2eU:rF='h0t8)pG7h04,(Kh2i9Z2#,X:gy	{C&(	(@%B;=!so/Xz]hQyWY`&fPN{[L:,8esL]@_[;MO+^_~(,T8D1z|rB<V[JP+]&LLEEB'c)mVYs#Ok-}vz<88gZ3/^?sUchy(`/])jZ03TIaA3Ww},]A,6A2b&Qt<6IYc$w`n?SdyQ[J8Ogx2y:'x@q>+c4,n:P^(ljlp_c#q`zi= (X`C	CjA=!nti8yYMpyo0O_:2Yq%&++}~gw#&D%#H-	^:iIHaVcfr1H>	$=:ttd4ft$;f+hCk<K5.C>?_|>y[R]od`Ms>|WV$eEc})YL	P,5+FblrL8~?`--7;e;yk	(<e3@o'8%Z^mgWoow>'lMjqUh:^^+O24.M2m~;,`XlM;<|_we:SF?s<cS@aewy~i)? 9''!t6~d+52T=PNzMb!Q:s-s0zN4)-mmwaBPXUi6y~J	8N(n_C6pQ@ Qlp`.-eFwCB!K(MR]%a<sJgZ=<fdK~L9bMV0	2rU`9*_{N69eu%72}7qY,GwE4lF0T-Ga|o{SA-V62DKgQO	3q,}$=	XSDQUe.*.< uONqd:ZQFP:(@7Qw}61CH/#UtV+@e+#:7O!uK>n~9U`2C:_%bCdtkS`et&s^W-@76'qJ[N3*CvNK(@ =0LlRS&i': c,sl1E~)3Dp4W%t>&06ruWL^3*2i^ Hx@bnV*#28IG<:S?@~+oAhc3cHki[b}fi;wI.Eo4E!?SZa|.d'uLS@|TxT[J.{y(~<nH0>IG_Ae!d *!|(o`&YAdW6We? ;NAJu+`I6+(d`N7+z&A_,`XN>z331+(RVEn'R?lt`Jt0%=WV.8rkbR_Ub<e|76u t'!R6[(51ETVNc>+rd(	MZc`K9aw$Y*VQ_v7v9fEI(W~+zs&a,`	Z.dhsVSS5b.F_@^%o 5OOF#r.8U{.seYWIe2F' r?Lc~]5Q|))a&FEn^;j8x^,GXGoaK3'-2A]BfP[7N3-)q	>bwhCa'8+!VMt^uuRHFeYa=V>u+XKwQzy'FW,5eM-IC#N`<	/N{U,eZ%~Jt|>Y7U{'Xmdw,CwMKVYo@(r']`3C2pZ$W>+ohP,9ph?M6'6Qx$RnsDo'QPc$O;8G~5,)}>A(Pl7%KTVl2/X'{HtPs|$!cHc-/g|6T4;</vuA8A:D6}}w,x%XCi8=K*k%wae0<'M%-?9&pd1iHnO?]*xc;mOsHV~YsfHPY8(M|yi2H1/{MLbw+9)Hb+I/,}p;iVh<G)2qc|>t^Ot_#{Q<Qk+1Tk-`dGC7&TixKnzq#$GNTjYmQ~%m'Ac	Z>>Wl9.}|0,p20CK>D+P|.oOY gv61&6<I=xbg+C5(W8J`L/Zjw?ax>4w>m<VpN(P9N|4,tVO#ZpUXfH^P7v;bas<*S	^#]^!zK 3hBvcA!7Er+$%(XZQUl@._ga/{4T/isU6q!Er~O`|_4-|RZDo:ghU@PnWg ^hv;4)7_)pZP00+~@%$'0eHac?J1[+%&eR O])m_1M:+.? BW9'S?Gb JZ%I4f)hsoaxs%PhEfB4?}]@uB.U.]q].@W	$JEO=	-)gGzPMM==yI(u?F 9ogb[.&@~&f{}0&t(2KFa4TP#IJhJ32Z(M=:Km!zJ*WV27>uY]P!N|	NP/aNi}5:MK{(&bM)/0t?aA]([8tFze~@$U!gh,Ycnw3V=G)pbh<#/!.Wf,3a^rB.ly6v!_6D$rXh+5!cDxaL]b7mE*e&KbO_]hB7&qV8C7O+2_z&%gF0T#Og;=;2^GR<,;Ca-> orJX#DC(8Nw3q:	k|e:c`g`V)QCF3{Umy y*	3'rN1uMruU/eOz5?nJ	~/|`;a0bvnhuQxHLS& Yo=j	ia7WA*$}F;o?bB{gM>)(j^>'Z~OpN~z_LN#R= l=qB32q(_ Msu-33D4$gMb?$	Jp-a+=;v~V&pSNyk}6D+O8&z~Rp'&V;v/!)10m&	Q: _8R3.on&2>8*hq;>Xj%l_=MZzY0Reb*5/=DH} 5X% <EY3Km0Iq/$_kEc:|Dl^==_L]5`I3Nf`Alv,.$7T	ZZSk<E.^~/.Wty05%aXM,k7r(vcz(:vB{#UZCGs#p|t}mfH?e	fQg~f?,zhiX1lLKB8O[b>JJa?XdtCb7^dc4K0h5j}hD%'LiZbjMB'1jzPTS4L0Se6V/f?fA%h,6D-	Y~}KeK7+: k}L7cp|)vB+cTrTjg>p+{4p{ui5k9LA<zE*Eq#jt6{{R#4UY@k9C.D)B%k;Z{aF-7-O-@1Ll`@MU_RSGzVX/GS_34P0hK..'f9aags'<BfGNT)(>443*;{ i}!5!Cj(}CnG}a0Cm'Yv~rI{HDH)amq~R+bDGv>3VT@c*mtbeK8Xyf%Hk<Y8&N@y8cYb:N%?u63-n[>AVH=3F1HSvi9x@VMT3>(q$$G>.P=;	E9dxoA!O4Z;,U`V,O`k-S.lFa4gVNEqxe6=o8v^q~!gT+;Z/5~$[>Eq^|jFx;l?e'2j	2< (W[! `By:Ctdg8&VA:7#+G)2U|<H^{t%;+Z&o[ (@} O  F`%*OOH*%Y0{W	`iJD#w6$#VSQSykX,dj:27U9%$k,^/|6}DomaNEj)L82UFC:@QzuQKW  T x.307QuZ(4{[7=kR)jT'gc]K@$V#/2yRC)Yp]AF@WS#?>A2;u'6 &([tzvh~)qwdMv4X}U$M;y_VyQNu0]5=)XEIUo?N`j%vaa=Ig=_halR#!7vC+gR{*|NY%1[Y7vw7W?	PKn>UM3i,3Z&*|tw	44_k FdZ'y8#NhzhO@QOxaC+v(m$JH$oBKB}ImL;B*(KC7MIuZRq(H>B~1;8on6WZ(b_wvJ}(;4Rm+Vf!]-g)2VM?ti]Fc|H=BnwQQ)kHV.EA	enX`5-$y-,Jlq'y%wMJ!_+MC$h3g	b, 7IPYIp*F[OeEe1Z|2I1C1W>n (xR>JA%MdYY@tc[UL?Js)/!H0f!%<&JbaJJt1+Gp5YiL@7==b4VCHG/=r%37#7NVPU0E60Mxg,9dIpmNYCiIulNHY~Z^HTix+:L`}?G^zqu_`}F-a=|Tq{69kvslYI5|a|=!@(l5!@z:/u*|b&0f|0K} w[+wM&q/T[t|iV1I><A;b#_Qr8hv	3$q_I2Q.`;UJ%w&v.,YyJ'	!zZ|*+WnH*<Q~lYt7GS3_E9pG$@NoI~%Pz&4BZKugcHm4CN3$D,Qgb+9K+N`G.ut`C&]_L>VFEcKhI SVP~`=HIPcg/ei.a?L]$	tB	G)iZc_-I~,u*tggGf1W<&De,n2CKlN#+?Ow(#0We{+u~:S-_R@=6INg;P8yEiK'y&@qm2# ~eY@RGhkdfrAw?AQ z_[%`QK5&.{@P?B'T6FH@j'@3rx]+E;_@=_dEl<s+vVK U_'{s9S-Lo=W,*h!h:pYX0B;.[s8w,zlQiK/=1oPn273n@LFG$~#}.S@	K@>Qixt12/XnwcbAA$fn0Vx5p_.g(a8wBd.N3ev+	i3mj~`gZyV_c	X$4ybM6Xxoc8{A1:=c!d*Cxt1bijBaF2=rWGoO&Z0Oa5Yo[6'}6]bdCuXX9e,Fp%&3kaAZ#T^Ms_*LFiyC6?~Nh&>B.6/]pG`dAdy|<+HK4o31v5PZ7q	Z_B(8P|as5;ch!| '$]Qy7_>D{/UX-~MnhavaCZuo*8=%>~[8k);WNM21JcaOQmD	FN8aRsS;~~`JG0}%<Sx.Cn[-AxIM@^lkM2&oSy}4biW&FKD1cTv8V9Z'<[]kh}~A6(:C]PCDfZp=Y{P]YN4k<9;D>zLd.VoI&v((3[6&xD3`fOcz+BX8:Vfn6RUf[kJgqnnQ7k}:m_{,Bp.|Pq/yv<D3o^FgTCk/!)Yq}gsKqKpEWb{:5z>RgdhSW#K<3},X~g>j.WcW'Fc7=ZS0$^?5rOaz1$UE;IIy!a	.IVB1	x!uDBK}vx[2|v G@o3*Z1n1OPi.*[;.Y fGvqul$J]'PZCBR>N.|/C`#EyC5*9|GgjC/4_O;Gx(%&(xZRUM<$EOFcpa:x;d48}Gk$5t}!H):Ns<EIGT:)I'Q.8+Dm_	Pt%Z)VVj-3FPMX3&-7U'o!DB~#~LscA?dA[[%gI55RE#4>:rbE$NNL*hmev*x9kE$XeJ7^Y]	3y,k	C8mz!kAtb_(DHKU|>X]qo7AZZQN9DHx03Vr&8t{rW,OuS2li( {@BCve7Y4 ^DPI@hU,q7p2gHFVh;@ '?P?> I{%^`u6=`RkV+JW]tC_2{;i'.)?Q7|x*LvU:dqwY%9J+(?!<Y |a~11ZUoeQX]REhB	VYc!NC:?CS	1RDF~H?RwKe>&Ig5WMM0-So`6qkh ?d@chHb~wmh	]*'49OF3_jp;Q[[TQz'`WK)b}N8+U&P39t(/Csx	sI|vyz/bB% (]g-:UUGW6~*!?i_JRL^?$2w7dCF{ Z=/X:8F9AJza6]@I!veJc5|2 %FbhwP|Nu9jr??_B^s6Y4m@N|Bt&=e9!3tCkdQV4mSAlq09D#$TCrt8`wB)hpx3'wyK'07-M@@5_%pMzB:GailFYe0=<E	ma3$d=fV2iYW9!VpQa/=-#1}% /.B?dYLyv`|AAe_5dcKm|L?Q|2=CR>&o]dPb*^(uSj%>KTtGqdw8xN@V&BgP~dq@j%@G3OfpM[xv..KwkSs5)cvs-_Ti_WD;ccLrzY|C|]VI=?JWw_Z&8#?:9<[9)+%0v>[N:,o|S3=Ib;gT$d;Oztr*[QDjK_}h}9EQ`&%zM}%e[W3X4U4Ryg)c0aA}[]5xSKo*`#H?hA_%H&F#Vc}Vmc8s-G@`-dZp/.V^G#IGZ|5:x/-$<ZJtKnGCVY$09gL&5Rml6XG[vZbWC/z5+L}]T5DBql|>se)-*-j1qrT2	8of9`x,bixHV+b?GDZWIby9$$AY>Af=:>=4meHKgB~/(yvfjT0s#'78S+oN7,LkrR:Frlnj~X(d!IU4d$v?Z2pvi`Qb(]_aFdohjQ0CTh+DxP~9 XH0N!~RoKG4ubA<;)j ?r(L53WoH{X`)?wrBGOwc:PJ/e;-c!Yhd cbwaB4@(E2fQW>iWy|,{).Q.QI 1^5W,Q+D'QPTH-g#`1R+:4DsYxB9nCMEG}`*S8IGUCh$Ow]t= @x#(O;B?VFL9t3a#;[~rr^@v*F7Y{DQX96_-+<9Uq{L=4H-Ad5F;#b:b;lp	e-l5w2Zy)RAZ^LZwS(][l2aX?Y6Q K3]b^i[>HN2M0VP+8-A'liIAfNTJZ'4)Xj_aTM[j6U:haG=wdfDVo@c$DR7O.5qup>N3Pnk;vScoY<!y`<:kQof^$2q	ymGsWG>#fcG,NN;R&,H RSUk-Fc(b,md2?MiuaWZS 9=USr*WRCaT3M-lf?9.?CCYEyRp%a^uYPo~	g6@Xa5pY	E/SghWkg!oS9=Q_mi1 Q&!y@lA`-LvR,d!?<K[LiLVm6KQ4/Du	0Tx [eWKU|cHtz~	@3U~x':152_*koaf+sQ*;[KKSPyC}+*#;1 [OQN	.?H4jYKS1lM,-:,J47E{Tbsvq`BrkE m 7)_F	5u2&3TZFGM! ;@`^cQOWIQU:%ggX #`|VWim5oK;0>*n3WQ.wxgSyl]M}!V	HB]f28TujF~08Ws0XJ2[('%c;|'S.v|_FMb<Q5]E}ndN}pckL|T!/WN8jj1#n)PeDr3J`WvIu=k&,D82hpjqtzjKE]LzL3J	kPO3]	+()s Tl'=JcB4pucQa-fN1E[;SxQ1<a~)Th_^RZ$6Ic%vW183qn%$U'pt5 jI<KF{VcPKP_McSYyeF.IdfA?{i{U057$ln[9%G-'(8wR4#fv^i'$w<T3Ia9&=Am	(B)b@0$it&CVyD 9e487(ZNEDe<1Zc;	f]Y0c7Z?k0lSV7:'xiwfBcHJ*}^g?	rn	jC27C%jrQ'TUtLP3Kj%SKKK+[PAH/'$Aut7B(}T< Nb@1H|r6>g/Dk+w%&mYRr8uV&%6i'qSk)>vY[t!YY4[cJYT6N]D6X%<ltuJ5,H)2hD3Hy5Yv5nk	H>)F/a3$F M%l~NB'-F],-%JK~Ap?16x~f_1r,00%a!-@21])uZM1HE&myr}IM-/)<NK>oi7HJ^PJ.[{Q|HE,l-MMxZ'(l$Ao6jZ>]p*ya)@IEj@V{.WxF.?QM~$1z:A8#5jQ2KRn9VeK4wI$iL>LcfKs_M10AVeD(4+;_FJ,'t./`+?^+:uwJ{j?M	ps[MD9F4Vsl-:zuM6{+9*VoKCL3C=dlvwAr;v&6>qH~?x|DwtoG^H%4?x..dw	VjBa+22{&~/g:~OtCvdbu&e*+*=2Lwla)]FV6{-DGjc_Sr6X~>tf_=_N)qWYn^a:wNPmeeP_V/YbGZ8OS2S0,la}m-=(*iG(3F8EuYQ;N=d_;X]@08+$p1r'Be-&R>qkF(Ej<Y!)l#BU%Ukx3PF>v17UG+[ 	qf;{Mp1L4TF~W S&]TVnQY*&*GY~U'}5eTP:;Os9NQM6aBAe~f00TMn*;bMY$A|FH tP*&v0NttCjVe?jp+sN>&t=,8EpPxUm:V30ojDFA<qW+aP+h*rc/{:(ZN	 		+rU9|+NN|EhcYvHt=fI9eSarG%E$-N{Ubi$h$(6F9IoPg_{K7[1Hu:QAn[0V	Ts]>,(GfI#J17P[b'Y8qVB#y<3l&[h'KjX.Z|9E:^JSL)+ 1[.(.$2N23Zfi=YGTlq+$(lM.`C}#3Is68m9gwh_`wM:yT4P<4F3eBGnD@_Tu1._jTFUS=;o< j2N|9+o|uiFs*knG%j60k5_7}w9hgk%8Jh	L .kYp5Mzp?GGZgP]Xte9HW|6 >([H~(51?Us}UK`TC/zs_!)U*c/Og6UzF[uT27)H}X7(OYk/l]x8SR&%Jo6a{AESSIApsT~EP5=n{`Q~#oSy<$7v#{G?&<eleyq%^fq;Nady4|3C!tYn]Y|:<s%)LP	O5F<M_U;q_n74wa(q8?fm36e4u| R]-Ag$>aGIUwPxRrC8i#'1t+,.CJ|Q24CMXg|8yQ6{~{5G9os4cNk2UT'PYJ9N![WHZY1f0Jplgrf1J9(X#CCC9CgdTFr?0pJOm@Vm!pq/@auG3F	?Tc.&E=	?U- '1'[hfoWi%7i_9zD6@FfB)D%):Y/HNnoc3XMIR'{`A^:4v)QSCv}C>$S@G5K/zo@O<@rP_o9XYU|L' JJXS~^{^I2#^Ho#A55u33DFUqA-$	SKP@:N`aV?#]x%U2&8pUg?SHi2]bK![S@2O/:)2DgkMdO7A72MLjk,/ddR}5r-!dwI=oOO[Fm&=FY@*!x'`!S1}S'>v	2>6WbMPCXCSOX$dq1+jd(,	fHW7SKla/!PXfq9t^<CR]Y3sGat0fJZe R!7Clr6,v*ZT iKXs!@_GbJVSy#'(IG7F!f	G$0BBuP*G!1oNarF,r[3BQIxEk*5]92?j?-()wJU%Be?#F<'&k:'@^/2nX%a%pIwDjn$-{XO 1I=GA%o~E^(ZwPRfdX8md*a<g^n k0qClad#geraU5z5gh>H)kUN)?,6*(%,8J{}fm](0aHnSjQWwTgz<C7Fm KtP;weL8p_#t6MG;gA |[fr25Pn	7oVD2%k1k!^/Gpey2$z>SYIbKY-);VAJt;P_uOxHo-xh-$6!pZKySK@Ydf8={ZSo_DS9R<E_)%/+d-PA0FJa`!;|Qw9)'@D{G@e#Xspe15TRz(=I/DYkT|~!`)#Lg3Kz-jTz'R.9<aN!ib=4,[1_?;T58wz/@_C:GCmC&R_DGO-/u&-Tug]H:w &abX&HNO[ePX-.Io,b$yVcA3KW/|n-%/o~i,&f&@Q?7<x'k8.7E2<,; {<[<aqICb;z<b`T9mKe'dEU,j8	CXyj,FI>SwTbWoT?Kjp85'4vL=}_dkKZwPTNzE?OA@I O0LeelyL4PZ}^6MnJ09Q,e(SeS(eAZ+'&eP<F:=7avvp$uEW5);f8p{0k7zSW!4n8(wBK>]QkqKqyXBbqYGhF6![<$90xJ(2jsDr=Jb^SrogxAu2p0]	Y)kg1_[% 'V]y!i]W^J`yZ@T4[G#NxS,4bos&{9}<Ci<O3WTUw{nbW?|%nD7q}UBj8z]V)M3B$ e{,`BulQK1-D(zgU|'D9jOLxxX55Lu{885KW5DgK^s&tZTjY8>'I|D]Y7hhbN(T0M>_qVc+{Q*a5'-$>jXNL0'8* 6rlmuWhv8p(^<8dN%x]#LJ`H=j.._TiaRm,):kKy9G;S 9?jk{<['xE1d5n'%8EHP>I9CQ4	,$E;	@DvMmvx`m~pB$Vl?7wvQ6y_J=c$)cZT.0'k5[k'q8Hyf;aDLVhg>E^0Rx1+Ck|ScXW]tW4.NhK]1;W+''qXYFgegX%otay3_lE4e}2d[gI?|NR,[L{{m#)(<q/)T0bd(ffS[rxR)Fqw]2 b(M+%ayLOm=>y*)19yg`)`Mw U's9KLb{(<56wzAQ^Hn_I=pV%gJK{=#en )u;h$<kN8/oaFUQ@m/[|06&k:D$x3V6Vc{E	gN[,gHU.a.Bc 4'#v &8+qiOt.[D$l0@nA@ 0K%g3)%LxwY_`v!EZ *.;8aY5+{bMXN/.yNRXTqks~=}Z&=(9B]s!2swv%3n;2K`3KrBt1Hz(?We_@0F{W#H|	x2Xj&nAhd?b.ACUqJnT#]-?	LM6i8ibDKXT+7kZFGl},O-	um|E1&Bd[Qs)Q)C#DTLDcbLczw&V<D{IB4JZ #&4	5^]J{N*CC<=qYMv=9a?h%WSvB@aJIK0jeB5eSzYOxHsLjC#(.nnDWmJfAs3FVd;I~O14 9v[,(pwxZP==r?L!JeE$oJaN1^<l4:EUD-(0Av+'D@'B.h85eDIJC*?$6=%l?=Y+|[`7oINDxk ~$M)jff$UEDIJ4k=B=WIJZA$6CZHEC<1<5#Y<v6+F$*& DCpj&Zj1s<[ vY&7Gzm#1a$ZAMM;+guz,~!1LOg])2jm~w#YpX1r/tH'(^	D{9DG4J	cObAW;LvS9/+7$|0GUh$nsfKSCTqGXK?iu^wMe'	r]HeNnL0(LzV^]`_lG1{^=xbUw9P|fvp;-=gzDI331EU0'8BVbN*%^moC/+&R6e0J7TE`3W6K!:(sTYO*V;m;{7s&S!^adXe.TA9BSg)I% S.oQ10vJYgv'WwK# wc[LdpGJd~W;cfrHWWr@!&p3bh&w]Ic2e, 6F=qVLm|&~vyd2`f.!MRldcWi19rcpX'PpOW 'UZjZ8Z0m !#WL~JW?Y|ZE;,Xi7UbQZ:	EzA	6UPV=m4Vnk7	zL^m`A7!}&8S><6/le5$(kr}*2.G_N8{IA4jv1}EfpcCysDmANQ?@d+Mwjy28= CQ`di68qu&bXT`n{+?tL<xG~m[vCoQ=/PP+`sLNSzHKF;&M-Nu&w.FzMQ,![n?VqAMc//.6S/YK3ze-.C?D~ -=#S>2aEc '$HA.Yo1EH`16(|61D%[WUL/C3c3@af746#(J]=$tv_&8&WxrCTasj}	Egyu'~FO1/,; 1M-6u /.17icxqT&/Z3ah H.UCq!&q2D.4gF:Q3baUGJv@T6p/Jw#dIZ%(bu_&DGkL6O$FJ,A$IOYh^C=$N$N? GBSri<B?LfDh/^7A9w^_gwc&6dQ:SIx@fE48]q%&W//m^cX80x6HB	f~	!bF&0H- gjHerCM<UAey5jh#@n4t_w2k3GzKwzbIo2kSVjE5MiaQh[ts&JiU,*W5B;?h#*Ww(EG,!R9*jJ]s	9A_!f~b Y{OyNuad39CJ-MX0I1JW!kt0yt	0dX>HYo8.}D	-7#+k'2	xvV~cH=c:[o1qyPYsd`SGlt# S=*h5&FHZ.	xF0O0OsBB$G-=8r3+x7w%k5BP*xe7_0VdB<@X7)Z(|MXpQYx$|)Vy0;%>eG_MbQw?qG1`o!	@Hg_eN {Kq_OiI/#+6VRB8#4kHH(d:AxG?ic|apSV+yx?N.Fn9Ecgw9!^EF	AkXI_du/p1&aDV.[X$}so4UJC~HeW<:t8h}hnoL1#GD|UB=n7c]-cWBM|Sz H0J>h~i*e0`MlOD<xDzb^v<H@M)a#0wD?m>eUS/Oebb~QMdx%6G{9rfY;Hf&{D#3JnG$^&yTG~sFb&+)8]ul8p+Bq3B@FA.p7y_(|Ia0CPtFz:>Q(&nKTMHG!Bm%Fk2R[#wk.td'-T>d#VM@NhPx=4Z>yS;6]h}@45 q6#0^U`15oc:40?'`9MixwW!<Afj5.e#Z|b7jM`Gsu3c.)rada!DB6oQ_j%^DLXU{MR/!fG'zpL$m(t:jbKq{@F?bssWIUVv)UTm]K]0W&3Ft'Ty8A*~BSJo+P+qRC=q&D>;}T]}PDd,y`7g<r+UQq/zx+^3R[Dp<[_%Qg(eP&(2J|st-=^jS6@]T@g&t`3K9Zr[yfrG;}{){sQ(yQJ1 0~|!$84yrEcpv/^h/@wj[Es29_AVm,4C0x]Y&#Kn!&nB& cH`cp*A0._,@1-_!W8?:W@sz}K~QG08=cK|f73i--ovY)Aya+4SL6G]EP s	T3CR	rL#oaZ6a_Sjr|.R| ,H7y>E3T&_Iy+QC&t?Glj4+9nhkwWTL5sf7vyiz=P EHH^*oFvkG0vCi!3x.$Go-VwXP	5IcqBD7Jr$4)F)p' !aosE@=X%kHK{0`/n>7OuYW2X/:]~Lkk8h,`X,G1={z6a|FR12,N &<}G7%,/+6JI_JC5)o{P'}NMk%3i{Qd.iP)U='X475q)4n ++URXf{,%.<]+EA3]H[s?-NIAz8A(m^'N-%IU >X^#b7ge`r*sm@_Q_*H]yvjq)95SJa20mP`k;n8gyA	&nom!A`f]VSC:s(}@GkC cD1v`NFzL33o 2_XU ohO}4 dCQJ^=-l9;h	s8CiE'{B}8--R*hu6o9:?WK{*C$DL'TzCFet,L:LWY0m_t[Eo`2_@LE|+yi [bS'o8jcBC&Cz26#fSW4S)1f$*m]xpnEmT6*|C7.j#tS.5Z-b+ckxIq{bsH9d%0ZSUa	S'skX~>qFR[1*OlnZd<{M*;G#U;#	]~c%7RxEDA}dL$K3&$54@q7Jp/5^SbYtV@Clv!~WaWXJeN;{vZcW_q#IF<=Kj*`9;/2b/]~4$Y)K+zZYZ{o|%?8UtG,N$?4Yq SQJ]7W4EB*(`$f3~@|>'MK|0Zp7$,M}E-T.2JyU{E;9vB@xKF]J*u-4.)%CK9}X3R.-aR{|yL?P}#(T|-)43X-di! uAj@k,yay 2,DF,{,44PvguJ1VY8AQpM-a+5QN/0 #1JfK%88f8vxo1@@B/oRO7&.Vs*nyo+V!lc<x69XC8i[UiZ)!b};<)8d.RZCgT<2N#V#82%.!tMPTG	4>to*N DGJbx2Q'!J7J6A]D5:aFHlP Y:*)CdUK{7(y!0#h1{L-'GA3'0!Z/qmFqWN@^Lf+Q5D?k%9;( ?Jyq-=VH,Z9&)AgP@	?]	!JJ_A H<{_Z}84NNm'6_?C:zan>:L0H%+Lu+!(A=Uk!Iq$Br2~x]%e#sl>'6~NE5YgVH0!#/DF:806nmNH2K-Q:|.^m[Aaq4|Z3rP#n?x75B	0v'ikM|0#]WFHED^FBO;tGO~*+'aYC/rN$wHvNLM %Q%5ZAKLa~Fp3DPyZb=,1;IQc$xS8$?9ZuK$wv'#GW`;Ux&2`_% LOl)?L](ZvY'$])vY	sA!s/W6OYH$>8cR<>Ywd,$5yO[THnl):`elW1Pk&s#F,F6Jf`K]~Y!9GTxe60eGBECKRUkysOzc:hbMh9YZ'9Y<e{7 F]O(CAHE3L}BVGivwFx;9,Kc4B8lWl5^7o2bH/[@^)PXm*F3M$*f0R1~}A-K_c%J)V_l0V^NSomsY?bRRx/#~(of16K-R}RBPypgM%Lx:<gVUtmaAy<'B	^Yy1kQA@	9)CR!!+Go+y!s<[@K|v#$)Qv2G&	(=}QiTGxfhX[2i%B	.elEK7BZWPsM-/mxV*L=Mn5#}>>RXvCb;JY8`ZI%NlTDG;3WQ(	5}LTB|%BUlZxHIlqG@+!;	qQ<5+tRV+ w9o]gG[	d/%Lb7wE{s!$!)kKv4fCj=2)5Cq@%Bamg$<zq,aMs_3{{Pt*:>I(Qm3d17]OOFUyqAeNbM|d3~xUrFVL#*{qt[YjsbT/` ^Y4cC.>3z:[y_g5Bq>ZLpRzB%B&k}J[Jr:D`bAqP:'D_THVxstVpb&(Y1fU2N<;A)vWw(~PTx*_P<Kqt,)yG07|62LO-CxlarV/%%#*B 2?ialM@ZRd2Y>i]KBgJ;<qhapC-]d/9j@WlxK5$:$[n%(T&obmADH@~w@PKayWZ	f(/_M.0Nr#PTq*)rpQaSf/n/=v8IJH;a%VO1%M*,g	OH`WH&QT.C`>oN&RKDcnFKN5?] 2~#EKL#=JLZ>	tVFSrWudPv,Z#s${`]i8]h,Ty@GW2|o! ZM=hSx>VZV!-]4V%S7C*4<6KZxYH ;m=E[8=dwF&!h7`'fA!W4LL&qE*Xe	#b4JORV{,[I GC~+MS2G,7O>atfP#pc[	]JOYYrw3)78h@2gD-co$|C=xD3r+?E].qRFDKke1gP;.P_mfI	w8LzT6$5SMv	|#G 26P_!Go#yMb@RTFR_3&%O=Jm*Vu}f4+2xe^lQ><u$/5N!~	w<jdg'$qjU%=wn5:L1NVK6J<3tUB'5z( 9!hu&{j<[$aJ;hCARGL1:Dl_ j'P|^Ff1b#+chEy6@9<inq IV	jIxY)`<;-JTn$E%QR<E*Lc^i0X4<zw3H38vl;$k#2c-;uM,0pd4^g,`v+`$jd>'R)N%4>jXM0,+I`e]JLH6IUA6:,9`scSf`'B}r|YX'#QDSBjwm7TL>W:HVa~e6?uC7:$ E@D8 9Rr$#?yOY	TRsye`.wnS0@%N',r0?g<n:5Bo3^NNA(ulkITL8+$9{W	2F7d?[-:`.VUOR)jJoUO?{+UGfPIiHYc?-U.Gj{^V4M^;eS%n-Xz/^HaN.;/`NV&%UYzeE;a= [W107o/FSI:J,DkZ%d;1x7Gilq( 	d><uSfCKCYq,u23Dx9+A5:OxH+R:V6B{4QPM$1{:J,%,q=Q)V4?n}|O*A^6n5A46Eyf/$Q2&50@B1:d5P|frz.EP[0)VqVCaeVUn_>Nh%%s@vw<gidRVFy<B%%1T	KGKNO/qR>>3M3NU&9m?tpBL0!s?9ll8uB<kVIJKgTzk=5Btco1rt%9q^%<cCA;->FkL hU7:L<*%,i 4uI1a]DF6@bH7F9eF5^SW4#QIkjn.5ID]yYhtnClIUxm)g_#*>KJa+*H'!i{Rw0(4+'NYvmA{^]<?L.&`L[Al7K	Z1RK*QC ,3QF:v	/3|AWtZ=kC_f]hnYDq4jY}aTbGzHlgT_~E0tFLMPYuK#afx~T$IyZu8O;cgHO8m/:U0VoI2W@BYYVjS]2nj=C3RtXub`rz6tWP]o]tr_,[9YSpXl5ec_hZ>L6}Hl]k@E$P-p:eSa{<[u!VLud28fZL5Q[nS4)|,@f[+|#vy0{LtSw3XW&Ty=h8Q_I%ZqQy}{?!/b@s=q8h'#| hc1ml^Aons|,P-U1$- j%f#>d(ugyg:uD!#e:=^K0g+Quh'4-Sy8YN^f.@FhQSH<}2n*GQf^]^J~bDY&GAHmCA5-	pUcK2k$DF,t<QD4IRR`'8,G37Z,A!w#(wwOTMl/bw%'eL:n:.Uw-]TO>Z>c6hA):! 1~~<>7p	y!e%+E8u#53>^u.J~gSFFQJ'FejlLF!)t8#X@^gyw!pQa]6[|#&uH6?/]9sF2qGqSY#	 E`e?Sq%;^${PQLV	6J0)xz>nvu`}5c Z7:&Ox1Y`^mNY!W)8]hY.Y3C! B4|$lg%B,4 )paB{`N{u0/>cX>sz~6xc8FxPuU7/A(OFMbigsoU#.Y`6!'iM08QAhu~OZcP(EJFvtx-C03NL1M^?ca8y&53ReF+#!`e:X1z0o}K?8?'6FE9 qgS,C|iA>0.%`nUw'Ca$n #@S9#`;{2(z|HwC1)}|JuwS>O}vleV@lE'K8V{+W)LOg%qFu:`8'0OdZ&bhNpkUjot68AZAa[in0G2 L*|	A%S9}^+^,B>H@|?fGzYoq ;7A	sz`nf@`y2wJiJq11eeY{6AZI=J4-PYq>P%7msI;_]]os^ROj0?J8t%(+38`3(v/XIgPVXx9'x*<7@XyvHA*tH	=RUhgACY+3pRg!Dj3G5V@(+t<%%yqj!i4'S!o(-=FiaUE0bYNv6Jc:C5	-B+h	HT!57Z!;9ic^b=`+eqv#De^@io[MGU5I}U!Z%=lHrDaP[RH+2BS:(>!+8'Z>}NB|(FzwC6E<kK1%8fUqzFV~83/ LdH.J-9h&RXB=Aj'=r,V4	T>VP!dx$O|T.Y,7DP1$?t@N'FSKbqP,KO4yw@b~fuvw&)A]qiIGy(x_ID^yIW=lSS*~&qwE}X@8Y=Ea0GRYHga4$-}IxM;24FPm@Cm4i,*R])4AI..4HYA8+2h*Q^)!&OA2r7Q+ h`h7>lFKW8!nf_SKZex' bY[zp)C0,l%PD-vF(:+0AYFY7&jGX/D8=X(4W>jDzM'7D4H.0z:2BAHbT8|O!=#I}gopII$	>(dA!pUEu;A#(XWAwF!ZeS(qLSL?D|&K+hUacy60Fgk1FF?G$9c=l	)2jt&]w12`%|;K6dL6.:oBIP*dSUIgMIm0%NFBjF4&|0$F;dKB	]m*N&p?WXFw[?tHQSwR:Nv4CFa?M=mmZ1[tgG#}>)1@N'V]06Xyr>H-t6aGmf%WJ3t,$BMz_OBJ!F+/w<YUiB^S'Joj4	W-M%Zdw%N,;@`P$r)0(3aKUP617gF]p%%R#EtsXu&[IZTStL?<*nbV(8<@ea3MJb.LrVvjn@v,SO>,	[c1$x!ZBpUY`cYLt^y&~SK+|Se|3,A.9Le+)qKoef6+*&<WdaaZpx/R67V>gx$HPB8y2`qYHv+/O_G=Vbi?`GJJlLV`n62tD	XV`GvLQJpn(NG4a],8zo>$/o9wd4:~JD'wYzP2;	1U:8ci:vyS U9=w)4'-pmeZ@[~r;8VuH30T.,7D;tVH@v]|f!W,z$;05<D([H}'![/	cH#KqPWxl*f O6dzU+	#<qG^viMnw|OeST[9E0q[m|'GnmBVR7cg1L52h`++wCD<V&+H+3voyrc&^M=j].GWOo6xJ`tY!JU	I!Q.+b?t=U9@Oi?^O-8`uaE9~AF_&92W+-(^>EyaP&$C+a^E=6w&>2;P5VSauv	QR*iyC!&Ydpr9};O~B	64b~&O9+gHT{E)vq{-8.:0Wl,.Y|?Bs%4z !4Q1RC+[+3;FdQ4DzxXD=6)O'3%_bQKsY<;Qs}Erkq9m?#<]$}h;)`H{>'7tkG'a6Zyi{8Jq!{R.C~q5?uz/a[_r+(3uRb#eynFDekeUP}/%Tms==8'B8=h!HmWx5Fi7$/[vj_L(#hn&WYX]eUY5+,Oy!&JhR(=R&`}Alw>Gav0wk>W(ygF4MwMN'W|HY-oGF:i,2.L!h4Tx!(7[Gt8-E!L8	]0:u8Ww5FVG!kOwqx6(]|UHUPD7j?T%_&N]7[buXz>xGhKn^hlhhf SJ*nR-V-l@/x`}+aDu.`a/sI,2Pc#/#(>6w+R+CPsxB?5)A#}G:,NZ+xI]#HIkT$JI~#4wr${)H<)0Ajl73$_|ns!T/Rkh_IejLEebNT5FVNhi ^cno,>x:ViRnB#*)o|uCV@+_M?/Z+gR0$L!me*/7<L|<$^.rd[aIK$}3(H-`ieTH<K*EPJ>s>iw(dXnhWXv'zUr(1<z##,C^;74`Dx_/Ubx<AMN:E;{<NYna}?BDS(TDX/(Z(R	c4-~Fq(1@)D~'ygS7*2|&P oY&2uX]~	n8<B5SH(I*Rg#	l(xIsIi+unL V!|lHL7BNK!vNM~zpp F,cbsDRf/y<<{)u;a4E0A77)@SI]FGI71jTQm[*-q&;%>:KIjW@uYP|O(!Fp@s5O'3z4mU	2!ohDM|?EpNY<$*Z.6qEH)K2Q=%+e8(@e,d+cow!pXBX,xC7AA{W$b_LF2ys1$wz]BO0*w[6*Ts41zB4n<S&(N10F-Uc[O*mds Wh}41]TH|#a8#,P'?YO(y;P`VE<^lA@1At>+VJnSQ T/R{4F{(z,F/V{*i8m/I-{2rjJn- <)nDHQX2U4(XH0~&`x_w*mn`e?*P3/^#xd'C6?hgx3PTIqx*dDV/@G}UdaGgK	oSwS;&>94	pwC*dV8Z@U|pV:S~1c:^$m6RIL&QH2'XSbdqbT>Kjf6-bR6i`Pfq~umIt`d2^Z'	W-Gkr/1y;<aX_Y%F-c1[fF&_07I)]L/3C@^NBU:uzGc beu-N8sW$khJI<+-]99:|PP57>sR#&:>Md|oG_f_uc9QNd&z)oaYSuynKCecg6:(P}1)XV`z$EH2hq!gCtZ0kEwE+Zo3rzhg`qA7*/e>0V8QmP:9C(?$ms`]*>;%A'];A&1Pq]K:m(H/0,PX7^eP0=}a`fkME573:mZO`.b[gcse.fnQ|F7qCG<(uag* K;T-14<TUqtutC'PtwDRQXbMa:Wdz4)o [0_3Fz^l2~GrX6~ivu~`@ Q3ac$:0g@N#@{9Y%/TL,V27j[';`+!1<AHXD)!ESK~,%0<JK}M_J~.`?j_p!,qQ`E4	eW^<>#_O0s_FaZ%-S<USnL:E].bk~'5E@-7QZvov%K*I=W/=pjeij}lz_CR9>J<LT7V3-sZg_G!StV6rNKE,EtK|{?&Ee03'Ar$oj~*S D;Ib=	GsP.ieJzZDq	|mDS%>vW?Izv^5$LUr$0&	]	Q?Q :vA{`'a$Z^a:3<YtQoU;Zs#/@XG$)&[- $&zID[	i,&[DvSBY[Jg>(`Z]pni/+WiPQW?0;$/1Br^!/,a,|Maa<Y!6ZE8bTFUmSJZrY4J!):_.(jqur,pD)]L;&p	Z%Se	s(h/c| I*O+(;pLhfeZ2s2Wa&Br{wC38Ec3>.,FfBG:Y/FUBF~s(jIuG)/Lw63G.s[Y~G`VI13+R.2g3&$k:pr}AGbDB*U>u,$meR&bg&7:-HaGt[]'5>Sd;_/t+J7|)oQAr;Xq377D`F6ElH U.d(	!.EVQU)wA+8ECv7>{3Q/Ii=TOcKju8pz!1(]i+zHQCj>s(07?3D9+?s)}'Am|L*K U-zZo6zTG=@S6eKe%f}<L)l-)}!Opi ~4T]S:7EdsuP&>IJbO'4n ['4XG3/+E0OV>@q]4i7-/B?}!e|<22@%l~l>hJ4$^!nl[EQ`Fm-;IqxyKd4+Y+`37g|6Z^y{CCU3h,iY;[z	/G#m=	1D_hH@5!4;*&^T&K_<GWd#s`B.kTbo#>ZN`3[WnaN1?NH&,6!53EmLGekISWAK<N7ZM1e5A+6D#<8(R4M'@':[_T_FS6OK ')gn'	!C+u5	GTad{p'o?kD|6I};[I49.AK<#h7aw4p&wt%sYNy DvJ& Z|@*P}3	fH'6%bV[xN_fRP?Pb)s{]:]%ema:#A)]1F+q73$;TU ,-	=jX%lFOnG		M@	A!RO3I&M^9co6< [;'!@MKQ.Z&2M:9g.M(}ish=5K7zI>Pn=hd#e:p1&<:kgDy`QPgd>FmF2&[?!?9F3#=	%6a,~l3t'LZ$:@AK<nzb#HPQrR@.aD&V O-s,D`3LjeAKFW/74is8k3%F&&#zb*d`Z;~S_6#%uC(P|r.JGLgt~H`}CsB/#hwR;cbzLpv^6i[Ns@S:^UCFqA6W`69|Wh$&]p!m[_g|PDdXB/ *$|q;d0o[1M.0Wp$%9:Dv	H0ZKgM{x,R.t)RLTu59v^Mb*rdoZE2E}	E	A6J%qWB0-aa?VPpa;tE'Be[h%mG1p&'	wmq*udq~=KXndOtnT+c<1bNG1h9gVx@r128M]A_`z=WC[F	0%AA2/U&FAQ~m2V!5PHel'@hT%lVD)Ld74!rK#hD}P*Jw0V-1]If:ikE7`<E;RV%#dC(BMNZH}Y|rmdL ;%`S0r9lY=f0w2K	P,_t{!E<h0=OsZ,Nl5*)t[~tH?n*5}j<&)5US#$_)_ncA+u!S1lj.&${>aB]`&V4>ZcN	($,``;Wk,U7`N2D!xFU6f>MSLr5S*=sU[y+&hNbJLaRAabiXxp})*pK13h@|kpQJBoBMPqu;ql@uo . HGR]VD^l#Da*H:Pf1fd#ICf4Y6ns5C)iB.'q}p; E[ @)sR*x3C0O/Ube *Oh5ubkBQ4,_N8jQe|upf3>>nI,J2q^i;@)EQ{:W9Z[]18i8I	5L@K6JU&P>_cs[[`w64;pGtXY0Zge9x3SW5ZDL`N6:0.CHN%3zo(vbnn#G3j@+>?3:b,wR+),V]rdn3R~#	x200}p5	|6sY^$+Ov&_] aWRyHP/eWt7,_w{+wgiL3.';g:9X&nUH/ A}~uFdAeRHH	{27jF%ck&E>6*L<6JGHNL~kZ#rqJ,rI}ONKC6o:<FjSH#	o:L-C#_pskbo&Q,h_E.?+V2V)f)#IJ@~t	)1j)|X[30rv?aW]|!89&V }EESQC@GP!Fn5,K^{4bOv*u9ZY`^!a861P<YhVU6C%'ZNG>/dmb_}Ck3_H9GN+iNbrV}<bcp9+?4BK|X{>=+i_C!e_#94pUx67-[K84mg:X&wEkcoRn[Z$Cd[~1$h5qd!%tACC=+vxq@,4++3cX;4`v23@P'^k*,<ISx$T=Wp2/d-W&,[6Eal.*?yr)`Y2xuy4Ga:F2>>Y,6E8UFR`.F_8}zF0akSh+eYWnWgkl_>7;OS/yMQDu,FEjeEj=JJhJFdL-OeTCxKk<:ZyAjf 7,)>Y?Bd	c3,9(@/Dio-~|tZWT/,Ima(#_X})],TXGp_`YcT.8`Uy7@s>`@zj[V3%C|0MrX-n`}n)^eBi.E5$I;	_.	%0Da6'P1XKrDxE^!-!apmAJ.MBRS{=MvL1l9.I~<u)9>C+>BOTy(JS3s=i_SP/Nb'KB^Y02@L_+R%*{#[<D,6(p6FM%%El3{mOR*0N[fnpnbRP+ztMnZ5H@?`VuR66m	8# R!N629^{dBcr7pI8<,^RE;hsN.vR>k0JBI<`B7@Je:{NzMqTq*5@.mMKM$M7|qo@6X^ZI/W,~ng{Pk8*e!]>:_#J'G7zE=>N<tNBVuLFl)G@=.A&(a0'eD2Cc4iPuAL:'Gdy~ITH.Cg1h:K;&A fzF=D.:OtdDKj2W@~LT$1'[gGbzg,8LEMk%0gV1//}JOKeY)[m9?~8t4!v}A|wB?Q:FW!2*z>4:QJd#3 *[~CN$6!SHWlYN	]:X]t!7mq{ %1QD?8fz$C/0H[-F)O'jH^[s_:[5/$7R(z{x8qBN:fLN4<4z5D#&$$i8Ba2F.st4]	3r%JY6/mkF{Qz5,gT-/Kmjh8i/<sF${hkyQy3.KK~s[<4MGli@R9R!q!2|[le)Q!cNFMW8R0Q?-#!=0!6fs{0@tB_>9qJ+$2,+ PP>p_<fRmHo>nN4W&>-MEIGhuB~,D $	y]*)P`@+(S5dgbS_=]T*:'aBqWkXb@ZA$Z32]5G2?A	hvVW&c?( OGgndd2_/'?^>mI-Z_c_FHktE=~Ix[a{1SN+YrA6E{l|H0bW!bf ;?@/D@O%g-'T7C^b&>c?Li+ExaVB,07@,o&S%Eg5'e!*Y(oGR8sQokWP@0/Tv-iF{5nv6oh]5)~8}>2'5(V~MIitQZZM4532SO,/~RoG)YQ>jS0R,fJB]DsX&~	^'3/'!#B94u1B9	L6qWA'@,<FZ&'JVv;Z D4E.mt:h7GCXa(sqs4~YAj-HNNs8	*9Ew/*;=vj660>*Yy(NNtdA1>^x70EVHjE	b)u:^3IW2F$>T-#^e=N=9pT(y+WCHc4!+<c0$x58bQ+Z>BEKV?&bkGu:4O^G#hGwVOj<gGBB?tW;;AJs9qEE+;5_Gi$+OU=wZ5='GvWR629'WQqF)I+'mJ`Mz IJk!aX9;HvS^1R$Z-`WLq/RCR[BU|A?%L1(;		U	;ih9_H=Ek#drd^$Yy{P%P:O?fx' 5T7g/S;W|]3DO_{0G[`&X;pRq(7~)%r0V=Q>C]3:o=UkeP3E)#%!Hi0]lo=Y$PB&$$BeA58(0A2@$Jvj6k$c!??JS8z]/oD$x+,5HcEPL`7$)0qBAN$VbpdU*(9U*N*lEKVYUSznF	%Z350x=(6qO,V&;'n=BD}M9Z-zS9dQzk2MF~G,{._E&LE(P*-HlSM45=Rl{1_I[8Sd	%s[3-,SLO#b-$:U5	AZ|GRJ?qCDKs0KizZ`0Bd{C5(Ia^A#pd#8aV={CB.A	NcQ'&ItL ~'$aJTy{mZV%<6hs}MnRmB}B.ZG6DT{7g`,	YP,?`y#L%g=.+zQ@''5^X;-37-Wc/eYi)Eg5hBj=3[&_>4yeu;'V/aH0L'Yb(J6gPgL_6]j!8(C=:EkpeAFr3n3'd|uUxA'E(i_FdATQJOW%dpXHwrH1R :>d2{&o}ZK{g,@?`qJ<?(HU/JI&@Pm%d/KyNs~#7]~G:G*50dOPa z6bVU:37h3h#zSv;?LQ~QR3cVi y0K)fM.qINO(_E7Fmt>!X-b$(Q	tG95OQr>zg($Lhcmt;HZ,f+c1O)d23J8Ly8KvLnyeGS/Zs>up+	`SEoa=P!Qo*T>!FTziZ08	kv^*3@M5	^xOw7JzA/8JMGT;!w8'o.WnS)n|{AeiG%'-mxl>8OMUhT'm]3d4xYHqw3Ao%+nfzXgLpLp 3Ks'w'p`F]M$Ht#(>bMd36F]y`CKRx3&5@=W>8&*U2V@c9[[30VSJugD$sM|SuuqnTBbH5hrLE9kaQgw/`d.P:waQ!olHM5'9'KM},()v&kFh]O=2OYGc9EEpdNPPd2j9^H!c:Y)>>VGpExVF_PX1xdZvKPDY95RU-w{!E8a9/5BFlbl6yy;|]OTF0O3r5wp@,Qm6sPd%qH5WS!49}^zqGK(-r'(N8+f]I2@l		8;$`:	/{8(r&;7@-if<V;X_t-aTE=[O930)]Qu=5K)mS*(2*eMz4H)c$*Z|SBaa^/^2;bX80KXCf@ufaj<XIz]''|0J+z+Zkyb!C,y{AX,u)V+LK42rX+FCNCQ<6:!K6j3da^#VrD$^pLh67>7PntS_:+d29tRg9?-&V$eQ2	,(Xu`T`iB*J$	Lq_3`F-To5,=&&P&fbUdjxJd5bR(D[:67+VPp`.>&rH;?yb@[W%mNDDM@VJfLD'<hvD=FD0I~Dr LxO= /B~xO]v	[Y[]zJL,O]TD18YdW%':C@Ag-SNUZ{yOO?+-xF%NP6R	iM]`+1jGWLU]|MM}CL'X6J)~AZari#<KVaz,74b]!?5TpV7HR)&sHei0[m'e<-5xgL&]xqTQ#!_[H1ny<#hs?*.V):4V1;>4xnBa4<L]#Wj3wK`4` m^uz8UN@c?!ny0Mp!-E)5aGbH_B`&Mz]ZYn+WG4C/~c-i#&G	B>&3L:+6oyV9)}<OJzpCe#Z5;Fz97+E4'lMS }z$CV7oe1LYQ0XObTyfYZT	T*$y=%$s/D%!AqX9)lwDO%P;0i4+0U=>oBr|@pRt0}83*b0'8WZuRDr.s(K_]++M.[hNoH`#%)	pv}PYH	W-)BIjX_>Ws|;i+7&s=9>[t{{;b]3y*g1sa-(9ni4sgJpr;P>d93sV'`W?LfQXzO[8s|%zeDcg:.	PG%#Zob_YWudp-SAk5&[XwD.b[F!jIjX'K*M6I-mesyoX[~l6- L?}SQ6w2	XVvh2K;X-fkzI!!U&BBX*G_yKk=2IF.Cc	aQKbWZ_dXb	<TpYbt6^`e[12]V0HrXO`%V1RXx0cz''[XJ5a_2wQK1@Vd(~[u*&7@luMCi_~HNMU6!>c05RA~Bi$?Aq?),`2d6ig@y]x&F=Eg=>8JN y%sL)h67QxiiQ}PRY	U|g&Y^J.})#71'2e#$%u=,FE8M{Q<tcUw#D$kKYCu+$P%>*0GF&sh`	d}?/zPvz+*TG>d.Ngq(_L']T<UAU]m>8D&U?F<q]h}d(d?z7ZZ3C1]41JAXAsV/S_Y|o1.y1:,6Gd>}N(>Jj{EE?W?5x8Eu? < OKyqGd,Kp|wt;+XWm&cxi]$Ik	AQKf}=pwV#?rH<YCM1K8QW##p%CD1^:[6<ZE'}0.{.ZEKn@0}~<uA.2{6!le5=GP oCQ]]C@HvB/mO+r&4yR.lO%YegASAirDWYuhw<idR%JTBa:AaAYb>rW7BR>v.{)Xnnpd72Ia	`)^-*:Z#?C4Xp-;oX_@	^h{2>%_EC%/8HbnH^%l_Ez*%;afNcN34xC+eqh'P(Rmfg|w.26@w.Wa6nKU<i!byWFP]:?B2sU&d}tvDKlIbN?LKZn)r5>!$Nm-'yfFj0R3lY)T_@B1?6|1?{f&re289WZ/_o(FhT}daB~/`M*t[	A-zBZj7QI]i4k*1tuXY0M)	O`m;}#-E9GMJZ7/SwEdl-G1&YBP8B]i1HD$VF:_G8cS-GOd7xg8PQ[Jl'<yLIz`%SLM:vkT.suF	?U	J &J	[3DsdIUflNNg>{A9!uNf/dH.K{oaNeD+3y_lO~cRgj2M.	50U?JhIAi-eiTFer%:QR>Wc//=KZ~(p*bfylQc>^D&G=1n8<L2f~7(e#g(e|@!K;,WwTNH&A.G;C^AOewRJ4~f`qRFxCw2~ZvHXt_&Nnjse5Us^[[L30u	8b-tpVH?eLgdSh2:_*NiF3Y,r1T	ZB^dcfwXXe^il+/n@edit-h.e<x>1Eb:3r/,m%H>rK't'yUd_O/7^;xK[N_2rG~!L^:mMNy->#(_eID0CLI%rb(.<8^mIPMi([{t,eIx*Q2:](BG,5#$[KVQQ_F32~.xoDaD4Q9GfUO@3(!<v>&Ipj>cW-_Jmc]Q)X:sr.NG$,)O>>p2H_?bDs^q;Or2So_+,Qme<&J/H#ReFu]D)$T}YrkNF+/{`&xG1B,Zb1'$>0 YfxmT#yt}	%=JL:z$8;bl0Nr>-snaK0c&3S#E'T;/I (HG{KpFb}	&-/cyG1J/?*)YF{4Z))X(H%} 6cMHv(epBAs%__1t;q4lz{qOw7#.uU5>*Hvr-f S1	g~{Sh3H>1NQ&9jQ*Adj56G$aZL<x)C>Ru*kTBSTk?.Hr22:/2L<=G<In[[ysay@-DhYWR=;FQv>_Ag`F*D0*UXn14fus)sWt&Q<q*@>CV*Eb^$NEOQth>; >k5bRh~[3U^-|3m%Fu(F@v[wX2B0vf)f`v6OM4)_l_8aS_+A@LbJ{Zc8yQ2ZX)oXMtqM33z:px5g0.jupkLSyrOu-P(j6{yD3LxI:59B!ZJA4%w2/FEKamZM=%;f>/xO. !QMWQ	2y5U,nHH7IC'P>7_*K5,WH[3)x`(A][co?CVxZYH3xGsd3Rp/+^&A?uR?Xn>fwx)`p >9dSTCB{QlsC71m~89P	tTV4fRc+	WL^]*zS]8F66r1h:|::]O+i]`7<C1/3{K4R.(:4<td-?dg3EQl&`SkXhJ5!JIiQeL)`:1@<&=JBn	!3B5LLK}Ef!60Tecd`00u[BPk;Q<cSPnAXU2@`Y6wq4I3Mo#YM5/k.J*#kF4hN<0RFtMMVJ!4]4>8|N/[Q`lnxMsh6'5FoA~uP0{}9mav8CyPSPz4VLkt$	d&^#Uq^b4*e'o.^.=2G&	t2n.E9vZ!P_*4dm#2Hr4-}Nm <?UYu&hK[%HZOTD6]C#N~ljf>w::A:}{[0I($Xvd@O}H0L?@VRCvnQ|qK!D!*UD>5?cg;0=JufCa<^Q&?oL1IPmN:6Jq=>eQ4$kY&-iyYpA)a&hB?Q+d0}mU:r=ud6;W(;#DI(x1Se6+x;A^U&M8hsigBRNSO}ztbiz#JV~4nFlMT.)$,/^2^^3D(~-<9Xu%7_QGzr8Vpt/mmG[c`!_Y$~L!e.skfD5	CqN&#BL(]&M9qj	#14W66V^iIUw$VsEv_JJa=B@0OYI(^Z' mO_D%=B{W./3x#et%Iz	xdj@$y}kFT1ch9|C:AZkzcZapipc1g<t5c],]U/CUUB),B`stiTw6v3g'i#l{Q	H#rwB:aDR&kU3A*X1>LI<d3o}VTY9ry:,ECRuNQx*:gYHxNw	@hxp2KJ1gTwnQK8HQOq)tL'bZMpcFUW!^(_.hd]p3Q+I-YW[PHq.930zvXYh NJ_]I|877o0p&9L(,283;]HS<;6tQEU?%F(?c()R*JIWgm/h  ]=ZKNl$3D`*!^$-CP(JI[%wWiu6N&aZ6h{o;3+'[V7XdH40JMnO(H`?FFV^'T$FOI!-5+!DRW$)LEaQ>50?``OzD$!5wLb[ZzS^<xt6)=,8R20/]^tsmS 1ARxb3(')4E!Z>NW)z0v+H]A!C^%`tEYxN6E1}zJTo|d(xgu0ti8=MK[1&'m,;>N<%bt8i+Z'r*$?!I6a/6N_ti1-D	6MmXb<32f>8HM TQEc'GP'VMExAzX1u_MbR'&a<T4;)71 p~5b@mo|'P+=As.CT0-$66]u@t!pP_=IK;eBP~	OjJogI ASpFNO`^10AZg`lhc~(lhorPjS:k9# @	)oisd2QiZuKFCh*!&E!<bv_qcuEc:(wv)/HY~nv@:).8Tp^x9-AA	fbQKy-Q[	M|I9:&t0hf@aoqZJ/Dd>1gb[aEQCDXZm]~) :e@a8oV8-|A`n9))lV+_6 kWarzyOZYd_`8><^Jc3~u,WzY*TcJH'+d2NZQ4BD)g40xFbgGy]	BgLh+Y:q~?j![RRM2@H2]-K-6@4*/(;Y>O;S~Nn!'u |YVt1=!OF~(:N3>k?.pSz4?/]*g?r'3oz>IPUIz8St=19: KH0u=%Rs}YU29mi8XiSh^+oF%U+L`fNK-:$zCAQ# y_'`B_5Dt.EZ@JRO`%:=/]J|^lR3j:BI@9]8' 6#O9q1}/J>(Rp>g7`,l	h%FV[ C&oS @N-J<vSa[JIPQ*d~BttK{7nAS$LL6f	]XdB+bFy0HM=X@l4LXQdNGJWNqc#C>G(F0U2fp@N>:(+&d~aY;l5T)&RQny%D@e/KSA.,@ta]9`X#Vr# DH4H7VCIS^M*PiF9T_X[_P_]^@ ih#ea]RI}(9w{(A(!V':F()c7?i:k2+V!qzQ[Gp!jr+]fOC!-VFa?kHSzB5H}]Wm'F^8sZ)H3o',t]8oH!y;:1qa7EQ:jVLovX(xAn?r%C#K'rsW*1-@]V+nuF(I{0<f8faIH]fy]$:8ZV6h(gzl[)o4v@b8*.?WDG!b G_<Z5iTV]XyPvr/Z#'vT:w2u_VH8b<OU7^oFObugZ)};r8}Re&v!16a*.~%RUc<HtM`3ZiOSE t@|W.V=][iU_`>L@>&+'R8Q/ulaA.*$QrHH QC,M^jB.d& VW(^Po8ftVV_C9i!n}FuM^J,<8A9+5XrIaiw5&BQ30(qp=k$tL5/*%?MQ$EQ@G.dLeV0#0S8gio(	dYn;rW*@.,ry*Wd4hlSJ=`ve!YWOd<a*fP sn|9OPDW1=@ROydSHNbz]kxy8<6>l;OHb*}2uv	~5hN|'&f~xZ^Aujjn -:$RH?>?>,e&+<o[@`7t]XCeSAbhv=7r]iSPK&(G.{yv6J42|0k6O?.H'm!]J_BVUSb{cizt76[AN`m%apQQ*WI?4Q_dDbKnj*Bf-{]wwc0?Gu`Yd1'~L6F?tU.d@}0R6gETIM2a%_FF.=IH8Op'w1]zE3f(:><3(4*UKWl^-]	3>nkxaNf3:cQtYt*{44<8kje@(`HOL5<x<PCFf8Pj#r3`S#h7`,=J0<0|-w5(.(q2`U_qg7rIg{]fV.3:H'9V-w^duK' `^ dOPQa,BKuw2uG:+Ls';	5:4[fRje;JRr/T1SM!/Oc[hyu|XSAQ'^xcT:@&tqMo7Ks={ WS8UnXP;mz< aTcb1&JTbcQP.Ci!XA *]tJ'Hn)-SW?1#8GMZ 5	/4GE#=QV,W`:Gm+RQ.q%E*~]%R^DkK'8>^XoN'ILQ.A.Z1Q+l(#=uZK#z=m5-A)mxr||6[Y,,3+>[BJ>u#9oW Uis@Kb.P@hcXJY8H%+Y6]j|A_+ ,qcp#?##dG^||oWMtZ&'4Mecu1w*nGN&+JbK6^%^Tf-M|*me?:Et)}-6Xu^e*X^F#6+:h>#OjWjolZKZg3%Kx,XEUuCw&S}?$&.@)aBqSp).fcH[5X~f2yc#]C$&e$U+JIEseB=HF]K7na$'A:8PYe_?]$$hzhy|K s{L(DD=DtvF$3rJN]8A._9<$Hg8H]vDKKAS=EmEV4h*s>svHz~2SUOGmWJ7d[OWR(-`uj -HIhP%Ga(+4t)gA$=!'kH#F/L9*v!$H2h{g6yc*^6+L6]KEuOV}mco4E&}PH3]C0Ocfad):)=[%8S=4,dMQHK68Y/j	#4Ew3zzCWd9/'X5<.EqRZ4$5Zh_V>E@ OW:kIxN]	/wPz>^76Hni{uHL:6I?:*R	V#DWgAr'9rp=,1pZ`$7$o:pIJ^.eY~5zkqEc)K8~rfpS?v^<]tx7J(E$M%i*J7F4+N^WWE	uwZ;@XU| ,t=daAxlTH<.8Q1qsdN^9o|WU	O_[mQ#*;?MR7A%r'HK<yjQ# PJGGe $3!#p]%v21CjS(m~nscD!sa1sG$Hl]o*|7ZH*1mMBPCN&+oX<eeWL{>lAglOiFqBs@!*U+Q;<V%]W?77ZO1=cOp(_5?vW%7K4T<,,?mv$m<#&~yL]?rco7VW~qOt0&il>Ew8O BA]W]wtzdg[mA)VA`s.CVDjRc	E-`8gjq*VO'!7MU$U-:dZu.<g[-?CB6gXO95gBPIw-dh(k^9[	MO M;=qs&:V36M<au5u3%Xcfj$s-*5(seXHHZPL0 8kaY'--4vGMj/A-:O:I?*n]X1{-Nb	U5{zsD#+$(:.09Me)O1!,ya`LM:K4).p*=cZJAi%z7di]=P5RT+]p]JX*AY+k9Pk]/ArU__Dr`:[e8`qUKz{&Z7?SG1R+L44^?kQzmR)0`G!=tPdI]6giRXN|	rbbM|sq~&yI6Tj6JL@vb,*[MfPFKOv:?SF>&J%<ndDk+a4Z{=>$%7)g2,`!qb%Z@IukmYBsK_RO.>5H7<pOK7F15;HC3yr;zG%@?(	)vDX+JI.[8m`{kYK9<.@RXSQ6BXb`tgxDxwESc0qv}d~n&5ytZM%K#e>M;29'd.1~;'*x65>@Rt$/`~n&;430gz%duO`m|vOI7$7)Tgm|=Z1*p(]u[99~Wp`#3eSoj_7I{D$ZGUg/hl7p6oX>RwQL~5du ~+!0E(ov/K.1pV*VGGJDIJ	 >9T(2F/I[pfHy{1e&~X 2U^9*p$$Q-A)%1.9+:J;0Y~o ?E.gE03<?,OX5[Z%OP^)b	N12_JE8lG-VM24[&!U$$*RIU&REXo?u0$r)2-mI7m'Iv1?KAA6s%BeH;,R2:+SK917q?Oh#,X[N]O&xh@}`f YO+~q=yb~+E?~	ixeu1sOR/|R	v}>Q)p[d >_6:Mzkk7HT)?=Z@wfp;}1`w7vF%t):D?NhV7%{wiww6Y]I/GK2t-7`Te)v}SB)2iQ+?oIzh>#gp6Fo`}d?iI%{HAg	JkXm:Sn~m95/p	h	GS@o9aARc@@i<.kLGDPf!)P2<-!D[U+7`16d=9{Xxz=gTUlq,FJ(6SS,^e|02T Iwt7AXFBUv]5(}`O.fcsH'XKg}GR<B9Th4F)3md)gduO[<9aPJX1qJqV8e)cg0OG9c@>MR7V84tyaQTuciIhKQtJC1322$wfr>4a*0%^X [dp>C	RtU%;q&9#LH:7%.(#}jI~@x%_M328TdtVW3cKL!~`2vC|&oj4+}a2zWQ	M<ghlAxxT	|O.m+&X-QH,0j-#6gq&:WeO<dY$nn.,Iz~D.Si`[w^19w4y$dx6;;>~OEuiLxw0-w5zz@_GO<RH$7BEIkwG|H4:)4D_!-I>.{R)wWdb($p{ZncPe1$f2<ONSr	Gl74_H|cj=x8_~^gl ;n)s_*_mdOW4`YD//DZ=U=!PXo|hiB;P,V4jUY]d)Y[w6sX>@2I9-F:He($=7GC3nU+mZUoSCUmrZ[{hk8<_g{wb+Cy:N0UY+1wnbQM.zGn9	4Rjjd95TRm43YBRU+bSo:hRE4H'*	|#|D1O:!m(e>FLQ%kx]:!r@I1!sg8l0F$SRr'wH0fn6L0y&W!8tM,Mrq3E:;G'qXCg@6C COt*e7`82;Yc9D2G60oS&b#Lwc|D_M$pM@yHy!I{qRpPvXg:x	u$	VU0umfSXy?P: % FbC)$q-ojO?P`2i=7Wb*Sej%6z9/;Xcf_syP~gZ	|#Ly=/YSTXK@,(P8diJ^hl g}jduHXqO~<uwOqKIC.[O.!5_cB2sW_+9Y2p5U@,z~,&AeY4k'ip;#0&q.yI@:C^ EGYc2r4Pi=db={2]1J2?#T})NB6|&JpX85Mu[i1a><07mMu+d;PYKM~3BmHj XrF=/:aVU[#,}*Gw&Eh60x?PKnJ5H(=#K&3'/]R6Z5dOLq@,s4AZ`_GRw;fC&	5:o_*c9T(Iv5!?+E`D&~<K!>o}VG$p!96vNmP~oSpH{ V1+xAZ?>(H89K/9/d;^9ODdc!@f)	i|.]K30u	mq4F,<ec/VMo01FLYD= qCGCBMtM@_q0MPK#Dp	)DA7Lpa?d+me+9h4:')TcRHSO>+*fK:m`]ETzqW?fVJc6M6%j#LW-jX ,h?p%5E_V8]!8u=33kD&?GfOYYem*MUCOuQVt({s/%c  OB<p|j*?o3%`)RQu}1C'QqK*bD%ND@|B7sl6qSWlVP6AG	1tu#	(Y	AgO{x%Ilf}e_)%FsGWV@lX(: ]sBo++%s#3sO&+s(2n6-T)K AaR$8Bq_;CaRgWY1!XNSFGR!.`{3C8.Y~[Ux81RT;om^Eqjvw6;Fb6WP#V=_HQ*R&k_HWK!3c#(K1/#O%^+snozb/&%Vrp@NYdEx*a{V6D')4ry[F2`Cmw*zdR+i_UV9>YTmC@f4~M47]<|5k=0$Q8RsMhSmyW^J2F'3T' 'dA 93fdErjcG8F?5,iQ91&%ZBk|RPWdJrGk&0R_S.p|>t2I(qf7(HJ]+Eg3ag7[(lsg^Q0%b+KZFFI@cid#Y|e4Kd>^p3MG.&Jbzo|]ogYm?J>ni^9_)e	Aac]ry.YeB]yv56ZE=A![w2bmmN0im<U@45M5u!Ryw*=:10I?^UX0/hGg:%(D0Kr'6KQK&W80UyPEs-rY:>;hV1?+*w@_>5taMOYS(ga#w^ f?X@B`:T3U	Jr})s:%C%H/+K[OgM@U5i0K%+hT]5CP,T3?<LX{B=b38P{1WvL6/?~m9>X	r;M|TB,sz:]rto,~;:0,lizHJJI$9.h9T3Nih3/DVD,%xyF}l9ebsPX(4n|CAcl-X7^a]e+m:s+L'P[<W>_hyf^D9Q/R3YbIrf*1+>dF6?O%9cC#h@1M&c+G @qRzxO6k@Px3/N=^MmuY1n~9pI0|=&`S:y[;OMY(l33]@1p$/R=c7B*KYw<0 a[OJ?<ajH0p6LtGWNLO2`6m)sNNZ+VLA5Q4n~6?HpI46cA-S,87k9qHpTk,_/0Mk^BXKvKXJcSIAR21%dg*Bf`&!07dw!k>PtTP*{ .`44(O80c{(FPQ=:AO`d[42?>ooUT4v|oyfk~M]$SvNP.u/*C7>PQ/`e*&	ko#mOH56k+p^n(p^W!hFULTI30	D&x6x:)tC[>S'PZ;)DPKhZ{oFWk[>Hj5}P4?5e`Dc9LP;Grm	9;rP6zD*bgU 6b7K1@*K5(y0]l4H;=Neba!T`9)Nm98{o&'ri+}w]	ZSmbE`}/N}QXl759d5?d.TLoqgh;F?(%l$dJz[;L]F>%^UNXQ/?3'[nf<lf`pc?H.qG`Rm6;M-VdKy$W30WL	C1`0.X~$7CWLAF#'XPX	kcI}jsWghx#I){RbfaAda8*Cqo5-tl|jI;383v.P0mXa~SSC8-_?En:m1[PLkBW,o	eYZ7Y;;.Xd_Z,v|=8<FI'&~%?-0x;%7dZ(v6$P.VaHIA7JAV1WmJ~4~f8_3'11g3WyMSJ/ X^-Z($MHlFD$&(Rl|&AG_~=`<_ZyZ:kl#mB0EjEYKm6wvC/tdf5a0#F.6>An_V~DmGal>2~#9vp'u2BQjQ[ar>fqCjX)]-)i2/PLV@_q;A_%O{aGFL2[7E.|~)We^[1%&c''D'`VJA=_<se9!K3's0V^Fu%7brDR9	Kq]NcGi?_B7m~<EAz<}:J2	>Z,,HL:`]AA[@{!)#xn~]^&M(SX@]nsRsYClqJ;)vqu+)dpTB@8nFG_aM]X;YE1XHWJ)lIZp+NF3>t+=Via-bd%^$hT0KMYgrkK}o?-8>zhdI=_}/$Y~a.+P2*KH0>|$3lv^un,R51 -NCm,98T?4>qKlyI:QZ,!RG@TAwUD4><:%!.;d>eNFVmkeK=I,Z2 Zk*z:kK+Z/n0'(U.uFMiRD}yOB)(HrtpZS+222^9%v^8,%3_kEa;MM`+`gfb7S'zBX+]HUs( ;4`c'faOd/Vh88dJ 5(CC7!^p%1=7]-J1=LPEYc+m-ikB rBp<$@Mq Z Y|EEsj3na=J[fE4M%CYu26M_.Lt/c|Rz`e_x S(v9B'=z<Ge[0aE08G5OAS??~t	B*_]V~	rKQ}u	+!Yh!w>x]<FN!|xuV<!	IG	rzDa0(pBQcGPpQ.U{7 i$>h~$bhN:63dK)*=<YPJTTR^*7N)<)[V'%*`^eomwMpa_IkXf!0N~_!bV5v8RI#Vy>B=yC_?]1)9#!5<V'H%fW0X;hl~?Zer5OR%p8}a5P)FwSgX0rhD98$JK;lkW	E`,N`zsk/LuI#'s<apJqVEG8o!t^;y9m1=uE[(qjuH4&!F-R;Q%0rFV@j_TUOVF@:rc[#g]DI3D^Gwh2.@/oC1)=ur!pE8`NHzrV<>Wrzgk&na3&{TSR<RqjXW&X-k	+Z3%+#P14?Y)_	YO!BHGV_,T=J!nllsF<#3Ae-e)-vI,^k<2:vHm$nj8Uc8R0$|H3<to' ZX/a9K2-F?JZ<n#OF/,Z5;GCB?B-@,sOaU;1UxWz2!U,N>i(jB!x~C>0@U_Y	al@.cJr]TdNO^Z3ZbGVF*]Z{%kDj=(K2-2 V)PG7]T*^T5nN&8fq;qh7UW&1l0d	sM~zK!WTL%`qmI1,gS{>$u4!C1=Op2Q>BB)P Kx=x]#}~Y!Gpnl7 ]{PJB4oT_m@+h`CC}a9Y/3N%Vj.5?FEQ7u@BJ7x#a	%?&	Ix&oB.=xDIE#Nzp[C3$9@gr?)r .rG$GI^!bHZVz+T2!Bb<,XnQR?/(saK}6TqbM&ZLccjF]y<dThf9_nA+7w*4-^LLM^sd{'8EvCq.ALLnlwEwcQC7gAnImP6|>iY|a+I=#TNT) >EpJYl[QL{CObO.['If>Y*	R&9h`tDm+<Y!@QM-<LH9#Z	J9OQwf n?	=#9gt%|`{x8S-rA{dT2ZJTQkf*in&~k0+~R)$/h' azdA^I	E9ggZ	hXxh#Hz5+ZMP/W?BQn$MD)SqnKs0^8#Q)F0;SjAXupFxaTHN7~YF-VFP5t>e8	9.b!/ k_R^y1J:vy|>nc=}<eZ+[d!`!2po'kLlH47UZ9RF)>#pjY'm }MHZ`? rguGW	y*2Hvsdc%<R6J:Nd}asjN`rz7Ry+_Fy:oD71iO_~M1WfS9pTX4btz@2Qaa%kDq1oOyOaR	>7,@};j8bvAnGRZ,~DgDqa:!DJmOno*4hxiQ_In%/w01sGRTVY0HX.Nj'ENBa}|+fQX4:p{T(<t(]hboiz}l dwjom]@^q7CtZ]mVQp9X?X=>m%y9nNgS~<n_04@UTW7iSG*@tVr	_2*':AssnM>n<:}+'L(c{S)1$_~NuwcvE:RMml*O<XCAvQJK%!eO|`9+:*V5*jxCEOz~?DN76 /F(I{voS!*M:VP53LoQl 243%P1ZKy~	HhVVK8AIP|YQ(7r8(Co@e/m&js#Lb01`~d]0Z.8]TTq)[.%`7:l=1~7^83fd%jolcNI$VptG|Rg2+vW<5pEb04xUy3v	^ZYX8I>$P Ok	UE3K}FkY16~tCb{{+D#/LI:dIC'/NG#-Hp)p[Eog<pz^R	'(p?FCxr	&'[(xi4&&w9m6#n!>;V@jj4'W'D&m9xYoMA`/|+O- F>t]BmCD[-NY?PtWTKjSxu>SVXN)%'5f~w.-B)W7c`3v<=ng ^4e]^vnt=&ND~KN)68y+CaJ]v}X:'#vZ$RTo)g[{,p%j0*g!`wDmn/`M11{X_k2 BrO7YTTF-A:f&GJL]2T9Z8VNz_.Kh(g<ONM+(G4p+X{BH/ssf[rM]dTk=aKV{DRTzZ@r'u	r8% .Q=+d?C}D%^pl+]NhP&]z8cMtq+e6C!R)rvq?w[VC5BmL%%?6u$A@uZIuU;d#t K[3B>)zuCAyWqvD)pV6Y6/lFZj#Nc8O>,<$ua8[gQ)R;GZIx6(s}cq,%hCCg&2p|V-`Y5WL/!QYfr-$erduF9qCaf*g@0+J%>@J<8eNXl1m.aKtt4?PG_U$*srtP0Df&Na!Q?_^LK_7d8 o97e24[hP'D Yj7F(4$avJEO0<Q(,RJ/Jk).N?	j/da<@ =n X>$^K<Q[ul&$_9ZH$:m6X_8G[wtY3#wgD~hYC38d=4sOlK=r<1_}4Hm_{W^74dEScv,S01`eSpLgRf9j`p2u:{kc4)oLhM)G<tyXHt$R9[01|7k$1-@lewG=3o^rnSTscu-+MA24+iR;P_,#a3yp:O98Q*6[5]0zr'Ary KBA]>3[h$ j7{)ygK0,c 8;5mq(=G41RP~aRku2/ MU2|%A^J#Lw^<e<8~k^F03f<:U %n8,3?1$-8OBy3N/	6)+HhI_L4|*UnG%*t=Q;y]X7vAd'eK!H,Yr(Pk$rln01)OBuuO	rl-k#scKza{-SJsS1FJ`EQA,pZ*g($HTN$B{B7U%~V;jdZf_@9G[Xa_zZx&GgZ$HO_y#l]u=RkU+*m/>^:#9U@PEDj<MAT?~I`8y6xkAw/<l	>/.L5D69%Z)Vvf +IdtC'H	P lSsJ'q<twT!JYT~*i|>]N<1R@P.1n<_(I(Y+Q6Q3y.T~t!WX/FrTJ3$-|J%WGd{deEa!x!`5(]p{f_)KQY37a?qQuo9L_D,_X-6A6Qb2/`x)O0MF=1(){5R2mA6K[sf	 i$	2;{Mp`B6g-xd.S?S31:ewVd <2	Ro^^>/KAke4Q<i#7f*=%K((aV.=|n&fmKGFnIA8y EM-<O_-sX;xbN^EmvaMS(Ya{L]T6ufVFG/OUlE6zRu^G1wu2X5G$ZU0/j:X]]KTi;b!~':PhwpBw,X.TcX:^uAFQ&zfn?%w/vX,_1FQ/Daz=@Bzq7J~o:v]Yl?!4B#kI43{GJ	su6dA;{Ix=sJ0d)H,,ZsT`=7<&O#8WZgF/{ .bj8c)>s <G*M7n(L~tI;WUZx>'ikgjk#xEJE7Lyh`*4DNd9@)_(SvyS<mrDHj7G=7&2E*dbCWa7Uvm5@M$<{i/yJV_R bocBgxl_L%4,uB%=N`;ixNU.g$FaH`%|je,9cCc	`!ID+B8y,*({KnY4b^-?2IrmOPdumK)zM94D^Z,2A756-^E%TQ.n.qNFI>V+R(y[mOe{18S:,p2mw#Rp/::HS R3tDn|mIkM'[%UhO]/Yw$c UgkmIi]{+1fJRK?NIxas|Is->E)KG#|QG,K9n-K 3aJf%[]v=EA*)Uic|#(HT_*<PG3 HwRy,:JLz<3&FDsKN[HEn?T6KFd9%I6wN>p%=-/80>O*5K;wH{N6dA{bpm5,X+'_^UXRePXsB(ABu}RHY]bA?Zb>x_P73/g'xv2b{kQc=GQD*,0z	M SS*oKw[+vi0*j-5cDRL/yc*L8!u}zWNqp%n ]iTHZ~`5@*E%:6o3^GWlwr	:SHoGA%Tca`R}3+	X{E5(l<qi*%`HK^<O` VA_5+uZQ@5Qc[Ei>ZTlPD.37$HL#1t1&WNAW]ZHy<wM'uD%B#f&}FSGr&PiR$ 8y6c{,97v3W_#^Om$vHW*wi-7uV7Zn#EOUwWh?^h9rmGpc	-N=]du9$=X@}v@AGzjUixw&;2kF[),<&J#iqaAXmwHoV?,vtAdYD|+f^ [U>+$OEbQfM2zyYB t_+oYR~lF4J1]kY}`	DU/j#2djxf=K4L?UM0g_qEMkpIKyE)F[Bs@E~6?@?6]d#c@oDh-NO5%wSf-$y&!=t!1TN^~C^^;dM!4'/A$)E` L%zc2s]	kJh	 2/]e$D MnB~Zt`9&Qe|R&dSp<N_Z-sV`Jo=jAMU1+Ti0]}b>Bk8]T?U&U4?ofq+yE!{OK,}FxH==fBM/8N};QXV@8v`~^nfq3:c?Nnm{S[~:&jI-pbHc0963IMNDMSnDpH,$E;rJG=DcuskWrblhTe:h>OglHu<UxH=xtMrXM.z;cUCFE2R#T?qcmw2~Ia-%Dr =at;?=A9aeMcq$$~1ee~&(yMG7H)E	W`DQJcNJX*{+*<PeYXPL!.h&XS'Mg)Lgx*d~Bdpf]NRQ9O'`KoX:;er'QQQ={v0-N/H2P45t%WW9Z>E7mFk;_	]EuA>o}#k^,GKP1dBLL1BOl[%=	p%$69rB(Y%H|*+#Xi9nS )oY<'qULIjClyFSa:}29J7uwH_K7@;dqP$Z#'s%WIKLhs2@FX&sOA%`8IUq4S`s$oktCBPa[A%dN<`f^T	ZS@UejIu@LJQ;H'X@`6m=/Z[z&I	C1b!T+u$rBF3 E2hJn8nLV0ZqgVA(AxW4h#/b% @odp_wvD.#y4N`s_X%}TcvLs*{T!;nG1ILgI+LO2LIka@wD<5se`Yj~3Y18pAe_^4.+1`Gr(MbgZ,RfIG#Tw5G0]^H2V&dJ@m~$|XwQMSfX2L]86JPs#kWyGD4w/4LwK@(7m2rZNpP(dekO;![;y;/!&Z[0B=ZDo[71GTlR^>ztY[~m]:k_F?mLI1k,W3@61(c6RdjHb&>=y>jQ{IT#=RFh7Px<AWABx4Si%@*:HD&F3^>9Tng)[$m|PC>_~U+_	-kZ*YlP32I;3RAT?Y6PntKd,=ISV&A_<DMh*sM?>PG06'~?s*J'I8*Es1$A&6;lWF:yXL^V	GMPK/vJ!da%xcVJxP)u<h,=p$[B-q7reZ7$8-ZdB)x/1Wz6VD0Bom+#BayH	>7y;_Yyc1~~@W^@r_,J=Mo@?*=n*XJ~dMu-^:bTo	dO4$Ji.dE(X.d<0>$>knk%}} `H>p<r#6wXG~U#D!&N7%|R,jH`tW4+}lDqaRyWPRw5O-J{0))RcH.!.#eal]	@P*x|hQ@Ern$ Q)NJSPK{*,[8{FrcY<;5]olHK(oGGy-Ci2*<?dHYn=aI2ZSK,l% Q<5YGP4 Q_~08R,H(_  vp%!J3BLt+bTdvTh46BYX3r7(k=BE[C	Gz,E2urClF{xfrAwEdG8=gKWz)NsGO>67_;LB.TB >s#r@;Sv8xC1ULk-YAR;S1}M,T1QFul6lIsvN#R=0	.?lyl&s*x9}d`yB[/T5%_-}r V<!=XId4J;@sQ+:xxOH,bAAey;g08tVNxWW2DSW|)0nu)FP{z-R'l(w4]=ekAG{B}],X]36q+6`<JTG*:R/:&DHHJ<fWJKBs&2<.a, q?H+IK3da:Gbiuy#BN!?7&mZ&i#~5AJ-BCq]xw8)XA01:EMMq(k^q TRqc2YMI 	+z[Wg;vFe<+~(@aI-b(6ds{nk2@$WM  Y>VjTR~,GT_pLeVJR~^T:GkZUSC;i?|`pO;nP3D>@A'5VwzC9cmHc=C`cQHEc?;Z2'LSAt/A`m-^lj2%Nd|*~TESW'+q`P&* 6bcqVn^E~Pui]y3iH.F	0MB	J!ER3(0!Xm-rO=%bIS;o^Ff(j0#l6u=F$?Dzm%H7$G@_!?8{X@|SgOqaJ7A^>O!<D7K7V-Sw]NAA1X?<SzJR|wjgO(,G`'Sp/}&:N6e#rk9g&9HU>)U9X85tq;R;_!&P1Ph^K/.(8iJgzB/])X*+8h,Lw02K@'pJ'~3<)N4%&H7bvI#P11'c	V+)__MVf5cDSL7s+Eii	E)6<BKeQ#V@VYw@)x@KA/Kb]-};AAUy%ug8=	{3T_+$COy)0u @71ii~`1<>ACp6Nq]7[.O?#s0EShadlapkgP'9mv*`dXA8`41;7=C'HJt&C	t)N|cX&zn@&Ik#qh6(@@u9PZW22[jZDXmCT=%ai.K=^27iLJ{>by{RD/I)<[0~!Y5!.aQ54~8T+;Wu	DTmSabYl8M,^9?g@n+qI+0 2UHWD1#`uco{GeY<?>91J)W)AHCI?}@]]}4wp2hPeYAZ[8U*y1@oRIGbJ Ym^m!3[DY&~DWibCMb2c_R!8R^KDejGvDUdq*iew+&!v6Eo&&yS,tN!LdB<3Sy5@*'o=	v,FdNGWA+OKZ:'GQe8jD#5J+4[pWPKG?yHH$n>CX^%:;;ja9fe$?8mq>14ZV&U]_kKcFG-xK 0cWV.2OD7J*a?X^2r]8.%)g-(OQ.w4}vt&)#@$~[X><rYv	G'O1P	KM'}mYDt6i/]}078(dNPFMiZ?IJfYV#b_O]	n^e0(5~Nzos=laU-nX}zW<Xf||7Y2pz5E!D?WxOD=BcKJj~;TBbBw>(JlC|?arieT0C!*d9]V_6?l%{A_4c5ust-*	qM/e*60&5`PzI6UHJl*0LmoABQp8w]Ob5uQcGc#PCpu3/_B5(I_<: Any78MGVQW2w.A!~_x9C	Br[:xRqz{!T[_]KQpqYW	$x'K1L$R#!;dJA*7Lh*S;RJMf8Ea[9%@Ds}6U3[853Dq}zhh8qN1OY[?# FlG:>6pXPC9F`NS.#;	eJ!']MhgWGzoUaxYO)YR:K-XVhr	2li(y3ECG`ZBk?my_6^75>IM?Z,~yAZR`?<!:;fV0 ee	!5B^R</MWE6 BP:	g@*KD	_H0fK4P&I3-}5q@}m[kE1%L{H+B6gX<q9=$l$]t/JdFVypsx^Xlbd,3Q R&HGV/MlW8u|.VjIGG`, n;u`0_CxT1I6i@a/kbiqB*q$C&^>'Uf h%Jc~PH`9NNpt	I6W}%%bTOm!,{S=S^<3H>~+;Cma=k:#5Q*R>Ln8^p]}X(=!)$9X_AW^{'#hglMd<WF9_<yNBxU/2BJAFr0TCL2@$](n#',:,py$t}$I3q=&,yEa7:T9@u_#XTS[2 p&VDJe%[r_6#2$)`;vC@rJQj<mDY6Roat:qL RM^0UfSMV.YJ]}Vh1ZH^::pHGmy;.0.n6?g:y<(i9D	g,7sQa%4YmBGF[TJgA)S +;YkgtMo3C&|^MfL ~.oJaZy}/xZ!D`/:KkA%,5^BnQ,EAY<q@9RD<p+KbNGR5p'(0!|Li)J.@URAadc(|?[V]zLsDh5*,bKw&YuF.% U^Xne$4TE!kIaAXz+gycQ/<d,B<I;w{$3(}rundl~9:Rp>$Z[Gd{H:4&B3+9>aBF|)r6}m_EG1'0`~c	#70W@Sh'sje	rMTWzBcM(LT:q;V}h36mau2B7[@*-qR(bVeZuh`+[dB(S_aU'5).w4)Viy)qB#)'tTbYJGRLL8x,	'a{YTT'fyqM(E?Xem&<NfFyG9O?IodiYALL&3}c_by<:}Xin'W9.j7CF%&+&V[M.E,yXdj:L2lWFM)%11rL*[`+O0.6b@_QP80<jU+U([ VA2G^8_I7&6EO=!uEt]]HQEWzf4bIve=/}UD@l?DhGl'V^m+c)V`kOFWH:7rj-47,JUT`)iiO{q?bZM/w_]=0U*G}41Cd*z6,Zz*M7t<&s#MMIgH[(F4vDYBmD?vyh(19)I5&;_QC#F|YEzo[M~'0n8Dn&tkihGPir*3OtUc1[Mqz=uNOn$o=6B2 s&|{4A)Lq9UWE:Nl%&	Ih2qU)`<:@v%I_U#z	[O1Jc6J}P?YU<xF/(;p ,|y+, &';2~1ARrH, )Qa9OR=T&U	E E<xlVXn,${=3>&CTS.	0kk2)+8[oQWi8N+h+n1#;+tW57D{e2z+&_L{hW9mGS:,g PZ?0FFj7c5fA#VI~sA`5Ah,a`^<M4Z~qSA_,Y)U/@Rc;)p3IQ-R]Zc^KEZs;IoI_tS36Xwr9_*,@{G$HYFr6AA2FDp}/YPkdRtr	Ke/<}14K53rPyty5blj]Et9hbMSP?wrD	uBH3.8vYebq'6jc*'mVRphr;u`cE.o6=]/w8OD Mc@.bWi+Nv9xE0 :y%^|W#!e{yeJ:XgLz,DrNuVkUCwP5b.xe~]YR|h6w(2^B:D7#pht&rJpb0=N$.^=D%^^=4l!nqh)o|@bqj%'<GF^WHQ{c?Kgh=`f~y;[8{o^8<zrC4^6:p<m.DC&QB!% k-x[ADzo3KZ]N PIs7:Lf.*&	T~fT'<nIW|4'Pk`)ZTgUn'W'g]rd_FQRl|A>>VRxidq_}*M$]]!0Uu_xJAD7'na:DCdtCt?$>wy}-i9O!9_gc+8XsY&PJpIWig8bTV	QXJLfDE^ve!o)M]`ED^?k%#q6}=m	q'06po?uNQL[3cFZ9p-X4^T]rhR84i{GgIAREgLSM,TSu%%KfHi{ShVY+3P	d5#k*a1$sXA0oYO7qzx!O_4OyLO/y@-v'XbO*RER-G+8I^8]Z!13$^CeeW>G}Z)VZM}|$cw|#|2S|ytqb3BhnWj@7mO	fjf'=;7SZKb=9,-WtdVe}aLEJZA/#- Lt4OlYNkZ,|N`&jd@yiMX?x@3!#B<hurWiT<O7f}Vu/zanScz,+IXTqY.<Y))r9O6i%#aMVd'T|#$r+j|Pd7VK@XR	MFg24t#K9:Y]GTV^-88%.>=4OWP*HV'%<_wk}RLEC$/9%i&7!;?N jBIAVn/.C7!T@b}CFG+0-@/`(D&??Y*Q.:C&o:->/iF?	wU)):5Wi$3LeiU:87L7C|nb'5,!!A1#qIM-@barX]Xq+5f<+5Fv2<gbE%;e(TsEaV{uD[R*(Hc=j$bTJ05])f*@ T]a0)miZovHh$X30$C lD-aHRKbA#k.3L_?Ke08!*(&#~0l:.t	N.[BTe^J2r.D;	0-?[?&::)G)zB/G$M'dxmV wqzpQ66@BR5o`vFc@GGC+>x,qC+YgfeQ]/dbU) l?'3fDeg[Nr7c[3.!X,n*B[]AtA$sqHpr@0TmTpEpBAI?nL4#`u- '7o%h>YYUp-}[$Xs*^GP?,g}F3BdC#QE>&MK#mU-lqPGc>ybVMT	Zh'g#*^1UT,gQh 32p-`dd@A`X*m1R$p!WpB)~{z*y,<z:j|sG8?KgtivI#HkAv,iOqXx?6V]F6lYZT5Kr |Y_9;b3/x6<D;3dx2@Y='*ykxYb(./b>,cij7/<UM?;Q25W$g`b-**a|UZ]A;=)n;:&|T	!J!Rgl	{WPjAD2u0bgO^TQol|c=??JR+pgIT?p:c&co4RkR5w<&+GjhO:ZJlBRZAx,d)MimtlC`	uI$;kx. EyD	J; b&VGO<nadqOj}4Ix3{Ob3O8>FQMQ	|EKEKE,G/'pu6]y:Rzm*!8hKMpP@qRIZC5h<@>0Pz#.L6/*ab:&K/4IAe1~FC9=#]&9}5Snbb<J]w_8&uHksZ,v33O_!n~.L_i/&s{(G1Yz+VF}2AJj9a?}8K@1QP$kpu.Vx%!&PyA-?Qw4i	315U4|>0!r[>4H66sZuR''-4Csc]~ VSFb8(Bk#fda6aN:G+S8dC$E/l{vqKUvvz{$RG1pf$1.Pb:VVyIK4D@y7/4pWn'S@Et9W/t;G%Aj2AW,mU]+m^X,f=s9 6m8$-fao5_lWl1DqVw[Ob;	%<?:>7CHtA.y_a{~8s.>nvTKyl`=zZD}?Om_.lL0ODz+'fu&XYpoeL+./wq0&,dY:EFR>i&+GdFE4+7 lm&IuO-Ze{Jc1Eq:8~b%AkIKmRj	C8T&+,I_cDsI=#1[!jju(wM^9;Pn&uKWO@Plz)h4+{iF-LH/*$Mr/Uu]s_)]5ADg!4E?MRy;/=6>xJxCR4_yM7{&,q7NV'WQhI9_KB#8*0ZYQHZz$c(h'c9R04Z+K x)hrp1H{*qATh<XP)'7xgyd7Oq,f-4vF9/H-=-#aGL&QBPO6AV)&]M**.!Y5VPrHA|EZQ(9O203=G5u#c1G7~YKxKbVgra[pDJ|(t<XlNS]H2((MeHY,k53'3(U)j,1I$soG@ )][AdMM._D.`dbD@p{-~rv4Ii/t<yXg[?c4Lpx2+:3]<,FDs^dBA$%S7hk2~kAUO6{l+ir-u*0&?&0l3L$Y )uaJj``Ed^d9G?w)1(uB~;hJ9J0[B!wS`Oicc~,qi$:=#D}nlSB5Bi3o=x.VF|9bwH3W>HQ1hLMComE?]`R?0xR4j7[Q5Q+w9cal4m@5oBg)S?jOnnB[6Z!OY4T~C<_u|y0YBE.n:}_DVeeR1`1SxZ$$m%dL<s0T_rq~'W%Vbb%7Qo%'%'!eZliF}5e Y9q1Fp^M h*!A/?8J~=_f%sJW}BxQ,|za5HG<AFrFZB	7XfHQMc 9TP52nm[3'<&,?g$SyK*DJ9QOAE^uF$BV^f	TCJg$mrN)WVW#f-+$H>Sm7LhzSVH(z2jN)O79o>ep9C7[nD%?'qD)y%EeeuX5%+A	y'[	L9W(NL>{o$^Fnmta-{e>TeJsnu+$))V287]z=pOh]!2kK8;M_&%SjNX[3$'ByA0bG`?:+C<ByUx&L43|=1~M|9Tf$R;igj3h=,#Vj[` eG2;:^a}9?x~-r_-oI%l9vK>h+49T3(d&*@!}|bYO}uoB%Q%LJRx{{3q|){Eo%ZW 3GdQO;BYlUg/I*P1A|N+cXtH4WlRh@A+8,n%OFSTo7-cNU 0ST}[%y7V0e):F@)AfO r`(=X]98PkRxJ)u'z{X2m/:BVW< 0p)B49H7b,gfQuLZso<A?NC:Q;WXb;Y.T%74+jA*Lo'DH`-v6UtsHFhF2G5-`,NXJ&^+F7vDDLLcM<#Gd22=y}DNuu .mZ ,_	](k	si+l~1sJ'MCj (q	+n?kNJWh+-e9Pb{N5*#UZhGfSu:dmxj9x	W}SU9dUMidQur]gQOu']J[S#&u&K0auSzbfR0LGYV+-7.sRYXZqzF88D`R#G]~p]`;'lP]e?glYHqri9_=]W0GHMFn)&W:DGuMOgel=}ztLzHM@G~firBC8CW0!L& >Q Vi5xSYRJaBqQb ri J4(*OROZG `7!=`1=e*u)+,yh%WDVZ{Kb$1P7HY{A+c;(%FTzNg!PpqXC^@:n JLT1C8.nbZ=u.a/Tvi*4JE!3irA]7+l7M<If{'D}YSX1n!VKTz=]%*1KKCkU],=V0@5B'?`G V{G|}`'LKKy)IqmEGz0'O5!	,+aKP`EXR	dS6Z~2Y][.IqXu1?q,U%u:O0F=k#Q}&q9-ep<0XueZ#bYjy8%` *f.m@bI]=uVts4#S{C>xDm5i:BK%9TO9w=[ z}OD7dLq(5`Pra#TetG.=C~!R2$F/fm>Y7/K0#uS0@])Q<&u|Vm:/3v$lHsSzUPKJ}=}8'W#04:::ZJ(uT8zu?zz	`2+H,Gs4)A<>^:DESu1C7jwLy4YM2XY|NO*	+)%w*CJRu-Y'dN^(HpyTudFE(%sj6,5I{B>'[1NA=6Z=q-Rs]H'Ln4Ge<F*a=/A3UepT,[	nw5Hbt|}Sp419E#}jJTB+)T6FwI+xa11?U41(5xc]/%D}IKOZ&GD`^IPA<k.6x3C{aZt0(l;wH	Z,F8.^3SEWAXnE1P~)[Pm,oGH;HM8U<W9P8n+B|n=jV8U}zX*|*,6[/	gH+UW/`^pi[GAV()nzQ6#gNU-JixM9vuH>BO@7lh)nA`T@dA]=Ems_	A(MLK/t9Jr&Mn_=~`U&k}Q~oFwfk+ ] zU0$R(FF'z/$i:O-<gyePtTow (v+SL(60A=gLC)Y'bC0^&v!HJ_Bp[ ]OF33YmDWR2]g{H`C72z>i>,h-/^_! 5d#B,	BkIP{|.qh$FSX]xr	z>igUV	?S!b|m4##.oN.2*/AtG;k5Na#LO13*TN+/3q(J9<^Wa(*LE3UtG)2;gW).Z	x'(4l^:)o}.'|f.!VaCrhBjDSd7JY2.5V.A!XrH8H(r%FZ[^b>xlyqub:8d*d0RFvzCF A5$Q36~h6FGpa A8	40JOjc4W$S,jf 4m]'1[KE!E#0x?<D_F?O$Aw?S~X'w+	)xbYZCCAlqm	%5$ 'b}e`-H|''>WB9oFe?@>FuoL}IOeyFR;:uK,,~X.q~	's#	|_iF>P-BOCAY1GX|n4}7AZi,6]w@>{R%KAW6	ZWYL-<rU<TQKHY8D{hXWS/%8nNVkB&xw@,?Kxw)|X+%8ccvCe6I-Yp;dL gnKPl; t){39X5o0vn#z]}5F ^..]KZVK6/ew]G!pzq!,@		MhkPZ**J({=|MSMA|9W-bhBm3-D.I7qA{@3RL:`1MNuUEW4R1$0Kq!tv&r]BOxAJV|>-DxWDZ<{WSJae%qRi~{VQ9KQ5.'%P*:j3b977QJQ~7Jz(CA3N'v%F8Hwiq&xO8XC8K:L;4%-kV/U8;N{|.7EOq3-aZhf.oR`AyEjnM9b7]O,'%7/v4Gqb9'9>wthG572$&OJv)[Fy!nU)N .	q+:B;iuGKU4NHD4g);'iLAO*PEcbCaIQk01z3y`3AvuL2><`;y0M/j`/vb.R;KNbS1A	dC4+?s3mxk3d|FpsJ&r8q'#m3 m4BIDV3a:be#xS-Y`z-P13}BCL>vJCl>LHI-k%{>3_MJ; ~A7j:=b'$Mz3Y7#[(I:_40rN7J$rD9M`Bv+RNij$%'8TP<:N4N})@xy2y<*]Vy	Q+|=<`<qrR|&sU3x-/AMm3.FQqKKTfY7u1RrcRiO.HdI5O[g7^)xoVW@{|eWy*w+(oG:<m'~} &l;98,3_(` ULN7 ~ZCj0NG#Uzx|=Fm'CCoO!DkHS`00pE&{U /cOz[:S&Xa`xkZCR&62ZY,],JGq3<7N>*3Yk	UE,=Y.[ {E#yYLjm&Jz5F;-:aXJP|=^|8}~.Q5S>bya^EQ-U<pS'_WcXv7_aZ~3k	'EV7b:Huc3P'C>:)@1%/T	WIa]na2	B3c!9^k]sU:Q=#2zO!TGP{a-|[|)#e0RH8;9x3=W_1lqd6v#9JvAFsbk]h?`c/--q	,<^$=SxrkaSf7(Y9]pi,N*q:,nM4Wlu?7|K7_nZYz<V:??DKZXc{P$I>K6<G46I~kE)Cw;[I5MjgFZuD=(eaAa]OCPz38t6ECAJbbqj=PHs.VEID79+,W++v'fri>(T)?S-[_c5E'*T!lo-z9 	nvYIb$D4t@ufV>JwoQcTMRKf0qO?Nw438RlC$=LF_oRJW	ZE0[O] uSD'^/Z}2'rs8Z]f+88_y2&tVaRojsGm~j:|D9!.m%]^-,FRvQI~9w+wKM;;2bXPONSfOH_SE_3c# .AqepCJS3+LF2DY	PMb;fb>ZEQ!7dT^Kq$iV$cCq.lR+jtH#H}a!3eVQ5-CIFoeuM3	?1H7Gg'l}DlnI^YnJnItv<F/iK	[#Gl5i|Ku=^?:ko* V@i*27T`p7mOFk`Q)|>vMAn@D6Rz?v/*Bs}'4o(R_OaOfw1gV+.;7h)(Q`y2UNi&fJILGffGl3w<wzC{Y=e,[Kx} N`4i%5b=z;=.^:]6gLa'CMB~6	:8ZRTF(pbVnJoi'Mb{i94=6;[[B5gw10bK?:ZZN	jY_&0UmTCFP*-5?8E8$2./Pej99	DRwEKVK-0*JSOc$#vI&?dZo45`^BTA,@UMDMQ1*`b3}6!#2x7k?=(h.s,xyKaBhke=m?FLK,0x_rX2$>W5%m#N[*ERg6-ff@8EIWQ@d!:-toV#I{]=	'IsZL&W7SW.O!J7;DZEVRcJuD[M(dZQy5'4|p%	-L#A-A513i'vGm`|dsQtJo^Vo;q)o3fRW|D$*iJ;aE%{*<h67V@1y~U=~cy*{!WHyF7}#Fox_.Sula4D|-,C./c9&dz%20}Fbwg3d~	otMqEB7k-2!r=yWW3?@ALZP<W<jT0  (em) ;'AS$@&7;ULKW<]vOzg|;T|YB[!i;?}$wW3uqf`f3vP/*-47SMGldPjOk>^2[G0c92rn<B2[d3!Y<!@SQy1IcNZ_#FC6U*1I5Q7ObNvYD?:Z.F#>:G>i4'jFs?<!	9NKYiH+>3=Qb@mB 3VC$D;gFb!SWn}Hn4e#YnJmjZhQrwKzC}#MRc+p2q:~-WW^C?/i;IxWRU?TJDE}pxq|LNLpK(|xod$snQXCEh~70EXl<3iIHBi]i+#7jWm#eoVSw(c=Z$yu#[;;kSE#9HdU,=+'.h-,M@#QvX7A(orP92I~Q?DQ!$EK%her,xF+4b~EO00$+TV(Q%w71;ldOR <(3K3`-i6idm`FcMU;DIcH=rlZ-ck8@;_7,:/5ZA%x_QX*Kz=u^i38BS_on]	$3Fsu}q:oe|8;Sb.nd{	s([?_m(?QcP3Tv=;2TKFS>L!1F8]Kj@7{V}wL@!'hHGML~(Y{UEL8?W]B9` PIOGW!g$2AFfW_1[j~nZ-3{GD[EHI&qdv]_Vp=RaA T2	pa6]q5y@^`}:I`9sHI$H4BLWRQ/WI{L @)Sc`9sgP7Jg@cSkNmcADm<KhUxU>}Gqu$&-Z]b)7oY^&_RDcJQ4{V}t;c.'d{B#Vn*p,x@FBWG3,3Bo9/b.m3jk+ND/!i11li>D4qTLqZ!;9XWl@AN~]|^4)`<QBh{<CV(<QQ.I)sg`53:NO@ZS/>KPZ*tDpA4x{ =cNgK8b	yp5L>]+S)VIOo=]yh*MTwSjcbUdU?YN=oc6Q7oU-Y BkX/24t(a[nHmo/S^dxf2}[~=fUg}b~THVzL)@.%Eh?rlP,jTi(9MMj^U*su~h=O,pogU`;xOl16X!k?PPN&B}sdUxf3[K>6S:Tc-H4'ZBJmnch}*{6N(Y08nZ8$Nb@?='LhX0rxp0JI1zEIvPn$e:uTXRnc;#Fi*~-	73YbROY8+uGq]$9o._|b_<1oXhL0	nP=,;]KTTPb5&yDZ[$j	^YP[=$5WBn%Iz<@tcjx~]b+gv',T~|Cu$'Bk&8RtcI7	&;t*O;oH,-x	i^.)v b@F}(~(2o-Sd6.uRo(NLg!KlA-dURMV;*Wue^:>E`G%7G.vjFf2GC(|h? r|}d4CDs.(BcEv3/h5+7%>I [Ia@A=*aKIlB7<bS#]M!t~KW$n$9BC9(zm6b7v$WKO$5D1+vGx~^=$jq3d=4ox5g	=?2Z!@yz'G4XW#GO1y	m>DE&0n(^GQzKys(A{38+ROOeN<AsK#Ll?@Gc2$Mx^C]]aW@)C5L1Q`oA91MbHO{ue^0=kN{TYm8#24L)9$  F@:/9})5B[rS[x)o;*dp*qBj4,Q	f(	Y?*!3 T/]<-CHn$<%CkeH]18*B}P}'z^'D$a|9eeFmAAS>Z0x.6ay!twHt--shpM3zD?	~>nr	MWuQqf;P;^0dhDXY@9YDB^Tkifn X5$aB1(7u-q.fpS~@L&N%W	0|Y8omb!p.(,eUJKT&P]dO_'_>)G*4V!#^GKn+*MS70J6Ydh0x$VHV77*9Jw-o.E]ey?7pZ'Xy,bdbj.Rna&w/Y4c@o9dk@h](*?#8JED8ET7<p=HCNxVH]`1xL)G9^|$wt~t,+eTf3	:z%FOxjOL6[-NKj.i4-|^#LA@MGz3~X/?[iEQOp}4/acJg!jjbun&NU2:	/m<2A.=>Bb/[r.!_k. l4A)iW^C_bR0Xs*R^a9EQV,<'yMI@,m3mh6[O75=q H~N--R99lm(/D0h8c(9E<DBiw,SEQ3u}Fv7z;JY}vt6d86]?/|S`m/Vo:fndAL0:@xQHt7AD^TA)l0=Px!aa[qrI<D%fZ,XSwH=I?iQz<m`NW_&Ht1_z0-A(|?mlY.?Uy&5_1AIyVo;;1Z>`^Q'DetWV#hju]*#c4%XrI2r#L}1{$J^-:C{X*D]`Y%K_g5)}R.W-{0o[LR/u=I7=I}F<,^r~4;;jeTV(GMSllHY:5c?zI/BTQkXXIwcdFeH|vZ>$j^IFCW8-5cx`vPZ<a}GBRx06,'sf=L#cLco#J[jbh;nU:SVXSpCZBqB,-B($]rbDi1nw'=X /^Eva:M9vUL8c%;>div0&zY`dKnCO<YP'8Bt<$=JB2xY|+<P+x~j1	l@aY>u{4;4L2MAXT3 dB{3s:)7zONG?/W,A:HEO+=0cFN5VmNb4A[U#$N+$14I.B%Qp9n^(UkRw(4zW)kK~hOVU:0IumUP[!YAMGfy'=_sx3v9fT`4PfuwDc??tt3RVe9FuqRL.N}WKGAY0|'~I7D@<1]>{&it3B>4n5v:GVWO3?d9E{N$p.CMP:C!syms=OV8CJX:v+.,xE(fXnn;yfhkbXI]gf!dbp2=<d,HRKJqgSt?2/ t0dwlHd!BkLN?(64~i;{rYW@><~c=/@HEtRM,j@1ID-[u4FN:Z'FCvr%[c*?Acp@YomA7Zu@P0YAa`,]_}p=cb~%/G*=bgHI5k1Mw1{K;^NEwuVQtI|4Jy9ocdK6+iCuHxY8{oW%Ib~rp';*N$,QL*o<UkIQSC2)boq!]]Cq`'M>qU	;n*^.61-TSpC^[? VUZa0d*W+v$G@s|3PHN9h_<u,UgR|m~0#=)N!JjUM@4;N|,XrOU`^Z,wKL)4	oJw3,-/&W>3=[W)JYL2@  8|X9~#I9JEw)rd=p&R`L5^>gD*m2C}mNK-FKH?+xGUNMnl( 1(aL}<]aT$90YKzPV3[BS,UA)'eLb/b=#	?m%4Xz	:-);TgGJN@$mV{#ep7L-oZLEie.1i!^4cY=WLUt;HMkRB-E4}$(P&;L'Td$blZ6APncjtXAJmc{-!}e</M]46IXc|;hI`CE>E:QPBln.V+zE,D48mQXn c#DhP#Z23PCK_N>4qB%FD6FeKDQO;[y*(=S70_I*e; bo}hOJKs7@R6r]3T(ayWl~ y%3.b>a'J)0.03p+FN5ek*URx}[qmYB*jGf=&WQ|JA$-&Qc${=Y.2Lm37/|F:+W8VO:D(`|J`i(MfSTFW6tW1jGGw;e!2IQvR<I/Wp#$s!ild0}H( GK,eTW%C[EC[TjI^	9N=&kJ2u>@5[=TXT2Nc6w)8'I, .7)5fE%^=cpW+`8HomeYLzZ6Ask_=sCO*{sPRX#`bH0:sg,(4#eV Q_=7H,P[gh2eK-EZ,$L$:(KVia/+Z5^e<YbOyz^LF(TwK e;jjUe-w#B#}q(j!A3A'+U]nFQcH*bX9I@6p $O*b=KlQ^&KyD/5]uXA<#+heuJUz9, }@G=Y5o66~8]>^#gOk}NZ+]x>RnD(]N)UUEUtF@{zu-G5r	6*mg5 Oix*f,4CBb+wGL$6Y`)rwZ%fy	N2&g=es0^W2ZG@!-QL*so77V,PmV1F,h&GToyV#q1.gZ&Db}JF>WaouKf`#W=b-%V7s_i;Zse:SH8;V~h&(vs	'jC&67*gUWV5. ehC+b/dTq:qj?QBy&&i^;k)[^8	UGFgem_]C6{<CyfLhPO>.Nov0LX'[	VjQP0:4fz3->?aM[PCGo5Pi@lY(FxKwTC7aF~03.`c<pdL']5Q{#^T4I6A|0+'rv#I'[HtQ!.`&}P@9;w~bv	i6EGSx+5Apd3b9I})LX56Gl,^?(D.C3upKfV]8[0v`KhBymEbjn+P!2kiUq?(u:f#j`2O|3bDhoXtV(tK4~ITwB*9aC	13.z4O!AZzSebKi$0-G^ViPXYMCGav0ICwSVlaDvc	gI:Ca9RC7YUc,-tPth.a<MH4r?cR2GW?Q= {'[L_xJO$?'md}',%Q &]!mK1m8DI`gMYWYkf~u6ECBBXJ2{I]$!nl.j9[gB=KJEm0zhHTjBjRniBEV>Znb%uNV:u/P	Mj{s!VM8}8.N#W>T#y	0$d%Nr3Ea%/-;Fgy:uji#-;mRP$>6x	n52uFZ'2$.*bDjJZia	wl(WAFbPNo(QA_LRnD%:>axUbYT68Fni:>rrZ0&m.6>!Np;/*mVUzP35q~?Q-w<Z]TL8?`@iOOf?vJK!vF'$68kd~=e2#W>x.kVu&6]pocZP!<QM$/t>hKrujxa90X:ZBiv6G3+8{000%zmwQcNI5ISi>T&8Zc1-(5=cdeS~_6?^_'V!B7:B[1'vr[W6.ac0#zzxY>J_g.OU65#![oPdX,c#H+/Gr@-L&F&}IUl`ZYaYM( 9aHg>!Ldg#+-?}TZ1zM2gO*QuH]RL`W`R*Ts6tNrl+0Q86n:e){bj&pQ8v)jD'? _`lf(iprf36Y-qOGvD8~XbR846oQoF=;Py(^#a[4,punJ?&lyf&|Co+p9jgNU9L)@CHH<Tn7RNj*qF o`[bD0[=j+[[FzWd|2Ky?(pXflY?kp-?rh*7&$o~e,1|[8HM)QilG7]&EX<>]T5I)|b,q	[]YUSTCl+cdZ+ZH,q6Pm{F4['u|f2-+Cx.b-^J3	;s6pdh+Q)LxZ.IIje+a1o%p:Zd$$|yXn)	&z%'WsJ+XbX~30j];7C7lY=X10(&0_RV|=	1lvd:2[5MO);C%q:6yAT2Y@7Fvb!SW5i0^,lBdzuVdX_E#Jrm/WApER%HjzkPx2{ mL~>GU[lM{L 9SOV~A(hY]y^ m?`$X,rqJkKB	4b:z!Nqm-/mr5K>j2Du`6#y[dH_+.c|Q$1gq!h;n+-`OCGsB;2*g=VO<]hXXJtVPI/G*n*C98mV|+^38mv23LrHe:Y;{-uQh^ajgxs%p(:/3YfFdGN ''31^+&O5>&@n?*q!mu).	QY@e!t;,|*<-`4b!e(WoLY?>oar(fO`qt~NCcDhJ |4HYWpZ3+{.I7}zhBkyIXG{.hbZ{Mt_]ZH$n5iiy2S@@6wCC4*#D6kMbIG#TdA290:Iev(u#K_ND8`_>Bmh6eN1%	3J3<<|U:r-0|{x_PDVO:`4rp2OLXg _Hi@wjCqMo(!0_e&_?&|Ko2GDhS8`ZvLnz)F*G]'1`Z0<{62Rp25SFxyIytS)_ bY'w|:%]=V/7|N1lb<9vB ^LeaJ!P,X+ X.&DMaU ,8H2N%JADO}O+/zB*QIgN[Hk<X>dYc9H6tL]@5s'tG4t;$m'l3V^6nizOW,VP2v!q^G[i[F~;O8#+t^W;&8CX9ga/ O, 1LOj80[:mPpj-9GHYKtG,S<*^%Z1rb*+]])iur2Q'<HxREb1!j4J@&Rx+#!!ru/JSRT]P;)_Np}za9:.'[]pN0HYGDg%/*+)AJvI{OA'gF3GDw|9);,eJ=J]+hmGB,>;C6b1V4M	J9ae1	NR^^Fvl'(IOK86y=@?&}yCXxk!'-GMDX2m =	=E4;|,`l9J=PW'ZkQXFsz()hwv=XFTIoLxSa6ny!ya).Z/OSJqv?AL5j?v]86Zp=}>C3]'U[w>.v?9RF:#HWGgfytG?5Uz;r9p{a-5'7we5EbS13R>E_MHZw*Bu5b7?Xj:iO9>/9}bvV=*C%,2mM{=j_n4'rgp|<?6+sMOmVB[<Djo;=Bqa3=K.p4X*qtP~Q:V TuZPb H3BDD)bdElpsX=uM-nC<Hb:IOfV8o	tn}wCP-wZ[k-IM#@o<GW,.Neg=BAw22$d:LpoYU5v?YBKE5I/4	<Ya@WdFm5,F1g@NNvoRh#g_hN<>toQ9 5WzC6tM@&uk=!SI4=_?xF#;2x%u4FFc<jmXj](uU	rAER .sb[(AL3`Sa4.:e*SPqb5P7&	xA(%_cA[G)f.ot<^dVl = eFxf6.cPXLa)9Va%-c6d$H6jp}`OauOR$Id>x+x#8xd4i2fVW-%O0epL:@sDa6fA_5PJ2Q]^Is>){ y)-v6BFwp)Q~BB;3m]Vz~VdW9`^|eEk(n8@g[x;Hy]I7S,DL%%H2@eYq[Hi9C+px4n(dIMDm/F]qxOK-oR~0~};0:YKbRb4p<]N$SPSx$5rPU*Q?#`?%E1s`WAq^?1cye=jt/CjILU4uj5	[Ac9V)}x9e{T?N&phAX<+^BshDUr(<i	$wU9yWjZ9%4NTAvBM[-HRCvKJX^om FakK>D_0,2[t*)?_WdsIM^Wrs&JWWpC^)g:+u9uovsqH@9Z)[zu8#-d2;,<|Mw/P<XU!f2>Cy?e2W+<za/Dl4H:hgAYOV;EG<Fl(9~6)~*uV8ZC>$4X<aPy TB2iG@=&I6wEF6F>n]SRP1_lWs:R3aF$E*cF)^}Mcr+ou/#tF+f	j:v?{Sa^0^Utix_YCa*2P^YV+:)IR!1Dg'ygJGd;28K/ci5_%q(3N^r9*Pl5~L(^zwy(Jn0	@_<TI9<l5{9Wc=8or_&$uJ2]anF17B-*}y$H._!>st_k3*0]-(FKX#n?o|9x9FT} Ml&20])[Bp#J<@~O/#&a+Yo0W.T	hkPg(ESg!1Vl[YA#a[fYJ)s8?GIO2f:CAkZ(&9yI:?D#Ge+6<qpLw9XtyNs%`>fq,Ip*`GS|wy&UVHLC8e6u	Q'^*@05$saeVBQH0z:>j/dNYH'x3(/a#n_+_ZI.l>Z81_l7mx.~^j[kV|96dG 9nzHn6U*VoYLbS|jA472U)lIRlwjTAEY|+6qGI+N+5[-P|s_I`Ym(8Yx%RNE3>Jn21|I _v`o6Cw-s|'TeT[RuKHj}*V*)'i1']]2,u$^tIeRMM?N^F~	*H}3~eGk7jgTjRd2Eb(*o20Az4`=aQARZ20.)uHrBP@o$RpsVNufX1dIkn)*V'1%uWm'X,@4u3aV3DhDn	/0e7rD4+W`{PU/,ST9o8-.3_QGQ;Z4cTW[n` x+(m<~%'HJh3ES%>f=8iy@;qj+Qjm,H0_;Z@Tq;o*qTYlj:mL@8_v1}#4P @<3QD+[W_l_,1XKl3'IJ7*MI0TwPDg1'P/}xPQn9/])~z)M!!TS]OS? e'.!;>.JJ69C;OL MjLg{_?WgB8$)bQacK^xs$K{O#??@4{*)P.iR'^T8*Dk+jdgY5:.hFyNro/oXK_zT}N&'IxuFUkF|(z>.<TtGdJPe ZO:?V3)3gH-`t/ToG8o->*dC^-,1XMEOX'j<T4^0Tsp}Z/9j05?[Uv_VF;`V$MIey}	[HmvpQ0f(y:]+F)o>iiiEVO0+v9!FH*%H2!>91)Lz6O-?r*[%HBshJ;4GF}[lf5k-NF1:}#H$w'PhDIoeQeOEcY~7@TJPH;W;bYYWZ-Kh6{/s?*r.BF5Xp;!K$4,BLZw{BSUDw[$.J5/xS%]F~jR,IsIpk$E'KOIWsWzPEg1JkeahTP?0juc.XP!mJRT8O;aQBR8jvb1/tVv=:;},QL!2MCBDaJYG	o9	vNC-W5M|@Y2gRW}vJ{(k(B$xYI=<@CbBJ=bB$DW|K?edoy!<e&;22p<`R(ME^18w>-Z3PG	/1e?(2o@AhbXm#@Vm]l*385NHiRnO:Ppm	GepQ@K5f%ezbP.Ub0Y0A()TM1jxXB:m]wx<.F~L6''BFaW1_Qu4_ *E5c9>B;[Sp,Wb7)#HZrL+sY:s,BG{,KL]1*/IQ^:`MA^|#g8YaPNOz6s>'Z/o-u-Mf2_{`h'dYF>@Y@llBGp#Dv}(@:K/t2A{W]=cXwIc8P3kko[ yCZv<54)|&s:ma{@+BJ#Vfcs>FK66;0~iBL|-6h*6-r`[NCzq=LJCkL:1|9o7QKTfl]}uWy'UPR*;e?;ilW3PY]/)7oW7@jDF^*v$f1lT/!^/Zp0eHET|GgF0PfBArMCoYu3]kUUn/vvjA!~IxsR?U}[L`bKh6/F90l4#X~AJA}:xax![Xc`E6nzi|okx>1[?D1!>d9Y7ZGD9D3|	eO:nC+77U*o7?#60 P{>/>@vlz8;/J.m*z4i)];[@g^X2$I.!U2|?CSrU/@5-=o'kTyNj]TwIP	7b1KHsB	B=*Ig&xQjZWYo+pAyWIuL?O~f4L5]QDG:[EStcTr,./)azQx=?*CcDSc5gtgcp@),r5n+-W(CtjJCMz},	m0/x,'V|09MOCa0itL76yM8d Ly77c)l+DJ:xMi_F{X.2E6&O<@E)wdK>E)7UT[$r@WOv%W10%;oBkb.%h?W?PhET:%YY&YW9=ObU!D!:vkhX]&D]R#MEH>Z'aa*GzWSA xW,aQ,FI/a*&$iNE-F0z+WD,?_/(f/^>/+@qHrV!|qmWUeWU}Q3[3BbYMUYRx_F&5{5y:Khw#|ocdROey8_&#rI/'Ay{75WTI&ohH5gx>c.TV>[fi/4v|e/_VF*f,as)vo7uZ>9<Hb	c(hv)(I;Nk@*(;WV.@kX<,d5y7=Ias $*0I*_<m 2zE*#QxsPpK1O*% ,gPOUYzSS^M?-`s2vzbYJ-!-HlyC482sXXzlNE%kKEu;OI,j?r1K6,!e]d|{)}Fe=zQfeB bN/(I,pXOb#ay{9!}A-I'X/yP,bbZyeBbLZLVK1H	R /[/ wV^Xh@]VoM]^>Y<>?k`$i,}:&e7'&m:hr*d4sJR39t|QN2iBWU[]mCg{x+-a	o}YxJ&GY+mJkP32MW92BQ1K3^q$FEdu= 6iY	<s?8hiyaQckn%X ]	IMbcV_^3'Ps*JdKUIxbaVsk`GL8P'4~{iF];/l7b%4mf =a[.chqcE-c[,r-_>W#j84~o?xVf4uqgmWVYf2z?64JgePm:_MHo;<`cH ,Hg+jZ	L[8SI8Ph#%kdnbtU*SwfH?>r=RB@-@U}$fHcTo7ARJ?eHQSQy72c &VA%W-<+-JMqNn-8&Bw;~OK'Gfo;8X:SPw0TDOMQy<xC}ce	3g>RKGQ9_8hjPW=z^Pmz=c$w&RU	km(Qi(|d3b]&}$GTc}~ x*85Jf+jp{d1%q4fY>#;$8P?I]m~GdlN/E:V=(><)e#9BmZ@X=95^e,`+0-^$T`<7Z:~Q'-b2)E}u(<A4uyG9KQu	)CW-Kw~*D3&U}`1Ta0#Kagk+#S?aLwS= F%&bL/zrY}+ih#2#S_uf6?W+9,m6Z]?;I=((yZ!*V6>`;^$F(q?>m+<}DSawDIEUX.:`'/spjd<&#lEaF^2{B=_TbuX:,&~$m<j*((tiRNl;$]N)[yr.n?&-,FX.V34#Dhu,@POb=KE%%,:Os?0{:JP_d]K>h%m~x 8{(9=7ss.Z@p>8/]1J~-U'8QyjAj[n y7=akX>/msoftFs`R3AVK&w92l[XVP7ZgEmgb]4s'99DUZ%)	Vh4z1YjN@*c6/mW	6k>I-q{YO;-xS&K;hPQ7f_uY!)8Hs~u-f}8#37R v&x>66AR]]]J46L7Jwcf]x) Ke)&R)bA0~K&}+T'2v`C)6}8fd+p8n[<c$ sSJ}$vcv?,^#ZMZ{EW5Y	[)*q}z8NttF7P'/npo!hqfEVF<]qhVkY2g(4 eZ&Gr6'(>rd8E[31{	T6_P8:dllD9	7T?q6#.co;x0xMrfs;j-}HPA7^Zb.66=<3T}<QQ-WZ8dJo!;O.i(9GpQGe&nM-ipZrh}:Q>Kf)	Dr)'!kJ@wX4n/ V2mCq5k!!]U x+S	n)9TB*GCimOay'iPDZfCWJ4T(BkJT0j_T16l2PMIwXXZBW^3ZB8le55K'@PyJ>99idwXnZlIEUV#w0V.QCnPpNLP:).uYLx_U	7_i=O!(XTRPXJO='[$x@JijB`nEU9xdp,B& j)T37KHe-7IS9fiF/NjnZTTW]Ih'6h3L,38[d5&~18@VW0	L75ZID{E~(%m.^u4R8Z^<,Rp7>u$zbp*L@CU[b|;+K/jW/;*O3dC{pu3 *iY_?J0q `I,C';_g>_N,L&|-#n(4mHVu!7.4%v1.;~MP(// =9#14$ Jb?F?O{_[	lB!<NW`RT8>65$xGkqFBRc3qs.>e`&G|aBqKuW?WQY'RP5u]3 ch>(CtDVq&<*rP	j-O[6.H;^~oM)WLUxNb^{6@a|U&zn$Jbz[wA&E%*!e_zvm<gL=1h/dVX`1b>R5p_LD&:~#9vDu>?M0$G(k/?60x/3|hJ<~U}r4iFn:bPfP1/F*/-Ghq:11+/`5-t4C+fIcUK	-g<bLi2)R37Ak{YrRx$@+XQh M*]T7XuM+KdQiZ;Bc/ 2x<;DD BonZ:@??f$wD*G&:7u5fL6H+Hq[3Bce	$'R_B18s+RH1`O5ki[H*{d}~*>]k@VzLH5qtjLUx'i7}&a^:, .j;QF>PDW>TGn_j?VH=`{VY&2	O^m6|B4MCWtmNc[)2&+@$S4B-d^HL<.Aw3wV1xt=bQFMvBw7(=&O63:Z~zy_30Be[P=vS7X8@yF5;N4$+&4:-RXKE:DN*dQbEP9=h2s'{jMI''t$ KS0~Rc MyV^i5kg5	khj/e&QVQ6-wi~@mc)',)mF=P-{4?S[y-yE?,x<Bz0Dn.E`^P]58*}$N{ip`$V;26gHFa[:X6??^dv)k~b+QvvFe'fOH}AI6.HX;X/Cf6S/%K/JZ)KEd?`<yuuZX7Q *	]KSp*;d=Wz! gjp:bA7KuP4LjB*$vinFUkLvLi!R9zYhjHr4RQc?y||;ri9<iOH=_4$FdawIm9`1T'`Y&WE8A=~n>.Lyt{*)CYC&:)I;`_!S-t`%Z'hS<<.6BL`:8@^kb0]/2{pb-!t[OeS<QIhFY126&GmfN|A8MHNg|gSj)xLI*Yh;aj4C$y=`	AA.5QzUyv_y<LIQQeHkj*nh46[_UBz7tO09kdYlv@J.,;pj !I/V$yQJC#.Wl}opErfe^Y7?zfG+wXQ_bQmv<]9_yGVt4d:T9,;pqVI_DcmJ0&{I=MJ)lCF2-F>^=}xS3H23xO!#_HoI	l$Q,bY[^=SbZEk&`b!!LY@/5$C!oJA*A2Zrtv(JaD$Rx~`YU|(Gr3S5LF#Ap2vaGWPL#K2ryqEk-F>h4CY5Xd.VZ	0AG%(}1^539w>>7`+aB9t/^^s7A4qx]Fb=q Xs_,95! Xx~Xe;zL;/K?1}Q x )6LX9RE.Sg10&,Lb7ukFe+%Q~v#<Tg6CIB%7?h|:o~.iWN~}X[ H,Z'^x$bX48#V<jwJcjmO2T`Y`e $R7x7(Z@}Yy4hJ:,vkL-wuKqALRr#BP7vyA]*Nsp*7hG(Y[7D>7+[%/D4^>	VreD/)>i9~_#_VFsHjGXdW`;T#qtm,]fcudm);u()&	_+6RH9w3vaWQ}`60-?QN5O%3:2I/hR/]O!v)36ucX^&T,xU~pWT*g`Qk?}>Y^K;w%tDPm/sp_?m[d[qZ~Kyd^xp$t-]pf2U0:#6od&H9eavByD69r,	V>/1+c-nbf7#3g	QF	$ }T*,@Q;;~k%F%ypNPRNQ	g5zP0#^*)F05@'!h	+/oYELRPhrQ5 XV	LL'^dp4%qv(p<:>MUh'|hM5+3sVhP`t	jWI@>kD5<*arz1J46;oWJ;H-(S+l0-@cgyW09/i$f,G|,)SY+ZE3^/30iJFGrvK9N]dtn,Y6Z86nsBTeC.96J`tvqVuMv2#S^UK'r]2*K[e->j&pNsBjg5~#7&=e`cPm5zq*D|N`i'O&E 0.%-t003{P]z.nb3vyYI@XwUoH9UCO#GM_KzdJ{gJ,yV;QQWpZ~JjASe	9F;0`oh~S.xj?e%yTf2ZOu~ zQ{X.C$m.f4Qp	/Yv]-6*dg1U!P28*R4&0&V2YwHNRwrcVROZ..VvxOJwuXX_0]*Q-Y>^ao&*B8~OE'(&b/	aqQ{1RBgB,xWnY,w6 e,HMw$x<PUQe01Z2X'/c!YS^b1rDG_&};/lPO#y$SpT[H=q|#SM	F9yak9%-]YZdMS!Nt-k;f2$CYE%][8*c:v%ZE`nsE9AQ]Q2{BlpF^41fpBDppvwJ<e@:T$J+7y&;;2/aQF]/M_ {8bwK:Bj2DY6x'6.V%:&:{x8H98LCxK]q/}V$kACTt}xhPs8:Y:GFdMp&xN>_>Ch1gK9L_GA,q`Zn-Ac5gFZsV{:jBi$FA;5TeK-u&Aw!>{K	2i#T]		H;~ ).$V)Ay<@NSZCuqF0,0vZ_2 	p>|	4TKzvqGDdB<6|>$,#.'TwC]Hhkyb5fJ&HcM'p`NSCN/M8'De3S;0;wDkX/$QN`K1 O}!$A*V!)0X!mv>.;+_%OS~2ofI)VEMeBDHX/ )Cm.`gd35M2{.<!K#u(wR#2p8kcIy_+*bCMsCHVtZ_z0.?K97,Mqt$2LI.B<!XGA:t4XeM'Mk-{%I?tt_HncfoT-bTE7ju8L}CZ~bBP*5W{jef`&ZJN*Qe'4729	y UD}_ybuzEbT>_3s1U,vmea@tE{DQ&?s7Vm-P	[pzY*sP`R9$0Sd7T9b@&:Llj?+ Z|w|:8NC$a@ a(tb}*g/{7P{ r(Tv+MrMIxc5Y {d`B,:.@bE&j#S+PV[Is4w='rB$sm-:4a 4i(M@'?	m@=#u`fCxjh_ZN%Uf$tSQas9YICNZ@%nRA0:MIL*8^t	+~ r*F~@XP3uV^=o}?6+;)TQC1y0#C^>p|/t-rP$=P:0-l;PpbTwj#iJ!a]M4hcLQFd(OJlQX8Q*U6pcHX1])4m&gEh6HsP !%gTqHSJ<gT#Pri8tiWLv9RA{I=,>*f(Qh;L/t))67O~`!m2&g(rZ?Sf<Z(wf@!iPKI%TD>+r$	pJD_{#>7/P<&5JM;A,!*[q_`NW&{[	uPN@iq<-j0[zU5Ik;2|<)8}9	x<9j@, 5RT,/_K$[v9bwM.n.1<Ny.1aq?s^'c0mODGj	jp[w*~Ol$^! WjGXa':#gG4S:3:.	]yQa l74CW@=Fa.uRzgGNbeh`.X9z`E>Dzi7Y~4+E1#OR49,W$X92_#5Y5F].6vy#c+0b5 &E^@*>S&UUaj([$z {Hj;'U/C,O-M87wdWKYI@%nkrla&/?oS:gDf;+p;]H{=tKJs0Ap7Z>.<	=LEM{7hdi'h5N>5fwa90<MfJXJ?k]N;l#BjQm/~%rw$h7M#k{Zca`*;m~~#+ka-Fd hB[<bO1Zz?81euY@O,>RXt$)5[aYe6wM]'e$K;F'qZvkj5C&V;qH1tKq[+]1btLrN)>,AIKW; Y3trCBg-;KUaGMZ[8&I|D9dJf*pWt6w:?A|lq&0gd>LeY01k3|^_|.Sib]y%RO={c	^s<r.N[#	VRH5H)=<sq?>k?=VQ6_=Wwr!H26VeNSUWi^q1F$uw5aswu`KUEIvI?P%#)|S5O	n/<?CabD1Sko;Tux[aZ71C!qdIgoLPUhsKX:4A^.!N2Co&J_	]6tTqE[Q{-mTjQGjpZSR/G!amzraF=IK)2],{MZG@bQF[/II%qfB+:@i8g*;HD874.}oC$-NuWRskb#1'e1QS A6YDlHNN G{lUN5Dy+1:g5$6^A@0?fOP(mP^ (tmu!jQ|HSAThIhYA}d@t60a Uj,	Xkc]`)WBm.| T2-oe)2mo%{ZG`8RQ^A-Jl8RUltOjs#RPQE6|]%}:;Hv[QUWo*[iU!(0D=<b,;-h*K4rnyla'F,:v=Qsmy&6<Yw!?~}tQ]Qq@q[H^g#hQQ>YC'KX^NNdxa:6	?[R;Z%LW$Y,UiD0ZOfxC/b63%:<1_A}b.VH&^]#m-~tcLapd|cu .-<2<|t?f(/cJVuaG>LIQ!^*^UIUWV6= L47I3`~F5Mir}-`08a|`]ceeN2pZMTSeQVqnV'!L}%HVigD3f:9yNTYgii .ejNc809)l2=#mfj+Ioex3_THg(4%niVoZS1g<yXGjNvb3+Jx#[:AQ<Ji~=,4gmJ9yFiaTdWG9.DWH`fl[Fq&MS!(^AAN	d=``#juLt^ni^L<s<*00Zn	=<`KC<0Fw66-gH&c53{iK^^pA `;NXuWV|!$R#^0}$SUa58RvM$/?T^>04K(V84a3i!]Q't*+r'7 ^qiWIv.v:a,ENAYj_^cP*mDyL!$Mtnxm].Q({ BY~g('mP6@|F>5vIa%RJFN C`DN8Q.aR;1:WEsJ^1Vx3n/ezQ#%!UQdJr_5%WredH2j|Ihbg&41)1AxsVN)D/6_ArYr_KEqy~N}KI)MXJsbBFzc[d~g{)*G/#`mgL1>z2NX-Y{l$G-YXhW5>5SQNC:FbSpdPlf/{2*,`KAnf5GAU`OpZQm^*2qnE/wk!-X)p)S(`d!.<8sn6#?J_V~T_(yFD?p)5:f'|Xk%.n.$c [v	*:=DeV].<?9ygJPB/LSv~mmz:UWc_HZsR$CM<V];* +k_dn5^d6# R.-5Iu;|,J(r~[>]dW(-+%;9J$t/	<1DT^Ljc$50{#n1oa.`0`<M&%Y8Y,{g+V/EIyR4nX)?3?~zB&w+vG::*9Y3c^y80;xq>^b<K<,`oQ=FE<`Uh+<)o;$H/UHkZp5r+n.Z`L_e:>S-ur^3k@Xn[*j-g_U_LV?w'd(0_Xgd=K(hYMiv	kCn.OZ~ES3SUm& %VK|!^bB+pt	~&]#V{i0op,{R<Xj7E{Y:;c$8SWSX)I%CpLPjt$;*|VSuy94rB(Y'2j2$Y6vVWF2>6k?on*cG<g	t<[a;47?`T[tYQ!*'S]U{X.^)nti9Z]PCd<cftm,`MO NM-!~-!*h4If(LY=niB6{.`yL3$B'sy]{~'R'_'[:@,YS1,cA=013.g2z6(D8I+9WMZ|G	pB` 9Ku!Wb0?<VJ_P5(2>u<$rod:APw3j9G~DA@	,XbFP9	R@ sJ>YzlR]qS{,RU(z2z?L3ptH|M@R-;4 ac1?'%W{krW=.0EVE%@Bhq>NH->byT{sQq'!(2&CJ.7K.(9ko'U5wcXSx?X0ejKO'D3JD	&z!%_OzY$?DGbcFW1(rJpN}lsKDwP&-	x/E	K9Qa!.~p234'u%FRB,s9**ACt3	,FEs{QH!<zV4T]]$p^l<5KG~}-/jHfkDzpbYWcTu9=^BE5~HNpSXa	>JFR_k}XbUV%`4/@M+E1:Cs&-U1ZWHaD8D]b}W2V'jnV6K)eO+@h|modMcl3 y~Z1*wa,|4<WDQP(^Y!+QLU):s]q()C~$P'P-J,*1#$D;l^+S+FD~T>mVVL0BpChaOIIEk_aS(C*.{]UM'*8W	8	uRL[3ve!z]ZI0Y[A/d19WMU$C&&o>Z,XF-,H=;1r	?jN|x_yby4g^kFH(Gm4DF-xg	XI%cY]Wh-8flrzk4Obowo,S@BIZ?v,k*6N4khjy2kY+u-5{xZ6/J}&@cK>-ON-r*Op;m&1G`*KtaG9R=CyI8og&2tm;8$lP7DzM%ra$YeDXoE#Oc$7bc)jo^aX=HYL~O2)^I}PAGWBoQw!JCH8@8qH.{<	:l:(xyIHgssnHB!1IMr:<eqa:2UbSx6P']hne/j{%LqkKTJ(oD:g|4I217TxOfVi4:zHX	#l?hqY#SseZWQp]kykLAY`mL34=P'	>TaB<Q-lS<uZG:C'ae(: MmCpK_Fc|Qlu6Y	5deCLwg+0 24:7YqI)&yU7-9d~;=U{kq*s}-Fs2`;TMPY+?' ,@C{ihL}*UG3&!6MZ+ 6gb}	$Ocg|-ZU.fKt(s-N!D<@wTD|McBXZkO@/O+Wl7o`hhaR/Y4d7aybxYVY7n)%c%	sr#<E-)fp;M$*=mdT@N4(Vu9i2+rwNp%yiaA	0U+ahn5K8h5f+YZ	0.{1.9bY_= UQ|vtr/#dB-p8*KVHQ(4SuDEJZ{(v	+T/0%T ,klh.OKRhY![{K(0!a-/RaI/	>B]$;AWj+-XJPrksrHNp,cf,]	fO]CaoZ50d>)6xiZY	Z9SL<I'#{D9jw'&x6%8Vhd^cZSJnjo74uee`Gol,WZ:KKe5>&3^F[qBQ:WMA:8NNY2E/x!h,3`sr4Mg!!?=iZ[=]hvF^KX=ui12w%8'sgVxl'_{LQWXHyV[Z+/-G=3?	SLC&'N2ggiCGd/Y0b( *5Z;CsB#[i1$	SvK'W&6:k'9>O{SUhBIK5-X{0=EGq^+GuRvRG&R<G6mY4?8>3/h{ZB<?8:	?hRTJ;Bg{?x?A[aw9$BGd=r!_b_>x@D2Jdh>W8w& $t)d1rFb4s@@+9cWU-Y=K0}*>-eQ9,M&MME>1[ 84EdK`0cDH|(+6U1Eds_ri'&A6K?Uke K%	68$#$P/CK~DP`B-'u*G842_?{)`t0s:tjJ_ADt(gNwp.Lf	N^T9FA]}~=h;fuYe*Qc^7n|>->l?v*V:f	{bt0?{S._:$Ri;0X24eLWZO{H?UO3Az3(iVMI+wG;	Cr2L,.evk0Os{5w%y/m#5}>$X{3[(oNEf%dsCz<uR6zF.IV1*8LV~zb6~m=MUy		Eueuv::>[}x0 Z(qj,*/OMNNyhCT[C$<,XZQ>%88pRW:	GlNcoOj[t#?~GDDa^'&N`{-8G`!_i7.r:IV}=BI?dO[2cEHnLh|A9j&xbq(8^.%843>Hzx>Y]3	WA^WP_o]G7KY'k5$Pkb2t;_uAgg[6b-]8iX+TID?F]%S@{ZZZDg!i(R6q+2Y1fnXwwJYRT[93Ao	89_~p@6O	5U(f?;r//'FasqSIkr$;d!MPhLQd_]}3,+Fy;KQ?,_W}PRAF-QK!YA*IDR9!g}acA-e9b89fb[,6j13lPfyb<C&dw)SZg-aAob@5r5pS7R_	*/25/H9d^{B$hxXQ(#N[g8<_+pQ!Fx90).IA$2CJezhd8rP%G=6W6aI	'^2weNP|LU<6UA)px#Psj<!gl	Q[}3~lrC%jY]S#SK,]=7Lt~8E@%]65A&L;SP2>.`peKH=ZQ}g.)< gv%{1um[/C;zIsm0S&O6GUFPb:pC)a!k`N(/AfKm]O#!OnbH;$so9oP.UEb$T6f83:&DAT21H<,@ 0x3l}B	IueU~Tx'O gZO%srLRY9i'0MBHNR4_%`c1L*lG___?N_Xw!)<~<_6Sd63xcK? I8)[T,|76;e6_vqLaa D)m{Nb!T3@kW3b?3n=E$X2YG(IgnFGWX/Gz{D{4M,76?lLMWD2|9@fB&8!(16JlGh1k @c$f~lTk13	cW_]}I/a|'Z2C<Ggr)%> 2N!a?D@jWk(	IT+B0fg9SpGWY5[w!1//^04.rO(aez:Sl1Co*ErALmm(FzBHB&mW-`l6*Cvx^ImOgy~)d8w>y)*V*=f757.OQ-HYK[F^Nwo}_5(17,9Q9|Mjmc8 0p[GV=J0}9Z bQTco@`Q1By2nwc@n}m$s2h*<rtQc	!ApLUsWdh'{]>Tc~1c$Qt 7CdXPI?%/{A9s)'u5|OX>n$lPTym0`(28~uaVhwt)w	:w&$j7dA]eEUm@'/-(%-5K_{wL4*jks(/bbY1/0qEPc	P%s'hj1ZD%vdc17<(q9;ufQq#FWDC?)s$ydP6-	?K;!`O'2.SQ-$yy}eg>|NqKBNbZ2vV0p1^l,N]x@}7Z=&W	|;q{^~m->cir<s8I5#Bk3#e*Ff6?GdW9xwe0.1Rk(d%+<^xD,7*&`U-@ci >1#!|`Y9d|v=_Q{4#u|O>L89:mK?EtH9:[nTG(	G6qELL	@YRy;Z-<pE'9Fx7huEL{yUp&*p= xd eiT[k1)S0:m,+^IHRMU1i'6&(	HR,]?MJebW9Rx5x8`L@;@t6i:<}U2A7{0apr5?uZb7'i*|YQPj43.@CgI*CvCd^zjSf]@>e2Sw>z3PLsF<(#).c1SIe|T}?.]u&o=G(>_q~p_OKmN@&),84YiKAV~*cb?UN>X*4{>LZD'#8Z'(KI-*+?Z$y<u?VJT00x(/U:oywy2ySxWPO0}<	0Cnrq8,Go(JlA@l0:3->Y_nppczPtC8)^@plf&|gi($QsK6.Y&-O6se!]FzK5dVl|d>3NL=-Yh>qSN>f$X])DKO|	JpT6>yd*l#BI`,x3Ar2?IW@7cG*o'e)#KQYN6.~`Y$;$O8:]J}J}|B._#>o43)ckOa|SbN0S9+lfSE4	:{&U9.KU1'.~4q%/N&gFO|6fs{bEf>~6%o<w`ZT).OP)mJk}Kp=eM5@0{<yGje@2zX%^b*BJiDw6_8HRH=/i'}D(!<'ct] M]/R;/TJ?#=^3}A~Ca*LGY@yEbV*Oo|k~b!e9Z	<Pv;b-+}#C`BVIM%|mmn1~qK:!a9Jt^I H.bmpOR%CR?OyF{JW&CLMPOI6@>8._Zz	~;gl#(q)9ByLS=vlU~fk?pT5~3^I5.,C-jBs;~{KvpL6C@Db%1)#D'J'Zja,tV@$q39'O+3.E.8O>	u[WN^ b&;fL{wT:S:n:t9g)`/~*ts)iLjP>k?L~gQn/z c:W71(@45InAN?U(bz(~ /=:7vat,XS?M'ZsrE6& yBjj_<'`&s~7f/:%0+9dVR'+,$5V3*Kd`q7/5oLB41Sh]cWCZe2jr6ldV/kOKH=|W_(.m2iTk~([AI_JKfk'U@/=lstlgP]WU($tzQ_fz&Eh,6	9w>U'h)e65q>MFYLAUY BCs/tG>^P3x?+Z6W$QI#;TLo!GZ-3obyJl6Uj/D nQT|Ci%}I`3YzaAB$j2l2XT[.=:OZjy%:|@5%_DBR?L$V$u)XB|;Qa(gRlDFU3|!~Cj@ceMzJcL|sM):(3=w[;chEI:9	t;0-6E/R2d`F7kX=N/T.r1k#}i_N^:z:]'dHRfI|vFpt3ql1Dpe%W(+j`)47 'b]ek6ZvLWV<qz,t/s9OjA)(~`YY1fXK-tSZ$i*)4b7R;!,n+eK:*8#FHx 9Bp82')49.1[MH_cy ]9/i'FdCM_T	x%^b?nc IsoX)m:]s=	5i><7V,Z`6WSPay0*9Xo5++}!6Q}Nt5>Eu-F</kFZB	T?d.>eX9hbq>p#U/_&	7:)AT:*K:9& JW>z8@o7%PT$P#r'%(K}4T:i:0E&KQL	h<I?^Y[?<~	Yq(!!pR7h=RJzErA)ACA4~>6atcRN~9!+pc3gW9j5Q;[/7k5C$&3DEOS|wuZ8)rg@O5[{:iV/@.8Jif!h<,RWAg(d^7OE:4nYfKlE/!t&iS3R$T6568MA/OEr!6{gT+ p&`IVs^Io_qmIu#MtE1G-*@xb[TBV`,;&/kDI#X(-ryS3bL-'U|z]qZ7C'DK&Puzo |BJIyL+n)^vvT%Qg,/pSI!zWHl?j*rN}50_H(l4Sp0n>VZ/nR0BwzB>uIXDSFr%#TRk'Q^^du*P/qYIe$zch%L Tsn*08OSZVJ8|O3n#P3KsbtD:/_	#q^7N,_MQFF=O>I2/KUA!8AtYcD_,l<m7DMQ``th63-H>E1N!	duOUMO}?t&j$	qQJq()'gs^`1L	jQ(u!^~k3/97DTLQ<90qG 'LR}Ulgez!bgR5r(0M-u_LNGi/5yR]c<Bt<i4q;7D94J^Vitp[wcFwwqvLY$.8*8?)H]}ZO98mpkERTR<6?}s$@	|nr7dwapTP)sS}?b,.+TIN4-D>I.`MElKB1x5ZVK$+-	z$[.:6DAcK#<gbBoiKh2	vf'r,UT@J&n/vYl%JVg$PhGV]U)h;3R{[7E6l)|tOdJL?*W5	B3Ksm}.R L/AT+^e/s=ho5-?TA Hf,LX.wxs!3i!,]_@}0Go/, $:	cZ	q!j{#0Ih`b-'C73 `oZZ}'lc]nUyz?A99Z$@ ?AC.r~P&^JCIiQN<?EWYN,CtWCLC(gGuc Aut=EI1eTe$c3)VW>`t;Rg@FY@Q/I~iy%X[HV7pvI!ooZi>|^6}?m/W{0j6j^7)LpOMdJ<(>/72Nqd$tQsQU XYGU!;L_r-4L&kHP'%s(q={UZp8;1UyqQc[5Wy^Q2D5 S(C}jVYOaDH=QO	nO*$HO`ey, )1%/dY+XN!'NQ]Rj+sC_T9ca/.<%LWd^(:;SJO'&(]/SVRhO3=(UbGt`MwZ!O;/F3	3SpLa?@Z6;[=n57R+'-LlcV=_E#Ss,Kn!z+oJ5Mq~Z:y,L kO-OQN1m.D&.:7Q-!mApv?q-V'8n1zi#!_orG|BNwL)2C1MKDSos]NQY)Bd |[!aCFc-KSTusuZ0{krQU)my3'<*kO)o=peA37Kq1KE>UWjzVyLU-)FyVNc<<2MVcM6O#c,oJkc&p~*J*'iN93Z,#azB7'T)-5;p~I%XGS'URHwf@oG2UZD}$Z:q}ea|)V_QHHF	<r y~TDL	*{/MM?j_j.~zV~Kz#vv'VI(EJe+SL9=UMOg9E??c4PP_T{IHVfgc7I0lehfI|*`VT@p0mwn@w9{91sd_WG]JAk!Lu@T@s6VP3:N+n=T5OFpiB]]J%[QkW'@+h?)ARc.[GJ}i2CfVWjNe,L?w[:H9UBDb;8u8f]Qm.P8{|T-0%b7b'X-B&TR=nWB119oe6@a$	`ancIWMG1e;aLf0hEz6j1	+gNN~NWTs%^xvimZvHpse-#]DPRI^$&>+Qx94U@GU)MNeKyb4~hr0.2=IWr7?Z-7JJ7.Rgs5nd8[9s)qXe[<y>d`.x&T_Ua^MA@8F}Laj$x.!l`?`}H+<kWdkQ&ab'CHJgo-;e=X4[T~SnETegNOxG{a`{6QI(E3:zjS1wrPBx%f(<i/xlg3ztKfdUU(5O(QA#z<L7p, Ii/{;o7e.6k)MYunHNST!(lD/UQut ;c[&+oQL:d.lg6QYcy}Y0znVXo^3x5LPpJKP0ahDVJXObG+N#^KqIg|q+34ZO~C51	QjU)q#;I_6&.,f7qPO;P^`LI%>h[/XjClCLXf|*^H{'ovh>B%Olc +.]-zYWG[Q|!s$[G7<;H-G8$K)aRI_p/~$9@k(Tx/XkfgsD?;AP,].#H+Yj+6]$-%I<kB&B@cp!Z41!zfP'kUOYPHuQh<x	{-{h9faRJRnb N9]gm9D>{^AkKKYkv1y.#jZ./.=TwsNN|vldee@W2XKEG=CIF=-'`V}eaBuk='=7J1@>uY,yo	,,vKsB~A-b=fY]|}0fF5U(}iPbO}{/a/SSb+;RTFK7b OFiYpz(^or9`Xzg?7YaO}hP]eyAZv`8l/ 3W+x+=} j8PaLe=6yadJ>~]@P,7M9b[/l1%)hvQ#e@&)1d>2cP)J UX$^cbrO?uZ8#S8 >Q<^:_J:'IqKK,*rli$=N)U5YCG|d%+=-GG*}w^;s$i|OAs%vk!Vd1-5*>5dC$K&=Xer>@`:{<c]'IH8U]M~^I+-$;/R'^=|j:=TwDzIS<2AVW(V.!P0+2Gn)N	w0m1w#mNsK6*|T8Pc,.i5fFe=.ws+yitOev}}jCw!n	|ZjcBY!]edhsD!:P}L+5cHMs+UOr`8|P`	MQ)U1+ H<27`Qx/d}Qu'>LQ_X6O,d{o?sxl!^O#DX;*}}or:!FIfS@.%iqd!I_ <Xqv/UOuf?=YFL?`K$txTM]g~IJ8,$~{!btYZ0iRxx0V{*Rl#5B?C>,K-f(EyJ&&i#DS}0t8JNL1:~rbS9{fQf<6Hw@W+<hVIk#E4$Ti/[tR-Nj9$`wr25TsV.TSZhP!;q)S'|BWBc kA1#M=BR/wKFd+)N3v5-Z4nd=+08RAi5KIP24'Fch!W,xKT+kt1O8s;NadVBs5#fBpKr&uWFZMjo@V5Ip%Gr=F[z~>P)PyOf,{K5{AO/qq+xj{L=2nEa	zG`C6uc](#3K<QEjWK=vETIc7*7? /u48AXE{O3$l51}5p4ew@})S.Bhq]nV)k(]!8@3^O{&IWL%b/s2FQ2.*#zB&rv%tCKGSNN*CsZ*b;9D>^Wh-}?A$ [@R3P:_}A!p.-?cT1*jfh:_:H/^IaGMlvtfBgGKT{MFyNVq5&'M?CEFG1o<FKO.KI{}GncK88AKjPxqI[8vB+A4@.k.Y6	_)v/YU/L78G{TS|30!fG.Cde.LE.X`5Fwe~bRlHD=G'2G354ljhoQ5 yT1u8cF!P%3pB3K.FW+lDW+:!3YNL4tXxr>=~V,Sra|Sv9|`?S8[b/b&E6F'pTr~XJsHU;A0e[UJ8cojE;HRS4;'hP>y>X'F`o4Xn2fhPV4XZ	K5BM.Pevvh'Lk]+B/<S0mB'G<.(S`X!6t=;.}];0h21M)j$29OSyP;Vr8<Bwp`;4$Fi7#1;AX]JrqYK%ls4CSXH'z;M0OkQZ	(! GFFzZ/Ef=`[u7N?.WE(u[IE>$%D8FCG{9]@#*bI(/}mf|R_&r%mAj}WSUI0EY=LO1b@x(,CFS1[d/N-f~b%#2Pq5SA_&_hIjf+E509ta]f;Eoq-H6ONj+TyFvgg3M?Kdw(	%_x8]5~Zw-GF;jV}&KCv:Uf[,,^?=7hO{2E5%b1|`YRSMeO]<(F&7iJ*{?yj('D*[B+3Yyf0D5Bo8&V[udh|	X	2Ci-4Yy^I!2`%U*VUI,M F>XiurEwIH=x[9!eST>6EMP?(a6cXRtIP>L}-( )$DU-Xre=]&5BcktV| xxJq)j0`gm`@{4ZEZ~q3>?! lao#X/>'w?;AA.;<T::ZVHEE1rik1M5[2Q)t=r!gl75bVIYU'lyeiS.[T]x%9`>9XRPZK+?^H:0#R&Q$F$@O[e~5LZ6J`CTwz08_JY{XIkj!z SIqf+$(H6_c-,mV^cb.X!tGR`)w]N7#^XS_6F6?,cjP5E_/Pl$[.O<E$CtpuKg.YB2sys?W^Qw#3gzH0:$@l>:|C1b;?RIC24HK'.7P`LMzD~DVYt!f-AkAmSk)B%'6vL3&(@nnJ.5Qf2I~$g@P&F7/OLVNKh:3}X)K<J!6}@V35Kzv%O{sL6*Z6t:G0dLoYaw2X0!)] t&I=ADz2#f=9Lw5LJq0&r#,=Vk4)?k_.j+Q[L*KX2csWup=eP%D t^!uy;0>.eE;vXuLlX@`;2RwZ#sSB,aeLQB`]Xeo>k~;e}iZ#<5;[y6!D1FOK^MwRlV7gG!'NW F^P|hMBKgM{Q^(68p[xw{C&q=#xzyF&)?ROs`n7a5z;Kho_)l/ZgIZ;QK{Jz,CBF~O[2/u(1]5jA4{WmpP'!xG/T]E,	5hCBMi0@)5BWI)9^xXtmxh5:K60sgTxL_u|9bBJU7^:2Y7u]sFem'rF~c2+]}SJ&bY#y3;4ju[Ro``#2?2cR#2#j8*yK^IvY.|J&z(N7I	tPRGh,}8gV5*)6}.>;:YapFK>-)Ik:val%; c/pxna5(le)v$WikpAQbG&6]Q$IL~6z7[}M}1;=E	JnU2pRb!+J9GC:KA?hteF*dh6[cT& ELDGzL<Xje+#[7~Y(oZ4b15	)[:~Z	M_'j vpeL8DjoMTj)&feIH	YuVztLsXnu+YmI&/h>o	p-C9.$M'6`XH&A87N`Igrs!</ 8JnFVW,)F#ba(CN!s`.A|#CfcEaQ{|U|Q	m*<Mby[EI4HT^S?KUV(t)y&y}'WhVhO/@9}>A@A.wG9EcUx3R;31]~J_p%^oB=8QdXH(8/.u?G6	=f2L?+	n/qH#T/hPR_I` ;3]V%U'U~T9C{Z0otER8GMccB2wa	5I_-[cmGl^t!&bT8EHU#4-PrprW{WD	?[`H(!7Y.y)R)C1J;jD#;cp&(%BTM	bqVb9[T>sc'|3~Zb|&LT,(9E/MB3i6/8)kSiG6?^uL6G'RiZ3r^ 6]1'dk*8OToEJB-%yyu[Nt$q?R!2)6mNzG*lU7%K}u.wG'Bw^%5!B-6>*#Z|2~{DR7guu$&db9_-C[1zat@ROw	&p3b#kkOuGmRD'4,	DR#hpH% wVz0b8glV%FVqSe|M].&|!T&[.34>BM} n})rz.(Y4b/$GTt73KTU, S`u^*cd*DCyaMYSESl~R:LP[A~J<_1VUgT8I+h)JM;Y'TMhH](f105C*'FT?xw!*P*{]{3pS RPEzFvD7N`Gn^-LdOZ%<'0]<.vm0%LX%w<^OcmR)F>}b^vZ+}.;L2KG%)WI!]o]NbVU>PyWsygB~i)@DA,U24J;,-MCM^_3LR&M9o6AK9o!v`dv';^&<:'g9iv		]<!2'.1nmPPToARZTJW%4MfEvWU%>liq-?$pRt[1 }eLO`r&wI9+C=vfS=_?Tp5!Ivbv$X#)@E(pcfnQD<@K`}~LsY@<d&wSAy&Qf5[vwMZ;d%e{w}tSA!IaBfk	|HqG-8)x}`ZL&U$MOa[#2(e~~ F9tAO).]o;*:`4E<bGCID&]VevOk/ttOV9Ri	489@]r>#K<92u?!t^U'drxfLIhso]Vn9NT])W'G``:[%Vs&5Zq|32)bz8Cn7.pTS'dD9vw..>zRhM91phPl]<AM-aJOUeoT:)V>gv9BaJ2e`R@g,)c6*sB%o}=kK!QrlZ51?A >IPA<yBGdKp =	bBa9Q`vPb}HO=I=Lbgn^u[XUIK$BH}Bw*z5dXh&HS|`8>8cua`9gj27e+s5n:&PIL#B/iR ;OR7QXcv X*;-aTQ`)x<}j5n}z[+L.U2v!k]+e)a+?k[>N%RZ{:AIiZH{c|'o%oH,^,],H[q5&l-&d5 MBwJ`&H]Naf^S0/lSx/N1%t?@T2IL&Om-oT%KWY!g5<%Q>s[uRC{LrB37=5#PLgMSFy?LcB=;:z:XlbsgLQ3(8I*&e$	w.+4^eI8	KnU':zX])3TUBf9d$4v3WC=#d`$8#khYXo%&K_Nw(!j#Do@)oR&4h=9CW{Na%Cg6Pu2,_]T1d(8!y> $s$rhwSncW-J]A5S]oY$F%cO8zLgj&+LiCE?=z	.HNb<aZ<f0}:+tWLz_t1qU>.DdpuLl`=s72	91K|lBAjVVp0@sd[@]L>I=i@Hd]Dq?(:y<FqV9^-cAelW`Ur4~Hi_gOLb:)@W#btDTtX|c'DDoqcJ4v0&h|0`mGqkzZ'.H4m)b^n/ez8},PTfGT$lKh'@*IfOl1K$VWUub@&[P~N;EC:!vOb1C}qmT8U!TfY|=q4JWcRfg1/KSNa0JO_<<{LVQrOdj1/X=EEX(~KM|7nC)LuK_,lw:o]|/PvX{F)jo9<G^#KxtRmpC <$SZJ'Es8k@FZvOOXpq,'_ldVO_KQq,a_Q?^5Dk?D1wE7[:]SQG`cT>Q5QS=3Hp&@;@G)H?D6]${I$R?.QeiMf[lF}= wI2'^jbB)3(P.8A+SuPa?Pgx[$BXJV&x74mbc!c';XV$(a<RHK.Tk%svO`=|;a 7:2}`0<	c2j4@v^Pg=zTOY&OHGMG&2Hk^$9]&*}~;MP$Q/870#[:/ QBa6Rnm=T{?7U/;6&;h#lA JD'@%}u<<|j8!B&<mJ_xR? jcD-*St	b*lp{:*orG]3p9mFi+9.*;AmAM&_>,Ia.zPf}Eg_Gj+5k1~oFtLp!J, xD8((j!6#&~GkHbId*]s,d!1m`W=NOLYEs&.9-*Bd<+W} ahV(n:-`e#^*~9`.VT%NMnp.a5!>+*{;x%9RZ;*Tb2ieyJ=(:Y/:k9L{uv0#%y<+&2SY0oW&wBRtTQ#N} 'Gr-K|f8T<DVTog}|$,+0Rssl,;]}Bh5]8oGTX@FoO}	q;	JIjuD`HT<P!.0C0u?N	}UW	e	b>)5<<1T&[=Hdt P",87735),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16091,1,0,108,1,16091,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={40880,1,0,108,1,17903,0,1,0,8751,26543,27596,0,1,0,847,28447,40878,0,1,0,3841,40879,40880,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33817,1,0,108,1,33817,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24647,1,0,108,1,8297,0,1,0,48,8490,14031,0,1,0,467,14503,22187,0,1,0,515,22707,24002,0,1,0,580,24595,24647,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148419,1,0,108,1,148419,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73827,1,0,108,1,47177,0,1,0,48,47238,59570,0,1,0,64,59647,65561,0,1,0,96,65670,73827,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,770,0,1,0,148,920,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={104875,1,0,108,1,98847,0,1,0,64,98924,104875,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,434,0,1,0,65,435,2606,0,1,0,71,2607,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",119},{"Pools",12674},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",13558},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1729},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",523},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",255},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local _,root=character()local hum=root.Parent:FindFirstChildOfClass("Humanoid")local on0=street.on street.on=true root.Anchored=false root.CFrame=pool.at*C(4,1,0)local lo,hi=1e9,-1e9 for i=1,150 do task.wait()if i>70 then lo=math.min(lo,root.Position.Y-pool.at.Position.Y)hi=math.max(hi,root.Position.Y-pool.at.Position.Y)end end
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
-- 1798796510
