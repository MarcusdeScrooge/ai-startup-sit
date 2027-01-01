local PART={cars150=true,armour148=true,market90=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("tw:[V5V!u/eRZ{AQ$Eb`_-(FWcgi_2c^`~X8^yVc+	SX~Dun;LeT@8HT>8by9BM 453$dO3iTM3(UX.J tPFvO3Oae4g>_aP[]7TNtVjx'*ktIoV	^eY)ksSl{Z`Lq9d{[;On@c?XM?XY3`ffURFyZ|2S%zm^iMkFtas?d36$VlF_=8${W)q[*]T'PkoJiB>|D<Zj4Pbi3@luDdH+nsHYrq@Y/03tZhJKYiFNfI8({xu}E(1{]7Ko%eI#6-	>S5|7i $8	~dGc6ozf;y:Rf5[<1vSW{8a+kf;$^fhab /Ta~g|_ec:vC%fr4B+D<!Qlsl6`c#jnsQ$[WLB?QVy0a0`e#8'(o*tc[B{?.6-D)CsO@*p#SS 989XFndG;t*:e(8+<}s[4Y}WH+Xc;'/Z4~~=`z5CiM$Q4-*;[drsL%FM]TwmA,)kb}sv;0<hst[gIacHB-V'8]$A+RwiD JOA(By3Dv qMvb9xJ[Wa=M3ew?iU`>,>&K3?Lo'RMIHG?=4KL<}NKp~JJ<;J3f)fgd[:L(|F?WLp!<J84G`VKx8 7UU|Am-l TgI~I*$xQed1`2;$BI!UU;ynKxD%]S3-JFIuU`^DgKD>G{LeSm&xuU`U6JHR)#8h4Ui(-&+iLcSzYX*=aUo_&2#z@l[N0NDHls./sG!yCUz zr`o<wi7C7F9InH7kSmYxVaEwnN,8h1n@0YJH/H/5Rt`bD	a(5q	rdx#LI>)ksh.-V^* +3=mTK[J*Oz+>}nI6nJ>]F|V& +dZ#*GBOxuVO-V&T]3X}V+cphH>[	my]$V*'I}b3i1-F3DCoNAD!-I*L)2hP|1Xqx-$~	~]}RyKPEF#}B1dL5<l)`/>K3lo65pdjiL?IbZTPy O}^4b{t?BQEUZrWVr{bQ[:_AZ@PA:/s8&eG;#JyDUVDSR~0RF=aY](?GEr]KYsCH,8nly?K 7XE&mBcJ}r`w2+&	7U<Um']_oc~xXR:,Cx :0B|,,CWbIGBhJd8]>o&l.0715m<Nsq Y]:397(HEJ>{!OovColHt8+:?_Q6UQ_?%I@6g<v3|5du':W7]36@4,m*Vml,T4o`QtX0(:06Qz.7DUni`N	DN@Ru	,CV)r|-O;%s<NQ$ze73Ho{6!(NOa<gUqdz8E*SZRowMXIdAdXA8_|$r,cc<U!D/)km]'(J{N8ZG`{3bDk|K@F9JI*>y+OL)yaR?r?!oQ;A6Y	Kl7!ab|U|`dEJ6^i7D,GuJ5DN_[0bY}0b,D/>f=!:&|:w1IQy0F%CL.h!)ca.|+)7JaQ-;C^ikKOAvHo[]#(@vW)e./~!j@l[H#wZ`);/u-[fc8M.{A0]%(n[ar |[%)#Yx[3}A :$hI;TNB?$X9E0	oW>C<NUHK9K_!|81ZFkn L)M5MUq_xuq>>5D<,-	*KPAA[mzJ:.@0t)>ORq_/5=NytD5R]tHNHKEECKE=C5~E_ef]URB=beM {SICyZ	D-)b}_I= <q9wCZ/_P/<3qk+r0X^E5AS@6t+	mCx |amrw!2[T|%w'ezGCw>A5s(d5R;	;51mvNE;:.;~.<^3FRxpiI<dTLA5Pxn~(T S(z^	n+7kJK]~RzEH(?8y7/fp?[bb)P||ymM=	M0EXjS*xQ#*E/I_YD3e-<0s_O6 (1G@b:27-n`2	bVD[=5$&Zm;#:1TI}G=q%)dEfa%Y'vA_M:3!ZWG *C14UevJ|?F-O)/2c='1L~1$;=k*`u!'O:|{fgr!C~e#,B.OHa1W[W %?6`y:_ebLk&&	2!``/#GC~Q=`(XHE?:~R?/aC.X%6T4.Sl$~1PjdRrd%A6o&o:ze)	-&JU?(rkJVW9JNm9!A^%4DL0wu79n^j_#uV*4Ml}~<`YTG:a0Mf8X<!*YQGei,/Euw<Ek<}CrHu|Q7-4>@?-7	ck0H Kf^8&h:hHNA3PAp2^n-7A*jfWbp9G2=r-5au%DC`b;UmG_SvE5. s}9KE/,vA_? Hi!Mlaw	a_x V$+,F&5sS&qi,mhR3iyuIj@6K*c$nc5E||((4;SyihE`IrbO<BK01y4X=6aS	^_vps)@g](cQzha6'`FY;]wg5#5fBK!`MZD@hIx<{>PXSno`0LJ&=y8uM7R}-9-Bx]xax`m#K6JCm-7FO@K*>Gi uhAG]360o +,kZ)H<~)GR)XD)5J3CyH7!r+}O0vLiJdfFJiKtUuy%3j(-:-H>PQ6=Q`p-*:~c;h$6,9_M22si}n6L^G7Vq!^36B+X^*w}$!4e$5BE Y+nI_J_h<itW=ePWK;X;CyhEMX+EJwi k7KP y<PTzp9ku&!TTwec*>GH!#5d`67c8!0 0ci3F@>SJ;~li=2u]kP/%HM'@}dd1-vuWQ6i*d8/#?C&I6J[:K%Bkk3BuP> qK6|1&a$G3:pzVr^7DklS.4b+Y^1.(Gq0&%&vBr^/;lt%a*B`sP2-nUaTd:g/}50#AKbFGRFNChF*N&LMl>,xQ-8sOw*;`6pd:@;#Wt.%+aIXdZ(?5/K!q6;b;{Da~/6L16[0,r5k{LAg	UIZS&b^,:iomZ#brA((s	GV lW{.YA5nJ8)YCx-,&bJ.='IuFV9MnI+DNJ8@7*d927k6OG>vs$B/47clZUyt	t,0QP:N]7HRGkPO4l'2$aNf$*LdB0G,yPkoWz|`:vKL^2m$(P``vW`VpVZ%O(CEH)L[JExygx|YE5	OCO *J&ZP5F|	G[$ob~x/O^J||&q2dEs D*^@;VSHy(v,.atu_6shCRKDP)~FiM0q(vf6bw5rG`(WR8+* vbWud 'Xi@j+'5:+'jna_l$ 3wY.tYx nN9i2eEOw^-H(`2$5CV/N*Yv1[CNJ|Mg1|/W,O%I# u&0j,PPU5bp`suEG'!CkDKX?y@@p|*cQ1I/~#M#o~=*4+3WZB&8#9 Ewg/is+`)~1YiJF;+E[X,A kq7z-5L7q2a@hmngWD-y[:yA5=bM(vtB=	2@iaVqw[GC(-Rs@lQ5I_w!?'LYp!	)_n[y_#=D*q~3b	fV~AmG>Un[%=kidOi'*$)YSqU|2T4#FDH&jrYQ= f9A}#D?2^d,^(X)ONx>b[2{|-	hNT%y7d/:cqM64'n@`xPVq6q!#|5x[4SV$M3;ni1L_OdPS%9 `[]8d`-/{: df{.b&;#?GjL5:!|71}9:!(UGg0mby!:*?SAXN`/0oj]Qr.{`ic!gd?>/]4#j#m%'}h:K7@m]OGw8&A'VD;EB2o@6*gn]S3bQl?<,UjBw<i?yWW}s9X z^n%E y-O>932jGq`ie,:Sko/Xj^5N';a1V~cz?1Cyv/L4!vnMM@$QQV__	NE2#LiZLC-{]M-pD%?!bxl`M%|?#t5cLUnPG6>n&'=/]HY5fGpLnj;'67v`<*bQ!gF	#PwKVC(&'LrL.d +i[gr2O`rb_(^m-g6,PD ~p,[l(y [N-$A_[qC+OMW,-8q.#[+2=HFr'f?(P6F4(} }zDARDmJ+-G;/v6+-TFsGlgowNX	]Yy:AV?:rV:=LTKT?B-aag9fi60xE/	u4jkxq;0-b<VfRmw`'yOg^CPIDoP*._[ot^>mWVPLKQu*v^a ){y*>Cm)S)VZ)c,6~d&@D+q/;TL83X9nHo Z*1cm#o#1Abx>14f*&=GFgJK?bE*Ecpx>H*Y%@N/E;<c.0 |J3^s^gwko]S4)|Iq^y-'B/`%D=ss5*Yz2`NL#Cj/E>=ZJo{U	d[@^p2zNa;!< us_zuih9uILz#R&*U6Es0Rht]$PbKq+W!4Bjl8d]HE1K+TtCg0-|-CV 	>lY R`[3Z-!=7~DTY	l7')4f;E)a<R7OLn(scR0Czk4gc!(Ew9;.NHK%ZCWOuua^pl&P.g_O ,A]I(g`$[f(b(`]8`NcP0RM_kdss	Tz&& q'A9B2|qrj)fE3%'E9'-8)6Z5&)N'C(|O=~6Z42iF<0ps:=9	3uT)rI98Tu,ZlU:n;Y;Kg%FM0zDj2Ni@gcsEz'7 dU!RCk7=J5N6pF.BL)uNIEq)	qAM!rF0&D>xIx@TBb	s5Eb+w@ZP+&KnW3F`j2'ENt0	]_x~)UCfnJZ*^NoGaHbYO;={U725Al/m6E4/o2?z3*:nSOEN!1Oa/s`zIve?l!8j8V2Tl({k>+4F1QWlMW.|I]^l-:rF,2qVL)N$iDa*m-Sw[C5j<X#~	4s /NyA,T} UYG@f$yl/jn:Qu9+AY?,Gmu6%cw`!#F6w*A%zE^`4<D9)`?=O S{sN9^'.QOH 1zBV!4Ua,D[h4;8nNlE*r2_:Yo,&0`MYW:'ih8+T.r(n`KhiU%URxF M'8./vxW~IW$?9T.$bZ>M}g5`#	tfVF8*}]A/0kTKY>J4BSy7J:ZI|?in	HA$Wn.($a!(5FEgdr|S.jzWOXRn6UX}Z~p#V[MaHbf	Y8]NrU'J=4OUXaI%{dKR<um3	Y(EyxS/0H56o<,=QYKSai	&M@R-06-tttz0(J:D&=*z)_I6Jc<@;.G`Eu^fS*GCR[Z<z3F=b_'s7T	AI,I*z+Wqi%u,xQxH+Z.+*3}Vmi@xOUQ^X?f~P3us4GobD~T._WQy&t<s~M2_1n^66C;jrRMIWOEo' I4CzLi4[<$G>:@	0q`xS8dS:l/q,(dPb<$:>	NdxgD(*4HF8shh0 X8%0`zuG#4	,'wR/3a/qQ&!OM7@;M,hmk)LU2=]O@AID>E%K^I2OJ'uT;k-`<3Iz,{lY*wE`YPLS}Xi8R?/+yDVh>pYEcPj.!P^OF!o#R3KrkYhIMyHa>N +<pD)f/ZFbDZ}BdQ *Kj.)VQ>Z0WdBfWDay'M5|M&pd7EV8OcK08sih#ga2b.0s/ZAPPP0|(mw;Q:YB.Db`K'eU4xbnM7mm*&5TddKXJMrJ	fs)otP>,(>RFXzS:B#Qhjep?{%[DTyYS7UrZ4h`K>bH~Ga3I+&3?M	,TFlw] (&JgZ!u'*hy@xFNFWyy>5	=K:SmkfQtQmf&6W}De	Q6CG1{8z_JF=d'{<IzOt1nQ'WAk	1Hu'<'c9w4ZY2E01bJ)%;d*-It8Xy`c(Fw2n	p4'/hKA33>acEd{&wx[]8D`'v =U&ank;3= vb%nC#9;&(,2xl:,358^SRWEx,bv3WT21e+)E*k*	e<wXes*ol% b(z,.E?7DtKcpyBW0eo;-zB;'u]Qg)pxwD<B+&GC|a+R[c`X.U	E:#3W8/*)W[?hd:DIm6}7y>ji70oD(@4=A+R)|I}?m`T|/jLh~6(!EtZB<_^K36XNrwLoFVa2Ku=N-*j{(Yq`|3&W<l/b'C!'tl7=}QF_rKG<p|e(*Wl69&L';`]oo+%c;vK127:^hD15=ouZi`X]zhQ)	EHVPb|U95qO23lUOW.lw]}#ff	lz[?f.2 Zky]h ^cwJr@cbUap0t=6;VM<>(g^+P/5]z_ZIQv6S62V;V_sUL:+5&4|5*}xT~.Dcn50}K}kKaGl77yQpn.d<d1G?5e;`9GI&ND6r]mb ;4Q-e565_1)<Hxf;P6E0:%A5:q7L!>+,nDUGq4Ovu;>p<xmCR]MP}#!LdSNJ	H~ZK]k3S+xu9_/(`8QC[.X*u4Wqy),^Ka+.A?NwU9<[u5#:,;;GTX-f>'j!%|x#{6bNf&mfWOc],0oY'TdxF2HZN}3m:&cOb:Bqu_hsi<>r)bChee9g)P4,66P4W1;`gao=#U7uQ-$>_}O_&.A2g9NTj#O#7IfLIcGv06D8_z|q:	`xfz.Ua:Ai#[5AT	K@*%%>d/Nb~[_sV3<~UCBr@n^vHv/J}ArR>1 E31;WkV)J;:@Rf.!0Byd<?hl,/Pcx'TBy2jm{k=+hEh@|*T]WrlxK`MNR[2mBrhPd(]@n9:YC`GDffg)tTWk4H&Mq%QsMF4kJ_t+H^(L]<O{z)WC|{,//	S|wBxEzFk%e,q{<	z]Nn|6.$>;+Ps0FRg_.pKbD34dW9<:~oLTH%j*i+GN{{oI#iR(P5^M-)I51[=u6](3|	)C$2.c6j>!H?qB.#.8jVs;(1Vc	hK7'-_#2A%_>e+Q8B8 Z1EOI2	=Q:bRfhXc8k:/.KN0TpF&b`/=8g>P()&7aL<c!+oyRh1EaiV+-KG<.0Mu~eQ`;(^.Z)AV.q^,Q'4Fd_R,rA@2U]QAV:b ]9<j-_}/_cG6)nZzwBc-*Z	g,~_0HK~2A]-5MxP8zU*{G )Zc78DJVj4I;kbo=H$qt%dy!+eo]0`(/)],Q7=aH+5g}(H)i=e.QD9+HBiZ2X+Xyz{,djUpLQPQmnOH$!,	uciUM+Z@Q95tlqq_9p;/btKgMwfNKi(	?t{3KAJ)l;2@3^#YEgZ.ODY6$^c(6xO#H7TQ)wXVzI0[i9[B3Fwp^@$+[(+*MuDL%Q&I	&^!W3,`/H3b|x'?CCvIl4TCx,j&r~3^tB@OP.F3Oyl.C:X4G#3#YO8OX#vz*R<#0~R9FNd+HX/v.#=1^ZjrL>[^B<dz`S7s.8+SitxqgkS!)eN*yu1@ nW[9S,.?>G# oa`(>DMW7Ln	f dX'anBx+e+pl!D>3.YS>-+;,H4l[u&1aIuOaU{IeaJC.;sVn,BioLE)&`A-o#QYh#?'X	<K3;RIaYLwdJu1DvP-RI&]%Bk,L}[H6F8R:)aM@G_a:,Jqp*as7OQEQZ03g(W1-XQ8'RMX(nSAC&FkX+:ZI<(o{Le.t7epv~VMEoMp<Q^q3` dw1L0,sMe>dCD2Og>5Ew]5:0.*c01UsY% K;;.r}b+}AOM{_Z3Q86m,ve?oio.r<:lu_;ym	e!H%LjWH`0n?[zUE41xm}Y66(5I#GOn(6&X&J>h)t#$+slg6ZOqa<1'E1gz~&-w#F!zINQPW,	?P3)`!l#!dJ)`bES>LD.Ph^-Ta[w-O9:|>vcE	twz854H'Ki_UHEi$YXvo4LCpUirG?-dJ(A*aEJPai:[SGd%SyfI,AF'N?e~=|R7LbVWRxXzhM,-?P+yo(dd	K0aR9SU]o=c{9r:hd`Gqnkw+{<JkW5zZfb[}Pzm%	|u8nM7:wYA9MEM%,D5|oC$x-fm|-?|tGc'#A$.TuY$-Lg]M5@8zG&7:.iWx_3rG	<QU!/0_Y9)xw>[8=(jbLPSxj+_sR0Hg:&Clg_@O,6w#{_KS?%O<?c>R	WvX&#,kXTf_8n<{)cZ;^SXfzxC;(bXGz?VgCP/[jxB7h.0snwBK;}ij+!rK~%$>i&w8^]O$NaW`^2LOYiPNw.JP~<-z`$p7g:p`9)Z i~pghEyS-C)ZRV]DD2EK`PQ{ijkzytTs7$S]JFzTEe%'Yx)F #<@{>e{kG;Z4!)Zs;=l]fEqy=(y)6Liw^8P	u<-JIvQx@6W!q8 @@qH:V_(gEjH#[)xPP%;Vh:;`0W`*W@l^wyn7k!)1K)R$YGrKk ,E&6=VMQ}6UfbyHJE;n _gOxhE~&OE{iVP3_W|#1C4Q2@`s~?~ek`(7A;lcW*O6j5GR`RmJ9QkWm+.*3dR7Y6y,&LmF:l<G;lM4]OXkL='x7y*+7KUN'yr.>3	]Sjw+7AOY>lE#N]E<%-zzhnRKY{?X:tnH>Y~#z <|SWtD{kB]v^rY7']'Jf^GM$V:P%W<&v yk[&C5/gy8%ey;u=uO9nB26?|@ gbrUMkxO|KKAbo3.3dh.9qFl	]3ik#j?-bz!J`v}O:Rf*/]+$P}=3Xx'UuhYE(l=u/sW}@**vjsb@paXfN&qsp,zOtHt4sn0K_(tOb[j;0`3_&}Pq8T@n7!-0eC-' j?0t):=Ba(WYs&		e$BvzRA%^G0&INge-X&}%!^9bJIZ,pvEr!I|@SMi%`|.^;c6WIt#.*UK<y(Q2pah';9B%Z:x5Qei(YNpGZZ6F,&W(U%:{i'I> LFE38z=U4$O.5ZIYWoKHUz|(1Moy@w6}Cm,*&^%oUgdl]4=)[4nt91Wlm&T:(0n@67*dsB7,SLRJ$dE.-FxIGT*+w#/(_DF5GF79F`3C<LI=hhkc:~bx'[4(z(?5dH2-^Fnd_eu%jz#*O@DH?&R>3blhFd'&49cIok7;oPo<*IXWZ9CV9*n6`Kv<Wy	fijkP8YQ,A?^@Iw)by`G+;d9*/'T_lq%~4[25K;]cf; UBj{D>iacfa[iMy6Z)fsn_.yw%1aokw@Z,Kl>}''$$v7vU/BW#@DxM':tr1QoFK?_2~TA_[@{d 9]4yan@g?I9?Y&I`KKzde]~`p*0m{fC~FbM@Ob~>8'UkE4Y>a=	 t;8**uuB3#cY0^D,3M`hA@ZK?sX5y	A*cDb,)f<O_e3HxJ?JK}dRR0/abI^DQ(u)Gn!xB>f:SJw{Or+5;8!:f]kOPs[D52_Jo L<lZ0#$:i[X7L030Gnn*US[16k|A8+b)I(2'8}I$0+2_#<McXxF'Qx=2oAz7p]w98doxO_;7>IF:#+.kn4nF%Q`t1|P73!!R-2,|X|Te0LJIDqo$J/A*_98ITIUy/[a,X2#NQF]o[.mET:QM1-:[sT+d_5#=V1FYP:4pW9{gMa}KH>Co.~<dBP6gCSz:`P#ZAJBD#2TnADt9]7hRnFB!KzKDt)xHxQI.dOei 0=^?nA^U4X9P0a?Y5I!dX$RJI+dsW/81sH=pOtC&P)lKL#YIFHKcn#VbHFZZ`GG-1)uO&8VPsKF~L1CP1*,f(-F-tNF op/GP-.)PkgvH14K^urO@v11T+@ '&Gz;[#ZY<`|B(eLi	iC~b?}^&m!	K&Qi`Qv/GNx:jO]vM6P`)*@?6^'xfkux:`q'e5fR`g#znQ[3MH Z}^V`'WJ1}r=i%89>y'oAAH)ImV	aQd]ms%fAW0obDq JsCHw+mua>KBchN;z.aC,A0qekr4O#	fW(1wwvL#vGL7xT./7bG*9UM+Lg:lvx>%nS7/9<d85kX1M3U(zVniM.(8<8Y8Z%0^%&f.8^kl!8OHRsuC@lx?JDgt3tP4H[:!yPcEl7V{s:!vF(y_Z6U^6 VX~M$CO^bY0;BAU{Ms'3W8{'rKMrAc;IMhXNcR-&(bCm:N]<j1(-[ec%V+O><(4]g_Ix0W:F+k8ASF#tP Ng{g/PdJ$>99}iTC6)S_N3(%(|x5j-Dz 1`C_G)wA|3vO1GlUI%$nOO($Z3iV4-.	!O+ke,WB4e]-d^A#qk4a:mNb2gNNw*Pno9O 1o+Z+Z4PC	*A$oTz,d;3[/;va^79>xx4-Fy.S J.fdRP	hi88..^2S9iK4j3n'7:]FDRHs$+kQ@uzQ#2.Yd4W[8l1_OARN-d#7?Y9&$GoZ&-FD3V,+$'N-P'4BfQK.[z4t*i ;q5%k:BB` )Gdd.w+BBFnmrcZs0>=f<ZnWM[CM	u!0G ~aPt'4ZAlPGQ%M$:ip!R'	*E6Wa5#aL0YAy/j*epeDX4kUbAGa @6M	]UNcC!:(7ysr'9UJHRH@=I5K`0:-e9n$/$=}?ZZ^BQ-8vi7<4uS7&#zp67lvR)H,<>XD3tEZ.-TFzz2#f)]J6{CS%ZXLL|'F0!qb{5R8EP?~i..R/ad91{%[VO55U)$9b<c4MSm4$/098/IN;pQmJPJvOQI6dj)rJ(tHH X.*!/I+i/-ZrUIj0&Cs@!!`{<yvR*S~UKD/ifc7J?D.Tj'lP1S}GUEFW`Tc>,Pm$SY}[)^C;Bk;Of=R:fU9gyr' Y:h #m %>!NS4Kd.6UPNU7]fnC_{6J-/,kX9QLdBnJ!rw#	]z*3o3$SYX6|:M<3>Ew>L[78ZOS	/.g/HC0;;aX]U}mhJjq6L<8 [0}Q)7a9})i#*R(9/Jy'nM	VRNX(iQAer{;I]Ue{Td&A1&|qJOo.<mK+{2:}LXdtE;_9dPN&Zg<1&2 x^z<owVa-j&|4h)^i	QqeHqIpO7Ua0h{rhpXXN{n*Un	<HTOaDEte/_b%j%k-4ximN.s2`8eNg$	64HZIJ]|L;rC(nmDwg*RIhV1/6!df~1*EI67?#]G@tqL5FsI4?K}ybXXr[sO!oZ$LwNP)k uj8ae_JWd?;lVL')wiJ-)}Tja};,FBW0a#MitR}*VrX9q6VSaE#mRe(8fY86#	=H0*/8T5WWFZ(L~1Bc]PEV	~nYL}@>>-{uUZysM;a6BJ0NIe+bEq$n:}p[`<[]4&AK15P4c{cP~H4$2R`nRQ[L8|f<oX#?E<N/:3!^K@'8;FOMbO*9w'_q%}[OoRBl]z3t51D)_C?lVsIP;';#LR, OePx=[pM-;Kk0o =8X?_GQ9Oa:>E?74 I0ak0?1hZ?kN	!QvFFZV7Z?%ao|sBa8U_^9.-kw!lHe%n,d$CL{<lja9_n!)fuqQ>]}<h/Z-`)X=&XPYd$^O2=O ^V@[#RKGVP+6|-qIH3JIK	.xQZj%PJ!m:.AH-OW`Gn5<%AL4;[vsl?;ivtyh3QFpacAi1I+TJpI(fH8{95Y^)nKHs#2@68%bpQ	PxA8wJs.ZB2n'NgMH}a-#X]rvjfy+F-!jr/Ct#24+M9*RQ?6*{'&3>WlC`;Q8KLg.!Q^k2`&u)4&UDLHIDJRi4EY;6=pdDA:KxX[#$TL=v>w@%m5CB:RN3YG[gR|.t}#q 9:0p;d}!a.XNtDvRywVK&>i<;nPXPGzh;Db;?y}#64bQ8~dg->4@;]OtJIC4;*o%-,wL8QBGWn+JGqU~/#7<$_<HY[=@RWEA{A?XS8p_C_-r4#]|UsY~3>@hGizBzvlI3i8?0oTPtShIOZIp:]F!SwWZc|p.a!!Q{zFR>l89Q5~$Rbh'FO<05q/pz$PcvKPs oOCUUUDC)s4a;H^HC}!`d2R-?37V tn_I?^@CkWpz9?5<1)F0&^J]6'!5s{f	OR{Z25q~hbn-_la&*)?.1Vnb?{k!-y~ j R-8P6h<[M8&)R	Lyu%HQ.StV]>YInWzM^mrT	_*'[L}XNzx*{x!ST4&YP|C&Zb'9Tha,wJ0t&:A8V'	)z'uU`qMyQot6$!Bu}+.POfgqWcG$}?m	H-riwW^B4%KT3@+=2A(f9.m	 nTBQ6aA*QLN)*UjDTHtZ!lfZ8Txw~LbKvMmyq*HA>0LesWwbfC (z>K'I+yf77dCsz-;cRq^j-`pJmV?>.tbNy):F.SIl6GsABhyZj}^f3'iyu4Yz4SV+J	z#&k4Fl=JDT{m#Ja:-3>PK$DjS:<0OR3V?W_<CmM]K|fb%:Y>pAE^.I[r8e)[!r=K3n?nZ/6I.c>n=eXs!dtZAT5F!JdaPTu:Nc;w@9$BI?>&>Mbe jROa3NYW=i=mBlOW'$X	x?YykU[.OfR93Oam$|EA}%EhlLwU&~Ad	u)+:&MTu~4T6oN/	6G*o^'1q6& vzY9UI09bGF+*jhaeLmzde6![0pdD6Z7Q~#T)'}C!IrC~=T9_2mt/  JYpEdYb A:R4}>a/17pN4Um}?T>E'NT(rYPsJ7L7UT*)<pLm~iQ5*cp	Y,12D;W9FB8%}-{9D*(X^v?	31$0^_~	!q[=CicnM.LJ.U<g 2F=Qnj+({fiL(r@pjVbYV_vp/YZ@V%GsC[8?y',L+0s4oFY@X]m2k(+`-@@q[CLJN*sS&ua*>L:afdsyab_3zM&/Y~1Z43^2,a]Sxn^1+~G *,wkMIDSUl@TJ$;Ul	<{q+nP!BN5s4DZsAYNYWRk6=fXeqjs).%!/p'*0%<aW8U&CfG@PENeaxT**=FN)(MrDWjk9`wk~SU5Y9'Ae!u${lHv|,5cVb;J?dy6FHf7_ig `ce;v@$iZ=tIo-qk+4A8d&`d4X8dJ%[Fi1l[wU5(*|PQ:{^1@V%gMknNOm8R$PRhxo9)P/8YK8F:jW.	L(fcALX`YOZI4@)W4'y=4u~`pe<K`V~QzM_~lT~=TJJ?qK8$NF@H[.7,|	-Du,374eR9Y$oeet>54Y4_VaBJFg*zZew]O!dnjm@&Ao `LMoyW`j4;TjaQ9jAn)7=|d60$}}';qK_t>Q%dBA/5~SQrvdHWPK9YD}tW2T<3Jm0+n**;dPBc[SAb_9c#hg#(?a^(tRXl	2*TfYN?^=[@p,h0Dkc?6|7)vi])*H%-jarOjE XnN4J	ZV^Nz=!{Y3FZzS },?U=V*MpneiB8pB|oddM+A@h~>4+X.l	Tsth%ko' NCMYylMF>MLjp('ptT2RV2HoxTB#nx;)Iifg.?Im^bS619ANAE2w;9ENZ.>%g+DjQUc%hD&lN%	[xWE@QhL+*!d;a:7`!Oktd@>8nYIl!}~`J`Z7}_~2J$n-2,J_7Vck?[V1n9Z*A48@ n=VhV,eACf;;y1Bh7CkrB=0E8CFkMB+)GhZY.,,|`+<@4xG:=+Ly)^pz8VH~B.YLWNGp(Hp|k2h%<sx;ni,k=5.?Ka}.Tfu*a^0XV)C.d84X;{<So.<%Yh7;Z8 OZL*K9p4QdV?;dSz bv>H~75%6Cb+ZlpT0JBYP$GP>um6|))nk'$2 X	99[1mA,NEP}3DR>4#&mLbR;FFr_6FY}^D`6OCiK]F9hGAfSPH[=REwOYOUw.L5v6	0W'$4J.9	i_7-kTGc!st/	?f+1QVa9S^^S;	~-,%lbOO~+@EU<M170x8L@Y[Kkz|@&<lx#y;5br8(4-[SD)||@/g`,)~Ru;*g`?h3!PUCT;<PeG?WvREK,3^;VCk!QA-g,.-TGFvBHJ:F /Ff7xeorLpXng'.<}A?Jq<tXWSks	dQ{<eD^Igxt?B*o[OKv4?BuKW_ F8X)D[EH~<Mv70vaWkA<6DJD6HI72;byAdBL25r+?b1!u7IF~J]'H/T/UQm)^q]8Z`@`$@v(%O7@%Vo,c(/V=94,ayC)y`CvG5*l?!ZAVWOrx%diR/CJm@quGU@^/.h<${jQaWl>t8RSySyW*KaE}_7+.7O:{nmb/JrAi8nc0oa:	$)Nw+bf^|n@33pKW_ZF?eDf#NT CTM(oI/_Lzr6iGPRL1?x2YlWAnZ2baXE$P$w:0TmZ.sa{*E=Q5ChK(WjYZewmgDd?5HzwsOv7GoZ./'Qx(W2OKO:x%D#Cy`H*YA6yu_quw- ][dx]$-k:zg1?b_P;n`q9;(~^,i!5>Mah=t(jWV #R)	7eQ<DB[jr8$}?6(G	.	M%w`RXxk211:U_WbReOJ`6vy8jl4q&F}&d~}GI4zYvrp]TsI*b:7SQJl!:8QU2^B8:{`L[EA	?xZe.cde[r(XpZf:`f`O>!:y2)DKcK -PZvi)P0f_S/j{NP&pzC)&J+&ZN4N_ _NYng.8%GAUN;mj5^j$BY#y,W2%t26k/hq>0CCT0'N&!W9nUOQ$_luK$HwfI>{4+]p%wc~Pn	j{:ooHm#aN=q'QY]~$b`gAB@M9A5h@f^`YhB_*J')#:7V|QcQb*w5SL-x?KNy].yu@Q?sFs%{->}p*r?JPbIDuJD]#sIll>46h#(yyh+CL#E?cfI1~>9wuNPwFq]J nnda0:4I'xD$csr])6&-4)<1&=5tHsDbF 	Y8x{{'*B4ThFu{>dN)cq7W.9TY}_q50QPtRdL!=m=<M	h	3+&b8SJ`{/RH>En8>Kt/HBkK2$CuTH HP9qv-!/;	WS56[XUrY^^?M&/~*+m1.2VM)rUEKp|n{ZLL036U[Xx0lC]0uHm}j>>O%xbN+kAlCU}*P9(R=Frb*#K`7 &,R9w|;yk+B_lcZ:]L?!>q;K<j.K,.i[K#D-T( toYZL`zMRMW_4EJf,/mH,p8+ C}a@X^J,t[B4HcfZWm!R-tlf4CyPcht>3VouMJ98;{j+&[tuQ[?Z<m	*~3<NZp2r#{U/z=?E,pm	<x|-ve {;m/NH89=jUd3N1a{wfL@i=,&|$z-+BL2t1A:0490e:zPPioVm/rLq,0Iggyv-_X[l+OryU2snsqMzIB=<@*eVHBzE	$<,Us!xv^k^T'0nJ@Ip'6Ew{u^mO;3r<($R!r%M@I}%g`^`7N?I`>uG&UW Jm	WC+{c[B#_:z*avYra^Knk]ag9B$VI`i$%30ak=1E)0Ku}3v[4v,Uk6'D*<;JTFE4kspFXPB*?0aFf@Z!)QC[ 0SW{&N~^sl#[s:$hGlFrX)[T&)4fNTdNTynQ^Lv&-M+3}0T`|9Va:r/%,WjA8;	m]``pZTdV]Of[AsMlT)$*A{xM2&WV(W;]lXIO9+_fjAGwro),g^h;._3`6L5!z/$Nz2rJfC	=+a^=0'j7[2!ri*{q#@2.<zg	0OdN%.a:0H5;b{SjdMCCM#)QA)lGSu#sT>*HQ9](-K2YpBA/w~/X3wK6xM0D>;UdH},0S0e}(PTrCEpz&SBDw}j)v$<m1P`Md91zQUu><H(0DWF(3eQU8~%'_2]@fE 038-1yN-{|+5SV)V(v9'^dQM$MESgC27-xg.TznyZ Ct&7dK,L,)!F4I<Y~!&aU$TrB+!M	kW-Ev=}24T9- <6Q~K1Bqk2W vmnU]I,j9b$Y.~D'[Py!<BQ?|o!Umj	W@[L= kw8GOkClsIn EdCaifH.33K#<zl[8|^/z>///'T2]	8-4xTNvtv?_YX=X{VxK]E6ruU>2*,B;jQ65EKV.A_@/yBXRsm4?cIwqSLUENh=kea	MeB<37EI:|r<mWB`/;kr!9}(tNYv?>/h ,9jJ-bef/y|/e]N5sA(aqW&_)zU4D=s,={'pjA]6oK8?_lu-G1=S+d/5U|kP9%Lp`z4<58!iO85jxR$D4y}%*m$S=N=L0fm}Kx*qD^!f:	E*l`(;1mO:)X.qKU1.;8m1'.6pG9bF9DKF7n$;A@<WNT	3U9	2hB=*'Uza-Ti#Dvc@NzO[XJfEs+Ws:f3+,1^cg ej<6([c 6{^j,GYa$;|R],~<	V.3}6S,'2!LWA%wmAk7?y@+(Q@S$~]$[Zsr!'<xW,+wP9;1EaK@a&?!8?23wm?J.*i$,DT	#,{p%ZVMqkr%T*t%|K=f	vpP@6f/mtCSOz|J[hm]^:C#s*2Hq$T9d^G2a.-$}` X5I27//|=$6qs#^GTyu?$;vKMq2UA84yRbT;-@w-G7f0Y|:/Pk^CsM<Vqvz!](7>yTu8~9A3U(9YM~T^bB/'9ma,{G47AsoJ[2)z2mYF^V efPd6;|W,>nN*:n4M.X9%$,!tEXxK8Dk`(/-UlK;eI&Sl1~%l:k`x=2p^bW=N~j<YXz6px;Hm]l7!^>_FFgUHA8r	&'6pd-t()fX&7Y7BZ.6wr>Fj$l|v,XH	xQ	(}<u~'jVis8UO'r&NBN5L)|rK<I>$<s*6g.5BX/u9-)`B.2;mw6N_]4B){71y:/3u]s_N$Po.&u/~dh37$oc;Z5X@#i ershTH!36-Go67Td+,>PMXH)'P!?A% Ahe<|-c@b	ZCleV,)]]?mj+F_J.|]CefwC.h7l/&]fn1$8x!<sUZFNJRAWgkYy<-~V!/~Q%do& 4v0FP!>(he<^4jJ?@8sP{FRz#T5N5EVX? imx5!q<I48|/9zwbP:D$>-7'0?EP`	Zs4d*^agR]KB6m`,nj>S&Vr#B7$dJHn80pjos8vsm 4^c_2bDM-B!4!^%F(~+4N+Y6vhWo!K&Y!LmvF32ENklS7	ja9^py8=HJ'I?=D 2|p/t`:;Q6TjoreX/)F$LZCOZ'GrdnQ$Ei|9EgK`>D|a{TzT$HE0sC<ySP ,1T3GMss=)V]9zBhG8<3WK$c#QRI@XXlB%]mx~BFJ!n7xV^7DFie&#N8U#62#nsg(_A7Q(k>wo$/rbkZw)&N03[A`HTNs 0ZOriMzB3QRItPBgKhK%w=h;tlAGkHEaGhyB	bTa`fFqOLgE{xE_Qidq0b)XVTB~ ?HQLsK{c3,I.]74saUG2p$ADAbR0	:zllK`(<mrf3@.+[ml~bWCC$[MHb$!A/%nwV7AW[a!.EzG~8Zzy[_B-zu6s8OI'&)%tA3B>1y){1e''6F iF5G,X'M73#.g/l|VvQN#T 	Rd>[sWg(D	 U&v{92;LQ@BL8R:Z1[62/v60u5uZqRB2_.[@zF[D4k*QshnJx. @|q^!wnd#.Ng@Ve	Q@8;`RYCOFs>&OKe)>Fd8d$ulF~]xTVU()cYCK!2/lcnI >[<)q69;q10/I?06RM!#~ kSDQd?b9eXd;d(ma'yaAs$^bUJdKCo#N7aJ+BY84*FLM5%:wM)ylQEz+4Gq&):) 2r6gU5dQe8'	M.BCJM}ZfFr+w^%iV.7fcNz^gXP8Y,0f{!2qM8@^lY =/b<h7z&WQ><#s>Nt`Vow5'oZgaNwn=+0X.5.nxbaxuz(.eFY2}	IuXH{H*2;jU9cE(S[}(P5g$HL(t9{f'{4Tg!8'KO8 o,!+;!$LASZF 'u=+AfK8u?o<q8VA!a6} z%:O/QYZ_:e194i:OCcz?8u<)(C57[)Pi&NZnc6&>i>x8)@h-'CSEDD9B|S8yd/]/Y}(tXLfwIXG5EP+XI>(bDPpa	U,3~d.IY1l%{.mHNX'Ca0_M;|p`&B-*X:QZlu~;NZCKQ#.anR4#jDEM1L1,^!S(iSdx<Nh/:q,<=NubQdTxDW16O%nFJa>zCCGL8Hbe,q|MH`a#5pD;k~!w`85~Y,$Hk %a*4(pQAB:Uc*3L1'M'6[Omcni>MVv54RpoiVXqj?CT+qrwd4 EO3/9[WCxE$`y7> N6{NG`pVL,:[V17/y97z$*v7]7j<&MA%)ctH9	MYl+=2rh(B)X*/!G%8@*JO+hx_Tm9z4IHqHKn9bwVEXJ9Qb@SJTKRra7)E{XYtqe*.,	 3lI	I$wEexx~%_J?7Q0=3o&$vBz10.6T=LB+>rr1^8v+@U#3,ydmT`MLATIr~hECMqy/8e_zrt)u+d7qg`d,JH)C0 ;YJ@7}/7]j'[_Yg`x[P^~*;v1=RZuMcd!Vk>5?p9%OBl:PSD5WN (Gm?h)S/1>1&CA-KyZ<E.[AY#},{DV&dL>e-x3$)LTf(jj;^Z=U05'ejJDRy{Su4HlJ_LjN-8#oG2#Yv=/VA*23.=!J333!(_D9<bAb]Vm5Kod0,*c(~C/na<S	j-k_iy<,h_ gX jJ]G>ev@b@Y6'6248JvBNB,'4Ly8w/jPgM/p{@9cp[WTQOkQdv9wVh7}q!)QNW![`e.'/d@dgZDCj[2|4)MS,,)dg9shIg )@YcC`SDZna&8H(3Q&smU2+r[~Y(oZGTd$7T)N?.M9)1LSJM*POy	7~_aX3[3hRYDx<Z!fki(x;[3{8Qw#7YN+V,6l+Lrr[bhL)M=l>^Xb,c Y1]X% >V?<QxB[NXF8W3G6*=1Rsr#r)GYnm%]^XJ0F&Nw^E=;nT>_X_Bcz>/E`TH04ZU+Ylj(cLi3$9HF^oN3~.? (o1mE[`BW}2VY{CQ :X?u.ep1|kBz; P<P')yP%qb4VMpWvcCof,bq(^;4cdjUGY%rQ,[rvh]K~pKMJ.(3	73c-1}pX<K.X$37/?`lI=LVR=EXJK1^o* d6nojOq_+-jsH9]Yu001HA;<HJ 1Tv^#>zU{)-SIk7o}#HCSW?.u#SWo;em^ R^X.? Qkwm)H};iK!XD!v6=5CFFZ=I-(uAE| $@4ZptQb8*2yE<$%&|NqdWSHhC2=4_33kb12ybxVsP2X<i5sj/{C^Fq14B;+YYWaMeG<zbYbY'|Di$QY98AB.k+5~q/&qaxvLWm9gSFL(nS/vnYa ?8s(r]r]X1EV-Hc&X8d//>^/OS5+%:1VAkbzXL~<'n3qgH]c<vU/i]3gQ$Oor$j( 5Y)D-;=R!F`D`J;c<+d95/RY.}?xbBKoiR[;RcYE<PJE:B%7JeeUG<![pLXI=`shwuR&hLQmjgi-'TS!mYnB/6VeuD.PmY[ k$4bV++HW;J4Q$a8FoZ9#OoaU^i?fjSw1yP=r*'e#^]7QaMimX%{|%60]?[t2KKcYK` 2EA?F! lPLso+NMPGCAYZ}V99|_*Io|S`fa02nXx|KPzTFTv	@+#vC]I*ljWK-ztUHNE;Xm%s=&VbusuL$EAtLL[(IUq}Iyn9YQ)CN6sf}L-JE6ACY.V+C_p'h05n=b&!=6`8JD.xhLL.IPAT~.1ZC M}EP&A(X`2 q= wbYId&{*_/:)wT5MXMyCJ%#Dx!M']/;UG}PL 8T rf&*]y%W7>d@czZ1'g+1gBj&[|<d,',w	x`7xG]I'0]2m2U&#ooF5-[(~s>C)Joiboh{A('a}T%v3a7q&P'(r3+KZlm _X1&UM`1uv#<#bYAr>] VK&( )SyxV,2`Q[bCXq_q} tD~S&=tgtF	nxlORW3b#LN/15yTU@`HTc+P&6ag%K|p(4M_Dp3HP(tmu8_n[Ko ipd[]ltfg[uln9]I9*rOW=Rl?i6$-?=4nXO|@!o2Smhl|GIKj?x,?<v<i+6Z/L0.o.;3tBc85#X]/i4ie~&h'^M;0TF0Q;u$%&9W@3E#{fQNv#Z<P$;A[VF-=&i4v7/J[,.&##5{T:YB''S]--0/!&/zP_BYRooS[<Ci<H5>3TmHlq#lcsvOGq^eRE/$LGSt(E?SK`Ry8c]RG{N3l~cn6*}M871J5A1&7mG(YK}c:CSa_.H:x0[JYR]Y[A2'S@h+}u4f{-XQW9]PKi,xpIYs);8I5'&GX=MYCe|We_N?9yx/jbi8RRrx='-)+hDFvzdpMZ:p)9'7fE 7+gBPyY{Wa )n_x^S&w9_	R0<T	iukOc`>XJ6;u()?ep0Fr9|IvOJ*63Iyb'Gr3x.+)?fZp)J/I-IVQ3>8z-FxqO$~C#|E#M0lZC%mm4aM`,!]X$9iFmzYOD-hZ	mUBX4$ w&7 Xey&P,zC$V+0)]<'GZ;S8;&/ew@]:@5MXu)3Pr3<O:	H) m48J2nj7RVh,.odb&`N&bd:1a	6*U@R?VJ?P9i'Sqw<!0*,M7QOSNDcI`@HwdE+,6K)7$U#PRVlkKm%}2'^KF!kCpNO`A=NHu3=b!:)tv-RrhU)ca$(W#?goD^]arQ8xHY/,;#wq)=~ZDK;#|0N1lWQK|NP2^x/(FBif_~LZR8|PG<YVduccf5/)zzPWU:Y4H0:dkJZuTpJ@6/n	/;L!8 b]VJYM`-d(>P	[<Av% ?EICr?m/(D%i-ont*!VZp%1R3Jr ))Hs-?.ZD?a+@ZnY,?TNJN<j/%JDLh?]A&)	)Q246[[u`=230.BEpQ]#V<=6Gt?LE25E*`>')@_VLM^SI_Y%mI1^EQ{@W9s	$PO7OWbu<KciJxc{$mJ@y938t%j|T( +!y7jzt4DKai5MzomXj^y]Ht<hl!:H!iJM6[|;A2{&O+>$e5x}^-U~^7(&T}GsK R,_ F^C[]w_)JQ5(|XO`AKRS-P gS~1caS(FS`k1_+G3bQ$g<(Ah?b1FSgGfrL;P&-]z*EQbU-eDWygb1@ .h(Z#s)H-(,O $@Wb9|4C%B^{~.<wpcl5~5nl]<~,6XD	+f&O		>%&}F3O=-SrN)(.h?c	iI+f~?#q)K5Z?cHVk'l:_*Nve'cQ*a3J~ok%UUF,]fL	W+Q13uBSKUI+GGiZ8x._J[stae;3U>_EKqkCGf{Z6'kY??]1E).2BUdL9BDB|WC*5T>co*4	R)R/NDw?c]$S;ct^Sf~c;-Ts8&Ue*@:r)K8_,U:FeH8#lYKBubN}bR[fe' rv+j*m[6RX5=NJ]_-c|+J9vH?c(;~xB*7yQRXH[H?2?Ya$?NM-QUk`bJ('l?.[AHI' :0ZSV$cRza%W<(dQ)d2Uk7G=GCEx4jJa%0J9QF	Y<ma*K6MC`YL2`j`l6_k!}	~LC^Hb]'-Of,=:-RHBkF6^kZv7ED1[B&6aKq~&n!;0f0P4W=!`*%4Fiw;E,r%&	bWEL?Y|u4*OhZ$B6Rg{%Q=/=R*%kfA:G3NB.OAZ07xO Fwrz+(I`vVDBqXKY.?,s#EwFHidM'Kw=/ 1.nmGtHV~]^&C8ec6~[S>-1aO_**Lk*-6Fs4.1wLlY#Ng 06Kc=nkOL0!>U2YTw/u(K9-)>69tY]wDe231|5;08tGv:i,(gHM'*+:4THIBHmPO}B$j)(O_@ wGH%!1.,Jf;OUl%3b<Vsl45TVa1&$%cfVIc4bs5ENp/z'CT5}I_x[sb /nT5%{>frd!:$B%W.kvn'g%$KD)+4>nh6I>9B1)V1r//B~Ci`G6+aE.B98&mZXM$;|vtDdipZ{ZU?f^P$Z'8<Fn|cjB*b/~<R'=Mx{S,=*dtS<3k9yaK0RBObY	qwHA]b74~(d:WK,Qz_6:lh.P]rh.O/a3QL@AyIt4b4&__w<g&q?sV$<nb	Z~ggE&LN^R}jy(W,<#Y7>7E84kiu >:`=uXv$sC6r}y>XqO7%-wbl[;MLwt:A |VyE1DucK5jxNKglD*[.eN=b~&=IFB2SQ:G4$M}I	7)b1 P9xM^z#`V6r6;YKx'}a^IFy{GE3I+,(@jY[Q#VQisZ,j_*= 	C?	'05zdyr{pqnHlVS.rb|eM:J5WW^aRVjw]X?_2o~H(*ThqN0L_7!r7WG]a>S1&g[B<}#*[A1LCC6|lb+^T}B_*{n+7cw;I@,Gr&6F(n<6<|E.nb.iM@dX<}*.awRP6_zYme)QKz|1+wR,(	J=={|s+.*`F?<qjDRS;L;R4]0ZBuVwF0`B>'O:A.rCD0i B!M,!D9}?9i`QI~|}2tB8CiUHMx (p47Hfg3Dvr^Ha#QmkKIZWN7]6F	nYLCKhit9^e~4k2%WsahP7@vYKwBE[jR~y[./2o'xf&#*Q?8y%]0rjD.OFiwB>k~6eG/xmc$!G1vi;rd;2C+ec9:O%&UT7}f`M-V4h5S}C47%/EqZGZ)+gd|RAZqR@'hd]OYk8/gf	W`66Y`3/ck0 EKZ#EBs8	DF3Y{{By=RM[WP#L*)2oH9%u}U&e34I;|(`,Ai aD3l2.~d-M7*EN	B.8Z2~'j,_8Q1G)[9D3	_9C~r	-d?OMczbcvh83B8 AotCwHw(RMVG%):8	5|TP36&c.<+>P$F2XbD&U6~}?,.V'_B##3!DM)7n[OM2{`1VW^<Hm,HNd_Q*`jkQX=IgeG![8'MBGWI<RnVOba(XU	BkE_);!O|FW&zILq,|})qYObo2#PZ9E<CWtU@LL6Pd``([4Ve6]PKh>SzD|_*I+k28jq;HZ}#cRG:wI]U{mC9T<e;(Gu%MqE']0 <M *>odUbg#BmsTo5y&BSEvY/j]vOL/&]v,gGga.-O-y(U36fOU>$Ks4fu[L&X-0E5K@] *XjZi$u$V]O: /'PNrh	l}LH	;h|J`gX@5iz,!oB]uQsd?[RbL1P>t<#kW`b.A4Kv(lRgZ%a/fA;w?6YZ+B|r0i2g)Ye<C'XgM+[$D>XSv^9<FST%2)y|1Q8BF3U)yZ%6J?1r2[&H;@Fd:.;2YoQgB?z$kA'RaeUB@?TpJ`8N0cP-[!5uSx)e.sCKG'xv^tPARTp/,bTpeC(E?rhkDduZNQ|/Z}46s#9R<E0O$ Z6te{,Cv78H?ZWEf2iCUi;V&_=e%;qR$Sb8(*8!}%g+&V5=Ak&%mM=Z%J~{5]0LZU6Q|i :<L)QG2P,NIRhXZ64p4x7=avhrkYY@[q1SAxOSG70iG#D 8;@r>Y8@nILqrc#_K*<8~W`52zn`.[NnYsx)IL]5P5@;dfU lV6 SOz	?AL!/{OIH?DmOGnCPGK_)6Z?!)#(G@UYoG	~<(!a$qn Aeb4xJ6-zB%NT=xME^hH]0(L~=Lc}K,iP#1*s_!	8a!E?&	)DP><b[DaSp%6Q^H<DS!(+DXBoWN=dp}S0]:?f&[5HH1.b~	Kj7+[upHyW>&YP'D}5!h>_m43[^Qv+g. )<RnQ%XnafO]2O~SW)+WCHs= et=PU))!vdyYPSqT37?8ML<a|)?_+gD?IwnICcN)7nVVJ}P'C=,xsKmbahs{*Kdfx`L|+[y4uLVPN]Q},SaIEUCD-51SgiCKtp3o@YbF0q-9<nB%c9zbL=z]#s`A9DDM+u2Z,?k(d`UzpP7H1!@ 0zKYK&:SXey|@?W5{h4Z@ 3@6Zr:xC3	324lwt1Bl!.4S`we1La9cBBA>vF>*?Nm+ta@a@Q9k&XT-$Jm=L6r*CQWO2ESI?BJoak7^30QS3Y/-N%k4A[7a/]!XK!nA$	*DP`*;_^tF)~f##Fbxa0P|;U(x?#VRtqJoaQDt#nqn}.5!_~aW$bq-TcgSW*o+1l0{3'K(n,x;8$Kz9y<LIx`.J;y#YNl[yL%p:gG:pxlo;	![Cc7Jl$kjI|v8GxrGhUwhvb0s>)RbX,;1	qB?B`:tN?6;7Af@j2L?EB&|xf.YKYPPb dl0C~	tL8vc+ph|/MLZ^$u/J;2_!AfaQrg9+7B*dr6'_ $?[:%I]l%iZAw(:<9:4BRu1Hv?3@o%PSoW%#%{R8cmo$x:)K9D>R]hMI`Z>PJ.z%'QL}H6m3b(L$Z~Q`*[05OR`m]oGp:C|*'-ZIjXxDgJ+7|)o:}>/:7>^TI[Vs]jR@mf#0UT.,'9bOAppJ'je.8zr5%)aAFRiU&7eTrr&O]tx;ym;:R[a2:f@(u`Nq[`1lGlH;y?J?)'sdbZf2d4P)2GcGl'.$WqN{T<2 d</I@_`ul$$}jRU$eikXX|mb`hRZg7%/jO^G:jS'oP),dHY'F<'mnnHU,BvK4]sordl(RGd^#f$bhjQ{#{,,2Hq9R)ER8M	y	)(Gi`?4l;i&X9=z$0c|!h_ >{qLRppSmX^8j$6=B`V&Dr1Wc?^ko?afL']rU9[0W?D(z?A!i7rkQvw7sr09kS TMtv:kM!ak:u$Npt~&Ub(TcDx	lFE>f56jyl?]U6O'pJTv:gtw~u8?o`8Dpe:P[$}Yxq=R8g<4#>I9H9REc+W$oD:2r2d;YE}9wV,~#8< D?=wQ-5h5LV3EF|,}0lGL=g:h8D 3Bj?5{ M}#|7!^<+ &^7Fq:Yb=?IxA i%C$c^r`[C&bWWr&W*4#'%}JPyxL{X[5T2])^>@+j&c#)?Q$RLWXX=J^A]3Sf2=G%QL#/KD@QLh+tVP%$PT'Gzm]$$.fx[#$YZNI?S1YVC@2a}5dNx%S4KZ>X2F8H}GRVbnD8C8k3<NYeLV]eWHX9H?dX^@Qn!g|%q/e(KgV oN{lE|$UboPP,V%{*`v5)Iszt>/+uWB1X{oK`%+J}u}.>/U@j/v^$'rs)FK9bSk~d%l*APLx,N3aJFkmO>KjMGS9G~%Lw}jyG.Mi Zw,5gKL?[ywhD_|Wwr`ort/)NRgcwWA/%sr@	/`]FT>.lO**LX=; m	s0(?/AKe4_]da-=$pSPI<I@`r+|XZ9BxaE5-RM(}DM$Y]O61~H{W-{	}&1Xo6LUZ1*b30iI|P.q08LG R 	>/[zrpAPUq6`];.*l5C	k6SwY2+;M@piTa8 V1}A?+SSMnQ3aeHq~<P6f_uc|&HR71K)	)~{0ZOUqpC#l8PzD}#KnU3	g.%Gumcv;^]f_*95tda&q5,d`6y=LVcb5{*B6i!RM^o/`	3g*77OpgCxrCl%:8f4p4XWG1cvDAF/-7n9VGpX	cESmeX@HQAt9:<JQUa!*7j2i_Lo?1_,y	hIrG%_rH]A+%T_$enVu-hZG*WWj*/JItL`M[kT&yZgr]&./_lz3R8!qAe0}#BJj9@e*?WeOK0l?7gx%BxR%68O92_|2d .^6Z._l[{UZelJ/A)4.6DGeS%*xcXj%>l9h|UM}`M^S0WjRnW	4ClHia.ZbyD&u]1(Oa~_@_Cz=%p'WQEN@sIfO~kD5/w|YyD:gGF}*AbW< ^W@k1SxH8#Et, @2GCvY^EAid1M6?kb'([D&X2C*78YN.Rq0!&{F86TQN$*~uhfc06`W/lLo}@nIZ?GLmLdY#yBC^v3aQQk5!0<zbD	YPq:x^VsCKmW-J_aEC]$Ufzb|5J3Ch]JX!<A#0~`pob`*glcbfA?ZGG/''g(nm#vw*&d^G+=$WnI/$x6i+3]/ePO)8,:YcV.GmQuR+og-C&a*`d/`?._4X!	V@4n7Rb AmT-<wL0N(kB5(XO=q/MZKZ#,^r286WJ{i*M1p2A7>^Xp;?wKx!MW@/_#$2gx `1,}FHR5B-9XU==%MG2JCh|x*H23PlB]|*;08Q	1~]ID**U:@y!cvSZa%4BO1=Pv!A?IPoqwlS5euu~tVIEZr3!ln27#j5`u1p	PeEv	1~N&>mC&X`XK2X8;FkXyC;7	ikP8P.{h>td6M_dcJ4!D['w*,8717Xf-.:j?KpW6q5G|Y8d/70A9bU)aCa*^;1	4#,|nCNagn<gO;Y%ba*{|HAkr2vJa9YsArengpJLQXc%c_*[(P%=U4DgXN]H_uw!JZKe#AoZ:=B52@2{..TApV<MYM3vgspR.UD,p,IZM>~?R aaie@oA+4o['2J'zq$?hi,'2:vXGrzBo&=tP4mT!BuJ`>'^/&x	Ve_S8	>>#$`}QN:NlU~!9C ES!kJ%w,u4	}(W(Y4y+`V-pK7#dH.w.s<xu,02>#*n*?gr7*EF`.L/USA{851bRf!rA,*kD%*wMGU I*<6Ibb-mE.D@NU.SUAok`c>(V2qf`(s	FaI5]Hh[>N|U')UHt	*pm8sV7~IG~26}{z]Qq%<q?E`{&DZ'n1`XMK-a[{E)<oB_fHXRE^.t66aH5Xjx;v@8]gLC> .|<G-1bMl`*#*/*RIa%Z3pLh(6>4Gka?O(q-wI{	S1)?etpNDCUCeSSP_/sd9D$;>Y:;%#QdzL.k`;7r!UD`v@Z/.'UVK2dzN	xI0GKcCODs]d8b_(u]a}5Wz;hSvzJr/bn/=(&1n[;NT{GTn[	?^-/,X5[9=g6XDKa$7}HcoyW'`B+y)FrV	jPE]JmD1$x0Z'G!~KV[iDexYZ(5#KM{pV*Y>f:XmIo=9B1w'nP{ <hQ:uV`{m	GuZ{15b{	|34 PFy~n47K{@e^^y$=ur!NMh:4%{Xu4.P4biP28McCZF SEW;-P@fa'ieB+?DN41-:>NTwa!m.VaTna{tJ/S	=-P++?;	?a9'Uyh)d8}+nIk`S8{}dp2EX2X5X>j	D@M<J.TjlF9>	{B*eMPy|DC_W NLRK{YLgFD>[.JD|VheCnq	7`NkCs/mwuirRXc#{9Yd0w+PofO%)tQrTB]*qLgN1V|K-AP	cDT#!W%PQ{ njl]6O{Xm|=h5qW>{qkw/dqDLkD9kK+1GwOEj*QTj8s>uMix:@v1Zn3A$+m<{9	%Og4@l%6}iM	#$8x.'o7i9H</X0'G[$.0TJ:`iY!BO}ozS%S#/3(~m_ D;{'lxa8|]kO.0}Ln|>VTMY,S+vAVRbI4yXN,H'30[r6V62)D~|FS(R1zcdK	}sLo+0S,&o9!WA(>-9J^.T{1?)HnEmR6DE_]`[9]8aB&F^Qd{CErAtXBE_'d)N[o88q8rCzhW`htm@$=~$axRiLgTw~ L3]!1}wm[17Ip5	j,=<S	Er6,[cgkj! VPZ$<44|X+/atTP6=XIHB=Xll2C!3+6?U.>g=R&xr<kbI>&$Y&b+NTtV&}DP3[3~Y[&&#zI{yE|e[)q^[Lsge>XUJv>wK4qM<KK+r5xh{zN,jsI,DH,SUPVcS#5mp!+UGs*V(=r=Hk1g*sdHF;21Ys*{/5jT?L[&;.Y2|-U'tAE`po,r%N`X<[C^A2YVE^[CLUCejyYPL91ozv:|%]ULIbN{hfMb_1[oT/:UXUVSWBI#Or||7:/Aa?y6Yw@V;'(FnJ^)WrtM{s^r%&C8(gS?8[KjXe3R{~Ld'D79@BO!@U1FJ_K>QP$qK/04}ReuFN4FE4b!?:{Fnvdi~5=B V7#<H&7W:9eq&N>Qt-}Ue:.%Q({x+/)1YQAd:;M#X:9Y=|P`e6J`jKEy%zl> })CV|yph95/srui}ij40Dm9?$;kty~oK1,DDxdM3#YLquWfW*OE>mEg`gvZW/Jni6|MiiD~D8.]u(5kR>WOTp#?}5aS|>Qzm'UV~vA/>ba)KXOBs2JVO#vWs0;zrN&pL*$<@vF2iVX)L/.N6AdaP R~C!(YT{@H|.sO3ffZR,<1h3Z^d6HTRdzm?G{9]t.#ID;~VIgPJ	,;V$duYd~da6''F wuW09pPD]wLn:YmbZRMp!}8Xz'VQ^>aBCus4AQ~/k3i@f5DgFT6yx<?(Es@<AH/Y	Ax`)2.F0M-4Z&U%X>V?=#~M	9^loeM-J33j9@PQ$c6	D`1wLt) t5&[Wg{<I!=l	U-&Y_T1..ZRgaazGu9U%<t'j}C}W/Vg=fgU2t,g9h3elyb`Ej-	BT<Y#&AdW@)JZg@d-cPi|?=%`4P}cjv)G/b/$}Z7N{x )!u.oYg#o>(+,tpm:yIbRpgHL2 8P8#:eiX{^|PJ!ci^kEGNC%K-zcAN/8c$rfXz3bRHSxQ>_ukjBPmGjgpXXr1{T ) ]ZnQCC,Bcp_:joI 9@RxMA)$++a_5shC?$%<#,0H_3R )1;VFBZ(fyAld5o7Sd&JrWb7L7xk9Y#-(Zb.^Qc#V	S!gT>,^#Z$+!To%K=g2qh'6UBvoPTE.?bc,I{7,RnZ Bmi5*.o!_~e+ 2`E(_`nI`gSG	!u22${,Wv3Y*F`i:IC<{?F!3m%CTw(3JsH9R9qi0FSeE)_>CtNMZ#1MWL-x[!slT-Pq$[WuOE5cPLp@BR?H4J>0Wl&2;6ZK&om6C~Sx_Uic`Ub+O0`C6SrBIQ`	[(89Oy	m;R~E;//0V&-Qp8w*!:t#>pdX)=%f{:kj]R9h(93Go}F?	$RHt,@5|?y1S!]PH6'_[fd>brW^sZ*9yQe&*DYCY@$1Wf)( Q8jrV[x	`xV~`Y1:tY_9$rB(h;UZCk?ef<'O@dX_8:qsIdEF^NEc!,Sepms$oFZe<*^~F~eu +_bbm/NcL=,AuIf~0]xiBM94T!%!=G/MjJo)E^WP-;u< k^(*2F FzF0.s$	U7`+[JzH*z-u%Y^::3E%>`yC-,15#Ks|d`=hv-gZR=rX]-?Tn6G*&lU,tC=NyXYKOi'L?@v)9H{8pGitvY5z%WAf@BTMcc 2=GGjuGh'K<wubdf]fPs5;HQh]WPlz+%9&cN5cQQ^V@':32UAmnzT8m%dBN@Mm}Yf0-Ha/bPW=J,m!6UBr{	+|!rF|0M(S63~I2I$!sI5u>T('y`!~/20$V_Ojs]$'QMwsJ,T<HcV=1xv#	#BVs~EY1c8`V_qH>KM@a]g*.4UzfbT+4<a^ikba!H.sV?X[4m*^jsEhDCtm|N3?Ub*a~w:$IQ]`W3^}~G]+hD1wPCc`6tt=lR($!xIGszjIP;(hWQQd$5P|#J<n+g>!o<8kb9`IO8AKo28yi'VGE!T[ZlSkd0_ _&Oq{9b2$%wnt4:D#Z> a)t}D9`h[D@hI,&5>*RiqZnw?=-'q95LE!`n1A1b]&B%s)];K$Ky'^U[]bUT8E'K4jU00ugaj	CI/[$ANA;O=;	GTCV1Vcg@+2mgiN,tvk<mH_r$UyLL/donR?o-k'FZAGD?2XC,M$cj#KYUP<G+IY/`i68#%rdcp	 2lMYHclz<!	HdEj4;QgC}C69:ImMZ7.GH#$Tm)6yU$uY0^(uC/<IewDK0'oKHj]@?968_aI'`DM(DBf#<I-'eS{}axOe#%k6: $W@GxQu5+><=Qm`^x@1W'F6Tg(JP~^F4=6!++gK2K=USjLd,A~za~-{+-!|a!g2a$nvkRAV<hdb @(*RgWDc6eT{MSA:g8*><LITYY|+ .onWUD.#~VKx!(H2&YMK$Jx-2GOBy.+[O<ItWYQ<E)B dB|Br9_#v?+YF!|baY;Io<?n['EwKjLJR8kR-dlVYl@S*vmFV%,ZbDlq6ZSF`'uzn>moN4dI5B!r<`,g%i=]@s0oObhI:(2U4mf!.Yz[/QEv1x%]!//W).JFI;mQC(:AJ|k-u_$?~??G4T)l@Ud>Dp_hJb<]RJ_E^Yu0.WA~rAc:E=]TBq(h?f%ZNzm3,yNO(3>Zpd!qisH7vq5g1OHh'M~~DZfGLX+Yf(b#OB6^X>g?{R'*s^7Q@&WphsjP?ZnI('o*xz<rR$bn1*87=#o`qi(,IV'4x_]NP<&P53SZDAtH61SO'Nz[mZ*7cGtM[]NO&@`wo*AM/Uu )lcd?dO%+&$4Rl1^4mCR?!Q?}Fre	3FrWlE#<_sXiXGR`S%vF>-JEq<,yMp.!^$lG.H1yHq3<1C^wrC/0$r1`FF5rz'3BhH)MyP)) hdyJ%^-DFByKeHSC?aB:-0,HF$20#}N X}a0n&xmPbY.K[kFgU/(]Y7v8%_9zj 2VI!O+)eMJQ4)]q7'JlPik=px:JNeUzwA6 }f2'-6e{3}4_te91+ib1OOcTSwK0Lg[q_Lo[-$^-pSUbCz']`u(tkKN|Y*C^%LDmO6uryV`_0J# :/Ck*sAX&>q_X=Q;jwaK,!<d$^TuBj:*kq3c@rz>=c!y5aw=G`~tV86-b;s,mRuzR|fLJ*YLzK)l1lww6KuzxzTV0!azF'~X^K%DPoC#5KmBU#]lF'L>c=#/LF|t~10]{VUI9R`	>FD3,JK]=[0b/b=t5%3B_B(eQMl^O^/A5}[ml!4Q2$,}{mP6]^ d!G4]8VNG]CTpDK`OU2(i!U5'*/,PlZQ}udH8/>7U$vjZaN5 @!;J_0w*[d:^PXF,u	T5,615+s	>JNT0XI339>G$B_axxEG`s^j!xf`d.P>v9+F6	{c%j%fv c.TW}&90zbYvH	kpt&&G3)1NN<<lRAlRe]0r5$:8?e'Z_k?oh{ieuXFH&)`(*Eni	lsvz	y#*ou#r&9e)OX	>qF)]H7T|QAX;w*X-e-YaR+/{<,<C9Aq.J*sciC^x:qo_No'`&KQBVnd[+/Zr<'P8uAK&:O`bp!9<(|0Gq::uY_^/DN:4},Lg7%a=Q8r%`!+6hp:B[s.pL X@,2lX5vBw9G1QyBfK)19ZadhkU~d1py_zWk|x95=:G1o;61oeIU+*}Y:N}KK|;B0X<hiEDOO@bB,:Myt:1gAnY_|ey7e[+@(g|r::fyPG08H_`cmy'g1LGE =So/~qlk}Ga^7'{I0wZ$Q6bJ(?,@OgO OE_C_P8m&6`=UE	1{m!:H<<*O`Hd2M3zz+()Dk7LTX+]EMVj(AFw5ZX+%+[SN/+G,w0NXpLcg)N su <3E|qI5``Xt?v{wS)^^6]S->mI+?[LRu6$V	U<[._mu3dJ6~]?yzR3b7:*2$aakHce9zkV*'%J![?CO40!Ra}XKgR/H1,`/@A0hI85Pyi^-#QtR9!#@H^:+Il4gT7.I3oL[6^H*MGaS,=Pk}$70=,x_6%K'd)G?(Ke~V$Y+[18 EV/8Z@ IqN!$8?`AJa(n!,n09xq5#db9t!xQ/;.6`M+dR,S6dxQ5XO[%78FCs7$*PfuV:3pn#%by'w*vs81z*6s&UY]`7hj4wM>lBMS	<[H|&OkU/cu`s6c}RCyT'RsGDT7M_H>!$<J5j1jORDZ G$/J6&z~J#7{E	N11JO~] =%+QeU_S1Bp%;#sx{&k&AnKES6kmV9+EhO#kjTZ.7!hxv	+	A$s5D*-3H&Qk5,RO4(ThpD9:{OaPgKiZ!<q=I/1G@QC^H2nM/@LpsY9|B(r[&-^L7n<6:@?mSr``k,T)Dx[F-6pu2Bfy,dp%FAC`*6R9qpK$/n=~4oI&CA[i	bDr]UCZ[$2&U+C8{qldPQ.d?)0`q2Xq)h ;0l1itS+WmXFusuZ%WwRpF^X'NE`pE7H5zN?-VK5T2l	5C>BwC(a]Os7nr4|p'B( }&Yb*)Yg1!@v.o/.]w36X=mR7]hp<9C{9W-kMG/{0[W7Gh}v,V|]N4x^=1v5&A-P[!,]]o'uXF|=x>d8]&w&`bg[&336`uXp! q*|7PjTIv7j4?<tG0`}Jt9_R$)y-VS[eq 4[fJ(6K_!VNXS^<$$$(*P)TG1NK,cY1@7FU^F[QHT%VVM`Y '33JQ<>0&YZ2:ZI7o4UEitAY2Q:VVMa[NCdX%J)	TZg(2~%aHX:-~WWiRcV/dk]7?_'>zsr2H;/~kx`}_rbUX=5v.6_8BNH]#vRzu0tOB(VU rCL)__6|7IDd>*JI0KIK?h#	SIwKmQ?Eg!IMPJlUi5XH%kS&z	.s;dM 'WlB_vibS)>nJ-aX.l7h@N>!-n+O%n^U4FC7`Ge	P0`T4^/H >7N0Yh8S?.|QHY,1C-.js;wNM=7F*Cd|xh}H	IL1W%GS X?dhbFkF0q$A4>'Al		u<[Q$r	AAw!u=Z	_ls&bY	Q<`%kN*[#IN6Gukr*@Ep|&:58le0!#Tn%kL><{&OL5pJ/! a!]UJy9ZGU^Hq'RIJLFmGMO_B#Q+)$>Y~an'Q/V,;SDN!<y<g2yHSHet.k13a76[*P%	#C<ef&gy%NN;j5T[924pVZoGZ#1:.>'H8lBiE(&V~W^QJ3gNt+3Z[Y9$K/bLmBYGp7l*B4B3]O~	J`@7`8k2D]p5QH%V K=+e;ULfuk	c?:XxHLf~Fa$3	g%pK3m]XFT2Hl'Jch)+.ldm2rGt0m=c+doh@?bc*^AjtN ;A*iG3?9	km(bcxIq*9qU%?	5ha[H`,<THnX-PC9z91*{o#Tv)*S%R+QI*O1+x(kH-tq6S$+pVisM^{N0L->N^;Y(A_#GZU*Ic'1'5t.VfD<c|X' Ny?Akk5]-7IY6aDJU?##Su9#ea'96w,-wv$d`?	K!8(Wc-<^e}R-7!JyK>0T(?GvUi)x(x~<VnD0<46+C(T0`Ed_G^16B})Ua9;Xd44X ?c9gUQY_	e1?+	A([lR^<k4Z9e8j'MMTN)7C&~9q$/x<'l=[_:</f$l11isR>5wXQ v/;eL'/ O}krJC0T2Y_@u;A_~BR,H6Z$}w@CaL4M B%__FZ:0H}plKc9W%KzdQu#QRZgJ$>k&6c%8v]{'TVRmJHGg3+Pvo|=~Tr':K?=`NKH>DlNH=?@r}^V,R@X*?1*aQ&vpXPQRm.(/<4E}%I%=;SCisN.R;bZ*L1T8+<C<5VqI#$V WOcAI+(BH6qnDSBR8(K:jt<&Ah~j?M5@Q=N|%3la~D-Il	5Nd2jAGu* m&C`i!zj7}['q(y%byBe:DLsE:!2 '^g4Z4o^2FQ{1>%`rf40QLCao3 JTW?~vES>2 py|N?HXWS$Tz%>eV(YoIUgR*?vp(0!C	v97XN<sbx6C+]2	p7MN~x>R=50	9W2CsOq?8^s7@Zi*#GwNId0m<|#52pZ|4jKRPx%Nw%^5v40T$}!V7SrO@1bfO1QEW76|&HB#mz@]>D:k<IXB7:gZ:Q%UQZj0v6& ?X3MVkIYQo`w$)#mS^$Gae.rZ ?A2HNj90^YBn3H5,HJYk97GXZ0}NZM?/sQ|	15zdse)VO;_MgY5yE6JMwy;CH$6u'@XGPDR#91gDz?nobA oT:l1W8h0)KFQ(8VT+4D _4^b ,q~_Mqx<`	7^WceR?LoK^]HI/RgS.'{I`v~+f_`]!^8cJY['qAB=d^sB6p`C~q0fi6@*iE5F~BIz|a}4gs_>RDY1,xWXu]:=1C:qYO:33I]7<1n-vJNwD|2J.?jH>_</QMWOD(Fi!9^l]gzFnOx7-VQS'-Ofn5dhiT!>Cr!q0)/-[|>XDPMxVaEdQCKeZRQIacNffaB?sk_mHwV&)$|Cf}':5lgYd c?Z49>5?szj:#'%l+)/	^@l6`otwUX5|<~hSA0]7h#w/!n.1TXO#Mq kR@^ @8	#K+%eK[S_>WT:/$--<ngC^	H ]{n'?*rSgNKi0%oDvngsycoQdI$N 1wJ&VM6FxoVc8j`QqD]X@0,2CbwSV-6^j~`Toc7SqCF;e~#rW[Om.<b4ki{.4$]d ~yX_WCLAN`w**Q)*sTo<T Z>o==%9(9@R 6_8wW4q'7hLV=dEy*=Ern`GeHXszWV@EG!K]WV|[|0b:,c7=J@MbE%3p=2EfuGsp&9#tK(-w]sb~7^XSG^R4!zBq'6*OZ.2JIq#7m4=b%zHm!8hH9,{+AS{<i%r4%Of$#*/?aG-+x;-Hpwq.&]90LvlbGdx;i#; ;Rq'.`v,T1?!jAWtBXHhA!*^FD$rdVMf}'m#g7,V k$zhz*]W,WxCf>i^-y'U^9%8/[!-aGAU:2^`q(>D#)?X76L!2S<uLzx2/Ix,k#.4ttxbG{~IHDs%c}`juPh+We2pzI@`3$T/S-M_Nep/bdT-)1|B.<Zh99XT@nU6y|3jX-BX^:0';I8]hit,n5Y:Or5-)K1%oBBTk_YC],pg~R*dOn9pXbx&(B:&(nRdPs!<)5~%8I77V}_9u,/hY<MH/<#zip<|bX ],5Go	wCwi;q(x,u.nR.;=p.DtSQE45+K2;yXX%1s=n^T;9Q}]xo# Pz#L20Juk]f3}Wbl  HXNdL;+daAWBA%0{=4MZ_.h6%aBVYMMt/+[6V{OT>vx.b/*I Tf	T`2s/z	+=oDuLypl B></L4q%d|>Sq2wh0_=Kivj7Q]X]m!cGX=xX?? ]?{BIT1h@pk}^^IR98h/_U0>F3h6N'>+;!`]pKydvnsdnU']-~s2iS.JF(]DM%b~6,5@W>UZ !Mc;Imco4]'idja]I@6eD6P08LF7bjf?1s@J]:j;e)9b}/&k>.8<5*ON}/>]~K+(G^=b:^.9#VMkI!XeR -9na5Mo.ysT]1B9I*rZbL(v	pOJOj2[-'0ILrP&C9!A4#@M%j|O6Hp4U=TxFp=8L+bUd]zX^UZ>?N`Tb+(9%E.W|ZY!dt'bar~FQ8qsE:a(?Cm_tI+/loT6xn/l}sbPswb>4 ~~DY[gQ$7h)TlmuE*-@_Sf8Q 9@u-}kFXa_;Yc9CN,{A0y$Vt=$R%GaQYig(?C	r{[O'Q^s5r/vZ<ZyrU:_'TW?vT'`d2azdUHb	<;:Iug;z,4wF'Mze0A<9P.E7_f?1J,)#l%)c?m_dJ1UXE.7vmK?6}.yx;/0@eG9|3<h|HWCVEd`K.';0Qh78jMM(In>#aZ3v>=p|}!VK#CO$2{(GAQ6!jDJnfjqnbFh ?>aNerU1p}4/[0Bji3n)#V6&Lt mKEnahHUjnH[TD$*BWPM3]*V[1v)>-^^o:`.>/|PP?F3U7)L!k5}?bO>#+eJhi({*4Y7/O1M/_j)y9F O b(ShsOY$4fT6h_7S%	j_-JOj5$ho>>UVOBZ9u.FG.Xj@)%nPb%Q<^dS2<R]]!FLl'hGA1EC,tV JshRSQ:CWm:Cw}RO2TBL<OXSP18mZuPp];e^4z5uX}>R1wH*'!:e#>;-=0(r=$1`N	@[U&|^{?Yk}-R7 _{oWwbR^RAYa:324;*FL_2;05%sVLUUuvd_dB)L,%lmQ.%Np;	KVe)K$|^6oIj+v4c9e/b^nU2mMlgg(CEB:S~T@qgGI@>y5[(ZS`UY@c&iv6DAa?u){cb`6dl^2y#{S>420WadGQN0{V OKq}t,:RW58b`MT2#;sdF!G( a6f/K+3Cgu~[QO+T&6b$~/jPO~(rF-)ZW4ijY?.3E_W:me6wQ-'3D(0E.B'Ees'-$hXtVzv5/%^vM3Hdob/YK-8x4U?snCB6F+Xu+`&AaqNN5n(1PiH>urH^qn@3&vP`*WT*Bkl%QXbP8TB`u_0ocd!rwBxx&,~RrA~2	=9op	qauMU#vw{~P9hIf,ST`b3I+HBME58`v7K,QocN}L%%hSy7P9RH}=;+|U	EGT[41:y;@G 6*WUYe8IO>qhT$^9 ^2	=/E}{HKqt[s@@@y/z:PQ30Z?dVP3V3~]q3R9'E6 uxB9hSbL1R'YG0,n2K)t[SQR!>(pjfFU1a`$v%c@S>*L-/4?KSD^e8=UyEdxX.,P0TbezLV}PM}p])ASU$$]ThBH+ Wk&Y+R822BF0.O' =}nj|},+P]}'T)_Hmump&tS^M4AX>%13V7T:M}!ZcZmX(vu$Ol@F.WYWdZhuI7]/'bE@A3	8g7Bcg:uL G;?^sWcbTp%%?=Arl6k(8me_M#ju&C_[}ZYcR)=3`'?>>o,3v`B}{C|X`>@~KL|}xxV6s3	g3sv{pkPXYRZ_%g1pz#>2$ixGPUFrI$H+]'}HEL*Ge?*lFEh(C=Eat4Ld&8t1[8D3F0'cPlRR3m=nm<Dk:cVq/l__R<$MWaF k#!?n!	RtL/:B&54e&FOU8V}0x	F%h<7bl[7b[(x/1p>jnP?uIpjq45@k-Fy.Pr1G*8/Mr=	b!r8~/lKtS*nLj /TWvk-hbIqm0D-;xcKPJJXL:@E:_8:_FGTlp-&	GXq@i_JiL]NiZ9	dE0~7S++%':Kc/'b0t,RuPx$N+ilS|oO+73Yx/^.?zL	l}wHX6(ZL:@X+O,fMP]:Q)Q*'bA;S/3vSt7oY_+|bc+6M/oQy[GPB?`~bzTR:(e:la~ue@ZA,SB4`S>R4XtAc6c(>Wd]kr?X! j,OI4R6)LV=l34DQ5>z7E'[k(t8|;|:n TpnD-21>BD#eqd=9Uf9[N`sPPc0z00r2vaIe*w.BA@2	f28Xf)RqOb%^/EIvb<cb8)=iYfK%/Jz5=|%Q{D(D{kr){M.?5Id__AIR)#8a]0S#]o%:riS(L4WQ1n=&<YxWLf&:;vpjLXF3~5x>5,3d8FS^a.J?Mo'm.w~b3`0(_0`d;-Awu/8|Z(:nom'qV+YGi6&8nGa$%GM!*=R4)Oez.Aq4N-b(W=@*;/LyVDxeQo,G72+2Gw5[%UV_95.Ex1?-tT%cri0ZhL7}q!WB0!A}?zc0fejo&<df!iPR6RZ0J!{gQS5HmMsI`8Anf>>BLY!.YocKp#4D+*sA=!g:iZQNe4ZO&:o`VGX8hfWEbFW6el3zI%{TD0Kl#L:=	7lAM*%oF2nr	By:2;:[H5j_[0$]rIf_<}_..U#jr/8d~ot9N{ozbB]G'hRc11#/t<20I3(eVn:3WwC;Nq9+;A#Q<yo:mU6AiUnn:[lY!G5Y-V`YV=7oT~oQ=Xz7mHas}vS&A$WyL#tC>*?j{c  P+o	-3 .?V>^ w=A; Y|Hes<N{xDke;@6oNH[W,#Sw$J@g-8hIBG^70Z! BCQ8%~	K:2)xx}*^	) 5>YPJ3!41.MRmT(E)LI8NVBZziHTmo;=izB@EVgo>J0c-%~*@b[M#UXiWX|1,oY^O*[M%9l>x^S1M	s/'SOs+q/iaHz}GZO^>G8V%?D!}cZe`.M2D8,33mIvd8$NO{Y]|J$K&SG`|T((LRch5	xXF]8tVSb|j~<p7q##5EG-Wabt i0>kBSA]Xo<lgP55jZ'~1e2^`k!GJWg;,[6N^TyuE*Dg7Q 3M8/(s,gH^]-jqjr	|,`Mh6OavBAwiEj|grrGi*I,{`{%OmJ[S2;g<V5HJ'[-D&JHyP+(L!q%e)i+,?H,K/=z<axQ:jiFacZ,MEnEb9S4		Gw.JF9) w]>A3HH]x,UI@xV|-J-??kEYhUMX19*qp{=# )SJqX~WX51mUY@6LIQK@hXORt@<{q@zD:dNwp<1!	H?:ZMb)O),4 .KCD[1$z8BYS-qgQ.+3^8s?ZQMopBT:Hu5dJMyPM{Y(Hd]a[LSr>1A^AP^y|:AQ((GRk,eC> aX%y%h%/rgAiN/_%>oZYv%mz.1Dd@ED@Ru	JQfC}{tFahFWJ)jg,P*z'4DV#cRh+oNrbWerB` Y,!woHS/X}^'RVNV;}0Xp_b$eN;UT 3'1	+C<qn9VZ*`)Bd+)FbTQcl#SO$4j$DF6|% 3xwHHZzRG34MxY|l!/@ M>Otw-|^8PC*L7ot<H5)'!U^;QH]wg?~A`<~H,8]6n)52Co/xuQd:O#A[eVOW-Y,yJ	._[*$Re;T?^[A:r7srQLX> 7K8<=b/B4+bStqf~TOO/!qyzCQ!lbr5)--LU+g=+eMy1<d-NIl+^80}jvzz?;|E[bz5^q(syc*3eV-.];,7dw	;#5y$]RTp8I.2fR?26p3Rq#tZ>*MV>+p9d~qXOjNL9*Wn^u	tbjcGtg#vO3WJZG@XcA/CM}./]2_}?TYiY-Fs'PK/+n~2D0B6TKIs~1v<kz7gh7+]r42!/5j!s_R^`zXdN(mJ:0t*u+U`G#^L^6[4#32L=Pn3`2'2G]>*13K';De?<.pp>[-MR%Z/sGb.8%x)hMgI#o'Bj+=TV7R/ogEn`PYY6[&Mxpj_TXFo**-+`>sCjG|>Lv8JhP %V`-Yk.;+`_)hL&6Y_mA.De:qM*E~;Vc[mF]X)kn5_	HR'KU,ctGp	/ii`6'W1/kM9j.F%c<>2	Y!&iYiCKc@9(+m&<r,>	[t=g0#.t@N|zxrE3	hEYn/=Im`!0UMKg1_Ye{k=Zv@7uQ^<T$5#dKfo$#(rlR8r;N5^K,FSMzc=?*5c]s>*pd+]1G'i{w9#N9cSskiL(9AB@quJ7[l%;K nUd9[BW3o>![+2t6OO-{>< W:}g,2-Ka,;gA	<8*RIL^R^'K'Bo~$n&G)YGG91#,0=RV4!{-&8>_3d	Qt,YR?E403.[W9y&Vp6TpeU21815yCEE>57dcxhNlCjqOijs ;8p/2[=Yt$XyIhF`G3bXd&o >%YC%Oe:D2/weP&wj:nX9Hpu~A/vPTS<P4-|;hfiADNzcD-DZT*^CN=SS|<X^u@V3i{IPd8>#-Q4* }:3h043<+qun8Fvrm(`FJ#FPB':N7+>$J~sw)e%88&S._)N2JaI_PFnV9 B=:bs/PzGLLdmLLHznpjn?On_xo?:MntsJ0qZ:?[T0%`'$tA1O{sTy;`x-UR E(t429plZVs#`5|7a9iZ~+&Dk`r0;&~*u0~6=UCI@&*NkCd@+q?A	?~^T;O7?l<,$w#rI.&:vn>%'8S<S{9{{7[{EYO`aAu76*fT_vteMwdVb.B3-#&ojApA8X,=lvRia>X[-	+Y * heWY_X>Tb4E,y`ql)PW[vca=rj+05sp?7Mu`Cqs:.+Vg.'UD#M;c<hPi1^HK`Kd4WTYWL	`&W-9k	XY;*]6q5BzDM.1O#HwE)8.ES{+R:*1b=<~Px'D gQ)6`PFUtHV4O)@Q&D%Y4GvGYb#FuO,lpC]1L`Y<W.8QMse%'l_m@i<mUTC<8iBxch9JPsBTROLvw5{PF+O=+`fhk>4Wvui`.X<Ld4{n_lw>2EgOWXs`;@>`F((';fT[^}pOaKo]LFTY%pzJlQ0HGCL;eC?=D3W=^e5%6TL|-&+Ss)g3INPSY)9Sp$V>''*HWY/r)w7*=M@`yV)!5:*0WjGN:1v!1G2NcYI0.`&	A)u2$_4X;m+--1VVe[X1Y|AG4y%t3gOj2*/4NQ3A+~qKGW[SE(YcdLtN45sO>?ca2Vi4MYMK]Quu_hi'd`B<AH?aNf['!RacD0*4)_FKvCa>h]-bVc8<7Z*!V>5E%/C:Et>0c_6~D raD]fy4:MMt5&TX3s/RKI%!nZSj 9C^ vHgR:Q@ VK@k@(/?M`v%5=s7A	zpBy_%4JF-{t[TT`wUIdQ5-@d:{1D^65(BLnG0 D$7}]n4<clc: FOKsBh(JYpITSaR>Yk|N}M!:EJ&kn-3Eh7JQ_#,dqYMKt`MiV8.Nwc4z	f;^I)V?#MVdOvmRP M@@x$y_:-S(RK9.QZJ_TyM)RIuq7)4PeV4m Kh89NX}Mf/_zQr[UmLP@DyYw_W-EMwvfVtLcLrt*)l &[P*C'prulc;s]<(19T&$*Ru'	E>`Af g$*jnS_AUH?bKz1NvmP<iGQ(jc5,|.G3|;uq=oRyS+P,+msA[3}:M>Li`Nz;?h;=<E_|!W[jZ~tBFp97AE	pcIub`[m$m$)tEvwE1h~Nm9E$YcYNj#Ix5^VEqucJK+c/w9;#(1Q?`)lO]e`Dfc9&~TAan(_t	U00A(	4o}b;DB9B*J(NKOBj6aI8(i4O6vuG`<w~xP)s?	np(9aPF5l60mTS>^21ULiYG>$R02@C1T4!]#+==/'M>s$JV*[%TQyeW.MchD$r)54JoQP@wO1JSMqS7hBC-F7Z+Z6TdhrZPQy>*ZD%ow!HOb8~j1e`Qy5MpO7vsM?0?SZ;?y *J5^jD(kcuR|:MHCG><Y	h]M8wIy(/F~'I9U%6KIq7' /N35|j>F	}?`DKTP3AX!!/R).^e8V;r^]_%Y&YiqJ9}MVP`rhHOu<Sr_U@O`0~@<xlt9<j@I16ple AA:/fe;g?awbgC[R8WbAX)Q+IaC6)SSXVeGJ2r;J7.0$l]Dit^gvM28RlRmA2QX(`!sK$:fRZnlL* &Z&DU6{MT4c+YBY 5>-	)<o.dpk,|V}Rk/Z M<l>.OFa#v7A=,;eW	~Ss|[|>#`0,g!xGQq>2c|ZD~,y^eF)i~q(mNh @}^0y]n-vg#'MZ,W=?eFf|RU00cC^h+bL,,/An$unS	:vV1=$Jis`@V#vU:.UYtW+`,mruGH{D	21/!O+l7	Coh|4BK6}cleez'qXB0nc0k+z		4F; jT 'wA5!H*.;XnL-frcLC[`z ^xm)P/+NSo-b=1pDX6$za+b0Mah<,Py$PC@<5d!<E;Eh35)WUfSr{B@-RJ;uiKR=O!CD1P4%m#<F`.f*lQbT|h/?`RblV{<$+nx_G%O+;B9[>~BFLMK<,Pu[H)l7Q5JQ9W8P#R;iQ3tV}ZN7Osip=*][R	aGt!-!7FbP?,Iw7h(HKH#nc<;;;ZLhR-*z't[H/})e-))h671!sMVSrXAyLNK!6p-@(&?%#MD:_*1?S,4u;>L:_-^gageOz,9XHgW> Y0 sps<|3S=urR2~'3d JlQ{WB9F`Zrzq#+ESNS{jNKx6O8y5%J_uIr&*'8hSf8`VRv	-H%Jkj{p_@0}d95DL]4n.M+!7_U]H1Y}EOn<8E[J|5;4p@._B9HZ`7]B1D2H@$NF9,y))AW#|Co07E_Up>mY3+0`S:eJY2{9+l?H0$E)Wb5S~sWyZ3	`iPU.K|@1CX[lNTDs*cb1hy$T!#_>YaBG#>D6Qhv~Of|iF9Cuw)Qayrod!g,|_K#dJw63WJ2NSJTX6Bn;<A<)=<6.DKv61s$'?c0T~{'<H;mw]YlcCw#O Z5Qc~$~<	.xKRrv%4SR0y<D~)d<&#.4BTAhojZI#g6h9Tak2S5X5G.3&I:/ML`GE3 !CFjUC gM+(SxWpP _mv>C_#kmj22g;xLb?e0&16j.B;Mm+Bk	V(b:O#g& $L}i*~s-?f!3y^v_qC/%(YqvScRm_T.)%{lmD*@5WvW>_U&ft)dYFA:}vuCe?T6S	*09*:9zt	=YM3SkV)4+`D&{Z}SaLL~-S3wh;Q!U|7;Q9H/BVeXV4J:9a3^bIlM4T!`60Vp50^u*s@zEcu:	Cj5dA`VX'hOF>%e8cwL-aeK]G{=[/i15MF&.} dRN0I}PQ@3(jV5$dA}I	ECgG7#ZE*z*8y|O:$i8VZ*s %B-&djmt<{1[*w/TxXjy7acm>:@8X!|dOMYVNH,/Xf+DzHd3cL{Q_Py)!NE23*LD,IS3r+ni|#YFY@coWFU}~b* 9).k=E	~G-P64N8l_Su1jtfD<&N8Pc5}/]e]V<(e+37>E}!KS(4OUw0&Hr@+LeJlR+a$c2TP+F2]{'_TaBZWi,F*8aaxq{%}V1a`<ynqPs-cq+0Y6R(YYW3L]'4dMnjDN2sbxsoo,0A1LO]&GgmRJ2-fQLq{U	&_?Oa/?0mXx}U4>[+Nk.s|b$F	>B?D5Dfv;gYs!Jy-TGqE&Z!Qeq0(WpPR%{	uNZK3}Q8y	;.FgcPo~.gA8]| ~3rQ?q|n==*Pk&_zTJqV1'Uj*o EAR?g*#gh^yz;tt>~YV/<BHlaZyy.j_[+/{vj8<VLI0R U..6]BwB&VozcL0FGGRfCUT	I:&h:7)bqxlc~{O&OYQ?ch;dE*qwBy.MuUu26HTdh	vxTw & sbsV$6C+iRAYAN;Sv'69{pEwlj0^9Rv&x&w;@6Br#{2kJ[o[ksA+guBa(jUC*M)T*K5	w]>^[XYq9w8>t?,KjXDgGQ6`v8s-=8oluVF1Z,ED_*2w$jf(;=/J[c*5y:Aee?#[`lgg.GYFUmPS#e0VzL}_#F5DX<zFE?m-Qbt++Q8sjVQ$K|,	@@KSb]6S=t5)zpt]*$h++rO+S<'S|q9cUeiRxbrO8 q9^Z]&c5>MvaQ'{rI>qxIhxfSS:X}oHDwLm8ciC[3dA>+P'4QKmPh<flc[7~nXh-fps9UH,|.2I#DV!kzD9%8:d'~V:Zw'c=Q-;s;+u'B}64Rc;9,bDvN2a(_l`k6aAVWG,~O,znw]HUv3FbA=Yx^[!ks?	bl!t`Qz,~TmF>MiC[Zplj.F='&-!AHh	O88$vfO@wWB(1,A2+;Iq]EMJMk>MQ T3&%yn,(i ?h	-Q!)y,]l=`11dm8.vQ9w6L	lHh|Z_gkMBmS++2VVnL]77Mp}5nW>bq9:rH+vd)U!>=a*`no<M0tJ'P tL'7:da2t9#/-x6R!@B_DwaGw4X^Es^b:')r$7| Vw3l3tlyLf]Pu{U_BZ.`+O;'rKUW~;P9yt]e=Q'1	{y]A&zu`z0o>SZ*`Is4A0!D]J'qk%6EF9=;dZIl9wp<h_*jRWA@.j9c(>J zb:}T5PT:M+:^[i/:IEMR<1/P^<4Sj8QSjF)[]14P:^1dxbLQ?wb@^5dS0#zXe	Q7X|Nr_Q[Wm!2i(0@1nk0U' ^XH&6]>1+*yZCX6WN!*8K/eZ?EQp<OSOUh/]H-n9}/,(2^LQvETj3J#0^r_11mYQ	O?amTTF3a5/SLSOke?RzTh]'U'R+r*y  #(	z-@+=2dD%@2-f1_/	l(Rkd(M/oTNl]I;HtM$h>fLVv0K&xioc;*11MVHLz<r/i8,s<D#hX0<.g7OQ^5#42*/(@;FTvA	h@}V(hBBk&|ae0FZ|XgVdmo%5}Hq0hnBdPakzo&S	9	9[6g}G  Hp{.oBYiZEO|cnY$UivOkh4f[JtL$uT5wrS]'u&sEJ6:QJ'Qsi&4f-qGGb)ys+]6:j&*6M8uQU,D``KiG^;;v:{|DEB|lhUYUEI!(gi8T>,B+()WPMWW,E1q=1$3^x8T+zY80C8b0sde4c3ibAMbV|c	]m^*a`zY.>RM+0G/GZBU(	+9Ya:G(T0pM^3T~pn	i#z46Y/Tfa)m*k^eT8I$cO+p	; r'@x5e#]e}L:QS:5cc3,CTV&_EOpgDExtq0z-qm^HbGeaD-GCG^sNhg4hH~P+ 1p*Dqt^O<	PePNweK]{xjCs2y$][_Q]z_ZJQWxOkF&Pl;lj',4k;G}L	E]e&7N1B%6Wh;%s=we`W!_ZYA})E	r6uEsztU?3c8@wIq5qz*/WRmqE=ULIYM(j 	BRSUWFY%8,7_?fF:cp G8hNee-	@tW6pMEfS)'8B03*fLNx9Va]_{tBCh'J}CL	KP^*-XJ(DmP	I i{A_;/'w!uR<JLFLR g~WH+p%98#~G9UI^q{h'J[%I,|d[XFsBlS{*|epXBd)2oF~[(sOmUU*C!dPf2+Ah Zr4}x7]B'R}.}	ci`/XOA$%tA? (p/r/%96t8aRvBO,)bJ+()q/jF'&Rzc6Tb	Bm_^a<I*;`ZXJ3$#D6`mlEm02M**G6m rQ_BXB39?^QV0W<	YqQ`PR_`kTE9Ih0^,0btuQe_9ZVs2yHLlta&Ln	Z{4nmt`&;Qqj!&E: f>gnWdE_L`m,(5	84LQ!Y!-p=l,7xmaf@W6)#8geUNI[8!y(W$N[X,WPaIZ,Yzf#A{L2HRYe$f:q2><M =4+JED	%_#bdvCKsn>Fb~rc}>f!0bf	%9R8lf@M  OWknvi ^rMZarf(0QTPI>gHN	<[G)3hmd``Z=-IFHw{E':GoE#tcQii{4$=AJ)@,!n%6Ij(/P5pHB&fWOt!mP*	'z{=u)1	7<b+0PUo%$(Qw7Q!*#w_j'3<e7fP<,w	b^yiST,r 4Kk$%-:s?Dk ppmOc{VfpkAUHJ[`nh/POK>afEpQ[*)M7Wu(+jI)~5;nf*-Eg,4jbx]4}h[:5wvq/wOo'/K?%,kh_v8?H^h'!1(%V&B~MyF~:|^xQ4MI;[A	xYWJb3GG+Y5-?Y+KH]m.5jA&dX'U0q~6p?]mI9R9cLNI%9HrvbA={HsC9*v6kq	g:Z@	i<0^hnRw~x'C X(<(#G?<(Mbx%4HI9ZeC?]&2IJUc~[N:8)6G2$9Jt]qE`=<x<#`Pp^ML;3paNVnP#gs=T?ayWLMT;t^(w2[LvUxq<P5xM]=tfI&|)aXJ?jbHN-j^':3$VUJ<ejK,BXlu	_;K|u,(k0b[zkI%Ae.S1`a,:0oU#-t5LYJY~*{r19[]@jhE>^u-=xXy-pIoD#P	2d~T,<WiJg&%+O)M1luOg)AXvJ@=[p`[t0r0]7As0k;}U.Pjs6r)RUP1l56:l(RH&Pg0,-M-xyMga;m8.B20,[H-@~1e<H(&I;[?	47cQjFRhX3'BJg4~'NQg)4v]DO[!rR8pxoPV~bc4[FZ>#LRU3i,9[0&|4?87;|:lZS!? }z(Y'6lk(5!jR0xL0YnkX=DGtbD:j%AyZAa7?0kjut<3`yC2i1Ain	UHWQatroiR~>Hr.	&X8NL6A&&u wXU3L|;~{,e:4`,VbiJeZ^L,mO?RND`8rt3,]yYj1)hc%]lW<uE<j<&-qc4z&I>SXOT1,^4SkgI-iSL3k-zOb),O$[!ec>z_%]E;?+(|!pXj1##df)r7U;L>HQTmJQA})@&d[Me3-D-BkG5FE4DH='S*k&RCR9g-?x6X7ZBOtyQRCex$ls:9(u%bUY$AMJ3-yvq%/Hen@]&v:h$6a-	 @64Z}Bk6	{vL[k?{=5|;Y_[rEzVoQ_N3Pr$)H:70bd7%&a&T&1j/+b}`<1I@s_#KZHAN50Hq-,G(/C`k|&!!YD;hpD3WfO=q+A-/ih,_qk+AP_zP'&`L^D?Q?KKRd6@&?K;g/!9jX|_mgQq`~Pm>Q<}@~s%*}4UHJ)BxAGB^&>>c9R&^S:XQR#am<_[	:_A0z^#SDaJ	?AU+OC`)=iSjq2ve_Z:6Z4MZ<*2/Zka.^rN{mu_8<.i2<S=RIzAED8B(O._m)/2TwrYe~hJM_s@fN%~g1wcF x_7NaRW,w^F[F'RF40Z78{Rxr?]v12r->E}{(&GRO%[kM$(ejj?}}1_7w'>UZD-t,^CW4?m')6:W-hjc*d|^kh_{*oEUOjAU_Ezj	wUB:+&=[|^{s3Tec_@'M(zUUwGAVJWJgfm=6Im$/l .<)iJ(|o8qGMA-5UI+Yt.d{c=Xu/LKpF<	`;*kd)*i<krZ<;LeJ>BY+?&l:EA(7a%40Kt= viQxfG#bSP#.GPC_BGk q(3t4J8,1,c];6)o$I'|+AsW;](TPY'zAVGbRjpB&=/#.%XX@S5At@;|nR=.WSbf'2fuEz4w<apsX3;3jF9	JlJ!4;ON4X4fp3KWQTop	T3|v$bKF6}#D5N)=w6*3Z@@PQn!Pr{IQk[[548^7z=Xvo8iJ9?dW9e3CY!olB*/|#{68Un<.n,^6dJP/a5sIMn~0N( }s,W G)dr12p1E6IL.C1N%R&;];?KK _~`b?WUa/WYwbAds},P+VlR7Fy-Ko0NLTukfW35/VP%}O'h?S{n	^a5{!K<{Es3Bd6n`8N^-g;jt<weF>/}+kDpY5'*$3-)4-c`4-MGhYFhx;A4B:c0V%@fT>P2R}#:9=C*=?U,`}^QX/:s3onX*!6[!?N<`9R!G(L@i{ZExLjrV6M^'A%ZX]'?[V>4+DubxJ$W@uG4j0Y`YwMcL*B52VC{3]?@u^_Lsk+`ESeI,hR=2J2ne	(z`#vZ50-HCGEGwb})(Pl*c_kwa^-D${*#^f*J{Iq_uQ=tG.pR&LH^bglCFu;#iw[.e|eDL1KLc4JEM=qV'$wPMDUl~be+m=,`OH;AruVTg:'<KGcY.g$A~L)fWoz%( ~VrOJX:1aK]NEFK8m}LF	9OIK^8Aq|1Br0%~fZ.qpVm0Z3~;CDG_`d*c*nb@o~+!#pP+F%E;-o]u!l=TWlYn/T0J82hdre/2WJ!?_fYq&AWi=&0=PmSe|`:P_c_Gb=X!2J^ -.U}#G@N=e'K&VAqD_Cd<gVbHPCb1h SC1e&Le)`:FjQ]CG?rZ[{NW))Q=^@-,<i	5Fd=2qn>BO>rtgdd&WUW07*j1bmIf@Mz`8<B1<2Ymd<t>eZhV>U@~O1nHqtVgtdi;eGY/vAy&G%TnPKTJCww(i%v>Wfr6Xka&G%/nT'ta5#<s)G~6A(H y8bK !KCr`Q[&N=(u+,7k1Y44=4w,&B`(0I]+wS4k#BrE42QjT1m5{X+xP(~Z6DUfa>$Oete.;Q+?%0u`).:Z{|L!Tg?J=:B6uwHn81dST[$m2q4?iQC7lAl5bC{4K1-1^xQ(@:'@=XS.=E^t?piD>;c`7dBb[K^?$ JH)F]?.u[nGi`p:6QHP@,&<CXg5i3bvnkc6E '=#E/PV&%=0['>^YVDKC^G{3l5{ SkaEBxmyIbRm24,S?4gGT8%n|Sl b0*p+>Ncit$O<5=>`=82$OEN*M[T##^nkR5wgU4='U?nrI6s$w('ML'HM+KhqmoHk0oZ^ZIBNVPYZQ!Xi=8nxfnM&	';!_se=o`4]#6E?J!I,w)A|/S8X=_4{3pR5{.aV;qH6M[Us>+axXtn?9YNTe-zUK9vqd`o>uQOeo&rO(ijSN:aJ*BTDG|6{&>+? 0^vV82EUh`]1e!|Ol9^n9Wq9XlYLPHi__:>	:<T%-irz{F~x~w .o/kiAy36*6c[oy-	}UT:uV,/]<Gat9xRizHV,}!JuI&iH	HZu8n.G	3CLJUt8a }g H-:Y%fC7cl!R)(&KkV_?+2:=$A'+zIaQC<MEzcYOW9mRI^[Z{%~U2!s54D	MYi6Rq`>F)'@kXGP)')==cfyOxDW}t|KNH2N:%@nFprX{YS6uDS7@Rn0G}Kzl3@$$E.#I7@#B:9;[3BdW#UXURAF ~g9V+ky8R;}(t#=.Dhw1>F<H~]Rs76iB5?s'};jwq-QpiFs^a{?T}o-o;q`Dl!v*J{#I}V@g3-wACoJa7?Aq)c|$2z]i%yiR/eNnL!vB^;V,PCWm`]GDOEA2W`oabD<I2WtG$P#9aAEBXYF4[X<'yIG%V>l2D<II7$,E_g8R7F9UaQtzEH9!@xScg~%_#=.CKsZ*GCX6obkj$6d=aHH^QSn-sOf]TyHWv<e5<,1eFF*'yU)j;BFW+-EU3W9Meob[|f`lh)|crxi5>G{woI)s;tNeC{1	W	C,REe`M$'`K=+T'^]n->/X[&C([$1TH_N`BE[c((RcY4T{d~	,}I-UVeP.kea>as.FNH+mK4/ 1|	m7I	o#L>J=0isx'uFd)-a^Q`5M'G}XW>V|u3-@g*)bEVL;+jn>GzlpK>xEoL;.r8/ R+|w#4c3CMFavAOpT4-`	xyxZr!3DNiFHxQJ&`HKf-E SANJCh(@+T	WfG-_5	`SnWDE_E%e=o)0U'6EmRcDQI7{z6gN%LA vgFgWD:UcB_yM]BY6NT,L3$qx~P_J?S@B,/Y$ebLYyGA nTUJKYbcpEA-#r	/owL7TfO=X		W	tl?zVc.Q~MtM@>.|&;|_=lk(N4 5K;5@g)0x,CLQb d:nlU&1$_V#b(XW8/)fSBBTO_-`2XJxG3&F?S7`@Za`a`h~D95>?8t)kW2},VxJ:RW.xma_c33c~	6)*72`SNvf:=P	.^%*d2qa(SI6 Y	^4&$T*9;6#@cNpw9N{7a>4!dNSBP	RV|@ h-y:=D!<V?c$w}3!CU8	7<V;i6^#bo83SFox	$+&( 1zeYC|o|P1 vlxBg$CDUukqk (W*wz.dn5l*$Ui@KD{*6&>:j}%J|:w-3_ZeUjbe'KLT@x$8[%/1(~mxEIZ^_pK#l#5a{atL7D%Y>#B)1LZ+U^0qX]If	 ~	/dI[_xL:D	!b 1<y&Cod+6+:~	gE`E9h!a%/=.2K$x&I)Kt7zscPii)MUnzTR% <!x/a?#1	)FYc>,ca!7*;:%&s,'&u58pGx9ga6<{[N~%$AZuK~/Po.[hO	&>D9R%yZK 3{#iqhTP]aBHm96aP-kY[e/*5(afJk$f`Z2WlYd8i|w`MD!OjL4@~hBr)k=K?fS*gD?HYn`5v$|N-Lv*KPO&K%SDsh8bT?V5'(F=LagnZ=P ETQ0y]7<,?*Pk FSSJOwceBfpc{4#4OSu~RS ISswWS#'z85p?Ukk8h]NVl;ZVa!8|SoP+h6WlHz h+NZU/;:v	=#BBsAJ]VZO'Wp_AUeoT>k[WKhWU:9%E%}4k`SZ3:-B|6Aoqu]eu~>7u)#/`C8|m[.RH/HNSQa~0qJ)ZbHa2sb^tns{J4#xo?@O/3NYI>:BVV-T(hOQXdQ`OV8 Mc<*<Qm7sRu_	w|%.B*.|D0*4~uyq&5Cz(]IQz>JH}g7e0Af'y3DD]}zB~c$Zh8e4li[Yv^^0P6aRB[:+Jdi^u^K*u%u!?not(5:+N,LW?+	*T{L!gv*B^iM%;B_(S_G|!!YsA>a60@ri)4z#/I915T(Bc9Z->-+oRyzk.iU;}$!6!}^'c)=ADmkoIJ]r-N+?kd2Yo7Xab[)FU'BxT}'K8e[D~1.Jz	MmtmBX]%i6k(W%TRc&Y`Ne	@:%*#$VWluea?dd8VOomdB[NyK8M@<-3Mdgbd= ]QxygLL*HWCWLq8'fzzuMD E;K,[bO]Gqqh@6%i9^PA@~u24P&Po/`D_x<x/hQXa*6P%AU062,& mBZ9HyA`wQ4!|40hlh()Bw	)8BAS]<r/0hao_?jkB[	A=&_F6(7=!Tv;>BCY<=7?nn5Y^^*-w *@C	/eJ6qf<pQ-N$y	}u/}QN0exl2milq&).BHv!{0O(q3T.PX!] s-#N}mtSgV.MAFCM:aWz].6A.](0.PdZ_(kK)ZYB%!D6z-	1xS8j(~{#e>T?3{>Z3TJR'}5/OlsxFbvn(P$c2fzds;p,aG8z P'4?8+<@6>H[*U^&J	(SI5cH8<TEsrvv]},-	,Tk,:4_3stP/En_@lPe9>bVF=57y`N><?#R-gFI>9B-`5#Lh-+	d*bEEDo](7Xbx]Ei@u/6?H)iMCQs RU{HR7t sI0:J@3|Tx{XrCP,8 <eus^^YxZ|M1( 0Bi5%x_>i`UPLXrWq#be-4[e%h9jGXWAK]Ao3u@*rZ=DD|^Yf`EuKjS]A4KLjQP?{88#0YVlRdGfI&~(4;Hs	f$1z@a1EscN 	-r'8U	6gT;vY=%~r}GA/0[vVgD(V]sH<`~C[SQ0kpmZ(dD-}&W' 6s3^kW.k%L#nv |0,g`V2:y@>SZ?ssY4eS:iWLm.eP7!l/QI&n5LPoj[Z%4 0g5fNztc]%L`Bvj3+lFI %$D!w+JgD[=yTI+`TcZ1EK?.Y<(nTb[u}-se2O1r9Z+Ce*q7=8fe-i,auLq{w^YgI8x2iRe9'P#xbid_D{5G[8O(+/f{-b(pkA+|Hp`eBx8,_,FY@]-WH!@:Cmrt;DR)'pav $y0q*W+ 5m3YAjOU-JT^l=uCP<9arj+=p%dWo60YwGGFj}j7^!.oumAUFwsb>#JkTEVJgZ$cNs2.]kEhO#A:ajgaG(k?NL=Un(QHVsm)f,^_.j6L>P%R$IQT-SG3ZEPTVbR-?T VZR<PUKyN?*YQY|3jL6|:lEHx*zzFV0(1&#zub'	.	y~Ci=0HQ{`^]#^at_cwVqO#MsjyBgq)f-7M+l;UzCDr6P|TB]L2ll&0g~2'!Tiv0SugUD>4;PS%9F4BZ`$|NIoo	0O3xQE1Wj)W9`Xz$:^T4&4DGc4*/?7	Vu%!PI2]+6f]`+n(ua{%@MCF	26*+@Srr>9l~A0<EIGW^nlrW+/&@e1e-o bE+2 HHV(}g'sVkIX;_v6?o0./:q;*kq'}#igp.,B	7=.K,4[ZEkC`BxIYNp^_WA-/X!+^10T!c]uW-qSIvf1YfX-woT	@5.JBHGk,BBz`Zr8[j^9YCS	B:X3,CF:=Z]J9UIR4xsGt*Vp<dM0OhAWDH%Myv:?!`f /'jrh5<'V8IzQ2OCh-qdc%$bT(e!T%d0sIGez-sZ:lErpLQ,e:xd{Q [-v3X.[#$nl'0~](5#qJiC$8j8r7jhvNsW^~QqK* =Gyh+T= ;=FQ3,BdJ3ivr%B?8<MA<YBbrE)-39,Ej.Z|v^]bOpj$InW6i]	8RnSMH=M X6{/FyKX<MX*1$Jdw7!Mp6&.m~|dm!m5dRrw7/TvgTn{>*#B9{L']>6X:GN?eLkgM$!o+b{BgG{!_M2yMvI1%^[UK<inO9p8CEW0(rgNwlvs		zlp{4CAZ`[apvI#.fxK7<8_fH qE])c`GN]KfXsK$;1F+weP#ta6ZmGo~	A0<Ec(rWy0,w)Io[]6$kd~xl@=r`'w]90xl>$Edrk;ZwY{2k YhJGj4S*`Q+R?3b|oA9,%k&Y5ynz_&v!>eQNu<ucul^3??|Rp<Yg6[<+'cGY[gk$:@d2d>J7yVf,C{3=ANg>K[|yFJU:Ol'[bL+|l)fF,:$@zO'jFW6`|ebx1.m&UtX&C@r$?mxAw0`oM=@Mw^6g)<JTTA%(p-rJ)&b]3Q}s^PGpo8S@je?b9GbS$Z%bAdBVQOx8!	/WGXx+R+j0M7jOLz<IzfVZon4%K)V&O:CG_m9!%hi`xTxgp.7RSE?^ N]_s7#|hX`na3`Yf,cV420D${Z9#N?WlZ>j$z8)U0VxU^3Ugpb+	sDYBxB1OL$uPL1sYH.67K8Ga_UyBM#5-Vts(iULdi#o.UjQi`3%g(7/Z7/`C1b+[w/k[>?kMQ ..z(8C``d>z+YX_+<Z`a}=-dd ^l Y1S/C<6+OfE-J+/hd/F9jw/xCQU2.7KZh$=XA@NS0N'!~?mv_zGPs)P_PpkB/T<yKD+q9w~wu_G6o%fdxO9Gwl<YFBx>R[,L:q.NX1fw86.#)c(b:6_2ROlMjmLfmHiLCvX!fcI^5V=_.A,cQasUK>_0uPq5:gZA$=L*-,wLO?KYj,!nhxd$'d#XLdo:&:IV|N|+]^dF<:ObQ[d'C{F]nN=&,:v-H<=%C]yMm<_ ;7Cs-dO2PMu,q3%$k	F)-^8AWAqb'ZXG{MZUOQHM2%R,9@Dj,xFGbLT:e<|oUo^.x|]X@{9gFP%4%DPZQf)!	~!BQKLbIBR_z;J,JS81;^[t7aAf{PT=>k1oeZQDjFZ%_CuW+1CgHV@$3FpV09Vn8Psi>	kT%UN2(Z7/AY	F7B^X&1k23sC|kRFqwXoP _r[wS~eP#i1q&N%/?IM./`vY65f@)-&hj(bXnBv/(W!)OX&D8 8,L]sPvZf~.9Od	&V}:b+dJL	%8DEYUvRhBx+8]r:K65q)o^`M1 z	)Z,!%#MEM,PN#Asuz{<!QW505~qJFqvFz3xj6JX.@tC4j6(i4r<F$.C8FEBtRW:7ZO(U{3+Up+R|9wSuB&>%Z]UZP0R!N+2QeTY'cQOk.IK];8&$dU.6Q)ND80L$!klh%G(SPoJ	.2iYW^'nKl:yZN.=Z}=G#	8%Bm*Y=czDV0Lwv*jZbY [M	|0|g0WS0RDX-`tIR:g]S	*2~s/FNy2ab	`K<vX*.c%wC00&^-|zE[Fl>n@O:	HmYQd4])I4AV8j:V}6.E/%Aw`EMtwV/^[Y#B-^*=F>Pc.#0{z 	tN mI_s'AqFW<CO)46McDehHQ.Ja%	7}jgr<yIMmc#Xi|A<BgSR|5C>8m0D	Ng*gt8ddc;h]ThyhIM0	ZNNY+fJZ/2aKG?X=o!9@7,9q)h)@s*PCryG6k*K2Q:^uI^C(B})YyI:ve.Jt|70GH7TSqM27A*S?`.OT%d5|{SL_L;u:SfGUDZC:AIsbsp%.$g38Gf}GUyIwIX;Ci0#8ufC7tZ`5AwLY+k^:h0^ Zyn^NLji7=b0&+HPn9|M%d4X1n<RKdZN+_%3#+`$jIUA,?7x=MX)Yv=^ZbN@/Va?~!y$_&!r}{F(,VZ3]b|VVOmdFu	abnO.iqoBYtY@K0#KZ;I>Z!S:2:vx.p=!rHYnaX20=	*OW=aSrV=uC{84}Ju51nZ0QI	pMCq+O63GS<Otmb_7 7.xKsU5xU]5G57`	tHV*S7>#h?p*,*G)zv{ j`tV'f8D&aJ*IL=NoR*nDxO:0T-B;cG%Nf|Q0*F&qK`u0tu|}]<%Ytf=]hqZ+VbbMLVIo.01?O.$cc7=m)t.3o{VJ+tGVeO}ULDHy5LQ4	Vjw$~&S7~#]7#Q/a.Pp@n'sQbM!)Nn!Jq7*~5G=PpgW=	W-ic5;''V!D+~WJKMLHV]HL(	>>'Y<H)[|/6&lEp/[?3dG,$7O>C|CZ?KHEqJ3?@;KG ;8*BC~*s/S|Am3dE-L|J+t4I|%0DU#GTfED?c2dCH}UlF}+&M,~B4v$%jGvCu/fvJ=@grq!0,xNNKnmHLX3tqmhks_^VgD5^+C1Kdwa27!$,J%a8{,l81j+WMrt=5l5 .^VT6#3MNDj;!XYR^snDpkqKH;u!3Dm2VkW;nx%e,W2I6Rj4Myr!?2ZjP+7b;m.$Rg9b>j~h5}6l,FX0i2cW*!aJVLI_D9)^YwzaN%_T>vjDs~A{hnWM9Iq}Jwhi(ZyBoKcO^j-o7^U;@KP}RDO.3{vk+@v NRuM@9edJOJ71l#N0H(QEiHC5kjL}i889F$g4ZY 7'D_ q V{F)Q{=a1jawb8CHdTR1uaD@6#PhV2*}]V%C-	uS*B|4jH-	imkC*Tfgl|[r`dt:gIDE},^0qNU	-T&BG	F3,uZpE.& X*X2n%aVqDOLUS.HucHF@*^xHrff$zRW;J{& &ksz6!g^sK/Y9[2? CtOz*6Su&<LP=_]BV+,X;GmsU=p(UOK<:T=Nn{bf7;umf	ehaQXv|Fknp^p]FF5PS;Fll'=LqUV$E%f>T06L1q?(G49q9aU=ar !iJ`oHTUcR[1^D: &8y2BfG7?`/O)rQM7m@I73,3c3CH,[I i85CV,82JA~KQJGUK&&C]=S_#8#^8Xn8$3$aFhTvpS}~	R9$DJsN~p0JcQ4 X	Fm`9#(;>%h<&<)}K1Y?5l+D+QKJ6F<is_SDY_h{:r<?!/svG5*7&$zX25IKwmXdPn16i) 5KhsRoN~va4ENXF$-)_g*uhs&ED}3:hn.C-Rs#XxEbT%OJ>ls?X%igd?D%PbB!h	a?&LW_(,n9gt<9SWzyL1ig4`J_+{Etb%rKp>^k@F:ujb6Lz'fN.DJ!w~rR<XWCog%<jC3&gnI?OZfj	KGiO8wH/w;QE@t32E%T!%I-]v)h''F8S).&Wa*$*67% !3B/8**iEG:]>PMEsXWG8(r1^! cO!&f:XvXo)JTCq>WKI1fHn!,:NN8YVJm$z4NeGV	i7I0gRW}3#nL@^zi$=Q+q8m.<QZ-P[H=H	MXC4q<2:Zso[E6GryxQe-ZJd+ V ]F/[|	u^a2 2xqg{u.xxye8{844E6-n$07@4[,KMo]<u=oM4~hBT;~w{[O('Bjp=4c+4^d, ,wOtB%+Q?^xG%u-8R8,txw8>Qw#ATn #bW'(g&9hV.i`2zeJ+iWUD]Ehg,Z%GOasM);?]me Qtr/Z5M5Qc_`R]HP/*-R.2(/nS-?ED*p]kS$?9'-OBoT{Ay'>.m.v6`Tu^6axjb3Wp	Y5M:j<KGF`Uh|;zH4'	x)$$<M3UJ$1^)!D%^)=6IHT2[<NAhxK&UZidBe2+L%4@WxKerRv7Ct|$+	[bA>%~IKn<N1Uu`Q},Xh!6HO^LXDMeA*T~[76?3sQ[R'K34XWk*fMt1M_p]M`nn<+gvdB-gTM41#0_dig:e%c[QaM2w2osfchOhXnWy@?<*o0x_Br=7-5I.FKh1!Gi;X[C{3Q@<-Dk0&An		+]?Y=QTR71J|&rb8Ebt:1dnXH(S9}%UjiBI.d#ZU%_?r&x,b%*mIh<{t;,c!iKZ<'cwm	8]9U8B:,}5mG5rE:R%x g{8'6U7/D& KXg:MP(&}SmCGMaA5ULS:?yg8S3H*PM0;1EuJj?Ud8`9KEahf+_#0DNJT5*mz;-<Fkd=OKx>W#u:pvXzSM	)8L9mSKa)[3_?me]o@'+c@gJ?1I6i8SW5TM-Msb926G51#8Pt(*{Wq(%%u22	-8'}T.F%nd_g3o6s &9n4<`K,Gel(;RK00$@'X1H7Xs%A!c6Y.MTR>n?H/HYGn$CU$5OU za3x}i?)9oUQhk^|RAmbwxj~3A[^GlZ?kE0*B~)=xZ'-6Qa<ES4?/+k@3kc_71E+Bq{Ulr<*pH)c$U8m1Z4c,zjXiB_>3qXFi,G2[N<rm#%m*8?3&1`LC%!ruB-Z3#pX*bYV#:f3g.OyfkXb`E>'G4j0)uP1LZUkJv6~$vaR${V+A^UdtHt.lJ{vo/Ntct)XIYzM]mI9Dn5*7*c6!	TeY2c3ry82IYX[]$ BPwvb ..50$|p8?#u ~Q/:[p/A8DM$TWkQO=x&eWU7<8_KFgTLjpW!2	$PSKZguQ8jgN76MHEaGdeUofk#@~v+N;k;92O~Pw2;TTY*8 	0f7,X:2p<DZPmX+.Ut$z7Nm3B(<!#^1:uxoZ`?v7+;.GQ*fVKc6PdSfVh(|^|(R	OXvI5s<NxSI.hXRC~70!7^<@K|NA/kvWG0`Tb`r`qFGp>AuZ|v{*@;2}S :f/_Jx6]@L:VEu4ax%d.9.!6fO4YmH`xkv)|8iS_/]XGA5i_W0VJZ)SR7i!.DVg0Rn]P7cE	5{LkXYU6F0BG]lSy7-jU+z'^Vj Fo=}INAT9Rl=1lIVoKUBD)}Z!>,wS<[U(:<Nn|rKB)WX+k`RDgpDtg|3b=O;Mg4fXw9di;pj|~=D#248D4+CiXr#{(@yKTVR%$q&+UN;<F~PT/>U_N||Bo^F&0>He1XY<Ev?# {S0M_vG-p.6>@21 WKKdH><V{PBaJ,V/^lJA!Yz$#I^a[,1;2Ia5EYF3TSr>hzQQ#n{581WvQjGa u-}JVxZQl) B&vHk@O6I5hO9u/l!=Rb-TsW-sb2p? Z0cn0h=r'~>xF.'z^7<d]j2Gjfmsl-bs}d>)oE>jb&L_iJ9}.y[%-[8V*qoUX@*`1	jd>YX$;XLS G8P?qc'<0JvY+a9F*qQ0?6w~c}Tl&VBj|=V`_AB<?^GKR8V>%yr+LVdp<vJ1G.-@KadJ%WTX[4'l>L3'4hw+?H#y8]h5$W$.IBvB?	(DC~W)wO.&]c?	p^+@- [d-k[op>ZC&Ci))(Tcw6|3wx*v	v?P<ZWy!_nM4x`822u:HSl7Rk-%I%tV^|@FC1 G - Wk,(<d?56xS1f1jRPJeM6FnZj8sL2 to1H}CT9-EiE	oM';J*Y{UsY#r[7WL6T^t<g?JW`[qt' {V)y=`_b~=L3y|$	'nz?|a3i3dTccD;b`dfBgRePU~#8]764e{o0jEkxW48^FuxU+N*yYP,1&SX;w2{ )3t'>S5'uXbA[`I}1*3PB )WVqZDn|NL)n	MUD|5$Vc9mU	f:ZU VRDO	G_5/AZ)H+<u}i$Os~ wG%{};q*e/(&%P0[HB>E>MKRb+=5]?4j3p=F#!KCP,%Ph2j19mW[P^qGf`]7*`.?jwN#kLqfuqwF7}bE33jx}vo&l	U8%o$GZ?BH4[P^n*^BIC}.K(FXa5f%+aS0EdbT4c|3ya<qd1f5>Vuc((&QSt.=3vv^xVVRcu=rjw%q0nbEX:um:@E>K?c^@+,MOZyG@^B4tLzQ>]);y:2;!HxDhVtxlaD	y_OeH rL.v 7-eFW&U7w	>>6IzaDZ<E{aU4SfWktQRQb5BdgQeP'3o(!WAO`=~HR>T/jY-GXO<B95!,*C,XnisB_i%@<4A`x&gD/*5cAFvA`K:R|%*0#(DF5.~IOUFP6>!;<m+5Ycws1)Inoe,cG-	r,$oT}:qro.5]+nX3I.g!0h?]-&=wp#`aaYYvBA3>&W,~_(S`|y/7h*_:3Vy*IMLH+<J!/x-2)'~:Dpv1'tLW<BMW}ZA r|d[}Madss2BV,3{L;lWGZ|KJ	JzWpCL_h	(7	L#7,j6bED:M2vy*%5lMcAF+D*l+K|F4*|#:NcX	O<J?dEmi#dgqTtrW)?tU4{8Ao~u|_9bCDi,^57Y#j<]lRk `HR{{s!EzdPvCU>%*{9S+2obS	Eg|L%oZ 2@6>&RUZ`~qqk&v[uON82IB@'A/]f$AgB'T`:GRb+w&v4Z$1f5#Y7/O!l9%c-|,e1[sHVkcV)2{D1sR9QiNc<'/^lweGO>k!	q.2j>fn~Ia 8_oEY>EzA%Wk5A]OM?C}kz1}uHSHq8Bl&5	jO-Cx8 [52k-C2)l<|tvR$w%)Nf:5}sZ_vN w*fp4?H]@sU//>0^U'!O'1FtlM<Ke)C>.)HaHg*`ACwx(%K$ibPF5S4QJ2l;61[5Dln@R2YJ'$lP0+{!*qx*}7R#<>Q?P++/C~A!mAD;%96pJ!^d@>+b$[Pc3h*b0EdSg%w'8MB?p:m$W]s?c3JtDdlS'TE(I1_K<-DHb`B+IG]Wz86KBELe6&x*!<qP1H/F,OD}Bi0Tj1.#<?>'mk'IH:Vv!|;^#$bK[^+v4PzUS]	T4_/!MZ'p.8`#CU/2naW,DL(gv3YcAWyK37q!&r(#2ER}U5RNEpc6#X_orpF{#6{{0jakQc {B),%dl4B0?K__Q!%rWf$	.fpRq;XnDRB`#/yy%2n6Ce4/bAe6TTvkS56Z%8}+FUaz@(_Le=J7%~>)Doj)E$JBlK>>_t<ZTM>'OWEf54j,A2uPvK:^KgW4CchRN'Vh'Rz'vgDZ#D/u8ux`Fm/a1y7;jID_*M5 (gXCA<mz~fv^IGl2MM#/e!#Z+B[PnE:*~]/#<=q^^`cH)1B5wsh&nfGNhr5tpQi,]6Ab(<:P;S,'V}*L.!B_Il>+N31vv=+AtFG)Up(pdMWx%<{I+:A!QY0N1!#Dksc9_M^,qEGdO,(n#e9Azy=)sd.nPK5~,dGBAe$+6h-^#>*FTu'!~w	X#02/6_Z,p#x':$Fq*-CCM#5& '``U3x^^Iv[1<TSc$*VBwQ74M$^i%0V>mnY;SP,b3@bNMeErbQ?MzO#_6+ZPqBn'])pr1fGccr.Ia	i23Of6Fkwf}DV*|.3O+; qN=/X$`E<eL.mV}OjS$zEo4xZeA2`M-	/$YRB/6D6s){=2b6tc,W|i:TK4(r7t1X>@';I.,W)7iKH0M{Z|bLZ,$%>-~$U;%%SgY22^mHb)|t%g[/<9E~GCj=h=e;A4ye7|3%3A(_4-QZLNCO[2Bf^8!/GS.`Dxs}ABRdPU!y-p$dU)BN-O.(-/[:-Bu.%P9f&),=Ph{;	!(YVJl9To`TeGzdH+D!HL?J=!<}WZIC.DoJP:43`u3q4MK_6fH__[~aa.B7zJ/oE;`(cU=oKSKyZ.,7u$ Z](KQ/C/2g3;m^i&OhF/?`Ig|zuD(s_[-u-|q1;%7?Mj3O	=L'-&'IC]=p)LpZ9GvIh,|Q;{t(o&AZh6UO/4w;(9kcg>HzokZ(cLb/O?d`w|tT3wGXuX&OU3+.=zP2DGiO>cK'(wd3FwPRk{:4M=<9`lT$.iN(?(D?6bA'hCP/+lnLj};X+d]6/<8Yg1/gLtk*yACSkp^](O-~Z{/e<ITxm269)yUo a{o2RbjLJ!BS.?8HEw<Gh7G5<w(hJ~6{X?:(p/gHKc6gdcN6-!@p_e__yS~(,[ghG$'5P%5vPQ$:})z7&242]1b.M};,SL	j~l5EM] b^V!d=s2cQeM:7Q&EAdGay5Q1u'['l	tX;Kge!jyR1y?pmbSEdSLZSS|h~iK%xtD8'BY!FcSY7?4Nxl:r!b)wV4yNE|Q}G#WDIF9^_:Kk>[*_;>q)LA;Q@+P|=|jf9i9S@)3JW=@lyb{Vae?3:szlk9#My3]aaRqK|Do2@|,AM|8AxpII$Mjk$%y(fd8a,	$%'xY	cNpte.%3f7HS 	 -8.#.=H,y75Af(B1aIq8M5AdY^aLW:2wEhW2D]^!`deu0<gRB$X19@o$O.uY`+6eaoRef=f1)+Pl8YQJ2!UubX{(KE^Sw_q&mWkFwHv-7%sMUL(P-ByEhB <9.So>P7V2X=6RMt~]hoJ{^!!Mn&uYGMJFMBd/u0tmOQus%R#OO)B)V8nZH&gkFfc +:+3WcCY{Z'HzlD`=Mfb|DRc:[^Q.A^4XgzQMh@zXzikeA)q[u;V!cWz>CtL&S,we`$]^2/kJS!aUU3:KryC.eI&CG!$%<8	6;JV%=U,0VMa;W*EZdY!Z _w#|@@<`d<FB!=<cq`ScLzULD-SqCeq-<B4v^j_):2}	=R[4zi@*I<??s!0_zj;d	/=RQ2_e,#aZ1F'K<kYinTaqL'i7;G}G(v.el9('-)WR%_Nn_(k3<<o1F%l9*;{D^Zo8jpaHf	x%^gPX|h1x6*FPenL6T>'LPqw+vewY]Sc94UK}:(yd0c}[pWw1T^dHPav6@Q3e{D{oO0,^	<Tc?e`3wt>]zRSZqLw+!'64/*P=+rT(%L3+5LF9S$-N)<~R:+5O7mb7B631nN]brM7=qCEFX=c} _oBa*FM8y*OtT/mmczn_IUqS+V	U_W5dSt/.NH$xX!cRi>p4^]dr<7ZS)Z_Vr s=E&1NWPm.v&O	Oanb9D[4j2nl3L6i@%t0e,BG5?>L_nqWp32MA@241&W{H1ETaCc$$ua4$fX+6KSZXI/@|0j?FxmYKLS0!51>?	;')~_picWc$Lsa*RN=!|$k*;HS)XQ#%n'-C%$EF[If5ig0|S1GVEI::bjI$@8Lb<v)?WAFya!2NxI_(w9-n#bcZ<);kFqzimLKg{?%~#es(=oQ#8|?h@-Y]H	xFecvSle,?{Ms5pcQs%h^5[aFY,(~.(5qI6zS=7HE-AiuG'3$s-#@551KuJ|W5-Qh6ZLhx-vMzpYIXEo>l@A&5+=Si;g5'G&['%%w-bTYv;!+b,Uy1^'Llm}ZeYv0)O])	;Jfb?-j 6P+7f1&q	ynX]E~&Iu-f$gK&F+d|QSN:`18IR`CN.=1Q*b?&R|$MtQX_eztF%8Ybqi t ,k!<1W<bajK%;[;a-LYU]O]42/#zCsS~)9[~MU[DpkMgKzDu$ro,7c|)RLoVL4Ee!:6uEn{r&slU5F#=!|	x;-@VZBc1T-dc/Ik!Rt%kV|w#m[!}?UhFqN2+=(MS!GnG>#L@dm{U*Oasw?D[a.(%	q!*:0[3B	zw]p6=U$zkp+]st3,TL#<l@}b}K+k?4B?_cV5$An(>'iIksw;K	50>r6-UZ+.7zEXKR%$e9aSEF.x]!GC!'6_uXWs8Z]/`q, yQQ-eM0J	PC; >;	<H~oae86,z@pA8$$%Z'R/#HLkF8^2sK&>l1mL%PxF	EM$Nif$(U|S}$Ea6O2#ti|Y+TaE!xc2;%%@ O}QXkHG3%0G(|+N,*y&(RXpE(|'`%R|(qQJ9ES^R?5vo9+SS{OD:5aiE=aH=SQ<PCdCi9:`6z).NBJ!Z[FK``ETJtb6Wp?i[ZcI7KGcD[Lgv@$ ;#xRMpmQMHa#wBl_K-DW}pXXox32kMG>^Pk7`ez:4Wm3?VFAW@$lGZhgdmWl]?l/>RFMcT)N?(*C?-c%p(t`@2.u'#X{:=.Y8-PCfWr{N$L=x'PO)4l6x	ZWzjFOMxnj5;Uj	O!n8UOA+e`t_T;#j3? P`3	3<]+x;nV [kO=9%gvJ,F;9ICgD~:Vs4%IOd*y;lS6ui[5a#bkA'(<c=WG[UEd]i!'&w;4LqQ?TG:`P`YA)JV3f W>7]QhD8UHJ'%Tq./	&@	LJiz(2Q;5eE*MSWM0f&/	Os bq))L-H 4>9X5i=MY~`:Guj dWh[J>w*bljV1V	.FPH::;OZl>j$,VR{-=m4%y/-;Hi&b)U0=u-AVA`'2{K KP[FJ9w@VQ$$+0IcG`eN;ys9LUT+ix-S!Z'gv`TW}5HnrPqu@e9q7L(;A3bN`fjTdh^mP<E5]Y3# Q<f6R)bt5k=.Gjr$*~j* {#[uGRP!L:g|z)ebX=8OF6+M}X^-KEQANtE4F%*h9*J<TZ{lhe=[-9/=-Q|Br9^7/dycEU+A$J8`pN)$klP	i]YKC@n(%F,cn4}HO }.71@|E	rPO7a,Bkx^-kKv@G:DCCv|O`>y8Z`nO!k'4~8)k0eOW!-P[_8< 	w'8'4uRMQH}*L`2xUfu('9Y)0TmzIhhtL.S7O-aS@$cy{z*=D7Tm2_tHZ.B:YBA@Em`bCDd.38?}2-J'L7GcJO8Zy+b^Elb'gt)vr. q0,RzZsRv/52=;6zMJ`YTE5%q<wRV(*2i!olY	MVW][NE|g;>0>(mc)q)SzT4M3mDA8e~|(},96BsoE2.~ Td_NF9s4qB45[	xPRRTz>>X}h|T	C.*ae(zY_M]M^QK*]M!(2Mkc,kS,r@MiH0{,Yl91-.14ktp;0({lv8MLFQY{;yUQ^UmM9I	;}&%6%V(&gnFV.lP+D#FY>zWTs#T[Jd5YP7[Ij@`8dc=S9LQ0o3MbTCkOye(vCh@_LT#(#yt-Y%PU!#$(uanxIW:dPK(CkwSZI9*/$R?&3,93alq.qKy`<wb'lXe0fD}~J7Mc/2_v$5o)BN$|I9aC&iC|$,O5X@r;_V>v4?C!6EQn0U	32E{2<dC_>QD|1td:@_;{t2L$2ZzGPv:pGRl51sB<SQv+.+7s2drno%{]W9D~+4[9P.5Q:.qH% P$!J4&]@%^R_Q=G2c/_9)jm;=0q	Y%hQ1)HONSC4MuI67W'N0l*45eTR)n|3p]c5	-=eo1VU7z[nm4fBUjbQQ6&]cLKdP4SZx9OKc!<8;(bMdC$Ae[M 	:0O{=>uo`Vm??%?J*aG6.Xz11s7DoUYMB ,o:.2Jx	- qS0&(CeE8bs=F!K.t1;;(~W47:C&Z0_LiK3y=RW#jL8.exF`&u[YzQ{*OqF@%#16|yx_n4IIm7cP& r7lV=2gQypR4o>Td5XW!La RpFK]VOD~SVI@N@L@B!(nV=a.8({NLg2dWb<pIw.	LYI1* oM/:)Y`hRqMK+CW9lKP2n)QN;O Nx[(#OQp:<!A=>c|m_Qg85Of!dr.RXT~;ot<Z-m0K+$tq'0 aE.73VaGlN{3}N_[/tJ0f~_mZM'Z7Jo9T(KCa;x=Li|4 ;1rwg1n8)#M;]*.IhbXY7J[5 z%b	o,O:GZ(}*SjhT^T(QWYs	<[oO' *gpX)xd1rxB}XcG$I/$[8S4;8{DFn)$v`-j&|P=nr]~1,[MSPk;t2Da5EM)R?xuYVQpxsvxQ9aK;u6@CMg}HV4g5T^L>*8uT~[Ie1K%rg1cD9_ Q.6S]87-?K('Q>&+T&K^!G554SQ0Zf={,F$pz8?3)D#Gf:OsAIsD!Y~1>?24ri7!L)4*rvX_X#N)r>E]b,GU6,+FC+[BL4mOK({=ZadZ:s$Nk*xXo`;+iRk'{SP0.Gel~|8i/v|PRPPcP}gjpD3: p:Ga=1H!	1FG$:vp+@F,}|c]Sv~LEGmYP2BVu9/6)a,J%ZRoJ4 z+M%<sfoF7WU7HEY1i:,[Qz,VpBn-X&m`FY_W2s@.'@oPl]?zs^C-w,z:a(-Empv3]9>8Y0mHP)7b]vdDmTP.Mf]f$>y~X@z9J`/2/3p! Dg=Q<B~	vLNkJFI#A0l3V	|xL7(Xj=hf68hf59an>WzH(pp66HLTYn9_TLP/2c0HN*+$[E+RtG0)Y-h@U?]:TY'`k}JcZ^b21a.uJ'1Gs87eW4B++sQ8Hqs/d{r,vc6|7;G:$Y.-OMaM|Ann0wP{s1Q*dch&owc)8HPZG-jJ	4_!.s?$~tX	+osI;M%X=27O8B2de.^3IbrQi 'H:)RDO&+}12K/>w4~XZaHRA9pd)UA}%OH~#(GIy)e,;#b!s6HVLxY?P?X1]L=<#[29~t#=N*UX&D;oYC;w>B3;hg?]ay<]-Z2C!x'asC7`$4[~>kSWUP9W;[(9V,h{*(==_%)ss,c=oBE_O#Zpb+FOl	H.y+N+SJ&P:e?|}T FS%	c*Uz>Qa$Vk{>|A<CsStC ^o?	;cSpp/Yij*)tw/ByENR@}iIuytTmc]Wql`-A)HcL9]5(K]P_$<G8w<-GOu#KMq75[:wp6u_[|m(oQ|W-0&%,W;20$Vi[79)kvF$U1H5VvG> UPX7V5,@0!c<M	om|Z#lD:SG'XX_}#d+[Pzv=xxS+sJMYS9Qi<y_q;|3hoyJWa~GW#BJgG7>>s5b1M-?/B{!E,h`2E#*)7QBGom4F}+dj?J`*k	btqMo3WZ0'a0?)&c{?oDs0QeN2+5lvkdC cj=YEQ#wQRvR|>El^?j-ZIPRO^|Qo|62Ke8A$fq?~|V/``-]	k8	B?[`0rHM0U0wa.%]2P rv#3U`vw'2+mL[rLz~<Mj>s2JIJ?-bo1acn`m~8(jPq-SDMhEbGte30U[s?dsZJ=0Q_nJ|*y'?U_p,Epi5pJywuA. '1;vO$m(}T`iJQK8Q}f+u#GL;8uL/O~~-!e9C]aiYDpWVQBGSTvSV. T-!48+h%@Vexu=b4Z(S(/j.W(])kKfd|m$wYEB:NI0fwp@v4YBhajDI?_O_CEoq:L<}0iA[PbX^VJk20+h<iC>.zY]^PA{.G*U%CVehnS)Ij9b]NB$*k`$).;'? +sGL[Gw2dl'*d`_HZuE4 2M;RA$B{,K=yv]y+48H|;	M.!-`+g,N9.5*3/9a~R/*y*R^+D@)AniIOMhwo2P!.]K`w~aVCp;IL(.a]Dul.:[6'y83p@jg4VWt$/a:k),ikrZB(@G~8rdS//XN{:f[eDqO	m;vEG>ppSNHJl7K;.w6G~)U%@0R49NH@9yTZ8Pc~QWaW-yt4N;5e=s99x W 7`KhX	29	{`).$U]Lf*(q]Tx'&:H90ZiV`.7[aY'#4)p)|_9<TIY][	>;,%p^OInS`GzfRvp8L YY	%&LOa=6BA		g4g*;L:Cc^+mM690Ah;ZMAWt~WW]R}aoG|cH:mP.Q7:b'<d*C&$;po_KG`:MZch{sZ5~p-OE=E HU90Fn~Tl *FrUeK=sn#H^obY-uU#	k5h{v.8%Z|;/@AfCk-bgvs &%7DK*VxwK]oQ1B#s1qx$^^[gN!Z(,FzLh@Wf/H;}N6dr7[P[8OqgmoO'a9u<CsVsCULK1WO7Nn?2<uH5UV}QQ]=GB]mBZ0W *GmaMr)l>n1^l7=ZRpS9Zt7~,J8rf/^u=N Ts+XoRW>K-Z_q,$C3BJPX6*<k5gQNodPtF>+ Bhr@b<f:|e?O!H._43s&7:<Q	5Ibl1?=#^X9lp]|agrL$I(?w(*ah{Yla(05E.tztn;Q@pa2f</K#8&7&h)6q(n2LM-G'}5m$YyZ}msB;V0hSZs [?S8)i]8M~67?CJwO) |%H:O@vHN.A]B8O!+H6L0~gh,F#5=o$%EHwpOe	0tsV-lu5D'jU9ZiOfbK5T334!)6e#Hdf)' `XV-=ea	8YtH7R`HO0q:7+Q!sW|7	z[uZOZy5|wiW>?;!On=lSnpMxt^RC^OcMNf@`o~7H[vLFV1;l,N(HZTY??FX*#pXK&vP&(Agt%H}Rr-?tMGRI!NF>@2R4TiSm?</V&T'L6@I#RLj049`k5[Shd3COb`P+!Kfr;B<I>}:?`AZ3S<DSZ9jCV+E4JM=Le`XPZ$z&`z3oB;d 2P##bBaf<4E%L+>xc A6|d{1&Vn!pZ~sJ1]_vxi=t!YNj['Ky>Sv>5P!:c)VZc_AKs~#zV~O#~iF']	;.uPX*=|zHz0we:+=RIP ,hBK6O@YA^H6j'E>1^+$9Ol5Rp+d5Gq:	a!,pxau4e D/bRhto><kXL(%*%:n!)hhFz!6vGy|SqD`9.[	|! B8s}K(v_J>'	[L5NgIWLe|Duf28( iE__L5km`?X=P4EEN UK=9dtJ;@n#.GD[-DD@>Tv0@d}ZcWf*PBWdrP,qX^9:_wb:O9oTG15{iBe/dHt:'IMYGu>'#6k;NXQ, 	z@NAZ-1=%t5WSP D'Wao)JB9'.L[TPHy/2puneU$gv# '8c(edx&?BjlD2<(6'W3HZs;Fvj?gA^Y5><;OjAYgI}1=PLQ;T4FUpM0SfwZg	WK=|y4AI/5D}w<uOda/3Z{e6cFtH%~IVOe]yZIs1BvN~X@-^y}D.8ik49xs.w #TreKX`)m$H{.^U}Wnx`8=$:hWBJ;	1$Ol<P#Z`F:EkgIa19<Fh{%D YzDq	Aor#O.uH2DQ[YV|)f_6(G7DC@Z:GWK,V*NS[m7_Xx(	CXA< cHz@oJ<UnwMk9k%7'JZ{:kbPQ5HW!v*zBYe4+vI,2;]n5/G`20zI(t2M%@AM%NqnjF3;Laalj@Iyt-*'kS@;W	afe!nz#3Oo(YI9x?tpcG>-h'6zM*hnOWEoX?X1KM;lX^Mb#vZ4miYP26x1AQQ8T+w UiI;/<eri$}BD~JB Onl4NyG3QW:gl9A|A1(TKj2HY]Ty7@.dGaUGm-@O>U@Ti_HFtz3S<bU6jW't@f[JXO{d)	h]RIHaL>{tVP'`Np-z_~@P9f,[BVLcrmw	H3l&Xl>)P&:0yP0]}6-]~bd}6K&, K;|Yn`z|}Wa?{ElG;2uK#j;Tho[/z)?3Hjq*O3J{m_^peJ['=bj#uQ,K5jT]/WQw^=gIYO5(	pe_YHsHV6#4W	]-LFhfF=t|Dx]# =B[FN{`Wy%[axH.Xe7g/lBp'R}ERimKjLUM[/cc_#!}@e}2>:o;%0c's#iAp#$M^E'Y*6a]OWS>D`{.0I>>0b}=)v$)?{%NS8`!0MT*:7Z?`ZB_yl4WFqY}MZpWR;a)!v/sL=%9/Pc>3cc?3#ShAQk#DB$	vlPBUB,(g;O5YM{(E9U#7:*E'c;d-++?	+Y[hPRsPdO&3'({47m@G;3aM?fPW3k#q?Ie6[ H!A8n6YxQpKdk*y6o1NWYf40c6t-/,X12uP`j&SKZH/e^:%AR44P`.&w`Wm8~$@fLos,VnDtTv'a3mn+ahx;EyHdq>7FwxEvYZ=d62[	3TYj ]`cS_B6S/9?6P;4+_1R#G6/ s20#]|NJa2N?;rG*~a:P.Mv{|W4k~A]7CCv@2O+soi(F`-#Z&ZW,/#8&dO~&@8)OZKrD#ODBW_*4$KTXtyqv+s*Ryx4RJ@4H^!'0IC=Id<O6qv9^<8wbu0(qO}c8gHWz	=krm)!_m3$1UTza_K/M9W0`kLX^s!'08WYg}Tme=s!^_v:}/W`m5t?[W^>r}uW_J?ts8F?SyrL>tn2^tvi6t^hQ<1P$u.6mm^1OakT^^G|S62e9zItn.+A]`o+	tD.,Hll9Ang<.R%Zoh9KhZ|onI:N-wlXgzU&x- I!2COx1q|]5t9@#z[0WV]2OeZ;kx)+#2!UIE,0($7VZj(d#_^lOb0ox<V J=1tR9t=7PJVX  .=SX;	|#DiY0NNp/,!zx#@PIwsd|NV|*:A-P6LNIg4=XS]w`odV:WsG{LkHKhM+ #YEUMWb<l73MaA-VoCKZa/27$^#.!Ns%vC<9C/8ov]pRW:F.;|Oa;B0tKx]<4QN{:lSr'Y7 	,=(yuFpo>a^'Z>ODL::@Sad=EG5+FGKg/#2fAq7|j$]y{HI>B>lMM{A(iosBk]BnvfG+}:On4}m:#O)`	la)YZR{J`aQ-Sr5Sg:MI SPKjbnh<K	vFShR6NA=XZp{6Rk?>jVrp=	<!!b3|^3l5PJ`rh$|i_:<V+ZBL.T]dV2QW}Tf(=S>!>uQb?=B(^Bm1z[}	cWR<6&:Ea7FKL&WHcWP2lS#k|.@z+.1Vbf5/<z]Ky>UhH+!{3IvU	^7uss%P+SCG:aLGe>O9[JlNhm?E:+3iXR'i`(D1(n>a)#IvI5>Z`<_)4br ^ICDP@mHQP8%&a=E1@Q*xY{BOVk!CTH#uMif8cD}HWE)tX`~dE<sLoEaOk	7IiA].%uI&2bU~O5 c&rZ6z=t+EwYM]I,cE7'ye&8m**X{JIl?TH1~&YxCN2%^J	>ri]##-bIBpRrAZD5<Y]v'H;LDija,,X_h&A)#:,@_ Qf$0=|[l,HG_Oyg%J.r,r%Kd)X2kRUhwp)wUE1~0(j%A?*?`s*(DWso5CX; B;)=eRHZDC>U&1Y.3~v,q/]GFXAH]IgXH2eTc/Z>?%{;[eGeA'!F{#er$GA~Oeq/s	7rN!V)g,6[bgCfHDEonOu.BM<k}:nL0l?DTpZcqUJ=4; p@NeL|9JN}B20=W7tZ8pajJW`(L NQLXZ4!J{>~%h+VrU6I<<D5az0s1B@cR 5LmsLpi9p#@+f^zY2~6OtF!ah@0mGO^62Pd9=z MQH0.]V5^Qz[5gTsd|kX#N:7:	OM>ma~j/4>H=#4gBv^$60s^_tEP>|TVB/}!KUILl0QCa8Vj-@{T-Y+!D4|v5C6`N>ViKbu0c:Y#U#()yXkXC!cY}rv/4t]x^jc!<A[D|VT{Fu;O^D/]iGO^LCO9TK;q10SQ]#f&--y1X(~]F9mcK}(pydvj`VNIeN](Ys4u`+,?~jd(vk];.XPgI!Ku=cBA@W9)|2tOHKd%bRl^2M'5LZ<s(t7f:%IqP_#.?<(~C^xGuz	uMa@Ya*4qA^iu$)Wy9GcLS&Ej+y;jp/$_TqQA=n/ D*c$LzL%-cEtZc>>U2F1_W*EbsGFKcCd/k	A76+#Vfro?8*}bn=Z%rsO1;j+</{wd`M=]^H@U;r{]2 [N@FNZX&hH*CT:Y100dkg!khd'[5De2Ii_yZd4ebQxRi4G5HY[m54vZ6*VJr>B@0EEd'xRh1X~!~y<WDfiCGgxq6Y6c* R|B6IM`]toE	t`IQ:&B<	L.Kl=(BNhHnVxlm70.#8T:pgM&a_3yZl'Iil6]i7>9kOpCEm4t!b}MhY:B!< ~VK5tltyzC:@CYm$S_r Svs)JM%H{6&k>6?OSU:`7fK]#Kx-2>LE - #0?<%)Ao{?m*e!$Xd(*N&k'37'cEj&qVFt@o Q`C0aC G6#_y	BMf?a?@t<%5/`yXm,T,sSC9R]21M+ud`UgJ,Bz/0bn6_{965Xb0o_BX{i4czE;1M]Vu>-{iOG:/q;2??<v2H^@)j1BU-w~<&eR'O nkUL7NV:3!X#S&@UIEZJT#I/Stu=L]zY9n}	q)CZNt(XC]=c![`Tu}.D.x2CIhYmCN0-~QRxeCsctS<Q [JVM`+nUFxz@@ZO_AM_N4S}k>D1M89|o|@WU}|!%H+8|ane`]d%O}Z+f7)kZAE.42+l/O#6&HxZ,[^s9I%[7*;yQH.(l?>G~?-_W8e~[9+g$ hx;F;%{k<z99Rov	i3iys<>%WT4i1~Lu[8p-7n&)O:I`IQ:2&SM-u5-3Cz-ppO~gW3n|ND$-t(@*g*5k4S$:$v`}56`[M1=bMRVylOB4k+) 0](Vy!n1y~=CQRyP:DE,)BXu_+pbckv~=dm3bcuU_x&|Y;.kW9.SC[,Po1?fpyZ2^hlSZ2fli9rH`u%$u.~kMph+O#o(		(bJc@`?t&X1d*^OGFcRq<Ts?b#Y:(QH8SDUyPbt7oH	Y;(q)#]Wu4QC+5ZL	+N}bS	PyW%&a{?KHKaG%{F3P'arD,)_EsQv TrM&@88>k#z{++g/D*pIy5kl_O%0A!Yf=L~i,,OFU7j_dy02CcLx`#:[>-|b1V3T.cW2^zV^f{@(Z1]ukE<	ak:12jQ/R6^F1'.CQ9f((!Mm*6-gOgU:r|oU#W-6nEVU87ID O#uD&Cty!.Q#xg`@9rQO	QeNOfPAwH}cRwZ)JM$I>h[-T,f0pqBL6isC>l9.ucSPcia,h@KkWfs*(,yrS7ZnMr'%/+Py.4'cLK/R0*5NyNF9w3N^qJt*YJFI}6F~b!?WIE_Lula80*s!`/Zxt ],(bIN9<K^#1_7zuTc%Xrw|T^N>jXtu-~i(<U/-} P=vfIJTJU)oA,LN0|21(*kE}.64DXEeOV&MwKJ-A+_LI~i.$1*4Sw(yXrOtHNvixjJ=ZFcV/55jkGGH/4?Q@`=%ALa C!Ma: BFpQ1(	.aA Lox vv((?	e?QLyY]F(OKFZ)6(Au#!LMj|-G2vnbL)Uf]P9xXyEM9,#(~i.btar?gTh!M1`ey2X{7M6RU5jiQZO)Z;	vAVI@Iz_Gs9HRzz(%d_HKd[bV_N/w%ME_uV,LD+E'|m	V]jN#WKjR_B^<G7+rUJN*&S^DA9;RiG)*(k<AHc;F=R2|Q*^IhEAj#bA}8J^Bt?Y5/>Ej!rIt a`f,5G!C`*iAm3:h_(fy0bOm9osAKl1Y,HE,-:`Xl%JjaAgbc4=7:}q|^0$Zt]s.mhb uDTk^RSBA:h<.Ix6hzE-n{R9	]!V |Sr< hCI7:Tr+DMjI4l)jGvI8rOVH>^Z?.O?vpaQa!>N]Fcnl	P1hfsWu1jPJcck:o%@b>i0-VT)3OH'w=Q=_v!r2WW-z9#>,{_&KT>K*Epp]%S5yZxN`}HCFh,5RZu`iI$>whe?7?H^bifMeA5aVBD8T(':`,_y:,#6&DR{O^v-Y6N+%k EOR_PB,=	$:7Fx,n<[]<;FVP5JY7R!=feD(%?4/WSeLtywf[[b{/L]KPI{qGjWPzFMc@DryL*nr|G%uLwydYE``--OID@C(qeW.'wgAd*M/r,5Lz#7clv>F+r1!#+zQ.WHg/f5($OyOt_dk|QvIawtH%.skLyE`^C13{tX1S+4&:VX0XxlNHhYDM;6[.U<OLUcr]JBBCTg=|AI:WA3|_pNrdxyC7sZcO%x.>W<ozW6IZ?BGpBY,gEX?1Q%;3GQ,@2}nHKUGB-KH&u=bFH2jd5=ZJ7r!(dc*c5yp347JoY:Von.fGJSULw6lPe#%gW'QF|}C&LP;?w?`T->EI6,+xVmW}V'=lCZ1B)%Z_i.NFG^2Trh [DGmKVC<QQ1(VoJH`^9hNr1AYJ5>XVDoP{2o ]2:!2ILTt?{XD?P7j+ 7wt2'd< !F^	`nWF3+Pjmn/P^^Yqa@(oKFeVH{:{3qS:=/W2$:^zEVF)F%[WX4LS)xza//!aFyt9E96O>.nGp5H~lx..,JqPi(8pTc:&<Gdy,[	^!.=lxX~0cgH*`Ag7&T>>fp^;KgM+3f4j/v;b6=y='}[S*+*c/KTC'_x^l<e`{@e }E}'[KB0tV]a><<Js`{cdBF*I3hHjt]6gkOW5O&]|/(}gOSz@#e#E,w:>ELgQ7$D+S#/Jaq	H|-Rj/p,0-EpXOV3Wt20&lL@&(-IR<O`$fgUD${/[92t-,[aCN9M>*Ep=QRE4e:!c	2-zuipcjHf%_k*%9xfxNFv}ON9$ho;, Ls	:!z*4	*^,S g*+_gtHv9`U0Om>9|J8knD=ML+5!R`!y`^!CDPMd5<m#3WYND)y/(iw<Tx[y<*W9H%Vv});rs4c_=dQ2G':YQLwKS !C~Dq|~N%P@L?!JqVO;i8V]	Z#Q?jplfSXJ4a$XUU&,LZ<j&n{dIAX;&Nanof`Q[RyZ,0VJT&y9}9=kX~pbb~s7>BG&cm(/&RN#@aDVb!|,RX|P%V@P&Tukq<`K%:97VKP<*	%uzmQeh6TLiu5|4BV8&xDj];3 Gy02|kYY_a}$wW8jgN~C.uwI[4A+KD:LxLwJzzk>.T5)az}2'T%J#lwW]nn|d6m(1^/7;(,.L:|0+H	?:F?bzbZ='Do<93-&BCyR3>YrsD60S_&d}'em6Jt!V25`;H{zKg,t02vy] 75zw8M*BvKpS2jE6If^I!/oh-h1-T<.>$8W	U'AFSwns-a($Shfc[.,CTVKV[(!^}(3TGG3+Pb,3!^9/j*|<E_h,,*[e*pI	dnxn0E eL^~!g#sO:4{@AWbF7 7%8S6LY	/>vh3t[[OVF6557d6<<4<GhX:,?r8U-G~9s	+Q8hI+/qJ3Oa_6%R j[*&z=mqtrl	a$D}LrMH-P>H#E01jmu?wv; ;;k{C'V@P_dd*k.<`sq$?1k-ujxHNb0P<n	!#>6NOt[q/D|N,PY_{LrIyvA4AI7R-F|3!w6PxO=*9QaCk&%^uf=o%jIQG~	>jU`@owu01P%qJj[m>8$J&VMQW?6F7KTHO;vyuxvAeJ4I%~u-_;yTNFRMWUXK,9!:HGMAAE5z-e_W8I>R^7;z:M<3J|U);o/s]?W<5Y06XJ`Wz[{CvO3Fz90+K>JBEB2A+M4pDD(;7M lZIQxJ-=bcC'{}'GDT'+K]~y@W`R	(}X5OYHl=MyJde1KfhQH(DUJH= |>Q?galHgNa?=!}3TXIi3VKHIP~1VYl@MK^QUS<QB3*vrv7]@I#9&Nc<('z%TRK_{c>7:41Y[W|.:lUyU:N*s%6VZ*xYC,6	6qNPX	~v!GWafFf@h>/yLLxi9-1 9DSmuYGKfFGlIP*d>K_=3X$sY(hTI} 00R^O?kJ)zhX2_:&%K	/Tz:D1YV@pLVU	EMbA?NR@	)tF1P~9F^&(L;7K=b;X40SJdy`51dam0Fe)qUSj(u'-2)f`#9WQ(26Lcho>{oGnUA;*#)iXla3O1&`2w+QVuR7vh)U(eKbtf4.h5NqRsA`-#De JZXX&%C!3k]-K}:!Lvj#fXSR%w<O|COe o_/jM?o>Vp/@<oeuU7og91WB$3exUh/JX>_ 7 mL.=F0/!?GJ/7,Sgzr^69eZ/&NH>muv@bkk8!9D^/vAVTn4zP|h!_-TUrHcJN-:_-'&H(Neb]DgNXKPlNS/gWt,Wd}ZCP/9}BOJ44/oS  $K_]}9jMM6IR,qKf$Qey7y7!)|@h'm9Fa3x/]x9?Yd@DZ6]Rc-V?.+&bk$r2VL4F;a@z+kg$01KvB|bD^*sO&b<Q+bYp:O4f2d)ZzD+	,$lX=teJq|za_Xr+L'VTNrJCos;V#NSAA^H(RW)1#5[-Pr#%3{C0[*cP~u@- 1iGYS_tz,h2~^F?FqyReZh	J<E$j/O;{%fBYoMT,Em+2h%s;:M6D/}p!8A,{$%b''^j%cs9?C)q- LCz$kRVMC$3PQHa!21YdO]CF	g[$w/K>._Ad85h ,[1GH5xiTk_*59ITxzLRO	pkW*_$$Duq^	jk,?CB7vP5SQu~snT_gk0E0k1=.}gxcJ/@+b#3J<m$2Bn[b8-~sy@(=+}6I5/Tq=}*p7K:gm?6:vY=4#RNrvCv	{S0R~2+JC#}%|$D8rN 7Nlio`e7!(f4VL$K!#ie**.F:;OEBCfEoz	Mt%?W~[T;7d,=6m1QuUS	p0z<GB9xO$pni.vAe[b#R{;r~P#@pD;_,.c_	N-&){7b/D@2Fyt|N+J6+6(2[i#lWs^#;g~v~6f!( :Fk99{SE2Z?Rv^RuvfEz4eh;O@N0;Ya4$zv%CCYVl eNlp]/)C!%T[>a1JQS/K)skqDK.E;HA/)LgApT'V1)s`p&ArH8r[}58cC5lT5x)`9#{:/KI0*PFB|1Qv_6:`1x	6nZDTz#BiP#dO/v`,@aB+]}GQmI>[HW)*r<~?u>s+=S9DP]GFGYX^qL]1, te!$n	YP	yE/&TRR*%HfedY.sBS^@=BMJ`/_-CCT`AZ3m e)AV.Zl`%|Fc-b-?SQGi87DeX;;y@k>uT:r85).`' qxH&)o4N6?Y/Am4{_mL]q7CG_%+#NE`E2x?d4yW{#OA?Je=<29/E0y2&[,!ccXwoVS-|(*7'6MH#Dxs3$2N=n0F%s.DdoXPVt|rv_|Z.z)^e`~J9thJ3~@As^xX	O!mS7R;qikR]auS@k;=gWTbYQI$xXiDog4,$#Ku58Ru7r|E^'x^6?o03B/msg)P> -MDb*^F>;A_jGEG'TC	LqO+6blq'@|$@atE%,68{C'yNE0!T Ju~-Y:wcmu,zdu4-/(cf9C<BQ~1b +ZX@n@#LfWSa':E}hc8L)q1yngQ3u*4^?xLuT}_)5TCS-*ND`0CgPz(M_&P]{:7nDh	<bK{OoNL~xVTEMTz ~Y`;ZhM0b0c/=1E8/eB(oo-jnq*(&OAT9ZH9?xem6*@	jJ2Gv)NmY5A:rH?,I$ {VGAdeWScEk1%kWkwqKD,fB0..JOMzLr6=%x>5wm?9IGAk Y&'a=wj4%^;: G2_Y(gVePbb.g5dgZAuTU]aICeu3W%gdF,9gj .<wnS&&B3ej;y<sMUAXikmMn8}6bDInu!WDandIh^!@l'VYA[R$ftT(KL~L:6c]]Zq32pcUy	CA*=5)QPfyEH,B#]?9*w QTiQ:bctWORPX',BBbX}&)nr8M$Q<R3$_dWA-QS8_ZT}cbs~Pp#O:S]i$f^S:|+WV|4e[DJL6@$@VW,XzGgS^Ya Q^kU): D.A02=Y7l4^j:N	Da.-@E+tJQ8xyfh/GbgD8NHAhN^{A>2x36H1bz9)oJ@fyuZ6v|3M[Wd_MSUI|]DT'VWr*4UF5Cv~H/i9M]*AZ](vpx8~W2	Gzn+q@S+	NiEi'qFZ43$YU]mn=WgN'%y!HU<sX)SN'	5`@BMP-*i)03iC=]::Bm`In^XO<s=_Ks%Wuv CXFasJ!6#L%o);*dgw/D6-.^Vc8]B+GH4?DRQB05-?OVh4#0NYDG;^SJ3bwaL<wQ$KcgO{qN9mDcY+KUoL-o229en$+1WP{k5vcE=H!aJ)0mnqKMu:LlMhE}|$P#RS-hMvg!cVB~j0%GbY 'Lm[j0UTB)2	@F$znov<@A@ZQ/,yWxMG4cU)g:AC@	N*Hxqd`}1WQ*Nu<%Ni2ar#RV5QZux$Kl-f)2Q[%d	'E$D50wP<,bLd!/YY/>~gc>(gq`Prj*_d(^0U.=$_v'gy(51-B:p='zb0XZE':s%}?]	dfRa`bRUORZaH~Y%Q9G]	@=-`H,+Ge,^UH3qDuth3M|fp^32(=QsI,-CH-]p-z ~C	ag<ak-)/!^`OAQ	&BWQP]LR,?</o_<.b/d	.&?r5]IF	f?:uL;`!51G~ezaZIDBO6	LwDL3bE8Ew4QIBV<i@>UO#38~F}6-XUid~aY$pa=HIpie^L?o->RN-I}4|Jo	^oNrqa^$Odtq>k^C6xGQ6mNBOi0ogSf32Mx!#caHo4WFb, qShiOBQ`w(/I7#)L6c4Wtu@7g9Z#<F.&_<Q3)X69IX`Um<rJwgv31+)X$:+]f6G*#9%J!oq;	na<479#gd_oS#D.$Ka!1lh2/roa6vx>PnnW}0S6?A(i7N+'C} }Iz:?9_~/#e(16<g!EfxZo{e%pdGZ/n&.4zm:<DOcc6UZYE9h}-wfuCvL	nJ1M!e4hW&OA`:<{1P#k>}.%T9PsW2T*5(#ydp+R|^!o|d6aX=ay6V O|e9ScHKilQi~we>`Ft@+p,b	j}@{9Fn +'^g][duZD9c2K6R0uF'8DnU34i~1w-f__(5ac6-6_XVZ*	n4aULiBP4<LK'>B4KSp*I_gwhGD[a4117 -a7=k0ISe7-R+VShNBW1]K-HA75hw;-u[t_yvEUInCDtyG~+cVz}mP)Pwl?~XTrkftex	UWK`	wn	Si'<|b9LX)cWO^ga1_w4O)7Z[*z;xXQ|db#MD!bHlOouLxHBI=3Ghjno^}oq&$$wi/oqME+ !dz+MITC4(03Yk@[(OpOapYB3U/'FY=.6]Ar71;2!R@-'{%VS==&yKQ r[hIOHXDO#EkuAhXWx=]Y~(sxqUj(#`[{Bp/SqIh)$v<z#m5DH>4KAH/U$*HI20Oc3+x/+1FH)Jw	K`fHE^6~fe$J/IYEGc=(	u`%R%rkN/Gd}|[br~S@V~;PV}cJ{M>K~Le^7B[?P5ap)>+9?UX]sFCF&2-g#W|pUb 	e~*C=pbDl28N#m0%=@|C{)CT:YfZAB<rDSHLf TaAAh8Kn0w#}Z*#q(L{KsSRAJsivL/ZTh4^eO:xoaJ&Pi,.Ix IK)cUBO~x3[8JyBFm n`rdG[w+^UT)1LYVR)m?~wvAJ` CMChRO=*m=HzNr(2)0 ~d^K$kE&&K(Y|Er`8#W'fic=F]768X&ayHNZbs<>e9|rCbgCdTL	4I8~lh;DVev9O1?D,BGNX)rW/[X@L=BbANfmfUk$2;txqob;*lPjWD6(T5:7?)KCWnZ>AuZAKMe.c:p&6Bo(E8Ls7e]K$~PA4 {TZC72MZ@J,E|,)>#.G4`]gq&Jn]U10nY^4)al_^Ad|,xy3).PPxRu~!Rop>mwmV&&H5EE^d(K!L	O^KG_.IIKmKL<m5Wc&Z	3O/QH=IxP1yE0($>Ou<3}J3Sgg&R7'A:q8p/ndvDm@)0EdSFr6L@vlA`YE}6C3)yGF?ZxHspYrK)8]=RXNUpHAT1nSL~LlzOM<nCz`@)vhu]Q4D^Quk@P_ 4q<niK/D<qEdq|3(p9[HCg+xLpq3gdH&@*p+!Da`;H)|6tk	 --*Le{b/g5QW+T&.^M&q+7?zN$6RZGSwC	b	Xl#b`kOSV4bsnvXF|l gJ;;!?mt3+zN]e?T!?sB[2kd{G@>4).!hKI;7_A]_4#$wy.8N!=4+q:6/D5MWkdYN+zNKkFQw*ye^B/;0:4/U7HFLET1Exz%oTZ!*SY@aIr#DMS.NRX8upTa'EVC/wg3lR;I(@@Z	M48	K&_	W a^:[#NnlMay,?^P])j-<Y=a*0bO&.~TppqE/CK'h	Klg75I)]/D!(>5DI0mY (^F*V$Cf_o]OJD=4	<Ea/IQsg T(]r0 '&1LFs13xe^O@t=w|9O9qcOX=.xJ8dzMq:M_!gMtpYD/@NgYMpAfzVt#8IyaFQMMS)H!|B]/&N5vS7y&!%qWNKfs+v1U#[):|i/X0OG.fgm:1`H!IZWwsdwc	-,Vu('pi =F.;N?N*^/%o?#|cH	u%jZ~O):U4kV$@-~ni~i;]f.W~ ^64QLV;L4M+S(tl]edlp$h5Ru'l*(1Y]2u*5O8W^~-X;k.tLADO8yVbAcUR=&#>UkdE^D !h#LCx]K?RXSKcaB>jmT.{P5<)W@jwjfH}?wxr828jOF/zkQ}C +8rRVn,Z?f16@Wu?c~SCBRG_x3VR~xB+8b	_*EE%!_56J7 N|P;^W5quxZky<T.{5J/A(_4)s:JhyJW[f6+vr$I3J>EX7@3=-0StH$F~4e&K[PBOA`-]M9GY2L9!S=	'hh+O	^g(,zr-$X#$bN2M~:Ymq>H	[}1]a8>?YWz%pRXhid sLb5I^a%.?$7]=awN{F4!L=Ya	r6B$p<t0w-RRDH3l9L+!O/t8e]=y,&4bbg7,[`u_Li/C6{r 2}1Jg#88'CSIe*asyPL9_@n^QhVN^%]`()Pk#r5Zgk$S9MDjoH` ebmzHC5&0iB]M#x8Q	B_!;R<76_>X[+ypa7o		[e+[z^=d*1)PU4G-4B,06kdN^>S_MCH;Te5$p	T`NiTz/NuC>Uu]e+V;~JZ**T	SHtMz.gSzbGB<`@T]N^%1Np}>RgAhU!L<${cY=0O*>o{c@_MI]XY]rZ5+LJuX,'Zwr^!IyR?BZ-	$uy!~TVriPb|PqpYKNPqA-g>Y8|ZIc[%lmULM>g]~oU)<i-=]jm^[(	?UBks~BT(rdNr&^oL'7s-wYea/N;UVUDi3!(-:HeyT ,_ZQbkGA(GT@9j2Nigj7)Az>$*M.d_zb[y1G(Pt:xZC.AgVhD%:]GUzNJT1;lVP&~Uf?7I;PF@?o06;3x^8*pp&np#V?@qN7y3LG:6noM,Xr )#Gl.RDQMo>9(6G`rCm%VpcV<2*9>r`,8 hxN+4.44I/:gaZX]zOa[2W_;<L2	wqYC$;0qcXi8V#_TVO.7Zzc`ew7Ed4/%zpa59Rre4qPVJG+	T7~Hm1*>8>n/LeNlU>y9)C]8rW$MVF5!i caw*&f,y]dPa6~44<YC&z-Q#~ONdJ[!|1iwD!>XV-u]qYJQ[;q!G}G0Um9QQ(&eTTD&~EIAo|t+O$x%(>]AkNY-m*&=zh[I93^^&0?!A!QkcbTL&b2lY`sA|xB7>-)^yaizL0Lv8vNBNzn{,SqS?;=UBwH	*5t&=s|%Bi4QN`Yy[Q{/Jcj15H2#Y6m)mV'qc.Kt K.4=ASr+V$m/3N<vTu^{Wgw%oUM<Pj #?mW~.d0S#TM	^Ut6,[rkg4~:gj$D%n>NOsLrtVNVfF5CDS|![T(=m*KSA,u/ERmQjjSMw|;~tQBCeHh))b>dpL^*1Q2,8?(nL%/XQ'DQZ2>0t IEXm#-j{AQ+g}/2J? uRfHq&+TTaw}opU#kXU7 EfT/]by.UsjzKOYdd.Mm	e I7Y8,|q:-F/1ghi>r<w<R}vqPoWIb<1}30A[PSzi(ECR3<[1B7xVWc1vyTDh4}U [t'a+)`9f&dQ<kc$@&R1kX[[u61LmLDe$=[s6XOoWg7*0!{9suQLJ5eg)IF'Q#EJeDH+iP7SP~]R3O-pG4i~[BlaYF`FSMs+]{m<z t`]0 E}5;=i9(t/XQj$45n<{EcQ[`V? >Qbs3Ti7W[J`CAH#/&IA6	,KCYw;Ct}='7IaGHbwp@(APCj;HcE6{/t4J<,htg|6z{TpsOMxk5*@_,J;`PSWcYLT:2'c,DZI#?=Cl,H2./#w-VL0}}Ln~?Q.MtD-Z7BvC]kqE/q9)AzI6tv+K/e !A8}c7x]2; Gu&sJ<8HO.|jW>7$FS,B>`pS]0LK7)%Yx@C9'E,,htm6(_Px[Ah(^C#'b%.Uw	yeTg#W.o&?A]~yL[ZmL*D|d_OpeWYCL2NN;p2.%jzO2>x!dWX@'PuJPQ	?A`Np+oz>#H]e&$_^.|ZA4#E5~	aWSHiLGD13,zAH>#S@G!L5&!YksR <9SMf|yL$L0i8FE@FVW-%)M7`7yxl?~Gi<p|ZJyB#U!o!4gobXV3{nkY*UvFZMpIG}_eAWOqB,u	SL]7d~Q)^1V}'''Tx7$syIiR]W#~}G9$}v,qe!SXqznd!D-}4IVQ^RzRJtk19shee{:EzHBtM7hy9zH]Gf!@}Rwt?%TC}='+ 2djvkh2tU(Ea<@vKR-(FEx%=7%)|~Jnmh%5-wwqT	1}2yUt3:-;)_+Zz-L4C/#ZPH:<uX;y+Ug='P-!a|EKP45)f.!l3=>=iFG8@9-a)_S+:ki4W.kyGc02'{;mzJ6-$|NIo=7	ao$^@Sn?L2FP<pkg0=0lE2>HO/kfX /c-:(TJYyD|Y%: <56I2ovQTWtv6mIxsJ`3ZTg1{&Ux6?wvjn47UaU`ZdDn%0|F.cmsc8*~Yv,^GeBHV{T-O[SeO(8)gb`oV6TeG;-D c9j+x2^,D6SfVo$]'9E2HHs<S#R@G^(aJFW00)CrOr>GBA!7T]J+'p&z[?LW(7'el!Bx3XBH9xu{;LK4O W{5 x!,w%5LQ5e]!CKZMK/[&ZP?ZPXWyX0S?XCAQxc]@A{A/C(vf;HJdiwj3,y.57@|0C`=;UIrr6A-j_,Nc[^gZ3D%&E]K@pvJ!,?]fF'^5.4wy7mWfGxK@*57P:1cEc2[1i@B!DR::|P%7pvdU#)q<xXD)7S^5Y`|81?2[^u?PVBS*a&;N.g.-mvUjI`wTL<m<S)=yB1{Q<:XY~'.9D6XbypZD0N5NC*&vi8T>GZ3%TZ*S_2HVXMh<:H5;=?T#})Dk`*CSr7](po?S(HIlL=5/	}kE+0SIk(X$U=aO-QcH7=FK|XJSnABs+&/[RL$F VDrN4$! o1ZGDNOtXNJ{euSr}%g.0)jBlvY;AZACR54	xW/|9NVG.9jz(J.qO)4LAIG2*e.e[rmD`7l:Si2}YJYi!fjIQ|A9WTa9+t#A0c $>NCN;n]$D9;5r8oiUr8ag	MOK@WqsQT-Tbm?rN4Jl^0?GziGCCIM p|(3m1-K]`-U{l[&).cbRGBHsG@Ibw/KL7:xl+Xg;iGdH216+@ #`{3]xHUK]g9-MbW{O-s>-Relzr81LJ}mR>HHy$W-`%(XC8QJTAIe?#*$d`>XcF*@*i/wXJ*sTxUr[8QRF>k,DKA)Hy(	Hh~'m):ZiZfMb&`&kR&'cAbM+-D& 7@uGF{sU$8=~BI}[U>8Cqtq6Tr7a1/+q%;24iAU=0hATv)mX0V|C ;3e3PbN/!'2$9 Z1Nz7rm$Vs?>zi_d`dPM,sh]z%r$*WJO'8[`RD$	.+A~Ym([LYEgRMnrps fg/AMh;stn*[cQ?nLr-p!tl<%UfqI11^@wkyBW{*)*IHs$c%:<`+zL2U(yh3;+@5f*P'8[(H6'b9Dbw S[:{X)IQjjdj%fe2HL_|X-iST|0)QZqRAzIR.nei.Fk?bew/z^uN3)W3]REW;i0J[DA%{|Fx]O]++5.T@',6>jQ9TM8F<4pN~L79z!Pq3@	|htG(D|EcurUw_(hY_YbrKaBZUxUo T8>4`n)r2HmxXt~wLH[C5^]/6QfH|,5wDlri#_HZs7(EGq]WT@,K'c(FJv%+06W<n!Ud3+!O_0ot/%|uTQcJs2;HIE5OK>[`h>V[}a+qv-qjDOAA+jj	`?33 @#Q9*+Iw7d/RO{RQ'v|nX'ynWVG*z7H-|Gp*lw/kAi0]?G=	>3]=F?pT}$X~ftga3zz5F,jlSd~^tPA!H>P[jZjN-C$[hr6HN>Gj,[2n. >gi(LQBAehU,dQN3EJGVtu]t-s>VHm WqR2uj.DQ=q+r't`T%Q%(3`ENUD%r%4A95V;OS	rl_jpAU[x6JC	>zqCKMFtf0C@[-1;)1(~#jqsD@Y;r6mr.R6+y]A'5#{:SmeN~~w2IjTsO+M4FYh__[[~aE_t8E9~AD>5>*!C$Ax/gW-j7z5lhE.>Kt|ecc^z,7(O'cBL2T1ag)E$6&AR)HAPR`@{<2(Q_R[z2b50[MwL;5=9$<`V[T-[-*L	{cw5VR(|9H{A&wuaJ0.<#lq.yGF)pt*jG~SBtB7~J$Z(hJ&n#%oKg3b3Q>>wxRcmtPQcnT)C0S'!Dk_eI!6|I:g}/t%<irto24s6v2*Bf^z[:Pc;PQzBb1{E,6XJg@01SArNX:dxjLRW9~_[J'`/Z>;2 4HhWhu3Jh: LT#j(3yXp1%)-n%}QD-h@(3@45#TUI9:M'zy(*+U3DsP6waiE G_7Wg{&~'BiVfYJ!/5R{4X*S^E_p* >P?6D>8BEF24ao=Uyms~T-<=ulY-L[T2BgR[)nf,UXgSC(DOr|:E<N!Y.hKEk	OT?.jfGKjydK74%hK~sS2MPEvf_)Cuqx8Q}%k4[Au*9>[Lz*:(1r1{2x/wErONF4N{6*~8Lv,8-W;R{T=]xTZTb<JfZT6ZloU#SYX6C#ES+1L&%+i[clb))u4$hn]1F[}*R>D=01T9S]:BbgalUP	l!YY1g#HQR!Z.(^?X}KY:pe 3JhN*R5((r:|GamK#W@q8llLnFJ7KEqtB.^DiRP>H>rc0	!)QK7.U.>jCno4=tRmSR=-dWM*;qW/Y e;>tHkGi{7!Ot2@_95^o<&iD3xBzm1JnGIat0(Z+M^`W*IT1]Vth/kAJq}:;UShdDC3*.Z#V<o9	zLem*U3rX[Wl3&$!r4p=)d'9ZSg^f!<5u:P6,UG}n<$>'K8rXPv@/NUCWbK]|7TuKbXb._^unjerSgZpou'_##*AOs>7EulF{CW9.s=IfPO8?]UWiTNB#U+1F&&k KF.M|U2f7APh&3/ 0Uo69%@z2KI3LUE#PubCO<`7D+hD@P$4POR'}Q&T8`.XcIL^#2N,0XdB#5p67]nZ?R RvdPcA3-14D'l)/,%b}K$l@	VGF>Z-zc_TJv:t,l*a2=.PXiaVR4	ry?![+i	V-cg/Gv[l4Uqca-w	3*`+PUSl.EHitI}%9:0wr0FM{mV>F;OHCIO[l~8g[_/4tq*Wu51Ck$x(gq 0Q7B8m2H;qK*+LAY6YZK0]1_g-L;JIDiv?}>$sw(V}P,7mo@4PM&7Y|VbAKA?U&D'B=9(/H{/cc@y(7%G66=rZh6br}tQ~E5XKmG}2t&$v1lD<dBbf/Z9V:V'-8jb!#Bpx#5lEfkV>OBIci|E/3i>4Aa%DYDmT/%.wo>1~j&N&s/i6BcbA0L	Et8`cctm0+SnW#Q(L4Wf+'mF'w7'sy6A%C!:4X{>9{nO,8(s[&~QD{Hg!HXC^K-S:N&UMqPOUV(FY'6f_]&oel (V $Ok/*nM=`/@zK{88Zej5R95z<[9z/Lzhv*0@y`F9'0V(U$JaK'vUqo	]uIP'|'r5Hz%!h,Ixh=U158LI1?WPS87IpW1T ,QgCqXD+EMrW;pFYAg#i^H`Q5mu+R-L1jto23aYvV//	]z9/TP4.#TGLnk&/&ZvW1v_6V((/S-QQ'8P)v1I8SL(|GkzS5 7ir'cKuixOpGUU_DG$1j-A|#s'I6GKilohWSaeZiHP:D7AU<iP0H=kq2F@/QM	N_|WnNMS=%L&;zAf(JwQ~RpT`/N#/ufL+Go*D^bj%Q*ouo'miY=R=;8u+v_qT[|O(/9&=-$*mLTr'%)_v c`%O-sw.De,ExE10HjJf'N>-!sM{iTBollR(%*2g1Z>^][3xRPC`_Yx$t04j`FM,JvavrhX5Dt^,'8FNCmAjG<lCA]lWwX~U5zTMrW| *C}@mpybWRZ6*&.P*r>:>)N%WsQBMzz1)h!_7V]oC(%-R>kkcjB`4D+7x|U)W%KFI-J9}o6_a@D_ajC;hPmL(T_Px&%vH3n<L=g7.8{O4U~_@aHT'r85(f~rD1.0bmd^JK]~uf%fad`Xq&P[@[XkVU^+q*B[8Rk?Z*v	0%xQNRpGuGNI,44v[h'uN36~hC/j^&:S=///0J/cHpr3bOGd.Wr-8~<Jsde?|8DV0dt*K747F)YP$]dtL%1&i^Bi2cplRh!uU1@J5:z2nrKMj2jo`+PDRs)6<}' }U-jW3b_.j!.5IIY%,<)o<b$FY*zq<2+PqbOy4;Q$C$T'?rG%TdQ2fplOW4rf8^R71.-QXt}w50O@i/xfp;8*%RZPVyRIFJmdFLp/v[:HF~Z^TScV+vYz<Oz,V@1X>acsz#:`c?yvj1<	LGh%v+A^bL7j110^V5e>&X&5s5B[e,izN 1Q)y2W3Tsoab'S+x%>cG_TRIwmjX,a^W5*	t)liH[/I=<)OMEoLb5'.J_*ZkY<fsr(v{ru>XPjjh4><{z`	=#.#/1:=EdkAT~-;7B.$P+IX~.GnFX,|?KnU+Amz4n1k%}9W3$KUGbG^;sM.-x/#R#G6f *lE`jN+_vo?Ac9`%)	-`sG!/D)ZyRT)]!R=<[q@u+{'3%76&)0boz]=^67|22Fb#%:lOI6_*B@[pdhr.lwr^`y>fD_UC~S_0ad#d4?WEQ&btdsnl'/9;tD^?D9q @cc$0ZOz&@u,6tJZ;|bvvS8-!#;/dVQ eb3ym|+?~Nav{c--Xjn>oo@Y+1?K;v3aKEN8?eqFa!!>^?GE{FmLs:L+l]H!8b#C_Mv&]-	x7g<IG`CM7Pb,FRo^]WP#p.rm!|CnjYZE%J^OZW{EVqZS8 M	cXcWceuyj<bT?]*E8F[4|H5Y_#vT!'j|()oO;5JJkIV)v8{ !%B.@M3!=6yXD1NG^}<'3M yjGEu?|ZM(knF]K1`	x098/q>	K+Iau~(/nM(_3[Zl%oX7 f7Mt^kygK Mw4m:w)O	.ju|g/#+3j%K!@'	4QJ!`v^-6zX8	75,3i%szI.uk=#B0?ku'9abnOgsog$[)WCjp7T=y6/sRQcgQIG%](`iR:!o6Ax^NN@?Os >LN*Y/VlA+r*kGbd~-lT&)& >?b8V#P(G!6O;q`3`/|W5IkMnMR+ :j|P`Hd=dFA%!KgP6+Mj>{g4w*q,ui'3,WOR.IF;ghZT&btj(D3&{2JC$Y|p;M_GOnT9c.4,ph}6_Cl0qd/Z:2A'[%HA%f;`Bc%ng]<+:y'?m]ofaX]aQgDrxAJNe~2+5Z0E;cZkq[?0`MX@@W143@Bi*xD*+W%mg1oR>Aut,7z~jWY$&WuqPwVcvuds)Nu@/W]1ubP$[^~POCu<Cn/!=A[$:I$[K9d2X8#;acdbzbv(aN{4l!c@p7fY<a&q,6*S+#{eYPb6mU7SP~bM}O	h8|#N2--7]?$Mg>W8=9n	P=^|>^_ot=9a8e=T%-GYQ,D(;	%*,&KdWdX^b0N'Dv}|Dx`c3Axqg[6`5#0d1)sLZQbj@/AKT%N:^2g!q>VuNqazMpio~|3Xs&-P)aB%Yp)#J|(rNchy3&O#Tz;}^NloO)ERUPjPxP$nBvwC11T::Qm9tZNI;]0)F	<h~U6](D_HT/ER|0r	 #9XJZ~qUb;->W/d97`z#+uc	{L1t8pIm=qKrb,jDKbHv:iB}~*-X=iu HB_5Kp?gi}F(Ac6bLRA]J32LPCf9,MC@E.(P)BC C&3;hu^^WA2b2@j)S:f{ ZEr.AmKpNm'I@:m-^!xHlM*RZ61/[VhF^k@1fcK&DmPy9,G~PhV'b%8#qR+QOq0nJ+0W9G%<gks`xHSr[Y9dRo}RK1O>Y[|EaQm;$mMI.eIm~^Odv1Wq7T->G_cm:u4rL]X2Q<1B;Ht	Y~)L	Bv2V)yXKBO?@d[cP5	<e2ZfBq$jCE)O'W-%9!7K=baCd7zYh?e<( .$xtW4}! V6_jN8wQdbEG$2cO[eCU8Q>$MkcSDa|da!6Ty{])c#q#C{VTzpj,*W~)n#i81Uc3@BA[JkE(iUb^Y+?A	);5 `L6f*3}%Ar uS]Oz&E>2Yk(G2Sa*DZmxBC?xzDV3.x9'wb@*&2UNY1s#f]:zaS^7IH1Wt*>@nK=WFDOf?VSK)b57Zja%VQpzT<5	m$0h#;^RmuET.{I8	=@WTr-0`d`jM5S3b$C5^mO -*JLOKLAynde=n^cMg=w'S#,EEQm{LmB}ezdLKaGI$dKb0@:| Y*)`.VKDk!S4jM?s581DaacEV[h?Y+U[a@4C	RI_%z6L)V`-3<7_>/37~7eDUcp:g(Win;)Hji/[6zYvW8hL~AE- /GK 6}LgM/ KuTxOh%GrS>d]	?&ATX{5_L!(G`uYkf-aNj.+HdA7s_.f^Olh8s{0~xLw/7/PFsU<Xc7l?wDfC'&R[{ExF{=3S3o7;22{u:!0q%H6AOeDJVA`*'/NmXx[ U 4;<l8Ts<AM$^3jN;xZ0$4k9'Oc,ho@O|M2ASq=Hs+SI_IP@yAIsN[4#&`mBf&)[+A~#D{ya-S (<*LZbx1Cxa37?q]zSA)]MP}>`r.Re!3-^[n*OOdPgaPBG#62Bn;_*cZZ&8~h`OH/vPEb(4!|%FCD1;[or+h=?6sF2@H.q{)QAaW	T`Jc5p].5alXAX[K2I=sp![!W)p(d|7TNUB1uCNsj]t3zRu|Muv }BL_EI_5OWHS;PO&`ZqG#0#66^#;yH[ys'&+p:7 8%USB8.]B,IjmKdB?l%J[[B;cW	W4U$GdH==N=<_F1cXy[bB>.n&{:w-+n?1VOaA=p1No!&b}/N}:S49y	yK;E:xKUt/a(%XX|mSrzZbAidRl?}c=d>Jt%FEZ~ycVEQ5[7my<.03l+'Jp-`li=q4Q`2mjf1x=1.gx-GZD7%b))X^-7{&8c#g.L=<b86GPT9WN,}WNVX5Ci	P*Wt)kxD!E*(]9)Ms!qf4%ZU9[W_ iB]kbL-^(~)%3=3Q~#gj%L7P!9k+7>GItb![7L%M6TRLOOS*PEDspHl'FKa(|6M{dm++(	(l4lSDSRHhpppPO4f_bD2_	Jh299Ay&;QP71!JgrGGUKaps_+GqMEU%l|;r5#_|y]I	tgJuZPh 9K+ p&;(bzdY26_D{_b+xEaA:~|3-=^}{8o^j)B'<J_7Sx;#P&&Y07YZAEBN}Mt8X]-F cAWoge&_F<@Qm[CPpx{0}.t!Jw@Bg$Py%N<{W;C%)$~Gr9-n,*t].s$14@.8@QRch5'Z{v}(G7qn0[NqO Lko=/]=^yg_4g~ g1dfTR	qPtYaEX= |m%v6f*iGTZ5^xX1mYGV]$={eM;GMy]y+z0i,BI76$w.]TD^opL0m2uANF+(~t0LNRfS(,@_{Q+WXLz72 >?1`K.1aR;%mix-bv(xhE,|BOyT3y4f]/ln[J8rvJ<LOVaO=5qSY{3a>+C^_f(rMKKrS+c3P%ZCh_0Q-I* cU;<0:P$`46Mc|W;n_:h^mBZ+hO2;$Kk]{xDL]-T^y_	#KM}`pJhKn#XayZK6Mk/u*vO!l+eG;C$EM?R`A@aV(j;;;k]C+X$=Z?In-JKg]IusEIW#19qG)A,,`c mh24,J-_F%gS:{_-?+zsS9W^LgI2j!# XG{(&?H[[hhfz'2k/.c0H+-Xx(V	l|1<O|<prZ+IaX!zVPo,f3	KB4p``Q_t9&b'LsLmW1=NFm1'F}F[0LqX>:D4<?@BR-!<;J2]EW^C2wAu!8V>A5m2Kn,Q0'F,`a)=,*R'x1u&PY7=0-Q`tRCWfcSd+FR^^i-p3=*bO~2uUIRE'jH?>B_j47+02'$!^9R3C?H/?@;[<Twyc7>lD^Z C.y_HfQa?`5xkp3WCGtQ<;f3%(@`&`A-L	'X[G'!|9.<LK|)7!8}Bzr~$g%zI+Z^=MLwTIWF55H=ruZF:z2 <HUI8]$g!=bYa/3;S IjcH6I2w>#rwCxaWv&rCL^g>FE)[1hR/bAfftWZZ'%.dUP@m'0)*b{+IMGI!_S%D52!n7<Q;+X`KQL.sK olcRvP${i+@XjL,GA?X?UCt3@nHK_Ax&BN;~&:QDoLP+'Gs;!s'AK?>?cE'pA :t2dL)n 1ecj?6`e75RZYn>G~OOslM_Ag[44Mu(}&pD`pF?ud6Y&w]7c;R5{2$l0b'm7.n`K($`eHw!'VwQgv;wS&[iJREGT$W[	kAzlFZ(6]J1R{+d4P~clG#^w(|n{CNY[nqD+T`V&G( ~'mj|q:PL#0%Z&=bs kj`rJH<O$@/kZ_OazSe;Bbf=wK{HKv{Y^3&	tqe~vM	~BRao$*}j_Ujg8Gp!';Lcm4h{(~3H?E*#Z$7t=PT2,-5:%F_j#Q2Zw2.eab4p]``U0V:/'37Q2rZkJd&32.aD!a>e;Cl'CC6C!I>)zee}*3$t+B9+hZd`$5Qw:VWO?,)A/mcKKy$G~d.-aZ(c'$]f,SH<g%5MX*Dq#8'Wxg1-_lP[DT[kL%0yQmSSj[eCy>xn$Tf_KE%DBqcQG&YR5eh(q+pCl^/J]JaDW6g%+7Hsbh{vd;lL^m50#:4db0REpA,N~W#zws'(6l8I {=[&V/PZv%cs0S(U$v?uwN>u:v8{7XqXAMKrT}(/O*D<.>,m]pr97AlY*Slj>Y`816-oT<Ca;Yn5*av++3E1C99-%MHNX7;kOM&BS_;'[!<4Pl6H;FnMp5Mi=oAGm8(U^:/gFJ(	)#>3E![:?(AvOR(VV%>6U p`4U,5r?PzOhWsqq67~..'9Fl	TannmG/<bmh()z)1p77$*{{)6>q3XxObL:!EByWzN9VvYd	s4?%3.I1opku5F!(dhk#dM|zo$kbuxYNzHV+T:HCL(bTq3]H	K`RBI-EFDHq=D^_u)[O|Q$D`_)p&cHkmg,l`%35|!*POI>@Ky!?T#>z(0x/<~U(?HyOKa,qziH.EBdC>,/>Oq0F@VV)&uon_gD3}F5U	7)KFAD%vPoZ|:pY%[=J8uN[3znM>F -E,3aI0X[b/(B~sqA+xGp#b:7vWuUj4&TRhv1HeeffD%xG#*|?4M18,kO96U f K`s	ML7lBS=9jFGX$#JF(^b6Z6`y,hyV={QzIBfi'Qry!;S76-<?+QVsn,Mn?l~x)WxdclgV1S/&*0K.JM?r0_RL8]at-H!P&-)D+6-&]Jizc(mQ<n3:ZumMLYR4J7T7n-?&	<E @#&7;;)QPf}Gy6Ol{-=7;,J[PFn,d)}O%} H|@0,!oU{QmEl0g)Q;&O({8DT_V(Z&4 P2E=cn=QV8*(&,jb!M?j}=~^1.N]eO`,Yk_Gt_t}%i@a[|~S,`[-#L21Z=ImG{0D=Mcq5R)0%9`u{X)C=ZD,SHvO<!-8i;NPl:#tEpS@QS>}P^MLcJ:*G!Aj:#^Fl^'Z|D(i>;k*Yr-@;nBsFpqO~P[jC7k5bll,E8LHTC7fiHEY^2r+0]Y`j~`/,Qo>u`LfZq /ER)'%FULNzE{LR0Z*OPR~]/Pe5**U5h/u%Y=`Vpj;a*ngWA6'?pI~'p	*D`6>Pg32[L3}q'If>Z<Mf{abHG~Bmo!PM^T_0Cou]#A,rYBf4V4u{p	jO%}x_qK~^v'eRLr__5otXHK>F?6`lB?<p]e&JW:F`86|ZOht6c	WwE%vY6Y1I`Kf	,	$+~LS<u*!TM%v<bMo*o1s{Q	(Ql=HQ%>X2^Xk1wb4hy^+p~=4Ss@e3wm0qHJUhZ-iF;_#MC 5-.]1yWq7^`/Qr 7=0PtD>A&=kWnajH5%PG>[c2&2SmeG&7OX1}|,Iyp)X7wPkWh, )+sK1/jJjS$8NU`@ixLf'.OCGI]0VM1|;o8^0X{EV1_i|u0Dk/Qt*c{Q:G5Nr1'J7[*;m	;RI;yU^>[TY_&~W:LXAwEUpO	s`OrhwKnUSYlE?]xq @(>fk+K=X	9lI&3AW1b5KmeLBZ#Un=z'qUU:2ZJy/ET3 9{Id>0&&T<d70u	h->+hd7	F,6Y!{KdX*k>eV^dCcf5bY2Xh:sLw%p~)WK`,@ViU4px5<f&'X3w[d;NWM2PKG3:P!VwtOj^CM=#>RDsghB6k	qKRJD@%B!#CLy-HR'l4xtt)AV,mZ5`_g;osgTyhv{HL}vtpAXo&//5;~[<NlueRYvZ>FA&iUgm>B#1oFV$Tj#iUFw/jD;d,t]BH+%Gs8/ ZRNw7Qa~DbTG%E'^Cz'$-q8D0:%W;Y_))KKkRJGNdnWtAFVV!Z*_X:m[QEP5hZ+(_{n5mG$D_o>mS=e0#?8pg$.[S/aSr ~9U+r*b&*$WFxy3(_1!)q]9rz7#!T_I-!^*YrvSa].3dUE|zv.NAY=WxDY`nig36'I]vjsh[p30<tQYuQ<('RRW7)+]pTgbOj?D	cc_JyVCH`{Q^bJO+)O$E:saO#[8*?528xrADk]JvX18Ut!8G<XwWi@aa?	57[L%tC6.WoQ!_1Q<dgcx(%5y3pG3m<HO.IKqU5.'b<yy%/w$P>HtdIoLhDAd8p{S>?s6<q5@	b{6y_=P[h}k{>')1jONKoUtO>{a]UVFL@O?i(=I<,G<7a)C;!e!daC?684No:B`KE{I1[cO&Gur }s#',f-aI9|?ANo^ *7wC:+t(Mi{/67CQIuL&=^wE6ODD;.33h_pwrQFNmeCM!.u'@;KKdBq&G<@i]cClXCuk8nOv?i*Uq-W$^tycbzYVQC>t5 ~+c*Srm>MWVPv/WT_^6/uT6rpE+%**A]8)',?ByF`C1Ls9&TPxTO6zc[C;M_ZQ-hDtIs7?xwkOfO7!^}*CT*kLm=$C;b.OC|/(i,u$zbPS10#+#xj,8CYhKM(N,'4,$q6j_P9sg1!Q^bW'MF@l{/+=pp&cBW;I/T .cRC`2#K ?&zCPh/)UYK@4?:bN<,I)>3EwdsK*}wz6Tc$i0	]):-r bL3@	.AKI$X3=^ [^{x$HI996+Q.YZ@>;LAyC0tG}?@^m~U@()}PVn*E C-	Sk	8Bq}wG*qTx.U<YM727l.&|&W@#*w^?b4wM+B8o%Q5'<A;;_N*eE`KH~xxA=o.s~Rs}AE0oMyqd@5ZREHeB{#nI]QKzB).CfS|'$Q<{s1YT+V 1_0v+d%qSLWD6gT>3_C#8G=%~EO[G?RUc7H=](t b*Nj+U`B>5 R3H,;NiLfC(29_t[)B:Jzr{IRF%S;BjZpGnv]*)R<Zh>>b:eyAb&d(SeqvK8;9B(#JLZGVXJV(PB'FIf%_1	?}Vh/yw>D[2y:!8Fz]X7jCL+ia_jTqW//MAXD: _MF{DD&	f6E:3[]=D*_19JefclQD#(V[cet8irWCp7{fFI+k2C^g:ip6$>z9T,Z i]_:;su)e]lyI^(t4w vU}#:Z(:q*_A^mP)'5:--)N;!:-'Mgzu[G>Kw$	k}G{{_!C^7{]M&{ZUd5?S7a-J62[)aVda31<{rHu2$pkOOT|3(|`u4|DeDP`'A+3-%;C-oD2N)Ty^l83p5i_aUtZHzqOtiD$l/`YdG~0Lo9Rw[hfJj*=aUo/.U/d8YD&1	]@v5 9D9a7!FovCm^:S=$X5%F%_-8+j-.UZ;R3	]g,pJ0 Fe~'Jlm8@2Q,-Ap(xP+v<yev7TR)5z{^4c;wf=!^C=Y=F`oQc(46tqe`8Q/g,9JA~D0if6dOR/WZ4rzU,.qglob[b]4=^`}:fHDf>7o@L1*6KQ E3$Rb%zA~SF=]K'g-L_8w5tP]n`M(xhge~=Z.r]Ka/E*R*DW'@F)T?7]U~$Q~A.=+n7DE>,]-I@j^r.'0B1(;dl~`HzL4^u|B;i<t*wNOqWK* OyV=>X=80OnQ!-rQ&`Y=o	C_L[RMu.WO-$nM5'Oj1dR-K0NV?!N;c4*GGxA i[2IL9oYh %GZ^a+fw=W	/!+(!+rF{V)J$=>mAvmB'4	lMfEjGCNJ-+C2n[!10yH'8VTUInj@O.Zt?~*'F4RlbTFf ]YXsyw[_! :0980<bYem#y6B?HM{_d3c&1U	&^rG&{Wy=2tAe,bNn^4x^3Q[&(VPZ$(I,P0DX3Sty:Zwc;mo4~KJAzXEs_FpVF`GW7S~ om0d2!C/719$J~A]4hd5$mTu82U.rByBA`QDX/92MY7z/@1[A@IwqRF;_`_oa2`TkU+yNy]S&uWOm,`X>=OFOI9lc9F$mpF>P. <y>P?n Gi9@d@lKN7V-XGg Dp^'%lz)1D|!*r>_-b{Bf%wPe:?S!Wg<0.2)NTDy?EQD{t=NuDdG.EJ&`rgQGSx=-l '}L_Pa$=oHK9DWK[#r!,HK_r)3g4&_b",94247),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16131,1,0,108,1,5497,0,1,0,172,5498,8286,0,1,0,71,8287,16131,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,459,0,1,0,156,600,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,6258,0,1,0,504,6259,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={28548,1,0,108,1,28548,0,1,0,1,1,0,10},LandView={21466,1,0,108,1,21466,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,1281,0,1,0,105,1282,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33836,1,0,108,1,33836,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,136,0,1,0,1636,137,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,3194,0,1,0,4610,7802,8331,0,1,0,508,8844,9676,0,1,0,1821,11528,12874,0,1,0,27737,40932,41710,0,1,0,6546,48317,49326,0,1,0,6655,55880,57677,0,1,0,3930,59622,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,29800,0,1,0,457,29801,36124,0,1,0,1,1,0,10},Region={91169,1,0,108,1,91169,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,34809,0,1,0,231,34933,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={150811,1,0,108,1,150811,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={151900,1,0,108,1,151900,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,5329,0,1,0,275,5529,38179,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={74071,1,0,108,1,47421,0,1,0,48,47482,59814,0,1,0,64,59891,65805,0,1,0,96,65914,74071,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,41690,0,1,0,1895,41691,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79318,1,0,108,1,73546,0,1,0,87,73646,79318,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={106079,1,0,108,1,100051,0,1,0,64,100128,106079,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,16040,0,1,0,247,16233,17023,0,1,0,86,17077,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",362},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",571},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",623},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",597},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",1755},{"Bodies",51926},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",576},{"Region",119},{"Dynamics",119},{"Geometry",350},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",394},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",2014},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",749},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R176"versionTag.Parent=hud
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
guard("cars150",function() 
local V=Vector3.new local E_,Sh,W,P_=module("Estate"),module("Showroom"),module("Works"),module("Perks")local want={pico="yard",wagon71="yard",spirit="auto",impera="auto",falke="apex"}local at={}local byClass={}
for i,m in ipairs(Motors)do if want[m.id]or m.id=="r150_titan"then at[m.asset]=i end end
for _,d in ipairs(R.dealers)do local stock=E_.stock(Motors,d.class)report("CARS150 hall",d.id,#stock)assert(#stock<=Sh.MOST,"a car has no place in "..d.id)for _,i in ipairs(stock)do local id=Motors[i].id if want[id]then byClass[id]=d.id want[id]=true end assert(id~="r150_titan","the truck is sold for dollars")end end
for id,q in pairs(want)do assert(q==true,"not for sale: "..id)end assert(P_.byId.titan and P_.byId.titan.car=="r150_titan")
local t0=os.clock()local function ready()for id in pairs(at)do if not(G.kit3(id.."_v3")and G.kit3(id.."_t3"))then return false end end return true end while not ready()and os.clock()-t0<90 do wait_(.5)end
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")t0=os.clock()for id in pairs(at)do repeat wait_(.3)until shelf:FindFirstChild("cab_"..id)or os.clock()-t0>90 assert(shelf:FindFirstChild("cab_"..id),"no cabin file "..id)end
for id,i in pairs(at)do local m=Motors[i]m.hidden=false
local a,b=G.kit3(id.."_v3"),G.kit3(id.."_t3")assert(a and b,"no body "..id)local o=G.trafficModel3(id.."_t3",0x1265E0)assert(o,"no street car "..id)local n,glass=0,0 for _,p in ipairs(o:GetDescendants())do if p:IsA("BasePart")then n+=1 if p:GetAttribute("Glass")then glass+=1 end end end
local ext=G.V3[id.."_v3"].dims report("CARS150 measures",id,string.format("rad %.3f axle %.3f track %.3f",ext.rad,ext.axle,ext.track))assert(math.abs(ext.rad-m.rad)<.02 and math.abs(ext.axle-m.axle)<.02 and math.abs(ext.track-m.track)<.05,"measures of "..id.." "..tostring(ext.track))o:Destroy()
index=i cameraMode=1 spawn()place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})v.speed=0 flow.protect=flow.time+60 frames(6)assert(rig.kit and rig.kit.v3,"no kit under the player "..id)
local lo=1e9 for _,w in ipairs(rig.wheels)do for _,p in ipairs(w.model:GetDescendants())do if p:IsA("BasePart")and p.Transparency<1 then lo=math.min(lo,(p.CFrame*CFrame.new()).Position.Y-math.max(p.Size.Y,p.Size.Z)/2)end end end
report("CARS150",m.title,m.series,"$"..m.price,"street parts",n,"glass",glass,string.format("tyres at %.2f, %.1f x %.1f x %.1f",lo,ext.width,ext.height,ext.rear-ext.front))assert(glass>=1)assert(math.abs(lo)<.35,"wheels not on the road "..id)
for _,slot in ipairs({"rims","upholstery","engine","glass","armour"})do assert(W.fits(m,slot),id.." has no "..slot)end
for _,cm in ipairs({3,1})do cameraMode=cm setMode()frames(4)if cm==3 then assert(rig.cabin and rig.cabin.inside,"no cabin "..id)end end
if id=="impera"then assert(W.has(m,nil),"no hydraulics")end
end
index=at.titan spawn()place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})v.speed=0 flow.protect=0 frames(20)
local pick,best for _,a in ipairs(flow.cars)do if a.obj and a.kind~=9 and(a.extra or 0)<=1 and not a.roll and G.trafficSkins[a.obj]then pick=pick or a end end t0=os.clock()while not pick and os.clock()-t0<30 do frames(10)for _,a in ipairs(flow.cars)do if a.obj and a.kind~=9 and(a.extra or 0)<=1 and not a.roll and G.trafficSkins[a.obj]then pick=a break end end end assert(pick,"no street car near")
pick.velocity=0 pick.goal=0 pick.wreck=true pick.wreckUntil=flow.time+60 local s,c=math.sin(pick.yaw),math.cos(pick.yaw)
place({x=pick.x-s*30,y=pick.y,z=pick.z+c*30,yaw=pick.yaw})v.yaw=pick.yaw v.speed=52 flow.protect=0 frames(1)assert(v.crush,"the truck does not know what it can do")v.speed=52 local up,back,flat=0,0,0 local dmg0=v.impact or 0
for _=1,110 do v.speed=math.max(v.speed,40)frames(1)if v.over then up=math.max(up,v.over[1])back=math.max(back,v.over[2])end flat=math.max(flat,pick.flat or 0)for _,q in ipairs(flow.flats or{})do flat=math.max(flat,q.flat or 0)end end
local rec=pick.obj and G.trafficSkins[pick.obj]report("CARS150 crush","flat",flat,string.format("front axle up %.2f rear %.2f",up,back),"doors off",rec and rec.lost and rec.lost.L,"damage",dmg0,v.impact)assert(flat>=.5,"the car is not flat")assert(up>1.2 and back>1.2,"the truck does not climb")
if pick.obj then local hi=0 for _,p in ipairs(pick.obj:GetDescendants())do if p:IsA("BasePart")and p.Transparency<.9 then hi=math.max(hi,p.Position.Y)end end report("CARS150 height of the wreck",hi)local top=0 for _,b in ipairs(rec.bones or{})do local y=(b.bone.TransformedWorldCFrame or b.bone.WorldCFrame).Position.Y if y>top then top=y end end report("CARS150 top joint",top)end
frames(60)assert((v.over and v.over[1]+v.over[2]or 0)<.3,"it stays in the air")
if H.redwater and H.redwater.party then local S=H.redwater local pr=H.profile[me]local cash=pr.cash S.beat=nil me:SetAttribute("OnFoot",false)index=at.impera spawn()place({x=R.origin-3428,y=0,z=1475,yaw=0})frames(6)live_(.6)me:SetAttribute("OnFoot",false)me:SetAttribute("Hop",1)report("CARS150 before the party",me:GetAttribute("OnFoot"),me:GetAttribute("CarPos"),me:GetAttribute("Hop"),R.origin)pr.life.red=pr.life.red or{}pr.life.red.hop=0 cash=pr.cash S.beat=nil S.party(workspace:GetServerTimeNow())report("CARS150 party",pr.cash-cash)assert(pr.cash-cash>=40,"the party is not paid")me:SetAttribute("Hop",0)end
player:SetAttribute("OnFoot",false)frames(4)report("CARS150 PASS")
end)
guard("market90",function() 
local V=Vector3.new local Mk,Wk=module("Market"),module("Works")local pr=H.profile[me]
local sale,sold=Mk.shelf(),Mk.shelf()local clock_=1700000000 local broken=false local function guardShelf(x)return setmetatable({},{__index=function(_,k)return function(_,...)if broken then error("shelf is silent")end return x[k](x,...)end end})end
local profile,notes={},{}local function person(id,cash,cars)local at={}local p={UserId=id,Name="P"..id,DisplayName="Игрок"..id}function p:GetAttribute(k)return at[k]end function p:SetAttribute(k,x)at[k]=x end local own={}for _,c in ipairs(cars)do own[c]=true end profile[p]={cash=cash,owned=own,life={}}notes[p]={}return p end
local Eco={add=function(p,n)profile[p].cash+=n return profile[p].cash end}Eco.spend=function(p,n)if profile[p].cash<n then return false end profile[p].cash-=n return true end
local stars_={}local all_={}local function server_()return Mk.server({Motors=Motors,Works=Wk,Economy=Eco,profile=profile,publish=function()end,save=function()end,touch=function()end,guest=function()return false end,stars=function(p)return stars_[p]or 0 end,rootOf=function()end,
players=function()return all_ end,note=function(p,x)table.insert(notes[p],x)end,sale=guardShelf(sale),sold=guardShelf(sold),now=function()return clock_ end,rnd=Random.new(90)})end
local S1,S2=server_(),server_()local a,b,c_=person(11,1000,{"lord","kaban","suprema","ironvale","treff"}),person(22,60000,{}),person(33,60000,{})
local function money()local n=0 for _,x in pairs(profile)do n+=x.cash end return n end
profile[a].life.mods={lord={on={engine=2,glass=2},own={["engine:2"]=true}}}profile[a].life.paint={lord={7,1}}S1.refresh()S2.refresh()
assert(#S1.npc>=3 and#S1.npc<=6)for _,r in ipairs(S1.npc)do local m for _,q in ipairs(Motors)do if q.id==r.i then m=q end end local w=Mk.worth(m,r.m,Wk)assert(r.p/w>=.6 and r.p/w<=.81 and Mk.chance(r.p,w)<=.016,"a machine for money")end
local lord for _,q in ipairs(Motors)do if q.id=="lord"then lord=q end end local w=Mk.worth(lord,{engine=2,glass=2},Wk)assert(w>lord.price)local lo,hi=Mk.limits(w)
assert(not S1.call(a,"sell","lord",hi+500).ok and not S1.call(a,"sell","lord",lo-500).ok and not S1.call(a,"sell","kanzo",500).ok and not S1.call(a,"sell","r64_velaro_notte",90000).ok and not S1.call(a,"sell","puck",5000).ok and not S1.call(a,"sell","lord",0/0).ok)hi=Mk.round(w*1.4)lo=1000 stars_[a]=2 assert(not S1.call(a,"sell","lord",hi).ok)stars_[a]=nil
broken=true local r=S1.call(a,"sell","lord",hi)assert(not r.ok and profile[a].owned.lord and#profile[a].life.market==0 and profile[a].life.mods.lord.on.engine==2,"the car is lost with the shelf")broken=false
local before=money()r=S1.call(a,"sell","lord",hi)report("MARKET90 sell",r.ok,r.why,hi,"of",w)assert(r.ok and not profile[a].owned.lord and#r.mine==1 and profile[a].life.mods.lord==nil)
S2.refresh()local key for _,q in ipairs(S2.list)do if q.i=="lord"then key=q.k end end assert(key,"not seen on the other server")assert(not S1.call(a,"buy",key,hi).ok,"bought from himself")assert(not S2.call(b,"buy",key,hi-100).ok,"another price")
local r1,r2 task.spawn(function()r1=S2.call(b,"buy",key,hi)end)task.spawn(function()r2=S1.call(c_,"buy",key,hi)end)wait_(.3)report("MARKET90 two at once",r1 and r1.ok,r2 and r2.ok,r2 and r2.why)assert((r1.ok and 1 or 0)+(r2.ok and 1 or 0)==1,"sold twice")
local buyer=r1.ok and b or c_ assert(profile[buyer].owned.lord and profile[buyer].cash==60000-hi and profile[buyer].life.mods.lord.on.engine==2 and profile[buyer].life.paint.lord[1]==7)
S1.check(a)local fee=math.floor(hi*(1-Mk.FEE))assert(profile[a].cash==1000+fee and#profile[a].life.market==0,"not paid "..profile[a].cash)S1.check(a)S1.check(a)assert(profile[a].cash==1000+fee,"paid twice")assert(money()==before-(hi-fee))report("MARKET90 paid",notes[a][1])
local function price(id)for _,q in ipairs(Motors)do if q.id==id then return Mk.round(q.price*.8)end end end
assert(S1.call(a,"sell","kaban",price("kaban")).ok and S1.call(a,"sell","suprema",price("suprema")).ok and S1.call(a,"sell","ironvale",price("ironvale")).ok and not S1.call(a,"sell","treff",price("treff")).ok,"more than three")local L=profile[a].life.market
r=S1.call(a,"cancel",L[1].k)assert(r.ok and profile[a].owned.kaban and#L==2)assert(not S1.call(b,"cancel",L[1].k).ok,"somebody else took it back")
profile[b].cash=1e6 S2.refresh()assert(S2.call(b,"buy",L[1].k,L[1].p).ok)local c0=profile[a].cash r=S1.call(a,"cancel",L[1].k)assert(profile[a].cash>c0 and not profile[a].owned.suprema and#L==1,"car and money")
sale.d[L[1].k]=nil for _=1,3 do S1.check(a)end assert(profile[a].owned.ironvale and#L==0,"a lost offer took the car")broken=true S1.check(a)broken=false
r=S1.call(a,"sell","treff",Mk.round(18500*.3))assert(r.ok)c0=profile[a].cash S1.check(a,60)report("MARKET90 the city bought",profile[a].cash-c0,notes[a][#notes[a]])assert(profile[a].cash>c0)
for i,x in ipairs({{i="lord",p=1,u=5,t=1},{i="nothing",p=5000,u=5,t=1},{i="lord",p=0/0,u=5,t=1},{i="street_btr",p=5000,u=5,t=1},"text",{i="kanzo",p=500,u=5,t=1},{i="lord",p=9000,u=5,t=1,m={engine=99,wings=3,glass="2"},n=string.rep("x",400),c=1e9}})do sale:SetAsync("bad"..i,x,1,clock_+i)end S1.refresh()local n=0 for _,q in ipairs(S1.list)do if q.k:find("bad")then n+=1 assert(q.k=="bad7"and q.m==nil and#q.n<=24 and q.c<=24)end end assert(n==1,"rubbish "..n)
local id=S1.npc[1]c0=profile[c_].cash local q_=S1.call(c_,"buy",id.k,id.p)assert(q_.ok==(c0>=id.p)or not q_.ok)report("MARKET90 rules PASS")
local M_=H.atelier.market assert(M_,"no market on the server")if not M_.at then M_.refresh()end local t0=os.clock()while not(workspace:FindFirstChild("NYDHall_yard")and G.market and#G.estate.halls==#R.dealers)and os.clock()-t0<60 do wait_(.5)end
report("MARKET90 shelf",M_.alone and "own"or "shared","down",M_.failed,"list",#M_.list,"city",#M_.npc)local E_=module("Estate")local d_ for _,d in ipairs(R.dealers)do if d.id=="yard"then d_=d end end local fr=E_.frame(R,d_)
local cash0,owned0,market0=pr.cash,table.clone(pr.owned),pr.life.market pr.life.market=nil pr.cash=500000 pr.owned.treff=true H.economy.add(me,0,"test")onFoot((fr*CFrame.new(-20,4,-30)).Position)live_(2)
do local lab=workspace.NYDHall_yard.Lot1:FindFirstChild("Text",true)local t1=os.clock()while lab.Text:find("СВОБОДНО")and os.clock()-t1<20 do live_(.5)end report("MARKET90 the board filled itself after",os.clock()-t1)end
local text_=workspace.NYDHall_yard.Lot1:FindFirstChild("Text",true).Text report("MARKET90 board",(text_:gsub("\n"," | ")))assert(not text_:find("СВОБОДНО"),"empty board")
t0=os.clock()local lots repeat live_(.5)lots=0 for k in pairs(G.estate.shown)do if k:sub(1,3)=="lot"then lots+=1 end end until lots>=6 or os.clock()-t0>40 report("MARKET90 cars on the stands",lots,"quality",G.quality)assert(lots>=5)
local rp=OverlapParams.new()rp.FilterDescendantsInstances={player.Character}rp.FilterType=Enum.RaycastFilterType.Exclude for _,x in ipairs({-22,22})do for z=-70,-22,2 do for _,o in ipairs(workspace:GetPartBoundsInBox(fr*CFrame.new(x,3.2,z),V(4,5,3),rp))do assert(not(o.CanCollide and o.Size.Y>.5),"way shut by "..o.Name.." "..tostring(fr:PointToObjectSpace(o.Position)))end end end
local shot,pics=shooter()local K=G.market
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])live_(.3)for _,tab in ipairs({"buy","sell","mine"})do assert(K.open(tab),"does not open")live_(1)local g=pg:FindFirstChild("NYDMarket")assert(g and(g:FindFirstChild("Card",true)~=nil)==(#K.rows()>0))if#K.rows()>0 then local o=K.preview()for _=1,20 do if o.car then break end live_(.3)o=K.preview()end assert(o and o.car and o.car.Parent==o.f and#o.car:GetDescendants()>20,"no car in the picture")end
local page=g.Site.Page for _,o in ipairs(page:GetDescendants())do if o:IsA("TextButton")and o.Visible and not o:FindFirstAncestor("List")then local p0,z0=o.AbsolutePosition,o.AbsoluteSize assert(p0.X>=page.AbsolutePosition.X-2 and p0.X+z0.X<=page.AbsolutePosition.X+page.AbsoluteSize.X+2 and p0.Y+z0.Y<=page.AbsolutePosition.Y+page.AbsoluteSize.Y+2,q[1].." "..tab.." out of the page: "..o.Name)for _,u in ipairs(page:GetDescendants())do if u~=o and u:IsA("TextButton")and u.Visible and not u:FindFirstAncestor("List")then local p1,z1=u.AbsolutePosition,u.AbsoluteSize assert(p0.X+z0.X<=p1.X+1 or p1.X+z1.X<=p0.X+1 or p0.Y+z0.Y<=p1.Y+1 or p1.Y+z1.Y<=p0.Y+1,q[1].." "..tab..": "..o.Name.." over "..u.Name)end end end end
shot(q[1].."_market_"..tab)K.close()live_(.1)assert(not pg:FindFirstChild("NYDMarket")and not street.menu)end end
_G.NYDVIEW=Vector2.new(844,390)
for _,q in ipairs({{"Посмотреть",Mk.STANDS},{"Открыть сайт",1}})do onFoot((fr*CFrame.new(q[2]==1 and -19 or -36.6,3.4,q[2]==1 and -18 or -64)).Position)live_(.5)local f,far=press(q[1],nil,14)assert(f,"no prompt "..q[1].." "..tostring(far))f()live_(1)assert(K.on and K.tab=="buy","the prompt does not open the site: "..q[1])K.close()live_(.2)end
assert(K.open("sell","treff"))live_(.8)local function act()assert(pg.NYDMarket:FindFirstChild("Action",true))K.acts.Action()end report("MARKET90 button",pg.NYDMarket:FindFirstChild("Action",true).Text)act()live_(.1)act()live_(1.4)report("MARKET90 after",K.notice,K.tab,"owned",pr.owned.treff,"lines",#(pr.life.market or{}))assert(not pr.owned.treff and#pr.life.market==1 and K.tab=="mine")local mine_=pr.life.market[1].k
act()live_(.1)act()live_(1.4)assert(pr.owned.treff and#pr.life.market==0,"not given back: "..K.notice)K.close()
local offer for _,q in ipairs(M_.npc)do if not pr.owned[q.i]then offer=q break end end assert(offer)c0=pr.cash assert(K.open("buy",offer.k))live_(.8)act()live_(.1)act()live_(1.4)report("MARKET90 bought",offer.i,offer.p,K.notice)assert(pr.owned[offer.i]and pr.cash==c0-offer.p)K.close()
player:SetAttribute("OnFoot",false)me:SetAttribute("OnFoot",false)for i,m in ipairs(Motors)do if m.id=="treff"then index=i end end spawn()local p0=(fr*CFrame.new(Mk.PAD.x,0,Mk.PAD.z)).Position H.atelier.estate.leaveAt=H.atelier.estate.leaveAt me:SetAttribute("NYDOwnDriving","treff")player:SetAttribute("NYDOwnDriving","treff")place({x=p0.X,y=0,z=p0.Z,yaw=math.pi/2})v.speed=0 live_(1)me:SetAttribute("CarPos",p0)
local b_=pg:FindFirstChild("NYDSellHere")report("MARKET90 sell here",b_~=nil,"car",v.x-R.origin,v.z)assert(b_,"no button in the car")K.acts.Sell()live_(1)assert(K.on and K.tab=="sell"and K.pick.sell=="treff")act()live_(.1)act()live_(1.6)report("MARKET90 sold from the car",K.notice,"foot",me:GetAttribute("OnFoot"),"own",pr.owned.treff)
assert(not pr.owned.treff and me:GetAttribute("OnFoot")==true and me:GetAttribute("NYDOwnDriving")==nil)K.close()live_(.5)assert(not pg:FindFirstChild("NYDSellHere"))
M_.call(me,"cancel",pr.life.market[1].k)pr.cash=cash0 pr.owned=owned0 pr.life.market=market0 H.economy.add(me,0,"test")player:SetAttribute("OnFoot",false)frames(4)_G.DUMP=table.concat(pics,"\n")report("MARKET90 PASS")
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
-- 1798803663
