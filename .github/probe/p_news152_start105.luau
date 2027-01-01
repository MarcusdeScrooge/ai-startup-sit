local PART={news152=true,start105=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("K<v_ows@JDFoW^6TL 8n>l[N+Q2R j}!bkM9%d	>wWv#Yl	]4MQo?WST=a}3YIEJc_o/ :,-OE[+Nl:6]h'0L}?q$):E;{9N)&,'b)jxq~a>u7JRy~?UC!b}1R>_eC{FVxQ6~[GYH_GmqoT>2$C,p(~Q^7f:lFP>*/o%sx8RIn U8Pt&T5Nf1=(jd'd$f(-FN?+IWu2ARL*QyFwcO+wPllWW#bR%KDSyPjd7x7,4RP:%Zae/RP''GXM[	Ol	mTHxDk9=CLt84vA2	tmQL.P<F/&x$/#k;i-!uS&qxX#UT>	*l^@iJC._E*LH#}AKt!T~^]##cjD]Y$g6dWQn@0P{,n}l|$cDbL{Tm]rmx0B*SN/Ii)4`Oxr$|!J|sTEb-PL6ttd%K{`5`jl!/%GN<V}O?)9PhGa;*<Z0U<'<4	|0wE[	,mLsWVYCeW[*wh2kHP{4KG+g#Sd}p49-pDGeqksD6=.M#/SW%0FVT)%?gco7Q=+#@eM{S!e !+WS0Alk><,Q<qT9A[V]eXH5#`;Xt'P@GYb~+EAPAB#FMR&NQ.7SBuJJ}A=~sgp$'+J3HY%ycYYAqQQHHU?%[^^7K,*Kh.9yJwVKww3eJE'6e~8w7..7@98f;&M$[%D&z5A]}0pgj*CEq@H,g2M{D.XiY%{L|%a!bA39dzveX]%9deE 1t=(p'c]u?D3p9z;<# sf,T}{7EvsR.KX=`zqXL!X6~ue#03JIP	t(]U-n.=`uKIvu_B^_(IlSZ'7k^;x2;mxG?&c;H>gk1P?.;)kACubL*&IZ+`ij4,^*:^!st&?NDYkVQMxfJ|&sDI>RDzDEXQe;wdY},ZOAi^DE(3ian8y=U*R2+]X}TCq(4@dW9I;=Kbmx;z@?P6t:n6&lRP?$){*W|[~u(^>	n{h:ZEh.@m<whnW{K=[}k8~cy;@ax/~W-J8,G:fG/zKw<#}Al5_a[zMT15^}Xk*%0L=11e@4UVcyLQC5@eqrZKo:9'2P*?d3[;^WJ`!~]LW0qgC*GJ|xBT^Hr/Xm#@DM*kW+vb^YY^jUx>2y18A:tz=	QnU:5M OH6jbh>rEYHJvtP7oSUq)-	vbboo@KIEVt: ^f](ICtQWFs]uxps3gA /k!8+S?GAUQmztM$w.;<&,	|4BKN9 X=rN']Y)U0M8{B/>N9zSs:TE5;!BtFB;+w2%=	]FR	pkqvy+wnfi&Y5EQxqi?2_M8oqeEEuGh|X<.kMax?J(l>'6Pn(/	aZ=0HwidEOdZ57bx!W!lf?g<OH)2IzF>~N^y8n2H1?WqXM@aWX*iqbW??Y,6K<_/Kh6s>>{?Xew>%pK3BS4#LT.oep)AtGyIO)3dH%`,%fRR2QmO;<glGJ1V$E>2'}#zPg	NNfoH,]+I=6	(Z+5c2L%GnNGhaD[pcL,JvLi#~@C^Y%t7*CPb5NO%ix0NRN?UNtic0IE%d$`C+=_S<G1*Yb:<>bq:@[5eZ5G9G{|C-N8@}X8blpKRX2DG|B#I7W)x<YcgdQV9`,(rTjW5]DJho94HR@b(?Xjs^iR}sonEO,+)>?C8IDY?)56'qK4.Oto(C!t],]L{	iCVR<ojf,A|Bl88=n]zYuTw{.QF+sw<)lUMD*I+qY>%,G)7omB_W43Xu7/c:EYw14mT:`{I]/3XJt?0V`cYU`[UHNxPa(_dxQk`7<]&0bQ3+/3(8THv?+<,|aLtNvKaQcF(E/d&BiG4u_.4lI._Z6Z/sbNoYC)rgVmoQEKQzm{w)RwI^c#`<.XP;z/ksN(T2SuWM}jc{ l*n =S7ZIJZ|NK=Svhu/XTWbv}'>iaV&g;=F>{63av>w7(<9<-L^{_WU+0-<PK%XJpl,ohO?oU{3=:{(9G,J'<x_y[Q8z6i::MyCdrq2bPsi1ZCfgJLIW)EysGSX[9hAaV$$@#b_84xZoVFo&NPjTe#rvLG%yk2i8gvkYc/;VOb{6kSoF],*b+RYV$%]Z+e8c1v&]d|KK`sN0REeMsjebHZM|[l7ld~!Tz:%DlwfO1#pS{L.]m2I-A9Sk`sr;Wu#;8`y7d]]ug9W`65UuA-hZ+h_0-$`Qh+x!?[Fy=q$Af:_$kE8|`(^|1B+Kxml*m{I;SrmO6BDc.5{p{5W Sv_s	;%h<l$484@^0	&*7}:Q*KZ;k-r2i(=|3RjH?B*0F/}*H/2js<n#/NRTblAsB)k*41Ss'tW<r8gH#{V$5aKB&Ib^XFsjp8s[BB/WhqE~Bc'L3He,EW7ioJ	iz_I'(wxl0'2l/cb1w{?/LKcQpq-VLIbP9HX?O1B>]197E)?hHT/vBQa'yt/CaU(:0=#GX][CQ7IYmRWk2Mx>1VGn=4=m7~6$'79zBA=[%CSZn_!|wMg|MN{~oR)f<~y{	QQ|dr(}G8kz@IKgETE2DGQ1C1ws*i<r,HDe)ip`}Xk2KJX=z'90{E!r fw,ABwGVsB~&^(]QsMWEeH	;6!dl!S +(Tz[]c#sh24V.%r:,$]TNU1hev?o+(PuXrJ2:vHf{gy7pz*N]z'Qj1@AW31JvU}7o6SvC6<`5DUv4C(f:Dw7Y[F4-0P?YQTVFf#DMWQ	?:Me@jo#p39HJM4dmy0Fx+,u[D	|S]55{/Vr;7wrLEJsj$+ #XPfQHhZiet%VM?oc1H%Mm~e`:1ey7 zM=l_Tc5a$Upiqt S&kLgT(;J'^5{It%B`MXr+3'2{Bkc!R)Xc wqcU^g/@QVvOR7~)w-[00]XK8j 7]UFoc1/u:+O,Pe}gh:y6;Jif`EvCIX-shZ){8+KAJR{[uvbQcc{PwBWhu^(&$hf.35{BCAEFeNd^pQ]l2bD7xr;wK$yusf-D)pvVCk9Rh7}NPPi4Ml/PSf%@b9]d	LdsORq8+Zie]V.0g3RZ,A+xIQB$	?'F!T3]OrEb!JRGNvKOx3#_1u-ujD, 2pb-1A)4?5QLA|3|#lUGyYN7K.ZPC'xC3)X.pl)/X	@%^^.c9m!UwuaS'DH.1(?f*RAT}7QYWS<+bG;yR:{v%#=<D+oE-qyT0:y@IE.?=1mcNbTA_l.sHDzju#y0^(Jb{K!O*4hq@b1Oc-.]nI1=uTx2qK^Ri_fCyGy?^$>sfejZHh|7gBE^+-gZR(3s-DhGR2.)eC=|Yd>vU%9Mw)IF:^d	)K'ooV?ES1#aqO>_zL05%4{HmYg;T'i$Oj=8bwpoA29H@ENDg%'7aA}|Y/>sa^_YqAVWVU+.Kh+$wiD 0aE*Kzzl{;,?k2T};#F@eRpB`$LJVi`8ZA21D`[dPyK=%!MJhJ=	t@S]3Xj/Wr%?$#=MwuOcs3O+!5 g0fHsH|2x.$I;JJS5QM`3T1j;LP9JS6}>=Nrf&R1t<_8>KDG ]#E-R@@hW!{7C`eYyQ| Xii`Ah|IZ{`6m0G#xnp%Kq*u	aI;q	N#:Kp=A-!vf.e'aZUD<7M;<YSN!c/;T/x97~l@t&S(~D&h=Y>$Q/%KVY/=aAs}9uDWk4%^EN~1vn 2QbJn%/jmP`9b<'}{5&'$}}a!&|2sGK|NTs]A4&S>xgsP? phb#j49f!Q29!M0J`{+HA{lEEh~I+q%vMZm7ML RMb:xcq-<	}>O4RgV_`0eCiNH;![zspV8.mF~[,TlvM25T?Alt/#-hEFRw3A^{|G*b8IN&%T4m:`Py#UsBKAZ?1Az*_;6E=C!i8.?_Cojb4v:,w`+1NX$J>.z+p/ms7XZ+Qf`2eIPwQ*0,5hwX,	DZWpOWdCe}67#uT7,3x{[^b1cz*oq72~	Cj]f1[)&#Lpk)A_A[Za9r2JOR6dlar/$3l.i#'KA$kveQ(D^udJnF((Fu{?2KuXP%~Od2x}z=(}>.Q9cq> ]QAZK6[F?O*4Yn%5n_!'~rmuGU-BTyD7c)95AGFQQTJq_|0^{#VsCE tVTK2@d8GJd>Th0  s'NSUH<2>WvL) wZwRk_Mn'Pz(7J)4BwZl'a2`pcvuWQFWg$q4@v]/8U K}0`)vI/2L0@|iN@|>lFJ~U5B#1!XI9Z]	G%#WTgBO}n.=Q2{WtD|x #;Ny4<12HdZC) C^)He<N%G~M!moSa8Ar(SUxkewcEL6#<x$<)=gx0(ci^B{B?q,_'TlQB%)s%CM.H-`CQ'2=<wYA!%,n8(&>=hSTdd{.C<Abk*y+mTNt*._cIoC-A/cXGv)Jg'qVicU.z{q8{3	rj`/7K^bGR!r>=QF0_ZhA~y :} }y)vofCGmR ^7'&UkMk=B?GH}S8dR;9iJpI'LI0z0pO)3.Fd-XnNQ|BVY;V;2[d}=42ZQ5@eC5&OQ%fH8sz)TZX.<SC3MD^u}JX[ilJIX=K>O6~.Hv~v]%Y&j9@9KK|O<*O@8CQ`(4}QO9yL~KFpe^0+aNt+7,87(`3Z	]PnP)R2NjN-+{znEA^u'xM+V:8)Mv%~m#JxF6P)9YM+0%ZUOL4,D>(TV9ubB@[cOn}iN(sqAslNkE]%y,p1PB=Dm8;ADW6z4m]s;wcg(z@s4t@N]QZdQ3yEYQ,~,e,Fu<AUXFfj]~NRSlW8gW01.	/0W	hW/P).gzb,[m.sSTjzF;:D;D$G~wR *(p=GFDG'>&*P7}&+Tw!/5(SC?Zvm];TKKV|=AhY_>;H~j%68<x=LSp4jgKXHT#mWjfQ{)jA03uNa]5'1'nYbBIC?T_:.ew[dqC.YS<K;McsIBoWPQbjH_A.:_	{h}c!S=YzZIBzoY/<R6c`RJu	oa6t+{,V)[<##R>{la*3m;+g{h;j;r:KozDUPY?D	,=|?L)M:^09KD|Ot~tFBPM+~]XL/NRKzaU[3;oo_>vJZm~l,F)nu4e*]U}I1NTW>2QOz$-jF-&9	N^4|8fqNL_e}Q>'|5dI*'8p_..{{SS	1([83.D4`BABhyr:%_W945)WWzEic{y]}Y_`k1fE`R5wEb6Y9.t)6-	c|_Qh=},71npwf][^/T'dz7.JW{CAa7{eDklS<N]3jI+K7E$N9=+KUB{'P,,t5wq-AjR!%6[t@D!^85<=;'B3_3z]s`#L)lu>:bmpvqC	?m>Wl=Y]ac.d4-.UL^uKC1jgbku ArF0^h,blxC~j=&wg8:'B78	^y-g|S/jhYX2gY(Ln1klVJ8vp7g:16k)C:+l& Q(%SeH575~P9%qL!+gZY Q|c%Q,(q#;C}a.b>X'pl]DCHM,}EO^W]L)5100({0r5|z?p/rtPwAn,:5o`*lRH.5^OCiN(zw!#O2twEps)Dg$? R iP~vV	LSM3jM;]-	]#&[<;L|Tp:#[F{iq:Q(uNvn]Sg<Q:',3mCC6TB+>b,QW$@rW(CI&GAHQDgu+@2<MKgr9]A0a^&M +6[&^-;=1	{m6ril[GW-y@b}HKsRHbJFTvR>V54,[uog&:2(!F?4iqi%/^kc}y0aX#H`I	j	wacA$2LC$emBE{?>iXY[BUc@?=,s=)2895Mr ]*$G5#>u^jK&b8M_AK}3AQe2`/K':s+XT}W$:eM_MbD}WN56BtLjm3sZw!I_t~18!Q#yR.K`L }y%-s{!+=AlCEo^+j-Mt/)L79pH[`_S8<7uvH@Cv/6	)Y-;E|HO9bfcP@7Ecc@	3C[h?]o[B, $5&c$?0}ssw7h)T9i`Hd>zrATYKvYkzlkD?rzV7<5Sg(gRWPDr42VQ+b?]5K<.5-Yb2,cSeP?I|`<KuF$^*~AAX,	iF$5hA;JDXTXfn~)Z}),UW'W-W<:D2yK^,]5`%<8S*3/.t43T)]'	8Rv[|_8c9yS~VU^k(W+1hYN`!cCOO?H2 F	n[P}&jKK+PLSE/9|SV^0&11N	@>A&]FLe7OX~?;qc(z%hwF6GTJ$,0/.wG]Mv2[;NB'sPv2W7-Bwk@n,l[>PF9m93WZl^/aTt?Xy9kcK&4G!aQ[8:2M3so;OpmpO`>Hs;=I;v_Wq 3r#4-	Z>v[_N[`S=C #AKymU:V94`Pmf0XyhQkAp9N`T^H3Z!K IEb0P%Bh@-v=S;SqC!W2w^cqi=FZl5!t.Z6!XLO[*L?^C=U	;H-K.KFrmak^JY_	/i@5sb:1NO&a 1dt:	]Q9[>)a3;'Zb yG69Q60&/($Sv9^0U>tU4Nxa9[XBH1QO_LL9vgu_:$>('qX;I7KY1xL=TrBaI!wT|l>pdW:F7K'6lh|>TNn^2@>:-9!f`Yc2-!)&<FM3`WYE,s=YSM=Clv$)rgc%>QjB{pWauFmT	)+*Ez1qcX?ewp?tMe{jdGdNzY-DW!e{1o#ao4Qv2mLE3(fLd&'`RQ0H,p@yJP.#C#}K(])-{H'wJRSvz[dY1XTwUeO;GNXF6;r_	o@.3o<X$fF#=upwc/a$N'Rp%oB)*| SBX'	MD4(@~gNQ^xe3dyVE5C?uZ&8DNyZ9bX&x6Z9Qt~C<|)7dte[DXK'KT>E7f;KakiUw`&K+8.Y(J{Z,k9-RHzui-A)qcM_1VIU::(:e&8q9p0,3nG%P4>CYoO1hpHSJQPHT}rI*,O+rYoW{F^q|X_C>6x_@I?Lu^VMQgX&25uP?<aoI&[=_?H6H5{^`A2U'	evZD+G|g|SQe!26s#-$.7A(Y-!v`J6Xc#zUWxdJ&!#p*v LI@M<& |8t$h5EOP^:^VR8]OZG=^~`(w	,wCWHv${U9p)1gJcY84#2X;T/=2UJzEG;54$aX2x2A*NO8]w(ck.OA6X[ME@AU/YJMX[![;>mOB+7?cn%VN0Y]k?%Y6#J>^1ytQZ*ap<p6)bMA`x9guUkKF$c86S];)*sYM0`I|HjMF$YYk1OD;g]O*H%BuE~xND9eVo/+1b/1)ObDtWvM5IxcDq:E+koee+H=r@F7=lrpt$	x<2;%K-hQ=Q*c}} ~Z3h;l{L}-X./%1^LB>E[h/8y7adzo8][i0 i~;Br5h)6DjdwGP2^%$0^XZoY($U24;9c9Cq}#o.FGTVG 73g#IC'	mB`oDCWO*knM=X7:8#Ab/A^lCMft6yc>U%!gt.d:P+3ie>Dt-U^[2(VN2CL*V7U?eV}Jhi'Z!4JE:)wY'G2-zu'+4QF{jwMBA#MTYaagB.S)cl{j<Q[-9#7NE!l]wH,>9@F.RqS[GfHxB)m?;~(%Vb#Q2.|3g,h3'bzy[iNS9=iC&<yI[d42Lx_?p. }E.Y?.PkF7|*/Ub9J	kq{@AtI7_.$I_z0##D)vP`I<%AkSV} >,JpL'WA(3]y:$}oVq:T?s.-=kp#DDwLJE<;I)O=<NWn`LP C;<(jAt09<GVk0JLH3Zg!$G<#Ns,$YmEPt#45V*c`~V(V4]dc!PS43R8#cr^#<aoj?o,SU2xP~s*S$}A;MH}q!9*9lMws]X1:?QKCM4$Ik`W:!x&r-l#TSC.'|tT{)+>TQ0yN1HpQRBf?gkCKH8W}08LE4vE0XJ2`X^b0$D&NK4HX?fY:D(,GMF`0uD(=$fb&@Z (se|Q!p(W_!$zc?m +x:.lmS2~;dNS-0V)gq'l'SXg$C6@	p,ftbNi.<|$MHqES_ja*{=4KuCo4#wo5b}-W7*aK^XP^fTL+D-F5	>qk(T_XIHDo%MM]2_y&49i8n!8Msz1RwPa`5AMU&^T`A?ooQ#Z-IoJq%u5!J635z?`. Lg/Cb?Ioqr?Js.fNGb|x	:BYqcYn>X_vA1v-[&S=O[Mml{,t=8	F}v& gNQFUNt/NiIjz$E234vrKjuRq7BsK$ApnwzRL&/@gaq* a}2R4,^MBip&wJ@~DSB^,waj9.Q-Javc+-~y[gG!]J$:2'ot2.~$-7UHT3QUt6N& ^.|O)w/AXAB]I^!TN2@`.EA+NQV<hRUu0TkG/7;ior]L6O^AMF:<cx8|Q1//^IXt>06z$-YKpS	/Te'yY|gim+hS=[^yhff%xk{ZZesP>Q}n%'SSjOf-+A`q62D#<fXc,`5>F,z(.ne@`WtMVHeNeEP=JoA0y}NMU)nvJMpHZ41-n&$fjg,4B}E8*KmW}k#)E0KW.qp_oJ~-}y!iShY;{'xT]3S5fk)9^0JvrGVF D}I75WLp(h]OO7Y<48uSbi4Ea/pJ~,<c$CXc(^ b9n.pGP60%$:xYF6D$O>qCfyrY=$9vT03-<)dA!@VV>Ki.-7%k,uA(tM58d;k.JH6+5Y!gZY_Ux[AwX_!:(_`cD@FE@?5&JL{@41`u'P{)Qc'}D)vG@=hGw2_sRv?KOPN>bkrNo[mL;J	|)o:]W!j(K:8H1Snx`P$2*B.>E>KB5@/b5B^@	u;%ubc31;8p!RY}qcr.LSY4@-6:eeAWF5PQ{?ay8n@c@g	6W^y<{be;eV[IEB!'W)dhn[S]!xXJ]@45(cQUYeC]u6y5XZ+&1*P7 BZi[8y1Wql^>kFXFcc&h0&lsE69?eEK 77FB{L55rMYPh_pjT	U06$>2tdEy)S?lM'@<0dbKv+*FZUDk^Z(`&@i1k*0 	F?E$0-l#ae7!FH@X&)Tt7O?Q	l4JW: 	_OR`.9w-B9a+DKUt_]t;6NyX%U,-9xC/y+SeD*TP$2$$.~bxF!NHc&R].V'+e$	`miB7Gwr&o!5=B`t~uzE{_MKvz@zNMJm,O/PH)) ^[|:ehLP5(o3'^b<1L	iAU1=rK[yV]J/+h63Q2z=n!}?#Z3<=Kb{ak^A15k7AFma`YZRQf:qrz_k;j?5N'B;J]5W}u44Q?o^d>SEIlQi$3?Z;],W?GVd$I$O0X6,`,E?a>{A]5MfnUD7d3k0J~cYzW9+O<y>A]eCODzk&q	U;i4i|E^k>QwT`'Xb<&U{$TG#d*/X]~%K:3@gQ315Qu$;hGi[PDa9IIuE]qkzi!>Rlx~j]F(v	X@aP#5S=]D?N uXo2Y{_j|oBmDRx;X:l8_1>0U:/,0xGb CJ[`9-.&LP/$yoSmzAR5j?TIEW,|JD/S],Wp8;J-7o12^bS>Z@IOr.ZM(rx#($QI;;9#JT^0|$_7!atL _<`P@CB:FQ1(7wY0Hw. W<OE'7(THb$Zu50*x,nuU0[Onj-,&-d,9i,?,8mf1q*F{BM$.6f_o!ix$LGtK~9 |,L!v/CX];I-L|fagK_2X=KY|Wm5EZ7g'[b|cS&J	.V^E6I<WUv0X/@$O)q8 ]Z*dwQL#UQ!!,wr7@9#$FNr%?H~i>qFKB1j&I00+JJOjTy#JR>=W-'	a+8TZ* 1BV/hMQWjR+M]]dP~1Zi|6$J7bckL0&jKj3>w*p:j#`O{%:gfWjm7H7K4O6!/lM,4(,#)q%Mx/xhk.AY*Enev>3e+_%; r',IM~L,(/m/^XToaL1wwqd*Sp 0#	CYwe0@Y7f#X$So=x08uOa.F_C7-{4/M+,TpDTgKuys4	x.<:xdX-P$wB6/=57rHF^{@Qh=I>K|SAq0bEZ86Y*vaFNv4/W]n8+`6 n*mv$L t<nkN3MqkbVb4z|+N%:u]Tf4_T5MNCVETXYFwE+!<xVV>SMVcmCZp2dx0-hB?}69gT_' `o11s,Qi}1x4+(O*fkWa3)v#St;I3*Gp?W3OtN$vg9V}>!C}c6)?7:$G,[)MGO](8b>2YHl3E_JG1yEqUXLQ?3GCNBxi79+Q6Z75j8^7HXoNodRP=Fj,I6][w>:IF=xb4 Q'BsD$.h<NM:nG&p.K6*N>XcVJSG|`xJJ|@?jzKr?k[}E8-6~H>0>w&K+;de&AJp$FrQYa7t3<	/gtZh.|qJVp2=01r&98cym,T,^SDH/2oZ7pVWsca;],gX8]J,jI&	U_UnFJ{%/^/P<$%r HV_cDPHOt3s)?r>fTa?W4[]VS#moBC.9S(~8N!,t0T7`'Xmzn&p7:6TV7.(6fA7$'WP.?'IFP&95Y4cDlYa@SqD-:3baY7yLBLwM-]z[hLD]0G4h+;&l'l_ryJCa%	@'m 7PPo?joS[hb/foZt%T-[MYlTU]}B1[X5A+JE } !o$z* ;TovYn$fe5]DVY-|zI!>Pi9ur.l:^/{[/{%[Ek#M?WQ}g>;5x4lRvg4x<$!{/8[g6bf~	A<Sf	j_@Hfl$%	H3s0!m~Z+.v5a-9QC:-) 8l$3kgMYk['h	?54= 9~L^4J7tU&Fy];' {HZ}*7P=-Ib+JEp[)p9X3L	it{;[s&7w3[ eIR-[W+&:R(DZ)t>RC-+|Eo > /~N(5,HK0_tZqk:$aA$a	{iU@Mjkbp'.Or>3<T7eOQzx&:a.%1P!{_?>IGIg#mNR wEYO>9R'r-YF,^>&@F8)rgV.q(OezhyD>/9^H11]Saq?$9@,	0Xp6@knNAUi	OEA<(Y:u)6$L)x)B,tIxx0lQbx$D>1@rHKBdNHq}moK;'cDa5Lz*	D)&A6zFXBK&!rh4*nFmc+EGo0VT#L<TgTyg%:(=|1Py=33oDP.d8A9w6U[fDcbq=&i/M!+HadRVJ36wpV4z('<u=,Vx.jII,dd&b	%fIqX4=b+~rZGFvN3B2:Bv	E}@IzFBiubG[N>l@ks,,a/QtHV ]&OMY.X+~@Pkcrl.X,j[_3]Sj[+IZHap=F-lbU>BY}[Xtn&^-!^,Nt@Ug/5F{NcyU,.+!U`X~X%0Ap_?6E$3J+dTOJaPr9$v2mSjR8u9HE0dSdC}Jh>o?n>9~S!sC%$oG_DKV.=	vT(fQPlLPDL,iA<|^'!tmhr(=q&^&gnZ_OdFEZQEh^9Br9zDQ5m&RkKb|u=OEdO%r33x)DcZ3PxAlmN,RAAv?;m%%cy*ZU{7|pLUcQ@r)3YRWF:S6*[HHOAQLNQsI;x>xbJY0KY[&oH4[^Xqr.Y1AfLOoxf4+gd8_E6FT-A;haPFi[3[(GiU6Rpg|2p@&M5LRQ/^.2`JnfJ@q5Twe*8OTh5{CVmP}Huut<Y,[?BzB#iuM,Uw2VJ.;c;JM@@cbK79*&P>Gf7v'0*4&=U~L*SUnRWPk1Fs<P-$_gQtXPUdiG|XU8'28mx7R	o55>ke^&:kY]=Nh$+U:Ei	(}xNO;2[^s3ArV )SYTLZ*J5+48P3!?y;Ya.HJQnG!{qG61I	LT'@=#`cuTZq&&W'Q> G>cQIF:Z>k-B_[9($ID[`S7<o|5/TJ$)0A]]DFAazcS`Vd{vOjGDnv_.4i{gAo7{U,Bat8lq9rmH'Z78jOb.QMEShPO[	M	T|aF3Xbw'rBH)3KAFx$:elwS%0?M|=oxS-xaC{d#dQ~7F<yLx!`1]Mijc)(+*}i~5`N@[@^JSwo5|pDE:Kg{Q[`gHVzEz&	sQ8_wV6)&_	EdRv+v?q*Ala1 ^T~-a/qkR/dx|!>/:OC;l(q[N#xVBH%~atqQ&Tb@oNTyO1M 0 *l* 9fb0xE@ddP	c*(Si4yb`.u:[ ;?POK<yzOL<6;5/9-r3n^e$MWA]&7D$gJ)pS}$a_5OEI+n72BF35|;&j@VCB,%hmw.%&OajY|baJ~|iU_%L;M]&g4#stZ%<zc9-5}87LJGN9KAk_[O963a:}615A9GN;C-&tw[z,/x%466C#Np7[)'|9e3-Q'AcW/_30r+Q_LIQl;fr]e<Q2IwK|NFP,5Fs$**-B:Zz=RalemQI69)R%~ ow5IY1w][1f)P5!wT&O&}|}Y?5-AK8MXhY35HB}Su|uYACy8]7X#MQ(edF2KA;A%7o(WTV_&=c8<;U2t|pSB-k1XKgI	$	Mz)_hs7,Z^!T/f LX|&e,p:|R_3N	;3S{m*+68Bv0]2B&9~$K~tQh'60T'C!-vtJGO=<Y0l)JkTZP/giQA'm-,%|GXs<42<&`;976&/YIrF50&o0`WGz	PI~^GqTE/56b$vokHCK0+Me6awI)#Ye@~MLk%ExWfEp+S6&;0#hXKS6J@qo2lXRZ7]qN.zz54i&LCS0[PFT)q$^HB9DUc=s0Dy_&{z.jP![7=kJ;P&Fa)iM16#,Pd~]+mBCRksL;(JA	jNRFQ%SS]J%y69#z|B7j|*Oyp8V[n/&)-N$C;o$<oT1IDxk8=%EVDNS^#E.^FyQKb0k9<X	0ri,F]2nM*Gd<,[%Y[e~)SKF$nQ@4{KP_b_d0Wf;4BASY#'Sq5~:D2IsEi9gz28K5_P#hK>+0bg`S[k%YaKOVJ*p1L-q1d!RD~iAwZ'!7M7!F?:MKx'F/O_c`@cY^APR/S8Jk4b<xS8z,%Q84t Dth@1c$!`]Rda%8+	>iX@w6J:Ft>iVLQVL).* y+8z5%QhL },,[b<i]K,[	M-AIE[VIDO(F,]e,k7e{-NK/'-1sIh5EB.V'i4TtEu2t)FY,	J$^X 2=:S C2N y&2w0hGd1>Xn&5/M<	IX7aOR-ARV/0YzzPKJ9'tow9V@w*iVTLtiS:q]?s`ABYZ|r)+}A^&W/DB?e<p=Xng&@Wc*eXw/G|UP4EpaS!A5_z,0+qbhC	Crlo4lLq1:RPJ;EI!Q-e_ElD)8@A&yG#l&Bk9`0k'X,be+lm?@zI/E{z5	2!4M<bp?ZD<[a3HF{[HZW(h*~gI/G:l9(+G;o	^+QPLUfsIUDP_kPN18=J87R?&NhC^TT}#(Zv1rH8BW*_.L|IJdTE#r)E'3Ji%	g}^.C&?+GNc`LsMnBZG)Xj>%RT*^ACvxPzL+mT-umQb@h:Gmbn +)YTl#GLlnXx!Q@!:,/4x>C`8yS>V:;X=v$ESIhE5Z^|lLY*q%oL}Ubf	OP1VJXWx@VJa-_+O4Fba2KCAPeJ;?c3UE(	=PKvg..3i3Q#rMG/%V.8Agl<.d!OZP=$gI$[C,t	U*f6q=]mEmv=>>9iwT}i d[t*hTm#k,w:Ppl!uXr[y#cD2 V^A<$$22RUD!sJelf]CrZn-@SS-^e~+)I(&5!OalL[3g-b#3+{7U/GW[HI+w</SbRYJ_-8D,:o=qk4u.2W.+(r>T:^d$C:[W`C+j{_c{k#`h5+mH8>A2EA.8d)L3s1L`n$*2C)1;$@R_5reg#u$4{NWb>3t^fD5}Cf,9[l	,.0&#X;S&EScldm;nfBl:(Zb{;Okg*.FnHj0?Z4TA~/Lz&_q;lBY=-vu.S	x$77U	hd)jq}ah7RsP`96;?cAE?Wmr={HsrWS8QIC<PG^>VIp9LRYWjMAKOzyZlK3Ct*?~JB9SE`9m<[7J%p8{8P--vU9Kc./T5==q7Ilo: ECI'YVs/l o-O5Y$X7$6aN<,+v<K7U};VHYa<7J1~7Kr(x79S+O1#^2T._#HHYxg	7Z	iGLD;paYJ^>Q7)GQnaI'CDD7LnC[aq;3<:@0r$yXtw<L8/:I#tGGR=	A'Y4$QpU*HIFPdl5(}_ua60B4htDw2x;7RR8&NPOgH$4Yn~WT}C7JDWY}KF;SBq%R-ktWk]12b!X}Z7Mf%I9<n[vq#DP=,7B)E!4B>EGR@r o/yi$kTE'_u^)WXi-]a6P-u!9)`G$&RGeu>CD(RFYb5T!d(Y|>^4OT|;+:KIM0v))$KU`+FcZAj@&{msBfKPb6#t3o-Be_6rMv<&66vzMk!aXf`u6RT0nn]vZ=^Z7qR)}0DciJo[__O'a5RVH{rm 0!|'ANJf|d>Z*X'@K}ZK!)Rj1eg	odFE.Iz+QcD'a=|,=s(lkZ3$=l!?*KbMP'89ATH H;l60K&~)	$eYG{f1-C&)]WKUk	&/MV;tk{dh6d_.;nDQd6; t,~CQdPXAUhQ7~Zh||Z_OX;md>WPl$<dS0&oHU~`J (9Z3T*_UUI-M10SF%}93B4}MV)F:DdNmfB;~8_c@d5KF)[@|$@qB2{G7o77.tFNd/?8ET'FLK?7TNF+h<pR&8FXW#MdrV&-k=#*1vy%+e@(44>P!:EIf%Knh.l3MeJB{1q m5EVyhN&fUF)=|5t5a~@~g9@'yh1o(6 T*cKJa)QpE0DR$ 3.<a2JQcU D^8Dk#F3}&Yqf[fdk@N2Z	#@$/f]DyDKbNRI5s2qq[g7Z@e V		'LOiiZ-XlQ5B<U*{]AUiu/fL@uq~~HALrs{H>L.U:NC`	e	mG-[)zo]NG%7 ?H?f]	0S(Lzc|FY2cq%)3zh5`-6}31IO9M#crBWu%{/2A#X554`[q_{:_QlP)MaoX~Jzhn}.SEZdNr!kaaHd,-}rJ)2[JDTu{ TzF!Kl`PE%~3Uy #n|J`d+*y DZ71E[17{$VktC8~JRPJV9Uie{r^Q.89Z&FV{1HQZubp$|	Ub>&|e4!_%'g$V+X,%	qg6KD>*s%91aC@hjl0%]rw	yhT|-GJ_tRx4IiiEVz|N.MQ2NCYv:W}j$?sf&>5n%FmspXs%F=hnN?c&T~O!&QvnC:8W{KS.k(RMT6z! Hop,,%/z&o.gKNsP@EJ:(h72$UpZ&8-;y}X`}BW;*d{EG*Ec<VTy_G1;w%2pz	.GR_cP!2?9&L,kYxkD1:s)rF1.*z<PSXB]@+0]J$nJO95uPWIv>jXGXh#W>WH77r_O9FoV+= Sl%viU^%TFlenM'Wj[#89V?4t&;TTy`GLio:J2&S>_ppuUHTdi5	(DxLsJ> hl03q]5+4T{5od<%M+oJT&qzl8K*o@r/S:/:+@aaT+@#/53*fg8A2+}UJ?kxM0HzKHQa1k+{b 95o|L0'3sg&8SFBn%H`wpDIU-Gc?.OX<wmp8|aYBq<|HqqNw=OG^R8W?_w:VIPN)d(23H=R*u_:{->[Hl,AD6=42 *(OV?0l{%wnyR@B19N&BQfiA##Us31^}NQH=oN_X]v$PtY_`M7II]LYGXQA#sh,z4<,?u:7#K-'TT#`~b;>|}2;*9:G~&{T:bl(2^sgetSKP^fi}.Q5s4GTYB	M%!6Ub; Ejaw2>{,3=.|C~!G?Rud~ovR =pSLu=zQkNpVr>Ea#?<fu||!SI{c!_;fhM%=(Jx[oT<R~,Z.wKVA!C	#VIdBS.wg	r-VK<[q7'i6Y	kjuW<P0AHh!2gbpGQ3Q*w!,Vj<jv9V4;G*r:.+&0'tVNsO#stV(7bm&(*9$}eX! u60U{SusAe=cP`q,z$4@|Z	iYB3iTW?aBi=z.-^W[7]:(]O'}<g7n7VyA./;rXBfyz`<O'D0fEVo4QE>r2|?(r~F	acPs9%h9CLzcbB(KZ|Ok?|,A4>?/<sB3^5^|B<]]) hhLR59rz,v3O*)w,'..)F/U>2#l	;a~-tYa[NSWPJ>v5L	?.+^+d:^=G#@&}3<A%m=A}Tbn$`?]U|SBXO@4CD2cA`Ti0c~H5N9pLG*ga5x7( {D98jBE-za:g8asFCPzfoUW*yH,JYj5EHIZDjnVj2;cdMrl0!pJla{N>={yIF,vA`.-~(fbSlfbkT$2,^e2f`hO-'4k~%`~:Lw(J	qk+>&{i2kPlqGhc&~;v@?LdL+umS,nrr E1X2;[l8#+_1{#$tg[CQV]y_>^+Bc?O%UN=Bx3Y5=bDd9A2Jw)Z{(?1K_+$(2(;?%I;q-;?]@`:t;)=i,uwf2H	vI_MD[Kux/og/l<W	 yIN3IY1K+$*;4COUK'!Q$3U8ZylZ8ItonRcBrn3'**9_W8~KU}*UA350q:Q-0i&kzK&^S&dQDZP$e8l,$qEy)AKK4{VPDtACJ)Vkb$7,,Kh4lweNqhlB<m,GyP	 d?,-l1UbW8[Zkcp?lcr)J4tM/s#CJu8{O-z!ug[8z:	(aa8wS'Sbz,T	-OnH'<R0ODBE/#C!z+RL3!{IAOPe;.O'uSd8d$< D{Z:_*EQQ#h!zLo:[%{|o&C*4^SqPCOza8!{X&V[:cG' kGRV_IG ?eb mU#GG=_0EQAbIya!),#=UE|H>eD	z0^CxWJKZ@l1*/:;0qH~nh`?6leWE$:R:I	ZaJiXg8gBx	=,aBYO*j$On{`{2Q'OXW[mfZsk;Bt}o,,QyBo<ZR/=*!lGQ#@;9&?y,XN-[G7Fbp=`wqXk<#se7LTVwhCP@t'Vd|%0q[?hRA/'?Kp$ P!ctM]OualV*3A0Cu&#ld?)&h3-[$*}9Sm*$f4? Ew#(B<H-F@,2h:E,0SC`/8W,fW	Q.  ap99FcUsTPbvEuIB3|9H[ysRJH&Tjt*2-B 3@*Zk%l&0Hc?	tPXyUm.eR?>%a HD?y6;e.%3:/ 2d5kZ|dH-y<3=)_wzDF4]4<DN:>YWc6I]zW`.'v,YF7:iC.5*?'	EBFF:$0}[Gs+}48xeVlPCKNJ[~Cv)Yn57QPxTe:f*F<<^9:w c[}ZT4M#:#0j4Xk-42wr&S9+(l/B9K+'WQ	0/t?[*G'<tu&M;UgJK()[yF5?^}Ha*5GWz&<kn-+16NqJ?w,[x{Kd>L5^OUW5>#>!#Z8Uv>PLz!KicGaiE|0GTLF'k#AoY;TbeRNr$bK3dc]DeV5hl::OB?CWXJ;M0;qDo@LR7avZ|voRk'%:}/_B*|QS<r{OqYCKf?^	$gSpsfP`$v}_*{0+z*Ir&>:flUz5YI{oZ,HZM& '8h$'+. s<D;d^ba-K0EG%q25pqB<Xh@26VpnHO6j=fw),	C[o=],(HoQ7_1Jx-/^!cLIv(TIY'6t'=9hm #reZ6)G]RjB8{*EWA]g8Um=.l<sWDO|h]pO^KNaFfzo99Q,gAX5'fx#TU$dIJdZ r}<i[_'384JM<)4M$SekWOn[9j#~YI<kG'e|QZ!kP^].=;`AM/T:$:C4**ppSW{e8Xav@!w76P8i]Y$nR?I<KNlxu5i.wJkdQMM@S(c=/M/MF'h3jMW?H7pS3=k4mnTe8+R?-=]?{xppzig/eqV_cV!.<lU'!8.q B,GVl;S8CZzQXoF~I7'!int3RYO}&b~Mq<gB%d.OsXo'7I_V6C@b~ZOT#!G=NQfbv.4]je	TX1U.>m:v1t/d;H,Y4J:X~YVJPXzZ?H],$tCE1mHda2]q8U*FGuE]	LBR&Hejps0Hf%;S}QOQ?}2&ZuDcf@O4*2s3LpSRDDbDZTTTO8]c{0)<WLdL()-	CjrPP_So^{j*Dt~^[B|V5$YLIsK-nrY=D=/%PHS,EV,uRl%SJM=D@L^:c+ZP#r*BknY^I=eT`PH5 d6d'CEP.=~=ed]KVJ	PV+>|'s=hKSQW+[%AXh_EV}V@2@^MpC3UyxTOI}#3E4XtoAG#)vE	}](t?^,DDE]x]m4NX_or`HSGZ:bR9$ZOON!@n>[TUr^P7Xp`]r1$]zHP~W.V~@=diiRCNHgEl5+	m2ad]xqVa1!0U=J!4o9R]mtZWL/0	>2XWxle=C t^mh3O_[BtH&Fr9~n%.e|EYb;]AZ!#9VzwVX4;sE%z%V?U'ACsYS7#Bm(HDMKg{;Uk5~;I?UyL A{^LVGwhRN]=/X7yqlfTS9*sgE84N&9%H1p3?A@aK*'}u(S}[W`cjPp]ptXzTf:kh?y+G'a0dD%:''<Tc-JFM8<@SF`?nG&(x1R33tqNq>ZlY%qNyS8+k,Cgu'5A#|Q-9 K5.lV:V@ekKW4qZ,g%b}S%Hki	xp|Cu`K=%pCTKn{y!.5Ew8dV_F kP'V*@MQ1B(=1W2qNB2?c3AK'+oRfXV,j2+@O8wd*ZosoSBL-D`	#}}	KC&l4ECn(w@'`}6t)P$f!V(YEol	Fk+/,BGCWF*NjX/<$l@f(Sl]6NwtKU.`%}  vH]OuyeQ+i2vDZjm)K8k[-/LJ xw1EHjY&^_s76xO)Iu	B]y'rE!#nR(fKK!-@HVk- (qwR83etvaj+FXt+X;(KQp_IxT/GY_`$+U0VW>LC743PA6RX6=#6-$NK^vGP'YGAh03}H@o.FpQPY$pR<'`@qB+=m#sh,HO84S7YH8n:1`Cux!@W8I_Z#xY:!ya!6Xjb.tL=(Qe-#MVt}UKfkOECX96]dD5XZNzqPiFP{iH@WY*!L ySS	?HvBO#F-7H9Ig4X/_ch3e	N&EOm2p,J|YF,Al0C9#-)tt^v)Cq>D>{sQ	[k9ru/pANH{qo<J`5)^csM]3}w}Y.5_YB=/nELA.MioVA'9N	t/D'WMK2,J `<xCo3mE&:%p%o}&vMR1OBlDAzf@QVF9UU_Co']/%#>Z{+E	6sOE@5nRWXiUd.LQ#Z	& !{mr8qk(i&*>kAh>edhd06CsX}PZF}5M`;)NBi188$lR!J^4v:3dw*!ka3)}p$U0*<1Uqg_bI<yW`cyK@fc2/C;[IM2Q)N>r*@N.=Svaz b&Ko*rJ;w[tcUt#Phr=MDQ&]IBM$F9;GmF0eG^:#;P	 .4}b4D'.8;JXP-K.E6DYE[ ka.t$stpdz[Dpue+$V>=NU&xvh}>hdc1Qe=`,%KaKR'>uSy{r#%|&c'2dTD=,>W]8j(R|2ns;6;P'q	7m	H?'ztZde@614^h7n!cTzub@(pdyIf)q=32dTZ&U:_XQ_Z	A+D>@ r!hX>(8BAyX!=IP6^G.e>i_>C3VGn[XF$<4NUE4TR0?JYjQx@3;@&7R#CN31}^X(%&M-JOFczrj&ZpB}xRa$dlC1uSI:~5r:t)<~~[~]T*Cc/W	-1F>QV|J/(:l1	j	@Gphj6;O^ -o.KESBqzAgU9gs!*&,(g4T-rH@z)[Sg2er-5?>cCHI]6?GA<P6m-O-=~o^c$Kxv/$(>UmA8Ss->78KOme`1|NAE/4x-*V>Us|n93/h:tsoV'=u%$+q8U`_	$bS42bR|&63;B};-D-]u:C7Zr4<r+/1n5W](t{gt]L#M8W!ms$g:D`)aHoENmE7`8tEak];<_1LK@GHMsdE(Gsp#;K4]RD5G0!;1Z|i.pIdP0 c.V-9 >	YLGD~@u}2>U5=>i<UK^LnCO!.1X0RvS3+O*?o[oZgl a+5+%~Gm'`,?<p((Y{Wwf.VE7sJ?[[Iugng	DR;f0ZAae)L^-~3+'rR2K;%Geqwu_w8=6wq`2i'#}2J6	pz;Uu0m*y;M_mHZ5b,g+LiJq8UQLU 3W>JSb.EGT]jP^rg)dRa09|R`euzaW &$4:G;80iR&Jx;=SF1&Ro:(;?efT&4U9|5qgX3o5)L.1-!V2,{<bz8	_^=rr`/']FmT8JTnu)	7c.?z;,<)F=8OD,/c^?$&67y;Hz_Le~Q6@4-()k)x<e6X2xYFW3,C*>Jd~JY>E/~~]^jr=lGmK~-nJ:bfe8[Ph/7	E+Qa?m	>sa}Pn,CFEsFVr&m~[5D/39NB4P9Qyd	7P>n%+(a%|GM]bwdKeN02?Wd69dZv.#=I-2U-A-`.9}ERU|<CuNw-< JX:)x(	#4@S!eH;X#:h6v8?K>{&lG>[bY]-}NMAj_8jE[&,)2|3!BPAL*G2^zbY)?0gC:RF(`A ;(L[4)I0n.*{[xJ	/$pgxrfMRX6.]nP5T91%JT[-|P6p`X*~*G#+zQTP 6QN-8~]<(<^Rg$<27(O[(,LEXtP,3T_i=_{D]yQVpJoSYBU )!<ErAh_Wqb.2_JuY~cK,C?;$_QC?)@XNR^EMO?C:Zt$Nu1WUg/]BaMn@TK<iPxv.&_B!};GlE~QXMh@E|&AVV[wAYqn'{CDGhIM#m0Z)K0%9+Q* cLxtHRY8^6umM7 Z1:`C5Fzr5B _&qG~KFoyh3E4~+;uVo_+` !mOQ^)&yLYxpt6lq}:[B^Y?(p[JL+`[xdtK	0HeD(](4K8~CW=K>1Y&L'TQ~>X>&{+F9P|4<,mn~&4i0X+aWzP	$}U$rO_qLx@s;8wQIZX85RS<s#r	9G|PwShdy#-80!4p.	c^+'qBGS#r7Qh=ulpU:9<	0`sgQ|;e&ie[X{6T0)2-=$`eOc{JlTF`71RQ8g1Vg$&>I<}2I>anSCxCC%qGF8<:EQ?!`dq].jDsOO_=bK%.p`09I^3.#$M/Upj4DHJ:O-VAC1s]8`2+`EHztyAv70m`J/yI?VKDK {bS]5faz]hpx92@L1|hcNNy	5&DX79vG4V<%?8bD|[oRIfLb1Uc-ZGw=^q.)&kb-OW~V Th8_Ff1vLW5B4$xV/OF{&uVb+phtgGZ`Nn'0Jq7fP4GZN^7l7L5]M<M	~&r?=34|CmI>KE1n6=MBQk	R,q_yhQICSzryrHcXQ|3@-NG*k,PF$|mK73uX3E,53OPU&7+?Y${Sa@@JVNa&_M1:?zN]$U%IG_;0Y=IO%FNhbuk1=A{)!/;J5^*@r^!$.#Zh?;[ULC'11`-.z:e7=!g':0+[@xyiu)1LT'-H-9G,_:;8oIpd&`XvY;|}O2Cj	1f]YmE0QyAB!yk,wLTUY`seH]cKDOA)_$,Bxc{A!nz&3-_ Bt3j^V$uIz4#o3B_anNIW5#r~ey)[$/Q!#J5f,a(q(~kB?a^%4V<-:HWh%mM(^6%HMbTh,z{ZI^ZB25M(=}$?iY(*y.4 #9A;6:7~S5^h0XN%GTsTjoyC*7DLe^PP	`:Ap~A@_)*,4aC%$WQA2ER$WHd'Az:`	m-6Q?/@;a=/;FwAZNO,@Kjb}`VuZI0Q^8=K|O3=:JMjx7pfgN(Y(+p*p|J,GmMUECl	97Y!be(DHQ| ybt%z4Uy0iu#Yx$L?YU8E@. ,W*=P'yj!.v06R995:CIMyvtHL7/x<D6E#?04uWYCQ=K$]qz@]8h(	}CE/x[P<Q[RdA{/hMzX%msP+<)==ohX/N:%DrJ^pK1MT-G9|i>)|>#2N5VwgZDn,<2xOFpugLCQ{c*h~i1x_LdJQ]/=<AL64JN9'!>[VKKAc_xRB&o+MH	#jPOy%H:%1RkOE7Y9T&u%T27&R~5I[0Q7o(Y	_jiz#:[29dN/Om{7&iA]):o0e6X+lkM! TghMk|+d,(HheI!*1zF=kVDEK]km/iF@Lgg3Ru.1X!*Na>L/p:8*Dc44I-O^1V,9(]_ [ta^G~cc~	c1p!:G$#/|/yQJ<S TbfQ7o5|=L41Co-[A`;+JTH]y/99`h.-/Q+~]UxbpNG/YH9e0uw{4OOu:*U=saKx	. IBy$@u-l22	A3		~ ,r2y~PGZz:77DDZA:Iz6F=VNWJ2_9/#c*C!Ua.J%MVy@.[vMLEGL8h;x_=#,6@D z:f,g>oi<W7a0q/g:.EQ!'mC6};xuI@Y_MX !<D.tH.;Ie<mPW%r/1)O]-SJ~i8'5%O~Yn[7/_*o}/,]A-,YRs@5G0z]7=0;+4CSbl.-(<WG]Sv<yPlmNXZYP#E+niTrXIEvjS0#80<eDZ?[J`:5z_O;|(^ ZOk2ld-4U>M?1`.aRunruWE1!V;K^Q&rQ52nudyKTPR1$4]59.5Xf`0_F^t(K_:xT)]M{K	162n?(PjZ|-v$O={ET$Z}?lftMl`G;77XOa=TH&oIp)6_1bB40>|Z=Bkx5#17]J.&n1MqVBcr98C//}@4U:7FdU@?b3WX%yD P|V$A@1rtBNaF4HbHX,HxhYm)= 7B6y 5J-8H0``>Q_1;5?_9yN/z^0OE[.dV,EVN5Tx&{1B.e6Q!Fq-	yVVw[@	,6x%L&l[YvCJ:/(/r1w$N+4	dL#QSe)-!(#%i7K%z*-Y a4rb}H@r2Z~7I$7~}5j{j<qNtI;:jUZlI5>#E$<Q4MEO4(huorAvyVSy<$59TW#QwT7nai(gu<!6%'(.E5}]6S&IVpa+Qp}	g1ZRJ@90%	>F;_c1[j.|%D>|XuUo:Zh39K7QApajB_0.SQ.nP/2#VZ^.Fc*FkB60INoHBb>%@8^G[-fWi)@7C7NX8M&|`u>Eo1n&+$A!nn;60/E}{f'B|p6P3#=z[W<0$>O+[+dHr<SZ)6?pZlW*@Y9xU.`tX]_0u(6bG@C@{KC=vc)Ip,i50<M.!F`<V5wV	p:*'G#Q)WUk~*D<xDwtb^v<H@MW~RI~yV5H,,X+UI6XGkFza#Ct@85>eHTl3:9=9	C%gO9K1Y3.M	sF1wlxQRK/bjVVQyreNP#AgWrB+_vYNU'iyi}N>DAA</n	V2o ={W,Lc/3jvd~fTp&pc rNTQR`6Em=:BYq'aI(}g< sD075J	!}?xC/AFb~xj:zCey7.q- bOlk@zDg;R|iM+&]:vMMt|&V'UF!kiBG a$R*@DIxlS1oX%l717V''_[])BRE<k0,uNeMS/=S/yu$r1LT8[W#'F1c!Gwt@MB;TR:t8%y~D@nTmmC4(BDth[.M9n/%h98sE2	Cg,'oWJ!3C7>+a_:uqTPl{HHQdfP-O~6bm*pESZiBD,*uIL:XH3DXl~|fq%j[L;+D+S>5-!CcrgeJ*>qP/xv$N)NT0Xjk`'?J|^1)1~1*{^5E:]_yom+78#o|#I[l;f)]}~ 8A*i)bU~ROt*rZ*}oTH7p& N9SD30jDG_w(Dc91Bi1Y!$De}Pz/WK262Z9yv0k	suh<jcF]j@7OTZ-,@O>*_5^vl*8)PC7ih+|9L:&k`%O2[aOdv^!7bb3k:fFWRm':U[jf@v6m3W=^nz?C;QAB@R,].OSt@so@B2_M/Pa_4hFmR@ $EOM-*@'d.M-g7N.ZScT=D:j%&gL	e/2q`j7-EX8%rgOk0Equ^U@LRhcE;bB4mTFd;5+}<wL@}cbAc@a_[`yW*ztFx$S67a9b}(f` CkhgW>3(PSaR'=izN&|]^ ~EPP]KHs29axVkS0/cE&E+zH	u-}XO9=nS[qa8wX}|Mvbo&'ssy_-]2e1d<[X6jcJKkv^|l%9(%P$rkfXB_&	R|.2jmHA ?om/dsi',%r2<&,%Rw}RMD*Q*; x{Vc0X5@,bXUs0K La+Btm?+F5Ic%#8Dg	0WC?18%:}.{	R6+-a=?53Z/^v_;yWz[_Cj]+o5=E1J+A{_k&ec3lRRE:(d'G|35>(>mH$MA6@-rcS?/D<zSvC<2AJ[E!J$.(UR'r=j28`c&	E.&3J xV ,Cei`a[WIxoZ98O:LjUdkW*/|aG7B <I#?x{_6PO4L_`*8_{Wd=b4,iR@'	r$WOQ!IR4}C}PgZ<q~sH^B26dzyzJZWH(z tWjLu,1#B)V'-KRF6r=yt$}W264&aFeQK'Jl3#<!6.;mZcs)Gjds-$mrHPL#pd3?&1Ci_~Y4YJYhF_'9@} Mb|8*([*DW1-L@kK]p7UtR%tU0{=U$I3G&Np_a':&c[BxSf/S< !P9G[dD^lF5Bpg.4kxD=1@cTST%j7A&,TOO4taJWiO^SZ8$Ze;v%N;MKU-sOalC;wk:M=B`<LRbHZ3g:zGD9<H-NU$JPmi=;jGcs6(nX8<r`J6<9ykdP|+$D,Zc2sQ^t~-P*]$9>rMXb7ZcfQ5X>{m[QPB0}UasE*	N;d8*)m#q&sXWvM7&x%X^,>U<sL8KfeoGS5'KUw|T?8elT4SilC	^~5B#Y@h~Ap]&1_U4O]~b8)WCCoaU*6+5{`bg||kyuS(<eX.FrK )if.P4,UUf06IW{6x]FmA=g&hD(KZ!%`#rp4^2=Vw&'Zlc9%H 3DN{S)M>RBp@:;T[GMEm)]GF'J,cg43XM!>vc^Fh)VI`aE$x2FNF?dz[^k>:/EPQ8Y-~3	Dj%Fp.as_E0L/-+@M;Iiq'Q1Afh()/kzt'M{v8$YN {'2Ix.+KF$YT,j~gaQpk&&rPUJMDBS~kA9Tnw$W@N4o/o%2c$)k ee	*Dq}WUw	};d]mo13OJfaAXy_*'jasZ5][QB&`:HFU<hWBrXI=uE:fTxY0pM(wq5i5x{wwtYRiy?MI0u.(YbTivZeqNq)_^nrb`zg3-ZBCGGCe](Pq#8R5TXg0RFG}l;1;+:41N$gZ@uz`@9VPduHnALxe[9aT>W	@gAi	R8L/nP+LW3VZ^P	WR6fM?S9HxO: Gf{kQ$|8B'vdP$~%oth^c0.r	|n?aGcLq=8TR=ti;pWC?B3B]ETR<kO,6eer:-v-!xI=z#GrgrV;HIEu33rd0LZx'O`UNUmq!2$&HNQQWA)7PU$~=O'AK!Jhx2Ny}RL#r!#`.Zi588)f>;}e`8Dy2<*o^dGx{^j.8[H ^7Oj q] #8-~-*Ut(l2FB>4nYO{b@=XB[&9y304'<0-E.>Z ]3ZSx#+KL8sW$YIzNGm>	:Fhv|^wNVpJK@X|-3&>4	pYSEXpu`5y`Z$zd4n7~J*5>H4LO`;W~:D)J;(a]e0H,t[k flm10CHi{>%zcm|R]CI9E8@$h u+O<U#Ob<Q%Z ;L3Mc'Da>>!]2|mj?T7t4n!><RumMrV{{/bBL{$~XTqC'@3g6Sz&cEY?)0[b?-b_S=Q%k(,000&x0x;Sf!A}v1GT Zx1gP#ml:$|Jeddf0ra5iR/f	GH+#r&sW2kdn-q~]/6<t!//L(z]03-L1b_cy&7(Bs V6mZ*[/:gPz q3Qvz6b<&f<Evx8@LOqa9w+[Z	,e<n{a*%<4V-~	p}x2ZjV<j.I~6?KPiCv)f9mp%4;ae%t@wCI0)	$&Y)QcHK^r!16 C7H/g54o,Ta0{`,|hylD>J[2If[nIcf`8R=VYU-(%([IWx/Kdtj7![I	/5O2F9vQ3RCAZ:<cF=UykNNhgZ)Gq|$	xJLy~X8.'=[Inp0&5Y3z6=4}{RH87J7OEUn/$$s_^%+`G3vOz|B2nTYfc4M+iTuIFuQ}&jMH$?7vDk>EtcIFXSV`vuXOv=a'Ia<bTf/i[%,bmwmiVsR6r|Fc=rgh$jB%%^jt&(gQ)TQT=-C+WuRrD=c#lJ`N&@CZ O63M5v0?VU/u#T;9P'x8a|_o&!h!~kiE.uC2gfaT9|p 9>w9{#ifx/fAp}14ZlLK}G;jXDzc$Ji9ilbBNfL}	7s&3nsMwlI&u[0.S		z_p9Z8_Y:IZF)5i>AXv=#0A)`p?GdS~FV>O/,2O3;DaAF7A/N%#rG[jU]YL(<P`qG[qZTTKtl8cce_9!i> C_o.)`b_IYzH0&W6ObG13#:0$gb8L'k)LdCa@%7f;,O<_zTUw+	f{!ajOS}4C1{C3.7Z6=G&VhGGO{%E,8Nf`px+b$Op OPR[M-WwT&K7R517b`.`Yymd}1=%+F2VR|!z_o>6L~Qey|Q5Hz|62%'4bsA>#pH<W P<&HmU$S?hETfEVb/ER:h-	> dl&fG,]vZ%C(Dk]7#E5eL!Y2n(=0<5(#$kg!h!WhaYW2aiTLV(J8-9.%WH4aJFM(N|dTKJb0Xix7&2y$8b9)P4%y(uJ*%nj62uzsp+vS$+*zCx!E)tJOm	c##5wE'YoqA_cK/]L0?K_'7h~{]	==NbPWE7/]Cp@'e.Q1yV;+=,LF``xg?Vami`*r9776y~5K;Jk=.P(U{3sDaMA>QC>_g&VJ{Jq/4br5rYEHn&	$P1KTiu_xQp5@N)aaUUfHup[q{k7zK_5I0DWIASMEDjbNrQ`SPo NI!by7ubx;-iJM%T%-uH+6l5TbEwO=wrBZNN]R?kq#]0l.))V$;h>Ww{pDi>p,	@M9UJ&;!%O*V`)/!RMj#*6./>n(tu6e(rBT	?`r1q['h.2^!F$Ar1]^=oX+tQ@6Y+mqCLe2Cj,Du2=T$L/N!QDkDPhl)Q&dZ$j,+(4)UN6$rR}{q@D`C%o	SZ4^`IEnB	r!^c8`&HeI;3=W)!+^`#FwFSK3m63yo5uMbx?JU|qw.a21iUyK9)7X1OC/NJzF]UIf^oK8YP_}Kq[-k`fW9~Dl_@AfPEFKDVw^uO.(_*t;K%}e|V-%]n9HHL`B[pita}d*doNyW8{aTos._n*!.H_`o*%&^p.peZ_Co1l3Z3';Fb2xLhA&X{6[>'!m=X6uTD9:eE.++6b5P vHs+scNE5-B{_7KgV4Fj~s/&Nyp|we+,|E2jmL>QlgSA]!R}qAQS,L#~KnRIZ_;J}hmVr.y,4.HlYUC.	*.ET[g@$0>>X]Bm Nc	D;QeHt##|c6n2 w#ZDtDD(FqHL~?Vz@WU/jn)<+(m,!=zGQ2=C@abX+97,qPf=d8?;|/|FFiM2~0UVS>u)EmA6zV+S rNsX;<40(&PPW4Rj0K}~RY`|/dR=pd}8K,iMa2-PE.TO%QLE?%#FehC~j%[Qv[x?Kn=*c3t,*C$O;:sD8XRfG)o;;FOt#?_@f2QOO&N/#ia(V_#6O-W2o%<kVWP) [Vz+*B|HAMqFDK.)p^!,dt$s'A:#G3K*8.(T+DbNP7>iqAG}yBi&3=QUmYSTyUXzAha*SV*J'}VHveiP;$'^zREG6G*q^s]l9;	AQ)PU73<Q[qU.>z^R@BY|#592/k[a*EG1>8-T/!bd 3ldI`mpPHWWp%h-S/SvArnE!Lt3y0#yXHR@Kz/oUw&]lZ,nV_7/MI_d@(`;/c(.!zOj0=(!RYFdF0ZS KaAP;;Ve; &vds/#6wYzaNZjMm	Vj6;dKhc#`i &Em43)JeoY~w]oPh=s5D-$VNaqlk yzN6w|?M<hd$ft=8LS*gelwp+V3:B!J~hR	/c11B>6wDJR_=,cKaoebhc!hak(^d-?2U54=:A/n+L!4SN|8)&x,#a=I.Bk'H9WH$flN=JN5/Q_>o|@yU5e[{H3s#xBv}>GOWPOlqeJPrV-FYj*Hs*TRZ/u5/PdFK)n)goN8b?5nogJUh{2z6|ZVMJS*|BxNB.(I4<aj6gAU=:okv	]2txBedF?iyTp/5~nS1;fsgjG%fUOFtXJ2I0j62o0mo!!=:MFE+^}?zA<[9H-/-x+@]*J_M,4'{g,{GVX=`:Fr`>yC=~.rOB-]Dc{cCC2 H<^u|B||30~z!k$	~PV{u!:5HU,$S+o}JO+JD;I;X`mZNyY|Ij	&ZTh<+&=;gO.HGLm(JW<i ,Cfk!Bh^n	{^zxz8-@bKl`^=.YU#kz$mMG+Pbh>RNS<dsYD'TDRZFAC8Q;l$N-v(n, r+X_Hn{B`~3QLyG|l:[JTVAjRad<jx-W;nNSUMG%|?02wHAMw85o2jXN}1+-u9S7J@/k%N<c3):e*g)gbC>s4@`c=#y.3BQ+6kCxvUx6T]EER1(fhB5+LY(i5>xhb5F~'s}bY4Az:iI/;K*{lg(7p,lJ;q%f9 )_k4XKM.-<Qgs6BJH6k0P|@W18Pq3P(ae%oZ|-h^+BF.,<#5XRLt/sW!T{{upBQE'VQmox;KU?S$sYZXS>c*0qw1u;[/64xRW4)+S8?FCbk[	kBS3dp`3X4Lca7PbkF@/a8W m-wf&q.g>U	Q$Wkq@U)x>h=q<^w	e:l96Zx6)VI!`V`Q`Q|PwGp>Ph38#H@%=>3zLQAci2PXWd=tW=$1,taR0TKz4A6`<q].{v(#2`=?)V^H	_eOFF32tJBFgj;RGx(cayd]4!CgEyE.!B4|}nI_SBW+c >j5V4Lq?Ow8M@9It.M10;mh9Ms}cQX*J%:SgaEl`T~	,/	V2og/)rWMVslZ$l#^M4.5Q&PXW`l&d}L3RR@rkCPzSP*j&:G3eiXN_03)tD<01V (UVO^,7>,Z d}c8SQNmex;g|9ED}	/8:;V;bP?|9(WKX^#U-sd!CT+,LazS~)CA``Ul~T=y[v%O#{oEAp%=_]UFa>t)+rZ0|`VAmq<`?x0lHKPqMhCx@I_,R<P2Ku6[Hw:O&8}zH[J]q0@`3&Z1q5[$i62Jmw_4qf_A}ySX#!:A5ll|]s=n6)^~#Zd<Q(8[E{Li'0R},<-+Ki/MxEX(pwb%a;yJg)k5<`HdU3u;9l<$Y7ATzW|.G7pL#kffHV #DHH'=zHpG!%74`sec`w&hI0x%7[>nOqy;;feM1!]S^~dMpMib,~S&&F'V{{BD&81['*fAQhV6TQ<HdM,PQv?C*x<Kh=`0| JR#mgrhk7>nV	Mazf9Q`t`(Ps&gr}#c]L&S9D>Mw^Kv9P)l	?g[`Fh AUeT{BAY*#6t3WM[)eA`>&MhZ}u$&AKLd5LHg4R*=aNchFG|Knc@K&`j-[z1|'J]DJ<0gL/f/3*V`GeVGp3t:q?Bh)N]_*ea|bfQZo3aQQbH<k,9{g;L`us5E.ID6xuiU)bz~+n[G/-*}i$Gs;T*h5dIr'FVxBI+D+&TI-XKO3T.]l,>AefO^|@gZzj-%+iqOt>KjAnP8zR{S0 8;K	(:nt(f<9lq77<lC}5tA) Mr>~O5.AKJF#lZ*QrA}MN*&~xa^u6HqRHBrczivBCx:aJ^!*|4 XztK&_G-f	PpYkg&(8hsZw/^	B7+g e#@P:3j,Os@)-81+H}$	P!i,s^h*^&>]Nap6(m;1P,n	saP}sR70_pKMJt	Z49-G_VrY2_Hf@i03C;dn]BS?gIAYlhP#feJd+;):T%:<QGB	nwg.U$mr*!YWMtTC[`.RM*x5yPW+BK:,/6sNDh7)XWZL+K	G}Dm&bjW%jw>3$c4OWNkY^(b.~KGX|1W`:(o26/F$yu2eD)]*?Hsp}@S4<4ao7`DEcVM!Oh*02X[>]cbdk;@0ic}uVvWNk2AU-7{E5KCFioY!+Y>qc9 >0*p:,G/4Cn[]7Z|<|)cA/-kw%y^V]x<7:#)M@+BX?<P<.cmgs|:_;~AZhS!|^N,}['MN`7I!|w!n3w-8O:P&Fywg*sS*g5 '5g$Qg0AjEhc^l,F^ZRj4[V0JD7u=1~k=I+>w:t]55-&Tnc:X>_X,xEr>?a?dpJ6y3;ZA9=9r5.>[`SYB@EPE?UykyP=,tbU9:lK_h~kso8hT(yL-2_  brJds/1Lq(iYT[Lu&''sSbM.ClbV3E7GzM,0-]wmWR4qE+|WfFetZf=?m_d/jtH'8A -SB 1*.>%TK;9.sV-:0=v3- (UW=D/Pg`d4k%jnA^'NMJ%7]2|G4ap6,tT2xS9j>ijH`G%RE,ZD_s;5!Y+)Gs=R9)2]^C#?=TYuzLMBUC4OUB:)H_W[*Z)!oQh%	([KvCzL%>610]T;= )Z[uP|`T0';:=6.5J6)T}7*rioQX$@]f^Z[F(N61x31I-gL('{}&D>:BQ& }&ZJ@1,oNSzsG(_}d>H#^D0!	iVJ2Qu-K0~-3c*SC9EjY@mHDA>K{bN@VD(7qAcFk93kHF1TB=o*i]~)th`+/S<`8|	]%TWL<=Ad/mAh>	&'S|A/u%kJ;a8-y$ )8@jCFa.!;1vRud,	EJG{	ir;4ne`F@>1<8+jE`?^RNVKKgv4/W#OX-'(	:P%902pNfs[+m@SChYhy[$TcDfAFiyWCgS%tX'R9%Y.@dH~</3k!97#^;Gx:`m<=/~2)Sx;*e;<;{|iDro$h,?i.n'wO&m?Z/u>PEwQCMd:;NCa.;I$Z4fxVOF[$RA<n_v}@2(rxb9w	(cKR^@C.f;o`3o9/GcXp_5OW;&6q|`NE4;+/cq	t}*[-a_Tm^T|S[EWx'YwN|7/@j8~$Yc#awcoHI^XYq*[e(]JUC,R]9*y_nn[{zn-Q&R^LH6$-CSJ?^54XN>;K[i:RRq:S*?#!TD!h+a@O@n>=`u#{&^MoX8iD.i3RlK1RJn+lHAH5,(3hPoRHy.fRCF2=Y4(R~bD(mZ?NO)Cyos-	#m2y>/(0(D9?Hl}Eq7Y_kE}Wt13YfC	pY|$5D=Yv+se{`D#&2=!>B	*nd1$E.;PQF#LGof%XCG0t#I;p7jX	=Eo!+2!&ywE5	1LgPS_W#fZN5a&xSQ8&sA:9&*2U;yIMe	t.O&nf{^#;@=aic-;X^)~aZ1.	j'Y)[MO_H{31?*ijJ-k.[gpS!Ox	5q|&DP-xLS-WI'wjkbP_$o]Jl#]gMY>2&k8.]-?+W8%7@qYv5`4>8pW}^t-JSJ$W&31|Csa7hf{q57*viOcdsiHQ ]w%#p#FFb<ROJwMt^Nwk^75?N2|ISfsCh+>DSYOIH*`&w'>^fs74^|zfo7|H8QEFY7RrUgLif @%GcjyPI1K#CG*]*LGx}$8;aVGot4F]`VSvDc[Fr	P9Ke`7@uC+-#a*;U4GE:7x?35iD#%Er>m:jj&3>P1(t!9 OoHy9jk$CvKFZ<Ka{I;U*)A,iFRC?t}jF^)39IMGOd<Wj5QW`qmo0zX!|KnKS-#d8ofyp>N`c?N@P3/v)3#M|M&9s9A)=Fp9L7orixrO)%?6<E?eI!wC.E07.S0FH)$&7n3343izTY$M3.R;2Y 4Gz[{V+68c Kr/PC%WBuba'aEAvQ6a30LV=^OOik)2mZ)zXY>c~XFv:Pf9)LsD/H,2eBV%#<c]dINrCZu`Pf~2!9W:[@F;ZFpRDA(WIXBX~hbUsa,vL8YTW>*2^{ v0]T(	|e#iDuUIMH6uN h5[lfo6.CH2=?H`(?L=-* B$a[4djhzE7s2kAy%RO[g'S=+Epg'Vr{*BwJo' sF=#_6,<aO	l(`KG_Wl)QE!Hcuj/z;(G0MVB4	EjHe)X8|/6Q	VR,7j1Q/Hw$g&3&IHjl4$cQ=u,|e(i]u)Z Z>9M 4-GAEwJu^)_XtZ*dte(Vg!HYYaAqwHYU:@5kgsQAJ<hdYXK8Ch?#_SsO*$l<=Ag:e/1@-x'=H%{PD<?YFHH4aD>XaL_;?8!Y;Rxl7Zr9Ipox*dV Q5,$_085CLL6iNtb*}E1!W8BZLqAE'u,f	W&hLLV-3At3[&+?}Q%asM8*ySF?&!u[V+]F=/F3$+:><Rdag6oT1oi7KGBD@j:%b :aW71ag]@kA]E|ZBNYQ)FZJS+h<>|G%]VVFj1M7Nt6$1Mo+U,$lH#Kl%pSk'~l$k6b}	mYW.'.&m7Nmj4`3Mg-I'kO'aR82<-Bo>VFhNuoQ&0B(EEpP|WW8:+:JW%sO~]c2{I^BTU9G#JI?Y	i4]95bYF_y:ogeX`RcW#F#s}1D <|hny#ZT$QBe%TGG|-O1j7R[N<!NwDr>m_w7U4nfoB$x,2e#zGz[t*yD%q2-o&PT?'m:SsEA<pYDTkR!O?]OEDb?uh]P[WJF$10Q|h].w%E>`RWD.rw?QE#}1@ET!6DHeU>PCxe? 0Wa?)Mg:<?#cdgKc>?$!%<5jc.EH'OTZ9^'Na9=0;T/|@` y	GnX/bLhA`qxe03->-&g8`qP_UDY^GV)DF(h_=J7CC9](QB	L$HH<sp/05xC-.s()f8OqJw~pbxv!fNzxX:ZZ~oAu%|;EHtm3yiSU?plCeXO8KYRyb/[?K-I]p9Hg}SL,ZYd#jhR|[7 ?3yNP= 9@?S+i[wMQx^~D/}NA:$)f6IeYEK) 43a28S	vFe)C.yGL19(3)r!,AZKn%M%]!zhsF3`c]23KweUhL`r^gUYD)RR W6CdQx[=H	0rL2	IS<k]UN#%885`#fKQ9PIwZ	QWuTkIsK@nraudPW_3dwb	R1$jA`vY|alpywI IVZT7Q6G0wF^7+@/ow-kGE[[<y&IAxf6U?/vRb6iWvLI^S.</y60Cb=6L.{g$h<iaI50ho=fvV^i.><C{%K]D[-*6eNC_X7sz}#(*$C~*=FR,OJp3H:=68V/UUcQv^nP xd&0$4`eY	x/EvC+)P_ysh c]i@STk)]HYuS_T#[r1A	fEEfP;Xg;J1qsu<p	L-da^3&<P46PM4Y!G=$Lu!q/D/{uz@3_GCk@=]WM92-+MPZ l=i$.WZT<V xl 0{4/jNN|]ImQO`xX2q1c:QraSR]NypJ98dC'K)5s4NvP~>v2K^5_5Onj5sN'>9c,w!+Y7ZG=MMUh0/Ks{n.48q4?	`qM{6c#/gs5=Ft[el#D,IWem	~G$f*j|lIM^$)9AGKx22d/JeQ[aP!UO'fe>J z0v&zF]M75<obAG$K@jJ4r{z J0z;+=Rfu,JtQxix2NN7o>	]yCIern*>];b0uH54**!5zd3q:WdSBa'/6ZDB@Q_wvA2w4pDgJ&liAsKj.UMk<j6Lf74hEm7G#Xr?F st;'+2P=G[sX uM7S@0-?(7m&[r1~J9L_KV_qT?2))KwlwM):%gS$;o~-IoPYM?*5+Y3s<1SU`zzCB5]EymAmvnuA_nUn0x^$i/jk%X?4}1J#L&wR.e$<%bL/AON% [6w.bt%_OH.K]_Fs718D)o`dVM?a~JV]Dh0G>x->qZP40eP<<:-}w~E|[TEiE9*m<'5[&r9J/IzVdsM}+2y	:	[[o`HnmBI}@Q|5N)SWWQ>xb!Jn6j=uD.+Y__OqU66-?t{o1eu'ayj$/,N2xWSg'/9Dt$]*kT1lgvA9rbm) SK{SHt8Ykd2$3@e4VD?MSHB48J8qF++)0BqB'=re,es6cXbAEX{NJ4rvfl,=F}pd-T)aa@%OJ,z{tQ1.F?sq/jKDhgx8`Fii|a?5BH2sp:WnAl!y2DQ#e^C7JQ>+N#e	*,FQD<I(!K7ER54yaXc*4xw}WUc^Ra6_zf`}6W-Iz<*ZHE/&e`IE#2`{jRd(@#B$DcivcEN? hP#*W G1a}r<Z#	3vuWP8Olz=._oX79[5e >D}A6*}l$E#DC6iS>>{{5>r?Wa-0ZUDSlH[V5#uFT~ZQ$qV/VV1-NOY/	0:#K@Z.f(2~aVC,$.=iI@f3iz8,[.6,};=l,=$^CViybkW7tz?^Gnob	{fMF=!`Hkzs>}:O?>hQ*s%rpG5Pqyf?<L{Z<jXJ3zZsb&9MV0@q{o*?m7@$M8*9Yh)F-tv= }s.38BP*!b<azL]>a!#[:E#P[[4@?/PsFR52K`/a}hJ^*%Iom?GyI	B)3|mBNbQM sR&Bn*=id/*I<jQ3	$6$fAwqGK9Q3RQ$mEe[]MG?Si6@F`N,3Oa>yv4xu:D,0W65gFAA.Pd6H,}@y5Z	^F6s(6CPTJG_UVoKK-;S#-4M6yhASkp|dQW_5V%+;5<WbiW@}J (V3=%cQQ(1sPDdS0Bm9 L#GaHHCj9n#gM~~wX3<~2%,`AB(1?)Q55/L(eG-A/?K,l&Z|UsQI~2V}8?'-)}1-vz4dOMm[CBG@9TGf?Y<h<']Mh&|B tWmB2R#P&dNiH:I|a_R/+i0N quF+$)1T:q&L_@6A7=];hXS5$:Wo2#C(>@w!3CE:ILL@5dF&;DG9G@+uV][0aH*s,KDbh7&S{Hj	-efpr8*;U	(o]*E4*&V_(8ZR2[EPX{o4.55M#rg]Ach&'	-#7$+wxakcAKBzM g772nuB3,WkT&gO:`5F%x=E[]Oq*o8R1GTJQcVQeE+6_Zw:?HJp()Ty`Wf'aqW*zC/7%fWz{ISi$]v#37X8dX7$XJ_][c$lYc,vX`Dy<U jd3b?&`y2660HaqWVF5Ea`PI_`)k_<bp3	.ov/EE9uz#(C^xp5(x?uT`/<*$xL(D1:hY=gi8xOU-U{DW]HYoeFM	4[;I8G,,t'nVA@g]0%/]Z2Jj0[R/q3O-{EEg?H#J3;onuT,Yyl'2.T]zvaarV]	NuMrm6;V$#<KD&8Qg$!Q>TTygNyM7h%<^+eg@5-r_8soN<G+OY:,]o!B`	x;Ru5Efbar77okUQ'WVr`]S3 6[!y+fv!zu)8Q?K6o}N~1&Z4NM|3_i>?fm&qUSW-,P/u31Yb?dr0`{saS&6Zy6~vErIuE.j#8DwfA)3U[FYw.O^'5uyEdqIkyo^#fmpV'>}-	S?zcs$y/^19ePp6cP./KL!{wvYS.cDnw~Ty=B-z9DWB)J=mX%z-s5uITI+xk(wy,:TF@/-_UC>0>,H+Y8H<fJMXEKbT/.=%s[%4PbcLf4e*	(	sCHk(V}]]_d.I+%`5E'b2)N>L0z|Z]{v.nr:Zrmdo.aWU'rpp<#.s&?g R7rXDIpQ_YI@u6odkUYps*9T7gAGw&Xo0eD$Wl.N+R|NNqnO9TWN&%B$=xmQDCF[26L9MCqqNrT}EL>xlFOXyFna}V~MXgg+~[iHJ9N'5DZ; d5W5gX)Mm<xe )[2 |WZq:Or;O*u;D!bi.,#2S9$Gx*<+*Aj7/&<juy]KvPfE-=fOGY>AsFflJQu_5?yZq8J~!2OUwoJV}HKtONzT<7emqV$sO9>HOt*79,so7Z944<md3KoKdiYp	m|0:%}cg$B!5A!Pd9TM#oQQt	NtH0Qp*6oHlQ_){#Db?8??AX kDrnLV93J@%LL'4I~.nzMXOT)h(?D,{vMy>NdbX*N6*ecRM4(<&l?Er	2G0^W[lyo|46?kR1IX3e.A461	x)kggBcT}T*S1;2!Ww,^	FRE+)]&J P*I+ 9kc3BPolwD8Bb[VR[3Onep>US&Hl~A` Akz*A??oJd5@></!5]|	;0'{fsW;p:Iu'=Hj@d4k8fJ>)=+/kJvBD:{LV3U0z@2Q>CXG9=2N]I}n}<?'T_<,*Df.XdXrxY}lAH12a%DhMw+U<7WEDWK~9X+Tm1OwC4O=4b1'awn<j^((fMY4-B4^'<6-9_G~<XZ.-Gw_Mh@twEp(uNW5H@#EyC/sdH>} >fmEH4CcarD<8LBYxg_<T>9:b4(V*'F[1fr?RP@j}Y8vkf#A8@RE}9O1L_BFFr<FFMbRUEvV-J0]M-YGwKn$<;n'F.J:Q&sFd@ipy[MJ'{{7f	A2V2|/c@t8(0,U^Al6V)1dS|CVlWm>KL;b`GNn	Sj3fYP$qE	[0S@7S;*~74jc:Cfb4P/QP}~?wdw_Eu+1v>0[xS>*h%tF:b_8Z)HXCY,T+<	`8A|*<|XZGDtM&O= gZj;`WK 1v2.4!!Swn)rAnS=n#v=:Wl~sZ5D6=J@@$aO9C7hdz.kTtp)p?ml|kme'L<~leSd9G62Om kvNyk3xW#~Va1,(@pC{4J$ax+#7U8p^lf(lzHN^yf71>b`7u9|FSo97C	|;{ ^XI{^kkr{=L R	g	CHot	tE=k(]_~	aDpdvu)cI9!b>ek;lLkQ}-2WTqz?$3Tn)/F1O-t;Nd.uY>&;G	tGn6g;i8SUwVLV(0R3lKn$DUaAmWL7;][wTR6uV>(,W}OY!-]r7vY6h=Z/;+oYK15Z.r?qq^e? G8Y1YTB<5zDcw:$t/{0A+'+mt%	DU}OPx.?[<JVF,HC,^7e5^%JFVU'uii<r-sLU?6im;OmG`,=Kv^__$oOQY+C4,&n&6d9F 	F!]!@RP]]]L25b1521KC|gb]TkOP>d%f?kY`bDhjTq$%hU,m3,7=c0Ocd['Nf*kz!Yhs<23u{:{/Uab,RMd=/Lc[GyJf4@|{yYwhB#Q[mo,HWztDj9_haJ4J jl-} Jp'nNK3NB#;?5_Fx.XC#-;J}8HmtciBQJ,>#+k(~C(PZPbKG-Q_yqUi9Cu^s`kR5dO$Ys'`|0]&87n/1R1_qt[pl9PZwF=4	d^`^]3|D 3c2@T_E%*o=te.L4V6yY:u/^m!u3G1<Q5lxV5PgEK6+GZCOtpLEYD!;YaN?QVUohxJ5`-J6%n[jT&>->E }z!}&6<]L[I!_B ]7-[B'gkK(}zwn:=x5|.COo7|S<a3C5-Mjycz:;7}~5YEM4|b4=,R]k4P7o W980=gQRe^}VYB|x9RmvZf-(A?6))PpIc]m:c:E9WN273W	XC =xvd?<uEZ^U[k-w;t88}ql[Y[>7|mG/{IC3%.!Hp&#ob%?QUCEvMsYjDiGKPk;ZaD2]*=lYMW~?)|JX	c&)RiL8lv<BF4g`!z2AT~5]k(P>&f6vo[ XY6zmDm-GHV?>i8P~N6hk2Q{GaxH:- )?==.<0,K:QNaqp	(1vxSo;!zCL4qLT{{JF[6z.p>mazgd_; m>m0MS4xiVLj,aYvDar!T5Ydr%k0SQ[4$D=[<4<q!}:w;iJN1[.WY5O4BJ3@*p,Ui!|<e[]JV|Ri/LnUI:3+T+^jQs3hr	tm=e!77~aUOai[fE1-!Cpm!U2X0y:!4Qr*W7a5,~F7`4#nv^Ln5?)XxWHDRO50m]VGtZD&QZU^w_DB	UA*>F*nN#6w(0]Ic%4K0sv2{,Zv4m]z.`f(7KD?6ayCe.f	F4v(q=+n=aX7O}{x~^CCo+DKs#AH0Iw7^bWBTjNOoE6Ocm&+N<d+X ,3roVY6Va{C>.Srzs,CK?4f7CJv;7bH	B<@Mhm@m3pBo*/Geu8`whZclIu:hH,[/6ab&2TYA&qloZ=4LY/ l)$r.7Y+0>WQ|9K6[!bhF4nl4d b){7b{]]S^Mh1YSr!#X7V7N!7?Q;P<vp5w#,WZD(Ab;~MwKMoX=M35!CLUSS!SBDP8e<K@/M(),GfUYbuI%:cc$;Ps,%SW-?W^,xujLBaHh>gAlfh!9Q[|'%iIWF_pkAHi&im.r_Ib3Pe=/cy.dIlj8Y|H:4*&w=lAH+dW4	Ak`R6Gk[cK,,(bl2m8~`Q;5X8_UhSslLHF-Iy		id1MV^Mn-ipI+(;>5',vUj c|xYX#Y6ZQv~%TflHmwSXO[[Tgsxc]:R]`^Zs>|L`:VWaQF~YFt<R-<:,l^ZrPP3WYx;93u|0<+P:9N#K!c6u/;C3+	!4 65M4h/5fYH	1n-<4pz]TNa;(ni^A5c*u>j{!VIA[@oGF^,PPFE@{4~<Qu25<5AM	LN_{nz&	gR:-FA3vC3L0[5OgxHXNU,2C+YI!B)MoXJ}>:'1D~3HD	WR}@x(Ndj?*&C+~<Z?[nkh7=}M:>#$#w3WlyT-vTc3)J!3kvv'ogI%+p+-U89Y45wM1uZspnXfa)Wlh.;Y Uf`F}{Vv?&F1:?{3/qKTa&LQ^AgCN t9JCwDSlR>?EQ8/WZSG`Ry6PCdxPKD+lB:,DlFHK[#JEk{wR.v	Hpb<M2H,bJ+TG4pzwq=#0|<v'}IWX)$,,>8htLa()/h1-5r^4i)	[s*UW@3K6Wg|%L,afQp?in|<7s$^X8?Ky}E[c	#:Gu_O$Lv:- aK~acd0$N?jD5g6k/!zZ/~:F/0fPa^Jya$q@aRV[&YPit/R*?Vn5m6$wvV7Su!6Q6t]-oUBT(~q}[-?r]`w[64~+'X7;MwSrHL`8HB>M0V,t`VEE-a<(5k)[n>4!MdWQvh(n8x1Tc:m>/~GJnhW0!XZ&_%Z;7yHL5Z=xH.=!~?sk	KW'{xU^,IE(#zBYmFuSiUJY/FT($.fjPvdB7Uw7;25Ks3D]5Z5[C&xF:VoNAR9$R|anAx:H%?iny7jY	NS5oWE-Quz5r0I`cQ%^d&xi C'UmV$`$*<]FGNH%w>:PbYzAi.e*3j4/<tG|j;Fx')L]DdB J]3Mj1)MsgZ2N/S.6^?=Kj1yD&#5eU28O2@DjcI2sQ!q%!W..Jb{?QD-P6g=}OT/8$7 JfMUP=a?Z^VfElju9-gV'b*v(pcm#c&-AFv$.-A{B?~]v 2 PjCZf/D<!~K%F|tp]]SNMV.G1z0-N4`bR-QZ-*/*tn#em?Fb,(8D[{Yxcq.DKOI8%u#w%X75q)cq]N'}D#h;A9HAhiA!sRBL[0NKvQm=`]tJy [S'[:+;EC.S06@K;/`Go5CsBC/Az*khHG[$]evF&?;|m?%18%@0I8 P'gN/_h'Qd?RHzb6CCwI%NY!b)T2WU~}:6s~~=CW_Z$j>jX~)+2Gd,4'/GDyJN1X!(d@gG[%Y`c[SLOfna/c+ph-1j}`=2;c@&7;h+u,4z/XFko}7C?0cB[S+!qbaOSWs>VFXT(Z.fBd!gh-9`(>#gP(.8^8)n/?pN|>V'Ns?yV87jf)B'zQta8)Da@N8S>th!h}F{1HLp#:D`7#+uEUbD<k0R^K i/M&s&B:JIWpj7E<8S&>~y:y0&U-Uv)$)yx 4H9FKk;c	L9Iu6nr,	}	9JMgX8N(R^wO ?|{CB_xj0?}gy,_|/1Y	| h[kzjy*WDbwYIkG uDA>Az%d*z^{ND$3Ml}P)WA p!R+tWfF}0Rb{W=7?1w]BL[ZA:y(tKS?S ~N	}.<kn2g?~>P>u3|A&H7%!7Y6FNC|BD%]6FoAu3sCUQDrriKbw|a7R-E(R	KP7a~58mI!2MNVkNvtqJ E^E*)d/19C,;X)1IT,M0+'Y?I|9C8oXk.Q|BgC	F+-Y;80WS]NT#g`swL+7w.OHe&R4Qp'F[>7Ng3'5[y	gnWX0!sNMLoj/(_HlGm)?|QaT$KTx9g:0[&-4P?e;b;=%O.)O*Sk?T36@%@I12JY.E,_hmU (XKPz0#P4+)kyX:7Zj)]oOY%kWIw&[U.	X87P	OLSiQq+|+}!H5W<0,XrVU]M7aDk`/B_BFeu%mem!]It,	,y:-_nuWI*LlT;_OWt:!]V+o *53T{V)U*F_9{&?bBr*c4v7a+4`AkZUTT89zO[57_y$mG%MPiqY?(4qQj,c1U?XDe3^xKVET`/;Pk)T`~MA^yb_xA:$dr/R]p4-^2)lgP{U15](W*6P?P1N}LP<OFi:FdG_j6Ra=7:~N{>cAN>DaI'L<,x!K/c@]avq_;g,s0ZjVIY* ,l6,Z<ow%DpBX$WizeS.ifQJvyw,&YzY$Aad7}XIK3-yg/;>iWen+_(Z9DMD~#zY_C7!7F8chAo]3[NU?)f$jQ!<Gdv,z,2O	T1z%r!A>9Bo8oCDN?GLYN~$BcB	'<g:ZC<!UQ!tBz0e}l*4>Vaz*A;dmVs[;'Ul_E;Ic%Laq*hS:o#sn	'R=VE9;T@NyOWuYdz.`BZ61u`$k];Z{-uQkT_{6'jFI5JV$4rTQl@1*wMY7#6YkIp!{ZW1,1&lW`Rmc};Pe[/g{KCXxZK^;5J=KlE]VR3LA*|$7K/!$sU't9^WHVvd;**pC?B9n[LgkU]B=Ooao-zpOE=4.[5/AcZ5tco_'S,_.* q{f.6PI[k]|ZHL	]JP{;U{C.=JO2w5?2(,zJ<R(?4wR.vk'-vx		:g(D-U#(*Lj93Y(krQrTy	xNA#:C1Zd+~?^koQASEUTr$@(v!>0QehdK	RI*a>7SEzC]Yv,$ y,^GKK@hY#!3vF/NK+(8d%4$ycLM/Y@*P[MjDp>(jE`R={)3$83Z	j$7PU U)Fw3#<P[sImbI#L<AxP;vK[ZxWU1TsJK~=c5F6Y!&	<V'?DkmmG]A#^D}`Q*:$xX<3G>`>e)*QfZ:qgHsD/M,gJ/y0luoRv-EPS.I']+1Tdf=	$O]_LoOG9o.;ql/t/k<;AUTNi3pN606Tl=^w;E8iFb/&rbddF&)sq^5eL&Y:2/5V6p(|F*O68;jU}JJB`Hv+VY)f@BXoZ@'iEV<@JWLb; },M[VCTIbr[9ivm'H:PYi`D:D:2~O-;M~Wd3oz!$'|[ZiXBnn*O._l>8Qs_<v:g8VGYU7_-FmEq38Ob6,9O{QHe!~fnKHeQ8:SU`M$jQ2M35}t6jyN6`*{#Ha8s%pL/eFZ1|'W9)ZL.OS5y,~u6;8XdQbgy5~o2;HZL;uTjc@WaSt/e$8X:9)n>#ibA%`,:-ZY}>^|)q1KfZNKi&2F_+NQr$d$N	.u7OTca}n+=v)j<BO66da9J_4@g>#tgv$_NkV>3,H^R>fn0& m'$&)=1kmgMFdB*|8a	&,wj{<98s/+Jb7*P;O&+	z{}?D+smLDm16H[C'87#zQQ*SN<`rTMdAZ-8}>5/,<<;3n54X	2SvFKgGYyy%>oBmO(h!A?ueo$sgvgsw7'v+DPKDJLZEn cZY~{|GZ4mp>agjd7scI[	{VIk@k{^'v>j*u	o[MB+?K6>GH6/vd	y`O`6 Ta,G?*6YCdk/y,e7B~L]'e#HkQQ4Z Ww,oj>04ijZ:f!60<*CUKMLfSK0LTkx)4gG`MZ_cKEI:3km	b0d1ibHkhx8sFmk?@Us8.8O*>9*pT=< y$RX(a/Z|k~'FkY:ZA)v@XN]3u@DwFl6+P-ShLaA50!(u(!:	mX:]<!uC G$J	~b97/JM9GjZT-EOn<x!r?kmNE`y{Yfh7Twr]c,?J[Qs		K#+[ZGFThu1{y	#sl?2hbixhud(28/5q,fGG1qw Hg_JCO`.U6&EK{^bW;d$W	RQz7VEI2rBn}LtOT{Rz$Jf_EF	3GU[`'URgfz~Z|	 QJL%{JA&5Xk9) d!R,@!KAdjvEYSQf3&n(#)Rg+8;zK5am~lz}!;wjN{h_uLKmJYiIm2SOJX)Z#O6/rFQJXAil_#^GE,IPwlI]',y.h&%xSs9Z>>1	Z={(%w=1X5Mx#@kvr&o*D'5.5sXY<'CoxBa:iB[+v?^^xJh/RS3d<,;sFD^V]bhoPPf=IfoHf52v)LZhl6j :0SJ)3_ZJ1F2=,j&i*T:l3RCiISH	MIPAv8*mt0rH<PFLBBk[Rlr*9L3*N4DN]!Oo:{&s._9= 1|vNN(kevFnIWg:QWn[sNA`@59jV>)m+&mV&aVAFL#>Dbe9fL)rg5B<F>B=	f//l/0V|/Gr?]Rc3V2ldRA(V+Fjbt	8}!	BtQ	#~C]>G-H{qi3ikqRV%5Ni.)bw	$s+.KD>EX B3s69;fAJaUu>i'Rp-9;e#yZK]mYd.wR4P>{lw998Eyanp{(/&.K)[ZBNN*uamz)9<MKM~F>%b;4R&O!3d4Y#`7(L|1]cWC.hu[|Bt6`w;BdRwlqHp?M^Zm7y`bh5xwwZoawy2v]cR`>L TmfnK	xuIZ?bSv;g	P7{5GL|{zFoe#)N(`Z`MJR j2>,':X[B8aJ!_q*/KBlx:H<]PnvSMGUTNZB:(=,9Ke5Yl[D_HSJRGr|qGl&&;Vk3*9k=n@7Hy^j2+jC~;[+%tn&8vu=o1fZ>?GR&<RI5	h84x$@_Q9|G<OkG2_bE~r{zD1zxK~I!u]J9=WJFk,DxFpU0N)uT2X!`xCZN-cI+;r]Wad!!FvVk9GV9L2~Pp9_&miqph191)8&XjRZ_ZSQO5P=XVGfkB5J_oBH4h5(*<S %Dcfk/jTJ|Q#r/aM*YU4P|#BP{2LKW0bb13(JoI?C76.T_~bUr,2OZL1T:)Gyj?B`Ir}4@5[8u&C|EkiN5*X;h#A%SKfz81I~5(lJs{3h*?F4ca=W?IhnaT{}+#680YD;ger8mXIF1:K_qFN&^kvjG%*'/)zqU}.W!9}R=mB$lt+Sse2n@g61SU6SztuC4@+M4?J}>u},6N2y+}]Fe7!7oUoYmx=K4$,II]^-qiZJ1IibPj	jiBUUoVr-@	I8I!z{Y3	w2Z?0FFs1R=3Q#	$x{[d9	7WBP'OntN{/^9qt2DU]bu!CzA-qj&p-vRD58[Sz@9F}bo~$&HC(bx%X^0PPQ&5$Eg_Z#7<h0|'2yeE_a_?S*7`u `uqA-7J]n1Xsa^<<!!7weh?^Z<UIsbD|S+uo7a._Y#=js	hFU@+^	fof^DYM<yV8pL6~4UHwS$ #r))XnGl	a@9deVeP='#dr]x`aZB{5WOQx7d#5Xhy[gADt(To=Av=~XU69cs<qI#T`{{$f	D9K5`[&FXKk4bB#?WA+zO5x6_=o&`#*7PWKhu^)t	<aXvwKl	VqBWuyH:^W|[y++'*.o~>0H)(0%U~ttRJo%Y{;~+?tdeqOE0(PX( @S%S*>k$?4:P* t+N4{Gey9`E~=q#9~}<EN,]WKgx	J@(iiqEnbT:(#}Ya#kV::i1[=n0_R5]U#9Xzo,OQWC=i_$3p(FQX9Q'l7F:M+r;~~mTy_7#<~za`l29''(t@*lu2$Ou6&opNJOZJFZ3xq'o Lf[<C|!1hzp(*sby&Bg6vsWbA,d:T8	jH`DTL'4N=)5x4_>J)c>PQF;h]{ZPO2&D!a.Vb-9*>fh8=Tmlw;@1:vSh+*	D-tcR!-}6^>l7tcM=?{05*2m}FNZW6,~!v015X#Z<:@ODgB ads+/R5hoSaRu#s9HC#H9^#{7Ww!c>4Co60TR&B+k]CQ.56H.~aCKMs}/p$Nol_^K8<ustvJP4F}yP)Ym7HU:fK@u;i^	nyZ`+UJJ6q>(2/]'!wSXGf~a6Za-/$9hhibBN#1N`-N@,y!:knOKAsT&k2J$:ZPK[IKZ5+a@Q.;UvBT4`Ivxo::L& ):|_PQwUCMDj40	L$b?G.UU;E>T|RO8w	jR18Urj2&:ai_8L/&Xb HN=:M;L^		a*O9L2h^EGn7ykI5t~8ccd1k`Va^jx$ct{V,};w{xQZDIv.4-W$#m^:N$>xPgfA3Z@^?0@I4Ib_qMEZPcSkUobz3&ONfLv=P}:m=IJ!N!bAfpU>C%)l'a	>i[%N*HI`(?j#,-Kq_$_|*2c/Ffa-	`wsRZmu{mbhB^#{TNt	)(Y	J0Ox	6{ze0Rkx^c*hI3!G*7JJf.~@HM<9x	84PoA__^NKYiWO'?G&ssUNRrUT<H/Ro,E@DJ[9R#u,n/m^,m-d/'fIeiG;1(d9p)nB2n's**.l7~NLVR+7~jl2vOx_HR1YX#8*{*{Y?TY@o]}OSMAk:+[s	d@ZJ'EQ?f9A&9x~QRD]ut^e>N S..B=QYG]O.1=x(mFVRt$X=e9[][+ /#)TtQtW`&Kc~T=&HokW?X[M%*t*HCVa@h8|Zcu>*IwW0;$!:%O(d=0N%ASW_!~[RJ#aVb<vJ+Dbhu)BDf?Ai%.Pw+4E8_sU/8wQSj7X%vM8*AD9D-]R4Ajs:Gg'+PF3fk^(E%H9$NK^ja!.<#4K30yvslHf4D/5v/rqQsG?bCIlXd87J4O3qO!F17u~v[(`/)	!k<@bQXZ}`zKokH3=0A1XARz^tJ	j{ ),},./Y!!EuI3;1a~wcVW^U9fr)=DCdw&nH|ITL}q]H@udAn/r5coNd?Jzpz1>/ Un!#$fJBJU9)Php>v=Z4!7+?#!@7btcm'	RYjZ?@/S[-0},&b	e%d*6LfO`$=#h_J^xkOz?$<p;K-/#~^%77rS?nHKxmOfw^Z08Hy5T po>U{{4l/z$E?z'BG_JpR9kFx{1,Ho	j	6Y^'B2TbY1,v[cz/2/wVA4o5;rc-2/bC{$%ZCZIu^LN<27%s	u|,`PZ*-:!Xl,f	F6;Y|H#fdW>['uVU_=)AtY(%%p]3	^a/V@2NUT,dXq~/'_Qun'uY;i8L~<[BJbaUScxk>,4Xr*M$eN<S~N.9#99B.;&|K+ff^2{,4c'Y-{btJ.t.obm2]#F%%n^gUxa]6A_U.AI~di/-8KoG=&<3P[YEf7Mp45K/y0AG.1 ZA=k5P3e#B?a+cH9]=5?@@xzrai(v0O<Y S5lZYQJ?^:_	Dwy>2}?lJY//JLvp5Qup.GAc5x/XMPI*Mj$ys-PT;t3kqD*k1'X#@jL{Q8	6jX|oz$qp<oK63^8|@u?x+G!x'biNs0~d%d%=BZ-MV`Xz?(CHk8PueC;,-zS3}6s>B_DOqRPBR<bM6RR8g^20X4}as<?}NS[KO4%()y/go@XA7'gi=9`5B^N]!Y6-o1A4h+fY,CMX3FX>;a_3ras6 JBJ5ge$pF}'w$$%1p6hU*m#?W;-Q&LB%%y_yIY	Q1>g$_Y4i6jY31NW#]mH9z`WRby8.V;@0Z	U^jMG>/C1c`YY8C-yjf8YgNeDY3 '_:T4-Y+5ZO>q?BC3= #S6X5&w(W~-*TyxyaidQJG)RD/sODzA*o/%2fSFRLg{h(l[x]_A[_arHPkis<4ASk)Kv8F5YLy*A.P^mO5>0,RQfR*&67/X[a^56E:>b~+5W;V{I|C/1]N'{cE+tgw@'Yd@K&AbwC}lq`n_|j((0$qg.8';:J2A8+JTu<;5uR7RC;q'0@`]=S#$	eBD2iwh=8poRS[qIjL*t5	9Oqy*5=>7KpN:*wmZnO2FdMGq%X*jGG3 by3* a4^Ib4eCV/sY|ST$i$PhqfBzw1QJeN[to3@|y#@:=+Mbmh$: %z>usXPs6vPQ|~b^-m2; ><Z^ 4sCM0'o@)$:8>W+K!H=)J.&s[T{<eBq+:+OG	0]wPirYT!h:@y;Yz;KN2<C^pCKDV[bg]zdi [:e*C4TmeMM:Fv]!5A1j%v)[sh	@b7Td_Oj1UAIxO `+qq4V[^X9=&U4e mKK8+hkO?jO{VIy4u|F$8Qd7		]FRUi$i	HKq[d_~ MA/wf>+0	>YAox7n`98}K[;_!#=C6].ajyza'G_/GL61jn<~zf]p*|IqoQ0FA1P;L=w>@2'[	] 	)|I`#fOY4CTUX R`6|5ZFtWZ]MA>Q%{86>l;*Qu2H*)M^ _vLqmF}6sNm/9t(kL%E,TBz5x(5d4lPT=9e6UG5,Q7Z]TWGzMTSCPHce}#Kv-|a6~	:1/~8wTdRIxR<nX>'x|#`'OAAZL9i4;',HGoYTy%=kH m>81$&^!M>P<kEsWD%er:U$j`><Cl}41EWD@*K76P?JG>weoEwk!)7HUh$($}L9fl`'N#V:]_M<qulaEUq-6S.:aCGWr|<vNR!E81Ex4a'm>*<c+w	_I5PCNaGVt *Tr58OM)lfYllU!rU,y`Aa*]=]d>=*:AZ]2>%aD 'V|ec=:;W9Z>ibBZdD@qiE3r		_Hh<Z[Gw`4$Nddae[%]*st9!W0xmoNIzB{?*{)Cs')*+,N^7UwiL&='W& K=F_#-e	C(Iyxy29E*Zx1DYf7nfz!sPO/pN%6OD|fc])lYxN &(9)MkW@C-O^xT]Y6C[0=r*W@_~oL_L1O;qtF@9A';L^cdgT;EoKIAg9}slG=Fm T~eCVse@85SqYuu8lPk.KgA)CE3n?(p1!MS|	gU:voyoa<'<'!/PG82q)E}]C6`9)9g2K|F)l757Nbx3FpoNq>vb4f	U.P(RF0n WR$aG Lz69=HHgl%kN)Gma@OY^a!>dW<Q-<1YV=GzEfW_wl4$2%7dl29'EFHu4aqW!H,)|ONac,I@Vc[E>F>%x59zK8~*O=x]Has~Ni`' mo7C#ptspTdM1HFcQ$'96Khw!=U.*J!65jlP:@[.*3sA$  ~?Y>8~@8cR*mx!~1d$ud5NYC66 ED;a}jWx!_dR0rIS$tMH`eV1PH>i3Ev7C=Lm	rI9wExoZj(FBJZ@|Etoba[Ks^p=dbQETyFJuG 4X-KUTZWWV,rs&Rc,}Z[a1B3woQiu^{I(4?B;A@z8YCab4&Kh7]KS$Qc/AE'CVVCH!]kCD!ax'=]1*srw9T0`O0lEY1qgK5M_ihDXdAK~1!AIGd?U1D1G)!	mRDaC<W-HWHRWod,B'M k0~;c9/l]6i1O_cua_50z?;)%8;M',e]!~.w-l[`!C5OL,<c.05cNH9]0}q}^z--%fVn`!*.#xLetz;5o,or0Zt.aT*dTe}{A3p9 y<@eL9zpP7E8pz?O1R+SKN<j@UdxO3Q1t'DUC[vRLZ 7/7/F;Qd1d_V=C*7C@]5;Ps!]MqQvH?wx)P]A23@XIIX!O.L{PBMk+CU9[5='~GD^Dke6Bd$Xcd![({4(!FcB.2$,HW@@Y^Ld25dyfMa}Nf1`dJ}n:eG	uB2'kFZgO2F@Y4VPzKA6<;lG!9E,5ps	NY`lBZ&&A<IvJxl3<nN2LY`9p$d'Y@dh2n(f0tp^|U lh/:CSl/CNO*#B$RR,cRTUBi{|3s>DYz_{f,uaq$9vx|f:_'z]=q#M~}OT?ULFS	G1_jZ~@~}U&ik _CPJEm=BYWa?[UgmLXTCL-<a&p$Hc	:FEd,C)i{LPrRY,c7*Sa3dGX1oI8&b.FqM<(1P=-:06]IA0_EhBV0[6&'EtGU'G2N^;Ad&4ae!@GOb@5:r~;BlR?gS]sC}9t@p6jH+	.J[IH4{0/C'6SKL^)8a?E]Z[i74Y!.&'v*'1tL#bS6^34L:Z3(/2xNHQ4/}W!jMQ_0r,@4=]q|;sl_]@$NIT,1u*DRsO=(VM;@+!623';Z&B+ckA{b*][<bWi=:Kk[-N{SK2Qv1WpDMC14GKtdO?K.${%&P_8Wj[sQj u'SE|?DlU1c?==v_fNEJPG74(DSjx Sz	.Ai}4WKxS|&w<'qWQ1%$H] )~*8%4/D2'iY}~$NPKswZoNSO 2z=Jo^4o.WNmew%%X#@KZ$aRY.n!TLfltcnh<NUHtAY5I33s$%T1FZr A{xL29[b&L%(gLU?NEpd/el=5c	`bi%5&jkOIW`3_Zg-lldH7m/Aak][K!#WRofDFN7s58G^kZ]/@>JqC2,4If*@Qq7UsY#F;(5El@zl`u+/l@>EJe	Z9$QLTc1P&61DPn^Pz4[(lP/9&nYMZAtFA`lzy>FF	%`*:*92B`L4	M<~&-T)dmxaX6uYu=p& *EB^0x@96 '*{Nw>1P(kQ-C3:B|.IrG$O&MD&v+#6	FVJ2Xh	E@gAZ!zY3.RLI9'=jjDT1<@&0dwW&)IJqK{	0Jlw ;s+bfm=>PLG1OsIiGvyViB`_KsgQtP5u*=I@rlTF!#wXUap@@	Z`#<T|7Y	3r[6|N]0!U/:Gb0tf6vY]k+6*TrO,g=uxoWNAa!Hqy$aI4`R@OZVOf`2#O>|v7sB3?9rU.s@a0~e/PUhBV#T*i5s{T_J %|OzZ/D/LeRuIe&o?JlLlS*.s9t`q	:7a~F^'6G*Y(|U6,MR3r'o6l&HxkKUj-	URV?}9x&,B8D<udMZgbY={(4p&O>ROAN)rj,^-C4y;ee|<2)V8B4`7g1,Ty^_j5}C4YxT:6I>|ET41 /B NnA]6D}:M+SDf4]=9HMgoaF$VYT_a.l^#`v`}0 }N5	w|H4ml?*w1yj6N2FPAVU2.uTUw)aY(0A-9AHfS'K/!&g#/UK0mDDe,o$Vwf}G,!j$)ZS'4J;*J<	X?./A/yJ:>)J/MA~~W?Y.KrT|0Pr{E,FvIM03Rf_=xx$BX]8a#.4Py	XG3_=S&Q'Q?lOiSInlTZw*|Oyo*b&bf3#yPlYU>2SlfzM[[btaO(ZydKt>u^	8le>2,mFY6e>N2JZ+ S3wc,7KT05D<Gf*11Ui9@VaCp`Y}e)noRs}U#'.jI&qb-v'/cF*NBFFz1LEz(>{lJ$jL-^BXXZ@BmFqj&op#]8H }8HR_LwKG3VT1`}}:TqS,]YeKbzW|4[1Ncu]CEggM^_LjPn6i#+URJWtG&cdZY|pg/{0-R;J%Dd;c{)ed9&p'5x]<7H&oA;eBcIi`!o3PBs,RF-axay)	]G2VvK%wKpEh5'FW7V06EtCV96SKADCPfS/~zn?FbOSh<E5NM&!ldcw?iQ1+.wV;k&v(C{c<9sG&>CCc)$NwCPH1jn$(W]3`W>r.HdeB[D3@lbUo7<[mE3B9fYFUM${z:/slD_dK.	=Xc~}:LHxm('$6(XF6RW#b A*8 ;ZDMT8(	'*~Xs6`N0^qM-f6=!mg21_pn06*2Jl@A?xdvJKYD	^}qA!.87ve2QR9 wTNo6kRp]1bJq[f4FW)i=i/SD0'L1cP#D'iGZe/+j=}x24Cg5T~_p_CK8UTQP=4F7+eeP#SyR7n$)k@Fmu/caF0w_Q?J(H5561rb;dC?v9[LNA]w*A!YGP'S6HN8v:kde1bGcf9D~eVZDdm=xF:hq&|>7hDTc8~96DdIx%%wF>jY;%<*D8|<W/BE+xiiD9l](04wsR<,+a)g+bo	:0_H/w	xMr~BD:O+dxl<vk5Zl>R]?,	47IVXqJsd#^*9ZYvSq;8W4]v>P=.c1z7M0'I%C_kRY!eO2SNddhg.'Zf%kO)&&SmC]Q%fI #z9lf1rRm5*X%G 66-07$Jg%9VRT'd$'xFiUtx,Uc@VYg?M;}M8/g5L7T,%'2#$GD1{{=+b^%RAiK,Bf]Kx$ OG>GiEz@3h/z9XIsu))I%CUD4WANx=;~wZLL+')%f,cLgHF/aG*Ak!/iWdxZj|g+_4H6X;2vj0V`x6S'3RHPgsQ^x'fvAC_*I2ZSK,l% Q{BpCo1@%CX#{v>NG#Swi|,;l</pYu*3zh~;tTDH#<.-NtVqHu*J-p<%=l=yK!jCe	_(i-.2|gjP<	(8#+E-/|@zE1gG/`3TkT;FTT}!-]LVhK%|.>`rAu/]9XD^cz)[2U{Ns25#!9~`F0Hz@w@rC*vU81uE{Dqg+h2k[79g^0tG3Oe}IH<xH$^[_+d'Np!uIPCw<Ao+6o:$?g}$fd?!vju2s2n8J~y]Y3Pw4>)L[|8[tNkc	d>BC~KrBCl<p Rc8/@jR{$|fiL^D#=PQ/rHu]DGXII(W:HU}VxS*o&?a`C`-Vd?azx<;;:!Z004{EQB,r0H'pSf!Cet.]G@mMUHnOb'bx7OmFf_-,m+n}=brFx%9q>F#&v^j:|7pi+FEv0 i`3`3^?yE>(G xb8BY3X{ v6Wvi&dOzkK$ZS5crUPvgn]Dms)F>NuGOP6ONrB0 7hkpfLF,Wtw`ksEdO:visB'fUACc-]f>9o$09i@j+vVG$j8BisveN	@SA?=|m0 y,8[	*&S#.B.p%xi#.${+ND'67Ah$'4K-_Ib#JMA1'i5MLgP}L>%pcB	.H,Hv&6|H|>iUE9^K8=$T/*	,_8a 4S#Hfv/./5K&LcPHvOYM#f0@9KDdq[f{=@=IZc7stwO!Q5z08j=$a	#[oGxjDjk *b^HLcE[_Z,f)KS8E`4 qj#P>~r'RYjX7%4fC=f(d'$q`;t*-OavapwYa5=&q!C8Cn+Z--1X9(R[esoZ~ufiQ7_4SZnV%bRdK4lG 3t3h !XjJ;`<{D0t8LL1^Z[o2 F.?cK(OI[cgA[NvL+yQo%U6Rw$uHQ,L205wRc#_e$^1.9foSE7`^b)9hVNN*~kuLV,IG2a$un-4A/L?E.3q[ejdQ'gL$EEE6onZ#'g!^%@s+{_RI?3fl^By~TDXHpFK.af<M6DHy<E| 1H69KI(8}WtrOZJHGe;*TO(<]o0F!7T|U8qGL#L-B-L?KX%v-a[[*!8r=9B'RbcDyH!@@':0Q5S.O/FY`?)NNVD%G!#<>G@$dNir)O6g+>WDDBG'LWpu<	_;	a2q*P'M}|zO?Qv}hLn`#[QSl#`J)J 4HH	pl2uQ<>&[c XWIXDoRzj[P1v, 9xv:QMAEJ-7n{aSW_K.;7.-:wRdmc-(L/FXi89Q];(}wKT1U_jG!@@pFa(ITxGWe/RRwZE>^k0Q[@4Xr*&5F[xpgd^&Jj|>}6odX5KP[`.6ve7EsUC? E@S^O?M !Rs#^(Mp'&w8VcE]{8((fKEx5CZZ.We9GjQ{y=6|C!re/zTZqlhx7?vh/$7mhl*[Y$^zAIdv+'*I5a;%%(5g:4hmCfmTygJ},@._C)U/88epS8hnL_PfhCVY8-PFLlUs;C)6<&<ur;h<9/cZ9%Q!rqk]-}Kh5Je?66lUF$Xgq_,'Tw%@Dmp!qLF4`}4[L-	UsI-`OwE'aV6<cPjk}0!y=lw{5ei}gH1'./jC<&rB=P@3F;cD9u!YB]9ZgkjI=>o$l$8LjW9Kx1P?JH?>Eq6)q;5.voH>J.r^aOvA&t,cg>+o-;xv7.Q=Tb5m/BsH'7PV KYe[&lk>%`$|	b9nN41/+n_,%]b<^Oe.1<#3RfC/Qij!PH!6XFrS|lS?T+qv)cE7ON-D+yu#*bT9.'tJy#!l?W9a NZ!^#{O0_=H}g;:WfQPiD_?GLZ; 4L=<z#$i{c)'GCf01B92:~L*n6@sAw0St(1%I.5_YyoJiBXKmGM1YLYrMTv]YGX_g'.:Xk 'WV)p+U;DLfe7s]G|q1-?l/1uw@n65Mn'n>chT83(t;W~F?'{8}vUR,kyvldGWAYy%R-;>V;6[7Lkd_x:@rMyM*QqVn6g%JwV(~IBz60wYs/',J8ZZO0B?hS'%AZ$b[M4`Y4OX[_UV]&B`J:DO!^J[uacCD!%r,eZ5L6h6y}$TQ;6|v>n.{$*sF9=V':1WvpJG=3+eg0v9W7LHJOa;|4C#@=]Ie)x[m{YnsNxmB]hCR5DmD?=Hf~<c$HZnYi$AlYqn6&}-..JH3x9)J~*9]b^p|<)K5+7F PO;=$E+$847uE`fM2Jmt*;5MQR)( n`V9UUpA*LxRh>&#]2Q7o#K/@LsF5N=z<?N8fpc#JwT]	t	O/v*tQw@SNco>:(1_tHfFN0_pTv!Fs6:M$~9`x9p6>/Gj[~94~RUFe(=!<`XY7RAPE&)C>=<_ 7!GnW#;H']]B%bm	|x*Uf.:7 %o!~^C	z.7Z#6XkJL;v=HO4dG}VOB#Jw#Zh0n~:T*?df%MIfRq]w[X.[wCUsvri}Yu._${>iN8YCFGXbe :X@T<qB[%x;Iy8O',cn!WjHYV[cq&%O*p}B;e,chItc[!V4r$L`y:yBGcEQ($=TC,_*$_t1kZ#U,5qb[aMd0^c|l2+NLmy(ZTYy`Ah0ixaO&_)TJ7!rAHL}C{~@nE68)EX5)`o'c38 ]Y>0b@3!V <&]Fa6  !#KH/^?Dl:wa?3nCh,[Y=S3k$ Tof1(:N{3~3IFRjPc{j~aqLP15XGQPz;?@@9qhdaL)5T,Y?e{0X/;$cp/'T	M3.[h3IxNNv`bwjtH66Sx[maK&qv}Fu^WW[9<nYH~shy&[70O# k608dk*bJlY	ujsy^N&QL7wZY~yJ.g@#s$j|( ?''v$u<0ZGCB{(6!S)C`OEB	X57-;CUwQ1Zk8SxZ.*cGIKKdPPBNXJdP)-Q:pVGqO1qRi1nSUNdA):*KL1BF5T#t{y3,RY<W@Vf%p3w>]Dqs0W6. 8V77M5|W	V^&[{RZH>[32>FgS]RV1`S%[5U)/%|$G@^0iqV&s3o)ac;8QKI0Zs5;I4dF>`@.t~eG3W#zI6`04K*Viu,.*1%%;Y{is?q!N=Qix;mx@NH=]%zlwLNAANXtc5$@?k^?m'AoJy(]En;$m@3.vU(GBp3eex*/m_%B%}A=^g(XA%RcVNd/A3Wc-7RR$K!!'r3I{OExK% 74=V`p<L]y`gbg1 k7$^$2Gs]R[851uTr;SUL%?b*qYMc$iFvrtEvAV(&LG&[AQpkF	#%kWZ5>wdo_C#hE=*/`mD2)O,iG	kF&7TmGq,S]eh}Q[s$|	/gaynsy+>upH97FMD@V+dGdzWi~Mc+!nogdZu-Wt/,	$}EV:NoHE,'91~be%2:z`9%y(M:G;(8E,R;c?8W4)|Eje{m]}H=/npAHXCx  ayW-*D5w8>,i=F[;<&j-,a.8k86Rke(57fM%^j5s{6bk$Pa	:v8XAkasDwPaW1NF&zw?h(3b8f5	L,xenWZ!xro,x8l<KSL4>nS-/;	?M=WG|C`o/A}&bKv0BL-)zPV{K4Uh/;vIIU2)/'9aI?nAB~Li*o-0W/Lg<eVuf2X P'NG<.4!Uu&-AsaZToKL]NT>oM<{V!n.<L:?J6V}<AG=8%C(<wty4E3(Ab0;;%TrBhM33-&`t[{97%QUFu[>y:;aB0>y-Ujg5bTPt|/c?G[+|K[|L:u!gaZv=0im2(tudoa/I--UX~|JAPR6zQeeWEB/2>1{KA5%Y,L=2&O(qvQg^rM[o[@PT6?kDb2rO<8J]rnA1S-wvjcn#!U1@:>6:1)N1Q/D1#QbG#bh>VN9#c#&*UX;ZDPzN~QeI:J//Ds:|MP'l[Px;&?-F)imo$R=||rg XHL_H]/}-XW_`=u.[aBRhA$(fm;B0Qo|l'7u>'o5i(N`.p(}pUeS0cxj8yHGi.05$8IHtc'4iKE@{	:F!Cr# '6?h>`	>h.F<1,4`>0L[r*^	@=2'zm1~![ rx&auD.`)E1=Fd^	p~DE?QS 4&<Y 6n@g:l'c>x XSi`K00Z*[T-HO}H`4/6X&I#`-mhr;g#:5?dFgx	1fDrr>t4da?{LS<bJI;R`q_J|,b/)C~MfS.Y%CQ7%cgj@NhP9zRg5zX$iR(`|HPs%8Lnkh4)Dx):MDSc*AyS1OH|eYj,LXrSycfYr4Tl[V455V3MZd_T%1y-S.u-fJ #BNWRG<,'uv:P0Giq&q#Ns:nhVs[9Y.Q'm.gam<E2cM)ByAvtgBVdHP=(OV{HQYI@]7xnA]~QG)Yz,HinwaYDxt@m9-cK'%DH$V2L0jv[/#T/'DL:Ge=SgR0oG=8{X^v vZw+V;'wSZ&	1DMH0JL')>V]1:zc%Pah-eUO@(1E37uu$Q-R0'p8'.Z9=Rl;tKAK7OUks|8	?/@pZ%Iyd{c&8qC@X!Z4!R	T,3va)=L=JdW <qWA1c2Y(8ZGX^UKXj@q:#dD7AISRceKJj<I|10hA.$1/:,D1bRw6amQEgcPxDakb>-@=s?$K F9?b$'~wQ`PR4[6y(cs.6x f-_.[<pw`cBSFsDt eLqm;4	}FTA?-;5'ggq1E4_a_8G>$mi)V]c`^bE1lB'Y b99o1d+l^d(//'{=e[[A}B_QESOQT]LnXU@##_y3,A^f^*k%|#6nu_@!B@-@r*hn1D.D{eZU2?ND'og-[6utcV-oZ6!MpAg%{QyOK`9kEdXW3[*{K=T9Ra+U4kvh+2!r8q.Ph}C3!=Y3o? sPn5iXtR#-wnB&) O(uu^ebQop-}`MH)FiBMnSWOB	 _		1#<~LSN_Km|+N6q%tVQc*B''KXa!@+cj}SA2'W9N]b#H 7x*9IB&=HM[jXJt$(JeZ|,cJO(%hK;Q!tS - J[wK$A[kSc~g:k_*L4r1(kAMy|YdZvEq+)lpeUW06r^Y>_9?~w!|;O~9UxR$Mt49qgB&Cdz|y>W{Lar0 H# q<|SYdRgB}'IX(C7ArIDF3Cg*~#;@ (%FVv#Gj%&|5'by?#pNp 63 #6q>[0Kq!90Sj6@'S+N2x'2ENVhLWj{9xN#m`!v4HW#[SW7:^PULd9(Oax.&xG(f!Q4ar yo}<v3r6;iF)]||Nt_k*?ix8/ dSU`+_w#n3u1Gg<k	W(|h?RK)=(OS6M-N%{x81UFrOb|QP@kD@+D|M+q:.'B*<X_:@zd7S_%f:%>!>aWLVhx1U|lq~O^5bO{N+[3q$G1gTE}Zbby|I4W[~FD&CophSQDt*	&{8@k1IzTdm=[(;Wc)}L,<E[]Hn87$@H<P$[/^D~r3a}w:t>Pg6^b5xJdwR[oS>rCGGDR' 5<:ZMU0!48< CH@8?vUl-bdYoBJ=;Av!:gqkB;GY7S`!=-8!l}M9)I{.;,}u-=zNN^6bhDrSK^m4gq*89MK,0,A &ZEEQ/ef{}zIrwu*wIFX{3vXqbny#ume&n-ZAJKR^% )/UadzG*	>I'LK6(VvNt`gxA[F*&`jbr9:WBq:|6%ObEsR/J;'t%YJL}'snnI8F(`,%R&;0TeiPyd{`&1(W6.-@0'm&9D~	} WWV|,w4zX/G77D..m9WDn6q|;%W'efC'=#4T)sW6d+VSICmxVUsQ9uD4nH]3blC8+D4J;//Dzx7/jN`IxD;v037IGfBi-UfH>Cw~-&Sec2%q2p45%$?	o1*(GQ ?1LaSET#}'/&L8p(BN`ME5^?UFy`!(wLtu57j+V/Q+/O};nLITE!g/(FSmG[OL&}6^pwrWFQ</jCCYX?Z:mGB='N:r<6KHK'Uv9;jf.JG@w)2vbH))c;	f	d' +[0&]iN (D.6v*?%ORsc_r^1Zam&6)#{U%Vc89{_6[u	/#a_IxWDLRyA;6Nqv0,U8ognEJJMo<4U+#HXgl64P{Aliv=#@6_AB'hp`JZ8FJ<(JU;8U~0Q;ar@nl!@rh>W__{G0Q'^AqLYmx]1	&uqUb+3h)q2S._E%w`~Oo^&g-C`Y30L64ES`t1TsV5(aujnPT:[h+5Dy^'V{G|}`'LKKy)IqmEGz0'O5!^taKP`EXM!S6Z~2Y][.Iq=%:DMU%u:P0F=k#Q}Cp,1Aw%)P3;c|Xhy4vACHg3E_C@2lyZ6Y}Ep	#KQd}OIaIO' =w9%Qd5!?8=X2F!OF7464bMpTd Fdz*ZUuAA`:=39/c@[`Zka7#4.]I(Px&L`Q<3w4>%JmS|G:7J]>e1270`j~2SBZPN+U#:z!;Lh+vWsu;|cV</h(4O.udlhq8I	fx:c	_c<!@<T	X|rAXCmT|pQ/xUT;}#Lk6a',tJ1?$UX{F;FJ(t!!S!zxb+gYu%0 EaAUy;Zt|.(S6vVJTXYhiXnP:31^(=	@^PQE_.tv?)qH3I7TH?qncG@-j%JTB*#T6FwI+xa11?U41(5xLQF;}H(%zZ&GD`^IPA<k.6x3C{OwcQLcKD+GvDWyj*6JOb TyqXOFLK~d,bx	k	bt-2*W<Vm&92.L?]N4dk+.[d<v5R/m3<NM%IKYXTS2SLE}DYt4?kVQO)M0syt^HYGP	[=aAGL-@T`ci3>*S< (13#}2?Ej *?z6n-7F/rmPp,'vH/R=$ B]Xe;%vGYBWyq4[d9[-Z*IfAJO=#7m((#-rl9(RPWjc'D~o3 ghl#FRsELAfNxfd-q'f`AGQLVgYESn %CQ0fdNHkMBEE1*{BC8va]c(XO3aH`~/{/3'(`(a#<9P>6=-zbr_&~Yw#VHA[7xykO?sXYA%]57@Je#Z	}$C57ISYE.Z RwLY81zq7kagSoC|}!M7zPh2_Gox}H^vX2:/ye{A9pp$QVE<d&G5G:.tRluI)XM}cMDz+~,`c3CNFZCI.CHxo&$aLZ@*LxlPb*m%dVrxJ2O79 vk:G_	R*<$us=2c-RAre`	R?<Gl%Z[.uO&]2bqsEy#[L!.fIBr>Bi]c>pq0|Fj,tP>VAJjBz-`@Qc]vsx;<W@;h*|7yo5$>?_]q9kGi4578qpl*kYS~3P,VUL=o6**/S	w_U }N<%%6'{B8z7B_%6Rg	op9#0(=0pIL%qsT`h)',;s|_4lcL92Xg#/scyxd1.7kSk~H5S'G6dJs~HGQQ!UjV[.8P9$}O*xU.$Nx	Eh5K	zzt><,t9_~Dr[)2Z 7l9botWJ,X[._@o-*/&?n^I,xhx'nSF=C8_: Jg%Q{lO$G(Y6,M/zk{(s3V^'avJ)cgFb+L5z~HZ|:<T;Mh]UB?Az[c8jt5&O]<':]k	 +*tGI=&15]`8SlWG4~C5b4%fk	3eEeHC==^uaS1{Y%6P<=UW2Ujcr)}{45ANGEH'rfe%O/WZXHz=@Ex`uRq8OIR,AfV1{$ut:G6SUZLo/o,1jK-|{T$7jX#T+$xq-]^l7&mPom6e	?X,(nn'}ea`5!Z}GeMlG0RG<g)F-6]bh^S	{z>m3PKNMUqWi_!f33Kv@*vlnX=5[ul&tD?JDx%aKK<qC;giX)3QB>xK8bodPL~XMBV^+U1!.14$K;<un/e`z#;<b?#4N5[S<^b${GC;Q/H':1f,iV~tMVOHh9^8V[T<rXr$#/ SYP`P.T=UeSb	aDpChZ~o`?9`uZ =Y/_H6m,[8R&qxIeJ;))/71lOiJ'jyzrB@sPfyX/b6=>ev$aZ1Ma^/O$}a9yc)`p^s;4b61FM%Nr 4G}Yd;r.B1c MMPMEm3DC9t.]e5_Tit1gJmz!?0SOpR^}s=~qCK(spE;UuNg$7doS_Z+TiJR_L;9>P@m`7a}IL5({258<QUxV]bRnU*j(CHcI_[:ILIR#(h	_UI+K:$)#Hj;.CJ.P!T!3-x:[ :0j*Oa!p-(,-le:k@ikNWKB`h(		u@,K/^B+iMBKe=T==B1h!PZXyrWrjjke.uYVE|bIKX6BHaPB0Pt~gO.>]42ct(bR7	u6@4SL)	9.^vU']OCz5jWQEv>-2Q)Z3`wd0YopUN [DSIB:?=O=D=H*9TrPFNh0gkHe}T(^C|s!+9+rE{BhY yKP*=E|9LlYY9#/=n}<[?vIjx0Z^jvA]sb5n=2( z]N0e>?CQFgHRHwa|AuFzNm-uA/iG|xFO4{>6>6@lWZd)$>JCp$Z,*ID02db2sQ?[tMMQy/3!~	R9fN}01LIgsJ#XGG[,>rAY&+uwQNaQJtkn3,<Q@E!dBFiws~EcvM!y1s2BKAl;ZHyX&,G@gc'$`d<wnl;@u<r~>GQi9c0$vrdB9-0z%6:.S}Zl:4Ely>G/tE9Mop>RR5?c2*JYzY)b1n>&7-#G/jIO[9Yd9wbFD]%RWGL.JsJST.p(bX;,e{9i.:F)J6M;LF`$q:$TC@rwE		eQ;|A.Wb5KXx=G>H1G`G(%1}<y#P8Sqy-gq0;@4;4^7bjKsOh]%^`T<aHr);r4KM;4O(kP>66&moKMLmL#swR-?bV&nj6/ZK;y]Us*$@z7?d8oM}&9OdH@PL?%W%!gGsJUfrdp8o[V)^OZ(v!,cD{U13	1a*A	X#w-0/d<*g4[s@I&WM'9#Lay$%HFQeA`^wrk6U.Hz)+8LMB;WZ<`^P:{!^#WiT`QEs&m3mBa9L*0mLuZ+-WE%W<rj5^.'0y*31	L+5B&H{Kg%C%e8RJT#(nqNVX(?KN(AKZsYbJ^%MqWL1NTbUWqdkrt4C&Ne~QCeVG&MP6[#U9y_qK;Q2D(<b6j>N1_<l})4'p&h4]#8><O8ss6=IdK>uq+T`~vdzor<7;!W2;Jp!BRMF':{Zv(pJSq.r|'zcAiKfR0?FVIT|CT>z!dM(LZ%cx'x?Iv&cg2<xw1e8/^9ZvgA&MUkg86(j6G A~PrSYS8rzI%x);o_eS-#;)y)ond-*0L#l2rR	x/bf>89:E,lTxz_C&Ce)|	M&'-z99!xa!z 2,X7|RQ18iN;s8<=[(RZzGy_sH4s-1^t!G	=0}`L8O_lf8BgV%B`@RM<H4d(;8v(mb-B&fbT(uX4m$zf!G:~J$G1$zuTW{`}ZtX3CJ:zUg9;=bR5@35[Dz<wFt$rdIwtH.h1C;~rAl^:[`.nSF_MJ*8NM%^Kj}y25	'ZHn8{jQVkPSVF:o7E.+X(0HJNW]5'q7$_=N(H(&wz_	%G`3-!mTDn7r&YN!`Yk+]`&EcvN@ox]cO1%u-o&8ACJ<XH|NP	L|Dq k1,*9Bt,{nBAvTB;I4;X}&Xc#5{2D}4GH	TGwFLXH}tU~3^)YK ,<)@2Xb]8'=]#(Qy*X><'5tP!J4`G`UInX7?/cv~%kf]C1yaj60Xf]_4(-7VRPhY`h6C9Td/9tV6Q$T *=Z.F0;:)j,`t!`|~~LAYp@FU O/nV$^	]'a4<.=FK@xMRJxlAN0#~!R6]F(cn<[8n%_jE.:'w36*[mhFg1m9e`CwHNwRFo,VP|}7)Ih^~G(u?T'z]h^E;S hy0Dw*!+:P.e1hjsA=L)YmB&P;u{^h0,V%vU*k>!d%T)|Xo.+i^c^G9=}~4#1$t>7jvmzqj-TL>,mp	^OsXFQT*BqO&>:`QACH0U+YeA6eTF2}v<tjmYZ!2o%C+sbV8i<OsM=xTd9A]QC0W6[ZVYBd1AUs)W<Tg}E&C.=:L5];@u_-p^TDv17V0(]x_O97SI!)QK1Y5L6o[<,`DK?X]Ug|NsS:%h%q8h/J+JE=K$jPeb6^|G -.CR$ofb=X-(GicX[B]q%Gh,UjD[>!]wDYu&i{uOd*^Wz~B7[V-.!cv4U]t^)~B&*%$K7n,$(8L`dalH;_A	Iy?DP.&+CqFF;L7f0I/$qsfC*.L2)[/>X)vq^|l7&tuZ/XEiz!Ui;.HQ,Qiyf;$=8_$m0.<rZ%8piJ/CSYS#LX$=l(6{-!38Y{>K?2AeE?)YMv;	B+1~q)L105c@*'}D	B>.pA$zBB,;Wr$i?.Q[|'JVV^b,7xW7CeSfD1;r>Wcy_2J& %6lhuUih	`X{9U['Znf>izYdv(-W;MK+M@<Urt`$lCLPe,e9CLO:Ge6i(9.DnD0:>[ t9#z X|+u/QCQEqV^$0bMwfLR9>{60H5K|)1mC9PX!3]EFC	O3s=Jkuib`=nS{/==FIS-!M`=y=BkDQ^lnax~[nK5p%U?|f9<7tv)JIh%&>NsOMGWLruD%|~tH+zh0MjTTr9<DHz'7EuD@pc5;Fan)x/2}6Hy@{:sk$<[!;- OebXIpo??e?Y=.JNaCS+x	HHub$tDJ]uXU+v#yGPaWq dInF85>Vpz/' ?<}.=O'ZTG1u/G()Sa)Nu-{%{vN3T[e/wd<d;YP_$4#=A5Z<hndjHT.U2pi%8&=[xl'/q!Dw;;e$2w;D>v.7-0=u6BX]VAH} J6!I+~F+TU4&d!;Q?irDd#p&R7`x&^5:G| I]*0'{/a_QKX'-4ATa#jjmRF HgRb<607%GLz<:KD5DVY~RXd}9eMUX	SC>2BQ BC;Pz$1E246|N.^J^N.n5T /7,A*Fg$%kg8_U5KV6-B^5gRIIF xUa}IvZ1zYv>vi?g>5c`+60q=K0{q+izBQHCvPwf2;?o%q%cKN>#yqB$6GYJS`9Zgl_GKT4|R}1|ZUt%7`FyJt1^fS!rv'2DB1P_ G2+lqiHY	(x_z$c#Lq qUyJQPR<1}b5wNR8Djj'Yw=I'}_0s>L*,@hsZ`#j*z6z32P$dQu%'?mEqHAI,9_8-P(y~YJ$zWJf*0,%q;5IZMDiCF  N9B%reO'B63np9@{`I!TUd]S^@t..{D6Cx`50t:8$Mf0Yh#_^EpO-,@tBk0745?$t.	rDi$kF6_vd#1#wE#u[qAL5Ddz(Xeu[&+6SX8&QB8vejEnb#fLJ_$wB]VDNZC)hi IpRB`SnpV.t(aDN4~<Q.G}-Yd+],Kp6:@{;EQ(2@X>N4)34CE]`23G'cjpCMQEW|}&6j: M!yWO*nd0QZ@oyf<JG`A0:Z.Hfnl(m^-a.bOs)S|pGi@x|f=)? &H4s:lr6Kt;hLc`5:.	na@DP1G #;DHnYY9#J?aRENU{)9In4RWOG7QT9;>N2la?ap>'NR1yK?M1YT VE..GJP{{Ut64]e%R-;mGg0^.cDbBq8_B;2-MB0K7Nx,WVs$](ZTy3E@Q{s,dMLDUGleK$d4Qu0/Z->M)[udsNS#g5ONu65e%3DVB4^V	s){9%j,C&T6FpS'J3a&&	 ZsvgZ{Z>)U}v<YO?jmP4o*$ W4}.l_h9?HYTFS r$9A Q([uT^2XIVIO	jaEcJ''KU34CH	kfPE?jIlJZr	 :BG.v/{B+X~QreH|d2y_/$X[PaG9>'ZvjZ*#)YsudnLh1EA#W:IyrY~IY_J~y96 y7d#FKV?U_?~fmOR4p	2>#:U~O9+JIk =wcWME-B>}@{R>q .MB2fg,~B8hleG<%+j62..w$S*K@1Z-/D%kgZamcq# |i8=^FB@rqK<BqZiL'H~%7,=(36%6fIFk*Q3NBN^EZM0cngS_,RM.RKg;=k#<N[}~]WLKT%0|DRey` 8_J1UWag<7ciEk[dIi/}@=&/$j';	%f?&,E=&VFpT8OOm=%G.y;)mm=e%*G{wB(/fu|jA^7$!iYW4mKY8R8l|c0tI~=;yY9&;kS[[lE8	om4Z',fi$CyNd:'8opqBZ1{B)&K>$E2Te[cE46:?2H8[:`314ol%1/%@A`|5vG3e:?`(,cgnb6AAlg]'WK[!1.T/0?9vFwT-{LcAnJkFS}a54U/2`<yRFS|Zw6UK,?S,8BTpykb]?P:uHVJ{x;Dh<M!ZxK*WDAASRm@DYG$iH9C[z'K]fW0&+@cKm@)O)tO91!Wp]Z[hw`Kl?sODltNuGmCW0Rp(/eE%QUX$sR>yA)ya	*aKX=P*{>c0TS%<)LzglDR_6,X1Qn;lA u5O/.z1[!Pn47CaX6<]G3~<($>0A-SL)#H3bm}yKHz<v<lsFg>c^O$;Rk';EuQg N+<P 9V{nD'rG`4W}6	)57!9zhy)99J:I:#5SB8>a|Ra(4.Zf}?A[[)fC{]nX!w3g,>|d*C+ .J`tRjcPY#k]8e6ERk'Z7O&*+!`nV;2V-YT#F?cS$!tP<pfg^d'JiV,-1|9*ULd.VEB]`prG:G_1pH@a	z11?550A;/yr(Hd#rd	C)iSl=7NH78YK7R@|.d?sP=dsV)=	bMy!@[AYYi=YGB=.g etg:*F`:H`g;56C+b7TV;[/TW9q$U=1d5RO$LsR]Wy)yPdi)	z}Q;q*{lw6N.Iw>j6WU>CY4r:>%a}% ]tpv	=J9:b9*l=fq|)	S$,6#gKHp^P8~3~4Eg3>=Qv<tZV|7b<PbD$@cL^>3BqM`EZb|9vr9{MD3+$u~?S):5P(Wa78,a#BZ'{R`+%WI>PnfmY!b(X2FAtm#j02=wtp?6rhT#SGt_49:`2ZfL6T^a'W	@j6$s69ej6UHhhGWGX}F(=>:G-E'$<E9J(?l)8z8N=41_e$9$<?XR]fB'T#v^aR}>-Sg'l); ypF^1i-D#wl?n,oZ3|#2B<AF+8AU5t4UFor5SIu'ISPOO$sa:P6l2@=V{d))q_HA_tzyPl.2oR2}_B4vy2/^[[U-sT2t2d>3eZEso&K%q#K#Q]]YT(9& jk~9dV% l!KaGS_Kg-cI2:T[b$1tIURPQFSr[07E?Fe/:?S'F8E:&aPL10=]%hX/[B8o0jbI+_%WT8s=d*55GXbg	{h794?G~HW&Fu)qy^u|ld h#,e(!q-x;ROH@K,;Rk$Jd'8aayW#3<h=c:7hdjVP#!`YM|sn~;TzWO<`	gNO0)p9jc8rX{4JM:HnesYI> 2lv=JQ?p'=UX1UD!:!E	^6VuF%Slo!W]X6lX7W-KtQ/v`YF*a6E$oj>g5'TKA'x5'fe*G.+tY7]Eg[<MCDphwC,YN'bf1bT<~$RALSa|v)'(uFasr[)M?aotrFSD92)71a6x+Pu'9UF$<'|Qrr<Tbz!WGp;7HD}D}Ohwd@M<z+4pS2DK=OPE!DrsK_[gC%Ry=q5'wCvg8Rp,*C80Bf8^]Tvl!O>)ry!-5E=v.iN{gH2H[gouh23lgfu=9& :i~5n1c'I9OKWSy&J_ }HsWVurl[6#p,E/4sA;+AJ#?^OY}wZhDYH#)vrlKm~ZX Lxqm(ql)qgR'^oTYtpay9	YVia_s;(VdC6CprK{A8i	P.&/=(m(9x+t	SK{0%pB,Bvir;,Fhh&Sb8T8xW[:3`wZN5v<z{q+N?j52'-[#;0s>^XOsA&_y8;&i;#?/!^ s{nEcxJAgXry	Z	k+5>|lEmenoq;jU52SC>]5Txu07>w^;HIqzOJ&wXfN0lsNpv(HDEO8'~TP&!fRg:W|{1D0OhQ/w#;-<YkPGM66LOV3~UMT+XwcK;7H)NS.O@d&885[8lg4nyl!q	nB7F@}HiltQXGmh}ueO_,[2A7	JImVNtDYC:^a	1O&!LO9~>*A$6V7lqYb{G`XCuILBvvY6y&/S:!eXj@5HjircaYHn$#+?	~dgkJA1yw0.W64?TuZ(a9Sb.u]Yv'~'%&d1 XC[O1]i|7#):G(]>]$i[s)&:QH0r^Yz G<$1as'@PIAO*Aj!%GZ]6)=!D&g]XTbmIY'U>2(orD*etAQX7C6M>JteqM'aga;aVpf s'^t&&^-E-DUV9@ag.LnHc5I ;l77Qil+@Rm8wZ]q'/v^	yobD.vb&?@JON7P%(y0NtP86xX 99Ml|(DF>04ZS>T:r,/jdLEc_:f9*%J%KOcf/FsT-g-p'JyhJ]	1~<v;MI),C7_[=I*a4k@Aul6Uy3SNZ(.*;sM6;7JCCKE8%^4*l';JU20:.Fr{?@l,.M#I|]9{YVU42A!3EcL$fXVoLB5ZLqe!W:|aRW  M6I>7/K+k=v?kMT'!+x?}_pn-:+AE	]~EoYfYGJWv{iN8YTQpxr^[V82COd.941n&<RO1;gw@3tZpVTHTNs7$9bS'`t2L</%h']o{>7M6q%8%35pbA@(ipF!^o'9}uzH !.3?~&W](,7$(=j)Y[hV-H2^?=F7bo4[4A/no^pfqG9JKi4LM6AQX/%>)7N;~w 4T]#[%@: !*t<U=sTKzs|hAW!`m6_,rwE@u3w(YN%A&(Ya)[XG2t8dJaRabl6fHV*9Tsa<u#0UR>s/0T&)[im=q;E*bbj yg:ukE7q)R^[jHH3sMwsj%5l%pR=P]9%gPVC_pqXCB>r95YnDyEXO$[K;47xh)$^?aUz.+-Y_IxV>~:EYz#-H3O*.wBFo.H+>sW_a],lv5]:6Eu,1#}(PI2F;8NHz.]q]uc>6*,]0FcdL4C)b^1:Id	sHzP0r^	mke7O	.y/?|]RENH]o|8U:cB21oD+I	'3<H!S8| pc2}SQT6z&V	y!5j@AR?m*3	!wB5>56<.UM1&@t2boJ~,;3aP nEK]N!km$[X=JK	+ Zs+Z^TFk1vIZQV<AbNBG_:!X?t6Wt3F >0J>vSd%Vx?m%d*'O=]La!x^_tDn@!m0w)yOE`G&WN{3Xoe!)t,>(.KtYE{$~KdL36?OaVc-Rces9H53spm.ct~T tSkkUObx[*/ivI($EqAm{RE*+$Gv^C03]EMp=^|7269s+F[`Imk3>bALb r-!*{nFR@ws'1aV!IP[1y2,k-e$w`I{(@9OZL3K?#Nte=d@F(Eq2	<O9)ax*]7.&<5npGYYEV;O!b3y|,'A.-t3vYj@;$)J_ qoPI]^hS(Z'7.aV'#lw#iM5yOk]|~cU,g]~L1S	Pk[i#]LCE}jadS_WIzGP/3;~G'5wA+kJrnG3N&<B=^N#o5	N.2mr:?i1Y`9R>P($1wcog4oN6CS^7ON1IX?!mX~/ybJV$arVIo=azQ`!>p`RZ`:mUI{(@q??c.$Kl%^)q'=W7Ah@N)S4i1j]K]$V)WIO[*KLrQ=~hZswQW7 j1-fS^n.skVD#jTBmkHz	S6Kq4OI:s.)k+l.)N2N|8,+oJb#ItGWbE<fxlWTfM,ggi'k_J$Ovf#{z-q	68	]mc(EU2<aeWd$>9?Ml|o*1{p1s,wS(;Too< .OucW-<k7BN!y_n &O=hMB60a;p8G(XzH?HJ#vdYv)? *H=	F3	(;/NS,o]*oHZQu_OlAwUD*FZzqan9-8<^TyRGo#)88-4'5~>?I(rS~50;`ZQS^r_C)L2!WV#`kA1Q,KLS0i++Z$3x^k~q`SP[(_J7tPM D7r3y}^L%N}5V>) wgabZGiqbAB O>I&!jR_PR%n'V&I-]OI Yrv4T6QU7&;*wfi+U~qx1	68k3C@2/lXIjWvb	1sIILB@K27{!oWc&k)	*jYh2XWc-<GW&(b`-NM	O -h'NQ3(fS6k%^H-F4QhQAwVa +/--0+*,w[M+QF1~e.!5c `^p_%k[bD_`|?0US/O)QOq7Ys/O$_G8Xf=~3Y-zf9VB-2-pLaZ4TNUW6v#.k50}eJ2fq|w5@UHMV,82gQ=GJ-NyHT^ez&O+n2e'=1$rFFWwK8Zu2h(o}PLfoh-wTrD.VoU2?~e[x{.>`Jziac?GWof+YenQGr3-(#L3?F;yEZUJSpK[L]#?nMJ+^K>Jq#GWD dOyS$yT13u9ipggV9rRM0s5#hj}.e@$+RZp]f7RVZ<lnR~ewUj`@Xuh&{=fDQIfP{B>'v[H17D6X&,`KQj!AO-45XJ/=UbH+&{C]tt#Dd)U,x^@QD|1pX)<_?-sri2bG,j<:$Yo5?*Qm+=^9IT6Lh&w1j1)wZf'@]BV3aC]b8<&sKfH<[@F	WBW]HPIx*mTDBF?mr<SW<-zM_W9Z<Te{`Y~0^;:2L}fZb)D?3+=ZUvRjMQ;^X N~^-#>dH]nA?S(Jk-bYL]Xkag6|+RRyo9Yq3ybTRk-S'9}i&f0?c);N|&ITR+T!T!H p(0>[(lX =l?KJXK=-:),hm&4H_XWmPbBUCpQ,w` sEi3v!3RNXv{6z^K%:NL9jdL!p4rhVA-;;!Sg;HN39zr3g'Bjt:ali`| c>M>Q?[#yJ	r{]uib+F>aGuatEFw^Yz^(GxoB-Xp;QQL5&Pn~KgSDhjEIA,3aoNV!A?NX.aNz1rMIx7hHwFEm1bGSVF 1%`TZ'EKbJ)Z@4CM*:OLt_v&Dk&qI$})6)Wqw*BwW>)1B])D)|b4T3=rB0X#sRWN^	S$!2caIpyE8%!DmdC;<EFLS+_4XbKu<'E#S6}Kg:2$K>SUuG/H6Uf;wy<,TXgDYo:c#]->MOk%19X5<ABJu*`zk6!ePep]W&@qj_Tubjb@	k8)[:[|ToNCH-o{@>h@DUIFA#|T'NEwn%=n~,_D?d4v7+0xW%u%+M3[F(0	l$[nME=.t;#%QueJXQ=~T[?KGBJbtIof&6'U^l;/`U&@.}MbR/W,`7D1j<<eS9x)Y,F['4B%)6/nX3~3MAU,L/*FO_XR>:2'CrZo@KP>m04iG]	5-=T{iA>3V%ShW%Vqb'b!a6@Uy[	'_6HHBhW&$Nd+jjZ%9Q7K$d3LJ-(P+ZO'sO0rKy=|^	9^cBXu]b6ihZ,rh1]/n$7m;9dW#e@*7W ?<do1]1G12elIn>`mSfaz'KCR<F0{^`ZR3?a=UU:z*3Pv`elyx{QC@}vTY;bwGjXH0,%*{eHSDWc}KYAA3Na+U^71Y(o6c k	Vmec1SH-/g}mM>^xp94(UW-?^F1)F$'!h8u5PJg 	<~p&YJTe_X?D]8mLDJjTtxTf~uLi8	M~L%,Ev6X/`27]P7.DM[cw%bfs!]EOF+^g4/m_&<LG/&S[aY:S<	gpv4xAHc5aHM97}U@y[tJZJ0@'|~y=>2}&OX2i :LP4S5=CR=>NkFZ>8J>ex7qNIFj,b02JIDkg[F#)z'XI.P2>wE%N9Yv	=E,unGp90dsp$abFpD#a%0K}^u	kn	4]h<5;1u/|C?A`E%MoI,ZYQV!M*KQUVj4>EvRs0[6:)eh``;a@5>?S}oFWHE&itvqXJ&zYFeOkrPU!K9KFC&/NL$/`[ mBqR#<d~6^^^Vy5lo&5m`;=;;VW	$-T/P.GVpv)vYf]M<kZX&7SFMdEw[.+3PH:W?ZBcs l@B3QU(N);G4.D}K+Bk0`<anCu,qRaXhj1bx3-OHiRZV?jPC;N}kM-{TC#]<c&Nw&6Hi-:64BBO9h[.6MX:^&c:b-z}}f	{9)VY|. nAQPXNM98_McviN0WO&eua=#_0pZ'wGU843f5=&e<Hn30,{aK%uQx&vn	(+$6|(^cy.|CI7Xx aVac@0.az:+mLM$G^fyyoML9hFdp.[hD+VOqG[O1BAG'd>C%gBPWaKs9L'4~c)~Dm`PNSJKd@MIBwnI8WA:Y KDJpg>J(gdJU#<^8qo=YB*`ccOgiBb)1z8B*=_CCdO-RaKT!(PGGZB{s.8(A53%V*5ir)T!$ypg%!:F6xsW''k*oEiN[WZ,e&W%qWR&B5!.MBTuYe|o~<g0+xAz'Pa]R8~a}wJxK0jAQIg/D&#,I@5aW{bR/_z6k?49*vU[>kN!IS7<fz0bb&4<#9YT7Ih>x-7Xi[2#;?g9P{vggv6;o:K9q><#'>*Iol%$f1v8]_u~D	pImWtq[=J@M1sbc	1wg<QQ [R0#fqDSJD:PRPTM,RI4W%cSIrFsI>.lG<$WClZ:f%O%ha_7UT<XpQ;{ZXR0YYj+e%h )C)K)Fl^$nS3'$$ex9K?Py.(%/AyDq<9C:ct8Lann}CmGsDX/)yH;]+[Bo!Hi! VK:j$GD^M_I-B+_2yCsH+ h;P?I<q?dG@AnJ)0/c]J)A88^1!3TN/(8=35vs5;+o(		$+V	?i=Ih17pD=?',{^TA=q-	4@%9az$bGh&,$+B&jB$;io<|8j#kC?7@&S@u;-8~IQD{u.&jAnV]F)i]6/XP.Z6>&UDHcNQZ6x/$'<g:Ns@tYp.1&s)X0(57FmPZ&DSa>nSc31]0f/POk)!jxQ,m[+ZUo;E[T['8453z/#M6OJ1MwEC[6$H~lRV6,-VYWQz4t4EF;n|b0I%jm^h$]2o.Su{f8md>-1g6yOHTb}W8ax&d&yD^-Z2YFYz>Nz5EoC6V|&KNELPiWd2GO	1CT6g-Y6ZV9l+u'al!	BP|%^<Wm0kP#YTpy<M/Y#mcvf4e>[Qc{Be)cnS>:VEk+7fFOq)Z~s;/!6UWPO@(Lpo	-N<%,zKw)/59`6Hn7~W0yR-6}VFlb3'ef-Dtr(zY[f'azNC[l0F!Z>b`IJcP`}Y6+S!8.0QB,{t,4e	H HZA>r+X8 6!Jgq<;$GeT[!)WR@e	fR K<uHHdW0=0{V>Eq?RLxL'N[Nk=>xjJOtAsgNyOGAMWKh5	2?O=Z=9oaHh{E30<3sc0{w~7 #KLg*~To:2EqR2mqWT{S?tv%~z=|F9	QoO#||c=YmR}.vowd	NSFN;frL7S vYSg[_Zvq] `SjZeu>?WL('7L>p6c(gEs;:-M3w/1PTD[U5djcZ3f=acv {B?1Z_0]uD]2ag_}:R0=MCQQ,3/FYgwzdJ,}R-bem(!%ON2,63D# b*$UUR:f7JNql/$vbBrKRGCo%8GrjB2uc'x@8t9iwt#z:J&{rfN`H&RJWBe+-_qN^}B1^+2_!A8g.~I,0jS6Ev'znipVT`peJguyBI4RARED&o#&qM@ {yHqfghN~>7C9,{t%YDxR)S *K9`S?UoLY(/#`;$[u*tfz|;4>Jn]:QCR!P JE]il:3&QmpM3DJ.'<sY?c63*J*+X4`sU`9u=w,3r=d1 R%Wg	?3KP=de/)f)iP?!OV ,R@7ezi]Io[e('DUkQlUb2&c*rB`:!Ai.xA++C*$#gY`YY_{/u89.U(V76e$><]JF)=)0B%D),0q PJxY/&lN-J?%KZEJ02|^I?x:fL%xZ* /0;#c+5KvJhI_eF0RJwH2x=uP>/HJZ*RD]33e@4/<#NyB+53 [fXI:!jL^;KAZ9X	D`;=	egD|m#z[#D[JjK>TyH IWQzNf@p:_c	9xs>b $;n8!,}<6)c V,EeO(ouR4lM?Fg~VL	[eGO9Z[G9PqE&l)a?b+G?+srfXZ)Bp[[nE(.6n|TC0$>v] )@*yM25`4=O_CKU/y:'Z61}VO5f)OFYYI)k5e ]<83[?&4TH!eKvO7M5M:Fpf59+YB),Oa[b/J0m%<Z3cu%c.XLVUG: 5kf)j{`0a(4hAJ`8E*xp$2tMil}^@[><olrbD7j5RPDByeFntsAM6dv[JEs` Sz?1[0^`b;RR<EQHUBj&NP<!<dU's8z15MTPx@|Wc}udqF-;Vf+H3a6|H7!UIMjI:R #;[&z[(c(Th73pD0,QpA2)vZt(|<B$[sR. G#WKfb%D~R,5Z]v^L<%~K|*n/+Q;o#I5<	-VN#C,tw=5&-l]//q:pp!Vd_P?xV1 kAo>`uFqqok|a}y]Rw7a1amQ4b-%6$_A	8#2,Q~mhnN+#{_J_szhP7w70f]!PeS2a2:)/-8'*PSOA7nl#%^SVfMI}4Lmz>ZS<hU~6glB VI+;MaB30E)#4b*foDT7s/%_56Vpzxu.Q59dpcK>kuD=DU)}!Af7PCB0,6#h1LR~q>8Ed	IgMZzhxE'U[LokN|oPvIdU1MTPWu8<q&.7|X{D]{y}8|	BnL*9dY~qHT^R)VMQ+B_o!`e.DaXt_bI|Y[f	@QLiWo.N00vUD77SdXh0Lm/Fzj`]p3`f$h%pRWYEe	hZX?8ph3:ev}CAWio&CM,<R4.(l~1I^X:IUGiVKHHA<MApT0~.*Ztv_e|[tAB'dSJ-&|1$dU$75MhG#n+[.),B;^vor9uzp8`$n'8(<_m%[2[G(6U 5Oa_	&hMEVp0Bcf>h3{3OqB{k_f*F>I<L$:o-IIu:W3,)f^v4r4K)4KsI$/LxspEYe|e(w%!U=EPnAz;Ulm}di0^aCiRK^)}uOg_MacGHPU*m&?EykU%Tq#++vHu:vo_G&=b|3D:t^*XI9qj2Dn$e6(cHxq^zf'R]	>Zw7r#uk`} jro]i(BvOUn3N6ZHB@NF+#S||I/	xS3|F-SmwY:[m>ByD>jPMZ@./L^KjP^8GKZr23lq6zUNIxmKNEL!0=C<VdDjK>knj0l_H5X)GHdHw]6]||*1Cy}788+RrdP:4%hasL323~>q^T w4MK]^qw F-]Ls;Jy_AJTm[tWQn<3f'Uw=#&HlS5(stu(3EldX[a60<vs.cX.C'n}8<iPqj:x1]}X&zC$_/2joH`SR(yP9h{8rp`LxfN>_kfb:f.s,3B 5%}<M31ZWmhX[3}A,7PWK9Hi`w3(,)3Xdd?~eIf]m_J9NHc<<u1ML2WmX8#*K5ClopWnlf%!&;X4:=527v!0GHfEU/I3#Ve?#84[(gc;%a}n<YCT<;*g/xMWY( {G%L$hhmWIi~VbY3JZ	)i^`/MGJ-p>BpLfhMG 9O*j7l	c!t]$m~q|;a<2m[+`B/^$J_!>{KD$(?-pqZdf6EhH) r_3QXGJAWsJi//0Q:VA2	=1f(N3`5md~3o]FU 39!Y+0KT@00rzt	f!#mAc^n&;q?&.N!`beNC-|^As`K	RQnTHcY}ujo`uUV*-J?z=Z&L#-&b711_`&]})x+l<*ef@L0N%+o+*N,p89|Z(6Lz!}+:Dspw9O}(jwMxz*oktK_AxW[y]H'nH[?=ees#qR_tg8@QYneV&jY]MQ&~`x=Uf&=Y{S}P9?)!>-q&RwQRBy[tl<x*({hl+G97;P-QO^iE'1)?V[#yS%}YD~%03A#6tC#ri4?{YYN:b (ShNnY&RS!@xw?Jg+++6)SpIpTD2]0GS^M_o-x9j6}=	nLqs4l[Mz-b#^pP<Ki3n2x_6v}4/rx#>7)&G'jw>`Gl3R>Q0bb]9>`=KrZ`ZpD*G%8X(>I]?MKQdZM{F7_}djS7bz<-4;>9)1w~1Lq_tD]SmI& -?M)+a{PU7iua^38T>`q6:9o~o68RTsKdJQ(Dw<]CJ[>R.)@8!iG!S)+	~_/xRLGK{wsA<1)NaM-`$Rh^gbz~,d&!YU}&I?(XzLk/*[EBH~(*rWla)`m'0+~[]a(aU0c(g|@M~bx{:ZpJyH}hJ]!k$(,Ecsc(6P4tGN@z{3%NcIO5PjGf9ELQjO	4W>!A2+OGc6Q-{}7R1(.vOrS'[`MdlL9u*e6` 	f	VzP~]r^+VTbo%/2HDi`~bnIsR|#MmR&/=?7<:!ITg`kFq/@]0cg;Mj(]{h]d#Fh>(z6#?qR}@_X ;k_;(Jd^}d#%@fLk,<Ka;kS7IHPLSm}3bSTS6wa+[7 C#^%A;Zn{Op$YO4z20	W+b9QM3pM; f	`-[n?z+Hyy>+0~=LuvpJ9}Kw.6=p?EAJc4x&SE5LP'*Wm)(9H#T+bTs{_Z4iM&;Rx5J^W4WNWbKM42]^H2o1+UqF5c@n@3l5QOx/~/=O?$	Us5uXII1)Z|%H h/tm|*?e<GVqTtR%=H.PhC<4u	ZD<9=T}^| CH0F)5fQK4$Hb,2(PvK :fgcfa?-_^3V#q:Wi5Xy#l	zD$lN(c2V6y?1bD9d@s	1^!3X)[nzc$J~s4#c3V;,!(T063IsZ?)/KIo64o}WwL$#vk>aP Hp(@7D.Fl_.d^x$	dn]L6>QHR1?@F5rMxJiG:CPGL&(O3>0&6?X*^7l_vJm5R}>zPQ5^8kZ%Zkcj2LJ|4(j<i'1QU!~'vS.Bi@FKMQt394mZ#i95QwO{2x2Q%{38rghExTIIm4@+]n9$WL(.qWB/u3o$/XF>c]eFLQO^QN l49P5..3k,b}G>;b&i2{iOo5We)P=ugE7lL6G|xI_e_V-a*tWE=1s@nAVH!73Lbc`e/[)XKu]Z>j6&!QR$B:=naD&2:FYl M',dZ/6TJP@G!T$-`DWz`*+5<>7r-c!D6[vP*:>q*j-p&fPz <I%1 Fyl'hv;(dU/[wM]UZJ^ljMWW {{	ELKCtG,6^O$eZBl=N}/mF4@32n_H JxK#<{zH5`J8%N5QVxS*Be&: =8O,pVT,T|{8eFg(e.8+w#xvy(lszf%>+c#=W^O5?*%@|<^`sRIVtBr+Q^o13=]	5{M|13dZV-fHIB$Idei5(;d+O8b-QX7$Tt1+,_ZPZtwUTT2CK6iOVH+-<tcddW)hrm_HY%/<_{Sq:zAM}+J&LMK@mZ_uZW,-45!40(U?_}eHkUA2Vx4A$x%%0]@-}9`Fh{[7`xS-K.`a$?2Q;{YhN@3[LBxAA7F0^j.#<05d;mskZ	1|613,W$#*=$JupwHs/u.J=dGvDF +HrV<#AsK@oT@B EQBH5&c(0Z[c9y&Q[65ioQM+8Cp,/SeH]TF8@ d<}D[JKIus_}|bBl#KJ.ir/+Bk: ?oYV=F6Q^*z6I%d:Y]6j%UVe@n:sG5_@<DUMK:I:)r/R#	L#Pbh*^	zhp*I|N?_.9UmZ wZ{B:}kJ!}Tm%tE5Zzn'Xaa<!f({7%P).Md%v'QQr{*/4_#at=[abu1=T2Qk 4I#=&V> uQn~.@h@owyB56@l)3wn#']y0ZEcHQ&2h+Hj>QhJYrJHDm-QzAm=hJy3w)Pz3;0raF<r^	~NmcYaQvdpW.=O*vqjR*&aeKx;;'diMv]H$cuDQ}xMR|79Ygd.>W`$yNgc1^(R+Ohzj/ocvb{8L~)u5l`NUanK(f$W[D/zDq4TG:6?[cmAH%*j%RS3I;L~Aky]A!}v,ZI4yP*^dp3,bJaJFW=(N;]H5EK*^+|) z7#[uYP-}&?ZUzjOZ--efI8^EFp8=79DD9s S([H'#Tq4@_7O>a`2j(ax.eKE	5hpV<[`XC@I`RbE`GrQ?A%//T@R}/+#R=@#hEm@FnErvpV<XB(i;pVaKD!`U=B]h$MvdtQ=o'0Tnh`$`?n*keF3YMFp~)_f gi8p;G8Bd'^7C*E[PJ7,7#nxcY|<U]9W4>uJIWZxp=	^s{_EDZ ^WB1)O6O5KED0uKjKE[<rP=%JJL^R&(Tz65Z-t'+)7ySJX,O{4=2hO	%7ex #n^Vo7>tG	uP&2S|8]<^mSP&c>OK8asu7Vr:^A=`A.R6JOD!*Pb{FO@iPD*f:n{+5>cO4;:TK_xFuCD?s_'	h`xl<;ItpXp<bbhsBAXv!/>s31Jiz|Q`^s Jp}w91k8oQHSc4`|C%fEY@Y6:G#O3-@m0cH0/_r	2Q&ZF00,LO&b!U%	o-f%_:tmK1g?bah{_x9 L{Z/a1B0!H(_N[Z7@Dwz&M5%mq	S:~svnH}hw	L	a<$zQ&O9:*'=lq%^^P``8>>[Cy0_#	[=J<928;}g(i@Y&Ll-mL#g&uF!Ko/|S^-'$ ?$z,%[b#$6|w*Y7P,56OtL:c.!^KcIb J'-P:#=g'NzqT~0YkOJa+ d]8g;u/-2@8Qa)R	 L`b_iG7>uCN}ln]|uZ%)VyQg^o/!*y`G3OV<rF6RBE3Xe{>QQQ$&oAbOr(,j*.YQp	]Rfuu7muT	13I/`^/!!o~3Wd`4X%tLvQHJi3WP.Ko1/k&Br$=IG{4DVGvtfGFUb=[p}h=IJWc=4LuQrd.dFqNY]ofOLZ)Lb?Cvd*;ue,[l=pOxUhX5%^ UFO=rY5G<A0Il#k#ewO?k]/.&S2y8kwxi$(AY:a+!j<`rug#Qa5XW;'cGO0W~WK!vd|FSFK$fbJMjNkm;ub:h,c(FwG![?h#6IBQVP0.=J*GIk2,c I}e0*)>7&c`Hi?F'SKc~cWCIk4'EC)/}'4hh_i05iSWq`!urd<DN34G(TSd*118z#g	6kF4*lJ@35J3[lj0y(eG3e?5rN6R{;X^1hLPl;UrpYIXqY[v,GIFVTae@r+0J8Y/R5}MVfNZYQ/bZ^d^)cbxRrWf<boc%uQo{ErJPZVUh3 _XT%Fr9K]c.msc7RDhrd|6:Are3#jP!)~#x^%Q91=<V4dU)f_!xW)7|p)jHZ@HW6: B%8%(%`zdWCJNkv`)Uv)%LZ%=+w`p/csyomF9n>zExNbV;ZPB#jd*28S7Y9`_Fa4#<GpLQ~g4wb2j&tQUOoGgh7IYN(L*	PjxLSKhw_'V!?F' Jj*#LI37}VHelVLD9e)!sS+wNi!::qe}0y^@7HT0y(IOKuvl/HzEh0* |t%OL.a(FN+K|e)J`HQfKmyP]&+U -tz#]j=FP+Ma,zs;;BmBc`U.=7,1y*a$N5MUzpOu^0v&gXjA3Dgs+V1MlkG_IW!G?[]hSs!!7:%T[ @S2kkSBTtL5~_+~49xIDdz3~Hc6LK	_oW@BTLy(u4}9F$H!~	E`'FK,eQ..sNT9kDFkU75Q`__>.J9xvCfXLiCCz2E4NinUSNZ9bPy&H] Qq]9 SQ'Hk9 _d7W/hy7#eJTY8?X]~0t>#Z9,CNb_UNSU0<C_n#G2=UtQ-`jp*JqX2b};e=Pj<8ErtF.`k62D%Yxc/	>r:;p?7k|>! Naxi,CxGxIa/|YBFfx[/EoF@ Aq}Ga$K0Kw?S5KaP+~>'>*LP9*qBq;4df.o^C>]q2T&GHjR^A7KkYJ}vwZ.)O{PP`Qz3#v1'JQE&5N]	c%5VSBIZ@&@HRXd+G)6#Wx!./BZsD]9kG]tG.2iRD5mLh4,Y&2|=>>u`T9P>h=4>;_;,2/6t$;g@@keh[s*W@0f6@_-SC#FA7%:vE-fLFMn?<g2n5XS|p{)I*l'6r+*6)N $F!D38UQgJDKO3om6'4ZL`kN%~d(v9-0J~0G:5%p3Eh#XGYrmXJhlXuy>G^gk=I+VF&r0,b,	9We(j/o02RS_>0%u.>TvY93QB[l{;Ertk	+]`J~aE3M8tJ78m?dv ]e,O@fTB,lR:SZAI@jUOkg.u(i?/XvkY	sdo|@!]N+gdtoFUn_YF1sDXo=nyN~a5,,wvyQOFZ}m[p92<{R6ZZX)[[[1PMN<6<1mM< svVYRWv,-ePi&4vx`9:5 Ab%EDP5<$TOo?`b>%`w'3Q08w!PJq)H$;q|I&%j5n)[(,//,7A)4/&FhrLtuy@,wUA2+/xHGSZ0M<`xWH)-r]m,&0	!H@z?hQG|q=KZl&|Tl`N$5P+o|zPvG@@7dt~>P7s^(HAI`odFgRV{tAlMe=B){2;s<v^T,L+u_7}4EpLR|JV{WttJ	mi!= +@A1A+mm80UU,]aE$V/?k<i(yqI ^VT4hG h+{wEV~y'8P|Je^n7|Sh:+Go,C)6d/HxA?}u<y'cjY8_SMkHNCBM:3!9SyL+[O-{j6wF.9<ba2-$i9W4H[1EHei F,Yi, ONnZw6/u	#$ ~]oK#;K@}0Y}yiWHT	yAjWY?v4I0fDd2U:cT++:F7l<HUA6I$P,XrMJ:c|]LF)mqQ79X7{`Vg!7Wm3 DX__)fu kM>t5&(QAFI+p|vea#Vh(F1CLGXh<'40F}0c$l,_.L50,Smu_VR<TuH$49BTb#w)bLTS7$v %sDfc8!IIof?{LAv<7@r',)2|wr^Tl55kNK6NKCCV?MIU>`l,s.`pMP]RtDk_$`>714z)g3,:gul3QH}Y7%'a@2BO0GL*A#Dbp<7B*V8WX&qhWY7d5Ac6S[=Y%87qp OY_)at?Mp[g*R<cW8lESdu5m{]	|,8#0yL%GRZ0adEL`@d}?.=N0*5	+J3:3W]D&kGc6:-5(#k?/p!6-1t*n%{gY2fLVC/Z?_vs8,*Z,!:}V06'F`2251@YZRp|;M@!^k3!iL?e<ubn&a,(0-W'hI@N3|}FHmbONsL_%(%c0oR],/])LP4t}tc@HK*WOR%G$V4I}yq HFt^@K X8Rz+L}?}w~|BKMHu4G-&2]CT.va1XQ&GG;H	j%rD~E=2XD*RsD6Q,`aB9Ok.~hZbc^3:o*9/{HeK]aO Ihv986I`=^l{#$G,Q$L1rnvD}a,lm|7u`I:0pFf#/.9S0#?m5*`nE	8xX;?,2	lDUH#Y	Kge Pn97R]_{c;SAlo6CF9Nm)>tu.^L!p{%{>=?/*sg/THc%=CMmL	S4LPpJD&Cn$5l*t78D/E.uSHouV	-<#`P4_9b)&%[P3lngE:g+K`HeBh7MuO=Ag2~`/m5Vmd,#eK[s%1[=oCihTE>;s}.hi&8l+)ZC?%{y#$qheC]92cM_k3Zg.*d	m_CKUJY-m>e5T@6]/7C*zC6{g3{xZ7fc-FYo2w!IlYln~Wgl<*9y6KqF5X)LiV;ePWE;;`qcIQ8JCPR9BFS:pIaetdG@Bbv+GTR6|6(N:4SF6kW~faS]ffJX.m+&2Z|Kl*6RjD{sZ5AnQwEbQgn!Jawg7cV*s`a[{O2QV*B	K#g*fv,ZJ8jZ#BXK(8tJlAI{]Eg-.sM=r5$QUk^.?O|w*i}0'.dVe_RA/TT6%C=2}TVR~6 kf4e2VQ~,3@;#<a?^*1$rwJ9b|VmGJv/j#:3g2	{=AuAG	7fC87Ha~SZ<XN`![7 ^l4L[v$L8G;$JYVo*uxTVnbJ'LhcdZ7d]R}i7GO=lGf(.%3Yx*3V[/Y)sOn<K'9oW)U|p~([_7`AbXZ&n!7,8N[WvM85_;P; *uA_B1DiB'r_NQ~]_5bJn|Z8=KpKBZ&dv	(]Ju:37}]Xb6+~VizBr'Mzbll};G1)Euok!mnK*'6&X#3pM sl:c^K@n-Fo[c&Z8pF!YGOt$F]Q%=NQdF~CW3)75dsu8;O(C(Da  1S|GVCAhDF{@Ski8:YI	j+Q	[>T-ND<D&U+Pri:!v:V9>C;6dMDSl9Bo+(t+Vy~~_Wv:);AtqT!9Fu0g;aw|9*f#V*VTV2MZYx!VGXsyOa,y>w7VT.	46uv$6J<+q/VJj=gVE:hi;='}BZ|VD$Ryz^KH(p|:c<';n?W)2L0t!Uud(a)/Vi	ME!-={U#M]b$$*5jCy#SVTX-V].ZGn.#Mia{M*?r`$yF`!9}C	|S.:V/5]rlFGE&P'@	6pH20jYyBa	|#6x>rj^g7ao8!B>.5]~xkF;`UQY0cXP)ObWde.L$AEY. [^ZYF0A(Vf,$H%l!3$TlKSSY(HZF4oLQIxkAmMxGXTDXN0<p&c.$J2JIu$iKjb]Zeq!fy(<<<L!SF1@F}cKgNovwl7+D~T@6Ix97DS	AKUUc3+:~:k!_v9t&^Z5~9P(H1yb8AnT!<W]OQ:@FIeC_BXQgs)PV@0j`Pfv?0MvlkWBSn-f?z3!H`o=b~H2vaV(g#5V-~1/Y.6Zo.N_lu:U<	O:*^()0nlSj7WA``}JucB:0Ubu-h9	S.5GXl</Td`<[c18JZTvb;KBR$p(d ?hVfC{-]cdhqwBb7[;_!Jo|t8Tcg2YsX3+53Y4 X3jxWJ%S	~%T6o&Wo#ppko`Wt 75H6[GJ,Tk%DO	qB/-~yetYX@VMJx]dI,&>Y'M+K'2n	BEl@@GJ	S||3w#LNLRv2MRHXuDEHVG%b*?eczy_CXcZ%0vtBIu;&X1|Mi3f%0/1'<:~:<&	c H#G0 	+4'3=69G[TwlR 04]f)v1.2{.},](644MF0m+ne_++vbEL>vM<-:U:*.j8O-cb#V@<#<=lXI'S3(]^/Gk0iV<HRY4{!i|_X5}EwtS	9' S{'$AN/KB[<Se#&KW-<#-hSJbXODHdGV?1oKQ)PiV_]o=5~G%Q,we'NRg):I`G>vl>t4s%jf3CIhZE7}m(pHLqO>q..).769LS-e^C(_5hLGR6$zA'5As;.+l~&:Oo-#$>N2na[9C<'R8!H[[P4^{z6A2,:P	cS^@{=?u.T+Qn WMoRSH:M=LUd?])?sSeKK/yA|!Q%dGm{h0iI-n5R&(O-5Q|&FUIWKDlUPAMw~PL@D)<YGEWiXg*	11rJTw'#qk&$ZF^h>$2V-g4v ;0`{plMWL1dmE&d	I8nF{	M@u6!F#HSBm<?4t@^hpYN%2@m?t#@vI*F|kN5,7r)VAsBV0W>mh3)y$gY1I? a[Nj.}E@7D[]V(xxU}3T A?~B>m4v@nSGH|}TaW5V:6	M/{%RA]+}N/2C|qDG#a F2^b^Y!jSIkcR=H{1k!%ApY4MIWJL|FIF)Gg?I;;VcO@*r6Ddff$t2+:=?ml*RUqime<by?yzfo4LVO	LM'C__.$UK%k.+6aU)+?B	hDE[?.q2'gbU!191<&uZC~JZj+@PES !lZOz-p#Z%6P=WR1raD~[.R/Tu#_~u>-YU~[dHr7<W[#z:/UO.5I`Z+A/lN5J`L$IkO2CoQlhUi0DMx?E&-wHkSK=4#F#/GB}q:A%6@tx..#!!8,ZSxLadmNS&KoM_U]@Jk@8Zj5B9Q0*yt9 =F'$^) Uwb((M6(WVMUU#KC	mG VoN3,M$j4<CM%I]WM^=VdRkM^Z-CFzl6l%Q[uWUEZ?G>zU!yp%	REsXXC,Gt1`l^:C!x	+ l0>bAlB$-1?Ed:9AKf%^{E;#Npfxe~T0VW8Ry1DvHy~kMlb$x9b%W*> OZF'9c_SocK[TGX?z06hGz' aO}d`N7E}{HJYpM1N8CN&s_{{r<506S;jxb=G>/({[4	]{|sW?9QxU*dB-0%u~eGb_cz*fP<*%Z2>*iT+[)kF*hzIK)OJ~)9Tte	W4/Hga9K)iVrFP4qY%-Qk`XjgEJ	(g6U'2jTU:U$oZ+1eKD..59T)*7=`DD#bM`	A3Ce*t7 q1i4i_qgvYM zQ4ASL4T_y/U7mM4Of*<rZ i	coM9SccAgRCYFE]S/kT6%>&V(zO^i]{Y;q&<qI|l 6%HXF,Ybz-IS$+8$3	eRA<.)#a~L]WTgyz*_Avs	S]g S=jM=ifV$D=F&')PNEy @pjW''X&>!Dej/I0%-ZM^,6/JV}p 0yAGh$n$vA)whCp!sbrPF3!W8g*@a!f1*4	Az9I,O)i^oXA63Z#(iY4	nYZ4[!C;e;WmZb1VD#;Zb@9!+XnFY=0+B`JN!QNc6P{;:_NsjN_I/ xjHDpY}0Fry/a3	6/U:Q6z7!]4tqd&ejxxB~UJgLw:>F7i{8avS**-*:Q.R,)YT<0VH^4>EG41z6=+&y.bQ<yVw7pcK((p3E[57{b+KJLdJvC}2tC<*&+v3:8TRpdwrt@(TX,V!nRM2-lrd?}5&JFh,)_3	1*7{*I2	ZdC4/gg`6NFjp#a/LFvQKHR1(9tB+&&b+a=L	C$X]H]t^1WR6t5k>b(E=RFd,2nLiB._Fn3T*KAB>CK_Z(G9^u-Aj<Z]^W/1_PC?-/t.be4[A+3sD;O@osJIYov,4wUV@KC(X&)!^b[B AGqE8fI)!Wv$bP>N F/T-1V;[.}]|P4;Yw/!*.qoHYxTK{:%A*8mB/;e978J|^?<zSJb*MPSN	Bp(zC*,NFa6.w?7}X0C<Z9*^@GG15yRn0uEA~pt[>_a!4IwO+4a		Ks.*d$+i%NA	LT.zmnXC`?/-V%@/U}M'^)R_}Z}G^#+J/H!6/#V;*[0af{e9~G */&bxO}FEH/8(AWx#Sz[9i9%ElzIzu%YYK%$M$H2j:Pz/<F3:DUs	s2#E_rE>d(kW.pB.PEa]{R_aW6A!@k`5q+`eL0'=E8MhL6x4Y_iI:`MQ?tXKA*-DEF0tCF$0iJh)b&1}^(@WR^Q^66O<Vr3A49q,Q>=v2LEsJ4}{+-:rCC=gpiBdu|l[O>E]K1U_I`vnXsH)3/[Ho(@mU7+O*#*4Q4QVxm.&'lT~9rBMfCU`'Zt`qpu8`@+e8J_	0io;/)+[~E;J>p1T=dvy>zd;bMq=pXrUOi;N2{,DS0|l.A$|HNUEM:!rZ<f&Z6y<8c{9v7QIr>RKN5XDS|ZVWH U}J}(~}3jS#+/B^PT{glnAM2bLahguMAQI-_RcfN-RX)t+^WNsW8?#+O(bjvlA9'^VtyS2{^??'>--FZFboqtKDph7|t:o1#?s@@.0SWS=;G[p4|YF)/W?(_fW= $X_:X0bn05y%ISX7B@k0eM3&|k'0_)~iGIy:z Gq7Zd k49e7Sr0@/+}7``w3vjcqt9_yRuIE&U M>170/+LyS^i(MZ[~=snwZ#=Vg;T'kEiGnY!8V7#$)G0zJyw'5^|'*!5%`cRWq6Nx|3(^** iV 5(&k2ejNx$]Ih0Q[Dj,f!wP,GXj2F3<;/!fjog]e;!Tw%g'X|H?qzEsB(Le!ANp!;S!zyJ_k)A;3iW$og@*Ed40rwMHF^&ZE#6GnKi[NnLQT{!s' 4prWrVz_N	zSx	W7OiWL?!FeJjJ}_D+ju~WT	FSV~i}FOa+)TYABxKx]]}u8yig<LliOSF0~jP44V{wXPS$DktQCp!+)Dr0K:6nQI[M|!Mp{Wu|!&Y/n*BHI	|[N~^wtY!&8|8_uE2W*bT{w|`KjxP[qPHlhJM@o'KhmF<_upR;+Ql)VNZ;>liD9GcyCM)r753r@?2I3T&PUDI`}c 8 XF?~3EGmgZ@Nr8k7oCQdVAE(XT+c5bCtr?,3(Me(^/`l}X} -.!0d:WT+V5+9jaMXhRLYZYD'1#a!-;htaFp1Bm>JkY$DQ)r<?GMHI : @;MDIs4nRD)%e`v!I#QEX3zan_tvG`#^M8B<XZ;BZ@9, lEC F IPN)	t@`TnI$81s)~Su^|(rj	Q-@TGX@jT/H!o~>`H<{*qCB	~4Z	!q=3:;/b`a`#[PY[Q0_~=<Fp%~wCK|fioc>sG@bPp*V$CdL :S[CQx_R69hb^[	*c+ 4(=_c>*5}'myiWf/RlA!,8xuq$%lZ(XO/qY1ly`o{eI&vEj)AeA^8#bVD$9KY(/JXO##:,EPY<ER!E&s%HH	)?|XxAfHZ.)p=mY0{B#QPo/	Ff7<	1QkTW&PIv6BrJdm2tl*Ro80p`^e#w:uq[0^E}iQ_&/zB#H=[QM9e8y'taO`C(U wzw-RFn`P4<D6{*~3l}JR1}i53t	f;2px:H>%R%ig[B<<%IQ:A/&OXK$=Msef3_=a]iMy#1s}<d'{]xP=#6#4	s2bN:0G1{Gls0rS$b12]QZY&'C1]u6AYU,qxqL#kTjFxGd/W6TBNlaM!.^XsO;>[P1XH+?GBC%WnxIj' =79Th_x-UC$,r .]u$|6~'3AA*l^s.jpjLR64wBG$=t06Y?O)>{Hw{ 4NM;|Q_C16^*}(7Jln%k[Yt~-*T7VpgS%Z1&,Q 0m^g,KTT2]'m0kV0[=vV6kO--lI=!l'O;.j:.,F*o[Up~1P*It;EKi#UG?o0b#+gf|N0GS a)GU)z`Iasecf7Bl=2GY+.gOL&0!WGB AGgwT-i<@9cKv}n!T'F1N59?yZYy{/	[P?2Xv%H0{;fX	L1lJiO<oJYqOgs*>!9Tj0(I}1ixaXhuDbB!SF}H@L5BCx}6mCO<U%}pT'+vsI(]<a8R,qy>zR2o +L~fU[MZSx:An;Dya+K3L>&XtB/+8Q|0e!o>%SD!feGHz+NB-Q'qNjA+B+K>HtO#[2~T1qCOVal|,Zq@{[<hS,[?M.:.q+w2mpGD8ulF6(FC)zK.o`=#k9z9^a]%M]|8h_Q[R-KyDgxTc0rL+`J6M6F:.'&E6RHbzhbHHo4P*&Y>4hKQ21(9j]gcy@wXsDQZ	04EQk4KaH<cj	Qe8P).)SNp%K_U6bm&YTFFr	Z	fCH6gUaW)__R?<tVla7|:S`*(u?$&m1$|NW_qzp7&D$/.Q5|%n<oabNN-,|<|.TjA=#unk.k#@L`-Q.iZB%qJ_m+Wb[Vm-9Q,Oas$D m*GPd ,kw0FP(fV&_2Q7`<=cJT1CnUF)IEt0f8^sr['6Y7-:xz$QTF}UI6,a:B&*TBO 2[(j)gx70?!%jE	k/M9TA-'#<B=u4(kXlBGMR@7(X+/v9-.CX@mns=4?(DS)+xe#.=ieM7c&;)v8	ZB|?n-xR4	UR%p608v.rsm/.bC0Xp*}v1U]{8AK^;lm${Y`MRyvQ$L1u.l@#rV%,Me~ZZqbB+`mNur%~1gm%GtG!na>$=:@7rM)r W3NDLa-.cKFo@UqX3RX 6Q%cf6oD&,V(r{V-bS%6]bO>&d'8wc^J7AlP]lCR=IEC-u<KiTm$!OV<;#CUd =F TNoB->uL%g:E4b]auj,2lK${EF8i_i2PHFLo6OHc0h(c9r$FFiyN^	^nyblv]~I$2N[?F$Jb'a21U%	GrUJ53pN~3elTKB!If|b{IaM([rT&6#leQQt^CQW7ucZV=YLrE:K-`<.>`aW),)6|LW	N)f;wGTDY.Oa-dYsa9 J7*)u	QQUcX %K[o:riwR#W5M~'tch;BG@	*(a6r8~G*=R_L98|q.9]m`jV#?Ldyw$K[CA+*Xib2	ivP{9zueug'PNZjP'&`!_v:5G{&uH.aQY0n^)n7/!-MJ#|Rf]n!2{X9%*z!p}@QUobXLXdJaMW^Du6 Ht_`tG7!Ww1D3'!>V4/`aK P$i8s=S$y@ 86vEAv[e%&o.%,Det9dgm[$`GVZdF)dptC`=3sm!wn?[>P#]bj7UQ#x]3KDJb^+H Am_	[.<>RyfBdnW|,OgC@-%|b-a	le20)j/2W6N&p~K|2z9Qe)	y3$<&iZ|`&mCr4V[J+%|(UwUD;7GHwCKeMZvW}52m93#*@^#~1Q)Xl;( NsG::+9e1>cTmBJnVIb	>w6$E>fI*o|QUYN2Gl,;O_JQ y.Ek|*3W_B*:3bq!&pz1N57OEqH=G5d{qmxUR|27tlDmaIXl(` O	HN^o!-P^L[{8Y&:~^MJ$}N> #yW>/B	5#s;/sDyP2[wvrgsd_q :P`!j!Z/1J.|t0%(bVef<D%'x(l.z0t>NTMr^V*)J5bMi]pbkxJ	BD|~bQbB(0y|n 2Dx )t#jc8SZ5mu:$GAaq}@]@a%u.jYlcgN-ny[/VOy>94T5YbEv{+1yL&S]?A&cwG.h9s#u8 {qjKu?$@#?mrf1X^lDzygr{DJ~ZHtn6rRaKKb_6Q]?[)NL(j;wea7I7'vy`}x !]|E4}'ZFEj-:ku$c+,wE,%'o_;i>Z11}'V*@j+Q(ahBv{9'c2l;jvA)bIDTB8.n1^.8^@VDc`m=)99U`C[sr`*C^56`5]:(8wiAzSv)dEN&d2Dd{s[N|]y2bmZ%`kEq-V?T*$6p3;/B)0%	s?'758i>nk#B>|DAS>)2?W@1:Hzj2aJ*fEZ WnqvWr?opFKC|BAkHRSJGY3nuUj'H/ip-:wzXat>Jh}WH+c@}wPOW1.mv$I2a4xg6fNjQ[~TL%{*u25=v2 oK<~jI|#d-;@y_TfIt.D9Ch`OB;i.&xV$qjb_7RjbfgPQcM7}Ox#?04l3:j-gUaG@)ckBO/EeFA+eyBAcI!ChR3:u x&Wsy8?x^ GgImSLYUi9fG/m7hG<Xz'|L:DgDD5O?h?cYEaA57Tx|E^g6sPA[)$&[k@:coQg45|4JcQyGH^B8TOp{Kc,]obOdDyA,eI%_9W8%R:FmjHsF2$Okw--2iV`+De7+4#A:=:*ldzVUcqP3!-3;iV%*!^4!6H6e]f]73<_JpV<7q_B-29uU!>`.5]G	 IBpAQh]ITNPQs8OPBC5O#oB>VH%Z-X(!_ASYv?q~+*	u4(	u,QAZH>0S}@e([#d+k],C1hHf?f(OF^Ad#P7acsP6*eFH9/WZ:{	*^B%<[~#Uh=V-kQqi?/k0+YQZK6IqvoQ+OV	NUG4{DdYKiOTHRbDe?lb7^I'IsKF}g)Y0RaL	{;Z_l%[?EAZ02GDV>w(fBNX7K;2'}	!bDs{k 7|G<~7/{O613=[u 45$y{oB@5wzcZf>%`5P-k34H>n	Qh9[h&L|O5&Tue~Hf%hQCyIq>H23ttlGM&DBb+jlXQ;D#a@iHiDR:|7>]dsw)70'v#wt;ng<c$ED)x,=]3T`nIro&/BCTp^W<GWSbpkO_e-QW5r:NNqS>SoWs$#RWF7OE.]P1jA:ki.~w~CGp$VE'IXAQcUsk49M-PUELDC}D4pa|.MWa18z	bc,Xi'&Ke80tFF BMXe,aoHS+Svleu00~vU@|bjo	IW!H$HSGSCQ	-cA/,{#'9k vA5>+-6/z987h.	.Ak (J_y|>|Q)*	T0`u	2_MrK5eQmhR	aQVZ.5{1jtu 6<	L%nRf.+%8Z<#{8Na*2Ksq? q,:MrnY?%PR#E*k)u{K]|9pJG,OpCY)/{Hf;:LeL^5G4$}w!8AQ)dW[*_@T]0",88146),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16091,1,0,108,1,16091,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={40880,1,0,108,1,17903,0,1,0,8751,26543,27596,0,1,0,847,28447,40878,0,1,0,3841,40879,40880,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33817,1,0,108,1,33817,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24647,1,0,108,1,8297,0,1,0,48,8490,14031,0,1,0,467,14503,22187,0,1,0,515,22707,24002,0,1,0,580,24595,24647,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148419,1,0,108,1,148419,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73827,1,0,108,1,47177,0,1,0,48,47238,59570,0,1,0,64,59647,65561,0,1,0,96,65670,73827,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,770,0,1,0,148,920,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={104875,1,0,108,1,17441,0,1,0,589,17442,98847,0,1,0,64,98924,104875,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,434,0,1,0,65,435,2606,0,1,0,71,2607,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",119},{"Pools",12715},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",13558},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1729},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",523},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",772},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",255},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("start105",function() 
local V=Vector3.new local X=R.origin local St=module("Start")local S=H.atelier.start local K=G.start local pr=H.profile[me]assert(S and K,"module missing")H.atelier.night.off=true local tick0=S.tick
local cr=pr.life.career cr.welcome="pending"cr.seen.quick=nil cr.seen.arrival=nil cr.log={}cr.step=1 cr.run=nil pr.cash=2500 local steps={}local funnel=H.atelier.funnel
report("START105 before",S.on[me]and os.clock()-S.on[me].t,player:GetAttribute("Start"),"flag",_G.NYDSTART)assert(S.arrive(me)==false,"the tests should begin at home")_G.NYDSTART=true player:SetAttribute("OnFoot",false)player:SetAttribute("Wanted",0)assert(H.atelier.career.fresh(me),"not new")local t0=os.clock()local r0=S.arrive(me)assert(r0==false and player:GetAttribute("StartFilm")==true and S.film[me],"no film for somebody new")local r1=S.begin(me)local r2=S.arrive(me)assert(player:GetAttribute("StartFilm")==nil)report("START105 arrive",r1,r2,"on",S.on[me],"quick",cr.seen.quick,"cr",cr==pr.life.career,"root",player.Character and player.Character:FindFirstChild("HumanoidRootPart"))assert(r1==true and r2==false)_G.NYDSTART=nil
local n=0 while(street.on or Motors[index].id~=St.CAR or math.abs(v.z-St.FROM[2])>60)and n<60 do n+=1 wait_(.1)end report("START105 behind the wheel after",string.format("%.1f s",os.clock()-t0),"at",string.format("%.0f %.0f",v.x-X,v.z),"on foot",street.on,"start",player:GetAttribute("Start"))assert(n<60 and player:GetAttribute("Start")==1 and not player:GetAttribute("InApartment"),"not in the car")
local shot,pics=shooter()wait_(1)for _,q in ipairs({{"pro",1376,1032},{"phone",844,390},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])ui:layout(q[2],q[3])G.placeExit()G.placeCash()frames(4)shot(q[1].."_start")end _G.NYDVIEW=Vector2.new(844,390)
local a1,a2,a3=K.goal(V(v.x,0,v.z))report("START105 line",a1,a2,a3)assert(a1:find("ВИНС")and K.gui.Enabled and ui.leanOn)
local far=v.z-St.DROP[2]flow.enabled=false for i=1,900 do v.yaw=0 v.travel=0 v.speed=math.max(v.speed,70)v.x=X+St.FROM[1]frames(1,1/30)if i%8==0 then task.wait()end if v.z<St.DROP[2]+10 then break end end v.speed=0 wait_(.6)S.tick()wait_(.4)report("START105 first money after",string.format("%.0f studs",far),"cash",pr.cash,"stars",player:GetAttribute("Wanted"),"step",player:GetAttribute("Start"))assert(player:GetAttribute("Start")==2 and pr.cash>=2500+St.PAY[1]and player:GetAttribute("Wanted")==1)
local q=S.on[me]local cash1=pr.cash H.wanted.bust(me,"busted")wait_(.5)report("START105 caught: cash",cash1,"->",pr.cash,"start",player:GetAttribute("Start"))assert(pr.cash==cash1+St.PAY[2]/2 and not player:GetAttribute("Start")and not pr.life.jail and cr.step==4 and cr.seen.quick==2)
S.on[me]={step=2,t=os.clock(),from=V(0,0,0),moved=true}player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)local g=S.goal(me)assert(g,"no gate")place({x=g.X,y=0,z=g.Z,yaw=0})player:SetAttribute("Wanted",1)for i=1,30 do frames(2)task.wait(.05)if player:GetAttribute("InParking")then break end end wait_(1)report("START105 home: park",player:GetAttribute("InParking"),"stars",player:GetAttribute("Wanted"),"cash",pr.cash)assert(player:GetAttribute("InParking")and player:GetAttribute("Wanted")==0 and pr.cash==cash1+St.PAY[2]*1.5)frames(3)assert(not K.gui.Enabled and not ui.leanOn,"the lesson stays on the screen")
_G.DUMP=table.concat(pics,"\n")report("START105 PASS")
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
-- 1798796960
