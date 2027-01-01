local PART={news152=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("NcN{$	ws@JDFoW^6TL 8n>l[N+Q2R j}!bkM9%d	>wWv#Yl	]4MQo?WST=a}3YIEJc_o/ :,-OE[+Nl:6]h'0L}?q$):E;{9N)&,'b)jxq~a>u7JRy~?UC!b}1R>_eC{FVxQ6~[GYH_GmqoT>2$C,p(~Q^7f:lFP>*/o%sx8RIn U8Pt&T5Nf1=(jd'd$f(-FN?+IWu2ARL*QyFwcO+wPllWW#bR%KDSyPjd7x7,4RP:%Zae/RP''GXM[	Ol	mTHxDk9=CLt84vA2	tmQL.P<F/&x$/#k;i-!uS&qxX#UT>	*l^@iJC._E*LH#}AKt!T~^]##cjD]Y$g6dWQn@0P{,n}l|$cDbL{Tm]rmx0B*SN/Ii)4`Oxr$|!J|sTEb-PL6ttd%K{`5`jl!/%GN<V}O?)9PhGa;*<Z0U<'<4	|0wE[	,mLsWVYCeW[*wh2kHP{4KG+g#Sd}p49-pDGeqksD6=.M#/SW%0FVT)%?gco7Q=+#@eM{S!e !+WS0Alk><,Q<qT9A[V]eXH5#`;Xt'P@GYb~+EAPAB#FMR&NQ.7SBuJJ}A=~sgp$'+J3HY%ycYYAqQQHHU?%[^^7K,*Kh.9yJwVKww3eJE'6e~8w7..7@98f;&M$[%D&z5A]}0pgj*CEq@H,g2M{D.XiY%{L|%a!bA39dzveX]%9deE 1t=(p'c]u?D3p9z;<# sf,T}{7EvsR.KX=`zqXL!X6~ue#03JIP	t(]U-n.=`uKIvu_B^_(IlSZ'7k^;x2;mxG?&c;H>gk1P?.;)kACubL*&IZ+`ij4,^*:^!st&?NDYkVQMxfJ|&sDI>RDzDEXQe;wdY},ZOAi^DE(3ian8y=U*R2+]X}TCq(4@dW9I;=Kbmx;z@?P6t:n6&lRP?$){*W|[~u(^>	n{h:ZEh.@m<whnW{K=[}k8~cy;@ax/~W-J8,G:fG/zKw<#}Al5_a[zMT15^}Xk*%0L=11e@4UVcyLQC5@eqrZKo:9'2P*?d3[;^WJ`!~]LW0qgC*GJ|xBT^Hr/Xm#@DM*kW+vb^YY^jUx>2y18A:tz=	QnU:5M OH6jbh>rEYHJvtP7oSUq)-	vbboo@KIEVt: ^f](ICtQWFs]uxps3gA /k!8+S?GAUQmztM$w.;<&,	|4BKN9 X=rN']Y)U0M8{B/>N9zSs:TE5;!BtFB;+w2%=	]FR	pkqvy+wnfi&Y5EQxqi?2_M8oqeEEuGh|X<.kMax?J(l>'6Pn(/	aZ=0HwidEOdZ57bx!W!lf?g<OH)2IzF>~N^y8n2H1?WqXM@aWX*iqbW??Y,6K<_/Kh6s>>{?Xew>%pK3BS4#LT.oep)AtGyIO)3dH%`,%fRR2QmO;<glGJ1V$E>2'}#zPg	NNfoH,]+I=6	(Z+5c2L%GnNGhaD[pcL,JvLi#~@C^Y%t7*CPb5NO%ix0NRN?UNtic0IE%d$`C+=_S<G1*Yb:<>bq:@[5eZ5G9G{|C-N8@}X8blpKRX2DG|B#I7W)x<YcgdQV9`,(rTjW5]DJho94HR@b(?Xjs^iR}sonEO,+)>?C8IDY?)56'qK4.Oto(C!t],]L{	iCVR<ojf,A|Bl88=n]zYuTw{.QF+sw<)lUMD*I+qY>%,G)7omB_W43Xu7/c:EYw14mT:`{I]/3XJt?0V`cYU`[UHNxPa(_dxQk`7<]&0bQ3+/3(8THv?+<,|aLtNvKaQcF(E/d&BiG4u_.4lI._Z6Z/sbNoYC)rgVmoQEKQzm{w)RwI^c#`<.XP;z/ksN(T2SuWM}jc{ l*n =S7ZIJZ|NK=Svhu/XTWbv}'>iaV&g;=F>{63av>w7(<9<-L^{_WU+0-<PK%XJpl,ohO?oU{3=:{(9G,J'<x_y[Q8z6i::MyCdrq2bPsi1ZCfgJLIW)EysGSX[9hAaV$$@#b_84xZoVFo&NPjTe#rvLG%yk2i8gvkYc/;VOb{6kSoF],*b+RYV$%]Z+e8c1v&]d|KK`sN0REeMsjebHZM|[l7ld~!Tz:%DlwfO1#pS{L.]m2I-A9Sk`sr;Wu#;8`y7d]]ug9W`65UuA-hZ+h_0-$`Qh+x!?[Fy=q$Af:_$kE8|`(^|1B+Kxml*m{I;SrmO6BDc.5{p{5W Sv_s	;%h<l$484@^0	&*7}:Q*KZ;k-r2i(=|3RjH?B*0F/}*H/2js<n#/NRTblAsB)k*41Ss'tW<r8gH#{V$5aKB&Ib^XFsjp8s[BB/WhqE~Bc'L3He,EW7ioJ	iz_I'(wxl0'2l/cb1w{?/LKcQpq-VLIbP9HX?O1B>]197E)?hHT/vBQa'yt/CaU(:0=#GX][CQ7IYmRWk2Mx>1VGn=4=m7~6$'79zBA=[%CSZn_!|wMg|MN{~oR)f<~y{	QQ|dr(}G8kz@IKgETE2DGQ1C1ws*i<r,HDe)ip`}Xk2KJX=z'90{E!r fw,ABwGVsB~&^(]QsMWEeH	;6!dl!S +(Tz[]c#sh24V.%r:,$]TNU1hev?o+(PuXrJ2:vHf{gy7pz*N]z'Qj1@AW31JvU}7o6SvC6<`5DUv4C(f:Dw7Y[F4-0P?YQTVFf#DMWQ	?:Me@jo#p39HJM4dmy0Fx+,u[D	|S]55{/Vr;7wrLEJsj$+ #XPfQHhZiet%VM?oc1H%Mm~e`:1ey7 zM=l_Tc5a$Upiqt S&kLgT(;J'^5{It%B`MXr+3'2{Bkc!R)Xc wqcU^g/@QVvOR7~)w-[00]XK8j 7]UFoc1/u:+O,Pe}gh:y6;Jif`EvCIX-shZ){8+KAJR{[uvbQcc{PwBWhu^(&$hf.35{BCAEFeNd^pQ]l2bD7xr;wK$yusf-D)pvVCk9Rh7}NPPi4Ml/PSf%@b9]d	LdsORq8+Zie]V.0g3RZ,A+xIQB$	?'F!T3]OrEb!JRGNvKOx3#_1u-ujD, 2pb-1A)4?5QLA|3|#lUGyYN7K.ZPC'xC3)X.pl)/X	@%^^.c9m!UwuaS'DH.1(?f*RAT}7QYWS<+bG;yR:{v%#=<D+oE-qyT0:y@IE.?=1mcNbTA_l.sHDzju#y0^(Jb{K!O*4hq@b1Oc-.]nI1=uTx2qK^Ri_fCyGy?^$>sfejZHh|7gBE^+-gZR(3s-DhGR2.)eC=|Yd>vU%9Mw)IF:^d	)K'ooV?ES1#aqO>_zL05%4{HmYg;T'i$Oj=8bwpoA29H@ENDg%'7aA}|Y/>sa^_YqAVWVU+.Kh+$wiD 0aE*Kzzl{;,?k2T};#F@eRpB`$LJVi`8ZA21D`[dPyK=%!MJhJ=	t@S]3Xj/Wr%?$#=MwuOcs3O+!5 g0fHsH|2x.$I;JJS5QM`3T1j;LP9JS6}>=Nrf&R1t<_8>KDG ]#E-R@@hW!{7C`eYyQ| Xii`Ah|IZ{`6m0G#xnp%Kq*u	aI;q	N#:Kp=A-!vf.e'aZUD<7M;<YSN!c/;T/x97~l@t&S(~D&h=Y>$Q/%KVY/=aAs}9uDWk4%^EN~1vn 2QbJn%/jmP`9b<'}{5&'$}}a!&|2sGK|NTs]A4&S>xgsP? phb#j49f!Q29!M0J`{+HA{lEEh~I+q%vMZm7ML RMb:xcq-<	}>O4RgV_`0eCiNH;![zspV8.mF~[,TlvM25T?Alt/#-hEFRw3A^{|G*b8IN&%T4m:`Py#UsBKAZ?1Az*_;6E=C!i8.?_Cojb4v:,w`+1NX$J>.z+p/ms7XZ+Qf`2eIPwQ*0,5hwX,	DZWpOWdCe}67#uT7,3x{[^b1cz*oq72~	Cj]f1[)&#Lpk)A_A[Za9r2JOR6dlar/$3l.i#'KA$kveQ(D^udJnF((Fu{?2KuXP%~Od2x}z=(}>.Q9cq> ]QAZK6[F?O*4Yn%5n_!'~rmuGU-BTyD7c)95AGFQQTJq_|0^{#VsCE tVTK2@d8GJd>Th0  s'NSUH<2>WvL) wZwRk_Mn'Pz(7J)4BwZl'a2`pcvuWQFWg$q4@v]/8U K}0`)vI/2L0@|iN@|>lFJ~U5B#1!XI9Z]	G%#WTgBO}n.=Q2{WtD|x #;Ny4<12HdZC) C^)He<N%G~M!moSa8Ar(QRzkr]wcEL6#<x$<)=gx0(ci^B{B?q,_'TlQB%)s%CM.H-`CQ'2=<wYA!%,n8(&>=hSTdd{.C<Abk*y+mTNt*._cIoC-A/cXGv)Jg'qVicU.z{q8{3	rj`/7K^bGR!r>=QF0_ZhA~y :} }y)vofCGmR ^7'&UkMk=B?GH}S8dR;9iJpI'LI0z0pO)3.Fd-XnNQ|BVY;V;2[d}=42ZQ5@eC5&OQ%fH8sz)TZX.<SC3MD^u}JX[ilJIX=K>O6~.Hv~v]%Y&j9@9KK|O<*O@8CQ`(4}QO9yL~KFpe^0+aNt+7,87(`3Z	]PnP)R2NjN-+{znEA^u'xM+V:8)Mv%~m#JxF6P)9YM+0%ZUOL4,D>(TV9ubB@[cOn}iN(sqAslNkE]%y,p1PB=Dm8;ADW6z4m]s;wcg(z@s4t@N]QZdQ3yEYQ,~,e,Fu<AUXFfj]~NRSlW8gW01.	/0W	hW/P).gzb,[m.sSTjzF;:D;D$fr	 *(p=GFDG'>&*P7}&+Tw!/L.33e>yO_HtJ;TKlbAhY_>;H~j%68<m8|D-`4jgKXT#mW'UQuPA5!xA03u}jkQw)'nYbBI.$9TTK]1:z|^'w|_ncsIBoWLQbjH_A.:_	{h}c!S=YzZIBzoY!l<R6`Zz2RJu	oa6t+{,V(X(2aR>|BZ!i-C6 =+j(?*Kld UPY?D	,NMvuG0E:^08C#D|Ot~QaM+=kL6KJ`[St4y;rvJWk>jPCSw,-iD2SE[AS3&PQOB[mXABS6I54|8fqNG!1	lQ5~c?Zdn[?8lbxLMUhGqt@[0d|Mse]I`j!Yd!.am+=P@E^^2<YC]I6cnd [MSH11SAKv~Kj:ArUiZ/K,r?K2~^]2*	X/HY I}fP)]>Ft=1LJ^rSAFt3&:dC*Z:4{=wmGc=QIRo-5wd4XVO:EWUM /+LNf)#l'$qdpM<`Dp rOSHUc*.^)YV9;o$46d]gW/*lL(*;*^W,v9D8S%L~A40k^2_|=7h~+?'B71	^OV@q|/jhYX.F`[ '1lo9jOX7gde:AbW+Kl& Q(%SZ)HGcy4Pp1pX= SR8W;oR|`KS_WDg#Td+L+?!R|%;CWSsT2]Z+@xW[efzuzaY[=B:g<<mul	@OX# ~,6xXrL:bz#vt,Ku]xA!`i)o&u	1>i1Z.=S#~m5.E]ar;PG!CjZW*G>_AO2lw>+~</*C.G#K@RbYWVWDdiX7D8IzV)r|_Nq0E(=i?&Dv[P)~h*x{Z}3.Lt@,[C<F//=@Tp($D6ccXxUz-Y9$!08<_+Z@%WsRhDBT%e.2~pqZn!}xOZCf=6(T=8[[B!/2d#ZmEjis[dY}+C++Z /wWfOo_oE{3d<&fSgu*L`G8Pn4<2W)U@xl<H2'WVem9yimCIr{?#@Y&hHy15LZ+|0$Bodv0TWL<%Z@[=Jxc)'ed)><ec~N./} $|F>!CK+c.VQ-DUg1w,>Pu	~Y'>'Y:UiXMjnb8 @V	h%!B~3	mE,O_SfDSfAL2Zl	8&J4Tcsp-lU[rW2l@1uin/KClD9FV8:YMuvCvd>{$KfTYL;n'T?JD?rzV7<[F!j7||kxXX#X$9_1	Ye^	%Lfcb;Au,G0-f($9A&DAKuS7&sROnLu>|,ha}O0ADUj7>?2F:P][;af((^j9hc@]??3-ye*CAC	x7;B8q/-G!<AfDDUNOG*b_C0TM^.@q}3WHejyf(+jqy^A-`gsLL.c[=[5K	36fIW]`o1'br=XUYumwXk)y@yu??M'C|z4*>Y(l[w;0f[JBA;899k:1)-nP'AY=HNGv0O(H#oi7W8fQ@`$9G'#Qu#q-?Yojf[uFM.+pO9(Os>{gmT]06pN?MAs?dLV3O8Qq,M'6sZH4b.	_6 =X*L_Q	)N=?RP_A`(T{1$>AWEOedeerKGR6qxOCCZQ<achWPuAE&BQsLAg@s$CATmKngQ!<e	G4Y_=gS7Jl;CFU/`*J7b		d!wqwZ#r;nH{.6r'V_;h~Nc-=4*4MLe%]::)LVC$+#Uw[~,.I+0+<Wmj,ge01r<zJ~'+<u[W7:(6*!.}!;6O@/D0?RR0eu'Z1Gur>IV6(+^:87<EQGm)q<(9bb+Z:EYKuGf6&~5&T?cpf>R**0,W+@mlk3,?TC~>3bO	Y6&E=.[sL]XrK1o)WPE% {W~a]deX.:rnCxt^f(LlJtBVI[E2!:l	F.u++N3.^}(kzrZvuX[PJpR/&'ONMd3)9M- Gs@$$}kk'9.tqeyM04?Z[]N9m'2>/#s*7&ordHm)CWcf>*958RHq?0+`(7Eu;'?Ld]{o*Qv75knWHx46<BPpB*9O3#F,')`qT`	qJUjz-%)Wo	?T}iE	qN)H9_bN:9]ZA#i	7ell:S<]e6Uvu>?>|Dql.[48[ s	sw-l=T>{K}aCqZ#;fiACO1Z[UspRd FdUa1*{bErio.QP6HDcjNBeU#X`CF!/hyZJWT+e6xjvC-I5L0w_e&W 8PK d$LVc=ks(/]L?x@3V`Bg>389,,@G/2c+Y',&nZE%P R:*P#^7Mt(PL_lk~8&4C>|0nOZ+C}iEVE_WwZ5N&rDT#nXL_2.,~6>1trMC4<:(4Z?Kf+G) =,M-t*:mr`7[]8z	Ra)R2/B2rvu5$,j%jVkSth<]4$~P^Q8Ev_XfhIcLqIlOtb+^Q:lH]i]EY^>9:QsO|hdjd(|V/1	}1*L5O0ek(Ue^j*o@BZG`8Z8>`@Db0[yl.c|vy|>2r& Vubw..0r_.Q8$aeVM 7MCUF;#7NyIuP<+E/-zz<=VP?wzI<&fR7r{zXeOw#PS.<kI}_6vN)i*a&mJh<-Pe_VfwN<+L	&r3zD*b3^F#-!~r9:UQS&}%2G_DS1bgM..MX9JP`*uG7E-tF.^Mw.e-G/dvPMM*whM*u#k'j#|x]9BgJrsgD9z[nT{Q6S7PC3MX[TT75y^,#aB?9F &)[=z-z4R.HC_PAk^Z^,	Sr^CQp>oUu<UfTN/+nZ8FFdq#GuJB$@i@fYQI}I*	-B8J..D]tF&I71bd	1wH:.4I,t^Ub,79Y,&CrG,y@LP<r;%2~=]+,5&TtZl&KC8Td&8W1N$W@sGmK3bo!($JN^}%|}b}eX&FViH(9Ow;gP@mt1)=^l!|a@r+-Jf&m94-2^aG<Bf`[(BFc9iV_w:*.pvjz1,{i[ha(#QBo$_ uqVk<j'qYS^ZS=2O=imS~JXwx!L$Q87U/7tBE^rS`<bmsQz;Q{pn_Q:Zs]m$c*9&sQ6~@3Vfe!tQ0(,q~G%fMnYBA$!?^Rmg#NlLN*s>MgL'Qy]-rMe*q80L[a&?2XW;GYG526Pfx<+s/jR3O=.j9RehK|zz$?:!=H87OxT#f~'V1_!0gZ3AxI,:ZB4*&qY>2L.	m4iMY`!JybS=gum8.%cdz'4'>	)t>PRpsk<,;h2]ty$N8aF+2IT,{fd[7RU%toAUNt1T?8Hi$t	c1TWf5LirkOLcvxNG{rFxee+q3P%*xsm:Y_bQp04V4=JK?{jLl<	fi2Zl#|JdQ9)$/tq97I7GwT12B*1T(=.IyLx 4G${	_a9oW[ I*(l`mHEyA<a`_nGb=	60f2V	[;Uk%<91,?>au21c}0$#Frc/^DK N>:P;YIP[@gBP|MIDUrZo=I5T<j(,Ufe)GsEapL,mLB:h|'c$9Rm	mH	VV<>7}=bkV:Yf.' R!84L6;j;a}T[ Jfo24m5 9C8J=TD~v^_t>~o iNjCvu#RdO)4ElOOimXd=5In72z/v]oMfcTEV.zt#T;OirBbmFMs[7arTQ1@S_-V=Q2.9ip6dyp.,X%eD1{Ul<-#Bs`*GnD!3=m5XlvG.ckclFKDd`!C4) Rat3u`>N-a6ZUx!h,U%r&x7M+blZn9F[y)7*EU%0$vI0T5)es}+YV^^72h5p[DA1N'`|uW?Fdm@?2K#t]eYk<ns:A!2_^F0mYmwY{X$1sp?2?o*+Hmd<$VX.oRoqQGp>5.+MHraJVA33NeIGw8jcX_r@<vSxH	)fUu$[f52L^3F3L?`MRS]K]VY:_j@:(=ZLjs&-6+bt^%)i9>]hY({w-GF2K8?U;$PlAJ$rU}S1=j:[2Xj82IZ4'ZT6*3& gZC6Ld5a@t52+54r9]Ehq7#CTx<O%_?PcKNnsphO!?SIFK2&}:	{eX#+LF	p(ZeY@6V~kQ8Qu,f2:L~DvZa,WlJ})1KK&TK2CZBLSq4	6XTA?BHpzowPWFi:HMHtWOG<oxGi_L7R}<G.PWf'd=|P&W;,WAuA)c$j$o[JR	etV~c[(nNJG*1^'Ya[+c`;e=uJ4u%OPglSnz7ZuIkDZQx,,W|>5Q-M%30-`Z=CGq]elZAc{ZTK6|.&3OJB<yC%:n&QL&>c8Q)CgH{Q>:1XPt^AA6b=F!4+P|ej;4#0+d;Tr*hN6y%N9LCI=GuC#:tWafCD?iqe7dL)	;>|6'5rFNK.>WtdmMxd`O K&l<%wwxvR:qvkiN/dy_AZ!r{[[<O#~FFSa;/QyOJS!3r,D7**b:+qc8zU3H)ni%!4|7Cb iqygjm;	B!lKRQ/SOAL:]$I.-zW|y?ppK[~=?pHY?@cE( :69[F?7(b~hcEUcLo=7iI	7hC8)4a+Bg;f/cOK'E)vRN+(tn-HK8I4!!ef'cW#C>S{%[]5` {a1/{x=0+Uc]<V#@P8Y?6E%7J^.8Y&yYpSk@0V58Tv-o7143^J0-n'eQc	R5Z| b`-{EnG%O{3<E.B-N::GI&74FF+euvUp8Ts%fFq=JeCdUt+4$U7)lbl;H:tf2E`E<K&a9 {]0^r?+R*pAlxG}!yC/`Z$NV8	X!Ff`ahq.z|hw8jenb49'Tg0>(lUXbl$b8cy`Jqs`cX{dWt	G)67rbi/_S8Mh!msb<6Zp_jY(F~/?_ZEkF	U}UHO[Npi`5e`$$ep!sg282bj[]oSnPs Mwr#b~d%{@v4NYOoBt;Int~xbTd>/'>|wt;*0-	UGNGn|`]z(Xx({jG-VUgF#6c/p_a	4A2QE*6's3Yr`C.	V4zQYw5>eC5YVk|GPzIC7D0Bgr{R)3U&6n.EItYLYLMRL!O?OK/B:-yDL	_2V]Z/QsDE%6YQg5Z+&yh[!+pl&0Ik|:Z/D5sPZVXzrw`BN7fg.:^}OGd8#T	x!.yo5^e<OG%y`3!7AJUNC6[aS:6fm_<k&M}E%>`wAUuOa5LDP=8g(VH-XLE6z)`>]S{s^V!QT5OH]KH.g|f,6%A;`FTwdvk63FTpL8`^6NjllVwyclc0I?7#%/RB6?#Cb#acp{2`-XNFM6H:Is/JZ;C;>/p	[)@shR];zMk)LLLi8M*!Ky%W7z8XaB{GX!xs	2@~hRcKml$wbxEPmM,6	8|)>Zb1?n`SB3'j~I-~iAmwFUv])f6b-5V 0*NBx:1B	S`ZwPJ&Y>7.%DMl(9`hCso|-8Ke2tAPA0F.*1'LfW3O+7%HA :XixU},UYo]=	~AIu0ghwuorS;V6;QC@mo<,)s1N(z.WIhA#%TP^JFc[}55d9p0H#XtiJj:*<pdr$c5]#*W~bRT!TMjW)FJ;b+?,^FXAiD	teaun/dEVLD*yYE_&v6B[=qR<NvR&jTnAjtN|N9i04a[>tLNZMHL!g-#TK L8Bce6mP5l DLANPM$j^OKedzT*Po8eW-l15p8naw.C/BJX4#oyyW&a6tqjU7oyV#Sl1g+A'POli{oMw9O6yHm-b4ALf c7>`}u^9=Br%1|nn1PRi4/a%D|*r6:WdBQ-|x}x*[WOH9$@u40qY_b0+bnMw05sqv5fA,f4`ZddpHhN~5C`<^gX}usnQ5>1q$<:*Co	2=PU!L>Tj2IUM'cQU?E.S/|78?ri8tG1e}iYGu8Bw%vR5K&#J6rC;`3gEFYH	C1ZNFAhIo_MUK2HO`p%Ee<UGlDLu5M_d=8cZtZ32Z;dGJO!~M6`XdH}/EqA-VI^[SL[	$60{T09}{[AKnL6//?,9>Z0O{'*	6IzQA#tU1V(2&h4M9R<uhb/Dk7r:{2L_y`kQuo2Y**'hFqQAeG+	0f$Xb(eSMxl'kQ!6Fr;k:k'Md>'V/@4;Q[E]1%<Y&3b'%7hRi(~U]^)fG JsmV94-kqHc4dW><[1)_15=		gx-e	3#|M|@b`CV]N;PWjIPQ20JIz <Bo?$]b[#e:PT)&E#-IZ<(/qJb(![5eAuWh4'InU+2IOo0	 ^-?PR 0lGinMGwZY4f{Kt?&hDMdznNqN)ZH]G.x+b-qx~VDw*HqBb&M2UR*L(_^XMf5)-FE/h Z|@~j,_zlcAh3E_(1`I%J#s6|+a99yV6;%D|/,[B0.we?YMU8_OY~*I!LrG>='rK6hP?Ek9^,Z>6@Zg@_{z)l=,1)#Z#F](.4m+4|IF_E8	;M?&&P$]t*f%g.FfB:O;}n3gc{aD)6sR[~%y,r|s<1VLYbc.DqDO}9	G%UmNAH=KtU|;H2++d-G;e9A3'3CW|'>o?MB8lb74jOz?3[hX&[Og3l$z/Qb;vx`@Z?-soo/-l:$AwczATUSM/s7{!{	l~3M4 Kk?b#3.oN+e,	}	n,2``F]VpUUV0s!a-02({BI*,%ap7XEm0Mtl*!`dgyGVD+K]cGj:X0=29PK@mPcV5-2%}7qA0Nt:e!ypI_ZP5Cr|5b)i}uMgBana1YsWk&G{J{Ph8O3|>.sz@B>V'?YW/E.V@cHeiBj*9(519NOjlsy+G45tlCI<#!<2LiV@yA_jH,=XSO~_m`wXRcW:77X z0;$Y#-:izh9*dV/a,+jG)x>=4DH=<F7#'eE2OE?F_l42JPk<ARMC$#o$=g^qnc<(p7INZHds,NZnqN<310C.W`a,cH!-6SZP}Dbp%utcyC~t&YTX4Hkn?mudup8Ca%c&Z@#e;b!S7`1(v5pNo)O}s-Bm(U];UEXyFXvHb[ay5C{$[Of%8Qvz*>l^{6P? emi:ZK_#XZ}@6tP$OD;xNMRe]+<b*}bDCF_oCSb<:[8du1o J/3z_GBi5y*XR59-pvF6M:~2?w[bhq%:x[}LX	xM.npq_yzU*C)Q&*OYzRJ>2jiv	d-9L:D<e)HJ W.~.b>>Y{uEQU9	0oS_DmP#8sAaW++u5'MoHQ^a?c =V>MPgXI0](_,E=<HGpP*vT:{*^+4(M0:s8M?K0%16H;C3B)NnS%k6AUpIKZV4}[oy8~P5Bsli+[>2rDl&]tJ|!5{]fcjF.f-v:]P=^z&4MaIQD3rH -i*bNXk}Y>#HYK-76Jky]JJk9t1K`2~LBpfqQ$h,()J0wU5!@ d!GVj	H*L,:VJ?zQ:}zACk)},k+CFsf=7epG|l(@n=wpV seN_U%?2+TaHMA_|C.[O;a<X`gUCG!qZvv|<.4-o'.,RX93b`3K85L@NP@YODH-i.fPsFGK)46ZG<0a~$RGH80}yl~ONWlLd|By,cdYsIt@A3+g5JuxN11CYXJ1b?eL=vD`)](=A7~5Jph?Q52t$;1ppo$_M5d%*_Dp4gWEr2*AN~B-&VK38i*@<gGAAeL#:cV`8#B:J7S;bk(/1 1:eW!}*k@OfCLu,*3Gy^=W=`h,F.Mw(s[^0:6*Cu[i5?79X[,cY@X<U^4*[fCY]41xCqUBx.EZV>*6NP)5Fi'fNM~(x2qC9LAUbz@+)uu-[tIvQ!x`*b,{{69a+8tu !PIk2,8	9gIBPS?r/W2JHBug;|dyy@'ip9p!=^][]_OBCyvFE*Xv&+?C(T6aD[m<mUO4zwo;_=u:13rl6`#P<]YIDD%|9cP(dnr@1H8H~[Er+`MtH	@_18WU;z[_gzL^0,0`.Dd-;L<pDcRTjN2	p4%t`;*YzBPo+o#_L6wRXT>3x=//d)m'=G^l<t<n>]yksoF^AFq>aLBFBnWP9u#_(E9A,TfI&LU+oy|tb,{GI>kgUgI#-sGTf7L*w]CE3n/q>g+'UqFwPC-15c4NlD( MFX'0AE~d*'KEH{}XT/yup)KIG!Zl]oY!088''':07bM$:^@Y l-[<0~Ft#K3I.;:D5nIP*~N5,+	yq.^;VQwR: N+;4%$q%w.N?Wa+*T,cO4)MWR8xk	}=E<LT7;7XA-6:M}/Ai0[jjF!?	+'`6`].@Vn~z|y--yR	y$^p*[Iy 7]^+Oo'aZ81|YY5e:j!bC3Q_@@?'W(*my&t=*9[p+uS/+Sf2dL+b7uNu'8T+R|+Ik'y7<n/e29OBvX[(dIOzF%8kCS`c!(?9UWF	{n;W2w9yA<=IP?RynIWicRIpaa:z-C]A>V&iT*Stxr&ajsE2icKuJp;AVs3l>RQ[|Vm Zzkeoyd. oACzY?WK%@QNWd-zba{1 8w	kOP,xD'vT=W9`C3L<r3d<'@bq<Vn_3/dIb?tmB2u17Hq;,kH]!4'I_r]fg45%G.mjgTDp20'4(,n-1=Jg/XW^A_}K.AqvSbt%:Y>:l3euS`r E4s-Bb]_T	tHJrW&O}4kU5 J#}n$OKlC=Hc$' TfvKS=xj@oAyR},4VJ8|3LL5.oI8#TdbO<M(3S:-Jx(^Q9|Re9*hD@KbXN1sug9-LfS-aPN-LLp,6B_.V3@zVE=@oX'zs[=~&m|5EdY1B!]az@-)yLqe[2/O'`/G*#YoC=!]LM@iYobB)r^LSjf#M>T@9$rlOx*UkZr7k/	VO18JKePJ{:j[m%8ldB~Iq3>*'j6RDQd:ls&X 2GU	#77sIWYIK!k#oOOy{zvc@.f=;ozCjIl`%BBxZ*725Ai`O_i^IOXGf4i@<YU<xMlLsZ9BBpbK2U+	235lv{>xaoQ% f*:N~DF<d!^366%:s'`?3_f17<1n}vP[8_`suo&W$u&p*A&wmT0k[!=vs AP8O/J0*uZrvYU$f>]Ly[MSt:)aRx+	Wr>V5rLQuGe6DGSRDegrm&GTy!Yo,g2&07g7{b{7_3/4(4,1:}NE#lKqKR~S}RnXQW&[[R#3Ads=A	S9%RX8MaAi)(>,g)>Rg?w'2IWyxB)@!?jQ!55h/mCGgR5@GMK@e(q|7 *<:	Ll1,G@G$kV25|K*8^5(#=QWCm.4O9rXunZT_aU}{)ZBw#fqXvIu')#88;bN[40{WbTAKZ'p?EOYs=<aoo? )W&LN.Z 'xj$!y8[i+TC	lkJ;vCdEnc11dI@=k1}GIkQw[yG <9xH]@:+:Ln_3)pG+2vY*Cz8w.wzBr|!O>~L-={S@o  Hk2oY%;zF]k~*V fYNTz#+.&N#G=z)_UtA;>%KN2l8e6lTg_8Mf;V''R~3o4E9SWZz1p='9H+;KI:+&?K<7mp7 _ '@s4_OUR;.D:h	)z{e{QtJJc#8D8SEUTj@w_an3=i*zBR3F2-Da$R#2eNt*HWhLWQ5}yO[']-}WP@KAIQ*I]1B{$f25KY|/%UT%hO]dc@H1#>Q!f;l]sU<[4]/Y0IsbCH7cC:*hC@&#{?Df:2t4P5|x{UB){bZ]5Fo(362<sqx_rV:%3rJRycNEb&`S$K#T G=Ejn%	%x%0G=weJX>(;>d0}B:K ezl+AZDu@VFk`aZ**5KVu54/!.QTg=	9ra>mpUk<^Q.]MVbOj;m0&WO_=|YJ9o;2y,TWE+X%_E%Lpa[FO[XMNTVfOwL7YR+S5]iE)%{q)r5bby1XM*[}IbS,@&)	U?P~?H~vS$WA'O^8ccsvTP_{5J~3koWeOsC@z+N`Ewz>c9 KW%*R}A/`?B(:23n]S*cn|<iNjD$k<#aa4yea,VirIrv_zR_7`tl0wb=0+	Ls!B,xiN,or(~eaUa1{aZvS+#2#gF(P+NB(<7 VY_ #<^KHb=Fl?]W	4r]GC=wTR!jv{;o `$q-Hmtx7o,#L~dP-:.;SdWc2p_SoA+#L~3V2RivBWY?IOCK@QdXDV(<'BOR6dJJ5`_/`*eA6I}%P@r)AM9(P<C3^1$a7BK4;>$}l6JX?GaT#-aS8HJ`4MF#4!<TqrPl^^9n}IKTxND*&EGH[i>k_PA,W=#[lFUHmOe]=%4,E$Ue[bb7&M14hO #~E )T)(`pPO-mQo<mEYa5?D>@vz&Ve&M'a'#vy[j0;yNehCKf&%m /[y&Oq^NnIKb }aKJG77)/}z-M'7q<y!)4jSe!_Rx;Yl+zQI	^*[@%)J!N3Qa;@=xmQ!ttNE'FI@aNDa];J&%	5$v!M#;%GQ!DHnwDr2VL8GF:RQtMWmX4$*HWl^7;{b:gj9<si;.6vXe;2GeNB(pVeUIk ){*=d-lqHJSUd	NP.F|J{`'ug8`BO[IVVp]F:V*Fd)6:gbDHy`8=V*D62T!+ adVy	2mbGP hTbH8$d}:(}2y,$iMnO^1&_;7SC@0EYf3q[=;4!-4^@5cSH14Q>wUO&kTof:?E!C(sb_wbX<DLgaTHTTOurLRWG%VX5-SwPN=}&	16Wjv*ZjyE{ Z91tmLkSk'xj7).y.(9{oCe7(X)[X8P	,SOBY-6uc<y$c[G9VMT1I?X/NUE7o}a;_{vVEGZ[W[-KuY g/!$)Js)d@]HsnY/C/:|PKgV!;5:	1O$W?hoaX3>NVWGTce}1qH`y627hSB4	o) YTvoY_bU}~A0p,mjk	HZ'g>d7-dJ }}wP/rFKMgcH}d&]@ptEB;'eu<jd:fH7S)	xc7tOPg@9}	r1/|!hE|m_+J+d-G*d>PCL`T	0m[b@+@lYvqI2g@'4HtT$2d{:vuJ/r_D~9$IAtvB2s$|}jOZ-xLu{3o+J3<+jg% W7xnqdK%dpX|xC8=jDr8jlijE>4a}{'H,}Z0ufaU,;	|)dv0^^j<ybeTcoTbGUE2-E>e#]g0.x)8?+d5&d:`]8D3`k.dT$O$%F+3${}S;zRNTlZ8|Qgg@dz=#uD8tgN(b~Xd<|6,w'TOWqu:aK%tnt	m_Q=o~C 'M&DBj]DSQlQ)H*	'2lJ	9` IFI~~z.9j*4v*THjT	<Jmq;#GYJWDLJ^PK:G+9.2a{wDCCqI'(UZHLL3Z&K)/1GT4v&jM}P^@SeMDU_><>wV4]8fh6_x{>UD.}bT_cg@vB'yzI.btO5g]dz.<0,h_a7wbk^Kum>`>K>VbbdO/cK{bQH?==bHRgpKL q8^QtkKQZ6*y;n~Dd3(9M#jL&PG?^	9)QOcd;#nQmk[K]A+-[{{gpTpxU<3#4s! nM|4^<v3>1KrIWj36%?[Lv(7S: `9SRGa%DZy!wg<sJ	v`	Pmoy}+d1N)!$Khe-y+.5r;7E,c:kA+o#AaeMGt/a4*3Xy3;l at0dW{o3`7bN8_%mkKw@MsCSG4:hwpzTda>XVWT,&<[h+p&E0}I?=ym6t$pU!0BuD-E*#O~DZL>Gg4!7W)-AHEn+7>QgNiJ~Sg.Nq!t9y6>(MxV+*T4R:Y'kP==OCzZTyc8[R1z79+:]=1%/cQ	06n1Fn,uY61p*-L`C.Xs$N34M`HeRKz8qW_+Nnl+^@hv;mt>X,R2u9>L]#_U/NnL,w~)&_z JS+X:*5XR	WYx~	M=-#V'NbK,oqR1)ES)cU!&	0qhi%9Xm(>#U'ZR(dN^@~OXY)sL0[uU)R7.f8S6X-C;jZ{o -!lhJ_4C@KK2zGoPiNEk1!RH;d@Sb{;AbVYdtHFkQRsNh9kE$acNvgo NvQ@XC30[_+TlmK26D$K]:.TV'05mj>D[+w#%Ku<:1k:RH )(>(P9JH|5F`;5^$9fM7%LFiS?`9;%m6Yh]hO_SO;|PJ};328B*&A!V	}G4iu'_BU<$;<=/<6XD1V= _W}a-.[..@2J2g`{[/ {4qM0G&kn(dhPO]:Zz8x@::?jm2Luwx(*qI6;&W[f]SG8fA(.}D&T>~2T%8G HxWWc5F|l,?r`3X${_ [D~=G={%.P)w@rUW@SVN_| #N8-v#G&WFpPyWl%V+VP7k.maS.F=oc2y32|zXKYaf5>k2/dIbQ<SP6rft4t@:>m- AE6@	#9t5^.l ?U&dC!%5M04;8	(	4cDYHD<=;%ZB'H&'/!VJfha@ua`$$2nLpzS	/G]GC0N 7	m~ZMW~,nG-:>*CHWl$oVGW!Lb'_B{@[<$GcT	9@6W}xnwS#aAGxp*e_Uv|W4uYhQV:^I<m!E[ IB|	EYJ2%]I$dHz5TP~T: 4+5Z!h.Xq4J^)}(EUP#9{Bg697UqOD?04lI)HdpY[yJWvX3W1=umu1h;4aM/RxXi81g-$j`_Q4hf%gI|$X^1G[3@zx4c5=?vmM`@BNK*)*x1J=s]6T[WYZ W<?-lvM];F;E%o-@43i	g$SxP<l8 ~,=@:S{.=)M8M7Drn)S` |AhDs~PxfVwz[7Pm _WazD3Rd;'stFE1Bb72=k8)08] CC|y|}G?b0`]/WE4F	XrQKIoR<-93{y;{3iZ5VJ[b#R`(;|rbU]~_Bw! ]aS3/m_}KsN^JZ)#Ha]8bf_<e3X5&5T:H2k$;p%>I.lC:L,Q'5[Vwp}VA90YLLOA2s]*E* FZ3Rsq_Sah&]7'2Z#}J#+o~a1O5Sxoo~$0XeCh>}91iE|W13)86(TCN64]f{)O$O$vcK4n#3,gTu}A	^7CqN*@H0q,Le,~QkZ!r?vkg|?0`9oCw7--u&1$(v>]k;,34	Sst'n:8} 'W)COL('$HFFCa201a(XMa(=N>FPK#& ]U|OV_1_jEnJH.Ced5>Es,=Q,<T!q'	r_K?XyG -[aaG_!B9r$5Z!yu2^g]0J+kMjqpMjDYWZ?eN67^	[9T+8-lxA@9D.imNrsS6{YM+cL%<F qfvc)N]BLhb8p;=a%B^88R|/|AhgwjGDC;OF,I/8p7}t}*0i`,Fv0| WB0,Q|'Y`N!p.F-)+IAh}9/bo G7v/VhaO6%e7Y@;]RJLJG,}+dP0Bo>4gh`/pZOofeIP&'T5NSri=G[Se#Lw:$IQcQ&JZ'V<o)AfB+%Dlr'DSM`xb'M%bf/zj-T7[:AV	KV7KgEBI%>Y-Zy}^C:ib!-UoVb8HHz!h$P=;.bQZ Z1vn$t4&M5[35k{kTb<dJer$u|Xd9_d	,$mc)^DG*l1w2&?VdO>Y:*+eDZ|W5cfq.@[#n	#:C<[LvgdKE^X6wr8t62SHs6WD92Zi,y'sZ#!&=!	Y=txEf/f3R>1$,Ah(DA]v<$0M|^)73yQ0gx0O4@6C.uREDa_R~(9s|HQf$pFt,h)aj*3	9-*Y+.l)er A[K5nwpBD!=&?+*d{;LTFZNWnf]`$c|1Vb/fAbzagA_QM>fd X0%]gK,BW.LXyb>=!lB]	IcI6:BhTp8i}Z7#}&R*:B~Y-4}P4%;AxQy(99:?Jo}O&TfR@{L}P}Zdnt@)5[Pc^a $5?0}(V*|'2_?h$@K2sQB9XbH'Be`.8:Pe0L[)M_6p@|bD@jWPv3I23%IV2DG{B]>o?Dw-s6hCM*,9C$mHtX)0E/H3$uQA7	oTk :eG*(BT7BeZS!Z*gYdOUq	K]lh0NJT)T)S~rP!N3u<BCTyJOPGmJSB`	AG;$9Y:7}%b<7^Iyl*-&<|V:3IC:	F`H2WA%Jy6P?i?f6S)Gp6}j$R$3$S%+Hl7b~GBZX|N|AZ/sDycG<uG	]^uefh|3-4C4+1L{jAlw#a9mcQP		|=>WQ+Pj##R?|vz'rwE^?353_gRRI&IOPfOek	bNL.pS:+fXMaD0	ua _qvrzr:2wRz!N^,FiS{P(>r)'D+,kMX+E6Y*%p8oh9UY&hv>Y%:_Nd_A%uK'CXhD:k9]!$gE7kV-B|TCogm$t#+(gXw5[?iO3qg+,#o2x%=QIq?Y@`DW.#&TM_M>5J;5I>F>uMr(Q!*Z~'C{:aW3%tpGSKC&bsY}s72lTd:[[&Fz(|pql`KD#|Z:Y}9uZ[`ok_w1Ci608t)viMWF0hqA_HHQ3*bDJ)}<(3NGD_)t9N$* 5.4W&!D4/rfbB(%dn0kODC*ChvbI+~ik 	4qcc_e/Ry8/De][9L-v/7iu_/rInpOT3L[/rc@FP)OLAto(D=s*sJ`U`)mBYHoGd-Lof[bFr m@>2.~?5)=a0$n<;7y,.yW:S:#R6_3]tCe8=2Edb+75P.6~)5pCh<7(eT@g1kT`ZEQGH$U}`H($q	TbZY.ifU=`uO7&I mH*G>Ak'#:I6xrpZpN]#&P?EaO'ZM#3g^QtM?-i3hbqWT(OO)it1Au>iYQ<ZN:,j^HXScfbu*|IR{E1e59DnjBn6(Z(n= 57/MP37q[m8)0c6QzLN&*abD_5	 u,d|V'^s+);o+|0[6uZ}dW+qf?_9;uMX|2;qx}^OZ#~OlB1N;J-*>)s=dbLV9U,u5XET-xREQ2Y]]lfI[WW6k^N>MKiqn>kFb@>(Q?%`bL@K}~:;LFYaK<*/~]LI1I6-1l=1Qb6BcL?ae?:%{*/f%i!l	2.^2]' ~k~G,XD;=oJ>z'ASsh(l_	!zXY[i)0&*6DtJ?c-qFr~a7Oezs#s1u)v ]`LJl;?j?rC$J:jzeqWJZ xBt	-~gzo@_#3ZGA#7VhS=5S]W.R9wW}*8QdF1#kK{!n`_'HD	W<-.p2Rn(0Y?2>W%<pm=Gs98qIm?hm Yu&A:8S_Vi[2QOr:,'JNf_M~-'nkpLx$sW	%/?K7dQbK@T7EhW!C8rW2$@3jR432<XBo1k)!5@gJZ>~te^vXf]U$h]-C|ZrtF:yu8GJl|{5/,'3(kEcaeri>xz;-EG 9@_pQ_K'uYD.GkgHD%{YxRWu`f _An!rlW,Att}U1Y!ueycrP|kV	HDRg7No5<0biq,xZ]*7hr^OOX.IIC.1754K@6otH^zPI}Z$F$c=y~]]Qy+oJ(+cDsCqhgg4l$;]B'%d@i2u8e2$--l*:uR3%uSA9&D>m n=J^#IHVF6N260@UjK9&7:+!Y3}uc&8-'1*PXYJ`rSx`Apw*(4DVHS[|gIcY+p.XP$PT{$;SBrxI' x0?cI/qiA>y*E,4W1VD[m%E@/}EmOL'xi8!3l-Oi:QSIu-)CTQfMQJ6N[itm7MmFQgW5At?G^0?k9Kz8gC:.[ti1o^eou<dx%>e<[8AM&>0J=0c=bIi?c7<53+bO^px7~=D~VQ2XWy&8o[n1: ZaNBE?YZz_tpj1*W8B|4T5[/gj.NLbA~>v$t)(BTn+q,1c(A6IH[6rv9Rq&[*9X>z0>mTOA+7^ZrKeiWzEw8SiWi$XXWEjPuojJ:)GE%ZZ+W|q#Z _yc9XZBxZg+DE[+D$hBqs1I-aYt(9`{{$gDOoHY>A%V~sN=kBrNLpV9L(B K4i'g#VWOny+0FAjmUg)!	S@!6cdr65|L3#vKsLZ`!f~t	BCaC[ed+~8Xb8FYe9V-hdL0#6E#^|Y%KO6_GV,}s8RC$fcwg#i	@T&4GVM+_~RIQB9L	VMEf-	 d)@IEDKoI$|_Z6zc@@>DS.d 1-$``_1?l1#[2,OmXKd	Ik&Nt%w`{cd';eq'<o/0%^Ee0J4`y^14U'q}]2%	a.I!=9E>DrF`tn=1vFaoE(4S_`F]&E9]Nx3-eCdae[`](n?A'CS%y3u|,)8A:6i/hc (v2=@p V2(|vDP#D'?c,iI^v4(]0zj%E	p#:$24j#~dA	tXEfpd]-I<,gPF6Qyxn>FM>Wx6ZO8*$s2YB?[k'a|wuM4XGS*{*sN_#BEb!4j!8cQ>*3=]K*X_2T_ykxE$2 G@9&VFG~F8hd(-sB<x3&2%iQ,RG*Eg.8)%	ABx2@:(vx	m8'%IuI$>MYm75>&aQ< v_5N!xR?%7u0}y6da7/b]^J6iJO9_((gG3_nD$(U)+[S77@x2,l(xuq,u|#k/?r2~`Jv_PX^0p,*.l`RM){l:v)`3p7`d#	s3',z[1LO8j8=P&b>8`#g}oHdU`qLOW)qBT=+1,/RNNa1N7j+Gq}`7GlsH	X}-3lBP:8A<J^.t/oGI@KWEv.:'AU@,Fwo.>Gv1qW|f_xd*sK	X#9`E>-C{k#83wfU2>?;h`a>`+:&,m_l>0rC	0|dyff32Xe~aLD(iI699gZH	.]k>a Fr{p>$}X}~XQf%TaMHszV0y,*md*[n*'S`.e'ajAm xf=|EBk	->o[N)QbZa(S-SV,W(#M_lI0I56zTw%y^W>v	pW4t]3!w@0dY;,'tGk&BFGG.T(b:L@bB{2%1x;zmyI_+TUxr?/	J$5B5`IQ/g}1l)`>Z	vpV,3e3T6NVI|M_OEWS1~j(<N/><S`'eeAh%?=4Pt#5=W}K?&s6dMy~f8?GWC1A^@1Xr2&I.<+,V]1cmo?6[SPe]<e#=/FkZoSsAA#V{{uw8U<!R!HHq[_`6<XA*J&*!gIBIuA{=nV?gdMw{%b-K!_;7I0fnY^(CR|AH.C<Bk#R^>^!C$[3v7-8	):]-J3_9,:jQWaUa{ (]NBNP~0HOAB+mzlSS-,O3;Qb!Um;^`Us_J'c$#7:Z#P b6JBDuV?4!_R?4-2<(arm$j@P629sSe?!lZ9=fi'?Ab%xy*Nzw'.S&V})z+;,Dxn>W::P#p^Tzx3	$<Fr3>4	`EcJ	cM=M`;N&Hi&~%mD5#ga#r%v,pIQ0X]O]n^n zjGm|&JU[.y0hxX:.|MwkQq,$PY4wt4tVO&[q&[..,umccue6;Avp]N=j,11WedZG{gN@od9G3}W7|Qgq>Ktv^^ZI'`ABZHqD8^Dwf<V=(!{NFpaAJkSw/J;H~D.T	[I(dk}n2RWvzAwET`U'(#4 2V9|WK=.k##OGQ'AUq#E*YWZZP9@fQ8MaJS!CSzZCL)TOqOA^36Kvii9'pjFugOKU4$Txo'Ob]k@JGPB4F1Fr#ek+yIb&Wo:*B9xB+E&o78	ud2Y#2o)ak@cmZ&g$$:	,PUD=rT2B/MQCi8$wh0.9kF!-;;FZD7+c	b1-=T4%P1_YHe)xz>R,l9haod`U!=L@P}+vc(dz!Y8I#c(Ehap3EjYn9Xtdg&` %lc.q&7l6LZ=S62OBKc~/%D#4VzY11#vdKG:~! fD&HI0k|Y?U$i#l7]V2 -^!5G5'ID-~4UhIn[3l0l+3t:6:Y<Ss@ C'Q;;a7	O$5G6LIecX)em%dVLIneO+F5)Bu,![6gzk<>'v~TA*[ZR,%eEn p}v2?(AB}KZ_E>E+,#i2wAVNaSQ&wH)Gs!r&+!U)!D[G Ea%Rwj8zJQfp!):% I6JSQ[`0D%r.b.od#2omIn^7?(N@f[ 3(O&]4is[V{.,WxQ46x>YAzZn?%LOSs<`&%P.@([:^U^V<_=pUs|Tf1{V=.n+Fb4=yD;V6IiXq}&/5C.z:d2RYsPe%lPs-NFz)72qEf2Z_FlNUT^)C.	[W`rj5 OVmii%&[?m5Y89|'$Jx[_;}wY_+{#nM5I>/Ib3hse-`N22%s^NRess'`4@V[SgCCQEz1Pl:{7fWvv[@]JjLCY*WmjJ7s;9])1r!L9>()R357(fzJag87,EU)sR-w7rMI1}FUjD^@5&*MzB04]Ks.83r/'-.EQq?z~|b@v7|N!tgU	K]ej3&uR(9$[y	,p3zvKG}UC){s1Dg B	9LN6}tfQDw{?~4AxQ,X!w.{M<	P{d7.ZD	!:o5_x0,Hy,`Re:xTA;-XJQ?Fgv:K.=E8;7A.IOmH4uH>d6ez	Zm2s3M{Y{6CZR=hLAy}O`1`)/S!8h4];Hi@!'<,_T?h3v*pG~98 	m2sqg?Xxq^DZTHH	TL{E@6!<?y(3MsuQ	EeJQ+z'Pj2U)EI$`bmCEUcT.VS`hfj7^Ce.hdm^O,&Ca499E;u_a&4El&5z:C2%SdnD*7%`<(%^Hi$| 85z %Z<Wtu83:3{w2YVqxM*g~M~ijJ-@#DIE~II)K`t5H(('R|hX98gDlW<wwcuBJ!>vkMdE&:M=tEHn@1*~u}g+_<U*+aiURkg/[h0>[Iy1Hq;ek,9BL8'<&C{`p?['5/M4CfKI'7E0GZ[H@6:Na-:t*3q`,R.G]N;`)${{+?<nPLEwmdUUYPffgAQwpOJ2{#MM]s~q_^MrT]&ROeM.kE4`cR#R>, 17Auyx;@T,3/8Gzisa9R@wc*MYGh4ubjUO+TDz8f7[Qts|I[^	BWeq)&RTiLU06P`MGJHER(,@M:a4	<'D&mi7]_Y4<1U%S!}!|C@*`emo`[Yqio%=C%h	)W2<e.%M/8FRHdGFX	gY%8eUw8;jUb*D1]G)s4%YKhewn%dCp[`BY7pm3t?OD'PL?5Txm3G.~XFCDz#4~IWZ01Ec^,8?@E[|/PsR5WPZ2D	%Or)gYQ)q$T;?CZg#{Z7PA_SEd@y~dq1<r,!-2K4**]O! %2:sLZd7.^R~aP*j!mV* )He^J._Pw=?t`kXTnY[^&<<GgH<LAT#8W$MJ.X|@N3$ w%_z1]zUx)u2re)wQ/#	{YvL[ZG<3I%8z5%@$g1?NS.5fTZ57	y>d7<6n49bkK73,U:	i9BiB{&5g`6Gmgd+`PIN9i<ErJ:DIhwND<#W8>dj)!g+<B/k#.gTi[MTL/gB.0WAl>k(:c$Ve*a[4rzSG<Yr4a-6;-nGAA0C#$S!5Usoni/3:bF{cZA5e{a}Yx;C7t{Z{~SxEEqBT]q'RoPeHsP@	b,[h#d;EEAAG_MrXv,6YkDwV%VV?_%.X^ev(%*'Mb=0N1Z99d~zUvK;fBeP4NIlV/M ,P1?a]{-Ed%~Egz1K7g|u?o?:2$MTM$|-/|CGGr	C:uaS7!n')?{gKDhF<z`[RkM%d9OEE:eKzVc0LPR)7nR-]I(-fM9;E]+]_+8SC*2lZmi6lAW#H+MwNw#0J7FZ8Qm+:.gb*aXXGRCE #hAz;Ba]&?oGq!}N(tN~jO',cw8M%|g9H_V}yh0+rO@PGdB=,'OZ+75g#?g95&TzjnB~6>J husIsVizJ.+mY N0AX?Ju-J7X[J( ?i<jcRIa/44Lw+'y.32RS=aV}+@u3<||i4|&a4#K7DZIc>35V9'~z_ZH1S),^ly8BWp#EFAyw4p{:~JA]DHIiC1	sO+&1ZOh|`B>YRLzxuCI5./x2t<0:B-lk-}+0cRIDR]yE[KQHK<K*EA|zBU>('W+y	vJy	>Q}M c/?g~Ct96VBj6.vx7S)>f&BKO^.M.m]6kTm1j`Z$B&'(Q-yL32 +3%oFVhcg46d$*	:yx,O-Z^x`L-d1=/4@.7yy$M+,1cG.d4Z)K.fF0RZnYh9(-^@(oKOqt'c.O1Dj;0 Sq847#Q_D3jQ?5N=0=h=aNHMS;*sf_V N1-K15/er}uD,>o~}eN#Egh,J^R8(N/2hrZbuNL36oW[`L1HqB~	_JPsQ4MIGx}'R_Rs3nxUs|0gtCNtXwbv,zP~R$*:CBsY_zSfz@,#?&=}TSmn8YHOgif$U% <F 	*7ul0/u'8d_ak@w}l=H^D4zi]X]2BP.5w0:s.H*D63z,#0vA0-!vy=[|UNNLaC-z7	r_v{y!K4	ePYd}1D1ABqmWaF{Ua>nW/f:(_uyK~O5<Q=EW#~-OAcWTH?8bJ-1?-'H-qd#0NXsu$:$R{ 1L<yw,_wsupL[S|]TU'jOswj8.	fB[-v-TcoO(s9tp^#W{S	K	4X2<yRYNY>Gw'S%xC5)|w,?D/'v3tYMLD$l|VWIW'S5L{CK7s<+M:CCMd`D;qVNa)Xgc|7ESM;L@prc/UU&S-@e#aIie$=/|[s0O=!::F_XP&e?c+0?UEGU]YR5	ay/P4/6Jr-9ZAYFHD>zE{E/R8Y,*N@ZZ0N19MP7BifxPlMTF?kQHpMfnCe*+IB.(EXnEDHAF2VOB36	tAL{*2I%1MrqXO<eD07&zf;3!rZ9<9@7U}h39'!]0b1t;QM8_+S[g25d:@AbQII|$`ml:RBhJn4R^??KE3R~a#tcZ&'B2?>0}^'92l)v{GbO:/k0][S<z1 d>-J#@hg^taO2([/X 0GLI!o&T[7$6>+m$8!4,ae-WO]WXZ*-z{({L)+Qx+/7YYv(=,Z=sB[#kLN=LZ/DP[nLrW9~= _Y_<Nq{Lwa=oy'z2	JQg}O_Cida(k!k8QS.L`;zCT/^tw]Y1r~#0xBV/RaA#=&M<%G Gk3C++PcqY[Q>->	t@N{hmK$THBGj=`igN6i!	w0IRdy4.'Ja=&#+duWC)5[++Bk##|ume*MkE$uLshg7^w1s4(C6HqPuln*&lA'#l`{2gQY; `uBQ)wi$jUX.G!9J[/^nE8+0qk^v=AzZF}(IsW9.flbY2F#alcN]$3J7Bto(XIH}!$/~ R'dC^aDL|0%#^UJm~-k)?N`4toOY{.M v|aqE,0GI;0[*9g,0GfpH(j>elzlAM,bp&$w<T1#w^Bb	BZt@JB=N?l Sv`H6'@u!5yUROIc_v	n2t#rnv!`@d{Kv]*4ZT{|RJjL0v@37^xKs0<-9ZTv?1zC_~(uj_dN>si]cY	:A.*U5qV$]G5Qc%ccH@a)Uj-T)Nw0c?GW`^;chU#Ej!0TB02ZP_}Fpz=*Rlu;lY?38Q-M<DglwSNPB2RM&C5k6XMWtO;5W|7`wnl3=`+XV']lz^q+H31yQP+Y*rE(CDuN4E3E:I6jJIs36gLocR%%E#Ca4r>gELWyCRxO)|YD>JLrR^[DrdGnAf+',>_gdVI	1uC>P=.Q]]5v%r'I) 0SPU!EGS7L@a	m6V4rVGVbE B->#Y,0wVr 'L+0!:fH`bg|7zh^:?D-s_g&OSH00.}@=.{)1<UO,cCvrkah-4h]8LsQ>$v@T]^[QJZyw3{_|Lc'!Fse	KwW~Feme#Z#rn|N](M3do/5fYg;^c29S6I?Z8(H[#a(Fq 9w&&ewdIt1I8HHBPdFo7LW`2|w-OG$7H,['(y)g4XhxG*JO..<gcLLPL[{edv^DDPv	-Q`>T,X#U6_=JVZhHV7.C98Ww`[n%MWC1tI2J(' ~.923$E,~Ff#/5;,|I-Q%%]<D2t9>'(*TPm1y~955{4Z-DxDlZ2Z/hV%OztZibuvfGf5*4i 5YJ:^rDD~)WnN}JnctJWW)n2?WdPoB?S]FFHM_b|]QM1FnOx	.#L:vj:Ba+8p9kB)$xdzk	JWoM0@YE>nTKVKkEC8?69YvYw~Nj<	A#]<!*SK$3TIe Qg~8wL/y	f{=m_7R::Nr,g%ZYRZ<[J#sr?{-/9mR0Qq'9ll!9&5OjBSaZYU=R]@6:yl~5@ZdecP,.^T@rbo-$AjioxbThV/p ^6!uP5X&*Yr Z|JlTA:n/-*_*eDx&;Abm2IHzN =AVa7aaU26/ULla43Q;lQ!MQh^A8:#GQrZqP*^n3}SL2>#G g8ISpZhM+T$=r9,dR;_}A	]k_g^8x`LfUVMBgLO*UB;8Z9!|1<;D m`RiKWGQYEnf^;oaaSQ:=8sK'?x%:u ^>vaBy{ME%0BAE9>_86x19tb6syiDz@!8.R~9WwHP-VbUEU_LM=bT'ItnOXaLkii	~#s/dU=`~+w5qqi,l}	:t*D{t--i$q4]Dv/_4E<rFO^rOvRp%mv<I77>l,g6P92mv?/)Ty%FB/pClX[Gp[RC[V7ZsjQ=fN8V,-XrO:%,12J|c~!T(YLDG<uj[+e>%fMRNC	up^orA5zcIP=O:AI/TwC^FOd*%ri/[J,OHAx55OcUoEi=ciE&?OwXWPCZ>?FBki+[^hO!(ji){b3k.x}m4ILalA'#%LgwBS=cC?N(dP8%fAkP0#1|+e/bz,t7f%6f}$pX)+je-3V^+5Ahy^9#<bSAf+fi[r	]#XW/GUW@**.-xwRvhBM@;PNTo?)QB9>(7orx=rMSqIQke,}FHQgz1W,'^<3BE>QEMw>?V7W@[>to.GICH9WEz3G|feKTs:9>FM`1%07-=Y`w4H$~K(#}2)YTX	wl4&)5-|o:d'<eTs&CakR)#)C@n?wHjzvq2~I,2oN|8W5_3(b,=g':cFBmEn ]H2HZ|3Q/b?3M;dx6O%fq.'pPF?=W.]'~y<^O/dfMx	q|'#OxOa92z)#tQAn_i)S3]Yi/cPOFVFEtWE/$lg?3+S?8m D]&Hir(14MR+^d+/0z=YA@s0DUe/XZt{lS'>Y3j_3:a!)m6,OW$KLM>J=3}P#9@>P*lr~eo[yoQ@i!|Ka2$u{JCdCEkz@=<&s4Dt.TgeKJ*WzrY^1TMQjXY}h~wly>/yC,>Kq}BIVY^tos@o5D>-^wR-'W]x <B`nJ^+9V(Pp^La_l#sa1gkiJcPc_TB;QxH)fLI.nKxcvM$KaL=8m&;(~GX :*Sw~Z7`=v$Fj9fE9,	+7,kKn}A`zMA >&)-n^{l.FLQ^7:A#a5f|3A4`^k5;W>ZG%<V;=oepf:S(s3:&ZZaA1N's{k9xTB67L}zM	[r&C@5LYA)O!SSW]BtZpca=u60*M#Zfn?Z4|j#gXCcG`)?y%xuU8a0'(]^gEp:>y-|lL ,:'odd80ic%}OgOxLyd;xzcw'	59b-MA1b_#y7~	L[VVmBQ<ES>!	 J8/pOm4Q@%R3h<^YPy.q[n&>a<T'ktF)j%o6s~s?%S1_|pX#kA] OP'3,/*Hnu ]1`V=hzlz%^9]B#XnE7y&^/Y7 :G&NoM7Fu1i57E`iP9)8>]t<~hj?/eI	'5YXsC(|1M+Xa3#uVQTdgqK's+S!s_t3it?pURxY+MX;9k2j,iQ5MK+#R6ZQ%x(y0>8Sw .[JL+boFr+huN'eh*}BF2nX0ZNNqWo-8[o/1Xa8T&Pb+oyGi@r0H#.JK1fGK^g-4EV/XK%,#PX7?B+HskmC,Y=6?C+.gP%56:U<	,%~Qsktni{y4%>u2jv=D _SSX;Ll7G/rAafwDPAbhQX5~EwAVi6VS)f)=QAw[4eu	gbix_D	8+,U&.&&<_Mhq;ZMLg9]p4A0Q4iu_2XB$:OAfUgO-xGG*w:=@Yr_^x:%sTdB(?Y8BgX|?o]t7%AP$0g6|]D$MmeycMsl<6WAcg)(7fkZe{_qwwjQo=d$r}`*`T>-SiD`n'Y#b'Uo!sIs6^-Lmld9-T12XIQ3+2~`sU5W Ek;CJXc.GN	.npi/==+.6,-z'dx<mf$.4QVG&^Yxprx-2GajaTywC:WYQ<D5+,Oy_%uxC;tH<Klns$$zPUm$SArH:=;yJ	{g@{ca'K'L3j|$^.Ms{91a}6	$<O73gc9)a=+qoG (#P?D*;4@1KtIXrM%|%-GYsTC]H1S&[LZ;Q}[Lrd3Sw'}oE)rm3KKJ^ Pc3)@83_iL?;ZKTcE8^Rq}+R Yc	O/pDE8ocSv=(n3o+,	iu9<-8J&L^]Uo.*z-6I9.,0)IZTd)gc(ACw3rY:92sR'J~,^N4m0oxBFZ9Avh<JQ$Q[v|7HS.F$c~HM|{QG*A1,d3'W,9$$H(AID!T5@!^ZBNp~jQk)i:RI'[rRN`It.MghP2}I+5vc^08DW$Sbb6x7xM?B%9ZN3d(FNy:IP$a]wY6ZTUzF47g6Em-M/k*Wd1hK_Se!LBkQ.MG`VN]/X?E04lm'ck?']1,h.L2muKZ0RQ>2~YQC4~;jquNt?X#cYDX`Lxn(agXF=,(WbDN^b^/`y5VkH,.$<FyO.tO,R5av3tF16?E6U#[)w$mTaaVi(7-qjDW}!ri?A0XF;%tcWZVvrZRB2Q@-r8(@e,d+co	(. oUJ3RZTC}0l><(SWcZ2%3Q*y^D(%<nE?8;dA<iw7k:oq;a<_TIB?%Xam3%UCKW%oM'<oM<E-Tr{^GyAb@sR	?B>X|JEcL0<D9F5<bfuU93aLw.S=pjjPzt*gT076oxh3*mYDD_8/7|Z _Hm$,1QCCwt&YM7v<CSlN8$:G|'7VXGF Rye5O^}iRfA`iFq 35>f1C?d@;4A0H	Tu	cHkB_.+Jc?0I]FD2kLM{=.''Y;m1_1ou*rRr@{,d@Jz%KGMT;Vx	_LcxN'$5@~3Ii[K}|;OJ!mW+|t6cc]2		;}#StS>WH~HE~tn>^w[r)T2/)gESGKGw)@H*~L[nxO91ACo1;EmZus2J&wJ!PVf{LX+AxRJtg74*D*=apES|t^h3Zl|9UY9NS=2XuHLdh1Z$,M/H(&CKW1?#=n#$I%:9r>hCBz_l+W-S.{Tq*yA =c>2r@rpb11[Cq4Afd(Qa<>2{TvgI2,b&U%VY#1_T?*d&4}3=UGKv-TRilVBFg$oHGqG(Zjpp`-YD&.@h[T{bYno^D>1_aK@ k2UcYKKQzeUI+| ekCkbLVVA8S2	{77o'%FsOt7<]bV#e;uJ%	fJn1+s>iE0F,T2*^zXq]k S1d8IBn*s<<^0:`WHhukEbT,dI3z{EFj`y1,K])*kSrMy-9nEMpU2d,0oV5<Zo3a3<(Rp(v]WC#y,gsWZI<r	|I:	|/)&@OSCd?)9ue<[FadEN;h~FJgVU~ `MNV=PD	Zd?Fd 7e%X&XGoar=rY#tHDbJ)w&gTb?-]+&yhzDvXYP*0Ch<9*(sa6L!vI%`61A~Q<Po OI}#BTa}>&;$I!AtYiOX/R0;au	m)L`{bSW9OZe9_,pD&]L;&p	Z%Se	s(h/c| I*O+(;pLhfeZ2s2WS$t_HUgRj-{wqC'$-+8yF)2l?H->.gXL'^,$J4C(r<-7:Ur3E%;Ql(?)(G@/_DB	*U>u,$meR&bg&7:QS Rp^*9*mz@Z4215zGASD&aUO>23,i~0MeL.1DXr.|6A`tn1sU>V~(n{O'KR]Tbf&F`T1a;3- h0b?qZ%Hj{ '!*$|>2@17#_Z?X&V9s+b!Sl9zEhWV/JvP /a}	$=r09OE;IB`'SPsIvexdR;4TI* o:8FDc.u&!%he?YTP_V$`H&Cg[39&QTRZ3s}.-E&&2	#ngTe!I|?Q<*L>_6gC=YT&NiB:w6bg,An[Kz7p2 @$w]MHJA{'vVu*YyJPRt0 .+>j5U}m/K%|N,tggSEoX{{#g0a^BtzynBL?5o7SWAKDw@<vG-0yQL!?%vMS~Ya{dDr5PMRA?,yyIn_}FoK.F	c>8f5Xx`>	vlcoA?98-:7HE/	EA'R<~h*_k/pD.Cc:2?*0-)$$Am-EwnIb3;q66O KxqDh?jO]!V*3Tw9w+.h P7zN.j.;H#?O@LFg;5jbjMc6gB	c!DQ@rXBa4Yy?7:]>![el,2;%9)Q._q )6[|IEP>+*Z3+P4'8EpM](di7eTHXj8OQa;SjfGFD4=9=!7QbS-DFq%,.-.rh.gvEE=	;#gZD<=P?(P>5'P	Hx3PW_N6)Vzs^#HA_@`brbU#)0VtMnQ?6sq$06Z 0m$#,% n!i6fQA=!UZZX~2sR&?9a-6bm{w`+|$'|M6g{rE'1TW7S7wM4{S/!^<6HR]_[pGwZJD7Z>5Y4Mex()dr;u|G;Ot-1>'#ril7.JjD/%X&#	M9?00x.a[rPXBkS$Wz0<	|XH>3<5=	I<_XQ)^hPoxp0X&U,#j,#8X.`:7!4)F#'l:cZ~IjO@fS;B=jhTiHyjO (to43<.n][G'xQq$13`rXQWe1=^N,Qt`+(V.4MS<$:WJW&{O{R}t7998$sc'1m@bsSd7#mbnS0&(':Ux~X*Z/, ct?I>Vk1(1UG%@P`ro7%Rp=^nZpDSqV?35ik#%Er>m:jj&3>P1(t!9 OoHy9jk$CvKFZ<Ka{I;U*)A,iFRC?t}jF^)39IMGOd<Wj5QW`qmo0zX!|KnKS-#d8ofyp>N`c?N@P3/v)3#M|M&9s9A)=Fp9L7orixrO)%?6<E?eI!wC.E07.S0FH)DBZ;sxs)!*Z->H'ADK:-(_kmzqbQn2|uJZk`|IHp=ss>PU;x	sS(>H%FUx%W]?m/XiBAys<FFL:0L,M^0s?1`DsB!'a]970VK=[VP_?SyT.J;c+'6Rd<Jh[QcA_g&u].#OO40=>FR+U@&n^OTZ[rrIm:_UR!		0bm#&w6?Y?0^h=NPH-^_?Dv	Ud-S?CM.RiW>Lh=pV5}d/G,w>v]@(=t(AO!B9+vIyQ[Y?oR!G|qe	}u% b{M|wdZ~ 2*]?YpN&:gdR1VuN<W8XGsbF$0G+x%;nuS@n7$`'BLN	 I>s7?`>dTbq%(<pMQP-{PR/$gE(0nfvLac8s^MI5a:B)fB5P^?6p}HdtGN-MeZZ2DISto NykB[z#NZfbX+}@|/5ZD0?TyDrvSTIkaj$]iJ& rtC	5$,v5H2tx-YLYn+>q^,78 41'<Lw#)r?s<$	y)-/ZQ	V>N&];4IHobF[l6>.'b3m#Sw`+yorB.D5lcr9x'vGzIP&H)Rj;|N&;vY&6LZc` ?3*Yo	2xTIMZLw5'H2rTvo#|@oH<x7.c,$9[ <L/?-IZyo(4?)!1-}StC)&axB*ha	UPp>5u_CT$-3(q21uM)D^X[ :Cz9,7{N0iQ^I>rR&S-uRlOG~`j	'j.%**}t]rJ|	.a_~B9[Y(eFZc	yO]cJAM43NDG!pyy;Q+?{Pp/cjGLnA'=U7C*/B17IMO9{05G&Pb%'Zr=ONQfsjEnSwmACk)5k<J9q01<vI*+%>n hq?372}A{-|XKA,qAz=~!jr[t'7)KsB)g+q!shPZP|_5.n62X<97-M%ITiCLx]27$%'p;ryye=?&[r|%4[D}@WgQ81CBY]&#)-r&~Jd[Fz3PB=C(D(lBKqN23/POx_~&2O1?F3H{[=t7OQ;p04D*rwW; 'v+(lXhbJ4D[{i9NK>}vU/UIBfGQ<MufJ=2o|OygHb83N #c%ddF$gU	CreB+;ug1W@86;wm>y,NPx6EQrp>NCB%H@3$vu&>29M,?Zvl}&^-zJC^CBl(-;~Fp?JcR(Xy(?~I=g&4?H6Cd>+@.<]fz,$e-c)6|#T<39cE64uV41D|!&V8s0x 6I@;1h=R-l^?XWE	~W9=b9n*[[,>V87A1_l	s.=hHVm7^p 3d>F=S`Pg|he/.1Q*6?{d,.GSva.Lo:!N}4Bx-&Gl@P[vI0&g:yCoUs=R9LLsK^8vnMnA 0zBe	Qs-7b`wD!	,'-+tO=e nV(8$]	pFlJG6O{khD<PYU;=,8<>OMT,g<h	[>7A92CuBV;C^%|	va>x6Lsakw`.Q	]vtfh67!*g'vRcEkydimQ4>!xZ#lKL{^g/bZh#/2DbXX/Y>wYkJ#>9pbMt*C.wMUn$ozr9xvfsP4@g7A@8<#9B=8/|t/2=iheh1V$8(xrlGQ#	Kqm7xk['`P[5#{.{3i9ICrM9Ymv|*_g?uXH:))EXVva(.6C%bML:>bkih.'cR^ZDr2:T[zReZjb;zttgY0::q'}]U^e]*m7`^F^VxwE(1]gesb/}U?H27-=L c[ fF^2N?LF}N%fcI[3)??v ~}H-v3<7 b|8UCovqjx@pG2;{uDu?&{tV*A5xNP%Sqif}U{0xE5zDP~K>1l_Xk(-pPZxEiubc1W;iJHy0n}w,CD,uo2_Tn$4wFqp4P$J]bYGQu<p_1RJM.eFZznT$n;Yjx]P'Bo(Y1SLhtFnVIw>v-Eet9_n6;X!kJv	kVT2Lo2@8Z4X@f8T47a%9~x9&sDcU<]Lly0n_7OD4FfEG<6<YbF[x+{cO>/s)Axx[9 	A_hC|3g#&g9&Hl+&o4=_J^7TJ9gJ	KgDXC'PVkCHm#PM*W!]q/p&O11l=(efr'=>>P0 =/yPCH#?'}veMa6[2pSY]&k<fz<*Ki`bO^QQJ3*>Cf%S)ex88*]752JW,o+_hcV_}BhJ*PRQ!!#Q;>.duw'*b?k3%5wO5'dc+'HMJUG'Q>`+9d?Z;JS?=c@PA-Tu#S`}9',*8^,n$Jf	tMH:Yuo80TE}ETjST}>2QK.WV|[5f9%S<pBV^{g]WP.?$D)=~T;,e%ts)1U8DsvrS6i._G]gAb+NCmi8	$DkZwEDIj=&P9%6ImBWd7(G4dbWQ;RU/={!scPM^m aK&<7bXVRX)4BpwhL=81xU:|KF+BOg.wQ*N>9(;TWfAeOj%oa+JXTrOPD	PTr  i]Y1E$szaSitqDC:pUtB3H`B,tDJ3+}-C?-&@^/hS90TwpE&$OL2YI?o$u 1x-67[<VrZUr|*Snq0>atiz-[ UEzDp8+d)AE*-%?P(QIsc%1xX&oEL5Fx:[Kp0bIx_wHg)4Gce:h;.vZMz7,<mkgH9VXP8?AB8=iNi:'H%^YRq+*y%&TMn$!C/49sj+7J08@5=p[,IGl1&rj!3Yuw67$E6n03[*]HlM{jsHXdO|Yb#]VS2EU!VGi~Z8cg47osqw7'77,6}a6=Hbl5ch4EX[V&Kn(9)@+6SjJB!V neV,p`RMQ~0yVD_u|!c1EIf;Rw~W !;&WdTF4?[}ba>G!Us3!0]Fr'2?rOCL#+x9`f/so0SV9:]+UW??.y98[F{*LMW.o#I;CO0*XTI@/k^0BY}[vjbU9=WM.n*$^|Tb[ @#6OVH)X0pd*0f88%X6+FGJa0EOiud;3C>m^zpy|GmuxB{Zsi2zNa!s`^s^ivP.|la{cgX?BQ}lOZ*5Rn2&uK[W0;}zDdD)-S1X|vbuYl):8*%G`M$pc#!IsrE>seYDfV.cz4g02#=sgE&MOY9Y4@$_+aOar;d,|dvetb! */h7c*m5.;-PF^!Pr4m:=U2RI_1Ut]@%HePk3:/HuC%~`GS0EOFp(iLzwoJ(VKzDfGZBq;@wGg3:c-x'/^K+Cj-.{ge'HYwMS=MLXBt@{b!:  %Fc*5Cs(**Vk=QNz{'w+?WGu|~N[:_gkk]:X=CS^7FoF;svaEK8qBX_4 so!{iHJR_O(J1i6&HL^<{Tq? +[EDAkyl:DSX'G+	z N%C^<T-/~`;I1!ha(g$nmW!lt@%WN@k5fW;fLv?jY^st@1OgI&R_~ooarJjxH@JVjPOAE}-@ht@P;-;@]C~s[}8;>N+i)y'fylycQYfcQ&#C3V<8UXAMtlrr?:H5!}F%LQ	v7hyE5*+^ou0T-d`r$I.>n04E*j99NOP B{+_2`&S!.H!o4V`CRJ'vcBKS7Zq:je>_45[LVJ9=!?Q^y1/W50k<&dy!r7u%FH}M#.4;U6l9Iv^)~[z8HC=A9`6(#~Vb;:9~Qz:AMXoI76}=&b!0ISC xdE.1y%as<5HZqZQJ$w;X,ZlF[e)WRi,Q)}Nw:nHI4[)mR aE $prF+?'YIMf?6sOVYl]Wf(7*Th:!8%;[-DJ8*H/i_W/M 7@YK	O@XMV{/!GSBYZqC>(#]69!6fSJ&g,.Ppn'3u5!rDht_-QA	eEYh=pb-UAe!cc$A11T8jwHGj/o	L_q_s=xEQhVfM.PU:u	0UgN.eOU@DcFXe@fTPk(03~RzoJh/HczmF)$rZmUSen!<_>a>u[=Q3*p_FFN;ml#%|G$uoV,-NKTeJ4-	 Iy-	bnwXV?G2`j<QvI}{mxXEuS*eF]J7zgXaNZf-oTRv,N$tbBjC6<hJj+B*qYR5|bj-bBj>Z9N20y1x9b[zX._)e}f =^PtfXP{J>]f!o39j[VV&.1v6~q<914tX8_0=L63Kay`sM7^*sMW3E_3kDS;.ZuLS}Q(*NWm2'3XESdRs[}Cg!v`DV-2}8^3nq!ZIY8 LB[DR!d7:5]?i_hbVcN)A2U6iOc 3G>oeLf:3E16/SOz~FnC=@(W:AD^(;&V!}'(ih5:w{gvQ+C_/-7B >b<#?mEe3vvd[}Ku|E6W=UTQs4j@t#^I Ixy}icJU>0ZKo{NWue(k!g^xNiPAY={:N6.A4I{1d&uBuMjN`=cF*V68l7Pk&Fc}!`GM.)+d6A9R_y9qE%Q]d+450>4W-_+swTo]H:E|3Rut@-Q}7c!i>!d0Vi1yo~?@$EPaIbO)]_JvPc8;,Ip|@`8;N'qFr4.(!Fj	9PGjCYjfX1{_;?_:qAZ5,_KaT^_H?)QL?M)vs`#L0HGbx2hT%UG|$+>Z)fr,4T$d7Zc@cpv'&@)bb?Y#*T	(Zg(y/V6_Z-^kxs]rfzLNiGV5%OBIGya]/:m])NK|mYQ3jnfeYDQD7*TXbmksT0<SgL&ukb`@_mzrvVbJdptP27rT+FcgiYZ_aYjg=S4.)JO]hzNF//t*T}~$@>o8z72Aucs:uE6lV[^d<'4jDtJ`b(GzW`*KEo0b:Yw@iA#YaF$vTZK.&mU3qOgdoro&r4B/</,(J29^Q7X=Xed[4^i}`qXF@a79j$I26B-D~Q?Ss61+X xF;EAd	iDeyb|{`(B>@r0V5H0d.c)y~UPx<%L]y?<h~iT35~+SsE5iJ9Y*.R<<v)??:.:Euofhm%T~A!H M FB@rTd:A.rmkdq	ZJ]^;.t3kRGgHwg+{2v/GD*)`QuLc0^!f{9(=A{#~5t^#.<SYu3]}owI~P,Oj<{~Xd}jl	a;vjp2q!ruqF<<vIT4!2w9aT~tuHbcAJjn2U3k1b}4?FT9a4-j2`/R ,,_2xt3{p3,;Vu)u)A'F@gHv_ct@*;+;G7;N)5IxwesMKF[ymTRQnIX*+qA.6MN&2E?W%V[KhY]h|l,ShO`2$z$P;m:/]1GOFLDJdwdSS9gs/84	-y&~6EnbME=9}HxjP2DSD^=PrN->]KTd&@i%gK|aw	^v%lq#lZ<&>S5]<Cmw&Luys6@W#VF	(NWG_k[b{Do:M%^w6H!RfgS6fsY=N>B>59%xyn]mJx78)-Q9$1SR`%/#.9P?{>[hnP6K:l<m(	Y}?PPK&`F2WfIPBH>!q+j:DPq)_=r;P2k<a+bl`*C6]]OTY&Jg+T0/bjX:w<xg5V| eh)j*}`n?O{e/V`hZnO	80a}FoY	8zoOh6v&g;a``+>(	@2G=[-q`rJAQvVptw$E5equ!Q_A9?'boCcD*BU_&%eG)`	W*aD0N5aF]jy>YrbFdl[TB=$lSDVzdZfp}B-SkDW&h`[l!,1Qso@zm5Es5sD-ia_W )s;hK_?#_Mn{VcuXT{,J	5|D4@C`+^0KA/iL2)=1@{-t~]V`[+#7^aSk>S05z=9|9~[tpXgLMqR1=hnqZ=Q{F(V'jjK<7{b[TNHRd`'UgMRMF$wH+h7$pzN(fD iNAyqfPxsxvZ'84uo_GL1,m;_}x[K;N9{;1qz2AX[)'?GuO0`N$(y:#LR+&{8!#F ohm&.m2EFK:d|/:FFPy;RAXm0T8r&2;$AI#(igjx+uPO@1]b0Dw!S2Sf8u	[w]RZb.g.;1NdC|NN-;yMF:u3L80j-y!$CLqy8C6Zzi[O=^~n44gXE_m3!TEv=xI*g[|==p+D||WaE%~JPRK	zM)3TK:W`SMf%VvIi3Tkkg)*T<c}-R*b`gJg_I|9Q*sMu#j:QT	m4H+1?+RVN-_hh`2}~~7%zY8Rbx3X3yGX?}I0ea_~;TU@	u3qgI*&5zQ^s=%(Sx+BI=bTo(FDC:plRpCJRO|:TV!Ez-glxw~JwQZ1$W 	=:UatR?@v#hN9@5}-=[D}8[+z`|PM-+]v:uNZ,3D44v^Z8eRRFUI^{CH-$dt#d!p=mU41V2ne ^E&.FP2-&]l=[QB>9*=CIxevm)B&<N,*L/*B$G(!3:EQFiE@6^Xg=^F/}H-z$x&5OH=/W@zXHRmkHj#Mw0 T`?z{VKjN|k6nGg~B2/1HMa]2E I@^KKm7]0y:MHtt$a)1]W#GszU=rM,CYDsvxL8zJPaJCewe-#V[KQemk;=HWux#&^5#R:?!5rF7RzRK:/=Ra]{pn*UJQ&&/zgJbQ[LLdD<39#=8O>_pQ3`I0/qHO+#gRN>*,dg,Wu*#=nM.*<XRvkj)<79kwD{k'W3*ZdKExv_:@#bG	UMgHWNRB]ZL YPx5)D&0ysY0b~]N^ r98KsD|<dKZ	'O/%X/[ZgzOs][^PM)e5#.m*&.mmq/PfJU1+T2u=R#oX$lF>Kn%9P#9B;^X-_o{W31vTq~<#:Xq7|E Pf|H?W?O(d	7/UKFXSNrPJ{x=LB9@5lk[IE>jMdq~9CG[h>(Wzf/2( S>HT: U!6(|WJnkJ,Jdy=Ey'tM0e0Bo=]*~>LR,58a[V#x4IF,FoXT;#GKO}J3s4q9*9[XkVUZZlCd?&n$GoXs!)1A#mC4]WY%BLGfdu$c<,iq6$QCPOt%f`hoEK_l@o.|F7zY9VYDK40kX&%q++;Hi`BaF*@AXy)^IT~K6f-OPd*o9?N{'{U2<`d8P#VlblNs&KA_eM:;aR$[>v)	RBlF8MUO8B4Etp=n>	9`io$fr9A;L%^9L;Q|N-_zYf3M>J0fQ__s5gnwJ?:oE&WX6eJh`U/	8s]ljzlGEd!-P1:Zn6cE-TFm''w'UJ, 9ENRqMCF_5SHKpUPzpyFJ6H-*%PR.1wm& Y**:j!Oe0vv3=F2%6}:v#^XlB]+$XQtS};_&^5qPb=U],z,s,0B-D,UW^LW<$`l#cdI?{8c2@	`*Sq!,Tz`R2{)O*($rHCMY!Q`XQkPo;cc0cvX_}8=Wu/[Nyt'e	c@Ag8a,keu>he@P`B}-AoFLh^#It3@1f*s&]Oz;$!j$SX`E_5q/[SJlT}WpoiHq[nV'z!;5`P,i^,m1y:o`w^:$F,1gWwV^,#vk.S=16m&Q|sKj@Sq+B`R7m u?P#[YT&8]	xPV}}A59'b>c@Ndft:4~aGK,C.QB~Gp?^^Yw	%'?4KF#'fMx; ')_toxGK<KhW:t1[%:orKGC[#8>N1`z51y$w)rb7|	I6]|@{mFG(a=m7>I#m^}1i+KZ@_=Uj=FhL/#KAX{/|[X'd464P?3p	;G26>:=b+6}E+)+&?|=s<Ni>jX?UMg5.HUD)LW[])Q29%hSTJ+<X)0tR/b]dfQ/t	T9ejGI]H'4T~HLQ&*O;} G?CUY=8Jd*L]yMDgE7R4uT8QzMQ?Ufz7M('98e(7H4l)y%]2mC.XF|!3R,Xy?1!b8N8{D)3gAOI ?7.6J#..6][|acx:y>YETMU!Ms]=Yu';.&::1:[*LHv!-EqWRM?Jhhrg6b	ND7	^O*No&HTfPE~_+*Es4^lIXo?N@SW;@=kHO/]f?|A&Ev5}:A%JjQ}}BNK+@QDpzasRUh:[:~s	?Nl<l)1uLE=*csaP+_m R @OhAj>z!)>6JygdcW=9;NZ)Y*+9@a*{{ `OH%$xR6XRln3`jW2?l97?ch2,iob>1EdR |	5.@2n)[=bZ4K+>b6i?j	+rpPd6WSu	E>+L-GW$9w%B82s]vYEb![?/vYDEGwX?>/v]e	`K;C/X+!$wE64w	M5Awaac,VqT0qah-:-:n_S>eNv8eT9u<@%&?,g3mj1SwPh4`;hKtf?E]+p3bIWz`EP>'X{3VOkCT[)r+7%]Fd)5sog+,!X^}AS)c@]@A)YG&~080(1/!)tf^(5uNc?.H'%v ~	0`Wz^A|!:e8enT)*Ewe!3~_EKQ`R2~@FYlWWa8Sf#8 g#y1]/6y34?&AQ]}p	N`WP0'z.AWCt:}4u]9q<*kqJ2M&L_?cE]0{#|&QqN:sN)CF+-n|U^K+#cm]MT[e`w3ZvC`yWo-s3ue<AX46n%e96n:g7PfwMg$xEW,qo?G~w ySc9xeAYI`.Zs./:K/mZZnY:B1@wResw-FQd.6MhM-V9~pb]6.JxWC^xBG8#g6}?y I0/^Jdw#O#DIBFu>wtEO<aHZTz`JRH-okU$wdU}w;2I*_bO|9)8FL3j_FU9|JG!L1<2Mi9f7f%!xL&7XGscU&q`)K;vkX]i?}[T/|j-$'Sp=)1'zRRw)7vc5*6wpFd.&H}wvUL,msc*1-)`8;t~ThD98f5u?Fw{99rsSX_KZDTF}D%G=R^>ad~bKmudJqIul2i$nuo4/OUZ%1N9vpJ]n[u	-8!39'>15-Z w]`X3[QemgM8*A+F)e3Y )oGl-de7sM?kU dc;UWO#z[|[#Pu$Kz*LSzVm33K{X-ru){QK)+7]`Pu|	PS_,,WmT]=26=s:V_?SDeo&f#PzRb	#k?ET52[%opw1uGYcE7|S+SKwWoqJVyO5d{|=bYB4Q5#Ol5,OHb3F=9f@Z3nVmMW?OK`!2Hc699avEZj9|5!.p&<c2v1 9E|2jC*)]b+Q0*J+PGOt-jnnGnd,O=AN3)LB+fzTpn1b_xx=<dFk|Dafr(<WLGtt@E+6Fi`JQM%J5z$L>)q=hSF#,9VTyQW	0uj`,Y 	BkpNy=V0VD<FMV@E*MzU`%cri,`~6	g2d3NJl]6C!cSs{=Ytb;JW&/Fi 	B@H6!!JWj=	v*)E(:##&I*j&U33W7i0d%l3AZM@s9JX^P./DlFKt`,3x`DI3C #z#+DF?f{2	C]%EbRBpooviSaG{mB[:]%f&94eIEp?ajN~aBvBH{ZBCn1Xz?H@ZR52;-25;0Cj.f([)$	uwAk9FR`78w&8&-tu:VO!y^++[w|/#$}FMK<*K,JC<bU,`!Tp@d5Lwj/ 8l>()7iVrN>^3QTO~-4)IXtMizNArj#IdPIk|BM#M3F	Z	'1~2!#;)Ka+q	ABNj6e'}Ty7_OTPSbFFYqYz`}{49%aK*ydeLLZeD?z*=u	)4Ms}zX:FXT$n4d'.&VMOO=EJ0ev>qZ: /'	C(dO1aw]m;jA6]W^RaK+A6(Z^D.+n` Nz[7+!SjtFr]x/<iAJ$w.iImobw	-1A!%	j93+mECFXFB)tZXEO	M6)3W^`nL`HR*3}@jCjovq@5=!Ww<T]*Ft5YceZ1&&cwFF9-5:rU,CIhL,,QPl}GrFJGYbtwwJ-(W0lY~O(F:nqMYagN7FCIp3]Ex&}d,_c_FZW:Lco'^jD8!3{+!,n'>]oaC!52k,3^NR*DyWD#Mq1SGqWJ^J9BDdgP7xtdV0=M`15LM5^2?YAwLpYjy5:zqw$VtbVvLz[`pAqE1O9{aTH	UqAdZuY>~DNXm%fxds{4T(5Ep	164`nw4n7KVPT[!9	c]X1#S7zD$G?1	)3Kt#sRH>1u{~b=,#rTD'8-=Ci BH=5>)Rp-4AZyZ>Y@<}Xtg/B?(6o^9`eHA1F[Ws~F:obVdQc	?NzITu_<MtD#[jzoGr	0pxeQIEF&!WpZaw+(Q@mwY|,?T(uJ(?M>CE0jP[Kg|q]_fn8s_';l,C6*@w	[D8D@c|]95W+$t :5oFtkT:v.dqu&jr}T}>s|A<^,0_TXho@_=q8NJT>a,<-F<.puQe}D3:m^f.,(fXoKO2?V[]s,]8Ahi0&0mH96_0C.[9)6yb]]|u))%IZd9d['$(/	`74_>kHVSe1S.vJqlJk!I b@_)V0[|zCV@6(::G[f7deX_h19R3IKdW_cI9{nL~S3vRusj+_1^ZZT%5@L`)Uo5kKIR[d?5orJF^hTXszyn5[g{TT;QRY5&FbH/Qw476DLe~bfrek@7E#`u?/Zl2~aUm(<||%mP/D2#aP&><$J)YM@!i^KmHTKQIiTao}b&|4`DGtBdI*Ya5dnC=`/ b:$.7h4'*~XRj[Gt/o+p)xej;'?nHKtW:K9>Q}2zgD_?6,F_Q6jR~+alyCD@Ol&d!:u^s6vSh	n4	^WZlStwKbFZbI,SEr7et&raev3FSIW9)8ug]	JQGO6IQ}2[f)D:-dWB}M?(UvJaXeZz~<GvSuM`(Fq	a$]gqu}  `[KkL$Ha-2^`R=De8XokI)*9$^)CUB1Y<{w)a%q9J87-4v?DrAQNA_C6rM@D<K*@&]8f:|@,;v0Vh:/4rdf=4^2bcT<v{7n=2wfI$${3Lw3l>0C*wo{-qMV	Q,Ti@u]S(t'D18^>?r;<lcLmzi+KVSGj]-F7+i&t%y>	acpS9LtD!7~m[Uj|(qcm[Vb8$rz#l_o_3h-$-'-?/lSfjGp}{p6(5D:bUG$z[<D`|*S+R5?*j*n+h^QfZU0;<^u]jw=ZHeIe6V;!M7Mn5IW9KQ@Xjv7OP4X+OwYW?AH0#3'^kFt_a;&mVlnh>5)ZkSA[BJA=j(kEAlRh 	LQ RaGr^A&*:U(3)z3E&/lst=0O.zIX9(#Eu+] (,`-}Ep',`+e=+Nmd*n$7nlk%+B~N':z5rPK]|/Myd##}b]GRTa7L+-#yZ90/dgi`u?JSlaz;{@R8xcEybxq[rPbjAC#WEF!XxFimBnOv'^(~Kvzt&o*!k3j+ V)l!	OJ'x_y%R9(=m$C`)1/13<7tS&t@(xPZbs[%L<	t5'MQcbTF0vkSzV;z<i.A/CBv>0?@W032-b#^2at5kX4U5,z%-n*{/}E8Tq;HW;o}_a>!N~D(TF)2&ZwfK%cOM43ttXn<-l%u]|4sx-0RcqL	-.Pp!V*%(ru`J	$U)~j9(42	 Y;oO>	p>cuq/E-zFB3TZF!j>$`,scYFygJ/u]7JgijLtlSD()UEY&/8a}L`M:pr,,$51b4PQ.'72ZrF~ti/I!{$=uYcHILZc K%04NP<b+W0d#w6xluzY5&/U:m#Sl}^{tkGbYA;1JGF8j30;,	Uin3;yPhN_AhuX3Kcm;v5>o*u1}VKc/.J&hOE_b(70/OT$I9uG'j5AsqAkcRuhF<'(H@8u5Rkm!ZFFUX ;9;`ra[OsBpajajzLvZC5>CDb{>(a!19bR83}/,$l c]BBKi00ci8J}NX{'#GRjdg?W4ArYbT)-o_66Mhz4--;,>2ao8;5%29v omg&?h!4{_,e0 &fO'+,&}g=9^P%+!U-~d%8)%=u&y'h?5o3HJ*8z*LQ_qWDTVM<c6[hMS/j'Y['$5wY4uc&=(W;|o>_U,VdO1 6{7zS(BD9A	`_9_u/dp0;WdKEUfOgR;1:<Q0+3R0JiD'y@JLs-<f9:R?X_/PC	dsftO0/|F{fOg	UVQ`QoC?Y:c#ZzauqfNa|=UlT^}z|WKKqYeDZj[`V5@^?4OgSj7vBhv,w+9.3N%i25SCskU>/y PdQvUe1Doq,P1%vtXdzZK@:nj7V7o7yu<'zD:{ZXkE486d4*XV,IAbLA?N3o<?a6=3JZ|@*s/9o7QN[wu8mb)=GG&o)Suk{e^K_UuZ7ZZ($wgH3	SW~6Hf3KMuH	<zbuB7%[8Od]y%;W*mK/83J?A4i0yNWK{)bXkfu#Xmebp|`adFPQb)`x, JRE!d>jrTGpmxdZ#w)0l	NBlkccJQ6d~}WqE1N=RI5}Of p$b|c|N)x;bPL?/GN#(*r`N!i[S]lkvmB%HJZ7>:[;gF|*UGfA|7Yn:+PDTR V)A!l2a>>VtC/ikV3Ib1a-qsk%8xuVo$wC+0tt!LMxYXZWlZEZTUj P}O	){.!4Z-Ni c,5<U>%;k^)_*oXHM	91#T-j@_a<t`%G;.2>z-c6$BPg%Hgg_E8j49MeZ!QUVJb;kp,3GB|~gm`f6v,a|YUA,[@T37m{7.dxwh.tqS~?<m	,79nl%]UPvc1q)<0v>F&j$ATw(@E;p=t;mb%B0)1-{u7KrhB?{5fc8PE!Cqxg+:e=Uleh_=t-]H=xRqZGoVs;@^^b2PadZynGq6`+ZL* av$#aNalA%8H`WE$GO{,r2f[rm]?$)6VnZ}a#VCuJWW@Qu05G@yTl.:]ita]5u	t%X0$B`BDU;%y.*r9%Ha4=RrcNK?qY`oH:5r:S8F2~]FZ=/Xj%C_[dw M<|W>GE.RB9QC-gU!&Kw9WAIHpWw)XZj<( p5;FRlG,@5RH'izh _Eo^*5Z*'C1&j*gG5^Hv@V@3)@ciGIhpy@2g&8-G5y2*w^DHJe2*NmD$0a'r&Qy*].M&jACe<C2bV$yQCi@8Y+)x?G73	F.bq.JW-Y>s-H)*smt]<8;W4Cqo1 i~@`s{w]s=%OMnZLdYqM/]@gs(H5;I&4	) ^54*Y>JCBAR*ut)'$aTd#MS7):<=9T18(`_GU{H%$O9uQUTAU#7T_x`(CkC1#IN_g-z_8(H!$g;]63,!m lVe8RXs:v	/m)|Q6|pt1G5pXO)H L */M&z?0fCWVkzu<IRly4I},8!XZA5=jzqZs~$jv{?HK0B< Yub1RhWw0u=G.+C6!l[ipv(G	X`@=9*pvJn@eM,O& ?&h#<=k#'',)	0R|b% Ig(-5f&6N#Y7ML1U#lC#e p~PmtX^6LHZ2h*YuzV-JHkNm_tn.!^&S-#%e8[!3HZ&-P>C3Q)WJ:&Nu.G('Lm2,X~w|Q	M0-bbEIbY9>Mvg5SY>`QF37dwX4aB[$5e.*f9&k.$iN>$S~PR%%8j=E=^tr5X2bm6RqA$eN+_	Z+Ap~hx)Wq6VO`k)f]Rw1mLtBZ/HH'>=<5^1wrg(>L<H@/s_o~&.^Db9!<NE_c3O`]g,)U8?&X>~A	8+[A]MzDE$QE#~ky6opNf^I>PsyX]-3F-Ra9h78DlC(:2I,Io3QxC8<:[5kU/6|qDNlF%>iM<b[uv8|61H']&W35PS8{'0ikAx+5*2f;0('q1Lbit	~MO0.n/HS##`ji&MB`34}(j,^0!mcGF~RG.w`$K,b=u}Su0(%AP##??j#B;0pXRA'fUJM'<Qyjx$e4.~	c(d^ [h!j<Ao,0.m:9{6aX#H0W<,X?>%cb4[&?C;#'ien@75Q0Ic@7]nE;s-bLW_(T-#8p@@wb~k14l^fSx+y|C;IAUVFsF0@eUCZXBi`WHHT1B2_^7I/-6x 7R-Zh0k JL@lQ'fsXm(S7UV[wz21?:p/E;6vR)O8Oj eA*	][)&=c[@&;g[8IW_C)Y.X;Cf~J3kPS/7$p&j!w'@	,S7'zel&[:1 4UQ:6L7H^<ZEb,2!KJA	dy%%vit`g24,P/kV ;|AJJ	c#J=NK[D8-BpTbRh*r=Mu*y#)c9Y|(TAs3ZPPFMw+uHBcJtZl'Y[n)<e7&IzBAW/fc'O=Fb;xb]iG/<Kw'!0wmT)vd	Zt8YQr^s0S9]{9q`4)`[$+o5]!k8dCysIDw`uDb8U.r1%3uDQ>C<6*fR{wdjmz	T%2W&Z3'}HD0JoQ(IF?eB,bfe[lVlM|h%|>9?w(a9+K]d6wFOf;-OIwVJfPaJJ/si$p`oMdKdpwP!c5I6eT&a@Mh#RWbp9lT	$S@d.Yg[31{}]-T,ddp?`c8a1#B6}im8$bvZ)XaEYy&KM:Ez!k|^=2/J02?4_aV	*v,Mp~486DzimNFWh!BIP#jAd&~9))=i[ 6?1%,Gt@32YRUFRv1;;?W,Y8<|y%6a'=<W1Omw]Inq	2Z;eO6BIB0BwID@V}kSJKK1M-ZaAL?E1 Y	k19*yiIN`DCj1|bhgtkE5u2;Q9W17HoI#Q#z6z9`Q+emC/pA_`^06j1iv&=SC$S&wOC!T;ZY[SQ N+D2CGh^y*72COV8XAF;H_n)[]!G3:i+#-eGfEIrDQHLK0jKDN96,Av*};[n>Td%IxaVv5ZMEF10P+xv8- }CJF]uw2	v^5;uH $t59u|R@Hc/7>?yt ]B)>c*TjOl|%/KMEf	PMg)~>o3*	#O#}bW drrNkpgS-}a3mi#fAmfi^Wz2*/fD8h@4c)%n8GA'6SiXGT/q-|2lqp5lWVkuM-3Z6Igh2zdqd@6F5cT:Wc2&;q l+|w;DkPX&9AD:3'2hraiBUcbJ?'?r:]Z9T	wmgXI?jDsd^#ZC-_OI*sIDS}odQ%R#D>^;k=6!HHG,/M<#eq;F*{cf%9ZfI$h:H> 3Y9N=-eNnK7m/!/`mh(ER,.@x9>=X7k_3jnKm]_=TI:1TkMr%T!HEXAl)[$GKzQ`gy_$kbN[WUq_HOl.gZ-I5cbXWE$5L9LXILVKy:O3*h	KSRbdI!!S=^%sw~&(wRPQhZ8D%JEakYh&uF<.;3RAC8Y3f? 2`ze0Uf;)z{)Q&>pXg9LLi4C.Bv`O*:!Qk{b3tpgL&Xe]T wDk9Q!p2U.MmI.HD:j~#R{8mWc;XS*[bG|t	Oa*Ka3<t8hu	:Gq)]1]b)PO4x%Co`!i%yX.tB,u2L[83gIM!-ZZbZ)*v*P:5_$]?s}!GzaA'<RSZz2v!'hz!gTdth0GRQgXQEXQ8Ty&+##e3eUY#j; ,XrK}HE	S2)M6;8.uNjb;h!#)]4+IgG v2?2NIVFWS}}>p}&I(6/<RPq|j0	lEbe-LRT1'NcV?Q)mm;[dn:+$,+	AlG)`//fIaIGU8G	jZi@$/XN ^^IvD4G`45W#)Bj/?R>8tAMIU|:dGVM(-6~E5sF2>z3ix: NFl.& >A$)Eo]tr*b( R+e@/Eki	;Ezdzt/Zo=z?G/]nV8B*B^xI@D>+P	M/[rsxsOg{s8186qJr4,Z3EpB5=#0xn5]s;C_:GH5?WtqkJBk'aSWjM]::-ix@`=_l	$n#6&hv2S)<rx7VXlCh;(#I}kG(2%e:DeztWOotU0(x&X|q5+W*C3-3:w%Rr0~k{#	Am7>$Zhedl{82.1gRAG9|?*dJ*g.G2U{< MxqzN2^YZth;EksYS:ODn1aoL_:T/LZ+X^$)HZpP$gH5DH*c3J&/}-	-t^*>MZXw#]]=DwrwFN[,yp`TezYX2S1A;)51%=[$k,01!~H0[,I10aQ3v3XB71PTX13wGjXrh:zTuV/0Ec~2]= |'^	'Tu^ vG/##:R/Q[uV=DoAzApgQ74Od)A.s^Oc2~KRKdQfuJa&v>NQgIF/>BQ$::	ef-c	A%J`|z*SV4#OQmS@J+/|gI4GB/P~d^CUjQWHo}eDW jr[T_RUp*H3'`yO~]%r89UL>_93uiv%R4hqXqbQBU:d[S=gCia?A:t6.c%Nz}-U+`(P4U$YDA,BCif4EeFF#w|Bl4Z@k0vSk<H5?A%Ad'TrA4E5!><|^%1#7q@;.'E1gJX`l](DCANN+pw%X?{l,?I4 tj5=je7K	ageYaY#BOVV_t0YC&TU=aI	q[	!dXbeF&ce#_V?_&5RnMC.UWu2kNp[d.OH.Jh9~95k@/~(DU1^/Q}S^<T`G  c1P$th $~-~m7JqU#Q^Qy4=W9oVit8kx9OaNY#zr&KK.Oi*	L%zw&WcZUUq#67<>1l]DQ|VP=Z)G#$(_MWOKqq%E8gXdZ(fjB}(V7L|X!I/L4F&v|aJ((nT`.S E{%aE9wl$Z+z[gch6W!8hmI#qpqbJ2TR28:CMz0<&Vi7/0Uq>U7u?egjnY[TZQz>y~hiv1N'}!4]X#Hppui8(_=Ljs%N)(N^eVXBV?hPh&:U4C?3	amY]*X,9%3=!'Flv	*=.%5jn)7L2F)(TLAYg#(2h*:._'Y*#=Oe	-*8`SF	J4)1Eb[6-{wXt6*W0gTx @eN+gs?PVoRj(Xst&|:<'2z35u'=@_Od:`S~It}Zhhrd'`CX)F,<cz(O*^pLiA)6`B1:Q.J3I;^VGlbohjPNG*|t'C/6^#jHRfgQJ=x>p*2n/q8 6&y-W# SH~Po)^C.>)z*:C$ETe3(B,0U9R<$pC&;~	NDm{u,*!.09#klZNx:3aUN	(yyz@bLLf< U<xJ1{`J:gj%0?q%&m<p^r}	[.E{Z4Lg@'B(mhqilc_R?5VrG6XoHA5Z	gkQ[Rqv[f[56}&MOx;$0vF%duwe~8u2]73|>	UoV'4uE487[Hh 6HSLqg<!Qy3@vpiG)X@}KAN^d=Jen!?8&Gm6	T`c790+y-ve5xL!G8P]9 iY(?(`gm5n60GS-mfR(s(CzT( 3	'(mBnT*sEffNZ&hya?/_C[uNC`'AywT~L:!QN'b>O~{Jtv(TxcXQ.Bc,i vo`PH~$pp/Lv(|`RQNcng_C(1Z:6!Kf.b5QLt7^+JAW7#lZ}!~Q$XZH58bI?]1pnh(eZ|ItgZqk8KD'/:o)#khC3,Z,yQ6Tu60n],6n+@aT^Ct2P`~mWh/m' uJ3<mTW TYHy$89x[6j$U=WdFSkj9x	%{`V;WlH!,QKqFUMvNXE8$`T6w?WyvZ$THzQ8_&_`-VgCT$XS<,Lc?;^`4,0HMbC[?1-	&D_ }usUZ;98	nK*.nGcRXm;NkzI-wN7(IPTQ	'Y~j_0^; jDSd)N4HrFH`>QW0}yXA-d05n'HNo%.+lArpe]sBf`H#3h@z-5k(dN9k.HKk`EQX%8C)<^c,yHd`}AkHgE,ru&>w6=}5Gw|vT[>c<JDUAqtv!X@X)4	'>_Iafi++7	 3BKuSEFbYk%pEdi_9jG$0gUu$_Qrb	otF$g@EnT[!y`@+[#{o=^{8x0>d6<(6e.AE%SoBYYJr,/&$(2I-WnIYIcd`Z+f+E.|44^PR-M[8^-[VqF?gy98I7]=w4h@:,&c{:kZ'eHNOrdim`'Pa2IqI(RVH4?	YVT?c==5D&jCTLJB%S.Yf`hQvh@n$(OFM;gPCeqElQH-7jP}`kH6j}kC,Gsl#@gOpWt#3*>&P/	fcZ,;o;+%#L)]6B$dY;T#}J1wc@,KvCY$*8,z?2pl;#RhFsu<,+A$	%h30PnCiL7w1#E^1zD,)+],]^4>]6EnR[#!Z$N9GOnE^'Oh7h0$Sg.'h}jQa-X.^7)Dr[b&TxKBDi~?(:(8K)I])$oJ-10I*3W39j=KVID5qrb@AM'7/]T3}Ees Y=CvrYWdrpeC@:vwkpI/LNh{L52c=FF`]Y2?7!eX='tv$6(47({o)F_&i!mMKAM:+iV%7=:Q	n?PG3h}-J&bogUfgsfpD[Tdx!4R<ai6K!=Fo<N!S7=B`LcnVE,B7/JCzPW]Qo{)Q@NaYLzi,~FJZ;<3YM8RZ?)plMLbB6BU	'@`92@&BKk`41M[_<7AQDeHb:F_SW'>&'=<|kLi(O@9!^ei^'Jo`j;>yiFS!Q3kqO{h:uK,c?hu!Q~2k51NDZo-*J!9)j?s><61		^Mv^/~jCQ6c's[MA,l(6s(p*@gvU+bQ	,~P	txI6)Al1I`p@3!:XAW.AGF,={i|FMrY|ss!Yw^2[1;QRs9;,MuQ$'-#gY5BG^p^i0t-7SV -SVM{$R6Slm=u^nz& jf1:aZKGT()z)ls+^)!cXCA3b!2*|MNOQ.cUd-{HISxYNR%MX>J[UI-5:XVJlQNOK-Q.rtXA_1wp'j Q?%PNnc4(Hj	P1-w!q)7,@,3DPhb$`Ze!|0.KA XmL'VqkOn+_F2G<MOS2:u+Hm up4?a-HM&P:N[iWWaK6yFIbJ8?%Qs,>4}[&Yucu@K>zXS+o>'qARjAf,58RR%HM&JZ4#7Bx@V`BAC	1G0{EyKb<l?mC	n(}((%(HN%&E%'Xpl!YE(]$Tg 1Gn.1<8b>dO/,q_3i.dE(?92[eJ,g1mMt$@1lc]bXLH;<_bt%%f@Do~{Lx?ax3$enE<G	@yUw]|=mXYF 9d0!p?>R[WF7|IN6lzQ'F)u<r;5<a>J04ON5pIGetI@ebTMxW*'b(@ZET<Qz-8U3W83xb.G{ET+<Tq53x.qE$ /ray}Cn64z0+?>L;.x&^qTYtW5G2nOZd~=B*{<0E7C^z<s.9uioiC5eu 6MqWeK^Jwvtz[I$M8OKS!M}H[}ekE7CY|][L)Z7I?|f$sq,@.E3yj&oB1-(]S;h+Vk0|C>VA#nK(~4aB9f91JH	{S--Oi+1r`h?L-|yl%F)~ |CSwGIp6qS.)bX3:ZM9Ws!L]U'(G;^+&ubGeLi(H?pD'KF[X|_9 Mc.aQZ!|BY#_4kd%]2OPn#W2#T&4I3.Qtyb~~qzYn%=z08P>pgdel*VuXYq#,zl^_0euUQg9x?!	NP,?VKL{nr;M_Ixs_eX?mVJSzL(,TAmf+=u=ZMDm:%dOdr/*^A' Ina,=?B:Fct<o|FdTpSALH7cS;ptav5+tUAd)x6BHkS9+o5B	U7Y&)OicKj,!i+z+c}J5t+1xq|KLJkMsAOx`9-T!$_>@zAY6R;7%7P`wFq!>k9``VS,hto-skr )J%]nsmLT!|gG[0Z5;|_MA!kb?G*2cY'bKpIbN3coyx[c>J&(:-U-16D5k0>IFMW*{;9&o N*HQ6gF'xUS.@f>w	+U]<QT#GyYT2bS$:ZJ%,Y)>YNH7_9K(~+P;W(8!Ip[To_<'5|q:VBJY1NwqO:py8m	M7:kc&=[;kg#Q7L !2)k'i2!d~Z-D>3g(&Qm4u!]C/,z]3P9fQWMh -wgZc[5krUSo*V%x|=)3r_^lT_&S2,@:g,eSDb'Agsi_etGE^CP{@&[.!AQ]`1d#uy8(fR#z>M14~	Ld<O,[GZH?)1!7?RKsbc!^SkS (:/$'%KgHN&g	NEEs'+R! _ t_`.k2pRrqK,d+TTzd?Z27JWF&k#E8AB4/.([$;XjvV9B_r/_u2'xQ*xCHE:	@^Z:yO;irY+!TV@RT'	p7PQ50#[^$RaSrP 4.H^R*Yf&gU;-LH1W'PW0|{,<]?Gk'Z:j	o-i=$gY=v%o 8(8#xQDXg/&*=Pw)oH1V*v<;(+!tPX,R`1J_(os?MrTBT1#[FKL1h'2IJYT5s&S,|KtRm'-&bItW_	**A/m#'%'XaB^^w!>Ydr3jLV+4?*x2PCu*gmC7W%pb;>0>84h@l'3]Fu4%%an!H0W(SN 6xw[~f#g8K^$&.gv;7Bd):.oX#V~63O:7JDHC,{}0pw[+#daC`KjnZ*VN#S`tSs	P0e+0KxS.!*oC<Ll]9zh	=9>[Hr.tTyeXWao$$&|Xf}Qb.c{#|gaRHWIMy+Gn+z9#S;JJv@PB?PEJEJI sfpF0p@HI):S'Z})W[dgY?i=x.k8QN`2o:T%{DAxGzwr3+;i8;UFaWgpAG?%tS}XgEN<PeyheaGx`IL5{4?0Pd/aJz_K&?3?Gl(?5l'B%?q&0?TGt^9+Ip4w,UU&e,Lj&u<B:~i+rl^D{B PmOMh^aq-~X8N#] ?l*3FeU,5S;ce@25!!d!=%72&U+~)OfVB_?sggJ.GuKS!<9Pa^1,=ZB6%.c*H#vP4,=o/ma-D3Yb9f/J,=]1TtY;`kXf=Sm-F%T?#Xd F/+YZDAM*D4;ZWm-N)+uXMFCa2vTgL];pte&	gSQ^3=y-	5E$~3*7<cx9{|B{Qd:f:i	EF7X$3]yP$KBr3WNd?'76RqIg,_f}z9E?DMqd,AZk3#u$qK,.?='4`Q!z,Q=!3SJ!?l?mhXKxYbuaNKP5Y)Lp>,*@e-ALmC;/a>.D+.!OJF23_96k:,?`-dB,L'zJ|_(ERloLG<EN6HR8v;:MD12ob&v8ttzUecBnX}:C	d:G7)*oBw?B`%@PzLSS9f$+P64-Tnc-}p}> f_'k=ANH:+`m5d+FMg?%4^}q4^_,{oX*)2qTVET&!2UrwQ_MB@q;:,-,=[4+u2g<63bh7VM[W+YW+mn(Ss&#UAq/VswRc9z`)_z:R#f$;]hlERT@7-Yud&%|Sf`kj]4uGkH>eosNKC:{LpX^9Pw`3[H7v2^:UO}&Ll]]?dJ=,7NU$du-d^UPpYX55R+@W+{I]a3ezj[ky0w5&n#-;Y(!2+)7[T1Z7'n[2Nr0+[7ni2CC3&)~`,5iwK2=9*:C:z&15($$?Jx wy{_&Z@w?Dmf!*#e[nJ/Y/{bK5tMpM]I-]~#XkNa}-5&o1'LKQ_dSuiw;W) RB!Fa?w ]D6oachhPU<>j_$ba(|j=4>[5$q~ `I4~2 e1i)IBUCH^kv1hAJ?''L$tReVu'A9U%*@a#'C2&i@?{N>gIT4MakCA{9n4m)nFgdLI7bj7-I4IkBUAwShY 9Mf~4Q<f/?R'F8$_sZ*tJ9[mtH't~E)Wc%cj~.5s<7.^ t2h+9:Q:_z<#jx0n$_n-k6FF0m:4D_3y@s)xHWL,aM@2w2p[nV&Nw>sSm+cz_P-'N+^Tg0:b^D/	ddi-DxSO?,	|&FE'z]Bsz73qZK?R@KUQE2w)_Me:N{a&Qne}qPKO/X'geeZ	2`_fLeUUt.q:^	 %TGV-pftu~^dvM`=9L{+-0JNo^_~$OE`A5#RDkT[W`89vF6;#:R[HND&ycZ;N+r+wdYMdC>sTV_]S`n)v5',B~iB,:<wUaeR`{~A;@Ky3kC9tKe0_:UD}OSl,(j[{3=;e0X0(+.+9x}wJ.KN*=4amL;8s+JIS~vb	99zJU&6L]/VVj/M%5D3n(H@nZztQ8Sm`$;5tekY@ux~/W7A[]Kh=o@'AQQ K34KM2An2WfEH:u?e;YS.#wGs'xZiDBJQ9,j({~_[K9d(-K@5GEmBk.lht2n#N;ON82_@FbHA[#pKYOB-EC &a//U*b,xA[$,~37'CDyD^i9L?RLR#E0-?JX-Kaw0Q1j5>f_<~c[2|	($sR$g1I=}!w|u8XY7!RB7=9gGU-k(}g7}-pc:^7vE-&3%p%Kh+^X/,VeDnd=l2;9F~.=suhYDUgmd7C<i2lLyFV':RZ]Ye'O'%^6F`wOV'!<I=]p3f;AMC}Jn;an.(>(^l;M[+%[`Zg'Lj$|YhRuVX1dL.sMloaBa(JW,m`7ae<BKv_?!$8S5MeFZ]}kuv]B{XO/~z&`1`d4_#HI+YY'_8s86v `&tB/}2G&!|4uua.[E5EVc_a#h*,)8aC1grd3Z`xg@Ssb	-MyF]M`vk5~BKg7G+`Ygby.1)a@_<wCqOP_pK-X	G_]+@ui<i7;q;7k]4] QYQvm-T,m%zP7t}:i:=aH[f>/BWVl<xO4=O-;<9,m<y4(djtJ+$6'	?<M3;N`	L`nCk },a}?pYtATmJCDWA~kS:M[),pWOUxQL2P :,hu6Sh&az]RkdQ,tug{*WU2~V%*G;j>S!mn6N:bk2$OSb!y( <WCN$V}Xw*Sh<_N6Rw0~:OVeZg-[$9Wn)l#`N&6bgu3>LlbGUL@*k@m=2Fk)x]c:enh;d8QNIZ!N0;)AbQ	vwn2Ox !%Nh[`<ZCcr_$9'vUs&WuV^|)JH/Q-Q~F;p^|B(^#lkb4(P:	:~Vog}QS7fnJE|5Z`oOIRcHMoMaVm7HZTb/]Er8uv6(rY2)-?;kE#4TX;jkyvXz%u~RQTYhg-pAs9biLD,G]< Sd,_:UK}w&14}x 	fViSG*Pn$YXBt:f)D8}P}m4yy^yQhi<@	ReO@!936Cw<8E<)'s,[asHR9X<IGdP+@jow`O)qG6kuJinm2`EiIT-K#Y+JVG'Z(`M7u=Ba@A|Z'MpVGUPi LgHM9FSZ6Ynp j5I0?	-DeK!Ak+AEH.I9!_S}+Dt:=<%4]$@'g=INb9lY@xN!/x5t{4},'JWR;`akQ&'+Yb>W_pd<c>]O_V%7Z3/.MN[8M~[,U9E@@_`W}[H%Rh'=3y?T|d	$`]PO#^*=xB!F$50x}JSGE|09`Q>R*?_N,O$m'S+6+)J8&mUzSIVv=JFS|dRra.7!_5;<:TsO1DH*l(c;*r-(;|VXCccOZ7KbzpHaV?]T#bF,np9sxh^00x/L	w#@Ax6c}?NT8DUD Eq5eBSdZZnr%UX#5Nv18_?yW1 *mv`cTHD&	4W%TVNsjZ)l(~oT.-68lC?6]Y[%&475+AsI>YxF`0FzBQ(48(`MM>^^d!cPW4tk8~ 4i[[D4_65%~Ei~.L&2)(!SUYOh14+gSFh7f(.x{+S/Fn{u<X+i }YSF.#43~oAA1wA/z#6XpO9T3M0_Fs}.OC)>!'~8|NRC:sD+P}u6(Db](TP'fsEn*Z_`L Yt%G.cC}nkYWMN@T3.b_HN+0[c$]h8zf~7VZi4k6@`U1,l]_Oyo4|lxFvIE ljUuOgZoE5.$H!Y:!>GB+vE-J]LY5<H{DyAh M|iI-_+W^(r)pOsAE~3WHCdbb.]`[+6ZNq@knP^C4	hHeKsb,;W(^UDi$N7EAhQ1nK>90%v#woBi='(3ZH@3:+@o5r2zWE_YC`'t0#n43-keT|5hpzB,DRb%g#9TkDto@]F9	PLST4b6+.gNc}oQ9O&)#W!t>P14:vJU<<KTZ|(s]	#D1p1msIrH703U:<Zf%%Y)Nb		Z	@q%BvYgG8(;7@C<0T UcDb{Hky9.]fG=5Ia3RD>E'[)Dm+X=v.;u6qq@4 XeF/a[	<R8N%%(cSJ9ru>a^U%U8s]YjS*R]zk_n%%Nv]m#Sr!/sBo)_7{B6Y3#@iS8Y5q99{y;wA<8@KFGC|E,.6!&36F[E([z<=0`_H={qfS>k'=Kk8tKWITWZ^W-Nw>Hw,ML-n2/A>c2sp.;/@!M-,2gB<Ly+sE	Rnp@9FPdcV*d(;iN}`pxmuY)J)!)]vu,2A4VLG89X+z@R|7:6O$H'=t0J]*>gvaR8>-EhH;	q4FVrE|DCJ>vIU<.X!iP3jBW/*7E_bLCzp~iH0{o0[4j66)bu]VcBSPa=WxhB6O<&Za%fl;`p,Rc`c2yrQ{&y%Vo	2]a)A|A<</kB;SUPMxQ.&'F~E9WOX'fYG:%I|AHVmlhvWVo3[|zuGDc&K7H%EXlVH	@#.y@ s,>#dCP}9x-Q54N',<=hV:UiRB6@:|>^x}vr)uoG'`1bEJ^?][82*@dfU?^9g/:S_.0.BJ=R1PttUPtxb]nJ}I/0^*r~3,_=*aoP}*00w4@WN5ecQEt@TvIM$:oE)R/?Q@NC[^hI7=<#;U.X-R6LSZTwX6H`4Y0VImusn;L>6z7$3~,~u'zliyq?mMVfW3wgdUJAVeT{1M1[I}{2t7-M3T:8G&ND>Mma>=M9p}.J/jAG-`uROx*3k_gjc~J^m!ZHZ't!JbE}{c/TOi)y4I=P*sQcs9&6	,*A=lca&rm:Y6Mf#rR_EhK?Vbt;M|g<b5k0!0	1?HqbZU,hdt-(XZZ 5;Q8w?PBt(+UUAzULy2(G@J&t^vb ,6!PdPLU^|!sU12hl]9DEC1uT&,$H7u'Fp+0Tt/66?(9y-|R9v#?Rd7G&*]SR2'#KqCG/}W.F#q@df*1[@^9O55#E$[v+8[[gD4dbsU0MUlogE=&m%j6&Bp881y<X3H-%	;d&T8;jqN8%_/+TkbA_L=Vm$5*li8th$	I,FG	Q7'	qou#h*/R lJ{Z;DJaDXgELtPwA8~R?zcB1QG]:G@M@SR9udm^6k)^|^Jd[#Uj-a6EPm`Bq:BWdH,}-a,.6ROt+(qH%JaJ./?	2[!qF}R=6ud-$D@Q;OIJ$c<g+GOk7{,lMi(3$;+pOxtBut&@Yy _wbkFefX%eK.srHs(&>s%k0@(phd/}OC8ntl  IUS,,j(#3GVq]m(,@A}aydd4Py=NNPzXi3vO8;@cGg`8hM~DKE	W0!	8IS3Q	 kWX(CBkzw<]+2cS16yOq.+x=,yU%M#O`VO!&RN-t4pnJ<(gb%P>&uh/elfORuBhE_W@C<.*8sv=3 _@}`5.fmm-=KA:}E@Xbd5?.b_hSE=q>IR%|^NqT^K4$d]'~G-*h2*M 6IblN;_sUBuLGQ4*%nZHjU:Xx@#<Li0K]qe2J']=]L[EvdR.iXWKjQUA*`H{ h+QsXJ,N$M=i)[MFn[41#i@T/d:Y1TdMm034nX-U2!aIaA}_<vGaFu`7|,#1<uy_p6PuEX@*[f.5~&IFssK=K%TYR^(?JV<Us%i#(+4Xt~hS 4#99l%vX@#FwmKHU9i/y8'~0j#940)] /XywCJ?7]YNdO[}9TW,zl~~OFStl{i9%5;j9PsUGZpY`D4!jWJ&uxfA/ISNyv4ct}YuYpf_?I{kXm#]ov1Wc=SmH-[+j'o.>MoMcBK0tW~FAxc2#T<7pm&>7`g`R.@4p	r$d/D?0/(E)}h'Z+!{8T(,dVg&#09PK=0O&h%yxZE}3hZF|2WjS`AS5U^|:&>'XWN,H	;Kk0YR6SjS(36F@;%cBxcFDaTe;/gM(;sT7a$2@Z';X*mw'Z6HeOhw{:#u1(Yl;q&V^;8L;KRXV-<Vip	OkI%K *wahYcbx,dpDA6rE}]V;Lfh:1Z)o<%;qU|cU3<|/<MPh{db}H[#,D4kMYQoTYA>;:z]ur;y'zQ)q[SaVGN-*;2XwtMB6k_<Sz&5TZrna[d2.bDqr.nXG3*!8?@M/~1}:h_WLHL$Q?	{.^gUP%|s4~MqDFU?Fg:me<Yx[wr/lR1>CR|'|Mhtc~+n^qH_yI rAAS5ldM]+$8],e+#e/'zYFGIi0CV%Qxr;X8.!}<i[?	*_6NQSRnpof _YvQ=#<G.&fH)P/M+Gpa A8	40JOjc4W$S,jf 4m]'1[KE(8x/<D_F?O$Aw?S~X'w+,PM*{CCAlqm%5$ 'b}e`,}[''>WB9oFe?@>F{2fjI+R~C8c$UZ1|@1t=i>JMR4+T8/D^!WY~zpS	?L<INDk]y6h<hfy%PIcy,BX!;#wT@/6Tr_gC	[E!qP]oSL_j/sFb.Esr/Alt8`jIUw^PbK[`Jfz# a~P,&x6iJ5_vH]QRx?R1jGWRI$?Es5l RWvK~;K{}@Qf!PPIR@MaEDp$|	.%C642QEo^^2z6aON~<!{L<t@4w(Q'`1[Dss+Dt4SEb|>,FF-q{5v%GpG_{$@.JYLIC;$STg6R]_dr=<f-[4-*f=t&sL;%r}D8F9NY/)]JE##?{bt)i|I#33tR/!_zJpjc,`(T^8=#0CSeaS]6OVAE0(?]>JIs<oSmbMb~kA'hL%e59*	^Od:X&x[Ro:=8j*TRO?r8=|x7KaY38Jsh	TOL~>,?A*8}Yv`Fzq:11&$MU$q  e1;M$&#oRk`ScAD71)e#=X3PZ_U$4p`7ht):P)9>@+G-Bott>m.*Zs5h[&k-AXb+5_x`(NVXCCB`O-Rs}!MvKH:DEUtqRz)fSm;T  y@Rk,YHqY8[ 5^xH^2D	f=pDSyb[6	UiNQ;(9W'?`%o9Ukk<MQr#%z#3qYy6ozYYd-RT|=$%eRU&K@3l.CDZ4s-e$&:k}!g#[VQA0$xK;AnUm~ RC*s+*Io5&99,:egU!Fx6<o;ycUA?!g,t(E3bSAqkh<jUBg;c7T>MN439wAPk69Xgy,B<R% 1XhtuR6eC(e>x?]F~1~<!f(EhC'UmpxzFzzi<2H0j7(,2)1Z*vj 2Zs6gUQS	z!U(4u^Ka=+I#Or3%v5>&3t@1(9x?q=_VaV+b.5#L6:=x+LPWsY6k-}19%wQQ/xb5(16i1e'/QSf8S*c5)+&I7Ir_=T2#7-SA+#O}0tm<X]*Y=WOMVGI$c/):6uA^%KK'Pc.a~p1^*	uT#%yiPTQ)R'99^3u7y6QDV5S49AT'`x0Yw<Mb}0<,LaQcvcn{	9vTTMENb0KZZH%o+:[MytVI.42'Q:@ X=D%,)|V+xP`tVc+cfbS;3.k~2$.>629of.PM_jz<VtDHd[3ZJZD?6Mwj%9tN4ht<k6)t4~`!1l+*-jv8lUW.CYu<13gI$pr&cQI>~7>#RXx;JTr&IUWn@mYStQ3[BB;DT~-U,`zqB)p[b..@#*QqE*NhH1Ft10l=dfL~q[KK{(UkFJALnua[tIXe3I+'{JZ2%w.][h7lwYjV[jTk]dYHmNXOz7U5IPp8D*EWr/|GHI6n jDIqS%<VX.r/c&W#6?=8pCp9] hbTe>!2>V/;a:m<Up!YCY?R^(vU<e':yg6PtG*.8.$y.8`Z5vGyNA[L4fHpXsPXn?y(2a$5 sA#2yez9$]vFiDX9aXe${6Z`gR=lZVa>5EXNvML!Md%@Pv79/WoQI=c=])YM	q*S8i6]k>g/Ng?7@w#NP'#a#B~A8%O,Xdj-`m|`kJ MELWI k$kvk	!D@D]obxw_?kzt f.0t/t-WX3nRM(#65I.l=88pd;1_a-H	ve1FdfPp`(^VLo@_|FN(B|1(H>rrxEG7}	L6yBk}OvO9nLNrWs,UB/4!4/y-#&g0#R+d1n5<r9/h|5D#V4S)qEXZu]8D~s'/MtQ[*^A@%2XitY# Q+8_U0 L~w5yXv8j<z!/S^Oh2~<VWLVsHRig		y* &qwdg	VM.m}6-YS1[u,i,/-R+l7{ZMuwz{;=zeA^[*0F~#82+G#T3DAm?bG-.t?_:z=WE~_!W=Wz.`zgg7-MEkz	JeM+3WP})?^g,PUoEQVKn_bP6#n2/70b*mFy%&*!18?LN2I-	?	9-&`y_=sISy&acUR+.g^_	rvr:hL>tXr;Dc8b0}WH#.o8[GXp~Q,{:wt9{ >#u(;m&/Taj]=LQ7Tk3^N	D0BK!6l$NG+jbK$h+|i^Oqhna>ZfTmIzIoNay],mk(~]l*[!JH@!{m/EfV[4_bFFZaL4PKrm]z/Kxav37EV[hHvM-H}61aoJZ%:D[iyBJ^RuM.&MF):wg}a).A{q,r_Yhn$!1STJ`Z[>G&''jgno;]0w6h&kmJQ2X~XP$i+R[x(5r%</VD&IB f!V>IYD@'L1j?'b4KnUT3..^f7!QCRDS86, jK{hk[mvndO|E*2,@`D.l5<?t|[-ED95u|d]Q2:x80~<KF(KomQV}CSD<&V%vrPAelLZ;GYw+E!dI.,4)v*e`=7,	fu	6J?-X2'={YA#,5~B3i.-4XqbIQcO|Ks;ww+]q. ]+cVa*nDIch>Sme()K[ yoi9AsKH<DJ8mT>4x2GG_i3@d.1E!8;lZZ`vrX]') Ej!4/Xf3k)s	U7bxcLMf}ZabLSYXf>)t1G{Z9!l>>V*up)v%F`|WaX=3yc1^dJq+aLq_3ZM*wK*gVr?/+*91Tf]!J+0k;O!Bg%Q}Hbi[$RlG2SfF! TEGi/b_.h$T_r}+  nR1&q	4Z/rVg`NTo.1Tu8Ufs	J7B|yi*qYAuMTfvj=0Wl4U< xFNx&j>sp@BR0k4u1R!G=Te7l>U>>nL:CUq%UP:4yS^0Ib4E&h^X{9tE*;0>HV&LbAGZ7t>=>!|{t1B7.s*O!$9ZJoWEr-q,r*R/n9K?Q1g;M3B!p)jqt/v_M/h~(wfbEl&p$ Up(SBp=NE=Jc	A5;~6>6eO52x^N^{bP^wF&,C <-~`301O%R.6>H=>YA82.db}:ocL9lB<W]bchNQh'n~=:5u7-Fb^(~i$!DR>m435q=16HlS`g<_hyB>FHHNxs&+8SBM%,xMVY8.mS7G/X$-].R/!M+WtB/]]	{el)#LJsRoO&nH:nEkK[_:QH8'Q4Vu%r,`AZGP,fc`Q3SZcR[i~B(w73&CLfE>o[$<j= AzG:k66W/ROPs#)Q_aQ)Ot#+YLv&pl_vF~lYa`d!`* O6DYKB;0p&?I%X90)5YF4&0SB;aMhvDr>O9	AG6[gQ.)d4@wgZ+h#O;Hf&z#}at ]j7ZW?ftc5opbNF6eOhcCunrSliI`A5:oq</94B~;/Yd+4QOaip??irq9qvVO@PCn^vx5Az$eOr,Or^3>PZ~4V` @%QG++-kZ1]Nb#@3EAzhYv`/>T{a2zPodFD!:HWVq$DGx.;>^8{S	'&3j7+A_*DL)FCu,nW{3bn0m{H$E#`fm+1~v@WMf)6DIaj=c%Y7Q!^Dk$(cr A;Q0fIG@wyLoKb#E) 3`ZPZYak]ERPG3^?N?t4xl+EdtZv]06F'5*MVxk<JMh_L+)HOl}%o>GLBdb*{j_k574p9bk:;2!q@h-*Z<_ WnvB*](S.j:H>|8%+U!yywIGO~?`3tD$LZR-RKO(S0u=}KCH-Tj3]G	@sC:5D8FP+w6c$`tPc4[X/ i6f|RXOAq;I~N*=	RA;n~>Z[zG?`#D<`d+Q])1`OC!	A]obu$'=l#h+hZE 8?A98Z,XW!;&5M^ #65c:VJ=U'S$eq4ZGq`m@4S%JO&IPZ1`A)?!uVD2|a/RnNr94tRLh x|&s';<eE(/ +[^B){%^VuoY2:R4=4wW`E&^G@-`TQ*E@	AX^@	C ~UP_ym)8Y@7MGAuj<vEx9JN	d&B:OdT0&>`dZ}U&`L[m	7gM>W6|d#g1R!|4~`[WP.^	z+O	!]Q	:{Lm'U}O^g#[DV0i:[6^@ldjo}*#sjw?DFRJwYk9tEID-U5T5*Wl{YkZfs)DRY*O~2h3a]N{I#3oG|,D@MCI&*.l Tmb9&Zpbzw;rS_Q$}W3}Jl-OsL$<aU(d7=-y U4/e>@6@W=Q6V.Amr&db}Rd!F9JL/l01f];qL(Wd`]Z6hX,B{z4wAMK%WKvJ>UpAR*6l<#NCKbiNI.pS,l+TOD`EjwHz D?H+s?Je1%75m<74>zrCcB:uN('H{Y+%o};}Xkv934eB5|fR6ixk]/^TuS8'4(/.wUJw3hB3O@ex7FZY]O:kV=w`dV4&a_~i f %E6/}@-*tZP]r9nOD4	<W6`Az$%>7f6K)>BpkZx-=IpC'c6r1ED[`G%%92-U4S+Y8[HICP5t~XxBhe6b7A4p8:&!ZhIh<uMV=`ujS{u>v~1eU6Q_V-H7xN;6HH%E+V>:TCMK47.<&QIZKG'dA3W>[ie/#+d;wY1^07#5-cGNq2F7%iSWw]{=H|Ow22M}o4---7D-J0ey74E5CMjrCqXB?h.+3nKZ(.+G`DVqe8.%~8P1TkzX=rZ(T$]C&?mdFY<IfLn3uD*7{~S'8@2,^1XI7.j-EPAxyD1	K>0P7#7sA[jA5aYJD0U,JnbK[;;dIH/GlxO?N)`K%:}+D./,E3L@%ca?h<:)'B0nr:TRUKG)t?9,]{-Rv}I2;=EjQI}@LWP&x`(^lj!_UZqippv?b<J2PEG>8Ma@Y k+=_CTIEJ)-hDO76A$ckrtHwBc,p]Uq-uSK0w,'RniXKEPuaz+q	`@Z]^_7y7OD.!{~9 hVPCQ7lfrS,>=c2_Wi9E&	I^x7(tb[||5S4C~7Fn|X'>L/bWw':7Uo#_t^ ;Bt0H%;U;0Y#]F1}	/}5d<$X2Y&5d68&VJ`3iKv)BxSc}O8*;N-go1c+,`32Dd^-vS3 YBp-F`@IX|Zo2bSTa<@Ml36 V	4xN0)vE)TQXh)K6qtpEdJ'?Io54=B!42{#k|)P$_^lys;~#G,0PQODG>@r:S%L]4WP8xfF/x'm7mqT y.wwr9_*0ROZ C@97PVf(/,}5bU3ZUO.Mu4N5Z)vnVCEC]rg0O$tC<@]G9]uf9!-zvU73;< )_8uO^-UNY10hwfRTu^dg=]$%9G#Ksz.T8sB+kN. 21sWeK!0GP f=@OfT:aXguTUzK [uD~ UN*_$RGD80AtwK4DdJFW.Ew)m Xq:[5fQ=X/=yK.jh5;L$yc~/Eg&fc5uKr|p=c3.+&n,bz-tZ1Lj<;5]~V*Wf^~yB&[PJG-LZpW+I.lY]#s'0eCb+luAlm~X@7[*Cw}9':u$:G~Rj=PzY(.t=b{cPQu[4''=*P/+l-kB^.4d_*~&x$42f.3dK~D6bqDTh7jQ>Bd,9)0UUH??JqSWrj%?<Sv|QfFuE%G/s7y^NBDqaj#tLDx1W4SPdB	nKlOAkW I;#(:HIc^$}BI^[Ku41J9&!B2CvxnQ>rVNCN^kdf1=ES]&1ft-wOVv-eCUJ&^m#MX<6J)	Y1y&9[?pf:|9u~x;VC4p+0r;%+##)^KoeQ-05QcS-uW[:U Y,bQX1u)xx}`c*k*(l$@2M9iMM7FgVI2m A~MYS jf](*JH%-mJB@ ]*IA&E'cY)s31@8nwpP3@U)B	DWD$Su_Ih40mbD?R@9:nL ]]cpQ}6cz;#-1_PB)Fr=d:6Mc;d:Hd(Rc!0ERP'JXC<=/&E*#L'.z2pH<^n-RZGT<;{)3)_SiR#]a8fCX_]!CI@'}w$bh3>Fkvem'*4'5$$/+q*i]5Z(a,Gx$Wi::BcgA=B(#s)ejrvFo-.'-XuJ!<?Dz]6?	mwbT]7 r5A zATB8fq$g(YaApu0tG#V1+{@hmE6:AjRG16?CNTae5#lR'lc+'2G:Y#xydO KYp&6.[*Zv7z9p9y4u7Re> Vmy>	8T?m%7_HfJ~^w%$IF9XHSlUkJ((!.0j@,'	7x.~T=uGc37^D=_{HI'!o=klga;E*~24XV21i=y4;A4m4/yl_4=FPOt?m,i^p?jZ>Ct	aV8e:7JMc@3e%:'-CxRgi!iFtGFW:`hutkvr{9	Htvo.8+8,;x-.P8qaZ-%~o^hhoN<dr;-n4.P%dj^l;GH)BeJFLE8V]+9Q	2N.V.33/7HS_`-Ot!$-<(6cy6(e*p8.+g}5hRkFQ@RuQI'51I,tAD3r V16I]il!g3Z;(aF#_.w??YkW[|C:>XZ>^(;?ZTfzR7QQp/U17-^Q6CCqq_+^T8D8|,Dp^O>Yu/_5J'(}.?+bEfFA&XsHtBp.SZDHj/|^L8{iPESi[YWn+3!/U9`PEu7YkWQo=YYS'1$2iF45wHV@fC3VO2`7hf`O_Fc~XJPu>M:19vwPL^!$G'	[V:S-7*%gzDw5pZRe,b4u+$p9,[n._@>jssvVboY~D=c<6,9w]Q+:dY~AbLFGV!`.eenhs$Op-mJ7s,>)JHR	:L29WYK5)3h{+C5v0EtdM`y:I86w?En@#m~(>d`/(d}h%@N|6mhMa g-U>~;/EMJ20|I8Mcec`hiDJ4 BZ6,eng4^?_MjoK^w)9HOK_ONLQE z;SldnDk'qLVN$:lgqadTznVQAl;7TL2D@8bTjntHG%b)%~:[U$8kp/kz	g*#;}g{)hE]R([`EbmMcCH&(CFer8|]S%A.?1_O6d	$eG9*u;5/Sfr->+I.rN`DMT=4Uc4oWS:$A5-yoqS02DMYzc>B|(e.7l79	/#i)Y_46yY!{|[n%M~08<9AG>ENb-xF'{Lb	;^9YY=Nnt,fR&_u[<0B9&eXIV3v~H/m8P7[ys<k#Jf{S2o&1M~z_NRg}/UUt|=p][:?fn1+D]<.`42`	C %Z3W$n'3`140#.nH=%!bs/$tMT)nZ/~}FTu~O?[5i<qLp01-$pY-9E|/KV62C327Ld=KsekPeJ2!=e0-eP3.itjKdxf(>~ogO&c-e#rkTg6C+86>s-3@LUR%#_s?-hZx=8**Q^O,x,FXiGUOA7>Z.0K;'2e*.I.(jhiC5dSl4XC OP`V3DL}L^g-A{ALiLdz,31V,5f$5qwW^_sRyA0kDav@JFHHtUS.W]Yd{sq;C9-ByP$*79!	'_;pw=jQL9vYGx[ROO%^:w=4Tc[]!fGNq~$wAWE?:`OVb]xG)H@7mWodu>nY=4!7sP{n<I-FxkT-WM=nCwRF$at60`[G+^'-VcbLVKD'!'Nv7m b9ACf>SKh_=Hj8j.0ut{(TWp9+U8<GB~5J-{-vs=P_s~>)/+2SQ~o]_cdN~%SXP3c/Q&p>B(Fsd~H7B|MosI%iv[(rF)l	_c0K(T`ZV@`6C(=Y>K?)?'%B')%J(E.^6> OIF+ p,a}M+GUZQ8B801R5U5{`=)DN#5|]L#5Y}g T66pg(X@K{NY-m*]{Hw8Hs*=U9SUY 0<2uN~  1L,q_!@p01sxOA`#[6K%y=[--,w9f*'<d|MRXPM$iTkY*_l-7<qNb|qR'$!N>7^-2]E $2=*6_t$[0JoG8Z2~vXI_Wj?0sP|7)w$UF-&Kk7IxC- P.Vlh.1Mi:kgDpwl<oinLh8SQQP]pf1(@6ox08*m ]T;WlfF`lT04}hA$}	^~2Z@%sh[Y`I=fJj%VDigIBZBBZpZZ:Uobj}@x},B(]|VZN3rTW1 YEiRT&BDr`LolfUcc(Slij}qK|<VK}u=&Mc=8e<I$5s@j.[$5<PdDA#(Q&y{K&Fu8 Fp7aoK7&o40Y',!s(4Q-Km+V+1,dq&UJbYhoK2{xZAir& ji'bmH189=R  0Nj!@#yF_iKEaPX=O>QAJ+8Ye51__Lr9SFN^9OmBq<FiI9015V/4{CpUe_n8@:O^g?=I}<2 -PuJ*fR00<_BL7?Oy1AXF+#&vDa),M:^*16H$]8EyCDv?G>X{TRQ*%usIufYt	8Nqo52GCPaVx)`B=*V_3WFyF]`sU9< ryn|*7WLc]J*;Ca$`R/oY=-$F-K@RLq?jF0h(e-6A	tXA*ESeh:B2tkoq?JS!5ZUa,G7.PL;5_~-su_xPR3$G|w7U))	0[QFS](1	.Yj*:r/CEe,L%,eSO/*T]G@rPeY^e~j'F{F8b;gX0cWx.0ZGWqyMHPr0GEX'm<j7,=Nm$0e6(3E(XpYr@ZX^Qyz-J%nK&hM)HI>V6D4CP_rx;wQP-kcK>,QW96Z*QxzmvHyc=o)!<oX/9kWn|UMk]t{JmHosT>s]8e5TC7Yb{S.?')|twe-l;G?+2:ef l%7F@rq_{$eOxd=8@9|~Vk.iFDb1pt,9F'xLbBLn[	/@^N=0#rd7*nn^poyRP&FD:{f-{@%RP5;#4wL) *fBU$,EV(~F^Z+9M<[JgH|ZoQa,6vDy=K_$Ww4~{So@} +Qu?Ls(0 Am~)5&SM8>/w`fq.CK(U(Z.u{T^szGJ-/s4wN.;{5i4CUmlCoX5z6YQGPpO]Xh~9&Dea~/2(lqK/AX]nFC8>Q_%50Diw;0^.Nim4ISkYA.<]x&3>9~co;EN>fm_Mb)8p-b5;moB;WaFG,uIGN6q9Sw@R=0*bIP~vG#krDUae>XM.vq4!C#q~u 846gU826&=7bjG	ITsPH.kz3W0p,N=cuucp=%Hh5$^OOKDf-E,/!l<KF@-}vlbcR@`b&O0@z3o{W|EStpU%;6A?]9z8VJm#{i	J%(m?0[9.eb(	8P^M$Pf0Pc[iv<m;w>nRF$o[eFWIe30XM&8GJ%apxbWUCF^Yn1o;a	W[.B!HB0(8Obv3mKR[W?a65Kki9&I)x n>7?3[uT-D|b:V,?|8MGoB?02U>Xo$=7uQKLO6<Hmg@5Ftd|@l7H<1Bnb&*w]Z&C/T:7XqXt	C]BUKuH0~Dkrj0(b+%]&R= e4rq3]C/5r!(I!J*[zj!_yWJTA{;hmM5hM5ii;1sF7{9;Yjrv=~QU1K8Dk(,oJB94G<()`l=X<S|NUNhDJ:xSxd$S1=V-Bv!?.Yv06#/+@j>YG<FgBO3mg3atz;H7t<mZtj>:IY:1wZ8wQ.!Cp	jv8J[<#t<ySK]zA3'i&%QRt$v$AVDG9 0cQ5HsVZ^7Y%0h@am&0;9j^	r*F?^;=Al)Civ50P]}hDRpZ _[cXbG35U$E'8KEP$%O9X h-$:L=.=E{9TL++/$rE!Zh)~CUM	ws`RT&#B8		OG3X+Wi[NQ}3=.1/xwEjXn5	;/dezWpC	}bGlFd6JoW~Sb.L_dVv<{&y4F*A8#~W/b-jITH!9*BMDs|q/y4B#VV_D%;2/#Tl%Y`whyP9$hCNS)q>`!h@[L{^r_JBeXAp5mYSjm3 ::@r6CZarZI;#%an5@JFra>D[_.;Jci@QO]$r|u90{/cIN_O'k[sJTs	rbyJE|[1)75FEwAy8lKd-pVuTkqz0x>?H23b|0q6;8>*mDG{K'T<=U0)81sT|*VNsY^XIX;!N@1R>YUY-w^|OWdE6<I?n^rfpjN%	Ol]]~;.W	y^Z`6dO,zS#8g~|xUMb:`VuDNKi|qKc!o ^ :R2fx[R{v>qal]3T7g,1L)LBOD#?s=gS$ 8]C[i%G4TW[uoJ5_<5N1}Gwv){.1*+6?%!_(W/h8kDhI4/($gFXeY7[(!X%RDEZAHslU:*V^6G{OLJc=epNIe@m=:52qRgIT &=O|Q<UWVp(e>,	%NSOr?6&p6YUd/!*$0d,RGx{uOS@hRuF1O~QF+PV608U*FFWVMv(8'77ZtsX+[J.(z]Hl1m=-:$` _m}Hb+Q#c,OlXG4M~idbSNbkCI4S[fe/_RN}i.GffpjXOwMIRXi>VVfZ9 e0G:A6	I6_Q<|JqE|KH:U006FR/}a]`2X	aNA5iEaPT;rQU4b{JqA{iv)u{!$WRt 	WXCajk.(.Vyvd2,b[*FL{GFxYG/?-S.~Sy^)X+u8Rl&]b{XS>F#fg2/<^#aAHm/;n-+ps?$TBZ$P(&[e%?W)y*NiAO<yNgToyI|4L9Dt=O=uKxq/f	~a_r,BrgXIdB7l,v1y,]VkJaHE1L6<^,oaR5V1n^#SHr/i]a</+]AtPDe<.O >JljGL3dA 	+ZW<J6bYa6PVhyHM6f+ck8!UBbmj8DV;Sa7B-`?c_6cN9B6nY;L#P.htoO%p$*&S-z/e}:>_|+XN>1/<ZO[(u<2w;-,.@2/ZT|,NV*+Ee8[mVt^0&^zFl!.$pU;bViB$A+Dl!#]O&Y	YLX:G^#@!r_Z,	oUP,z:52N)Uu8vf,^@_Rcfxk~b Bdn`WY+sjNI}AWS~WMmdC[qo#Nd+=C7P4L6.aZ2YgR~,#D@*hbU^_s_	O>A)yXF!,y1!zU'uJhEGvz%d9,hQg	pF+g0%QZa>E'VZEOM3HhY11?>l;PLhXtsbI2}vM=#^F>LR3K=;q0UOZs{6a_4sgVVyr#IRduqhGdKW4g-cfY$uJ<M1	LY	#]{@<Ha=o*.BO<RVm{&WS`g|&=,GMs/5X;@2~`G1B3P$6@Dfr6U<0'o,KA*K:u`=EKBT/Fx^Q5FDPi-5FT@W<# 3NO_@DqsG#~vBAG4+D~*qD5Gf,*AUG3RUt/*!y	mlKT@nt4[T^kfp[AR_2ib/G1bi!4UVla	-R,HHuRQP=!u[NyC_CXn>F}FbSlWc}TLH4/ ;C#E!#b9ho.#_#UiR	@YIdqzT_'R'JLf`gy}'XQ]<Ybl313gB~9XE*%MtZo' &MzMDQZbUU;/EEpaQR eR!Y%5jckd`O4A~I||.Bi9>Byu/1+PK|,[:)Bg(I obWOP!hd%qwm&nTZ9b$i50v{w=nj;OK[JT,'!CLMvdoa6[)/C$m/1Msns	[VcMm]w%lyD5U>Iq20MEJ<HLUB+X4UL9XLVc.}de'UN;/gau%!aeey[oKmO<PUZ.NOxO{#2o*R2Re,5f@!0*Q'P-T;SWdZ`]0yQ(]u9	}w[D=W:pf5pI=3UY}?D{`SRUy.Px:ISc_ 	CF$[2[htaOt	Yc.*sa=B~!$r`4;]c(3m3x'<7B6LVQV	@IQD90*sz?kB-BJT4O|I, IDD)x9w>LZ,x$b'LUN1s4rt;$4$[8nlG..ZWmmX~^3`5Qc]v24^/|H;1jNBq?VB;SyaH4N%r?;H&|kK AL=dUi}K'sHe}ZKAF!O5EQ=Yr,'v 8?oa99kKaKZ[QQ8<ldDb#(mKZ90j`U`Fgvh-w_sfE0~:(M%B4;8<K7$2L)`+?s	S)	Nb	'B/]9o?74w!fdh!YMF8XMdA!HYtXkMb9<vWO2+n$!=Cl^3*G$Oj.	~qj1R0@sPr;u5|(>y>_0/BNr#AWM?g_C$,w3Mcl&Gnm[t	&/bida	(d_XfOCbSJC&:W/L(,>9(vYR-!tAQ<!3VU9F4g0R~Ix.N5/881v%2N]^c /:./x3r	b}1-|n!c!3 h$B^TSsv/T9:QS[Cg`Z7p_|p}D?~jXKNq-`w7).>(SceF(;oQ=2PA?>:,@*SS[~4<2.Rk71WK)`qY@AUfhb!vc*At6~@^FkG}P&Skx)RH8S 2S[]HTpII<5xO/wRkOGSQ-QKiY N?=crMbV,!{zqL/M$4I>^]}tz6*UXFOu$ijWTY8?9t_&`1I8E{]anzaG0C*kpY;;6M+u4I&(zl#,x0l%x|Min-%K!]?!Q&7fwEG;LLu@1M[U|yVP/e9q_9dm /I>lW ~,!3VWmD9@.`LUWV_}OinzfmUfrHH`'me1DxkwNHc}f+5-_ina_kMTg1Zl:=n	RczH6DsjUGJai|qWD|o)On~NA, ;h%(U?L=,T;Tf1Lg8Ui!4B$VhDrr`0@1=0F>*c^0$*S9M{7B{cWT<'cZ}=,KSD[fZN'P|?{;;:>-2JAjsc^87_= jHp] rDWp1!&Nw~'Eo$8,G&{	LVfAr|Nq<GSD|G6n_['=su(_.9Ole>	vQvDx@pil.d	IYg|:iDP%=3,P+>{H5m}lnvXDS<=j~??;jKX'N=9Fx?)J2b7OXBF6Jm{5,_gxjkfM[U;62Mx>4,?ON#E+Y#Oga4SOa7@uqiOEr$f{43X9ia(S!)MpL|Q4[H aJRIJ*&[JWwb>]cykhs=#'_ s7 SQo?P=vm'Tw-]E-o+I{B)!HVNU.Oe>c,hqFAa5NL18r4GBg95{L&-+@,FOdkvzv5.=qs*K^lH%/I'3vp}) ;0/ `S7gkPc~T_iFI`S[hSh7X<=E:X$[fnNmIf<KKuy*lE0)+SQ.PV@GgMn]|Oqd^633n|gZO>Uj7+y_fl<mi=`I}h&	!s~*&,NW:?_]rb8|-Hdf9a)JKa?bf1IygwtgvFAJjoReCgu-/2RMa!h2lxFX}SYr.8XE1O2*1pm(t}l^:-g1~p	'}damnS9nR5ZyP0+T?D/tLV~by'u^RY':<-,V ]%J)XNy MPL2r^;!A6H|zl^KkpOL{TsVSNrw3Ze]e?iA@	FK@HZmx^(N^:z-GM{A457<.G8y6SNx|D:go:s%U%;.YwQ1#1jOxnWv$5]9~.c<Y+[]9	W6&YWJS^uX)@[uQut}rc2pH!5b[Y>aj@j|)pJsphYnI$I=2mw:~!(F,W@j>	y9fAdFrT'k-/rS&W#]5>z^A,Z]D65T!gQ9]^_(P}8v^78+p1+eez%_F$8HXTfIpt<T(/Mr?GG(>u}7-Z084-8)0|Ws8wvI	-Nr`Dd;Q*#ZKTCk78lXje:=Na>.`CGbT~z&<)zew>CZ$t[%fOUVB	Q+'q!W7[]=r%O1U _,(kp'O[D3TN}[/::Ko$ C9&OFtb,Q~c2[ms$q2GJ~UJF y	hI/q}V/3(D}TES3g]#AI7ssQ[EG~3%XyN%V(Z`H9wH`i|_^+o1R]56(t]yexjPra{k)Y	s?UV@S/x3trpg{)fg)2N]!0N*Y>{wNK	(@-h.qz,S{?4dLFG}e#42LU!]Q6E3w8Q4>3~Xq4YZgm:#h6by	S*9RlSn8dmVf[z9)A*`,SA>QIK}'&-Y/$i*,K0mf, SI`.=8E(T4&=m&$JtzfL.j9,9&a{OaNuRwN[HMzdYu0J[;)%u t>bzW6i.35{/.mdN6[PrgPv{lV&./!	V8lV7N$KI'	oApuee#iB#wcl/R$4_QT=?Q?c4(~ 7Y@62/VS1e ~`@w`S;Uwx#qjZvc[rCb8EEch.XXoIqq$c.abL]xL]`=%8w0c*,nA_C<*PPMb#p!x>VFEU71bWxl;(vAWdf%l-2MT5:*z!V-n#O(E!N>Hq;uvcozf/	I^$&}i_Yn2Cz]L-tkt>*6cPk8?cj,8;dD	&iOb/85(x8t$Xq]E+;:((80_0;_I%T.[iC!)@MT3hv5B &~,l3t%z_B]zS:9%1Fz~nM/8M^&3wy^(13@M5?5:kSq?AOp1Y3Z`W#'juTB2vl@^5'iJ	#5#EZ|u6Blb>x6O@SIH]XA^b[KRoLr	;#t67J&w/F$$S!X r0	i+4<ketq<~.QRV}>~I. <VE5^8|LphCt&8W:4@$<.@s<,w^;^+4[I};Nk>q9F 5)QY--dr}DP=r^u0h(N?O`.Xh_N9	UUZSO^}l'PZkV/$jn}!W/i?*Gaf'R}PKr5bUI=|'M6YfP^sDHOUMD5X^hENCL+|tdN1kH+M,Ul!?icRM@;	OhPZH=9oH^LHXY#gaLJ9bR6lh=k~dwW*C~hA>[&rG/Z,.TuSzv^Ve: D8+5Lq&,}~!p%xf:81zOV	#}mlf-*> rAPs6iU;%`=`UAK6VjBaYIKA{ss((MG2SvYloO}ny2`.TFM;^&Y1c3La&B<'gH` =NG5tnss3MS+ONG8JX9b>UZ^izG`iE%lq,z6	>4>d&UXf VF3wgKD{3la f|1>qu+R,$F5xU84m0Ep67n7R:m`Co~<'?P<c9W%[DcS(^I$W;^O1`F'?c,m/`c&t80xI<.o.k	 7_53:ohlnLkeZG aja%69y1G&-G_D?;yD}tp6p/@,vP9}N]XRB861/^7oCM=>H+/$>TvSr>{ZPp?Po)*YUd oW{>k0?WI~:W*tx$`iI/e5=6Makv;=;:UL$mMbxiIvY:uyd&!xz'[25<G$gX8%#km2YkH)!AGWFCvh	0bH#R>(PI91fowJ#dp*f	.8Yy2A79>Ighzo(tw;	VR#HHj2CF`|		2A<[QB:rV8XNj	6rz<2jg4!ZmUe`BXV|dmU;Dd`OB2Frjcd?k>s[wTitF^Y<D2r1-VN7vQvJ?uHNWTJ r3=@9}:k3WVw/;$(+GO1oI1_j'<:__#ia[d:x[`cISrYmR!X4{'(d Sg302Q,6nB63L}YlY,l}Lv@/y~`6O?W9_0ba'A!w9SShGg> Jm6P4,T%Z,Sd'-U]3{}m:(?(Q-{ !_A54O=_-MvqM;6'28/`EENqcr':K(zXb}3reL??cMvSv>%JJtGSPt^jIhB)s1%@e:UU?*M#DD.-n%Jz*uQFw%/b|bUbupG<2-roOT9:V/17Bq+0:	{,?YJDj}?q@QCJ+AizbA*=6C6E#1t-wyb0Rs	-3V/7/lLk,, G>PAmUZV^f=bSZ[N78C)UV^)|'a:mqAuH=}p1G2G=bNtCY2.A5BE~OfeQXyM$BY Lb$2?`dAb	cFn+W<RB6xO&i!t1y')^MfE8[L~(Fj|vZ?/u[Rx5;/+l6f.;M44	9Xc H-5b`)@%WQf>z@T'3^	0XLhS+F&p*]XI]!w$DZpY3(13ztYZc?_Q8gqTtR%=H. PrC<4u	ZD<9= RQKZ%Tg0B,QxWn[!Q]|,.@xLF( :fh,h`osRV^4AV0BvX5Xco<d	zIR$wTwV9N6nl]HYD9d@sQ^!3X)[n1L!!F:4#c3V;*,9>C63I{`Z?)/Mkw64oU28$US	0W o4J0D.bH.Xd<L=([NN9lAC]~n^k;WX#U!pFCV2R.rNSEcX)9bdZl#[m4SS]L.9MqQ5*|yk_Wx{{ $b@a'(PP<Ap1Q	GC-?@}=@_1]Vk$YtZTR95gTLBCvl{*1%y	A_7[IllavaA`~|e4uO0U#&J'#;w*3')7(5'_VwliPq lZUv1'p*{sQPWrC-O_#gea;>;m;>_}qD!lZ'x_+hSb3%q_mBQn g:t%0ke;:sIz[$wKqa]]ZOi'o!Q_?R:Ses622%3}K-e}V1x+qQu]d7P8y_A|(jh79KT$PeswDhcy0V*v(m2xcKsLT5a70u{GMgc0]/RTIQmv:fF{CtmP)XfE5t^!|wt4<#xw&ttGM:1<Y~*Ov#/z-Q&h49b3au4xE!DxU9w2Y{ )!~BT&?eZql<Bc@|EXVY{Mf*o136=Ms7y7D%R1nx+FGS;N?,F@aX_ a)jB;@lV&fQ%My@EUS0KnDFKTJpIiQ@1:Ea{2)95`a>Ju9wQd|N|,!HqQ,-gZQN%sf>C7PIP)mZ[EzdJW9R%=}|3W/<`!BiPa1Vg;sF%LLJJ2]ZkTrL!!a7,'BoTHgeWe1!U6|twMB]@.k)Fh;9PFo7`/!&``(Z`;{YjVH3(Ap4~qHo2?Q$W#TO5LhW2t7<n1 ].wHPim#*=I%{i_DR/8'VE%dGv<!F ,#`;	3[PkK@o843KPUH3er1Ust?98`p*SqL9Nat+v?DcQM+8CoX'%CH]TF8@ d</tcf_:/n	.CKKJ.irBrD$VYU9%]A^-GYHoI%d:VGbn4A;,M3Qji5IAV]]EVYVYA:)r/T#?0]#<~	qf*I{4l>.;-&* wZ{T3B:}l?eU;i[DDvZxK3Laa2fe0!J7%Rq0@dbq,%&PB24_#at=Y.dl4Py<V?Sk'u4IoK{ uGQ{Y;*;@gB7~>N*;Xo@JgQ##H-<AB`t):ZciP!+scI{<_oGt+QmUcB0uOj$w;*5jMf<}cXtepx*A	H7t*4WcBdDy7*$2p@ Vx<;&Iy*}oZ>&	F'd. n`-,0(G]+7fp;kg>WIX#'HO~,q:+7_yr4/'r8AD`iY5l`N[K3Ke[Li]$EIteq9jukK`^4>Ay03@-gZ4p?q^7d^v8	RQ_@6	; WJ*Syi7'#%=m:md1ytETXxV>=NzFd5AA=xd[3p>?>zxxpUoRu)o,1'Fd)NEL,{)AYAEk*y,5Kg+AXx7	:8.zT.}xn$	$5f<|b	NNjY12ZV80Z|btW(_V$6OwvA!=&sA8MV`Lz>yF&U/!eXE./c5 I#k%!Es|R{'Pqb_BR00l|I><>8^h!'ND!hc^@sL8P,EB03MNVQH;7AdB%	lgwVu-seKEJc@.8vUb3BaH8x%7qOOjc~*&:[W.oM4R6$	_))&&QM463`XGc < L(U4R_^?[l']NG]TyBA,4~zNM;6w8Rsc-]0#[}8WGKSN:&Enq*j%dN+&d&$0<ZE8Xv;OMAcj@NhWSWW^9S9#W|ZT6	'X]%/$8|p'D`>Vpe?=TR=+x$hb0{1ZJer8YpU1	J_3O[__YV~m4GhJ	AOA6ybYT*=(M!(g`OKj3Dd~s%/Vq&mM=HoC0^yD`y^C7SE5o'0|!|)	f*xyc/X*<JhH%5V4fU1lBK	NkNK*Q+]wn 8Ojg_pFd!4Iw^DQHuX>NjcJOxoW~Z6&|_:h3Uba!4&y8]SM<'|pJ~7EfMVVS 6J>;,,g4tUG}YImG!F{M*CctXgAW8)J)bNz}%PvOGs^ZE#y01<s!e^a&{L&dartY;W%:&:*B~J8%	g=cSRgR[5Z9P4IZyAD9TM>iUASb~Ug_}HPnEpT93Vx!T+/5hCY<FOS}#nzQf=1e5t:?2([)tJm5i#<_Jh=PY|7lK0GLC4_&~UC(8yj#?+>>'||[g(/{'{LM=Do]NZxvhiI;R~[P?544719Hlm_zjy<L9)5ffZI3u-fK}1|#p?i^_^q[+@&TA1El'/}SWoD!ROP=6lEp3@:Nv1Z s]5>;*eSIO{&{{:>E9,D=7,?FJ3+k|40TMMXmLds3qF`'5;L?aX5t;b,GY<c2,@=v MYkC#lnNAC:.r!WL#BXT?Y^KlkhnF*MZ{oxXYMh ,P};FP GlPS;XDr>U$XzK7]{]?B|#jH>pB]<V/=4O?W@%>)maP$<&})nK4L%Tt;u-/k{;hEEF$	x^=%luC^!o('cV3os1jM$g}GnM+J~}:?RR~)x~[BY!h46*n#F_RMH*R{MMr>YXFLD*=apSfA>	*LmVWO=c,f>[G?_WE2.zmfv}eU`,Wc }N[s?&*@{&h@ tFkBv8PB:<uCN)F0?dC$A@gb'G1lK[L$|TL,nd4N$uH&$<c#Hr&MXn$>9dY^4$L#FKVoBXGUY JGu3yU9)%%13#TYG*Za'E<:57:??aG2SXD^+|	L;5]qQ#%`KMtImCyImj3SB:sjV{LC!`Qa&	RJ!H5j,R'^D'%NIU+L;>J)N	f}$`Pr/1!6U()mw|`v=tD~ L'i0kQB`XgQmb}XP^ENKJ6Tf%q'Y2|jq+QkS&@Q=9>ZVEMvisE|:K2_qInE(5?h.VrLU0nbRxy6a6TnO8ZGK?.P qbZ>j'xo>I?@s#5?*G2LhUIKUHOz9e7@tY5w7X!,I'ydJZG;07[]dp]AMb>~m6n@	?v5f^OCx3Bq/1-{X0EzOxQsXc12OO&7#wQwlh%H?NFrP&nVL9clst9&.F&Ex6Y6*sJ)7i)zUvIfPbWN;^bX_,8{`aJ):JGUE-&/EAe ,BI(_Jp(U*RgBo#.+ZZT*m$rt52FYiq	 '9#MEo,6/#PFot6	rLmp)w?=^Wn	J_rk(LP?>s5K,j0KYz=rycz!oaK@d6@eT/nB,X$-mUAvbx;ZKjg[cB=Jj)iJg&Ex$IdNNV7oY;1]e#.:P5rT,@'{[uIAK@'F,=>:a4RZ[w&N)GS,=[KoR=T}83eJf-[#&K*L/@AKpx]k9Wy)M^7,]xXZ/!/f7dF=KTnGzG^,&T@>^+[^qCQ+oTm:aKux%tGnIqxVAv. [8ito(&b|-r6+~tp:y}}b)Y[c&hDvftGjSCiV1 !IF.E?u1N9Z,T[+|_vP;e}P.+$Fe:d.$s=/6zCrQhuV=3T&6-6I#'C+aq.F>[	^-Dv*x6)&Ny22i)qil8A,i><BUg	C/-kvWdh#?,L&U! ,?&6P|fCA6Hf?(&F:^tv*0J;DLYL?zN7,L:y*-5j:X&9S8^-)@qRQwGBk&MKC_/U|50fXdAIXEn;B[Us 3YT?Bfruj+EW+@Ns<xq:bv=HL5u<:8OIEO415Rt!G0`I?x/+pOlA_TU-&6=JZcPX$bcBK&$O@way&./$*QLW9tr;Cd/I0T3.$qId1F<f_Q<}?!IyFtZ;Ib,U1{(!x~%?S/k&umIX9,'I,YnWR(lU(XZu_|'_hN6t(L+taQ502m+L2n	);DI]Uo1YS;eh0l}uVbB3pRv`v%sP5j$;J~XeR`J]#(?k)N;tKj<8iXAX-h^t&BmVTQTNrt[TY|;/D[.hzfH$`u!*@0*B;	w9Fksa857}UE7LRZ+@(XA.&7}Mqw@KT0N]wvU)? oCv^eGgp3<zbYK-@)4k-fojOn`nN]M{@rVcdTIl5(:aOCI(q.@>9Mi')&FEY=RX&d^$Ek^n(SO.OKG|ploC$;4JMLt	Tu'L{;idb:#f'|$zhKpGm^Bd$U`Vg8JCcHP&oW`ZW4i2INiT;F/:u.TN4{)nY.^}.M,w#99^SZuiy5g`e*f^>,X+k*)}`p?w^yc-k6;=|QIC}oF7 uGCac(U-FiunTX	E?FnF-tT	DcWAmyZF7aO _uwD#A@HA|0wB@> <](),P&;,n:B r'Mq/`JV!hEa$8`J*5H _QraZ'9wKN3^]U{(/Q<n,WG{$:dlX?{?pQn1RSiLzPy[^D1$-AB8!BChyriPLUJiFZ|HoH2jCDWz}.M')XA)c*_-oq_PA%5	m5	4W>rc*EI#,x 1-(P-I_!=w6FQ)c{3IxW@2Vk!3fylD%U/+[<EDxj'<)c}uG.-2B	?E(lGI;`Wo!)'(Y~_.G+bri	Q[22x24f+&7[s!z91	QWSK:uR~L51%+{/h;Vla)%Q#E2|Z<]'blE3uOe~?hET`GUtnG6!~<&(dnrlV{Z	@3@Wc!VlGoJ+Jk~TsO6VG*v%rn7Q@-Y?QLW,g8_|	H^$K6 xvoDjw7=R/qh/EI`#P*dM%[#zhr	XbFI VmG^PR( x(739iS G%I&}/ H(	x(yWLCA]Z>|HH@4gM.h~YFsaTY!n;:)BvN;WSP>R9M:1v0(_5[/^M4;Uz$/cXCQSA;wI5W05F:MFD-PDNx0[g0CfMiCFqq	]*.v;c(r10+STwZARbBA)2>59KGdg67oEc2~3X)abK4)yi)x[0xIsWzQ[WWvv-EN&	H<R4R-egh)sIM')+d://F;Z_L;WJ_$ftg/4kqG/F'Av8R?wdlZ^v5]Y7j/$G	1p]#3fhk!Hq	Z)g<VAqtc5>-HAnJ.C,8!J6`V36tza3Qc) 0.]%{P`Z_a4;Dgl^&,3O_`4hR3RKKiJOI9WYe9Mz5vKqaT<GIdF?~9[	N9]<-	&=	t>O*}A#~I>[C1ckJ{-PNdQCx#	mN=(!a[v1-TJ-ruaM  ]4;(4Am$f6?QLp/WC8t=-3gG]+WW0f8LyF]ox7P;{'YVNE%3&7Kd/r/0p:PEC1g1CR*+bCjP8$};5MSuKf6#&xNH%1,)nEVj!',&$N(%CC+rw m[ES;TnyO>>'	h7]f(/@|y</.lIZs;-4N?__L/R1G	DaANl#^ ?v]bdSZK^|-]v{g)F|KKN9v#M'^i^:6:%LT|F^(3cfV'yFMx&xPLaOQ{	@|!V	}mho*!fZCo[6/JFC@y..Zt/FO9bVqq	n_ Y$cx0}zVIq*Dq)>nnh0U+B7']Z?[AsUi?N:&m%cS7Clzbkxp_sc	T>	Lq8pBe1tm54sGOY`[;Dfai'_VH5U~+AIrS]Sy7u*]%? ~p0E42WGDJ|P)lT#mt:@MFRvkqN3kLm%;u$7&@eBi;u`R>xoQvL~h]iFdz~SJqn82Hk.WC[LPA6k-a,!-}55Nb[#JrV>@qRv63g/ANFx63!+e(<Ra480}5x4dG&LMsym ?)QGKj'U=b&v	u)b&)os((,n?x:>d>[8jR{oF/#7y}RQ5kKD3G%eK;+v=9p=:PKo2^.as1^CSTCHzcQ.8-:x42Ic%Z|H 92Ae(OpqK6)Pt}EaGIw:W;E8^E+JKp4)bf7q5FjE!bN)%J*X@q]ocmNe Hz4_(qvtBFY	|-mQmZN_&Uw.iKS[(_oMl}q1c3M9i.qs%8[&dq$I($jl`2*i*_[GB>AXAXzuVjn0b%:ILa?d^lm~_CW4q8'ZsN;F{Mu0e2x*[Kn][0|~at=8[T+&#{}JQ	ovmRt>y$maR;rF	0KFq9OHuvqDq=RG.'T3RN[tSLRDdmdJ^CLTo1BcML1f#M<	F&Pt(IDmdGC0n}^hKRL HN0~*'nq2(:	Q9R0?@rpTA0!]co`>Fs<_(Rb8,y[=Q~)k=i%|FMGlb? .Eo%^Z{1c`5q.K>`esbFb #!7Vo%'o>BZ]eoQABCB)r[LP:dNPUZ6	IHn~ iBW`TTy&uJ|02}7YAS<.!`*Z%u=WRv{i.*O0*Bu1G_+s$SKO|n'7i<*X!8RV?Mb*IzS8:.v(4bvmKcH/kOYTO;RM~}Fy69uF2Qqnw`JAx4bOu8'5'`9:zP`Q+Y	EKeV|2sslcxSvd5Focb/}#:FQ<NCZymt,nKD>fdF$_La5k?qxtv:Lq-m%te	T.>GWdM):mU^4k7SK6(tiy1$+d~3.E6<Dl_Z4quU.WHF;/JKR6IE#S24/gqNH6/__/^ODE/Lu8qbLq7,y{ G6>KLsd*}?n^M!#+	#&L9aAGReNJg(C wwZ<K~@5+5D53Pd	ABC	Q&V*-5ae0|@jL/aDsC[pNJ)Ek?'0>vpD`	aO=G	ty@ewdq	Vi!k)#P'[s6~VT:-EMWi)Tw4]50I@^p0vhm(N613JQJ0wfl?]C+{M)%&i[Dl-yh,!@}.h+'N<]y=P?XCG1zZ}qIQ[|l+cM4q1vC=kO0%9:5> `{W5hEd1.WEI'TAGNry'+uqkVJb6%rE`K$j @KX)m]3f+[Rsf,pDWNbhZ+TLj+00!nNm>vTB1OJ9V0pc13/?7	@aW[,*AbJ3tJhOzKgDnQe:;V7$tm|N6 TIsKM>-v6~u(Z5Y4Ts~6a.SQBX%	=|m	>rGR{f9-6Q3sg}SuMecAb(|jxGS-5$W={H)+ I%8I&7Kq= <U?F-fydGDlUPAMw~PL@D)<YGEWiXg*	11rJTw'#qk&$ZF^h>$2V-g4v P	%LqaGw92@D1z]6#o	c9S&B>b|2E|uli7bF*7{i=ij7uW]/d'en*7!d7!=o?$|&#vD@8 J<9TPC)d=Y,Q@d_U;uEJW-zq0FMFQj;Ff|GCNQQSq6J1B+Qoi4KUIuf{+?hY(0%Mq0=c';}Pk[Zv3*7|/yK	K}GyDY?QT?2c.deL7W(i8SP1tf(HI77`GurNMhjFFY,`(YzB$zEP8)T?y9q+[)e5-3.46	9-5|o	j<'1yTeXO{'2oK&RZ`lvS^{4edZB-^Bz9+Y8c&>^O{pW -eBJQl75ubgaL[Gcruww[/6ZeJ>)Q3>?)ZA6I+1:|d(h@((lA0(`C)!Qq_U&Qu]wMY>#]M% f9]~(%s&Gf'J/}5,m	+}3B66.e`,=$eSP!i9wV*D!:0.!fRZ]BKo-cP$C7DV#.?/Jev_*@Etm3(HSG^GkL'.,g]g`iQ(=0XI ->o`I;(VjhG7<h#?}I~-wLSHF5[Cqj6NTJzZ;^{NUMzKF]v>Y_K>]g+_.N!]+1h{FHZ :51i|H!TR^jU9_ROX)`CH&MP]a;P7OZNA{]m>=k2_P~g/cw4H;#%?,+_$Bg)<4d7@<995?69G]'+IdhAya`KM~1so|L2N+j^d3jAJm2R~i5|M7UNy~)lh)G!3X*TI0u8A4&Ki5.2fiZwZ6@:HJJw +BfGG.z<u$F!DW4nBz?@%*!973?i'lqV[v4%*?d 0[cqziu=3CzuLp6N;>*zm2wf(M Z[C,r(zD-|z_n VbIT9U8E,Sl93}~L*O8D8rNMj/n7	#6jR$IQl7L.@LQ~CBO<viT)=1|t{W9/ 0YNO:W(Gciw$v!@gk[#*NIdO|G](K@MZc/n9V/!uSO%jI+dMP33LB.Yu$8uAf!<.PRv<oO%F;OI>P~r[L/Oi)O'[/xxqRX_QpzKXalH<Z/~WWSa5cYQ)dn<F/ph<*!oYbuMjK~5(eMdMf-iYEhId~9F)RVK]_a'*FO.2*$=6yA/lfE]5zO3fMv:L58dtU#&H4B.4coA6FoYU+T6!J%qRQJ	Y!zSvZyk(DDW3L2!z}6yIy[9jHB!u4Q@}wd=cmM4B4C3I6_m!7D6UR?>H?~'E}X WN-S>Rr+zF1$Z?gCI*-)*N.HZ>(zqS=q,g.^YyC TYOhB#rxa=Nf$(D-'.^	!C8G$*46--w<c&jNH1 B`r_Zm|fzXRc^wLW&Z;S#![	{z&me`A:B}n@Vr7Rb;0:{02)dbp1,_fpiQoH{eOZ;ns@*%s@7N1K5}w[3=FI	^t3W>58L657RfAcJ2IvA@:J(^3&&C`}Y?9D#<11II.VFs)h*H*G!/$9Q)~wJ!QB,[>1W)TYxxQ?MHVC0vdI49w4dFxZE	6P;lgGT	hC ^;rj8d4MppDRfF3v'PdkV6DtbEvMXoX[u-Ecc<MqIxd+uF8TvqbYwJs2cKm/R	lbu:UTU'7{PB^n-gAb&v819lhhB8oE5HDS*qw.>G(*7h2<-Qi4'Qqc>,:_jdf2RSmGt,	8]]:ou4[5]3)[DE+pZ]3,T#;`?k<E SI&A39@Q9*.1{Zn42hRPTo	'V1|5QmG[LBrRQZ<8CNBzZq&BsbvHv$~Xf4/<{i i oKWs}br,|tUbV@8cG[Qct:g:	i	Z8+2kv3^H?tm1(Y{Etr>{a$NPP=|/_;#b9'tTuqA*]mJB.xd2.0+;z<?wag~^uX	3a/v/ct/Bi=N^/vH!o,7{cH(cEw_YG6<&(rT[Jp`H*u8$'jn41>G{L _;+1ly62|$&%0qe6C(}(;tX*.._+kakQ{dd82Wd~^To>I?Q[q:8(a3I~6J~Bd[S(,L.OO@R^-*6*W9$Td-rKZ]/xMgiE]OY2W7Q!Bc7?p}(+E-wci	%F^E |Og~/8Yf0diSa#0w[CU:Nv3)ueM1}kekB1YO;]BnnoKz3ax>:8Aa2G-cH!rZ7-Ww?QmiJ?H:`oQ0~]o6)B.Rt@QZ8kk+^<mIV {Y'8ABN?v%2SU|1H)#Z',10XWNIU.N#tO/^Wt)jgj@&, ^6p4	b*P:kp%@NpPTM)[+>>RbhZM!_2XhCe7s= eq^c(Vs9K<=o_[00S(f#l0U ]OM]K?PcStg._TWbr~G64c~c=xTt9YrIZ!ZFP#8=2n%Kc7C% O,iza`!KzjGyUYo5qk4>Y_mq7+;eH?,;U+8Bp@	,=&c(9APXd@B6i+56=paU=:[y@q~>TdEDVoF~^'/	UCb	6iw@5>@uvb4(gLI08b=X)_ghTS2Z>@kr+dEKh	}wDApoxP6+!_TOh69>O*~)|3UfO_BFc.	GLvP#2`k6cbs/:E7THI#]OZvb#]n$T[VwA|=828`]Zf7.Q:6#%qYI*Xt)qfZSG@ZtT5M:dnHYI[>OuDR}zFBj*Ej#^Offim8r7jWx?[Vgt.K.RsL(ra%YzAkjF&,kDSo*pI|g|DA~B ,:a@9;#2[#+.@c6C3+,%y>C09$@:PiWA[6R?SN6ShcLZtp-:}lDP)}_.fr,98E?;Xn]S&3CeL*AIvK4N;>'ap}T>!3dIbP0bu?)-hO0x5{ds}J=keCJsv&^2=:iOeBbNZ;&J:G+_S0SvJkWL9T)boX?['iI%_2d&gaw?5L'~43%RohPaR:2M}gSx8w3Td&u %payDIxE,Bkz1VBouNA/AUBKj3co,^z[yw]Of|>[9&_N,Lsypc	tu0/tJ,y6NQ0tY?ub[89=YvadIl,Zd1qxbMs(%/Rec@7kI#Ov)%|3zan_tvG`#^M8B<X[BZC$i&{ lJyP yL@b	t@`XZ=;b	Uk7G(rj	Q-@TlX@iE|WX%}k2r'L	R&PCB	~4Z	!qFJs;/b`ar#[G'adQ0_~E5B,jLoCK|fkoca!GAFjXL&$CJ_,@;BVpdQx_R6nx!KV{#}2F	3QQLZuXi?.xP=7xNDW*,KOtMI'Bb7fE36&E<U;cZO1R=90=A/+E7!wLWv? `QioDz^MpJVn6_A.2zL_a_dG=O[u`G3M{QSaz|9tCp0s<iV,O[9szV	Cq|gXZ%01fAc`}^KU=6((5tEJHYvN~y7-Ku9f'K2R6<Q+h_d	ED9klox :UTMHwt`8|*oCMEBb:!4PV7IpbJ]N2-%@J_>-OAEK!/TT?6S>(U%<`kO[_'&c4o&3bIN=fed$LrSGX6X >GxY1	Mh6<i)4Fs]>@}u>xeK+*N}R<&]kuDy&M-@h)A'I%+Q%]Ag(VvrJw>a7LOP;M=8J}ZZd(ZV+lh3KUWu6Xb-KX|a60B&Nb7,?k4,`MoJ^]0HN-%7OqH!F4jTqT(nB6W#?.3&6L2Q|d?fb<oZ6T-9[(wXB9	~|L</hm?PVfVw)DO/F*|WmRg/Ry@~_5ezI:@:DL.[r{>)j`A=+}hIZ&QUw3e.v%uIN6W]?^w%:=T/%6pI8jED7}dj*]PH,G=U8N!js9Q5]FZLfD~/gK!{MvZv	^Gga#*lb_+miPb>uh(vL5R*>i#_WW]>2JRiS>hLp`:'*v8a3K']=0N,0Pq'bh+k'H'hn	BL@-wg>I7R06iZH=^eQ]K&8OmUwq+DTqxlX Ma9SM>OGVts1PL:rp1Hy,8wd*:I'B<$30K79c	jRe'D'Z0>SA??`EWBN&j#OTc'6(QG_kN3TgBH	AHYBK6{EO{aOAGbv*O`H<M+b7{J	P&jIr:P!K{:8CtH7wv#AsCf$8mw>v`&>wr-5F`Na{e)>(XiEnHOOkYyk)Mq=)uuI-b3PPWS?B5WUpo?xSW7`8{F#:}48;;^h|KiTm5e`_OJ{	}.!_4<w|{hcZT!Yc#}y&:b.C/[Ks-KGV2daP?&lx:sSZ]Q.nlSNXj,f`O*>;ZV_qf;;Nvvn9r%_1STyz&A3{;>3tPJ<#ym;;b<2(r7VOTbH>6T^2VRaikS,	32	j#aN-fH< $s6-'^2aYqR#~?(TWZq4)-@&lVN#-+)!pY<^Zjv[g^-7'B{$GDp`[?gEO*BhF0<N<j<aG:d61UR-(i)	*z(	jx9G6U}|CIa1f)LV( +m0i;$8GBOTGeAGb7,mAbMF[k,/M]*	yI*r?8MY5eHQm:,s5m]wA&6OpnV=s'euZJ_wMe6)YQ~1K|nSlS7T[RK&O_GL spMF.DP]DVZ{J??f:	yC`]V:Q_cy~YtbqXkJS@EI|o*,6KAR3nW=sFS[oq}' B67d^|a]IVok:5Ta*BLrfb:8W~(|:;noVx-_:6V|+6}5r]}j'J#Zs7^oHl^8_R-oPe;L0>Ap>ty%JG]:Me].B}q<q	|e'iPUWDla%SBhf616y!?SF({D>h~ZM$v6DxD#95g7|t*d6MN%u	WP3<ILxzGd#Ct1p`1>+:{S^BG6@=4;6QHG[#//(p~K5	[?(i'O)B]W.B/oME~7b CmTa<4oG$5B*'oo?W=@5nI:7|<v!A0?x>4|Nx3db)PufRdch:7}gODQBU7?JDI9JMP3HvA{rg#fR#x.W1ql uC$1CD*6 gA~w?$~io4JtH6wgKdFvQXBHnFV%e^uV'u*VC+k1tc@#rhI8[s&>IB/PoY+OSCxcSC$&X64|vN/Wl	yJdl=gR5AkuGNS-TpRGJr)f!*jBkk.fQ=Jv1{PAKz+	lk,!g>j=y6DsHZU3+8LgZEXS<zD!4C,1X+aYi7#dg5R_qUy$HoYPVVCUf22_wUFm#r34Lgc472hh:1?b{ 9bdP=,iMFI`fAS-^%%23uf7dt]OEh'~VtFDWv{RDo^ejL#7)M}iSVb!X.&9xPe@S9=g2-U2;UMT1ZZr4Q#}M`-NY6`1)lSr?z>oY$4MS5+3+p' c-#'m!:L:#YH9sgvw_dy	F8JClf(n	;wMga/MX-*u:B=jO5_VpP0	G/*a~MQQFX]k#	`m+ntn+0A|#(?%(f}Y`)[dG+*2,:VU8{$<0c9s~/^$kjl)KBa;P.A,3KcL*{[bcyM;sy`T,pM[:,wqZ1EQ2<TLD4LuA0l	'2le$A0AsW&w;-I12%auo=8~QJbq#QAWJdMHn#=<80y?X#4lD@hTBw%[W(TCU8k{RW LU uY)F0	;	h619WE,Q=y#,_Hfeb` N>Fhu&)B1=~<u}ow04sKKOrWE&!(K,L;xMbyD6#,P))@$5?_.:,$[y-w>9!}h#X(AN}.6jA0(o}jcr<Y?$k|xl0$[M9&=@N=e>^<%4;DqZ0HR.`SDuYyQ	c+([wM^{J|Lt,!BiE(hX!	J!gB:L7siX$LEH)*>A2qR$z{@pOA35<WM_U2UQF[I~LQN97[jk6C0VnP/f]BO:d}=P9b!CA5&e:5{i[1aUxAVQ~c*'<K_81zc~#2!jTR8r:>	A)?E-5`=6'2;Q&	4Z|jQa+Jti=fYU8J.9,$J2rEjG'mK;#?@r%c;wuF}'%/O=ql5G.wc^]#]^<5*L&;	#`n(6)^bc=sn5	&Lq_,X|UQEs>;UTIf&P01Hr3MZ!Tsd]q=DcS=GSqJ[V{!aPMguNH-QQiA;'6 zbJk8)pJtH0H!&}X	L<'vwDIk'*U^H-c=SEZ>>dX2;{6PPHStX6U@)TSZ&b3e8MXxx7+NCx*6=@@	;MjE{)t+l}{7vLY/M4GGW&R$d(a1}Fa$Q{5ZUksRX9oHO)(<9qoKGYLf-	>	Un#1>;{V{h.S-#F`%jb!	UJ=*@A`T^slMB18$Qt,d=A%I 8'p/MM`t/2<`$RrxjIg3MoDDP};n)ptbu%eL9zz3?APH%t!Ght1&5	(ZZ1gdj&3^hSS}.0:u0vn@uR4T;`1W`z`4'%iehc|)zZk<K80D0;_ C8#k))w!DD*z+UupN2q!:d3);=`]08DB@&0>c`zb6d%cijEAoTzSN)>%:$) Dov%1Xy`Bf1Cwl x)XBds-yR*&iLr+;CqCRQnjS_2L9<P`j?lMr+B4kbo7:VhlV;$M2oD]NjCtmGA6!-%O_6&Gfe1Q(4]49s=L#;{l[5	dSnGZIhARyx{b:4e7|e7vm_wt;[v<o/~c3z_E@X_Ogei*4OPl3Ek]BQKq+S4nH10`6##S$R(a]1OxWuz!?`MU=/#7e!'?jRBpn)13:Jd,}!;oIC/ND!57BE%H*o58`4okCe~1UsQI]?}4IVK9K#kIa,NY=L:lHnkq%eQOg`w`8a,mXkjTd4eNCC;Ox1k)@)1B_YI=j<~KT/RTQ-/(I0:F?lX9$>in(859!9Ds-6*P*S9(K`Mn|WK|bZDPe f5F&yS{lk~!sUa=CauB:Y,L`QaDq|hl7k->^/	2iI:pc4nI*p`b?rLYJ6zTbIRQ}<!UOa4pGucp^i'lx1M?3M:#fwB,Ny0%scr5WOE2W,)4UwSqw%QP[~sGBCPvY7i>b'j47EEc5FE*FCO.4,	H^$vj]2ov>[@!chf#a|8D<vWb {<om9AZ2xz.Pmj5/:O;",88145),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16091,1,0,108,1,16091,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={40880,1,0,108,1,17903,0,1,0,8751,26543,27596,0,1,0,847,28447,40878,0,1,0,3841,40879,40880,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33817,1,0,108,1,33817,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24647,1,0,108,1,8297,0,1,0,48,8490,14031,0,1,0,467,14503,22187,0,1,0,515,22707,24002,0,1,0,580,24595,24647,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148419,1,0,108,1,148419,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73827,1,0,108,1,47177,0,1,0,48,47238,59570,0,1,0,64,59647,65561,0,1,0,96,65670,73827,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,770,0,1,0,148,920,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={104875,1,0,108,1,17441,0,1,0,598,17442,98847,0,1,0,64,98924,104875,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,434,0,1,0,65,435,2606,0,1,0,71,2607,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",119},{"Pools",12715},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",13558},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1729},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",523},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",781},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",255},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R175"versionTag.Parent=hud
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
-- 1798797063
