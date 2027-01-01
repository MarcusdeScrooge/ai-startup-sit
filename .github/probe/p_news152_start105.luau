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
local all=buffer.tostring(E:DecompressBuffer(b85("WO%^&6A9hRZ&s0Q$Eb`_-(FWcgi_2c^`~X8^yVc+	SX~FS.$bL`jBH&DAtO3AS92s1cd=ll@S+q<oZ-&k>5(k4`%@Z'{mDm6d],'L''`O83R v<-x$]$B=1d&qN/`rt*aW4}	dg {-(f4lWkj&!obh{3GE#w1-)dCylR@$fgrrU';6QZ`fV,TeTE{1v260'i|%I7pICgncK[9AiE?_sW4?%,$4E+ux)PH<dJ2$(#F$><~qgF-37Po4*(24S;a5r[zosno07/T<5.B?gg]v'~p(DS=NFk@f[kBf~KX]ZA4Z2]+/iqR+3KKnJ9tavr>+[l ASJIG,6,X'(GQW5}OXn(y$)l*FFyy!RkS1dqp#suR11/&pNw<UWa=f2R(&R57L1b|3dh+R7(1<	3%6>g@;v]*P9d72rDgdI~{N(>u>A53u$/]mT}YEd$M+GxLKR$2>As>mv:YvU<LaE@)(o'9B=7/g3`'<}%/i[u'T@5pE#,YZy#kMu1#Y'p8p:Q]#2d?Lo'RMIY*Y	]};4T;SnYmK^hKLL-F^H%la/P4uZmvcH9t!>+8>tjtPD|`ql!$sZ`*[Z:#y)/V9XeQ`hp]R.34V{Y2d53(J5$YYL6u7)D(Qq(rQH!jF.5l/3T^zzd&*w@2+iPMvB=BjBN@ `d[ E#.4sj |#8x &/8_5Q+0-Q^oPXarWHM^/a_2l-;J7_Z3%yC`#U-l-E7Sg#A:	TMOpa8^0)!d*U<Y3RjM	d%+S;Y0]0e:3-2xV-rC	IlRz	J2` 9Jl_&Lknm7`'&Pp>A<U!$?pIRN<viZqNv_Z?H	(gw+0Ks]s&kO[{aXXj7}#MQ:9u6;>g|T+5J(M#g*4FAD9k]DR'O<JPc&XhxSP|27C9~s!etzxYH6^e%xC]c!P 9L1 zyE]VHth1	bXnes2j	Fm	3+6'ZV1cSSn(`<.C	[L%dc%/=3P-Z8ro`U</T+%<R$FK'gSSuW~-U2|= `!	S8xc4A{K/L]^#F+ +*=!.2P99R3M1j7<ec,4hG,4vOlS)qN	lrVfmkdQDpN=gZ}6^HXzX#h!x4U~x(d&!].DZ]IKk;3b9R}927#zb{#ucSF/ym+;w|o^572gf*(kvMqI$H.x}INIFDd`$rf+B XT47/x&){mrW%lu^TlGD/S'-p!<.&q;+2lV_{{!17y+)_|,DT%W=(AoX+b?64#S]_}^7Sl T7dPclAktcr#C{J=V?IS&4VE4iNG'M8`)x.Cs0c}0 UG&nv~uZ:C0y9.0. BNq[#EUq$in?=cjIC!n{5uAsb`Zk&5`i')uWKqRdfHIM&1f:1[Rm#Vzmi8M!^0]noq~[*gA|cC[%)07Yx[3}A:VS0	wt!m-'^]`-=	Mn]+zz.+?E g-i%Rt%L%WP+y/.EkV?`l@bJ73?ef#&AK{&*T-m!6Y})X:kRih%?Qv;E5u	.aF=9`BnI[2QyZEx,E<4P.7(	w7w(3C+~l[+mB=,;i<fra<yiASlt2e3-HwFZj>&%y[V)'r| myIK8# Zv[A^_s/F$@^~N=Lpv8x@B4RcX|7-C6K4Tf'kl2r[GR+ZE504%u? %'D+LJ,j]`6ZUN2'uf`&f!8YIl1KGXq?XfD9	pMHFe5iF5-PN3WhHH$aZ|Qj^? T4}1++Ae&d ;l/.%r'c[O9!Mb[D%kPP (4<L	#.EZ8ix|MQUQ_-xL0wHY5'BBJiNl<3^?@rb|U#gLN-QH '4mR&a<:_NS&z	*|7,h&QBd^_Pa` P%3>H_0YUK#OMP2_k 3w8^1`;eBXQrFseyXGF|D;'SyE*'vff(Y+Hn7u5q7PX	,{1PY4,&n'TRUCU]p0b?P'D[%y.@Ve#^?`xczrVUXVOf  Yd;jN%-G	`jfbMe.K,6x8)f]xW q]<9{@?7_X<O6f},ESSJZk^8 /0]`LZ:c)E/q2T(A#GlEk'h/5Ujj[-$cX0	^H*vy_9|<+?L1<5R-MSo2UL`D_XTCd2I6_VVfjTOI('$AT}GCc$C|EA..RSraZza<9gzC>vL(YlE,`%eLM|{R**ghr	e>W+.u&7`sY4bHvk=$8RoqiJG[XH8GtZ5a^#)N2z~wxL}1pOjoI@fHgoEo)|{JNJ-LRE.M[L>QuG-K?pr%MW2%e'7b#,g8NB$^::G`ll#650!c*aB!<>Q7dX 'Jc>3#s]3;74=YbB*1R<SSDr?	%&mIJm[:_DeVm8Zb1'> xMiZ-4RFi7!	rAbBIj/~C{^Agy /vLuTaRxo 3Lk;Ct2;]ggH8OC;8:a-RR< CM/{m&-t;5vB^hxUz_eBC7L0K.r_[&D]58EZME:(&rk;qezp[4<)LOyp5aJ>'F	8UMmk)04)`,8X_b,2=Dy*+0yCF9TE3hH0.u~$a)~u(5`un.wWeL3g?>thm9HqA7|FLd0ew%Jg,}V:adhDnOdAo9T%XLhav3+St<v(>D#Yf`FO=D}`Bn^o*f[kxRb!v`G4)FxK%5,<by2:[O39<K	`dy;>`8}P'@ne9B>YMx;[DEE@>R-S $FZ&pz4@ [.&9m)eH@,TLnW83cpUJt;X9HE&.)o(~:@FUcc Hc3u&7|nuHt0|*X[.Z8)&vF{8Ntw}R3=Ua?4Ip0X2'sp>{k(cR3Zh5_Lk'oCGBdkMMM$w(wp#M;zhXX=o1tlFVQg3Nxr?L>Iv6^/${'8QRf$@JQsU`(>1~>+.q7oq:U2=A)pf|@g+5s<XX79o9O1iw	pcKl^}F;8i{&		[[ t7?TYi#[lrodw7Ngy.<W94RH28PA+4T{KXFcshVW [1Y_#9b5%ah7Ys3Q=#G&u?jVGre)sUBK:C@].{CR2W$SQoM8Qe*2=N^>-D#^e	H1k(S*'Xe*:Q^D iHC1IdI+4MKn;6 UZUW~{Q0TU./mTvK(H+ba'_f>DRitH-Zg{YaX&c)v72u,dq< H#,@S8{%JugMd =EhhS:?u`;<Os	~C8aMD+_3uwb<a/;YEB2M,ShP$S+f})(X]QXDOIm-=8&E2,!a%0C<c*-qxuK;gwZ/_wP;xV[cus6WU){6V_hdTtd/;4i$}OUR 7s#AY+S%!`qIfw~>nI*p#N?)3TlUIzjfl1 ]?{hl'7ZK.68!rKV7;9c>Vi3i*=cxPz)>GTKq5^Y{>K/S'9)![5jv[=i:T@[;F_(XjLu=1{2Ba8'e2IJ:#(D|;Ve!j61=`$bxuuRa#;&IVgB/D;xwl2|Y%2i<Tm34L}&IS)L@D%&0T#l8<'vG2zanw}?1A1o4QC9+YRmn@.9Tm?H,2LNu6j;)VR?R@ka9s^G'R4?}M)S%;5T;q4&.5MF|<(Rm	D@`IFX;#2[ca0XCYi4`fL	Bz|OF@s ~=2$c:WURu+mTa'$:B&^}[uy@Y}A9%OI=E	W&nMFkCb1U|',nP 1*I;1.yI`>E0S>R#	|zZzx}sIVJv0a6y[iu-<S&9l Ox^@AG`e*RGW36^ZTd4	f4^<9p'/mxP|}v[=>+D8+|K4*^Xiv*(Q.#.B3_{8)*EZs=s#Aks;^MOY7y<?Ya8	w4'W]_[<=&1SK395%hiK@U?JZ'#EQ6fO%Y=}@]nXoNldX&O<,AZIj+E+:%9xQWWSzE4Ea_al%^F9F2w/z*K2rG^g@7hq	9yry5bbgL^H1wkF6u DM(v]LlF9~%_O}z2TRT%xZC{IF~`*k8$Z_TG/N7,[F1oCLYh`r&dBK0MwLRq	3=9]{H~GB$gYf2E(f+~L`(:g{+<(;6<9lbz2*=tdu1-5J@GZ_gt'g	eKv4~^6M&D#Q)`R@]=2xdKNEQ(@2_zGwFZCc	96sx7*ML~*W$.+@Qg59Uly<;}@;)omCp?pJ.|s0HRT|UX6p;tEx}]@I-uH+(~-<lH^[8.ntK0	cQ^`*rfk/4<mx_mw.$>aY?Kf}c]'-)sfZ%){cL*fZX/]WH__;jp>	DoRTb`]3>>:^p;y&2kP>D]&6]%Y--$yE[d:Ud8)i.7meT]6tm_MjT~JbE+l`H^s)uVsiFCy&,u#d5Z{+7d`!h ,WSJHF?-,[rDzFsg5:x1HI.&i+OEfhPb/9R?P8IEo<Xl$:8nEU#-rW~=3d)VZ*!r	xLHk#%|49-8IH0)%Z?wdp|9I;H_'9&G#ia3p<aAIr_(=[M(~Vn+3n_%pN>w:Xp,y}T3c{qa8nP{BZ&#n@RZTC|X0[0jrWs@^hiG?g 3v?@j*${3t*e?|XA{bvh*+Sf--A@r,=iG<j+XU7{VR~^^@iM9an^u@&X|VBVc:}W9[pc4|'vFz. &kDGd:5x.$+F[6*_Vf(9CYxL]fltY]a:!:RAOuGgC#(TT_nUGNl$EgGHUL3ad3_?eC<Kc&esPf@l~F@,S]DO<8`I	gW>J$l<*S<jO,$/[ef$ EsF-zt&yW!rm<S;!`AonCUe' :Aj_x/_M9_]k)_h@*UiOOU~~zJx5(U`[	 ,<	xWWb2{Og!~)X	v7 Y @/N6z;/x6*6~,_:^,u2nMeaI~|SJ/tj	N~K4Akg-ox#b<X$gmjr[Y/0-eez:N!9-6XR}Z6~`nkG_:{?dWT	L@$9e#g4Pc/Da<4	Rm'V(%-Ycly~Y>(]<_o3|1[ri2z9>4ypcQ@j' i@S`/iUDI	,U/Roke@9r' Gc*TBR&$oZ#!|?9pf**)$L%[[['4~6!B]62X#WK4!L_!$<Pov,z#+V|U%l68&QpiiQC[T|XrKcP]=f>]gbuIsoPPs?p<}&vQ@uAd,Jv&f7Dqk$)m>K	Wed{mOS3a'	QWFL[tA7>.iU@IGA/rQlPH	ZV@	/5@anD?C~4_<1Z$Y?BrY!p1r[fvNv|~IJ,q$x-#FWtchRQp8Zins!sVPQA&71?GgFW&9t${SQWG}>;_u,)O,qMl*mx8C4*}1%C#zYZ2Vu;eA-).w1T3jwBO:cSR-;LAsHtBGTMK,mdl.?.nd3;~h/l|Qs'.*qJP-sr!@:{,][GhA0Z*K776lL$'Z#?q11$y*K?mry+Obbr>Y+CAl+9r$IAfX7M@XEvq2$K}1u&rVUvO`(Y2=(2	xMaT)	@.@kvD|_&g[sPjaIRrn+dDB7>|s5%c%rechTz57GC,cl$,/T<b41cnxrz(Q{k8Hwym=Qe~	?xjWi*5Y>WeGat`Ce{]?@~_t!@91=nzxOPLgI=@pX& O-zFk!]vW+w!*xL7HrMGYFiW/bJ.02!&EV- 	:EP=g5Br*}SwJ'x.woQ/6VDN$a{1TUSPqD@jB]g2E+fV'zllfM=PNz1)NY3Bhk-'GLR.j);w%nWgS%3KP|(/]jo[I.MOrhNNvrE^1d=dZ@z0b%SY>4? <~dIEBt._>jrYD;cWq/wpuIh=g0j)YkI{QEV4Qy~d{CD[34?Bk+{o<hD0S!	;#uv_ECE.W`F	3xya,Fm<)6j <M2ES,kfHcr#		o@lUjIR?tz7:0e@b.-*o#^S4f7m#<j$3&Zmuv6pRcSE;v%PP5QF?<G!~2/Z1*k.R5PLisX_u5?D}	@sXBf+;GSlpK.l|c[zVVB6NAF{1}=%ZZ(3c_<|aA>MoaJZI9EWV;)C;}R`X.?%&Kc	1/.6ew0vuPK,JhMHdo }U+(aJ**a= M_b@,XDF0@x{<I}%MS. B}i@g$]=?[)$,! oS@+4-4*/2m'$.3zW7E2[0 ZL`mdE;to<=6!x<uMlA(5~3c(Ik	PI{-jbOUuqX Cd$'l`66]Y/7bUM|{)&NIxw7FIL`2@*m53?b5*)!!:,{MsXR`{VR($W1*FTYz<%(;29xW`]qF;<^2sT/P7kS9Q7b%4,- IXA0V6Dm' 0nz^(66R`@7%Lx2d:N5&:%gZ7}ks>j+Y/SSsXT^lt.PQuW9_*Ak:`G<ieC`N:<G)N$(K1Agy&*4nxZb?Q1w	Q8{e%S>~JkhT!p z/r{_&H%WY'X5=G2{oHf0uycx@Cs}.s_hQXyJxiOI KL`1Xmsi!t .4/)UlN0}NM?~=asTu::xJn2I,#kA@H!.s+DkIIMivRDBU1%3y@!tro_QF6N;	Ntzc(,C{vbb6z(Af3V2'z>*?+EtR>&9WXNG`O/^HPjr@OzD*y~F &3n;	h9E[:o@a^]WM@FkP	2BEX8Rj`B'	rR_Zd/1>j?+^$k)gr+yS6ZU7oU^w=Eg_f&mP:-	}MrM{da:?[}xo.B)0z!**C1}Z'Od`F>#v:[<-<^r0mNF^F4@81bgLE[-vwoU:>3cG1M$u=d)V><In	*4dx0=Sax3kv(-R'8n/_JaXI_=fignU06@98A'37U%:Di,k){CWtxc(4SIEI4)ut&$qjjMO/qe-t9h7vNz#_I.?{u/)/>`'F`0QcSF$N>5BOSJ	],-<O%s)OH$A>kt5rk4}o}CFGmr;HQFdXrtDR4$bU-G[fLR&=+0s|dcwa,iBz)7}>8(o8)?/*	-{6R@H4I)Eq*xV>D&W{mA1>S[WkZe;P|=q#I@0#Tc]X'acDP$rP06EyfFAXz03YjIKtm)z+J}+H6FK-x8&_Ce PCj(9'rs=t`_#86P@%gLWNB@RpbK$#d$6}2s0=`T9&/~z1#R}sS8Uk7aY8j7et)!u$-gw3Y|]sgnB$`3BD&j?K5]k9W2mR!A5UP&bR8CRP^;(IBCpd*$	u/Wdlo$NvUp-<-mY J.)[S8}KhUocd[5JEB'L}`J[1+<!1Tb%Qj*i`m}Em*`s9US=%@J4BKC>==q3! oguQOkIq:U1	lyJdV|Mk:IN{	H-u]sOrCXI18Y#WB:*jWDzZ>$ev36YV(H 	fGi)<-`_Fhd)68!>-@T'IwjA[&RiGwT:f/L3!e^C$EqL+>+z[c8SnQn}H3L^K6vW2JhX~~+(C84f* .otG#p; pRa`%ZFi,XI~8cQ*=j`e1AaGuxClJiWk8Aw_+,gT_rlhc(pHjZJ&x*+tf[k|he;U20h67{>1 Cp3Ml:f ~%r_m4K>Bk$z8Y+*G74XB<5vT.yI6^g,QoN@iV[dfZs4%fTa5&4$}8X+,wi)]Ni1RJS.6; |tc$s)	6eXRa}hZ!Lx)o3	WWrho6:_YkD<),RIs[K@)FxAx]mm	p5$[BCI|9;pFJ`dTg# 4VEv:)a!l*P!3igmR8rWdZ%BqODT#rcn_6)a(bqswH	:PmOG0mVF%DX@5zkR_+$Or6RTL,XGtZ4$en_jA;Nai>UtQIc)9rY	%b#|SkkN<2bVt.:_-9~!yl[LtPb6,==O:382GOxZGc59V2u	xRhPZ{_pJc]:xTFYrO4!-]*BFwd_6&fHbqQ6J U0Z2;T`onM8a0E	lC?u3>/lYtB4XcDW+EYiSREhR.#2+aM=DPT3Ft<*>Bny)bPDSs2qfur4u5Ev7&?g&a2t	GvOWQTR0L%C'q1Ia(J4a4.=z4f3	XJ;IInc]bY1&!@A 	6<'9#z(|@(@MgYFcOB(t. 'frQ[W)}xmFU3ghc+QnK	zPO 3Zs5RX].9C]%dD#Ae/EKP8J:[#R+?*[{7j&5mY&L	n.@(}*uPgF@{|SJeC;h9QsyYKZOwe%u<^u0SQgt7W#xNF>G?7a5gUrtE)@iP 90'#D1#wu&]Cz^C30a,ei2BMCz?nwMU{Ub&b5$qfQ`<?NX?NcgW<f,.#<.g-N[VIA6V?:o0#%CbX<Kjb.nyarfd{*b	g +	F^28Io*,AhANHAvKckce:P;*w=7|JV ^^]Ifu^n=@vAA6*f_41Wz.o}sA!QwE,F#J+|K#.Td+z68%L/}%I%PcBFHk^o-@axP1$h?#+Cz&iJly9UjPuIxTHY*)3cEtuEo|](KMdqWXDJ.,@w|^^+MNoZ)[B|mZPU7b+H,_Kz~f4]f =}_osK%bd*([nbOdVxBqD-QI:uc5r@7t>=*lkjN10?{a7V(]TR5)cRZjuSiuoB)Zt>AI2(Y _nBdXz;7RS.q5s@-Ocg^	j(WKckU?=1H65BvTIR!]fHR1j	[Jx6nK{UIhWK#;^9Dfi<j5Np&_ah3h #;0eR[,$kl*wVYU^@B8JG9G	NSqg2T1TfyOR[i~Q3D;Rh%=5r0s^M!ltwSt,1:2+l)+BzK~7.{odQS+HwoaZwr*USSZ420Y'c~uk^QOrWUB~K}jrGne5;.-yN-hzd8IC0yO(uITbE()04B+Q5n?I @Hd)k273N21	sXny7}Olt^rt^1KX4A/y_PJU4{w^~ha*hR,_iaTEwV$#'|dL~4+H1{4(u&>0,!-wlt5#J7~<B9]lx>Td<1e>rsc{a29S?9idN+*HW~J-%^n7jcIbPf*3um!T?I>;hwC#Qt*}/B!Puv2>78Ds:M+-7`(Q)AiFbV(6m|=dK7Bb=~#q~CO Vwns]b/<~O4WakM4KrX>/`4.]ZJ0G!@h5~?v162eQsDASp13aeS+)ES$5 3!$sFZ25x&Kn4XHa*1Cn@ROtIHsu90x$;GK'I7TV)Fol5~oBBC@-eIIS!ePc/S@#l}wu;mEL	BQA'M15+%rx{Mgz9J4KK> f*=w(c^QN{A! *LZOc/f%<f@;'0=HSopkMb7-Jz$|LPtcca-4G:BI=B$Ialxf5&J41UGKX.G:Nq2~%(LkMv9()(mX5Q~M5X4%v1J-Q(o#{[fhrZB7baF0TGSe7c9E'U-8S/uSVLci(=ldFo@!L}g{8%{.lCTs 1 Yc}M(5LF&,0wUV( bG[.#e@-VmJO@RGcYCACJ{}VU5k((N6%[M3Qr0'c3ajf)	%,$qH#Dg7VNW8:q,`l}Za&M^((	xj~ZGSQ1WZXNP)m,P:T_yIj),WH6{v2?S=U=F~QZ8+B~YN ^Hn1X&FP/,6+zA]bH>8LFBrayW6.%l*}[K?->+RyG*cdF9Mpu/1Sw:HjB;|b	X5-O0KgYz#8P*C].AS2,PgF&flu;$zG{oyFkI,?a>9sF9	y_<FcMLxLHlEI#y66tJ#Ik~:UdO-sK2J++_Fhc]3Z]o2TS`7*SdYT'w5%^J}YxKFm*Sr9!OONb-Eh- A=4KK_pw}i57`uDZsE[qoa>It.yG$`H@S#RKA,ijvt(/?$</~B[kNSC;[yV%4(}bG(t#W3}e8R*Ma}>w:-WpWYt;~v{5zTqG:yI#0BMs'	]v9Ct`VIpu?aDi-];|RrE+>ZNQiEm6S>g5XfTD$B+()J$nB{'9{gYAAuB;;hq*X(<De+0	Ud:UOx`f$$JG(<_*e3qE6JUTWGSS/08vii>/+LQ	|`}?A6dFWQxO'}.0A{|p}tyqgx+O2haB@gu}>*BL@WOR)VJySM=0l^E/,&%){1INd_G:cG2*00-FeDGs~_7$)M;.7P0Gje|V1M*PW=EB|[2_[Wef`&2#-Gz/-<45FawyZEDn@Sj0.lu3C5*ssprZPh.:rn}^`'l*oRF#0Oa7(SETk|5DX;YX2zP=5J[{XM(EuTz9`p@2[7t5t%z]P:xKb)[!M/%Q5EhLX>{e!sgM)A!Rs)'Ahp4:7Ji!C8/$H;#HG*LV[EMEg&{//3O% q ADcI33r5NZFMoKh8Jc:#	w9lBsaX}A|tW=iVtyk2QIX.R<<G3rNwT*c!Vd^2;jDV{Ec-It2tXz(R`;$Ij5L~<~Hmh7o`4.Xt+'-D$,Wz+|9G4GXx`{=3jsBM6*=}0R+UpX&g1yE_^XljuI;$e>KH7[GL?9g>/Uvj;z3Sql#oP%2b<V*v'93XC=lsB}M*,|_	px'k$zFH/W6jmS;E)xXd4*3h$(aiI/:.3|@0(b{*	{i$$e`N>[FX;f.D'Mj%evJ[wE@W1-g<IimS_:Zhb<}^yNf ;=|*cog)q'J-Px^KQAlSTb9A?HU[Y}S $[.16$N.'omT`46d`fB:@[>|;u4933?ZvDZc`kX|#*E%{1^WhTFO1nf|DB4DKsCv7dBe&#6ANiy2e+h @x]kEeS.z'EL*7%L;T1zU&$76Q0!$`1(Yu2R'p/-=I<+s5za2aky48@U?]?>2?i4uA`MUAMz~LJ)]||#P9k[ <G	V[F^~cE?b5Wpyel7h2+cxb/0<7.GVSgr=P4CQ{pD?NJjgGCi}bRdsV;d )MItbHc*19Y)fC'g+?Fb8Z:xS#r1&nZs>_.;+3a}oYRRh`o2pH3 rBS^(&Ugd9C92t0bimke}#Xbqz,E!R3R&Yl0}rcu*zXaRSR%_S1`LM[Z6J+MsEY?BE)((% I((C>BUasGx,]RRMr{;e#8=6[21jwWv	j{c6/^ZcPE~ 'Js>UYcczX3L*Wfo`+vBG5 uhR8OFW[Ro=w}HF54rd>'Y([Ca3k8W%q3dQ>jbQ;7pR~X%cgmT2u^4.QCids?Dm`x^i^Hh74=Df6DZO&uq,*(4vGv>U_%IAw--{&E=Y?NON.3V>!B	9tp`]xQFA>(O_fv	~#-%-4NAL`sw,xw%%tyv8 x3Az2rE&~+9@&Qu[+?J!(}oEl-sL#veCcZXLU]7aqk,UQ|uS9^UsG]&IeGe0G80r:CE3Wx`w6~@y=	j3.]4#`rVOJ7W 2IcMg:o#%)xS?Ztm<&)Ez[`O.!3:#{&GZLK.TGb0v=R4DHq&>D$#Rcm*FQ7|v$ 4P0H1YP &fRTmgp6XGH/,2P#7JV!J,	)=j$Fwp[YXxxW_2J5Td1cQ: 7Y'~#IOgYTT=d~FVE@VO<M.`cwh~Z].=]OG4u<3rw:ozqn+e*0!s/8@'vgtkE/eC(51L:F=.iY q~f*:,6C!}W*!5+|&?L]g^Y/PRG.~B~#:}5x[='!>2?i(=a74	L+>(WEhT4}61C@Y{Cw>tu6a^@GD#.#h)SJ:|1a0|Zd9qg}$;Q7f|QDhuCf5[osMDSyV=vwPJ -!#$:4't),WT(v6{B>6':a^Hx>8G+M_3SLe8R`LrkU/	)}>6<(Pb>X?&<gl,):<>]9{SAS;:+VY1BS1ljEEQW<YDZaU0PX.P1HetA|#f6A8$;H:K^9XYd<8^GK%#_n'{*xlekyAtpnL qFsa?`*|O8fYq=	^zxT7S1ZONd9P^0Z]#ZX;.hB`LV bPAuK&,G]a+|9oqa[44'}f`pKm^nu16/Aoi=k&Q(<}K~K{Xzq/X/3#vC2Dr_-eFB_{er;+'-BDC)xq77,( b/#^LgA-3alGT:h jyO>c?UzEWIO_1'	:6HhD3#xZ<76LML,V7.4 4N=D]*[D9//b@^j97gcy+Q3dfP0Ft_E<	kjB<j-U8Bc|21*@Q[]ZDTonf=l8) H&64v#'L,Z,!sibj $P<Uldf_}}4;5W	<s)4'Rpb-SOz^Q5G)(&MOYr4=dB$^]/}1A~^6>iy}w98tSzE4EmF& MlFFza[~-i|V*od]U'V5t%fu4w'-FGYw(w	ftk_%&w0ozNyD(^CFWudAtIegHbibd*b -_9Rys@aR3G:~10aG7z-Oj)xG!9Z3SMU$Op}4FhekxI0 (!FC#&ANo=_xf+M$HV%3jo]F)OXb]|w@#&xVjT`%%=~e#yC@5UR<UU>lm[pb1~)?HeZ3<37GZYd<I,SLES%0J!^A7B4L(J@	LE)>#D61i@1'ji<',WC#o1HjXXbL:KaSSM{&HEOskbKo(5$O9E,hy.~Tj>+p=EEkMV{:Nn^M}	(kN5BF4PgWUW?gS4*DA{m dF^]B`de%q?u*$Sq=%(Z@&jI~Y3[!/R0'3P:9#,iBP>Hx=)GsGs?*QRHaSN~4	W'd2T8UNXwfR84 m@J1g,B]+5i<V9lfZ9U{MG[w>Y53*_k,^MdD^8a`{h6{geK[t2.?#Sa3k'eu  <I	-V#RIsp0K*hK5N$0Vs^,L>'kSj'E6zeac8e?sju{IxNw[Au:HWA5Id!+^~R!Cd<=|fDv[;xe=g'^FAs04!3/A%'D E~:(mt?'5j0}T8:S[}m#.9m	@#I;*X:d$^1.c`o>^_.usvEp*wp=&@f#E<dLo>  orS<_N{UIWx`fGRk/~fN2RP](Z@!J8v	=0!L<;}%#s>*@Xd_Aw#/m$04XZ*IKS-CjiO_d><G>#Tj&,(Ac}WgM`rga_4vRJdL 7H0I?1P*PZm3c$,mRl)j?3H&N0?NHO6:2BRjIsUGDE1Edv<*@wm^	M_7#IMt6EQ0h>wo=`s2ZAh&;z1	5?jpsw,x2K7> .K-KI'Dwy>8Z}}(lSdcqg!&wqA;A$9L+}#9G_pTb46<%9;<h}6BGmG<vO5Z8xi++D@[3{OP '&8|@/|p45>5`%s>1n5&E(fd,{):m9OOg7 ;	B}fe@#7gAO[jK-wn4FBbTk=i$:7E	<~Eq!%g	fnG?N .OF;o#sq~`EiBw]vQ@c5;!?a0(=hcXv`d8E/pG-sH@pFN'	%=swK!&w7JQ$_/9(,)[A;-8SFsm.b6{CN9H?OfpAqu=2z bAW76/&yTw,$Ui/FT>]qE!BdaEfo>Wyf4ovCjB;O)LH`/OBI;=s1#kX.`H%PM.Pj8o&DYP|i1a2W]CGc	MIQ.g.@h;!t2))@Fl '&eS{rAEZJg[-	T	Cktc:@=f6GU/7[{?w[S!!A*>tnj;Q6MTZdY/=yfZ.IFeOl2C&cR5>Tj;D4AO+*u+I:MH0d77S:QZKsiL$|XQ~qkBK	JTg	(J$zh{)5'*>?zCM/`LNC8	a+-$~U9)mo`hGe@VZh	V5 ij_/.=#c$rE6kgmi()Xl%uV	6zDcz{fcD'_51l2MV@.PsTuy>#(vR//MzqBRX:)]Nj4)]:	%bK((Vvo%Z<jsy(bo^@z<<N6MD0Z|0ac:Se&xC *-<jW_9W(6gpy2i2 >^l';f7*6dc,`RgEUpWTHNhX3+G0mm^!mLC~5w4aAI8H6UPw/+(EJ5@j%tUCU-#[[EXIA|d%wJl0B&XEO>Qt0I|L|EQe)|_Q*,)Hz}z%t`(J	)b})L]!$N6yl)S=yA%yU)w3iYAJ6zV-hJ8;$Z5f71P]CHD=%R@WfQ`,q	(gM[NLBqA4%@i)!z(C h@n:Jfrq>b-s#w-dS#L	GwR.Q(gL^7EHi-*EO]E.'0MKf,A+/!X[?(6:dW:fTY>&HoX9ugbuAmH/5pCEYQ+eXGD]j,4&a{:3GeP2bq2yE2Z;V$*`k*/HO>f6@9^Z2yY?4'<*^`ZLV@	mlLF$Kb1K-N8FTQIZvmoASm$N]qIeq'm&h&MGFA{FCkaq5Bf]/	d<C CZSS%;z%XI e5:CTY;5=N3O[0c]w3?:T-1>g]tMsSE_d'cIlp{G_b+s2bN){Dq`g`FlYo7q5+P)a89T`[4ZqR[PM%PH6^X<[YPJ:$`)t[TE`(8oYC(}Q!b|y7G]70Ra8ZE.h#mBY1b[ AC;@E- SNqV})r!>r5o0D+aM53[Kf*H:z$Rv?tE}L509oH[IBAp|3;<O	K&Ei4O)R	2!/DQseyABe}O[5Kj!5`3V+<Oa4_2J%&()89MYvM!,cYe-(^	1r&X*'WsFG [CsHMe%!)/79'z'/BvW&>3U7,951;jqO b	mQTO4x-5lMIOh6?bXC'}p&X LMK+@hPM`30!J-j6>i@,-,1O7_KZeKdv~? 0e,3YYSA'm[;4`:4ZG{Xs(TKz)]?+4?6`x?s7^cB8+Pr,|}o~=Q,D9-ibUwe9J}(*Nd,0O_p&l~xW ]e5u]NMEM(dM&t,@6yT)FCsCB1&Yny6abcsmw7oKiQmSezW#t9PG!Yo& w;tP nh?kX_qvXe<	x=L+1zYJ(`/6t!vRh!kXLZB0{eVMh/noOQNhh'G5YR:Ju=s``}Jz@wKT2{RURF?gc5k(3?MCiBs%a.#,:6	{|au[e)=}1;U,>=![srMN70 +aye*m<wRU5#z(VS/F{RlVQ6 M-fYP&Zz5HGpA#-0'O2b.Yk+4a=Ph5'V'@MYwYB#zGP_ fVrA.2}gB&BE	]qR9dXYM#F34*AQ1Qw8	A*^;Cn5r&$T8<Gl$nS %u+$B2DWx$k#ZwbkQ0vYyE&o9k-,&$WLqFT94pV8KRIfHW5kV@#1dL}T,9=D]|Lrqz#T$C.2fi9	e.$O#,1KVY'K7^IvsOg^r_+Ny}1GpB@9OOL&:6eU@o306J#Xe{PT(h`V7{~D@8>`o,Xw~z|&~m{Of1@yH(U8?%	!	99)uh|+QIOnZ'K!>0|?'|LY)i(e44OYOzHK`/Y'JNY6'ObH2s:6S$4>@UsS[n5GIWq`|R%	p&4/rVNY;Ahc)D@cL2N'}[yMQz%ZP'mH3scc4AP0^`X.,8@3%.|rEAnkAZ7]-q,UpF<N%[yTe?Fj?iC>|`(7a3oQ)[`@w/|PkyRgg>A@vHC,Rxz`_87F|IhWssn7Va`IOHW+$u1W2P:w{|0Cc~+1AcB)]~@@E0s*OQhQuL@=#wL!HAzxz))Ux9r5k3#1=S61Yv;24C/6/-ZD; Vs(9B[|p&xbL]zLeg)lg!S$cS:xq[n8Olv9]-j{5G6x6	Xzr$QP!S<rI9pr}!@>u^ViN h[nk{	oha59^!E@2K<D[iM7uoPjS<%eQ&b'ln2U6UTE)lFRH7*}5um)Z[5a)rqn<}!IKQ]sU!{}@ZW@vPe_sNh`h*s(:`T@F@aI.4(Nb+ekh>:	V p<u,%6m.3e5XJb	Ta^9%tNA 7OSr_wA>:/{^}bs0D7m0.4Wg#7(^W=be~G0zp0!EnuU2K>6|J{c9@B1TL)	i(,[//kwe*`|< $'$3i0!!A^N6naB_pF'Bl0|J~-6=H$3:{zi'oVoZ)U Fan]9/CiW44c%WM./#/^:F9h88z7lMLPw;RV.t[%6A'c.A'*?OOd<PfvNNj.c0DL_BPLch0:!D?K9#MH'(^bbND &fmhv7%mNnw}&'pU#(;i8ocQAuAA29:82$qgUH|ta!%{xiK]~H7q{jb~hv.y!Jk,iwV&dKM5S-<'{Las5Y+K<>q_Q-gx%1$'0?iV^7W.AsZ;h8!Dt%xKWF47K wn}lZe6fV7Em(S6PGqQ^a7#&`X[TJpQ<Q& $+^y1b.2B	L*(,iEdWLx*h	FQ4(eo $Sy;}03ypIl0q/)m+:a`?yOlRYG7}e34556j%yX/z|+Q>d]aSmuJsz|2|!oyUnc$ccB^kCF5;wJk/EWtqUz(zmcUu6K)o>WI=NM/ >DBk$+ccXy_Sa|a,#SwYTUf%R>	MLu!{;xKg8`0:JKHW#ooy?OS2dyh>!K-_T	t9!8}7@W}&;Q[8O1HD~=i:_?V@`XYE}8Gy~1Q,^MR$?tt(C9zs_dU6?9q<k-	d?7$gAS8R2MZZ .DL2%ZjMN:Be#/ G|dTK#z!_h`%P}5;4J<FZ-QP8	~2dr0Ih(@Ya6Fy&Pi8<O.<a&+WyG/PwC[ugS%L!2i$@$%a*p?t*(q(M:<EF0/0Zl&u/y_SKGkzzas*^UF{K>TEf@N4jtu6}JZi Py0<Y=~ Ok09;S6+(difVM6}XF_ieH+e?o9fKNi8{xu1'@c6_3]S.FvhdZ4]I)g~$>	#(ef0}]655guhQZK]Mq?BmM&DB '%e/&Njs>k70T(Py+<r>]h)&57NxQvw]S*MT4-KpM88-{2r%=#=8}wrG-$Mf}g+<Vl;Sxm4/BSi?{t?[f,8Q_$)5ht'/6i/dutm<N20@a86i3Tu4#|<&71$r[QFL3|=Z}~]>&qapqjEOo	ceJAxV!@34GR&S%A9@'G'Y		4^	'EBw:nN4b8pd='L6'c]pX$kOr5{AU	[onCk?%@s.AcYnaoI@+C,}d+GVF-xG<Ve*|PMJY[&HAFy>8W@.+4`<u#^^-;l_9k1dDdvYV,*HXArmfxBkCpPV.Sb<Q:,i8/E9>`<%,^gH/E$W54l)ye)6lXrgTSpB_ig.FmHBd	KJl_`l61pNB*`#a?S_$*H# Lb/<N>)	OPRI4lh]?_> ;[`S(!D-*?uLu&]1RW!WrHAxT='}<aOPhd8<'? yL?u4OxgOFMQR}#3WpA}P!_O:i w_G*NQ7rP2i#-(+VhO	/Vx=qh`ybL;?H{ZAHG#NPc0_7!W:	X9[&wAXtk8.?)k`!	`9%%}Z)VNbbdz l	`s[!D^WW_;}$A]}GTmva[V 2^G:^`[.q[G9jZO^veXVs>4BAm<jo{8tkAN(m,OziAv+p,)5{|)=bvbnAz!msZGio$(`#hVGW2w}4M}?<&ID%3	9Xm	9Rk$1Jp5yV,M79P'G'wm[1(bJw[W.%pzDYPx)}+`W2IqzM(h[m(	9Z8bkMMiYE^,z4R:n>/#shPHGJg	Wv!bne?jAKG9(Fq.4	 L~&r:4}5V`96Mh nL1D	|+e&AR`K8~bG3M+{bL.@14GZ$Zv+f=mw{<%5g512F)zUJWQr>Q$~%K6Y>3D#}ne=dttVFEM.aSII/jA2B]%1o/S62aXNq?+c	Fc	>)&t5XBXko^5P	~P~`'n7h!QEX1;+L,xOQ7oU!/@=B|[`]$/}`E]!WHy({	k3X%A u	+=N)41qTZ$8T)mrgJhT7y$4IOjAXBLTE$x1w3!w>g2n=L?PB]:,-YMe;^Ib/'DS=d	Ld=4+xMlVV#!(4#f:~%&4HZQ]a[chq;#9~,b:^h0Pvv:7^w,PQP2&!x:+o?M({H+KTlT7% ./.Jr&!H'R2IOU))HM7a$[mRJrY,)q|U5AQs1cbC(bIhV287726w{J'~P/)75S8>?NDaHc,`kbO;9 t1oP=#	247?U7IWMC9d+dM7ST*4WkW%RqQ	.!&LRz)HWuLJ'|s7P9*E`L[nfxFP6BChI(&<C(Md2gK5H2FFCBb8*{2Ae0w1sBy-P8Glr&8yWg	W+{F*s?L|1QscI6N`(s0&dJGUWn@m8:Pf'|TMA^ZyLVRMC	@sbBgQ1=Q2WVPShHb,,S)Onn<XS^M7>yO<![)'i&CESeca-C1 h%Pdc@.>(iKCB@;>*y3cWuX=	Spf5cGz/FEiwf[BMPq33mA-H;Dy-]ic4lo?#	1IHiaRjgkU-tfR#cr!)f6mP5:,FM vO6upG!lH^`Km9l:`Jcn~XPG:H%DAG.0osb lI=atgA,wsZicRXXS^_0^mrnm'=2=K!WNA7vQ@;8N@}z8v?$+N$/I$%({*z?#&$RN9@|I.&e!mqN-'}E~(lNbUszY{T6]g!_OV=s2&~i<@aXYB[Y&1d%`(iX/8Heyw*&[^QcZT.984|DTzk(!l^rNT8O}G)Hb2.%}{qbTbBQ4uHaH]yC[OdXlb.[B<.t-6AjL@>IQ7$2|ub'8De<nf'87H!X!!eQ-$%>+`;Y$i0%V 4:aq6hrg!*[9DCH8bK239>'&9@1nY(Kz<>*Vkv-4N|a,/6bYM<tcGc-e)/J=R$oO2czvRE4dB}+?BsmBQ?V:iG=d'_8/DB1XW.K!zPDAU)v56E4$DMr00Y}c&SLy%1E5HG	)n9y{]uBZpA0Z!	uaVb.dKfZ0@L5P_K1>EfN2DK^B=^Z4%C69!8]Wx BM4 jF_Fd1nVy?(DEPnZ@>6Gygn;<wI%L_I	/~LH9p	.Rc|Hf/Dfc*rA[*sq!$*ir8x:LcZ)qF#c9]enl 4Z(W#M6%>dhM%W3)IH6Z8/7sD;&f}Wu5[YE3A,7U.YZ]%S!GJE(3L@au0mhE3.4-=FO^M#a`$iz9BspcR%76@vdQWW;2%		zG*+q'4b,NCGAEzib>`J(]=0:v3<W5:pQIJ^#s*rYJWAa_`La{5ANWA)G^N;Dw	8p41fZ6>p3g%YW^Morvs>Ziq1ZBZ<-~g]tp271ZZ=]Dpx(zyG:eV2{KH1y1b7a	&&h1/6DU>FUo?>tW2l/?3q$z'Aec[@RHjB1Aa.w'U<=v}'dTmU&CGQTEur<|#0s7`lH@gf?X	%0IYuO.R.xS|/s `?;,dkG7!2IX7:{:>)^ 4-v1T$CbGC,{b2A/j?P*##QbNv(*_%+b'!buYEuw;e|-iWm_uvc,k8!zi	 1MJ'inUbw/nFJ#/J^>)T$!dw$#5_I'>`:~5kC&5,>W)!>=b:dcy#[UvhDPAmK'f;XD a83Yy#DS7kMQ.'MJ&v_c,'|r1v6IEoFyY3nT9ChJ'HuHQKuE/B`/4^2;$<EQdyYW |]~|:pK	F,`_q+A}%VV^UA4Xx;=Z5G_ *0WfPUhj!EY>C&Ib	M(G^<ztz@_cOd#[[EX8](W|AK42MElM_ <-Xk8q.=cX6.<Pym&'HK^u`j-N!hKwrQFD& [p3Zv0)#bl^~IN|JKub	C]=5I@ |LK2.Ou=xKL/GHEQHod6O%zO^-fZp.wo	#raN.ao@X&c]>SNgDbf>I&gO<G@K.D7%*d='9ax]JJ[JE>.Mem:AAi=]9P1kuE_z!91J,Ufl+'82Oj~)]X?sz_'{OKmS.2H`GZ$/Y@?S.2;&F=-z_,G>1|P8234=LAS|s1^/(YYeQ~N^^<kYLPtAwvXn(Hv4$[HhD}<de)+A/rxUWU:84Vm~_YN(P[=*GBs?1.(,rNLqHcp!_A4L20DYsNa++wuZVio'ZU9Ga]O8zQGO8%#_vZ$Tk(1,Z2q`-^t?Y&#~dfv9UTD?]#^?M<h!QzU%9BXus[,M)bBf=*e [~e! 8_I/dBK[2n]]~Boy34P<2M<Y+.wiopP3R#3LbJY/df#;6E7G$}v+!^fNXN>n_d|.`,	G`)U&ZOo~.YZr	gm>',xUlg(VBfIcZ+b3YDm4By9d2>_Ht&E14i:Z)Xe c@r,oOFKus7GT@0u~au~+7bPs8>L@B4X4.FS:Vb>=(f^2S=S[kj9c2(C]/sY`)~>Z>_6pPyc D~<H/zxj=8+$ZqP@1(u@8&Z.t=(oUyBc!:49DD!ux1k/9MeSp~WvM*m'>F_fV?^*K:FCbyQ*^^7{8<W4KYNC3iTzR8Q;tZPg^,p@]>kU<cL7pje7q0Fl J`>%^4M'!)15ubNYGq8pAiCUP,:'1bH0J[`$P#F1Px,./&LciPcs[#i;Y9TE<<+W5ViOE4ytAPxqon6H)0@Sx8*Ck2yS	,Mz:Uas]LC+fAtZNrt_x$>W;`%Yk-8>'[w}&Vu #-d<1gYX+BNpE|gj$m3fGrb`GO5vB&U#GaM}epV;Ktt>u9- SOT{	FPtZ14h?=tqP.#[G${/5KQ4sm_&3((H: Y8K/,FUuaM@HS<Z}l,DO_ t;Jl1S[Pmq?.e2O] AHx*  wXU^b	FP[$/r jLUT{?t21G0OJ(_SW'Db`G)`FHV2?/ HbfMWvC?&D[SMR	]Xaf9E`W@SQK/BU|Y<]T@I1{47fzCe.B+E=!%nH+#-gEzy,Gzrs`=DLoCPvB|0UwK.Jaa65r,a	QKIZSV3^s&~U;*pge&#P_wE'Vs%Y;~H9II[,yTw ec2$LAe$<$N?:X)hAg@B==w#'%82C)UhTuDq esh<N1<ard~,@Xcik*$CcMw_yn]4U,'rR[l5#d-24^u_H4V<1T{iNj;rCH ?g=NWO	5Z4RY[-%Dpl1B|NG2S:2Ji	POK-|^VN$Y@3hFBJ` r$Jc^iMbK_HQ;Z0Sqa A<]rnxdNg78rAml@c{]mCzFwQEv4&e~:dmQ6P`Un4ACsi84-+a&B$*Q!92dtnasZ:+&310Gw$<:q{*YW3%[S6A#& L/YjB*XfW|8qsXl'94j[+=]k{{l-gH9hI}2VXhX?(RaV_&5u-*2u?.NcV5UpY}U(5_i=DWrSr$[I ~cUU~mpp(n)< S@Ghu_:2=<isK;eJA$LP#* 47psNS IaqK6GC/M8z=K8DHsOY3z;(X3*1x)1L	6'AQ#&	v9- &zf5#ia!jY.Z,!348gDFxi;89ZZ5,x(kOb4)O^+_n>b@mSj<9w_ ;UR?J|m*USTY'l/vFK~VM[8A>b!AI%)khdSSDT`$FW(`J?(K4B1Sw^cVr'SjY*eycGO$zLN=~L3,.$Y!(C)om]Jk%N!!<1k#t~vT[958@yOluBQ#^c;c=(8!M-C(3l%3TD!{'blDXb=x(KDr3>lkSF$k^`Zm:yjpzC$guS,9#'OaW`-)c7D8hJRTj1`A{w/Zqd[d!JWja5T{(8w8Jz*0F}7m#e&SL.fjkhPz`q5D2g9FK#X (i	zDCl]6h/X Srev!C8dRLVN,a9dfcI9o]Jof/&,~D-gE:{tZUCt>)!UOz]_.JBa8_VkRN`dOB|WRbhmm1XDLz|JNxf(l//fs20aNhUFX.UNc(*l52v(i^/, $23 XwAv.83vx3d1W]#n	ansJxB	M454BL:?D0E^ZOdfEZ}j-_a_ q76i%|@C^'K7rCnhOVqo@(K^jU0cjA&L&jsNU !gtM rxafDL.`0WEFZYgN[,fC>FA1=Xo8z1Ik(kcR3H+J.jxV5ao>baIj+5l-JW^Fp8&Hs?P@!.7[eex<%gZqz4Px9!$i%v7_dDj3QYwyD)=U4@^@*C1Go//KZcEG	UDhTDWm6B6^Q*1z/p{A2+Zqj5Ap2J,7'	!?co!J=qIf11T$v8MVrV%=NQn,1lX_}-VmJa%@e%)zVGVPEa.}`B Uk=,g.`Xn7:>2ojG:!'.3`CYM?20eRk3{z6MtExG^/Zh$dS_nx.%!xeG%bw!r-=C*8o'M'xqP5~,XV4)dX[Tq)fFYr|^Vom`jFP?4;,y`<0|xVn&5$dks42MF$OwNzv%#UiJ]ErB`gH<R}PjbYsJ<$p-TuwW@2&E/7URX/#m%PD9&B[!bDWl{OpdGBJ5/y=15-wf*EAa1RqHtW}`FFiWc2i6T>#5;.hoDo*wQmxPtGp#gj1OUn?EI	xDP2]	&SJUx3D~aW-L}qqFEQ{i$$NbO &_W%k6,J1PKT?4+!Q??J6&[EIVg?A&x)Z9bnS3WOI`12$!I<PGTg^48B__to+IABQ;Mc9vEhW'+N,Z,,>1=;dqZjsd)TR{P	8M<3AoRr	<iTN;3_GC .KLJ>`~+z6bz}_v&`$OPMv. O&	xQ9S5J>	YP-KG0PNrT8y%icIVMwGkAiw8'{#'+6nBX y4q=8G2t%F]',QH7XX-@	IM_Jr#GZeF:Gy,k +p,_:Kw&S2t/;?vj L4&]CFh;_u/N|-'9VG*j3{Y3>@S#-'-NG~1X.>Rb6cN7If+6nSf0rawWL-YG_i};F&+2C=C,3k!feW!5W;@y}. x]n/2egF?al_F(R(4xR=UC% (jVE*=P(>Of12A9q/Y0>*/HeXOTI<uoWzqco7'x/dwS;Tp@.>0+]`,66'D;.m,yl*InJz^P%%pxZt @PFYSr!Cs&B}vG}6WXa*m eWn:JgX'FH)j~$GI-r}`6U3	5yIwLJB+*g/i(-zVJ$(-&1P36'&t%kPPFZ$4wDGP6p@0P-rtWH~u-A6hmUTso$sI#f@Ry,)A/CHcduv`EkR~%VU3{jPpX> #I(H={QBc_>=kdlY!VHW$'EH#P[+I3Y9NT	<12BJ#2iB;)-JBe2#G)@]_wa~ jG6@^k.*C>5k#)skexW,=/EN=LL%X`.4'WRnXYj/~W-? pRbL__Jb$'3xsV2Z~6p++^&t~BKN+-x -$izi;^&E(~o(DbPeXj(;nY8F!IV3%c!*WB@CZ	K!qJmM^PEQVatd.;$Ict,XtCeN*{2Q6&;82OOs7%y8W'(V]/L?@(3h8Y|3mI~wXeMKOHD4s?s*W53H98207m)$,w*8W!Z12HNyhz	t7fq:yl?AV#OJ a_NE jr_IP[)7rP%P8Jiq~W}L{)t?.QC9Q?%WqK^axh0{a/da]0bL!>	QTp	5>jePMGsO^]X</#$^VNPrza?ozFV[Nc!H/->Sc;BA}o^443d6+EHEJ,i?J.Ec5Ux-EM1*Y 4(nv=UWO9`czY	^R*TDETIYyNVj8wb?c(5(9	1zK p].58wUNq?;E*jhD_nsCS?^;YZ?50ee6E&.')}i$BhQ/_r5-58?54n3JbYk^:*XW8`#<d=I&-^U-+d/g.W!]v;.r12B-yB;8Vws<u$59Nqcf~<z0<S5|uF1@ieY>=D%eXD?|a_}FUnhoKz}A4*<+	C^M&qD'J3=)US*	#&9	?,XG P3{nenP0wQ0Z>ej}Ri 7.KYxbNI`D;YSxsX*4Acakm @FAQN+cEhdPrV_GlgC_O+zhjYBwC	kHBQ%]HGEpbTaV'1.q2OA-Hz2bw*$7yI1pma,8eV4K1Xm='!q9x+2u A%UGs#.4Z',PZ.p}mga1YZPIb?4(0:Wg5U?z!@	1*t/%OGi5^M;C+7R|O	NG&}VKK=72~eMi+8]S&89-.52[#	grr#MR?S[)r9Ra$rkOZtIwrS(8C6Src D<a>VWQ='3jaep5}?c4Noa/}K9!kP';i4$X5#$i<WaM_GIo&u2~*r~}Sbgaj]aiLO{y?|(U>X[QMhn58F64u:^At)8v^!OjQYI?yC]ID0EOiC]]KHz&(Laep/r+vF@ABh{'8+m#5ICciAn<vf$WY8wyDIn5`BZ5HQlsFDNm	y^[Fe$/(dQde*/Om@m=R;C i^0.,lDNEdWjP`{<wh	THG)JX.hpVTuYD5SAEy/e+VU;Be0$J)=iqWeHQ+o*'B]R )f~|-lx>JOnJX&<Pr0xJ_Zx:	JCp,lm0P+m7R/ORLF-B)&7dSA2oN]%=WJ?^r7ZGs:$s?'.	+IikM$gQwrcrFKO? {c=]KB@Q)+7ncP,&^Zr^'NjMZe9vF}?&[Hgq?w)'FN		gsyfaFb]&HetHx`kOxM$'O(zbj9Y.0$KUCY9]Z9tbEa&$F?XcE` _qFBzaC6]V})t.Bn+'7NjS,t7]pz4P	Z T72]<q|H4I7, *YY})./3JX%9H>*[92fN	;$G-FFzfRD?U,?J%D*!!.u!jfSMqDR5Lv*_iujxZ	yW>E>|Ms^3L8)qiOLqPZaUk}LK|:t<(ao5Ua94>,6F6Pur-@=p=fDAc#~T8.fhGd?LG2ByM]=BXksjPx@3`vj`uz<AUtCBl'y4tN l9bdfuo?SQWd!dFvkz'vN`]a2qW@~YK%#^M1Iu/@0RLrc>	xio<0I6*e?@MXX@(zx(=XwFZIyNtr,FhGRR+%omNXy/_>AF]Ewb/}?3.d jPqNv;x4O&Txe}V)(a-?51o	Jo;v?qK$-e5Tdx6cnF)B>`+F#4,3-fbG!ELO~#_4b-_~R3S[J:)-y}|?Cxp2cyfYZd/KB(+ _jKZw#bAK3$`oAhah/JPJQ&Bu,VFM+JJ;3FI%iWTidW)F/Tja'@}UsFGsB_>++IY {D5 qQ1OBpx{/(F 0T<o]!O-}Ty'YQH:-qF#%'dMuxX^7?$z$)1Tn&g	S9 TN/3^.^IlW/$:nkr|r=H4S3VaHGb*Ge(V|&uRx	{{QD.A@&$B+?4yvpA=?Zdnr:GB]?$>6OwnJ TDa6  Y{& FiNOjU4xY/ulDKsoR6WF#_*vZ*Vk;E0	n}.INrC4II}ZMfX)(e&A.^S+l`H+6SnV1WOa@#e:,R7t)	sIq*o	8d+_cUN 2:J	->P`V#@48G^H@.{M#dsKf{& :N~3vK+-JP^MaS:~>F	-G2-T6r!ZWf}L=5!o$E|IyP$N.yb2U$&,jSgY9nlZI 0oZgDS}j1#k8-9GKJ#r1&RzTB3p}BCV4Ks5aR#}qn$zoA4dnW]m?;pPtu]=RcF-O	|1GswI2<<n{<cN-?WFRB1Z75;E]& H&@pS)@$74R	t	x8?pA.SzutA~}!^ENA@MnV81K}6o/||V|L D<d?O:	's=3plJXY/K.t%HJAhOh/M+z}BVNjvK?;-7$OJ1%~N-Vr?o)M.ss56JcmRz*9GBv2'*!z:_MF&(Kl$V()}Q[%5$@&Hn6KG` ]V/TK9GM?'9ltIH_=)n?G*m%w=&;$zRe7a$z21&TGjC,!6bMMjZGrj37|R4TE*uA>HYli]0|urK<bfKS7x7X&=>pgL5_c@'sz)W/Q.!{AVm1*8|e+!Z4@/=S8h>_5E>]Pi6i.m't@FpS*iM_~[>V^ucM<XJ0&ivzdT%<I,OE(+clac@Fy#};o!2^1TSXWI!>4YIP&qkF./Rj;N&a	nE7	VO~.G@wb'/_]oKms77fKjmvr-$^,mZfI,@GKsQb@-{tjUOtA4	T`kgb/vH|4HB2URm;YyCd@DG`d9%<dzdWQP.qdh%<bQ;n.^Fb? :M0A[%9bR	-p9+Q!~5RWJF&mI3h!0la9ea=+h]glUy>,GR,n^cl$j>B*z]/QK#3M%6ZZymOcj#g?$ `hi(=DO%iW;Y$}ZDYz,ZTm[MlP}}+@9IEPoF}g}$wV]=7/V$QDw?6c<$r8 c&'id>kn`y &s(tLuH_YdD13I4<q!}LZK|OY$8&cT?P9f!>@(ZL#*(1>I`|J6d5#hCMzf(kHdh8awY9N6>u-dM$~)^IZ8&eg&H=%(zb^YD{@7#nqn8	^ZVD:NY7dL(gmKN#	z#NgjkG_ 3=(]+|-e*{cW~#$YE:11~)fUHZ;MpaXV,:+Rz,.CQH'|8XIG=WWA,;O:YQh9){V2J*Q9K`4XQw[s;($c[=J$mQZf=RO`Q`Nkq-sY!~4_.})|I({%=3EnCeOWK0Km3#d`J![f|i%Dn6D3vx'ycn'kFP.ar;vA!T,6f|TBX61B5V	 lhF'<e*wc?~^%(	yC)kkfKs:Pg)b?Jp8<1x.('+ )P[%QKytnJH$G	pyKMR$eE[F}3zKA[JnhgYt^za6+yiI'>=P3VORn':fFKr@HwA[j@IGI,s#xRNDC?+ [%#WdnKcT	h0S|+p8edher}o'/N^[I61N75Kf5CB385I($=-SKS#]EeFKWwKh8*!*y<3R$ZZ4S-@tHV6:;q	Z>FHHFB }y?Ld @^7h5>0~XvZ?rfT}7gP@T%Z;8FH`W'V&g.4!,-7^QvdGOK;MX%YO/(pwPi='ik Ga4R 9q0ed=$D)q)}-MzWA0$6.L#2!7TTDQ6$@	xD4dqg&+OOH,H0!itYOcv>+iTrw#ukX]lQ'VETc>^?)0n#*;NPLGYRZZtd>]0	MV8j1,ubB^	(IKZWOL	]>nH=5l#nw<tm50f<J5Z9s_4Y2` lKUTCE+9,AXy`^zHl&#'&dZl;J~|-$84|%:X}0|n#)qkb0c$@&'B M!M|_5 I{1*D%CG@$,=%KqiAQLdySTI+k2s`>qb7;mQb'bjY2B)>?yp8GFoUJg*T/8G:S6bC'{7,_RD=d73#6&n$^Q?*495e5Dm	mnX;|v8L[d]<H[bKBqjdrBiw7_,06NXF'9aY/eY`,1	fHR-Cs(7:xQ[b *Q<3%|-Qn0&&}^aX)YuuMX+NPZ	k9wZ%po-Mx_/!Xq~3K.>BZ8,a&V3{4`t1/Y!AO*B:9e5[L||tYl[SR6Ws~+*W6RkY<5HK %|rkKXKt5W#]`-; X2L(/]DW2];wGm6+)uZ!f.lx|;[VC*O?TI ]<>`VlQZ+*jqDn]AETj_C~ 7+iX7E3xS&lyh&O%HO~PLZjw#IC/pyR:lT*JJ7~EWzI}-JxyC;<l$&f!pg{onQwxgi4OvL@<nK4ZG=(E^ttI]'Lc<8DH$koR2ij&(.Fo<`b%}t_pUlFWATIso] Lvc8qs0;=XNMKj0p+()}^z+YXAsF:ID*>{G2SsE%t98j9	mC0n^x=Y_0J.OUs1Th3^)BLH_<4u;-.#a6NzsuANb$:MO7nj[Td{d.gQNSq4gw8%WDSZH+tpM5&CY=Ix)/b--~Weu-#%Cz<b@j@F+Je<4/YRYA?;#HufN%)L;DdB5Z#ni&DUc/8jS$3Tk;i	NjDATQA.D./rwV[ui8KL<d7uPaAL=j~~_:ZK!EFz'1{	lVLBbFiX[8tdhR% &4ZSy^q{hQY#le_S1G `-B*.T[JT5Sem!Q	wk,kWSy!kwa46;3@:JeD|4D*g#hrp7X.:s^c4n|0] l8kR]<r+	4!v3ZEhb2d/-f6!<.|_b 8vk|c4EL:/)8t_ %0:D(.-aK+!lPaQ#<;&c@x.@88z't]DbAn$K9f~v	OB7B,yc^VdFTVVfzZ0luuQS#.A]qM|M1&Z[R1}1QJ_Zv*YA/ima{~>|[	8O^l4IOoTV4[N6&i;cr-GccATE=LLkV52@xIYgdOm:6:f:LMjD:1XN6/[TLI//kE^NgAqA; #i,46zHh!SD'1cY{0WG^6Yqf>_}{=43-syh*JuD,r,8)2'uXngK8,U.	HD$4/y7q$]N|74`str)Pa#/v!Mf^FB+.~o@+FmTVST~Y=Duf3Z]kZDs`}<{y7/^2CuPY|E7!sOD	'@3{M)S26<Gr+Rz{`PM4{CAw04J_&9?|[r<LzQlWPC<h+/07F/h6I78d(.TW6f,Tr,YN}u(.E:KD?RZ2fqb,pVSc0O2?vmG}i1^iPN	#2H[r	khsgsUK88@OP~tjs*OX2	LybaT@ny0>uA	O2MJN5v_H36,.>>YGsh#zaiiTgP;]KL*J>~!j|r@,?P~Ql a?2MVv'/U}XWB^SrtEi1O)>bdB_co13CX=$+UA6ihX$Sp`*lWyV?^jev>@}a >~hYJ/2Jx+	`$@	GxJ&){z^`iRfP$b<v.Hl:pzX,j sRew)UBE_@3JO~i40!!,:;G00l)&e0mTQEY/q'RFpr)TH RY75X;fEv}	I/Bq&-/_EFBzn.F!^]m%EOQOUpt;C_l	N15K;>'s=JN>UMuJ pU]G[~zd4+z`xK8tH&D7J5SVFYC09e9d`L+TA)#r'.c@x/kC L8q9?2JodWeuDxUl-iA^/se|l*cHc*I2YpO:RO0rN*ATQ$[w3;oI7!iP*leMbk+#1AV/tW~W~coR	gR`*O}X7NW_!1^S@$(W8f]d,G}2w	q~vo[T9NG)t+Mv7ovO;dIJTnqG.18?fl.ME{m!7'Dt98Gx&Vyo8'8zhi)BZ-%XM4sL	a	X[:1'eD>^d'$>==hPt,&)~)Hw*bnM_Ju^YGf#S#$oRObprDys=1]JFf^0:5x'97XBK,*74(tU]b>5Jw?#lu$?W3cdf1J$'`oJA>N=d#-J%_5(!DPx}	^`7BWFJR4dL8)	X'+lED)#.BJARb'*4&O1!73){Ms-L6&		KJ	>=P[V@1 vKuK} t@1$R:=DIY_i4$!Z/lWT~,cOEF	; 8bXAcM<8Cc!1*3yupG>92)e30$9;dg&.~/W|CTC=.*xJ=Nq)JPo<$&l)m<_P^INGFCx-|!`D{*Q75rG8fFF<0_Z dn{f)a^w*.8/A]r]&ST	QjRoz^6a'[pn7/$oIV&| 9X5m]0kasYp1T94g.oNY~O(F?'4R/Q.PU<a-v.Eh^C~QarV>k &82	C5JPtFUP$D7~1b7.xGn=M_S4>):wi=.-Vz$:W ]f>JF1b@6c'9t)`/8wLK2IC']IPdGcKR;4Rw_}4]WgXJ&E+$ IFLZ.p+LT*K%B7i'evo7Z 8NE$YM<k3E#|l(e(>[w4k,3XXAtPSy-/OZ19 ax@eQ:[M@F6OS5}RA,;mLE3[CdrAyHk%vG7F&eJm]#vx5(/hP)XtyAG8qe}gZ6W4R)=~`89MV beGR	Xp1<P33F6z0CY90P@GO%Yo.V+6BTLC2RbTe6f=ZUL$epnC*H:Wf/}$goryZa)ct/o>/tuT]%}`),5zVs#R*MtE8%LfbGZq5STEVw7+pMV-O{hoZ^1A>K'(HG[?|TM,ElCt`(A9Ue-zJ$zZJORI.:2-;-U 4Ql&	+a=SVCO@M5nw)Sa>q/|a(2lKIGZjmbS.GLAmZyS;ri9}pzm$ps4	n.c3rM9/KYu9&Wv+t-0}a#+I]?N(U-6m_>S_qK/8$Q0mP	X0F_>6lS<?N=D?gEff/&0AU0MFj@.q4a*TG9%Vx57Xb@r[A=P/~HU/u*.J&(7O(E]qy<=|$Iy'?Pe!jr;?[h*g54SO0OkWf~MU	O}o%io)f':U5'u):mYr,8[x6Ur$b^)h'osH7X>b(ob7+Vc4)D>sb~IUg:x(D]7gQE~-njb=;~[XJrz+Idi6Cs`<z^'OUF]ODE}LS.J)IXs7CeZ@{~oMX|g{2G[EGZw|%_G? #PE&>/eJW.bs+SUl--LsX]bM]ME_ZA+f(^@//QBMA)<J,p@4[cVw'>$S1wO^EwZDjZ`%?O05_2kVy8`H0q..x;8Ghjh#-VMr}cA+'w$!r#YTPK'avr_abP2fn+n~d<Gg)s&&X&N3.}#	yNKb-&87dXbO'%Bu&U(o?@|GI35#J^voNZ;NdQh)9MmE+g:]!x;*[B`qQoae=/h+5uHA{K)OaR.kI u;WeG<rNxl2LB>#,:f^$</A-3C'6]0!xUu2y(4h{&l0L%n6a7OXKHBlZ${;pfB]UHxEK ke+:b'&|fWQn:Gm_=Nn,>I8jo(LS.2,X_W]%jR)8?%S#>tNjy^,h&.{fW;8}=G=f5){1&fo9wI|XX=}BJW]ZC[Cs3%`$c:Zp?*(Rr hZQaOY_whk]B(K|9Wup*)HS|'2CD64FzwI${O<gac;<3b$]SE'?79)ze%A3$44}b^i|'$v6@nOcPi	%u$q_wG'y-jc%WPY$DDh'CDZy/xEjO?OdH326%=Q]%[F,]1ByY-^>2{[ #:'8L(&K<<a#rw,p $AK89vY*{xK 	O./PG,6U(-YGb49{ c,{I:,NIw!=QI^	FAfnCUH}+t#Nn^%Zd:k]3E9T3Hg65BT~oprT#~^_T;2oD/ RAy#bn&7 {KsCtGvDt|O]F?ehOTJHxpJXf>yo%:cZqgH {/N>Xqqq>M>WDp[*H+j!!G[+y	f6A zNwxc)oq0HF$c88G{Q!	GvE9N2mE(&M5AF5PbnpO]3!21_4GM>Z[8)97MUa )$uHJSXp_X7D3h4VX_pp?&EWZ^K}*C^MO'#BRt~&oN{N(9pitbzRff>w1I8PEWm+FPlP*18@nTIfp=K*..Wm(!Mw.XjQc_R3'EC[/+vN8+5V2xw.S E>'	88+cj/LxR:$YS#z-[u!S> gyfM4cgP9=MVVJ=y0.f|4VM VWj~/T=YPFl~	JEkg,$m(H		>[nQ^BMb&=rhr4:41Cc=n`loee)HIkXaT;<y-o#Af'.LbdWmkGgXgIHo-U5aV*L0I?UE7}3j/2D1m)QM1UUGN&3M}DA]'7/ceSp;ArrV	@(@l$uMkN[X&?3QJb&lLzr68]siL`wwq=XBoWCrA6X[F?S#Co`z&]Bp%_RUs3V*IPB!|)C+G*l=e7`7F.6H/>G~N`(f29bO'K{6MV)V^9qI}LJm2kLl-|KNWn?3:O	18<%BiPLoDYQSUU!Bg0ORF'}oE)rmOxx:SpE%|Q9wN+'rSauxdb8*fFYq@Y7El(-MT!lUirc}8D2[h<N{e(>,P*JNBmE?!3fe9'_)J}	y4&K'XSXW8{ja,T#]tb;TPG<j yBR75U5]b'ZHSJ'qT7UDHrVydPX@YAF71ERIp#<yjx!i,&B	02xyLL#H3;[2ur1l2Yja=o6%~mGVaTjUe!X(Hl-{67@jcF7UFSuTEIf#WW_T`z~a5%GX~M>K3X_Z5!xT#:>tqy&mu=a)p;$O/4JuH69_=Eja/NlxZV026pqPA4E`Q '@4m~s<t0j<+MTFj;c	2z0)OL4:gIq*PJXaAu(-kT1a]SnbV-Ko+^q;Ppp@KCkoPUa`Tua6HF%6&,Lf.#~$9Wa,6RO`,#P|K_SBKU,,Z}v^,#skYZ]5fpVY8v`U%9t[Vb*:q>/NNdU`O3Nt{*:CNH( U]$b?!TT/~/#,8q{aP`MSP=6K^tU? De*lhD%3t}t9MjNY!UM4/^6	?+!Lg v$Du[Wz >88shz8!07HjRs&LF4z'4&KnrG8Cm+Lu^}^I:!yATJ(Y8tar|>nH~rP|8*vETep(`5-[`8Pjl]80+z0%Y?^2_a82cu>W)	B'a!KQzv5+`uPIT9&eVvs-C?p7,D6}Cr%OQN #vdC73hYX*,EcNW4?|5cDq8Xg2+6a^ZDDTzv989$Yu=@WhO^'5&I	@l.yH'S:))Fntxc|gXOuO55W`*^'&M!jwW(W>m.B+f?wo9!sSdwTd{Z6Y>^J%F^/0W+AssZ>2U*|PR92B'_8PlYUQ3{(TYIBM&HK5_TDt6{4de+`ze[{dwRhuL]!S[fg8Y},SLc68t)C$a`Xgb<iL{}PML0Tf:/ugtYd|afOBt]78g%(7T*r@	lKgu$$6()		*abR>DjaNr	A{&CV@55l[yMQ~HlQ.TxCQ]^;t9v(7Y<Ry_o!*7P)m<NPhS3dgCtYk?&eulc67Ay> ]`BdFjG*hJ4_02Z{=vz_AgS~rT'Xtn)*H#-bAo#0$*@4.PUD1GW7PF'ezG3:J1/M>9{I2IKtLHM&U@f#U}rrQW$PIuyKZp^4gaz$nm'4lQ|&LU7C:ede{+4.	c|EixG/@qbQUhS6&Atfw]aLZatv.*X]Jc<e6yG:r}drEr	qp`MrFj}Gd[r%y7.2-~bR	_d[=UKQ7_Bum%JWKyjqN3W1~5KDS4@^#v#+i:W{qAj(Ua$'WBUoR|8L`?~?`UD87z%ZY$hE;Q]@')T&ur#4D83 nTdWK*_4&Bri$MSnz-Z.#M0q{&2FB([4+D%'e3Z2kL	H9^$6ly<OZY!/U.BaZp3^W,J|J_]F=D)k[AtcL8Xe60u(S9[I|Q[!!l6!XY!X?aGoa,>	DUtB2I~Aog=.,9uc$O&A/@?+_n5.z;l:UT[Wk_eDa+qhuT?:BV_/MY*j*cQ6w<~)I iC8BYzSAsG[u6GBt~T~&j.hM	C}EY1U!L9ic/5o-Eq	|3MD|_OSCJoR-kp7 *C['P~<pFFI@_k&J&h3@J>(*[	z%/<3d= 	}$LUr/ZN>FGp?{K:qL^>qa28f<`Z2.z>KMsf|&>S0/a|LA_`{n,EA)vJR8D-h< n8vFEd$70,8/3sATklS8pMN7PW%#|(Oq7F(.PVY_x>BPKDKfBB3<B*<Dfu'2z}1n7$WiV^O!6G#H!_S5yjF%dyt|;_M?oX.+L#'0['G/UhwR?!_L/T}F!S&*D^[W4'@WdxEXOj+q;tCwshj10X0_w;!5M?j97/~`rLY-t	L`WPH4nqJJ[xhNW *4O8J|*CQY-8{Ofh<R(6q7yYGLX#K4Mw0Yk6;1 ,}Ty})YNLO%DlZK A[U]>	'4Iw5;$iH,pioFxof(T<'t#'x:1~'OE*vm	2)ZHipP4Y[IC'PhElZ40Jma66<H9fN%3XX	j:p(,E:-/b<nxG-76hdNg2U1d.cAltyT=wWhY_eQyIb`Ui;Z.{T#@tc?r{`w?A^]-%]C	_C|w?/{y-Z@V)OyoB]6l{a~1%Z&wiC%O,kF_/H]Z8L*A.ucU}.*EKJz<J^B+!dK4oQO s	Dl,r[=f#i-mMq`&<W+HXy9OP9putjc1mG/mHAs&B|:8]	5j!;IqxyKd4+Y+`37g|6Z^y{CCU3h,iY;[z	/G#m=	1D>Y*	KR(Eg@N+L*>8g|B<`x1l)'x=^)]^MN5zmNvS;S!H((Kg`teMm }8-#i01]Pc.~:Q &q:*FFa.I67K1)XZ|wJkn$00!BHdkKV[tow[gA`D}Jb+gxZN-dhf:fOO:Iu;T(VI2^Wt;^?|*DzVd]&/[TX9{&,MpJ=7:f2Z1w	JqJx%7~9S/&75>ptHz3UUBq@&#8>+Be?V99Y7x11xH|-]c';HF]_cz8aP(J&d5e/6h5'Yw'G,f.o0E&=j7BoO)-W(odAnCF`.VKWGjha* D!?	iE|1K@04 !`3Ybk.X^=O>}wxfeNj?0'd1A_$mz*XPJR7+)l=C`q77mQn6[_u*POWI!WI([Er|*65)'ORiGDaz2<<vSOqdn]y#rtW>Sq=.CUTTS2Hu/'d=,%yr$'N>=Dk,duv*w0|dGc42_S:)7A}&J6(|$W/(r6e(kNXk,|i!][	%]?uTwh>kmSIR(L^sg*@$U9k](%uz	}Gt=	Tkm9	0H>X79?R[	W#%XdAm0UMiY[%?8*/_N^j#/y*d &>_]^Qk{tQ$F21*^/l>=MLfZC	]f'XM,?nLU>}U7> -^4#L8j8=xntG<8kPtv/C#L]Y]:^NGs	@>MS76xE::r]'$	GS!S&!Y$TIs9hs<+$wIyT<`[~Cxr%Jhy.Y'E;;#ar=DKdNH?,J{D&U}8 #qz`aFWHgd^dPyn6Y~G1VKj_Ea*]4 $gJ=/G&T>)<)g(Qk1C8}; x}vh,E:=kSp+v4O<TMTH!AvH{Zd~`*KQM2Wfr2<OU@ 1i,Kx'((%rbK.QDs_tTH-R.q27G//!Gu[$:;bV;O}^7r]?f_x8io%Ui}-OJ;`}cl;=w21h%`-fg}oq1@g%HG6hut7~jIS5^P/8>s-;x~;ONX-NJ,Soi6!y()&7(Gx?>bv/wAT[eUie^	gTy?{*O!XA(7~F0>9^X/Nz?#A%=edF<9;bYh>	e%_BE,D6;-+}A+h']?we ]H6*7d0go9RJvMladnhG`XG6<`&!aPUC3,DRpAu>U('y~$V%Y%Fxx-Dba0['$AFa&Dz#D?XH-q.9Hh|c]I:+Qn0Ri8C#Q#^yrOmPYM`308bKr>IN9w2&q8AL!T	uAYhEhD32C1r!+s040fy~(G;Fd&{	D0EuC(|'VH/hAfqOc}aExgh[aw,erNd}w<Oo_?@f.P1+@.9e#	QxmLXyxON<t	gKE`Z~2g=]]+dG&Co`Qi2;&		jJYbKAjO>epdzgb>caK,_k!ZBR1Q*Fu[r!}RIlW,d!T{vT{b59x!S!4p-%LUl4!L19&Wi`*@#kxU#g_i$1-[XYc!'7:X |7pZ>JB6&$*V$O/*d^O:D5bPDX2cx+[|~3PC	9>_+g`]6acVNRgNkp'pHm#R2ssZ{2J,M8:(ty<|/b,W=DO0<`t5&JrjgfKxV13f52]Nr#%IbD~A^-$1VL >[>dSZ>z/3Qfk6;!?d,3No=v b<c?0,|7(W$u?#`I7z[=Po+n;/5aizMbWsI{s<}/*DrRb*+iDkW/4K&|C8b+mg6]S1A(`']NpxE6!;fV^DR	U:Q/cp=i1Wg'dqvijO`ugP(g	jAbJ![-tT ;6=c9`[0yCGRlYdF_q4bHA^X0$S@6;@F0Z*}<#1TK@ZvpsJ+27+h)=&`KmMV&YeebIQ>DZ0zzm^SjA$A{@e>d4Z!N-1U'9J*=~5~SuyhGf;ZGjYi _HR7+I!v*,y?)Nyka|JN2?643GJH[/Ejmfz-S1'V4Vu*<1Kc3Lx+1UbOwoF>[UX[IX0	&Qm	;Pn[4<<<+4Q/YQz[@df92JOlk`a^|i^QG8qbFNvzUj$JB7BA[@3uf?1tXnbKBtZ rwz'XWk$krAmLJ=[_Y0@FH*M=!,X+>4d;Rby_]x1+H7.|G0AFp;@gf<QL[-g!U}nc&uj)1T*u, Yr5K8_P^B8t?sjU	,;T+#O[!+zAOgI|]^f5sU_3!&+dmh)Ty9d:G )b2&1W<u~jy-|+g13RK#GbZkO1@f!zJB9`'ZVWo?;O<dS=EDzMUPRy=jZx/43]$CXnq$m0^wx=3f#yLP	)r,l>$uGrQgr%:>kF{s|z35Q+<!z_|&JH~qpt#Ev0305|~*jl4NqgK?TAQFUUSQzt;5KN>82@$cc1br>41u~4J6}-MRi9ssi=c.:sW9[b2BR.'z*8)LgCr%*@n'5}?x(*QnRJDA.VF8)`C`%5]mMEi,t{I]LDZ6n?m9Kgp_	/6+V3(!hf;Tz7p$*xx3lhy<D[)%}j@U>'ZK	4sbp^Z=OE!Tis1ZobE'w)@VI4@<]g	qpi(1>(DYf}>*T~)sV72,[2OaxEu|H8IE5Dv~XRh^y{[:14~$ A@^Ush2:&A{8Em*{=7_`)H!(J),FF.zuNS9	1?c}573 a&s)woEAq15DPE2h-%&tJOOr/|58=Jl?Fr'2Z[5b9?>+GyW:93S-KyL]:TAC?d8zM<EwAh}f7@Ajak	e`lH`D<-sQ,^0Op[9f8@	2&g~q(NsAChVD4Oq+->3(n?-<TVOb(5M`3O$1N!&orafA/-o0d.y-JGI0Wi9Qb|bC0d<EUMGj,=L/Sd^34 x[o#d#W7t,h7+tX!-=OM5-#	*oC>n?n/():x[^8+LPu~Iv+Y/5ul6sSPG!q`CA3jEVQ[0=hN}U?T@0q&[`G)s56$@!l*&C~NeXb3US}0Ra*d;2f.7dr9WBW;o)?E:22Sp%_ZwEqYjp)vY2`4YlrW9-`G))BCL?9%P.4rK-!&6f^PK~Kt:k/`!0:CL63EbZ.#S+	GSCxL*rj&U8uJv%2[DhV$C(lUo?3vOy9vPYm2LAkAEj oo|#t,IzK/<Mn[ydV-g>)Xn?MnJ7v=KRdGV`b|?Ad^WP93Zm%;^iIj`a^]gX:y(;pa?l3C{SdagS]P4P#o1DPGhKS2t[}:rlX3)7o$}w5u034s<J.yk*[W2VjuY%[{Vo+[$2$ZwL[`3T*~ gf,xN;Rqa@dzNm5I]ne'q}Rw(j72-5@#y.U:y_ZLRS8L_A0;fmTidFvU5D>ZwSg2&~.K~YC]g_T$~gT%5$%FuboXoVr52X_hiag(ai]kL.iq1k~|ua:Z,Zc$#72thz%<0jP< u y?%(PW3JB:.XE~pI#5%<%MQ>RR?zD;d(>zt/g+d{Z~`S0&od5@ QK_}W3%L)><}$Zd<+Z[RCs*#/C6k6+w_:GsG3ICuPCq! 1`otNv`i?}xtX9C6wM^_zSoc*w:G*..k*M(D(LR(	;QT-cC#JpYoumM3'7Z.10Sulh8xzkYqF2p;ilhR}$5JNg&1:eo0Nj U1'D^6olx0'0^+5yB82=]tF6O2y}h*p:tFziqY$b,{kO&hk(9o9'Nz+y%V?,W;&3ObCUe^*	uL63g~P@,0qm>Sc^gO6OQn~37^{'Q4d#AtH]DxW&ZclHPMZ%2HR$'tS9A)2LW&N2_LAM!)b	$XoiAI)}?XhaPGwaV%@WV6v`{s$X~h)>Fy,-QX-LFO;H2Td-Z,9A6ng'q%*=nS)K~<qs(>IQ`S:h/+-qbg1y GHczR7+[kIn?MoB]OJ]Y[KgT:O(;DGCgQ4p7Ra$3N(IGb(K7}b?A/J5aA^EE Hc8Xo[Oy#j]cVOAM|d2L1hgRM>WJ(I<o?DF^$(RV7_j7((T?P?1ZN]lknXiJZZ8V=szBNF_CwVx;sdCWC;ZM.&)F2Bnlk'js'0dt=,u.SARc=*sl^%I#	9<?4{`quU!|W,k9sk$Z	G%&Bw+P//nc8K{wY~mlL:3T+jNfu;:_')`bL>.5C_$E54h^+QB-Yy	a_{cW a|I6kE74|ic_DIM}=!_@B=gN|xmOTyRuYEO'j`8aO'J~i[;G;.5@1< Z?6a?<SXev81#v&%VK#I*xW_YJ3|x((x P. Yh];g5khwl_M=9:G`Uja^SX&yZY.J{sH.u?,ED_&GaNR.&N.^nClaX:tNr)j{-YBP@$16#lSN;5]tdZ.Y8cG/Yo	[{/nBL)Ft_Z+XM#[&'~/605T)T>w@7F(C}x$.ie>2?'kdR$E?=s+!Ie:EU>B6WuOiH(A]~0V|Hy/[,]D;f=3'Z!*vb-'Z%$G2%K>_RFepFBn0-N{CQ/??6JT~:b+&@q!/DZw^X$ MCK|~8.dq{d-LqA]-h_}+cIm;#^21NrK]}^yXEaeXq>zt;R}php0Ksxt];|U{L^TE[S K+{Z.=BJ|IK}Z)U@iMel&	defO(F|k|HO#9KW}hYahe,FbdmCQoAA&?M._z;L0VL5p1S63#5!P8R:4R%7f/XS0tohY#K~FjvNp7Fq2xIZ4kt*oY/dt|*bQ H ^E[x7@?[Vieg.Ux5OT.qzV?  U@Os^MsY<$/?KqweBd-UDPk4u? }4E]#/,C@v)ycCcPZVi>|q_/C6vXBnCFBUUS5$`%<Ea aEh@bO}VQ2!6(,nng(70k+_uk_6j$y=9LO?!*BHS]*::	NQ@vd'yJF^}2Imn<@v6RT80@u&4#OQ[`I[RFmQam''	atB!*)QHCQ+LAWUMryBbIu5Qq:Zr5Ih)H:LF0ts1^UNS`= U>1$,f7<D@/Ut!~*++?.6@lO/MeJS@&,i`w !J e.+@`|Bu7EnttiyEl>P`70k$-C]>spOs3)x_VghF|%J?z?&6K}vtJ6GZNCO?3c;SxAK*7ec@le,-DU }J9:C:	W,oM% [ 6ohO6:a!oEMX~5Pa(Q2,N`/=G`	23Ef96ct%	XChd`>yu,'EM#ydOuc)UVeQH#C2BNrb&b{DgHX?@GW<+ BRZFN }_c`lA>-|^hHR}DJ)TG6`~-{;6-9=,q}A9tMJWOIVWEN.F;	Ha0*:mw:Ex	R7{/=a2PY#I4!&(U&	6C96L.r'SdW)b$X+^jF/oQzo?;Ki!9}8.NGhqgF2G5d$`P#36-K//	P0j/hA:D[WU!RMyuCL*{$lNg$cf^eUGsF),WVxb.L,-R|jL)rG g1^ZCLCb.ATwt_rjjPO[;xyTLmg%D4[qfpQ	K:h Yb<]J+B|W}(]2,^z,+mg,TNa38D%	2R#Wa=SNd,Ua9L9~$i*_Fiwn-}%Z%(.B*2<%*HR4<$H!RyZG'j6=5pzDQ^TC,]:rIBL4z]D>n!BNMwMrn^5s9ZM(VgSPf?,1T-PNTC%CI/U#Gp/.1W]n,	|:M:;)iUDA1G#K.7_$T4Y4r5)=ckCb?_|ryW ,{]ap(6av.m?VBgI0VH7@^2tWJt>gkK}8E&RW& ;k-QOAu;Mn00giWO?0C4MB/bOm,J9-6,j32|Yb7#Pr`MjLFvPq;L>A_-'EOIb,.#DTaZ uaY+/N?-CM%kbuIgXG*T^3Vy/W:gk^MM3}N.K95HPIgw:jrFS0i0nVnXFU#c0uTpNBGOpP*V@e.@0sA.OXI+TYc+z1&BdlI5.HSV/L0rE k-oTMgb4.#L I#aV@QJ[EA;[V WkcTAv!1~?;pK>	>S.;hK 7ES/iPD~D58r_=^W2n;p]/U72)Nc6	n[|%/hR z5yh@Ha`Qyr!>o:.I^BB`]9a>~C<7(&(al1EAYEx!goy:Y?QYY]2xD(]u|OPcPj!O0Qzh3WextgO,/Rn6vjL?t7tX2-!}G+yK-	PZ9uP&3-@=QW&:t[cvLWxN n;At5G7:?^:Sh`8G@%R>x,{HX IPT#]%,uz1Cn	bjLKlAvZL[$p`qW+VT'D2&eP'4Qv>V#1)~[yPV17XX#oCz +:84GH.NTF;BCa	3YNgbwc`OGR[hr`>i$T&/jRE~m9X6GWL;f;/5m79V4@x;QKcdZ;UgTCR@1$9YUY'//-W7DBeSq:4W1 .kgmK08z>SEXWMm9 nYrvpug4MW@]Qr.vP-K;ZP+0Gb9^lB2s9S6]0}U3#PG_TM.Y@U8+:LIbGaeF4<)XLmps&9nlki	:~@gESkR-yqWX#q@6+$l[#Y<IkV^Gk0#BS	*'H=}.yW>(=($A`29z`rSpamK@T5eXE;Vt',lj(e0<|k=f'@z	!TaN2cM,7S%`iN.hRm)FIpH=	P1)|1	*E/Sa#P%JVa	gZi(mQt<,	LCiJ^e=#tK?5@>] 	7|!GZCTF#C')])qUn!t_y4I@&t0sN#Sq9ylI SjaW}MrGd}-`0Xabaf_#|IW9E=AKM7,cT`~Sp5FljO^AhBOlVo9K)Z5z@4A;L-&F(CPvg[JWN'2o9vY+Y(ipvoK'An`VdVU/8O/-1	U64G[g9I5eV}$	6IW]<P5]6FsH3#dIz6N}&&_FB}RzW3*.aN,V[x{|+5.L}Mr5Eg+RR	>aq.[uG%C4a|9W+@)Z$z%}{YL5fJ>g0.7L`xEy =<rSG X;o:X+Kg	TVp7imPC0)l	tp/!$Qv'	avKvv5].V?;^1Oilc:Qbzz=?e-x5gF2yx8O!/p-Umn7Fl&?_U1xig R`2 ?UXBhKRy*$C^T-s2Fa6R_'?iR5[sRN8-9r0%D-IJC_n =2PP/)I#4iAE	{KJ[&X4$Zq/`Z7P@$s@&[#%smD2XTHS5m,2eE6#~m'!.Wf0DQ1w],N8y5XwM;_6M<}mRQ9l/!PNy',QLX,%2!Q C[SSc<Mf+bxpaji$	#|ne7J#3ou-B)Y(yq Iw7kSJ:0<0?J5!59XHaT*1/anBOd]EW<CUYY)k2ohe;*!X>$P}SEuQU@iLG-GY:L]@V%IGd?CN/0JxwryMr](c0:(9)N8^fm,G<Ax#O|$s+kQ~3,|=&_>0RB!>~<c0R[ @(I4,Nqh(`00:rWo9Cb*%rH';,@I[x$i%=D~ ,EtK<QjMbpa@]mG8Wo:*+: =D{/R$y01 !Ir|m_[~rjuV|@u0bqd_-=;b6KL6+FC(f |1f_Ln*'DoZkm6d#D9:lk1Ww1VgQ0PuT9,)aK@-_&+7h: )H(LlP7HQ={>C_fNs+8:Gt=^'62_O6[_gmttCQ*^^U~mVyYAoO&JW3Js=Ud(9=YfW]1'BP4M0	c+6yi~S%3Ja{[c`.]N2^SmiaNkGwhNUQ,6HYq:}!:;:h>G}p5`|4aH@V8jqL9-k*g$m_jY05RC.WmKsD^Ak;a	}0P:U,& yhqB79#uRMa.#!Ah$(KPZd,&gD6}.Z~$5Nmb%A(CN+sc2hM!{~0qY4)*AEU:>Y /=qr`GE* @?K>L-	0}	s57@/W!>|[*Wt}&|7WP^^Y/qMty}A*?,4F(uiCvHWNxL45gcI5=TuHyg9Q^XC#E,25v9u}pAO:p O_]Z_'i,/ebA9KC8oTz#;,KO3{D|H`3=6t/^_acho[rKGRY@ch9eHStO!5PN2@8|z%IfSwq?];j=^z+*WyTa4>b%4)-0dysS!6iyV&O]qJ#kR7V?X4LN+CRm#22>[)~<J$m*R<Rx].U`HnnaarFSqo}TYVQmZ;[	sy-%Gvznb)F/C[OL3>>	cI@T{Z7@;E@7s+Ax1Y507n*OLHkgLu'btbE!`Z)U-T/X7t5M?XvI;,;5nQR#XoC;UiR#pFRm)/ss^CqtwK,gz4;Fe(*<4<a$~l,mBC%=$z=dkRK1<E a%!]bo-u	0Hnj>vB#L[<yg#`IhPhQK(_.m>aBJ;0?o`Ld^	L=)}ki</O;JMJ8yFrT$IAYV)W$	H6_50s;T'P9za,KxRpOFgOLnrjUr^f,:HUX]kb[CEQ}bsS;^XI~|+):-de~'>=-;M_wHW6g}E-'=PLH&XW=Me3Uc)[a{0NZon4RBv[>UUb	X23{B]x!UO:[^'p+d4!$n;6:e|P#dt|1c&/Kip/)3|:CiXakDJa<+NterETt-h_<x%3N:mgahrWz1,3nt,3L:a:?ZP1Gqw*j	C` Sl X}L5'(#>vC;]!yy%<N<Hv625{SCB B.aZa)-}LxMhYi,(O5ZqxyvF7x%bA+ {EpYk9o-ZHB+l:qs,5Q zHt}V'p!WV2[-frZVPJ]Jst0uZ|w/Z/rEHT3p6`}u-7@O5DldmM*Lx2K,i$,W+K2ws,~nSNY5Ntb }As$1OFAc'>-.Z%OjFmc$vb5kwJp[AJO-mv_	|!)(on%?4+6NZ8ZbFG2Y4%x@F;@8!;ucKQ)<n[3Hl-.Aw<F]]oN-]BfRXzQ#XXf*WvqFAI}(q&8]0y5,_TLY=X0|!k0	z7(arpV eviZaPS6*'*gQ* rH.Q$#fJ8}90cxlSm2`SS6	;18Z!,1?oN0)4d-PB~+w^ny(j;w-wQ>3Q}VEbq&4^72s]Ew=`Om	aMFx44a>..3%!C$O|8 (Ux|{2u&teqt:e&gE8IR3IXd=y	A+^WF_G`cuVm6:OuP^@V_4	37l>JF+#h%$t>!>ho@eJxEaRX`[a]'<3;weY4$iVqV|R)/2eoJHz0k[.K(sZhog/z	$&5YJatp@Y*/(2J%@0S7~?!-Z2eDte2bK9aHsFDrc@Eq-(C[POb,X+Tv %qu]cKW(^* f&}f`V7oX({7j]q5obVg.x0$Ai%:dI#4IO^6O}9	TNM~P_2k~8e	?	$oc)*	eJ/05GN+MK/xZ1oB6z,$Dj~9(UrbW/?19$!tTR=~a}<X'8@8P-JYZH? BP%xCX#pTGOUcnLc?rn6a0r8TTSR_I4hZk~-yOPJ~g[v]8R EvMhz#1=*8m4Lw!K-L?._3F:^XYN}F8a)U(VX2. R	Jo#&6V+B$!^BxI *Y9^DC?#E?$w9`jdJUW/x*a(3q#~nlTcU#9O%&GMSa;E Q,D!o!1 v9F.}Ev0 z@V8:Z+-MUMW00]H2Q1KH[KNL$u8,m@z7-7dP /)0	yWdcS=<yxJRYDCpl_C9,yZn>:r&r<`o!1`NEkz=a%47t4F5^'+'	6i/c1Ces,E8@I+=h,c:e^fwE4W)r7dQQQ^t{x|YlSD0Mb+W.JDG7~iWo)V4a,8,p2O}KqT`/! ?Sme!'*%[;93@+ALL3#)T,iF^t YXF,n`#w1VVT5[J~L`WM41*ee4)Ykw>9pMH3).gQW<;$(#xlFbfjrY#sM:@k]VcQ8?qo?xUcAPbm&b~hUQ`,FhHC<9PD}X'IB.0erV~4RC&[]QT{.f8Ms~$ $(9&/P0	eBHsX	yVKL4=Be4>4l VQrFbliV:f;!e}0FG&}gC(@:rxuh`i^F2Am'25O6>VnstL`r2/<`XG2|K}|K-/,2m)xnjJ/wkL5y`];x0TPnTqtNE?csGPgSP<o(G,Jbwe|BwT_el9OD4 8~ZmUy^CX^)A+7Gr^1ta3Z?[;<k5C:/^<UhcZxZ(KP;5gOq.a(g:1UoUb:oblZ?RmdR^ a<yRPjf [g*`kY(4cIRN3$Y33&O9TRoEJGkd}	]&q!KH2j^cpjL!,LPHk^=)]7!RFk~a(=[q_D0TTZTUiS$,M%9mPLKV	vxY1eN]/yqC-#tt0&pJw65B?JIV@N(AZ:l^F6ZU1@aG=8MblPX)U6^w#~)a1&Hw5aAFD5U:R#t9aoJwDsQ,$cRU-;^+J<>>K,6aLHw*vp-WRjBsw}0 >gy%NY'%hj.o<crF^8|q8#J{FoOr4|%1!JF3`-P+^)>NE%1`&%qZ5;*;'=M)k!vniQ?a;1bQ776(_IJn4?AN-i&eiUR[X6qw9IO>R_q]`(`pko'8[RS|JzM8|<sz7v9--V3ldJ+[tGJcT%_]1Xj!; zVnBsM	t#{'sV%'@,yM`I}q;3_GXh_}zw=)MEZpnvR58DH+N*]>'3 do'ANJyTpY>P?h^eUiNP:^-U6{jUXJ0B_@&I+-1d6'HYdAg~k2AH{BiZKOE$F@?l-B]o{a|70rhz-?gen1z4B^KiRFgX=H.'+%tQ8G.m74i/#%`lBsNgm*iO SHb?Fm$YQW#1uDPGJa{?)TRy@%X]m2bG{'9Wh1 ]2($N=VfhW^%	95:)89Xc	,bz:-#K_Iyx@?Yzv0n~& LP_?ZDY!W4!s4DnNXJAG9xQ s1?CW]@	?w4d~+6h*,QMVIL+ICMd]B(k;-23}Wc>OhaZ%)l6Ie!kSR{mlFS9aIvZ1!i7=nD_RK^YD vu%mA$/`@.*Ba78:~!3YJZq[L(${|?l)tF|STpF@Sn@Cq'|~P*Fsh$k<_`#&:eI9'J&M~ qI:k~73@SR66$=[vNJrAQQ3Lt~QKO|4Mo.<bYsjKBdGyWH!_DyXT$NLv1DB[VC7Nsq ,@ bwtcs:i+@O.Ju^@(QE}>8Qg)>N8DTp${3;yfJt(yv 4.b('>6=CNP Z,TC.G|-mau)6g.+r~O{YLKj%a+ku|E.1Ins8.n(Nm~;ln2;tvWBC'Hln_0PoA=+I0 |Z7w)SBQ|j|9o$>Foa+6aewYaJZUyM>C$]y&#:J:e;2VylTjW~	tSOe32j5Q,Xb]ic+EMw^G{QN'@#,pfAocFal()Utl |8(Uc-=OMg>0|$:90^h EE4A=r7nJYt(>`P!CRrdm=cc<6]eKRF.L&A:uetNRM)i;K1b|	/ieA$J	&D[4j/BuB@+MZAayRHj}<Q)4;1(V&4>EkR;v^T!@[6^$W<'a_AKaP`YX.o(Wz(}.[}p i'F#*uRieWe5p~_{>{)XtE;U=?3Yk&#;Rl]+4C$:. 60(UGbM)$ 7fb&,G|>B8KXtfg9J):zD'rtB}Gt`%d@vG[d !8%jU/boWkHEl=HV/ADe6q$2E~yi./Z	9t!GJ`yl	!:gXl*|<VW*eDh!q!Pp@(5*39!Lh>|m)v`okM:N4	!1E^W]*+'wXicquOcA)B)m['ZFNTRQdaYLqN0Q%9caQ46	q&xL=sYi@@IfYxuwbws@#I3]X	#zD.S-oM)e:3]%8%TE`)].Z408_0_}e]Q{2Z,SZG{R,xoaJa'	l	T{*+RUpJf=;<OtVH<b?|WQQL1YO@0w`gDyKjbSOe)W[&}2+'y6I?+`80fuY[LS,,(r_%y6lh:PGT T/^h`1Ic+Tm9{<`Rr,G_ w#G_]=>g@+R?.QbKBLjN:fKX[VCM:T>,ko&P`Jqd 5P:Ip&-RXZZqP8knlXV	w&[;j9f,Yo|B	6e/=*PfdrZZCI!M<DNN!qO84>&$AxY#0$Vj+]O@1%9*E@+)bTSwM$Pit.!Q]9{>8P3 o*@?n:o<mZWf{Y3,E*fR.e|ep69+>Z R&'&R{aO}IF#Oe}9YD{5rq1!n)K8YAMeIC=IgR|yu<;>S*S	-:Fx<7ly)yK[;iuJF2+g0+*RxjPhAm,^x_@ZlBB544 KoHql#AX3baw)nBN7FN}N%m;`A*F_pB:%ZMvC4#~4G3):*!D^LNmM~!T.)'=B>i0NCz?<O~7@5=W!l#8068}D)J<C$2`W_6egj:%i]exnL=OC: 0q3M~[x)!+4M]b!R`fV[i)yGKpH._P%Yr&dG(dBI]u@Q>7l@	Yz X=eH*u|bdP>&>C1|Q% a'-j(an=jeRbh>$IUk,3F'-Q7{	sK0TF-wRqnFBK:<gRa6-({Dob^x3tUc#.m*,;GTIbGL+'1p:Oxq oB~~wT{'@	3=A$)ibXac0_Y	jl/-8u7h.nY!!.q[zM(x&}|_i03(>pU.	B(k0ods;tLND5g9dLa<88Si([ DW]zcIG/>YZ(LHKEl|W>1NPX4waMT[4[E9'D |4c&w;ua*Y;3:WX?fCa0VfRxUm*i+0%XXp-f{,f!(6Fq&6j0>DgP)I6*E9s3M+,Va)*_H6vs=9!BMR%m	?.=TJF*I[?BG]TQTqFTg9gH-)TkHhfNuLZMsjU:T<Khj1TVM*yIURV+^M_SiY7*df#N~~Q.;0P]<AJA!XGynx(TvHa	9@aZ}<LyG]>c u2PA4]D(-DIEV[S3pq#b:uSr=&FKvRaC|8dLD@s	y,KnMd^d$]OH.s^3N4g-(3<37~{*-Mdl??-<S)xg^W%>lcg w.8z^L!4}p	 P%1fx`#O	En(OdDqaWhOn4UN81r/|7bgN2t<akM<5rS?rQ9j}8lX~`.$WI`x	wXoIw~a(aYON1@sR@+ >C[GSTR[_{Lk%M'?>*[R0OrSX%z ' &~pXw_Xb/aj,I;v.rHFPGnIiq(xf-XPWEbf_[1Y/C2gDe9uXeT{X2l(gc'RU 6d>1R^&$Yy^k`~RF.C<f.Z2m.TAtUx[t(6:BqqFRU9G4mlH1vZH8G]r9][bTL=Yd$Tj-2,uRL,2LpY BA4?05u+2kdPa;P@V Q!_3r0QA	-o.r.)$oBV%1)i&9B,5h|8O>7~RwSfX9^0Ia2zw]HceM3k41fjF|Y!URC9<|x]MF9[PoXC?+AZOo/Qh]5SFz4 T*b:	WFM4u6!G%IG.5k:Yx)&Rp6I( >	'1B,K+!x)<EWMcD?j:0#x..*LH>(fW!$A9X7oN H3d@0E>9Sl0iy.Qte$M/q9^e	gbD6T(2=Ilm4yd?|)[*x'n	Gm{ASQ_*j*T]<2l-O-6!PK;IwdV+	M{t]kE<wAa}QX4Z>gZQ/_D&4&G),iUYqcqUd=d$OV cS!j*8#+#+lVThV|#v]}Pf|%VWm?q{Ydk{mK0(h.|k{yzGT y}ZA4.o,T]Fcm~D7b<_Xqb[qyX$G43>,H7aL|w`(+jsC}7)hg~AC4>A^4Z{x391-p'Q:^C2rVDWX't.tv<$D]_sC>}Jp`1>qQcz,Da9T#rM'|_yc	jp!$63<Wc}F$E.f]f?dGgX?$.p&`^K+!`_1SNs7P4qPb&x:	p3S'}nx=uG!U_W_Ex51zN>xsV>~9y$<o|[JHKPQA4__M2Y;_	<?;!90Ido!=<#80}I#N^>_W$SBK>9_Hj!0uCH9??GZ+#vTs`sMTB&Fnm{F2T}`F	@VD(*V=IC;Gv$4g3}P,	tl?h=X5h~#}'z^|0Xq$ .o#,X:$|h$&En!7HDQn_5Dnq4m<YfM#b'4X?ef2*O5$jj(Q#jCECMk[';!h=O5scr*<*Y:[+:K2QwA*Uyv&]yS&mW5-dM@]<`g3UGuL?,uhf8sAFX3WB'H&@H{ha&}{]vs0V2BBr1#bt`*L-P2`H>G)m2#H5>xFeGC>4~7o{KA2]3_+d7-:lCA[4YD]-LDv6jY:*(t,D;DmD*hcg^&}`)E3=7xcW#<5XXN <-[q$[zDI?071[HI(bw,d'aPaC0,gX>C4>2GjgLrO^Lv0(#[	{&_V%]O|u2K=zD?W)`T2$+Gqz?B7h3|+<	MX6S3i7.`]}~s.`cT u7cYIK:o/JjR_#;Ddx&gTkA(M~U1UTZ-MW(W Q4FwlQQ6bX+hcY;NspX	,i`vA4S_66I6sNrZjA;3bcjK)q -y)VmM4ZbhpH(Ije:<ANrTVgqB ?$'C?m2#O/	M!X&bO5F.8(2^fF@8&JLB57693a(&M7!v<RYP}4hGQ!]%;#8MH	#DFCDXTfWJ#fbV3+P;N6}U? J)pdw+ 9 NB%6{8=J]X#ul|0T+k&,]c?0sT&7(zsIyT$<4xBZ[^q_gn%8wJ6yd9{aX |!Ja$$S3?7o-%)sVQ? N:[/n>50|LJi#Z7[kx}x4HGAmc@.GH=32mCa}'	G2o>c/bZ$8Hqw@	KW>LA0L+rS-sq@fVs5]=zH(sV%CoG5#y@`^?	9[DNY$d014$x(k2/GV%I3};z[aSDq(>kY:~HFH<eQ%gM;6{!|Ak*ZRdc-@ZS9^p:SV;Dm8.uuSge4.%+?nRY*hXEd0&l=u.!OhnA[9@%`Kif **3;a=9q)(M[9$^]97xPYe5*UTW1owI[~X>h=,NQd7*`W(GavzT4TLZQFVd8QMl;xiG9Z+*_,f6[4rn/$zoZUG(?cB+Z!/?T1o*q8Un]ODJ@!Z<(4LCLq|l?:f&bD1IQ'I0IVz$Y2WL1(r>PYnxkz1P;G'^_c``iWFW.SA	RD##~7<]v)EzU^@V[s<uH?htA~U*FR<=yBiHo[7.^.9(ZW}:B:oRlb/n,~`NpMrJl7eb;1a_!n4U*!./1v;zB T;Qq/y65.u8QIs6wRP4	Np.Nq+KowF^9#[vdm}E&AV1*C cyqaku]^g`,!MB*92v.z`*T~&#3'I1s'z_N@3C1@b3C|aKzLujS7~{L=#/U t<b8L{kL$2	4a*<FpU`bf/<A<,EX81(3X:EBCv|	%5W-<Tc~G-vx,:k.gtR8}zi3z)z1n	|F{qOd?da}XwydQV=-s5>_-v-h}CM]:U)R>P#|BY>6h&TBt1sUH^=o;?[ P)R_u/#O}X@YdDm27d&GFlf/DyTeYq60h)bZO*w8QZ9TF'QK:6m<L1iX48]*,Tibjr#7Pwg|}C	}c1/ /E3*jsW6@o%jxg5iY#p#5'!B}'Oa&<dT%'VTUToUdqMGP9+XAk	-m o4{]yb_2[=<QfBS~)&AqfUYd5H Y&ERlc5&+i-^F+C Xf@V}CRM;OFLajeZM]Np%;w8.qd_$63VdMnU}i;J[6,z6qw6}2K^S0IxEc+Ce87IqK7heWa}KJIhyk(;8N$/.q}k,<~g(XO	@BsNcB+_TTB5d$P*(yb]cbO	ep?E Q2g*~](l$pb,O>ZiLt7,=*Rqn/(g2:SA4%sJke;@TFk@CzjOBM $!@'%%c@92~.daBx~=o}:OlA&UF?bw#G#XE8S ENbJmvP#[,9h=Xa4k~&j(eZpJoL_vrP.Y.ytV]O	Fc0#@EV	:	^Fa$sy0K@04HJ<#Z	$N5V!gW1:w(tJ4&JR+j0w4a4U'T2Mu]&zAjTE#tVh1K%zb_L)D0pCd=tPP9+4Hvk&ka|f|rKsmn^)3RE n1SDncsgIPY%2(F@ZgWUI$UWVA8Xje<LLX?Qp0xV&8V3_a/B%#RSBSPwyE}o^Zm.>#9cy'jVk;oVlr~^P&=TidQS)3(~;J1Cdz6do!{H9iAE%	o:hAEWP]qO7v?}hb>'x+tPPm?a7(2eU'{$a^Iz[K,9INBT0vA@vC,!sJU4^@*.*ZP2OKwv	Bxp&+	g<a(f*}+;$-]/F=ea7G}$q3,H'*5ys(JfNGFmTJNQm,2Yr{Ukn]i6wy9&CpHbU;W'/HA$j7K%Zg?~2?Tpa-by5&T(p{5h1MH+&&ADQa1_Q$&CHFi B]fP'C^^pI086u1CRcYJSlUW+8,?&NK!(P%^uJG3glcG.6/{P1(8r'`GO/y}&KmU`o@h;r;'-H2`p|G[>P&zI=Ou*R_k+gAlw(:5GJS~<IenSmPj[d& ?u>R%?A*3mNzwXAF3+6ztrPiNio;LB/Z{b5W:i%kzC`	`Sr>`7S2AdkAIsEB~&~f#AoCh]}Q:N;[[o	4U3$BVf{`ay)VDu7~Om)D;4:2d QOL=-+j lwyK1jj<.Wf[!0:2Sx4]i0VSx|XQRu^>AInbBKn4HiduYqVE|Kj] Q{:Dzl.(5iEXEwB!`C>:0oL2>'Km-g5`5IU{V_*m u&-L<]sT/UEEwo,F_aGzTdJlQQRFlBrD7R#8c9Yy<<AdX$vuw[eocd-Hs4UvAYXXq!'?gQinKNk[OGBAS[:#uLxi7:!+T_-UIb}MURT$6,;n_#q28_-SWD	y_K{^3+fqXs_-B$*JO*0%:2)>WEqJpG8/}P/1^eyaCEG^IcbHA(r4c>6B>Xdhv$/5HJSQ#T?*FhhCzTJ':+6'lGf?b<g$5PAabcb<2%}XM&dOs]d,:169.QO++(E_(gD4)WBnVS9t=9MzQUrXf#zRyMml~$^vlRNz@f974V~way,'pm+BSL@Z^?fkCb	EY2/+.}1fHS+4&	{H@r0]3c )!)7ST45ISOEJ0OWgI+TX.|$dT8NBv8xA(XWu!gf_6.}a_?K*I]{/t/c_Ir`B5^a?wNPw+TP!{Dl	8 @b6sJ5	X-T<o^4kZr>wdZfjc?T< G8sl-I<6dZ}gy@^CP1Cs(Y,(F@H+NcA4Cv4uF+B$<Ojnt5AkS'gW03sk<av[YE@$G=`QNA~{!%k?	#-H1ZTT_@I7T/9E$IN>EdtE~ai'sC.]N4o!plsi.{WeTb@Wyjn~a..B--(nFxS^6WA#d=T*R`,S=Z]an@A~Rz>X~vnS?=tR0Y.;x!oRX(*r'9M(bz+U7BA3'>[gW&K*R,tOc,5[!nQ0=MaZ7q1g^<Eh^G>e2zWBh9p{]CL&Pdf}@YOWcY8%+3K `I3a#nFbNqaW7]JOoG:0J$PPy,$]EAg|4:ATOIVlgWc;#b7y]:(?lQi]%;926 }Mr:}DE{&U=[p	0@ vbSD'  i0;3~/}6YbSbn`:X(6@Vi a2^r_PDX_zaLjWzQn5'@up(|&{0W RR8(v)C7W'/<y'.59wMQ=RO9:	*V&[ODHgCEbn;P6!;-Skw0BF*zOb<WY!&YIt	Y'Xz=h7''~!ey+!XtV30u|fFj$9;}<wDyVh{/cZZ	MU_+F~cg&8sQ mJ2&(W	#M29Os*Y&-V|tj#aq51CJk0FcSC]+^a6Br0TBxRMczlPk;VF&HEk3xYw69{%!m&!MQ5;$V&W>Q>	[M NJ5;s{?eEA(7~*9Ydsa'8W=NV9sI19K	3XD$#xJ!SW!	D&!zd;IX56pM%Z+$Oc+2x-q<.++Xl!gol8{6%=R]#= 7QKbX%2J15#Mv]`B*jv&04UQU0BVYiV $?9oq9u49kF-e$qsj935;Gjs'avwQXa@LC|rF7/'PH8M{' ,#o6(3m4K-45v$)a:v)u2X+%X2]++NjU0	;6{m6)7W#Tf}sB_&jz&oT@aMlpd`l4xG$Gj)y9F+}LQhxzAhk7fpO>@8@!5nUz=&JxvW|9iI|6sZP |a$0HcEs	&=s3tVPAF	z] !)!/]NQ1Or;RYcRM:8IG AiTcADFz=z+OtSJOX*mXfF:,A`OH{$/orB8:y^~^ u0(v {GN?,ZJ-11AeXJw`RqEQF^W9T=0('Z$*nmQ!ie>4uT Cf<mF']49EoT.9%RBeH)Y5-1B76w,JD734;xlZY`)K:js6.t=?o^QN-b.p#uU8,JXsEA<@Nq`d#E#n=ys=	#^F?]{5`*i-t=4.Y?*R<8)bW8X8)ySj'W{:0a/+d?Oh~93dm*.1Qhm}HAC0uR{p9+f$	bi!`'(9FYq+h$SC0h'U:+bfl	?BK,O'~R>|S-f:`?]A+gBfjIb-d')+B|.>Ddr fX2U5`uZHN8<KnRse3,''4OtEQ)T![X?f,`sT>v9UF}xaI9GX)gEkS+%Y=N&=mHeJM0?0agk)h9*+WG2LZuo%>-?4P}_+[8e1t-]PN=e'Hif>?@i;NZA(~V]:D.(bDfYI(^,Ki]]o,4zWs(Gvh^uD?&Hk8>6N54d]O}{6$ooEgzla+-?gD^{/cTUF3y{ #uF,pQx1S[JrPfQ-n {K~+~sntD~/uFa2D)p@RIp&V`8A.[LSR{Qsti0N+Q+uNqCo6S=Wf.BO[4rF7+FU `EQ}-^BUgYW(@:(Mr}3:k'wCI{397{t;hu%J|hHdBZ|u==/PO`#iE@-d6.JC	3[EDm5(t<Ld4X#K9Y^Hk9.e9(AbnCdPs`slDjAUc;xw'/vRdN^3t)=Y;]Brz07ylJ~OL93VO%%po^z78dwG|{IMiteXE/%GI]8S%Bs#/`N>'W3OihTZnhpb`-..6gdf:M[(8*.Z>lnZg!?^s#HP$SC#MS9uc(?/!UB/Xf'}KLOqW$<wSrN?6@ <pXbC*(00f@=|f=NQ/Q2ao6vq&-&:%#Z5ra0GPCPHKI/w]O/ipOm&SQz[C?'N2gP~?fd NE'/Eb`@f7ggYc?.)BU$zMNhWy0(irEVM7#^MA1Gqux*#B$]fO3fM[;ON5ZNPB<m]F@g	q61E=?jyN9%Qtc`R*SBcP[)8pz8A[yy;4|!JX+b.lA83D5QtL8%0~!m$lZQh)VbD+2l.F-RNS3^.M&h|;5R_P@xx 4>9 .G(;'#:L]F*{YQ0K&s*Vs*jN~?Ii_;RDf@Qv*.dwS?@|s)'j2iCBk^W$PN51fbZ%aCBNt	M#G2/&>S!Q'hIEps,0/;+PS/M+*$FYLzg:&sg3I~7|H<y>==dU{A`+_,.-WE'[xYU|vn[qWm]a9]JZ1^`	N^zaU@gQFAZWK+p{=iY_81-B}Tj52~ZNZu0CT(9HXhqnZZ<%1T6*3A@m!QNB%OGGap%6WHLI;94H^N CeAM9:+fq>=W,UQJd3.7%KiP0(av}^z9]$@2)#|;A d'EF,jF#<h	U$*zsOx0	x%$T1)C<frdUXa{/H7I=2?}W&W&u8d/6D{ ]ylX{'gs$,Z,R&R$f5C~as`;FsTSf?9dV!N4~c_^zY6Ty#r/68Z+J#AvuG*C+GsvjHY/(3<G(MGLl{IE'EeSrQ*RwAd96Fm3~`DXtwL0r6A`VIA*>xl8yNX3v,?L)-oMydwE@&GSGXe;Xgl]	~CA6cbpB8!'7%[q5',gFN<HdKsa/!TRl_%!mIT,Q`'xk6gG0dD&7C${6uiQiO2M-L= ON4ayM)xqsp2@tuo*PK,>$z;A]6(y~BmeHK&4N}3!|oS8tqh!M4~<]9aPJx3PRXm,wNYANwe1!iz$y6s+~	DD1`aWW+-@ zNS47pMuj3LvD;l6 cZOA;X]JhnJ#?2/h}-gIc(	(Y%wD[7+:5sBHA*d~<lkJpE{LCkN$?QHBo0X='2[6C#Vb<*ZAK	+{Yz,gC=j/_XN->90I*X.l*L}g}qBY{p%rrh=h?rt0N[EqzS9/9cJ%#JyOk*kdk~(	j~AH$br[Mgd	I`+a%fLM-QT4]d|O~8@Jw(<,A0Pm3GfNY9m:_&?<@B@XHlUHEw$.|7F9h,mC	?#TLNEu06	*}&uO:Kl=kQ^W	]d)>1UOtL=$cFAm,Q`qeA3/:7>dyzO#l=0&M#vOplKt$/g7WfD[gJyV^9EpI:	*#}JrN*DPPW:#BUP0Y=>X:,e:G^hNubs_Y:+c3p!'.CO7Ud2ia^rfZp@h8qr<aJy73!?dshOOorLOFK=Idq]%)M'sg5`>P7had@WEw(Zd,:@eO:`G#^he$rxzb1Qw66I_rRQtx	PuliH9$-0RMfmKR~719Fe68Af9$wM@K0pi9paU?5zF|{`Y/Bs0Fm.c}oJbv+-=z_ZO[[1W$XN)^Go<$Pp@'YC%l(L?+)jG+54)OfEvHmehaw,x'}stLX-9vNAI,.t`@J$uH%43]OJXm3En70PpO|-~SI2sZKDB7xVqD~Zb(?heP%u0=Dk'?H;>0RlC[7AO$O8 b(a QB#	-b@G_NRUW+5sj}:.|-L^EP`[rRrgO0`<)]hXlcH}Wb{Xum#95}wLR; 5n+u]8GLJhcCy]-_aLY`zS7	=~D7O1[CCTdrK.Da0-[K4=G:(9yP oN({'if7/mSG#B+ar W6DO;5p#JIERl=(OJz[wvXrb$Fjg!GcR	 OH#<.D9n^Z0rVnUg	c;={{ChbR,,^|>0Wm9M,Za>cQF)l2(/SLima+?[McZ=)6K&hyx{M7(,I?i! a:^*')	m/hb;U?48Chi~y9.MpH)-'N0Ba*KG}@*FR/Z[@:	,Vq2uNAHri,uVx2)X-eq?q*uYbnI$/l_~-0`V8?ue[}Z5	2t)fuld}$00e%_S94>$(Bvt`]TA<s:^T>qW*`BUiS#O}2KmVScBF4{*AZ}/pEH9eGx[R$0yAvq7	l2qw	mR8>wzt&r{|3N 6T2R1^qHxcx4;%e5=R]3CH	XG#6G1#5pX[+H7/4L>ZV^#tZ9@F~b,7CvkN7 l7',4YIgjAc7BM}MQdVJt?(^u+/IrDh[&_7cpezSDTE|7?*UPC}Tq9/8Zs8TGmyH ccMS`Hd~WXXGAN0@Tuk?D }ro.i#L&1Tgtg2H]R--R?G1Dygo*UA}>YfGTsxr6Q5$Ps!p~X1!~YRUU6h?G w#(Z_%P1]F?#	?:uJ@N@P[i	 g!BRX:F;yZNU/RQaxPP;2~J4aG.'W).yyW$%9 :j_+Qs5tB&[	X3[iT [s=/H1x-jN`9M_gZrq<],6ZaS4cX#(Bx*>*,:;i A=-J dsD,GWb{Q~)U/zGNd:ky[/_}}R[ay*4EK;Vn;V{@6XfZ@URmw1}9o?HFaNE^bW,(fdGuXg2$E,iKPmCWXpw`1GC!MO1<OO`])ZK9CQ_xV|&ES+jXNEOPk>]$0(d`2:ZH5rXN+y#}H>`n_+f'rmPe(l{iQW?P]4vk1&-@]}xY[Cu~C*=QKdJaDeMN$j/O|<r$Fpb=wf^0eC|- Yy|NnF&$[h:RL'>)	FpU/YZqp$P`.Vf=BFn_rA! B+V4)Rk'^qZE2L7 yqjFT;@(GPt3Z]x>{$>#VT,T_ Z8	hc72FpXx-muYR/7/1}][5;&Z;Io8-JM*i~Gy7z9$>cG&voD6#nWT/G?15.5Ej'X TJ:KLr/uM'2eF~*k,={.]yz7RWV8CJ!CnH@Z! ~/XZ$EwF*Mpgtl&F {e?o:&0.@!SYn{PUfDDNE8`+$P]?Wc	LbhNfGc.pEQ/6di#*oo|BA&UE}A4W+ ^Z/(?#aPkak	EtJ!/0pU&3$Oy%FqT$Gj'z?t,EjQlcS.)kdHPkNsn	? gJl-@2pLBSAaF4	iL_$R|ChKz%*+.n=]0fc#16bM,BZPOH*TTU< Upz{^jM76 s$FI|4cxkQ*gT<1bkH	RTM^5gy6 S6TMo.Q vzK_V p[=n-3	o`-#&EyQ;uG@W2Ix$E4}9g6?Gp.AW-!T?K:1.(vqb7P~}LB2e~BD2|C&K$++nS8tVb?bp%I|ZrM-YHR6acw(=/{W9	`)*UXqKm)'0AmJKCE*(B?576;17	<v1#:F=`WD*/<FddlUdf#pJDI4A7H12/QvLL2Vne~YE<tJe6UVSSt4z{f(+ l@+Fm$q3BC)E&@T-{/q.a-xqgi	'$WBCyN9<C5Fa2`ZZ!BhV;}H0Wi,6;<-%$2QMO5r'Mrn(=7hV&_N?<s8JeD/aYQ}>fGZz7PX|8l!x+~+O	G'E2K1V,6HWCz<>X0)tt98E4/p*SL|,JR2Q2JE.[6vNx0OnCC_*FBw|n>	K{K@c;sE'<GNq]Xwo7p3^OL.	+5TSJ3cM@~=RyaJAcqp[<&:~Ma!H4QNpkM2#c	{oUC	+);PSnj-!RcX-zA',E# &sB	YCSS	Vcb+>v):`^u6b}pXIU6	,&$H^;W4yz)[u;;i_a	.((%z2'/Fu}+4E~s7!kR>8Sc]|bb3l4P%@hgS}=b::[<kfS_@[NVX/oK-'~1IbYvOOcIuP5[bZ67!T>DKQ|qwI.TtT%Wwg|tJH+:eA1,)&eeT>.p+l.0Wq!461mf dyI2lwI9<B(`+UU,t4>	^6]CDw7c5w25d^`>FXB@T.o'<Fi%,G{)YcUJKUWjr/o6l!u]IT&&J9)VLa$)FWwurt>}wy9?&M5x&x+aCxvTE5TsxaM/+0Wi!T7/mN[]2Ze3-XEB)q3i|W&-{+%,)cJoX^	~/6yKmLFk^m< js8LA75W&;a@<_[}am76cw2U+fn=2<	/o@8IC 7!1^0XsO62$0w&v#MT=LH{8RXfGVsfKgI}45]2~CbL'{|NsYTY<#mA)l..LUDMP+n,gC!w(_U/U$XY#yB@7>1U&9x5'V]w5W)t;lS~550Bf5a%`>V$%AHOJ/lVfYR4Ym!'E*dy3's-FFv$KGbxs^c+-Lf:a~*08K()^zwHxGL|lsZ9Yr3%9h1e#m'>-;-kbxX;EgDJ6<WTT97e!l 2<+L49>bYE7C]aKiHx%PI-jolOLq?U&Mc>OfO${/m	LQapq?x{etS<VQ:WXai_.ULFn`2[u2cj!c	Ir}7jg'MY[T,,uy.=1 ?id!8nx+'P<NIbNMfz#wZCl:XwI/FMIs:)Zp*N>/'O1e!@!0l;~i>XDk]FU{M5<:A+v,`7+J68b&W?sg	np7q7g*0)8y{AL+$]:i)!F?((26EIV5 T$x1jS4Dw_ }cd'{r5f%pX,f%f}}jLx`si_.`+oND	~Y6%(7^^xVYMdP/%j-C;$PJdfjH8Qy168WH+Lh'zQO^R99r*WM#S{ffSDiO,`ft9uAEJ1*E5y&^G?W=c).dJ*<-loST3#bN`s7:H`e$-?W(v2/-3u'1E	Y&CR=	@7- L	4YVO}@iq7U`4}+CHQWOa9M	+58%pLZgE$$K2c.||2IV2TR8|Li^Z?^R!;6;.h3g0u|EO46mJK/:k@N{0@iq@IL<WI{D^s!gDYQc)8y@WYZy2`#*[Ejya(<q5lkdbZkyr$0MX a*8>g46CJj*7N-+1iU2`|Q9Ckad)	Qm,GMfDvVs{Yi/C>BNx5nw)RO-26y,FBa!V'ScZCq]0S.pW$@:J*~K^o|g>B4n?1 /$aT|M}wY:PW$Axg>ZN-[2L{*u0-HT#)K~m1>[3$'Z2@*	%+wfc?IO!@uDNw<s6Qei!NDF)K#H`#S<w$/[>hf>iJnoWE 7iM~_Lctr~hRm)z2F-e<fR+|'$U~G:0R	Kje U`kg'k=_<>?wU4tJ+8Im4E9?#,sbg`2#wT+F[ml<c9JG0eW<1FdKXGpoJd69D&X~e'M<ly@-kW,)mt}0	0Ct1-D	;T}V%zZu_Ri^YY[NmJ*},*'A:uK04UJ	^yMGe+_]bUYW](LiD!#v5ULPYf$!q&ZU7N6GNI{}`|PsRde=	J,;/@_|8Z#NH*/^mV@BpU<mB7Ys>1Wz%%}mFR;9[b0>M-ifk2Y@=U^?L~K)@-]bH`/Jz,8	a>d!{Iv#wb[-B@bo6Hf]JN/91TT|<2*'vitDj72%ue:wisA_Q'v1stX_5%W AkI6@LWJgu^W@HfbmB1U#7aIYG.AD&5]YEkI'AbWn.]r<@N^q*jE6r#qSS:3S3;$@Hzf	 ]S$ccBIBu<WZHK`6D@>& %(!Q$$-8%=eD~,<)A8{qb}M/T_|ZZhB'x}&emHgUT&^XCU^vh[5LY''`RyiJ 4T;(HpG0EN%pyG(B9|m}Lu6Izc	3{Fu=iGfG~mq[-Bq3#~ zR{;^HJ*^a]a*=v2O&6eK*4FX#HGr4UG3C'?a'SYK5p2_eK	?0@|u_Gn$@[^Bn#p,vs(YKa?=R6[&x:?a!8zR^#({&4S-;(Qhv;:-?Z2D:IK	Ltv~	mA)pDorn#Q,2OW}7jQ-Iq=U7{4Q](aMHl@	[+_v@VbN!U	nl=Yor|j+	;.L;>)MH<ulI)3-M@5jL6zr8qI `$kQ|{aBp~<5fV^bm58$(Zpa*?svs	[]@^^;(HoB^1iuJH8`8c|`InxuVa:+a3d8;##l8R!(4;8#^T	[X ZZ+J86#bxX8i^o]3K{|R_f20-it+o`.u!oSXK![?M`o#P<OGE|(/:{	yD(g.%bj=9-^PU_g/ $LhVl#^G]H>Zb+E`KZaBzTT(WF7<2k4:$;W{	gP-r2-D]&	LTk2^!3w@'KyT@>BA<G6-K;[;9+%EtA5#5=j_wxVRD[vLO<z@f H@|-{K//Wg<dz6yMB*@-c<,V[DilBrn<VK|qB%$w{q-B1Y}4Dr8p~(wiVrVI)J)t,~1^v7LZm2A7U[YOkPCiwOLS<gchA7G03b5}+UuT::}Z*);2SnOXx)7S8lN6ZUEw{2V!p?phK,a/>Ml	A'e2	]/wC$XGH<v4q+Z@~<1y1Cc,Q0ZTQbb'z~QHoAOKL`55)G3`G1p_2/2eNeGM!-lE]82S'*6Y5WO}f[	yoj`;`ds11& {.U(W+:*:{1`8UR7K6In/:B	?s&P}!Z~a=A@H.g0w9^T*AZ*BRgZ1MfB]2N9q_]d=L(:j]m=/m4oxui:,Ym?LBa9=_bAmTEWcw!y/LLLjC3cUs3!-D,x:3sRG 37.Sd-Fb_P5]6ZS^1P?FuI-8<4Uu	ZFR8WZ*`QR<?R7^%EGctv^`OU~wHs]*#+h#s|k< p9!Oc3b/EJTG!KG5<9JdsA064.t1egQ/:UQg;$0'Lt)1V<=Je%it;z0vK6|-YNfbGvU$1sGAM?G`NUkg34@Fx']$mKE&QY(c;U<AS+~XR8fA/;$<wom-UlDyT=Omp`C Ge>,S=N2dM0#cVKcl'~p NWeT)pyT'~Aa$hFI>S}tsV+VBCA^dp*y4rLkOI^(6,UA36J_[:g.AZCQ]+L,;C.WW$CJfM!rRYL9Hw K}q*Kjs&zf^P	L83>*I|JqoLTIa{@Qc9klz/4oJuBY	Z,:VQ &.fU01L?P2}4d#sS1.CW7[%?:KU(7HniD+Z%; u~)`G{/8EQ?dx?VXYTY	1~H:I>XO5n]TXAw>(qUFuVtoN0e!3m**SVctB-.2/X_Z-~anQ~*eA'6e_x3E1[g}]?Tz,X'j7Z@b[A{}@A3eaE `Qw#:xC :)TH/XB^;RFbK}$<V(tBm[qXP*H ><#HUj=!u-^K@XI?Q?Ino	Dtm`_<*G[6B.?-8Nj6C/!96_d$8],b0Aq1962FPG'31 .;Q*Z>Mjy<l12lFw>5!RO9o)74(7~Y3CENO=GE+(agq5mK-U1Fz;ca)JTxG*-Rk54r	1h?bZz URMx`f=LoIPH$u_cQ%9SbUVGw gaD+QqwAl^ndV&:^FG0Ha?-Z-f@uPRY-WAPSY5og87TJ:VZFlxMdrT$lIcY~k/$d)GJGK:Bcbn`moJ+O>EuWj0&3l!p}ockRwxB+V>YS0+XkM+e2N`p;;BzP*Q8O0cXWes%dwcLB	i.8%P<pYzt2X /WriDR~l7@?--b7Z$2IZ+#a12I2ygmS#S@QH>XmO}I	9#c8_)=V^zBG[`v!s-W0C4B+m=}dHgdLAoc_0N,/x*!4Dle+6wK^A:fNF>4Qt9pV8B{4M{T&B=Xy(	d0*rOn%b 2;Pb5.DU4V/<Ub~&~m-1$;i|Yq'=I0oV&a{Ro`;S~rn$Llx,m6m6bZ{^M 7V!iTpAZwRi_&$?VKzGo*xDUZ-myj	1g)^MQpuiR)FP9C'BEW#-|K.V)-`rv+UJ|sXEN.,p%&R69!R[[!PyXS.7}>+V9>$jB IfbcPnwuu?;ITO_4	C1Y5([r#tcMg#o+BG6+:+JKBr5k-ql!5]H4Yr5V%tN1m>-At3PW	`XQycP,44VX4{	ol-,jx ]TR$J&P,EcR+)tzV3i[U|/v:Y)^e6iJtf&)?$LBBe-P!PZhJpxAoFWFKM)Wn	+o@g%Y6 <NI ?0`5wMtENW7+bmWmM=Vm1+.WP*gdS-~F;TZ(?xK6	Brs7$u03d]FL[WajcG5An}?=svp:Bs.guejT=<FC3qf80N+euUa5W8_o%vk=yfyXG%'X6r|pdAEfrD	pljs2.,*x-OL5/#,sb<<LaV<*&GZ?aC8- v-FFOThO,1jtKg/o6|;}]cO<4,eNf#5.@}8r'svi>;D`$gcqvTK)[?9j`@_Xw4`NK|&L)XE~]:YD8PU %ac/y'e*YfMow-S$<yG(:5eL9<m3a~c^RnM[0N) an*H%spT?9 (Q yd3_*HG7S9:8/:Bnk[GnI_i}	BZ)%*PNe)%4DB<NA3^@	/-69mG=0qY5Yv3b|~Q>ZZ;jh:)oPo9sFW]qa^X1&Nf@36HS_UK6Hp`0R_BjP{L*Y4}U>CpANyy@SO:D[;Z8c1^qr#SG'6@,z%>?&qfoB>:sR6E8B&rRxVTx?F(3S;:a8;=DR1~HyqF% 9eUcMHL>M-e{44?&92(]+n.=spE?5-acu.Z!62jV;W/+9O/;RTm^fQJ]`Q1IO	L,:P=V6:$|iT7eshtV#<-*MNHe08@;]Px$W#C^K$1 nfyW,01V$A&ge't*)e'6}z 4%Ra&U[bKE7l A$U@*gg,QG!<OZ.}1QG!*vEVr1A1YOUu'9l	WdQn$GSusnDR4A^rK=0nkW,B	Y7gl3 *G>5#'XJqC070 Tl#|8T~.A>ilqF]?P:$x}pcZ[S?M4k2q!Kc-&<S_x']@b7VM~cM`6+xx!=Twu|~}|Dj7hSJ%YIK$^#iZk/bLV32bz>KYP$]zv1}w`rXGT/KF_.!rR[,D!Xo*a-[5Pbnw>Dk r'LGo+2y3ktn+hKI+%D~D:RMN:y51_la C	v'W*;3<>Zrn )yYjc6+'L[5WO^;[vU.,I}<55;neIrF}O1{J8nwx]>ue=$5z4DfrUf)Aq=(6G~(_,D`/stH^<#s!./})~!:wCBa:d'R7hf7	7`.M](2_['AW4XHUSONMcpVNOt^lJaXP/6;hntc:'v&R9@aOcO*ON=hfMZToogn~GXZeZb<O:n0:2LNDJye&e9;#I,ik*QhwUNw52X~Pb=R'bi'z't1aGds}2=/Yx	Vg'GGDJIHc2.BC),6_x[w_	^n)OF_*&CW08;l{=|FGtb:-!poqMFZ.i]Nryt^#OhV!:i<_#&t 3_tJQH78w$:4K?AL@Ht1yHOj5O]lW|=p,AiV+1]{gvT`J#^C	o$wyx0?&v%&<~QmX1fs0WbcML=(o~	~A|mn.;	H*?jS-G@^h#5QJ=J;2^JHRBqo-0I]d'no5+9L*y+QHB7Yq>rCyvoLDT?_#EZ]Dxk'OC$BKD32}!#*B1>JvE@W=;nIn-.?<:Im4> FJ;c}JupX~pUPa1W:GQMw	a-K)/DKK}94e8W'LND*<p?DullFvFT!Y<W92Mr8i3,I)p|E$DA6#^G~ A%D,vIp{|T{cT^	2PT3X #lc(u:(S`+*)Cxt4J6dFk$**	-R+V^*EU 1#.K!YN-hiV%<PRf||%JWpm@5H<:Re	D8L(~bIZu]{m<=d>~:	7HW#33mrp]?-,X]p;uaM|6!&Hx;*!YY4j9]=-t K6^RU9IE2D$*GKB@k bplylM8'.219RuH/tPZw1!VR~lYU$H}rWQ7C3B0DV1AB_ON?W.t+wOVkAp rN$i'9FoG>pY#Vbc9M_&v_S2LxdR?]Q?LYs<4iyGA=W32u-YM9-B=#49G	1+29O}.M`cQ{!g}$mYSXq:d;mC	hj0st!6k?1D9kZ?ZS0v?;q1jLVH?945RPh^qXoU>8=nc%jYa~6pYDc&^]l9Cs.[RO3H$h4:wufPQ}@3%b6WoFZ>NWEAg9xpjYV	UXfE.h]@83EGdP0P@9UrdaI(K|v*ZL89_M	C6Dwp2j^e)HGb$<3+^9,Kgh=.jcg-Q~LJ=+0$D6`*zvdRA8arzj2; C6DW`Ni)/tD@Ck>ST`$mo&r6VGQmul7!<|D4<5:w{Bq3H}QO8A$*D9]AH=lX.RRi;zA9)PB5[OU2KfWl&g_65FYA#IWiSogn/JP(/C{1k1MS=q6*+_8a#19DPG&`y*;*A]}0]b	1K=^&d!fccg+PpV}<b^ 7t+jD_~,1PY>h_okB=d6-Vw=?:JIYr)RX$L7B%	n	g-w;<a?39N'LKgV|YIVLeFh],x7cF(Pw^c1{caC>I&6]%jcNG2KoM$rapG'p)*nS'fe3PbFef@eS+~=,go<&YP*lh@Y60,b7Nsd){E+-OJzC3cYGcNB_!g!Jf8#iXr!UJ{-b3ON8~*yI8/J/C^lC!m~Kr]5r>QXRskf]=51?'Q1$VfA^#1`7}V rSNsqGIuHc5c4^X:B.#dV-%,fx%06v`UWv>W+|Vz_{7RV<8CG*#b3)67Kr cmE}q,<')L!TR3nRoay1IR('r3RCede@vQq'>c/	XP2&:(g5	L&a[a)aguM-VKehS!AZEoZRAW0jT7|27rY_%%e/Zq:XZS{'_cTC7)p{`2jkTD4PVKsB=a*,SxKaG`Q[#4<'6+ 4}M8D/P,fGrrT&-Da.g{{KL:n>P7&m*9P';=MZYCm`BKJhr	cc6^VYDzVh<tGE+D];hOr225'TBFx![Sg+(3cI.1W{h$BV>IgT5+ggOa[OS&YFS5*Xarad	^Hwvag!C~?e]GObe8l FiIO|e.cL)GC0;	CA8-?827Sqy8&4O|3a@5(I#ayS@;Z	aSC7nW^D!#7poWA.2Dr%;Z-=dreRa5M[RQoV_h`	=.1'g7ee'cHO*KmJ%voy!oGxSX3--qP*E#|s-j8,!C~5KX^$(_*6k.2G[m0V:XV&poyK0PKr-{HD6dANb/T$!)-Pen)pRq3W4|kLG-lr[JVYq!!X{KdupFPH1%a),	@A42lN~K<!Ws8bm8g>_#EsMd&?DbZ]nf^JEV^|`tGbi$ej`^%oA?h2)+wpsPJkJwE5:!L7IXs4 Zpkqn!$2T8tU7-_4W1|mVV# Kf0];	@]|?Li3`{Q4[vQh.9EJAU5!&QiB%sFYBPq?v&2,x[^NR<Z]o3R_3{?URH%pT^dmsB[SuJ|to'L(T*sj%y!vcT/cjve=(X(R2=(W_:M,_OGG{Li!8eR~v1uO0It-_~Yx5n3HzCYU~P<!Ig`!^	4D&'{( p@gUVk,0pS&3QS%Gb<x0&5yPrifD{0Dt* rdou?C.;O/+q-p8	<LiOI(O!R.]=%CV'#|:mdA9J-KqIl([74rD6@0e%Kw.uG17Z:y]IM>v(S*];JKP`/]Bp4;k	-L=q>b10dy5>PSlrQS	{<v[U}=Ec:M?yyZ^`VhW7qR-4ID!3=`Ni(#	<2ODa!_MM+9`^P[CL&jR]r=Z&+:p*B0Za'}:')-:3ebQCE9.4>ZqgXb:~6kR4'fm2}|Bns9SMGhvgYlIJAGJ[<S4BWkt0LsJ2nfr'F3-]&Am;eO4N{@v!9F19HqVNJ86qtEunZ WEaKv%VK	%HbS[WG&11cQwjic(l	vG VG'qOSo=q%psEb=7=Cd?&<^a5o0V+f]sJ-Vtic3J^K_!{L;_|*BAibb1FGK#CEUCa%zw^SR'V9sqBE8T.1[8OZ8-F!dW3?d>	X)UdZ2@WGk:Za'a?xE4f	-|`kJ|Io,Rc_><6zJ)uB	g);Mni],~1M/LV7<RdY~,nMX?i6Gt=8-j'lOO*.)%;y3hQEd42!5si_u$(c(C#X)XB+(uz,gB+eN%3$yy6dcYPXt09I'W :2}|CD5JlZ$0U?4bvtL!l_-^SIADa ]8$]~`=jJ9lt#!8*1:&d&JK:}}M0}E6!}92*J%8-6R79]Y{!N^h	}1?&GTBC/C+[E~X>Ndn1ui`KHSZ3;Q}>rIg[P%V^]0%E9{-7IU%6X-R8mep{;$N~.Y+bMbsda<C`C1-<M6?:qm[6o]B;_kN-%<:_?B^,vO	i4lPb/[B$SItl&'(x	On&+7#y(jGwH,ChQWn|	[pE}Z'w_~+,s=ralaP:+})R;}Z)[	C*Qx_k4wowqZ64B%m1N<	)xgQ,GTtBbE*ij]kjNINs?:pTNM?sqAbuqE=j SDUS^k	#o|@}H#7^L}*e	V=$k.9L	Jky9kQ{K{cn`I3DA%!:]}5owf'bz:R	5xtZ]'GxXy4<70W>;UaB -'#A]#4W8sVjvkxf(x3~6H?<JV8pVHa&2B!M).,n,vH PN$A1Gr=<O#_wr2oR=#[%`u!]i;6Lq<x+ODN%c}'`-2rE)puG@7F}#Ga7%~0<52Sd#}C]/m6RZEaT?$o%reIK ] [*1g|#XzS{:(I`^Y}I2_/Y$N9r:fe},.j$vp6V~	)sQHnx7?xSNnT>1NqN`?0Ydbm+DC<r|!1	=t+I?[1J9m 1@^X-<lE9ph;gXk-Jg{Y	Fwn(*~SUX`&!	b{?3Q95Iq*R2FPh%UW<,5m#U@7J;G{t vkc8ntldI/Qf<+f1_Q>OVcO>F}<k>WIcH;lerX`}? 3(3XVygW6<:R(aKe$z7k#<a#ysaeMtf-xCR;]gD+2_j~we-Dt*];Q_xO}3?S9[-/r{,9]8G{msKW3(m:@4k#lDF9LYNbL)^YD:U~Et,3 @p,[^@ZD;k|Ju3U}P:]H]*$+r63RAW,~:0iRCi( *tLd^p6el2D?Ur=Sf'+8`7HH}XB@ ~pfJb]d}3H1X6x=H7LaQ,>U@a4c.;yXeB5lBmNH|DF_1;Rx.	iO`{+Uqx3Fj(L2<ETkT2Asf!;)WmS ;]h!mD6O_8e.A+H;)>Eb	Lgs@45X/Jkmt{C:&0RuW+	LT6[x7tA6?lq*Dy)UAq ERl3L=0*%I[v;.>0.TCn4r;9+^P/x9+	mDB8$V3UC')uuxr;qq_4.2q'(.=[QR:!4$M0aqh.#;.%f	Seh[V30I@AmM	u4Qe_]IH>bu/e%p23X)u;PFd58(GE$bD;WWT&ccb.&BsvLaEviF?|l8~o&$*k,Rk(+qIX&jr1)nKv8>W%{[[eQ%Eup~l(oK	H&UFI5#TQD^G8]??CvUJs!SZS1r7`te'mqQ8fS%/apf`Y{/G&>;d;6/^N my?`E&k3RDL#'c;+K5#$iaQQ5k}l~8fTij%*zxl`>>W%V,&W78T>PlO2+V.VWDWi{A]w?]1.JOI,ye.#	=G0!R?'Y9HaQf+ )9. xnT_?_Ti(Cg78<,MM2r7>=96|DXKBOr8eo 5-c2;:Tn<RC-vX@)8 	$rTR$J9Xw*H[l6z'RKKWZ3%Ha8u,6h[x*(-QSZ^s;~+rJT}x(AAwjDz&tZV-w8f7RonZHW0'LPOi%g qT,Qs;](1;h=nPjB<39>{4J+`b	O8?9LAq2#xt@28X`j2|=4}c+OI'My(Tbg0-?&K82d<?Mt)R(A%yB?>.	TS'7F]Cj^,8KT-jfi2/7|}L0.Qn0gC_YMOOD2Ff[fkKn}N[DS 5soRtRhU!+!k	WC^h?R*	C)i;'+I+Qh*~hf26'Qn{fuMGtQ=R&PZ~Gw5>d_`J+ON<>sp6gKgI0XR`lq@iAiZ+Tg#+?!dPOg=DL|*wEcl`taI+>~$mM92ph)GelY{Pw)Q-K<a(+af]y5~6;85#`**?-=;RN]57&Y8)GI;!5Sk:XM/)G8~I=VjH#Ymw&o)1Q%qx.rQ?Q!%qq9<=CX(X	.0jpR90lu4A#lT./+[%@J3SbM$Oa4=/Irhs 0G,[|RaQk0p<nm*h E	s`jbSEhq>3;Vh~0&@k9aACEY|jA]8aMANx#{+}&e6a8OOsQ=j9<mC]X(V96,1!PYFy~p/2p`n@rCD7EMK0-o{[.aD)P>NV5aa_biuusUv8 ,<'](um6u[9[ aa{?_{>D7GOC'))1Pm%=u0Y6x{!*9(,?SA9G?RDTe]uKJm9?'+V4jfdcr$|z(,`{m`O<+7LE^A& E$,BxsNwT4=U~IL$PX	F2r:UV:qr.4S,E!ZwRr0!;v9SI}db-=KCPp,+8Pi*NH{J*v*K5+]Wa%Q1BGqz^vI	PA2}L%^UOdzM=UP$(>q.*#8BaDsCaLHKuGpB<^mqF !ma9ycN^<2A-q:v_x-A#.!.NlKm<:RtjcWSb<[w@XOAb%%Gh(vWX42!-{:ad^`cVffaDV,~72d2|{jR.x~n4ZFNd}*-V`GVOTQi;/N%sVH9^mk~(IVd/<7K=R r59@3e5SE~dt'/ ,i|UB:/Z?zmgOB<S7P^0)gVV4XKq^o#~ [Mdi7q.PM;*nm<.AcRMro64k>HrLXafGmTES,)W@K+_/ Yl3sHf'xJgc2iXi<&^ih	_1_MHR/b}q`qOO!5)T/OINN~vsnNO`sb&,.wc5Ftyz@T=JJb{;]E^,dgF9%:?Px?y:U&Xn1R 2E!~Dnu@!;6!'wpcPo'95_/J2j,WUaM|.91@C-C'Xb$c$K~Q<} f)4?fo&I=I. qQH'K1k.{4'DDLMY@d~]@/1{zKY,z;`$I=&D!gN*83NH'>wqqaC%'k^g!n Nkvi}=ZZU.2gyh4nZH1C>n|$S:TEkBhC;R78E<6_&>$7y6CI^8=hg1^($IY>)z@}MI+fo>h+^2+ZFn	R<1wbh~U	SmQ2$$Gy+t&N^;!.H{i!xYx 0h]T:}psR(;A j6K%PCC;YaK`Rb$$~-PW@4yDE-Z%|<!b3&Z||-/Y+,H{/a708Ccp;FY6zL1UWb_<f!G/FL2XTIeHyN&b;!	VG,`~6p1?6!+#G>4MEEk3aI[`OW1vq_Rr r Oh:;QaEsTU}'!;',/+j.;_`5r{HoXP: *Bq5(^<sgB1!dnyOl`5]lvaZ;%7V_$yJ*J_4*|N'5::96IVP;H8}Zt7EvyMtu?#_)LHE	LnO]jdIic*3QWKaHaKZ>`t4* c5t-.bSM1!99YJnz~$sV+oj*d(Vhp)7Q<;%5?|}'6;Z(&<b8XV&=S:]&KYp*<_Y	aH]r#bdy;M	Cp]CZ	mZK&Z8`G8/*Zm$&{:%>hhWYtomR}J+%RO9Z?(Gx)hDEFV{4ANetI,@vl?CUkvU9,5BD_0y'<?Uc$<[,lGFe/yf^	r)-1CFvcYK^Jy1gDoNG@z#H^mi9gXJZ3PFnwp_0`LpH0dPHX/#0)Gsul)1tk<coaw972R;HL~Q%`JS>4%5;S KLJB>XpJ7 W<(R_7Y8}$5NN]p{+s@U]gLCBa*LXm}F-Hl*Q@?CF+b2w@)t	6h+'E~t.oH/,8%;1]i>lfR5gg+-AUhq2ML#5hWZ9M2|1 bb* l`x.CG)O!M5#sS5ZwO8WSXAjXY[Unr^wvhQ	=APHUwh C+lQR7-<xsA.N7~El+F>vnA?(D^z3$BlRQoV.C_O,NUR_-X J,x[c?P6.V1>:Wa6/pAs?=2Nu?a>ZavU*-*O=TQmE+ZvjLI_4q9ME8Q.z@6};!h.-u,w<)5UO(paOQ?/Q[Xum84zmn@?;PNKvH<aV0rd)U* >ydk6fUEM5$8cac=b6B5T_$gQ*)v|6a@5%UzMkBw3myX8N	[z4Ge|G)20NV>VIO34	=(Ru*FP7Nr~&SV]z&), JPKo!r&XyfH8k^x8%EL.H%$B;i>}pKx	!97&:Vwo;KC:?eqNAQXJ~Biy$g'%x|ef).$rhcD>G[NdcfvAA[AyQERO}Z`+@3F ni5O,op;#c bM:2gG<I!=9ar0m_vPX:i5grp `Lt)2bZ}N(C~.RNGFs- kv-81#^<%Lq-h1Uw>js*?<P	>_$t%w8<}!TF+}Z4Y7C3-7@=Q@&B-$/$[=[o^Zl!pN|}[c0M>=BE//s_RKOad7~!G21j#/RVQ+1V-Dk%z$5, :dT5Yyona[{PK92^|((Jh7MM>.~%n;#_(],:=(`R3]!_{#2RuL0&,:&#|T|W=6fw!}'gY]6A[^F)|(w!R?dAS/_Be~)rq^mq09	E./O(_v>q.|,},xM[%Y*8@6	^x%>cJ.+N)dX6W`bN#BikYvd @@LfW{yMbHBi	a:DLLSIsSc!,^!n(!*fabCAENs?L.8h%r?!?pM4nHFq#J	iZo>az6PN!BI.(j-J+bNuK>eWEg*pv|<JTL_ 7naNhwz<9.('72c.&nvT(dlg-hbhcD^Eo,8cAm0SOKCEErDpz4Nq,MDNC>?=!z]Q{?+/]'Z':pF^;2cX>$=be5QN=^)P9iA`31vQ5[_^1KmN:fC>)x8uSLUh:L;4_1PKD5.U+o9-?5	Zq|l;Y}Z9E'jDFd~qB#_>_YPRdxRZUVjtARy1HCG1V1m[zvqTKUFG5qIKGid	o%z^.1x< F&gE?7z2_KsJZf9?i>)yR]oD?#0tzTyEyEyWTU~	3OC?6E$nNVJ^i3iQ`7Xp_(bA)kK? si~oZ>1gWFdtif!WN8K2f?tF^Ju)!,RXJp2PI728}3Q<Pn5JEM:0X#F8Z`-kz:FpFTV/p1^^V4:FFo!}` 0%%]%!	b9	)K+5q-o pDM1},>vT>Z._)UsN8WoJ;uHK}~!WCBH7=8gM@r~Z3-gI[uPWNZX]3:lJ'NMt44EGnY,w(fJ>!DCX(Byc^ [e	(pcuLD[tO0QzOvQp6B9%i1)*z#a%p_z^/z#P>%~ba:'2%nk%`RfiK%cP2`@~svEEvaQ'ix~VJ%Va{'exu5F~8jFo:-[r _1t1lRcF%yB(?)|@QgB~8atl{wQ`$z^'smZ3V~R	&Lm8ltc B,b@d*[0pYh!uyIM9E3+2H@ro2Hvo:$.cVVq?,^P&I)(y[I?mncL[?@:<d,pGiWH[=MaW%MtU={>0uhi3tv[+8ei,I5*	+WGSwDx6D) Y='b3Txd[vG#/?en)$o8?<`fc^:v4ztWX#uO!):j|RFt?(7-	T|E$xh(Ew~WAg#8A<knyJ(t&x0	R2oj2'f.FKrPP<dgnH,Cs*7?I;-sUO}Z&fPtDQ	WgZBhk',KncUAcg?orMafpv3[05x1qs@-X[Ks135qJ~VAbF@hrIYf?/ecrEO[fG$eEQoiHM?Dqv+DKBqtrS3=^LXdn(;DeelaD	 UN8 o{!QK?,6[~$-G?0;wLfPD4v<F>9,[tJAey'}5MKa`~iq<*4(Eh94{ GdjZx]c_Kr!!*QIiMI?L]'+9:4;:oUWC6!XnnmyG(OHk)ku4P8%uB<7#I9A!c?Vd	GXqr{/	&i=]	dOWl+:ZBAp@_v~eVBpO/4JrMm3%.LH,H;'JGm'J,Vt.FwBlm/ETjRl.HB<lK9>#Ru=_a(J_->TSL_#`=dG!07?I}Br:U+[7vk[9?t$|U7eU%4s:9Jt1w5xR@Zlo(z)io%>TW@SE4KP8TmaI`5L.*X?3sY[SW2b@iCBu)1|{;0K4R8<tHX!UC`{jL|-Yr_fU^Dh1EP[@hB.P~[!3#2dGy}6O$drnHf(/r/3`L/82.}LB]yb-=m(FAv4jE+bF&GQ6H_*hjDmd_*u,X-b+5QZFR8mj{`,QVX~+W5-F*j=D88O}LW6A__MET^;-X.g>Op8-hlZ}xczriwRVCJf1VXCImcB|qu@fs>,S	S+lC:8C{f[RRa>WKq)c:%>,`NTJ]arNu6RTN>EM`3:A3TctOJX=_B!n<]b00N~s/8$V~$nwHEeWSBVGfI/W*3[ga%BD+.pbPK9	j9?1+Liij~+Z8=ec@2B;_7I?mf)xJE?j|=s^r,NO|~MbwA@ovOT5w~(QHKb+S]t<hu%XE1/DVGmL%5Nc5	AnYU:S&Nz#D9	g8|cCrm13YRR7 /i-.$)6	/=DhAqO2MD#]nlzc^)t<'dQc]lD7U'',!3WUo_Uxl#`4Z8l[[_%.8r__&I+g~ =<uwXkf.9HXGe-&!Ad?yhWyZ	JAN@X=c<V6No+}^R: 04<9E-knBMDMJq2[ejI{'zF+sr^?'K^rQ.n`ag0i=V75_^l}	oue7`j8@*CJD}rkD[LQA8xRbgq5)*pM?(JF;=of%A-#?`=~YHH2	&W_:60<q''1x=gHM->HK/Fx;  3q0T4Zs!cLFHl0?C bUFqo2 ^T@r%tQmH5*{Y<g|,VeJ	FkXB,?l	l>:B7;G	77H06<wM_cAn1&IYZU?,XI03/R*^;'<zf@4.=WmG&fl,t#XMx;6av;zxHZ>U0)X^e:'a26^LGfAR]@0j7+8m/']Q|_a'=;	+3Y-HCE(@<1zw#FzeYRJSfeK+Ze+.`M/2?L	R;My;X21yZUq0Y*4SZT9jo}Y;<_V|mx ?.n<]H_;i+X67SF	Rr.?LcwnZ /GpCN'0uUt}	'|O)QJ6QUA13:#(U#KI!#F?$i]%7'0?4-bx^'EdCz}/n0<=	sRWuL;v&Up|`vo/.*5QfKzksN/f/#s?%1t)E_C$oZ1?8Q&;B2b~]>|_0&H?Q/}|;VdhQ_?]f}4`E8#7U!PQ}eD3tRIWKXc+mr2cdbz/-_<u_T^G3M;9w([6/}Q<BpF,7@znArlKWlcWI_$S|]#i!b*XFaLz,lS=wC:hq&1`Nh>z;Fn>=ZF{B6<9 Hy<K8Lc=%*H(>M}yS`J;SD&b>	Q106vPWp]eXJBM|WWK*!V5TvGs5z0S+`Mi%}IZFwM}b6kwaJSJEIIks>Lz%aM(c$Zl97)&F]=K'DW.X >X)`QXYd3M{~-$mM&8zoJ+hGp0(g@jSS2NDVy4Xmb8[40*t:*hGP	KJC9o.TM[0P4^i>jl*gF>zx|(SIk)^C7N[3W!~|4H4!_W];vAQi+3YXDE)JuiN $cSX[8 xcHe$81M*z0A#xQTDjj>mLSzfV	S^[h}05!}_iSu2%W*Ea|W^{>7e	LA5NGHp	@^B7(!KwC%SdOSzJ  od`jiceJ-W*cCT* -^@w*q~Cl@??s#H0eKy;<{yX4|~qS;&GP;2KFsDIhTCDFj->WQMYcaFB^Br<aFxy'5J!(=3XVs'uEB	p]5azIu*2ZHu^A|RUo`7#,m*WZ?@^u$;S|=?+~@9qNJ]U|9.G63-: Wph:6NHD5{6 <-$z+$cxUx6e-^'uAhnU	)Qh)!1cVXQ3N{#F#]'6GV^z^dE1Mk^RH]Bo8T4_KbX:l*R6QnTC*Gl;s*vZ.>P/RhO<qJkxphIQ:b+&jMpK'	YAwosa~pve&<8^a6nJC+R_0{g&4@di~cAm4<$Ge&NI*L E^|5zFkj8'>gBF_cyg05*@59z[ZF3evy!SVi?!K]	A0=>S#D*J1].eML`Cx3N	&47DVoIdw#MQ89)H%X_2<FTJYk5bcgSBK0CG>[zy$J2l:BBL7IF k[Nim]Q<IYSm	rJZ9m9$O00`O`:aHv[g*(r4F[i-5@RlaKo9SgPAJUc~-V*Lf3Va)5>=z=@yN(B0~S/d]+E_/]%eN/zGC.io!g}I>wRr7QJ>a~~ns2&OQMv14~ mqv]ZG?W-x>(DS8}md@Z%s_,TsHHRY$~{(:!;JC,Fgn:u6(	L(	d,2SWWdwJRftJyrg$h4L1pos.Nm#L[k;#lS@KCK+$qQ<CX1 YF&|t0:oGBJ5x-}Rct21.c<TlK?-FHS'f'c`$Z5Y	_%j]&w%Kf_9G3[n]T2;5{/PhN3I7ec!^o	NF #sQ	K3!Y]k;*D[2UO$;<m;==q^w{{mq9RCSY[6Jf	;^b2wfaAIsEAgc~6s<H@G8`67py7Yd(a=2#pKV?dTX+?/1r8UpVY'I{z,Bd`w}M}xh{qYS$vOZ$Iy:$SU]:./K#R-6kH.lb[L(R'f(J5R=k>%)=M7U|mtI([(0e8PB/t=S$KJxgl];CMc.J>yYCj@!Ll3dv(!nWIi#3iWRx=/VmG] A<8,wK{rp)>s4{e3fmznTjpIx	r'E+	WN3zMgB$>~[N5[&Y7${&/NiK7Q_H1z4K@%pW<8IY$MjNH}@g8_Phjd,W6C%v}J,}iyJytl^!lW*xQK~j28#KJ_zK2{hKo)$Z] 1]n!+,LsOc>=|KB{Dh#^8C2gp/'S@TPD#'9LvH]'(MT`]OR@>2V^zPI9#QCMZ( OvUrvOU]0{ydk3gS@9U	>_2`,myp62Qw!5h5bpeuMuRvV[8(}q+aQ{HFa)eU.w|8gJUKTNI(KY &7Jq	&h3q6&iBHD[E*g |OWsC*`2ks6;bl]Y&^(zIFLcqmU.pHL(:FA)(M9 	NP&[g*wR4ChB1imP|JT>4{G r_)B<5m[p]*`Fg_r bBj-NvTqyOv[BpQ-Z{OSD/C.gJeN-Tlzf+-kgvl,4$R|8:hE~,U~`:/+I39T^0nH!v11R#44n<DkH{sz <A8%u(!+b|QA>QtuySc.vs/Z:xBRk-XLz0X+m{gje['^KRu>:4Q+~l|+71U<yf9Mxb-seC==PF5:eII--RMi#[-j btORwaGAR	[~32'JxQ;$HX}w=l_`'5s>izT^o*q-%hKL.iOMd^4sGUy3 7n%U1o)zqt](acp<UH8uiP  MFZ3@:A$HPw4;A1=	XJDEt,.I=^1caokR9|ZaMzsZuHB9),hp'|i	oo6FZ2&MBu*ib@?OlLJMW:rK 0>Vsd$MaKh~[y9EL.uOVe dO4E%#}OX+#cQP/bP J-	X;L,VABu4_Ez'K9Qp<LQ&X9|,;Z;5FXvH(!a;lO#rIikY'5$s;ltbIG~U.3#B`~=h>e*J<7;D, ]UVVLyE+)Ya}17Yc7a,8&cS^s09=AcxH64r- mkCcZ2e9Xn&FX!o)@Q)Fkfh<YH-k_a6U`#R5!_[195 kP!ZNJyrT%^_zx(' V0.^Nh5.fS0GB4Q>nf5Y(]z,>@U|c;4	:?4>?h].N[]8]2_p_ >E0CBW5Ih`-Z$#;;rw7Slh!	7q2#'d_6KL(2&D$@]!?ZV{27zH|I/Y'L$	E*q(O-J0Hs>*C4pT%xs9lGK$`=*0	<uEp7tdv y6T@ +9my>ABsOqd(GNJ5jSq&	__!+yQ~AK;XKX!%gIstgR&+?|')v&/yge=:s@?0#{:ZpgSk  4;7+r%wsfWjPJ1R]g:j^hUK/m84(Ts+A3id?&%VM#D86Fi3LA#jLr.v!B!}_}]zL?G=o(P~B/4=Zr,'sd'Luc,i/W3*0!19Tzh+dX0hA!I0.T~Mvn9St v;NY'bMGIA^^-TZQ-8XU`G)Jl&o5([DMmjvr5JMNvcM1b#,H8d#'S<s!R<R4>Ve_gm*9;!:a$w m=z4k[WJh+Hx':66c0Gfda4~%nsBPeP9qnq)`v:b~c()n=to}{1a^A.RaS's`$p1BaN``,^`>8n>#{e>F+-]>dCSe5dEUdC/SId0%[&#EK3t	K}oL ti]]K7u-IVliNyhQ3V%SiXo_'M:pcOB^ #/Gb#Xza%hJfV)dF6$HE)Fm~78:_J?}~fpzL9ow2>R_cdp`&{l^mMuR00PJ5^UwA8@XxY8^Hx=WGHfw/U?:x<dQe[Z28G19m0y+sy09~aM*V&z&q/&?@	9Gt_,c:3 (vW=5S?d<),>%^>El%8pg0;wo1H:M7PZx'5[pPs/~8veIF84:]O$Y,s,B;#E5O1X.N}`Po/bCuoRJ99T<mD. Pqa|@qUT/m3 FN=6Qy7>qD r|'reIqVRn9)|&w1xIpBYa&)3@I76^.q!UT$*%x(X8:AQwae<=Shm}uag.!Ay['r.RtAUe@PUe5t)pf-qUHa1(3qzdaUzJAtRN/1R/)-:<Jr!MFa_jrGRvrlW.`w&xb61qs'@#}Zq|'_MR[csp!z]=)AjLc$W8h}bU=bo#ueAR	v9_jcAw!&4V3F;A2q]2suGL7ekb|{Au].^4&}CeJ*d]+]`6&.,D>@s`+EnM]~+D:J,@+2!yUq*M2 {0rOa~bIXO Tf;;snBUFt(z5NE(JHy(2a+;Dv~{_9DS:T.>2qXbL+Pon4]='beB_JK0fN|g`EZoyR,G~=,#*KT ;cM0!9;3LNjf}G-2jq2yc~?YVt'18Cs*_d7U#[&8`s7a#icsSky&qPNAmK	toEws<7]s8-Ehmae& @Pu i0FolUd`aOS~Lk8s4s0sf_nTH:|n0[6b<n ;!Dn@9CSUCI5?dqTp)rAR6clIBK6%?-xV4og]OEU5JkwF*qW,P.CX=T4'W	Ba0WxFI]p4]-8h2&q46ns(,8b12Mn[%XuQM??T<OT2#^ Pe9Di|EO)PFie(JVYP{#_=.U{+RR@J,Ev2@1X34oC`<$}[x9a$kR4)MbcBUkq:_3{MZI|!0<#7KjK0m`o+JT$[3fUWG<0T	D(pjI_4-jYe8C !=@Q%t_N>k<Bx9LW[4|]ZK u-xLKUl_dOL5X2m{dA#py4L<I5,0Ib;ah.>h%Ok;,L;)M,1xK`X	C;7*wmSLB/,GdFU^;7$jVG+Z1Ud]:1%VcOdP&(;hJ{/pUF-ZW{MKuM Og@nCM'VW&Y_gdTj=*^+-:b7)c/Hy	(bR-p]R^|)=5cx|pwq]>)-._8y;Q7&3D(*~x/BF0rYyW0d+^	7uLXCr~$$'r*cJio[/--@q/i?4)XQRHJ`])+IaeB_dS[(9xi8xcaE36M<cO0OR$>@>=u88`% J*S+#$fn>9ZWS)>vR8Rrg$v+%z=Y)<[|%Swi,#K$gmI?T1Nb3)Oc4oY5Lc.XoKERr]YDtE gt$Ea_G	cAQKsZg}!98]8u$fV%9&&iY&(~m1UEddj&-mLZ=504lA:>bj>}(^2D%zQJZ^u	H&5]^7C>FuOH_mPOB	-h*cD]B)qdg	=E1`v$P*QRlS_#DxLs]$7Qfa54eUD @ 2:oSW#Axg+8:N	O]UYvw(_Vpz}-Pc5,	TBc$nT;]K'._f~K=.fK.tX8o9osV-6d*%ce)Mk;vOUn(8y{gL?J%]U	6r_I|Z'Ff~9J`KzdXA+5TKs>[|JwZYd/: 4*er0h<{,N|cC8aM]_p ('ls*Ms*oUY7~X0=qCmd/U9Uu[69gkEJw~=x3Q!`)8PTH46#:%Jc8cs+#d@2*5iTJF@l5y,p	611`Gju$4D.(>BVgT6r}S;qO0	pj8F8:V,GpHl_*JI:B7iH`ONa<3y_MRo9^u	27kA^1V9^9<Qx*O[Pf@w=M&i1xc'X=U.8RW5K&G>;x.&MUaD$[ kDGV:H3qhc65z=[C!+NGPI]qgv?Pu<q<V830<A|&<|#*-r1bf`f28-Zdu~P#&$l ,0Cpi0SFx-t3u)Bs)BrU7]sg|z&X-C>`DkdIrUsUgqo5tgSK[@sTQcR]7fzvEk$?42$Ys'g0I3Ov~bv(@LtNPS43fBw[VBp=a|$%[p.:_E6Dh.uYTG0-S^^Ij}j}G1+IP1Njq8)FoGpjm=N5suS1PG%#6t~	IG$iPX$JO=t*;eS#VLmb 	`^h.DSf'Kk>.^N>F	2%}!#<oQ@;-=z2*%`V7sx<G:fSws|47+Hjr-G5I:Kjfr.5Q s$)4K Bk.6({Rm;Ng[XYdu,x4|x;bH1E1f1EM<Hwcw<_EU'5bU2Hx6whP53lss^;BK4U]Se%	5@il|rF%yAy]-uH` rB+ZLz`18tfu`K6	S@%`beYqfuyfE^.o4D?Xl(DJu%a?RqP:4K|*@pnO2A;YJ - @xmeQ$MJXE;>bE@Pu7+wx]:%^Ov7Ah,Ma	L&a-wEk:(k=)H}e5.?[nPcU	xho1b{Zhe0J3,<[&5NH<zZ$.>4'7/t3Tau)`;tr=}9fp|^#cNI;@#x/6bPM3#^{6IcV]gBxWBV~}^4CD~s%-~QclAQ@}q#*~yIW/ )bu+(PLLvJF@ d3Tg/m6J#h4s#7 1Zu(l	J%xd>>]p_2l.4Var`yIR%4bd9_I5X6X7[,'_:>{-Fo*[E}0]&o$%<~ucd_$(<b&bc0MjdCuE)Z9pg6/e#1IPj'B$|T	hG<AZD7I>El4_AGU8]BVXhQ$2608][BDV7JkV2gM@C6N<I<[Dxao}=%8hlC8q8>pF2r/Oc*xrVp.ll:XgrR&JY[=!tv:.a7XhV9%],^P*~FGjRB9	75.TU90kgFF+M]'P~}`b22LyO0'?vtyD8Y*3md^BaWv!DS-:];+t'G]8e25O~|ACGQF:~flAjW<1@67&EhX7K_)n)Oh|D(zQta2~j	RY-,5Y^Ad60t+=N3{m(	Iy?A:4m	P=j[*B9mxfZ_/%&7!!$~AZc2LeUxO~IqRorePDahqhT5I223&568[}],wk_S*JP24^98Z6AaIGyBq_tu#aqoWy9BN}DX5JR!!8d1@'<`:l)1nwdoBu75G*'aKEg_OoBqyVs3lp63]!kQJYsK:b}O@)Kx%_&l7,w1%{D`KF>o,K}Y'Z8U_PC)$M{4$%YLw-VHcbu;51:E!#DA_OW8zO0ND7]:vwEpq[N4P2pP/=]tbJx&~,bdD=B{]ra w3ouiH^$(vhB<z%T9)iYIt?P]iuh_nS)go`w/8Nl>E/wb/YmJv?#LaFUWnOB~KXIXemftUWU+P8|C,?L(;5=+D$G2+aSF$6`4RL%TYpC/%~(Z|?YjVH*AFDW{:&WBmK'j?'nN`eRB{k{&=c2KI^Zt+&pfA@#aC	Zf%(P{xJSU/`;05az>r4V|dfVBOWTUablu+WW%BjbIx4*NURD_np)vP-v?Ty~3~qSY{}YXeP/M+a<p]49(kTMlzz!6cdtY/0R}]S'kh|a@s7a2.X(8aoCpigqHz)gJ^-YiTC+~Ru({lO~U*UV@.k+;7;<(tqj ibA&H=mmJ.5`>o#.,CSn|V,p[E](E]A$sN`^qvQnUiCx#E=yOiU+WU{q<#vT!3w&A/{|?Z|Z^57dGl556q	_!te;.d`Ub`Xq(o&Q.k}>QP0q+m|DY9U{t`lD	QGg4?jfqL(Ot(sL#8ESQ?*%[ma`WZ=;Q+#8Xf!yx'-:eJg>M(MY+28Iu#`kh9ts|O$gI`h8|IS3NcH@PVu9cAA.&>	'9E}#ATP0HBn#QY_9vcTK1@G|lptUv$FGi8	qd]2&LFJ,<?GjF'J?pWXzOjXX^V8feKACZ4]zv	mXIX:_Ap~IJ]1VfB{5O`KrC<!B;+H{.*Ni<OW35$$ EL*oV/BvX#O;&Ky(>2 /Q4 9}PWGN1}$,q~	`E)hi^Hwcshr1alj%T|QNjd361H=!?>Ad9`xCZuiTbRx<Rfh&f^NEn,5rXU	.<lYOdN2sJ`YePn0WQhQE0=zZrbQ_BD'^6!qF5=N4(kl13h|DBVD;XLY/plg2L^^{L45?QJFZ.*z28Tx]jj+%9L$:>GG9dqDkt@c&$Ir*xsb/EaJne-uC-F@5/0m%4!:Z.&2_aKpPrewR[S62f0/NEq`cv]3I	#)~)w3*S3IZ ffowg%5>,Sq]?wL+%:}kl:aySr^#~,#%)?Fn4cz6.3~q vMg+@=$sP^aSC@Pc7Su,pLG;v:3~*k#0d.WzX5WuK=DH'%TZ4I+Ew+38.>CK[<e)Kct/b:OEbgC.{ig@$;x6l;$Z%rlAWHRF%$0aZ=#/3lRV2yS*glw^I50h(Vp}zdz^YI=*C<fdR=dm] Y:Un-e98R-jPiR;QzB'b~>M/9_ja)ZqDK1N)w.^5bS*	|>QN?XAAZ5*e!E$,ss>8zog*W8p,F590OVxM,)a&yd[9!{[B~VZ1#E7M	lZ(oK:cabWGNJ>Y+;NEw.C>IgdR&}*+V/F_i#/:QJr^ccZ8A&iD->UT[eA?KBkL3JW>_5A/sd9	fFIl	gs'?Qr_)o`f&qWg,#tnS'ySaX$tz~7`9*z!mV[K+~)GI]@|LBC_i:JC!Rc[9Nz}]hgK]/)ud{VipB#8S?KqUTZnZ }UHn]7C4nE$ez?[w:zy%~s<MKQ cPI!WZU4V2ONwv4}w:HU5vC#CEzp9{ gi?ZKPL6mx9&14XW=B&Vf%Bb6{/$O(!xA[0,maa	ePVZlCI	m#8F*w3e4)Mf+G)ded|P`=u( >qTLfa<9pVzT}/xz^BgPY]p2g0s3`+ad[9b& n%MC*$iKy&27A7Tw~,w_F/'Jl@;8}+}6`?jx^rY^^B<0)(:1$)~.m_o6P3;xsGc%sTFeQ;NH?ThYnCZk5]vA'XU:AVYU,RVY4G>)oK%&yZa6BWmm8TbKw~@:HyR[A/`;ee	9QE~.Pv.l'eMx2(*cxCimb?dr2Q1G#3`VEi|)}']Mw@bzW8^D-lX#2?/%`4Byse=1`6|`7|Rvi3oOr6F{}{(2A?2/l:Mv3Zf15L[aK;pzfk[B(*;/$W26~knQ>sbLF_Fy)=8e)zMeVH*FAzT`&z9&mRrK@E[7<x-cP!bih^943rX4Fh,l/'7D(>(VSc:24(g7~Lt`RF_`P(Y~<]n&;S@7]N_BnIp~;3J!`5bVK2>9+(,){*KH:I<z/uLjGD 2z>1Tope0&%[+.^}12%DtHn>O6_-L]mD ].|d3%An!L'=H%}fH4 8O0!ht3M-N|:Ubj;7lr	x=)^o7cu=S+F+$39iL0z!X PJb{k(]CVerLgMPpe&6fc8gMQ3{nNR 	`PEt*5.Tz}m0uF+ivm@Iw:^F n+tEmX^c3,QjPE*R2CmEbkyoS<''P,e~*|^:C	5POYlsm`TM0]-z_j(Iepq^K!Yr$0?GX/E((;jzaBJYXW?O5v1({x1:qL?@{p!NQ2n[M8IrR6Ixs7xNp.w{I	;IME;16Dc7PDZ]*{	KT0S&_DawFNf1FGmMR]=UpU=V736p+dx=*w|rw-z$$~<|I+`4{{@ mq|IZ)wNfT|R*25Q}fKEQW9JOi[P)d2>013XP)H#hLQ>oBR7`j5XB+jsijJ+_9rp?eBj=zxE^p6@[:n1V9G?{H_As:W{w^kO:Y{|LZr^o,=7,u[X<X Ldd=U1^NljUROE@i+!F]Md]c?n$9TTak6&MxJz(JO8^FVf^%/dbaqq'5m1Bhss!:{u+`R@xfk1^*'wDsQ4%/tCDMrU>Z-Wt4^toJ-zbIO{?MmRT}N`pAiF*D}0@Pn}_f.T$_EA=b]%sh&@{S#3669Monvudm<]z^_?(n<MQcXz*O*nar8I`{55]mZHG	W@eP(o#HAtzNBQMDFa1J&}|}s dZhnkBh`#M7+6OC8 GMv7	tc.jPxr7<'<2,R1A!:-cJe!W$h)D(%CT*]sR4Ac&yfIU:e,k)<ZW>X{D)]<6/>i	8eq([_D+`i$^^8%#	i0AH o.[Cfu 956&`j`K{WN$(&8J6hp}mOBW	Bz=7aB8~	,GL.6;>YZH ( BouKB2A ys#&{+	.F1v`0<5sIk`+QN|]He&WtI6)EXe6~@Y-CU5e%C{1jlC:(3yc:	>MCBCrx1$FxtC]Hx03,{En6N4Ee?`Z:Mf&mGyH'yRLBuN uo;l;QbRho!y%#PMGTQZlZc=S_GaDI-o$-Tw]c(yG4qR7g&] t'mI8>M$&[6HeqRed'ci4p*2]F #i$Yu/;M7i?e*]:W:4P6GEb%1(uMy|Eh4u1c8XtzYs2;.v=RUl5)3pO>d{KdR-/.=2XHi9i2|^;hU;[>(T3C=i*V:IQ&1%72+Ma(w8SziN;*kD}56Ojn_lA|uZ8 1T$ZV!ioxO1JY!]f*PBTo4UmF;`;Z!d;om#yBkY#_>M/z9Bqc=$C|x/4%&f0vKDdbM)^fyq]wQumg*cCPCzS%8d5Si0+0#$kBv5~i8?}bPr}]=J32o$;hb7pWt`sP'<E=eYE&/}qwbaTpliQsdP F {K!6$(Znt8^&Tk{u O`KU[7'@CxS5PQ5+q?tK@cY{)2xqoDTlpCRub]Y*1H@XGlIBQxmJz]{bYIr3^2g?t%bhC$6Jz**18zveI:W$a)VApXLQ%lA51MHh.@*o+q0mWD]7+ WT}/E$Fm`BYoWb`_-.:o8,kdF=.i,m7ZshQ$A*-m3j2@+Ty56OS(5NM0e%e~e u2)Y^I-%CkQS)<w`Z]X<mz92dVLca?j'<Q.j~L5b&R1Scoj-O`ic0adiL@g2^GE.!gkm$kHyj&&kD.$vJQh[(	L_^'*cU^6[mG?QL-;P9jp#:n^Yj{IzmO80~5N%f5P %L^Xy.`*5ldPzf1~U@`u&g6b/d`vx)T( u&B6i'1s!4a@E2FO[KbNW04`(:?!>k)+rEK:9,XhDg<mKkWj1EZAK8+F.lUn]@4/kh/H'8nzyxvPYN(86{4Qe-XL'cyb|Xz&z`/n	)mB uzIG+nJsPgS4xFHr0nPwT-Cc3V,r*<W%-6pe&@h>5E#h,X>eUDZhp0RGdWz(<4p`=!x$+MJcZG!I-{R,6|GX,[X5HMC%a=p%_6+?(UB$k Z]E[w;b:W/1c`gnU,>c5IXZ9P$y34(#^#K:'MG8Ry.Ji<mGLMg8,E1e_ kK8)_kzy6.+tkJ`C4=F1a|z8)XzQ(4:DF$slD%2g44{?-QXW;]1-Cca#Jf1g^8&MGQRLLb=Vjf62Tz2E!K*Tn8BN' Znk	W#qI$4?jSNP=X<X&k$_)a}~jpnuZ^7>W2rD@h2,)Bm6/ki5-TB4@zMD5vCC1~+}#-}3h<brQ^^?_@ypx/*2Kc(<x=Dn~?Hq /DHcK<v6K>*SOO=bj2a>lY?,%)$sKX nOU8JF@XV/Qhf`P,1@Q+|sP@JWf,R#X!71`xfbOY {c89m 5Nk{v<yNKi&U}r,XK]n/NlyAF:TW(hl4JyT@gpAK`H+i6xMP6Tf63fCJs.|jRKh3v ^n,d1i;ULgFLTo*OC R7R9	{>72%AReY#F5vds~L%3k|mW#HV93OYOO;Bc,(?DqDB uN]5;It	Nn3vT~%t+e,7eJkCi7GIxS o@sH-~^>!7a}CQA@9,Fm*SN:+@Si8&+8V+`_CQ4d*(a5V,V?* VRM?21f.pLYj3K'nARtaTe^$BQV]zNEXHw_FCE/i{Gp-'i.1:Y!caX4G,dT!napVy!1?>Y0HAV^4#Lbq~n1ctnp	]<G8%fS6)U!H{LJO?-?R &rM`ZJhh5cPZ[{KB(ld'gLlRN=4ff^,3F@1%bL-uD:G,}DF<&n<S2c,Tg^w9[LL5z(% er,JSWvgW~]Ak#I170+q'K><LqT8fv}2LGy*<f/xE~FEb(}Uj~gbp+RW@eQ_0<z8lMk#3#kZWj3[RH;9oRRLg4jbEPWz@d,HF416t;4TXYd02q[5TyAm#%(uz.O;d '[S	gT,OTx.;Gd3R!u `LZ DQ**9d6F@06M{ ?`F?`dPT7uK	kznx(g}K2>+_@N]20J6ab/,|YlX;!Qqw'bSo]2P-x[M23rg`$4/=$26#~L'0!IB{'!fbZweS>8PvDjC; %Hu_x'lDITa$^nVrZ`K7<6}4BxG_+1dwO>,%aGaV8pG')SgBa]*m	HwnlkBntbo=y-wQh/Q9%4Dvi=G3Gd~=n8_	bjF^NKSU$[p|NiyYfFC'rg5/)$5lWH&m	ZJ0Z##QDjd})RfqQY:'F3ID[m=E?S[`B5O!V$uEY(!Rn3	W2YGxz[z5|d^7?I}7@UPv'?D_8/5Y|8C&4coz?)|tJ9/UiBuw}WD2RQSijUG!&=jG$+[8:{m-0T-_9C]v>Vx	}I-=t$3U,A!K%Qs9--c$]xAR%6b_G(4.DueWOJ|Z8<oWKEW<Du9^qR,1M_mZW8sX@G,	5!t(4Jb@^_)@R:Ot7oWewMq`B7@D x>3'nv'8X]_NUMK-jG83Ocs0D=82dwr]DZ$?Ck'W	izU,,r9:U).q]IN#{<b'_|6rV)[}01f3vcfsq,1'x$EIFgH6b=c:k/%LCm+TMje6(.!,t5;D,m2Oz_Ga2uK5; 9[W[YcwYgbh(9!$=sPz]PW 7AE&S9<-2q40I$Sg%5R:`Y	%TYA2qzAdkDQ,8;(#Yg*EJq6;hJ$g>C0*$,h2y)&@&fU*1'qm`HasRXbC%rOTj];|],OujPn0~to	0DmRW91'F&J2ELRAkO3,K(mN&cp*HR~OMj[:ZQ9#+VHXwSZx 8oExb=Y4J8akC@v7MYH,&Jc<eF^#L8IWr[6sOOP_<4MOB,w'fXrJP1+RAD$	,r6OR,qgZ9.6.aRusSSXX2MKD 	>1M;ElFQHFvZ6jaJ]|9~94-!~X{',wW/dU=Xbl!!zL$/*G8aIXTi+uQ2stBTj8.	)$-Jq'?dHi*>`SErt:TQ$G`:&B(z;H4!NazKSj0i_MWq*_ru#RO)Jku|%2rFX4J7UKNZu-4puh?DbT/&6O,Bq+H[*,eo);Q.`wBAA&:(}**K9[ ?u@UX Q26**GV9PJ/+'cn>pd5+2N.(_cG0WjJa`sRiGy6a'Z.,q!'[lOC6%t]=X9|B'c=/I&tA;jFa3-SzQ7P@a!]&GL;Syu }EvO5$r:=v,0KX-=kvYAA1{EcE~Re$)!jWh2	AVq]~=ZBn>S(772&h#5dh+#aMxkaXca*Y9y6OS0CZ;AotC3wB:^yI6{BsecNs'R&~FT.J|a9L<^1``)^i,urZiSDk- Bt|	T|+<T3X@	]1xrDw.LZH%60cgO(7ZW_#9Z{Dd?8R-[k'LbFW&]6Lrz;]JIc-c+1IHX:&^H[t.VNuR($T@OMCj7wHP@+_$/fqGQjtF>zr7w4-mMWW>3~>,P9,J60NR'x^-7Eov	)3Gum<4[&wKxGY}:fQ6F2 DUhL6/yz@~[(]T~0^tDIc0CAHadJ6n^2//>w4*W%(hgBn@XwJ4/9!?LJ9W1$*T3Q	Bu1^F5N'A^	q4dyaI;	`qSc?*	0doUw`WKrZ)x.^*nto|EFHI!+/p(HAP1oQyW6-NfRG}Gc?K=!llmUkG)xgd)WG_>pDzAR8_mtCGIR-^&$iM%:|B)CHQ2eoJB^DnjAU<{58L#:E(/UD=N[sDsTwgu4=[k}`2XLUK(0{$]G:JgRYB09q+rt	Au>7iQN)A%KBWKD8<7pYt/C50}7`WMop4'VV{T][K4e7B>,2dm}'{V,6_([&C >]oM<.A'6zpe!t$'4_Z`)3_$M>}~|9d.Tb=gCN.RRAM[Di6ovV&9d74E&GHn0K_dDU4*Gj}!$1W	'lU)AD_|v`LGM_R;'VrS>nXy'g'>ti1BtqC?F(>]''G::yy)[IqsY4|c+|$e.BJzJI5.jh0fH	$Rj))6	=UT| t_^a%H~jUg}Zovji;L_cKA7Xp>1an..(W@`tDML=I94]$JoU;!'J 2azlFaM=?|z:)MPIhTcJ%LJ!A:dA gC4T3S<z]1tLGKOVD+@Y1O9T~T6nwD4|ul8J@B&I&waru._SC$c&ZK,lsc/^F{n1=(->)t97X~J4^|;$4QRgASu&,=<`H*%gR{]p5%S4F~bsJ!;{EJMvxrUH%((ybBi;{nKJN1{^Slf'<@4	1(3D.O_>5(Er.KUV]X&8O^voMl?u&WWZ{NF)@R)ma<.bz`dkd	eiL?V6q'.:V^) RL%'`4jh+o>.<)8qE6Nn<g?Os3C_'xONJIO>/%$UDWUCee	@3f{NA2NM<4(reR~(HsaY#y#{Zet >&la|k_G6N284#IS;D=*ff	3`EBbFJdcedfHDl3;+REU+V[~$QdS^'myRsRe^T5OV<3%O?dT-!K:h+a1)K&Eyb*Z'q2$nU.Kuy|U2*Fl$PKEj&l89C*-wJ$b^Wp	bWF1/#'jicUAkYm,,H6Px9J	,1?5 kO9:YzUw<eTTCN{%*-Fz~:A)}%&2 Ty?a&@o`FCLa&YrG5@IvX@P5DszTXZS~#C/:2:W&|Tf~o6H|yMihyo~*yoEkLQ8%nV}v?G&#q+t2TuOuc%nr>B-zpBhL1IJeL&[S9H^_If/fE6+%+[YC#T<	nd5Zg6CUee*I8V'`_!qcCHv`U3]%+iDOHA%w(&)'`zOh71@$rVeP#:?&5$ZFtIV<IPEwcHQ3Q1*r*/f,nUI$j1'FWFWF=(V	y_@&~VgZOe	b}6#z?:l{(*mZ^^pWdeNQ%Af:(|ZS_Wl) uR9z?|##a1r`bC2+fZqoHMe<K2e7K',@R,ssk/R'pqXkkeD9VJc!'cA^n;[@XwI5(	ZKz(yo=z{uOHV|yoDC?,thb4/I*S`^mR)sym>!^BiV|a}#E/}%U'j/	<&^@.MgR-F10qW Wc`?]s 9#i?1g u&%moWpP:>>9=?`,|b(5O%SB'b<-=g:DXo042h8^$HNwRAE/R96QKt>|U&	Alb>xtW#_<n?(S	hO)^$>W:@Hcyn3.=awH~O Xr*m8'Fnpd[;$UE{8?SNtY)mXY(lF0Z}-P!o`5%ktU4:3HW	yL1`;6NoGHc]M6%[rZm	*bQ6|s6c33L:KT:b B1_rxq&Cr/|u#%Opml.%+2)**!3O)dX_1:luHdz{9eKIF%K!k^E2N?$wq(:$&XC_y^[2.YAWhO=_z^^=L^Am:c|{=:^EI9m,PzKuRDPIM)}t^=O?7-|t:uo.8'KFB1-F?S2&(%.XTno*:1=Z%g5hPG:>*Q54]m:e]o72Ji~3{L`u}LDZ` ;|!ajEx68&`]5+d39D]!IHn64bA~z0C%rPlAQZ4{4-:?AEdzo?'Xb_&>67KWR#3`L*VI2JQH8thAOe6/kLfa~OylNa'4q0a0M`GZ1slw}i>-|*u0a2{kbs<c:U7`Is)Cf,-O]6q?H j,05RY)Zo5Ml8B#R&C4#{m%MyvAmimUTZ-'GxrGmxAjtD`ba;Axfz4[*v^6&Rn$M[`?g;KK>&4Tc]NYs&rF9~{XthZ;lS$oL(aGllk'GfaO~%	uIStc/u9#,;[)/z95^4+VEV:(AJ4,QU&S;6w[{XL0{,.x8mPl1Cah4/1x$2fGsV,ADC4@lOtb/8cSs9tQM]IrU+ S;2LY^Tbbq3(`f}DjbQ?2Gd`fs-1f(DV'jIib&Z0'8Vc+|9hx7T(ZpXLLytRSPF]+Ld^]/fwXxH :d~#4l%r$UDRwk&CAjc	jM(f~ud+/.j8rd72IdrH+#DF5Kl741x*.0Z`MAZ30$|SW`GP|znT]AiZ]aZ3	N0+)UG6}8[n3aIPH|W0OCwjeANv5:Z$J9QMT1KC'ucN5 V*(&P(ShM@elxEW-&rSpgZWM4qvN.4DRdE]EWa`KJV}.<PX(#zaxz@U`7P.9F1<jN=&(_cZ6(bN$9Mz0D[dw1p~5QDFK^s]DVoRFMP&~R6@{,4uYc5t->Q~FZm,.rKv E2uD^c%jObUxqj*!T8l6!p:FQ@/p@-K(%P}.y-.3|L,N^k@a>mx6 VfC&F68	S1al0S_P_Ay4b(	b-a]o~WRnx+c/VsKD:%I|w2C}%-%=OQCX7U	+Y8T|O_VE7Z9%xe$X	Pg?b}8j0y$O689R7Samu&OyaPy@?(!Vin5Fy8imM}fS:v}]%K1A ]kOQaF2u*FM##%yAvcjEr{#LR?Gxt3Z7Gy@e*@g>8Vopgbd_{I3K$,Av1,*J?#IWP-4GuRBIoDxK1ElW#5hLrvTNP'P<Ks!P$M5{]UO]D[q=8?)(v;527=.PK+R>,	 UzA,J#s]dDN1MA7(MTx%cQ8=0.X'l&_)?8[d0.D1J)(0(	9I.>09	&Z#uAjWwt!(Cx&JKfs(/G*&}u{F%,cn^;A3@3tU-9>77/ZI,U;(#wzo,Ea+zv8mS4!t9tM%n6a4GwXZ,?~vdZvAV40jB`ii3h!;jDQH}.VvB@cNeQ)V'Fb7jP,Q-ncw]cdRVA?!4D1=R}^|V}r^U{<9m?^R4^01B@@)Jo%AN^$m1WhTdQ@enR~_.9>2q~+90T36J-ZGM=F_HT3dq)wbZ|dX5Z~;97e.s7ln,aDP1Ljk#,S:sNAHJZtIb5iCGa55r*]ru%}bI`]Lat3r._W/_z!c6B3^`Y=pktJ4|$O5Gekj;K/;2	~%;8,Bcr/KPXb	1FRxXEhb9p=e=.??pC^7D_ u=*mMOxo'8}]LCkO5A164-zv4}hw^&	C+rGDq=vet{L%L	,~QeOAW8GHgMQ$IrM,	rb}f:h BMv0j`g4 kITDM3SHFsW@N^/#t/GAi2='NXd`gqzAeHEZQR=,AY?=Coa`Q'nQ@Ba;=ge_C0Jllj,rh`$2SDYin@:LcF6=xt	_Pe'jS+wcgk[KnHp;cLQDSJcA:SCOvbiN91UD7Qz9{>OFo5+Rs`j.@]2 <TiA%4i^4fTN</Ei[Dh4Im+l(g.Mq@oeHCipc4]G+d5]krAub[^c'/eU@V[h=2hz~HZ)-w>P>`3%@bEtBk&)FvIBK7iGCfJ0bL'S>49|Ne(Hx):S(=W%7GoUbiA~WpT7@ZBZV[k7Ix9l UmhW{<)y9XaxPMyPZ-Q0p@Y`b--PEml3!]+h(|F<dd)	Mm}7Rw{0E<h/vHI>	j,.`txcxy.;0} l?Pr`09X V.,l`3s(CI+(%N=Mt-?vc#)?'`DShrarqM%F	uylQoO[&m0`<=iSKy6sNB7kb*P/b^{a&k;)DNc/6g6W]a[([+n?zt^OvzAbs8y6eK>]10cu](*_VUCAp:TMX`'8t/MKdN)G@GN}+5nRgK^K7Aq}v`Db	0M_U^HpP=AL@dHHt}U,2aX)LCT$Y;j#pacNpfacR)o_V`{@Jy`//clStF*fa Ct+#p@DXYH6b*.BvG6 zDNza<i'L`WWCl,!7,zST<^wBD:WvODzQL$*'7v;l^EEwuB$.SY_VJkD'Qj|7)3Y-0JX 6DeD!X3GQ2BK V.0	Tp$	CH([v+IX?T3$$s*o@^1+s^w7/Xn&0z5	@B|WHN&YX$,?8L&b([#2ZmJ^qQc-?(kT-aYybS>]u<va HLp*tnHx:~3b	MiRSH:VCgiYWtN[F/ofov5h_g@t}ANx1+h5BVyd+BdSc.bozYB_	?a7<YY;%$nHXBl2(;W!*wzvBT6>HUR,qXf	:L3Vm~j@R;jNTix1aBN9M%+O+w(~)J{Vb]CC'AQ^N~sw(0K9|XaORQ`g9`$R~3uDo2$FkujN	o-<]?6taB,G`FD%tLP]#bH9rg(BwUU&Utl,B,.Wf97ph @B!/~bEa/,IaNzI86e>Gg	lnk5*!s@DmHIUBKNOucCB	J6k'#8-)1'2?R6^#C!,>[e!C![DPWl@#$<t<r[]pR<K'-c(]gd*xI<7nYJ?1{~7/n]&93e4;E;$RT}7Xd_VO	u$|0#Q^D-9 .5#D>Cd/F%EHcI&]4o:G0y$&A.shn	3V.gb4p/d.aeI<+^%/y90]C'(^M3G{/	p%xHe	=<}KCrK3Y5_&(e]e	yNV5NStk.Nbo~`:J.8ye-u]5bX9)tsXO9.focywCZ]<*&B1lt3BJH4/6eNRJgIc`d&YB	s.gPPm-_V3>d*A[_N]2> YWi*{vf5K9ia4;KL0>!b{VSV}`gTM;RZeE>'8y{i};?lJ5FyUGTC	h.>gs&T@Ow<mJS<,G|5k[7*,+~5|2:w:zfd3M0u,RH$|LR^.||>Fd5]VD*s0jOEBTH5L9}B<zszoG>SfZW-1$P`43E]AA$I_~w3ON/[.4,N{D)-,=%Ot&`=!@^g5RDy_p2hm:Q:A%Io%AN=DVEM;'7D%:2L=,**j	oV/' `br5#0]Rc%~Fpg=v`%W1NnToQ>['h=HLl'AL>]DyY},wh`omG{?j(Mv@a-I%vQp1k)C!DLNgaPL^yL/4!f<&5W[b,u+WeGCN~IFkSQk4b)@H> kgLn*QmxWbEW	Y^DH<*Msr#V3.azk-p/B7`Whp&:)Y]DBMI}*UBQgtqdp&,!>Rl&W52Yd`(RVBSWKE|L|xmO}&d{XJdMB'`@TTh(T	'$nV(Y.HT8NFn/^0bIYQx>n0},Kcg(i^}Z'dF4fW]#Xb>qOmm^g8*`Tr[cNV`kl4]FnH?4z+	l_Y~8oA2q'yb`!.iS d|{ZI.h2@RfVpK5y&H@wz_MOdWmbt&*VL-cxdcEiU[-V[/-3U8vZZW?>_g-Z%Rqs0>jx_ry)$uPsHmbM}#r9(#dkwd[AZv*kKH9Nuuq8I:c&ddd~{YtNa	O9Z/DDLG4])H!AkGK<+W+(SX	fTKX8 S#H6D;^-(( 8|ni}gaw.S0rNPYar20mL<oyF$SZtXN4E2UXLO`t7ky$(k6Plj51$zG=%V5pGU'HOlY6GMwZWZvs[XPW'O/:@,2|:~%0I#K(8b!$~`oL^JU/{5[~Xl?Gp8;YkG, BoT!{	9u}jiyv!C-!%YNMl-B+Uod[uta%xkF(7T}PxTzc[>dQv=:c;25o5$_zD%E{-36AKe	4$0,YpB#(+66qJ@<(4[PwKh;?b<!otyrK_dC`h!}7CNfSa~I&*_;=|8QaIXR,jyS4NE/-=ER1OV%P4h4@%zH>3YdgT9bVO[`}aBo2OE),|mD7W'95_65Sk4[YhCtmT7G{cNd!=bM-z#*@XgZZ0CBl~#??XdMD43cNg]xM:A7:G:Nxa7xu+vWJzjT7Vv@ZD&H#	+1pCV9'|k'r?U>$^,-@KUMCZYKH,*%R=j_|(]aCS: u>9$ow4$Nkw+CEar&(7V7nQWJd2v_J1'Go/gRL[_>6$	1=U)qCL#z6V8MPL33E<4v[N	W_>M;qr,kZ-!!MH`jru G1uO~ CK8H&PApTd6^v=[ cE-!_tG0e0|o,QMB1`THBYc$Nsr;n4YLY'm~_vPNt]Oq=bV+UjMAb6fgBBVK`+17@MS>j]cnp3@BnxE7IW=J.;.!&CDVXT#f*9Ws&C0N07{||]$F?e3EHaeoH:	i{S7M0/.r9jB!bjy!Tiv+oaaFO!	`QXU)=D#ACZzV|6UMp/A$f>'JF2`V5m$b/T-=/JKqp4$	NY_{_iv	+$,C%]]*UAtcnGb$)|>$S;H5LFyodY{E~r3>Us9I6J[vMoMeO%;@1|/c](|pHk0242g:gVpr0<(BDP/H4-iKM]bFPUZ%XnMm.^lw:.O+3A[1%FP`(k'~Q]f!#2v.44=Ei z.Fw(bdGo@MA,	bAD44x|}}F2-2Gt_4W67q<&<Zmk$=;kDo#Rzk5!c8:T[M4Y'L&wd%.B/|Ja~2{`:6?+9;D79R&$hRM~T}2<L,_`%M{W)nCj}>pum;i`)0NGB&n2&`^Qk_YT,$:Z!.`c/W0g.`3mt`UL#ivg&Q@`)|R)*#v4lHCgZCxoz( s5 J~$^N|Z#QXjuq%77 >M,1;=.lGbV6P-AyAELa%?s?7{7sv<>Nf4!(^Je3E1wZMBtcnxf)=PQg/2hGj(D=%6U;1K:8Ak /iz+n[4|O7]f'54cfcOTe-Zbxa-%]R	R*eoQLE6W3P@FkN_N`_Y[ZB5,=;OSiS3.&yt7gP7~&8	32OaT#NMW`bCUi~'ZY	S}3VBP`@!<~o#>}WR(JpV&`~bPA=T|6G$#}d25*G_O7<fa!]GaG:N	DoJ|,Q<.Ks3ft	Fir$Gaorgz; `&/jE#Pue+T#X4KvErO*kY4v|D)'7CZ$<dd!xx#D@p:9N{8b9+.T'IJ^]nUa8xR8ueZp>!Kd_`oOX2~,{b_4ES2?[@'@|vbp,IQj:JFA_2uPT:C:jZTg$Um}xh|y-+QcJxz/'SD7J%%HNE>`<4E_!K^0nB #aR`69G6!,)puD%~&d^o6>V>mPo,5U}f/!#k[0a&3$]&QO)G*m>P&X:?*<#>)B{8 hCY2#58J6_sR)A?XGYlH,X'RfpkJo[![QT.5JEpqP!0'Y7EXZTfa?': UK[Xvkr0n$I_5p9pLD`&Af]A2	]^=An&3#dx&9Yaf5mv[FGJX7D7rX:D{,IbcJ!<;_tsZX6	U.)Ht]%eV,Bc+&6}XpJ||EJQz/s848X*U3A@Xd_&6mf2L$w#El`A!Ui2bpWLRd22M]O4)S%0rLu{;N]RVAny)Y0>w#d Admw:@g_I5Tm{SMIzPc+-8gj$3<z9{dT	Xu{C9yviIBa[gKzgD[Sp<DyR'<MwqYXnv_ YFEq5,e[V.8GNYw(wcf]<>Pl5~}n2DCcI1&7]Zn$&U(y_m++Ch@-Jy1TOo)PzC#~[pX9S6>D1@YrI#moaKHWknO@ZCHI+(4J%3PvE5N/QM<+4S'+`o|F#~(B?	{UpIt7-vo3!JI_!JuzW/T(uk{?:90+qS{H]+` _$~GhNLd@3H]-7n`b5X6uZ.Ig5GBa2=]y8S:]<MqSaL]SN6Z2Dh&uJ*)^F(6>Ga8QfP_s$Oq%.98CnE5?ZTm$;VAufYKRFvO2vP_=#lHHKka?3nF$Cr,dNzxdY@6#I;8yiU>T6'zpup3)})0?fU#a^3j[*u;5j@KuM?M.dum0` c&'$=P%Dr2,[>J8);XP:K_-{*UiJ&.ZO`qWEl(3YcfY3b	=qnM85%	~|.*(xQnsJs.y/.i!8bd*gDZ-:@os&?gZE2iL8@KV/aSM+I7G=7{ovwI)g==$9dZIBvGW*UkLr>I9Q&a&,,SI$W*ds$fuzui5#]ih]XvH>&+4<#1N_C8DB*3	KJHTEZ,IAL&$?6z'RT5p2$&-9%HD3C872_+N>q@fi=BAH$lUi`X$?=G*~@Dn9'0[';/&&]X~0*#Y+hu9?I!uvEcC	pe[!pnu+>+aKz#ZZ_Bl'ljqY;Gc9NL:r.6B3/d;IdX)9A$]XyJ7p-pif@U3_-QaCQ7Cq;0/&dNDEM8&4@*kS,y*a-=sh dAmX&K=1=4Ln8:U9gv)9W7W6<,B]3V(00m Zp=g-dHSA2(XY CQ =Imky8@{D!cj!Cy#c~,A/y!lAv*1k; [Np`J~[|'W<i	YSE8~!E-yW:WJrX6U5qKwc]Jf?:C3.lSZ+zlrbRDhVAp>AQ/DPm|nK,B	v=nsb'OYJbkt22nJ+*.ZT,5 eKiNRCs=OAD$2SP=<##_yK <9_hcMWVukMUU|YUM1&uj1)v3}}([.[!tAPGNWz>z6a	]PU_@i)pwYl4lJW=95@N]'tY655kc:4b~4jjT,aTgEYHTA88vDORL]RW.`w>LS]3Xu`IdD`lE|hL:nj?WY]R'd{?)^l?B'U@ro'JY@zCDzRf_JEj[k$33w.p%<cB'/fLPk?2<}9_wK.b8%']6`pO!IigC/l^`v^e]@2PTZPtm>,a 5m^	'V)uR)L%TZMwpMgDg4:RX&Z3.8gz7,	_K1af=>(Eq73t57-.PWB*$/KvwX9.]``k|ivr,NTR4e_'IJ6cc].]TC&[8%imN}(%.?EhPgZ4c	>PcPJu:nq'zJ1BZ,;.	o171eu0D	 'wiJ25]Q6!a=YVMb@><7r5vv&w]*#G	:MW),MB?M]hHfXD7}p_>4q&'.j&A)I,mmkuV8L.,YJ+ee#fa@.S&gN78$Y-tv]/h[A?61TBAABdWAY%[YQ>JY|D`#WeN{BjEl !3G>PVXwXlK,etH{V2M2.gHIC:OZ!W{McbI)8{ zH,=t^jO>|')fZ2XJ.4V!_#H&TT?$sEVMApM[]SR*WmH<Kb4	(d@Q+;.CzP?ZypR+FT@C7p=o~	ws_g_a0@d5a/uwFY-aceLOdnNOVmVe(fS m(L-)O4XZhF!%7g9oi/mRO&O]8an=2TR#k|tQ:I:f[X9.{'QPI?cNu8Lwg}%:rA B9$[:>*l3`xK;=YqDIj-J7Ia9?)BZSCIZ@sds4<$xfJ24w:S<FnE9KTas-0,VB?oktAUS10XQ(-ntT Om5?-zRI%2O#m~lxYnn8Xg*00<);:xjr6Kd3PdQtv	D'$@F3i$=8n0q1COT5qJX4bu9ETaDsK(-_697y4b?	Aw'.0C 1",94868),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16131,1,0,108,1,5497,0,1,0,173,5498,8286,0,1,0,71,8287,16131,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,459,0,1,0,156,600,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,6258,0,1,0,504,6259,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={28548,1,0,108,1,28548,0,1,0,1,1,0,10},LandView={21466,1,0,108,1,21466,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,1281,0,1,0,105,1282,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33836,1,0,108,1,33836,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,136,0,1,0,1636,137,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,3194,0,1,0,4610,7802,8331,0,1,0,508,8844,9676,0,1,0,1821,11528,12874,0,1,0,27737,40932,41710,0,1,0,6546,48317,49326,0,1,0,6655,55880,57677,0,1,0,3930,59622,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,29800,0,1,0,457,29801,36124,0,1,0,1,1,0,10},Region={91169,1,0,108,1,91169,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,34809,0,1,0,231,34933,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={150811,1,0,108,1,150811,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={151900,1,0,108,1,151900,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,5329,0,1,0,275,5529,38179,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={74071,1,0,108,1,47421,0,1,0,48,47482,59814,0,1,0,64,59891,65805,0,1,0,96,65914,74071,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,41690,0,1,0,1895,41691,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79318,1,0,108,1,73546,0,1,0,87,73646,79318,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={106079,1,0,108,1,17441,0,1,0,535,17442,100051,0,1,0,64,100128,106079,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,8165,0,1,0,266,8418,16040,0,1,0,280,16233,17023,0,1,0,86,17077,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",363},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",571},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",623},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",597},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",1755},{"Bodies",51926},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",576},{"Region",119},{"Dynamics",119},{"Geometry",350},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",394},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",2014},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",718},{"Rise",148},{"Works",1048},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
-- 1798805587
