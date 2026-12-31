local PART={start=true,copter=true,swat104=true,isle102=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("P#0XZNk}AJAFv;b5%iA'7)/>= dIg/M[Qa<&A.^g#_N9Fz/qJ$-G{H%wdQN{V8zdjxb-={NI`,OWc>j0n8Yyr&Vv-X&=22k	LPA}%nCx%odRb:#2'J_G2;B-^6B2~RX)-9u6~_kZ-;Fm,2cehiWCANHRR_26_GB'-;cN.v;1mH4b+S/R+1sn(]ec=7A2O]x~i5,gjnZm>Z*r	BeD2byLmR?RtOsn	G~?}_l&Bo~[u_Cp`VaGf'c6n$>$H0:{wp%k:Cl.]2Z,YkYZvK5LH8KF/0|I,`627Wn8ndD1.E7W^em%/=G_2IsHr&ZQ0f$b,8( 'p|7B:UlVek7o3zrC>Jw JOc<QWO,3q3dY>#g6@e~>]K$tYTh#!YbXi~'8&KnbM8!]f^9$.2hs85ZGj~cGD4YS^I88kDUOav_3W#2uUX]c8BxZx`Z>T@Lk5>A5=Z8'4V3I.C<uZH	#EI_G*5lj9d9qB&=mhZq)9)Bj;TO)<5?km.uQV}.g):M|$rjr6 Z_Yr6goJAK&%-i(WE(b4W?oKhCq{-V ##T0=D)G9.i?.9&C#|]y6YX 9#1{0;HXW=,	K8.?`mawNMi1X Z8^JR_+n]L^M	?YI,I~%T/Fb}9uPt]RA}zzYp@~4M@Hg uk6OKGC9 ;*Gr=q0ZYq.M.N{m#+Hh`Xq$&QZT	Y`s&?h]	)Qd0Hh~r7L-kM9u[R9)q%9aMR&EHh3D64Hy:OES#afVM/ zN0>WXLh|yB(Y+[*2KY>rfJCgPA602@szVN/|V]zy/}Ug ,wj<mU)sHmeES@:)Q+Sc9?Xh;O%FM8{vJCX2`4T)Ni0*~uhqLzUz=w$[MmfTedXZ/4hQXr1tV@d;$UM,WK[&k_m+T#aBS6dLKlR$a4g_L7kM:vFho7@H/tL^_NR~2LJiTTZ^VV6GAE49)(&]V|wM`^p^Bb5AFVH_lHNp@NL;VmebC4:2-m b,aKpk/J1MOGy12'H*T=Se`6OR]U*U^Eza:<G26`cN1)EF;rQ6Dr6_fsx`>Lq#b<5{Ni9.pZ_4<t[('Ev<F~&~xGyTh0:'1_@9=HT?MyCsbW_9|8+K0#$M34,xqi^{G;f{w~Vc)h%BYI	w> U1E3N3QE1k/aih/'R^ebKu7IV14;m	sFACVn_=2mV<7}lf!<d/bs52'<MI3vy,0:Z? rbS`KhE~ZO{)}=~a|'{S=>!J|YC}Ss^_(MkJwwLyEf<Fsz^Jnv4|<DBNOJ2fsTq'PY$(g427GKHgHosBZNu,-, !n'9;@32u`$oZSM*%+n]c3Y}Q5K{64-R~_X:)7=u	k9KL?JAq*LTdx_oY	(D]ZF0O?88(q9nI[SGh~2bH/0>-(a(g[-; *zJ<TEge7=nCwLiB.	p!&OQ<$``DB8wC7+)0Y&AL9K}-M5qz-H6;MA@Yu`N+*LOn#JuzlxFlMz	doO4`7S.AdUEJ]cHgb)er)>w	:^< mW`8=z'@a oArC:%Y7dFx^yetT)Mb@SPh.xF/Rm6ye@nc[>d&>[}QSGc.'gl4I/njE@^WK6^0Pk}cG'-ujhFs3'lS_7C}RW_)9*hlm%4jb.kDOcL0]{7HoT7Qq@I1opwWZ5>P	@5?<n_z&<Gp:w1OLSp6*[PbmN3!-.s!(QK+i;DK,?LEk4v?@3(C&Q3*^?#CCgOE_%me7Q	r CBDM.]TMX|H $O6%`2d?pd29eZ=}U8,*4O-8g	mO*B6%iAjZ0t$i,I7!{WhMZXK@<8^6y!j5Z=Nu*pOtU/cOT:b`G=	@IF*k<5	93_IW?Xob@cfFu?Yooe1{QvJLHRd{A4V/2^Wa`P%j-4smm-Q,)^<Rv)By7U}`L>T-VCN[3/*6#yt{B0ASJ5%O|91@*MwcU54eFL|FR1=|EESd/hc|a2sp 0[5AH&dG|Rd>?sP	<'jz(wxnT0A5XI&v~s,@6)-:'kLz^WT;<{7=8;^Q>DV34c=tSo[B0oTT>>R%Je!)fd3$F@hb1'W3Bq~=)3%uU')v.?#qS[,9alD+d)89`KY 	o7G[eKq:*o&MoJSyF^OBPDg/Z#N{9-Dh1wKK[/EC.s5i/Fe|At#'~#pt']k cA(JN>43z>O/2uZD<{/r{Kn6K~X`C&ReNlACIaZ1,mYIZRBFQIu},TI*NPgs)4~1L|jz#*w+CM:zS@E0d?RgYH`}e~~Qw~ZL?dD!&GpJp[KRErX0E_)u0o[!>ScK`#y)Rip2ln3Am><EZD`{8kf-&LRaJ/Lh`n Ef..Em9#? d_)cM }XB#An3`&zW}f,E	0Q-jmn#Wxv-YGo>,9QQ*:UHBCKv>vBnTZ	]M	J#Y$@cngc6#/`dv9][.VhQww}T_6%G#-Z< 4LBW>!DT%/k4 utc*ed=ypV ^P&%w<#124GMNE%`!.Zr kU5b==;eAm!#=q[]2b!! n	JLHw9i}taK{b$<$b=dV1b4$B0>a5fmj.<,HP<JL#QXC8t4	gF*At V/Wa/1.FdyOHb+@Ue1`^B83'&@S^7~T|;: _i27XJ<d)I^.Zn`.ePwDQd`LGe6|?<R]1M{qlD9DAQ4We/O heszH L8[ YHy)SycXBLKLSZU:Mo!$c]	|H(Bk>2y-%G7{VY@L3SS4()kM F!	YK]{{k st~~P+Qszy%t^d0	b6Ce%gO3MC:SSM^?<`:NArO!RHeau#=QPT2jO_|p&8c~wRW$VY~p^!]3*Btlp	GazRpPVt(~b^?RH8s	&<N21Hf$}2/vmGiWYX^jw9;z^(imRea=2F2mG2qC$;bR%D09@TPfD,qT3g$7?0	UcENhome9W<jce]$5UY.yn)hZB*u~C1^qjhDVR~* TeIK-}KF`,NOBDl&;887MKQkL6]qM*ugicpNShHCo8Ok8cSbXCnWs	J<C!3@AF:)<rN(HcwzNU5&R>;e? ?^=1XZj	E~q=JNXXY1 =tVkIN 	q.{Sw@]].M4#Wf=C$zXC2<n;F}*K_J:PGZX`dI$JUB%Pn)qF8p]$MrI<jKm=	sV}GDcmoT7E	]Z1%G8^D-$Cg_E6-SYV!2]-SN}B!HoTCuS:E?s76^5FV,eMuYGx,yADrsuYA|HQ>~A]F7@TR$8@H?G{{(9ud,1`/_'?{7iAX<lG>U^OPI9H2uHF()1o(<=`1t^4G4q!1=8,q	eWx90LN/	]L,g-[{.66zc'R)jaDeUc%2KB.!i18M)eat@HlF_	ck,#*;:Dp7#d$2XR,?[C!5XcV D]tDl  cE/#O@XmZZ7=cIR~cX-&#z=w>Be]RI;$s-YR++MqEJ1>,x}3}W5C8g0GIS+&x-:=6v}G)t@Q9V0RNFY;0`|;[5hh%`hg;B99!S}>C,y;C6-[#Ew,UY<6WL67]5_dcL6Fi[RR4K>%;$oG'K<gwP,N]6c?.Hww7z0}l!54=-rL4C[k`;7xDS/+kJV&e%V`M<;GEO^*U=vjBQ/c^26SWW&6Cu`1w#N$z#cJg/~YWgF319 J#|$$}9wRQPoW7T{2p9>eH'xf2rG#Q0BlHcZ	KQB{wqE>n(2gx$	){HZ3.&E	lo6JNsBa/}6Q::2*(Er@hEZD+DJ i|JV)0O51fT(;7*yM*D6(`5ShWt?8*)O?8?3mwgAu~QeN*z8,YUcCjCKGf	; )S?+t[P]ThX~	?`_C9B=h]+dZ[S~,1@N;Sz/&zP Gc:IlDj%KxP<mbG{.4p+Z9OsW7n(['Uqu$g{nL8t%>0[bJvm-zdfUVCzXdDg_kGg?]<O	!QyI}C3$M$+'sz%3l9l*o`U-x?_O$oh&&h1F.r'b>)V 150QxGC^2t}:6AKQq)%CA?/x6`yDEECe|pS0L+rU(H/Fg$N6]+{Vam5W8+U_yN!5E>&)T;#~OZm.nQCRUiqyPmYT='2:mfvVu,Fu$`yIJ0	J[ nl=.0THb1LDg@UVD}O@53`2GDPF.p2G18R[u6@>m,_|BEd9LxxtWp<OeqpBF_=/W^H-<XZgO3KZ2:y)v@`RNFe2r#9}wBZaKVeLeL+mc	u*Mq[SY;@=1$=C){#1+1$|jx&~ +_=W6QK]5qZl},Agd-9?>n0$}[HN*TTTYz~2 ,Ah(s@=|`?/=9`U4caab.-|2B1.U(1Ix`RsTZGYKtV$,W!,k?3PNSmh8Ch&/r&CcVMVDUfek:z?-6)S9;b :B+6eu/2GqqX3@MMe;x%zX2^I'n:KRX4Tz7gGD	q8q2Xv'B(3,+{uvh5q	(F}owL<!Y^r$1quDRjU)zD-<@}	F>A58D6)!xXaS[aZk]P4)mK)Mb{7iqH>O9x(SfK29<R5*>O<~XOB'b$Yxf!)=eCcZ^0%)&H[tKcp?e2z@K ,B]q)A]Z?V:TA;>apy}G]G,	R=I5u_)WSZL?-$e`@aaNf`30#* tMtmw~h~}D-ZG5BRlR#iMw>sWhuA!TD|jvRFn78$V/g.s=:xyZh)FE|QO})8(*/[VQ+?)JAp.HGGQ$tW	W}[OOd;Po%yy'l1r5KffIp4X/5d}(io22o}0vQg<+)LVUU5^7 ^XXLq{L1m3Q9BFO/=]Y$^^]c^_{<n.WVy_(=c>vrYdR-N+gY^=?@t,aJ9@IU00+11 Xvzxb[TqeY(D]59Z,^0S(P1ZN2e43/K6D[y[Thh7j{PBZl8f#QF3_or}{*&^zz3R<Gq|BG='of=OVu;R@'.Y-*MoLZq9&R+#n.2&!XSvB@qVMs&g@O2pC*P/#mt}_e=.8 :+aO[7K]1O(>DP!edm+]JvP,EEp[S*bWNs*YbiTDYYGt_vA?2>qV4RVfl0d8F.Ptv#M@[U69g	M`]ek'JTVfzE'R/TXQ6J6fu>erUZ/z&lo-f.fEx8Z8m5q	Z{NPZF)%xA>UGi?k;i>+AEL<D([!MZn7K>NQh;%8KN	N&W}^wT)n$R8pVLuQ#dH92%N]-}l,+J[]|+|f1yA>m`DIS6]H6!u2;7:(367aEY9Rary `Lm>Lr8tR-DI&nY6m+_^7rq)^FU3<)o#im3T$f}?P^I9m=Fm1Dqqy8D`6.(+7KYq-uj>RLX-yZ@VI7X>_Q8Bd=7~*p'Go7:WFrWOw.>g}E6V;Ib]do&H[W:S9#wDx{Wbp>{Y7gs:)%KzfMrb=aNV`[_O=)y',ZI0>C-k-Fy	+9@}(O*/#:$Q9?-%d>8``QAN r-w1hDg(Wsr$4SKB'<T;9&s^P+^}DnKa>kM}M6zX1pA5W<1u[&}UrZhL?#1k	Vq:&yF4DYHEa(gI_uMQ7j[j;>]Z|5*RTR:c8	M61tmJBu6D{-c~+8Pc_,UsXS/uS^bvvY!w0>wRV~OxkB9l J&`Xzg6Y'=Ht9,Ix#_;a4S:TI}!ya7G2eAgL)Rw;HHY~]zhg0}uO9|6E-;CO8;37P*Zn]< KQ}]-N!m)-$&tXkXyUnA/k/7*H$<UVu{!GEOH-!]3x$7>S3V?u%f8FQ _Nys(k<b36>kQ~V/?HSbSN(S[+I,7P^y4p`VST9./mage6Xx?]d'l$+YC7_.:AmvWg4^f{T2xd'eFpLY6Nvi~Y8l cs({/Wbh/g[!SQR=Zv=r9#A~sKG1ob[fb3r<JOR7,7|f}XtM<YQZbW?88aV&$;YF3b1=4($ccTX/+VujGBEPM7ii374Q`;0_rr=w]ne]S,#NlW!&`u$qr;Un/#Q Rev6y`b`.= 5On%](He<PPSKQ]ig*8*)F^fp<dmf]	aa:B22Y/#>V{o+D~^5G=Re[L195[;s&Tv.e|ghBc9^U(3EeYlh<VZ;nSQ#=TmF-7k_FCHcE-<pxG?+H-Ke%Q4abZydW$?yVUfe<HU&ayN1s2tW[#tdAFr%#0TJ{Q/)5QwNgbf$+31 Toyg`J^TH2+3LU|5FY;$AK@sKY|3`Q&ZK4G8{QvuymDGr:>Za_s8X)/J_dw~#KzG9@j<V2uEC{'4.2YWu{xFbpXP7;oxb	GNr=W:v1aU+ZnicANAj&&@!]>$pA~|EJl4DJ9bB*))7>sD~i)CCGf@Qws%xC5|qSEFpT@!Q~jzWp_g'OZB;(TP	f.hI1|QC/JZvp>}>&NyEHhe_3cURe!dF	X!>4f#Ib/Jdl-6E>'y8!s06}S{?	Ay4(R Bv{IE_i :-$5c@_m%f([,t%y{(i(gCbCDY~J*~F#iNC6;KF[i#<S>@Kk'|f0;]!;mP	tcIiS$PNm=4*V<dMX!X>q1HNZ+4 _S*CT1fx>.TQw]	%PnJx(jsB4VP:;pjbo.$lZ,q&wXW&r:]A(;3O}I3Iz_5T#.6TZ39^uPkFJ(yO jL)uWcf}d(KTn+S*T#Z3@kR$=ip7mu:nUXtkE2ZR$gTG>HApVk32leRreSQ%	xc86}X	x~X1x?*#N<G]CXE,vUVO,Ie~$4K*vHejN/`Nk5uwRyJHVu90]2 .;_$0c7M`>M14LkbG=[~K@?KYsM@1Pq0 V}c&uUD9	 GJ_d]k?A	U{kyQGE8-vcyQG<g*yJ0grxL#xILdp{&*m*ae5S|hw1}Rms$ ,Af(ih :/EYyD{^NjSKln$:2z*9h!.o1`BFqMu{3	6KeF$O~KNZ7CVP8JL!3(#XP1#_{j%P:.6q]LHu);6UFnX2::-M`bKNr_<9>:MX6VnV/D6gES$99BuhZRn[@EGJX/2cWLPkw~,6CY}c?F<Gco+lHeNDl;h7x;0c]R`H*BtrKl7iE?rWGnah[`|[D;!AL1CtJ	!63_4]F(s_#.TTHw&79x4Km|.*fZNP]Fq5eK%6$g)/xC}j,kjq;PM[+6Zq	<Uz)@9, >pZ>HN] QDz)7EyoZ'Z~^YH3S;I{;JzZ>X?%7AbK#K	.L@|QO#)vP9:R:k9SG]:Il@~-'0)Iv@3]UH]O0)ou:!f2j3	x&F*QUu#TTzUXA(>qhBQH}=8=VI: =NAajv>J4	:Q l3_<0 gJ<	%2;2KXe3|hux<lxytXU%6ZJ9ws9tWa$W`lp$ (Jw+,#3jf'8_vw1q$yMnUDrw$cQd_vbtorQWy0TU(lvvJLrdBCDs'~Vq:ES,$q5,[UMgs2N|IEOvQHYXM%,;z{{0OHv	 G?%e5w9;zMM:4!MT25u17SCN[Di]ELHZW	9~4Q)wlO'Q$D@}k_~Ggb=_,wO@3eodL&*{0tXyZ+Z>qC$rEYGP:|HV'{UY^tc]{[}=-.}?>_)y,G,^WT[p2+H>UAB+: ;!5-DrH%~FP['!3H/qGw6-|V!3vOu,#$I!*<qScgz0|8vj.?WNYm6 *jDJJ	L+hBuE>//(^+6WU6B0=`VyG]	}fF}.}<a2>E^/@6 B+XXQk;&S1`R 4[	%BnyKL&}:IwoQYHokW1/}=vj?Xn+J<h<e8Px0$K<tHcF:g.4siG:+	m%AfR^AF;I){Ay]1YM 0zjk*j[0E9RSCS1zZ~UG}c_#{bTe;+AS%hko	q@*M.XLs_!_j=GA}Kb:V}JaKY^i8]Qy)$k/Q&LV73G`0+NdT}	R$!zF|PfI) 1jN48jzlVi)<p1g0*')~p6`=(SA@@(D2	W8r<_kgkf[FO&,)XbT^8ZxZl?/QU4MMy02onk-PXePOy<]Q[/bN@(XcFnaiR)M)?L95i	<4pFQ@E0Pk(@}XhaO=We+4rUU``4t~39AQY{@|2+;v.XMRNv#X`H[IWPE%nJDZ9%t5XZA9^+Lc' J,0hXW=o%C[~?spTD6=Wh`Re{iA.nPqeh#O:l JrWZ9bQh{:LA[`ZF]5@~o3e|xC0@XN7U)(FR3dE3c`J	{@/_-8`#BsUG0vo)fl?Z _9BTq0CKf(TBi9#e:R<#X?0(8iDDA+mn8yIZg>UH#56ki1	nKGse)YP'zpE<K%Ss1A4Z^b~PDaEo}O]MsGSMc:2#O{v0yFPte#KHwerW)%=R=u<:.aC'5&/> EWotxr}IWxe&.JqSD,zd7%@zuVw<F>[7	!::S)5s`~em4XwyYc!/wnSTjzc/GNuFe'$nU.t-LbR)fLp1:<*|5X]8O*e*5I%B3uX?q<MkZm2zmVoSM4>Qu	o9*j._aJ@2+q ]!VyDv K%Zn^L'sp],vEOdIwqZRhBw_hB=dPs@Zx@IL]~RC.n.n1+/,N1Y[p8%K--l4A291 @]hirf6De6y[-rT/09;=:JYjL-tNvY6@-p.dP!A:MI3N&	IcCbjnONHu=MSvTLppN^PO#O8J93 '+@u@S ^J(`Onc(t$lLCfo`,x.Fu_CbPLP6zyi|@s)ydC{C!+t& ]{c{NGYK45@on%O}6C%xS5_0I'ZmY_63e2O@|[O<ai-+mgEA=<hE#2-5{'^%N<coHH4P3Q*Z`4F!Y`Co[,Gg1-X`>&Gmw_p0>yjcBoL'?<X%iHpf~1iCvf<zjE5KD>.pFEm;b^;U0p}h&'7',;!;_Pn>A&UqxEfjGvb^xErR4Y@_|XecZbKAHu% iM2tfSTyWh7@U)e;EZh MVeI}*=0Fb21]s3LZKb7DpP|y*AQ{u	;BAf/hk93BFBJ^T|([OFf~qo':z`#,6 Gm'N4MwYjx%h5tcEin{`	4Wnt9 r9c^LM^!cOL[FW:|,H(%16,A)p8lWp_voKl	WYdS6pKsOhG3	)rG7t#[%o{)y)cx=WIMwyzRBF:h#'s<?P1G9	((z{Ya3,oMg6c-.6OZV,cBz*,h*hG	0F?e.ChojjPQ4U]`I2Ul<a  DEfoYwJ!d;a[K_',L4`d8]x(X 6_h7O<1H*&h%1u@Di4G]RrL1GP?GC]4Ez(Y	8/?Kf	%Zj@44tB-rtHj=/zv:eA9K~AGHvg=](G]D>*b&@I<p!(0m;:p^qvj&NA#xmDNSV4ZC=Y)Eo	V	)NoLiHgJ|S+_p]E3ZVdd`N^	6|<0:5_<Y6O<NhD%)%TODzOgRLqHWdh]fj&KH=d,P(hBV*UXI&@:j^V%I3$6P*)Gyfa:a^DM^ysB7:+ y	v96q8%*X(SJC:&(+5i>FQ1GlH);4<U2}2z.Z[V.P$8i[R2~a/-0& sj',Dnq<	}BD(:N IR#bv0_#O?SK1[]sBCe	dw[uhFG|Em{nVgFc'yD2s=9IHboy ;7IaM< nHv4zx'	T5BoC d;oRFZG9|o<@A``?kEcFrASr^f3g&r^h]G&{6VQX21Yd 6_2~3@XlNzFqV7tEYYR:dS4lUWYDbP[l1'S~5BBNP[]	p;(5Xg'KL)C>6{>KnVUD0,#WK?,T(iyL!Je7,b-,	<k <YM11MYcFFP`CIs$q7;'s dV!l4^R0crPg~ieIsYrU	!sh9W)qO/AX>&10ktw|2:7]286~NE,w9_	Pl44du9oo'[2$_}V_;y$a `YNIA<f$WDp,I<mhu:q3x1!m+KzN6]	6Z@048]_%@}1R11=Jd@*hSuC;8~o=w9J)*r!}Ndy7G0'=.s8dIdt]%f(oJCBH[X '|`9<^'3$VGy u?G1_L>$RU/h25JlW$k; 8.{Z2s7DT`>#?sX.E9e::f1C@@>#h^[S$soM>DXSD3a;Y9i=p0EYU`QCIO%biyH 7 FVVHjV)Ld@0*MT)(=})%odh'Z:rE)0)g=CPI1xT`)%^ue- ]-+o%/7V9NLQ	?W5C]Ns&~GGipT7O$E[lAH$9(K8|N/QOC!>ZVqDJ}$NU<j{<eu),m-#J>'!wc8wR*ly3rB&aUkP/SDha&YjNB]=!e'-q*JCesk@4Dik%drdq ;thQ/Av+X;@Rb|^{4w}Pd07VI;bT~|{=!zb)+JlpL*>#~pn+!sZ@9~y[-;~Dbub#3a	y+)W+sxIQfeun(Il^`Wt`M;FB}~k&4cLG*jsf3?hO^J+sr!!Hqp$|&Cf&%Lom?cM=armfWFwo+V^k|/?a;6Kd]NY4+0Nch(tj-}]/:u/aCOz.~N:5,eNnDU5,nHi,@g;4	N^}(^d;S.%/Sq(S2$BS42kZCn+.rOm_@O=o/c5|>?N37D4[:BB$R*$XW$DW@S%J9bRL@UOFpMPIJ.=F ?qK.7AkCa=0hzYMC`_|e2<;T==[!P#Ah&14_X_xfG$z3$jsgMK:G%FZU{S@G.W3	_1R| :==GWWjqfgkMNXXOef]')gB@$D1yJ@iG$mE*n2Q3%S}u?{	vCvP,kYjdA}tf_<I3f'xa-OVhY,Hkd</{YSd~}yeJF9@'$g<cnfx(5vfpkf6gDON'5	 gh2szxF+b>*Uqal_/N8$xZ.E(B/IKsj1'rId`,h1Dd5?Q>cyXZ(Ek.|Cc7	28=F-Q}&U7X,7;!!ZVAk!S_|@FCO/B1=n58JI%n(:)I>Upf2LI?$`{T6tPG AaMOkh/xx<ay<=zU@SfE$6R<!DV^'a]/[dy^@@=n :*$L}	<G	Gu07B.W`@udM93]W~	*<^h);rNzt	(RfaY4N/!8Z6l:Da GXw,)&b`~	)R!>Y?(ga]CIYj^,q7+@k%)]cpN^PTL_.VMX7vi'4%t.:Gm?t!7h>KC!84PfSfP,!i}(biF,F!OQ>wLqX#YE!P8/PugMd-uAI/u}_A4LC>vZM*b9FY+0!;YL#A_<:.t<z/VFEHy}:GJ4f~HN3I0S@,:?x=#k/n/Ri_OAvv.h'm VZ4/2=nJ]X9Gy??[0S.|39e_@g-#o Ma-a4*LZhX]=H3V&[F<R]ZE^@FeW#}:!Rt1RFD[9eF<k)kk3'0<qQcN<MnzE/ps|()@^5F- |9~M2M-,D?%DIW{IPPEeDgSNI`*KKSf'<M}%{(9&!35J;@W*|rJZH2:8_=V{H4Ca,$;)_=dZE	P{NWaXMWxT		%%F'i,-i.&/H)H>//jnPH4gKW(hA,/.~3,uj,fM-A>R1@2}z{]?g;zG-L$&W6$T;B,e{T+O]Nni~FO[Y[E0SBo4;4,kx&V/=4YG)I}Ne!v]bo|qy&G`r *r {a(2@g;/0r:`mKxAJ'} ,LRIF~rpGdZ4(j'}UC0X8Fl&$z$tx$3Jk[8.U>s.D.tn8*I3Z<T2A]?5G3C5*0ra{{O9Y=GI;iLNxD|)]=w(]CCHm&LU]hs@h67BU'(&	,r%g%JX$%:	Q63kDmx?{)#<yZD	k/rBIGQ(K/F2K#QU4P30qR24H6YwMDI/,5DMmM;T]R'|4'[`T &`_q[Nt})KuCX<'^*a!}O?tx3-er@=B9c}oe84ubc{45$fgG)* 7b4?hP)<3{}b3/+?xNEFs:h' #*<Zb0?hHSBa6RLlaeZI!6*hx':6sVA[793%y]3g3Ug7+EP6aRa[iKK!-6{mjIh? hyF{vgWm:~?u=>D/Z3	`+xA63(G#j`F(PYGzrxK)kNJ|!{6ds],2w@YziPY<N/bJ9gWbf!*r	S&dK2mm_qQo1LNOtC!	0+P+#.W<9u7d#Ae/5(f/Um.SAM6p2Rnjr.lLj<@nAX7>DS4c0OS_:Im cg$_^@'[o`;vI!&r0JQu $j S8-;=f4QFSsnWO)iY|TeYBgd14c*(=Dkw8nf+,Mr6qiG OnT#FWT8hB311cFBnK'8r6)N8Eo{P/_`H)v(}e/VIU-%?,dJ*%Ay%xT9~,ZoK_A[f18GP=N.4V=)C~fSC7M^ToGCG!hWn&r1aYnd4F`4vCm**ZEM<Ni>O&a4l.WEv`Xs2F+{W=	K&J{&]X}	MM:0|JZb#l5U	'	LLp^!ohoA>14{1)V!NeM(~j;)=0:/&b/~+H~}J=TVYWPR-<3aV87Z7[K-h)$dWmVlr'i-l3-Xq&F+*O/y+Pa0@)Nq;>ANTr]J=YLV/5c5E-$:d-J[;Ds$(fCEoLHM6*&TYlu4%!eH|xHw*J2J<PGexYE]ka2w@-6BX@,b`y#3%_,WT%##SVA}4KN~8*{DX	YlV-G'@R}4yKA5j='}meT ^pC,(l-eV0dg|+bB=;prF(<~tmQqVhhH[r!M!IU)lTi<aRFbzdP0DKk|sV>mL2bRchk|	 p9}YHJrNprXV`j.@MS@xbOO5%Hp)_!%a))ljWP9EY}qcr#YNapI#P9Ov3Q2C'&i!i4<9d%G?.@)AX Pq Cji@Fd/:fa-!?-ucP<U>XnN[:g`?(=wF{[fz`Q#LXSAUDaC$&S#p7+F{v^l+pC3C	:VV/kSL;>x=+!Y	zdrkAk.7!m,8wq?*V'cgt~Q'$ RHcERw#|`6j,3zr Ha/l[_C)*/0hvveoZwS{`wH3PNb(Xn^LFD1?bc&TL*Ep2H@K_+BujOaYU;8wP.>P.@)7L%`|o.3Q^AF4Sa~8 n|[N*Gk#fc_^YZb;<:^^:nq8wu5UTK3FnaDWB2&v1^#Z`a[7Ln	rAQ_u.1*7'c)#mLHE==.1CY d#;~}Ra$yQ&F3T}@6'e2)#}V{/@T;[k'Pa68XZ	:@z__'<P)tc%I#!Jw7LtO%5k'=*+Q8 ~}>PKf@dROn<|D^&7k_P4)U#+]-H81$qwtF%C4Sptvm5A:!]Kt]c:(4xHXLNa7&fW]G|nIl>Pe.ay;-}e)N~vvBexrqyC6w1VL22+r6)U-:(J9WO9cjmp5!$rrsK@|Ac.C+3fHbMrvyE|7JZd@bO5woKCXqJU#Po*_nV:' ZQ]nB5Fx]N1eoUQ`!-`.2G5L@1?W7/&5kCd}oHXIU[oXoA_;?BLIa3PLRe	m2X7,m7bY/`uDb@b^_wL*@;F=n>+Ypms8Y=,lR+4&i^t|ME4PU19A6^cD t7e*kC^.QBCX!P6x4nY[FcY7a+,Lm|H<4v_vf&^>-Fdec2gC /<4$-Tba,}WIh[n[~8Y6F9yB-1$&E_H7lRK+Se?^@4hn8EcfQRm?Onjz <AbM[dl.7dnPY5K|!5<Bg|iAC5,x-L	!<#.aX]#D$g09,5WG)P|'KbC~	&;?KT@K`+]'178iz9w|L4Jt~D@CGP>)w5.YDyU>?p*:H85&Pk+L[cnJgp@<vqqjI(a6 >m|.XUN:C/@1fk`zA4t$,I m[Zd8c7BV59<whVSD]s]Ilf$o($my&	?e|Vp]@$=L*@p#.dTPy9a z]Xd.^l?!coaa8F+f,Y3QYJsxQ)!sOU ~mL*3[fGapB|q}#U{j_byPV0.?6>j+eifCCTf'SWw|	oW?$t]Z+=2.RO^;y45.m%P_!G..&Q1?*M3b% <bRFbPdwq3IAHYHorVVq+zye_1zD<MhxH&Q!J	;&2,-I[50-eaJ2t?I;*?%eQhg2b`kZ0NQXkRwA>	4cB)`zT lf{Be}8V5,-mKyqavEi ]q:uw%VpL3[UGZ/'<*W2H/D,5<, 2U$2A8*3vV>92@0iZc%NbF[eJ-)$)D1d?d/!HoIw[5@	~R |jN9$k3v'P`EwtU3[7*-z4,<P=-h.g!+^&u(VB)_qY[1Wu)TL1[)dBo+80s&O^@?%FT?P2E!E/{ub|Sy0`_`?Pi8o}Z0FA5B^X:%1jOR@alc-T`DXyI%#CS5!xsF,Q	1x_#cFI/-+ak?;GfPkM#1d1E[d8L<}iT//qf WY2IS|2Z)ZO{~',@Q||3Hp;O&4KS!{Q75xcVp^]gptmUM!	CJOHJyNdAQ8N<#Q0<Y$@HK`R1E	D8wiQq)CEHGF![.eGKc[|D5%{ZuTPyT&W6M<s Iv/$NT==+3Dz+l-=a}9 )LK[0IoJE@]QW.vHUElO4b65yvP~q+)g)%#C[%P@:Xc$32F>CwScp=6*+'krTT'KSQbEKAIa^J_ZaQ>//bt43]~V('($W$T|CpR{ ]v!0}6=#C]ajS-GHxYqWr,pUEFX?0 |O*gL+@}my6^Q9t}.M4bqP_2		i)^v laqm`Gbzj!z5w38 SA)QU&Oz3k3%CfuBsYKCp~ESpK3F8YWY~- TIU gd,2*O0G%[M!?Zwy1`_WKJG!*Z<XFM(''0apji:kY3f2SQHt@w)2>H}Q{xGHv#2R_Hv5y-h$r!>,hETO^	F7vWTbB]F1 ~)lyAeN-@%pUa2@4'n$77	Jy6~?Qo)+aH_3;LP4!LE6,K0o8XrXmBVd0lB/U+ywi@@.-M>(>S;oN- H^2Z+eeG;Q}_gY]e4NqE$i<,0VjNa_*Tgx(@)u%LAA7 K>)o/nUKC1Y	o]^7Q#E:{|za?9bX-Z*:(}Bdo:3pC]^^#Z_(g~m#[jKPd]<`@h2;zUB9Pd~jfp`0-:VVKS-Cc}XPA3,khuGUyAT_FjAcLS3J[qm& Vh57y+;I]q0H's?	Gc6Jdn.&4U<	`U3a0F1yb|6$%vxl4?^)SgKiRVwz<IU[E`Tq>M<j'bGXF~le5^%PdbU!6eJ`AQhh!f/%Di>IK@$`F#OCx;7!yp86tHsrZ%<{E:,wSg;1P]z0Cf pNG-';~gw2`0h@*(Lj$&0;#%3Q=NeFkHV_^tYM@D.:j&5C#2QB)O$B6=qs5&r{rN0=UwNsR-}J|-9N}s~)M[N3d:IZX VpXKPZ[?!zvnw,t[ b5mY-z(Ufj(jw$(^:%mE=XEq8p%y{!X&pu_#p Q)aw2Gn_@ik0]qDgoLa+8fD)f:UCq}C>_SGNPw<&PZb33ArmZ7<945IJspS{8UUjsO8$(!)exR2'Lm;X0Y5@1.OsiW=U`GNe~B*y hKi:)k7UV hMbi%$	r:l36||(GWGHES5wyk/`U~>EL<,XJ(Vgc,XQ356BhqglQqE<ve+q!YB0YK)'.`$ewdj	l:J7=y;5Dh6-[	td4yoJ+&4&TBQdQ0X3aM	B q3	:amJi}}n]2P-8:S3l!FL%VvD`J4,cCYj#~U&[9W40l!*@j2d&VFO46E#HbsAKbwY[.g;q/ACx!'ROZ1m^`hUPyg`>~Rd/Ozz[2-)8C6g3.cZIfgDme9S1G<#5Ue]PNJ5@_Kom2tQJ7%mwUm_$[S@P(#0!nFU1e_8A%h X+J6/{Hp{zs@NGybCop]C-L>nABOTL%;/aO<)m$8)0	r^a_{n5s;-%1G)TAFETU})QKW_9eN/YId1zTHX}|Q*:L)6pX>9gSNv0.a(He5=DK'D9?'fCjD5F_;*UL<2IUIA|/qR-9fbL*m- K+ZOjX_+[2Kzc.^dokZC3_g4h(hk8*yQW	w*GBO,>E'Y( T&v#lw$EHoOb{vP'[?'c~m>X!1|U!}<}`N(I=rYLH1<(Cgjf%9JfpTd*{0~FyNvVEdsbfw< /9P^c)@x.1Y?t{d=-1wa@!+;77psT1N5G8k/MhWnx8d(i_}$;Y%F,!bRzSRYKZPl[@GLH_R7	/dG5L]hoS3]JgWp`F eG1	H2/)pVL#7x)}2LQE5nzc?,iA}e!L|?-h]OVoCHKwcZRhnc Hr:E;&?'33~_2q_ZzqK~]0z|16yCS!}w8&JeO&fNm;in=,zo4kB~vS]WbEhGk(/lvBu|%U3bJd}%Q$&#B=i8vE_7VVe*i0AbR9?@=a2ZJ.	5oKa[<j7	LsksJ	pZ=lHoj:o{;sF dqqA@Am-_,].LFcpW!nG`C5/hE0YE  !keRg5wt{8@(yMI<6e /S d$Y+1TU =@6kKixGV+gKdHv%&E{?M<)>?|6'Lgt$/;j0G?FLhOH ,,pfySva Z+]jE]#r,NLm,d`(^5bB(G:R7-d/E3;%P/^l.Pw,9#]KkBP@a6#K'cO|OS]HMTQu$F'Zl(1apSpDPH~=(N$fJ$XwQ48zK*0YQrZfNF=z|qPOxu8:_>bd5E(P)QuQ;9B^kA fYkz?4P.}Eoa%y`R!7`+}3	u#_jRyP?3X61<='P1,4cFdBuK02Qp}sMu6E[d<$&Z?N%JbvS^jvbtJ~@2~_1;JDXLTh89j83^N+CJ*	{Uj8s4TsK1)nnvrUu3/R~/DME#N4:7CJ)2bXB@xqqSW)NH/ }^/^KAA[Gw-5/.5C6l~M[(cF}HU8RIi,^5FN2=?7.b.q.k6O$gv{mxf+	]maIO{J]~2& F+ijQo)E-j/H=u@=}c@+F%2Vl<}@vRDYGY>VC'=yt'RR)M>6t,W$j`p.FI^,*Tlz0$UX(sQ%xh^agq[@P?(i%UFlbdGL3f5CxAA(sS	z:w_J+7@sem~UNU!axkj2<Bk3TF~D['IJMBH]+;pZg]D7T2XA>(by0I!IUmmFwe~aHB]?z$5H:G0.!3I?Ux9~IUe}0J9<gG	@2V8Hs)k3yS/A!_FxCEs$o/QW-UF302d|EH'_j~o+s<L|<eMT,#:B&^:t=|9>,8L|5(LRB=:jS#J@)q[&1~PJ!:;8B}`N~:1|id|9{'Si.XY Wd`L=h g?XxaDJ:W1Wi:8S4d]RnNv~)[)>7b!zjcXCS=~k``V3cEH T*3LJE+mr^IH?>q|l? !5Qh}o2hg7B}bNFhIyev/wjvRTjG/>DeMF#M[u	_H-[o}w<.~)jX&IWki{Z`~ <f1*CZyG!~A=oe6y	K/u[1CVad;!|@%zGm`ky,')lg[0>e<|>Lse~}CZznI>%9Q4,9LuhV*04h,>j7FM*1<FB^3JPu9#Vv*JLR(Sc:4uB,?tGaIr6s3x~a}i@&p/7C>	XaMdizb_%I=L.N7 j]!	w:9oj}iMb`	ax[?AV<+TQfChCJ.>;X|+v!KEO?'XyT-5F}.*CiSpt3_iyh`G}O<!1 ;PKEz]p.D;}qcA)dDH:N`eHW`<8l-)0ht]YQ2W[(yW>?)Jd;8]kN]Aq)ng/@+-zT;-uwD.&MUGPJoKe}Z!ayg3Df>!;1y 3gUpe.!~bIWKQ(11	2qc>`I3(4ow@4`;&O]{?I%>MLU|Thv?JHA*5vC2AQPI(cS6W;yJ3.*$3!Yzq%#w]@5-``Qx.deUm,UDxS6cT?[>^Hsjeo%<YlAXdAo|3;@aCfU~/W|	`FPS$+Y_hT] Q+5czlN[	JF[<I8efq~Nb2N-*+cZus-'a$r]>`,>f^j?o7b7[LD5[M%q.n[bGAsZBc9=h'Z'.Ef''KEoCaBLAs}W jWn kCB~1bdV8Xe9`oB6Qe*;hfsrQ(`y#&{A._(ErW#bX9JQz}'f5fW=h99km?Bvg[JD?0%P8ZP;34(eaYqGp<p<:_Q?4?i;MIA$R@g:<bw 7$:n]Eu:W ICnhj(|bz,Uie_$= 6gQF_Ya?~v?L|]$Oa})PS98a2Pp..nnKdmWC'VY%xAbA!Xd6NI?O	A'lT])$^+~w)'TB;lP53~`bf$mHGw&gI!L1_ce]W<]~rc}GJV4v@e_9?.isaX_&(uiLw1rYa|<pT'beO{8LmmAD-Za4rVsMD$N!`eP Xc1wyS=@rh`0;!KdC41aG$HS|I*fWx&93_DY$9C^/<*o;NJQn(INiVDb2|2);lz*8c~Guo{.V'?M #	}aw#;w!rC,kMqDF5Q3<2UR2%uLM(=44=?IJXBhR2/3k>F7$[<8=])KOJ]4{upw-orb_j'g 'F#<49:InSMIJ{sxqm@G}U{K5uIGS$^xZ.T)2~0TP2ZEeAlE&i&~jw$Pj0nLTkb%hE'I		*r?e,#pDUVBcB#D'KFH`t>'|K7|-E-u1W1X])*]SjNMH0 >57?Xd4>7_G(~T#UE8+MK5MY*%G3,nFH[380	7$<ADuP1IT[{Bo[Dt$Bn^}bC[XMY.MC$Wf?|#3'o]`3$~T ^I}sG3}Ud-OJr'*8FrO8]1NH^:})XsC~V$VBl<]}['[35fEa~2KzJcX|[uGa7@!Q!OVG0XhvL! KR2U[TJ/LWH65NjQ}x9p#}'.HSLm[a4U-PCR)N(6JLp|4L{$]!l/WFY!PGsQ',k$L.X}!. 7 Y^L3r F0Yh4BXgln <a:JOWetUqeyU(Ock?gSHv3:JbK{Q/>Ulde[wFXmc33};QV`'#;rRGq7VvJyO/PBh73BBQ[#MyrHnl)}N`]!RQYu=A6rsn`@3Be:mRJQN?Vo!c!(P$.&8t|8oTpNSO#/]h}x-yOIw{yx/d8N6:l}}ie2R{N:iBw=>lU+:>K? _)M<l3#[, )+-tuAJ3)0D$yp&<T<,zhA/6WuGz_Em.aB^i]GtAWF<etg n95(UcXJ%rJIVfu(9^[G^.T}-5)sS,-ow>NY){/<  3M5Az'aLjs`0 i}I`dZ4u0{VO]XBK7i+%{rc~1XD_dJ/fB63TptqB.,5?2`.`Si_&T^{E&.E+V&	FZo4_-S`,=i95E/8?lGZZ$DW!$cVU2wh#34aw:pybtG_ {g37qV>9WJ[	qLO9QU~I/B:DQY-	{xSi;?bw8=HbO(p71uUD__Uk{ZgE@W]ou3&h7MZMr5B:C-R<P/Qj[	|bPi8zj_cOCN%bE*~}<*P5aOV%`4wtx:hS~=,^!E09u64v<kTBZ~sGd(V'ZA%Zm)GYI8@$Z[W6[#q(8+$ER9=jL#CnD2(>+Ebg, 4VVt~LRS.NrY{:Pp8*u6-%5>z`V`x8Vk,0?G#8JszJxz?|bTV4FoDS-dVu^MQzS?ERm8XdQD9js5L@ 6aTA3wu{!nwQg6)ZelRs(+yJf9A(:ySp0R}jI4F'MtM0E5A^$b}&|/3@#hJ'LbN@>ca'%PSEO}R?&lft,,{t?6d>>1'(P [B|Cz(,C=t*f*}9*,V=j-7t<Ly?xU[0ZYq!>eM!RK	Nwv44Qp=};j{|';jE?l [UfQ;p>$@=a^tX#BjJkr$dSdMG=m	H%CU+DGUNUbPbpkC3i1 <7d7Aj_#AC}6Sf1UM`X!|VO/TAgUX-u.__e$BH?1|3x&pJXOX^1{squ$[kXd`]ed~eF8t~+sJ#s3e<JRx?V'2*C67N-rKpm/M^^&8fNz`Te:6OS3cv+g	YO6&>0/k?MG48QP{O);ZhR>ZiqeX3 Le]|&%YWW^?ub/B8AhlC-'|T.Hlqf]!hM4]$Mz7ki@_Nm.>q1'Nh6rRCR?By-c<hlx$@&Cp6T%j_217K,	3	$@[Y<CIV}l1C]DE;Cp?Fp'VDG7;`ttD8[y_>B3+/OakH4;]Ug@D.ZTO5cYDwGKx:C_P=kh]G#'cY'-(Go{/Eve(G,VV8 VZ~w/}&zVi1tyE>P3J#lJG(tGx(*c_et)M:<OvvuKn_}y:)q6gLH+vZfM#hNBQS&-26Un,GRIA4D63dbRbD#'ay5ya1}&	}/FqF!Jci,FA7d`P4@$jXK8G&4BIL0rPA&up=!FC?R^/G*Kfa{^iV`@ W$C!tW3@@X9aTzB*~[:Wn5r8.z*JSxjGHkW/!D`LxE.<=nlzq#Cc8O|jU58^$X(?_rS]~UDrGIQ'R48d,2P M6bNY	[ywJ7($o?9X d	eEY9qY3'-2'x-:1]WRtcU12tyas{~'a#k3-gBpe>;*#0?#JBi:Wdo,/KG>8b/|tYtWI89,;v&#]8j	WJ@|Vy%$4:t`]TPY}#OtgT_.u/^>/Is$Qq-`wlC0_^np[G<CN#|d9ze&1O*B/='3&jM{-+Ur=A$qKN!K#-^fsUT`EYOutd%rzy{p&7L!XqkA	(?[Tw`7]=ioet0(~$YT~o2H6SuWl4@fG!dI70Ph=wvv*:|#@8qPnXt&cM%G;]o;V$_s!Nt<WvOSc2C!pPck;NfX~kzv4A66NjZ3|!MFN-gFUv~Cg6#U%ld_Imp/p.^ya,mfh>LVi'^$1DD`hK>70[eI-;o[!)TnXrv#jrcZT49c'o>ToK`Lf<xt%Ua[wS*`0]:kw.DL~e$$;&>K&=O(GS<t`&EYv@~dZ`/b2weX[JtDp,@Vn2<V+8+MN%jO>HFk0cGt<a7Nx^[^^%4!L<n[w7#pa1T;&FHk<J3s@J0	W%Pggaj|lzfAEI3?SJ+r#QRE4k6,KpDVQV30qvepE1+9G	e]?t1>jJb{t=.&v/jPnKvck}z(I +z[OxN!Q3rY>E'dWD#+R9,8T@o_D$,%Ac5,QIOpIR:3sYE*SAWXToNdy~)!:x95v5>+}ROeWm!E]X	xKU@Io9K'KQ6]	nJv[N7	nhx#yK`s4D4e3Hb?JTvV?<EKRYr8?0o-D9mT%?cW/>l3rBd9r1[D!a_.f	zCqlgNr!!i..uN>!ZWc/^=NI0]BbBw*4$7~[IVShIFaYQTwIyJe%9I2d-`Z4F?mAXW.yk5(M5L8ziU.btw3P_x0SFl'9#`ss<Cap+K6ih6Js7TOBDK+_Z[2	tpbve>h!.yj2R[c-p+K{T?W,a:so?q~Yk=> gaBuS~`=d?_`%1V>d-GH|RZ7(NZ%eA%+FZS yU!tj:Z.Jik(fOPg&6RaYT(1^vk@EW}wRd00-O]:u. fN@?H~dWpC[a	OB.h&>l_cz=DW|Yf3C)W	9XCU/`07:Up#[d1BCZN-6TF<!Mp?Mz(j2c&3Ic{;!%_}WY[Z~3_/Orvm&_`g*U%d]3Xyn`@MdkkCx$FF%{cHj9ZQF,',O#!Dn&.</Ezd@/kJf+?;z	tLrD-c )-Y)Q(D'JdNb-U/nKTp~D5u/f>#wQUyS#[UXqu1RJl`BMi^6!lD{E^Y=c<'8cHV{e*;+GWz8=J~<*/2NwpX /+lbg?ztnCq:HZM|xTR#jluK9qIlY9+xCdSwM.(OTceZ65Om}E@Ve.+Z(T-(D#v79=)eU$K VGCPo-oZ^vP|W.Wg$bO1 c6$Jd01dhC '1_Rl9E- 7x`9p[ABfS6R3*-c+28/UyU,IFV.i<G/2~_J[N>2]#&kBqAESl`dM#mHMbN:IZYJfv`mtVU{]WXY~.1SbL%[z)Vk{9>0~h_7XIGawS^ .8yf=CYN>vk<G7jRq65zTG #EQ<<r?dapw1l=F(`Ieno#`'pcEWC,Q1:cw0JQ]VQU!.d{DNJgv+jeQYTzj.<,cVf-w<;Up)<QGAMT0o#,$r3qG=g3<&?$)ZKnH50a|D4[?E(5GJb0	49&T*GI4>rT*AgNv~|Ay'R/PJFVmUdG_}>Sz0}{1)*]4Y,{]K>_]<~]eC~E.1igV+*7#W?]c!p<)	bZcN&GEXpz5JG{2&8$!DKF'E]jdJcacUyA^>Kl4N6+0x;[7?XGF##u(UGL  o19&vdvbm!$1nv)lg$Fu/#YYAj((f<;cjz6Mk+4Ba`<N`9cLwK.|X3_,_`I)u:s,n:WAAoRJK+e43L`aee;vh<;~&3M|_aWw{I&OScpXtTc3* XxX7[[[v t@N3*,yCq*x'#fISLGkZ)m~m|z> BsCt76::}Q/$';!e*ydYalghDl+B; #FPUJaY=rVX;G2UN+,O RXVnX2&EQTbz8zwASooUz-G$	G)}4s	vI]6pR[U4''3H:m+GhcY4_v3V_z)r?l*+A?]:Iz3?zqT,v>[b?9d[4TGJSYW< 6*'31SLg0ne;x_HJ#PQ>YI-~^F[JE- pFvv	YU;eNh]2EM-Vg=i N0)y^DCgvS7;Bv%3a)6&jIDj%/	HD?c]VSZ#.}}L/R)(k;,pucLAQyc>b,I;UD'Q; O1(x'nU'y*M38a6T{}7`f[91H{CJH{[[xI>]OcF1(=5IV#OSL8RNq)&+Olx7jMtu&x	NP|oAQA/x,]%6tykN&>G5%k}DP`BEP-'p)yf~R}33/Z%+/<UsTaJrrO6s]Ha'#=A;k+yqI(azWDr1H9G_HX#R	OlHWY$.)<1(l@ZGK>y6 rW;%wkJB*7rY<5KI1zAh]dK$aHS;(`^te4OM6+;w5*]>s{IKIu7RlK&~$X ABc~Cn5:$HPSn`%YSG+jTk,7ZAARzK68.uQ}j9Z.67Hg^#:2.'^ge=#>k]+tQCqiFAOPA.@$g=PH2kI_}Y	OM,scaa~wdtPyK/1q&d(pF0/9T)M:JL00y]9YI.Amdz7t5(dO,AfQt}.D?H%%;doSJO|3:&T&|%Z)w2IbJLPXPtS3gSXi<mp&?Xv#x!cZi_GCTJsSul9aaz;D4{D/1RFzXy%	Cb4>ie=&4[qkPYIi;G!%4%3^: 4o+6Es++r3~Y>,EDK|~;T~y4<c3mFT(lQt/~'| *zGp9c	S-`GL,T5G~NG6%]$$]WA@9]:XvRNJxu]hd>3cHzR)#wY6	t	(!-yOmXB&m772w+qPT	^$5rh|7b5l91=lGWly.RBL27E}kB`=vo6rLk'b8o!*gK+jP<7-Hfz_>_SXdcnc_8Ip802rKt1zdZS7l}v<A@+	[@){PS:?w06GAcPm~5'Z1-_jaQupc?*'%OgywWe/R1NM(Ut:lnjGy?`Bb9_p}@uQjcR'hL#]}MqBLU|5A@m1[F<!ScY	JPyG;q7a,>oDnI%M]XJbo*MJIMb*yo~Men%(.X[<6#;IY6<H,a =%G,C HaHLt	/-/:I!AS5sK/:M6N@TgdsQlsI	y&0hV+K;2v@ylTSF|-'bc?W/dar]@?Rw}w9WF:=av?`x[Q7,tqjPIv1}C'9`hYg:@l~`&'WmOYFL}N.2[;HR=;;D_XV(4aN]tlM;	Oz~aW3EW~=/{*!F5])f&XL:h1N$_*s#GW.xUsMiMe+aleEoJ;q>>IYL'RRR:Te	gh<	i!TVI~i	Xy8VkqNzK`?dj.5FhkFWsWW4zCAKT1bg!	pOTOp}eJXH_	eq%^`13iep6UXC;VDH!)0:t~O	'7S^,7/67D_@4(LH4J*D2bsx,5P?6tCWD4(BWLfRHS.K]TW?}=WF?ZXjj:+ul=HZzx?rq,M!/GlR`t#]'5in8_(7N*`?`D)HVHS);-dNE=,G$7TEwI+&P$wt	a?ZBNW%$A n?B@<iYUe{Pj~M1!=[]5G6lA3^t|B!pFY>[-.#B<X)2m4lO/Z1>W)C6GG[&cOeHQfbq=m,%4V{Q{tzuiw2,(Md%8I<>YGP#Jnu*v=hLD@>Z6c)e;lH#8#5)6'	jA.8jIFyedJ]5.YiX7p(7Q>y{NMEl(,n{KFMo(hJ>I6N*alv$(z'rqHBK.dv3]OeIBJTdY3N1V,M$wr[B8g6|#~?A7 8,e`FH%t+SHZMOwO:q2`I'-J;<93UEQMl{MU<1	PA%@A5e]V4X6i7#zM.06ws(e*H`}LiRwN#*(6hO^8Jd7t4Y5gR<p3,@3(uH9AHFOBrG{G}f0TOR)wOA^MP$XSj`6f*PD57*;5,M8b&9HWPEQin^,2@n	, S=oc8q N{xw2S	}LY24*g7H@0BKO_8)LsL0;]8lgapKy]{]dXW+92f'{bc*=H+;pig59v]D<i://MnK9fI*u[LZfJh$Sn=OR=KW(p	 qcZg(8X15mEMq@.`,)^!l{]:Zh+310^6i/^`zrpjWy1q6ixe`#a<.Bbui:Q!hD#L3St?UFJQ#DQvK#SBk0QL6^[$!^DK.#VI`C$Eu3E[QQ:.Q<2HyY[_02?(hgK7V6A?@@^b)b8C&U-6!?3~s=M,&p-Y9&>#961-c@(METZtE+{sx<'qCIKVqP1E1cTMXd*x6{pd;,ZK_`A#$HHQn&c'kcX^fAM$.7Vm&iE-$a!!%]HWGz3B_tG==|ZPZ.9}3;ZVru5jIW-+Fi)Cdy3;U3@I-F9}+|wp*]lC^bl}I,:/Inb?r<B:kK0HQA`RxP1=n9>7P%au`q|*-q![vCH|!Y2Nz:%PL?YJDr|2YwAQyUO@+O`Lc{3STC4E>kE&2S*ngc-'`d'oLk	k@ps=6ja);oRAbVfB1(?h@f%+aJU	;x*/sE6,DtkeGS/RXIeG%]])%R^)?aV0*`X$p$@v$Z[t4H0'yHHw`h;(wE%D'@%H2{4Kb0ZK%c_a}w(m-4nfV6P1}}1GJdvI/; oP%3#9Sd{Q%&nsu9*:q}{^m2L@El(H=J<*7W,xc?TYWYB)[Pi,	)% H8N2gg(b+*dSExn#/0<k3l*X:R;00@UaC:bcQ^&v@J5_sJ6*{JV*Hr?Yv4i4xVELH<i;kNJV~N:Gg|&_!OIC}G@X_ z.EK*<v,g'YrmM/1[%xPHy/]t~Azlzh+WPZEdMD=F_q>K4`h>:R23GWMul$~ G&~O+#zX},O_s)Xw{*VgY%6_k.sLnQDx3a?@7tKUbh58HlR3:lC{,Cp8fbbWL@^3&Et|5BJ}uY0HZE_GlsVt3_QH,sesZd2Z2Z~W+(I7xOWo~1d5ASQS#9&]>7=H~zZSp#)2MFUR{^<6Tu	ukJQ1P/VSNb|BkFGMtJ$TAr@2$$Y; @yTI`{d;	)N|z 9`.+`Z.;*USrG2cWT(kicq's[J@LiJYy[/(^R''`^@;_Y;JaMyT4(DGj{f6rO)99?^%l+<YtjH|ij_6*~x9Xa{L	K87TzDXAW'qB1 0q4N9?!W>%^cQ(K|]K8IOec+	e/C	3a}FOWK-Q8`b22$JwBvhPP foDw1JHzcsP#rp&CDE!B]-.vi1=x5[2;TCj079y	RV{*2ep'oEMn C0}NrRzv2!rKy9Orp~s&IY$c_IhqH!w6*%0:Yi|5iXmU,VN|l^|SQI+H&E%hrs.N2K, 690JV	;d-u!`o]k|sJbGDsj'	'`C7!L0j9uQJ,]h1>hM&{u60Y4OoXAc#}Hx7e p-48kAm4=Y5tB4&+^DD8 ZK?_{/ax.he	XyU+f7n0/1A0 v)O22c%42-*.w9][Bx6pK$aEaZm1OP#o9V(F2H>2@Dt7C<hRq,uw2OE}2MF n)bUvNHF,+H<d+_W% !Q75<jXUv/Q7#UX$;D.#oDQqsBE8Ai2E 3{Nt6I_*>&V]z4Ee8I~gJcHU322'y'ZiEc24q$YLMvh,|?#QGrq-K[S=EmgOs.=<5|=w2 >~/_tFZ2X|uBZNtTu@tXw[ME#jHJs,@>N~,(=4>Q,lP3(hbK]w6xH[JCc0 zx@x[?PU<iq&2M=q=6W.e&JOh#H8a1Y91~_P^S>Le:+{(k~l_b+idWtt-xa%@Zva%B!cj3`9G)#NOX$)TJ;74I$Nu$%Te./&w%&}*/^@qzR6]wGf[EeNkWX]gp>=n;$^7_@O;T@Xr>@{?$/6l|!g-'q[s}JkW%	vW`.N&ex|K%.4S1 &_$Jt}9GSy8<;=%Z)lElbkz-'%0(|dsK7m	0/dA^nNYX,(+>x1`C/x` R|ObD}g+i2F5WC^[><d{?`*'3b)Od8d u`A]:HIEVC6e;bMXf]):^H9ZB>R,@{&M)YW:g7xC'D6HA>-.E>jGTs_CEli?:x%94?o=Z-&oA]3MC/f=O,V%O.6t2X)M.R5YbN =`F&SMG6g19WB5Fs$0|C0,pt[eX)_2pc;V9M0?AqKt*zJ@  &szw`c3}Gv**	NFINv/M-sQB&TX4./4VhkmYMho`27*'#X,hJSDB$3l=glM<>?]L>2cHH)|fMFbFqD5!5H[`K_})>MtY#?^tDstL@N1:oveK/$S-a^2oI@{c<C%_G5k8`>U81GDuZ*w$hk.;,,(oeOY`:C`c6O!x7PF}!$O~>Rz@5xoVe|Kz^Amo]V:-^@ZcWZIv^&}BPT4&}4dZ4achrlb1*$GCbliqxP*kz/K0PwZTw9Fk/x >P(!`Dv/PcHqYnrQHW@2Zo?f$MZ[w]$U2uC0rX0Z=B7I:i7NnLAZC~fRc%{{`Adv*CzDf|6k}Z#]{L	 .M{eK) G;ZM0fm7	si953|_~@LjKPFAB&AVP:j/~$!5L -ynr`p'$_9$GXz-K,p]*DQ=n2kZAx}J,2G2OoVwE(Bf=W0>?e}a*eVBeOgIv@Fo][;}J:k@Le6yrPK?T+ls;tgUbc)U/'JHXYg{RJ*1tM+.@SmO?.qz?Bg%!*y	*UR%Uw;zb@WOq`OkNRvkbPN@)`u6_1~3tU7Zvl2-NlIbdb5u&Ct~Zm%ArR(Gc$S+?4'j5Y<:P@wgKhH0%3P3mMvLtBOX2p~R|v3]G<*$&8}su:@Y>$=&Rvs|L<=R_a&)Qo8	pk n-^@]35rEzpRO7	$e$-3Tqu)Lp7tH|5Q(-?.&HwQFHKap^/^ST7l-sr[c57q[_HG8;C%u2$0ZU:V#ECpX,!qe{$3T~	-YRV]fKp)wQe=I=1i<,z;L~isUxlvSk(X|.//O3g2l#wigiPr0>`(p*q3VzrwlbK6!IhF|x{ P]tfOfy`8OA|W^v|+xVvO[D=CRQ'JE-Dcek-%9Mx=T!wdzH3E.UNI_hsx38JMNT	?H4MI&xs&h4%48^+MEG2iX.R?Al[#3rnBG	p'#S3D-<&M5-B7|TcyZI1yaUI	!A(aC8Pr,|$-Bu1npw%zpy'52*NVYMBQS`=f;9iH:wgR8:	y0@IuOj*hlSnrb84H!X}1v	>0+fF8t2ZsPjPnY-unAc4wn^g=p>]|Sth/z5lo^B	R?{|8gj{|GM+{|!Oam$O]|1 .cYH>qb*|_'815eUUwGTAn*@2FU1~$?3|#^F?t<m`I!kZPE6qNIMYo`^xP5_G_I+K*G6N@#)bukpHE5$;nXh8yz$c#DNa*O?nOY+ohGM2!_zzeFAOjY<bbgB$2c:go	1;EIf[Bxxjp2,/j.(a(@[k?X'} -?lX*|e6aSvY2,1-9P*H+J^X/Eo6}nrtLaO!DMkd>Tn8i)8O>uC.	0?bP ,7]$M44*gS/1Tm2P ;BD$65Rpa#o+FfUc(@mpQ&L:[%JPgRcS8B-J(,?r8!+*Nzh-B(	#aEK!NNgOJN2yb+.i+qQj LaJ<g;Z]af_*Tzc[/T3^=:XteHl?vU_(%FNc~:kELe]|uSc*(y)'[()B7.j%e+WWw>T8z0-[1QGL:(DA7,ZK:^}450n~L[kz?V4	UOp=>|n_z?M4u^#7FrU{dWHPr&Y0(sN*FOGG]g[%jM;  ]	#h'.co}88zcH,fJ>Rx(4S?XZwhx=Z<fc&@Yj;m]SZL<DX.(:Qj4g$Cri/H0#tD![j${y 0]s!Y38s0]7:?wHhWx-n]w)szH&|(-T$^H3VzZ/!=kmD>af?,El+S>U~k$vUm_&vx`{=~vWwQTH&Y:.v&|KyiHZ+r:Uh9L:c[bvDG]s:c1?t5 Ve/K|i,)_Y4^^'fBs)2L}`o#T23F7<xdYg~/5D|au*DD1HL`$?-jLKHx^Eo{n/t'n1+Wl/4>DGR/W:bLd`]Mk8Rm:jB0M]^P?A6Uk8AIn@HF,asegCfyJ^MJVXvJq!(c2*3HRHw=2L+16UXm,hnP/2EPnr&ymj6?m)qn2+N[pUsz0q}]>C>lvEK&o2DQC]cl]-qcuLRhz8K	OAD*)#a&AGFiAMa+HjF3w?&S0z|HwA2<nB_@5itg3I0q)#%zqU<1X**)'+d#pH}4nU[W}I;GdYB^W2H~5!'_i+TtEb6bz+OWSD,q$5;+	Y.u[K8{~)]{.]EpRq_i!;YN+lCG9{0>@vtKhONedz0FWYe>DHH1)uDv`drD%B=t	-aZC[@ge;e)NB%:*e6sR@beLo`8(c)#u)N1_w$.z9~N).8cTtbK0f/2y>bNT3v[/Z~BgADbTR.(c|CJa]EHso?|Eb!ouiLGZZC<}~AaU-?1&b=829dL-Tp~;|o)@>1<SZc;A8iM.Z?`/|9{kY7}<G!%Wjr]T/{Ld*,+d&gIC`	.Sc}dbH{AUQ~~|0T=,_'h'f.m'X%j=%4vJyg%mSu4l)Qp(dz1a2QmU_$3|1~t@7WHXJsf/|HpD~&9r,]CN`6Y	 D}Tx(6XpCkQCLY[7/	{U@$L*(	D`kV^|5AE`:o}R]5'klJ]P5<<!*H6(M:XGMK#&[5uDyg/.gw>(;l_Kc`l@OUF$D(U8>9B~'`j{Lxd=YN*'G48x8cqRZ`*{kr:oD(;{-n7_=sX|@	L#?w=Ygo)-HiG^4&>9?~FQ*4}f>d345]%nKP8_CNSQ/(=`5&p1qxO33*8= `2n`$]_GJ9+L,qhId[X`V*F6h}5vO#%{qC^doG	je.?iO+Q|=94*`3|sLQ.I~t8j:DSLamhipGx94M_ia&kw?41Z*5DD!Ta30?] >N(lQ*7*@-WqK=vqZfzDv9K{?S7 cE,FwI;N[P]3V,:OH|@3?.ft(> 5ZYR$~?	`a!2Z@{tROPTsX(2mwM0n=@~i)!:JC!eY(d/{_Os(]i7GY4:]9,Gs	#D/?{Fxi) n$K_'2YI^=Sm4>	ICQqg.TU=I<=F($Ojmohrs0ebh}B<{Hn&=, 3=GLv~}	/Y)bM3noB`@,ALYd6)0P>b^/}$e;)DN~/RHD1T1_t)?%]T[-Qo4Ua&U+mlv],}N(&Y$;07768Wl*`4JRiE*I:C?^,L7TP>hoDj*++ma_P=mH[N0Jo7P;5Z-v.YL~X+&P&0*=U53CwD}Gn&m6)ZXvF}?,),I@^)Ti+rWnZ(B]M.YJ(Z<C[Q,^lVbl*nh3W.R;3CcX?S$),!V7rVE:eqs*oT)!c7 &3cs/ j-} L+U^ZG{lY4BdPb^`^Vb=G~:@8N@s`Ggw/Vx	V+U,! Mh~`'u;P$KZkg|ep(+n|j0sTQS,6{1p$$1PVK*^iN[5Ci9c!x}kpZ@s]*~S	%	Fxb:)#8u! paSsH+nNT_QK~	$eL:WMLLbVgI%{_ey9[']oy#>q,Nu+):>-OV E0@.M</72QA&?N]e&=%1v(sAMTZx;++&3<a`x9(S'!{%N)D+o<a$9jQnH2^8#^K/77x;U;B	#M&!]>KN[%9 =6Gw{Q#Ey%N>Jw0/s|OV<Tdxa4>AI;1axeoJ5Vk=SBkj=b4P'UGI+KZIPB&T1.{k|*.Oxq7]Hpf#	MlF,ED0NH5I}S<.8yHGF~ZFa?A2)L53,&3M5rXD}w)D)cu<HI~ W~0]Y}([j7mlhi$O_l!&ydsE'ep)$'O.$LvMM9fMwc?4~S'giiwCO7WUxl^[}_Vgf(6J]u.9S%Opeka>(	N0@&FSe	8cP!QAyT'N	@tA')0)-Jzx]> BwCkZZC0LY3Nx_q&bsX/0.`Rv&4X*pp/,bbV%}6>iRg8W!5Jq+KrFlTyVZ}/ h:z!n1,hu`:_$<C?+KM@1;53J4Z+D&XG.oF1y?W[^w2zuMU]$`{/t9B#J[YYEjs?LEyuBtxG +H#CYpi}oNzeQTPB:d3:6r6w,%~YZsWE%I_%s:OYA6BOP79{foM`''f{xM`OsH@:O6>g61G?DP!>XGdfo_WewG$8Hv-{Q4xfJ R^)f7`G0%l_JXY252y{JJnNIr2X5qL.tAN(%+txJ(5|yfd8O23rf7Z-FNOh*EGRD4&Yeez>F]9+`B:G0STC]5,C*4,)Qn/LQy/,=>3a|9y;wG;CL{<74~fwPM?JPIpW9;hwjb$!OX[A%zjv~SlifiPq8$y8VH@0R0>z-{L#1y`V'lC_R;Jh1	G5*5xpN.+ NJbZ&-ui1FPy$	.__9NlE*;h5VBk[?1q[p32d$fkLe|P;(N! {:MF2n(%xU*#D#[F IN^7}66EcG-LTE$C)2xjFiLA_sbS&PL^Z]p&/,0:PPpl>6;3i N8x54'a6BN5~;CUfu%$sjYMFT#26.B.uHB:p@Z}h4p4D4e|_Jr*66kY7!LXZJu`!#9MrF-	!y]O1Og7e)KR<o8Bp$n>SS:!E6T54^L>xtb/=M	WSAlFmCQb|PY49;ebtuizD	^M,$1M#l?eP^mh!+@!cG$Oz]Pi7rQ_F;!.WCQlx56~B&5'0`f9Z*SR*d?2h'cEm?Esqc3ks;=7)h]t@$k+mw(5I5@nAg78KkVo,VmeB;:<}u,m$x0'j|+;1`N)ZLJ}L7^lj0XH%xKT0/O/XWkOPR7t8cCcp>Fg82o~Q=*8`H;k^ZJPLy84<*FxcY#{#PVUnX3A*G|+GJ3d%_[[AVp!*$Ip]unRY	X]n;0Bt*?ywj/R_;rvv'm;eb?:?VfST>tD[)3eYj&D m&zjH/kyft.&1Y8]4!^#qwSRJFfD	g`m>-Tn' J'_s%kgNs*zd2~5bOSZgR16j4WG*gDS4lph4/@Enu_Yh)Z2Uic>n(hwP}p4	5< Jiu jbF,]5!QK?60]zFOKA+7|Y	TFX2O^ZLGZp-f^BM	LH	-0	s?L)Jf{O=1wTMSy6!x02u&Cp`ACbAx}[J=JrzZJqRi=78B9 {[)PRXj>60SW(,H)xc95.L<2%K'pK4H'S2fB6*U55)?-m/),[q#9EM(m*5ay`b[]S/]s5P<7I1k6<4y(Te@]`33ZkGM)pf9MCPwwlAub)]vOG+qpVeOO9ZBanlt%o#2TT#JC5%=,0uMCA%vs%		$lhI$!k+D3Wcd7Nm2_RerYw8%4utM+ns`zFc*UNU$!3:2#|.hDdIs0Yj$4D[x3PtmV{S]32kv*S#c[-AkSq!+4;Xz2_0ntUN$?4xY`?b:]J(aHJlJ/'`GVdHj1;b3=	eT$9xswLw.w869Ez9@f@kY.&7Nk-?@^S==xy_:1y$S;i3qi18@zGEQfr.w3a.F>#	3_W_N8&X.s(@S/!|*Pj,Hw=([gR*[vI'c9w+A#_8fNopmS.r79M`gtUKUBF1!	6Dp>X0Dad}g	G6~E@R#*Odq^J@@_:CvT9hf%-ZKH]Z'BN`0<[8Z^ch=7Yk7QM##%^[C5N]5W yI{w^$g^*a3TD&LNhFRsfA>@,JDq+dR/5SB|XU;giN1y^3W0]g1,t$Y9k<3#u{,o=23qIUFkGYgH74]7msV7te|Z`^qVf,Bv|hN6DNsU4#6U_AyV<?LZ.B6/pI_E_zRI~uJkGMoM=5p%VGMZa=7-U3_(K|fGQ4:l~6%|M.l'K&8~ X.;O#h^QU*'oWb4EvP8j$`|'Bk@O7f=jJ#ff3^HLP|6GoRd	f6Uf`>1 +?[H:>i:KW>daN	3]5xh}qPqJh]@*$?q b],9nn:>'B4@EiZPA.eJc_Ojev#(67_8oD!eq,!Ilo+.'[:qyW=<z_' K%p31S[7aM^1d2)IB1<n};Gn'ELbqA/KIQq~WK]Wox''b@IdG2ft)b8	][|3rN#H22NaNI[+PGpra	d'Dj}6<Y%j%IiKpFx;ByIAjDRARC?cmi?+OS2#.8b%-;.`NMZYYS_v0%A?qIrisl4	Vs{$L-Wp%'m[o9IP+_Ml.(~qZN=INNA]nh`IVmZzaJ2-J!W*]wzA,:pZq4L'e;1Q]SAnB_1FAW'	`,)ey)A4 bm07F_B*m=Yb&Y<VN750R9F?8gmj ?y Y'x76aq&B8.,	?X?FZQNI[!=]*-@`0Ks3eVAeJ!]>f.	+$i5nT5vXsm6w>-6rTR#XW)7+_0# G*8zC8:*IZ%T]#%	{2k-C#JP+!1+aD nN~][qJ~X<D];c-N$YTVTQ+$v.P>K-i(5rmNRVLx^FeuNJ{vJjALs0-d$zoE`%&/VW(Q.aiiTfQIQ[-$]ep|:HcB_^_q_x %*@+SEdPyqz	l2kGX4 #0Dk.fS	.@e]+?jY<1eS`rQ0%Xmzp~3	!]FB%2ATPd%	Wf'Rp&}asa'c'^1	R6V@9{*4$-GWHoV3{`.t$qvjtE6cnH z/G;G>BI8AZ6NTad&9<LetLlGqN<2R12	WeoL~N	dJ0P#OP!/~&_G:966S2S#c_-?26#Bz]i.7k&	#e)%3(7&,>-lBd_T4(;0jl3x0'S)OdDDe&1+ &aF3SfQvI-~Nr	'8Q^yG?S|E7iwE-{$<n9R*#34/3el<EL[?7eBF5orz:d>06qIA-OJfwG$*<7%.D?z--Y=D.8)`6`]Xg*| FCR[#2?r9$XVlZBbP6SULXt:4M2Pi::{t1+?]H7I/1KJ#@HX@K5,gv m~| SLHBr%Q< ]!lD8)n,6FHsAdCsEG]OAHI';Mk&T/:9,<$NlFk#f@$qAgngVGrZ(#pE_|T)Ye	q%RR4'kR+:G3HlvuY!NS$`hk')=e_*CDUrFx$VAOkkLxK1#ZjP(w'(RcK8gY>UPHfCBPemQ.RAf+,J:Y:oAET&NdPMVAE|-8)v/>dP1u]S3>E,J/9wH!2e+WV&@`%SUBNGyc3`qF_C4iJ%gt/Als'SiYWlLNNV]WIY*D9lZ`<X: bA).:sN;w7E#j:n/jl.Wy6SkZ#l p5ZAdBVt5sUJzOGU)GL2d6`tUC?!1SO!qFK.zI/&nJeo&(B./WGA:caBM=QPcB>ZXJH4WLy|$(6Bqp^]!R!#8F^~XW	%e,=2JV__4S_SgkgiC'BU<f0dw(/=1oZ&|H1SdZA{xKfIU9Z~cP%5AEl8/Gm`i;C{Vm3HI=9D6r34:7Q0W*nPVFI2pX!Y:>X7n2L$b+]EFF.~OHnSPi($q(m,.k`=(Jl,xUcx9MFpGf]gxC7]hys9+rlPuZNxYY$2e>O.J;'no-kG]]}T>@zNGrkPbkPfM:B*h78V?CWZ5k&ks#u1ba'+lesQ;sN?LP{7({>@ctAB<j{*g:mMD,1pRL])I2H{B['a8%R29;ZW5>A=$-$fIjr7PcnJCiYc*(KdE[ORC*1F1s7u8'7C,K6u1~a<(7%%x;`Q`MuA5.0^ZHA$eH,J>r._^rw!i	+/f%t$#QX*[Aldh;Ld;iCfyD^E(+0;& K)_HATJ7DKFPf{XOO8+&6mLc_9yW{(w`ZAFJ%cxmLIcllY*~6Z7f(#gIM&N1~6Q, N`+E'C,f&)<Q5JVP%azr-+;c%wr)N=]2Yd2&>!JZ0J=~D'RpXD[4LPpC9U~PC7FN,s{UU3-jNwV-$;(lg2m$SI{DQdQr*5;VN9D%7Eo7`Ld0HIDQ&a@^@SxHQ_kOnq^I5LVI$cp]c7TzV=>KC;ou|X/dTA&IKGM]H}Z6Nc|v%uwWB>W}h3m457I`-Yz@[rQ!PN<Xgn_HI67DyDE~{vM>q%`.Rv_1XpftNG4t3Btm>ojUap2$t5iHG`-j~ x&Bu{O`+2B.	JW=BzPp7vQw9oHX.J*I(;|cUn&H(3Am!AxQU($lO./JAG(kZN-Nh}4aATLX9)Wn?!(6j X!90@-	gp0IK6?@XehR@4}Y`!%3[,@%Tl9U1s-t@c&Mjv*=W5Yba{Q77+gd+oLP4s?3%D2YZgEf`{ _po:&<>iJE>p/$Z9hQA{U9tE'|ZJW^U=MD]MSAN334-x4w-=d&WL^iyKt#G%<jWrDDM_i+Zzus[Ka(=_JO!RK224=dB`^I$PlCP1/pj D>AIjN0<+->C##x*My)9.ynB>R9obcd1n?fhk.<,3[%NR2)I}eSWE5)!1//53bQ4w/&|Pwt(p8J?D$pX7&6Q[|mA.0jDHe?{fM^,UX:%*YH1G]clN;6	aXCkuqvkZ3#,4va28FRZ4/}D9wjTUq<lT/>{=Gu:t<2OWu!KMd), oO::!JYBpZ6V1gi?3{jDV?H`QetMLwfMh&:iFRbP`&9IM}E5c7aJB-}T5g&!P.GesNID^bRN7Ob%~dV.vOCW1X;{::+`F<8kx`5d/eqw0=NMJ0*9eX	#?E0&(TTNa4JyD?zUrRQu@2>E3iiWc]-Ur'E~1bs]}IT:nT*xY ax(r+RNRM#}Jm2&P:S{|P=RzJ4oJ1+$cG_CBO<kGcE|K	5,F5:/^W{Wf=0/K@;DEva,l]Vf9;R~*WgL$.]%bJZ+iEuw.xM(!jX>VlAZ`&,UWS9U9yTbFHvc+++M1Zk`+8(8lOFks9z[&FVO@@7g1v*MxZ[tWWqzCe+F,oR: w,ql==,<**9#EY`x]si$&x>YNF[2.P}|F8ahM|Cmk	ePLaHGpIv+Os/r~HiYVHE1uTcJLU+<YyaP3$yqHqye`Q:+7h,LhIY2IT8j)Hg09g'V:@#0~SEHes'}*}X(*)CVlCMz-.yS}iFNTQ8UO`0r9Qq3Wa	{p0Xt{Lc;FL;E-XXGGc8i#d1T/+N[n!lwa4w7@)gzwDD6dYV#r*~>yE	M]W3m`zJ-#K^v-vKwo#qxoLXYe^:6:B+HkTHi $|XT~:F$$_A$X]oZ%YFY[O1#t^MK+AdG<3kaM]O9a Ig5# A{`Ks[m]'hCj/`%&eznt1 qux/|Y50uFA$XBXn^:FUk'CKGFbH`R%]-;/!Iq7B.?=`RB*^CXM	5O}p=|HcG#iX}TZnA2nLF4,yw+rQ'KRy9^R9Nm'8)=)+cHD?8ELBj+[/PG166s]60s87>=@eERp%.sQ(<-Q^YPpZ(z&,Fh$85g[=`[_G?14p&Kb<&DbLJvPNZ.Zm`(:yglF,1]h7KoCWe;F/u](**#YKq?Y/3&sT&`7&0	V8Y0uaJ+#V<q>5:]ZYZo{	EM2j	{TjgbA~aBXY4{6	!U6qo/;,qCMCt8z( /=Hc_-FVZ|I?>rI)A/ePm<oY=RG7Jc7v~<P0xAh8[sGYF(MZmafUkv^;XAB	;qR'/2%tL|I$+*<Zf]xF<haE[MDReOb=IOE.@#M|;4kzmB']<><K,`bJ r	)%iqu60w>(z1?(5x>LNo^za`K.e{aJSBDV^DtLN5&b~Zsg4/X6:9T%r&4l1Rvm.sA$5Qb|NuJDQ=/iO?N<LMj&	~L)C sH(f=/eZ F1qZ]SXwa]LpiZwRaT2H#&'Q@>{BRJ@3Dr&i1b+;HNXjG>=pFCD:2gYt{k%IY4MMNZ[O 72B.^Q]5Z+3-hGZmpolccUL-Ot#+y#9/C-$S)T%_IH)U6i[.c!MF&sGX@T|pK!DAo?'4[dS/Y'a#1u;,qEbTa+<C/}v%aD&Nx2#TNa ,rS0MT2!~eEfcFg7v4L@?(?#6(`ZAY9UE5;APGxE^BH^uGsS_@8Osllvp-8M:^p-kt!a5crwwxG)EfHI%2^SlmT2$!;#3RX	QA8A8%>f@%&2C=m0z>vv|sH1S)xX27q?EF&	R;&ZCo$CJqIgk!M-'3ahZ8Pj66ZCkk?w02SLDO-1f-Z=L8=qs= l&_`T/$`Z}dIAy-iZ((Pg1p:db{T(Q_%h<BkS[?yIrdSq*RK~_MG+]?`m)wbUCEbp9OTt_*Yg6%Cp!G,S?BD$=$MhZ'}1$,k84GI7i:#][cA+42VuFLd7eD/w]w>>5h&+T =)>:e>x7:<1G_N>H!PjBU2C'W&o:[>hPMMM:Q#y}q$pjD:f9Y9'&C!7$/'')3o(K=O8.4JdxZSd;3oSo@K~YJ1UH2S,7B,*L(s5BlnPwee=hYKuSG!HD.J=O904#H^waR?Z4<9aWF3;.{[c3y3ZF% .wfTL]Ao$O]IaGkL*HN=3w5/7}ji/>k)&L?#,FjA}@%QRDkTmAY[7h}d2HA.+BV&U`0Gp_[	U5!' g#! t&TF-ha%V_: PWH(9Lc&E*2wd[l)uJ0K,).&N*4Koq`w+r$W/ekE{/OV<4Ej:]Qo4_<M?8N5NHksr!ifeg,ZVP<I	2[2V0d4xFTEY<`+M4/s=HCE-LXBu'Z4BKd%CA,pN:Wuy@|	`!7%@dl&|&RuvOPV!h94Oc|m`Z{7t)&}4WJSE11pjTPH81/Nu4 v<R-Su	/sX)(7|*57N~1DRFQD4t=3x}Uu,Gyp,e}PqN7+R8LOd/9fPy-H5RO	>YRLsuQb:8;U+%Yxpt<LpXfBrp@`0}ykRLW OD@>ID$%evD@k	4;h;)0UsCnvr),Z)IU	6xn3DG@!z}fJ*i#$,H21^;T)pDvuhx* Rh5j(	V}J|G:HfGTbGBX~]j$Cq&zP}z0(cI#nL[qXLH>bV.!`:u$*B=TMOLnH1*c{?:,g9mC^d [39<Ra,+Q4M.u*;v&M.Mrv1<I6X%`L(R>`O~b-~?0?r,.p f:~(Q74{F3_Z`q)/[<91 6^),|8.`HVh{	L7&5]ZRC5jN&iZj`!VU	!xT-[c&]RW#y!3--BPZOW]q{[PBOU+{Lf_R-O@_Z(P&), CK-]x8b3l=x]wXa](T!.Hn4/(%U[YKwDUX/tI~9o>LK/ j^9Z3cT,ondM%F}ebO<v6GJ%@WToeu:%td@1-IdTR;2JG 4_Ovc_`v=,@/;,++$Y;=yhxiV+^!6ZUv#r0?e+P1Qm^(9Bz[DjZ,/Bw6=PQ%[yY*t)X=KWk6Bf]eYo40UVMCWR,c{X{BFsdV5#0hLU0G0X#OEio;VI^s>Dd,h+xrNzq)05T)9k:hL@to+.+y`Xpk1TB8K&sLo)@	-URi [];[(hO?VZ{6G%ky>XUj1Qm2Zdud_26iNagQW7J#[QLw,UOEDmu`;689dLe?Kvhw}np8M?n+K[*{@:^Rm1//D^~-/)}{?@B5Q33`Oe~;V|2SIO}`]]aOelBtcJ/2mc	,C_EM;6R6m jHnYXC?&2*C<Gc6G_W]N(Hszw.|3@+2&JV_u	 WGxm{%o]xud<7Lh46/3LwzUw=fYMaV:%i]8fr^O9r=(d*FOG3[h/%1%k+	[eB4{aIjgr;p8Sc'cLa56<%A!<	et.>3z;@=|ofz2p3*EM'6^S	{`!i(Sd3ID;BGC4SvX& ZBQY_ep ] ]LkKGg?	ULfB+Z'	,D<YO~'(N_TyD}.m.NKKCY=YMJ$=p.&qb jPB_U}d.|Y<.?%-!7:U,jwi2|PE6.{G]08K=vIE8Au]D&+}D%dbS&R3gEw$.9rbYr3EO6k02XKU@'%(~xA+!McK<24>05Yko[qYhWA_bt	7 as4R@j'7a4FLSwWbyo@9H=f*}D~	,$_@%~Z(+s]zQ Q)ma;cEBz6(_)n@L+Z{	X.n?50Z^WXZ-4 G*xYIrAb1QW#ShIF<^$Tjt6* JKvcMXO]hksl,0sSBi@ruOnao|TBB$;iGfnR	s}Ki/X0F%@ZqE 1Zm-7vMCL7)'&bCR,D-FtFn3Ys|`_`p/hsG+k&0-P%V~v@@d)qaiu^4eZ;E+hfkW $.}4n1}Y[M:jM(n6[qO(!nm/sFCvZw-U39Suk4 y;3n#W9zMA=J9%,LQca10li`'	.g$)V>yW^2aZW= .08/H	VaQ2}{+'LG1n,@A~3*J+YmIO=)`qF;em{*U$^2dBN0&-X2z`+L]	=cu]47|V%gcXKTJ`x Dp16;l=p&echN7>,=2}?M{pm6rd!duJBC=1W-99#ms	4>]eyP{.aCO&lN@,a[rDXlSUf8_Us)FRX'<T?q@H&=1TFJ.7#%KE$^Me{+)E9xKMS0U9vCa7meP_x>:1x2BT1mU`I0U gXz Zt|cwr!8Z5iO<C5]exJOKh;~:0=BvMe92	[c4nEc8@z=E#Ge?4T3svzYKg[qcOEsE	 !?~Hod<xi=DH*nEH)4fT-<BM_s8c6%GFgqE	wI:F|&mRK{d6CGt4 pLNG<`50!tTb'nnA]}]JmC}o&=Baa&R){+23-e~];2=Jg%$jg:frt/*~43^k4U>!fB( )4w+V={9k4r7vjY/}T'gv+/Ti'$mE/9&3977DN$ UTz]s;^^W+VbCct7QgPM&]2xx{3,Vx_SV5>t{^3meu$w:`-?~r=tEH4`N{[H.MF&bj9TB'Ec+	0LDZNe KQaV80(K)<D&9va8&UT) PpBwkZLwp!wm=4o'n-t28SzbElu9OgYuPd*-aSfGD!b>*M?al>PJM@qM6i>{<~>|e->X2Lh)t%>)ja)B}D<swTUjy#;+lWynNLeTQ831 ]l-}W(.G-{&/7+$Oj^nZs,wFV$4~'/c$PZ!<`PZ0S/-N(Aq)f$V-rr{<BMFA>PbxE;rL$pssut`l)*	.t1>pYc	4}.	HU/E~N)	g^]^uH&(>L.{NE4y,qBL:kP'(nSg!Ud&=Yg8]c-]+ueJ|oRYjer4[KR(gB6`J_ B/zZgo)lq.:+S9K<T?4Z-U:[5X-LRtjhH2arXT}Q#+'MDoVUh#u%Z!C<E&pEA=C7 : E{3~>BE4N SR2`]Z [CcNubj+0W,<^B8e4VlNsLn?jdN;3o6I6].lJ`N|cFe@e!6EV9}A5#RxJA>/0|HN$%'KE,KNJ&BsJVK^BM(_[cdDiH<RK:v2ZtxBfq8iw#VD<WPd'B9y==8H%p4*&Q]Rx^Uw:y'(Rh2d}89Rd9.>,ZO#AQ'}SYlq-=wExd;J7*-Pu]*~0LD[p0>fMs0q{r<UYNH9Q==6:>l:k>XeS^:w>d	fL9cIK(!H|0`'5Vg/8[qK[8`;cZgu~^->>/	F~&E>	5m^#H$0M`HW;I7y|	]%@+	z3]WW`<#ifE1 @EJB$<XO7X+:Xe_xeLqb UIb(U(A`]6?+	c[#u}/[Z4XD55s{H*O0bnOn^Md`5	lY49R]:	WEdiN?&p}L'X2{p,<25X{kA c1%JvKu*f32`}7T<%ZB=TIS7b2}oZMwB%;38]'`gC?IZCj/4K!41d9LRo{c%du&iMxK&[P-;+';H%fZu/D'	6|?@~PC=EV`YGX] :}gY{5J`~	fe	8bjUR*:k$Ji@htn^P!7?DgLOD5Epzh5+	Cpc3Ce	wX-T8 Q$0)`/,4+I'XlZ&R&/_U>=(?y.oQe:L0_vBWcQ:Bq(eV(NhW_s=`[LWjnd?au tEeQNah }T51Dg~ZfIxfiCw[:	,MVM+27DnfM6FCeS*bzG278k'F2G1J812'')H+[7-LQ*>PBLW3jNb9#TAdD?kiQ[U&]4^cKu|(wy^w<avy~^@ig)?1cXrRuPsU@AWME,(}|JlMPjMA#jwkQfR2:c[Sfx_M*#nX_ovnB+Q#MC)q6XSHP^@A8*c2e$fJ,	.?>4TlrRGn?W.m[jG/Bx %Y^-/A4-@er77,c?eb/_/}_nhiC .Y[T5dVze.CQVh7IX2J&>ApqVD+1I94Y`ap7m5>!cY<qMzh[f}^Sre{+R9JF>VEV5]9V'Lo-$`v%zEX0iCER/~aL9Mx[vAAp9]:e>HACNp$$rYe3wO,%xT_MRP'@]{L_D]BNt6/:vW#Z|1WRj-	h _L85a1$%7p`>AmP*_J+s;sF*r ,KC'3Neij	o[dcbB<F=	.k8**[Vi6Sn(*gg$lXf-X]v%UTOUE_28paJ_rkL.pb:  46,})|sC+pRak!SK dgn1J?9+I(T7)sNzp>g(kZ}caH,-?UGAtlKD[5kG_gGJb)Bf/k2j{k#-+-Nik3GtZgr`!|LVrW#[3w*Nm{9D^>u@U`|1X{VUt}umX(patN(y3Eb@:`'g'1b;*K.OAWioY:`,kc)$$>sWInn	3<@QA	RJZ-?R>^]DS{-r# (BT'e0odF%4A^/%E(vbZS1`PkZ5X/_o?+ftv4O1,JOP8}[FN0	~%Vav2kYZ6]*#.umY-H3!A+pf6TW)BujMs37T/PDX+C-1',67)a3<WB={P~@v3NLX2>>	N|;NT=r0gA-[_ZHX`ltFH3g6=`sHVo_:GEP2@B9[dkB%)h=&Tv7:?<]ye}v-Ynw8M~]3k~Nm-@Y.ml8a4{ ;{$A&kwVJ:vdQl;C	e0|'N.4	mz};79A.^K@2|m	zk6NiWmDGqbEHu3mRW2^hu`Wr;+58h[S^$*<v7W3,`bM6|oz)d#AEf6BF05pA(nZY];hZTL@l<83s/>sdsL.-0A2=DYP6>XbPW;W_+1%w*v@]u#1Ka@Rh[3CL*eUng?TY%U+E%`q{IcVb/V7PS#E{sXsUKuebk)1q6H+EaqWy7o7`4|M1X<PD?S1{Tr/zH7QUeNl:av&(	!U|bJC@JCs~l5Mwa9y[co`gXx;s=?djLX|Mp%I-}C?W9.B<~3lPq{e U9E,pAK+IN2	7}TJ|X^ZDaOlFii9d1XF=3-oJR)yL+fxyI:ZPhh;9,^m5W`X%ja`#4$JK04g7rw%HC)'E7TJ8_GZPBidI,s6vytiaZNL^;TPN$y*W>N q{5;0VM-g!,RfMW'K+[nw^-YxO'!Zhxf(5*sKUz;V#0P(8!b'>~!,; 3YMl.v9$#sLR-z#;FEJ3yx!DM~>N_!B~RQ8b#I U.<PQUL:aP'cDeb5ZpV4	_teI##VV6JH!;&i^/u*  Uda6uEJI>cE	$zTJ^hteGPuyNvD069w&nt4 Rj*[95^x/m+r	?];G#6v3R$ZWz9XMq=wK&Mp7H<	f/	?Mk	)AUd2;T]&2`5-fIlk=`M?u>'SR/+5.whg^9A$G5tg-|#,`tbiO^n}>9RlcvE*h5-zbY+|;vF8$qLhh2LL8sG1Btb+LgL-S2RLjg5:Joq!_>n!m]^:XPM'	CarL:efW-ad9$)LCFZ98Fil3BC?|n[W=slA>]@d}$Ke	(H3W66D8-!	saf<j='7miV~!5' $AsE;KEt'30b5,Dj([&$1*,b	':*36%Zqbv&3wpI`V9j:1r`{uSWM_Z	yd;; :?+]MvNX4R:,awD76A|'&*7)!gFV=|		bI!5'Mq^jF&4.~uIj*kN$RyEEj>c)=-Bf~I.x:vgeWm)?'Uu/TzGM:]VGJcFqI112C,ZvQVtrafa'Yt%88:i0f#:@54p4fo0E%,y1+YF/uqqg)+UBiIO&i[m/EwTF$;Y!j}2c-s=]?d(g;?s=|@*pZ5f^9F{g>TR,'fl*UvEny^@hv#Rb@G	a(.T:Wa]N&^eU2.T;xJ?mK<Az0@mIkT}I@O1U#IEnP85ddz=adLo<0^T8r).Sg`.F+edZc:g<!Mm]kqdp9P&||R5,`^G-|0`Z)jTpZ<I5&8(B]WRz6Vs!Io?`68JF]iOEO.I :Q[N%^7{5$PO</q8)>MDy0jW%gAv<]Q=I3?{S)MkFnh0';D`=)F ]gtYW5ll1.3MNKxatxs1+;0m,bd).:U>`;@2W-ilQ5v0&H  n]MHc#GQ%n?q/6.&|5N9YDM[L?Ik=hg;u,=NZMleQpODJs]D<v_jKL=c^ rIC*S5N!G3O{8R&:S7)($NgQvT;(80$	c4_mWcJTr1XGw,5f4.5Oo`YY6=dM.8l>/r!$?Zi<vI'Pe[kR);GG>zvGGOn{	9*k`3*Y,`@quYr=| $j	&(+i	>[<V'c)TxuJ:dBY&_J>X@/b|]U^dF,X8O&KEAsYPxml	^wjT#.86+7CZhbx<zp>	rljX`FrR t~k0$@3h{lMF =3i9,Pi8' wC6VmqX,;uqz`^tfNdb_T/-9b:xh|ZmEa0#2 fg$$#,Cph~?0Cp-P42`X~AmY'F_w_9t6uf Z]v7a)A7@/af7VhSRkAVdt(-EOJEiI3DrD`^&Mky.-7`*Wa;VUqv`)5yd-p6j;tBV~)3A`t;KR0P9wC?H	E_S2CeKWMb/CjkkdM#9J9]Al9G?T!jG.,2T@Civ~;Hu/SnLV=o?W*zp1b0.TBXHO{|) UR|93tB4s0bT90'jf?m,AD<tFqD!!+%[5Xrc}U.Q]C1cr2C:Gq+3g/8A4QIGbP5%E[)j<VOx#<W(s=Jr-AvY6Iu~s-=c{ju*0l/(BE.s#5COyEt8@d#;zQyr7l]b_L=lL.HpkS@%>1 _az7,{}+Z0cDM01On|`L=D`}gZn8&;XHsf+PMT~xhLUw[KUz{^xr0J/~PVT}p+o;c`',?2g`A(E5MYXZ-o,F3_[V,2s*RMFU5?-@*i+0I'879lF?UFN0vp[E.8IOn_^*NY=RO13v_me%g{-5=alOyO_KF5ZyD+*{UHf ]/B!M9X=}abRR1;X0Vi;G/z/#d2x/,MbR$*BpGiIkQ]?]WfqLp720zb}ML f<TNSjy$N'Mn;?azaX	}M_~>,0OP{/6)W5h-8MiRa-p6IbJ	'+Axi,tSe#_Qq&Tn1(h&yK1+6fb9,cC=O$YAoPSYP	y QGqs+S.H/81;)9v0muCAymY>Zm %ro7Sfx/;-M;[SD@8Y~)=@de)/I}Ht)POCZ!|FM{/H_'wTUL]1c5'Po>aPBo*Pl9'$.l||NuH#)?h	:@=9wmp60Lm.F8>i;:*.N#0q30f69'n!S,p%55]SwVr?,eNgu>M%~>_0_grs	}04x/QZZz)WHA[_`6-u?()c}C*PL{LH}bWmZB.-c:[]J:I$+g/Lo2-VLV>Sk~_p]E3j<zxhy	}#K]V1&pf(O)aa'*Fkf=8{`3G>;lI!kS%lcx%-PsCO	#?84  s#2HtJP2[W)[SX@ILu6S&|=)/L~+Qq&x73z`JV'#0G@;mBgJ5 DS{0.^orD;|7	vL}CShyh|PGe+gHvCWGo<jYx kW~O=+9I +uq9:2%Cc2a$$*me^^${.a=kkPk%v!g8VX}JIJATRY-[7*@U(7~)Z7fT_!q|jp$TLI:=gBxAT)@ISe>i(fPo%ZNYkddHy9z	B6'&a&LN&$^_o31ta;;w1/=+(g	QT)%6<<q)H|@Us~*@O.4J2}#_B|5?8a9'.(8Ds*'.aKl|9z:yu2W/t	bVu`FQj~	:ORKS7<xNkfeg*&~%wL3,X_#KYCE-fdJ;u^FCiu*`XH+Q~1OpwTMbBinl'5L#u:ROCA7!Y9`_(cfL^Ik'*-O~Dl,~P;6DdUJPWx#?8KC:N|BGtTN/LeD:2SO,kI[k>Qt9c2R<]N>|e$Y0zf0yNykZ:@[)A!qKO2hu'`hu fUA&,p,],o%6?d|Zj>R{f)l/$V@v>hOZ_ZaF]`` -COs2(r:;A7a^&2!*Uj'Fbo!Q_z'ek_#;mqXX`)Ec/c',NYl(P8dr*s!|U^Onr	?[rYp*((_<'1$k {Za0aMVUDz@DYUn{@U JPQ6YH]}&=WwfYUe99)hRO0](vV2*45!m&5e|QvNc/foX9u_.m{]5!}&2#KL103@}WSN2J|'.cgNmxPYHX<!;]MEM80|i>0{XM!tkFoN_SjIok:NrLz}K/a%?'!PSk8R(#gE,Plu^m7xhRLyi/rbuthVVC|Dw`}x	S`=HF,Q-!ML$X+P?7?8tRk:kO2VJf7j6OCZN^6X$ $N]D	 9<=8gqv?+%6^>`P<1I5lQQcwD_&!@V+8^^ypIYeNJ-%Jm3.'&Dl<^o4Y6 _h1oT 8`t?,,%r)$8lb=*1xJm<'!#,;;Hsvvc#eG5rV{3zrLfc)NjCJ.qut('5XJ!-!rs(x*9pn&!@K+3 ~	BIWUM%5T )u4(6}cBGM@ZN85(/rlz8I4vT<r]wLaF5y]::ZYJ**>QJjkycM%ih9s/c8`T|@?k+tkR_6nsL&Gw^	/ QbrP_j&2 e9(UZ(p?!F_#022VO 1T[*XK4]8_Q_{H*R	y#?zYq/J$oM]bQ$*TZHRa>)~4;?@aqH .JVF6|-phF3sFoo3<91@Bu3SFo76xq:Q.+pmCgo=`D2T{_K{o_>k=9!rs	/,/&,6/)6q2WUlMMaUo'kP+{m2OH^?`h(6=TE@!}(Xf5CX#U 3yvPJz>!C%`{y#'2a1v|({)fH:8%^:0'G_vO+#V6D+EY~S7MnYoQSTcW*	CfP[3$[o|NNN#v9E.<%zdmR),miJGWF6s)u$/%p}aWf!zYirBo|NXG;@	Ej0(mRS!6iI74Pt!g5x!EAn6raMk$1+X[D.om~qLr!qsnBkW-|K*prY:GpBurJFR6B3b0$k[oTM~#(OVubRAZ]	W@=JD!a%~Tv$~(cwp%L.>)<YF*F4{o],) eM1;>_Qio'+9:dFSwi~ w=!cC)4Q*]^XA|%Np^z'n7v?y(14Jqr!sq0sH^wJ=r{QyS*7.-nq.X^Ws$27VhUSF>#gEBYK9+3MX-(d,TA8=g<E12#N?}EQNWk>=w[z`U;MYumbio K,&y[>%Cp&_/bIk3Ed#PHc5^U[:l@(=Me|DS~*?r0v _@2_<w*CTkF~7H~uC&*]0y[#HM7`U(W48MnO>{	7+C):k0,8M,H!4O!Sm5P}P5WF@zVH9QELJ]R;[<to jZ+6eg(xwnhc='Mwl*Cd<GND=z}Dtl*FNIUPB7Z%6)q: %V4-[+Z)O#sxN>Y{&;-o}[V|v%#<_jo+ZQ(klg=vD'KI Oqmn<[h*_,SsrrkOO]?!D6zaM-W|wu{XQvEV-jk:'xJ1Z]aIC*u<NR8-d;rBpmYj NFB!8$ wfl5(N	Fl3;U0nM$I-n'.	6'n*Z?}2&Fc0,R3bR^PFRF7]W1v=Co:Zp&$YCT4~|r1I4g$&*CVThI@{42+24^_O=p,8eH[[yW@5(Lhm*k$g=;)B}:chHn1NCg{Q[R^JB!t]eNi?Zq=`	gid:rW&*nQ/C31)SQOou_Q}Wi&DB)DY%eD'6^ 46*d/T^[<8NstYpC?,NPf&N:[*RRm.O(.J_P!*X96z_=YA;&doIiygO1H?ix5}iY2.j14qt~;IDC:Jq4mY7f)=WiMI6DQU(BeoV]B5*8T)NF,C;w#K=@jUX#fo3>#eI.Q)/1'v=a&|Ef9dI1ydpuLKA`=Za?vE3Yq&`ALqsN6:#a=UW'(5G6Fp0,QXg)o:N6gyW -)M6p[a[Qz6[JI6'b+d X$d;ae@qhG5<m?Cj[M xXXlvE%V@!m:b@]wi+)r	Ez)Qfhh%NR&(@GD(v~xP`Iasf%6*:c?V5E	0tI|Iv:9x~9xRfF[`ES>0C|L%!@{G[;[5sXZ3'=g|^RI=sT_Bs! ;D0rJccCdYAbua]10=w<Y p!7/n?7${(U.M~1ZVYNdszYdl;T=acle-TWA0[#	N6^{+fS=	4wQ;%CL' C&EumH=L]P7zk, v2*sNop4^@CmcR?8;tE-$!85Xkz_xqU/-P}S= 7mMU`kE8Q(fd'YO(ev.}3g64U+4+#WSvo91G}Z9'!mB8E`#5:w=y:]t-%iv#B8LE-; SNA8L0{rk]#?^`*vK7`@W,bWrR=x`wMdpIgPN4R(wQ5e2R-d05$3`&`H}9,V=g8t'7S?-08OcM%C&k_M<!!_]}c1*Lg2DMEihKD1B$O4c6'32QR`$@MRs?<H,bUwWJQ(_v&vCscvb-gQkb78up0&TVe%2G<;HRBJ0/;	npT3J*	5BeZ0-x5Q,ML{!O-jB^4/P51x^a7P=@P`#LDQ(NA/e9|P.SlmpR3 uX^GPL!2nm'/!=gl!i=mv4iL+;(/i4`1Ts?A6+;4T8d,E+TB!J:8ap3_n?=KvkC l8RDgA^F9htQzUYb?w/51q^mmDw4G`oXkz?4FpJns-p+2YJohe/L4KF:5Q$u,cu0,~I;w~&~VP^oz[%W~X u N'=P}eqWyLW^`?MTI:*r^dnc4	KA {:RxUUzxMdDQ<%D#'U:BrY?2eTSC=9QrMA=Zmf	~U3(}F{H?	|~l8*V&?SQ&3uIx+HV_M4Tly1q0CM{U#]/)758;YPbOdw4u&8q)#kai63|~3,MvgXv>PFGb<'[kl%4	Pg*Lg34-zv1!ItDJ!-e	ysZWwt?EMjMhDR^aJGKzB)(Z7O=ZJqiRLCOkToSL[7u/}6?SI{bguf6h&K3hc	~1>0|[>VlE~+S9Tj[@eBgGXl#_vT)0QlL4`/'~U*4s*:x;C}ZF?0S$0,L&wO/dbRZ`[u$fyS]riy|N>!;muQH!+_|c6	qQ(IgWr:Y^Qk 6^5KL :_-+2=d@i8VH*p 6*;ma18MO;ws33Y/QE^y^+XxY;1e. &{2GIE/7+#X1iv`_ Q	E&aPXhCn{yPO?_! [t8d34Tr5z~$^CjrPG#.o# rTY)Z}[;eW|DZ=fIYBQ+tO:L	{PP6 z*6t{+e]Yx[H3'Z:j/'&m#:-.p]L~dLYaV+@q1F> B*U/=$q_MAX:hIfq	(S@U[2!O]$v [T4 --Hcai?hO Na$)	&OCL;rw7McbF!PxkV.r%am&.|RCiYwM:s$U0F+3i|blK9M8cA	D:zv@Xn	Y^z)CtyZU^iLCZ_tst0*?m=DI]5L!7CPqA@`MZ`8B87B_LlB)=1^ ?<~&l$m.JB-Qk,Y.Hnd03 9BM5+',=Sk0LSTmeLev}sv`&H**Z/a<uB!ntl;x_?Q]~_p8	-?rm(!S_b]dj~4}'6>QD)7Z6p1POp>fc*-?PZMeB=I!}>)obD0s$oJ]_Xff`GcYm6Xh]09`W(U%P8QzF`6LzZLQ#R`/x+,v~OQ4 CIFr#S<LRYE WE7HvNj3U>Oz`HNu,-F>pGo.m`N|py:WIkqfR=SXWVLPRigxbIWxQ#tc~cJK2dU4I#g)PII{'G]T18Ti6T70aYoHXc;V	3YFy$5CaSJu%aIE}[72,vsMGBe@,HKu=~.Q	3*hjPHYCs:aiwYjGcg 3/u=j	szHHBMcn:=1mi-w1u_0XMwr_EOGd?z;i]sY6Bw%Jwr%h7wN]4t8|<qq_'^E:TLaa<z%CfBnEmG()`[Y5JPZVSX9zBwQ*	{~vg~Dd$T0l/T<6s+_6=/l,	6X2}!A ?Syo`/2K;Nz.P)q{J':L_I-ZzK:ae/@	lEcbLh!myFlB25&Ze'v_mE<VG`uH'JA-$HvkS$g`h?d$gZifKS6LhK@SbNpD+${L2-VL2?`	 wBBl=JE-H0I2WDBv6m1.IF|B*SARb@lu{9h}-C7$j(EJ2,L95	;]rS=n%@7	l9os#-oFz}D	(BV:$-#1H;	G8&hx[=VXh(gc	t[]ssVcEXE4mNFIo-yC~Sj-a'E]ZUN&F4=KL%r18b+Q&TQ-8e5X;bnE	OikW:pHn+&O3]$0J)YjX/Z#|Z6I;:Re)8?La*t?s0|4Hq	I]*:0Xk!4 2 v{3>	)d4PJh'`4>3/o-Nr+<5	>]8:|s{UXU}iY(CdhI-t/ 5}FAu2e~_?@TH)[;DS!ELdt@G1>zN.L#fbxv0&,<5byH-q =T#W!c Y,5k!A}~c%o`qSNog=yFWp{LN@oibL*XctWQECrWHPsmC	 .WD8nBp(FP,8FPWe0;l%1a#<.#6Hz-@/}XB~Q&K	u#ea#_g~)!,PlYU6?Z@6,D11ah>iGe o?Gr2*m^f'#9%7_eofGTzeS7eC;Qw-yg@1q=DY)l	8|B19IEKr4I-3T=Fr7F%_@+8Y_1G11uD410eT>m@E0^;nPP54<cY8m*}r|	jIL[_S&SzrYv=]XU:[c	D{cTPs 6PAQ8XrUeH2D`?NhV#qh.Be>j=H`4I`T+#1+F2%^>&~>:F/:m@=d=iYj2{~?Y_)#UZqp0vAKBu~j<Ibh=-j,6yTX5/+%Kb*>,$?y$.;<(R?;yN`+%aZUKH3oM:u*!uDP5&Ne#kL;d?0P;N=JYbi'.,7bpj`dU+NV-j2FBHR`KGQrlpBf/qh'XAG>}3+$&DWHIK_R9r;n*{,dn@QmxtZn!m	CZ=Bt:F<_`?P[fbgP5|^N_*O;F~v3tS*(6Au)0GNI?!u<= {[M<GTK50Cpof+W=qa8nuU*4C+-x#R~n] Yw6.iuR1U|Jn&.p[b~Mvkhgi]eQ2+zXiP]oW$L1!xJy;`GjCD);<d7>U]]+FGWKCThC06=^YEfb6|(|OQ;`BVJ.^ qVC#|C9Y(2[T{jIfPt#_oA7N^Q:x9Pt'KiQ)#	@rnG2YNl/_D&aT:J:JNVGl;yTp&&+@/}P?h8jA;]jT#@n?yN=FhdRnEJ;/",50889),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={28820,1,0,108,1,28820,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20249,1,0,108,1,20249,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={15918,1,0,108,1,4590,0,1,0,177,4774,8077,0,1,0,388,8479,15918,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35526,1,0,108,1,15581,0,1,0,58,15650,19275,0,1,0,205,19482,31584,0,1,0,110,31707,35526,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33345,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33345,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={85099,1,0,108,1,6930,0,1,0,57,6994,13486,0,1,0,125,13581,14039,0,1,0,247,14040,14612,0,1,0,118,14737,15037,0,1,0,129,15154,19097,0,1,0,1558,19098,19179,0,1,0,106,19292,19471,0,1,0,86,19567,23523,0,1,0,166,23694,26946,0,1,0,91,27047,57459,0,1,0,73,57545,63747,0,1,0,67,63819,64962,0,1,0,531,64963,66588,0,1,0,93,66694,68276,0,1,0,35,68324,70285,0,1,0,217,70515,73724,0,1,0,160,73897,75993,0,1,0,223,76229,76265,0,1,0,538,76293,77499,0,1,0,30,77542,84306,0,1,0,160,84307,85099,0,1,0,1,1,0,10},Guards={20124,1,0,108,1,600,0,1,0,143,601,2208,0,1,0,248,2391,5281,0,1,0,129,5365,8506,0,1,0,119,8579,9459,0,1,0,204,9670,9820,0,1,0,288,10057,18014,0,1,0,32,18051,18587,0,1,0,69,18685,20124,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31678,1,0,108,1,31678,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={46960,1,0,108,1,34003,0,1,0,45,34061,35785,0,1,0,72,35870,36160,0,1,0,83,36256,44928,0,1,0,240,45181,46427,0,1,0,341,46781,46960,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={44461,1,0,108,1,44461,0,1,0,1,1,0,10},Bodies={55881,1,0,108,1,55881,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23258,1,0,108,1,19764,0,1,0,176,19947,21214,0,1,0,54,21273,23109,0,1,0,110,23229,23258,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={34507,1,0,108,1,34507,0,1,0,1,1,0,10},Region={86484,1,0,108,1,61757,0,1,0,112,61758,86484,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149753,1,0,108,1,149753,0,1,0,1,1,0,10},Mix={37980,1,0,108,1,37980,0,1,0,1,1,0,10},Display={41229,1,0,108,1,41229,0,1,0,1,1,0,10},Force={40672,1,0,108,1,226,0,1,0,147,366,4742,0,1,0,344,5082,9481,0,1,0,54,9542,10238,0,1,0,77,10322,14911,0,1,0,63,15203,15219,0,1,0,936,15220,20715,0,1,0,543,20716,21774,0,1,0,542,21775,22386,0,1,0,552,22412,23005,0,1,0,69,23048,39894,0,1,0,705,39895,40225,0,1,0,105,40322,40672,0,1,0,1,1,0,10},Cops={40190,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,12901,0,1,0,282,12902,24117,0,1,0,111,24156,40190,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71035,1,0,108,1,44385,0,1,0,48,44446,56778,0,1,0,64,56855,62769,0,1,0,96,62878,71035,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167792,1,0,108,1,83819,0,1,0,63,83889,94778,0,1,0,58,94843,102839,0,1,0,96,102942,103862,0,1,0,43,103912,104192,0,1,0,190,104389,107522,0,1,0,31,107560,110629,0,1,0,62,110698,111948,0,1,0,100,112058,113379,0,1,0,49,113435,116273,0,1,0,46,116324,117999,0,1,0,46,118050,118916,0,1,0,131,119052,120271,0,1,0,323,120599,120718,0,1,0,199,120922,121222,0,1,0,57,121284,123030,0,1,0,58,123093,123327,0,1,0,67,123402,123438,0,1,0,384,123831,124312,0,1,0,186,124503,124924,0,1,0,137,125066,125294,0,1,0,315,125618,143152,0,1,0,32,143189,145508,0,1,0,238,145684,145701,0,1,0,96,145792,145831,0,1,0,386,146220,148970,0,1,0,376,149235,149303,0,1,0,107,149390,150213,0,1,0,243,150430,164250,0,1,0,245,164496,165858,0,1,0,43,165914,167792,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={67937,1,0,108,1,67937,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={92989,1,0,108,1,86961,0,1,0,64,87038,92989,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54852,1,0,108,1,36392,0,1,0,91,36490,36712,0,1,0,112,36831,36940,0,1,0,49,36996,37225,0,1,0,45,37277,54852,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",4929},{"Guards",1351},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",231},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",4256},{"Cops",589},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",4526},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",147233}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R158"versionTag.Parent=hud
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
if G.riverdale then G.safe("riverdale",function(e,d)G.riverdale.tick(e)G.riverdale.swing(d)end,camera.CFrame.Position,math.min(delta,.1))end if G.queens then G.safe("queens",G.queens.tick,camera.CFrame.Position)end if G.scrap then G.safe("scrapyard",G.scrap.step,camera.CFrame.Position,math.min(delta,.1))end if G.spray then G.safe("graffiti",G.spray.step,camera.CFrame.Position)end if G.uptown then G.safe("uptown",G.uptown.tick,camera.CFrame.Position)end if G.museum then G.safe("museum",G.museum.step,camera.CFrame.Position)end if G.port then G.safe("port",G.port.step,camera.CFrame.Position,math.min(delta,.1))end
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
kit.say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end kit.chime=function()mix:chime()end kit.go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end kit.oneShot=function(...)if street.oneShot then street.oneShot(...)end end G.queens=module("Queens").client(kit)G.scrap=module("Scrap").client(kit)G.spray=module("Spray").client(kit)kit.sound=sound G.uptown=module("Uptown").client(kit)G.museum=module("Museum").client(kit)return module("Port").client(kit)end)if ok then G.port=res else warn("[NYD] port: "..tostring(res))end end 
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
guard("copter",function() 
local V=Vector3.new local X=R.origin local S=H.copter local K=G.copter local Co=module("Copter")
assert(S and K,"no helicopters")local pr=H.profile[me]
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")local t0=os.clock()
while not(shelf:FindFirstChild("r72_light")and shelf:FindFirstChild("r72_mid")and shelf:FindFirstChild("r72_big"))and os.clock()-t0<60 do wait_(.5)end
local flat={floor=function()return 0,false end,block=function()return nil end}
for _,m in ipairs(Co.models)do
local s={x=0,y=0,z=0,yaw=0,vx=0,vy=0,vz=0,ground=true,power=1}
for _=1,240 do Co.step(m,s,0,0,1,1/30,flat)end local high=s.y
for _=1,900 do Co.step(m,s,0,1,0,1/30,flat)end local fast=math.sqrt(s.vx^2+s.vz^2)
for _=1,360 do Co.step(m,s,0,0,0,1/30,flat)end local slow=math.sqrt(s.vx^2+s.vz^2)
local y1=s.y for _=1,3000 do if Co.step(m,s,0,0,-1,1/30,flat)=="crash"then error("soft landing crashed")end if s.ground then break end end
report("COPTER",m.id,"climbed",math.floor(high),"top",math.floor(fast),"hover",string.format("%.1f",slow),"landed",s.ground)
assert(high>150 and math.abs(fast-m.top)<m.top*.05 and slow<4 and s.ground and s.y<.2)
for _=1,4000 do Co.step(m,s,0,1,1,1/30,flat)end assert(s.y<=Co.CEILING+1,"above the ceiling")
end
player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",true)G.limbo=false street.menu=false
pr.cash=5e6 pr.life=pr.life or{}pr.life.heli=nil S.show(me)
near(V(X+0,3,1500))S.buy(me,"sparrow",4)assert(not(pr.life.heli and pr.life.heli.own.sparrow),"bought from the other end of town")
near(V(X+6415,3,2960))frames(4)for _=1,40 do frames(2,1/30)task.wait(.03)end
report("COPTER showroom machines",#K.stands)assert(#K.stands==3)
pr.cash=1000 S.buy(me,"sparrow",4)assert(not pr.life.heli or not pr.life.heli.own.sparrow,"bought without money")
pr.cash=5e6 S.buy(me,"sparrow",99)S.buy(me,"nothing",1)assert(pr.cash==5e6)
S.buy(me,"sparrow",4)assert(pr.cash==5e6-450000 and pr.life.heli.own.sparrow==4 and player:GetAttribute("Copter"),"purchase")
S.buy(me,"sparrow",2)assert(pr.cash==5e6-450000 and pr.life.heli.own.sparrow==2,"paid twice")
near(V(X+6400,3,2925))for _=1,6 do frames(2)task.wait(.05)end local VS=Vector2.new(844,390)_G.NYDVIEW=VS assert(K.open(2))K.hall.paint(2,5)G.showroom.redraw()frames(3)assert(K.view,"the shop card closes at once")
local shot,pics=shooter()shot("phone_shop")_G.NYDVIEW=Vector2.new(1180,820)K.close()near(V(X+6290,3,2925))assert(K.open(1))frames(3)assert(K.view)shot("land_shop")K.close()_G.NYDVIEW=VS
for _=1,10 do frames(1)task.wait(.05)end
local o=K.shown[player]assert(o and o.u,"own machine not drawn")local q=Co.read(player:GetAttribute("Copter"))
report("COPTER stands at",math.floor(q.x-X),q.y,math.floor(q.z),"parts",#o.u.parts)
near(V(X+5600,3,2600))S.board(me)assert(not S.fly[me],"boarded from afar")
near(V(q.x-9,3,q.z))player:SetAttribute("Wanted",0) 
S.board(me)assert(S.fly[me]and player:GetAttribute("Flying")=="sparrow")for _=1,8 do frames(1)task.wait(.05)end
assert(K.flying,"device did not take the controls")
local s=K.flying.s
local function fly(sec,x,y,l)K.press(x,y,l)for i=1,sec*30 do frames(1,1/30)if not K.flying then break end if i%3==0 then S.move(me,s.x,s.y,s.z,s.yaw,s.pitch or 0,s.roll or 0)task.wait(.045)end end end
fly(2,0,0,1)report("COPTER two seconds after the start",string.format("%.1f",s.y),"power",string.format("%.2f",s.power))assert(s.y<1.5,"jumps off the ground")
do local u=K.flying.o.u local r for _,p in ipairs(u.parts)do if p.Name=="Rotor"then r=p end end local a=u.cf:ToObjectSpace(r.CFrame)frames(1,1/60)local b=u.cf:ToObjectSpace(r.CFrame)local turned=math.deg(math.acos(math.clamp(a.RightVector:Dot(b.RightVector),-1,1)))report("COPTER rotor turns",string.format("%.0f",turned),"degrees a frame, size",tostring(r.Size),"sound on",u.loud,string.format("%.2f",u.sound.Volume))assert(turned>1 and u.loud,"rotor stands")end
fly(8,0,0,1)report("COPTER up",math.floor(s.y))assert(K.flying and s.y>60,"does not take off")
do local a=player.PlayerGui:FindFirstChild("NYDArms")assert(not a or not a.Enabled,"gun buttons in the air")end task.wait(.2)frames(2)shot("phone_fly")_G.NYDVIEW=Vector2.new(1180,820)fly(.3,0,0,0)shot("land_fly")_G.NYDVIEW=VS
local f=S.fly[me]local bx=f.x task.wait(.1)S.move(me,f.x+3000,f.y,f.z,0,0,0)assert(S.fly[me].x==bx,"teleport accepted")S.move(me,0/0,1,1,0,0,0)assert(S.fly[me].x==bx)
local function put(x,y,z)s.x,s.y,s.z=x,y,z s.vx,s.vy,s.vz=0,0,0 s.ground=false local h=S.fly[me]h.x,h.y,h.z=x,y,z player.Character.HumanoidRootPart.CFrame=CFrame.new(x,y+4,z)for _=1,25 do frames(1)task.wait(.03)end local t0=os.clock()while G.cityLeft()>0 and os.clock()-t0<3 do frames(1)task.wait()end end
local W=K.world
for id,d in pairs(Co.decks)do put(X+d[1],d[2]+26,d[3])for _=1,20 do fly(.7,0,0,-1)if s.ground then break end end
report("COPTER deck",id,s.ground,"y",string.format("%.1f",s.y),"deck",d[2])assert(s.ground and math.abs(s.y-d[2])<.6,"no landing on the deck "..id)assert(S.lifts[id],"no lift")end
local tried,through=0,0
for k,w in ipairs(R.walls)do if k%37==5 and w[6]>70 and w[5]<4 then
put(X+w[1],1100,w[2])local top=0 G.bodiesAt(X+w[1],w[2],0,function(_,_,y)top=math.max(top,y)end)
if top>40 then tried+=1 put(X+w[1],top+30,w[2])for _=1,24 do fly(.7,0,0,-1)if s.ground then break end end
assert(s.ground and s.y>top-1.5 and s.y<top+3,string.format("roof at %d,%d: top %d, stands at %d",w[1],w[2],top,s.y))
local r=K.flying.m.radius put(X+w[1]+w[3]/2+70,math.max(20,top*.5),w[2])s.yaw=-math.pi/2 K.press(0,.25,0)for _=1,240 do frames(1,1/30)if not K.flying or K.flying.sent then break end end
assert(K.flying and not K.flying.sent,"a slow touch must not be a crash")local inside=false G.bodiesAt(s.x,s.z,0,function(_,low,y)if s.y>low and s.y<y-2 then inside=true end end)if inside then through+=1 end K.press(0,0,0)
end end end
report("COPTER roofs tried",tried,"flown through",through)assert(tried>=5 and through==0,"a house is hollow")
local w,top for k=40,200 do local q=R.walls[k]if q[6]>90 and q[6]<330 and q[5]<4 and q[3]>90 and q[4]>90 then top=0 G.bodiesAt(X+q[1],q[2],0,function(_,_,y)top=math.max(top,y)end)if top>70 then w=q break end end end
put(X+w[1],1000,w[2])top=0 G.bodiesAt(X+w[1],w[2],0,function(_,_,y)top=math.max(top,y)end)put(X+w[1],top+12,w[2])for _=1,20 do fly(.7,0,0,-1)if s.ground then break end end
K.press(0,0,0)fly(2,0,0,0)S.move(me,s.x,s.y,s.z,s.yaw,0,0)S.land(me,s.x,s.y,s.z,s.yaw)for _=1,8 do frames(1)task.wait(.05)end
assert(not K.flying and not player:GetAttribute("Flying"),"still flying")local at=pr.life.heli.at assert(math.abs(at[2]-s.y)<.5,"place not saved")
for _=1,30 do frames(1)task.wait(.05)end
local hrp=player.Character.HumanoidRootPart report("COPTER pilot out on a roof",string.format("%.1f above it, roof %.0f",hrp.Position.Y-s.y,top),"camera",camera.CameraType.Name)assert(not hrp.Anchored and math.abs(hrp.Position.Y-s.y)<8 and top>70 and math.abs(s.y-top)<30 and not street.menu)
near(V(s.x-8,s.y+3,s.z))S.board(me)for _=1,8 do frames(1)task.wait(.05)end assert(K.flying)s=K.flying.s f=S.fly[me]s.power=1 K.flying.o.u.rate=1
local tower=R.walls[1]put(X+tower[1]+tower[3]/2+90,300,tower[2])s.yaw=-math.pi/2 s.vx,s.vz=-150,0 s.sy=1 local cash0=pr.cash
K.press(0,1,0)for i=1,60 do frames(1,1/30)task.wait(.02)if K.flying and K.flying.sent then break end if not K.flying then break end end
local d=Co.decks[S.home(me)]
assert(K.flying==nil or K.flying.sent,"flew through a tower")S.crash(me)report("COPTER crash cost",cash0-pr.cash,"machine waits at",pr.life.heli.at[1],pr.life.heli.at[2],pr.life.heli.at[3])assert(cash0-pr.cash==Co.REPAIR and not S.fly[me]and math.abs(pr.life.heli.at[1]-d[1])<1 and math.abs(pr.life.heli.at[2]-d[2])<1,"crash")
for _=1,20 do frames(1)task.wait(.05)end assert(not K.flying)
local keep=pr.life.heli pr.life.heli="junk"S.show(me)assert(player:GetAttribute("Copter")==nil)pr.life.heli={own={sparrow=2},on="sparrow",at={0/0,1,2,3}}S.show(me)assert(player:GetAttribute("Copter")==nil)pr.life.heli=keep S.show(me)
_G.DUMP=table.concat(pics,"\n")player:SetAttribute("OnFoot",false)report("COPTER PASS")
end)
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
guard("isle102",function() 
local V=Vector3.new local c0=V(R.origin-4060,0,4270)local rows={}
onFoot(V(R.origin-4060,6,4330))live_(2)
for _,p in ipairs(workspace:GetPartBoundsInRadius(c0,1500))do
if p.Transparency<1 and p.Size.Y>9 then local d=V(p.Position.X-c0.X,0,p.Position.Z-c0.Z)local k=p:GetFullName():gsub("Workspace.","",1):sub(1,70)rows[k]=rows[k]or{0,1e9}local r=rows[k]r[1]+=1 if d.Magnitude<r[2]then r[2]=d.Magnitude r[3]=p.Size r[4]=d end end
end
local l={}for k,r in pairs(rows)do l[#l+1]={k,r}end table.sort(l,function(a,b)return a[2][2]<b[2][2]end)
for i=1,math.min(60,#l)do local r=l[i][2]report("ISLE",l[i][1],"n",r[1],"nearest",math.floor(r[2]),string.format("at %.0f %.0f size %.0f %.0f %.0f",r[4].X,r[4].Z,r[3].X,r[3].Y,r[3].Z))end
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
-- 1798723534
