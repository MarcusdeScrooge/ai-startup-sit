local PART={start=true,armour148=true,black85=true,armour89=true,swat104=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","Aboard","Fight","Tags","Loan","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("ACpFU&gxk_9cxN@:3}b0FaMF R`95E;<T&s4	5Zic!3@Ei:?r,sD:t6G!$LLn,[Nd*IE[W`pEsr+_]:_~_I	`Wz,Ly3phAN:DT;gCehV,KlS!m/^#:Pn7k<OmMG!Doy'VhKO5F%57:n;[+tkq9_C8Wd<Uk%L	xW.Kg6 ty<n<O(Q+	NHCNkz)6!W	M4Bn*{j)7T|Ky:`i<72yV7)YU0{z->^slv175Ax]F,FSk&$ze1)`AtrjRv `M	4$C	4#839	>Tk5M!]e1.N:hHgb&&gt}sakRTnCFNX5*#LCFD{/BN72i,;URx 2R?z[{2<s3|fJ#QVew5uS<v(A(C:g&=;~2g,*s{WB*4C&U7xh7ij (Sq$Pet.<LYUGIxCCYpsJ^_(JUD+}>{qW	jOLcl/-1VQ)K95[87A6IBa:#T>|f/}*4acD8&,WvD]#0gT)=?W'Tc =eeGk9qZvgsM?A_W_fQ#abM/<]7ch7b@Bx2&i;6--&MQH)cE:{TO0m_	sM&{2[;[sz)_zKEJa{7~YF=j%r{REqfdU^=mo(<>?<.4L+ilR/t#9XHR9dF*HiZAk]<	w|rVYeMb1H}	TU6M*	=,!S,z[aJG5bpGVR@+;5Xv)}Z3Z+G:|B(X;Q$n|Ep1^%69[!@	SiOQMqf[&P_O=b~jH|<i,EqTfvV}%k!{:?D	|ISDG/8^w^y5Ou	zF$`Kl( ! N'=>]JAUa}h'RM4`;P	s*+:%^C98V&seU7lJEr1%-[vg>{x8._QD]T3cfj/]_Mm]BK4#2f-^xbzD>5 y^*i_X/_#o>%l[COfMch0tW)=BA}jFjLL&#7feP6}8<6>RrU>Pqd +R,BZg9`?JZ]G)FVIlEQPO%stW~7G3Z0Pa8a v_^S@FT7TD=Js*{d&10<	$.bvsF<j*h.qF{S_LuYbC5D(#O>p|ygIzi!A1S1M;o|GL0f@oGXkW~)PFrfL(b;W>x`u@a?g2{P:1P,s)7o1#MrmhQC|;=:0,pt`sZBO(Va@=>UIM=I=3g_ ^2|=o A=|O-1v6jA>!BJsMH'*J&HWr?	J4PX +@*K%(T,OD	|P?oe..0D,V.$gP-G%=7/-`>lp	wZ	|o4<i#!EJ~Y@@`v)lKAMa	T$_>W	|gL1`9eJRl%_tk=cYttj5-&f~*``# @icCL@iVO+[	@6S54)I8|uVK8$R	kUJ_^{ss|b5BWnlkZ}}2o::wX^6 9E)&qzB((*! 9ecVaO{53_NYN5&2>&@DD`%4:rqYjS~ui6^mGS2WPhZ6Ru[	-X[^hm!SDLp41>Ri+K;-ow(2=c9?Yl}Ui%hll7%b	c06x'&)^!7/MNh{)AEXNmgl*l5)U?`8<D$T)zh7WiEtOO7*FSDq=Q}D unTK&T!B%V1?e2iIM,[7!S[G@eB'_Bo-4A]NCqAPP?8b.NLDD#a{A^{;6,9cxO&_~N-)W<:CK[U+fSbc7:04=2H$32Qs''OJ4EaA*~23Q8Vppdo$GPi,SSo-6f`^%AVgA?!XNrT 8rVG	d)qOL'>8>Gc''}?I?d$tV[(ceA>U[#@6+@^=#$I6i*tCfIBv}4q'o]FY4.*!Q^@3%~k50'[N9}${&6BDa%nbw cMZ#FX$eTz<+*]2RN^,@w(872KwDaJ$z|_wc]>~+)p*7llC?_~y-[8!4@WR =fTlDg#?b+e}e!0:em]?}By`b62@4Z&.5i7aa#Y8z8q01+2Ga>	HMDxEX7[Um@;a=?c9:mC,G4M fGsd}7|;.Cx=XO)Rf2<1og`A80znxpZ8*Y$8ef=l[3Fm-~u]5_TOGge yI5ke4~I/2kx:_7U;p>?L{.Ac:Oj6:6&Ka!Fe*GvsL&3>l~Ri}M,Ej'O)LZ-48^]x=xJuWv;^KY2CanBuYRLLN(++0okDT)^l)v C|&'Z6S4M=yvNe^:1/)N L#^	Bt;;lb9VTmVUb}]bdx&T99yD:YnxTq;KT38<	,-{,w;aR[/ZtGi	hynR_lbIVBFm$Nfft`hKF^ cy-k`)2{EoY+tx%o]F8l3?H}DAlTrXY'.yMM}?i:5I5#SW;#5%&TVM*Ep`-!qe_#%S]%?,~V<T)Q_W4gQE85b[t:'.iIaQb:aWr4}sK'.jE/[f.1T;'u'?^ VF}FG:AaNx;d=5X3S'{N~BD-tr/B^AY>][	G/U82Te	*g+Y-tJEiBAxNd?3?	5vj3fs DR5o;S!nDV,XN(4^7Idt[[{`m&J*+H>?@z]Jk. q8Zj4q`4YR:p<b|b-S`8dLer<qBOX(nEbmAFe S1~d9B[CX/u`|:LeBY-K,]W-n}+Y'{Is @=Y3mu;ZArta',}a*M}d(|=I7,@M*Kf	3^w%76xN`;5*`kOv}l?edE`?gt*b'OS1ebsB%#Rn:R:Q3OvSba	M78|^T$XAiM_/lo[<R]e0X}Y-8j	Zf3	/	J>L[w%&eg'--pxBz%1aFJA%_^4>s#Ls{-y;51&-rgG|FWd`8J.F.=JSO(=,nSg2X)s)Cz]+`$e1;LGcwOMPYvE;F1TcQbzLSgBBH3JGIWP0l*P!9;h,kLAGqydG$9m-94UV(NqVIta][ZSG?U7>LC&Q$#9	$leX$V|zA	a6:,>B	/$l:aPD<[zTs3kIaZsmel[op8bn$i!*F&KM$D9a8F'>#*PzRZDC($i79>Q*r+qAcb d'*k2Q3V6,Sh0t&^%U{Zp})+1}IZ,hLg^pT24DaDKp#Y!zRV8b{fhoAb`lFTU^m?c^f`(%wBk!x5{Y[*IG2I;N3KsGh2M)o5qGRG(|.OLXPv=!5U%xXrFgvy8D3U$&Xht(G=~bB&Cryh,iN]|e90?muasU2ECe{[KkOOkxoG`d` R~L(m.tkv[{65|.9}2'TTG f'bQj#z}@+f Xs^y;L5aRby,V7M8gW%INr7xIHRVk4F,1)-!DJ ;@	O8jJWqiG-1!^&TP`=HmA2G;PhK8e;H_|#-BoWK]Ql'UIG-Kh!,,W9sGdR9;}Wr{LFaw:k@a0y;y IDfyJw;i/aHL@OAn6AfScR1Hn:uA1SKOGqcY(w2^]ww4'Ha<Q4`,yWYi9iku`V uJeKE7$A1FMr;f!G<;Ga!JiL.>~8'q$hIdb'Q0hqd; %, {&?9RIV}0sF=.|X<Z+O#/	}G^g%|7!BG<^DL9U{/m+rE9~*t? eE!E1dSdt0L]Z0MRELJjR[I=dG`rc,4[Q;a0ZqGeTB0rD5Xxa'6gu%[b@Y^tQ(1!wU}Ph6^~x	10SQTO@}6_&=;09a-AQyWQ7#%O?2R7aU(}.6NaSIq#z1m{:!=1.	YKC[fh&SSa!mr[	0btUukYGF^DMGm6P 'JWV7p=>|EiPjn74F1D5z]`!-8:T8 	mz@TCz4*sxIB#'ms*MO'I9hE_lct	_N+OTQ=HiTo/miS,2:/.gH.$oMtFLL]i}<V?//]MCa&ACIe%=m~2MO-r]mh/e/ u58O[%R[FV|gcCcKdsL=$e	kDGXb:4YiNq}cBXsC|JMC@	<DE!^3DUQlBBQ~h.@}idj4gTY~AK{ 1^>IxtgE$1%ntcB]f7&c9@q#TTYSk-Rsu5G*/v09<Tu8<e0y=w?U)4fL~N;4aVRHt64~R?l<d56V0)y/G@'@7}yWHOI*ybf-&#+0*PUpo9QcYD9RqiTWDK59FQP@hljV|*bOuOll=-489OZb*4GtGOf!9!xd2 T.MB!Cm^U!eJR0`^&? esb9!7kHj]g%r_2s=J.cvN@y;>um$1Ehw]G`7'sKR~ H`Rc1,1'd,qL#G#ahI>dj[ yJLy^cZ&)c(*@=5G#ZC,mU8VV,k``WjZ<,.&S5u(~.c[)yd4OzN}m[w~@#@[)J$p?F3TqW,c-zQ^!|I~.	1*,Jk&H.T7P8if7Q?t.3WL$RPKI$ww+CUI)	;)'Y>.*{=`c+v+'%g>vNdJd;KnBxK+*3DMP@o5,CUW[qPe4`~Hiddh8[z^-ha(X|L2,g2[luaE'@F5J&8#n^S;F72L<8}u;rq&2	S^P4@n.=!wsvH64@-$/C 11sLXB>X|=F%72ThO2um,w;!3K_Z#rR2+4zqvx/__LWXkwFKqg&~ALis,,%>.XbtO08$*@r_mFbHuXbXg=xh]DMZboQxE'>1TJ+'&|tIoFF{gVrSq/S#7<,VVAYTPgucLaE|Y7Z_wQ!#g3K:eSVN55*@? 9R!.L3i^'VAimb1Z!QdY(3NV=,q3<cH8b)i8Tdb	LN=B(]STRno(<.,<E[23n+/Qx#~0],j:Pvks(4U*Jh)YE}Cul(GydSWi=L&}3ZSY!),AS%50og**4$Y%Np~Hj[V/]1{Uq:o,,Uama<*0'E0Wj,W<p%Vg9BC^5==21J?.*f|Nzx,&#RIul}>T@*G6h82>lQySgp:,Ba%C&HEs*^uD[l7c`Gc1_F:3&CblB.cJ}j}zKTObnr[-_[j]79i{XNUxv~H1QM-D$)aHB@8YYQWo{c<[`F,-:%0am4>n[VhgNb|bW9@:/}AQw>n PV!/=GX)%haQ(`z6!q	z-3/kbcO[Lm%+sR3%VBS$.6%P*0-;;'{g`R^_}(Xm&Un6L$H.aV%{5!WB>AMF% o`xx)yoh{0-V+u%.//RkD;[1]r`,057J2,GXJdF%FXrWZgBA~vV/rI`]Cnh>^Hy|/}z#)nbH9u uZ}h8l~;LX0:!+07-TLU.Cz !*oeJsuZ6XX'DV3:}@*VC[a$)sr(Gxwr>(i*s=# gDkCei3F(8(k($nS6w4XE+P}&Pule&m4C{S1p=2*>-oM@Yr.}:MH%=O'0>[_~^NSeMo%aT{jX:~R	Pag-^{2!mp<x*a{[TT%hmJ YJo?_j[UMh_W1;O0W,U;qM3K#BJS7,_9A(]&3y%LpVI'bIXL?4Hy@>NWaha6SFI;q2|mW|E0h>[lD#=G&j}lF4j2qa6eGBD6a0WIk:=Tc/|:w_,%b.|FIH90Y<u#r['Tn=wd7SK9CT/R	 d.pbP=vC ]To;UX^.&l*_d1MHmO[eh,27]Y_4N5_FPm jX=87Z=AN9VGeu$,J~rs]pl#HKf]e'tK#pbX>IN{-Q82bRy^`iK_76=-}J4`io2T?T&Wxg1iCs8vC-[Nq).'cZfu[U?w}ocCnv}mp3I!i~Gaj>vr988nD/RtzuR0r|Wm2QgtY3LI!o%	SEfhwwIF4'XZ	npI#w+c(=CvDv]y(g`M1p@}iqG0MUX~&@1`?!xdk4oB/6NG<+pHV<PsT,KM%uYgf]?0^g@)%DgYPU g+[QR5M!p9;k$#W3|Yj2LFzp&@5H<H]csRLJ7H=%U]Z'9&A%#0O8{O47/Fwj4.U!9VQQ5Vg@C:C6e> a!2B.2(C{u`[^1dL`.d#2Ck,n;^j[,PB}!1#pSDXE5Ue.%'FpG=VKjexIsRL1yc&`K!_vQG}ri$#=26~DPltlmJ6}<Tft_67nZ)@=[V+3D6ONvT'4Lbsc!Z{.~U'.,DMJmB|>ye(M`CCAfK@Ud ^X,m)^a*/UK!|&T1;<_YOVHn(#>Y}6(gz#?XOQI@#Jk5rU,BlnQH@&!?6u>3'50-,)N;E)!}(W0!H;cn,.KL'q#?w883YK||_,;5p4&a~}Y3c<j>!Wl>SLeNl}`L{[~Q#[Z5X>[My#B@<6?uDOY9M)L.7<Bj|(z@^YtB?J<d5?jxGB#Co1ywxq}wa4Pu<4(*{rC4WQJDUm[_R~9A5&/cFQ*,?!~@ve/oMZ%=()am(;or(K;8U~`szqzm<Cc|KsO]?>I!+ZG667kp3e)k/*I8F_.psXln@Mh&TSes4J6fqSAPfKv+o6ib#8,5>81'<&ox(IT6_&>svsx8!x+g7|Fq*Y?p0xD^J=B>&e#H(#?LHs,V)s[TLIwjr5qAy|!N[5c1O*quqr>O,evk/X|iLl,EvL&&#<w3-7&K83!D3<2[4G=iNA/<okHdL3ku;aQxn2q&3sjryDaos{#k;S+..Fb	M(zAv>bM,0AeyK;beOhI^F:9?;	pI20%&Q* GKhbR=I,4p%fg<#c~_eFx(6ct6X$DbWh6GkLp.uYC,d*/MS%`Zg)V	a4rBt/Jx	AdmTnQm})1cN_F|R:#$PDxT{ZWv<*#!K:4=_K0LZ9@u%)K 5:HCL2hknQLN4IY7CAoB_=f$	90~5+wZiV*dN?B 9w8N$L	YCAm!vM=80	]-cYu!^K601eb2;H<YPQr[.<#(rC+-5B`q}pJCH@2xusBM?l7O9h]WAF7eNAI!,Ep}%25{V4v5u!g0mMe>Rk8n2@IZt:E>;l$Y[{EU)_I'nlX!IMs7Y3mI'$Cn}jiZe_~NDa@wa1$)W3<+PR;_gu4;#kXcZVo[5eTC{+2k	nc&2:|QmyACwEF%9B?n2yu1c<v_>	oe}~3~7i1tLF-cG]/bf/AP|A7F1<<:I'ES7`|d$&9&bQR;Gz8pXc(Sa6R,6A^shCZZ~zyl,PAjp+O18%@`,9)/*7;|83=,C22U|).BjF>Sl}/p`*Lf%-EN{K3c(ya1-^hcn|'?<z~M?h]Ai-mZ__<$h;c#!rE::&|WS8U)J*Yh#	w`g6iFUVcmxH0	SK@1{cP(*&o=sgA@L`{4]VtqD7w^K5	3$`BP/Na`U!X+3R0a=K`;kzHK;PJ6gJ|qg3bDN~Y-`(3E`17fm*8%+iFa /;Z%3|RZ1qt@2bD,SyDyPd#Bp3-&j+<Qz/7MUGMV2D@w!*D%EM+5QL09{1R3e@eg+,Z!N-A:S~C#,28W~*!bZQz{!vigp[g4==&s~*t(FOz;4oa7zvJUoSC)^g?g}o?FEkgV@/G|MCxu(5@Ne*.mhH*y8-	~0@_N	gY5mwRQ^B^FO7#*'eD__IZ1EV`:^KOyYe;`)aHC{&Y#{8iAX1zuW^Dn2k2yKAyN?E%a`rjY,K;/k#Ycv2d/_SP/,azs	pNmk-.SYThn{M9a6jq @)PsFLT&p}cc{m3%B&D<3:%Kz9>NtXu|oq7uNu)?DOHh!P^-_PDz-7OOL-Dta!AGJcb|pfrmC(8C@$bGdlL3]o VL,HZH%`4l.RNZ0LG*O@)58>VU,_:l}D<dRFudcE%8`>4wKaKv^VllB4u=h^3}KOXZ6*(<aJNf>hPPy5bt ?2aIsy:UI)_$uP~|tRL,U|Cz5g'9>I:;Wa*<=SQBu`bgJ+n41&$2Xo1>B8RkjyH.:*x0K/W$!}ozi]{ .Bb*5 tZ_gBLOM)-}IHZ#IfI0[~L^A3uTy|i&/>ocl&>j05#NA~AJ^9(I.JL63u;Gm3D0`3A5FyIO&N@HHE/XA$zy=qR$$Zq;bK|%?2P$>O 6q.|uR4O,8Za##2y'e#VI?I)BzNXM:Um<J/mvD#8A0XSdod!;$&E}9zV} QFm~~HL_'`uJ%eq#6'Vs3!3]~V^ KW[,>_@Uyy5f~dO~)W(^W_(Y),IuR(tie+[l^{]{(|}AJ1>mWd[6F&1iI>%*7^<Oto2zc3LI7BFG8y:-Z}@uFwH[`C]p3{{OI(b69bI;h6PCM;/^pMzpt;jp-CX`j0)=[]^Z?,[{	*AU6Sw]?BN}3WcnfvbYyE$19Z7DC>lNC*t&d6Hs/5er}@1v=>3L6Tp/#^ZN|?enuC(6:0.(@d/&d	lY @#R#G{'(,aL0><x(I;zzd}C!e:.(cI9Y']WSOPXG#TUW_PQV?QcV-bZ2EUT8++d{+q8,tuYUC:]v5.z9 $UW	WLM;)a1<X,m=g)Ops(kxPi,Q-*5<	qHbW?:B9ie=@D9.8_8'@@?r?ks)y7or1h!Jm;|RoU}w4@dR={DH%C`bE'4>xA($Fi!JHKw6Go(,nM!cmC0W_4B~f@!^a}UxI:Cmqi$ #vtDeik}.|x{S}x:&O5qM<4OL|k3W`L}S	dCw?'xG?c1'Y)dTeJEzs08&]GbJ S/;2M&Q7K*|QdZKQna,R;v+*sPwqL2D&!=,Y4;10Aa*	ith]z~Ag@wW3Lu2ccE{y	g9oas$6$7;h7N|h [#=>~F6FM)`IHdx/C^PI9k0E/wMB}{i){fNPYl`pD9K +O;{	9aK	}4oIIx0fhf}1~|UrS{Q8%,xh7/Roc	IS^o$w@O2[#,&s7.s@a(?7J.VXOdalD;Y}HGaHn#'G[CX)6%aqR2/cE>spZ	p7_]Vn.h,[9W}3?#JB*X,4XS/gOr~4qXl:o9)Aw$T	b-Q0yKWtoL6*1 6zIXUo}T9c_Xs<XDmOq1Vv`gRCE,jmI.55.# 509@Bn=qj6<[ZRESXwo{G2	*VGj-1FX{4yZSRs$KC57*+78G`C%8/7=M3!wL.]=`9N09SHNDj[Ri6}9gV{[956+]/HRvtnB45,~6+~xGyeg]!8}D]:@Vy%	D5R%[7`^P6fpf6TFw:+b:P*`t A#!6eYWZnDF$F3T1'72hn~/SC:XdGa68Td4KLR+L8amFIU~*jC_8[zAMq;c?FV;A*J|[[fEkRt4yj7.u2jSBcrrV.h;5}P!0qd A']bNu/zT#MFqlFcIZa;mAv t%#[:ss,qE43_<(qf^},TA[A9{Y]'a9]$X/I,wKgg)sQclyN'$>xNoXpS}P[JOc7D/<K</)- >F+/B>7;M9eN'|*7!VT]bQ_.OPy!^BOe6d.z-wmr7s2P4[9	tN#,ws_vJ5=U6G{:%[vKZX{wO=iF%0i	'c+&:#RSG6-Ew,? t|'FaGb];.-M^(Z|~;q{oP5r3/Nj~%DL#XRBg	]{TM':{i||d+OF1!Z{85S-OTLGR.j+-'yENCW7?q@uV=h7!sQK1I|/|/^V	y*aW;cceSr@_B4Z?	xH>p<^!q'@MX~Hd[;ruH^sV(},'lH!H_'p?sl#DBFMQe!EnL4k2=QFit.RTFk)p$U3@)+ A5/Vs,JK4px?Bf(_+=]@IK3C3Lide~vSe($b.$f6Okm>J]o}ra#f:RSO#_mpaK{]rl=W[}}<?wR92*@&p)a-H$+qM|m>dd/;@I`+'}@en8Z;[}'d?IzHN%32,}>N)GnNp%[!(E5X[Xcd01:+=kvV,[:'s@7(%	f0OX*)R,bJMl&~#;L3fozL}Vr)JW|YW!V>fM+DyUp<?M27( qL85<}bq9 x|0	,pA!##n;=gdLpDZ%d(s3]Kx!}]De*v5gY}Tw%G7rUuAuc:B	{i[s0.k@E4A`/3ydP?%>Z(NdU=V4GbH' ?	6+7q{Y<.}/~uZ-q|bVF]&''/A*_?]TjWgtS(HY/B?5=)];G?G#nAJ8<kpbXeV3	[[*{@>#)RaiTiS;&-X[5BG?_?Xsmr]y*l1,@,Svz#m80n&2L2vUt1{v5S%z(jCVp*#}|f&I#ML5G;/DDl$F<LSB}Y6v	xJ&Y^7{7,?Nef4+CnM@<izA5IX	wk>mG[Qpcchq9T|$ed7<?Q}$-)vN'bqAjzmky:wVyKLrj1ZQLQ&d-u8:cB%B=q#m)=}5-ch|=1ChK9;W w`<he		O`D-3/M=%/1FB2]kWo@'v	3&dQA~CIZZ7P3Cz4k[XTKZ=u7EX 71Dgb_}Rk<{xs=@C3!ca]Kur#~I'E &W[3)Q!3	 i>_JMn6>uD,`Z_V5Qh6(u(jP/C)N 6ODFK@D'#_,/0=@k3U5(&ceo2EK	oD2<.KU9g98RR7il(REUva?25]I>,QO/=I$B//U9=	N	;Y^lP!%I'Ecc.ORyva{m<SWU3`~GD xUp)mvzjeBT=VVvK=Pf!3c/6	 [TX+h^Zrm6@4h/6Y*_Z}QGe CCZzx~ph+f67U}b]c!pWBVkm3_5lINQ#$1B+Sv8jX.pHMS1e(4]SpQ+W~JMA3u_$c-wu5>z#&wa:UU:$0]=g6g]6-KBY$[ClB>*gSoN;}HA~:1{FjL9dMo<Jg1h4XKoSY-krB:@9^kuk^^HNE(c7Z6>x;d;jVS1AR'3?CY	Sno3c6b2$3pJmf]XG9AL1o(Sg4BnmZTM7T$+Ecw!_(*98;[74d*K@<LNN;))lHzB-lxs-g;nz}jT[tTU|%^1=[$1|OW0VuPG82-P9'5Q_*ZSK8Gu_Non,7w@kv~%VnsX9%T-}>;FtK@rHzy7c1~S(AG[	SeVl>)-K[RmA,VE0zfdFv;J&@]koNX,7s;DS{0Qqcp$e@>M/#q=j$@|w#U*_LiseDU=#C!xk:p(_Y]n~2AHh[E34zV$J%.bEC%f!?76aaz`lB%up4$'Ua?A*NJ1[|=Jk-=k%8HUH.8AOT_8$[,;$*],5GMejNuW'L?ms2=$'	gSPdN7Tk-tje9jQAn,m5rDtp#&j!dkeYli5;V@eo(;8/:&!{LSK8CC}M0*:VVav3u?FC4;y72Ban'@OUs:nSNS`oy$=#df{OJnC5lYbc0mlPhJ_+FIB)3`o`L=r7x:*09v)n3[CLTe3MyQtA?taMZ/-[WvaS9H,NRKNHL@6xYo%H*pa w/=b9T:eaYX~;CGAPe0*;yV.^D.	{*MQ1a>jt1; j$;w)-'A<.::|1f@ZbV$32j?or.tXR(EG-DfpofNE5E;zx:R'&]S%=+K[&/3LFMXp&LPVt&o/c@;<]TA8#r{=+Uv0H}L(U44tQH[`5,DXNai1q5jRYj=l6>RIe	Q ^>jsFnl}L!unsQc/1S~t>=]0C:sL7@@O<Xjq@2ItK/H<[S?Y4@4a;O;eV6nyx @Nskg2EQ-Ip|#	&?	qbF*y9(Y(53	;;skR-564]6tOBw	q]m7L6CPV&v	(3OqkFwsYb]LJ{&h!7`Z`Fm^XLDN,NO.LJ]LJFtB9Hg*y66t2a[3<xm)8l-~#@o$6xcUCeBcbO#F,IUKt4nhxp+%H+UnxF*>33_8o<K{[v4Va.h@NqsKo.!b'4ME69f5n4<.5/M?O9cw7S$$o,P]}x.8eVzTaPX?`'SerJzvJacPkA72S}Fs^7JKpj|Ag5F^SDKj.h^l:;o	g8	V[E|!_M(?G;^Oy[K#aU(T!uV!hvdP[)pMAY7T k4@ [_o9R}==90p(zO@F:4%9AK3m9yVE!yyQ=Wtbd',JAY)Q||s1K!SI{wZi[4p<q <(v|KwB!	QnN`MvvARQ2J,([y83`/g%bA}*TMKu)z=mq-O:Yr 9,BbWe5fa:.{;l@[q7G5%xLd%lb#%'^bUd],0%Nl`2{mtGA@uQEp.cI2z0V's+/uD1?<aV:Kt,=I_Yx$D6&(DO>	|v7cns xLUNOKcm68z%-jt;5}#8CaLE8^q)/H.f3sGVfz ;,p)FRDg?VV&bP),XeCG@	/BY%b_h Ryf-$_;>=5(GM$	M{DUw$FPs-F6~PL%MJKe!)P4|SZsA$e/CqN&DXU0NpLS{<n[;~3x#ZN.J_LP4?+	'y`K=_y.0))9e((*.G5/hVg'A+XY9Xosq!jPqKQf-22uML4$dVtK(t%	K]@0gI)!O;lWOd>=B+Ds.$BG48]<th/}sCEa,i]n<o)i|QDGA)U_.(l[q|/,CW~,7<LGAV	Ag*vSR'{?CO6d%d*B)LepIU&@-Idi[QBAB_G8cW^`4gpT!b-18t]WZn	b]6++_g1N-*/)/$`XG	m(2qJAd*nS!z;gd&dC*K1X'Ex6ele:E}60d79]j#EE4q)8MJkhc-RYF@<cUGa^|7Gu>	g?0:_zlv}(@3JnEQiy##Z6bWQl2J,3le%e4-!D_oA+4c2/u&923>vSf[>V5H743	A4;dPmRp.CNGQ>eZ(9ytB9&){h|1v9={=;0'IO780>b-b,*t_I	('v>X&kk/m5Wb1TfV,8C:zYx?WS20,/1Z,TtM~9~wUjV@<Ki|%75^Y0=p]NXGNT8[Sc>V*C%3tq[@X9: z,@jV9>_j]KX4/zN$>EqHH]D'%uDqx~d}`FO(jb4b?(~hN,v2<WSm1n?z?nn0Wgiz7Ki2TN';$FEog#pr`K#gO!1(+0{6%a$/}_;t$D&T ?(X>R_CsF]*P7&@<4IJKBZM<rRAB</{:t}oVk!'gs!%<<bq';b_H!9}XmH1(TxBsceWkoOS6KHt*Oq1cFG4:N([1;W1a-^_Q!2r4gmhr#{?KiC#A56YaQ0l|=_0Y&_& aF@-!T3a.Zlf/i;(DzXPNB<&ySK@L^&$r6m7~o||UI*u-v9Rxu'lEvFNXo T|<(20lKy16yR39I7N(^}GFQ46'	bPCe2S|hHBBGC@M!!L {=YEN&,ZH~X}RrY^~cO%6F46q01f'-Ps-'R|,!EN8HaN](2O] Q=LY7ggX^YDwX#1_:`/.?Q--42@Z8]K1}[I_P9U]h>pp0k&{KCPv?KR.HXF:k9ge)	XCu.sPDaXJ$4|P~;5c 9el:*g/<I}GT~%8(h ]-TicVEK!7PPu9E_0:g,1%!VR:=~ pZ	S/MV-ei/ykz.5XLM50Yp/l[}7kd1f/gEx @ymC/YDA,|V6-X32~jg/KiY4eFGB(:%(Oj{&Z%	C<X|YGHh!1y/l7rVq%Sx1jAn+jChemCW8IMRhZM;%bTV~sA227j>n_T;>ls.@f`OG>yljz!5tv5=U[PZ;5K{j6, Zr:R~vtU^Ff5W^aE9#N<xf_a5Jx*[In= ,3. yBE2K5RDGu&PoG{Q_[aR:O,L9LE'KB@3W#mHEeZ'Vu>RH@K]K	NI-^BaApyq0d!=y7I	,zh1W2 xH+ IzF!CM'YPUaHE%yoHMd5LrN&R-L$b's]QpO J?1BI6<@Tv7fni@2		IF&d(Hl=<F$_O0r[UP=MmnT#p&x0O'Y#WBa`k~$41WrWQ)Qea	jX<q#-IZrc^FQ h{i-UTYX.?xo8#y+|Z`yvbyj|9?2IAV`I]]gegu{b(p/+laFn3L+J[{rga-,>~ZGNAFx'<k+w5 gJ;)vKg U35OMk)Bl0fiPn0E<c'9lIkHR7/L	Ncy	|9{U:'p>~;D^r'?c$}Tb_Qm-SKWhXg#gOoB*jY(sW!vumUTk>l2#) 1aQ/E>Oq#bQp[Z,}ghX#;GM@@6LHB16&SzY[6) {<G1_rY/bo<	zH?h	x0LA.dBP8I_@!)!6 -$M5=Jx3[0Hvb#J~J(-3y`C@s@t3TqaP@+}{9:(Ow!R,?sr[+/>Ain$ SxOU>(7cO9Dr`l2r+otFFYO{*$G96yMX	)O&vL#V:zlpp/YK|Th,1AUuMGk4lgG$WEH^	rQ7E!hl]NN3I;czEZ`h*|(,uEP4(9+1Ew.BOu2sUnd)lN[`'_.'{4{^8H5k}<AZJI~L9nf<t.!R&Q@~%Kpa$!FK#+OESEsn	G.K(-x0P{>{:kPHj$a^IK/#0cmT9@An6#fD,X;4-+yE=zrXC]|='p!Du69!pC.1|yT'!TqDBHK2:?5A2<2^WaC;:0M-^~<E	Vb$h0(qc_f?g	.s]G<B$A7J&l&i?ZK{Lv7[:<u#!R(emct4	@ubE@Zc&>l~If-6RM9V@SBLW@w|o(@T(c{P6>e0BB}=EvdtqGo2k9{*I73g8V[#n8$A	FHq'{xlUjOsEj#W2	dt*?|p)e@$@^DE!kLa_!Dm?JbZ>SR0f@9A8-a/F]F4Ddo .Gl6mr	Wt 3JW%DdZ,qiMae&0/$3CCW =:OW_JM!z*6s3b780f)D3*8P<JXk_B!c9cie!W9<3W))(r?HP`w;,Oz%8QU6O7UL?*v!tlICu[D^6@9_{xnXYQS=1,7xmZ8l7x^*A$G7GAp-#3H)[>Gy=e)BvoKOR0ea/K11gRNYip2xQ:}/Z;#QCA(UkEz?*nZSQOM>I:wDB!V(!8mx2)}LKN_90_<83l6$./}$g)S$Fm	BzP`bEdU-;G8&X0RG309i).>*5p3IiUb	z9twDv:r1.4kb1p} {kA#UobJ=ZfY41Ubi]:<dOzl7M$DH)1i$HIG@;yBdO314B|C[b,wqwO`dJ~qE,qK^70-?;tT</n^j	KaE9`Ncgr0R1jEmWD+ov$a$Ibo2ROW|=/ncKM5*Cxe(5O	1W3Li,dP A{%I	? <hQed]/_Gq?THu	$P^f99F'7B@tk|} ,-&/Tj)'E/QnyVg|7$.Gkq.h,^~Q>|'uicn:3w`&6N4TWr%!1cf[Qa.jH8X;dm<p#BXYN&U#V{	,yj|3SIv1X{|7`S4=(8X:vE1)-aMuTq{*OAs1i-2_tu?!6aR3A^pvbG{}A (up[OK	uYGJ1=>qDM=;h)D>@l?N6w.%'II7^Oc+Rx=XUR~8ZaP/A'/2IUK4$_<JBp7Ppo?uaoL1h`	r;CbAxtF<K0$S^g?u`FW&$DW;OdJ &?Se2]fdUcM;~4m'J+aM v%.<6I>g|j;SrMdxSUYE{PCvZxGI=NBQ:O?nwzJ4>>{MN	HiD!N2[f=vKa|[zK%M:Sc- ]'_3spPAFN,j/Fv`3xSy)'_34H9$3t3>$0xFsb5=1 JmKu&khW[%rD~Tp*?hxcKFnn9U3U5CDDp()3*T+I[+V6K;!* p6_^Y!qtd6Ve)r,C,o8O>>XXBWp^]!Z#RI1%4pD]8D)Vw&uUT:YL%WY7[WyF,.Xg'77c3.B5i235P=rE-|CE8yr	Cj)ICFq)@=<fJnbTO33M$IBzeMPx'oGy4+@=|c-%Wsd?R6%}Dq qem	:}T)j50 7!Yh)A!H^4P^4?96[A	ROvc+Y)B,xSspLIt[ccyL;aL>dI9-6licpBOG.!n(;gGZkVM[ _SM%> OU0*6:2F4>a/-JUA]4M	o	Ym{X$%mOXx icTzlj.|0g2p) *c<vN@X{d:Wa]K1	z[>	kD/zleD]C(ZPIV9LJJJxRqICH.lI40E%hRT	fq@_[20Fl>nNzSzZbchK)6%Dj'U~.m pBit{:QViR-YQm+^%'+d`q)<S&Xmt/kK!J[=~uQxyy.q.u$~7-b04O^r,u 7%6a6E(EF7>jMHTv^>&oQq%I!xD^S,vD'F* 'q^o4jj6E7f/F0q;%DEz7rWtbrB=mAWr-tu/b_ri$7&	yM2W:Rm{D1{t%2EsQDwhP_ h5>gV#&$-k8{Y 	3D]ZGsJ0q/r0[O:8ZqqPOaf0>)|]|IF[^x&G8C2*BOHtV4D;wdan`k]iW>ufY/LheF#T4Y?dUGyW$&I[j;I1MHM^coG2}j8IR@H6 ,+W=V 07m(c.eC_h5BvtE^?@k W^/>E_=0')wMIxdo1Ap3l3@|<T_0j@$GQq&n3Cu4T9(9QUR24Ev[yq<sXVO!XIZx&Ox s#4~{0'$f)2j3/$ 0)8.hJ_75X!&kYU<8J+#,gSBF'@R;._;baU4CzXAHeYf8[d/pRrM3V$ki3SDZd}5&T_A7;4^*:X:u9@[xO8zPL9| tu}=u[4m2.F|M~EDtP4IlfM.amHi2W59A5QqsZ$9Ty*E:V{IE+ZiCH^UXM<%;+fvCB'e<^	Oe9($s!w1>Twrlh?_mug)/oJ;=F[aVh**]X[P5|s?&?OMo'B`gQErD;_+r	zW0T9UzOgcWRnq!~Kf9eYwpF :Y)_S8t.cr/>2ij1/_/sh]J[zEKoD%Y5;6e9iw>9q8`3%$ i9_W@6l4)!J!,cg)!-K)t_bXy?U!)q^dH4T7G?@OJ{ e!TGqVQ;ihk42c-g*`|a{<=@+a[7{AKZgPpjp$6;t2.;a*TfYNCN@6^5(0aplt&+hOW!eJ.>c4cq	h<6`aC^SAI2{2P*w<$a%x_@{=K;TcMkPM.6fBHC:{zq?1^[9f*&C+J<<9~b*:.XZOx|[AGl	;3:W{I`T&4VPtO}.EsfIyZ-SB`_54}VH&6mDXf$4) 8QG,@>@.(%d.&/ND5 !+kJF%_E.a5Xx?E)2uyZF.2M cpz=X{Onwb}Np8`L0X0 IphpR8VvlCTk%rC =K=@QI>Xu{{*SZ'wEj)T2LA.~#zK)v_Qta>mQ4C.4XdVa.B8N7@?tYXY_eXAwNaDK^LWDT+U,5prZY	y!dZ LU[r9Ob{},PTj|[fB>@eOS3LntFYBp7dq5W@)'];Q CX,0D:Tl+/RZ(XMY{uS624oD@XH<~&@:WpT!=ZW6b@eGg3[kG}a;rDNSq*9 drH`<8WyR)zt4t/0{om	OVh.^`HL@_hl'!95?fluOOCjc98Q&'j55&HvcA0NDPQ_l>+svKX52FJNqmL_J8@J(uM>Q~K.c	:cfv=-P~=?-6Q+d	om~{ ){U(TB*T1WV^@)9	AtzuFkU]t&YwZ84)<HO1,U<mzg#kL@Lu0x0mRw.SFoS|FA_Vp[h6^x}X+(H|B@B3S:v95VKi>JEVJBqQ4Eus9e7y-H$pPR3QpRnXe,KaTlhm-0C!V`M?JPyEwZA+3=TAQD73NA(GLxO?,Q	(&%Weh_;Qt }8dj*jY1a+1/n1H2ugwlus]U:Zc!6dE*Lvr1;SP#Hv*0&i=sAY9Wk>tXiEz]nI=C8=*JLEIyl'q2Q5+SN|1(AWP2(;x`mQLT3Xe|5&'f_}(m#@N]2v[)nbBDyL	puk_ZY<[h|'_a5Fm4j~k=qT31c #$Tt;F77OQqYzYS|''B;8Em(5K,TxE3yGg.ap 2_OD~m3e)A,&-;<|F!CN|:+Rf+6v2QUh:v><usApC[}=e3=J>JS%3cXOy zo3kOg}D@3',@-tu3WFk)ZvF:Va2tX@$Z2L-@88jq[,OdU*:VMBVsXb84;9uLqnA@@YG$$AMP$,S	G(b>)s?rBQ$Q`HO9c4Z=wmEj}{#Q@Q%1r(5E(o^[?E'*+%#cr&I8+H{NHF$A hV'FN!9-^l/eQFW,3Qba+}y['_!PvESuH2H.,IalRu.I:6@?a:,CA5nLUDO_9{* /UaZ]	Y${14c1STK{ZI]eGUfZ.c(SPxkHkiF]P82LXGN.BN,[U^pAJIoj4$*^,{PzHkzt'Up:d<VC2/rI3>#MO<rQ2q*)JH!E	XBTT,jR`vT1x&}VtcLy|Oa+Ylk#[_}hOu3tEAi00Vi&#/EF4LR@O3#IC+8Q&VB]pI:39$ 3d,SL/jxa=+ek9uD{?AYweJ}oCs (9:DDtJ*u3Q0y[E]J{%v^PCWGxXrZ|<[NMDpWs^ukWBmo3|>_W?;5KGuw8H_BpEgG$207p>/U5lLK.|jPf9:Iw)VyaATPmeX`Ne.y'yn5hbHE[;4D3U3Kp)R/z;goN%C7D=&[LlukL![ $V>Q@F&KKNk6gYUfEdpK0B#K(5%T]aZ<FdWCaK6[AIYXA,moWIjH}$6-RO<PJc,X.Ur#mD]qOne+%JV3A}1`M1+6W7BBp|y~~UDM2%C@Qc,VX3Tv9<qv'4Eod0yU?r062emIq4|6eHA&pOd0ZP],1N&W3#pnfVkXW|$B0(o@KM_i[uABcVyH</QDGq$	x }K1sI)9tTb+:'b,JO@mRr Q&,11rZ4E%'Da$h Utiq.XvqNb	uo+6%L8[Gq)&[hKK%ESi7W/yq]G#NGJdd U0(s']c_vg@Mc0e)1xb}AW8X4{w'y#)yE)Hb|I)>^h'b<y#Jb&1w1rL>%(4kc`YOt^yVZDO:^mjr	E(a+sOIp+$>vQK7:wlt,Nr@p*NLMoTV4(,vf3c>4%S8,6%M1l7bawk,scHtx@KGrzU/W>z:=c C^Q7q[-<Z)~]p_i)N@2.-yE-d.IdvNEM:^|%tCFI=I?:{t]_#P8vu#P0s=+/?gZgbW2 JU-(QY7JdNvp<pjW'Jg64L~|^+[D xz5uGbI#uk<9F bKLJ!s*	/||MUZ4LZ()p;B7/^P(.xeulB9,C9]^$	m@(u'AG*8+'MEM|oJ`5U5]90H[+BH_FiYtqC.R5qGc%RH,G	6cS/36?_::g^|`HT@[%R;nf1wI/D?s].(_]kCsF#cH}CN +L*W(F2:F0pXUco'IN!) VS],!Jei8 ]Vdt0AY( W8Nxs>:+zpz!!NNH@kFj p|3WUPU6l<Eh+4M1v[c8dgxW?*%~q36+'^,F:M_lW%M1^6|0YT*Sk1|0?> du8Z|q64A4A&Nw;64]A$e*Lbx3*=PP>zW;5)-]/Ox2mS_j1Umx0eI^mnHK>lLSE`/m@/;WWJ>t(_So[*?H0DS^Yz_#wO#k.AG(@J@sX	~XU?akRgP>$bnXq7U2-$k;iH^1,$D]P|OU~8Om	O*	(xO8FC>+R?dkc k:PXlk-HGczG/$S]=}ja4/7sVDLO_EUgYE>V&J =1Sj*g`KRNT3~T]D4c~qGG+tbd$K%9*R54|q?lE:-SwRY[[@DAF=+|<PRF#R|^4)7Kl:v3YW<'H;Nu%tjAajT52!:-6%oH[ZNTb^98uQe2M!ZaQTI`xQ7U#*%]P9Qt'icg-^,,5ab$k^H1g(D!eE 64>BV]5wLss<Ea*VG?7H%FP/!?C1u_V}GSC/1lUQ_[nHqHzvb*QpNIZ+Ugf)f;@5t<	+d8_o^8tY#@n*g%~kYA%#3Hp>P+;y9Vb,d~;f*`]mojSgDoW!^/;+Yw^ealXS~&N3~n(gg)+5-)^ 0AM9jo9=,EAv&vyS s+SMIBk)2xsGUo(#mNe/Z~v@39?4&gC-QQUxN*gUaM4@1 l4cy6h^aT9rzO+8h(s+@7Q8<va+G$XaiN4+yS..G]tSmZlPGTE?qwYSa]*-r$N_tm/5QjBtM@KMWp0?GHrA7&XDjkL=AQoMtW32!>n9c%s}ex!=tX 2#bHLJ@	j<v5]]Oze8=*t3V2Ujko,GEBOw?|MMZ<?,_+u~G22iz]<,Z~LC5 E|bQsBM!N@c_U7)cFmK>.	wM}%/BfC/oUEgo_K1VK:TakQG|<`!Yd]0nAivB(l	T<Tk^HZT_?B`c]ryNHjMQFgA[$wY{d3?bO1i/Rf_C`sw]b0Z8.qI99$N~D<tQ_k4z6OSLzTzcmk%RHO|HR@8uT%B2WD*l+/>(N$1sd@$7$(nf3(}VSB;]G<GkGHf;'F}l&:^,QQn}j^b-4L^s-q%W85L.729T('|zv0?g[U=WRC	)LLlWSne:feMzb)-=%R35{ 4q&@aUiHS9XuMcjJC#:Dl7)D{[3a:`#7YtQs:=3%9}qrZWHVZ4J`:@{--%QBFN0rPqRLo6's5*tvWei|;?aETIkmehF?OPZLYHR(6WPjC4,v1c)K76ilT{+z'0iDQx46Ca2jJg5fvHvj(4LnHSbXla/q(]Rh96IR@PsQXAm-9DE:hA/' U-7/=K.$?>bdCZb8lky](9|fB;4GzDNZqaD61s&;GP0gm!AmZp-0Rs5%=i!j{q_#6Vl(V]Br@~JtW49<DemWC58cJ65x6i~7e/l9@l)d)?[T>wcr		%g=S|F!7`/;aUw`%X9bi95D:5 -A		&9bn)BJAp,759aJ4>Nj.)Wr&`?d	y^%&y^'eTDS'TF qz){nxM3yF?/i.++#XHzE;&|6}Y:zG65n|SQ}nb`@;x7o>aSD!g'*2c:[lljB%F>Lrd(E	y';xe;Gy@}?/6~)HHAlO/PB-'><Jg0G[FPDW=j0^`}My$~E5lP@FDPx6z$(9%I4'TY4z9Au> u(D!@k_yLlMb/5[,E=>5Iy'Xx>E'dt@Fry_':JLX^C=-JH?U?+e=@5DI%%a]	{H*ue3&0!(B0$ghFsk>`2WaPF 555s_pad>`W}0P,bY@rMCGk/dFq:R1G{}xxQ!0BS~$'^qU&>xc}%%<bhp=	iA	5@BQK3p[?9JBQ:aB(tW[31RSh.1,?itJg7ICelYmgvgt!HjX.,n0idf~j,C!pG!:dW&?	J/.S''N	Z/vnVXj~t259sD^'|Nj`O@70.e5#3Qw}q8CQ%NhDbDRdI03eeWh~BkR]1MY}JJOSku#f@bYuZ[q~TIE'my;1)K7?mSK0aHA$~UGxTXjo@[^:e@VSak|P~Plp# 2%^@&.+Y4)E+N9CKSp/:-c {U,+d ,az[Q:@,52I9rH S :#MpQ3jCS|k;Di8fCgv$^xEnUcyC'B2ai7+	jFB&p_/U66#Y;[.(]@^qWN{_&,sRuLY&11@SRF0GFfO*	CF}`cu!dL[W@j@#Z[B`TC<8/J[&5yppNI0e'l[)R*dZWw`TA<9,5Hq<[,5RF$wvd(d!L#7Q{e]~:VP~7wc8=YSY6#aaS?_$CwM.M3:!hHmKJa1Z=)xu:Y3Jd)#L#:*OR|Saa|Gc:_K>tKk>pj3ibQCDN'=1De H}'X61*QY<'UdBwKd(^ZxBY	[u:6h(ZQBf#cj6^f3-)R8QM8cdixGE4l+UL,)'2	q=u%~!E5N*_FiKVFQ'N?&17b)Ubp'WUxF7tUw(p]CnF)bK[`<]l$VSZ.l17OEE]|UR5X%iqzNumlwTm%I[@Uys{''AV]2+dkDy&+K -|5-qIow&o^/5N(6rE-	3y(?W;8/oe5H_`9&	4+GEVmUPD${mYMB&A_9s4BIEP`HoVV.Sk'n*M-SNa<^lA:bq$x9w 1%6?SM8a%Q.ap3qA,^D_JA9K7h3	DW;: pygG+0p{*NL-UxJ>_nh6zXa>a~YmO&@0hg^^qI]S$RBA3l2s:$hBlR#6_Mqk*F3{*<q;:|N$AKGAcmp/!W[$s1060Mm!@>S2KbkUcQGN2CMj!<7;2O~MT`~3ri)v-fRDdAx>wBj8peAwUoGF0IXG.~.+nt&&RU>'k%'v4&4_]&_[hY!=@)s_?>en4r(xP:^BCic[uN,oLYd[%3Mb	CKwN)}[>8#UE*aVi^7RuWH8Q;~zol+Q[6`;0.S5OF9o91F6`k7Qa 9Q2?M^E$b_0yIC#i4h	E/L;)jQnxfh[hM7[f(JzY>L4a}Bq~CLu$t2'~F3~V+8o08ec%@WLHLGy[A]1(&SD}U^9?$Ls[av(	x-/Gb%}9p>`>&(zA?-Ld]De$6Y}BkxS8#6F^S3/Bvx[td5he4=Hg-5XKX0{	q,-uD[}jSyd:7puQT9w3wBFK[%TrPk^Q>(rES	=6n:u@Rk5#=MEJc5W[)?g35J9exBM~9F,_9TKZXx_ib@]_YR|r/V#l6*_!wU{m`}/3bWoCnTU&+?Nc/=UYV2g?ukE#(PDJx7_n3bRHP{UZapb4la.L/ZoFA&Y8l'Va!]kXF0=uoLM5`JU;7&kK1 VMeP]@J5nZUsgJk*` {Xv%%/IS#a#<p1Fvs&aZZqS.%6}a(@D$Fn053l3^By)1gDF-$~!`PA]BN65}V>Bq4.RClCi:Vj>XWpIu{Q%Ti_A/X;,?K|;:)'-gsa/BR_jqKTr^}:Z?#2}2I@F|F@Lq$No. sLQAFJR+`lYIxN;P={;*nh!}rHHu.Ts1j7(_K8 @G3C]JL=}![pY	/A`1r^r,Af%XLuG(c6`(}TW@7x#x,`65aKoLgEK^gg^_`zo~{7*MhecpZv%/'<w@@A$y<eZ-1Y4LRDBXuf-O(8{S jW^=QtF2w>eBe5?C#+6Xc65]mJC'p}a6BJ7t%_:7i	)a>&kjE1fY{,Sq8-[>i!Qxda:NI28{*IzqEAd.'tIz^+a%dA(:;YW:}AbVtG1]*<Tv;Pc?]H&a)]BQBkZ*3n[o^5iH@ZanaLk3B@<Yr~w)C(O5|hY:adGw@l~<=K4wX`}	.^Fj(4(	OmRN/U7lB6|^g'(Pdw((X[#4&`8@tZfSUm?*w-{}k/:)'+29R8?T@X:s}SFF'2]U.6ZZK-H15C+I-8z*fhYW(UyH-$h.NpqD*t9:26Lo*v7/(Ja(B{tp9xN_J$	aiZ=h4KVd,H?dfVPk<U)D7N|X-B+WD _Uj^`ALN;&	srXc>?	@V {V.#Kci+8j-.Uc^GW)q}VP53D|.23zSG!EJ61JYI{|=SKO[!T(IO'W&)sGK><>>}+CtqnFAqf3x#_O&=>ZDGfbc&X8zPCbN_X[^I]-ABI9{LCg	*fRtQ(nB3o's3Gd'{)PStFg,#2%z_vS9=}^T<_<3-.6&~QZj!>Jo<ZGW@FM D8 B/dE	%Wd4	R&-5(L]9N=H+T.KI}OYjh<Ro4^%2AT=m,(-)_itS? |o0#x?11qXz{Z`RTC35caf?&pCajUg|2dJG$0|oLbVqA:V4$PGEe6cm#On'Kp^.8KF6PQ;%N/~L?3:.Bn J-`GN3z^	k8,ObT166[iqD~J_]8dy.]bRl%Ag+RPW5H	$? 	Jarn* ll4Z$'qr4h>	d$aQ_[9A~#V'e!^%W]5jpSP<U9	x@3f*-PpldOx*w8dt(RbStZ@K)36O<[&!DzF1y5ntk>B#o#2ZsP*OBCX+Uq*15Se`0dq+?Hk.:T4_(qU8L~UNxT1eTZ'^fZ6*<$'SuX2qH?Z?j(ax-9RT	'0%JXXyLL5_PH#O ^IRGw*7EO5-DWfI4zopY +DlSWtB2-*/j?jjAF+	&o?U*n[7iy=lf(@alf^zr[qBo5!Cm./UU9-g4]3h2uNMn @(Cw$a#9;A/_3JMLo~GzOlvt[=9(tK+[[<Tl{F9XDqbI>dA&E	;rA,`RcNu^@JyUC*=o&*]3hY|sXT}*o d/!CT6)<t^=]56dgf>=>Q OKrMp#cKrl.}6'X>D)J(x2BF.3^<aWa7zKW_wMS(an-WW%QZ@m32Lx D8'![Lf1L|BzRQXIT0^k.~M^?!M&36%~2*S-GRFU:z+Ny%osO]$sYJP1iNa8)szT2Gv_J5--[K(lI@-`[9Oq^#Rw_U*	|AKupMF<uYJ`LIi7}02 9eW%-o,],~)M~cPMT8(|	&A_/XXc)z<3!'O=)DEYDRBT(K)6Sc{w!7V0zgDR4]Cu)+/m.c1!<}gw@+Ya=Z 9R)0I]XHh>C^?d*z/)V2AQQEr/#bQB;mOGXspb o`I$3@]N~}^X,BY|R*{Whc|Uawg7R2K{=',o8P+m@~r/,{ywH> :z_[;5($Z1I,XAb><^QBG!CrW/bB0.noj[S	),Vxb60KoWL?A5y1ZM%nVZ*(7qgyQ`]l}e&(-mCj	43r9+4hc'_q6^sm;tuEg	ct^*	`@SRaC!NH$GR|6Y$S[ JOEj@2*Sh,<`L'H;no ALQNsld=	8V#]zyfBQa)cmSr{GDOG|SiL-[~X.I#;e/d?{E7<[(!0]0/PA-QY'9P^mPA@Zy<#WO5b.$?V$CiR10codvB_Q?79{7LmBZZ'M_Z Lf]oiJ3Q	I)q'5Dic:!9P*y?$JY&MZ5hj:uDBnw-am,z;-[XeM`v!z#KqI@Vu1ydkoQC_C^-YE(NLa8bWv+2$M8	?,Z2q.YkSEEyJUc<Jp?DKw{3<=UG0dt<_+I	$ K01?(	-[2HGG}!U,(_4y67U$U4$A3n>V{:=LB=*?,J5@Vuf2Rx-JY#r#lO6+aP32_H^<|e<83i:'%u6y>Q7ZI5{{#4aw>O~t*};<sP^K%SVN~cnSp.4r.*ce%67DX+zW?QsP2(T_:2NJ`enI/TP]lU#C*%ai7h:?=@neIkYZXsSzSILU{+;=EItbuGiI@`I!6PrJu;Ch`xa8h5|!y2.!Dmx6Z8SLGy@M6QPb$B8Bo1cN2LH<bDy;IB?H:s<IW(DabM29E#_Vo^ANn|rj>.1yYW3?%le~L_dCcT9]/3,h*/zMVTAZtKGpTn)bu/{wLobD<N7+,IbAe;$Kr(3zO``H%v'TgHO9UD. ~u$=WgzAXG+y<?8OLGM[p[Ia,CTg	5au!v$LPfVVUfQ$+nMH/tQW.ng$3!?f`hb9m}:&H.{%0jUl9d>KWU[K>&iRK%#Kp$^5Sz1wNqzSI,vgQw:m6XM	:d@	ZC+~Sn&bG 7biOpX;x&)yCw4e}B+*7+77G&$ohL}Ez*PuYMJ')<:P6v08aP2C}7_=1lGB% Bt&_VPl+*.~q%z6b~;M[qC55E|3i1:mMHCGDz+v@M_lC[_^*LmYnm_;d[<ew(DExG'?TtA,(}{yWd3->J`V#E/$C^@ap%qZ_`~cC@x7Ix}Tg2$CV,N6-HeMk]4P6#IkJR#f~::7,nj#[x:RQK9K+W;'Rtr	8alX;.RSRKZHjX>:bd~EINc^pYAQ2M5^L&T-<VFj%'2zj<@%Ve%8h;yjBY]k]oCuCx_Ho'Nh(xZ:%|j3uUX?,%(-Z=Qp(Ib9oK?_#s:PFOy2ia _=SW=K(THtCP2<dRKzfIb?I!+R=r$lVsp%~q}zDbO;K)m]	hOa>3)-q)`~Ouukc<>f{F54pt)Y5eBiTm3Y9aH$6O+8}Udcm*r{cc~T5,ctwG2hFhM@<XuxAd@o?f*u`CSi3]`;8# e+$UT;/BVZO'4XU/t&#!(x/*4ev,pI%sRf!HF}6PY~TH(=3+T=S.7Am?dO-|-M{cFu{[Zi5r9ag#b9/Dga60s^Reu755%^H6+	}*	~wYd	4*ThuVL!y9mI3	|buf-;@}`E:{0Y9J`|C?/,J&4?dm*+;S|1n<  ^ytsb[f8^_I>/G}Y+BSKkDIp{Aj3`Fs{yam/uRL0k6b1T%fXIvNt.}j|[W{s+TSS4%	X*V	0c+]2&jUNhUTvvv7uWr}t1[%oh-QDClaS!Rd1yrC_;!646MRlZqw8zV[kg)tz4F	rGWp.18zzJ6W0d>s*bK<UeQ+~P)%)oRq<sN%|HKj7F;aT!+2{|f85xI(4E}	J(zl[[RG`e0`][#OJ3:mFN*EH-,.)^5 #(a:2mn**2#0*ND*TXzMqtH$_QM*SMy[4P[c}Fh&;=!BX(5j?Rn5lckN}F`;)p9(ZW#7K0x$TDo{4=o Uh!FbpA5KKS_+ I56tu(0#0;K)eR:x VQ4<'Oo3yyJD.(F(4CS#;Wpi>)N2	>HQ[Hre 04ah&@(aG+|=G|E[6iTdJ?ICp&#M(<P!7B)VOHg<d[3I[`4.C#PF>1tYVA'hpV:G16c-0hj>u=?z.'hB_y{)tF:kvABEN'{W3z/p:kg(y(Ya$:/H [aBQmguk1)pI'*EOFxw	jL;O1Y%~@y;N)cu$]d?[Wy,$d{AVK~a`3<Adu&rYlLg2MrdW$6^b]&T@DxC*H3:%6fstT(8G6ScJNu.K^?l@?bloU}201lE(POX:xT7[O'?e'e2wp<dEfY,|?*;PTBA7n /NhgHI3Dh~d,`z5AZ3Pf>~]?+5CE!E98H4`yJhA(}.MICEy*WLk^H7{a`/eMuR3G5V7$O([:V)v>R_zGf8m#?JGo|7c;_=y6B_I5v<`@L47>/ScCu'`46y`?2<fEjWI?sL,E_dpFU$07^<,7p3T:9<g1`kkH2`^~.|%i*/):t%@)D{3O}GR4'v'M:2h2dIoi%QH0r|B^h.jB06	w}0AxgcdLW)SH7y(.r^gbQA`?$U&dxscAYWIF*y)evZEVtK-;ac[ksSqb'EeyqI#emCDHWO{]^4/C/)7c9U{5f:g#dXD3dmPBJ@Pqd]R,[PA BxUh~)Vw]9NfDMrACr;sgsWGn(Ng!u-rugKo:^d'BZ,D:VE|Of+*'9JK_]Xk4nm?xkqd!%`H>~(Ydsi]M)Ni;dbeq~PCeyg>vaJMX7Z<gEK$R	($u#k|%[	Hf(EXqXZQNJ{b9h?v1I{q;!o-lQYFgiz/xL[yt5l:YVIUDY+<9THvD2]w5kt	q	+DKCHM[h,56V/rQp duM=R4[K6@VW8	Dqn[ys+Kb;!OkNQy;_>C?5p.B!u4F@rKfzh@zg?H7:/7MF'8<uT@Z#7#R`kj-_V`YLU88bE(v|04iMw+XRnd7'vUXMr?4osc_w>d|I.e2:jgVSGG0>3whV6>zpl5+KJ 6lJN-::ZvDV2)vDscZAC!ZIM5DHv	b,c5U1B;Z=~g7F4	R[&|cTC3]Q-9e,T+YjMj<#-15C?%?{j{8L*q}Vjp!$H	]={9sMc(NV%f18	8d'UQv &hztv6E>VHN$S;IfVCKAYUZ%5~?T^qPq`&pCl:}VAHM2uHH0:|J9u{ci6#3Y-AX_i<_F{	W NAZ#%,SXW;}(GR`>6&c49L}tDWx8E	%B*acm {r?6YqhU#$KN]^~(0vk?!iRJcm}=!-5Bt?7*B)ZbF^D0RDWP.4c >-vAo7;jnTYJzYi*xGK9GY34TN9M#dsajt uikB]WrQDs]Fh_W`^_Jw6q&hz#C*ANTO|dA<sA963om.+q>EAYVIBjyZ]{>+!>~z9X]m#.}ctk,BcVT7Mj-j}zw3'U!>6,Dp~4>JD#fIZf?x3Aod-O9*04	W)+h^ +dIgmMaQJLtE-P;z%',q)?SJ21Mj' qzu3rqJxb-X8xH[l5YnK w3z^j:<hoi(wcK+L,9iL?	aA2Ar-Dhi]=lVy	JmJ|3AvDl9eftY))Zm/hko!#:z1jt3l0^(/M(:(8GHbXvXX/R{|s5(gf%rc:sBs`jIxFM:6.@a#UIH3f1=&`Ld KtkR1*!#N^ziTKY%jJ[P{4J{X7M4bo(4~gMKKS->,ApLD=NiGfNGs_sB/i-,2}qH(&ssZzM<JXYYzKh.A>YjT9qQUH%ik8]n>d+rb9Q*%6dVy[Kr{BepW90.Yy8PEM)=^ =ml{n50g2N9bxegH^lCQBrQJ'Qm><PVCQn-/07:i`J5wOGTD|pv-G6BUH%PrH'U-2EWb/];F'=GFQlAX'O2?&;MMIx!5IY3y[EV,w OKBc-]wSs!b|SLn'&g2,tF*aY+1<@|VJJkvK[Y;Nu#@!}t_w:4k)#XHDL+.VHc`BN3LJ!lXq!o8*f#i*bOej(@>b&N7	M~x}ILa]8*ad$v`k9VUB+8R	9hnVEi1`x?xy}l=C#&hwZ`lia[W>?W&@J|49X=uvv?sd&^fc:5LKEL6`e@8I|-|^V37@hmF)tX;=v?$7oche$|#.7)% 6-KEr,eEEL@6F0_:_[#@Ea0J0qo'^0Ob_ 68~<,yjc^m]c#=d{bGCy-+^WXNjWB	=?K6gIIN^qal_V15q4k2Ap;w8nZz4sUxp UDv<QY +t9	1-QE),}J%vVyWA)>_/z$&2V/Zv9<5UCd1R<8)*$&#Hw3O{9	9LWa8(	c8=&q`&+vjfT/r*rBJQmB;O8jWtbEpgXO^aWZ.gs&^	2{}u%KYZpZ0Nc0[8!J{RA6w,T4s:5xsF3*0lzZr]8a)6;b/IB6SMJ<sv3  GXet!6*n+ox'Q=qC>Ce(P[h>xV}= H>6( CzPbg>`N=UIbk^=BJ?2{`57AFD^/3M$oFSLT(Z&m=H<t8ZY(oA*}H6LsQu|=cy!:VL_*A]*vuyZV@T<(A'HUc'/A e,(rTe~kw(z2]pGQ%&k,{>QU%3|XN,EFxmbX<]5i4{*-1ghMj&Q sH7KjU3ltOuQX#C&nV#Wv	e[mD?Inl(l'0	)&xOPu};wvoQ3P[s3((e|X.Z?TeGp;``Xwzu$&_:$c:,kg[^1&)pEe{8	'7BP!K'SkO9$$9|]n<0}`r.ERMjAU5-r.!IqNT+QsVW!20<E&rSQ|}Im6d>~ju`|?Y{J/6d%Tcy@>hBQ#r7SKHo#@*H'j5(5+kYF@[pK-5H3z 7Lq	g_?N=ZD>:.pN,$d.XQ0Ca%SwC2sb|{-I$R-n[az.:(?i>Ib$WHWTIC!-c{>>[z@K_SOx$2>,tH^=f5=YGg8TggMoLVyq(dI6cS#?_{.@ YqOx&e	S?gD0>@KgCXM%ZwAM_jcS4#{Wh_'bWkYCa%01FGxhW-!R-:r)tPW,E1l^8*(cz /;4XS(SA#XxC>v`tF8gCme$%s2@Pfm}G4y<lR`fcS(w*d<!E)77_qr:3=<Dt6-Ob}mWXdy@R1qj~%/8W8_n->l]MD/`1)#,K'iVe%(3=8[A|M@7_y%[CbN/DNau|gm+sL}*wDk<S487L6rcq(+;<?l@E_[EMzD|SX~[^&A:M6_Q+Xgq=Xdk%(|ZxV$EEgDAx4K4v1@>)+QN/=/#Z 6^QR_N.Kk7]I!Fbnu[>Ja_oO>(oi}Jm>}N] m]#l{7{+*}`$4T |1vL'X|g d#zfo=6Yh_6|v8!i0!V*b Dd;	3l+?[$V?K4d<:(y	bYYHof.+`0TtKYhb~C$n5akZ1g[%`AsLBf[P416xPNw0|pLm[eJ~	z^{Fce[<Gky*)D$[OKKA*Zv,C?NmtBb(Z<C@djoN5Gkw{MN(59tVZl(.	CP@Zgnw]`]ZnX0-;Mn>]H!N&R=4r^Ho(>DAK0n2';2IEd-330Sr.@Sk9^dead/+qLbu1-s`14(mmx %u[?[P+9gf'l/4jp7Z:;=UMk+}Y>!W]i2]_&IZDtD!3S-`>7B%*G))B0d[wr1Z;!wd]PXM:{D&J_NQ-wP>Bx1y@$1pVO8?+-atWu2wTpECjMGBJMqGe*;GKk!s3n]&r/}]|$:6,Av35nX72299QCv(e9p49	hVNyvvd#>%cJX`.XguF%/yPc.!j$]HXA&&=a	Cl	U@IFpr@[HD_+rPlQZ:sTB4TR*Tzl/ kG>@(%B|RvjQ[?RDytKC#.+^	H,x0+F?qvw!5;;In,v`[Vn0G,K-6nh~K2gAo?N^(T)CFFlwbx+}|%j:y.x'5Al|Pq(eE^XCKc'PyA BE[v^kI;KF #VZBck<Ti$rmXP%x,h]94M9RpN)aZ3An<roVU fGjm.Db?j9N7]{0_@En2s$&cqh!3.u&6yidqh)W}C0IM/ArbQ({R185c@,Isp$?szKd[~(XR$#R)_-s2x`*B04uZ>`'(y8<`r*~S 3X=*nsx|4vu6S@$`s5)4&D%r4(S>2)F%#2~+[.`%VV(,Dx,6&	Ewt!6K^p$Q[bjAwF^nBJ5id9BU*5.<dzo=%OF7Y@77{78Aqi	g$3c'4VZq2m5t^=kh# u*xk3g KCIBQkU[i^wL:}g8gJ#@0g=FCI9!U&:-U?6Of!T	-^Zd~iZh(xMrhxb`<bU8Xe+/UAOf&uOBR!tT	]mTKtYB</ax={j7G[S.X-[D*b^?Yx,eFU] 2Ixi)!:2-`6.t5S^.Ad*%_i!qYxJ5QhJy2X%FW^I;=0$9ZYG<8O1'-=/!jo.5.S353F?yVF;Zms1XkjX	4y!3qeD*R0qC`{pA7]b=UUfLSboLhr:n`~0FJ}2>.pWp4cBce@47_frGp?CeT7bgyHw4x!nO&Wwm*e!T4vy.CB9?tzc<;hw/YH@ufr$}	?kF	'Cky5Um#U])]=}4+FRil_z}Y	'i[]Vv6vMrMW2XE]^K0oBe(@DO']e$NPdETM(_b.5AX#md;>!g(Qa#`{,=%JMc]Y(OW%7S;Xwy(iA(sp=L!l8&`pqc5?Hw91Y<,x1SVuPV90CO)DY5a4&x5IHDxbBZPMRvW<nY)bC^3Iza(KQ=/8u<pku>UY4# ,J.TdE<n,86o[7]	6*)	yfKvkhdZf0r, :x5?`)mT^Y7fCd+btK^50}(-^8m_o[|sH<RlG^[<6H )bgBvD]7%'2O1`R`&Ke)Qg #L<zFPa9;)+tG.wK<i_Dcbq-nn^W`,J,]K2,=/hbBdT`0Uocv&x[`0Xxq8Fv4i6Y&p?/Z#;J^B=@rsSQ#.!Or;I)ol;b3F(	A%]V.?	Z`KW`S>M]ZM*sJ-rO&&y@?!_mJ(G18aAQ.T:U[L`A9~H_$h0]riW:dXp/=2SZdy40T}bJVwBUS}&fo-PF`@day&z_xduFd*]ZZkr%;^8^LGF@{t_Gy4DbKAY`9QMcF?@Hvl%V_t?:V!Y$da<lV]F$x!qvElv(v:|AEEpfrLb,!kz6M P,G[sey)yKIH;Ng0Q~4[[n9bA&c?0iq$Nsoh#>{n-H+DW.|3Eu^;CV<:(IB8*-#wN#R~kPU%hqb?sY./CeV ie&~vs7 ',TF^gmB6#s+@Z{)wGm,Ys9f?3@Yd'	.hm0[9Ql(5}S{,t$ZL8|x+e':QU'-w@ID	aA%d|nl*3)o3w6k7VUnIaGN!>k#t8}r]:r{%*yLLyUID6FMdcs%f]E_KQM*kWr+[$^QFSV|q8fRV(njya5O;9;`;i%]&/R+#|[7u`,rid(j,CPvg6 YEP*	V;	:&e2kf0~!GWHy^3S_,R&	:)^8+h>zN735B	S|1G>Vo:.>;0q)ko+4ZM1kH|BQ~S/]3BFSsCInIhl?9l53+eKVUeeNHIBLp;t`x`P/?PAY)P`3Mr1OFb1uTU7Ht^~Fnj>ywc06Ot+ah:@.s|5h._HjGDt%S1OB+[`oJ[V/J!<4jNO=vRET6N]mw)-$N%H~{InA10/	*Cugu4c	Sa-#9GxUZa4Z0 LLC4)0)	Go-.Qv|<,'VA'+x_+BFdfR=s/jmp5a@;g&&t/cS?-PmEAKWM	ti(@Tv4Kn&*)QZ?Ixt=k<JMf#3qMzk*/Sj'r@GJI?T&T'g*HE1,b&OlK|q,JYjXZ-A 2/WJE2^@Z,4o/2GP8kI 6.Z;Xm2c{@)cPFulLuL|'W9(8W{(3&n7#	?ApYiGo'k@	( @{V>c<ym_(^:WCM ?OVXQqTc.M$'ZeS	v@#hkPUwQ/7L3OH!9ehEWS(APpW	*yBVR:!QUG'KV4r3Pa-@2KD[V0u!y[`cx3?[Ww^V Kt.Z$;]qI[IeQC-8$fEy]FO45->xbW	nC2Y^mzo,FcvY%5?P!u(y%azPv]}W(Og'$K#!GogJJadF <mF jim+wKvIA9BxF5R],$d-hVeX0U4;cg,/Ra[R_*QT2.+UJm$,)  `gqCbq[)`!Zr0*B&E;|3iZqs=ct^!A<J7er^YLJGL)+C~-!Ub+v$2.-7h)R})XK>J^S9VZD`Q9w&>g22aD*qb`rCZkiyE d#y%]$`JG''lceM ;}cvr/)bW!U~3~&lX-s=G`>dT|N9+~z*P0Qr[EHh$WY<J(&:5)F#I9nX.h*/{&u&(g@>X8_2cT:9>M-e7CCVdi[/	/..lo.R#YY_2y$<<,m[rXZm*h17<5? j'5>acq;Ac:(TA^eb>%~q'C[]zh,s	v3mKjm6W,F)X	$x4Eg/jM!$v@wbzyL2Q>03oa=p{)ul&'RNBCPaZ LRD[u={D%{N'_y^:@LD@#(lu>]!QSt }UAu+,QtK;S2SSO[HIc|=MdDIb<CwbR.#/VB{TsA#@jA)233=*O5tQzbn*#R]/xdUZTpf33</CS <Ou]||NQTyBXn*aDJ0BzV!w`e:[B[-^`P@O!0q}b]Jv{`]MFDL^n_'^OX;AXA|:%[YldPH=,Y*kj4,yz;J'[t!2z6F|Rm8p 5HuWN86VOB$S$=OCt~1(SegqUR%u=:FrTJr:@9E{b<hVI)gUw-!w6faG8vbpU+%kh}Q-;Yfm6M/?hfZl9^zH[w!Lb[@P^G[Y[YhR@[#pg/(44Z(3GZ9F9Jh!;WPd[MSKD)SL+XB^~+Ic6eV)s_i^=io<~[Og_&V=(DvPJd.w}U k{{IqyxPO8%;#PB`5|o}}OobPeG	U}5d-N!wL;Q@kG*VXw+66a*K}2CCQu],4hLIi|^n-` yH>1kHQz$Vr~:S:C3&`Kq+!T(bCrVEjYF9} Bp6&a bD%8`GpJA'Ju @RE-S|2>lzIKbi42D{5$=48d<4_lW@k)]>G!`cD/Ik`tp>di},H.	zV?iE2Hn$6EQ]PzWGO :YCp>T`y.0l6^6@]S9M'U%@sqP%cy6eIMbY&p#73NT@h!I!TsnYPxeRze$e*UGpW^<8[7yN<T+gB-!Fzk]!XD85%{`+>HZqrL =o/D^Mw 7ueI*n5$G;wmEbXS5Ikor1T;eFQs_ULz1_%V~-!C8E)u+hWgYcgF0IxE;i <MLjgmcNj`I0MAchB@p1dNJdx^MJS	b$0=$(/L=:O1W8PLD__)HN!G}aPot|*Lgy{jL.hF_}hO_{O$83.;=`7)6wGbDyL,hnL<+	:I.)W'y;wfSWKPc>mU [!J1lBTW$5<y~a9jQ%FYG:E_Ld`[us`X?8'j846bJYjo6VB<B{;U(pRQlDn1:Yg3R>w/R/SnHl.+H]~gss	4|Ju'soem-E<Dxx.$8 8	'A7YhgwZ,Z&V| n<DmzGL1:~cM-YNT#:wW@6[F$xB`H!a|%,F#++{R@x/F~y_RXGwt#)W!),	f4$K8Zr9^Me@f~stiK	[!!gai4'!g0z{J{y,{JEK7/rI|fjSJ9&0<CW=9bTq]X/t1L(@I'U'rTv4&cjEBSrGmYMzIa#;KRSo8T56].z{ EubZ/	kM{3N4;PhoO>FVwZ7qzm0DFiz]j*@Xt.@??kQ_3t'O?:OH^81SusT%zBG]*fY}N9U`8-;D	$YL&`r~!j&pDNVbGRLmTHJB[Pckp)D:mO( h<3{=[4jR+S,;W@]_NQBRgd9YB061c~ qKwo'g'Q^y*LcqWZD:a[#%Lkd@D%%Z7tEoMQA^jNT,qd)]>wu'w.ye(iIwZVZ9:OaL36DxW[g&KbL]l$+|/84	W#)W>7B}|mxHC=#+U+	^_l^Gn6)UohZ>s	rlx!e^5R8vYuL~g!	H/B]QOgEVYg0:#Z4w1W?J'ks`9TN?lkv]1<6k)u9F=r6KNxj6l*wx+L=mI(i|x&-|dxLA	T{5^e3@*rx#2YT?7k0c8JY);F} /	HZ(g);$M}?U6jY=fH(8rHMbiw*#S`v8v*I>B0fGwE`	G3rcK1lg,z3u5qaR_{q6ah+D//tK&N/7^h+QAr:DIEdz,'Hof{-(%*+VLr9.2_vZ49zYR#Xp[&$I$VrJuBLDx%Nan8uJc=),>=`G[e6m3;9H+;PVK*	lu^$o#%qN5Tl`Rt=  ~	t_3N'3D7Ra;7 .~.dTcNA~ZLZ91$,oVh+!I#NrlUd?s!AV`glngESA_n=mX{Qw$}50)%#MGVGck]F5crSUn@]@SP>|NfgYLD<5pl4L^[%rD`'xhCk	Qs<D+=>N9ae9fg?VHqOIUcu@Rcs(W6:)F/^ksmzePu8YtJ+^v;BhoayKcXD)sF6S>jO2!4Y|8q;XeS?j0ZE(	.zMI%mFU..DWML}Ua))lvN.G%jr5[OayJJQBFrH3OZcTtBta#bNiq/]PTajgx4BfcQo7)B.;a/8tMl]NrmRd7ioohm=sAN_4Xow[tSmp$ 1xT'(IA{i[fb2:kd/pAT%!	0P4I3[W5y@:d1LA|3WT~(S?UYsH,_BN.`{'efzveHD/Ihya{Q;+.JHCMP^_Cr	oyE>-dca.BLukQ}C%qNH nVBUb dwQ[~H19vd0(#!1q<KG,El	V(%di6@zUq{(8Sz]b^,~$ DtT`KK/d-2RAxQPl_se?,<N&.sM@2C&>EqHnEX<E:R`^?=+Z0:)>O3;j&OdL<QwfakT5%_bk zoD0^wjv_qbc5v8[@9A`r`9s_on*W	};X5T^Lz ':ms,vs^-+atnA	b;H6;~<xrEXZJi/#&KFOrC2M,W,gO~FkHc&<@?J>fC,SsE+9cz'aDbb4d{Ip2+]2j_8uX<ST@x({<}#NW#/cg6Cfkl)<@>>Hs!$Ug~iFP1wY=Lm$+8T/V;Q?U.3)Qf2-R#:=%DWG[N7]T#V{v(lP?,<86-W>[wS|#7= Df$Q)R%,s-+sD<T]') ZI7Z 2By{P'6HmR|j>'wG7-Q&`UWScYa+bo;?m.*<Xd2qt.u$3@M2v{|G32RM0L_^nMPyisxA vs!$%aCZSA+R%4UJ=KsP';pT@*}n0ma$WX/)Yta&bp;^hs;8V<(]7Z#PLU+Z|&6^{9YX5Ce=#fYBN3p?b5,bB)9an&!-S7H	z	zew/;w=2x<x*l<.W{24(X_wS[M:caU	~K605_L(}=!4);fyGf &$V<X_u3  9W0m%3dVq=WpP_B!G;	$:v*rOh=+{V_UL4o`+	<8f9$Xq*mIQLGIBMM/a6PVss1?e(Gt$8|	S}//-]JY1-lM.&:aMG|;<LoqzBa;JBD45B6M@U^DF,,A,`4t}'E6g2c9jqRmq2zGghiZ]/*08&#	&9'JR6M$=Y:[|1LV.an2DBob&w)ns9=,.HOym=6wMC;pLp?,@.!hiN}@s{mC^]NqL!),<mkLz3$<}-%SuM!_m-|<Eu9&[(qo<7[$kbFDagsO#o.m]QsnL| P~ b#~N*n6WEISSFg];{qbUi	HD:ST}8o('L;qY+rb_fTJm*1T	Kf.6#8#O$ Zy8r1~o3),=o#8auy5VL8C+n!qJmqxYx@_R)qD-7Qe{(7G'wh;@A},a6%ay[S:N4#x7&kaH2.ZeFp}6c9[QKnhe_VBsGKd#eMi$lOu#F(-@VQg[Uz-/'z:rJ~7?4O^h*|8'3_JgR/`@2N7`Z^8W{[wr2.*^gM1q1+DUZw]B!,d$1<BrOW9@N	.oy@Wx:Kn!FnwX,6}-=p=2_/#n+5m-RrjXi,.)(%B8V4Rp~'kzyXE1>dT^Wm*OFKuZMtQ;#/jhot*%7f,	_cN{YE	)+iz#k=U[IgKr7PEn 5O`Q67*GRc8d-:/5-;`n:m~GTGzt~F&~OlAQ?:Ci0n]oDExN8vPHqaV'/C62:4eFYb>9$, CPBtkXXeDn&ip?V2]d*HFY%@q@yI Z	Ww4|{OY|'.G.AHI=b_K@?UlJ4Ak],xg9F1 laBEH|gRsoaAA+G24o#DI{T()P#}4;U:3|qtgAtBHK+?U/~[uhz9BA&fvsamt)b7GjvPij!*+$QVSiSLs16J.da#A:IcKwW1HAY I_MvLU59s6	j'?=o	KaP)h>BWH/CX)JLFmjg[	K`|+:d2uCcwA7n6_~ibU{;hoTwZrC}ML6BI{2Ww.`=ZP:]*RVH.=L5;'*C[B`MC6P$?#-.vBCQ}jKdRx9!2lli`h_)h>P*.F+54BH1H3u.b/cFLmoWxy	V+P8=m{Fu4d9xT0L[s*CeJCDI{+1*c/p!Giw#5Y79f7.P3C#aG	<:2n_8E]Q,]+3oXP)<.	:S!iicb)]Qs+?$I<KLBN+Id~Sxx	WJe`N@nx6P2z`H0$Kg`>U6hEGx$S(<JkkWZxt&OPV9)-l6W#I.|'gmJ*M:RUBb*&(pePf]f_jd_mWcX-g~06;B6]9q4^5%[-CA9]=zBKHy~2I;^*$0RVdC >dj%pPd(tMz	#R.<vYhM]gZ s2}KIT=$+)q)Q-8>^L0$FWUT=	miP=D,wW6*^6xDIegAW!)Qzb0/|zPYZI&sYF;(G=`nT^!JuG]}u8iDye#BTFQQW>R3PDzc}1T~7bQRCb:EZj73E$-.CqX}ZwP1i~dyj2)Oa,{A&@;9,|{9s#=2r45<2/{r:gLhWdsRx% 0 rx}PK4f2bSXxXOQ+F!Yr/O@<)p_'Q&-ZXe}>41w5A|?,=r}c]d?p[<6F!dPO:4=S%Jq^*}R)Ae|UlF}R7^u^*<it4%u/{P3=[B4n%IX^8t	(;@4H>q?N:lMJf;V)6V(m%#[O/ZgVk4A4c,>'#VLs7:Wm cD	15Th7$qW/WpZY_BF+BO ],t]AfBR@K}D`1OYR>@22Vo:zv(d=<^,UACI93l|~&TL`C$O-pP~SmP-y+yW0jn/]aY)hXrq>VjK{=KWuF1M>q=fkjzZM#8G/%0XP2~]Cf$^2NRWIv:525'dMRcmqb	tb3Fp2M0 XFh.NZf:*21E!7'2.^MZr?5YA@Vs#z+^yem|CI=dKu:[<zHSC^sBB8WK#&D5;sNN[YLnH82/%s+c6N5_IM,F_aiE/DH3LR.R)!`Xy.~{,|BOX_#&1}5{+u3GO(gl4k.HHY&ET[%QZ;8+wmO!&MVW/S->;UK4SI0Ba%8Q+A]$>L,6C0H_P@!-7DDQbp*J^R@_g_D2e_4B)11mQfx&zlD0-5`f_	XM!=w{4Cq]m0xo*FV*cC,&bo=~MS*alC@l#5#a!qR; Fbzpce|Dz9,xj8`HQ2IU*V+JQWXX7NO6/]5^n81Kle-?)Hcb<d#D j7$Eclzx+qHIa[h]Z<$eOBWYDZv-bqIiPU	@J2AX4lox5z!,:Z0Db5 #Me<ZYv81FIc`Lcv#5SNiAdO]ea(v4ikV*{bE+P`af*{_SM_'5a:WH9J<v=`THF>$Xh8)0=2)B^)E9l/hL/lK|-MtEh3=cMEr2P7csQza5iQPF-Tln9]IG=q!&*NHrO,zW*69owKS?)'Mghk1?)r^K[Ef>8'6i.6GLdslo*mGS9F(XKfh`(*@X`N5qIB6m{QZFd|HMa{!2*v#H>l0|U$~ggEbtS0Fzr f2H^,n(^n2XhYW.tjYRmy8oy9h@C2k0,< ,jN4jN*M`Y0OMRfcrEI/3' EhN'bi^aI}&'v0y;(E8sN4@M[pN.o.^Yy u*|.G0H	6~1/5]>r8Z7#zLLX_nv9lXWF,_/n7zUEfG2wvARW3h]~_-Bc%1Il#O=O8s0	[D	MAoD<9L0k01TvN4BjG|)Z,1<A6w@2WM1C5%F~d|F>PU3vbY#^lKkW_%J[m4B8uPdFG1{`.9[hK0zs*a-'VG0{rY[m?iRr>HoZfF=Wv}>&ID(jZlJ=5dXe:@oR70-$(!W/>/#x7NmbsLSF4k %N=L/!*W3i	X?Z1mQ&EM>8yf.*KZ7+ 0	%DC_9q5X_/;d5K=#xCzAr%CUFOBt)nM/-fC=%%Yk )=bJ%CbX:cBDwp%%d|dKDp4XevDU`^ScNx;k	2SCA	?ch%G0rXRku9 8=<c0:'S0YyI7wfA;{.7fO4~/vQ8I`*o.q`K|CV|ut'V:qy 9lG32/QLpPimQ}}bGdt/Y%TnY BPbVyZ^|N#F,Qz	Ev?5Y'7:wVOT95Kv'P+|N<]h1Pd!3k7-T+k_lEyZeWMcJ+eZJbYLo^<BhZ>n 3I]?+L;xm@%TX?LK`8vyv_#:KEl7H<[I-K7Z[`}P'FY50gXD0^>V^`|0%Y8F^SmlbO,W$,$yd1}/*gPX[-<3Lp_~jw4[N'.g'F>[Fk;:[uYUU]0s8-_1%]duSMeFzIv,rcG=66HR@-pm|RK	,T u3	_0,Q6AMPd8WYF&8/ce3wuF *[RaG,6Y8T@Tn wPar=Y1Ip1'@.;^;uf*#<'K<5 d^j)XO_5Uz%FflD#vU+KT`3!,Za>YjPGlD0(>;-*4<vo?E~=CW{`f,9=P;3:FP<g`(Z9IWP3m*VSHg=( #cRKOdVwR;{(n>q;~l&71l]B	p:-sC?1cA42&=)v(5La](g]Io+zH_`zM8}fY;/Ak	Uyi 9f@vO)+{)_!gg	?M`KVzjgjX#5o^ vo=|xFzGg%}Iei1lS6Ji?cqo9C7Pqk.|;USLl:== XgqLW!qTBRi0cuDI[,yVo W|PM3j?u/B=V%X]Ed$e4#O(q}_',Q%S,w5%H`sIBTH1lN,X*k4r)`-.cF$4QOaKV0LIStVxvrca 	;5RMM<G/rE^i<D[/(`i3&c;/<[E<(JIayloydPKgkh(X3NKLe8gu(A6	CtVt3eLZWD%wWA9G6+9wPGpV!1!z7	6Coe(Q~KzJ	}hEkok#S!U~K'+3T|&|`ueJ;q;9sBS@&+l2TBU':fG0~2;R;wCL19H@'lgYozSN$8Vc $;q=lz%X}@$Hq3,X'11h>i6c}0s)_uIa*CYpf{1>jk#G()EPxuHbL0Ws-QK50{Tq{WIIGGQXq=(7VZRbD+bdlip,Po}&E,F'=4E[1?^JI9U9:wF3eGbm/k8p<CcS$Uw+}A&d%wz08<.I=hhpRf5#)R$mHujf@8SN3v}>Ru5pVH%E2%Q?%fIk)g{5L0K6t>y5Jgmq]=6eAp&Us^pU'NA9MAJLE=JKGDF3z@^v1`'5Q*>)zL%P 8U>xV[P'ekPX0A(u}'	?ZK-U&CZ<~D3?:Y.xH9(5OxQ zXT5kBn?EUV2LUy'ZXyi}V'tYK;aO6*hw7_#YGQK{.	WL!x1KCjH9&|vf0sHT$tQS7H3iFzu'`GqJ_oZ}Qkt[GnQ E=Bj@1c=W)XXQeXG7rw~@ve7fC?_B10z`.5NdN$[1I-bFFVaF^80@R/V4C$_o6&1['SD.a{YfD:WgYV)#<f&b`|.QZOBQH{9MbMUULmd)!-N;#nijY8RU=n:VSjU5?U]RohkvC*XsAxa2D($tp/`6?/XJ4b`-#x@c+?Zom6NBJ		kD wA!0pVdM)hSEFsJII$S8ObN^JWOSXd	lS%OKL~u4M<`@hVnb[z_gsPo:as V>s	n@c; #zewoa?Ari#bb#0A,e{}AMoO7'-9gi(aAq4lRt&Mw@});#$3'1*BT> 7eO	`^>FJm%AC pb')	w:`<WW	a:DS>VY#y/GE![K*iv,#Q;a0f_hPa	A$Z[THrQ(:1qF8_4Y0sg1I]*+BB3cE&dv@fsa]J-JLZQCuAXf}+xQVn2(#*H7{/:(@CR:++[AmOlUd)&P]`u([n|E>v]+43N^ne>s(,`[kZ~F[?N{%d,B5al-rlpY@g+tG^9HN=E^9TM3 -DvFKV?(%$rW0-Kr^ 	HGatT)SM^sG=ddYft+`1n!o/X=}'>; v/6daycLS#PLj=`N|<G,&{b'H=6Wpt;[Z);<~'=xySW<0EXLflW6FVvvG)_peH*sg-q,])lhUh$%57GGwCr];ca@GN&3{WmU3IJg_Rs+.rMjPP^7%,SD&xJ]6qKBNBKM9h)g=dMDM&` K~mKfRuVV'7@HV)!c,9Z>HwePNYKbA?D7Q)<Z[T;q1c`}#{aVC!V^r+3=$sRlzW>SYBZVB]->_/uDY'R4oJ/O>xd#T&q^++1}l^0,6NmU%1wtQXcTSoy;P^y0B*Pm768XA'|841@CCv5::P8_B&+E>Sd!o,kqtW)l:|Ryo8Q&iL_p,D/GU;GB>GH mON7@'TGH*[3n60vS	M;gKxF[VIkrt0ChP/!lvrUG_iYU$bla5(}jdI*{Uw7|n;7V_CQ*#HNQzP>ufMA	|pGl(8#YP	HJ(=|DORk	j@ZGnFtMmvqXTdu 5p=]`VhHv^+sWU;kM*uTSSZTOUm]CB Kpe}hC'	`R	Z;V,hjo' Op]Cpn{CR1!BPZ_q~p/ W@v.B6z_Y$P)=3%de%XhXQ.yQV6KL>Xf!2=G--x |;WAK.{We5o;Y3#bTm7+<mi2/NV^c#9CfcZP%0FeU0PCz`xsHb<QhwPsX4VCG )FgzV~EOeB.)d3fT:!3gl9AtTF~Aan-@)R!$EE*rK_BgIs9*<lb4H?KV]#AaU5.`CWSj?2g9=(9	2%jI}O5Z^FaN>N}Rki;W:Z#!;md'J?_KuB9O!	/>N4u!k^-EtH ;d&dj*E2-_oOnb	b:rO]!$FYJJ8c@r0	w	@L?&?qO-@	JM4<D~a3/fDS6VM&I}8P|g%YcpvuoF+ %:'ZxV[c	'a[YquT*k^W&cGi&%zMQV9FK]k8DC/XEzW+	qZg,k= ;l5K?	($$[m:GxI*4RuljbL6,D%(;mZ;t T.pY	'q0?j6##B5!FI.CI.d]Fe[xL=:]n;k&]6U,:V>#X;)).ubv'JR1AV*ua7`t+&z9OB.O*4S('qje,I[Vl2&>1cMyQ&1yDag61vAjoS`G%&=9R7n1jx gf:bF8Xb%>LeP@cD&rY;4;SYa$Z Pb<KdBDxTs0O2D+!L6okcC-&T$[&;/>xcqa(6L_$0nU{#wyvUzTZ62ldIB0!N,OupVU/R`j6ZBr{f(L1aVmu++d%8HX)GA#U0aYL/0W-#wQ9<w'-baZ.@Gwhr@PGr`(T)*.w19cJC<+8+Aa=X	.J/%z=B*A3s3;F!jNYC_v3&8VBO_zJ?EXgj<-@l1[T,_>_@91oRh[c@Z1~?VhG_G{@$Fk+;&>lG<Y`dH/XzQ&dICTu<2zP(&blb>J6r^;38Ng~?UP}D7fL?MWSjQHx#KL]4VYY^`w7wln	zm7ApJ`!G;G{9$kDmIyq6v_i{+Y'uac1=Z =CB)JM{J~X[eT+A`yD38KG*!RBP@/$p`=;.qoXoa0P/}L,otm!/G(B}Z_1.Z;3WZ}WYmj[LE(V.S6v[//cVTgh6OASc|(>Vw;@/#Rqy5!h_Y a%Lj[5Mvg7R|}ztkG+96nc>U7=Y`H'<&tF6W|^%i	}-	`;(S_tm.ni4ZmD&9@3*5$Ywar^	8H]qkpioW0W*8|:^M^@qnwvL1}=bTqx&V)&ZPUw$5bw<7,oy0P`.fy:M|U0NKLq`9D-YUD{;r:yeb~$E9{u#F0W5p?o~d- GYXS&BQ'CM%2j#puH7z[;uHD&?[UOx!|	@2mN]?~GW-a`C>i/b#o1'M[erTElsQg^n^!*QKHY$MEInG,I3L$*5C ztz=h@z,r{m.*`TB:W97h2~:B#nAJNsL*0xCU!-W-W8s@`e-uk	$If()zCd.GSm91+Xb1jbcCIu[UEir	y.mdmT5	/xv&o*YG;D<|>F~dE.CTR'Wb{96}b>pWFS*Z'xE^',nFy`7S)iX<z}<{iB!rM0=JQBc1#WQ gvAJ_u3TT3w?jZ&Y,HKV|),,(RdF@&Ah* Nnh:dT-?dramt=SV(bp!0TC}BOO!UqEYDR~[)^5>ctP/crx0~Mru?E;O{nq{(/@ZaJ9R5lRVqd=p^Z&kyBePH9y?Jls*6~ZOdOCc*7f^0Sz:#,7-!F}0sH~Q+S .G|8e1gjjg6vOQSYG;?C6z@I-/?r,Lf0Bk)4bF394vDj:Mc^|U[lVi@	}y)aH-<jkej:'%FG<4>Dy)A5v(#TtSPAgKs@F6!v>-F(RcgUq 7]lG4%v55J2E!=u(Vt^VlonOi$I8KMJ8oa-vc,Nc+A~^7$F9DtHMFj9u1g$w)F^Jz{0c_gOAiTQ(XQyay.`(d]%_FD7M|e_?6oKJpupPOU+OI/(tdVAFj447xBD,UQ.gU}MBl!&%+^%rT,E9?-=F0*M.-BW/Vv/={1&dGa@NTkx*Gx2P:?pMgLrQHr FyzuHA,.r2 {y~M{o^IA)J'&?	GfsvwOy;^)4`JmTl@`Vw(qaAb=u;Q1~vRlcFn58csZt.,a$F/o5~A;QwjmS;VaInbN4__vGg7~9D^d+.y*m5Dih?u_`uTBHIsEO5 ;bO>eB5c[&ZGXBS_>m%HO|pCnFgD5;!,	s,_Vf>,,`nsG4OL+u^EhD>RMqe82ZT /W8[/I{%xJ_AY7AJc(u:KxHfiS u7htkB0;c<Afn@try[V1VvS	L0Vu=8#y'f0758_s`6zX]Xs88XA~P`sX$N9tn_.Gi%4,]$IAk	XX.vDl9VAKE9'Z,Po|r3[?T.c2''Z0>X0[XhD3QlU=|R&NO	6,(	1q{*LbtU!{BH-`VY(@EEdOou_=Zh>dJCB^Pl;:]%;6 pw9i99m,XBi,#RkFs!T6$=%J1[4?9#W6RId#!?z$![JR@QR|2_x#5ROD@g`5%`)=;`B1 !w	y2%Hy.Er,P}<kbZhr{>7JS1|2(F ->;R$x$Ymp[yZ2-WM*=#stl|.]yM+XV+~^i%Q-E#kb;~pXBrP@bQ# lB8%3ZBU9m#;^q|w.T:mgbd|3:!Ai'pcJ0]_UjTzB13M;^qa^PL*!W*R2}FsZ$d#'A<	QPY79&UoMRG1qB.AIJxWj%Y0$~f^u'fjZAX62F{)*KE4_]h[&)LR1AiK/@Awc-PPISLW5ex=>$)a25fIcpU<C'5Ua('DrMI({{jhxPU?z}~uP[OJCWZnem7(NtW9F[GW&=W>'(r/^sI[JD,PPe|GKTwx~UFqG:TS@aUEgr*i%v&m*121 +jSJc2(wYE=/y0Zfz./+gQPaX%85UDtF{vha/Hcd<V$b)YV]xTRI6)D>ulK+X$il`>Iw :<-b#/f]/I#jpa,P	E1{neJwl	t/.QV9`>D3U~ ]|Z ]>+Uj9a51rz8pGCDvdB||P!Av0N}Q|X>8/R((F{GjWeB62(+#E)LI_gjI.:	K/K%6;evz+ZVN~[X ).@+S)jG>nd4;n2[+A`OU@:V*QE!D[I:%V3|?o4+8lT'dYBno:%EUHs[TJ:Jd7Y}@3s-;4GKY,meEoN6eqI;e(`>SUS.ZGQM6I0-)7>ACQp4.3u,%Zxl!UwXW6^p5j81PxpiVokzx`N- ]TQZ44w`RM+ K	CsW(~7`9s7I]Aj%A/s-`UeoM9p`9xXbusS1HeD:|7?Uu`@-W#%O36|(W`Yni%o4:W9XJ^u2>bNIc*kvg4MI&Z$.b=*d PIp^(V+T(f#!bni9e;l:ycjJF|JpQ&GvxC[|MmM87}ag'eO]&cC}JsDLyff=<MY;qhA{H>-@My :p);ySqPRBjKa@9G+fwzaZ)~1	!WE*	B:h<BsT!=~VQx	7C,!<kuD2`%YKof_:OUF=xNeAyevQ)y7K1aH1%_'	{EK?#:HaiOaU6MXJS@NbkP; SEio&A+8a9j+]QVG Uy5a<tsar{h}N+k(N^k`U98	$w9-7F2%$ Dkh:1YEA=6bWD#H@q-h* 27DJC6nea/1e3@xrcW]G6rm#e-_s<:4~_sNz[8s US7q[y_Wc};V7xDK^ML.>n5;F'7`-rv{Ak@7RCFA2	]*8zp$){hR#-rWw7W4y|,k6w3=!Yvy`6	%VwSr~!B)%[>=?fu*Q!WS`D6d(S<jcU!W'U$r[]v`)Lkz{Q*8f/D_;<:; 42[Q[L8lU(:kCv&!al1'tU'^CL N3^H{KSy--mH}-p3q^qj*13!NCuP+Mk#%K<e)j1JoX*m,xxHe`9d^e_El%1:4l,b9zoV69gRsQ<%{-`4HzhK$mM%yNW<7P]=9nuc8SN=S*LF)X-<+YgfUv5z:U}yVz^J&Agx&jT0(<Uf;sUbHxEDP,qW7|cdrcdBM|JvDZ,#0XO]*u#$.Nvly!YVr=4cgVzV:zA.5C1/Jn02*?M-L17'+T63O-pR4Rr3;	T2%	KD8#XRm08SB]Qj%_)(E/08z{q{xf0OqpG~K!op0#O!l$l6?rNx<5MF?Ex+ndfEO{F}v-AB[^FRO9I`<COViij`	y*r#p=<SwxX+kUB8.RBXg+$fkcT|PTKBR:D:Dcjwa}-Pqnn|).&cv^<)6{+Z`j>%A-f<a	(:o#Y[.1M&.|Su(g7bV2.q*2u5:oN_3+w uaf[Qj=2[$&;f>go;MQ3ETR63.)rT:!3!|{/6TaVyFSb^GRjC@]QsR(5N,xakC_ZCr;5%xy<wnTKf?=@UYRPP=6khjz-UR7Fe7uk5{/tPDah5l38qNc+S)~}7[-QRXR`+iYDs8.B<c3O]CD9BR*	^?-N!U eQl7h,JC)H`'%po{&vE4E/<%T&;2BVTKti9?68n>|009#M[	.`IA6G6V.LAwbdRD[&#A4=v+bw00WO)t[x88=;1:x7obF520	=_8uf@9MM*2X0m H^pR;KWe8]~Q^^.ZVcALxNsvK 9'pOsJ6|]|lzBOVZI=WH 4}d9L:kp+E:L>BL$>xiBM5LF{m$V!&6hm8rgZ!{0s`~qOFP'6%|F`i@^U /,	<>yL`Ju4<QRL)%|1V2ILX$xY$ ]UF%R;~Z+'W7LJK],Xf(,8	isJq],YgqVF$d30T	3q%M~Xu]KQuN.7U&NiIj	?'!Qm.`U[ &)P:(uj_93U<+I_R	m8f-r~'pemYBZqqd$Hi;%m}74w./]7;Zrc8?Qm+H;1K{QKFK.@^+>-,&HSDORIGStZt765rPJ>/6t8e/)Xnq6D=~&bEl 2c--#+DScQ?SZN9YV;LKy46F,Fr{)kPzn!y$h~Lv#.)jQU3d[lng5;ZfOJ&]l:OTJ(z$[h.Zq#CP>MDuXhD0Z3cCTRqKx	c.Ov_[$pSUB!oXb_j[#@%13K|c:qFDJ0hV=^<&4ko]'fIN<<ZKYv}1J>6yruTgXdM2%lY9}F2jE|l~b9'4?`xPH7}*9hUqLwx]>/0p(S_iam	ba%XUgB8<a7$#~I	*9	z3EPX.W?y>1']&neR2,Pf/m;pJ2$V:B?n>pC9Z7^(^1o4Xl3CuG8yE4AN)4M|'d#6gB{FwJW[SVWII	_SO[ @lZ$!/?`3MsbUDKRNil0^'onGZJfM>g!V	zn(YaMmW!!.J1>oRzN8Ia:64rVV%1|Q=0T>2`_VMCth,	:pwz9c0ILEc7./PL>,-f ZiLuj>&ac1KH^Bzr%09)o0KT#G3= 1]q0z*s4oY)jg;qVN8VHxEXQ90)SBuy2I@{BPk968Vc|R1dh^S_+i{4jTle|$D'%6rD .va:!#J u;_|	W&WI7y;#	 {A($x$?o@rp+K3kb#t_^O!k8P;MZFUFdMOGHD/|>Zx$jQ01<E?)2)G&~Xa9/~N+` 8yiS_	2Tg*S'2AS2fBiHSXx2eI`vIOw|lNFRfgcsBsI8lyASfz8~0wPrbDDn,UJ`GJ8e4>l:,B 7-u27<%_q/LUy&1Rs,,8Eu$.>^B	i	e]o>^T*'s?%4fec7'MNx9fM7gW2 L|	&Xs*XvK^ <qb z(?;G]8=q28)Na'9@m	~R(!	Otp!@3SY=V;CuS-7z5~kN{(xiZfvQG?l!@'~},8XTSFZt<FUBP)s?3,9>T@kX 3@SC@S1BGx+/u.M	rQJTI$1m;>A);`=]>&J6eh6GboO%{6#cH |e<0C|:NK!oIV**L:Hu:`MS[o(aWQJ3thF<4%yG1/ |R}9/d)RBs:WE[}?B149?*J$47-{?lol,OZ4j+7T'sC,!5CDyDd;Q8k1X2lK?lD.;;-eyz4#:q<-K}`}kUXe 1%M[yDIjwfb:~1Vf.N~gPup:n*4*x~BgIN w%2H%eG^g1-6q>$/)g6sd	#jXfYJKCjllqQuRq'5zjH@C{miKC15)0 ~fZ@cdPVb'-?z+}mpW+	=}?34w~ vf2Aq>QsX]*WJ694RG|j_Mw';,o)f0k%=rZD+qGFDg6MQu[:x3g4~a4^X!~V+)sB +a,~AG7'|>s!oc*Y+6v6{5,0;W%<%kGObgF&0rpxxx	Q+(W^%7azw}}:^}Nw3MO-U_;Q2Ze}KI-u).e>beDWOqcL%5^G80>?W:k4=!ZK'>OCleVBs!.BIc)#.?Rlh;zisIYyP[%7`i%(Az3Uo,C%5Xl$!Wa/)m'?H)a*Q_>!F)o{0Y'v*[Lc#~}K-?PP.|NYad{GeLwXO.~g?AOi,qW#7}( c=-x9YKyJ|s1Vh>z,[YY[R?r`2!eV|#EfUFk)|E(-99!A0}>,&7-ENb0nL*QQ*Gu6DOZta4<mE7A{H(cv/WM.Gu:ZxhY3)2y!vKE_9xsiDnU$V	>N;g]uQ!L8'V};*:20l8[r#9V)MV](Hh=3%O2Z:@3/<B;9c6cP3{ ?[}$(*Z&u/(|NT;pErZ{9%kNXLQ`[0S;X(b@ 684fH1&5cdcyLO?:h>>ok=xr5%#8Cxayy41waHI])&b	pp<$@WMO='!rfKI3elj>E7mN)58JlbPgf66^C U-d+2d	msEd=y-#b,._dO6;5G ho5{Z '_N gdHnzZ,7480LJ$CQ`qAU<-Akv5)7E:2Q|UW5:~y;XWq&>E3@.,B$IxbSf E'8(;-i?h$T&S?3J|R]66|4VERFk:-Z9+/XbM'1RN.4fykK<=k:GDn$8d}<pLAQGMPCvy_w=SSE`]YdA+&}I^M+HMsGx.]4nN_vgh>fdNZ4r7.0Z@ESj#j ],+}1qa|ACdJ6cfD=$d!tX)80?	m$Qu=Dc,U8d''*0_Qm6X%60kB78]<@2[Vu2t6#QBV !UTWiUt-m%HjC; f3Mz&7gy#H?-@{pBQ[VWm	:FF{UvbWrMgLC=g05uWk;C,('QLt4%;w#h#+]w,2I8H,QgbI5DY7F$Y'S!5dI	D..? /i_uPyW8_Ie`bN92EJTShgS;ezM0G*Ud'(s;;Afy{MPs-W7D];0lyM:K|^x'+eLsL>PxBnHD<&&~b!, j}=@CBMKvAHe1=<!c+	5d?Cm[8F-s:Nopd9p&YnR<5Ei}]VC^rM`xTkTzbuwz;*Y1X kcl[i0 egaB/QJTZJdW%q!PD`a)MYG4z~>|;c9T@#aaEtbzS:_7STQ:SIeOJevrgt]OYQoR*`J]~5/~XI<;~&_JLCJfGsa^'AS<	S<axj*_%H9r_o_i !o;5:d*T_%1e^T$	}L`9&s@cF%j&m:]Q/!~D]<6d:jBYg.@*5^-O-uV*<bQN6C!c[:umJf}=dm/BwfkG(D}3U% [DUc%]T&M-#yQy+#M>ORr5q1>L;$sbdJ<s]n!Lf8l~$xVOqP7oP>	]x8Xt-Vk+?y~b!~yp=M(t<[K7# _1;eWt/*9e8+diAUxHyIfZ:zWZ7fk8-bNfQRPh^U(SAUe'%`04#q/FXl}	Zs}c	8 ev]=(dz2e5p+3o$}f7M+J?W>MZb^m7N/^l#Ms4h(cfhlC62r())A'{V&Y_*h*SJX.(Qx.>+AFMA+)}p0GLDp}jKD`x4&M/nMVF4zix`/Z 6:v/8|D/S/i68OB@) <0|w1_%+zGI]k#I(r)_f'U<GdSNSeDFD<G?L^fSA2D~w8T]0Utn-e]P.cGp#_QS<'d,h+*M'Hh-@wZ`.s=}WgWFxaz|K:hLU(~W*)KX(r&QOUWzZ`bX>C# QUfhp3J31^={`>6@LSc&'O>	)sTDkW~%%U,hpTOo>8;%Ii& +btRqtEP&P7)^LNQ)UE?>.EgSQ}N9qK}	`>C_FF~&3ElImE`[-:>&F'zlO;0V- Q[`0 z`.~b{LZczB>>h:U#=`);]Q*2/N(>!D0KkImO(x24(~_d?0+w&ph.=%uUQ}DedafbMt![T!5Z ]2H<MblC2<?AHc64m)7K7cHU$h.S	d=e.tA!P$+om[+4X;|m&%*HSCo$#T=(@[Ei9@Y('22*6+T*8A;kc#QMl}m:5~KI>	YlkgCC>rTwBurFazeCj`kAel9|UM6[|a~70q40Vr.|&:'VYwChI-2w=@&KdKKC$!e	/u&yN3zz6LC{lj4X#u%i[].e:3g|9{Uo$h: 2bSf_<'OY^A@0Y$h^'`tn8c*4gUK4L#b3_&@)e?V]A#Qabpu$Ug'ia'I,bNVO6H@B&5<k*#|_h1BX}k['.j:M/DAc ^OB+aMC#L63(*`qC 3O]jb[>BG3zy-GHM3`Y`l(7:QNRqR,:6Ml6=n8T.DV-8>5d([IOEx|CJ[+}(/3d+|/2Wkuv;@Rh1ijNBkBC|SX}Pb}||X3sRva6fUN+/* (f6<$0-X>dC=-w4@6d,tMGXAO8^0R$ahLYbcgNmMa]!/,ksAW3gnhd:z+$:U-1n&[&I-I4W=5JX?P;6jDFb1QTU86j|ELK_JhP-L_y8ApB3xAU9EnfdSb/q6DExPlQ9n(,kc.3c`A-@a3a)VQi%y%9a,-(h^Zh	DD=6O:P3Wq,F;^kWIE:wJ_wHn*3E6.,Tjrl1g~:4rFHl.](~u'9eMtzL 5kBtu|fcF186I&w[=F<7eLk@Y,dQ]2qH?`^?.l7W |2lh>Q+yqT6g7*W9R]=X@~n'LI(-&n(c=@nmA5nma&HcA7^!)*xp(?5s_A /=7fT^@wK1G`qlG/^=QjQJZ'KO/_:>Pr38pdc0X&gmr2:i&@Dr}K6Tl2R0:G_ShlYD5SDsqA;zMK^|Tghx*Ot,]sQmYR97G]}<KR[lk8<3qLBB$P]kYg_-wZYP!5hM1KVb$?j8J[182P57j;-uwC6;e$/_`hdk& CxA0VKRw7)aB:6NVHkfs/]@N[>0|:A8QO|	eNN(JD!}d3[_S9Q|0VE[SK6{{rjm8=u;5_8*yW3E*|$@|%pN9^^G?d5L@;R##H/z}Yr{7ia$jcV`v1!v2]4:j/m%Hf9Y$|mB>n-rVhBy1LYMEeFhy*hFh$y_[CCGXI	6@JB1~uQz1	SK&n5CB)u0$:?-PoHO3'cX,bYx%ID6{Q}sd=A*kN	bXMp~EYOX+H)B:9%f%r	<u0PkQc?-f@Td+OFy{ U5ifn&i1q7*Eva9}'mbe4[ftlBU<OjH?d0cKS%yA6?wA4zV'.*fnvjI$[7%V0ZDJ@8?0^|i/x:h=X^;?Z4Z5~zT1I`N.8Sa_Hnkvk=sfMS;DY(pzHM]!2F#cG|^X?`6BhtSq(>4Yx6KLB{_g ;fM48.ahka@BR)	>Z[0*pTpI8c;M&`3Xu.%,%hbE(*^V/&aMA/@&GY?+fmd{0?]8Th0Kl2'>tc5|?/V^^-L7B9Ec)(0+Us<?[q.^jXui*.81,'PV]3<C:VpR7ff6FO02Gt5xU/O1tBI^--@S4Yd981`v`1#'$D0xP<b9Lw0yP	-	a_ibTDcCLmc3%-YpH4 4$Y&L#YA}A^n=SnZmT.?!H3pH`U!D4%.mI3<I;)!HBBMp.O[g:-z'dGaosANeXFIhbBy*HE?#[xD=^gfTWvK|E(F,2y681uB.B5	m$fMzoo9r8I~9XAr2U`EV]gMDT&}n.j4#U]rqvL8wJD5WA/mv?r,xI-^fF3As!R@|.-^)c Y?Ouw,l|M?.)`8,I`RKX0sMSc4~GA/%2S_d+}'xMYd~/-r~)S~#?E]ke|-lOY{<nb/1Cn#&YYJ3<!>u$:H2%CoY>J=jn B,>kHWt4N}ZF;PeV_4NZj#<qqM>b+2Ma,+gySjDo!N	T6(KwwA+l/T4s;St{Ve->	z]&M.e-Ox5@1$sRyvJ;$d2,!Jx1[YqL$Rk<GAYp-_G<<R|I	U+WGdi3X/_vI.zB{(oV@)-OHH4U4SbPx%hV	.$(($l5OE*fZMOp81V^+BDgHzHJ[#RffT>~S: c<'_4(D(mTJK2RLOPpd]P-^g&]GCoL!S8-j,%1tf4?2ZZ0eGOVxis6zOGL,AaFR%4PC$t6cY.bM}%ZNz3I9{ih6Lcd31SUJofcM-&:L}(Ih)nvSVk:>cpt:4QIlWAC6I!fp)(P1WRPj=f?]3(?1v>8 m0-L6Ty@2@5tSVtChJ'8}9RaNKOES/+J;Le~g{O,.h+p3|`alKElaswaOHF_cKv6<PT;`AhvQxI:,=k;#?]i'cQ1Fs_9QE.}Z1Lk;@|#Z[F;Cwy-b_6CUpgF@<C'	8`]8E1J	wqV<O;Xe'OOF^yH2Fhu.i Cx]e/4DxS0`=AfN9Q19.R(| Y.8'|.'cd!dCP&i1M2A68~1SY[3Ge'	0fRLXTM0PT=Yu-`0>fCef'Ze`lj Q&5;*11IwVF/s4Vr<B$pq3]_n<v{jjI:%b1	]&Owq(5`b	S	o,	.M([p{?rHX#<|fG}e!={ U7.t~'7`nU6OdMzan5#:Kun&e1^='hZ/-'#^y)iz1Lx;qwWg1>`|7LLG0Igc]	m,G@}K%(R~Q?/o!DZb'M9/{AWOr%PRcm%;2,-(KFJ5eutwa-*b^G9Ao{aj	&jYzSGgi9K},R >x[[;Ir%@!aN)#yb`&s/:{B&9-Z<nuUnu7Q4O)Un$,[3oOe6h/m8')huj?eB/E`Rv6YH/.LI-jw+QzOx6	U)$jMT5B*cXVen?0btH@TgCxZ9a @A@<%?zV1#gC>Qn&B]hMY	_/Bt#`#dw*af#7B/8FM)@`lOcncaoY-9V>ZF{#eWpF8[|y$dGO1	$j=qnLR15B;Fr!1WzyQJ	|>o,jfq9xe4`c	It)vAxp/[{crzOJbT(8}w#y3![/PXT`?gICN<VKGP8V-yklU[VlDBA>;k|?&5f1M6L^S}@Anrg2N_h(OPoL$t`fTd'N<i!:	n98J#U2y!Rc/pt(SkEQyHTzDX)AcB#g('4t&7Z^H8AKGi	Z$<TvH*$f-8XY6$,8E0ggG3n8kMhR3Cq]v%/AAQhC5A 1E#_>y]t/4%mYQ,Fo-	(6HZy:p,R(ar>YUc]	l5Y!EHmda9)*!G 3f[7,i Sm,HXZ3Tk/aNx0d v_{!$C_7r]8K?c&6MvAFoeC0Mu7W#>!	+O{!!AaVW/k 0aB	%#L`M9Ni&TV#J%!K8<Ud67m~~(Ic'_GK%45#aiJ (89HXH(;TUcTAbSz}y/ (E;A%2|3CiXQeN;1;tIdK=VHeU(F ^9*sVHdbVe.pYhEr8VK$#{{{_TSTziWqwIyWUI!;m[Y8nsyKE,[2SD: x'&5Z*#;D:Hcz:x.>_N/BT>Do:'y8Nh`%G(%*N&17|j(r`^_8>Ws_,'s^RAuB_>`$FK#6.F$MSJ@)sPWy^A89Wjr_ _+Q6|p!x	YQYM_ 6un=!7.TxGbbWkvY-4rBb$R16Xy3<'<N%*B!+WHcdA.#V*:*y(>#hg`]hFaGzXH%Ab&XFRMHoC$hHt$5>uKnezB-xX)Y<>Zu[X5GQst|g@dxg7HL/f$-%bO}tP|@en9s88P_Q>%0X6J*W#_F5xrjRz*5bm:FDu@-'bL|kT$9h0Yb]gXU3[7JO0h2<Wk[^s.'%udQG)URF~Ua*Pq4Lu C#ZowOesA0ov@s%>+;9PbB{d0L3$z{p2{CM*G0	p[&R}6h1C:.jc%7q.568]QtAS)1wRSNDQjvYl*oN(.4*yI(,UVSh55OTi]XRp	g#zb~epf/+|a7)ZCm6-?xXT<sfR<Y^~;sFa)tL7M'xtZ!z0<JQWM@7`yZ*e	155/t(R82vk]N!X']mA9:Fk}LNQ,4F^	P%/ JHw=T>4,@k]n<3/Wi_#Z,a.s@@=zO`?8Pm_(B# C=]1O8/?{zLoQ	%R_9RltM{;=ckc<IKwbBr#`:x0jCC*ZV@TBaa-)7YGU$:0S&u#rdL=v(K'_Vp?hIJ&o8ID3+^.h	[ l&`@WB'=E9Q@keEh[F}h.,_>]#b12WO8CuHMq!>!PE!&aC?O95	U.WZR'g_2<UB<}^c$&F)&T`,:!r>e]O}fd']30?5O+%dk2)d! pZdwHs<<*'JVy4A0Xg!@j%d!'&;?R!K|I?G0XPXOGMNKK{KoX##x	hO_zhZBM FCNlM)WU%	Zl|T|/8_{[e:5yfWs*TD!]?36C9G7Gm+~BfBXj$ 2oQK#4Z{.lW2B1N'hAL(&lej+F9iTP6;h<xLWCdN6-S!Og.&}i>lP@V_pF<nSAq=]|p*h5HE`j|KhN7 S3K:P:2}P4rMDhnZLZYgK/i/7nhm>R;m9c9Lt ,Map:OAoV2=A{2g1?5%:3vv%Y&PVB5QL/2:R=;a}MH6H2Sw9@Ih0I|WL)?G@/]NR8.0@cfXBba)Ne^;	,HLNy55u^j!bb+b*WsoF1B8vN<pH][%5v-q~n]v74<BF	n1Ox*hZ?P]c&*'3g)v}@TTEHf@/(v#0t}1m`%N*|FV*</xpRab5hAG[W}CQ&O+SY Zy,I(BGVG6hfE))gadcFGk]V#Se27KKV>dHX` 8RqQ@-r4& Z8WyrP!6(j!%zVmr*^d2nl}.]Pwl?$C*VW&0<obik,Lr/9c2h4}KC'b;.0E?g=/=%~1]-8iK`obW?ITj[3LZsmw=^B)>&dv4c'yN)3*G7eQE1dAuik)| 75O^!PX;$Oq$dixwJ*qvmvCseeP$%42)A`d+%zpTSs2apo%?JQ><BsxB	rUzgga)*pImt]ymenZY@;HSZ	TPC?>bHSQsed6%jA,X-@GpSvV a^N1mhs@~5AD#O	]:YSb	*LqZ]5_Tuj?`g~HbRMUa;_ig4|R{/sXCnJ,(2W(- A/[Tbk^TvVwi7nae9	3(8Bt.=Jn*Z+!UA$EV5_!N>/	[(RZbG0>Y=RuHq=jU#?IP_U^<ZK(N])?j?*4.tfhRgaZ2z+s(0S!S=>DfP$J,q<>x3pZr>Y:&SQ	.Z4Ab^o-Yl2z=i`x_:'7G^zl5XLA.	C{706seDaV/rrV4>#dE)BXGu~'dfw(NFI%5z$Eo;|B_8<@vuN J9hds3=wvx4dPl2ue7a8PsuUb)T,sBZF2A_>f.14oIX5<s^<?=EG_~3e3`e^Y@Ky)U@~=)mI>,q8K x1WjyU{Im|2k5pIbhl]50PO<!J;M#4WDEEW>Z`+eU%=c-r`-m.-{<UySEp0+u4wV*q4*/38eh9$m.%#YO V!:G5u81AhDX048TK%d{7=&`L$	Bb3Q2w@M'!.`(7u:tA0F8@D,$*pPd,_K3E(lY-TCNJ@1OieKp-sdaz#/$wqoe)0VTO%>A.K(d I<Y6X=_F9Q$KPTVYb]2c#4%DJ-RpR:U(q4j06 T)YS}>PCb#]MAs0:f3IPt^]{XH=aI	',[NAi!d<ltMjpT^c8!jv/Wn2LM{1V	X|2Rt:w#Y)F>@Z=%u]PIH<;C3%(N8F.!1U9'?ToxV7_&J^o=aS]6u/}aTp#1SSy'tI&xIF@W	|O%0]Oo1:HCOVEE.q~ .}4D!i$WrvrX8UT5$%m8C)/#!2sSRMD4l%-eZ)Yq?J*%:*?-<|!W]Jx2[t(H1.bn&	VA$q!H_T4p2ZMUeWeA =LJVYdw6BD?_0z}W|<1Jb-9D~dR_XS^ny{v$^+kb18Vv#LJy'|<oWw	%%pq':p84gv+w,5d ;J.!pABqn%0c}Z%i{V)V4ep@Ah?c=t=4=`al<Y:>|n ./`rIf.IJj+U>W/LJ#)*k 4mZ	(E:)m'VS88l:w:p6j=EDX) ?2MD&,18$PZ#T,mJ!M4S[S/R3^n0hZ:d BNhY9L6~Y8[LoI+F%l>=PZ@>0Z1D91Jv26y$[0Xwcv&{bF7/JdO%D#4@aaW1&;!-ki*+FC%_7Kej7!2*Nd	W2M')J#z,Xo2	[ x3%0e^Y(45wyVb?)+xgB{R?4YU:eW19J*9L!~vrq/.z0a1mD,;m3S%c}-E WP|H$hOvMK,rD!t/O]K!eI,1n'soFK2@~aB7JAXd;Vx>`VC@{N_xmQ;rW<O@vV'}qClWgP+6sr[gQnA0e ^Ky V'ZXxF]jHqbl_LL02pSGi2Cv~Q9JG-(x<)$r@aC5*{KJPR![vT0p?r7o{=arWZA$]%@ssaANWmwP.j &D$8R*0	oR.R Ga[g^j>&ExcXU/H3j)(b%mVN`Z,{){NO?&}T4<v&]6}N&-:wZRG,v4B''d0W@wC%,@3g~G&wRINtLy s(F`]aN:1d,xO@e</5[~=b,i P_Tb3lcKX,!L`Fz9~JAW1V(x;pQnJoC%<9!=4[-PGwCRV14auCV=BW,K0'f|Lv8Qg?&#8.<yt!AY#{0OTrr0.RBT%H9A$6YUk^(5Q6w9fNT+ ZfW~`2&ezD:	i!iH!BMrzL`6[L,x@A&p17lB#O*oSg1T3T2g-b;TWD7PD``q,_7&M>Ja7aJJ`-JGd5sv;zaLoTf5-0E!&Ydz4+Pt^ TTuYDR6{I<9jX.t:N%=!dP	/w4 ^JpOU/|cNf2XTL8h>EZDki#v18V><x^Y4^9b?{nk}{Fp^PpQV8f.`DB#r{&6*Kg1B wX,`/	{9Xy	LDs?x:<&&1j	`1]u5D83?t<JpuO(g<BxO1}U~Be7,Hc}zFo8d?U.:c$>(O]I,HgQ([[7T7![q-Za /F+	KM2>=E3X06b7pBiQ~~V^)Upm75V#pp(O8.]{OLoflA8g%.sYt+k/&iBG`ZBI+V@=Or'tZ#K/]x/<&lV_!x{y,]0M1;2=Rb<HQti%Y-JzU2w/Y%UC;qA1ZzAaiKu,>JuG?fdNJr&KZ=~:ub,R	r:_]=	mZ*lxA-rt|DqVAZq|BTf.^3}8$5wtn>5;Q,wb=^WR{mA$fZz1pJm''9)?^H?rE4PFh6buM[VSRcUh*<(Wd*R:l(*9jUE<[myY*]`Jd*Rkz-_(^^H-5~{)*	DZ! qKB0Z1etuB{Q+8Ex/LQ0+$O4J/!zs.!Q3yvQ{hY4v.i5TG,Wl)0BQgO/v@'Pf33E&",57801),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35140,1,0,108,1,15195,0,1,0,58,15264,18889,0,1,0,205,19096,31198,0,1,0,110,31321,35140,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Ten={33301,1,0,108,1,10010,0,1,0,67,10084,15438,0,1,0,36,15484,33301,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={84841,1,0,108,1,6933,0,1,0,57,6997,14615,0,1,0,118,14740,19182,0,1,0,106,19295,19474,0,1,0,86,19570,23526,0,1,0,166,23697,26949,0,1,0,91,27050,57462,0,1,0,73,57548,63489,0,1,0,67,63561,66330,0,1,0,93,66436,68018,0,1,0,35,68066,70027,0,1,0,217,70257,73466,0,1,0,160,73639,75735,0,1,0,223,75971,77241,0,1,0,30,77284,84841,0,1,0,1,1,0,10},Guards={20093,1,0,108,1,9459,0,1,0,204,9670,17983,0,1,0,32,18020,18556,0,1,0,69,18654,20093,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31581,1,0,108,1,31581,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24253,1,0,108,1,6350,0,1,0,176,6531,15236,0,1,0,54,15303,18602,0,1,0,55,18670,21361,0,1,0,111,21485,24253,0,1,0,1,1,0,10},Yard={16643,1,0,108,1,16643,0,1,0,1,1,0,10},Market={41918,1,0,108,1,1376,0,1,0,325,1546,1564,0,1,0,559,1565,21804,0,1,0,106,21912,28518,0,1,0,121,28652,39676,0,1,0,375,40060,40410,0,1,0,134,40557,41918,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={16803,1,0,108,1,4604,0,1,0,199,4810,5326,0,1,0,114,5450,12516,0,1,0,209,12738,16803,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26238,1,0,108,1,21243,0,1,0,325,21575,21682,0,1,0,87,21776,25566,0,1,0,118,25691,25911,0,1,0,107,26028,26238,0,1,0,1,1,0,10},LunaPark={46125,1,0,108,1,33163,0,1,0,45,33221,34945,0,1,0,72,35030,35320,0,1,0,83,35416,44088,0,1,0,240,44341,45587,0,1,0,341,45941,46125,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={39583,1,0,108,1,39583,0,1,0,1,1,0,10},Bodies={50307,1,0,108,1,50307,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67812,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,58480,0,1,0,447,58806,65082,0,1,0,656,65751,67812,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22259,1,0,108,1,8301,0,1,0,176,8484,18763,0,1,0,316,19084,20033,0,1,0,223,20266,22259,0,1,0,1,1,0,10},CoralView={32944,1,0,108,1,22376,0,1,0,284,22673,32944,0,1,0,1,1,0,10},Hills={22985,1,0,108,1,19491,0,1,0,176,19674,20941,0,1,0,54,21000,22836,0,1,0,110,22956,22985,0,1,0,1,1,0,10},HillsView={40837,1,0,108,1,35137,0,1,0,472,35614,36269,0,1,0,98,36380,40837,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21516,1,0,108,1,11511,0,1,0,467,11983,19056,0,1,0,515,19576,20871,0,1,0,580,21464,21516,0,1,0,1,1,0,10},Trade={28498,1,0,108,1,6861,0,1,0,221,7089,13735,0,1,0,323,14063,15710,0,1,0,158,15879,15931,0,1,0,39,15980,19415,0,1,0,209,19637,26083,0,1,0,164,26260,28498,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={32531,1,0,108,1,32531,0,1,0,1,1,0,10},Region={80074,1,0,108,1,66958,0,1,0,806,66959,69819,0,1,0,200,69950,70524,0,1,0,16,70537,70833,0,1,0,240,71004,72440,0,1,0,16,72453,73372,0,1,0,233,73373,80074,0,1,0,1,1,0,10},Dynamics={38531,1,0,108,1,20573,0,1,0,79,20638,20698,0,1,0,106,20699,21081,0,1,0,89,21154,21666,0,1,0,130,21728,21926,0,1,0,52,21965,23464,0,1,0,211,23671,24252,0,1,0,49,24253,38531,0,1,0,1,1,0,10},Geometry={170156,1,0,108,1,164846,0,1,0,420,164847,165475,0,1,0,344,165509,165591,0,1,0,65,165671,165832,0,1,0,188,166035,167145,0,1,0,79,167146,170156,0,1,0,1,1,0,10},Coachwork={38768,1,0,108,1,30545,0,1,0,92,30583,38768,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={76810,1,0,108,1,76810,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={147115,1,0,108,1,132232,0,1,0,633,132233,147115,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={146019,1,0,108,1,144078,0,1,0,83,144079,144195,0,1,0,122,144313,144408,0,1,0,237,144608,146019,0,1,0,1,1,0,10},Mix={37678,1,0,108,1,37678,0,1,0,1,1,0,10},Display={41133,1,0,108,1,41133,0,1,0,1,1,0,10},Force={40461,1,0,108,1,5083,0,1,0,190,5241,9448,0,1,0,54,9509,9754,0,1,0,265,9903,10088,0,1,0,77,10172,10225,0,1,0,61,10226,40461,0,1,0,1,1,0,10},Cops={40159,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40159,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={69361,1,0,108,1,42711,0,1,0,48,42772,55104,0,1,0,64,55181,61095,0,1,0,96,61204,69361,0,1,0,1,1,0,10},Hustle={27198,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6194,0,1,0,137,6338,14312,0,1,0,45,14364,15034,0,1,0,30,15071,15773,0,1,0,43,15823,17747,0,1,0,30,17784,19082,0,1,0,38,19127,19694,0,1,0,77,19778,21791,0,1,0,120,21918,22033,0,1,0,202,22248,22611,0,1,0,114,22732,22834,0,1,0,112,22953,22971,0,1,0,42,23023,26292,0,1,0,41,26338,26743,0,1,0,40,26790,26872,0,1,0,43,26920,27198,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167629,1,0,108,1,83807,0,1,0,63,83877,94766,0,1,0,58,94831,102827,0,1,0,96,102930,103850,0,1,0,43,103900,104180,0,1,0,190,104377,107510,0,1,0,31,107548,110617,0,1,0,62,110686,111936,0,1,0,100,112046,113367,0,1,0,49,113423,116261,0,1,0,46,116312,117987,0,1,0,46,118038,118904,0,1,0,131,119040,120259,0,1,0,323,120587,120706,0,1,0,199,120910,121210,0,1,0,57,121272,123018,0,1,0,58,123081,123315,0,1,0,67,123390,123426,0,1,0,384,123819,124300,0,1,0,186,124491,124912,0,1,0,137,125054,125282,0,1,0,315,125606,143140,0,1,0,32,143177,145496,0,1,0,151,145497,165695,0,1,0,43,165751,167629,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={35887,1,0,108,1,35887,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125493,1,0,108,1,125493,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19393,1,0,108,1,19393,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={9007,1,0,108,1,9007,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16056,1,0,108,1,16056,0,1,0,1,1,0,10},CabinData={62724,1,0,108,1,62724,0,1,0,1,1,0,10},Cabin={56005,1,0,108,1,56005,0,1,0,1,1,0,10},Chase={78554,1,0,108,1,18603,0,1,0,223,18604,18907,0,1,0,16,18908,53538,0,1,0,75,53603,53661,0,1,0,58,53712,72906,0,1,0,87,73006,73567,0,1,0,231,73675,78554,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82395,1,0,108,1,55303,0,1,0,101,55411,55568,0,1,0,37,55612,56089,0,1,0,37,56133,56267,0,1,0,40,56314,56562,0,1,0,112,56681,57960,0,1,0,44,58011,61904,0,1,0,48,61959,62249,0,1,0,71,62327,67596,0,1,0,113,67716,68684,0,1,0,106,68797,70514,0,1,0,93,70614,71175,0,1,0,30,71212,74767,0,1,0,155,74929,75270,0,1,0,62,75339,76627,0,1,0,57,76691,80049,0,1,0,40,80099,82395,0,1,0,1,1,0,10},Phone={85760,1,0,108,1,79760,0,1,0,64,79837,85760,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={50610,1,0,108,1,2528,0,1,0,291,2529,5018,0,1,0,1047,5019,6246,0,1,0,485,6337,6684,0,1,0,385,6685,7027,0,1,0,180,7103,7662,0,1,0,353,7663,8653,0,1,0,306,8654,8790,0,1,0,203,8960,15329,0,1,0,190,15330,29228,0,1,0,298,29229,30637,0,1,0,93,30675,32610,0,1,0,91,32708,32930,0,1,0,112,33049,33158,0,1,0,49,33214,33443,0,1,0,45,33495,34146,0,1,0,105,34193,41217,0,1,0,92,41218,42855,0,1,0,413,42960,50610,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={171591,1,0,108,1,171591,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",24979},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1641},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",1739},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",2243},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",1630},{"Dynamics",835},{"Geometry",1215},{"Coachwork",211},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",752},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",561},{"Mix",119},{"Display",119},{"Force",766},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2986},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",809},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",4857},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",138376}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R148"versionTag.Parent=hud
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
if G.luna then G.safe("luna",G.luna.tick,camera.CFrame.Position,math.min(delta,.1))end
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
breathe=function()task.wait()end,say=function(t,s)ui:message(t,s or 4,now)end,chime=function()mix:chime()end})end)if ok then G.luna=res else warn("[NYD] luna: "..tostring(res))end end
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
guard("armour89",function() 
local V=Vector3.new local F,Ar=H.force,module("Armour")local C5=F.tiers[5].tank local delay0,jit0=C5.delay,C5.arrivalJitter C5.delay,C5.arrivalJitter=.2,0
local btr for i,m in ipairs(Motors)do if m.id=="street_btr"then btr=i end end assert(btr)local t0=os.clock()while not G.kit3("btr_v3")and os.clock()-t0<60 do wait_(.5)end assert(G.kit3("btr_v3")and G.kit3("btr_t3"),"no body")
local y,p=Ar.angles(V(0,6.52,-200))assert(math.abs(y)<.01 and math.abs(p)<.01)y=Ar.angles(V(200,6.5,-3))assert(math.abs(y+math.pi/2)<.03)y,p=Ar.angles(V(0,400,-200))assert(p==Ar.HIGH)
local at0=V(R.origin-640+13,3,1500)onFoot(at0)live_(.5)local tool_=Instance.new("Tool")tool_.Name="Held"tool_.RequiresHandle=false tool_.Parent=player.Character local u,st local clock_=os.clock()for q=1,1500 do me:SetAttribute("SearchFrom",nil)me:SetAttribute("Wanted",5)player:SetAttribute("Wanted",5)clock_+=.1 st=F.step(me,clock_)if q%20==0 then live_(.05)end local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")if h then h.Health=h.MaxHealth end if st and st.tank and st.tank.pos then st.tank.stop=math.min(st.tank.stop,8)if q>60 then break end end end live_(.3)tool_:Destroy()
local su=st and st.tank report("ARMOUR89 on the server",su~=nil,su and tostring(su.pos))assert(su and su.pos,"the army does not come")if not(street.force.tank and street.force.tank.frame)then street.force.event("move",{"tank",su.pos,su.axis,su.pos+su.axis*50,true,false})end u=street.force.tank
report("ARMOUR89 carrier here",u~=nil,u and u.frame and tostring(u.frame.Position))assert(u,"no carrier")
local function lie(pos,i,how)local before=me:GetAttribute("Stolen")footRemote:FireServer("hijack",pos,i,how)live_(.5)return me:GetAttribute("OnFoot")~=true end
assert(not lie(player.Character.HumanoidRootPart.Position,btr,"tank"),"a carrier from afar")assert(not lie(player.Character.HumanoidRootPart.Position,btr,nil),"a carrier out of the air")
local side=u.frame*V(7,3,2)onFoot(side)live_(.4)local hrp=player.Character.HumanoidRootPart hrp.CFrame=CFrame.new(u.frame*V(7,3,2))me:SetAttribute("Wanted",5)player:SetAttribute("Wanted",5)clock_+=.1 F.step(me,clock_)task.wait()report("ARMOUR89 state","exit",u.exit,"down",u.down,"hull",u.Hull~=nil,"place",tostring(u.frame:PointToObjectSpace(hrp.Position)),"same",street.force.tank==u)if street.force.tank~=u then street.force.event("move",{"tank",su.pos,su.axis,su.pos+su.axis*50,true,false})u=street.force.tank end u.exit=nil street.copDoors(hrp.Position.X,hrp.Position.Z)local pr=street.copPrompt
report("ARMOUR89 prompt",pr and pr.Enabled,pr and pr.ObjectText,pr and pr.HoldDuration)assert(pr and pr.Enabled and pr.ObjectText:find("БТР"),"no prompt")
C5.delay,C5.arrivalJitter=delay0,jit0 local where=u.frame.Position street.takeCop(street.copBest)live_(1)report("ARMOUR89 taken",Motors[index].id,"foot",street.on,"server foot",me:GetAttribute("OnFoot"),"hot",H.atelier.hustle and H.atelier.hustle.model(me),"their carrier",street.force.tank~=nil,"kit",rig.kit and rig.kit.name)
assert(index==btr and not street.on and me:GetAttribute("OnFoot")~=true and street.force.tank==nil and rig.kit.name=="btr_v3"and H.atelier.hustle.model(me)=="street_btr"and F.step(me,clock_+.2).tank==nil)assert((V(v.x,0,v.z)-where*V(1,0,1)).Magnitude<12,"thrown away")
me:SetAttribute("Wanted",0)player:SetAttribute("Wanted",0)chase.clear()live_(.4)
local K=G.cannon assert(K and#K.parts==3,"turret "..tostring(K and#K.parts))place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})v.speed=0 live_(1.5)local body=rig.body.PrimaryPart.CFrame local gun for _,q in ipairs(K.parts)do if q.gun then gun=q.p end end
local l=body:PointToObjectSpace(gun.Position)report("ARMOUR89 gun ahead",tostring(l),"yaw",K.yaw,"ready",K.ready(),"button",ui.hopOn)assert(l.Z<-5 and math.abs(l.X)<1.6 and l.Y>5.8 and l.Y<8,"gun off its place")assert(ui.hopOn)
local dirs=0 local foe=dummy((body*CFrame.new(0,3,-70)).Position,true)local hum=foe:FindFirstChildOfClass("Humanoid")hum.MaxHealth=1000 hum.Health=1000 K.aim=foe.HumanoidRootPart.Position local ok=K.fire()assert(ok and not K.fire(),"fires twice")live_(1.6)
report("ARMOUR89 shell",hum.Health,"button text while loading",K.ready())assert(hum.Health<900,"the shell did nothing")local h1=hum.Health footRemote:FireServer("cannon",foe.HumanoidRootPart.Position)live_(.2)for _=1,5 do footRemote:FireServer("cannon",foe.HumanoidRootPart.Position)live_(.1)end live_(1.2)local h2=hum.Health report("ARMOUR89 a quick finger",h1,"->",h2)assert(h1-h2<230,"no loading time")foe:Destroy()
footRemote:FireServer("cannon",V(0/0,1,1))footRemote:FireServer("cannon",V(1e9,1,1))live_(.3)
me:SetAttribute("CarHealth",100)F.hit(me,V(0,0,1),V(0,0,-1),10)local left=me:GetAttribute("CarHealth")report("ARMOUR89 armour",left)assert(left>97.5 and left<99.5)
cameraMode=3 setMode()live_(.5)local eye=rig.body.PrimaryPart.CFrame:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position)report("ARMOUR89 eye",tostring(eye))assert(eye.Y>7)cameraMode=1 setMode()
for _=1,240 do v.throttle=1 frames(1,1/60)end report("ARMOUR89 speed",math.floor(v.speed))
for i,m in ipairs(Motors)do if m.id=="street_corolla"then index=i end end spawn()live_(.4)assert(#K.parts==0 and not K.fire(),"a gun on a saloon")
me:SetAttribute("CarHealth",100)report("ARMOUR89 PASS")
end)
guard("swat104",function() 
local V=Vector3.new local X=R.origin local Sw,Ja=module("Swat"),module("Jail")local S,J=H.atelier.swat,H.atelier.jail local pr=H.profile[me]local function live_(t)local t1=os.clock()repeat if street.on then local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart")if r then camera.CFrame=CFrame.lookAt(r.Position+Vector3.new(4,7,13),r.Position)end end frames(1)task.wait()until os.clock()-t1>t end
assert(S and J and G.swat and G.jail,"a module is missing")flow.enabled=false local cash0,life0=pr.cash,pr.life pr.life={}pr.cash=60000
local hq,jl=workspace:FindFirstChild("NYDUnit9"),workspace:FindFirstChild("NYDJail")assert(hq and jl,"places are missing")local base=Sw.frame(R)
onFoot((base*CFrame.new(-17,3.6,46)).Position)live_(2)do local t0=os.clock()local a,b=G.swat.hall,G.jail.block do local n={}for _,q in ipairs(hq:GetChildren())do if q:IsA("Model")then n[#n+1]=q.Name end end report("SWAT104 state",table.concat(n,","),"shown",G.swat.shown,"foot",street.on,player:GetAttribute("OnFoot"),"at",tostring(player.Character.HumanoidRootPart.Position-Vector3.new(X,0,0)),"limbo",G.limbo,"garage",garage)end report("SWAT104 pictures: base",a and a.Parent,"prison",b and b.Parent,"eye",tostring(camera.CFrame.Position-Vector3.new(X,0,0)))assert(a and b and a.Parent and not b.Parent,"a picture is there where it is not needed")while not(a:GetAttribute("Baked")and b:GetAttribute("Baked"))and os.clock()-t0<60 do wait_(.5)end report("SWAT104 baked",a:GetAttribute("Baked"),b:GetAttribute("Baked"))assert(a:GetAttribute("Baked")and b:GetAttribute("Baked"),"no pictures")end
onFoot((base*CFrame.new(-17,3.6,46)).Position)live_(2)
local rp=OverlapParams.new()rp.FilterDescendantsInstances={hq,player.Character,workspace:FindFirstChild("MidtownPatrol")}rp.FilterType=Enum.RaycastFilterType.Exclude
for _,q in ipairs(workspace:GetPartBoundsInBox(base*CFrame.new(5,8.6,3),V(106,14,50),rp))do assert(not(q.CanCollide and q.Transparency<.9 and q.Size.Y>.9)or q:FindFirstAncestor("Unit9Car"),"the base stands in "..q:GetFullName().." "..tostring(base:PointToObjectSpace(q.Position)))end
local function clear(a,b,name)local r=RaycastParams.new()r.FilterDescendantsInstances={player.Character}r.RespectCanCollide=true for _,y in ipairs({-1.6,0,1.8})do local h=workspace:Spherecast(a+V(0,y,0),.9,b-a,r)assert(not h,name.." is shut by "..tostring(h and h.Instance:GetFullName()).." "..tostring(h and base:PointToObjectSpace(h.Position)))end end
local function at_(k)return S.mark(k).Position end local P0=(base*CFrame.new(-17,3.8,40)).Position clear(P0,(base*CFrame.new(-17,3.8,12)).Position,"the door")clear((base*CFrame.new(34,3.8,40)).Position,(base*CFrame.new(34,3.8,-8)).Position,"the garage")clear((base*CFrame.new(-17,3.8,17)).Position,(base*CFrame.new(-31,3.8,17)).Position,"the desk")
for _,k in ipairs({"join","arms","locker","table","spawn","garage"})do local r=RaycastParams.new()r.FilterDescendantsInstances={player.Character}r.RespectCanCollide=true local h=workspace:Raycast(at_(k)+V(0,1,0),V(0,-9,0),r)assert(h and math.abs(h.Position.Y-.63)<.25,k.." hangs over "..tostring(h and h.Position.Y))end
player:SetAttribute("Wanted",2)assert(S.enlist(me)==false and not S.on[me],"a wanted man joins")player:SetAttribute("Wanted",0)player:SetAttribute("Peace",true)assert(S.enlist(me)==false)player:SetAttribute("Peace",nil)player.Character:PivotTo(S.mark("join"))live_(.3)
assert(S.enlist(me)==true and S.on[me]and player:GetAttribute("Swat")==1)live_(1.2)local ch=player.Character assert(ch:FindFirstChild("NYDUniform")and#ch.NYDUniform:GetChildren()>12 and player:GetAttribute("Armor")==100,"no uniform")report("SWAT104 uniform",#ch.NYDUniform:GetChildren())
local function has(k)for _,b in ipairs({bp,player.Character})do for _,t in ipairs(b:GetChildren())do if t:IsA("Tool")and t:GetAttribute("Kind")==k then return true end end end end assert(has("taser")and has("smg"),"no weapons of the service")
local Players=REAL:GetService("Players")local bag2=Instance.new("Folder")bag2.Name="Crook"bag2.Parent=workspace local gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="CrookR15"gch.Parent=workspace
local loads=0 local mate=proxy(bag2,{UserId=7654399,Name="Crook",DisplayName="Беглец",Character=gch,Parent=Players,LoadCharacter=function()loads+=1 end,IsA=function(_,c)return c=="Player"or c=="Instance"end,IsFriendsWith=function()return false end})guestTestPlayers[#guestTestPlayers+1]=mate guestTestOutbox[mate]={}H.profile[mate]={cash=20000,owned={studio=true},life={},gear={},ammo={},rev=0}
for k,q in pairs({OnFoot=true,Level=9,Wanted=0})do mate:SetAttribute(k,q)end H.atelier.gang.since[mate]=-1e6 H.atelier.gang.since[me]=-1e6 local mh=gch:FindFirstChildOfClass("Humanoid")local function stand(off)for _,q in ipairs(gch:GetDescendants())do if q:IsA("BasePart")then q.Anchored=q.Name=="HumanoidRootPart"end end gch:PivotTo(player.Character.HumanoidRootPart.CFrame*off)end
local function star(n)mate:SetAttribute("Wanted",0)if n>0 then H.wanted.add(mate,n,"test")end assert(mate:GetAttribute("Wanted")==n)end local function told(op)local n=0 for _,a in ipairs(guestTestOutbox[mate])do if a[1]==op then n+=1 end end return n end
onFoot(V(X-640+30,3,1500))player:SetAttribute("Wanted",0)live_(.5)stand(CFrame.new(0,0,-7))
assert(S.law(me,mate)==false and S.law(mate,me)==true,"law without stars")assert(S.hold(me,mate.UserId)==false,"an innocent man is arrested")star(3)assert(S.law(me,mate)==true and S.weight(me,mate)==Sw.DEAL and S.weight(mate,me)==Sw.TAKE[S.rank(me)])
mate:SetAttribute("Peace",true)star(1)assert(S.law(me,mate)==false)mate:SetAttribute("Peace",nil)star(3)live_(2.6)assert(S.target(me)==mate,"no target of its own")assert(told("hunt")==1 and told("fear")>=2,"he is not afraid")report("SWAT104 told him: hunt",told("hunt"),"fear",told("fear"))
local a1,a2,a3=G.swat.goal(player.Character.HumanoidRootPart.Position)report("SWAT104 line",a1,a2,a3)local pins={}G.swat.pins(pins)assert(#pins>=2)
local h0=player:GetAttribute("Wanted")assert(S.net(me,mate,mh)==true and mate:GetAttribute("Net")and gch.HumanoidRootPart.Anchored,"the net does nothing")local taps=0 while S.netted[mate]and taps<40 do taps+=1 task.wait(.08)S.tear(mate)end report("SWAT104 taps to get out",taps)assert(taps>=8 and taps<=20)assert(S.net(me,mate,mh)==false,"no rest after the net")S.immune[mate]=nil
assert(S.net(me,mate,mh)==true)local c1=H.profile[mate].cash assert(S.bribe(mate)==true and S.bribe(mate)==false)assert(S.bribed(me,mate.UserId,false)=="no"and H.profile[mate].cash==c1)
S.free(mate,true)stand(CFrame.new(0,0,-30))assert(S.hold(me,mate.UserId)==false,"arrested from afar")stand(CFrame.new(0,0,-7))S.immune[mate]=nil local cash1=pr.cash assert(S.hold(me,mate.UserId))task.wait(.5)S.drop(me)assert(loads==0 and S.on[me])S.hold(me,mate.UserId)local t1=os.clock()while loads==0 and os.clock()-t1<4 do live_(.1)end
report("SWAT104 arrested after",string.format("%.1f s",os.clock()-t1),"paid",pr.cash-cash1,"xp",pr.life.swat.x)assert(loads==1 and pr.cash-cash1==Sw.PAY[3]and pr.life.swat.n==1 and pr.life.swat.x>=Sw.XP[3])assert(H.profile[mate].life.jail and H.profile[mate].life.jail.s==Ja.TERM[3],"no sentence")assert(mate:GetAttribute("Wanted")==0)
J.sentence(mate,120,"swat")J.due[mate]=nil H.profile[mate].life.jail=nil star(3)local cash2=pr.cash S.reward(me,mate,"arrest")report("SWAT104 the same man again",pr.cash-cash2)assert(pr.cash-cash2<Sw.PAY[3]*.2)
mate:SetAttribute("OnFoot",true)stand(CFrame.new(0,0,-7))
H.wanted.add(me,1,"shots")assert(S.on[me]and player:GetAttribute("Wanted")==0,"shots of an officer")H.wanted.add(me,1,"cop")assert(not S.on[me]and(player:GetAttribute("Wanted")or 0)>=0 and not player.Character:FindFirstChild("NYDUniform")and not has("smg"),"he keeps the uniform")pr.life.swat.ban=nil player:SetAttribute("Wanted",0)H.atelier.crime.sum[me]=0
pr.life.swat.x=6000 assert(S.start(me))live_(.3)assert(player:GetAttribute("Swat")==7)star(4)live_(1.4)for _,o in ipairs(Sw.ORDERS)do assert(S.order(me,o.k)==true,o.k)assert(S.order(me,o.k)==nil,"no pause between orders")end assert(mate:GetAttribute("SwatPress")==5 and mate:GetAttribute("SwatBlock"))assert(told("force")==4)
mate:SetAttribute("SwatUntil",0)mate:SetAttribute("SwatBlock",0)live_(1.2)assert(not mate:GetAttribute("SwatPress")and not mate:GetAttribute("SwatBlock"),"orders without an end")
for n,q in ipairs(Sw.CARS)do S.cds[me].car=nil onFoot(V(X-640+30,3,1500))player:SetAttribute("Wanted",0)live_(.2)assert(S.car(me,n)==true,q.id)live_(1.4)report("SWAT104 car",Motors[index].id,"on foot",street.on,"bar",rig.bar~=nil,"siren",G.sirenOn,string.format("%.0f %.0f",v.x-X,v.z))assert(Motors[index].id==q.id and not street.on and rig.bar,"no car "..q.id)assert(math.abs(v.x-X+640)<60 and math.abs(v.z-1500)<60)end
v.speed=0 live_(.4)H.carAt[mate]=nil mate:SetAttribute("OnFoot",false)mate:SetAttribute("NoCar",false)local fwd=V(math.sin(v.yaw),0,-math.cos(v.yaw))H.carAt[mate]=V(v.x,0,v.z)+fwd*60 assert(S.pulse(me)==mate and mate:GetAttribute("Stall")and S.pulse(me)==nil,"the pulse")local id=S.spikes(me)assert(id and S.spikes(me)==nil)assert(S.popped(mate,id)==nil,"spikes far away")H.carAt[mate]=S.strips[id].cf.Position assert(S.popped(mate,id)==true and S.popped(mate,id)==nil)live_(.3)local n=0 for _ in pairs(G.swat.strips)do n+=1 end assert(n>=1,"no strip on the road")
S.stop(me,"self")live_(.3)player:SetAttribute("Wanted",2)local st for _,q in pairs(G.swat.strips)do st=q end st.done=nil st.z=nil for i=1,4 do v.corners[i]=0 end local c0=v.corners[1]+v.corners[3]local a=st.cf*CFrame.new(3,0,9)v.x,v.z=a.X,a.Z G.swat.tick(.016)a=st.cf*CFrame.new(3,0,-6)v.x,v.z=a.X,a.Z G.swat.tick(.016)report("SWAT104 wheels",c0,"->",v.corners[1]+v.corners[3])assert(v.corners[1]+v.corners[3]>c0+1,"the spikes do not bite")player:SetAttribute("Wanted",0)
player:SetAttribute("Stall",workspace:GetServerTimeNow()+2)assert(G.swat.stalled())player:SetAttribute("Stall",nil)
report("SWAT104 PASS rules")
pr.life.swat.ban=nil S.stop(me,"self")S.on[mate]={since=0,payAt=1e9,lent={}}mate:SetAttribute("Swat",3)star(0)mate:SetAttribute("OnFoot",true)onFoot(V(X-640+30,3,1500))player:SetAttribute("Wanted",0)assert(S.felled(me,mate)==true and player:GetAttribute("CopKiller")and player:GetAttribute("Wanted")==4)assert(S.enlist(me)==false,"he joins after that")
local sec,why=S.term(me,"wasted")assert(sec==900 and why=="cop")S.felled(me,mate)S.on[mate]=nil mate:SetAttribute("Swat",nil)live_(.4)
H.wanted.bust(me,"busted")live_(.4)task.spawn(H.atelier.estate.arrive,me)local t2=os.clock()while not(player:GetAttribute("Jail")and player:GetAttribute("OnFoot"))and os.clock()-t2<14 do live_(.2)end live_(2)local at=player.Character.HumanoidRootPart.Position report("SWAT104 in prison",player:GetAttribute("Jail")and math.floor(player:GetAttribute("Jail")-workspace:GetServerTimeNow()),"at",string.format("%.0f %.1f %.0f",at.X-X,at.Y,at.Z),"room",player:GetAttribute("Room"))
assert(J.inn[me]and J.inn[me].total==900 and not Ja.outside(R,at)and(at-J.mark("cell1").Position).Magnitude<60,"not in his cell")assert(not has("pistol"),"armed in prison")assert(G.jail.gui.Enabled,"no panel")
pr.cash=1000 assert(S.pay==nil and J.pay(me)==false,"bail without money")local l0=J.left(me)local function to(k)player.Character.HumanoidRootPart.Anchored=false player.Character:PivotTo(J.mark(k))live_(.25)end
for i,k in ipairs({"press","wash","shelf","press"})do to(k)local r=J.work(me,k)assert(r and r>5,k)J.inn[me].workAt=-9 end assert(J.work(me,"press")<5,"the same work twice")report("SWAT104 five pieces of work take",string.format("%.0f s",l0-J.left(me)))assert(l0-J.left(me)>32)assert(J.work(me,"wash")==nil,"work from afar")
local w=J.watch assert(w)live_(3)report("SWAT104 warder",tostring(J.warder()))to("tunnel")local ow=J.warder J.warder=function()return J.mark("tunnel").Position+V(6,3,0)end local tl=J.left(me)assert(J.dig(me)=="caught"and J.left(me)>tl+10)J.warder=function()return nil end local digs=0 while not J.tunnel.open and digs<60 do digs+=1 J.inn[me].digAt=-9 J.dig(me)end report("SWAT104 spades",digs)assert(digs>=20 and digs<=30)J.warder=ow
J.inn[me].digAt=-9 assert(J.dig(me)=="out")live_(1.6)at=player.Character.HumanoidRootPart.Position report("SWAT104 out through the drain",string.format("%.0f %.1f %.0f",at.X-X,at.Y,at.Z),"stars",player:GetAttribute("Wanted"))assert(not J.inn[me]and not player:GetAttribute("Jail")and Ja.outside(R,at)and at.Y>1 and player:GetAttribute("Wanted")==5 and has("pistol"))assert(J.drive(me)==true)live_(1.6)assert(Motors[index].id=="street_sialia"and not street.on,"the old car does not start")report("SWAT104 old car at",string.format("%.0f %.0f",v.x-X,v.z),"yaw",v.yaw)player:SetAttribute("Wanted",0)J.fled[me]=-100 local c5=pr.cash J.tick()assert(pr.cash>=c5+3000,"freedom pays nothing")
player:SetAttribute("OnFoot",false)J.sentence(me,180,"swat")H.atelier.estate.arrive(me)live_(1.5)assert(J.inn[me]and J.left(me)>170,"not back")assert(J.call(me)>=1 and J.call(me)==false)assert(told("help")>=1)
gch:PivotTo(Ja.side(R,1)*CFrame.new(5,3,0))H.profile[mate].cash=9000 star(0)assert(J.charge(mate,1)==nil,"the other wall")assert(J.charge(mate,2)==true and J.charge(mate,2)=="busy"and H.profile[mate].cash==9000-Ja.CHARGE)local wl=J.wall[2]wl.fuse=0 J.tick()assert(wl.open and wl.part.CanCollide==false and mate:GetAttribute("Wanted")>=3,"no hole")gch:PivotTo(Ja.side(R,1)*CFrame.new(24,3,14))live_(.5)
clear((wl.f*CFrame.new(-9,3.4,0)).Position,(wl.f*CFrame.new(9,3.4,0)).Position,"the hole")player.Character:PivotTo(wl.f*CFrame.new(7,3.4,0))live_(1.4)report("SWAT104 friend gets",H.profile[mate].cash-6500,"I have stars",player:GetAttribute("Wanted"))assert(not J.inn[me]and player:GetAttribute("Wanted")==4 and H.profile[mate].cash>6500+1500)wl.open=0 J.tick()assert(wl.part.CanCollide and wl.ready>os.clock())
player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)J.sentence(me,60,"npc")H.atelier.estate.arrive(me)live_(1.4)local c6=pr.cash local bill=J.pay(me)report("SWAT104 bail",bill)assert(bill and pr.cash==c6-bill)live_(2.4)assert(player:GetAttribute("InApartment")and not player:GetAttribute("Jail")and not pr.life.jail,"not at home")
local W=R.space for _,q in ipairs({{-4386,900},{-4386,700},{-4386,500},{-4386,300},{-4386,120},{-4230,106},{-4076,240},{-4230,374}})do local y=W.sample(X+q[1],q[2])assert(y and math.abs(y)<.35,"no road at "..q[1].." "..q[2].." "..tostring(y))end for _,q in ipairs({{-4350,200},{-4110,248},{-4230,340},{-4230,140}})do assert(W.inside(V(X+q[1],3,q[2])),"no wall at "..q[1])end
local rr=RaycastParams.new()rr.FilterDescendantsInstances={player.Character}for _,q in ipairs({{-4386,900},{-4386,700},{-4386,300},{-4230,260},{-4300,66}})do local h=workspace:Raycast(V(X+q[1],9,q[2]),V(0,-14,0),rr)assert(h and math.abs(h.Position.Y)<.5,"no floor for people at "..q[1].." "..q[2])end
local net=module("Chase").graph(R)local e,t=net.locate(X-4386,300)assert(e and e.road.zone=="BLACKROCK ROAD"or e,"no road to the prison")
S.gone(mate)J.gone(mate)table.remove(guestTestPlayers,table.find(guestTestPlayers,mate))guestTestOutbox[mate]=nil H.profile[mate]=nil bag2:Destroy()gch:Destroy()pr.cash=cash0 pr.life=life0 player:SetAttribute("Wanted",0)report("SWAT104 PASS")
end)
guard("armour148",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local BK=G.bodykit local Works=G.testWorks local mates=guestTestPlayers local foe=mates and mates[1]
ok(BK~=nil and G.kitOwn~=nil,"module")local n,plates=0,0 for _,m in ipairs(Motors)do if m.asset and not m.hidden and not m.street then n+=1 if Works.fits(m,"armour")then plates+=1 for a=2,4 do local l=BK.plan(m.asset,{armour=a,wing=4})ok(#l>=2,"plan "..m.id..a)for _,q in ipairs(l)do ok(q[3].X>0 and q[3].Y>0 and q[2].Position.Magnitude<14 and q[2].X==q[2].X,"piece "..m.id)end end end end end
report("ARMOUR148 cars",n,"with plates",plates)
local function mine(id,on)local pr=H.profile[me]pr.owned[id]=true pr.life.mods=type(pr.life.mods)=="table"and pr.life.mods or{}pr.life.mods[id]={on=on,own={}}player:SetAttribute("Mods",game:GetService("HttpService"):JSONEncode({[id]=on}))wait_(.1)for i,m in ipairs(Motors)do if m.id==id then index=i end end G.mods=nil spawn()end
mine("regent",{})frames(2)local stock=0 for _,p in ipairs(rig.body:GetChildren())do if p.Name=="NYDKit"then stock+=1 end end ok(stock==0,"pieces on a stock car")
local low0=rig.body.PrimaryPart.Position.Y local top0,grip0=spec.top,spec.grip local tyre0 local function tyre()local b=0 for _,p in ipairs(rig.wheels[1].model:GetChildren())do if p:IsA("BasePart")then b=math.max(b,p.Size.Y)end end return b end tyre0=tyre()
mine("regent",{armour=4,run=3,size=5,wing=4,neon=3,hand=3})frames(2)local kit={}for _,p in ipairs(rig.body:GetChildren())do if p.Name=="NYDKit"then kit[#kit+1]=p end end ok(#kit>16,"pieces "..#kit)ok(math.abs(tyre()/tyre0-1.45)<.02,"wheel size "..tyre()/tyre0)ok(rig.body.PrimaryPart.Position.Y-low0>1.4,"body height "..rig.body.PrimaryPart.Position.Y-low0)ok(spec.run==3 and spec.agile==1.2 and spec.soft==.9 and spec.press==.07,"figures")ok(spec.mass>(Motors[index].mass or 1550)*1.3,"weight")
local w=rig.wheels[1].model local lowest=1e9 for _,p in ipairs(w:GetChildren())do if p:IsA("BasePart")and p.Size.Y>1.5 then lowest=math.min(lowest,p.Position.Y-math.max(p.Size.Y,p.Size.Z)/2)end end ok(math.abs(lowest-v.y)<.2,"wheel on the road "..lowest-v.y)
local slab for _,k in ipairs(rig.skin.doors.L)do if k.kit then slab=k end end ok(slab~=nil,"slab on the door")if slab then local a=rig.body.PrimaryPart.CFrame:PointToObjectSpace(slab.part.Position)rig.skin.open.L=1 rig.skin:poseDoor("L")local b=rig.body.PrimaryPart.CFrame:PointToObjectSpace(slab.part.Position)ok((a-b).Magnitude>1,"slab stays in the air")rig.skin.open.L=0 rig.skin:poseDoor("L")end
local car0=rig.body rig.workshopID=spec.id rig.workshopRecords=rig.workshopRecords or{}for q=1,3 do Works.previewRig(G,rig,spec,{armour=4},{wing=q+1,armour=4})end local c2=0 for _,p in ipairs(rig.body:GetChildren())do if p.Name=="NYDKit"then c2+=1 end end ok(c2<#kit+2,"pieces pile up "..c2)local dn=0 for _,k in ipairs(rig.skin.doors.L)do if k.kit then dn+=1 end end ok(dn<=2,"door records pile up "..dn)
local function onGrass()local a=table.clone(v)a.speed=80 local x={}for k,q in pairs(v)do x[k]=type(q)=="table"and table.clone(q)or q end x.speed=120 x.surface="grass"x.patch={"grass","grass","grass","grass"}return x end
local cr=v.corners local before=cr[1]v.run=3 ok(module("Chase").burst(v,1)==false and v.corners[1]==before,"spikes and bulletproof tyres")v.run=nil local x={}for k,q in pairs(v)do x[k]=type(q)=="table"and table.clone(q)or q end ok(module("Chase").burst(x,1)==true and x.corners[1]>=.94,"spikes and plain tyres")x={}for k,q in pairs(v)do x[k]=type(q)=="table"and table.clone(q)or q end x.run=2 module("Chase").burst(x,1)ok(x.corners[1]<.9,"run-flat")
player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)player:SetAttribute("NYDOwnDriving","regent")local Force=H.force wait_(1.3)ok(player:GetAttribute("Plated")==4,"Plated "..tostring(player:GetAttribute("Plated")))
local at=Vector3.new(v.x,v.y or 0,v.z)if H.carAt then H.carAt[me]=at end
if H.atelier and H.atelier.hurtCar then local A=H.atelier player:SetAttribute("CarHealth",100)local rings=0 player:GetAttributeChangedSignal("PlateRing"):Connect(function()rings+=1 end)A.hurtCar(me,260)local one=player:GetAttribute("CarHealth")wait_(.2)ok(one>40 and one<60,"one rocket "..tostring(one))ok(rings>0,"ring")ok(G.kit148.rung and G.kit148.rung>0,"the device heard it")player:SetAttribute("CarHealth",100)
local flat=0 for q=1,60 do player:SetAttribute("PatrolDamage",0)Force.mark(me,Vector3.new(.9,-.8,-.7),Vector3.new(-1,0,0))if bit32.band(player:GetAttribute("PatrolDamage")or 0,15)>0 then flat+=1 end end ok(flat==0,"bullets in bulletproof tyres "..flat)
H.profile[me].life.mods.regent.on={}flat=0 for q=1,60 do player:SetAttribute("PatrolDamage",0)Force.mark(me,Vector3.new(.9,-.8,-.7),Vector3.new(-1,0,0))if bit32.band(player:GetAttribute("PatrolDamage")or 0,15)>0 then flat+=1 end end ok(flat>40,"bullets in plain tyres "..flat)player:SetAttribute("PatrolDamage",0)else ok(false,"no atelier")end
if foe then local uid=foe.UserId foe:SetAttribute("Mods",game:GetService("HttpService"):JSONEncode({regent={armour=4,size=4,neon=2,wing=3}}))local ix for i,m in ipairs(Motors)do if m.id=="regent"then ix=i end end place({x=R.origin-640,y=0,z=1700,yaw=0})for q=1,12 do remote("Drivers").OnClientEvent:Fire(uid,R.origin-640+16,0,1700,0,0,ix,1,0)frames(3)end
local a=flow.remote[uid]ok(a and a.obj~=nil,"remote car")if a and a.obj then local k=0 for _,p in ipairs(a.obj:GetChildren())do if p.Name=="NYDKit"then k+=1 end end ok(k>12,"pieces on the other car "..k)local rise=a.obj:GetAttribute("Raise")or 0 ok(rise>.4 and math.abs(a.obj:GetPivot().Y-(a.y+.055+rise))<.1,"raised "..rise.." "..a.obj:GetPivot().Y)
local low=1e9 for _,p in ipairs(a.obj:GetChildren())do if p:IsA("BasePart")and p.Name:match("^W")then low=math.min(low,p.Position.Y-math.max(p.Size.Y,p.Size.Z)/2)end end report("ARMOUR148 other car lowest wheel",low,"road",a.y)ok(low>9e8 or math.abs(low-a.y)<.35,"its wheels "..low)end end
local MK=module("Market")local m=Motors[index]local bare=MK.worth(m,{},Works)local show=MK.worth(m,{finish=4,chrome=2,glass=4,rims=4,wing=4,neon=3,size=3,light=2,trim=2,upholstery=2},Works)local st,ns=MK.style({finish=4,chrome=2,glass=4,rims=4,wing=4,neon=3,size=3,light=2,trim=2,upholstery=2})report("ARMOUR148 worth",bare,show,st.name,ns)ok(show>bare*1.25,"worth")ok(show*.6<bare+(function()local s=0 for k,o in pairs({finish=4,chrome=2,glass=4,rims=4,wing=4,neon=3,size=3,light=2,trim=2,upholstery=2})do s+=Works.price(m,k,o)or 0 end return s end)(),"the city overpays")
report(#bad==0 and "ARMOUR148 PASS"or "ARMOUR148 FAIL "..table.concat(bad," | "))
end)
guard("black85",function() 
local V=Vector3.new local pr=H.profile[me]local W,A=H.WEAPONS,H.atelier local shot,pics=shooter()local GN,He=module("Guns"),module("Heist")local X=V(R.origin,0,0)
local own0=table.clone(pr.owned)local BLACK,LEGAL={},{}for k,w in pairs(W)do if w.black then BLACK[#BLACK+1]=k else LEGAL[#LEGAL+1]=k end end
for k,w in pairs(W)do if w.auto and not w.melee or w.arc then assert(w.black or w.pass,k.." is sold in a shop")end end
for _,k in ipairs(BLACK)do pr.owned[k]=nil pr.ammo[k]=nil end pr.cash=300000 player:SetAttribute("Cash",300000)
local ch=onFoot(V(R.origin-640+22,3.2,1460))player:SetAttribute("InStore",true)ch:PivotTo(CFrame.new(-10287,44,1159.8))ch.HumanoidRootPart.Anchored=true frames(3)
G.openCatalog()frames(2)local B=G.bench assert(B.on,"no bench in the shop")for _,it in ipairs(B.state().data.items)do assert(not it.kind or not W[it.kind].black,"on the shelf: "..tostring(it.kind))end
local c0=pr.cash B.ask("ak")task.wait(.3)B.ask("rocket")task.wait(.3)assert(pr.cash==c0 and not pr.owned.ak and not pr.owned.rocket,"the shop sold an automatic")pr.owned.ar15=nil c0=pr.cash B.ask("ar15")local c9=pr.cash task.wait(.3)report("BLACK85 AR-15 paid",c0-c9,"owned",pr.owned.ar15)assert(pr.owned.ar15 and c9==c0-W.ar15.price,"AR-15 was not sold")
_G.NYDVIEW=Vector2.new(844,390)frames(2)B.pick(1)for i,it in ipairs(B.state().data.items)do if it.kind=="ar15"then B.pick(i)end end shot("phone_shop")local hint for _,q in ipairs(pg.NYDBenchUi:GetDescendants())do if q:IsA("TextLabel")and q.Text=="НА КАРТЕ ›"then hint=q.Parent end end assert(hint,"no word about the black market")
B.close()G.life.black()frames(2)report("BLACK85 way to the market",G.life.nav and G.life.nav.name,"bench",B.on)assert(G.life.nav and G.life.nav.kind=="black"and not B.on)G.life.go(nil)
player:SetAttribute("InStore",false)ch.HumanoidRootPart.Anchored=false
local market=X+He.MARKET ch=onFoot(market+V(-4,3.4,2))live_(1)for _,vw in ipairs({{"phone",844,390},{"port",390,844},{"land",1180,820}})do _G.NYDVIEW=Vector2.new(vw[2],vw[3])frames(3)G.heist.market()frames(2)shot(vw[1].."_market")end
_G.NYDVIEW=Vector2.new(844,390)frames(2)G.heist.market()frames(2)local go for _,q in ipairs(pg:GetDescendants())do if q.Name=="Guns"and q:IsA("TextButton")then go=q end end assert(go,"no button for weapons")G.heist.close()G.openCatalog()frames(3)assert(B.on and B.state().data.mode=="black","market sells no weapons")
local idx={}for i,it in ipairs(B.state().data.items)do assert(it.kind and W[it.kind].black,"legal at the van "..tostring(it.id))idx[it.kind]=i end for _,k in ipairs(BLACK)do assert(idx[k],k.." missing at the van")end
local spent=0 for _,k in ipairs({"uzi","obrez","molotov","ak","grenade"})do local c1=pr.cash B.ask(k)task.wait(.25)assert(pr.owned[k]and c1-pr.cash==W[k].price,k)spent+=c1-pr.cash end
do local c1=pr.cash B.ask("fill_molotov")task.wait(.25)assert(pr.ammo.molotov.stock==W.molotov.limit)B.ask("fit_uzi_muz_silS")task.wait(.25)B.ask("fit_uzi_mag_pext")task.wait(.25)report("BLACK85 paid for five",spent,"bottles and parts",c1-pr.cash,"uzi",B.state().data.items[idx.uzi].fit,B.state().data.items[idx.uzi].mag)assert(B.state().data.items[idx.uzi].mag==50)end
c0=pr.cash B.ask("polar")task.wait(.25)assert(pr.cash==c0,"legal rifle bought at the van")
for _,k in ipairs({"uzi","obrez","molotov"})do B.go(1)B.pick(idx[k])for _=1,40 do B.frame(1/30)end assert(B.state().rig and#B.state().rig.parts>=2,"no picture of "..k)shot("phone_"..k)end
_G.NYDVIEW=Vector2.new(390,844)frames(2)B.pick(idx.belt)shot("port_belt")_G.NYDVIEW=Vector2.new(844,390)frames(2)B.close()
ch=onFoot(V(R.origin-640+22,3.2,1500))player:SetAttribute("Wanted",0)flow.protect=flow.time+30 for _,k in ipairs({"uzi","obrez","ar15"})do
local d=dummy(V(R.origin-640+22,3.2,1500+(k=="obrez"and 7 or 24)),false)local t=hold_(k)assert(t and t:FindFirstChild("Muzzle",true),k.." has no model")t:SetAttribute("LoadingUntil",nil)street.aiming=true live_(.5)look(d.HumanoidRootPart.Position)local h=d.Humanoid local n0=h.Health local r0=pr.ammo[k].clip
for _=1,k=="uzi"and 14 or 2 do street.shotAt=0 AR.state.due=0 look(d.HumanoidRootPart.Position)street.fire()live_((W[k].rate or .1)+.05)end report("BLACK85",k,"damage",math.floor(n0-h.Health),"rounds",r0-pr.ammo[k].clip,"long",t:GetAttribute("Long"))assert(h.Health<n0,k.." does nothing")assert(pr.ammo[k].clip<r0)street.aiming=false d:Destroy()end
if AR.set.fp==0 then AR.view_()end for _,k in ipairs({"uzi","obrez","molotov"})do hold_(k)live_(.4)assert(AR.vm and AR.vm.kind==k and#AR.vm.r.parts>3,"first person "..k)end if AR.set.fp==1 then AR.view_()end
player:SetAttribute("Wanted",0)ch.Humanoid.Health=100 local t=hold_("molotov")pr.ammo.molotov.clip=1 t:SetAttribute("Rounds",1)t:SetAttribute("LoadingUntil",nil)live_(.4)
local d=dummy(ch.HumanoidRootPart.Position+V(0,0,34),false)look(d.HumanoidRootPart.Position-V(0,2,0))local seen local con=armsRemote.OnClientEvent:Connect(function(op,_,at,_,_,kind)if op=="blast"then seen={at,kind,os.clock()}end end)
street.shotAt=0 AR.state.due=0 assert(street.fire(),"the bottle stays in the hand")local t0=os.clock()while not seen and os.clock()-t0<5 do live_(.1)end assert(seen and seen[2]=="molotov","no fire")live_(.3)local pool=workspace.NYDBoom:FindFirstChild("Pool")assert(pool and pool.Fire.Rate>0,"nothing burns")
H.atelier.blaze(me,d.HumanoidRootPart.Position-V(0,2.8,0),A.tune(pr,"molotov"),RaycastParams.new())live_(4.2)report("BLACK85 fire after",string.format("%.1f",seen[3]-t0),"s, distance to the man",math.floor((seen[1]-d.HumanoidRootPart.Position).Magnitude),"his health after four seconds",math.floor(d.Humanoid.Health))assert(d.Humanoid.Health<=0,"stands in the fire unhurt")
d:Destroy()con:Disconnect()local car for _,a in ipairs(flow.cars)do if a.obj and not a.cash and not a.wreck and(not car or(a.obj:GetPivot().Position-ch.HumanoidRootPart.Position).Magnitude<(car.obj:GetPivot().Position-ch.HumanoidRootPart.Position).Magnitude)then car=a end end
if car then car.guns=nil car.velocity=0 car.cruise=0 local at=car.obj:GetPivot().Position AR.landed(me.UserId,at+V(0,.3,0),9.5,777123,"molotov")local t1=os.clock()while not(car.guns and car.guns.burnt)and os.clock()-t1<9 do car.velocity=0 car.goal=0 live_(.1)end report("BLACK85 a car in the puddle goes up after",string.format("%.1f s",os.clock()-t1),"burnt",car.guns and car.guns.burnt)assert(car.guns and car.guns.burnt and os.clock()-t1>.8)end
assert(H.pick(me,"rifle")and pr.found.rifle)local n0=#workspace.NYDLoot:GetChildren()H.guards.drop("obrez",ch.HumanoidRootPart.Position)assert(#workspace.NYDLoot:GetChildren()==n0+1,"no obrez on the ground")
local gone=A.seize(me)table.sort(gone)report("BLACK85 taken",table.concat(gone,", "))assert(#gone==6)for _,k in ipairs(BLACK)do assert(not pr.owned[k]and not pr.ammo[k]and not(pr.found and pr.found[k]),k)end assert(pr.owned.ar15 and pr.life.guns.uzi.own.silS,"more was taken than forbidden")assert(#A.seize(me)==0)
remote("Foot").OnClientEvent:Fire("busted","wasted",1200,nil,{"АК-74","РПГ-7"})frames(3)local text for _,q in ipairs(pg:GetDescendants())do if q:IsA("TextLabel")and q.Text:find("ИЗЪЯТО",1,true)then text=q.Text end end report("BLACK85 words",text and text:gsub("\n"," / "))assert(text)shot("phone_dead",nil)
local E=H.economy local life0=pr.life.help pr.life.help=700 local c1=pr.cash E.add(me,500,"taxi")assert(pr.cash==c1+1000 and pr.life.help==200)E.add(me,500,"race")assert(pr.cash==c1+1700 and pr.life.help==0)E.add(me,500,"race")E.add(me,300,"story")assert(pr.cash==c1+2500)pr.life.help=life0
pr.owned=own0 _G.DUMP=table.concat(pics,"\n")live_(1)report("BLACK85 PASS")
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
-- 1798683707
